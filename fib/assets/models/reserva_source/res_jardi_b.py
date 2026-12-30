"""Construccions de jardí i d'hort: pou, font, estàtues, bardisses, rosers i hort."""
from math import cos, pi, sin, tau

from mathutils import Vector

import mansion_builder_lib as L
from furn_lib import add, bar, box, cyl, group, pipe, ring, turn
from pilot_car import loft
from res_plantes_lib import (BARK, BROWN, DARK, DRY, GREEN, GREYWOOD, MOSS, OLIVE, PINK, RED, SOIL, STRAW, UP, WHITE, YELLOW, YOUNG, Geo, V, polar)

FAMILY = "natura"
IRON, RUST, PINE, STEEL, LEAF = "MAT_FnIron", "MAT_FnRust", "MAT_FnPine", "MAT_FnSteel", "MAT_FnLeaf"
LIME, STONE, WATER = "MAT_FnLimestone", "MAT_RvSandstone", "MAT_RvWater"


def beehive():
    """Rusc de caixes amb la tapa de zinc una mica girada i abelles a la piquera."""
    g = Geo(91)
    for x, y in ((-0.19, -0.17), (0.19, -0.17), (-0.19, 0.19), (0.19, 0.19)):
        with group((x, y, 0), (0.10 * (1 if y > 0 else -1), -0.10 * (1 if x > 0 else -1), 0)):
            box((0.045, 0.045, 0.27), (0, 0, 0.133), GREYWOOD, 0.004)
    box((0.50, 0.60, 0.030), (0, -0.03, 0.272), GREYWOOD, 0.004)
    with group((0, -0.335, 0.278), (0.42, 0, 0)):
        box((0.40, 0.13, 0.014), (0, -0.045, 0), GREYWOOD, 0.003)
    z = 0.287
    for k, (h, m, rot) in enumerate(((0.25, "MAT_RvWoodWhite", 0.0), (0.25, "MAT_RvWoodWhite", 0.012), (0.15, "MAT_RvWoodBlue", -0.02))):
        with group((0, 0, z), (0, 0, rot)):
            w, d, t = 0.42, 0.50, 0.022
            low = 0.022 if k == 0 else 0.0
            box((w, t, h - 0.003 - low), (0, -d / 2 + t / 2, (h + low) / 2), m, 0.003)
            box((w, t, h - 0.003), (0, d / 2 - t / 2, h / 2), m, 0.003)
            for s in (-1, 1):
                box((t, d - 2 * t + 0.004, h - 0.006), (s * (w - t) / 2, 0, h / 2), m, 0.003)
                box((0.018, 0.17, 0.026), (s * (w / 2 + 0.007), 0, h * 0.70), m, 0.005)
            for i in range(5):  # encaixos de cua d'oreneta a la cantonada
                for s in (-1, 1):
                    box((t * 0.9, 0.003, h / 11), (s * (w / 2 - t / 2), -d / 2 - 0.0002, h * (0.12 + 0.19 * i)), GREYWOOD, 0.0)
            box((0.13, 0.016, 0.022), (0, -d / 2 - 0.006, h * 0.70), m, 0.004)
        z += h
    box((0.37, 0.44, 0.01), (0, 0, 0.292), "MAT_FnShadow", 0.0)
    with group((0.012, 0.0, z), (0.02, -0.025, 0.09)):
        box((0.47, 0.55, 0.060), (0, 0, 0.034), "MAT_RvGalvanized", 0.008)
        box((0.452, 0.532, 0.020), (0, 0, 0.004), GREYWOOD, 0.003)
    g.rock((0.05, 0.05, z + 0.058), (0.10, 0.075, 0.06), 14, 14, 9)
    for i in range(16):  # abelles
        a = g.u(0, tau)
        p = V(g.u(-0.15, 0.15), -0.275 - g.u(0.0, 0.11), 0) if i < 10 else V(g.u(-0.16, 0.16), -0.2565, g.u(0.33, 0.44))
        if i < 10:
            p.z = 0.2915 + (p.y + 0.30) * 0.44 if p.y < -0.30 else 0.292
            p.z = 0.278 + (p.y + 0.335) * 0.44 + 0.012
        n = UP if i < 10 else V(0, -1, 0)
        d = polar(a) if i < 10 else V(cos(a), 0, sin(a))
        g.blob("MAT_RvFruitOrange", p + n * 0.003, (0.0038, 0.0038, 0.0065), 6, 5, None, d)
        g.blob("MAT_FnInk", p + n * 0.003 + d * 0.0055, (0.0034, 0.0034, 0.0035), 5, 4)
        for s in (-1, 1):
            g.leaf("MAT_RvFlowerWhite", p + n * 0.005, -d + d.cross(n) * 0.6 * s, n, 0.011, 0.004, 0.1, 0)
    for i in range(34):
        a = g.u(0, tau)
        g.grass(g.pick(GREEN, YOUNG, STRAW), V(cos(a) * 0.23, sin(a) * 0.24, 0), a, g.u(0.12, 0.26), 0.007, segs=3)
    g.done(60)


def _ashlar(g, r, z, h, n, depth, off, mat, jitter=0.012):
    """Filada de carreus corbats d'un brocal rodó."""
    for i in range(n):
        a0 = tau * (i + off) / n + 0.010
        a1 = tau * (i + 1 + off) / n - 0.010
        dr = g.u(-jitter, jitter)
        rows = []
        for k, (f, e) in enumerate(((0.0, 0.012), (0.12, 0.0), (0.88, 0.0), (1.0, 0.012))):
            ring_ = []
            for j in range(4):
                a = a0 + (a1 - a0) * j / 3
                ring_.append(polar(a, 0, r + dr - e + 0.008 * sin(j * 2.1 + i)) + UP * (z + h * f * 0.985))
            for j in range(3, -1, -1):
                a = a0 + (a1 - a0) * j / 3
                ring_.append(polar(a, 0, r - depth) + UP * (z + h * f * 0.985))
            rows.append(ring_)
        obj = loft(rows, "Carreu", mat)
        L._shade(obj, 35)
        add(obj)


def well():
    """Pou de brocal rodó amb arc de ferro, corriola, corda i galleda."""
    g = Geo(92)
    for k in range(4):
        _ashlar(g, 0.60, 0.17 * k, 0.17, 11, 0.16, 0.5 * (k % 2) + 0.13 * k, STONE if k % 2 else LIME)
    g.hoop("MAT_RvConcreteDark", [(0.452, 0.004), (0.575, 0.004), (0.575, 0.675), (0.452, 0.675)], 36)
    g.hoop(LIME, [(0.41, 0.672), (0.655, 0.672), (0.668, 0.685), (0.668, 0.745), (0.655, 0.762), (0.44, 0.770), (0.412, 0.755)], 44)
    cyl(0.455, 0.02, (0, 0, 0.13), "MAT_FnShadow", segs=30)
    cyl(0.449, 0.008, (0, 0, 0.19), WATER, segs=30)
    for s in (-1, 1):
        pipe([(s * 0.535, 0, 0.70), (s * 0.535, 0, 1.55), (s * 0.42, 0, 1.98), (s * 0.14, 0, 2.17), (0, 0, 2.185)], 0.019, IRON, 0.28, 10, 6)
        turn([(0, 0), (0.046, 0), (0.046, 0.010), (0.028, 0.022), (0.022, 0.05), (0, 0.05)], IRON, (s * 0.535, 0, 0.766), segs=16)
        q = [(s * (0.505 - 0.10 * (1 - cos(a)) - 0.03 * a / 6), 0, 1.60 + 0.10 * sin(a) * (1 - a / 9)) for a in (i * 0.42 for i in range(14))]
        pipe(q, 0.008, IRON, 0, 7, 1)
    pipe([(0, 0, 2.18), (0, 0, 2.26), (0.03, 0, 2.30), (0, 0, 2.35), (-0.03, 0, 2.30), (0, 0, 2.26)], 0.008, IRON, 0.02, 7)
    ring(0.026, 0.006, (0, 0, 2.140), IRON, (pi / 2, 0, 0), 18, 7)
    with group((0, 0, 1.985)):  # corriola
        turn([(0, -0.020), (0.095, -0.020), (0.098, -0.014), (0.080, -0.004), (0.080, 0.004), (0.098, 0.014), (0.095, 0.020), (0, 0.020)], RUST, (0, 0, 0), (pi / 2, 0, 0), segs=28)
        for y in (-0.029, 0.029):
            pipe([(0, y, -0.02), (0, y, 0.09), (0, 0, 0.128)], 0.0065, IRON, 0.02, 7)
        cyl(0.010, 0.085, (0, 0, 0), STEEL, (pi / 2, 0, 0), 10)
    rope = "MAT_RvRope"
    pipe([(0.085, 0, 1.985), (0.085, 0, 1.085)], 0.0085, rope, 0, 7)
    pipe([(0.085 * cos(a), 0, 1.985 + 0.0865 * sin(a)) for a in (pi * i / 10 for i in range(11))], 0.0085, rope, 0, 7, 1)
    g.tube(rope, [(-0.085, 0, 1.985), (-0.10, 0.01, 1.4), (-0.28, 0.06, 0.95), (-0.52, 0.13, 0.785), (-0.66, 0.15, 0.70), (-0.70, 0.17, 0.40), (-0.73, 0.10, 0.03), (-0.88, -0.04, 0.012), (-0.95, -0.22, 0.012), (-0.80, -0.30, 0.012), (-0.74, -0.18, 0.022)], [0.0085] * 11, 7, smooth=4)
    # Galleda, penjada per la nansa.
    with group((0.085, 0, 0.800), (0.05, 0.04, 0.6)):
        turn([(0, 0.004), (0.090, 0.004), (0.095, 0.0), (0.098, 0.010), (0.122, 0.20), (0.127, 0.204), (0.127, 0.210), (0.118, 0.208), (0.094, 0.014), (0, 0.012)], "MAT_RvGalvanized", segs=28)
        for z, r in ((0.05, 0.1035), (0.165, 0.1185)):
            ring(r, 0.003, (0, 0, z), "MAT_RvGalvanized", a=28, b=6)
        pipe([(cos(a) * 0.126, 0, 0.190 + sin(a) * 0.098) for a in (pi * i / 12 for i in range(13))], 0.0045, STEEL, 0, 7, 1)
        for i in range(3):
            ring(0.0135, 0.007, (0, 0, 0.293 + 0.010 * i), rope, (0.3 * i, 0.2, 0), 12, 6)
    for i in range(24):
        a = g.u(1.5, 4.6)
        g.blob(MOSS, polar(a, 0, 0.605) + UP * g.u(0.0, 0.32), (g.u(0.05, 0.10), g.u(0.04, 0.08), 0.022), 8, 4, g.lumpy(2.5, 0.5, i), polar(a))
    for i in range(80):
        a = g.u(0, tau)
        g.grass(g.pick(GREEN, YOUNG, STRAW, OLIVE), polar(a, 0, g.u(0.60, 0.70)), a, g.u(0.10, 0.28), 0.008, segs=3)
    g.done(60)


def _petal_rim(prof, lobes, amp, mat, z=0.0, segs=48):
    """Copa tornejada amb el llavi gallonat."""
    top = max(b for _, b in prof)
    rings = []
    for r, h in prof:
        k = max(0.0, h / top) ** 2
        rings.append([(cos(a) * r * (1 + amp * k * abs(sin(a * lobes / 2))), sin(a) * r * (1 + amp * k * abs(sin(a * lobes / 2))), z + h) for a in (tau * j / segs for j in range(segs))])
    obj = loft(rings, "Copa", mat)
    L._shade(obj, 45)
    return add(obj)


def fountain():
    """Font de jardí de dues copes sobre un bassi vuitavat, amb verdet."""
    g = Geo(93)
    # Bassi: vuit costats amb motllura.
    rows = []
    for r, z in ((0.96, 0.0), (0.98, 0.03), (0.98, 0.07), (0.92, 0.10), (0.90, 0.13), (0.90, 0.30), (0.93, 0.34), (0.99, 0.36), (1.00, 0.385), (0.99, 0.41), (0.83, 0.415), (0.81, 0.40), (0.80, 0.10)):
        rows.append([polar(tau * (j + 0.5) / 8 + d, 0, r / cos(pi / 8) * (1.0 if d == 0 else 0.985)) + UP * z for j in range(8) for d in (-0.035, 0.035)])
    obj = loft(rows, "Bassi", LIME)
    L._shade(obj, 30)
    add(obj)
    for j in range(8):  # plafons
        a = tau * j / 8
        with group(polar(a, 0, 0.900) + UP * 0.215, (0, 0, a + pi / 2)):
            for s in (-1, 1):
                box((0.012, 0.018, 0.13), (s * 0.27, 0, 0), LIME, 0.004)
                box((0.54, 0.018, 0.012), (0, 0, s * 0.062), LIME, 0.004)
            turn([(0, 0.0), (0.035, 0.0), (0.040, 0.006), (0.030, 0.014), (0.012, 0.012), (0, 0.020)], LIME, (0, 0.004, 0), (pi / 2, 0, 0), segs=14)
    g.blob(WATER, (0, 0, 0.29), (0.852, 0.852, 0.006), 8, 4)
    turn([(0, 0.08), (0.26, 0.08), (0.27, 0.12), (0.22, 0.16), (0.21, 0.20), (0.15, 0.26), (0.105, 0.34), (0.09, 0.44), (0.105, 0.54), (0.15, 0.60), (0.155, 0.63), (0.115, 0.66), (0.10, 0.70), (0.13, 0.73), (0, 0.73)], LIME, segs=28, smooth=2)
    _petal_rim([(0.05, 0.0), (0.16, 0.012), (0.32, 0.055), (0.46, 0.125), (0.52, 0.175), (0.535, 0.190), (0.525, 0.200), (0.49, 0.185), (0.42, 0.135), (0.28, 0.075), (0.10, 0.045)], 14, 0.06, LIME, 0.715)
    g.blob(WATER, (0, 0, 0.872), (0.475, 0.475, 0.004), 28, 4)
    turn([(0, 0.74), (0.12, 0.74), (0.13, 0.78), (0.085, 0.83), (0.060, 0.93), (0.055, 1.02), (0.075, 1.10), (0.095, 1.125), (0.070, 1.15), (0.080, 1.18), (0, 1.18)], LIME, segs=24, smooth=2)
    _petal_rim([(0.03, 0.0), (0.10, 0.010), (0.19, 0.040), (0.265, 0.092), (0.290, 0.118), (0.285, 0.128), (0.255, 0.112), (0.18, 0.060), (0.06, 0.032)], 10, 0.06, LIME, 1.165)
    turn([(0, 1.18), (0.05, 1.18), (0.06, 1.22), (0.030, 1.26), (0.035, 1.30), (0.075, 1.36), (0.080, 1.40), (0.060, 1.46), (0.025, 1.51), (0.018, 1.54), (0, 1.55)], LIME, segs=20, smooth=2)
    for i in range(12):  # fulles de la pinya
        for k in range(3):
            a = tau * (i + 0.5 * k) / 12
            z = 1.335 + 0.045 * k
            r = (0.066, 0.079, 0.066)[k]
            g.leaf(LIME, polar(a, 0, r) + UP * z, UP + polar(a, 0, 0.5 - 0.5 * k), polar(a), 0.060, 0.040, 0.2, -0.1)
    for i in range(26):  # verdet per on regalimava
        a = g.u(0, tau)
        if i % 2:
            g.blob(MOSS, polar(a, 0, 0.905) + UP * g.u(0.0, 0.30), (g.u(0.04, 0.10), g.u(0.04, 0.09), 0.012), 8, 4, g.lumpy(2.5, 0.6, i), polar(a))
        else:
            g.blob(MOSS, polar(a, 0, g.u(0.84, 0.97)) + UP * 0.413, (g.u(0.03, 0.07), g.u(0.03, 0.05), 0.012), 8, 4, g.lumpy(2.5, 0.6, i))
    for i in range(9):  # nenúfars
        r, a = g.u(0.38, 0.74), g.u(0, tau)
        out = [(0.5 - 0.5 * cos(t), 0.5 * sin(t)) for t in (0.3 + (tau - 0.6) * k / 9 for k in range(10))]
        g.lobed(g.pick(GREEN, LEAF, OLIVE), polar(a, 0, r) + UP * (0.2985 + 0.0021 * i), polar(g.u(0, tau)), UP, out, g.u(0.09, 0.14), 0.02, 0.0, 0.015)
        if i == 0:
            g.flower(WHITE, polar(a, 0, r) + UP * 0.31, UP, 0.05, 9, YELLOW, 0.7, 0.4)
    g.done(60)


def bird_bath():
    """Abeurador d'ocells de pedra, amb un ocell de ferro a la vora."""
    g = Geo(94)
    turn([(0, 0), (0.185, 0), (0.19, 0.012), (0.19, 0.045), (0.165, 0.060), (0.135, 0.075), (0.125, 0.095), (0.070, 0.16), (0.055, 0.26), (0.050, 0.42), (0.056, 0.55), (0.075, 0.62), (0.105, 0.655), (0.10, 0.675), (0, 0.675)], LIME, segs=28, smooth=2)
    for i in range(8):
        a = tau * i / 8
        g.blade(LIME, [polar(a, 0, 0.115) + UP * 0.08, polar(a, 0, 0.076) + UP * 0.17, polar(a, 0, 0.062) + UP * 0.25, polar(a, 0, 0.085) + UP * 0.31], [0.075, 0.055, 0.035], polar(a), 0.10, -0.05)
    _petal_rim([(0.04, 0.0), (0.11, 0.008), (0.21, 0.038), (0.275, 0.080), (0.290, 0.098), (0.283, 0.110), (0.255, 0.092), (0.18, 0.056), (0.07, 0.040)], 12, 0.055, LIME, 0.665)
    g.blob(WATER, (0, 0, 0.740), (0.232, 0.232, 0.004), 28, 4)
    p = V(0.20, -0.195, 0.779)
    d = V(-0.75, 0.55, 0).normalized()
    g.blob(RUST, p + UP * 0.040, (0.027, 0.027, 0.052), 12, 8, lambda q: 1 - 0.28 * max(0, -q.z), d + UP * 0.45)
    h = p + UP * 0.083 + d * 0.042
    g.blob(RUST, h, (0.020, 0.020, 0.023), 10, 7, None, d)
    g.leaf("MAT_FnIron", h + d * 0.017, d - UP * 0.2, UP, 0.024, 0.010, 0.5, 0.2)
    for s in (-1, 1):
        o = d.cross(UP) * s
        g.leaf8(RUST, p + UP * 0.060 + o * 0.020 + d * 0.018, -d - UP * 0.35 + o * 0.12, o + UP * 0.4, 0.085, 0.036, -0.15, 0.0)
        g.tube("MAT_FnIron", [p + UP * 0.025 + o * 0.010, p + o * 0.012 + UP * 0.004, p + o * 0.012 + d * 0.016 - UP * 0.003], [0.0028, 0.0025, 0.002], 5)
    for k in (-1, 0, 1):
        g.leaf(RUST, p + UP * 0.022 - d * 0.030, -d - UP * 0.35 + d.cross(UP) * 0.13 * k, UP, 0.085, 0.020, 0.1, 0)
    for i in range(13):
        a = g.u(1.6, 4.4)
        g.blob(MOSS, polar(a, 0, g.u(0.12, 0.19)) + UP * 0.045, (g.u(0.02, 0.05), g.u(0.02, 0.04), 0.018), 8, 4, g.lumpy(2.5, 0.6, i))
    for i in range(5):
        g.leaf8(DRY, polar(i * 1.4, 0, 0.11) + UP * 0.7465, polar(i * 2.0), UP, 0.05, 0.028, 0.1, 0)
    g.done(60)


# --- Figures ------------------------------------------------------------------

def gnome():
    """Follet de jardí de guix pintat, escantellat, amb un fanalet."""
    g = Geo(95)
    turn([(0, 0), (0.145, 0), (0.150, 0.012), (0.138, 0.035), (0.10, 0.050), (0, 0.052)], "MAT_RvPaintForest", segs=24)
    for s in (-1, 1):  # botes
        g.blob("MAT_FnLeather", (s * 0.050, -0.030, 0.073), (0.040, 0.072, 0.036), 14, 8, lambda q: 1 + 0.12 * max(0, -q.y))
        g.tube("MAT_RvPaintNavy", [(s * 0.046, 0.010, 0.075), (s * 0.048, 0.010, 0.14), (s * 0.035, 0.008, 0.20)], [0.040, 0.042, 0.050], 14)
    body = []
    for z, rx, ry, y in ((0.150, 0.070, 0.062, 0.006), (0.165, 0.112, 0.098, 0.004), (0.20, 0.116, 0.108, -0.002), (0.25, 0.114, 0.106, -0.004), (0.30, 0.100, 0.090, 0.0), (0.345, 0.078, 0.066, 0.004), (0.375, 0.045, 0.042, 0.004)):
        body.append([(cos(a) * rx * (1 + 0.03 * sin(a * 6) * (1 if z < 0.2 else 0.3)), sin(a) * ry + y, z) for a in (tau * j / 26 for j in range(26))])
    obj = loft(body, "Brusa", "MAT_RvPaintMaroon")
    L._shade(obj, 60)
    add(obj)
    pipe([(cos(a) * 0.1185, sin(a) * 0.1095 - 0.002, 0.222) for a in (tau * j / 26 for j in range(27))], 0.0095, "MAT_FnLeather", 0, 7, 1)
    box((0.036, 0.010, 0.030), (0, -0.1195, 0.222), "MAT_FnBrass", 0.004)
    skin = "MAT_FnPolychrome"
    g.blob(skin, (0, -0.012, 0.402), (0.060, 0.058, 0.062), 16, 10)
    g.blob(skin, (0, -0.073, 0.398), (0.019, 0.020, 0.018), 10, 7)
    for s in (-1, 1):
        g.blob(skin, (s * 0.030, -0.056, 0.388), (0.019, 0.016, 0.016), 10, 6)
        g.blob("MAT_FnInk", (s * 0.022, -0.0635, 0.4185), (0.0050, 0.0035, 0.0060), 8, 5)
        g.leaf8("MAT_RvPlasterWhite", V(s * 0.008, -0.066, 0.431), V(s, -0.02, 0.18), V(0, -1, 0.2), 0.030, 0.012, -0.2, 0.3)
        g.blob(skin, (s * 0.062, 0.004, 0.402), (0.010, 0.014, 0.020), 8, 6)
    # Barba de flocs i bigoti.
    for i in range(46):
        a = -pi / 2 + (i % 12 - 5.5) / 5.5 * 1.35
        row = i // 12
        z = 0.392 - 0.020 * row
        r = 0.054 + 0.006 * row
        p = V(cos(a) * r * (1 - 0.12 * row), sin(a) * r - 0.012 - 0.004 * row, z)
        g.leaf8("MAT_RvPlasterWhite", p, V(-cos(a) * 0.28, -0.22, -1), V(cos(a), sin(a), 0.1), 0.085 + 0.012 * row * (1 - abs(cos(a))), 0.030, -0.25, 0.12)
    for s in (-1, 1):
        g.leaf8("MAT_RvPlasterWhite", V(s * 0.002, -0.079, 0.382), V(s, -0.05, -0.45), V(0, -1, 0.2), 0.052, 0.022, -0.3, -0.1)
    # Barret punxegut, tort.
    g.tube("MAT_RvPlasticRed", [(0, 0.000, 0.428), (0, 0.002, 0.440), (0.002, 0.006, 0.475), (0.008, 0.014, 0.525), (0.026, 0.024, 0.575), (0.056, 0.030, 0.605), (0.078, 0.032, 0.600)], [0.073, 0.075, 0.062, 0.045, 0.028, 0.015, 0.008], 20, 0.04, 9, 3)
    ring(0.0725, 0.0085, (0, 0.001, 0.434), "MAT_RvPlasticRed", a=26, b=8)
    # Braços: l'un aguanta el fanal, l'altre a la cintura.
    g.tube("MAT_RvPaintMaroon", [(0.082, 0.0, 0.330), (0.135, -0.020, 0.290), (0.150, -0.075, 0.295), (0.148, -0.095, 0.300)], [0.030, 0.029, 0.025, 0.027], 12, 0.05, 9, 3)
    g.blob(skin, (0.148, -0.112, 0.302), (0.020, 0.022, 0.021), 10, 7)
    g.tube("MAT_RvPaintMaroon", [(-0.082, 0.0, 0.330), (-0.150, 0.010, 0.275), (-0.135, -0.045, 0.235), (-0.112, -0.075, 0.232)], [0.030, 0.029, 0.024, 0.026], 12, 0.05, 9, 3)
    g.blob(skin, (-0.098, -0.090, 0.232), (0.021, 0.018, 0.020), 10, 7)
    with group((0.150, -0.118, 0.185)):
        pipe([(-0.018, 0, 0.082), (-0.016, 0, 0.108), (0.016, 0, 0.108), (0.018, 0, 0.082)], 0.0028, IRON, 0.02, 6)
        turn([(0, 0), (0.027, 0), (0.028, 0.008), (0.020, 0.012), (0, 0.012)], IRON, segs=14)
        turn([(0.018, 0.010), (0.023, 0.028), (0.023, 0.045), (0.018, 0.062)], "MAT_FnGlassAmber", segs=14)
        turn([(0, 0.058), (0.027, 0.058), (0.028, 0.064), (0.014, 0.080), (0.010, 0.088), (0, 0.090)], IRON, segs=14)
        for i in range(4):
            a = pi / 4 + i * pi / 2
            pipe([(cos(a) * 0.024, sin(a) * 0.024, 0.008), (cos(a) * 0.027, sin(a) * 0.027, 0.036), (cos(a) * 0.024, sin(a) * 0.024, 0.062)], 0.0022, IRON, 0.02, 5)
    for i in range(8):
        g.blob(MOSS, polar(g.u(0, tau), 0, 0.13) + UP * 0.030, (g.u(0.015, 0.03), g.u(0.012, 0.025), 0.010), 7, 4, g.lumpy(3, 0.6, i))
    g.done(60)


def statue():
    """Dona de pedra amb gerra a l'espatlla, túnica plegada i pedestal amb heura."""
    g = Geo(96)
    m = LIME
    box((0.50, 0.50, 0.10), (0, 0, 0.05), m, 0.012)
    box((0.43, 0.43, 0.040), (0, 0, 0.118), m, 0.014)
    box((0.385, 0.385, 0.42), (0, 0, 0.345), m, 0.008)
    for k in range(4):
        with group((0, 0, 0.345), (0, 0, k * pi / 2)):
            for s in (-1, 1):
                box((0.016, 0.018, 0.32), (s * 0.140, -0.192, 0), m, 0.005)
                box((0.264, 0.018, 0.016), (0, -0.192, s * 0.152), m, 0.005)
    box((0.44, 0.44, 0.036), (0, 0, 0.568), m, 0.013)
    box((0.48, 0.48, 0.045), (0, 0, 0.605), m, 0.014)
    z0 = 0.622
    turn([(0, 0), (0.185, 0), (0.19, 0.012), (0.185, 0.035), (0, 0.037)], m, (0, 0, z0), segs=28)
    # Túnica: plecs que neixen a la cintura i maluc desplaçat.
    rows = []
    n = 52
    spec = ((0.030, 0.150, 0.130, 0.00, 0.0, 1.0), (0.055, 0.158, 0.136, 0.00, 0.0, 1.0), (0.20, 0.138, 0.118, 0.005, -0.004, 1.0), (0.38, 0.128, 0.110, 0.016, -0.006, 0.9), (0.54, 0.130, 0.108, 0.026, 0.0, 0.65),
            (0.64, 0.128, 0.104, 0.026, 0.002, 0.4), (0.72, 0.108, 0.086, 0.018, 0.002, 0.35), (0.78, 0.092, 0.074, 0.010, 0.002, 0.5), (0.84, 0.099, 0.080, 0.003, -0.002, 0.4), (0.92, 0.112, 0.092, -0.004, -0.008, 0.3),
            (0.985, 0.118, 0.084, -0.008, -0.004, 0.3), (1.035, 0.108, 0.066, -0.010, 0.0, 0.25), (1.065, 0.070, 0.050, -0.010, 0.002, 0.1), (1.085, 0.042, 0.040, -0.010, 0.0, 0.0))
    for z, rx, ry, x, y, f in spec:
        row = []
        for j in range(n):
            a = tau * j / n
            fold = f * (0.050 * sin(a * 13 + z * 2.5) + 0.035 * sin(a * 7 - z * 4 + 1))
            chest = 0.016 * max(0, 1 - abs(z - 0.925) / 0.07) * max(0, -sin(a)) * abs(cos(a)) * 2.4
            row.append((x + cos(a) * (rx * (1 + fold)), y + sin(a) * (ry * (1 + fold)) - chest, z0 + z))
        rows.append(row)
    obj = loft(rows, "Tunica", m)
    L._shade(obj, 60)
    add(obj)
    pipe([(0.010 + cos(a) * 0.098, 0.002 + sin(a) * 0.080, z0 + 0.782 + 0.008 * sin(a * 2)) for a in (tau * j / 24 for j in range(25))], 0.0065, m, 0, 6, 1)
    for x in (-0.055, 0.075):
        g.blob(m, (x, -0.125, z0 + 0.050), (0.028, 0.055, 0.020), 10, 7)
    g.tube(m, [(-0.010, 0.0, z0 + 1.065), (-0.012, -0.004, z0 + 1.12), (-0.016, -0.010, z0 + 1.15)], [0.036, 0.032, 0.034], 14)
    h = V(-0.022, -0.020, z0 + 1.205)  # cap girat cap avall
    g.blob(m, h, (0.056, 0.066, 0.080), 20, 14, lambda q: 1 - 0.13 * max(0, -q.z) * (1 if q.y < 0 else 0.4), V(-0.10, -0.12, 1))
    g.leaf8(m, h + V(-0.002, -0.062, 0.022), V(0, -0.35, -1), V(0, -1, 0.3), 0.036, 0.018, -0.7, -0.1)
    for s in (-1, 1):
        g.blob(m, h + V(s * 0.021, -0.056, 0.008), (0.013, 0.009, 0.006), 9, 5)
        g.leaf8(m, h + V(s * 0.007, -0.0615, 0.022), V(s, 0.25, 0.10), V(0, -1, 0.4), 0.030, 0.009, -0.4, 0.2)
    g.blob(m, h + V(-0.001, -0.0595, -0.033), (0.015, 0.009, 0.0065), 9, 5)
    g.blob(m, h + V(0.004, 0.018, 0.018), (0.066, 0.068, 0.074), 20, 12, lambda q: (1 + 0.05 * sin(q.x * 34 + q.z * 9)) * (0.90 if q.y < -0.35 and q.z < 0.55 else 1))
    g.blob(m, h + V(0.004, 0.082, 0.008), (0.036, 0.034, 0.036), 14, 9, lambda q: 1 + 0.06 * sin(q.x * 14 + q.z * 12))
    # Braç dret amunt, aguantant la gerra; l'esquerre aguanta el plec.
    g.tube(m, [(0.085, 0.0, z0 + 1.020), (0.205, -0.020, z0 + 1.000), (0.315, -0.045, z0 + 1.095), (0.292, -0.040, z0 + 1.220)], [0.036, 0.033, 0.027, 0.021], 12, 0, 1, 3)
    g.blob(m, (0.278, -0.032, z0 + 1.250), (0.020, 0.028, 0.034), 10, 7)
    g.tube(m, [(-0.100, 0.0, z0 + 1.015), (-0.158, 0.004, z0 + 0.900), (-0.168, -0.030, z0 + 0.770), (-0.140, -0.082, z0 + 0.690)], [0.036, 0.032, 0.026, 0.019], 12, 0, 1, 3)
    g.blob(m, (-0.128, -0.100, z0 + 0.668), (0.020, 0.024, 0.030), 10, 7)
    for i in range(6):  # caient de roba de la mà
        x = -0.150 + 0.010 * i
        g.tube(m, [(x, -0.105, z0 + 0.665), (x - 0.006, -0.108 - 0.006 * (i % 2), z0 + 0.45), (x + 0.006, -0.112, z0 + 0.20 + 0.03 * i)], [0.009, 0.015, 0.010], 7, 0.1, 8, 3)
    with group((0.130, 0.012, z0 + 1.030), (0.04, 0.22, 0)):
        turn([(0, 0), (0.034, 0), (0.040, 0.010), (0.034, 0.022), (0.075, 0.09), (0.090, 0.16), (0.078, 0.225), (0.040, 0.270), (0.034, 0.300), (0.052, 0.325), (0.045, 0.330), (0.026, 0.305), (0, 0.300)], m, segs=22, smooth=2)
        pipe([(0.033, 0, 0.300), (0.085, 0, 0.312), (0.105, 0, 0.255), (0.082, 0, 0.205)], 0.0085, m, 0.04, 8)
    # Heura pujant pel pedestal i molsa.
    heart = ((0.0, 0.0), (-0.08, 0.36), (0.42, 0.40), (1.0, 0.0), (0.42, -0.40), (-0.08, -0.36))
    for i in range(130):
        t = g.rng.random() ** 1.3
        k = g.rng.random() < 0.62
        u = g.u(-0.20, 0.20) * (1 - 0.35 * t) + 0.05
        out = 0.205 if t > 0.22 else 0.262
        z = 0.03 + 0.62 * t
        out = 0.232 if z > 0.55 else out
        p, nrm = (V(u, -out, z), V(0, -1, 0)) if k else (V(out, -0.10 + g.u(-0.12, 0.12), z), V(1, 0, 0))
        g.lobed(g.pick(GREEN, "MAT_RvLeafDark", LEAF), p + nrm * g.u(0.0, 0.02), nrm * 0.4 - UP + g.dir() * 0.4, nrm + UP * 0.3, heart, g.u(0.045, 0.070), 0.1, 0.15)
    for i in range(10):
        g.blob(MOSS, V(g.u(-0.24, 0.24), g.pick(-1, 1) * 0.235, 0.10), (g.u(0.03, 0.06), 0.03, 0.010), 8, 4, g.lumpy(3, 0.6, i))
    g.done(60)


def nest():
    """Niu gran de cigonya, trenat de branques, amb tres ous i una ploma."""
    g = Geo(97)
    for i in range(300):
        a = g.u(0, tau)
        lay = g.rng.random()
        r = 0.34 + 0.20 * lay + g.u(-0.03, 0.03)
        z = 0.05 + 0.25 * lay * g.u(0.75, 1.1)
        l = g.u(0.22, 0.52)
        t = polar(a + pi / 2) + polar(a, 0, g.u(-0.25, 0.30)) + UP * g.u(-0.16, 0.16)
        c = polar(a, 0, r) + UP * z
        e0, e1 = c - t * l / 2, c + t * l / 2
        for e in (e0, e1):
            q = Vector((e.x, e.y, 0))
            if q.length > r * 1.13:
                k = r * 1.13 / q.length
                e.x, e.y = e.x * k, e.y * k
            e.z = max(e.z, 0.012)
        w = g.u(0.004, 0.0095)
        g.tube(g.pick(GREYWOOD, BROWN, BARK, GREYWOOD, STRAW), [e0, c, e1], [w, w * 0.9, w * 0.5], 4, tip=False)
    turn([(0, 0.0), (0.33, 0.0), (0.43, 0.06), (0.47, 0.16), (0.44, 0.215), (0.37, 0.19), (0.25, 0.115), (0, 0.090)], BROWN, segs=26)
    for i in range(210):  # jaç de palla
        a = g.u(0, tau)
        r = 0.40 * g.rng.random() ** 0.6
        z = 0.100 + 0.60 * r * r + 0.018
        p = polar(a, 0, r) + UP * z
        o = polar(a + pi / 2 + g.u(-0.7, 0.7))
        g.leaf(g.pick(STRAW, STRAW, DRY), p - o * 0.07, o, UP, g.u(0.12, 0.20), 0.007, 0.3, 0)
    for x, y, ax in ((0.0, 0.05, V(1, 0.3, 0.25)), (0.085, -0.045, V(-0.2, 1, 0.2)), (-0.075, -0.040, V(0.6, 0.8, 0.35))):
        g.blob("MAT_RvIvory", (x, y, 0.158), (0.036, 0.036, 0.052), 16, 10, lambda q: 1 - 0.10 * max(0, q.z), ax)
    p = [V(0.16, 0.12, 0.165), V(0.24, 0.19, 0.225), V(0.30, 0.26, 0.300)]
    g.tube("MAT_RvIvory", p, [0.0028, 0.002, 0.001], 5)
    g.blade(WHITE, [p[0].lerp(p[1], 0.3), p[1], p[1].lerp(p[2], 0.6), p[2]], [0.018, 0.042, 0.030], V(-0.6, 0.6, 0.1), 0.03, 0.1)
    g.done(60)


# --- Bardisses, rosers i hort -------------------------------------------------

def _hedge_box(g, x0, x1, y0, y1, h, count, gap=None):
    """Bardissa retallada: cor fosc i fulla petita a totes les cares."""
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    sx, sy = (x1 - x0) / 2, (y1 - y0) / 2
    lump = g.lumpy(1.5, 0.10)
    areas = [(sx * h, 0), (sx * h, 1), (sy * h, 2), (sy * h, 3), (sx * sy * 2, 4)]
    total = sum(a for a, _ in areas)
    for _ in range(count):
        q = g.rng.random() * total
        for a, k in areas:
            q -= a
            if q <= 0:
                break
        u, v = g.u(-1, 1), g.rng.random()
        z = 0.10 + (h - 0.10) * v ** 0.85
        if k < 2:
            n = V(0, -1 if k == 0 else 1, 0)
            p = V(cx + u * sx, cy + n.y * sy, z)
        elif k < 4:
            n = V(-1 if k == 2 else 1, 0, 0)
            p = V(cx + n.x * sx, cy + u * sy, z)
        else:
            n = UP
            p = V(cx + u * sx, cy + g.u(-1, 1) * sy, h)
        if gap and gap(p):
            if g.rng.random() < 0.75:
                continue
        wave = 0.055 * sin(p.x * 5 + p.z * 4) * sin(p.z * 6 + p.y * 5)
        p = p + n * (wave + g.u(-0.07, 0.030))
        d = n * 0.55 + g.dir() * 0.85 + UP * 0.35
        g.leaf(g.pick(GREEN, GREEN, LEAF, YOUNG if v > 0.75 or k == 4 else GREEN, DARK), p, d, n + UP * 0.4 + g.dir() * 0.4, g.u(0.075, 0.115), g.u(0.045, 0.062))
    return lump


def _hedge_core(g, x0, x1, y0, y1, h):
    k = 0.085
    box((x1 - x0 - 2 * k, y1 - y0 - 2 * k, h - 0.12 - k), ((x0 + x1) / 2, (y0 + y1) / 2, 0.12 + (h - 0.12 - k) / 2), DARK, 0.05, segs=2)


def _hedge_stems(g, pts):
    for x, y in pts:
        g.tube(BARK, [(x, y, 0), (x + g.u(-0.03, 0.03), y + g.u(-0.03, 0.03), 0.12), (x + g.u(-0.06, 0.06), y, 0.28)], [0.026, 0.020, 0.018], 7, 0.3, 9)
    for x, y in pts:
        for _ in range(6):
            a = g.u(0, tau)
            g.grass(g.pick(GREEN, STRAW, YOUNG), V(x + g.u(-0.15, 0.15), y + g.u(-0.15, 0.15), 0), a, g.u(0.08, 0.18), 0.007, segs=3)


def hedge_straight():
    """Tram de dos metres, amb un esvoranc sec on es veu el brancatge."""
    g = Geo(98)
    c = V(0.45, -0.27, 0.62)
    _hedge_core(g, -1.0, 1.0, -0.27, 0.27, 1.15)
    _hedge_box(g, -1.0, 1.0, -0.27, 0.27, 1.15, 2950, lambda p: p.y < -0.2 and ((p.x - c.x) ** 2 * 1.4 + (p.z - c.z) ** 2) < 0.055)
    for i in range(16):
        a = g.u(0, tau)
        b = V(c.x + cos(a) * 0.05, -0.17, c.z - 0.12)
        e = V(c.x + cos(a) * g.u(0.08, 0.26), -g.u(0.24, 0.31), c.z + sin(a) * g.u(0.08, 0.22))
        g.twig(BARK, b, e, 0.006, 0.002, 0.03, 4, 3)
        if i % 3 == 0:
            g.leaf(DRY, e, g.dir() - UP, UP, 0.07, 0.04, 0.35, 0.3)
    for i in range(16):  # brots que s'escapen
        x = g.u(-0.95, 0.95)
        b, e = V(x, g.u(-0.2, 0.2), 1.12), V(x + g.u(-0.06, 0.06), g.u(-0.24, 0.24), g.u(1.26, 1.42))
        g.tube(YOUNG, [b, e], [0.004, 0.002], 4)
        for j in range(6):
            g.leaf(YOUNG, b.lerp(e, 0.3 + 0.7 * j / 6), polar(j * 2.4) + UP * 0.6, UP, 0.075, 0.042)
    _hedge_stems(g, [(-0.8 + 0.4 * i, 0) for i in range(5)])
    g.done()


def hedge_corner():
    """Cantonada en angle recte, d'un metre i vint per banda, amb una bola a l'angle."""
    g = Geo(99)
    o = -0.6
    _hedge_core(g, o, 0.6, o, o + 0.54, 1.15)
    _hedge_core(g, o + 0.002, o + 0.538, o + 0.40, 0.6, 1.148)
    _hedge_box(g, o, 0.6, o, o + 0.54, 1.15, 1420)
    _hedge_box(g, o, o + 0.54, o + 0.54, 0.6, 1.15, 850)
    c = V(o + 0.27, o + 0.27, 1.38)
    g.blob(DARK, c, 0.235, 14, 9, g.lumpy(2, 0.1))
    for i in range(620):
        n = g.dir()
        if n.z < -0.75:
            continue
        g.leaf(g.pick(GREEN, GREEN, LEAF, YOUNG), c + n * g.u(0.23, 0.30), n * 0.6 + g.dir() * 0.8, n + UP * 0.3, g.u(0.075, 0.11), 0.055)
    _hedge_stems(g, [(o + 0.27, o + 0.27), (0.05, o + 0.27), (0.42, o + 0.27), (o + 0.27, 0.05), (o + 0.27, 0.42)])
    g.done()


def rose_arch():
    """Arc de ferro d'un metre vint de pas amb rosers enfiladissos."""
    g = Geo(100)
    w, y0 = 0.66, 0.24
    arch = [(-w, 0.0), (-w, 0.8), (-w, 1.62)] + [(-cos(a) * w, 1.62 + sin(a) * 0.62) for a in (pi * i / 14 for i in range(1, 14))] + [(w, 1.62), (w, 0.8), (w, 0.0)]
    for y in (-y0, y0):
        pipe([(x, y, z) for x, z in arch], 0.0125, IRON, 0.02, 9, 2)
        for s in (-1, 1):
            turn([(0, 0), (0.030, 0), (0.030, 0.006), (0.018, 0.012), (0, 0.014)], IRON, (s * w, y, 0), segs=12)
    for i, (x, z) in enumerate(arch):
        if 0 < i < len(arch) - 1 and i % 2 == 0:
            pipe([(x, -y0, z), (x, y0, z)], 0.0075, IRON, 0, 7)
    for s in (-1, 1):  # gelosia dels costats
        for k in range(4):
            z = 0.25 + 0.40 * k
            pipe([(s * w, -y0, z), (s * w, y0, z + 0.36)], 0.006, IRON, 0, 6)
            pipe([(s * (w - 0.011), y0, z), (s * (w - 0.011), -y0, z + 0.36)], 0.006, IRON, 0, 6)
    pts3 = [V(x, 0, z) for x, z in arch]

    def on_arch(t):
        f = t * (len(pts3) - 1)
        k = min(int(f), len(pts3) - 2)
        return pts3[k].lerp(pts3[k + 1], f - k)
    for side in (0, 1):
        for i in range(5):
            top = g.u(0.40, 0.60) if i < 3 else g.u(0.22, 0.35)
            y = g.u(-0.2, 0.2)
            path = []
            for j in range(10):
                t = top * j / 9
                q = on_arch(t if side == 0 else 1 - t)
                c = V(0, 0, 1.2)
                o = Vector((q.x - c.x, 0, max(0, q.z - 1.62))).normalized()
                y = max(-0.27, min(0.27, y + g.u(-0.10, 0.10)))
                path.append(q + o * g.u(0.012, 0.05) + V(0, y, 0) + (UP * 0.0 if j else V(0, 0, 0)))
            g.tube(BROWN if i % 2 else "MAT_RvLeafOlive", path, [0.013 * (1 - 0.75 * j / 9) for j in range(10)], 6, 0.15, 7, 2)
            for j in range(54):
                f = (0.10 + 0.90 * j / 54) * 8.99
                q = path[int(f)].lerp(path[int(f) + 1], f - int(f))
                away = Vector((q.x, 0, max(0.0, q.z - 1.62)))
                away = away.normalized() if away.length > 0.05 else UP
                d = (away * 0.6 + g.dir() * 0.9)
                p = q + d.normalized() * g.u(0.02, 0.10)
                dd = (d + V(0, g.u(-0.6, 0.6), -0.2)).normalized()
                s = dd.cross(away + UP * 0.3).normalized()
                mt = g.pick(GREEN, GREEN, LEAF, YOUNG, "MAT_RvLeafRed" if g.rng.random() < 0.25 else GREEN)
                for k in (-1, 0, 1):  # fulla de tres folíols
                    g.leaf(mt, p + dd * (0.03 if k == 0 else 0.008), dd + s * 0.95 * k, away + UP * 0.4, 0.094, 0.058)
                if j % 11 == 5 and j > 12:
                    r0 = q + (away + g.dir() * 0.5).normalized() * 0.105
                    n = (away + g.dir() * 0.5 + V(0, -0.2, 0)).normalized()
                    m = RED if side == 0 else PINK
                    g.flower(m, r0 - n * 0.012, n, 0.050, 6, None, 0.35, 0.95)
                    g.flower(m, r0 - n * 0.004, n, 0.036, 5, None, 0.95, 0.95)
                    g.blob(m, r0 + n * 0.014, (0.013, 0.013, 0.017), 6, 4, None, n)
    for i in range(24):
        g.leaf(g.pick(RED, PINK, DRY), V(g.pick(-1, 1) * g.u(0.45, 0.85), g.u(-0.4, 0.4), 0.007), polar(g.u(0, tau)), UP, 0.040, 0.036, 0.25, 0)
    g.done()


def tomato_bed():
    """Cavalló amb barraca de canyes lligades i tomaqueres."""
    g = Geo(101)
    g.blob(SOIL, (0, 0, 0), (1.18, 0.40, 0.15), 34, 9, lambda q: 1 + 0.05 * sin(q.x * 17) + 0.05 * sin(q.x * 9 + q.y * 7))
    for i in range(22):
        g.blob(SOIL, V(g.u(-1.05, 1.05), g.u(-0.36, 0.36), 0.02), (g.u(0.03, 0.08),) * 3, 7, 5, g.lumpy(2, 0.6, i))
    cane = "MAT_RvWicker"
    tops = []
    for i in range(5):
        x = -0.92 + 0.46 * i
        for s in (-1, 1):
            b, e = V(x + g.u(-0.03, 0.03), s * 0.25, 0.05), V(x + g.u(-0.04, 0.04), -s * 0.055, 1.78 + g.u(-0.05, 0.08))
            g.tube(cane, [b, b.lerp(e, 0.5) + g.dir() * 0.012, e], [0.0125, 0.0115, 0.008], 7, tip=False)
            for k in range(1, 7):
                g.blob(cane, b.lerp(e, k / 7), (0.0150, 0.0150, 0.007), 7, 3)
        tops.append(V(x, 0, 1.485))
        for k in range(2):
            ring(0.021, 0.005, (x, 0, 1.462 + 0.012 * k), "MAT_RvRope", (0.4 * k - 0.2, 0.15, 0), 10, 5)
    g.tube(cane, [V(-1.12, 0, 1.505), V(0, 0.005, 1.488), V(1.13, 0, 1.500)], [0.013, 0.0125, 0.010], 7, tip=False)
    for s in (-1, 1):
        g.tube(cane, [V(-1.02, s * 0.137, 0.70), V(0, s * 0.140, 0.69), V(1.03, s * 0.137, 0.715)], [0.010, 0.010, 0.008], 7, tip=False)
    comp = ((0.0, 0.03), (0.16, 0.17), (0.27, 0.05), (0.44, 0.31), (0.60, 0.07), (0.74, 0.21), (1.0, 0.0), (0.74, -0.21), (0.60, -0.07), (0.44, -0.31), (0.27, -0.05), (0.16, -0.17), (0.0, -0.03))
    for i in range(10):
        x = -0.92 + 0.46 * (i // 2)
        s = -1 if i % 2 else 1
        h = g.u(0.95, 1.5)
        path = [V(x + 0.03, s * 0.27, 0.06)]
        for j in range(1, 6):
            t = j / 5
            path.append(V(x + 0.03 * cos(j * 2.2 + i), s * (0.27 - 0.215 * t * h / 1.5), 0.06 + h * t))
        g.tube("MAT_RvLeafOlive", path, [0.0095, 0.009, 0.008, 0.007, 0.005, 0.003], 6, 0.1, 9, 2)
        for j in range(16):
            f = (0.10 + 0.89 * j / 16) * 5
            q = path[int(f)].lerp(path[int(f) + 1], f - int(f))
            o = (polar(j * 2.39996 + i) + V(0, s * 0.45, 0)).normalized()
            old = j < 3
            g.lobed(DRY if old else g.pick(GREEN, LEAF, YOUNG, GREEN), q, o + UP * (0.35 if not old else -0.6), UP, comp, (0.6 if old else 1.0) * g.u(0.20, 0.30) * (1.1 - 0.35 * j / 16), 0.10, 0.45)
            if 2 < j < 14 and j % 4 == 0:
                p = q + o * 0.045 - UP * 0.05
                g.tube(YOUNG, [q, q + o * 0.035, p], [0.0028, 0.0025, 0.002], 4)
                for k in range(2):
                    r = g.u(0.024, 0.035)
                    c = p + polar(k * 2.1 + j, 0, 0.026) - UP * (0.018 + 0.030 * k)
                    g.blob(RED if g.rng.random() < 0.72 else g.pick(YOUNG, "MAT_RvFruitOrange"), c, (r, r, r * 0.86), 8, 4, lambda q_: 1 - 0.12 * (q_.z > 0.9))
                    for w in range(3):
                        g.leaf(GREEN, c + UP * r * 0.76, polar(w * tau / 3 + j) + UP * 0.1, UP, r * 0.8, r * 0.28, 0.1, 0.2)
    g.done(60)


def compost():
    """Compostador de palets amb restes de cuina i una forca clavada."""
    g = Geo(102)
    w, d, h = 0.98, 0.92, 0.78
    for x in (-w / 2 + 0.035, w / 2 - 0.035):
        for y in (-d / 2 + 0.035, d / 2 - 0.035):
            box((0.066, 0.066, h + 0.03 + 0.02 * sin(x * 7 + y * 3)), (x, y, (h + 0.03) / 2), GREYWOOD, 0.006)
    for k in range(5):
        z = 0.085 + 0.155 * k
        j = 0.012 * sin(k * 2.3)
        box((w + 0.02, 0.020, 0.105), (j, d / 2 + 0.006, z), GREYWOOD, 0.004, (0, 0.006 * (k - 2), 0))
        for s in (-1, 1):
            box((0.020, d - 0.03, 0.105), (s * (w / 2 + 0.006), j - 0.005, z), GREYWOOD, 0.004, (0.007 * (2 - k) * s, 0, 0))
        if k < 3:
            box((w + 0.02, 0.020, 0.105), (j, -d / 2 - 0.006, z), GREYWOOD, 0.004, (0, 0.02 if k == 2 else -0.004, 0))
        for s in (-1, 1):
            if k < 3:
                cyl(0.005, 0.004, (s * (w / 2 - 0.035), -d / 2 - 0.0175, z), RUST, (pi / 2, 0, 0), 7)
    g.blob(SOIL, (0, 0.03, 0.40), (w / 2 - 0.045, d / 2 - 0.045, 0.36), 30, 12, lambda q: (1 + 0.10 * sin(q.x * 6 + q.y * 5) + 0.07 * sin(q.y * 11 - q.x * 7)) if q.z > 0 else 1.0)
    g.blob(SOIL, (0, -0.03, 0.30), (w / 2 - 0.04, d / 2 - 0.035, 0.34), 26, 10, lambda q: 1 + 0.06 * sin(q.x * 9 + q.y * 5))

    def top(x, y):
        k = max(0.0, 1 - (x / 0.45) ** 2 - ((y - 0.03) / 0.42) ** 2)
        return 0.40 + 0.36 * k ** 0.5
    for i in range(260):
        r = g.rng.random() ** 0.5 * 0.40
        a = g.u(0, tau)
        x, y = cos(a) * r, sin(a) * r * 0.92 + 0.02
        p = V(x, y, top(x, y) + g.u(-0.01, 0.035))
        k = g.rng.random()
        if k < 0.55:
            g.leaf8(g.pick(DRY, DRY, GREEN, YOUNG, "MAT_RvLeafRed"), p, g.dir() + UP * 0.1, UP + g.dir() * 0.5, g.u(0.06, 0.11), 0.045, 0.3, 0.2)
        elif k < 0.85:
            g.leaf(STRAW, p, polar(g.u(0, tau)) + UP * g.u(-0.1, 0.3), UP, g.u(0.12, 0.28), 0.008, 0.3, 0.05)
        elif k < 0.93:  # closques d'ou
            g.blob("MAT_RvIvory", p + UP * 0.01, (0.020, 0.020, 0.014), 8, 4, g.lumpy(3, 0.3, i), g.dir())
        else:
            b = g.dir()
            b.z = abs(b.z) * 0.4
            g.blade(g.pick("MAT_RvFruitOrange", "MAT_FnLemon"), [p, p + b * 0.03 + UP * 0.02, p + b * 0.065 + UP * 0.012, p + b * 0.095], [0.030, 0.034, 0.026], UP, 0.1, -0.2)
    # Forca clavada.
    with group((0.14, 0.10, 0.56), (-0.22, 0.24, 0.4)):
        for i in range(4):
            x = -0.075 + 0.05 * i
            pipe([(x, -0.02, 0.0), (x, 0.004, 0.13), (x, 0.008, 0.23), (x * 0.5, 0.006, 0.285), (0, 0.006, 0.305)], 0.006, IRON, 0.05, 7)
        turn([(0.010, 0), (0.018, 0.02), (0.0190, 0.14), (0.0165, 0.145)], IRON, (0, 0.006, 0.285), segs=12)
        pipe([(0, 0.006, 0.36), (0.006, 0.006, 0.70), (0, 0.006, 1.02)], 0.0155, PINE, 0.2, 10)
        turn([(0, 0), (0.0155, 0), (0.018, 0.010), (0.013, 0.022), (0, 0.025)], PINE, (0, 0.006, 1.015), segs=12)
    for i in range(24):
        a = g.u(0, tau)
        g.grass(g.pick(GREEN, YOUNG, STRAW), V(g.pick(-1, 1) * g.u(0.51, 0.56), g.u(-0.45, 0.45), 0), a, g.u(0.12, 0.30), 0.008, segs=3)
    g.done(60)


def firewood():
    """Pila de llenya mig partida, amb tascons, estelles i una destral."""
    g = Geo(103)
    r0 = 0.072
    for row in range(6):
        n = 13 - row - (1 if row > 3 else 0)
        for i in range(n):
            if row == 5 and i in (0, 1, n - 1):
                continue
            x = (i - (13 - row - 1) / 2) * r0 * 2.02 + g.u(-0.008, 0.008)
            z = r0 * 0.98 + row * r0 * 1.76
            l = 0.40 + g.u(-0.03, 0.03)
            y = g.u(-0.03, 0.03)
            r = r0 * g.u(0.90, 1.0)
            split = g.rng.random() < 0.5
            a0 = g.u(0, tau)
            sec = []
            if split:  # quart de tronc: dues cares planes i escorça
                m = 7
                sec = [(cos(a0 + pi * 0.62 * k / (m - 1)) * r * 1.35 - cos(a0 + pi * 0.31) * r * 0.62, sin(a0 + pi * 0.62 * k / (m - 1)) * r * 1.35 - sin(a0 + pi * 0.31) * r * 0.62) for k in range(m)]
                sec.append((-cos(a0 + pi * 0.31) * r * 0.62, -sin(a0 + pi * 0.31) * r * 0.62))
            else:
                sec = [(cos(tau * k / 11) * r * (1 + 0.06 * sin(3 * tau * k / 11 + i)), sin(tau * k / 11) * r) for k in range(11)]
            tilt = g.u(-0.03, 0.03)
            k = len(sec)
            bark = g.pick(BROWN, BARK, GREYWOOD)
            for mat, f, dy in ((bark, 1.0, 0.0), ("MAT_FnPine", 0.86, 0.004)):
                vs = [V(x + a * f + tilt * s, y + s * (l / 2 + dy), z + b * f) for s in (-1, 1) for a, b in sec]
                g.put(mat, vs, [(q, (q + 1) % k, k + (q + 1) % k, k + q) for q in range(k)] + [tuple(range(k)), tuple(range(k, 2 * k))])
    for x in (-1.03, 1.03):  # estaques dels caps
        s = 1 if x > 0 else -1
        g.tube(GREYWOOD, [(x, 0.10, 0), (x + s * 0.035, 0.10, 0.45), (x + s * 0.03, 0.10, 0.92)], [0.032, 0.029, 0.026], 9, 0.15, 6)
        g.tube(GREYWOOD, [(x, -0.12, 0), (x + s * 0.03, -0.12, 0.45), (x + s * 0.05, -0.12, 0.86)], [0.030, 0.028, 0.025], 9, 0.15, 6)
    # Piló de tallar amb la destral clavada.
    c = V(0.35, -0.62, 0)
    g.tube(BROWN, [c, c + UP * 0.15, c + UP * 0.33], [0.175, 0.160, 0.158], 18, 0.12, 6, 2, tip=False)
    g.blob("MAT_FnPine", c + UP * 0.329, (0.146, 0.146, 0.007), 18, 4)
    with group(c + V(0.02, 0.0, 0.338), (0, -0.70, 0.5)):
        rows = []
        for y_, z_, t in ((-0.055, 0.0, 0.0015), (-0.050, 0.06, 0.010), (-0.032, 0.11, 0.017), (-0.030, 0.17, 0.019)):
            w = -y_ * 1.0
            rows.append([(-t, -w, z_ - 0.02), (t, -w, z_ - 0.02), (t, w, z_ - 0.02), (-t, w, z_ - 0.02)])
        obj = loft(rows, "Destral", IRON)
        L._shade(obj, 30)
        add(obj)
    with group(c + V(0.02, 0.0, 0.338), (0, -0.70, 0.5)):
        pipe([(0.03, 0, 0.115), (-0.20, 0, 0.118), (-0.42, 0, 0.105), (-0.58, 0, 0.128)], 0.0145, PINE, 0.15, 9)
    for i in range(46):  # estelles i serradures
        a = g.u(0, tau)
        p = c + polar(a, 0, g.u(0.18, 0.48)) + UP * 0.008
        g.leaf(g.pick("MAT_FnPine", "MAT_FnPine", BARK), p, polar(g.u(0, tau)) + UP * g.u(0, 0.15), UP, g.u(0.04, 0.12), 0.022, 0.25, 0)
    g.done(35)


def scarecrow():
    """Espantaocells de sac amb americana esparracada, mànegues de palla i un corb."""
    g = Geo(104)
    coat, trou, sack = "MAT_RvTweedBrown", "MAT_RvDenim", "MAT_RvBurlap"
    g.tube(GREYWOOD, [(0, 0.02, 0), (0.01, 0.02, 0.8), (0, 0.02, 1.72)], [0.030, 0.028, 0.022], 9, 0.12, 6)
    g.tube(GREYWOOD, [(-0.80, 0.0, 1.30), (0, 0.0, 1.375), (0.80, -0.02, 1.42)], [0.018, 0.023, 0.017], 8, 0.12, 6)

    def cloth(rows_, mat, fold=0.06, seed=0.0, n=30, freq=5):
        out = []
        for z, rx, ry, x, y in rows_:
            out.append([(x + cos(a) * rx * (1 + fold * sin(a * freq + z * 9 + seed) + fold * 0.6 * sin(a * 11 - z * 14)), y + sin(a) * ry * (1 + fold * sin(a * freq + z * 9 + seed)), z) for a in (tau * j / n for j in range(n))])
        obj = loft(out, "Roba", mat)
        L._shade(obj, 60)
        return add(obj)
    # Pantalons buits, lligats al pal.
    for s in (-1, 1):
        g.tube(trou, [(s * 0.062, 0.0, 0.93), (s * 0.085, -0.005, 0.72), (s * 0.095 + 0.01, 0.01, 0.50), (s * 0.10, 0.0, 0.30 + 0.05 * s)], [0.082, 0.080, 0.070, 0.082], 14, 0.22, 7, 4, lambda a, t: 1 + 0.07 * sin(a * 5 + t * 11), False)
        for i in range(22):
            a = i * 2.4
            g.leaf(STRAW, V(s * 0.10, 0, 0.33 + 0.05 * s) + polar(a, 0, 0.055 * (i / 22) ** 0.5), -UP + polar(a, 0, 0.45), UP, g.u(0.10, 0.20), 0.011, 0.3, 0)
    cloth([(0.80, 0.128, 0.098, 0, 0), (0.90, 0.140, 0.105, 0, 0), (0.99, 0.128, 0.095, 0, 0)], trou)
    # Americana oberta amb solapes.
    cloth([(0.70, 0.205, 0.148, 0.0, 0.0), (0.78, 0.192, 0.140, 0.0, 0.0), (0.95, 0.160, 0.122, 0.005, 0.0), (1.12, 0.165, 0.120, 0.005, 0.0), (1.28, 0.190, 0.118, 0.0, 0.0), (1.37, 0.165, 0.098, 0.0, 0.0), (1.425, 0.085, 0.070, 0.0, 0.0)], coat, 0.05, 1.0, 40)
    g.blade("MAT_FnSheet", [V(0, -0.118, 0.98), V(0, -0.128, 1.12), V(0, -0.126, 1.28), V(0, -0.075, 1.41)], [0.020, 0.085, 0.12], V(0, -1, 0), 0.03, -0.12)
    for s in (-1, 1):
        g.lobed(coat, V(s * 0.055, -0.102, 1.405), V(-s * 0.05, -0.16, -1), V(s * 0.25, -1, 0.1), ((0.0, 0.10), (0.25, 0.16), (0.42, 0.30), (0.50, 0.16), (1.0, 0.0), (0.5, -0.10), (0.0, -0.10)), 0.32, 0.06, 0.04, 0.025)
        # Mànega que penja del travesser.
        e = V(s * 0.66, -0.01, 1.355 + 0.045 * s)
        g.tube(coat, [V(s * 0.13, 0.0, 1.335), V(s * 0.27, -0.004, 1.320 + 0.01 * s), V(s * 0.46, -0.006, 1.315 + 0.03 * s), e - V(s * 0.06, 0, 0.022)], [0.088, 0.075, 0.066, 0.074], 14, 0.26, 7, 4, lambda a, t: 1 + 0.06 * sin(a * 5 + t * 13), False)
        for i in range(34):
            a = i * 2.4
            o = V(0, cos(a), sin(a))
            g.leaf(STRAW if i % 4 else DRY, e + o * 0.040 * (i / 34) ** 0.5 - V(s * 0.08, 0, 0.015), V(s, 0, -0.1) + o * 0.45, UP, g.u(0.16, 0.28), 0.012, 0.3, 0.1)
        box((0.095, 0.010, 0.085), (s * 0.115, -0.140, 0.845), coat, 0.004, (0.10, 0, 0.30 * s))
    with group((-0.10, -0.131, 1.16), (0.04, 0.12, -0.25)):  # pedaç
        box((0.075, 0.006, 0.085), (0, 0, 0), "MAT_FnCheck", 0.002)
        for i in range(5):
            bar((-0.030 + 0.015 * i, -0.0045, 0.036), (-0.026 + 0.015 * i, -0.0045, 0.048), 0.002, 0.002, "MAT_RvRope")
    for z in (0.93, 1.03):
        cyl(0.011, 0.005, (0.035, -0.128, z), "MAT_FnBakelite", (pi / 2, 0, 0), 12)
    g.tube("MAT_RvRope", [(cos(a) * 0.171, sin(a) * 0.131, 0.985 + 0.008 * sin(a * 3)) for a in (tau * j / 26 for j in range(27))], [0.0085] * 27, 6)
    g.tube("MAT_RvRope", [(0.02, -0.134, 0.985), (0.035, -0.155, 0.93), (0.030, -0.158, 0.82)], [0.008, 0.007, 0.007], 6, smooth=2)
    # Cap de sac, lligat al coll.
    g.blob(sack, (0, -0.005, 1.575), (0.112, 0.108, 0.135), 24, 15, lambda q: 1 + 0.05 * sin(q.x * 9 + q.z * 6) + 0.05 * sin(q.y * 11) - 0.16 * max(0, -q.z - 0.55))
    g.tube(sack, [(0, 0, 1.475), (0, 0, 1.445), (0, -0.004, 1.405)], [0.055, 0.044, 0.088], 18, 0.05, 9, 3, lambda a, t: 1 + 0.12 * sin(a * 9) * t, False)
    ring(0.047, 0.0065, (0, 0, 1.447), "MAT_RvRope", a=20, b=6)
    for s, z in ((-1, 1.600), (1, 1.592)):  # ulls de botó i creu
        with group((s * 0.042, -0.1035, z), (pi / 2 - 0.10, 0, s * 0.36)):
            cyl(0.0165, 0.006, (0, 0, 0.002), "MAT_FnBakelite" if s < 0 else "MAT_RvPlasticRed", segs=16, bevel=0.002)
            for a in (0.8, 2.36):
                box((0.018, 0.0022, 0.002), (0, 0, 0.006), "MAT_RvRope", 0.0, (0, 0, a))
    mouth = [V(-0.052 + 0.013 * i, -0.103 + 0.035 * ((i - 4) / 4) ** 2 * 0.55, 1.527 - 0.012 * (1 - ((i - 4) / 4) ** 2)) for i in range(9)]
    g.tube("MAT_FnInk", mouth, [0.0030] * 9, 5)
    for i, q in enumerate(mouth):
        g.tube("MAT_FnInk", [q + V(-0.002, 0.001, 0.012), q + V(0, -0.004, 0), q + V(0.002, 0.001, -0.011)], [0.0018, 0.0022, 0.0018], 4)
    g.blade("MAT_RvBurlap", [V(0, -0.106, 1.578), V(0.004, -0.128, 1.566), V(0.008, -0.158, 1.548)], [0.034, 0.024], UP, 0.35, -0.2)
    # Barret de palla de l'ala esfilagarsada.
    with group((0.004, 0.004, 1.648), (0.12, -0.13, 0.4)):
        k = 34
        rows = [(0.108, 0.0), (0.16, 0.006), (0.225, -0.012), (0.228, -0.007), (0.16, 0.013), (0.109, 0.012), (0.104, 0.05), (0.094, 0.095), (0.070, 0.113), (0.030, 0.102)]
        obj = loft([[(cos(tau * j / k) * r * (1 + (0.05 * sin(j * 2.7) if r > 0.2 else 0)), sin(tau * j / k) * r * 1.05, z + (0.03 * sin(tau * j / k * 2 + 0.6) * (r - 0.108) / 0.12 if r > 0.108 else 0)) for j in range(k)] for r, z in rows], "Barret", STRAW)
        L._shade(obj, 50)
        add(obj)
        ring(0.1075, 0.008, (0, 0, 0.024), "MAT_RvCanvasRed", a=30, b=6)
    for i in range(26):
        a = g.u(0, tau)
        g.leaf(STRAW, V(cos(a) * 0.095, sin(a) * 0.09 - 0.004, 1.645), polar(a, 0, 0.7) - UP, UP, g.u(0.07, 0.14), 0.010, 0.3, 0.1)
    # Corb parat al braç.
    p = V(0.50, -0.005, 1.425)
    d = V(-0.75, -0.65, 0).normalized()
    ink = "MAT_RvPlasticBlack"
    g.blob(ink, p + UP * 0.070, (0.044, 0.044, 0.092), 14, 9, lambda q: 1 - 0.25 * max(0, -q.z), d + UP * 0.75)
    h = p + d * 0.062 + UP * 0.152
    g.blob(ink, h, (0.031, 0.031, 0.036), 12, 8, None, d)
    g.blade(ink, [h + d * 0.022 + UP * 0.002, h + d * 0.052, h + d * 0.080 - UP * 0.012], [0.024, 0.017], UP, 0.45, -0.25)
    for s in (-1, 1):
        o = d.cross(UP) * s
        for k in range(4):
            g.leaf8(ink, p + UP * (0.105 - 0.013 * k) + o * 0.036 + d * (0.030 - 0.012 * k), -d - UP * (0.62 + 0.10 * k) + o * 0.05, o + UP * 0.35, 0.155 - 0.018 * k, 0.040, -0.12, 0)
        g.blob("MAT_FnGlassAmber", h + d * 0.012 + o * 0.0275 + UP * 0.006, 0.0042, 7, 5)
        g.tube("MAT_FnIron", [p + UP * 0.025 + o * 0.016, p + o * 0.017 - UP * 0.002, p + o * 0.018 + d * 0.022 - UP * 0.010], [0.0045, 0.004, 0.0028], 5)
    for k in (-1, 0, 1):
        g.leaf8(ink, p + UP * 0.032 - d * 0.045, -d - UP * 0.75 + d.cross(UP) * 0.12 * k, UP, 0.135, 0.032, 0.1, 0)
    g.done(60)


ASSETS = {
    "RV_Beehive": (beehive, "Rusc de caixes de fusta amb abelles", "terra", ["exterior", "hort", "camp", "ranxo"]),
    "RV_WellPulley": (well, "Pou de brocal rodó amb corriola i galleda", "terra", ["exterior", "plaça", "pati", "ranxo"]),
    "RV_GardenFountain": (fountain, "Font de jardí de dues copes amb verdet i nenúfars", "terra", ["exterior", "jardí", "plaça", "mansió"]),
    "RV_BirdBath": (bird_bath, "Abeurador d'ocells de pedra amb un ocell de ferro", "terra", ["exterior", "jardí", "cementiri", "mansió"]),
    "RV_GardenGnome": (gnome, "Follet de jardí amb fanalet", "terra", ["exterior", "jardí", "casa", "botí"]),
    "RV_GardenStatue": (statue, "Estàtua de dona amb gerra, sobre pedestal amb heura", "terra", ["exterior", "jardí", "mansió", "cementiri"]),
    "RV_BigNest": (nest, "Niu gran de branques amb tres ous", "terra", ["exterior", "teulada", "església", "ruïnes"]),
    "RV_HedgeStraight": (hedge_straight, "Bardissa retallada, tram de dos metres amb un esvoranc", "terra", ["exterior", "jardí", "carrer", "mansió"]),
    "RV_HedgeCorner": (hedge_corner, "Bardissa retallada, cantonada amb bola", "terra", ["exterior", "jardí", "carrer", "mansió"]),
    "RV_RoseArch": (rose_arch, "Arc de ferro amb rosers; s'hi passa per sota", "terra", ["exterior", "jardí", "mansió", "cementiri"]),
    "RV_TomatoBed": (tomato_bed, "Cavalló d'hort amb barraca de canyes i tomaqueres", "terra", ["exterior", "hort", "ranxo", "casa"]),
    "RV_CompostBin": (compost, "Compostador de taulons amb forca clavada", "terra", ["exterior", "hort", "jardí", "ranxo"]),
    "RV_FirewoodStack": (firewood, "Pila de llenya amb piló i destral", "terra", ["exterior", "ranxo", "campament", "casa"]),
    "RV_ScarecrowCoat": (scarecrow, "Espantaocells amb americana, barret de palla i un corb", "terra", ["exterior", "hort", "camp", "ranxo"]),
}
