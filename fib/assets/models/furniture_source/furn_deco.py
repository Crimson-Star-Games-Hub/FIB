"""Peces art déco de la mansió: columna, monument, llums i peces de paret (`mansion_hero/AD_*`)."""
import random
from math import cos, pi, sin, tau

import bmesh
import furn_lib as F
import mansion_builder_lib as L
import pilot_deco_kit as DK
from furn_lib import add, ball, box, cyl, group, pipe, ring, sheet, turn
from mathutils import Vector
from pilot_car import new_object

W, BURL, LAC, G = "MAT_FnWalnut", "MAT_FnBurl", "MAT_FnLacquer", "MAT_FnBrass"
M, STONE, ALA, IRON = "MAT_FnMarbleBlack", "MAT_FnMarble", "MAT_FnAlabaster", "MAT_FnBronzeDark"


def slab(w, d, z0, z1, mat, r=0.05, bev=0.006, loc=(0, 0), n=6, corners=(1, 1, 1, 1)):
    """Peça plana de cantons rodons (davant dret, davant esquerre, darrere esquerre, darrere dret)."""
    hw, hd = w / 2, d / 2
    bm = bmesh.new()

    def outline(inset):
        pts = []
        for (sx, sy, a0), on in zip(((1, -1, -pi / 2), (1, 1, 0), (-1, 1, pi / 2), (-1, -1, pi)), (corners[0], corners[3], corners[2], corners[1])):
            rr = max(0.002, (r if on else 0.004) - inset)
            cx, cy = sx * (hw - inset - rr), sy * (hd - inset - rr)
            k = n if on else 1
            pts += [(cx + rr * cos(a0 + pi / 2 * i / k), cy + rr * sin(a0 + pi / 2 * i / k)) for i in range(k + 1)]
        return pts
    b = min(bev, (z1 - z0) * 0.45)
    rows = [[bm.verts.new((loc[0] + x, loc[1] + y, z)) for x, y in outline(i)] for i, z in ((b, z0), (0, z0 + b), (0, z1 - b), (b, z1))]
    for p, q in zip(rows, rows[1:]):
        for i in range(len(p)):
            j = (i + 1) % len(p)
            bm.faces.new((p[i], p[j], q[j], q[i]))
    bm.faces.new(rows[-1])
    bm.faces.new(rows[0][::-1])
    obj = new_object(bm, "Llosa", mat)
    L._shade(obj, 35.0)
    return add(obj)


def fan(x, z, r, y, mat=G, rays=9, depth=0.02):
    DK.fan(F.P, "n", x, z, r, y, mat, rays, depth)


def reeded(r, z0, z1, n, mat, loc=(0, 0), rr=None):
    """Tambor de canyes verticals."""
    rr = rr or r * pi / n * 1.02
    pts = []
    for i in range(n * 4):
        a = tau * i / (n * 4)
        pts.append((r + rr * 0.8 * abs(cos(a * n / 2)), a))
    bm = bmesh.new()
    rows = [[bm.verts.new((loc[0] + q * cos(a), loc[1] + q * sin(a), z)) for q, a in pts] for z in (z0, z1)]
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        bm.faces.new((rows[0][i], rows[0][j], rows[1][j], rows[1][i]))
    bm.faces.new(rows[1])
    bm.faces.new(rows[0][::-1])
    obj = new_object(bm, "Canyes", mat)
    L._shade(obj, 50.0)
    return add(obj)


def column():
    """Columna de marbre negre amb capitell de fulles i copa de llum."""
    for w, z0, z1 in ((2.30, 0.0, 0.30), (2.10, 0.30, 0.42), (1.92, 0.42, 0.52)):
        slab(w, w, z0, z1, M, 0.16, 0.014)
    turn([(0, 0.52), (0.88, 0.52), (0.90, 0.55), (0.90, 0.60), (0.86, 0.64), (0.80, 0.65), (0.78, 0.70), (0.78, 0.76), (0, 0.76)], M, segs=48)
    ring(0.80, 0.022, (0, 0, 0.685), G, a=56)
    ring(0.90, 0.016, (0, 0, 0.525), G, a=56)
    add(L.fluted_shaft(0.74, 9.42, 0.70, 0.60, 24, 0.075, M, steps=8, segs_per_flute=6, bulge=0.018))
    for z, r in ((9.42, 0.635), (9.56, 0.645)):
        ring(r, 0.030, (0, 0, z), G, a=56)
    turn([(0, 9.40), (0.60, 9.40), (0.60, 9.60), (0.66, 9.80), (0.80, 10.15), (0.97, 10.42), (0.97, 10.46), (0, 10.46)], M, segs=48)
    # Fulles de llautó que s'obren
    for tier, (n, z0, z1, r0, r1) in enumerate(((16, 9.62, 10.36, 0.665, 0.95), (16, 9.62, 10.06, 0.690, 0.86))):
        for i in range(n):
            a = tau * (i + 0.5 * tier) / n

            def leaf(u, v, a=a, z0=z0, z1=z1, r0=r0, r1=r1):
                q = r0 + (r1 - r0) * v ** 1.7 + 0.012 - 0.022 * abs(u - 0.5) * 2
                wd = 0.105 * (1 - v ** 6) ** 0.5
                b = a + (u - 0.5) * wd * 2 / q
                return q * cos(b), q * sin(b), z0 + (z1 - z0) * v
            sheet(leaf, 2, 5, 0.012, G, 50)
    turn([(0.80, 10.44), (1.10, 10.52), (1.14, 10.60), (1.14, 10.70), (1.10, 10.72), (0.60, 10.72)], G, segs=56)
    turn([(0, 10.70), (1.06, 10.70), (1.07, 10.80), (0.94, 10.90), (0.62, 10.97), (0, 11.0)], ALA, segs=48, angle=60)


def monument():
    """Obelisc de l'Iberia: escalinata, pedestal amb ventalls i torre esglaonada amb vetes de llum."""
    for w, z0, z1 in ((8.5, 0.0, 0.38), (6.5, 0.38, 0.76), (4.5, 0.76, 1.14)):
        slab(w, w, z0, z1 - 0.055, STONE, 0.10, 0.004)
        slab(w + 0.0, w + 0.0, z1 - 0.053, z1, M, 0.10, 0.016)
        slab(w - 0.02, w - 0.02, z1 - 0.10, z1 - 0.080, G, 0.10, 0.0)
        slab(w + 0.006, w + 0.006, z0 + 0.003, z0 + 0.05, M, 0.10, 0.004)
    slab(2.60, 2.60, 1.14, 1.42, M, 0.08, 0.014)
    slab(2.36, 2.36, 1.42, 2.80, M, 0.08, 0.010)
    slab(2.42, 2.42, 1.46, 1.485, G, 0.08, 0.0)
    slab(2.58, 2.58, 2.80, 2.92, M, 0.08, 0.012)
    slab(2.44, 2.44, 2.765, 2.79, G, 0.08, 0.0)
    slab(2.20, 2.20, 2.92, 3.06, M, 0.08, 0.012)
    for k in range(4):
        with group((0, 0, 0), (0, 0, k * pi / 2)):
            fan(0, 1.62, 0.84, -1.18, G, 13, 0.028)
            for s in (-1, 1):
                for i in range(3):
                    box((0.028, 0.02, 1.06 - 0.2 * i), (s * (0.93 + 0.07 * i), -1.183, 2.13), G, 0.003)
            # Torre: cos central i contraforts esglaonats
            for x, w, top, y in ((0.0, 0.34, 10.55, -0.500), (0.27, 0.17, 9.70, -0.470), (-0.27, 0.17, 9.70, -0.470), (0.46, 0.17, 8.60, -0.440), (-0.46, 0.17, 8.60, -0.440)):
                box((w, 0.20, top - 3.0), (x, y, (top + 3.0) / 2), M, 0.010)
                box((w * 0.86, 0.17, 0.10), (x, y, top + 0.04), G, 0.010)
            box((0.055, 0.030, 6.9), (0, -0.608, 6.75), ALA, 0.006)
            for s in (-1, 1):
                box((0.014, 0.036, 7.0), (s * 0.040, -0.606, 6.75), G, 0.002)
                box((0.016, 0.02, 5.9), (s * 0.365, -0.560, 6.3), G, 0.002)
            for z in (4.1, 6.3, 8.4):
                box((0.44, 0.05, 0.06), (0, -0.600, z), G, 0.008)
                box((0.26, 0.06, 0.16), (0, -0.604, z), G, 0.008)
    slab(0.92, 0.92, 3.0, 10.70, M, 0.05, 0.008)
    for w, z0, z1, m in ((0.98, 10.70, 10.78, G), (0.80, 10.78, 11.02, M), (0.84, 11.02, 11.06, G)):
        slab(w, w, z0, z1, m, 0.05, 0.008)
    for w, z0, z1 in ((0.58, 11.06, 11.50), (0.42, 11.50, 11.80), (0.26, 11.80, 12.02)):
        slab(w, w, z0, z1, ALA, 0.04, 0.006)
        slab(w + 0.05, w + 0.05, z1 - 0.012, z1 + 0.012, G, 0.04, 0.004)
        for a in (-1, 1):
            for b in (-1, 1):
                box((0.035, 0.035, z1 - z0), (a * w / 2, b * w / 2, (z0 + z1) / 2), G, 0.004)
    turn([(0, 12.02), (0.12, 12.02), (0.05, 12.10), (0.012, 12.39), (0, 12.39)], G, segs=16)


def chandelier():
    """Aranya de cascada: quatre corones de barretes de vidre glaçat."""
    turn([(0, 0), (0.24, 0), (0.24, -0.025), (0.16, -0.05), (0.13, -0.09), (0.04, -0.11), (0, -0.11)], G, segs=36)
    cyl(0.020, 1.45, (0, 0, -0.78), G, segs=12)
    for z in (-0.42, -0.80):
        turn([(0, -0.06), (0.035, -0.05), (0.055, 0), (0.035, 0.05), (0, 0.06)], G, (0, 0, z), segs=20)
    for i in range(6):
        a = tau * i / 6
        pipe([(0.02 * cos(a), 0.02 * sin(a), -0.86), (1.20 * cos(a), 1.20 * sin(a), -1.52)], 0.007, G, 0, 6, 1)
    turn([(0, -1.46), (0.10, -1.46), (0.16, -1.50), (0.06, -1.54), (0, -1.54)], G, segs=24)
    for r, z, h, n in ((1.26, -1.56, 0.36, 40), (0.94, -1.80, 0.40, 30), (0.62, -2.08, 0.38, 20), (0.32, -2.32, 0.30, 12)):
        for dz, th in ((0.0, 0.032), (-0.055, 0.016)):
            turn([(r - 0.05, dz - th / 2), (r + 0.045, dz - th / 2), (r + 0.045, dz + th / 2), (r - 0.05, dz + th / 2), (r - 0.05, dz - th / 2)], G, (0, 0, z), segs=48)
        for i in range(n):
            a = tau * i / n
            box((0.030, pi * 2 * r / n * 0.74, h), (r * cos(a), r * sin(a), z - 0.04 - h / 2), "MAT_FnGlobe", 0.007, (0, 0, a), segs=1)
        for i in range(6):
            a = tau * i / 6 + 0.26
            pipe([(r * cos(a), r * sin(a), z), ((r - 0.32) * cos(a), (r - 0.32) * sin(a), z - 0.24)] if r > 0.4 else [(r * cos(a), r * sin(a), z), (0, 0, z + 0.04)], 0.009, G, 0, 6, 1)
    turn([(0, -2.71), (0.02, -2.70), (0.035, -2.66), (0.10, -2.63), (0.27, -2.58), (0.27, -2.55), (0, -2.55)], G, segs=28)


def sconce():
    """Aplic de gratacel: set làmines de vidre en ventall sobre una copa de llautó."""
    for w, z0, z1, d in ((0.30, -0.44, 0.30, 0.030), (0.21, -0.54, 0.40, 0.045), (0.11, -0.60, 0.50, 0.060)):
        box((w, d, z1 - z0), (0, -d / 2, (z0 + z1) / 2), IRON, 0.006)
        box((w - 0.02, 0.008, 0.012), (0, -d - 0.003, z0 + 0.03), G, 0.002)
    turn([(0, -0.30), (0.03, -0.30), (0.06, -0.24), (0.15, -0.12), (0.215, -0.06), (0.215, -0.03), (0, -0.03)], G, (0, -0.165, 0), segs=36, smooth=2)
    ball(0.032, (0, -0.165, -0.325), G)
    ring(0.215, 0.010, (0, -0.165, -0.045), G, a=36)
    for i in range(9):
        t = (i - 4) / 4
        a = -pi / 2 + t * pi * 0.52
        h = 0.62 - 0.36 * abs(t) ** 1.1
        box((0.020, 0.064, h), (0.175 * cos(a), -0.165 + 0.175 * sin(a), -0.04 + h / 2), "MAT_FnGlobe", 0.006, (0, 0, a), segs=2)
    turn([(0, 0.10), (0.05, 0.10), (0.05, 0.12), (0, 0.12)], G, (0, -0.165, 0), segs=20)


def relief():
    """Relleu de sol naixent sobre la mar, en llautó i lacat negre."""
    box((2.98, 0.054, 3.52), (0, -0.033, 0), LAC, 0.010)
    for w, h, y, t, m in ((3.08, 3.62, 0.11, 0.11, W), (2.86, 3.40, 0.085, 0.035, G), (2.74, 3.28, 0.075, 0.018, G)):
        for s in (-1, 1):
            b0 = {0.11: 0.0, 0.085: 0.010, 0.075: 0.020}[y]
            box((t, y - b0, h), (s * (w - t) / 2, -(y + b0) / 2, 0), m, 0.008)
            box((w - 2 * t, y - b0, t), (0, -(y + b0) / 2, s * (h - t) / 2), m, 0.008)
    fan(0, -0.42, 1.24, -0.06, G, 15, 0.045)
    turn([(0, 0), (0.40, 0), (0.38, 0.05), (0.33, 0.055), (0.31, 0.075), (0, 0.085)], G, (0, -0.06, -0.40), (pi / 2, 0, 0), segs=48)
    for row in range(4):
        z = -0.52 - 0.26 * row
        n = 5 + row % 2
        for i in range(n):
            x = (i - (n - 1) / 2) * 0.50
            for k, (q, d) in enumerate(((0.24, 0.030), (0.165, 0.045), (0.09, 0.060))):
                if abs(x) + q < 1.32:
                    turn([(q - 0.05, 0.005 * k), (q, 0.005 * k), (q, d - 0.008), (q - 0.018, d), (0, d)], (IRON, G, LAC)[k], (x, -0.0561 - 0.0043 * row, z), (pi / 2, 0, 0), segs=28)
    for s in (-1, 1):
        for i in range(4):
            box((0.030, 0.03, 0.95 - 0.18 * i), (s * (1.24 - 0.07 * i), -0.072, 1.05 - 0.09 * i), G, 0.004)


def candelabra():
    """Canelobre de tres braços en arc."""
    turn([(0, 0), (0.095, 0), (0.095, 0.012), (0.080, 0.016), (0.080, 0.028), (0.055, 0.034), (0.022, 0.05), (0.013, 0.08), (0.013, 0.16), (0.026, 0.18), (0.013, 0.20), (0.013, 0.33), (0, 0.33)], G, segs=28)
    for k in (0.20,):
        pipe([(k * cos(pi * i / 14), 0, 0.33 - k * sin(pi * i / 14)) for i in range(15)], 0.0065, G, 0.0, 8, 1)
    for x, h in ((0, 0.23), (-0.20, 0.17), (0.20, 0.17)):
        z = 0.33
        turn([(0, -0.01), (0.012, -0.01), (0.038, 0.012), (0.040, 0.018), (0.017, 0.016), (0.017, 0.035), (0, 0.035)], G, (x, 0, z), segs=20)
        turn([(0, 0.03), (0.0125, 0.03), (0.0120, 0.03 + h), (0.007, 0.034 + h), (0, 0.032 + h)], "MAT_FnLinen", (x, 0, z), segs=12)
        turn([(0, 0), (0.005, 0.008), (0.0065, 0.020), (0.003, 0.040), (0, 0.055)], "MAT_FnBulb", (x, 0, z + 0.040 + h), segs=10, smooth=2)


def table_lamp():
    """Llum de taula de bolet amb pantalla d'alabastre esglaonada."""
    turn([(0, 0), (0.095, 0), (0.095, 0.016), (0.078, 0.020), (0.078, 0.034), (0.060, 0.038), (0, 0.038)], LAC, segs=32)
    ring(0.080, 0.004, (0, 0, 0.021), G)
    reeded(0.018, 0.036, 0.36, 10, G)
    for z in (0.05, 0.20, 0.35):
        turn([(0, -0.008), (0.032, -0.006), (0.034, 0), (0.032, 0.006), (0, 0.008)], G, (0, 0, z), segs=20)
    prof = [(0.150, 0.355), (0.168, 0.360), (0.168, 0.435), (0.128, 0.445), (0.128, 0.500), (0.086, 0.510), (0.086, 0.555), (0.040, 0.565), (0, 0.565)]
    turn(prof + [(0, 0.555), (0.076, 0.548), (0.118, 0.495), (0.158, 0.430), (0.150, 0.355)], ALA, segs=40, angle=30)
    for r, z in ((0.169, 0.362), (0.169, 0.432), (0.129, 0.498), (0.087, 0.553)):
        ring(r, 0.0035, (0, 0, z), G, a=36, b=6)
    turn([(0, 0.565), (0.018, 0.565), (0.010, 0.578), (0.016, 0.592), (0, 0.61)], G, segs=16)


def palm(seed, fronds, r, z0, height):
    """Kèntia: tiges arquejades amb folíols caiguts."""
    rng = random.Random(seed)
    for i in range(fronds):
        a = tau * i * 0.382 + rng.uniform(-0.2, 0.2)
        inner = i / fronds
        d = Vector((cos(a), sin(a), 0))
        side = Vector((-sin(a), cos(a), 0))
        reach = r * (0.55 + 0.45 * (1 - inner)) * rng.uniform(0.9, 1.05)
        top = height * (0.62 + 0.38 * inner)
        pts = [d * (reach * t ** 1.5) + Vector((0, 0, z0 + (top - z0) * (1.55 * t - 0.62 * t * t) / 0.96)) for t in [k / 9 for k in range(10)]]
        pipe(pts, 0.008, "MAT_FnLeaf", 0, 6, 1, 0.003)
        for k in range(26):
            t = 0.36 + 0.63 * k / 25
            q = t * 9
            j = min(8, int(q))
            root = pts[j].lerp(pts[j + 1], q - j)
            fwd = (pts[j + 1] - pts[j]).normalized()
            ln = 0.30 * sin(pi * min(1, (t - 0.30) / 0.74)) ** 0.6 + 0.05
            for s in (-1, 1):
                dirn = (side * s * 0.85 + fwd * 0.75).normalized()
                mat = "MAT_FnLeaf"
                sheet(lambda u, v, root=root, dirn=dirn, ln=ln, fwd=fwd: root + dirn * ln * v - Vector((0, 0, 0.30 * ln * v * v + 0.10 * ln * v)) + fwd * (u - 0.5) * 0.026 * (1 - v ** 2.5) * (0.5 + 1.4 * v * (1 - v) + 0.4 * (1 - v)),
                      1, 3, 0.0012, mat, 60.0)


def planter():
    """Palmera en testera octogonal de lacat negre amb bandes de llautó."""
    turn([(0, 0), (0.30, 0), (0.30, 0.05), (0.27, 0.06), (0.27, 0.09), (0, 0.09)], LAC, rot=(0, 0, pi / 8), segs=8, angle=20)
    turn([(0, 0.09), (0.25, 0.09), (0.34, 0.60), (0.36, 0.61), (0.36, 0.66), (0.31, 0.66), (0.31, 0.60), (0, 0.60)], LAC, rot=(0, 0, pi / 8), segs=8, angle=20)
    for r, z in ((0.262, 0.125), (0.268, 0.155), (0.274, 0.185)):
        turn([(r - 0.02, z - 0.007), (r + 0.010, z - 0.007), (r + 0.011, z + 0.007), (r - 0.02, z + 0.007)], G, rot=(0, 0, pi / 8), segs=8, angle=20)
    for k in range(4):
        with group((0, 0, 0), (0, 0, k * pi / 2)):
            with group((0, -0.262, 0.30), (0.163, 0, 0)):
                fan(0, 0, 0.115, 0, G, 7, 0.010)
    cyl(0.305, 0.02, (0, 0, 0.605), "MAT_FnSoil", segs=20)
    palm(3, 11, 0.62, 0.60, 2.0)


def street_lamp():
    """Fanal de fosa estriada amb llanterna esglaonada."""
    for w, z0, z1 in ((0.52, 0, 0.10), (0.42, 0.10, 0.26), (0.32, 0.26, 0.62)):
        slab(w, w, z0, z1, IRON, 0.04, 0.012)
    slab(0.34, 0.34, 0.60, 0.65, G, 0.04, 0.008)
    add(L.fluted_shaft(0.64, 3.42, 0.085, 0.060, 10, 0.12, IRON, steps=6, segs_per_flute=6))
    for z, r in ((0.90, 0.095), (2.4, 0.080), (3.36, 0.075)):
        turn([(0, -0.03), (r, -0.02), (r + 0.012, 0), (r, 0.02), (0, 0.03)], G, (0, 0, z), segs=20)
    for i in range(4):
        with group((0, 0, 0), (0, 0, i * pi / 2)):
            pipe([(0.06, 0, 3.22), (0.20, 0, 3.32), (0.20, 0, 3.48)], 0.011, IRON, 0.08, 6)
    slab(0.50, 0.50, 3.46, 3.52, IRON, 0.03, 0.010)
    for w, z0, z1 in ((0.38, 3.52, 3.98), (0.27, 3.98, 4.14)):
        slab(w, w, z0, z1, "MAT_FnGlobe", 0.02, 0.004)
        slab(w + 0.10, w + 0.10, z1 - 0.02, z1 + 0.025, IRON, 0.03, 0.008)
        for a in (-1, 1):
            for b in (-1, 1):
                box((0.030, 0.030, z1 - z0 + 0.012), (a * w / 2, b * w / 2, (z0 + z1) / 2), IRON, 0.004)
        for a in (-0.17, 0.17):
            for k in range(4):
                with group((0, 0, 0), (0, 0, k * pi / 2)):
                    box((0.012, 0.012, z1 - z0 + 0.008), (a * w / 0.5, -w / 2 - 0.003, (z0 + z1) / 2), IRON, 0.0)
    slab(0.22, 0.22, 4.16, 4.24, IRON, 0.02, 0.008)
    turn([(0, 4.24), (0.06, 4.24), (0.02, 4.30), (0.008, 4.40), (0, 4.40)], G, segs=12)


def gate_pillar():
    """Pilar d'entrada de pedra amb estries i llanterna."""
    S = "MAT_FnLimestone"
    for w, z0, z1, m in ((1.10, 0, 0.26, M), (0.96, 0.26, 0.36, S), (0.84, 0.36, 2.34, S), (0.94, 2.34, 2.44, S), (1.06, 2.44, 2.58, S), (0.78, 2.58, 2.68, M)):
        slab(w, w, z0, z1, m, 0.03, 0.012)
    slab(0.87, 0.87, 2.28, 2.31, G, 0.03, 0.004)
    for k in range(4):
        with group((0, 0, 0), (0, 0, k * pi / 2)):
            for i in range(5):
                box((0.075, 0.05, 1.5 - 0.16 * abs(i - 2)), ((i - 2) * 0.125, -0.425, 1.30), S, 0.016)
            fan(0, 0.42, 0.20, -0.45, G, 7, 0.014)
    for w, z0, z1 in ((0.46, 2.68, 3.16), (0.32, 3.16, 3.38)):
        slab(w, w, z0, z1, "MAT_FnGlobe", 0.02, 0.004)
        slab(w + 0.12, w + 0.12, z1 - 0.02, z1 + 0.03, IRON, 0.03, 0.008)
        for a in (-1, 1):
            for b in (-1, 1):
                box((0.045, 0.045, z1 - z0 + 0.012), (a * w / 2, b * w / 2, (z0 + z1) / 2), IRON, 0.006)
    turn([(0, 3.41), (0.16, 3.41), (0.05, 3.48), (0.012, 3.66), (0, 3.66)], G, segs=16)


ASSETS = {"AD_Column_11m": column, "AD_Monument": monument, "AD_Chandelier": chandelier, "AD_WallSconce": sconce, "AD_WallRelief": relief,
          "AD_Candelabra": candelabra, "AD_TableLamp": table_lamp, "AD_Planter": planter, "AD_StreetLamp": street_lamp, "AD_GatePillar": gate_pillar}
