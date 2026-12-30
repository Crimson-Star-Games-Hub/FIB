"""Teatre (IV): titelles, vestuari i camerino; i Setmana Santa murciana."""
import random
from math import cos, pi, sin, tau

import furn_lib as F
import mansion_builder_lib as L
from furn_lib import add, ball, bar, book, bottle, box, cushion, cyl, group, picture, pipe, ring, sheet, turn
from pilot_car import loft
from res_espectacle_lib import (BLACK, BLUE, BRASS, BULB, CHROME, CREAM, FAMILY, GOLD, GREEN, IRON, RED, SHADOW, blend, bulbs, candle, disc, drape,
                                flower, head, hoop, lantern_flame, limb, mirror, plate, smooth_closed, twist)

WALNUT, OAK, PINE, STEEL = "MAT_FnWalnut", "MAT_FnOak", "MAT_FnPine", "MAT_FnSteel"
SKIN, HAIR, VELVET, PURPLE = "MAT_FnPolychrome", "MAT_FnHairCarved", "MAT_FnVelvetRed", "MAT_RvVelvetPurple"
SILVER = "MAT_RvAluminium"


def _puppet(suit, trim, hat, seed=0, slack=False):
    """Titella de fils: cap de fusta, cos de drap, mans i sabates; el cap a z = 0, penja cap avall."""
    rng = random.Random(seed)
    with group((0, 0, -0.02), (0.12, 0.1 if seed else -0.08, 0.15 if seed else -0.2), 0.115):
        head(SKIN, 1.7, 1.3, 1.0, 1.2, smile=0.08, tris=700)
        if hat == "cone":
            turn([(0, 0), (0.40, 0.0), (0.42, 0.05), (0.02, 1.05), (0, 1.06)], suit, (0, 0.05, 0.86), (0.12, 0.1, 0), 16)
            ball(0.09, (0.10, 0.17, 1.90), trim, segs=8)
        else:
            blend(lambda: [limb([(0.34 * cos(a), 0.05 + 0.36 * sin(a), 0.86), (0.46 * cos(a), 0.05 + 0.48 * sin(a), 0.55), (0.42 * cos(a), 0.05 + 0.44 * sin(a), 0.12)], [0.12, 0.13, 0.06], HAIR, 7, 2) for a in (-0.1 + 3.35 * i / 8 for i in range(9))] + [ball(0.40, (0, 0.05, 0.80), HAIR, (1, 1.08, 0.75), 12)], HAIR, 0.05, 420, 2)
    for i in range(12):
        a = tau * i / 12
        limb([(0.012 * cos(a), 0.012 * sin(a), -0.052), (0.040 * cos(a), 0.034 * sin(a), -0.060 + 0.004 * (i % 2))], [(0.004, 0.003), (0.011, 0.003)], trim, 6, 1)

    def torso(u, v):
        a = tau * u
        w = 0.030 + 0.026 * v ** 0.7 + 0.010 * v * abs(sin(a * 4))
        return w * 1.15 * cos(a), w * 0.72 * sin(a), -0.058 - 0.165 * v
    sheet(torso, 20, 5, 0.003, suit, 80)
    for k in range(3):
        ball(0.0065, (0, -0.030 - 0.007 * k, -0.095 - 0.035 * k), trim, segs=8)
    for s in (-1, 1):
        e = 0.05 if s > 0 else 0.10 * (0.2 if slack else 1)
        h = (s * (0.095 + 0.02 * rng.random()), -0.030, -0.165 + e)
        limb([(s * 0.026, 0, -0.072), (s * 0.075, 0.008, -0.115), h], [0.015, 0.014, 0.016], suit, 8, 4)
        ball(0.0145, (h[0] + s * 0.006, h[1] - 0.008, h[2]), SKIN, (0.8, 1.0, 1.2), 8)
        kx = s * 0.030
        limb([(kx, 0, -0.205), (kx * 1.3, -0.012, -0.29), (kx * 1.35, 0.0, -0.385)], [0.021, 0.018, 0.015], trim if seed else suit, 8, 4)
        limb([(kx * 1.35, 0.010, -0.392), (kx * 1.4, -0.018, -0.398), (kx * 1.45, -0.045, -0.390)], [0.013, 0.014, 0.010], "MAT_FnLacquer", 8, 3)
        yield_pts = ((h, (s * 0.10, -0.02, 0.36)), ((kx * 1.3, -0.030, -0.29), (s * 0.05, -0.05, 0.365)), ((s * 0.045, 0.0, 0.035), (s * 0.03, 0.03, 0.365)))
        for a, b in yield_pts:
            pipe([a, b], 0.0007, "MAT_FnLinen", 0, 3, 1)
    # Creu de comandament
    with group((0, 0, 0.372), (0.0, 0.05, 0.1)):
        box((0.018, 0.20, 0.010), (0, 0, 0), OAK, 0.003)
        box((0.24, 0.018, 0.010), (0, -0.02, 0.0095), OAK, 0.003)
        box((0.12, 0.016, 0.010), (0, 0.06, 0.0095), OAK, 0.003)
        pipe([(0, 0.03, 0.005), (0, 0.03, 0.045), (0.018, 0.03, 0.055), (0.018, 0.03, 0.035)], 0.0025, IRON, 0.012, 6)


def marionettes():
    """Dues titelles de fils penjades d'un penjador de paret."""
    box((0.86, 0.022, 0.10), (0, -0.011, 0.44), OAK, 0.006)
    for x in (-0.36, 0.36):
        cyl(0.007, 0.006, (x, -0.024, 0.44), BRASS, (pi / 2, 0, 0), 8)
    for i, x in enumerate((-0.22, 0.0, 0.22)):
        pipe([(x, -0.02, 0.45), (x, -0.13, 0.445), (x, -0.145, 0.47)], 0.006, BRASS, 0.02, 8)
    with group((-0.22, -0.135, 0.012)):
        _puppet(RED, CREAM, "cone", 0)
    with group((0.22, -0.135, 0.008)):
        _puppet("MAT_FnVelvetGreen", "MAT_FnMustard", "hair", 3, True)


def puppet_theatre():
    """Teatret de titelles: façana retallada, teló, decorat i dos titelles de guant."""
    W, D, H = 1.16, 0.62, 1.96
    for s in (-1, 1):
        box((0.03, D, 1.70), (s * (W / 2 - 0.018), 0.02, 0.85), "MAT_RvWoodBlue", 0.005)
    front = [(-W / 2, 0.03), (W / 2, 0.03), (W / 2, 0.985), (-W / 2, 0.985)]
    plate(front, -0.30, -0.275, "MAT_RvWoodRed", 0.006)
    for i in range(3):
        x = -0.36 + 0.36 * i
        plate(smooth_closed([(x, 0.18), (x + 0.13, 0.34), (x + 0.13, 0.66), (x, 0.82), (x - 0.13, 0.66), (x - 0.13, 0.34)], 3), -0.312, -0.298, GOLD, 0.004)
        plate(smooth_closed([(x, 0.225), (x + 0.10, 0.36), (x + 0.10, 0.64), (x, 0.775), (x - 0.10, 0.64), (x - 0.10, 0.36)], 3), -0.317, -0.306, BLUE, 0.004)
    box((W + 0.08, 0.20, 0.035), (0, -0.29, 1.003), OAK, 0.008)
    for s in (-1, 1):
        box((0.15, 0.028, 0.72), (s * (W / 2 - 0.075), -0.288, 1.375), "MAT_RvWoodRed", 0.005)
        twist(0.020, 1.035, 1.70, 4, GOLD, (s * (W / 2 - 0.075), -0.322), 8, 0.2, 8)
    crest = [(0, 2.12), (0.09, 2.10), (0.16, 2.02), (0.27, 1.99), (0.38, 2.03), (0.46, 1.95), (0.60, 1.93), (0.62, 1.84), (0.60, 1.70), (0.42, 1.70), (0.30, 1.66), (0.16, 1.70), (0, 1.65)]
    plate(mirror(crest), -0.305, -0.272, "MAT_RvWoodRed", 0.007)
    # Dues cares: riu i plora
    for s, sm in ((-1, 1), (1, -1)):
        with group((s * 0.11, -0.312, 1.885), (0, s * 0.18, 0)):
            plate(smooth_closed([(-0.075, 0.075), (0, 0.085), (0.075, 0.075), (0.07, -0.02), (0, -0.095), (-0.07, -0.02)], 4), -0.014, 0.012, CREAM if s < 0 else GOLD, 0.005)
            for e in (-1, 1):
                limb([(e * 0.052, -0.012, 0.030 - 0.006 * sm), (e * 0.034, -0.0145, 0.038 + 0.004 * sm), (e * 0.016, -0.012, 0.028)], [0.003, 0.0085, 0.003], SHADOW, 6, 3)
            limb([(-0.040, -0.011, -0.030 + 0.016 * sm), (0, -0.014, -0.036 - 0.012 * sm), (0.040, -0.011, -0.030 + 0.016 * sm)], [0.004, 0.010, 0.004], SHADOW, 6, 4)
    for k in range(4):
        for s in (-1, 1):
            ball(0.018, (s * (0.29 + 0.075 * k), -0.310, 1.86), GOLD, segs=8)
    box((W - 0.05, 0.60, 0.022), (0, 0.02, 1.70), "MAT_RvWoodBlue", 0.004)
    # Teló i decorat
    for s in (-1, 1):
        drape(s * 0.44, s * 0.05, 1.03, 1.665, -0.235, VELVET, 6, 0.016, 26, 9, 0.60, 0.004)
        ring(0.052, 0.007, (s * 0.385, -0.235, 1.34), GOLD, (0.2, 0, 0), 14, 6)
    drape(-0.45, 0.45, 1.585, 1.69, -0.262, VELVET, 14, 0.012, 56, 2, 0, 0.004)
    box((0.90, 0.006, 0.006), (0, -0.276, 1.582), GOLD, 0)
    box((W - 0.07, 0.014, 0.68), (0, 0.30, 1.36), "MAT_RvPaintSky", 0)
    plate([(-0.53, 1.03), (0.53, 1.03), (0.53, 1.20), (0.34, 1.32), (0.16, 1.22), (-0.06, 1.38), (-0.30, 1.23), (-0.53, 1.30)], 0.270, 0.282, GREEN, 0.002)
    plate([(0.12, 1.03), (0.46, 1.03), (0.46, 1.34), (0.40, 1.34), (0.40, 1.40), (0.36, 1.40), (0.36, 1.34), (0.30, 1.34), (0.30, 1.50), (0.21, 1.60), (0.12, 1.50)], 0.236, 0.250, CREAM, 0.002)
    for x, z in ((0.21, 1.44), (0.21, 1.27), (0.38, 1.22)):
        plate([(x - 0.025, z - 0.04), (x + 0.025, z - 0.04), (x + 0.025, z + 0.02), (x, z + 0.045), (x - 0.025, z + 0.02)], 0.231, 0.238, SHADOW)
    # Titelles de guant repenjats a la lleixa
    for x, suit, a in ((-0.20, "MAT_FnMustard", -0.35), (0.16, "MAT_RvVelvetBlue", 0.28)):
        with group((x, -0.30, 1.030), (-0.25, a, 0)):
            def glove(u, v):
                b = tau * u
                w = 0.075 - 0.045 * v ** 0.8 + 0.006 * sin(5 * b) * (1 - v)
                return w * 1.1 * cos(b), w * 0.62 * sin(b), 0.012 + 0.19 * v
            sheet(glove, 20, 5, 0.004, suit, 80)
            for s in (-1, 1):
                limb([(s * 0.030, 0, 0.165), (s * 0.075, -0.012, 0.155), (s * 0.10, -0.03, 0.175)], [0.018, 0.017, 0.018], suit, 8, 3)
                ball(0.017, (s * 0.110, -0.036, 0.184), SKIN, segs=8)
            with group((0, 0, 0.205), (0.05, 0, 0.1), 0.125):
                head(SKIN, 2.0 if x < 0 else 1.2, 1.4, 1.5, 1.2, smile=0.08, tris=600)
                if x < 0:
                    turn([(0, 0), (0.46, 0), (0.43, 0.10), (0.20, 0.55), (0, 0.62)], RED, (0, 0.05, 0.80), (0.2, 0, 0), 14)
                else:
                    ball(0.43, (0, 0.10, 0.72), HAIR, (1.05, 1.0, 0.85), 12)


def costume_rack():
    """Penja-robes de vestuari amb rodes: vestits, casaca, capa i barrets a dalt."""
    W = 1.55
    for s in (-1, 1):
        pipe([(s * W / 2, 0, 0.11), (s * W / 2, 0, 1.72)], 0.016, CHROME, 0, 10, 1)
        pipe([(s * W / 2, -0.24, 0.115), (s * W / 2, 0.24, 0.115)], 0.016, CHROME, 0, 10, 1)
        for y in (-0.22, 0.22):
            F.caster(s * W / 2, y, 0.035, 0.112, 0.5 * s + y)
        cyl(0.021, 0.05, (s * W / 2, 0, 1.70), IRON, segs=12, bevel=0.003)
    pipe([(-W / 2, 0, 1.70), (W / 2, 0, 1.70)], 0.014, CHROME, 0, 10, 1)
    pipe([(-W / 2, 0, 0.16), (W / 2, 0, 0.16)], 0.012, CHROME, 0, 10, 1)
    box((W - 0.02, 0.26, 0.018), (0, 0, 0.185), OAK, 0.004)

    def garment(x, mat, length, wide, flare, turn_=0.0, sleeves=True, trim=None, seed=0):
        rng = random.Random(seed)
        with group((x, 0, 1.70), (0, 0, pi / 2 + turn_)):
            pipe([(0, 0, -0.10), (0, 0, -0.03), (0.0, 0.018, -0.004 + 0.022), (0.0, 0.030, 0.0)] if False else [(0, 0.0, -0.10), (0, 0.0, -0.02), (0, 0.016, 0.004), (0, 0.010, 0.0185), (0, -0.010, 0.0175)], 0.0025, IRON, 0.012, 6, 3)
            limb([(-0.20, 0, -0.145), (-0.08, 0, -0.105), (0, 0, -0.098), (0.08, 0, -0.105), (0.20, 0, -0.145)], [(0.010, 0.013)] * 5, OAK, 6, 1, (0, 1, 0))
            ph = rng.uniform(0, 6)

            def cloth(u, v):
                a = tau * u
                t = v
                w = 0.055 + (wide - 0.055) * min(1, t / 0.10) ** 0.55 if t < 0.10 else wide - 0.035 * sin(pi * min(1, (t - 0.10) / 0.42)) + flare * max(0, t - 0.40) ** 1.2
                d = 0.030 + 0.020 * min(1, t * 8) + 0.05 * flare * t
                fold = 0.013 * sin(7 * a + ph) * max(0, t - 0.25)
                z = -0.088 - length * t - (0.055 * min(1, w / 0.2) if t < 0.10 else 0.055) * abs(cos(a)) ** 1.2
                return (w + fold) * cos(a), (d + fold) * sin(a), z
            sheet(cloth, 20, 7, 0.004, mat, 80)
            if sleeves:
                for s in (-1, 1):
                    limb([(s * (wide - 0.03), 0, -0.165), (s * (wide + 0.030), 0.006, -0.35), (s * (wide + 0.022), -0.012, -0.56), (s * (wide + 0.028), -0.018, -0.68)], [(0.035, 0.050), (0.030, 0.050), (0.030, 0.045), (0.036, 0.052)], mat, 8, 3, (0, 1, 0), 0.1)
                    if trim:
                        limb([(s * (wide + 0.0265), -0.016, -0.625), (s * (wide + 0.0285), -0.018, -0.695)], [(0.040, 0.055), (0.042, 0.060)], trim, 8, 1, (0, 1, 0), 0.1)
            if trim:
                for k in range(4):
                    ball(0.0085, (0.0, -0.056 - 0.0 * k, -0.25 - 0.09 * k), trim, segs=6)
    items = ((-0.62, RED, 0.86, 0.20, 0.05, 0.10, True, GOLD), (-0.50, "MAT_RvCanvasSand", 0.98, 0.18, 0.12, -0.08, True, None), (-0.36, PURPLE, 1.18, 0.19, 0.20, 0.05, False, None),
             (-0.20, "MAT_FnVelvetGreen", 0.92, 0.20, 0.06, -0.12, True, GOLD), (0.00, "MAT_RvSilkGold", 1.20, 0.17, 0.26, 0.14, False, None), (0.30, "MAT_RvVelvetBlue", 0.88, 0.20, 0.04, 0.42, True, CREAM), (0.50, "MAT_FnLinen", 1.05, 0.19, 0.10, -0.05, True, None))
    mats = {RED: VELVET}
    for i, (x, m, ln, w, fl, tn, sl, tr) in enumerate(items):
        garment(x, mats.get(m, m), ln, w, fl, tn, sl, tr, i)
    # Penjadors buits
    for x, a in ((0.63, 0.3),):
        with group((x, 0, 1.70), (0.10, 0, pi / 2 + a)):
            pipe([(0, 0.0, -0.10), (0, 0.0, -0.02), (0, 0.016, 0.004), (0, 0.010, 0.0185), (0, -0.010, 0.0175)], 0.0025, IRON, 0.012, 6, 3)
            limb([(-0.20, 0, -0.145), (-0.08, 0, -0.105), (0, 0, -0.098), (0.08, 0, -0.105), (0.20, 0, -0.145)], [(0.010, 0.013)] * 5, OAK, 6, 1, (0, 1, 0))
    # Sabates i caixa de barrets a baix
    for x, y, a in ((-0.55, 0.0, 0.1), (-0.44, -0.02, 0.2)):
        with group((x, y, 0.194), (0, 0, a)):
            limb([(0, 0.09, 0.030), (0, 0.02, 0.026), (0, -0.07, 0.022), (0, -0.12, 0.018)], [(0.030, 0.030), (0.029, 0.026), (0.038, 0.022), (0.026, 0.016)], "MAT_FnLacquer", 10, 3)
            limb([(0, 0.075, 0.05), (0, 0.085, 0.13), (0, 0.090, 0.22)], [0.032, 0.036, 0.042], "MAT_FnLacquer", 10, 3, (0, 1, 0), 0.15)
    turn([(0, 0), (0.15, 0), (0.152, 0.004), (0.152, 0.145), (0, 0.145)], "MAT_RvPlasticPink", (0.42, 0.0, 0.1945), segs=28)
    turn([(0.10, 0.0), (0.157, 0.0), (0.157, 0.045), (0.150, 0.050), (0, 0.050)], CREAM, (0.42, 0.0, 0.300), segs=28)
    pipe([(0.42 - 0.158, 0, 0.30), (0.42 - 0.10, 0, 0.42), (0.42 + 0.10, 0, 0.42), (0.42 + 0.158, 0, 0.30)], 0.004, "MAT_FnLeather", 0.08, 6)


def dressing_table():
    """Tocador de camerino: mirall amb bombetes, calaixos, cosmètics, perruca i tamboret."""
    W, D = 1.24, 0.46
    box((W, D, 0.030), (0, 0, 0.755), "MAT_RvWoodWhite", 0.008)
    for s in (-1, 1):
        box((0.36, D - 0.04, 0.62), (s * (W / 2 - 0.20), 0.01, 0.425), "MAT_RvWoodWhite", 0.006)
        for x in (-0.14, 0.14):
            for y in (-0.16, 0.18):
                turn([(0, 0), (0.016, 0), (0.024, 0.06), (0.030, 0.11), (0, 0.118)], "MAT_RvWoodWhite", (s * (W / 2 - 0.20) + x, y, 0), segs=12)
        for k in range(3):
            z = 0.225 + 0.195 * k
            out = 0.11 if (s, k) == (1, 2) else 0.0
            box((0.325, 0.020, 0.178), (s * (W / 2 - 0.20), -D / 2 + 0.024 - out, z), "MAT_RvWoodWhite", 0.005)
            F.knob(s * (W / 2 - 0.20), -D / 2 + 0.012 - out, z, 0.014, GOLD)
            if out:
                for q in (-1, 1):
                    box((0.010, out + 0.04, 0.12), (s * (W / 2 - 0.20) + q * 0.150, -D / 2 + 0.035 - out / 2, z), WALNUT, 0)
                box((0.29, out + 0.02, 0.008), (s * (W / 2 - 0.20), -D / 2 + 0.03 - out / 2, z - 0.055), WALNUT, 0)
                limb([(s * 0.36, -0.29, z + 0.03), (s * 0.42, -0.27, z + 0.072), (s * 0.48, -0.285, z + 0.03), (s * 0.50, -0.345, z - 0.10)], [(0.03, 0.008), (0.04, 0.010), (0.04, 0.008), (0.03, 0.005)], VELVET, 8, 3)
    box((W - 0.76, D - 0.06, 0.09), (0, 0.01, 0.693), "MAT_RvWoodWhite", 0.005)
    # Mirall
    mw, mh, zc = 0.98, 0.76, 1.19
    box((mw, 0.040, mh), (0, 0.195, zc), "MAT_RvWoodWhite", 0.012)
    box((mw - 0.20, 0.008, mh - 0.17), (0, 0.1745, zc + 0.012), GOLD, 0.002)
    box((mw - 0.225, 0.008, mh - 0.195), (0, 0.1705, zc + 0.012), CHROME, 0.001)
    pts = [(x, zc + mh / 2 - 0.045) for x in (-0.30, -0.10, 0.10, 0.30)] + [(s * (mw / 2 - 0.05), zc + dz) for s in (-1, 1) for dz in (-0.27, -0.09, 0.09, 0.27)]
    for i, (x, z) in enumerate(pts):
        cyl(0.017, 0.020, (x, 0.168, z), GOLD, (pi / 2, 0, 0), 12, 0.002)
        if i not in (2, 9):
            turn([(0, 0), (0.011, 0), (0.013, 0.010), (0.026, 0.032), (0.026, 0.044), (0.016, 0.060), (0, 0.064)], BULB, (x, 0.160, z), (pi / 2, 0, 0), 14, 70)
    with group((-0.27, 0.164, 1.40), (0, 0.10, 0)):
        box((0.10, 0.0015, 0.14), (0, 0, 0), "MAT_FnPaperOld", 0)
        box((0.085, 0.0015, 0.10), (0, -0.0008, 0.010), BLACK, 0)
    # Cosmètics
    z = 0.7705
    bottle(-0.40, 0.02, z, 0.026, 0.13, "MAT_FnGlassAmber", GOLD)
    turn([(0, 0), (0.035, 0), (0.040, 0.012), (0.034, 0.045), (0.012, 0.055), (0.012, 0.075), (0, 0.075)], "MAT_RvGlassRed", (-0.31, 0.07, z), segs=16)
    pipe([(-0.31, 0.07, z + 0.07), (-0.31, 0.03, z + 0.075), (-0.31, -0.02, z + 0.05)], 0.003, "MAT_FnRubber", 0.02, 6)
    ball(0.020, (-0.31, -0.03, z + 0.040), "MAT_FnRubber", (1, 1.3, 1), 10)
    turn([(0, 0), (0.055, 0), (0.057, 0.006), (0.057, 0.030), (0, 0.030)], CREAM, (-0.12, -0.05, z), segs=24)
    ball(0.038, (-0.115, -0.05, z + 0.042), "MAT_RvPlasticPink", (1, 1, 0.45), 14)
    turn([(0, 0), (0.060, 0), (0.060, 0.008), (0, 0.010)], CREAM, (-0.02, -0.12, z), segs=24)
    for i, m in enumerate((VELVET, GOLD, VELVET)):
        with group((0.07 + 0.035 * i, 0.03 - 0.02 * i, z)):
            cyl(0.0095, 0.034, (0, 0, 0.017), BLACK if i != 1 else CHROME, segs=12)
            turn([(0, 0), (0.0065, 0), (0.0065, 0.016), (0.002, 0.026), (0, 0.026)], VELVET, (0, 0, 0.033), segs=10) if i != 1 else cyl(0.0085, 0.022, (0, 0, 0.044), GOLD, segs=12)
    with group((0.05, -0.13, z + 0.008), (0, 0, 0.6)):
        limb([(-0.10, 0, 0), (-0.02, 0, 0), (0.02, 0, 0), (0.10, 0, 0)], [(0.009, 0.006), (0.007, 0.005), (0.022, 0.007), (0.018, 0.006)], WALNUT, 10, 3)
        box((0.085, 0.028, 0.016), (0.055, 0, 0.012), "MAT_RvStraw", 0.003)
    # Cap de fusta amb perruca
    with group((0.38, 0.0, z)):
        turn([(0, 0), (0.075, 0), (0.080, 0.010), (0.055, 0.022), (0.035, 0.06), (0.036, 0.10), (0, 0.10)], WALNUT, segs=20)
        blend(lambda: (limb([(0, -0.012, 0.08), (0, -0.015, 0.14), (0, 0.0, 0.22), (0, 0.005, 0.285)], [0.030, 0.052, (0.072, 0.082), 0.045], CREAM, 14, 4, (0, 1, 0)),), CREAM, 0.008, 500, 2)

        def wig():
            rng = random.Random(2)
            ball(0.088, (0, 0.016, 0.245), HAIR, (0.98, 1.08, 0.90), 14)
            for i in range(17):
                a = -0.35 + (pi + 0.70) * i / 16
                k = rng.uniform(0.9, 1.15)
                limb([(0.075 * cos(a), 0.016 + 0.080 * sin(a), 0.28), (0.092 * cos(a), 0.016 + 0.098 * sin(a), 0.20), (0.086 * cos(a + 0.1), 0.02 + 0.095 * sin(a + 0.1), 0.13), (0.105 * cos(a), 0.02 + 0.112 * sin(a), 0.085 * k)], [0.020, 0.022, 0.019, 0.010], HAIR, 7, 3)
        blend(wig, "MAT_RvStraw", 0.0085, 1800, 2)
    # Tamboret entapissat
    with group((-0.02, -0.52, 0), (0, 0, 0.3)):
        for i in range(4):
            a = tau * (i + 0.5) / 4
            limb([(0.13 * cos(a), 0.13 * sin(a), 0.40), (0.155 * cos(a), 0.155 * sin(a), 0.22), (0.165 * cos(a), 0.165 * sin(a), 0.0)], [0.020, 0.015, 0.011], "MAT_RvWoodWhite", 10, 3, (0, 1, 0), 0.0)
        turn([(0, 0), (0.175, 0), (0.18, 0.01), (0.18, 0.045), (0, 0.045)], "MAT_RvWoodWhite", (0, 0, 0.375), segs=28)
        turn([(0, 0), (0.183, 0.0), (0.198, 0.025), (0.190, 0.060), (0.12, 0.082), (0, 0.085)], VELVET, (0, 0, 0.418), segs=28, angle=70)


# --- Setmana Santa ------------------------------------------------------------

def _lantern(z, k=1.0, lit=False, tilt=(0, 0, 0)):
    """Fanal hexagonal de llautó amb creu; base a z."""
    with group((0, 0, z), tilt, k):
        def hexa(r, zz):
            return [(r * cos(tau * i / 6 + pi / 6), r * sin(tau * i / 6 + pi / 6), zz) for i in range(6)]
        for rows, m in (([(0.05, 0.0), (0.085, 0.03), (0.085, 0.045), (0.075, 0.05)], GOLD), ([(0.118, 0.300), (0.135, 0.312), (0.135, 0.325), (0.070, 0.385), (0.055, 0.42), (0.030, 0.435)], GOLD)):
            add(loft([hexa(r, q) for r, q in rows], "Fanal", m))
        o = loft([hexa(0.071, 0.049), hexa(0.108, 0.302)], "Vidre", "MAT_FnGlassDirty")
        add(o)
        for i in range(6):
            a = tau * i / 6 + pi / 6
            bar((0.076 * cos(a), 0.076 * sin(a), 0.045), (0.114 * cos(a), 0.114 * sin(a), 0.305), 0.010, 0.010, GOLD, 0.002)
            ball(0.012, (0.128 * cos(a), 0.128 * sin(a), 0.337), GOLD, segs=8)
            b = a + pi / 6
            with group((0.117 * cos(b), 0.117 * sin(b), 0.318), (0, 0, b + pi / 2)):
                plate([(-0.045, 0), (0.045, 0), (0.030, 0.030), (0.012, 0.030), (0, 0.052), (-0.012, 0.030), (-0.030, 0.030)], -0.003, 0.003, GOLD, 0.001)
        turn([(0, 0), (0.022, 0), (0.016, 0.02), (0.022, 0.035), (0, 0.05)], GOLD, (0, 0, 0.432), segs=12)
        box((0.010, 0.010, 0.085), (0, 0, 0.515), GOLD, 0.002)
        box((0.050, 0.0095, 0.010), (0, 0, 0.528), GOLD, 0.002)
        candle(0, 0, 0.047, 0.12, 0.020, 2, lit)


def procession_lantern():
    """Fanal processional de vara amb peu."""
    turn([(0, 0), (0.17, 0), (0.18, 0.015), (0.15, 0.035), (0.07, 0.06), (0.04, 0.12), (0.032, 0.20), (0, 0.20)], WALNUT, segs=24)
    cyl(0.017, 1.45, (0, 0, 0.90), "MAT_RvEbony", segs=14)
    for z in (0.25, 0.85, 1.55):
        turn([(0, -0.03), (0.019, -0.03), (0.026, -0.01), (0.026, 0.01), (0.019, 0.03), (0, 0.03)], GOLD, (0, 0, z), segs=14)
    _lantern(1.60, 1.15)


def guide_cross():
    """Creu de guia de plata i fusta, amb canons llavorats i borles."""
    turn([(0, 0), (0.19, 0), (0.20, 0.015), (0.17, 0.040), (0.08, 0.07), (0.045, 0.13), (0.034, 0.22), (0, 0.22)], WALNUT, segs=26)
    cyl(0.018, 1.45, (0, 0, 0.92), SILVER, segs=14)
    for z in (0.26, 0.58, 0.90, 1.22, 1.52):
        turn([(0, -0.035), (0.020, -0.035), (0.029, -0.015), (0.031, 0), (0.029, 0.015), (0.020, 0.035), (0, 0.035)], GOLD, (0, 0, z), segs=16)
    turn([(0, 1.60), (0.020, 1.60), (0.055, 1.645), (0.065, 1.69), (0.050, 1.73), (0.022, 1.76), (0, 1.76)], SILVER, segs=20)
    # Creu: braços amb terminals florejats
    def arm(l):
        return [(-0.026, 0.0), (0.026, 0.0), (0.022, l * 0.55), (0.030, l * 0.72), (0.060, l * 0.78), (0.066, l * 0.86), (0.044, l * 0.89), (0.030, l * 0.94), (0.0, l), (-0.030, l * 0.94), (-0.044, l * 0.89), (-0.066, l * 0.86), (-0.060, l * 0.78), (-0.030, l * 0.72), (-0.022, l * 0.55)]
    with group((0, 0, 2.17)):
        for a, l in ((0, 0.36), (pi / 2, 0.30), (-pi / 2, 0.30), (pi, 0.43)):
            with group((0, 0, 0), (0, a, 0)):
                plate(arm(l), -0.014 + 0.0004 * (a != 0), 0.014 - 0.0004 * (a != 0), SILVER, 0.004)
                plate([(x * 0.55, 0.04 + z * 0.80) for x, z in arm(l)], -0.0185, 0.0185, GOLD, 0.002)
                ball(0.016, (0, -0.018, l * 0.86), "MAT_RvGlassRed", (1, 0.6, 1), 10)
        for i in range(16):
            a = tau * (i + 0.5) / 16
            if i % 4 in (0, 3) or True:
                with group((0, 0, 0), (0, a, 0)):
                    plate([(-0.0065, 0.05), (0.0065, 0.05), (0.0015, 0.185 if i % 2 else 0.15), (-0.0015, 0.185 if i % 2 else 0.15)], -0.004, 0.004, GOLD)
        turn([(0, 0), (0.060, 0), (0.056, 0.010), (0.040, 0.012), (0.036, 0.020), (0, 0.026)], GOLD, (0, -0.013, 0), (pi / 2, 0, 0), 24)
        turn([(0, 0), (0.060, 0), (0.050, 0.012), (0, 0.016)], GOLD, (0, 0.013, 0), (-pi / 2, 0, 0), 24)
    for s in (-1, 1):
        pipe([(s * 0.02, -0.01, 1.72), (s * 0.07, -0.03, 1.62), (s * 0.055, -0.035, 1.42)], 0.004, GOLD, 0.05, 6, 5)
        turn([(0, 0), (0.010, 0.0), (0.018, 0.015), (0.012, 0.03), (0.022, 0.045), (0.027, 0.15), (0, 0.15)], GOLD, (s * 0.055, -0.035, 1.43), (pi, 0, 0), 12)


def banner():
    """Estendard de confraria: vellut brodat, serrell, vara de plata i cordons."""
    turn([(0, 0), (0.20, 0), (0.21, 0.015), (0.18, 0.040), (0.08, 0.07), (0.045, 0.13), (0.032, 0.20), (0, 0.20)], WALNUT, segs=26)
    cyl(0.016, 2.35, (0, 0.02, 1.35), SILVER, segs=14)
    for z in (0.25, 1.05, 2.30):
        turn([(0, -0.03), (0.018, -0.03), (0.027, 0), (0.018, 0.03), (0, 0.03)], GOLD, (0, 0.02, z), segs=14)
    with group((0, 0.02, 2.525)):
        turn([(0, 0), (0.018, 0), (0.030, 0.03), (0.016, 0.055), (0, 0.06)], GOLD, segs=14)
        box((0.014, 0.014, 0.16), (0, 0, 0.13), GOLD, 0.003)
        box((0.095, 0.0135, 0.014), (0, 0, 0.155), GOLD, 0.003)
    cyl(0.012, 0.90, (0, -0.012, 2.34), SILVER, (0, pi / 2, 0), 12)
    for s in (-1, 1):
        ball(0.022, (s * 0.46, -0.012, 2.34), GOLD, segs=12)
    W, H = 0.80, 1.22

    def low(x):
        t = abs(x) / (W / 2)
        return 0.78 + 0.22 * (1 - abs(2 * t - 1) ** 2) * (1 if t > 0 else 1) + 0.0 if t > 0.5 else 0.78 + 0.22 * sin(pi * min(1, 0.5 + 0.0)) * (1 - (1 - 2 * t) ** 2)

    def pos(x, v):
        return -0.032 - 0.016 * sin(x * 19) * v - 0.012 * sin(x * 7 + 1) * v

    def cloth(u, v):
        x = (u - 0.5) * W
        return x, pos(x, v), 2.345 - H * v * low(x)
    sheet(cloth, 32, 12, 0.006, PURPLE, 80)

    def fringe(u, v):
        x = (u - 0.5) * W
        return x, pos(x, 1) - 0.004 + 0.004 * sin(u * 190), 2.345 - H * low(x) + 0.012 - 0.060 * v
    sheet(fringe, 60, 1, 0.006, GOLD, 60)

    def on(x, z, d=0.0065):
        v = max(0, min(1, (2.345 - z) / (H * low(x))))
        return x, pos(x, v) - d, z
    # Brodat: galó, creu amb ràfega i rameig simètric
    for s in (-1, 1):
        pipe([on(s * (W / 2 - 0.030), 2.31 - 0.10 * k) for k in range(9)], 0.0055, GOLD, 0, 6, 1)
        for c in ((0.05, 1.42, 1), (0.05, 2.12, -1)):
            stem = [on(s * (c[0] + 0.26 * t), c[1] + c[2] * (0.03 + 0.13 * sin(pi * t) + 0.12 * t)) for t in (i / 10 for i in range(11))]
            pipe(stem, 0.0045, GOLD, 0, 6, 1)
            for i in range(2, 11, 2):
                x, y, z = stem[i]
                for q in (-1, 1):
                    limb([(x, y, z), on(x + s * 0.014, z + q * 0.026), on(x + s * 0.034, z + q * 0.038)], [(0.004, 0.003), (0.011, 0.004), (0.003, 0.002)], GOLD, 6, 2, (0, 1, 0))
    pipe([on(-W / 2 + 0.03 + (W - 0.06) * i / 12, 2.31) for i in range(13)], 0.0055, GOLD, 0, 6, 1)
    cx, cz = 0.0, 1.78
    box((0.036, 0.012, 0.36), (cx, -0.050, cz), GOLD, 0.004)
    box((0.24, 0.0115, 0.036), (cx, -0.050, cz + 0.055), GOLD, 0.004)
    for i in range(20):
        a = tau * (i + 0.5) / 20
        r = 0.20 if i % 2 else 0.16
        limb([on(0.085 * cos(a), cz + 0.05 + 0.085 * sin(a)), on(r * cos(a), cz + 0.05 + r * sin(a))], [(0.0065, 0.003), (0.002, 0.002)], GOLD, 6, 1, (0, 1, 0))
    ring(0.085, 0.005, (0, -0.043, cz + 0.05), GOLD, (pi / 2, 0, 0), 28, 6)
    for s in (-1, 1):
        pipe([(s * 0.445, -0.02, 2.34), (s * 0.475, -0.05, 2.10), (s * 0.455, -0.05, 1.72), (s * 0.44, -0.05, 1.55)], 0.005, GOLD, 0.1, 6, 5)
        turn([(0, 0), (0.012, 0.0), (0.024, 0.018), (0.015, 0.038), (0.028, 0.055), (0.034, 0.19), (0, 0.19)], GOLD, (s * 0.44, -0.05, 1.56), (pi, 0, 0), 14)


def capuchon():
    """Caputxa de natzarè sobre un bust de fusta, amb medalla i capa curta."""
    turn([(0, 0), (0.13, 0), (0.14, 0.012), (0.12, 0.03), (0.045, 0.045), (0.030, 0.08), (0.030, 0.16), (0, 0.16)], WALNUT, segs=24)

    def fn(u, v):
        a = tau * u - pi / 2
        if v < 0.55:
            t = v / 0.55
            r = 0.006 + 0.098 * t ** 0.92
            w, d, z = r, r * 1.08, 1.12 - 0.60 * t
        else:
            t = (v - 0.55) / 0.45
            w = 0.104 + 0.115 * sin(min(1, t * 1.25) * pi / 2) ** 2.2
            d = 0.112 + 0.022 * t + 0.012 * sin(pi * t)
            z = 0.52 - 0.40 * t
        k = max(0, v - 0.55) * 2.2
        f = 0.010 * sin(9 * a) * k
        drop = 0.07 * k * max(0, -sin(a)) ** 3
        # El con cau una mica enrere
        lean = 0.05 * max(0, 0.55 - v) ** 1.6
        return (w + f) * cos(a), (d + f) * sin(a) + lean, z - drop
    sheet(fn, 40, 26, 0.005, PURPLE, 80)
    # Forats dels ulls amb vora cosida
    for s in (-1, 1):
        eye = smooth_closed([(s * 0.020, 0.0), (s * 0.034, 0.011), (s * 0.052, 0.0), (s * 0.036, -0.010)], 4)
        pts = [(x, -0.1155 * (1 - (x / 0.108) ** 2) ** 0.5 - 0.0012 + 0.10 * z, 0.545 + z) for x, z in eye]
        add(loft([pts, [(x, y + 0.006, z) for x, y, z in pts]], "Ull", SHADOW))
        pipe(pts + pts[:1], 0.0016, GOLD, 0, 5, 1)
    turn([(0, 0.0), (0.05, 0.0), (0.12, 0.05), (0.13, 0.10), (0.07, 0.16), (0.05, 0.22), (0, 0.24)], OAK, (0, 0.01, 0.14), segs=20, angle=60)
    # Cordó amb medalla, resseguint la tela
    def on(a, z):
        s = max(0, -sin(a)) ** 3
        t = 0.0
        for _ in range(40):
            t = min(1.0, max(0.0, t + ((0.52 - 0.40 * t - 0.0693 * t * s) - z) * 1.6))
        w = 0.104 + 0.115 * sin(min(1, t * 1.25) * pi / 2) ** 2.2 + 0.0099 * t * sin(9 * a) + 0.005
        d = 0.112 + 0.022 * t + 0.012 * sin(pi * t) + 0.0099 * t * sin(9 * a) + 0.005
        return w * cos(a), d * sin(a), z
    loop = []
    for i in range(41):
        a = -pi / 2 + tau * i / 40
        loop.append(on(a, 0.235 + 0.21 * (1 + sin(a)) ** 0.7 if sin(a) < 0 else 0.445 + 0.03 * sin(a)))
    pipe(loop, 0.0045, GOLD, 0, 7, 1)
    y = on(-pi / 2, 0.205)[1] - 0.001
    turn([(0, 0), (0.026, 0), (0.027, 0.004), (0.018, 0.006), (0, 0.008)], SILVER, (0, y, 0.205), (pi / 2, 0, 0), 20)
    ring(0.006, 0.0018, (0, y - 0.002, 0.234), SILVER, (0, pi / 2, 0), 10, 5)
    box((0.006, 0.004, 0.030), (0, y - 0.0085, 0.205), GOLD, 0)
    box((0.020, 0.0035, 0.006), (0, y - 0.0085, 0.210), GOLD, 0)


def _crown():
    """Peces de la corona amb ràfega i estrelles, sobre coixí de vellut."""
    cushion((0.38, 0.38, 0.12), (0, 0, 0.062), VELVET, 0.35, r=0.055, wrinkle=0.004, n=10, piping=GOLD, sag=0.02)
    for sx in (-1, 1):
        for sy in (-1, 1):
            pipe([(sx * 0.155, sy * 0.155, 0.095), (sx * 0.186, sy * 0.186, 0.098), (sx * 0.188, sy * 0.188, 0.082)], 0.003, GOLD, 0.01, 6)
            turn([(0, 0), (0.008, 0.0), (0.014, 0.012), (0.009, 0.022), (0.016, 0.034), (0.019, 0.075), (0, 0.075)], GOLD, (sx * 0.188, sy * 0.188, 0.084), (pi, 0, 0), 10)
    z0 = 0.150
    hoop([[(q * cos(a), q * sin(a), z0 + dz) for q, dz in ((0.086, 0.0), (0.094, 0.002), (0.097, 0.012), (0.094, 0.022), (0.097, 0.034), (0.092, 0.040), (0.086, 0.038))] for a in (tau * i / 40 for i in range(40))], GOLD, 40)
    for i in range(12):
        a = tau * i / 12
        ball(0.0085, (0.0965 * cos(a), 0.0965 * sin(a), z0 + 0.018), "MAT_RvGlassRed" if i % 3 == 0 else ("MAT_RvJade" if i % 3 == 1 else "MAT_FnPorcelain"), (0.8, 0.8, 1), 8)
        with group((0.092 * cos(a), 0.092 * sin(a), z0 + 0.034), (0, 0, a + pi / 2)):
            h = 1.0 if i % 2 == 0 else 0.62
            plate(smooth_closed([(-0.020, 0.0), (0.020, 0.0), (0.012, 0.018 * h), (0.022, 0.034 * h), (0.008, 0.044 * h), (0, 0.066 * h), (-0.008, 0.044 * h), (-0.022, 0.034 * h), (-0.012, 0.018 * h)], 2), -0.002, 0.002, GOLD, 0, (0, 0, 0), (0.10, 0, 0))
    # Imperials i món
    for i in range(6):
        a = tau * i / 6
        arc = [(q * cos(a), q * sin(a), z0 + z) for q, z in ((0.090, 0.04), (0.108, 0.085), (0.098, 0.135), (0.060, 0.165), (0.012, 0.160))]
        limb(arc, [(0.007, 0.0025), (0.009, 0.0025), (0.009, 0.0025), (0.007, 0.0025), (0.005, 0.0025)], GOLD, 8, 3, (cos(a), sin(a), 0.2), 0.0)
        for q, z in ((0.107, 0.075), (0.105, 0.115), (0.080, 0.152)):
            ball(0.0052, (q * 1.045 * cos(a), q * 1.045 * sin(a), z0 + z + 0.002), "MAT_FnPorcelain", segs=6)
    ball(0.016, (0, 0, z0 + 0.172), "MAT_FnRobeBlue", segs=14)
    ring(0.0162, 0.0022, (0, 0, z0 + 0.172), GOLD, a=18, b=5)
    box((0.005, 0.005, 0.040), (0, 0, z0 + 0.206), GOLD, 0.001)
    box((0.024, 0.0045, 0.005), (0, 0, z0 + 0.212), GOLD, 0.001)
    # Ràfega de raigs i estrelles per darrere, en mig cercle
    c = z0 + 0.10
    pipe([(0.130 * cos(a), 0.060, c + 0.130 * sin(a)) for a in (-0.35 + (pi + 0.70) * i / 28 for i in range(29))], 0.0035, GOLD, 0, 6, 1)
    for i in range(25):
        a = -0.30 + (pi + 0.60) * i / 24
        r = 0.205 if i % 2 == 0 else 0.170
        limb([(0.128 * cos(a), 0.060, c + 0.128 * sin(a)), (r * cos(a), 0.060, c + r * sin(a))], [(0.0055, 0.0018), (0.0016, 0.0012)], GOLD, 6, 1, (0, 1, 0), 0.2)
        if i % 2 == 0:
            pts = [(0.013 * (1 if j % 2 == 0 else 0.42) * sin(pi * j / 5), 0.013 * (1 if j % 2 == 0 else 0.42) * cos(pi * j / 5)) for j in range(10)]
            plate(pts, 0.0565, 0.0635, SILVER, 0, ((r + 0.008) * cos(a), 0, c + (r + 0.008) * sin(a)))
    for s in (-1, 1):
        pipe([(s * 0.122, 0.060, c - 0.045), (s * 0.090, 0.050, c - 0.075), (s * 0.075, 0.055, z0 + 0.018)], 0.0035, GOLD, 0.02, 6)


def crown():
    """Corona processional sobre coixí, amb les borles i la tela per sobre de terra."""
    with group((0, 0, 0.020)):
        _crown()


def procession_float():
    """Pas de processó: tron daurat amb vares, flors, candelers, fanals i la creu amb sudari."""
    W, D = 1.55, 2.60
    # Faldilla de vellut
    def skirt(u, v):
        per = 2 * (W + D) - 0.4
        s = u * per
        w, d = W / 2 - 0.05, D / 2 - 0.05
        side = [(2 * w, (-w, -d), (1, 0), (0, -1)), (2 * d, (w, -d), (0, 1), (1, 0)), (2 * w, (w, d), (-1, 0), (0, 1)), (2 * d, (-w, d), (0, -1), (-1, 0))]
        s = u * (4 * w + 4 * d)
        for ln, (x, y), (dx, dy), (nx, ny) in side:
            if s <= ln + 1e-9:
                f = 0.020 * sin(s * 20) * (0.25 + v)
                return x + dx * s + nx * f, y + dy * s + ny * f, 0.80 - 0.74 * v
            s -= ln
        return -w, -d, 0.80 - 0.74 * v
    sheet(skirt, 112, 2, 0.008, VELVET, 80)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.08, 0.08, 0.80), (sx * (W / 2 - 0.16), sy * (D / 2 - 0.18), 0.40), PINE, 0.006)
        # Vares de costaler
        x = sx * 0.40
        limb([(x, -D / 2 - 0.62, 0.72), (x, 0, 0.72), (x, D / 2 + 0.62, 0.72)], [0.042, 0.045, 0.042], WALNUT, 12, 2, (1, 0, 0), 0.5)
        for sy in (-1, 1):
            turn([(0, 0), (0.048, 0), (0.050, 0.05), (0.038, 0.075), (0, 0.085)], GOLD, (x, sy * (D / 2 + 0.60), 0.72), (sy * -pi / 2, 0, 0), 14)
    # Tron esglaonat i tallat
    prof = ((0.0, 0.79), (0.035, 0.82), (0.045, 0.87), (0.0, 0.90), (-0.045, 0.98), (-0.05, 1.07), (-0.01, 1.13), (0.03, 1.15), (0.03, 1.19), (-0.02, 1.21))

    def rr(q, z):
        w, d, c = W / 2 + q, D / 2 + q, 0.12
        return [(w - c, -d, z), (w, -d + c, z), (w, d - c, z), (w - c, d, z), (-w + c, d, z), (-w, d - c, z), (-w, -d + c, z), (-w + c, -d, z)]
    o = loft([rr(q, z) for q, z in prof], "Tron", GOLD)
    L._shade(o, 40)
    add(o)
    # Cartel·les i volutes a cada costat
    def ornament():
        plate(smooth_closed([(0, 0.115), (0.075, 0.085), (0.095, 0), (0.06, -0.075), (0, -0.105), (-0.06, -0.075), (-0.095, 0), (-0.075, 0.085)], 2), -0.030, 0.02, GOLD, 0.006)
        turn([(0, 0), (0.058, 0), (0.050, 0.012), (0, 0.020)], "MAT_FnRetableRed" if False else VELVET, (0, -0.028, 0.005), (pi / 2, 0, 0), 16)
        for s in (-1, 1):
            pipe([(s * 0.09, -0.018, -0.05), (s * 0.19, -0.018, -0.065), (s * 0.27, -0.016, 0.0), (s * 0.23, -0.018, 0.06), (s * 0.18, -0.018, 0.035), (s * 0.20, -0.016, 0.005)], 0.013, GOLD, 0.05, 5, 1, 0.007)
    y = D / 2 - 0.045
    for loc, rz in ([((0, -y, 1.02), 0), ((0, y, 1.02), pi)] + [((sx * (W / 2 - 0.045), yy, 1.02), sx * pi / 2) for sx in (-1, 1) for yy in (-0.62, 0.62)]):
        with group(loc, (0, 0, rz)):
            ornament()
    # Monticle de flors: cada una es projecta sobre la molsa
    moss = limb([(0, -0.80, 1.17), (0, 0, 1.20), (0, 0.80, 1.17)], [(0.42, 0.12), (0.46, 0.20), (0.42, 0.12)], "MAT_RvMoss", 16, 4)
    rng = random.Random(4)
    kinds = ("MAT_RvFlowerRed", "MAT_RvFlowerPurple", "MAT_RvFlowerWhite")
    for i in range(9):
        for j in range(5):
            x, y = (j - 2 + rng.uniform(-0.3, 0.3)) * 0.175, (i - 4 + rng.uniform(-0.3, 0.3)) * 0.185
            hit, p, nrm, _ = moss.ray_cast((x, y, 3.0), (0, 0, -1))
            if hit and not (abs(x) < 0.09 and abs(y - 0.18) < 0.09):
                rot = nrm.to_track_quat("Z", "Y").to_euler()
                flower(p.x, p.y, p.z - 0.008, rng.uniform(0.080, 0.105), kinds[(i // 2 + (2 if j == 2 else 0)) % 3], (rot.x, rot.y, rot.z + rng.uniform(0, 6)))
    # Creu arbòria amb sudari
    box((0.13, 0.10, 2.05), (0, 0.18, 2.30), WALNUT, 0.012)
    box((1.16, 0.095, 0.125), (0, 0.18, 2.92), WALNUT, 0.012)
    for x, z, rot in ((0.58, 2.92, pi / 2), (-0.58, 2.92, -pi / 2), (0, 3.32, 0)):
        with group((x, 0.18, z), (0, rot, 0)):
            turn([(0, 0), (0.095, 0), (0.095, 0.03), (0.06, 0.05), (0.04, 0.09), (0, 0.10)], GOLD, (0, 0, -0.012), segs=14)
    with group((0, 0.115, 3.13), (0.08, 0, 0)):
        box((0.26, 0.016, 0.13), (0, 0, 0), "MAT_FnPaperOld", 0.004)

    def shroud(u, v):
        # Tela que passa per damunt del travesser i cau pels dos costats en ziga-zaga
        t = u * 2 - 1
        x = 0.50 * t
        sag = 0.16 * (1 - t * t)
        w = 0.055 + 0.03 * (1 - abs(t))
        return x, 0.10 - 0.025 * (1 - t * t) + 0.018 * sin(v * 9) , 3.00 - sag - w * 2 * (v - 0.2) + 0.006 * sin(u * 25)
    sheet(shroud, 18, 5, 0.008, "MAT_FnLinen", 80)
    for s in (-1, 1):
        def fall(u, v, s=s):
            return s * (0.42 + 0.13 * u + 0.012 * sin(v * 8)), 0.105 - 0.018 * sin(u * 11) - 0.012 * v, 3.00 - (0.62 if s > 0 else 0.50) * v - 0.05 * u * v
        sheet(fall, 6, 6, 0.006, "MAT_FnLinen", 80)
    # Candelers de braços a les cantonades i ciris
    for sx in (-1, 1):
        for sy in (-1, 1):
            cx, cy = sx * (W / 2 - 0.20), sy * (D / 2 - 0.22)
            turn([(0, 1.19), (0.085, 1.19), (0.07, 1.23), (0.03, 1.26), (0.022, 1.36), (0.036, 1.41), (0.020, 1.46), (0.018, 1.62), (0.030, 1.66), (0, 1.68)], GOLD, (cx, cy, 0), segs=9)
            for k in range(4):
                a = tau * (k + 0.5) / 4
                ex, ey = cx + 0.15 * cos(a), cy + 0.15 * sin(a)
                pipe([(cx, cy, 1.62), (cx + 0.08 * cos(a), cy + 0.08 * sin(a), 1.54), (ex, ey, 1.60), (ex, ey, 1.66)], 0.008, GOLD, 0.05, 5, 1)
                turn([(0, 0), (0.014, 0), (0.030, 0.014), (0.012, 0.012), (0, 0.012)], GOLD, (ex, ey, 1.655), segs=7)
                candle(ex, ey, 1.666, (0.20, 0.13, 0.17, 0.09)[(k + sx + sy) % 4], 0.013, k, drips=0, segs=7)
            candle(cx, cy, 1.672, 0.22, 0.014, 7, segs=7)


ASSETS = {
    "RV_Marionettes": (marionettes, "Dues titelles de fils en un penjador", "paret", ["teatre", "infantil", "misteri", "mansió"]),
    "RV_PuppetTheatre": (puppet_theatre, "Teatret de titelles amb dos titelles de guant", "terra", ["teatre", "fira", "infantil"]),
    "RV_CostumeRack": (costume_rack, "Penja-robes de vestuari ple, amb rodes", "terra", ["teatre", "camerino", "botiga"]),
    "RV_DressingTable": (dressing_table, "Tocador de camerino amb mirall de bombetes i perruca", "terra", ["teatre", "camerino", "motel", "mansió"]),
    "RV_ProcessionFloat": (procession_float, "Pas de processó amb creu, flors i candelers", "terra", ["setmana santa", "església", "festa", "monument"]),
    "RV_BrotherhoodBanner": (banner, "Estendard de confraria brodat, amb peu", "terra", ["setmana santa", "església"]),
    "RV_GuideCross": (guide_cross, "Creu de guia de plata, amb peu", "terra", ["setmana santa", "església"]),
    "RV_ProcessionLantern": (procession_lantern, "Fanal processional de vara, amb peu", "terra", ["setmana santa", "església"]),
    "RV_NazarenoHood": (capuchon, "Caputxa de natzarè sobre bust", "sobretaula", ["setmana santa", "església", "misteri"]),
    "RV_ProcessionCrown": (crown, "Corona processional sobre coixí", "sobretaula", ["setmana santa", "església", "tresor"]),
}
