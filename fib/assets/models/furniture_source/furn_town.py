"""Mobles i equipament de l'ajuntament d'El Raso (`ajuntament_brutalist/AH_*`)."""
import random
from math import cos, pi, sin, tau

import mansion_builder_lib as L
from furn_church import moulding, panel, scroll, table
from furn_home import carcass, leg
from furn_home_small import clock as home_clock
from furn_home_small import frame
from furn_lib import (add, ball, bar, book, books, bottle, box, cup, cushion, cyl, group, knob, label, picture, pipe, pull, ring, sheet, turn)
from furn_ward import crt, filing_cabinet
from pilot_car import loft

W, O, B, I = "MAT_FnWalnut", "MAT_FnOak", "MAT_FnBrass", "MAT_FnIron"
PAPER, INK, LEATHER, FELT = "MAT_FnPaper", "MAT_FnInk", "MAT_FnLeather", "MAT_FnFeltGreen"


def papers(x, y, z, n=6, seed=0, spread=0.05, mat=PAPER):
    rng = random.Random(seed)
    for i in range(n):
        box((0.21, 0.297, 0.0018), (x + rng.uniform(-spread, spread), y + rng.uniform(-spread, spread), z + 0.0014 + 0.0022 * i), mat, 0.0, (0, 0, rng.uniform(-0.4, 0.4)))


def folders(x, y, z, n=4, seed=1):
    rng = random.Random(seed)
    for i in range(n):
        box((0.25, 0.33, 0.014), (x + rng.uniform(-0.012, 0.012), y, z + 0.008 + 0.0155 * i), ("MAT_FnFolder", "MAT_FnCard", "MAT_FnBookBlue")[(i + seed) % 3], 0.002, (0, 0, rng.uniform(-0.12, 0.12)))


def phone(x, y, z, a=0.0):
    with group((x, y, z), (0, 0, a)):
        o = loft([[(sx * w, sy * d - 0.01, h) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for w, d, h in ((0.095, 0.10, 0.0), (0.095, 0.10, 0.02), (0.060, 0.050, 0.085), (0.05, 0.04, 0.09))], "Telefon", "MAT_FnBakelite")
        L._shade(o, 40.0)
        add(o)
        with group((0, -0.052, 0.050), (0.93, 0, 0)):
            cyl(0.048, 0.008, (0, 0, 0.004), "MAT_FnPaper", segs=24)
            for k in range(10):
                t = tau * k / 12 + 0.6
                cyl(0.0075, 0.004, (cos(t) * 0.035, sin(t) * 0.035, 0.0095), "MAT_FnBakelite", segs=8)
            cyl(0.018, 0.012, (0, 0, 0.005), "MAT_FnBakelite", segs=14)
        pipe([(-0.112, 0.03, 0.098), (-0.09, 0.03, 0.122), (0.09, 0.03, 0.122), (0.112, 0.03, 0.098)], 0.013, "MAT_FnBakelite", 0.035, 10)
        for s in (-1, 1):
            cyl(0.026, 0.028, (s * 0.112, 0.03, 0.095), "MAT_FnBakelite", segs=16, bevel=0.005)


def desk_drawers(x, y, w, h, z0, n, face_mat=W, depth=0.5):
    """Bloc de calaixos cap a -Y."""
    box((w, depth, h), (x, y + depth / 2, z0 + h / 2), face_mat, 0.004)
    dh = (h - 0.03) / n
    for i in range(n):
        z = z0 + 0.015 + dh * (i + 0.5)
        box((w - 0.03, 0.016, dh - 0.012), (x, y - 0.006, z), face_mat, 0.005)
        pull(x, y - 0.014, z, 0.09, B, out=0.022)


def bench():
    for s in (-1, 1):
        o = loft([[(s * 1.17 + dx, y, z) for y, z in ((-0.25, 0), (-0.19, 0), (-0.17, 0.36), (0.16, 0.34), (0.19, 0.0), (0.25, 0.0), (0.24, 0.40), (0.31, 0.88), (0.27, 0.90), (0.19, 0.48), (-0.18, 0.45), (-0.20, 0.60), (0.12, 0.64), (0.12, 0.675), (-0.27, 0.645), (-0.25, 0.42))]
                  for dx in (-0.028, 0.028)], "Costat", W)
        L._shade(o, 30.0)
        add(o)
    for i in range(6):
        box((2.32, 0.066, 0.022), (0, -0.215 + 0.076 * i, 0.462 - 0.012 * (i > 1)), W, 0.007)
    with group((0, 0.215, 0.50), (-0.17, 0, 0)):
        for i in range(5):
            box((2.32, 0.020, 0.062), (0, 0, 0.055 + 0.078 * i), W, 0.007)
        box((2.32, 0.030, 0.05), (0, 0, 0.43), W, 0.012)
    box((2.30, 0.03, 0.06), (0, 0.0, 0.33), W, 0.005)
    for s in (-1, 1):
        for y, z in ((-0.21, 0.10), (0.21, 0.10)):
            cyl(0.012, 0.004, (s * 1.20, y, z), B, (0, pi / 2, 0), 10)


def waste():
    n = 22
    turn([(0, 0), (0.17, 0), (0.175, 0.02), (0.165, 0.02)], I, segs=28)
    for z, r in ((0.02, 0.172), (0.22, 0.190), (0.42, 0.210), (0.625, 0.232)):
        ring(r, 0.007 if z < 0.6 else 0.012, (0, 0, z), I, a=30, b=6)
    for k in range(n):
        a = tau * k / n
        pipe([(cos(a) * 0.172, sin(a) * 0.172, 0.015), (cos(a) * 0.232, sin(a) * 0.232, 0.625)], 0.0045, I, segs=5)
    rng = random.Random(4)
    for k in range(9):
        a, r = rng.random() * tau, rng.uniform(0, 0.11)
        o = L.sphere(0.065, (cos(a) * r, sin(a) * r, 0.07 + 0.052 * k), mat_name=PAPER, segments=9, rings=6)
        for v in o.data.vertices:
            v.co *= rng.uniform(0.72, 1.1)
        L._shade(o, 10.0)
        add(o)


def bookcase():
    """Llibreria amb armaris a baix, cornisa i tres lleixes de llibres."""
    w, d = 2.32, 0.38
    box((w + 0.02, d + 0.02, 0.10), (0, 0, 0.05), W, 0.008)
    box((w, d, 0.62), (0, 0, 0.41), W, 0.005)
    for i in range(4):
        x = (i - 1.5) * 0.565
        panel(x, -d / 2, 0.41, 0.54, 0.56, W, 0.065)
        knob(x + (0.215 if i % 2 == 0 else -0.215), -d / 2 - 0.018, 0.46, 0.013, B)
    box((w + 0.05, d + 0.04, 0.03), (0, 0, 0.735), W, 0.010)
    for x in (-w / 2 + 0.018, 0, w / 2 - 0.018):
        box((0.036, d - 0.06, 1.46), (x, 0.02, 1.48), W, 0.004)
        box((0.055, 0.014, 1.46), (x, -0.155, 1.48), W, 0.004)
    box((w, 0.012, 1.46), (0, d / 2 - 0.02, 1.48), W, 0.0)
    for z in (1.22, 1.70):
        box((w - 0.04, d - 0.07, 0.026), (0, 0.02, z), W, 0.004)
    moulding(w, d - 0.04, 2.20, [(-0.02, 0), (0.0, 0.0), (0.01, 0.03), (0.04, 0.09), (0.045, 0.12), (0.045, 0.145), (-0.02, 0.15)], W, 0.0)
    seed = 20
    for z in (0.75, 1.233, 1.713):
        for a, b in ((-1.12, -0.03), (0.03, 1.12)):
            cut = (0.0, 0.26, 0.42)[seed % 3]
            books(a + (cut if seed % 2 else 0), b - (0 if seed % 2 else cut), -0.045, z, 0.21, seed)
            if cut:
                x = a + cut / 2 if seed % 2 else b - cut / 2
                if seed % 4 < 2:
                    for k in range(3):
                        box((0.17, 0.23, 0.032), (x, -0.02, z + 0.017 + 0.033 * k), ("MAT_FnBookGreen", "MAT_FnBookTan", "MAT_FnBookRed")[k], 0.003, (0, 0, 0.1 * k))
                else:
                    turn([(0, 0), (0.04, 0), (0.06, 0.05), (0.05, 0.13), (0.03, 0.17), (0.036, 0.19), (0, 0.17)], "MAT_FnGlaze", (x, -0.02, z), segs=16)
            seed += 1


def computer():
    crt(0.42, 0.36, 0.40, (0, -0.13, 0.275), trace=False)
    box((0.36, 0.34, 0.075), (0, 0.06, 0.0385), "MAT_FnPlastic", 0.008)
    box((0.12, 0.005, 0.010), (0.08, -0.112, 0.045), "MAT_FnShadow", 0.0)
    for i in range(9):
        box((0.30, 0.0025, 0.007), (0, -0.142, 0.36 - 0.022 * i), "MAT_FnTrace", 0.0) if i in (0, 1, 3, 4, 6) else None
    with group((-0.05, -0.27, 0.0), (0.06, 0, 0)):
        box((0.46, 0.17, 0.026), (0, 0, 0.018), "MAT_FnPlastic", 0.008)
        for r in range(4):
            for c in range(13):
                box((0.027, 0.027, 0.012), (-0.195 + 0.0325 * c, -0.052 + 0.034 * r, 0.036), "MAT_FnPaper" if (r + c) % 9 else "MAT_FnGrey", 0.003, segs=1)
    papers(0.29, -0.18, 0.0, 5, 2, 0.012)


def chair():
    for s in (-1, 1):
        o = loft([[(s * 0.215 + dx, y, z) for y, z in ((0.255, 0), (0.215, 0), (0.185, 0.42), (0.200, 0.62), (0.235, 0.87), (0.262, 0.87), (0.232, 0.62), (0.222, 0.42))] for dx in (-0.017, 0.017)], "Pota", W)
        L._shade(o, 35.0)
        add(o)
        turn([(0, 0), (0.015, 0), (0.020, 0.03), (0.024, 0.30), (0.022, 0.43), (0, 0.43)], W, (s * 0.215, -0.20, 0), segs=12)
        box((0.022, 0.40, 0.055), (s * 0.215, 0.0, 0.40), W, 0.004)
        pipe([(s * 0.215, -0.19, 0.17), (s * 0.215, 0.215, 0.17)], 0.010, W, segs=8)
    for y in (-0.20, 0.20):
        box((0.41, 0.022, 0.055), (0, y, 0.40), W, 0.004)
    pipe([(-0.21, 0.0, 0.17), (0.21, 0.0, 0.17)], 0.010, W, segs=8)
    cushion((0.47, 0.44, 0.075), (0, -0.01, 0.452), LEATHER, 0.35, r=0.03, wrinkle=0.002, n=10)
    o = loft([[(x, 0.218 + 0.03 * (1 - (x / 0.235) ** 2) + (z - 0.60) * 0.12 + dy, z + 0.018 * (1 - (x / 0.235) ** 2)) for x, z in ((-0.235, 0.74), (-0.08, 0.735), (0.08, 0.735), (0.235, 0.74), (0.235, 0.85), (0.08, 0.862), (-0.08, 0.862), (-0.235, 0.85))] for dy in (-0.012, 0.012)], "Copet", W)
    L._shade(o, 40.0)
    add(o)
    for x in (-0.10, 0.0, 0.10):
        pipe([(x, 0.205, 0.43), (x * 1.05, 0.240, 0.60), (x * 1.05, 0.258, 0.76)], 0.009, W, 0.1, 7)


def emblem():
    """Escut de la vila tallat i policromat: torre, ones i corona mural."""
    R, G, A = "MAT_FnRobeRed", "MAT_FnGilt", "MAT_FnRobeBlue"
    turn([(0, 0), (1.06, 0), (1.08, 0.02), (1.06, 0.045), (0.99, 0.05), (0.96, 0.03), (0, 0.03)], W, (0, 0, 0), (pi / 2, 0, 0), 56)
    for k in range(40):
        a = tau * k / 40
        ball(0.018, (cos(a) * 1.02, -0.05, sin(a) * 1.02), G, (1, 0.7, 1), 8)

    def shield(k, y0, y1, mat, x0=-1.0, x1=1.0, z0=-1.0, z1=1.0):
        pts = [(-0.52, 0.50), (0.52, 0.50), (0.52, -0.10)] + [(0.52 * cos(t), -0.10 - 0.62 * sin(t)) for t in [pi / 2 * i / 7 for i in range(1, 7)]] + [(0, -0.72)] + [(-0.52 * sin(t), -0.10 - 0.62 * cos(t)) for t in [pi / 2 * i / 7 for i in range(1, 7)]] + [(-0.52, -0.10)]
        pts = [(min(max(x, x0), x1) * k, min(max(z, z0), z1) * k) for x, z in pts]
        o = loft([[(x, y, z) for x, z in pts] for y in (y0, y1)], "Escut", mat)
        L._shade(o, 30.0)
        add(o)
    shield(1.09, -0.02, -0.066, G)
    shield(1.0, -0.03, -0.074, R, z0=-0.05)
    shield(0.995, -0.03, -0.073, A, z1=-0.05)
    for r in range(3):
        z, hw = -0.20 - 0.16 * r, (0.44, 0.40, 0.26)[r]
        pipe([(-hw + 2 * hw * i / 12, -0.080, z + 0.028 * sin(i * pi / 1.5)) for i in range(13)], 0.014, "MAT_FnGesso", 0.03, 7, 2)
    for x, w, z0, z1 in ((0, 0.24, -0.02, 0.36), (-0.21, 0.13, -0.02, 0.22), (0.21, 0.13, -0.02, 0.22)):
        box((w, 0.03, z1 - z0), (x, -0.085, (z0 + z1) / 2), G, 0.006)
        for i in range(3):
            box((w * 0.24, 0.034, 0.04), (x + (i - 1) * w * 0.38, -0.086, z1 + 0.018), G, 0.004)
    box((0.08, 0.012, 0.15), (0, -0.101, 0.06), INK, 0.004)
    for x in (-0.21, 0.21):
        box((0.035, 0.012, 0.07), (x, -0.101, 0.10), INK, 0.003)
    # Corona mural i llorers
    box((0.92, 0.05, 0.09), (0, -0.06, 0.61), G, 0.012)
    for i in range(5):
        x = -0.36 + 0.18 * i
        box((0.13, 0.046, 0.13), (x, -0.058, 0.71), G, 0.008)
        for s in (-1, 1):
            box((0.035, 0.05, 0.035), (x + s * 0.045, -0.058, 0.785), G, 0.004)
        ball(0.018, (x, -0.090, 0.61), R, (1, 0.7, 1), 8)
    for s in (-1, 1):
        stem = [(s * 0.10, -0.055, -0.88), (s * 0.45, -0.055, -0.76), (s * 0.74, -0.055, -0.40), (s * 0.80, -0.055, 0.05), (s * 0.70, -0.055, 0.42)]
        pipe(stem, 0.012, G, 0.2, 6, 6)
        for i in range(17):
            t = i / 16 * (len(stem) - 1)
            k = min(int(t), len(stem) - 2)
            x, z = (stem[k][q] + (stem[k + 1][q] - stem[k][q]) * (t - k) for q in (0, 2))
            for q in (-1, 1):
                with group((x, -0.06, z), (0, -s * (0.3 + 1.2 * i / 16) + q * 0.75, 0)):
                    ball(0.028, (0, 0, 0.055), G, (0.62, 0.35, 2.0), 8)
    cushion((0.80, 0.035, 0.12), (0, -0.075, -0.86), "MAT_FnGesso", 0.1, r=0.012, n=6)


def coffee_table():
    box((1.58, 0.84, 0.035), (0, 0, 0.485), W, 0.010, segs=3)
    box((1.36, 0.62, 0.008), (0, 0, 0.501), "MAT_FnGlassClear", 0.002)
    box((1.44, 0.70, 0.07), (0, 0, 0.435), W, 0.005)
    for sx in (-1, 1):
        for sy in (-1, 1):
            turn([(0, 0), (0.024, 0), (0.030, 0.03), (0.020, 0.06), (0.032, 0.14), (0.024, 0.26), (0.034, 0.36), (0.034, 0.41), (0, 0.41)], W, (sx * 0.66, sy * 0.29, 0), segs=14)
    box((1.24, 0.50, 0.018), (0, 0, 0.13), W, 0.005)
    for k, m in enumerate(("MAT_FnBookTan", "MAT_FnBookBlue")):
        box((0.29, 0.21, 0.022), (-0.36, 0.05, 0.516 + 0.0225 * k), m, 0.003, (0, 0, 0.2 + 0.2 * k))
    turn([(0, 0), (0.06, 0), (0.095, 0.022), (0.098, 0.026), (0.07, 0.012), (0, 0.008)], "MAT_FnGlassAmber", (0.30, -0.08, 0.505), segs=22)
    papers(0.05, 0.10, 0.505, 3, 7, 0.02)


def bankers_lamp(x=0.0, y=0.0, z=0.0):
    """Llum de despatx de llautó amb tulipa verda."""
    with group((x, y, z)):
        turn([(0, 0), (0.085, 0), (0.088, 0.010), (0.070, 0.022), (0.030, 0.030), (0.014, 0.045), (0.010, 0.12), (0.016, 0.15), (0.010, 0.18), (0.010, 0.33), (0, 0.33)], B, segs=26)
        pipe([(0, 0, 0.32), (0, 0, 0.44), (0, 0.045, 0.462)], 0.006, B, 0.05, 8)
        prof = [(-0.080, 0.345), (-0.085, 0.36), (-0.066, 0.41), (-0.030, 0.445), (0.010, 0.452), (0.045, 0.435), (0.066, 0.40), (0.070, 0.375), (0.062, 0.375), (0.058, 0.398), (0.040, 0.427), (0.010, 0.443), (-0.028, 0.436), (-0.060, 0.405), (-0.076, 0.36)]
        o = loft([[(q, py * k, 0.40 + (pz - 0.40) * k) for py, pz in prof] for q, k in ((-0.135, 0.86), (-0.125, 1.0), (0.125, 1.0), (0.135, 0.86))], "Tulipa", "MAT_FnGlassShade")
        L._shade(o, 50.0)
        add(o)
        cyl(0.012, 0.17, (0, -0.005, 0.402), "MAT_FnBulb", (0, pi / 2, 0), 10)
        pipe([(0.03, -0.01, 0.40), (0.03, -0.012, 0.30)], 0.0012, B, segs=5)
        ball(0.006, (0.03, -0.012, 0.296), B, segs=8)


def display_case():
    w, d = 2.16, 0.78
    table_h = 0.80
    box((w + 0.06, d + 0.04, 0.05), (0, 0, table_h), W, 0.012, segs=3)
    box((w - 0.04, d - 0.06, 0.14), (0, 0, table_h - 0.09), W, 0.005)
    for sx in (-1, 1):
        for sy in (-1, 1):
            turn([(0, 0), (0.034, 0), (0.038, 0.04), (0.024, 0.08), (0.040, 0.18), (0.028, 0.34), (0.030, 0.50), (0.040, 0.58), (0.040, 0.64), (0, 0.64)], W, (sx * 0.98, sy * 0.29, 0), segs=16)
            box((0.030, 0.030, 0.94), (sx * (w / 2 - 0.02), sy * (d / 2 - 0.02), 1.29), B, 0.004)
    for z in (0.835, 1.755):
        for sy in (-1, 1):
            box((w, 0.030, 0.022), (0, sy * (d / 2 - 0.02), z), B, 0.004)
        for sx in (-1, 1):
            box((0.030, d - 0.05, 0.0216), (sx * (w / 2 - 0.02), 0, z), B, 0.004)
    box((w + 0.03, d + 0.02, 0.055), (0, 0, 1.80), W, 0.012)
    box((w - 0.058, d - 0.058, 0.010), (0, 0, 0.832), "MAT_FnFeltRed", 0.0)
    for sy in (-1, 1):
        box((w - 0.06, 0.006, 0.90), (0, sy * (d / 2 - 0.02), 1.295), "MAT_FnGlassClear", 0.0)
    for sx in (-1, 1):
        box((0.006, d - 0.06, 0.90), (sx * (w / 2 - 0.02), 0, 1.295), "MAT_FnGlassClear", 0.0)
    # Peces: àmfora, plats, monedes i una maqueta
    turn([(0, 0), (0.05, 0), (0.06, 0.02), (0.045, 0.04), (0.12, 0.16), (0.15, 0.30), (0.12, 0.42), (0.05, 0.50), (0.045, 0.56), (0.075, 0.60), (0.068, 0.60), (0, 0.52)], "MAT_FnTerracotta", (-0.72, 0.03, 0.838), segs=28, smooth=2)
    for s in (-1, 1):
        pipe([(-0.72 + s * 0.05, 0.03, 1.40), (-0.72 + s * 0.15, 0.03, 1.38), (-0.72 + s * 0.13, 0.03, 1.22)], 0.012, "MAT_FnTerracotta", 0.05, 7)
    for x, m, r in ((-0.28, "MAT_FnGlaze", 0.15), (0.10, "MAT_FnPorcelain", 0.17)):
        with group((x, 0.10, 0.84), (-0.30, 0, 0)):
            turn([(0, 0.004), (r * 0.55, 0), (r * 0.95, 0.020), (r, 0.026), (r * 0.94, 0.026), (r * 0.55, 0.010), (0, 0.010)], m, (0, 0, r), (pi / 2, 0, 0), segs=30)
    for k in range(12):
        cyl(0.017, 0.004, (0.0 + 0.055 * (k % 6) - 0.10, -0.20 - 0.06 * (k // 6), 0.840), (B, "MAT_FnIron")[k % 2], segs=12)
    box((0.52, 0.34, 0.03), (0.70, 0.0, 0.853), O, 0.004)
    for x, y, w2, d2, h2 in ((0.60, 0.02, 0.18, 0.14, 0.16), (0.80, 0.05, 0.12, 0.12, 0.30), (0.74, -0.10, 0.20, 0.08, 0.10)):
        box((w2, d2, h2), (x, y, 0.868 + h2 / 2), "MAT_FnPlasterCast", 0.002)
        box((w2 + 0.012, d2 + 0.012, 0.012), (x, y, 0.874 + h2), "MAT_FnTerracotta", 0.003)
    for x in (-0.72, -0.10, 0.70):
        box((0.10, 0.05, 0.004), (x, -0.31, 0.842), PAPER, 0.001)


def drafting_table():
    for s in (-1, 1):
        box((0.07, 0.95, 0.05), (s * 0.95, 0.05, 0.03), W, 0.008)
        box((0.06, 0.07, 0.86), (s * 0.95, 0.10, 0.47), W, 0.006)
        bar((s * 0.95, -0.28, 0.05), (s * 0.95, 0.06, 0.44), 0.05, 0.035, W, 0.005)
        bar((s * 0.99, 0.32, 0.70), (s * 0.99, 0.10, 0.60), 0.03, 0.02, B, 0.003)
        turn([(0, 0), (0.035, 0), (0.035, 0.02), (0, 0.02)], B, (s * 0.99, 0.10, 0.80), (0, s * pi / 2, 0), 16)
    box((1.88, 0.05, 0.10), (0, 0.10, 0.24), W, 0.006)
    box((1.88, 0.045, 0.07), (0, 0.10, 0.80), W, 0.006)
    with group((0, 0.0, 0.93), (0.38, 0, 0)):
        box((2.38, 1.26, 0.035), (0, 0, 0), O, 0.006)
        box((2.372, 0.030, 0.045), (0, -0.622, 0.018), W, 0.006)
        picture(1.30, 0.86, (-0.15, 0.02, 0.0195), "MAT_FnMapPlan", (-pi / 2, 0, 0))
        box((0.80, 0.56, 0.0012), (0.78, 0.18, 0.0185), PAPER, 0.0, (0, 0, -0.12))
        box((2.30, 0.045, 0.010), (0, -0.30, 0.026), W, 0.002)
        for s in (-1, 1):
            box((0.05, 0.20, 0.012), (s * 1.14, -0.30, 0.028), B, 0.002)
        for x, y in ((-0.78, 0.42), (0.47, 0.42), (-0.78, -0.38), (0.47, -0.38)):
            cyl(0.011, 0.004, (x, y, 0.022), B, segs=10)
        sheet(lambda u, v: (0.62 + 0.24 * u, -0.10 + 0.22 * v * (1 - u), 0.030), 2, 2, 0.003, "MAT_FnGlassAmber")
        pipe([(-1.0, -0.56, 0.030), (-0.84, -0.565, 0.030)], 0.004, "MAT_FnMustard", segs=6)
        pipe([(-0.80, -0.555, 0.030), (-0.66, -0.56, 0.030)], 0.004, "MAT_FnRed", segs=6)


def floor_lamp():
    turn([(0, 0), (0.17, 0), (0.175, 0.015), (0.14, 0.03), (0.06, 0.045), (0.025, 0.07), (0.018, 0.12), (0.030, 0.16), (0.014, 0.20), (0.012, 0.85), (0.024, 0.88), (0.012, 0.92), (0.012, 1.62), (0, 1.62)], B, segs=28)
    n = 60
    turn([(0.255, 1.50), (0.257, 1.515), (0.150, 1.93), (0.150, 1.945), (0.145, 1.945), (0.250, 1.50)], "MAT_FnLampShade", segs=n)
    for r, z in ((0.255, 1.505), (0.150, 1.940)):
        ring(r, 0.005, (0, 0, z), B, a=40, b=6)
    for k in range(48):
        a = tau * k / 48
        bar((cos(a) * 0.253, sin(a) * 0.253, 1.50), (cos(a) * 0.253, sin(a) * 0.253, 1.455), 0.006, 0.004, "MAT_FnMustard", 0.0)
    turn([(0, 0), (0.02, 0.01), (0.035, 0.05), (0.02, 0.09), (0, 0.10)], "MAT_FnBulb", (0, 0, 1.64), segs=12)
    turn([(0, 0), (0.012, 0), (0.016, 0.02), (0, 0.04)], B, (0, 0, 1.945), segs=10)
    for k in range(3):
        a = tau * k / 3
        bar((0, 0, 1.94), (cos(a) * 0.15, sin(a) * 0.15, 1.94), 0.005, 0.004, B, 0.0)


def library_table():
    w, d, h = 2.50, 1.36, 0.76
    box((w, d, 0.040), (0, 0, h - 0.02), W, 0.012, segs=3)
    box((w - 0.24, d - 0.24, 0.003), (0, 0, h + 0.001), "MAT_FnLeatherGreen", 0.0)
    box((w - 0.20, d - 0.20, 0.10), (0, 0, h - 0.09), W, 0.005)
    for s in (-1, 1):
        for q in (-1, 1):
            turn([(0, 0), (0.045, 0), (0.055, 0.04), (0.034, 0.09), (0.060, 0.22), (0.052, 0.34), (0.034, 0.46), (0.046, 0.54), (0.050, 0.64), (0, 0.64)], W, (s * 0.98, q * 0.46, 0.0), segs=18)
        box((0.07, 0.95, 0.055), (s * 0.98, 0, 0.13), W, 0.008)
    box((1.92, 0.07, 0.055), (0, 0, 0.13), W, 0.008)
    for x in (-0.62, 0.62):
        bankers_lamp(x, 0.0, h)
    with group((-0.30, -0.38, h + 0.003), (0, 0, 0.15)):
        for s in (-1, 1):
            sheet(lambda u, v, s=s: (s * u * 0.16, (v - 0.5) * 0.24, 0.010 + 0.024 * sin(u * pi * 0.92)), 8, 4, 0.010, PAPER)
        box((0.34, 0.25, 0.005), (0, 0, 0.004), "MAT_FnBookRed", 0.001)
    for k, m in enumerate(("MAT_FnBookGreen", "MAT_FnBookTan", "MAT_FnBookBlue", "MAT_FnBookRed")):
        box((0.26 - 0.01 * k, 0.18, 0.034), (0.72, 0.36, h + 0.020 + 0.0345 * k), m, 0.004, (0, 0, 0.25 * (k % 3) - 0.2))
    papers(0.2, 0.34, h + 0.002, 5, 3, 0.05)


def framed(w, h, mat, m=0.07, d=0.06, fmat=W):
    frame(w, h, m, d, fmat, y=-0.004)
    frame(w - 2 * m + 0.006, h - 2 * m + 0.006, 0.016, d * 0.52, B, y=-0.006)
    picture(w - 2 * m - 0.014, h - 2 * m - 0.014, (0, -0.016, 0), mat)
    box((w - 0.04, 0.010, h - 0.04), (0, -0.006, 0), "MAT_FnPine", 0.0)


def map_board():
    framed(2.0, 1.3, "MAT_FnMapPlan", 0.075, 0.075)


def portrait(mat):
    def build():
        w, h = 1.35, 1.78
        framed(w, h, mat, 0.13, 0.10, "MAT_FnGilt")
        for sx in (-1, 1):
            for sz in (-1, 1):
                for k in range(3):
                    a = k * 0.8
                    ball(0.040, (sx * (w / 2 - 0.05 - 0.055 * sin(a)), -0.088, sz * (h / 2 - 0.05 - 0.055 * cos(a))), "MAT_FnGilt", (1.3, 0.55, 1.3), 10)
                scroll(sx * (w / 2 - 0.17), -0.080, sz * (h / 2 - 0.06), sx, 0.045)
                scroll(sx * (w / 2 - 0.05), -0.080, sz * (h / 2 - 0.22), -sx, 0.045)
        box((0.26, 0.010, 0.05), (0, -0.108, -h / 2 + 0.065), B, 0.003)
    return build


def mayor_chair():
    for i in range(5):
        a = tau * i / 5 + 0.3
        pipe([(0, 0, 0.13), (0.15 * cos(a), 0.15 * sin(a), 0.115), (0.31 * cos(a), 0.31 * sin(a), 0.060)], 0.022, W, 0.05, 8, 3)
        ball(0.026, (0.31 * cos(a), 0.31 * sin(a), 0.027), B, segs=10)
    turn([(0, 0.10), (0.04, 0.10), (0.042, 0.16), (0.022, 0.19), (0.022, 0.40), (0, 0.40)], B, segs=18)
    box((0.56, 0.52, 0.06), (0, 0.0, 0.42), W, 0.012)
    cushion((0.58, 0.55, 0.13), (0, -0.03, 0.505), LEATHER, 0.35, r=0.05, wrinkle=0.005, n=12, piping=LEATHER)
    with group((0, 0.265, 0.86), (pi / 2 - 0.13, 0, 0)):
        cushion((0.58, 0.72, 0.13), (0, 0, 0), LEATHER, 0.30, r=0.05, wrinkle=0.005, n=14, piping=LEATHER)
        for r in range(4):
            for c in range(3 + r % 2):
                ball(0.011, ((c - (2 + r % 2) / 2) * 0.15, -0.22 + r * 0.145, 0.078), B, (1, 1, 0.5), 8)
    for s in (-1, 1):
        o = loft([[(s * 0.315 + dx, y, z) for y, z in ((0.22, 0.42), (0.26, 0.42), (0.27, 0.68), (-0.20, 0.72), (-0.26, 0.70), (-0.25, 0.67), (0.18, 0.645))] for dx in (-0.022, 0.022)], "Brac", W)
        L._shade(o, 40.0)
        add(o)
        bar((s * 0.315, -0.17, 0.68), (s * 0.29, -0.14, 0.43), 0.035, 0.03, W, 0.006)
        cushion((0.075, 0.32, 0.04), (s * 0.315, -0.02, 0.715), LEATHER, 0.2, r=0.016, n=8)


def mayor_desk():
    w, d, h = 2.80, 1.12, 0.80
    box((w, d, 0.045), (0, 0, h - 0.0225), W, 0.014, segs=3)
    box((w - 0.50, d - 0.36, 0.004), (0, 0.02, h + 0.0005), "MAT_FnLeatherGreen", 0.0)
    moulding(w - 0.12, d - 0.10, h - 0.10, [(-0.02, 0), (0.0, 0.0), (0.012, 0.02), (0.035, 0.05), (-0.02, 0.055)], W)
    for s in (-1, 1):
        x = s * 0.98
        box((0.66, d - 0.12, 0.62), (x, 0, 0.40), W, 0.006)
        moulding(0.66, d - 0.12, 0.0, [(0.03, 0), (0.03, 0.07), (0.012, 0.10), (-0.01, 0.10)], W, 0.0, x)
        panel(x, -(d - 0.12) / 2, 0.41, 0.58, 0.54, W, 0.075)
        with group((x, (d - 0.12) / 2, 0), (0, 0, pi)):
            for i in range(3):
                z = 0.21 + 0.185 * i
                box((0.58, 0.018, 0.17), (0, -0.006, z), W, 0.006)
                pull(0, -0.015, z, 0.11, B, out=0.024)
        with group((s * 1.31, 0, 0), (0, 0, s * pi / 2)):
            panel(0, 0, 0.41, 0.86, 0.54, W, 0.075)
    box((1.32, 0.030, 0.62), (0, -0.40, 0.40), W, 0.004)
    panel(0, -0.415, 0.41, 1.24, 0.54, W, 0.075)
    scroll(-0.10, -0.445, 0.42, -1, 0.09, "MAT_FnGilt")
    scroll(0.10, -0.445, 0.42, 1, 0.09, "MAT_FnGilt")
    # Escrivania, carpeta de pell i telèfon
    box((0.62, 0.44, 0.010), (0, 0.24, h + 0.007), LEATHER, 0.004)
    papers(0.0, 0.24, h + 0.012, 3, 9, 0.01)
    box((0.34, 0.15, 0.022), (0, -0.16, h + 0.012), "MAT_FnMarble", 0.006)
    for s in (-1, 1):
        turn([(0, 0), (0.024, 0), (0.026, 0.02), (0.018, 0.035), (0, 0.04)], B, (s * 0.10, -0.16, h + 0.023), segs=16)
    pipe([(0.0, -0.17, h + 0.03), (0.03, -0.10, h + 0.13)], 0.004, "MAT_FnBakelite", segs=7)
    phone(-0.86, 0.10, h, pi + 0.3)
    folders(1.02, 0.05, h, 5, 2)
    folders(0.98, -0.34, h, 2, 5)


def notice_board():
    w, h = 2.4, 1.5
    frame(w, h, 0.075, 0.075, W, y=-0.004)
    box((w - 0.10, 0.022, h - 0.10), (0, -0.018, 0), "MAT_FnCork", 0.0)
    rng = random.Random(7)
    k = 0
    for r in range(2):
        for c in range(6):
            if rng.random() < 0.18:
                continue
            x, z = -0.90 + 0.36 * c + rng.uniform(-0.04, 0.04), 0.31 - 0.62 * r + rng.uniform(-0.07, 0.07)
            m = (PAPER, "MAT_FnPaperOld", PAPER, "MAT_FnFolder", "MAT_FnPaperOld")[k % 5]
            pw, ph, t = rng.choice(((0.21, 0.30), (0.30, 0.42), (0.15, 0.21))) + (rng.uniform(-0.09, 0.09),)
            with group((x, -0.031 - 0.0012 * (k % 6), z), (0, t, 0)):
                sheet(lambda u, v, pw=pw, ph=ph, k=k: ((u - 0.5) * pw, -0.012 * max(0, (0.35 - v)) ** 1.3 * (2 + k % 3) - 0.002, (v - 0.5) * ph), 4, 6, 0.0012, m)
                for q in range(int(ph / 0.034) - 2):
                    zz = ph / 2 - 0.05 - 0.034 * q
                    if zz > -ph * 0.12:
                        box((pw * (0.45 if q == 0 else rng.uniform(0.6, 0.78)), 0.0012, 0.008 if q == 0 else 0.004), (0 if q == 0 else -0.01, -0.0062, zz), INK, 0.0)
                ball(0.008, (0, -0.008, ph / 2 - 0.018), ("MAT_FnRed", B, "MAT_FnBakelite")[k % 3], (1, 0.8, 1), 8)
            k += 1


def office_desk():
    w, d, h = 2.28, 0.96, 0.775
    box((w, d, 0.034), (0, 0, h - 0.017), W, 0.010, segs=3)
    box((w - 0.10, 0.022, 0.52), (0, -d / 2 + 0.09, 0.48), W, 0.004)
    for x in (-0.55, 0.55):
        panel(x, -d / 2 + 0.079, 0.48, 1.02, 0.44, W, 0.06)
    for s in (-1, 1):
        with group((s * 0.84, d / 2 - 0.06, 0), (0, 0, pi)):
            desk_drawers(0, 0, 0.46, 0.57, 0.17, 3, W, 0.72)
        for y in (-0.36, 0.36):
            for q in (-0.19, 0.19):
                turn([(0, 0), (0.016, 0), (0.022, 0.17), (0, 0.17)], W, (s * 0.84 + q, y, 0), segs=12)
    papers(-0.35, 0.12, h, 7, 11, 0.05)
    folders(-0.86, -0.10, h, 3, 4)



def planter():
    """Jardinera de terratzo amb una kèntia."""
    o = loft([[(sx * a, sy * a, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for a, z in ((0.20, 0.0), (0.205, 0.05), (0.265, 0.44), (0.28, 0.45), (0.285, 0.50), (0.25, 0.505), (0.245, 0.45), (0, 0.44))], "Test", "MAT_FnTerrazzo")
    L._shade(o, 25.0)
    add(o)
    box((0.48, 0.48, 0.02), (0, 0, 0.445), "MAT_FnSoil", 0.008)
    rng = random.Random(3)
    from mathutils import Vector
    for i in range(13):
        a = i * 2.4 + rng.uniform(-0.2, 0.2)
        h, r = rng.uniform(0.62, 1.12) * (1 if i < 8 else 0.72), rng.uniform(0.26, 0.40)
        d, side = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))

        def at(t):
            return d * (0.05 + r * t ** 2.1) + Vector((0, 0, 0.45 + h * (1 - (1 - t) ** 1.7) - 0.20 * max(0, t - 0.7)))
        pipe([at(t / 6) for t in range(7)], 0.006, "MAT_FnLeaf", 0.05, 5, 1, 0.002)
        n = 11
        for k in range(n):
            t = 0.42 + 0.56 * k / (n - 1)
            c = at(t)
            l = 0.20 * sin(pi * (0.18 + 0.78 * k / (n - 1))) + 0.05
            for s in (-1, 1):
                tip = c + side * s * l + d * l * 0.55 + Vector((0, 0, -0.35 * l))
                mid = c.lerp(tip, 0.5) + Vector((0, 0, 0.02))
                wv = (tip - c).cross(Vector((0, 0, 1))).normalized() * 0.013
                sheet(lambda u, v, c=c, mid=mid, tip=tip, wv=wv: (c.lerp(mid, v * 2) if v < 0.5 else mid.lerp(tip, v * 2 - 1)) + wv * (u - 0.5) * 2 * (1 - abs(v * 1.7 - 0.7) ** 2.0 if v > 0.1 else 0.3), 1, 4, 0.0015, "MAT_FnLeaf", 60.0)


def plenum_table():
    w, d, h = 2.87, 1.70, 0.78
    box((w, d, 0.045), (0, 0, h - 0.0225), W, 0.010, segs=3)
    box((w - 0.30, d - 0.52, 0.004), (0, 0, h + 0.0005), "MAT_FnLeatherGreen", 0.0)
    box((w - 0.10, d - 0.24, 0.09), (0, 0, h - 0.088), W, 0.005)
    for s in (-1, 1):
        x = s * 0.98
        box((0.16, 1.02, 0.60), (x, 0, 0.40), W, 0.008)
        with group((x + s * 0.08, 0, 0), (0, 0, s * pi / 2)):
            panel(0, 0, 0.42, 0.86, 0.48, W, 0.07)
        moulding(0.16, 1.02, 0.0, [(0.07, 0), (0.07, 0.05), (0.03, 0.09), (0.0, 0.12), (-0.01, 0.12)], W, 0.0, x)
    box((1.82, 0.05, 0.12), (0, 0, 0.30), W, 0.008)
    for s in (-1, 1):
        for q in (-0.72, 0.72):
            y = s * 0.44
            with group((q, y, h), (0, 0, 0 if s < 0 else pi)):
                turn([(0, 0), (0.055, 0), (0.055, 0.012), (0.045, 0.022), (0.012, 0.028), (0, 0.028)], "MAT_FnBakelite", (0, 0.0, 0), segs=20)
                pipe([(0, 0, 0.02), (0, 0.01, 0.22), (0, -0.07, 0.31)], 0.0055, "MAT_FnChrome", 0.12, 7, 5)
                with group((0, -0.075, 0.315), (1.15, 0, 0)):
                    turn([(0, 0), (0.012, 0.0), (0.018, 0.015), (0.020, 0.045), (0.014, 0.062), (0, 0.066)], "MAT_FnGrey", (0, 0, 0), segs=14)
                papers(0.0, -0.22, 0.004, 2, int(q * 10) + s, 0.02)
                box((0.26, 0.055, 0.004), (0.0, 0.10, 0.028), PAPER, 0.0, (0.9, 0, 0))
    turn([(0, 0), (0.055, 0), (0.06, 0.03), (0.05, 0.14), (0.028, 0.20), (0.034, 0.23), (0.030, 0.23), (0, 0.18)], "MAT_FnGlassClear", (0.0, 0.0, h + 0.003), segs=20)
    for x, y in ((0.14, 0.05), (0.12, -0.10), (-0.14, 0.04)):
        turn([(0, 0), (0.026, 0), (0.032, 0.09), (0.029, 0.09), (0.024, 0.008), (0, 0.008)], "MAT_FnGlassClear", (x, y, h + 0.003), segs=16)


def podium():
    box((1.10, 0.78, 0.10), (0, 0.0, 0.05), W, 0.010)
    box((0.86, 0.56, 0.92), (0, 0.03, 0.56), W, 0.006)
    panel(0, -0.25, 0.56, 0.76, 0.78, W, 0.09)
    for s in (-1, 1):
        with group((s * 0.43, 0.03, 0), (0, 0, s * pi / 2)):
            panel(0, 0, 0.56, 0.46, 0.78, W, 0.07)
    moulding(0.86, 0.56, 0.98, [(-0.02, 0), (0.0, 0), (0.02, 0.03), (0.05, 0.06), (0.05, 0.08), (-0.02, 0.09)], W, 0.03)
    with group((0, 0.03, 1.17), (-0.30, 0, 0)):
        box((0.94, 0.62, 0.035), (0, 0, 0), W, 0.010)
        box((0.90, 0.025, 0.045), (0, 0.29, 0.020), W, 0.005)
        papers(-0.06, 0.02, 0.018, 3, 5, 0.015)
    for s in (-1, 1):
        bar((s * 0.40, 0.03, 1.02), (s * 0.40, 0.03, 1.15), 0.05, 0.46, W, 0.005)
        pipe([(s * 0.17, -0.20, 1.24), (s * 0.15, -0.20, 1.36), (s * 0.09, -0.02, 1.45)], 0.006, "MAT_FnChrome", 0.10, 7, 5)
        ball(0.020, (s * 0.088, -0.005, 1.452), "MAT_FnGrey", (1, 1.4, 1), 12)
    turn([(0, 0), (0.17, 0), (0.17, 0.010), (0.14, 0.022), (0, 0.026)], "MAT_FnGilt", (0, -0.262, 0.58), (pi / 2, 0, 0), 30)
    for k in range(3):
        box((0.05, 0.03, 0.10 + 0.05 * (k == 1)), (-0.065 + 0.065 * k, -0.290, 0.57 + 0.025 * (k == 1)), "MAT_FnGilt", 0.004)


def counter(w, d, h_glass, bays, stations):
    """Taulell de fusta amb sobre de marbre i mampara de llautó."""
    y0 = -d / 2 + 0.06
    box((w - 0.08, d - 0.30, 0.09), (0, 0.02, 0.045), "MAT_FnMarble", 0.006)
    box((w - 0.06, 0.05, 0.92), (0, y0 + 0.03, 0.54), W, 0.004)
    for s in (-1, 1):
        box((0.05, d - 0.14, 0.92), (s * (w / 2 - 0.055), 0.0, 0.54), W, 0.005)
        with group((s * (w / 2 - 0.03), 0, 0), (0, 0, s * pi / 2)):
            panel(0, 0, 0.55, d - 0.24, 0.78, W, 0.08)
    pw = (w - 0.10) / bays
    for i in range(bays):
        panel(-(w - 0.10) / 2 + pw * (i + 0.5), y0 + 0.005, 0.55, pw - 0.09, 0.78, W, 0.08)
    for i in range(bays + 1):
        x = -(w - 0.10) / 2 + pw * i
        box((0.075, 0.028, 0.86), (min(max(x, -w / 2 + 0.075), w / 2 - 0.075), y0 - 0.004, 0.54), W, 0.008)
    pipe([(-w / 2 + 0.06, y0 - 0.05, 0.17), (w / 2 - 0.06, y0 - 0.05, 0.17)], 0.018, B)
    for i in range(bays + 1):
        x = min(max(-(w - 0.10) / 2 + pw * i, -w / 2 + 0.10), w / 2 - 0.10)
        bar((x, y0 + 0.016, 0.173), (x, y0 - 0.05, 0.173), 0.02, 0.02, B, 0.003)
    box((w, 0.40, 0.045), (0, y0 + 0.14, 1.045), "MAT_FnMarble", 0.012, segs=3)
    box((w - 0.12, d - 0.40, 0.035), (0, d / 2 - (d - 0.40) / 2 - 0.02, 0.765), W, 0.006)
    # Mampara
    zt = h_glass
    n = stations * 2
    yy = y0 + 0.18
    marks = [-w / 2 + 0.08 + (w - 0.16) * i / n for i in range(n + 1)]
    for x in marks:
        box((0.022, 0.022, zt - 1.07), (x, yy, (zt + 1.07) / 2), B, 0.003)
    pipe([(marks[0], yy, zt), (marks[-1], yy, zt)], 0.014, B)
    for i, (a, b) in enumerate(zip(marks, marks[1:])):
        low = 1.27 if i % 2 else 1.075
        box((b - a - 0.022, 0.008, zt - 0.03 - low), ((a + b) / 2, yy, (zt - 0.03 + low) / 2), "MAT_FnGlassClear", 0.0)
        if i % 2:
            pipe([(a, yy, low), (b, yy, low)], 0.007, B, segs=8)
    for i in range(stations):
        x = (marks[2 * i + 1] + marks[2 * i + 2]) / 2
        with group((x, y0, 0)):
            turn([(0, 0), (0.038, 0), (0.040, 0.006), (0.030, 0.030), (0.008, 0.040), (0, 0.048)], B, (0.16, 0.03, 1.067), segs=20)
            papers(-0.06, 0.02, 1.067, 3, i + 3, 0.02)
        folders(x - 0.28, d / 2 - 0.26, 0.783, 4, i)
        with group((x + 0.20, d / 2 - 0.26, 0.783), (0, 0, pi)):
            box((0.34, 0.24, 0.05), (0, 0, 0.025), "MAT_FnGrey", 0.012)
            pipe([(-0.17, 0.06, 0.10), (0.17, 0.06, 0.10)], 0.022, "MAT_FnBakelite", segs=12)
            box((0.32, 0.10, 0.09), (0, 0.07, 0.055), "MAT_FnGrey", 0.012)
            box((0.21, 0.002, 0.16), (0, 0.075, 0.17), PAPER, 0.0, (0.15, 0, 0))
            for r in range(3):
                for c in range(10):
                    cyl(0.0095, 0.010, (-0.125 + 0.027 * c + 0.008 * r, -0.095 + 0.030 * r, 0.055), "MAT_FnBakelite", segs=8)


def rug():
    box((7.96, 4.16, 0.016), (0, 0, 0.0085), "MAT_FnFeltRed", 0.003)
    picture(7.96, 4.15, (0, 0, 0.0172), "MAT_FnRugHall", (-pi / 2, 0, 0))


def safe():
    box((1.16, 0.88, 0.08), (0, 0.03, 0.04), I, 0.006)
    box((1.18, 0.90, 1.32), (0, 0.03, 0.74), "MAT_FnSafeGreen", 0.030, segs=4)
    y = -0.42
    box((0.98, 0.035, 1.12), (0, y - 0.008, 0.74), "MAT_FnSafeGreen", 0.014, segs=3)
    box((0.86, 0.016, 0.98), (0, y - 0.026, 0.74), "MAT_FnSafeGreen", 0.008)
    for z in (0.36, 1.12):
        turn([(0, 0), (0.026, 0), (0.030, 0.02), (0.030, 0.18), (0.026, 0.20), (0, 0.20)], B, (-0.525, y - 0.012, z - 0.10), segs=16)
    turn([(0, 0), (0.075, 0), (0.078, 0.010), (0.055, 0.018), (0.050, 0.045), (0.042, 0.050), (0, 0.050)], B, (0.08, y - 0.032, 0.90), (pi / 2, 0, 0), 36)
    for k in range(20):
        a = tau * k / 20
        box((0.002, 0.002, 0.012 if k % 5 else 0.02), (0.08 + sin(a) * 0.066, y - 0.046, 0.90 + cos(a) * 0.066), INK, 0.0, (0, a, 0))
    turn([(0, 0), (0.030, 0), (0.030, 0.035), (0.022, 0.050), (0, 0.052)], B, (0.08, y - 0.032, 0.62), (pi / 2, 0, 0), 20)
    for k in range(3):
        a = tau * k / 3 + 0.4
        pipe([(0.08, y - 0.070, 0.62), (0.08 + cos(a) * 0.13, y - 0.075, 0.62 + sin(a) * 0.13)], 0.009, B)
        ball(0.018, (0.08 + cos(a) * 0.135, y - 0.075, 0.62 + sin(a) * 0.135), B, segs=12)
    box((0.30, 0.006, 0.09), (0, y - 0.036, 1.12), B, 0.002)



def sideboard():
    w, d, h = 2.40, 0.56, 0.90
    moulding(w - 0.06, d - 0.04, 0.0, [(0.02, 0), (0.02, 0.07), (0.0, 0.10), (-0.02, 0.10)], W)
    box((w - 0.06, d - 0.04, h - 0.10), (0, 0, 0.06 + (h - 0.10) / 2), W, 0.005)
    box((w + 0.04, d + 0.04, 0.04), (0, 0, h - 0.015), W, 0.012, segs=3)
    y = -(d - 0.04) / 2
    for i in range(4):
        x = (i - 1.5) * 0.57
        panel(x, y, 0.38, 0.54, 0.50, W, 0.07)
        knob(x + (0.21 if i % 2 == 0 else -0.21), y - 0.02, 0.42, 0.014, B)
        box((0.54, 0.018, 0.14), (x, y - 0.006, 0.745), W, 0.006)
        pull(x, y - 0.015, 0.745, 0.10, B, out=0.022)
    turn([(0, 0), (0.05, 0), (0.095, 0.09), (0.07, 0.19), (0.032, 0.235), (0.042, 0.265), (0.036, 0.265), (0, 0.22)], "MAT_FnGlaze", (-0.86, 0.02, h + 0.004), segs=24, smooth=2)
    box((0.52, 0.32, 0.012), (0.72, 0.0, h + 0.012), B, 0.005)
    bottle(0.60, 0.05, h + 0.018, 0.038, 0.24, "MAT_FnGlassAmber")
    bottle(0.71, 0.08, h + 0.018, 0.036, 0.27)
    for x, yy in ((0.80, -0.03), (0.88, 0.05), (0.72, -0.07)):
        turn([(0, 0), (0.028, 0), (0.032, 0.08), (0.029, 0.08), (0.026, 0.01), (0, 0.01)], "MAT_FnGlassClear", (x, yy, h + 0.018), segs=14)


def sofa():
    """Sofà Chester de cuir amb botons."""
    w, d = 2.30, 0.92
    for s in (-1, 1):
        for y in (-0.34, 0.34):
            turn([(0, 0), (0.024, 0), (0.036, 0.03), (0.036, 0.08), (0, 0.08)], W, (s * 1.02, y, 0), segs=14)
    cushion((w - 0.10, d - 0.08, 0.24), (0, 0.0, 0.20), LEATHER, 0.03, r=0.035, wrinkle=0.004, n=10)
    prof = [(0.0, 0.10), (0.0, 0.58), (-0.03, 0.66), (-0.02, 0.75), (0.05, 0.81), (0.14, 0.80), (0.19, 0.73), (0.18, 0.64), (0.22, 0.52), (0.24, 0.30), (0.24, 0.10)]

    def tuft(u, v, length):
        a = max(0.0, cos(u * length / 0.17 * pi) * cos((v - 0.70) * 17)) ** 6
        return 0.030 * a if 0.55 < v < 0.95 else 0.0

    def roll(length, place):
        def f(u, v):
            t = v * (len(prof) - 1)
            k = min(int(t), len(prof) - 2)
            q = t - k
            o, z = (prof[k][i] * (1 - q) + prof[k + 1][i] * q for i in (0, 1))
            return place(u, o - tuft(u, v, length), z + 0.003 * sin(u * 40 + v * 9))
        return f
    sheet(roll(2.2, lambda u, o, z: ((u - 0.5) * (w - 0.10), d / 2 - 0.02 - o, z)), 44, 26, 0.02, LEATHER, 80.0)
    for s in (-1, 1):
        sheet(roll(0.85, lambda u, o, z, s=s: (s * (w / 2 - 0.02 - o), (0.5 - u) * (d - 0.06), z * 0.94)), 20, 26, 0.02, LEATHER, 80.0)
        with group((s * (w / 2 - 0.115), -d / 2 + 0.032, 0)):
            cushion((0.20, 0.030, 0.55), (0, 0, 0.34), LEATHER, 0.1, r=0.012, wrinkle=0.0, n=8)
            turn([(0, 0), (0.10, 0), (0.105, 0.008), (0.095, 0.016), (0, 0.024)], LEATHER, (0, 0.0, 0.645), (pi / 2, 0, 0), 24)
            for k in range(14):
                a = tau * k / 14
                ball(0.007, (cos(a) * 0.092, -0.017, 0.645 + sin(a) * 0.092), B, (1, 0.6, 1), 6)
    iw = w - 0.52
    for i in range(3):
        cushion((iw / 3 - 0.004, 0.64, 0.15), (-iw / 2 + iw / 3 * (i + 0.5), -0.115, 0.385), LEATHER, 0.35, r=0.045, wrinkle=0.006, n=12, piping=LEATHER, seed=i, sag=0.012)


def wall_clock():
    with group((0, 0, 0), scale=1.86):
        home_clock()


def globe():
    """Llum de sostre: florró, tija de llautó i globus d'òpal."""
    turn([(0, 0), (0.075, 0), (0.078, -0.012), (0.060, -0.030), (0.022, -0.045), (0.012, -0.055), (0, -0.055)], B, segs=24)
    pipe([(0, 0, -0.04), (0, 0, -0.74)], 0.008, B)
    ball(0.020, (0, 0, -0.40), B, segs=12)
    turn([(0, 0), (0.020, 0), (0.040, -0.030), (0.080, -0.050), (0.092, -0.075), (0.092, -0.100), (0.082, -0.100), (0, -0.080)], B, (0, 0, -0.72), segs=26)
    turn([(0.082, 0.0), (0.090, -0.015), (0.150, -0.055), (0.185, -0.12), (0.190, -0.18), (0.170, -0.25), (0.115, -0.315), (0.050, -0.342), (0, -0.348)], "MAT_FnGlobe", (0, 0, -0.80), segs=30, smooth=2)
    turn([(0, 0), (0.012, 0), (0.016, -0.012), (0, -0.030)], B, (0, 0, -1.145), segs=10)


def chandelier():
    """Aranya de l'atri: cadena llarga, dues corones i dotze globus."""
    turn([(0, 0), (0.12, 0), (0.12, -0.03), (0.05, -0.07), (0, -0.08)], B, segs=24)
    for k in range(29):
        ring(0.032, 0.007, (0, 0, -0.10 - k * 0.106), B, (pi / 2, 0, (k % 2) * pi / 2), 10, 5)
    z = -3.55
    turn([(0, 0.42), (0.03, 0.40), (0.05, 0.34), (0.03, 0.28), (0.02, 0.16), (0.08, 0.08), (0.11, 0.0), (0.08, -0.08), (0.03, -0.14), (0.02, -0.26), (0.05, -0.32), (0.03, -0.38), (0, -0.40)], B, (0, 0, z), segs=24)
    for n, r, dz, rr in ((8, 1.12, 0.0, 0.115), (4, 0.62, 0.30, 0.10)):
        ring(r, 0.016, (0, 0, z + dz + 0.02), B, a=56, b=7)
        for k in range(n):
            a = tau * k / n + (0 if n == 8 else pi / 4)
            c, s = cos(a), sin(a)
            pipe([(c * 0.06, s * 0.06, z + dz * 0.4), (c * r * 0.45, s * r * 0.45, z + dz - 0.20), (c * r, s * r, z + dz - 0.10), (c * r, s * r, z + dz + 0.05)], 0.012, B, 0.18, 8, 6)
            turn([(0, 0), (0.03, 0), (0.055, 0.03), (0.055, 0.045), (0, 0.045)], B, (c * r, s * r, z + dz + 0.04), segs=16)
            turn([(0.045, 0), (rr * 0.75, 0.03), (rr, 0.09), (rr * 0.96, 0.15), (rr * 0.7, 0.205), (0.04, 0.235), (0, 0.238)], "MAT_FnGlobe", (c * r, s * r, z + dz + 0.075), segs=20, smooth=2)
    for k in range(4):
        a = tau * k / 4
        pipe([(0, 0, z + 0.95), (cos(a) * 0.62, sin(a) * 0.62, z + 0.32)], 0.006, B, segs=6)


ASSETS = {"AH_Bench": bench, "AH_Bin": waste, "AH_Bookshelf": bookcase, "AH_CRTComputer": computer, "AH_Chair": chair, "AH_CivicEmblem": emblem, "AH_CoffeeTable": coffee_table,
          "AH_DeskLamp": bankers_lamp, "AH_DisplayCase": display_case, "AH_DraftingTable": drafting_table, "AH_FilingCabinet": filing_cabinet, "AH_FloorLamp": floor_lamp,
          "AH_LibraryTable": library_table, "AH_MapBoard": map_board, "AH_MayorChair": mayor_chair, "AH_MayorDesk": mayor_desk, "AH_NoticeBoard": notice_board, "AH_OfficeDesk": office_desk,
          "AH_Planter": planter, "AH_PlenumTable": plenum_table, "AH_Podium": podium, "AH_Portrait": portrait("MAT_FnPortraitA"), "AH_PortraitB": portrait("MAT_FnPortraitB"),
          "AH_ReceptionCounter": lambda: counter(3.58, 0.92, 1.60, 4, 2), "AH_RegistryCounter": lambda: counter(5.18, 1.0, 1.64, 6, 3), "AH_Rug": rug, "AH_Safe": safe, "AH_Sideboard": sideboard,
          "AH_Sofa": sofa, "AH_WallClock": wall_clock, "AH_PendantGlobe": globe, "AH_AtriumChandelier": chandelier}
_ = (book, carcass, leg, cup, label, table)
