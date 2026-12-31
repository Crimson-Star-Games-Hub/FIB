"""Teatre i cinema (III): llums, càmeres, ràdio, arts, titelles i camerino."""
import random
from math import cos, pi, sin, tau

import furn_lib as F
import mansion_builder_lib as L
from furn_lib import add, ball, bar, book, box, cushion, cyl, group, picture, pipe, ring, sheet, turn
from mathutils import Matrix
from pilot_car import loft
from res_espectacle_lib import (BLACK, BLUE, BRASS, BULB, CHROME, CREAM, FAMILY, GOLD, GREEN, IRON, RED, SHADOW, blend, bulbs, candle, disc, drape,
                                head, hoop, limb, mirror, plate, smooth_closed, twist)

EBONY, WALNUT, STEEL, OAK, PINE = "MAT_RvEbony", "MAT_FnWalnut", "MAT_FnSteel", "MAT_FnOak", "MAT_FnPine"
SKIN, LEATHER = "MAT_FnPolychrome", "MAT_FnLeather"


def _legs(top, spread, z, mat, r=0.018, foot=IRON, n=3, a0=pi / 6, sliders=True):
    """Trípode de fusta de dues barres per pota, amb puntera de ferro."""
    for i in range(n):
        a = tau * i / n + a0
        c, s = cos(a), sin(a)
        px, py = -s, c
        for k in (-1, 1):
            bar((top * c + px * 0.035 * k, top * s + py * 0.035 * k, z), (spread * 0.72 * c + px * 0.018 * k, spread * 0.72 * s + py * 0.018 * k, z * 0.30), r, r * 1.4, mat)
        bar((spread * 0.42 * c, spread * 0.42 * s, z * 0.62), (spread * 0.985 * c, spread * 0.985 * s, 0.045), r * 0.95, r * 1.3, mat)
        limb([(spread * 0.98 * c, spread * 0.98 * s, 0.055), (spread * c, spread * s, 0.004)], [r * 0.8, r * 0.25], foot, 8, 1, (0, 1, 0), 0.2)
        if sliders:
            q = spread * 0.70
            with group((q * c, q * s, z * 0.325), (0, 0, a)):
                box((0.034, 0.075, 0.034), (0, 0, 0), BRASS, 0.005)
                cyl(0.010, 0.03, (0.028, 0, 0), BRASS, (0, pi / 2, 0), 10, 0.003)


def stage_light():
    """Focus de teatre amb llent, viseres i forqueta, sobre trípode amb rodes."""
    turn([(0, 0.28), (0.032, 0.28), (0.036, 0.30), (0.036, 0.36), (0.024, 0.38), (0.024, 1.05), (0.030, 1.06), (0.030, 1.12), (0.016, 1.13), (0.016, 1.52), (0, 1.52)], IRON, segs=16)
    for i in range(3):
        a = tau * i / 3 + 0.5
        pipe([(0.03 * cos(a), 0.03 * sin(a), 0.33), (0.22 * cos(a), 0.22 * sin(a), 0.28), (0.42 * cos(a), 0.42 * sin(a), 0.11)], 0.014, IRON, 0.12, 8)
        F.caster(0.42 * cos(a), 0.42 * sin(a), 0.035, 0.12, a)
    pipe([(0.030, 0, 1.09), (0.075, 0, 1.09)], 0.007, IRON, 0, 6, 1)
    ball(0.016, (0.08, 0, 1.09), "MAT_FnBakelite", segs=10)
    pipe([(-0.185, 0, 1.78), (-0.185, 0, 1.56), (0.185, 0, 1.56), (0.185, 0, 1.78)], 0.012, IRON, 0.05, 8)
    cyl(0.026, 0.05, (0, 0, 1.545), IRON, segs=14)
    with group((0, 0, 1.78), (-0.30, 0, 0)):
        with group((0, 0, 0), (pi / 2, 0, 0)):
            turn([(0, -0.20), (0.07, -0.195), (0.125, -0.16), (0.148, -0.10), (0.150, 0.13), (0.162, 0.135), (0.162, 0.165), (0.136, 0.165), (0.132, 0.12), (0, 0.12)], BLACK, segs=30)
            turn([(0, 0.0), (0.131, 0.0), (0.128, 0.018), (0.085, 0.040), (0, 0.050)], "MAT_FnGlassDirty", (0, 0, 0.122), segs=28)
            for z in (-0.09, -0.05, -0.01):
                ring(0.152, 0.0055, (0, 0, z), BLACK, a=30, b=6)
            cyl(0.045, 0.045, (0, 0, -0.205), BLACK, segs=16, bevel=0.006)
        for k in range(5):
            box((0.026, 0.13, 0.010), (-0.056 + 0.028 * k, 0.03, 0.150), SHADOW, 0.002)
        for s in (-1, 1):
            cyl(0.024, 0.045, (s * 0.170, 0, 0), IRON, (0, pi / 2, 0), 14, 0.004)
            turn([(0, 0), (0.026, 0), (0.026, 0.010), (0, 0.014)], "MAT_FnBakelite", (s * 0.192, 0, 0), (0, s * pi / 2, 0), 12)
        # Viseres: quatre xapes, una doblegada
        box((0.32, 0.012, 0.32), (0, -0.170, 0), BLACK, 0.004) if False else hoop([[(q * cos(a), y, q * sin(a)) for q, y in ((0.140, -0.160), (0.172, -0.160), (0.172, -0.176), (0.140, -0.176))] for a in (tau * i / 28 for i in range(28))], BLACK)
        for k, tilt in enumerate((0.55, 0.25, 0.75, 0.40)):
            with group((0, -0.170, 0), (0, k * pi / 2, 0)):
                with group((0, -0.003, 0.160), (-pi / 2 + tilt + 1.57 * 0 + 0.0, 0, 0)):
                    plate([(-0.105, 0.0), (0.105, 0.0), (0.150, 0.17), (-0.150, 0.17)] if False else [(-0.105, 0.0), (-0.140, 0.16), (0.140, 0.16), (0.105, 0.0)], -0.0025, 0.0025, BLACK, 0.001) if False else plate([(-0.105, 0.0), (0.105, 0.0), (0.140, 0.16), (-0.140, 0.16)], -0.0025, 0.0025, BLACK)
                    for x in (-0.07, 0.07):
                        cyl(0.006, 0.04, (x, 0, 0.0), IRON, (0, pi / 2, 0), 8)
        pipe([(0, 0.215, 0.0), (0, 0.27, -0.02), (0.03, 0.25, -0.20), (0.02, 0.12, -0.36)], 0.0065, "MAT_FnRubber", 0.08, 8)
    pipe([(0.02, 0.010, 1.402), (0.032, 0.035, 1.20), (0.045, 0.030, 0.70), (0.10, 0.12, 0.10), (0.20, 0.34, 0.008), (0.02, 0.46, 0.008), (-0.18, 0.36, 0.008)], 0.0065, "MAT_FnRubber", 0.12, 8, 6)


def music_stand():
    """Faristol de director, de noguera i llautó, amb partitura i batuta."""
    turn([(0, 0), (0.19, 0), (0.20, 0.015), (0.18, 0.035), (0.10, 0.05), (0.05, 0.08), (0.035, 0.14), (0.045, 0.18), (0.030, 0.24), (0.024, 0.50), (0.034, 0.66), (0.028, 0.70), (0.034, 0.72), (0.034, 0.74), (0, 0.74)], WALNUT, segs=26)
    cyl(0.012, 0.42, (0, 0, 0.90), BRASS, segs=12)
    turn([(0, 0), (0.018, 0), (0.020, 0.02), (0, 0.024)], BRASS, (0, 0, 0.738), segs=12)
    with group((0, -0.01, 1.10), (-0.52, 0, 0)):
        lyre = mirror([(0, 0.36), (0.16, 0.355), (0.24, 0.325), (0.262, 0.27), (0.262, 0.05), (0.235, 0.0), (0.12, -0.02), (0, -0.025)])
        plate(lyre, -0.009, 0.009, WALNUT, 0.004)
        box((0.50, 0.055, 0.014), (0, -0.033, 0.012), WALNUT, 0.004)
        box((0.50, 0.008, 0.024), (0, -0.060, 0.022), BRASS, 0.002)
        for s in (-1, 1):
            with group((s * 0.092, -0.016, 0.150), (0, 0, s * 0.10)):
                picture(0.18, 0.245, (0, -0.002, 0), "MAT_RvTex_esp_partitura")
                box((0.182, 0.006, 0.247), (0, 0.0022, 0), "MAT_FnPaper", 0)
        with group((0.05, -0.040, 0.026), (0, 0.06, 0)):
            limb([(-0.15, 0, 0), (0.12, 0, 0)], [0.0028, 0.0014], "MAT_RvIvory", 6, 1)
            limb([(-0.185, 0, 0), (-0.165, 0, 0), (-0.145, 0, 0)], [0.006, 0.009, 0.004], "MAT_FnCork", 8, 2)
    bar((0, 0.02, 1.08), (0, 0.075, 1.20), 0.05, 0.016, BRASS)


def microphone():
    """Micròfon de cinta dels anys quaranta, amb peu de fosa i cable."""
    turn([(0, 0), (0.145, 0), (0.150, 0.010), (0.140, 0.026), (0.070, 0.036), (0.030, 0.055), (0.018, 0.085), (0, 0.085)], IRON, segs=30)
    ring(0.115, 0.004, (0, 0, 0.0295), CHROME, a=30, b=6)
    cyl(0.0125, 0.86, (0, 0, 0.50), CHROME, segs=12)
    turn([(0, 0), (0.018, 0), (0.022, 0.012), (0.022, 0.06), (0.014, 0.075), (0, 0.075)], CHROME, (0, 0, 0.92), segs=16)
    cyl(0.0085, 0.52, (0, 0, 1.24), CHROME, segs=10)
    with group((0, -0.005, 1.60), (-0.16, 0, 0)):
        pipe([(-0.052, 0, 0.0), (-0.052, 0, -0.085), (0.052, 0, -0.085), (0.052, 0, 0.0)], 0.005, CHROME, 0.03, 8)
        cyl(0.012, 0.03, (0, 0, -0.095), CHROME, segs=12, bevel=0.003)
        # Càpsula de costelles
        rings = []
        for z, w, d in ((-0.068, 0.018, 0.014), (-0.060, 0.034, 0.024), (-0.030, 0.043, 0.030), (0.03, 0.045, 0.031), (0.072, 0.038, 0.027), (0.088, 0.020, 0.015)):
            rings.append([(w * abs(cos(a)) ** 0.7 * (1 if cos(a) > 0 else -1), d * abs(sin(a)) ** 0.7 * (1 if sin(a) > 0 else -1), z) for a in (tau * i / 20 for i in range(20))])
        o = loft(rings, "Capsula", "MAT_RvPlasticBlack")
        L._shade(o, 60)
        add(o)
        for x in (-0.030, -0.018, -0.006, 0.006, 0.018, 0.030):
            k = (1 - (x / 0.05) ** 2) ** 0.5
            for s in (-1, 1):
                pipe([(x * 0.9, s * 0.020 * k, -0.062), (x, s * (0.0335 * k ** 0.6), -0.030), (x, s * (0.0345 * k ** 0.6), 0.028), (x * 0.92, s * 0.0305 * k ** 0.6, 0.070), (x * 0.7, s * 0.014, 0.089)], 0.0026, CHROME, 0.02, 6, 2)
        hoop([[(q * 0.0468 * abs(cos(a)) ** 0.7 * (1 if cos(a) > 0 else -1), q * 0.0325 * abs(sin(a)) ** 0.7 * (1 if sin(a) > 0 else -1), dz) for q, dz in ((0.95, -0.009), (1.07, -0.009), (1.07, 0.009), (0.95, 0.009))] for a in (tau * i / 24 for i in range(24))], CHROME)
        for s in (-1, 1):
            cyl(0.009, 0.014, (s * 0.056, 0, 0), CHROME, (0, pi / 2, 0), 12, 0.002)
    pipe([(0, 0.006, 1.52), (0, 0.05, 1.42), (0.018, 0.018, 1.2), (-0.016, 0.02, 0.9), (0.018, 0.02, 0.55), (0.0, 0.05, 0.12), (0.06, 0.18, 0.006), (0.22, 0.20, 0.006), (0.20, 0.36, 0.006), (0.02, 0.34, 0.006)], 0.0042, "MAT_FnRubber", 0.07, 7, 5)


def horn_speaker():
    """Altaveu gran de sala: caixa de fusta amb botzina de cel·les a sobre."""
    W, D, H = 0.86, 0.60, 1.05
    box((W, D, H), (0, 0, H / 2 + 0.06), WALNUT, 0.018)
    for s in (-1, 1):
        for y in (-0.22, 0.22):
            turn([(0, 0), (0.04, 0), (0.03, 0.06), (0, 0.065)], "MAT_FnRubber", (s * 0.34, y, 0), segs=12)
        box((0.012, 0.14, 0.05), (s * (W / 2 + 0.003), 0, 0.88), IRON, 0.004)
        pipe([(s * (W / 2 + 0.004), -0.055, 0.88), (s * (W / 2 + 0.045), -0.05, 0.88), (s * (W / 2 + 0.045), 0.05, 0.88), (s * (W / 2 + 0.004), 0.055, 0.88)], 0.007, IRON, 0.02, 8)
        for z in (0.09, H + 0.03):
            for y in (-1, 1):
                box((0.07, 0.07, 0.065), (s * (W / 2 - 0.028), y * (D / 2 - 0.028), z), BRASS, 0.010, segs=1)
    box((W - 0.10, 0.016, H - 0.14), (0, -D / 2 - 0.004, 0.585), "MAT_FnLacquer", 0.004)
    turn([(0, -0.085), (0.05, -0.080), (0.075, -0.055), (0.095, -0.075), (0.245, 0.0), (0.262, 0.012), (0.285, 0.004), (0.300, 0.006), (0.300, 0.020), (0, 0.020)][:-1] + [(0.300, -0.0), (0, -0.002)][:0], "MAT_RvPlasticBlack", (0, -D / 2 - 0.030, 0.50), (pi / 2, 0, 0), 32) if False else None
    # Con: vora de tela, membrana i casquet
    turn([(0.0, 0.0), (0.30, 0.0), (0.30, 0.022), (0.272, 0.026), (0.262, 0.036), (0.246, 0.026), (0.085, 0.005), (0.060, 0.030), (0, 0.045)], "MAT_RvPlasticBlack", (0, -D / 2 - 0.008, 0.52), (pi / 2, 0, 0), 32, 50)
    ring(0.290, 0.010, (0, -D / 2 - 0.032, 0.52), CHROME, (pi / 2, 0, 0), 32, 6)
    for i in range(6):
        a = tau * i / 6
        ball(0.008, (0.292 * cos(a), -D / 2 - 0.042, 0.52 + 0.292 * sin(a)), IRON, segs=6)
    for x in (-0.23, 0.0, 0.23):
        plate(smooth_closed([(-0.085, -0.035), (0.085, -0.035), (0.095, 0), (0.085, 0.035), (-0.085, 0.035), (-0.095, 0)], 2), -D / 2 - 0.016, -D / 2 - 0.006, SHADOW, 0.002, (x, 0, 0.955))
    # Botzina multicel·lular 4 x 2
    z0 = H + 0.07
    box((0.24, 0.30, 0.05), (0, 0.06, z0 + 0.018), IRON, 0.008)
    cyl(0.095, 0.17, (0, 0.24, z0 + 0.19), IRON, (pi / 2, 0, 0), 24, 0.014)
    bar((0, 0.20, z0 + 0.03), (0, 0.20, z0 + 0.16), 0.06, 0.05, IRON)
    bar((0, -0.10, z0 + 0.03), (0, -0.10, z0 + 0.10), 0.06, 0.02, IRON)
    for i in range(4):
        for j in range(2):
            u, v = i - 1.5, j - 0.5
            rows = []
            for t in (0.0, 0.25, 0.5, 0.75, 0.93, 1.0):
                w = 0.016 + 0.072 * t ** 1.6
                h = 0.022 + 0.070 * t ** 1.6
                cx, cz = u * (0.030 + 0.150 * t), v * (0.04 + 0.148 * t)
                y = 0.17 - 0.47 * t + 0.030 * abs(u) ** 2 * t
                rows.append([(cx + sx * w, y, z0 + 0.19 + cz + sz * h) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
            inner = [[(x + (sum(q[0] for q in r) / 4 - x) * 0.08, y, z + (sum(q[2] for q in r) / 4 - z) * 0.08) for x, y, z in r] for r in reversed(rows[2:])]
            o = loft(rows + inner, "Cella", "MAT_FnBlack")
            L._shade(o, 40)
            add(o)


def console_radio():
    """Ràdio gran de moble, d'arc, amb dial il·luminat, tela i portes de discos."""
    W, D = 0.74, 0.40
    out = mirror([(0.37 * sin(pi * i / 18), 0.80 + 0.30 * cos(pi * i / 18)) for i in range(10)] + [(0.37, 0.08), (0, 0.08)])
    plate(out, -D / 2, D / 2 - 0.02, WALNUT, 0.012)
    plate([(x * 0.94, 0.08 + (z - 0.08) * 0.96 + 0.012) for x, z in out], D / 2 - 0.022, D / 2, "MAT_FnCard", 0.0)
    box((W + 0.05, D + 0.04, 0.07), (0, 0, 0.065), "MAT_FnLacquer", 0.010)
    for s in (-1, 1):
        for y in (-0.14, 0.14):
            cyl(0.026, 0.035, (s * 0.31, y, 0.0175), "MAT_FnLacquer", segs=14)
        for k in range(3):
            pipe([(s * (0.345 - 0.022 * k), -D / 2 - 0.004, 0.13), (s * (0.345 - 0.022 * k), -D / 2 - 0.004, 0.79), (s * (0.315 - 0.020 * k), -D / 2 - 0.004, 0.925 - 0.012 * k)], 0.0055, GOLD, 0.05, 6)
    grille = mirror([(0, 0.555), (0.255, 0.555), (0.262, 0.545), (0.262, 0.17), (0.25, 0.155), (0, 0.155)])
    plate(grille, -D / 2 - 0.006, -D / 2 + 0.004, "MAT_FnDrape", 0.002)
    for x in (-0.17, -0.10, -0.035, 0.035, 0.10, 0.17):
        k = abs(x)
        pipe([(x * 1.2, -D / 2 - 0.014, 0.15), (x * 1.2, -D / 2 - 0.014, 0.36), (x * 0.45, -D / 2 - 0.014, 0.50), (x * 0.45, -D / 2 - 0.014, 0.57)], 0.011, WALNUT, 0.09, 8, 4)
    box((0.57, 0.022, 0.022), (0, -D / 2 - 0.008, 0.565), WALNUT, 0.005)
    box((0.57, 0.022, 0.022), (0, -D / 2 - 0.008, 0.145), WALNUT, 0.005)
    # Dial, ull i botons
    plate(smooth_closed([(-0.205, 0.80), (-0.205, 0.94), (-0.15, 0.985), (0.15, 0.985), (0.205, 0.94), (0.205, 0.80), (0.15, 0.772), (-0.15, 0.772)], 3), -D / 2 - 0.012, -D / 2 + 0.004, GOLD, 0.004)
    picture(0.330, 0.165, (0, -D / 2 - 0.0138, 0.878), "MAT_RvTexGlow_esp_dial")
    for x, r in ((-0.225, 0.024), (-0.085, 0.020), (0.085, 0.020), (0.225, 0.024)):
        turn([(0, 0), (r * 1.25, 0), (r * 1.2, 0.004), (r, 0.006), (r * 0.94, 0.026), (r * 0.7, 0.030), (0, 0.028)], "MAT_FnBakelite", (x, -D / 2 - 0.002, 0.675), (pi / 2, 0, 0), 18)
        box((0.003, 0.004, r * 0.8), (x, -D / 2 - 0.0315, 0.675 + r * 0.35), "MAT_RvIvory", 0)
    pipe([(0.20, D / 2, 0.20), (0.22, D / 2 + 0.05, 0.05), (0.32, D / 2 + 0.09, 0.006), (0.46, D / 2 + 0.02, 0.006)], 0.004, "MAT_FnRubber", 0.04, 6)


def film_camera():
    """Càmera de cinema antiga de manovella, amb dos magatzems rodons, sobre trípode de fusta."""
    _legs(0.055, 0.50, 1.12, OAK, a0=pi / 2)
    turn([(0, 1.08), (0.075, 1.08), (0.085, 1.10), (0.085, 1.13), (0.05, 1.15), (0.05, 1.17), (0, 1.17)], BRASS, segs=22)
    with group((0, 0, 1.17), (0, 0, 0.12)):
        box((0.16, 0.24, 0.022), (0, 0, 0.010), IRON, 0.005)
        pipe([(0.02, 0.10, 0.01), (0.04, 0.30, -0.06), (0.04, 0.42, -0.12)], 0.009, IRON, 0.08, 8)
        limb([(0.04, 0.40, -0.11), (0.04, 0.47, -0.142), (0.04, 0.53, -0.170)], [0.012, 0.016, 0.013], EBONY, 10, 2, (1, 0, 0))
        box((0.17, 0.32, 0.25), (0, 0, 0.147), "MAT_RvLeatherBlack", 0.010)
        for y in (-0.150, 0.150):
            for z in (0.032, 0.262):
                box((0.178, 0.028, 0.028), (0, y, z), BRASS, 0.004, segs=1)
        # Magatzems
        for y, z in ((-0.075, 0.375), (0.115, 0.365)):
            cyl(0.108, 0.060, (0, y, z), "MAT_RvLeatherBlack", (0, pi / 2, 0), 32, 0.006)
            for s in (-1, 1):
                ring(0.098, 0.004, (s * 0.030, y, z), BRASS, (0, pi / 2, 0), 30, 6)
                turn([(0, 0), (0.026, 0), (0.022, 0.010), (0.010, 0.014), (0, 0.014)], BRASS, (s * 0.029, y, z), (0, s * pi / 2, 0), 16)
        # Objectiu amb parasol, visor lateral i manovella
        with group((0, -0.160, 0.155), (pi / 2, 0, 0)):
            turn([(0, 0), (0.058, 0), (0.058, 0.010), (0.040, 0.014), (0.038, 0.050), (0.045, 0.054), (0.045, 0.072), (0.036, 0.076), (0.036, 0.095), (0.030, 0.095), (0.028, 0.07), (0, 0.07)], BRASS, segs=26)
            turn([(0, 0), (0.028, 0), (0.018, 0.006), (0, 0.008)], "MAT_FnGlassWater", (0, 0, 0.071), segs=20)
        rows = [[(sx * w, y, 0.155 + sz * h) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for y, w, h in ((-0.235, 0.046, 0.046), (-0.34, 0.095, 0.078), (-0.34, 0.090, 0.073), (-0.24, 0.041, 0.041))]
        o = loft(rows, "Parasol", BLACK)
        L._shade(o, 30)
        add(o)
        for s in (-1, 1):
            bar((s * 0.052, -0.155, 0.075), (s * 0.052, -0.33, 0.082), 0.008, 0.008, BRASS)
        box((0.045, 0.20, 0.050), (-0.112, 0.0, 0.215), BLACK, 0.008)
        cyl(0.020, 0.04, (-0.112, 0.115, 0.215), BRASS, (pi / 2, 0, 0), 16, 0.003)
        cyl(0.018, 0.02, (-0.112, -0.108, 0.215), BRASS, (pi / 2, 0, 0), 16, 0.003)
        cyl(0.016, 0.03, (0.098, 0.05, 0.13), BRASS, (0, pi / 2, 0), 14, 0.003)
        bar((0.112, 0.05, 0.13), (0.112, 0.105, 0.065), 0.016, 0.008, BRASS)
        limb([(0.118, 0.105, 0.065), (0.150, 0.105, 0.065), (0.172, 0.105, 0.065)], [0.009, 0.013, 0.010], WALNUT, 10, 2)
        for k in range(2):
            disc(0.022, 0, 0, "MAT_FnPaper", t=0.003, segs=18)
            F.P[-1].location, F.P[-1].rotation_euler = (0.0862, -0.085 + 0.06 * k, 0.205), (0, pi / 2, 0)
            ring(0.023, 0.003, (0.087, -0.085 + 0.06 * k, 0.205), BRASS, (0, pi / 2, 0), 18, 5)
        pipe([(0, -0.075, 0.483), (0, -0.05, 0.525), (0, 0.09, 0.520), (0, 0.115, 0.473)], 0.009, LEATHER, 0.04, 8)


def bellows_camera():
    """Càmera de fotos de manxa d'estudi, amb el drap negre tirat enrere."""
    _legs(0.06, 0.50, 1.10, "MAT_RvMahogany", a0=pi / 2)
    box((0.17, 0.17, 0.035), (0, 0, 1.115), "MAT_RvMahogany", 0.006)
    with group((0, 0.0, 1.135)):
        for s in (-1, 1):
            box((0.024, 0.52, 0.026), (s * 0.085, -0.04, 0.012), "MAT_RvMahogany", 0.004)
            box((0.006, 0.50, 0.008), (s * 0.085, -0.04, 0.027), BRASS, 0.001)
        box((0.19, 0.04, 0.020), (0, 0.10, 0.012), "MAT_RvMahogany", 0.003)
        box((0.19, 0.04, 0.020), (0, -0.22, 0.012), "MAT_RvMahogany", 0.003)
        # Manxa quadrada
        rows = []
        for i in range(25):
            t = i / 24
            w = 0.135 - 0.048 * t + (0.0 if i % 2 else -0.013)
            y = 0.135 - 0.31 * t
            c = w * 0.75
            rows.append([(x, y, 0.165 + z) for x, z in ((c, -w), (w, -c), (w, c), (c, w), (-c, w), (-w, c), (-w, -c), (-c, -w))])
        o = loft(rows, "Manxa", "MAT_FnFeltRed")
        L._shade(o, 20)
        add(o)
        # Marc del darrere i vidre esmerilat
        plate([(-0.165, 0), (0.165, 0), (0.165, 0.33), (-0.165, 0.33)], 0.130, 0.165, "MAT_RvMahogany", 0.005, (0, 0, 0.004))
        box((0.25, 0.006, 0.25), (0, 0.166, 0.168), "MAT_FnGlassDirty", 0)
        for s in (-1, 1):
            box((0.02, 0.012, 0.28), (s * 0.135, 0.168, 0.168), "MAT_RvMahogany", 0.003)
            box((0.012, 0.02, 0.34), (s * 0.170, 0.148, 0.17), BRASS, 0.002)
            plate([(-0.02, 0), (0.02, 0), (0.012, 0.20), (-0.012, 0.20)], -0.002, 0.002, BRASS, 0, (s * 0.112, -0.188, 0.03), (0, 0, pi / 2))
            turn([(0, 0), (0.013, 0), (0.013, 0.008), (0, 0.010)], BRASS, (s * 0.116, -0.188, 0.165), (0, s * pi / 2, 0), 12)
        plate([(-0.105, 0), (0.105, 0), (0.105, 0.23), (0.09, 0.25), (-0.09, 0.25), (-0.105, 0.23)], -0.200, -0.172, "MAT_RvMahogany", 0.005, (0, 0, 0.042))
        with group((0, -0.200, 0.168), (pi / 2, 0, 0)):
            turn([(0, 0), (0.066, 0), (0.066, 0.006), (0.046, 0.010), (0.044, 0.05), (0.050, 0.054), (0.050, 0.064), (0.042, 0.066), (0.042, 0.092), (0.050, 0.098), (0.050, 0.104), (0.036, 0.104), (0.034, 0.08), (0, 0.08)], BRASS, segs=28)
            turn([(0, 0), (0.034, 0), (0.022, 0.008), (0, 0.011)], "MAT_FnGlassWater", (0, 0, 0.081), segs=20)
            for a in (0.6, 2.2):
                turn([(0, 0), (0.006, 0), (0.007, 0.008), (0, 0.010)], BRASS, (0.046 * cos(a), 0.046 * sin(a), 0.03), (pi / 2, 0, a + pi / 2), 8)
        pipe([(0.045, -0.235, 0.150), (0.10, -0.24, 0.10), (0.16, -0.20, -0.10), (0.15, -0.16, -0.30)], 0.004, "MAT_FnRubber", 0.08, 7)
        limb([(0.15, -0.16, -0.30), (0.15, -0.16, -0.335), (0.15, -0.16, -0.370)], [0.010, 0.021, 0.012], "MAT_FnRubber", 10, 3, (0, 1, 0))

    def cloth(u, v):
        x = (u - 0.5) * 2
        s = v * 0.80
        fold = 0.018 * sin(x * 9 + 0.6) * (0.3 + v)
        if s < 0.20:
            y, z = 0.02 + s, 1.482 - 0.004 * abs(x)
        else:
            y, z = 0.198 + 0.05 * sin(min(1, (s - 0.20) * 4) * pi / 2) + fold, 1.482 - (s - 0.20) * 1.02
        w = 0.182 + 0.03 * v
        ax = min(abs(x) * 1.75, 1.0)
        drop = max(0, abs(x) * 1.75 - 1.0) * 0.26
        return (1 if x > 0 else -1) * (w * ax + 0.035 * drop / 0.2), y, z - drop + (fold * 0.3 if drop else 0) - 0.03 * v * abs(x)
    sheet(cloth, 28, 18, 0.006, "MAT_RvVelvetBlack", 80)


def easel():
    """Cavallet de pintor amb una marina a mig fer, paleta i pinzells."""
    for s in (-1, 1):
        bar((s * 0.33, -0.10, 0.0), (s * 0.055, 0.06, 1.72), 0.040, 0.022, "MAT_RvBirch")
    bar((0, 0.62, 0.0), (0, 0.075, 1.60), 0.040, 0.022, "MAT_RvBirch")
    bar((0, -0.030, 0.42), (0, 0.075, 1.92), 0.034, 0.022, "MAT_RvBirch")
    bar((-0.255, -0.052, 0.46), (0.255, -0.052, 0.46), 0.045, 0.022, "MAT_RvBirch")
    cyl(0.010, 0.16, (0, 0.06, 1.62), BRASS, (0, pi / 2, 0), 10)
    pipe([(0, -0.03, 0.47), (0, 0.20, 0.40), (0, 0.47, 0.44)], 0.003, "MAT_FnIron", 0.05, 5)
    tilt = -0.093 + 0.0
    with group((0, -0.075, 0.70), (-0.070, 0, 0)):
        box((0.62, 0.075, 0.022), (0, -0.012, 0.0), "MAT_RvBirch", 0.004)
        box((0.62, 0.010, 0.022), (0, -0.046, 0.016), "MAT_RvBirch", 0.002)
        # Bastidor amb tela clavada
        w, h = 0.80, 0.64
        with group((0, 0.004, 0.014 + h / 2)):
            for s in (-1, 1):
                box((0.045, 0.020, h - 0.004), (s * (w / 2 - 0.0225), 0.002, 0), PINE, 0.002)
                box((w - 0.094, 0.020, 0.045), (0, 0.002, s * (h / 2 - 0.0245)), PINE, 0.002)
            box((0.035, 0.016, h - 0.09), (0, 0.002, 0), PINE, 0.002)
            box((w, 0.005, h), (0, -0.0115, 0), "MAT_FnLinen", 0.001)
            picture(w - 0.004, h - 0.004, (0, -0.0152, 0), "MAT_RvTexCloth_esp_marina")
        box((0.07, 0.055, 0.030), (0, 0.010, h + 0.030), "MAT_RvBirch", 0.004)
        for i, (x, a) in enumerate(((-0.22, 0.25), (-0.18, -0.12), (0.2, 0.1))):
            with group((x, -0.031, 0.0165), (0, 0, a * 0.12)):
                limb([(-0.13, 0, 0.004), (-0.02, 0, 0.004), (0.05, 0, 0.0045)], [0.0018, 0.0032, 0.0034], (RED, "MAT_FnOak", BLACK)[i], 7, 2)
                cyl(0.0040, 0.025, (0.062, 0, 0.0045), CHROME, (0, pi / 2, 0), 8)
                limb([(0.073, 0, 0.0045), (0.085, 0, 0.0045), (0.100, 0, 0.0045)], [0.0038, 0.0048, 0.001], "MAT_FnHairCarved", 7, 2)
    # Paleta penjada d'un clau de la pota dreta
    cyl(0.004, 0.07, (0.258, -0.068, 0.635), IRON, (pi / 2, 0, 0), 8)
    with group((0.225, -0.083, 0.585), (-0.03, 0.25, 0.0)):
        pal = smooth_closed([(-0.02, 0.0), (0.05, 0.02), (0.12, -0.04), (0.125, -0.16), (0.06, -0.25), (-0.04, -0.27), (-0.12, -0.22), (-0.13, -0.12), (-0.07, -0.08), (-0.075, -0.03)], 4)
        plate(pal, -0.004, 0.004, WALNUT, 0.0015, (0, 0, 0.05))
        disc(0.015, -0.0045, 0.018, SHADOW, 0.035, 0.0025, 14)
        for i, m in enumerate((RED, "MAT_RvFlowerYellow", BLUE, "MAT_FnGesso", BLUE, RED)):
            a = -0.7 + 0.62 * i
            limb([(0.015 + 0.075 * cos(-a) - 0.01, -0.003, -0.075 + 0.095 * sin(-a)), (0.015 + 0.075 * cos(-a) + 0.008, -0.012, -0.070 + 0.095 * sin(-a))], [0.014, 0.007], m, 8, 2)


def sculpture():
    """Bust de fang a mig modelar sobre un cavallet giratori, amb l'armadura encara a la vista."""
    for i in range(4):
        a = tau * (i + 0.5) / 4
        bar((0.30 * cos(a), 0.30 * sin(a), 0.0), (0.15 * cos(a), 0.15 * sin(a), 0.92), 0.050, 0.050, PINE)
    for k in range(4):
        a, b = tau * (k + 0.5) / 4, tau * (k + 1.5) / 4
        q = 0.255
        bar((q * cos(a), q * sin(a), 0.27), (q * cos(b), q * sin(b), 0.27), 0.045, 0.022, PINE)
    box((0.36, 0.36, 0.022), (0, 0, 0.292), PINE, 0.004)
    box((0.34, 0.34, 0.035), (0, 0, 0.930), PINE, 0.005)
    cyl(0.11, 0.022, (0, 0, 0.957), IRON, segs=24)
    with group((0, 0, 0.968), (0, 0, 0.25)):
        box((0.40, 0.40, 0.032), (0, 0, 0.016), PINE, 0.006)
        clay = "MAT_FnTerracotta"

        def bust():
            limb([(0, 0.02, 0.06), (0, 0.02, 0.16), (0, 0.015, 0.25)], [(0.145, 0.10), (0.155, 0.095), (0.075, 0.07)], clay, 16, 4, (0, 1, 0))
            for s, k in ((-1, 0.6), (1, 1.0)):
                limb([(0, 0.02, 0.17), (s * 0.12, 0.02, 0.175), (s * (0.12 + 0.075 * k), 0.015, 0.12)], [0.07, 0.068, 0.05 * k + 0.015], clay, 12, 3)
            rng = random.Random(5)
            for _ in range(14):
                a = rng.uniform(0, tau)
                ball(rng.uniform(0.018, 0.034), (0.15 * cos(a) * 1.0, 0.02 + 0.095 * sin(a), rng.uniform(0.05, 0.13)), clay, (1.2, 1, 0.8), 8)
        blend(bust, clay, 0.011, 2200, 2)
        with group((0, 0.0, 0.285), (0.05, -0.08, -0.10), 0.27):
            head(clay, 0.75, 0.5, 0.7, 0.8, lips=clay, brows=clay, iris=clay, smile=0.0, tris=2600)
            for o in F.P:
                if o.data.materials and o.data.materials[0].name == "MAT_FnPorcelain":
                    L._assign(o, clay)

            def hair():
                rng = random.Random(3)
                for i in range(22):
                    a = 0.1 + rng.uniform(0, 1) * (pi - 0.2)
                    z = rng.uniform(0.35, 1.02)
                    k = (1 - ((z - 0.55) / 0.52) ** 2) ** 0.5
                    x, y = 0.42 * k * cos(a), 0.02 + 0.46 * k * sin(a)
                    limb([(x, y, z), (x * 1.08 + 0.04, y * 1.05, z - 0.10), (x * 1.02, y * 1.0, z - 0.20)], [0.05, 0.062, 0.03], clay, 7, 2)
                for s in (-1, 1):
                    limb([(0.0, -0.30, 0.96), (s * 0.20, -0.32, 0.88), (s * 0.37, -0.14, 0.70), (s * 0.40, 0.0, 0.46)], [0.05, 0.065, 0.06, 0.04], clay, 9, 3)
            blend(hair, clay, 0.028, 1500, 2)
        # Filferro que surt de l'espatlla inacabada
        pipe([(-0.15, 0.02, 0.15), (-0.225, 0.0, 0.165), (-0.245, -0.03, 0.10), (-0.22, -0.05, 0.06)], 0.0045, IRON, 0.02, 7)
        pipe([(-0.15, 0.03, 0.13), (-0.21, 0.02, 0.15), (-0.235, -0.01, 0.12), (-0.205, -0.03, 0.05)], 0.0035, IRON, 0.02, 6)
        cushion((0.09, 0.07, 0.05), (0.145, -0.14, 0.055), clay, 0.1, r=0.02, wrinkle=0.006, n=5, seed=2)
        with group((-0.13, -0.165, 0.037), (0, 0, 0.5)):
            limb([(-0.07, 0, 0), (0.0, 0, 0), (0.06, 0, 0)], [0.004, 0.0055, 0.0045], "MAT_RvBirch", 8, 2)
            pipe([(0.06, 0, 0), (0.085, 0.010, 0), (0.098, 0, 0), (0.085, -0.010, 0), (0.06, 0, 0)], 0.0013, IRON, 0.008, 5)
    # Drap humit i galleda a la lleixa
    turn([(0, 0.0), (0.085, 0.0), (0.105, 0.15), (0.110, 0.152), (0.106, 0.156), (0.100, 0.15), (0.082, 0.008), (0, 0.008)], "MAT_FnZinc", (0.03, 0.02, 0.303), segs=20)
    cyl(0.0995, 0.004, (0.03, 0.02, 0.425), "MAT_FnTerracotta", segs=18)

    def rag(u, v):
        return -0.15 + 0.13 * u + 0.01 * sin(v * 9), -0.185 - 0.006 - 0.012 * sin(u * 11 + v * 2) * v + (0.03 if v < 0.12 else 0), 0.952 - 0.27 * max(0, v - 0.1) - 0.03 * u * v
    sheet(rag, 12, 8, 0.004, "MAT_FnLinen", 80)


ASSETS = {
    "RV_StageSpotlight": (stage_light, "Focus de teatre amb viseres sobre trípode de rodes", "terra", ["teatre", "cinema", "platja"]),
    "RV_MusicStand": (music_stand, "Faristol de director amb partitura i batuta", "terra", ["música", "teatre", "església", "mansió"]),
    "RV_RibbonMicrophone": (microphone, "Micròfon antic de peu", "terra", ["música", "teatre", "bar", "ràdio"]),
    "RV_HornSpeaker": (horn_speaker, "Altaveu gran de sala amb botzina de cel·les", "terra", ["cinema", "teatre", "música"]),
    "RV_ConsoleRadio": (console_radio, "Ràdio gran de moble amb dial il·luminat", "terra", ["casa", "bar", "mansió", "ràdio"]),
    "RV_CineCamera": (film_camera, "Càmera de cinema de manovella sobre trípode", "terra", ["cinema", "teatre", "mansió"]),
    "RV_BellowsCamera": (bellows_camera, "Càmera de fotos de manxa amb drap negre", "terra", ["fotografia", "mansió", "casa"]),
    "RV_PainterEasel": (easel, "Cavallet de pintor amb una marina, paleta i pinzells", "terra", ["art", "casa", "mansió"]),
    "RV_ClayBust": (sculpture, "Bust de fang a mig modelar sobre cavallet giratori", "terra", ["art", "mansió", "taller"]),
}
