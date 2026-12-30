"""Assets de Blender per als pickups d'objectes (`ItemPickup`).

Substitueix els models procedurals de `scripts/item_pickup.gd` (ampolles, menjar,
brossa, papers, piles, tassa trencada, monedes, etc.) per GLB propis. Els
materials del GLB són rols (`MAT_Pickup*`) que `ItemPickup` substitueix per la
paleta de cada objecte (color, metall, rugositat i transparència).

Convencions: Blender Z amunt, X cap a la dreta i front a -Y (= Godot +Z).
Cada peça té l'origen a la base (z = 0) en la seva postura de repòs al món.

Ús:
  blender -b --factory-startup --python build_pickup_assets.py
"""
import os
import sys
import math
import bpy
import bmesh
from math import radians, sin, cos, pi, tau
from mathutils import Vector, Matrix, Euler

MODELS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANSION_SRC = os.path.join(MODELS, "mansion_hero_source")
if MANSION_SRC not in sys.path:
    sys.path.insert(0, MANSION_SRC)
import mansion_builder_lib as L
from mansion_builder_lib import (
    box, bar3, lathe, cylinder, torus, sphere, prism_xz, prism_xy,
    join, finish_asset,
)

OUT = os.path.join(MODELS, "item_pickups")
os.makedirs(OUT, exist_ok=True)
L.ROOT = OUT

# Materials de previsualització; Godot els substitueix per la paleta de
# `ItemPickup` segons el material de cada superfície.
L.MATERIALS.update({
    "MAT_PickupGlass": ((0.35, 0.45, 0.35, 1.0), 0.12, 0.0),
    "MAT_PickupLiquid": ((0.45, 0.22, 0.08, 1.0), 0.18, 0.0),
    "MAT_PickupLabel": ((0.82, 0.78, 0.64, 1.0), 0.85, 0.0),
    "MAT_PickupFoil": ((0.68, 0.52, 0.20, 1.0), 0.30, 0.85),
    "MAT_PickupCork": ((0.38, 0.25, 0.14, 1.0), 0.86, 0.0),
    "MAT_PickupBody": ((0.45, 0.38, 0.28, 1.0), 0.55, 0.0),
    "MAT_PickupAccent": ((0.72, 0.56, 0.22, 1.0), 0.38, 0.45),
    "MAT_PickupDark": ((0.10, 0.08, 0.06, 1.0), 0.82, 0.0),
    "MAT_PickupFood": ((0.38, 0.18, 0.10, 1.0), 0.68, 0.0),
    "MAT_PickupPaper": ((0.70, 0.64, 0.48, 1.0), 0.94, 0.0),
    "MAT_PickupInk": ((0.12, 0.10, 0.09, 1.0), 0.95, 0.0),
    "MAT_PickupStain": ((0.26, 0.18, 0.10, 1.0), 0.90, 0.0),
    "MAT_PickupSeal": ((0.42, 0.07, 0.05, 1.0), 0.52, 0.0),
    "MAT_PickupGold": ((0.82, 0.64, 0.22, 1.0), 0.28, 0.86),
    "MAT_PickupRust": ((0.42, 0.24, 0.11, 1.0), 0.82, 0.30),
})


def new_scene():
    L.new_scene()


def place_parts(parts, loc=(0, 0, 0), rot=(0, 0, 0)):
    """Aplica una transformació rígida a totes les peces encara soltes."""
    bpy.context.view_layer.update()
    mat = Matrix.Translation(Vector(loc)) @ Euler(rot, "XYZ").to_matrix().to_4x4()
    for o in parts:
        if o is None:
            continue
        bpy.context.view_layer.update()
        o.matrix_world = mat @ o.matrix_world
    bpy.context.view_layer.update()


def sheet_mesh(name, width, depth, nx, ny, amp, mat_name, thickness=0.0018,
               torn_corner=False, seed=0.0, edge_curl=0.0, wrinkle=0.0):
    """Fulla prima amb plecs reals (quadrícula desplaçada en Z i gruix)."""
    verts = []
    for j in range(ny + 1):
        for i in range(nx + 1):
            u = float(i) / float(nx)
            v = float(j) / float(ny)
            x = (u - 0.5) * width
            y = (v - 0.5) * depth
            # Vores irregulars (paper estripat / drap).
            if i == 0 or i == nx:
                x += 0.004 * sin(v * 9.0 + seed)
            if j == 0 or j == ny:
                y += 0.004 * sin(u * 8.0 + seed * 1.7)
            z = 0.004
            z += amp * sin(u * pi * 2.3 + seed) * sin(v * pi * 2.9 + seed * 0.6)
            z += wrinkle * sin(u * pi * 5.0 + v * 3.0 + seed) * sin(v * pi * 4.0 - seed)
            curl = max(0.0, abs(u - 0.5) * 2.0 - 0.55)
            z += edge_curl * curl * curl
            z += 0.002 * sin(seed * 3.0 + u * 7.0 + v * 5.0)
            verts.append((x, y, max(0.0015, z)))
    faces = []
    for j in range(ny):
        for i in range(nx):
            if torn_corner and i >= nx - 2 and j == ny - 1:
                continue
            if torn_corner and i == nx - 1 and j >= ny - 3:
                continue
            a = j * (nx + 1) + i
            b = a + 1
            c = a + nx + 1
            d = c + 1
            faces.append((a, c, b))
            faces.append((b, c, d))
    me = bpy.data.meshes.new(name)
    me.from_pydata(verts, [], faces)
    me.update()
    obj = bpy.data.objects.new(name, me)
    L.ensure_collection().objects.link(obj)
    if thickness > 0.0:
        mod = obj.modifiers.new("Gruix", "SOLIDIFY")
        mod.thickness = thickness
        mod.offset = -1.0
        L._apply_mods(obj)
    L._shade(obj, 48.0)
    L._assign(obj, mat_name)
    return obj


def bottle_glass(parts, mat_name, body_r, body_h, shoulder_h, neck_r, neck_h,
                 base_r=None, name="CosAmpolla"):
    base_r = body_r * 0.86 if base_r is None else base_r
    z_mid = max(0.02, body_h - shoulder_h)
    top = body_h + shoulder_h + neck_h
    profile = [
        (0.0, 0.0), (base_r, 0.0), (body_r, 0.010),
        (body_r, z_mid), (body_r * 0.86, body_h),
        (neck_r * 1.75, body_h + shoulder_h * 0.55),
        (neck_r, body_h + shoulder_h), (neck_r, top),
        (neck_r * 0.82, top + 0.003), (0.0, top + 0.003),
    ]
    parts.append(lathe(profile, mat_name=mat_name, segments=28, name=name))
    return top


def label_band(parts, radius, z_center, height, thickness=0.0012):
    parts.append(lathe([
        (radius - thickness, z_center - height * 0.5),
        (radius, z_center - height * 0.5),
        (radius, z_center + height * 0.5),
        (radius - thickness, z_center + height * 0.5),
    ], mat_name="MAT_PickupLabel", segments=28, name="Etiqueta"))


def build_wine_bottle():
    """Ampolla de vi de 750 ml amb etiqueta, medalla i càpsula."""
    new_scene()
    p = []
    top = bottle_glass(p, "MAT_PickupGlass", 0.041, 0.195, 0.045, 0.0145, 0.060)
    # Punt de la base i anella.
    p.append(torus(0.026, 0.003, (0, 0, 0.004), mat_name="MAT_PickupGlass",
                   major_seg=24, minor_seg=6))
    label_band(p, 0.0422, 0.128, 0.102)
    # Medalla daurera i filets de l'etiqueta.
    for z in (0.080, 0.176):
        p.append(torus(0.0425, 0.0014, (0, 0, z), mat_name="MAT_PickupFoil",
                       major_seg=28, minor_seg=5))
    p.append(cylinder(0.021, 0.003, (0, -0.0428, 0.130),
                      rot=(pi * 0.5, 0, 0), mat_name="MAT_PickupFoil",
                      segments=20, bevel=0.001))
    p.append(box((0.030, 0.003, 0.042), (0, -0.0435, 0.130),
                 mat_name="MAT_PickupAccent", bevel=0.002))
    # Càpsula del coll i suro.
    p.append(cylinder(0.0172, 0.040, (0, 0, 0.286), mat_name="MAT_PickupFoil",
                      segments=20, bevel=0.002))
    p.append(torus(0.0172, 0.0026, (0, 0, 0.266), mat_name="MAT_PickupFoil",
                   major_seg=20, minor_seg=6))
    p.append(cylinder(0.0140, 0.014, (0, 0, 0.307), mat_name="MAT_PickupCork",
                      segments=16, bevel=0.002))
    finish_asset(p, "PK_WineBottle")


def build_beer_bottle():
    """Ampolla de cervesa amb etiqueta i xapa corona."""
    new_scene()
    p = []
    bottle_glass(p, "MAT_PickupGlass", 0.033, 0.145, 0.032, 0.012, 0.044)
    label_band(p, 0.0338, 0.095, 0.085)
    p.append(box((0.020, 0.003, 0.034), (0, -0.0345, 0.095),
                 mat_name="MAT_PickupAccent", bevel=0.002))
    # Xapa corona ondulada i coll.
    p.append(torus(0.0125, 0.0024, (0, 0, 0.222), mat_name="MAT_PickupFoil",
                   major_seg=20, minor_seg=6))
    p.append(cylinder(0.0142, 0.007, (0, 0, 0.225), mat_name="MAT_PickupFoil",
                      segments=20, bevel=0.001))
    p.append(torus(0.0140, 0.0012, (0, 0, 0.2265), mat_name="MAT_PickupFoil",
                   major_seg=20, minor_seg=5))
    finish_asset(p, "PK_BeerBottle")


def build_champagne_bottle():
    """Ampolla de champagne ampla amb foil llarg, muselet i suro."""
    new_scene()
    p = []
    bottle_glass(p, "MAT_PickupGlass", 0.045, 0.205, 0.060, 0.0165, 0.070)
    p.append(torus(0.028, 0.003, (0, 0, 0.005), mat_name="MAT_PickupGlass",
                   major_seg=26, minor_seg=6))
    label_band(p, 0.0460, 0.130, 0.105)
    for z in (0.077, 0.183):
        p.append(torus(0.0463, 0.0015, (0, 0, z), mat_name="MAT_PickupFoil",
                       major_seg=28, minor_seg=5))
    # Foil del coll fins a la boca, filferro del muselet i suro.
    p.append(lathe([
        (0.0170, 0.292), (0.0210, 0.295), (0.0210, 0.303),
        (0.0230, 0.325), (0.0195, 0.340), (0.0150, 0.340),
        (0.0150, 0.292),
    ], mat_name="MAT_PickupFoil", segments=24, name="FoilChampagne"))
    for z in (0.300, 0.314, 0.330):
        p.append(torus(0.0220, 0.0018, (0, 0, z), mat_name="MAT_PickupAccent",
                       major_seg=22, minor_seg=5))
    p.append(cylinder(0.0135, 0.016, (0, 0, 0.348), mat_name="MAT_PickupCork",
                      segments=16, bevel=0.002))
    p.append(cylinder(0.020, 0.004, (0, -0.047, 0.130),
                      rot=(pi * 0.5, 0, 0), mat_name="MAT_PickupAccent",
                      segments=18, bevel=0.001))
    finish_asset(p, "PK_ChampagneBottle")


def build_liquor_bottle():
    """Ampolla de licor quadrada amb líquid, etiqueta i tap."""
    new_scene()
    p = []
    p.append(box((0.108, 0.066, 0.175), (0, 0, 0.0875),
                 mat_name="MAT_PickupGlass", bevel=0.014, segs=2))
    p.append(box((0.088, 0.050, 0.128), (0, 0, 0.072),
                 mat_name="MAT_PickupLiquid", bevel=0.008, segs=2))
    p.append(box((0.074, 0.052, 0.045), (0, 0, 0.190),
                 mat_name="MAT_PickupGlass", bevel=0.012, segs=2))
    p.append(cylinder(0.0185, 0.060, (0, 0, 0.2325),
                      mat_name="MAT_PickupGlass", segments=20, bevel=0.003))
    p.append(torus(0.0195, 0.002, (0, 0, 0.262),
                   mat_name="MAT_PickupGlass", major_seg=20, minor_seg=5))
    p.append(cylinder(0.0225, 0.026, (0, 0, 0.272),
                      mat_name="MAT_PickupFoil", segments=20, bevel=0.004))
    for sy in (-1.0, 1.0):
        p.append(box((0.086, 0.004, 0.092), (0, sy * 0.0345, 0.098),
                     mat_name="MAT_PickupLabel", bevel=0.002))
        p.append(box((0.058, 0.004, 0.050), (0, sy * 0.037, 0.098),
                     mat_name="MAT_PickupAccent", bevel=0.002))
    # Relleu de vidre a les espatlles.
    for sx in (-0.036, 0.036):
        p.append(torus(0.012, 0.003, (sx, 0, 0.190),
                       rot=(0, pi * 0.5, 0), mat_name="MAT_PickupGlass",
                       major_seg=16, minor_seg=5))
    finish_asset(p, "PK_LiquorBottle")


def build_caviar_tin():
    """Llauna de caviar oberta amb perles de caviar i tapa recolzada."""
    new_scene()
    p = []
    p.append(cylinder(0.056, 0.024, (0, 0, 0.012),
                      mat_name="MAT_PickupBody", segments=36, bevel=0.004))
    p.append(torus(0.0545, 0.0045, (0, 0, 0.0235),
                   mat_name="MAT_PickupAccent", major_seg=36, minor_seg=8))
    # Anella interior i superfície del caviar.
    p.append(torus(0.0465, 0.002, (0, 0, 0.0235),
                   mat_name="MAT_PickupAccent", major_seg=32, minor_seg=5))
    p.append(cylinder(0.0455, 0.007, (0, 0, 0.0205),
                      mat_name="MAT_PickupFood", segments=32, bevel=0.002))
    # Perles de caviar en anells concèntrics.
    for ring_n, rad in ((1, 0.0), (6, 0.015), (11, 0.029), (15, 0.040)):
        for k in range(ring_n):
            ang = tau * float(k) / float(max(1, ring_n)) + len(p) * 0.37
            r = rad if ring_n > 1 else 0.0
            p.append(sphere(0.0042 if rad < 0.036 else 0.0037,
                            (cos(ang) * r, sin(ang) * r, 0.0255),
                            mat_name="MAT_PickupFood", segments=8, rings=5))
    # Tapa recolzada darrere amb el seu anell.
    lid = []
    lid.append(cylinder(0.058, 0.004, (0, 0, 0.002),
                        mat_name="MAT_PickupAccent", segments=36, bevel=0.0012))
    lid.append(torus(0.055, 0.002, (0, 0, 0.004),
                     mat_name="MAT_PickupBody", major_seg=32, minor_seg=5))
    place_parts(lid, loc=(0.0, 0.070, 0.032), rot=(radians(64), 0, radians(0)))
    p.extend(lid)
    finish_asset(p, "PK_CaviarTin")


def build_meat_plate():
    """Plat de ceràmica amb dos filets a la graella i guarnició verda."""
    new_scene()
    p = []
    p.append(lathe([
        (0.0, 0.0), (0.078, 0.0), (0.122, 0.011), (0.130, 0.023),
        (0.124, 0.026), (0.085, 0.014), (0.0, 0.014),
    ], mat_name="MAT_PickupBody", segments=32, name="Plat"))
    p.append(torus(0.124, 0.0025, (0, 0, 0.024),
                   mat_name="MAT_PickupBody", major_seg=32, minor_seg=6))
    # Dos filets gruixuts amb os/ greix i marques de graella.
    for cx, cy, w, d, yaw in ((-0.025, -0.010, 0.088, 0.060, 18.0),
                              (0.035, 0.022, 0.070, 0.048, -24.0)):
        p.append(box((w, d, 0.026), (cx, cy, 0.031),
                     rot=(0, 0, radians(yaw)), mat_name="MAT_PickupFood",
                     bevel=0.014, segs=3))
        for k in range(3):
            off = (k - 1) * 0.018
            p.append(box((w * 0.78, 0.004, 0.003),
                         (cx + off * cos(radians(yaw)),
                          cy + off * sin(radians(yaw)), 0.0455),
                         rot=(0, 0, radians(yaw)), mat_name="MAT_PickupDark",
                         bevel=0.001))
    # Guarnició: fulles i tomàquet cherry.
    for cx, cy, yaw in ((0.082, -0.045, 25.0), (0.088, -0.025, -15.0),
                        (-0.088, 0.045, 70.0)):
        p.append(sphere(0.014, (cx, cy, 0.023), mat_name="MAT_PickupAccent",
                        scale=(1.2, 0.65, 0.24), segments=12, rings=6))
    p.append(sphere(0.015, (0.078, 0.038, 0.030), mat_name="MAT_PickupAccent",
                    scale=(1.0, 1.0, 0.85), segments=14, rings=8))
    p.append(sphere(0.010, (-0.070, -0.045, 0.026), mat_name="MAT_PickupAccent",
                    scale=(1.0, 1.0, 0.8), segments=12, rings=6))
    finish_asset(p, "PK_MeatPlate")


def build_chocolate_box():
    """Caixa de bombons oberta amb safata, bombons i cinta daurada."""
    new_scene()
    p = []
    p.append(box((0.220, 0.150, 0.058), (0, 0, 0.029),
                 mat_name="MAT_PickupBody", bevel=0.012, segs=2))
    p.append(box((0.200, 0.130, 0.010), (0, 0, 0.058),
                 mat_name="MAT_PickupAccent", bevel=0.004))
    # Dotze bombons (3x4) amb relleu.
    for ix in range(4):
        for iy in range(3):
            cx = -0.070 + float(ix) * 0.047
            cy = -0.038 + float(iy) * 0.038
            p.append(box((0.039, 0.032, 0.022), (cx, cy, 0.073),
                         mat_name="MAT_PickupFood", bevel=0.010, segs=2))
            if (ix + iy) % 3 == 0:
                p.append(box((0.026, 0.004, 0.003), (cx, cy, 0.0845),
                             rot=(0, 0, radians(20)), mat_name="MAT_PickupFoil",
                             bevel=0.001))
    # Tapa recolzada al darrere, amb el rivet daurat.
    p.append(box((0.220, 0.014, 0.140), (0, 0.086, 0.070),
                 rot=(radians(-24), 0, 0), mat_name="MAT_PickupBody",
                 bevel=0.008, segs=2))
    p.append(box((0.190, 0.006, 0.110), (0, 0.076, 0.070),
                 rot=(radians(-24), 0, 0), mat_name="MAT_PickupAccent",
                 bevel=0.004))
    p.append(box((0.026, 0.010, 0.138), (0, 0.074, 0.073),
                 rot=(radians(-24), 0, 0), mat_name="MAT_PickupFoil",
                 bevel=0.003))
    # Cinta i llaç al davant de la caixa.
    p.append(box((0.028, 0.004, 0.060), (0, -0.077, 0.030),
                 mat_name="MAT_PickupFoil", bevel=0.002))
    for sx in (-0.026, 0.026):
        p.append(torus(0.018, 0.004, (sx, -0.080, 0.060),
                       rot=(pi * 0.5, 0, radians(30 if sx > 0 else -30)),
                       mat_name="MAT_PickupFoil", major_seg=18, minor_seg=5))
    p.append(sphere(0.012, (0, -0.079, 0.061), mat_name="MAT_PickupFoil",
                    segments=12, rings=6))
    finish_asset(p, "PK_ChocolateBox")


def build_empty_bottle():
    """Ampolla buida tombada a terra, amb etiqueta humida i sense tap."""
    new_scene()
    p = []
    bottle_glass(p, "MAT_PickupGlass", 0.034, 0.155, 0.036, 0.012, 0.048)
    label_band(p, 0.0348, 0.105, 0.085)
    p.append(box((0.022, 0.003, 0.040), (0, -0.0355, 0.105),
                 rot=(0, 0, radians(4)), mat_name="MAT_PickupAccent",
                 bevel=0.002))
    # Petita esquerda / brutícia al coll.
    p.append(torus(0.0135, 0.0018, (0, 0, 0.214),
                   mat_name="MAT_PickupRust", major_seg=18, minor_seg=5))
    place_parts(p, loc=(-0.118, 0.0, 0.035), rot=(0, radians(90), 0))
    finish_asset(p, "PK_EmptyBottle")


def build_crushed_can():
    """Llauna esclafada pel mig i rovellada, tombada a terra."""
    new_scene()
    can = []
    can.append(lathe([
        (0.0, 0.0), (0.031, 0.0), (0.033, 0.006),
        (0.033, 0.032), (0.026, 0.050), (0.021, 0.064),
        (0.030, 0.082), (0.033, 0.108), (0.031, 0.120),
        (0.0, 0.120),
    ], mat_name="MAT_PickupBody", segments=24, name="Llauna"))
    can.append(torus(0.031, 0.0022, (0, 0, 0.006),
                     mat_name="MAT_PickupAccent", major_seg=24, minor_seg=5))
    can.append(torus(0.031, 0.0022, (0, 0, 0.114),
                     mat_name="MAT_PickupAccent", major_seg=24, minor_seg=5))
    can.append(cylinder(0.032, 0.046, (0, 0, 0.083),
                        mat_name="MAT_PickupAccent", segments=24, bevel=0.001))
    # Plecs i abonyegaments.
    for z, yaw in ((0.040, 18.0), (0.066, -28.0), (0.092, 40.0)):
        can.append(box((0.010, 0.060, 0.012), (0.018, 0.0, z),
                       rot=(0, radians(yaw), 0), mat_name="MAT_PickupRust",
                       bevel=0.003))
    can.append(box((0.022, 0.046, 0.010), (-0.019, 0.0, 0.064),
                   rot=(0, radians(-22), radians(12)),
                   mat_name="MAT_PickupRust", bevel=0.003))
    place_parts(can, loc=(-0.060, 0.0, 0.030), rot=(0, radians(90), radians(12)))
    finish_asset(can, "PK_CrushedCan")


def build_wet_paper():
    """Diaris xops i pamflets: tres fulls arrugats i mig desfets a terra."""
    new_scene()
    p = []
    p.append(sheet_mesh("DiariA", 0.34, 0.24, 12, 9, 0.006,
                        "MAT_PickupPaper", thickness=0.0016, seed=1.3,
                        edge_curl=0.012, wrinkle=0.002))
    s2 = sheet_mesh("DiariB", 0.26, 0.20, 10, 8, 0.007,
                    "MAT_PickupPaper", thickness=0.0014, seed=3.1,
                    edge_curl=0.015, wrinkle=0.002)
    place_parts([s2], loc=(0.055, 0.040, 0.010), rot=(0, 0, radians(-24)))
    p.append(s2)
    s3 = sheet_mesh("Pamflet", 0.15, 0.12, 8, 6, 0.004,
                    "MAT_PickupAccent", thickness=0.0012, seed=5.0,
                    edge_curl=0.010)
    place_parts([s3], loc=(-0.095, -0.070, 0.016), rot=(0, 0, radians(18)))
    p.append(s3)
    # Titulars i línies de tinta.
    for row in range(4):
        y = -0.070 + float(row) * 0.042
        w = 0.20 if row != 1 else 0.13
        p.append(box((w, 0.010, 0.002), (-0.040, y, 0.016),
                     rot=(0, 0, radians(-3.0 + row * 0.7)),
                     mat_name="MAT_PickupInk", bevel=0.0008))
    for row in range(3):
        p.append(box((0.14, 0.006, 0.002), (0.048, 0.015 + row * 0.035, 0.022),
                     rot=(0, 0, radians(-24)), mat_name="MAT_PickupInk",
                     bevel=0.0008))
    # Taca d'humitat i fang.
    for loc, rx, ry in (((0.095, 0.020, 0.014), 0.045, 0.032),
                        ((-0.105, 0.075, 0.013), 0.035, 0.025)):
        stain = sphere(1.0, loc, mat_name="MAT_PickupStain",
                       scale=(rx, ry, 0.012), segments=18, rings=6)
        p.append(stain)
    finish_asset(p, "PK_WetPaper")


def build_contract_note():
    """Nota del contracte: full arrugat amb cantonada estripada, tinta i segell."""
    new_scene()
    p = []
    w, d = 0.26, 0.34
    p.append(sheet_mesh("FullArrugat", w, d, 12, 16, 0.008,
                        "MAT_PickupPaper", thickness=0.0018, torn_corner=True,
                        seed=2.2, edge_curl=0.014, wrinkle=0.003))
    # Cantonada doblegada cap amunt.
    p.append(prism_xy([(0.050, -0.170), (0.092, -0.150), (0.070, -0.182)],
                      0.010, 0.020, mat_name="MAT_PickupAccent", bevel=0.001))
    # Línies de tinta (text) i capçalera.
    for i in range(7):
        y = -0.120 + float(i) * 0.037
        long = 0.150 if i not in (2, 5) else 0.105
        p.append(box((long, 0.008, 0.002),
                     (-0.020, y, 0.0185),
                     rot=(0, 0, radians(1.2 + sin(i) * 1.8)),
                     mat_name="MAT_PickupInk", bevel=0.0006))
    p.append(box((0.115, 0.016, 0.0025), (-0.035, 0.132, 0.019),
                 rot=(0, 0, radians(-1.5)), mat_name="MAT_PickupInk",
                 bevel=0.0008))
    # Taques d'humitat i brutícia.
    for loc, rx, ry in (((-0.060, -0.055, 0.018), 0.035, 0.025),
                        ((0.056, 0.045, 0.017), 0.030, 0.022),
                        ((-0.075, 0.095, 0.016), 0.022, 0.016)):
        p.append(sphere(1.0, loc, mat_name="MAT_PickupStain",
                        scale=(rx, ry, 0.008), segments=18, rings=6))
    # Segell de cera vermell.
    p.append(cylinder(0.026, 0.007, (0.062, -0.108, 0.018),
                      mat_name="MAT_PickupSeal", segments=20, bevel=0.003))
    p.append(torus(0.018, 0.002, (0.062, -0.108, 0.023),
                   mat_name="MAT_PickupSeal", major_seg=18, minor_seg=5))
    finish_asset(p, "PK_ContractNote")


def build_paper_note():
    """Full ordenat amb text mecanografiat i capçalera (contrasenya/notes)."""
    new_scene()
    p = []
    p.append(sheet_mesh("Full", 0.20, 0.26, 10, 12, 0.003,
                        "MAT_PickupPaper", thickness=0.0015, seed=0.8,
                        edge_curl=0.006, wrinkle=0.001))
    p.append(box((0.125, 0.014, 0.0025), (0, 0.100, 0.011),
                 mat_name="MAT_PickupInk", bevel=0.0006))
    for i in range(8):
        y = 0.060 - float(i) * 0.030
        long = 0.135 if i not in (2, 6) else 0.095
        p.append(box((long, 0.007, 0.002), (-0.015, y, 0.009),
                     mat_name="MAT_PickupInk", bevel=0.0005))
    p.append(torus(0.022, 0.003, (0.050, -0.088, 0.010),
                   mat_name="MAT_PickupSeal", major_seg=20, minor_seg=5))
    p.append(cylinder(0.022, 0.004, (0.050, -0.088, 0.009),
                      mat_name="MAT_PickupSeal", segments=20, bevel=0.001))
    finish_asset(p, "PK_PaperNote")


def build_coin_pile():
    """Pila de Vaines: monedes amb relleu, una pila i dues escampades."""
    new_scene()
    p = []
    # Perfil de moneda amb cantell gruixut i relleu.
    def coin(loc, yaw, mat_faces="MAT_PickupGold"):
        parts = []
        parts.append(lathe([
            (0.0, 0.0), (0.036, 0.0), (0.040, 0.002),
            (0.040, 0.007), (0.036, 0.0095), (0.0, 0.0095),
        ], mat_name=mat_faces, segments=24, loc=loc, rot=(0, 0, yaw),
            name="Moneda"))
        parts.append(torus(0.032, 0.0014, (loc[0], loc[1], loc[2] + 0.0098),
                           mat_name="MAT_PickupAccent", major_seg=24, minor_seg=5))
        parts.append(cylinder(0.014, 0.0012, (loc[0], loc[1], loc[2] + 0.0102),
                              mat_name="MAT_PickupAccent", segments=16))
        return parts
    for i in range(4):
        p.extend(coin((0.001 * float(i), -0.001 * float(i), 0.0105 * float(i)),
                      float(i) * 0.45 + 0.2))
    p.extend(coin((-0.090, -0.045, 0.0), 0.8))
    p.extend(coin((0.085, -0.050, 0.0), 1.7))
    p.extend(coin((0.070, 0.065, 0.0), 2.4))
    finish_asset(p, "PK_CoinPile")


def build_dirty_rag():
    """Drap greixós i estripat, doblegat i arrugat a terra."""
    new_scene()
    p = []
    p.append(sheet_mesh("Drap", 0.30, 0.24, 11, 9, 0.016,
                        "MAT_PickupBody", thickness=0.004, seed=1.7,
                        edge_curl=0.020, wrinkle=0.006))
    fold = sheet_mesh("Plec", 0.16, 0.13, 7, 6, 0.010,
                      "MAT_PickupBody", thickness=0.0035, seed=4.2,
                      edge_curl=0.012)
    place_parts([fold], loc=(0.065, 0.035, 0.018), rot=(radians(-4), 0, radians(-28)))
    p.append(fold)
    # Taques de greix i sang seca.
    for loc, rx, ry in (((-0.055, -0.035, 0.022), 0.045, 0.030),
                        ((0.075, -0.045, 0.024), 0.028, 0.022),
                        ((0.010, 0.060, 0.023), 0.050, 0.026)):
        p.append(sphere(1.0, loc, mat_name="MAT_PickupStain",
                        scale=(rx, ry, 0.010), segments=18, rings=6))
    finish_asset(p, "PK_DirtyRag")


def build_dead_battery():
    """Pila esgotada dreta amb cap metàl·lic, anella i etiqueta."""
    new_scene()
    p = []
    p.append(cylinder(0.026, 0.098, (0, 0, 0.049),
                      mat_name="MAT_PickupBody", segments=24, bevel=0.004))
    p.append(torus(0.0245, 0.0022, (0, 0, 0.004),
                   mat_name="MAT_PickupRust", major_seg=24, minor_seg=6))
    p.append(cylinder(0.0262, 0.056, (0, 0, 0.050),
                      mat_name="MAT_PickupLabel", segments=24, bevel=0.001))
    p.append(box((0.034, 0.003, 0.022), (0, -0.0268, 0.053),
                 mat_name="MAT_PickupAccent", bevel=0.002))
    # Tapa superior, terminal i anell de segellat.
    p.append(torus(0.0235, 0.0025, (0, 0, 0.097),
                   mat_name="MAT_PickupFoil", major_seg=24, minor_seg=6))
    p.append(cylinder(0.023, 0.008, (0, 0, 0.099),
                      mat_name="MAT_PickupFoil", segments=24, bevel=0.002))
    p.append(cylinder(0.012, 0.018, (0, 0, 0.110),
                      mat_name="MAT_PickupFoil", segments=18, bevel=0.003))
    p.append(cylinder(0.008, 0.004, (0, 0, 0.120),
                      mat_name="MAT_PickupFoil", segments=14))
    # Brutícia i rovell al costat.
    p.append(box((0.010, 0.004, 0.036), (0.021, -0.014, 0.032),
                 rot=(0, radians(8), radians(-12)),
                 mat_name="MAT_PickupRust", bevel=0.002))
    finish_asset(p, "PK_DeadBattery")


def build_broken_cup():
    """Tassa de ceràmica trencada, tombada, amb nansa i un fragment a part."""
    new_scene()
    cup = []
    cup.append(lathe([
        (0.0, 0.0), (0.034, 0.0), (0.044, 0.012),
        (0.049, 0.088), (0.046, 0.090), (0.042, 0.078),
        (0.036, 0.020), (0.026, 0.014), (0.0, 0.013),
    ], mat_name="MAT_PickupBody", segments=28, name="Tassa"))
    cup.append(cylinder(0.037, 0.006, (0, 0, 0.010),
                        mat_name="MAT_PickupAccent", segments=24))
    # Nansa en bucle lateral.
    cup.append(torus(0.023, 0.005, (0.052, 0.0, 0.052),
                     rot=(pi * 0.5, 0, 0), mat_name="MAT_PickupBody",
                     major_seg=20, minor_seg=6))
    # Esquerda a la paret.
    for k in range(3):
        cup.append(box((0.003, 0.004, 0.016),
                       (0.030 + k * 0.008, -0.028 - k * 0.003, 0.060 - k * 0.014),
                       rot=(radians(12 * k), radians(-18), radians(0)),
                       mat_name="MAT_PickupAccent", bevel=0.0005))
    place_parts(cup, loc=(-0.056, 0.0, 0.049), rot=(radians(92), radians(8), 0))
    p = list(cup)
    # Fragment a terra.
    p.append(prism_xy([(0.070, -0.035), (0.125, -0.010), (0.092, 0.020)],
                      0.003, 0.014, mat_name="MAT_PickupBody", bevel=0.001))
    p.append(prism_xy([(0.090, -0.040), (0.120, -0.028), (0.104, -0.018)],
                      0.016, 0.020, mat_name="MAT_PickupAccent", bevel=0.0005))
    finish_asset(p, "PK_BrokenCup")


def build_generic_parcel():
    """Paquet genèric embolicat amb paper i corda (reserva per a objectes nous)."""
    new_scene()
    p = []
    p.append(box((0.22, 0.16, 0.12), (0, 0, 0.060),
                 mat_name="MAT_PickupBody", bevel=0.014, segs=2))
    p.append(box((0.226, 0.040, 0.004), (0, 0, 0.121),
                 mat_name="MAT_PickupAccent", bevel=0.002))
    p.append(box((0.040, 0.166, 0.004), (0, 0, 0.121),
                 mat_name="MAT_PickupAccent", bevel=0.002))
    for sx in (-0.110, 0.110):
        p.append(box((0.004, 0.164, 0.036), (sx, 0, 0.060),
                     mat_name="MAT_PickupAccent", bevel=0.002))
    p.append(box((0.070, 0.004, 0.050), (0.055, -0.081, 0.070),
                 mat_name="MAT_PickupLabel", bevel=0.002))
    # Llaç de corda.
    for sx in (-0.025, 0.025):
        p.append(torus(0.018, 0.004, (sx, 0, 0.132),
                       rot=(0, pi * 0.5, radians(25 if sx > 0 else -25)),
                       mat_name="MAT_PickupAccent", major_seg=18, minor_seg=5))
    finish_asset(p, "PK_GenericParcel")


BUILDERS = [
    ("PK_WineBottle", build_wine_bottle),
    ("PK_BeerBottle", build_beer_bottle),
    ("PK_ChampagneBottle", build_champagne_bottle),
    ("PK_LiquorBottle", build_liquor_bottle),
    ("PK_CaviarTin", build_caviar_tin),
    ("PK_MeatPlate", build_meat_plate),
    ("PK_ChocolateBox", build_chocolate_box),
    ("PK_EmptyBottle", build_empty_bottle),
    ("PK_CrushedCan", build_crushed_can),
    ("PK_WetPaper", build_wet_paper),
    ("PK_ContractNote", build_contract_note),
    ("PK_PaperNote", build_paper_note),
    ("PK_CoinPile", build_coin_pile),
    ("PK_DirtyRag", build_dirty_rag),
    ("PK_DeadBattery", build_dead_battery),
    ("PK_BrokenCup", build_broken_cup),
    ("PK_GenericParcel", build_generic_parcel),
]


def run(names=None):
    for name, fn in BUILDERS:
        if names and name not in names:
            continue
        print("=== BUILD", name)
        fn()


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    run(set(args) if args else None)
    print("PICKUP ASSETS FET")
