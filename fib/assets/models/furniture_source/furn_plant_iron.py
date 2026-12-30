"""Hierros del Mar: forja, enclusa, martell, premsa, serra, mola, prestatges de barres i pont grua."""
import random
from math import cos, pi, sin, tau

import mansion_builder_lib as L
from furn_home_small import hammer, spanner, toolbox
from furn_lib import add, ball, bar, box, cup, cyl, group, label, loft, pipe, pull, ring, sheet, turn
from furn_market import _vise
from furn_plant import (BLK, BLU, BRS, CRM, GRN, GRY, IRON, OAK, PAPER, PINE, RED, RST, RUB, STL, X90, Y90, YEL, ZNC, belt, bolts, gauge,
                        handwheel, motor, post, rods, wheel)

BRICK, STONE, GLOW, COAL = "MAT_FnBrick", "MAT_FnLimestone", "MAT_FactoryGlow", "MAT_FnCoal"


def solid(rings, mat, angle=30.0):
    o = loft(rings, "Cos", mat)
    L._shade(o, angle)
    return add(o)


def rect(w, d, z, x=0.0, y=0.0):
    return [(x + sx * w / 2, y + sy * d / 2, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]


def tongs(l=0.62):
    for s in (-1, 1):
        pipe([(-l * 0.62, s * 0.028, 0.012), (0, s * 0.004, 0.012), (l * 0.18, -s * 0.030, 0.012), (l * 0.36, -s * 0.006, 0.012)], 0.0075, IRON, 0.05, 7)
    cyl(0.013, 0.026, (0.02, 0, 0.012), STL, segs=10)


def forge():
    """Farga de maó amb foc, campana de planxa reblada i xemeneia fins a la coberta."""
    # Basament amb arc de llenya
    for s in (-1, 1):
        box((0.92, 2.30, 0.86), (s * 1.18, 0.30, 0.43), BRICK, 0.012)
    box((1.46, 0.90, 0.86), (0, 1.0, 0.43), BRICK, 0.0)
    box((1.46, 1.42, 0.24), (0, -0.13, 0.74), BRICK, 0.0)
    box((1.42, 0.03, 0.61), (0, 0.54, 0.315), "MAT_FnShadow", 0.0)
    for i in range(7):
        a = pi * (i + 0.5) / 7
        with group((0.62 * cos(a), -0.86, 0.36 + 0.30 * sin(a)), (0, -(a - pi / 2) * 0.8, 0)):
            box((0.25, 0.06, 0.15), (0, 0, 0), BRICK, 0.008)
    rng = random.Random(1)
    for i in range(9):
        with group((-0.42 + 0.21 * (i % 5), -0.10 + 0.05 * (i % 2), 0.08 + 0.14 * (i // 5)), (pi / 2, 0, rng.uniform(-0.1, 0.1))):
            cyl(rng.uniform(0.055, 0.075), 0.80, (0, 0, 0), "MAT_FnBark", segs=10)
    # Tauler de pedra amb la fossa
    for x, y, w, d in ((0, -0.70, 3.36, 0.42), (0, 1.16, 3.36, 0.66), (-1.18, 0.17, 1.00, 1.34), (1.18, 0.17, 1.00, 1.34)):
        box((w, d, 0.10), (x, y, 0.91), STONE, 0.014)
    box((1.36, 1.34, 0.03), (0, 0.17, 0.885), COAL, 0.0)
    for i in range(54):
        a, q = rng.uniform(0, tau), rng.random() ** 0.6
        x, y = 0.60 * q * cos(a), 0.17 + 0.58 * q * sin(a)
        ball(rng.uniform(0.045, 0.085), (x, y, 0.905 + 0.10 * (1 - q) + rng.uniform(0, 0.03)), GLOW if q < 0.52 and i % 3 else COAL, (1, rng.uniform(0.7, 1), 0.75), 6)
    pipe([(1.62, 0.50, 0.55), (1.45, 0.50, 1.10), (0.75, 0.40, 1.10), (0.40, 0.30, 1.00)], 0.055, IRON, 0.14, 14)
    # Ventilador de mà
    with group((1.52, -0.36, 1.30), Y90):
        turn([(0, -0.10), (0.25, -0.10), (0.27, -0.07), (0.27, 0.07), (0.25, 0.10), (0, 0.10)], GRN, segs=32)
    box((0.12, 0.40, 0.10), (1.52, -0.36, 1.01), GRN, 0.006)
    pipe([(1.62, -0.36, 1.30), (1.66, -0.36, 1.30), (1.66, -0.36, 1.12), (1.69, -0.36, 1.12)], 0.012, STL, 0.0, 8, 1)
    # Paret del darrere i muntants
    box((3.10, 0.30, 1.40), (0, 1.33, 1.66), BRICK, 0.010)
    for s in (-1, 1):
        for y in (-0.55, 1.05):
            box((0.09, 0.09, 1.20), (s * 1.42, y, 1.56), IRON, 0.004)
    # Campana
    n0 = [rect(3.05, 1.98, 2.10, 0, 0.36), rect(3.05, 1.98, 2.30, 0, 0.36), rect(0.86, 0.86, 3.95, 0, 0.62), rect(0.80, 0.80, 3.95, 0, 0.62), rect(2.97, 1.90, 2.30, 0, 0.36), rect(2.97, 1.90, 2.10, 0, 0.36)]
    o = loft(n0 + [n0[0]], "Campana", "MAT_FnSootSteel")
    L._shade(o, 20.0)
    add(o)
    for z in (2.13, 2.28):
        for s in (-1, 1):
            box((3.09, 0.014, 0.05), (0, 0.36 + s * 0.993, z), IRON, 0.0)
            box((0.014, 1.96, 0.05), (s * 1.530, 0.36, z), IRON, 0.0)
    bolts([(-1.44 + 0.18 * i, -0.642, 2.205) for i in range(17)], 0.012, "y", IRON)
    bolts([(s * 1.527, -0.5 + 0.2 * i, 2.205) for s in (-1, 1) for i in range(10)], 0.012, "x", IRON)
    for s in (-1, 1):
        for i in range(1, 9):
            t = i / 9
            q = 2.30 + 1.65 * t
            hx, hy, cy = 1.525 + (0.43 - 1.525) * t, 0.99 + (0.43 - 0.99) * t, 0.36 + 0.26 * t
            ball(0.012, (s * hx * 0.985, cy - hy, q), IRON, segs=6)
    # Tir de planxa engrapada
    zs = [3.92 + 0.92 * i for i in range(9)]
    prof = []
    for z in zs:
        prof += [(0.300, z), (0.322, z + 0.01), (0.322, z + 0.045), (0.300, z + 0.055)]
    turn([(0, 3.92)] + prof + [(0.300, 11.25), (0.28, 11.25), (0.28, 11.2), (0, 11.2)], "MAT_FnSootSteel", (0, 0.62, 0), segs=30, angle=30.0)
    for z in (6.4, 9.0):
        for s in (-1, 1):
            bar((s * 0.30, 0.70, z), (s * 0.62, 1.49, z + 0.12), 0.035, 0.008, IRON, 0.0)
    # Eines penjades i galleda de carbó
    pipe([(-1.40, -0.90, 0.80), (-1.40, -0.98, 0.80), (1.40, -0.98, 0.80), (1.40, -0.90, 0.80)], 0.011, IRON, 0.02, 8)
    for i, x in enumerate((-1.25, -1.05, 0.95, 1.12, 1.28)):
        pipe([(x, -0.985, 0.83), (x, -1.005, 0.80), (x, -1.0, 0.18)], 0.007, (IRON, STL)[i % 2], 0.02, 7)
        if i % 2:
            box((0.09, 0.012, 0.13), (x, -1.0, 0.13), IRON, 0.004)
        else:
            pipe([(x, -1.0, 0.18), (x + 0.03, -1.0, 0.12), (x, -1.0, 0.07), (x - 0.03, -1.0, 0.11)], 0.007, IRON, 0.02, 6)
    with group((-0.95, -1.55, 0)):
        turn([(0, 0.01), (0.15, 0.01), (0.155, 0.0), (0.20, 0.31), (0.208, 0.315), (0.196, 0.315), (0.15, 0.03), (0, 0.03)], ZNC, segs=26)
        for i in range(16):
            a = rng.uniform(0, tau)
            ball(rng.uniform(0.04, 0.065), (0.11 * rng.random() * cos(a), 0.11 * rng.random() * sin(a), 0.27 + rng.uniform(0, 0.05)), COAL, segs=6)
    for i in range(16):
        ball(rng.uniform(0.02, 0.050), (rng.uniform(-0.6, 0.6), rng.uniform(-1.9, -1.1), 0.040), COAL, segs=6)
    with group((0.1, -0.72, 0.965), (0, 0, 1.3)):
        tongs()


def anvil():
    """Enclusa sobre una soca cerclada, amb martell i tenalles."""
    solid([[((0.36 + dr) * (1 + 0.03 * sin(5 * a + z * 3)) * cos(a), (0.36 + dr) * (1 + 0.03 * sin(5 * a + z * 3)) * sin(a), z) for a in [tau * i / 30 for i in range(30)]]
           for dr, z in ((0.03, 0.0), (0.01, 0.12), (0.0, 0.30), (-0.005, 0.53), (-0.02, 0.555))], "MAT_FnBark", 60.0)
    cyl(0.345, 0.012, (0, 0, 0.556), OAK, segs=30)
    for z in (0.14, 0.46):
        turn([(0.37, z), (0.388, z), (0.388, z + 0.045), (0.37, z + 0.045)], IRON, segs=34)
    m, z0 = "MAT_FnAnvil", 0.562
    solid([rect(0.42, 0.28, z0), rect(0.42, 0.28, z0 + 0.045), rect(0.26, 0.16, z0 + 0.095), rect(0.22, 0.12, z0 + 0.14), rect(0.26, 0.12, z0 + 0.185), rect(0.52, 0.135, z0 + 0.235, 0.02), rect(0.52, 0.135, z0 + 0.335, 0.02)], m, 40.0)
    # Banya cònica i taló
    solid([[(-0.22 - 0.36 * t, 0.068 * (1 - t) ** 0.7 * cos(tau * i / 16), z0 + 0.292 + 0.028 * t + 0.044 * (1 - t) ** 0.6 * sin(tau * i / 16)) for i in range(16)] for t in (0, 0.2, 0.4, 0.6, 0.8, 0.94, 0.995)], m, 60.0)
    solid([[(0.27, y, z) for y, z in ((-0.066, z0 + 0.25), (0.066, z0 + 0.25), (0.066, z0 + 0.334), (-0.066, z0 + 0.334))], [(0.45, y, z) for y, z in ((-0.062, z0 + 0.30), (0.062, z0 + 0.30), (0.062, z0 + 0.334), (-0.062, z0 + 0.334))]], m)
    box((0.026, 0.026, 0.002), (0.38, 0.0, z0 + 0.3355), "MAT_FnShadow", 0.0)
    for s in (-1, 1):
        bar((s * 0.23, 0.10, 0.55), (s * 0.17, 0.10, z0 + 0.06), 0.03, 0.012, IRON)
    with group((0.02, 0.0, z0 + 0.336), (0, 0, 0.5), 1.45):
        hammer()
    with group((-0.10, -0.42, 0.33), (0, 1.40, 0.25)):
        tongs(0.55)
    with group((0.44, 0.10, 0.36), (0, -1.33, 0.0), 1.9):
        hammer()


def power_hammer():
    """Martell pneumàtic de coll de cigne."""
    box((2.20, 1.10, 0.12), (0, 0, 0.06), IRON, 0.012)
    prof = [(-0.12, 0.112), (1.00, 0.112), (1.02, 0.60), (0.92, 1.20), (0.94, 1.95), (0.86, 2.30), (0.60, 2.46), (-0.35, 2.46), (-0.58, 2.30), (-0.58, 1.66), (-0.40, 1.60), (0.20, 1.58), (0.40, 1.42), (0.44, 1.10), (0.34, 0.82), (-0.12, 0.66)]
    for w, k in ((0.52, 0.0),):
        o = loft([[(x * (1 - e) + 0.3 * e, y, z * (1 - e) + 1.3 * e) for x, z in prof] for y, e in ((-w / 2, 0.03), (-w / 2 + 0.035, 0.0), (w / 2 - 0.035, 0.0), (w / 2, 0.03))], "Bancada", GRN)
        L._shade(o, 35.0)
        add(o)
    box((0.30, 0.02, 0.62), (0.70, -0.268, 0.72), GRN, 0.010)
    bolts([(0.70 + s * 0.12, -0.280, 0.72 + t * 0.27) for s in (-1, 1) for t in (-1, 1)], 0.016)
    # Cilindre, maça i estampes
    cyl(0.19, 0.62, (-0.36, 0, 1.95), GRN, segs=30, bevel=0.012)
    turn([(0, 2.24), (0.21, 2.24), (0.21, 2.30), (0.15, 2.36), (0.15, 2.52), (0, 2.54)], IRON, (-0.36, 0, 0), segs=30)
    bolts([(-0.36 + 0.18 * cos(tau * i / 8), 0.18 * sin(tau * i / 8), 2.312) for i in range(8)], 0.018, "z")
    cyl(0.085, 0.42, (-0.36, 0, 1.44), STL, segs=24)
    box((0.24, 0.24, 0.13), (-0.36, 0, 1.18), IRON, 0.012)
    box((0.14, 0.20, 0.09), (-0.36, 0, 1.075), STL, 0.010)
    box((0.14, 0.20, 0.09), (-0.36, 0, 0.945), STL, 0.010)
    solid([rect(0.62, 0.56, 0.12, -0.36), rect(0.52, 0.46, 0.30, -0.36), rect(0.34, 0.34, 0.72, -0.36), rect(0.34, 0.34, 0.90, -0.36)], IRON)
    box((0.60, 0.028, 0.028), (-0.62, -0.02, 1.004), RST, 0.004)
    # Volant i motor
    wheel(0.52, 0.10, (0.98, 0.0, 1.72), Y90, IRON, 6, 0.12)
    cyl(0.055, 0.40, (0.94, 0, 1.72), STL, Y90, 16)
    motor((0.72, 0.36, 0.13), 0.15, 0.40, GRY)
    cyl(0.07, 0.08, (0.98, 0.36, 0.30), IRON, Y90, 18)
    belt((0.98, 0.0, 1.72), 0.521, (0.98, 0.36, 0.30), 0.07, 0.07)
    # Pedal i engreixadors
    pipe([(0.10, -0.42, 0.22), (-0.10, -0.52, 0.20), (-0.62, -0.52, 0.20), (-0.80, -0.36, 0.20), (-0.80, 0.36, 0.20), (-0.62, 0.52, 0.20), (0.10, 0.42, 0.22)], 0.020, STL, 0.14, 10)
    for x in (-0.10, 0.10, 0.30):
        cyl(0.030, 0.07, (x, 0, 2.495), BRS, segs=14)
        cyl(0.020, 0.04, (x, 0, 2.55), "MAT_FnGlassAmber", segs=12)
    pipe([(-0.18, -0.10, 2.40), (-0.02, -0.29, 2.20), (0.10, -0.30, 1.90)], 0.018, "MAT_FnCopper", 0.10, 10)
    label(0.25, -0.268, 2.10, 0.30, 0.11)


def _press(stalled):
    """Premsa hidràulica de quatre columnes amb grup de pressió."""
    box((2.30, 1.40, 0.16), (0, 0, 0.08), IRON, 0.012)
    box((1.80, 1.10, 0.62), (0, 0, 0.47), GRN, 0.020, segs=3)
    box((1.66, 0.98, 0.09), (0, 0, 0.825), STL, 0.008)
    rods([((-0.8, y, 0.8705), (0.8, y, 0.8705), 0.020) for y in (-0.30, 0.0, 0.30)], "MAT_FnShadow")
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(0.075, 1.72, (sx * 0.72, sy * 0.40, 1.62), "MAT_FnChrome", segs=26)
            cyl(0.115, 0.10, (sx * 0.72, sy * 0.40, 0.90), IRON, segs=6)
            cyl(0.115, 0.12, (sx * 0.72, sy * 0.40, 2.94), IRON, segs=6)
            cyl(0.075, 0.14, (sx * 0.72, sy * 0.40, 3.00), STL, segs=20)
    box((1.92, 1.16, 0.44), (0, 0, 2.66), GRN, 0.030, segs=3)
    # Cilindre i plat mòbil (torçat si és encallada)
    cyl(0.27, 0.42, (0, 0, 2.98), GRN, segs=34, bevel=0.02)
    turn([(0, 3.18), (0.20, 3.18), (0.20, 3.23), (0.10, 3.25), (0.10, 3.30), (0, 3.30)], IRON, segs=28)
    cyl(0.17, 0.60, (0, 0, 2.20), "MAT_FnChrome", segs=32)
    cyl(0.23, 0.05, (0, 0, 2.42), IRON, segs=32)
    with group((0, 0, 1.80), (0.0, 0.045 if stalled else 0.0, 0)):
        for sx in (-1, 1):
            for sy in (-1, 1):
                turn([(0.077, -0.16), (0.12, -0.16), (0.12, 0.16), (0.077, 0.16)], IRON, (sx * 0.72, sy * 0.40, 0), segs=24)
        box((1.62, 0.72, 0.22), (0, 0, 0), GRN, 0.016, segs=3)
        box((1.16, 0.98, 0.20), (0, 0, 0.0), GRN, 0.016, segs=3)
        box((0.80, 0.60, 0.16), (0, 0, -0.19), STL, 0.010)
    box((0.86, 0.66, 0.13), (0, 0, 0.945), STL, 0.010)
    sheet(lambda u, v: ((u - 0.5) * 1.30, -0.42 + 0.84 * v, 1.022 + (0.05 * (2 * u - 1) ** 2 if stalled else 0.0)), 10, 4, 0.010, RST, 40.0)
    # Quadre i grup de pressió
    box((0.44, 0.30, 0.86), (1.42, -0.30, 1.28), GRY, 0.012)
    box((0.09, 0.09, 0.86), (1.42, -0.30, 0.43), GRY, 0.004)
    for i, x in enumerate((1.32, 1.52)):
        gauge(x, -0.462, 1.56, 0.065)
    for i in range(6):
        cyl(0.020, 0.022, (1.31 + 0.11 * (i % 3), -0.460, 1.16 + 0.12 * (i // 3)), (RED, GRN, BLK, YEL, BLK, RED)[i], X90, 14)
    pipe([(1.30, -0.46, 1.38), (1.30, -0.56, 1.36)], 0.010, STL, 0, 8, 1)
    ball(0.024, (1.30, -0.57, 1.358), BLK, segs=12)
    box((0.66, 0.52, 0.42), (1.36, 0.42, 0.23), BLU, 0.014)
    motor((1.36, 0.42, 0.44), 0.13, 0.36, GRY)
    for k in range(3):
        pipe([(1.14 + 0.05 * k, 0.60, 0.42), (1.14 + 0.05 * k, 0.60 - 0.02 * k, 2.4 + 0.05 * k), (0.95, 0.36 - 0.12 * k, 3.02 + 0.05 * k), (0.22, 0.10 - 0.08 * k, 3.02 + 0.05 * k)], 0.013, "MAT_FnCopper", 0.12, 8)
    if stalled:
        pipe([(1.10, -0.30, 1.5), (0.98, -0.80, 1.2), (0.70, -1.10, 0.10), (0.20, -1.30, 0.022), (-0.35, -1.42, 0.022)], 0.020, RUB, 0.30, 10)
        cyl(0.028, 0.07, (-0.39, -1.43, 0.026), STL, (0, pi / 2, 0.2), 10)
        with group((0.75, -1.20, 0.0), (0, 0, 0.6)):
            sheet(lambda u, v: ((u - 0.5) * 0.7, (v - 0.5) * 0.5, 0.012 + 0.09 * (2 * u - 1) ** 2), 10, 3, 0.010, RST, 40.0)
    label(0, -0.592, 2.68, 0.52, 0.16)


def bar_rack():
    """Prestatge en voladís amb rodons, tubs, angles i platines."""
    for x in (-2.2, 0.0, 2.2):
        box((0.13, 0.15, 2.56), (x, 0.34, 1.28), BLU, 0.006)
        box((0.16, 0.82, 0.07), (x, 0.0, 0.035), BLU, 0.006)
        bar((x, 0.28, 0.42), (x, -0.10, 0.06), 0.06, 0.012, BLU)
        for z in (0.55, 1.10, 1.65, 2.20):
            solid([[(x + s, 0.27, z + q) for s, q in ((-0.035, -0.12), (0.035, -0.12), (0.035, 0.0), (-0.035, 0.0))], [(x + s, -0.40, z + q) for s, q in ((-0.035, -0.045), (0.035, -0.045), (0.035, 0.0), (-0.035, 0.0))]], BLU)
            box((0.05, 0.016, 0.09), (x, -0.405, z + 0.02), BLU, 0.003)
    bar((-2.2, 0.40, 0.3), (0, 0.40, 2.3), 0.05, 0.010, BLU, 0.0)
    bar((2.2, 0.413, 0.3), (0, 0.413, 2.3), 0.05, 0.010, BLU, 0.0)
    rng = random.Random(4)
    for k, z in enumerate((0.55, 1.10, 1.65, 2.20)):
        y = -0.34
        while y < 0.22:
            r = (0.030, 0.018, 0.024, 0.040)[k] * rng.uniform(0.9, 1.2)
            l, dx = rng.uniform(4.6, 5.0), rng.uniform(-0.10, 0.10)
            m = (RST, IRON, STL, RST)[(k + int(y * 30)) % 4]
            if k == 2 and y < 0:
                box((l, 0.05, 0.05), (dx, y + 0.026, z + 0.026), m, 0.004)
                y += 0.056
                continue
            if k == 3:
                turn([(r, -l / 2), (r, l / 2), (r - 0.006, l / 2), (r - 0.006, l / 2 - 0.05), (0, l / 2 - 0.05)], m, (dx, y + r, z + r), Y90, 14)
            else:
                cyl(r, l, (dx, y + r, z + r), m, Y90, 10)
            y += 2 * r + 0.004
        if k < 3:
            for i in range(3):
                r = 0.022
                cyl(r, rng.uniform(4.2, 4.9), (rng.uniform(-0.1, 0.1), -0.22 + 0.13 * i, z + 0.085 + (0.0 if k else 0.012)), (RST, IRON)[i % 2], Y90, 10)
    for z in (0.55, 1.10, 1.65):
        label(-2.2, 0.262, z + 0.20, 0.09, 0.05)


def bar_stack():
    """Feixos de barres lligats sobre travessers."""
    for x in (-1.7, 0.0, 1.7):
        box((0.12, 0.74, 0.10), (x, 0, 0.05), PINE, 0.006)
    rng = random.Random(8)
    r = 0.030
    for c, n, m in ((-0.18, 5, RST), (0.19, 5, IRON)):
        for lay in range(n):
            for i in range(n - lay):
                l = rng.uniform(4.9, 5.15)
                cyl(r, l, (rng.uniform(-0.03, 0.03), c + (i - (n - lay - 1) / 2) * 2 * r, 0.10 + r + lay * r * 1.74), m if (i + lay) % 3 else RST, Y90, 9)
        for x in (-1.5, 1.35):
            pts = [(x, c - 0.185, 0.095), (x, c + 0.185, 0.095), (x, c + 0.02, 0.41), (x, c - 0.02, 0.41), (x, c - 0.185, 0.095)]
            pipe(pts, 0.005, STL, 0.03, 6, 2)


def overhead_crane():
    """Bigues carrileres penjades de les encavallades, amb carro, polispast i ganxo."""
    z = 8.96
    for y in (-0.36, 0.36):
        for q in (-0.19, 0.19):
            box((28.8, 0.20, 0.024), (0, y, z + q), YEL, 0.0)
        box((28.8, 0.016, 0.36), (0, y, z), YEL, 0.0)
        rods([((x, y + s * 0.05, z - 0.18), (x, y + s * 0.05, z + 0.18), 0.012) for x in [-14.0 + 1.0 * i for i in range(29)] for s in (-1, 1)], YEL)
    for x in (-12.0, -6.0, 0.0, 6.0, 12.0):
        for y in (-0.36, 0.36):
            pipe([(x, y, z + 0.18), (x, y * 0.25, 9.62)], 0.022, IRON, 0, 8, 1)
            box((0.20, 0.24, 0.03), (x, y, z + 0.216), IRON, 0.004)
        box((0.26, 0.30, 0.02), (x, 0, 9.61), IRON, 0.003)
        box((0.12, 0.92, 0.08), (x, 0, z - 0.242), IRON, 0.004)
    for x in (-14.38, 14.38):
        box((0.06, 0.96, 0.50), (x, 0, z), IRON, 0.006)
    # Carro
    cx = 3.6
    for x in (cx - 0.36, cx + 0.36):
        for y in (-0.36, 0.36):
            wheel(0.10, 0.06, (x, y, z + 0.302), X90, STL, 5, 0.25)
    box((1.10, 0.98, 0.07), (cx, 0, z + 0.44), GRN, 0.006)
    cyl(0.17, 0.62, (cx, 0, z + 0.03), IRON, Y90, 26)
    for i in range(18):
        ring(0.175, 0.010, (cx - 0.22 + 0.026 * i, 0, z + 0.03), STL, Y90, 26, 5)
    motor((cx - 0.05, 0.28, z + 0.475), 0.085, 0.30, GRY)
    # Cables, polispast i ganxo
    for s in (-1, 1):
        rods([((cx + s * 0.09, s * 0.10, z - 0.10), (cx + s * 0.05, s * 0.05, 3.86), 0.010)], STL)
    box((0.20, 0.17, 0.40), (cx, 0, 3.74), YEL, 0.03, segs=3)
    cyl(0.13, 0.05, (cx, 0, 3.80), STL, X90, 24)
    cyl(0.030, 0.12, (cx, 0, 3.49), STL, segs=12)
    pipe([(cx, 0, 3.46), (cx, 0, 3.38), (cx + 0.10, 0, 3.30), (cx + 0.10, 0, 3.17), (cx, 0, 3.13), (cx - 0.10, 0, 3.18), (cx - 0.12, 0, 3.28)], 0.026, IRON, 0.07, 10, taper=0.012)
    # Botonera penjant
    pipe([(cx + 0.6, 0.45, z - 0.2), (cx + 0.62, 0.45, 6.0), (cx + 0.60, 0.45, 3.35)], 0.008, RUB, 0.5, 6)
    box((0.07, 0.05, 0.22), (cx + 0.60, 0.45, 3.24), YEL, 0.010)
    for i in range(3):
        cyl(0.014, 0.012, (cx + 0.60, 0.421, 3.18 + 0.06 * i), (RED, BLK, GRN)[i], X90, 10)


def _saw(stalled):
    """Serra alternativa d'arc amb mordassa, armari i camí de corrons."""
    box((1.50, 0.80, 0.62), (0, 0.10, 0.37), GRN, 0.020, segs=3)
    box((1.60, 0.90, 0.06), (0, 0.10, 0.03), IRON, 0.008)
    box((1.70, 0.86, 0.07), (0, 0.10, 0.715), IRON, 0.012)
    for x in (-0.36, 0.36):
        if stalled and x > 0:
            box((0.60, 0.012, 0.44), (x, -0.297, 0.36), BLK, 0.0)
            with group((0.68, -0.31, 0), (0, 0, -1.15)):
                box((0.62, 0.018, 0.46), (-0.31, 0, 0.36), GRN, 0.006)
            for i in range(5):
                box((0.10, 0.20, 0.06 + 0.02 * i), (0.14 + 0.115 * i, -0.17, 0.18 + 0.01 * i), (RED, CRM, GRY, RST, CRM)[i], 0.004)
            continue
        box((0.62, 0.018, 0.46), (x, -0.305, 0.36), GRN, 0.006)
        pull(x + 0.22, -0.312, 0.42, 0.10, STL, vertical=True)
    # Mordassa i barra a mig tallar
    for x, d in ((-0.34, 1), (0.10, -1)):
        box((0.07, 0.42, 0.17), (x, 0.06, 0.835), IRON, 0.008)
    cyl(0.018, 0.30, (0.28, 0.06, 0.84), STL, Y90, 12)
    handwheel(0.12, (0.46, 0.06, 0.84), Y90)
    cyl(0.075, 1.9, (-0.12, -0.02, 0.828), RST, X90, 26)
    # Arc
    with group((0.50, 0.46, 1.02), (0.10 if not stalled else -0.02, 0, 0)):
        box((0.124, 0.16, 0.60), (0.12, 0.0, 0.18), BLU, 0.014)
    for y in (0.44, -0.62):
        box((0.05, 0.06, 0.44), (-0.12, y, 1.10), BLU, 0.010)
    box((0.06, 1.18, 0.09), (-0.12, -0.09, 1.345), BLU, 0.012)
    box((0.003, 1.04, 0.045), (-0.12, -0.09, 0.925), STL, 0.0)
    bar((-0.12, 0.40, 1.34), (0.55, 0.46, 1.34), 0.05, 0.05, BLU)
    with group((0.72, 0.30, 0.755)):
        motor((0, 0, 0), 0.13, 0.32, GRY)
    wheel(0.30, 0.05, (1.02, 0.30, 1.42), Y90, GRN, 5)
    belt((1.02, 0.30, 1.42), 0.301, (0.96 + 0.06, 0.30, 0.905), 0.05, 0.035)
    box((0.10, 0.16, 0.95), (0.90, 0.46, 1.20), GRN, 0.010)
    pipe([(0.62, 0.50, 0.75), (0.62, 0.52, 1.90), (0.20, 0.40, 2.02), (-0.08, 0.05, 1.85), (-0.10, 0.0, 1.55)], 0.009, STL, 0.14, 8)
    with group((-0.10, 0.0, 1.55), (0.2, 0, 0)):
        turn([(0.012, 0.03), (0.075, -0.05), (0.071, -0.05), (0, 0.02)], GRN, segs=20)
    # Camí de corrons
    for sx in (-1, 1):
        channel_x = -0.12 + sx * 0.20
        rods([((channel_x, 0.60, 0.70), (channel_x, 1.0, 0.70), 0.05)], IRON)
    if stalled:
        rng = random.Random(3)
        box((0.32, 0.20, 0.16), (-1.05, -0.62, 0.08), RED, 0.012)
        box((0.32, 0.20, 0.03), (-1.05, -0.62, 0.178), RED, 0.008)
        pipe([(-1.12, -0.62, 0.19), (-1.12, -0.62, 0.235), (-0.98, -0.62, 0.235), (-0.98, -0.62, 0.19)], 0.007, STL, 0.01, 6)
        with group((-1.36, -0.30, 0.002), (0, 0, 0.7)):
            spanner(0.26)
        for i in range(10):
            cyl(0.045, rng.uniform(0.02, 0.09), (rng.uniform(-1.4, -0.4), rng.uniform(-0.90, -0.45), 0.047), RST, (pi / 2, 0, rng.uniform(0, 3)), 14)
        sheet(lambda u, v: (1.05 + 0.52 * u, -0.75 + 0.40 * v, 0.010 + 0.05 * sin(u * 3) * v), 5, 4, 0.006, RST)


def cut_saw():
    _saw(False)


def cut_saw_stalled():
    _saw(True)


def grinder():
    """Mola doble de peu amb proteccions i repòs."""
    solid([rect(0.52, 0.44, 0.0), rect(0.52, 0.44, 0.04), rect(0.30, 0.26, 0.10), rect(0.24, 0.20, 0.30), rect(0.22, 0.20, 0.84), rect(0.34, 0.28, 0.93)], GRN, 35.0)
    with group((0, 0, 1.08), Y90):
        turn([(0, -0.22), (0.10, -0.22), (0.15, -0.17), (0.155, -0.10), (0.155, 0.10), (0.15, 0.17), (0.10, 0.22), (0, 0.22)], BLU, segs=30)
        cyl(0.020, 0.96, (0, 0, 0), STL, segs=12)
        for s in (-1, 1):
            turn([(0.03, s * 0.335 - 0.030), (0.170, s * 0.335 - 0.030), (0.175, s * 0.335), (0.170, s * 0.335 + 0.030), (0.03, s * 0.335 + 0.030)], "MAT_FnLimestone" if s < 0 else STL, segs=36)
            cyl(0.045, 0.02, (0, 0, s * 0.375), STL, segs=18)
            cyl(0.024, 0.04, (0, 0, s * 0.400), STL, segs=6)
    for s in (-1, 1):
        x = s * 0.335
        rings = []
        for i in range(15):
            a = -0.5 + 3.7 * i / 14
            rings.append([(x + dx, r * cos(a + 0.0) * 1.0, 1.08 + r * sin(a)) for dx, r in ((-0.048, 0.190), (0.048, 0.190), (0.048, 0.202), (-0.048, 0.202))])
        solid(rings, GRN, 40.0)
        box((0.11, 0.075, 0.012), (x, -0.215, 1.03), STL, 0.002)
        bar((x * 0.72, -0.10, 0.95), (x, -0.215, 1.02), 0.030, 0.010, IRON)
        with group((x, -0.215, 1.25), (0.5, 0, 0)):
            box((0.117, 0.004, 0.087), (0, 0, 0), "MAT_FnGlassDirty", 0.0)
            rods([((-0.06, 0, -0.045), (0.06, 0, -0.045), 0.006), ((-0.06, 0, 0.045), (0.06, 0, 0.045), 0.006), ((-0.06, 0, -0.045), (-0.06, 0, 0.045), 0.006), ((0.06, 0, -0.045), (0.06, 0, 0.045), 0.006)], STL)
    box((0.10, 0.03, 0.14), (0, -0.115, 0.74), GRY, 0.006)
    for z, m in ((0.77, GRN), (0.71, RED)):
        cyl(0.016, 0.014, (0, -0.136, z), m, X90, 12)
    turn([(0, 0), (0.09, 0), (0.105, 0.12), (0.098, 0.12), (0.085, 0.012), (0, 0.012)], ZNC, (0, -0.20, 0.46), segs=20)


def quench_tank():
    """Bassa de trempar de planxa reblada, amb tenalles i peces penjades."""
    w, d, h = 1.72, 1.20, 0.84
    for s in (-1, 1):
        box((w, 0.014, h), (0, s * d / 2, h / 2 + 0.05), "MAT_FnSootSteel", 0.003)
        box((0.014, d - 0.016, h), (s * w / 2, 0, h / 2 + 0.05), "MAT_FnSootSteel", 0.003)
        box((w + 0.09, 0.075, 0.035), (0, s * (d / 2 + 0.005), h + 0.066), IRON, 0.005)
        box((0.075, d - 0.075, 0.034), (s * (w / 2 + 0.005), 0, h + 0.065), IRON, 0.005)
        bolts([(-0.78 + 0.13 * i, s * (d / 2 + 0.011), z) for i in range(13) for z in (0.13, h - 0.04)], 0.012, "y", IRON)
    box((w - 0.02, d - 0.02, 0.02), (0, 0, 0.066), IRON, 0.0)
    box((w - 0.02, d - 0.02, 0.01), (0, 0, 0.74), "MAT_FactoryOil", 0.0)
    for x in (-0.72, 0.72):
        box((0.10, 1.26, 0.05), (x, 0, 0.026), IRON, 0.004)
    for s in (-1, 1):
        pipe([(s * 0.72, 0.62, 0.40), (s * 0.72, 0.62, 1.60)], 0.018, IRON, 0, 10, 1)
    pipe([(-0.78, 0.62, 1.60), (0.78, 0.62, 1.60)], 0.018, IRON, 0, 10, 1)
    for i, x in enumerate((-0.55, -0.30, 0.10, 0.42)):
        pipe([(x, 0.62, 1.64), (x, 0.585, 1.61), (x, 0.585, 1.006 - 0.06 * i)], 0.007, STL, 0.02, 6)
        if i % 2:
            wheel(0.10, 0.03, (x, 0.585, 0.92 - 0.06 * i + 0.10), X90, RST, 5, 0.3)
        else:
            box((0.07, 0.02, 0.26), (x, 0.585, 0.98 - 0.06 * i), RST, 0.004)
    with group((0.30, -0.50, 0.905), (0, 0.0, 0.25)):
        tongs(0.60)
    pipe([(-0.55, -d / 2, 0.20), (-0.55, -d / 2 - 0.12, 0.20), (-0.55, -d / 2 - 0.14, 0.10)], 0.026, BRS, 0.03, 12)
    handwheel(0.07, (-0.55, -d / 2 - 0.08, 0.28), (0, 0, 0))
    cyl(0.009, 0.09, (-0.55, -d / 2 - 0.08, 0.24), STL, segs=8)
    with group((0.62, -0.92, 0)):
        turn([(0, 0.01), (0.12, 0.01), (0.155, 0.27), (0.162, 0.275), (0.150, 0.275), (0.118, 0.022), (0, 0.022)], ZNC, segs=24)
        pipe([(-0.158, 0, 0.26), (-0.12, 0, 0.42), (0.12, 0, 0.42), (0.158, 0, 0.26)], 0.005, STL, 0.10, 6)


def workbench():
    """Banc d'ajustador: tauler de taulons, calaixos, cargol i tauler d'eines."""
    top = 0.90
    for i in range(6):
        box((2.10, 0.158, 0.060), (0.004 * (-1) ** i, -0.40 + 0.162 * i, top - 0.030), OAK, 0.006)
    for x in (-0.95, 0.95):
        for y in (-0.38, 0.36):
            box((0.075, 0.075, 0.83), (x, y, 0.420), GRN, 0.005)
            box((0.12, 0.12, 0.012), (x, y, 0.006), GRN, 0.002)
    for y in (-0.38, 0.36):
        box((1.86, 0.05, 0.09), (0, y, 0.785), GRN, 0.004)
    for i in range(4):
        box((1.86, 0.175, 0.024), (0, -0.28 + 0.185 * i, 0.245), PINE, 0.004)
    box((0.48, 0.62, 0.50), (0.60, -0.06, 0.525), GRN, 0.006)
    for i in range(3):
        box((0.44, 0.018, 0.145), (0.60, -0.378, 0.36 + 0.162 * i), GRN, 0.005)
        cup(0.60, -0.388, 0.37 + 0.162 * i, 0.09)
    # Tauler d'eines
    box((2.10, 0.022, 0.80), (0, 0.475, 1.44), PINE, 0.003)
    for z in (1.05, 1.83):
        box((2.14, 0.036, 0.07), (0, 0.473, z), GRN, 0.004)
    for x in (-1.04, 1.04):
        box((0.06, 0.05, 0.98), (x, 0.472, 1.39), GRN, 0.004)
    for i in range(6):
        l = 0.34 - 0.035 * i
        with group((-0.86 + 0.11 * i, 0.452, 1.60 - (0.34 - l) * 0.0), (pi / 2, 0, pi / 2)):
            spanner(l)
    for i, x in enumerate((-0.12, 0.12)):
        with group((x, 0.440, 1.46), (pi / 2, 0, pi / 2), 1.15):
            hammer()
    for i in range(7):
        x = 0.34 + 0.085 * i
        cyl(0.012, 0.10, (x, 0.445, 1.62), (RED, YEL, BLK, RED, BLU, YEL, BLK)[i], segs=10)
        cyl(0.004, 0.16 - 0.012 * i, (x, 0.445, 1.50 + 0.006 * i), STL, segs=8)
    ring(0.10, 0.010, (0.58, 0.448, 1.25), RUB, X90, 26, 6)
    ring(0.092, 0.010, (0.58, 0.430, 1.245), RUB, X90, 26, 6)
    with group((-0.05, -0.105, top - 0.88)):
        _vise()
    with group((-0.10, 0.18, top), (0, 0, 0.12)):
        toolbox()
    with group((0.35, -0.18, top + 0.001), (0, 0, 0.7), 1.2):
        hammer()
    for i in range(4):
        cyl(0.030, 0.05 + 0.02 * i, (0.52 + 0.09 * i, 0.26, top + 0.025 + 0.01 * i), (STL, RST, IRON, BRS)[i], segs=16)
    turn([(0, 0), (0.055, 0), (0.055, 0.12), (0.012, 0.17), (0.005, 0.27), (0, 0.27)], "MAT_FnOilCan", (0.86, 0.05, top), segs=20)
    for i in range(3):
        box((0.36, 0.26, 0.14), (-0.62 + 0.42 * i, 0.02, 0.33), (GRY, PINE, GRY)[i], 0.008) if i < 2 else None


ASSETS = {
    "FB_Forge": forge, "FB_Anvil": anvil, "FB_PowerHammer": power_hammer, "FB_HydraulicPress": lambda: _press(False), "FB_HydraulicPressStalled": lambda: _press(True),
    "FB_BarRack": bar_rack, "FB_BarStack": bar_stack, "FB_OverheadCrane": overhead_crane, "FB_CutSaw": cut_saw, "FB_CutSawStalled": cut_saw_stalled,
    "FB_Grinder": grinder, "FB_QuenchTank": quench_tank, "FB_Workbench": workbench,
}
