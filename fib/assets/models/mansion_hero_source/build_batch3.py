# ATENCIÓ: generador antic. La mansió es refeu amb furniture_source/furn_deco*.py
# i raso_brutalist_source/pilot_mansion_inside.py / pilot_deco_kit.py.
"""Assets hero Art Deco d'Iberia per a la mansió (lot 3: cuina, rebost i exterior)."""
import sys
import importlib
from math import radians, sin, cos, pi, tau
from mathutils import Vector

sys.path.insert(0, r"F:\FIB\fib\assets\models\mansion_hero_source")
import mansion_builder_lib as L
importlib.reload(L)
from mansion_builder_lib import (box, bar3, lathe, fluted_shaft, cylinder, torus, sphere,
                                 prism_xz, prism_xy, frustum, chamfered_frustum, sunburst,
                                 join, export_asset, finish_asset)


def build_counter(sink=False):
    p = []
    W, D = 2.0, 0.66
    # Sòcol enfonsat i cos
    p.append(box((1.88, 0.52, 0.10), (0, 0.02, 0.05), mat_name="MAT_StoneDark", bevel=0.01))
    p.append(box((W, 0.62, 0.83), (0, 0.01, 0.515), mat_name="MAT_PaintedMetal", bevel=0.012))
    # Sobre de pedra i motllura de llautó
    p.append(box((W + 0.04, 0.68, 0.07), (0, 0, 0.965), mat_name="MAT_MarbleCream", bevel=0.016))
    p.append(box((W + 0.06, 0.70, 0.025), (0, 0, 0.925), mat_name="MAT_BrassAged", bevel=0.008))
    p.append(box((W - 0.02, 0.035, 0.12), (0, 0.305, 1.055), mat_name="MAT_MarbleCream", bevel=0.008))
    # Calaixos i portes en fusta amb reedes
    yf = -0.302
    for i, sx in enumerate((-1, 1)):
        cx = sx * 0.49
        p.append(box((0.93, 0.035, 0.105), (cx, yf, 0.865), mat_name="MAT_Wood", bevel=0.012))
        p.append(box((0.26, 0.03, 0.028), (cx, yf - 0.028, 0.865), mat_name="MAT_Brass", bevel=0.007))
        p.append(box((0.93, 0.035, 0.64), (cx, yf, 0.48), mat_name="MAT_Wood", bevel=0.014))
        for j in range(5):
            rx = cx - 0.36 + j * 0.18
            p.append(box((0.042, 0.028, 0.55), (rx, yf - 0.022, 0.48), mat_name="MAT_WoodWarm", bevel=0.011))
        hx = cx + (-0.37 if i == 0 else 0.37)
        p.append(box((0.028, 0.035, 0.17), (hx, yf - 0.040, 0.57), mat_name="MAT_Brass", bevel=0.008))
        # Cantoneres de llautó
        p.append(box((0.035, 0.036, 0.64), (cx - 0.455, yf - 0.008, 0.48), mat_name="MAT_BrassAged", bevel=0.006))
        p.append(box((0.035, 0.036, 0.64), (cx + 0.455, yf - 0.008, 0.48), mat_name="MAT_BrassAged", bevel=0.006))
    # Panell posterior de fusta amb reedes (la filera també es veu bé de darrere)
    p.append(box((W - 0.10, 0.025, 0.78), (0, 0.325, 0.55), mat_name="MAT_Wood", bevel=0.01))
    for j in range(6):
        rx = -0.75 + j * 0.30
        p.append(box((0.05, 0.022, 0.66), (rx, 0.336, 0.55), mat_name="MAT_WoodWarm", bevel=0.012))
    if sink:
        # Pica: safata d'acer amb vora de llautó i aixeta
        p.append(box((0.58, 0.40, 0.006), (0, -0.04, 1.002), mat_name="MAT_Steel", bevel=0.002))
        p.append(box((0.48, 0.30, 0.004), (0, -0.04, 1.006), mat_name="MAT_GlassDirty", bevel=0.002))
        for sy in (-1, 1):
            p.append(box((0.64, 0.03, 0.014), (0, -0.04 + sy * 0.215, 1.006), mat_name="MAT_Brass", bevel=0.004))
        for sx in (-1, 1):
            p.append(box((0.03, 0.40, 0.014), (sx * 0.305, -0.04, 1.006), mat_name="MAT_Brass", bevel=0.004))
        # Aixeta de coll de cigne
        p.append(cylinder(0.05, 0.025, (0, 0.24, 1.012), mat_name="MAT_Brass", segments=18))
        p.append(cylinder(0.022, 0.28, (0, 0.24, 1.15), mat_name="MAT_Brass", segments=14))
        p.append(bar3((0, 0.24, 1.29), (0, 0.19, 1.36), 0.044, 0.044, "MAT_Brass", 0.01, "Aixeta"))
        p.append(bar3((0, 0.19, 1.36), (0, 0.07, 1.36), 0.044, 0.044, "MAT_Brass", 0.01, "Aixeta"))
        p.append(bar3((0, 0.07, 1.36), (0, 0.05, 1.28), 0.044, 0.044, "MAT_Brass", 0.01, "Aixeta"))
        p.append(cylinder(0.025, 0.05, (0, 0.05, 1.255), mat_name="MAT_Brass", segments=14))
        for sx in (-1, 1):
            p.append(sphere(0.035, (sx * 0.17, 0.24, 1.03), mat_name="MAT_Brass", segments=12, rings=6))
            p.append(bar3((sx * 0.17, 0.24, 1.03), (sx * 0.17, 0.16, 1.03), 0.022, 0.022, "MAT_Brass", 0.005, "Mànec"))
        return finish_asset(p, "AD_SinkCounter")
    return finish_asset(p, "AD_KitchenCounter")


def build_range_oven():
    p = []
    W, D = 1.5, 0.68
    p.append(box((W - 0.04, D - 0.04, 0.10), (0, 0, 0.05), mat_name="MAT_Iron", bevel=0.012))
    p.append(box((W, D, 0.82), (0, 0, 0.51), mat_name="MAT_PaintedMetal", bevel=0.02, segs=2))
    p.append(box((W + 0.04, D + 0.04, 0.05), (0, 0, 0.945), mat_name="MAT_Steel", bevel=0.012))
    # Fogons
    for sx in (-1, 1):
        for sy in (-1, 1):
            bx, by = sx * 0.38, sy * 0.16
            p.append(torus(0.105, 0.022, (bx, by, 0.985), mat_name="MAT_Iron", major_seg=24, minor_seg=6))
            p.append(cylinder(0.048, 0.02, (bx, by, 0.985), mat_name="MAT_Brass", segments=18))
            p.append(box((0.25, 0.022, 0.02), (bx, by, 1.005), mat_name="MAT_Iron", bevel=0.005))
            p.append(box((0.022, 0.25, 0.02), (bx, by, 1.005), mat_name="MAT_Iron", bevel=0.005))
    # Esquena amb barra de tovalloles
    p.append(box((W + 0.04, 0.07, 0.16), (0, 0.335, 1.05), mat_name="MAT_PaintedMetal", bevel=0.015))
    p.append(box((W + 0.04, 0.12, 0.025), (0, 0.315, 1.14), mat_name="MAT_Steel", bevel=0.008))
    p.append(cylinder(0.016, 1.34, (0, 0.30, 1.175), rot=(0, pi * 0.5, 0), mat_name="MAT_Brass", segments=14))
    for sx in (-1, 1):
        p.append(cylinder(0.018, 0.09, (sx * 0.60, 0.30, 1.175), rot=(pi * 0.5, 0, 0), mat_name="MAT_Brass", segments=12))
    # Porta del forn
    p.append(box((1.16, 0.04, 0.46), (0, -0.355, 0.38), mat_name="MAT_PaintedMetal", bevel=0.018))
    p.append(box((1.08, 0.045, 0.04), (0, -0.395, 0.585), mat_name="MAT_Brass", bevel=0.01))
    for sx in (-1, 1):
        p.append(box((0.05, 0.04, 0.05), (sx * 0.47, -0.375, 0.585), mat_name="MAT_BrassAged", bevel=0.008))
    p.append(box((0.50, 0.02, 0.20), (0, -0.38, 0.38), mat_name="MAT_GlassDirty", bevel=0.004))
    for sy in (-1, 1):
        p.append(box((0.56, 0.03, 0.035), (0, -0.39, 0.38 + sy * 0.10), mat_name="MAT_Brass", bevel=0.007))
    for sx in (-1, 1):
        p.append(box((0.035, 0.03, 0.22), (sx * 0.255, -0.39, 0.38), mat_name="MAT_Brass", bevel=0.007))
        p.append(box((0.07, 0.03, 0.05), (sx * 0.50, -0.38, 0.17), mat_name="MAT_BrassAged", bevel=0.008))
    # Taulell de comandaments i botons
    p.append(box((1.30, 0.035, 0.11), (0, -0.352, 0.76), mat_name="MAT_Steel", bevel=0.012))
    for i in range(5):
        kx = -0.46 + i * 0.23
        p.append(cylinder(0.032, 0.035, (kx, -0.378, 0.76), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_Brass", segments=16))
        p.append(box((0.012, 0.012, 0.035), (kx, -0.398, 0.76), mat_name="MAT_Iron", bevel=0.002))
    return finish_asset(p, "AD_RangeOven")


def build_refrigerator():
    p = []
    p.append(box((0.78, 0.60, 0.09), (0, 0.01, 0.045), mat_name="MAT_Iron", bevel=0.015))
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.08, 0.08, 0.07), (sx * 0.30, sy * 0.22, 0.035), mat_name="MAT_BrassAged", bevel=0.012))
    p.append(box((0.84, 0.66, 1.70), (0, 0.01, 0.93), mat_name="MAT_PaintedCream", bevel=0.065, segs=3))
    # Motllures de llautó
    p.append(box((0.86, 0.68, 0.035), (0, 0.01, 0.16), mat_name="MAT_BrassAged", bevel=0.008))
    p.append(box((0.86, 0.68, 0.045), (0, 0.01, 1.70), mat_name="MAT_BrassAged", bevel=0.01))
    p.append(box((0.72, 0.54, 0.05), (0, 0.01, 1.80), mat_name="MAT_PaintedCream", bevel=0.02))
    p.append(box((0.50, 0.40, 0.03), (0, 0.01, 1.84), mat_name="MAT_Brass", bevel=0.008))
    # Portes
    p.append(box((0.74, 0.07, 1.22), (0, -0.365, 1.045), mat_name="MAT_PaintedCream", bevel=0.05, segs=2))
    p.append(box((0.74, 0.07, 0.32), (0, -0.365, 0.27), mat_name="MAT_PaintedCream", bevel=0.035, segs=2))
    p.append(box((0.76, 0.025, 0.028), (0, -0.402, 0.445), mat_name="MAT_BrassAged", bevel=0.007))
    # Nansa i frontisses
    p.append(box((0.035, 0.055, 0.42), (0.29, -0.425, 1.04), mat_name="MAT_Brass", bevel=0.01))
    for z in (0.87, 1.21):
        p.append(box((0.05, 0.05, 0.05), (0.29, -0.398, z), mat_name="MAT_BrassAged", bevel=0.01))
    p.append(box((0.30, 0.04, 0.03), (0.12, -0.415, 0.33), mat_name="MAT_Brass", bevel=0.008))
    for z in (0.20, 0.45, 0.80, 1.50):
        p.append(cylinder(0.032, 0.10, (-0.365, -0.35, z), mat_name="MAT_BrassAged", segments=14))
    # Escut frontal
    p.append(prism_xz([(0, 0.09), (0.10, 0), (0, -0.09), (-0.10, 0)], 0.025, y=-0.405,
                      loc=(-0.18, 0, 1.56), mat_name="MAT_Brass", bevel=0.005))
    p.append(prism_xz([(0, 0.045), (0.05, 0), (0, -0.045), (-0.05, 0)], 0.03, y=-0.418,
                      loc=(-0.18, 0, 1.56), mat_name="MAT_PaintedCream", bevel=0.003))
    return finish_asset(p, "AD_Refrigerator")


def build_pantry_shelf():
    p = []
    W, D = 2.0, 0.52
    # Fons i costats escalonats
    p.append(box((1.86, 0.04, 2.10), (0, 0.205, 1.18), mat_name="MAT_Wood", bevel=0.01))
    for sx in (-1, 1):
        x = sx * 0.91
        p.append(box((0.12, 0.50, 0.12), (x, 0, 0.06), mat_name="MAT_Wood", bevel=0.015))
        p.append(box((0.14, 0.52, 0.035), (x, 0, 0.0175), mat_name="MAT_BrassAged", bevel=0.008))
        p.append(box((0.10, 0.48, 1.32), (x, 0, 0.78), mat_name="MAT_Wood", bevel=0.016))
        p.append(box((0.10, 0.40, 0.62), (x, 0.02, 1.73), mat_name="MAT_WoodWarm", bevel=0.014))
        p.append(box((0.10, 0.30, 0.16), (x, 0.04, 2.10), mat_name="MAT_Wood", bevel=0.012))
        p.append(box((0.035, 0.035, 1.96), (sx * 0.855, -0.225, 1.18), mat_name="MAT_BrassAged", bevel=0.007))
        p.append(box((0.12, 0.50, 0.035), (x, 0, 0.12), mat_name="MAT_BrassAged", bevel=0.008))
    # Prestatges
    shelf_z = [0.38, 0.92, 1.46, 2.00]
    for z in shelf_z:
        p.append(box((1.82, 0.44, 0.035), (0, 0.0, z), mat_name="MAT_WoodWarm", bevel=0.009))
        p.append(box((1.84, 0.025, 0.045), (0, -0.228, z + 0.006), mat_name="MAT_Brass", bevel=0.006))
    # Coronament escalonat
    p.append(box((2.08, 0.56, 0.07), (0, 0, 2.25), mat_name="MAT_Wood", bevel=0.014))
    p.append(box((1.96, 0.46, 0.055), (0, 0, 2.31), mat_name="MAT_WoodWarm", bevel=0.012))
    p.append(box((1.70, 0.36, 0.045), (0, 0, 2.36), mat_name="MAT_BrassAged", bevel=0.008))
    p.extend(sunburst(0.0, 2.39, -0.215, 0.08, 0.23, 0.15, rays=9, half_width=0.022,
                      depth=0.035, mat_name="MAT_Brass", name="SolPrestatge"))
    p.append(cylinder(0.075, 0.035, (0, -0.205, 2.39), rot=(pi * 0.5, 0, 0),
                      mat_name="MAT_Brass", segments=18))
    # Queviures i estris (fums, pots, capses)
    def jar(x, y, z, r, h, m):
        p.append(lathe([(0.0, 0.0), (r * 0.82, 0.0), (r, 0.03), (r, h * 0.72), (r * 0.62, h * 0.88),
                        (r * 0.68, h * 0.94), (r * 0.55, h), (0.0, h)],
                       mat_name=m, segments=18, loc=(x, y, z)))
    z0, z1, z2, z3 = [z + 0.018 for z in shelf_z]
    jar(-0.62, 0.02, z0, 0.085, 0.25, "MAT_Ceramic")
    jar(-0.36, -0.02, z0, 0.075, 0.20, "MAT_CopperPatina")
    jar(-0.10, 0.03, z0, 0.065, 0.17, "MAT_Ceramic")
    p.append(cylinder(0.085, 0.14, (0.28, 0.0, z0 + 0.07), mat_name="MAT_PaintedMetal", segments=18))
    p.append(cylinder(0.089, 0.02, (0.28, 0.0, z0 + 0.09), mat_name="MAT_BrassAged", segments=18))
    p.append(cylinder(0.078, 0.11, (0.28, 0.0, z0 + 0.195), mat_name="MAT_PaintedCream", segments=18))
    p.append(box((0.34, 0.20, 0.20), (0.60, 0.0, z0 + 0.10), mat_name="MAT_Linen", bevel=0.02))
    p.append(box((0.345, 0.205, 0.035), (0.60, 0.0, z0 + 0.12), mat_name="MAT_Leather", bevel=0.008))
    # Prestatge 2: ampolles i capsa de fusta
    jar(-0.65, 0.0, z1, 0.075, 0.32, "MAT_GlassDirty")
    jar(-0.45, 0.04, z1, 0.06, 0.26, "MAT_GlassDirty")
    jar(-0.25, -0.03, z1, 0.07, 0.24, "MAT_CopperPatina")
    jar(-0.04, 0.02, z1, 0.055, 0.22, "MAT_GlassDirty")
    p.append(box((0.44, 0.26, 0.24), (0.46, 0.0, z1 + 0.12), mat_name="MAT_Wood", bevel=0.018))
    p.append(box((0.45, 0.265, 0.04), (0.46, 0.0, z1 + 0.10), mat_name="MAT_BrassAged", bevel=0.007))
    p.append(sphere(0.045, (0.46, -0.13, z1 + 0.12), mat_name="MAT_Brass", segments=12, rings=6))
    p.append(box((0.20, 0.20, 0.14), (0.82, 0.0, z1 + 0.07), mat_name="MAT_FabricBurgundy", bevel=0.015, rot=(0, 0, radians(8))))
    # Prestatge 3: gerros i pots
    jar(-0.62, 0.0, z2, 0.11, 0.34, "MAT_Ceramic")
    jar(-0.36, 0.02, z2, 0.08, 0.26, "MAT_Brass")
    p.append(cylinder(0.09, 0.12, (0.02, 0.0, z2 + 0.06), mat_name="MAT_PaintedMetal", segments=18))
    p.append(cylinder(0.085, 0.10, (0.02, 0.0, z2 + 0.17), mat_name="MAT_CopperPatina", segments=18))
    p.append(cylinder(0.087, 0.09, (0.02, 0.0, z2 + 0.265), mat_name="MAT_PaintedCream", segments=18))
    p.append(box((0.40, 0.24, 0.22), (0.52, 0.0, z2 + 0.11), mat_name="MAT_Linen", bevel=0.02))
    p.append(box((0.405, 0.245, 0.05), (0.52, 0.0, z2 + 0.12), mat_name="MAT_FabricEmerald", bevel=0.008))
    # Prestatge 4: capses i cistelles
    for i, x in enumerate((-0.64, -0.25, 0.18, 0.58)):
        h = 0.24 - (i % 2) * 0.04
        p.append(box((0.34, 0.26, h), (x, 0.0, z3 + h * 0.5), mat_name=("MAT_WoodWarm" if i % 2 == 0 else "MAT_Linen"),
                     bevel=0.018))
        p.append(box((0.345, 0.265, 0.035), (x, 0.0, z3 + h * 0.55), mat_name="MAT_Leather", bevel=0.006))
    return finish_asset(p, "AD_PantryShelf")


def build_streetlamp():
    p = []
    p.append(box((0.58, 0.58, 0.10), (0, 0, 0.05), mat_name="MAT_StoneDark", bevel=0.015))
    p.append(box((0.46, 0.46, 0.11), (0, 0, 0.155), mat_name="MAT_Stone", bevel=0.015))
    p.append(box((0.34, 0.34, 0.10), (0, 0, 0.26), mat_name="MAT_BrassAged", bevel=0.012))
    p.append(fluted_shaft(0.30, 3.32, 0.085, 0.058, flutes=12, depth=0.10, mat_name="MAT_Iron",
                          steps=6, segs_per_flute=6, bulge=0.02, name="FustFanal"))
    for z in (0.34, 2.18, 3.22):
        p.append(torus(0.085 if z < 1 else 0.068, 0.03, (0, 0, z), mat_name="MAT_BrassAged",
                       major_seg=20, minor_seg=6))
    p.append(cylinder(0.05, 0.10, (0, 0, 3.33), mat_name="MAT_Brass", segments=16))
    # Braços de ferro
    for sx in (-1, 1):
        p.append(bar3((0, 0, 2.82), (sx * 0.20, 0, 3.20), 0.025, 0.025, "MAT_Iron", 0.005, "BracFanal"))
        p.append(bar3((sx * 0.20, 0, 3.20), (sx * 0.20, 0, 3.44), 0.025, 0.025, "MAT_Iron", 0.005, "BracFanal"))
        p.append(sphere(0.035, (sx * 0.20, 0, 3.24), mat_name="MAT_Brass", segments=10, rings=5))
    # Llanterna
    p.append(box((0.42, 0.42, 0.06), (0, 0, 3.44), mat_name="MAT_Brass", bevel=0.012))
    p.append(box((0.30, 0.30, 0.50), (0, 0, 3.72), mat_name="MAT_GlassFrosted", bevel=0.012))
    p.append(box((0.20, 0.20, 0.40), (0, 0, 3.72), mat_name="MAT_Glow", bevel=0.015))
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.045, 0.045, 0.56), (sx * 0.165, sy * 0.165, 3.72), mat_name="MAT_Brass", bevel=0.008))
    p.append(box((0.48, 0.48, 0.06), (0, 0, 4.01), mat_name="MAT_Brass", bevel=0.012))
    p.append(box((0.36, 0.36, 0.05), (0, 0, 4.065), mat_name="MAT_BrassAged", bevel=0.01))
    p.append(frustum(0.34, 0.34, 0.06, 0.06, 4.09, 4.36, mat_name="MAT_Brass", bevel=0.01))
    p.append(sphere(0.04, (0, 0, 4.365), mat_name="MAT_Glow", segments=12, rings=6))
    return finish_asset(p, "AD_StreetLamp")


def build_gate_pillar():
    p = []
    p.append(box((1.10, 1.10, 0.16), (0, 0, 0.08), mat_name="MAT_StoneDark", bevel=0.02))
    p.append(box((0.96, 0.96, 0.16), (0, 0, 0.24), mat_name="MAT_Stone", bevel=0.018))
    p.append(box((0.84, 0.84, 0.08), (0, 0, 0.36), mat_name="MAT_BrassAged", bevel=0.012))
    # Fust de pedra amb canalons i incrustacions
    p.append(box((0.78, 0.78, 1.82), (0, 0, 1.31), mat_name="MAT_Stone", bevel=0.025))
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.06, 0.06, 1.74), (sx * 0.375, sy * 0.375, 1.31), mat_name="MAT_BrassAged", bevel=0.01))
    # Panell frontal fluted i placa
    for i in range(4):
        p.append(box((0.055, 0.03, 1.28), (-0.24 + i * 0.16, -0.40, 1.34), mat_name="MAT_StoneDark", bevel=0.01))
    p.append(box((0.52, 0.035, 0.34), (0, -0.405, 0.76), mat_name="MAT_MarbleDark", bevel=0.012))
    p.append(box((0.46, 0.03, 0.035), (0, -0.425, 0.90), mat_name="MAT_Brass", bevel=0.007))
    p.append(box((0.46, 0.03, 0.035), (0, -0.425, 0.62), mat_name="MAT_Brass", bevel=0.007))
    p.append(prism_xz([(0, 0.10), (0.07, 0), (0, -0.10), (-0.07, 0)], 0.025, y=-0.43,
                      loc=(0, 0, 0.76), mat_name="MAT_Brass", bevel=0.005))
    # Capitell i llanterna
    p.append(box((0.98, 0.98, 0.10), (0, 0, 2.27), mat_name="MAT_BrassAged", bevel=0.015))
    p.append(box((0.90, 0.90, 0.14), (0, 0, 2.39), mat_name="MAT_MarbleDark", bevel=0.015))
    p.append(box((1.04, 1.04, 0.10), (0, 0, 2.51), mat_name="MAT_Brass", bevel=0.014))
    p.append(box((0.36, 0.36, 0.44), (0, 0, 2.82), mat_name="MAT_GlassFrosted", bevel=0.012))
    p.append(box((0.22, 0.22, 0.34), (0, 0, 2.82), mat_name="MAT_Glow", bevel=0.015))
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.055, 0.055, 0.50), (sx * 0.195, sy * 0.195, 2.82), mat_name="MAT_Brass", bevel=0.01))
    p.append(box((0.72, 0.72, 0.07), (0, 0, 3.10), mat_name="MAT_Brass", bevel=0.012))
    p.append(box((0.52, 0.52, 0.07), (0, 0, 3.17), mat_name="MAT_MarbleDark", bevel=0.012))
    p.append(frustum(0.44, 0.44, 0.08, 0.08, 3.21, 3.58, mat_name="MAT_Brass", bevel=0.012))
    p.append(sphere(0.055, (0, 0, 3.60), mat_name="MAT_Glow", segments=12, rings=6))
    return finish_asset(p, "AD_GatePillar")


BUILDERS = [
    ("AD_KitchenCounter", lambda: build_counter(False)),
    ("AD_SinkCounter", lambda: build_counter(True)),
    ("AD_RangeOven", build_range_oven),
    ("AD_Refrigerator", build_refrigerator),
    ("AD_PantryShelf", build_pantry_shelf),
    ("AD_StreetLamp", build_streetlamp),
    ("AD_GatePillar", build_gate_pillar),
]


def run(restart=False):
    if restart:
        L.new_scene()
    else:
        L.ensure_collection()
    objs = []
    for name, fn in BUILDERS:
        print("=== BUILD", name)
        objs.append(fn())
    return objs
