# ATENCIÓ: generador antic. La mansió es refeu amb furniture_source/furn_deco*.py
# i raso_brutalist_source/pilot_mansion_inside.py / pilot_deco_kit.py.
"""Assets hero Art Deco d'Iberia per a la mansió (lot 2: mobiliari i decoració)."""
import sys
import math
import importlib
from math import radians, sin, cos, pi, tau
from mathutils import Vector

sys.path.insert(0, r"F:\FIB\fib\assets\models\mansion_hero_source")
import mansion_builder_lib as L
importlib.reload(L)
from mansion_builder_lib import (box, bar3, lathe, fluted_shaft, cylinder, torus, sphere,
                                 prism_xz, prism_xy, frustum, chamfered_frustum, sunburst,
                                 join, export_asset, finish_asset)


def _diamond(cx, cy, rx, ry, z0, z1, mat_name, name="Diamond"):
    pts = [(cx, cy + ry), (cx + rx, cy), (cx, cy - ry), (cx - rx, cy)]
    return prism_xy(pts, z0, z1, mat_name=mat_name, bevel=0.0, name=name)


def build_bed():
    p = []
    W, LEN = 2.1, 2.3
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.14, 0.14, 0.12), (sx * 0.92, sy * 1.00, 0.06),
                         mat_name="MAT_Brass", bevel=0.015))
    p.append(box((2.06, 2.26, 0.20), (0, 0, 0.22), mat_name="MAT_Wood", bevel=0.025))
    p.append(box((2.11, 2.31, 0.045), (0, 0, 0.135), mat_name="MAT_Brass", bevel=0.01))
    p.append(box((1.98, 2.12, 0.24), (0, -0.05, 0.44), mat_name="MAT_Linen", bevel=0.07, segs=2))
    # Màrfega verda amb caiguda lateral i rivet de llautó
    p.append(box((2.04, 1.36, 0.10), (0, -0.42, 0.558), mat_name="MAT_FabricEmerald", bevel=0.04, segs=2))
    for sx in (-1, 1):
        p.append(box((0.045, 1.36, 0.28), (sx * 1.02, -0.42, 0.45),
                     mat_name="MAT_FabricEmerald", bevel=0.02))
    p.append(box((2.05, 0.16, 0.12), (0, 0.18, 0.56), mat_name="MAT_Linen", bevel=0.03, segs=2))
    p.append(box((2.06, 0.035, 0.02), (0, 0.18, 0.625), mat_name="MAT_Brass", bevel=0.005))
    # Capçal escalonat
    hb = [(-1.12, 0.20), (1.12, 0.20), (1.12, 0.95), (0.86, 0.95), (0.86, 1.20),
          (0.60, 1.20), (0.60, 1.45), (0.36, 1.45), (0.24, 1.58), (-0.24, 1.58),
          (-0.36, 1.45), (-0.60, 1.45), (-0.60, 1.20), (-0.86, 1.20), (-0.86, 0.95),
          (-1.12, 0.95)]
    p.append(prism_xz(hb, 0.16, y=1.10, mat_name="MAT_Wood", bevel=0.02))
    for sx in (-1, 1):
        p.append(box((0.045, 0.035, 0.72), (sx * 0.72, 1.01, 0.58), mat_name="MAT_Brass", bevel=0.008))
        p.append(box((0.045, 0.035, 0.24), (sx * 0.50, 1.01, 1.24), mat_name="MAT_Brass", bevel=0.008))
    p.append(box((1.44, 0.035, 0.045), (0, 1.01, 0.94), mat_name="MAT_Brass", bevel=0.008))
    p.extend(sunburst(0.0, 0.72, 1.01, 0.18, 0.46, 0.34, rays=11, half_width=0.032,
                      depth=0.035, mat_name="MAT_Brass", name="SolLlit"))
    p.append(cylinder(0.17, 0.05, (0, 1.005, 0.72), rot=(pi * 0.5, 0, 0),
                      mat_name="MAT_Brass", segments=24))
    # Coixins
    for sx in (-1, 1):
        p.append(box((0.72, 0.42, 0.15), (sx * 0.48, 0.76, 0.635),
                     rot=(radians(-18), 0, radians(sx * 4)), mat_name="MAT_Linen", bevel=0.06, segs=2))
    p.append(box((0.52, 0.34, 0.13), (0, 0.48, 0.635), rot=(radians(-12), 0, 0),
                 mat_name="MAT_FabricBurgundy", bevel=0.055, segs=2))
    return finish_asset(p, "AD_Bed")


def build_desk():
    p = []
    top = 0.85
    p.append(box((2.44, 1.08, 0.05), (0, 0, top - 0.025), mat_name="MAT_MarbleDark", bevel=0.018))
    p.append(box((2.50, 1.12, 0.035), (0, 0, top - 0.075), mat_name="MAT_BrassAged", bevel=0.01))
    p.append(box((2.32, 0.95, 0.05), (0, 0, top - 0.095), mat_name="MAT_Wood", bevel=0.012))
    # Tapi de cuir i filet daurat
    p.append(box((1.10, 0.52, 0.016), (0, -0.06, top + 0.008), mat_name="MAT_Leather", bevel=0.015))
    for sy in (-1, 1):
        p.append(box((1.20, 0.024, 0.01), (0, -0.06 + sy * 0.27, top + 0.009), mat_name="MAT_Brass", bevel=0.004))
    for sx in (-1, 1):
        p.append(box((0.024, 0.52, 0.01), (sx * 0.59, -0.06, top + 0.009), mat_name="MAT_Brass", bevel=0.004))
    # Pedestals amb calaixos
    for sx in (-1, 1):
        px = sx * 0.93
        p.append(box((0.40, 0.84, 0.74), (px, 0, 0.39), mat_name="MAT_Wood", bevel=0.02))
        p.append(box((0.44, 0.88, 0.04), (px, 0, 0.77), mat_name="MAT_BrassAged", bevel=0.01))
        p.append(box((0.44, 0.88, 0.05), (px, 0, 0.045), mat_name="MAT_BrassAged", bevel=0.01))
        for k in range(3):
            z = 0.20 + k * 0.205
            p.append(box((0.33, 0.035, 0.165), (px, -0.43, z), mat_name="MAT_WoodWarm", bevel=0.012))
            p.append(box((0.17, 0.03, 0.025), (px, -0.455, z), mat_name="MAT_Brass", bevel=0.006))
            p.append(cylinder(0.022, 0.03, (px, -0.472, z), rot=(pi * 0.5, 0, 0),
                              mat_name="MAT_Brass", segments=12))
        for sy in (-1, 1):
            for j in range(4):
                p.append(box((0.032, 0.032, 0.64), (px + sx * 0.205, -0.31 + j * 0.205, 0.39),
                             mat_name="MAT_BrassAged", bevel=0.006))
    # Panell posterior (modesty) i calaix central
    p.append(box((1.46, 0.06, 0.46), (0, 0.30, 0.48), mat_name="MAT_Wood", bevel=0.012))
    p.append(box((1.46, 0.03, 0.055), (0, 0.265, 0.70), mat_name="MAT_Brass", bevel=0.006))
    p.append(prism_xz([(0, 0.60), (0.12, 0.50), (0, 0.40), (-0.12, 0.50)], 0.04, y=0.26,
                      mat_name="MAT_BrassAged", bevel=0.006))
    p.append(box((1.24, 0.04, 0.13), (0, -0.46, 0.70), mat_name="MAT_WoodWarm", bevel=0.012))
    p.append(box((0.32, 0.03, 0.022), (0, -0.487, 0.70), mat_name="MAT_Brass", bevel=0.006))
    return finish_asset(p, "AD_DeskVIP")


def build_safe():
    p = []
    W, D, H = 1.2, 1.0, 1.8
    p.append(box((W, D, H), (0, 0, H * 0.5), mat_name="MAT_PaintedMetal", bevel=0.03, segs=2))
    p.append(box((W + 0.08, D + 0.08, 0.10), (0, 0, 0.05), mat_name="MAT_BrassAged", bevel=0.02))
    p.append(box((W + 0.06, D + 0.06, 0.10), (0, 0, H + 0.02), mat_name="MAT_BrassAged", bevel=0.015))
    p.append(box((W - 0.18, D - 0.18, 0.07), (0, 0, H + 0.105), mat_name="MAT_PaintedMetal", bevel=0.015))
    p.append(box((W - 0.44, D - 0.44, 0.06), (0, 0, H + 0.17), mat_name="MAT_Brass", bevel=0.012))
    # Porta i marc
    p.append(box((W - 0.14, 0.09, H - 0.30), (0, -D * 0.5 - 0.02, H * 0.5),
                 mat_name="MAT_PaintedMetal", bevel=0.02))
    for sx in (-1, 1):
        p.append(box((0.06, 0.045, H - 0.22), (sx * (W * 0.5 - 0.11), -D * 0.5 - 0.08, H * 0.5),
                     mat_name="MAT_Brass", bevel=0.008))
    for sz in (-1, 1):
        p.append(box((W - 0.16, 0.045, 0.06), (0, -D * 0.5 - 0.08, H * 0.5 + sz * (H * 0.5 - 0.12)),
                     mat_name="MAT_Brass", bevel=0.008))
    # Sol radiant, dial i volant
    cz = H * 0.63
    p.extend(sunburst(0.0, cz, -D * 0.5 - 0.085, 0.24, 0.50, 0.36, rays=13, half_width=0.045,
                      depth=0.045, mat_name="MAT_Brass", name="SolCaixa"))
    p.append(cylinder(0.24, 0.07, (0, -D * 0.5 - 0.095, cz), rot=(pi * 0.5, 0, 0),
                      mat_name="MAT_Brass", segments=32))
    p.append(cylinder(0.11, 0.09, (0, -D * 0.5 - 0.12, cz), rot=(pi * 0.5, 0, 0),
                      mat_name="MAT_BrassAged", segments=24))
    p.append(cylinder(0.045, 0.04, (0, -D * 0.5 - 0.145, cz), rot=(pi * 0.5, 0, 0),
                      mat_name="MAT_Glow", segments=16))
    hz = 0.74
    p.append(box((0.42, 0.045, 0.045), (0, -D * 0.5 - 0.115, hz), mat_name="MAT_Brass", bevel=0.01))
    for sx in (-1, 1):
        p.append(box((0.05, 0.05, 0.09), (sx * 0.17, -D * 0.5 - 0.10, hz), mat_name="MAT_BrassAged", bevel=0.008))
        p.append(sphere(0.04, (sx * 0.22, -D * 0.5 - 0.135, hz), mat_name="MAT_Brass", segments=12, rings=6))
    # Frontisses i reblons
    for z in (0.40, 0.90, 1.40):
        p.append(cylinder(0.055, 0.20, (-W * 0.5 + 0.015, -D * 0.5 - 0.03, z),
                          mat_name="MAT_BrassAged", segments=16))
        p.append(cylinder(0.07, 0.03, (-W * 0.5 + 0.015, -D * 0.5 - 0.03, z + 0.10),
                          mat_name="MAT_Brass", segments=16))
    for i in range(6):
        z = 0.24 + i * 0.285
        p.append(sphere(0.025, (-W * 0.5 + 0.10, -D * 0.5 - 0.075, z), mat_name="MAT_Brass", segments=10, rings=5))
        p.append(sphere(0.025, (W * 0.5 - 0.10, -D * 0.5 - 0.075, z), mat_name="MAT_Brass", segments=10, rings=5))
    return finish_asset(p, "AD_Safe")


def build_sofa():
    p = []
    W, D = 2.30, 0.95
    p.append(box((W - 0.10, D - 0.12, 0.20), (0, 0, 0.18), mat_name="MAT_Wood", bevel=0.025))
    p.append(box((W - 0.04, D - 0.08, 0.045), (0, 0, 0.07), mat_name="MAT_Brass", bevel=0.01))
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.10, 0.10, 0.08), (sx * (W * 0.5 - 0.15), sy * (D * 0.5 - 0.12), 0.04),
                         mat_name="MAT_BrassAged", bevel=0.012))
    p.append(box((W - 0.26, D - 0.28, 0.16), (0, -0.02, 0.355), mat_name="MAT_FabricEmerald", bevel=0.045, segs=2))
    for sx in (-1, 1):
        p.append(box((0.96, 0.66, 0.13), (sx * 0.49, -0.07, 0.455), mat_name="MAT_FabricEmerald", bevel=0.045, segs=2))
    # Braços escalonats
    for sx in (-1, 1):
        ax = sx * (W * 0.5 - 0.10)
        p.append(box((0.16, D - 0.06, 0.40), (ax, 0, 0.44), mat_name="MAT_Wood", bevel=0.025))
        p.append(box((0.18, D - 0.02, 0.06), (ax, 0, 0.67), mat_name="MAT_BrassAged", bevel=0.012))
        p.append(box((0.15, D - 0.16, 0.12), (ax, 0, 0.74), mat_name="MAT_FabricEmerald", bevel=0.035, segs=2))
        p.append(cylinder(0.05, 0.03, (ax, -D * 0.5 + 0.005, 0.50), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_Brass", segments=20))
    # Respatller amb canals encoixinats
    p.append(box((W - 0.20, 0.10, 0.66), (0, 0.415, 0.56), mat_name="MAT_Wood", bevel=0.025))
    n = 6
    cw = (W - 0.44) / float(n)
    for i in range(n):
        cx = -(W - 0.44) * 0.5 + cw * (i + 0.5)
        p.append(box((cw - 0.025, 0.12, 0.46), (cx, 0.355, 0.68), mat_name="MAT_FabricEmerald", bevel=0.05, segs=2))
    p.append(box((W - 0.20, 0.14, 0.08), (0, 0.38, 0.90), mat_name="MAT_BrassAged", bevel=0.015))
    # Coixins
    for sx in (-1, 1):
        p.append(box((0.36, 0.14, 0.36), (sx * (W * 0.5 - 0.42), 0.22, 0.62),
                     rot=(radians(-18), 0, radians(sx * 12)), mat_name="MAT_FabricBurgundy", bevel=0.05, segs=2))
    return finish_asset(p, "AD_Sofa")


def build_armchair():
    p = []
    W, D = 0.98, 0.92
    p.append(box((W - 0.08, D - 0.10, 0.15), (0, 0.02, 0.20), mat_name="MAT_Wood", bevel=0.025))
    p.append(box((W - 0.03, D - 0.07, 0.04), (0, 0.02, 0.075), mat_name="MAT_Brass", bevel=0.01))
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.085, 0.085, 0.075), (sx * (W * 0.5 - 0.13), 0.02 + sy * (D * 0.5 - 0.12), 0.0375),
                         mat_name="MAT_BrassAged", bevel=0.01))
    p.append(box((W - 0.24, D - 0.26, 0.15), (0, -0.04, 0.36), mat_name="MAT_Leather", bevel=0.04, segs=2))
    p.append(box((0.52, 0.56, 0.12), (0, -0.06, 0.445), mat_name="MAT_Leather", bevel=0.045, segs=2))
    for sx in (-1, 1):
        ax = sx * (W * 0.5 - 0.10)
        p.append(box((0.16, D - 0.06, 0.38), (ax, 0, 0.44), mat_name="MAT_Wood", bevel=0.025))
        p.append(box((0.18, D - 0.02, 0.055), (ax, 0, 0.68), mat_name="MAT_BrassAged", bevel=0.012))
        p.append(box((0.15, D - 0.16, 0.11), (ax, 0, 0.74), mat_name="MAT_Leather", bevel=0.035, segs=2))
        p.append(cylinder(0.045, 0.03, (ax, -D * 0.5 + 0.005, 0.50), rot=(pi * 0.5, 0, 0),
                          mat_name="MAT_Brass", segments=18))
    p.append(box((W - 0.18, 0.10, 0.64), (0, 0.39, 0.56), mat_name="MAT_Wood", bevel=0.025))
    for cx in (-0.155, 0.0, 0.155):
        p.append(box((0.135, 0.12, 0.43), (cx, 0.33, 0.68), mat_name="MAT_Leather", bevel=0.045, segs=2))
    p.append(box((W - 0.18, 0.13, 0.075), (0, 0.36, 0.89), mat_name="MAT_BrassAged", bevel=0.015))
    p.append(box((0.30, 0.13, 0.30), (0, 0.21, 0.62), rot=(radians(-16), 0, 0),
                 mat_name="MAT_FabricEmerald", bevel=0.045, segs=2))
    return finish_asset(p, "AD_Armchair")


def build_coffee_table():
    p = []
    p.append(box((1.35, 0.70, 0.06), (0, 0, 0.39), mat_name="MAT_MarbleDark", bevel=0.018))
    p.append(box((1.39, 0.74, 0.035), (0, 0, 0.35), mat_name="MAT_Brass", bevel=0.01))
    p.append(box((1.20, 0.56, 0.035), (0, 0, 0.18), mat_name="MAT_Wood", bevel=0.012))
    for sx in (-1, 1):
        p.append(box((0.10, 0.55, 0.28), (sx * 0.50, 0, 0.22), mat_name="MAT_Wood", bevel=0.02))
        p.append(box((0.035, 0.45, 0.14), (sx * 0.555, 0, 0.24), mat_name="MAT_Brass", bevel=0.008))
        for sy in (-1, 1):
            p.append(box((0.11, 0.11, 0.055), (sx * 0.50, sy * 0.22, 0.035), mat_name="MAT_Brass", bevel=0.012))
    p.append(box((0.06, 0.50, 0.10), (0, 0, 0.355), mat_name="MAT_BrassAged", bevel=0.01))
    p.append(box((0.70, 0.03, 0.05), (0, 0, 0.34), mat_name="MAT_BrassAged", bevel=0.008))
    return finish_asset(p, "AD_CoffeeTable")


def _fluted_door(cx, z, y_face, width, height, mat_front, mat_reed, n_reeds=4):
    parts = []
    parts.append(box((width, 0.035, height), (cx, y_face, z), mat_name=mat_front, bevel=0.014))
    span = width - 0.16
    for j in range(n_reeds):
        rx = cx - span * 0.5 + span * float(j) / float(max(n_reeds - 1, 1))
        parts.append(box((0.045, 0.028, height - 0.10), (rx, y_face - 0.022, z), mat_name=mat_reed, bevel=0.011))
    return parts


def build_console_cabinet():
    p = []
    W, D = 2.0, 0.50
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.055, 0.055, 0.18), (sx * (W * 0.5 - 0.10), sy * (D * 0.5 - 0.07), 0.09),
                         mat_name="MAT_Brass", bevel=0.01))
    p.append(box((W - 0.08, D - 0.06, 0.56), (0, 0, 0.47), mat_name="MAT_Wood", bevel=0.02))
    p.append(box((W + 0.04, D + 0.04, 0.055), (0, 0, 0.80), mat_name="MAT_MarbleDark", bevel=0.016))
    p.append(box((W + 0.08, D + 0.08, 0.03), (0, 0, 0.755), mat_name="MAT_BrassAged", bevel=0.008))
    p.append(box((W + 0.02, D + 0.02, 0.035), (0, 0, 0.19), mat_name="MAT_BrassAged", bevel=0.008))
    n = 3
    dw = (W - 0.20) / float(n)
    yf = -D * 0.5 + 0.005
    for i in range(n):
        cx = -(W - 0.20) * 0.5 + dw * (i + 0.5)
        p.extend(_fluted_door(cx, 0.47, yf, dw - 0.03, 0.47, "MAT_WoodWarm", "MAT_Wood", 4))
        hx = cx + (dw * 0.27 if i == 0 else (-dw * 0.27 if i == 2 else 0.0))
        p.append(box((0.025, 0.035, 0.16), (hx, yf - 0.035, 0.52), mat_name="MAT_Brass", bevel=0.008))
    return finish_asset(p, "AD_ConsoleCabinet")


def build_display_cabinet():
    p = []
    W, D = 1.8, 0.48
    # Cos baix
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.05, 0.05, 0.16), (sx * (W * 0.5 - 0.09), sy * (D * 0.5 - 0.06), 0.08),
                         mat_name="MAT_Brass", bevel=0.01))
    p.append(box((W - 0.06, D - 0.04, 0.58), (0, 0, 0.45), mat_name="MAT_Wood", bevel=0.02))
    p.append(box((W + 0.02, D + 0.02, 0.045), (0, 0, 0.76), mat_name="MAT_MarbleCream", bevel=0.014))
    p.append(box((W + 0.06, D + 0.06, 0.028), (0, 0, 0.725), mat_name="MAT_BrassAged", bevel=0.007))
    n = 2
    dw = (W - 0.18) / float(n)
    yf = -D * 0.5 + 0.0
    for i in range(n):
        cx = -(W - 0.18) * 0.5 + dw * (i + 0.5)
        p.extend(_fluted_door(cx, 0.45, yf, dw - 0.035, 0.48, "MAT_WoodWarm", "MAT_Wood", 5))
        hx = cx + (dw * 0.27 if i == 0 else -dw * 0.27)
        p.append(box((0.025, 0.035, 0.16), (hx, yf - 0.035, 0.50), mat_name="MAT_Brass", bevel=0.008))
    # Cos alt amb vitrina
    up0 = 0.785
    p.append(box((W - 0.12, 0.05, 1.28), (0, D * 0.5 - 0.06, up0 + 0.64), mat_name="MAT_Wood", bevel=0.015))
    for sx in (-1, 1):
        p.append(box((0.09, D - 0.04, 1.28), (sx * (W * 0.5 - 0.09), 0, up0 + 0.64), mat_name="MAT_Wood", bevel=0.018))
        p.append(box((0.02, 0.03, 1.20), (sx * (W * 0.5 - 0.035), -D * 0.5 + 0.04, up0 + 0.64),
                     mat_name="MAT_Brass", bevel=0.005))
    for z in (up0 + 0.02, up0 + 0.44, up0 + 0.86, up0 + 1.26):
        p.append(box((W - 0.20, D - 0.10, 0.028), (0, 0.0, z), mat_name="MAT_MarbleCream" if z == up0 + 0.44 else "MAT_Wood", bevel=0.008))
        p.append(box((W - 0.20, 0.022, 0.02), (0, -D * 0.5 + 0.062, z + 0.012), mat_name="MAT_Brass", bevel=0.004))
    # Portes de vidre brut amb marcs de llautó
    yg = -D * 0.5 + 0.025
    for sx in (-1, 1):
        cx = sx * (W - 0.26) * 0.25
        p.append(box(((W - 0.28) * 0.5 - 0.012, 0.016, 1.18), (cx, yg, up0 + 0.64), mat_name="MAT_GlassDirty", bevel=0.003))
        gw = (W - 0.28) * 0.5 - 0.012
        p.append(box((gw + 0.045, 0.032, 0.035), (cx, yg - 0.01, up0 + 1.23), mat_name="MAT_Brass", bevel=0.006))
        p.append(box((gw + 0.045, 0.032, 0.035), (cx, yg - 0.01, up0 + 0.05), mat_name="MAT_Brass", bevel=0.006))
        p.append(box((0.035, 0.032, 1.21), (cx - gw * 0.5, yg - 0.01, up0 + 0.64), mat_name="MAT_Brass", bevel=0.006))
        p.append(box((0.035, 0.032, 1.21), (cx + gw * 0.5, yg - 0.01, up0 + 0.64), mat_name="MAT_Brass", bevel=0.006))
        p.append(box((0.022, 0.035, 0.14), (cx - sx * (gw * 0.5 - 0.07), yg - 0.035, up0 + 0.64),
                     mat_name="MAT_Brass", bevel=0.007))
    # Coronament escalonat
    p.append(box((W + 0.08, D + 0.08, 0.07), (0, 0, up0 + 1.31), mat_name="MAT_BrassAged", bevel=0.014))
    p.append(box((W - 0.12, D + 0.02, 0.085), (0, 0, up0 + 1.385), mat_name="MAT_MarbleDark", bevel=0.014))
    p.append(box((W * 0.62, D - 0.04, 0.075), (0, 0, up0 + 1.46), mat_name="MAT_Brass", bevel=0.012))
    p.append(box((W * 0.32, D - 0.12, 0.06), (0, 0, up0 + 1.525), mat_name="MAT_MarbleDark", bevel=0.01))
    p.append(prism_xz([(0, up0 + 1.64), (0.18, up0 + 1.55), (0, up0 + 1.47), (-0.18, up0 + 1.55)],
                      0.06, y=0.0, mat_name="MAT_Brass", bevel=0.008))
    # Peces decoratives a les prestatgeries
    z_items = up0 + 0.455
    p.append(lathe([(0.0, 0.0), (0.085, 0.0), (0.11, 0.10), (0.075, 0.22), (0.045, 0.27), (0.06, 0.30), (0.0, 0.31)],
                   mat_name="MAT_Ceramic", segments=20, loc=(-0.55, 0.0, z_items)))
    p.append(lathe([(0.0, 0.0), (0.07, 0.0), (0.09, 0.05), (0.09, 0.16), (0.05, 0.20), (0.0, 0.205)],
                   mat_name="MAT_Brass", segments=18, loc=(-0.10, -0.02, z_items)))
    p.append(lathe([(0.0, 0.40), (0.05, 0.40), (0.07, 0.48), (0.055, 0.60), (0.03, 0.65), (0.05, 0.69), (0.0, 0.70)],
                   mat_name="MAT_CopperPatina", segments=18, loc=(0.42, 0.0, z_items)))
    p.append(lathe([(0.0, 0.0), (0.10, 0.0), (0.13, 0.03), (0.12, 0.08), (0.0, 0.09)],
                   mat_name="MAT_Ceramic", segments=20, loc=(0.62, -0.02, z_items)))
    p.append(box((0.26, 0.18, 0.06), (-0.62, -0.01, z_items + 0.44 + 0.03), mat_name="MAT_Leather", bevel=0.01))
    p.append(box((0.22, 0.15, 0.05), (-0.60, -0.01, z_items + 0.44 + 0.085), rot=(0, 0, radians(8)),
                 mat_name="MAT_FabricBurgundy", bevel=0.008))
    return finish_asset(p, "AD_DisplayCabinet")


def build_planter():
    p = []
    p.append(box((0.95, 0.95, 0.10), (0, 0, 0.05), mat_name="MAT_StoneDark", bevel=0.015))
    p.append(box((0.86, 0.86, 0.08), (0, 0, 0.14), mat_name="MAT_MarbleDark", bevel=0.015))
    p.append(box((0.90, 0.90, 0.045), (0, 0, 0.19), mat_name="MAT_BrassAged", bevel=0.008))
    p.append(chamfered_frustum(0.80, 0.80, 0.62, 0.62, 0.21, 0.86, chamfer=0.12,
                               mat_name="MAT_MarbleDark", bevel=0.012))
    # Vora i terra interior
    p.append(box((0.68, 0.68, 0.05), (0, 0, 0.865), mat_name="MAT_BrassAged", bevel=0.012))
    p.append(box((0.56, 0.56, 0.02), (0, 0, 0.895), mat_name="MAT_StoneDark", bevel=0.005))
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.07, 0.07, 0.68), (sx * 0.365, sy * 0.365, 0.54), mat_name="MAT_Brass", bevel=0.01))
            p.append(box((0.09, 0.09, 0.055), (sx * 0.365, sy * 0.365, 0.225), mat_name="MAT_BrassAged", bevel=0.01))
    # Palmera geomètrica de llautó (7 fulles)
    base_z = 0.90
    fronds = [(0.0, 1.15, 0.46), (0.48, 1.06, 0.42), (-0.48, 1.06, 0.42),
              (0.95, 1.0, 0.42), (-0.95, 1.0, 0.42), (1.85, 0.86, 0.38),
              (-1.85, 0.86, 0.38), (2.7, 0.70, 0.34), (-2.7, 0.70, 0.34)]
    for idx, (az, rise, reach) in enumerate(fronds):
        pts = []
        segs = 4
        for s in range(segs + 1):
            t = float(s) / float(segs)
            rr = reach * (t ** 1.15) * 0.95
            zz = base_z + rise * sin(t * pi * 0.56) / sin(pi * 0.56) * (0.90 if idx else 1.0)
            # flexió cap enfora a la punta
            if s == segs:
                zz -= 0.10
            pts.append(Vector((cos(az) * rr, sin(az) * rr, zz)))
        mat_stem = "MAT_BrassAged"
        for s in range(segs):
            p.append(bar3(pts[s], pts[s + 1], 0.024, 0.024, mat_stem, 0.005, "TroncPalmera"))
        tip = pts[-1]
        # Fulles geomètriques: 7 dits amples per fronda
        for k in range(-3, 4):
            spread = az + k * 0.19
            length = 0.36 - abs(k) * 0.035
            end = tip + Vector((cos(spread) * length * 0.55, sin(spread) * length * 0.55, -length * 0.85))
            leaf_mat = "MAT_Brass" if (k + idx) % 3 != 0 else "MAT_CopperPatina"
            p.append(bar3(tip, end, 0.050, 0.013, leaf_mat, 0.005, "FullaPalmera"))
    p.append(cylinder(0.09, 0.10, (0, 0, 0.94), mat_name="MAT_BrassAged", segments=20))
    return finish_asset(p, "AD_Planter")


def build_rug():
    p = []
    W, L = 4.4, 2.6
    p.append(box((W, L, 0.018), (0, 0, 0.009), mat_name="MAT_FabricBurgundy", bevel=0.007))
    def strip(x, y, w, l, mat_name, z0, z1=0.025):
        return box((w, l, z1 - z0), (x, y, (z0 + z1) * 0.5), mat_name=mat_name, bevel=0.0)
    # Vores
    for sy in (-1, 1):
        p.append(strip(0, sy * (L * 0.5 - 0.16), W - 0.28, 0.075, "MAT_Linen", 0.017))
        p.append(strip(0, sy * (L * 0.5 - 0.28), W - 0.56, 0.03, "MAT_FabricEmerald", 0.018, 0.026))
    for sx in (-1, 1):
        p.append(strip(sx * (W * 0.5 - 0.16), 0, 0.075, L - 0.40, "MAT_Linen", 0.017))
        p.append(strip(sx * (W * 0.5 - 0.28), 0, 0.03, L - 0.68, "MAT_FabricEmerald", 0.018, 0.026))
    # Cantonades escalonades
    for sx in (-1, 1):
        for sy in (-1, 1):
            cx, cy = sx * (W * 0.5 - 0.55), sy * (L * 0.5 - 0.48)
            p.append(strip(cx, cy, 0.46, 0.055, "MAT_BrassAged", 0.019, 0.027))
            p.append(strip(cx + sx * 0.20, cy - sy * 0.10, 0.055, 0.24, "MAT_BrassAged", 0.019, 0.027))
            p.append(strip(cx - sx * 0.12, cy + sy * 0.05, 0.20, 0.04, "MAT_Linen", 0.019, 0.028))
    # Medalló central
    p.append(_diamond(0, 0, 1.25, 0.72, 0.019, 0.026, "MAT_FabricEmerald"))
    p.append(_diamond(0, 0, 1.03, 0.59, 0.024, 0.028, "MAT_Linen"))
    p.append(_diamond(0, 0, 0.86, 0.49, 0.027, 0.031, "MAT_FabricBurgundy"))
    p.append(_diamond(0, 0, 0.46, 0.26, 0.030, 0.034, "MAT_BrassAged"))
    p.append(_diamond(0, 0, 0.30, 0.17, 0.033, 0.036, "MAT_FabricEmerald"))
    # Petits rombes laterals i raigs
    for sx in (-1, 1):
        for sx2 in (-1, 1):
            p.append(_diamond(sx * 1.52, sx2 * 0.58, 0.17, 0.10, 0.019, 0.025, "MAT_Linen"))
            p.append(_diamond(sx * 1.52, sx2 * 0.58, 0.09, 0.055, 0.024, 0.027, "MAT_FabricEmerald"))
        for k in range(3):
            y = -0.34 + k * 0.34
            p.append(strip(sx * (0.92 + abs(y) * -0.0), y, 0.22, 0.03, "MAT_Linen", 0.026, 0.029))
    for sy in (-1, 1):
        for k in range(5):
            p.append(_diamond(-1.10 + k * 0.55, sy * 0.92, 0.11, 0.065, 0.019, 0.025, "MAT_Linen"))
    return finish_asset(p, "AD_Rug")


def build_nightstand():
    p = []
    W, D = 0.55, 0.42
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.04, 0.04, 0.16), (sx * (W * 0.5 - 0.05), sy * (D * 0.5 - 0.05), 0.08),
                         mat_name="MAT_Brass", bevel=0.008))
    p.append(box((W - 0.04, D - 0.03, 0.40), (0, 0, 0.35), mat_name="MAT_Wood", bevel=0.015))
    p.append(box((W + 0.03, D + 0.03, 0.035), (0, 0, 0.57), mat_name="MAT_MarbleDark", bevel=0.012))
    p.append(box((W + 0.055, D + 0.055, 0.022), (0, 0, 0.542), mat_name="MAT_BrassAged", bevel=0.006))
    p.append(box((W - 0.02, D - 0.01, 0.03), (0, 0, 0.175), mat_name="MAT_BrassAged", bevel=0.008))
    p.append(box((0.41, 0.035, 0.17), (0, -D * 0.5 + 0.005, 0.43), mat_name="MAT_WoodWarm", bevel=0.012))
    for j in range(3):
        p.append(box((0.03, 0.025, 0.13), (-0.10 + j * 0.10, -D * 0.5 - 0.018, 0.43),
                     mat_name="MAT_Wood", bevel=0.008))
    p.append(box((0.12, 0.035, 0.025), (0, -D * 0.5 - 0.035, 0.43), mat_name="MAT_Brass", bevel=0.007))
    p.append(box((0.41, 0.02, 0.02), (0, -D * 0.5 + 0.008, 0.285), mat_name="MAT_Brass", bevel=0.005))
    return finish_asset(p, "AD_Nightstand")


def build_table_lamp():
    p = []
    p.append(box((0.20, 0.16, 0.035), (0, 0, 0.0175), mat_name="MAT_BrassAged", bevel=0.008))
    p.append(box((0.15, 0.12, 0.03), (0, 0, 0.05), mat_name="MAT_Brass", bevel=0.007))
    p.append(lathe([(0.06, 0.065), (0.035, 0.09), (0.024, 0.16), (0.045, 0.19), (0.025, 0.22), (0.022, 0.30), (0.0, 0.305)],
                   mat_name="MAT_Brass", segments=20))
    # Pantalla escalonada de vidre glaçat amb ànima emissiva
    p.append(box((0.34, 0.30, 0.085), (0, 0, 0.355), mat_name="MAT_GlassFrosted", bevel=0.012))
    p.append(box((0.27, 0.24, 0.075), (0, 0, 0.435), mat_name="MAT_GlassFrosted", bevel=0.012))
    p.append(box((0.19, 0.17, 0.065), (0, 0, 0.505), mat_name="MAT_GlassFrosted", bevel=0.01))
    p.append(box((0.15, 0.13, 0.20), (0, 0, 0.425), mat_name="MAT_Glow", bevel=0.02))
    for sx in (-1, 1):
        p.append(box((0.022, 0.022, 0.09), (sx * 0.155, -0.135, 0.355), mat_name="MAT_Brass", bevel=0.005))
        p.append(box((0.022, 0.022, 0.09), (sx * 0.155, 0.135, 0.355), mat_name="MAT_Brass", bevel=0.005))
    p.append(box((0.12, 0.11, 0.03), (0, 0, 0.555), mat_name="MAT_Brass", bevel=0.007))
    p.append(sphere(0.025, (0, 0, 0.585), mat_name="MAT_Brass", segments=12, rings=6))
    return finish_asset(p, "AD_TableLamp")


def build_plate_setting():
    p = []
    # Servei individual: plat amb vora daurada, tovalló i coberts
    p.append(lathe([(0.0, 0.004), (0.105, 0.004), (0.145, 0.012), (0.155, 0.018), (0.148, 0.022),
                    (0.138, 0.016), (0.095, 0.012), (0.0, 0.010)],
                   mat_name="MAT_Ceramic", segments=28, loc=(-0.05, 0, 0)))
    p.append(torus(0.142, 0.006, (-0.05, 0, 0.020), mat_name="MAT_Brass", major_seg=28, minor_seg=6))
    p.append(box((0.16, 0.11, 0.022), (-0.05, 0, 0.033), rot=(0, 0, radians(12)),
                 mat_name="MAT_Linen", bevel=0.006))
    # Forquilla i ganivet a la dreta
    p.append(box((0.016, 0.19, 0.008), (0.15, 0.0, 0.012), mat_name="MAT_Steel", bevel=0.003))
    p.append(box((0.028, 0.055, 0.008), (0.15, 0.115, 0.012), mat_name="MAT_Steel", bevel=0.003))
    p.append(box((0.018, 0.21, 0.008), (0.205, 0.0, 0.012), mat_name="MAT_Steel", bevel=0.003))
    p.append(box((0.030, 0.035, 0.014), (0.205, -0.085, 0.013), mat_name="MAT_Brass", bevel=0.005))
    return finish_asset(p, "AD_PlateSetting")


def build_book_stack():
    p = []
    books = [(-0.015, 0, 0.0, 0, "MAT_Leather", 0.32, 0.24, 0.045),
             (0.012, 0.005, 0.046, radians(7), "MAT_FabricEmerald", 0.29, 0.22, 0.038),
             (-0.01, -0.006, 0.085, radians(-5), "MAT_FabricBurgundy", 0.26, 0.20, 0.042),
             (0.02, 0.012, 0.128, radians(11), "MAT_Leather", 0.22, 0.16, 0.032)]
    for dx, dy, z0, yaw, m, w, d, h in books:
        c, s = cos(yaw), sin(yaw)
        p.append(box((w, d, h), (dx, dy, z0 + h * 0.5), rot=(0, 0, yaw), mat_name=m, bevel=0.008))
        p.append(box((w - 0.025, d - 0.02, h - 0.016), (dx - s * 0.008, dy + c * 0.008, z0 + h * 0.5),
                     rot=(0, 0, yaw), mat_name="MAT_Linen", bevel=0.003))
    return finish_asset(p, "AD_BookStack")


def build_wardrobe():
    p = []
    W, D, H = 1.18, 0.62, 2.00
    # Sòcol, potes i faixa de llautó
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.085, 0.085, 0.11), (sx * (W * 0.5 - 0.10), sy * (D * 0.5 - 0.10), 0.055),
                         mat_name="MAT_Brass", bevel=0.012))
    p.append(box((W - 0.08, D - 0.08, 0.09), (0, 0, 0.15), mat_name="MAT_Wood", bevel=0.015))
    p.append(box((W + 0.02, D + 0.02, 0.035), (0, 0, 0.205), mat_name="MAT_BrassAged", bevel=0.008))
    # Cos principal de fusta fosca
    body_z = 0.22
    body_h = H - 0.36
    p.append(box((W - 0.06, D - 0.04, body_h), (0, 0, body_z + body_h * 0.5),
                 mat_name="MAT_Wood", bevel=0.02))
    # Plafons laterals en relleu
    for sx in (-1, 1):
        p.append(box((0.045, D - 0.16, body_h - 0.25), (sx * (W * 0.5 - 0.025), 0, body_z + body_h * 0.5),
                     mat_name="MAT_WoodWarm", bevel=0.014))
    # Dues portes amb reedes, marcs i aplic de llautó
    yf = -D * 0.5 + 0.005
    door_w = (W - 0.18) * 0.5
    door_h = body_h - 0.12
    door_z = body_z + body_h * 0.5 + 0.01
    for i, cx in enumerate((-(W - 0.18) * 0.25, (W - 0.18) * 0.25)):
        p.append(box((door_w, 0.05, door_h), (cx, yf, door_z),
                     mat_name="MAT_WoodWarm", bevel=0.02))
        # Marc fi de llautó a la porta
        for sz in (-1, 1):
            p.append(box((door_w - 0.02, 0.03, 0.035),
                         (cx, yf - 0.035, door_z + sz * (door_h * 0.5 - 0.045)),
                         mat_name="MAT_Brass", bevel=0.006))
        for sx in (-1, 1):
            p.append(box((0.032, 0.03, door_h - 0.08),
                         (cx + sx * (door_w * 0.5 - 0.03), yf - 0.035, door_z),
                         mat_name="MAT_Brass", bevel=0.006))
        # Reedures verticals
        for j in range(3):
            rx = cx - door_w * 0.24 + float(j) * door_w * 0.24
            p.append(box((0.045, 0.028, door_h - 0.42), (rx, yf - 0.04, door_z - 0.06),
                         mat_name="MAT_Wood", bevel=0.01))
        # Diamant Art Deco al panell superior
        p.append(prism_xz([(0, 0.15), (0.13, 0), (0, -0.15), (-0.13, 0)], 0.028,
                          y=yf - 0.06, loc=(cx, 0, door_z + door_h * 0.29),
                          mat_name="MAT_Brass", bevel=0.006))
        p.append(prism_xz([(0, 0.085), (0.07, 0), (0, -0.085), (-0.07, 0)], 0.034,
                          y=yf - 0.07, loc=(cx, 0, door_z + door_h * 0.29),
                          mat_name="MAT_MarbleDark", bevel=0.004))
        # Tirador de llautó a la vora interior
        hx = cx + (door_w * 0.34 if i == 0 else -door_w * 0.34)
        p.append(box((0.032, 0.05, 0.24), (hx, yf - 0.075, door_z - 0.08),
                     mat_name="MAT_Brass", bevel=0.008))
        p.append(sphere(0.028, (hx, yf - 0.10, door_z + 0.04), mat_name="MAT_Brass",
                        segments=12, rings=6))
        # Frontisses de llautó
        outer = sx = (-1 if i == 0 else 1)
        hx2 = cx + outer * (door_w * 0.5 + 0.015)
        for hz in (-0.48, 0.0, 0.48):
            p.append(cylinder(0.045, 0.12, (hx2, yf - 0.02, door_z + hz),
                              mat_name="MAT_BrassAged", segments=12))
    # Coronament escalonat Art Deco
    top_z = body_z + body_h
    p.append(box((W + 0.04, D + 0.04, 0.06), (0, 0, top_z + 0.01),
                 mat_name="MAT_BrassAged", bevel=0.012))
    p.append(box((W + 0.09, D + 0.06, 0.05), (0, 0, top_z + 0.065),
                 mat_name="MAT_WoodWarm", bevel=0.014))
    p.append(box((W * 0.64, D - 0.06, 0.045), (0, 0, top_z + 0.112),
                 mat_name="MAT_Brass", bevel=0.01))
    p.append(box((W * 0.42, D - 0.16, 0.035), (0, 0, top_z + 0.15),
                 mat_name="MAT_MarbleDark", bevel=0.008))
    return finish_asset(p, "AD_Wardrobe")


BUILDERS = [
    ("AD_Bed", build_bed),
    ("AD_DeskVIP", build_desk),
    ("AD_Safe", build_safe),
    ("AD_Sofa", build_sofa),
    ("AD_Armchair", build_armchair),
    ("AD_CoffeeTable", build_coffee_table),
    ("AD_ConsoleCabinet", build_console_cabinet),
    ("AD_DisplayCabinet", build_display_cabinet),
    ("AD_Planter", build_planter),
    ("AD_Rug", build_rug),
    ("AD_Nightstand", build_nightstand),
    ("AD_TableLamp", build_table_lamp),
    ("AD_PlateSetting", build_plate_setting),
    ("AD_BookStack", build_book_stack),
    ("AD_Wardrobe", build_wardrobe),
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
