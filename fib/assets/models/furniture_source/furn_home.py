"""Mobles de menjador i habitació de les cases d'El Raso (CB_*)."""
import random
from math import cos, pi, radians, sin, tau

import bmesh
from mathutils import Vector, noise

import mansion_builder_lib as L
from pilot_car import new_object

from furn_lib import (add, ball, bar, book, books, bottle, box, cup, cushion, cyl, group, knob, pipe,
                      pull, ring, sheet, turn)

WAL, OAK, PINE = "MAT_FnWalnut", "MAT_FnOak", "MAT_FnPine"
CHROME, BRASS, BLACK = "MAT_FnChrome", "MAT_FnBrass", "MAT_FnBlack"


def leg(x, y, h, r=0.022, r2=0.012, splay=(0, 0), mat=WAL, tip=BRASS):
    """Pota de fus dels anys seixanta amb virolla."""
    top, bot = Vector((x, y, h)), Vector((x + splay[0], y + splay[1], 0.0))
    d = bot - top
    n = 5
    pipe([top + d * (i / n) for i in range(n + 1)], r, mat, bend=0.0, segs=12, steps=1, taper=r2)
    if tip:
        pipe([top + d * 0.84, bot], r2 + (r - r2) * 0.16 + 0.0012, tip, bend=0, segs=12, steps=1, taper=r2 + 0.0012)


def stains(x0, x1, y0, y1, z, seed, n=5):
    rng = random.Random(seed)
    for _ in range(n):
        ring(0.036, 0.0009, (rng.uniform(x0, x1), rng.uniform(y0, y1), z), "MAT_FnStain", a=22, b=4)


# --- Taules i cadires ----------------------------------------------------------

def table():
    """Taula de cuina: fórmica amb cantell d'alumini i potes de tub."""
    box((1.48, 0.83, 0.026), (0, 0, 0.744), "MAT_FnFormica", 0.004)
    box((1.50, 0.85, 0.030), (0, 0, 0.740), "MAT_FnSteel", 0.008)
    P_top = 0.757
    for s in (-1, 1):
        box((1.28, 0.020, 0.085), (0, s * 0.355, 0.683), OAK, 0.003)
        box((0.020, 0.69, 0.085), (s * 0.64, 0, 0.683), OAK, 0.003)
        for t in (-1, 1):
            leg(s * 0.655, t * 0.355, 0.722, 0.021, 0.013, (s * 0.045, t * 0.03), CHROME, "MAT_FnRubber")
    box((0.42, 0.018, 0.062), (0, -0.368, 0.683), OAK, 0.003)
    knob(0, -0.377, 0.683, 0.013)
    # Gerra d'esmalt, fruitera de vímet i un drap
    turn([(0, 0), (0.052, 0), (0.060, 0.02), (0.058, 0.13), (0.040, 0.185), (0.046, 0.225), (0.043, 0.225), (0.036, 0.186), (0, 0.17)],
         "MAT_FnEnamel", (-0.10, 0.13, P_top), segs=24)
    pipe([(-0.054, 0.13, P_top + 0.19), (0.005, 0.13, P_top + 0.19), (0.005, 0.13, P_top + 0.06), (-0.044, 0.13, P_top + 0.05)], 0.006, "MAT_FnEnamel", 0.03, 8)
    sheet(lambda u, v: (0.30 + 0.26 * u + 0.012 * sin(v * 7), 0.05 + 0.24 * v + 0.01 * sin(u * 6), P_top + 0.004 + 0.006 * abs(sin(u * 9 + v * 4)) * (1 - abs(2 * v - 1))),
          14, 12, 0.003, "MAT_FnCheck")
    stains(-0.6, 0.6, -0.3, 0.3, P_top, 3, 3)


def table_worn():
    """Taula vella de pi: posts, calaix i potes tornejades."""
    rng = random.Random(8)
    w = 0.85 / 5
    for i in range(5):
        y = -0.425 + w * (i + 0.5)
        dx = rng.uniform(-0.012, 0.012)
        box((1.54 + rng.uniform(-0.03, 0.02), w - 0.004, 0.034), (dx, y, 0.741 + rng.uniform(-0.0015, 0.0015)), PINE, 0.005,
            (rng.uniform(-0.006, 0.006), 0, rng.uniform(-0.002, 0.002)))
    for s in (-1, 1):
        box((1.30, 0.024, 0.10), (0, s * 0.35, 0.674), PINE, 0.003)
        box((0.024, 0.68, 0.10), (s * 0.66, 0, 0.674), PINE, 0.003)
        for t in (-1, 1):
            box((0.075, 0.075, 0.17), (s * 0.66, t * 0.35, 0.638), PINE, 0.005)
            turn([(0, 0), (0.020, 0), (0.026, 0.02), (0.022, 0.06), (0.030, 0.36), (0.036, 0.46), (0.026, 0.485), (0.037, 0.51), (0.026, 0.535), (0.034, 0.555), (0, 0.555)],
                 PINE, (s * 0.66, t * 0.35, 0), segs=16)
    box((0.46, 0.022, 0.078), (-0.18, -0.363, 0.672), PINE, 0.004)
    knob(-0.18, -0.374, 0.672, 0.015, "MAT_FnIron")
    # Falca sota una pota i cantonada nova clavada
    box((0.09, 0.07, 0.006), (0.66, -0.35, 0.0038), "MAT_FnCard", 0.001, (0, 0, 0.3))
    for x, y in ((-0.70, -0.30), (-0.70, 0.30), (0.70, -0.30), (0.70, 0.30), (-0.70, 0.0), (0.70, 0.0)):
        cyl(0.004, 0.002, (x, y, 0.7595), "MAT_FnIron", segs=8)
    stains(-0.6, 0.6, -0.3, 0.3, 0.7595, 5, 7)


def rush_seat(z, w0, w1, d, cy=0.0):
    """Seient de boga: cordills concèntrics que es troben a les diagonals."""
    n = 10
    for i in range(n - 1):
        t = 1.0 - i / n
        dz = -0.010 * (1 - t) + 0.004 * sin(i * 2.2)
        a, b, c = w0 / 2 * t, w1 / 2 * t, d / 2 * t
        pts = [(0, cy - c, z + dz), (a, cy - c, z + dz), (b, cy + c, z + dz), (-b, cy + c, z + dz), (-a, cy - c, z + dz), (0, cy - c, z + dz)]
        pipe(pts, d / n / 2 * 0.56, "MAT_FnRush", bend=0.012 * t, segs=6, steps=1)
    box((w1 * 0.88, d * 0.92, 0.014), (0, cy, z - 0.014), "MAT_FnRush", 0.004)


def chair(missing_leg=False):
    """Cadira de boga: muntants tornejats, travessers corbats i seient trenat."""
    for s in (-1, 1):
        pipe([(s * 0.180, 0.185, 0.0), (s * 0.180, 0.185, 0.43), (s * 0.186, 0.215, 0.62), (s * 0.190, 0.255, 0.80)], 0.0165, OAK, 0.12, 12)
        ball(0.020, (s * 0.190, 0.256, 0.796), OAK, (1, 1, 0.75), 12)
        if not (missing_leg and s > 0):
            turn([(0, 0), (0.013, 0), (0.018, 0.08), (0.019, 0.30), (0.015, 0.36), (0.021, 0.40), (0.021, 0.455), (0.012, 0.468), (0.009, 0.470), (0, 0.472)],
                 OAK, (s * 0.203, -0.205, 0), segs=12)
        for z in (0.16, 0.28):
            pipe([(s * 0.203, -0.205, z), (s * 0.180, 0.185, z + 0.01)], 0.0095, OAK, 0, 8, 1)
    for z in (0.13, 0.24):
        pipe([(-0.203, -0.205, z), (0.203, -0.205, z)], 0.0105, OAK, 0, 8, 1)
    pipe([(-0.18, 0.185, 0.20), (0.18, 0.185, 0.20)], 0.0095, OAK, 0, 8, 1)
    rush_seat(0.447, 0.425, 0.375, 0.385, -0.008)
    for i, z in enumerate((0.555, 0.655, 0.755)):
        y, h = 0.198 + 0.022 * i + (0.008 if i else 0), 0.052 + 0.006 * i
        sheet(lambda u, v, z=z, y=y, h=h: ((u - 0.5) * 0.375, y + 0.026 * sin(pi * u), z + (v - 0.5) * h * (0.72 + 0.34 * sin(pi * u))), 12, 3, 0.011, OAK, 40)


def chair_broken():
    with group((0.02, 0.10, 0.255), (radians(88), radians(12), radians(24))):
        with group((0, 0.0, -0.25)):
            chair(True)
    with group((0.24, -0.27, 0.018), (radians(90), 0, radians(65))):
        turn([(0, 0), (0.013, 0), (0.018, 0.08), (0.019, 0.24), (0.006, 0.29), (0, 0.29)], OAK, segs=10)
    rng = random.Random(4)
    for _ in range(7):
        box((rng.uniform(0.03, 0.08), 0.010, 0.006), (rng.uniform(-0.25, 0.3), rng.uniform(-0.3, -0.05), 0.005), OAK, 0.001, (0, 0, rng.uniform(0, 3)))


def coffee_table():
    """Taula de centre: tauler arrodonit, potes de fus i revister de barrots."""
    box((1.02, 0.55, 0.024), (0, 0, 0.456), WAL, 0.011, segs=3)
    for s in (-1, 1):
        for t in (-1, 1):
            leg(s * 0.42, t * 0.20, 0.445, 0.021, 0.011, (s * 0.055, t * 0.045))
        box((0.84, 0.016, 0.05), (0, s * 0.19, 0.42), WAL, 0.003)
        pipe([(s * 0.43, -0.215, 0.20), (s * 0.43, 0.215, 0.20)], 0.007, BRASS, 0, 8, 1)
    for i in range(7):
        pipe([(-0.43, -0.18 + 0.06 * i, 0.206), (0.43, -0.18 + 0.06 * i, 0.206)], 0.0055, BRASS, 0, 6, 1)
    for i, (m, a) in enumerate((("MAT_FnPaper", 0.1), ("MAT_FnBookTan", -0.12), ("MAT_FnPaper", 0.25))):
        box((0.29, 0.21, 0.006), (-0.14, 0.02, 0.217 + 0.0065 * i), m, 0.001, (0, 0, a))
    turn([(0, 0.006), (0.030, 0.004), (0.055, 0.010), (0.062, 0.028), (0.057, 0.028), (0.045, 0.014), (0, 0.012)], "MAT_FnGlassAmber", (0.28, 0.06, 0.466), segs=20)
    stains(-0.4, 0.4, -0.2, 0.2, 0.4685, 9, 3)


# --- Mobles de fusta -------------------------------------------------------------

def carcass(w, d, z0, z1, mat, t=0.020, back=True, cy=0.0):
    """Caixa oberta pel davant."""
    h = z1 - z0
    for s in (-1, 1):
        box((t, d, h), (s * (w - t) / 2, cy, z0 + h / 2), mat, 0.003)
    for z in (z0 + t / 2, z1 - t / 2):
        box((w - 2 * t + 0.002, d - 0.002, t), (0, cy, z), mat, 0.002)
    if back:
        box((w - 2 * t + 0.002, 0.008, h - 0.004), (0, cy + d / 2 - 0.006, z0 + h / 2), mat, 0.0)


def sideboard():
    """Aparador dels seixanta: portes de xapa, calaixos i potes de fus."""
    carcass(1.72, 0.44, 0.165, 0.770, WAL, 0.024)
    box((1.67, 0.012, 0.555), (0, -0.196, 0.468), "MAT_FnShadow", 0.0)
    for s in (-1, 1):
        for t in (-1, 1):
            leg(s * 0.70, t * 0.14, 0.17, 0.024, 0.012, (s * 0.05, t * 0.035))
        box((0.545, 0.020, 0.546), (s * 0.5585, -0.213, 0.4675), OAK, 0.003)
        # Tirador rodó encastat
        turn([(0, 0.0), (0.030, 0.0), (0.034, 0.005), (0.038, 0.004), (0.038, -0.004), (0, -0.004)], BRASS, (s * 0.335, -0.2242, 0.50), (pi / 2, 0, 0), 24)
    for i in range(4):
        z = 0.264 + i * 0.1365
        box((0.558, 0.020, 0.131), (0, -0.213, z), WAL, 0.003)
        box((0.16, 0.012, 0.012), (0, -0.226, z + 0.042), BRASS, 0.004)
    stains(-0.7, 0.7, -0.15, 0.15, 0.7705, 12, 2)


def wardrobe():
    """Armari de lluna: cornisa, porta amb mirall i porta de plafons."""
    box((1.22, 0.60, 0.075), (0, 0, 0.0755), WAL, 0.008)
    for s in (-1, 1):
        for t in (-1, 1):
            turn([(0, 0), (0.030, 0), (0.040, 0.015), (0.038, 0.034), (0.026, 0.044), (0, 0.044)], WAL, (s * 0.55, t * 0.24, 0), segs=16)
    carcass(1.17, 0.565, 0.112, 1.895, WAL, 0.022, cy=0.006)
    box((1.12, 0.010, 1.74), (0, -0.243, 1.0), "MAT_FnShadow", 0.0)
    for z, w, d, h in ((1.905, 1.20, 0.592, 0.020), (1.930, 1.235, 0.610, 0.030), (1.957, 1.28, 0.630, 0.024)):
        box((w, d, h), (0, 0, z), WAL, 0.008, segs=3)
    for s in (-1, 1):
        x, y = s * 0.283, -0.268
        for q in (-1, 1):
            box((0.075, 0.026, 1.735), (x + q * 0.243, y, 1.002), WAL, 0.004)
        for z, h in ((0.182, 0.095), (0.80, 0.075), (1.822, 0.095)):
            if s > 0 and h < 0.09:
                continue
            box((0.413, 0.0255, h), (x, y, z), WAL, 0.004)
        if s > 0:
            box((0.420, 0.008, 1.56), (x, y + 0.004, 1.002), "MAT_FnMirror", 0.0)
            for q in (-1, 1):
                box((0.010, 0.012, 1.55), (x + q * 0.203, y - 0.008, 1.002), BRASS, 0.003)
                box((0.41, 0.012, 0.010), (x, y - 0.008, 1.002 + q * 0.77), BRASS, 0.003)
        else:
            for z, h in ((0.50, 0.54), (1.306, 0.94)):
                box((0.42, 0.010, h + 0.01), (x, y + 0.004, z), OAK, 0.0)
                box((0.335, 0.020, h - 0.075), (x, y + 0.000, z), OAK, 0.009, segs=3)
        for z in (0.30, 1.0, 1.70):
            cyl(0.006, 0.075, (s * 0.567, y - 0.013, z), BRASS, segs=8)
    turn([(0, 0), (0.013, 0), (0.015, 0.002), (0, 0.003)], BRASS, (0.040, -0.281, 1.03), (pi / 2, 0, 0), 14)
    pipe([(0.040, -0.280, 1.03), (0.040, -0.312, 1.03), (0.040, -0.316, 1.018), (0.040, -0.312, 1.006)], 0.003, BRASS, 0.006, 6, 2)


def bed():
    """Llit de ferro amb boles de llautó, matalàs i manta arrugada."""
    for y, h, bars in ((0.955, 0.93, 7), (-0.955, 0.66, 7)):
        pipe([(-0.465, y, 0.0), (-0.465, y, h - 0.03), (0.465, y, h - 0.03), (0.465, y, 0.0)], 0.0145, BLACK, 0.13, 12, 6)
        for z in (0.33, h - 0.16):
            pipe([(-0.465, y, z), (0.465, y, z)], 0.010, BLACK, 0, 8, 1)
        for i in range(bars):
            x = -0.36 + 0.72 * i / (bars - 1)
            pipe([(x, y, 0.33), (x, y, h - 0.16)], 0.0055, BLACK, 0, 6, 1)
            ball(0.012, (x, y, (0.33 + h - 0.16) / 2), BRASS, segs=10)
        for s in (-1, 1):
            turn([(0.016, 0), (0.021, 0.006), (0.021, 0.020), (0.016, 0.026)], BRASS, (s * 0.465, y, h - 0.17), segs=14)
            ring(0.075, 0.0045, (s * 0.20, y, h - 0.105), BLACK, (pi / 2, 0, 0), 20, 6)
    for s in (-1, 1):
        box((0.030, 1.90, 0.045), (s * 0.455, 0, 0.30), BLACK, 0.004)
    for i in range(9):
        box((0.90, 0.028, 0.006), (0, -0.84 + 0.21 * i, 0.298), "MAT_FnIron", 0.001)
    cushion((0.91, 1.86, 0.16), (0, 0, 0.395), "MAT_FnTicking", 0.10, r=0.045, wrinkle=0.007, n=12, piping="MAT_FnSheet", sag=0.012)
    cushion((0.62, 0.38, 0.13), (0.02, 0.71, 0.525), "MAT_FnSheet", 0.7, (0.10, 0, 0.05), 0.062, 0.013, 14, seed=3)

    def cover(u, v, top=0.0, y0=0.42, y1=-0.93):
        """Manta: plana a sobre i caient en plecs pels costats."""
        s = (u - 0.5) * 2
        y = y0 + (y1 - y0) * v
        edge = 0.80
        n = noise.noise(Vector((s * 2.6, y * 3.1, 4.0 + top)))
        if abs(s) < edge:
            x = s / edge * 0.462
            z = 0.487 + 0.014 * n + 0.010 * (1 - (s / edge) ** 2) + 0.012 * max(0.0, noise.noise(Vector((s * 5 + y * 4, y * 2, 9))))
        else:
            k = (abs(s) - edge) / (1 - edge)
            fold = sin(y * 21 + n * 3) * 0.013 * k
            x = (1 if s > 0 else -1) * (0.466 + 0.018 * sin(min(1, k * 3) * pi / 2) + fold)
            z = 0.480 - 0.235 * k + 0.018 * n
        return x, y, z + top
    sheet(lambda u, v: cover(u, v), 26, 26, 0.010, "MAT_FnBlanket")
    sheet(lambda u, v: cover(u, v, 0.012, 0.52, 0.34), 26, 5, 0.007, "MAT_FnSheet")


def nightstand():
    """Tauleta: calaix, prestatge i potes de fus."""
    box((0.46, 0.40, 0.020), (0, 0, 0.540), WAL, 0.008, segs=3)
    carcass(0.42, 0.36, 0.335, 0.532, WAL, 0.016)
    box((0.386, 0.018, 0.160), (0, -0.176, 0.433), OAK, 0.004)
    knob(0, -0.186, 0.435, 0.015, BRASS)
    for s in (-1, 1):
        for t in (-1, 1):
            leg(s * 0.175, t * 0.14, 0.34, 0.018, 0.010, (s * 0.030, t * 0.030))
    box((0.35, 0.29, 0.012), (0, 0, 0.17), WAL, 0.004)
    with group((-0.05, 0.02, 0.177), (0, 0, 0.3)):
        box((0.16, 0.22, 0.030), (0, 0, 0.015), "MAT_FnBookRed", 0.002)
        box((0.15, 0.21, 0.022), (0, 0, 0.043), "MAT_FnBookTan", 0.002, (0, 0, 0.25))


def shelf():
    """Llibreria de fusta amb llibres, capses i objectes."""
    w, d, h = 1.20, 0.30, 2.06
    for s in (-1, 1):
        box((0.024, d, h), (s * (w / 2 - 0.012), 0, h / 2), WAL, 0.004)
    box((w - 0.05, 0.007, h - 0.10), (0, d / 2 - 0.006, h / 2 + 0.03), OAK, 0.0)
    box((w - 0.05, 0.018, 0.08), (0, -d / 2 + 0.02, 0.04), WAL, 0.002)
    box((w + 0.01, d + 0.015, 0.024), (0, 0, h + 0.01), WAL, 0.006)
    levels = (0.085, 0.47, 0.84, 1.19, 1.53, 1.83)
    for z in levels:
        box((w - 0.05, d - 0.016, 0.020), (0, -0.002, z), WAL, 0.003)
    books(-0.55, 0.10, -0.03, 0.095, 0.19, 1)
    box((0.30, 0.20, 0.17), (0.36, -0.01, 0.182), "MAT_FnCard", 0.006)
    books(-0.40, 0.55, -0.03, 0.48, 0.19, 2)
    books(-0.55, 0.02, -0.03, 0.85, 0.18, 3)
    turn([(0, 0), (0.05, 0), (0.075, 0.05), (0.070, 0.11), (0.035, 0.16), (0.045, 0.19), (0.038, 0.19), (0.030, 0.17), (0, 0.15)], "MAT_FnTerracotta", (0.34, -0.02, 0.85), segs=20, smooth=2)
    books(0.02, 0.55, -0.03, 1.20, 0.18, 4)
    for i, m in enumerate(("MAT_FnBookBlue", "MAT_FnBookTan", "MAT_FnBookGreen")):
        box((0.24 - 0.015 * i, 0.17, 0.030), (-0.30 + 0.01 * i, -0.03, 1.216 + 0.0315 * i), m, 0.003, (0, 0, 0.12 * (i - 1)))
    books(-0.52, 0.0, -0.03, 1.54, 0.17, 6)
    # Marc de fotos
    with group((0.30, -0.03, 1.54), (-0.18, 0, 0.12)):
        box((0.17, 0.014, 0.22), (0, 0, 0.112), BRASS, 0.004)
        box((0.135, 0.004, 0.185), (0, -0.0075, 0.112), "MAT_FnPaper", 0.0)


def wall_shelf():
    """Lleixa de paret amb esquadres de ferro."""
    box((0.90, 0.24, 0.024), (0, -0.128, 0.0), PINE, 0.004)
    for s in (-1, 1):
        x = s * 0.33
        box((0.026, 0.006, 0.20), (x, -0.004, -0.112), "MAT_FnIron", 0.001)
        box((0.026, 0.20, 0.006), (x, -0.105, -0.0155), "MAT_FnIron", 0.001)
        pipe([(x, -0.010, -0.19), (x, -0.075, -0.13), (x, -0.185, -0.022)], 0.006, "MAT_FnIron", 0.06, 8)
    books(-0.42, -0.14, -0.13, 0.012, 0.16, 11)
    turn([(0, 0), (0.040, 0), (0.062, 0.05), (0.052, 0.12), (0.024, 0.155), (0.032, 0.19), (0.026, 0.19), (0, 0.15)], "MAT_FnPorcelain", (0.26, -0.13, 0.012), segs=22, smooth=2)
    bottle(0.10, -0.12, 0.012, 0.030, 0.21, "MAT_FnGlassAmber")


# --- Seients entapissats ---------------------------------------------------------

def seat(width, places, worn=False):
    """Sofà o butaca: estructura entapissada, coixins amb ribet i braços rodons."""
    fab, d = "MAT_FnVelvet", 0.80
    inner = width - 2 * 0.17
    for s in (-1, 1):
        for y in (-0.30, 0.30):
            leg(s * (width / 2 - 0.12), y, 0.15, 0.024, 0.014, (s * 0.02, 0.02 if y > 0 else -0.02))
        x = s * (width / 2 - 0.085)
        cushion((0.165, 0.76, 0.34), (x, -0.005, 0.300), fab, 0.04, r=0.05, wrinkle=0.004, n=6, seed=s + 3)
        cushion((0.190, 0.79, 0.155), (x, -0.012, 0.535), fab, 0.10, r=0.075, wrinkle=0.004, n=8, piping=fab, seed=s + 5)
        box((0.055, 0.30, 0.018), (x, -0.20, 0.615), WAL, 0.008, segs=3)
    cushion((inner + 0.03, 0.74, 0.17), (0, 0.0, 0.235), fab, 0.02, r=0.03, wrinkle=0.004, n=10)
    cushion((inner + 0.05, 0.20, 0.60), (0, 0.300, 0.53), fab, 0.0, (-0.14, 0, 0), 0.06, 0.004, 10)
    w = inner / places
    for i in range(places):
        x = -inner / 2 + w * (i + 0.5)
        dip = 0.030 if worn and i == 0 else 0.008
        cushion((w - 0.006, 0.60, 0.155), (x, -0.095, 0.385), fab, 0.22, (0.02, 0, 0), 0.05, 0.006, 8, piping=fab, seed=i, sag=dip)
        with group((x, 0.170, 0.640), (pi / 2 - 0.20, 0, 0.02 * (i - 1))):
            cushion((w - 0.012, 0.44, 0.165), (0, 0, 0), fab, 0.35, r=0.06, wrinkle=0.007, n=8, piping=fab, seed=i + 7)
            for q in (-1, 1):
                ball(0.011, (q * w * 0.2, 0.03, 0.096), fab, (1, 1, 0.5), 10)


def sofa():
    seat(2.04, 3)
    with group((-0.62, -0.02, 0.62), (1.15, 0.1, 0.25)):
        cushion((0.38, 0.38, 0.13), (0, 0, 0), "MAT_FnCrochet", 0.7, r=0.06, wrinkle=0.006, n=12, seed=2)
    with group((0.64, -0.03, 0.62), (1.10, -0.15, -0.2)):
        cushion((0.36, 0.36, 0.13), (0, 0, 0), "MAT_FnMustard", 0.7, r=0.06, wrinkle=0.006, n=12, seed=6)


def sofa_worn():
    seat(2.04, 3, True)

    def throw(u, v):
        """Manta de ganxet que cau del respatller al seient."""
        x = 0.36 + 0.52 * u + 0.03 * sin(v * 5)
        path = ((0.36, 0.60), (0.345, 0.85), (0.215, 0.915), (0.035, 0.835), (-0.040, 0.585), (-0.16, 0.502), (-0.36, 0.490), (-0.432, 0.42), (-0.440, 0.27))
        t = v * (len(path) - 1)
        i = min(int(t), len(path) - 2)
        f = t - i
        y = path[i][0] * (1 - f) + path[i + 1][0] * f
        z = path[i][1] * (1 - f) + path[i + 1][1] * f
        n = noise.noise(Vector((u * 5, v * 7, 2)))
        return x, y - 0.012 * abs(sin(u * 16 + v)) * (1 if v > 0.75 else 0.4), z + 0.014 * n + 0.012
    sheet(throw, 18, 24, 0.009, "MAT_FnCrochet")
    # Pedaç cosit i escuma que surt
    box((0.17, 0.13, 0.003), (-0.58, -0.20, 0.470), "MAT_FnCheck", 0.001, (0.02, 0, 0.2))
    cushion((0.12, 0.05, 0.04), (-0.94, -0.395, 0.55), "MAT_FnFoam", 0.4, r=0.02, wrinkle=0.012, n=7)


def armchair():
    seat(0.92, 1)


def table_lamp():
    """Llum de ceràmica amb pantalla de tela plisada."""
    turn([(0, 0), (0.070, 0), (0.074, 0.010), (0.060, 0.022), (0.052, 0.035), (0.082, 0.10), (0.078, 0.16), (0.040, 0.225), (0.022, 0.245), (0.024, 0.262), (0.014, 0.275), (0.012, 0.37), (0, 0.37)],
         "MAT_FnGlaze", segs=28, smooth=3)
    turn([(0.018, 0.268), (0.019, 0.30), (0.011, 0.31), (0.011, 0.38)], BRASS, segs=14)
    n = 84
    rings = []
    for z, r in ((0.355, 0.158), (0.365, 0.156), (0.625, 0.106), (0.635, 0.107), (0.635, 0.103), (0.362, 0.152), (0.355, 0.152)):
        rings.append([(cos(tau * i / n) * (r + (0.0028 if i % 2 else -0.0010)), sin(tau * i / n) * (r + (0.0028 if i % 2 else -0.0010)), z) for i in range(n)])
    bm = bmesh.new()
    rows = [[bm.verts.new(q) for q in r] for r in rings]
    for a, b in zip(rows, rows[1:] + rows[:1]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    obj = new_object(bm, "Pantalla", "MAT_FnLampShade")
    L._shade(obj, 25.0)
    add(obj)
    for r, z in ((0.159, 0.3592), (0.108, 0.6315)):
        ring(r, 0.0032, (0, 0, z), BRASS, a=40, b=6)
    ball(0.030, (0, 0, 0.44), "MAT_Glow", (1, 1, 1.25), 14)
    pipe([(0, 0.07, 0.010), (0.03, 0.12, 0.004), (0.09, 0.14, 0.004)], 0.003, "MAT_FnBakelite", 0.03, 6)


ASSETS = {"CB_DiningTable": table, "CB_DiningTableWorn": table_worn, "CB_Chair": chair, "CB_ChairBroken": chair_broken,
          "CB_CoffeeTable": coffee_table, "CB_Sideboard": sideboard, "CB_Wardrobe": wardrobe, "CB_Bed": bed,
          "CB_Nightstand": nightstand, "CB_Shelf": shelf, "CB_WallShelf": wall_shelf, "CB_Sofa": sofa,
          "CB_SofaWorn": sofa_worn, "CB_Armchair": armchair, "CB_TableLamp": table_lamp}
