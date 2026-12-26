"""Genera els assets HERO de la Fase C amb Blender (script procedimental).

Ús:
  blender -b --factory-startup --python build_hero_extras.py -- [grup]

Grups: armes, terminal, llar, tela, variants, all (per defecte).
Sortides:
  - assets/models/hero_extra/*.glb  (armes cos a mà, terminal hero, llar,
    teles amb plecs, males herbes, papers, cables, panell tort)
  - assets/models/church_brutalist/CH_Pew{Book,Worn,Torn}.glb (variants)
  - assets/models/hospital_brutalist/BH_Crate{Open,Taped,Stack}.glb (variants)

Convencions (com la resta de kits): Blender X = Godot X, Blender Z = Godot Y
(amunt) i Blender -Y = Godot +Z (front). Les armes de foc apunten a Blender +Y
(Godot -Z) i les cos a cos creixen a Blender +Z (Godot +Y), amb l'empunyadura a
l'origen. Les màscares de vèrtex (R aresta, G brutícia, B variació, A AO) i les
normals ponderades les posa `mansion_builder_lib` en fer `finish_asset()`.
"""
import bpy
import bmesh
import os
import sys
import math
import random
from math import radians, sin, cos, pi, tau
from mathutils import Vector

MANSION_SRC = r"F:\FIB\fib\assets\models\mansion_hero_source"
if MANSION_SRC not in sys.path:
    sys.path.insert(0, MANSION_SRC)
import mansion_builder_lib as L
from mansion_builder_lib import (
    box, bar3, lathe, cylinder, torus, sphere, prism_xz, prism_xy,
    frustum, chamfered_frustum, join, finish_asset,
)

L.RESOLVE_COPLANAR_DEFAULT = True

MODELS = r"F:\FIB\fib\assets\models"
HERO_EXTRA = os.path.join(MODELS, "hero_extra")
CHURCH_ROOT = os.path.join(MODELS, "church_brutalist")
HOSPITAL_ROOT = os.path.join(MODELS, "hospital_brutalist")
os.makedirs(HERO_EXTRA, exist_ok=True)

# Materials de previsualització Blender (els materials reals els posa Godot).
L.MATERIALS.update({
    "MAT_Gunmetal": ((0.03, 0.035, 0.04, 1.0), 0.35, 0.9),
    "MAT_TerminalScreen": ((0.06, 0.04, 0.018, 1.0), 0.2, 0.0),
    "MAT_TerminalLamp": ((0.45, 0.04, 0.03, 1.0), 0.3, 0.0),
    "MAT_GreenLight": ((0.2, 0.9, 0.42, 1.0), 0.25, 0.0),
    "MAT_AmberLight": ((0.95, 0.58, 0.2, 1.0), 0.3, 0.0),
    "MAT_BlackPaint": ((0.012, 0.012, 0.012, 1.0), 0.62, 0.0),
    "MAT_Rubber": ((0.01, 0.01, 0.01, 1.0), 0.9, 0.0),
    "MAT_ColdLight": ((0.65, 0.75, 0.72, 1.0), 0.3, 0.0),
    "MAT_ScreenGreen": ((0.04, 0.16, 0.12, 1.0), 0.2, 0.0),
    "MAT_PineNeedles": ((0.08, 0.14, 0.05, 1.0), 0.9, 0.0),
    "MAT_Rust": ((0.19, 0.09, 0.045, 1.0), 0.80, 0.25),
    "MAT_Paper": ((0.62, 0.60, 0.50, 1.0), 0.90, 0.0),
    "MAT_Cardboard": ((0.36, 0.25, 0.15, 1.0), 0.9, 0.0),
    "MAT_Plywood": ((0.34, 0.25, 0.14, 1.0), 0.80, 0.0),
    "MAT_Tarp": ((0.30, 0.36, 0.22, 1.0), 0.75, 0.0),
    "MAT_DuneGrass": ((0.54, 0.47, 0.27, 1.0), 0.92, 0.0),
    "MAT_Curtain": ((0.20, 0.36, 0.31, 1.0), 0.95, 0.0),
    "MAT_StainedSteel": ((0.32, 0.34, 0.33, 1.0), 0.55, 0.8),
    "MAT_YellowPaint": ((0.78, 0.60, 0.16, 1.0), 0.55, 0.0),
    "MAT_ChurchOak": ((0.17, 0.10, 0.055, 1.0), 0.5, 0.0),
    "MAT_ChurchOakWorn": ((0.13, 0.08, 0.045, 1.0), 0.62, 0.0),
    "MAT_ChurchBronze": ((0.45, 0.30, 0.12, 1.0), 0.38, 1.0),
    "MAT_ChurchFabricRed": ((0.30, 0.055, 0.055, 1.0), 0.95, 0.0),
    "MAT_ChurchFabricPurple": ((0.16, 0.06, 0.20, 1.0), 0.95, 0.0),
    "MAT_ChurchLinen": ((0.52, 0.47, 0.38, 1.0), 0.95, 0.0),
    # Portes i banc de fabricació HERO: el material del panell i de la
    # ferramenta els sobreescriu `Door` per instància (`panel_material` i
    # `handle_material`); aquests són els valors de reserva.
    "MAT_DoorPanel": ((0.22, 0.14, 0.08, 1.0), 0.56, 0.0),
    "MAT_DoorHardware": ((0.62, 0.46, 0.20, 1.0), 0.34, 0.92),
    "MAT_Canvas": ((0.48, 0.42, 0.28, 1.0), 0.94, 0.0),
    "MAT_ShipRed": ((0.34, 0.075, 0.05, 1.0), 0.70, 0.34),
})


def new_asset_scene():
    L.new_scene()


def cyl_between(p0, p1, r, mat_name, segments=12, bevel=0.0, name="Tube"):
    a = Vector(p0)
    b = Vector(p1)
    d = b - a
    length = d.length
    if length < 1e-6:
        return None
    mid = (a + b) * 0.5
    obj = cylinder(r, length, tuple(mid), mat_name=mat_name, segments=segments,
                   bevel=bevel, name=name)
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = d.to_track_quat("Z", "Y")
    return obj


def screw(loc, axis, r=0.005, h=0.004, mat="MAT_Steel", name="Screw"):
    """Cap de cargol visible en un dels eixos X/Y/Z."""
    rot = (0, 0, 0)
    if axis == "x":
        rot = (0, pi * 0.5, 0)
    elif axis == "y":
        rot = (pi * 0.5, 0, 0)
    return cylinder(r, h, loc, rot=rot, mat_name=mat, segments=8, bevel=0.0008, name=name)


def scale_parts(parts, sx=1.0, sy=1.0, sz=1.0):
    """Escala un conjunt de peces encara no unides (per ajustar l'empremta)."""
    for o in parts:
        if o is None or o.type != "MESH":
            continue
        o.location.x *= sx
        o.location.y *= sy
        o.location.z *= sz
        for v in o.data.vertices:
            v.co.x *= sx
            v.co.y *= sy
            v.co.z *= sz


def param_shell(name, nu, nv, fn, mat_name, thickness=0.012, angle=75.0):
    """Superfície paramètrica (u,v) en [0,1] amb gruix tancat (teles, draps)."""
    pts = [[Vector(fn(float(i) / nu, float(j) / nv)) for j in range(nv + 1)]
           for i in range(nu + 1)]

    def nrm(i, j):
        i0 = max(0, i - 1)
        i1 = min(nu, i + 1)
        j0 = max(0, j - 1)
        j1 = min(nv, j + 1)
        du = pts[i1][j] - pts[i0][j]
        dv = pts[i][j1] - pts[i][j0]
        n = du.cross(dv)
        return n.normalized() if n.length > 1e-9 else Vector((0.0, -1.0, 0.0))

    verts = []
    idx_f = {}
    idx_b = {}
    half = thickness * 0.5
    for i in range(nu + 1):
        for j in range(nv + 1):
            p = pts[i][j]
            n = nrm(i, j)
            idx_f[(i, j)] = len(verts)
            verts.append(tuple(p - n * half))
    for i in range(nu + 1):
        for j in range(nv + 1):
            p = pts[i][j]
            n = nrm(i, j)
            idx_b[(i, j)] = len(verts)
            verts.append(tuple(p + n * half))
    faces = []
    for i in range(nu):
        for j in range(nv):
            faces.append((idx_f[(i, j)], idx_f[(i + 1, j)], idx_f[(i + 1, j + 1)], idx_f[(i, j + 1)]))
            faces.append((idx_b[(i, j)], idx_b[(i, j + 1)], idx_b[(i + 1, j + 1)], idx_b[(i + 1, j)]))
    # Vores laterals per tancar el gruix.
    for i in range(nu):
        faces.append((idx_f[(i, 0)], idx_b[(i, 0)], idx_b[(i + 1, 0)], idx_f[(i + 1, 0)]))
        faces.append((idx_f[(i, nv)], idx_f[(i + 1, nv)], idx_b[(i + 1, nv)], idx_b[(i, nv)]))
    for j in range(nv):
        faces.append((idx_f[(0, j)], idx_f[(0, j + 1)], idx_b[(0, j + 1)], idx_b[(0, j)]))
        faces.append((idx_f[(nu, j)], idx_b[(nu, j)], idx_b[(nu, j + 1)], idx_f[(nu, j + 1)]))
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
    L._shade(obj, angle)
    L._assign(obj, mat_name)
    return obj


# ============================================================================
#  1. ARMES HERO (7)
# ============================================================================

def build_pistola_plom():
    """Pistola de servei: corredora amb serrats, armadura, cajal, punys de fusta."""
    new_asset_scene()
    p = []
    # Corredora (slide) i canó.
    p.append(box((0.030, 0.175, 0.034), (0, 0.060, 0.050), mat_name="MAT_Steel", bevel=0.004))
    p.append(box((0.026, 0.150, 0.012), (0, 0.055, 0.029), mat_name="MAT_Gunmetal", bevel=0.003))
    # Serrats posteriors de la corredora (petites costelles).
    for k in range(6):
        p.append(box((0.0315, 0.004, 0.024), (0, -0.012 + k * 0.007, 0.053),
                     mat_name="MAT_Gunmetal", bevel=0.0008))
    # Boca del canó i corona.
    p.append(cylinder(0.0085, 0.030, (0, 0.150, 0.050), rot=(pi * 0.5, 0, 0),
                      mat_name="MAT_Gunmetal", segments=18, bevel=0.0015))
    p.append(cylinder(0.0048, 0.004, (0, 0.166, 0.050), rot=(pi * 0.5, 0, 0),
                      mat_name="MAT_BlackPaint", segments=14))
    # Armadura / bastidor.
    p.append(box((0.026, 0.118, 0.024), (0, 0.040, 0.020), mat_name="MAT_Gunmetal", bevel=0.003))
    # Guarda del gallet (torus ovalat en el pla YZ) i gallet.
    p.append(torus(0.019, 0.0032, (0, 0.052, -0.006), rot=(0, pi * 0.5, 0),
                   mat_name="MAT_Gunmetal", major_seg=22, minor_seg=6))
    p.append(box((0.006, 0.007, 0.023), (0, 0.046, 0.001), rot=(radians(-18), 0, 0),
                 mat_name="MAT_Steel", bevel=0.0015))
    # Punys de fusta amb panells de cuir i cargols de llautó.
    p.append(box((0.031, 0.042, 0.110), (0, -0.034, -0.040), rot=(radians(16), 0, 0),
                 mat_name="MAT_Wood", bevel=0.005, segs=2))
    for sx in (-0.0165, 0.0165):
        p.append(box((0.004, 0.032, 0.078), (sx, -0.032, -0.040), rot=(radians(16), 0, 0),
                     mat_name="MAT_Leather", bevel=0.002))
        for k in (-0.026, 0.020):
            p.append(screw((sx * 1.15, -0.032, -0.040 + k), "x", 0.0042, 0.004, "MAT_Brass"))
    # Martell, mires i anella de subjecció.
    p.append(box((0.012, 0.022, 0.020), (0, -0.030, 0.068), rot=(radians(-18), 0, 0),
                 mat_name="MAT_Gunmetal", bevel=0.003))
    for sx in (-0.0055, 0.0055):
        p.append(box((0.006, 0.008, 0.006), (sx, -0.012, 0.071), mat_name="MAT_Gunmetal", bevel=0.001))
    p.append(box((0.006, 0.012, 0.007), (0, 0.135, 0.070), mat_name="MAT_Gunmetal", bevel=0.0012))
    p.append(torus(0.009, 0.0022, (0, -0.064, -0.098), rot=(pi * 0.5, 0, 0),
                   mat_name="MAT_Steel", major_seg=18, minor_seg=6))
    # Alliberador de carregador.
    p.append(box((0.008, 0.010, 0.008), (0.017, 0.038, 0.012), mat_name="MAT_Steel", bevel=0.0015))
    return finish_asset(p, "HE_PistolaPlom")


def build_pistola_casolana():
    """Pistola casolana: canonada amb accessoris, manyoc de cinta i fusta."""
    new_asset_scene()
    p = []
    # Canonada principal i accessoris.
    p.append(cylinder(0.0125, 0.225, (0, 0.090, 0.042), rot=(pi * 0.5, 0, 0),
                      mat_name="MAT_Iron", segments=20, bevel=0.0012))
    for y in (0.005, 0.178, 0.198):
        prof = [(0.0, -0.011), (0.017, -0.011), (0.017, 0.011), (0.0, 0.011)]
        p.append(lathe(prof, mat_name="MAT_Rust", segments=8, loc=(0, y, 0.042),
                       rot=(radians(90), 0, 0), name="Accessori"))
    p.append(cylinder(0.006, 0.004, (0, 0.203, 0.042), rot=(pi * 0.5, 0, 0),
                      mat_name="MAT_BlackPaint", segments=12))
    # Caixa de mecanismes amb soldadures.
    p.append(box((0.034, 0.085, 0.038), (0, 0.008, 0.040), mat_name="MAT_Steel", bevel=0.005))
    for sy in (-0.022, 0.032):
        p.append(bar3((-0.017, sy, 0.060), (0.017, sy, 0.060), 0.008, 0.006, "MAT_Steel", 0.002))
    for sx in (-0.0175, 0.0175):
        for y, z in ((0.004, 0.026), (0.004, 0.054), (0.030, 0.040)):
            p.append(screw((sx, y, z), "x", 0.0045, 0.004, "MAT_Brass"))
    # Puny de fusta amb cinta de cuir enrotllada.
    p.append(box((0.032, 0.044, 0.105), (0, -0.030, -0.038), rot=(radians(17), 0, 0),
                 mat_name="MAT_Wood", bevel=0.006, segs=2))
    for k in range(6):
        z = -0.082 + k * 0.016
        y = -0.030 - (z + 0.038) * 0.305
        p.append(box((0.0345, 0.0465, 0.009), (0, y, z), rot=(radians(17), 0, 0),
                     mat_name="MAT_Leather" if k % 2 else "MAT_LeatherGreen", bevel=0.002))
    # Gallet i guarda fets amb filferro gruixut.
    p.append(torus(0.021, 0.0036, (0, 0.050, -0.010), rot=(0, pi * 0.5, 0),
                   mat_name="MAT_Iron", major_seg=20, minor_seg=6))
    p.append(box((0.006, 0.006, 0.024), (0, 0.044, 0.000), rot=(radians(-20), 0, 0),
                 mat_name="MAT_Steel", bevel=0.001))
    # Mires rudimentàries.
    p.append(box((0.005, 0.010, 0.014), (0, 0.128, 0.066), rot=(radians(-8), 0, 0),
                 mat_name="MAT_Iron", bevel=0.001))
    p.append(box((0.010, 0.008, 0.010), (0, -0.010, 0.068), mat_name="MAT_Iron", bevel=0.0015))
    # Filferro lligat al voltant del canó.
    for y in (0.032, 0.152):
        p.append(torus(0.0145, 0.0018, (0, y, 0.042), rot=(pi * 0.5, 0, 0),
                       mat_name="MAT_BrassAged", major_seg=18, minor_seg=5))
    return finish_asset(p, "HE_PistolaCasolana")


def build_escopeta_rovell():
    """Escopeta de dos canons rovellada amb culata de fusta i corredora."""
    new_asset_scene()
    p = []
    # Canons bessons.
    for sx in (-0.018, 0.018):
        p.append(cylinder(0.0155, 0.60, (sx, 0.300, 0.044), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_Iron", segments=20, bevel=0.0015))
        p.append(cylinder(0.0115, 0.004, (sx, 0.598, 0.044), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_BlackPaint", segments=16))
    # Abraçadora davantera, cinta central i punt de mira.
    p.append(box((0.078, 0.028, 0.034), (0, 0.548, 0.044), mat_name="MAT_Rust", bevel=0.006))
    p.append(box((0.009, 0.57, 0.010), (0, 0.295, 0.059), mat_name="MAT_Iron", bevel=0.002))
    p.append(sphere(0.0065, (0, 0.594, 0.061), mat_name="MAT_Brass", segments=12, rings=6))
    # Caixa de la basculant amb frontissa i gravats.
    p.append(box((0.086, 0.165, 0.072), (0, 0.000, 0.022), mat_name="MAT_Rust", bevel=0.008, segs=2))
    p.append(box((0.058, 0.115, 0.018), (0, 0.006, 0.058), mat_name="MAT_Iron", bevel=0.004))
    p.append(cylinder(0.0065, 0.094, (0, -0.068, 0.022), rot=(0, pi * 0.5, 0),
                      mat_name="MAT_Steel", segments=12))
    for sx in (-0.044, 0.044):
        p.append(box((0.004, 0.065, 0.036), (sx, 0.005, 0.024), mat_name="MAT_BrassAged", bevel=0.0015))
        p.append(box((0.005, 0.014, 0.014), (sx, 0.005, 0.024), rot=(radians(45), 0, 0),
                     mat_name="MAT_Brass", bevel=0.0015))
    # Doble gallet i galletera.
    for sx in (-0.012, 0.012):
        p.append(box((0.007, 0.008, 0.022), (sx, -0.040, -0.002), rot=(radians(-16), 0, 0),
                     mat_name="MAT_Steel", bevel=0.0012))
    p.append(torus(0.026, 0.004, (0, -0.042, -0.012), rot=(0, pi * 0.5, 0),
                   mat_name="MAT_Iron", major_seg=22, minor_seg=6))
    # Corredora de fusta amb ranures.
    p.append(box((0.092, 0.235, 0.052), (0, 0.238, -0.012), mat_name="MAT_Wood", bevel=0.012, segs=2))
    for k in range(5):
        p.append(box((0.096, 0.010, 0.014), (0, 0.160 + k * 0.038, -0.026),
                     mat_name="MAT_WoodWarm", bevel=0.003))
    # Culata de dues peces, reforç metàl·lic i culater.
    p.append(box((0.050, 0.165, 0.066), (0, -0.120, 0.000), rot=(radians(17), 0, 0),
                 mat_name="MAT_Wood", bevel=0.010, segs=2))
    p.append(box((0.058, 0.180, 0.098), (0, -0.330, -0.060), rot=(radians(17), 0, 0),
                 mat_name="MAT_Wood", bevel=0.012, segs=2))
    p.append(box((0.060, 0.030, 0.078), (0, -0.405, -0.090), rot=(radians(17), 0, 0),
                 mat_name="MAT_Rust", bevel=0.004))
    p.append(box((0.062, 0.022, 0.108), (0, -0.430, -0.096), rot=(radians(17), 0, 0),
                 mat_name="MAT_Rust", bevel=0.004))
    p.append(box((0.064, 0.026, 0.010), (0, -0.270, -0.004), rot=(radians(17), 0, 0),
                 mat_name="MAT_Steel", bevel=0.002))
    for sx in (-0.028, 0.028):
        p.append(screw((sx, -0.270, 0.000), "x", 0.005, 0.004, "MAT_Brass"))
    # Anella de corretja.
    p.append(torus(0.012, 0.003, (0, -0.405, -0.125), rot=(pi * 0.5, 0, 0),
                   mat_name="MAT_Steel", major_seg=16, minor_seg=6))
    # Fisura / reparació de filferro al canó esquerre.
    for k in range(3):
        p.append(torus(0.0165, 0.0016, (-0.018, 0.220 + k * 0.010, 0.044), rot=(pi * 0.5, 0, 0),
                       mat_name="MAT_BrassAged", major_seg=16, minor_seg=5))
    return finish_asset(p, "HE_EscopetaRovell")


def build_barra_ferro():
    """Crowbar tradicional: barra hexagonal pintada de vermell, cisell pla a
    un extrem i coll de cigne corbat amb urpa forcada (osca en V) a l'altre."""
    new_asset_scene()
    p = []
    # Extrem inferior: pala/cisell pla de palanqueta.
    p.append(prism_xz([
        (-0.010, 0.000), (0.010, 0.000), (0.019, 0.075), (0.021, 0.125),
        (0.016, 0.155), (-0.016, 0.155), (-0.021, 0.125), (-0.019, 0.075),
    ], 0.012, y=0.0, mat_name="MAT_Steel", bevel=0.002))
    # Petita osca fosca a la punta del cisell.
    p.append(box((0.015, 0.0125, 0.010), (0, 0, 0.008),
                 mat_name="MAT_Rust", bevel=0.001))
    # Barra hexagonal de secció, pintada de vermell desgastat.
    p.append(cylinder(0.0125, 0.455, (0, 0, 0.375),
                      rot=(0, 0, radians(15)), mat_name="MAT_ShipRed",
                      segments=6, bevel=0.002))
    # Desgast de la pintura: anells d'acer i un pedaç de rovell.
    for z in (0.195, 0.580):
        p.append(torus(0.0133, 0.0019, (0, 0, z),
                       mat_name="MAT_Steel", major_seg=18, minor_seg=5))
    p.append(box((0.005, 0.026, 0.075), (0.009, 0.0, 0.305),
                 rot=(0, radians(3), 0), mat_name="MAT_Rust", bevel=0.001))
    p.append(box((0.005, 0.026, 0.045), (-0.009, 0.0, 0.510),
                 rot=(0, radians(-2), radians(8)),
                 mat_name="MAT_Rust", bevel=0.001))
    # Coll soldat i coll de cigne corbat cap a un costat.
    p.append(cylinder(0.0145, 0.030, (0, 0, 0.602),
                      mat_name="MAT_ShipRed", segments=14, bevel=0.003))
    pts = [
        Vector((0.0, 0.0, 0.600)), Vector((0.0, 0.0, 0.624)),
        Vector((0.006, 0.0, 0.660)), Vector((0.022, 0.0, 0.699)),
        Vector((0.047, 0.0, 0.735)), Vector((0.078, 0.0, 0.760)),
        Vector((0.108, 0.0, 0.773)),
    ]
    for k in range(len(pts) - 1):
        mat = "MAT_Steel" if k >= len(pts) - 3 else "MAT_ShipRed"
        p.append(cyl_between(pts[k], pts[k + 1], 0.0122, mat, 14, 0.002))
        p.append(sphere(0.0122, tuple(pts[k]), mat_name=mat, segments=12, rings=6))
    p.append(sphere(0.0122, tuple(pts[-1]), mat_name="MAT_Steel",
                    segments=12, rings=6))
    # Cap aplanat i urpa forcada: dues pues separades per l'osca en V.
    p.append(box((0.052, 0.040, 0.017), (0.102, 0.0, 0.772),
                 rot=(0, radians(10), 0), mat_name="MAT_Steel", bevel=0.006))
    prong_pts = [
        (0.108, 0.786), (0.143, 0.782), (0.178, 0.762), (0.194, 0.744),
        (0.188, 0.732), (0.152, 0.746), (0.118, 0.756), (0.103, 0.758),
    ]
    for sy in (-1.0, 1.0):
        p.append(prism_xz(prong_pts, 0.018, y=0.0, mat_name="MAT_Steel",
                          bevel=0.0015, loc=(0.0, sy * 0.017, 0.0)))
    # Cantell desgastat de l'urpa i brutícia encastada a l'osca.
    p.append(box((0.030, 0.010, 0.006), (0.150, 0.0, 0.748),
                 rot=(0, radians(24), 0), mat_name="MAT_Rust", bevel=0.001))
    return finish_asset(p, "HE_BarraFerro")


def build_bat_violencia():
    """Porra policial de fusta tornejada amb mànec estriat, anella i punta reforçada."""
    new_asset_scene()
    p = []
    # Perfil tornejat: pom, mànec amb estries, cos i punta arrodonida.
    prof = [
        (0.0, 0.0), (0.018, 0.0), (0.021, 0.012), (0.021, 0.024), (0.0165, 0.032),
    ]
    for k in range(7):
        z = 0.040 + k * 0.024
        prof += [(0.0138, z), (0.0168, z + 0.008), (0.0168, z + 0.012), (0.0138, z + 0.020)]
    prof += [(0.0142, 0.215), (0.0150, 0.30), (0.0168, 0.44), (0.0182, 0.545),
             (0.0188, 0.585), (0.0175, 0.598), (0.010, 0.603), (0.0, 0.603)]
    p.append(lathe(prof, mat_name="MAT_Wood", segments=22, name="CosPorra"))
    # Anells de llautó (pom i punta).
    p.append(torus(0.0212, 0.0034, (0, 0, 0.018), mat_name="MAT_Brass", major_seg=22, minor_seg=6))
    p.append(torus(0.0189, 0.0032, (0, 0, 0.556), mat_name="MAT_BrassAged", major_seg=22, minor_seg=6))
    p.append(torus(0.0182, 0.0030, (0, 0, 0.574), mat_name="MAT_BrassAged", major_seg=22, minor_seg=6))
    # Anella de cordó i cordó enrotllat.
    p.append(torus(0.010, 0.0028, (0.024, 0, 0.030), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel",
                   major_seg=14, minor_seg=6))
    for k in range(3):
        p.append(torus(0.013, 0.0022, (0.024, 0, 0.014 - k * 0.009), rot=(radians(12 * k), 0, pi * 0.5),
                       mat_name="MAT_Leather", major_seg=12, minor_seg=5))
    # Entalladura / esquerda longitudinal (petita asimetria).
    p.append(box((0.0035, 0.006, 0.11), (0.0148, 0.004, 0.37), rot=(0, radians(2.5), 0),
                 mat_name="MAT_WoodWarm", bevel=0.001))
    # Cargol de subjecció a la punta.
    p.append(screw((0, 0, 0.545), "z", 0.005, 0.004, "MAT_Steel"))
    return finish_asset(p, "HE_BatViolencia")


def build_arc_voltage():
    """Arc de voltatge: bobines de coure, aïllants ceràmics, bateries i pues."""
    new_asset_scene()
    p = []
    # Xassís i rail superior.
    p.append(box((0.056, 0.34, 0.068), (0, 0.105, 0.040), mat_name="MAT_Steel", bevel=0.007))
    p.append(box((0.032, 0.24, 0.016), (0, 0.085, 0.080), mat_name="MAT_PaintedMetal", bevel=0.004))
    for y in (0.00, 0.06, 0.12, 0.18):
        p.append(box((0.040, 0.014, 0.008), (0, y, 0.089), mat_name="MAT_PaintedCream", bevel=0.002))
    # Canó emissor amb bobines de coure i aïllants.
    p.append(cylinder(0.016, 0.32, (0, 0.420, 0.045), rot=(pi * 0.5, 0, 0),
                      mat_name="MAT_Iron", segments=18, bevel=0.0015))
    for k in range(4):
        y = 0.300 + k * 0.075
        p.append(torus(0.028, 0.0075, (0, y, 0.045), rot=(pi * 0.5, 0, 0), mat_name="MAT_CopperPatina",
                       major_seg=24, minor_seg=8))
        p.append(cylinder(0.023, 0.012, (0, y + 0.036, 0.045), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_Ceramic", segments=18, bevel=0.002))
    # Pues i elèctrodes.
    for sx in (-0.030, 0.030):
        p.append(bar3((sx, 0.565, 0.045), (sx * 1.55, 0.665, 0.045), 0.010, 0.010, "MAT_Steel", 0.003, "Pua"))
        p.append(sphere(0.010, (sx * 1.55, 0.665, 0.045), mat_name="MAT_ColdLight", segments=14, rings=7))
    p.append(bar3((0, 0.565, 0.045), (0, 0.690, 0.045), 0.012, 0.012, "MAT_Iron", 0.003, "Elèctrode"))
    p.append(sphere(0.012, (0, 0.692, 0.045), mat_name="MAT_ColdLight", segments=14, rings=7))
    # Bateries cilíndriques sota el xassís amb abraçadores.
    for sx in (-0.036, 0.036):
        p.append(cylinder(0.021, 0.150, (sx, 0.070, 0.0), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_PaintedMetal", segments=16, bevel=0.003))
        for y in (-0.005, 0.070, 0.145):
            p.append(torus(0.0215, 0.0038, (sx, y, 0.0), rot=(pi * 0.5, 0, 0), mat_name="MAT_Brass",
                           major_seg=16, minor_seg=6))
    # Cables de coure cap a les bobines.
    for sx, sgn in ((-0.030, 1), (0.030, -1)):
        p.append(cyl_between((sx, 0.10, 0.02), (sx * 0.75, 0.27, 0.03), 0.0035, "MAT_CopperPatina", 8))
        p.append(cyl_between((sx * 0.75, 0.27, 0.03), (sgn * 0.020, 0.31, 0.045), 0.0035, "MAT_CopperPatina", 8))
    # Pantalla petita i pilot.
    p.append(box((0.022, 0.044, 0.026), (0.036, 0.020, 0.082), mat_name="MAT_PaintedMetal", bevel=0.004))
    p.append(box((0.003, 0.032, 0.016), (0.048, 0.020, 0.082), mat_name="MAT_ScreenGreen", bevel=0.001))
    # Empunyadura, gallet i culata.
    p.append(box((0.032, 0.042, 0.108), (0, -0.060, -0.034), rot=(radians(15), 0, 0),
                 mat_name="MAT_Leather", bevel=0.006, segs=2))
    for k in range(4):
        z = -0.078 + k * 0.022
        y = -0.060 - (z + 0.034) * 0.268
        p.append(box((0.0345, 0.0445, 0.008), (0, y, z), rot=(radians(15), 0, 0),
                     mat_name="MAT_LeatherGreen", bevel=0.002))
    p.append(torus(0.021, 0.0035, (0, 0.012, -0.020), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel",
                   major_seg=18, minor_seg=6))
    p.append(box((0.006, 0.007, 0.022), (0, 0.006, -0.002), rot=(radians(-18), 0, 0),
                 mat_name="MAT_Steel", bevel=0.0012))
    p.append(cyl_between((0, -0.080, 0.040), (0, -0.290, 0.010), 0.016, "MAT_Steel", 14, 0.002))
    p.append(box((0.056, 0.036, 0.112), (0, -0.305, -0.002), mat_name="MAT_Leather", bevel=0.010, segs=2))
    p.append(box((0.060, 0.012, 0.116), (0, -0.326, -0.002), mat_name="MAT_BrassAged", bevel=0.004))
    # Maneta superior de transport.
    p.append(cyl_between((-0.040, 0.030, 0.072), (-0.040, 0.030, 0.108), 0.007, "MAT_Iron", 10))
    p.append(cyl_between((0.040, 0.030, 0.072), (0.040, 0.030, 0.108), 0.007, "MAT_Iron", 10))
    p.append(cyl_between((-0.040, 0.030, 0.108), (0.040, 0.030, 0.108), 0.007, "MAT_Wood", 10, 0.001))
    return finish_asset(p, "HE_ArcVoltage")


def build_quitapenas():
    """Quitapenas hero: barra rovellada amb punta doblegada, cargol i corda."""
    new_asset_scene()
    p = []
    p.append(cyl_between((0, 0, 0.0), (0.006, 0.0, 0.70), 0.021, "MAT_Rust", 16, 0.002))
    p.append(cyl_between((0.006, 0.0, 0.69), (0.050, 0.018, 0.86), 0.018, "MAT_Rust", 16, 0.002))
    # Cargol gruixut travessat a la punta.
    p.append(cyl_between((-0.115, 0.0, 0.735), (0.135, 0.0, 0.735), 0.011, "MAT_Steel", 12, 0.001))
    for k in range(4):
        x = -0.085 - k * 0.014
        p.append(torus(0.013, 0.0024, (x, 0, 0.735), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel",
                       major_seg=12, minor_seg=5))
    # Corda lligada al voltant del cargol.
    for k in range(3):
        p.append(torus(0.040, 0.0065, (0.0, 0, 0.700 - k * 0.022), rot=(radians(6 * k), radians(8 * k), 0),
                       mat_name="MAT_Paper", major_seg=18, minor_seg=6))
    # Mànec embolicat amb cinta i culatell.
    p.append(cylinder(0.0245, 0.24, (0.001, 0, 0.12), mat_name="MAT_Leather", segments=16))
    for k in range(6):
        p.append(torus(0.0245, 0.004, (0.001, 0, 0.022 + k * 0.039),
                       mat_name="MAT_LeatherGreen" if k % 2 else "MAT_Leather", major_seg=16, minor_seg=6))
    p.append(cylinder(0.029, 0.018, (0.0, 0, 0.012), mat_name="MAT_Steel", segments=16, bevel=0.003))
    return finish_asset(p, "HE_Quitapenas")


# ============================================================================
#  2. TERMINAL HERO DE L'INHIBIDOR
# ============================================================================

def build_control_terminal():
    new_asset_scene()
    p = []
    # Cos baix: armari amb portes, reixes i peus.
    p.append(box((1.62, 0.72, 0.78), (0, 0.10, 0.47), mat_name="MAT_PaintedMetal", bevel=0.025))
    for sx in (-0.74, 0.74):
        p.append(box((0.11, 0.80, 0.09), (sx, 0.06, 0.05), mat_name="MAT_Steel", bevel=0.018))
    for sx in (-0.52, -0.17, 0.18, 0.53):
        p.append(box((0.31, 0.02, 0.58), (sx, -0.265, 0.50), mat_name="MAT_PaintedMetal", bevel=0.014))
        for z in (0.30, 0.34, 0.38):
            p.append(box((0.24, 0.012, 0.014), (sx, -0.277, z), mat_name="MAT_Steel", bevel=0.003))
        p.append(box((0.02, 0.018, 0.09), (sx + (0.12 if sx < 0 else -0.12), -0.288, 0.62),
                     mat_name="MAT_Steel", bevel=0.005))
    # Franja de perill i rètol frontal.
    p.append(box((1.30, 0.02, 0.075), (0, -0.272, 0.855), mat_name="MAT_YellowPaint", bevel=0.004))
    for k in range(14):
        x = -0.60 + k * 0.092
        p.append(box((0.040, 0.014, 0.070), (x, -0.282, 0.855), rot=(0, radians(28), 0),
                     mat_name="MAT_PaintedMetal", bevel=0.003))
    # Tauler superior inclinat amb bisells i cantoneres.
    p.append(box((1.70, 0.86, 0.075), (0, 0.08, 0.955), rot=(radians(4), 0, 0),
                 mat_name="MAT_PaintedMetal", bevel=0.02))
    p.append(box((1.76, 0.05, 0.045), (0, -0.35, 0.93), rot=(radians(4), 0, 0),
                 mat_name="MAT_Steel", bevel=0.01))
    for sx in (-0.82, 0.82):
        for sy in (-0.34, 0.50):
            p.append(screw((sx, sy, 0.99), "z", 0.012, 0.008, "MAT_Steel"))
    # Monitor CRT: carcassa escalonada, bisel gruixut, pantalla i botons.
    p.append(box((0.86, 0.34, 0.62), (0, 0.22, 1.29), mat_name="MAT_PaintedMetal", bevel=0.035, segs=2))
    p.append(box((0.78, 0.085, 0.54), (0, 0.035, 1.29), mat_name="MAT_Steel", bevel=0.022, segs=2))
    p.append(box((0.68, 0.03, 0.43), (0, -0.008, 1.295), mat_name="MAT_TerminalScreen", bevel=0.006))
    p.append(box((0.60, 0.012, 0.36), (0, -0.026, 1.295), mat_name="MAT_TerminalScreen", bevel=0.004))
    for k in range(3):
        p.append(cylinder(0.013, 0.02, (0.295, -0.026, 1.12 + k * 0.035), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_PaintedCream", segments=12, bevel=0.003))
    p.append(box((0.07, 0.006, 0.016), (-0.27, -0.03, 1.095), mat_name="MAT_GreenLight", bevel=0.002))
    # Pantalla secundària inclinada i panell d'instrumentació.
    p.append(box((0.34, 0.22, 0.06), (0.52, -0.02, 1.07), rot=(radians(38), 0, radians(-8)),
                 mat_name="MAT_PaintedMetal", bevel=0.012))
    p.append(box((0.27, 0.16, 0.02), (0.52, -0.045, 1.085), rot=(radians(38), 0, radians(-8)),
                 mat_name="MAT_TerminalScreen", bevel=0.005))
    # Teclat: base i graella de tecles individuals (asimetria: una tecla solta).
    p.append(box((0.80, 0.30, 0.035), (-0.18, -0.235, 0.985), rot=(radians(4), 0, 0),
                 mat_name="MAT_Steel", bevel=0.01))
    for row in range(4):
        for col in range(11):
            x = -0.52 + col * 0.062
            y = -0.31 + row * 0.052
            if row == 2 and col == 4:
                continue  # tecla que falta
            p.append(box((0.05, 0.040, 0.022), (x, y, 1.008 - row * 0.004),
                         rot=(radians(4), 0, 0), mat_name="MAT_PaintedCream", bevel=0.006))
    p.append(box((0.16, 0.052, 0.024), (0.42, -0.24, 1.005), mat_name="MAT_PaintedCream", bevel=0.006))
    # Panell de comandaments: interruptors, llums i palanca.
    p.append(box((0.44, 0.22, 0.04), (0.60, -0.19, 0.985), rot=(radians(8), 0, radians(-9)),
                 mat_name="MAT_Steel", bevel=0.012))
    for k in range(3):
        p.append(box((0.018, 0.05, 0.03), (0.49 + k * 0.075, -0.225, 1.012), rot=(radians(-28), 0, 0),
                     mat_name="MAT_PaintedMetal", bevel=0.004))
        p.append(sphere(0.011, (0.49 + k * 0.075, -0.25, 1.02), mat_name="MAT_AmberLight", segments=10, rings=5))
    # Pilot principal (MAT_TerminalLamp) a la cantonada davantera dreta.
    p.append(cylinder(0.046, 0.075, (0.66, -0.30, 1.11), mat_name="MAT_PaintedMetal", segments=16, bevel=0.008))
    p.append(cylinder(0.036, 0.078, (0.66, -0.335, 1.11), rot=(pi * 0.5, 0, 0),
                      mat_name="MAT_TerminalLamp", segments=16, bevel=0.006))
    p.append(box((0.10, 0.03, 0.022), (0.66, -0.30, 1.045), mat_name="MAT_PaintedMetal", bevel=0.004))
    # Mòduls laterals, reixetes de ventilació i telèfon de mànec.
    p.append(box((0.14, 0.44, 0.48), (0.80, 0.16, 1.10), mat_name="MAT_PaintedMetal", bevel=0.02))
    for k in range(5):
        p.append(box((0.012, 0.32, 0.02), (0.874, 0.16, 0.95 + k * 0.055), mat_name="MAT_Steel", bevel=0.004))
    p.append(box((0.13, 0.34, 0.24), (-0.80, 0.12, 0.80), mat_name="MAT_PaintedMetal", bevel=0.02))
    p.append(box((0.08, 0.22, 0.30), (-0.87, 0.08, 0.80), mat_name="MAT_PaintedMetal", bevel=0.015))
    for sx in (-1, 1):
        p.append(cylinder(0.025, 0.07, (-0.92, 0.08 + sx * 0.075, 0.80), mat_name="MAT_PaintedMetal",
                          segments=12, bevel=0.004))
    # Cables gruixuts al darrere i baixant fins al terra.
    for sx in (-0.42, -0.10, 0.22, 0.50):
        p.append(cyl_between((sx, 0.47, 0.80), (sx * 1.1, 0.57, 0.42), 0.030, "MAT_Rubber", 10))
        p.append(cyl_between((sx * 1.1, 0.57, 0.42), (sx * 1.16, 0.60, 0.06), 0.030, "MAT_Rubber", 10))
        p.append(torus(0.035, 0.008, (sx, 0.47, 0.80), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel",
                       major_seg=16, minor_seg=6))
    # Nota enganxada al frontal i ampolla de cafè oblidada.
    p.append(box((0.22, 0.01, 0.20), (-0.52, -0.272, 0.62), rot=(0, radians(-3), 0),
                 mat_name="MAT_Paper", bevel=0.003))
    p.append(cylinder(0.035, 0.09, (0.16, -0.14, 1.03), mat_name="MAT_Ceramic", segments=14, bevel=0.006))
    p.append(box((0.05, 0.03, 0.05), (0.16, -0.14, 1.07), mat_name="MAT_Ceramic", bevel=0.01))
    # Ajust d'empremta: 1,66 m d'ample per encaixar al lloc del terminal antic.
    scale_parts(p, 1.66 / 1.83, 1.0, 1.0)
    return finish_asset(p, "HE_ControlTerminal")


# ============================================================================
#  3. LLAR HERO (xemeneia Art Deco)
# ============================================================================

def build_llar():
    new_asset_scene()
    p = []
    # Bloc de la xemeneia (rere).
    p.append(box((1.72, 0.36, 1.06), (0, 0.12, 0.55), mat_name="MAT_MarbleDark", bevel=0.02))
    # Pilaris laterals i llinda de la boca de foc.
    for sx in (-0.62, 0.62):
        p.append(box((0.46, 0.44, 0.88), (sx, -0.02, 0.48), mat_name="MAT_MarbleDark", bevel=0.025))
        p.append(box((0.39, 0.05, 0.70), (sx, -0.245, 0.48), mat_name="MAT_MarbleCream", bevel=0.012))
        p.append(box((0.45, 0.05, 0.075), (sx, -0.25, 0.86), mat_name="MAT_Brass", bevel=0.01))
        p.append(box((0.45, 0.05, 0.075), (sx, -0.25, 0.11), mat_name="MAT_Brass", bevel=0.01))
        # Estríes verticals daurades.
        for k in range(3):
            p.append(box((0.022, 0.022, 0.64), (sx - 0.105 + k * 0.105, -0.272, 0.48),
                         mat_name="MAT_BrassAged", bevel=0.006))
    p.append(box((0.82, 0.42, 0.22), (0, -0.01, 0.94), mat_name="MAT_MarbleDark", bevel=0.025))
    # Boca de foc: fons i parets interiors, llar de pedra i graella.
    p.append(box((0.84, 0.07, 0.84), (0, 0.245, 0.48), mat_name="MAT_StoneDark", bevel=0.01))
    for sx in (-0.395, 0.395):
        p.append(box((0.035, 0.36, 0.84), (sx, 0.06, 0.48), mat_name="MAT_StoneDark", bevel=0.006))
    p.append(box((0.80, 0.42, 0.04), (0, 0.05, 0.075), mat_name="MAT_StoneDark", bevel=0.006))
    # Graella i ferros.
    for sx in (-0.22, -0.07, 0.08, 0.23):
        p.append(bar3((sx, -0.10, 0.105), (sx, 0.14, 0.22), 0.018, 0.018, "MAT_Iron", 0.004, "Graella"))
    p.append(bar3((-0.34, -0.10, 0.105), (0.34, -0.10, 0.105), 0.024, 0.024, "MAT_Iron", 0.005))
    for sx in (-0.34, 0.34):
        p.append(sphere(0.028, (sx, -0.10, 0.135), mat_name="MAT_Brass", segments=12, rings=6))
    # Llenya: troncs creuats amb escorça i testa clara, més una branca prima.
    logs = [((0.00, 0.03, 0.17), 0.070, 0.62, 0.05), ((-0.02, -0.03, 0.28), 0.062, 0.54, -0.10),
            ((0.06, 0.05, 0.37), 0.050, 0.50, 0.16)]
    for loc, rad, ln, yaw in logs:
        p.append(cylinder(rad, ln, loc, rot=(0, pi * 0.5, yaw), mat_name="MAT_Wood", segments=12))
        for s in (-1, 1):
            x = loc[0] + s * ln * 0.5 * math.cos(yaw)
            y = loc[1] + rad * s * 0.66
            p.append(cylinder(rad * 0.86, 0.014, (x, y, loc[2]), rot=(0, pi * 0.5, yaw),
                              mat_name="MAT_WoodWarm", segments=12))
    # Brases i flames (emissives) entre els troncs.
    for i in range(7):
        ang = i * 0.9
        p.append(box((0.07, 0.05, 0.035), (cos(ang) * 0.16, sin(ang) * 0.07 + 0.02, 0.25 + (i % 3) * 0.025),
                     rot=(0, 0, ang), mat_name="MAT_Glow" if i % 2 else "MAT_AmberLight", bevel=0.012))
    for i in range(3):
        p.append(sphere(0.04, (-0.12 + i * 0.12, 0.02, 0.315 + (i % 2) * 0.04),
                        mat_name="MAT_Glow", scale=(0.8, 0.8, 1.4), segments=10, rings=5))
    # Hearth (llosa) i vorada de llautó.
    p.append(box((1.95, 0.64, 0.07), (0, -0.13, 0.035), mat_name="MAT_MarbleDark", bevel=0.02))
    p.append(box((1.99, 0.045, 0.035), (0, -0.435, 0.045), mat_name="MAT_Brass", bevel=0.008))
    # Fumera / repisa esglaonada Art Deco.
    p.append(box((1.86, 0.52, 0.085), (0, 0.00, 1.155), mat_name="MAT_MarbleCream", bevel=0.018))
    p.append(box((1.72, 0.44, 0.085), (0, 0.02, 1.225), mat_name="MAT_MarbleDark", bevel=0.018))
    p.append(box((1.44, 0.36, 0.075), (0, 0.04, 1.295), mat_name="MAT_MarbleCream", bevel=0.018))
    p.append(box((1.12, 0.28, 0.055), (0, 0.06, 1.355), mat_name="MAT_MarbleDark", bevel=0.016))
    p.append(box((1.88, 0.03, 0.028), (0, -0.262, 1.115), mat_name="MAT_Brass", bevel=0.006))
    p.append(box((1.46, 0.03, 0.028), (0, -0.14, 1.255), mat_name="MAT_Brass", bevel=0.006))
    # Sol radiant de llautó sobre la llinda.
    p.extend(L.sunburst(0, 1.055, -0.236, 0.045, 0.20, 0.12, rays=11, half_width=0.020, depth=0.03,
                        mat_name="MAT_BrassAged", name="SolRadiant"))
    # Faldó de llautó i reixeta de la boca de foc.
    for sx in (-0.52, 0.52):
        p.append(torus(0.032, 0.008, (sx, -0.42, 0.075), rot=(0, pi * 0.5, 0), mat_name="MAT_Brass",
                       major_seg=16, minor_seg=6))
    p.append(bar3((-0.60, -0.435, 0.11), (0.60, -0.435, 0.11), 0.026, 0.026, "MAT_Brass", 0.005))
    # Rellotge de sobretaula Art Deco al centre de la repisa.
    p.append(box((0.30, 0.11, 0.22), (0, 0.04, 1.44), mat_name="MAT_MarbleDark", bevel=0.014))
    p.append(box((0.22, 0.09, 0.16), (0, 0.04, 1.52), mat_name="MAT_MarbleCream", bevel=0.014))
    p.append(cylinder(0.080, 0.022, (0, -0.022, 1.50), rot=(pi * 0.5, 0, 0), mat_name="MAT_Brass", segments=24, bevel=0.004))
    p.append(cylinder(0.062, 0.012, (0, -0.036, 1.50), rot=(pi * 0.5, 0, 0), mat_name="MAT_MarbleCream", segments=24))
    p.append(box((0.008, 0.006, 0.050), (0.0, -0.044, 1.522), mat_name="MAT_Iron", bevel=0.001))
    p.append(box((0.036, 0.006, 0.008), (0.016, -0.044, 1.50), mat_name="MAT_Iron", bevel=0.001))
    p.append(box((0.20, 0.07, 0.035), (0, 0.04, 1.365), mat_name="MAT_BrassAged", bevel=0.008))
    # Dues fotografies emmarcades a la repisa (una de torta).
    for sx, tilt in ((-0.62, 0.08), (0.60, -0.06)):
        p.append(box((0.17, 0.025, 0.22), (sx, -0.05, 1.415), rot=(radians(-10), tilt, 0),
                     mat_name="MAT_BrassAged", bevel=0.008))
        p.append(box((0.135, 0.012, 0.18), (sx, -0.068, 1.415), rot=(radians(-10), tilt, 0),
                     mat_name="MAT_StoneDark", bevel=0.004))
    # Atiador i pala de ferro a un costat (asimetria).
    p.append(bar3((0.86, -0.34, 0.06), (0.80, -0.10, 1.02), 0.014, 0.014, "MAT_Iron", 0.004, "Atiador"))
    p.append(torus(0.030, 0.007, (0.80, -0.10, 1.045), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron",
                   major_seg=14, minor_seg=6))
    return finish_asset(p, "HE_Llar")


# ============================================================================
#  4. TELES, ORGÀNICS I BRUTÍCIA (tots amb plecs / corbes reals)
# ============================================================================

def build_cloth_drape():
    """Cortina penjada amb plecs tous (origen a dalt al centre; baixa fins -1,65 m)."""
    new_asset_scene()
    rng = random.Random(71)
    width = 1.30
    height = 1.65
    pleats = 4.5
    phase = 0.6

    def fn(u, v):
        t = v
        # Amplada que s'eixampla cap avall (agafada a dalt).
        w = width * (0.72 + 0.28 * t)
        x = (u - 0.5) * w
        amp = 0.022 + 0.075 * (t ** 0.85)
        y = amp * sin(u * pi * 2.0 * pleats + phase + 0.35 * t)
        y += 0.020 * sin(u * 6.3 + t * 5.2 + 0.4) * (0.3 + 0.7 * t)
        y += 0.018 * t * sin(u * 2.4 + 1.1)
        z = -t * height + 0.045 * t * sin(u * 9.0 + 0.7) + 0.025 * t * sin(u * 3.1 + 0.2)
        return (x, y, z)

    obj = param_shell("Drap", 30, 26, fn, "MAT_Linen", thickness=0.014, angle=80.0)
    return finish_asset([obj], "HE_ClothDrape")


def build_tarp_fold():
    """Lona amb plecs sobre una pila de caixes (origen al terra, 1,25 x 1,05 x 0,72 m)."""
    new_asset_scene()
    hw, hd, hh = 0.62, 0.52, 0.70
    rng = random.Random(113)

    def fn(u, v):
        x = (u - 0.5) * 2.0 * hw
        y = (v - 0.5) * 2.0 * hd
        # Perfil de caixa arrodonida (superel·lipse).
        nx = abs(x) / hw
        ny = abs(y) / hd
        r = max(nx, ny) * 0.72 + (nx ** 4 + ny ** 4) ** 0.25 * 0.28
        top = hh * (1.0 - max(0.0, (r - 0.58) / 0.42) ** 1.6)
        top = max(0.03, top)
        # Plecs radiants des de les cantoneres i arrugues creuades.
        folds = 0.032 * sin((x * 8.0 + y * 5.5) * 1.0 + 0.6) * (0.25 + 0.75 * min(1.0, r))
        folds += 0.022 * sin((x * 3.0 - y * 10.5) * 1.0 + 1.9) * (r ** 1.4)
        folds += 0.030 * (nx * ny) * sin((nx + ny) * 9.0 + 0.8)
        z = top + folds
        # Les vores queien suaument cap al terra.
        if r > 0.80:
            k = min(1.0, (r - 0.80) / 0.20)
            z = top * (1.0 - k) + 0.035 * k + folds * (1.0 - 0.5 * k)
        return (x + 0.05 * sin(v * pi), y + 0.04 * sin(u * pi * 2.0), max(0.012, z))

    obj = param_shell("Lona", 34, 28, fn, "MAT_Tarp", thickness=0.018, angle=82.0)
    # Corda creuada que subjecta la lona (per donar lectura de fardell).
    parts = [obj]
    parts.append(cyl_between((-hw * 0.97, -0.02, 0.05), (-hw * 0.92, 0.02, 0.52), 0.012, "MAT_Paper", 8, 0.002))
    parts.append(cyl_between((-hw * 0.92, 0.02, 0.52), (0.0, 0.03, 0.705), 0.012, "MAT_Paper", 8, 0.002))
    parts.append(cyl_between((0.0, 0.03, 0.705), (hw * 0.92, 0.02, 0.52), 0.012, "MAT_Paper", 8, 0.002))
    parts.append(cyl_between((hw * 0.92, 0.02, 0.52), (hw * 0.97, -0.02, 0.05), 0.012, "MAT_Paper", 8, 0.002))
    return finish_asset(parts, "HE_TarpFold")


def build_weeds():
    """Males herbes seques (bases de paret i escletxes): 18 fulles corbades amb espigues."""
    new_asset_scene()
    rng = random.Random(211)
    parts = []
    for i in range(18):
        ang = rng.uniform(0, tau)
        rad = rng.uniform(0.0, 0.20)
        base = Vector((cos(ang) * rad, sin(ang) * rad, 0.0))
        h = rng.uniform(0.28, 0.62)
        w = rng.uniform(0.010, 0.019)
        bend_dir = Vector((cos(ang + rng.uniform(-0.8, 0.8)), sin(ang + rng.uniform(-0.8, 0.8)), 0.0))
        bend = rng.uniform(0.10, 0.34) * h
        twist = rng.uniform(-0.5, 0.5)
        rings = 7
        verts = []
        for k in range(rings + 1):
            t = float(k) / rings
            c = base + bend_dir * (bend * (t ** 1.7)) + Vector((0, 0, h * t))
            hw2 = w * ((1.0 - t) ** 0.65) * 0.5 + 0.0008
            th = 0.004 * (1.0 - t) + 0.0008
            lat = Vector((cos(ang + 1.5708 + twist * t), sin(ang + 1.5708 + twist * t), 0.0))
            fwd = Vector((-lat.y, lat.x, 0.0))
            verts += [tuple(c - lat * hw2 - fwd * th), tuple(c + lat * hw2 - fwd * th),
                      tuple(c + lat * hw2 + fwd * th), tuple(c - lat * hw2 + fwd * th)]
        faces = []
        for k in range(rings):
            a = k * 4
            b = (k + 1) * 4
            for s in range(4):
                faces.append((a + s, a + (s + 1) % 4, b + (s + 1) % 4, b + s))
        faces.append((0, 1, 2, 3))
        top = rings * 4
        faces.append((top + 3, top + 2, top + 1, top + 0))
        me = bpy.data.meshes.new("Fulla")
        me.from_pydata(verts, [], faces)
        me.update()
        bm = bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(me)
        bm.free()
        obj = bpy.data.objects.new("Fulla", me)
        L.ensure_collection().objects.link(obj)
        L._shade(obj, 70.0)
        L._assign(obj, "MAT_DuneGrass" if i % 3 else "MAT_PineNeedles")
        parts.append(obj)
        # Algunes espigues / llavors a la punta.
        if i % 4 == 0:
            tip = base + bend_dir * bend + Vector((0, 0, h + 0.035))
            parts.append(sphere(0.014, tuple(tip), mat_name="MAT_DuneGrass", scale=(0.6, 0.6, 1.9), segments=8, rings=5))
        if i % 5 == 1:
            # Tija seca més alta amb umbel·la.
            tip2 = base + bend_dir * (bend * 0.6) + Vector((0, 0, h + 0.02))
            parts.append(cylinder(0.004, h + 0.02, tuple(base + Vector((0, 0, (h + 0.02) * 0.5))),
                                  mat_name="MAT_WoodWarm", segments=6))
            for q in range(4):
                a2 = tau * q / 4.0
                parts.append(sphere(0.018, tuple(tip2 + Vector((cos(a2), sin(a2), 0.02)) * 0.035),
                                    mat_name="MAT_DuneGrass", scale=(1.0, 1.0, 0.45), segments=8, rings=5))
    return finish_asset(parts, "HE_Weeds")


def build_paper_scatter():
    """Fulls de paper escampats, alguns corbats i arrugats (origen al terra)."""
    new_asset_scene()
    rng = random.Random(307)
    parts = []
    for i in range(7):
        cx = rng.uniform(-0.34, 0.34)
        cy = rng.uniform(-0.30, 0.30)
        yaw = rng.uniform(0, tau)
        w = 0.21 * rng.uniform(0.9, 1.05)
        d = 0.295 * rng.uniform(0.9, 1.05)
        curl = rng.uniform(-0.05, 0.05) if i > 0 else 0.09
        fold = rng.uniform(0.01, 0.035)
        lift = 0.002 + i * 0.0016

        def fn(u, v, cx=cx, cy=cy, yaw=yaw, w=w, d=d, curl=curl, fold=fold, lift=lift, i=i):
            sx = (u - 0.5) * w
            sy = (v - 0.5) * d
            # Corbament d'una cantonada + petit plec central.
            dx = sx / (w * 0.5)
            dy = sy / (d * 0.5)
            z = lift + curl * (max(0.0, dx * dy) ** 2) * 1.6 + 0.006 * sin(dx * 5.0 + i) * 0.4
            z += fold * (max(0.0, 1.0 - abs(dx) * 2.2) * (1.0 if dy > 0.0 else -1.0)) * 0.4
            x = cx + sx * cos(yaw) - sy * sin(yaw)
            y = cy + sx * sin(yaw) + sy * cos(yaw)
            return (x, y, max(0.0015, z))

        parts.append(param_shell("Full", 6, 8, fn, "MAT_Paper", thickness=0.0025, angle=80.0))
    return finish_asset(parts, "HE_PaperScatter")


def build_cable_coil():
    """Fardell de cables tirados a terra amb connector i un cap solt."""
    new_asset_scene()
    pts = []
    turns = 2.35
    steps = 34
    for k in range(steps + 1):
        t = float(k) / steps
        ang = t * turns * tau + 0.3
        rad = 0.14 + 0.085 * t + 0.018 * sin(ang * 2.7 + 0.4)
        x = cos(ang) * rad * 1.08 + 0.03 * sin(t * 7.0)
        y = sin(ang) * rad * 0.86
        z = 0.014 + 0.010 * (0.5 + 0.5 * sin(ang * 3.1 + 1.0)) + 0.012 * t
        pts.append(Vector((x, y, z)))
    # Cap solt que surt del rotlle cap a un costat.
    tail_start = pts[-1]
    for k in range(1, 9):
        t = float(k) / 8.0
        pts.append(tail_start + Vector((0.36 * t + 0.05 * sin(t * 5.0), 0.20 * t * t, -0.010 * t + 0.004 * sin(t * 9.0))))
    parts = []
    for k in range(len(pts) - 1):
        parts.append(cyl_between(pts[k], pts[k + 1], 0.0125, "MAT_PaintedMetal", 10, 0.0015, "Cable"))
    end = pts[-1]
    parts.append(box((0.055, 0.045, 0.035), (end.x + 0.02, end.y, end.z), mat_name="MAT_Rust", bevel=0.008))
    parts.append(cyl_between((end.x + 0.045, end.y, end.z), (end.x + 0.085, end.y, end.z), 0.010, "MAT_Steel", 10))
    # Una brida de plàstic subjectant el rotlle.
    parts.append(torus(0.050, 0.007, (pts[4].x, pts[4].y, pts[4].z + 0.004), rot=(radians(14), radians(8), 0),
                       mat_name="MAT_Paper", major_seg=14, minor_seg=5))
    return finish_asset(parts, "HE_CableCoil")


def build_leaning_panel():
    """Planxa ondulada torta repenjada a la paret (origen a la base, front -Y)."""
    new_asset_scene()
    p = []
    tilt = radians(11.0)
    # Planxa principal inclinada cap enrere (el cim toca la paret).
    h = 1.92
    w = 0.94
    c_y = 0.5 * h * sin(tilt) * 0.5
    p.append(box((w, 0.020, h), (0.0, c_y, 0.5 * h * cos(tilt)), rot=(-tilt, 0, radians(1.5)),
                 mat_name="MAT_StainedSteel", bevel=0.004))
    # Ondulacions verticals (costelles).
    for k in range(8):
        x = -w * 0.5 + 0.075 + k * (w - 0.15) / 7.0
        p.append(box((0.032, 0.026, h - 0.06), (x, c_y - 0.016, 0.5 * h * cos(tilt)),
                     rot=(-tilt, 0, radians(1.5)), mat_name="MAT_Rust" if k in (1, 6) else "MAT_StainedSteel",
                     bevel=0.007))
    # Travessers de fusta envellida al darrere i un de frontal a baix.
    for z, m in ((0.30, "MAT_Wood"), (1.42, "MAT_Wood")):
        p.append(box((w + 0.06, 0.035, 0.07), (0.0, z * sin(tilt) + 0.028, z * cos(tilt)), rot=(-tilt, 0, 0),
                     mat_name=m, bevel=0.008))
    p.append(box((w + 0.04, 0.028, 0.06), (0.0, 0.34 * sin(tilt) - 0.032, 0.34 * cos(tilt)),
                 rot=(-tilt, 0, radians(2.0)), mat_name="MAT_PaintedCream", bevel=0.006))
    # Cantonada doblegada / aixecada (asimetria).
    p.append(box((0.20, 0.020, 0.26), (-w * 0.5 + 0.09, c_y - 0.045, 0.62),
                 rot=(-tilt, radians(-22), radians(1.5)), mat_name="MAT_Rust", bevel=0.005))
    # Cargols i un tros de filferro.
    for x, z in ((-0.36, 0.34), (0.36, 0.34), (-0.34, 1.40), (0.34, 1.40)):
        p.append(screw((x, z * sin(tilt) - 0.038, z * cos(tilt)), "y", 0.011, 0.007, "MAT_Steel"))
    p.append(cyl_between((0.34, 0.12, 1.05), (0.26, 0.06, 0.86), 0.006, "MAT_Iron", 6))
    return finish_asset(p, "HE_LeaningPanel")


# ============================================================================
#  4b. PORTES I BANC DE FABRICACIÓ HERO (Blender, sense procedimental)
# ============================================================================

def _door_handle_face(p, hx, hz, face_y, out, lever_len=0.15, backplate=None):
    """Roseta, canya i palanca en una cara del panell (eix de la roseta = Y)."""
    y_plate = face_y + out * 0.010
    if backplate is not None:
        bw, bh = backplate
        p.append(box((bw, 0.020, bh), (hx, y_plate - out * 0.010, hz),
                     mat_name="MAT_DoorHardware", bevel=0.006))
    p.append(cylinder(0.038, 0.024, (hx, y_plate, hz), rot=(pi * 0.5, 0, 0),
                      mat_name="MAT_DoorHardware", segments=20, bevel=0.005))
    p.append(box((0.046, 0.024, 0.052), (hx, face_y + out * 0.030, hz),
                 mat_name="MAT_DoorHardware", bevel=0.006))
    p.append(box((lever_len, 0.024, 0.032),
                 (hx - lever_len * 0.40, face_y + out * 0.040, hz),
                 mat_name="MAT_DoorHardware", bevel=0.008))
    # Claus: roseta petita sota el pany.
    p.append(cylinder(0.017, 0.016, (hx, face_y + out * 0.012, hz - 0.105),
                      rot=(pi * 0.5, 0, 0), mat_name="MAT_DoorHardware",
                      segments=14, bevel=0.003))
    p.append(box((0.008, 0.014, 0.030),
                 (hx, face_y + out * 0.022, hz - 0.105),
                 mat_name="MAT_DoorHardware", bevel=0.002))


def _door_pull_handle_face(p, hx, hz, face_y, out, length=0.44):
    """Tirador vertical de doble fulla o porta gran, amb dos suports."""
    p.append(box((0.040, 0.050, length + 0.08),
                 (hx, face_y + out * 0.060, hz),
                 mat_name="MAT_DoorHardware", bevel=0.010))
    for sz in (-length * 0.34, length * 0.34):
        p.append(cylinder(0.028, 0.075,
                          (hx, face_y + out * 0.035, hz + sz),
                          rot=(pi * 0.5, 0, 0), mat_name="MAT_DoorHardware",
                          segments=16, bevel=0.004))
    p.append(cylinder(0.022, 0.016,
                      (hx, face_y + out * 0.086, hz - length * 0.48),
                      rot=(pi * 0.5, 0, 0), mat_name="MAT_DoorHardware",
                      segments=14, bevel=0.003))


def _door_hinge(p, x, z, radius=0.030, height=0.17, leaf_w=0.075, face_y=0.05):
    """Frontissa de cilindre al cantell esquerre amb pala a totes dues cares."""
    p.append(cylinder(radius, height, (x, 0.0, z),
                      mat_name="MAT_DoorHardware", segments=16, bevel=0.005))
    for face in (-1.0, 1.0):
        p.append(box((leaf_w, 0.018, height + 0.035),
                     (x + leaf_w * 0.55, face * face_y, z),
                     mat_name="MAT_DoorHardware", bevel=0.004))
        for sz in (-height * 0.32, height * 0.32):
            p.append(screw((x + leaf_w * 0.78, face * (face_y + 0.012), z + sz),
                           "y", 0.011, 0.008, "MAT_DoorHardware"))


def _door_rivet_row(p, xs, z, face_y, out, r=0.011):
    for x in xs:
        p.append(cylinder(r, 0.010, (x, face_y + out * 0.010, z),
                          rot=(pi * 0.5, 0, 0), mat_name="MAT_DoorHardware",
                          segments=10, bevel=0.002))


def build_door_wood():
    """Porta interior de fusta amb plafons en relleu, xapa i ferramenta."""
    new_asset_scene()
    p = []
    w, h = 1.20, 2.30
    slab_t = 0.060
    p.append(box((w - 0.02, slab_t, h - 0.02), (0, 0, 0),
                 mat_name="MAT_DoorPanel", bevel=0.012, segs=2))
    for face in (-1.0, 1.0):
        out = face
        y_frame = face * (slab_t * 0.5 + 0.010)
        # Bastiments: muntants i travessers en relleu.
        for sx in (-1.0, 1.0):
            p.append(box((0.115, 0.022, h - 0.07),
                         (sx * (w * 0.5 - 0.075), y_frame, 0.0),
                         mat_name="MAT_DoorPanel", bevel=0.006))
        for sz in (-1.0, 1.0):
            p.append(box((w - 0.10, 0.022, 0.115),
                         (0.0, y_frame, sz * (h * 0.5 - 0.075)),
                         mat_name="MAT_DoorPanel", bevel=0.006))
        p.append(box((w - 0.10, 0.022, 0.090),
                     (0.0, y_frame, -0.06),
                     mat_name="MAT_DoorPanel", bevel=0.006))
        p.append(box((w - 0.10, 0.022, 0.075),
                     (0.0, y_frame, -h * 0.5 + 0.24),
                     mat_name="MAT_DoorPanel", bevel=0.006))
        # Quatre plafons amb el camp interior aixecat.
        for sx in (-0.255, 0.255):
            for cz, ph in ((0.51, 0.78), (-0.66, 0.62)):
                p.append(box((0.380, 0.020, ph),
                             (sx, y_frame + out * 0.014, cz),
                             mat_name="MAT_DoorPanel", bevel=0.008))
                p.append(box((0.295, 0.015, ph - 0.145),
                             (sx, y_frame + out * 0.030, cz),
                             mat_name="MAT_DoorPanel", bevel=0.006))
        # Xapa de peu i ferramenta.
        kick_h = 0.17
        face_y = y_frame + out * 0.022
        p.append(box((w * 0.80, 0.018, kick_h),
                     (0.0, face_y + out * 0.010, -h * 0.5 + kick_h * 0.5 + 0.055),
                     mat_name="MAT_DoorHardware", bevel=0.005))
        _door_handle_face(p, 0.405, -0.03, y_frame + out * 0.020, out,
                          lever_len=0.15)
        # Frontisses (tres) i cargols.
        for hz in (-0.78, 0.0, 0.78):
            _door_hinge(p, -w * 0.5 + 0.015, hz, radius=0.028, height=0.17,
                        leaf_w=0.075, face_y=abs(y_frame) + 0.004)
        # Detall de cornisa superior.
        p.append(box((w - 0.06, 0.034, 0.050),
                     (0.0, face_y, h * 0.5 - 0.045),
                     mat_name="MAT_DoorPanel", bevel=0.008))
    return finish_asset(p, "HE_DoorWood")


def build_door_grand():
    """Porta doble de fusta noble per a església, ajuntament o motel."""
    new_asset_scene()
    p = []
    w, h = 2.20, 2.80
    slab_t = 0.070
    leaf_w = (w - 0.03) * 0.5
    p.append(box((0.055, 0.105, h - 0.10), (0.0, 0.0, 0.0),
                 mat_name="MAT_DoorPanel", bevel=0.012))
    for leaf in (-1.0, 1.0):
        cx = leaf * (leaf_w * 0.5 + 0.015)
        p.append(box((leaf_w, slab_t, h - 0.02), (cx, 0, 0),
                     mat_name="MAT_DoorPanel", bevel=0.014, segs=2))
        for face in (-1.0, 1.0):
            out = face
            y_frame = face * (slab_t * 0.5 + 0.012)
            # Muntants i travessers de la fulla.
            for sx in (-1.0, 1.0):
                p.append(box((0.13, 0.024, h - 0.14),
                             (cx + sx * (leaf_w * 0.5 - 0.085), y_frame, 0.0),
                             mat_name="MAT_DoorPanel", bevel=0.007))
            for sz in (-1.0, 1.0):
                p.append(box((leaf_w - 0.12, 0.024, 0.13),
                             (cx, y_frame, sz * (h * 0.5 - 0.085)),
                             mat_name="MAT_DoorPanel", bevel=0.007))
            p.append(box((leaf_w - 0.12, 0.024, 0.11),
                         (cx, y_frame, -0.04),
                         mat_name="MAT_DoorPanel", bevel=0.007))
            # Plafons grans amb flautat vertical al camp superior.
            p.append(box((leaf_w - 0.27, 0.022, 1.04),
                         (cx, y_frame + out * 0.014, 0.55),
                         mat_name="MAT_DoorPanel", bevel=0.010))
            p.append(box((leaf_w - 0.35, 0.014, 0.92),
                         (cx, y_frame + out * 0.030, 0.55),
                         mat_name="MAT_DoorPanel", bevel=0.006))
            for fx in (-0.16, 0.0, 0.16):
                p.append(box((0.045, 0.014, 0.74),
                             (cx + fx * leaf_w, y_frame + out * 0.041, 0.55),
                             mat_name="MAT_DoorPanel", bevel=0.005))
            p.append(box((leaf_w - 0.27, 0.022, 0.88),
                         (cx, y_frame + out * 0.014, -0.75),
                         mat_name="MAT_DoorPanel", bevel=0.010))
            p.append(box((leaf_w - 0.35, 0.014, 0.76),
                         (cx, y_frame + out * 0.030, -0.75),
                         mat_name="MAT_DoorPanel", bevel=0.006))
            # Xapa de peu ample i tirador vertical.
            face_y = y_frame + out * 0.012
            p.append(box((leaf_w * 0.78, 0.020, 0.20),
                         (cx, face_y + out * 0.010, -h * 0.5 + 0.155),
                         mat_name="MAT_DoorHardware", bevel=0.006))
            hx = cx - leaf * 0.36 * leaf_w
            _door_pull_handle_face(p, hx, -0.10, y_frame + out * 0.024, out,
                                   length=0.46)
            # Frontissa al cantell exterior.
            for hz in (-0.90, 0.0, 0.90):
                _door_hinge(p, leaf * (leaf_w + 0.01), hz, radius=0.034,
                            height=0.20, leaf_w=0.085,
                            face_y=abs(y_frame) + 0.004)
            # Motllura de coronació.
            p.append(box((leaf_w - 0.05, 0.040, 0.060),
                         (cx, face_y, h * 0.5 - 0.060),
                         mat_name="MAT_DoorPanel", bevel=0.010))
    return finish_asset(p, "HE_DoorGrand")


def build_door_metal():
    """Porta metàl·lica industrial amb finestreta armada, reforços i reblons."""
    new_asset_scene()
    p = []
    w, h = 2.00, 2.40
    slab_t = 0.080
    p.append(box((w - 0.02, slab_t, h - 0.02), (0, 0, 0),
                 mat_name="MAT_DoorPanel", bevel=0.016, segs=2))
    for face in (-1.0, 1.0):
        out = face
        y_frame = face * (slab_t * 0.5 + 0.010)
        # Marc metàl·lic perimetral.
        for sx in (-1.0, 1.0):
            p.append(box((0.11, 0.024, h - 0.10),
                         (sx * (w * 0.5 - 0.085), y_frame, 0.0),
                         mat_name="MAT_DoorPanel", bevel=0.008))
        for sz in (-1.0, 1.0):
            p.append(box((w - 0.12, 0.024, 0.11),
                         (0.0, y_frame, sz * (h * 0.5 - 0.085)),
                         mat_name="MAT_DoorPanel", bevel=0.008))
        # Reforços horitzontals.
        for rz in (-0.62, 0.02, 0.64):
            if abs(rz - 0.64) < 0.05:
                # El reforç superior es parteix al voltant de la finestreta.
                for sx in (-1.0, 1.0):
                    p.append(box((0.60, 0.018, 0.065),
                                 (sx * 0.64, y_frame + out * 0.012, rz),
                                 mat_name="MAT_DoorPanel", bevel=0.006))
            else:
                p.append(box((w - 0.28, 0.018, 0.065),
                             (0.0, y_frame + out * 0.012, rz),
                             mat_name="MAT_DoorPanel", bevel=0.006))
        # Finestreta amb vidre brut i cargols.
        p.append(box((0.54, 0.028, 0.34),
                     (0.0, y_frame + out * 0.010, 0.63),
                     mat_name="MAT_DoorPanel", bevel=0.008))
        p.append(box((0.43, 0.018, 0.23),
                     (0.0, y_frame + out * 0.025, 0.63),
                     mat_name="MAT_GlassDirty", bevel=0.004))
        for sx in (-0.20, 0.20):
            for sz in (-0.11, 0.11):
                p.append(cylinder(0.014, 0.016,
                                  (sx, y_frame + out * 0.034, 0.63 + sz),
                                  rot=(pi * 0.5, 0, 0),
                                  mat_name="MAT_DoorHardware", segments=10,
                                  bevel=0.003))
        # Reblons del marc.
        _door_rivet_row(p, (-0.83, -0.55, -0.28, 0.0, 0.28, 0.55, 0.83),
                        0.98, y_frame, out, 0.012)
        _door_rivet_row(p, (-0.83, -0.55, -0.28, 0.0, 0.28, 0.55, 0.83),
                        -0.98, y_frame, out, 0.012)
        for sx in (-0.83, 0.83):
            for rz in (-0.68, -0.34, 0.0, 0.34, 0.68):
                p.append(cylinder(0.012, 0.010,
                                  (sx, y_frame + out * 0.012, rz),
                                  rot=(pi * 0.5, 0, 0),
                                  mat_name="MAT_DoorHardware", segments=10,
                                  bevel=0.002))
        # Xapa de peu i rovell als baixos.
        p.append(box((w - 0.30, 0.018, 0.22),
                     (0.0, y_frame + out * 0.024, -h * 0.5 + 0.17),
                     mat_name="MAT_Steel", bevel=0.006))
        p.append(box((0.32, 0.010, 0.20),
                     (0.68, y_frame + out * 0.016, -0.72),
                     mat_name="MAT_Rust", bevel=0.004))
        p.append(box((0.24, 0.010, 0.26),
                     (-0.72, y_frame + out * 0.014, -0.50),
                     mat_name="MAT_Rust", bevel=0.004))
        # Maneta industrial robusta.
        _door_handle_face(p, 0.72, -0.05, y_frame + out * 0.022, out,
                          lever_len=0.18, backplate=(0.11, 0.30))
        # Frontisses pesades.
        for hz in (-0.82, 0.0, 0.82):
            _door_hinge(p, -w * 0.5 + 0.020, hz, radius=0.052, height=0.24,
                        leaf_w=0.110, face_y=abs(y_frame) + 0.006)
    return finish_asset(p, "HE_DoorMetal")


def build_door_heavy():
    """Porta pesant de vaixell/fàbrica amb ull de bou, barrots i volant."""
    new_asset_scene()
    p = []
    w, h = 3.20, 3.00
    slab_t = 0.110
    p.append(box((w - 0.02, slab_t, h - 0.02), (0, 0, 0),
                 mat_name="MAT_DoorPanel", bevel=0.020, segs=2))
    for face in (-1.0, 1.0):
        out = face
        y_frame = face * (slab_t * 0.5 + 0.014)
        # Marc gruixut perimetral.
        for sx in (-1.0, 1.0):
            p.append(box((0.18, 0.032, h - 0.10),
                         (sx * (w * 0.5 - 0.12), y_frame, 0.0),
                         mat_name="MAT_DoorPanel", bevel=0.010))
        for sz in (-1.0, 1.0):
            p.append(box((w - 0.16, 0.032, 0.18),
                         (0.0, y_frame, sz * (h * 0.5 - 0.12)),
                         mat_name="MAT_DoorPanel", bevel=0.010))
        # Barrots creuats (un de vertical a baix i dos d'horizontals).
        p.append(box((0.18, 0.030, 1.90),
                     (0.0, y_frame + out * 0.014, -0.45),
                     mat_name="MAT_DoorPanel", bevel=0.010))
        for rz in (-0.52, -1.20, 0.46):
            p.append(box((w - 0.34, 0.026, 0.15),
                         (0.0, y_frame + out * 0.016, rz),
                         mat_name="MAT_DoorPanel", bevel=0.008))
        # Plafons rebaixats.
        for sx in (-0.94, 0.94):
            p.append(box((1.18, 0.020, 0.80),
                         (sx, y_frame + out * 0.014, 0.86),
                         mat_name="MAT_DoorPanel", bevel=0.010))
            p.append(box((1.18, 0.020, 0.48),
                         (sx, y_frame + out * 0.014, -0.86),
                         mat_name="MAT_DoorPanel", bevel=0.010))
        # Ull de bou amb anella i vidre.
        p.append(cylinder(0.27, 0.065, (0.0, y_frame + out * 0.032, 0.86),
                          rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel",
                          segments=32, bevel=0.008))
        p.append(cylinder(0.195, 0.075, (0.0, y_frame + out * 0.038, 0.86),
                          rot=(pi * 0.5, 0, 0), mat_name="MAT_GlassDirty",
                          segments=28, bevel=0.004))
        for k in range(8):
            ang = tau * float(k) / 8.0
            p.append(cylinder(0.016, 0.020,
                              (cos(ang) * 0.232, y_frame + out * 0.066,
                               0.86 + sin(ang) * 0.232),
                              rot=(pi * 0.5, 0, 0),
                              mat_name="MAT_DoorHardware", segments=10,
                              bevel=0.003))
        # Reblons grans del marc i dels barrots.
        _door_rivet_row(p, (-1.35, -0.90, -0.45, 0.0, 0.45, 0.90, 1.35),
                        1.32, y_frame, out, 0.016)
        _door_rivet_row(p, (-1.35, -0.90, -0.45, 0.0, 0.45, 0.90, 1.35),
                        -1.32, y_frame, out, 0.016)
        for sx in (-1.38, 1.38):
            for rz in (-1.05, -0.55, 0.0, 0.55, 1.05):
                p.append(cylinder(0.015, 0.012,
                                  (sx, y_frame + out * 0.016, rz),
                                  rot=(pi * 0.5, 0, 0),
                                  mat_name="MAT_DoorHardware", segments=10,
                                  bevel=0.003))
        # Tanca de seguretat horitzontal amb volant/maneta.
        p.append(box((w - 0.46, 0.030, 0.11),
                     (0.0, y_frame + out * 0.038, 0.06),
                     mat_name="MAT_Iron", bevel=0.010))
        p.append(cylinder(0.095, 0.070,
                          (0.95, y_frame + out * 0.060, 0.06),
                          rot=(pi * 0.5, 0, 0), mat_name="MAT_DoorHardware",
                          segments=20, bevel=0.008))
        p.append(box((0.38, 0.028, 0.052),
                     (0.78, y_frame + out * 0.095, 0.06),
                     mat_name="MAT_DoorHardware", bevel=0.010))
        p.append(box((0.060, 0.036, 0.20),
                     (0.62, y_frame + out * 0.100, 0.06),
                     mat_name="MAT_DoorHardware", bevel=0.010))
        # Franges grogues de perill a la part baixa.
        for sx in (-0.78, -0.26, 0.26, 0.78):
            p.append(box((0.16, 0.015, 0.35),
                         (sx, y_frame + out * 0.026, -1.22),
                         rot=(0, radians(32), 0),
                         mat_name="MAT_YellowPaint", bevel=0.004))
        # Rovell a les cantonades inferiors.
        p.append(box((0.42, 0.012, 0.30),
                     (-1.25, y_frame + out * 0.022, -1.18),
                     mat_name="MAT_Rust", bevel=0.005))
        p.append(box((0.50, 0.012, 0.26),
                     (1.22, y_frame + out * 0.022, 1.12),
                     mat_name="MAT_Rust", bevel=0.005))
        # Frontisses molt pesades.
        for hz in (-1.02, 0.0, 1.02):
            _door_hinge(p, -w * 0.5 + 0.035, hz, radius=0.078, height=0.32,
                        leaf_w=0.160, face_y=abs(y_frame) + 0.008)
    return finish_asset(p, "HE_DoorHeavy")


def build_manhole_hatch():
    """Tapa de clavegueram de ferro colat amb anella, relleu i nansa."""
    new_asset_scene()
    p = []
    p.append(cylinder(0.500, 0.080, (0, 0, 0), rot=(pi * 0.5, 0, 0),
                      mat_name="MAT_DoorPanel", segments=40, bevel=0.010))
    for face in (-1.0, 1.0):
        out = face
        y_face = face * 0.042
        p.append(torus(0.445, 0.026, (0, y_face + out * 0.004, 0),
                       rot=(pi * 0.5, 0, 0), mat_name="MAT_DoorHardware",
                       major_seg=36, minor_seg=8))
        p.append(torus(0.310, 0.014, (0, y_face + out * 0.002, 0),
                       rot=(pi * 0.5, 0, 0), mat_name="MAT_DoorPanel",
                       major_seg=32, minor_seg=6))
        # Relleu de rombes/barres radials.
        for k in range(8):
            ang = tau * float(k) / 8.0 + 0.2
            p.append(box((0.26, 0.016, 0.040),
                         (cos(ang) * 0.205, y_face + out * 0.008,
                          sin(ang) * 0.205),
                         rot=(0, -ang, 0), mat_name="MAT_DoorPanel",
                         bevel=0.005))
        for k in range(12):
            ang = tau * float(k) / 12.0
            p.append(cylinder(0.012, 0.012,
                              (cos(ang) * 0.405, y_face + out * 0.020,
                               sin(ang) * 0.405),
                              rot=(pi * 0.5, 0, 0), mat_name="MAT_DoorHardware",
                              segments=10, bevel=0.002))
        # Nansa en U i suports.
        p.append(box((0.20, 0.022, 0.038),
                     (0.0, y_face + out * 0.045, 0.03),
                     mat_name="MAT_DoorHardware", bevel=0.006))
        for sx in (-0.075, 0.075):
            p.append(box((0.032, 0.030, 0.075),
                         (sx, y_face + out * 0.028, 0.03),
                         mat_name="MAT_DoorHardware", bevel=0.005))
        # Taques de rovell i osques del ferro.
        p.append(box((0.22, 0.010, 0.11),
                     (-0.16, y_face + out * 0.014, -0.20),
                     rot=(0, radians(24), 0), mat_name="MAT_Rust", bevel=0.003))
        p.append(box((0.16, 0.010, 0.09),
                     (0.20, y_face + out * 0.014, 0.23),
                     rot=(0, radians(-18), 0), mat_name="MAT_Rust", bevel=0.003))
    return finish_asset(p, "HE_ManholeHatch")


def build_crafting_bench():
    """Banc de fabricació del mercat: taula de fusta, prestatgeria, tauler
    d'eines, cargols, manyoc de premsa, llum de treball i endolls."""
    new_asset_scene()
    p = []
    # Tauler de la taula fet de posts (X = amplada, Y = profunditat; front a -Y).
    for i in range(5):
        y = -0.34 + float(i) * 0.17
        p.append(box((1.90 if i != 2 else 1.88, 0.158, 0.090),
                     (0.0, y, 0.950), mat_name="MAT_Plywood", bevel=0.012))
    p.append(box((1.92, 0.070, 0.080), (0.0, -0.385, 0.865),
                 mat_name="MAT_Wood", bevel=0.010))
    p.append(box((1.92, 0.070, 0.080), (0.0, 0.385, 0.865),
                 mat_name="MAT_Wood", bevel=0.010))
    for sx in (-0.86, 0.86):
        p.append(box((0.095, 0.075, 0.080), (sx, 0.0, 0.865),
                     mat_name="MAT_Wood", bevel=0.010))
    # Potes, travessers i prestatge inferior.
    for sx in (-0.82, 0.82):
        for sy in (-0.32, 0.32):
            p.append(box((0.105, 0.105, 0.900), (sx, sy, 0.450),
                         mat_name="MAT_Wood", bevel=0.012, segs=2))
            p.append(box((0.135, 0.135, 0.050), (sx, sy, 0.025),
                         mat_name="MAT_Rust", bevel=0.008))
            p.append(box((0.125, 0.125, 0.060), (sx, sy, 0.865),
                         mat_name="MAT_Iron", bevel=0.008))
    for sy in (-0.32, 0.32):
        p.append(box((1.66, 0.070, 0.065), (0.0, sy, 0.300),
                     mat_name="MAT_Wood", bevel=0.010))
    for sx in (-0.82, 0.82):
        p.append(box((0.070, 0.66, 0.065), (sx, 0.0, 0.300),
                     mat_name="MAT_Wood", bevel=0.010))
    for i in range(4):
        p.append(box((1.70, 0.158, 0.045), (0.0, -0.255 + float(i) * 0.17, 0.352),
                     mat_name="MAT_Plywood", bevel=0.008))
    # Objectes al prestatge inferior: caixa d'eines, pot de greix i drap.
    p.append(box((0.46, 0.28, 0.040), (-0.46, 0.05, 0.395),
                 mat_name="MAT_Wood", bevel=0.008))
    p.append(box((0.42, 0.24, 0.11), (-0.46, 0.05, 0.47),
                 mat_name="MAT_PaintedMetal", bevel=0.012))
    p.append(box((0.08, 0.27, 0.025), (-0.46, 0.05, 0.54),
                 mat_name="MAT_Steel", bevel=0.006))
    p.append(cylinder(0.080, 0.22, (0.22, -0.16, 0.49),
                      mat_name="MAT_Rust", segments=18, bevel=0.010))
    p.append(cylinder(0.035, 0.055, (0.22, -0.16, 0.63),
                      mat_name="MAT_Steel", segments=14, bevel=0.006))
    p.append(box((0.34, 0.24, 0.035), (0.55, 0.08, 0.395),
                 rot=(0, radians(4), radians(-6)),
                 mat_name="MAT_Canvas", bevel=0.012))
    p.append(box((0.28, 0.20, 0.028), (0.55, 0.09, 0.425),
                 rot=(0, radians(-4), radians(9)),
                 mat_name="MAT_Canvas", bevel=0.010))
    # Tauler d'eines posterior (front cap al jugador, -Y).
    p.append(box((1.92, 0.065, 1.08), (0.0, 0.385, 1.520),
                 mat_name="MAT_Wood", bevel=0.012, segs=2))
    p.append(box((1.78, 0.024, 0.94), (0.0, 0.342, 1.520),
                 mat_name="MAT_Plywood", bevel=0.006))
    for sx in (-0.92, 0.92):
        p.append(box((0.070, 0.100, 1.12), (sx, 0.385, 1.520),
                     mat_name="MAT_Wood", bevel=0.010))
    p.append(box((1.96, 0.120, 0.060), (0.0, 0.375, 2.085),
                 mat_name="MAT_Wood", bevel=0.010))
    # Cargols i tatxes del tauler.
    for ix in range(10):
        for iz in range(2):
            p.append(cylinder(0.010, 0.010,
                              (-0.81 + float(ix) * 0.18, 0.326,
                               1.19 + float(iz) * 0.68),
                              rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel",
                              segments=8))
    # Eines penjades: martell, clau anglesa, serra i tornavís.
    # Martell.
    p.append(box((0.044, 0.044, 0.34), (-0.64, 0.300, 1.48),
                 rot=(0, radians(7), 0), mat_name="MAT_Wood", bevel=0.008))
    p.append(box((0.17, 0.065, 0.080), (-0.62, 0.292, 1.68),
                 rot=(0, radians(7), 0), mat_name="MAT_Steel", bevel=0.012))
    p.append(box((0.045, 0.045, 0.070), (-0.745, 0.292, 1.68),
                 rot=(0, radians(7), 0), mat_name="MAT_Rust", bevel=0.006))
    # Clau anglesa.
    p.append(box((0.036, 0.030, 0.42), (-0.34, 0.292, 1.50),
                 rot=(0, radians(-4), 0), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((0.095, 0.032, 0.070), (-0.35, 0.292, 1.73),
                 mat_name="MAT_Steel", bevel=0.010))
    p.append(box((0.095, 0.032, 0.055), (-0.33, 0.292, 1.28),
                 mat_name="MAT_Steel", bevel=0.010))
    p.append(box((0.040, 0.036, 0.045), (-0.385, 0.292, 1.745),
                 mat_name="MAT_Steel", bevel=0.005))
    p.append(box((0.036, 0.036, 0.040), (-0.30, 0.292, 1.28),
                 mat_name="MAT_Steel", bevel=0.005))
    # Serra de mà.
    p.append(box((0.78, 0.016, 0.105), (0.06, 0.300, 1.67),
                 rot=(0, 0, radians(-2)), mat_name="MAT_Steel", bevel=0.004))
    for k in range(18):
        p.append(box((0.024, 0.014, 0.024),
                     (-0.30 + float(k) * 0.040, 0.300, 1.615),
                     rot=(0, 0, radians(45)), mat_name="MAT_Steel",
                     bevel=0.002))
    p.append(box((0.22, 0.050, 0.15), (0.50, 0.292, 1.66),
                 rot=(0, 0, radians(-4)), mat_name="MAT_Plywood", bevel=0.014))
    # Tornavís penjats en filera.
    for k in range(4):
        sx = 0.20 + float(k) * 0.145
        handle_mat = "MAT_Rust" if k % 2 == 0 else "MAT_YellowPaint"
        p.append(box((0.055, 0.050, 0.125), (sx, 0.300, 1.55),
                     mat_name=handle_mat, bevel=0.012))
        p.append(cylinder(0.012, 0.21, (sx, 0.300, 1.36),
                          mat_name="MAT_Steel", segments=12, bevel=0.002))
        p.append(box((0.032, 0.020, 0.030), (sx, 0.300, 1.255),
                     mat_name="MAT_Steel", bevel=0.004))
    # Paper d'instruccions clavat al tauler.
    p.append(box((0.20, 0.008, 0.26), (-0.07, 0.322, 1.47),
                 rot=(0, radians(-2), 0), mat_name="MAT_Paper", bevel=0.003))
    for k in range(5):
        p.append(box((0.145, 0.004, 0.012),
                     (-0.07, 0.316, 1.55 - float(k) * 0.038),
                     mat_name="MAT_Steel", bevel=0.001))
    p.append(cylinder(0.014, 0.020, (-0.07, 0.308, 1.60),
                      rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel",
                      segments=10, bevel=0.003))
    # Escriptori: cargols, premsa, caixa d'eines i una peça a mig desmuntar.
    for k in range(8):
        p.append(cylinder(0.016, 0.045,
                          (-0.70 + float(k) * 0.085, -0.10 + float(k % 2) * 0.07, 1.018),
                          mat_name="MAT_Steel", segments=10, bevel=0.003))
    p.append(box((0.42, 0.26, 0.16), (0.58, 0.03, 1.075),
                 mat_name="MAT_Rust", bevel=0.018))
    p.append(box((0.44, 0.28, 0.045), (0.58, 0.03, 1.170),
                 mat_name="MAT_PaintedMetal", bevel=0.010))
    p.append(box((0.10, 0.045, 0.035), (0.58, 0.03, 1.205),
                 mat_name="MAT_Steel", bevel=0.006))
    for sx in (0.39, 0.77):
        p.append(box((0.035, 0.035, 0.065), (sx, -0.10, 1.13),
                     mat_name="MAT_Steel", bevel=0.006))
    # Premsa de banc al costat esquerre.
    p.append(box((0.25, 0.24, 0.06), (-0.76, -0.24, 1.04),
                 mat_name="MAT_Rust", bevel=0.010))
    p.append(box((0.20, 0.17, 0.22), (-0.76, -0.25, 1.16),
                 mat_name="MAT_Gunmetal", bevel=0.014))
    p.append(box((0.18, 0.05, 0.18), (-0.76, -0.35, 1.16),
                 mat_name="MAT_Steel", bevel=0.012))
    p.append(cylinder(0.030, 0.36, (-0.76, -0.36, 1.27),
                      mat_name="MAT_Steel", segments=14, bevel=0.005))
    p.append(bar3((-0.95, -0.36, 1.27), (-0.57, -0.36, 1.27), 0.026, 0.026,
                  "MAT_Steel", 0.004, "ManyocPremsa"))
    p.append(cylinder(0.038, 0.10, (-0.76, -0.40, 1.16),
                      rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel",
                      segments=16, bevel=0.006))
    # Peça metàl·lica a mig desmuntar i drap.
    p.append(cylinder(0.022, 0.48, (-0.22, 0.05, 1.045),
                      rot=(0, pi * 0.5, 0), mat_name="MAT_Iron",
                      segments=14, bevel=0.004))
    p.append(box((0.19, 0.09, 0.095), (-0.30, 0.05, 1.060),
                 mat_name="MAT_Gunmetal", bevel=0.012))
    p.append(box((0.10, 0.06, 0.045), (-0.14, 0.05, 1.035),
                 mat_name="MAT_Rust", bevel=0.008))
    p.append(box((0.24, 0.18, 0.015), (-0.05, -0.22, 1.004),
                 rot=(0, radians(14), 0), mat_name="MAT_Canvas", bevel=0.006))
    # Llum de treball penjant amb pantalla metàl·lica i bombeta càlida.
    lamp_x, lamp_y = 0.0, -0.10
    p.append(cylinder(0.014, 0.42, (lamp_x, lamp_y, 2.30),
                      mat_name="MAT_Steel", segments=12))
    p.append(lathe([(0.045, 0.0), (0.075, 0.020), (0.175, 0.155), (0.195, 0.180)],
                   mat_name="MAT_PaintedMetal", segments=24,
                   loc=(lamp_x, lamp_y, 2.06), name="PantallaLlum"))
    p.append(sphere(0.060, (lamp_x, lamp_y, 2.045), mat_name="MAT_AmberLight",
                    segments=16, rings=8))
    p.append(cylinder(0.030, 0.030, (lamp_x, lamp_y, 2.235),
                      mat_name="MAT_Steel", segments=12, bevel=0.004))
    # Caixa elèctrica i cablejat a la paret del darrere.
    p.append(box((0.18, 0.055, 0.22), (0.72, 0.415, 1.44),
                 mat_name="MAT_PaintedMetal", bevel=0.012))
    p.append(cylinder(0.018, 0.080, (0.72, 0.44, 2.05),
                      mat_name="MAT_Steel", segments=12, bevel=0.004))
    p.append(cyl_between((0.72, 0.43, 2.05), (0.0, 0.42, 2.30), 0.012,
                         "MAT_BlackPaint", 10, 0.002, "Cable"))
    return finish_asset(p, "HE_CraftingBench")


# ============================================================================
#  5. VARIANTS (3 per família repetida: trons de l'església i caixes de l'hospital)
# ============================================================================

def import_glb_first_mesh(path):
    L.new_scene()
    bpy.ops.import_scene.gltf(filepath=path)
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    if not meshes:
        raise RuntimeError("Cap malla importada de %s" % path)
    obj = meshes[0]
    if obj.parent is not None:
        mw = obj.matrix_world.copy()
        obj.parent = None
        obj.matrix_world = mw
    for o in list(bpy.context.scene.objects):
        if o is not obj:
            bpy.data.objects.remove(o, do_unlink=True)
    L._link_to_export(obj)
    L._set_active(obj)
    try:
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    except Exception as exc:
        print("WARN transform_apply import:", exc)
    return obj


def build_pew_variants():
    L.ROOT = CHURCH_ROOT
    base = os.path.join(CHURCH_ROOT, "CH_Pew.glb")

    # --- CH_PewBook: llibres i fulletó al prestatge -------------------------
    obj = import_glb_first_mesh(base)
    p = []
    books = [(-0.92, "MAT_ChurchFabricRed", (0.16, 0.21, 0.045), 0.09),
             (-0.70, "MAT_ChurchFabricPurple", (0.13, 0.18, 0.035), -0.06),
             (0.58, "MAT_Leather", (0.17, 0.22, 0.050), 0.04)]
    for x, cover, (w, d, h), yaw in books:
        p.append(box((w, d, h), (x, 0.425, 0.872 + h * 0.5), rot=(0, 0, yaw), mat_name=cover, bevel=0.008))
        p.append(box((w - 0.022, d - 0.024, h - 0.014), (x, 0.425, 0.872 + h * 0.5), rot=(0, 0, yaw),
                     mat_name="MAT_Paper", bevel=0.003))
        p.append(box((0.010, d + 0.004, h + 0.002), (x + w * 0.45, 0.425, 0.872 + h * 0.5), rot=(0, 0, yaw),
                     mat_name=cover, bevel=0.003))
    # Fulletó obert sobre el seient.
    p.append(box((0.19, 0.26, 0.010), (0.55, -0.075, 0.545), rot=(radians(-8), 0, radians(14)),
                 mat_name="MAT_Paper", bevel=0.004))
    p.append(box((0.19, 0.26, 0.010), (0.735, -0.030, 0.536), rot=(radians(-4), 0, radians(-10)),
                 mat_name="MAT_Paper", bevel=0.004))
    finish_asset([obj] + p, "CH_PewBook")

    # --- CH_PewWorn: genollera vençuda, tauló aixecat i drap amb plecs -------
    obj = import_glb_first_mesh(base)
    p = []
    # Tauló del respatller desencaixat (tort).
    p.append(box((1.05, 0.045, 0.125), (-0.78, 0.305, 0.985), rot=(radians(-6), radians(4.5), radians(1.5)),
                 mat_name="MAT_ChurchOakWorn", bevel=0.016))
    # Esquerdes / peces fosques als seients.
    for x, yaw in ((-0.62, 0.02), (0.42, -0.03)):
        p.append(box((0.62, 0.020, 0.006), (x, -0.185, 0.578), rot=(radians(-2), 0, yaw),
                     mat_name="MAT_ChurchOakWorn", bevel=0.001))
    # Drap vermell amb plecs penjant del respatller.
    def fold_fn(u, v):
        x = -0.15 + (u - 0.5) * 0.62
        z = 1.095 - v * 0.40
        y = 0.325 + 0.055 * (v ** 0.8) + 0.026 * sin(u * pi * 5.0 + 0.5) * (0.35 + 0.65 * v)
        y += 0.012 * sin(u * 12.0 + v * 3.0) * v
        return (x, y, z + 0.018 * v * sin(u * 7.0))
    p.append(param_shell("DrapPew", 16, 10, fold_fn, "MAT_ChurchFabricRed", thickness=0.012, angle=80.0))
    finish_asset([obj] + p, "CH_PewWorn")

    # --- CH_PewTorn: taulons trencats i restes de fusta -----------------------
    obj = import_glb_first_mesh(base)
    p = []
    p.append(box((0.08, 0.075, 0.92), (1.26, -0.02, 0.78), rot=(radians(3), radians(-16), radians(-9)),
                 mat_name="MAT_ChurchOakWorn", bevel=0.014))
    p.append(box((0.95, 0.050, 0.070), (0.90, -0.02, 0.86), rot=(radians(8), radians(14), radians(-4)),
                 mat_name="MAT_ChurchOakWorn", bevel=0.014))
    p.append(box((0.055, 0.055, 0.58), (-1.22, 0.14, 0.78), rot=(radians(-8), radians(12), radians(5)),
                 mat_name="MAT_ChurchOakWorn", bevel=0.012))
    p.append(box((0.42, 0.16, 0.060), (0.98, -0.20, 0.535), rot=(radians(-2), radians(5), radians(16)),
                 mat_name="MAT_ChurchOak", bevel=0.016))
    # Drap de lli caigut sobre la cantonada trencada.
    def torn_fn(u, v):
        x = 0.55 + (u - 0.5) * 0.52
        z = 0.99 - v * 0.50
        y = 0.335 + 0.050 * (v ** 0.9) + 0.028 * sin(u * pi * 4.0 + 1.0) * (0.3 + 0.7 * v)
        return (x, y, z + 0.015 * v * sin(u * 8.0))
    p.append(param_shell("DrapTorn", 14, 9, torn_fn, "MAT_ChurchLinen", thickness=0.012, angle=80.0))
    # Papers i un tros de llista de bronze a terra.
    p.append(box((0.16, 0.22, 0.006), (1.38, -0.32, 0.012), rot=(radians(2), 0, radians(24)),
                 mat_name="MAT_Paper", bevel=0.002))
    p.append(box((0.11, 0.15, 0.005), (1.20, -0.42, 0.018), rot=(radians(-3), radians(12), radians(-18)),
                 mat_name="MAT_Paper", bevel=0.002))
    p.append(box((0.24, 0.035, 0.014), (1.30, -0.26, 0.12), rot=(radians(12), 0, radians(32)),
                 mat_name="MAT_ChurchBronze", bevel=0.006))
    finish_asset([obj] + p, "CH_PewTorn")


def build_crate_variants():
    L.ROOT = HOSPITAL_ROOT
    # --- BH_CrateOpen: caixa de fusta oberta amb solapes i contingut ---------
    new_asset_scene()
    p = []
    # Marc de fusta i llistons.
    for sx in (-0.50, 0.50):
        for sy in (-0.31, 0.31):
            p.append(box((0.07, 0.07, 0.62), (sx, sy, 0.31), mat_name="MAT_Plywood", bevel=0.010))
    for z in (0.10, 0.34, 0.58):
        for sx in (-0.50, 0.50):
            p.append(box((0.035, 0.66, 0.10), (sx, 0, z), mat_name="MAT_Plywood", bevel=0.008))
        for sy in (-0.32, 0.32):
            p.append(box((1.02, 0.035, 0.10), (0, sy, z), mat_name="MAT_Plywood", bevel=0.008))
    p.append(box((1.00, 0.62, 0.035), (0, 0, 0.035), mat_name="MAT_Plywood", bevel=0.008))
    # Fons i laterals amb escletxes.
    # Solapes obertes cap enfora (tortes).
    p.append(box((0.98, 0.36, 0.030), (0, -0.53, 0.66), rot=(radians(52), 0, radians(-4)),
                 mat_name="MAT_Cardboard", bevel=0.008))
    p.append(box((0.98, 0.36, 0.030), (0, 0.50, 0.64), rot=(radians(-38), 0, radians(3)),
                 mat_name="MAT_Cardboard", bevel=0.008))
    p.append(box((0.34, 0.58, 0.030), (-0.61, 0, 0.63), rot=(0, radians(-46), radians(2)),
                 mat_name="MAT_Cardboard", bevel=0.008))
    # Contingut: paper de farciment i material sanitari.
    for i in range(6):
        p.append(box((0.34, 0.30, 0.06), (-0.26 + (i % 3) * 0.26, -0.12 + (i // 3) * 0.24, 0.44 + 0.02 * (i % 2)),
                     rot=(0, radians((i % 3 - 1) * 7), radians((i % 2) * 12 - 6)),
                     mat_name="MAT_Paper", bevel=0.03))
    for i in range(3):
        p.append(cylinder(0.055, 0.20, (0.28 - i * 0.05, 0.10 + i * 0.03, 0.50),
                          rot=(radians(8 * i), radians(68), radians(20 * i)), mat_name="MAT_PaintedCream",
                          segments=14, bevel=0.01))
        p.append(box((0.06, 0.07, 0.02), (0.28 - i * 0.05, 0.10 + i * 0.03, 0.50 + 0.005),
                     mat_name="MAT_Ceramic", bevel=0.006))
    # Etiqueta enganxada a la frontissa.
    p.append(box((0.20, 0.008, 0.14), (-0.25, -0.345, 0.36), rot=(0, radians(-3), 0),
                 mat_name="MAT_Paper", bevel=0.002))
    finish_asset(p, "BH_CrateOpen")

    # --- BH_CrateTaped: caixa de cartró amb cinta i etiquetes ----------------
    new_asset_scene()
    p = []
    p.append(box((1.04, 0.68, 0.62), (0, 0, 0.31), rot=(0, radians(1.2), radians(-1.8)),
                 mat_name="MAT_Cardboard", bevel=0.022))
    p.append(box((1.06, 0.13, 0.015), (0, 0, 0.628), rot=(0, radians(1.2), radians(-1.8)),
                 mat_name="MAT_PaintedCream", bevel=0.004))
    p.append(box((1.06, 0.13, 0.015), (0, 0, 0.012), rot=(0, radians(1.2), radians(-1.8)),
                 mat_name="MAT_PaintedCream", bevel=0.004))
    p.append(box((0.13, 0.70, 0.015), (0.30, 0, 0.634), mat_name="MAT_PaintedCream", bevel=0.004))
    for sx in (-0.50, 0.50):
        p.append(box((0.035, 0.70, 0.66), (sx, 0, 0.31), rot=(0, radians(1.2), radians(-1.8)),
                     mat_name="MAT_Plywood", bevel=0.008))
    p.append(box((0.26, 0.012, 0.19), (0.18, -0.345, 0.38), rot=(0, radians(-3), radians(4)),
                 mat_name="MAT_Paper", bevel=0.002))
    for k in range(4):
        p.append(box((0.20, 0.008, 0.012), (0.18, -0.352, 0.42 - k * 0.028), rot=(0, 0, radians(4)),
                     mat_name="MAT_PaintedMetal", bevel=0.002))
    # Cantonada abonyegada i una nansa de corda.
    p.append(box((0.18, 0.18, 0.18), (0.50, 0.29, 0.58), rot=(radians(20), radians(18), radians(12)),
                 mat_name="MAT_Cardboard", bevel=0.05, segs=2))
    for sx in (-0.24, 0.24):
        p.append(torus(0.018, 0.006, (sx, -0.02, 0.655), rot=(pi * 0.5, 0, 0), mat_name="MAT_PaintedCream",
                       major_seg=14, minor_seg=5))
    finish_asset(p, "BH_CrateTaped")

    # --- BH_CrateStack: dues caixes apilades desalineades -------------------
    new_asset_scene()
    p = []
    # Caixa inferior (plàstic industrial amb nervis).
    p.append(box((0.94, 0.64, 0.40), (0, 0, 0.20), mat_name="MAT_PaintedMetal", bevel=0.035, segs=2))
    p.append(box((0.98, 0.68, 0.055), (0, 0, 0.405), mat_name="MAT_PaintedMetal", bevel=0.018))
    for sx in (-0.40, 0.40):
        for sy in (-0.27, 0.27):
            p.append(box((0.06, 0.06, 0.38), (sx, sy, 0.19), mat_name="MAT_PaintedMetal", bevel=0.012))
    for k in range(4):
        p.append(box((0.80, 0.025, 0.02), (0, -0.325, 0.14 + k * 0.072), mat_name="MAT_PaintedMetal", bevel=0.006))
    p.append(box((0.26, 0.01, 0.13), (0.16, -0.342, 0.25), rot=(0, 0, radians(-2)),
                 mat_name="MAT_Paper", bevel=0.002))
    p.append(box((0.20, 0.01, 0.07), (0.16, -0.350, 0.27), rot=(0, 0, radians(-2)),
                 mat_name="MAT_YellowPaint", bevel=0.003))
    # Caixa superior de fusta, girada i desplaçada.
    p.append(box((0.66, 0.50, 0.42), (0.10, 0.04, 0.62), rot=(0, radians(1), radians(11)),
                 mat_name="MAT_Plywood", bevel=0.014))
    for z in (0.46, 0.66, 0.82):
        p.append(box((0.70, 0.54, 0.055), (0.10, 0.04, z), rot=(0, radians(1), radians(11)),
                     mat_name="MAT_Plywood", bevel=0.012))
    for sx in (-0.29, 0.51):
        p.append(box((0.06, 0.54, 0.40), (0.10 + (sx - 0.10) * 0.98, 0.04 - (sx - 0.10) * 0.19, 0.62),
                     rot=(0, radians(1), radians(11)), mat_name="MAT_Plywood", bevel=0.010))
    p.append(box((0.54, 0.40, 0.012), (0.10, 0.04, 0.845), rot=(0, radians(1), radians(11)),
                 mat_name="MAT_Cardboard", bevel=0.004))
    p.append(box((0.15, 0.06, 0.012), (0.17, -0.15, 0.857), rot=(0, radians(1), radians(11)),
                 mat_name="MAT_PaintedCream", bevel=0.003))
    finish_asset(p, "BH_CrateStack")


# ============================================================================
#  Execució
# ============================================================================

HERO_BUILDERS = [
    ("HE_PistolaPlom", build_pistola_plom),
    ("HE_PistolaCasolana", build_pistola_casolana),
    ("HE_EscopetaRovell", build_escopeta_rovell),
    ("HE_BarraFerro", build_barra_ferro),
    ("HE_BatViolencia", build_bat_violencia),
    ("HE_ArcVoltage", build_arc_voltage),
    ("HE_Quitapenas", build_quitapenas),
    ("HE_ControlTerminal", build_control_terminal),
    ("HE_Llar", build_llar),
    ("HE_ClothDrape", build_cloth_drape),
    ("HE_TarpFold", build_tarp_fold),
    ("HE_Weeds", build_weeds),
    ("HE_PaperScatter", build_paper_scatter),
    ("HE_CableCoil", build_cable_coil),
    ("HE_LeaningPanel", build_leaning_panel),
    ("HE_DoorWood", build_door_wood),
    ("HE_DoorGrand", build_door_grand),
    ("HE_DoorMetal", build_door_metal),
    ("HE_DoorHeavy", build_door_heavy),
    ("HE_ManholeHatch", build_manhole_hatch),
    ("HE_CraftingBench", build_crafting_bench),
]


def run(which="all"):
    if which in ("all", "hero"):
        L.ROOT = HERO_EXTRA
        for name, fn in HERO_BUILDERS:
            print("=== BUILD", name)
            fn()
    if which in ("all", "variants"):
        print("=== VARIANTS trons")
        build_pew_variants()
        print("=== VARIANTS caixes")
        build_crate_variants()


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if args and args[0] not in ("all", "hero", "variants"):
        L.ROOT = HERO_EXTRA
        wanted = set(args)
        for name, fn in HERO_BUILDERS:
            if name in wanted:
                print("=== BUILD", name)
                fn()
    else:
        run(args[0] if args else "all")
    print("HERO EXTRAS FET")
