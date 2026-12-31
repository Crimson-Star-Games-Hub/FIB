"""Fira abandonada (III): circ, festa major, falles i focs."""
import random
from math import cos, pi, sin, tau

import furn_lib as F
import mansion_builder_lib as L
from furn_lib import add, ball, bar, box, cushion, cyl, group, pipe, ring, sheet, turn
from pilot_car import loft
from res_espectacle_lib import (BLACK, BLUE, BRASS, BULB, CHROME, CREAM, FAMILY, GOLD, GREEN, IRON, RED, SHADOW, blend, bulbs, clone, disc, drape,
                                head, hoop, limb, mirror, plate, smooth_closed, twist, wheel)

SKIN, YELLOW, ROPE = "MAT_FnPolychrome", "MAT_RvPaintYellow", "MAT_RvRope"
CR, CS = "MAT_RvCanvasRed", "MAT_RvCanvasSand"


def circus_tent():
    """Vela petita de circ, 6 m: faldó de ratlles, entrada recollida, pal central, vents i banderí."""
    n, R, H, T = 16, 3.0, 2.1, 4.3
    for i in range(n):
        a0, a1 = tau * (i - 0.5) / n, tau * (i + 0.5) / n
        m = CR if i % 2 else CS

        def top(u, v, a0=a0, a1=a1, i=i):
            a = a0 + (a1 - a0) * u
            q = 0.10 + (R + 0.10 - 0.10) * v
            return q * cos(a), q * sin(a), T - (T - H) * v ** 0.72 - 0.05 * sin(pi * u) * v
        sheet(top, 3, 7, 0.012, m, 60)

        def val(u, v, a0=a0, a1=a1):
            a = a0 + (a1 - a0) * u
            q = R + 0.115 + 0.02 * v
            return q * cos(a), q * sin(a), H + 0.02 - (0.16 + 0.16 * sin(pi * u) ** 0.7) * v
        sheet(val, 6, 1, 0.010, CS if i % 2 else CR, 60)
        if i == 12:
            continue

        def wall(u, v, a0=a0, a1=a1, i=i):
            a = a0 + (a1 - a0) * u
            q = R - 0.02 + 0.05 * sin(u * tau * 2 + i) * v + 0.10 * v ** 2
            return q * cos(a), q * sin(a), H - 0.04 - (H - 0.06) * v
        sheet(wall, 6, 3, 0.010, m, 60)
    for s in (-1, 1):
        # Cortina d'entrada recollida, amb cordó
        with group((0, -R + 0.05, 0)):
            drape(s * 0.60, s * 0.08, 0.03, H - 0.02, 0, CS if s > 0 else CR, 4, 0.045, 14, 10, 0.62)
            ring(0.10, 0.016, (s * 0.52, 0, 0.98), GOLD, (0.2, 0, 0), 14, 6)
        a = -pi / 2 + s * tau / n * 0.5
        cyl(0.035, H, ((R - 0.02) * cos(a), (R - 0.02) * sin(a), H / 2), "MAT_FnPine", segs=8)
    cyl(0.055, T + 0.35, (0, 0, (T + 0.35) / 2), "MAT_FnPine", segs=12)
    turn([(0, T - 0.10), (0.17, T - 0.08), (0.14, T + 0.02), (0.07, T + 0.08), (0, T + 0.1)], GOLD, segs=16)
    turn([(0, T + 0.32), (0.05, T + 0.35), (0.06, T + 0.40), (0.03, T + 0.45), (0, T + 0.47)], GOLD, segs=12)
    cyl(0.012, 0.6, (0, 0, T + 0.74), IRON, segs=8)
    sheet(lambda u, v: (0.62 * u, 0.06 * sin(u * 7), T + 1.02 - 0.05 * u - (0.30 * (1 - u)) * (v - 0.0) - 0.15 * u), 8, 2, 0.006, RED)
    for i in range(8):
        a = tau * (i + 0.25) / 8
        c, s = cos(a), sin(a)
        pipe([((R + 0.08) * c, (R + 0.08) * s, H + 0.02), ((R + 0.75) * c, (R + 0.75) * s, 0.10)], 0.010, ROPE, 0, 5, 1)
        with group(((R + 0.77) * c, (R + 0.77) * s, 0.08), (0.35 * -s, 0.35 * c, 0)):
            limb([(0, 0, -0.08), (0, 0, 0.0), (0, 0, 0.09)], [0.020, 0.026, 0.024], "MAT_FnPine", 6, 1, (0, 1, 0), 0.4)
    # Pista: vorada de blocs corbats per dins
    for i in range(14):
        a0, a1 = tau * i / 14 + 0.02, tau * (i + 1) / 14 - 0.02
        if i in (10,):
            continue
        rows = [[(q * cos(a), q * sin(a), z) for q, z in ((1.85, 0.0), (2.10, 0.0), (2.10, 0.26), (2.06, 0.30), (1.89, 0.30), (1.85, 0.26))] for a in (a0 + (a1 - a0) * k / 3 for k in range(4))]
        o = loft(rows, "Vorada", RED if i % 2 else CREAM)
        L._shade(o, 30)
        add(o)
    F.settle()


def circus_cannon():
    """Canó de l'home bala: tub llarg amb anelles, sobre cureny de rodes."""
    with group((0, 0.12, 1.05), (-0.62, 0, 0)):
        with group((0, 0, 0), (pi / 2, 0, 0)):
            turn([(0, -1.02), (0.05, -1.01), (0.085, -0.96), (0.06, -0.91), (0.09, -0.88), (0.24, -0.82), (0.325, -0.70), (0.34, -0.55), (0.33, 0.2), (0.305, 1.45), (0.33, 1.50), (0.375, 1.58), (0.375, 1.66), (0.34, 1.68),
                  (0.275, 1.66), (0.262, 1.2), (0.262, 0.6), (0, 0.6)], RED, segs=36)
            cyl(0.268, 0.01, (0, 0, 0.62), SHADOW, segs=28)
            for z, r in ((-0.62, 0.345), (-0.15, 0.343), (0.42, 0.335), (1.05, 0.326)):
                turn([(r - 0.03, z - 0.045), (r + 0.004, z - 0.045), (r + 0.020, z - 0.02), (r + 0.020, z + 0.02), (r + 0.004, z + 0.045), (r - 0.03, z + 0.045)], GOLD, segs=36)
            for i in range(5):
                for k, z in enumerate((0.13, 0.74)):
                    a = tau * i / 5 + 0.3 * k
                    q = 0.335 if k == 0 else 0.322
                    pts = [(0.105 * (1 if j % 2 == 0 else 0.42) * sin(pi * j / 5), 0.105 * (1 if j % 2 == 0 else 0.42) * cos(pi * j / 5)) for j in range(10)]
                    with group((q * cos(a), q * sin(a), z), (0, 0, a + pi / 2)):
                        plate(pts, -0.012, 0.03, CREAM, 0.002)
            pipe([(0, 0.33, -0.70), (0, 0.42, -0.74), (0.03, 0.48, -0.66), (0.0, 0.52, -0.55)], 0.008, ROPE, 0.05, 6)
            for s in (-1, 1):
                cyl(0.055, 0.24, (s * 0.38, 0, 0.0), IRON, (0, pi / 2, 0), 16, 0.005)
    # Cureny: dues galtes, eix, cua i rodes
    cheek = smooth_closed([(-0.42, 0.42), (-0.30, 0.78), (-0.02, 1.06), (0.13, 1.17), (0.27, 1.08), (0.34, 0.80), (0.62, 0.50), (1.28, 0.18), (1.30, 0.06), (1.10, 0.05), (0.5, 0.24), (0.1, 0.36)], 3)
    for s in (-1, 1):
        plate(cheek, -0.045, 0.045, BLUE, 0.010, (s * 0.435, 0, 0), (0, 0, pi / 2))
        wheel(0.52, 0.085, (s * 0.60, 0.04, 0.52), YELLOW, spokes=12)
        ring(0.075, 0.016, (s * 0.485, 0.115, 1.05), BRASS, (0, pi / 2, 0), 18, 6)
        for y, z in ((-0.20, 0.72), (0.30, 0.66), (0.72, 0.36), (1.12, 0.14)):
            turn([(0, 0), (0.020, 0), (0.016, 0.012), (0, 0.016)], BRASS, (s * 0.479, y, z), (0, s * pi / 2, 0), 10)
    cyl(0.045, 1.16, (0, 0.04, 0.52), IRON, (0, pi / 2, 0), 12)
    for y, z in ((0.62, 0.27), (1.14, 0.12), (-0.24, 0.56)):
        box((0.80, 0.09, 0.09), (0, y, z), BLUE, 0.010)
    with group((0, 0.98, 0.0)):
        cyl(0.018, 0.62, (0, -0.42, 0.62), IRON, segs=10)
        ring(0.10, 0.012, (0, -0.42, 0.68), IRON, a=18, b=6)


def cage_wagon():
    """Gàbia de feres amb rodes: barrots, cornisa tallada, porta oberta i palla."""
    W, D, z0, z1 = 2.5, 1.35, 0.78, 2.35
    box((W, D, 0.10), (0, 0, z0 - 0.05), "MAT_FnPine", 0.01)
    for s in (-1, 1):
        box((W + 0.08, 0.06, 0.20), (0, s * (D / 2 + 0.005), z0 - 0.06), RED, 0.012)
        box((W + 0.08, 0.06, 0.12), (0, s * (D / 2 + 0.005), z1), RED, 0.012)
        for x in (-W / 2 + 0.04, W / 2 - 0.04):
            box((0.10, 0.10, z1 - z0), (x, s * (D / 2 - 0.02), (z0 + z1) / 2), RED, 0.012)
            twist(0.028, z0 + 0.05, z1 - 0.07, 3, GOLD, (x, s * (D / 2 + 0.045)), 8, 0.16, 7)
        # Cornisa retallada amb volutes
        top = [(0, 0.38), (0.22, 0.34), (0.34, 0.22), (0.62, 0.20), (0.80, 0.27), (1.02, 0.22), (1.12, 0.10), (1.27, 0.09), (1.27, 0.0), (0, 0.0)]
        plate(mirror(top), -0.022, 0.022, CREAM, 0.008, (0, s * (D / 2 + 0.012), z1 + 0.055))
        for x, r in ((0, 0.13), (-0.80, 0.075), (0.80, 0.075)):
            turn([(0, 0), (r, 0), (r * 1.04, 0.010), (r * 0.7, 0.022), (r * 0.5, 0.014), (0, 0.035)], GOLD, (x, s * (D / 2 + 0.032), z1 + 0.22 - (0.07 if x else 0)), (s * -pi / 2 if s > 0 else pi / 2, 0, 0), 20)
        for k in range(-5, 6):
            if k:
                box((0.13, 0.014, 0.035), (k * 0.205, s * (D / 2 + 0.036), z0 - 0.06), GOLD, 0.005, segs=1)
        for i in range(17):
            x = -W / 2 + 0.16 + (W - 0.32) * i / 16
            if s < 0 and 5 <= i <= 11:
                continue
            if s > 0 and i == 6:
                pipe([(x, D / 2 - 0.02, z0), (x - 0.02, D / 2 - 0.0, z0 + 0.5), (x - 0.13, D / 2 + 0.12, z0 + 0.85), (x - 0.02, D / 2 - 0.02, z1 - 0.3), (x, D / 2 - 0.02, z1 - 0.05)], 0.013, IRON, 0.2, 7)
                continue
            cyl(0.013, z1 - z0, (x, s * (D / 2 - 0.02), (z0 + z1) / 2), IRON, segs=7)
        box((W - 0.2, 0.020, 0.045), (0, s * (D / 2 - 0.02), z0 + 1.05), IRON, 0.003) if s > 0 else None
    for x in (-0.485, 0.485):
        box((0.05, 0.05, z1 - z0 - 0.05), (x, -D / 2 + 0.02, (z0 + z1) / 2), IRON, 0.006)
    # Porta oberta cap enfora
    with group((-0.455, -D / 2 - 0.035, z0 + 0.06), (0, 0, -1.95 + pi)):
        with group((0, 0, 0), (0, 0, pi)):
            for z in (0.03, 0.72, 1.36):
                box((0.90, 0.030, 0.045), (0.45, 0, z), IRON, 0.004)
            for x in (0.015, 0.885):
                box((0.04, 0.030, 1.38), (x, 0, 0.69), IRON, 0.004)
            for i in range(1, 7):
                cyl(0.013, 1.34, (0.13 * i - 0.005, 0, 0.69), IRON, segs=7)
            box((0.12, 0.05, 0.10), (0.83, -0.01, 0.72), BRASS, 0.008)
    for s in (-1, 1):
        box((0.05, D - 0.14, z1 - z0 - 0.04), (s * (W / 2 - 0.05), 0, (z0 + z1) / 2), "MAT_RvWoodRed", 0.004)
        plate(smooth_closed([(0, 0.55), (0.35, 0.40), (0.42, 0), (0.35, -0.40), (0, -0.55), (-0.35, -0.40), (-0.42, 0), (-0.35, 0.40)], 3), -0.008, 0.008, CREAM, 0.004, (s * (W / 2 - 0.02), 0, 1.56), (0, 0, pi / 2))

    def roof(u, v):
        y = (v - 0.5) * (D + 0.10)
        return (u - 0.5) * (W + 0.02), y, z1 + 0.055 + 0.22 * (1 - (2 * v - 1) ** 2)
    sheet(roof, 2, 10, 0.03, "MAT_RvPaintMaroon", 50)
    # Tren de rodes: davanter més petit i giratori, amb llança
    for x, r in ((-0.80, 0.33), (0.80, 0.42)):
        box((0.16, D - 0.3, 0.11), (x, 0, r + 0.02), "MAT_FnOak", 0.01)
        for s in (-1, 1):
            wheel(r, 0.07, (x, s * (D / 2 + 0.03), r), YELLOW, spokes=10, rot=(0, 0, s * pi / 2))
            pipe([(x - 0.28, s * 0.42, z0 - 0.12), (x, s * 0.42, r + 0.085), (x + 0.28, s * 0.42, z0 - 0.12)], 0.018, IRON, 0.2, 6)
    cyl(0.17, 0.05, (-0.80, 0, z0 - 0.125), IRON, segs=20)
    pipe([(-0.86, 0, 0.36), (-1.45, 0, 0.30), (-2.15, 0.05, 0.05)], 0.032, "MAT_FnOak", 0.3, 8)
    ring(0.05, 0.010, (-2.19, 0.055, 0.05), IRON, a=14, b=6)
    # Palla i abeurador
    rng = random.Random(3)

    def straw():
        for i in range(12):
            ball(0.24, (rng.uniform(-0.1, 1.0), rng.uniform(-0.2, 0.42), z0 - 0.02), "MAT_RvStraw", (1.4, 1.1, rng.uniform(0.25, 0.5)), 10)
    blend(straw, "MAT_RvStraw", 0.045, 900, 2)
    for i in range(34):
        a, x, y = rng.uniform(0, pi), rng.uniform(-0.7, 1.1), rng.uniform(-0.55, 0.5)
        q = rng.uniform(0.08, 0.16)
        bar((x, y, z0 + 0.012), (x + q * cos(a), y + q * sin(a), z0 + rng.uniform(0.01, 0.10)), 0.006, 0.004, "MAT_RvStraw", 0)
    turn([(0, 0.02), (0.13, 0.02), (0.17, 0.11), (0.185, 0.115), (0.18, 0.125), (0.16, 0.115), (0.12, 0.035), (0, 0.032)], "MAT_FnZinc", (-0.85, 0.30, z0 - 0.018), segs=22)


def elephant_pedestal():
    """Pedestal d'elefant de fusta pintada, amb vora de llautó i estrelles."""
    n = 28
    turn([(0, 0.0), (0.66, 0.0), (0.68, 0.02), (0.68, 0.07), (0.64, 0.09), (0.52, 0.52), (0.54, 0.55), (0.56, 0.60), (0.55, 0.625), (0.50, 0.63), (0, 0.63)], RED, segs=n * 2)
    cyl(0.485, 0.03, (0, 0, 0.628), "MAT_FnRubber", segs=36, bevel=0.006)
    ring(0.555, 0.016, (0, 0, 0.60), BRASS, a=48, b=8)
    ring(0.683, 0.014, (0, 0, 0.045), BRASS, a=48, b=8)
    for i in range(7):
        a = tau * i / 7 - pi / 2
        a0, a1 = a - tau / 28, a + tau / 28

        def panel(u, v, a0=a0, a1=a1):
            b = a0 + (a1 - a0) * u
            q = 0.6345 - 0.108 * v
            return q * cos(b), q * sin(b), 0.115 + 0.39 * v
        sheet(panel, 4, 1, 0.010, CREAM, 50)
        with group((0.592 * cos(a), 0.592 * sin(a), 0.31), (-0.267, 0, a + pi / 2)):
            plate([(0.085 * (1 if j % 2 == 0 else 0.42) * sin(pi * j / 5), 0.085 * (1 if j % 2 == 0 else 0.42) * cos(pi * j / 5)) for j in range(10)], -0.014, 0.012, GOLD, 0.003)
        for t in (0.2, 0.8):
            z = 0.115 + 0.39 * t
            b = a + tau / 14
            ball(0.013, ((0.637 - 0.108 * t) * cos(b), (0.637 - 0.108 * t) * sin(b), z), BRASS, segs=8)


def circus_ball():
    """Pilota gran d'equilibris, de gallons pintats i una mica aixafada."""
    r = 0.42
    for i in range(12):
        def gore(u, v, i=i):
            a, t = tau * (i + u) / 12, pi * (0.055 + 0.89 * v)
            z = r + r * cos(pi - t)
            return r * sin(t) * cos(a), r * sin(t) * sin(a), max(0.004 + 0.02 * z, z)
        sheet(gore, 3, 12, 0.008, (RED, CREAM, BLUE)[i % 3], 60)
    turn([(0, 0), (0.075, 0.0), (0.07, 0.006), (0.055, 0.010), (0, 0.012)], GOLD, (0, 0, 2 * r - 0.013), segs=20)
    ring(0.42, 0.007, (0, 0, r), GOLD, a=48, b=6)


def unicycle():
    """Monocicle recolzat en una estaqueta de fira."""
    with group((0, 0.0, 0), (0.0, 0.16, 0)):
        ring(0.285, 0.021, (0, 0, 0.306), "MAT_FnRubber", (0, pi / 2, 0), 36, 8)
        hoop([[(x, q * cos(a), 0.306 + q * sin(a)) for q, x in ((0.262, -0.013), (0.271, -0.015), (0.271, 0.015), (0.262, 0.013))] for a in (tau * i / 36 for i in range(36))], CHROME)
        cyl(0.022, 0.075, (0, 0, 0.306), CHROME, (0, pi / 2, 0), 14, 0.003)
        for i in range(20):
            a = tau * i / 20
            s = 1 if i % 2 else -1
            pipe([(s * 0.030, 0.02 * cos(a + 0.9 * s), 0.306 + 0.02 * sin(a + 0.9 * s)), (0, 0.264 * cos(a), 0.306 + 0.264 * sin(a))], 0.0014, CHROME, 0, 4, 1)
        for s in (-1, 1):
            limb([(s * 0.050, 0, 0.306), (s * 0.050, 0, 0.48), (s * 0.040, 0, 0.615), (s * 0.010, 0, 0.665)], [(0.010, 0.015), (0.010, 0.016), (0.012, 0.018), (0.016, 0.018)], RED, 8, 4, (0, 1, 0), 0.4)
            cyl(0.012, 0.03, (s * 0.056, 0, 0.306), IRON, (0, pi / 2, 0), 10)
            b = 0.7 if s > 0 else 0.7 + pi
            p = (0.125 * cos(b), 0.306 + 0.125 * sin(b))
            bar((s * 0.074, 0, 0.306), (s * 0.080, p[0], p[1]), 0.012, 0.020, CHROME)
            cyl(0.008, 0.10, (s * 0.125, p[0], p[1]), IRON, (0, pi / 2, 0), 8)
            box((0.085, 0.060, 0.022), (s * 0.135, p[0], p[1]), "MAT_FnRubber", 0.006)
        cyl(0.016, 0.24, (0, 0, 0.76), CHROME, segs=14)
        cyl(0.022, 0.04, (0, 0, 0.70), IRON, segs=14, bevel=0.004)

        def seat():
            limb([(0, -0.15, 0.925), (0, -0.07, 0.885), (0, 0.02, 0.880), (0, 0.10, 0.905), (0, 0.145, 0.945)], [(0.032, 0.020), (0.045, 0.026), (0.062, 0.028), (0.082, 0.030), (0.070, 0.024)], "MAT_FnLeather", 14, 4)
        seat()
        box((0.04, 0.14, 0.012), (0, 0.0, 0.862), IRON, 0.004)
    # Suport de tub on s'aguanta
    pipe([(0.42, -0.24, 0.012), (0.42, 0.24, 0.012)], 0.012, IRON, 0, 8, 1)
    pipe([(0.42, 0, 0.012), (0.42, 0, 0.55), (0.30, 0, 0.72), (0.155, 0, 0.725)], 0.012, IRON, 0.08, 8)
    pipe([(0.42, 0, 0.012), (-0.10, 0, 0.012)], 0.012, IRON, 0, 8, 1)
    pipe([(0.17, -0.045, 0.722), (0.125, -0.045, 0.726), (0.125, 0.045, 0.726), (0.17, 0.045, 0.722)], 0.007, IRON, 0.02, 7)
    F.settle()


def bunting():
    """Garlanda de quatre metres: corda en guirnalda, banderoles i bombetes; ancorada a dos ganxos."""
    def cat(t):
        return -2 + 4 * t, -0.035 - 0.03 * sin(pi * t), -0.62 * (1 - (2 * t - 1) ** 2)
    pipe([cat(i / 24) for i in range(25)], 0.006, ROPE, 0.0, 6, 1)
    pipe([(x, y - 0.012, z - 0.02 - 0.10 * abs(sin(12 * i / 48 * pi))) for i, (x, y, z) in ((i, cat(i / 48)) for i in range(49))], 0.004, "MAT_FnRubber", 0, 5, 1)
    mats = (CR, CS, "MAT_RvCanvasBlue", "MAT_FnMustard")
    for i in range(16):
        if i == 9:
            continue
        t0 = (i + 0.10) / 16
        x0, y0, z0 = cat(t0)
        x1, y1, z1 = cat(t0 + 0.8 / 16)
        rng = random.Random(i)
        w = rng.uniform(-0.05, 0.05)
        cut = 0.62 if i == 5 else 1.0

        def flag(u, v):
            k = (1 - v * 0.98) if cut == 1 else 1 - v * 0.62
            um = 0.5 + (u - 0.5) * k
            return x0 + (x1 - x0) * um + 0.02 * v, y0 + (w + 0.02 * sin(u * 6 + i)) * v - 0.004, z0 + (z1 - z0) * um + 0.006 - 0.27 * v * cut
        sheet(flag, 4, 5, 0.004, mats[i % 4])
    for i in range(12):
        x, y, z = cat((i + 0.5) / 12)
        z -= 0.12
        cyl(0.012, 0.035, (x, y - 0.012, z - 0.012), "MAT_FnBakelite", segs=8)
        if i != 7:
            turn([(0, -0.062), (0.014, -0.057), (0.022, -0.040), (0.018, -0.018), (0.010, 0.0), (0, 0.0)], (BULB, "MAT_FnGlassAmber", "MAT_RvGlassRed")[i % 3], (x, y - 0.012, z - 0.025), segs=10)
    for s in (-1, 1):
        cyl(0.03, 0.010, (s * 2, -0.005, 0.0), IRON, (pi / 2, 0, 0), 14, 0.002)
        pipe([(s * 2, -0.005, 0), (s * 2, -0.05, 0), (s * 2, -0.05, 0.03), (s * 2, -0.025, 0.04)], 0.006, IRON, 0.02, 7)


def balloons():
    """Manat de globus lligat a un pes, amb un de desinflat."""
    rng = random.Random(8)
    mats = (RED, "MAT_RvPlasticBlue", "MAT_RvPlasticYellow", "MAT_RvPlasticPink", "MAT_RvPlasticGreen", "MAT_RvPlasticOrange", RED)
    turn([(0, 0), (0.085, 0), (0.09, 0.02), (0.075, 0.09), (0.03, 0.115), (0, 0.118)], "MAT_RvPlasticBlue", segs=20)
    ring(0.018, 0.004, (0, 0, 0.128), IRON, (pi / 2, 0, 0), 12, 5)
    spots = ((-0.20, -0.06, 1.62, 1.0), (0.17, -0.12, 1.72, 1.05), (0.0, 0.16, 1.85, 1.1), (-0.13, 0.05, 2.08, 1.0), (0.20, 0.13, 2.05, 0.95), (0.02, -0.14, 2.12, 0.9), (0.36, 0.0, 0.056, 0.42))
    for i, (x, y, z, k) in enumerate(spots):
        flat = i == 6
        with group((x, y, z), ((-y * 1.1, x * 1.1, i) if not flat else (2.4, 0.5, 0)), k):
            turn([(0, -0.185), (0.016, -0.186), (0.010, -0.168), (0.022, -0.150), (0.080, -0.095), (0.128, -0.01), (0.138, 0.055), (0.115, 0.125), (0.065, 0.165), (0, 0.178)], mats[i], segs=18, smooth=2, angle=70)
        if not flat:
            pipe([(0, 0, 0.13), (x * 0.25 + 0.02, y * 0.3, z * 0.45), (x * 0.8, y * 0.8, z - 0.21 * k)], 0.0018, "MAT_FnPaper", 0.4, 4, 5)
    pipe([(0, 0, 0.13), (0.10, 0.03, 0.02), (0.20, -0.05, 0.004), (0.30, 0.0, 0.05)], 0.0018, "MAT_FnPaper", 0.2, 4, 5)


ASSETS = {
    "RV_CircusTent": (circus_tent, "Vela petita de circ, de sis metres, amb pista", "terra", ["fira", "circ", "platja", "monument"]),
    "RV_CircusCannon": (circus_cannon, "Canó de l'home bala", "terra", ["circ", "fira", "deixalleria"]),
    "RV_CircusCageWagon": (cage_wagon, "Gàbia de feres amb rodes i porta oberta", "terra", ["circ", "fira", "campament"]),
    "RV_ElephantPedestal": (elephant_pedestal, "Pedestal d'elefant", "terra", ["circ", "fira"]),
    "RV_CircusBall": (circus_ball, "Pilota gran d'equilibris", "terra", ["circ", "fira", "platja"]),
    "RV_Unicycle": (unicycle, "Monocicle al seu suport", "terra", ["circ", "fira", "casa"]),
    "RV_BuntingGarland": (bunting, "Garlanda de quatre metres amb banderoles i bombetes (z = 0 als ganxos)", "paret", ["fira", "plaça", "bar", "festa"]),
    "RV_BalloonBunch": (balloons, "Manat de globus lligats a un pes", "terra", ["fira", "festa", "platja"]),
}
