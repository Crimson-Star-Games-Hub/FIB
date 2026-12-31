"""Festa major: capgròs, gegant, ninot de falla, focs d'artifici, màscara i ós de peluix."""
import random
from math import cos, pi, sin, tau

import furn_lib as F
import mansion_builder_lib as L
from furn_lib import add, ball, bar, box, cushion, cyl, group, pipe, ring, sheet, turn
from mathutils import Matrix
from pilot_car import loft
from res_espectacle_lib import (BLACK, BLUE, BRASS, CHROME, CREAM, FAMILY, GOLD, GREEN, IRON, RED, SHADOW, blend, disc, drape, head, hoop, limb, pad,
                                mirror, plate, smooth_closed, twist)

SKIN, HAIR, PINE = "MAT_FnPolychrome", "MAT_FnHairCarved", "MAT_FnPine"


def _hairlocks(pts, mat, seed=0, r=0.05):
    rng = random.Random(seed)
    for (x, y, z), (dx, dy, dz) in pts:
        k = rng.uniform(0.85, 1.15)
        limb([(x, y, z), (x + dx * 0.4 * k, y + dy * 0.6, z + dz * 0.45), (x + dx * k, y + dy, z + dz * k)], [(r, r * 0.6), (r * 1.1, r * 0.6), r * 0.25], mat, 6, 2)


def capgros():
    """Capgròs de cartró pedra sobre un cavallet, amb gorra, bigotis i mocador."""
    with group((0, 0, 0.665), (0, 0, 0.0), 0.74):
        head(SKIN, 1.9, 1.7, 1.5, 1.3, smile=0.09, tris=3400, neck=False)
        # Coll obert per on s'hi fica el cap
        turn([(0, 0.05), (0.21, 0.04), (0.25, -0.02), (0.30, -0.10), (0.32, -0.105), (0.32, -0.09), (0.27, 0.0), (0.24, 0.10)], "MAT_RvCanvasRed", (0, 0.03, 0), segs=28)
        for s in (-1, 1):
            limb([(0, -0.565, 0.330), (s * 0.09, -0.545, 0.325), (s * 0.20, -0.46, 0.315), (s * 0.28, -0.40, 0.37)], [(0.022, 0.030), (0.026, 0.036), (0.020, 0.026), 0.006], HAIR, 9, 4)
            _hairlocks([((s * 0.37, -0.06 + 0.05 * i, 0.72 - 0.03 * i), (s * 0.02, -0.03 + 0.02 * i, -0.24)) for i in range(4)], HAIR, i0 := 3)
        _hairlocks([((0.31 * cos(a), 0.36 * sin(a), 0.60), (0.04 * cos(a), 0.05 * sin(a), -0.33)) for a in (0.35 + 2.45 * i / 8 for i in range(9))], HAIR, 5, 0.075)
        # Gorra tova de quarters
        o = blend(lambda: (ball(0.47, (0.03, 0.03, 0.93), RED, (1.0, 1.02, 0.42), 20), ball(0.24, (0.16, 0.12, 0.98), RED, (1.3, 1.1, 0.5), 12)), "MAT_FnCheck", 0.03, 700, 3)
        limb([(-0.27, -0.37, 0.845), (0, -0.54, 0.825), (0.27, -0.37, 0.845)], [(0.05, 0.016), (0.13, 0.020), (0.05, 0.016)], "MAT_FnCheck", 10, 4)
        ball(0.028, (0.03, 0.03, 1.125), "MAT_FnCheck", segs=8)
        # Dents i un clavell a l'orella
        box((0.12, 0.02, 0.035), (0, -0.425, 0.247), "MAT_RvIvory", 0.008)
    # Cavallet
    for sx in (-1, 1):
        for sy in (-1, 1):
            bar((sx * 0.30, sy * 0.27, 0.0), (sx * 0.17, sy * 0.13, 0.555), 0.042, 0.042, PINE)
        bar((sx * 0.255, -0.235, 0.16), (sx * 0.255, 0.235, 0.16), 0.05, 0.022, PINE)
    box((0.44, 0.40, 0.035), (0, 0, 0.565), PINE, 0.006)
    cyl(0.10, 0.12, (0, 0.02, 0.63), PINE, segs=16)
    F.settle()


def gegant():
    """Gegant de processó: bust de cartró pedra, corona i faldilles llargues sobre la carcassa."""
    def skirt(z, w, d, k, ph):
        return [((w + k * cos(10 * a + ph) * 0.05) * cos(a), (d + k * cos(10 * a + ph) * 0.05) * sin(a), z) for a in (tau * j / 60 for j in range(60))]
    o = loft([skirt(0.30, 0.62, 0.56, 1.0, 0.0), skirt(0.36, 0.63, 0.57, 1.0, 0.0), skirt(1.0, 0.53, 0.47, 0.9, 0.15), skirt(1.65, 0.38, 0.32, 0.6, 0.1), skirt(1.98, 0.255, 0.205, 0.25, 0.0)], "Faldilla", "MAT_FnVelvetGreen")
    L._shade(o, 70)
    add(o)
    for z, w, d in ((0.40, 0.660, 0.600), (0.50, 0.645, 0.585)):
        hoop([[((w + 0.050 * cos(10 * a)) * cos(a) * q, (d + 0.050 * cos(10 * a)) * sin(a) * q, z + dz) for q, dz in ((0.985, -0.02), (1.008, -0.022), (1.004, 0.022), (0.98, 0.02))] for a in (tau * j / 60 for j in range(60))], GOLD, 60)
    # Carcassa que surt per sota
    for sx in (-1, 1):
        for sy in (-1, 1):
            bar((sx * 0.36, sy * 0.32, 0.0), (sx * 0.30, sy * 0.26, 0.8), 0.045, 0.045, PINE)
        bar((sx * 0.352, -0.32, 0.10), (sx * 0.352, 0.32, 0.10), 0.05, 0.03, PINE)
    for sy in (-1, 1):
        bar((-0.36, sy * 0.312, 0.16), (0.36, sy * 0.312, 0.16), 0.05, 0.03, PINE)

    def torso():
        limb([(0, 0, 1.92), (0, 0, 2.10), (0, -0.01, 2.34), (0, 0, 2.52), (0, 0.01, 2.60)], [(0.22, 0.17), (0.235, 0.18), (0.30, 0.20), (0.29, 0.155), (0.12, 0.10)], RED, 20, 4, (0, 1, 0))
        for s in (-1, 1):
            limb([(s * 0.27, 0, 2.47), (s * 0.40, 0.02, 2.22), (s * 0.41, -0.06, 2.00)], [0.115, 0.100, 0.085], RED, 12, 4)
            limb([(s * 0.41, -0.05, 2.02), (s * 0.34, -0.25, 1.94), (s * 0.24 if s < 0 else s * 0.30, -0.38, 2.04)], [0.085, 0.078, 0.070], RED, 12, 4)
    blend(torso, "MAT_FnVelvetRed", 0.020, 1300, 4)
    # Capa per darrere
    def cape(u, v):
        a = 0.10 + (pi - 0.20) * u
        q = 0.30 + 0.05 * v + 0.40 * v ** 1.5 + 0.028 * sin(u * tau * 6) * (0.3 + v)
        return q * 1.05 * cos(a), 0.03 + q * 0.92 * sin(a), 2.52 - 2.02 * v + 0.05 * sin(pi * u) * (1 - v)
    sheet(cape, 30, 6, 0.014, "MAT_RvVelvetPurple", 70)
    for i in range(22):
        a = -0.35 + (pi + 0.70) * i / 21
        ball(0.062, (0.265 * cos(a), 0.0 + 0.215 * sin(a), 2.555 - 0.02 * abs(sin(a))), "MAT_FnLinen", segs=6)
    # Medalló i cinturó
    pipe([(-0.17, -0.155, 2.50), (-0.09, -0.225, 2.38), (0, -0.232, 2.31), (0.09, -0.225, 2.38), (0.17, -0.155, 2.50)], 0.012, GOLD, 0.06, 6)
    disc(0.045, -0.232, 2.28, GOLD, t=0.03)
    hoop([[(0.262 * q * cos(a), 0.212 * q * sin(a), 1.985 + dz) for q, dz in ((0.96, -0.035), (1.06, -0.035), (1.06, 0.035), (0.96, 0.035))] for a in (tau * j / 28 for j in range(28))], GOLD)
    # Mans: una amb ceptre, l'altra oberta
    for s, p in ((-1, (-0.225, -0.405, 2.06)), (1, (0.29, -0.405, 2.06))):
        def hand(s=s, p=p):
            x, y, z = p
            limb([(x + s * 0.01, y + 0.03, z - 0.01), (x, y - 0.02, z + 0.02)], [(0.042, 0.032), (0.05, 0.028)], SKIN, 10, 2)
            for k in range(4):
                b = (k - 1.5) * 0.024
                if s < 0:
                    limb([(x + 0.035, y - 0.02, z + 0.045 - k * 0.026), (x + 0.02, y - 0.075, z + 0.045 - k * 0.026), (x - 0.035, y - 0.060, z + 0.043 - k * 0.026)], [0.015, 0.014, 0.011], SKIN, 7, 3)
                else:
                    limb([(x + b, y - 0.03, z + 0.02), (x + b * 1.4, y - 0.085, z + 0.045), (x + b * 1.5, y - 0.125, z + 0.04)], [0.015, 0.0135, 0.010], SKIN, 7, 2)
        blend(hand, SKIN, 0.007, 330, 2)
    with group((-0.227, -0.462, 2.03), (0.10, -0.08, 0)):
        twist(0.013, -0.42, 0.42, 5, GOLD, (0, 0), 6, 0.16, 6)
        turn([(0, 0.40), (0.03, 0.42), (0.022, 0.46), (0.048, 0.51), (0.05, 0.55), (0.02, 0.60), (0.01, 0.66), (0, 0.67)], GOLD, segs=14)
        turn([(0, -0.46), (0.02, -0.44), (0.016, -0.40), (0, -0.39)], GOLD, segs=10)
    with group((0, 0.0, 2.72), (0, 0, 0), 0.50):
        head(SKIN, 1.15, 0.6, 1.0, 0.9, smile=0.01, tris=1700)

        def beard():
            limb([(0, -0.40, 0.17), (0, -0.44, 0.03), (0, -0.42, -0.16), (0, -0.46, -0.27)], [(0.17, 0.06), (0.17, 0.085), (0.10, 0.07), (0.03, 0.03)], HAIR, 12, 4, (0, 1, 0))
            for s in (-1, 1):
                limb([(s * 0.355, -0.05, 0.55), (s * 0.34, -0.14, 0.32), (s * 0.23, -0.31, 0.12), (s * 0.08, -0.42, 0.03)], [0.05, 0.06, 0.085, 0.09], HAIR, 10, 4)
                limb([(0, -0.52, 0.335), (s * 0.10, -0.49, 0.315), (s * 0.20, -0.42, 0.24)], [0.028, 0.034, 0.012], HAIR, 8, 3)
        blend(beard, HAIR, 0.020, 900, 2)
        _hairlocks([((0.37 * cos(a), 0.05 + 0.38 * sin(a), 0.72), (0.09 * cos(a), 0.10 * sin(a), -0.80)) for a in (-0.15 + 3.45 * i / 11 for i in range(12))], HAIR, 9, 0.085)
        for s in (-1, 1):
            ball(0.36, (0, 0.06, 0.78), HAIR, (1.12, 1.18, 0.82), 16) if s > 0 else None
        crown = []
        for i in range(48):
            a = tau * i / 48
            h = 0.16 + 0.15 * max(0, cos(a * 8)) ** 1.5
            crown.append([(q * cos(a), 0.03 + q * 1.06 * sin(a), z) for q, z in ((0.400, 0.84), (0.425, 0.84), (0.455, 0.84 + h), (0.432, 0.84 + h))])
        hoop(crown, GOLD, 50)
        for i in range(8):
            a = tau * i / 8
            ball(0.030, (0.445 * cos(a), 0.03 + 0.472 * sin(a), 1.175), GOLD, segs=8)
            ball(0.028, (0.424 * cos(a + tau / 16), 0.03 + 0.450 * sin(a + tau / 16), 0.915), "MAT_RvGlassRed" if i % 2 else "MAT_RvJade", (1, 1, 1.4), 8)


def falla():
    """Ninot de falla: polític panxut enfilat a una caixa forta, amb puro i copalta."""
    box((0.84, 0.74, 0.12), (0, 0, 0.06), PINE, 0.01)
    plate([(-0.42, 0.0), (0.42, 0.0), (0.42, 0.10), (-0.42, 0.10)], -0.385, -0.365, CREAM, 0.004, (0, 0, 0.012))
    cushion((0.66, 0.56, 0.56), (0, 0.02, 0.39), "MAT_FnSafeGreen", 0.03, r=0.03, wrinkle=0, n=6)
    box((0.50, 0.03, 0.42), (0, -0.268, 0.39), "MAT_FnSafeGreen", 0.012)
    disc(0.055, -0.295, 0.42, BRASS, -0.05, 0.03, 20)
    for i in range(3):
        a = tau * i / 3
        bar((0.13, -0.300, 0.40), (0.13 + 0.06 * cos(a), -0.305, 0.40 + 0.06 * sin(a)), 0.012, 0.012, BRASS)
    for z in (0.24, 0.54):
        cyl(0.016, 0.07, (-0.27, -0.275, z), IRON, segs=10)

    def suit():
        limb([(0, 0.02, 0.80), (0, 0, 0.98), (0, -0.02, 1.16), (0, 0.02, 1.36), (0, 0.03, 1.47)], [(0.22, 0.20), (0.29, 0.29), (0.285, 0.285), (0.225, 0.19), (0.10, 0.10)], BLUE, 20, 4, (0, 1, 0))
        # Cames: una encreuada
        limb([(-0.13, -0.02, 0.80), (-0.17, -0.34, 0.80), (-0.18, -0.40, 0.62), (-0.18, -0.385, 0.42)], [0.13, 0.105, 0.088, 0.075], BLUE, 12, 4)
        limb([(0.13, -0.02, 0.82), (0.06, -0.36, 0.93), (-0.12, -0.46, 0.92), (-0.30, -0.46, 0.86)], [0.13, 0.108, 0.088, 0.072], BLUE, 12, 4)
        limb([(0.24, 0.02, 1.36), (0.37, -0.02, 1.18), (0.30, -0.22, 1.12), (0.18, -0.36, 1.26)], [0.095, 0.085, 0.072, 0.060], BLUE, 12, 4)
        limb([(-0.24, 0.02, 1.36), (-0.42, -0.03, 1.26), (-0.55, -0.12, 1.46), (-0.58, -0.14, 1.60)], [0.095, 0.085, 0.070, 0.058], BLUE, 12, 4)
    blend(suit, "MAT_FnRobeBlue", 0.018, 3600, 4)

    for i, (y, z) in enumerate(((-0.302, 0.94), (-0.312, 1.04), (-0.304, 1.14), (-0.262, 1.24))):
        ball(0.017, (0, y, z), GOLD, segs=8)
    pipe([(0.02, -0.318, 1.06), (0.10, -0.315, 0.985), (0.19, -0.255, 1.03)], 0.007, GOLD, 0.05, 6, 5)
    for s in (-1, 1):
        plate([(0, 0), (s * 0.115, 0.05), (s * 0.115, -0.05)], -0.018, 0.018, RED, 0.008, (0, -0.128, 1.435), (0.35, 0, 0))
        turn([(0, 0), (0.028, 0), (0.028, 0.03), (0, 0.03)], RED, (0, -0.128, 1.42), segs=10) if s > 0 else None
    for (a, b, c) in (((-0.18, -0.40, 0.33), (-0.185, -0.47, 0.285), (-0.19, -0.565, 0.272)), ((-0.34, -0.46, 0.85), (-0.42, -0.50, 0.84), (-0.45, -0.545, 0.93))):
        limb([a, b, c], [0.060, 0.062, 0.052], "MAT_FnLacquer", 12, 4)

    def hands():
        limb([(0.185, -0.35, 1.25), (0.155, -0.40, 1.30)], [0.045, 0.052], SKIN, 10, 2)
        for k in range(4):
            limb([(0.185 - 0.018 * k, -0.425, 1.335), (0.155 - 0.02 * k, -0.46, 1.33 - 0.005 * k), (0.135 - 0.02 * k, -0.44, 1.295)], [0.018, 0.017, 0.013], SKIN, 7, 2)
        limb([(-0.578, -0.14, 1.585), (-0.585, -0.145, 1.66)], [0.045, 0.056], SKIN, 10, 2)
        for k in range(4):
            b = (k - 1.5)
            limb([(-0.585 + 0.026 * b, -0.145, 1.69), (-0.590 + 0.040 * b, -0.16, 1.77), (-0.590 + 0.045 * b, -0.18, 1.815)], [0.019, 0.017, 0.013], SKIN, 7, 2)
        limb([(-0.54, -0.15, 1.66), (-0.495, -0.17, 1.70), (-0.48, -0.18, 1.735)], [0.020, 0.018, 0.013], SKIN, 7, 2)
    blend(hands, SKIN, 0.009, 1100, 2)
    with group((0, 0.0, 1.50), (0.05, 0, 0.14), 0.44):
        head(SKIN, 2.2, 1.8, 1.8, 1.4, smile=0.12, tris=2400)
        for s in (-1, 1):
            _hairlocks([((s * 0.36, 0.0 + 0.08 * i, 0.66), (s * 0.08, 0.02, -0.18)) for i in range(4)], "MAT_FnGesso", 2, 0.06)
        turn([(0, 0.0), (0.30, 0.0), (0.42, -0.01), (0.56, 0.02), (0.585, 0.05), (0.57, 0.055), (0.42, 0.03), (0.365, 0.04), (0.355, 0.32), (0.40, 0.60), (0.38, 0.62), (0, 0.61)], "MAT_FnLacquer", (0.03, 0.04, 0.88), (0.0, 0.14, 0), 28)
        turn([(0.35, 0.05), (0.378, 0.05), (0.374, 0.15), (0.35, 0.15), (0.35, 0.05)], RED, (0.03, 0.04, 0.88), (0.0, 0.14, 0), 28)
        with group((0.10, -0.44, 0.245), (pi / 2 - 0.12, 0, 0.75)):
            turn([(0, -0.03), (0.026, -0.03), (0.036, 0.10), (0.034, 0.36), (0, 0.36)], HAIR, segs=12)
            cyl(0.0385, 0.045, (0, 0, 0.15), GOLD, segs=12)
            turn([(0, 0.0), (0.032, 0.0), (0.026, 0.05), (0, 0.06)], "MAT_FnGesso", (0, 0, 0.357), segs=12)
    # Saquets de diners i bitllets
    for x, y, r, k in ((0.32, -0.27, 0.10, 0), (-0.05, 0.36, 0.0, 1)):
        if not r:
            continue
        turn([(0, 0), (0.085, 0.0), (0.12, 0.05), (0.115, 0.11), (0.06, 0.165), (0.035, 0.18), (0.06, 0.215), (0.05, 0.22), (0, 0.19)], "MAT_RvBurlap", (x, y, 0.12), segs=16, smooth=2, angle=70)
        ring(0.040, 0.008, (x, y, 0.302), "MAT_RvRope", a=14, b=6)


def mortars():
    """Bateria de morters de focs: caixa de fusta amb sis tubs, metxa i carcasses."""
    for s in (-1, 1):
        for i in range(3):
            box((1.10, 0.024, 0.095), (0, s * 0.17, 0.09 + 0.17 * i), PINE, 0.004)
        for x in (-0.53, 0.0, 0.53):
            box((0.045, 0.024, 0.56), (x, s * 0.1945, 0.28), PINE, 0.004)
        box((0.09, 0.62, 0.045), (s * 0.42, 0, 0.022), PINE, 0.005)
        box((0.022, 0.32, 0.12), (s * 0.545, 0, 0.42), PINE, 0.004)
    box((1.06, 0.32, 0.02), (0, 0, 0.055), PINE, 0.003)
    rs = (0.052, 0.060, 0.052, 0.066, 0.052, 0.060)
    for i, r in enumerate(rs):
        x = -0.44 + 0.176 * i
        h = (0.72, 0.78, 0.70, 0.86, 0.74, 0.80)[i]
        with group((x, 0.0, 0.066), ((0.03, -0.02, 0.04, 0, -0.035, 0.02)[i], 0, 0)):
            turn([(0, 0), (r, 0), (r, h), (r * 0.86, h), (r * 0.86, h * 0.45), (0, h * 0.45)], "MAT_FnCard" if i in (1, 4) else "MAT_FnIron", segs=20)
            cyl(r * 0.86 - 0.001, 0.004, (0, 0, h * 0.5), SHADOW, segs=16)
            if i in (1, 4):
                cyl(r + 0.0025, h * 0.30, (0, 0, h * 0.62), RED, segs=20)
                for z in (0.50, 0.74):
                    cyl(r + 0.004, 0.012, (0, 0, h * z), GOLD, segs=20)
            pipe([(r * 0.5, -r * 0.4, h * 0.52), (r * 0.5, -r * 0.6, h + 0.015), (r * 0.6, -r - 0.012, h - 0.01), (0.03, -0.225, 0.60)], 0.0028, "MAT_RvRope", 0.03, 5, 4)
    pipe([(-0.50, -0.222, 0.655), (-0.2, -0.225, 0.64), (0.1, -0.22, 0.66), (0.47, -0.222, 0.645), (0.62, -0.26, 0.40), (0.68, -0.36, 0.008), (0.86, -0.42, 0.006), (0.92, -0.30, 0.006)], 0.0035, "MAT_RvRope", 0.08, 6, 5)
    # Carcasses a terra
    for x, y, r, m in ((-0.33, -0.36, 0.058, "MAT_FnCard"), (-0.18, -0.42, 0.048, RED), (0.86, 0.02, 0.058, "MAT_FnCard")):
        ball(r, (x, y, r), m, segs=16)
        ring(r * 1.0, 0.0035, (x, y, r), "MAT_FnPaperOld", (0.4, 0.3, 0), 22, 5)
        cyl(r * 0.45, r * 0.7, (x, y, r * 1.95), "MAT_FnPaperOld", segs=12, bevel=0.003)
        pipe([(x, y, r * 2.2), (x + 0.02, y, r * 2.8), (x + 0.07, y - 0.02, r * 2.9)], 0.0025, "MAT_RvRope", 0.03, 5)


def firework_wheel():
    """Roda de foc: rodeta de llistons amb coets, clavada en un pal amb peu de creu."""
    c = 1.72
    box((0.09, 0.09, 2.05), (0, 0.06, 1.03), PINE, 0.008)
    for a in range(2):
        with group((0, 0.06, 0), (0, 0, a * pi / 2)):
            box((1.1, 0.075, 0.07), (0, 0, 0.0375 + 0.071 * a * 0.0 + (0.0 if a == 0 else 0.0005)), PINE, 0.008) if a == 0 else [box((0.50, 0.075, 0.07), (s * 0.30, 0, 0.0375), PINE, 0.008) for s in (-1, 1)]
            for s in (-1, 1):
                bar((s * 0.42, 0, 0.065), (s * 0.035, 0, 0.50), 0.05, 0.035, PINE)
    cyl(0.014, 0.26, (0, -0.06, c), IRON, (pi / 2, 0, 0), 10)
    cyl(0.055, 0.07, (0, -0.10, c), PINE, (pi / 2, 0, 0), 16, 0.006)
    turn([(0, 0), (0.026, 0), (0.018, 0.016), (0, 0.02)], IRON, (0, -0.18, c), (pi / 2, 0, 0), 6)
    ring(0.56, 0.012, (0, -0.10, c), "MAT_RvWicker", (pi / 2, 0, 0), 40, 7)
    ring(0.30, 0.010, (0, -0.10, c), "MAT_RvWicker", (pi / 2, 0, 0), 32, 6)
    rng = random.Random(2)
    for i in range(8):
        a = tau * i / 8
        bar((0.05 * cos(a), -0.10, c + 0.05 * sin(a)), (0.57 * cos(a), -0.10, c + 0.57 * sin(a)), 0.028, 0.016, PINE)
        burnt = i in (2, 3, 6)
        with group((0.565 * cos(a + 0.36), -0.10, c + 0.565 * sin(a + 0.36)), (0, -(a + 0.36) + rng.uniform(-0.08, 0.08), 0)):
            # Coet tangencial amb con i lligams
            m = "MAT_RvWoodBurnt" if burnt else ("MAT_FnCard", RED)[i % 2]
            turn([(0, -0.13), (0.022, -0.13), (0.028, -0.12), (0.028, 0.12), (0.004, 0.17), (0, 0.17)], m, segs=12)
            for z in (-0.07, 0.07):
                ring(0.029, 0.004, (0, 0, z), "MAT_RvRope", a=12, b=5)
            if not burnt:
                pipe([(0, 0, -0.13), (0.0, -0.01, -0.17), (-0.05, -0.02, -0.20)], 0.0025, "MAT_RvRope", 0.03, 5)
    for i in range(4):
        a = tau * i / 4 + 0.4
        cyl(0.030, 0.10, (0.30 * cos(a), -0.155, c + 0.30 * sin(a)), ("MAT_FnMustard", BLUE)[i % 2], (pi / 2, 0, 0), 12, 0.003)
    pipe([(0.40 * cos(a) + 0.02 * sin(5 * a), -0.128, c + 0.40 * sin(a)) for a in (tau * i / 30 for i in range(27))], 0.0030, "MAT_RvRope", 0.0, 5, 1)


def mask():
    """Màscara veneciana amb plomes i peu de vareta."""
    def fn(u, v):
        x = (u - 0.5) * 2
        z = (0.5 - v) * 2
        h = 0.062 + 0.020 * abs(x) ** 1.4 - 0.030 * max(0, 1 - abs(x) * 3.2) * (1 if z > 0 else 0.1)
        zz = z * h * (1 - 0.40 * abs(x) ** 5) + 0.030 * abs(x) ** 2.2
        nose = 0.038 * max(0, 1 - abs(x) * 4.2) ** 1.0 * max(0, 0.65 - z) ** 0.8
        return 0.098 * x, -0.058 * cos(x * 1.25) - nose * 1.0 + 0.058, zz - 0.020 * max(0, 1 - abs(x) * 4) * max(0, -z)
    o = sheet(fn, 32, 14, 0.004, CREAM, 70)
    # Forats dels ulls: ametlla fosca amb vora daurada
    for s in (-1, 1):
        eye = smooth_closed([(s * 0.020, -0.002), (s * 0.034, 0.013), (s * 0.052, 0.016), (s * 0.070, 0.010), (s * 0.056, -0.008), (s * 0.036, -0.010)], 4)
        pts = []
        for x, z in eye:
            y = -0.058 * cos(x / 0.098 * 1.25) + 0.058 - 0.0028 - 0.038 * max(0, 1 - abs(x / 0.098) * 4.2) * max(0, 0.65 - z / 0.065) ** 0.8
            pts.append((x, y, z))
        add(loft([[(x, y, z) for x, y, z in pts], [(x, y + 0.004, z) for x, y, z in pts]], "Ull", SHADOW))
        pipe(pts + [pts[0]], 0.0022, GOLD, 0, 6, 1)
        pipe([(s * 0.022, -0.012, 0.030), (s * 0.045, -0.014, 0.042), (s * 0.068, -0.002, 0.038), (s * 0.080, 0.008, 0.052)], 0.0022, GOLD, 0.02, 6)
        pipe([(s * 0.030, -0.014, -0.026), (s * 0.055, -0.006, -0.034), (s * 0.076, 0.006, -0.018)], 0.0020, GOLD, 0.02, 6)
    edge = [fn(i / 32, 0) for i in range(33)] + [fn(1, j / 6) for j in range(1, 7)] + [fn(1 - i / 32, 1) for i in range(1, 33)] + [fn(0, 1 - j / 6) for j in range(1, 7)]
    pipe([(x, y - 0.001, z) for x, y, z in edge], 0.0036, GOLD, 0, 6, 1)
    # Plomes
    for i in range(7):
        a = (i - 3) * 0.20
        h = 0.20 - 0.012 * abs(i - 3) ** 1.6

        def feather(u, v, a=a, h=h, i=i):
            w = 0.021 * sin(pi * min(1, 0.10 + 0.9 * v)) ** 0.55 * (1 + 0.10 * sin(v * 40))
            b = a * (1 + 0.5 * v)
            x, z = 0.012 * (i - 3) + h * v * sin(b), 0.050 + h * v * cos(b)
            q = (u - 0.5) * 2 * w
            return x + q * cos(b), 0.004 + 0.002 * abs(i - 3) - 0.050 * v * v - 0.006 * abs(u - 0.5) + 0.05 * v * 0, z - q * sin(b)
        sheet(feather, 4, 14, 0.0016, (RED, "MAT_RvVelvetPurple")[i % 2], 60)
        pipe([feather(0.5, k / 6) for k in range(7)], 0.0014, "MAT_RvIvory", 0, 5, 1)
    turn([(0, 0), (0.013, 0.0), (0.015, 0.004), (0, 0.010)], "MAT_RvGlassRed", (0, -0.006, 0.046), (pi / 2, 0, 0), 12)
    ring(0.015, 0.003, (0, -0.005, 0.046), GOLD, (pi / 2, 0, 0), 16, 6)
    # Peu
    pipe([(0.094, 0.016, 0.02), (0.112, 0.018, -0.02), (0.104, 0.02, -0.21)], 0.0042, GOLD, 0.04, 8)
    turn([(0, 0), (0.052, 0), (0.055, 0.006), (0.040, 0.014), (0.014, 0.018), (0.008, 0.028), (0, 0.028)], "MAT_RvEbony", (0.104, 0.02, -0.228), segs=20)
    L.bpy.context.view_layer.update()
    for o in F.P:
        o.matrix_world = Matrix.Translation((-0.05, 0, 0.228)) @ o.matrix_world


def teddy():
    """Ós de peluix gegant de tómbola, assegut i una mica tort."""
    fur, pale = "MAT_FnMustard", "MAT_FnCrochet"
    with group((0, 0, 0), (0, 0, 0)):
        def body():
            limb([(0, 0.06, 0.10), (0, 0.04, 0.26), (0.01, 0.03, 0.46), (0.015, 0.02, 0.58)], [(0.25, 0.23), (0.28, 0.25), (0.22, 0.19), (0.13, 0.12)], fur, 18, 4, (0, 1, 0))
            for s in (-1, 1):
                limb([(s * 0.15, 0.0, 0.13), (s * 0.24, -0.20, 0.125), (s * 0.29, -0.40, 0.12), (s * 0.30, -0.47, 0.15)], [0.13, 0.125, 0.105, 0.115], fur, 14, 4)
                limb([(s * 0.30, -0.47, 0.09), (s * 0.305, -0.485, 0.20), (s * 0.31, -0.48, 0.25)], [0.09, 0.105, 0.075], fur, 12, 3)
                limb([(s * 0.18, 0.02, 0.50), (s * 0.31, -0.03, 0.40), (s * 0.36, -0.13, 0.28), (s * 0.35, -0.19, 0.22)], [0.095, 0.088, 0.080, 0.078], fur, 14, 4)
        skin = blend(body, fur, 0.017, 3200, 5)
        with group((0.02, 0.0, 0.58), (0.06, 0.13, 0.10)):
            def hd():
                ball(0.215, (0, 0.0, 0.17), fur, (1.10, 1.0, 0.98), 20)
                ball(0.105, (0, -0.175, 0.125), fur, (1.12, 1.0, 0.88), 14)
                for s in (-1, 1):
                    limb([(s * 0.165, 0.02, 0.32), (s * 0.20, 0.02, 0.375)], [(0.075, 0.042), (0.066, 0.036)], fur, 14, 2, (0, 1, 0))
                    ball(0.09, (s * 0.10, -0.115, 0.12), fur, segs=12)
            blend(hd, fur, 0.014, 2600, 5)
            blend(lambda: (ball(0.092, (0, -0.192, 0.122), pale, (1.08, 0.98, 0.80), 14),), pale, 0.012, 420, 3)
            limb([(-0.035, -0.283, 0.158), (0, -0.294, 0.153), (0.035, -0.283, 0.158)], [0.014, 0.022, 0.014], "MAT_FnLeather", 10, 3)
            pipe([(0, -0.290, 0.140), (0, -0.287, 0.105), (0, -0.276, 0.092)], 0.0035, "MAT_FnInk", 0.01, 6)
            for s in (-1, 1):
                pipe([(0, -0.280, 0.098), (s * 0.030, -0.268, 0.080), (s * 0.055, -0.248, 0.088)], 0.0035, "MAT_FnInk", 0.02, 6)
                if s < 0:
                    turn([(0, 0), (0.024, 0), (0.021, 0.012), (0, 0.018)], "MAT_FnBakelite", (s * 0.082, -0.186, 0.225), (pi / 2, 0, -s * 0.35), 14)
                else:
                    # L'ull que falta: un botó cosit
                    turn([(0, 0), (0.030, 0), (0.030, 0.006), (0.024, 0.009), (0, 0.007)], RED, (s * 0.082, -0.186, 0.225), (pi / 2, 0, -s * 0.35), 14)
                limb([(s * 0.172, -0.022, 0.325), (s * 0.197, -0.022, 0.365)], [(0.045, 0.012), (0.036, 0.010)], pale, 10, 2, (0, 1, 0))
        for s in (-1, 1):
            pad(skin, (s * 0.305, -0.5, 0.170), 0.066, 0.078, pale)
        # Panxa apedaçada i costura
        pad(skin, (0.07, -0.2, 0.30), 0.075, 0.075, "MAT_FnCheck", 0.016, 8, 6)
        # Llaç vermell
        with group((0.01, -0.150, 0.565), (0.15, 0.08, 0)):
            for s in (-1, 1):
                limb([(s * 0.01, 0, 0), (s * 0.06, -0.015, 0.018), (s * 0.115, -0.005, 0.01), (s * 0.125, 0.0, 0.0)], [(0.016, 0.018), (0.024, 0.040), (0.022, 0.058), (0.012, 0.052)], "MAT_FnVelvetRed", 12, 4)
                limb([(0, 0, -0.01), (s * 0.03, -0.02, -0.07), (s * 0.055, -0.03, -0.15)], [(0.012, 0.016), (0.008, 0.026), (0.006, 0.032)], "MAT_FnVelvetRed", 8, 3, (0, 1, 0))
            ball(0.028, (0, -0.012, 0), "MAT_FnVelvetRed", (1, 0.8, 1.1), 10)
        ring(0.150, 0.020, (0.012, 0.02, 0.575), "MAT_FnVelvetRed", (0.10, 0.08, 0), 24, 6)
    F.settle()


ASSETS = {
    "RV_FestivalBighead": (capgros, "Capgròs de festa sobre cavallet", "terra", ["festa", "ajuntament", "església", "teatre"]),
    "RV_ProcessionGiant": (gegant, "Gegant de processó amb corona i ceptre", "terra", ["festa", "ajuntament", "església", "teatre"]),
    "RV_FallaFigure": (falla, "Ninot de falla: polític amb puro sobre una caixa forta", "terra", ["festa", "plaça", "ajuntament", "deixalleria"]),
    "RV_FireworkMortars": (mortars, "Bateria de morters de focs d'artifici", "terra", ["festa", "plaça", "magatzem", "platja"]),
    "RV_FireworkWheel": (firework_wheel, "Roda de foc sobre pal", "terra", ["festa", "plaça", "platja"]),
    "RV_CarnivalMask": (mask, "Màscara amb plomes al seu peu", "sobretaula", ["festa", "teatre", "mansió"]),
    "RV_GiantTeddy": (teddy, "Ós de peluix gran de tómbola", "terra", ["fira", "casa", "infantil"]),
}
