"""Vida al refugi: aixopluc, llit, foc i aigua."""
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
TARP, OLIVE, SAND = "MAT_RvTarpBlue", "MAT_RvCanvasOlive", "MAT_RvCanvasSand"
ENAMEL = "MAT_FnEnamelBlue"


def _noise(*q):
    return noise.noise(Vector(q))


def _peg(x, y, dx, dy, seed=0):
    camp.log((x - dx * 0.03, y - dy * 0.03, 0.0), (x + dx * 0.05, y + dy * 0.05, 0.17), 0.017, 0.014, seed, segs=7, n=2)


# --- Aixopluc ------------------------------------------------------------------

def tarp_shack():
    """Cabana d'un vessant: pals, palets, xapa i lones."""
    W, D, H0, H1 = 1.35, 1.10, 2.12, 1.62
    for s in (-1, 1):
        camp.log((s * W, -D, 0), (s * W, -D, H0), 0.055, 0.048, 3 + s, segs=9, n=5, bow=0.004)
        camp.log((s * W, D, 0), (s * W, D, H1), 0.052, 0.046, 6 + s, segs=9, n=5, bow=0.004)
        camp.log((s * W, -D - 0.22, H0 + 0.09), (s * W, D + 0.20, H1 + 0.0), 0.042, 0.038, 9 + s, GREY, segs=8, n=4, bow=0.003)
    camp.log((-W - 0.10, -D, H0 - 0.02), (W + 0.10, -D, H0 - 0.03), 0.046, 0.042, 12, segs=9, n=5)
    camp.log((-W - 0.10, D, H1 - 0.04), (W + 0.10, D, H1 - 0.03), 0.044, 0.040, 13, segs=9, n=5)
    slope = (H0 - H1) / (2 * D)
    for i, (x, m) in enumerate(((-1.02, TINROOF), (-0.05, "MAT_FnRust"), (0.94, TINROOF))):
        with group((x, 0.0, (H0 + H1) / 2 + 0.085 + 0.016 * (i % 2)), (pi / 2 - slope * 0.95, 0, 0.01 * (i - 1))):
            camp.tin(1.06, 2.70, (0, 0, 0), (0, 0, 0), m, 5 + i, 0.012, 0.118, 0.06)
    camp.tyre((0.52, 0.15, (H0 + H1) / 2 + 0.17), (-slope, 0, 0), 0.92, 18)
    for x, y in ((-0.85, 0.5), (-0.60, 0.62)):
        camp.rock(0.24, (x, y, (H0 + H1) / 2 - slope * y + 0.17), int(x * 40), 0.6)
    # Paret de ponent: palets drets; llevant: lona; fons: taulons i xapa.
    for y, k in ((-0.52, 1), (0.50, 2)):
        pallet((-W - 0.05, y, 0.60), (0, -pi / 2, 0), 1.18, 0.96, GREY, k)
    def east(u, v):
        y = -D + 2 * D * u
        top = H0 - slope * (y + D) + 0.02
        return Vector((W + 0.055 + 0.05 * sin(u * 14) * v + 0.03 * _noise(u * 5, v * 4, 2), y, top * (1 - v) + 0.006 + 0.05 * v * abs(sin(u * 11)) * (v > 0.95)))
    sheet(east, 22, 10, 0.006, TARP)
    for i in range(9):
        x = -W + 0.10 + 0.31 * i
        plank((x, D + 0.055, 0.0), (x + 0.01, D + 0.055, H1 - 0.06 - 0.08 * (i % 3 == 1)), 0.285, 0.024, (0, 1, 0), 30 + i, (PINE, GREY, PLY, GREY)[i % 4], 0.02)
    camp.tin(0.80, 0.90, (0.55, D + 0.085, 0.62), (0, 0.05, 0), "MAT_FnRust", 7, 0.008, 0.076, 0.05)
    # Lona del davant, mig recollida, i lona vella que penja del costat.
    def front(u, v):
        x = W - 0.02 - (0.98 - 0.52 * sin(min(1, v * 1.35) * pi / 2)) * u
        return Vector((x, -D - 0.075 - 0.055 * sin(u * 16) * (0.3 + 0.7 * v) , (H0 - 0.02) * (1 - v) + 0.012))
    sheet(front, 20, 12, 0.006, OLIVE)
    ring(0.20, 0.010, (1.13, -D - 0.075, 0.88), ROPE, (0.05, 0, 0), 16, 5)
    def west(u, v):
        return Vector((-W + 0.62 * u - 0.03, -D - 0.066 - 0.035 * sin(u * 12 + v), H0 - 0.02 - (0.62 + 0.14 * sin(u * 7) + 0.05 * abs(sin(u * 31))) * v))
    sheet(west, 14, 6, 0.006, SAND)
    # A dins: jaç, caixa i ampolla. Xemeneia de llauna.
    cushion((0.72, 1.85, 0.13), (-0.88, 0.06, 0.07), "MAT_FnTicking", 0.3, r=0.045, wrinkle=0.014, n=7)
    cushion((0.78, 1.05, 0.06), (-0.87, -0.26, 0.155), "MAT_FnBlanket", 0.6, r=0.025, wrinkle=0.022, n=8, seed=3)
    crate((0.92, 0.72, 0), 0.52, 0.36, 0.32, 0.1, PINE, False, 5)
    candle(0.86, 0.70, 0.336, 0.028, 0.10)
    bottle(1.02, 0.74, 0.336, 0.036, 0.25, "MAT_FnGlassGreen", tag=False)


def ridge_tent():
    """Tenda de campanya de dos vessants amb faldons oberts, pals i vents."""
    X, Y, H = 1.02, 1.15, 1.52
    for y in (-Y, Y):
        cyl(0.021, H + 0.10, (0, y, (H + 0.10) / 2), PINE, segs=10)
        cyl(0.008, 0.09, (0, y, H + 0.13), IRON, segs=7)
    pipe([(0, -Y, H - 0.02), (0, Y, H - 0.02)], 0.018, PINE, 0, 8, 1)

    def side(s):
        def fn(u, v):
            y = (u * 2 - 1) * (Y + 0.05)
            sag = 0.075 * sin(pi * u) * sin(pi * v) + 0.025 * sin(pi * u) * (1 - v)
            ruck = 0.014 * sin(u * 26 + s) * v ** 3 + 0.016 * _noise(u * 5, v * 4, s)
            return Vector((s * (0.012 + X * v ** 1.06) - s * sag * 0.6, y, H + 0.012 + (0.09 - H) * v - sag * 0.6 + ruck))
        return fn
    for s in (-1, 1):
        sheet(side(s), 26, 14, 0.006, OLIVE)
        def skirt(u, v, s=s):
            q = side(s)(u, 1.0)
            return q + Vector((s * (0.06 * v + 0.02 * sin(u * 29) * v), 0, -0.092 * min(1, v * 1.2) + 0.006 * v))
        sheet(skirt, 26, 2, 0.006, OLIVE)
        # Faldons del davant, plegats enrere.
        def flap(u, v, s=s):
            k = sin(min(1, v * 1.25) * pi / 2)
            x0 = X * v ** 1.06
            x = x0 - (x0 * 0.98) * u * (1 - 0.66 * k)
            return Vector((s * x, -Y - 0.055 - 0.055 * abs(sin(u * 9)) * v - 0.10 * u * k, H + (0.02 - H) * v))
        sheet(flap, 10, 12, 0.005, OLIVE)
        for i, y in enumerate((-Y, 0, Y)):
            a, e = Vector((s * X * 0.70, y, H * 0.36)), Vector((s * (X + 0.52), y * 1.10, 0.10))
            pipe([a, e], 0.0055, ROPE, 0, 5, 1)
            _peg(e.x, e.y, s, 0, i + 3 * s)
            bx((0.05, 0.05, 0.004), a + Vector((s * 0.018, 0, 0.020)), "MAT_FnLeather", (0, s * 0.95, 0))
    def back(u, v):
        x0 = X * v ** 1.06 + 0.003
        return Vector(((u * 2 - 1) * x0, Y + 0.052 + 0.025 * sin(u * 13) * v, H + (0.01 - H) * v))
    sheet(back, 14, 10, 0.005, OLIVE)
    for y in (-1, 1):
        e = Vector((0.03, y * (Y + 1.0), 0.11))
        pipe([(0, y * Y, H + 0.10), e], 0.006, ROPE, 0, 5, 1)
        _peg(e.x, e.y, 0, y, 9 + y)
    def patch(u, v):
        return side(1)(0.18 + 0.20 * u, 0.42 + 0.26 * v) + Vector((0.012, 0, 0.012))
    sheet(patch, 6, 5, 0.003, SAND)
    cushion((0.66, 1.75, 0.07), (0.25, 0.10, 0.04), "MAT_RvCanvasRed", 0.5, r=0.03, wrinkle=0.012, n=8)
    cushion((0.42, 0.28, 0.10), (0.25, 0.80, 0.115), "MAT_FnLinen", 0.6, r=0.04, wrinkle=0.012, n=6)
    cushion((0.34, 0.26, 0.42), (-0.42, 0.62, 0.21), SAND, 0.2, r=0.08, wrinkle=0.02, n=7)


def tarp_canopy():
    """Tendal de lona amb quatre pals, corda i vents."""
    X, Y, HF, HB = 1.55, 1.30, 2.32, 1.86
    C = ((-1, -1), (1, -1), (1, 1), (-1, 1))

    def top(u, v):
        x, y = (u * 2 - 1), (v * 2 - 1)
        h = HF + (HB - HF) * v
        k = (1 - x * x) * (1 - y * y)
        edge = 0.10 * ((1 - x * x) * abs(y) ** 6 + (1 - y * y) * abs(x) ** 6)
        pull = 1 - 0.07 * ((1 - x * x) * abs(y) ** 4 + 0) , 1 - 0.07 * (1 - y * y) * abs(x) ** 4
        return Vector((x * X * pull[1], y * Y * pull[0], h - 0.17 * k - edge + 0.018 * sin(x * 9 + y * 4) * (1 - k) + 0.02 * _noise(u * 4, v * 4, 1)))
    sheet(top, 26, 22, 0.006, TARP)
    def patch(u, v):
        return top(0.60 + 0.22 * u, 0.22 + 0.20 * v) + Vector((0, 0, 0.007))
    sheet(patch, 6, 5, 0.003, OLIVE)
    for i, (sx, sy) in enumerate(C):
        h = HF if sy < 0 else HB
        foot = Vector((sx * (X + 0.10), sy * (Y + 0.08), 0))
        camp.log(foot, (sx * (X + 0.02), sy * (Y + 0.02), h + 0.12), 0.036, 0.029, i + 2, segs=8, n=5, bow=0.006)
        camp.lash((sx * (X + 0.022), sy * (Y + 0.022), h + 0.01), 0.033, (0, 0, 0), 3, 0.007)
        e = Vector((sx * (X + 0.85), sy * (Y + 0.62), 0.12))
        pipe([(sx * (X + 0.025), sy * (Y + 0.025), h + 0.03), e], 0.006, ROPE, 0, 5, 1)
        _peg(e.x, e.y, sx, sy, i)
        camp.rock(0.20, foot + Vector((sx * 0.06, -sy * 0.12, 0.06)), i + 40, 0.62)
    # Banda de tela penjada al davant i fanal.
    def fringe(u, v):
        q = top(u, 0.0)
        return q + Vector((0, -0.012 - 0.02 * sin(u * 40) * v, 0.006 - (0.20 - 0.07 * abs(sin(u * pi * 7))) * v))
    sheet(fringe, 42, 2, 0.004, TARP)
    pipe([(0.02, 0.04, 1.93), (0.02, 0.04, 1.70)], 0.004, ROPE, 0, 5, 1)
    with group((0.02, 0.04, 1.40)):
        turn([(0, 0), (0.075, 0), (0.082, 0.014), (0.080, 0.050), (0.045, 0.062), (0, 0.062)], "MAT_FnPaintRed", segs=18)
        turn([(0.042, 0.056), (0.060, 0.11), (0.055, 0.16), (0.040, 0.206), (0.037, 0.206), (0.052, 0.16), (0.057, 0.11), (0.039, 0.056)], "MAT_FnGlassClear", segs=16)
        turn([(0.050, 0.20), (0.056, 0.205), (0.035, 0.245), (0.018, 0.26), (0, 0.262)], "MAT_FnPaintRed", segs=18)
        pipe([(-0.076, 0, 0.03), (-0.085, 0, 0.15), (-0.04, 0, 0.29), (0.04, 0, 0.29), (0.085, 0, 0.15), (0.076, 0, 0.03)], 0.0035, IRON, 0.05, 5, 3)
    crate((-0.95, 0.72, 0), 0.55, 0.40, 0.34, 0.12, PINE, False, 4)
    crate((-0.93, 0.74, 0.356), 0.46, 0.34, 0.26, -0.15, GREY, True, 6)


def pallet_bed():
    """Llit de palets amb matalàs vell, manta desfeta i caixa de capçal."""
    for y, s in ((-0.62, 1), (0.60, 3)):
        pallet((0, y, 0), (0, 0, 0), 1.14, 1.18, PINE, s)
        pallet((0.012, y + 0.008, 0.121), (0, 0, 0), 1.12, 1.17, GREY, s + 1)
    pallet((0, 1.32, 0.527), (pi / 2, 0, 0), 1.14, 1.05, PINE, 5)
    cushion((1.02, 2.04, 0.18), (0, 0.04, 0.340), "MAT_FnTicking", 0.22, r=0.06, wrinkle=0.012, n=10, piping="MAT_FnLinen", sag=0.02)
    cushion((0.58, 0.36, 0.14), (-0.10, 0.82, 0.485), "MAT_FnLinen", 0.7, (0.08, 0, 0.12), 0.05, 0.014, 8, seed=2, sag=0.03)

    def blanket(u, v):
        x = (u - 0.5) * 1.62
        y = -1.02 + 1.42 * v + 0.10 * sin(u * 5) * v
        edge = max(0.0, abs(x) - 0.52)
        z = 0.462 + 0.030 * _noise(u * 6, v * 6, 4) + 0.022 * sin(u * 11 + v * 5) * v
        if edge > 0:
            x = (0.52 + 0.035 + 0.022 * sin(v * 17)) * (1 if x > 0 else -1)
            z -= edge * 1.05
        if v > 0.86:
            z += 0.045 * sin((v - 0.86) / 0.14 * pi)
        return Vector((x, y, z))
    sheet(blanket, 26, 18, 0.012, "MAT_FnBlanket")
    with group((0.88, 0.78, 0), (0, 0, -0.08)):
        crate((0, 0, 0), 0.42, 0.36, 0.40, 0, GREY, False, 7)
        candle(-0.08, 0.06, 0.416, 0.024, 0.09)
        tin_can(0.10, 0.05, 0.415, 0.036, 0.09, ENAMEL)
        with group((0.04, -0.09, 0.419), (0, 0, 0.5)):
            bx((0.12, 0.17, 0.003), (0, 0, 0), "MAT_FnBookRed")
            bx((0.114, 0.164, 0.020), (0, 0, 0.0116), "MAT_FnPaper")
            bx((0.12, 0.17, 0.003), (0, 0, 0.0232), "MAT_FnBookRed")
    for x in (0.70, 0.83):
        with group((x, -0.62 + 0.1 * (x > 0.8), 0), (0, 0, 0.2 - x * 0.5)):
            cushion((0.095, 0.27, 0.075), (0, 0, 0.040), "MAT_FnLeather", 0.2, r=0.035, wrinkle=0.004, n=6)
            turn([(0.036, 0), (0.042, 0.02), (0.044, 0.15), (0.047, 0.17), (0.042, 0.172), (0.038, 0.15), (0.034, 0.05)], "MAT_FnLeather", (0, 0.082, 0.06), segs=14)


# --- Foc i aigua ---------------------------------------------------------------

def drum_stove():
    """Cuina feta amb un bidó: porta tallada, brases, planxa, olla i tub."""
    for a in range(3):
        q = tau * a / 3 + 0.5
        bx((0.11, 0.22, 0.075), (0.21 * cos(q), 0.21 * sin(q), 0.0375), "MAT_RvBrickPlain", (0, 0, q))
    with group((0, 0, 0.072)):
        drum((0, 0, 0), "MAT_FnSootSteel", h=0.76, seed=3)
        # Boca: marc soldat, brases i porteta oberta.
        with group((0, -0.274, 0.20)):
            bx((0.27, 0.030, 0.21), (0, 0.002, 0), SHADOW)
            for i in range(9):
                camp.rock(0.075, (-0.095 + 0.024 * i, -0.012 - 0.004 * (i % 2), -0.080 + 0.016 * (i % 3)), i, 0.7, "MAT_RvEmber" if i % 3 != 1 else "MAT_FnCoal")
            for s in (-1, 1):
                bx((0.022, 0.050, 0.25), (s * 0.140, -0.008, 0), RUST)
                bx((0.30, 0.050, 0.022), (0, -0.0085, s * 0.118), RUST)
            with group((-0.152, -0.038, 0), (0, 0, -2.05)):
                bx((0.27, 0.008, 0.22), (0.135, 0, 0), RUST)
                pipe([(0.23, 0.004, -0.03), (0.23, 0.035, -0.03), (0.23, 0.035, 0.03), (0.23, 0.004, 0.03)], 0.006, IRON, 0.01, 6, 2)
        for i in range(5):
            cyl(0.013, 0.004, (0.09 * (i - 2) * 0.8, -0.2905 + 0.02 * abs(i - 2) ** 1.5 * 0.55, 0.055), SHADOW, (pi / 2, 0, 0), 8)
        turn([(0, 0), (0.310, 0), (0.314, 0.006), (0.310, 0.014), (0, 0.014)], "MAT_RvCastIron", (0, 0, 0.752), segs=32)
        ring(0.105, 0.005, (-0.09, -0.08, 0.767), IRON, a=24, b=6)
        # Tub de fum amb colze i barret.
        turn([(0.075, 0), (0.078, 0.012), (0.060, 0.022), (0.060, 0.05)], IRON, (0.12, 0.13, 0.764), segs=18)
        pipe([(0.12, 0.13, 0.77), (0.12, 0.13, 1.30), (0.17, 0.24, 1.42), (0.17, 0.24, 2.0)], 0.054, "MAT_RvBurntMetal", 0.08, 16, 4)
        for q in ((0.12, 0.13, 1.10), (0.17, 0.24, 1.66)):
            cyl(0.058, 0.030, q, IRON, segs=16)
        turn([(0.10, 0), (0.104, 0.004), (0.02, 0.055), (0, 0.058)], "MAT_RvBurntMetal", (0.17, 0.24, 2.045), segs=18)
        for i in range(3):
            q = tau * i / 3
            pipe([(0.17 + 0.052 * cos(q), 0.24 + 0.052 * sin(q), 1.96), (0.17 + 0.075 * cos(q), 0.24 + 0.075 * sin(q), 2.058)], 0.004, IRON, 0, 5, 1)
        with group((-0.09, -0.08, 0.774)):
            turn([(0, 0), (0.108, 0), (0.118, 0.012), (0.120, 0.13), (0.127, 0.137), (0.122, 0.141), (0.112, 0.13), (0.110, 0.02), (0, 0.02)], ENAMEL, segs=26)
            cyl(0.111, 0.004, (0, 0, 0.095), "MAT_FnStain", segs=22)
            for s in (-1, 1):
                pipe([(s * 0.118, -0.03, 0.10), (s * 0.150, -0.028, 0.105), (s * 0.150, 0.028, 0.105), (s * 0.118, 0.03, 0.10)], 0.006, ENAMEL, 0.015, 6, 2)
            pipe([(0.03, 0.02, 0.05), (0.08, 0.07, 0.17), (0.13, 0.12, 0.29)], 0.007, PINE, 0, 7, 1)
    for i in range(6):
        with group((-0.56 + 0.012 * i, 0.05, 0.045 + 0.075 * (i // 3)), (pi / 2, 0, 0.1 * (i % 2))):
            camp.log((0.085 * (i % 3), 0, -0.19), (0.085 * (i % 3), 0, 0.19), 0.040, 0.037, i, segs=9, n=3)


def tripod_fire():
    """Fogata amb trespeus, cadena i olla de ferro penjada."""
    rng = random.Random(6)
    for i in range(10):
        a = tau * i / 10
        k = rng.uniform(0.20, 0.27)
        camp.rock(k, (0.43 * cos(a), 0.43 * sin(a), k * 0.24), 50 + i, 0.66)
    heap(0.36, 0.36, 0.05, (0, 0, 0.004), "MAT_RvAsh", 2, 16, 4)
    for i in range(6):
        a = tau * i / 6 + 0.3
        camp.log((0.34 * cos(a), 0.34 * sin(a), 0.055), (-0.02 * cos(a), -0.02 * sin(a), 0.19), 0.036, 0.030, i, "MAT_RvWoodBurnt" if i % 2 else "MAT_RvBarkBrown", segs=8, n=3)
    for i in range(12):
        a = rng.uniform(0, tau)
        camp.rock(rng.uniform(0.04, 0.07), (0.15 * cos(a) * rng.random(), 0.15 * sin(a) * rng.random(), 0.062), i, 0.8, "MAT_RvEmber" if i % 2 else "MAT_FnCoal")
    top = Vector((0, 0, 1.62))
    for i in range(3):
        a = tau * i / 3 + 0.5
        d = Vector((cos(a), sin(a), 0))
        camp.log(d * 0.74, top - d * 0.10 + Vector((0, 0, 0.12)), 0.030, 0.024, 20 + i, segs=8, n=5, bow=0.008)
    camp.lash((0, 0, 1.62), 0.045, (0.1, 0, 0), 4, 0.010)
    camp.chain((0, 0, 1.56), (0, 0, 0.90), 0.014)
    pipe([(0, 0, 0.92), (0, 0, 0.87), (0.02, 0, 0.845), (0, 0, 0.825), (-0.018, 0, 0.84)], 0.005, IRON, 0.02, 6, 3)
    with group((0, 0, 0.36), (0.04, 0.02, 0)):
        turn([(0, 0), (0.08, 0.006), (0.150, 0.05), (0.180, 0.12), (0.172, 0.19), (0.150, 0.225), (0.158, 0.245), (0.166, 0.250), (0.160, 0.256), (0.143, 0.238), (0.160, 0.18), (0.166, 0.12), (0.13, 0.05), (0, 0.02)], "MAT_RvCastIron", segs=28)
        cyl(0.158, 0.004, (0, 0, 0.195), "MAT_FnStain", segs=24)
        for i in range(5):
            ball(0.022, (0.07 * cos(i * 2.2), 0.07 * sin(i * 2.2), 0.196), ("MAT_FnOnion", "MAT_RvFruitOrange")[i % 2], (1, 1, 0.6), 8)
        pipe([(0.150 * cos(pi * i / 10), 0, 0.225 + 0.25 * sin(pi * i / 10)) for i in range(11)], 0.006, IRON, 0, 6, 1)
        pipe([(-0.05, 0.03, 0.12), (0.10, 0.10, 0.30), (0.15, 0.14, 0.40)], 0.007, PINE, 0, 7, 1)
        for i in range(3):
            a = tau * i / 3
            pipe([(0.10 * cos(a), 0.10 * sin(a), 0.02), (0.13 * cos(a), 0.13 * sin(a), -0.05)], 0.012, "MAT_RvCastIron", 0, 7, 1, 0.008)
    with group((0.72, -0.42, 0), (0, 0, 0.6)):
        turn([(0, 0.004), (0.055, 0), (0.08, 0.012), (0.105, 0.035), (0.102, 0.037), (0.078, 0.017), (0, 0.012)], ENAMEL, segs=22)
        pipe([(-0.09, 0.02, 0.040), (0.0, 0.0, 0.018), (0.02, -0.01, 0.016)], 0.0045, STEEL, 0.02, 6, 2)


def rain_collector():
    """Embut de lona sobre un bastiment, bidó amb aixeta i galleda."""
    X, H = 0.72, 1.98
    C = ((-1, -1), (1, -1), (1, 1), (-1, 1))
    for i, (a, b) in enumerate(C):
        camp.log((a * (X + 0.06), b * (X + 0.06), 0), (a * X, b * X, H + 0.10 + 0.10 * (b > 0)), 0.036, 0.030, i + 1, segs=8, n=5, bow=0.005)
    for i in range(4):
        a, b = C[i], C[(i + 1) % 4]
        za, zb = H + 0.02 + 0.10 * (a[1] > 0), H + 0.02 + 0.10 * (b[1] > 0)
        camp.log((a[0] * X * 1.10, a[1] * X * 1.10, za), (b[0] * X * 1.10, b[1] * X * 1.10, zb), 0.026, 0.023, 10 + i, GREY, segs=8, n=4, bow=0.004)
        camp.lash((a[0] * X, a[1] * X, za + 0.01), 0.036, (0, 0, 0), 3, 0.008)
        if i != 0:
            camp.log((a[0] * (X + 0.05), a[1] * (X + 0.05), 0.35), (b[0] * (X + 0.02), b[1] * (X + 0.02), 1.15), 0.022, 0.020, 20 + i, GREY, segs=7, n=3)

    def funnel(u, v):
        x, y = u * 2 - 1, v * 2 - 1
        r = max(abs(x), abs(y))
        k = (1 - r)
        return Vector((x * (X + 0.02), y * (X + 0.02), H + 0.05 + 0.05 * (y + 1) - 0.72 * k ** 0.85 - 0.05 * (1 - abs(x * y)) * r ** 4 + 0.018 * sin(8 * (x - y)) * r * k * 4))
    sheet(funnel, 20, 20, 0.006, TARP)
    pipe([(0, 0, 1.40), (0, 0, 0.98)], 0.030, "MAT_RvPlasticGrey", 0, 12, 1)
    for x, s in ((-0.24, 1), (0.24, 2)):
        for y in (-0.16, 0.16):
            bx((0.40, 0.20, 0.19), (x, y * 1.35, 0.095), "MAT_RvConcrete", (0, 0, 0.02 * s))
    drum((0, 0, 0.188), ENAMEL, open_=True, seed=6)
    cyl(0.262, 0.006, (0, 0, 0.93), "MAT_RvWater", segs=26)
    def mesh(u, v):
        a, r = u * tau, 0.29 * v + 0.02
        return Vector((r * cos(a), r * sin(a), 1.066 - 0.03 * (1 - v) + 0.004 * sin(a * 5)))
    sheet(mesh, 24, 3, 0.003, "MAT_FnNet")
    ring(0.292, 0.006, (0, 0, 1.035), ROPE, a=28, b=5)
    with group((0, -0.285, 0.32)):
        cyl(0.020, 0.10, (0, -0.045, 0), "MAT_FnBrass", (pi / 2, 0, 0), 12)
        pipe([(0, -0.09, 0), (0, -0.125, 0), (0, -0.135, -0.055)], 0.012, "MAT_FnBrass", 0.03, 10, 3)
        cyl(0.009, 0.05, (0, -0.075, 0.035), "MAT_FnBrass", segs=8)
        bx((0.075, 0.012, 0.012), (0, -0.075, 0.062), "MAT_FnBrass")
    bucket((0.01, -0.47, 0.0), 0.13, 0.24, GALV, "MAT_RvWater")


def water_filter():
    """Filtre casolà: garrafa invertida amb capes de grava, sorra i carbó sobre un cavallet."""
    for s in (-1, 1):
        for y in (-0.17, 0.17):
            bar((s * 0.27, y * 1.15, 0), (s * 0.24, y, 1.16), 0.042, 0.042, PINE, 0.004)
        bar((s * 0.262, -0.22, 0.20), (s * 0.262, 0.22, 0.20), 0.020, 0.06, GREY)
    for z in (0.30, 0.74, 1.13):
        for y in (-0.198, 0.198):
            bar((-0.32, y * (1.09 if z < 0.5 else 1.0), z), (0.32, y * (1.09 if z < 0.5 else 1.0), z), 0.020, 0.055, PINE)
    for z in (0.335, 0.775):
        for i in range(3):
            if z > 0.5 and i == 1:
                continue
            plank((-0.30, -0.13 + 0.13 * i, z), (0.30, -0.13 + 0.13 * i, z), 0.12, 0.018, (0, 0, 1), i + int(z * 10), GREY, 0.01)
    # Garrafa cap per avall, tallada: a la part plena es veuen directament les capes.
    neck = [(0.022, 0.0), (0.024, 0.07), (0.048, 0.103), (0.044, 0.106), (0.018, 0.07), (0.018, 0.0)]
    jar = [(0.1445, 0.372), (0.150, 0.378), (0.150, 0.56), (0.146, 0.56), (0.146, 0.385), (0.1445, 0.380)]
    with group((0, 0, 0.72)):
        turn(neck, "MAT_FnGlassClear", segs=20)
        turn(jar, "MAT_FnGlassClear", segs=30)
        for z0, z1, r0, r1, m in ((0.105, 0.17, 0.040, 0.117, "MAT_RvRock"), (0.17, 0.255, 0.117, 0.143, "MAT_FnCoal"), (0.255, 0.345, 0.143, 0.143, "MAT_RvSand"), (0.345, 0.39, 0.143, 0.143, "MAT_RvRock")):
            turn([(0, z0 + 0.001), (r0, z0 + 0.001), (r1, z1), (0, z1 + 0.004)], m, segs=24)
        for i in range(14):
            a = i * 2.39
            camp.rock(0.040, (0.115 * (i / 14) ** 0.5 * cos(a), 0.115 * (i / 14) ** 0.5 * sin(a), 0.398), i, 0.7, "MAT_RvRock")
        turn([(0, 0.392), (0.1425, 0.392), (0.1425, 0.50), (0, 0.50)], "MAT_RvWater", segs=24)
        ring(0.158, 0.008, (0, 0, 0.415), ROPE, a=26, b=6)
        cyl(0.026, 0.03, (0, 0, 0.0), "MAT_FnLinen", segs=12)
    for s in (-1, 1):
        for y in (-0.19, 0.19):
            pipe([(s * 0.108, y / 0.19 * 0.115, 1.135), (s * 0.20, y, 1.145)], 0.005, ROPE, 0, 5, 1)
    turn([(0, 0.004), (0.085, 0), (0.092, 0.012), (0.092, 0.17), (0.070, 0.205), (0.066, 0.225), (0.062, 0.225), (0.066, 0.20), (0.086, 0.168), (0.086, 0.014), (0, 0.012)], "MAT_FnGlassClear", (0, 0, 0.347), segs=24)
    turn([(0, 0.013), (0.084, 0.013), (0.084, 0.11), (0, 0.11)], "MAT_FnGlassWater", (0, 0, 0.347), segs=20)
    for i, (x, m) in enumerate(((-0.17, "MAT_RvSand"), (0.17, "MAT_FnCoal"))):
        bucket((x, 0.01, 0.0), 0.095, 0.17, (GALV, "MAT_FnEnamelGreen")[i], m, handle=-0.2)
    turn([(0, 0), (0.028, 0), (0.030, 0.07), (0.028, 0.07), (0.026, 0.006), (0, 0.006)], ENAMEL, (0.19, -0.10, 0.348), segs=14)


def solar_still():
    """Destil·lador solar: calaix negre amb vidre inclinat, canal i garrafa."""
    W, D = 1.10, 0.72
    for s in (-1, 1):
        for y, h in ((-D / 2 + 0.05, 0.42), (D / 2 - 0.05, 0.42)):
            bar((s * (W / 2 - 0.05), y, 0), (s * (W / 2 - 0.05), y, h - 0.012), 0.05, 0.05, GREY)
        bar((s * (W / 2 - 0.05), -D / 2, 0.16), (s * (W / 2 - 0.05), D / 2, 0.16), 0.022, 0.06, GREY)
        add(L.prism_xz([(-D / 2, 0.40), (D / 2, 0.40), (D / 2, 0.80), (-D / 2, 0.56)], 0.022, 0, PINE, 0.003, (s * W / 2, 0, 0), (0, 0, pi / 2)))
    bx((W - 0.023, 0.020, 0.155), (0, -D / 2 + 0.012, 0.480), PINE)
    bx((W - 0.023, 0.020, 0.385), (0, D / 2 - 0.012, 0.594), PINE)
    bx((W - 0.024, D - 0.05, 0.016), (0, 0, 0.412), PLY)
    bx((W - 0.07, D - 0.09, 0.050), (0, 0, 0.446), "MAT_RvPlasticBlack")
    bx((W - 0.11, D - 0.13, 0.003), (0, 0.0, 0.4735), "MAT_RvWater", r=0)
    a = 0.3217
    with group((0, 0, 0.695), (a, 0, 0)):
        bx((W - 0.03, D * 1.03, 0.004), (0, 0, 0), "MAT_RvGlassPane", r=0)
        for s in (-1, 1):
            bx((0.045, D * 1.08, 0.028), (s * (W / 2 - 0.005), 0, 0.004), "MAT_RvWoodWhite")
            bx((W - 0.05, 0.045, 0.026), (0, s * D * 0.525, 0.004), "MAT_RvWoodWhite")
        bx((0.022, D * 1.0, 0.020), (0, 0, 0.012), "MAT_RvWoodWhite")
    pipe([(-W / 2 + 0.03, -D / 2 + 0.045, 0.512), (W / 2 + 0.05, -D / 2 + 0.045, 0.498)], 0.011, "MAT_FnCopper", 0, 9, 1)
    pipe([(W / 2 + 0.04, -D / 2 + 0.045, 0.499), (W / 2 + 0.10, -D / 2 + 0.03, 0.48), (W / 2 + 0.13, -D / 2 + 0.0, 0.31)], 0.0075, "MAT_FnRubber", 0.06, 8, 4)
    with group((W / 2 + 0.13, -D / 2 + 0.0, 0)):
        turn([(0, 0.004), (0.10, 0), (0.118, 0.03), (0.118, 0.17), (0.085, 0.235), (0.030, 0.27), (0.028, 0.315), (0.033, 0.32), (0.024, 0.32), (0.023, 0.27), (0.08, 0.23), (0.112, 0.168), (0.112, 0.03), (0, 0.01)], "MAT_FnGlassClear", segs=26)
        turn([(0, 0.011), (0.10, 0.012), (0.111, 0.03), (0.111, 0.12), (0, 0.12)], "MAT_FnGlassWater", segs=22)
        for z in (0.06, 0.13):
            ring(0.121, 0.006, (0, 0, z), "MAT_RvWicker", a=24, b=5)
    pipe([(-W / 2 + 0.15, D / 2, 0.50), (-W / 2 + 0.15, D / 2 + 0.06, 0.50), (-W / 2 + 0.15, D / 2 + 0.07, 0.62)], 0.014, IRON, 0.03, 9, 3)
    turn([(0.015, 0), (0.06, 0.06), (0.063, 0.063), (0.055, 0.06), (0.012, 0.004)], GALV, (-W / 2 + 0.15, D / 2 + 0.07, 0.61), segs=16)


ASSETS = {
    "RV_TarpShack": (asset(tarp_shack, same={PLY: PINE, "MAT_FnBakelite": "MAT_RvBarkBrown"}), "Cabana de lones, palets i xapa", "terra", ["refugi", "campament", "exterior", "habitatge"]),
    "RV_RidgeTent": (asset(ridge_tent), "Tenda de campanya de lona de dos vessants", "terra", ["refugi", "campament", "bosc", "exterior"]),
    "RV_TarpCanopy": (asset(tarp_canopy), "Tendal de lona amb pals, vents i fanal", "terra", ["refugi", "mercat", "campament", "exterior"]),
    "RV_PalletBed": (asset(pallet_bed), "Llit de palets amb matalàs i manta", "terra", ["refugi", "habitatge", "edifici"]),
    "RV_DrumStove": (asset(drum_stove), "Cuina de bidó amb olla i tub de fum", "terra", ["refugi", "cuina", "foc", "taller"]),
    "RV_TripodCampfire": (asset(tripod_fire), "Fogata amb trespeus i olla penjada", "terra", ["refugi", "campament", "cuina", "foc"]),
    "RV_RainCollector": (asset(rain_collector), "Recollidor de pluja amb embut de lona i bidó", "terra", ["refugi", "aigua", "exterior", "terrat"]),
    "RV_WaterFilter": (asset(water_filter), "Filtre d'aigua casolà de sorra i carbó", "terra", ["refugi", "aigua", "cuina"]),
    "RV_SolarStill": (asset(solar_still), "Destil·lador solar amb vidre inclinat", "terra", ["refugi", "aigua", "exterior", "terrat"]),
}
