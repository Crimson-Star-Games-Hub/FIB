# ATENCIÓ: generador antic. No s'ha de tornar a executar: el kit actual surt de
# furniture_source/ i raso_brutalist_source/pilot_*.py.
"""Kit Brutalista/Racionalista de les Catacumbes de l'Esglesia de El Raso.

Reutilitza `mansion_builder_lib` (bisells, torns, barres, mascares de vertex i
exportacio GLB) i `brutalist_asset_lib` (canonades, runa, ferramentes) amb una
paleta de formigó humit, pedra gastada, bronze d'esglesia i os. Conveni:
Blender Z amunt, front cap a -Y (glTF -> Godot +Z); origen a la base per als
objectes de terra, al pla de paret per als de paret i al punt de montatge per
als penjats.
"""
import sys
import os
import random
import importlib
import bpy
import bmesh
from math import radians, sin, cos, pi, tau
from mathutils import Vector, Matrix

SRC_COMMON = r"F:\FIB\fib\assets\models\brutalist_source_common"
if SRC_COMMON not in sys.path:
    sys.path.insert(0, SRC_COMMON)
import brutalist_asset_lib as B
importlib.reload(B)
from brutalist_asset_lib import (
    L, box, bar3, lathe, cylinder, torus, sphere, prism_xz, prism_xy,
    frustum, join, finish_asset, caster, cyl_between, ring_in_plane,
    shaft_ring, bolt_circle, flange, handwheel, pipe_x, pipe_z,
    hazard_stripes, ladder_parts, cable_tray_parts, wall_pipe_parts,
    barrel_parts, rubble_parts, sign_plate_parts,
)

CT_ROOT = r"F:\FIB\fib\assets\models\catacumbes_brutalist"
os.makedirs(CT_ROOT, exist_ok=True)
L.ROOT = CT_ROOT

L.MATERIALS.update({
    # Nous PBR del kit (textures reals a CatacumbaMaterialLibrary)
    "MAT_CryptBone": ((0.62, 0.58, 0.47, 1.0), 0.78, 0.0),
    "MAT_CryptCavity": ((0.06, 0.045, 0.032, 1.0), 0.95, 0.0),
    "MAT_CryptWetConcrete": ((0.075, 0.085, 0.08, 1.0), 0.48, 0.0),
    "MAT_CryptMoss": ((0.09, 0.16, 0.07, 1.0), 0.94, 0.0),
    # Compartits amb l'esglesia, el brutalista i l'hospital
    "MAT_ConcreteRaw": ((0.30, 0.30, 0.28, 1.0), 0.88, 0.0),
    "MAT_ConcreteDark": ((0.13, 0.135, 0.13, 1.0), 0.92, 0.0),
    "MAT_ChurchStone": ((0.48, 0.45, 0.39, 1.0), 0.86, 0.0),
    "MAT_ChurchBronze": ((0.34, 0.24, 0.10, 1.0), 0.42, 0.9),
    "MAT_ChurchOak": ((0.22, 0.14, 0.08, 1.0), 0.55, 0.0),
    "MAT_ChurchWax": ((0.80, 0.74, 0.58, 1.0), 0.72, 0.0),
    "MAT_ChurchFabricRed": ((0.30, 0.045, 0.04, 1.0), 0.92, 0.0),
    "MAT_ChurchFlame": ((1.0, 0.72, 0.32, 1.0), 0.35, 0.0),
    "MAT_ChurchLampWarm": ((0.95, 0.70, 0.36, 1.0), 0.3, 0.0),
    "MAT_Steel": ((0.34, 0.37, 0.41, 1.0), 0.33, 1.0),
    "MAT_Iron": ((0.032, 0.034, 0.04, 1.0), 0.58, 0.85),
    "MAT_Rust": ((0.19, 0.09, 0.045, 1.0), 0.80, 0.25),
    "MAT_BlackPaint": ((0.012, 0.012, 0.012, 1.0), 0.62, 0.0),
    "MAT_GlassDirty": ((0.11, 0.155, 0.14, 1.0), 0.12, 0.25),
    "MAT_ColdLight": ((0.65, 0.75, 0.72, 1.0), 0.30, 0.0),
})


# ---------------------------------------------------------------------------
#  Peces auxiliars (calaveres, ossos, espelmes)
# ---------------------------------------------------------------------------

def _ct_apply_mods(obj):
    L._set_active(obj)
    for m in list(obj.modifiers):
        bpy.ops.object.modifier_apply(modifier=m.name)


def _ct_tris(obj):
    return sum(max(0, len(pp.vertices) - 2) for pp in obj.data.polygons)


def _ct_clean_mesh(obj, mat, shade=70.0):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    ngons = [f for f in bm.faces if len(f.verts) > 4]
    if ngons:
        bmesh.ops.triangulate(bm, faces=ngons)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(obj.data)
    bm.free()
    L._assign(obj, mat)
    L._shade(obj, shade)


def _ct_remesh_decimate(obj, voxel, smooth_factor, smooth_iters, target_tris,
                        mat, shade=70.0):
    md = obj.modifiers.new("Remesh", "REMESH")
    md.mode = "VOXEL"
    md.voxel_size = voxel
    md.use_smooth_shade = True
    _ct_apply_mods(obj)
    md = obj.modifiers.new("Smooth", "SMOOTH")
    md.factor = smooth_factor
    md.iterations = smooth_iters
    _ct_apply_mods(obj)
    md = obj.modifiers.new("Decimate", "DECIMATE")
    md.decimate_type = "COLLAPSE"
    md.ratio = max(0.01, min(1.0, float(target_tris) / max(1.0, float(_ct_tris(obj)))))
    _ct_apply_mods(obj)
    _ct_clean_mesh(obj, mat, shade)


def _ct_cavity_cup(center, rx, rz, depth, thickness, mat="MAT_CryptCavity",
                   segments=8, rings=2, name="Cavity"):
    """Copa tancada i còncava per a les conques oculars i l'obertura nasal."""
    cx, cy, cz = center
    verts = []
    faces = []
    # Cara frontal còncava (mira cap a -Y): centre fondo i anells cap a la vora.
    front_center = len(verts)
    verts.append((cx, cy + depth, cz))
    front_rings = []
    for k in range(1, rings + 1):
        r = float(k) / float(rings)
        front_rings.append(len(verts))
        for i in range(segments):
            a = tau * i / float(segments)
            verts.append((cx + rx * r * cos(a),
                          cy + depth * (1.0 - r * r),
                          cz + rz * r * sin(a)))
    for i in range(segments):
        j = (i + 1) % segments
        faces.append((front_center, front_rings[0] + i, front_rings[0] + j))
    for k in range(rings - 1):
        a0 = front_rings[k]
        a1 = front_rings[k + 1]
        for i in range(segments):
            j = (i + 1) % segments
            faces.append((a0 + i, a1 + i, a1 + j))
            faces.append((a0 + i, a1 + j, a0 + j))
    # Cara del darrere (convexa, cap a +Y) perquè la peça sigui manifold.
    back_center = len(verts)
    verts.append((cx, cy + depth + thickness, cz))
    back_rings = []
    for k in range(1, rings + 1):
        r = float(k) / float(rings)
        back_rings.append(len(verts))
        for i in range(segments):
            a = tau * i / float(segments)
            verts.append((cx + rx * r * cos(a),
                          cy + depth * (1.0 - r * r) + thickness,
                          cz + rz * r * sin(a)))
    for i in range(segments):
        j = (i + 1) % segments
        faces.append((back_center, back_rings[0] + j, back_rings[0] + i))
    for k in range(rings - 1):
        a0 = back_rings[k]
        a1 = back_rings[k + 1]
        for i in range(segments):
            j = (i + 1) % segments
            faces.append((a0 + i, a1 + j, a1 + i))
            faces.append((a0 + i, a0 + j, a1 + j))
    # Vora que uneix les dues cares.
    fr = front_rings[-1]
    br = back_rings[-1]
    for i in range(segments):
        j = (i + 1) % segments
        faces.append((fr + i, br + i, br + j, fr + j))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new(name, me)
    L.ensure_collection().objects.link(obj)
    L._assign(obj, mat)
    L._shade(obj, 80.0)
    return obj


def skull_parts(center, scale=1.0, yaw=0.0, mat="MAT_CryptBone"):
    """Calavera anatòmica fosa amb Remesh Voxel: neurocrani i os frontal,
    arcs zigomàtics, conques oculars i obertura nasal piriforme excavades amb
    booleà, mandíbula articulada amb branques i condils, i dues fileres de
    dents. Les cavitats porten una copa fosca enfonsada (no boles negres)."""
    s = scale
    bone_mat = mat
    cavity_mat = "MAT_CryptCavity"
    tiny = s < 0.5
    # Es construeix a l'origen i es transforma al final (posició i gir reals).
    parts = []
    base = []
    # Neurocrani allargat endarrere, occipital i os frontal.
    base.append(sphere(0.092 * s, (0, 0.014 * s, 0.062 * s), bone_mat,
                       scale=(1.0, 1.10, 0.94), segments=12, rings=8))
    base.append(sphere(0.078 * s, (0, 0.046 * s, 0.060 * s), bone_mat,
                       scale=(0.94, 0.90, 0.92), segments=10, rings=6))
    base.append(sphere(0.070 * s, (0, -0.028 * s, 0.072 * s), bone_mat,
                       scale=(1.02, 0.86, 0.98), segments=12, rings=8))
    for sx in (-1.0, 1.0):
        # Arc superciliar, cos malar, arc zigomàtic i temporal/mastoide.
        base.append(sphere(0.029 * s, (sx * 0.035 * s, -0.094 * s, 0.062 * s),
                           bone_mat, scale=(1.5, 0.66, 0.58), segments=10, rings=6))
        base.append(sphere(0.026 * s, (sx * 0.066 * s, -0.066 * s, -0.005 * s),
                           bone_mat, scale=(0.95, 1.22, 0.85), segments=10, rings=6))
        base.append(sphere(0.021 * s, (sx * 0.079 * s, -0.030 * s, 0.008 * s),
                           bone_mat, scale=(0.72, 1.65, 0.62), segments=8, rings=5))
        base.append(sphere(0.021 * s, (sx * 0.080 * s, 0.018 * s, -0.024 * s),
                           bone_mat, scale=(0.82, 0.95, 1.25), segments=8, rings=5))
        # Contrafort caní / fosa canina.
        base.append(sphere(0.028 * s, (sx * 0.034 * s, -0.078 * s, -0.016 * s),
                           bone_mat, scale=(0.9, 0.85, 1.15), segments=8, rings=5))
    # Glabel·la, os nasal i maxil·lar.
    base.append(sphere(0.019 * s, (0, -0.103 * s, 0.050 * s), bone_mat,
                       scale=(1.0, 0.72, 0.95), segments=8, rings=5))
    base.append(sphere(0.014 * s, (0, -0.106 * s, 0.020 * s), bone_mat,
                       scale=(0.95, 0.80, 2.0), segments=8, rings=5))
    base.append(sphere(0.048 * s, (0, -0.060 * s, -0.020 * s), bone_mat,
                       scale=(1.0, 0.92, 0.78), segments=12, rings=8))
    base.append(sphere(0.040 * s, (0, -0.088 * s, -0.036 * s), bone_mat,
                       scale=(1.02, 0.72, 0.40), segments=10, rings=6))
    for i in range(7):
        a = (-1.0 + i / 3.0) * 0.038 * s
        yy = -0.093 * s + (a * a) * 5.8 / s
        base.append(sphere(0.010 * s, (a, yy, -0.050 * s), bone_mat,
                           scale=(1.0, 1.0, 0.9), segments=6, rings=4))
    skull = join(base, "SkullBase")
    _ct_remesh_decimate(skull, 0.0045 * s, 0.55, 4, 1000, bone_mat, 75.0)
    # Bucles tallats amb booleà: conques oculars i obertura nasal piriforme.
    cutters = []
    for sx in (-1.0, 1.0):
        cutters.append(sphere(1.0, (sx * 0.038 * s, -0.092 * s, 0.030 * s),
                              bone_mat, scale=(0.030 * s, 0.056 * s, 0.027 * s),
                              segments=16, rings=10))
    nas_pts = [(-0.008 * s, 0.024 * s), (0.008 * s, 0.024 * s),
               (0.016 * s, 0.006 * s), (0.019 * s, -0.010 * s),
               (0.012 * s, -0.027 * s), (0.0, -0.035 * s),
               (-0.012 * s, -0.027 * s), (-0.019 * s, -0.010 * s),
               (-0.016 * s, 0.006 * s)]
    cutters.append(prism_xz(nas_pts, 0.095 * s, y=0.0, mat_name=bone_mat,
                            bevel=0.0, loc=(0, -0.072 * s, 0.004 * s),
                            name="NasCut"))
    for c in cutters:
        md = skull.modifiers.new("Bool", "BOOLEAN")
        md.operation = "DIFFERENCE"
        md.solver = "EXACT"
        md.object = c
        _ct_apply_mods(skull)
    for c in cutters:
        bpy.data.objects.remove(c, do_unlink=True)
    # Segona passada de Remesh Voxel + Smooth per arrodonir les vores.
    md = skull.modifiers.new("Remesh2", "REMESH")
    md.mode = "VOXEL"
    md.voxel_size = 0.0038 * s
    md.use_smooth_shade = True
    _ct_apply_mods(skull)
    md = skull.modifiers.new("Smooth2", "SMOOTH")
    md.factor = 0.35
    md.iterations = 1
    _ct_apply_mods(skull)
    target_skull = 190 if tiny else 390
    md = skull.modifiers.new("Decimate", "DECIMATE")
    md.decimate_type = "COLLAPSE"
    md.ratio = max(0.01, min(1.0, float(target_skull) / max(1.0, float(_ct_tris(skull)))))
    _ct_apply_mods(skull)
    _ct_clean_mesh(skull, bone_mat, 75.0)
    parts.append(skull)
    # Mandíbula: mentó, cos en U, angle, branca ascendent i condil.
    jaw_parts = []
    jaw_parts.append(sphere(0.024 * s, (0, -0.094 * s, -0.090 * s), bone_mat,
                            scale=(1.45, 0.72, 0.72), segments=10, rings=6))
    for sx in (-1.0, 1.0):
        for i in range(1, 7):
            t = i / 6.0
            x = sx * 0.066 * s * (t ** 0.85)
            y = (-0.092 + 0.092 * (t ** 1.55)) * s
            z = (-0.088 + 0.010 * t) * s
            jaw_parts.append(sphere((0.0165 - 0.0025 * t) * s, (x, y, z),
                                    bone_mat, scale=(0.95, 1.15, 0.92),
                                    segments=8, rings=5))
        jaw_parts.append(sphere(0.018 * s, (sx * 0.069 * s, 0.0, -0.078 * s),
                                bone_mat, scale=(0.88, 1.05, 1.15),
                                segments=8, rings=5))
        for k in range(4):
            t = k / 3.0
            x = sx * (0.070 + 0.002 * t) * s
            y = (0.004 + 0.016 * t) * s
            z = (-0.076 + 0.068 * t) * s
            jaw_parts.append(sphere((0.0135 - 0.002 * t) * s, (x, y, z),
                                    bone_mat, scale=(0.72, 1.18, 1.05),
                                    segments=8, rings=5))
        jaw_parts.append(sphere(0.0115 * s, (sx * 0.073 * s, 0.019 * s, -0.007 * s),
                                bone_mat, scale=(1.1, 0.95, 0.82),
                                segments=8, rings=5))
    jaw = join(jaw_parts, "JawBase")
    _ct_remesh_decimate(jaw, 0.004 * s, 0.55, 3, 75 if tiny else 150,
                        bone_mat, 75.0)
    parts.append(jaw)
    # Conques fosques còncaves (no boles negres convexes).
    cup_segments = 6 if tiny else 8
    for sx in (-1.0, 1.0):
        parts.append(_ct_cavity_cup((sx * 0.038 * s, -0.094 * s, 0.030 * s),
                                    0.034 * s, 0.031 * s, 0.045 * s,
                                    0.010 * s, cavity_mat, cup_segments, 2))
    parts.append(_ct_cavity_cup((0.0, -0.086 * s, 0.0), 0.022 * s, 0.032 * s,
                                0.040 * s, 0.010 * s, cavity_mat, cup_segments, 1))
    # Dues fileres de dents: incisius amples al davant i molars més curts.
    upper_count = 5 if tiny else 8
    lower_count = 4 if tiny else 7
    for i in range(upper_count):
        fx = (i - (upper_count - 1) * 0.5) / max(1.0, upper_count * 0.5)
        x = fx * 0.040 * s
        y = (-0.097 + fx * fx * 0.020) * s
        w = (0.0100 if abs(fx) < 0.5 else 0.0088) * s
        h = (0.019 if abs(fx) < 0.5 else 0.016) * s
        parts.append(box((w, 0.011 * s, h), (x, y, -0.051 * s - h * 0.5),
                         mat_name=bone_mat, bevel=0.0, name="UpperTooth"))
    for i in range(lower_count):
        fx = (i - (lower_count - 1) * 0.5) / max(1.0, lower_count * 0.5)
        x = fx * 0.035 * s
        y = (-0.091 + fx * fx * 0.018) * s
        w = 0.0090 * s
        h = (0.015 if abs(fx) < 0.5 else 0.013) * s
        parts.append(box((w, 0.010 * s, h), (x, y, -0.067 * s - h * 0.5),
                         mat_name=bone_mat, bevel=0.0, name="LowerTooth"))
    cx, cy, cz = center
    xf = Matrix.Translation((cx, cy, cz)) @ Matrix.Rotation(yaw, 4, "Z")
    for o in parts:
        o.matrix_world = xf @ o.matrix_world
    return parts


def bone_parts(p0, p1, radius=0.021, mat="MAT_CryptBone"):
    """Os llarg orgànic: diàfisi estreta i corbada amb epífisis eixamplades i
    lobulades als dos caps (sense cilindres rectes ni esferes)."""
    a = Vector(p0)
    b = Vector(p1)
    axis = b - a
    if axis.length < 1e-5:
        return []
    rot = axis.to_track_quat("Z", "Y")
    segments = 6
    # (t, factor de radi, allargament lateral, lobulació de l'epífisi)
    profile = [
        (0.00, 0.72, 0.95, 0.0), (0.06, 1.02, 1.32, 0.18),
        (0.16, 0.82, 1.10, 0.10), (0.50, 0.58, 0.92, 0.0),
        (0.84, 0.82, 1.10, 0.10), (0.94, 1.02, 1.32, 0.18),
        (1.00, 0.72, 0.95, 0.0),
    ]
    verts = []
    rings = []
    for (t, rf, ex, notch) in profile:
        center = a + axis * t
        rings.append(len(verts))
        for i in range(segments):
            ang = tau * i / float(segments)
            lobe = 1.0 + notch * cos(2.0 * ang)
            rr = radius * rf * lobe
            px = rr * ex * cos(ang)
            py = rr * sin(ang)
            bow = radius * 0.12 * sin(pi * t)
            q = center + rot @ Vector((px, py + bow, 0.0))
            verts.append((q.x, q.y, q.z))
    faces = []
    for k in range(len(rings) - 1):
        r0 = rings[k]
        r1 = rings[k + 1]
        for i in range(segments):
            j = (i + 1) % segments
            faces.append((r0 + i, r0 + j, r1 + j, r1 + i))
    for ring_idx, tip, flip in ((rings[0], a, False), (rings[-1], b, True)):
        ci = len(verts)
        verts.append((tip.x, tip.y, tip.z))
        for i in range(segments):
            j = (i + 1) % segments
            if flip:
                faces.append((ci, ring_idx + i, ring_idx + j))
            else:
                faces.append((ci, ring_idx + j, ring_idx + i))
    me = bpy.data.meshes.new("Bone")
    me.from_pydata(verts, [], faces)
    me.update()
    obj = bpy.data.objects.new("Bone", me)
    L.ensure_collection().objects.link(obj)
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    L._assign(obj, mat)
    L._shade(obj, 65.0)
    return [obj]


def candle_parts(x, y, z, h=0.32, r=0.040, lit=True, yaw=0.0,
                 wax="MAT_ChurchWax", flame="MAT_ChurchFlame"):
    p = [cylinder(r, h, (x, y, z + h * 0.5), mat_name=wax, segments=10, bevel=0.006)]
    # Pruna de cera desfeta davall del ble
    p.append(lathe([(r * 0.98, 0.0), (r * 0.86, r * 0.55), (r * 0.30, r * 0.95)],
                   mat_name=wax, segments=10,
                   loc=(x, y, z + h - 0.002)))
    if lit:
        p.append(cylinder(0.004, 0.028, (x, y, z + h + 0.018), mat_name="MAT_Iron",
                          segments=6))
        p.append(sphere(r * 0.42, (x, y, z + h + 0.025 + r * 0.85), mat_name=flame,
                        scale=(0.72, 0.72, 1.75), segments=6, rings=4))
    return p


# ---------------------------------------------------------------------------
# 1. Nitxol (loculus) de la galeria
# ---------------------------------------------------------------------------
def ct_loculus_niche():
    p = []
    # Marc de formigó vist
    p.append(box((1.06, 0.26, 0.10), (0, -0.13, 0.36), mat_name="MAT_ConcreteRaw", bevel=0.018))
    p.append(box((1.06, 0.30, 0.105), (0, -0.15, -0.36), mat_name="MAT_ConcreteRaw", bevel=0.018))
    for sx in (-0.4875, 0.4875):
        p.append(box((0.085, 0.26, 0.78), (sx, -0.13, 0.0), mat_name="MAT_ConcreteRaw", bevel=0.014))
    # Fons humit i lleixa de pedra
    p.append(box((0.90, 0.035, 0.62), (0, -0.028, 0.0), mat_name="MAT_CryptWetConcrete", bevel=0.006))
    p.append(box((0.89, 0.24, 0.05), (0, -0.14, -0.286), mat_name="MAT_ChurchStone", bevel=0.01))
    # Fila de juntes d'encofrat i placa de bronze numerada
    for sz in (-0.12, 0.12):
        p.append(box((0.90, 0.012, 0.014), (0, -0.024, sz), mat_name="MAT_ConcreteDark", bevel=0.002))
    p.append(box((0.23, 0.016, 0.065), (0.30, -0.307, -0.36), mat_name="MAT_ChurchBronze", bevel=0.006))
    for sx in (0.20, 0.40):
        p.append(cylinder(0.011, 0.012, (sx, -0.318, -0.36), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_Iron", segments=8))
    return finish_asset(p, "CT_LoculusNiche")


# ---------------------------------------------------------------------------
# 2. Nitxol trencat
# ---------------------------------------------------------------------------
def ct_loculus_broken():
    p = []
    p.append(box((1.06, 0.30, 0.105), (0, -0.15, -0.36), mat_name="MAT_ConcreteRaw", bevel=0.018))
    p.append(box((0.085, 0.26, 0.78), (-0.4875, -0.13, 0.0), mat_name="MAT_ConcreteRaw", bevel=0.014))
    # Costat dret trencat a mitja alcada
    p.append(box((0.085, 0.26, 0.42), (0.4875, -0.13, -0.18), mat_name="MAT_ConcreteRaw", bevel=0.014))
    # Llinda partida i desplomada
    p.append(box((0.62, 0.26, 0.10), (-0.20, -0.13, 0.36), rot=(0, radians(2.5), 0),
                 mat_name="MAT_ConcreteRaw", bevel=0.018))
    p.append(box((0.46, 0.24, 0.095), (0.36, -0.14, 0.30), rot=(radians(7), radians(-17), radians(9)),
                 mat_name="MAT_ConcreteRaw", bevel=0.016))
    p.append(box((0.90, 0.035, 0.62), (0, -0.028, 0.0), mat_name="MAT_CryptWetConcrete", bevel=0.006))
    p.append(box((0.89, 0.24, 0.05), (0, -0.14, -0.286), mat_name="MAT_ChurchStone", bevel=0.01))
    # Runa dins el nitxol i un os partit
    for i, (x, z, rot) in enumerate([(-0.34, -0.24, 0.2), (-0.15, -0.25, 0.9), (0.08, -0.24, -0.4)]):
        p.append(box((0.20, 0.17, 0.11), (x, -0.15, z), rot=(0.1 * i, rot, 0.15),
                     mat_name="MAT_ConcreteRaw", bevel=0.02))
    p += bone_parts((-0.18, -0.16, -0.225), (0.22, -0.12, -0.205), 0.020)
    return finish_asset(p, "CT_LoculusBroken")


# ---------------------------------------------------------------------------
# 3. Pila d'ossos
# ---------------------------------------------------------------------------
def ct_bone_stack():
    rng = random.Random(41)
    p = []
    # Os gran de base i feix de costelles
    for i in range(9):
        y = -0.22 + (i % 3) * 0.20
        z = 0.035 + (i // 3) * 0.075
        ang = rng.uniform(-0.5, 0.5)
        dx = cos(ang) * 0.32
        dz = sin(ang) * 0.12
        p += bone_parts((-dx + rng.uniform(-0.06, 0.06), y, z - dz * 0.3),
                        (dx + rng.uniform(-0.06, 0.06), y + rng.uniform(-0.05, 0.05), z + dz),
                        0.021)
    # Costelles corbades
    for i in range(6):
        x = -0.26 + i * 0.105
        p += bone_parts((x, -0.24, 0.10), (x + 0.03, 0.16, 0.26 + 0.02 * (i % 2)), 0.015)
    # Dues calaveres girades
    p += skull_parts((-0.19, -0.06, 0.34), 1.0, radians(-24))
    p += skull_parts((0.20, 0.10, 0.30), 0.94, radians(152))
    for i in range(4):
        x = rng.uniform(-0.25, 0.25)
        y = rng.uniform(-0.2, 0.2)
        p += bone_parts((x, y, 0.46), (x + rng.uniform(-0.16, 0.16), y + rng.uniform(-0.12, 0.12), 0.54),
                        0.018)
    return finish_asset(p, "CT_BoneStack")


# ---------------------------------------------------------------------------
# 4. Munt d'osari
# ---------------------------------------------------------------------------
def ct_ossuary_pile():
    rng = random.Random(77)
    p = []
    # Munt de terra i pedruscall
    p.append(box((1.72, 1.32, 0.16), (0, 0, 0.08), mat_name="MAT_CryptWetConcrete", bevel=0.05))
    p.append(box((1.45, 1.10, 0.14), (0.03, 0.02, 0.21), mat_name="MAT_ConcreteDark", bevel=0.05))
    p.append(box((1.10, 0.86, 0.12), (-0.02, -0.01, 0.31), mat_name="MAT_CryptWetConcrete", bevel=0.04))
    # Capes de cranis
    for row, z in enumerate((0.18, 0.42, 0.64)):
        count = 4 - row
        for i in range(count):
            x = -0.52 + row * 0.22 + i * 0.36
            y = -0.18 + ((i + row) % 2) * 0.34
            p += skull_parts((x + rng.uniform(-0.04, 0.04), y, z), 0.95 + rng.uniform(-0.04, 0.05),
                             radians(rng.uniform(-30, 30) + (0 if i % 2 else 180)))
    # Feix d'ossos llargs travessant el munt
    for i in range(14):
        x0 = rng.uniform(-0.62, 0.62)
        y0 = rng.uniform(-0.48, 0.48)
        z0 = rng.uniform(0.12, 0.58)
        ang = rng.uniform(0, tau)
        ln = rng.uniform(0.32, 0.56)
        p += bone_parts((x0, y0, z0), (x0 + cos(ang) * ln, y0 + sin(ang) * ln * 0.6, z0 + rng.uniform(-0.08, 0.10)),
                        0.020)
    # Calavera solta al capdamunt
    p += skull_parts((0.08, -0.04, 0.80), 1.0, radians(18))
    return finish_asset(p, "CT_OssuaryPile")


# ---------------------------------------------------------------------------
# 5. Sarcofag de formigó
# ---------------------------------------------------------------------------
def ct_sarcophagus():
    p = []
    p.append(box((2.52, 1.22, 0.14), (0, 0, 0.07), mat_name="MAT_ConcreteDark", bevel=0.022))
    p.append(box((2.36, 1.08, 0.62), (0, 0, 0.45), mat_name="MAT_ConcreteRaw", bevel=0.026))
    # Franges d'encofrat i panells laterals
    for sz in (0.24, 0.66):
        p.append(box((2.40, 1.11, 0.03), (0, 0, sz), mat_name="MAT_ConcreteDark", bevel=0.008))
    for sy in (-0.548, 0.548):
        p.append(box((1.86, 0.03, 0.30), (0, sy, 0.45), mat_name="MAT_CryptWetConcrete", bevel=0.012))
    # Tapa esglaonada de pedra
    p.append(box((2.48, 1.20, 0.14), (0, 0, 0.84), mat_name="MAT_ChurchStone", bevel=0.032))
    p.append(box((2.26, 1.00, 0.06), (0, 0, 0.94), mat_name="MAT_ConcreteRaw", bevel=0.018))
    # Creu de bronze incrustada a la tapa
    p.append(box((0.085, 0.64, 0.024), (0, 0, 0.975), mat_name="MAT_ChurchBronze", bevel=0.006))
    p.append(box((0.46, 0.085, 0.024), (0, -0.17, 0.975), mat_name="MAT_ChurchBronze", bevel=0.006))
    # Placa funeraria al frontal
    p.append(box((0.44, 0.022, 0.15), (0, -0.556, 0.45), mat_name="MAT_ChurchBronze", bevel=0.006))
    for sx in (-0.17, 0.17):
        p.append(cylinder(0.012, 0.014, (sx, -0.568, 0.45), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_Iron", segments=8))
    return finish_asset(p, "CT_Sarcophagus")


# ---------------------------------------------------------------------------
# 6. Sarcofag obert amb tapa desplacada
# ---------------------------------------------------------------------------
def ct_sarcophagus_open():
    rng = random.Random(55)
    p = []
    p.append(box((2.52, 1.22, 0.14), (0, 0, 0.07), mat_name="MAT_ConcreteDark", bevel=0.022))
    # Cubeta: fons, parets llargues i testers
    p.append(box((2.36, 1.08, 0.14), (0, 0, 0.21), mat_name="MAT_ConcreteRaw", bevel=0.02))
    for sy in (-0.48, 0.48):
        p.append(box((2.20, 0.12, 0.54), (0, sy, 0.55), mat_name="MAT_ConcreteRaw", bevel=0.02))
    for sx in (-1.06, 1.06):
        p.append(box((0.12, 0.84, 0.54), (sx, 0, 0.55), mat_name="MAT_ConcreteRaw", bevel=0.02))
    p.append(box((2.02, 0.80, 0.04), (0, 0, 0.31), mat_name="MAT_CryptWetConcrete", bevel=0.006))
    # Tapa desplacada cap a la dreta deixant veure l'interior
    p.append(box((2.48, 1.20, 0.14), (0.34, 0, 0.90), rot=(0, 0, radians(3.2)),
                 mat_name="MAT_ChurchStone", bevel=0.032))
    p.append(box((2.26, 1.00, 0.06), (0.34, 0, 1.00), rot=(0, 0, radians(3.2)),
                 mat_name="MAT_ConcreteRaw", bevel=0.018))
    p.append(box((0.085, 0.64, 0.024), (0.34, 0, 1.035), rot=(0, 0, radians(3.2)),
                 mat_name="MAT_ChurchBronze", bevel=0.006))
    p.append(box((0.46, 0.085, 0.024), (0.34, -0.17, 1.035), rot=(0, 0, radians(3.2)),
                 mat_name="MAT_ChurchBronze", bevel=0.006))
    # Esquelet parcial a la part descoberta
    p += skull_parts((-0.62, -0.04, 0.43), 1.0, radians(14))
    for i in range(6):
        y = -0.26 + (i % 2) * 0.24
        z = 0.37 + (i // 2) * 0.035
        p += bone_parts((-0.96 + (i // 2) * 0.02, y, z), (-0.42 + (i % 2) * 0.08, y, z + 0.02), 0.019)
    for i in range(5):
        x = -0.92 + i * 0.085
        p += bone_parts((x, -0.24, 0.38), (x + 0.04, 0.22, 0.44), 0.014)
    # Tros de tapa trencat recolzat a terra
    p.append(prism_xz([(-0.28, 0.0), (0.22, 0.0), (0.30, 0.10), (0.06, 0.20), (-0.20, 0.16)],
                      0.02, y=0.0, mat_name="MAT_ChurchStone", bevel=0.006,
                      loc=(0.92, -0.74, 0.02), rot=(0, 0, radians(-14))))
    return finish_asset(p, "CT_SarcophagusOpen")


# ---------------------------------------------------------------------------
# 7. Altar-reliquiari de formigó i bronze
# ---------------------------------------------------------------------------
def ct_altar_reliquary():
    p = []
    p.append(box((2.96, 1.46, 0.14), (0, 0, 0.07), mat_name="MAT_ConcreteDark", bevel=0.022))
    p.append(box((2.56, 1.14, 0.82), (0, 0, 0.55), mat_name="MAT_ConcreteRaw", bevel=0.028))
    # Franges d'encofrat horitzontals
    for sz in (0.24, 0.86):
        p.append(box((2.60, 1.18, 0.025), (0, 0, sz), mat_name="MAT_ConcreteDark", bevel=0.007))
    # Foratura central amb reixa de bronze i reliquiari fosc al darrere
    p.append(box((1.24, 0.04, 0.44), (0, -0.566, 0.58), mat_name="MAT_CryptWetConcrete", bevel=0.01))
    for sx in (-0.68, 0.68):
        p.append(box((0.08, 0.05, 0.56), (sx, -0.58, 0.58), mat_name="MAT_ChurchBronze", bevel=0.012))
    for sz in (0.30, 0.86):
        p.append(box((1.44, 0.05, 0.08), (0, -0.58, sz), mat_name="MAT_ChurchBronze", bevel=0.012))
    for i in range(7):
        x = -0.51 + i * 0.17
        p.append(cylinder(0.016, 0.48, (x, -0.60, 0.58), mat_name="MAT_Iron", segments=8))
    for sz in (0.44, 0.72):
        p.append(box((1.28, 0.025, 0.036), (0, -0.615, sz), mat_name="MAT_ChurchBronze", bevel=0.006))
    # Sobre de pedra i vora de bronze
    p.append(box((2.90, 1.40, 0.15), (0, 0, 1.035), mat_name="MAT_ChurchStone", bevel=0.03))
    p.append(box((2.76, 1.26, 0.05), (0, 0, 1.135), mat_name="MAT_ConcreteRaw", bevel=0.014))
    p.append(box((2.94, 0.035, 0.10), (0, -0.71, 1.035), mat_name="MAT_ChurchBronze", bevel=0.01))
    # Plaques d'Alpha i Omega i inscripcio frontal
    for sx in (-1.06, 1.06):
        p.append(cylinder(0.095, 0.022, (sx, -0.582, 0.58), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_ChurchBronze", segments=20, bevel=0.006))
        p.append(cylinder(0.054, 0.028, (sx, -0.588, 0.58), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_ConcreteDark", segments=16))
    p.append(box((0.54, 0.018, 0.065), (0, -0.71, 0.10), mat_name="MAT_ChurchBronze", bevel=0.005))
    # Quatre ciris de pedra frustrats a les cantonades del sobre
    for sx in (-1.23, 1.23):
        for sy in (-0.52, 0.52):
            p.append(frustum(0.13, 0.13, 0.09, 0.09, 1.16, 1.26, mat_name="MAT_ConcreteDark",
                             loc=(sx, sy, 0), bevel=0.01))
    return finish_asset(p, "CT_AltarReliquary")


# ---------------------------------------------------------------------------
# 8. Capsa de reliquies amb vidre i bronze
# ---------------------------------------------------------------------------
def ct_reliquary_box():
    p = []
    p.append(box((0.56, 0.38, 0.055), (0, 0, 0.0275), mat_name="MAT_ChurchBronze", bevel=0.012))
    # Nucli fosc interior i panells de vidre brut
    p.append(box((0.44, 0.26, 0.15), (0, 0, 0.135), mat_name="MAT_BlackPaint", bevel=0.01))
    for sy in (-0.145, 0.145):
        p.append(box((0.42, 0.016, 0.13), (0, sy, 0.135), mat_name="MAT_GlassDirty", bevel=0.004))
    for sx in (-0.225, 0.225):
        p.append(box((0.016, 0.26, 0.13), (sx, 0, 0.135), mat_name="MAT_GlassDirty", bevel=0.004))
    # Postes de bronze i tapa a dues aigues
    for sx in (-0.235, 0.235):
        for sy in (-0.155, 0.155):
            p.append(box((0.035, 0.035, 0.18), (sx, sy, 0.14), mat_name="MAT_ChurchBronze", bevel=0.008))
    p.append(prism_xz([(-0.275, 0.215), (0.275, 0.215), (0.18, 0.325), (-0.18, 0.325)],
                      0.34, y=0.0, mat_name="MAT_ChurchBronze", bevel=0.012))
    p.append(box((0.36, 0.03, 0.028), (0, -0.155, 0.255), mat_name="MAT_ChurchBronze", bevel=0.006))
    p.append(box((0.028, 0.03, 0.12), (0, -0.165, 0.30), mat_name="MAT_ChurchBronze", bevel=0.006))
    # Ossos diminuts a l'interior
    p += bone_parts((-0.12, 0.0, 0.10), (0.12, 0.02, 0.11), 0.012)
    p += skull_parts((0.02, -0.02, 0.105), 0.32, 0.0)
    return finish_asset(p, "CT_ReliquaryBox")


# ---------------------------------------------------------------------------
# 9. Conjunt d'espelmes sobre llosa
# ---------------------------------------------------------------------------
def ct_candle_cluster():
    p = []
    p.append(box((0.84, 0.60, 0.08), (0, 0, 0.04), mat_name="MAT_CryptWetConcrete", bevel=0.018))
    p.append(box((0.86, 0.62, 0.025), (0, 0, 0.012), mat_name="MAT_ConcreteDark", bevel=0.006))
    candles = [
        (-0.26, -0.14, 0.30, 0.045, True), (-0.05, -0.18, 0.44, 0.040, True),
        (0.17, -0.12, 0.22, 0.048, True), (0.28, 0.10, 0.36, 0.038, True),
        (0.05, 0.06, 0.52, 0.036, True), (-0.20, 0.14, 0.26, 0.042, True),
        (-0.33, 0.16, 0.14, 0.050, True), (0.13, 0.20, 0.10, 0.046, False),
        (-0.02, -0.06, 0.16, 0.040, False),
    ]
    for i, (x, y, h, r, lit) in enumerate(candles):
        p += candle_parts(x, y, 0.08, h, r, lit, yaw=i * 0.4)
    # Pegats de cera fosa
    for i in range(6):
        a = tau * i / 6.0
        p.append(sphere(0.05, (cos(a) * 0.25, sin(a) * 0.16, 0.088), mat_name="MAT_ChurchWax",
                        scale=(1.3, 1.0, 0.16), segments=10, rings=5))
    return finish_asset(p, "CT_CandleCluster")


# ---------------------------------------------------------------------------
# 10. Llum d'oli penjada (origen al ganxo del sostre)
# ---------------------------------------------------------------------------
def ct_oil_lamp():
    p = []
    p.append(cylinder(0.05, 0.022, (0, 0, -0.011), mat_name="MAT_Iron", segments=14))
    p.append(torus(0.045, 0.012, (0, 0, -0.04), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron",
                   major_seg=14, minor_seg=6))
    # Cadena de baixada
    p.append(cylinder(0.016, 1.04, (0, 0, -0.56), mat_name="MAT_Iron", segments=10))
    for z in (-0.25, -0.55, -0.85):
        p.append(torus(0.035, 0.010, (0, 0, z), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron",
                       major_seg=12, minor_seg=6))
    # Barret cònic i cos de la llanterna
    p.append(lathe([(0.20, -1.13), (0.15, -1.09), (0.08, -1.05), (0.045, -1.00),
                    (0.05, -0.97)], mat_name="MAT_Iron", segments=20, angle=50))
    p.append(cylinder(0.095, 0.24, (0, 0, -1.27), mat_name="MAT_ChurchLampWarm", segments=18))
    # Gàbia de sis barrots i anells
    for i in range(6):
        a = tau * i / 6.0
        x, y = cos(a) * 0.135, sin(a) * 0.135
        p.append(cylinder(0.012, 0.30, (x, y, -1.27), mat_name="MAT_Iron", segments=8))
    for z in (-1.13, -1.27, -1.42):
        p.append(torus(0.135, 0.011, (0, 0, z), mat_name="MAT_Iron", major_seg=18, minor_seg=6))
    # Base, cremador i roseta inferior
    p.append(lathe([(0.135, -1.42), (0.12, -1.46), (0.06, -1.49), (0.035, -1.53),
                    (0.0, -1.55)], mat_name="MAT_Iron", segments=16))
    return finish_asset(p, "CT_OilLamp")


# ---------------------------------------------------------------------------
# 11. Banc de pedra per als fidels
# ---------------------------------------------------------------------------
def ct_stone_bench():
    p = []
    p.append(box((2.20, 0.62, 0.14), (0, 0, 0.49), mat_name="MAT_ChurchStone", bevel=0.028))
    p.append(box((2.24, 0.06, 0.03), (0, -0.30, 0.47), mat_name="MAT_ConcreteDark", bevel=0.008))
    for sx in (-0.78, 0.78):
        p.append(box((0.34, 0.54, 0.42), (sx, 0, 0.21), mat_name="MAT_ConcreteRaw", bevel=0.02))
        p.append(box((0.20, 0.56, 0.30), (sx, 0, 0.21), mat_name="MAT_CryptWetConcrete", bevel=0.012))
    p.append(box((1.50, 0.10, 0.08), (0, 0, 0.36), mat_name="MAT_ConcreteRaw", bevel=0.012))
    return finish_asset(p, "CT_StoneBench")


# ---------------------------------------------------------------------------
# 12. Placa funeraria de paret (origen al pla de la paret, centrada)
# ---------------------------------------------------------------------------
def ct_funerary_plaque():
    p = []
    p.append(box((1.12, 0.06, 0.72), (0, -0.03, 0), mat_name="MAT_ChurchStone", bevel=0.02))
    # Marc de bronze
    for sz in (-0.335, 0.335):
        p.append(box((1.18, 0.03, 0.05), (0, -0.07, sz), mat_name="MAT_ChurchBronze", bevel=0.008))
    for sx in (-0.565, 0.565):
        p.append(box((0.05, 0.03, 0.72), (sx, -0.07, 0), mat_name="MAT_ChurchBronze", bevel=0.008))
    # Creu i text en relleu
    p.append(box((0.055, 0.022, 0.30), (0, -0.072, 0.16), mat_name="MAT_ChurchBronze", bevel=0.006))
    p.append(box((0.20, 0.022, 0.055), (0, -0.072, 0.22), mat_name="MAT_ChurchBronze", bevel=0.006))
    for i, w in enumerate((0.72, 0.62, 0.52, 0.40)):
        p.append(box((w, 0.016, 0.028), (0, -0.066, -0.04 - i * 0.085),
                     mat_name="MAT_BlackPaint", bevel=0.004))
    for sx in (-0.50, 0.50):
        for sz in (-0.31, 0.31):
            p.append(cylinder(0.016, 0.018, (sx, -0.088, sz), rot=(pi * 0.5, 0, 0),
                              mat_name="MAT_Iron", segments=8))
    return finish_asset(p, "CT_FuneraryPlaque")


# ---------------------------------------------------------------------------
# 13. Urna funeraria
# ---------------------------------------------------------------------------
def ct_urn():
    p = []
    p.append(box((0.42, 0.42, 0.06), (0, 0, 0.03), mat_name="MAT_ConcreteDark", bevel=0.012))
    p.append(lathe([(0.0, 0.06), (0.115, 0.06), (0.125, 0.085), (0.105, 0.10),
                    (0.145, 0.16), (0.175, 0.27), (0.16, 0.37), (0.105, 0.43),
                    (0.09, 0.46), (0.125, 0.49), (0.125, 0.52), (0.0, 0.52)],
                   mat_name="MAT_ChurchStone", segments=22))
    for z, r in ((0.115, 0.118), (0.445, 0.105)):
        p.append(torus(r, 0.012, (0, 0, z), mat_name="MAT_ChurchBronze", major_seg=22, minor_seg=6))
    p.append(lathe([(0.13, 0.52), (0.115, 0.55), (0.06, 0.60), (0.02, 0.63), (0.0, 0.64)],
                   mat_name="MAT_ChurchBronze", segments=18))
    p.append(box((0.03, 0.02, 0.09), (0, -0.178, 0.27), mat_name="MAT_ChurchBronze", bevel=0.005))
    p.append(box((0.07, 0.02, 0.03), (0, -0.178, 0.29), mat_name="MAT_ChurchBronze", bevel=0.005))
    return finish_asset(p, "CT_Urn")


# ---------------------------------------------------------------------------
# 14. Reixa de ferro per a nitxols (origen al pla de la paret, centrada)
# ---------------------------------------------------------------------------
def ct_iron_grille():
    p = []
    # Marc
    for sz in (-0.35, 0.35):
        p.append(box((1.04, 0.04, 0.045), (0, -0.035, sz), mat_name="MAT_Iron", bevel=0.008))
    for sx in (-0.50, 0.50):
        p.append(box((0.045, 0.04, 0.72), (sx, -0.035, 0), mat_name="MAT_Iron", bevel=0.008))
    for i in range(7):
        x = -0.375 + i * 0.125
        p.append(cylinder(0.015, 0.68, (x, -0.045, 0), mat_name="MAT_Iron", segments=8))
        p.append(sphere(0.026, (x, -0.045, 0.12), mat_name="MAT_Iron", scale=(1, 1, 1.6), segments=8, rings=5))
    for sz in (-0.10, 0.20):
        p.append(box((1.0, 0.016, 0.06), (0, -0.06, sz), mat_name="MAT_Rust", bevel=0.004))
    # Frontisses i pany
    for sz in (-0.25, 0.25):
        p.append(cylinder(0.028, 0.14, (-0.53, -0.018, sz), mat_name="MAT_Rust", segments=10))
    p.append(box((0.12, 0.035, 0.11), (0.42, -0.062, 0.05), mat_name="MAT_BlackPaint", bevel=0.008))
    p.append(torus(0.045, 0.012, (0.42, -0.085, 0.02), rot=(pi * 0.5, 0, 0), mat_name="MAT_Rust",
                   major_seg=14, minor_seg=6))
    return finish_asset(p, "CT_IronGrille")


# ---------------------------------------------------------------------------
# 15. Munt de runa
# ---------------------------------------------------------------------------
def ct_rubble_pile():
    p = rubble_parts(seed=31, count=15, mats=("MAT_ConcreteRaw", "MAT_ConcreteDark"),
                     rebar_mat="MAT_Rust", size_scale=1.15)
    p.append(box((1.55, 0.95, 0.16), (0.18, 0.12, 0.12), rot=(0.05, 0.16, 0.42),
                 mat_name="MAT_ConcreteRaw", bevel=0.025))
    p.append(box((0.52, 0.40, 0.26), (-0.55, -0.15, 0.16), rot=(-0.1, 0.2, -0.3),
                 mat_name="MAT_ChurchStone", bevel=0.025))
    # Els fragments girats enfonsaven la base 0,25 m: aixequem el conjunt perquè
    # el punt més baix toqui terra i la runa quedi apilada sobre la solera.
    for part in p:
        part.location.z += 0.25
    return finish_asset(p, "CT_RubblePile")


# ---------------------------------------------------------------------------
# 16. Sarcofag desgastat (tapa trencada, esquerdes i molsa)
# ---------------------------------------------------------------------------
def ct_sarcophagus_worn():
    p = []
    p.append(box((2.52, 1.22, 0.14), (0, 0, 0.07), mat_name="MAT_ConcreteDark", bevel=0.022))
    p.append(box((2.36, 1.08, 0.62), (0, 0, 0.45), mat_name="MAT_ConcreteRaw", bevel=0.026))
    for sz in (0.24, 0.66):
        p.append(box((2.40, 1.11, 0.03), (0, 0, sz), mat_name="MAT_ConcreteDark", bevel=0.008))
    for sy in (-0.548, 0.548):
        p.append(box((1.86, 0.03, 0.30), (0, sy, 0.45), mat_name="MAT_CryptWetConcrete", bevel=0.012))
    # Taca de molsa i humitat al frontal i al costat.
    p.append(box((0.72, 0.025, 0.28), (-0.52, -0.556, 0.45), mat_name="MAT_CryptWetConcrete", bevel=0.01))
    p.append(box((0.86, 0.025, 0.17), (0.36, -0.556, 0.61), mat_name="MAT_CryptMoss", bevel=0.01))
    # Tapa partida: meitat esquerra sencera, cantonada dreta desplomada.
    p.append(box((1.66, 1.20, 0.14), (-0.41, 0, 0.835), mat_name="MAT_ChurchStone", bevel=0.032))
    p.append(box((0.62, 0.76, 0.14), (0.64, 0.18, 0.82), rot=(0, radians(3), radians(-4)),
                 mat_name="MAT_ChurchStone", bevel=0.03))
    p.append(box((0.34, 0.50, 0.12), (0.95, -0.26, 0.78), rot=(radians(5), radians(8), radians(13)),
                 mat_name="MAT_ChurchStone", bevel=0.025))
    p.append(box((1.44, 1.00, 0.06), (-0.48, 0, 0.935), mat_name="MAT_ConcreteRaw", bevel=0.018))
    # Creu de bronze que queda dempeus i un tros caigut a terra.
    p.append(box((0.085, 0.64, 0.024), (-0.36, 0, 0.977), mat_name="MAT_ChurchBronze", bevel=0.006))
    p.append(box((0.46, 0.085, 0.024), (-0.36, -0.17, 0.977), mat_name="MAT_ChurchBronze", bevel=0.006))
    p.append(box((0.36, 0.085, 0.022), (1.55, -0.24, 0.013), rot=(0, 0, radians(35)),
                 mat_name="MAT_ChurchBronze", bevel=0.005))
    # Esquerdes fines al frontal.
    p.append(box((0.018, 0.012, 0.40), (0.32, -0.556, 0.43), rot=(0, radians(14), 0),
                 mat_name="MAT_BlackPaint", bevel=0.002))
    p.append(box((0.016, 0.012, 0.26), (0.37, -0.556, 0.34), rot=(0, radians(-19), 0),
                 mat_name="MAT_BlackPaint", bevel=0.002))
    # Molsa a la tapa i al sòcol.
    for mx, my, mz, r in [(-0.95, 0.30, 0.705, 0.12), (0.62, 0.44, 0.735, 0.10),
                          (-1.12, 0.05, 0.155, 0.10), (-0.40, 0.58, 0.16, 0.075)]:
        p.append(sphere(r, (mx, my, mz), mat_name="MAT_CryptMoss", scale=(1.8, 1.2, 0.32),
                        segments=10, rings=5))
    return finish_asset(p, "CT_SarcophagusWorn")


# ---------------------------------------------------------------------------
# 17. Urna trencada amb fragments i tapa caiguda
# ---------------------------------------------------------------------------
def ct_urn_broken():
    p = []
    p.append(box((0.42, 0.42, 0.06), (0, 0, 0.03), mat_name="MAT_ConcreteDark", bevel=0.012))
    # Cos de l'urna escapçat i amb la vora trencada.
    p.append(lathe([(0.0, 0.06), (0.115, 0.06), (0.125, 0.085), (0.105, 0.10),
                    (0.145, 0.16), (0.175, 0.27), (0.17, 0.32), (0.15, 0.345),
                    (0.0, 0.33)], mat_name="MAT_ChurchStone", segments=18))
    p.append(torus(0.118, 0.012, (0, 0, 0.115), mat_name="MAT_ChurchBronze", major_seg=18, minor_seg=6))
    p.append(torus(0.148, 0.011, (0, 0, 0.35), mat_name="MAT_ChurchBronze", major_seg=18, minor_seg=6))
    # Interior fosc de l'urna oberta.
    p.append(cylinder(0.135, 0.02, (0, 0, 0.336), mat_name="MAT_BlackPaint", segments=18))
    # Tapa tombada a terra al costat.
    p.append(cylinder(0.10, 0.045, (0.42, -0.12, 0.04), rot=(radians(5), 0, 0),
                      mat_name="MAT_ChurchBronze", segments=18, bevel=0.01))
    p.append(sphere(0.035, (0.42, -0.12, 0.078), mat_name="MAT_ChurchBronze", segments=10, rings=5))
    # Fragments de pedra i un tros de bronze, plans a terra.
    for sx, sy, yaw, mat in [(-0.34, -0.20, 0.4, "MAT_ChurchStone"),
                             (-0.26, 0.24, -0.3, "MAT_ChurchStone"),
                             (0.30, 0.27, 0.7, "MAT_ChurchStone"),
                             (0.05, -0.33, 1.1, "MAT_ChurchBronze")]:
        p.append(box((0.16, 0.12, 0.045), (sx, sy, 0.034), rot=(radians(4), 0, yaw),
                     mat_name=mat, bevel=0.012))
    # Molsa a la base.
    p.append(sphere(0.085, (-0.15, 0.10, 0.07), mat_name="MAT_CryptMoss",
                    scale=(1.5, 1.2, 0.32), segments=10, rings=5))
    return finish_asset(p, "CT_UrnBroken")


# ---------------------------------------------------------------------------
# 18. Cera consumida: espelmes apagades, metxes i bassals de cera
# ---------------------------------------------------------------------------
def ct_candle_stubs():
    p = []
    p.append(cylinder(0.34, 0.02, (0, 0, 0.01), mat_name="MAT_CryptWetConcrete", segments=18, bevel=0.006))
    # Bassals de cera fosa.
    for x, y, r in [(-0.14, -0.08, 0.13), (0.12, 0.10, 0.11), (0.05, -0.16, 0.09), (-0.2, 0.16, 0.08)]:
        p.append(sphere(r, (x, y, 0.026), mat_name="MAT_ChurchWax", scale=(1.15, 1.0, 0.22),
                        segments=10, rings=5))
    # Espelmes consumides dempeus amb metxa fosca.
    stubs = [
        (-0.18, 0.04, 0.035, 0.14), (-0.04, -0.14, 0.042, 0.08), (0.10, -0.05, 0.038, 0.17),
        (0.17, 0.13, 0.045, 0.055), (-0.02, 0.13, 0.040, 0.11), (0.22, -0.11, 0.035, 0.04),
        (-0.21, -0.12, 0.032, 0.06),
    ]
    for i, (x, y, r, h) in enumerate(stubs):
        p.append(cylinder(r, h, (x, y, 0.02 + h * 0.5), mat_name="MAT_ChurchWax", segments=10, bevel=0.006))
        p.append(lathe([(r * 0.98, 0.0), (r * 0.84, r * 0.5), (r * 0.30, r * 0.9)],
                       mat_name="MAT_ChurchWax", segments=10, loc=(x, y, 0.02 + h - 0.002)))
        p.append(cylinder(0.0035, 0.035, (x, y, 0.02 + h + 0.018), mat_name="MAT_BlackPaint", segments=5))
        p.append(sphere(0.012, (x, y, 0.02 + h + 0.036), mat_name="MAT_BlackPaint",
                        scale=(1.0, 1.0, 1.4), segments=6, rings=4))
    # Dues espelmes caigudes.
    for x, y, yaw in [(0.30, 0.04, 0.4), (-0.30, 0.20, -0.6)]:
        p.append(cylinder(0.036, 0.13, (x, y, 0.037), rot=(pi * 0.5, 0, yaw),
                          mat_name="MAT_ChurchWax", segments=10, bevel=0.006))
        p.append(cylinder(0.004, 0.03, (x + cos(yaw) * 0.075, y + sin(yaw) * 0.075, 0.037),
                          rot=(pi * 0.5, 0, yaw), mat_name="MAT_BlackPaint", segments=5))
    return finish_asset(p, "CT_CandleStubs")


# ---------------------------------------------------------------------------
# 19. Ossos escampats i dues calaveres a terra
# ---------------------------------------------------------------------------
def ct_bone_scatter():
    rng = random.Random(91)
    p = []
    p += skull_parts((-0.24, 0.10, 0.082), 0.86, radians(28))
    p += skull_parts((0.27, -0.13, 0.076), 0.80, radians(-48))
    # Ossos llargs escampats, amb el centre a l'altura del radi per reposar a terra.
    for i in range(9):
        ang = rng.uniform(0, tau)
        ln = rng.uniform(0.22, 0.46)
        cx = rng.uniform(-0.32, 0.32)
        cy = rng.uniform(-0.28, 0.28)
        hx = cos(ang) * ln * 0.5
        hy = sin(ang) * ln * 0.5
        z = 0.036 + (i % 2) * 0.005
        p += bone_parts((cx - hx, cy - hy, z), (cx + hx, cy + hy, z), 0.019)
    # Costelles i escllets petits.
    for i in range(3):
        x = -0.05 + i * 0.18
        p.append(sphere(0.045, (x, 0.22 - i * 0.05, 0.02), mat_name="MAT_CryptBone",
                        scale=(1.4, 0.8, 0.35), segments=8, rings=4))
    for i in range(4):
        p.append(box((0.07, 0.035, 0.025), (rng.uniform(-0.36, 0.36), rng.uniform(-0.3, 0.3), 0.015),
                     rot=(0, rng.uniform(0, 3.0), 0), mat_name="MAT_CryptBone", bevel=0.006))
    return finish_asset(p, "CT_BoneScatter")


# ---------------------------------------------------------------------------
# 20. Reixa de nínxol deformada (origen al pla de la paret, centrada)
# ---------------------------------------------------------------------------
def ct_grille_bent():
    p = []
    # Marc doblegat dins el pla de la paret: barres superior i inferior girades
    # i brancal dret despenjat (les girs només són al pla XZ per no traspassar la paret).
    p.append(box((0.98, 0.04, 0.045), (-0.04, -0.04, 0.33), rot=(0, radians(3), 0),
                 mat_name="MAT_Iron", bevel=0.008))
    p.append(box((1.0, 0.04, 0.045), (0.02, -0.04, -0.34), rot=(0, radians(-2), 0),
                 mat_name="MAT_Iron", bevel=0.008))
    p.append(box((0.045, 0.04, 0.68), (-0.48, -0.04, 0), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((0.045, 0.05, 0.66), (0.46, -0.065, -0.01), rot=(radians(4), radians(6), radians(5)),
                 mat_name="MAT_Iron", bevel=0.008))
    # Barrots restants, alguns doblegats dins el pla i un de trencat.
    bars = [
        (-0.34, 0.02, -5, -0.045, 0.62), (-0.18, -0.04, 3, -0.045, 0.62),
        (0.00, 0.05, 0, -0.045, 0.62), (0.22, -0.08, -6, -0.045, 0.28),
        (0.34, -0.10, 8, -0.05, 0.54),
    ]
    for i, (x, _dy, ry, cy, h) in enumerate(bars):
        zc = 0.18 if i == 3 else (0.02 if i != 4 else 0.07)
        p.append(box((0.03, 0.03, h), (x, cy, zc), rot=(0, radians(ry), 0),
                     mat_name="MAT_Iron", bevel=0.006))
    # Barrot trencat caigut dins el marc i tros de ferro rovellat.
    p.append(box((0.30, 0.03, 0.03), (0.14, -0.085, -0.25), rot=(radians(6), radians(42), radians(14)),
                 mat_name="MAT_Rust", bevel=0.006))
    p.append(box((0.96, 0.016, 0.06), (-0.02, -0.06, -0.11), mat_name="MAT_Rust", bevel=0.004))
    # Frontisses i pany penjant.
    p.append(cylinder(0.028, 0.14, (-0.52, -0.045, 0.22), mat_name="MAT_Rust", segments=10))
    for sz in (-0.24, 0.24):
        p.append(cylinder(0.028, 0.12, (-0.52, -0.045, sz), mat_name="MAT_Rust", segments=10))
    p.append(box((0.12, 0.035, 0.11), (0.42, -0.085, -0.02), rot=(0, 0, radians(-14)),
                 mat_name="MAT_BlackPaint", bevel=0.008))
    p.append(torus(0.045, 0.012, (0.44, -0.10, -0.10), rot=(radians(80), 0, 0), mat_name="MAT_Rust",
                   major_seg=14, minor_seg=6))
    return finish_asset(p, "CT_IronGrilleBent")


BUILDERS = [
    ("CT_LoculusNiche", ct_loculus_niche),
    ("CT_LoculusBroken", ct_loculus_broken),
    ("CT_BoneStack", ct_bone_stack),
    ("CT_OssuaryPile", ct_ossuary_pile),
    ("CT_Sarcophagus", ct_sarcophagus),
    ("CT_SarcophagusOpen", ct_sarcophagus_open),
    ("CT_SarcophagusWorn", ct_sarcophagus_worn),
    ("CT_AltarReliquary", ct_altar_reliquary),
    ("CT_ReliquaryBox", ct_reliquary_box),
    ("CT_CandleCluster", ct_candle_cluster),
    ("CT_CandleStubs", ct_candle_stubs),
    ("CT_BoneScatter", ct_bone_scatter),
    ("CT_OilLamp", ct_oil_lamp),
    ("CT_StoneBench", ct_stone_bench),
    ("CT_FuneraryPlaque", ct_funerary_plaque),
    ("CT_Urn", ct_urn),
    ("CT_UrnBroken", ct_urn_broken),
    ("CT_IronGrille", ct_iron_grille),
    ("CT_IronGrilleBent", ct_grille_bent),
    ("CT_RubblePile", ct_rubble_pile),
]


def validate(obj):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    ngons = sum(1 for f in bm.faces if len(f.verts) > 4)
    non_manifold = sum(1 for e in bm.edges if not e.is_manifold)
    degenerate = sum(1 for f in bm.faces if f.calc_area() < 1e-10)
    volume = bm.calc_volume(signed=True)
    bm.free()
    return ngons, non_manifold, degenerate, volume


def run(restart=True):
    if restart:
        L.new_scene()
    else:
        L.ensure_collection()
    objs = []
    errors = []
    for name, fn in BUILDERS:
        print("=== BUILD", name)
        obj = fn()
        objs.append(obj)
        ng, nm, dg, vol = validate(obj)
        print("VALIDATE %s ngons=%d nonmanifold=%d degenerate=%d volume=%.5f" % (name, ng, nm, dg, vol))
        if ng or nm or dg or vol <= 0.0:
            errors.append((name, ng, nm, dg, vol))
    if errors:
        raise RuntimeError("Assets amb incidencies: %s" % errors)
    return objs


def build_and_save():
    objs = run(restart=True)
    L.arrange_showroom(objs, spacing_x=4.5, cols=5, spacing_y=4.5)
    bpy.context.preferences.filepaths.save_version = 0
    blend = os.path.join(os.path.dirname(os.path.abspath(__file__)), "catacumbes_brutalist_source.blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend)
    print("TOTAL", len(objs))


if __name__ == "__main__":
    build_and_save()
