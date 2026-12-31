"""Tanques, tàpies i baranes modulars (portes i portalades a `res_tancaments_b.py`).

Els trams van de -mida/2 a +mida/2 en X i només porten pilar a l'extrem de -X: repetits
cada `mida` metres encaixen; l'últim es tanca amb el pilar, la cantonada o la porta.
"""
from math import cos, pi, radians, sin, tau
from random import Random

from furn_lib import P, ball, box, cyl, group, pipe, ring, settle, turn
from res_obra_lib import (add, bitten, blob, circle, plan, poly, prof, rod, rooftile, rough, scroll_s, screw, slab,
                          spear, spiral, stone, strap, wavy, wires)

FAMILY = "arquitectura"
IRON, RUST, CAST = "MAT_FnIron", "MAT_FnRust", "MAT_RvCastIron"
SAND, ROCK, CONC, DARKC = "MAT_RvSandstone", "MAT_RvRock", "MAT_RvConcrete", "MAT_RvConcreteDark"
WHITE, GREY, GALV = "MAT_RvWoodWhite", "MAT_RvWoodGrey", "MAT_RvGalvanized"
BRICK, TILE, LIME, OCHRE = "MAT_RvBrickPlain", "MAT_FnTerracotta", "MAT_RvPlasterWhite", "MAT_RvPlasterOchre"


# --- Ferro forjat ---------------------------------------------------------------

def _plinth(x0, x1):
    prof([(-0.13, 0), (0.13, 0), (0.125, 0.28), (-0.125, 0.28)], x0, x1, SAND, 0.0)
    prof([(-0.16, 0.277), (0.16, 0.277), (0.16, 0.325), (0.12, 0.355), (-0.12, 0.355), (-0.16, 0.325)], x0, x1, SAND, 0.0)


def _iron_post(x, y=0.0, h=1.95, s=0.055, z0=0.33):
    slab((s, s, h - z0), (x, y, (h + z0) / 2), IRON, 0.005)
    slab((s * 2.0, s * 2.0, 0.018), (x, y, z0 + 0.032), IRON, 0.004)
    slab((s * 1.5, s * 1.5, 0.03), (x, y, 1.555), IRON, 0.008)
    turn([(s * 0.75, 0), (s * 0.75, 0.018), (s * 0.35, 0.035), (s * 0.35, 0.05), (s * 0.72, 0.085), (s * 0.62, 0.125), (s * 0.2, 0.15), (0, 0.185)], IRON, (x, y, h - 0.003), segs=14)


def _bars(x0, x1, n, z0=0.42, low=0.48, y=0.0):
    """Barrots amb punta de llança, dues travesses, anelles i volutes."""
    step = (x1 - x0) / n
    for z, h in ((low, 0.03), (1.38, 0.022), (1.555, 0.028)):
        rod((x0, y, z), (x1, y, z), h, IRON, 0.034)
    for i in range(1, n):
        x, tall = x0 + step * i, i % 2 == 0
        top = 1.80 if tall else 1.66
        rod((x, y, z0), (x, y, top), 0.015, IRON)
        spear(x, y, top - 0.004, 0.13 if tall else 0.10, IRON, 0.021)
        if tall:
            turn([(0.008, -0.03), (0.017, -0.016), (0.011, -0.006), (0.021, 0.0), (0.011, 0.006), (0.017, 0.016), (0.008, 0.03)], IRON, (x, y, 0.98), segs=8)
    for i in range(n):
        strap(circle(x0 + step * (i + 0.5), 1.4675, 0.060, 14), 0.013, 0.007, IRON, y, True)
    for i in range(0, n, 2):
        c = x0 + step * (i + 1)
        for s in (-1, 1):
            scroll_s(c + s * 0.012, 0.50, c + s * 0.012, 0.80, 0.048, IRON, 0.012, 0.006, y, -s, 11)


def fence_wrought():
    _plinth(-1.0, 1.0)
    _iron_post(-1.0)
    _bars(-1.0, 1.0, 14)


def fence_corner():
    """Pilar de pedra amb arrencada de reixa als dos costats."""
    w = 0.44
    plan([(-w / 2 - .04, -w / 2 - .04), (w / 2 + .04, -w / 2 - .04), (w / 2 + .04, w / 2 + .04), (-w / 2 - .04, w / 2 + .04)], 0, 0.40, SAND, 0.02)
    box((w, w, 1.55), (0, 0, 1.17), SAND, 0.022)
    for z in (0.80, 1.18, 1.56):
        box((w + 0.012, w + 0.012, 0.35), (0, 0, z), SAND, 0.02)
    turn([(0.36, 0), (0.40, 0.03), (0.40, 0.075), (0.33, 0.11), (0.20, 0.16), (0.10, 0.18), (0.10, 0.21), (0.17, 0.27), (0.20, 0.36), (0.16, 0.45), (0.07, 0.51), (0.03, 0.55), (0, 0.56)],
         SAND, (0, 0, 1.94), (0, 0, pi / 4), segs=4 * 6, angle=30, smooth=0)
    for rot in (0.0, pi / 2):
        with group((0, 0, 0), (0, 0, rot)):
            _plinth(0.2, 1.0)
            _bars(0.21, 1.0, 6)


def _gate_leaf(w, s, arch=0.28):
    """Fulla amb la frontissa a x = 0 que s'estén cap a `s`."""
    def top(t):
        return 1.72 + arch * sin(t * pi / 2) ** 1.5
    for x, h in ((0.0, 1.95), (w, top(1.0) + 0.02)):
        rod((s * x, 0, 0.07), (s * x, 0, h), 0.042, IRON)
    for z in (0.10, 0.62, 0.74, 1.40):
        rod((0, 0, z), (s * w, 0, z), 0.034, IRON, 0.03)
    strap([(s * w * i / 14, top(i / 14)) for i in range(15)], 0.034, 0.030, IRON)
    n = 9
    for i in range(1, n):
        x = w * i / n
        h = top(i / n) + 0.09
        rod((s * x, 0, 0.74), (s * x, 0, h), 0.015, IRON)
        spear(s * x, 0, h - 0.004, 0.12, IRON, 0.020)
        strap(circle(s * w * (i - 0.5) / n, 0.68, 0.044, 12), 0.013, 0.007, IRON, 0, True)
    strap(circle(s * w * (n - 0.5) / n, 0.68, 0.044, 12), 0.013, 0.007, IRON, 0, True)
    slab((w - 0.03, 0.004, 0.50), (s * w / 2, 0.006, 0.36), IRON, 0.0)
    for a, b in ((0.06, 0.94), (0.94, 0.06)):
        strap([(s * w * a, 0.14), (s * w * b, 0.58)], 0.010, 0.016, IRON, -0.004)
    ring(0.085, 0.009, (s * w / 2, -0.006, 0.36), IRON, (pi / 2, 0, 0), 20, 6)
    ball(0.034, (s * w / 2, -0.004, 0.36), "MAT_FnBrass", (1, 0.6, 1), 12)
    for x in (w * 0.28, w * 0.72):
        for k in (-1, 1):
            scroll_s(s * x + k * 0.075, 0.96, s * x + k * 0.075, 1.32, 0.058, IRON, 0.013, 0.007, 0, k, 12)
    if s > 0:
        box((0.10, 0.05, 0.17), (w - 0.07, 0, 1.06), IRON, 0.006)
        pipe([(w - 0.06, -0.02, 1.10), (w - 0.06, -0.075, 1.10), (w - 0.17, -0.08, 1.10)], 0.009, "MAT_FnBrass", 0.02, 8, 3)
    for z in (0.35, 1.60):
        cyl(0.026, 0.11, (-s * 0.012, 0, z), IRON, segs=12, bevel=0.004)


def gate_wrought():
    """Pas lliure de 2,3 m; pilars de pedra amb gerro i les dues fulles obertes cap endins."""
    for s in (-1, 1):
        x = s * 1.40
        box((0.56, 0.56, 0.42), (x, 0, 0.21), SAND, 0.02)
        box((0.46, 0.46, 1.70), (x, 0, 1.26), SAND, 0.02)
        for k in range(4):
            box((0.475, 0.475, 0.365), (x, 0, 0.62 + 0.395 * k), SAND, 0.016)
        box((0.62, 0.62, 0.07), (x, 0, 2.13), SAND, 0.02)
        box((0.52, 0.52, 0.06), (x, 0, 2.19), SAND, 0.015)
        turn([(0.13, 0), (0.13, 0.04), (0.06, 0.07), (0.055, 0.12), (0.15, 0.20), (0.21, 0.32), (0.215, 0.40), (0.24, 0.42), (0.24, 0.45), (0.19, 0.455), (0.17, 0.41), (0, 0.39)], SAND, (x, 0, 2.215), segs=24)
        a = radians(78 if s < 0 else 64)
        with group((s * 1.13, 0.02, 0), (0, 0, -s * a)):
            _gate_leaf(1.10, -s)
        for z in (0.35, 1.60):
            box((0.07, 0.03, 0.05), (s * 1.15, 0.02, z), IRON, 0.004)


# --- Simple torsió --------------------------------------------------------------

def _chain(x0, x1, z0, z1, m=0.08, hole=None, warp=None):
    """Malla de rombes; `hole(x, z)` diu què falta i `warp(x, z)` dona el punt."""
    paths, n = [], round((x1 - x0) / m)
    m = (x1 - x0) / n
    rows = int((z1 - z0) / (m / 2))
    for i in range(n):
        xc, path = x0 + m * (i + 0.5), []
        for k in range(rows + 1):
            s = 1 if (k + i) % 2 == 0 else -1
            x, z = xc + s * m / 2, z0 + (z1 - z0) * k / rows
            if hole and hole(x, z):
                paths.append(path)
                path = []
                continue
            path.append(warp(x, z) if warp else (x, s * 0.0025, z))
        paths.append(path)
    wires(paths, 0.0036, GALV)


def _chain_post(x, lean=0.0, arm=True):
    with group((x, 0, 0), (0, lean, 0)):
        cyl(0.030, 2.00, (0, 0, 1.02), GALV, segs=14)
        turn([(0.034, 0), (0.034, 0.012), (0.020, 0.030), (0, 0.034)], GALV, (0, 0, 2.02), segs=14)
        if arm:
            rod((0, 0.0, 1.95), (0, 0.27, 2.27), 0.030, GALV, 0.006)
        for z in (0.17, 1.02, 1.88):
            ring(0.032, 0.005, (0, 0, z), RUST, a=14, b=5)
    turn([(0.0, 0.0), (0.17, 0.0), (0.15, 0.05), (0.09, 0.085), (0, 0.09)], CONC, (x, 0, 0), segs=12)


def _barbed(x0, x1, y, z, sag=0.015, seed=0, end=None):
    rng, n = Random(seed), 18
    pts = [(x0 + (x1 - x0) * i / n, y, z - sag * 4 * (i / n) * (1 - i / n)) for i in range(n + 1)]
    if end:
        pts = end(pts)
    barbs = []
    for a, b in zip(pts[:-1], pts[1:]):
        c = [(p + q) / 2 for p, q in zip(a, b)]
        t = rng.uniform(0, pi)
        for k in (0.0, 1.2):
            u, v = 0.016 * cos(t + k), 0.016 * sin(t + k)
            barbs.append([(c[0] - 0.006 + k * 0.01, c[1] - u, c[2] - v), (c[0] + 0.004 + k * 0.01, c[1] + u, c[2] + v)])
    wires([pts], 0.0036, RUST, 4)
    wires(barbs, 0.0024, RUST, 3)


def _tension(x0, x1, zs, y=-0.034, sag=0.0):
    wires([[(x0 + (x1 - x0) * i / 6, y, z - sag * 4 * (i / 6) * (1 - i / 6)) for i in range(7)] for z in zs], 0.0046, RUST, 4)


def fence_chain():
    _chain_post(-1.5)
    with group((0, -0.034, 0)):
        _chain(-1.5, 1.5, 0.05, 1.90)
    _tension(-1.5, 1.5, (0.17, 1.02, 1.88))
    for k, t in enumerate((0.3, 0.62, 0.95)):
        _barbed(-1.5, 1.5, 0.27 * t, 1.95 + 0.32 * t + 0.004, 0.015, k)


def fence_chain_torn():
    """Malla tallada i arrossegada, filferro despenjat i pal tort."""
    _chain_post(-1.5, radians(-2.5))
    contour = lambda x, z: ((x - 0.25) / (0.62 - 0.16 * z)) ** 2 + ((z - 0.35) / 0.92) ** 2

    def hole(x, z):
        return contour(x, z) < 1.0 + 0.14 * sin(x * 31) * cos(z * 23)

    def warp(x, z):
        k = max(0.0, 1 - (contour(x, z) - 1) / 1.5) ** 2
        sag = 0.09 * sin(pi * (x + 1.5) / 3) * (z / 1.9) ** 2
        return (x + (0.07 if x > 0.25 else -0.09) * k, -0.034 - 0.30 * k * (1 if x > 0.25 else -0.55), max(0.02, z - sag + 0.03 * k))
    _chain(-1.5, 1.5, 0.05, 1.90, 0.08, hole, warp)
    _tension(-1.5, 1.5, (1.88,), sag=0.09)
    wires([[(-1.5, -0.034, 1.02), (-1.0, -0.03, 0.97), (-0.62, 0.10, 0.80), (-0.52, 0.16, 0.52), (-0.60, 0.12, 0.30)],
           [(1.5, -0.034, 1.02), (1.1, -0.06, 0.99), (0.86, -0.30, 0.85), (0.80, -0.36, 0.70)],
           [(-1.5, -0.034, 0.17), (-0.9, 0.0, 0.08), (-0.4, 0.14, 0.01), (0.1, 0.2, 0.008)]], 0.0046, RUST, 4)
    _barbed(-1.5, 1.5, 0.255, 2.25, 0.05, 3)

    def drop(pts):
        return [(x, y - 0.35 * k * k, max(0.02, z - 2.1 * k ** 1.5)) for (x, y, z), k in ((q, max(0.0, (q[0] + 1.5) / 3) ** 1.2) for q in pts)]
    _barbed(-1.5, 0.9, 0.12, 2.12, 0.0, 4, drop)


def gate_chain():
    """Porta de tub amb malla: 1,2 m de pas, mig oberta."""
    for s in (-1, 1):
        _chain_post(s * 0.66, 0.0, False)
    with group((-0.61, 0, 0), (0, 0, radians(38))):
        w, zl, zh = 1.16, 0.10, 1.92
        pipe([(0.03, 0, zl), (0.03, 0, zh), (w, 0, zh), (w, 0, zl), (0.03, 0, zl)], 0.019, GALV, 0.07, 10, 4)
        rod((0.04, 0, 1.0), (w - 0.01, 0, 1.0), 0.026, GALV)
        with group((0, -0.004, 0)):
            _chain(0.05, w - 0.02, zl + 0.02, zh - 0.02)
        for z in (0.32, 1.70):
            cyl(0.026, 0.07, (0.008, 0, z), RUST, segs=12, bevel=0.004)
        box((0.10, 0.03, 0.09), (w - 0.03, 0, 1.0), GALV, 0.006)
        pipe([(w - 0.10, -0.015, 1.03), (w - 0.10, -0.06, 1.03), (w + 0.05, -0.06, 1.03), (w + 0.05, -0.06, 0.96)], 0.007, IRON, 0.02, 8, 3)
        slab((0.42, 0.004, 0.28), (w * 0.5, -0.016, 1.40), "MAT_RvPaintCream", 0.0)
        for sx in (-1, 1):
            for sz in (-1, 1):
                screw(w * 0.5 + sx * 0.18, -0.018, 1.40 + sz * 0.11, RUST, 0.009)


# --- Fusta i xapa ---------------------------------------------------------------

def _picket(x, z, h, tilt, seed, mat=WHITE, y=-0.045, w=0.078):
    rng = Random(seed)
    c = rng.uniform(-0.006, 0.006)
    with group((x, y, z), (rng.uniform(-0.01, 0.01), tilt, 0)):
        poly([(-w / 2, 0), (w / 2, rng.uniform(0, 0.012)), (w / 2, h - 0.07), (c, h), (-w / 2, h - 0.07)], -0.010, 0.010, mat, 0.003)
        for zz in (0.24, 0.80):
            for s in (-1, 1):
                screw(s * 0.017, -0.009, zz, RUST, 0.006, 0.004)


def _picket_post(x, lean=0.0, h=1.22):
    with group((x, 0, 0), (lean, 0, 0)):
        box((0.095, 0.095, h), (0, 0, h / 2), WHITE, 0.006)
        turn([(0.082, 0), (0.082, 0.022), (0.040, 0.045), (0.028, 0.058), (0.052, 0.09), (0.05, 0.12), (0.02, 0.145), (0, 0.148)], WHITE, (0, 0, h - 0.002), (0, 0, pi / 4), segs=12)


def _rails(x0, x1, drop=0.0):
    for z, d in ((0.32, 0.0), (0.88, drop)):
        slab((((x1 - x0) ** 2 + d * d) ** 0.5, 0.036, 0.075), ((x0 + x1) / 2, -0.012, z - d / 2), WHITE, 0.004, (0, math_atan(d, x1 - x0), 0))


def math_atan(a, b):
    from math import atan2
    return atan2(a, b)


def fence_picket():
    _picket_post(-1.0)
    _rails(-1.0, 1.0)
    rng = Random(4)
    for i in range(13):
        _picket(-1.0 + 2.0 * (i + 0.5) / 13, 0.08, 1.02 + rng.uniform(-0.015, 0.015), rng.uniform(-0.012, 0.012), i)


def fence_picket_broken():
    _picket_post(-1.0, radians(4))
    _rails(-1.0, 1.0, 0.24)
    rng = Random(9)
    for i in range(13):
        x = -1.0 + 2.0 * (i + 0.5) / 13
        if i in (4, 5, 8, 11):
            continue
        h = {2: 0.62, 9: 0.55}.get(i, 1.0)
        z = 0.08 - 0.05 * (i / 13)
        if h < 0.9:
            with group((x, -0.045, z)):
                poly([(-0.039, 0), (0.039, 0), (0.039, h - 0.10), (0.022, h - 0.02), (0.008, h - 0.12), (-0.012, h), (-0.03, h - 0.07), (-0.039, h - 0.13)], -0.010, 0.010, WHITE, 0.002)
        else:
            _picket(x, z, h + rng.uniform(-0.02, 0.02), rng.uniform(-0.05, 0.05), i)
    _picket(0.44, 0.13, 1.0, 0.42, 30, WHITE, -0.068)
    for x, y, a, i in ((-0.25, -0.42, 0.35, 40), (0.55, -0.55, -1.2, 41)):
        with group((x, y, 0.014), (pi / 2, 0, a)):
            _picket(0, -0.5, 1.0, 0, i, WHITE, 0.0)


def gate_picket():
    """Portella d'1,05 m de pas, amb diagonal i balda."""
    for s in (-1, 1):
        _picket_post(s * 0.60, 0.0, 1.32)
    with group((-0.545, -0.02, 0), (0, 0, radians(-32))):
        w = 1.04
        for i in range(7):
            x = 0.055 + (w - 0.11) * i / 6
            _picket(x, 0.07, 0.96 + 0.13 * sin(pi * i / 6), 0, i + 60)
        for z in (0.31, 0.87):
            slab((w, 0.034, 0.080), (w / 2, -0.012, z), WHITE, 0.004)
            box((0.34, 0.006, 0.035), (0.15, -0.060, z), IRON, 0.002)
            cyl(0.013, 0.07, (-0.012, -0.045, z), IRON, segs=10)
        rod((0.06, -0.014, 0.36), (w - 0.07, -0.014, 0.83), 0.070, WHITE, 0.028)
        box((0.15, 0.014, 0.035), (w - 0.05, 0.015, 0.90), IRON, 0.003)
        pipe([(w - 0.10, 0.02, 0.905), (w - 0.10, 0.055, 0.93), (w - 0.02, 0.06, 0.93)], 0.006, IRON, 0.015, 8, 3)


def fence_tin():
    """Xapes de reaprofitament clavades a tres travessers i pals de troncs."""
    turn([(0.062, 0), (0.060, 1.0), (0.055, 2.06), (0.045, 2.09), (0, 2.095)], "MAT_RvBarkBrown", (-1.5, 0.075, 0), segs=12)
    turn([(0.050, 0), (0.048, 1.0), (0.044, 1.85), (0.034, 1.88), (0, 1.885)], "MAT_RvBarkBrown", (0.02, 0.075, 0), segs=12)
    for z, t in ((0.30, 0.006), (1.05, -0.008), (1.72, 0.004)):
        slab((3.0, 0.045, 0.085), (0, 0.022, z), GREY, 0.005)
    rows = ((-1.12, 0.80, 1.96, GALV, 0.004), (-0.40, 0.78, 1.83, RUST, -0.02), (0.33, 0.82, 2.04, "MAT_RvPaintMint", 0.012), (1.09, 0.84, 1.90, "MAT_RvRustLight", -0.006))
    for i, (x, w, h, mat, tilt) in enumerate(rows):
        y = -0.030 - 0.022 * (i % 2)
        wavy(w, h, (x, y, 0.03 + 0.02 * (i % 3)), mat, 10, 0.011, (0, tilt, 0), 0.0025, 0.030, i, 0.05 if i in (1, 3) else 0.0, 4)
        for z in (0.30, 1.05, 1.72):
            for k in (-0.3, 0.0, 0.3):
                turn([(0.017, 0), (0.014, 0.005), (0.007, 0.012), (0, 0.013)], RUST, (x + k * w, y - 0.011, z + 0.01 * k), (pi / 2, 0, 0), segs=8)
    wavy(0.62, 0.55, (0.36, -0.080, 0.02), RUST, 8, 0.011, (0, radians(5), 0), 0.0025, 0.02, 9, 0.0, 2)
    wires([[(-1.56, 0.0, 1.66), (-1.44, 0.14, 1.68), (-1.56, 0.15, 1.71), (-1.57, -0.01, 1.74), (-1.42, -0.03, 1.76), (-1.36, -0.05, 1.60)]], 0.004, IRON, 5)


# --- Tàpies i murs --------------------------------------------------------------

def _tile_cap(x0, x1, z, half=0.215, missing=(), seed=0):
    """Coronament a dues aigües de teula àrab amb carener."""
    rng = Random(seed)
    prof([(-half + 0.05, z - 0.01), (half - 0.05, z - 0.01), (0.03, z + 0.105), (-0.03, z + 0.105)], x0 - 0.003, x1 + 0.003, LIME)
    n = max(1, round((x1 - x0) / 0.20))
    step = (x1 - x0) / n
    slope = 0.50
    for i in range(n):
        x = x0 + step * (i + 0.5)
        for s in (-1, 1):
            key = (i, s)
            if key in missing:
                continue
            with group((x + rng.uniform(-0.004, 0.004), 0, 0), (0, 0, 0 if s < 0 else pi)):
                rooftile(0.27, 0.078, (0, -0.145, z + 0.052 + rng.uniform(-0.003, 0.003)), TILE, (slope, 0, rng.uniform(-0.03, 0.03)))
    m = max(1, round((x1 - x0) / 0.40))
    for i in range(m):
        if ("r", i) in missing:
            continue
        x = x0 + (x1 - x0) * (i + 0.5) / m
        rooftile((x1 - x0) / m + (0.035 if i < m - 1 else 0.0), 0.095, (x + (0.017 if i < m - 1 else 0), 0, z + 0.095), TILE, (0, 0.018, pi / 2 + rng.uniform(-0.02, 0.02)))


def _brick_face(x0, x1, z0, z1, y, seed=0, keep=None):
    """Filades de maó a trencajunt, amb la cara a `y`."""
    rng, course = Random(seed), 0.068
    k = 0
    z = z0
    while z < z1:
        x = x0 - (0.0 if k % 2 else 0.12)
        while x < x1:
            a, b = max(x, x0), min(x + 0.23, x1)
            if b - a > 0.04 and (keep is None or keep((a + b) / 2, z)):
                slab((b - a, 0.05, 0.055), ((a + b) / 2, y + 0.025 + rng.uniform(-0.004, 0.004), z + 0.03), BRICK, 0.004)
            x += 0.242
        z += course
        k += 1


def garden_wall():
    box((2.0, 0.20, 2.017), (0, 0, 1.0115), OCHRE, 0.0)
    for s in (-1, 1):
        prof([(s * 0.095, 0.0), (s * 0.122, 0.0), (s * 0.118, 0.40), (s * 0.104, 0.42), (s * 0.095, 0.42)], -1.002, 1.002, CONC)
    prof([(-0.135, 1.93), (0.135, 1.93), (0.15, 1.97), (0.15, 2.005), (-0.15, 2.005), (-0.15, 1.97)], -1.003, 1.003, LIME)
    _tile_cap(-1.0, 1.0, 2.01, seed=2)


def garden_wall_worn():
    """Revoc caigut amb el maó a la vista i teules que falten."""
    from mansion_builder_lib import box as raw_box
    box((1.996, 0.14, 1.985), (0, 0, 0.9955), CONC, 0.0)
    bites = {-1: [blob(-0.42, 1.12, 0.40, 0.46, 3, 17), blob(0.60, 0.42, 0.36, 0.30, 8, 15), blob(0.72, 1.66, 0.17, 0.14, 5, 11)],
             1: [blob(0.35, 0.95, 0.46, 0.38, 12, 17), blob(-0.70, 1.55, 0.20, 0.26, 14, 12)]}
    for s in (-1, 1):
        skin = add(raw_box((2.0, 0.030, 1.995), (0, s * 0.088, 1.0005), mat_name=OCHRE, bevel=0.0))
        bitten(skin, bites[s], -0.2 if s < 0 else 0.0, 0.0 if s < 0 else 0.2, OCHRE)
        for cx, cz, rx, rz in ((((-0.42, 1.12, 0.52, 0.60), (0.60, 0.42, 0.40, 0.40), (0.74, 1.66, 0.24, 0.20)) if s < 0 else ((0.35, 0.95, 0.60, 0.50), (-0.70, 1.55, 0.28, 0.36)))):
            x0, x1 = max(-0.985, cx - rx), min(0.985, cx + rx)
            with group((0, 0, 0), (0, 0, 0 if s < 0 else pi)):
                a, b = (x0, x1) if s < 0 else (-x1, -x0)
                _brick_face(a, b, max(0.02, cz - rz), cz + rz, -0.092, int(cz * 10))
    prof([(-0.135, 1.93), (0.135, 1.93), (0.15, 1.97), (0.15, 2.005), (-0.15, 2.005), (-0.15, 1.97)], -1.003, 1.003, LIME)
    _tile_cap(-1.0, 1.0, 2.01, missing={(2, -1), (3, -1), (7, -1), (6, 1), (7, 1), ("r", 1)}, seed=5)
    rng = Random(8)
    for i in range(11):
        x, y = rng.uniform(-0.8, 0.9), -rng.uniform(0.16, 0.42)
        stone((rng.uniform(0.05, 0.13), rng.uniform(0.05, 0.11), 0.035), (x, y, 0.016), OCHRE if i % 3 else BRICK, i, (0, 0, rng.uniform(0, 3)), 1)
    rooftile(0.27, 0.078, (-0.62, -0.34, 0.012), TILE, (0.0, 0.10, 1.1))


def garden_pillar():
    box((0.44, 0.44, 2.29), (0, 0, 1.155), OCHRE, 0.012)
    box((0.49, 0.49, 0.44), (0, 0, 0.22), CONC, 0.015)
    for z, w in ((2.215, 0.50), (2.265, 0.58)):
        box((w, w, 0.06), (0, 0, z), LIME, 0.012)
    for side in range(4):
        with group((0, 0, 0), (0, 0, side * pi / 2)):
            for x in (-0.18, 0.0, 0.18):
                k = 1.0 if x == 0 else 0.62
                rooftile(0.34 * k, 0.083, (x, -0.31 + 0.17 * k, 2.335 + 0.075 * (k - 0.5) * 1.0), TILE, (0.50, 0, 0))
            rooftile(0.42, 0.06, (0.155, -0.155, 2.375), TILE, (0.36, 0, pi / 4))
    with group((0, 0, 0)):
        L_pyr = [(-0.27, -0.27), (0.27, -0.27), (0.27, 0.27), (-0.27, 0.27)]
        from pilot_car import loft
        add(loft([[(x, y, 2.28) for x, y in L_pyr], [(x * 0.12, y * 0.12, 2.445) for x, y in L_pyr]], "Teuladeta", LIME))
    turn([(0.075, 0), (0.06, 0.03), (0.035, 0.05), (0.075, 0.10), (0.082, 0.14), (0.05, 0.19), (0, 0.205)], TILE, (0, 0, 2.43), segs=16)


def _dry(x0, x1, rows, top, seed, d=0.46):
    """Filades de pedra fins a l'alçada que dona `top(x)`; retorna les coronades."""
    rng = Random(seed)
    z = 0.0
    for k in range(rows):
        h = rng.uniform(0.17, 0.215) * (1.12 - 0.05 * k)
        x = x0 + (0.0 if k % 2 else -0.06)
        while x < x1 - 0.03:
            w = rng.uniform(0.20, 0.38)
            if x1 - (x + w) < 0.12:
                w = x1 - x
            a = max(x, x0)
            c = (a + x + w) / 2
            if z + h * 0.7 < top(c):
                dd = (d - 0.028 * k) * rng.uniform(0.95, 1.08)
                stone((x + w - a + 0.012, dd, h + 0.016), (c, rng.uniform(-0.014, 0.014), z + h / 2), ROCK if rng.random() < 0.72 else SAND, rng.randint(0, 999), (rng.uniform(-0.03, 0.03), rng.uniform(-0.05, 0.05), 0))
            x += w
        z += h
    return z


def _rastell(x0, x1, z, seed, top=None):
    """Coronament de lloses de cantell."""
    rng, x = Random(seed), x0
    while x < x1 - 0.02:
        w = min(rng.uniform(0.09, 0.15), x1 - x)
        h = rng.uniform(0.20, 0.27)
        if top is None or top(x):
            stone((w + 0.008, rng.uniform(0.36, 0.43), h), (x + w / 2, rng.uniform(-0.02, 0.02), z + h / 2 - 0.03), ROCK, rng.randint(0, 999), (0, rng.uniform(-0.10, 0.10), 0), 2, 0.30)
        x += w


def dry_wall():
    slab((1.96, 0.24, 0.90), (0, 0, 0.45), "MAT_FnSoil", 0.0)
    z = _dry(-1.0, 1.0, 5, lambda x: 9, 3)
    _rastell(-1.0, 1.0, z, 6)


def dry_wall_end():
    """Final rematat amb pedres cantoneres; empalma per l'extrem de +X."""
    slab((0.85, 0.22, 0.82), (0.55, 0, 0.41), "MAT_FnSoil", 0.0)
    z = _dry(-0.02, 1.0, 5, lambda x: 9, 21)
    rng = Random(4)
    zz = 0.0
    for k in range(4):
        h = z / 4
        w = 0.44 if k % 2 else 0.32
        stone((w, 0.49 - 0.02 * k, h + 0.012), (-0.02 - w / 2 + 0.03 + (0.07 if k % 2 else 0), 0, zz + h / 2), SAND, 50 + k, (0, rng.uniform(-0.02, 0.02), 0), 2, 0.25, 0.06)
        zz += h
    stone((0.66, 0.50, 0.13), (-0.02, 0, z + 0.055), SAND, 71, (0, 0.03, 0.04), 2, 0.25, 0.06)
    _rastell(0.30, 1.0, z, 9)


def dry_wall_fallen():
    slab((0.40, 0.20, 0.52), (-0.75, 0, 0.27), "MAT_FnSoil", 0.0)
    slab((0.30, 0.20, 0.46), (0.81, 0, 0.243), "MAT_FnSoil", 0.0)

    def top(x):
        return 0.26 + 1.35 * abs(x - 0.12) ** 1.15
    z = _dry(-1.0, 1.0, 5, top, 13)
    _rastell(-1.0, 1.0, z, 16, lambda x: x < -0.66 or x > 0.86)
    rng = Random(31)
    for i in range(26):
        x, y = rng.gauss(0.12, 0.42), rng.choice((-1, -1, 1)) * (0.22 + abs(rng.gauss(0, 0.30)))
        s = rng.uniform(0.11, 0.30)
        h = s * rng.uniform(0.45, 0.75)
        lift = max(0.0, 0.16 - abs(abs(y) - 0.2) * 0.5) * rng.random()
        stone((s, s * rng.uniform(0.7, 1.1), h), (x, y, h * 0.44 + lift), ROCK if i % 4 else SAND, 100 + i, (rng.uniform(-0.25, 0.25), rng.uniform(-0.25, 0.25), rng.uniform(0, 3)))
    settle()


def concrete_wall():
    """Plaques prefabricades encaixades en un pal en H, amb filferro d'espines i concertina."""
    x = -1.5
    plan([(x - 0.10, -0.10), (x + 0.10, -0.10), (x + 0.10, -0.045), (x + 0.045, -0.045), (x + 0.045, 0.045), (x + 0.10, 0.045), (x + 0.10, 0.10),
          (x - 0.10, 0.10), (x - 0.10, 0.045), (x - 0.045, 0.045), (x - 0.045, -0.045), (x - 0.10, -0.045)], 0, 2.62, CONC)
    prof([(-0.10, 2.615), (0.10, 2.615), (0.0, 2.68)], x - 0.10, x + 0.10, CONC)
    for i in range(5):
        z = 0.01 + 0.505 * i
        slab((2.905, 0.070, 0.495), (0, 0, z + 0.2475), CONC, 0.014)
        if i in (3, 4):
            for k in range(7):
                slab((0.30, 0.086, 0.30), (-1.20 + 0.40 * k, 0, z + 0.2475), CONC, 0.012)
    # Cantonada menjada amb el ferro a la vista, i una taca de morter.
    for k, zz in enumerate((1.40, 1.32)):
        pipe([(0.9, -0.030, zz), (1.10, -0.052, zz + 0.01), (1.32, -0.050, zz - 0.02), (1.42, -0.032, zz)], 0.006, RUST, 0.05, 6, 3)
    poly(blob(1.15, 1.36, 0.24, 0.11, 6, 15), -0.0385, -0.01, "MAT_RvConcreteDark")
    rod((x, 0, 2.58), (x, -0.30, 2.98), 0.040, IRON, 0.008)
    slab((0.16, 0.012, 0.10), (x, -0.106, 2.52), IRON, 0.003)
    for k, t in enumerate((0.15, 0.55, 0.97)):
        _barbed(-1.5, 1.5, -0.30 * t, 2.58 + 0.40 * t, 0.012, k + 5)
    turns, n = 9, 14
    coil = [(-1.5 + 3.0 * i / (turns * n), 0.02 + 0.225 * cos(tau * i / n), 2.895 + 0.215 * sin(tau * i / n)) for i in range(turns * n + 1)]
    wires([coil], 0.0036, GALV, 4)
    blades = []
    for i in range(0, turns * n, 2):
        a = coil[i]
        blades.append([(a[0] - 0.024, a[1] - 0.004, a[2] + 0.008), (a[0] + 0.024, a[1] + 0.004, a[2] - 0.008)])
    wires(blades, 0.0045, GALV, 3)


# --- Baranes --------------------------------------------------------------------

def balustrade():
    prof([(-0.15, 0), (0.15, 0), (0.15, 0.07), (0.125, 0.09), (0.115, 0.13), (-0.115, 0.13), (-0.125, 0.09), (-0.15, 0.07)], -1.0, 1.0, CONC)
    prof([(-0.10, 0.815), (0.10, 0.815), (0.135, 0.85), (0.15, 0.86), (0.15, 0.905), (0.125, 0.93), (-0.125, 0.93), (-0.15, 0.905), (-0.15, 0.86), (-0.135, 0.85)], -1.0, 1.0, CONC)
    profile = [(0.070, 0.10), (0.070, 0.165), (0.045, 0.18), (0.040, 0.20), (0.055, 0.225), (0.078, 0.29), (0.084, 0.35), (0.070, 0.43), (0.046, 0.53), (0.036, 0.62), (0.038, 0.665), (0.056, 0.685), (0.040, 0.705), (0.042, 0.73), (0.068, 0.755), (0.070, 0.83)]
    for i in range(8):
        turn(profile, CONC, (-0.75 + 0.2175 * i, 0, 0), segs=16, angle=50)
    box((0.27, 0.27, 0.98), (-1.0, 0, 0.49), CONC, 0.008)
    box((0.35, 0.35, 0.16), (-1.0, 0, 0.08), CONC, 0.012)
    box((0.31, 0.31, 0.035), (-1.0, 0, 0.175), CONC, 0.010)
    box((0.31, 0.31, 0.04), (-1.0, 0, 0.955), CONC, 0.010)
    box((0.37, 0.37, 0.06), (-1.0, 0, 1.005), CONC, 0.014)
    for s in (-1, 1):
        box((0.17, 0.02, 0.56), (-1.0, s * 0.130, 0.53), CONC, 0.008)
        box((0.09, 0.02, 0.46), (-1.0, s * 0.136, 0.53), CONC, 0.008)


def stair_railing():
    """Barana per a 8 graons de 28 x 17,5 cm: puja cap a +X i s'obre en voluta."""
    run, rise, n = 0.28, 0.175, 8
    k = rise / run
    x0 = -run * n / 2

    def at(x):
        return (x - x0) * k
    for i in range(n):
        x = x0 + run * (i + 0.5)
        z = rise * (i + 1)
        for j, dx in enumerate((-0.07, 0.07)):
            xx = x + dx
            top = at(xx) + 0.99
            if j == 0:
                rod((xx, 0, z - 0.175), (xx, 0, top), 0.016, IRON)
                m = (z + top) / 2
                paths = []
                for a in range(4):
                    paths.append([(xx + 0.034 * sin(pi * t / 10) * cos(tau * a / 4 + t * 0.32), 0.034 * sin(pi * t / 10) * sin(tau * a / 4 + t * 0.32), m - 0.13 + 0.026 * t) for t in range(11)])
                wires(paths, 0.0045, IRON, 5)
                for s in (-1, 1):
                    slab((0.03, 0.03, 0.022), (xx, 0, m + s * 0.135), IRON, 0.004)
            else:
                rod((xx, 0, z - 0.175), (xx, 0, top), 0.016, IRON)
                scroll_s(xx + 0.013, z + 0.16, xx + 0.013, z + 0.52, 0.036, IRON, 0.013, 0.006, 0, -1, 11)
            turn([(0.026, 0), (0.024, 0.012), (0.012, 0.028), (0.0, 0.03)], IRON, (xx, 0, z - 0.176), segs=10)
    rod((x0 - 0.02, 0, 0.985), (x0 + run * n, 0, at(x0 + run * n) + 0.985), 0.010, IRON, 0.036)
    # Passamans de fusta amb voluta d'arrencada
    path = [(q[0] - 0.09 + x0, q[1], 0.985 + 0.0) for q in reversed(spiral(0, 0.085, 0.085, -pi / 2, -1.1, 18, 0.18))]
    path = [(x0 - 0.09 + 0.085 * (1 - 0.8 * (1 - t / 16)) * sin(tau * 1.0 * t / 16), 0.085 - 0.085 * (1 - 0.8 * (1 - t / 16)) * cos(tau * t / 16), 0.995) for t in range(17)]
    path += [(x0 - 0.02, 0, 0.997), (x0 + 0.04, 0, 1.03), (x0 + run * n, 0, at(x0 + run * n) + 1.005)]
    pipe(path, 0.026, "MAT_FnWalnut", 0.03, 12, 2)
    turn([(0.075, 0), (0.075, 0.02), (0.035, 0.05), (0.030, 0.30), (0.045, 0.34), (0.030, 0.38), (0.026, 0.92), (0.045, 0.955), (0.05, 0.972), (0, 0.973)], IRON, (x0 - 0.09, 0.075, 0), segs=16)


def balcony_railing():
    """Barana ventruda: els barrots fan panxa cap al carrer."""
    n = 14
    for i in range(n):
        x = -1.0 + 2.0 * (i + 0.5) / n
        pipe([(x, 0.0, 0.05), (x, -0.02, 0.10), (x, -0.155, 0.20), (x, -0.165, 0.34), (x, -0.03, 0.60), (x, 0.0, 0.72), (x, 0.0, 1.0)], 0.0075, IRON, 0.10, 6, 3)
        turn([(0.008, -0.022), (0.017, -0.010), (0.012, 0.0), (0.017, 0.010), (0.008, 0.022)], "MAT_FnBrass" if i % 2 else IRON, (x, 0, 0.80), segs=10)
    for z, t in ((0.05, 0.022), (0.90, 0.016), (1.0, 0.018)):
        rod((-1.0, 0, z), (1.0, 0, z), t, IRON, 0.034)
    prof([(-0.032, 1.007), (0.032, 1.007), (0.030, 1.026), (0.012, 1.040), (-0.012, 1.040), (-0.030, 1.026)], -1.0, 1.0, IRON)
    for i in range(n + 1):
        if 0 < i < n:
            strap(circle(-1.0 + 2.0 * i / n, 0.95, 0.040, 12), 0.012, 0.007, IRON, 0, True)
    x = -1.0
    rod((x, 0, 0.0), (x, 0, 1.06), 0.034, IRON)
    slab((0.09, 0.09, 0.014), (x, 0, 0.007), IRON, 0.003)
    turn([(0.030, 0), (0.030, 0.01), (0.014, 0.022), (0.014, 0.032), (0.036, 0.06), (0.040, 0.075), (0.032, 0.10), (0.010, 0.115), (0, 0.118)], "MAT_FnBrass", (x, 0, 1.058), segs=18)


T = "terra"
ASSETS = {
    "RV_FenceWrought": (fence_wrought, "Tanca de ferro forjat sobre sòcol de pedra; tram de 2 m d'eix a eix, pilar a -X", T, ["jardí", "mansió", "cementiri", "tanca"]),
    "RV_FenceWroughtCorner": (fence_corner, "Pilar de pedra de cantonada amb 1 m de reixa forjada cap a +X i cap al darrere (+Y)", T, ["jardí", "mansió", "cementiri", "tanca"]),
    "RV_GateWrought": (gate_wrought, "Portalada de ferro forjat amb pilars i gerros, dues fulles obertes; 2,2 m de pas, 2,8 m entre eixos", T, ["jardí", "mansió", "cementiri", "porta"]),
    "RV_FenceChain": (fence_chain, "Tanca de simple torsió amb espines; tram de 3 m d'eix a eix, pal a -X", T, ["fàbrica", "solar", "carretera", "tanca"]),
    "RV_FenceChainTorn": (fence_chain_torn, "Tanca de simple torsió tallada i caiguda; tram de 3 m d'eix a eix, pal a -X", T, ["fàbrica", "solar", "carretera", "tanca", "trencat"]),
    "RV_GateChain": (gate_chain, "Porta de tub i malla mig oberta amb els dos pals; 1,2 m de pas, 1,32 m entre eixos", T, ["fàbrica", "solar", "porta"]),
    "RV_FencePicket": (fence_picket, "Tanca de llistons blancs; tram de 2 m d'eix a eix, pal a -X", T, ["casa", "jardí", "camp", "tanca"]),
    "RV_FencePicketBroken": (fence_picket_broken, "Tanca de llistons trencada i caiguda; tram de 2 m d'eix a eix, pal a -X", T, ["casa", "jardí", "camp", "tanca", "trencat"]),
    "RV_GatePicket": (gate_picket, "Portella de llistons entreoberta amb els dos pals; 1,1 m de pas, 1,2 m entre eixos", T, ["casa", "jardí", "camp", "porta"]),
    "RV_FenceTin": (fence_tin, "Tanca de xapes ondulades reaprofitades; tram de 3 m d'eix a eix, tronc a -X", T, ["campament", "solar", "barraca", "tanca"]),
    "RV_GardenWall": (garden_wall, "Tàpia enguixada amb coronament de teula; tram de 2 m, sense pilar", T, ["casa", "pati", "carrer", "mur"]),
    "RV_GardenWallWorn": (garden_wall_worn, "Tàpia escrostonada amb el maó a la vista; tram de 2 m, sense pilar", T, ["casa", "pati", "carrer", "mur", "trencat"]),
    "RV_GardenWallPillar": (garden_pillar, "Pilar de tàpia de 0,44 m amb teuladeta, per a finals i cantonades", T, ["casa", "pati", "carrer", "mur"]),
    "RV_DryStoneWall": (dry_wall, "Mur de pedra seca amb rastell; tram de 2 m", T, ["camp", "ranxo", "bosc", "mur"]),
    "RV_DryStoneWallEnd": (dry_wall_end, "Final de mur de pedra seca; empalma per +X (x = 1)", T, ["camp", "ranxo", "bosc", "mur"]),
    "RV_DryStoneWallFallen": (dry_wall_fallen, "Mur de pedra seca esfondrat, es pot saltar; tram de 2 m", T, ["camp", "ranxo", "bosc", "mur", "trencat"]),
    "RV_ConcreteWallWire": (concrete_wall, "Mur de plaques de formigó amb filferro i concertina; tram de 3 m d'eix a eix, pal a -X", T, ["fàbrica", "búnker", "militar", "mur"]),
    "RV_Balustrade": (balustrade, "Barana de formigó amb balustres; tram de 2 m d'eix a eix, pedestal a -X", T, ["passeig", "mansió", "terrassa", "barana"]),
    "RV_StairRailing": (stair_railing, "Barana de ferro d'escala amb voluta: 8 graons de 28 x 17,5 cm, puja cap a +X", T, ["escala", "mansió", "ajuntament", "barana"]),
    "RV_BalconyRailing": (balcony_railing, "Barana ventruda de balcó; tram de 2 m d'eix a eix, muntant a -X", T, ["casa", "façana", "balcó", "barana"]),
}
