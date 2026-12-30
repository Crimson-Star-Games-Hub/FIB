"""Mercat d'El Raso: el banc de fabricació del taller (`HE_CraftingBench`).

Davant cap a -Y. El rètol del taller es repenja a les potes de davant, que han
de quedar a y = -0,3725, i la llum dinàmica surt de la bombeta, a (0, -0,15, 2).
"""
from math import cos, pi, sin, tau
from random import Random

from furn_lib import add, ball, bar, box, cyl, group, loft, pipe, ring, sheet, turn
from furn_home_small import hammer, spanner, toolbox

WOODS = ("MAT_FnPine", "MAT_FnOak")
PINE, OAK, IRON, STEEL = "MAT_FnPine", "MAT_FnOak", "MAT_FnIron", "MAT_FnSteel"
RED, RUBBER, BRASS, PAPER = "MAT_FnRed", "MAT_FnRubber", "MAT_FnBrass", "MAT_FnPaper"
FRONT, TOP = -0.3725, 0.88
BOARD_Y = 0.405


def _table(rng):
    """Taula de fuster: potes gruixudes, travessers, tauler de taulons i lleixa."""
    for s in (-1, 1):
        for y in (FRONT + 0.045, 0.40):
            box((0.09, 0.09, 0.80), (s * 0.83, y, 0.40), OAK, 0.008, segs=2)
        for z in (0.21, 0.75):
            box((0.055, 0.70, 0.10), (s * 0.83, 0.036, z), OAK, 0.006)
        for y in (FRONT + 0.045, 0.40):
            for z in (0.735, 0.775):
                cyl(0.009, 0.012, (s * 0.83 + 0.018 * (1 if z > 0.75 else -1), y - 0.049, z), STEEL, (pi / 2, 0, 0), 6)
    for y in (FRONT + 0.045, 0.40):
        box((1.60, 0.05, 0.12), (0, y, 0.735), OAK, 0.006)
    # El tauler: sis taulons amb els caps desiguals
    for i in range(6):
        l = 1.92 + rng.uniform(-0.03, 0.03)
        box((l, 0.1405, 0.062), (rng.uniform(-0.008, 0.008), -0.365 + 0.143 * i, TOP - 0.031 + rng.uniform(-0.0015, 0.0015)), PINE, 0.006, (rng.uniform(-0.004, 0.004), 0, 0), 2)
    for i in range(4):
        box((1.72, 0.158, 0.024), (rng.uniform(-0.01, 0.01), -0.215 + 0.166 * i, 0.272), PINE, 0.004)


def _board(rng):
    """Tauler d'eines de taulons drets amb llistó i ganxos."""
    n = 11
    for i in range(n):
        w = 1.80 / n
        box((w - 0.004, 0.020, 0.93 + rng.uniform(-0.02, 0.012)), (-0.90 + w * (i + 0.5), BOARD_Y, TOP + 0.475), PINE, 0.003)
    for z in (TOP + 0.10, TOP + 0.84):
        box((1.84, 0.028, 0.075), (0, BOARD_Y + 0.0235, z), OAK, 0.004)
    for s in (-1, 1):
        box((0.06, 0.050, 1.13), (s * 0.925, BOARD_Y + 0.012, TOP + 0.545), OAK, 0.006)


def _hook(x, z):
    f = BOARD_Y - 0.010
    pipe([(x, f + 0.004, z), (x, f - 0.045, z), (x, f - 0.052, z + 0.018)], 0.0032, STEEL, 0.008, 6)


def _hang(x, z, a, fn):
    """Eina plana penjada del tauler: el seu pla passa a ser el de la fusta."""
    with group((x, BOARD_Y - 0.040, z), (pi / 2, a, 0)):
        fn()


def _handle(l, r, mat, x=0.0):
    turn([(0, 0), (r * 0.7, 0.002), (r, l * 0.12), (r * 0.82, l * 0.45), (r, l * 0.85), (r * 0.6, l), (0, l)], mat, (x, 0, 0.018), (0, pi / 2, 0), 14)


def _screwdriver(mat, l):
    _handle(0.10, 0.015, mat, -0.10)
    pipe([(-0.002, 0, 0.018), (l, 0, 0.018)], 0.0036, STEEL, 0, 8, 1)
    box((0.016, 0.009, 0.002), (l, 0, 0.018), STEEL, 0.0)


def _saw():
    """Xerrac: fulla trapezoidal dentada i mànec de fusta foradat."""
    n = 30
    up = [(0.03 + 0.52 * i / n, 0.060 - 0.034 * i / n) for i in range(n + 1)]
    low = [(0.03 + 0.52 * i / n, -0.050 - (0.007 if i % 2 else 0.0)) for i in range(n + 1)]
    rings = [[(x, a, 0.016), (x, b, 0.016), (x, b, 0.0185), (x, a, 0.0185)] for (x, a), (_, b) in zip(up, low)]
    add(loft(rings, "Fulla", STEEL))
    ring(0.050, 0.016, (-0.012, 0.0, 0.0172), OAK, a=20, b=8)
    box((0.075, 0.10, 0.021), (0.052, 0.002, 0.0172), OAK, 0.006)
    for y in (-0.025, 0.028):
        cyl(0.007, 0.024, (0.06, y, 0.0172), BRASS, segs=10)


def _pliers():
    for s in (-1, 1):
        pipe([(0, s * 0.004, 0.016), (-0.045, s * 0.022, 0.016), (-0.135, s * 0.020, 0.016)], 0.0068, RED, 0.03, 8)
        add(loft([[(0.0, 0.0, 0.009), (0.0, s * 0.014, 0.009), (0.0, s * 0.014, 0.023), (0.0, 0.0, 0.023)],
                  [(0.060, 0.0, 0.013), (0.060, s * 0.004, 0.013), (0.060, s * 0.004, 0.019), (0.060, 0.0, 0.019)]], "Boca", STEEL))
    cyl(0.011, 0.018, (0, 0, 0.016), STEEL, segs=14)


def _brace():
    """Filaberquí de fuster."""
    pipe([(-0.20, 0, 0.022), (-0.13, 0, 0.022), (-0.11, 0.085, 0.022), (0.03, 0.085, 0.022), (0.05, 0, 0.022), (0.12, 0, 0.022)], 0.0065, STEEL, 0.02, 10)
    ball(0.032, (-0.215, 0, 0.022), OAK, (0.55, 1, 0.65), 16)
    cyl(0.015, 0.075, (-0.04, 0.085, 0.022), OAK, (0, pi / 2, 0), 14)
    turn([(0, 0), (0.015, 0), (0.017, 0.03), (0.009, 0.055), (0, 0.055)], IRON, (0.115, 0, 0.022), (0, pi / 2, 0), 14)
    pipe([(0.165, 0, 0.022), (0.27, 0, 0.022)], 0.0045, STEEL, 0, 8, 1)


def _tools(rng):
    z = TOP + 0.66
    for x, a, fn in ((-0.74, -pi / 2, hammer), (-0.60, -pi / 2 + 0.05, hammer),
                     (0.22, pi / 2, lambda: spanner(0.26)), (0.30, pi / 2, lambda: spanner(0.22)), (0.38, pi / 2, lambda: spanner(0.18)), (0.46, pi / 2, lambda: spanner(0.15)),
                     (0.68, -pi / 2, _pliers)):
        _hang(x, z - 0.06, a, fn)
        _hook(x, z + 0.02)
    _hang(-0.40, z + 0.06, 0.0, _saw)
    _hook(-0.10, z + 0.09)
    _hook(-0.36, z + 0.115)
    _hang(-0.18, TOP + 0.34, 0.0, _brace)
    _hook(-0.36, TOP + 0.36)
    _hook(0.02, TOP + 0.36)
    # Portatornavisos: un llistó foradat
    box((0.34, 0.045, 0.022), (0.36, BOARD_Y - 0.030, TOP + 0.40), OAK, 0.004)
    for i, (mat, l) in enumerate((("MAT_FnMustardPlastic", 0.16), (RED, 0.13), (OAK, 0.19), ("MAT_FnMustardPlastic", 0.11), (RED, 0.17))):
        with group((0.235 + 0.062 * i, BOARD_Y - 0.052, TOP + 0.415), (0, pi / 2, 0)):
            with group((0, 0.0, -0.018)):
                _screwdriver(mat, l)
    # Rotllos de cable i un plànol clavat
    for x, r, mat in ((0.62, 0.070, RUBBER), (0.815, 0.050, "MAT_FnCopper")):
        for k in range(4):
            ring(r + 0.004 * (k % 2), 0.005, (x, BOARD_Y - 0.017 - 0.009 * k, TOP + 0.33 - r + 0.075 + 0.002 * k), mat, (pi / 2, 0, 0.0), 24, 6)
        _hook(x, TOP + 0.395)
    sheet(lambda u, v: (-0.80 + 0.30 * u, BOARD_Y - 0.013 - 0.016 * (max(0, v - 0.7) ** 1.5) * (1 + sin(u * 5)), TOP + 0.45 - 0.22 * v), 10, 8, 0.0012, "MAT_FnPaper")
    for i in range(3):
        box((0.20 - 0.05 * i, 0.0006, 0.004), (-0.66 - 0.02 * i, BOARD_Y - 0.0152, TOP + 0.41 - 0.03 * i), "MAT_FnInk", 0.0)
    ring(0.030, 0.0012, (-0.60, BOARD_Y - 0.0148, TOP + 0.315), "MAT_FnInk", (pi / 2, 0, 0), 24, 4)
    for x in (-0.785, -0.515):
        ball(0.006, (x, BOARD_Y - 0.016, TOP + 0.438), BRASS, segs=8)


def _vise():
    """Cargol de banc: base, mordasses, fus i maneta."""
    with group((-0.70, -0.245, TOP), (0, 0, 0)):
        box((0.17, 0.17, 0.018), (0, 0, 0.0085), IRON, 0.006, segs=2)
        turn([(0.068, 0.012), (0.066, 0.030), (0.046, 0.045), (0.050, 0.070), (0, 0.072)], IRON, segs=20)
        box((0.105, 0.115, 0.085), (0, 0.035, 0.105), "MAT_FnVise", 0.014, segs=3)
        box((0.155, 0.040, 0.060), (0, 0.000, 0.155), "MAT_FnVise", 0.010, segs=3)
        box((0.052, 0.20, 0.045), (0, -0.085, 0.108), "MAT_FnVise", 0.008, segs=2)
        box((0.155, 0.040, 0.095), (0, -0.085, 0.138), "MAT_FnVise", 0.010, segs=3)
        for y in (-0.0235, -0.0615):
            box((0.148, 0.010, 0.030), (0, y, 0.170), STEEL, 0.001)
        cyl(0.013, 0.12, (0, -0.215, 0.108), STEEL, (pi / 2, 0, 0), 14)
        cyl(0.020, 0.030, (0, -0.265, 0.108), STEEL, (pi / 2, 0, 0), 16)
        pipe([(-0.085, -0.265, 0.075), (0.085, -0.265, 0.141)], 0.0065, STEEL, 0, 8, 1)
        for s in (-1, 1):
            ball(0.011, (s * 0.085, -0.265, 0.108 + s * 0.033), STEEL, segs=10)
        for sx in (-1, 1):
            cyl(0.010, 0.010, (sx * 0.068, 0.068, 0.021), STEEL, segs=6)


def _clutter(rng):
    """Coses a mig fer: caixa d'eines, pistola de soldar, cargols, llaunes i draps."""
    with group((0.62, 0.18, TOP + 0.002), (0, 0, -0.10), 0.88):
        toolbox()
    sheet(lambda u, v: (-0.33 + 0.36 * u + 0.02 * sin(v * 6), -0.33 + 0.34 * v + 0.015 * sin(u * 7), TOP + 0.005 + 0.006 * abs(sin(u * 6 + v * 7))), 14, 12, 0.003, "MAT_FnTicking")
    # Motor obert sobre el drap
    with group((-0.16, -0.14, TOP + 0.012), (0, 0, 0.35)):
        cyl(0.062, 0.16, (0, 0, 0.066), IRON, (0, pi / 2, 0), 28, 0.006)
        for i in range(9):
            ring(0.063, 0.0035, (-0.064 + 0.016 * i, 0, 0.066), "MAT_FnVise", (0, pi / 2, 0), 24, 6)
        cyl(0.040, 0.026, (0.090, 0, 0.066), "MAT_FnCopper", (0, pi / 2, 0), 20)
        cyl(0.009, 0.10, (0.13, 0, 0.066), STEEL, (0, pi / 2, 0), 12)
        for s in (-1, 1):
            box((0.12, 0.020, 0.012), (0, s * 0.045, 0.006), IRON, 0.002)
        for s, m in ((-1, RED), (1, RUBBER)):
            pipe([(-0.082, s * 0.02, 0.09), (-0.13, s * 0.03, 0.10), (-0.17, s * 0.07, 0.03), (-0.21, s * 0.05, 0.004)], 0.0035, m, 0.03, 6)
    with group((0.17, -0.20, TOP + 0.004), (0, 0, 0.5)):
        spanner(0.20)
    with group((0.30, -0.27, TOP + 0.001), (0, 0, -0.35)):
        hammer()
    # Capsa de cargols amb compartiments
    with group((0.30, 0.03, TOP + 0.001), (0, 0, 0.08)):
        box((0.26, 0.17, 0.008), (0, 0, 0.004), PINE, 0.001)
        for x in (-0.126, -0.042, 0.042, 0.126):
            box((0.008, 0.17, 0.040), (x, 0, 0.026), PINE, 0.001)
        for y in (-0.081, 0.0, 0.081):
            box((0.244, 0.008, 0.038), (0, y, 0.0255), PINE, 0.001)
        for cx in (-0.084, 0.0, 0.084):
            for cy in (-0.040, 0.040):
                for _ in range(9):
                    a = rng.uniform(0, tau)
                    x, y, z = cx + rng.uniform(-0.024, 0.024), cy + rng.uniform(-0.022, 0.022), 0.014 + rng.uniform(0, 0.014)
                    cyl(0.0024, 0.024, (x, y, z), rng.choice((STEEL, BRASS)), (pi / 2 + rng.uniform(-0.3, 0.3), 0, a), 6)
                    cyl(0.0055, 0.004, (x - 0.012 * sin(a) * -1, y - 0.012 * cos(a), z), STEEL, (pi / 2, 0, a), 6)
    # Llaunes i pots amb pinzells
    for x, y, r, h, mat in ((-0.42, 0.27, 0.045, 0.11, "MAT_FnZinc"), (-0.31, 0.30, 0.040, 0.10, RED), (0.10, 0.30, 0.050, 0.13, "MAT_FnZinc")):
        turn([(0, 0.004), (r, 0.0), (r * 1.04, 0.004), (r, 0.010), (r, h - 0.006), (r * 1.04, h), (r * 0.94, h), (r * 0.93, 0.02), (0, 0.02)], mat, (x, y, TOP), segs=22)
    for i in range(5):
        a = i * 1.3
        x, y = 0.10 + 0.022 * cos(a), 0.30 + 0.022 * sin(a)
        pipe([(x, y, TOP + 0.025), (x + 0.030 * cos(a), y + 0.030 * sin(a), TOP + 0.20 + 0.02 * (i % 3))], 0.0045, OAK if i % 2 else "MAT_FnMustardPlastic", 0, 7, 1)
        if i % 2:
            ball(0.012, (x + 0.032 * cos(a), y + 0.032 * sin(a), TOP + 0.225), "MAT_FnCrochet", (0.7, 0.7, 1.5), 8)


def _shelf(rng):
    """La lleixa de baix: caixa de recanvis, bidó d'oli, taulons i una bateria."""
    z = 0.284
    with group((-0.50, 0.02, z), (0, 0, 0.06)):
        for s in (-1, 1):
            for k in range(2):
                box((0.42, 0.014, 0.075), (0, s * 0.158, 0.043 + 0.083 * k), PINE, 0.002)
                box((0.014, 0.302, 0.075), (s * 0.196, 0, 0.043 + 0.083 * k), PINE, 0.002)
            box((0.026, 0.026, 0.165), (s * 0.176, 0.137 * s, 0.085), OAK, 0.002)
        box((0.38, 0.30, 0.010), (0, 0, 0.007), PINE, 0.001)
        for i in range(8):
            x, y, r = rng.uniform(-0.13, 0.13), rng.uniform(-0.09, 0.09), rng.uniform(0.028, 0.045)
            ring(r, r * 0.30, (x, y, 0.045 + 0.014 * i), rng.choice((IRON, STEEL, "MAT_FnCopper")), (rng.uniform(-0.6, 0.6), rng.uniform(-0.6, 0.6), 0), 16, 6)
    with group((0.02, 0.05, z)):
        box((0.20, 0.13, 0.24), (0, 0, 0.121), "MAT_FnOilCan", 0.016, segs=3)
        cyl(0.022, 0.030, (-0.05, 0, 0.252), IRON, segs=16)
        pipe([(0.0, 0, 0.236), (0.005, 0, 0.275), (0.075, 0, 0.275), (0.08, 0, 0.236)], 0.007, "MAT_FnOilCan", 0.018, 8)
        for a in (-1, 1):
            bar((-0.07, -0.0665, 0.12 - a * 0.07), (0.07, -0.0665, 0.12 + a * 0.07), 0.012, 0.004, "MAT_FnOilCan")
    for k in range(5):
        box((0.52 + rng.uniform(-0.05, 0.05), 0.12, 0.022), (0.50 + rng.uniform(-0.03, 0.03), 0.10 + rng.uniform(-0.04, 0.04), z + 0.012 + 0.0232 * k), rng.choice(WOODS), 0.002, (0, 0, rng.uniform(-0.08, 0.08)))
    with group((0.50, -0.16, z), (0, 0, -0.1)):
        box((0.24, 0.14, 0.155), (0, 0, 0.078), "MAT_FnBakelite", 0.006, segs=2)
        box((0.246, 0.146, 0.026), (0, 0, 0.165), "MAT_FnBakelite", 0.005, segs=2)
        for s, m in ((-1, RED), (1, STEEL)):
            cyl(0.010, 0.022, (s * 0.085, 0.03, 0.188), m, segs=12)


def _lamp():
    """Llum de taller: braç articulat fixat al tauler i pantalla de xapa."""
    pipe([(0.42, BOARD_Y + 0.045, TOP + 0.95), (0.42, BOARD_Y + 0.045, TOP + 1.18), (0.22, 0.22, 2.24), (0.0, -0.10, 2.235)], 0.0095, IRON, 0.05, 10)
    box((0.07, 0.045, 0.10), (0.42, BOARD_Y + 0.052, TOP + 0.90), IRON, 0.004)
    ball(0.019, (0.22, 0.22, 2.24), STEEL, segs=12)
    turn([(0.0, 0.245), (0.026, 0.243), (0.030, 0.185), (0.040, 0.170), (0.085, 0.130), (0.150, 0.048), (0.158, 0.040), (0.153, 0.038),
          (0.080, 0.122), (0.030, 0.158), (0.0, 0.160)], "MAT_FnShadeEnamel", (0, -0.15, 1.975), segs=36, angle=30.0)
    cyl(0.020, 0.040, (0, -0.15, 2.112), "MAT_FnPorcelain", segs=16)
    turn([(0, 0.0), (0.018, 0.004), (0.030, 0.022), (0.030, 0.038), (0.016, 0.064), (0.013, 0.080), (0, 0.080)], "MAT_FnBulb", (0, -0.15, 2.018), segs=18, smooth=1)
    pipe([(0.0, -0.115, 2.225), (0.11, 0.06, 2.19), (0.25, 0.27, 2.21), (0.445, BOARD_Y + 0.052, 1.98), (0.45, BOARD_Y + 0.055, 1.60)], 0.0042, RUBBER, 0.08, 6)


def crafting_bench():
    rng = Random(48)
    _table(rng)
    _board(rng)
    _tools(rng)
    _vise()
    _clutter(rng)
    _shelf(rng)
    _lamp()


ASSETS = {"HE_CraftingBench": crafting_bench}
