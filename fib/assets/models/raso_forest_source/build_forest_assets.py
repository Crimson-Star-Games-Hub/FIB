"""Genera els arbres i arbustos realistes del bosc perimetral d'El Raso.

Models de baix poligon amb targetes de fulla/agulla amb alfa (textures CC0 de
Poly Haven, empaquetades a `assets/models/raso_forest/textures/`). Cada arbre
te dues superficies: escorca (tubs) i fullatge (targetes UV). Els materials
finals s'apliquen al joc des de `scripts/raso_forest.gd` pel nom MAT_*.

Execucio: blender --background --python build_forest_assets.py
"""
import math
import os
import random

import bpy
from mathutils import Euler, Vector

OUT_DIR = r"F:\FIB\fib\assets\models\raso_forest"
os.makedirs(OUT_DIR, exist_ok=True)


def make_mat(name, color):
    m = bpy.data.materials.get(name)
    if m is None:
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        bsdf = m.node_tree.nodes.get("Principled BSDF")
        if bsdf is not None:
            bsdf.inputs["Base Color"].default_value = (*color, 1.0)
            bsdf.inputs["Roughness"].default_value = 0.85
    return m


class MeshData:
    def __init__(self):
        self.verts = []
        self.faces = []
        self.face_mats = []
        self.face_uvs = []

    def add_face(self, idxs, mat, uvs):
        self.faces.append(tuple(idxs))
        self.face_mats.append(mat)
        self.face_uvs.append(uvs)

    def add_vertex(self, p):
        self.verts.append(tuple(p))
        return len(self.verts) - 1


def tube(md, points, radii, sides, mat, u_repeat=1.0, v_scale=0.35):
    """Tub suau al llarg d'una polilinia amb UVs per a l'escorca."""
    n = len(points)
    if n < 2:
        return
    tangents = []
    for i in range(n):
        if i == 0:
            t = points[1] - points[0]
        elif i == n - 1:
            t = points[-1] - points[-2]
        else:
            t = points[i + 1] - points[i - 1]
        if t.length < 1e-6:
            t = Vector((0, 0, 1))
        tangents.append(t.normalized())
    ref = Vector((1, 0, 0))
    if abs(tangents[0].dot(ref)) > 0.9:
        ref = Vector((0, 1, 0))
    normal = tangents[0].cross(ref).normalized()
    rings = []
    dist = 0.0
    ring_v = []
    prev = points[0]
    for i, (p, r) in enumerate(zip(points, radii)):
        if i > 0:
            dist += (p - prev).length
            prev = p
        t = tangents[i]
        normal = normal - t * normal.dot(t)
        if normal.length < 1e-5:
            ref = Vector((1, 0, 0)) if abs(t.x) < 0.8 else Vector((0, 1, 0))
            normal = t.cross(ref)
        normal.normalize()
        binormal = t.cross(normal).normalized()
        ring = []
        for j in range(sides):
            a = 2.0 * math.pi * float(j) / float(sides)
            off = normal * (math.cos(a) * r) + binormal * (math.sin(a) * r)
            ring.append(md.add_vertex(p + off))
        rings.append(ring)
        ring_v.append(dist * v_scale)
    for i in range(n - 1):
        for j in range(sides):
            j2 = (j + 1) % sides
            a = rings[i][j]
            b = rings[i][j2]
            c = rings[i + 1][j2]
            d = rings[i + 1][j]
            u0 = float(j) / float(sides) * u_repeat
            u1 = float(j + 1) / float(sides) * u_repeat
            uvs = [(u0, ring_v[i]), (u1, ring_v[i]), (u1, ring_v[i + 1]), (u0, ring_v[i + 1])]
            md.add_face((a, b, c, d), mat, uvs)
    tip_p = points[-1] + tangents[-1] * max(radii[-1] * 1.5, 0.01)
    tip = md.add_vertex(tip_p)
    for j in range(sides):
        j2 = (j + 1) % sides
        uvs = [(float(j) / sides * u_repeat, ring_v[-1]),
               (float(j + 1) / sides * u_repeat, ring_v[-1]),
               (float(j + 0.5) / sides * u_repeat, ring_v[-1] + 0.05)]
        md.add_face((rings[-1][j], rings[-1][j2], tip), mat, uvs)


def card(md, center, width, height, yaw, pitch, roll, cell, flip=False, mat=1):
    """Targeta plana amb UV d'una cella 2x2 de l'atles (fila 0 = dalt)."""
    e = Euler((pitch, roll, yaw), "XYZ")
    rot = e.to_matrix()
    hw, hh = width * 0.5, height * 0.5
    local = [Vector((-hw, 0, -hh)), Vector((hw, 0, -hh)),
             Vector((hw, 0, hh)), Vector((-hw, 0, hh))]
    idx = [md.add_vertex(center + rot @ p) for p in local]
    col = cell % 2
    row = cell // 2
    v_top = 1.0 - row * 0.5
    v_bot = v_top - 0.5
    u0 = col * 0.5
    u1 = u0 + 0.5
    if flip:
        u0, u1 = u1, u0
    uvs = [(u0, v_bot), (u1, v_bot), (u1, v_top), (u0, v_top)]
    md.add_face(idx, mat, uvs)


def lod_name(base, lod):
    return base if lod == 0 else "%s_LOD%d" % (base, lod)


def lod_sides(sides, lod, min_sides=3):
    """Menys costats de tub a les còpies simplificades."""
    if lod <= 0:
        return sides
    if lod == 1:
        return max(min_sides, sides - 2)
    return max(min_sides, sides - 3)


def emit_cards(fol, specs, lod):
    """Targetes de fulla segons el nivell de detall.

    Les posicions i el llavor són les mateixes que al model complet; els
    nivells reduïts conserven una de cada 3 (LOD1) o 1 de cada 5 (LOD2)
    targetes i les engrandeixen per mantenir la cobertura de la copa.
    """
    if lod <= 0:
        selected = specs
        scale = 1.0
    elif lod == 1:
        selected = specs[::3]
        scale = 1.45
    else:
        selected = specs[::5]
        scale = 2.0
    for center, w, h, yaw, pitch, roll, cell, flip in selected:
        card(fol, center, w * scale, h * scale, yaw, pitch, roll, cell, flip, 1)


def pipe_tube(md, pts, radii, sides, lod, u_repeat=1.0, v_scale=0.4):
    """Tub amb menys costats i trams als nivells de detall reduïts."""
    if lod > 0:
        n = len(pts)
        if lod == 1:
            if n >= 8:
                idxs = [0, 2, 4, 6, n - 1]
            elif n == 5:
                idxs = [0, 2, 4]
            elif n == 4:
                idxs = [0, 2, 3]
            elif n == 3:
                idxs = [0, 2]
            else:
                idxs = [0, n - 1]
        else:
            if n >= 8:
                idxs = [0, 4, n - 1]
            elif n == 5:
                idxs = [0, 4]
            elif n == 4:
                idxs = [0, 3]
            elif n == 3:
                idxs = [0, 2]
            else:
                idxs = [0, n - 1]
        pts = [pts[i] for i in idxs]
        radii = [radii[i] for i in idxs]
    tube(md, pts, radii, lod_sides(sides, lod, 3), 0, u_repeat=u_repeat, v_scale=v_scale)


def curved_branch(start, direction, length, segments, curve_up=0.0):
    pts = [start.copy()]
    d = direction.normalized()
    p = start.copy()
    for i in range(segments):
        t = float(i + 1) / float(segments)
        d = (d + Vector((0, 0, curve_up * t))).normalized()
        p = p + d * (length / float(segments))
        pts.append(p.copy())
    return pts


def computed_normals(md):
    acc = [Vector((0, 0, 0)) for _ in md.verts]
    for face in md.faces:
        if len(face) < 3:
            continue
        a = Vector(md.verts[face[0]])
        b = Vector(md.verts[face[1]])
        c = Vector(md.verts[face[2]])
        n = (b - a).cross(c - a)
        for i in face:
            acc[i] += n
    out = []
    for n in acc:
        if n.length > 1e-8:
            out.append(n.normalized())
        else:
            out.append(Vector((0, 0, 1)))
    return out


def apply_foliage_normals(normals, start_index, md, axis_center):
    cx, cy, cz = axis_center
    for i in range(start_index, len(md.verts)):
        x, y, z = md.verts[i]
        v = Vector((x - cx, y - cy, (z - cz) * 0.35 + 1.2))
        if v.length < 1e-4:
            v = Vector((0, 0, 1))
        normals[i] = v.normalized()


def build_mesh_object(name, md, mats, custom_normals=None):
    # Cap vèrtex no pot quedar per sota del pla del sòl (arrels incloses).
    for i in range(len(md.verts)):
        x, y, z = md.verts[i]
        if z < 0.0:
            md.verts[i] = (x, y, 0.0)
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(md.verts, [], md.faces)
    mesh.update()
    for m in mats:
        mesh.materials.append(m)
    uv = mesh.uv_layers.new(name="UVMap")
    for pi, poly in enumerate(mesh.polygons):
        poly.material_index = md.face_mats[pi]
        poly.use_smooth = True
        uvs = md.face_uvs[pi]
        for k, li in enumerate(poly.loop_indices):
            uv.data[li].uv = uvs[k]
    if custom_normals is not None:
        try:
            mesh.normals_split_custom_set_from_vertices(custom_normals)
        except Exception:
            pass
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return obj


def merge_layers(wood, fol):
    md = MeshData()
    md.verts = wood.verts + fol.verts
    md.faces = wood.faces + [tuple(i + len(wood.verts) for i in f) for f in fol.faces]
    md.face_mats = wood.face_mats + [1] * len(fol.faces)
    md.face_uvs = wood.face_uvs + fol.face_uvs
    return md


# ===========================================================================
#  Pi mediterrani (Pinus halepensis)
# ===========================================================================
def build_pine(lod=0):
    rng = random.Random(1107)
    wood = MeshData()
    fol = MeshData()
    bark = make_mat("MAT_ForestPineBark", (0.24, 0.15, 0.09))
    needles = make_mat("MAT_ForestPineNeedles", (0.20, 0.30, 0.12))

    trunk_pts = []
    trunk_r = []
    for i in range(8):
        t = i / 7.0
        z = 5.9 * t
        x = 0.24 * math.sin(t * 2.2) + 0.05 * math.sin(t * 5.0)
        y = 0.16 * math.sin(t * 1.7 + 0.4)
        trunk_pts.append(Vector((x, y, z)))
        trunk_r.append(0.32 * (1.0 - 0.72 * t) + (0.09 if i == 0 else 0.0))
    pipe_tube(wood, trunk_pts, trunk_r, 8, lod, u_repeat=2.0, v_scale=0.42)

    top = trunk_pts[-1]
    leader = curved_branch(top, Vector((0.25, 0.1, 1.0)), 2.6, 4, curve_up=0.05)
    pipe_tube(wood, leader, [0.10, 0.085, 0.065, 0.045, 0.02], 6, lod, u_repeat=1.5, v_scale=0.42)

    limb_tips = []
    for li in range(6):
        ang = li * (math.tau / 6.0) + rng.uniform(-0.28, 0.28)
        zbase = 3.65 + li * 0.32 + rng.uniform(-0.12, 0.12)
        t_idx = min(int(zbase / 5.9 * 7.0), 6)
        base = trunk_pts[t_idx].copy()
        base.z = zbase
        out_dir = Vector((math.cos(ang), math.sin(ang), rng.uniform(0.12, 0.42))).normalized()
        length = rng.uniform(2.2, 3.1) * (1.0 - 0.06 * (li % 3))
        pts = curved_branch(base, out_dir, length, 4, curve_up=0.12)
        radii = [0.115, 0.095, 0.075, 0.052, 0.032]
        pipe_tube(wood, pts, radii, 6, lod, u_repeat=1.2, v_scale=0.42)
        limb_tips.append(pts[-1])
        limb_tips.append(pts[2])
        limb_tips.append(pts[3])
        for si in range(2):
            t = 0.45 + 0.28 * si + rng.uniform(-0.05, 0.05)
            idx = min(3, max(1, int(t * 4.0)))
            p0 = pts[idx].lerp(pts[min(idx + 1, 4)], t * 4.0 - idx)
            side_ang = ang + (rng.uniform(0.55, 1.05) * (1 if (si + li) % 2 == 0 else -1))
            sdir = Vector((math.cos(side_ang), math.sin(side_ang),
                           rng.uniform(0.18, 0.45))).normalized()
            slen = rng.uniform(1.15, 1.8)
            spts = curved_branch(p0, sdir, slen, 3, curve_up=0.11)
            if lod < 2:
                pipe_tube(wood, spts, [0.05, 0.04, 0.028, 0.016], 5, lod, u_repeat=1.0, v_scale=0.42)
            limb_tips.append(spts[-1])
            limb_tips.append(spts[1])

    card_centers = []
    for p in limb_tips:
        for _ in range(3):
            card_centers.append(p + Vector((rng.uniform(-0.4, 0.4), rng.uniform(-0.4, 0.4),
                                            rng.uniform(-0.2, 0.3))))
    crown_c = Vector((0.15, 0.0, 7.05))
    for i in range(155):
        while True:
            u = rng.uniform(-1, 1); v = rng.uniform(-1, 1); w = rng.uniform(-1, 1)
            if 0.12 < u * u + v * v + w * w <= 1.0:
                break
        c = crown_c + Vector((u * 3.25, v * 3.05, w * 1.15))
        if c.z < 5.25:
            c.z += rng.uniform(0.2, 0.7)
        card_centers.append(c)
        if rng.random() < 0.55:
            card_centers.append(c + Vector((rng.uniform(-0.35, 0.35), rng.uniform(-0.35, 0.35),
                                            rng.uniform(-0.15, 0.25))))
    card_specs = []
    for c in card_centers:
        cell = rng.randrange(4)
        h = rng.uniform(1.2, 1.95)
        w = h * rng.uniform(0.68, 0.95)
        if rng.random() < 0.45:
            pitch = rng.choice([-1.0, 1.0]) * rng.uniform(0.85, 1.35)
            roll = rng.uniform(-0.5, 0.5)
        else:
            pitch = rng.uniform(-0.75, 0.75)
            roll = rng.uniform(-0.85, 0.85)
        yaw = rng.uniform(0, math.tau)
        flip = rng.random() < 0.5
        card_specs.append((c, w, h, yaw, pitch, roll, cell, flip))
    emit_cards(fol, card_specs, lod)
    md = merge_layers(wood, fol)
    normals = computed_normals(md)
    apply_foliage_normals(normals, len(wood.verts), md, (0.15, 0.0, 6.9))
    obj = build_mesh_object(lod_name("RF_Pine", lod), md, [bark, needles], normals)
    return obj, len(md.faces)


# ===========================================================================
#  Alzina / roure mediterrani (Quercus ilex)
# ===========================================================================
def build_oak(lod=0):
    rng = random.Random(2303)
    wood = MeshData()
    fol = MeshData()
    bark = make_mat("MAT_ForestOakBark", (0.28, 0.23, 0.18))
    leaves = make_mat("MAT_ForestOakLeaves", (0.19, 0.30, 0.12))

    trunk_pts = []
    trunk_r = []
    for i in range(6):
        t = i / 5.0
        z = 2.7 * t
        x = 0.34 * math.sin(t * 2.6) - 0.12 * math.sin(t * 4.0)
        y = 0.22 * math.sin(t * 2.0 + 0.5)
        trunk_pts.append(Vector((x, y, z)))
        trunk_r.append(0.44 * (1.0 - 0.45 * t) + (0.12 if i == 0 else 0.0))
    pipe_tube(wood, trunk_pts, trunk_r, 9, lod, u_repeat=2.2, v_scale=0.36)
    for ri in range(4):
        ang = ri * math.tau / 4.0 + rng.uniform(-0.25, 0.25)
        d = Vector((math.cos(ang), math.sin(ang), -0.18)).normalized()
        rp = curved_branch(Vector((trunk_pts[0].x, trunk_pts[0].y, 0.32)), d,
                           rng.uniform(0.65, 0.95), 2)
        pipe_tube(wood, rp, [0.16, 0.10, 0.045], 5, lod, u_repeat=1.0, v_scale=0.36)

    tips = []
    for li in range(5):
        ang = li * math.tau / 5.0 + rng.uniform(-0.22, 0.22)
        base = trunk_pts[4].lerp(trunk_pts[5], rng.uniform(0.0, 1.0))
        base.z += rng.uniform(-0.15, 0.2)
        out_dir = Vector((math.cos(ang), math.sin(ang), rng.uniform(0.32, 0.62))).normalized()
        length = rng.uniform(2.4, 3.25)
        pts = curved_branch(base, out_dir, length, 4, curve_up=0.16)
        pipe_tube(wood, pts, [0.18, 0.15, 0.115, 0.082, 0.05], 6, lod, u_repeat=1.4, v_scale=0.36)
        tips.append(pts[-1]); tips.append(pts[2]); tips.append(pts[3])
        for si in range(3):
            t = 0.38 + 0.22 * si + rng.uniform(-0.04, 0.04)
            idx = min(3, max(1, int(t * 4.0)))
            p0 = pts[idx].lerp(pts[min(idx + 1, 4)], t * 4.0 - idx)
            side_ang = ang + (rng.uniform(0.45, 1.0) * (1 if (si + li) % 2 == 0 else -1))
            sdir = Vector((math.cos(side_ang), math.sin(side_ang),
                           rng.uniform(0.15, 0.52))).normalized()
            spts = curved_branch(p0, sdir, rng.uniform(1.1, 1.75), 3, curve_up=0.14)
            if lod < 2:
                pipe_tube(wood, spts, [0.07, 0.052, 0.036, 0.02], 5, lod, u_repeat=1.0, v_scale=0.36)
            tips.append(spts[-1]); tips.append(spts[1])

    centers = []
    for p in tips:
        for _ in range(3):
            centers.append(p + Vector((rng.uniform(-0.32, 0.32), rng.uniform(-0.32, 0.32),
                                       rng.uniform(0.0, 0.38))))
    crown_c = Vector((0.05, 0.0, 4.55))
    for i in range(160):
        while True:
            u = rng.uniform(-1, 1); v = rng.uniform(-1, 1); w = rng.uniform(-1, 1)
            if 0.15 < u * u + v * v + w * w <= 1.0:
                break
        c = crown_c + Vector((u * 3.15, v * 2.95, w * 1.72))
        if c.z < 2.55:
            c.z = rng.uniform(2.65, 3.4)
        centers.append(c)
        if rng.random() < 0.55:
            centers.append(c + Vector((rng.uniform(-0.35, 0.35), rng.uniform(-0.35, 0.35),
                                       rng.uniform(-0.25, 0.25))))
    card_specs = []
    for c in centers:
        cell = rng.randrange(4)
        h = rng.uniform(1.15, 1.8)
        w = h * rng.uniform(0.95, 1.25)
        yaw = rng.uniform(0, math.tau)
        pitch = rng.uniform(-1.0, 1.0)
        roll = rng.uniform(-1.0, 1.0)
        flip = rng.random() < 0.5
        card_specs.append((c, w, h, yaw, pitch, roll, cell, flip))
    emit_cards(fol, card_specs, lod)
    md = merge_layers(wood, fol)
    normals = computed_normals(md)
    apply_foliage_normals(normals, len(wood.verts), md, (0.05, 0.0, 4.2))
    obj = build_mesh_object(lod_name("RF_Oak", lod), md, [bark, leaves], normals)
    return obj, len(md.faces)


# ===========================================================================
#  Xiprer mediterrani (Cupressus sempervirens)
# ===========================================================================
def build_cypress(lod=0):
    rng = random.Random(3709)
    wood = MeshData()
    fol = MeshData()
    bark = make_mat("MAT_ForestCypressBark", (0.25, 0.19, 0.13))
    twigs = make_mat("MAT_ForestCypressTwigs", (0.10, 0.20, 0.09))

    trunk_pts = []
    trunk_r = []
    for i in range(5):
        t = i / 4.0
        z = 3.0 * t
        trunk_pts.append(Vector((0.10 * math.sin(t * 2.5), 0.08 * math.sin(t * 1.9), z)))
        trunk_r.append(0.22 * (1.0 - 0.55 * t) + (0.05 if i == 0 else 0.0))
    pipe_tube(wood, trunk_pts, trunk_r, 7, lod, u_repeat=1.6, v_scale=0.38)

    height = 9.0
    base_z = 0.45
    axis_bend = lambda z: Vector((0.16 * math.sin((z - base_z) / height * 3.2),
                                  0.12 * math.sin((z - base_z) / height * 4.1 + 0.7), 0.0))
    radius_at = lambda t: 0.82 * math.sin(min(1.0, max(0.0, t)) * math.pi) ** 0.72 * (1.0 - 0.18 * t) + 0.10
    card_specs = []
    for i in range(210):
        t = rng.uniform(0.02, 0.98)
        z = base_z + t * height
        ang = rng.uniform(0, math.tau)
        r = radius_at(t) * rng.uniform(0.35, 1.0)
        center = axis_bend(z) + Vector((math.cos(ang) * r, math.sin(ang) * r, z))
        cell = rng.randrange(4)
        h = rng.uniform(1.0, 1.55) * (1.15 - 0.25 * abs(t - 0.38))
        w = h * rng.uniform(0.62, 0.88)
        yaw = ang + rng.uniform(-0.8, 0.8)
        pitch = rng.uniform(-0.3, 0.3)
        roll = rng.uniform(-0.45, 0.45)
        flip = rng.random() < 0.5
        card_specs.append((center, w, h, yaw, pitch, roll, cell, flip))
    for i in range(64):
        t = rng.uniform(0.08, 0.92)
        z = base_z + t * height
        ang = rng.uniform(0, math.tau)
        r = radius_at(t) * rng.uniform(0.10, 0.72)
        center = axis_bend(z) + Vector((math.cos(ang) * r, math.sin(ang) * r, z))
        h = rng.uniform(0.8, 1.25)
        yaw = rng.uniform(0, math.tau)
        pitch = rng.uniform(0.7, 1.35)
        roll = rng.uniform(-0.4, 0.4)
        cell = rng.randrange(4)
        flip = rng.random() < 0.5
        card_specs.append((center, h, h, yaw, pitch, roll, cell, flip))
    # El xiprer també fa servir el mateix filtratge de targetes.
    emit_cards(fol, card_specs, lod)
    md = merge_layers(wood, fol)
    normals = computed_normals(md)
    apply_foliage_normals(normals, len(wood.verts), md, (0.0, 0.0, 5.0))
    obj = build_mesh_object(lod_name("RF_Cypress", lod), md, [bark, twigs], normals)
    return obj, len(md.faces)


# ===========================================================================
#  Matoll baix del sotabosc
# ===========================================================================
def build_bush(lod=0):
    rng = random.Random(4311)
    wood = MeshData()
    fol = MeshData()
    bark = make_mat("MAT_ForestBushBark", (0.24, 0.20, 0.13))
    leaves = make_mat("MAT_ForestOakLeaves", (0.19, 0.30, 0.12))
    for si in range(3):
        ang = si * math.tau / 3.0 + 0.4
        pts = curved_branch(Vector((0, 0, 0)),
                            Vector((math.cos(ang) * 0.45, math.sin(ang) * 0.45, 0.8)),
                            0.65, 2)
        pipe_tube(wood, pts, [0.035, 0.022, 0.012], 4, lod, u_repeat=1.0, v_scale=0.4)
    centers = []
    for i in range(42):
        while True:
            u = rng.uniform(-1, 1); v = rng.uniform(-1, 1); w = rng.uniform(-1, 1)
            if 0.12 < u * u + v * v + w * w <= 1.0:
                break
        c = Vector((u * 0.8, v * 0.8, 0.60 + w * 0.45))
        centers.append(c)
        if rng.random() < 0.6:
            centers.append(c + Vector((rng.uniform(-0.22, 0.22), rng.uniform(-0.22, 0.22),
                                       rng.uniform(-0.12, 0.12))))
    card_specs = []
    for c in centers:
        h = rng.uniform(0.55, 0.85)
        w = h * rng.uniform(0.9, 1.2)
        yaw = rng.uniform(0, math.tau)
        pitch = rng.uniform(-1.1, 1.1)
        roll = rng.uniform(-1.1, 1.1)
        cell = rng.randrange(4)
        flip = rng.random() < 0.5
        card_specs.append((c, w, h, yaw, pitch, roll, cell, flip))
    emit_cards(fol, card_specs, lod)
    md = merge_layers(wood, fol)
    normals = computed_normals(md)
    apply_foliage_normals(normals, len(wood.verts), md, (0.0, 0.0, 0.5))
    obj = build_mesh_object(lod_name("RF_Bush", lod), md, [bark, leaves], normals)
    return obj, len(md.faces)


def export(obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    path = os.path.join(OUT_DIR, obj.name + ".glb")
    bpy.ops.export_scene.gltf(
        filepath=path, export_format="GLB", use_selection=True,
        export_apply=True, export_yup=True, export_materials="EXPORT",
        export_normals=True, export_tangents=True, export_cameras=False,
        export_lights=False)
    bb = [obj.matrix_world @ Vector(c) for c in obj.bound_box]
    dims = (max(v.x for v in bb) - min(v.x for v in bb),
            max(v.y for v in bb) - min(v.y for v in bb),
            max(v.z for v in bb) - min(v.z for v in bb))
    tris = sum(max(0, len(p.vertices) - 2) for p in obj.data.polygons)
    print("EXPORT %s verts=%d tris=%d dims=%.2fx%.2fx%.2f" % (
        obj.name, len(obj.data.vertices), tris, dims[0], dims[1], dims[2]))


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for builder, lods in ((build_pine, 3), (build_oak, 3), (build_cypress, 3), (build_bush, 2)):
        for lod in range(lods):
            obj, _ = builder(lod)
            export(obj)


if __name__ == "__main__":
    main()
