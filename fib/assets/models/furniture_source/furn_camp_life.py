"""Camp dels Vàndalos: tendes, laboratori, foguera, clos, gàbia, trofeus i tron."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector, noise

import mansion_builder_lib as L
from furn_beach import barrel
from furn_bones import long_bone, mound, skull, vertebra
from furn_camp import (BARK, BLACK, BLUE, DARK, GREEN, IRON, RED, ROPE, RUST, SHEET, WHITE, WOOD, board, camp, centre, chain, lash, log, rag, rock, tin, tyre)
from furn_lib import add, ball, bar, box, cushion, cyl, group, pipe, ring, sheet, turn
from pilot_car import loft

TARP, PATCH, TARP_D = "MAT_CampTarp", "MAT_CampTarpPatch", "MAT_CampTarpDark"
GLASS, GOO, AMBER, COPPER, PAPER = "MAT_DrugGlass", "MAT_DrugResidue", "MAT_FnGlassAmber", "MAT_FnCopper", "MAT_FnPaperOld"
BONE = "MAT_VandalBone"


# --- Tenda -----------------------------------------------------------------------

def tent():
    """Tenda militar de lona apedaçada: carener, parets, faldons i vents."""
    X, Y, H, E = 2.18, 2.0, 2.62, 1.52
    for y in (-Y, Y):
        log((0, y, -0.05), (0, y, H + 0.10), 0.052, 0.046, int(y) + 5, WOOD, segs=9, n=5, bow=0.004)
        for s in (-1, 1):
            log((s * X, y, -0.05), (s * X, y, E + 0.06), 0.042, 0.038, int(y) + 9 + s, WOOD, segs=8, n=4, bow=0.004)
    log((0, -Y - 0.18, H + 0.02), (0, Y + 0.18, H + 0.02), 0.048, 0.042, 3, WOOD, segs=9, n=6, bow=0.004)

    def roof(s):
        def fn(u, v):
            y = (u * 2 - 1) * (Y + 0.14)
            sag = 0.12 * sin(pi * u) * sin(pi * min(1, v)) + 0.05 * sin(pi * u) * (1 - v)
            ruck = 0.020 * sin(u * 23 + s) * v * v + 0.030 * noise.noise(Vector((u * 5, v * 4, s * 3)))
            return Vector((s * (X + 0.16) * v, y, H + 0.085 + (E - H) * v - sag + ruck))
        return fn
    for s in (-1, 1):
        sheet(roof(s), 34, 16, 0.008, TARP)
        # Pedaços cosits, un dit per sobre de la lona.
        for (u0, u1, v0, v1), m in ((((0.12, 0.38, 0.30, 0.72), PATCH), ((0.60, 0.84, 0.52, 0.94), TARP_D)) if s < 0 else (((0.44, 0.74, 0.16, 0.55), TARP_D), ((0.10, 0.30, 0.58, 0.92), PATCH))):
            f = roof(s)
            sheet(lambda u, v, f=f, a=u0, b=u1, c=v0, d=v1: f(a + (b - a) * u + 0.008 * sin(v * 9), c + (d - c) * v) + Vector((s * 0.006, 0, 0.012)), 10, 7, 0.006, m)
            for t in range(9):
                for v in (v0, v1):
                    q = f(u0 + (u1 - u0) * (t + 0.5) / 9, v) + Vector((s * 0.009, 0, 0.019))
                    pipe([q + Vector((-0.016 * s, 0.006, 0.006)), q + Vector((0.016 * s, -0.006, -0.006))], 0.003, ROPE, 0, 4, 1)

        def valance(u, v, s=s):
            q = roof(s)(u, 1.0)
            return q + Vector((s * (0.012 + 0.025 * v * sin(u * 31)), 0, -0.20 * v * (1 - 0.25 * abs(sin(u * 17)))))
        sheet(valance, 40, 3, 0.006, TARP)

    # Paret de llevant caiguda i la de ponent enrotllada; darrere, el frontó.
    def east(u, v):
        return Vector((X + 0.05 + 0.10 * v + 0.05 * sin(u * 19) * v, (u * 2 - 1) * Y, (E - 0.02) * (1 - v) + 0.01 * noise.noise(Vector((u * 9, v, 2)))))
    sheet(east, 30, 8, 0.008, TARP_D)
    pipe([(-X - 0.09, -Y, E - 0.12), (-X - 0.11, 0, E - 0.17), (-X - 0.09, Y, E - 0.12)], 0.075, TARP_D, 0.6, 12, 6)
    for y in (-1.4, 0.0, 1.4):
        ring(0.082, 0.010, (-X - 0.10, y, E - 0.15), ROPE, (pi / 2, 0, 0), 12, 5)

    def gable(u, v):
        x = (u * 2 - 1) * X
        top = H + 0.04 + (E - H) * abs(x) / X
        return Vector((x, Y + 0.03 + 0.05 * sin(u * 21) * v + 0.06 * v, top * (1 - v) + 0.004))
    sheet(gable, 32, 10, 0.008, TARP)

    for s in (-1, 1):
        def flap(u, v, s=s):
            x = s * (X - 0.02 - (X * 0.86) * u * (1 - 0.78 * sin(min(1, v * 1.5) * pi / 2)))
            top = H + 0.02 + (E - H) * abs(X - X * 0.86 * u) / X
            return Vector((x, -Y - 0.03 - 0.06 * abs(sin(u * 11)) * v, top * (1 - v) + 0.02))
        sheet(flap, 14, 12, 0.007, PATCH if s < 0 else TARP_D)
        ring(0.13, 0.012, (s * (X - 0.12), -Y - 0.06, 0.86), ROPE, (0.1, 0, 0), 14, 5)
        for y in (-Y, 0, Y):
            e = (s * (X + 0.90), y * 1.12, 0.05)
            pipe([(s * (X + 0.15), y, E + 0.05), e], 0.009, ROPE, 0, 5, 1)
            log((e[0] - s * 0.05, e[1], -0.05), (e[0] + s * 0.05, e[1], 0.22), 0.022, 0.018, int(y) + s, WOOD, segs=7, n=2)
    # A dins: jaç, caixa, llum i botes.
    cushion((0.92, 1.90, 0.17), (-1.25, 0.72, 0.095), "MAT_FnTicking", 0.3, wrinkle=0.013, r=0.05, seed=2)
    cushion((1.00, 1.15, 0.07), (-1.22, 0.42, 0.215), "MAT_FnBlanket", 0.6, wrinkle=0.024, r=0.028, seed=6)
    cushion((0.52, 0.34, 0.13), (-1.25, 1.48, 0.235), "MAT_FnLinen", 0.7, wrinkle=0.014, r=0.05, seed=4)
    with group((1.42, 1.28, 0), (0, 0, 0.15)):
        _box(0.80, 0.52, 0.44, 5, True)
        turn([(0, 0), (0.032, 0), (0.034, 0.10), (0.028, 0.16), (0, 0.165)], "MAT_FnGesso", (0.18, 0.03, 0.47), segs=12)
        turn([(0, 0), (0.05, 0), (0.05, 0.12), (0.044, 0.125), (0.044, 0.01), (0, 0.01)], RUST, (-0.10, -0.06, 0.47), segs=14)
    for i in range(5):
        cyl(0.030, 1.5, (1.5 - 0.07 * (i % 3), -0.1, 0.05 + 0.062 * (i // 3)), DARK, (pi / 2, 0, 0.03 * i), 8)
    centre()


def _box(w, d, h, seed, lid):
    """Caixa de fusta de munició: posts, llistons, tapa i nanses de corda."""
    rng = random.Random(seed)
    for y in (-1, 1):
        for i in range(3):
            board((-w / 2, y * d / 2, h * (i + 0.5) / 3), (w / 2, y * d / 2, h * (i + 0.5) / 3), h / 3 - 0.006, 0.020, (0, y, 0), seed * 9 + i, WOOD, 0.004)
        for x in (-w / 2 + 0.09, w / 2 - 0.09):
            box((0.075, 0.020, h), (x, y * (d / 2 + 0.019), h / 2), DARK, 0.004)
    for x in (-1, 1):
        for i in range(3):
            board((x * (w / 2 - 0.013), -d / 2 + 0.012, h * (i + 0.5) / 3), (x * (w / 2 - 0.013), d / 2 - 0.012, h * (i + 0.5) / 3), h / 3 - 0.006, 0.020, (x, 0, 0), seed * 7 + i, WOOD, 0.0)
        pipe([(x * (w / 2 + 0.004), -0.11, h * 0.66), (x * (w / 2 + 0.05), -0.08, h * 0.55), (x * (w / 2 + 0.05), 0.08, h * 0.55), (x * (w / 2 + 0.004), 0.11, h * 0.66)], 0.011, ROPE, 0.04, 6, 3)
    box((w - 0.03, d - 0.03, 0.02), (0, 0, 0.022), DARK, 0.0)
    if lid:
        for i in range(3):
            board((-w / 2 - 0.02, -d / 2 + d * (i + 0.5) / 3, h + 0.012), (w / 2 + 0.02, -d / 2 + d * (i + 0.5) / 3, h + 0.012 + rng.uniform(0, 0.004)), d / 3 - 0.004, 0.022, (0, 0, 1), seed * 5 + i, WOOD, 0.006)


# --- Laboratori -------------------------------------------------------------------

def flask(x, y, z, r, h, fill=0.45, mat=GLASS, cork=True):
    """Matràs de vidre amb el líquid a dins."""
    turn([(0, 0.0), (r * 0.80, 0), (r, h * 0.08), (r * 0.96, h * 0.26), (r * 0.55, h * 0.56), (r * 0.26, h * 0.70), (r * 0.24, h * 0.95), (r * 0.32, h), (r * 0.18, h)], mat, (x, y, z), segs=18)
    turn([(0, 0.006), (r * 0.76, 0.006), (r * 0.93, h * 0.09), (r * (0.96 - fill * 0.5), h * fill), (0, h * fill)], GOO, (x, y, z), segs=14)
    if cork:
        turn([(0, h * 0.93), (r * 0.17, h * 0.93), (r * 0.22, h * 1.07), (0, h * 1.07)], "MAT_FnCork", (x, y, z), segs=10)


def jar(x, y, z, r, h, seed):
    k = seed % 4
    if k == 0:
        flask(x, y, z, r, h, 0.35)
    elif k == 1:
        turn([(0, 0), (r * 0.9, 0), (r * 0.95, h * 0.08), (r * 0.95, h * 0.62), (r * 0.45, h * 0.76), (r * 0.40, h * 0.92), (0, h * 0.92)], AMBER, (x, y, z), segs=14)
        cyl(r * 0.45, h * 0.09, (x, y, z + h * 0.95), "MAT_FnBakelite", segs=10)
        cyl(r * 0.965, h * 0.26, (x, y, z + h * 0.34), PAPER, segs=14)
    elif k == 2:
        turn([(0, 0), (r, 0), (r, h * 0.7), (r * 0.94, h * 0.72), (r * 0.94, h * 0.01), (0, h * 0.01)], RUST, (x, y, z), segs=14)
    else:
        turn([(0, 0), (r * 0.9, 0), (r, h * 0.1), (r, h * 0.7), (r * 0.72, h * 0.8), (0, h * 0.8)], "MAT_FnPlastic", (x, y, z), segs=14)
        cyl(r * 0.78, h * 0.10, (x, y, z + h * 0.82), RUST, segs=12)


def drug_shack():
    """Cobert de xapa reaprofitada, obert pel davant: lleixes, llitera i bidó."""
    rng = random.Random(210)
    X, Y, F, B_ = 2.72, 1.70, 2.98, 2.52
    for s in (-1, 1):
        for y, h in ((-Y, F), (Y, B_)):
            log((s * X, y, -0.06), (s * X, y, h + 0.02), 0.098, 0.085, int(s * 3 + y * 5), segs=11, n=7, bow=0.008)
    for y, h in ((-Y, F + 0.07), (Y, B_ + 0.07)):
        log((-3.02, y, h), (3.02, y, h), 0.080, 0.072, int(h * 9), DARK, segs=10, n=8, bow=0.004)
    for x in (-X, 0.0, X):
        log((x, -2.02, F + 0.23), (x, 2.02, B_ + 0.13), 0.058, 0.052, int(x) + 40, DARK, segs=9, n=5, bow=0.004)
    slope = 0.129
    for i in range(6):
        x = -2.60 + 1.04 * i
        tin(1.13, 4.25, (x, 0.03 * (i % 2), (F + B_) / 2 + 0.262 + 0.011 * (i % 2)), (pi / 2 - slope, 0, rng.uniform(-0.012, 0.012)), (SHEET, SHEET, WHITE, SHEET, GREEN, SHEET)[i], 2 * i, 0.012, 0.10, 0.04)
    for p in ((-1.7, 0.7), (0.9, -0.9), (2.2, 1.0)):
        rock(0.28, (p[0], p[1], (F + B_) / 2 + 0.36 - p[1] * slope), int(p[0] * 9))
    # Parets: el fons, tota la dreta i mitja esquerra.
    for i in range(5):
        tin(1.22, 2.42, (-2.26 + 1.13 * i, 1.83 + 0.012 * (i % 2), 1.22), (0, rng.uniform(-0.012, 0.012), 0), (SHEET, BLUE, SHEET, SHEET, GREEN)[i], i * 2 + 1, 0.011, 0.10, 0.05)
    for i in range(3):
        tin(1.24, 2.40 + 0.12 * (2 - i), (2.86 + 0.012 * (i % 2), -1.12 + 1.16 * i, 1.22 + 0.05 * (2 - i)), (0, rng.uniform(-0.012, 0.012), pi / 2), (SHEET, WHITE, SHEET)[i], i * 2, 0.011, 0.10, 0.05)
    for i in range(6):
        board((-2.86, 0.30, 0.20 + 0.37 * i), (-2.86, 1.86, 0.20 + 0.37 * i + rng.uniform(-0.02, 0.02)), 0.34, 0.030, (-1, 0, 0), 60 + i, WOOD if i % 3 else DARK)
    for z in (0.8, 2.0):
        bar((-2.6, 1.755, z), (2.6, 1.755, z), 0.05, 0.08, DARK, 0.006)
    # Lleixes amb pots.
    for z in (0.92, 1.42, 1.90):
        board((-0.95, 1.52, z), (1.35, 1.52, z), 0.36, 0.034, (0, 0, 1), int(z * 20), WOOD, 0.008)
        for x in (-0.80, 0.2, 1.20):
            bar((x, 1.70, z - 0.24), (x, 1.40, z - 0.02), 0.035, 0.035, DARK, 0.004)
        for i in range(8):
            r = rng.uniform(0.045, 0.080)
            jar(-0.82 + 0.28 * i + rng.uniform(-0.03, 0.03), 1.52 + rng.uniform(-0.05, 0.05), z + 0.0175, r, rng.uniform(0.18, 0.30), rng.randrange(9))
    # Llitera de palets.
    for y in (-0.55, 0.45, 1.35):
        box((0.86, 0.10, 0.34), (-2.18, y, 0.17), DARK, 0.008)
    for i in range(6):
        board((-2.56 + 0.15 * i, -0.72, 0.352), (-2.56 + 0.15 * i, 1.52, 0.352), 0.135, 0.024, (0, 0, 1), 80 + i, WOOD, 0.02)
    cushion((0.80, 1.95, 0.15), (-2.18, 0.42, 0.44), "MAT_FnTicking", 0.3, wrinkle=0.012, r=0.05, seed=9)
    cushion((0.88, 1.10, 0.07), (-2.16, 0.02, 0.545), "MAT_FnBlanket", 0.6, wrinkle=0.022, r=0.028, seed=3)
    # Bombeta verda penjada d'un cable i bidons.
    pipe([(0.45, -1.68, F - 0.02), (0.45, -1.2, 2.86), (0.45, -0.45, 2.66), (0.45, -0.45, 2.38)], 0.006, "MAT_FnRubber", 0.15, 5, 3)
    turn([(0, 0.13), (0.035, 0.12), (0.045, 0.07), (0.19, -0.02), (0.196, -0.03), (0.175, -0.022), (0.03, 0.06), (0, 0.06)], "MAT_FnEnamelGreen", (0.45, -0.45, 2.27), segs=22)
    ball(0.045, (0.45, -0.45, 2.265), GOO, (1, 1, 1.3), 12)
    with group((2.30, 1.25, 0)):
        barrel(RUST)()
    with group((2.34, 0.45, 0), (0, 0, 1.0)):
        _box(0.66, 0.46, 0.40, 3, True)
    rag((-2.90, -1.50, 2.62), (-2.90, 0.10, 2.50), 1.65, BLACK, 9, (-1, 0, 0), nu=26, nv=12)
    rag((-2.35, -1.83, F + 0.02), (-1.70, -1.83, F + 0.02), 0.62, RED, 3)
    rag((1.75, -1.83, F + 0.02), (2.40, -1.83, F + 0.02), 0.50, BLACK, 5)
    centre()


def drug_still():
    """Alambí d'aram sobre un fogó de bidó, colze, serpentí en bóta i bombona."""
    for i in range(5):
        board((-0.78, -0.42 + 0.21 * i, 0.085), (0.80, -0.42 + 0.21 * i, 0.085), 0.195, 0.032, (0, 0, 1), i, WOOD, 0.03)
    for x in (-0.6, 0.0, 0.6):
        bar((x, -0.52, 0.034), (x, 0.52, 0.034), 0.09, 0.068, DARK, 0.006)
    z = 0.101
    turn([(0, 0), (0.29, 0), (0.30, 0.02), (0.30, 0.17), (0.312, 0.185), (0.30, 0.20), (0.30, 0.42), (0.315, 0.44), (0.27, 0.44), (0, 0.42)], RUST, (-0.15, 0.08, z), segs=28)
    box((0.22, 0.05, 0.16), (-0.15, -0.215, z + 0.13), "MAT_FnShadow", 0.02)
    box((0.17, 0.02, 0.07), (-0.15, -0.235, z + 0.10), "MAT_Ember", 0.01)
    with group((-0.27, -0.245, z + 0.13), (0, 0, -1.9)):
        box((0.23, 0.012, 0.18), (0.115, 0, 0), RUST, 0.004)
    turn([(0, 0.0), (0.24, 0.0), (0.285, 0.06), (0.30, 0.18), (0.27, 0.32), (0.17, 0.41), (0.105, 0.44), (0.118, 0.45), (0.118, 0.475), (0.095, 0.49), (0.10, 0.60), (0.155, 0.68), (0.165, 0.76), (0.12, 0.86), (0.05, 0.92), (0, 0.925)], COPPER, (-0.15, 0.08, z + 0.44), segs=30, smooth=3)
    for h in (0.10, 0.27):
        ring(0.295 if h < 0.2 else 0.288, 0.008, (-0.15, 0.08, z + 0.44 + h), COPPER, a=30, b=6)
    pipe([(-0.15, 0.08, z + 1.33), (-0.13, 0.08, z + 1.62), (0.18, 0.06, z + 1.66), (0.46, 0.04, z + 1.34), (0.47, 0.04, z + 0.92)], 0.035, COPPER, 0.18, 12, 7, 0.018)
    # Bóta de refrigeració amb el serpentí a dins.
    rows = []
    for i in range(9):
        t = i / 8
        rows.append((0.235 + 0.035 * sin(pi * t), 0.62 * t))
    turn([(0, 0.01)] + rows + [(0.215, 0.62), (0.215, 0.50), (0, 0.50)], "MAT_FnOak", (0.47, 0.04, z + 0.05), segs=24, angle=30)
    for h in (0.08, 0.30, 0.54):
        ring(0.243 + 0.035 * sin(pi * h / 0.62), 0.008, (0.47, 0.04, z + 0.05 + h), RUST, a=26, b=5)
    cyl(0.212, 0.01, (0.47, 0.04, z + 0.60), "MAT_FnGlassGreen", segs=22)
    pipe([(0.47 + 0.15 * cos(tau * i / 12), 0.04 + 0.15 * sin(tau * i / 12), z + 0.66 - 0.0032 * i) for i in range(26)], 0.012, COPPER, 0.0, 7, 1)
    pipe([(0.62, -0.20, z + 0.24), (0.68, -0.30, z + 0.23), (0.67, -0.33, z + 0.12)], 0.011, COPPER, 0.03, 7, 3)
    flask(0.66, -0.35, z - 0.0, 0.095, 0.26, 0.40, cork=False)
    # Bombona, goma i garrafes.
    turn([(0, 0.0), (0.11, 0.0), (0.135, 0.03), (0.14, 0.10), (0.14, 0.62), (0.12, 0.72), (0.05, 0.78), (0.035, 0.84), (0, 0.84)], "MAT_FuelBlue", (-0.64, 0.02, z), segs=22, smooth=2)
    ring(0.055, 0.010, (-0.64, 0.02, z + 0.86), "MAT_FnBrass", a=14, b=5)
    pipe([(-0.60, 0.02, z + 0.82), (-0.46, -0.16, z + 0.74), (-0.50, -0.30, z + 0.10), (-0.36, -0.26, z + 0.05)], 0.011, "MAT_FnRubber", 0.12, 7, 4)
    turn([(0, 0), (0.115, 0), (0.135, 0.04), (0.135, 0.18), (0.09, 0.27), (0.035, 0.32), (0.035, 0.38), (0, 0.38)], AMBER, (-0.60, -0.36, z), segs=18)
    turn([(0, 0.37), (0.030, 0.37), (0.036, 0.41), (0, 0.41)], "MAT_FnCork", (-0.60, -0.36, z), segs=10)
    centre()


def drug_table():
    """Taula de cavallets amb matrassos, balança, morter, gresol i papers."""
    rng = random.Random(4)
    for i in range(5):
        board((-0.99, -0.34 + 0.17 * i, 0.86), (0.99, -0.34 + 0.17 * i, 0.86 + rng.uniform(-0.002, 0.002)), 0.166, 0.038, (0, 0, 1), i + 3, WOOD, 0.025)
    for x in (-0.72, 0.72):
        for y in (-1, 1):
            bar((x - 0.10, y * 0.40, 0.0), (x, y * 0.10, 0.84), 0.055, 0.055, DARK, 0.006)
        bar((x, -0.40, 0.815), (x, 0.40, 0.815), 0.07, 0.055, DARK, 0.006)
        bar((x - 0.055, -0.27, 0.36), (x - 0.055, 0.27, 0.36), 0.045, 0.045, DARK, 0.005)
    bar((-0.77, 0.0, 0.36), (0.67, 0.0, 0.36), 0.045, 0.045, DARK, 0.005)
    T = 0.881
    flask(-0.72, 0.12, T, 0.115, 0.32, 0.5)
    flask(-0.46, 0.20, T, 0.075, 0.21, 0.35)
    flask(-0.50, -0.14, T, 0.060, 0.16, 0.55, cork=False)
    # Suport amb matràs damunt d'un cremador.
    for q in (0.3, 2.4, 4.5):
        pipe([(-0.12 + 0.085 * cos(q), 0.10 + 0.085 * sin(q), T), (-0.12 + 0.060 * cos(q), 0.10 + 0.060 * sin(q), T + 0.17)], 0.005, IRON, 0, 6, 1)
    ring(0.064, 0.006, (-0.12, 0.10, T + 0.172), IRON, a=18, b=5)
    turn([(0, 0), (0.045, 0), (0.045, 0.045), (0.015, 0.06), (0.012, 0.085), (0, 0.085)], "MAT_FnBrass", (-0.12, 0.10, T), segs=14)
    flask(-0.12, 0.10, T + 0.178, 0.085, 0.22, 0.45, cork=False)
    pipe([(-0.12, 0.10, T + 0.38), (-0.08, 0.10, T + 0.50), (0.10, 0.12, T + 0.48), (0.16, 0.14, T + 0.20)], 0.008, GLASS, 0.07, 7, 4)
    flask(0.16, 0.14, T, 0.055, 0.19, 0.3, cork=False)
    # Balança de plats.
    turn([(0, 0), (0.09, 0), (0.09, 0.012), (0.03, 0.022), (0.010, 0.05), (0.009, 0.30), (0.016, 0.31), (0, 0.32)], "MAT_FnBrass", (0.44, 0.10, T), segs=16)
    bar((0.27, 0.10, T + 0.285), (0.61, 0.10, T + 0.315), 0.008, 0.014, "MAT_FnBrass", 0.002)
    for x, z in ((0.27, 0.285), (0.61, 0.315)):
        for q in (0, tau / 3, 2 * tau / 3):
            pipe([(x, 0.10, T + z), (x + 0.055 * cos(q), 0.10 + 0.055 * sin(q), T + z - 0.17)], 0.0018, "MAT_FnBrass", 0, 4, 1)
        turn([(0, 0), (0.03, 0.002), (0.062, 0.014), (0.062, 0.017), (0.03, 0.005), (0, 0.003)], "MAT_FnBrass", (x, 0.10, T + z - 0.182), segs=16)
    mound(0.030, 0.030, 0.016, GOO, 3, n=12, rows=4)
    from furn_lib import P
    from mathutils import Matrix
    P[-1].matrix_world = Matrix.Translation((0.27, 0.10, T + 0.112)) @ P[-1].matrix_world
    # Morter, pots i papers.
    turn([(0, 0), (0.055, 0), (0.058, 0.012), (0.05, 0.02), (0.078, 0.085), (0.084, 0.09), (0.072, 0.088), (0.05, 0.035), (0, 0.03)], "MAT_FnGesso", (0.80, -0.10, T), segs=20)
    pipe([(0.79, -0.09, T + 0.04), (0.87, -0.05, T + 0.17)], 0.011, "MAT_FnGesso", 0, 8, 1, 0.016)
    for i, (x, y) in enumerate(((0.80, 0.22), (0.68, 0.26), (0.90, 0.10))):
        jar(x, y, T, 0.045, 0.15, i + 1)
    for i in range(6):
        with group((rng.uniform(-0.3, 0.65), rng.uniform(-0.32, -0.12), T + 0.001 + 0.0015 * i), (0, 0, rng.uniform(-0.9, 0.9))):
            sheet(lambda u, v, i=i: Vector(((u - 0.5) * 0.20, (v - 0.5) * 0.14, 0.012 * max(0, u - 0.7) * (i % 3) * 3)), 5, 1, 0.0008, PAPER)
    for i in range(4):
        syringe(0.05 + 0.13 * i, -0.24 + 0.03 * (i % 2), T + 0.012, rng.uniform(0, 3))
    with group((-0.30, 0.02, 0)):
        _box(0.52, 0.40, 0.30, 2, False)
    for i in range(5):
        jar(-0.46 + 0.08 * i, 0.02 + 0.06 * (i % 2), 0.034, 0.038, 0.33, i)
    turn([(0, 0), (0.12, 0), (0.145, 0.30), (0.150, 0.305), (0.138, 0.30), (0.115, 0.01), (0, 0.01)], "MAT_FnZinc", (0.35, -0.02, 0.0), segs=20)
    centre()


def syringe(x, y, z, a):
    with group((x, y, z), (0, pi / 2, a)):
        turn([(0, -0.045), (0.0085, -0.045), (0.0085, 0.035), (0.003, 0.042), (0, 0.042)], GLASS, segs=9)
        turn([(0, -0.075), (0.008, -0.075), (0.008, -0.072), (0.003, -0.071), (0.003, -0.02), (0.0075, -0.019), (0.0075, -0.012), (0, -0.012)], "MAT_FnPlastic", segs=8)
        turn([(0, 0.041), (0.0012, 0.041), (0.0008, 0.085), (0, 0.086)], "MAT_FnSteel", segs=5)
        cyl(0.012, 0.002, (0, 0, -0.045), "MAT_FnPlastic", segs=9)


def drug_scatter():
    """Restes per terra: ampolles buides, vials, xeringues, blísters i embolcalls."""
    rng = random.Random(77)

    def spot():
        q, r = rng.uniform(0, tau), rng.random() ** 0.6
        return r * 0.86 * cos(q), r * 0.54 * sin(q)
    for i in range(6):
        x, y = spot()
        r = rng.uniform(0.028, 0.038)
        with group((x, y, r), (pi / 2, 0, rng.uniform(0, tau)) if i else (0, 0, 0)):
            z = -r if i == 0 else -0.09
            turn([(0, z), (r, z), (r, z + 0.12), (r * 0.4, z + 0.16), (r * 0.36, z + 0.205), (r * 0.25, z + 0.205), (0, z + 0.19)], (GLASS, AMBER, AMBER)[i % 3], segs=11)
    for i in range(12):
        x, y = spot()
        with group((x, y, 0.010), (pi / 2, 0, rng.uniform(0, tau))):
            turn([(0, -0.022), (0.009, -0.022), (0.009, 0.014), (0.005, 0.02), (0.005, 0.026), (0, 0.026)], GLASS, segs=7)
            cyl(0.006, 0.010, (0, 0, 0.028), GOO if i % 4 == 0 else "MAT_FnSteel", segs=7)
    for i in range(7):
        x, y = spot()
        syringe(x, y, 0.0095, rng.uniform(0, tau))
    for i in range(12):
        x, y = spot()
        w, d = rng.uniform(0.06, 0.13), rng.uniform(0.05, 0.10)
        with group((x, y, 0.004 + 0.0008 * i), (0, 0, rng.uniform(0, tau))):
            sheet(lambda u, v, i=i: Vector(((u - 0.5) * w, (v - 0.5) * d, 0.020 * noise.noise(Vector((u * 2.3, v * 2.3, i * 3.1))) ** 2 * 4)), 4, 3, 0.0012, (PAPER, "MAT_FnCard", "MAT_FnZinc")[i % 3])
    for i in range(16):
        x, y = spot()
        k, q = rng.uniform(0.010, 0.030), rng.uniform(0, tau)
        a = [(x + k * cos(q + j * 2.1) * rng.uniform(0.6, 1.2), y + k * sin(q + j * 2.1) * rng.uniform(0.6, 1.2)) for j in range(3)]
        add(loft([[(u, v, 0.001) for u, v in a], [(u, v, 0.004) for u, v in a]], "Vidre", AMBER if i % 3 else GLASS))
    add(loft([[(1.0 * s, 0.62, 0.0), (1.0 * s + 0.01, 0.62, 0), (1.0 * s, 0.63, 0)] for s in (1,)] + [[(1.0, 0.62, 0.004), (1.01, 0.62, 0.004), (1.0, 0.63, 0.004)]], "Vidre", GLASS))
    centre()


def drug_crate():
    """Caixa oberta amb vials entre palla i la tapa recolzada."""
    rng = random.Random(6)
    _box(0.92, 0.60, 0.50, 7, False)
    with group((0.0, -0.385, 0.27), (-0.28, 0, 0.03)):
        for i in range(3):
            board((-0.48, 0, -0.20 + 0.20 * i), (0.48, 0, -0.20 + 0.20 * i), 0.194, 0.022, (0, -1, 0), 30 + i, WOOD, 0.008)
        for x in (-0.34, 0.34):
            box((0.07, 0.020, 0.56), (x, 0.022, 0), DARK, 0.004)
    box((0.87, 0.55, 0.02), (0, 0, 0.27), "MAT_FnRush", 0.0)
    for i in range(110):
        x, y = rng.uniform(-0.41, 0.41), rng.uniform(-0.25, 0.25)
        a, k = rng.uniform(0, tau), rng.uniform(0.04, 0.10)
        z = 0.30 + 0.05 * noise.noise(Vector((x * 4, y * 4, 2))) + rng.uniform(-0.01, 0.03)
        e = [(max(-0.43, min(0.43, x + s * cos(a) * k)), max(-0.27, min(0.27, y + s * sin(a) * k))) for s in (-1, 1)]
        pipe([(*e[0], z), (x, y, z + 0.02), (*e[1], z - 0.01)], 0.0035, "MAT_FnRush", 0.03, 3, 1)
    for i in range(4):
        for j in range(3):
            if rng.random() < 0.85:
                with group((-0.30 + 0.20 * i, -0.16 + 0.16 * j, 0.29), (rng.uniform(-0.25, 0.25), rng.uniform(-0.25, 0.25), 0)):
                    jar(0, 0, 0, 0.040, 0.19, i * 2 + j)
    centre()


# --- Foguera i seients ---------------------------------------------------------------

def fire_pit():
    """Foguera de pedres amb troncs cremats, cendra, trespeus i olla."""
    rng = random.Random(13)
    mound(0.74, 0.74, 0.12, "MAT_CampChar", 5, 0.12, 24, 6)
    for i in range(13):
        q = tau * i / 13 + rng.uniform(-0.06, 0.06)
        k = rng.uniform(0.34, 0.44)
        rock(k, (0.90 * cos(q), 0.90 * sin(q), k * 0.20), 40 + i, 0.72, "MAT_CampStone" if i % 4 else "MAT_CampChar")
    for i in range(7):
        q = tau * i / 7 + 0.3
        r = rng.uniform(0.050, 0.075)
        log((0.62 * cos(q), 0.62 * sin(q), 0.09), (0.05 * cos(q + 1), 0.05 * sin(q + 1), 0.52 + 0.05 * (i % 3)), r, r * 0.72, 60 + i, "MAT_CampChar" if i % 3 else BARK, segs=9, n=4)
    for i in range(14):
        q, r = rng.uniform(0, tau), rng.uniform(0.05, 0.42)
        rock(rng.uniform(0.06, 0.10), (r * cos(q), r * sin(q), 0.125 - 0.10 * r), i, 0.8, "MAT_Ember" if i % 2 else "MAT_CampChar")
    for i in range(3):
        q = tau * i / 3 + 0.55
        log((1.10 * cos(q), 1.10 * sin(q), -0.03), (-0.07 * cos(q), -0.07 * sin(q), 2.02), 0.034, 0.026, 80 + i, DARK, segs=8, n=5, bow=0.012)
    lash((0, 0, 1.90), 0.062, n=6)
    chain((0, 0, 1.86), (0, 0, 1.27), 0.016)
    pipe([(-0.17, 0, 1.03), (-0.13, 0, 1.19), (0, 0, 1.26), (0.13, 0, 1.19), (0.17, 0, 1.03)], 0.008, IRON, 0.08, 7, 4)
    turn([(0, 0.0), (0.10, 0.01), (0.175, 0.07), (0.195, 0.16), (0.170, 0.25), (0.185, 0.275), (0.165, 0.278), (0.150, 0.25), (0.172, 0.16), (0.15, 0.08), (0, 0.03)], "MAT_FnSootSteel", (0, 0, 0.78), segs=26, smooth=2)
    cyl(0.155, 0.008, (0, 0, 0.99), "MAT_FnStain", segs=20)
    centre()


def log_seat():
    """Tronc per seure, amb la cara de dalt aplanada i dos falques."""
    n, m, l = 14, 16, 1.86
    rows = []
    for i in range(n + 1):
        x = l * (i / n - 0.5)
        row = []
        for j in range(m):
            q = tau * j / m
            r = 0.225 * (1 + 0.10 * noise.noise(Vector((cos(q) * 1.5, sin(q) * 1.5, x * 1.4))) + 0.05 * noise.noise(Vector((cos(q) * 5, sin(q) * 5, x))))
            row.append((x, r * cos(q), min(0.222 + r * sin(q), 0.385 + 0.008 * noise.noise(Vector((x * 5, q, 3))))))
        rows.append(row)
    o = loft(rows, "Seient", BARK)
    L._shade(o, 40.0)
    add(o)
    board((-0.90, 0, 0.389), (0.90, 0, 0.389), 0.255, 0.016, (0, 0, 1), 5, WOOD, 0.02)
    for s in (-1, 1):
        c = [Vector(q) for q in rows[0 if s < 0 else -1]]
        m0 = sum(c, Vector()) / len(c)
        add(loft([[m0 + (q - m0) * 0.88 + Vector((s * 0.004, 0, 0)) for q in c], [m0 + (q - m0) * 0.88 - Vector((s * 0.02, 0, 0)) for q in c]], "Tall", WOOD))
        for y in (-0.20, 0.20):
            rock(0.17, (s * 0.55, y, 0.035), int(y * 30 + s))
    centre()


# --- Clos -----------------------------------------------------------------------------

def pit_ring():
    """Clos de baralles: mur de pneumàtics i taulons, pals i cordes."""
    rng = random.Random(217)
    N, R = 16, 3.10
    for i in range(N):
        if i == 8:
            continue
        q = tau * i / N
        for k in range(2):
            a = q + (0.10 if k else 0.0)
            r = R + rng.uniform(-0.04, 0.04)
            tyre((r * cos(a), r * sin(a), 0.115 + 0.232 * k), (rng.uniform(-0.03, 0.03), rng.uniform(-0.03, 0.03), rng.uniform(0, 3)), 1.18, 20)
        if i % 2 == 0:
            with group((2.72 * cos(q), 2.72 * sin(q), 0), (0, 0, q + pi / 2)):
                for h in (0.17, 0.42):
                    board((-0.66, 0, h), (0.66, rng.uniform(-0.02, 0.02), h + rng.uniform(-0.03, 0.03)), 0.23, 0.032, (0, 1, 0), i * 3 + int(h * 9), DARK if i % 4 else WOOD)
    posts = []
    for i in range(1, N, 2):
        q = tau * i / N
        p = Vector((3.56 * cos(q), 3.56 * sin(q), 0))
        lean = Vector((rng.uniform(-0.05, 0.05), rng.uniform(-0.05, 0.05), 0))
        log(p - Vector((0, 0, 0.06)), p + lean + Vector((0, 0, 1.72)), 0.062, 0.050, i, BARK, tip=0.16, segs=9, n=5)
        posts.append(p + lean * 0.8)
    for a, b in zip(posts, posts[1:] + posts[:1]):
        if a.x < -3 and b.x < -3:
            continue
        for h in (0.95, 1.34):
            p, q = a + Vector((0, 0, h)), b + Vector((0, 0, h + rng.uniform(-0.04, 0.04)))
            pipe([p, (p + q) / 2 - Vector((0, 0, 0.09)), q], 0.013, ROPE, 0.5, 6, 4)
    for p in posts[::2]:
        with group((p.x, p.y, 1.655), (0, 0, rng.uniform(0, 3))):
            skull((0, 0, 0), 0, 0.1, 0.1, seed=int(p.x * 9), scale=1.0)
    for i in (1, 4, 6):
        a, b = posts[i], posts[(i + 1) % 8]
        d = (b - a).normalized()
        c = (a + b) / 2 + Vector((0, 0, 1.24))
        rag(c - d * 0.24, c + d * 0.24, 0.55, RED if i != 4 else BLACK, i, (c.x, c.y, 0))


def pole_lamp():
    """Pal del clos: creuer amb un fanal vermell a ponent i un feix d'ossos a llevant."""
    log((0, 0, -0.06), (0, 0, 4.90), 0.095, 0.066, 3, segs=12, n=11, bow=0.006)
    log((-1.12, -0.10, 4.62), (1.12, -0.10, 4.60), 0.045, 0.040, 4, DARK, segs=9, n=6, bow=0.01)
    lash((0, -0.05, 4.61), 0.115, (0, 0, 0), 5, 0.014)
    for s in (-1, 1):
        log((s * 0.05, -0.07, 4.12), (s * 0.55, -0.10, 4.57), 0.030, 0.026, 5 + s, DARK, segs=7, n=2)
    chain((-1.0, -0.10, 4.57), (-1.0, -0.10, 4.27), 0.014)
    with group((-1.0, -0.10, 3.86)):
        turn([(0, 0), (0.12, 0), (0.125, 0.025), (0.115, 0.03), (0, 0.035)], IRON, segs=8, angle=20)
        turn([(0.085, 0.03), (0.10, 0.05), (0.10, 0.27), (0.085, 0.29)], "MAT_FnPilotRed", segs=8, angle=20)
        for i in range(8):
            q = tau * i / 8
            bar((0.108 * cos(q), 0.108 * sin(q), 0.02), (0.108 * cos(q), 0.108 * sin(q), 0.30), 0.012, 0.012, IRON, 0.0)
        turn([(0, 0.29), (0.135, 0.29), (0.14, 0.30), (0.05, 0.37), (0.03, 0.40), (0, 0.40)], IRON, segs=8, angle=20)
        ring(0.026, 0.005, (0, 0, 0.415), IRON, (pi / 2, 0, 0), 10, 5)
    chain((1.0, -0.10, 4.56), (1.0, -0.10, 4.22), 0.014)
    skull((1.0, -0.10, 4.01), 0.3, 0.1, 0.0, seed=4, scale=1.1)
    for i in range(3):
        long_bone((0.98 + 0.03 * i, -0.09, 4.00), (0.90 + 0.10 * i, -0.08 - 0.02 * i, 3.60), 0.012, i)
    for i in range(8):
        q = tau * i / 8
        rock(0.24, (0.20 * cos(q), 0.20 * sin(q), 0.05), i)
    centre()


# --- Gàbia -----------------------------------------------------------------------------

def hanging_cage():
    """Forca de tronc amb una gàbia de ferro forjat i un esquelet assegut a dins."""
    log((-0.72, 0, -0.06), (-0.72, 0.02, 3.72), 0.155, 0.115, 2, segs=14, n=11, bow=0.010)
    log((-1.02, 0.02, 3.34), (1.05, 0.02, 3.36), 0.085, 0.070, 4, DARK, segs=10, n=6, bow=0.006)
    log((-0.66, 0.02, 2.42), (0.18, 0.02, 3.29), 0.055, 0.048, 5, DARK, segs=8, n=3)
    lash((-0.72, 0.01, 3.34), 0.165, (0.0, 0.2, 0), 6, 0.016)
    for i in range(7):
        q = tau * i / 7
        rock(0.34, (-0.72 + 0.27 * cos(q), 0.27 * sin(q), 0.07), i)
    C, z0, z1 = Vector((0.62, 0.02, 0)), 0.78, 2.05

    def at(a, t, e=0.0):
        r = 0.40 + 0.05 * sin(pi * t) + e
        return C + Vector((r * cos(a), r * sin(a), z0 + (z1 - z0) * t))
    ring(0.09, 0.014, C + Vector((0, 0, 3.27)), IRON, (pi / 2, 0, 0), 16, 6)
    chain(C + Vector((0, 0, 3.22)), C + Vector((0, 0, 2.52)), 0.026)
    ring(0.05, 0.013, C + Vector((0, 0, 2.47)), IRON, (pi / 2, 0, 0), 14, 6)
    M = 14
    for i in range(M):
        a = tau * i / M + 0.12
        bent = 0.035 * (i == 5) - 0.03 * (i == 9)
        pts = [C + Vector((0.05 * cos(a), 0.05 * sin(a), z1 + 0.37)), C + Vector((0.24 * cos(a), 0.24 * sin(a), z1 + 0.27)), at(a, 1.0), at(a, 0.5, bent), at(a, 0.0), C + Vector((0.27 * cos(a), 0.27 * sin(a), z0 - 0.10)), C + Vector((0.05 * cos(a), 0.05 * sin(a), z0 - 0.13))]
        pipe(pts, 0.0115, IRON, 0.10, 7, 3)
    for t, k in ((0.0, 0.017), (0.36, 0.014), (0.70, 0.014), (1.0, 0.017)):
        r = 0.40 + 0.05 * sin(pi * t) + 0.012
        rows = []
        for j in range(33):
            q = tau * j / 32
            rows.append([C + Vector((x * cos(q), x * sin(q), z0 + (z1 - z0) * t + h)) for x, h in ((r - 0.004, -k), (r + 0.006, -k), (r + 0.006, k), (r - 0.004, k))])
        o = loft(rows, "Cercol", IRON)
        L._shade(o, 30.0)
        add(o)
        for i in range(M):
            a = tau * i / M + 0.12
            ball(0.012, C + Vector(((r + 0.008) * cos(a), (r + 0.008) * sin(a), z0 + (z1 - z0) * t)), RUST, segs=6)
    turn([(0, z1 + 0.36), (0.075, z1 + 0.36), (0.075, z1 + 0.385), (0.03, z1 + 0.40), (0, z1 + 0.40)], IRON, C, segs=14)
    turn([(0, z0 - 0.14), (0.075, z0 - 0.14), (0.075, z0 - 0.12), (0, z0 - 0.12)], IRON, C, segs=14)
    cyl(0.375, 0.022, C + Vector((0, 0, z0 - 0.012)), DARK, segs=22)
    a = -pi / 2 + 0.35
    box((0.075, 0.035, 0.09), at(a, 0.52, 0.045), RUST, 0.010, (0, 0, a + pi / 2))
    ring(0.024, 0.006, at(a, 0.52, 0.045) + Vector((0, 0, 0.055)), IRON, (pi / 2, 0, a + pi / 2), 12, 5)
    # Esquelet assegut, recolzat als barrots.
    z = z0 + 0.03
    B = C + Vector((0, 0.12, 0))
    for i in range(13):
        t = i / 12
        vertebra(B + Vector((0.008 * sin(i), 0.05 * sin(pi * t) + 0.07 * t, z + 0.06 + 0.46 * t)), 0.1 * sin(i), 0.018 - 0.004 * t)
    for i in range(7):
        t = 0.38 + 0.085 * i
        for s in (-1, 1):
            k = 0.75 + 0.30 * sin(pi * (6 - i + 1) / 8)
            q = B + Vector((s * 0.014, 0.05 * sin(pi * t) + 0.07 * t, z + 0.06 + 0.46 * t))
            with group(q, (-0.25, 0, 0)):
                pipe([(0, 0.01, 0), (s * 0.09 * k, 0.045, -0.005), (s * 0.130 * k, -0.02, -0.02), (s * 0.11 * k, -0.11 * k, -0.045), (s * 0.03, -0.150 * k, -0.055)], 0.0052, BONE, 0.05, 6, 3, 0.0036)
    skull(B + Vector((0.015, 0.02, z + 0.545)), 0.25, 0.42, 0.16, True, 6)
    for s in (-1, 1):
        rows = []
        for j in range(6):
            q = -0.5 + j * 0.45
            c = B + Vector((s * (0.035 + 0.085 * max(0, sin(q))), 0.02 - 0.05 * cos(q), z + 0.045 + 0.055 * sin(q * 0.8)))
            rows.append([c + Vector(o) for o in ((0, -0.022, -0.012), (0, 0.022, -0.010), (0, 0.024, 0.012), (0, -0.020, 0.012))])
        o = loft(rows, "Maluc", BONE)
        L._shade(o, 70.0)
        add(o)
        knee = C + Vector((s * 0.15, -0.21, z + 0.32))
        long_bone(B + Vector((s * 0.085, -0.02, z + 0.05)), knee, 0.0135, 20 + s)
        foot = C + Vector((s * 0.13, -0.17, z + 0.02))
        long_bone(knee + Vector((0, -0.012, -0.015)), foot, 0.011, 23 + s)
        for j in range(4):
            long_bone(foot + Vector((s * (j - 1.5) * 0.014, -0.01, -0.005)), foot + Vector((s * (j - 1.5) * 0.024, -0.10, -0.010)), 0.0042, 40 + j, 0.7)
        sh = B + Vector((s * 0.155, 0.10, z + 0.475))
        pipe([B + Vector((s * 0.02, -0.05, z + 0.48)), B + Vector((s * 0.09, 0.01, z + 0.50)), sh], 0.006, BONE, 0.05, 6, 3)
        elbow = C + Vector((s * 0.245, 0.02, z + 0.24 + 0.03 * s))
        hand = C + Vector((s * 0.12, -0.16 + 0.02 * s, z + 0.35)) if s < 0 else C + Vector((0.30, -0.19, z + 0.05))
        long_bone(sh, elbow, 0.0105, 26 + s)
        long_bone(elbow, hand, 0.0080, 29 + s, 0.7)
        long_bone(elbow + Vector((0.012, 0, 0)), hand + Vector((0.014, 0, 0)), 0.0062, 32 + s, 0.7)
        for j in range(4):
            d = Vector((s * 0.012 * (j - 1.5), -0.055, -0.03))
            long_bone(hand + Vector((0.010 * (j - 1.5), 0, 0)), hand + d + Vector((0.010 * (j - 1.5), -0.02, 0)), 0.0036, 50 + j, 0.7)
    rag((-0.98, -0.17, 3.02), (-0.50, -0.17, 3.04), 1.05, RED, 8)
    lash((-0.72, 0.0, 3.03), 0.150, n=3)
    rag((0.40, -0.44, 0.86), (0.76, -0.44, 0.88), 0.46, BLACK, 4, nu=12, nv=7)
    skull((-0.20, -0.36, -0.005), 0.5, 0.05, 0.3, seed=7)
    long_bone((0.05, -0.42, 0.016), (0.46, -0.36, 0.016), 0.013, 60)
    centre()


# --- Trofeus, tron i ferralla ---------------------------------------------------------------

def ox_skull(loc, k=1.0, tilt=0.0, spread=0.62):
    """Crani de bou: front ample, conques, musell llarg i banyes obertes."""
    with group(loc, (tilt, 0, 0), k):
        sec = [(0.300, 0.085, 0.060, 0.10), (0.285, 0.125, 0.085, 0.07), (0.215, 0.145, 0.105, 0.04), (0.120, 0.150, 0.110, 0.01), (0.030, 0.112, 0.100, -0.005), (-0.080, 0.080, 0.088, -0.010), (-0.200, 0.068, 0.072, -0.010), (-0.300, 0.072, 0.054, -0.006), (-0.345, 0.052, 0.030, -0.002)]
        rows = []
        for z, w, d, y in sec:
            row = []
            for j in range(18):
                q = tau * j / 18
                c, s = cos(q), sin(q)
                flat = 0.72 if s < 0 else 1.0
                x = w * (abs(c) ** 0.85) * (1 if c >= 0 else -1)
                e = Vector((x, y + d * s * flat, z))
                eye = max(0.0, 1 - ((abs(e.x) - 0.132) ** 2 + (e.z - 0.115) ** 2 + (e.y + 0.045) ** 2) / 0.0036)
                row.append(e * 1.0 - Vector(((0.040 if x > 0 else -0.040) * eye, -0.020 * eye, 0)) + 0.004 * noise.noise_vector(e * 21))
            rows.append(row)
        o = loft(rows, "CraniBou", BONE)
        L._shade(o, 55.0)
        add(o)
        for s in (-1, 1):
            ball(0.031, (s * 0.112, -0.040, 0.115), "MAT_CryptCavity", (0.7, 1, 1), 10)
            ring(0.036, 0.0075, (s * 0.127, -0.046, 0.115), BONE, (0, pi / 2 - 0.2 * s, 0.35 * s), 14, 6)
            pipe([(s * 0.022, -0.062, -0.19), (s * 0.030, -0.052, -0.29)], 0.011, "MAT_CryptCavity", 0, 7, 1, 0.006)
            pipe([(s * 0.10, 0.045, 0.265), (s * 0.26, 0.035, 0.300), (s * spread * 0.80, 0.0, 0.34), (s * spread, -0.03, 0.50), (s * spread * 0.93, -0.05, 0.66)], 0.046, "MAT_CampHorn", 0.16, 11, 5, 0.006)


def trophy_rack():
    """Bastida de trofeus: dos pals, travessers, crani de bou, calaveres i estendards."""
    for s in (-1, 1):
        log((s * 2.02, 0, -0.06), (s * 1.92, 0.04, 4.55), 0.150, 0.105, 4 + s, tip=0.34, segs=13, n=11, bow=0.010)
        log((s * 1.94, 0.62, -0.04), (s * 1.96, 0.10, 2.25), 0.075, 0.062, 8 + s, DARK, segs=9, n=4)
        for i in range(8):
            q = tau * i / 8
            rock(0.34, (s * 2.02 + 0.26 * cos(q), 0.26 * sin(q), 0.07), i + 9 * s)
        lash((s * 1.94, 0.02, 3.86), 0.155, (0, 0, 0), 6, 0.017)
        lash((s * 1.96, 0.02, 2.96), 0.150, (0, 0, 0), 5, 0.015)
    log((-2.45, -0.06, 3.86), (2.45, -0.06, 3.88), 0.100, 0.085, 6, DARK, segs=12, n=10, bow=0.006)
    log((-2.25, -0.08, 2.96), (2.25, -0.08, 2.94), 0.070, 0.062, 7, DARK, segs=10, n=8, bow=0.006)
    ox_skull((0, -0.24, 3.42), 1.55, 0.10, 0.66)
    for i in range(4):
        chain((-0.12 + 0.24 * (i % 2), -0.14, 3.80 - 0.02 * i), (-0.10 + 0.20 * (i % 2), -0.18, 3.74), 0.012)
    for i, (x, l) in enumerate(((-1.18, 0.55), (-0.62, 0.95), (0.60, 0.80), (1.16, 0.45))):
        chain((x, -0.15, 2.90), (x, -0.15, 2.90 - l), 0.014)
        skull((x, -0.15, 2.70 - l), 0.25 * (i - 1.5), 0.10, 0.05, i % 2 == 0, seed=12 + i, scale=1.12)
    for i in range(9):
        x = -0.42 + 0.105 * i
        long_bone((x, -0.155, 2.87), (x + 0.02 * sin(i), -0.16, 2.58 - 0.05 * (i % 3)), 0.010, i)
    for s in (-1, 1):
        long_bone((s * 1.55 - 0.22, -0.17, 3.60), (s * 1.55 + 0.22, -0.17, 3.24), 0.017, 60 + s)
        long_bone((s * 1.55 + 0.22, -0.19, 3.60), (s * 1.55 - 0.22, -0.19, 3.24), 0.017, 62 + s)
        rag((s * 1.80 - 0.30, -0.17, 2.90), (s * 1.80 + 0.30, -0.17, 2.90), 2.05, RED, 11 + s, nu=20, nv=14)
        rag((s * 1.02 - 0.24, -0.185, 3.80), (s * 1.02 + 0.24, -0.185, 3.80), 0.62, BLACK, 21 + s, nu=14, nv=7)
    # Crani humà a cada extrem i ofrenes a terra.
    for i, (x, y, a) in enumerate(((-1.25, -0.46, -0.3), (-0.95, -0.38, 0.4), (1.15, -0.44, 0.2))):
        skull((x, y, -0.004), a, 0.06, 0.1, seed=30 + i, scale=1.05)
    for i in range(6):
        long_bone((-0.55 + 0.13 * i, -0.44, 0.015), (-0.30 + 0.15 * i, -0.34 - 0.04 * (i % 2), 0.017 + 0.012 * (i % 2)), 0.013, 70 + i)
    centre()


def dais():
    """Tarima del líder amb esglaó, catifa esfilagarsada i tron de troncs."""
    for y in (-1.10, 0.0, 1.10):
        log((-1.84, y, 0.10), (1.84, y, 0.10), 0.105, 0.095, int(y * 5), DARK, segs=10, n=6, bow=0.004)
    for i in range(14):
        x = -1.755 + 0.27 * i
        board((x, -1.29, 0.236), (x + 0.004 * (i % 3), 1.29, 0.236), 0.262, 0.046, (0, 0, 1), i + 5, WOOD, 0.03)
    for i in range(2):
        board((-1.1, -1.45 - 0.24 * i, 0.108), (1.1, -1.45 - 0.24 * i, 0.108), 0.23, 0.045, (0, 0, 1), 40 + i, WOOD, 0.03)
    for x in (-0.85, 0.85):
        box((0.12, 0.46, 0.086), (x, -1.57, 0.043), DARK, 0.01)

    def rug(u, v):
        x, y = (u - 0.5) * 1.55, -1.18 + 1.95 * v
        edge = 0.05 * noise.noise(Vector((u * 7, v * 9, 2)))
        return Vector((x + edge * (abs(u - 0.5) * 2) ** 6, y + edge * (abs(v - 0.5) * 2) ** 6, 0.268 + 0.010 * max(0, noise.noise(Vector((x * 4, y * 4, 5))))))
    sheet(rug, 22, 26, 0.007, "MAT_VandalRed")
    # Tron.
    for s in (-1, 1):
        log((s * 0.43, 1.06, 0.255), (s * 0.45, 1.14, 1.86), 0.068, 0.052, 60 + s, tip=0.20, segs=10, n=6)
        log((s * 0.43, 0.50, 0.255), (s * 0.43, 0.48, 0.98), 0.062, 0.056, 62 + s, segs=10, n=4)
        log((s * 0.45, 0.40, 0.99), (s * 0.45, 1.16, 1.02), 0.050, 0.046, 64 + s, DARK, segs=9, n=4)
        lash((s * 0.44, 0.48, 0.96), 0.066, n=4, k=0.010)
        skull((s * 0.45, 0.38, 1.03), 0.0, 0.10, 0.0, seed=5 + s, scale=0.92)
    for i in range(4):
        board((-0.44, 0.52 + 0.17 * i, 0.72), (0.44, 0.52 + 0.17 * i, 0.72), 0.162, 0.040, (0, 0, 1), 70 + i, WOOD, 0.01)
    for i in range(4):
        board((-0.46, 1.085 + 0.018 * i, 0.92 + 0.20 * i), (0.46, 1.085 + 0.018 * i, 0.92 + 0.20 * i), 0.185, 0.032, (0, -1, 0.1), 80 + i, DARK, 0.02)
    cushion((0.74, 0.56, 0.10), (0, 0.76, 0.80), "MAT_VandalRed", 0.5, wrinkle=0.012, r=0.045, seed=3)
    ox_skull((0, 1.02, 1.72), 0.80, 0.05, 0.52)


def scrap_pile():
    """Munt de ferralla: electrodomèstics, pneumàtics, xapes, bidó i ferros."""
    rng = random.Random(219)
    with group((0.42, 0.18, 0.0), (0.10, -0.12, 0.35)):
        box((0.62, 0.60, 0.86), (0, 0, 0.43), "MAT_FnEnamel", 0.03)
        turn([(0.20, 0), (0.235, 0.0), (0.24, 0.025), (0.20, 0.03), (0.195, 0.0)], "MAT_FnSteel", (0, -0.300, 0.40), (pi / 2, 0, 0), segs=26)
        turn([(0, 0.004), (0.195, 0.004), (0.195, 0.010), (0, 0.030)], "MAT_FnShadow", (0, -0.300, 0.40), (pi / 2, 0, 0), segs=22)
        box((0.56, 0.012, 0.11), (0, -0.304, 0.77), "MAT_FnEnamelGrey", 0.004)
        for x in (0.12, 0.21):
            cyl(0.022, 0.02, (x, -0.318, 0.77), "MAT_FnBakelite", (pi / 2, 0, 0), 12)
    with group((-0.55, 0.28, 0.27), (pi / 2 + 0.05, 0.0, 1.0)):
        with group((0, 0, -0.45)):
            barrel(BLUE)()
    tyre((-0.62, -0.38, 0.115), (0, 0, 0.5), 1.18, 26)
    tyre((-0.55, -0.34, 0.345), (0.06, 0.05, 1.5), 1.15, 26, True)
    tyre((0.88, -0.38, 0.30), (pi / 2 - 0.35, 0, 0.5), 1.12, 26, True)
    tin(1.50, 0.95, (-0.05, -0.05, 0.86), (-0.95, 0.12, 0.35), SHEET, 3)
    tin(1.10, 0.80, (0.40, 0.42, 1.10), (-0.70, -0.20, -0.5), WHITE, 6)
    for i in range(9):
        q = rng.uniform(0, tau)
        a = Vector((0.45 * cos(q), 0.32 * sin(q), 0.35))
        pipe([a, a + Vector((0.2 * cos(q), 0.16 * sin(q), 0.45)), a + Vector((0.42 * cos(q + 0.4), 0.32 * sin(q + 0.4), 0.72 + 0.25 * (i % 2)))], 0.009, IRON, 0.12, 6, 3)
    bar((-1.05, -0.62, 0.05), (0.75, -0.72, 0.09), 0.09, 0.10, RUST, 0.004)
    bar((-0.2, 0.70, 0.04), (1.05, 0.15, 0.62), 0.07, 0.07, RUST, 0.004)
    for i in range(12):
        q, r = rng.uniform(0, tau), rng.uniform(0.85, 1.15)
        rock(rng.uniform(0.07, 0.15), (r * cos(q), r * 0.68 * sin(q), 0.02), i, 0.5, "MAT_FnRust" if i % 3 else "MAT_FnGrey")
    ring(0.20, 0.016, (-0.98, 0.05, 0.62), "MAT_FnBakelite", (1.2, 0.3, 0.4), 28, 7)
    skull((0.05, -0.82, -0.004), 0.2, 0.05, 0.1, seed=18)
    centre()


ASSETS = {"CV_Tent": tent, "CV_DrugShack": drug_shack, "CV_DrugStill": drug_still, "CV_DrugTable": drug_table, "CV_DrugScatter": drug_scatter, "CV_DrugCrate": drug_crate, "CV_FirePit": fire_pit, "CV_LogSeat": log_seat,
          "CV_PitRing": camp(pit_ring, 0.06), "CV_PoleLamp": camp(pole_lamp), "CV_HangingCage": camp(hanging_cage), "CV_TrophyRack": camp(trophy_rack, 0.07), "CV_Dais": camp(dais), "CV_ScrapPile": camp(scrap_pile)}
