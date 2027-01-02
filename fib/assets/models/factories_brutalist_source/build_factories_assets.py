# ATENCIÓ: generador antic. No s'ha de tornar a executar: el kit actual surt de
# furniture_source/ i raso_brutalist_source/pilot_*.py.
"""Kit Brutalista/Racionalista de les tres fabriques bessones d'El Raso.

Reutilitza `mansion_builder_lib` (bisells, torns, barres, mascares de vertex i
exportacio GLB) i `brutalist_asset_lib` (rodes, canonades, cargols, volants,
barris, runa) amb una paleta industrial de formigó, totxo, acer pintat,
xapa galvanitzada, rovell, teles i llums de fabrica.

Conveni: Blender Z amunt, front cap a -Y (glTF -> Godot +Z); origen a la base
per als objectes de terra, al pla de paret per als de paret i al punt de
montatge per als penjats.
"""
import sys
import os
import random
import importlib
import bpy
import bmesh
from math import radians, sin, cos, pi, tau
from mathutils import Vector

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

FB_ROOT = r"F:\FIB\fib\assets\models\factories_brutalist"
os.makedirs(FB_ROOT, exist_ok=True)
L.ROOT = FB_ROOT

L.MATERIALS.update({
    # Nous PBR del kit (textures reals a FactoryMaterialLibrary)
    "MAT_FactoryBrick": ((0.36, 0.19, 0.13, 1.0), 0.92, 0.0),
    "MAT_FactoryBrickDark": ((0.24, 0.12, 0.085, 1.0), 0.94, 0.0),
    "MAT_FactoryGreenSteel": ((0.11, 0.25, 0.16, 1.0), 0.46, 0.55),
    "MAT_FactoryRedSteel": ((0.36, 0.075, 0.05, 1.0), 0.48, 0.5),
    "MAT_FactoryBlueSteel": ((0.09, 0.16, 0.24, 1.0), 0.48, 0.5),
    "MAT_FactoryCreamSteel": ((0.55, 0.52, 0.40, 1.0), 0.42, 0.4),
    "MAT_FactoryBelt": ((0.025, 0.027, 0.028, 1.0), 0.82, 0.0),
    "MAT_FactoryBrass": ((0.45, 0.33, 0.14, 1.0), 0.40, 0.85),
    "MAT_FactoryDyeRed": ((0.28, 0.03, 0.045, 1.0), 0.16, 0.0),
    "MAT_FactoryDyeBlue": ((0.035, 0.07, 0.16, 1.0), 0.16, 0.0),
    "MAT_FactoryBrine": ((0.25, 0.31, 0.25, 1.0), 0.18, 0.0),
    "MAT_FactoryOil": ((0.045, 0.038, 0.03, 1.0), 0.12, 0.0),
    "MAT_FactoryClothRed": ((0.36, 0.07, 0.07, 1.0), 0.94, 0.0),
    "MAT_FactoryClothBlue": ((0.08, 0.15, 0.26, 1.0), 0.94, 0.0),
    "MAT_FactoryClothCream": ((0.66, 0.60, 0.47, 1.0), 0.94, 0.0),
    # Especials emissors
    "MAT_FactoryGlow": ((1.0, 0.38, 0.10, 1.0), 0.3, 0.0),
    "MAT_WarmLight": ((0.95, 0.72, 0.40, 1.0), 0.25, 0.0),
    "MAT_ColdLight": ((0.68, 0.80, 0.76, 1.0), 0.25, 0.0),
    "MAT_ScreenGreen": ((0.08, 0.26, 0.20, 1.0), 0.2, 0.0),
    "MAT_RedLight": ((0.60, 0.05, 0.03, 1.0), 0.35, 0.0),
    "MAT_AmberLight": ((0.95, 0.58, 0.20, 1.0), 0.30, 0.0),
    "MAT_GreenLight": ((0.20, 0.90, 0.42, 1.0), 0.25, 0.0),
    # Compartits amb els altres kits
    "MAT_ConcreteRaw": ((0.30, 0.30, 0.28, 1.0), 0.88, 0.0),
    "MAT_ConcreteDark": ((0.13, 0.135, 0.13, 1.0), 0.92, 0.0),
    "MAT_Steel": ((0.34, 0.37, 0.41, 1.0), 0.33, 1.0),
    "MAT_Chrome": ((0.52, 0.55, 0.56, 1.0), 0.16, 1.0),
    "MAT_Iron": ((0.032, 0.034, 0.04, 1.0), 0.58, 0.85),
    "MAT_Rust": ((0.19, 0.09, 0.045, 1.0), 0.80, 0.25),
    "MAT_Plywood": ((0.34, 0.25, 0.14, 1.0), 0.80, 0.0),
    "MAT_ChurchOak": ((0.22, 0.14, 0.08, 1.0), 0.55, 0.0),
    "MAT_Paper": ((0.62, 0.60, 0.50, 1.0), 0.9, 0.0),
    "MAT_Cardboard": ((0.54, 0.39, 0.23, 1.0), 0.92, 0.0),
    "MAT_HospitalWhite": ((0.60, 0.60, 0.54, 1.0), 0.58, 0.0),
    "MAT_FormicaCream": ((0.76, 0.72, 0.60, 1.0), 0.34, 0.0),
    "MAT_GlassDirty": ((0.11, 0.155, 0.14, 1.0), 0.12, 0.25),
    "MAT_GlassWindow": ((0.035, 0.055, 0.065, 1.0), 0.10, 0.35),
    "MAT_BlackPaint": ((0.012, 0.012, 0.012, 1.0), 0.62, 0.0),
    "MAT_HazardYellow": ((0.62, 0.42, 0.06, 1.0), 0.55, 0.0),
    "MAT_Rubber": ((0.01, 0.01, 0.01, 1.0), 0.90, 0.0),
    "MAT_Gunmetal": ((0.025, 0.03, 0.035, 1.0), 0.42, 0.85),
})


def finish_grounded(parts, name):
    """Uneix les peces i ajusta l'origen perquè el punt més baix toqui Z=0."""
    valid = [o for o in parts if o is not None]
    bpy.context.view_layer.update()
    min_z = min((o.matrix_world @ Vector(corner)).z
                for o in valid for corner in o.bound_box)
    if min_z < 0.0:
        for o in valid:
            o.location.z -= min_z
    return finish_asset(valid, name)


# ---------------------------------------------------------------------------
#  Peces auxiliars
# ---------------------------------------------------------------------------

def gauge(loc, r=0.085, face="MAT_HospitalWhite", rim="MAT_Steel", yaw=0.0):
    """Manometre orientat cap a -Y (front)."""
    x, y, z = loc
    p = [
        cylinder(r, 0.04, (x, y, z), rot=(pi * 0.5, 0, yaw), mat_name=rim, segments=18, bevel=0.008),
        cylinder(r * 0.82, 0.045, (x, y - 0.004, z), rot=(pi * 0.5, 0, yaw), mat_name=face, segments=18),
        box((r * 0.16, 0.02, r * 0.72), (x + r * 0.18, y - 0.03, z + r * 0.12),
            rot=(0, radians(38), 0), mat_name="MAT_BlackPaint", bevel=0.003),
        cylinder(r * 0.14, 0.025, (x, y - 0.03, z), rot=(pi * 0.5, 0, yaw), mat_name="MAT_RedSteel" if False else "MAT_FactoryRedSteel", segments=10),
    ]
    return p


def valve(loc, axis=(0, 0, 1), radius=0.16, body="MAT_FactoryBlueSteel", wheel="MAT_FactoryRedSteel"):
    x, y, z = loc
    ax = axis
    p = [cylinder(0.075, 0.22, loc, rot=(pi * 0.5, 0, 0) if abs(ax[1]) > 0.5 else (0, 0, 0),
                  mat_name=body, segments=14, bevel=0.01)]
    # volant manual
    if abs(ax[2]) > 0.5:
        p += handwheel((x, y, z + 0.18), (0, 0, 1), radius, wheel, spokes=5, tube=0.02)
        p.append(cylinder(0.028, 0.16, (x, y, z + 0.10), mat_name="MAT_Steel", segments=10))
    else:
        p += handwheel((x, y - 0.22, z), (0, 1, 0), radius, wheel, spokes=5, tube=0.02)
        p.append(cylinder(0.028, 0.16, (x, y - 0.14, z), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel", segments=10))
    return p


def bolt_row(p, p0, p1, count, radius=0.018, mat="MAT_Steel"):
    for i in range(count):
        t = (float(i) + 0.5) / float(count)
        q = (p0[0] + (p1[0] - p0[0]) * t, p0[1] + (p1[1] - p0[1]) * t,
             p0[2] + (p1[2] - p0[2]) * t)
        p.append(cylinder(radius, 0.025, q, rot=(pi * 0.5, 0, 0), mat_name=mat, segments=8))
    return p


def wood_crate(center, size, yaw=0.0, panel="MAT_Plywood", frame="MAT_ChurchOak"):
    x, y, z = center
    sx, sy, sz = size
    p = [box((sx, sy, sz), (x, y, z), rot=(0, 0, yaw), mat_name=panel, bevel=0.012)]
    # Llistons de reforc a les arestes i diagonals
    for dz in (-sz * 0.46, sz * 0.46):
        p.append(box((sx + 0.03, sy + 0.03, 0.055), (x, y, z + dz), rot=(0, 0, yaw), mat_name=frame, bevel=0.006))
    for dx in (-sx * 0.47, sx * 0.47):
        p.append(box((0.055, sy + 0.03, sz), (x + dx * cos(yaw), y + dx * sin(yaw), z),
                     rot=(0, 0, yaw), mat_name=frame, bevel=0.006))
    for sy2 in (-sy * 0.48, sy * 0.48):
        p.append(box((sx + 0.02, 0.022, sz * 0.9), (x - sy2 * sin(yaw), y + sy2 * cos(yaw), z),
                     rot=(0, 0, yaw), mat_name=frame, bevel=0.004))
    return p


# ---------------------------------------------------------------------------
#  VARIANTS DE DESGAST I PECES TRENCADES
# ---------------------------------------------------------------------------

def fb_can_tray_spilled():
    p = []
    # Safata bolcada de cantó amb llaunes escampades i etiquetes a terra.
    p.append(box((1.0, 0.46, 0.035), (0.0, 0.0, 0.15), rot=(radians(4), radians(12), radians(28)),
                 mat_name="MAT_FactoryGreenSteel", bevel=0.008))
    for sy in (-0.23, 0.23):
        p.append(box((1.0, 0.025, 0.055), (0.0, sy + 0.02, 0.175),
                     rot=(radians(4), radians(12), radians(28)), mat_name="MAT_FactoryGreenSteel", bevel=0.005))
    rng = random.Random(21)
    # Llaunes dretes, tombades i aixafades.
    cans = [
        (0.55, 0.34, 0.0), (0.66, 0.10, 0.0),
        (-0.42, -0.36, 0.4), (-0.18, -0.44, 1.2), (0.20, -0.38, 2.1), (0.48, -0.30, 0.8),
        (-0.62, 0.12, 1.7), (-0.48, 0.42, 2.6), (0.10, 0.46, 0.2), (0.34, 0.40, 1.0),
        (-0.12, 0.28, 2.2), (0.58, -0.48, 1.4),
    ]
    for i, (cx, cy, yaw) in enumerate(cans):
        cm = "MAT_Chrome" if i % 3 == 0 else ("MAT_FactoryCreamSteel" if i % 3 == 1 else "MAT_FactoryRedSteel")
        if i < 2:
            p.append(cylinder(0.07, 0.16, (cx, cy, 0.082), mat_name=cm, segments=12, bevel=0.008))
            p.append(torus(0.07, 0.007, (cx, cy, 0.162), mat_name="MAT_Steel", major_seg=12, minor_seg=4))
        elif i % 4 == 3:
            p.append(cylinder(0.073, 0.055, (cx, cy, 0.04), rot=(radians(8), 0, yaw), mat_name=cm,
                              segments=12, bevel=0.008))
        else:
            p.append(cylinder(0.068, 0.15, (cx, cy, 0.074), rot=(pi * 0.5, 0, yaw), mat_name=cm,
                              segments=12, bevel=0.008))
    for lx, ly, lyaw in [(-0.68, -0.12, 0.4), (0.15, -0.56, -0.3), (0.72, 0.22, 0.8), (-0.35, 0.58, -0.6)]:
        p.append(box((0.22, 0.10, 0.008), (lx, ly, 0.008), rot=(0, 0, lyaw),
                     mat_name="MAT_Paper", bevel=0.003))
    return finish_grounded(p, "FB_CanTraySpilled")


def fb_crate_open(fill, export_name):
    p = []
    # Caixa de fusta oberta: pals, fons de llistons, posts i tres nivells de llistons.
    for sy in (-0.26, 0.26):
        p.append(box((0.92, 0.10, 0.06), (0, sy, 0.03), mat_name="MAT_ChurchOak", bevel=0.01))
    for i in range(4):
        p.append(box((0.19, 0.60, 0.035), (-0.33 + i * 0.22, 0, 0.075), mat_name="MAT_Plywood", bevel=0.008))
    for sx in (-0.40, 0.40):
        for sy in (-0.28, 0.28):
            p.append(box((0.07, 0.07, 0.50), (sx, sy, 0.30), mat_name="MAT_ChurchOak", bevel=0.01))
    for z in (0.14, 0.29, 0.44):
        for sy in (-0.28, 0.28):
            p.append(box((0.86, 0.035, 0.11), (0, sy, z), mat_name="MAT_Plywood", bevel=0.008))
        for sx in (-0.40, 0.40):
            p.append(box((0.035, 0.56, 0.11), (sx, 0, z), mat_name="MAT_Plywood", bevel=0.008))
    for sy in (-0.30, 0.30):
        p.append(box((0.70, 0.025, 0.05), (0, sy, 0.29), rot=(0, radians(38), 0),
                     mat_name="MAT_ChurchOak", bevel=0.006))
    for sx in (-0.43, 0.43):
        p.append(box((0.025, 0.48, 0.05), (sx, 0, 0.29), rot=(radians(38), 0, 0),
                     mat_name="MAT_ChurchOak", bevel=0.006))
    if fill == "cans":
        # Sis llaunes dins la caixa, una tombada i una altra a terra.
        inner = [(-0.24, -0.13, 0), (-0.08, -0.14, 0), (0.09, -0.13, 0),
                 (-0.22, 0.11, 0), (0.04, 0.12, 0), (0.23, 0.10, 0)]
        for i, (cx, cy, _) in enumerate(inner):
            cm = "MAT_Chrome" if i % 3 == 0 else ("MAT_FactoryCreamSteel" if i % 3 == 1 else "MAT_FactoryRedSteel")
            p.append(cylinder(0.062, 0.15, (cx, cy, 0.175), mat_name=cm, segments=12, bevel=0.008))
            p.append(torus(0.062, 0.006, (cx, cy, 0.25), mat_name="MAT_Steel", major_seg=12, minor_seg=4))
        p.append(cylinder(0.062, 0.15, (0.18, -0.10, 0.23), rot=(radians(60), 0, radians(32)),
                          mat_name="MAT_FactoryRedSteel", segments=12, bevel=0.008))
        p.append(cylinder(0.064, 0.15, (0.64, -0.10, 0.075), rot=(pi * 0.5, 0, radians(42)),
                          mat_name="MAT_Chrome", segments=12, bevel=0.008))
        for lx, ly, lyaw in [(0.48, 0.34, 0.4), (-0.48, -0.36, -0.5), (0.72, 0.16, 0.9)]:
            p.append(box((0.20, 0.10, 0.008), (lx, ly, 0.008), rot=(0, 0, lyaw),
                         mat_name="MAT_Paper", bevel=0.003))
        p.append(box((0.34, 0.24, 0.03), (-0.10, 0.02, 0.27), rot=(0, 0, radians(18)),
                     mat_name="MAT_Paper", bevel=0.01))
    else:
        # Peces metàl·liques: dues rodes dentades, tubs doblegats, planxes i un drap.
        for gx, gy, gz, gr in [(-0.18, 0.08, 0.15, 0.12), (0.18, -0.10, 0.14, 0.10)]:
            p.append(torus(gr, 0.022, (gx, gy, gz), mat_name="MAT_Iron", major_seg=16, minor_seg=6))
            p.append(cylinder(gr * 0.32, 0.05, (gx, gy, gz), mat_name="MAT_Steel", segments=12))
            for k in range(8):
                a = tau * k / 8.0
                p.append(box((0.045, 0.045, 0.04), (gx + cos(a) * (gr + 0.028), gy + sin(a) * (gr + 0.028), gz),
                             rot=(0, 0, a), mat_name="MAT_Iron", bevel=0.006))
        p.append(cyl_between((-0.28, -0.10, 0.13), (0.08, 0.14, 0.21), 0.032, "MAT_Rust", segments=10))
        p.append(cyl_between((0.08, 0.14, 0.21), (0.28, 0.06, 0.25), 0.032, "MAT_Rust", segments=10))
        p.append(cyl_between((-0.12, 0.18, 0.12), (0.12, 0.22, 0.28), 0.025, "MAT_Steel", segments=10))
        p.append(box((0.42, 0.30, 0.035), (-0.10, -0.10, 0.25), rot=(radians(12), radians(-9), radians(22)),
                     mat_name="MAT_Steel", bevel=0.008))
        p.append(box((0.30, 0.20, 0.03), (0.20, 0.16, 0.30), rot=(radians(-8), radians(6), radians(-16)),
                     mat_name="MAT_Rust", bevel=0.008))
        p.append(box((0.36, 0.25, 0.045), (-0.08, 0.04, 0.31), rot=(0, 0, radians(-14)),
                     mat_name="MAT_FactoryClothBlue", bevel=0.015))
        p.append(box((0.24, 0.16, 0.035), (0.62, 0.26, 0.02), rot=(0, 0, radians(28)),
                     mat_name="MAT_Rust", bevel=0.008))
        p.append(cylinder(0.05, 0.06, (-0.62, 0.12, 0.032), rot=(radians(10), 0, 0),
                          mat_name="MAT_Iron", segments=12, bevel=0.008))
    return finish_grounded(p, export_name)


def fb_crate_open_cans():
    return fb_crate_open("cans", "FB_CrateOpenCans")


def fb_crate_open_parts():
    return fb_crate_open("parts", "FB_CrateOpenParts")


def fb_spool_rack_tipped():
    p = []
    # Prestatgeria de bobines tombada de costat: marc ajagut, taulells solts i bobines escampades.
    for sy in (-0.62, 0.62):
        p.append(box((2.42, 0.08, 0.08), (0, sy, 0.04), mat_name="MAT_Iron", bevel=0.012))
    for sx in (-1.17, 1.17):
        p.append(box((0.08, 1.32, 0.08), (sx, 0, 0.04), mat_name="MAT_Iron", bevel=0.012))
    for sx in (-0.38, 0.38):
        p.append(box((0.07, 1.28, 0.07), (sx, 0, 0.04), mat_name="MAT_Iron", bevel=0.01))
    # Taulells de fusta arrencats i tombats.
    p.append(box((2.20, 0.56, 0.05), (-0.06, -0.27, 0.12), rot=(radians(4), radians(-3), radians(6)),
                 mat_name="MAT_Plywood", bevel=0.01))
    p.append(box((1.88, 0.50, 0.05), (0.12, 0.34, 0.135), rot=(radians(-6), radians(4), radians(-7)),
                 mat_name="MAT_Plywood", bevel=0.01))
    # Muntants deformats que sobresurten del marc.
    p.append(box((0.07, 0.07, 0.56), (-1.16, -0.58, 0.25), rot=(radians(18), radians(52), radians(8)),
                 mat_name="MAT_FactoryBlueSteel", bevel=0.01))
    p.append(box((0.07, 0.07, 0.44), (1.10, 0.56, 0.20), rot=(radians(-22), radians(-45), radians(-5)),
                 mat_name="MAT_FactoryBlueSteel", bevel=0.01))
    p.append(box((0.07, 0.07, 0.50), (0.44, -0.60, 0.22), rot=(radians(30), radians(12), radians(-18)),
                 mat_name="MAT_Iron", bevel=0.01))
    # Bobines tirades per terra (de costat i una de dreta) amb pestanyes de roure.
    cols = ("MAT_FactoryClothRed", "MAT_FactoryClothBlue", "MAT_FactoryClothCream")
    spools = [
        (-0.62, 0.26, 0.19, 0.19, "side"), (0.42, -0.14, 0.21, 0.20, "side"),
        (1.06, 0.38, 0.16, 0.15, "side"), (-0.18, 0.58, 0.15, 0.14, "side"),
        (0.78, -0.58, 0.17, 0.16, "upright"), (-1.10, -0.18, 0.13, 0.12, "side"),
    ]
    for i, (sx, sy, r, zc, pose) in enumerate(spools):
        cm = cols[i % 3]
        if pose == "upright":
            p.append(cylinder(r, 0.40, (sx, sy, zc), mat_name=cm, segments=12, bevel=0.015))
            for dz in (-0.20, 0.20):
                p.append(cylinder(r + 0.025, 0.035, (sx, sy, zc + dz), mat_name="MAT_ChurchOak", segments=12, bevel=0.006))
        else:
            p.append(cylinder(r, 0.42, (sx, sy, zc), rot=(0, pi * 0.5, 0), mat_name=cm, segments=12, bevel=0.015))
            for dx in (-0.20, 0.20):
                p.append(cylinder(r + 0.025, 0.035, (sx + dx, sy, zc), rot=(0, pi * 0.5, 0),
                                  mat_name="MAT_ChurchOak", segments=12, bevel=0.006))
    # Teles tirades i cistella bolcada.
    p.append(box((0.90, 0.46, 0.028), (-0.58, 0.04, 0.155), rot=(radians(4), 0, radians(14)),
                 mat_name="MAT_FactoryClothRed", bevel=0.01))
    p.append(box((1.02, 0.52, 0.025), (0.38, 0.50, 0.014), rot=(0, 0, radians(-24)),
                 mat_name="MAT_FactoryClothCream", bevel=0.008))
    p.append(box((0.66, 0.34, 0.025), (-0.36, -0.54, 0.014), rot=(0, 0, radians(18)),
                 mat_name="MAT_FactoryClothBlue", bevel=0.008))
    p.append(box((0.52, 0.38, 0.30), (-0.94, 0.46, 0.16), rot=(0, 0, radians(24)),
                 mat_name="MAT_Cardboard", bevel=0.02))
    p.append(box((0.40, 0.28, 0.08), (-0.94, 0.46, 0.31), rot=(radians(12), 0, radians(10)),
                 mat_name="MAT_FactoryClothCream", bevel=0.015))
    return finish_grounded(p, "FB_SpoolRackTipped")


def fb_cardboard_collapsed():
    p = []
    # Caixa de cartró xafada i oberta amb solapes estripades i papers a terra.
    p.append(box((0.86, 0.64, 0.025), (0, 0, 0.013), mat_name="MAT_Cardboard", bevel=0.01))
    p.append(box((0.84, 0.04, 0.26), (0, -0.36, 0.155), rot=(radians(-36), 0, 0),
                 mat_name="MAT_Cardboard", bevel=0.01))
    p.append(box((0.80, 0.04, 0.24), (0.02, 0.35, 0.145), rot=(radians(44), 0, radians(5)),
                 mat_name="MAT_Cardboard", bevel=0.01))
    p.append(box((0.04, 0.58, 0.22), (-0.42, 0.02, 0.14), rot=(0, radians(-38), radians(7)),
                 mat_name="MAT_Cardboard", bevel=0.01))
    p.append(box((0.04, 0.54, 0.17), (0.42, -0.01, 0.125), rot=(0, radians(52), radians(-6)),
                 mat_name="MAT_Cardboard", bevel=0.01))
    p.append(box((0.30, 0.024, 0.42), (-0.24, -0.05, 0.07), rot=(0, radians(10), radians(28)),
                 mat_name="MAT_Cardboard", bevel=0.008))
    p.append(box((0.24, 0.02, 0.32), (0.28, 0.08, 0.06), rot=(0, radians(-14), radians(-38)),
                 mat_name="MAT_Cardboard", bevel=0.008))
    # Paper i cartró estripat escampats.
    for lx, ly, lyaw in [(0.62, 0.34, 0.5), (-0.62, 0.24, -0.4), (0.48, -0.44, 0.9), (-0.24, -0.56, -0.7)]:
        p.append(box((0.24, 0.15, 0.008), (lx, ly, 0.008), rot=(0, 0, lyaw), mat_name="MAT_Paper", bevel=0.003))
    for bx, by, byaw in [(0.60, -0.18, -0.15), (-0.68, -0.12, 0.3)]:
        p.append(box((0.22, 0.12, 0.012), (bx, by, 0.01), rot=(0, 0, byaw), mat_name="MAT_Cardboard", bevel=0.004))
    p.append(sphere(0.09, (0.42, 0.06, 0.062), mat_name="MAT_Paper", scale=(1.2, 1.0, 0.65), segments=8, rings=4))
    return finish_grounded(p, "FB_CardboardCollapsed")


def fb_scrap_pile():
    p = []
    rng = random.Random(45)
    # Planxes i biguetes doblegades apilades.
    plates = [
        ((0.78, 0.56, 0.045), (0.0, 0.0, 0.075), (0.03, 0.10, 0.28), "MAT_Rust"),
        ((0.62, 0.46, 0.045), (-0.24, -0.08, 0.15), (-0.12, 0.14, -0.38), "MAT_Iron"),
        ((0.56, 0.36, 0.04), (0.24, 0.16, 0.235), (0.10, -0.16, 0.55), "MAT_Steel"),
        ((0.42, 0.52, 0.035), (-0.10, 0.28, 0.275), (0.24, 0.12, 0.95), "MAT_Rust"),
        ((0.34, 0.30, 0.05), (0.36, -0.26, 0.12), (-0.16, 0.22, -0.62), "MAT_Iron"),
        ((0.70, 0.10, 0.08), (-0.04, -0.30, 0.085), (0.10, 0.16, 0.20), "MAT_Rust"),
    ]
    for sz, loc, rot, mat in plates:
        p.append(box(sz, loc, rot=rot, mat_name=mat, bevel=0.008))
    # Tubs doblegats i barres creuades.
    pipes = [
        ((-0.56, -0.28, 0.055), (-0.12, 0.02, 0.19), 0.045, "MAT_Rust"),
        ((-0.12, 0.02, 0.19), (0.34, 0.22, 0.36), 0.045, "MAT_Rust"),
        ((0.38, -0.38, 0.05), (0.10, -0.08, 0.24), 0.035, "MAT_Iron"),
        ((0.10, -0.08, 0.24), (-0.24, 0.12, 0.43), 0.035, "MAT_Iron"),
        ((-0.34, 0.36, 0.045), (0.02, 0.40, 0.12), 0.04, "MAT_Steel"),
        ((0.42, 0.34, 0.05), (0.54, 0.02, 0.23), 0.032, "MAT_Rust"),
    ]
    for p0, p1, r, mat in pipes:
        p.append(cyl_between(p0, p1, r, mat, segments=10))
    # Rodes dentades i un engranatge solt.
    for gx, gy, gz, gr in [(-0.34, -0.12, 0.09, 0.14), (0.28, 0.10, 0.15, 0.12), (0.10, 0.42, 0.06, 0.09)]:
        p.append(cylinder(gr, 0.055, (gx, gy, gz), mat_name="MAT_Iron", segments=18, bevel=0.01))
        p.append(cylinder(gr * 0.34, 0.09, (gx, gy, gz), mat_name="MAT_Steel", segments=12))
        for k in range(8):
            a = tau * k / 8.0
            p.append(box((0.055, 0.055, 0.06), (gx + cos(a) * (gr + 0.032), gy + sin(a) * (gr + 0.032), gz),
                         rot=(0, 0, a), mat_name="MAT_Iron", bevel=0.008))
    # Molles, cargols i ferros petits.
    for i in range(5):
        cx = rng.uniform(-0.5, 0.5)
        cy = rng.uniform(-0.42, 0.42)
        p.append(cylinder(rng.uniform(0.02, 0.045), rng.uniform(0.12, 0.24), (cx, cy, 0.03),
                          rot=(pi * 0.5, 0, rng.uniform(0, tau)),
                          mat_name="MAT_Steel" if i % 2 == 0 else "MAT_Rust", segments=8))
    for i in range(4):
        cx = rng.uniform(-0.46, 0.46)
        cy = rng.uniform(-0.36, 0.36)
        p.append(box((rng.uniform(0.12, 0.26), rng.uniform(0.06, 0.12), 0.04),
                     (cx, cy, 0.02), rot=(0, 0, rng.uniform(0, 3.0)), mat_name="MAT_Iron", bevel=0.006))
    return finish_grounded(p, "FB_ScrapPile")


# ---------------------------------------------------------------------------
#  COMUNS: transport, lampares, vestidor, oficina i carreto
# ---------------------------------------------------------------------------

def fb_conveyor(stalled=False):
    p = []
    # Bastidor pintat, corretja i corrons
    for sy in (-0.36, 0.36):
        p.append(box((4.0, 0.08, 0.18), (0, sy, 0.72), mat_name="MAT_FactoryGreenSteel", bevel=0.012))
        p.append(box((4.0, 0.045, 0.055), (0, sy - (0.04 if sy < 0 else -0.04), 0.83),
                     mat_name="MAT_Steel", bevel=0.008))
    if not stalled:
        p.append(box((4.0, 0.62, 0.04), (0, 0, 0.865), mat_name="MAT_FactoryBelt", bevel=0.008))
    else:
        # Corretja estripada i penjant en tres trossos, amb un tram caigut a terra.
        p.append(box((1.30, 0.60, 0.035), (-1.25, 0, 0.835), rot=(0, radians(4), radians(-3.5)),
                     mat_name="MAT_FactoryBelt", bevel=0.008))
        p.append(box((0.82, 0.58, 0.035), (-0.12, 0.02, 0.79), rot=(radians(6), radians(11), radians(5)),
                     mat_name="MAT_FactoryBelt", bevel=0.008))
        p.append(box((0.72, 0.58, 0.035), (1.42, 0.0, 0.71), rot=(radians(-13), 0, radians(8)),
                     mat_name="MAT_FactoryBelt", bevel=0.008))
        p.append(box((0.88, 0.42, 0.03), (-0.35, -0.72, 0.03), rot=(0, 0, radians(24)),
                     mat_name="MAT_FactoryBelt", bevel=0.008))
    for sx in (-1.92, 1.92):
        p.append(cylinder(0.13, 0.64, (sx, 0, 0.85), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel",
                          segments=20, bevel=0.008))
        p.append(cylinder(0.055, 0.70, (sx, 0, 0.85), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron",
                          segments=12))
    # Corrons de retorn i potes
    for i in range(4):
        x = -1.2 + i * 0.8
        if stalled and i == 2:
            # Corró desmuntat: només el suport buit i el coixinet rovellat.
            p.append(torus(0.085, 0.03, (x, 0.24, 0.70), rot=(0, pi * 0.5, 0), mat_name="MAT_Rust",
                           major_seg=14, minor_seg=6))
            continue
        p.append(cylinder(0.06, 0.72, (x, 0, 0.70), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel", segments=14))
        for sy in (-0.33, 0.33):
            p.append(box((0.08, 0.08, 0.62), (x, sy, 0.31), mat_name="MAT_FactoryBlueSteel", bevel=0.01))
            p.append(box((0.20, 0.20, 0.03), (x, sy, 0.015), mat_name="MAT_Iron", bevel=0.006))
            p.append(box((0.06, 0.05, 0.55), (x, sy, 0.38), rot=(radians(16 if sy > 0 else -16), 0, 0),
                         mat_name="MAT_FactoryBlueSteel", bevel=0.008))
        p.append(box((0.06, 0.62, 0.06), (x, 0, 0.16), mat_name="MAT_FactoryBlueSteel", bevel=0.008))
    # Tensionador i motorreductor lateral
    for sy in (-0.40, 0.40):
        p.append(cylinder(0.055, 0.09, (1.55, sy, 0.58), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron", segments=12))
    p.append(box((0.46, 0.34, 0.32), (1.45, 0.56, 0.55), mat_name="MAT_FactoryBlueSteel", bevel=0.02))
    for i in range(4):
        p.append(box((0.035, 0.05, 0.38), (1.31 + i * 0.09, 0.56, 0.55), mat_name="MAT_Steel", bevel=0.006))
    p.append(cylinder(0.16, 0.18, (1.45, 0.56, 0.78), mat_name="MAT_Iron", segments=16, bevel=0.01))
    p.append(cyl_between((1.45, 0.56, 0.62), (1.92, 0.0, 0.82), 0.05, "MAT_Rust", segments=12))
    # Caixa de parada d'emergencia
    p.append(box((0.16, 0.10, 0.20), (-0.45, -0.43, 0.72), mat_name="MAT_FactoryCreamSteel", bevel=0.012))
    p.append(cylinder(0.045, 0.04, (-0.45, -0.49, 0.75), rot=(pi * 0.5, 0, 0), mat_name="MAT_FactoryRedSteel", segments=14))
    if stalled:
        # Tapa del motor caiguda, barana doblegada, cable penjant, llaunes i etiquetes a terra.
        p.append(box((0.40, 0.34, 0.035), (1.48, 0.60, 0.92), rot=(radians(12), radians(24), radians(8)),
                     mat_name="MAT_Rust", bevel=0.01))
        p.append(box((1.30, 0.045, 0.16), (0.38, -0.49, 0.48), rot=(0, radians(22), radians(14)),
                     mat_name="MAT_FactoryGreenSteel", bevel=0.01))
        p.append(cyl_between((1.45, 0.56, 0.46), (1.20, 0.40, 0.12), 0.024, "MAT_Rubber", segments=8))
        p.append(cyl_between((1.20, 0.40, 0.12), (0.86, -0.26, 0.045), 0.020, "MAT_Rubber", segments=8))
        for cx, cy, ang, cm in [(-1.92, -0.56, 0.35, "MAT_Chrome"), (-1.42, -0.72, 1.15, "MAT_FactoryCreamSteel"),
                                (0.68, -0.62, 2.05, "MAT_Chrome"), (1.66, -0.56, 0.72, "MAT_FactoryCreamSteel"),
                                (2.12, -0.44, 2.65, "MAT_Chrome")]:
            p.append(cylinder(0.065, 0.15, (cx, cy, 0.066), rot=(pi * 0.5, 0, ang), mat_name=cm,
                              segments=12, bevel=0.008))
        for lx, ly, lyaw in [(-1.15, -0.66, 0.4), (-0.55, -0.56, -0.3), (0.32, -0.55, 0.8),
                             (1.26, -0.62, -0.6), (1.95, -0.36, 0.25)]:
            p.append(box((0.20, 0.13, 0.008), (lx, ly, 0.008), rot=(0, 0, lyaw),
                         mat_name="MAT_Paper", bevel=0.003))
        p.append(cyl_between((0.75, 0.72, 0.30), (0.45, 0.58, 0.05), 0.055, "MAT_FactoryGreenSteel", segments=10))
        p.append(box((0.18, 0.12, 0.03), (0.42, 0.56, 0.03), rot=(0, 0, radians(25)), mat_name="MAT_Steel", bevel=0.006))
    return finish_grounded(p, "FB_ConveyorStalled" if stalled else "FB_Conveyor")


def fb_can_tray():
    p = []
    p.append(box((1.16, 0.46, 0.02), (0, 0, 0.01), mat_name="MAT_FactoryGreenSteel", bevel=0.006))
    for sy in (-0.23, 0.23):
        p.append(box((1.16, 0.025, 0.055), (0, sy, 0.035), mat_name="MAT_FactoryGreenSteel", bevel=0.005))
    for row, sy in enumerate((-0.115, 0.115)):
        for i in range(5):
            x = -0.44 + i * 0.22
            if row == 1 and i == 3:
                continue  # forat a la cinta
            p.append(cylinder(0.072, 0.16, (x, sy, 0.105), mat_name="MAT_Chrome", segments=18, bevel=0.008))
            band = "MAT_FactoryRedSteel" if (i + row) % 2 == 0 else "MAT_FactoryCreamSteel"
            p.append(cylinder(0.075, 0.085, (x, sy, 0.108), mat_name=band, segments=18))
            p.append(torus(0.072, 0.008, (x, sy, 0.185), mat_name="MAT_Steel", major_seg=16, minor_seg=5))
    return finish_asset(p, "FB_CanTray")


def fb_labeler_machine(stalled=False):
    p = []
    p.append(box((2.5, 1.8, 0.22), (0, 0, 0.11), mat_name="MAT_ConcreteDark", bevel=0.025))
    # Cos principal amb panells d'accés
    p.append(box((2.3, 1.5, 1.75), (0, 0, 1.10), mat_name="MAT_FactoryGreenSteel", bevel=0.035))
    for sx in (-0.56, 0.56):
        if stalled and sx > 0:
            # Panell despenjat obert: buit fosc i cables solts.
            p.append(box((0.86, 0.03, 1.30), (sx, -0.755, 1.04), mat_name="MAT_BlackPaint", bevel=0.015))
            for k in range(3):
                p.append(cyl_between((sx - 0.26 + k * 0.22, -0.78, 1.46),
                                     (sx - 0.18 + k * 0.18, -0.90, 1.05), 0.015, "MAT_Rubber", segments=8))
            continue
        p.append(box((0.88, 0.04, 1.32), (sx, -0.765, 1.04), mat_name="MAT_FactoryCreamSteel", bevel=0.02))
        for sy2 in (-0.80,):
            # Les barres queden 1,5 cm per davant de les llates verdes i
            # esglaonades entre elles perquè cap cara no sigui coplanar.
            p.append(box((0.12, 0.05, 0.045), (sx + 0.31, sy2 - 0.015, 1.04), mat_name="MAT_Steel", bevel=0.01))
            p.append(box((0.045, 0.05, 0.22), (sx + 0.31, sy2, 1.04), mat_name="MAT_Steel", bevel=0.008))
        for sz in (0.55, 1.50):
            p.append(cylinder(0.028, 0.12, (sx - 0.38, -0.79, sz), mat_name="MAT_Iron", segments=10))
        for i in range(4):
            p.append(box((0.035, 0.03, 0.62), (sx - 0.30 + i * 0.20, -0.795, 1.12),
                         mat_name="MAT_FactoryGreenSteel", bevel=0.006))
    # Finestra d'inspeccio i boca de pas de la cinta (per davant dels panells
    # perque les cares no quedin coplanars).
    p.append(box((0.72, 0.04, 0.42), (0, -0.785, 1.72), mat_name="MAT_BlackPaint", bevel=0.015))
    p.append(box((0.62, 0.02, 0.32), (0, -0.812, 1.72), mat_name="MAT_GlassDirty", bevel=0.006))
    for sx in (-1.17, 1.17):
        p.append(box((0.08, 0.95, 0.72), (sx, 0, 1.02), mat_name="MAT_FactoryGreenSteel", bevel=0.02))
        p.append(box((0.04, 0.76, 0.58), (sx + (0.05 if sx > 0 else -0.05), 0, 1.02),
                     mat_name="MAT_BlackPaint", bevel=0.01))
    # Quadre de control amb pantalla, manometres i botons
    p.append(box((0.46, 0.18, 0.58), (0.86, -0.86, 1.32), rot=(radians(-8), 0, 0),
                 mat_name="MAT_FactoryCreamSteel", bevel=0.025))
    p.append(box((0.30, 0.03, 0.20), (0.86, -0.955, 1.43),
                 mat_name="MAT_BlackPaint" if stalled else "MAT_ScreenGreen", bevel=0.008))
    p += gauge((0.76, -0.955, 1.17), 0.065)
    p += gauge((0.93, -0.955, 1.17), 0.065)
    pilots = ("MAT_BlackPaint", "MAT_BlackPaint", "MAT_BlackPaint") if stalled else (
        "MAT_FactoryRedSteel", "MAT_GreenLight", "MAT_AmberLight")
    for i, m in enumerate(pilots):
        p.append(cylinder(0.026, 0.03, (0.72 + i * 0.10, -0.955, 1.03), rot=(pi * 0.5, 0, 0),
                          mat_name=m, segments=12))
    # Tremuja, bobina d'etiquetes i conducte
    p.append(frustum(0.92, 0.76, 0.42, 0.36, 1.98, 2.55, mat_name="MAT_Steel", loc=(0.25, 0.10, 0), bevel=0.02))
    p.append(box((0.46, 0.40, 0.08), (0.25, 0.10, 2.57), mat_name="MAT_FactoryBlueSteel", bevel=0.015))
    p.append(cylinder(0.36, 0.11, (-0.72, 0.20, 2.20), rot=(pi * 0.5, 0, 0), mat_name="MAT_FactoryCreamSteel",
                      segments=24, bevel=0.015))
    p.append(cylinder(0.12, 0.24, (-0.72, 0.20, 2.20), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron", segments=14))
    p.append(box((0.08, 0.08, 0.55), (-0.72, 0.20, 1.93), mat_name="MAT_Steel", bevel=0.012))
    p.append(cyl_between((-0.72, 0.28, 2.20), (0.10, 0.26, 1.82), 0.018, "MAT_Paper", segments=8))
    p.append(cyl_between((0.25, 0.30, 2.55), (0.25, 0.30, 2.78), 0.13, "MAT_Rust", segments=14))
    p.append(cylinder(0.085, 0.22, (1.02, 0.45, 2.32), mat_name="MAT_FactoryGreenSteel", segments=14))
    p.append(cylinder(0.045, 0.16, (1.02, 0.45, 2.50), mat_name="MAT_FactoryRedSteel", segments=12))
    p.append(cylinder(0.045, 0.16, (1.02, 0.45, 2.64), mat_name="MAT_AmberLight", segments=12))
    for x in (-0.9, 0.9):
        # Potes posteriors 1 cm més enrere que la cara del cos (sense z-fighting).
        p.append(box((0.14, 0.14, 0.12), (x, 0.69, 0.24), mat_name="MAT_Iron", bevel=0.02))
    if stalled:
        # Panell frontal caigut a terra, bobina desmuntada, etiquetes i cables solts.
        p.append(box((0.80, 0.64, 0.045), (1.62, -0.52, 0.10), rot=(0, radians(8), radians(-22)),
                     mat_name="MAT_FactoryCreamSteel", bevel=0.02))
        p.append(box((0.56, 0.06, 0.035), (1.58, -0.56, 0.135), rot=(0, radians(8), radians(-22)),
                     mat_name="MAT_FactoryGreenSteel", bevel=0.008))
        p.append(cylinder(0.36, 0.11, (0.52, -1.26, 0.365), rot=(pi * 0.5, 0, 0), mat_name="MAT_FactoryCreamSteel",
                          segments=22, bevel=0.015))
        p.append(cylinder(0.12, 0.24, (0.52, -1.26, 0.365), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron", segments=14))
        p.append(cyl_between((0.52, -1.26, 0.365), (-0.18, -1.12, 0.03), 0.014, "MAT_Paper", segments=6))
        p.append(cyl_between((-0.18, -1.12, 0.03), (0.15, -1.35, 0.022), 0.014, "MAT_Paper", segments=6))
        for lx, ly, lyaw in [(-0.55, -1.12, 0.4), (0.95, -1.02, -0.5), (1.52, 0.18, 0.9),
                             (-1.38, -0.95, 0.2), (0.22, -0.98, -0.7)]:
            p.append(box((0.26, 0.11, 0.008), (lx, ly, 0.01), rot=(0, 0, lyaw),
                         mat_name="MAT_Paper", bevel=0.003))
        p.append(cyl_between((1.02, 0.45, 2.32), (1.36, 0.62, 1.62), 0.022, "MAT_Rubber", segments=8))
        p.append(cyl_between((1.36, 0.62, 1.62), (1.38, 0.72, 0.30), 0.022, "MAT_Rubber", segments=8))
        p.append(box((0.66, 0.04, 0.48), (0.25, 0.10, 2.06), rot=(radians(-24), radians(8), 0),
                     mat_name="MAT_Steel", bevel=0.02))
        p.append(box((0.18, 0.55, 0.08), (-0.9, -0.88, 0.14), rot=(radians(4), 0, radians(18)),
                     mat_name="MAT_Rust", bevel=0.012))
    return finish_grounded(p, "FB_LabelerStalled" if stalled else "FB_LabelerMachine")


def fb_retort():
    p = []
    # Autoclau horitzontal sobre dos selles
    p.append(cylinder(0.74, 3.0, (-0.15, 0, 1.28), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel",
                      segments=30, bevel=0.02))
    for x in (-1.68, 1.38):
        p.append(cylinder(0.78, 0.12, (x, 0, 1.28), rot=(0, pi * 0.5, 0), mat_name="MAT_FactoryBlueSteel",
                          segments=30, bevel=0.02))
    for x in (-1.25, 0.95):
        p.append(box((0.34, 1.30, 0.28), (x, 0, 0.92), mat_name="MAT_ConcreteDark", bevel=0.025))
        for sy in (-0.55, 0.55):
            p.append(box((0.42, 0.14, 0.86), (x, sy, 0.45), mat_name="MAT_ConcreteDark", bevel=0.02))
        p.append(box((0.42, 1.24, 0.14), (x, 0, 0.08), mat_name="MAT_ConcreteDark", bevel=0.015))
    # Porta frontal amb brides i volant central
    p.append(cylinder(0.70, 0.14, (1.52, 0, 1.28), rot=(0, pi * 0.5, 0), mat_name="MAT_FactoryBlueSteel",
                      segments=30, bevel=0.02))
    p.append(cylinder(0.56, 0.10, (1.62, 0, 1.28), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel",
                      segments=28, bevel=0.02))
    for i in range(8):
        a = tau * i / 8.0
        p.append(box((0.16, 0.10, 0.16), (1.62, cos(a) * 0.62, 1.28 + sin(a) * 0.62),
                     rot=(a, 0, 0), mat_name="MAT_Iron", bevel=0.02))
    p += handwheel((1.72, 0, 1.28), (1, 0, 0), 0.28, "MAT_FactoryRedSteel", spokes=6, tube=0.03)
    p.append(cylinder(0.07, 0.16, (1.66, 0, 1.28), rot=(0, pi * 0.5, 0), mat_name="MAT_Iron", segments=14))
    for sz in (-0.55, 0.55):
        p.append(cylinder(0.07, 0.36, (1.42, 0.76, 1.28 + sz), rot=(0, 0, 0), mat_name="MAT_Iron", segments=12))
    # Canonades de vapor, valvules i manometres damunt del cos
    p.append(cyl_between((-1.65, -0.22, 2.02), (0.90, -0.22, 2.02), 0.085, "MAT_Rust", segments=16))
    p.append(cyl_between((0.90, -0.22, 2.02), (0.90, -0.22, 1.86), 0.085, "MAT_Rust", segments=16))
    p.append(cyl_between((-0.35, -0.22, 2.02), (-0.35, -0.22, 2.28), 0.055, "MAT_Steel", segments=14))
    p += valve((-0.35, -0.22, 2.10), (0, 0, 1), 0.16)
    p.append(cyl_between((0.18, -0.22, 2.02), (0.18, -0.42, 2.20), 0.045, "MAT_Rust", segments=12))
    p += gauge((0.18, -0.46, 2.20), 0.108)
    p += gauge((-0.92, -0.68, 1.52), 0.10)
    p.append(box((0.12, 0.10, 0.46), (-0.92, -0.70, 1.62), mat_name="MAT_Iron", bevel=0.012))
    # Panell de control lateral i placa
    p.append(box((0.42, 0.16, 0.75), (-1.66, -0.62, 1.42), rot=(0, 0, radians(18)),
                 mat_name="MAT_FactoryCreamSteel", bevel=0.02))
    p.append(box((0.26, 0.03, 0.16), (-1.62, -0.72, 1.62), mat_name="MAT_ScreenGreen", bevel=0.006))
    for i, m in enumerate(("MAT_FactoryRedSteel", "MAT_GreenLight")):
        p.append(cylinder(0.032, 0.035, (-1.72 + i * 0.11, -0.72, 1.42), rot=(pi * 0.5, 0, 0),
                          mat_name=m, segments=12))
    p.append(box((0.42, 0.03, 0.12), (0.35, -0.75, 1.92), mat_name="MAT_FactoryCreamSteel", bevel=0.008))
    # Tapa superior amb brides
    p.append(box((0.55, 0.46, 0.08), (0.15, 0.0, 2.06), mat_name="MAT_FactoryBlueSteel", bevel=0.02))
    for sx in (-0.15, 0.45):
        for sy in (-0.15, 0.15):
            p.append(cylinder(0.04, 0.08, (sx, sy, 2.11), mat_name="MAT_Steel", segments=8))
    return finish_asset(p, "FB_Retort")


def fb_brine_tank():
    p = []
    # Diposit obert amb salmorra, aigües i pont agitador
    p.append(cylinder(1.02, 1.70, (0, 0, 0.88), mat_name="MAT_Steel", segments=30, bevel=0.02))
    p.append(lathe([(0.0, 1.74), (0.94, 1.74), (0.94, 1.705), (0.0, 1.705)], mat_name="MAT_FactoryBrine", segments=30))
    p.append(torus(1.04, 0.05, (0, 0, 1.74), mat_name="MAT_Steel", major_seg=30, minor_seg=8))
    for z in (0.35, 0.95, 1.52):
        p.append(torus(1.025, 0.028, (0, 0, z), mat_name="MAT_FactoryBlueSteel", major_seg=30, minor_seg=6))
    # Pont i agitador
    p.append(box((0.18, 2.30, 0.12), (0, 0, 1.92), mat_name="MAT_FactoryBlueSteel", bevel=0.02))
    p.append(cylinder(0.17, 0.42, (0, 0.16, 2.17), mat_name="MAT_FactoryGreenSteel", segments=18, bevel=0.015))
    p.append(cylinder(0.10, 0.22, (0, 0.16, 2.46), mat_name="MAT_FactoryRedSteel", segments=14))
    p.append(cylinder(0.035, 1.0, (0, 0.16, 1.40), mat_name="MAT_Steel", segments=10))
    for i in range(3):
        a = tau * i / 3.0
        p.append(box((0.55, 0.03, 0.10), (cos(a) * 0.26, 0.16 + sin(a) * 0.26, 1.05),
                     rot=(0, 0, a), mat_name="MAT_Steel", bevel=0.008))
    # Canonada lateral, valvula de buidat i escala
    p.append(cyl_between((1.06, 0.15, 0.22), (1.06, 0.15, 1.58), 0.085, "MAT_Rust", segments=16))
    p.extend(flange((1.06, 0.15, 0.9), (0, 0, 1), 0.13, 0.07, "MAT_Iron", bolts=6, bolt_r=0.016))
    p.append(cyl_between((-0.4, -1.04, 0.42), (0.4, -1.04, 0.42), 0.07, "MAT_Rust", segments=14))
    p += valve((0.0, -1.12, 0.44), (0, 1, 0), 0.16)
    for sz in (0.45, 0.90, 1.35):
        p.append(cyl_between((-0.22, 1.10, sz), (0.22, 1.10, sz), 0.028, "MAT_Iron", segments=10))
    for sx in (-0.24, 0.24):
        p.append(box((0.05, 0.05, 1.55), (sx, 1.10, 0.88), mat_name="MAT_FactoryBlueSteel", bevel=0.008))
    # Plataforma perillosa groga al voltant de la base
    p.append(cylinder(1.14, 0.04, (0, 0, 0.02), mat_name="MAT_HazardYellow", segments=30))
    return finish_asset(p, "FB_BrineTank")


def fb_fish_table():
    p = []
    # Taula de neteja d'acer inoxidable amb prestatge inferior i respatller
    for sx in (-1.10, 0.0, 1.10):
        for sy in (-0.44, 0.44):
            p.append(box((0.07, 0.07, 0.88), (sx, sy, 0.44), mat_name="MAT_Steel", bevel=0.01))
            p.append(box((0.14, 0.14, 0.03), (sx, sy, 0.015), mat_name="MAT_Iron", bevel=0.006))
    for sz in (0.18, 0.50):
        p.append(box((2.24, 0.05, 0.06), (0, 0.44, sz), mat_name="MAT_Steel", bevel=0.008))
        p.append(box((2.24, 0.05, 0.06), (0, -0.44, sz), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((2.24, 0.90, 0.04), (0, 0, 0.24), mat_name="MAT_Steel", bevel=0.01))
    p.append(box((2.50, 1.14, 0.06), (0, 0, 0.91), mat_name="MAT_Steel", bevel=0.018))
    p.append(box((2.50, 0.05, 0.24), (0, 0.55, 1.05), mat_name="MAT_Steel", bevel=0.012))
    p.append(box((0.05, 1.10, 0.08), (-1.26, 0, 0.97), mat_name="MAT_Steel", bevel=0.01))
    p.append(box((0.05, 1.10, 0.08), (1.26, 0, 0.97), mat_name="MAT_Steel", bevel=0.01))
    # Taller de fusta, safata i ganivets
    p.append(box((0.80, 0.56, 0.04), (0.72, -0.02, 0.96), mat_name="MAT_ChurchOak", bevel=0.012))
    p.append(box((0.54, 0.40, 0.05), (-0.78, -0.04, 0.965), mat_name="MAT_Plywood", bevel=0.01))
    p.append(box((0.30, 0.025, 0.02), (-0.78, -0.04, 0.995), rot=(0, 0, radians(24)), mat_name="MAT_Steel", bevel=0.004))
    p.append(box((0.24, 0.04, 0.025), (-0.42, 0.12, 0.975), rot=(0, 0, radians(-18)), mat_name="MAT_Chrome", bevel=0.004))
    p.append(cylinder(0.09, 0.20, (-1.02, 0.28, 1.04), mat_name="MAT_Steel", segments=14, bevel=0.008))
    # Aixeta i desguas
    p.append(cylinder(0.025, 0.16, (1.02, 0.28, 1.04), mat_name="MAT_Steel", segments=10))
    p.append(cyl_between((1.02, 0.28, 1.12), (1.02, 0.12, 1.18), 0.022, "MAT_Steel", segments=10))
    p.append(cylinder(0.075, 0.02, (1.10, 0.30, 0.945), mat_name="MAT_Iron", segments=14))
    return finish_asset(p, "FB_FishTable")


def fb_fish_crate():
    p = []
    # Caixa de peix de plastic blanc amb gel i tres peixos
    for sy in (-0.23, 0.23):
        for sz in (0.10, 0.26):
            p.append(box((0.62, 0.025, 0.11), (0, sy, sz), mat_name="MAT_HospitalWhite", bevel=0.008))
    for sx in (-0.31, 0.31):
        for i in range(3):
            p.append(box((0.025, 0.42, 0.045), (sx, 0, 0.07 + i * 0.095), mat_name="MAT_HospitalWhite", bevel=0.006))
    p.append(box((0.64, 0.48, 0.03), (0, 0, 0.02), mat_name="MAT_HospitalWhite", bevel=0.008))
    for i in range(5):
        p.append(sphere(0.16, (-0.22 + (i % 3) * 0.2, -0.12 + (i // 3) * 0.22, 0.15),
                        mat_name="MAT_HospitalWhite", scale=(1.2, 1.0, 0.35), segments=10, rings=5))
    for i, (x, y, yaw) in enumerate(((-0.10, 0.02, 0.3), (0.13, -0.06, -0.25), (0.02, 0.12, 2.6))):
        p.append(sphere(0.09, (x, y, 0.21), mat_name="MAT_Chrome", scale=(2.0, 0.55, 0.55),
                        segments=12, rings=6))
        p.append(prism_xz([(-0.06, 0.0), (0.06, 0.08), (0.05, -0.08)], 0.02, y=0.0,
                          mat_name="MAT_Steel", loc=(x + cos(yaw) * 0.18, y + sin(yaw) * 0.18, 0.21),
                          rot=(0, 0, yaw)))
    return finish_asset(p, "FB_FishCrate")


def fb_cold_shelf():
    p = []
    # Prestatgeria galvanitzada de cambra freda amb caixes congelades
    for sx in (-1.64, 0.0, 1.64):
        for sy in (-0.29, 0.29):
            p.append(box((0.07, 0.07, 2.38), (sx, sy, 1.19), mat_name="MAT_Steel", bevel=0.01))
        p.append(box((0.05, 0.58, 0.05), (sx, 0.0, 0.25), rot=(radians(28), 0, 0), mat_name="MAT_Steel", bevel=0.008))
    for sz in (0.12, 0.72, 1.32, 1.92, 2.38):
        p.append(box((3.34, 0.64, 0.055), (0, 0, sz), mat_name="MAT_Chrome", bevel=0.012))
        if sz < 2.3:
            p.append(box((3.34, 0.03, 0.09), (0, -0.33, sz + 0.03), mat_name="MAT_Steel", bevel=0.008))
    boxes = [
        (-1.10, 0.76, 0.62, 0.46, 0.42), (-0.32, 0.76, 0.66, 0.48, 0.44),
        (0.72, 0.76, 0.68, 0.48, 0.44), (1.30, 1.38, 0.46, 0.42, 0.38),
        (-0.98, 1.38, 0.64, 0.46, 0.42), (0.12, 1.38, 0.62, 0.46, 0.42),
        (-1.25, 2.00, 0.46, 0.42, 0.36), (0.78, 2.00, 0.62, 0.46, 0.42),
    ]
    for i, (x, ztop, sx2, sy2, sz2) in enumerate(boxes):
        mat = "MAT_Cardboard" if i % 3 != 0 else "MAT_HospitalWhite"
        p.append(box((sx2, sy2, sz2), (x, 0.0, ztop + sz2 * 0.5 - 0.42 + 0.42 - 0.42),
                     mat_name=mat, bevel=0.02))
        # Correcció: recolzem la caixa sobre el prestatge corresponent
        p[-1].location.z = (0.72 if ztop == 0.76 else (1.32 if ztop == 1.38 else 1.92)) + 0.028 + sz2 * 0.5
        p.append(box((sx2 + 0.02, 0.03, 0.06), (x, -sy2 * 0.5 - 0.01, p[-1].location.z),
                     mat_name="MAT_Paper", bevel=0.006))
    return finish_asset(p, "FB_ColdShelf")


def fb_compressor():
    p = []
    p.append(box((1.66, 0.82, 0.12), (0, 0, 0.06), mat_name="MAT_ConcreteDark", bevel=0.02))
    p.append(box((1.56, 0.74, 0.92), (0, 0, 0.58), mat_name="MAT_FactoryGreenSteel", bevel=0.03))
    # Aletes del condensador i graella
    for i in range(9):
        p.append(box((0.025, 0.03, 0.72), (-0.62 + i * 0.155, -0.38, 0.58), mat_name="MAT_Steel", bevel=0.005))
    p.append(box((1.44, 0.03, 0.05), (0, -0.385, 0.16), mat_name="MAT_Steel", bevel=0.008))
    p.append(box((1.44, 0.03, 0.05), (0, -0.385, 1.00), mat_name="MAT_Steel", bevel=0.008))
    # Ventilador superior amb corona i aspes
    p.append(cylinder(0.38, 0.10, (0.18, 0, 1.08), mat_name="MAT_FactoryBlueSteel", segments=24, bevel=0.015))
    p.append(torus(0.40, 0.025, (0.18, 0, 1.14), mat_name="MAT_Iron", major_seg=24, minor_seg=6))
    for i in range(5):
        a = tau * i / 5.0
        p.append(box((0.30, 0.10, 0.025), (0.18 + cos(a) * 0.18, sin(a) * 0.18, 1.14),
                     rot=(radians(16), 0, a), mat_name="MAT_Iron", bevel=0.006))
    p.append(cylinder(0.06, 0.08, (0.18, 0, 1.15), mat_name="MAT_Steel", segments=12))
    for a in range(0, 360, 60):
        p.append(bar3((0.18, 0, 1.17), (0.18 + cos(radians(a)) * 0.38, sin(radians(a)) * 0.38, 1.17),
                      0.02, 0.02, "MAT_Iron", 0.004))
    # Motor, diposit acumulador, canonades i quadre
    p.append(cylinder(0.24, 0.86, (-0.36, 0.0, 1.28), rot=(0, pi * 0.5, 0), mat_name="MAT_FactoryBlueSteel",
                      segments=20, bevel=0.02))
    p.append(cylinder(0.15, 1.12, (-0.36, 0.0, 1.30), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel", segments=16))
    p.append(box((0.30, 0.16, 0.48), (-0.62, -0.44, 0.64), mat_name="MAT_FactoryCreamSteel", bevel=0.015))
    p.append(box((0.20, 0.025, 0.12), (-0.62, -0.53, 0.74), mat_name="MAT_ScreenGreen", bevel=0.006))
    p.append(cylinder(0.03, 0.035, (-0.62, -0.53, 0.54), rot=(pi * 0.5, 0, 0), mat_name="MAT_RedLight", segments=10))
    p.append(cyl_between((0.66, 0.18, 0.55), (0.84, 0.18, 0.55), 0.06, "MAT_Rust", segments=12))
    p.append(cyl_between((0.84, 0.18, 0.55), (0.84, 0.18, 1.12), 0.06, "MAT_Rust", segments=12))
    p += valve((0.84, 0.18, 0.84), (0, 0, 1), 0.12)
    return finish_asset(p, "FB_Compressor")


def fb_cold_door():
    p = []
    # Fulla aillant blanca amb xapa d'acer, finestra i nansa
    p.append(box((1.90, 0.14, 2.55), (0, 0, 1.275), mat_name="MAT_HospitalWhite", bevel=0.025))
    for i in range(3):
        p.append(box((0.055, 0.17, 2.42), (-0.64 + i * 0.64, 0, 1.29), mat_name="MAT_Steel", bevel=0.01))
    for sy in (-0.08, 0.08):
        p.append(box((1.82, 0.025, 0.34), (0, sy, 0.28), mat_name="MAT_Steel", bevel=0.01))
        p.append(box((1.86, 0.012, 0.10), (0, sy * 1.0, 0.28), mat_name="MAT_FactoryBlueSteel", bevel=0.004))
    # Finestra rodona de vidre brut
    for sy in (-0.078, 0.078):
        p.append(cylinder(0.17, 0.04, (0.28, sy, 1.62), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel", segments=20, bevel=0.01))
        p.append(cylinder(0.135, 0.05, (0.28, sy, 1.62), rot=(pi * 0.5, 0, 0), mat_name="MAT_GlassWindow", segments=20))
    # Frontisses i pany de palanca
    for sz in (0.42, 1.28, 2.14):
        p.append(cylinder(0.045, 0.20, (-0.99, -0.03, sz), mat_name="MAT_Iron", segments=12, bevel=0.008))
    p.append(box((0.16, 0.19, 0.42), (0.82, 0.0, 1.18), mat_name="MAT_Iron", bevel=0.02))
    for sy in (-0.115, 0.115):
        p.append(cylinder(0.035, 0.10, (0.82, sy, 1.22), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel", segments=10))
        p.append(bar3((0.82, sy, 1.22), (0.62, sy, 1.10), 0.05, 0.035, "MAT_Steel", 0.01))
    # Junta de goma perimetral
    for sx in (-0.96, 0.96):
        p.append(box((0.03, 0.19, 2.56), (sx, 0, 1.275), mat_name="MAT_Rubber", bevel=0.008))
    for sz in (0.0, 2.56):
        p.append(box((1.93, 0.19, 0.03), (0, 0, sz), mat_name="MAT_Rubber", bevel=0.008))
    # Rètol de placa
    p.append(box((0.50, 0.02, 0.16), (-0.18, -0.082, 2.10), mat_name="MAT_FactoryBlueSteel", bevel=0.012))
    return finish_asset(p, "FB_ColdDoor")


def fb_loom(broken=False):
    name = "FB_LoomBroken" if broken else "FB_Loom"
    p = []
    tilt = radians(16) if broken else 0.0
    # Banc i pots de fusta
    p.append(box((2.0, 1.65, 0.14), (0, 0, 0.07), mat_name="MAT_ChurchOak", bevel=0.02))
    for x in (-0.92, 0.92):
        for y in (-0.72, 0.72):
            p.append(box((0.13, 0.15, 2.32), (x, y, 1.24), mat_name="MAT_Plywood", bevel=0.018))
    p.append(box((2.0, 0.16, 0.16), (0, -0.70, 2.36), mat_name="MAT_Plywood", bevel=0.02))
    # Biga superior (sencera o caiguda)
    if broken:
        p.append(box((2.0, 0.18, 0.16), (0.34, 0.70, 1.08), rot=(0, radians(-24), 0),
                     mat_name="MAT_Plywood", bevel=0.02))
        p.append(box((1.6, 0.55, 0.07), (0.26, -0.25, 0.12), rot=(radians(2), radians(4), radians(12)),
                     mat_name="MAT_FactoryClothRed", bevel=0.015))
    else:
        p.append(box((2.0, 0.18, 0.16), (0, 0.70, 2.44), mat_name="MAT_Plywood", bevel=0.02))
        # Ordit, pinta i lliç
        for i in range(17):
            x = -0.80 + i * 0.10
            p.append(cylinder(0.007, 1.42, (x, 0.02, 1.60), mat_name="MAT_FactoryClothCream", segments=5))
        p.append(box((1.82, 0.10, 0.09), (0, 0.02, 1.96), mat_name="MAT_ChurchOak", bevel=0.012))
        p.append(box((1.76, 0.06, 0.035), (0, 0.02, 1.60), mat_name="MAT_Steel", bevel=0.008))
        for x in (-0.52, 0.0, 0.52):
            p.append(box((0.035, 0.06, 1.2), (x, 0.02, 1.60), mat_name="MAT_Iron", bevel=0.008))
        p.append(cylinder(0.12, 1.62, (0, -0.44, 0.70), rot=(0, pi * 0.5, 0),
                          mat_name="MAT_FactoryClothBlue", segments=18, bevel=0.02))
    # Rotllo de tela frontal, pedals i llançadora
    p.append(cylinder(0.14, 1.66, (0, 0.56, 0.72), rot=(0, pi * 0.5, 0),
                      mat_name="MAT_FactoryClothRed" if broken else "MAT_FactoryClothCream",
                      segments=18, bevel=0.02))
    p.append(cylinder(0.05, 1.78, (0, 0.56, 0.72), rot=(0, pi * 0.5, 0), mat_name="MAT_Iron", segments=12))
    for x in (-0.48, 0.0, 0.48):
        p.append(box((0.28, 0.55, 0.06), (x, -0.36, 0.18), rot=(radians(-8), 0, 0),
                     mat_name="MAT_ChurchOak", bevel=0.01))
    p.append(box((0.36, 0.10, 0.08), (-0.28, -0.18, 1.52), mat_name="MAT_ChurchOak", bevel=0.012))
    p.append(cylinder(0.02, 0.50, (0, -0.80, 1.78), mat_name="MAT_Steel", segments=8))
    return finish_asset(p, name)


def fb_sewing_table():
    p = []
    p.append(box((2.20, 0.92, 0.08), (0, 0, 0.88), mat_name="MAT_ChurchOak", bevel=0.018))
    for sx in (-1.02, 1.02):
        for sy in (-0.36, 0.36):
            p.append(box((0.08, 0.08, 0.84), (sx, sy, 0.42), mat_name="MAT_Iron", bevel=0.012))
            p.append(box((0.16, 0.16, 0.025), (sx, sy, 0.012), mat_name="MAT_Iron", bevel=0.006))
        p.append(box((0.06, 0.76, 0.06), (sx, 0, 0.20), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((2.0, 0.06, 0.06), (0, 0.36, 0.78), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((0.58, 0.62, 0.42), (0.60, -0.04, 0.63), mat_name="MAT_Iron", bevel=0.015))
    p.append(box((0.48, 0.02, 0.30), (0.60, -0.36, 0.63), mat_name="MAT_Plywood", bevel=0.01))
    # Maquina de cosir de columna amb volant, capçal i agulla
    p.append(box((0.62, 0.30, 0.06), (-0.56, 0.02, 0.95), mat_name="MAT_BlackPaint", bevel=0.012))
    p.append(box((0.32, 0.26, 0.34), (-0.62, 0.02, 1.15), mat_name="MAT_BlackPaint", bevel=0.02))
    p.append(box((0.58, 0.15, 0.12), (-0.36, 0.02, 1.30), mat_name="MAT_BlackPaint", bevel=0.02))
    p.append(box((0.16, 0.18, 0.32), (-0.10, 0.02, 1.16), mat_name="MAT_BlackPaint", bevel=0.018))
    p.append(cylinder(0.018, 0.20, (-0.10, 0.02, 0.94), mat_name="MAT_Chrome", segments=8))
    p.append(cylinder(0.12, 0.08, (-0.80, 0.02, 1.28), rot=(pi * 0.5, 0, 0), mat_name="MAT_FactoryGreenSteel", segments=18, bevel=0.01))
    p.append(cylinder(0.06, 0.11, (-0.80, 0.02, 1.28), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel", segments=12))
    p.append(cylinder(0.016, 0.16, (-0.38, 0.02, 1.44), mat_name="MAT_Steel", segments=8))
    p.append(cylinder(0.05, 0.09, (-0.38, 0.02, 1.47), mat_name="MAT_FactoryClothCream", segments=12))
    p.append(box((0.42, 0.38, 0.015), (-0.10, -0.06, 0.925), rot=(0, 0, radians(8)),
                 mat_name="MAT_FactoryClothBlue", bevel=0.004))
    # Bobines i tisores
    for i, m in enumerate(("MAT_FactoryClothRed", "MAT_FactoryClothBlue", "MAT_FactoryClothCream")):
        p.append(cylinder(0.055, 0.20, (0.30 + i * 0.17, -0.10 + i * 0.06, 0.99), rot=(0, 0, pi * 0.5),
                          mat_name=m, segments=12, bevel=0.008))
    p.append(box((0.28, 0.018, 0.04), (0.76, 0.20, 0.94), rot=(0, radians(12), 0), mat_name="MAT_Steel", bevel=0.004))
    p.append(box((0.28, 0.018, 0.04), (0.76, 0.20, 0.94), rot=(0, radians(-12), 0), mat_name="MAT_Steel", bevel=0.004))
    return finish_asset(p, "FB_SewingTable")


def fb_spool_rack():
    rng = random.Random(12)
    p = []
    for sx in (-1.32, 0.0, 1.32):
        for sy in (-0.25, 0.25):
            p.append(box((0.07, 0.07, 2.48), (sx, sy, 1.24), mat_name="MAT_Iron", bevel=0.01))
    for sz in (0.14, 0.70, 1.26, 1.82, 2.38, 2.48):
        p.append(box((2.72, 0.60, 0.055), (0, 0, sz), mat_name="MAT_Plywood" if sz < 2.4 else "MAT_Iron", bevel=0.01))
    cols = ("MAT_FactoryClothRed", "MAT_FactoryClothBlue", "MAT_FactoryClothCream")
    for level in (0.70, 1.26, 1.82):
        for i in range(4):
            x = -1.02 + i * 0.68
            y = -0.08 + (i % 2) * 0.16
            r = 0.15 + 0.04 * ((i + level) % 2)
            p.append(cylinder(r, 0.44, (x, y, level + 0.0275 + r), rot=(0, pi * 0.5, 0),
                              mat_name=cols[(i + int(level * 10)) % 3], segments=12, bevel=0.012))
            for sx in (-0.24, 0.24):
                p.append(cylinder(r + 0.03, 0.035, (x + sx, y, level + 0.0275 + r), rot=(0, pi * 0.5, 0),
                                  mat_name="MAT_ChurchOak", segments=12, bevel=0.006))
    # Cistella de retalls a la lleixa baixa
    p.append(box((0.66, 0.46, 0.34), (-0.86, 0.0, 0.20), mat_name="MAT_Cardboard", bevel=0.025))
    p.append(box((0.54, 0.36, 0.10), (-0.86, 0.0, 0.41), rot=(0, 0, radians(14)), mat_name="MAT_FactoryClothCream", bevel=0.02))
    p.append(box((0.56, 0.40, 0.36), (0.74, 0.0, 0.21), mat_name="MAT_Cardboard", bevel=0.025))
    p.append(box((0.44, 0.32, 0.08), (0.74, 0.0, 0.42), rot=(0, 0, radians(-11)), mat_name="MAT_FactoryClothBlue", bevel=0.02))
    return finish_asset(p, "FB_SpoolRack")


def fb_dye_vat(name, liquid):
    p = []
    p.append(cylinder(1.02, 1.22, (0, 0, 0.61), mat_name="MAT_Steel", segments=30, bevel=0.02))
    p.append(lathe([(0.0, 1.24), (0.94, 1.24), (0.94, 1.20), (0.0, 1.20)], mat_name=liquid, segments=30))
    p.append(torus(1.04, 0.05, (0, 0, 1.22), mat_name="MAT_Steel", major_seg=30, minor_seg=8))
    for z in (0.28, 0.72, 1.10):
        p.append(torus(1.025, 0.028, (0, 0, z), mat_name="MAT_FactoryBlueSteel", major_seg=30, minor_seg=6))
    # Pont, motor i agitador
    p.append(box((2.40, 0.18, 0.12), (0, 0, 1.40), mat_name="MAT_FactoryBlueSteel", bevel=0.02))
    for sx in (-1.14, 1.14):
        p.append(box((0.14, 0.20, 0.24), (sx, 0, 1.26), mat_name="MAT_FactoryBlueSteel", bevel=0.02))
    p.append(cylinder(0.16, 0.38, (0.0, 0.12, 1.66), mat_name="MAT_FactoryGreenSteel", segments=18, bevel=0.015))
    p.append(cylinder(0.095, 0.20, (0.0, 0.12, 1.92), mat_name="MAT_FactoryRedSteel", segments=14))
    p.append(cylinder(0.035, 0.86, (0.0, 0.12, 0.98), mat_name="MAT_Steel", segments=10))
    for i in range(3):
        a = tau * i / 3.0
        p.append(box((0.52, 0.03, 0.10), (cos(a) * 0.24, 0.12 + sin(a) * 0.24, 0.70),
                     rot=(0, 0, a), mat_name="MAT_Steel", bevel=0.008))
    # Canonades de tint, valvula i escala
    p.append(cyl_between((1.06, 0.10, 0.25), (1.06, 0.10, 1.50), 0.075, "MAT_Rust", segments=14))
    p.append(cyl_between((1.06, 0.10, 1.50), (0.55, 0.10, 1.50), 0.075, "MAT_Rust", segments=14))
    p += valve((0.75, 0.10, 1.50), (0, 0, 1), 0.13)
    p.append(cyl_between((-0.42, -1.02, 0.38), (0.42, -1.02, 0.38), 0.07, "MAT_Rust", segments=14))
    p += valve((0.0, -1.10, 0.40), (0, 1, 0), 0.16)
    for sz in (0.38, 0.76, 1.12):
        p.append(cyl_between((-0.22, 1.08, sz), (0.22, 1.08, sz), 0.028, "MAT_Iron", segments=10))
    for sx in (-0.24, 0.24):
        p.append(box((0.05, 0.05, 1.30), (sx, 1.08, 0.66), mat_name="MAT_FactoryBlueSteel", bevel=0.008))
    p.append(cylinder(1.13, 0.04, (0, 0, 0.02), mat_name="MAT_HazardYellow", segments=30))
    return finish_asset(p, name)


def fb_folding_table():
    p = []
    for sx in (-1.14, 1.14):
        for sy in (-0.46, 0.46):
            p.append(box((0.08, 0.08, 0.76), (sx, sy, 0.38), mat_name="MAT_Iron", bevel=0.012))
            p.append(box((0.16, 0.16, 0.025), (sx, sy, 0.012), mat_name="MAT_Iron", bevel=0.006))
    p.append(box((2.36, 0.06, 0.06), (0, 0.46, 0.68), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((2.36, 0.06, 0.06), (0, -0.46, 0.28), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((2.60, 1.20, 0.08), (0, 0, 0.80), mat_name="MAT_Plywood", bevel=0.018))
    p.append(box((2.30, 0.90, 0.04), (0, 0, 0.28), mat_name="MAT_Plywood", bevel=0.012))
    p.append(cylinder(0.13, 2.0, (0.0, 0.0, 0.39), rot=(0, pi * 0.5, 0), mat_name="MAT_FactoryClothCream", segments=16, bevel=0.02))
    p.append(cylinder(0.12, 1.7, (0.1, 0.16, 0.48), rot=(0, pi * 0.5, 0), mat_name="MAT_FactoryClothRed", segments=16, bevel=0.02))
    # Piles de roba doblegada
    cols = ("MAT_FactoryClothCream", "MAT_FactoryClothBlue", "MAT_FactoryClothRed")
    for i in range(7):
        x = -0.82 + (i % 4) * 0.52
        y = -0.22 + (i // 4) * 0.42
        for k in range(2 + (i % 2)):
            p.append(box((0.46, 0.36, 0.055), (x + k * 0.012, y + k * 0.02, 0.865 + k * 0.052),
                         rot=(0, 0, radians(-6 + (i + k) * 4)), mat_name=cols[(i + k) % 3], bevel=0.016))
    p.append(box((0.28, 0.018, 0.04), (0.92, -0.30, 0.855), rot=(0, radians(12), 0), mat_name="MAT_Steel", bevel=0.004))
    p.append(box((0.28, 0.018, 0.04), (0.92, -0.30, 0.855), rot=(0, radians(-12), 0), mat_name="MAT_Steel", bevel=0.004))
    return finish_asset(p, "FB_FoldingTable")


def fb_cloth_trolley():
    p = []
    for sx in (-0.82, 0.82):
        for sy in (-0.28, 0.28):
            p.append(cylinder(0.035, 1.78, (sx, sy, 0.95), mat_name="MAT_Steel", segments=12))
            p.append(box((0.10, 0.10, 0.06), (sx, sy, 0.20), mat_name="MAT_Iron", bevel=0.01))
            p += caster((sx, sy, 0.09), 0.085, 0.045)
    for sz in (0.24, 1.80):
        for sy in (-0.28, 0.28):
            p.append(cylinder(0.03, 1.70, (0, sy, sz), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel", segments=10))
        for sx in (-0.82, 0.82):
            p.append(cylinder(0.03, 0.58, (sx, 0, sz), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel", segments=10))
    p.append(box((1.62, 0.04, 0.04), (0, 0.30, 1.02), mat_name="MAT_Steel", bevel=0.006))
    cols = ("MAT_FactoryClothRed", "MAT_FactoryClothBlue", "MAT_FactoryClothCream", "MAT_FactoryClothBlue")
    for i, m in enumerate(cols):
        x = -0.60 + i * 0.40
        p.append(box((0.34, 0.03, 0.98), (x, 0.30, 0.53), rot=(radians(1.5 if i % 2 == 0 else -1.5), 0, 0),
                     mat_name=m, bevel=0.01))
        p.append(box((0.34, 0.05, 0.05), (x, 0.30, 1.02), mat_name=m, bevel=0.008))
        p.append(bar3((x - 0.10, 0.30, 1.02), (x - 0.08, 0.30, 1.79), 0.022, 0.022, "MAT_Iron", 0.004))
    return finish_asset(p, "FB_ClothTrolley")


# ---------------------------------------------------------------------------
#  HIERROS: forja, enclusa, martell pilot, premsa, prestatges, grua i tall
# ---------------------------------------------------------------------------

def fb_forge():
    p = []
    # Cos de totxo refractari amb faixes i socol
    p.append(box((3.20, 2.80, 3.20), (0, 0, 1.60), mat_name="MAT_FactoryBrick", bevel=0.035))
    p.append(box((3.32, 2.92, 0.28), (0, 0, 0.14), mat_name="MAT_ConcreteDark", bevel=0.025))
    for z in (0.70, 1.55, 2.40, 3.10):
        p.append(box((3.26, 2.86, 0.10), (0, 0, z), mat_name="MAT_FactoryBrickDark", bevel=0.015))
    for sx in (-1.44, 1.44):
        for sy in (-1.24, 1.24):
            p.append(box((0.20, 0.20, 3.20), (sx, sy, 1.60), mat_name="MAT_FactoryBrickDark", bevel=0.02))
    # Boca encesa, graella de ferro i llinda
    p.append(box((1.90, 0.10, 1.50), (0, -1.41, 1.22), mat_name="MAT_FactoryBrickDark", bevel=0.04))
    p.append(box((1.55, 0.06, 1.18), (0, -1.46, 1.18), mat_name="MAT_FactoryGlow", bevel=0.02))
    for i in range(5):
        p.append(cylinder(0.035, 1.26, (-0.64 + i * 0.32, -1.52, 1.18), mat_name="MAT_Iron", segments=10))
    for z in (0.68, 1.18, 1.68):
        p.append(box((1.66, 0.06, 0.055), (0, -1.53, z), mat_name="MAT_Iron", bevel=0.01))
    p.append(box((2.10, 0.34, 0.26), (0, -1.44, 1.98), mat_name="MAT_ConcreteDark", bevel=0.025))
    p.append(box((0.72, 0.65, 0.12), (0, -1.72, 0.76), mat_name="MAT_Iron", bevel=0.02))
    for sx in (-0.28, 0.28):
        p.append(box((0.08, 0.55, 0.55), (sx, -1.88, 0.46), mat_name="MAT_FactoryBrickDark", bevel=0.018))
    # Portella de cendres i tirants
    p.append(box((0.70, 0.04, 0.42), (0, -1.42, 0.42), mat_name="MAT_Iron", bevel=0.015))
    p.append(box((0.55, 0.05, 0.30), (0, -1.45, 0.42), mat_name="MAT_Rust", bevel=0.012))
    # Campana extractora i xemeneia fins al sostre
    p.append(frustum(3.40, 3.00, 1.00, 1.00, 3.34, 4.70, mat_name="MAT_FactoryBrickDark", loc=(0, 0, 0), bevel=0.03))
    p.append(box((1.06, 1.06, 0.18), (0, 0, 4.76), mat_name="MAT_ConcreteDark", bevel=0.02))
    p.append(cylinder(0.44, 4.85, (0, 0, 7.25), mat_name="MAT_FactoryBrickDark", segments=20))
    for z in (5.60, 6.85, 8.10, 9.35):
        p.append(torus(0.46, 0.035, (0, 0, z), mat_name="MAT_Iron", major_seg=20, minor_seg=6))
    p.append(lathe([(0.52, 9.90), (0.20, 10.10), (0.0, 10.16)], mat_name="MAT_Steel", segments=20))
    for sx in (-1.52, 1.52):
        p.append(bar3((sx, -1.36, 0.30), (sx, -1.36, 3.90), 0.07, 0.07, "MAT_Iron", 0.012))
    # Eines penjades al costat i un flabiol
    p.append(bar3((1.64, -1.20, 2.10), (1.64, -0.30, 2.10), 0.04, 0.04, "MAT_Iron", 0.008))
    for i in range(3):
        p.append(bar3((1.66, -1.05 + i * 0.30, 1.75), (1.66, -1.05 + i * 0.30, 2.05), 0.035, 0.035, "MAT_Steel", 0.008))
        p.append(box((0.08, 0.16, 0.10), (1.66, -1.05 + i * 0.30, 1.72), mat_name="MAT_Iron", bevel=0.015))
    return finish_asset(p, "FB_Forge")


def fb_anvil():
    p = []
    # Soc de roure amb cèrcols
    p.append(cylinder(0.38, 0.64, (0, 0, 0.32), mat_name="MAT_ChurchOak", segments=22, bevel=0.025))
    for z in (0.16, 0.48):
        p.append(torus(0.385, 0.022, (0, 0, z), mat_name="MAT_Iron", major_seg=22, minor_seg=6))
    p.append(box((0.70, 0.50, 0.035), (0, 0, 0.018), mat_name="MAT_Iron", bevel=0.008))
    # Enclusa amb bigornia
    p.append(box((0.44, 0.36, 0.10), (0, 0, 0.69), mat_name="MAT_Iron", bevel=0.02))
    p.append(box((0.30, 0.24, 0.18), (0, 0, 0.81), mat_name="MAT_Iron", bevel=0.02))
    p.append(box((0.86, 0.34, 0.22), (0.0, 0, 0.99), mat_name="MAT_Iron", bevel=0.03))
    p.append(box((0.90, 0.14, 0.045), (0.0, 0, 1.10), mat_name="MAT_Steel", bevel=0.01))
    # Bigornia cònica cap a +X
    p.append(lathe([(0.16, 0.0), (0.11, 0.18), (0.05, 0.38), (0.0, 0.50)],
                   mat_name="MAT_Iron", segments=16, loc=(0.42, 0, 0.99), rot=(0, pi * 0.5, 0)))
    p.append(box((0.16, 0.20, 0.09), (-0.42, 0, 1.03), mat_name="MAT_Iron", bevel=0.015))
    # Martell recolzat a l'enclusa
    p.append(cylinder(0.025, 0.46, (-0.14, -0.02, 1.22), rot=(0, 0.0, pi * 0.5), mat_name="MAT_ChurchOak", segments=10))
    p.append(box((0.16, 0.10, 0.10), (0.10, -0.02, 1.22), mat_name="MAT_Steel", bevel=0.015))
    return finish_asset(p, "FB_Anvil")


def fb_power_hammer():
    p = []
    p.append(box((1.55, 1.30, 0.32), (0, 0, 0.16), mat_name="MAT_ConcreteDark", bevel=0.03))
    for sx in (-0.52, 0.52):
        p.append(box((0.24, 0.78, 2.20), (sx, 0.02, 1.42), mat_name="MAT_FactoryGreenSteel", bevel=0.03))
        for sz in (0.55, 1.45, 2.35):
            for sy in (-0.28, 0.28):
                p.append(cylinder(0.035, 0.05, (sx * 1.08, 0.02 + sy, sz), rot=(0, pi * 0.5, 0),
                                  mat_name="MAT_Steel", segments=8))
    p.append(box((1.30, 0.32, 0.26), (0, 0.02, 2.52), mat_name="MAT_FactoryGreenSteel", bevel=0.025))
    # Enclusa inferior i bloc de forja
    p.append(box((0.62, 0.56, 0.42), (0, -0.12, 0.54), mat_name="MAT_Iron", bevel=0.035))
    p.append(box((0.52, 0.46, 0.12), (0, -0.12, 0.78), mat_name="MAT_Steel", bevel=0.02))
    # Martell i biela
    p.append(box((0.62, 0.44, 0.36), (0, -0.12, 1.86), mat_name="MAT_Iron", bevel=0.035))
    p.append(box((0.20, 0.24, 0.88), (0, -0.06, 2.30), mat_name="MAT_Steel", bevel=0.025))
    p.append(cylinder(0.06, 0.95, (0, 0.02, 2.62), rot=(0, pi * 0.5, 0), mat_name="MAT_Chrome", segments=14))
    # Volant, motor i corretja
    p.append(cylinder(0.36, 0.12, (-0.84, 0.30, 2.18), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron", segments=24, bevel=0.02))
    p.append(cylinder(0.10, 0.18, (-0.84, 0.30, 2.18), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel", segments=14))
    p.append(box((0.44, 0.34, 0.42), (-0.84, 0.42, 0.48), mat_name="MAT_FactoryBlueSteel", bevel=0.03))
    p.append(cylinder(0.15, 0.14, (-0.84, 0.42, 0.78), mat_name="MAT_Iron", segments=16))
    p.append(box((0.46, 0.40, 0.24), (0.92, 0.18, 1.12), mat_name="MAT_FactoryCreamSteel", bevel=0.025))
    p.append(cylinder(0.045, 0.06, (0.92, -0.04, 1.16), rot=(pi * 0.5, 0, 0), mat_name="MAT_FactoryRedSteel", segments=12))
    return finish_asset(p, "FB_PowerHammer")


def fb_hydraulic_press(stalled=False):
    p = []
    p.append(box((2.30, 1.90, 0.30), (0, 0, 0.15), mat_name="MAT_ConcreteDark", bevel=0.03))
    for sx in (-0.96, 0.96):
        p.append(box((0.34, 1.30, 2.70), (sx, 0, 1.65), mat_name="MAT_FactoryBlueSteel", bevel=0.035))
        for z in (0.55, 1.55, 2.55):
            for sy in (-0.62, 0.62):
                p.append(cylinder(0.04, 0.06, (sx - 0.19 if sx < 0 else sx + 0.19, sy, z),
                                  rot=(0, pi * 0.5, 0), mat_name="MAT_Steel", segments=8))
    p.append(box((2.36, 1.46, 0.42), (0, 0, 3.10), mat_name="MAT_FactoryBlueSteel", bevel=0.035))
    p.append(box((1.36, 1.24, 0.24), (0, 0, 0.64), mat_name="MAT_Iron", bevel=0.035))
    p.append(box((1.10, 1.04, 0.16), (0, 0, 0.82), mat_name="MAT_Steel", bevel=0.025))
    # Cilindre hidraulic i platja calenta
    p.append(cylinder(0.28, 0.95, (0, 0, 2.55), mat_name="MAT_Chrome", segments=22, bevel=0.02))
    p.append(cylinder(0.33, 0.16, (0, 0, 3.02), mat_name="MAT_Steel", segments=22, bevel=0.015))
    p.append(cylinder(0.16, 0.55, (0, 0, 1.85), mat_name="MAT_Steel", segments=18))
    p.append(box((1.30, 1.18, 0.18), (0, 0, 1.52), mat_name="MAT_Iron", bevel=0.03))
    p.append(box((1.06, 0.94, 0.05), (0, 0, 1.41),
                 mat_name="MAT_BlackPaint" if stalled else "MAT_FactoryGlow", bevel=0.012))
    # Mangueres, quadre de control i barres de seguretat
    if stalled:
        # Mànega dreta desencaixada i penjant, mànega esquerra fluixa fins a terra.
        p.append(cyl_between((0.28, 0.28, 2.85), (1.16, 0.38, 2.52), 0.055, "MAT_Rubber", segments=10))
        p.append(cyl_between((1.16, 0.38, 2.52), (1.44, 0.28, 1.98), 0.055, "MAT_Rubber", segments=10))
        p.append(cyl_between((1.44, 0.28, 1.98), (1.50, 0.16, 1.52), 0.05, "MAT_Rubber", segments=10))
        p.append(cyl_between((-0.28, -0.28, 2.85), (-1.08, -0.42, 2.18), 0.055, "MAT_Rubber", segments=10))
        p.append(cyl_between((-1.08, -0.42, 2.18), (-1.20, -0.56, 1.10), 0.055, "MAT_Rubber", segments=10))
        # Brida trencada, oli a la bancada i bassal a terra.
        p.append(torus(0.09, 0.028, (1.50, 0.16, 1.50), rot=(radians(35), 0, 0), mat_name="MAT_Iron",
                       major_seg=14, minor_seg=6))
        p.append(box((1.44, 1.10, 0.02), (0.0, -0.20, 0.311), mat_name="MAT_FactoryOil", bevel=0.008))
        p.append(box((1.12, 0.54, 0.02), (-0.56, -1.24, 0.012), rot=(0, 0, radians(8)),
                     mat_name="MAT_FactoryOil", bevel=0.01))
        p.append(box((0.42, 0.26, 0.016), (0.18, -1.38, 0.01), rot=(0, 0, radians(-18)),
                     mat_name="MAT_FactoryOil", bevel=0.008))
        p.append(cyl_between((1.58, -0.55, 1.45), (1.52, -0.68, 0.78), 0.020, "MAT_Rubber", segments=8))
        p.append(cyl_between((1.52, -0.68, 0.78), (1.32, -0.86, 0.04), 0.020, "MAT_Rubber", segments=8))
        p.append(box((0.30, 0.045, 0.045), (1.10, -0.76, 0.026), rot=(0, 0, radians(32)),
                     mat_name="MAT_Steel", bevel=0.008))
        p.append(box((0.16, 0.12, 0.035), (0.42, -0.72, 0.02), rot=(0, 0, radians(-22)),
                     mat_name="MAT_Iron", bevel=0.008))
    else:
        p.append(cyl_between((0.28, 0.28, 2.85), (1.15, 0.40, 2.55), 0.055, "MAT_Rubber", segments=12))
        p.append(cyl_between((1.15, 0.40, 2.55), (1.15, 0.40, 1.75), 0.055, "MAT_Rubber", segments=12))
        p.append(cyl_between((-0.28, -0.28, 2.85), (-1.15, -0.40, 2.55), 0.055, "MAT_Rubber", segments=12))
    p.append(box((0.44, 0.72, 1.10), (1.38, -0.30, 1.65), mat_name="MAT_FactoryCreamSteel", bevel=0.025))
    p.append(box((0.03, 0.36, 0.22), (1.61, -0.30, 1.92),
                 mat_name="MAT_BlackPaint" if stalled else "MAT_ScreenGreen", bevel=0.008))
    pilots2 = ("MAT_BlackPaint", "MAT_BlackPaint", "MAT_BlackPaint") if stalled else (
        "MAT_FactoryRedSteel", "MAT_FactoryGreenSteel", "MAT_AmberLight")
    for i in range(3):
        p.append(cylinder(0.035, 0.04, (1.61, -0.48 + i * 0.17, 1.48), rot=(0, pi * 0.5, 0),
                          mat_name=pilots2[i], segments=12))
    p += gauge((1.61, -0.30, 1.20), 0.113)
    p.append(box((1.40, 0.05, 0.06), (0, -0.78, 1.15), mat_name="MAT_HazardYellow", bevel=0.01))
    if stalled:
        p.append(box((0.04, 0.42, 0.56), (1.62, -0.62, 1.62), rot=(0, radians(-18), radians(14)),
                     mat_name="MAT_FactoryCreamSteel", bevel=0.012))
    return finish_grounded(p, "FB_HydraulicPressStalled" if stalled else "FB_HydraulicPress")


def fb_bar_rack():
    p = []
    # Prestatgeria cantilever de barres i planxes
    for x in (-2.44, -0.82, 0.82, 2.44):
        for sy in (-0.33, 0.33):
            p.append(box((0.10, 0.10, 2.56), (x, sy, 1.30), mat_name="MAT_FactoryBlueSteel", bevel=0.015))
            p.append(box((0.34, 0.16, 0.04), (x, sy, 0.02), mat_name="MAT_Iron", bevel=0.008))
        p.append(box((0.07, 0.72, 0.07), (x, 0, 0.28), mat_name="MAT_FactoryBlueSteel", bevel=0.012))
    for z in (0.55, 1.25, 1.95):
        for sy in (-0.40, 0.40):
            p.append(box((5.0, 0.07, 0.12), (0, sy, z), mat_name="MAT_FactoryBlueSteel", bevel=0.015))
            for x in (-2.44, -0.82, 0.82, 2.44):
                p.append(box((0.10, 0.28, 0.10), (x, sy * 0.58, z - 0.17), rot=(radians(35 if sy > 0 else -35), 0, 0),
                             mat_name="MAT_FactoryBlueSteel", bevel=0.012))
        # Barres i planxes a la lleixa
        for i in range(4):
            y = -0.22 + i * 0.145
            zz = z + 0.10 + (i % 2) * 0.025
            p.append(box((4.72, 0.11, 0.085), (0, y, zz), rot=(0, 0, radians(0.6 * (i - 1.5))),
                         mat_name="MAT_Steel" if i % 2 == 0 else "MAT_Rust", bevel=0.01))
    p.append(box((0.06, 0.66, 0.06), (-1.63, 0.0, 2.45), mat_name="MAT_FactoryBlueSteel", bevel=0.01))
    p.append(box((0.06, 0.66, 0.06), (0.0, 0.0, 2.45), mat_name="MAT_FactoryBlueSteel", bevel=0.01))
    p.append(box((0.06, 0.66, 0.06), (1.63, 0.0, 2.45), mat_name="MAT_FactoryBlueSteel", bevel=0.01))
    return finish_asset(p, "FB_BarRack")


def fb_bar_stack():
    p = []
    for x in (-2.0, 0.0, 2.0):
        p.append(box((0.14, 0.74, 0.10), (x, 0, 0.05), mat_name="MAT_ChurchOak", bevel=0.012))
    for layer in range(4):
        z = 0.135 + layer * 0.075
        count = 4 if layer % 2 == 0 else 3
        for i in range(count):
            y = -0.24 + i * 0.16 + (0.08 if count == 3 else 0.0)
            p.append(cylinder(0.032, 5.20, (0, y, z + (0.016 if layer % 2 else 0.0)),
                              rot=(0, pi * 0.5, 0), mat_name="MAT_Steel" if (i + layer) % 2 == 0 else "MAT_Rust",
                              segments=12))
    for x in (-1.4, 1.4):
        p.append(box((0.07, 0.74, 0.44), (x, 0, 0.22), mat_name="MAT_FactoryBlueSteel", bevel=0.012))
    return finish_asset(p, "FB_BarStack")


def fb_overhead_crane():
    p = []
    # Biga carrilera pintada amb topalls i tirants al sostre
    p.append(box((28.40, 0.36, 0.46), (0, 0, 8.15), mat_name="MAT_FactoryBlueSteel", bevel=0.03))
    p.append(box((28.20, 0.14, 0.06), (0, 0, 8.42), mat_name="MAT_HazardYellow", bevel=0.01))
    for sx in (-13.82, 13.82):
        p.append(box((1.20, 0.64, 0.50), (sx, 0, 8.12), mat_name="MAT_FactoryBlueSteel", bevel=0.03))
        for sy in (-0.28, 0.28):
            p.append(cylinder(0.16, 0.10, (sx, sy, 8.42), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron", segments=16))
    for x in (-12.0, -6.0, 0.0, 6.0, 12.0):
        p.append(cyl_between((x, 0, 8.40), (x, 0, 10.05), 0.045, "MAT_Iron", segments=10))
        p.append(box((0.34, 0.30, 0.10), (x, 0, 8.48), mat_name="MAT_Iron", bevel=0.015))
    # Carro i polispast
    p.append(box((1.05, 0.90, 0.52), (2.0, 0, 7.72), mat_name="MAT_HazardYellow", bevel=0.035))
    p.append(box((0.86, 0.72, 0.40), (2.0, 0, 7.92), mat_name="MAT_FactoryGreenSteel", bevel=0.03))
    p.append(cylinder(0.22, 0.78, (2.0, 0, 7.95), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron", segments=18))
    p.append(cylinder(0.15, 0.20, (2.0, -0.45, 7.92), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel", segments=16))
    for sx in (-0.17, 0.17):
        p.append(cylinder(0.022, 3.35, (2.0 + sx, 0, 5.93), mat_name="MAT_Iron", segments=8))
    p.append(box((0.52, 0.30, 0.46), (2.0, 0, 4.16), mat_name="MAT_FactoryRedSteel", bevel=0.035))
    p.append(box((0.24, 0.18, 0.26), (2.0, 0, 3.80), mat_name="MAT_Steel", bevel=0.025))
    p.append(torus(0.14, 0.035, (2.0, 0, 3.55), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron",
                   major_seg=18, minor_seg=7))
    p.append(box((0.10, 0.07, 0.22), (2.0, 0, 3.67), mat_name="MAT_Iron", bevel=0.012))
    # Cable de comandament i botonera penjada
    p.append(cylinder(0.015, 2.4, (2.72, -0.42, 6.55), mat_name="MAT_Rubber", segments=6))
    p.append(box((0.16, 0.10, 0.28), (2.72, -0.42, 5.28), mat_name="MAT_HazardYellow", bevel=0.02))
    p.append(cylinder(0.035, 0.04, (2.72, -0.47, 5.35), rot=(pi * 0.5, 0, 0), mat_name="MAT_FactoryRedSteel", segments=10))
    p.append(cylinder(0.035, 0.04, (2.72, -0.47, 5.22), rot=(pi * 0.5, 0, 0), mat_name="MAT_FactoryGreenSteel", segments=10))
    return finish_asset(p, "FB_OverheadCrane")


def fb_cut_saw(stalled=False):
    p = []
    # Armari base amb portes, taula de tall i morter/drap
    p.append(box((1.90, 1.0, 0.74), (0, 0, 0.39), mat_name="MAT_FactoryGreenSteel", bevel=0.03))
    p.append(box((2.30, 1.14, 0.07), (0, 0, 0.80), mat_name="MAT_Steel", bevel=0.018))
    p.append(box((0.12, 1.06, 0.05), (1.10, 0, 0.86), mat_name="MAT_Steel", bevel=0.012))
    p.append(box((0.12, 1.06, 0.05), (-1.10, 0, 0.86), mat_name="MAT_Steel", bevel=0.012))
    for sx in (-0.46, 0.46):
        if stalled and sx > 0:
            # Porta oberta de bat a bat: compartiment fosc i panell girat cap enfora.
            p.append(box((0.80, 0.02, 0.52), (sx, -0.505, 0.40), mat_name="MAT_BlackPaint", bevel=0.008))
            p.append(box((0.84, 0.03, 0.56), (0.68, -0.76, 0.40), rot=(0, 0, radians(-52)),
                         mat_name="MAT_FactoryCreamSteel", bevel=0.02))
            p.append(box((0.12, 0.045, 0.04), (0.86, -0.70, 0.42), mat_name="MAT_Steel", bevel=0.008))
            continue
        p.append(box((0.84, 0.03, 0.56), (sx, -0.51, 0.40), mat_name="MAT_FactoryCreamSteel", bevel=0.02))
        p.append(box((0.12, 0.045, 0.04), (sx + 0.30, -0.54, 0.42), mat_name="MAT_Steel", bevel=0.008))
        for i in range(4):
            p.append(box((0.62, 0.02, 0.035), (sx, -0.53, 0.22 + i * 0.11), mat_name="MAT_FactoryGreenSteel", bevel=0.006))
    # Serra de cinta: columna, bras oscil·lant, volants i fulla
    p.append(box((0.24, 0.36, 1.46), (-0.62, 0.22, 1.27), mat_name="MAT_FactoryBlueSteel", bevel=0.03))
    p.append(box((1.72, 0.18, 0.24), (-0.20, 0.14, 1.62), rot=(0, radians(-3.5), 0),
                 mat_name="MAT_FactoryBlueSteel", bevel=0.03))
    p.append(cylinder(0.27, 0.14, (-0.80, 0.14, 1.66), rot=(pi * 0.5, 0, 0), mat_name="MAT_FactoryGreenSteel", segments=24, bevel=0.02))
    p.append(cylinder(0.25, 0.14, (0.42, 0.14, 1.54), rot=(pi * 0.5, 0, 0), mat_name="MAT_FactoryGreenSteel", segments=24, bevel=0.02))
    p.append(cylinder(0.08, 0.17, (-0.80, 0.14, 1.66), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel", segments=14))
    p.append(cylinder(0.075, 0.17, (0.42, 0.14, 1.54), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel", segments=14))
    if stalled:
        # Fulla de serra partida: un tros penja del volant i un altre és a terra.
        p.append(box((0.54, 0.012, 0.05), (-0.55, 0.14, 1.48), rot=(0, radians(-6.4), radians(-15)),
                     mat_name="MAT_Chrome", bevel=0.002))
        p.append(box((0.32, 0.012, 0.05), (0.20, 0.14, 1.41), rot=(0, radians(-6.4), radians(24)),
                     mat_name="MAT_Chrome", bevel=0.002))
        p.append(box((0.78, 0.012, 0.16), (1.28, -0.64, 0.012), rot=(0, 0, radians(30)),
                     mat_name="MAT_Chrome", bevel=0.002))
    else:
        p.append(box((1.34, 0.012, 0.05), (-0.14, 0.14, 1.54), rot=(0, radians(-6.4), 0), mat_name="MAT_Chrome", bevel=0.002))
    p.append(box((0.70, 0.62, 0.08), (-0.14, 0.14, 1.02), mat_name="MAT_Steel", bevel=0.02))
    p.append(box((0.60, 0.05, 0.10), (-0.14, -0.14, 0.99), mat_name="MAT_Steel", bevel=0.015))
    p.append(cylinder(0.045, 0.55, (-0.02, -0.14, 1.06), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel", segments=12))
    p.append(box((0.34, 0.30, 0.44), (-0.48, -0.24, 1.00), mat_name="MAT_Iron", bevel=0.025))
    p.append(cylinder(0.045, 0.30, (-0.24, -0.24, 1.02), mat_name="MAT_Steel", segments=10))
    for sx in (-0.76, 0.76):
        for sy in (-0.44, 0.44):
            p.append(box((0.09, 0.09, 0.78), (sx, sy, 0.41), mat_name="MAT_Iron", bevel=0.012))
    p.append(box((0.32, 0.22, 0.44), (0.78, 0.34, 1.12), mat_name="MAT_FactoryCreamSteel", bevel=0.02))
    p.append(box((0.22, 0.03, 0.14), (0.78, 0.22, 1.20),
                 mat_name="MAT_BlackPaint" if stalled else "MAT_ScreenGreen", bevel=0.006))
    if stalled:
        p.append(cylinder(0.035, 0.04, (0.70, 0.22, 1.04), rot=(pi * 0.5, 0, 0), mat_name="MAT_BlackPaint", segments=10))
        p.append(cylinder(0.035, 0.04, (0.86, 0.22, 1.04), rot=(pi * 0.5, 0, 0), mat_name="MAT_BlackPaint", segments=10))
        # Cables solts del quadre, encenalls i retalls metàl·lics a terra.
        p.append(cyl_between((0.64, 0.40, 1.02), (0.56, 0.22, 0.55), 0.022, "MAT_Rubber", segments=8))
        p.append(cyl_between((0.56, 0.22, 0.55), (0.50, 0.04, 0.045), 0.020, "MAT_Rubber", segments=8))
        for cx, cy, cyaw, cm in [(0.52, 0.02, 0.4, "MAT_Rubber"), (-0.30, -0.66, -0.5, "MAT_Rubber"),
                                 (0.24, -0.72, 0.9, "MAT_Rubber"), (1.36, 0.34, 0.2, "MAT_Rubber")]:
            p.append(cyl_between((cx, cy, 0.03), (cx + 0.28, cy + 0.16, 0.03), 0.012, cm, segments=6))
        for bx, by, bsx, bsy, byaw, bm in [
            (-1.32, 0.42, 0.34, 0.16, 0.4, "MAT_Steel"), (-1.22, -0.56, 0.28, 0.12, -0.7, "MAT_Rust"),
            (0.18, -1.02, 0.30, 0.14, 0.9, "MAT_Steel"), (1.56, 0.12, 0.24, 0.12, -0.3, "MAT_Rust"),
            (-0.58, 0.88, 0.26, 0.10, 0.15, "MAT_Steel"),
        ]:
            p.append(box((bsx, bsy, 0.035), (bx, by, 0.02), rot=(0, 0, byaw), mat_name=bm, bevel=0.006))
        # Caixa d'eines tombada al costat de l'armari.
        p.append(box((0.42, 0.26, 0.20), (-1.20, -0.02, 0.115), rot=(0, 0, radians(22)),
                     mat_name="MAT_FactoryRedSteel", bevel=0.02))
        p.append(box((0.34, 0.05, 0.05), (-1.20, -0.02, 0.235), rot=(0, 0, radians(22)),
                     mat_name="MAT_Iron", bevel=0.01))
    else:
        p.append(cylinder(0.035, 0.04, (0.70, 0.22, 1.04), rot=(pi * 0.5, 0, 0), mat_name="MAT_FactoryRedSteel", segments=10))
        p.append(cylinder(0.035, 0.04, (0.86, 0.22, 1.04), rot=(pi * 0.5, 0, 0), mat_name="MAT_FactoryGreenSteel", segments=10))
    p.append(cyl_between((0.64, 0.40, 1.30), (0.24, 0.02, 1.36), 0.025, "MAT_Rubber", segments=10))
    return finish_grounded(p, "FB_CutSawStalled" if stalled else "FB_CutSaw")


def fb_grinder():
    p = []
    p.append(box((0.58, 0.48, 0.09), (0, 0, 0.045), mat_name="MAT_ConcreteDark", bevel=0.02))
    p.append(box((0.30, 0.25, 0.88), (0, 0, 0.53), mat_name="MAT_FactoryGreenSteel", bevel=0.025))
    p.append(box((0.22, 0.02, 0.42), (0, -0.135, 0.55), mat_name="MAT_FactoryCreamSteel", bevel=0.012))
    p.append(cylinder(0.17, 0.56, (0, 0, 1.10), rot=(0, pi * 0.5, 0), mat_name="MAT_FactoryBlueSteel", segments=20, bevel=0.02))
    p.append(box((0.36, 0.30, 0.20), (0, 0, 1.04), mat_name="MAT_FactoryGreenSteel", bevel=0.03))
    for sx in (-0.42, 0.42):
        p.append(cylinder(0.21, 0.075, (sx, 0, 1.10), rot=(0, pi * 0.5, 0), mat_name="MAT_ConcreteRaw", segments=26, bevel=0.012))
        p.append(cylinder(0.065, 0.11, (sx, 0, 1.10), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel", segments=14))
        # Guàrdia i suport d'eina
        p.append(box((0.13, 0.30, 0.20), (sx * 0.78, 0.04, 1.26), mat_name="MAT_FactoryGreenSteel", bevel=0.02))
        p.append(box((0.20, 0.26, 0.035), (sx, -0.17, 0.99), mat_name="MAT_Iron", bevel=0.01))
    p.append(box((0.20, 0.12, 0.10), (0.0, -0.18, 1.26), mat_name="MAT_FactoryCreamSteel", bevel=0.015))
    p.append(cylinder(0.03, 0.04, (-0.05, -0.24, 1.26), rot=(pi * 0.5, 0, 0), mat_name="MAT_FactoryRedSteel", segments=10))
    p.append(cylinder(0.03, 0.04, (0.05, -0.24, 1.26), rot=(pi * 0.5, 0, 0), mat_name="MAT_FactoryGreenSteel", segments=10))
    return finish_asset(p, "FB_Grinder")


def fb_quench_tank():
    p = []
    # Cubeta d'acer amb oli, vores, valvula i ganxos
    p.append(box((1.70, 1.28, 0.08), (0, 0, 0.04), mat_name="MAT_FactoryBlueSteel", bevel=0.02))
    for sy in (-0.59, 0.59):
        p.append(box((1.70, 0.10, 0.95), (0, sy, 0.55), mat_name="MAT_FactoryBlueSteel", bevel=0.025))
    for sx in (-0.80, 0.80):
        p.append(box((0.10, 1.10, 0.95), (sx, 0, 0.55), mat_name="MAT_FactoryBlueSteel", bevel=0.025))
    p.append(box((1.48, 1.06, 0.03), (0, 0, 0.93), mat_name="MAT_FactoryOil", bevel=0.006))
    p.append(box((1.74, 0.16, 0.07), (0, -0.60, 1.04), mat_name="MAT_Steel", bevel=0.012))
    p.append(box((1.74, 0.16, 0.07), (0, 0.60, 1.04), mat_name="MAT_Steel", bevel=0.012))
    p.append(box((0.16, 1.24, 0.07), (-0.81, 0, 1.04), mat_name="MAT_Steel", bevel=0.012))
    p.append(box((0.16, 1.24, 0.07), (0.81, 0, 1.04), mat_name="MAT_Steel", bevel=0.012))
    for z in (0.32, 0.72):
        p.append(box((1.74, 0.04, 0.05), (0, -0.64, z), mat_name="MAT_Iron", bevel=0.008))
        p.append(box((1.74, 0.04, 0.05), (0, 0.64, z), mat_name="MAT_Iron", bevel=0.008))
    # Valvula de buidat frontal i abocador
    p.append(cylinder(0.075, 0.42, (0.42, -0.80, 0.36), rot=(pi * 0.5, 0, 0), mat_name="MAT_Rust", segments=14))
    p += valve((0.42, -1.0, 0.36), (0, 0, 1), 0.15)
    p.append(cyl_between((0.42, -0.78, 0.36), (0.42, -0.78, 0.16), 0.06, "MAT_Rust", segments=12))
    # Ganxos i barres de trempar recolzades
    for i in range(3):
        x = -0.50 + i * 0.34
        p.append(cyl_between((x, 0.58, 1.05), (x, 0.58, 1.58), 0.024, "MAT_Iron", segments=8))
        p.append(box((0.16, 0.30, 0.04), (x, 0.46, 1.58), rot=(radians(24), 0, 0), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((0.44, 0.12, 0.16), (-0.42, -0.34, 0.84), rot=(radians(58), 0, radians(22)),
                 mat_name="MAT_Steel", bevel=0.025))
    return finish_asset(p, "FB_QuenchTank")


def fb_workbench():
    p = []
    p.append(box((2.10, 0.96, 0.09), (0, 0, 0.855), mat_name="MAT_Steel", bevel=0.02))
    p.append(box((2.14, 0.04, 0.06), (0, -0.45, 0.85), mat_name="MAT_HazardYellow", bevel=0.008))
    for sx in (-0.98, 0.98):
        for sy in (-0.40, 0.40):
            p.append(box((0.09, 0.09, 0.82), (sx, sy, 0.41), mat_name="MAT_FactoryBlueSteel", bevel=0.012))
            p.append(box((0.18, 0.18, 0.03), (sx, sy, 0.015), mat_name="MAT_Iron", bevel=0.006))
    p.append(box((1.92, 0.06, 0.08), (0, 0.40, 0.78), mat_name="MAT_FactoryBlueSteel", bevel=0.01))
    p.append(box((1.92, 0.78, 0.045), (0, 0, 0.24), mat_name="MAT_Steel", bevel=0.012))
    # Calaixera
    for i in range(3):
        p.append(box((0.58, 0.04, 0.20), (0.62, -0.33, 0.34 + i * 0.20), mat_name="MAT_FactoryGreenSteel", bevel=0.012))
        p.append(box((0.20, 0.04, 0.03), (0.62, -0.36, 0.34 + i * 0.20), mat_name="MAT_Steel", bevel=0.006))
    # Torna i cargol de banc
    p.append(box((0.26, 0.32, 0.20), (-0.80, -0.24, 1.00), mat_name="MAT_Iron", bevel=0.025))
    p.append(box((0.26, 0.12, 0.20), (-0.80, -0.44, 1.00), mat_name="MAT_Steel", bevel=0.02))
    p.append(cylinder(0.035, 0.52, (-0.80, -0.52, 1.00), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel", segments=10))
    p.append(cylinder(0.035, 0.30, (-0.98, -0.52, 1.00), mat_name="MAT_Steel", segments=10))
    # Panell d'eines del darrere amb pegboard i eines
    p.append(box((2.10, 0.06, 0.92), (0, 0.44, 1.37), mat_name="MAT_Plywood", bevel=0.015))
    p.append(box((2.16, 0.07, 0.07), (0, 0.44, 1.84), mat_name="MAT_FactoryBlueSteel", bevel=0.012))
    p.append(box((2.16, 0.07, 0.07), (0, 0.44, 0.90), mat_name="MAT_FactoryBlueSteel", bevel=0.012))
    for x in (-0.88, 0.88):
        p.append(box((0.07, 0.07, 0.95), (x, 0.44, 1.37), mat_name="MAT_FactoryBlueSteel", bevel=0.012))
    tools = [
        ("MAT_Steel", 0.08, 0.36, -0.78, 1.56, 0.0),
        ("MAT_Steel", 0.06, 0.32, -0.56, 1.58, 0.0),
        ("MAT_Chrome", 0.05, 0.28, -0.34, 1.60, 0.0),
        ("MAT_ChurchOak", 0.06, 0.38, -0.08, 1.46, 0.0),
        ("MAT_Rust", 0.10, 0.32, 0.22, 1.56, 0.0),
        ("MAT_Steel", 0.06, 0.28, 0.48, 1.42, 0.0),
        ("MAT_Chrome", 0.045, 0.30, 0.72, 1.60, 0.0),
    ]
    for m, w, h, x, z, yaw in tools:
        p.append(box((w, 0.035, h), (x, 0.39, z), mat_name=m, bevel=0.01))
    p.append(box((0.26, 0.06, 0.10), (-0.08, 0.37, 1.64), mat_name="MAT_Iron", bevel=0.015))
    p.append(box((0.22, 0.05, 0.09), (0.22, 0.37, 1.68), mat_name="MAT_Iron", bevel=0.015))
    p.append(cylinder(0.09, 0.05, (0.72, 0.38, 1.55), rot=(pi * 0.5, 0, 0), mat_name="MAT_Rust", segments=14))
    # Tros de treball i drap a sobre
    p.append(box((0.62, 0.16, 0.05), (0.42, 0.14, 0.925), rot=(0, 0, radians(8)), mat_name="MAT_ChurchOak", bevel=0.01))
    p.append(box((0.36, 0.28, 0.02), (-0.42, 0.16, 0.91), rot=(0, 0, radians(-12)), mat_name="MAT_FactoryClothBlue", bevel=0.006))
    return finish_asset(p, "FB_Workbench")


# ---------------------------------------------------------------------------
#  VESTIDOR I OFICINA: armaris, banc, penjadors, pica i escriptori
# ---------------------------------------------------------------------------

def fb_locker_row():
    p = []
    # Quatre armaris metal·lics amb respiradors, nanses i plaques
    for i in range(4):
        x = -1.425 + i * 0.95
        p.append(box((0.94, 0.54, 2.05), (x, 0, 1.145), mat_name="MAT_FactoryGreenSteel", bevel=0.015))
        p.append(box((0.86, 0.035, 1.92), (x, -0.285, 1.16), mat_name="MAT_FactoryCreamSteel", bevel=0.015))
        for k in range(3):
            p.append(box((0.58, 0.02, 0.028), (x, -0.305, 1.62 + k * 0.075), mat_name="MAT_BlackPaint", bevel=0.004))
            p.append(box((0.58, 0.02, 0.028), (x, -0.305, 0.34 + k * 0.075), mat_name="MAT_BlackPaint", bevel=0.004))
        p.append(box((0.06, 0.05, 0.20), (x + 0.33, -0.315, 1.18), mat_name="MAT_Steel", bevel=0.01))
        p.append(box((0.18, 0.025, 0.09), (x, -0.31, 1.92), mat_name="MAT_FactoryBlueSteel", bevel=0.008))
        p.append(cylinder(0.035, 0.025, (x, -0.31, 1.92), rot=(pi * 0.5, 0, 0), mat_name="MAT_Paper", segments=10))
        for z in (0.42, 1.14, 1.86):
            p.append(cylinder(0.026, 0.12, (x - 0.42, -0.30, z), mat_name="MAT_Iron", segments=10))
        p.append(box((0.90, 0.50, 0.12), (x, 0, 0.06), mat_name="MAT_Iron", bevel=0.015))
    p.append(box((3.84, 0.58, 0.09), (0, 0, 2.20), mat_name="MAT_FactoryBlueSteel", bevel=0.018))
    return finish_asset(p, "FB_LockerRow")


def fb_changing_bench():
    p = []
    for i in range(5):
        p.append(box((2.50, 0.075, 0.05), (0, -0.18 + i * 0.09, 0.48), mat_name="MAT_Plywood", bevel=0.012))
    for sx in (-0.95, 0.95):
        p.append(box((0.07, 0.44, 0.46), (sx, 0, 0.24), mat_name="MAT_FactoryBlueSteel", bevel=0.012))
        p.append(box((0.14, 0.52, 0.035), (sx, 0, 0.02), mat_name="MAT_Iron", bevel=0.008))
    p.append(box((2.06, 0.06, 0.07), (0, 0, 0.24), mat_name="MAT_FactoryBlueSteel", bevel=0.01))
    p.append(box((2.30, 0.06, 0.06), (0, 0.21, 0.42), mat_name="MAT_FactoryBlueSteel", bevel=0.01))
    return finish_asset(p, "FB_ChangingBench")


def fb_peg_rail():
    p = []
    # Lleixa i tauler de paret amb ganxos i granota de feina
    p.append(box((2.20, 0.05, 0.16), (0, -0.025, 0.10), mat_name="MAT_Plywood", bevel=0.012))
    p.append(box((2.20, 0.22, 0.04), (0, -0.12, 0.19), mat_name="MAT_FactoryBlueSteel", bevel=0.012))
    for sx in (-0.9, 0.0, 0.9):
        p.append(box((0.05, 0.18, 0.12), (sx, -0.08, 0.09), mat_name="MAT_FactoryBlueSteel", bevel=0.01))
    for i in range(5):
        x = -0.82 + i * 0.41
        p.append(cyl_between((x, -0.05, 0.04), (x, -0.16, 0.0), 0.018, "MAT_Iron", segments=8))
        p.append(cyl_between((x, -0.16, 0.0), (x, -0.16, -0.05), 0.018, "MAT_Iron", segments=8))
    # Granota blava penjada i drap penjat
    p.append(box((0.52, 0.06, 0.86), (-0.42, -0.17, -0.48), mat_name="MAT_FactoryClothBlue", bevel=0.025))
    p.append(box((0.20, 0.05, 0.46), (-0.42, -0.155, -0.14), mat_name="MAT_FactoryClothBlue", bevel=0.02))
    for sx in (-0.62, -0.22):
        p.append(box((0.10, 0.055, 0.75), (sx, -0.17, -0.50), mat_name="MAT_FactoryClothBlue", bevel=0.02))
    p.append(box((0.42, 0.05, 0.62), (0.40, -0.15, -0.35), mat_name="MAT_FactoryClothCream", bevel=0.02))
    p.append(box((0.42, 0.05, 0.22), (0.40, -0.15, -0.02), mat_name="MAT_FactoryClothCream", bevel=0.02))
    p.append(box((0.30, 0.08, 0.22), (0.88, -0.06, 0.16), mat_name="MAT_Cardboard", bevel=0.02))
    return finish_asset(p, "FB_PegRail")


def fb_wash_basin():
    p = []
    # Pica penjada amb dos aixetes, mirall i saboner (origen al pla de paret)
    p.append(box((0.78, 0.48, 0.16), (0, -0.26, 0.0), mat_name="MAT_HospitalWhite", bevel=0.025))
    p.append(box((0.62, 0.38, 0.04), (0, -0.27, 0.075), mat_name="MAT_GlassDirty", bevel=0.01))
    p.append(box((0.84, 0.045, 0.46), (0, -0.025, 0.25), mat_name="MAT_HospitalWhite", bevel=0.02))
    p.append(cylinder(0.022, 0.12, (0, -0.10, 0.32), mat_name="MAT_Chrome", segments=10))
    p.append(cyl_between((0, -0.10, 0.38), (0, -0.27, 0.38), 0.022, "MAT_Chrome", segments=10))
    p.append(cyl_between((0, -0.27, 0.38), (0, -0.27, 0.33), 0.022, "MAT_Chrome", segments=10))
    for sx in (-0.14, 0.14):
        p.append(cylinder(0.028, 0.07, (sx, -0.08, 0.33), mat_name="MAT_Chrome", segments=10))
        p.append(box((0.10, 0.03, 0.025), (sx, -0.08, 0.37), mat_name="MAT_Chrome", bevel=0.006))
    p.append(cylinder(0.045, 0.12, (0, -0.24, -0.12), mat_name="MAT_Rust", segments=12))
    p.append(box((0.74, 0.03, 0.64), (0, -0.035, 0.78), mat_name="MAT_Steel", bevel=0.012))
    p.append(box((0.68, 0.024, 0.58), (0, -0.055, 0.78), mat_name="MAT_Mirror" if False else "MAT_Chrome", bevel=0.008))
    p.append(box((0.16, 0.10, 0.24), (0.52, -0.06, 0.32), mat_name="MAT_FactoryCreamSteel", bevel=0.02))
    p.append(box((0.08, 0.04, 0.07), (0.52, -0.13, 0.24), mat_name="MAT_FactoryBlueSteel", bevel=0.01))
    return finish_asset(p, "FB_WashBasin")


def fb_office_desk():
    p = []
    p.append(box((2.10, 0.90, 0.055), (0, 0, 0.775), mat_name="MAT_FormicaCream", bevel=0.018))
    p.append(box((2.14, 0.94, 0.03), (0, 0, 0.735), mat_name="MAT_FactoryBlueSteel", bevel=0.012))
    for sx in (-1.0, 1.0):
        for sy in (-0.38, 0.38):
            p.append(box((0.07, 0.07, 0.72), (sx, sy, 0.36), mat_name="MAT_FactoryBlueSteel", bevel=0.01))
            p.append(box((0.14, 0.14, 0.025), (sx, sy, 0.012), mat_name="MAT_Iron", bevel=0.006))
    p.append(box((1.86, 0.05, 0.52), (0, 0.38, 0.44), mat_name="MAT_FactoryGreenSteel", bevel=0.015))
    # Calaixera dreta amb tres calaixos
    p.append(box((0.56, 0.68, 0.66), (0.68, 0.05, 0.40), mat_name="MAT_FactoryGreenSteel", bevel=0.02))
    for i in range(3):
        p.append(box((0.48, 0.03, 0.16), (0.68, -0.305, 0.24 + i * 0.185), mat_name="MAT_FactoryCreamSteel", bevel=0.012))
        p.append(box((0.16, 0.04, 0.03), (0.68, -0.33, 0.24 + i * 0.185), mat_name="MAT_Steel", bevel=0.008))
    # Monitor CRT, teclat, papers, carpeta, telèfon i llum
    p.append(box((0.48, 0.38, 0.38), (-0.48, 0.16, 1.00), mat_name="MAT_FactoryCreamSteel", bevel=0.035))
    p.append(box((0.40, 0.02, 0.29), (-0.48, -0.045, 1.01), mat_name="MAT_ScreenGreen", bevel=0.01))
    p.append(box((0.40, 0.30, 0.06), (-0.48, 0.05, 0.84), mat_name="MAT_BlackPaint", bevel=0.02))
    p.append(box((0.46, 0.16, 0.03), (-0.48, -0.16, 0.82), rot=(0, 0, radians(3)), mat_name="MAT_FactoryCreamSteel", bevel=0.01))
    for i in range(3):
        for j in range(2):
            p.append(box((0.012, 0.012, 0.015), (-0.62 + i * 0.14, -0.21 + j * 0.09, 0.84), mat_name="MAT_BlackPaint", bevel=0.002))
    p.append(box((0.32, 0.24, 0.02), (0.18, -0.10, 0.815), rot=(0, 0, radians(-8)), mat_name="MAT_Paper", bevel=0.005))
    p.append(box((0.30, 0.22, 0.02), (0.24, -0.04, 0.835), rot=(0, 0, radians(5)), mat_name="MAT_Paper", bevel=0.005))
    p.append(box((0.42, 0.30, 0.035), (-0.08, 0.22, 0.825), rot=(0, 0, radians(12)), mat_name="MAT_Cardboard", bevel=0.008))
    p.append(box((0.24, 0.20, 0.07), (0.42, 0.20, 0.84), mat_name="MAT_BlackPaint", bevel=0.015))
    p.append(box((0.20, 0.06, 0.06), (0.42, 0.09, 0.88), mat_name="MAT_BlackPaint", bevel=0.015))
    p.append(cylinder(0.09, 0.03, (-0.92, 0.22, 0.82), mat_name="MAT_Iron", segments=16))
    p.append(cylinder(0.018, 0.32, (-0.92, 0.22, 0.98), mat_name="MAT_Steel", segments=8))
    p.append(cyl_between((-0.92, 0.22, 1.13), (-0.80, 0.08, 1.22), 0.018, "MAT_Steel", segments=8))
    p.append(lathe([(0.11, 0.0), (0.07, 0.08), (0.03, 0.12), (0.0, 0.125)], mat_name="MAT_FactoryGreenSteel",
                   segments=16, loc=(-0.78, 0.06, 1.15), rot=(radians(30), 0, radians(20))))
    p.append(sphere(0.035, (-0.78, 0.06, 1.15), mat_name="MAT_WarmLight", segments=10, rings=6))
    return finish_asset(p, "FB_OfficeDesk")


def fb_hanging_lamp():
    p = []
    # Llampara industrial penjada (origen al sostre, baixa 3 m)
    p.append(cylinder(0.11, 0.06, (0, 0, -0.03), mat_name="MAT_Iron", segments=16, bevel=0.01))
    p.append(cylinder(0.02, 2.58, (0, 0, -1.35), mat_name="MAT_Iron", segments=8))
    for z in (-0.6, -1.35, -2.1):
        p.append(torus(0.04, 0.01, (0, 0, z), rot=(pi * 0.5, 0, 0), mat_name="MAT_Iron", major_seg=12, minor_seg=5))
    # Pantalla esmaltada verda, difusor i gàbia de protecció
    p.append(lathe([(0.38, -2.72), (0.35, -2.62), (0.24, -2.44), (0.11, -2.34), (0.06, -2.30)],
                   mat_name="MAT_FactoryGreenSteel", segments=24, angle=55))
    p.append(cylinder(0.07, 0.14, (0, 0, -2.32), mat_name="MAT_Iron", segments=14))
    p.append(sphere(0.105, (0, 0, -2.745), mat_name="MAT_WarmLight", scale=(1.0, 1.0, 1.25), segments=14, rings=7))
    p.append(torus(0.34, 0.012, (0, 0, -2.86), mat_name="MAT_Iron", major_seg=22, minor_seg=5))
    for i in range(4):
        a = tau * i / 4.0
        p.append(bar3((cos(a) * 0.34, sin(a) * 0.34, -2.86),
                      (cos(a) * 0.24, sin(a) * 0.24, -2.55), 0.012, 0.012, "MAT_Iron", 0.003))
    return finish_asset(p, "FB_HangingLamp")


def fb_linear_light():
    p = []
    # Llum lineal industrial de sostre (origen a la cara inferior del sostre)
    p.append(box((1.60, 0.18, 0.075), (0, 0, -0.038), mat_name="MAT_FactoryGreenSteel", bevel=0.018))
    p.append(box((1.46, 0.14, 0.03), (0, 0, -0.085), mat_name="MAT_FactoryCreamSteel", bevel=0.01))
    p.append(cylinder(0.034, 1.42, (0, 0, -0.10), rot=(0, pi * 0.5, 0), mat_name="MAT_ColdLight", segments=14))
    for sx in (-0.75, 0.75):
        p.append(box((0.06, 0.21, 0.11), (sx, 0, -0.05), mat_name="MAT_FactoryCreamSteel", bevel=0.012))
        p.append(cylinder(0.022, 0.03, (sx, 0, -0.02), mat_name="MAT_Steel", segments=8))
    for sx in (-0.45, 0.0, 0.45):
        p.append(torus(0.062, 0.007, (sx, 0, -0.10), rot=(pi * 0.5, 0, 0), mat_name="MAT_Steel",
                       major_seg=14, minor_seg=4))
    p.append(box((1.36, 0.012, 0.012), (0, -0.05, -0.15), mat_name="MAT_Steel", bevel=0.002))
    p.append(box((1.36, 0.012, 0.012), (0, 0.05, -0.15), mat_name="MAT_Steel", bevel=0.002))
    return finish_asset(p, "FB_LinearLight")


def fb_pallet_crates():
    p = []
    # Palet de fusta amb caixes i corrioles
    for i in range(5):
        p.append(box((0.14, 1.05, 0.04), (-0.48 + i * 0.24, 0, 0.16), mat_name="MAT_Plywood", bevel=0.008))
    for sy in (-0.45, 0.0, 0.45):
        p.append(box((1.12, 0.13, 0.11), (0, sy, 0.075), mat_name="MAT_ChurchOak", bevel=0.012))
    for sx in (-0.47, 0.0, 0.47):
        p.append(box((0.12, 1.03, 0.03), (sx, 0, 0.015), mat_name="MAT_ChurchOak", bevel=0.008))
    p += wood_crate((-0.25, -0.24, 0.35), (0.56, 0.52, 0.38), radians(2))
    p += wood_crate((0.27, -0.22, 0.36), (0.53, 0.54, 0.40), radians(-3))
    p += wood_crate((-0.02, 0.26, 0.36), (0.58, 0.48, 0.40), radians(4))
    p += wood_crate((-0.03, 0.02, 0.80), (0.72, 0.60, 0.46), radians(-5))
    for sx in (-0.26, 0.26):
        p.append(box((0.05, 0.64, 0.012), (sx * 0.72, 0.02, 1.036), mat_name="MAT_BlackPaint", bevel=0.003))
    p.append(box((0.2, 0.14, 0.12), (0.34, 0.26, 0.36), mat_name="MAT_Cardboard", bevel=0.015))
    return finish_asset(p, "FB_PalletCrates")


def fb_hand_truck():
    p = []
    # Carreto de dues rodes amb xapa i nanses
    for sx in (-0.26, 0.26):
        p.append(cylinder(0.025, 1.42, (sx, 0.0, 0.78), mat_name="MAT_FactoryRedSteel", segments=12))
    p.append(cyl_between((-0.26, 0.0, 1.47), (0.26, 0.0, 1.47), 0.027, "MAT_FactoryRedSteel", segments=12))
    p.append(box((0.54, 0.46, 0.055), (0, -0.20, 0.035), mat_name="MAT_FactoryBlueSteel", bevel=0.015))
    p.append(box((0.54, 0.46, 0.03), (0, -0.20, 0.078), mat_name="MAT_Steel", bevel=0.008))
    for z in (0.35, 0.75, 1.15):
        p.append(cyl_between((-0.26, 0.0, z), (0.26, 0.0, z), 0.022, "MAT_FactoryRedSteel", segments=10))
    for sx in (-0.30, 0.30):
        p.append(cylinder(0.17, 0.07, (sx, 0.10, 0.17), rot=(0, pi * 0.5, 0), mat_name="MAT_Rubber", segments=20, bevel=0.015))
        p.append(cylinder(0.075, 0.085, (sx, 0.10, 0.17), rot=(0, pi * 0.5, 0), mat_name="MAT_Steel", segments=14))
        p.append(bar3((sx * 0.86, 0.0, 0.30), (sx * 0.86, 0.10, 0.17), 0.06, 0.045, "MAT_Iron", 0.012))
    return finish_asset(p, "FB_HandTruck")


BUILDERS = [
    ("FB_Conveyor", lambda: fb_conveyor(False)),
    ("FB_ConveyorStalled", lambda: fb_conveyor(True)),
    ("FB_CanTray", fb_can_tray),
    ("FB_CanTraySpilled", fb_can_tray_spilled),
    ("FB_LabelerMachine", lambda: fb_labeler_machine(False)),
    ("FB_LabelerStalled", lambda: fb_labeler_machine(True)),
    ("FB_Retort", fb_retort),
    ("FB_BrineTank", fb_brine_tank),
    ("FB_FishTable", fb_fish_table),
    ("FB_FishCrate", fb_fish_crate),
    ("FB_ColdShelf", fb_cold_shelf),
    ("FB_Compressor", fb_compressor),
    ("FB_ColdDoor", fb_cold_door),
    ("FB_Loom", lambda: fb_loom(False)),
    ("FB_LoomBroken", lambda: fb_loom(True)),
    ("FB_SewingTable", fb_sewing_table),
    ("FB_SpoolRack", fb_spool_rack),
    ("FB_DyeVatRed", lambda: fb_dye_vat("FB_DyeVatRed", "MAT_FactoryDyeRed")),
    ("FB_DyeVatBlue", lambda: fb_dye_vat("FB_DyeVatBlue", "MAT_FactoryDyeBlue")),
    ("FB_FoldingTable", fb_folding_table),
    ("FB_ClothTrolley", fb_cloth_trolley),
    ("FB_Forge", fb_forge),
    ("FB_Anvil", fb_anvil),
    ("FB_PowerHammer", fb_power_hammer),
    ("FB_HydraulicPress", lambda: fb_hydraulic_press(False)),
    ("FB_HydraulicPressStalled", lambda: fb_hydraulic_press(True)),
    ("FB_BarRack", fb_bar_rack),
    ("FB_BarStack", fb_bar_stack),
    ("FB_OverheadCrane", fb_overhead_crane),
    ("FB_CutSaw", lambda: fb_cut_saw(False)),
    ("FB_CutSawStalled", lambda: fb_cut_saw(True)),
    ("FB_Grinder", fb_grinder),
    ("FB_QuenchTank", fb_quench_tank),
    ("FB_Workbench", fb_workbench),
    ("FB_LockerRow", fb_locker_row),
    ("FB_ChangingBench", fb_changing_bench),
    ("FB_PegRail", fb_peg_rail),
    ("FB_WashBasin", fb_wash_basin),
    ("FB_OfficeDesk", fb_office_desk),
    ("FB_HangingLamp", fb_hanging_lamp),
    ("FB_LinearLight", fb_linear_light),
    ("FB_PalletCrates", fb_pallet_crates),
    ("FB_HandTruck", fb_hand_truck),
    ("FB_CrateOpenCans", fb_crate_open_cans),
    ("FB_CrateOpenParts", fb_crate_open_parts),
    ("FB_SpoolRackTipped", fb_spool_rack_tipped),
    ("FB_CardboardCollapsed", fb_cardboard_collapsed),
    ("FB_ScrapPile", fb_scrap_pile),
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
    L.arrange_showroom(objs, spacing_x=6.0, cols=6, spacing_y=6.0)
    bpy.context.preferences.filepaths.save_version = 0
    blend = os.path.join(os.path.dirname(os.path.abspath(__file__)), "factories_brutalist_source.blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend)
    print("TOTAL", len(objs))


if __name__ == "__main__":
    build_and_save()
