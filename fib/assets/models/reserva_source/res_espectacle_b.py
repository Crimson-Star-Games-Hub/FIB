"""Teatre i cinema (II): pianos, butaques, projector, càmeres i escenari."""
import random
from math import cos, pi, sin, tau

import furn_lib as F
import mansion_builder_lib as L
from furn_lib import add, ball, bar, book, box, cushion, cyl, group, picture, pipe, ring, sheet, turn
from pilot_car import loft
from res_espectacle_lib import (BLACK, BLUE, BRASS, BULB, CHROME, CREAM, FAMILY, GOLD, GREEN, IRON, RED, SHADOW, blend, bulbs, candle, disc, drape,
                                head, hoop, limb, mirror, plate, smooth_closed, twist)

EBONY, WALNUT, IVORY, STEEL = "MAT_RvEbony", "MAT_FnWalnut", "MAT_RvIvory", "MAT_FnSteel"
FELT, OAK, PINE, VELVET = "MAT_FnFeltRed", "MAT_FnOak", "MAT_FnPine", "MAT_FnVelvetRed"


def _keys(x0, x1, y0, y1, z, seed=None, missing=0.0):
    """Teclat de piano: blanques, negres i, si cal, forats i tecles enfonsades."""
    rng = random.Random(seed)
    n = round((x1 - x0) / 0.0236)
    w = (x1 - x0) / n
    if missing:
        box((x1 - x0 - 0.010, y1 - y0 - 0.01, 0.006), ((x0 + x1) / 2, (y0 + y1) / 2, z - 0.016), PINE, 0)
    for i in range(n):
        x = x0 + w * (i + 0.5)
        r = rng.random()
        if missing and r < missing:
            continue
        dz = -0.007 if missing and r < missing * 1.7 else 0.0
        with group((x, y1, z), (0.0, 0, 0)):
            box((w - 0.0010, y1 - y0, 0.018), (0, -(y1 - y0) / 2, -0.009 + dz), IVORY, 0.0015, segs=1)
    for i in range(n - 1):
        if (i + 5) % 7 in (2, 6) or (missing and rng.random() < missing):
            continue
        box((0.0105, (y1 - y0) * 0.62, 0.014), (x0 + w * (i + 1), y1 - (y1 - y0) * 0.31, z + 0.004), EBONY, 0.002, segs=1)


def upright_piano(broken=False):
    """Piano vertical amb candelers, columnes tornejades i partitura; la versió vella té el moble obert."""
    def make():
        body = "MAT_FnWalnut" if broken else EBONY
        W, D, H = 1.46, 0.60, 1.26
        yb = 0.30
        for s in (-1, 1):
            # Costat retallat amb braç corbat
            plate(smooth_side(), -0.022, 0.022, body, 0.006, (s * (W / 2 - 0.022), 0, 0), (0, 0, pi / 2))
            turn([(0, 0.0), (0.045, 0.0), (0.045, 0.05), (0.028, 0.07), (0.036, 0.13), (0.046, 0.25), (0.036, 0.40), (0.026, 0.49), (0.042, 0.52), (0.042, 0.57), (0, 0.57)], body, (s * (W / 2 - 0.055), -0.265, 0.075), segs=18)
            box((0.09, 0.36, 0.06), (s * (W / 2 - 0.055), -0.17, 0.052), body, 0.010)
            for y in (-0.31, 0.24):
                cyl(0.022, 0.02, (s * (W / 2 - 0.055), y, 0.022), BRASS, (0, pi / 2, 0), 14)
        box((W - 0.058, 0.03, H - 0.10), (0, yb - 0.02, 0.62), "MAT_FnPine", 0.004)
        for i in range(5):
            box((0.075, 0.05, H - 0.16), (-0.6 + 0.3 * i, yb + 0.012, 0.63), "MAT_FnPine", 0.006)
        box((W - 0.05, 0.36, 0.05), (0, 0.10, 0.10), body, 0.006)
        # Llit del teclat, tapa enrere i faristol
        box((W - 0.046, 0.36, 0.045), (0, -0.16, 0.668), body, 0.006)
        box((W - 0.046, 0.024, 0.075), (0, -0.335, 0.690), body, 0.006)
        for s in (-1, 1):
            box((0.075, 0.24, 0.05), (s * (W / 2 - 0.082), -0.20, 0.715), body, 0.008)
        _keys(-W / 2 + 0.122, W / 2 - 0.122, -0.318, -0.165, 0.728, 5 if broken else None, 0.14 if broken else 0.0)
        box((W - 0.25, 0.012, 0.010), (0, -0.160, 0.733), FELT, 0)
        with group((0, -0.120, 0.745), (-0.30 if not broken else -0.12, 0.0 if not broken else 0.035, 0)):
            box((W - 0.054, 0.020, 0.20), (0, 0, 0.105), body, 0.006)
            box((W - 0.054, 0.055, 0.020), (0, -0.022, 0.208), body, 0.006)
            box((0.24, 0.002, 0.030), (0, -0.0108, 0.10), GOLD, 0)
        # Panell inferior amb motllura i pedals
        if not broken:
            box((W - 0.06, 0.022, 0.52), (0, -0.045, 0.385), body, 0.004)
            for x, w in ((-0.36, 0.52), (0.36, 0.52)):
                box((w, 0.012, 0.36), (x, -0.060, 0.40), body, 0.005)
                box((w - 0.07, 0.012, 0.29), (x, -0.0645, 0.40), "MAT_FnBurl", 0.005)
        for x in (-0.10, 0.10) if not broken else (-0.10,):
            limb([(x, -0.03, 0.085), (x, -0.11, 0.090), (x, -0.155, 0.080), (x, -0.185, 0.078)], [(0.013, 0.006), (0.013, 0.006), (0.024, 0.006), (0.020, 0.005)], BRASS, 10, 3)
        box((W - 0.06, 0.03, 0.10), (0, -0.045, 0.080 if not broken else 0.0802), body, 0.006)
        # Tapa superior
        if broken:
            with group((0, yb + 0.01, 1.238), (-1.25, 0, 0.0)):
                box((W + 0.03, 0.40, 0.026), (0, -0.20, 0.013), body, 0.008)
        else:
            box((W + 0.03, 0.42, 0.028), (0, 0.095, H + 0.012), body, 0.010)
            box((W - 0.01, 0.38, 0.022), (0, 0.095, H - 0.012), body, 0.006)
        box((W - 0.05, 0.05, 0.075), (0, yb - 0.022, 1.196), body, 0.005)
        front = -0.055
        if not broken:
            box((W - 0.06, 0.024, 0.44), (0, front, 1.02), body, 0.004)
            for x, w in ((-0.46, 0.40), (0, 0.44), (0.46, 0.40)):
                plate(smooth_closed([(x - w / 2, 0.86), (x - w / 2, 1.14), (x - w * 0.36, 1.19), (x + w * 0.36, 1.19), (x + w / 2, 1.14), (x + w / 2, 0.86), (x + w * 0.36, 0.835), (x - w * 0.36, 0.835)], 2), front - 0.019, front - 0.008, "MAT_FnBurl", 0.003)
            with group((0, front - 0.030, 0.965), (-0.16, 0, 0)):
                box((0.52, 0.010, 0.24), (0, 0, 0.12), body, 0.004)
                box((0.54, 0.040, 0.012), (0, -0.018, 0.0), body, 0.004)
                for s in (-1, 1):
                    with group((s * 0.095, -0.010, 0.126), (0, 0, s * 0.05)):
                        picture(0.175, 0.235, (0, -0.0005, 0), "MAT_RvTex_esp_partitura")
                        box((0.177, 0.002, 0.237), (0, 0.0015, 0), "MAT_FnPaper", 0)
            for s in (-1, 1):
                pipe([(s * 0.56, front - 0.010, 0.94), (s * 0.56, front - 0.09, 0.90), (s * 0.60, front - 0.16, 0.95), (s * 0.60, front - 0.16, 1.00)], 0.006, BRASS, 0.05, 8)
                turn([(0, 0), (0.030, 0), (0.028, 0.02), (0.012, 0.03), (0, 0.03)], BRASS, (s * 0.56, front - 0.012, 0.94), (pi / 2, 0, 0), 16)
                turn([(0, 0), (0.012, 0.0), (0.036, 0.012), (0.034, 0.016), (0.014, 0.010), (0.013, 0.03), (0, 0.03)], BRASS, (s * 0.60, front - 0.16, 0.995), segs=16)
                candle(s * 0.60, front - 0.16, 1.022, 0.09 if s < 0 else 0.05, 0.010, s + 3)
        else:
            _harp(W, front)
    return make


def smooth_side():
    """Perfil del costat: fons recte, braç arrodonit i peu."""
    return [(0.285, 0.03), (0.285, 1.235), (-0.045, 1.235), (-0.070, 1.20), (-0.075, 0.98), (-0.095, 0.90), (-0.16, 0.845), (-0.26, 0.83), (-0.325, 0.80), (-0.345, 0.745), (-0.335, 0.67), (-0.29, 0.635), (-0.12, 0.62), (-0.070, 0.56), (-0.065, 0.12), (-0.10, 0.075), (-0.10, 0.03)]


def _harp(W, front):
    """Interior a la vista: marc de ferro daurat, cordes, martellets i filtre arnat."""
    rng = random.Random(11)
    y = 0.22
    plate([(-0.66, 0.17), (0.66, 0.17), (0.66, 0.30), (0.10, 0.34), (-0.50, 0.62), (-0.60, 0.62), (-0.60, 1.05), (0.66, 1.05), (0.66, 1.20), (-0.66, 1.20)], y - 0.012, y + 0.03, GOLD, 0.004)
    for x in (-0.20, 0.22, 0.64):
        box((0.030, 0.036, 0.90), (x, y - 0.012, 0.68), GOLD, 0.006)
    for i in range(44):
        x = -0.575 + 0.027 * i
        if any(abs(x - q) < 0.022 for q in (-0.20, 0.22, 0.64)):
            continue
        z0 = 0.63 - max(0, x + 0.5) * 0.48 if x < 0.10 else 0.33 - (x - 0.10) * 0.06
        if rng.random() < 0.14:
            pipe([(x, y - 0.020, 1.10), (x + 0.01, y - 0.05, 0.95), (x + rng.uniform(-0.06, 0.06), y - 0.12, 0.86), (x + 0.02, y - 0.09, 0.78)], 0.0011, "MAT_FnCopper", 0.05, 4, 3)
        else:
            pipe([(x, y - 0.016, z0), (x, y - 0.020, 1.10)], 0.0015 if x < 0 else 0.0009, "MAT_FnCopper" if x < 0 else STEEL, 0, 4, 1)
        cyl(0.0032, 0.028, (x, y - 0.024, 1.10 + 0.022 * (i % 3)), STEEL, (pi / 2, 0, 0), 6)
    # Mecanisme: barra i martellets, uns quants tombats
    box((W - 0.12, 0.05, 0.04), (0, 0.02, 0.80), WALNUT, 0.005)
    box((W - 0.12, 0.03, 0.03), (0, 0.045, 0.98), WALNUT, 0.004)
    for i in range(46):
        x = -0.60 + 0.0265 * i
        r = rng.random()
        if r < 0.15:
            continue
        a = rng.uniform(-0.05, 0.05) if r < 0.8 else rng.uniform(0.35, 0.75)
        with group((x, 0.02, 0.82), (a, rng.uniform(-0.04, 0.04) if r < 0.8 else 0.12, 0)):
            bar((0, 0, 0), (0, 0.0, 0.17), 0.006, 0.006, "MAT_RvBirch", 0)
            plate([(0.0, 0.158), (0.045, 0.162), (0.060, 0.178), (0.045, 0.194), (0.0, 0.196)], -0.0055, 0.0055, "MAT_FnLinen", 0, (0, 0, 0), (0, 0, pi / 2))
    # Panell caigut a terra, recolzat
    with group((0.10, -0.37, 0.004), (-0.42, 0.0, 0.05)):
        box((W - 0.08, 0.022, 0.50), (0, 0, 0.25), "MAT_FnWalnut", 0.004)
        for x in (-0.34, 0.34):
            box((0.50, 0.012, 0.36), (x, -0.0145, 0.25), "MAT_FnBurl", 0.005)


def organ():
    """Orgue petit de cambra: tubs de façana, teclat, tiradors, pedals i manxa lateral."""
    W, D = 1.36, 0.62
    box((W, D, 0.80), (0, 0.06, 0.45), WALNUT, 0.008)
    box((W + 0.06, D + 0.05, 0.08), (0, 0.06, 0.045), WALNUT, 0.012)
    for x in (-0.44, 0.0, 0.44):
        box((0.36, 0.014, 0.40), (x, -0.254, 0.42), WALNUT, 0.005)
        box((0.29, 0.014, 0.33), (x, -0.2585, 0.42), "MAT_FnBurl", 0.005)
    # Taula del teclat amb galtes
    box((W - 0.10, 0.32, 0.05), (0, -0.33, 0.755), WALNUT, 0.008)
    for s in (-1, 1):
        plate(smooth_closed([(-0.50, 0.73), (-0.50, 0.80), (-0.44, 0.86), (-0.30, 0.87), (-0.22, 0.98), (-0.20, 1.10), (-0.10, 1.10), (-0.10, 0.60), (-0.24, 0.62), (-0.34, 0.72)], 2), -0.022, 0.022, WALNUT, 0.006, (s * 0.60, 0, 0), (0, 0, pi / 2))
        limb([(s * 0.60, -0.43, 0.735), (s * 0.60, -0.46, 0.55), (s * 0.60, -0.38, 0.28), (s * 0.60, -0.42, 0.05), (s * 0.60, -0.46, 0.03)], [0.035, 0.040, 0.024, 0.022, 0.032], WALNUT, 12, 4, (1, 0, 0), 0.4)
    _keys(-0.52, 0.52, -0.475, -0.335, 0.808)
    box((1.14, 0.016, 0.055), (0, -0.327, 0.815), WALNUT, 0.004)
    box((1.12, 0.03, 0.19), (0, -0.225, 0.945), WALNUT, 0.005, (-0.18, 0, 0))
    for i in range(10):
        x = -0.48 + 0.08 * i + (0.24 if i > 4 else 0)
        out = 0.045 if i in (1, 4, 7) else 0.018
        with group((x, -0.243, 0.945), (-0.18, 0, 0)):
            cyl(0.007, out + 0.02, (0, -out / 2, 0), EBONY, (pi / 2, 0, 0), 8)
            turn([(0, 0), (0.010, 0.0), (0.017, 0.010), (0.017, 0.016), (0, 0.018)], IVORY, (0, -out, 0), (pi / 2, 0, 0), 14)
    with group((0, -0.235, 1.045), (-0.28, 0, 0)):
        box((0.50, 0.012, 0.24), (0, 0, 0.13), WALNUT, 0.004)
        box((0.52, 0.045, 0.012), (0, -0.02, 0.01), WALNUT, 0.004)
        picture(0.19, 0.225, (-0.10, -0.0085, 0.130), "MAT_RvTex_esp_partitura")
        picture(0.19, 0.225, (0.095, -0.0095, 0.130), "MAT_RvTex_esp_partitura")
    # Cos superior: marc amb cornisa i 17 tubs en M
    for s in (-1, 1):
        box((0.10, 0.44, 1.30), (s * (W / 2 - 0.05), 0.13, 1.47), WALNUT, 0.008)
        twist(0.024, 0.88, 2.05, 5, GOLD, (s * (W / 2 - 0.05), -0.115), 8, 0.18, 8)
    box((W - 0.05, 0.03, 1.30), (0, 0.3345, 1.47), WALNUT, 0.004)
    box((W - 0.10, 0.36, 0.07), (0, 0.13, 0.885), WALNUT, 0.006)
    top = [(0, 2.62), (0.10, 2.56), (0.22, 2.44), (0.44, 2.36), (0.64, 2.36), (0.76, 2.30), (0.76, 2.20), (0.69, 2.13), (0, 2.13)]
    plate(mirror(top), -0.10, -0.045, WALNUT, 0.010)
    box((W + 0.02, 0.40, 0.09), (0, 0.15, 2.165), WALNUT, 0.010)
    for a in range(9):
        b = pi * a / 8
        with group((0, -0.108, 2.33), (0, b - pi / 2, 0)):
            plate([(-0.008, 0.05), (0.008, 0.05), (0.016, 0.21 if a % 2 == 0 else 0.15), (-0.016, 0.21 if a % 2 == 0 else 0.15)], -0.006, 0.012, GOLD, 0.002)
    disc(0.05, -0.108, 2.33, GOLD, t=0.03, segs=20)
    for i in range(17):
        k = abs(i - 8)
        x = (i - 8) * 0.066
        h = (1.12, 1.04, 0.94, 0.84, 0.76, 0.84, 0.94, 1.02, 1.08)[k]
        r = 0.029
        turn([(0, 0), (0.008, 0), (r, 0.12), (r, h), (r - 0.002, h), (r - 0.002, h - 0.05), (0, h - 0.05)], "MAT_RvAluminium", (x, 0.0 + 0.02 * (k % 2), 0.92), segs=14, angle=50)
        plate(smooth_closed([(-0.013, 0), (0.013, 0), (0.010, 0.030), (0, 0.044), (-0.010, 0.030)], 2), -0.003, 0.003, SHADOW, 0, (x, -r + 0.002 + 0.02 * (k % 2), 1.04))
        box((0.030, 0.005, 0.004), (x, -r - 0.001 + 0.02 * (k % 2), 1.038), "MAT_RvAluminium", 0)
    box((W - 0.20, 0.018, 0.035), (0, -0.045, 1.52), WALNUT, 0.004)
    # Pedals inclinats
    for i in range(7):
        box((0.045, 0.34, 0.020), (-0.33 + 0.11 * i, -0.40, 0.06), OAK, 0.005, (0.12, 0, 0))
    box((0.86, 0.04, 0.05), (0, -0.25, 0.065), OAK, 0.006)
    # Palanca i manxa
    pipe([(W / 2 - 0.02, 0.25, 0.62), (W / 2 + 0.10, 0.10, 0.70), (W / 2 + 0.12, -0.18, 0.78)], 0.014, OAK, 0.05, 8)


def cinema_seats(broken=False):
    """Quatre butaques de cinema unides, una abatuda i una amb abric de pols; la vella perd un seient."""
    def make():
        n, p = 4, 0.56
        rng = random.Random(3)
        for i in range(n + 1):
            x = (i - n / 2) * p
            foot = [(-0.20, 0.0), (0.24, 0.0), (0.24, 0.022), (0.10, 0.05), (0.075, 0.30), (0.10, 0.52), (0.13, 0.60), (-0.20, 0.60), (-0.235, 0.575), (-0.20, 0.55), (-0.02, 0.50), (-0.055, 0.30), (-0.09, 0.05), (-0.20, 0.022)]
            plate(foot, -0.018, 0.018, "MAT_RvCastIron", 0.005, (x, 0, 0), (0, 0, pi / 2))
            for q, r in ((0.32, 0.030), (0.18, 0.022)):
                ring(r, 0.006, (x, 0.0, q), GOLD, (0, pi / 2, 0), 16, 6) if i in (0, n) else None
            limb([(x, -0.235, 0.622), (x, -0.10, 0.632), (x, 0.13, 0.628)], [(0.030, 0.016), (0.034, 0.018), (0.026, 0.015)], WALNUT, 12, 4)
            for y in (-0.16, 0.20):
                cyl(0.012, 0.010, (x, y, 0.024), IRON, segs=6)
        for i in range(n):
            x = (i - n / 2 + 0.5) * p
            gone = broken and i == 2
            down = i in (0, 3) if not broken else i == 0
            rot = 0.16 + (0.0 if not (broken and i == 1) else 0.22)
            # Respatller: closca de fusta corbada i coixí entapissat amb botons
            with group((x, 0.10, 0.44), (-rot, 0, 0)):
                out = [(-0.245, 0.0), (0.245, 0.0), (0.250, 0.42), (0.21, 0.505), (0.10, 0.545), (0, 0.553), (-0.10, 0.545), (-0.21, 0.505), (-0.250, 0.42)]
                plate(out, 0.012, 0.032, WALNUT, 0.006)
                if not gone:
                    def pad(u, v):
                        w = 0.235 * (1 - 0.22 * max(0, v - 0.80) / 0.2 * abs(2 * u - 1))
                        xx = (2 * u - 1) * w
                        zz = 0.02 + v * (0.485 + 0.028 * (1 - (2 * u - 1) ** 2))
                        edge = min(1, 7 * min(u, 1 - u)) ** 0.5 * min(1, 7 * min(v, 1 - v)) ** 0.5
                        ch = 0.010 * abs(sin(u * pi * 4)) ** 0.5
                        return xx, 0.010 - 0.055 * edge - ch * edge, zz
                    sheet(pad, 24, 8, 0.004, VELVET, 80)
                    if broken and i == 3:
                        blend(lambda: [ball(0.045, (0.05 + rng.uniform(-0.05, 0.05), -0.055, 0.30 + rng.uniform(-0.08, 0.08)), "MAT_FnFoam", (1, 0.5, 1), 8) for _ in range(7)], "MAT_FnFoam", 0.012, 360, 2)
                else:
                    for k in range(5):
                        z = 0.07 + 0.09 * k
                        pipe([(-0.22 + 0.44 * j / 16, -0.004 - 0.012 * (j % 2), z) for j in range(17)], 0.0025, STEEL, 0.0, 5, 1)
            if gone:
                cyl(0.011, p - 0.04, (x, 0.05, 0.42), IRON, (0, pi / 2, 0), 10)
                continue
            with group((x, 0.045, 0.43), (0.05 if down else -1.22, 0, 0.0)):
                box((0.46, 0.40, 0.020), (0, -0.215, -0.018), WALNUT, 0.008)
                cushion((0.475, 0.42, 0.105), (0, -0.215, 0.056), VELVET, 0.30, r=0.045, wrinkle=0.003, n=9, seed=i, sag=0.012)
                cyl(0.011, p - 0.05, (0, 0, -0.02), IRON, (0, pi / 2, 0), 10)
                for s in (-1, 1):
                    bar((s * 0.19, 0.0, -0.022), (s * 0.19, -0.33, -0.032), 0.030, 0.008, IRON)
            turn([(0, 0), (0.026, 0), (0.026, 0.003), (0, 0.004)], BRASS, (x, 0.158, 0.90), (-pi / 2 - rot, 0, 0), 16)
        if broken:
            # El coixí arrencat, a terra
            with group((0.40, -0.48, 0.068), (0.0, 0.0, 0.5)):
                cushion((0.46, 0.42, 0.10), (0, 0, 0), VELVET, 0.25, r=0.045, wrinkle=0.006, n=9, seed=9, sag=0.03)
    return make


def film_projector():
    """Projector de 35 mm sobre columna: llanterna, tambors, objectiu i pel·lícula."""
    grey = "MAT_FnEnamelGrey"
    turn([(0, 0), (0.30, 0), (0.31, 0.02), (0.29, 0.05), (0.16, 0.085), (0.095, 0.14), (0.080, 0.30), (0.075, 0.72), (0.12, 0.80), (0.12, 0.84), (0, 0.84)], grey, segs=30)
    for i in range(4):
        a = tau * (i + 0.5) / 4
        cyl(0.016, 0.02, (0.255 * cos(a), 0.255 * sin(a), 0.052), IRON, segs=6)
    box((0.26, 1.16, 0.055), (0, 0.10, 0.865), grey, 0.014)
    ring(0.075, 0.010, (0.115, 0.0, 0.70), "MAT_FnBakelite", (0, pi / 2, 0), 20, 6)
    # Llanterna amb xemeneia, porteta i ventilació (cap enrere +Y)
    out = [(-0.17, 0.0), (0.17, 0.0), (0.17, 0.32), (0.14, 0.39), (0.06, 0.435), (-0.06, 0.435), (-0.14, 0.39), (-0.17, 0.32)]
    plate(out, 0.14, 0.62, grey, 0.012, (0, 0, 0.89))
    plate([(x * 1.03, z * 1.02) for x, z in out], 0.60, 0.635, IRON, 0.006, (0, 0, 0.886))
    cyl(0.058, 0.26, (0, 0.40, 1.42), IRON, segs=20)
    turn([(0, 0), (0.092, 0), (0.092, 0.012), (0.03, 0.055), (0, 0.06)], IRON, (0, 0.40, 1.56), segs=20)
    for i in range(3):
        a = tau * i / 3
        cyl(0.004, 0.05, (0.05 * cos(a), 0.40 + 0.05 * sin(a), 1.545), IRON, segs=6)
    box((0.012, 0.26, 0.22), (-0.174, 0.38, 1.06), grey, 0.005)
    turn([(0, 0), (0.030, 0), (0.030, 0.008), (0, 0.010)], "MAT_FnGlassAmber", (-0.179, 0.38, 1.10), (0, -pi / 2, 0), 16)
    F.box((0.012, 0.012, 0.07), (-0.187, 0.28, 1.05), CHROME, 0.003)
    for k in range(5):
        box((0.008, 0.20, 0.010), (0.173, 0.38, 1.00 + 0.030 * k), SHADOW, 0.002)
    # Cap: caixa del mecanisme amb porta de vidre, rodets i objectiu
    box((0.17, 0.26, 0.42), (0.015, -0.12, 1.11), BLACK, 0.016)
    box((0.02, 0.21, 0.33), (-0.078, -0.12, 1.12), CHROME, 0.006)
    for y, z, r in ((-0.05, 1.23, 0.026), (-0.17, 1.20, 0.018), (-0.05, 1.02, 0.026), (-0.17, 1.05, 0.018), (-0.11, 0.985, 0.018)):
        cyl(r, 0.036, (-0.100, y, z), STEEL, (0, pi / 2, 0), 16, 0.002)
        cyl(r * 1.25, 0.004, (-0.119, y, z), STEEL, (0, pi / 2, 0), 16)
        cyl(r * 1.25, 0.004, (-0.090, y, z), STEEL, (0, pi / 2, 0), 16)
    box((0.028, 0.030, 0.11), (-0.100, -0.205, 1.12), BRASS, 0.004)
    turn([(0, 0), (0.036, 0), (0.036, 0.07), (0.042, 0.075), (0.042, 0.13), (0.037, 0.135), (0.037, 0.16), (0.044, 0.165), (0.044, 0.19), (0.034, 0.19), (0.030, 0.17), (0, 0.17)], BRASS, (-0.02, -0.235, 1.12), (pi / 2, 0, 0), 24)
    cyl(0.031, 0.004, (-0.02, -0.411, 1.12), "MAT_FnGlassWater", (pi / 2, 0, 0), 20)
    pipe([(0.10, -0.12, 1.04), (0.15, -0.12, 1.04), (0.15, -0.20, 1.04)], 0.006, CHROME, 0.01, 8)
    cyl(0.011, 0.05, (0.178, -0.20, 1.04), "MAT_FnBakelite", (0, pi / 2, 0), 10)
    # Tambors de pel·lícula a dalt i a baix
    for (y, z, r), sgn in (((-0.13, 1.62, 0.235), 1), ((-0.24, 0.55, 0.235), -1)):
        x = -0.02
        cyl(r, 0.010, (x + 0.036, y, z), grey, (0, pi / 2, 0), 32, 0.002)
        hoop([[(x + dx, y + q * cos(a), z + q * sin(a)) for q, dx in ((r - 0.012, -0.036), (r, -0.036), (r, 0.036), (r - 0.012, 0.036))] for a in (tau * i / 32 for i in range(32))], grey)
        cyl(r * (0.72 if sgn > 0 else 0.42), 0.034, (x, y, z), "MAT_RvPlasticBlack", (0, pi / 2, 0), 32)
        for i in range(5):
            a = tau * i / 5 + 0.4
            bar((x - 0.024, y + 0.03 * cos(a), z + 0.03 * sin(a)), (x - 0.024, y + r * 0.95 * cos(a), z + r * 0.95 * sin(a)), 0.030, 0.004, STEEL)
        cyl(0.036, 0.062, (x - 0.004, y, z), STEEL, (0, pi / 2, 0), 18, 0.003)
        cyl(0.012, 0.13, (x + 0.05, y, z), IRON, (0, pi / 2, 0), 10)
    bar((0.055, -0.10, 1.30), (0.055, -0.13, 1.64), 0.045, 0.022, grey)
    bar((0.055, -0.14, 0.86), (0.055, -0.24, 0.53), 0.045, 0.022, grey)
    film = [(-0.29, 1.56), (-0.17, 1.38), (-0.075, 1.255), (-0.08, 1.22), (-0.20, 1.20), (-0.205, 1.12), (-0.195, 1.05), (-0.085, 1.02), (-0.09, 0.985), (-0.14, 0.965), (-0.22, 0.86), (-0.28, 0.64)]

    def strip(u, v):
        t = v * (len(film) - 1)
        i = min(len(film) - 2, int(t))
        f = t - i
        return -0.119 + 0.030 * u + (0.075 * max(0, 1 - v * 5) + 0.075 * max(0, v * 5 - 4)), film[i][0] + (film[i + 1][0] - film[i][0]) * f, film[i][1] + (film[i + 1][1] - film[i][1]) * f
    sheet(strip, 1, 22, 0.0012, "MAT_RvPlasticBlack", 80)


def film_cans():
    """Pila de llaunes de pel·lícula amb una d'oberta i cinta desenrotllada."""
    rng = random.Random(6)

    def can(r, z, x=0, y=0, tilt=(0, 0, 0), mat="MAT_FnZinc", lid=True):
        with group((x, y, z), tilt):
            turn([(0, 0), (r - 0.004, 0), (r, 0.004), (r, 0.024), (r + 0.003, 0.025), (r + 0.003, 0.040), (r - 0.002, 0.043), (r * 0.80, 0.0405), (r * 0.78, 0.043), (0, 0.043)] if lid else
                 [(0, 0), (r - 0.004, 0), (r, 0.004), (r, 0.038), (r - 0.003, 0.038), (r - 0.004, 0.004), (0, 0.004)], mat, segs=36)
            if lid:
                box((0.10, 0.045, 0.001), (r * 0.2, -r * 0.3, 0.0436), "MAT_FnPaperOld", 0, (0, 0, rng.uniform(-0.6, 0.6)))
                box((0.003, 0.09, 0.022), (0, 0, 0), "MAT_FnTape", 0) if False else None
    z = 0.0
    for i, (r, m) in enumerate(((0.180, "MAT_FnZinc"), (0.180, "MAT_RvRustLight"), (0.165, "MAT_FnZinc"), (0.180, "MAT_RvPaintOlive"), (0.150, "MAT_FnZinc"))):
        can(r, z, rng.uniform(-0.012, 0.012), rng.uniform(-0.012, 0.012), (0, 0, rng.uniform(0, 6)), m)
        z += 0.0445
    can(0.165, 0.170, 0.255, 0.02, (0, 1.22, 0.1), "MAT_FnZinc")
    # Llauna oberta amb la bobina
    with group((-0.06, -0.38, 0)):
        can(0.180, 0, lid=False)
        turn([(0.030, 0.006), (0.135, 0.006), (0.135, 0.036), (0.030, 0.036), (0.030, 0.006)], "MAT_RvPlasticBlack", segs=36)
        turn([(0.012, 0.005), (0.031, 0.005), (0.031, 0.038), (0.012, 0.038), (0.012, 0.005)], STEEL, segs=20)

        def loop(u, v):
            t = v * 9.0
            q = 0.140 + 0.034 * v + 0.10 * max(0, v - 0.45)
            return q * cos(t) + 0.30 * max(0, v - 0.62) ** 1.3 * 2, q * sin(t) - 0.08 * v, 0.006 + 0.033 * u + 0.075 * sin(pi * min(1, max(0, (v - 0.35) / 0.65))) * 1.0
        sheet(loop, 1, 60, 0.0008, "MAT_RvPlasticBlack", 80)
    F.settle()


def stage_curtain():
    """Teló de vellut de quatre metres, obert i recollit, amb bambolina, serrell i barra."""
    W, H = 4.0, 3.1
    cyl(0.028, W + 0.30, (0, 0.0, H), BRASS, (0, pi / 2, 0), 14)
    for s in (-1, 1):
        turn([(0, 0), (0.03, 0.0), (0.055, 0.04), (0.05, 0.08), (0.02, 0.11), (0, 0.115)], GOLD, (s * (W / 2 + 0.14), 0, H), (0, s * pi / 2, 0), 16)
        box((0.10, 0.02, 0.16), (s * (W / 2 + 0.08), 0.19, H), IRON, 0.004)
        bar((s * (W / 2 + 0.08), 0.19, H), (s * (W / 2 + 0.08), 0.0, H), 0.03, 0.03, IRON)
        # Drap recollit cap al costat
        x0, x1 = s * (W / 2), s * 0.12
        ph = 0.7 * s

        def fn(u, v, x0=x0, x1=x1, ph=ph):
            tie = 0.62
            k = 1 - 0.72 * (sin(pi * v / (2 * tie)) ** 3 if v < tie else 1 - 0.42 * ((v - tie) / (1 - tie)) ** 0.7)
            a = 0.050 * (0.7 + 0.5 * v) * (1 if v < 0.55 else 1.0)
            fall = 0.16 * u * sin(pi * min(1, v / tie)) if v < tie else 0
            return x0 + (x1 - x0) * u * k, a * sin(11 * tau * u + ph) + 0.012 * sin(u * 31), H - 0.03 - (H - 0.05) * v - fall
        sheet(fn, 55, 12, 0.010, VELVET, 80)
        z = H * 0.385
        pipe([(s * (W / 2 + 0.01), 0.02, z + 0.12), (s * (W / 2 - 0.10), -0.10, z + 0.05), (s * (W / 2 - 0.40), -0.115, z), (s * (W / 2 - 0.62), -0.02, z + 0.03), (s * (W / 2 - 0.50), 0.095, z + 0.05), (s * (W / 2 - 0.05), 0.08, z + 0.12)], 0.016, GOLD, 0.12, 8, 5)
        for k in (0, 1):
            turn([(0, 0), (0.016, 0.0), (0.030, 0.025), (0.022, 0.045), (0.040, 0.075), (0.046, 0.25), (0, 0.25)], GOLD, (s * (W / 2 - 0.27 - 0.09 * k), -0.13, z - 0.09 - 0.05 * k), (pi, 0, 0), 14)
            pipe([(s * (W / 2 - 0.27 - 0.09 * k), -0.13, z - 0.09 - 0.05 * k), (s * (W / 2 - 0.27 - 0.09 * k), -0.12, z + 0.02)], 0.006, GOLD, 0, 6, 1)
    # Bambolina en garlandes amb serrell
    n = 5
    for i in range(n):
        a, b = -W / 2 + W * i / n - 0.02, -W / 2 + W * (i + 1) / n + 0.02

        def swag(u, v, a=a, b=b):
            d = 0.16 + 0.42 * v
            s = sin(pi * u)
            return a + (b - a) * u, -0.085 - 0.055 * s * (0.5 + 0.5 * sin(v * 22)) - 0.02 * v, H + 0.045 - d * s ** 0.8 * (0.25 + 0.75 * v) - 0.13 * v
        sheet(swag, 14, 14, 0.008, VELVET, 80)

        def fringe(u, v, swag=swag):
            x, y, z = swag(u, 1.0)
            return x, y - 0.004 + 0.006 * sin(u * 70), z + 0.012 - 0.075 * v
        sheet(fringe, 28, 1, 0.008, GOLD, 60)
        if i:
            turn([(0, 0), (0.02, 0.0), (0.045, 0.03), (0.030, 0.06), (0.055, 0.10), (0.065, 0.36), (0, 0.36)], GOLD, (a + 0.02, -0.10, H + 0.03), (pi, 0, 0), 14)


ASSETS = {
    "RV_CinemaSeats": (cinema_seats(), "Fila de quatre butaques de cinema", "terra", ["cinema", "teatre"]),
    "RV_CinemaSeatsBroken": (cinema_seats(True), "Fila de quatre butaques destrossada", "terra", ["cinema", "teatre", "deixalleria"]),
    "RV_FilmProjector35": (film_projector, "Projector de cinema de 35 mm", "terra", ["cinema", "teatre", "magatzem"]),
    "RV_FilmCans": (film_cans, "Llaunes de pel·lícula, una d'oberta", "sobretaula", ["cinema", "teatre", "arxiu"]),
    "RV_StageCurtain": (stage_curtain, "Teló de vellut de quatre metres amb barra (z = 0 a terra, la barra a 3,1 m)", "terra", ["cinema", "teatre", "mansió"]),
    "RV_UprightPiano": (upright_piano(), "Piano vertical negre amb candelers i partitura", "terra", ["música", "casa", "bar", "mansió", "teatre"]),
    "RV_UprightPianoBroken": (upright_piano(True), "Piano vertical desmuntat, amb l'arpa a la vista", "terra", ["música", "casa", "bar", "deixalleria"]),
    "RV_ChamberOrgan": (organ, "Orgue petit de tubs", "terra", ["música", "església", "teatre", "mansió"]),
}
