"""Ajudants de geometria procedural per al kit de la casa ranchera.

Reutilitza `mansion_builder_lib` (exportació, màscares de vèrtex, bisells,
torns, barres) i `brutalist_asset_lib` (cilindres entre punts), i hi afegeix
primitives orgàniques: fulles corbades, fulles embolcallades (cols, enciams),
fruites amb costelles o lòbuls (tomàquet, poma, carbassa, pebrot) i làmines
amb gruix. Els materials `MAT_*` es resolen a Godot amb
`RanchMaterialLibrary` / `HeroMaterialLibrary`.
"""
import os
import sys
import math
import bmesh
from math import radians, sin, cos, pi, tau
from mathutils import Vector, Quaternion, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
MODELS_ROOT = os.path.normpath(os.path.join(HERE, ".."))
if os.path.join(MODELS_ROOT, "mansion_hero_source") not in sys.path:
    sys.path.insert(0, os.path.join(MODELS_ROOT, "mansion_hero_source"))
if os.path.join(MODELS_ROOT, "brutalist_source_common") not in sys.path:
    sys.path.insert(0, os.path.join(MODELS_ROOT, "brutalist_source_common"))
import mansion_builder_lib as L
import brutalist_asset_lib as B

RANCH_ROOT = os.path.join(MODELS_ROOT, "ranch_austere")
os.makedirs(RANCH_ROOT, exist_ok=True)
L.ROOT = RANCH_ROOT

# Noms de materials compartits entre el generador i Godot.
PLASTER = "MAT_RanchPlaster"
ROOF = "MAT_RanchRoofTile"
SOIL = "MAT_RanchSoil"
HAY = "MAT_RanchHay"
LEAF = "MAT_RanchCropLeaf"
LEAF_L = "MAT_RanchCropLeafLight"
FRUIT = "MAT_RanchCropFruit"
CORN = "MAT_RanchCropCorn"
WHEAT = "MAT_RanchCropWheat"
WATER = "MAT_RanchWater"
AWNING = "MAT_RanchAwning"
PUMP = "MAT_RanchPump"
# Fruites i verdures
P_TOMATO = "MAT_ProduceTomato"
P_APPLE = "MAT_ProduceApple"
P_MELON = "MAT_ProduceMelon"
P_MELON_STRIPE = "MAT_ProduceMelonStripe"
P_CARROT = "MAT_ProduceCarrot"
P_PEPPER = "MAT_ProducePepper"
P_CABBAGE = "MAT_ProduceCabbage"
P_LETTUCE = "MAT_ProduceLettuce"
P_CORN = "MAT_ProduceCorn"
P_HUSK = "MAT_ProduceCornHusk"
P_CHEESE = "MAT_ProduceCheese"
# Compartits amb HeroMaterialLibrary.
WOOD = "MAT_WoodWarm"
WOOD_B = "MAT_CampWood"
WOOD_D = "MAT_CampWoodDark"
CORR = "MAT_ScrapCorrugated"
SHEET_FADED = "MAT_RanchSheetFaded"
TARP = "MAT_RanchTarp"
RUST = "MAT_Rust"
STEEL = "MAT_Steel"
IRON = "MAT_Iron"
CONC = "MAT_ConcreteRaw"
CONC_D = "MAT_ConcreteDark"
BRICK = "MAT_BrickRaw"
GLASS = "MAT_GlassWindow"
GLASS_D = "MAT_GlassDirty"
CREAM = "MAT_PaintedCream"
ROPE = "MAT_MooringRope"
LINEN = "MAT_Linen"
CLOTH_D = "MAT_CampClothDark"
DARK = "MAT_CampDark"
LAMP = "MAT_GlassFrosted"


def setup_materials():
    """Colors de previsualització a Blender (Godot els substitueix per PBR)."""
    L.MATERIALS.update({
        "MAT_RanchPlaster": ((0.72, 0.65, 0.52, 1.0), 0.86, 0.0),
        "MAT_RanchRoofTile": ((0.40, 0.18, 0.10, 1.0), 0.90, 0.0),
        "MAT_RanchSoil": ((0.16, 0.11, 0.07, 1.0), 0.96, 0.0),
        "MAT_RanchHay": ((0.58, 0.47, 0.20, 1.0), 0.96, 0.0),
        "MAT_RanchCropLeaf": ((0.13, 0.31, 0.10, 1.0), 0.68, 0.0),
        "MAT_RanchCropLeafLight": ((0.34, 0.50, 0.20, 1.0), 0.74, 0.0),
        "MAT_RanchCropFruit": ((0.66, 0.12, 0.07, 1.0), 0.32, 0.0),
        "MAT_RanchCropCorn": ((0.74, 0.56, 0.16, 1.0), 0.58, 0.0),
        "MAT_RanchCropWheat": ((0.61, 0.49, 0.22, 1.0), 0.90, 0.0),
        "MAT_RanchWater": ((0.09, 0.16, 0.14, 1.0), 0.16, 0.05),
        "MAT_RanchAwning": ((0.56, 0.48, 0.32, 1.0), 0.96, 0.0),
        "MAT_RanchPump": ((0.29, 0.28, 0.25, 1.0), 0.68, 0.55),
        "MAT_ProduceTomato": ((0.68, 0.11, 0.06, 1.0), 0.28, 0.0),
        "MAT_ProduceApple": ((0.70, 0.16, 0.08, 1.0), 0.30, 0.0),
        "MAT_ProduceMelon": ((0.56, 0.60, 0.25, 1.0), 0.62, 0.0),
        "MAT_ProduceMelonStripe": ((0.10, 0.28, 0.08, 1.0), 0.66, 0.0),
        "MAT_ProduceCarrot": ((0.78, 0.33, 0.07, 1.0), 0.58, 0.0),
        "MAT_ProducePepper": ((0.10, 0.40, 0.09, 1.0), 0.28, 0.0),
        "MAT_ProduceCabbage": ((0.55, 0.67, 0.36, 1.0), 0.82, 0.0),
        "MAT_ProduceLettuce": ((0.32, 0.52, 0.18, 1.0), 0.74, 0.0),
        "MAT_ProduceCorn": ((0.82, 0.63, 0.13, 1.0), 0.48, 0.0),
        "MAT_ProduceCornHusk": ((0.46, 0.52, 0.22, 1.0), 0.80, 0.0),
        "MAT_ProduceCheese": ((0.76, 0.59, 0.28, 1.0), 0.62, 0.0),
        "MAT_WoodWarm": ((0.52, 0.35, 0.19, 1.0), 0.58, 0.0),
        "MAT_CampWood": ((0.38, 0.27, 0.17, 1.0), 0.86, 0.0),
        "MAT_CampWoodDark": ((0.17, 0.12, 0.08, 1.0), 0.88, 0.0),
        "MAT_ScrapCorrugated": ((0.29, 0.23, 0.17, 1.0), 0.70, 0.5),
        "MAT_RanchSheetFaded": ((0.36, 0.41, 0.40, 1.0), 0.64, 0.55),
        "MAT_RanchTarp": ((0.17, 0.32, 0.34, 1.0), 0.82, 0.0),
        "MAT_Rust": ((0.30, 0.14, 0.07, 1.0), 0.78, 0.35),
        "MAT_Steel": ((0.30, 0.33, 0.36, 1.0), 0.36, 0.95),
        "MAT_Iron": ((0.06, 0.065, 0.07, 1.0), 0.56, 0.85),
        "MAT_ConcreteRaw": ((0.35, 0.34, 0.31, 1.0), 0.90, 0.0),
        "MAT_ConcreteDark": ((0.14, 0.14, 0.135, 1.0), 0.92, 0.0),
        "MAT_BrickRaw": ((0.44, 0.23, 0.15, 1.0), 0.92, 0.0),
        "MAT_GlassWindow": ((0.05, 0.075, 0.08, 1.0), 0.12, 0.4),
        "MAT_GlassDirty": ((0.12, 0.18, 0.16, 1.0), 0.12, 0.25),
        "MAT_PaintedCream": ((0.76, 0.70, 0.57, 1.0), 0.55, 0.1),
        "MAT_MooringRope": ((0.38, 0.31, 0.20, 1.0), 0.95, 0.0),
        "MAT_Linen": ((0.74, 0.67, 0.55, 1.0), 0.92, 0.0),
        "MAT_CampClothDark": ((0.23, 0.075, 0.065, 1.0), 0.93, 0.0),
        "MAT_CampDark": ((0.025, 0.023, 0.02, 1.0), 0.90, 0.0),
        "MAT_GlassFrosted": ((0.78, 0.66, 0.46, 1.0), 0.38, 0.0),
    })


# ===========================================================================
#  Ajudants bàsics
# ===========================================================================

def beam(p0, p1, w=0.1, d=0.1, mat=WOOD, bevel=0.01, name="Beam"):
    return L.bar3(p0, p1, w, d, mat, bevel, name)


def rod(p0, p1, r=0.03, mat=IRON, segs=8, name="Rod", bevel=0.0):
    return B.cyl_between(p0, p1, r, mat, segs, bevel, name)


def plank(size, loc, mat=WOOD_B, rot=(0.0, 0.0, 0.0), bevel=0.012, name="Plank"):
    return L.box(size, loc, rot, mat, bevel, 2 if bevel > 0.02 else 1, 32.0, name)


def rbox(size, loc=(0.0, 0.0, 0.0), a=WOOD, b=(0.0, 0.0, 0.0), bevel=0.02,
         name="RBox"):
    """Caixa bisellada; accepta (loc, material[, rot]) o (loc, rot, material)."""
    mat = WOOD
    rot = (0.0, 0.0, 0.0)
    for v in (a, b):
        if isinstance(v, str):
            mat = v
        elif isinstance(v, (tuple, list, Vector)):
            if len(v) == 3:
                rot = v
    return L.box(size, loc, rot, mat, bevel, 2, 35.0, name)


def finish_ground(parts, name, center_xy=True):
    """Uneix, recolza la base a Z=0, centra X/Y (opcional), calcula màscares i exporta."""
    obj = L.join(parts, name)
    zs = [v.co.z for v in obj.data.vertices]
    if zs:
        min_z = min(zs)
        if abs(min_z) > 1e-5:
            obj.data.transform(Matrix.Translation((0.0, 0.0, -min_z)))
            obj.data.update()
    xs = [v.co.x for v in obj.data.vertices]
    ys = [v.co.y for v in obj.data.vertices]
    if center_xy and xs and ys:
        cx = (min(xs) + max(xs)) * 0.5
        cy = (min(ys) + max(ys)) * 0.5
        if abs(cx) > 0.02 or abs(cy) > 0.02:
            obj.data.transform(Matrix.Translation((-cx, -cy, 0.0)))
            obj.data.update()
    for c in list(obj.users_collection):
        c.objects.unlink(obj)
    L.ensure_collection().objects.link(obj)
    L.export_asset(obj, name)
    return obj


def finish_at_origin(parts, name):
    """Exporta la peça tal com s'ha construït (origen al centre de gir)."""
    obj = L.join(parts, name)
    for c in list(obj.users_collection):
        c.objects.unlink(obj)
    L.ensure_collection().objects.link(obj)
    L.export_asset(obj, name)
    return obj


def finish_centered(parts, name):
    """Uneix i centra la peça en tots tres eixos (per a peces que giren)."""
    obj = L.join(parts, name)
    xs = [v.co.x for v in obj.data.vertices]
    ys = [v.co.y for v in obj.data.vertices]
    zs = [v.co.z for v in obj.data.vertices]
    if xs and ys and zs:
        cx = (min(xs) + max(xs)) * 0.5
        cy = (min(ys) + max(ys)) * 0.5
        cz = (min(zs) + max(zs)) * 0.5
        obj.data.transform(Matrix.Translation((-cx, -cy, -cz)))
        obj.data.update()
    for c in list(obj.users_collection):
        c.objects.unlink(obj)
    L.ensure_collection().objects.link(obj)
    L.export_asset(obj, name)
    return obj


# ===========================================================================
#  Malla orgànica: làmines, fulles i torns lobulats
# ===========================================================================

def make_mesh(parts, name, verts, faces, mat_name, solidify=0.0,
              shade_angle=65.0, smooth=True):
    me = bpy_mesh(name, verts, faces)
    obj = bpy_object(name, me)
    if smooth:
        for p in me.polygons:
            p.use_smooth = True
    L._assign(obj, mat_name)
    L._link_to_export(obj)
    if solidify > 0.0:
        md = obj.modifiers.new("Gruix", "SOLIDIFY")
        md.thickness = solidify
        md.offset = 0.0
        L._apply_mods(obj)
        L._shade(obj, shade_angle)
    parts.append(obj)
    return obj


def bpy_mesh(name, verts, faces):
    import bpy
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    return me


def bpy_object(name, me):
    import bpy
    obj = bpy.data.objects.new(name, me)
    L.ensure_collection().objects.link(obj)
    return obj


def curved_leaf(parts, base, direction, length, width, mat=LEAF, bend=0.22,
                droop=0.18, roll=0.0, segs=5, ridge=0.32, thickness=0.006,
                twist=0.0, name="Leaf"):
    """Fulla corbada en 3 columnes (vora esquerra, nervi, vora dreta)."""
    verts = []
    faces = []
    for i in range(segs + 1):
        t = float(i) / float(segs)
        x = length * t
        prof = (max(0.0, sin(pi * min(1.0, max(0.0, t)))) ** 0.58)
        prof *= (0.55 + 0.45 * (1.0 - t))
        w = max(0.0015, width * prof)
        zc = bend * sin(pi * t) - droop * t * t
        tw = twist * t
        for c in (-1.0, 0.0, 1.0):
            y = c * w * 0.5
            z = zc + (ridge * w * 0.5 if c == 0.0 else -ridge * w * 0.5)
            # torsió suau al llarg de l'eix
            yy = y * cos(tw) - (z - zc) * sin(tw)
            zz = y * sin(tw) + (z - zc) * cos(tw) + zc
            verts.append((x, yy, zz))
    for i in range(segs):
        a = i * 3
        b = (i + 1) * 3
        faces.append((a, b, b + 1, a + 1))
        faces.append((a + 1, b + 1, b + 2, a + 2))
    obj = make_mesh(parts, name, verts, faces, mat, solidify=thickness)
    d = Vector(direction)
    if d.length < 1e-6:
        d = Vector((1.0, 0.0, 0.0))
    d.normalize()
    q = d.to_track_quat("X", "Z")
    if abs(roll) > 1e-6:
        q = q @ Quaternion((1.0, 0.0, 0.0), roll)
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = q
    obj.location = Vector(base)
    return obj


def wrapped_leaf(parts, center, radius, theta0, theta1, a0, span, mat=LEAF_L,
                 flare=0.0, curl=0.0, ruffle=0.0, wave=3.0, phase=0.0,
                 thickness=0.008, segs_u=8, segs_v=5, squash=(1.0, 1.0, 1.0),
                 name="WrappedLeaf"):
    """Patch esfèric de fulla que embolcalla un cap de col o enciam.

    theta0/theta1 en radians (polar des de +Z): theta0 > theta1.
    """
    cx, cy, cz = center
    sx, sy, sz = squash
    verts = []
    faces = []
    cols = segs_u + 1
    for iv in range(segs_v + 1):
        v = float(iv) / float(segs_v)
        theta = theta0 + (theta1 - theta0) * v
        rv = radius * (1.0 + flare * v * v)
        for iu in range(segs_u + 1):
            u = float(iu) / float(segs_u)
            a = a0 + span * (u - 0.5)
            wave_r = 0.0
            if ruffle > 0.0:
                wave_r = ruffle * sin(u * pi * wave * 2.0 + phase + v * 1.7) * (v ** 1.4)
            r = rv * (1.0 + wave_r)
            # el marge superior ondula una mica (cols arrissades)
            th = theta - curl * sin(u * pi * wave + phase) * (v ** 1.6)
            x = r * sin(th) * cos(a) * sx
            y = r * sin(th) * sin(a) * sy
            z = r * cos(th) * sz
            verts.append((cx + x, cy + y, cz + z))
    for iv in range(segs_v):
        for iu in range(segs_u):
            a = iv * cols + iu
            b = a + cols
            faces.append((a, a + 1, b + 1, b))
    obj = make_mesh(parts, name, verts, faces, mat, solidify=thickness)
    return obj


def lathe_lobed(parts, profile, mat, segs=20, lobes=0, lobe_depth=0.0,
                top_center_z=None, bottom_center_z=None, center=(0.0, 0.0, 0.0),
                phase=0.0, rib_wobble=0.0, name="Lobed", smooth=True):
    """Sòlid de revolució amb lòbuls/costelles radials i taps centrals."""
    cx, cy, cz = center
    if len(profile) < 2:
        raise ValueError("lathe_lobed necessita 2+ punts de perfil")
    verts = []
    rings = []
    for (r, z) in profile:
        ring = []
        for i in range(segs):
            a = tau * float(i) / float(segs)
            mod = 1.0
            if lobes > 0:
                mod += lobe_depth * cos(lobes * a + phase)
            if rib_wobble > 0.0:
                mod += rib_wobble * sin(3.0 * a + 1.7)
            rr = max(1e-4, r * mod)
            ring.append(len(verts))
            verts.append((cx + rr * cos(a), cy + rr * sin(a), cz + z))
        rings.append(ring)
    faces = []
    for j in range(len(rings) - 1):
        for i in range(segs):
            faces.append((rings[j][i], rings[j][(i + 1) % segs],
                          rings[j + 1][(i + 1) % segs], rings[j + 1][i]))
    zb = bottom_center_z if bottom_center_z is not None else profile[0][1]
    zt = top_center_z if top_center_z is not None else profile[-1][1]
    cb = len(verts)
    verts.append((cx, cy, cz + zb))
    for i in range(segs):
        faces.append((cb, rings[0][(i + 1) % segs], rings[0][i]))
    ct = len(verts)
    verts.append((cx, cy, cz + zt))
    for i in range(segs):
        faces.append((ct, rings[-1][i], rings[-1][(i + 1) % segs]))
    return make_mesh(parts, name, verts, faces, mat, smooth=smooth)


def lathe_striped(parts, profile, mats, stripe_fn, segs=48, lobes=0,
                  lobe_depth=0.0, top_center_z=None, bottom_center_z=None,
                  center=(0.0, 0.0, 0.0), phase=0.0, wobble=0.0,
                  name="Striped"):
    """Sòlid de revolució amb dos o més materials triats per cara.

    `stripe_fn(a_mid, t_mid)` retorna l'índex de material (0..len(mats)-1)
    per a cada quadrat; els taps usen el material 0.
    """
    cx, cy, cz = center
    if len(profile) < 2 or len(mats) < 1:
        raise ValueError("lathe_striped necessita perfil i materials")
    verts = []
    rings = []
    for (r, z) in profile:
        ring = []
        for i in range(segs):
            a = tau * float(i) / float(segs)
            mod = 1.0
            if lobes > 0:
                mod += lobe_depth * cos(lobes * a + phase)
            if wobble > 0.0:
                mod += wobble * sin(3.0 * a + 1.7)
            rr = max(1e-4, r * mod)
            ring.append(len(verts))
            verts.append((cx + rr * cos(a), cy + rr * sin(a), cz + z))
        rings.append(ring)
    faces = []
    face_mats = []
    n_rings = len(rings)
    for j in range(n_rings - 1):
        t_mid = (float(j) + 0.5) / float(n_rings - 1)
        for i in range(segs):
            a_mid = tau * (float(i) + 0.5) / float(segs)
            faces.append((rings[j][i], rings[j][(i + 1) % segs],
                          rings[j + 1][(i + 1) % segs], rings[j + 1][i]))
            face_mats.append(int(stripe_fn(a_mid, t_mid)) % len(mats))
    zb = bottom_center_z if bottom_center_z is not None else profile[0][1]
    zt = top_center_z if top_center_z is not None else profile[-1][1]
    cb = len(verts)
    verts.append((cx, cy, cz + zb))
    for i in range(segs):
        faces.append((cb, rings[0][(i + 1) % segs], rings[0][i]))
        face_mats.append(0)
    ct = len(verts)
    verts.append((cx, cy, cz + zt))
    for i in range(segs):
        faces.append((ct, rings[-1][i], rings[-1][(i + 1) % segs]))
        face_mats.append(0)
    obj = make_mesh(parts, name, verts, faces, mats[0], smooth=True)
    for m in mats[1:]:
        obj.data.materials.append(L.mat(m))
    for poly, mi in zip(obj.data.polygons, face_mats):
        poly.material_index = mi
    return obj


def curved_tube(parts, points, radii, mat, segs=8, name="Tube", cap=True):
    """Tub seguint una polilínia de punts amb radi per punt."""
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
        # manté la continuïtat de la secció
        if prev_u is not None and u.dot(prev_u) < 0.0:
            u = -u
            v = -v
        prev_u = u
        r = radii[i] if isinstance(radii, (list, tuple)) else radii
        ring = []
        for k in range(segs):
            a = tau * float(k) / float(segs)
            q = p + u * cos(a) * r + v * sin(a) * r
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
    return make_mesh(parts, name, verts, faces, mat)


def cloth_grid(parts, cols, rows, func, mat, thickness=0.012, name="Cloth"):
    """Malla de tela a partir de `func(u, v) -> (x, y, z)`."""
    verts = []
    faces = []
    for j in range(rows + 1):
        v = float(j) / float(rows)
        for i in range(cols + 1):
            u = float(i) / float(cols)
            verts.append(tuple(func(u, v)))
    k = cols + 1
    for j in range(rows):
        for i in range(cols):
            a = j * k + i
            faces.append((a, a + 1, a + k + 1, a + k))
    return make_mesh(parts, name, verts, faces, mat, solidify=thickness)


def stone_cluster(parts, center, count, radius, spread, mat=CONC, seed=0,
                  size=(0.12, 0.24), name="Stone"):
    import random
    rng = random.Random(seed)
    cx, cy, cz = center
    for _ in range(count):
        a = rng.uniform(0.0, tau)
        d = rng.uniform(0.0, spread)
        sx = rng.uniform(size[0], size[1])
        sy = rng.uniform(size[0], size[1])
        sz = rng.uniform(size[0] * 0.55, size[1] * 0.6)
        parts.append(L.sphere(1.0, (cx + cos(a) * d, cy + sin(a) * d,
                                    cz + sz * 0.45), mat,
                              scale=(sx, sy, sz),
                              segments=8, rings=5, name=name))
