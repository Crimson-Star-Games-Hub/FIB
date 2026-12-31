"""Simulació de tela: fa caure un patró de roba sobre el cos dret i en treu els plecs.

El patró surt de la pell (tronc i braços, o cintura i cames), tensat perquè no
marqui els músculs. Blender el simula mentre el cos passa de la postura de repòs
a la del joc (`stand_pose.json`), i el resultat es torna a la postura de repòs
desfent els pesos de cada vèrtex: en joc, dret, es veu tal com ha caigut.
"""
import json
import os

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

import glb_edit as ge

HERE = os.path.dirname(os.path.abspath(__file__))
CHARACTERS = os.path.normpath(os.path.join(HERE, "..", "..", "characters"))
STEPS = 8            # Postures intermèdies entre el repòs i estar dret.
MOVE_FRAMES = 24
HAND = ("hand_", "thumb_", "index_", "middle_", "ring_", "pinky_")
ARM = ("upperarm_", "lowerarm_", "hand_", "thumb_", "index_", "middle_", "ring_", "pinky_")


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def quat_matrix(q):
    x, y, z, w = q / np.linalg.norm(q)
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def slerp(a, b, t):
    d = float(a @ b)
    if d < 0.0:
        b, d = -b, -d
    if d > 0.9995:
        q = a + (b - a) * t
    else:
        ang = np.arccos(d)
        q = (np.sin((1 - t) * ang) * a + np.sin(t * ang) * b) / np.sin(ang)
    return q / np.linalg.norm(q)


def weld(pos, tris):
    """Ajunta els vèrtexs separats per la UV: (punts, triangles, original -> soldat)."""
    _u, first, same = np.unique(np.round(pos, 5), axis=0, return_index=True, return_inverse=True)
    same = same.reshape(-1)
    t = same[tris]
    t = t[(t[:, 0] != t[:, 1]) & (t[:, 1] != t[:, 2]) & (t[:, 0] != t[:, 2])]
    return first, t, same


class Body:
    """Cos base d'un gènere: malla soldada, pesos i postures."""

    def __init__(self, gender):
        self.gender = gender
        self.j, self.b = j, b = ge.load_glb(os.path.join(CHARACTERS, "base_%s.glb" % gender))
        self.names = [n.get("name", "") for n in j["nodes"]]
        self.rest = ge.rest_globals(j)
        self.joint = {n: self.rest[i][:3, 3] for i, n in enumerate(self.names)}
        self.bones = [self.names[k] for k in j["skins"][0]["joints"]]
        self.pos, self.tris, self.joints, self.weights = self.mesh("Body")
        self.shoes = self.mesh("Shoes")
        pose = json.load(open(os.path.join(HERE, "stand_pose.json")))["home" if gender == "male" else "dona"]
        self.skinning = [self._skin(pose, k / STEPS) for k in range(STEPS + 1)]
        self.skin = self.pos
        self.pos = self._flatten()
        self.normal = ge.vertex_normals(self.pos, self.tris)

    def _flatten(self):
        """El cos per vestir: sense mugrons ni melic, que claven la tela com un botó."""
        edges, degree = neighbours(self.tris, len(self.pos))
        span = np.linalg.norm(self.pos[edges[:, 0]] - self.pos[edges[:, 1]], axis=1)
        mean = np.zeros(len(self.pos))
        for k in (0, 1):
            np.add.at(mean, edges[:, k], span)
        fine = mean / np.maximum(degree, 1) < 0.0115
        torso = self.part_weight(self.joints, self.weights, ("spine_", "pelvis", "clavicle_")) > 0.8
        torso &= self.pos[:, 1] < self.joint["neck_01"][1] - 0.06
        fine = (fine & torso).astype(float)
        for _ in range(2):
            np.maximum.at(fine, edges[:, 0], fine[edges[:, 1]] * 0.99)
            np.maximum.at(fine, edges[:, 1], fine[edges[:, 0]] * 0.99)
        fixed = np.nonzero(~((fine > 0.0) & torso))[0]
        out = self.pos
        for _ in range(300):
            out = laplacian(out, edges, degree, 0.9, fixed)
        return out

    def mesh(self, name):
        node = ge.mesh_nodes(self.j)[name]
        prim = self.j["meshes"][node["mesh"]]["primitives"][0]
        pos = ge.read(self.j, self.b, prim["attributes"]["POSITION"]).astype(np.float64)
        tris = ge.read(self.j, self.b, prim["indices"]).reshape(-1, 3).astype(int)
        joints, weights = ge.weights_of(self.j, self.b, prim)
        first, t, _s = weld(pos, tris)
        return pos[first], t, joints[first], weights[first]

    def _skin(self, pose, t):
        """Matriu de cada os (repòs -> postura) a la fracció `t` del moviment."""
        nodes = self.j["nodes"]
        parent = {c: i for i, n in enumerate(nodes) for c in n.get("children", [])}
        out = {}

        def solve(i):
            if i in out:
                return out[i]
            n, m = nodes[i], np.eye(4)
            q = np.array(n.get("rotation", (0, 0, 0, 1)), float)
            p = np.array(n.get("translation", (0, 0, 0)), float)
            if n.get("name") in pose:
                target_q, target_p = pose[n["name"]]
                q = slerp(q, np.array(target_q, float), t)
                if n["name"] == "pelvis":
                    p = p + (np.array(target_p) - p) * t
            m[:3, :3], m[:3, 3] = quat_matrix(q), p
            out[i] = m if i not in parent else solve(parent[i]) @ m
            return out[i]
        return np.stack([solve(k) @ np.linalg.inv(self.rest[k]) for k in self.j["skins"][0]["joints"]])

    def blend(self, joints, weights, step=STEPS):
        return np.einsum("vk,vkij->vij", weights, self.skinning[step][joints])

    def pose(self, pos, joints, weights, step=STEPS):
        m = self.blend(joints, weights, step)
        return np.einsum("vij,vj->vi", m[:, :3, :3], pos) + m[:, :3, 3]

    def unpose(self, pos, joints, weights):
        m = self.blend(joints, weights)
        return np.einsum("vij,vj->vi", np.linalg.inv(m[:, :3, :3]), pos - m[:, :3, 3])

    def limb_t(self, pos, a, b):
        """Posició al llarg d'un membre: 0 a l'articulació `a`, 1 a la `b`."""
        out = np.full(len(pos), -9.0)
        for side, sign in (("_l", 1.0), ("_r", -1.0)):
            axis = self.joint[b + side] - self.joint[a + side]
            t = (pos - self.joint[a + side]) @ axis / (axis @ axis)
            mine = pos[:, 0] * sign > 0
            out[mine] = t[mine]
        return out

    def part_weight(self, joints, weights, prefixes):
        mask = np.array([n.startswith(prefixes) for n in self.bones])
        return (weights * mask[joints]).sum(axis=1)


def neighbours(tris, n):
    e = np.concatenate([tris[:, [0, 1]], tris[:, [1, 2]], tris[:, [2, 0]]])
    e = np.unique(np.sort(e, axis=1), axis=0)
    return e, np.bincount(e.ravel(), minlength=n)


def laplacian(values, edges, degree, amount=0.5, fixed=None):
    acc = np.zeros_like(values)
    np.add.at(acc, edges[:, 0], values[edges[:, 1]])
    np.add.at(acc, edges[:, 1], values[edges[:, 0]])
    shape = (-1,) + (1,) * (values.ndim - 1)
    out = values + (acc / np.maximum(degree, 1).reshape(shape) - values) * amount
    if fixed is not None:
        out[fixed] = values[fixed]
    return out


def boundary(tris):
    e = np.sort(np.concatenate([tris[:, [0, 1]], tris[:, [1, 2]], tris[:, [2, 0]]]), axis=1)
    u, c = np.unique(e, axis=0, return_counts=True)
    return np.unique(u[c == 1])


def tree(pos, tris):
    return BVHTree.FromPolygons([Vector(p) for p in pos], [tuple(int(i) for i in t) for t in tris])


def push_out(pos, bvh, gap):
    gap = np.broadcast_to(gap, len(pos))
    out = pos.copy()
    for i, p in enumerate(pos):
        q, n, _t, _d = bvh.find_nearest(Vector(p))
        d = (Vector(p) - q).dot(n)
        if d < gap[i]:
            out[i] = np.array(q + n * float(gap[i]))
    return out


class Pattern:
    """Patró de tela: malla, pesos i vora fixada."""

    def __init__(self, body, keep, gap, relax=40, edge=0.024):
        self.body = body
        face = keep[body.tris].all(axis=1)
        used = np.unique(body.tris[face])
        remap = np.full(len(body.pos), -1)
        remap[used] = np.arange(len(used))
        tris = remap[body.tris[face]]
        pos, joints, weights = body.pos[used], body.joints[used], body.weights[used]
        self.tris = tris
        self.edges, self.degree = neighbours(tris, len(pos))
        rim = boundary(tris)
        dense = np.zeros((len(pos), len(body.bones)))
        np.add.at(dense, (np.arange(len(pos))[:, None], joints), weights)
        # Tela tensada: es relaxa i es torna a treure del cos fins que fa ponts
        # entre els músculs en lloc de resseguir-los.
        gap = np.broadcast_to(gap(pos) if callable(gap) else gap, len(pos))
        skin = tree(body.pos, body.tris)
        pos = pos + body.normal[used] * gap[:, None]
        for i in range(relax):
            pos = laplacian(pos, self.edges, self.degree, 0.6, rim)
            if i % 4 == 3:
                pos = push_out(pos, skin, gap)
        pos = push_out(pos, skin, gap)
        for _ in range(6):
            dense = laplacian(dense, self.edges, self.degree, 0.5)
        order, w = top_four(dense)
        self.pos, self.tris = even_mesh(pos, tris, edge)
        self.joints, self.weights = nearest_weights(self.pos, pos, tris, order, w, len(body.bones))


    def add_skirt(self, length, flare, edge=0.030, follow=0.75):
        """Allarga la vora de baix amb un tub que envolta les dues cames (abrics i faldilles)."""
        body = self.body
        loop = hem_loop(self.pos, self.tris)
        ring = self.pos[loop]
        middle = ring.mean(axis=0)
        flat = ring[:, [0, 2]] - middle[[0, 2]]
        angle = np.arctan2(flat[:, 1], flat[:, 0])
        aim = np.stack([np.cos(angle), np.sin(angle)], axis=1)
        wide = np.array([(flat @ d).max() for d in aim])        # Radi de l'envolupant convexa.
        own = np.linalg.norm(flat, axis=1)
        skin = tree(body.pos, body.tris)
        dense = np.zeros((len(self.pos), len(body.bones)))
        np.add.at(dense, (np.arange(len(self.pos))[:, None], self.joints), self.weights)
        bone = body.bones.index
        knee = body.joint["calf_l"][1]
        rows, tris, weights, last = [], [], [], loop
        steps = max(int(round(length / edge)), 1)
        for k in range(1, steps + 1):
            down = k * length / steps
            r = own + (wide * 0.96 - own) * smooth(0.0, 0.12, down) + flare * down
            p = np.empty((len(loop), 3))
            p[:, [0, 2]] = middle[[0, 2]] + aim * r[:, None]
            p[:, 1] = ring[:, 1] + (middle[1] - ring[:, 1]) * smooth(0.0, 0.15, down) - down
            p = push_out(p, skin, 0.012)
            side = smooth(-0.10, 0.10, p[:, 0])
            leg = follow * smooth(0.0, 0.30, down)
            low = 0.45 * smooth(knee + 0.10, knee - 0.12, p[:, 1])
            w = np.zeros((len(loop), len(body.bones)))
            w[:, bone("pelvis")] = 1.0 - leg
            for bone_side, share in (("_l", side), ("_r", 1.0 - side)):
                w[:, bone("thigh" + bone_side)] = leg * share * (1.0 - low)
                w[:, bone("calf" + bone_side)] = leg * share * low
            mix = float(smooth(0.0, 0.10, down))
            weights.append(dense[loop] * (1.0 - mix) + w * mix)
            here = len(self.pos) + (k - 1) * len(loop) + np.arange(len(loop))
            a, b = np.roll(last, -1), np.roll(here, -1)
            tris += [np.stack([last, here, a], axis=1), np.stack([a, here, b], axis=1)]
            rows.append(p)
            last = here
        faces = np.concatenate(tris)
        self.pos = np.concatenate([self.pos] + rows)
        # Que els triangles nous mirin cap enfora com els altres.
        n = np.cross(self.pos[faces[:, 1]] - self.pos[faces[:, 0]], self.pos[faces[:, 2]] - self.pos[faces[:, 0]])
        out = self.pos[faces].mean(axis=1) - middle
        if (n[:, 0] * out[:, 0] + n[:, 2] * out[:, 2]).mean() < 0.0:
            faces = faces[:, ::-1]
        self.tris = np.concatenate([self.tris, faces])
        self.joints, self.weights = top_four(np.concatenate([dense] + weights))


def hem_loop(pos, tris):
    """Vèrtexs, en ordre, de la vora oberta més baixa del tronc."""
    e = np.sort(np.concatenate([tris[:, [0, 1]], tris[:, [1, 2]], tris[:, [2, 0]]]), axis=1)
    u, c = np.unique(e, axis=0, return_counts=True)
    link = {}
    for a, b in u[c == 1]:
        link.setdefault(int(a), []).append(int(b))
        link.setdefault(int(b), []).append(int(a))
    best, score = None, 1e9
    left = set(link)
    while left:
        start = left.pop()
        loop, prev, at = [start], None, start
        while True:
            ahead = [n for n in link[at] if n != prev and n in left]
            if not ahead:
                break
            prev, at = at, ahead[0]
            left.discard(at)
            loop.append(at)
        p = pos[loop]
        if len(loop) > 12 and abs(p[:, 0].mean()) < 0.06 and p[:, 1].mean() < score:
            best, score = np.array(loop), p[:, 1].mean()
    return best


def even_mesh(pos, tris, edge, rounds=5):
    """Refà la malla amb arestes d'uns `edge` metres. Sense això, on el cos té la
    malla més densa (mugrons, melic, aixelles) la tela s'arruga com un nus."""
    skin = tree(pos, tris)
    bm = bmesh.new()
    vs = [bm.verts.new(p) for p in pos]
    for t in tris:
        bm.faces.new([vs[i] for i in t])
    for _ in range(rounds):
        long = [e for e in bm.edges if e.calc_length() > edge * 1.35]
        if long:
            bmesh.ops.subdivide_edges(bm, edges=long, cuts=1)
            bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])
        # Es col·lapsen les curtes, per tandes que no es toquin.
        for _k in range(12):
            busy, short = set(), []
            for e in sorted(bm.edges, key=lambda e: e.calc_length()):
                if e.calc_length() > edge * 0.72:
                    break
                a, b = e.verts
                if a in busy or b in busy or a.is_boundary != b.is_boundary:
                    continue
                short.append(e)
                for v in (a, b):
                    busy.update(o for k in v.link_edges for o in k.verts)
            if not short:
                break
            bmesh.ops.collapse(bm, edges=short)
        bmesh.ops.beautify_fill(bm, faces=bm.faces, edges=[e for e in bm.edges if not e.is_boundary])
        inner = [v for v in bm.verts if not v.is_boundary]
        for _k in range(2):
            bmesh.ops.smooth_vert(bm, verts=inner, factor=0.5, use_axis_x=True, use_axis_y=True, use_axis_z=True)
        for v in inner:
            v.co = skin.find_nearest(v.co)[0]
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    bm.verts.index_update()
    out = np.array([v.co[:] for v in bm.verts])
    faces = np.array([[v.index for v in f.verts] for f in bm.faces])
    bm.free()
    return out, faces


def nearest_weights(pos, src, tris, joints, weights, bones):
    """Pesos de la superfície `src` al punt més proper (4 ossos per vèrtex)."""
    dense = np.zeros((len(src), bones))
    np.add.at(dense, (np.arange(len(src))[:, None], joints), weights)
    bvh = tree(src, tris)
    out = np.empty((len(pos), bones))
    for i, p in enumerate(pos):
        q, _n, t, _d = bvh.find_nearest(Vector(p))
        out[i] = barycentric(np.array(q), src[tris[t]]) @ dense[tris[t]]
    return top_four(out)


def barycentric(q, tri):
    a, b, c = tri
    v0, v1, v2 = b - a, c - a, q - a
    d00, d01, d11, d20, d21 = v0 @ v0, v0 @ v1, v1 @ v1, v2 @ v0, v2 @ v1
    den = max(d00 * d11 - d01 * d01, 1e-14)
    v, w = (d11 * d20 - d01 * d21) / den, (d00 * d21 - d01 * d20) / den
    out = np.clip(np.array([1.0 - v - w, v, w]), 0.0, 1.0)
    return out / out.sum()


def top_four(dense):
    order = np.argsort(-dense, axis=1)[:, :4]
    w = np.take_along_axis(dense, order, axis=1)
    return order, w / np.maximum(w.sum(axis=1, keepdims=True), 1e-9)


def subdivide(pattern, times):
    """Divideix el patró amb Loop (Blender) i n'interpola els pesos."""
    me = bpy.data.meshes.new("patro")
    me.from_pydata([tuple(p) for p in pattern.pos], [], [tuple(int(i) for i in t) for t in pattern.tris])
    obj = bpy.data.objects.new("patro", me)
    bpy.context.collection.objects.link(obj)
    for k in range(len(pattern.body.bones)):
        obj.vertex_groups.new(name=str(k))
    for v in range(len(pattern.pos)):
        for b, w in zip(pattern.joints[v], pattern.weights[v]):
            if w > 1e-4:
                obj.vertex_groups[int(b)].add([v], float(w), "ADD")
    bpy.context.view_layer.objects.active = obj
    # En quads, la tela no segueix la diagonal dels triangles.
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.join_triangles(bm, faces=bm.faces, angle_face_threshold=0.9, angle_shape_threshold=1.2,
                             cmp_seam=False, cmp_sharp=False, cmp_uvs=False, cmp_vcols=False, cmp_materials=False)
    bm.to_mesh(me)
    bm.free()
    if times:
        sub = obj.modifiers.new("s", "SUBSURF")
        sub.levels = times
        sub.boundary_smooth = "PRESERVE_CORNERS"
        with bpy.context.temp_override(object=obj, active_object=obj):
            bpy.ops.object.modifier_apply(modifier=sub.name)
    me = obj.data
    n = len(me.vertices)
    pos = np.empty(n * 3)
    me.vertices.foreach_get("co", pos)
    joints, weights = np.zeros((n, 4), int), np.zeros((n, 4))
    for i, v in enumerate(me.vertices):
        g = sorted(((e.weight, e.group) for e in v.groups), reverse=True)[:4]
        for k, (w, b) in enumerate(g):
            joints[i, k], weights[i, k] = b, w
    weights /= np.maximum(weights.sum(axis=1, keepdims=True), 1e-9)
    return obj, pos.reshape(-1, 3), joints, weights


def _keys(obj, body, pos, joints, weights):
    """Posa les postures com a shape keys i les anima l'una rere l'altra."""
    obj.shape_key_add(name="Basis", from_mix=False)
    for s in range(1, STEPS + 1):
        key = obj.shape_key_add(name="P%d" % s, from_mix=False)
        key.data.foreach_set("co", body.pose(pos, joints, weights, s).ravel())
        key.slider_max = 1.0
        for at, v in ((s - 1, 0.0), (s, 1.0), (s + 1, 0.0 if s < STEPS else 1.0)):
            key.value = v
            key.keyframe_insert("value", frame=1 + at * MOVE_FRAMES / STEPS)
    action = obj.data.shape_keys.animation_data.action
    curves = getattr(action, "fcurves", None)
    if curves is None:
        curves = [c for layer in action.layers for strip in layer.strips for bag in strip.channelbags for c in bag.fcurves]
    for c in curves:
        for k in c.keyframe_points:
            k.interpolation = "LINEAR"


def tris_of(obj):
    me = obj.data
    me.calc_loop_triangles()
    out = np.empty(len(me.loop_triangles) * 3, int)
    me.loop_triangles.foreach_get("vertices", out)
    return out.reshape(-1, 3)


def simulate(body, pattern, pin, *, grow=0.05, settle=36, subdiv=1, mass=0.25, stiff=12.0, bend=0.3,
             gap=0.006, gravity=1.0, own=True, quality=5, bulk=None, taut=None):
    """Retorna (repòs del patró, tela caiguda en repòs, triangles, pesos)."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.gravity = (0.0, -9.81 * gravity, 0.0)
    scene.frame_start, scene.frame_end = 1, MOVE_FRAMES + settle
    # Només xoca la part del cos que la tela pot tocar, refeta amb malla uniforme i
    # sense detalls petits, que la clavarien. `bulk` hi afegeix gruix (els pantalons
    # que hi ha a sota d'una camisa).
    lo, hi = pattern.pos.min(axis=0) - 0.12, pattern.pos.max(axis=0) + 0.03
    hand = body.part_weight(body.joints, body.weights, HAND) > 0.25
    colliders = []
    for name, (pos, tris, joints, weights) in (("cos", (body.pos, body.tris, body.joints, body.weights)),
                                               ("sabates", body.shoes)):
        near = ((pos > lo) & (pos < hi)).all(axis=1)
        if name == "cos":
            near &= ~hand
        tris = tris[near[tris].all(axis=1)]
        used = np.unique(tris)
        if not len(used):
            continue
        p, t, jo, we = pos[used], np.searchsorted(used, tris), joints[used], weights[used]
        q, u = even_mesh(p, t, 0.026)
        edges, degree = neighbours(u, len(q))
        jo, we = nearest_weights(q, p, t, jo, we, len(body.bones))
        if name == "cos":
            for _ in range(3):
                q = laplacian(q, edges, degree, 0.5, boundary(u))
            if bulk:
                q = q + ge.vertex_normals(q, u) * bulk(q)[:, None]
        colliders.append((name, q, u, jo, we))
    for name, pos, tris, joints, weights in colliders:
        me = bpy.data.meshes.new(name)
        me.from_pydata([tuple(p) for p in pos], [], [tuple(int(i) for i in t) for t in tris])
        obj = bpy.data.objects.new(name, me)
        scene.collection.objects.link(obj)
        _keys(obj, body, pos, joints, weights)
        col = obj.modifiers.new("col", "COLLISION")
        obj.collision.thickness_outer = gap
        obj.collision.thickness_inner = 0.02
        obj.collision.cloth_friction = 12.0
        obj.collision.use_culling = False
        assert col
    obj, pos, joints, weights = subdivide(pattern, subdiv)
    group = obj.vertex_groups.new(name="pin")
    for i, w in enumerate(pin(pos)):
        if w > 0.0:
            group.add([i], float(w), "REPLACE")
    _keys(obj, body, pos, joints, weights)
    mod = obj.modifiers.new("tela", "CLOTH")
    s = mod.settings
    s.quality, s.mass = quality, mass
    s.tension_stiffness = s.compression_stiffness = stiff
    s.shear_stiffness = stiff * 0.5
    s.bending_stiffness = bend
    s.tension_damping = s.compression_damping = 8.0
    s.shear_damping = 8.0
    s.bending_damping = 0.8
    s.air_damping = 3.0
    s.vertex_group_mass = "pin"
    s.pin_stiffness = 1.0
    if taut:
        # Al coll i a les espatlles no hi sobra tela: hi quedaria un frunzit de brusa.
        fit = obj.vertex_groups.new(name="just")
        for i, w in enumerate(taut(pos)):
            if w > 0.0:
                fit.add([i], float(w), "REPLACE")
        s.vertex_group_shrink = "just"
        s.shrink_max = 0.0
    s.shrink_min = -grow
    c = mod.collision_settings
    c.collision_quality = 3
    c.distance_min = 0.003
    c.use_self_collision = own
    c.self_distance_min = 0.003
    mod.point_cache.frame_start, mod.point_cache.frame_end = 1, scene.frame_end
    for f in range(1, scene.frame_end + 1):
        scene.frame_set(f)
    ev = obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
    out = np.empty(len(ev.vertices) * 3)
    ev.vertices.foreach_get("co", out)
    out, tris = out.reshape(-1, 3), tris_of(obj)
    return pos, clear_of_body(out, tris, body), tris, joints, weights


def clear_of_body(pos, tris, body, gap=0.005):
    """Treu la tela del cos de debò (el que ha xocat era més gruixut de malla) i
    reparteix el desplaçament perquè no hi quedi un esglaó."""
    skin = tree(body.pose(body.pos, body.joints, body.weights), body.tris)
    edges, degree = neighbours(tris, len(pos))
    for _ in range(3):
        move = push_out(pos, skin, gap) - pos
        spread = move
        for _k in range(3):
            spread = laplacian(spread, edges, degree, 0.6)
        size = np.linalg.norm(move, axis=1, keepdims=True)
        pos = pos + np.where(size > np.linalg.norm(spread, axis=1, keepdims=True), move, spread)
    return pos
