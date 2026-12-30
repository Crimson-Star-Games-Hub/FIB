"""Textiles Ruiz: telers, taules de cosir, bobines, tints, carro de teles i la coberta caiguda."""
import random
from math import cos, pi, sin, tau

import mansion_builder_lib as L
from furn_lib import add, ball, bar, box, carton, cushion, cyl, group, label, loft, pipe, pull, ring, sheet, turn
from furn_plant import BLK, BLU, BRS, GRN, GRY, IRON, OAK, PINE, RED, RST, RUB, STL, X90, Y90, ZNC, belt, bolts, handwheel, motor, rods, wheel
from furn_plant_food import _agitator, tank

FAB = ("MAT_FnFeltRed", "MAT_FnBookBlue", "MAT_FnLinen", "MAT_FnMustard")


def side_frame(x, lean=0.0):
    """Bancada lateral de fosa calada, amb nervi al contorn."""
    pts = [(-0.76, 0.0), (-0.60, 0.0), (-0.55, 0.36), (0.44, 0.36), (0.50, 0.0), (0.66, 0.0), (0.62, 0.72), (0.40, 1.02), (0.12, 1.12), (0.02, 1.44), (-0.18, 1.44), (-0.26, 1.02), (-0.66, 0.92), (-0.76, 0.70)]
    for a, b in zip(pts, pts[1:] + pts[:1]):
        bar((x, a[0], a[1] + 0.025), (x, b[0], b[1] + 0.025), 0.055, 0.050, GRN, 0.006)
    for a, b in (((-0.55, 0.36), (-0.10, 1.02)), ((0.44, 0.36), (0.02, 1.02)), ((-0.76, 0.70), (0.62, 0.72)), ((-0.10, 1.02), (0.12, 1.12))):
        bar((x, a[0], a[1] + 0.025), (x, b[0], b[1] + 0.025), 0.030, 0.045, GRN, 0.004)
    for y in (-0.68, 0.58):
        box((0.13, 0.22, 0.022), (x, y, 0.011), GRN, 0.004)


def warp(y0, z0, y1, z1, n=74, w=1.42, sag=0.0, broken=None):
    items = []
    for i in range(n):
        if broken and broken(i):
            continue
        x = -w / 2 + w * i / (n - 1)
        items.append(((x, y0, z0), (x, y1, z1), 0.0030))
    rods(items, "MAT_FnLinen")


def _loom(broken):
    for x in (-0.82, 0.82):
        side_frame(x)
    for y, z in ((-0.62, 0.20), (0.52, 0.20), (0.50, 0.68)):
        cyl(0.030, 1.66, (0, y, z), GRN, Y90, 14)
    # Plegador d'ordit, amb els discos
    with group((0, 0.52, 0.62), Y90):
        turn([(0, -0.72), (0.18, -0.72), (0.18, 0.72), (0, 0.72)], "MAT_FnLinen", segs=34)
        for s in (-1, 1):
            turn([(0.03, s * 0.735 - 0.010), (0.27, s * 0.735 - 0.010), (0.275, s * 0.735), (0.27, s * 0.735 + 0.010), (0.03, s * 0.735 + 0.010)], IRON, segs=36)
    cyl(0.045, 1.56, (0, 0.60, 1.02), OAK, Y90, 18)
    # Plegador de roba i biga de pit
    with group((0, -0.48, 0.56), Y90):
        turn([(0, -0.74), (0.115, -0.74), (0.120, 0.0), (0.115, 0.74), (0, 0.74)], FAB[1], segs=30)
        cyl(0.030, 1.62, (0, 0, 0), STL, segs=12)
    box((1.60, 0.085, 0.085), (0, -0.66, 0.955), OAK, 0.012)
    if not broken:
        sheet(lambda u, v: ((u - 0.5) * 1.42, -0.645 + 0.36 * v, 1.002 + 0.006 * v), 6, 4, 0.003, FAB[1], 80.0)
        sheet(lambda u, v: ((u - 0.5) * 1.42, -0.705 + 0.10 * v, 0.95 - 0.29 * v), 6, 2, 0.003, FAB[1], 80.0)
    # Batan amb la pua i les caixes de llançadora
    tilt = 0.10 if not broken else 0.42
    with group((0, -0.26, 0.24), (tilt, 0, 0)):
        for x in (-0.70, 0.70):
            box((0.05, 0.04, 0.92), (x, 0, 0.46), IRON, 0.005)
        box((1.92, 0.10, 0.075), (0, 0, 0.745), OAK, 0.010)
        box((1.56, 0.05, 0.05), (0, 0, 0.945), OAK, 0.010)
        rods([((-0.74 + 0.0148 * i, 0, 0.78), (-0.74 + 0.0148 * i, 0, 0.925), 0.0045) for i in range(101)], STL)
        for s in (-1, 1):
            box((0.20, 0.014, 0.075), (s * 0.86, -0.045, 0.815), OAK, 0.004)
            box((0.20, 0.014, 0.075), (s * 0.86, 0.045, 0.815), OAK, 0.004)
            bar((s * 0.96, 0, 0.80), (s * 0.90, 0.05, 0.10), 0.025, 0.020, OAK)
        with group((-0.86, 0, 0.800), (0, 0, 0)):
            o = loft([[(dx, 0.022 * k * cos(tau * i / 10), 0.018 * k * sin(tau * i / 10)) for i in range(10)] for dx, k in ((-0.15, 0.05), (-0.11, 0.7), (-0.05, 1.0), (0.05, 1.0), (0.11, 0.7), (0.15, 0.05))], "Llancadora", "MAT_FnWalnut")
            L._shade(o, 50.0)
            add(o)
    # Arcada i lliços
    if not broken:
        for x in (-0.78, 0.78):
            box((0.065, 0.075, 1.10), (x, -0.04, 1.96), GRN, 0.008)
        box((1.64, 0.10, 0.10), (0, -0.04, 2.47), GRN, 0.012)
        cyl(0.028, 1.60, (0, -0.04, 2.30), STL, Y90, 12)
    for k in range(4):
        y = -0.10 + 0.075 * k
        z = 1.02 + 0.05 * (1 if k % 2 else -1)
        if broken and k in (1, 3):
            continue
        with group((0, y, z), (0, 0.13 if broken and k == 2 else 0, 0)):
            for q in (-0.19, 0.19):
                box((1.48, 0.018, 0.035), (0, 0, q), OAK, 0.004)
            for s in (-1, 1):
                box((0.022, 0.018, 0.36), (s * 0.735, 0, 0), OAK, 0.003)
            rods([((-0.70 + 0.028 * i, 0, -0.17), (-0.70 + 0.028 * i, 0, 0.17), 0.0028) for i in range(51)], STL)
        if not broken:
            for s in (-0.45, 0.45):
                rods([((s, y, z + 0.205), (s, -0.04, 2.28), 0.006)], "MAT_FnRush")
                cyl(0.055, 0.022, (s, -0.04 + 0.03 * (k - 1.5), 2.30), IRON, Y90, 16)
    if broken:
        warp(0.60, 1.065, -0.05, 1.03, 74, 1.42, broken=lambda i: 18 < i < 60 or i % 5 == 0)
        for i in range(12):
            x = -0.35 + 0.06 * i
            pipe([(x, 0.60, 1.06), (x + 0.03, 0.50, 0.80), (x - 0.04, 0.44, 0.45 + 0.02 * i), (x + 0.05, 0.36, 0.02)], 0.0022, "MAT_FnLinen", 0.08, 4, 2)
    else:
        warp(0.60, 1.066, 0.18, 1.035)
        for dz in (-0.045, 0.045):
            warp(0.18, 1.035, -0.28, 1.008 + dz * 0.0, 74)
    # Transmissió
    wheel(0.24, 0.07, (0.93, 0.32, 0.62), Y90, IRON, 5)
    wheel(0.13, 0.05, (0.90, -0.02, 0.40), Y90, IRON, 5, 0.22)
    motor((0.62, 0.30, 0.225 - 0.225), 0.11, 0.28, GRY)
    cyl(0.045, 0.08, (0.93, 0.30, 0.13), STL, Y90, 14)
    belt((0.93, 0.32, 0.62), 0.241, (0.93, 0.30, 0.13), 0.046, 0.045)
    handwheel(0.10, (0.90, -0.48, 0.56), Y90, IRON)


def loom():
    _loom(False)


def loom_broken():
    """Teler ensorrat: l'arcada ha caigut de costat i la roba s'ha vessat."""
    _loom(True)
    with group((0.10, -0.10, 1.10), (0.35, 0.42, 0.10)):
        box((1.64, 0.10, 0.10), (0, 0, 0.62), GRN, 0.012)
        for x in (-0.78, 0.78):
            box((0.065, 0.075, 0.70), (x, 0, 0.26), GRN, 0.008)
    box((0.065, 0.075, 1.05), (-0.78, -0.04, 1.90), GRN, 0.008)
    sheet(lambda u, v: ((u - 0.5) * (1.3 + 0.2 * v), -0.55 - 0.25 * v ** 0.6 + 0.02 * sin(u * 21), 0.90 * (1 - v) ** 1.6 + 0.015 + 0.03 * sin(u * 9 + v * 4) ** 2), 18, 12, 0.005, FAB[0], 75.0)


def _bobbin(x, y, z, mat, r=0.105, w=0.24, rot=Y90):
    """Bobina de fusta amb el fil enrotllat."""
    with group((x, y, z), rot):
        prof = [(0.022, -w / 2), (r, -w / 2), (r + 0.004, -w / 2 + 0.008), (r, -w / 2 + 0.018), (0.045, -w / 2 + 0.018)]
        turn(prof + [(0.045, w / 2 - 0.018), (r, w / 2 - 0.018), (r + 0.004, w / 2 - 0.008), (r, w / 2), (0.022, w / 2), (0.022, w / 2 - 0.02), (0.022, -w / 2)], OAK, segs=12)
        n = 3
        ys = [(-w / 2 + 0.020 + (w - 0.040) * i / n) for i in range(n + 1)]
        th = [(0.046, ys[0])]
        for i in range(n):
            th += [(r * 0.84, ys[i] + 0.002), (r * 0.88, (ys[i] + ys[i + 1]) / 2)]
        turn(th + [(r * 0.84, ys[-1] - 0.001), (0.046, ys[-1])], mat, segs=12, angle=60.0)


def spool_rack():
    """Prestatgeria de fusta de quatre lleixes plenes de bobines."""
    w, d, h = 2.70, 0.60, 2.48
    for x in (-w / 2 + 0.04, 0.0, w / 2 - 0.04):
        for y in (-d / 2 + 0.035, d / 2 - 0.035):
            box((0.07, 0.07, h), (x, y, h / 2), PINE, 0.006)
    zs = (0.16, 0.72, 1.28, 1.84)
    for z in zs + (2.44,):
        for i in range(4):
            box((w - 0.004 * i, 0.142, 0.026), (0, -0.219 + 0.146 * i, z), PINE, 0.004)
        for y in (-d / 2 - 0.008, d / 2 + 0.008):
            box((w, 0.018, 0.06), (0, y, z - 0.012), PINE, 0.003)
    bar((-w / 2 + 0.06, d / 2 + 0.024, 0.3), (w / 2 - 0.06, d / 2 + 0.024, 2.3), 0.07, 0.014, PINE, 0.002)
    rng = random.Random(12)
    for k, z in enumerate(zs):
        for s in (-1, 1):
            for i in range(4):
                x = s * (0.21 + 0.29 * i)
                if rng.random() < 0.16:
                    continue
                m = FAB[(k * 2 + i + (s > 0)) % 4]
                _bobbin(x, -0.12, z + 0.122, m, w=0.25)
                if rng.random() < 0.55 and i < 3:
                    _bobbin(x + s * 0.13, -0.10, z + 0.320, FAB[(k + i) % 4], 0.10, 0.25)
                if rng.random() < 0.6:
                    _bobbin(x, 0.14, z + 0.122, FAB[(k + i + 1) % 4], w=0.25)
        if k == 0:
            carton((0.42, 0.40, 0.26), (1.05, 0.0, z + 0.0135), 0.04, seed=5) if rng.random() < 0.0 else None
    for x in (-0.68, 0.68):
        label(x, -d / 2 - 0.0175, 1.268, 0.10, 0.034)


def spool_rack_tipped():
    """Prestatgeria a terra: muntants partits, lleixes i bobines escampades."""
    rng = random.Random(3)
    for y in (-0.62, 0.52):
        box((2.44, 0.07, 0.07), (0.02, y, 0.036), PINE, 0.006, (0, 0, 0.02 * y))
        box((2.30, 0.07, 0.07), (-0.05, y * 0.98, 0.33), PINE, 0.006, (0, 0.04, 0.03))
    for i, x in enumerate((-1.10, -0.52, 0.05, 0.62, 1.12)):
        for j in range(3):
            with group((x + 0.03 * j, -0.05, 0.075 + 0.115 * j), (0, 0.10 * (j - 1), 0.02 * i)):
                box((0.026, 1.10, 0.10), (0, 0, 0.0), PINE, 0.004)
    for i in range(12):
        x, y = rng.uniform(-1.05, 1.15), rng.uniform(-0.50, 0.40)
        _bobbin(x, y, 0.125 + (0.26 if i % 4 == 0 else 0), FAB[i % 4], rot=(pi / 2, 0, rng.uniform(0, 3)))
    for i, (x, y) in enumerate(((-1.18, -0.72), (-0.35, -0.80), (0.75, -0.78), (1.20, 0.62))):
        _bobbin(x, y, 0.108, FAB[(i + 1) % 4], rot=(pi / 2, 0, 1.2 * i))
    for i in range(6):
        x, y = rng.uniform(-1.0, 1.0), rng.uniform(-0.8, -0.6)
        pts = [(x + 0.10 * k * cos(k * 1.3 + i), y + 0.05 * sin(k * 2.1 + i), 0.004) for k in range(6)]
        pipe(pts, 0.003, FAB[i % 4], 0.05, 4, 2)


def _sewing_head():
    """Capçal de màquina de cosir industrial, esmaltat en negre i daurat."""
    box((0.48, 0.18, 0.030), (0, 0, 0.015), BLK, 0.008)
    prof = [(0.10, 0.03), (0.205, 0.03), (0.215, 0.08), (0.200, 0.22), (0.205, 0.30), (0.17, 0.335), (-0.17, 0.325), (-0.215, 0.30), (-0.222, 0.19), (-0.165, 0.185), (-0.155, 0.225), (0.05, 0.235), (0.098, 0.20), (0.108, 0.12)]
    o = loft([[(x * (1 - e), y, z + (0.18 - z) * e * 0.2) for x, z in prof] for y, e in ((-0.058, 0.05), (-0.045, 0.0), (0.045, 0.0), (0.058, 0.05))], "Cap", BLK)
    L._shade(o, 40.0)
    add(o)
    turn([(0, -0.02), (0.075, -0.02), (0.082, -0.012), (0.082, 0.012), (0.075, 0.02), (0, 0.02)], STL, (0.245, 0, 0.27), Y90, 28)
    for i in range(3):
        box((0.10, 0.0015, 0.006), (0.0 - 0.02 * i, -0.0590, 0.30 - 0.016 * i), BRS, 0.0)
    cyl(0.006, 0.14, (-0.195, -0.0, 0.125), STL, segs=8)
    box((0.034, 0.045, 0.006), (-0.195, 0.0, 0.038), STL, 0.002)
    cyl(0.018, 0.016, (-0.205, -0.066, 0.25), BRS, X90, 14)
    for x in (-0.05, 0.05):
        cyl(0.003, 0.10, (x, 0.02, 0.38), STL, segs=6)
    turn([(0, 0), (0.024, 0), (0.026, 0.06), (0.010, 0.072), (0, 0.072)], FAB[0], (0.05, 0.02, 0.338), segs=16)


def sewing_table():
    """Taula de cosir de dos llocs amb peus de fosa, porta-fils i llum."""
    top = 0.79
    box((2.16, 0.78, 0.045), (0, 0.02, top - 0.0225), OAK, 0.010, segs=3)
    for x in (-0.86, 0.0, 0.86):
        for y0, y1 in ((-0.34, -0.10), (0.38, 0.14)):
            pipe([(x, y0, 0.02), (x, y0 * 0.6 + y1 * 0.4, 0.20), (x, y1, 0.40), (x, y0 * 0.8, 0.735)], 0.018, IRON, 0.16, 10)
        box((0.05, 0.70, 0.022), (x, 0.02, 0.733), IRON, 0.004)
        pipe([(x, -0.13, 0.42), (x, 0.17, 0.42)], 0.014, IRON, 0, 8, 1)
        for y in (-0.34, 0.38):
            ball(0.026, (x, y, 0.024), IRON, (1, 1, 0.8), 10)
    box((1.72, 0.05, 0.03), (0, 0.02, 0.42), IRON, 0.004)
    for x in (-0.43, 0.43):
        with group((x, -0.10, 0.13), (0.22, 0, 0)):
            box((0.40, 0.30, 0.012), (0, 0, 0), IRON, 0.004)
            rods([((-0.17 + 0.057 * i, -0.13, 0.009), (-0.17 + 0.057 * i, 0.13, 0.009), 0.012) for i in range(7)], IRON)
        with group((x + 0.05, 0.05, top)):
            _sewing_head()
        wheel(0.15, 0.03, (x + 0.295, 0.05, 0.33), Y90, IRON, 6)
        belt((x + 0.295, 0.05, 0.33), 0.151, (x + 0.295, 0.05, top + 0.27), 0.083, 0.012, "x", "MAT_FnLeather")
        cyl(0.008, 0.66, (x - 0.20, 0.33, top + 0.333), STL, segs=8)
        box((0.24, 0.016, 0.014), (x - 0.20, 0.33, top + 0.64), STL, 0.002)
        for i in (-1, 1):
            turn([(0, 0), (0.045, 0), (0.050, 0.01), (0.020, 0.13), (0.010, 0.14), (0, 0.14)], FAB[(i + 2 + (x > 0)) % 4], (x - 0.20 + i * 0.075, 0.33, top + 0.012), segs=16)
        box((0.22, 0.13, 0.012), (x - 0.20, 0.33, top + 0.006), OAK, 0.003)
    sheet(lambda u, v: (-0.72 + 0.50 * u + 0.03 * sin(v * 7), -0.44 + 0.52 * v, top + 0.012 + 0.020 * sin(u * 8 + v * 5) ** 2 - (0.36 * ((0.18 - v) / 0.18) if v < 0.18 else 0)), 16, 16, 0.005, FAB[1], 75.0)
    sheet(lambda u, v: (0.28 + 0.40 * u, -0.30 + 0.34 * v, top + 0.008 + 0.018 * sin(u * 9 + v * 6) ** 2), 14, 12, 0.005, FAB[2], 75.0)
    with group((1.0, -0.20, top + 0.002), (0, 0, 0.6)):
        for s in (-1, 1):
            bar((-0.10, s * 0.02, 0.006), (0.11, -s * 0.004, 0.006), 0.016, 0.003, STL, 0.0)
            ring(0.026, 0.006, (-0.125, s * 0.032, 0.006), BLK, a=16, b=5)
    box((0.05, 0.05, 0.50), (0.0, 0.36, top + 0.25), IRON, 0.004)
    pipe([(0.0, 0.36, top + 0.48), (0.0, 0.20, top + 0.70), (0.0, 0.02, top + 0.66)], 0.010, IRON, 0.10, 8)
    turn([(0.014, 0.05), (0.030, 0.045), (0.105, -0.045), (0.101, -0.046), (0, 0.030)], GRN, (0.0, 0.0, top + 0.62), segs=24)
    ball(0.028, (0.0, 0.0, top + 0.60), "MAT_FnBulb", segs=12)


def _vat(liquid):
    tank(liquid, level=1.50)
    r = 1.10
    # Barana de cèrcol, serpentí de vapor i remenadors
    ring(r + 0.02, 0.028, (0, 0, 1.735), "MAT_FnCopper", a=60, b=8)
    pipe([(0.95, 0.42, 1.55), (1.0, 0.45, 1.86), (1.18, 0.55, 1.86), (1.20, 0.56, 0.06)], 0.030, "MAT_FnCopper", 0.10, 12)
    handwheel(0.10, (1.19, 0.44, 1.24))
    cyl(0.014, 0.10, (1.19, 0.50, 1.24), STL, X90, 8)
    with group((-0.28, -0.30, 1.30), (0.42, 0.28, 0.0)):
        cyl(0.021, 1.36, (0, 0, 0.10), OAK, segs=12)
    box((2.36, 0.15, 0.045), (0.0, 0.38, 1.775), PINE, 0.006, (0, 0, 0.10))
    cyl(0.050, 0.10, (0, -r - 0.03, 0.34), BRS, X90, 16)
    pipe([(0, -r - 0.07, 0.34), (0, -r - 0.15, 0.34), (0, -r - 0.17, 0.22)], 0.028, BRS, 0.04, 12)
    handwheel(0.07, (0, -r - 0.09, 0.45), (0, 0, 0))
    cyl(0.010, 0.10, (0, -r - 0.09, 0.40), STL, segs=8)


def dye_vat(liquid, fabric):
    _vat(liquid)
    # Roba que s'ha quedat a mig tenyir, escorrent damunt del tauló
    sheet(lambda u, v: (-0.62 + 0.62 * u + 0.03 * sin(v * 9), 0.38 + 0.0 + (0.22 * (v - 0.5) if abs(v - 0.5) < 0.34 else 0.075 * (1 if v > 0.5 else -1)) - 0.06 * (u - 0.5), 1.806 + 0.008 * sin(u * 17) - (0.0 if abs(v - 0.5) < 0.30 else (abs(v - 0.5) - 0.30) * 2.2)), 18, 20, 0.006, fabric, 80.0)


def folding_table():
    """Taula de plegar amb piles de roba, rotlles a sota i tisores."""
    top = 0.80
    for i in range(6):
        box((2.60, 0.176, 0.036), (0.004 * (-1) ** i, -0.45 + 0.180 * i, top - 0.018), PINE, 0.005)
    for x in (-1.12, 1.12):
        for y in (-0.44, 0.44):
            box((0.08, 0.08, top - 0.036), (x, y, (top - 0.036) / 2), OAK, 0.006)
        box((0.05, 0.82, 0.08), (x, 0, 0.22), OAK, 0.005)
    for y in (-0.44, 0.44):
        box((2.18, 0.045, 0.09), (0, y, top - 0.083), OAK, 0.005)
    for i in range(3):
        box((2.24, 0.20, 0.022), (0, -0.23 + 0.23 * i, 0.272), PINE, 0.004)
    rng = random.Random(5)
    for k, (x, y, n) in enumerate(((-0.95, 0.12, 5), (-0.45, 0.16, 3), (0.05, 0.10, 6), (0.62, 0.18, 4))):
        for i in range(n):
            cushion((0.42, 0.34, 0.034), (x + rng.uniform(-0.01, 0.01), y + rng.uniform(-0.01, 0.01), top + 0.017 + 0.031 * i), FAB[(i + k) % 4], 0.05, (0, 0, rng.uniform(-0.05, 0.05)), r=0.016, wrinkle=0.003, n=7, seed=i + k)
    for i, (y, m) in enumerate(((-0.20, 0), (0.05, 2), (0.29, 1), (-0.08, 3))):
        z = 0.283 + (0.105 if i < 3 else 0.285)
        with group((0.05 * (-1) ** i, y, z), Y90):
            turn([(0.03, -0.80), (0.098, -0.80), (0.104, -0.2), (0.102, 0.3), (0.098, 0.80), (0.03, 0.80)], FAB[m], segs=26)
            cyl(0.030, 1.70, (0, 0, 0), "MAT_FnCard", segs=14)
    sheet(lambda u, v: (0.50 + 0.72 * u, -0.56 + 0.44 * v - 0.012 * sin(u * 15) * (v < 0.15), top + 0.008 + 0.010 * sin(u * 7 + v * 5) ** 2 - (0.42 * (0.16 - v) / 0.16 if v < 0.16 else 0)), 18, 18, 0.005, FAB[0], 75.0)
    box((1.0, 0.030, 0.006), (-0.55, -0.24, top + 0.003), "MAT_FnYellow", 0.001, (0, 0, 0.05))
    with group((-0.95, -0.38, top + 0.002), (0, 0, 0.5)):
        for s in (-1, 1):
            bar((-0.13, s * 0.025, 0.007), (0.15, -s * 0.005, 0.007), 0.020, 0.004, STL, 0.0)
            ring(0.034, 0.007, (-0.16, s * 0.040, 0.007), BLK, a=16, b=5)


def _hang(x0, x1, y, top, drop, mat, seed):
    """Peça de roba plegada damunt d'una barra, amb plecs."""
    def fn(u, v):
        a = (v - 0.5) * 2
        s = 1 if a > 0 else -1
        d = max(0.0, abs(a) - 0.06) / 0.94
        fold = 0.020 * sin(u * 17 + seed) * d + 0.012 * sin(u * 7 + seed * 2)
        return x0 + (x1 - x0) * u * (1 - 0.05 * d) + 0.012 * sin(d * 5 + seed), y + s * (0.018 + 0.022 * d) + fold, top + 0.022 * cos(min(1.0, abs(a) / 0.06) * pi / 2) - drop * d * (1.0 if s > 0 else 0.86) - 0.015 * sin(u * 5 + seed) * d
    sheet(fn, 20, 28, 0.006, mat, 80.0)


def cloth_trolley():
    """Carro de tub amb rodes i peces de roba penjades."""
    for x in (-0.82, 0.82):
        pipe([(x, -0.31, 0.12), (x, -0.31, 1.20), (x, 0.0, 1.80), (x, 0.31, 1.20), (x, 0.31, 0.12)], 0.018, ZNC, 0.10, 10)
        pipe([(x, -0.31, 0.16), (x, 0.31, 0.16)], 0.016, ZNC, 0, 10, 1)
    for y in (-0.31, 0.31):
        pipe([(-0.82, y, 0.16), (0.82, y, 0.16)], 0.016, ZNC, 0, 10, 1)
    pipe([(-0.86, 0, 1.80), (0.86, 0, 1.80)], 0.018, ZNC, 0, 12, 1)
    for y in (-0.31, 0.31):
        pipe([(-0.82, y, 1.20), (0.82, y, 1.20)], 0.014, ZNC, 0, 10, 1)
    for i in range(5):
        box((1.60, 0.10, 0.014), (0, -0.24 + 0.12 * i, 0.184), PINE, 0.003)
    for x in (-0.82, 0.82):
        for y in (-0.31, 0.31):
            with group((x, y, 0.045), Y90):
                turn([(0, -0.014), (0.036, -0.014), (0.045, -0.008), (0.045, 0.008), (0.036, 0.014), (0, 0.014)], RUB, segs=18)
            box((0.04, 0.03, 0.05), (x, y, 0.095), STL, 0.004)
    for i, (a, b, d) in enumerate(((-0.72, -0.32, 1.25), (-0.26, 0.14, 1.42), (0.22, 0.70, 1.12))):
        _hang(a, b, 0.0, 1.812, d, FAB[i], i * 2.3)
    _hang(-0.40, 0.42, -0.31, 1.210, 0.62, FAB[3], 1.0)
    cushion((0.55, 0.42, 0.20), (0.45, 0.0, 0.29), FAB[2], 0.4, r=0.08, wrinkle=0.03, n=14, seed=2)


def roof_debris():
    """Tros de coberta caigut: encavallada doblegada, taulons, zinc i vidres."""
    rng = random.Random(14)
    # Encavallada recolzada: un cordó a terra i l'altre alçat
    a, b = (-2.6, -2.5, 0.10), (1.7, 2.3, 3.0)
    top_a, top_b = (-2.9, -1.7, 0.12), (1.3, 2.75, 3.30)
    for p, q in ((a, b), (top_a, top_b)):
        for off in (-0.045, 0.045):
            bar((p[0] + off, p[1], p[2]), (q[0] + off, q[1], q[2]), 0.012, 0.13, "MAT_FnSootSteel", 0.0)
        bar((p[0], p[1], p[2] + 0.06), (q[0], q[1], q[2] + 0.06), 0.13, 0.012, "MAT_FnSootSteel", 0.0)
    n = 9
    for i in range(n):
        s, t = i / n, (i + 1) / n
        lerp = lambda p, q, k: tuple(p[j] + (q[j] - p[j]) * k for j in range(3))
        rods([(lerp(a, b, s), lerp(top_a, top_b, t), 0.045), (lerp(a, b, t), lerp(top_a, top_b, t), 0.040)], "MAT_FnSootSteel")
    # Puntal que l'aguanta i corretges
    for p, q in (((1.5, 2.4, 2.95), (2.5, 1.2, 0.05)), ((-1.8, 1.9, 0.08), (1.9, -1.3, 0.55)), ((-0.6, -2.4, 0.08), (2.3, -0.4, 0.14)), ((-2.7, 0.6, 0.07), (0.3, 2.6, 0.24))):
        bar(p, q, 0.10, 0.012, RST, 0.0)
        bar((p[0], p[1], p[2] + 0.05), (q[0], q[1], q[2] + 0.05), 0.012, 0.10, RST, 0.0)
    for i in range(22):
        c, l, w = (rng.uniform(-2.0, 2.1), rng.uniform(-2.0, 2.0)), rng.uniform(0.7, 2.3), rng.uniform(0.18, 0.23)
        g = rng.uniform(0, pi)
        with group((c[0], c[1], 0.05 + 0.022 * i), (rng.uniform(-0.10, 0.10), rng.uniform(-0.12, 0.12), g)):
            box((l, w, 0.028), (0, 0, 0), "MAT_FnBark" if i % 4 == 0 else PINE, 0.004)
    for i in range(4):
        with group((rng.uniform(-1.6, 1.6), rng.uniform(-1.6, 1.6), 0.10 + 0.10 * i), (0, rng.uniform(-0.15, 0.15), rng.uniform(0, 3))):
            sheet(lambda u, v, i=i: ((u - 0.5) * 1.9, (v - 0.5) * 0.85, 0.016 * sin(v * 40) + 0.18 * sin(u * 2.4 + i) * (v - 0.3)), 8, 26, 0.004, (ZNC, RST)[i % 2], 60.0)
    for i in range(26):
        g, r = rng.uniform(0, tau), 2.4 * rng.random() ** 0.5
        s = rng.uniform(0.08, 0.26)
        box((s, s * rng.uniform(0.6, 1), s * rng.uniform(0.4, 0.7)), (r * cos(g), r * sin(g), s * 0.24), ("MAT_FnBrick", "MAT_FnLimestone")[i % 2], s * 0.12, (rng.uniform(-0.3, 0.3), rng.uniform(-0.3, 0.3), g), segs=1)
    for i in range(18):
        g, r = rng.uniform(0, tau), 2.5 * rng.random() ** 0.5
        q = [(0.05 + 0.13 * rng.random()) for _ in range(3)]
        x, y = r * cos(g), r * sin(g)
        add(loft([[(x + q[k] * cos(g + 2.1 * k), y + q[k] * sin(g + 2.1 * k), z + 0.002 * i) for k in range(3)] for z in (0.004, 0.009)], "Vidre", "MAT_FnGlassDirty"))


ASSETS = {
    "FB_Loom": loom, "FB_LoomBroken": loom_broken, "FB_SewingTable": sewing_table, "FB_SpoolRack": spool_rack, "FB_SpoolRackTipped": spool_rack_tipped,
    "FB_DyeVatRed": lambda: dye_vat("MAT_FactoryDyeRed", FAB[0]), "FB_DyeVatBlue": lambda: dye_vat("MAT_FactoryDyeBlue", FAB[1]),
    "FB_FoldingTable": folding_table, "FB_ClothTrolley": cloth_trolley, "FB_RoofDebris": roof_debris,
}
