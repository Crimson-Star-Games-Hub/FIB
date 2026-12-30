"""Indústria (2): calderes, dipòsits, canonades modulars, bobines i manutenció."""
import random
from math import cos, pi, sin, tau

from furn_camp import chain
from furn_home_small import toolbox
from furn_lib import ball, bar, bottle, carton, cyl, group, label, merge, pipe, pull, ring, turn
from furn_plant import X90, Y90, bolts, can, handwheel, motor, pallet, rods, wheel
from res_industria_lib import (beam, box, cloth_sack, dial, flange, ladder, prism, rect, rivets, rrect, rubble, shell, solid, studs, tyre)

FAMILY = "industria"
GRN, BLU, GRY, RED, YEL = "MAT_FnMachineGreen", "MAT_FnEnamelBlue", "MAT_FnGrey", "MAT_FnPaintRed", "MAT_FnYellow"
IRON, STL, CAST, RST, RUB, BRS, CU, BLK, BAK = ("MAT_FnIron", "MAT_FnSteel", "MAT_RvCastIron", "MAT_FnRust", "MAT_FnRubber", "MAT_FnBrass", "MAT_FnCopper",
                                               "MAT_FnBlack", "MAT_FnBakelite")
FOREST, ORG, NAVY, MAROON, GALV, PINE, OAK = ("MAT_RvPaintForest", "MAT_RvPaintOrange", "MAT_RvPaintNavy", "MAT_RvPaintMaroon", "MAT_RvGalvanized", "MAT_FnPine", "MAT_FnOak")
SHADOW, COAL, EMBER, SOOT = "MAT_FnShadow", "MAT_FnCoal", "MAT_RvEmber", "MAT_FnSootSteel"


def water_glass(x, y, z, h=0.28):
    """Nivell d'aigua de caldera: tub de vidre entre dues aixetes."""
    for s in (-1, 1):
        cyl(0.012, 0.07, (x, y + 0.02, z + s * h / 2), BRS, X90, 10)
        cyl(0.017, 0.045, (x, y - 0.02, z + s * h / 2), BRS, segs=12)
        box((0.045, 0.008, 0.010), (x + 0.025, y - 0.02, z + s * h / 2), BRS, 0.002)
    cyl(0.008, h - 0.03, (x, y - 0.02, z), "MAT_FnGlassClear", segs=10)
    for s in (-1, 1):
        cyl(0.003, h, (x + s * 0.016, y - 0.02, z), BRS, segs=6)


def boiler_vertical():
    """Caldera vertical reblada amb la porta del fogar oberta."""
    r = 0.46
    turn([(0, 0.16), (r + 0.04, 0.16), (r + 0.04, 0.24), (r, 0.245), (r, 1.80), (r - 0.03, 1.88), (r - 0.12, 1.96), (0.15, 2.02), (0.15, 2.05), (0, 2.05)], CAST, segs=44, angle=32)
    for i in range(4):
        a = tau * i / 4 + pi / 4
        pipe([(0.42 * cos(a), 0.42 * sin(a), 0.22), (0.47 * cos(a), 0.47 * sin(a), 0.12), (0.45 * cos(a), 0.45 * sin(a), 0.012)], 0.035, CAST, 0.05, 10, taper=0.045)
    for z in (0.62, 1.30):
        turn([(r - 0.002, z - 0.045), (r + 0.010, z - 0.045), (r + 0.010, z + 0.045), (r - 0.002, z + 0.045)], CAST, segs=44)
        for q in (-0.025, 0.025):
            rivets((0, 0), r + 0.010, 34, z + q, CAST, 0.011)
    rivets((0, 0), r + 0.002, 34, 1.76, CAST, 0.011)
    # Xemeneia
    turn([(0.148, 2.03), (0.19, 2.03), (0.19, 2.055), (0.125, 2.06), (0.125, 3.05), (0.135, 3.055), (0.135, 3.10), (0.115, 3.10), (0.115, 2.5), (0, 2.5)], SOOT, segs=28, angle=32)
    # Fogar i cendrer
    y = -r
    solid([[(0.19 * cos(a), y0, 0.86 + 0.15 * sin(a)) for a in [tau * i / 24 for i in range(24)]] for y0 in (y + 0.08, y - 0.030)], CAST)
    solid([[(0.150 * cos(a), y0, 0.86 + 0.115 * sin(a)) for a in [tau * i / 24 for i in range(24)]] for y0 in (y + 0.0, y - 0.033)], SHADOW)
    rng = random.Random(4)
    for i in range(14):
        x = rng.uniform(-0.11, 0.11)
        ball(rng.uniform(0.018, 0.032), (x, y - 0.026, 0.785 + rng.uniform(0, 0.035) + abs(x) * 0.2), EMBER if i % 3 else COAL, (1, 0.5, 0.8), 6)
    with group((-0.205, y - 0.035, 0.86), (0, 0, -1.9)):
        solid([[(0.205 + 0.185 * cos(a), y0, 0.145 * sin(a)) for a in [tau * i / 24 for i in range(24)]] for y0 in (0.0, -0.022)], CAST)
        solid([[(0.205 + 0.120 * cos(a), y0, 0.090 * sin(a)) for a in [tau * i / 24 for i in range(24)]] for y0 in (-0.018, -0.036)], CAST)
        cyl(0.012, 0.16, (0, -0.008, 0), STL, segs=10)
        for s in (-1, 1):
            box((0.12, 0.010, 0.030), (0.06, -0.026, s * 0.06), CAST, 0.003)
        pipe([(0.36, -0.020, 0.03), (0.36, -0.065, 0.03), (0.36, -0.065, -0.05)], 0.008, STL, 0.02, 8)
    box((0.34, 0.06, 0.17), (0, y - 0.005, 0.40), CAST, 0.006)
    box((0.28, 0.010, 0.11), (0, y - 0.034, 0.40), SHADOW, 0.0)
    for i in range(6):
        box((0.015, 0.012, 0.12), (-0.115 + 0.046 * i, y - 0.040, 0.40), CAST, 0.002)
    # Aparells
    cyl(0.012, 0.10, (0, y - 0.01, 1.62), BRS, X90, 10)
    dial(0, y - 0.055, 1.62, 0.085, 0.4)
    with group((0, 0, 0), (0, 0, 0.62)):
        water_glass(0, y - 0.04, 1.40)
        for i in range(3):
            pipe([(0.12, y, 1.28 + 0.11 * i), (0.12, y - 0.07, 1.28 + 0.11 * i), (0.12, y - 0.075, 1.25 + 0.11 * i)], 0.009, BRS, 0.02, 8)
    # Vàlvula de seguretat amb contrapès i sortida de vapor
    cyl(0.032, 0.12, (0.26, 0.05, 1.98), BRS, segs=16)
    turn([(0, 0), (0.050, 0), (0.050, 0.02), (0.036, 0.03), (0.036, 0.08), (0, 0.09)], BRS, (0.26, 0.05, 2.03), segs=18)
    bar((0.20, 0.05, 2.135), (0.62, 0.05, 2.135), 0.012, 0.022, STL)
    ball(0.050, (0.56, 0.05, 2.120), CAST, segs=16)
    pipe([(-0.24, 0.10, 1.90), (-0.24, 0.10, 2.22), (-0.24, 0.42, 2.22), (-0.24, 0.62, 2.22)], 0.032, CU, 0.09, 14)
    handwheel(0.075, (-0.24, 0.02, 2.22), X90, RED)
    cyl(0.011, 0.10, (-0.24, 0.05, 2.22), BRS, X90, 8)
    flange((-0.24, 0.62, 2.22), 0.036, "y", BRS, 0.014, 5)


def boiler_horizontal():
    """Caldera Lancashire: cos reblat amb dos fogars, dom de vapor i bressol de maó."""
    r, zc, l = 0.92, 1.22, 3.30
    turn([(0, -l / 2), (r - 0.05, -l / 2), (r - 0.05, -l / 2 + 0.03), (r, -l / 2 + 0.03), (r, l / 2 - 0.05), (r - 0.06, l / 2 - 0.05), (r - 0.06, l / 2 - 0.02), (0, l / 2 - 0.02)], CAST, (0, 0, zc), X90, 44, 32)
    for i, y in enumerate((-1.50, -0.60, 0.35, 1.30)):
        turn([(r - 0.002, y - 0.055), (r + 0.012, y - 0.055), (r + 0.012, y + 0.055), (r - 0.002, y + 0.055)], CAST, (0, 0, zc), X90, 44)
        for q in (-0.028, 0.028):
            aa = [-0.30 + (pi + 0.60) * k / 29 for k in range(30)]
            studs([(((r + 0.012) * cos(a), -y + q, zc + (r + 0.012) * sin(a)), (cos(a), 0, sin(a))) for a in aa], 0.015, CAST)
    # Bressol
    for s in (-1, 1):
        prism([(s * 0.62, 0.0), (s * 1.14, 0.0), (s * 1.14, 0.98), (s * 0.945, 1.0), (s * 0.80, 0.66), (s * 0.62, 0.50)], "y", -1.45, 1.60, "MAT_RvBrick")
        box((0.24, 3.09, 0.06), (s * 1.045, 0.075, 1.02), "MAT_RvConcrete", 0.01)
    box((1.30, 0.20, 0.50), (0, 1.48, 0.25), "MAT_RvBrick", 0.0)
    yf = -l / 2 + 0.02
    # Fogars
    for s in (-1, 1):
        x, z = s * 0.38, zc - 0.17
        turn([(0.265, 0), (0.325, 0), (0.325, 0.055), (0.300, 0.065), (0.265, 0.065), (0.265, 0)], CAST, (x, yf, z), X90, 34, 32)
        cyl(0.268, 0.02, (x, yf - 0.012, z), SHADOW, X90, 34)
        bolts([(x + 0.297 * cos(tau * k / 12), yf - 0.066, z + 0.297 * sin(tau * k / 12)) for k in range(12)], 0.015, "y", CAST)
        # Porta de mitja lluna, una d'oberta
        half = [(0.255 * cos(a), 0.015 + 0.235 * sin(a)) for a in [pi * k / 14 for k in range(15)]]
        with group((x + s * 0.255, yf - 0.058, z), (0, 0, s * 1.75 if s > 0 else 0.0)):
            prism([(u - s * 0.255, v) for u, v in half], "y", -0.028, 0.0, CAST)
            prism([(u * 0.6 - s * 0.255, v * 0.6 + 0.04) for u, v in half], "y", -0.044, -0.024, CAST)
            pipe([(-s * 0.44, -0.026, 0.07), (-s * 0.44, -0.075, 0.07), (-s * 0.36, -0.075, 0.07)], 0.010, STL, 0.02, 8)
        box((0.50, 0.030, 0.16), (x, yf - 0.040, z - 0.105), CAST, 0.004)
        for k in range(4):
            box((0.060, 0.006, 0.075), (x - 0.18 + 0.09 * k, yf - 0.0565, z - 0.105), SHADOW, 0.0)
        if s > 0:
            rng = random.Random(3)
            for k in range(22):
                q = rng.uniform(-0.19, 0.19)
                ball(rng.uniform(0.022, 0.040), (x + q, yf - 0.030, z + 0.010 + rng.uniform(0, 0.08) * (1 - abs(q) * 4)), EMBER if k % 3 else COAL, (1, 0.5, 0.8), 6)
    # Instruments
    dial(0, yf - 0.05, zc + 0.52, 0.12, 0.3)
    cyl(0.018, 0.07, (0, yf - 0.02, zc + 0.52), BRS, X90, 10)
    for s in (-1, 1):
        water_glass(s * 0.27, yf - 0.05, zc + 0.46, 0.32)
    solid([[(0.15 * cos(a), y0, 0.40 + 0.11 * sin(a) + 0.18) for a in [tau * k / 20 for k in range(20)]] for y0 in (yf + 0.02, yf - 0.035)], CAST)
    box((0.22, 0.02, 0.035), (0, yf - 0.045, 0.58), STL, 0.004)
    # Dom, vàlvules i canonada
    turn([(0.36, 0), (0.30, 0.05), (0.28, 0.08), (0.28, 0.44), (0.25, 0.50), (0.14, 0.545), (0, 0.555)], CAST, (0, 0.10, zc + r - 0.055), segs=34, angle=40)
    rivets((0, 0.10), 0.325, 20, zc + r - 0.015, CAST, 0.013)
    pipe([(0, 0.10, zc + r + 0.45), (0, 0.10, zc + r + 0.72), (0, 0.80, zc + r + 0.72), (0, 1.55, zc + r + 0.72)], 0.075, GALV, 0.18, 16)
    flange((0, 0.10, zc + r + 0.54), 0.078, "z", CAST)
    flange((0, 1.55, zc + r + 0.72), 0.078, "y", CAST)
    solid([rrect(0.17, 0.20, zc + r + 0.63, 0.05, 0, 0.72), rrect(0.20, 0.24, zc + r + 0.72, 0.05, 0, 0.72), rrect(0.12, 0.14, zc + r + 0.86, 0.05, 0, 0.72)], CAST)
    cyl(0.016, 0.20, (0, 0.72, zc + r + 0.93), STL, segs=10)
    handwheel(0.14, (0, 0.72, zc + r + 1.02), (0, 0, 0), RED)
    for y in (-0.62, -0.92):
        turn([(0, -0.05), (0.075, -0.05), (0.075, 0.02), (0.045, 0.03), (0.045, 0.12), (0.060, 0.13), (0.060, 0.16), (0, 0.17)], BRS, (0, y, zc + r), segs=20)
    bar((0, -0.62, zc + r + 0.185), (0, -1.38, zc + r + 0.185), 0.014, 0.030, STL)
    cyl(0.065, 0.09, (0, -1.30, zc + r + 0.150), CAST, segs=20, bevel=0.008)
    # Pala i carbó
    rubble(34, 0.34, 0.24, 0.02, 0.05, 0.11, (COAL,), 5, 0.12)


def riveted_tank(r, z0, h, mat, courses=3, segs=44):
    prof = [(0, z0), (r, z0)]
    for i in range(courses):
        a, b = z0 + h * i / courses, z0 + h * (i + 1) / courses
        k = 0.008 * (i % 2)
        prof += [(r + k, a + 0.002), (r + k, b - 0.002)]
    turn(prof + [(r, z0 + h), (0, z0 + h)], mat, segs=segs, angle=30)


def water_tower():
    """Dipòsit d'aigua reblat sobre torre de gelosia de 8 metres."""
    h, b, t = 5.4, 1.45, 0.98
    corners = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
    at = lambda c, z: (c[0] * (b + (t - b) * z / h), c[1] * (b + (t - b) * z / h), z)
    for c in corners:
        box((0.55, 0.55, 0.22), (c[0] * b, c[1] * b, 0.11), "MAT_RvConcrete", 0.02)
        bar(at(c, 0.21), at(c, h), 0.12, 0.12, GRY, 0.004)
        box((0.26, 0.26, 0.02), (at(c, 0.23)[0], at(c, 0.23)[1], 0.228), GRY, 0.003)
    hz, xs = [], []
    lv = (0.35, 2.0, 3.7, 5.3)
    for i in range(4):
        c, d = corners[i], corners[(i + 1) % 4]
        for z in lv[1:]:
            hz.append((at(c, z), at(d, z), 0.075))
        for z0, z1 in zip(lv, lv[1:]):
            xs += [(at(c, z0), at(d, z1), 0.030), (at(d, z0), at(c, z1), 0.030)]
            m = [(p + q) / 2 for p, q in zip(at(c, (z0 + z1) / 2), at(d, (z0 + z1) / 2))]
            box((0.14, 0.02, 0.14) if i % 2 == 0 else (0.02, 0.14, 0.14), m, GRY, 0.0)
    rods(hz, GRY)
    rods(xs, STL)
    # Plataforma i barana
    for s in (-1, 1):
        beam((-1.55, s * 0.70, h + 0.08), (1.55, s * 0.70, h + 0.08), 0.16, 0.09, GRY)
        beam((s * 0.80, -1.55, h + 0.20), (s * 0.80, 1.55, h + 0.20), 0.09, 0.07, GRY)
    turn([(0, h + 0.24), (1.82, h + 0.24), (1.82, h + 0.285), (0, h + 0.285)], PINE, segs=40)
    n = 16
    P = lambda i, z: (1.76 * cos(tau * i / n + 0.196), 1.76 * sin(tau * i / n + 0.196), z)
    gap = 11
    rods([(P(i, h + 0.28), P(i, h + 1.25), 0.035) for i in range(n)] + [(P(i, z), P(i + 1, z), 0.028) for i in range(n) if i != gap for z in (h + 0.75, h + 1.24)], GRY)
    # Cuba
    riveted_tank(1.38, h + 0.28, 2.05, "MAT_RvRustLight", 3)
    for z in (0.30, 0.965, 1.65, 2.31):
        rivets((0, 0), 1.395, 40, h + z, RST, 0.016)
    turn([(1.50, h + 2.30), (1.52, h + 2.33), (0.18, h + 2.86), (0.18, h + 2.92), (0.10, h + 3.0), (0.02, h + 3.22), (0, h + 3.22), (0, h + 2.4), (1.40, h + 2.32), (1.50, h + 2.30)], GRY, segs=32, angle=25)
    # Baixant, escala i indicador de nivell
    cyl(0.09, h + 0.26, (0, 0, (h + 0.34) / 2), GALV, segs=18)
    flange((0, 0, 1.15), 0.092, "z", GALV)
    turn([(0, 0), (0.16, 0), (0.16, 0.05), (0.10, 0.10), (0, 0.10)], CAST, (0, 0, 0), segs=20)
    with group((0, -1.76, 0)):
        ladder(0, 0, 0.0, h + 1.25, 0.42, GRY, 0.30, 0.018)
    for z in (2.0, 3.7):
        y = at((0, -1), z)[1]
        rods([((s * 0.21, -1.76, z), (s * 0.21, y, z), 0.03) for s in (-1, 1)], GRY)
    box((0.10, 0.02, 1.90), (0.55, -1.300, h + 1.28), "MAT_RvPaintWhite", 0.002, (0, 0, 0.40))
    for i in range(9):
        box((0.06, 0.008, 0.012), (0.55 + 0.004, -1.312, h + 0.50 + 0.19 * i), "MAT_FnInk", 0.0, (0, 0, 0.40))
    box((0.13, 0.03, 0.06), (0.552, -1.318, h + 1.10), RED, 0.004, (0, 0, 0.40))


def storage_tank():
    """Dipòsit cilíndric amb escala de gat, barana i boca d'home."""
    r, h = 1.25, 3.4
    turn([(0, 0), (r + 0.18, 0), (r + 0.18, 0.12), (r + 0.10, 0.16), (0, 0.16)], "MAT_RvConcrete", segs=44, angle=30)
    riveted_tank(r, 0.155, h, "MAT_RvPaintCream", 4, 48)
    turn([(r + 0.05, h + 0.15), (r + 0.05, h + 0.19), (0.3, h + 0.40), (0, h + 0.42)], "MAT_RvPaintCream", segs=48, angle=30)
    turn([(r - 0.01, h + 0.09), (r + 0.05, h + 0.09), (r + 0.05, h + 0.155), (r - 0.01, h + 0.155)], "MAT_RvPaintCream", segs=48)
    turn([(r + 0.0, 0.158), (r + 0.09, 0.158), (r + 0.09, 0.18), (r, 0.18)], "MAT_RvPaintCream", segs=48)
    for i in range(1, 4):
        ring(r + 0.008, 0.007, (0, 0, 0.155 + h * i / 4), "MAT_RvPaintCream", a=48, b=6)
    # Escala amb gàbia
    y = -r - 0.17
    ladder(-0.45, y - 0.03, 0.16, h + 1.10, 0.40, YEL, 0.28, 0.016)
    for z in (0.6, 1.8, 3.0):
        rods([((-0.45 + s * 0.20, y, z), (-0.45 + s * 0.20, -(r * r - (0.45 - s * 0.20) ** 2) ** 0.5 + 0.02, z), 0.03) for s in (-1, 1)], YEL)
    hoops = [2.2, 2.9, 3.6, 4.3]
    arc = lambda q, z: (-0.45 - 0.33 * cos(q), y - 0.05 - 0.48 * sin(q), z)
    for z in hoops:
        rods([(arc(pi * k / 8, z), arc(pi * (k + 1) / 8, z), 0.026) for k in range(8)] + [((-0.45 + s * 0.20, y - 0.03, z), (-0.45 + s * 0.33, y - 0.05, z), 0.026) for s in (-1, 1)], YEL)
    rods([(arc(pi * k / 6, 2.2), arc(pi * k / 6, 4.3), 0.020) for k in range(1, 6)], YEL)
    # Barana al sostre
    n = 14
    Q = lambda i, z: ((r - 0.02) * cos(tau * i / n + 0.05), (r - 0.02) * sin(tau * i / n + 0.05), z)
    skip = (9,)
    rods([(Q(i, h + 0.16), Q(i, h + 1.15), 0.030) for i in range(n)] + [(Q(i, z), Q(i + 1, z), 0.026) for i in range(n) if i not in skip for z in (h + 0.65, h + 1.14)], YEL)
    # Boca d'home, canonada i vàlvula, nivell
    with group((0, 0, 0), (0, 0, 0.45)):
        turn([(0, 0), (0.27, 0), (0.27, 0.10), (0.33, 0.10), (0.33, 0.13), (0.32, 0.155), (0, 0.155)], "MAT_RvPaintCream", (0, -r + 0.02, 0.72), X90, 30, 30)
        bolts([(0.295 * cos(tau * k / 14), -r - 0.14, 0.72 + 0.295 * sin(tau * k / 14)) for k in range(14)], 0.016, "y", RST)
        pull(0, -r - 0.134, 0.72, 0.16, IRON, out=0.05)
    with group((0, 0, 0), (0, 0, 1.15)):
        cyl(0.075, 0.42, (0, -r - 0.14, 0.42), GRY, X90, 20)
        flange((0, -r - 0.10, 0.42), 0.075, "y", GRY)
        flange((0, -r - 0.36, 0.42), 0.075, "y", GRY)
        solid([rrect(0.15, 0.10, 0.36, 0.04, 0, -r - 0.22), rrect(0.20, 0.14, 0.42, 0.05, 0, -r - 0.22), rrect(0.13, 0.09, 0.56, 0.03, 0, -r - 0.22)], CAST)
        cyl(0.013, 0.14, (0, -r - 0.22, 0.61), STL, segs=8)
        handwheel(0.10, (0, -r - 0.22, 0.67), (0, 0, 0), RED)
    pipe([(0.75, 0.55, h + 0.20), (0.75, 0.55, h + 0.55), (0.75, 0.85, h + 0.55), (0.75, 0.85, h + 0.42)], 0.045, GRY, 0.10, 12)
    cyl(0.24, 0.07, (0.15, 0.1, h + 0.42), GRY, segs=26, bevel=0.01)


def gate_valve():
    """Vàlvula de comporta de volant entre dues brides (Ø 30 cm, eix a 50 cm)."""
    r, z = 0.15, 0.50
    turn([(0, -0.30), (r, -0.30), (r, -0.17), (r + 0.045, -0.10), (r + 0.055, 0), (r + 0.045, 0.10), (r, 0.17), (r, 0.30), (0, 0.30)], BLU, (0, 0, z), Y90, 32, 50)
    for s in (-1, 1):
        flange((s * 0.286, 0, z), r, "x", BLU, 0.028, 10)
        cyl(r * 0.9, 0.004, (s * 0.301, 0, z), SHADOW, Y90, 28)
    solid([rrect(0.17, 0.34, z - 0.02, 0.07), rrect(0.18, 0.38, z + 0.15, 0.07), rrect(0.17, 0.34, z + 0.29, 0.07)], BLU, 50)
    for zz, w in ((0.295, 0.0), (0.330, 0.004)):
        solid([rrect(0.25 - w, 0.44 - w, z + zz, 0.06), rrect(0.25 - w, 0.44 - w, z + zz + 0.033, 0.06)], BLU)
    bolts([(s * 0.10, y, z + 0.368) for s in (-1, 1) for y in (-0.18, -0.06, 0.06, 0.18)], 0.015, "z", RST)
    solid([rrect(0.15, 0.30, z + 0.36, 0.06), rrect(0.11, 0.18, z + 0.50, 0.05), rrect(0.10, 0.10, z + 0.58, 0.045)], BLU, 50)
    turn([(0, 0), (0.075, 0), (0.075, 0.03), (0.045, 0.04), (0.045, 0.07), (0, 0.07)], CAST, (0, 0, z + 0.575), segs=22)
    for s in (-1, 1):
        pipe([(0, s * 0.055, z + 0.55), (0, s * 0.115, z + 0.66), (0, s * 0.10, z + 0.84), (0, s * 0.03, z + 0.90)], 0.018, BLU, 0.07, 10)
    cyl(0.045, 0.07, (0, 0, z + 0.90), BLU, segs=18, bevel=0.006)
    cyl(0.018, 0.62, (0, 0, z + 0.92), STL, segs=14)
    with group((0, 0, z + 0.965)):
        ring(0.225, 0.017, (0, 0, 0), RED, a=36, b=8)
        turn([(0, -0.025), (0.042, -0.025), (0.042, 0.025), (0, 0.025)], RED, segs=18)
        for i in range(5):
            a = tau * i / 5
            pipe([(0.03 * cos(a), 0.03 * sin(a), 0.0), (0.12 * cos(a + 0.12), 0.12 * sin(a + 0.12), -0.012), (0.22 * cos(a), 0.22 * sin(a), 0)], 0.012, RED, 0.08, 8)
    prism([(-0.15, 0.0), (0.15, 0.0), (0.15, 0.03), (0.06, 0.06), (0.06, 0.24), (0.13, 0.36), (-0.13, 0.36), (-0.06, 0.24), (-0.06, 0.06), (-0.15, 0.03)], "x", -0.05, 0.05, CAST)


PR, PZ, PM = 0.15, 0.50, "MAT_RvGalvanized"


def pipe_straight():
    """Tram recte de 2 m, eix X a 50 cm de terra; les brides acaben exactament a x = ±1."""
    cyl(PR, 1.97, (0, 0, PZ), PM, Y90, 32)
    for s in (-1, 1):
        flange((s * 0.986, 0, PZ), PR, "x", CAST, 0.028, 8)
        turn([(PR - 0.002, 0), (PR + 0.022, 0), (PR + 0.010, 0.03), (PR - 0.002, 0.034)], CAST, (s * 0.972, 0, PZ), (0, -s * pi / 2, 0), 32)
    # Abraçadora de reparació i purga
    turn([(PR - 0.002, -0.09), (PR + 0.012, -0.09), (PR + 0.012, 0.09), (PR - 0.002, 0.09)], RST, (0.34, 0, PZ), Y90, 32)
    for s in (-1, 1):
        box((0.18, 0.05, 0.030), (0.34, s * (PR + 0.030), PZ), RST, 0.004)
        bolts([(0.34 + q, s * (PR + 0.034), PZ + 0.019) for q in (-0.055, 0.055)], 0.013, "z", STL)
    cyl(0.018, 0.08, (-0.45, 0, PZ + PR + 0.03), BRS, segs=12)
    pipe([(-0.45, 0, PZ + PR + 0.06), (-0.45, 0, PZ + PR + 0.09), (-0.45, -0.06, PZ + PR + 0.09)], 0.011, BRS, 0.02, 8)
    box((0.07, 0.010, 0.014), (-0.45, 0, PZ + PR + 0.107), BRS, 0.003)


def pipe_elbow():
    """Colze de 90° en pla: entra per x = -0.6 i surt per y = -0.6."""
    n = 10
    path = [(-0.58, 0, PZ), (-0.40, 0, PZ)] + [(-0.40 + 0.40 * sin(pi / 2 * i / n), -0.40 + 0.40 * cos(pi / 2 * i / n), PZ) for i in range(1, n)] + [(0, -0.40, PZ), (0, -0.58, PZ)]
    pipe(path, PR, PM, 0, 28, 1)
    flange((-0.586, 0, PZ), PR, "x", CAST)
    flange((0, -0.586, PZ), PR, "y", CAST)
    for q in ((-0.40, 0, Y90), (0, -0.40, X90)):
        ring(PR + 0.001, 0.008, (q[0], q[1], PZ), RST, q[2], 28, 6)


def pipe_tee():
    """T de canonada: pas recte a x = ±0.6 i derivació cap a y = -0.6, amb manòmetre."""
    cyl(PR, 1.17, (0, 0, PZ), PM, Y90, 32)
    cyl(PR - 0.004, 0.58, (0, -0.29, PZ), PM, X90, 32)
    turn([(PR - 0.006, 0.0), (PR + 0.040, 0.0), (PR + 0.012, 0.045), (PR - 0.006, 0.05)], PM, (0, -PR * 0.92, PZ), X90, 30, 60)
    for s in (-1, 1):
        flange((s * 0.586, 0, PZ), PR, "x", CAST)
    flange((0, -0.586, PZ), PR, "y", CAST)
    cyl(0.014, 0.12, (0.0, 0, PZ + PR + 0.05), BRS, segs=10)
    dial(0, -0.012, PZ + PR + 0.15, 0.055, 0.7)


def pipe_support():
    """Cavallet de canonada: bressol, abraçadora i potes (eix a 50 cm)."""
    box((0.16, 0.56, 0.014), (0, 0, 0.007), GRY, 0.003)
    bolts([(0, s * 0.24, 0.018) for s in (-1, 1)], 0.014, "z", RST)
    for s in (-1, 1):
        prism([(s * 0.17, 0.013), (s * 0.21, 0.013), (s * 0.13, 0.36), (s * 0.09, 0.36)], "x", -0.045, 0.045, GRY)
    prism([(-0.17, 0.45), (-0.185, 0.45), (-0.17, 0.35), (0.17, 0.35), (0.185, 0.45), (0.17, 0.45)] + [(0.158 * cos(a), PZ + 0.158 * sin(a)) for a in [-0.32 - (pi - 0.64) * i / 12 for i in range(13)]], "x", -0.055, 0.055, GRY)
    pts = [(0.160 * cos(a), PZ + 0.160 * sin(a)) for a in [pi * i / 16 for i in range(17)]]
    out = [(0.172 * cos(a), PZ + 0.172 * sin(a)) for a in [pi * i / 16 for i in range(17)]]
    prism([(0.160, 0.455), (0.172, 0.455)] + out + [(-0.172, 0.455), (-0.160, 0.455)] + pts[::-1], "x", -0.028, 0.028, STL)
    for s in (-1, 1):
        box((0.056, 0.055, 0.010), (0, s * 0.196, 0.462), STL, 0.002)
        cyl(0.008, 0.05, (0, s * 0.202, 0.462), RST, segs=8)
        cyl(0.014, 0.012, (0, s * 0.202, 0.473), RST, segs=6)
    prism([(-0.128, 0.18), (0.128, 0.18), (0.121, 0.21), (-0.121, 0.21)], "x", -0.02, 0.02, GRY)


def cable_reel(r, w, core, cable, turns, layers, cr, hanging=True):
    """Bobina de fusta amb cable enrotllat, dreta sobre les galtes (eix X)."""
    n = 9
    for s in (-1, 1):
        x0 = s * w / 2
        for i in range(n):
            a, b = -r + 2 * r * i / n + 0.003, -r + 2 * r * (i + 1) / n - 0.003
            pts = []
            for side in (1, -1):
                ks = [a + (b - a) * k / 4 for k in range(5)]
                if side < 0:
                    ks = ks[::-1]
                pts += [(side * max(0.0004, r * r - v * v) ** 0.5, r + v) for v in ks]
            prism(pts, "x", min(x0, x0 + s * 0.035), max(x0, x0 + s * 0.035), PINE)
        # Segona capa: anell de reforç creuat, forat i perns
        turn([(r * 0.70, 0), (r * 0.86, 0), (r * 0.86, 0.020), (r * 0.70, 0.020), (r * 0.70, 0)], OAK, (x0 + s * 0.034, 0, r), (0, s * pi / 2, 0), 30, 30)
        turn([(r * 0.075, 0.0), (r * 0.30, 0.0), (r * 0.30, 0.022), (r * 0.075, 0.022)], OAK, (x0 + s * 0.034, 0, r), (0, s * pi / 2, 0), 26, 30)
        cyl(r * 0.077, 0.03, (x0 + s * 0.0355, 0, r), SHADOW, Y90, 16)
        for k in range(6):
            a = tau * k / 6 + 0.2
            cyl(0.016 * r / 0.6, 0.016, (x0 + s * 0.060, r * 0.24 * cos(a), r + r * 0.24 * sin(a)), RST, Y90, 6)
        ring(r - 0.007, 0.006, (x0 + s * 0.0175, 0, r), IRON, Y90, 40, 5)
    cyl(core, w, (0, 0, r), PINE, Y90, 26)
    # Cable: cada capa és una ona de voltes
    rng = random.Random(int(r * 100))
    pr = [(core, -w / 2 + 0.006)]
    k = core + cr * 2 * layers * 0.88
    step = (w - 0.02) / turns
    for i in range(turns):
        z = -w / 2 + 0.010 + step * (i + 0.5)
        lift = 0.0 if i < turns * 0.62 else -cr * 1.7
        for q in range(5):
            a = pi * q / 4
            pr.append((k + lift - cr + cr * sin(a) * 1.0, z - step * 0.5 * cos(a) * 0.98))
    pr.append((core, w / 2 - 0.006))
    turn(pr, cable, (0, 0, r), Y90, 34, 60)
    if hanging:
        x = -w / 2 + 0.010 + step * int(turns * 0.62)
        y0 = -(k - cr) * 0.98
        pipe([(x, y0, r + 0.12), (x, y0 - 0.012, r - 0.10), (x + 0.02, y0 - 0.05, cr * 2.5), (x + 0.10, -r - 0.28, cr), (x + 0.36, -r - 0.36, cr), (x + 0.46, -r - 0.22, cr)], cr * 0.92, cable, 0.22, 8, 6)


def hoist_tripod():
    """Polipast de cadena sobre trípode, amb un motor vell penjat."""
    top = (0, 0, 2.55)
    for i in range(3):
        a = tau * i / 3 + pi / 6
        f = (1.05 * cos(a), 1.05 * sin(a), 0.02)
        pipe([f, (0.09 * cos(a), 0.09 * sin(a), 2.52)], 0.034, YEL, 0, 14, 1)
        turn([(0, 0), (0.085, 0), (0.085, 0.012), (0.05, 0.03), (0, 0.03)], IRON, (f[0], f[1], 0), segs=18)
        g = tau * (i + 1) / 3 + pi / 6
        chain((0.74 * cos(a), 0.74 * sin(a), 0.80), (0.74 * cos(g), 0.74 * sin(g), 0.80), 0.030)
        cyl(0.045, 0.05, (0.735 * cos(a), 0.735 * sin(a), 0.80), IRON, segs=14)
    turn([(0, -0.05), (0.13, -0.05), (0.15, -0.03), (0.15, 0.02), (0.08, 0.05), (0, 0.055)], IRON, top, segs=24)
    ring(0.045, 0.012, (0, 0, 2.46), STL, X90, 18, 8)
    # Cos del polipast
    pipe([(0, 0, 2.425), (0, 0, 2.36)], 0.014, STL, 0, 10, 1)
    turn([(0, -0.055), (0.095, -0.055), (0.115, -0.045), (0.115, 0.045), (0.095, 0.055), (0, 0.055)], RED, (0, 0, 2.25), X90, 26)
    box((0.08, 0.10, 0.09), (0, 0, 2.345), RED, 0.010)
    wheel(0.125, 0.030, (0, 0.085, 2.25), X90, IRON, 5, 0.14)
    chain((0.055, 0, 2.16), (0.012, 0, 1.40), 0.016)
    chain((-0.118, 0.085, 2.24), (-0.10, 0.085, 1.05), 0.018)
    chain((0.118, 0.085, 2.24), (0.02, 0.085, 1.02), 0.018)
    chain((-0.10, 0.085, 1.05), (0.02, 0.085, 1.02), 0.018)
    # Ganxo
    box((0.05, 0.045, 0.08), (0.01, 0, 1.375), RED, 0.010)
    pipe([(0.01, 0, 1.34), (0.01, 0, 1.30), (0.055, 0, 1.265), (0.045, 0, 1.205), (0.0, 0, 1.19), (-0.035, 0, 1.225)], 0.012, STL, 0.03, 10, 4, 0.007)
    # Càrrega: bloc de motor amb eslingues
    for s in (-1, 1):
        pipe([(0.005, 0, 1.20), (s * 0.22, s * 0.05, 0.96)], 0.007, STL, 0, 6, 1)
        ring(0.022, 0.006, (s * 0.22, s * 0.05, 0.945), STL, X90, 12, 6)
    solid([rrect(0.40, 0.22, 0.50, 0.04), rrect(0.52, 0.28, 0.56, 0.03), rrect(0.54, 0.30, 0.66, 0.03), rrect(0.54, 0.24, 0.72, 0.02), rrect(0.54, 0.24, 0.88, 0.02), rrect(0.50, 0.20, 0.93, 0.03)], CAST)
    for i in range(4):
        cyl(0.030, 0.05, (-0.19 + 0.127 * i, -0.13, 0.82), RST, X90, 14)
    turn([(0, 0), (0.11, 0), (0.11, 0.03), (0.05, 0.04), (0, 0.04)], IRON, (0.268, 0, 0.66), Y90, 24)


def pallet_jack():
    """Transpaleta manual; les forques miren enrere i el timó cap al davant."""
    for s in (-1, 1):
        x = s * 0.19
        with group((x, 0, 0)):
            solid([[(px * k, y, 0.085 + pz) for px, pz in ((-0.078, -0.028), (-0.070, -0.028), (-0.066, 0.002), (0.066, 0.002), (0.070, -0.028), (0.078, -0.028), (0.078, 0.006), (0.072, 0.012), (-0.072, 0.012), (-0.078, 0.006))]
                   for y, k in ((-0.42, 1.0), (0.60, 1.0), (0.70, 0.72))], YEL)
            for y in (0.42, 0.52):
                cyl(0.036, 0.085, (0, y, 0.036), "MAT_RvPlasticWhite", Y90, 18)
                box((0.12, 0.018, 0.018), (0, y, 0.040), STL, 0.0)
            bar((0, -0.40, 0.055), (0, 0.40, 0.045), 0.03, 0.014, IRON, 0.0)
    box((0.55, 0.08, 0.17), (0, -0.44, 0.155), YEL, 0.014)
    prism([(-0.26, 0.235), (0.26, 0.235), (0.10, 0.44), (-0.10, 0.44)], "y", -0.462, -0.452, YEL)
    # Bomba hidràulica i rodes de direcció
    cyl(0.052, 0.30, (0, -0.54, 0.27), IRON, segs=20, bevel=0.006)
    cyl(0.022, 0.12, (0, -0.54, 0.46), STL, segs=14)
    box((0.15, 0.15, 0.06), (0, -0.52, 0.50), YEL, 0.010)
    box((0.11, 0.12, 0.09), (0, -0.60, 0.20), IRON, 0.010)
    for s in (-1, 1):
        tyre(0.088, 0.050, (s * 0.085, -0.54, 0.088), rim="MAT_FnSteel")
    cyl(0.012, 0.24, (0, -0.54, 0.088), STL, Y90, 10)
    # Timó
    pipe([(0, -0.60, 0.21), (0, -0.70, 0.30), (0, -0.90, 1.00)], 0.017, YEL, 0.05, 12)
    ringp = [(-0.02, 0, 0.0), (-0.12, 0, 0.09), (-0.13, 0, 0.20), (0.13, 0, 0.20), (0.12, 0, 0.09), (0.02, 0, 0.0)]
    with group((0, -0.90, 0.99), (0.28, 0, 0)):
        pipe(ringp, 0.013, YEL, 0.05, 10)
        cyl(0.018, 0.15, (0, 0, 0.20), RUB, Y90, 14)
        pipe([(0, -0.012, 0.02), (0, -0.035, 0.10), (0, -0.02, 0.165)], 0.006, IRON, 0.02, 8)
        ball(0.012, (0, -0.02, 0.168), "MAT_RvPlasticRed", segs=8)


def drum(x, y, z, mat, rot=(0, 0, 0), open_=False, band=None):
    """Bidó de 200 litres amb cèrcols, vores i taps."""
    r, h = 0.290, 0.88
    with group((x, y, z), rot):
        prof = [(0, 0.012), (r - 0.012, 0.012), (r - 0.010, 0.0), (r + 0.004, 0.0), (r + 0.004, 0.014), (r, 0.018)]
        for q in (0.30, 0.58):
            prof += [(r, q - 0.022), (r + 0.011, q - 0.006), (r + 0.011, q + 0.006), (r, q + 0.022)]
        prof += [(r, h - 0.018), (r + 0.004, h - 0.014), (r + 0.004, h), (r - 0.010, h)]
        prof += [(r - 0.012, 0.35), (0, 0.35)] if open_ else [(r - 0.012, h - 0.014), (0, h - 0.014)]
        turn(prof, mat, segs=32, angle=35)
        if not open_:
            cyl(0.034, 0.012, (0.17, 0.05, h - 0.010), STL, segs=12)
            cyl(0.016, 0.012, (-0.19, -0.04, h - 0.010), STL, segs=10)
        if band:
            cyl(r + 0.0015, 0.18, (0, 0, 0.44), band, segs=32)


def drum_cluster():
    """Bidons en un palet, amb un de tombat i un d'obert."""
    pallet(1.24, 1.24)
    for x, y, m, b in ((-0.31, 0.30, NAVY, None), (0.31, 0.31, RED, "MAT_RvPaintCream"), (0.30, -0.31, NAVY, None), (-0.31, -0.31, "MAT_FnRust", None)):
        drum(x, y, 0.144, m, (0, 0, x * 5 + y), band=b)
    drum(-0.03, 0.02, 1.028, YEL, (0, 0, 0.7))
    with group((0.72, -0.98, 0.0), (0, 0, 0.5)):
        drum(-0.44, 0, 0.300, "MAT_RvPaintForest", (0, pi / 2, 0), band="MAT_RvPaintCream")
        for s in (-1, 1):
            prism([(s * 0.22, 0.0), (s * 0.38, 0.0), (s * 0.27, 0.13)], "x", -0.10, 0.02, PINE)
    drum(-0.72, -1.05, 0.0, "MAT_RvRustLight", (0, 0, 1.0), open_=True)
    pipe([(-0.80, -1.02, 0.36), (-0.66, -1.12, 1.22)], 0.017, PINE, 0, 8, 1)
    cyl(0.272, 0.006, (-0.72, -1.05, 0.52), "MAT_FnStain", segs=28)


def waste_skip():
    """Contenidor de runa i ferralla amb la boca oberta."""
    l, w, h, t = 3.10, 1.62, 1.18, 0.030
    outer = [rect(1.90, w, 0.10), rect(2.05, w, 0.30), rect(l, w, h)]
    inner = [rect(l - 2 * t, w - 2 * t, h), rect(2.05 - 2 * t, w - 2 * t, 0.33), rect(1.88, w - 2 * t, 0.16)]
    shell(outer, inner, ORG, 25)
    # Vora, nervis i orelles d'hissar
    for s in (-1, 1):
        box((l + 0.10, 0.075, 0.075), (0, s * (w / 2 + 0.010), h - 0.010), ORG, 0.008)
        box((0.075, w + 0.02, 0.075), (s * (l / 2 + 0.012), 0, h - 0.0115), ORG, 0.008)
        for x in (-0.82, -0.28, 0.28, 0.82):
            box((0.06, 0.055, 0.90), (x, s * (w / 2 + 0.020), 0.64), ORG, 0.006)
        for x in (-0.95, 0.95):
            cyl(0.045, 0.13, (x + 0.12 * (1 if x > 0 else -1), s * (w / 2 + 0.07), 0.80), IRON, X90, 16)
            cyl(0.065, 0.02, (x + 0.12 * (1 if x > 0 else -1), s * (w / 2 + 0.13), 0.80), IRON, X90, 16)
        beam((-0.95, s * 0.55, 0.06), (0.95, s * 0.55, 0.06), 0.12, 0.10, IRON)
    # Contingut
    rubble(78, 1.12, 0.62, 0.72, 0.16, 0.40, ("MAT_RvConcrete", "MAT_RvBrickPlain", "MAT_RvPlasterWhite", "MAT_RvBrickPlain"), 11, 0.22)
    solid([rect(1.92, w - 0.08, 0.32), rect(2.48, w - 0.08, 0.80), rect(1.7, 0.9, 0.95)], "MAT_RvConcrete", 20)
    for a, b in (((-1.2, -0.3, 0.80), (0.5, 0.5, 1.52)), ((-0.6, 0.45, 0.85), (1.45, -0.25, 1.40)), ((0.2, -0.60, 0.80), (1.60, 0.10, 1.62))):
        bar(a, b, 0.14, 0.03, "MAT_RvWoodGrey", 0.003)
    for i in range(5):
        rng = random.Random(i)
        x = -0.9 + 0.2 * i
        pipe([(x, 0.2, 0.85), (x + rng.uniform(-0.1, 0.3), rng.uniform(-0.3, 0.3), 1.30), (x + rng.uniform(-0.2, 0.5), rng.uniform(-0.6, 0.6), 1.45)], 0.009, RST, 0.15, 6)
    pipe([(1.0, -0.4, 0.85), (0.7, -0.1, 1.35), (0.15, 0.1, 1.42)], 0.06, RST, 0.12, 14)


def hopper():
    """Tremuja de xapa sobre quatre potes, amb comporta de palanca."""
    m = GRY
    z0, z1, z2 = 1.30, 2.45, 3.05
    outer = [rect(0.30, 0.30, z0 - 0.16), rect(0.30, 0.30, z0), rect(1.56, 1.56, z1), rect(1.56, 1.56, z2)]
    inner = [rect(1.52, 1.52, z2), rect(1.52, 1.52, z1 + 0.01), rect(0.27, 0.27, z0), rect(0.27, 0.27, z0 - 0.16)]
    shell(outer + inner, [outer[0]], m, 25)
    for z, w in ((z1, 1.60), (z2 - 0.03, 1.62)):
        for s in (-1, 1):
            box((w, 0.05, 0.07), (0, s * (w / 2 - 0.015), z), m, 0.004)
            box((0.05, w - 0.10, 0.066), (s * (w / 2 - 0.015), 0, z), m, 0.004)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.09, 0.09, z2 - 0.08), (sx * 0.80, sy * 0.80, (z2 - 0.08) / 2 + 0.01), BLU, 0.004)
            box((0.22, 0.22, 0.016), (sx * 0.80, sy * 0.80, 0.008), BLU, 0.003)
            bolts([(sx * 0.80 + q * 0.08, sy * 0.80 + q * 0.08, 0.02) for q in (-1, 1)], 0.012, "z", RST)
    items = []
    for s in (-1, 1):
        items += [((-0.80, s * 0.80, 0.25), (0.80, s * 0.80, 1.45), 0.045), ((0.80, s * 0.80, 0.25), (-0.80, s * 0.80, 1.45), 0.045)] if s > 0 else [((-0.80, -0.80, 1.90), (-0.35, -0.80, 2.42), 0.045), ((0.80, -0.80, 1.90), (0.35, -0.80, 2.42), 0.045)]
        items += [((s * 0.80, -0.80, 0.25), (s * 0.80, 0.80, 1.45), 0.045), ((s * 0.80, 0.80, 0.25), (s * 0.80, -0.80, 1.45), 0.045)]
    rods(items, BLU)
    # Nervis de la piràmide
    for s in (-1, 1):
        bar((0, s * 0.165, z0 + 0.02), (0, s * 0.785, z1 - 0.02), 0.010, 0.05, m, 0.0)
        bar((s * 0.165, 0, z0 + 0.02), (s * 0.785, 0, z1 - 0.02), 0.05, 0.010, m, 0.0)
    # Comporta
    for s in (-1, 1):
        box((0.05, 0.46, 0.035), (s * 0.165, -0.06, z0 - 0.16), IRON, 0.004)
    box((0.29, 0.36, 0.010), (0, -0.14, z0 - 0.168), STL, 0.002)
    pipe([(0, -0.30, z0 - 0.165), (0, -0.40, z0 - 0.165), (0.0, -0.42, z0 - 0.30), (0.0, -0.44, z0 - 0.62)], 0.014, RED, 0.05, 10)
    cyl(0.020, 0.13, (0, -0.443, z0 - 0.60), RUB, segs=12)
    # Gra al fons i vibrador
    solid([rect(1.46, 1.46, z1 + 0.22), rect(1.0, 1.0, z1 + 0.34, 0.05, 0.05), rect(0.3, 0.3, z1 + 0.42, 0.10, 0.08)], "MAT_RvSand", 80)
    with group((0.40, 0, 1.66), (0, -0.74, 0)):
        motor((0.02, 0, -0.02), 0.07, 0.20, ORG, (pi, 0, 0))
    ladder(-0.62, -0.88, 0.0, z2 + 0.02, 0.34, BLU, 0.28, 0.014)
    # Tapís de gra caigut
    turn([(0.36, 0.0), (0.27, 0.04), (0.12, 0.17), (0.03, 0.22), (0, 0.222)], "MAT_RvSand", (0, 0, 0), segs=22, angle=80)


def sack_conveyor():
    """Cinta inclinada portàtil amb sacs pujant."""
    ang = 0.32
    L_ = 3.6
    with group((0, 0, 0.98), (0, -ang, 0)):
        for s in (-1, 1):
            prism([(s * 0.30, -0.08), (s * 0.35, -0.08), (s * 0.35, -0.070), (s * 0.312, -0.070), (s * 0.312, 0.070), (s * 0.35, 0.070), (s * 0.35, 0.08), (s * 0.30, 0.08)], "x", -L_ / 2, L_ / 2, YEL)
        for x in (-L_ / 2 + 0.07, L_ / 2 - 0.07):
            cyl(0.080, 0.56, (x, 0, 0), STL, X90, 22)
            cyl(0.018, 0.76, (x, 0, 0), STL, X90, 10)
            for s in (-1, 1):
                box((0.12, 0.02, 0.10), (x, s * 0.358, 0), IRON, 0.004)
        n = 8
        x1 = L_ / 2 - 0.07
        prof = [(x1 + 0.083 * sin(pi * i / n), 0.083 * cos(pi * i / n)) for i in range(n + 1)] + [(-x1 - 0.083 * sin(pi * i / n), -0.083 * cos(pi * i / n)) for i in range(n + 1)]
        inn = [(x1 + 0.075 * sin(pi * i / n), 0.075 * cos(pi * i / n)) for i in range(n + 1)] + [(-x1 - 0.075 * sin(pi * i / n), -0.075 * cos(pi * i / n)) for i in range(n + 1)]
        solid([[(u, -0.27, v) for u, v in prof], [(u, 0.27, v) for u, v in prof], [(u, 0.27, v) for u, v in inn], [(u, -0.27, v) for u, v in inn], [(u, -0.27, v) for u, v in prof]], RUB, 40)
        for i in range(9):
            box((0.018, 0.52, 0.022), (-1.6 + 0.4 * i, 0, 0.092), RUB, 0.003)
        for i in range(5):
            cyl(0.028, 0.60, (-1.2 + 0.6 * i, 0, 0.040), STL, X90, 12)
        for i, x in enumerate((-1.02, -0.05, 1.05)):
            cloth_sack((0.42, 0.66, 0.17), (x, 0.01, 0.088), "MAT_RvBurlap", (0.06, -0.1, 0.04)[i], i + 2)
        motor((-0.10, 0, -0.42), 0.095, 0.26, GRY, (0, 0, pi / 2))
        box((0.34, 0.66, 0.012), (-0.10, 0, -0.426), YEL, 0.003)
        for s in (-1, 1):
            box((0.05, 0.012, 0.36), (-0.24, s * 0.323, -0.25), YEL, 0.0)
            box((0.05, 0.012, 0.36), (0.04, s * 0.323, -0.25), YEL, 0.0)
    # Peu amb rodes i puntal regulable
    for s in (-1, 1):
        y = s * 0.40
        bar((-0.85, y, 0.17), (0.55, y, 1.14), 0.05, 0.05, YEL)
        bar((0.80, y * 0.99, 0.03), (0.05, y * 0.99, 0.98), 0.045, 0.045, YEL)
        tyre(0.17, 0.07, (-0.85, s * 0.48, 0.17), X90, GRY)
        box((0.16, 0.08, 0.02), (0.80, y, 0.010), IRON, 0.003)
    cyl(0.018, 1.02, (-0.85, 0, 0.17), STL, X90, 10)
    cyl(0.018, 0.80, (0.80, 0, 0.09), YEL, X90, 10)
    cyl(0.018, 0.84, (0.42, 0, 1.05), YEL, X90, 10)


def shelf_loaded():
    """Prestatgeria industrial de càrrega amb bidons, caixes, bobines i peces."""
    w, d, h = 2.10, 0.62, 2.25
    lv = (0.16, 0.74, 1.32, 1.90)
    for x in (-w / 2, w / 2):
        for y in (-d / 2 + 0.025, d / 2 - 0.025):
            box((0.055, 0.050, h), (x, y, h / 2 + 0.006), BLU, 0.003)
            box((0.10, 0.09, 0.008), (x, y, 0.004), IRON, 0.0)
        for i in range(9):
            box((0.012, 0.004, 0.030), (x, -d / 2 - 0.0015, 0.30 + 0.22 * i), SHADOW, 0.0)
        rods([((x, -d / 2 + 0.04, 0.25 + 0.55 * i), (x, d / 2 - 0.04, 0.80 + 0.55 * i), 0.022) for i in range(3)], BLU)
    rods([((-w / 2, d / 2 - 0.014, 0.20), (w / 2, d / 2 - 0.014, 1.95), 0.020), ((w / 2, d / 2 - 0.027, 0.20), (-w / 2, d / 2 - 0.027, 1.95), 0.020)], STL)
    for z in lv:
        for s in (-1, 1):
            box((w - 0.052, 0.040, 0.085), (0, s * (d / 2 - 0.026), z - 0.030), ORG, 0.004)
        for i in range(5):
            box((w - 0.06, 0.112, 0.020), (0, -0.232 + 0.116 * i, z + 0.0215), PINE, 0.002)
    T = 0.0325
    # Baix: motor vell, engranatge i galledes
    with group((-0.66, 0.02, lv[0] + T), (0, 0, 0.12)):
        motor((0, 0, 0), 0.15, 0.40, GRN)
    with group((-0.12, 0.05, lv[0] + T)):
        turn([(0.05, 0), (0.17, 0), (0.17, 0.05), (0.10, 0.06), (0.09, 0.10), (0.05, 0.10)], CAST, segs=30, angle=30)
        for i in range(22):
            a = tau * i / 22
            box((0.028, 0.024, 0.048), (0.180 * cos(a), 0.180 * sin(a), 0.025), CAST, 0.0, (0, 0, a))
    for i, x in enumerate((0.38, 0.72)):
        with group((x, 0.0, lv[0] + T)):
            turn([(0, 0), (0.12, 0), (0.15, 0.29), (0.156, 0.295), (0.146, 0.295), (0.118, 0.02), (0, 0.02)], ("MAT_RvGalvanized", "MAT_RvPlasticBlack")[i], segs=24)
            pipe([(-0.15, 0, 0.27), (-0.14, -0.10, 0.20), (0.14, -0.10, 0.20), (0.15, 0, 0.27)], 0.004, STL, 0.08, 6)
            cyl(0.136, 0.01, (0, 0, 0.20), ("MAT_FnStain", RST)[i], segs=22)
    # Segon nivell: cartrons, caixa d'eines
    z = lv[1] + T
    carton((0.44, 0.40, 0.30), (-0.74, 0.02, z), 0.05, seed=2)
    with group((-0.13, -0.03, z), (0, 0, -0.08)):
        toolbox()
    for i in range(3):
        can(0.30 + 0.17 * i, 0.08, z, 0.075, 0.19, None)
        cyl(0.0755, 0.11, (0.30 + 0.17 * i, 0.08, z + 0.09), (RED, "MAT_RvPaintCream", BLU)[i], segs=16)
    for i in range(4):
        can(0.28 + 0.15 * i, -0.16, z, 0.05, 0.115, i, lite=True)
    # Tercer: calaixos de peces i bobina
    z = lv[2] + T
    for i in range(4):
        with group((-0.86 + 0.235 * i, -0.02, z)):
            shell([rect(0.19, 0.36, 0.0), rect(0.215, 0.42, 0.16)], [rect(0.205, 0.41, 0.16), rect(0.180, 0.35, 0.008)], ("MAT_RvPlasticRed", "MAT_RvPlasticBlue", "MAT_RvPlasticYellow", "MAT_RvPlasticBlue")[i], 25)
            rng = random.Random(i)
            solid([rect(0.186, 0.37, 0.05), rect(0.195, 0.39, 0.10), rect(0.10, 0.2, 0.12)], (RST, STL, BRS, IRON)[i], 50)
            for k in range(4):
                cyl(0.010, 0.05, (rng.uniform(-0.07, 0.07), rng.uniform(-0.15, 0.15), 0.118), (RST, STL, BRS, IRON)[i], (pi / 2, rng.uniform(-1, 1), rng.uniform(0, 3)), 6)
            label(0, -0.206, 0.09, 0.07, 0.03)
    with group((0.30, 0.03, z), (0, 0, 0.2)):
        for k in range(4):
            ring(0.15 - 0.004 * (k % 2), 0.015, (0.004 * k, 0, 0.016 + 0.027 * k), RUB, a=16, b=6)
    with group((0.74, 0.02, z)):
        crate = "MAT_RvWoodGrey"
        for k in range(3):
            for s in (-1, 1):
                box((0.46, 0.016, 0.085), (0, s * 0.18, 0.050 + 0.10 * k), crate, 0.003)
                box((0.016, 0.34, 0.085), (s * 0.222, 0, 0.050 + 0.10 * k), crate, 0.003)
        box((0.43, 0.35, 0.014), (0, 0, 0.012), crate, 0.0)
        for k in range(4):
            bottle(-0.16 + 0.08 * k, -0.06 + 0.10 * (k % 2), 0.02, 0.036, 0.27, ("MAT_FnGlassGreen", "MAT_FnGlassAmber")[k % 2], tag=False)
    # Dalt: bidonets i rotllos
    z = lv[3] + T
    for i, m in enumerate((RED, "MAT_RvPaintOlive")):
        x = -0.80 + 0.36 * i
        solid([rrect(0.30, 0.15, z, 0.03, x), rrect(0.30, 0.15, z + 0.36, 0.03, x), rrect(0.25, 0.11, z + 0.395, 0.03, x)], m, 40)
        rods([((x - 0.11, -0.078, z + 0.06), (x + 0.11, -0.078, z + 0.31), 0.016), ((x + 0.11, -0.078, z + 0.06), (x - 0.11, -0.078, z + 0.31), 0.016)], m)
        cyl(0.028, 0.05, (x + 0.09, 0, z + 0.41), m, segs=14)
        pipe([(x - 0.09, 0, z + 0.39), (x - 0.08, 0, z + 0.435), (x + 0.03, 0, z + 0.435), (x + 0.04, 0, z + 0.39)], 0.010, m, 0.02, 8)
    for i in range(3):
        with group((0.12 + 0.13 * i, 0.0, z + 0.062), X90):
            turn([(0.018, -0.26), (0.060, -0.26), (0.062, -0.255), (0.062, 0.255), (0.060, 0.26), (0.018, 0.26), (0.018, -0.26)], ("MAT_RvBurlap", "MAT_RvTarpBlue", "MAT_RvCanvasSand")[i], segs=14)
    carton((0.36, 0.36, 0.24), (0.78, 0.0, z), 0.12, seed=9)
    dark = {k: RUB for k in (SHADOW, BLK, "MAT_RvPlasticBlack", "MAT_FnStain", "MAT_FnInk", BAK)}
    same = {IRON: CAST, "MAT_FnChrome": STL, "MAT_FnZinc": STL, GALV: STL, "MAT_FnRed": RED, "MAT_RvPlasticRed": RED, "MAT_FnMustardPlastic": "MAT_RvPlasticYellow", "MAT_RvPlasticBlue": BLU,
            "MAT_RvTarpBlue": BLU, "MAT_RvPaintCream": "MAT_FnPaper", "MAT_FnPaperOld": "MAT_FnPaper", "MAT_FnTape": "MAT_FnCard", "MAT_RvCanvasSand": "MAT_RvBurlap",
            "MAT_FnGlassAmber": "MAT_FnGlassGreen", "MAT_RvWoodGrey": PINE, "MAT_RvPaintOlive": GRN}
    merge({**dark, **same})


ASSETS = {
    "RV_BoilerVertical": (boiler_vertical, "Caldera vertical reblada amb el fogar obert", "terra", ["fàbrica", "hospital", "motel", "búnker", "vapor"]),
    "RV_BoilerLancashire": (boiler_horizontal, "Caldera de vapor horitzontal de dos fogars sobre bressol de maó", "terra", ["fàbrica", "hospital", "vapor"]),
    "RV_WaterTower": (water_tower, "Dipòsit d'aigua elevat amb torre de gelosia i escala (8,6 m)", "terra", ["exterior", "fàbrica", "poble", "campament", "aigua"]),
    "RV_StorageTankLadder": (storage_tank, "Dipòsit cilíndric amb escala de gàbia, barana i boca d'home", "terra", ["exterior", "fàbrica", "port", "aigua"]),
    "RV_GateValve": (gate_valve, "Vàlvula de comporta gran de volant, eix a 50 cm", "terra", ["canonades", "fàbrica", "clavegueram", "aigua"]),
    "RV_PipeStraight": (pipe_straight, "Canonada modular: tram recte de 2 m, eix X a 50 cm", "terra", ["canonades", "fàbrica", "clavegueram", "búnker"]),
    "RV_PipeElbow": (pipe_elbow, "Canonada modular: colze pla, boques a x = -0,6 i davant a 0,6", "terra", ["canonades", "fàbrica", "clavegueram", "búnker"]),
    "RV_PipeTee": (pipe_tee, "Canonada modular: T amb manòmetre, boques a 0,6 m", "terra", ["canonades", "fàbrica", "clavegueram", "búnker"]),
    "RV_PipeSupport": (pipe_support, "Canonada modular: suport amb abraçadora, eix a 50 cm", "terra", ["canonades", "fàbrica", "clavegueram", "búnker"]),
    "RV_CableReelLarge": (lambda: cable_reel(0.72, 0.86, 0.34, "MAT_FnRubber", 17, 4, 0.024), "Bobina gran de fusta amb cable elèctric", "terra", ["fàbrica", "obra", "exterior", "energia"]),
    "RV_CableReelSmall": (lambda: cable_reel(0.34, 0.40, 0.15, "MAT_RvPlasticOrange", 15, 5, 0.013), "Bobina petita amb cable taronja", "terra", ["taller", "obra", "energia"]),
    "RV_HoistTripod": (hoist_tripod, "Polipast de cadena sobre trípode amb un bloc de motor penjat", "terra", ["taller", "fàbrica", "obra"]),
    "RV_PalletJack": (pallet_jack, "Transpaleta manual", "terra", ["magatzem", "fàbrica", "mercat", "moll"]),
    "RV_DrumCluster": (drum_cluster, "Bidons apilats en un palet, un de tombat i un d'obert", "terra", ["fàbrica", "moll", "campament", "exterior"]),
    "RV_WasteSkip": (waste_skip, "Contenidor de runa ple", "terra", ["obra", "carrer", "exterior", "fàbrica"]),
    "RV_Hopper": (hopper, "Tremuja de xapa amb comporta de palanca", "terra", ["fàbrica", "obra", "exterior"]),
    "RV_SackConveyor": (sack_conveyor, "Cinta transportadora inclinada amb sacs", "terra", ["fàbrica", "moll", "magatzem"]),
    "RV_IndustrialShelfLoaded": (shelf_loaded, "Prestatgeria industrial plena de material", "terra", ["magatzem", "fàbrica", "taller", "búnker"]),
}
