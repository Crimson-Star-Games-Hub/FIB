"""Imatgeria: Crist crucificat, Mare de Déu i Sagrat Cor.

Els cossos surten del model humà del joc (`assets/models/characters/`, MakeHuman
CC0): es posa la postura amb l'esquelet i es redueix fins a semblar talla
policromada. Les túniques i els mantells es generen aquí.
"""
import os
from math import cos, pi, sin, tau

import bmesh
import bpy
from mathutils import Vector, noise

import mansion_builder_lib as L
from furn_lib import P, add, group, pipe
from pilot_car import loft, new_object

CHAR = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "characters"))
CHILD = {"clavicle": "upperarm", "upperarm": "lowerarm", "lowerarm": "hand", "hand": "middle_01", "thigh": "calf",
         "calf": "foot", "foot": "ball", "spine_01": "spine_03", "spine_03": "neck_01", "neck_01": "head"}


def body(who, aims, keep, head_rot=(0, 0, 0)):
    """Importa el cos, apunta els ossos [(os, direcció)] i retorna les malles posades."""
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(CHAR, who + ".glb"))
    new = [o for o in bpy.data.objects if o not in before]
    arm = next(o for o in new if o.type == "ARMATURE")
    if arm.animation_data:
        arm.animation_data_clear()
    pb = arm.pose.bones
    for b in pb:
        b.matrix_basis.identity()
    bpy.context.view_layer.update()
    for name, direction in aims:
        stem = name[:-2] if name[-2:] in ("_l", "_r") else name
        kid = CHILD[stem] + (name[-2:] if name[-2:] in ("_l", "_r") else "")
        cur = pb[kid].head - pb[name].head
        q = cur.rotation_difference(Vector(direction)).to_matrix().to_4x4()
        h = pb[name].head.copy()
        from mathutils import Matrix
        pb[name].matrix = Matrix.Translation(h) @ q @ Matrix.Translation(-h) @ pb[name].matrix
        bpy.context.view_layer.update()
    from mathutils import Euler, Matrix
    h = pb["head"].head.copy()
    pb["head"].matrix = Matrix.Translation(h) @ Euler(head_rot).to_matrix().to_4x4() @ Matrix.Translation(-h) @ pb["head"].matrix
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    out = {}
    for o in new:
        if o.type == "MESH" and o.name.split(".")[0] in keep:
            me = bpy.data.meshes.new_from_object(o.evaluated_get(dg), depsgraph=dg)
            me.transform(o.matrix_world)
            obj = bpy.data.objects.new(o.name.split(".")[0], me)
            out[o.name.split(".")[0]] = obj
    joints = {b.name: arm.matrix_world @ b.head for b in pb}
    for o in new:
        bpy.data.objects.remove(o, do_unlink=True)
    for o in out.values():
        bpy.context.scene.collection.objects.link(o)
    return out, joints


def carve(obj, mat, tris, voxel=0.0, cut=None, smooth=2):
    """Talla: retalla, fon en un sol volum si cal i redueix."""
    me = obj.data
    for layer in list(me.uv_layers):
        me.uv_layers.remove(layer)
    for ca in list(me.color_attributes):
        me.color_attributes.remove(ca)
    if cut:
        bm = bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if cut(v.co)], context="VERTS")
        bm.to_mesh(me)
        bm.free()
    if voxel:
        m = obj.modifiers.new("Gruix", "SOLIDIFY")
        m.thickness, m.offset = voxel * 1.6, 0
        m = obj.modifiers.new("Volum", "REMESH")
        m.mode, m.voxel_size = "VOXEL", voxel
    if smooth:
        m = obj.modifiers.new("Suau", "SMOOTH")
        m.factor, m.iterations = 0.5, smooth
    L._apply_mods(obj)
    now = sum(len(q.vertices) - 2 for q in obj.data.polygons)
    if now > tris:
        m = obj.modifiers.new("Menys", "DECIMATE")
        m.ratio = tris / now
        L._apply_mods(obj)
    L._assign(obj, mat)
    for q in obj.data.polygons:
        q.material_index = 0
    L._shade(obj, 75.0)
    return add(obj)


def drape(rows, mat, folds=11, amp=0.02, seed=0, n=72, open_=0.0, thick=0.008, bend=None):
    """Túnica: anells [(z, centre x, centre y, rx, ry)] amb plecs que creixen cap avall."""
    bm, rings = bmesh.new(), []
    top, low = rows[0][0], rows[-1][0]
    steps = []
    for (a, b) in zip(rows, rows[1:]):
        for i in range(4):
            t = i / 4
            steps.append([a[k] + (b[k] - a[k]) * t for k in range(5)])
    steps.append(list(rows[-1]))
    span = tau - open_
    for z, cx, cy, rx, ry in steps:
        g = ((top - z) / (top - low)) ** 0.8
        ring = []
        for i in range(n + (1 if open_ else 0)):
            a = -pi / 2 + open_ / 2 + span * i / n
            w = noise.noise(Vector((cos(a) * 2.2 + seed, sin(a) * 2.2, z * 1.5)))
            f = sin(a * folds + w * 2.4 + z * 1.3)
            f = (abs(f) ** 0.7) * (1 if f > 0 else -1)
            d = amp * g * f + 0.012 * w
            q = Vector((cx + cos(a) * (rx + d), cy + sin(a) * (ry + d), z))
            ring.append(bm.verts.new(bend(q) if bend else q))
        rings.append(ring)
    for r, s in zip(rings, rings[1:]):
        m = len(r)
        for i in range(m if not open_ else m - 1):
            bm.faces.new((r[i], r[(i + 1) % m], s[(i + 1) % m], s[i]))
    obj = new_object(bm, "Tunica", mat)
    md = obj.modifiers.new("Gruix", "SOLIDIFY")
    md.thickness, md.offset = thick, -1
    L._apply_mods(obj)
    L._shade(obj, 80.0)
    return add(obj)


def sleeve(a, b, r0, r1, mat, seed=0):
    """Màniga ampla entre dos punts, amb plecs."""
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    side = d.cross(Vector((0, 0, 1))).normalized()
    up = side.cross(d)
    bm, rings = bmesh.new(), []
    for i in range(9):
        t = i / 8
        r = r0 + (r1 - r0) * t ** 1.3
        c = a.lerp(b, t) - up * 0.03 * t
        rings.append([bm.verts.new(c + (side * cos(q) + up * sin(q) * (1.0 + 0.25 * t)) * (r + 0.010 * t * sin(q * 5 + seed + t * 4))) for q in [tau * k / 28 for k in range(28)]])
    for r, s in zip(rings, rings[1:]):
        for k in range(28):
            bm.faces.new((r[k], r[(k + 1) % 28], s[(k + 1) % 28], s[k]))
    obj = new_object(bm, "Maniga", mat)
    md = obj.modifiers.new("Gruix", "SOLIDIFY")
    md.thickness = 0.01
    L._apply_mods(obj)
    L._shade(obj, 80.0)
    return add(obj)


def foot(knee, ankle, ball, side, mat):
    """Peu nu: el cos del joc no en té perquè sempre va calçat.

    `side` és +1 per a l'esquerre (dit gros cap a -X) i -1 per al dret.
    """
    d = (ball - ankle).normalized()
    up = (Vector((0, -1, 0)) - d * Vector((0, -1, 0)).dot(d)).normalized()
    across = d.cross(up).normalized()
    if across.x < 0:
        across = -across
    inner = across * -side
    length = (ball - ankle).length
    start = len(P)

    def spot(f, u, s):
        return ankle + d * f + up * u + inner * s
    ring_at = [(-0.050, 0.004, 0.034, 0.036), (-0.010, -0.004, 0.036, 0.040), (0.030, -0.006, 0.037, 0.036), (length * 0.55, -0.010, 0.040, 0.027),
               (length * 0.85, -0.016, 0.045, 0.021), (length + 0.012, -0.020, 0.045, 0.016), (length + 0.030, -0.022, 0.040, 0.011)]
    add(loft([[spot(f, u + ry * sin(tau * i / 16), rx * cos(tau * i / 16)) for i in range(16)] for f, u, rx, ry in ring_at], "Peu", mat))
    add(L.sphere(0.032, tuple(spot(-0.012, -0.034, 0)), mat_name=mat, segments=14, rings=8))
    for i in range(5):
        s = 0.034 - 0.0172 * i
        r = (0.0125, 0.0092, 0.0088, 0.0082, 0.0078)[i]
        reach = (0.060, 0.063, 0.057, 0.050, 0.041)[i]
        pipe([spot(length - 0.005, -0.017, s * 0.96), spot(length + reach * 0.6, -0.018, s), spot(length + reach, -0.024, s * 1.02)], r, mat, 0.01, 10)
        add(L.sphere(r * 1.06, tuple(spot(length + reach, -0.024, s * 1.02)), mat_name=mat, segments=10, rings=6))
    shin = (knee - ankle).normalized()
    pipe([ankle - shin * 0.012, ankle + shin * 0.06, ankle + shin * 0.135], 0.034, mat, 0, 16, 1, 0.031)
    parts = P[start:]
    del P[start:]
    for o in bpy.context.selected_objects:
        o.select_set(False)
    for o in parts:
        o.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    obj = parts[0]
    m = obj.modifiers.new("Volum", "REMESH")
    m.mode, m.voxel_size = "VOXEL", 0.0042
    return carve(obj, mat, 1500, smooth=3)


def corpus(scale=1.0, skin="MAT_FnPolychrome", cloth="MAT_FnGesso", tris=7000):
    """Crist a la creu; l'origen queda al centre dels braços, a la creu."""
    meshes, j = body("base_male", [
        ("spine_01", (0.03, -0.10, 1)), ("clavicle_l", (1, 0.05, 0.42)), ("clavicle_r", (-1, 0.05, 0.42)),
        ("upperarm_l", (1, 0.10, 0.36)), ("upperarm_r", (-1, 0.10, 0.36)), ("lowerarm_l", (1, 0.06, 0.30)), ("lowerarm_r", (-1, 0.06, 0.30)),
        ("hand_l", (1, -0.10, 0.22)), ("hand_r", (-1, -0.10, 0.22)),
        ("thigh_l", (-0.05, -0.40, -1)), ("thigh_r", (0.09, -0.40, -1)), ("calf_l", (-0.09, 0.42, -1)), ("calf_r", (0.02, 0.40, -1)),
        ("foot_l", (-0.02, -0.45, -1)), ("foot_r", (0.05, -0.45, -1))], ("Body", "HairLong", "BeardFull"), (0.42, 0.16, 0.0))
    hand = (j["hand_l"] + j["hand_r"]) / 2
    m = group((0, 0, 0))
    with group((0, -0.055 * scale, 0), scale=scale):
        with group((0, -(hand.y), -hand.z)):
            carve(meshes["Body"], skin, tris)
            for k, s in (("_l", 1), ("_r", -1)):
                foot(j["calf" + k], j["foot" + k], j["ball" + k], s, skin)
            carve(meshes["HairLong"], "MAT_FnHairCarved", 1800, 0.012, smooth=3)
            carve(meshes["BeardFull"], "MAT_FnHairCarved", 700, 0.007, smooth=1)
            hp = (j["thigh_l"] + j["thigh_r"]) / 2
            drape([(hp.z + 0.10, hp.x, hp.y - 0.005, 0.180, 0.125), (hp.z + 0.02, hp.x, hp.y - 0.01, 0.200, 0.150),
                   (hp.z - 0.10, hp.x, hp.y - 0.05, 0.205, 0.165), (hp.z - 0.22, hp.x, hp.y - 0.09, 0.185, 0.155)], cloth, 9, 0.022, 3, 48)
            pipe([(hp.x + 0.17, hp.y - 0.07, hp.z + 0.06), (hp.x + 0.23, hp.y - 0.10, hp.z - 0.06), (hp.x + 0.20, hp.y - 0.10, hp.z - 0.26)], 0.028, cloth, 0.05, 8, 3, 0.012)
            hd = j["head"]
            for k in range(3):
                pts = [(hd.x + 0.012 + cos(a) * (0.092 + 0.012 * sin(a * 5 + k * 2)), hd.y - 0.055 + sin(a) * (0.112 + 0.01 * cos(a * 4 + k)), hd.z + 0.115 + 0.014 * sin(a * 3 + k * 2.1) + 0.03 * sin(a)) for a in [tau * i / 14 for i in range(15)]]
                pipe(pts, 0.0055, "MAT_FnWalnut", 0.02, 5, 1)
    return m


def madonna():
    """Mare de Déu amb les mans juntes, túnica clara i mantell blau, sobre peanya."""
    meshes, j = body("base_female", [
        ("upperarm_l", (0.35, -0.20, -1)), ("upperarm_r", (-0.35, -0.20, -1)), ("lowerarm_l", (-0.62, -0.85, 0.52)), ("lowerarm_r", (0.62, -0.85, 0.52)),
        ("hand_l", (-0.42, -0.45, 1)), ("hand_r", (0.42, -0.45, 1))], ("Body", "HairLong"), (0.20, 0.0, 0.0))
    chest = j["spine_03"]
    base = 0.50
    with group((0, 0.03, base)):
        low = min(j["lowerarm_l"].z, j["lowerarm_r"].z)
        carve(meshes["Body"], "MAT_FnPolychrome", 5200, cut=lambda c: c.z < low - 0.02 or (c.z < chest.z + 0.17 and c.y > -0.10 and abs(c.x) < 0.30))
        carve(meshes["HairLong"], "MAT_FnHairCarved", 1200, 0.014, smooth=3, cut=lambda c: c.z < j["neck_01"].z - 0.10)
        nk, w = j["neck_01"], j["spine_01"].z
        drape([(nk.z + 0.02, 0, -0.005, 0.062, 0.062), (nk.z - 0.05, 0, -0.01, 0.135, 0.095), (nk.z - 0.12, 0, -0.01, 0.178, 0.115), (w + 0.16, 0, -0.01, 0.158, 0.125),
               (w + 0.02, 0, -0.01, 0.142, 0.115), (w - 0.25, 0, -0.01, 0.205, 0.165), (0.0, 0, -0.02, 0.265, 0.225)], "MAT_FnRobeRose", 9, 0.022, 1, 54)
        for s, side in ((1, "l"), (-1, "r")):
            sleeve(j["upperarm_" + side], j["lowerarm_" + side], 0.070, 0.062, "MAT_FnRobeRose", s)
            sleeve(j["lowerarm_" + side] + (j["upperarm_" + side] - j["lowerarm_" + side]) * 0.12, j["lowerarm_" + side].lerp(j["hand_" + side], 0.86), 0.062, 0.082, "MAT_FnRobeRose", s + 2)
        hd = j["head"]
        drape([(hd.z + 0.185, 0, -0.02, 0.012, 0.012), (hd.z + 0.165, 0, -0.018, 0.072, 0.080), (hd.z + 0.10, 0, -0.005, 0.107, 0.118), (hd.z, 0, 0.012, 0.128, 0.112), (nk.z - 0.05, 0, 0.012, 0.185, 0.130),
               (nk.z - 0.15, 0, 0.005, 0.238, 0.158), (w + 0.05, 0, 0.0, 0.285, 0.185), (w - 0.25, 0, 0.0, 0.300, 0.215), (0.03, 0, 0.0, 0.325, 0.262)], "MAT_FnRobeBlue", 9, 0.026, 5, 60, open_=1.35)
        L_ = [(cos(a) * 0.150, hd.y + 0.10, hd.z + 0.10 + sin(a) * 0.150) for a in [tau * i / 24 for i in range(25)]]
        pipe(L_, 0.008, "MAT_FnGilt", 0.02, 6, 1)
        for i in range(12):
            a = tau * i / 12
            add(L.bar3((cos(a) * 0.150, hd.y + 0.10, hd.z + 0.10 + sin(a) * 0.150), (cos(a) * 0.205, hd.y + 0.10, hd.z + 0.10 + sin(a) * 0.205), 0.010, 0.010, "MAT_FnGilt", 0.002))
    return base


def sacred_heart():
    """Sagrat Cor amb els braços oberts i mantell vermell."""
    meshes, j = body("base_male", [
        ("upperarm_l", (0.75, -0.35, -0.70)), ("upperarm_r", (-0.75, -0.35, -0.70)), ("lowerarm_l", (0.80, -0.62, -0.12)), ("lowerarm_r", (-0.80, -0.62, -0.12)),
        ("hand_l", (0.75, -0.62, -0.16)), ("hand_r", (-0.75, -0.62, -0.16))], ("Body", "HairLong", "BeardFull"), (0.14, 0.0, 0.0))
    with group((0, 0.02, 0.50)):
        nk, w, hd = j["neck_01"], j["spine_01"].z, j["head"]
        hl = abs(j["lowerarm_l"].x) + 0.10
        carve(meshes["Body"], "MAT_FnPolychrome", 5600, cut=lambda c: (c.z < nk.z - 0.06 and abs(c.x) < hl and c.z > 0.16))
        carve(meshes["HairLong"], "MAT_FnHairCarved", 1800, 0.012, smooth=3)
        carve(meshes["BeardFull"], "MAT_FnHairCarved", 700, 0.007, smooth=1)
        drape([(nk.z + 0.01, 0, -0.005, 0.072, 0.072), (nk.z - 0.06, 0, -0.005, 0.165, 0.110), (nk.z - 0.14, 0, -0.005, 0.215, 0.140), (w + 0.15, 0, -0.005, 0.190, 0.145),
               (w, 0, 0.0, 0.180, 0.140), (w - 0.35, 0, 0.0, 0.225, 0.185), (0.02, 0, 0.0, 0.275, 0.225)], "MAT_FnGesso", 9, 0.022, 2, 54)
        for s, side in ((1, "l"), (-1, "r")):
            sleeve(j["upperarm_" + side], j["lowerarm_" + side], 0.090, 0.082, "MAT_FnGesso", s)
            sleeve(j["lowerarm_" + side] + (j["upperarm_" + side] - j["lowerarm_" + side]) * 0.12, j["lowerarm_" + side].lerp(j["hand_" + side], 0.86), 0.082, 0.112, "MAT_FnGesso", s + 2)
        drape([(nk.z - 0.01, 0, 0.012, 0.105, 0.082), (nk.z - 0.07, 0, 0.008, 0.200, 0.128), (nk.z - 0.16, 0, 0.004, 0.246, 0.162), (w + 0.05, 0, 0.0, 0.262, 0.178), (w - 0.35, 0, 0.0, 0.285, 0.218), (0.10, 0, 0.0, 0.322, 0.262)],
              "MAT_FnRobeRed", 8, 0.026, 7, 54, open_=2.3)
        c = Vector((0, -0.152, nk.z - 0.17))
        add(L.sphere(0.034, c, mat_name="MAT_FnRobeRed", scale=(1, 0.5, 1.15), segments=14, rings=10))
        for i in range(10):
            a = tau * i / 10
            add(L.bar3(c + Vector((cos(a) * 0.034, 0, sin(a) * 0.038)), c + Vector((cos(a) * 0.075, 0.004, sin(a) * 0.078)), 0.008, 0.005, "MAT_FnGilt", 0.001))
        pipe([(cos(a) * 0.165, hd.y + 0.12, hd.z + 0.11 + sin(a) * 0.165) for a in [tau * i / 24 for i in range(25)]], 0.009, "MAT_FnGilt", 0.02, 6, 1)


def station():
    """Relleu del viacrucis: Crist amb la creu, enfonsat al fons."""
    meshes, j = body("base_male", [
        ("spine_01", (0.42, -0.12, 1)), ("upperarm_l", (0.62, -0.75, -0.20)), ("upperarm_r", (0.10, -0.85, -0.45)), ("lowerarm_l", (0.10, -0.25, 1)), ("lowerarm_r", (0.65, -0.35, 0.70)),
        ("thigh_l", (0.55, -0.15, -1)), ("calf_l", (-0.30, 0.05, -1)), ("thigh_r", (-0.30, 0.0, -1)), ("calf_r", (-0.62, 0.05, -1))], ("Body", "HairLong"), (0.25, 0.25, 0.7))
    k = 0.30
    with group((-0.03, -0.045, -0.255), scale=k):
        w = j["spine_01"]
        carve(meshes["Body"], "MAT_FnPlasterCast", 2200)
        carve(meshes["HairLong"], "MAT_FnPlasterCast", 700, 0.016, smooth=2)
        nk = j["neck_01"]

        def bend(q):
            t = max(0.0, (q.z - w.z) / (nk.z - w.z))
            return Vector((q.x + (nk.x - w.x) * t + w.x, q.y + (nk.y - w.y) * t + w.y, q.z))
        drape([(nk.z - 0.03, 0, 0, 0.10, 0.10), (nk.z - 0.12, 0, 0, 0.20, 0.15), (w.z, 0, 0, 0.18, 0.15), (w.z - 0.4, 0.02, 0, 0.27, 0.19), (0.25, 0.0, 0, 0.38, 0.22)], "MAT_FnPlasterCast", 9, 0.025, 4, 44, bend=bend)
        for a, b in (((-0.72, -0.10, 0.72), (0.56, -0.16, 1.80)), ((0.50, -0.14, 1.20), (-0.02, -0.14, 1.88))):
            add(L.bar3(a, b, 0.12, 0.10, "MAT_FnPlasterCast", 0.012))


_ = P
