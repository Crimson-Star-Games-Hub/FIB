"""Objectes que es poden recollir: farmaciola, munició, energia, ferralla i
materials. Vegeu `furn_pickups.py`.
"""
import random
from math import cos, pi, sin, tau

from mathutils import Vector, noise

import furn_lib as F
import mansion_builder_lib as L
from furn_home_small import hammer, spanner
from furn_lib import ball, box, cushion, cyl, group, loft, pipe, ring, sheet, turn
from furn_market import _pliers, _screwdriver
from furn_pickups import wrap, panel, STEEL, IRON, RUST, ZINC, BRASS, COPPER, PAPER, CARD, CORK, BLACK, RUBBER, CLEAR, SHADOW, _square
from furn_plant import X90, Y90


# --- Farmaciola -------------------------------------------------------------------

def first_aid():
    """Farmaciola de xapa blanca amb creu, tanques i nansa."""
    w, d, h = 0.26, 0.10, 0.185
    box((w, d, h * 0.62), (0, 0, h * 0.31), "MAT_FnEnamel", 0.010, segs=3)
    box((w, d, h * 0.375), (0, 0, h * 0.8125), "MAT_FnEnamel", 0.010, segs=3)
    box((w + 0.003, d + 0.003, 0.006), (0, 0, h * 0.62), STEEL, 0.001)
    panel("cross", 0.092, 0.092, (0, -d / 2 - 0.0006, 0.073))
    for s in (-1, 1):
        box((0.020, 0.005, 0.040), (s * 0.088, -d / 2 - 0.0022, h * 0.62), STEEL, 0.0015)
        box((0.012, 0.004, 0.018), (s * 0.088, -d / 2 - 0.0062, h * 0.60), STEEL, 0.0012)
        box((0.022, 0.012, 0.006), (s * 0.045, 0, h + 0.002), STEEL, 0.001)
    pipe([(-0.045, 0, h + 0.004), (-0.045, 0, h + 0.024), (0.045, 0, h + 0.024), (0.045, 0, h + 0.004)], 0.0045, STEEL, 0.012, 9)
    cyl(0.0075, 0.062, (0, 0, h + 0.024), RUBBER, Y90, 14)


def bandage():
    """Dos rotlles de bena, un de començat, i l'agulla imperdible."""
    for x, y, l, a in ((-0.030, 0.010, 0.058, 0.2), (0.045, -0.006, 0.050, -0.35)):
        with group((x, y, 0.0205), (0, 0, a)):
            turn([(0, -l / 2 + 0.002)] + [(0.0030 + 0.0027 * k, -l / 2 + (0.0016 if k % 2 else 0.0)) for k in range(7)] + [(0.0205, -l / 2 + 0.001), (0.0205, l / 2 - 0.001)] + [(0.0192 - 0.0027 * k, l / 2 - (0.0016 if k % 2 else 0.0)) for k in range(7)] + [(0, l / 2 - 0.002)], "MAT_FnLinen", rot=X90, segs=26, angle=35.0)
    with group((0.045, -0.006, 0), (0, 0, -0.35)):
        sheet(lambda u, v: (0.016 + 0.100 * u, 0.050 * (v - 0.5), 0.0020 + 0.0016 * sin(u * 9) + 0.018 * max(0, 0.18 - u) ** 1.0 * 1.4), 16, 4, 0.0011, "MAT_FnLinen")
    with group((-0.012, -0.052, 0.0022), (0, 0, 0.3)):
        pipe([(0.018, 0.0035, 0), (-0.016, 0.0035, 0), (-0.020, 0, 0), (-0.016, -0.0035, 0), (0.018, -0.0020, 0)], 0.0008, STEEL, 0.003, 6)
        box((0.008, 0.010, 0.003), (0.019, 0, 0), STEEL, 0.001)


def tiza():
    """Dosi de Tiza: vial amb pols blanca i paperina doblegada."""
    with group((0.0, 0.0, 0.0), (0, 0, 0.35)):
        with group((-0.030, 0.012, 0.0110), Y90):
            turn([(0, 0.002), (0.009, 0.0), (0.0108, 0.002), (0.0108, 0.046), (0.0085, 0.051), (0.0070, 0.053), (0.0070, 0.058), (0.0085, 0.059), (0.0085, 0.062), (0.0060, 0.062)], CLEAR, segs=22, angle=50.0)
            turn([(0, 0.003), (0.0088, 0.003), (0.0092, 0.006), (0.0092, 0.030), (0.006, 0.036), (0, 0.037)], "MAT_FnSalt", segs=18)
            turn([(0, 0.055), (0.0060, 0.055), (0.0072, 0.064), (0.0075, 0.072), (0, 0.073)], CORK, segs=16)
    with group((0.010, -0.034, 0.0), (0, 0, -0.25)):
        sheet(lambda u, v: (0.078 * (u - 0.5), 0.052 * (v - 0.5), 0.0014 + 0.0060 * abs(2 * v - 1) ** 1.6 + 0.0010 * sin(u * 12)), 14, 10, 0.0005, PAPER)
        rng = random.Random(4)
        sheet(lambda u, v: (0.044 * (u - 0.5), 0.020 * (v - 0.5), 0.0014 + 0.0068 * max(0.0, 1 - (2 * u - 1) ** 2 - (2 * v - 1) ** 2) ** 0.7 + 0.0008 * noise.noise(Vector((u * 14, v * 9, 1)))), 14, 8, 0.0004, "MAT_FnSalt")
        for i in range(4):
            box((0.004, 0.003, 0.0026), (rng.uniform(-0.02, 0.02), rng.uniform(-0.008, 0.008), 0.0075), "MAT_FnSalt", 0.0006, (rng.random(), rng.random(), rng.random() * 3))
    for k in range(2):  # guixos trencats
        with group((0.052 + 0.010 * k, 0.020 - 0.014 * k, 0.0048), (0, 0, 0.8 + 0.5 * k)):
            cyl(0.0046, 0.034 - 0.012 * k, (0, 0, 0), "MAT_FnSalt", Y90, 14, 0.0008)


# --- Munició i energia ------------------------------------------------------------

def round9(loc=(0, 0, 0), rot=(0, 0, 0)):
    """Cartutx de pistola dret, amb base a z = 0."""
    with group(loc, rot):
        turn([(0, 0), (0.0046, 0), (0.0048, 0.0008), (0.0048, 0.0014), (0.0041, 0.0020), (0.0048, 0.0028), (0.0048, 0.0192), (0, 0.0192)], BRASS, segs=14, angle=35.0)
        turn([(0.0045, 0.0190), (0.0045, 0.0212), (0.0040, 0.0245), (0.0026, 0.0280), (0.0010, 0.0295), (0, 0.0297)], COPPER, segs=14, angle=60.0)


def shell12(loc=(0, 0, 0), rot=(0, 0, 0), mat="MAT_FnPaintRed"):
    """Cartutx d'escopeta dret, amb el culot de llautó a z = 0."""
    with group(loc, rot):
        turn([(0, 0.0004), (0.0035, 0.0), (0.0110, 0), (0.0112, 0.0016), (0.0103, 0.0022), (0.0103, 0.0160), (0.0100, 0.0166), (0, 0.0166)], BRASS, segs=18, angle=35.0)
        turn([(0.0099, 0.0160), (0.0100, 0.0610), (0.0092, 0.0650), (0.0068, 0.0645), (0.0030, 0.0615), (0, 0.0612)], mat, segs=18, angle=35.0)


def _ammo_box(w, d, h, key, mat):
    """Capsa de cartró amb la solapa oberta enrere."""
    t = 0.0016
    for s in (-1, 1):
        box((t, d, h), (s * (w - t) / 2, 0, h / 2), mat, 0.0004)
        box((w - 2 * t, t, h), (0, s * (d - t) / 2, h / 2), mat, 0.0004)
    box((w - 2 * t, d - 2 * t, t), (0, 0, t / 2 + 0.0005), mat, 0.0)
    panel(key, w * 0.96, h * 0.92, (0, -d / 2 - 0.0009, h / 2))
    with group((0, d / 2, h), (-0.75, 0, 0)):
        box((w, t, d * 0.96), (0, 0, d * 0.48), mat, 0.0004)
        box((w * 0.94, d * 0.20, t), (0, -d * 0.10, d * 0.96), mat, 0.0004)


def bullets():
    w, d, h = 0.084, 0.050, 0.034
    _ammo_box(w, d, h, "bullets", CARD)
    box((w - 0.004, d - 0.004, 0.003), (0, 0, 0.0052), PAPER, 0.0)
    for i in range(7):
        for j in range(4):
            if (i, j) not in ((6, 0), (5, 0), (6, 1)):
                round9((-0.0335 + 0.0112 * i, -0.0168 + 0.0112 * j, 0.0068))
    for x, y, a in ((0.060, -0.020, 0.4), (0.058, -0.040, -0.5), (0.030, -0.046, 1.1)):
        round9((x, y, 0.0048), (0, pi / 2, a))


def shells():
    w, d, h = 0.112, 0.070, 0.072
    _ammo_box(w, d, h, "shells", "MAT_FnFolder")
    box((w - 0.004, d - 0.004, 0.003), (0, 0, 0.006), CARD, 0.0)
    for i in range(4):
        for j in range(2):
            if (i, j) != (3, 0):
                shell12((-0.0365 + 0.0243 * i, -0.0150 + 0.0290 * j, 0.0080), mat="MAT_FnPaintRed")
    for x, y, a in ((0.078, -0.030, 0.3), (0.044, -0.060, -0.35)):
        shell12((x, y, 0.0112), (0, pi / 2, a))


def car_battery():
    """Bateria d'automòbil amb borns, taps i nansa."""
    w, d, h = 0.205, 0.130, 0.140
    box((w, d, h), (0, 0, h / 2), BLACK, 0.006, segs=2)
    for s in (-1, 1):
        for k in range(8):
            box((0.006, 0.004, h * 0.62), (-0.084 + 0.024 * k, s * (d / 2 + 0.0005), h * 0.36), BLACK, 0.001)
    box((w + 0.008, d + 0.008, 0.022), (0, 0, h + 0.006), BLACK, 0.004)
    box((w - 0.055, 0.044, 0.010), (0, 0.030, h + 0.021), BLACK, 0.003)
    for k in range(6):
        turn([(0, 0), (0.0095, 0), (0.0095, 0.004), (0.0075, 0.006), (0, 0.006)], "MAT_FnYellow", (-0.0625 + 0.025 * k, 0.030, h + 0.0255), segs=14)
    for s, m in ((-1, BLACK), (1, "MAT_FnPaintRed")):
        turn([(0, 0), (0.0145, 0), (0.0145, 0.004), (0, 0.004)], m, (s * 0.078, -0.036, h + 0.0165), segs=18)
        turn([(0, 0), (0.0088, 0), (0.0078, 0.018), (0.0070, 0.019), (0, 0.019)], "MAT_FnGrey", (s * 0.078, -0.036, h + 0.020), segs=18)
        for i in range(8):  # sulfat
            a = 2.4 * i
            ball(0.0036, (s * 0.078 + 0.0125 * cos(a), -0.036 + 0.0125 * sin(a), h + 0.0215), "MAT_FnSalt" if i % 3 else "MAT_FnShellGreen", (1.2, 1, 0.7), 6)
    panel("battery", 0.120, 0.088, (0, -d / 2 - 0.0032, 0.066))
    for s in (-1, 1):
        box((0.010, 0.050, 0.014), (s * (w / 2 + 0.006), 0, h - 0.018), BLACK, 0.003)


def gunpowder():
    """Llauna de pólvora amb el tap obert i un polsim vessat."""
    w, d, h = 0.088, 0.044, 0.135
    o = loft([_square(z, a, b, r) for z, a, b, r in ((0.0, w / 2 - 0.002, d / 2 - 0.002, 0.012), (0.003, w / 2, d / 2, 0.013), (h - 0.006, w / 2, d / 2, 0.013), (h, w / 2 - 0.006, d / 2 - 0.006, 0.010), (h + 0.001, 0.016, 0.014, 0.012))], "Llauna", "MAT_FnRed")
    L._shade(o, 35.0)
    F.add(o)
    turn([(0.0135, 0), (0.0145, 0.002), (0.0145, 0.014), (0.0115, 0.014), (0.0115, 0.004), (0, 0.004)], BRASS, (0, 0, h), segs=22)
    turn([(0, 0.0045), (0.0112, 0.0045), (0, 0.0085)], "MAT_FnCoal", (0, 0, h), segs=14)
    panel("powder", 0.072, 0.060, (0, -d / 2 - 0.0005, 0.070))
    with group((0.062, -0.018, 0.0), (0, 0, 0.6)):
        turn([(0, 0.0125), (0.0150, 0.0125), (0.0160, 0.0110), (0.0160, 0.0), (0.0145, 0.0), (0.0145, 0.0095), (0, 0.0095)], BRASS, segs=22, angle=35.0)
    sheet(lambda u, v: (-0.030 + 0.085 * (u - 0.5) + 0.004 * sin(v * 13), -0.054 + 0.052 * (v - 0.5) + 0.003 * sin(u * 17), 0.0008 + 0.0125 * max(0.0, 1 - (2 * u - 1) ** 2 - (2 * v - 1) ** 2) ** 0.9 + 0.0006 * noise.noise(Vector((u * 30, v * 20, 2)))), 18, 12, 0.0005, "MAT_FnCoal")


def dead_battery():
    """Dues piles cilíndriques sulfatades."""
    for k, (x, y, a) in enumerate(((-0.018, 0.012, 0.35), (0.020, -0.018, -0.55))):
        with group((x, y, 0.0165), (0, 0, a)):
            with group((-0.030, 0, 0), Y90):
                turn([(0, 0.0012), (0.0120, 0.0012), (0.0130, 0.0), (0.0162, 0.0), (0.0162, 0.0585), (0.0145, 0.0600), (0.0070, 0.0600), (0.0065, 0.0625), (0, 0.0630)], STEEL, segs=26, angle=30.0)
                wrap("cell", 0.0162, 0.0035, 0.0560, 6.1, 1.4 + k, 26)
                for i in range(9):
                    q = 2.4 * i
                    ball(0.0030, (0.0115 * cos(q), 0.0115 * sin(q), 0.0605), "MAT_FnSalt" if i % 3 else RUST, (1.3, 1.1, 0.7), 6)
    turn([(0, 0.0004), (0.016, 0.0004), (0.013, 0.0014), (0, 0.0018)], "MAT_FnStain", (0.050, -0.040, 0), segs=16)


# --- Ferralla i materials ---------------------------------------------------------

def _gear(r, w, n, loc, rot, mat):
    with group(loc, rot):
        pts = []
        for i in range(n):
            for da, q in ((-0.30, 0.86), (-0.17, 1.0), (0.17, 1.0), (0.30, 0.86)):
                a = tau * (i + da) / n
                pts.append((r * q * cos(a), r * q * sin(a)))
        F.add(loft([[(x, y, z) for x, y in pts] for z in (-w / 2, w / 2)], "Engranatge", mat))
        for s in (-1, 1):
            turn([(r * 0.20, 0), (r * 0.34, 0), (r * 0.34, w * 0.35), (r * 0.20, w * 0.35)], mat, (0, 0, s * w / 2 if s > 0 else -w / 2 - w * 0.35), segs=18)
        cyl(r * 0.20, w * 1.9, (0, 0, 0), SHADOW, segs=14)


def scrap_iron():
    """Ferro vell: angle, tub, barres corrugades i una brida."""
    with group((-0.02, 0.025, 0.004), (0, 0, 0.22)):
        for w, dd, y, z in ((0.004, 0.040, 0.018, 0.018), (0.040, 0.004, 0.0, 0.0)):
            box((0.30, w, dd), (0, y, z), RUST, 0.0008)
        for x in (-0.11, 0.0, 0.11):
            cyl(0.006, 0.0058, (x, -0.004, 0.0002), SHADOW, segs=12)
    with group((0.02, -0.055, 0.017), (0, 0, -0.18)):
        turn([(0.0125, -0.135), (0.0168, -0.135), (0.0168, 0.115), (0.0195, 0.116), (0.0195, 0.140), (0.0125, 0.140), (0.0125, -0.134)], IRON, rot=Y90, segs=22, angle=30.0)
        cyl(0.0126, 0.240, (0, 0, 0), SHADOW, Y90, 14)
    for k, (y, a, z) in enumerate(((-0.015, 0.55, 0.032), (0.004, -0.40, 0.043))):
        with group((0, y, z), (0, 0.03, a)):
            pipe([(-0.15, 0, 0), (0.06, 0, 0), (0.12, 0.045 * (1 - 2 * k), 0.004)], 0.0055, RUST, 0.03, 9)
            for i in range(14):
                ring(0.0058, 0.0009, (-0.145 + 0.0135 * i, 0, 0), RUST, (0, pi / 2 + 0.3, 0), 10, 4)
    with group((0.105, 0.052, 0.013), (0.18, 0.1, 0)):
        turn([(0.020, 0), (0.046, 0), (0.046, 0.009), (0.030, 0.010), (0.026, 0.022), (0.020, 0.022), (0.020, 0.0)], RUST, segs=30, angle=30.0)
        for i in range(6):
            a = tau * i / 6
            cyl(0.0042, 0.0098, (0.038 * cos(a), 0.038 * sin(a), 0.0050), SHADOW, segs=8)


def scrap_metal():
    """Ferralla: engranatge, molla, planxa doblegada, femelles i filferro."""
    sheet(lambda u, v: (-0.110 + 0.150 * u, -0.070 + 0.125 * v, 0.003 + 0.030 * max(0, u - 0.55) ** 1.3 * 2.2 + 0.008 * sin(v * 6) * u), 12, 9, 0.0016, ZINC)
    _gear(0.043, 0.011, 16, (0.040, 0.036, 0.022), (0.35, 0.12, 0.2), STEEL)
    _gear(0.024, 0.009, 11, (-0.048, 0.020, 0.013), (0.05, 0.05, 0.3), BRASS)
    n = 8
    with group((-0.070, -0.040, 0.017), (0, 0, 0.35)):
        pipe([(-0.045 + 0.090 * k / (n * 12), 0.0125 * cos(tau * k / 12), 0.0125 * sin(tau * k / 12)) for k in range(n * 12 + 1)], 0.0019, STEEL, 0, 6, 1)
    pipe([(0.060, -0.060, 0.004), (0.110, -0.030, 0.010), (0.080, 0.000, 0.016), (0.040, -0.030, 0.010), (0.080, -0.070, 0.006), (0.120, -0.050, 0.004)], 0.0016, COPPER, 0.04, 6)
    for x, y, r in ((0.005, -0.055, 0.011), (0.030, -0.075, 0.008), (0.100, 0.075, 0.009)):
        turn([(r * 0.55, 0), (r, 0), (r, r * 0.8), (r * 0.55, r * 0.8), (r * 0.55, 0)], RUST, (x, y, 0.0), segs=6, angle=20.0)
    box((0.120, 0.018, 0.004), (0.020, -0.010, 0.0235), RUST, 0.001, (0.2, -0.10, -0.7))


def _screw(l, r, loc, rot, mat, hexa=False):
    with group(loc, rot):
        turn([(0, 0), (r * 2.0, 0), (r * 2.0, r * 1.2), (0, r * 1.2)] if hexa else [(0, 0), (r * 1.2, 0), (r * 2.0, r * 0.7), (r * 1.9, r * 1.2), (0, r * 1.2)], mat, segs=6 if hexa else 12, angle=25.0)
        prof, m = [(r, 0)], int(l / (r * 0.85))
        for k in range(m):
            z = -l * (0.12 + 0.88 * k / m)
            prof += [(r, z), (r * 0.76, z - r * 0.42)]
        turn(list(reversed(prof + [(0, -l - r * (0 if hexa else 1.6))])), mat, segs=9, angle=20.0)


def screws():
    """Llauna plana amb cargols, femelles i volanderes vessats."""
    rng = random.Random(17)
    turn([(0, 0), (0.044, 0), (0.046, 0.002), (0.046, 0.020), (0.0445, 0.021), (0.0440, 0.003), (0, 0.003)], RUST, (-0.012, 0.014, 0), segs=30, angle=35.0)
    for i in range(26):
        a, q = rng.uniform(0, tau), 0.030 * rng.random() ** 0.5
        x, y, z = -0.012 + q * cos(a), 0.014 + q * sin(a), 0.008 + rng.uniform(0, 0.013) * (1 - q / 0.05)
        _screw(rng.uniform(0.018, 0.026), 0.0023, (x, y, z), (pi / 2 + rng.uniform(-0.3, 0.3), 0, rng.uniform(0, tau)), (STEEL, BRASS, ZINC, RUST)[i % 4], i % 3 == 0)
    for i in range(7):
        a = -0.5 - 0.42 * i
        r = rng.uniform(0.060, 0.080)
        _screw(rng.uniform(0.020, 0.032), 0.0026, (r * cos(a), r * sin(a) + 0.012, 0.0062), (pi / 2, 0, rng.uniform(0, tau)), (STEEL, ZINC, RUST)[i % 3], i % 2 == 0)
    for i in range(5):
        a, r = -2.6 + 0.55 * i, 0.056
        turn([(0.0032, 0), (0.0068, 0), (0.0068, 0.0050 if i % 2 else 0.0013), (0.0032, 0.0050 if i % 2 else 0.0013), (0.0032, 0)], (ZINC, BRASS)[i % 2], (r * cos(a) - 0.012, r * sin(a) + 0.014, 0.0008), segs=6 if i % 2 else 16, angle=25.0)


def repair_kit():
    """Estoig de lona desplegat amb eines, cinta i un pot d'oli."""
    sheet(lambda u, v: ((u - 0.5) * 0.36 + 0.006 * sin(v * 9), (v - 0.5) * 0.25 + 0.005 * sin(u * 10), 0.003 + 0.003 * abs(sin(u * 11 + v * 4)) + 0.030 * max(0, u - 0.88) * 6 * (1 - u) * 8), 24, 16, 0.0022, "MAT_Canvas")
    cushion((0.030, 0.246, 0.026), (0.176, 0, 0.0135), "MAT_Canvas", 0.10, r=0.010, wrinkle=0.002, n=8, seed=2)
    box((0.31, 0.062, 0.0024), (-0.012, -0.076, 0.0080), "MAT_Canvas", 0.001)
    for x in (-0.115, -0.055, 0.005, 0.065, 0.125):
        box((0.0022, 0.062, 0.0010), (x, -0.076, 0.0097), "MAT_FnCoir", 0.0)
    with group((-0.140, 0.010, 0.0065), (0, 0, pi / 2), 0.80):
        hammer()
    with group((-0.082, -0.010, 0.0075), (0, 0, pi / 2), 0.78):
        spanner(0.20)
    with group((-0.026, 0.020, 0.0060), (0, 0, pi / 2), 0.95):
        _screwdriver("MAT_FnPaintRed", 0.09)
    with group((0.032, 0.045, 0.0060), (0, 0, pi / 2 + 0.05), 0.85):
        _pliers()
    with group((0.105, 0.030, 0.006)):
        turn([(0.018, 0), (0.030, 0), (0.030, 0.018), (0.018, 0.018), (0.018, 0)], BLACK, segs=30, angle=35.0)
    with group((0.100, -0.045, 0.0085)):
        turn([(0, 0), (0.0145, 0), (0.0150, 0.002), (0.0150, 0.048), (0.010, 0.055), (0.0045, 0.060), (0.0030, 0.078), (0, 0.078)], "MAT_FnOilCan", segs=22, angle=40.0)


def plastic():
    """Plàstic per reciclar: garrafa aixafada, ampolla i tapes."""
    n = 28
    rng = random.Random(8)
    def crushed(r, l, k, seed, mat):
        prof = [(0.80, 0.0), (1.0, 0.03)] + [(1.0 - 0.05 * (i % 2), 0.06 + 0.60 * i / 10) for i in range(11)] + [(0.92, 0.72), (0.60, 0.84), (0.30, 0.90), (0.28, 0.99)]
        secs = []
        for q, t in prof:
            sec = []
            for i in range(n):
                a = tau * i / n
                d = 1 + 0.16 * noise.noise(Vector((cos(a) * 1.6, sin(a) * 1.6, t * 5 + seed)))
                w = 1 - k * max(0.0, sin(pi * min(1, t * 1.15))) * 0.9
                sec.append((l * t, r * q * d * cos(a) * (1.15 if t < 0.8 else 1), r * q * d * sin(a) * w))
            secs.append(sec)
        o = loft(secs, "Plastic", mat)
        L._shade(o, 40.0)
        F.add(o)
    with group((-0.130, 0.020, 0.040), (0, 0, 0.12)):
        crushed(0.050, 0.230, 0.42, 1.0, "MAT_FnPlastic")
        cyl(0.0165, 0.016, (0.236, 0, 0), "MAT_FnEnamelBlue", Y90, 16, 0.001)
        pipe([(0.150, 0, 0.036), (0.170, 0, 0.058), (0.205, 0, 0.050), (0.212, 0, 0.014)], 0.0062, "MAT_FnPlastic", 0.02, 8)
    with group((-0.060, -0.070, 0.024), (0, 0, -0.35)):
        crushed(0.029, 0.190, 0.50, 4.0, CLEAR)
        cyl(0.0095, 0.012, (0.194, 0, 0), "MAT_FnPaintRed", Y90, 14, 0.001)
    for x, y, m in ((0.105, 0.090, "MAT_FnMustardPlastic"), (-0.120, -0.062, "MAT_FnEnamelBlue"), (0.135, -0.040, "MAT_FnPlastic")):
        turn([(0, 0.0100), (0.0150, 0.0100), (0.0160, 0.0085), (0.0160, 0), (0.0146, 0), (0.0146, 0.0078), (0, 0.0078)], m, (x, y, 0), segs=20, angle=35.0)
    turn([(0.026, 0.0), (0.036, 0.060), (0.038, 0.062), (0.036, 0.064), (0.0340, 0.060), (0.0245, 0.003), (0, 0.003), (0, 0)], "MAT_FnMustardPlastic", (0.135, 0.035, 0.034), (1.45, 0.0, 0.7), 24, 35.0)


def leather():
    """Pell adobada enrotllada i lligada, amb un retall."""
    turns = 2.6
    n = 46
    def roll(u, v):
        a = turns * tau * u
        r = 0.012 + 0.030 * u
        return ((v - 0.5) * (0.270 + 0.018 * sin(a * 0.7)), r * cos(a), 0.0435 + r * sin(a))
    sheet(roll, n, 10, 0.0032, "MAT_FnLeather")
    for x in (-0.068, 0.070):
        for q in (-1, 1):
            ring(0.0455, 0.0022, (x + 0.0025 * q, 0.0, 0.0445), "MAT_FnBookTan", Y90, 30, 6)
        for s in (-1, 1):
            pipe([(x, -0.030, 0.0790), (x + s * 0.016, -0.045, 0.080), (x + s * 0.022, -0.058, 0.058)], 0.0018, "MAT_FnBookTan", 0.01, 5)
    sheet(lambda u, v: (-0.080 + 0.170 * u + 0.012 * sin(v * 7), -0.115 + 0.075 * v + 0.010 * sin(u * 8), 0.0035 + 0.006 * abs(sin(u * 5 + v * 3))), 16, 8, 0.0026, "MAT_FnLeather")


def crushed_can():
    """Llauna de conserva oberta, aixafada i rovellada."""
    n = 36
    with group((0, 0, 0.0305), (0, 0, 0.4)):
        def sec(t, k=1.0):
            out = []
            for i in range(n):
                a = tau * i / n
                d = 1 + 0.10 * noise.noise(Vector((cos(a) * 1.5, sin(a) * 1.5, t * 4))) - 0.26 * max(0.0, sin(a)) ** 2 * sin(pi * t) ** 0.8
                out.append((-0.055 + 0.110 * t, 0.0345 * k * d * cos(a) * 1.05, 0.0325 * k * d * sin(a) * 0.92))
            return out
        ts = [0.0, 0.02, 0.04] + [0.04 + 0.92 * k / 14 for k in range(1, 15)] + [0.98, 1.0]
        outer = [sec(t, (1.03 if t in (0.02, 0.98) else 1.0) - (0.018 if 2 < i < 17 and i % 2 else 0)) for i, t in enumerate(ts)]
        inner = [sec(t, 0.96) for t in (1.0, 0.7, 0.4, 0.06)]
        o = loft(outer + inner, "Llauna", RUST)
        L._shade(o, 35.0)
        F.add(o)
        with group((0.056, 0, -0.029), (0, -0.95, 0)):  # tapa dentada
            rim = [(0.0325 * (1 + 0.025 * (k % 2)) * cos(tau * k / 40), 0.0325 * (1 + 0.025 * (k % 2)) * sin(tau * k / 40)) for k in range(40)]
            F.add(loft([[(0.034 + x, y, z + 0.004 * sin(x * 60)) for x, y in rim] for z in (-0.0005, 0.0005)], "Tapa", ZINC))


ASSETS = {
    "PK_FirstAidKit": first_aid, "PK_Bandage": bandage, "PK_Tiza": tiza, "PK_Bullets": bullets, "PK_Shells": shells, "PK_CarBattery": car_battery,
    "PK_Gunpowder": gunpowder, "PK_DeadBattery": dead_battery, "PK_ScrapIron": scrap_iron, "PK_ScrapMetal": scrap_metal, "PK_Screws": screws,
    "PK_RepairKit": repair_kit, "PK_PlasticWaste": plastic, "PK_Leather": leather, "PK_CrushedCan": crushed_can,
}
