"""Llits, llitera, bressol i jaços del kit de reserva. El capçal queda a +Y i els peus a -Y."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector

import mansion_builder_lib as L
from furn_lib import add, ball, bar, bottle, box, caster, cushion, cyl, group, pipe, ring, settle, sheet, turn
from pilot_car import loft
from res_dormitori_lib import arch, cover, folded, heap, lay, nz, oval, petal, scroll, tube

FAMILY = "mobiliari"
IRON, BRASS, STEEL = "MAT_FnIron", "MAT_FnBrass", "MAT_FnSteel"
PINE, MAH, WAL = "MAT_FnPine", "MAT_RvMahogany", "MAT_FnWalnut"
SHEET, TICK, WOOL = "MAT_FnSheet", "MAT_FnTicking", "MAT_FnBlanket"


def finial(x, y, z, k=1.0, mat=BRASS):
    turn([(0.017, -0.012), (0.022, 0.0), (0.022, 0.008), (0.012, 0.016), (0.014, 0.024), (0.027, 0.046), (0.022, 0.066), (0.009, 0.082), (0.004, 0.096), (0, 0.100)],
         mat, (x, y, z), segs=11) if k == 1.0 else turn([(0, -0.01), (0.02 * k, 0), (0.026 * k, 0.02 * k), (0.012 * k, 0.04 * k), (0, 0.045 * k)], mat, (x, y, z), segs=14, smooth=2)


def slats(w, ln, z, n=11, mat=PINE):
    for i in range(n):
        box((w, 0.068, 0.018), (0, -ln / 2 + 0.06 + (ln - 0.12) * i / (n - 1), z), mat, 0.002, segs=1)


def bed_wrought():
    """Forja: arc de dalt, volutes en C i S, anelles i poms de llautó."""
    w = 0.70
    for y, h, k in ((0.985, 1.16, 1.0), (-0.985, 0.74, 0.62)):
        for s in (-1, 1):
            cyl(0.017, h, (s * w, y, h / 2), IRON, segs=12)
            finial(s * w, y, h)
            for z in (0.33, h - 0.11):
                ring(0.019, 0.005, (s * w, y, z), IRON, a=14, b=6)
            turn([(0, 0), (0.026, 0), (0.028, 0.008), (0.018, 0.022), (0.018, 0.05), (0, 0.05)], IRON, (s * w, y, 0), segs=14)
        hz = h - 0.11
        tube([(-w, y, hz), (-w * 0.72, y, hz + 0.015), (-w * 0.40, y, hz + 0.14 * k), (0, y, hz + 0.21 * k), (w * 0.40, y, hz + 0.14 * k), (w * 0.72, y, hz + 0.015), (w, y, hz)], 0.012, IRON, 10, 5)
        for z in (0.36, 0.36 + (hz - 0.36) * 0.42):
            tube([(-w, y, z), (w, y, z)], 0.009, IRON, 8)
        z1 = 0.36 + (hz - 0.36) * 0.42
        for i in range(9):
            x = -0.56 + 0.14 * i
            tube([(x, y, 0.36), (x, y, z1)], 0.0055, IRON, 6)
            ring(0.0075, 0.0045, (x, y, (0.36 + z1) / 2), BRASS, a=8, b=4)
        top = hz - z1
        r = top * 0.20
        for m in (-1, 1):
            scroll((0.105 + r * 0.2, hz - 0.01 + 0.10 * k), (0.105 + r * 0.2, z1 + r + 0.008), r, IRON, y, "C", m, 0.0065)
            scroll((0.40, hz - r * 0.55 + 0.02 * k), (0.40 + r * 1.2, z1 + r + 0.008), r * 0.86, IRON, y, "S", m, 0.006, r2=r)
        tube([(0, y, z1), (0, y, hz + 0.205 * k)], 0.0075, IRON, 8)
        turn([(0, -0.05), (0.012, -0.03), (0.024, 0.0), (0.012, 0.03), (0, 0.05)], BRASS, (0, y, z1 + top * 0.55), segs=14, smooth=3)
    for s in (-1, 1):
        box((0.008, 1.95, 0.055), (s * 0.695, 0, 0.315), IRON, 0.002)
    for i in range(10):
        box((1.385, 0.030, 0.005), (0, -0.88 + 0.195 * i, 0.2895), IRON, 0.001)
    cushion((1.36, 1.90, 0.19), (0, 0, 0.403), TICK, 0.10, r=0.05, wrinkle=0.007, n=9, piping=SHEET, sag=0.01)
    for s in (-1, 1):
        cushion((0.62, 0.40, 0.14), (s * 0.33, 0.70, 0.585 + 0.006 * s), SHEET, 0.7, (0.16, 0.02 * s, 0.05 * s), 0.065, 0.013, 9, seed=3 + s)
    cover(0.69, 0.40, -0.945, 0.527, 0.30, "MAT_FnCrochet", 2, nu=24, nv=18)
    cover(0.692, 0.50, 0.26, 0.545, 0.17, SHEET, 5, nu=24, nv=4, thick=0.007)


def bed_carved():
    """Matrimoni de caoba: capçal d'orelles amb roseta i garlandes tallades, columnes tornejades."""
    w = 0.78
    for y, h in ((1.0, 1.28), (-1.0, 0.74)):
        for s in (-1, 1):
            box((0.088, 0.088, 0.30), (s * w, y, 0.32), MAH, 0.008)
            turn([(0, 0), (0.030, 0.0), (0.042, 0.035), (0.040, 0.075), (0.022, 0.10), (0.034, 0.125), (0.034, 0.18), (0, 0.18)], MAH, (s * w, y, 0), segs=12, smooth=2)
            hh = h - 0.47
            turn([(0.034, 0), (0.038, 0.015), (0.026, 0.04), (0.036, 0.09), (0.040, hh * 0.35), (0.031, hh * 0.72), (0.026, hh * 0.80), (0.039, hh * 0.84), (0.026, hh * 0.88), (0.036, hh * 0.95), (0.030, hh * 1.03), (0.012, hh * 1.07), (0.018, hh * 1.11), (0.0, hh * 1.17)],
                 MAH, (s * w, y, 0.47), segs=12, smooth=2)

    def head(x):
        t = abs(x) / w
        return 1.02 + 0.30 * (cos(pi * min(1, t / 0.62)) * 0.5 + 0.5) + 0.09 * max(0.0, sin(pi * max(0.0, (t - 0.62) / 0.38))) if t < 1 else 1.02
    arch(-0.755, 0.755, lambda x: 0.36, head, 1.0, 0.038, MAH, 30)
    tube([(x, 0.977, head(x) - 0.030) for x in [-0.73 + 1.46 * i / 36 for i in range(37)]], 0.017, MAH, 8)
    tube([(x, 0.980, head(x) - 0.085) for x in [-0.70 + 1.40 * i / 36 for i in range(37)]], 0.006, "MAT_FnBurl", 6)
    arch(-0.64, 0.64, lambda x: 0.52, lambda x: head(x) * 0.62 + 0.275, 0.985, 0.020, "MAT_FnBurl", 28)
    # Roseta, palmeta i garlandes
    for i in range(10):
        petal(0, 1.185, tau * i / 10, 0.062, 0.015, 0.979, MAH)
    ball(0.017, (0, 0.972, 1.185), MAH, (1, 0.7, 1), 12)
    for m in (-1, 1):
        for i in range(4):
            x = 0.085 + 0.075 * i
            petal(m * x, head(x) - 0.125 - 0.004 * i, (pi if m < 0 else 0) + m * (0.5 - 0.35 * i + (0.5 if i % 2 else -0.2)), 0.092 - 0.006 * i, 0.017, 0.981, MAH)
        tube([(m * 0.07, 0.979, 1.17), (m * 0.22, 0.979, head(0.22) - 0.125), (m * 0.40, 0.979, head(0.40) - 0.120), (m * 0.55, 0.979, head(0.55) - 0.13)], 0.007, MAH, 6, 5)
    arch(-0.755, 0.755, lambda x: 0.30, lambda x: 0.56 + 0.10 * cos(x / 0.755 * pi / 2), -1.0, 0.034, MAH, 24)
    tube([(x, -1.0, 0.565 + 0.10 * cos(x / 0.755 * pi / 2)) for x in [-0.74 + 1.48 * i / 24 for i in range(25)]], 0.024, MAH, 8)
    for x, ww in ((-0.48, 0.38), (0.0, 0.46), (0.48, 0.38)):
        box((ww, 0.014, 0.15), (x, -1.0185, 0.445), "MAT_FnBurl", 0.006)
    for s in (-1, 1):
        box((0.030, 1.93, 0.16), (s * 0.765, 0, 0.345), MAH, 0.006)
    slats(1.51, 1.9, 0.342)
    cushion((1.50, 1.90, 0.20), (0, 0, 0.455), TICK, 0.10, r=0.05, wrinkle=0.006, n=9, sag=0.012)
    for s in (-1, 1):
        cushion((0.68, 0.42, 0.15), (s * 0.36, 0.71, 0.645), "MAT_FnLinen", 0.7, (0.22, 0, -0.04 * s), 0.07, 0.014, 9, seed=8 + s)
    cover(0.752, 0.42, -0.94, 0.590, 0.21, "MAT_FnVelvetGreen", 4, nu=18, nv=12, thick=0.016)
    cover(0.756, 0.52, 0.27, 0.612, 0.15, "MAT_FnLinen", 7, nu=24, nv=4, thick=0.007)
    cover(0.768, -0.42, -0.80, 0.612, 0.17, "MAT_RvSilkGold", 9, nu=24, nv=6, thick=0.012, skew=0.06)


def bed_unmade():
    """Individual de pi amb la manta que rellisca fins a terra i el coixí mig caigut."""
    w = 0.47
    for y, h in ((0.98, 0.92), (-0.98, 0.52)):
        for s in (-1, 1):
            box((0.058, 0.058, h), (s * w, y, h / 2), PINE, 0.008)
            turn([(0.018, -0.004), (0.020, 0.006), (0.030, 0.020), (0.026, 0.040), (0.0, 0.050)], PINE, (s * w, y, h), segs=14, smooth=2)
        n = 3 if y > 0 else 1
        for i in range(n):
            arch(-w, w, lambda x, i=i, h=h: h - 0.115 - 0.135 * i, lambda x, i=i, h=h: h - 0.030 - 0.135 * i + 0.020 * cos(x / w * pi / 2), y, 0.022, PINE, 12)
        box((2 * w, 0.024, 0.11), (0, y, 0.29), PINE, 0.004)
    for s in (-1, 1):
        box((0.026, 1.93, 0.12), (s * 0.465, 0, 0.285), PINE, 0.005)
    slats(0.90, 1.9, 0.300)
    cushion((0.90, 1.90, 0.15), (0, 0, 0.385), TICK, 0.10, r=0.045, wrinkle=0.008, n=12, sag=0.03)
    cover(0.455, 0.93, -0.94, 0.474, 0.085, SHEET, 12, nu=26, nv=30, thick=0.006, rumple=0.030, left=0.13)
    cushion((0.58, 0.38, 0.13), (-0.10, 0.70, 0.555), SHEET, 0.8, (0.12, -0.10, 0.45), 0.062, 0.018, 12, seed=5, sag=0.03)
    # Manta: feta un gurruny a la vora i vessada per terra
    lay([(-0.22, 0.51), (-0.02, 0.60), (0.18, 0.55), (0.40, 0.56), (0.52, 0.50), (0.56, 0.28), (0.60, 0.07), (0.72, 0.022), (0.98, 0.018)],
        -0.80, 0.18, WOOL, 0.045, 3, 40, 26, 0.012, freq=17, wave=0.16, pinch=0.18)
    lay([(-0.40, 0.505), (-0.22, 0.60), (0.02, 0.64), (0.22, 0.60), (0.34, 0.55)], -0.86, -0.18, "MAT_FnLinen", 0.035, 9, 18, 18, 0.007, freq=21, wave=0.12)


def bunk_wood():
    """Llitera de pi amb escala, barana i baix fet una cova amb una manta penjada."""
    w, ln = 0.46, 0.98
    for s in (-1, 1):
        for y in (-ln, ln):
            box((0.066, 0.066, 1.62), (s * w, y, 0.81), PINE, 0.009)
            turn([(0.026, -0.004), (0.028, 0.004), (0.032, 0.014), (0.024, 0.028), (0, 0.034)], PINE, (s * w, y, 1.62), segs=14, smooth=2)
            for z in (0.33, 1.17):
                cyl(0.009, 0.004, (s * (w + 0.034), y, z), IRON, (0, pi / 2, 0), 10)
        for z in (0.33, 1.17):
            box((0.026, 2 * ln - 0.02, 0.125), (s * (w + 0.010), 0, z), PINE, 0.005)
    for y in (-ln, ln):
        for z, h in ((0.33, 0.12), (0.62, 0.075), (0.80, 0.075), (1.17, 0.12), (1.40, 0.075), (1.55, 0.075)):
            box((2 * w - 0.02, 0.024, h), (0, y, z), PINE, 0.005)
    for z in (0.335, 1.175):
        slats(2 * w - 0.02, 1.92, z, 10)
    for z in (1.38, 1.52):
        box((0.022, 2 * ln - 0.02, 0.07), (-w, 0, z), PINE, 0.005)
        box((0.022, 1.32, 0.07), (w, 0.32, z), PINE, 0.005)
    box((0.045, 0.045, 0.46), (w - 0.002, -0.345, 1.36), PINE, 0.006)
    # Escala recolzada al costat
    for y in (-0.86, -0.46):
        bar((w + 0.17, y, 0.004), (w + 0.030, y, 1.58), 0.030, 0.052, PINE, 0.005)
    for i in range(5):
        t = 0.15 + 0.165 * i
        cyl(0.015, 0.40, (w + 0.17 - 0.14 * t, -0.66, 1.58 * t), PINE, (pi / 2, 0, 0), 12)
    for z, m, k in ((0.415, TICK, 1), (1.255, TICK, 4)):
        cushion((0.86, 1.88, 0.13), (0, 0, z), m, 0.10, r=0.045, wrinkle=0.007, n=10, sag=0.015, seed=k)
    cushion((0.55, 0.36, 0.12), (0, 0.70, 0.545), SHEET, 0.7, (0.1, 0, 0.1), 0.058, 0.013, 10, seed=2)
    cushion((0.55, 0.36, 0.12), (0.02, 0.70, 1.385), SHEET, 0.7, (0.12, 0, -0.08), 0.058, 0.013, 10, seed=7)
    cover(0.425, 0.42, -0.90, 0.500, 0.05, "MAT_RvCanvasRed", 3, nu=20, nv=20, left=0.04, rumple=0.022)
    cover(0.420, 0.30, -0.90, 1.340, 0.02, "MAT_FnCheck", 6, nu=20, nv=20, left=0.02, rumple=0.020)
    # Manta penjada de la llitera de dalt, a l'altra banda de l'escala
    lay([(0.30, 1.345), (0.42, 1.350), (0.462, 1.30), (0.505, 1.23), (0.512, 1.05), (0.515, 0.74)], -0.16, 0.86, "MAT_RvCanvasSand", 0.030, 5, 22, 30, 0.006, freq=24, wave=0.03)


def bunk_army():
    """Quarter: tub amb creueres, somier de malla, matalàs plegat a dalt i petate penjat."""
    w, ln, m = 0.42, 0.96, "MAT_RvPaintOlive"
    for y in (-ln, ln):
        for z0, z1 in ((0.005, 0.885), (0.885, 1.72)):
            pipe([(-w, y, z0), (-w, y, z1), (w, y, z1), (w, y, z0)], 0.017, m, 0.07 if z0 > 0.1 else 0.001, 12, 4)
        for x in (-0.21, 0.0, 0.21):
            for z0, z1 in ((0.42, 0.885), (1.24, 1.72)):
                tube([(x, y, z0), (x, y, z1)], 0.007, m, 6)
        for z in (0.42, 1.24):
            tube([(-w, y, z), (w, y, z)], 0.012, m, 8)
        for s in (-1, 1):
            ring(0.0185, 0.006, (s * w, y, 0.90), STEEL, a=14, b=6)
            turn([(0, 0), (0.024, 0), (0.024, 0.03), (0.019, 0.04), (0, 0.04)], "MAT_FnRubber", (s * w, y, 0), segs=14)
    for z in (0.42, 1.24):
        for s in (-1, 1):
            box((0.036, 2 * ln - 0.03, 0.036), (s * w, 0, z), m, 0.003)
            box((0.004, 0.05, 0.09), (s * (w + 0.0195), ln - 0.05, z), STEEL, 0.001)
        for i in range(13):
            y = -0.87 + 0.145 * i
            tube([(-w, y, z + 0.004), (0, y, z - 0.012), (w, y, z + 0.004)], 0.0032, STEEL, 5, 3)
        for x in (-0.28, -0.14, 0.0, 0.14, 0.28):
            tube([(x, -ln, z + 0.002), (x, 0, z - 0.018), (x, ln, z + 0.002)], 0.0032, STEEL, 5, 3)
    tube([(w + 0.018, -ln + 0.01, 0.44), (w + 0.018, 0.28, 1.21)], 0.006, m, 6)
    cushion((0.80, 1.86, 0.11), (0, 0, 0.480), TICK, 0.08, r=0.04, wrinkle=0.006, n=10, sag=0.015)
    cushion((0.52, 0.32, 0.10), (0, 0.72, 0.590), SHEET, 0.7, (0.06, 0, 0.02), 0.05, 0.010, 10, seed=4)
    cover(0.402, 0.48, -0.90, 0.553, 0.12, "MAT_RvCanvasOlive", 3, nu=24, nv=18, rumple=0.006, thick=0.008)
    cover(0.408, 0.56, 0.36, 0.563, 0.10, SHEET, 6, nu=24, nv=5, rumple=0.005, thick=0.006)
    # A dalt: matalàs doblegat per la meitat i manta plegada
    band([(-0.10 + 0.0, 1.310), (0.45, 1.312), (0.72, 1.320), (0.83, 1.372), (0.72, 1.424), (0.42, 1.432), (0.02, 1.436)], 0.78, 0.098, TICK, 5)
    top = folded(0.0, 0.38, 1.487, 0.50, 0.34, ["MAT_RvCanvasOlive", SHEET, "MAT_RvCanvasOlive"], 0.034)
    cushion((0.44, 0.28, 0.09), (0.0, 0.38, top + 0.040), TICK, 0.6, r=0.045, wrinkle=0.01, n=8)
    # Petate penjat del travesser dels peus
    with group((0.10, -ln - 0.150, 0)):
        rings = []
        for z, r in ((0.735, 0.05), (0.728, 0.10), (0.755, 0.135), (0.84, 0.148), (0.96, 0.140), (1.08, 0.146), (1.20, 0.134), (1.31, 0.118), (1.37, 0.085), (1.40, 0.040), (1.415, 0.030), (1.445, 0.050), (1.47, 0.062), (1.468, 0.02)):
            ring_ = []
            for j in range(24):
                a = tau * j / 24
                k = 1 + 0.16 * nz(cos(a) * 1.8, sin(a) * 1.8, z * 6) + (0.16 * sin(a * 7) if z > 1.36 else 0.0)
                ring_.append((r * k * cos(a) + 0.012 * sin(z * 9), r * k * sin(a) * 0.92, z))
            rings.append(ring_)
        o = loft(rings, "Petate", "MAT_RvCanvasSand")
        L._shade(o, 80)
        add(o)
        ring(0.034, 0.007, (0, 0, 1.415), "MAT_RvRope", a=16, b=6)
        pipe([(0.0, 0.030, 1.42), (0.0, 0.10, 1.60), (0.0, 0.150, 1.744), (0.0, 0.180, 1.70), (0.0, 0.140, 1.60), (0.0, 0.040, 1.42)], 0.006, "MAT_RvRope", 0.03, 6, 3)
        lay([(-0.137, 1.30), (-0.165, 1.10), (-0.152, 0.86)], -0.022, 0.022, "MAT_FnLeather", 0.0, 1, 8, 2, 0.005, "y", wave=0.0)


def band(pts, w, t, mat, smooth=6, wrinkle=0.004):
    """Matalàs prim que segueix un camí (y, z), amb els cantells arrodonits."""
    from pilot_car import catmull
    path = catmull([Vector((a, b, 0)) for a, b in pts], smooth) if smooth else [Vector((a, b, 0)) for a, b in pts]
    sec, rings = [], []
    for j in range(20):
        a = tau * j / 20
        c, s = cos(a), sin(a)
        sec.append(((1 if c > 0 else -1) * abs(c) ** 0.28, (1 if s > 0 else -1) * abs(s) ** 0.7))
    for i, q in enumerate(path):
        d = (path[min(i + 1, len(path) - 1)] - path[max(0, i - 1)]).normalized()
        end = 0.72 if i in (0, len(path) - 1) else 1.0
        rings.append([(x * w / 2 * (0.985 if end < 1 else 1) + wrinkle * nz(i * 0.4, x * 3, s), q.x - d.y * s * t / 2 * end + wrinkle * nz(i, x * 5, 1), q.y + d.x * s * t / 2 * end) for x, s in sec])
    obj = loft(rings, "Matalas", mat)
    L._shade(obj, 80)
    return add(obj)


def crib():
    """Bressol de barrots amb el costat abaixat, rodes i mòbil sense joguines."""
    w, ln, m = 0.33, 0.62, "MAT_RvWoodWhite"
    for y in (-ln, ln):
        arch(-w, w, lambda x: 0.22, lambda x: 0.36, y, 0.022, m, 8)
        arch(-w, w, lambda x: 0.80, lambda x: 0.89 + 0.085 * cos(x / w * pi / 2) ** 2, y, 0.026, m, 18)
        for s in (-1, 1):
            turn([(0, 0.0), (0.017, 0.0), (0.022, 0.05), (0.018, 0.10), (0.024, 0.20), (0.024, 0.86), (0.016, 0.885), (0.025, 0.905), (0.022, 0.930), (0, 0.940)], m, (s * w, y, 0.082), segs=14)
            caster(s * w, y, 0.032, 0.095, 0.6 * s, STEEL)
        for i in range(5):
            x = -0.22 + 0.11 * i
            turn([(0.008, 0), (0.010, 0.10), (0.014, 0.22), (0.010, 0.34), (0.008, 0.46)], m, (x, y, 0.35), segs=10, smooth=2)
        petal(-0.004, 0.905, pi * 0.75, 0.05, 0.014, y - 0.012, "MAT_RvPaintPink")
        petal(0.004, 0.905, pi * 0.25, 0.05, 0.014, y - 0.012, "MAT_RvPaintPink")
    for s, dz in ((-1, 0.0), (1, -0.20)):
        for z in (0.30, 0.86):
            box((0.024, 2 * ln - 0.05, 0.040), (s * (w + (0.030 if s > 0 else 0)), 0, z + dz), m, 0.008)
        for i in range(12):
            tube([(s * (w + (0.030 if s > 0 else 0)), -0.55 + 0.10 * i, 0.30 + dz), (s * (w + (0.030 if s > 0 else 0)), -0.55 + 0.10 * i, 0.86 + dz)], 0.0075, m, 8)
    for y in (-ln, ln):  # guies d'acer del costat mòbil
        tube([(w + 0.030, y * 0.975, 0.07), (w + 0.030, y * 0.975, 0.93)], 0.005, STEEL, 6)
        tube([(w, y, 0.93), (w + 0.030, y * 0.975, 0.93)], 0.004, STEEL, 6)
        tube([(w, y, 0.085), (w + 0.030, y * 0.975, 0.075)], 0.004, STEEL, 6)
    slats(0.64, 1.22, 0.335, 7, m)
    cushion((0.60, 1.18, 0.09), (0, 0, 0.392), TICK, 0.10, r=0.035, wrinkle=0.005, n=9, sag=0.015)
    cushion((0.34, 0.24, 0.07), (0, 0.42, 0.475), SHEET, 0.7, (0.08, 0, 0.1), 0.034, 0.008, 8)
    lay([(-0.27, 0.456), (-0.05, 0.470), (0.18, 0.462), (0.285, 0.47)], -0.52, 0.18, "MAT_RvKnitGrey", 0.022, 4, 16, 18, 0.008, freq=19, wave=0.08)


def mattress_floor():
    """Jaç a terra: dos matalassos, coixins, mantes i una espelma en una llauna."""
    cushion((1.35, 1.90, 0.17), (0, 0, 0.088), TICK, 0.06, r=0.05, wrinkle=0.010, n=12, piping="MAT_FnBookBlue", sag=0.03)
    for x, y in ((-0.3, 0.3), (0.3, 0.3), (-0.3, -0.35), (0.3, -0.35), (0, 0)):
        cyl(0.012, 0.004, (x, y, 0.169), SHEET, segs=10)
    cushion((0.62, 0.40, 0.13), (-0.28, 0.66, 0.240), "MAT_FnLinen", 0.8, (0.1, 0.05, 0.22), 0.062, 0.016, 12, seed=2, sag=0.03)
    cushion((0.44, 0.44, 0.13), (0.34, 0.62, 0.240), "MAT_RvCordOrange", 0.8, (0.1, 0.0, -0.5), 0.05, 0.012, 10, seed=5)
    lay([(-0.52, 0.185), (-0.2, 0.20), (0.15, 0.215), (0.45, 0.205), (0.66, 0.185), (0.74, 0.08), (0.86, 0.016), (1.02, 0.014)], -0.86, 0.22, WOOL, 0.050, 7, 36, 26, 0.012, freq=15, wave=0.16)
    lay([(-0.98, 0.014), (-0.82, 0.018), (-0.71, 0.09), (-0.62, 0.195), (-0.36, 0.225), (-0.06, 0.28), (0.16, 0.275)], -0.80, -0.08, "MAT_RvBurlap", 0.040, 11, 28, 20, 0.010, freq=18, wave=0.12)
    with group((0.88, 0.62, 0)):
        turn([(0, 0.004), (0.036, 0.0), (0.037, 0.002), (0.037, 0.108), (0.0385, 0.110), (0.035, 0.110), (0.034, 0.05), (0, 0.05)], "MAT_FnZinc", segs=20)
        turn([(0, 0.05), (0.021, 0.05), (0.022, 0.150), (0.017, 0.158), (0.008, 0.152), (0, 0.152)], "MAT_RvWax", segs=14)
        tube([(0, 0, 0.150), (0.002, 0, 0.162), (0.005, 0, 0.168)], 0.0015, "MAT_FnInk", 5)
    bottle(0.80, 0.80, 0.0, 0.036, 0.29, "MAT_FnGlassGreen", tag=False)
    with group((0.92, 0.36, 0), (0, 0, 0.5)):
        for i, m in enumerate(("MAT_FnBookRed", "MAT_FnBookTan")):
            box((0.15, 0.21, 0.030), (0.01 * i, 0, 0.0155 + 0.031 * i), m, 0.003, (0, 0, 0.3 * i))
            box((0.143, 0.212, 0.022), (0.01 * i + 0.004, 0, 0.0155 + 0.031 * i), "MAT_FnPaper", 0.0, (0, 0, 0.3 * i))
    settle()


def mattress_rolled():
    """Matalàs enrotllat i lligat amb corda, amb la punta despenjada."""
    t, r0 = 0.092, 0.050
    pts = []
    for i in range(46):
        a = i / 45 * tau * 2.35
        r = r0 + t * 1.03 * a / tau
        pts.append((r * cos(a + 0.35), r * sin(a + 0.35)))
    low = min(z for _, z in pts) - t / 2
    pts = [(y, z - low + 0.002) for y, z in pts]
    y1, z1 = pts[-1]
    band(pts + [(y1 - 0.05, z1 + 0.075), (y1 - 0.12, z1 + 0.13)] if False else pts, 0.88, t, TICK, 0, 0.006)
    cy, cz = sum(p[0] for p in pts[-20:]) / 20, 0.0
    rr = [((y ** 2 + (z + low - 0.002) ** 2) ** 0.5) for y, z in pts[-20:]]
    for x in (-0.25, 0.24):
        loop = [(x + 0.012 * sin(k * 1.7), (rr[k] + t / 2 + 0.004) * cos((26 + k) / 45 * tau * 2.35 + 0.35), (rr[k] + t / 2 + 0.004) * sin((26 + k) / 45 * tau * 2.35 + 0.35) - low + 0.006) for k in range(20)]
        tube([(a, b, max(0.008, c)) for a, b, c in loop] + [(loop[0][0], loop[0][1], max(0.008, loop[0][2]))], 0.0065, "MAT_RvRope", 7, 2)
        q = loop[14]
        for s in (-1, 1):
            tube([(q[0], q[1], q[2]), (q[0] + s * 0.03, q[1] - 0.03, q[2] + 0.012), (q[0] + s * 0.05, q[1] - 0.05, q[2] - 0.05)], 0.005, "MAT_RvRope", 6, 3)
        ball(0.013, (q[0], q[1] - 0.004, q[2] + 0.003), "MAT_RvRope", segs=8)
    _ = (cy, cz)


def cot():
    """Catre plegable: potes en X de fusta, lona cosida amb sagna i manta doblegada."""
    z, w, ln = 0.44, 0.335, 0.95
    for s in (-1, 1):
        box((0.038, 2 * ln, 0.030), (s * w, 0, z), "MAT_RvBirch", 0.009)
        for y in (-ln, ln):
            box((0.042, 0.030, 0.034), (s * w, y, z), STEEL, 0.004)
    for i, y in enumerate((-0.72, 0.0, 0.72)):
        for s, dy in ((-1, -0.014), (1, 0.014)):
            bar((s * -0.30, y + dy, 0.004), (s * w * 0.98, y + dy, z - 0.010), 0.024, 0.036, "MAT_RvBirch", 0.004)
        cyl(0.007, 0.070, (0, y, (z - 0.006) / 2), STEEL, (pi / 2, 0, 0), 10)
        for s in (-1, 1):
            cyl(0.005, 0.045, (s * w * 0.94, y, z - 0.028), STEEL, (pi / 2, 0, 0), 8)
    tube([(-0.28, -0.72, 0.03), (-0.28, 0.72, 0.03)], 0.009, "MAT_RvBirch", 8)
    tube([(0.28, -0.72, 0.03), (0.28, 0.72, 0.03)], 0.009, "MAT_RvBirch", 8)

    def canvas(u, v):
        x = (u - 0.5) * 2
        y = (v - 0.5) * 2 * (ln - 0.05)
        sag = 0.045 * (1 - x * x) * (0.7 + 0.3 * sin(v * pi * 3) ** 2)
        if abs(x) > 0.9:
            return (1 if x > 0 else -1) * (w + 0.024), y, z + 0.022 - (abs(x) - 0.9) * 0.42
        return x / 0.9 * (w + 0.012), y, z + 0.021 - sag
    sheet(canvas, 20, 18, 0.005, "MAT_RvCanvasOlive")
    for s in (-1, 1):
        for i in range(11):
            cyl(0.005, 0.003, (s * (w + 0.0275), -0.85 + 0.17 * i, z - 0.004), BRASS, (0, pi / 2, 0), 8)
    cushion((0.48, 0.28, 0.09), (0, 0.74, 0.485), "MAT_RvCanvasSand", 0.7, (0.05, 0, 0.06), 0.044, 0.010, 8)
    folded(0.02, -0.66, 0.432, 0.44, 0.34, [WOOL, "MAT_RvKnitGrey"], 0.040, 3)
    settle()


def _bag(y, w, h, k=1.0):
    return [(w * cos(tau * j / 26) * k, y, max(0.006, h * 0.44 + h * 0.56 * sin(tau * j / 26))) for j in range(26)]


def sleeping_bag():
    """Sac de dormir de mòmia, estès i amb la solapa oberta."""
    rings = []
    for i in range(41):
        t = i / 40
        y = 0.62 - 1.62 * t
        w = 0.39 * (1 - 0.42 * t ** 1.6) * (1 if t < 0.95 else 0.86 if t < 0.99 else 0.62)
        if t < 0.05:
            w *= 0.93
        quilt = 0.80 + 0.20 * abs(sin(t * pi * 10))
        h = 0.125 * quilt * (0.7 if t < 0.02 or t > 0.98 else 1) * (1 + 0.25 * nz(t * 5, 1.0, 2.0))
        rings.append([(x + 0.05 * sin(t * 2.6), yy, z + (0.010 * nz(x * 7, yy * 7, 1) if z > 0.02 else 0)) for x, yy, z in _bag(y, w, h)])
    o = loft(rings, "Sac", "MAT_RvCanvasBlue")
    L._shade(o, 80)
    add(o)
    # Folre taronja: boca i solapa girada
    lay([(-0.375, 0.075), (-0.30, 0.118), (-0.05, 0.140), (0.16, 0.140), (0.31, 0.120), (0.385, 0.080), (0.41, 0.035)], 0.10, 0.54, "MAT_RvCordOrange", 0.014, 3, 22, 14, 0.014, freq=14, wave=0.09)
    sheet(lambda u, v: (0.41 * cos(pi * u) * (1 - 0.25 * v) , 0.56 + 0.40 * sin(pi * u) * v + 0.02 * nz(u * 4, v * 3, 2), 0.026 + 0.055 * (sin(pi * u) ** 0.6) * v ** 3 + 0.012 * abs(sin(u * 20))), 28, 10, 0.022, "MAT_RvCanvasBlue")
    cushion((0.40, 0.26, 0.08), (0.0, 0.74, 0.085), "MAT_FnLinen", 0.8, (0.1, 0, 0.15), 0.04, 0.010, 8)
    tube([(0.375, 0.42, 0.075), (0.392, 0.10, 0.074), (0.365, -0.30, 0.070)], 0.004, BRASS, 6, 5)


def sleeping_bag_rolled():
    """Sac enrotllat amb dues corretges de cuir i la nansa."""
    rings = []
    for x, r in ((-0.235, 0.060), (-0.228, 0.095), (-0.20, 0.118), (-0.15, 0.108), (-0.09, 0.124), (0, 0.128), (0.09, 0.124), (0.15, 0.107), (0.20, 0.119), (0.228, 0.096), (0.235, 0.060)):
        rings.append([(x, r * cos(tau * j / 26) * 1.06, 0.124 + r * sin(tau * j / 26) * (0.96 if sin(tau * j / 26) < 0 else 1) + 0.004 * nz(x * 9, j * 0.7, 1)) for j in range(26)])
    o = loft(rings, "Rotlle", "MAT_RvCanvasOlive")
    L._shade(o, 80)
    add(o)
    for s in (-1, 1):  # espiral visible als caps
        tube([(s * 0.236, y, 0.124 + z) for y, z in spiral_pts()], 0.0065, "MAT_FnBookTan", 6)
        ring(0.1115, 0.004, (s * 0.15, 0, 0.124), "MAT_FnLeather", (0, pi / 2, 0), 28, 6)
        box((0.026, 0.008, 0.034), (s * 0.15, -0.1165, 0.135), BRASS, 0.003)
    pipe([(-0.15, 0.0, 0.234), (-0.10, 0, 0.285), (0.10, 0, 0.285), (0.15, 0, 0.234)], 0.009, "MAT_FnLeather", 0.05, 8, 4)


def spiral_pts():
    from res_dormitori_lib import spiral
    return spiral(0, 0, 0.088, 0.4, 2.6, 34, 0.15)


ASSETS = {
    "RV_BedWroughtIron": (bed_wrought, "Llit de matrimoni petit de ferro forjat amb volutes i vànova de ganxet", "terra", ["casa", "dormitori", "poble"]),
    "RV_BedCarvedDouble": (bed_carved, "Llit de matrimoni de caoba amb capçal tallat i cobrellit de vellut", "terra", ["casa", "dormitori", "mansio", "ric"]),
    "RV_BedSingleUnmade": (bed_unmade, "Llit individual de pi desfet, amb la manta fins a terra", "terra", ["casa", "dormitori", "motel", "abandonat"]),
    "RV_BunkBedWood": (bunk_wood, "Llitera de fusta amb escala i una manta penjada", "terra", ["casa", "dormitori", "infantil", "refugi"]),
    "RV_BunkBedArmy": (bunk_army, "Llitera metàl·lica de quarter amb petate", "terra", ["quarter", "bunker", "refugi", "dormitori"]),
    "RV_CribBars": (crib, "Bressol de barrots amb el costat abaixat", "terra", ["casa", "dormitori", "infantil", "hospital"]),
    "RV_MattressFloorBed": (mattress_floor, "Matalàs a terra amb mantes, llibres i espelma", "terra", ["refugi", "abandonat", "casa", "campament"]),
    "RV_MattressRolled": (mattress_rolled, "Matalàs enrotllat i lligat amb corda", "terra", ["magatzem", "casa", "quarter", "refugi"]),
    "RV_CotFolding": (cot, "Catre plegable de lona amb manta", "terra", ["campament", "quarter", "refugi", "bunker"]),
    "RV_SleepingBag": (sleeping_bag, "Sac de dormir estès amb la solapa oberta", "terra", ["campament", "refugi", "abandonat"]),
    "RV_SleepingBagRolled": (sleeping_bag_rolled, "Sac de dormir enrotllat amb corretges", "terra", ["campament", "refugi", "magatzem"]),
}
_ = (heap, oval, random)
