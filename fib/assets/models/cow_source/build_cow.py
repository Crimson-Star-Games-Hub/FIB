"""Construeix la vaca de la casa ranchera (malla orgànica, esquelet i accions).

Geometria pròpia feta amb Blender 5.2 i bpy. El cos, el coll, el cap, el morro,
les potes, l'anca, l'espatlla i l'arrel de la cua es modelen com a volums
sols que es **uneixen amb un Remesh Voxel** i es suavitzen/descodifiquen en
una sola superfície contínua: així desapareixen les costures i les peces
semblants a cilindres o ovals. La cua i el floc són un loft i manyocs de
brins fins; les peülles són dues ungles en forma de falca (no ovals); els
narius són dues fenedures corbes sobre el morro, i els ulls són ametllats i
integrats amb parpelles fines.

Les textures PBR surten de `prepare_cow_textures.py` (la pell és periòdica,
sense costura) i s'incrusten al GLB; la pell es projecta amb triplanar a
Godot (`RanchCowModel`).

El cap mira cap a +Y de Blender (Godot −Z).
Accions: Idle (4 s), Walk (1,6 s), Graze (5 s) i Death (2,6 s, un sol cop).

Ús:
  python prepare_cow_textures.py
  blender -b --python build_cow.py
"""
import math
import os
import random

import bmesh
import bpy
from mathutils import Quaternion, Vector

SOURCE_DIR = os.path.dirname(os.path.abspath(__file__))
OUT_DIR = os.path.normpath(os.path.join(SOURCE_DIR, "..", "creatures"))
TEX_DIR = os.path.join(SOURCE_DIR, "opt_textures")
OUT_PATH = os.path.join(OUT_DIR, "cow.glb")
FPS = 30

# ===========================================================================
#  Esquelet i paràmetres de modelatge
# ===========================================================================

LEG_SPECS = [
    ("FL", 0.21, 0.46, True, 0.47),
    ("FR", -0.21, 0.46, True, 0.47),
    ("RL", 0.25, -0.55, False, 0.50),
    ("RR", -0.25, -0.55, False, 0.50),
]

bones_def = [
    ("Root", (0.0, 0.0, 0.0), (0.0, 0.0, 0.20), None, False),
    ("Spine", (0.0, -0.58, 1.02), (0.0, 0.18, 1.02), "Root", False),
    ("Chest", (0.0, 0.18, 1.02), (0.0, 0.64, 1.10), "Spine", True),
    ("Neck", (0.0, 0.64, 1.10), (0.0, 0.98, 1.28), "Chest", True),
    ("Head", (0.0, 0.98, 1.28), (0.0, 1.50, 1.25), "Neck", True),
    ("EarL", (0.185, 1.14, 1.43), (0.37, 1.13, 1.36), "Head", False),
    ("EarR", (-0.185, 1.14, 1.43), (-0.37, 1.13, 1.36), "Head", False),
    ("Tail1", (0.0, -0.86, 1.28), (0.0, -1.02, 1.06), "Spine", False),
    ("Tail2", (0.0, -1.02, 1.06), (0.0, -1.06, 0.72), "Tail1", True),
    ("Tail3", (0.0, -1.06, 0.72), (0.0, -1.03, 0.42), "Tail2", True),
]
for _p, _x, _y, _front, _knee in LEG_SPECS:
    _z_top = 0.94 if _front else 0.95
    _dy_knee = 0.015 if _front else -0.045
    _dy_fet = -0.002 if _front else -0.005
    bones_def.append((_p + "_Upper", (_x, _y + 0.01, _z_top),
                      (_x, _y + _dy_knee, _knee), "Chest" if _front else "Spine",
                      False))
    bones_def.append((_p + "_Lower", (_x, _y + _dy_knee, _knee),
                      (_x, _y + _dy_fet, 0.16), _p + "_Upper", True))
    bones_def.append((_p + "_Hoof", (_x, _y + _dy_fet, 0.16),
                      (_x, _y + 0.018, 0.0), _p + "_Lower", True))

BONE_NAMES = [b[0] for b in bones_def]
CONTROLLED = BONE_NAMES


def qx(a):
    return Quaternion((1.0, 0.0, 0.0), a)


def qy(a):
    return Quaternion((0.0, 1.0, 0.0), a)


def qz(a):
    return Quaternion((0.0, 0.0, 1.0), a)


def clamp01(x):
    return max(0.0, min(1.0, x))


def smooth(t):
    t = clamp01(t)
    return t * t * (3.0 - 2.0 * t)


def smoothstep(a, b, x):
    return smooth((x - a) / max(b - a, 1e-6))


def track(t, keys):
    if t <= keys[0][0]:
        return keys[0][1]
    for i in range(len(keys) - 1):
        t0, v0 = keys[i]
        t1, v1 = keys[i + 1]
        if t <= t1:
            u = smooth((t - t0) / max(t1 - t0, 1e-6))
            return v0 + (v1 - v0) * u
    return keys[-1][1]


# ===========================================================================
#  Materials PBR amb textures incrustades
# ===========================================================================

def make_material(name, prefix, rough=0.75, has_normal=True, has_rough=True,
                  constant_rough=None, normal_strength=1.0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Metallic"].default_value = 0.0
    try:
        bsdf.inputs["Specular IOR Level"].default_value = 0.38
    except Exception:
        pass

    def img_node(path, non_color=False):
        img = bpy.data.images.load(path, check_existing=True)
        if non_color:
            img.colorspace_settings.name = "Non-Color"
        node = nt.nodes.new("ShaderNodeTexImage")
        node.image = img
        node.interpolation = "Linear"
        return node

    diff_path = os.path.join(TEX_DIR, prefix + "_diff.jpg")
    if os.path.exists(diff_path):
        diff = img_node(diff_path)
        nt.links.new(diff.outputs["Color"], bsdf.inputs["Base Color"])
    if has_normal and os.path.exists(os.path.join(TEX_DIR, prefix + "_norm.jpg")):
        ntex = img_node(os.path.join(TEX_DIR, prefix + "_norm.jpg"), True)
        nmap = nt.nodes.new("ShaderNodeNormalMap")
        nmap.inputs["Strength"].default_value = normal_strength
        nt.links.new(ntex.outputs["Color"], nmap.inputs["Color"])
        nt.links.new(nmap.outputs["Normal"], bsdf.inputs["Normal"])
    if has_rough and os.path.exists(os.path.join(TEX_DIR, prefix + "_rough.jpg")):
        rtex = img_node(os.path.join(TEX_DIR, prefix + "_rough.jpg"), True)
        nt.links.new(rtex.outputs["Color"], bsdf.inputs["Roughness"])
    else:
        bsdf.inputs["Roughness"].default_value = constant_rough if constant_rough is not None else rough
    return mat


MATS = {}


def build_materials():
    MATS.clear()
    MATS["hide"] = make_material("MAT_CowHide", "cow_hide", rough=0.82, normal_strength=1.0)
    MATS["horn"] = make_material("MAT_CowHorn", "cow_horn", rough=0.5, normal_strength=0.8)
    MATS["hoof"] = make_material("MAT_CowHoof", "cow_hoof", rough=0.62, normal_strength=0.9)
    MATS["udder"] = make_material("MAT_CowUdder", "cow_udder", rough=0.58, normal_strength=0.8)
    MATS["eye"] = make_material("MAT_CowEye", "cow_eye", rough=0.1, has_normal=False,
                                has_rough=False, constant_rough=0.10)


# ===========================================================================
#  Malla: primitives de loft i unió per Remesh Voxel
# ===========================================================================

UNION = []
FINAL_PARTS = []

# ===========================================================================
#  Ajudants de malla
# ===========================================================================

def _new_obj(name, verts, faces, smooth=True):
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(obj)
    if smooth:
        for p in me.polygons:
            p.use_smooth = True
    return obj


def _apply_mod(obj, mod_name):
    bpy.context.view_layer.objects.active = obj
    for o in list(bpy.context.selected_objects):
        o.select_set(False)
    obj.select_set(True)
    bpy.ops.object.modifier_apply(modifier=mod_name)


def _sgn_pow(v, p):
    if v >= 0.0:
        return v ** p
    return -((-v) ** p)


def _ring_xy(z, cx, cy, rx, ry, segs, power=1.0, phase=0.0):
    ring = []
    for k in range(segs):
        a = 2.0 * math.pi * float(k) / float(segs) + phase
        ca, sa = math.cos(a), math.sin(a)
        if abs(power - 1.0) > 1e-5:
            ca = _sgn_pow(ca, power)
            sa = _sgn_pow(sa, power)
        ring.append((cx + rx * ca, cy + ry * sa, z))
    return ring


def _ring_xz(y, cz, rx, rz, segs, belly_scale=0.93):
    ring = []
    for k in range(segs):
        a = 2.0 * math.pi * float(k) / float(segs)
        zz = math.sin(a)
        if zz < 0.0:
            zz *= belly_scale
        ring.append((rx * math.cos(a), y, cz + rz * zz))
    return ring


def _loft_geom(rings, cap_start=True, cap_end=True):
    verts = []
    faces = []
    segs = len(rings[0])
    for ring in rings:
        for pt in ring:
            verts.append(tuple(pt))
    for j in range(len(rings) - 1):
        a0 = j * segs
        b0 = (j + 1) * segs
        for k in range(segs):
            kn = (k + 1) % segs
            faces.append((a0 + k, a0 + kn, b0 + kn, b0 + k))
    if cap_start:
        c = len(verts)
        sx = sum(p[0] for p in rings[0]) / segs
        sy = sum(p[1] for p in rings[0]) / segs
        sz = sum(p[2] for p in rings[0]) / segs
        verts.append((sx, sy, sz))
        for k in range(segs):
            faces.append((c, (k + 1) % segs, k))
    if cap_end:
        c = len(verts)
        last = (len(rings) - 1) * segs
        sx = sum(p[0] for p in rings[-1]) / segs
        sy = sum(p[1] for p in rings[-1]) / segs
        sz = sum(p[2] for p in rings[-1]) / segs
        verts.append((sx, sy, sz))
        for k in range(segs):
            faces.append((c, last + k, last + (k + 1) % segs))
    return verts, faces


def _ellipsoid_geom(center, radii, segs=16, rings=10, rot=None, power=1.0):
    cx, cy, cz = center
    rx, ry, rz = radii
    verts = []
    faces = []

    def xf(lx, ly, lz):
        if abs(power - 1.0) > 1e-5:
            lx = _sgn_pow(lx, power)
            ly = _sgn_pow(ly, power)
            lz = _sgn_pow(lz, power)
        v = Vector((rx * lx, ry * ly, rz * lz))
        if rot is not None:
            v = rot @ v
        return (cx + v.x, cy + v.y, cz + v.z)

    verts.append(xf(0.0, 0.0, 1.0))
    for i in range(1, rings):
        th = math.pi * float(i) / float(rings)
        st, ct = math.sin(th), math.cos(th)
        for j in range(segs):
            ph = 2.0 * math.pi * float(j) / float(segs)
            verts.append(xf(st * math.cos(ph), st * math.sin(ph), ct))
    bi = len(verts)
    verts.append(xf(0.0, 0.0, -1.0))
    for j in range(segs):
        faces.append((0, 1 + j, 1 + (j + 1) % segs))
    for i in range(rings - 2):
        a0 = 1 + i * segs
        b0 = a0 + segs
        for j in range(segs):
            jn = (j + 1) % segs
            faces.append((a0 + j, b0 + j, b0 + jn, a0 + jn))
    last = 1 + (rings - 2) * segs
    for j in range(segs):
        faces.append((bi, last + (j + 1) % segs, last + j))
    return verts, faces


def _tube_geom(points, radii, segs=10, cap=True):
    pts = [Vector(p) for p in points]
    verts = []
    rings = []
    prev_u = None
    for i, p in enumerate(pts):
        if i == 0:
            d = pts[1] - pts[0]
        elif i == len(pts) - 1:
            d = pts[-1] - pts[-2]
        else:
            d = pts[i + 1] - pts[i - 1]
        d.normalize()
        helper = Vector((0.0, 0.0, 1.0)) if abs(d.z) < 0.9 else Vector((1.0, 0.0, 0.0))
        u = d.cross(helper).normalized()
        v = d.cross(u).normalized()
        if prev_u is not None and u.dot(prev_u) < 0.0:
            u = -u
            v = -v
        prev_u = u
        r = radii[i] if isinstance(radii, (list, tuple)) else radii
        ring = []
        for k in range(segs):
            a = 2.0 * math.pi * float(k) / float(segs)
            q = p + u * math.cos(a) * r + v * math.sin(a) * r
            ring.append(len(verts))
            verts.append((q.x, q.y, q.z))
        rings.append(ring)
    faces = []
    for i in range(len(rings) - 1):
        for k in range(segs):
            faces.append((rings[i][k], rings[i][(k + 1) % segs],
                          rings[i + 1][(k + 1) % segs], rings[i + 1][k]))
    if cap:
        c0 = len(verts)
        verts.append(tuple(pts[0]))
        for k in range(segs):
            faces.append((c0, rings[0][(k + 1) % segs], rings[0][k]))
        c1 = len(verts)
        verts.append(tuple(pts[-1]))
        for k in range(segs):
            faces.append((c1, rings[-1][k], rings[-1][(k + 1) % segs]))
    return verts, faces


def _uv_box(obj, scale=0.42):
    me = obj.data
    while len(me.uv_layers) > 0:
        me.uv_layers.remove(me.uv_layers[0])
    uv = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        n = poly.normal
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            if ax >= ay and ax >= az:
                uvc = (co.y * scale, co.z * scale)
            elif ay >= az:
                uvc = (co.x * scale, co.z * scale)
            else:
                uvc = (co.x * scale, co.y * scale)
            uv.data[li].uv = uvc


def _uv_fn(obj, fn):
    me = obj.data
    while len(me.uv_layers) > 0:
        me.uv_layers.remove(me.uv_layers[0])
    uv = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            uv.data[li].uv = fn(co)


def _assign_weights(obj, weights_fn):
    if weights_fn is None:
        return
    obj.vertex_groups.clear()
    for v in obj.data.vertices:
        weights = weights_fn(v.co)
        total = sum(max(0.0, w) for w in weights.values())
        if total <= 1e-6:
            continue
        for bone, w in weights.items():
            if w <= 0.0:
                continue
            vg = obj.vertex_groups.get(bone) or obj.vertex_groups.new(name=bone)
            vg.add([v.index], w / total, "REPLACE")


# ===========================================================================
#  Construcció de la superfície unida (Remesh Voxel)
# ===========================================================================

BODY_STATIONS = [
    # y, center_z, rx, rz
    (-0.90, 1.04, 0.060, 0.095),
    (-0.84, 1.03, 0.240, 0.290),
    (-0.72, 1.02, 0.350, 0.390),
    (-0.56, 1.00, 0.398, 0.430),
    (-0.34, 0.99, 0.408, 0.448),
    (-0.08, 0.985, 0.396, 0.450),
    (0.18, 0.99, 0.378, 0.440),
    (0.38, 1.02, 0.345, 0.415),
    (0.55, 1.07, 0.300, 0.365),
    (0.67, 1.13, 0.250, 0.305),
    (0.79, 1.20, 0.210, 0.250),
    (0.91, 1.27, 0.185, 0.215),
    (1.01, 1.32, 0.175, 0.200),
    (1.09, 1.35, 0.190, 0.205),
    (1.18, 1.355, 0.212, 0.215),
    (1.28, 1.335, 0.208, 0.212),
    (1.38, 1.290, 0.170, 0.175),
    (1.46, 1.250, 0.145, 0.145),
    (1.520, 1.235, 0.148, 0.124),
]

FRONT_LEG_STATIONS = [
    # z, dx, dy, rx, ry
    (1.03, 0.0, -0.030, 0.105, 0.165),
    (0.91, 0.0, -0.015, 0.108, 0.155),
    (0.78, 0.0, 0.000, 0.095, 0.130),
    (0.65, 0.0, 0.010, 0.080, 0.105),
    (0.55, 0.0, 0.015, 0.073, 0.090),
    (0.47, 0.0, 0.018, 0.079, 0.091),
    (0.40, 0.0, 0.012, 0.061, 0.072),
    (0.30, 0.0, 0.004, 0.053, 0.062),
    (0.21, 0.0, -0.002, 0.056, 0.063),
    (0.16, 0.0, -0.004, 0.063, 0.070),
    (0.12, 0.0, -0.003, 0.051, 0.055),
    (0.06, 0.0, -0.001, 0.045, 0.049),
]

REAR_LEG_STATIONS = [
    (1.03, 0.0, 0.020, 0.112, 0.180),
    (0.90, 0.0, 0.025, 0.120, 0.170),
    (0.78, 0.0, 0.020, 0.104, 0.145),
    (0.66, 0.0, 0.010, 0.086, 0.118),
    (0.56, 0.0, -0.010, 0.078, 0.098),
    (0.50, 0.0, -0.045, 0.076, 0.092),
    (0.43, 0.0, -0.035, 0.060, 0.071),
    (0.31, 0.0, -0.020, 0.052, 0.061),
    (0.21, 0.0, -0.008, 0.055, 0.062),
    (0.16, 0.0, -0.003, 0.062, 0.069),
    (0.12, 0.0, -0.001, 0.050, 0.054),
    (0.06, 0.0, 0.002, 0.044, 0.048),
]


def _raw_loft(name, rings, cap_start=True, cap_end=True):
    v, f = _loft_geom(rings, cap_start, cap_end)
    obj = _new_obj(name, v, f)
    UNION.append(obj)
    return obj


def _raw_ellipsoid(name, center, radii, rot=None, segs=16, rings=10, power=1.0):
    v, f = _ellipsoid_geom(center, radii, segs=segs, rings=rings, rot=rot, power=power)
    obj = _new_obj(name, v, f)
    UNION.append(obj)
    return obj


def _build_union_base():
    UNION.clear()
    rng = random.Random(404)
    # Tronc, coll i cap d'una peça de secció el·líptica variable.
    segs = 28
    rings = []
    for (y, cz, rx, rz) in BODY_STATIONS:
        rings.append(_ring_xz(y, cz, rx, rz, segs))
    # Tapes del darrere i del morro (dins dels volums que s'hi afegeixen).
    body_rings = rings
    v, f = _loft_geom(body_rings, True, True)
    UNION.append(_new_obj("Cos", v, f))

    # Músculs continus: espatlles, anques i pit que es fonen amb el tronc.
    for sx in (-1.0, 1.0):
        _raw_ellipsoid("Espatlla", (sx * 0.222, 0.45, 0.955),
                       (0.136, 0.240, 0.270), segs=16, rings=10)
        _raw_ellipsoid("Anca", (sx * 0.247, -0.545, 0.855),
                       (0.150, 0.250, 0.285), segs=16, rings=10)
    _raw_ellipsoid("Pit", (0.0, 0.62, 0.985), (0.185, 0.185, 0.225),
                   segs=16, rings=10)
    # Papada sota el coll.
    _raw_ellipsoid("Papada", (0.0, 0.88, 1.105), (0.075, 0.255, 0.155),
                   segs=16, rings=10)
    # Galtes i mandíbula; el musell rosat és una peça suau a part que s'hi
    # encasta (així el canvi de material no és una vora dentada de triangles).
    _raw_ellipsoid("Musell", (0.0, 1.548, 1.236), (0.132, 0.062, 0.076),
                   segs=20, rings=12)
    _raw_ellipsoid("Morro", (0.0, 1.582, 1.238), (0.120, 0.050, 0.068),
                   segs=20, rings=12)
    _raw_ellipsoid("Llavi", (0.0, 1.568, 1.178), (0.102, 0.054, 0.044),
                   segs=18, rings=10)
    _raw_ellipsoid("Mandibula", (0.0, 1.475, 1.170), (0.070, 0.085, 0.034),
                   segs=18, rings=10)
    # Arrel de la cua integrada al garró (la cua hi surt suaument).
    _raw_ellipsoid("ArrelCua", (0.0, -0.800, 1.275), (0.078, 0.095, 0.070),
                   segs=16, rings=10)

    # Potes contínues (les potes de darrere amb el garró desplaçat enrere).
    for prefix, x, y, front, knee_z in LEG_SPECS:
        stations = FRONT_LEG_STATIONS if front else REAR_LEG_STATIONS
        leg_rings = []
        for (z, dx, dy, rx, ry) in stations:
            leg_rings.append(_ring_xy(z, x + dx, y + dy, rx, ry, 16, power=0.92))
        v2, f2 = _loft_geom(leg_rings, True, True)
        UNION.append(_new_obj(prefix + "_Pota", v2, f2))
        if not front:
            _raw_ellipsoid("Garro", (x, y - 0.066, 0.515), (0.055, 0.070, 0.085),
                           segs=12, rings=8)

    return fuse_union("CowBase", 0.018, 22000.0)


def fuse_union(name, voxel_size, target_tris):
    """Uneix els volums d'`UNION` en una sola superfície orgànica (Remesh Voxel).

    També la fa servir `bear_source/build_bear.py`.
    """
    bpy.ops.object.select_all(action="DESELECT")
    for obj in UNION:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = UNION[0]
    bpy.ops.object.join()
    base = bpy.context.view_layer.objects.active
    base.name = name
    base.data.name = name

    # Remesh Voxel: una sola superfície orgànica sense costures.
    md = base.modifiers.new("Remesh", "REMESH")
    md.mode = "VOXEL"
    md.voxel_size = voxel_size
    md.adaptivity = 0.0
    try:
        md.use_smooth_shade = True
    except Exception:
        pass
    _apply_mod(base, md.name)
    # Suavitza les unions i elimina les marques de voxel.
    md = base.modifiers.new("Smooth", "SMOOTH")
    md.factor = 0.60
    md.iterations = 5
    _apply_mod(base, md.name)
    tris = sum(max(0, len(p.vertices) - 2) for p in base.data.polygons)
    ratio = min(1.0, target_tris / max(1, tris))
    print(name, "remesh tris abans:", tris, "ratio:", round(ratio, 3))
    if ratio < 0.995:
        md = base.modifiers.new("Decimate", "DECIMATE")
        md.decimate_type = "COLLAPSE"
        md.ratio = ratio
        md.use_collapse_triangulate = True
        _apply_mod(base, md.name)
    md = base.modifiers.new("SmoothFinal", "SMOOTH")
    md.factor = 0.28
    md.iterations = 2
    _apply_mod(base, md.name)
    for p in base.data.polygons:
        p.use_smooth = True
    base.data.update()
    return base


# ===========================================================================
#  Materials de la malla base i pesos
# ===========================================================================

def _body_chain_weights(y):
    anchors = [("Spine", -0.62), ("Chest", 0.18), ("Neck", 0.82), ("Head", 1.08)]
    if y <= anchors[0][1]:
        return {"Spine": 1.0}
    if y >= anchors[-1][1]:
        return {"Head": 1.0}
    for i in range(len(anchors) - 1):
        an, ay = anchors[i]
        bn, by = anchors[i + 1]
        if y <= by:
            t = smoothstep(ay, by, y)
            return {an: 1.0 - t, bn: t}
    return {"Head": 1.0}


def _leg_weights(prefix, knee_z, fetlock_z=0.16):
    def fn(co):
        z = co.z
        wu = smoothstep(knee_z - 0.11, knee_z + 0.11, z)
        wh = 1.0 - smoothstep(fetlock_z - 0.055, fetlock_z + 0.065, z)
        wl = max(0.0, 1.0 - wu - wh)
        return {prefix + "_Upper": wu, prefix + "_Lower": wl, prefix + "_Hoof": wh}
    return fn


def _remesh_weights(co):
    x, y, z = co.x, co.y, co.z
    best = None
    best_r2 = 1e9
    for name, lx, ly, front, knee_z in LEG_SPECS:
        r2 = (x - lx) ** 2 + (y - ly) ** 2
        if r2 < best_r2:
            best_r2 = r2
            best = (name, lx, ly, front, knee_z)
    name, lx, ly, front, knee_z = best
    r = math.sqrt(best_r2)
    leg_inf = (1.0 - smoothstep(0.075, 0.215, r)) \
        * (1.0 - smoothstep(0.76, 1.02, z))
    weights = {}
    if leg_inf > 1e-5:
        lw = _leg_weights(name, knee_z)(co)
        for b, w in lw.items():
            weights[b] = weights.get(b, 0.0) + leg_inf * w
    body_inf = 1.0 - leg_inf
    if body_inf > 1e-5:
        for b, w in _body_chain_weights(y).items():
            weights[b] = weights.get(b, 0.0) + body_inf * w
    return weights


def _finalize_base(base):
    me = base.data
    me.materials.clear()
    me.materials.append(MATS["hide"])
    for poly in me.polygons:
        poly.material_index = 0
        poly.use_smooth = True
    _uv_box(base, 0.42)
    _assign_weights(base, _remesh_weights)
    FINAL_PARTS.append(base)


# ===========================================================================
#  Peces finals (detalls orgànics)
# ===========================================================================

def _final_obj(name, verts, faces, mat_key, weights_fn=None, solidify=0.0,
               uv_fn=None, smooth=True):
    obj = _new_obj(name, verts, faces, smooth)
    obj.data.materials.append(MATS[mat_key])
    if solidify > 0.0:
        md = obj.modifiers.new("Gruix", "SOLIDIFY")
        md.thickness = solidify
        md.offset = 0.0
        _apply_mod(obj, md.name)
        for p in obj.data.polygons:
            p.use_smooth = True
    if uv_fn is not None:
        _uv_fn(obj, uv_fn)
    else:
        _uv_box(obj, 0.42)
    _assign_weights(obj, weights_fn)
    FINAL_PARTS.append(obj)
    return obj


def _final_ellipsoid(name, center, radii, mat_key, weights_fn, rot=None,
                     segs=16, rings=10, power=1.0):
    v, f = _ellipsoid_geom(center, radii, segs=segs, rings=rings, rot=rot,
                           power=power)
    return _final_obj(name, v, f, mat_key, weights_fn)


def _final_tube(name, points, radii, segs, mat_key, weights_fn):
    v, f = _tube_geom(points, radii, segs=segs, cap=True)
    return _final_obj(name, v, f, mat_key, weights_fn)


def _final_loft(name, rings, mat_key, weights_fn, cap_start=True, cap_end=True):
    v, f = _loft_geom(rings, cap_start, cap_end)
    return _final_obj(name, v, f, mat_key, weights_fn)


def _final_leaf(name, base, direction, length, width, mat_key, weights_fn,
                bend=0.05, droop=0.04, roll=0.0, thickness=0.012, segs=6):
    d = Vector(direction)
    if d.length < 1e-6:
        d = Vector((1.0, 0.0, 0.0))
    d.normalize()
    q = d.to_track_quat("X", "Z")
    if abs(roll) > 1e-6:
        q = q @ Quaternion((1.0, 0.0, 0.0), roll)
    base_v = Vector(base)
    verts = []
    faces = []
    for i in range(segs + 1):
        t = float(i) / float(segs)
        x = length * t
        prof = max(0.0, math.sin(math.pi * t)) ** 0.56
        prof *= (0.56 + 0.44 * (1.0 - t))
        w = max(0.002, width * prof)
        zc = bend * math.sin(math.pi * t) - droop * t * t
        for c in (-1.0, 0.0, 1.0):
            y = c * w * 0.5
            z = zc + (0.30 * w * 0.5 if c == 0.0 else -0.30 * w * 0.5)
            p = q @ Vector((x, y, z)) + base_v
            verts.append((p.x, p.y, p.z))
    for i in range(segs):
        a = i * 3
        b = (i + 1) * 3
        faces.append((a, b, b + 1, a + 1))
        faces.append((a + 1, b + 1, b + 2, a + 2))
    return _final_obj(name, verts, faces, mat_key, weights_fn,
                      solidify=thickness)


def _tail_weights(co):
    z = co.z
    a1 = smoothstep(0.94, 1.08, z)
    a3 = 1.0 - smoothstep(0.60, 0.77, z)
    a2 = max(0.0, 1.0 - a1 - a3)
    return {"Tail1": a1, "Tail2": a2, "Tail3": a3}


def _build_tail():
    pts = [(0.0, -0.770, 1.278), (0.008, -0.860, 1.262), (0.018, -0.960, 1.192),
           (0.016, -1.022, 1.072), (0.006, -1.052, 0.925), (-0.008, -1.056, 0.775),
           (-0.010, -1.046, 0.635), (-0.002, -1.035, 0.525)]
    radii = [0.064, 0.060, 0.054, 0.047, 0.039, 0.032, 0.026, 0.021]
    v, f = _tube_geom(pts, radii, segs=12, cap=True)
    _final_obj("Cua", v, f, "hide", _tail_weights)
    # Floc de pèl: un manyoc allargat de pèl amb brins fins a la vora.
    tail3 = lambda co: {"Tail3": 1.0}
    rng = random.Random(909)
    core_pts = [(0.0, -1.032, 0.515), (0.004, -1.035, 0.470),
                (0.002, -1.038, 0.410), (-0.002, -1.040, 0.350),
                (0.0, -1.036, 0.300), (0.0, -1.030, 0.255),
                (0.002, -1.025, 0.228)]
    core_rad = [0.020, 0.025, 0.027, 0.025, 0.019, 0.012, 0.003]
    vc, fc = _tube_geom(core_pts, core_rad, segs=10, cap=True)
    _final_obj("FlocCua", vc, fc, "hoof", tail3)
    for k in range(26):
        a = 2.0 * math.pi * float(k) / 26.0 + rng.uniform(-0.12, 0.12)
        ca, sa = math.cos(a), math.sin(a)
        z0 = rng.uniform(0.340, 0.438)
        rr = (0.016 + (z0 - 0.300) * 0.10) * rng.uniform(0.86, 1.05)
        start = Vector((ca * rr * 0.8 + 0.002, -1.036 + sa * rr * 0.95, z0))
        length = rng.uniform(0.080, 0.170)
        spread = rng.uniform(0.007, 0.020)
        curl = rng.uniform(-0.012, 0.012)
        p1 = Vector((ca * (rr + spread * 0.35) + curl * 0.2,
                     -1.038 + sa * (rr + spread * 0.35), z0 - length * 0.30))
        p2 = Vector((ca * (rr + spread) + curl,
                     -1.036 + sa * (rr + spread * 0.9), z0 - length * 0.62))
        p3 = Vector((ca * (rr + spread * 1.1) + curl * 1.4,
                     -1.030 + sa * (rr + spread), z0 - length * 0.86))
        p4 = Vector((ca * (rr + spread * 0.85) + curl * 1.8,
                     -1.024 + sa * (rr + spread * 0.75), z0 - length))
        vv, ff = _tube_geom([start, p1, p2, p3, p4],
                            [0.0060, 0.0068, 0.0054, 0.0038, 0.0012],
                            segs=5, cap=True)
        _final_obj("BriFloc%02d" % k, vv, ff, "hoof", tail3)


def _build_udder():
    spine_w = lambda co: {"Spine": 1.0}
    cy = -0.42
    profile = [
        (0.745, 0.150, 0.190), (0.69, 0.177, 0.214), (0.615, 0.184, 0.222),
        (0.55, 0.176, 0.210), (0.495, 0.155, 0.186), (0.445, 0.116, 0.142),
        (0.408, 0.064, 0.080),
    ]
    rings = []
    for (z, rx, ry) in profile:
        ring = []
        for k in range(18):
            a = 2.0 * math.pi * float(k) / 18.0
            mod = 1.0 + 0.055 * math.cos(4.0 * a + 0.55)
            ring.append((rx * mod * math.cos(a), cy + ry * mod * math.sin(a), z))
        rings.append(ring)
    _final_loft("Braguer", rings, "udder", spine_w, True, True)
    # Mugrons corbs i arrodonits.
    for dx in (-0.064, 0.064):
        for dy in (-0.080, 0.080):
            x0 = dx
            y0 = cy + dy
            pts = [(x0, y0, 0.495), (x0 * 1.05, y0, 0.462),
                   (x0 * 1.10, y0, 0.425), (x0 * 1.14, y0, 0.390),
                   (x0 * 1.16, y0, 0.365)]
            v, f = _tube_geom(pts, [0.026, 0.024, 0.022, 0.018, 0.013],
                              segs=9, cap=True)
            _final_obj("Mugro", v, f, "udder", spine_w)
            _final_ellipsoid("PuntaMugro", (x0 * 1.16, y0, 0.355),
                             (0.014, 0.014, 0.017), "udder", spine_w, segs=10, rings=6)


def _build_ears():
    for sx in (-1.0, 1.0):
        bone = "EarL" if sx > 0.0 else "EarR"
        ew = lambda co, b=bone: {b: 1.0}
        base = (sx * 0.180, 1.138, 1.438)
        direction = (sx * 0.84, -0.22, -0.26)
        roll = sx * math.radians(74.0)
        _final_leaf("Orella", base, direction, 0.195, 0.138, "hide", ew,
                    bend=0.040, droop=0.060, roll=roll, thickness=0.014, segs=8)
        inner_base = (sx * 0.186, 1.152, 1.428)
        _final_leaf("OrellaInterior", inner_base, direction, 0.142, 0.084,
                    "udder", ew, bend=0.025, droop=0.036, roll=roll,
                    thickness=0.006, segs=7)


def _build_horns():
    head_w = lambda co: {"Head": 1.0}
    for sx in (-1.0, 1.0):
        pts = [(sx * 0.080, 1.100, 1.455), (sx * 0.128, 1.112, 1.505),
               (sx * 0.172, 1.132, 1.552), (sx * 0.214, 1.165, 1.595),
               (sx * 0.243, 1.212, 1.632), (sx * 0.255, 1.262, 1.650),
               (sx * 0.258, 1.300, 1.652)]
        rad = [0.046, 0.043, 0.038, 0.031, 0.023, 0.013, 0.004]
        v, f = _tube_geom(pts, rad, segs=12, cap=True)
        _final_obj("Banya", v, f, "horn", head_w)


def _surface_point(base, query):
    ok, loc, normal, _idx = base.closest_point_on_mesh(Vector(query))
    if not ok:
        return Vector(query), Vector((0.0, 1.0, 0.0))
    n = Vector(normal)
    if n.length < 1e-6:
        n = Vector((0.0, 1.0, 0.0))
    n.normalize()
    return Vector(loc), n


def _build_face(base):
    head_w = lambda co: {"Head": 1.0}
    # El morro és part de la mateixa malla que el cap (amb el pèl de la vak).
    # Ulls laterals ametllats, integrats amb parpelles fines de pell.
    for sx in (-1.0, 1.0):
        loc, n = _surface_point(base, (sx * 0.30, 1.245, 1.360))
        q = n.to_track_quat("X", "Z")
        eye_c = loc - n * 0.004
        _final_ellipsoid("Ull", eye_c, (0.013, 0.030, 0.018), "eye", head_w,
                         rot=q, segs=16, rings=10)
        up = q @ Vector((0.0, 0.0, 1.0))
        fwd = q @ Vector((0.0, 1.0, 0.0))
        _final_ellipsoid("ParpellaSuperior", eye_c + up * 0.0140 + fwd * 0.001,
                         (0.0115, 0.030, 0.0065), "hide", head_w, rot=q,
                         segs=14, rings=8)
        _final_ellipsoid("ParpellaInferior", eye_c - up * 0.0145 - fwd * 0.001,
                         (0.0090, 0.025, 0.0052), "hide", head_w, rot=q,
                         segs=12, rings=7)
    # Narius: dues fenedures corbes i fines directament sobre el morro
    # (no hi ha dos ovals negres ni una peça de nas enganxada).
    for sx in (-1.0, 1.0):
        samples = [(sx * 0.036, 1.247), (sx * 0.058, 1.254),
                   (sx * 0.080, 1.250), (sx * 0.097, 1.238)]
        pts = []
        for (qx0, qz0) in samples:
            loc, n = _surface_point(base, (qx0, 2.0, qz0))
            p = loc + n * 0.0012
            pts.append((p.x, p.y, p.z))
        v, f = _tube_geom(pts, [0.0020, 0.0044, 0.0040, 0.0018],
                          segs=6, cap=True)
        _final_obj("Nariu", v, f, "eye", head_w)


def _build_hooves():
    # Cada peülla: dues ungles en falca arrodonida (no ovals ni blocs).
    for prefix, x, y, front, knee_z in LEG_SPECS:
        hw = lambda co, p=prefix: {p + "_Hoof": 1.0}
        y0 = y + 0.004
        for side in (-1.0, 1.0):
            cx = x + side * 0.032
            prof = [
                # z, dy, dx, rx, ry
                (0.000, 0.024, 0.002, 0.023, 0.046),
                (0.022, 0.026, 0.002, 0.023, 0.048),
                (0.050, 0.028, 0.001, 0.022, 0.046),
                (0.078, 0.026, 0.000, 0.019, 0.040),
                (0.102, 0.020, 0.000, 0.016, 0.032),
                (0.126, 0.010, 0.000, 0.0115, 0.022),
            ]
            rings = []
            for (z, dy, dx, rx, ry) in prof:
                rings.append(_ring_xy(z, x + side * (0.031 + dx), y0 + dy,
                                      rx, ry, 16, power=0.93))
            v, f = _loft_geom(rings, True, True)
            _final_obj(prefix + "_Ungla", v, f, "hoof", hw)


def build_mesh():
    FINAL_PARTS.clear()
    base = _build_union_base()
    _finalize_base(base)
    _build_tail()
    _build_udder()
    _build_ears()
    _build_horns()
    _build_face(base)
    _build_hooves()

    bpy.ops.object.select_all(action="DESELECT")
    for obj in FINAL_PARTS:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = base
    bpy.ops.object.join()
    mesh = bpy.context.view_layer.objects.active
    mesh.name = "CowMesh"
    mesh.data.name = "CowMesh"
    for p in mesh.data.polygons:
        p.use_smooth = True
    mesh.data.update()
    return mesh


# ===========================================================================
#  Esquelet i lligat
# ===========================================================================

def build_rig():
    bpy.ops.object.select_all(action="DESELECT")
    arm_data = bpy.data.armatures.new("CowRig")
    rig = bpy.data.objects.new("CowRig", arm_data)
    bpy.context.scene.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    ebs = arm_data.edit_bones
    created = {}
    for name, head, tail, parent, connected in bones_def:
        eb = ebs.new(name)
        eb.head = Vector(head)
        eb.tail = Vector(tail)
        eb.roll = 0.0
        if parent:
            eb.parent = created[parent]
            eb.use_connect = bool(connected)
        created[name] = eb
    bpy.ops.object.mode_set(mode="OBJECT")
    for pb in rig.pose.bones:
        pb.rotation_mode = "QUATERNION"
    return rig


def bind(mesh, rig):
    mesh.parent = rig
    mesh.matrix_parent_inverse = rig.matrix_world.inverted()
    mod = mesh.modifiers.new("Armature", "ARMATURE")
    mod.object = rig
    mod.use_vertex_groups = True




# ===========================================================================
#  Poses i accions
# ===========================================================================

def set_rot(rig, bone_name, q_arm):
    pb = rig.pose.bones[bone_name]
    qr = pb.bone.matrix_local.to_quaternion()
    pb.rotation_mode = "QUATERNION"
    pb.rotation_quaternion = (qr.inverted() @ q_arm @ qr).normalized()


def set_loc(rig, bone_name, v_arm):
    pb = rig.pose.bones[bone_name]
    qr = pb.bone.matrix_local.to_quaternion()
    pb.location = qr.inverted() @ Vector(v_arm)


def reset_pose(rig):
    for name in CONTROLLED:
        pb = rig.pose.bones.get(name)
        if pb is None:
            continue
        pb.rotation_mode = "QUATERNION"
        pb.rotation_quaternion = (1.0, 0.0, 0.0, 0.0)
        pb.location = (0.0, 0.0, 0.0)
        pb.scale = (1.0, 1.0, 1.0)


def pose_leg(rig, prefix, upper, lower, hoof, side_y=0.0):
    set_rot(rig, prefix + "_Upper", qx(upper) @ qy(side_y))
    set_rot(rig, prefix + "_Lower", qx(lower))
    set_rot(rig, prefix + "_Hoof", qx(hoof))


def pose_idle(rig, t, duration=4.0):
    w = 2.0 * math.pi * t / duration
    reset_pose(rig)
    breathe = math.sin(w)
    set_loc(rig, "Root", (0.0, 0.0, 0.006 * breathe))
    set_rot(rig, "Spine", qy(0.010 * math.sin(w + 0.6)) @ qx(0.005 * breathe))
    set_rot(rig, "Chest", qx(-0.010 * breathe) @ qz(0.012 * math.sin(w + 1.1)))
    set_rot(rig, "Neck", qz(0.050 * math.sin(w + 0.8)) @ qx(0.035 * math.sin(w * 0.5)))
    set_rot(rig, "Head", qz(0.070 * math.sin(w + 0.4)) @ qx(-0.020 + 0.018 * math.sin(w * 0.5 + 0.7)))
    ear_t = max(0.0, math.sin(w * 2.0 + 0.3)) ** 10
    set_rot(rig, "EarL", qy(-0.07 * math.sin(w) - 0.22 * ear_t))
    set_rot(rig, "EarR", qy(0.06 * math.sin(w + 0.9) + 0.16 * max(0.0, math.sin(w * 2.0 - 1.4)) ** 10))
    for i, b in enumerate(["Tail1", "Tail2", "Tail3"]):
        set_rot(rig, b, qy(0.16 * math.sin(w * 2.0 - i * 0.55)) @ qx(0.04 * math.sin(w - i * 0.4)))
    for prefix, _x, _y, front, _knee in LEG_SPECS:
        pose_leg(rig, prefix, 0.0, 0.0, 0.0)


def pose_walk(rig, t, duration=1.6):
    ph = 2.0 * math.pi * t / duration
    reset_pose(rig)
    set_loc(rig, "Root", (0.010 * math.sin(ph), 0.0, 0.016 * math.sin(2.0 * ph + 0.4)))
    set_rot(rig, "Spine", qy(0.024 * math.sin(ph)) @ qz(0.018 * math.sin(ph + 0.5)))
    set_rot(rig, "Chest", qy(0.015 * math.sin(ph + 0.4)) @ qz(0.014 * math.sin(ph + 0.5)))
    set_rot(rig, "Neck", qx(0.035 * math.sin(2.0 * ph + 0.2)) @ qz(0.030 * math.sin(ph)))
    set_rot(rig, "Head", qx(-0.030 * math.sin(2.0 * ph + 0.2)) @ qz(0.025 * math.sin(ph + 0.8)))
    set_rot(rig, "EarL", qy(-0.07 * math.sin(2.0 * ph)))
    set_rot(rig, "EarR", qy(0.06 * math.sin(2.0 * ph + 0.7)))
    for i, b in enumerate(["Tail1", "Tail2", "Tail3"]):
        set_rot(rig, b, qy(0.17 * math.sin(ph - i * 0.5)) @ qx(0.04 * math.cos(ph - i * 0.4)))
    # Pas quadrÃºpede en quatre temps: RL, FL, RR, FR.
    phases = {"RL": 0.0, "FL": 0.25, "RR": 0.50, "FR": 0.75}
    for prefix, _x, _y, front, _knee in LEG_SPECS:
        p = ph + phases[prefix] * 2.0 * math.pi
        swing = math.cos(p)
        lift = max(0.0, math.sin(p))
        upper = 0.24 * swing
        lower = -0.46 * lift + (0.04 if not front else 0.03)
        hoof = 0.24 * lift - 0.03
        pose_leg(rig, prefix, upper, lower, hoof)


def pose_graze(rig, t, duration=5.0):
    reset_pose(rig)
    down = track(t, [(0.0, 0.0), (0.95, 1.0), (3.55, 1.0), (4.50, 0.0), (duration, 0.0)])
    chew_env = track(t, [(0.0, 0.0), (0.95, 1.0), (3.40, 1.0), (3.70, 0.0), (duration, 0.0)])
    chew = math.sin(t * 7.4) * chew_env
    bob = math.sin(t * 1.35) * 0.014 * down
    set_loc(rig, "Root", (0.0, 0.020 * down, -0.012 * down))
    set_rot(rig, "Spine", qx(-0.075 * down))
    set_rot(rig, "Chest", qx(-0.10 * down) @ qz(0.018 * math.sin(t * 0.8) * (1.0 - down)))
    set_rot(rig, "Neck", qx(-0.78 * down + bob) @ qz(0.10 * math.sin(t * 0.9) * (1.0 - down * 0.8)))
    set_rot(rig, "Head", qx(-0.64 * down + 0.06 * chew) @ qz(0.12 * math.sin(t * 0.9 + 0.4) * (1.0 - down * 0.8)))
    twitch = max(0.0, math.sin(t * 2.3 + 0.4)) ** 10
    set_rot(rig, "EarL", qy(-0.08 * math.sin(t * 1.7) - 0.25 * twitch))
    set_rot(rig, "EarR", qy(0.07 * math.sin(t * 1.9 + 0.8) + 0.18 * max(0.0, math.sin(t * 2.7)) ** 10))
    for i, b in enumerate(["Tail1", "Tail2", "Tail3"]):
        set_rot(rig, b, qy(0.17 * math.sin(t * 2.2 - i * 0.55)) @ qx(0.05 * math.sin(t * 1.2 - i * 0.4)))
    for prefix, _x, _y, front, _knee in LEG_SPECS:
        bend = 0.07 * down if front else 0.025 * down
        pose_leg(rig, prefix, -bend * 0.5, bend, 0.0)


def pose_death(rig, t, duration=2.6):
    reset_pose(rig)
    # Fases: 0-0.45 tambaleig i potes que es dobleguen; 0.45-1.25 caiguda de
    # costat; 1.25-2.6 quieta a terra amb el cap i la cua repenjats.
    stagger = track(t, [(0.0, 0.0), (0.18, 1.0), (0.42, 0.6), (0.70, 0.15), (duration, 0.0)])
    buckle = track(t, [(0.0, 0.0), (0.35, 0.35), (0.72, 1.0), (duration, 1.0)])
    roll = track(t, [(0.0, 0.0), (0.42, 0.10), (0.80, 0.82), (1.08, 1.04),
                     (1.32, 1.0), (duration, 1.0)])
    settle = track(t, [(0.0, 0.0), (0.80, 0.0), (1.08, 0.03), (1.35, 0.0), (duration, 0.0)])
    roll_angle = 1.48 * roll
    # RotaciÃ³ de tot el cos al voltant de Y (cau sobre el costat) amb el centre
    # del tronc recolzat a terra.
    root_x = -0.93 * roll + 0.05 * stagger * math.sin(t * 9.0)
    root_z = 0.31 * roll - 0.10 * buckle * (1.0 - roll) + settle
    root_y = 0.03 * stagger * math.sin(t * 7.0)
    set_loc(rig, "Root", (root_x, root_y, root_z))
    set_rot(rig, "Root", qy(roll_angle) @ qx(0.05 * stagger) @ qz(-0.10 * stagger))
    # Tronc i coll.
    set_rot(rig, "Spine", qx(-0.10 * buckle * (1.0 - roll)) @ qz(0.05 * stagger * (1.0 - roll)))
    set_rot(rig, "Chest", qx(-0.08 * buckle * (1.0 - roll)) @ qz(0.04 * stagger * (1.0 - roll)))
    neck_drop = track(t, [(0.0, 0.0), (0.20, -0.30), (0.60, 0.20), (1.20, 0.34), (duration, 0.34)])
    set_rot(rig, "Neck", qy(neck_drop) @ qx(-0.55 * stagger * (1.0 - roll) + 0.10 * roll)
            @ qz(0.14 * stagger))
    set_rot(rig, "Head", qy(0.16 * roll) @ qx(-0.22 * stagger * (1.0 - roll) + 0.16 * roll)
            @ qz(0.10 * stagger))
    set_rot(rig, "EarL", qy(-0.20 - 0.25 * stagger))
    set_rot(rig, "EarR", qy(0.16 + 0.20 * max(0.0, math.sin(t * 11.0)) * (1.0 - roll)))
    # Potes: es dobleguen en el tambaleig i queden recollides de costat.
    for prefix, x, _y, front, _knee in LEG_SPECS:
        side_sign = 1.0 if x > 0.0 else -1.0
        twitch = 0.22 * max(0.0, math.sin(t * 10.5 + x * 7.0)) * (1.0 - smooth(t / 0.55)) * stagger
        up_b = (0.30 + twitch) * buckle
        lo_b = -(0.52 if front else 0.46) * buckle
        hoof_b = 0.20 * buckle
        tuck = side_sign * (0.16 if t < 0.5 else 0.0) * roll
        # Les potes del costat de baix es recullen una mica cap al cos.
        if x > 0.0:
            tuck = 0.26 * roll
        else:
            tuck = -0.10 * roll
        pose_leg(rig, prefix, up_b, lo_b, hoof_b, side_y=tuck)
    for i, b in enumerate(["Tail1", "Tail2", "Tail3"]):
        set_rot(rig, b, qy(0.16 * roll + 0.06 * math.sin(t * 12.0 + i) * stagger * (1.0 - roll))
                @ qx(0.10 * roll))


def create_action(rig, name, duration, frames, pose_fn):
    if rig.animation_data is None:
        rig.animation_data_create()
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    rig.animation_data.action = act
    controlled = [b for b in CONTROLLED if b in rig.pose.bones]
    for i in range(frames + 1):
        frame = i * (duration * FPS) / frames
        t = duration * float(i) / float(frames)
        pose_fn(rig, t)
        for bname in controlled:
            pb = rig.pose.bones[bname]
            pb.keyframe_insert("rotation_quaternion", frame=frame)
        rig.pose.bones["Root"].keyframe_insert("location", frame=frame)
    try:
        for fc in act.fcurves:
            for kp in fc.keyframe_points:
                kp.interpolation = "BEZIER"
                kp.handle_left_type = "AUTO_CLAMPED"
                kp.handle_right_type = "AUTO_CLAMPED"
    except Exception:
        pass
    return act


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build_materials()
    mesh = build_mesh()
    rig = build_rig()
    bind(mesh, rig)
    scene = bpy.context.scene
    scene.render.fps = FPS
    actions = {
        "Idle": create_action(rig, "Idle", 4.0, 120, lambda r, t: pose_idle(r, t, 4.0)),
        "Walk": create_action(rig, "Walk", 1.6, 48, lambda r, t: pose_walk(r, t, 1.6)),
        "Graze": create_action(rig, "Graze", 5.0, 150, lambda r, t: pose_graze(r, t, 5.0)),
        "Death": create_action(rig, "Death", 2.6, 78, lambda r, t: pose_death(r, t, 2.6)),
    }
    rig.animation_data.action = actions["Idle"]
    scene.frame_start = 0
    scene.frame_end = 120
    scene.frame_set(0)
    reset_pose(rig)

    export_glb(rig, mesh, OUT_PATH)


def export_glb(rig, mesh, path):
    bpy.ops.object.select_all(action="DESELECT")
    rig.select_set(True)
    mesh.select_set(True)
    bpy.context.view_layer.objects.active = rig
    kwargs = dict(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_apply=False,
        export_yup=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
        export_animations=True,
        export_animation_mode="ACTIONS",
        export_nla_strips=False,
        export_skins=True,
        export_def_bones=False,
        export_optimize_animation_size=True,
    )
    try:
        bpy.ops.export_scene.gltf(**kwargs)
    except TypeError as exc:
        print("export kwargs retry:", exc)
        for k in ("export_animation_mode", "export_nla_strips", "export_optimize_animation_size", "export_def_bones"):
            kwargs.pop(k, None)
        bpy.ops.export_scene.gltf(**kwargs)
    tris = sum(max(0, len(p.vertices) - 2) for p in mesh.data.polygons)
    print("EXPORTED", path, os.path.getsize(path) // 1024, "KB",
          "tris", tris, "bones", len(rig.data.bones))


if __name__ == "__main__":
    main()
