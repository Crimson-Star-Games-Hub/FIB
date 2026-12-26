"""Kit d'assets del Camp dels Vandals (Brutalista / bricolatge salvatge).

Geometria procedural propia feta amb els ajudants compartits del projecte
(`mansion_builder_lib` i `brutalist_asset_lib`). Els materials MAT_* es
substitueixen a Godot per `HeroMaterialLibrary` (PBR + hero_pbr.gdshader).

Execucio:
    blender --background --python build_camp_assets.py
o, des de Blender:
    exec(open(r"...\\build_camp_assets.py", encoding="utf-8").read(), globals())
    objs = run(True)
"""
import os
import sys
import importlib
import random
from math import radians, degrees, sin, cos, tan, pi, tau, sqrt, atan2, exp

import bpy
import bmesh
from mathutils import Vector, Matrix, noise as mnoise

sys.path.insert(0, r"F:\FIB\fib\assets\models\mansion_hero_source")
sys.path.insert(0, r"F:\FIB\fib\assets\models\brutalist_source_common")
import mansion_builder_lib as L
importlib.reload(L)
import brutalist_asset_lib as B
importlib.reload(B)
from mansion_builder_lib import (box, bar3, lathe, cylinder, torus, sphere,
                                 prism_xz, join)

CAMP_ROOT = r"F:\FIB\fib\assets\models\camp_vandals"
os.makedirs(CAMP_ROOT, exist_ok=True)
L.ROOT = CAMP_ROOT

# Materials propis del camp (la resta son MAT_* ja existents al projecte).
L.MATERIALS.update({
    # Fusta, xapa i teles pròpies del camp (textures PBR més fines i humides).
    "MAT_CampWood": ((0.38, 0.27, 0.17, 1.0), 0.86, 0.0),
    "MAT_CampWoodDark": ((0.17, 0.12, 0.08, 1.0), 0.88, 0.0),
    "MAT_CampTarp": ((0.40, 0.36, 0.26, 1.0), 0.96, 0.0),
    "MAT_CampTarpPatch": ((0.23, 0.27, 0.18, 1.0), 0.96, 0.0),
    "MAT_CampTarpDark": ((0.20, 0.18, 0.125, 1.0), 0.96, 0.0),
    "MAT_CampClothRed": ((0.35, 0.055, 0.04, 1.0), 0.92, 0.0),
    "MAT_CampClothDark": ((0.23, 0.075, 0.065, 1.0), 0.93, 0.0),
    "MAT_VandalPaint": ((0.42, 0.05, 0.035, 1.0), 0.62, 0.15),
    "MAT_ScrapCorrugated": ((0.30, 0.24, 0.18, 1.0), 0.70, 0.5),
    "MAT_CampIron": ((0.16, 0.13, 0.11, 1.0), 0.68, 0.55),
    "MAT_CampBark": ((0.23, 0.195, 0.155, 1.0), 0.96, 0.0),
    "MAT_CampHorn": ((0.28, 0.23, 0.17, 1.0), 0.54, 0.0),
    "MAT_VandalBone": ((0.62, 0.56, 0.43, 1.0), 0.68, 0.0),
    "MAT_VandalTeeth": ((0.74, 0.68, 0.55, 1.0), 0.44, 0.0),
    "MAT_RubberTire": ((0.026, 0.026, 0.03, 1.0), 0.94, 0.0),
    "MAT_DrugGlass": ((0.20, 0.42, 0.25, 1.0), 0.10, 0.15),
    "MAT_DrugResidue": ((0.38, 0.88, 0.24, 1.0), 0.28, 0.0),
    "MAT_VandalPlastic": ((0.70, 0.68, 0.60, 1.0), 0.42, 0.0),
    "MAT_FuelBlue": ((0.12, 0.23, 0.37, 1.0), 0.50, 0.35),
    "MAT_CampDark": ((0.025, 0.023, 0.02, 1.0), 0.90, 0.0),
    # Compartits amb altres kits (Godot els substitueix per HeroMaterialLibrary).
    "MAT_MooringRope": ((0.38, 0.31, 0.20, 1.0), 0.95, 0.0),
    "MAT_Mattress": ((0.42, 0.38, 0.30, 1.0), 0.95, 0.0),
    "MAT_ConcreteRaw": ((0.34, 0.33, 0.30, 1.0), 0.90, 0.0),
    "MAT_ConcreteDark": ((0.14, 0.14, 0.135, 1.0), 0.92, 0.0),
    "MAT_Plywood": ((0.34, 0.25, 0.14, 1.0), 0.80, 0.0),
    "MAT_Paper": ((0.62, 0.60, 0.50, 1.0), 0.90, 0.0),
    "MAT_Rust": ((0.30, 0.14, 0.07, 1.0), 0.78, 0.35),
    "MAT_Steel": ((0.30, 0.33, 0.36, 1.0), 0.36, 0.95),
    "MAT_Iron": ((0.06, 0.065, 0.07, 1.0), 0.56, 0.85),
    "MAT_CopperPatina": ((0.24, 0.42, 0.34, 1.0), 0.58, 0.6),
    "MAT_BrassAged": ((0.56, 0.40, 0.18, 1.0), 0.44, 0.95),
    "MAT_GlassDirty": ((0.12, 0.18, 0.16, 1.0), 0.12, 0.25),
    "MAT_Blood": ((0.26, 0.035, 0.03, 1.0), 0.35, 0.0),
    "MAT_Ember": ((0.85, 0.20, 0.04, 1.0), 0.40, 0.0),
    "MAT_PorchLamp": ((0.95, 0.68, 0.36, 1.0), 0.32, 0.0),
    "MAT_CampfireFlame": ((1.0, 0.42, 0.10, 1.0), 0.38, 0.0),
})

WOOD = "MAT_CampWood"
WOOD_D = "MAT_CampWoodDark"
RUST = "MAT_Rust"
IRON = "MAT_Iron"
STEEL = "MAT_Steel"
CORR = "MAT_ScrapCorrugated"
RED = "MAT_VandalPaint"
PAINT = "MAT_VandalPaint"
CLOTH = "MAT_CampClothRed"
CLOTH_D = "MAT_CampClothDark"
TARP = "MAT_CampTarp"
TARP_P = "MAT_CampTarpPatch"
TARP_D = "MAT_CampTarpDark"
BONE = "MAT_VandalBone"
TEETH = "MAT_VandalTeeth"
IRON_C = "MAT_CampIron"
BARK = "MAT_CampBark"
HORN = "MAT_CampHorn"
ROPE = "MAT_MooringRope"
DARK = "MAT_CampDark"
RUBBER = "MAT_RubberTire"
GLASS = "MAT_DrugGlass"
RESIDUE = "MAT_DrugResidue"
PLASTIC = "MAT_VandalPlastic"


# ===========================================================================
#  Ajudes geometriques
# ===========================================================================
def rod(p0, p1, r=0.03, mat=RUST, segs=8, bevel=0.0, name="Rod"):
    return B.cyl_between(p0, p1, r, mat, segs, bevel, name)


def beam(p0, p1, w=0.1, d=0.1, mat=WOOD_D, bevel=0.012, name="Beam"):
    return bar3(p0, p1, w, d, mat, bevel, name)


def spike(base, tip, r=0.07, mat=WOOD_D, segs=8, name="Spike"):
    """Cone punxegut de ràdi `r` a la base fins a `tip`."""
    d = Vector(tip) - Vector(base)
    length = max(d.length, 0.05)
    obj = lathe([(r, 0.0), (r * 0.62, length * 0.5), (0.012, length)],
                mat, segs, (0, 0, 0), (0, 0, 0), 35.0, name)
    B._orient(obj, d.normalized().to_track_quat("Z", "Y"), Vector(base))
    return obj


def mesh_obj(verts, faces, mat, name, smooth=True, angle=65.0):
    """Crea un objecte malla a partir de vèrtexs i cares, amb normals
    recalculades, material i ombrejat suau."""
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
    L.ensure_collection().objects.link(obj)
    L._assign(obj, mat)
    if smooth:
        L._shade(obj, angle)
    return obj


def ellipsoid(center, radii, mat, rot=(0, 0, 0), segs=12, rings=8, name="Ellipsoid"):
    """El·lipsoide amb eixos (rx, ry, rz) i rotació opcional."""
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segs, ring_count=rings,
                                         radius=1.0, location=(0, 0, 0))
    obj = bpy.context.active_object
    obj.name = name
    obj.scale = radii
    L._set_active(obj)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.rotation_euler = rot
    obj.location = center
    L._shade(obj, 75.0)
    L._assign(obj, mat)
    L._link_to_export(obj)
    return obj


def sample_path(points, steps=4):
    """Catmull-Rom obert per convertir una polilínia en corba suau."""
    pts = [Vector(p) for p in points]
    if len(pts) < 3:
        return pts
    out = []
    for i in range(len(pts) - 1):
        p0 = pts[max(0, i - 1)]
        p1 = pts[i]
        p2 = pts[i + 1]
        p3 = pts[min(len(pts) - 1, i + 2)]
        for s in range(steps):
            t = float(s) / float(steps)
            t2 = t * t
            t3 = t2 * t
            out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t
                              + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
                              + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
    out.append(pts[-1])
    return out


def _sample_radii(radii, n, i):
    t = float(i) / float(max(1, n - 1))
    if callable(radii):
        return float(radii(t))
    if isinstance(radii, (int, float)):
        return float(radii)
    if len(radii) == n:
        return float(radii[i])
    f = t * float(len(radii) - 1)
    k = min(len(radii) - 2, int(f))
    return float(radii[k]) * (1.0 - (f - k)) + float(radii[k + 1]) * (f - k)


def tube_mesh(points, radii, sides=8, mat=BONE, name="Tube", cap=True):
    """Tub orgànic al llarg d'una polilínia amb radis variables."""
    pts = [Vector(p) for p in points]
    n = len(pts)
    if n < 2:
        return None
    tangents = []
    for i in range(n):
        if i == 0:
            t = pts[1] - pts[0]
        elif i == n - 1:
            t = pts[-1] - pts[-2]
        else:
            t = pts[i + 1] - pts[i - 1]
        if t.length < 1e-7:
            t = Vector((0, 0, 1))
        tangents.append(t.normalized())
    helper = Vector((0, 0, 1)) if abs(tangents[0].z) < 0.85 else Vector((1, 0, 0))
    nrm = tangents[0].cross(helper).normalized()
    verts = []
    rings = []
    for i, p in enumerate(pts):
        t = tangents[i]
        nrm = nrm - t * nrm.dot(t)
        if nrm.length < 1e-5:
            helper = Vector((0, 0, 1)) if abs(t.z) < 0.85 else Vector((1, 0, 0))
            nrm = t.cross(helper)
        nrm.normalize()
        bi = t.cross(nrm).normalized()
        r = max(0.001, _sample_radii(radii, n, i))
        ring = []
        for s in range(sides):
            a = tau * float(s) / float(sides)
            ring.append(len(verts))
            verts.append(p + nrm * (cos(a) * r) + bi * (sin(a) * r))
        rings.append(ring)
    faces = []
    for i in range(n - 1):
        a = rings[i]
        b = rings[i + 1]
        for s in range(sides):
            faces.append((a[s], a[(s + 1) % sides], b[(s + 1) % sides], b[s]))
    if cap:
        c0 = len(verts)
        verts.append(pts[0])
        c1 = len(verts)
        verts.append(pts[-1])
        for s in range(sides):
            faces.append((c0, rings[0][(s + 1) % sides], rings[0][s]))
            faces.append((c1, rings[-1][s], rings[-1][(s + 1) % sides]))
    return mesh_obj(verts, faces, mat, name)


def _corrugated_mesh(w, h, mat, name, plane="xz", amp=0.013, pitch=0.09,
                     thickness=0.011, seed=0):
    """Planxa ondulada real amb gruix, ones i abonyegadures suaus.
    `plane="xz"`: pla vertical (gruix a Y, ones horitzontals a Z).
    `plane="xy"`: pla de coberta (gruix a Z, ones segons Y)."""
    n_h = max(6, int(round(h / (pitch * 0.58))))
    n_w = max(2, int(round(w / 0.85)))
    verts = []
    front = []
    back = []
    phase = 0.7 + 0.31 * float(seed % 17)
    for j in range(n_h + 1):
        th = float(j) / float(n_h)
        hh = -h * 0.5 + h * th
        # Lleuger abonyegament i deformació de les vores.
        edge_wave = 1.0 + 0.035 * sin(hh * 1.7 + phase)
        row_f = []
        row_b = []
        for i in range(n_w + 1):
            tw = float(i) / float(n_w)
            ww = (-1.0 + 2.0 * tw) * (w * 0.5) * edge_wave
            wave = amp * sin(tau * hh / pitch + phase)
            wave *= 0.86 + 0.14 * sin(hh * 1.3 + ww * 0.7 + phase * 2.0)
            wave += 0.005 * sin(ww * 2.9 + hh * 1.1 + phase)
            if plane == "xz":
                # x=amplada, z=alçada, y=gruix/ona.
                row_f.append(len(verts))
                verts.append(Vector((ww, -wave - thickness * 0.5, hh)))
                row_b.append(len(verts))
                verts.append(Vector((ww, -wave + thickness * 0.5, hh)))
            else:
                # x=amplada, y=llarg, z=gruix/ona.
                row_f.append(len(verts))
                verts.append(Vector((ww, hh, wave + thickness * 0.5)))
                row_b.append(len(verts))
                verts.append(Vector((ww, hh, wave - thickness * 0.5)))
        front.append(row_f)
        back.append(row_b)
    faces = []
    for j in range(n_h):
        for i in range(n_w):
            # Cara frontal (exterior) i del darrere.
            f00 = front[j][i]
            f10 = front[j][i + 1]
            f11 = front[j + 1][i + 1]
            f01 = front[j + 1][i]
            b00 = back[j][i]
            b10 = back[j][i + 1]
            b11 = back[j + 1][i + 1]
            b01 = back[j + 1][i]
            faces.append((f00, f01, f11, f10))
            faces.append((b00, b10, b11, b01))
    # Tanques laterals.
    for j in range(n_h):
        faces.append((front[j][0], back[j][0], back[j + 1][0], front[j + 1][0]))
        faces.append((front[j][n_w], front[j + 1][n_w], back[j + 1][n_w], back[j][n_w]))
    for i in range(n_w):
        faces.append((front[0][i], front[0][i + 1], back[0][i + 1], back[0][i]))
        faces.append((front[n_h][i], back[n_h][i], back[n_h][i + 1], front[n_h][i + 1]))
    return mesh_obj(verts, faces, mat, name, True, 55.0)


def sheet(w, h, loc, rot=(0, 0, 0), mat=CORR, ribs=0, name="Sheet", plane="xz",
          amp=0.013, pitch=0.09, thickness=0.011, seed=0):
    """Planxa ondulada amb ones reals; `plane` tria XZ (vertical) o XY (coberta)."""
    obj = _corrugated_mesh(w, h, mat, name, plane, amp, pitch, thickness, seed)
    obj.location = loc
    obj.rotation_euler = rot
    return obj


def rock_obj(center, size, mat, seed=0, subdiv=2, name="Pedra"):
    """Roca irregular amb soroll radial (subdivisió 2 = 80 tris)."""
    rng = random.Random(seed + 911)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=subdiv, radius=1.0,
                                          location=(0, 0, 0))
    obj = bpy.context.active_object
    obj.name = name
    p1 = rng.uniform(0, tau)
    p2 = rng.uniform(0, tau)
    sx, sy, sz = size
    for v in obj.data.vertices:
        d = v.co.normalized()
        n = (0.20 * sin(d.x * 4.1 + p1) * cos(d.y * 3.7 + p2)
             + 0.12 * sin(d.z * 7.3 + p1 * 1.7)
             + 0.06 * mnoise.noise(d * 2.8 + Vector((seed, p1, p2))))
        rr = 1.0 + n
        v.co = Vector((d.x * rr * sx, d.y * rr * sy, d.z * rr * sz))
    # Recolza la base a z=0 local perquè `center` sigui el punt de recolzament.
    mz = min(v.co.z for v in obj.data.vertices)
    for v in obj.data.vertices:
        v.co.z -= mz
    obj.data.update()
    obj.location = center
    L._shade(obj, 38.0)
    L._assign(obj, mat)
    L._link_to_export(obj)
    return obj


def log_obj(base, top, r_base, r_top=0.02, mat=WOOD_D, seed=0, segs=12,
            rings=11, bow=(0.0, 0.0, 0.0), broken=False, gnarl=0.075,
            sharp_from=0.74, name="Tronc"):
    """Tronc orgànic amb escorça ondulada, nodes, osca i punta tallada a
    cops (no un con llis). `base` i `top` són els extrems de l'eix."""
    if mat == WOOD_D:
        mat = BARK
    rng = random.Random(seed * 13 + 5)
    base = Vector(base)
    top = Vector(top)
    axis = top - base
    length = axis.length
    if length < 0.05:
        return None
    d = axis / length
    helper = Vector((0, 0, 1)) if abs(d.z) < 0.85 else Vector((1, 0, 0))
    u = d.cross(helper).normalized()
    v = d.cross(u).normalized()
    bow = Vector(bow)
    knots = []
    for k in range(2):
        knots.append((0.26 + 0.34 * float(k) + rng.uniform(-0.06, 0.06),
                      rng.uniform(0, tau), 0.11 + 0.07 * rng.random()))
    if broken:
        ts = [0.0, 0.12, 0.25, 0.38, 0.52, 0.66, 0.78, 0.9, 1.0]
    else:
        ts = [0.0, 0.11, 0.22, 0.33, 0.44, 0.54, 0.63, 0.71, 0.78,
              0.84, 0.9, 0.95]
    verts = []
    ring_idx = []
    for j, t in enumerate(ts):
        center = base + d * (length * t) + bow * sin(pi * t)
        if broken:
            rt = r_base + (r_top - r_base) * t
            rt *= 0.94 + 0.06 * cos(t * pi)
        elif t <= sharp_from:
            rt = r_base * (1.0 - 0.10 * (t / sharp_from))
        else:
            f = (t - sharp_from) / max(0.001, 1.0 - sharp_from)
            rt = (r_base * 0.90) * (1.0 - f) + r_top * f
            rt *= 1.0 + 0.05 * sin(f * pi)
        ring = []
        for i in range(segs):
            a = tau * float(i) / float(segs)
            k1 = 0.55 * sin(3.0 * a + seed * 0.9 + t * 1.7)
            k2 = 0.30 * sin(5.0 * a - seed * 1.3 + t * 2.6)
            k3 = 0.15 * sin(9.0 * a + seed * 0.7 - t * 4.1)
            fac = 1.0 + gnarl * (k1 + k2 + k3)
            if not broken and t > sharp_from:
                f = (t - sharp_from) / max(0.001, 1.0 - sharp_from)
                fac += 0.22 * f * sin(2.0 * a + seed * 1.9 + f * 2.2)
                fac += 0.13 * f * sin(4.0 * a - seed + f * 3.0)
                fac += 0.06 * f * sin(7.0 * a + seed * 0.6)
            bump = 0.0
            for (tk, ak, kr) in knots:
                da = atan2(sin(a - ak), cos(a - ak))
                e = ((t - tk) / 0.085) ** 2 + (da / 0.42) ** 2
                bump += r_base * kr * exp(-e)
            rr = max(0.006, rt * max(0.55, fac) + bump)
            zoff = 0.0
            if broken and j == len(ts) - 1:
                # Corona esqueixada: alçades irregulars i os pedregós.
                zoff = 0.045 * (0.5 + 0.5 * sin(3.0 * a + seed * 2.1)) \
                    + 0.025 * sin(5.0 * a + seed)
                rr *= 0.72 + 0.25 * sin(2.0 * a + seed)
            p = center + u * (cos(a) * rr) + v * (sin(a) * rr) + d * zoff
            ring.append(len(verts))
            verts.append(p)
        ring_idx.append(ring)
    faces = []
    for j in range(len(ring_idx) - 1):
        a_ring = ring_idx[j]
        b_ring = ring_idx[j + 1]
        for i in range(segs):
            faces.append((a_ring[i], a_ring[(i + 1) % segs],
                          b_ring[(i + 1) % segs], b_ring[i]))
    # Tapa inferior.
    c_bot = len(verts)
    verts.append(base)
    for i in range(segs):
        faces.append((c_bot, ring_idx[0][(i + 1) % segs], ring_idx[0][i]))
    if broken:
        # Fons esqueixat rebaixat dins la corona.
        c_top = len(verts)
        verts.append(base + d * (length - 0.035) + bow * 0.0)
        for i in range(segs):
            faces.append((c_top, ring_idx[-1][i], ring_idx[-1][(i + 1) % segs]))
    else:
        apex = base + d * (length + 0.02) + bow * 0.0 \
            + u * (0.012 * sin(seed * 1.7)) + v * (0.012 * cos(seed * 2.3))
        c_top = len(verts)
        verts.append(apex)
        for i in range(segs):
            faces.append((c_top, ring_idx[-1][i], ring_idx[-1][(i + 1) % segs]))
    return mesh_obj(verts, faces, mat, name, True, 62.0)


def v_emblem(parts, center, w, h, mat=RED, bar=0.085, depth=0.05, y=-0.04):
    cx, cy, cz = center
    parts.append(bar3((cx - w * 0.5, cy + y, cz + h * 0.5),
                      (cx, cy + y, cz - h * 0.5), bar, depth, mat, 0.008, "VLeft"))
    parts.append(bar3((cx + w * 0.5, cy + y, cz + h * 0.5),
                      (cx, cy + y, cz - h * 0.5), bar, depth, mat, 0.008, "VRight"))


# ---------------------------------------------------------------------------
#  Roba penjada amb corda, claus i màniga (mai dins d'un objecte)
# ---------------------------------------------------------------------------
def _bbox_world(obj):
    mw = obj.matrix_world
    pts = [mw @ Vector(c) for c in obj.bound_box]
    xs = [p.x for p in pts]
    ys = [p.y for p in pts]
    zs = [p.z for p in pts]
    return (min(xs), max(xs), min(ys), max(ys), min(zs), max(zs))


def add_rag(parts, axis, center, z_top, w, length, mat=CLOTH, seed=0,
            clearance=0.038, name="Drap"):
    """Penja un drap esquinçat d'una corda tibada amb claus/clavilles a la
    paret o biga, calculant automàticament el pla lliure més avançat perquè
    el drap (i la seva màniga) no entri mai dins de cap peça existent.
    `axis`: "y" (cara -Y), "x_neg" (cara -X) o "x_pos" (cara +X)."""
    bpy.context.view_layer.update()
    z0 = z_top - length - 0.04
    z1 = z_top + 0.07
    if axis == "y":
        u0, u1 = center - w * 0.5, center + w * 0.5
    else:
        u0, u1 = center - w * 0.5, center + w * 0.5
    front = None
    for obj in parts:
        if obj is None or obj.get("cloth"):
            continue
        try:
            bx0, bx1, by0, by1, bz0, bz1 = _bbox_world(obj)
        except Exception:
            continue
        if axis == "y":
            if bx1 < u0 or bx0 > u1 or bz1 < z0 or bz0 > z1:
                continue
            cand = by0
            front = cand if front is None else min(front, cand)
        else:
            if by1 < u0 or by0 > u1 or bz1 < z0 or bz0 > z1:
                continue
            cand = bx0 if axis == "x_neg" else bx1
            if front is None:
                front = cand
            else:
                front = min(front, cand) if axis == "x_neg" else max(front, cand)
    if front is None:
        front = -0.08 if axis in ("y", "x_neg") else 0.08
    if axis == "y":
        out_v = Vector((0, -1, 0))
        h_v = Vector((1, 0, 0))
        coord = front - clearance
        origin = Vector((center, coord, 0.0))
    elif axis == "x_neg":
        out_v = Vector((-1, 0, 0))
        h_v = Vector((0, 1, 0))
        coord = front - clearance
        origin = Vector((coord, center, 0.0))
    else:
        out_v = Vector((1, 0, 0))
        h_v = Vector((0, 1, 0))
        coord = front + clearance
        origin = Vector((coord, center, 0.0))
    up_v = Vector((0, 0, 1))
    rng = random.Random(seed * 29 + 3)
    # Corda tibada amb claus/clavilles gruixuts a cada extrem.
    half_rope = w * 0.5 + 0.085
    rope_pts = []
    for k in range(5):
        s = -1.0 + 2.0 * float(k) / 4.0
        rope_pts.append(origin + h_v * (s * half_rope)
                        + up_v * (z_top - 0.004 * (1.0 - s * s)))
    rope = tube_mesh(rope_pts, 0.0105, 5, ROPE, name + "Corda")
    rope["cloth"] = True
    parts.append(rope)
    for side in (-1.0, 1.0):
        end = origin + h_v * (side * half_rope) + up_v * (z_top + 0.002)
        tip = end + out_v * 0.022
        tail = end - out_v * 0.115
        peg = rod(tail, tip, 0.0095, IRON_C, 5, 0.0, name + "Clavilla")
        peg["cloth"] = True
        parts.append(peg)
        head = sphere(0.013, tip, IRON_C, scale=(1.0, 1.0, 0.95),
                      segments=6, rings=3, name=name + "CapClavilla")
        head["cloth"] = True
        parts.append(head)
        # Baga de corda a l'extrem.
        rot = (0, radians(90), 0) if axis == "y" else (radians(90), 0, 0)
        baga = torus(0.022, 0.0085, end, rot, ROPE, 8, 4, name + "Baga")
        baga["cloth"] = True
        parts.append(baga)
    # Màniga de tela al voltant de la corda (la roba hi va cosida).
    sleeve_pts = [origin + h_v * (-w * 0.485 + w * 0.97 * float(k) / 2.0)
                  + up_v * z_top for k in range(3)]
    sleeve = tube_mesh(sleeve_pts, 0.025, 9, mat, name + "Maniga")
    sleeve["cloth"] = True
    parts.append(sleeve)
    for side in (-1.0, 1.0):
        ty = origin + h_v * (side * (w * 0.5 - 0.055)) + up_v * z_top
        rot = (0, radians(90), 0) if axis == "y" else (radians(90), 0, 0)
        llig = torus(0.026, 0.008, ty, rot, ROPE, 8, 4, name + "Lligam")
        llig["cloth"] = True
        parts.append(llig)
    # Malla del drap: quadrícula amb plecs cap enfora i vora esquinçada.
    cols = 13
    rows = 8
    thickness = 0.009
    col_len = []
    prev = 1.0
    for i in range(cols + 1):
        edge = 1.0 - 0.10 * abs(float(i) / cols - 0.5) * 2.0
        target = 0.84 + 0.16 * rng.random()
        prev = prev * 0.45 + target * 0.55
        jag = 0.035 * (1.0 if i % 2 == 0 else -0.6) * rng.random()
        one = length * edge * max(0.68, prev + jag)
        if i % 3 == 1 and rng.random() < 0.55:
            one *= 0.82
        col_len.append(one)
    verts = []
    front_grid = []
    back_grid = []
    for j in range(rows + 1):
        t = float(j) / float(rows)
        row_f = []
        row_b = []
        for i in range(cols + 1):
            un = float(i) / float(cols) - 0.5
            hh = un * w * (0.92 + 0.09 * t)
            zz = z_top - 0.016 - (col_len[i] - 0.016) * t
            # Plecs tous cap enfora (mai cap al mur) i arrissat lateral.
            fold_out = 0.020 + 0.012 * t \
                + 0.022 * (0.5 - 0.5 * cos(un * tau * 1.65 + seed * 1.3)) * (0.25 + 0.75 * t) \
                + 0.010 * (0.5 + 0.5 * sin(un * 23.0 + seed * 0.7 + t * 2.0)) * t
            p_front = Vector((origin.x, origin.y, 0.0)) + h_v * hh \
                + up_v * zz - out_v * (fold_out + thickness * 0.5)
            p_back = Vector((origin.x, origin.y, 0.0)) + h_v * hh \
                + up_v * zz - out_v * (fold_out - thickness * 0.5)
            row_f.append(len(verts))
            verts.append(p_front)
            row_b.append(len(verts))
            verts.append(p_back)
        front_grid.append(row_f)
        back_grid.append(row_b)
    faces = []
    for j in range(rows):
        for i in range(cols):
            f00 = front_grid[j][i]
            f10 = front_grid[j][i + 1]
            f11 = front_grid[j + 1][i + 1]
            f01 = front_grid[j + 1][i]
            b00 = back_grid[j][i]
            b10 = back_grid[j][i + 1]
            b11 = back_grid[j + 1][i + 1]
            b01 = back_grid[j + 1][i]
            faces.append((f00, f01, f11, f10))
            faces.append((b00, b10, b11, b01))
    for j in range(rows):
        faces.append((front_grid[j][0], back_grid[j][0],
                      back_grid[j + 1][0], front_grid[j + 1][0]))
        faces.append((front_grid[j][cols], front_grid[j + 1][cols],
                      back_grid[j + 1][cols], back_grid[j][cols]))
    for i in range(cols):
        faces.append((front_grid[0][i], front_grid[0][i + 1],
                      back_grid[0][i + 1], back_grid[0][i]))
        faces.append((front_grid[rows][i], back_grid[rows][i],
                      back_grid[rows][i + 1], front_grid[rows][i + 1]))
    cloth = mesh_obj(verts, faces, mat, name, True, 70.0)
    cloth["cloth"] = True
    parts.append(cloth)
    return cloth


def _tris(obj):
    return sum(max(0, len(p.vertices) - 2) for p in obj.data.polygons)


def _apply_mods(obj):
    L._apply_mods(obj)


def _remesh_decimate(obj, voxel, smooth_factor, smooth_iters, target_tris,
                     mat, shade=75.0):
    md = obj.modifiers.new("Remesh", "REMESH")
    md.mode = "VOXEL"
    md.voxel_size = voxel
    md.use_smooth_shade = True
    _apply_mods(obj)
    if smooth_iters > 0:
        md = obj.modifiers.new("Smooth", "SMOOTH")
        md.factor = smooth_factor
        md.iterations = smooth_iters
        _apply_mods(obj)
    if target_tris > 0:
        cur = max(1, _tris(obj))
        if cur > target_tris:
            md = obj.modifiers.new("Decimate", "DECIMATE")
            md.decimate_type = "COLLAPSE"
            md.ratio = max(0.01, min(1.0, float(target_tris) / float(cur)))
            _apply_mods(obj)
    L._assign(obj, mat)
    L._shade(obj, shade)


def _erode(obj, amount, freq, seed, s=1.0):
    """Petita erosió orgànica (pics i porus) perquè l'os no sigui llis."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bm.normal_update()
    off1 = Vector((seed * 1.7 + 3.1, 2.3, 5.7))
    off2 = Vector((seed * 0.9 + 8.2, 1.4, 2.9))
    for v in bm.verts:
        p = v.co / max(1e-5, s)
        n1 = mnoise.noise(p * freq + off1)
        n2 = mnoise.noise(p * (freq * 2.7) + off2)
        v.co += v.normal * ((n1 * 0.72 + n2 * 0.28) * amount * s)
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()


def cavity_cup(center, rx, rz, depth, thickness, mat=DARK, rot=(0, 0, 0),
               segments=10, rings=3, name="ConcaFosca"):
    """Copa tancada i còncava (cara frontal cap a -Y) per a les òrbites i
    l'obertura nasal: el fons és fosc i la vora queda tapada per l'os."""
    verts = []
    faces = []
    fc = len(verts)
    verts.append((0.0, depth, 0.0))
    fr = []
    for k in range(1, rings + 1):
        r = float(k) / float(rings)
        fr.append(len(verts))
        yy = depth * (1.0 - r * r)
        for i in range(segments):
            a = tau * float(i) / float(segments)
            verts.append((rx * r * cos(a), yy, rz * r * sin(a)))
    for i in range(segments):
        j = (i + 1) % segments
        faces.append((fc, fr[0] + i, fr[0] + j))
    for k in range(rings - 1):
        a0 = fr[k]
        a1 = fr[k + 1]
        for i in range(segments):
            j = (i + 1) % segments
            faces.append((a0 + i, a1 + i, a1 + j))
            faces.append((a0 + i, a1 + j, a0 + j))
    bc = len(verts)
    verts.append((0.0, depth + thickness, 0.0))
    br = []
    for k in range(1, rings + 1):
        r = float(k) / float(rings)
        br.append(len(verts))
        yy = depth * (1.0 - r * r) + thickness
        for i in range(segments):
            a = tau * float(i) / float(segments)
            verts.append((rx * r * cos(a), yy, rz * r * sin(a)))
    for i in range(segments):
        j = (i + 1) % segments
        faces.append((bc, br[0] + j, br[0] + i))
    for k in range(rings - 1):
        a0 = br[k]
        a1 = br[k + 1]
        for i in range(segments):
            j = (i + 1) % segments
            faces.append((a0 + i, a1 + j, a1 + i))
            faces.append((a0 + i, a0 + j, a1 + j))
    for i in range(segments):
        j = (i + 1) % segments
        faces.append((fr[-1] + i, br[-1] + i, br[-1] + j, fr[-1] + j))
    obj = mesh_obj(verts, faces, mat, name, True, 80.0)
    obj.location = center
    obj.rotation_euler = rot
    return obj


def tooth_obj(pos, w, d, h, mat=TEETH, down=True, yaw=0.0, lean=0.0,
              chipped=False, name="Dent"):
    """Dent individual amb corona arrodonida i arrel incrustada a la geniva."""
    sides = 5
    zs = [-0.08, 0.0, 0.55, 1.0] if not chipped else [-0.08, 0.0, 0.45, 0.72]
    ws = [0.76, 0.92, 0.95, 0.58] if not chipped else [0.76, 0.92, 0.88, 0.42]
    verts = []
    rings = []
    c_rot = Matrix.Rotation(yaw, 4, "Z") @ Matrix.Rotation(lean, 4, "X")
    for k, fz in enumerate(zs):
        zz = (-fz * h) if down else (fz * h)
        scl = ws[k]
        ring = []
        for i in range(sides):
            a = tau * (float(i) + 0.5) / float(sides)
            # Superel·lipse suau (més quadrada que un cilindre).
            cx = cos(a)
            sy = sin(a)
            lx = (abs(cx) ** 0.82) * (1.0 if cx >= 0 else -1.0) * (w * 0.5) * scl
            ly = (abs(sy) ** 0.82) * (1.0 if sy >= 0 else -1.0) * (d * 0.5) * scl
            p = c_rot @ Vector((lx, ly, zz)) + Vector(pos)
            ring.append(len(verts))
            verts.append(p)
        rings.append(ring)
    faces = []
    for k in range(len(rings) - 1):
        a = rings[k]
        b = rings[k + 1]
        for i in range(sides):
            j = (i + 1) % sides
            faces.append((a[i], a[j], b[j], b[i]))
    # Centre de la corona i de l'arrel.
    top_c = len(verts)
    verts.append(c_rot @ Vector((0.0, 0.0, (-h * 1.04) if down else (h * 1.04))) + Vector(pos))
    bot_c = len(verts)
    verts.append(c_rot @ Vector((0.0, 0.0, (h * 0.08) if down else (-h * 0.08))) + Vector(pos))
    for i in range(sides):
        j = (i + 1) % sides
        if down:
            faces.append((rings[-1][i], rings[-1][j], top_c))
            faces.append((rings[0][j], rings[0][i], bot_c))
        else:
            faces.append((rings[-1][j], rings[-1][i], top_c))
            faces.append((rings[0][i], rings[0][j], bot_c))
    return mesh_obj(verts, faces, mat, name, True, 55.0)


def skull(parts, center, s=1.0, horns=False, ember_eyes=False, mat=BONE,
          seed=0, pitch=0.0, yaw=0.0):
    """Calavera anatòmica fosa amb Remesh Voxel (os continu i erosionat):
    neurocrani, frontal, occipital, arcs zigomàtics, òrbites excavades amb
    copa fosca dins, obertura nasal piriforme amb vòmer, maxil·lar, mandíbula
    articulada amb condils i branques, i dents individuals. `s=1.0` fa uns
    0,37 m d'alçada. Mira cap a -Y (sud de Godot); les banyes són de cabra."""
    cav_mat = DARK
    rng = random.Random(seed * 37 + 5)
    local_objs = []      # es transformen al final amb `center`
    jaw_objs = []        # roten amb la mandíbula

    # --- Base del crani: volums tancats que el Remesh Voxel fon en un de sol.
    base = []
    base.append(ellipsoid((0, 0.020, 0.070), (0.091, 0.112, 0.094), mat,
                          segs=14, rings=9, name="Neurocrani"))
    base.append(ellipsoid((0, 0.070, 0.028), (0.074, 0.070, 0.066), mat,
                          segs=12, rings=8, name="Occipital"))
    base.append(ellipsoid((0, -0.040, 0.084), (0.083, 0.076, 0.064), mat,
                          segs=14, rings=8, name="Frontal"))
    # Temporals i base del crani.
    for sx in (-1.0, 1.0):
        base.append(ellipsoid((sx * 0.068, 0.012, 0.018), (0.030, 0.050, 0.048),
                              mat, segs=10, rings=7, name="Temporal"))
        # Arc superciliar gruixut i inclinat.
        base.append(ellipsoid((sx * 0.041, -0.099, 0.058), (0.041, 0.021, 0.015),
                              mat, rot=(0, sx * radians(-9), sx * radians(-6)),
                              segs=12, rings=7, name="Cella"))
        # Os malar integrat a la cara i arc zigomàtic prim (no sobresurt com orella).
        base.append(ellipsoid((sx * 0.066, -0.052, -0.030), (0.024, 0.033, 0.028),
                              mat, rot=(0, 0, sx * radians(-10)),
                              segs=11, rings=7, name="Malar"))
        base.append(ellipsoid((sx * 0.050, -0.082, -0.052), (0.027, 0.027, 0.031),
                              mat, rot=(0, 0, sx * radians(-10)),
                              segs=10, rings=6, name="ContrafortMalar"))
        arch_pts = sample_path([
            Vector((sx * 0.070, -0.048, -0.028)),
            Vector((sx * 0.085, -0.012, -0.026)),
            Vector((sx * 0.087, 0.024, -0.024)),
            Vector((sx * 0.079, 0.047, -0.022)),
        ], 4)
        arch = tube_mesh(arch_pts, [0.012, 0.013, 0.012, 0.011, 0.011, 0.011,
                                    0.012, 0.014, 0.015, 0.017, 0.019, 0.021, 0.023],
                         7, mat, "ArcZigomatic")
        base.append(arch)
        # Contrafort caní i pilar nasal lateral.
        base.append(ellipsoid((sx * 0.030, -0.101, -0.085), (0.020, 0.024, 0.038),
                              mat, rot=(radians(-8), 0, 0), segs=10, rings=6,
                              name="ContrafortCani"))
        base.append(ellipsoid((sx * 0.016, -0.105, -0.006), (0.011, 0.016, 0.030),
                              mat, segs=8, rings=6, name="OsNasalLateral"))
    # Glabel·la, nas ossi i espina nasal.
    base.append(ellipsoid((0, -0.104, 0.048), (0.024, 0.020, 0.022), mat,
                          segs=10, rings=6, name="Glabela"))
    base.append(ellipsoid((0, -0.108, -0.004), (0.016, 0.016, 0.036), mat,
                          rot=(radians(-12), 0, 0), segs=10, rings=6, name="OsNasal"))
    base.append(ellipsoid((0, -0.120, -0.052), (0.010, 0.020, 0.014), mat,
                          segs=8, rings=5, name="EspinaNasal"))
    # Maxil·lar i arc alveolar.
    base.append(ellipsoid((0, -0.070, -0.060), (0.057, 0.052, 0.064), mat,
                          segs=12, rings=8, name="MaxilLar"))
    base.append(ellipsoid((0, -0.086, -0.118), (0.049, 0.042, 0.023), mat,
                          segs=12, rings=7, name="AlveolarSuperior"))
    for i in range(5):
        t = -1.0 + 2.0 * float(i) / 4.0
        base.append(ellipsoid((t * 0.036, -0.092 + 0.032 * t * t, -0.136),
                              (0.017, 0.014, 0.010), mat, segs=8, rings=5,
                              name="GenivaSuperior"))
    # Part posterior de la mandíbula (branca, angle i condil) per separat.
    jbase = []
    jbase.append(ellipsoid((0, -0.101, -0.189), (0.031, 0.022, 0.020), mat,
                           segs=10, rings=7, name="Mento"))
    for sx in (-1.0, 1.0):
        # Cos mandibular en U.
        for k in range(8):
            t = float(k) / 7.0
            x = sx * (0.026 + 0.052 * t)
            y = -0.098 + 0.086 * (t ** 1.6)
            z = -0.187 + 0.022 * t
            rr = 0.0145 - 0.0045 * t
            jbase.append(ellipsoid((x, y, z), (rr, 0.017, 0.021 - 0.004 * t),
                                   mat, segs=8, rings=6, name="CosMandibular"))
        # Angle i branca ascendent fins al condil.
        jbase.append(ellipsoid((sx * 0.078, -0.008, -0.163),
                               (0.017, 0.021, 0.029), mat, segs=9, rings=6,
                               name="AngleMandibular"))
        for k in range(5):
            t = float(k) / 4.0
            z = -0.158 + 0.118 * t
            x = sx * (0.079 + 0.006 * t)
            y = -0.006 + 0.020 * t
            jbase.append(ellipsoid((x, y, z), (0.011 + 0.002 * t, 0.019, 0.022),
                                   mat, segs=8, rings=6, name="BrancaMandibular"))
        jbase.append(ellipsoid((sx * 0.085, 0.014, -0.034), (0.015, 0.013, 0.010),
                               mat, segs=8, rings=6, name="Condil"))
        jbase.append(ellipsoid((sx * 0.075, -0.021, -0.047), (0.009, 0.012, 0.021),
                               mat, segs=8, rings=5, name="ApofisiCoronoid"))

    detail = 1.0 if s < 1.35 else 1.25
    skull_obj = join(base, "CraniBase")
    _remesh_decimate(skull_obj, 0.0048 / detail, 0.55, 3, 0, mat, 75.0)
    # Excavacions reals: òrbites i obertura nasal piriforme.
    cutters = []
    for sx in (-1.0, 1.0):
        cut = ellipsoid((sx * 0.0385, -0.108, 0.028), (0.0295, 0.060, 0.0265),
                        mat, rot=(0, 0, sx * radians(-11)), segs=16, rings=10,
                        name="TallOrbita")
        cutters.append(cut)
    nas_pts = [(-0.011, 0.013), (0.011, 0.013), (0.017, 0.001),
               (0.023, -0.018), (0.020, -0.035), (0.010, -0.047),
               (-0.010, -0.047), (-0.020, -0.035), (-0.023, -0.018),
               (-0.017, 0.001)]
    cutters.append(prism_xz(nas_pts, 0.10, y=0.0, mat_name=mat, bevel=0.0,
                            loc=(0, -0.110, 0.0), name="TallNasal"))
    for c in cutters:
        md = skull_obj.modifiers.new("Tall", "BOOLEAN")
        md.operation = "DIFFERENCE"
        md.solver = "EXACT"
        md.object = c
        _apply_mods(skull_obj)
    for c in cutters:
        bpy.data.objects.remove(c, do_unlink=True)
    _remesh_decimate(skull_obj, 0.0036 / detail, 0.35, 1, 0, mat, 75.0)
    _erode(skull_obj, 0.0017 * detail, 14.0, seed, 1.0)
    target_skull = int(max(700, min(3000, 1320 * (0.62 + 0.42 * s))))
    _remesh_decimate(skull_obj, 0.0036 / detail, 0.0, 0, target_skull, mat, 78.0)
    local_objs.append(skull_obj)

    # --- Mandíbula orgànica amb remesh propi i articulació entreoberta.
    jaw = join(jbase, "MandibulaBase")
    _remesh_decimate(jaw, 0.0047 / detail, 0.55, 2, 0, mat, 75.0)
    _erode(jaw, 0.0014 * detail, 15.0, seed + 3, 1.0)
    target_jaw = int(max(200, min(760, 360 * (0.6 + 0.45 * s))))
    _remesh_decimate(jaw, 0.0047 / detail, 0.0, 0, target_jaw, mat, 78.0)
    hinge = Vector((0.0, 0.012, -0.034))
    jaw_rot = Matrix.Translation(hinge) @ Matrix.Rotation(radians(3.6), 4, "X") \
        @ Matrix.Translation(-hinge)
    jaw_objs.append(jaw)

    # --- Conques fosques dins les òrbites i el nas.
    for sx in (-1.0, 1.0):
        cup = cavity_cup((sx * 0.0382, -0.101, 0.028), 0.0255, 0.0230,
                         0.043, 0.008, cav_mat,
                         rot=(0, 0, sx * radians(-11)), segments=12, rings=3,
                         name="ConcaUll")
        local_objs.append(cup)
    ncup = cavity_cup((0.0, -0.104, -0.021), 0.0185, 0.0255, 0.040, 0.007,
                      cav_mat, segments=10, rings=2, name="ConcaNasal")
    local_objs.append(ncup)
    # Vòmer fi dins l'obertura nasal.
    vomer = ellipsoid((0, -0.102, -0.019), (0.0024, 0.008, 0.024), mat,
                      segs=8, rings=5, name="Vomer")
    local_objs.append(vomer)
    # Boca fosca darrere les dents (no es veu el fons del crani).
    mouth = ellipsoid((0, -0.056, -0.156), (0.043, 0.030, 0.032), DARK,
                      segs=10, rings=6, name="BocaFosca")
    local_objs.append(mouth)

    # --- Dents individuals (10 superiors i 10 inferiors), amb peces trencades.
    missing_upper = set()
    missing_lower = set()
    chipped = set()
    if seed > 0:
        if rng.random() < 0.35:
            missing_upper.add(rng.choice([1, 2, 8]))
        if rng.random() < 0.35:
            missing_lower.add(rng.choice([0, 3, 7, 9]))
        if rng.random() < 0.5:
            chipped.add(("U", rng.choice([3, 4, 5, 6])))
            chipped.add(("L", rng.choice([2, 5, 6])))
    upper_t = [-0.95, -0.76, -0.57, -0.34, -0.11, 0.11, 0.34, 0.57, 0.76, 0.95]
    upper_h = [0.017, 0.018, 0.021, 0.021, 0.024, 0.024, 0.021, 0.021, 0.018, 0.017]
    for idx, t in enumerate(upper_t):
        if idx in missing_upper:
            continue
        at = abs(t)
        x = t * 0.047
        y = -0.116 + 0.050 * (t * t)
        z = -0.136 + 0.007 * (t * t) + rng.uniform(-0.0008, 0.0008)
        phi = atan2(0.100 * t, 0.047)
        w = 0.0105 + 0.0035 * (1.0 if at < 0.7 else 0.6) + rng.uniform(-0.0008, 0.0008)
        h = upper_h[idx] * rng.uniform(0.92, 1.06)
        d = 0.0105 if at < 0.55 else 0.0125
        tnode = tooth_obj((x, y, z), w, d, h, TEETH,
                          True, phi, radians(4.0 + 3.0 * (idx % 3 - 1)),
                          ("U", idx) in chipped, "DentSuperior")
        local_objs.append(tnode)
    lower_t = [-0.93, -0.74, -0.55, -0.33, -0.11, 0.11, 0.33, 0.55, 0.74, 0.93]
    lower_h = [0.016, 0.017, 0.019, 0.019, 0.021, 0.021, 0.019, 0.019, 0.017, 0.016]
    for idx, t in enumerate(lower_t):
        if idx in missing_lower:
            continue
        at = abs(t)
        x = t * 0.043
        y = -0.112 + 0.047 * (t * t)
        z = -0.174 + 0.007 * (t * t) + rng.uniform(-0.0008, 0.0008)
        phi = atan2(0.094 * t, 0.043)
        w = 0.0098 + 0.0032 * (1.0 if at < 0.7 else 0.6) + rng.uniform(-0.0008, 0.0008)
        h = lower_h[idx] * rng.uniform(0.92, 1.06)
        d = 0.0100 if at < 0.55 else 0.0118
        tnode = tooth_obj((x, y, z), w, d, h, TEETH,
                          False, phi, radians(-3.0 + 3.0 * (idx % 3 - 1)),
                          ("L", idx) in chipped, "DentInferior")
        jaw_objs.append(tnode)

    # --- Banyes de cabra salvatge amb tubs corbs i crestes de creixement.
    if horns:
        for sx in (-1.0, 1.0):
            ctrl = [
                Vector((sx * 0.082, 0.016, 0.056)),
                Vector((sx * 0.215, 0.045, 0.088)),
                Vector((sx * 0.345, 0.078, 0.188)),
                Vector((sx * 0.430, 0.045, 0.345)),
                Vector((sx * 0.420, -0.042, 0.525)),
            ]
            pts = sample_path(ctrl, 4)
            npts = len(pts)

            def horn_r(t, _base=0.062):
                ridge = 1.0 + 0.028 * sin(t * 34.0 + sx * 1.7) \
                    + 0.012 * sin(t * 67.0)
                return (_base * ((1.0 - t) ** 1.12) + 0.006) * ridge
            horn = tube_mesh(pts, horn_r, 10, HORN, "Banya", True)
            local_objs.append(horn)
            boss = ellipsoid((sx * 0.082, 0.018, 0.056), (0.037, 0.032, 0.031),
                             HORN, segs=10, rings=6, name="BaseBanya")
            local_objs.append(boss)

    # --- Rotació de la mandíbula i trasllat de tot al punt `center`.
    for o in jaw_objs:
        o.matrix_world = jaw_rot @ o.matrix_world
    rot = Matrix.Rotation(radians(yaw), 4, "Z") @ Matrix.Rotation(radians(pitch), 4, "X")
    xf = Matrix.Translation(Vector(center)) @ rot @ Matrix.Scale(s, 4)
    for o in local_objs + jaw_objs:
        o.matrix_world = xf @ o.matrix_world
        parts.append(o)


def bone(parts, p0, p1, r=0.035, mat=BONE):
    """Os llarg orgànic: diàfisi estreta i eixamplada cap als extrems amb
    tuberositats (no un cilindre amb boles)."""
    p0 = Vector(p0)
    p1 = Vector(p1)
    axis = p1 - p0
    length = axis.length
    if length < 0.03:
        return
    d = axis / length
    helper = Vector((0, 0, 1)) if abs(d.z) < 0.85 else Vector((1, 0, 0))
    side = d.cross(helper).normalized()
    bow = side * (0.05 * length) * (1.0 if (length * 97.0) % 2.0 < 1.0 else -1.0)
    pts = []
    for i in range(7):
        t = float(i) / 6.0
        pts.append(p0 + axis * t + bow * sin(pi * t))
    radii = [r * 1.42, r * 1.02, r * 0.84, r * 0.80, r * 0.86, r * 1.05, r * 1.45]
    parts.append(tube_mesh(pts, radii, 8, mat, "Os", True))
    for end in (p0, p1):
        parts.append(sphere(r * 1.36, end, mat, scale=(1.0, 1.0, 1.0),
                            segments=8, rings=5, name="Epifisi"))


def long_bone(parts, p0, p1, r=0.014, mat=BONE, sides=7, name="OsLlarg"):
    """Os llarg d'esquelet prim amb diàfisi corbada i caps eixamplats."""
    p0 = Vector(p0)
    p1 = Vector(p1)
    axis = p1 - p0
    length = axis.length
    if length < 0.02:
        return
    d = axis / length
    helper = Vector((0, 0, 1)) if abs(d.z) < 0.85 else Vector((1, 0, 0))
    side = d.cross(helper).normalized()
    bow = side * (0.035 * length) * (1.0 if (length * 131.0) % 2.0 < 1.0 else -1.0)
    pts = []
    for i in range(6):
        t = float(i) / 5.0
        pts.append(p0 + axis * t + bow * sin(pi * t))
    radii = [r * 1.38, r * 0.96, r * 0.78, r * 0.76, r * 0.98, r * 1.42]
    return tube_mesh(pts, radii, sides, mat, name, True)


def helix(parts, p0, p1, radius, turns, wire_r=0.013, mat=RUST,
          per_turn=8, barb_every=0.28, seed=1, segs=5):
    """Espiral de filferro amb pues entre dos punts (axis arbitrari)."""
    rng = random.Random(seed)
    a = Vector(p0)
    b = Vector(p1)
    axis = b - a
    length = axis.length
    if length < 0.05:
        return
    d = axis / length
    helper = Vector((0, 0, 1)) if abs(d.z) < 0.85 else Vector((1, 0, 0))
    u = d.cross(helper).normalized()
    v = d.cross(u).normalized()
    n = max(6, int(round(turns * per_turn)))
    pts = []
    for i in range(n + 1):
        t = float(i) / float(n)
        ang = turns * tau * t
        pts.append(a + axis * t + u * (cos(ang) * radius) + v * (sin(ang) * radius))
    for i in range(n):
        parts.append(rod(pts[i], pts[i + 1], wire_r, mat, segs, 0.0, "Filferro"))
    # Pues (barbs) repartides per l'espiral.
    barb_count = max(3, int(length / barb_every))
    for k in range(barb_count):
        idx = int((float(k) + 0.35) / float(barb_count) * n) % n
        c = pts[idx]
        for _ in range(2):
            q = d * rng.uniform(-1.0, 1.0) + u * rng.uniform(-1.0, 1.0) \
                + v * rng.uniform(-1.0, 1.0)
            if q.length < 0.05:
                q = u
            q = q.normalized() * (0.075 + 0.035 * rng.random())
            parts.append(rod(c - q, c + q, wire_r * 0.36, mat, 4, 0.0, "Pua"))


def hanging_chain(parts, x, y, z_top, z_bottom, mat=IRON_C, r=0.026):
    """Cadena de baules alternes encadenades (se superposen com una cadena real)."""
    z = z_top
    i = 0
    major = r * 1.38
    minor = r * 0.44
    step = major * 1.42
    while z > z_bottom + 0.03:
        cz = max(z_bottom + major * 0.6, z - step)
        if i % 2 == 0:
            parts.append(torus(major, minor, (x, y, cz),
                               (radians(90), 0, radians(90)), mat, 8, 4, "Baula"))
        else:
            parts.append(torus(major, minor, (x, y, cz),
                               (radians(90), 0, 0), mat, 8, 4, "Baula"))
        z -= step
        i += 1


def finish_ground(parts, name):
    """Uneix, recolza la base a Z=0, calcula màscares de vèrtex i exporta."""
    obj = join(parts, name)
    zs = [v.co.z for v in obj.data.vertices]
    if zs:
        min_z = min(zs)
        if abs(min_z) > 1e-5:
            obj.data.transform(Matrix.Translation((0.0, 0.0, -min_z)))
            obj.data.update()
    # Centra X/Y a l'origen perquè el node pugui girar-se des del centre.
    xs = [v.co.x for v in obj.data.vertices]
    ys = [v.co.y for v in obj.data.vertices]
    if xs and ys:
        cx = (min(xs) + max(xs)) * 0.5
        cy = (min(ys) + max(ys)) * 0.5
        if abs(cx) > 0.02 or abs(cy) > 0.02:
            obj.data.transform(Matrix.Translation((-cx, -cy, 0.0)))
            obj.data.update()
    for c in list(obj.users_collection):
        c.objects.unlink(obj)
    L.ensure_collection().objects.link(obj)
    L.export_asset(obj, name, edge_scale=0.30)
    return obj


# ===========================================================================
#  1. Torre de guaita (plataforma a 4,58 m; escala al davant -Y)
# ===========================================================================
def cv_watchtower():
    rng = random.Random(101)
    p = []
    plat = 4.58

    def leg(sx, sy, z):
        t = z / 4.45
        return Vector((sx * (1.72 + (1.36 - 1.72) * t), sy * (1.72 + (1.36 - 1.72) * t), z))

    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            p.append(beam(leg(sx, sy, 0.0), leg(sx, sy, 4.6), 0.23, 0.23, WOOD_D, 0.02, "Cama"))
            p.append(box((0.58, 0.58, 0.16), (sx * 1.72, sy * 1.72, 0.08), mat_name=RUST, bevel=0.02))
            # Contrapunt inclinat de fusta
            out = Vector((sx * 2.55, sy * 2.05, 0.0))
            p.append(beam(out, leg(sx, sy, 2.35), 0.15, 0.15, WOOD, 0.015, "Tornapunta"))
            p.append(spike((sx * 1.72, sy * 1.72, 4.55), (sx * 1.85, sy * 1.85, 5.1), 0.12, RUST, 8))
    sides = [((-1, -1), (1, -1)), ((1, -1), (1, 1)), ((1, 1), (-1, 1)), ((-1, 1), (-1, -1))]
    for (a, b) in sides:
        p.append(beam(leg(a[0], a[1], 2.45), leg(b[0], b[1], 2.45), 0.11, 0.11, WOOD, 0.012, "Travesser"))
        p.append(beam(leg(a[0], a[1], 4.2), leg(b[0], b[1], 4.2), 0.12, 0.12, WOOD_D, 0.012, "Travesser"))
        p.append(beam(leg(a[0], a[1], 0.35), leg(b[0], b[1], 2.4), 0.085, 0.085, RUST, 0.008, "Creu"))
        p.append(beam(leg(a[0], a[1], 2.55), leg(b[0], b[1], 4.25), 0.075, 0.075, RUST, 0.008, "Creu"))
        p.append(beam(leg(b[0], b[1], 0.45), leg(a[0], a[1], 2.35), 0.075, 0.075, WOOD, 0.008, "Creu"))
    # Bigues i tauler de la plataforma (fusta gastada, posts amb juntes).
    for sx in (-1.0, 1.0):
        p.append(beam((sx * 1.35, -1.55, 4.38), (sx * 1.35, 1.55, 4.38), 0.15, 0.2, WOOD_D, 0.012))
    for sy in (-1.0, 1.0):
        p.append(beam((-1.6, sy * 1.35, 4.36), (1.6, sy * 1.35, 4.36), 0.15, 0.2, WOOD_D, 0.012))
    for i in range(9):
        x = -1.42 + 0.36 * float(i)
        w = 0.335 + rng.uniform(-0.012, 0.012)
        p.append(box((w, 3.45 + rng.uniform(-0.04, 0.04), 0.06),
                     (x, rng.uniform(-0.025, 0.025), plat - 0.03 + rng.uniform(-0.004, 0.004)),
                     (0, 0, radians(rng.uniform(-0.8, 0.8))), WOOD, 0.01, 1, 30.0, "Taula"))
    # Baranes: pals i travessers (forat a la barana sud per a l'escala).
    posts = [(-1.36, -1.36), (-0.45, -1.36), (0.45, -1.36), (1.36, -1.36),
             (1.36, -0.45), (1.36, 0.45), (1.36, 1.36), (0.45, 1.36),
             (-0.45, 1.36), (-1.36, 1.36), (-1.36, 0.45), (-1.36, -0.45)]
    for (x, y) in posts:
        p.append(beam((x, y, plat), (x, y, plat + 1.08), 0.09, 0.09, WOOD_D, 0.01, "PalBarana"))
    rail_z = [plat + 1.06, plat + 0.56]
    for rz in rail_z:
        p.append(beam((-1.36, -1.36, rz), (-1.02, -1.36, rz), 0.075, 0.075, WOOD, 0.008))
        p.append(beam((-0.18, -1.36, rz), (1.36, -1.36, rz), 0.075, 0.075, WOOD, 0.008))
        p.append(beam((1.36, -1.36, rz), (1.36, 1.36, rz), 0.075, 0.075, WOOD, 0.008))
        p.append(beam((1.36, 1.36, rz), (-1.36, 1.36, rz), 0.075, 0.075, WOOD, 0.008))
        p.append(beam((-1.36, 1.36, rz), (-1.36, -1.36, rz), 0.075, 0.075, WOOD, 0.008))
    # Planxes d'acer ondulat a l'est i al darrere (mig tapades).
    p.append(sheet(2.15, 1.15, (1.41, 0.35, plat + 0.72), (0, 0, radians(90)), CORR, 0, "PlanxaEst"))
    p.append(sheet(1.65, 1.2, (0.55, 1.42, plat + 0.7), (0, 0, radians(3)), CORR, 0, "PlanxaNord"))
    p.append(sheet(0.95, 1.05, (-1.0, 1.42, plat + 0.68), (0, 0, radians(-4)), RUST, 0, "PlanxaNord2"))
    # Blindatge baix al davant (deixa veure el vigilant per sobre).
    p.append(sheet(1.15, 0.62, (0.78, -1.43, plat + 0.42), (radians(-4), 0, radians(2)), CORR, 0, "Blindatge"))
    # Escala al davant, desplaçada a l'oest.
    for x in (-0.92, -0.36):
        p.append(beam((x, -2.1, 0.05), (x, -1.46, 4.95), 0.065, 0.065, RUST, 0.008, "RailEscala"))
    for i in range(13):
        t = (float(i) + 0.6) / 13.4
        y = -2.1 + (4.98 - 2.1) * t
        z = 0.2 + 4.6 * t
        p.append(rod((-0.94, y, z), (-0.34, y, z), 0.028, WOOD, 7, 0.0, "Esglao"))
        if i % 3 == 0:
            p.append(rod((-0.94, y - 0.02, z), (-0.34, y - 0.02, z), 0.034, RUST, 6, 0.0, "EsglaoR"))
    # Tenda/canopia de xapa ondulada i tela en dos aiguavessos.
    slope = radians(9.5)
    ty = tan(slope)
    roof_z = 7.2
    for i, yc in enumerate((-1.61, -0.54, 0.54, 1.61)):
        w = 4.18 + (0.08 if i % 2 == 0 else -0.04)
        mat = CORR if i != 2 else RUST
        p.append(sheet(w, 1.13, (rng.uniform(-0.03, 0.03), yc, roof_z + yc * ty),
                       (slope, 0, radians(rng.uniform(-0.6, 0.6))), mat,
                       name="Coberta", plane="xy", thickness=0.014,
                       amp=0.015, pitch=0.105, seed=i))
    # Bigues de coberta i pals.
    for sx in (-1.0, 1.0):
        for sy in (-1.0, 1.0):
            top_z = 6.86 if sy < 0 else 7.56
            p.append(beam((sx * 1.3, sy * 1.3, plat), (sx * 1.3, sy * 1.3, top_z), 0.11, 0.11, WOOD_D, 0.012, "PalCoberta"))
        p.append(beam((sx * 1.55, -2.05, 6.86), (sx * 1.55, 2.05, 7.55), 0.1, 0.12, WOOD_D, 0.012, "CantoCoberta"))
    p.append(beam((-2.05, -2.05, 6.86), (2.05, -2.05, 6.86), 0.1, 0.12, WOOD_D, 0.012))
    p.append(beam((-2.05, 2.05, 7.55), (2.05, 2.05, 7.55), 0.1, 0.12, WOOD_D, 0.012))
    # Diagonal de reforç de la coberta.
    p.append(beam((-1.3, -1.3, 5.95), (-1.3, -2.0, 6.85), 0.07, 0.07, WOOD, 0.008))
    p.append(beam((1.3, -1.3, 5.95), (1.3, -2.0, 6.85), 0.07, 0.07, WOOD, 0.008))
    # Teles vermelles esqueixades pengades amb corda i claus (fora del perfil).
    # Megàfon penjat al pal dret.
    horn = lathe([(0.05, -0.18), (0.06, -0.08), (0.19, 0.2), (0.2, 0.24)],
                 RUST, 14, (0, 0, 0), (0, 0, 0), 40.0, "Megafon")
    B._orient(horn, Vector((0, -1, -0.12)).normalized().to_track_quat("Z", "Y"), Vector((1.18, -1.58, 6.22)))
    p.append(horn)
    p.append(rod((1.1, -1.48, 6.18), (1.2, -1.36, 6.2), 0.035, IRON, 7, 0.0, "SuportMegafon"))
    # Fanal de petroli penjat sota la coberta.
    hanging_chain(p, -0.95, -1.45, 6.82, 6.1, IRON, 0.02)
    p.append(box((0.2, 0.2, 0.24), (-0.95, -1.45, 5.97), mat_name=IRON, bevel=0.02))
    p.append(box((0.13, 0.13, 0.17), (-0.95, -1.45, 5.97), mat_name="MAT_PorchLamp", bevel=0.015))
    p.append(box((0.24, 0.24, 0.04), (-0.95, -1.45, 6.11), mat_name=IRON, bevel=0.01))
    p.append(box((0.24, 0.24, 0.035), (-0.95, -1.45, 5.84), mat_name=IRON, bevel=0.008))
    for dx in (-0.09, 0.09):
        for dy in (-0.09, 0.09):
            p.append(rod((-0.95 + dx, -1.45 + dy, 5.84), (-0.95 + dx, -1.45 + dy, 6.11),
                         0.012, IRON, 5, 0.0, "BarraFanal"))
    # Pneumàtics i calavera com a trofeus.
    p.append(torus(0.42, 0.14, (1.86, -1.42, 1.28), (radians(90), 0, radians(8)), RUBBER, 18, 7, "Pneumatic"))
    p.append(torus(0.4, 0.13, (-1.86, 0.95, 2.1), (radians(90), 0, radians(90)), RUBBER, 18, 7, "Pneumatic"))
    hanging_chain(p, 1.76, 0.1, 3.9, 3.25, IRON_C, 0.022)
    skull(p, (1.76, 0.1, 3.12), 0.9, False, False, seed=1)
    # Pues metàl·liques a les potes.
    for sx, sy in [(-1, -1), (1, -1), (1, 1), (-1, 1)]:
        a = leg(sx, sy, 1.15)
        b = a + Vector((sx * 0.48, sy * 0.48, 0.32))
        p.append(spike(a, b, 0.055, RUST, 7))
    add_rag(p, "y", -1.45, 6.82, 1.15, 1.55, CLOTH, 11, name="DrapTorreOest")
    add_rag(p, "y", -0.62, 6.84, 0.55, 0.95, CLOTH_D, 12, name="DrapTorreVermell")
    add_rag(p, "x_pos", 1.45, 7.05, 1.15, 1.35, CLOTH, 13, name="DrapTorreEst")
    return finish_ground(p, "CV_Watchtower")


# ===========================================================================
#  2. Palissada modular (4 m) i 3. Pal de palissada amb calavera
# ===========================================================================
def cv_palisade_wall():
    rng = random.Random(202)
    p = []
    heights = [2.72, 2.44, 2.88, 2.58, 3.02, 2.52, 2.84, 2.44, 2.76]
    radii = [0.195, 0.178, 0.205, 0.188, 0.212, 0.182, 0.200, 0.174, 0.192]
    log_centers = []
    for i in range(9):
        x = -1.76 + 0.44 * float(i)
        h = heights[i]
        r = radii[i] + rng.uniform(-0.008, 0.010)
        y0 = rng.uniform(-0.045, 0.045)
        lean = rng.uniform(-0.045, 0.05)
        mat = WOOD_D if i not in (3, 6) else WOOD
        is_broken = i in (2, 6)
        top = Vector((x + lean, y0 + rng.uniform(-0.02, 0.02), h))
        log_centers.append((x, y0, r, h))
        p.append(log_obj((x, y0, 0.0), top, r, 0.105 if is_broken else 0.030,
                         mat, seed=200 + i, segs=10, rings=9,
                         bow=(rng.uniform(-0.035, 0.035),
                              rng.uniform(-0.025, 0.025), 0.0),
                         broken=is_broken, gnarl=0.085, sharp_from=0.80,
                         name="Tronc"))
        # Lligams de corda gruixuda a dos alçades.
        if i in (1, 4, 7):
            for zk in (1.48, 1.62):
                p.append(torus(r * 0.90 + 0.018, 0.019, (x, y0, zk), (0, 0, 0),
                               ROPE, 12, 5, "Lligam"))
    # Troncs més prims i un de trencat darrere, tapant escletxes.
    p.append(log_obj((-1.10, 0.22, 0.0), (-1.04, 0.24, 2.15), 0.135, 0.115,
                     BARK, seed=231, segs=10, rings=8, broken=True,
                     name="TroncDarrere"))
    p.append(log_obj((0.72, 0.23, 0.0), (0.80, 0.25, 2.05), 0.145, 0.12,
                     BARK, seed=232, segs=10, rings=8, broken=True,
                     name="TroncDarrere"))
    p.append(log_obj((1.60, 0.16, 0.0), (1.66, 0.18, 2.32), 0.12, 0.028,
                     BARK, seed=233, segs=10, rings=9, sharp_from=0.80,
                     name="TroncDarrere"))
    # Travessers gruixuts i lligams amb corda.
    p.append(beam((-2.05, 0.30, 0.78), (2.05, 0.30, 0.78), 0.13, 0.13, WOOD_D, 0.016))
    p.append(beam((-2.05, 0.30, 1.78), (2.05, 0.30, 1.78), 0.12, 0.12, WOOD, 0.014))
    p.append(beam((-1.92, 0.29, 0.86), (1.0, 0.29, 1.84), 0.075, 0.075, WOOD, 0.008))
    for xb in (-1.45, 1.42):
        p.append(rod((xb, 0.30, 0.68), (xb, 0.30, 1.9), 0.025, IRON_C, 6, 0.0, "FerroTravesser"))
    # Planxes ondulades reals repenjades al darrere (amb ones i bonys).
    p.append(sheet(1.78, 1.58, (0.30, 0.40, 1.38), (radians(-4), 0, radians(3)),
                   CORR, name="Planxa", pitch=0.10, amp=0.015, seed=3))
    p.append(sheet(0.78, 1.22, (-1.25, 0.36, 1.24), (radians(3), 0, radians(-5)),
                   RUST, name="PlanxaR", pitch=0.095, amp=0.013, seed=5))
    # Filferro punxós per davant de la part superior (fora dels troncs).
    wire = [Vector((-2.05, -0.255, 2.34)), Vector((-0.7, -0.285, 2.24)),
            Vector((0.6, -0.275, 2.28)), Vector((2.05, -0.255, 2.36))]
    for i in range(3):
        p.append(rod(wire[i], wire[i + 1], 0.013, RUST, 5, 0.0, "Filferro"))
        for k in range(4):
            c = wire[i].lerp(wire[i + 1], (float(k) + 0.5) / 4.0)
            q = Vector((rng.uniform(-0.07, 0.07), rng.uniform(-0.07, 0.07),
                        rng.uniform(-0.07, 0.07)))
            p.append(rod(c - q, c + q, 0.006, RUST, 4, 0.0, "Pua"))
    # Estaques inclinades i pues de ferro a les puntes.
    for x in (-1.96, 1.96):
        p.append(log_obj((x, -0.06, 0.0), (x * 1.18, -0.56, 1.75), 0.095, 0.014,
                         WOOD_D, seed=int(240 + x), segs=9, rings=8,
                         name="EstacaFrontal"))
        p.append(log_obj((x, 0.12, 0.0), (x * 1.12, 0.56, 1.42), 0.082, 0.014,
                         WOOD, seed=int(250 + x), segs=9, rings=8,
                         name="EstacaDarrere"))
    for (tx, ty, tz) in ((-0.95, -0.22, 1.10), (0.55, -0.23, 2.02), (1.35, -0.18, 0.92)):
        p.append(rod((tx, ty + 0.07, tz), (tx + 0.02, ty - 0.085, tz + 0.05),
                     0.016, IRON_C, 6, 0.0, "PuaFerro"))
        p.append(sphere(0.026, (tx, ty + 0.07, tz), IRON_C, segments=7, rings=4))
    # Drap vermell i drap fosc penjats de corda, amb claus i màniga (mai dins).
    add_rag(p, "y", 0.98, 1.92, 0.44, 0.70, CLOTH, 21, name="DrapVermell")
    add_rag(p, "y", -0.62, 1.35, 0.36, 0.55, CLOTH_D, 22, name="DrapFosc")
    return finish_ground(p, "CV_PalisadeWall")


def cv_palisade_post():
    p = []
    logs = [((-0.19, 0.02), 3.10, 0.22, 0.030), ((0.16, 0.12), 3.66, 0.24, 0.032),
            ((0.02, -0.22), 3.36, 0.20, 0.028)]
    for i, ((ox, oy), h, r, rt) in enumerate(logs):
        p.append(log_obj((ox, oy, 0.0), (ox + 0.02 * (i - 1), oy + 0.01, h),
                         r, rt, WOOD_D if i != 1 else WOOD, seed=300 + i,
                         segs=13, rings=12, bow=(0.018 * (i - 1), 0.012, 0.0),
                         gnarl=0.09, sharp_from=0.81, name="Tronc"))
    for z in (0.95, 1.95, 2.62):
        p.append(torus(0.33, 0.030, (0.0, -0.03, z), (0, 0, 0), ROPE, 14, 6, "Lligam"))
        p.append(torus(0.335, 0.026, (0.0, -0.03, z + 0.035), (0, 0, 0), ROPE, 14, 6, "Lligam"))
    p.append(box((0.95, 0.28, 0.14), (0.0, 0.02, 0.07), mat_name="MAT_ConcreteDark", bevel=0.025))
    # Calavera muntada a la cara del tronc frontal i tela penjada a sota.
    skull(p, (0.01, -0.55, 2.67), 1.08, False, False, seed=3)
    hanging_chain(p, 0.42, -0.26, 2.35, 1.72, IRON_C, 0.022)
    p.append(spike((0.44, -0.10, 1.68), (0.82, -0.62, 2.14), 0.045, RUST, 6))
    add_rag(p, "y", 0.03, 2.26, 0.50, 0.85, CLOTH, 31, name="DrapPal")
    return finish_ground(p, "CV_PalisadePost")


# ===========================================================================
#  4. Tanca de filferro punxós modular i 5. Rotllo d'espiral
# ===========================================================================
def cv_barbed_fence():
    rng = random.Random(204)
    p = []
    post_x = (-1.85, 0.0, 1.85)
    post_top = []
    for i, x in enumerate(post_x):
        lean = (-0.08, 0.06, 0.1)[i]
        top = Vector((x + lean, rng.uniform(-0.05, 0.05), 2.34 + 0.08 * i))
        p.append(beam((x, 0.0, 0.0), top, 0.11, 0.11, WOOD_D, 0.012, "Pal"))
        p.append(spike(top, top + Vector((lean * 0.6, 0.0, 0.26)), 0.065, WOOD_D, 7))
        post_top.append(top)
    # Quatre cables tibats amb pues.
    for wi, hz in enumerate((0.55, 0.95, 1.36, 1.76)):
        zs = [hz + 0.02 * wi, hz - 0.05, hz + 0.01 * wi, hz + 0.04]
        pts = [Vector((-2.08, 0.0, zs[0])), Vector((-0.9, 0.02, zs[1])),
               Vector((0.0, 0.0, zs[2])), Vector((0.95, -0.01, zs[1])),
               Vector((2.08, 0.0, zs[3]))]
        for k in range(len(pts) - 1):
            p.append(rod(pts[k], pts[k + 1], 0.011, RUST, 5, 0.0, "Cable"))
            for b in range(4):
                c = pts[k].lerp(pts[k + 1], (float(b) + 0.5) / 4.0)
                q = Vector((rng.uniform(-0.075, 0.075), rng.uniform(-0.07, 0.07),
                            rng.uniform(-0.07, 0.07)))
                p.append(rod(c - q, c + q, 0.0055, RUST, 4, 0.0, "Pua"))
        for ti, x in enumerate(post_x):
            p.append(torus(0.075, 0.016, (x, 0.0, zs[ti + 1]), (radians(90), 0, 0),
                           IRON, 8, 4, "Volta"))
    # Espiral superior.
    helix(p, (-2.08, 0.0, 2.02), (2.08, 0.0, 2.02), 0.33, 4.25, 0.013, RUST, 10, 0.3, 204)
    add_rag(p, "y", -1.78, 1.60, 0.30, 0.55, CLOTH, 41, name="DrapFilferro")
    return finish_ground(p, "CV_BarbedFence")


def cv_barbed_coil():
    p = []
    helix(p, (-1.35, 0.0, 0.5), (1.35, 0.0, 0.5), 0.47, 5.2, 0.015, RUST, 11, 0.26, 205)
    # Filferros de subjecció i pues soltes.
    p.append(rod((-1.35, 0.0, 0.03), (1.35, 0.0, 0.03), 0.012, RUST, 5, 0.0, "CableBaix"))
    for x in (-0.9, 0.0, 0.9):
        p.append(torus(0.485, 0.012, (x, 0.0, 0.5), (radians(90), 0, radians(90)), RUST, 14, 4, "Volta"))
    return finish_ground(p, "CV_BarbedCoil")


# ===========================================================================
#  6. Barricada de ferralla amb emblema V
# ===========================================================================
def cv_scrap_barrier():
    rng = random.Random(206)
    p = []
    # Blocs de formigó a la base.
    for x, y, rz in ((-1.05, 0.05, 6), (1.08, -0.02, -8)):
        p.append(box((1.05, 0.62, 0.58), (x, y, 0.29), (0, 0, radians(rz)),
                     "MAT_ConcreteRaw", 0.035, 2, 30.0, "Bloc"))
    # Planxes ondulades: central amb l'emblema i laterals inclinades.
    p.append(sheet(1.55, 1.58, (0.32, 0.04, 1.08), (0, 0, radians(4)), CORR, 0, "PlanxaC"))
    p.append(sheet(1.15, 1.38, (-1.05, 0.02, 0.98), (radians(-9), 0, radians(-13)), RUST, 0, "PlanxA"))
    p.append(sheet(1.05, 1.28, (1.25, 0.02, 0.92), (radians(-7), 0, radians(15)), CORR, 0, "PlanxaB"))
    v_emblem(p, (0.3, 0.0, 1.12), 0.8, 0.86, RED, 0.1, 0.06, -0.045)
    # Travesser superior i pues.
    p.append(beam((-1.65, 0.04, 1.72), (1.68, 0.04, 1.68), 0.13, 0.13, WOOD_D, 0.012))
    for x, lean, hh in ((-1.45, -0.25, 0.45), (-0.55, -0.08, 0.6), (0.2, 0.05, 0.72),
                        (0.95, 0.14, 0.52), (1.55, 0.3, 0.42)):
        p.append(spike((x, 0.0, 1.74), (x + lean, 0.0, 1.74 + hh), 0.07, RUST, 7))
    # Pneumàtics repenjats i ferros.
    p.append(torus(0.43, 0.14, (-0.45, -0.52, 0.55), (radians(78), 0, radians(12)), RUBBER, 18, 7, "Pneumatic"))
    p.append(torus(0.4, 0.13, (1.25, -0.48, 0.51), (radians(76), 0, radians(-12)), RUBBER, 18, 7, "Pneumatic"))
    helix(p, (-1.6, -0.42, 1.82), (1.6, -0.42, 1.82), 0.2, 3.6, 0.012, RUST, 9, 0.3, 206)
    for k in range(7):
        x = -1.3 + 0.43 * float(k)
        p.append(rod((x, 0.25, 0.1), (x + rng.uniform(-0.2, 0.2), 0.32, 1.25),
                     0.025, RUST, 6, 0.0, "Ferro"))
    add_rag(p, "y", -1.35, 1.72, 0.36, 0.60, CLOTH, 51, name="DrapBarricada")
    return finish_ground(p, "CV_ScrapBarrier")


# ===========================================================================
#  7. Torxa amb braser i 8. Estaca amb calavera
# ===========================================================================
def cv_torch_post():
    rng = random.Random(207)
    p = []
    top = Vector((0.10, 0.04, 2.74))
    p.append(log_obj((0.0, 0.0, 0.0), top, 0.098, 0.022, WOOD_D, seed=207,
                     segs=11, rings=10, bow=(0.02, -0.02, 0.0), gnarl=0.095,
                     name="Pal"))
    p.append(box((0.55, 0.55, 0.13), (0, 0, 0.065), mat_name="MAT_ConcreteDark", bevel=0.03))
    # Cistella de ferro (braser) i brasa.
    p.append(torus(0.25, 0.035, (0.1, 0.04, 2.76), (0, 0, 0), IRON_C, 16, 7, "Cercle"))
    p.append(torus(0.18, 0.03, (0.1, 0.04, 2.92), (0, 0, 0), IRON_C, 14, 6, "Cercle"))
    for i in range(6):
        a = tau * float(i) / 6.0
        x = 0.1 + cos(a) * 0.22
        y = 0.04 + sin(a) * 0.22
        p.append(rod((x, y, 2.74), (x * 0.72 + 0.1 * 0.28, y * 0.72 + 0.04 * 0.28, 3.04),
                     0.018, IRON_C, 6, 0.0, "Barra"))
    p.append(cylinder(0.18, 0.07, (0.1, 0.04, 2.77), (0, 0, 0), "MAT_Ember", 12, 0.0, 35.0, "Brasa"))
    # Calavera muntada al pal, tela penjada de corda i pues.
    skull(p, (0.07, -0.20, 2.12), 0.95, False, False, seed=4)
    # Lligams de corda al pal.
    for zk in (1.84, 2.32):
        t = zk / 2.74
        cx = 0.10 * t
        cy = 0.04 * t
        p.append(torus(0.088, 0.024, (cx, cy, zk), (0, 0, 0), ROPE, 12, 6, "Lligam"))
    p.append(spike((0.08, 0.02, 1.42), (0.64, -0.32, 1.90), 0.045, RUST, 6))
    add_rag(p, "y", 0.09, 1.78, 0.42, 0.70, CLOTH, 61, name="DrapTorxa")
    return finish_ground(p, "CV_TorchPost")


def cv_skull_pike():
    rng = random.Random(208)
    p = []
    p.append(log_obj((0.0, 0.0, 0.0), (0.09, 0.045, 2.34), 0.072, 0.030,
                     WOOD_D, seed=208, segs=10, rings=10, bow=(0.025, -0.02, 0.0),
                     gnarl=0.10, sharp_from=0.80, name="Pal"))
    skull(p, (0.075, -0.145, 2.02), 1.10, False, False, seed=5)
    p.append(torus(0.076, 0.023, (0.045, 0.022, 1.78), (0, 0, 0), ROPE, 10, 5, "Lligam"))
    # Ossos creuats i pedres irregulars a la base.
    bone(p, (-0.30, -0.10, 0.075), (0.30, 0.12, 0.12), 0.032)
    bone(p, (-0.25, 0.18, 0.10), (0.28, -0.16, 0.065), 0.028)
    for i in range(5):
        a = tau * float(i) / 5.0 + 0.4
        p.append(rock_obj((cos(a) * 0.24, sin(a) * 0.21, -0.012),
                          (0.13 + 0.03 * (i % 2), 0.11, 0.10 + 0.025 * (i % 3)),
                          "MAT_ConcreteDark" if i % 2 else "MAT_ConcreteRaw",
                          seed=208 + i, subdiv=2, name="Pedra"))
    add_rag(p, "y", 0.06, 1.72, 0.46, 0.82, CLOTH, 71, name="DrapEstaca")
    add_rag(p, "y", 0.08, 1.28, 0.32, 0.50, CLOTH_D, 72, name="DrapEstacaFosc")
    return finish_ground(p, "CV_SkullPike")


# ===========================================================================
#  9. Tenda de retalls cosida
# ===========================================================================
def cv_tent():
    rng = random.Random(209)
    p = []
    W, D, H, EAVE = 4.6, 4.0, 2.86, 1.62
    hw, hd = W * 0.5, D * 0.5
    # Pals de fusta, cavallets i biga de carena (direcci? Y).
    for y in (-hd, hd):
        for sx in (-1.0, 1.0):
            p.append(rod((sx * (hw - 0.14), y, 0.0), (sx * (hw - 0.14), y, EAVE + 0.04),
                         0.055, WOOD_D, 8, 0.0, "Pal"))
        p.append(rod((0.0, y, 0.0), (0.0, y, H), 0.062, WOOD_D, 8, 0.0, "PalCarena"))
    p.append(rod((0.0, -hd - 0.26, H), (0.0, hd + 0.26, H), 0.055, WOOD, 8, 0.0, "Carena"))
    # Coberta de retalls: tres franges per banda, tons de lona i pegats, sense
    # draps vermells ni peces que surtin del perfil de la tenda.
    roof_len = sqrt(hw * hw + (H - EAVE) * (H - EAVE)) + 0.12
    ang = atan2(H - EAVE, hw)
    mats_r = [TARP, TARP_P, TARP, TARP_D, TARP_P, TARP]
    idx = 0
    for sx in (-1.0, 1.0):
        for k in range(3):
            yc = -1.38 + 1.38 * float(k)
            mat = mats_r[idx % len(mats_r)]
            idx += 1
            cx = sx * (hw * 0.5 - 0.05)
            cz = (H + EAVE) * 0.5 + 0.03 + rng.uniform(-0.008, 0.008)
            p.append(box((roof_len, 1.35, 0.035),
                         (cx + sx * rng.uniform(-0.012, 0.012), yc, cz),
                         (radians(rng.uniform(-0.6, 0.6)), sx * ang, radians(rng.uniform(-0.5, 0.5))),
                         mat, 0.008, 1, 30.0, "TelaCoberta"))
    # Pe?a de carena i refor?os de corda a les vores.
    for yc in (-1.38, 0.0, 1.38):
        p.append(box((0.28, 1.32, 0.03), (0.0, yc, H + 0.048), mat_name=TARP_D, bevel=0.008, name="CarenaTela"))
    for sx in (-1.0, 1.0):
        p.append(rod((sx * (hw - 0.04), -hd - 0.12, EAVE + 0.034),
                     (sx * (hw - 0.04), hd + 0.12, EAVE + 0.034), 0.019, "MAT_MooringRope", 6, 0.0, "VoralCorda"))
    # Pany del darrere de lona tibada (no una paret de fusta).
    p.append(prism_xz([(-hw + 0.08, 0.02), (hw - 0.08, 0.02), (hw - 0.14, EAVE),
                       (0.0, H - 0.06), (-hw + 0.14, EAVE)], 0.04, y=hd + 0.02,
                      mat_name=TARP_D, bevel=0.006, name="PanyDarrere"))
    p.append(prism_xz([(0.25, 0.05), (hw - 0.14, 0.05), (hw - 0.16, EAVE - 0.02),
                       (0.0, H - 0.12)], 0.03, y=hd + 0.052, mat_name=TARP_P, bevel=0.005, name="PedacosDarrere"))
    p.append(rod((0.0, hd + 0.07, 0.0), (0.0, hd + 0.07, H - 0.05), 0.02, "MAT_MooringRope", 5, 0.0, "CosturaDarrere"))
    # Costat est: tancament baix de taulons i xapa dins del per?metre; costat
    # oest: fald? de lona tibada amb cordes.
    p.append(sheet(2.15, 1.25, (hw - 0.03, 0.35, 0.72), (0, 0, radians(90)), CORR, 0, "PlanxaEst"))
    p.append(prism_xz([(-2.25, 0.0), (2.25, 0.0), (2.25, 0.82), (0.2, 0.58), (-2.2, 0.95)],
                      0.035, y=0.0, mat_name=TARP_P, bevel=0.006,
                      loc=(-hw + 0.035, 0.65, 1.22), rot=(0, 0, radians(90)), name="FaldoOest"))
    # Interior: m?rfega, manta fosca i caixa (res no ?s vermell).
    p.append(box((1.02, 1.95, 0.14), (-1.1, 0.55, 0.12), mat_name="MAT_Mattress", bevel=0.04, segs=2))
    p.append(box((0.94, 1.85, 0.12), (-1.1, 0.55, 0.265), (radians(3), 0, radians(-3)),
                 TARP_D, 0.035, 1, 30.0, "Manta"))
    p.append(box((0.68, 0.52, 0.46), (1.25, 1.15, 0.24), mat_name=WOOD, bevel=0.022))
    p.append(box((0.32, 0.24, 0.12), (1.25, 1.15, 0.53), (0, 0, radians(20)), WOOD_D, 0.018, 1, 30.0, "CobertaCaixa"))
    # Rotllo de tela recollida sobre l'entrada (travat amb corda).
    p.append(cylinder(0.07, 1.0, (0.42, -hd - 0.03, 2.42), (0, radians(90), 0), TARP_P, 10, 0.01, 35.0, "TelaRecollida"))
    for x in (0.16, 0.68):
        p.append(torus(0.076, 0.014, (x, -hd - 0.03, 2.42), (0, radians(90), 0), "MAT_MooringRope", 10, 4, "Lligam"))
    # Costures i cordes de subjecci? a les quatre cantonades.
    for sx in (-1.0, 1.0):
        for y in (-hd, hd):
            p.append(rod((sx * (hw - 0.1), y, EAVE), (sx * (hw + 0.82), y, 0.04), 0.013,
                          "MAT_MooringRope", 5, 0.0, "Corda"))
            p.append(rod((sx * (hw + 0.80), y, 0.0), (sx * (hw + 0.84), y, 0.18), 0.024,
                          WOOD, 6, 0.0, "Estaca"))
    return finish_ground(p, "CV_Tent")


# ===========================================================================
#  10. Tugurio de la droga (cobert obert) i 11-14 estris del laboratori
# ===========================================================================
def cv_drug_shack():
    rng = random.Random(210)
    p = []
    W, D = 5.8, 3.8
    hw, hd = W * 0.5, D * 0.5
    front_z, back_z = 2.72, 3.36
    # Pals i bigues.
    for sx in (-1.0, 1.0):
        for sy, hz in ((-1.0, front_z), (1.0, back_z)):
            x = sx * (hw - 0.2)
            y = sy * (hd - 0.2)
            p.append(beam((x, y, 0.0), (x, y, hz), 0.19, 0.19, WOOD_D, 0.018, "Pal"))
            p.append(box((0.48, 0.48, 0.16), (x, y, 0.08), mat_name="MAT_ConcreteDark", bevel=0.025))
    p.append(beam((-hw, -hd + 0.2, front_z), (hw, -hd + 0.2, front_z), 0.18, 0.2, WOOD_D, 0.015))
    p.append(beam((-hw, hd - 0.2, back_z), (hw, hd - 0.2, back_z), 0.18, 0.2, WOOD_D, 0.015))
    p.append(beam((0.0, -hd + 0.2, front_z), (0.0, hd - 0.2, back_z), 0.11, 0.14, WOOD, 0.012, "Cintell"))
    # Coberta a un sol aiguavés, feta de planxes i un pegat de tela.
    slope = atan2(back_z - front_z, D - 0.4)
    ty = tan(slope)
    zc0 = (front_z + back_z) * 0.5 + 0.16
    for i in range(6):
        xc = -hw + 0.55 + 1.02 * float(i)
        w = 0.98
        mat = CORR if i not in (1, 4) else RUST
        if i == 4:
            mat = "MAT_CampTarpDark"
        p.append(sheet(w, D + 0.55, (xc, 0.0, zc0 + rng.uniform(-0.02, 0.02)),
                       (slope, 0, radians(rng.uniform(-0.8, 0.8))), mat,
                       name="Coberta", plane="xy", thickness=0.013, amp=0.014,
                       pitch=0.10, seed=i))
    for xc in (-hw + 0.1, 0.0, hw - 0.1):
        p.append(beam((xc, -hd - 0.1, front_z + 0.08), (xc, hd + 0.1, back_z + 0.08),
                      0.12, 0.14, WOOD_D, 0.012))
    # Paret del darrere: planxes, finestra oberta i prestatges.
    for sx in (-1.0, 1.0):
        p.append(sheet(2.35, 2.85, (sx * 1.55, hd, 1.6), (0, 0, radians(sx * 1.2)),
                       CORR if sx < 0 else RUST, 0, "ParetDarrere"))
    p.append(sheet(1.1, 0.72, (0.0, hd, 2.78), (0, 0, 0), CORR, 0, "ParetDarrereAlt"))
    # Costat dret tancat (x positiu) i esquerre mig obert amb tela.
    p.append(sheet(2.65, 2.55, (hw, 0.55, 1.5), (0, 0, radians(90)), CORR, 0, "ParetDreta"))
    p.append(sheet(1.25, 2.4, (hw, -1.42, 1.42), (0, 0, radians(90)), RUST, 0, "ParetDretaFront"))
    # Barra de fusta sota l'aro esquerre per penjar-hi la tela fosca (marge clar).
    p.append(beam((-hw + 0.05, -1.55, 2.60), (-hw + 0.05, 1.55, 2.56),
                  0.07, 0.07, WOOD_D, 0.01, "BarraTelaEsquerra"))
    for sy in (-1.62, 1.62):
        p.append(beam((-hw + 0.20, sy, 2.58), (-hw + 0.05, sy, 2.58),
                      0.06, 0.06, WOOD, 0.008, "MensulaTelaEsquerra"))
        p.append(rod((-hw + 0.06, sy, 2.46), (-hw + 0.06, sy - 0.35 * (1 if sy > 0 else -1), 2.58),
                     0.035, WOOD, 6, 0.0, "TornapuntaTela"))
    # Prestatges al fons amb pots, ampolles i caixes.
    for z in (0.95, 1.5, 2.05):
        p.append(box((2.0, 0.34, 0.06), (0.0, hd - 0.2, z), mat_name=WOOD, bevel=0.01))
        for sx in (-0.92, 0.92):
            p.append(beam((sx, hd - 0.2, 0.0), (sx, hd - 0.2, 2.2), 0.07, 0.07, WOOD_D, 0.008))
    for i in range(13):
        x = -0.85 + 0.14 * float(i % 7) + (0.17 if i >= 7 else 0.0)
        z = 0.98 if i % 2 == 0 else 1.53
        r = 0.045 + 0.012 * float(i % 3)
        h = 0.17 + 0.035 * float(i % 4)
        mat = GLASS if i % 3 != 0 else PLASTIC
        y = hd - 0.3 - 0.05 * float(i % 2)
        p.append(cylinder(r, h, (x, y, z + h * 0.5), (0, 0, 0), mat, 10, 0.0, 40.0, "Pot"))
        p.append(cylinder(r * 0.55, 0.045, (x, y, z + h + 0.02), (0, 0, 0), WOOD_D, 8, 0.0, 40.0, "Tap"))
        if i % 4 == 0:
            p.append(cylinder(r * 0.72, 0.02, (x, y, z + h * 0.68), (0, 0, 0), RESIDUE, 8, 0.0, 40.0, "Residu"))
    # Llitera al costat esquerre.
    p.append(box((0.9, 2.1, 0.09), (-1.85, 0.35, 0.5), mat_name=WOOD, bevel=0.015))
    for dx in (-0.36, 0.36):
        for dy in (-0.85, 0.85):
            p.append(beam((-1.85 + dx, 0.35 + dy, 0.0), (-1.85 + dx, 0.35 + dy, 0.48),
                          0.07, 0.07, RUST, 0.008))
    p.append(box((0.78, 1.9, 0.13), (-1.85, 0.35, 0.61), mat_name="MAT_Mattress", bevel=0.035, segs=2))
    p.append(box((0.82, 1.0, 0.07), (-1.85, 0.85, 0.71), (radians(2), 0, radians(4)),
                 CLOTH_D, 0.03, 1, 30.0, "Manta"))
    # Bombeta verda penjada i emblema V a la biga frontal.
    hanging_chain(p, 0.45, -0.45, 2.72, 2.38, IRON, 0.018)
    p.append(lathe([(0.05, 0.0), (0.2, 0.13), (0.21, 0.16)], IRON, 12,
                   (0.45, -0.45, 2.3), (0, 0, 0), 40.0, "Pantalla"))
    p.append(sphere(0.075, (0.45, -0.45, 2.25), RESIDUE, segments=10, rings=6, name="BombetaVerda"))
    v_emblem(p, (0.35, -hd + 0.08, front_z + 0.03), 0.62, 0.5, RED, 0.07, 0.06, -0.06)
    # Teles penjades de corda amb claus: una fosca a l'esquerra, una altra al
    # darrere del mur dret i dues de vermelles a la biga frontal.
    add_rag(p, "x_neg", 0.35, 2.56, 1.70, 1.75, CLOTH_D, 91, name="DrapEsquerre")
    add_rag(p, "x_pos", 0.50, 2.15, 1.25, 1.35, CLOTH_D, 92, name="DrapDret")
    add_rag(p, "y", -1.15, 2.68, 0.42, 0.72, CLOTH, 93, name="DrapFrontVermell")
    add_rag(p, "y", 1.45, 2.68, 0.34, 0.58, CLOTH_D, 94, name="DrapFrontFosc")
    # Taulons solts i bidó al lateral dret.
    p.append(cylinder(0.3, 0.88, (hw + 0.42, 1.25, 0.44), (0, 0, 0), RUST, 14, 0.025, 35.0, "Bido"))
    p.append(torus(0.305, 0.022, (hw + 0.42, 1.25, 0.62), (0, 0, 0), "MAT_FuelBlue", 14, 5, "Cercle"))
    return finish_ground(p, "CV_DrugShack")


def _flask(parts, x, y, z, r=0.1, h=0.3, mat=GLASS, fill=0.55, cap=True):
    parts.append(lathe([(r * 0.95, 0.0), (r, 0.025), (r, h * 0.6), (r * 0.36, h * 0.82),
                        (r * 0.3, h)], mat, 14, (x, y, z), (0, 0, 0), 42.0, "Matras"))
    if fill > 0.0:
        fh = h * 0.6 * fill
        parts.append(cylinder(r * 0.84, fh, (x, y, z + 0.03 + fh * 0.5), (0, 0, 0),
                              RESIDUE, 12, 0.0, 40.0, "Liquid"))
    if cap:
        parts.append(cylinder(r * 0.38, 0.055, (x, y, z + h + 0.02), (0, 0, 0), PLASTIC, 9, 0.0, 40.0, "Tap"))


def cv_drug_still():
    rng = random.Random(211)
    p = []
    p.append(box((1.65, 1.05, 0.12), (0.0, 0.0, 0.06), mat_name=WOOD, bevel=0.02))
    for x in (-0.65, 0.65):
        p.append(box((0.12, 1.02, 0.05), (x, 0.0, 0.145), mat_name=WOOD_D, bevel=0.01))
    # Caldera / forn: bidó amb cèrcols i braser.
    p.append(lathe([(0.34, 0.14), (0.35, 0.2), (0.35, 0.82), (0.31, 0.9)],
                   RUST, 18, (-0.08, 0.05, 0.0), (0, 0, 0), 45.0, "Caldera"))
    for z in (0.34, 0.72):
        p.append(torus(0.352, 0.022, (-0.08, 0.05, z), (0, 0, 0), "MAT_FuelBlue", 18, 5, "Cèrcol"))
    p.append(box((0.3, 0.04, 0.2), (-0.08, -0.32, 0.38), mat_name=DARK, bevel=0.015, name="BocaForn"))
    p.append(box((0.21, 0.05, 0.12), (-0.08, -0.335, 0.36), mat_name="MAT_Ember", bevel=0.01, name="Brasa"))
    p.append(rod((-0.25, 0.05, 0.92), (-0.25, 0.05, 1.0), 0.025, RUST, 7, 0.0, "Xemeneia"))
    # Olla destil·ladora i columna de reflux amb serpentí de coure.
    p.append(lathe([(0.3, 0.95), (0.32, 1.02), (0.3, 1.12), (0.15, 1.24), (0.06, 1.3)],
                   STEEL, 18, (-0.08, 0.05, 0.0), (0, 0, 0), 45.0, "Olla"))
    p.append(cylinder(0.075, 0.9, (-0.08, 0.05, 1.72), (0, 0, 0), STEEL, 12, 0.01, 40.0, "Columna"))
    p.append(cylinder(0.085, 0.06, (-0.08, 0.05, 2.2), (0, 0, 0), "MAT_CopperPatina", 12, 0.008, 40.0, "Tapa"))
    helix(p, (-0.08, 0.05, 1.36), (-0.08, 0.05, 2.08), 0.145, 4.2, 0.022, "MAT_CopperPatina", 10, 0.4, 211, 7)
    # Tub de coure cap al condensador (buit d'aigua).
    pipe_pts = [Vector((-0.08, 0.05, 2.16)), Vector((-0.08, 0.22, 2.28)),
                Vector((0.4, 0.26, 2.26)), Vector((0.55, 0.18, 2.02)), Vector((0.55, 0.14, 1.82))]
    for i in range(len(pipe_pts) - 1):
        p.append(rod(pipe_pts[i], pipe_pts[i + 1], 0.024, "MAT_CopperPatina", 8, 0.0, "TubCoure"))
    for pt in pipe_pts[1:-1]:
        p.append(sphere(0.034, pt, "MAT_CopperPatina", segments=8, rings=5, name="Colze"))
    # Condensador: poal amb aigua i tub interior, amb degoteig verd.
    p.append(lathe([(0.27, 0.14), (0.29, 0.18), (0.31, 0.78), (0.33, 0.8)], RUST, 16,
                   (0.58, 0.1, 0.0), (0, 0, 0), 40.0, "Condensador"))
    p.append(cylinder(0.26, 0.04, (0.58, 0.1, 0.74), (0, 0, 0), "MAT_GlassDirty", 16, 0.0, 40.0, "Aigua"))
    _flask(p, 0.5, -0.35, 0.16, 0.085, 0.22, GLASS, 0.7)
    # Bombona de gas blava i mànega.
    p.append(cylinder(0.16, 0.78, (-0.66, -0.12, 0.52), (0, 0, 0), "MAT_FuelBlue", 14, 0.03, 35.0, "Bombona"))
    p.append(sphere(0.16, (-0.66, -0.12, 0.9), "MAT_FuelBlue", scale=(1, 1, 0.65), segments=14, rings=7, name="Cúpula"))
    p.append(torus(0.07, 0.02, (-0.66, -0.12, 1.03), (0, 0, 0), IRON, 10, 5, "Anella"))
    p.append(rod((-0.66, -0.05, 0.95), (-0.42, -0.28, 0.72), 0.026, RUBBER, 7, 0.0, "Mànega"))
    p.append(rod((-0.42, -0.28, 0.72), (-0.13, -0.31, 0.42), 0.026, RUBBER, 7, 0.0, "Mànega"))
    p.append(rod((-0.13, -0.31, 0.42), (-0.1, -0.33, 0.36), 0.03, "MAT_BrassAged", 7, 0.0, "Broquet"))
    # Petits detalls: cullera, drap plegat a la fusta i poal.
    p.append(rod((0.2, -0.35, 0.2), (0.42, -0.45, 0.22), 0.018, STEEL, 6, 0.0, "Cullera"))
    p.append(prism_xz([(-0.24, 0.0), (0.06, -0.01), (0.25, 0.02), (0.22, 0.26),
                       (0.04, 0.22), (-0.20, 0.29)], 0.03, y=0.0, mat_name=CLOTH_D,
                      bevel=0.006, loc=(-0.62, -0.39, 0.128),
                      rot=(radians(88), 0, radians(18)), name="DrapEsquinçat"))
    return finish_ground(p, "CV_DrugStill")


def cv_drug_table():
    rng = random.Random(212)
    p = []
    top = 0.9
    p.append(box((2.05, 0.95, 0.065), (0.0, 0.0, top), mat_name="MAT_Plywood", bevel=0.015))
    # Marc metàl·lic i cavallets.
    for sx in (-0.92, 0.92):
        for sy in (-0.38, 0.38):
            p.append(beam((sx, sy, 0.0), (sx, sy, top - 0.04), 0.065, 0.065, RUST, 0.008))
        p.append(beam((sx, -0.38, 0.22), (sx, 0.38, 0.22), 0.055, 0.055, RUST, 0.006))
        p.append(beam((sx, -0.38, 0.25), (sx, 0.34, top - 0.06), 0.045, 0.045, RUST, 0.006))
    p.append(beam((-0.92, 0.0, 0.22), (0.92, 0.0, 0.22), 0.055, 0.055, RUST, 0.006))
    # Caixa i bidó petit a sota.
    p.append(box((0.62, 0.48, 0.38), (-0.45, 0.02, 0.23), mat_name=WOOD, bevel=0.02))
    p.append(cylinder(0.17, 0.46, (0.42, 0.05, 0.32), (0, 0, 0), "MAT_FuelBlue", 12, 0.02, 35.0, "Bombona"))
    zt = top + 0.035
    # Tremuja de vidre amb residu i cremador.
    _flask(p, -0.66, 0.05, zt, 0.13, 0.36, GLASS, 0.62)
    p.append(torus(0.09, 0.022, (-0.66, 0.05, zt + 0.03), (0, 0, 0), IRON, 12, 5, "Suport"))
    for a in range(3):
        ang = tau * float(a) / 3.0
        p.append(rod((-0.66 + cos(ang) * 0.13, 0.05 + sin(ang) * 0.13, zt),
                     (-0.66 + cos(ang) * 0.1, 0.05 + sin(ang) * 0.1, zt + 0.2),
                     0.016, IRON, 6, 0.0, "Barra"))
    p.append(box((0.1, 0.08, 0.035), (-0.66, 0.05, zt + 0.045), mat_name="MAT_Ember", bevel=0.006, name="Cremador"))
    p.append(rod((-0.66, 0.05, zt + 0.06), (-0.2, 0.06, zt + 0.12), 0.015, "MAT_CopperPatina", 6, 0.0, "Tub"))
    _flask(p, -0.28, 0.07, zt, 0.075, 0.21, GLASS, 0.75)
    _flask(p, 0.06, -0.22, zt, 0.06, 0.16, GLASS, 0.62)
    # Morter, balança i safata de vials.
    p.append(lathe([(0.1, 0.0), (0.145, 0.04), (0.155, 0.15), (0.13, 0.16)], "MAT_ConcreteRaw", 14,
                   (0.22, 0.16, zt), (0, 0, 0), 40.0, "Morter"))
    p.append(rod((0.2, 0.14, zt + 0.1), (0.29, 0.1, zt + 0.3), 0.03, "MAT_ConcreteRaw", 8, 0.0, "MàDeMorter"))
    p.append(box((0.3, 0.2, 0.045), (0.68, -0.18, zt + 0.02), mat_name=STEEL, bevel=0.01, name="Safata"))
    for i in range(6):
        _flask(p, 0.56 + 0.05 * float(i), -0.18 + 0.025 * float(i % 2), zt + 0.045, 0.022, 0.13, GLASS, 0.6, False)
    # Balança de braços i paper amb comptes.
    p.append(cylinder(0.028, 0.34, (0.52, 0.3, zt + 0.17), (0, 0, 0), "MAT_BrassAged", 10, 0.008, 40.0, "PeuBalança"))
    p.append(beam((0.2, 0.3, zt + 0.37), (0.84, 0.3, zt + 0.37), 0.03, 0.035, "MAT_BrassAged", 0.005))
    for x in (0.2, 0.84):
        p.append(rod((x, 0.3, zt + 0.37), (x, 0.3, zt + 0.27), 0.008, "MAT_BrassAged", 5, 0.0, "Cadena"))
        p.append(lathe([(0.07, 0.0), (0.085, 0.022)], "MAT_BrassAged", 10, (x, 0.3, zt + 0.24), (0, 0, 0), 40.0, "Platillo"))
    p.append(box((0.2, 0.28, 0.025), (0.05, 0.34, zt + 0.02), (0, 0, radians(14)), "MAT_Paper", 0.004, 1, 30.0, "Paper"))
    # Xeringues i culleretes.
    for k in range(3):
        x = -0.1 + 0.18 * float(k)
        y = -0.36 + 0.02 * float(k)
        p.append(rod((x, y, zt + 0.03), (x + 0.22, y + 0.06, zt + 0.035), 0.012, GLASS, 6, 0.0, "Xeringa"))
        p.append(rod((x + 0.22, y + 0.06, zt + 0.035), (x + 0.34, y + 0.09, zt + 0.04), 0.004, STEEL, 5, 0.0, "Agulla"))
        p.append(rod((x - 0.09, y - 0.02, zt + 0.03), (x, y, zt + 0.03), 0.007, PLASTIC, 5, 0.0, "Embol"))
    return finish_ground(p, "CV_DrugTable")


def cv_drug_scatter():
    rng = random.Random(213)
    p = []
    # Ampolles i vials buits, xeringues, culleres, paperines i vidres.
    for i in range(13):
        ang = rng.uniform(0, tau)
        rad = sqrt(rng.random()) * 0.98
        x = cos(ang) * rad * 1.15
        y = sin(ang) * rad * 0.72
        z = 0.028 + 0.004 * float(i % 3)
        yaw = rng.uniform(0, tau)
        r = 0.026 + 0.006 * float(i % 3)
        ln = 0.13 + 0.04 * float(i % 4)
        broken = i % 4 == 3
        if not broken:
            obj = lathe([(0.0, 0.0), (r, 0.008), (r, ln * 0.68), (r * 0.38, ln * 0.8),
                         (r * 0.32, ln)], GLASS, 9, (0, 0, 0), (0, 0, 0), 40.0, "Ampolla")
        else:
            obj = lathe([(0.0, 0.0), (r, 0.008), (r, ln * 0.42), (r * 0.72, ln * 0.5),
                         (r * 0.6, ln * 0.54)], GLASS, 9, (0, 0, 0), (0, 0, 0), 40.0, "AmpollaTrencada")
        obj.rotation_euler = (radians(90 + rng.uniform(-10, 10)), 0, yaw)
        obj.location = (x, y, z + r * 0.9)
        p.append(obj)
        if broken or i % 5 == 0:
            p.append(sphere(0.032, (x + rng.uniform(-0.08, 0.08), y + rng.uniform(-0.08, 0.08), 0.018),
                            RESIDUE, scale=(1.2, 0.9, 0.28), segments=8, rings=4, name="Residu"))
    for i in range(8):
        ang = rng.uniform(0, tau)
        rad = sqrt(rng.random()) * 0.92
        x = cos(ang) * rad * 1.15
        y = sin(ang) * rad * 0.72
        yaw = rng.uniform(0, tau)
        upright = i < 2
        r = 0.03 + 0.005 * float(i % 2)
        h = 0.11 + 0.03 * float(i % 3)
        if upright:
            p.append(cylinder(r, h, (x, y, h * 0.5), (0, 0, 0), GLASS, 9, 0.0, 40.0, "Vial"))
            p.append(cylinder(r * 0.86, 0.022, (x, y, h + 0.01), (0, 0, 0), PLASTIC, 9, 0.0, 40.0, "Tap"))
            p.append(cylinder(r * 0.7, 0.012, (x, y, h * 0.36), (0, 0, 0), RESIDUE, 9, 0.0, 40.0, "Residu"))
        else:
            obj = cylinder(r, h, (0, 0, 0), (radians(90), 0, yaw), GLASS, 9, 0.0, 40.0, "Vial")
            obj.location = (x, y, 0.03)
            p.append(obj)
            cap = cylinder(r * 0.86, 0.026, (0, 0, 0), (radians(90), 0, yaw), PLASTIC, 9, 0.0, 40.0, "Tap")
            cap.location = (x + cos(yaw + pi * 0.5) * (h * 0.5 + 0.013),
                            y + sin(yaw + pi * 0.5) * (h * 0.5 + 0.013) * 0.0, 0.03)
            p.append(cap)
    for i in range(7):
        ang = rng.uniform(0, tau)
        rad = sqrt(rng.random()) * 0.9
        x = cos(ang) * rad * 1.12
        y = sin(ang) * rad * 0.68
        yaw = rng.uniform(0, tau)
        barrel = cylinder(0.012, 0.105, (0, 0, 0), (radians(90), 0, yaw), GLASS, 7, 0.0, 40.0, "Xeringa")
        barrel.location = (x, y, 0.03)
        p.append(barrel)
        dx, dy = cos(yaw + pi * 0.5), sin(yaw + pi * 0.5)
        p.append(rod((x - dx * 0.07, y - dy * 0.07, 0.03), (x - dx * 0.13, y - dy * 0.13, 0.03),
                     0.006, PLASTIC, 5, 0.0, "Embol"))
        p.append(rod((x + dx * 0.055, y + dy * 0.055, 0.03), (x + dx * 0.15, y + dy * 0.15, 0.03),
                     0.0035, STEEL, 5, 0.0, "Agulla"))
        p.append(rod((x - dx * 0.13, y - dy * 0.13, 0.012), (x - dx * 0.13, y - dy * 0.13, 0.048),
                     0.012, PLASTIC, 5, 0.0, "Topall"))
    # Culleres, paperines de plata i vidres.
    for i in range(3):
        ang = rng.uniform(0, tau)
        x, y = cos(ang) * 0.72, sin(ang) * 0.4
        yaw = rng.uniform(0, tau)
        p.append(sphere(0.04, (x, y, 0.028), STEEL, scale=(1.0, 1.4, 0.28), segments=9, rings=4, name="Cullera"))
        p.append(rod((x, y, 0.026), (x + cos(yaw) * 0.15, y + sin(yaw) * 0.15, 0.024),
                     0.008, STEEL, 5, 0.0, "Mànec"))
    for i in range(7):
        ang = rng.uniform(0, tau)
        rad = sqrt(rng.random()) * 0.85
        x, y = cos(ang) * rad * 1.1, sin(ang) * rad * 0.66
        p.append(box((rng.uniform(0.07, 0.13), rng.uniform(0.05, 0.09), 0.006),
                     (x, y, 0.014 + 0.002 * float(i % 3)),
                     (radians(rng.uniform(-18, 18)), radians(rng.uniform(-18, 18)), rng.uniform(0, tau)),
                     PAPER if False else "MAT_Paper", 0.002, 1, 30.0, "Paperina"))
    for i in range(12):
        ang = rng.uniform(0, tau)
        rad = sqrt(rng.random()) * 1.05
        x, y = cos(ang) * rad * 1.15, sin(ang) * rad * 0.7
        p.append(box((rng.uniform(0.025, 0.07), rng.uniform(0.02, 0.05), 0.01),
                     (x, y, 0.018), (0, radians(rng.uniform(-12, 12)), rng.uniform(0, tau)),
                     GLASS, 0.002, 1, 30.0, "Vidre"))
    return finish_ground(p, "CV_DrugScatter")


def cv_drug_crate():
    rng = random.Random(214)
    p = []
    # Caixa oberta amb tapes i reforços.
    p.append(box((1.0, 0.68, 0.07), (0.0, 0.0, 0.035), mat_name=WOOD, bevel=0.012))
    for sy in (-0.31, 0.31):
        p.append(box((1.0, 0.055, 0.42), (0.0, sy, 0.26), mat_name=WOOD, bevel=0.01))
    for sx in (-0.48, 0.48):
        p.append(box((0.055, 0.68, 0.42), (sx, 0.0, 0.26), mat_name=WOOD, bevel=0.01))
    for sx in (-0.47, 0.47):
        p.append(box((0.07, 0.72, 0.48), (sx, 0.0, 0.25), mat_name=RUST, bevel=0.008))
    # Tapa repenjada al darrere.
    p.append(box((1.02, 0.68, 0.055), (0.0, 0.34, 0.56), (radians(-68), 0, 0),
                 WOOD, 0.012, 1, 30.0, "Tapa"))
    # Palla, ampolles, vials, paperines i una xeringa.
    for i in range(16):
        x = rng.uniform(-0.4, 0.4)
        y = rng.uniform(-0.24, 0.24)
        p.append(rod((x, y, 0.08), (x + rng.uniform(-0.12, 0.12), y + rng.uniform(-0.1, 0.1),
                     0.25 + rng.uniform(0.0, 0.12)), 0.008, "MAT_CampTarp", 4, 0.0, "Palla"))
    for i in range(4):
        r = 0.06 + 0.012 * float(i % 2)
        h = 0.25 + 0.04 * float(i % 3)
        _flask(p, -0.32 + 0.2 * float(i), 0.12 if i % 2 == 0 else -0.05, 0.07, r, h, GLASS, 0.68)
    for i in range(5):
        _flask(p, -0.15 + 0.075 * float(i), -0.2 + 0.03 * float(i % 2), 0.07, 0.028, 0.14, GLASS, 0.5, False)
    p.append(box((0.6, 0.09, 0.08), (0.0, -0.26, 0.45), (radians(-35), 0, radians(4)), WOOD, 0.01, 1, 30.0, "Nansa"))
    p.append(sphere(0.07, (0.3, -0.15, 0.13), RESIDUE, scale=(1.3, 1.0, 0.35), segments=9, rings=5, name="Residu"))
    p.append(sphere(0.05, (0.13, 0.03, 0.1), RESIDUE, scale=(1.3, 1.0, 0.35), segments=9, rings=5, name="Residu"))
    p.append(rod((0.18, 0.06, 0.18), (0.38, 0.16, 0.21), 0.012, GLASS, 6, 0.0, "Xeringa"))
    p.append(rod((0.38, 0.16, 0.21), (0.48, 0.2, 0.22), 0.004, STEEL, 5, 0.0, "Agulla"))
    return finish_ground(p, "CV_DrugCrate")


# ===========================================================================
#  15. Foguera amb trípode i 16. Rellotge de trofeus del líder
# ===========================================================================
def cv_fire_pit():
    rng = random.Random(215)
    p = []
    # Anell de pedres irregulars (roques amb volum orgànic, no caixes).
    n = 11
    for i in range(n):
        a = tau * float(i) / float(n) + 0.08
        r = 0.88 + rng.uniform(-0.03, 0.05)
        p.append(rock_obj((cos(a) * r, sin(a) * r, -0.012),
                          (0.24 + rng.uniform(-0.03, 0.05),
                           0.21 + rng.uniform(-0.02, 0.04),
                           0.20 + rng.uniform(-0.02, 0.04)),
                          "MAT_ConcreteDark" if i % 3 else "MAT_ConcreteRaw",
                          seed=215 + i, subdiv=2, name="Pedra"))
    # Cendra i troncs cremats.
    p.append(cylinder(0.7, 0.055, (0, 0, 0.03), (0, 0, 0), DARK, 20, 0.0, 40.0, "Cendra"))
    for i in range(6):
        a = tau * float(i) / 6.0 + 0.25
        p0 = (cos(a) * 0.55, sin(a) * 0.55, 0.14)
        p1 = (cos(a + 2.2) * 0.1, sin(a + 2.2) * 0.1, 0.38 + 0.04 * float(i % 2))
        p.append(rod(p0, p1, 0.075, WOOD_D if i % 2 else DARK, 8, 0.0, "Tronc"))
        p.append(sphere(0.085, (p0[0] * 0.55, p0[1] * 0.55, 0.19), "MAT_Ember",
                        scale=(1.0, 1.0, 0.6), segments=8, rings=5, name="Brasa"))
    # Trípode amb olla penjada.
    apex = Vector((0.0, 0.0, 2.0))
    for i in range(3):
        a = tau * float(i) / 3.0 + 0.4
        p.append(rod((cos(a) * 0.98, sin(a) * 0.98, 0.05), apex, 0.032, IRON, 8, 0.0, "PotA"))
        p.append(torus(0.045, 0.022, (cos(a) * 0.95, sin(a) * 0.95, 0.07), (0, 0, 0), IRON, 8, 5, "Anella"))
    p.append(torus(0.055, 0.025, (0, 0, 1.99), (0, 0, 0), IRON, 10, 5, "AnellaApex"))
    hanging_chain(p, 0.0, 0.0, 1.95, 1.38, IRON, 0.022)
    p.append(lathe([(0.0, 0.0), (0.2, 0.02), (0.25, 0.12), (0.25, 0.3), (0.22, 0.33)],
                   IRON, 16, (0.0, 0.0, 1.0), (0, 0, 0), 40.0, "Olla"))
    p.append(torus(0.24, 0.022, (0.0, 0.0, 1.3), (0, 0, 0), IRON, 16, 5, "VoraOlla"))
    # Calavera i ossos al costat de la foguera.
    skull(p, (0.98, -0.56, 0.205), 0.95, False, False, seed=8)
    bone(p, (0.65, -0.86, 0.06), (1.25, -0.68, 0.09), 0.03)
    return finish_ground(p, "CV_FirePit")


def cv_trophy_rack():
    rng = random.Random(216)
    p = []
    # Posts i bigues (fusta i acer).
    for sx in (-1.0, 1.0):
        top = Vector((sx * 1.82, 0.1, 4.25))
        p.append(beam((sx * 2.02, 0.12, 0.0), top, 0.24, 0.24, WOOD_D, 0.022, "Post"))
        p.append(box((0.76, 0.76, 0.25), (sx * 2.02, 0.12, 0.125), mat_name="MAT_ConcreteRaw", bevel=0.03))
        p.append(beam((sx * 2.35, 0.15, 0.0), (sx * 1.86, 0.1, 2.1), 0.14, 0.14, WOOD, 0.015, "Contrapunt"))
        # Banyes grans coronant els pals (tubs corbs de material bany).
        pts = sample_path([Vector((sx * 1.84, 0.11, 4.10)),
                           Vector((sx * 2.24, 0.05, 4.40)),
                           Vector((sx * 2.53, -0.02, 4.80)),
                           Vector((sx * 2.46, -0.06, 5.22))], 5)
        npts = len(pts)
        p.append(tube_mesh(pts, [0.115 * ((1.0 - float(k) / (npts - 1)) ** 1.1) + 0.014
                                  for k in range(npts)], 10, HORN, "BanyaGran", True))
    p.append(beam((-2.25, 0.08, 4.08), (2.25, 0.08, 4.08), 0.22, 0.24, WOOD_D, 0.02))
    p.append(beam((-2.1, 0.08, 3.28), (2.1, 0.08, 3.28), 0.16, 0.18, WOOD, 0.015))
    p.append(beam((-1.95, 0.3, 0.9), (1.95, 0.3, 3.9), 0.1, 0.1, RUST, 0.01))
    p.append(beam((1.95, 0.3, 0.9), (-1.95, 0.3, 3.9), 0.1, 0.1, RUST, 0.01))
    # Calavera gegant banyuda al centre (ulls de brasa dins les conques).
    skull(p, (0.0, -0.05, 2.98), 2.05, True, True, seed=11)
    # Calaveres penjades de cadenes (una mica girades perquè no siguin iguals).
    hang = [(-1.55, 1.95, 1.25, 0.85, 4.0), (-0.75, 1.65, 0.95, 0.72, -5.0),
            (0.78, 1.58, 1.05, 0.76, 6.0), (1.56, 1.9, 1.3, 0.82, -3.0)]
    for i, (x, ztop, zc, sc, tilt) in enumerate(hang):
        hanging_chain(p, x, -0.16, ztop, zc + 0.23, IRON_C, 0.022)
        skull(p, (x, -0.16, zc), sc, False, False, seed=12 + i, pitch=tilt)
    # Ossos creuats i brancs de costella.
    for sx in (-1.2, 1.2):
        bone(p, (sx - 0.42, -0.1, 2.85), (sx + 0.42, -0.1, 2.45), 0.045)
        bone(p, (sx + 0.42, -0.1, 2.85), (sx - 0.42, -0.1, 2.45), 0.04)
    for i in range(4):
        z = 2.35 - 0.22 * float(i)
        p.append(torus(0.34 - 0.03 * float(i), 0.028, (-1.2, -0.02, z), (radians(90), 0, radians(8)),
                       BONE, 12, 5, "Costella"))
    # Estandards vermells esqueixats als costats, penjats de corda amb claus.
    add_rag(p, "y", -1.62, 3.20, 0.62, 1.90, CLOTH, 111, name="EstandardOest")
    add_rag(p, "y", 1.60, 3.20, 0.66, 2.05, CLOTH, 112, name="EstandardEst")
    add_rag(p, "y", -1.05, 3.18, 0.38, 1.05, CLOTH_D, 113, name="EstandardOestPetit")
    add_rag(p, "y", 1.00, 3.18, 0.40, 1.15, CLOTH_D, 114, name="EstandardEstPetit")
    # Escuts/emblemes V i calaveres a terra.
    for i, (sx, sy, rz) in enumerate(((-1.45, -0.55, -12), (1.3, -0.62, 14), (0.1, -0.82, 2))):
        skull(p, (sx, sy, 0.205), 0.9, False, False, seed=16 + i, yaw=rz)
    bone(p, (-0.9, -0.85, 0.06), (0.7, -0.95, 0.08), 0.036)
    p.append(sheet(0.60, 0.70, (-1.98, -0.31, 2.2), (0, 0, radians(-4)), CORR,
                   name="Escut", pitch=0.07, amp=0.010, seed=9))
    v_emblem(p, (-1.98, -0.365, 2.2), 0.36, 0.42, RED, 0.055, 0.045, 0.0)
    return finish_ground(p, "CV_TrophyRack")


# ===========================================================================
#  17. Clos de baralles circular i 18. Gàbia penjant
# ===========================================================================
def cv_pit_ring():
    rng = random.Random(217)
    p = []
    R_SEG = 3.08
    N = 16
    gap_index = 8  # entrada per l'oest (angle ~ pi)
    for i in range(N):
        a = tau * float(i) / float(N)
        if i == gap_index:
            continue
        cx, cy = cos(a) * R_SEG, sin(a) * R_SEG
        rz = a + pi * 0.5
        # Tronc/tauló radial i pneumàtics apilats.
        mat_plank = "MAT_Blood" if i % 4 == 2 else WOOD_D
        p.append(box((1.18, 0.09, 0.58), (cx, cy, 0.34), (radians(rng.uniform(-3, 3)), 0, rz),
                     mat_plank, 0.02, 1, 30.0, "Tauló"))
        if i % 2 == 0:
            p.append(sheet(0.98, 0.50, (cx * 0.965, cy * 0.965, 0.66),
                           (radians(rng.uniform(-5, 5)), 0, rz + radians(3)), RUST,
                           name="Xapa", pitch=0.08, amp=0.012, seed=i))
        for k, zt in enumerate((0.15, 0.43)):
            tr = torus(0.44 + 0.02 * k, 0.135, (cx, cy, zt), (0, 0, radians(rng.uniform(0, 30))),
                       RUBBER, 14, 6, "Pneumatic")
            # Els pneumàtics es desplacen una mica per fora del tauló.
            tr.location.x += cos(a) * 0.16
            tr.location.y += sin(a) * 0.16
            p.append(tr)
        # Pals alts cada dues seccions.
        if i % 2 == 1:
            px, py = cos(a) * 3.52, sin(a) * 3.52
            p.append(log_obj((px, py, 0.0), (px + 0.02 * sin(i), py + 0.02 * cos(i), 1.74),
                             0.082, 0.016, WOOD_D if i % 4 == 1 else WOOD,
                             seed=217 + i, segs=9, rings=8, gnarl=0.09, name="Pal"))
    # Cables del clos entre pals.
    post_angles = [tau * float(i) / float(N) for i in range(N) if i % 2 == 1]
    for k in range(len(post_angles)):
        a0 = post_angles[k]
        a1 = post_angles[(k + 1) % len(post_angles)]
        q0 = Vector((cos(a0) * 3.52, sin(a0) * 3.52, 1.24))
        q1 = Vector((cos(a1) * 3.52, sin(a1) * 3.52, 1.24))
        p.append(rod(q0, q1, 0.014, RUST, 5, 0.0, "Cable"))
        mid = (q0 + q1) * 0.5
        p.append(rod(mid - Vector((0.06, 0.03, 0.07)), mid + Vector((0.06, 0.05, 0.07)), 0.008, RUST, 4, 0.0, "Pua"))
    # Terra del clos: disc de terra premsada, sang i taulons trencats.
    p.append(cylinder(2.62, 0.07, (0.0, 0.0, 0.035), (0, 0, 0), "MAT_ConcreteDark", 28, 0.0, 40.0, "TerraClos"))
    for i in range(6):
        a = rng.uniform(0, tau)
        r = rng.uniform(0.3, 1.65)
        p.append(sphere(rng.uniform(0.35, 0.72), (cos(a) * r, sin(a) * r, 0.075),
                        "MAT_Blood", scale=(1.0, rng.uniform(0.5, 0.9), 0.035), segments=12, rings=4, name="Sang"))
    for i in range(5):
        a = rng.uniform(0, tau)
        r = rng.uniform(0.7, 2.0)
        p.append(box((rng.uniform(0.5, 0.95), 0.14, 0.025), (cos(a) * r, sin(a) * r, 0.095),
                     (radians(rng.uniform(-4, 4)), radians(rng.uniform(-4, 4)), rng.uniform(0, tau)),
                     WOOD_D, 0.006, 1, 30.0, "TaulóTrencat"))
    skull(p, (0.35, 0.42, 0.20), 0.85, False, False, seed=17)
    bone(p, (-0.9, -0.45, 0.09), (-0.2, -0.92, 0.10), 0.03)
    return finish_ground(p, "CV_PitRing")


def cv_hanging_cage():
    rng = random.Random(218)
    p = []
    # Forca de tronc amb bra? de ferro forjat, contrapunt i abra?adores.
    p.append(log_obj((-0.80, 0.0, 0.0), (-0.72, 0.02, 3.74), 0.175, 0.105,
                     WOOD_D, seed=218, segs=13, rings=12, bow=(0.025, -0.02, 0.0),
                     broken=True, gnarl=0.10, name="Post"))
    p.append(beam((-0.78, 0.20, 0.0), (-0.38, 0.07, 1.95), 0.16, 0.16, WOOD, 0.02, "Contrapunt"))
    p.append(beam((-0.82, 0.02, 3.30), (1.02, 0.02, 3.30), 0.15, 0.17, WOOD_D, 0.02, "Bra?"))
    p.append(beam((-0.72, 0.06, 2.72), (0.28, 0.03, 3.25), 0.09, 0.09, RUST, 0.01, "Tornapunta"))
    for zz in (1.02, 2.15, 3.22):
        p.append(torus(0.172 if zz < 2.6 else 0.132, 0.028, (-0.77 + 0.02 * zz * 0.1,
                     0.01, zz), (0, 0, 0), IRON_C, 14, 6, "Abra?adora"))
        for k in range(4):
            a = tau * k / 4.0 + 0.4
            p.append(sphere(0.026, (-0.77 + cos(a) * 0.175, 0.01 + sin(a) * 0.175, zz),
                            RUST, scale=(1, 1, 0.8), segments=6, rings=4, name="Rivet"))
    p.append(box((0.82, 0.82, 0.16), (-0.78, 0.0, 0.08), mat_name="MAT_ConcreteDark", bevel=0.03))
    # Anella forjada a la punta del bra? per on passa la cadena.
    p.append(torus(0.075, 0.022, (0.72, 0.02, 3.255), (radians(90), 0, 0), IRON_C, 14, 6, "AnellaBra?"))
    p.append(rod((0.72, 0.02, 3.21), (0.72, 0.02, 3.36), 0.022, IRON_C, 6, 0.0, "CargolAnella"))
    # G?bia de ferro forjat: barrots corbats, c?rcols i rivets.
    cx, cy = 0.72, 0.02
    top_z, bot_z = 2.08, 0.72

    def cage_r(t):
        return 0.37 + 0.04 * sin(pi * t) + 0.045 * t

    def cage_pt(a, t, extra=0.0):
        rr = cage_r(t) + extra
        return Vector((cx + cos(a) * rr, cy + sin(a) * rr, bot_z + (top_z - bot_z) * t))

    bars = 12
    bar_angles = [tau * float(i) / bars + 0.15 for i in range(bars)]
    for i, a in enumerate(bar_angles):
        pts = []
        for k in range(6):
            t = float(k) / 5.0
            wob = 0.004 * sin(i * 1.9 + t * 5.0)
            if i == 4:
                wob -= 0.018 * sin(pi * t) * (0.5 + 0.5 * sin(t * 3.0))
            pts.append(cage_pt(a, t, wob))
        rbar = 0.0165 + 0.0035 * (0.5 + 0.5 * sin(i * 2.3))
        p.append(tube_mesh(pts, [rbar * 1.05, rbar, rbar * 0.98, rbar, rbar * 1.02,
                                 rbar * 1.08], 6, IRON_C, "Barra", True))
    band_z = [top_z, top_z - 0.34, 1.36, top_z - 1.02, bot_z]
    for bi, bz in enumerate(band_z):
        t = (bz - bot_z) / (top_z - bot_z)
        rr = cage_r(t) + 0.021
        p.append(torus(rr, 0.025, (cx, cy, bz), (0, 0, 0), IRON_C if bi % 2 == 0 else RUST,
                       20, 5, "C?rcol"))
        if bi in (0, 2):
            for a in bar_angles:
                pos = Vector((cx + cos(a) * (rr + 0.023), cy + sin(a) * (rr + 0.023), bz))
                p.append(sphere(0.023, pos, RUST if bi != 2 else STEEL,
                                scale=(1.0, 1.0, 0.75), segments=5, rings=3, name="Rivet"))
    # C?pula de barrots corbats cap a l'anella del cim.
    dome_top = top_z + 0.27
    for a in bar_angles:
        ctrl = []
        for k in range(5):
            t = float(k) / 4.0
            rr = (cage_r(1.0) - 0.005) * (1.0 - t) + 0.075 * t
            zz = top_z + 0.015 + 0.255 * sin(t * pi * 0.5) ** 0.82
            ctrl.append(Vector((cx + cos(a) * rr, cy + sin(a) * rr, zz)))
        p.append(tube_mesh(ctrl, [0.017, 0.015, 0.014, 0.014, 0.016], 5, IRON_C, "BarraC?pula", True))
    p.append(torus(0.078, 0.024, (cx, cy, dome_top + 0.01), (0, 0, 0), IRON_C, 16, 6, "AnellaCim"))
    p.append(torus(0.062, 0.022, (cx, cy, dome_top + 0.075), (radians(90), 0, 0), IRON_C, 14, 6, "AnellaGanxo"))
    # Fons de cistella corbat cap a baix i graella de barrots.
    for a in bar_angles:
        ctrl = []
        for k in range(4):
            t = float(k) / 3.0
            rr = cage_r(0.0) * (1.0 - t) + 0.07 * t
            zz = bot_z - 0.17 * sin(t * pi * 0.5) ** 0.9
            ctrl.append(Vector((cx + cos(a) * rr, cy + sin(a) * rr, zz)))
        p.append(tube_mesh(ctrl, [0.017, 0.015, 0.014, 0.016], 5, IRON_C, "BarraFons", True))
    p.append(torus(0.072, 0.022, (cx, cy, bot_z - 0.175), (0, 0, 0), IRON_C, 14, 6, "AnellaFons"))
    for a in (0.0, pi * 0.5, pi * 0.25, pi * 0.75):
        d = Vector((cos(a), sin(a), 0.0))
        c = Vector((cx, cy, bot_z))
        p.append(rod(c - d * 0.355, c + d * 0.355, 0.014, IRON_C, 6, 0.0, "Graella"))
    # Porta: marc corbat, barrots, frontisses i cadenat.
    door_a0, door_a1 = radians(-117), radians(-63)
    for zz in (bot_z + 0.14, bot_z + 0.66, top_z - 0.17):
        t = (zz - bot_z) / (top_z - bot_z)
        ee = 0.036
        pts = []
        for k in range(8):
            a = door_a0 + (door_a1 - door_a0) * float(k) / 7.0
            pts.append(cage_pt(a, t, ee))
        p.append(tube_mesh(pts, 0.018, 6, IRON_C, "MarcPorta", True))
    for a in (radians(-116), radians(-104), radians(-90), radians(-76), radians(-64)):
        t = 0.5
        pts = []
        for k in range(3):
            tt = (bot_z + 0.14 - bot_z) / (top_z - bot_z) + k * 0.5 * ((top_z - 0.17) - (bot_z + 0.14)) / (top_z - bot_z)
            pts.append(cage_pt(a, tt, 0.036 if a not in (radians(-116), radians(-64)) else 0.030))
        p.append(tube_mesh(pts, 0.016, 5, IRON_C, "BarraPorta", True))
    # Frontisses al costat esquerre de la porta.
    for hz in (bot_z + 0.26, top_z - 0.30):
        t = (hz - bot_z) / (top_z - bot_z)
        base = cage_pt(radians(-116), t, 0.048)
        p.append(rod(base + Vector((0, 0, -0.075)), base + Vector((0, 0, 0.075)),
                     0.023, RUST, 7, 0.0, "Frontissa"))
        p.append(torus(0.034, 0.012, base + Vector((-0.03, -0.01, 0.0)),
                       (radians(90), 0, radians(-20)), IRON_C, 10, 5, "FrontissaAnella"))
    # Cadenat i balda al costat dret.
    t_lock = (1.40 - bot_z) / (top_z - bot_z)
    lock_p = cage_pt(radians(-68), t_lock, 0.075)
    p.append(box((0.075, 0.042, 0.095), lock_p, (0, 0, radians(-68 + 90)), RUST, 0.012, 2, 35.0, "Cadenat"))
    p.append(torus(0.030, 0.009, lock_p + Vector((0, 0, 0.058)), (radians(90), 0, radians(22)),
                   STEEL, 10, 5, "ArcCadenat"))
    p.append(rod(lock_p + Vector((-0.08, 0.02, -0.01)), lock_p + Vector((0.07, -0.02, -0.01)),
                 0.014, IRON_C, 6, 0.0, "Balda"))
    # Cadena gruixuda des del bra? fins a l'anella del cim.
    hanging_chain(p, cx, cy, 3.255, dome_top + 0.085, IRON_C, 0.030)
    # --- Esquelet hum? dins la g?bia, encongit i amb ceps als canells.
    sxh = cx - 0.015
    syh = cy + 0.005
    # Crani org?nic (el mateix que la resta del kit) mirant a baix.
    skull(p, (sxh - 0.005, syh - 0.015, 1.705), 0.80, False, False, seed=6,
          pitch=11.0, yaw=-4.0)
    # V?rtebres cervicals i columna corbada.
    for k in range(2):
        p.append(ellipsoid((sxh, syh + 0.02 + 0.006 * k, 1.53 - 0.026 * k),
                           (0.023, 0.022, 0.016), BONE, segs=8, rings=5, name="V?rtebra"))
    spine_pts = []
    for k in range(9):
        t = float(k) / 8.0
        z = 1.49 - 0.46 * t
        y = syh + 0.028 + 0.050 * sin(pi * t) - 0.008 * sin(t * tau)
        x = sxh + 0.010 * sin(t * pi * 1.4)
        spine_pts.append(Vector((x, y, z)))
        p.append(ellipsoid((x, y, z), (0.024, 0.029, 0.016), BONE,
                           segs=8, rings=5, name="V?rtebra"))
        p.append(tube_mesh([Vector((x, y + 0.018, z)),
                            Vector((x, y + 0.052, z - 0.008)),
                            Vector((x, y + 0.070, z - 0.028))],
                           [0.011, 0.008, 0.005], 5, BONE, "Ap?fisi", True))
    # Costelles corbades (sis parells) i est?rnum.
    rib_z = [1.462, 1.425, 1.385, 1.345, 1.305, 1.268]
    for k, rz in enumerate(rib_z):
        frac = float(k) / 5.0
        wx = 0.145 * (0.80 + 0.22 * sin(pi * (frac * 0.88 + 0.12)))
        for sx in (-1.0, 1.0):
            ctrl = [
                Vector((sxh + sx * 0.016, syh + 0.050, rz + 0.008)),
                Vector((sxh + sx * wx * 0.66, syh + 0.066, rz + 0.010)),
                Vector((sxh + sx * wx, syh + 0.016, rz)),
                Vector((sxh + sx * wx * 0.94, syh - 0.056, rz - 0.010)),
                Vector((sxh + sx * wx * 0.62, syh - 0.108, rz - 0.024)),
                Vector((sxh + sx * 0.018, syh - 0.128, rz - 0.032)),
            ]
            pts = sample_path(ctrl, 2)
            p.append(tube_mesh(pts, [0.0115, 0.011, 0.0105, 0.010, 0.0095,
                                     0.009, 0.0085, 0.008, 0.0075, 0.007, 0.0065],
                               5, BONE, "Costella", True))
    p.append(ellipsoid((sxh, syh - 0.132, 1.385), (0.020, 0.012, 0.092), BONE,
                       segs=10, rings=6, name="Est?rnum"))
    p.append(ellipsoid((sxh, syh - 0.126, 1.472), (0.028, 0.015, 0.026), BONE,
                       segs=10, rings=6, name="Manubri"))
    # Clav?cules i esc?pules.
    for sx in (-1.0, 1.0):
        cl = sample_path([
            Vector((sxh + sx * 0.022, syh - 0.122, 1.474)),
            Vector((sxh + sx * 0.085, syh - 0.058, 1.492)),
            Vector((sxh + sx * 0.132, syh + 0.012, 1.486)),
        ], 3)
        p.append(tube_mesh(cl, [0.011, 0.010, 0.009, 0.009, 0.010, 0.011, 0.013],
                           5, BONE, "Clav?cula", True))
        p.append(ellipsoid((sxh + sx * 0.108, syh + 0.068, 1.425),
                           (0.036, 0.014, 0.062), BONE,
                           rot=(radians(-8), radians(sx * 10), radians(-sx * 14)),
                           segs=9, rings=6, name="Esc?pula"))
    # Pelvis: sacre, ales il?aques i arc p?bic.
    p.append(ellipsoid((sxh + 0.004, syh + 0.040, 1.035), (0.040, 0.026, 0.050),
                       BONE, segs=10, rings=6, name="Sacre"))
    for sx in (-1.0, 1.0):
        p.append(ellipsoid((sxh + sx * 0.075, syh + 0.020, 1.020),
                           (0.045, 0.021, 0.060), BONE,
                           rot=(radians(6), radians(sx * 14), radians(sx * 16)),
                           segs=10, rings=6, name="Il?ac"))
        pub = sample_path([
            Vector((sxh + sx * 0.070, syh + 0.002, 0.992)),
            Vector((sxh + sx * 0.052, syh - 0.032, 0.960)),
            Vector((sxh + sx * 0.010, syh - 0.048, 0.952)),
        ], 3)
        p.append(tube_mesh(pub, 0.011, 5, BONE, "Pubis", True))
    # Bra?os, mans i ceps de ferro.
    for sx in (-1.0, 1.0):
        shoulder = Vector((sxh + sx * 0.136, syh + 0.014, 1.480))
        elbow = Vector((sxh + sx * 0.172, syh - 0.045, 1.215))
        wrist = Vector((sxh + sx * 0.142, syh - 0.102, 0.985))
        p.append(ellipsoid(shoulder, (0.026, 0.024, 0.024), BONE,
                           segs=8, rings=5, name="Espatlla"))
        long_bone(p, shoulder, elbow, 0.0135, BONE, name="H?mer")
        long_bone(p, elbow + Vector((sx * 0.010, -0.008, 0.0)), wrist,
                  0.0095, BONE, name="Radi")
        long_bone(p, elbow + Vector((-sx * 0.010, 0.010, 0.0)),
                  wrist + Vector((-sx * 0.012, 0.012, 0.0)), 0.0075, BONE, name="C?bit")
        p.append(ellipsoid(elbow, (0.021, 0.020, 0.022), BONE,
                           segs=7, rings=5, name="Colze"))
        p.append(torus(0.033, 0.012, wrist + Vector((0, 0, 0.025)), (0, 0, 0),
                       IRON_C, 12, 5, "CepM?"))
        palm = wrist + Vector((0, -0.006, -0.052))
        p.append(ellipsoid(palm, (0.031, 0.019, 0.043), BONE,
                           rot=(radians(8), 0, 0), segs=8, rings=5, name="M?"))
        for f in range(4):
            fx = (f - 1.5) * 0.014
            top = palm + Vector((sx * fx, -0.004 - 0.002 * f, -0.030))
            mid = top + Vector((sx * fx * 0.25, -0.012, -0.034))
            tip = mid + Vector((sx * fx * 0.3, -0.020 - 0.003 * (f % 2), -0.030))
            p.append(tube_mesh([top, mid, tip], [0.0062, 0.0052, 0.0042],
                               4, BONE, "Dit", True))
    # Cames encongides, bessons i peus.
    for sx in (-1.0, 1.0):
        hip = Vector((sxh + sx * 0.068, syh + 0.012, 0.995))
        knee = Vector((sxh + sx * 0.088, syh - 0.105, 0.845))
        ankle = Vector((sxh + sx * 0.080, syh - 0.028, 0.750))
        p.append(ellipsoid(hip, (0.027, 0.025, 0.026), BONE,
                           segs=8, rings=5, name="Maluc"))
        long_bone(p, hip, knee, 0.0155, BONE, name="F?mur")
        long_bone(p, knee, ankle, 0.0110, BONE, name="T?bia")
        long_bone(p, knee + Vector((sx * 0.015, 0.010, 0.0)),
                  ankle + Vector((sx * 0.016, 0.012, 0.008)), 0.0065, BONE, name="Peron?")
        p.append(ellipsoid(knee, (0.023, 0.022, 0.022), BONE,
                           segs=7, rings=5, name="Genoll"))
        foot = Vector((sxh + sx * 0.078, syh - 0.060, 0.744))
        p.append(ellipsoid(foot, (0.026, 0.052, 0.016), BONE,
                           rot=(radians(-8), 0, radians(sx * 8)), segs=8, rings=5,
                           name="Peu"))
        for f in range(3):
            fxx = (f - 1.0) * 0.016
            p.append(tube_mesh([
                Vector((foot.x + fxx, foot.y - 0.040, 0.744)),
                Vector((foot.x + fxx * 1.1, foot.y - 0.070, 0.742)),
                Vector((foot.x + fxx * 1.2, foot.y - 0.092, 0.740)),
            ], [0.0075, 0.0062, 0.0050], 4, BONE, "DitPeu", True))
    # Teles penjades de corda, fora de la g?bia i de la forca.
    add_rag(p, "y", -0.74, 2.88, 0.42, 0.95, CLOTH, 122, name="DrapForca")
    add_rag(p, "y", 0.72, 1.15, 0.36, 0.58, CLOTH_D, 121, name="DrapGabia")
    # Calavera i os a terra, a la base.
    skull(p, (-0.25, -0.46, 0.195), 0.82, False, False, seed=7, yaw=18.0)
    bone(p, (0.10, -0.52, 0.055), (0.80, -0.40, 0.075), 0.03)
    return finish_ground(p, "CV_HangingCage")


def cv_scrap_pile():
    rng = random.Random(219)
    p = []
    # Pneumàtics tombats i planxes ondulades.
    p.append(torus(0.47, 0.15, (-0.35, 0.15, 0.17), (radians(8), radians(6), 0), RUBBER, 16, 7, "Pneumatic"))
    p.append(torus(0.45, 0.145, (-0.42, 0.1, 0.47), (radians(-10), radians(12), 0), RUBBER, 16, 7, "Pneumatic"))
    p.append(torus(0.44, 0.14, (0.45, 0.25, 0.62), (radians(48), radians(10), radians(20)), RUBBER, 16, 7, "Pneumatic"))
    p.append(sheet(1.7, 1.05, (0.25, 0.05, 0.7), (radians(-52), radians(8), radians(18)), CORR, 0, "Planxa"))
    p.append(sheet(1.0, 0.8, (-0.1, 0.25, 0.95), (radians(-34), radians(-16), radians(-34)), RUST, 0, "Planxa2"))
    p.append(box((1.25, 0.22, 0.2), (0.25, -0.5, 0.28), (radians(12), radians(-8), radians(28)), STEEL, 0.03, 2, 30.0, "Para-xocs"))
    p.append(box((0.65, 0.48, 0.42), (0.82, -0.15, 0.36), (radians(8), 0, radians(-18)), "MAT_ConcreteRaw", 0.035, 2, 30.0, "Bloc"))
    for i in range(5):
        a = rng.uniform(0, tau)
        base = Vector((cos(a) * 0.55, sin(a) * 0.45, 0.25))
        p.append(spike(base, base + Vector((cos(a) * 0.45, sin(a) * 0.38, 0.9 + 0.25 * float(i % 2))),
                       0.045, RUST, 6))
    skull(p, (-0.42, -0.50, 0.215), 0.95, False, False, seed=18, yaw=-12.0)
    skull(p, (0.62, -0.52, 0.20), 0.82, False, False, seed=19, yaw=16.0)
    bone(p, (-0.95, -0.45, 0.06), (-0.35, -0.80, 0.08), 0.033)
    hanging_chain(p, 0.88, 0.05, 1.15, 0.75, IRON_C, 0.022)
    # Rodes i xapa d'emblema.
    p.append(torus(0.26, 0.055, (-0.92, -0.05, 0.82), (radians(82), 0, radians(22)), "MAT_BrassAged", 14, 6, "Volant"))
    p.append(sheet(0.55, 0.55, (0.02, -0.575, 0.62), (radians(-18), 0, radians(-8)), CORR,
                   name="Escut", pitch=0.075, amp=0.010, seed=6))
    v_emblem(p, (0.02, -0.655, 0.62), 0.34, 0.38, RED, 0.05, 0.04, 0.0)
    add_rag(p, "y", 0.92, 1.08, 0.45, 0.60, CLOTH, 131, name="DrapFerralla")
    return finish_ground(p, "CV_ScrapPile")


# ===========================================================================
#  Registre i execucio
# ===========================================================================
BUILDERS = [
    ("CV_Watchtower", cv_watchtower),
    ("CV_PalisadeWall", cv_palisade_wall),
    ("CV_PalisadePost", cv_palisade_post),
    ("CV_BarbedFence", cv_barbed_fence),
    ("CV_BarbedCoil", cv_barbed_coil),
    ("CV_ScrapBarrier", cv_scrap_barrier),
    ("CV_TorchPost", cv_torch_post),
    ("CV_SkullPike", cv_skull_pike),
    ("CV_Tent", cv_tent),
    ("CV_DrugShack", cv_drug_shack),
    ("CV_DrugStill", cv_drug_still),
    ("CV_DrugTable", cv_drug_table),
    ("CV_DrugScatter", cv_drug_scatter),
    ("CV_DrugCrate", cv_drug_crate),
    ("CV_FirePit", cv_fire_pit),
    ("CV_TrophyRack", cv_trophy_rack),
    ("CV_PitRing", cv_pit_ring),
    ("CV_HangingCage", cv_hanging_cage),
    ("CV_ScrapPile", cv_scrap_pile),
]


def run(restart=True, only=None):
    if restart:
        L.new_scene()
    else:
        L.ensure_collection()
    objs = []
    for name, fn in BUILDERS:
        if only and name not in only:
            continue
        print("=== BUILD", name)
        objs.append(fn())
    return objs
