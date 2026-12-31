"""Fira abandonada (II): parades, circ, festa major i falles."""
import random
from math import cos, pi, sin, tau

import furn_lib as F
import mansion_builder_lib as L
from furn_lib import add, ball, bar, bottle, box, cushion, cyl, group, picture, pipe, ring, sheet, turn
from mathutils import Matrix
from pilot_car import loft
from res_espectacle_lib import (BLACK, BLUE, BRASS, BULB, CHROME, CREAM, FAMILY, GOLD, GREEN, IRON, RED, SHADOW, blend, bulbs, clone, disc, drape,
                                head, hoop, limb, mirror, plate, smooth_closed, twist, wheel)

PINE, STEEL, YELLOW = "MAT_FnPine", "MAT_FnSteel", "MAT_RvPaintYellow"
SKIN = "MAT_FnPolychrome"


def _awning(w, y0, y1, z0, z1, a, b, n=10, valance=0.18, torn=()):
    """Tendal de ratlles amb serrell d'ones."""
    for i in range(n):
        xa, xb = -w / 2 + w * i / n, -w / 2 + w * (i + 1) / n
        mat = a if i % 2 else b

        def fn(u, v, xa=xa, xb=xb):
            return xa + (xb - xa) * u, y0 + (y1 - y0) * v, z0 + (z1 - z0) * v - 0.06 * sin(pi * v)
        sheet(fn, 1, 4, 0.006, mat)
        if i in torn:
            continue
        m = (xa + xb) / 2
        h = (xb - xa) / 2
        pts = [(m - h, 0.0), (m + h, 0.0), (m + h, -valance * 0.6)] + [(m + h * cos(t), -valance * 0.6 - valance * 0.4 * sin(t)) for t in (pi * k / 6 for k in range(1, 6))] + [(m - h, -valance * 0.6)]
        plate(pts, y1 - 0.004, y1 + 0.004, mat, loc=(0, 0, z1))


def _boards(x0, x1, z0, z1, y, mat, n, t=0.022, seed=0):
    rng = random.Random(seed)
    w = (x1 - x0) / n
    for i in range(n):
        box((w - 0.004, t + rng.uniform(0, 0.003), z1 - z0 - rng.uniform(0, 0.006)), (x0 + w * (i + 0.5), y + rng.uniform(-0.001, 0.001), (z0 + z1) / 2), mat, 0.004, segs=1)


def _duck(mat, scale=1.0):
    """Ànec de xapa pintada, de perfil."""
    with group((0, 0, 0), (0, 0, 0), scale):
        plate(smooth_closed([(-0.13, 0.05), (-0.15, 0.10), (-0.06, 0.085), (0.02, 0.09), (0.045, 0.14), (0.05, 0.19), (0.09, 0.205), (0.12, 0.175), (0.165, 0.155), (0.12, 0.145), (0.11, 0.10), (0.10, 0.045), (0.03, 0.005), (-0.07, 0.005)], 3), -0.006, 0.006, mat, 0.002)
        plate(smooth_closed([(-0.08, 0.07), (0.0, 0.075), (0.05, 0.055), (0.0, 0.03), (-0.05, 0.035)], 3), -0.011, -0.004, RED, 0.002)
        disc(0.008, -0.0075, 0.178, IRON, 0.085, 0.004, 8)
        box((0.012, 0.010, 0.09), (0, 0.010, -0.03), STEEL, 0.002)


def shooting_gallery():
    """Barraca de tir: taulell, ànecs en dues fileres, dianes, premis i carrabines lligades."""
    W, D, H = 2.8, 1.5, 2.45
    for x in (-W / 2, W / 2):
        for y in (-D / 2, D / 2):
            h = H + 0.25 if y > 0 else H - 0.04
            box((0.075, 0.075, h), (x, y, h / 2), PINE, 0.008)
        _boards(-D / 2 + 0.045, D / 2 - 0.045, 0.02, H - 0.05, 0, "MAT_RvWoodBlue", 6)
        for o in F.P[-6:]:
            o.matrix_world = Matrix.Translation((x, 0, 0)) @ Matrix.Rotation(pi / 2, 4, "Z") @ Matrix.Translation(o.location)
    _boards(-W / 2 + 0.04, W / 2 - 0.04, 0.02, H + 0.24, D / 2, "MAT_RvWoodBlue", 12)
    for x in (-W / 2, W / 2):
        plate([(-D / 2 + 0.04, H - 0.056), (D / 2 - 0.04, H - 0.056), (D / 2 - 0.04, H + 0.22), (0.05, H + 0.06)], -0.010, 0.010, "MAT_RvWoodBlue", 0.002, (x, 0, 0), (0, 0, pi / 2))
    _boards(-W / 2 + 0.045, W / 2 - 0.045, 0.04, 0.92, -D / 2 + 0.02, "MAT_RvWoodRed", 13)
    box((W + 0.16, 0.42, 0.045), (0, -D / 2 + 0.03, 0.955), "MAT_FnOak", 0.010)
    for i in range(3):
        x = -0.9 + 0.9 * i
        plate(smooth_closed([(x, 0.24), (x + 0.26, 0.48), (x, 0.72), (x - 0.26, 0.48)], 1), -D / 2 - 0.010, -D / 2 + 0.015, CREAM, 0.004)
        disc(0.09, -D / 2 - 0.013, 0.48, GOLD, x, 0.010, 20)
    # Prestatges amb ànecs, dianes i llaunes
    for k, (z, y) in enumerate(((1.12, 0.36), (1.52, 0.46))):
        box((W - 0.12, 0.10, 0.03), (0, y, z), PINE, 0.005)
        box((W - 0.14, 0.014, 0.10), (0, y - 0.058, z + 0.01), YELLOW, 0.004)
        for i in range(6):
            if (k, i) == (0, 4):
                continue
            down = (k, i) in ((0, 1), (1, 3))
            with group((-1.10 + 0.44 * i + 0.1 * k, y - 0.02, z + 0.085 if not down else z + 0.02), (-1.35 if down else 0, 0, 0)):
                _duck((YELLOW, CREAM)[(i + k) % 2])
    for x in (-0.85, 0.0, 0.85):
        cyl(0.20, 0.022, (x, D / 2 - 0.045, 2.06), PINE, (pi / 2, 0, 0), 24)
        picture(0.375, 0.375, (x, D / 2 - 0.0590, 2.06), "MAT_RvTex_fira_diana")
    for i, x in enumerate((-0.42, -0.34, -0.38, 0.40, 0.48)):
        cyl(0.036, 0.11, (x, 0.60, 1.80 + (0.112 if i == 2 else 0) - 0.0), (STEEL, RED)[i % 2], segs=12, bevel=0.003)
    box((W - 0.10, 0.22, 0.026), (0, 0.62, 1.73), PINE, 0.004)
    # Dues carrabines, una tombada i una al suport
    for x, rot, z in ((-0.55, (0, 0, 0.35), 0.998), (0.60, (0, 0, -0.12), 0.998)):
        with group((x, -D / 2 + 0.03, z), rot):
            pipe([(0.12, 0, 0.018), (0.62, 0, 0.018)], 0.010, IRON, 0, 8, 1)
            limb([(-0.40, 0, 0.0), (-0.24, 0, 0.008), (-0.10, 0, 0.014), (0.10, 0, 0.014), (0.30, 0, 0.012)], [(0.016, 0.050), (0.016, 0.036), (0.014, 0.018), (0.017, 0.024), (0.013, 0.014)], "MAT_FnOak", 10, 3, (0, 0, 1), 0.3)
            F.P[-1].rotation_euler = (pi / 2, 0, 0)
            ring(0.022, 0.003, (-0.03, -0.022, 0.014), IRON, (0, 0, 0), 12, 5)
    pipe([(-0.50, -0.70, 1.0), (-0.62, -0.95, 0.80), (-0.70, -0.75, 0.60)], 0.005, IRON, 0.1, 5, 5)
    _awning(W + 0.14, D / 2 + 0.02, -D / 2 - 0.42, H + 0.30, H - 0.06, "MAT_RvCanvasRed", "MAT_RvCanvasSand", 12, 0.22, (7,))
    for x in (-W / 2, W / 2):
        bar((x, -D / 2, H - 0.32), (x, -D / 2 - 0.40, H - 0.09), 0.03, 0.02, IRON)
    box((2.1, 0.035, 0.50), (0, -D / 2 - 0.05, H + 0.42), "MAT_FnOak", 0.01)
    picture(2.0, 0.44, (0, -D / 2 - 0.0695, H + 0.42), "MAT_RvTex_fira_tiro")
    for x in (-0.7, 0.7):
        bar((x, D / 2 - 0.4, H + 0.10), (x, -D / 2 - 0.02, H + 0.36), 0.04, 0.03, PINE)
        bar((x, -D / 2 - 0.02, H - 0.02), (x, -D / 2 - 0.02, H + 0.6), 0.04, 0.03, PINE)
    bulbs([(-1.0 + 0.25 * i, -D / 2 - 0.05, H + 0.70) for i in range(9) if i != 5], 0.022)
    box((2.1, 0.05, 0.035), (0, -D / 2 - 0.045, H + 0.685), GOLD, 0.006)


def cotton_candy():
    """Carretó de cotó de sucre amb cassola, tendal i rodes de raigs."""
    box((1.10, 0.62, 0.48), (0, 0, 0.66), "MAT_RvPaintPink", 0.05, segs=3)
    box((1.18, 0.70, 0.035), (0, 0, 0.915), STEEL, 0.012)
    for s in (-1, 1):
        box((0.46, 0.012, 0.34), (s * 0.255, -0.312, 0.66), CREAM, 0.005)
        F.pull(s * 0.09, -0.318, 0.70, 0.12, CHROME, True)
        cyl(0.014, 1.10, (s * 0.54, -0.28, 1.46), BRASS, segs=10)
        cyl(0.014, 1.10, (s * 0.54, 0.28, 1.46), BRASS, segs=10)
        wheel(0.36, 0.05, (s * 0.62, 0.05, 0.36), RED, spokes=8, tyre="MAT_FnRubber")
        pipe([(s * 0.42, 0.28, 0.72), (s * 0.42, 0.62, 0.86), (s * 0.42, 0.72, 0.88)], 0.014, BRASS, 0.06, 8)
    cyl(0.016, 1.26, (0, 0.05, 0.36), IRON, (0, pi / 2, 0), 10)
    box((0.5, 0.05, 0.10), (0, 0.05, 0.40), IRON, 0.008)
    cyl(0.016, 0.88, (0, 0.72, 0.88), "MAT_FnWalnut", (0, pi / 2, 0), 10)
    pipe([(-0.10, -0.22, 0.45), (-0.10, -0.24, 0.02), (0.10, -0.24, 0.02), (0.10, -0.22, 0.45)], 0.014, IRON, 0.04, 8)
    # Cassola giratòria i cotó pegat
    turn([(0, 0.0), (0.30, 0.0), (0.315, 0.03), (0.325, 0.17), (0.34, 0.185), (0.33, 0.195), (0.31, 0.18), (0.295, 0.035), (0, 0.025)], STEEL, (-0.14, 0, 0.93), segs=32)
    turn([(0, 0), (0.05, 0), (0.05, 0.05), (0.09, 0.07), (0.09, 0.12), (0.05, 0.14), (0.018, 0.145), (0, 0.13)], CHROME, (-0.14, 0, 0.95), segs=20)

    def fluff(c, r, h, seed, tris):
        rng = random.Random(seed)

        def f():
            for i in range(16):
                a, t = rng.uniform(0, tau), rng.uniform(0, 1)
                q = r * sin(pi * (0.12 + 0.75 * t)) * 0.55
                ball(r * rng.uniform(0.38, 0.55), (c[0] + q * cos(a), c[1] + q * sin(a), c[2] + h * t), "MAT_RvFlowerPink", (1, 1, 0.8), 8)
            ball(r * 0.6, (c[0], c[1], c[2] + h / 2), "MAT_RvFlowerPink", (1, 1, h / r / 1.2), 10)
        blend(f, "MAT_RvPlasticPink", r * 0.13, tris, 3)
    for i, (x, y, tl) in enumerate(((0.30, -0.16, -0.10), (0.44, 0.02, 0.12), (0.30, 0.18, 0.05))):
        with group((x, y, 0.932), (0, tl, 0)):
            turn([(0, 0), (0.010, 0), (0.024, 0.24), (0, 0.24)], "MAT_FnPaper", segs=8)
            fluff((0, 0, 0.23), 0.085, 0.20, i, 420)
    box((0.42, 0.52, 0.03), (0.37, 0.01, 0.945), CREAM, 0.008)
    # Tendal bombat
    for i in range(8):
        a0, a1 = -0.62 + 1.24 * i / 8, -0.62 + 1.24 * (i + 1) / 8

        def fn(u, v, i=i):
            x = 1.36 * (i + u) / 8 - 0.68
            y = -0.46 + 0.92 * v
            return x, y, 2.02 + 0.22 * (1 - (2 * v - 1) ** 2) - 0.03 * sin(pi * u)
        sheet(fn, 2, 8, 0.006, "MAT_RvCanvasSand" if i % 2 else "MAT_RvCanvasRed")
        for y in (-0.462, 0.462):
            x = 1.36 * (i + 0.5) / 8 - 0.68
            plate([(x - 0.083, 0.01), (x + 0.083, 0.01), (x + 0.083, -0.07), (x + 0.05, -0.115), (x, -0.13), (x - 0.05, -0.115), (x - 0.083, -0.07)], y - 0.004, y + 0.004, "MAT_RvCanvasSand" if i % 2 else "MAT_RvCanvasRed", loc=(0, 0, 2.02))
    for y in (-0.28, 0.28):
        cyl(0.012, 1.10, (0, y, 2.0), BRASS, (0, pi / 2, 0), 8)
    box((1.02, 0.02, 0.26), (0, -0.30, 1.79), "MAT_FnOak", 0.006)
    picture(0.98, 0.232, (0, -0.3115, 1.79), "MAT_RvTex_fira_algodon")


def ticket_booth():
    """Taquilla de fira: garita octogonal amb finestreta, taulell i sostre de llauna amb pinacle."""
    n, R = 8, 0.78

    def poly(r, z):
        return [(r * cos(tau * (i + 0.5) / n), r * sin(tau * (i + 0.5) / n), z) for i in range(n)]
    add(loft([poly(R + 0.08, 0), poly(R + 0.08, 0.12)], "Socol", "MAT_RvWoodGreen"))
    ap = R * cos(pi / n)
    w = R * sin(pi / n)
    for i in range(n):
        a = tau * i / n
        with group((0, 0, 0), (0, 0, a + pi / 2)):
            front, back = i == 6, i == 2
            _boards(-w + 0.045, w - 0.045, 0.11, 1.02 if not back else 1.98, -ap, "MAT_RvWoodRed", 3, seed=i)
            box((w * 1.35, 0.014, 0.50), (0, -ap - 0.016, 0.55), CREAM, 0.004)
            box((w * 1.10, 0.014, 0.38), (0, -ap - 0.0205, 0.55), "MAT_RvWoodRed", 0.004)
            for s in (-1, 1):
                box((0.034, 0.05, 2.02), (s * (w - 0.018), -ap, 1.11), GOLD, 0.006)
            box((2 * w - 0.05, 0.06, 0.04), (0, -ap, 1.035), "MAT_FnOak", 0.006)
            box((2 * w - 0.05, 0.06, 0.05), (0, -ap, 2.0), "MAT_FnOak", 0.006)
            if not back:
                arch = [(w - 0.036, 0), (w - 0.036, 0.22), (-w + 0.036, 0.22), (-w + 0.036, 0)] + [((w - 0.036) * -cos(t), 0.16 * sin(t)) for t in (pi * k / 10 for k in range(1, 10))]
                plate(arch, -ap - 0.014, -ap + 0.014, "MAT_RvWoodRed", loc=(0, 0, 1.76))
                if not front:
                    for x in (-0.09, 0.09):
                        box((0.014, 0.016, 0.86), (x, -ap, 1.46), "MAT_FnOak", 0.003)
                    if i != 4:
                        box((2 * w - 0.08, 0.004, 0.92), (0, -ap + 0.004, 1.50), "MAT_FnGlassDirty", 0)
            if front:
                for k in range(6):
                    cyl(0.0065, 0.74, (-0.20 + 0.08 * k, -ap, 1.50), BRASS, segs=8)
                ring(0.075, 0.007, (0, -ap - 0.008, 1.42), BRASS, (pi / 2, 0, 0), 20, 6)
                box((0.66, 0.30, 0.035), (0, -ap - 0.09, 1.065), "MAT_FnOak", 0.012)
                turn([(0, 0.004), (0.06, 0.003), (0.085, 0.014), (0.09, 0.013), (0.06, -0.003), (0, -0.004)], BRASS, (0, -ap - 0.14, 1.088), segs=18)
                for s in (-1, 1):
                    plate([(0, 0), (0.16, 0), (0.15, -0.04), (0.05, -0.12), (0, -0.20)], -0.014, 0.014, GOLD, 0.003, (s * 0.24, -ap - 0.02, 1.045), (0, 0, -pi / 2))
    # Teulada de llauna i cornisa
    for r0, z0, r1, z1, m in ((R + 0.02, 2.02, R + 0.14, 2.12, GOLD), (R + 0.14, 2.118, R + 0.13, 2.16, "MAT_RvWoodRed")):
        add(loft([poly(r0, z0), poly(r1, z1)], "Cornisa", m))
    for i in range(n):
        a0, a1 = tau * (i - 0.5) / n, tau * (i + 0.5) / n

        def gore(u, v, a0=a0, a1=a1):
            q = 0.05 + (R + 0.14) * (1 - v) ** 0.8
            x0, y0, x1, y1 = q * cos(a0), q * sin(a0), q * cos(a1), q * sin(a1)
            return x0 + (x1 - x0) * u, y0 + (y1 - y0) * u, 2.155 + 0.72 * (v ** 1.5) + 0.10 * sin(pi * v)
        sheet(gore, 1, 6, 0.012, CREAM if i % 2 else "MAT_RvPaintMaroon", 40)
    turn([(0, 2.80), (0.09, 2.82), (0.05, 2.88), (0.08, 2.94), (0.085, 3.0), (0.04, 3.05), (0.012, 3.22), (0, 3.23)], GOLD, segs=14)
    with group((0, -ap - 0.13, 2.30), (-0.10, 0, 0)):
        box((1.04, 0.035, 0.29), (0, 0, 0), GOLD, 0.008)
        picture(0.99, 0.247, (0, -0.0195, 0), "MAT_RvTex_fira_taquilla")
        bar((-0.3, 0.02, 0), (-0.3, 0.32, 0.04), 0.03, 0.02, IRON)
        bar((0.3, 0.02, 0), (0.3, 0.32, 0.04), 0.03, 0.02, IRON)
    cyl(0.03, 0.006, (0.23, -ap - 0.128, 1.0865), "MAT_FnPaper", segs=14)
    with group((0, 0.05, 0.12)):
        cyl(0.17, 0.03, (0, 0, 0.62), "MAT_FnVinylBlack", segs=20, bevel=0.01)
        cyl(0.02, 0.62, (0, 0, 0.31), IRON, segs=10)
        ring(0.14, 0.010, (0, 0, 0.02), IRON, b=6)


def strength_tester():
    """Màquina de força: escala graduada, campana i martell de fusta."""
    box((0.86, 0.74, 0.16), (0, -0.08, 0.08), "MAT_RvWoodRed", 0.02)
    box((0.80, 0.68, 0.022), (0, -0.08, 0.168), "MAT_FnOak", 0.008)
    box((0.62, 0.14, 3.0), (0, 0.18, 1.66), "MAT_RvWoodBlue", 0.015)
    plate(mirror([(0, 3.62), (0.16, 3.58), (0.26, 3.44), (0.42, 3.36), (0.40, 3.12), (0.30, 3.02), (0, 3.02)]), 0.10, 0.262, "MAT_RvWoodRed", 0.012)
    for s in (-1, 1):
        box((0.045, 0.16, 2.9), (s * 0.315, 0.175, 1.62), GOLD, 0.008)
        bar((s * 0.41, 0.24, 0.17), (s * 0.30, 0.235, 1.2), 0.06, 0.04, "MAT_FnOak")
    for s in (-1, 1):
        picture(0.245, 2.62, (s * 0.158, 0.1065, 1.66), "MAT_RvTex_fira_fuerza")
    box((0.034, 0.03, 2.74), (0, 0.108, 1.68), IRON, 0.004)
    box((0.075, 0.05, 0.11), (0, 0.082, 1.05), BRASS, 0.012)
    turn([(0, 0.115), (0.03, 0.115), (0.06, 0.10), (0.10, 0.06), (0.125, 0.015), (0.15, 0.0), (0.142, 0.0), (0.115, 0.012), (0.09, 0.055), (0, 0.09)], BRASS, (0, 0.10, 3.14), (pi / 2, 0, 0), 28)
    ball(0.02, (0, 0.04, 3.14), IRON, segs=8)
    bulbs([(x, 0.10, z) for x, z in ((-0.35, 3.18), (-0.33, 3.32), (-0.20, 3.42), (-0.10, 3.52), (0.10, 3.52), (0.20, 3.42), (0.33, 3.32), (0.35, 3.18))][:7], 0.022)
    # Percussor
    cyl(0.14, 0.07, (0, -0.24, 0.205), IRON, segs=24, bevel=0.008)
    turn([(0, 0), (0.115, 0), (0.12, 0.02), (0.10, 0.05), (0, 0.058)], "MAT_FnRubber", (0, -0.24, 0.238), segs=22)
    box((0.09, 0.40, 0.03), (0, -0.03, 0.195), IRON, 0.006)
    # Martell recolzat
    with group((0.52, -0.05, 0.0), (-0.24, -0.10, 0.3)):
        limb([(0, 0, 0.14), (0, 0, 0.6), (0, 0, 1.0)], [0.017, 0.020, 0.016], "MAT_FnOak", 10, 3, (0, 1, 0), 0.4)
        turn([(0, -0.15), (0.075, -0.15), (0.088, -0.13), (0.094, 0), (0.088, 0.13), (0.075, 0.15), (0, 0.15)], PINE, (0, 0, 0.095), (0, pi / 2, 0), 20)
        for x in (-0.115, 0.115):
            cyl(0.0935, 0.022, (x, 0, 0.095), IRON, (0, pi / 2, 0), 20, 0.003)
    F.settle()


def fortune_teller():
    """Màquina de l'endevina: vitrina de noguera amb mig cos, bola de vidre i cartes."""
    W, D = 0.74, 0.62
    box((W + 0.06, D + 0.06, 0.10), (0, 0, 0.05), "MAT_FnWalnut", 0.012)
    box((W, D, 0.80), (0, 0, 0.49), "MAT_FnWalnut", 0.010)
    box((W + 0.05, D + 0.05, 0.04), (0, 0, 0.905), GOLD, 0.010)
    box((W - 0.16, 0.018, 0.46), (0, -D / 2 - 0.002, 0.54), "MAT_FnBurl", 0.005)
    for s in (-1, 1):
        for y in (-D / 2 + 0.028, D / 2 - 0.028):
            twist(0.021, 0.92, 1.80, 4, GOLD, (s * (W / 2 - 0.028), y), 8, 0.16, 8)
        box((0.004, D - 0.10, 0.86), (s * (W / 2 - 0.028), 0, 1.36), "MAT_FnGlassDirty", 0)
        box((0.10, 0.012, 0.012), (s * 0.24, -D / 2 - 0.012, 0.76), BRASS, 0.004)
    # Del vidre de davant només en queden dos trossos als cantons
    plate([(-0.32, 0.93), (-0.05, 0.93), (-0.19, 1.02), (-0.24, 1.17), (-0.32, 1.26)], -D / 2 + 0.026, -D / 2 + 0.030, "MAT_FnGlassDirty")
    plate([(0.32, 1.79), (0.12, 1.79), (0.24, 1.70), (0.32, 1.52)], -D / 2 + 0.026, -D / 2 + 0.030, "MAT_FnGlassDirty")
    box((W - 0.04, 0.03, 0.90), (0, D / 2 - 0.028, 1.36), "MAT_FnWalnut", 0.004)
    drape(-W / 2 + 0.06, W / 2 - 0.06, 0.94, 1.80, D / 2 - 0.085, "MAT_RvVelvetBlue", 9, 0.022, 36, 3)
    box((W + 0.05, D + 0.05, 0.05), (0, 0, 1.815), GOLD, 0.010)
    plate(mirror([(0, 2.30), (0.10, 2.27), (0.18, 2.17), (0.34, 2.13), (0.40, 2.02), (0.40, 1.835), (0, 1.835)]), -D / 2 - 0.02, D / 2 - 0.02, "MAT_FnWalnut", 0.012)
    picture(0.70, 0.175, (0, -D / 2 - 0.0225, 1.945), "MAT_RvTex_fira_adivina")
    turn([(0, 0), (0.05, 0), (0.055, 0.008), (0, 0.02)], GOLD, (0, -D / 2 - 0.018, 2.17), (pi / 2, 0, 0), 20)
    for i in range(12):
        a = tau * i / 12
        with group((0, -D / 2 - 0.024, 2.17), (0, a, 0)):
            plate([(-0.010, 0.052), (0.010, 0.052), (0, 0.085 if i % 2 else 0.072)], -0.004, 0.006, GOLD)
    # Figura
    with group((0, 0.05, 0.93)):
        def torso():
            limb([(0, 0.02, 0.0), (0, 0.02, 0.14), (0, 0.02, 0.29), (0, 0.02, 0.36)], [(0.15, 0.10), (0.13, 0.095), (0.165, 0.09), (0.06, 0.055)], RED, 16, 4, (0, 1, 0))
            for s in (-1, 1):
                limb([(s * 0.15, 0.02, 0.30), (s * 0.215, -0.02, 0.16), (s * 0.17, -0.15, 0.10), (s * 0.105, -0.20, 0.105)], [0.055, 0.048, 0.052, 0.055], RED, 10, 4)
        blend(torso, "MAT_RvVelvetBlue", 0.012, 1500, 4)
        for s in (-1, 1):
            def hand(s=s):
                limb([(s * 0.115, -0.185, 0.108), (s * 0.095, -0.225, 0.108), (s * 0.085, -0.255, 0.10)], [0.017, (0.030, 0.014), (0.028, 0.012)], SKIN, 8, 3)
                for k in range(4):
                    limb([(s * (0.108 - 0.016 * k), -0.255, 0.10), (s * (0.112 - 0.022 * k), -0.29, 0.098), (s * (0.110 - 0.024 * k), -0.315, 0.082)], [0.0085, 0.0078, 0.006], SKIN, 6, 2)
                limb([(s * 0.082, -0.225, 0.105), (s * 0.055, -0.25, 0.10)], [0.010, 0.007], SKIN, 6, 2)
            blend(hand, SKIN, 0.0045, 420, 2)
            ring(0.026, 0.006, (s * 0.105, -0.205, 0.107), GOLD, (pi / 2 - 0.2, 0, -s * 0.4), 14, 6)
        with group((0, 0.0, 0.40), (0.10, 0, 0.05), 0.225):
            head(SKIN, 0.9, 0.8, 0.7, 0.9, smile=0.0, tris=1500)
            for s in (-1, 1):
                ring(0.10, 0.018, (s * 0.42, 0.02, 0.33), GOLD, (0, pi / 2, 0.2), 14, 6)

            def scarf(u, v):
                a = -pi * 0.5 + (u - 0.5) * 2 * pi * (0.80 if v < 0.55 else 0.72)
                t = v
                r = (0.02, 0.33, 0.455, 0.52, 0.50, 0.47, 0.52)
                z = (1.10, 1.05, 0.90, 0.62, 0.30, 0.02, -0.22)
                i = min(5, int(t * 6))
                f = t * 6 - i
                q, zz = r[i] + (r[i + 1] - r[i]) * f, z[i] + (z[i + 1] - z[i]) * f
                b = pi / 2 + (u - 0.5) * tau * (1.0 - 0.36 * min(1, t * 2.2) ** 2)
                return q * 0.92 * cos(b) * (1 + 0.03 * sin(u * 40) * t), q * sin(b) * 1.02, zz
            sheet(scarf, 24, 12, 0.03, RED, 70)
            for i in range(9):
                a = -pi / 2 + (i - 4) * 0.24
                ball(0.032, (0.44 * cos(a), 0.485 * sin(a), 0.80 - 0.012 * abs(i - 4)), GOLD, segs=8)
        for i in range(11):
            a = -pi / 2 + (i - 5) * 0.27
            ball(0.0105, (0.085 * cos(a), 0.01 + 0.105 * sin(a), 0.335 - 0.05 * cos((i - 5) * 0.31)), GOLD, segs=8)
    box((W - 0.12, 0.40, 0.03), (0, -0.05, 0.935), "MAT_FnVelvetRed", 0.008)
    turn([(0, 0), (0.05, 0), (0.055, 0.012), (0.036, 0.024), (0.042, 0.036), (0, 0.036)], GOLD, (0, -0.21, 0.949), segs=18)
    ball(0.060, (0, -0.21, 1.036), "MAT_FnGlobe", segs=20)
    for i in range(5):
        with group((-0.20 + 0.035 * i, -0.17 - 0.012 * abs(i - 2), 0.951 + 0.0014 * i), (0, 0, 0.35 - 0.17 * i)):
            box((0.045, 0.075, 0.0012), (0, 0, 0), "MAT_FnPaper", 0)
            box((0.028, 0.050, 0.0012), (0, 0, 0.0006), RED, 0) if i % 2 else None
    # Moneder i sortida de targetes
    box((0.10, 0.02, 0.14), (0.20, -D / 2 - 0.012, 0.56), BRASS, 0.006)
    box((0.006, 0.008, 0.032), (0.20, -D / 2 - 0.0205, 0.59), SHADOW, 0)
    box((0.055, 0.010, 0.030), (0.20, -D / 2 - 0.0215, 0.525), SHADOW, 0)
    box((0.17, 0.05, 0.035), (-0.10, -D / 2 - 0.022, 0.52), BRASS, 0.008)
    box((0.13, 0.010, 0.010), (-0.10, -D / 2 - 0.0445, 0.522), SHADOW, 0)
    with group((-0.10, -D / 2 - 0.055, 0.521), (0.18, 0, 0.05)):
        box((0.10, 0.07, 0.0012), (0, 0, 0), "MAT_FnPaper", 0)


ASSETS = {
    "RV_ShootingGallery": (shooting_gallery, "Barraca de tir amb ànecs, dianes i carrabines", "terra", ["fira", "platja", "plaça"]),
    "RV_CottonCandyCart": (cotton_candy, "Carretó de cotó de sucre", "terra", ["fira", "platja", "plaça", "mercat"]),
    "RV_TicketBooth": (ticket_booth, "Taquilla de fira octogonal", "terra", ["fira", "plaça", "circ", "teatre"]),
    "RV_StrengthTester": (strength_tester, "Màquina de força amb campana i martell", "terra", ["fira", "platja", "bar"]),
    "RV_FortuneTeller": (fortune_teller, "Vitrina de l'endevina amb figura i bola de vidre", "terra", ["fira", "mansió", "bar", "misteri"]),
}
