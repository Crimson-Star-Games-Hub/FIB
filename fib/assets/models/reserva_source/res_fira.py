"""Fira abandonada (I): cavallets, carrusel, sínia, cotxe de xoc i parades."""
import random
from math import cos, pi, sin, tau
from mathutils import Matrix

import furn_lib as F
import mansion_builder_lib as L
from furn_lib import add, ball, bar, bottle, box, cushion, cyl, group, picture, pipe, ring, sheet, turn
from pilot_car import loft
from res_espectacle_lib import (BLACK, BLUE, BRASS, BULB, CHROME, CREAM, FAMILY, GOLD, GREEN, IRON, RED, SHADOW, blend, bulbs, clone, disc, drape,
                                hoop, limb, mirror, plate, smooth_closed, twist, wheel)

BODY, HAIR = "MAT_FnGesso", "MAT_FnHairCarved"
STEEL, TIN = "MAT_FnSteel", "MAT_RvPaintWhite"

# Potes (davantera dreta, davantera esquerra, darrera dreta, darrera esquerra) amb el cap cap a +X
GALLOP = ([(0.30, 0.86), (0.50, 0.80), (0.56, 0.60), (0.42, 0.47)], [(0.28, 0.86), (0.42, 0.68), (0.36, 0.47), (0.24, 0.36)],
          [(-0.34, 0.90), (-0.46, 0.66), (-0.68, 0.56), (-0.80, 0.38)], [(-0.34, 0.90), (-0.36, 0.64), (-0.56, 0.50), (-0.62, 0.30)])
REAR = ([(0.30, 0.86), (0.52, 0.84), (0.58, 0.64), (0.47, 0.52)], [(0.28, 0.86), (0.50, 0.72), (0.48, 0.52), (0.35, 0.42)],
        [(-0.34, 0.90), (-0.30, 0.62), (-0.52, 0.42), (-0.50, 0.14)], [(-0.34, 0.90), (-0.20, 0.66), (-0.40, 0.44), (-0.36, 0.17)])


def horse(pose=GALLOP, lean=0.0, tris=3200, rich=True, mane=HAIR, saddle=RED, cloth=BLUE):
    """Cavallet de fusta tallada; el cap mira a -Y."""
    with group((0, 0, 0), (0, 0, -pi / 2)):
        with group((-0.3, 0, 0.75), (0, -lean, 0)):
            with group((0.3, 0, -0.75)):
                _horse(pose, tris, rich, mane, saddle, cloth)


def _horse(pose, tris, rich, mane, saddle, cloth):
    def skin():
        limb([(-0.40, 0, 0.93), (-0.24, 0, 0.945), (0.0, 0, 0.90), (0.20, 0, 0.925), (0.34, 0, 0.95)], [(0.115, 0.15), (0.155, 0.18), (0.145, 0.165), (0.15, 0.185), (0.115, 0.15)], BODY, 18, 4)
        limb([(0.24, 0, 0.98), (0.40, 0, 1.13), (0.485, 0, 1.30), (0.52, 0, 1.40)], [(0.095, 0.17), (0.070, 0.125), (0.052, 0.088), (0.050, 0.075)], BODY, 14, 4)
        limb([(0.49, 0, 1.42), (0.60, 0, 1.365), (0.71, 0, 1.265), (0.775, 0, 1.195)], [(0.055, 0.080), (0.052, 0.072), (0.036, 0.046), (0.036, 0.044)], BODY, 12, 4)
        ball(0.062, (0.56, 0, 1.335), BODY, (1.1, 0.95, 1.1), 12)
        for s in (-1, 1):
            limb([(0.485, s * 0.034, 1.47), (0.488, s * 0.046, 1.525), (0.50, s * 0.044, 1.575)], [0.017, 0.022, 0.006], BODY, 8, 3)
            ball(0.10, (-0.32, s * 0.085, 0.90), BODY, (1.25, 0.8, 1.35), 12)
            ball(0.08, (0.27, s * 0.085, 0.90), BODY, (1.0, 0.8, 1.35), 12)
            ball(0.012, (0.775, s * 0.031, 1.212), BODY, segs=8)
        for k, leg in enumerate(pose):
            s = (-1, 1)[k % 2]
            rr = ((0.085, 0.10), 0.047, 0.029, 0.027) if k < 2 else ((0.085, 0.12), 0.055, 0.031, 0.027)
            limb([(x, s * (0.095 if i else 0.075), z) for i, (x, z) in enumerate(leg)], rr, BODY, 10, 4, (0, 1, 0))
    blend(skin, BODY, 0.013 if rich else 0.024, tris, 4)
    for k, leg in enumerate(pose):
        s = (-1, 1)[k % 2]
        (x0, z0), (x1, z1) = leg[-2:]
        d = ((x1 - x0) ** 2 + (z1 - z0) ** 2) ** 0.5
        ux, uz = (x1 - x0) / d, (z1 - z0) / d
        limb([(x1 + ux * q, s * 0.095, z1 + uz * q) for q in (0.005, 0.035, 0.075)], [0.031, 0.036, 0.046], BLACK, 10 if rich else 5, 2 if rich else 1, (0, 1, 0), 0.15 if rich else 0)
    # Crinera i cua de flocs ondulats
    rng = random.Random(4)
    n = 9 if rich else 3
    for i in range(n):
        t = i / (n - 1)
        x, z = 0.505 - 0.30 * t ** 1.2, 1.475 - 0.36 * t
        for s in ((1, -1) if rich else (1,)):
            q = rng.uniform(0.8, 1.15)
            limb([(x + 0.015, 0, z), (x - 0.045, s * 0.055, z + 0.005), (x - 0.085 * q, s * (0.088 + 0.045 * t), z - 0.075), (x - 0.055 * q, s * (0.098 + 0.055 * t), z - 0.155 * q), (x - 0.115, s * (0.095 + 0.055 * t), z - 0.205 * q)],
                 [(0.022, 0.030), (0.020, 0.036), (0.017, 0.034), (0.014, 0.026), 0.006], mane, 6 if rich else 4, 2 if rich else 1, (0, 1, 0), 0.8 if rich else 0)
    limb([(0.515, 0, 1.49), (0.575, 0.012, 1.465), (0.625, 0.02, 1.395), (0.655, 0.01, 1.355)], [0.020, 0.028, 0.020, 0.005], mane, 7, 3 if rich else 1)
    for i in range(6 if rich else 1):
        y = (i - 2.5) * 0.017 if rich else 0.0
        w = rng.uniform(-0.04, 0.04)
        limb([(-0.50, y * 0.4, 1.00), (-0.61, y, 1.01 + w), (-0.70, y * 1.5, 0.86 + w), (-0.68, y * 2.1, 0.68), (-0.77, y * 2.4, 0.52 + w), (-0.84, y * 2.0, 0.50 + w)],
             [0.022, 0.036, 0.040, 0.034, 0.022, 0.005], mane, 7 if rich else 5, 2 if rich else 1, (0, 1, 0), 0.8 if rich else 0)

    def skirt(x0, x1, ang, off, wave=0.0):
        def fn(u, v):
            a = (v - 0.5) * 2 * ang
            x = x0 + (x1 - x0) * u
            k = 1 + wave * abs(sin(a * 5))
            return x, (0.150 + off) * sin(a) * k, 0.905 + (0.170 + off + 0.02 * abs(u - 0.5)) * cos(a) - 0.03 * (abs(a) / ang) ** 3
        return fn
    nu, nv = (6, 16) if rich else (1, 6)
    sheet(skirt(-0.20, 0.17, 1.95, 0.016, 0.04), nu, nv, 0.010, cloth, 60)
    sheet(skirt(-0.17, 0.14, 1.72, 0.030, 0.02), nu, nv, 0.010, GOLD, 60)

    def seat(u, v):
        a = (v - 0.5) * 2 * 1.35
        x = -0.155 + 0.28 * u
        return x, 0.198 * sin(a), 0.905 + (0.212 + 0.075 * max(0, 1 - u * 2.4) ** 1.3 + 0.035 * max(0, u - 0.8) * 5) * cos(a)
    sheet(seat, 8 if rich else 3, 12 if rich else 5, 0.016, saddle, 60)
    if not rich:
        return
    for s in (-1, 1):
        pipe([(0.0, s * 0.193, 0.92), (0.03, s * 0.222, 0.76), (0.03, s * 0.222, 0.70)], 0.007, saddle, 0.03, 6, 3)
        ring(0.034, 0.006, (0.03, s * 0.222, 0.668), BRASS, (pi / 2, 0, 0), 14, 6)
        ball(0.0145, (0.625, s * 0.053, 1.385), "MAT_RvPlasticBlack", segs=10)
        limb([(0.60, s * 0.052, 1.388), (0.627, s * 0.061, 1.404), (0.652, s * 0.047, 1.386)], [0.004, 0.007, 0.003], BODY, 6, 2)
        pipe([(0.725, s * 0.046, 1.24), (0.60, s * 0.115, 1.17), (0.40, s * 0.135, 1.14), (0.12, s * 0.06, 1.135)], 0.0055, saddle, 0.10, 6, 5)
        ring(0.017, 0.004, (0.727, s * 0.044, 1.24), BRASS, (pi / 2, 0, 0), 12, 5)
        disc(0.022, 0.0, 0.0, GOLD, segs=12)
        F.P[-1].location = (0.505, s * 0.062, 1.395)
    # Capçada i pitral
    for (x, z), (ry, rz), tilt in (((0.695, 1.285), (0.043, 0.054), 0.85), ((0.525, 1.405), (0.060, 0.092), 0.45)):
        with group((x, 0, z), (0, -tilt + pi / 2 + 0.0, 0)):
            pipe([(rz * cos(a), ry * sin(a), 0) for a in (tau * i / 16 for i in range(17))], 0.0065, saddle, 0.0, 6, 1)
    for k, s in ((k, s) for k in range(5) for s in (-1, 1)):
        a = 0.25 + k * 0.30
        x, y = 0.455 - 0.24 * (1 - cos(a)) * 1.1, s * 0.158 * sin(a)
        ball(0.019, (x, y, 0.965 - 0.02 * cos(a) + 0.03 * a), GOLD, segs=8)
    pipe([(0.455 - 0.24 * (1 - cos(a)) * 1.1, 0.153 * sin(a), 0.965 - 0.02 * cos(a) + 0.03 * abs(a)) for a in (-1.65 + 3.3 * i / 14 for i in range(15))], 0.011, saddle, 0.0, 6, 1)


def on_pole(pose, lean, **kw):
    def make():
        turn([(0, 0), (0.30, 0), (0.31, 0.02), (0.29, 0.045), (0.20, 0.055), (0.10, 0.075), (0.055, 0.12), (0, 0.12)], "MAT_RvCastIron", segs=28)
        ring(0.235, 0.008, (0, 0, 0.055), BRASS, b=6)
        horse(pose, lean, **kw)
        twist(0.021, 0.10, 2.05, 9, BRASS, segs=8, per=7)
        turn([(0, 2.02), (0.028, 2.03), (0.034, 2.06), (0.022, 2.09), (0.036, 2.13), (0.024, 2.17), (0, 2.185)], BRASS, segs=14)
    return make


def carousel():
    """Carrusel de 6 m: tarima, tambor de miralls, corona amb bombetes i la lona amb un drap esqueixat."""
    n, R = 12, 3.0

    def poly(r, z, off=0.0):
        return [(r * cos(tau * (i + off) / n), r * sin(tau * (i + off) / n), z) for i in range(n)]
    add(loft([poly(R - 0.10, 0.0), poly(R - 0.10, 0.20)], "Socol", "MAT_RvWoodRed"))
    add(loft([poly(R, 0.17), poly(R, 0.30)], "Tarima", "MAT_FnPine"))
    hoop([[(q * cos(a), q * sin(a), z) for q, z in ((R + 0.003, 0.185), (R + 0.03, 0.19), (R + 0.03, 0.285), (R + 0.003, 0.29))] for a in (tau * i / n for i in range(n))], GOLD, 20)
    add(loft([poly(0.62, 0.28), poly(0.62, 0.55), poly(0.55, 0.60), poly(0.55, 2.75), poly(0.70, 2.95), poly(0.70, 3.05)], "Tambor", "MAT_RvWoodWhite"))
    for i in range(n):
        a = tau * (i + 0.5) / n
        with group((0, 0, 0), (0, 0, a + pi / 2)):
            y = -0.55 * cos(pi / n)
            plate([(-0.105, 0.72), (0.105, 0.72), (0.105, 2.2), (0.06, 2.42), (0, 2.50), (-0.06, 2.42), (-0.105, 2.2)], y - 0.016, y + 0.01, GOLD if i % 2 else RED, 0.004)
            plate([(-0.075, 0.78), (0.075, 0.78), (0.075, 2.16), (0.04, 2.34), (0, 2.39), (-0.04, 2.34), (-0.075, 2.16)], y - 0.021, y - 0.012, CHROME if i != 4 else SHADOW)
            # Corona de rètols amb mirall i bombetes
            y = -(R - 0.05) * cos(pi / n)
            w = (R - 0.05) * sin(pi / n)
            tilt = 0.24 if i == 7 else 0.0
            with group((0, y, 3.02), (0, tilt, 0)):
                top = [(w * 0.99, 0.0), (w * 0.99, 0.34), (w * 0.62, 0.40), (w * 0.32, 0.58), (0, 0.66)]
                plate(mirror([(x, z) for x, z in reversed(top)] + [(w * 0.5, -0.10), (0, -0.16)]), -0.02, 0.02, CREAM if i % 2 else RED, 0.006)
                plate(smooth_closed([(0, 0.02), (0.20, 0.10), (0.28, 0.24), (0.16, 0.40), (0, 0.48), (-0.16, 0.40), (-0.28, 0.24), (-0.20, 0.10)], 1), -0.034, -0.015, GOLD)
                plate(smooth_closed([(0, 0.07), (0.15, 0.13), (0.22, 0.24), (0.12, 0.36), (0, 0.42), (-0.12, 0.36), (-0.22, 0.24), (-0.15, 0.13)], 1), -0.039, -0.030, CHROME)
                for k in range(3):
                    if (i * 3 + k) % 7 != 3:
                        x = w * (-0.7 + 0.7 * k)
                        ball(0.028, (x, -0.035, 0.03 - 0.10 * (1 - abs(x) / w)), BULB, segs=5)
        # Lona: un tros falta i un penja
        a0, a1 = tau * i / n, tau * (i + 1) / n
        if i == 4:
            bar((0.10 * cos(a0), 0.10 * sin(a0), 4.12), ((R - 0.1) * cos(a0), (R - 0.1) * sin(a0), 3.30), 0.05, 0.05, "MAT_FnPine")
            continue

        def gore(u, v, a0=a0, a1=a1, i=i):
            a = a0 + (a1 - a0) * u
            q = 0.08 + (R - 0.06) * v
            sag = 0.10 * sin(pi * v) + 0.05 * sin(pi * u) * v
            hang = 0.55 * max(0, u - 0.35) * max(0, v - 0.4) if i == 3 else 0
            k = cos(pi / n) / cos(a - (a0 + a1) / 2)
            return q * k * cos(a), q * k * sin(a), 4.20 - 0.86 * v ** 0.85 - sag - hang
        sheet(gore, 3, 4, 0.012, "MAT_RvCanvasRed" if i % 2 else "MAT_RvCanvasSand", 60)
    turn([(0, 4.10), (0.16, 4.12), (0.20, 4.20), (0.10, 4.27), (0.14, 4.36), (0.16, 4.46), (0.10, 4.55), (0.03, 4.60), (0.012, 4.86), (0, 4.87)], GOLD, segs=18)
    # Cavallets: dues mides de cos, repetits
    i0 = len(F.P)
    horse(GALLOP, 0.05, 275, False, HAIR, RED, BLUE)
    a = F.P[i0:]
    del F.P[i0:]
    horse(REAR, 0.28, 275, False, GOLD, BLUE, RED)
    b = F.P[i0:]
    del F.P[i0:]
    for k in range(8):
        t = tau * k / 8 + 0.2
        r = 2.25 if k % 2 else 1.50
        x, y = r * cos(t), r * sin(t)
        if k == 5:
            # Ajagut a la tarima: es compensa que el cos quedi lluny de l'origen
            g = t + 1.9
            clone(a, (2.05 * cos(t) - 0.89 * cos(g), 2.05 * sin(t) - 0.89 * sin(g), 0.375), (0.0, 1.47, g))
        else:
            clone(b if k % 3 == 0 else a, (x, y, 0.32 + 0.22 * (k % 3)), (0, 0, t + pi))
        if k != 5:
            cyl(0.022, 3.25, (x, y, 1.90), BRASS, segs=6)
        else:
            cyl(0.022, 1.30, (x, y, 2.90), BRASS, (0.12, 0.05, 0), 8)
    for o in a + b:
        L.bpy.data.objects.remove(o, do_unlink=True)
    for i in range(n):
        a = tau * i / n
        cyl(0.028, 3.0, ((R - 0.14) * cos(a), (R - 0.14) * sin(a), 1.78), BRASS, segs=6)


def _cabin(paint, rich=True):
    """Barqueta rodona de sínia amb sostret; penja de l'eix, a z = 0."""
    m = 20 if rich else 12
    turn([(0, -1.62), (0.30, -1.62), (0.46, -1.55), (0.56, -1.38), (0.585, -1.10), (0.60, -0.98), (0.56, -0.98), (0.53, -1.34), (0.42, -1.44), (0, -1.45)], paint, segs=m, angle=50)
    ring(0.585, 0.022, (0, 0, -0.975), BRASS if rich else CREAM, a=m, b=6 if rich else 4)
    turn([(0, -0.10), (0.05, -0.11), (0.30, -0.20), (0.62, -0.36), (0.66, -0.42), (0.63, -0.42), (0.30, -0.25), (0, -0.16)], paint, segs=m, angle=50)
    for i in range(4):
        a = tau * (i + 0.5) / 4
        cyl(0.014, 0.66, (0.56 * cos(a), 0.56 * sin(a), -0.68), STEEL, segs=6)
    cyl(0.024, 0.17, (0, 0, -0.06), IRON, segs=8)
    if not rich:
        return
    for i in range(m):
        a = tau * (i + 0.5) / m
        if i in (4, 13):
            continue
        with group((0.645 * cos(a), 0.645 * sin(a), -0.415), (0, 0, a + pi / 2)):
            plate([(-0.095, 0.02), (0.095, 0.02), (0.085, -0.05), (0, -0.095), (-0.085, -0.05)], -0.006, 0.006, CREAM if i % 2 else RED)
    turn([(0.23, 0), (0.50, 0), (0.515, 0.03), (0.50, 0.055), (0.25, 0.055), (0.23, 0.03), (0.23, 0.0)], "MAT_FnVinylTan", (0, 0, -1.22), segs=24)
    turn([(0, 0), (0.24, 0), (0.24, 0.2), (0, 0.2)], paint, (0, 0, -1.44), segs=16)
    cyl(0.030, 0.62, (0, 0, -0.97), STEEL, segs=10)
    turn([(0, 0), (0.17, 0), (0.185, 0.012), (0.17, 0.03), (0, 0.035)], CREAM, (0, 0, -0.70), segs=20)
    for i in range(3):
        a = tau * i / 3
        ring(0.022, 0.006, (0.15 * cos(a), 0.15 * sin(a), -0.655), STEEL, (pi / 2, 0, a), 10, 5)
    # Portella amb frontisses i número
    with group((0, 0, 0), (0, 0, 0.06)):
        def door(u, v):
            a = -pi / 2 + (u - 0.5) * 0.92
            z = -1.36 + 0.36 * v
            q = 0.578 + 0.025 * v + 0.004
            return q * cos(a), q * sin(a), z
        sheet(door, 6, 3, 0.012, CREAM, 60)
        for z in (-1.28, -1.08):
            cyl(0.012, 0.06, (0.60 * cos(-pi / 2 - 0.47), 0.60 * sin(-pi / 2 - 0.47), z), STEEL, segs=8)
        pipe([(0.15, -0.585, -1.16), (0.15, -0.625, -1.16), (0.24, -0.595, -1.16)], 0.008, STEEL, 0.02, 6)
    turn([(0, 0), (0.09, 0), (0.09, 0.006), (0, 0.006)], GOLD, (0, -0.607, -1.18), (pi / 2, 0, 0), 20)
    for i in range(8):
        a = tau * i / 8 + 0.3
        disc(0.018, 0, 0, GOLD, segs=8)
        F.P[-1].location, F.P[-1].rotation_euler = (0.518 * cos(a), 0.518 * sin(a), -1.455), (pi / 2, 0, a + pi / 2)


def ferris_cabin():
    """Cabina caiguda a terra, una mica inclinada."""
    with group((0, 0, 1.60), (0.0, 0.0, 0)):
        _cabin(BLUE)
    F.settle()


def ferris_wheel():
    """Sínia petita de sis metres amb vuit cabines, cavallets de gelosia i taquilla de comandament."""
    c, R, n = 3.75, 2.55, 8
    for s in (-1, 1):
        y = s * 0.80
        for rr, q in ((R, 0.035), (R * 0.62, 0.024)):
            ring(rr, q, (0, y, c), RED, (pi / 2, 0, 0), 32, 6)
        for i in range(n):
            a = tau * i / n + pi / 8
            p = (cos(a), sin(a))
            pipe([(0.12 * p[0], y, c + 0.12 * p[1]), (R * p[0], y, c + R * p[1])], 0.024, CREAM, 0, 6, 1)
            b = a + tau / n
            pipe([(R * 0.62 * p[0], y, c + R * 0.62 * p[1]), (R * cos(a + pi / n), y, c + R * sin(a + pi / n)), (R * 0.62 * cos(b), y, c + R * 0.62 * sin(b))], 0.014, CREAM, 0, 5, 1)
            for k in range(4):
                if (i * 4 + k) % 9 != 4 and s < 0:
                    g = a + tau / n * k / 4
                    ball(0.034, (R * cos(g), y - 0.045, c + R * sin(g)), BULB, segs=6)
        # Peus en A, separats de la roda
        yy = s * 1.02
        for sx in (-1, 1):
            bar((sx * 1.75, yy + s * 0.22, 0.10), (sx * 0.06, yy, c + 0.02), 0.11, 0.07, GREEN)
            box((0.50, 0.42, 0.12), (sx * 1.75, yy + s * 0.22, 0.06), "MAT_RvConcrete", 0.02)
            for t in (0.15, 0.42):
                bar((sx * (1.75 - 1.69 * t), yy + s * 0.22 * (1 - t), 0.10 + 3.67 * t), (-sx * (1.75 - 1.69 * (t + 0.24)), yy + s * 0.22 * (1 - t - 0.24), 0.10 + 3.67 * (t + 0.24)), 0.045, 0.03, GREEN)
        cyl(0.20, 0.10, (0, yy, c), IRON, (pi / 2, 0, 0), 18, 0.01)
    cyl(0.075, 2.36, (0, 0, c), STEEL, (pi / 2, 0, 0), 14)
    cyl(0.17, 1.80, (0, 0, c), RED, (pi / 2, 0, 0), 16, 0.02)
    for i in range(n):
        a = tau * i / n + pi / 8
        x, z = R * cos(a), c + R * sin(a)
        cyl(0.020, 1.66, (x, 0, z), IRON, (pi / 2, 0, 0), 8)
        if i == 6:
            continue
        with group((x, 0, z), (0, (0.05, -0.1, 0.0, 0.16, 0.0, -0.05, 0, 0.09)[i], 0), 0.70):
            _cabin((BLUE, "MAT_RvPaintYellow", GREEN)[i % 3], False)
    # Motor i palanca
    box((0.62, 0.42, 0.50), (0.0, 1.06, 0.26), GREEN, 0.03)
    cyl(0.13, 0.36, (0.0, 1.06, 0.60), IRON, (0, pi / 2, 0), 16, 0.015)
    ring(0.24, 0.03, (0.22, 1.06, 0.60), IRON, (0, pi / 2, 0), 20, 6)
    pipe([(-0.24, 0.90, 0.45), (-0.24, 0.80, 0.80), (-0.24, 0.72, 1.12)], 0.014, STEEL, 0.05, 8)
    ball(0.032, (-0.24, 0.715, 1.13), "MAT_FnBakelite", segs=10)
    box((1.30, 0.80, 0.14), (0, -1.00, 0.07), "MAT_FnPine", 0.012)


def bumper_car():
    """Cotxe de xoc amb faldó de goma, seient, volant i perxa de contacte."""
    out = smooth_closed([(0, -0.88), (0.38, -0.84), (0.56, -0.58), (0.58, 0.0), (0.57, 0.46), (0.40, 0.72), (0, 0.78), (-0.40, 0.72), (-0.57, 0.46), (-0.58, 0.0), (-0.56, -0.58), (-0.38, -0.84)], 4)

    def rr(k, z, dy=0.0, sq=1.0):
        return [(x * k, y * k * sq + dy, z) for x, y in out]
    o = loft([rr(0.94, 0.10), rr(1.0, 0.13), rr(1.045, 0.19), rr(1.05, 0.25), rr(1.02, 0.31), rr(0.95, 0.33)], "Goma", "MAT_FnRubber")
    L._shade(o, 60)
    add(o)
    paint = RED
    # Carrosseria: closca oberta feta amb seccions
    shell = loft([rr(0.93, 0.31), rr(0.95, 0.36), rr(0.93, 0.44), rr(0.88, 0.50), rr(0.80, 0.52), rr(0.76, 0.50), rr(0.74, 0.36)], "Closca", paint)
    L._shade(shell, 50)
    add(shell)
    nose = loft([[(w * cos(a), y, 0.44 + h * sin(a)) for a in (pi * j / 14 for j in range(15))] for y, w, h in ((-0.76, 0.24, 0.05), (-0.70, 0.37, 0.15), (-0.55, 0.45, 0.245), (-0.36, 0.475, 0.29), (-0.20, 0.47, 0.335), (-0.16, 0.45, 0.31))], "Morro", paint)
    L._shade(nose, 50)
    add(nose)
    back = loft([[(w * cos(a), y, 0.44 + h * sin(a)) for a in (pi * j / 14 for j in range(15))] for y, w, h in ((0.30, 0.42, 0.44), (0.36, 0.46, 0.47), (0.46, 0.45, 0.42), (0.58, 0.36, 0.22), (0.68, 0.24, 0.07))], "Cua", paint)
    L._shade(back, 50)
    add(back)
    # Franges, fars i reixeta
    def stripe(u, v):
        y = -0.725 + 0.52 * v
        h = 0.10 + 0.24 * min(1, v * 1.25) ** 0.6
        return (u - 0.5) * 0.20, y, 0.449 + h
    sheet(stripe, 2, 8, 0.010, CREAM, 60)
    for s in (-1, 1):
        turn([(0, -0.05), (0.05, -0.04), (0.078, 0.02), (0.082, 0.06), (0.072, 0.065), (0.0, 0.062)], CHROME, (s * 0.25, -0.655, 0.55), (pi / 2, 0, 0), 20)
        turn([(0, 0), (0.070, 0), (0.055, 0.016), (0, 0.022)], "MAT_FnGlassDirty" if s < 0 else "MAT_FnGlassClear", (s * 0.25, -0.718, 0.55), (pi / 2, 0, 0), 18)
        pipe([(s * 0.505, -0.50, 0.46), (s * 0.55, -0.10, 0.475), (s * 0.545, 0.35, 0.46)], 0.012, CHROME, 0.2, 6, 5)
    for i in range(5):
        box((0.20 - 0.018 * abs(i - 2), 0.012, 0.010), (0, -0.790 + 0.004 * abs(i - 2), 0.385 + 0.025 * i), CHROME, 0.003)
    # Interior
    box((0.78, 0.72, 0.02), (0, 0.05, 0.345), "MAT_FnRubber", 0.0)
    cushion((0.74, 0.34, 0.13), (0, 0.16, 0.43), "MAT_FnVinylBlack", 0.25, r=0.05, piping=CREAM, sag=0.02, seed=1)
    cushion((0.72, 0.40, 0.12), (0, 0.315, 0.64), "MAT_FnVinylBlack", 0.2, (pi / 2 - 0.18, 0, 0), r=0.05, piping=CREAM, seed=2)
    pipe([(0, -0.26, 0.55), (0, -0.16, 0.68), (0, -0.10, 0.745)], 0.018, IRON, 0.05)
    with group((0, -0.095, 0.75), (0.62, 0, 0)):
        ring(0.155, 0.014, (0, 0, 0), "MAT_FnBakelite", a=28, b=8)
        for i in range(3):
            a = tau * i / 3 + pi / 2
            bar((0.02 * cos(a), 0.02 * sin(a), -0.006), (0.15 * cos(a), 0.15 * sin(a), 0), 0.022, 0.006, CHROME)
        turn([(0, -0.02), (0.035, -0.015), (0.03, 0.012), (0, 0.016)], CHROME, segs=14)
    # Perxa amb la seva sabata
    pipe([(0, 0.50, 0.74), (0, 0.60, 1.5), (0, 0.74, 2.42), (0, 0.66, 2.56)], 0.015, STEEL, 0.25, 8, 5)
    cyl(0.032, 0.14, (0, 0.505, 0.84), IRON, (-0.06, 0, 0), 12, 0.006)
    limb([(0, 0.77, 2.565), (0, 0.66, 2.585), (0, 0.54, 2.565)], [(0.03, 0.008), (0.04, 0.012), (0.03, 0.006)], BRASS, 8, 3)
    turn([(0, 0), (0.105, 0), (0.105, 0.007), (0, 0.007)], CREAM, (0, 0.655, 0.60), (-pi / 2 + 0.95, 0, 0), 22)
    # El faldó de goma frega la pista: les rodes no es veuen
    F.bpy.context.view_layer.update()
    for obj in F.P:
        obj.matrix_world = Matrix.Translation((0, 0, -0.098)) @ obj.matrix_world


ASSETS = {
    "RV_CarouselHorse": (on_pole(GALLOP, 0.05), "Cavallet de carrusel al galop, amb barra i peu", "terra", ["fira", "platja", "botiga", "parc"]),
    "RV_CarouselHorseRearing": (on_pole(REAR, 0.42, mane=GOLD, saddle=BLUE, cloth=RED), "Cavallet de carrusel encabritat", "terra", ["fira", "platja", "mansió"]),
    "RV_Carousel": (carousel, "Carrusel abandonat de sis metres, amb la lona estripada i un cavallet caigut", "terra", ["fira", "platja", "plaça", "monument"]),
    "RV_FerrisCabin": (ferris_cabin, "Cabina de sínia solta", "terra", ["fira", "deixalleria", "platja"]),
    "RV_FerrisWheel": (ferris_wheel, "Sínia petita sencera, amb una cabina de menys", "terra", ["fira", "platja", "plaça", "monument"]),
    "RV_BumperCar": (bumper_car, "Cotxe de xoc amb perxa (davant cap a -Y)", "terra", ["fira", "platja", "deixalleria"]),
}
