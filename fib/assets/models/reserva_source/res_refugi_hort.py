"""Vida al refugi: hort, hivernacle i corral."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector, noise

import furn_camp as camp
import mansion_builder_lib as L
from furn_lib import add, ball, bar, bottle, cushion, cyl, group, pipe, ring, sheet, turn
from pilot_car import loft
from refugi_lib import (GALV, GREY, IRON, PINE, PLY, ROPE, RUST, SHADOW, SOIL, STEEL, TINROOF, asset, bolt, bucket, bx, candle, crate,
                        drum, heap, pallet, plank, plant, sash, tin_can)

FAMILY = "refugi"


def _lettuce(x, y, z, k, seed):
    rng = random.Random(seed)
    for ring_, (n, r, up) in enumerate(((6, 1.0, 0.35), (5, 0.7, 0.75), (4, 0.36, 1.05))):
        for i in range(n):
            a = tau * i / n + ring_ * 0.5 + rng.uniform(-0.1, 0.1)
            d, s = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))

            def leaf(u, v, d=d, s=s, r=r, up=up, a=a):
                w = 0.075 * k * (0.35 + sin(pi * min(1, 0.15 + v * 0.80))) * 0.72
                return Vector((x, y, z)) + d * (0.012 + 0.105 * r * v) * k + s * (u - 0.5) * 2 * w + Vector((0, 0, k * (0.105 * up * v ** 0.8 + 0.035 * (u - 0.5) ** 2 * 4 * v + 0.010 * sin(u * 11 + a * 3) * v)))
            sheet(leaf, 3, 3, 0.0016, ("MAT_RvLeafGreen", "MAT_RvLeafYoung", "MAT_RvLeafYoung")[ring_], 80)


def crate_garden():
    """Hort en caixes: tomaqueres amb canyes, enciams i cebes tendres."""
    rng = random.Random(4)
    with group((-0.52, 0.10, 0), (0, 0, 0.03)):
        crate((0, 0, 0), 0.86, 0.46, 0.34, 0, GREY, True, 1, 3)
        heap(0.408, 0.208, 0.03, (0, 0, 0.292), SOIL, 1, 20, 4, 0.35)
        for i, x in enumerate((-0.27, 0.0, 0.27)):
            plant(x, 0.02, 0.30, 0.78 + 0.08 * (i % 2), 5 + i, 11, "MAT_RvLeafGreen", "MAT_RvFlowerRed", 0.105)
        for x in (-0.38, 0.38):
            pipe([(x, 0.05, 0.10), (x * 0.95, 0.06, 1.42)], 0.009, "MAT_RvStraw", 0, 7, 1)
        for z in (0.72, 1.10):
            pipe([(-0.40, 0.05, z), (0.40, 0.055, z + 0.02)], 0.007, "MAT_RvStraw", 0, 6, 1)
        for x in (-0.27, 0, 0.27):
            ring(0.013, 0.003, (x, 0.045, 0.72), ROPE, (0.3, 0.6, 0), 8, 4)
    with group((0.46, 0.02, 0), (0, 0, -0.05)):
        crate((0, 0, 0), 0.80, 0.50, 0.26, 0, PINE, True, 2, 2)
        heap(0.378, 0.228, 0.025, (0, 0, 0.215), SOIL, 2, 20, 4, 0.35)
        for i in range(6):
            _lettuce(-0.25 + 0.25 * (i % 3) + rng.uniform(-0.02, 0.02), -0.105 + 0.22 * (i // 3), 0.228, rng.uniform(0.9, 1.15), i)
    with group((-0.10, -0.46, 0), (0, 0, 0.07)):
        crate((0, 0, 0), 0.58, 0.34, 0.22, 0, GREY, True, 3, 2)
        heap(0.268, 0.148, 0.02, (0, 0, 0.175), SOIL, 3, 18, 4, 0.35)
        for i in range(10):
            x, y = -0.21 + 0.105 * (i % 5), -0.065 + 0.13 * (i // 5)
            ball(0.017, (x, y, 0.190), "MAT_FnGesso", (1, 1, 1.1), 8)
            for j in range(4):
                a = j * 1.6 + i
                pipe([(x, y, 0.19), (x + 0.012 * cos(a), y + 0.012 * sin(a), 0.30), (x + 0.055 * cos(a), y + 0.05 * sin(a), 0.38 + 0.02 * (j % 2))], 0.0042, "MAT_RvLeafGreen", 0.05, 5, 2, 0.001)
    with group((0.55, -0.50, 0.0), (0, 0, 0.7)):
        turn([(0, 0.004), (0.085, 0), (0.090, 0.01), (0.085, 0.19), (0.080, 0.20), (0.076, 0.19), (0.08, 0.012), (0, 0.01)], GALV, segs=22)
        pipe([(0.082, 0, 0.05), (0.16, 0, 0.11), (0.25, 0, 0.23)], 0.011, GALV, 0.05, 9, 3)
        turn([(0.011, 0), (0.034, 0.03), (0.030, 0.036), (0, 0.040)], GALV, (0.245, 0, 0.222), (0, 0.70, 0), 14)
        pipe([(-0.084, 0, 0.04), (-0.16, 0, 0.10), (-0.10, 0, 0.27), (0.03, 0, 0.27), (0.06, 0, 0.195)], 0.006, GALV, 0.08, 7, 4)


def bathtub_garden():
    """Banyera de ferro amb potes, plena de terra i cultius."""
    n, rows, inner = 32, [], []
    def sec(k, z, grow=0.0):
        out = []
        for i in range(n):
            a = tau * i / n
            c, s = cos(a), sin(a)
            rx, ry = 0.40 + 0.40 * k, 0.19 + 0.17 * k
            x = rx * abs(c) ** 0.72 * (1 if c > 0 else -1)
            slope = 0.07 * k * (x < 0) * abs(c)
            out.append((x - slope + (grow * c), ry * abs(s) ** 0.80 * (1 if s > 0 else -1) + grow * s, z))
        return out
    prof = [(0.35, 0.12), (0.62, 0.135), (0.80, 0.18), (0.90, 0.28), (0.95, 0.42), (0.98, 0.54)]
    rings = [sec(k, z) for k, z in prof] + [sec(1.0, 0.560, 0.022), sec(1.0, 0.578, 0.028), sec(0.98, 0.584, 0.012), sec(0.96, 0.572, -0.010), sec(0.93, 0.45, -0.014)]
    o = loft(rings, "Banyera", "MAT_FnPorcelain")
    L._shade(o, 60.0)
    add(o)
    heap(0.765, 0.315, 0.05, (-0.02, 0, 0.485), SOIL, 5, 26, 5, 0.75)
    for sx in (-1, 1):
        for sy in (-1, 1):
            with group((sx * 0.46, sy * 0.20, 0), (0, 0, 0.785 * sx * sy + (0 if sx > 0 else pi))):
                rings = []
                for x, z, r in ((0.0, 0.215, 0.040), (0.055, 0.17, 0.034), (0.070, 0.115, 0.024), (0.055, 0.065, 0.020), (0.070, 0.030, 0.028), (0.080, 0.002, 0.030)):
                    rings.append([(x + r * cos(tau * i / 10), r * 0.9 * sin(tau * i / 10), z) for i in range(10)])
                o = loft(rings, "Pota", "MAT_RvCastIron")
                L._shade(o, 60.0)
                add(o)
    # Aixetes velles a la capçalera, i les mates.
    pipe([(0.70, 0, 0.30), (0.90, 0, 0.30), (0.905, 0, 0.66), (0.84, 0, 0.70), (0.76, 0, 0.665)], 0.013, "MAT_FnBrass", 0.05, 10, 4)
    for s in (-1, 1):
        pipe([(0.905, 0, 0.60), (0.905, s * 0.075, 0.60)], 0.010, "MAT_FnBrass", 0, 8, 1)
        for i in range(2):
            pipe([(0.905 + 0.03 * cos(i * pi / 2), s * 0.085, 0.60 + 0.03 * sin(i * pi / 2)), (0.905 - 0.03 * cos(i * pi / 2), s * 0.085, 0.60 - 0.03 * sin(i * pi / 2))], 0.006, "MAT_FnPorcelain", 0, 7, 1)
    for i, x in enumerate((-0.60, -0.36)):
        plant(x, 0.05 * (-1) ** i, 0.52, 0.62 + 0.1 * i, 20 + i, 11, "MAT_RvLeafGreen", "MAT_FnAubergine", 0.12)
        pipe([(x + 0.05, 0.06, 0.45), (x + 0.03, 0.05, 1.22)], 0.008, "MAT_RvStraw", 0, 6, 1)
    for i in range(5):
        _lettuce(-0.10 + 0.16 * i, (-0.12, 0.11)[i % 2], 0.518, 0.95 + 0.06 * (i % 3), 30 + i)
    # Mata que penja per la vora.
    pipe([(0.42, -0.20, 0.52), (0.46, -0.34, 0.62), (0.50, -0.42, 0.50), (0.54, -0.45, 0.28)], 0.006, "MAT_RvLeafOlive", 0.08, 5, 3, 0.003)
    for i in range(8):
        t = i / 7
        q = Vector((0.43 + 0.11 * t, -0.27 - 0.18 * t ** 0.6, 0.60 - 0.36 * t ** 1.7 + 0.02))
        s = 1 if i % 2 else -1
        def leaf(u, v, q=q, s=s):
            w = 0.052 * sin(pi * min(1, 0.12 + 0.88 * v)) ** 0.6
            return q + Vector((s * 0.085 * v, -0.030 * v + abs(u - 0.5) * -0.02, -0.015 * v + (u - 0.5) * 2 * w))
        sheet(leaf, 2, 4, 0.0016, "MAT_RvLeafGreen", 80)
    for x, z in ((0.50, 0.40), (0.55, 0.24)):
        ball(0.030, (x, -0.475, z), "MAT_RvFlowerYellow", (0.8, 0.8, 1.5), 10)


def window_greenhouse():
    """Hivernacle petit fet amb finestres velles."""
    W, D, H = 1.55, 1.05, 1.42
    for sx in (-1, 1):
        for sy in (-1, 1):
            bar((sx * W / 2, sy * D / 2, 0), (sx * W / 2, sy * D / 2, H + (0.30 if sy > 0 else 0)), 0.055, 0.055, GREY)
        bar((sx * W / 2, -D / 2 - 0.10, H - 0.01), (sx * W / 2, D / 2 + 0.06, H + 0.32), 0.045, 0.05, GREY)
        for i in range(3):
            plank((sx * (W / 2 + 0.036), -D / 2 - 0.02, 0.085 + 0.155 * i), (sx * (W / 2 + 0.036), D / 2 + 0.02, 0.085 + 0.155 * i), 0.150, 0.018, (1, 0, 0), i + 3 * sx, GREY, 0.01)
        with group((sx * (W / 2 + 0.042), 0, 0.475), (0, 0, pi / 2)):
            sash(D - 0.02, 0.92, "MAT_RvWoodGreen" if sx > 0 else "MAT_RvWoodWhite", 2, 2, 0.032, missing=((0, 1),) if sx > 0 else ())
    for y, s in ((-D / 2 - 0.036, -1), (D / 2 + 0.036, 1)):
        for i in range(3):
            plank((-W / 2 - 0.02, y, 0.085 + 0.155 * i), (W / 2 + 0.02, y, 0.085 + 0.155 * i), 0.150, 0.018, (0, 1, 0), i + 10 + s, (GREY, PINE)[(i + s) % 2], 0.01)
    with group((-W / 4 - 0.005, -D / 2 - 0.042, 0.475)):
        sash(W / 2 - 0.01, 0.94, "MAT_RvWoodWhite", 2, 3, 0.032)
    with group((W / 2 - 0.01, -D / 2 - 0.045, 0.475), (0, 0, 0.62)):
        with group((-W / 4 + 0.01, 0, 0)):
            sash(W / 2 - 0.02, 0.92, "MAT_RvWoodBlue", 1, 2, 0.032)
            cyl(0.012, 0.03, (-W / 4 + 0.055, -0.028, 0.45), "MAT_FnBrass", (pi / 2, 0, 0), 10)
    with group((0, D / 2 + 0.042, 0.475)):
        for x, m, c in ((-W / 4, "MAT_RvWoodBlue", 1), (W / 4, "MAT_RvWoodWhite", 2)):
            with group((x, 0, 0)):
                sash(W / 2 - 0.01, 1.20, m, c, 3, 0.032)
    a = 0.273
    for x, m, lift in ((-W / 4 - 0.02, "MAT_RvWoodWhite", 0.0), (W / 4 + 0.02, "MAT_RvWoodGreen", 0.20)):
        with group((x, D / 2 + 0.05, H + 0.355), (a - pi / 2 - lift, 0, 0)):
            with group((0, 0, -1.24)):
                sash(W / 2 + 0.03, 1.24, m, 2, 3, 0.034)
    pipe([(W / 4, -D / 2 + 0.02, H - 0.02), (W / 4 + 0.02, -D / 2 - 0.08, H + 0.27)], 0.010, IRON, 0, 6, 1)
    # A dins: prestatge amb testos i planter.
    for y in (0.14, 0.34):
        plank((-W / 2 + 0.03, y, 0.62), (W / 2 - 0.03, y, 0.62), 0.19, 0.022, (0, 0, 1), 40 + int(y * 10), PINE, 0.01)
    for s in (-1, 1):
        bar((s * (W / 2 - 0.07), 0.05, 0.595), (s * (W / 2 - 0.07), 0.46, 0.595), 0.03, 0.03, PINE)
        bar((s * (W / 2 - 0.07), 0.08, 0), (s * (W / 2 - 0.07), 0.08, 0.585), 0.03, 0.03, PINE)
    heap(W / 2 - 0.05, D / 2 - 0.05, 0.07, (0, 0, 0.0), SOIL, 8, 22, 4, 0.4)
    for i, x in enumerate((-0.52, -0.20, 0.14, 0.50)):
        turn([(0, 0), (0.060, 0), (0.082, 0.12), (0.090, 0.122), (0.090, 0.150), (0.080, 0.150), (0.074, 0.12), (0, 0.118)], "MAT_FnTerracotta", (x, 0.24, 0.632), segs=18)
        cyl(0.075, 0.008, (x, 0.24, 0.752), SOIL, segs=14)
        plant(x, 0.24, 0.752, 0.30 + 0.09 * (i % 2), 40 + i, 8, ("MAT_RvLeafGreen", "MAT_RvLeafYoung")[i % 2], (None, "MAT_RvFlowerRed")[i % 2], 0.085)
    for i, x in enumerate((-0.50, -0.05, 0.42)):
        _lettuce(x, -0.18, 0.062, 1.15, 50 + i)


def chicken_coop():
    """Galliner elevat amb rampa, ponedor i corral de filat."""
    W, D, F, H = 1.05, 0.85, 0.52, 1.28
    X0 = -0.55
    with group((X0, 0, 0)):
        for sx in (-1, 1):
            for sy in (-1, 1):
                bar((sx * W / 2, sy * D / 2, 0), (sx * W / 2, sy * D / 2, H + (0 if sy > 0 else 0.22)), 0.05, 0.05, GREY)
            for i in range(5):
                z = F + 0.075 + 0.155 * i
                plank((sx * (W / 2 + 0.034), -D / 2 - 0.02, z), (sx * (W / 2 + 0.034), D / 2 + 0.02, z), 0.152, 0.016, (1, 0, 0), i + 5 * sx, "MAT_RvWoodRed", 0.008)
        plank((-W / 2, 0, F), (W / 2, 0, F), D, 0.022, (0, 0, 1), 3, PLY, 0.004)
        for i in range(5):
            z = F + 0.075 + 0.155 * i
            plank((-W / 2 - 0.02, D / 2 + 0.034, z), (W / 2 + 0.02, D / 2 + 0.034, z), 0.152, 0.016, (0, 1, 0), i + 20, "MAT_RvWoodRed", 0.008)
            for a, b in ((-W / 2 - 0.02, -0.16), (0.16, W / 2 + 0.02)) if i < 3 else ((-W / 2 - 0.02, W / 2 + 0.02),):
                plank((a, -D / 2 - 0.034, z), (b, -D / 2 - 0.034, z), 0.152, 0.016, (0, 1, 0), i + 30, "MAT_RvWoodRed", 0.006)
        bx((W - 0.02, 0.02, 0.10), (0, -D / 2 - 0.020, H + 0.135), GREY)
        bx((0.36, 0.02, 0.05), (0, -D / 2 - 0.054, F + 0.49), "MAT_RvWoodWhite")
        for s in (-1, 1):
            bx((0.045, 0.02, 0.47), (s * 0.175, -D / 2 - 0.052, F + 0.235), "MAT_RvWoodWhite")
        with group((0, 0, H + 0.165), (pi / 2 - 0.225, 0, 0)):
            camp.tin(W + 0.32, D + 0.42, (0, 0, 0), (0, 0, 0), TINROOF, 4, 0.010, 0.080, 0.05)
        # Rampa amb travessers i palla a dins.
        a, b = Vector((0, -D / 2 - 0.03, F + 0.005)), Vector((0.03, -D / 2 - 0.86, 0.015))
        plank(a, b, 0.26, 0.022, (0, -0.5, 0.8), 6, PINE, 0.01)
        for i in range(6):
            q = a.lerp(b, 0.12 + 0.15 * i)
            bx((0.25, 0.022, 0.018), q + Vector((0, -0.008, 0.017)), GREY, (0.53, 0, 0.02 * (i % 2)))
        heap(W / 2 - 0.05, D / 2 - 0.06, 0.09, (0, 0, F + 0.010), "MAT_RvStraw", 4, 18, 4, 0.4)
        rng = random.Random(8)
        for i in range(26):
            x, y, q = rng.uniform(-0.40, 0.40), rng.uniform(-0.48, 0.30), rng.uniform(0, tau)
            z = F + 0.085 if y > -0.36 else F + 0.03
            pipe([(x, y, z), (x + 0.10 * cos(q), y + 0.08 * sin(q), z + 0.02)], 0.0022, "MAT_RvStraw", 0, 3, 1)
        # Ponedor lateral amb la tapa oberta i ous.
        with group((-W / 2 - 0.20, 0.02, F + 0.02)):
            crate((0, 0, 0), 0.30, 0.62, 0.26, 0, GREY, True, 9, 2)
            heap(0.125, 0.28, 0.05, (0, 0, 0.10), "MAT_RvStraw", 6, 14, 3, 0.4)
            for i, (x, y) in enumerate(((0.02, -0.14), (-0.035, -0.10), (0.03, -0.075), (0.0, 0.15), (0.045, 0.13))):
                ball(0.022, (x, y, 0.172), ("MAT_FnGesso", "MAT_RvBread")[i % 2], (1, 1.28, 1), 10)
            with group((0.150, 0, 0.27), (0, 0.42, 0)):
                bx((0.012, 0.66, 0.34), (0, 0, 0.17), PLY)
    # Corral: bastiment i tela metàl·lica.
    x0, x1 = X0 + W / 2 + 0.05, X0 + W / 2 + 1.35
    for x in (x1, (x0 + x1) / 2):
        for y in (-D / 2, D / 2):
            bar((x, y, 0), (x, y, 0.98), 0.042, 0.042, GREY)
    for y in (-D / 2, D / 2):
        for z in (0.03, 0.96):
            bar((x0 - 0.03, y, z), (x1, y, z), 0.036, 0.036, GREY)
    for z in (0.03, 0.96):
        bar((x1, -D / 2, z), (x1, D / 2, z), 0.036, 0.036, GREY)
    def net(a, b, z0, z1, n, m):
        """Filat de rombes, amb filferros creuats."""
        a, b = Vector(a), Vector(b)
        ln, h = (b - a).length, z1 - z0
        step = ln / n
        for i in range(-int(h / step) - 1, n + 1):
            for s in (1, -1):
                t0, t1 = i * step, i * step + h
                p0, p1 = max(0.0, t0), min(ln, t1)
                if p1 - p0 < 0.02:
                    continue
                za, zb = z0 + (p0 - t0), z0 + (p1 - t0)
                if s < 0:
                    za, zb = z0 + z1 - za, z0 + z1 - zb
                d = (b - a) / ln
                pipe([a + d * p0 + Vector((0, 0, za)), a + d * p1 + Vector((0, 0, zb))], 0.0018, GALV, 0, 3, 1)
    for y in (-D / 2 - 0.0225, D / 2 + 0.0225):
        net((x0, y, 0), (x1, y, 0), 0.04, 0.95, 17, 0)
    net((x1 + 0.0245, -D / 2, 0), (x1 + 0.0245, D / 2, 0), 0.04, 0.95, 11, 0)
    with group((x0 + 0.62, 0.05, 0), (0, 0, 0.3)):
        turn([(0, 0.004), (0.15, 0), (0.155, 0.045), (0.148, 0.045), (0.143, 0.012), (0, 0.012)], GALV, segs=22)
        cyl(0.142, 0.004, (0, 0, 0.030), "MAT_RvBread", segs=20)
    pipe([(x0, 0.22, 0.55), (x1, 0.20, 0.56)], 0.020, "MAT_RvBarkBrown", 0, 8, 1)


ASSETS = {
    "RV_CrateGarden": (asset(crate_garden), "Hort en caixes amb tomaqueres i enciams", "terra", ["refugi", "hort", "exterior", "terrat"]),
    "RV_BathtubGarden": (asset(bathtub_garden), "Banyera de ferro convertida en hort", "terra", ["refugi", "hort", "exterior", "pati"]),
    "RV_WindowGreenhouse": (asset(window_greenhouse), "Hivernacle petit fet de finestres velles", "terra", ["refugi", "hort", "exterior", "pati"]),
    "RV_ChickenCoop": (asset(chicken_coop), "Galliner amb rampa, ponedor i corral", "terra", ["refugi", "corral", "exterior", "granja"]),
}
