"""Conserves del Mar: cintes, etiquetadora, autoclau, bótes de salmorra, taules de peix i cambra freda."""
import random
from math import cos, pi, sin, tau

import mansion_builder_lib as L
from furn_lib import add, ball, bar, box, carton, cushion, cyl, group, label, loft, pipe, pull, ring, sheet, turn
from furn_plant import (BLK, BLU, BRS, CRM, GRN, GRY, IRON, OAK, PAPER, PINE, RED, RST, RUB, STL, X90, Y90, YEL, ZNC, belt, bolts, can, can_lying,
                        channel, gauge, handwheel, motor, post, rods, wheel)
from furn_storage import crate_body

TOP = 0.885


def _frame():
    """Bastidor de la cinta: perfils en U, potes, corrons i baranes."""
    for s in (-1, 1):
        channel((-2.05, s * 0.44, 0.785), (2.05, s * 0.44, 0.785), 0.17, 0.045, GRN, s)
        rods([((-2.0, s * 0.475, 0.972), (2.0, s * 0.475, 0.972), 0.016)], STL)
        for x in (-1.75, -0.6, 0.6, 1.75):
            bar((x, s * 0.452, 0.80), (x, s * 0.475, 0.972), 0.025, 0.006, STL, 0.0)
        for x in (-1.45, 0.0, 1.45):
            bar((x, s * 0.42, 0.71), (x, s * 0.55, 0.02), 0.055, 0.055, GRN, 0.004)
            box((0.12, 0.12, 0.014), (x, s * 0.56, 0.007), GRN, 0.002)
            bolts([(x - 0.035, s * 0.585, 0.018), (x + 0.035, s * 0.585, 0.018)], 0.009, "z")
        bar((-1.45, s * 0.525, 0.24), (0.0, s * 0.452, 0.66), 0.032, 0.008, GRN, 0.0)
        bar((1.45, s * 0.525, 0.24), (0.0, s * 0.452, 0.66), 0.032, 0.008, GRN, 0.0)
        bolts([(x, s * 0.4505, z) for x in (-1.45, 0.0, 1.45) for z in (0.75, 0.82)], 0.010)
    for x in (-1.45, 0.0, 1.45):
        box((0.04, 1.0, 0.04), (x, 0, 0.30), GRN, 0.003)
    for x in (-1.93, 1.93):
        cyl(0.072, 0.80, (x, 0, 0.805), STL, X90, 22)
        cyl(0.020, 0.94, (x, 0, 0.805), STL, X90, 12)
        for s in (-1, 1):
            box((0.12, 0.03, 0.11), (x, s * 0.462, 0.80), IRON, 0.008)
    for i in range(9):
        cyl(0.024, 0.86, (-1.6 + 0.4 * i, 0, 0.70), ZNC, X90, 10)
    motor((-1.02, 0.02, 0.33), 0.12, 0.34, GRY)
    box((0.60, 0.55, 0.02), (-1.02, 0, 0.330), GRN, 0.003)
    belt((-0.79, 0.02, 0.47), 0.05, (-0.79, 0.02, 0.70), 0.03, 0.03, "x")
    box((0.13, 0.08, 0.20), (0.62, -0.535, 0.76), GRY, 0.012)
    for z, m in ((0.80, "MAT_FnPilotRed"), (0.74, GRN)):
        cyl(0.016, 0.014, (0.62, -0.580, z), m, X90, 14)
    pipe([(0.62, -0.535, 0.66), (0.60, -0.50, 0.35), (-0.75, -0.30, 0.31), (-0.9, -0.08, 0.40)], 0.008, RUB, 0.08, 6)


def _band(x0, x1, w=0.78):
    """Corretja de goma tancada entre dos corrons."""
    pts = [(x1 + 0.076 * sin(pi * i / 10), 0.805 + 0.076 * cos(pi * i / 10)) for i in range(11)] + [(x0 - 0.076 * sin(pi * i / 10), 0.805 - 0.076 * cos(pi * i / 10)) for i in range(11)]
    rings = []
    for k in range(len(pts)):
        x, z = pts[k]
        cx = x1 if k < 11 else x0
        d = ((x - cx) ** 2 + (z - 0.805) ** 2) ** 0.5
        n = ((x - cx) / d, (z - 0.805) / d)
        rings.append([(x + n[0] * e, s * w / 2, z + n[1] * e) for s, e in ((-1, -0.003), (1, -0.003), (1, 0.004), (-1, 0.004))])
    o = loft(rings + [rings[0]], "Banda", RUB)
    L._shade(o, 40.0)
    add(o)


def conveyor():
    _frame()
    _band(-1.93, 1.93)
    for x in (-0.55, 1.2):
        box((0.012, 0.77, 0.003), (x, 0, TOP + 0.0015), STL, 0.0)


def conveyor_stalled():
    """Banda esquinçada que penja, un corró a terra i llaunes caigudes."""
    _frame()
    for x0, x1, lift in ((-2.0, 0.15, 0.0), (0.72, 2.0, 0.0)):
        def fn(u, v, x0=x0, x1=x1):
            x = x0 + (x1 - x0) * u
            e = (0.15 - x) if x1 < 1 else (x - 0.72)
            droop = 0.0 if e > 0.35 else (0.35 - e) ** 2 * (1.6 + 0.9 * sin(v * 5))
            return x + (0.05 * sin(v * 9) if e < 0.05 else 0), (v - 0.5) * 0.78, TOP - 0.003 - droop
        sheet(fn, 16, 8, 0.007, RUB, 50.0)
    sheet(lambda u, v: (-0.2 + 0.95 * u, -0.60 - 0.20 * v + 0.05 * sin(u * 5), 0.012 + 0.05 * sin(u * 6 + v * 2) ** 2 + 0.18 * max(0, u - 0.75)), 14, 5, 0.007, RUB, 50.0)
    with group((1.45, -0.86, 0.075), (0, 0, 0.22)):
        cyl(0.072, 0.80, (0, 0, 0), RST, Y90, 22)
        cyl(0.020, 0.94, (0, 0, 0), STL, Y90, 12)
    rng = random.Random(5)
    for i in range(11):
        can_lying(rng.uniform(-1.4, 1.6), -0.72 - rng.uniform(0, 0.28) if i % 3 else 0.70, rng.uniform(0, 3), i)
    for i in range(5):
        can(-1.7 + 0.27 * i, 0.1 * (-1) ** i, TOP + 0.001, k=i)
    for i in range(3):
        with group((1.0 + 0.28 * i, 0.12 - 0.1 * i, TOP + 0.051), (pi / 2, 0, i)):
            can(0, 0, -0.057, k=i + 1)
    box((0.10, 0.30, 0.012), (2.14, -0.4, 0.008), GRN, 0.002, (0, 0, 0.3))


def _tray(w=1.16, d=0.48):
    box((w, d, 0.010), (0, 0, 0.007), ZNC, 0.002)
    for s in (-1, 1):
        box((w, 0.010, 0.050), (0, s * (d / 2 - 0.005), 0.027), ZNC, 0.002)
        box((0.010, d - 0.02, 0.050), (s * (w / 2 - 0.005), 0, 0.027), ZNC, 0.002)


def can_tray():
    _tray()
    rng = random.Random(2)
    for i in range(8):
        for j in range(3):
            if (i, j) in ((3, 1), (6, 0), (6, 1)):
                continue
            can(-0.48 + 0.137 * i + rng.uniform(-0.008, 0.008), -0.14 + 0.14 * j + rng.uniform(-0.008, 0.008), 0.0125, 0.052, 0.170 if (i + j) % 5 == 0 else 0.115, i // 3 + j)
    with group((0.35, -0.05, 0.065), (pi / 2, 0, 0.7)):
        can(0, 0, -0.057, 0.052, k=1)


def can_tray_spilled():
    with group((-0.15, 0.22, 0.100), (0.42, 0.05, 0.12)):
        _tray(1.05, 0.46)
    rng = random.Random(9)
    spots = [(-0.70, -0.12), (-0.52, -0.45), (-0.30, -0.22), (-0.12, -0.58), (0.10, -0.30), (0.28, -0.52), (0.45, -0.12), (0.62, -0.40), (0.72, 0.10), (0.55, 0.34), (-0.66, 0.30), (0.02, -0.06)]
    for i, (x, y) in enumerate(spots):
        if i % 4 == 3:
            can(x, y, 0.0, k=i)
        else:
            can_lying(x, y, rng.uniform(0, 3), i)
    for i in range(4):
        cyl(0.047, 0.003, (rng.uniform(-0.6, 0.6), rng.uniform(-0.62, -0.1), 0.003 + 0.0035 * i), ZNC, segs=16)


def _reel(loc, rot, r=0.27, w=0.13, strip=True):
    """Bobina d'etiquetes entre dues galtes."""
    with group(loc, rot):
        cyl(r * 0.86, w - 0.02, (0, 0, 0), "MAT_FnPaperOld", segs=36)
        for s in (-1, 1):
            turn([(0.03, s * w / 2 - 0.004), (r, s * w / 2 - 0.004), (r, s * w / 2 + 0.004), (0.03, s * w / 2 + 0.004)], STL, segs=36)
        cyl(0.035, w + 0.05, (0, 0, 0), IRON, segs=14)


def _labeler(stalled):
    box((2.90, 1.44, 0.10), (0, 0.10, 0.05), IRON, 0.012)
    # Cos amb les portes
    box((1.70, 1.10, 1.24), (-0.10, 0.22, 0.72), GRN, 0.030, segs=3)
    for i in range(3):
        x = -0.66 + 0.56 * i
        if stalled and i == 1:
            box((0.50, 0.012, 0.78), (x, -0.327, 0.62), BLK, 0.0)
            wheel(0.17, 0.05, (x - 0.06, -0.340, 0.72), X90, RST, 5)
            wheel(0.10, 0.05, (x + 0.12, -0.345, 0.52), X90, IRON, 5)
            continue
        box((0.52, 0.022, 0.84), (x, -0.335, 0.62), GRN, 0.010)
        for k in range(7):
            with group((x, -0.348, 0.32 + 0.026 * k), (0.5, 0, 0)):
                box((0.36, 0.014, 0.0035), (0, 0, 0), GRN, 0.0)
        pull(x + 0.18, -0.346, 0.80, 0.10, STL, vertical=True)
    if stalled:
        with group((0.20, -0.36, 0.0), (0, 0, -1.25)):
            box((0.52, 0.022, 0.84), (0.27, 0, 0.62), GRN, 0.010)
    # Taula giratòria, estrella i guies
    box((2.70, 0.62, 0.05), (0, -0.16, 1.365), STL, 0.010)
    cyl(0.30, 0.05, (0.10, -0.14, 1.415), STL, segs=40)
    for i in range(8):
        a = tau * i / 8
        can(0.10 + 0.235 * cos(a), -0.14 + 0.235 * sin(a), 1.441, 0.046, 0.115, i)
    turn([(0, 1.44), (0.10, 1.44), (0.10, 1.47), (0.06, 1.50), (0.045, 1.72), (0, 1.72)], CRM, (0.10, -0.14, 0), segs=24)
    for s in (-1, 1):
        rods([((-1.32, -0.16 + s * 0.09, 1.45), (-0.24, -0.16 + s * 0.09, 1.45), 0.014), ((0.44, -0.16 + s * 0.09, 1.45), (1.32, -0.16 + s * 0.09, 1.45), 0.014)], BRS)
    for x in (-1.22, -1.05, -0.90, -0.55, 0.62, 0.80, 1.15):
        can(x, -0.16, 1.391, 0.046, 0.115, int(x * 7) % 5)
    for s in (-1, 1):
        for y in (-0.42, 0.10):
            box((0.07, 0.07, 1.27), (s * 1.28, y, 0.70), GRN, 0.006)
    # Portal amb les bobines d'etiquetes
    for x in (-0.62, 0.62):
        box((0.09, 0.10, 1.10), (x, 0.55, 1.88), GRN, 0.010)
    box((1.34, 0.12, 0.10), (0, 0.55, 2.42), GRN, 0.012)
    _reel((-0.36, 0.42, 2.08), X90)
    if not stalled:
        _reel((0.36, 0.42, 2.08), X90)
    for x in (-0.12, 0.06, 0.24):
        cyl(0.024, 0.20, (x, 0.42, 1.72 + 0.1 * abs(x)), STL, X90, 14)
    sheet(lambda u, v: (-0.58 + 0.64 * u, 0.37 + 0.10 * v, 2.02 - 0.42 * u + 0.12 * sin(u * 3.1)), 14, 1, 0.0012, "MAT_FnPaperOld")
    # Tauler i torreta de llums
    box((0.40, 0.18, 0.56), (1.10, 0.34, 1.68), CRM, 0.012)
    for i in range(6):
        cyl(0.018, 0.02, (1.00 + 0.10 * (i % 3), 0.245, 1.58 + 0.10 * (i // 3)), (RED, GRN, BLK, YEL, BLK, RED)[i], X90, 14)
    gauge(1.02, 0.24, 1.84, 0.045)
    gauge(1.17, 0.24, 1.84, 0.045)
    cyl(0.012, 0.30, (0.62, 0.55, 2.55), STL, segs=8)
    for i, m in enumerate(("MAT_FnPilotAmber", GRN, RED)):
        cyl(0.034, 0.055, (0.62, 0.55, 2.610 + 0.058 * i), m, segs=16)
    motor((1.18, 0.52, 0.10), 0.15, 0.40, GRY, (0, 0, pi / 2))
    wheel(0.20, 0.06, (-1.02, 0.30, 0.90), Y90, IRON)


def labeler():
    _labeler(False)


def labeler_stalled():
    """Etiquetadora oberta, amb una bobina per terra que s'ha desenrotllat."""
    _labeler(True)
    _reel((1.80, -0.92, 0.092), (0.0, 0.0, 0.0))
    sheet(lambda u, v: (1.62 - 1.75 * u, -1.12 + 0.13 * v - 0.16 * sin(u * 5), 0.008 + 0.06 * sin(u * 13) ** 2 * (1 - 0.5 * u)), 34, 1, 0.0014, "MAT_FnPaperOld", 80.0)
    for x, y, k in ((0.9, -0.80, 1), (1.2, -0.86, 2), (-0.4, -0.78, 0), (-0.75, -0.90, 3)):
        can_lying(x, y, k * 0.9, k)


def retort():
    """Autoclau horitzontal de vapor amb porta de cargols."""
    r, zc = 0.66, 1.02
    with group((0, 0, zc), Y90):
        turn([(0, -1.60), (0.28, -1.585), (0.50, -1.52), (r, -1.38), (r, 1.36), (r + 0.045, 1.36), (r + 0.045, 1.44), (0, 1.44)], GRY, segs=52, angle=30.0)
        # Aïllament de llistons entre cèrcols de llautó
        turn([(r + 0.002, -1.20), (r + 0.035, -1.19), (r + 0.035, 1.12), (r + 0.002, 1.13)], OAK, segs=52)
        for z in (-1.12, -0.56, 0.0, 0.56, 1.05):
            turn([(r + 0.034, z - 0.022), (r + 0.042, z - 0.022), (r + 0.042, z + 0.022), (r + 0.034, z + 0.022)], BRS, segs=52)
        # Porta
        turn([(0, 1.62), (0.30, 1.60), (0.52, 1.555), (0.64, 1.52), (r + 0.045, 1.50), (r + 0.045, 1.452), (0, 1.452)], IRON, segs=52, angle=30.0)
        for i in range(12):
            a = tau * i / 12
            bar(((r + 0.028) * cos(a), (r + 0.028) * sin(a), 1.35), ((r + 0.028) * cos(a), (r + 0.028) * sin(a), 1.555), 0.032, 0.032, STL, 0.004)
            ball(0.030, ((r + 0.028) * cos(a), (r + 0.028) * sin(a), 1.57), BRS, segs=10)
    handwheel(0.23, (1.70, 0, zc), Y90)
    cyl(0.028, 0.14, (1.66, 0, zc), STL, Y90, 12)
    for x in (-0.95, 0.85):
        o = loft([[(x + s * 0.10, y, z) for y, z in [(-0.62, 0.05), (0.62, 0.05)] + [((r + 0.036) * sin(a), zc - (r + 0.036) * cos(a)) for a in [0.98 - 1.96 * i / 14 for i in range(15)]]] for s in (-1, 1)], "Bressol", IRON)
        L._shade(o, 25.0)
        add(o)
        box((0.36, 1.44, 0.05), (x, 0, 0.026), IRON, 0.006)
        bolts([(x + s * 0.13, t * 0.62, 0.058) for s in (-1, 1) for t in (-1, 1)], 0.018, "z")
    # Vàlvules, manòmetres i canonades
    pipe([(-0.55, 0, zc + r), (-0.55, 0, 2.02), (-0.55, 0.52, 2.02), (-0.55, 0.70, 1.6), (-0.55, 0.70, 0.06)], 0.034, RST, 0.10, 12)
    for x in (0.05, 0.62):
        cyl(0.045, 0.10, (x, 0, zc + r + 0.06), BRS, segs=16)
        cyl(0.026, 0.20, (x, 0, zc + r + 0.18), BRS, segs=14)
    handwheel(0.10, (0.05, 0, 2.02), (0, 0, 0))
    turn([(0, 0), (0.05, 0), (0.052, 0.05), (0.036, 0.07), (0.036, 0.20), (0.052, 0.22), (0.030, 0.30), (0, 0.31)], BRS, (0.62, 0, 1.96), segs=18)
    pipe([(0.62, 0, 2.27), (0.62, 0, 2.355), (0.90, 0, 2.355)], 0.010, STL, 0.02, 8)
    ball(0.036, (0.90, 0, 2.345), IRON, segs=12)
    pipe([(0.33, 0, zc + r + 0.03), (0.33, 0, 1.94), (0.33, -0.10, 1.96)], 0.012, BRS, 0.03, 8)
    gauge(0.33, -0.12, 1.96, 0.085)
    gauge(-0.10, -r - 0.075, 1.32, 0.06)
    cyl(0.012, 0.09, (-0.10, -r - 0.03, 1.32), BRS, X90, 8)
    pipe([(0.3, -0.45, 0.62), (0.3, -0.62, 0.42), (0.3, -0.66, 0.06)], 0.030, RST, 0.06, 10)
    handwheel(0.075, (0.3, -0.735, 0.30))
    cyl(0.014, 0.09, (0.3, -0.695, 0.30), STL, X90, 8)
    label(-0.75, -r - 0.044, 1.02, 0.26, 0.12)


def tank(liquid, mat=None, level=1.52):
    """Bóta gran de dogues amb cèrcols, agitador i aixeta: salmorra o tint."""
    n, r, h = 34, 1.09, 1.72
    rng = random.Random(3)
    for i in range(n):
        a = tau * (i + 0.5) / n
        dz = rng.uniform(-0.012, 0.010)
        with group((r * cos(a), r * sin(a), 0.10), (0, 0, a)):
            box((0.052, 2 * r * sin(pi / n) + 0.0045, h - 0.10 + dz), (0, 0, (h - 0.10 + dz) / 2), OAK, 0.004, segs=1)
    cyl(r - 0.01, 0.05, (0, 0, 0.155), OAK, segs=34)
    for z in (0.26, 0.55, 0.95, 1.38, 1.60):
        ring(r + 0.031, 0.008, (0, 0, z), RST, a=68, b=6)
        ring(r + 0.031, 0.008, (0, 0, z + 0.013), RST, a=68, b=6)
        box((0.055, 0.07, 0.05), (cos(1.9 + z) * (r + 0.036), -sin(1.9 + z) * (r + 0.036), z + 0.006), RST, 0.004, (0, 0, -1.9 - z))
    cyl(r - 0.026, 0.02, (0, 0, level - 0.01), liquid, segs=40)
    for i in range(3):
        box((2.0, 0.14, 0.10), (0, -0.62 + 0.62 * i, 0.05), OAK, 0.006)


def _agitator(z=1.72):
    for y in (-0.085, 0.085):
        box((2.30, 0.05, 0.10), (0, y, z + 0.06), BLU, 0.004)
    box((0.40, 0.30, 0.022), (0, 0, z + 0.122), BLU, 0.003)


def brine_tank():
    tank("MAT_FactoryBrine")
    _agitator()
    cyl(0.026, 1.5, (0, 0, 1.12), STL, segs=12)
    for a in (0, pi / 2):
        box((1.3, 0.12, 0.014), (0, 0, 0.62), STL, 0.002, (0.5, 0, a))
    cyl(0.12, 0.16, (0, 0, 1.935), IRON, segs=20)
    with group((0, 0, 2.03)):
        turn([(0, 0), (0.15, 0), (0.15, 0.03), (0.125, 0.04), (0.125, 0.32), (0.11, 0.36), (0.13, 0.37), (0.13, 0.45), (0.09, 0.50), (0, 0.51)], GRY, segs=26, angle=32.0)
        for i in range(20):
            a = tau * i / 20
            box((0.022, 0.006, 0.26), (0.134 * cos(a), 0.134 * sin(a), 0.18), GRY, 0.0, (0, 0, a))
    cyl(0.055, 0.10, (0, -r_out(), 0.34), BRS, X90, 18)
    cyl(0.040, 0.12, (0, -r_out() - 0.09, 0.34), BRS, X90, 16)
    pipe([(0, -r_out() - 0.13, 0.34), (0, -r_out() - 0.22, 0.34), (0, -r_out() - 0.24, 0.20)], 0.032, BRS, 0.05, 12)
    cyl(0.016, 0.14, (0, -r_out() - 0.09, 0.42), STL, segs=10)
    handwheel(0.11, (0, -r_out() - 0.09, 0.50), (0, 0, 0))
    label(0.30, -r_out() + 0.012, 1.14, 0.24, 0.13)


def r_out():
    return 1.115


def fish_table():
    """Taula d'acer amb dues piques, aixeta, tallador i ganivets."""
    top = 0.94
    box((2.50, 1.02, 0.020), (0, 0, top - 0.010), ZNC, 0.004)
    for s in (-1, 1):
        box((2.50, 0.014, 0.050), (0, s * 0.507, top - 0.005), ZNC, 0.004)
        box((0.014, 1.0, 0.050), (s * 1.247, 0, top - 0.005), ZNC, 0.004)
    box((2.50, 0.016, 0.22), (0, 0.522, top + 0.10), ZNC, 0.004)
    for x in (-1.12, 0.0, 1.12):
        for y in (-0.42, 0.42):
            cyl(0.021, 0.90, (x, y, 0.475), ZNC, segs=14)
            cyl(0.032, 0.03, (x, y, 0.015), RUB, segs=14)
        cyl(0.014, 0.84, (x, 0, 0.23), ZNC, X90, 10)
    rods([((-1.12, -0.42 + 0.12 * i, 0.245), (1.12, -0.42 + 0.12 * i, 0.245), 0.018) for i in range(8)], ZNC)
    box((0.52, 0.36, 0.030), (0.05, -0.22, top + 0.0155), PINE, 0.006, (0, 0, 0.04))
    with group((0.02, -0.24, top + 0.032), (0, 0, 0.5)):
        box((0.20, 0.034, 0.0022), (0.06, 0, 0.002), STL, 0.0)
        box((0.11, 0.024, 0.016), (-0.09, 0, 0.0085), BLK, 0.004)
    with group((0.18, -0.10, top + 0.032), (0, 0, -0.9)):
        box((0.16, 0.055, 0.002), (0.05, 0, 0.002), STL, 0.0)
        box((0.11, 0.024, 0.018), (-0.08, 0, 0.0095), OAK, 0.004)
    pipe([(0.0, 0.49, 0.62), (0.0, 0.49, top + 0.20), (0.0, 0.42, top + 0.25), (0.0, 0.24, top + 0.22), (0.0, 0.22, top + 0.17)], 0.013, BRS, 0.06, 10)
    handwheel(0.032, (0.0, 0.452, top + 0.10))
    cyl(0.17, 0.26, (-0.70, 0.02, 0.386), ZNC, segs=26)
    cyl(0.155, 0.01, (-0.70, 0.02, 0.518), "MAT_FnShadow", segs=26)
    box((0.60, 0.42, 0.16), (0.62, 0.0, 0.336), BLU, 0.012)
    box((0.56, 0.38, 0.01), (0.62, 0.0, 0.4125), "MAT_FnShadow", 0.0)
    pipe([(1.0, -0.51, 0.90), (1.0, -0.555, 0.88), (1.0, -0.555, 0.80)], 0.004, STL, 0.01, 6)
    sheet(lambda u, v: (0.88 + 0.26 * u, -0.565 + 0.012 * sin(u * 14), 0.93 - 0.42 * v - 0.02 * sin(u * 3)), 12, 8, 0.004, "MAT_FnTicking", 80.0)


def dried_fish(l=0.30, seed=0):
    """Bacallà assecat i obert: plaques, espina i cua."""
    rng = random.Random(seed)
    def fn(u, v):
        s = (v - 0.5) * 2
        w = l * (0.30 * sin(min(1, u * 1.25) * pi) ** 0.6 * (1 - 0.55 * u) + 0.035 + (0.10 * max(0, u - 0.86) / 0.14))
        return (u - 0.5) * l, s * w, 0.010 + 0.022 * (1 - s * s) + 0.012 * sin(u * 9 + seed) * abs(s) + 0.008 * rng.random()
    sheet(fn, 14, 8, 0.008, "MAT_FnFishDry", 50.0)
    pipe([(-l * 0.4, 0, 0.040), (l * 0.42, 0, 0.026)], 0.005, "MAT_FnPaperOld", 0, 6, 1)


def fish_crate():
    """Caixa de peix de llistons amb sal i bacallà assecat."""
    w, d, h = 0.72, 0.46, 0.25
    for s in (-1, 1):
        for i in range(3):
            box((w, 0.014, 0.070), (0, s * (d / 2 - 0.007), 0.045 + 0.083 * i), PINE, 0.003)
            box((0.014, d - 0.03, 0.070), (s * (w / 2 - 0.018), 0, 0.045 + 0.083 * i), PINE, 0.003)
        for x in (-w / 2 + 0.045, w / 2 - 0.045):
            box((0.045, 0.022, h), (x, s * (d / 2 - 0.025), h / 2 + 0.005), PINE, 0.003)
        pipe([(s * (w / 2 - 0.012), -0.07, 0.21), (s * (w / 2 + 0.02), -0.05, 0.185), (s * (w / 2 + 0.02), 0.05, 0.185), (s * (w / 2 - 0.012), 0.07, 0.21)], 0.007, "MAT_FnRush", 0.03, 6)
    for i in range(4):
        box((w - 0.03, 0.10, 0.012), (0, -0.168 + 0.112 * i, 0.007), PINE, 0.002)
    cushion((w - 0.06, d - 0.05, 0.18), (0, 0, 0.105), "MAT_FnSalt", 0.1, r=0.03, wrinkle=0.016, n=16, seed=4)
    for i, (x, y, a, t) in enumerate(((-0.12, 0.06, 0.2, 0.10), (0.10, -0.06, 2.9, -0.08), (0.02, 0.10, 0.5, 0.05), (-0.05, -0.09, 3.4, 0.12))):
        with group((x, y, 0.198 + 0.020 * i), (t, 0.05, a)):
            dried_fish(0.40 - 0.02 * i, i)


def cold_shelf():
    """Prestatgeria galvanitzada de graella amb caixes i llaunes."""
    w, d, h = 3.30, 0.62, 2.36
    for x in (-w / 2, 0.0, w / 2):
        for y in (-d / 2, d / 2):
            cyl(0.019, h - 0.01, (x, y, h / 2 + 0.005), ZNC, segs=12)
            turn([(0, 0), (0.034, 0), (0.034, 0.012), (0.018, 0.03), (0, 0.03)], RUB, (x, y, 0), segs=12)
    zs = (0.24, 0.82, 1.40, 1.98)
    for z in zs:
        for y in (-d / 2, d / 2):
            rods([((-w / 2, y, z), (w / 2, y, z), 0.026)], ZNC)
        items = [((-w / 2 + 0.05 * i, -d / 2, z + 0.008), (-w / 2 + 0.05 * i, d / 2, z + 0.008), 0.006) for i in range(1, 66)]
        rods(items, ZNC)
    for s in (0, 1):
        bar((-w / 2 + s * w / 2 + 0.03, d / 2 + 0.012, 0.30), (s * w / 2 - 0.03, d / 2 + 0.012, 2.2), 0.020, 0.004, ZNC, 0.0)
    rng = random.Random(6)
    for k, z in enumerate(zs):
        x = -w / 2 + 0.10
        while x < w / 2 - 0.40:
            if abs(x) < 0.02:
                x += 0.05
            t = rng.random()
            if t < 0.36:
                q = rng.uniform(0.34, 0.50)
                if x + q > w / 2 - 0.05:
                    break
                carton((q, 0.42, rng.uniform(0.22, 0.38)), (x + q / 2, 0, z + 0.0115), rng.uniform(-0.05, 0.05), seed=int(x * 100) + k)
                x += q + 0.05
            elif t < 0.72:
                for i in range(3):
                    for j in range(3):
                        for lay in range(2 if t < 0.55 else 1):
                            can(x + 0.055 + 0.112 * i, -0.17 + 0.13 * j, z + 0.0115 + 0.116 * lay, k=int(t * 40) + lay, lite=True)
                x += 0.40
            else:
                x += rng.uniform(0.10, 0.35)


def compressor():
    """Compressor de fred de dos cilindres amb volant, motor i calderí."""
    for s in (-1, 1):
        box((1.86, 0.10, 0.10), (0, s * 0.30, 0.05), IRON, 0.006)
    for x in (-0.80, 0.0, 0.80):
        box((0.10, 0.70, 0.05), (x, 0, 0.115), IRON, 0.005)
    with group((0, 0.02, 0.42), Y90):
        turn([(0, -0.88), (0.13, -0.865), (0.21, -0.82), (0.24, -0.74), (0.24, 0.74), (0.21, 0.82), (0.13, 0.865), (0, 0.88)], BLU, segs=36, angle=40.0)
    for x in (-0.55, 0.55):
        box((0.07, 0.40, 0.14), (x, 0.02, 0.20), BLU, 0.006)
    box((1.40, 0.44, 0.03), (0, 0.02, 0.675), IRON, 0.004)
    # Bloc i cilindres amb aletes
    box((0.40, 0.34, 0.26), (-0.36, 0.02, 0.82), GRN, 0.03, segs=3)
    for x in (-0.46, -0.26):
        prof = [(0, 0)]
        for i in range(9):
            prof += [(0.066, 0.02 + 0.030 * i), (0.092, 0.022 + 0.030 * i), (0.092, 0.032 + 0.030 * i), (0.066, 0.034 + 0.030 * i)]
        turn(prof + [(0.075, 0.30), (0.075, 0.345), (0.05, 0.37), (0, 0.37)], GRN, (x, 0.02, 0.94), segs=24, angle=30.0)
    pipe([(-0.46, 0.02, 1.30), (-0.46, 0.02, 1.42), (-0.26, 0.02, 1.42), (-0.26, 0.02, 1.30)], 0.022, "MAT_FnCopper", 0.06, 12)
    pipe([(-0.36, 0.02, 1.42), (-0.36, 0.02, 1.50), (-0.36, 0.36, 1.50), (0.30, 0.38, 1.2), (0.62, 0.30, 0.60)], 0.018, "MAT_FnCopper", 0.10, 10)
    motor((0.36, 0.02, 0.690), 0.155, 0.42, GRY, (0, 0, -pi / 2))
    wheel(0.27, 0.07, (-0.36, -0.235, 0.86), X90, IRON)
    cyl(0.030, 0.10, (-0.36, -0.17, 0.86), STL, X90, 12)
    cyl(0.080, 0.07, (0.36, -0.235, 0.865), IRON, X90, 20)
    belt((-0.36, -0.235, 0.86), 0.272, (0.36, -0.235, 0.865), 0.080, 0.055, "y")
    # Reixeta de protecció
    pipe([(-0.68, -0.32, 0.69), (-0.68, -0.32, 1.17), (0.50, -0.32, 1.02), (0.50, -0.32, 0.69)], 0.009, YEL, 0.10, 8)
    rods([((-0.62 + 0.11 * i, -0.32, 0.69), (-0.62 + 0.11 * i, -0.32, 1.155 - 0.012 * i), 0.007) for i in range(11)], YEL)
    for x in (0.68, 0.82):
        gauge(x, -0.245, 1.10, 0.055)
    box((0.30, 0.02, 0.20), (0.75, -0.215, 1.10), GRY, 0.004)
    cyl(0.014, 0.42, (0.75, -0.20, 0.86), STL, segs=8)
    handwheel(0.06, (0.95 - 0.06, -0.10, 0.42), Y90)


def cold_door():
    """Porta aïllant de cambra: fulla gruixuda, frontisses llargues i tirador de lleva."""
    w, h = 1.90, 2.54
    box((w, 0.13, h), (0, 0.03, h / 2 + 0.01), CRM, 0.020, segs=3)
    box((w - 0.24, 0.030, h - 0.24), (0, -0.045, h / 2 + 0.01), ZNC, 0.012, segs=2)
    bolts([(s * (w / 2 - 0.17), -0.062, 0.20 + 0.18 * i) for s in (-1, 1) for i in range(13)] + [(-0.68 + 0.17 * i, -0.062, z) for i in range(9) for z in (0.17, 2.39)], 0.009)
    box((w - 0.30, 0.008, 0.36), (0, -0.063, 0.40), STL, 0.002)
    for z in (0.42, 2.14):
        box((0.86, 0.022, 0.085), (-0.50, -0.075, z), IRON, 0.006)
        cyl(0.030, 0.16, (-0.97, -0.055, z), IRON, segs=16)
        bolts([(-0.80 + 0.19 * i, -0.089, z) for i in range(4)], 0.014)
    box((0.12, 0.028, 0.42), (0.74, -0.076, 1.16), IRON, 0.008)
    pipe([(0.74, -0.09, 1.28), (0.74, -0.165, 1.25), (0.74, -0.165, 1.02), (0.74, -0.14, 0.94)], 0.015, STL, 0.04, 10)
    box((0.26, 0.05, 0.07), (0.86, -0.085, 1.28), STL, 0.010)
    turn([(0, 0), (0.13, 0), (0.13, 0.012), (0.10, 0.018), (0, 0.018)], BRS, (0.05, -0.058, 1.62), X90, 28)
    cyl(0.095, 0.006, (0.05, -0.080, 1.62), "MAT_FnGlassDirty", X90, 24)
    for s in (-1, 1):
        box((0.045, 0.05, h - 0.02), (s * (w / 2 + 0.026), 0.075, h / 2), RUB, 0.010)
    box((w + 0.09, 0.05, 0.045), (0, 0.075, h + 0.022), RUB, 0.010)


ASSETS = {
    "FB_Conveyor": conveyor, "FB_ConveyorStalled": conveyor_stalled, "FB_CanTray": can_tray, "FB_CanTraySpilled": can_tray_spilled,
    "FB_LabelerMachine": labeler, "FB_LabelerStalled": labeler_stalled, "FB_Retort": retort, "FB_BrineTank": brine_tank, "FB_FishTable": fish_table,
    "FB_FishCrate": fish_crate, "FB_ColdShelf": cold_shelf, "FB_Compressor": compressor, "FB_ColdDoor": cold_door,
}
