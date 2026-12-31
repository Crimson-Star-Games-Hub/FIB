"""Vida al refugi: estanteria de provisions i tallers."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector, noise

import furn_camp as camp
import mansion_builder_lib as L
from furn_lib import add, ball, bar, bottle, carton, cushion, cyl, group, picture, pipe, ring, sheet, turn
from pilot_car import loft
from refugi_lib import (BURLAP, GALV, GREY, IRON, PINE, PLY, ROPE, RUBBER, RUST, SHADOW, STEEL, TINROOF, angle_iron, asset, bolt, bucket,
                        bx, candle, crate, drum, heap, jerrycan, pallet, plank, plate, profile, sandbag, sheet_uv, table, tin_can)

FAMILY = "refugi"
CHROME, BRASS, BLACK = "MAT_FnChrome", "MAT_FnBrass", "MAT_RvPlasticBlack"


def _bench_vise(x, y, z):
    with group((x, y, z)):
        turn([(0, 0), (0.075, 0), (0.078, 0.012), (0.045, 0.030), (0.045, 0.05), (0, 0.05)], "MAT_FnVise", segs=18)
        bx((0.075, 0.18, 0.055), (0, 0.02, 0.072), "MAT_FnVise", r=0.01)
        for y0 in (-0.050, -0.125):
            bx((0.14, 0.034, 0.075), (0, y0, 0.115), "MAT_FnVise", r=0.008)
            bx((0.145, 0.010, 0.028), (0, y0 + (0.018 if y0 < -0.1 else -0.018), 0.142), STEEL)
        pipe([(0, -0.10, 0.075), (0, -0.24, 0.075)], 0.012, STEEL, 0, 10, 1)
        pipe([(-0.085, -0.225, 0.055), (0.085, -0.225, 0.095)], 0.006, STEEL, 0, 8, 1)


def survivor_shelf():
    """Estanteria de xapa i taulons plena de provisions."""
    W, D, H = 1.20, 0.42, 1.92
    for sx in (-1, 1):
        for sy in (-1, 1):
            profile((sx * W / 2, sy * D / 2, 0), (sx * W / 2, sy * D / 2, H), angle_iron(0.042, 0.004), {(1, 1): pi, (1, -1): pi * 1.5, (-1, 1): pi / 2, (-1, -1): 0}[(sx, sy)], "MAT_RvPaintOlive")
        pipe([(sx * (W / 2 + 0.006), -D / 2, 0.30), (sx * (W / 2 + 0.006), D / 2, 1.75)], 0.007, IRON, 0, 6, 1)
    zs = (0.16, 0.62, 1.08, 1.52)
    for k, z in enumerate(zs):
        for i in range(2):
            plank((-W / 2 - 0.02, -D / 4 + D / 2 * i, z), (W / 2 + 0.02, -D / 4 + D / 2 * i, z), D / 2 + 0.010 - 0.016, 0.024, (0, 0, 1), k * 3 + i, (GREY, PINE)[k % 2], 0.008)
        for s in (-1, 1):
            bx((W - 0.004, 0.018, 0.030), (0, s * (D / 2 - 0.004), z - 0.029), "MAT_RvPaintOlive")
    a, b, c, d = (z + 0.0125 for z in zs)
    jerrycan((-0.42, 0.0, a), pi / 2 + 0.1)
    jerrycan((-0.22, 0.01, a), pi / 2 - 0.06, "MAT_FnPaintRed")
    for i in range(2):
        with group((0.06, 0.06, a), (0, 0, 0)):
            pass
    crate((0.27, 0.0, a), 0.50, 0.33, 0.24, 0.03, PINE, True, 2)
    for i in range(6):
        with group((0.11 + 0.065 * i, 0.0, a + 0.04), (0.1 * (i % 3 - 1), 0.05 * (i % 2), 0.0)):
            bottle(0, 0.08 * (-1) ** i, 0, 0.030, 0.27, ("MAT_FnGlassGreen", "MAT_FnGlassAmber", "MAT_FnGlassClear")[i % 3], tag=i % 2 == 0)
    rng = random.Random(4)
    labels = ("MAT_FnPaintRed", "MAT_RvPaintYellow", "MAT_FnEnamelGreen", "MAT_FnEnamelBlue", "MAT_FnPaper")
    for i in range(5):
        for j in range(2):
            for k in range(2):
                if (i, j, k) in ((4, 0, 1), (2, 0, 1), (3, 1, 1)):
                    continue
                tin_can(-0.50 + 0.092 * i, -0.09 + 0.10 * j, b + 0.1065 * k, 0.041, 0.106, GALV, labels[(i + j * 2 + k) % 5], lid=True)
    carton((0.34, 0.28, 0.22), (0.20, 0.02, b + 0.001), 0.08, seed=2)
    with group((0.485, -0.03, b), (0, 0, 0.3)):
        turn([(0, 0), (0.075, 0), (0.078, 0.02), (0.070, 0.13), (0.04, 0.17), (0, 0.18)], BURLAP, segs=14)
        ring(0.043, 0.006, (0, 0, 0.162), ROPE, a=12, b=5)
    # Conserves en pots de vidre.
    for i, m in enumerate(("MAT_RvFlowerRed", "MAT_FnLemon", "MAT_RvLeafOlive", "MAT_RvFruitOrange", "MAT_RvFlowerRed")):
        x, y = -0.48 + 0.108 * i, 0.03 - 0.05 * (i % 2)
        turn([(0, 0), (0.042, 0), (0.044, 0.01), (0.044, 0.105), (0.034, 0.125), (0.034, 0.138), (0, 0.138)], "MAT_FnGlassClear", (x, y, c), segs=16)
        cyl(0.039, 0.088, (x, y, c + 0.050), m, segs=14)
        cyl(0.037, 0.016, (x, y, c + 0.142), BRASS, segs=14)
    cushion((0.40, 0.31, 0.055), (0.31, 0.0, c + 0.029), "MAT_FnBlanket", 0.05, r=0.024, wrinkle=0.006, n=8)
    cushion((0.38, 0.30, 0.050), (0.315, 0.005, c + 0.079), "MAT_RvCanvasOlive", 0.05, r=0.022, wrinkle=0.006, n=8, seed=3)
    cushion((0.39, 0.29, 0.050), (0.30, 0.0, c + 0.126), "MAT_FnCheck", 0.08, r=0.022, wrinkle=0.007, n=8, seed=5)
    with group((-0.36, 0.0, d), (0, 0, 0.15)):
        bx((0.34, 0.20, 0.15), (0, 0, 0.0755), "MAT_FnEnamel", r=0.012)
        bx((0.346, 0.206, 0.012), (0, 0, 0.112), GALV)
        for w, h in ((0.075, 0.022), (0.022, 0.075)):
            bx((w, 0.003, h), (0, -0.1012 - 0.0006 * (w > h), 0.058), "MAT_FnPaintRed", r=0)
        pipe([(-0.04, -0.02, 0.150), (-0.04, -0.02, 0.180), (0.04, -0.02, 0.180), (0.04, -0.02, 0.150)], 0.005, IRON, 0.015, 6, 2)
    for i, (x, y) in enumerate(((-0.04, 0.05), (0.05, -0.04), (0.05, 0.09))):
        candle(x, y, d, 0.022, 0.13 + 0.03 * i, False, seed=i)
    with group((0.34, 0.02, d), (0, 0, -0.2)):
        turn([(0, 0), (0.115, 0), (0.12, 0.008), (0.12, 0.05), (0, 0.05)], ROPE, segs=22)
        for i in range(4):
            ring(0.100 - 0.006 * i, 0.015, (0.004 * i, 0, 0.020 + 0.026 * i), ROPE, (0.03 * (-1) ** i, 0, 0), 20, 6)


def ammo_workshop():
    """Taller de munició: premsa de recàrrega, balança, motlles i caixes de beines."""
    table(1.35, 0.62, 0.84, 9, PLY, GREY, 3, GREY)
    Z = 0.8395
    # Premsa.
    with group((-0.44, -0.16, Z)):
        bx((0.12, 0.15, 0.018), (0, 0.0, 0.009), "MAT_FnVise", r=0.005)
        for s in (-1, 1):
            pipe([(s * 0.045, 0.03, 0.01), (s * 0.045, 0.03, 0.30)], 0.013, "MAT_FnVise", 0, 9, 1)
        bx((0.13, 0.075, 0.045), (0, 0.02, 0.31), "MAT_FnVise", r=0.012)
        cyl(0.022, 0.070, (0, 0.015, 0.3265), STEEL, segs=14)
        cyl(0.029, 0.014, (0, 0.015, 0.352), CHROME, segs=6)
        cyl(0.017, 0.17, (0, 0.015, 0.10), CHROME, segs=14)
        cyl(0.030, 0.014, (0, 0.015, 0.192), STEEL, segs=14)
        cyl(0.0065, 0.045, (0, 0.015, 0.221), BRASS, segs=10)
        pipe([(0.03, -0.01, 0.06), (0.08, -0.03, 0.05), (0.14, -0.17, 0.24)], 0.009, STEEL, 0.03, 8, 3)
        ball(0.022, (0.145, -0.178, 0.253), "MAT_FnPaintRed", segs=12)
        turn([(0.008, 0), (0.05, 0.05), (0.052, 0.11), (0.048, 0.11), (0.046, 0.052), (0, 0.01)], "MAT_RvPlasticOrange", (0.0, 0.10, 0.355), segs=16)
        pipe([(0, 0.10, 0.365), (0, 0.06, 0.34)], 0.010, STEEL, 0, 8, 1)
    # Safata amb bales, caixes i pots de pólvora.
    with group((0.02, -0.12, Z), (0, 0, 0.05)):
        bx((0.26, 0.17, 0.022), (0, 0, 0.011), "MAT_FnWalnut")
        for i in range(8):
            for j in range(5):
                if (i * 3 + j) % 11 == 5:
                    continue
                x, y = -0.107 + 0.0305 * i, -0.062 + 0.031 * j
                cyl(0.0062, 0.040, (x, y, 0.041), BRASS, segs=7)
                if i > 2:
                    turn([(0.0058, 0), (0.004, 0.012), (0, 0.019)], "MAT_FnCopper", (x, y, 0.061), segs=7)
    for i, (x, m) in enumerate(((0.24, "MAT_FnPaintRed"), (0.36, "MAT_RvPaintOlive"))):
        turn([(0, 0), (0.048, 0), (0.050, 0.006), (0.050, 0.13), (0.044, 0.138), (0.030, 0.140), (0.030, 0.158), (0, 0.158)], m, (x, 0.14, Z), segs=20)
        cyl(0.0512, 0.055, (x, 0.14, Z + 0.070), "MAT_FnPaper", segs=20)
    with group((0.34, -0.12, Z), (0, 0, -0.15)):
        turn([(0, 0), (0.05, 0), (0.052, 0.01), (0.018, 0.02), (0.008, 0.03), (0.007, 0.13), (0, 0.135)], IRON, segs=16)
        pipe([(-0.09, 0, 0.120), (0.09, 0, 0.128)], 0.0035, BRASS, 0, 6, 1)
        for s in (-1, 1):
            for q in (-1, 1):
                pipe([(s * 0.088, 0, 0.124 + s * 0.004), (s * 0.088 + q * 0.026, 0, 0.055 + s * 0.004)], 0.001, IRON, 0, 3, 1)
            turn([(0, 0), (0.024, 0.002), (0.033, 0.010), (0.031, 0.011), (0, 0.004)], BRASS, (s * 0.088, 0, 0.045 + s * 0.004), segs=16)
    for k, (x, y, r) in enumerate(((0.53, 0.10, 0.1), (0.535, -0.13, -0.12))):
        with group((x, y, Z), (0, 0, r)):
            bx((0.20, 0.13, 0.12), (0, 0, 0.06), "MAT_RvPaintOlive", r=0.005)
            bx((0.206, 0.136, 0.018), (0, 0, 0.125), "MAT_RvPaintOlive")
            pipe([(-0.04, 0, 0.13), (-0.04, 0, 0.155), (0.04, 0, 0.155), (0.04, 0, 0.13)], 0.005, IRON, 0.012, 6, 2)
            bx((0.12, 0.002, 0.035), (0, -0.0665, 0.055), "MAT_RvPaintYellow", r=0)
    # Fornet de plom i lingots; plafó amb eines.
    with group((-0.18, 0.13, Z)):
        turn([(0, 0), (0.07, 0), (0.072, 0.008), (0.05, 0.02), (0.055, 0.10), (0.062, 0.105), (0.056, 0.11), (0.046, 0.10), (0, 0.06)], "MAT_RvCastIron", segs=20)
        cyl(0.047, 0.004, (0, 0, 0.088), CHROME, segs=18)
        pipe([(0.02, 0.0, 0.085), (0.09, 0.03, 0.18), (0.16, 0.05, 0.20)], 0.005, IRON, 0.03, 6, 2)
    for i in range(5):
        bx((0.085, 0.032, 0.020), (-0.02 + 0.006 * i, 0.10 + 0.038 * (i % 3) - 0.02 * (i > 2), Z + 0.011 + 0.021 * (i // 3)), "MAT_RvLead", (0, 0, 0.05 * i), 0.006)
    for i in range(3):
        plank((-0.64, 0.325, 1.02 + 0.20 * i), (0.65, 0.325, 1.02 + 0.20 * i), 0.194, 0.018, (0, 1, 0), 60 + i, (PLY, PINE)[i % 2], 0.01)
    for s in (-1, 1):
        bar((s * 0.52, 0.353, 0.05), (s * 0.52, 0.353, 1.52), 0.05, 0.034, GREY)
    y = 0.311
    for x, l in ((-0.50, 0.20), (-0.42, 0.24), (-0.34, 0.17)):
        pipe([(x, y - 0.008, 1.42), (x, y - 0.008, 1.42 - l * 0.55)], 0.0045, STEEL, 0, 6, 1)
        turn([(0, 0), (0.010, 0), (0.013, 0.03), (0.011, 0.085), (0, 0.09)], ("MAT_FnPaintRed", "MAT_RvPlasticYellow", "MAT_FnWalnut")[int(-x * 10) % 3], (x, y - 0.010, 1.42), segs=10)
    with group((-0.12, y - 0.016, 1.30), (0, 0.15, 0)):
        for s in (-1, 1):
            pipe([(s * 0.022, 0, -0.11), (s * 0.026, 0, -0.03), (0, 0, 0.02), (-s * 0.012, 0, 0.065)], 0.0065, "MAT_FnPaintRed", 0.03, 7, 3)
        cyl(0.011, 0.014, (0, 0, 0.015), STEEL, (pi / 2, 0, 0), 10)
    with group((0.18, y - 0.004, 1.32)):
        bx((0.24, 0.002, 0.30), (0, -0.0055, 0), "MAT_FnPaperOld", (0, 0.03, 0), 0)
        for i in range(8):
            bx((0.18 - 0.03 * (i % 3), 0.001, 0.005), (-0.01 * (i % 3), -0.0074, 0.11 - 0.028 * i), "MAT_FnInk", (0, 0.03, 0), 0)
    crate((-0.28, 0.02, 0.232), 0.46, 0.34, 0.20, 0.04, PINE, True, 4, 2)
    heap(0.20, 0.14, 0.05, (-0.28, 0.02, 0.36), BRASS, 7, 16, 4, 0.4)
    rng = random.Random(6)
    for i in range(24):
        x, yy = -0.28 + rng.uniform(-0.16, 0.16), 0.02 + rng.uniform(-0.10, 0.10)
        cyl(0.007, 0.05, (x, yy, 0.412 + rng.uniform(-0.004, 0.008)), BRASS, (pi / 2 + rng.uniform(-0.3, 0.3), 0, rng.uniform(0, 3)), 6)
    for i in range(2):
        with group((0.24 + 0.25 * i, 0.02, 0.2315), (0, 0, 0.06 - 0.12 * i)):
            bx((0.21, 0.30, 0.19), (0, 0, 0.095), "MAT_RvPaintOlive", r=0.006)
            bx((0.216, 0.306, 0.020), (0, 0, 0.196), "MAT_RvPaintOlive")
            bx((0.12, 0.002, 0.05), (0, -0.1515, 0.095), "MAT_RvPaintYellow", r=0)


def repair_bench():
    """Banc de reparació amb cargol de banc, plafó d'eines, ràdio oberta i llum."""
    table(1.55, 0.66, 0.86, 14, PINE, GREY, 4, PLY)
    Z = 0.8595
    _bench_vise(-0.58, -0.19, Z)
    for i in range(4):
        plank((-0.74, 0.335, 0.97 + 0.18 * i), (0.74, 0.335, 0.97 + 0.18 * i), 0.176, 0.018, (0, 1, 0), 70 + i, (GREY, PLY)[i % 2], 0.01)
    for s in (-1, 1):
        bar((s * 0.62, 0.362, 0.05), (s * 0.62, 0.362, 1.62), 0.05, 0.034, PINE)
    y = 0.318
    # Claus fixes de gran a petita.
    for i in range(6):
        l = 0.25 - 0.026 * i
        x = -0.64 + 0.075 * i
        pipe([(x, y, 1.52), (x, y, 1.52 - l)], 0.0062, CHROME, 0, 6, 1)
        for z, r in ((1.525, 0.016), (1.515 - l, 0.013)):
            ring(r * 0.8, r * 0.36, (x, y, z), CHROME, (pi / 2, 0, 0), 12, 5)
        bolt((x, y + 0.002, 1.546), 0.004, h=0.03)
    # Serra, martell i mordasses.
    with group((0.10, y - 0.003, 1.42), (0, 0.10, 0)):
        add(L.prism_xz([(-0.20, -0.045), (0.16, -0.075), (0.16, 0.045), (-0.20, 0.0)], 0.002, 0, STEEL))
        add(L.prism_xz([(0.13, -0.085), (0.22, -0.075), (0.245, 0.0), (0.225, 0.06), (0.14, 0.055), (0.165, 0.02), (0.195, 0.0), (0.185, -0.04), (0.15, -0.045)], 0.022, 0, "MAT_FnWalnut", 0.004))
    with group((0.46, y - 0.014, 1.40)):
        pipe([(0, 0, 0.08), (0, 0, -0.22)], 0.011, "MAT_FnOak", 0, 9, 1, 0.014)
        turn([(0, -0.05), (0.016, -0.05), (0.018, -0.035), (0.013, -0.02), (0.014, 0.02), (0.008, 0.055), (0, 0.06)], IRON, (0, 0, 0.09), (0, pi / 2, 0), 12)
    with group((0.62, y - 0.012, 1.34), (0, -0.1, 0)):
        for s in (-1, 1):
            pipe([(s * 0.020, 0, -0.13), (s * 0.026, 0, -0.03), (0, 0, 0.02), (-s * 0.012, 0, 0.065)], 0.007, "MAT_FnEnamelBlue", 0.03, 7, 3)
    ring(0.085, 0.011, (-0.05, y - 0.012, 1.12), RUBBER, (pi / 2, 0, 0), 22, 6)
    ring(0.080, 0.010, (-0.045, y - 0.028, 1.12), RUBBER, (pi / 2, 0, 0.05), 22, 6)
    # Prestatget amb pots de cargols.
    bx((0.52, 0.11, 0.018), (0.42, y - 0.052, 1.055), PINE)
    for i in range(5):
        x = 0.21 + 0.105 * i
        turn([(0, 0), (0.034, 0), (0.036, 0.008), (0.036, 0.065), (0, 0.065)], "MAT_FnGlassClear", (x, y - 0.052, 1.0645), segs=14)
        cyl(0.031, 0.035, (x, y - 0.052, 1.086), (IRON, BRASS, RUST, STEEL, IRON)[i], segs=12)
        cyl(0.036, 0.014, (x, y - 0.052, 1.136), ("MAT_FnPaintRed", GALV)[i % 2], segs=14)
    # Ràdio desmuntada, soldador i llum articulat.
    with group((0.05, -0.02, Z), (0, 0, 0.18)):
        for q, s_ in (((0.0, 0.085, 0.09), (0.36, 0.012, 0.18)), ((-0.174, 0, 0.09), (0.012, 0.182, 0.18)), ((0.174, 0, 0.09), (0.012, 0.182, 0.18)), ((0, 0, 0.007), (0.335, 0.160, 0.012)), ((0, 0, 0.184), (0.366, 0.186, 0.012))):
            bx(s_, q, "MAT_FnWalnut")
        bx((0.30, 0.13, 0.03), (0, 0.005, 0.030), GALV)
        for i in range(3):
            turn([(0, 0), (0.016, 0), (0.018, 0.05), (0.008, 0.07), (0, 0.072)], "MAT_FnGlassClear", (-0.09 + 0.055 * i, 0.02, 0.045), segs=12)
            cyl(0.008, 0.035, (-0.09 + 0.055 * i, 0.02, 0.07), IRON, segs=7)
        turn([(0, 0), (0.028, 0), (0.055, 0.028), (0.058, 0.030), (0.058, 0.034), (0, 0.020)], "MAT_FnPaperOld", (0.095, 0.03, 0.10), (pi / 2, 0, 0), 18)
        pipe([(0.02, -0.05, 0.045), (0.0, -0.11, 0.05), (-0.09, -0.16, 0.006), (-0.02, -0.21, 0.006)], 0.003, "MAT_FnPaintRed", 0.05, 5, 3)
        pipe([(0.05, -0.05, 0.045), (0.06, -0.12, 0.04), (0.12, -0.17, 0.006)], 0.003, "MAT_RvPlasticYellow", 0.05, 5, 3)
    with group((0.36, -0.20, Z), (0, 0, 0.5)):
        pts = [(0.022 * cos(tau * i / 8), -0.05 + 0.014 * i / 3.0, 0.028 + 0.022 * sin(tau * i / 8)) for i in range(25)]
        pipe(pts, 0.0022, IRON, 0, 4, 1)
        turn([(0, 0), (0.012, 0), (0.014, 0.03), (0.011, 0.10), (0.006, 0.11), (0.006, 0.17), (0.003, 0.20), (0, 0.202)], "MAT_FnWalnut", (0, -0.17, 0.030), (-pi / 2, 0, 0), 12)
        bx((0.07, 0.13, 0.005), (0, 0.0, 0.0028), IRON)
    with group((0.62, 0.20, Z), (0, 0, 0.35)):
        turn([(0, 0), (0.085, 0), (0.088, 0.012), (0.03, 0.028), (0, 0.03)], "MAT_FnEnamelGreen", segs=22)
        p = [(0, 0, 0.03), (0.0, 0.10, 0.30), (0.0, -0.16, 0.52)]
        for a, b in zip(p, p[1:]):
            for s in (-1, 1):
                pipe([(s * 0.014, a[1], a[2]), (s * 0.014, b[1], b[2])], 0.005, "MAT_FnEnamelGreen", 0, 6, 1)
        for q in p[1:]:
            cyl(0.014, 0.045, q, CHROME, (0, pi / 2, 0), 10)
        with group(p[2], (0.5, 0, 0)):
            turn([(0.020, 0.03), (0.030, 0.0), (0.085, -0.09), (0.090, -0.095), (0.082, -0.09), (0.026, -0.004), (0, 0.015)], "MAT_FnEnamelGreen", segs=22)
            turn([(0, -0.075), (0.020, -0.06), (0.024, -0.04), (0.012, -0.005), (0, 0)], "MAT_RvBulbWarm", segs=12)
    # A baix: caixa d'eines i pneumàtic.
    with group((-0.38, 0.0, 0.2315), (0, 0, 0.06)):
        bx((0.44, 0.21, 0.15), (0, 0, 0.075), "MAT_FnPaintRed", r=0.006)
        add(L.prism_xz([(-0.105, 0.15), (0.105, 0.15), (0.05, 0.20), (-0.05, 0.20)], 0.436, 0, "MAT_FnPaintRed", 0.004, (0, 0, 0.002), (0, 0, pi / 2)))
        pipe([(-0.10, 0, 0.195), (-0.10, 0, 0.235), (0.10, 0, 0.235), (0.10, 0, 0.195)], 0.008, CHROME, 0.02, 7, 2)
        for x in (-0.13, 0.13):
            bx((0.035, 0.012, 0.05), (x, -0.108, 0.135), CHROME)
    camp.tyre((0.40, 0.0, 0.306), (0.02, 0, 0), 0.72, 18, True)


# Materials gairebé iguals que cada peça comparteix, per no passar de disset.
SHELF_SAME = {"MAT_FnEnamelGreen": "MAT_RvPaintOlive", "MAT_RvLeafOlive": "MAT_RvCanvasOlive", "MAT_RvFlowerRed": "MAT_FnPaintRed", "MAT_FnLemon": "MAT_RvFruitOrange",
              "MAT_RvPaintYellow": "MAT_RvFruitOrange", "MAT_FnInk": IRON, SHADOW: IRON, "MAT_FnBakelite": IRON, "MAT_FnTape": "MAT_FnPaper", "MAT_FnEnamel": "MAT_FnPaper",
              "MAT_RvWax": "MAT_FnPaper", ROPE: BURLAP, "MAT_FnCheck": "MAT_FnEnamelBlue", "MAT_FnGlassAmber": "MAT_FnGlassGreen"}
AMMO_SAME = {CHROME: STEEL, "MAT_RvPlasticOrange": "MAT_FnPaintRed", "MAT_RvPlasticYellow": "MAT_RvPaintYellow", "MAT_FnPaperOld": "MAT_FnPaper", "MAT_FnInk": IRON, "MAT_RvCastIron": IRON}
REPAIR_SAME = {STEEL: CHROME, "MAT_FnOak": "MAT_FnWalnut", GALV: CHROME, "MAT_RvPlasticYellow": BRASS, "MAT_FnEnamelBlue": "MAT_FnVise"}


ASSETS = {
    "RV_SurvivorShelf": (asset(survivor_shelf, same=SHELF_SAME), "Estanteria de provisions de supervivent", "terra", ["refugi", "magatzem", "casa", "búnker"]),
    "RV_AmmoWorkshop": (asset(ammo_workshop, same=AMMO_SAME), "Taller de recàrrega de munició", "terra", ["refugi", "taller", "militar", "búnker"]),
    "RV_RepairBench": (asset(repair_bench, same=REPAIR_SAME), "Banc de reparació amb eines i cargol de banc", "terra", ["refugi", "taller", "garatge"]),
}
