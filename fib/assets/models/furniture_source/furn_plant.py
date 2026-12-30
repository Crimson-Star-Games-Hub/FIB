"""Fàbriques bessones: mecànica compartida, oficina, vestidor, moll i llums (`factories_brutalist/FB_*`)."""
import random
from math import cos, pi, radians, sin, tau

import furn_lib as F
import mansion_builder_lib as L
import pilot_deco_kit as DK
from furn_lib import add, ball, bar, bottle, box, carton, cushion, cyl, group, label, loft, pipe, pull, ring, sheet, turn
from furn_storage import crate_body, locker
from furn_town import papers, phone

GRN, BLU, CRM, GRY, RED, YEL = "MAT_FnMachineGreen", "MAT_FnEnamelBlue", "MAT_FnEnamel", "MAT_FnGrey", "MAT_FnPaintRed", "MAT_FnYellow"
IRON, STL, ZNC, RST, RUB, BRS, BLK = "MAT_FnIron", "MAT_FnSteel", "MAT_FnZinc", "MAT_FnRust", "MAT_FnRubber", "MAT_FnBrass", "MAT_FnBlack"
OAK, PINE, CARD, PAPER = "MAT_FnOak", "MAT_FnPine", "MAT_FnCard", "MAT_FnPaper"
X90, Y90 = (pi / 2, 0, 0), (0, pi / 2, 0)


# --- Mecànica -----------------------------------------------------------------

def rods(items, mat):
    """Barres rectes en una sola malla: [(a, b, gruix)]."""
    DK.rods(F.P, items, mat)


def wheel(r, w, loc, rot=Y90, mat=GRN, spokes=6, rim=0.16):
    """Volant o politja: llanda, boteró i braços."""
    with group(loc, rot):
        t = r * rim
        turn([(r - t, -w / 2), (r - 0.004, -w / 2), (r, -w / 2 + 0.004), (r, w / 2 - 0.004), (r - 0.004, w / 2), (r - t, w / 2), (r - t, -w / 2)], mat, segs=36)
        turn([(0, -w * 0.62), (r * 0.20, -w * 0.62), (r * 0.20, w * 0.62), (0, w * 0.62)], mat, segs=18)
        cyl(r * 0.075, w * 1.6, (0, 0, 0), STL, segs=12)
        for i in range(spokes):
            a = tau * i / spokes
            bar((r * 0.16 * cos(a), r * 0.16 * sin(a), 0), ((r - t * 0.7) * cos(a), (r - t * 0.7) * sin(a), 0), w * 0.34, r * 0.11, mat, 0.004)


def belt(a, ra, b, rb, w, axis="x", mat=RUB):
    """Corretja plana entre dues politges d'eix horitzontal."""
    from math import acos, atan2
    if axis == "x":
        (x, p0, q0), (_, p1, q1) = a, b
    else:
        (p0, x, q0), (p1, _, q1) = a, b
    d = ((p1 - p0) ** 2 + (q1 - q0) ** 2) ** 0.5
    t, k = atan2(q1 - q0, p1 - p0), acos((ra - rb) / d)
    pts = [(p0, q0, ra, t + k + (tau - 2 * k) * i / 14) for i in range(15)] + [(p1, q1, rb, t - k + 2 * k * i / 14) for i in range(15)]
    rings = []
    for p, q, r, g in pts:
        ro = [(p + (r + e) * cos(g), q + (r + e) * sin(g)) for e in (0.001, 0.008)]
        four = [(x - w / 2, ro[0]), (x + w / 2, ro[0]), (x + w / 2, ro[1]), (x - w / 2, ro[1])]
        rings.append([(s, u, v) if axis == "x" else (u, s, v) for s, (u, v) in four])
    o = loft(rings + [rings[0]], "Corretja", mat)
    L._shade(o, 40.0)
    add(o)


def handwheel(r, loc, rot=X90, mat=RED):
    with group(loc, rot):
        ring(r, r * 0.10, (0, 0, 0), mat, a=24, b=6)
        cyl(r * 0.2, r * 0.36, (0, 0, 0), mat, segs=12)
        for i in range(4):
            a = tau * i / 4 + 0.4
            bar((0, 0, 0), (r * cos(a), r * sin(a), 0), r * 0.13, r * 0.09, mat, 0.0)


def motor(loc, r=0.13, l=0.34, mat=GRY, rot=(0, 0, 0)):
    """Motor elèctric d'aletes sobre potes, amb l'eix cap a +X."""
    with group(loc, rot):
        with group((0, 0, r + 0.02), Y90):
            prof = [(0, -l / 2), (r * 0.80, -l / 2), (r * 0.92, -l / 2 + 0.02), (r * 0.92, -l / 2 + 0.05)]
            n = max(5, int(l / 0.032))
            for i in range(n):
                z = -l / 2 + 0.055 + (l - 0.11) * i / n
                prof += [(r * 0.90, z), (r, z + 0.004), (r, z + 0.013), (r * 0.90, z + 0.017)]
            prof += [(r * 0.92, l / 2 - 0.05), (r * 0.92, l / 2 - 0.02), (r * 0.80, l / 2), (0, l / 2)]
            turn(prof, mat, segs=26, angle=32.0)
            cyl(0.016, 0.09, (0, 0, l / 2 + 0.04), STL, segs=12)
        box((l * 0.7, r * 1.9, 0.022), (0, 0, 0.011), mat, 0.004)
        for s in (-1, 1):
            box((l * 0.5, 0.028, r * 0.6), (0, s * r * 0.62, r * 0.32), mat, 0.004)
        box((l * 0.36, 0.09, 0.07), (0, -r * 0.62, r * 1.78), mat, 0.008, (0.65, 0, 0))


def gauge(x, y, z, r=0.05):
    """Manòmetre amb l'esfera cap a -Y."""
    with group((x, y, z), X90):
        turn([(0, -0.02), (r * 0.9, -0.02), (r, -0.012), (r, 0.010), (r * 0.88, 0.016), (r * 0.86, 0.006), (0, 0.006)], BRS, segs=24)
        cyl(r * 0.84, 0.004, (0, 0, 0.0085), PAPER, segs=24)
        box((r * 0.07, r * 0.75, 0.003), (r * 0.16, r * 0.16, 0.0125), "MAT_FnInk", 0.0, (0, 0, -0.8))
        ring(r * 0.66, r * 0.02, (0, 0, 0.0108), "MAT_FnInk", a=20, b=4)


def bolts(items, r=0.013, axis="y", mat=STL):
    """Caps de cargol hexagonals: `axis` diu cap on miren (y = davant)."""
    rot = {"y": X90, "x": Y90, "z": (0, 0, 0)}[axis]
    for q in items:
        cyl(r, r * 1.1, q, mat, rot, 6)


def channel(a, b, h, w, mat, side=1):
    """Perfil en U horitzontal al llarg de X, obert cap a `side` (Y)."""
    (x0, y, z), (x1, _, _) = a, b
    t = 0.010
    box((x1 - x0, t, h), ((x0 + x1) / 2, y, z), mat, 0.0)
    for s in (-1, 1):
        box((x1 - x0, w, t), ((x0 + x1) / 2, y + side * w / 2, z + s * (h - t) / 2), mat, 0.0015, segs=1)


def post(x, y, z1, w, mat, foot=0.12):
    box((w, w, z1 - 0.012), (x, y, (z1 + 0.012) / 2), mat, 0.005)
    box((foot, foot, 0.014), (x, y, 0.007), mat, 0.003)
    bolts([(x + s * foot * 0.34, y + s * foot * 0.34, 0.018) for s in (-1, 1)], 0.009, "z")


CAN_LABELS = (RED, BLU, "MAT_FnMustardPlastic", BLU, RED)


def can(x, y, z, r=0.050, h=0.115, k=0, open_=False, lite=False):
    """Llauna de conserva amb el faixí de paper."""
    if lite:
        cyl(r, h, (x, y, z + h / 2), ZNC, segs=9)
        cyl(r * 1.03, h * 0.72, (x, y, z + h * 0.5), CAN_LABELS[k % 5], segs=9)
        return
    top = [(r * 0.95, h), (r * 0.91, h - 0.004), (r * 0.90, 0.006), (0, 0.006)] if open_ else [(r * 0.95, h), (r * 0.90, h - 0.005), (0, h - 0.005)]
    turn([(0, 0), (r * 0.97, 0), (r, 0.003), (r * 0.97, 0.007), (r * 0.965, h - 0.007), (r, h - 0.003)] + top, ZNC, (x, y, z), segs=14, angle=30.0)
    if k is not None:
        cyl(r * 1.0, h * 0.72, (x, y, z + h * 0.5), CAN_LABELS[k % 5], segs=14)
        cyl(r * 1.026, h * 0.16, (x, y, z + h * 0.56), "MAT_FnPaperOld", segs=14)


def can_lying(x, y, a, k=0, r=0.050, h=0.115):
    with group((x, y, r), (pi / 2, 0, a)):
        can(0, 0, -h / 2, r, h, k)


# --- Oficina i vestidor -------------------------------------------------------

def typewriter(x, y, z, a=0.0):
    with group((x, y, z), (0, 0, a)):
        o = loft([[(sx * w, y0 if sy < 0 else 0.15, h) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for w, y0, h in ((0.165, -0.17, 0.0), (0.165, -0.17, 0.03), (0.150, -0.02, 0.10), (0.145, 0.02, 0.135))], "Maquina", BLK)
        L._shade(o, 30.0)
        add(o)
        for j in range(4):
            for i in range(10):
                cyl(0.0075, 0.012, (-0.126 + 0.0265 * i + 0.006 * j, -0.150 + 0.030 * j, 0.046 + 0.014 * j), PAPER, (0.45, 0, 0), 8)
        cyl(0.021, 0.36, (0, 0.085, 0.158), RUB, Y90, 18)
        for s in (-1, 1):
            cyl(0.026, 0.022, (s * 0.195, 0.085, 0.158), BLK, Y90, 16)
        box((0.33, 0.020, 0.018), (0, 0.055, 0.143), STL, 0.003)
        sheet(lambda u, v: ((u - 0.5) * 0.21, 0.068 + 0.03 * v + 0.02 * v * v, 0.165 + 0.17 * v), 2, 5, 0.001, PAPER)


def office_desk():
    """Escriptori d'acer amb linòleum, dos blocs de calaixos i màquina d'escriure."""
    top = 0.765
    box((2.14, 0.92, 0.030), (0, 0, top - 0.015), GRY, 0.008)
    box((2.08, 0.86, 0.004), (0, 0, top + 0.0005), "MAT_FnLeatherGreen", 0.0)
    for s in (-1, 1):
        x = s * 0.80
        box((0.44, 0.80, 0.60), (x, 0.02, 0.43), GRY, 0.006)
        for z in (0.0,):
            for q in (-1, 1):
                box((0.05, 0.05, 0.13), (x + q * 0.18, -0.33, 0.065), BLK, 0.004)
                box((0.05, 0.05, 0.13), (x + q * 0.18, 0.36, 0.065), BLK, 0.004)
        rows = ((0.635, 0.15), (0.475, 0.15), (0.265, 0.25)) if s > 0 else ((0.60, 0.22), (0.305, 0.33))
        for z, h in rows:
            out = 0.09 if s > 0 and z < 0.5 and h < 0.2 else 0.0
            box((0.41, 0.018 + out, h), (x, -0.388 - out / 2, z), GRY, 0.004)
            pull(x, -0.396 - out, z + h * 0.2, 0.11, STL, out=0.024)
            label(x, -0.397 - out, z - h * 0.12, 0.05, 0.022)
    box((1.18, 0.018, 0.42), (0, 0.38, 0.53), GRY, 0.004)
    typewriter(-0.02, -0.05, top + 0.003, 0.08)
    phone(0.76, 0.14, top + 0.003, -0.3)
    papers(0.45, -0.18, top + 0.003, 7, 3)
    for i, m in enumerate(("MAT_FnBookGreen", "MAT_FnBookTan", "MAT_FnBookRed")):
        box((0.24, 0.33, 0.036), (-0.72, 0.06 + 0.01 * i, top + 0.021 + 0.037 * i), m, 0.004, (0, 0, 0.09 * i - 0.05))
        box((0.232, 0.322, 0.026), (-0.716, 0.058 + 0.01 * i, top + 0.021 + 0.037 * i), PAPER, 0.0, (0, 0, 0.09 * i - 0.05))
    # Flexo
    with group((-0.62, 0.32, top + 0.002)):
        turn([(0, 0), (0.085, 0), (0.085, 0.012), (0.05, 0.026), (0.012, 0.032), (0, 0.032)], BLK, segs=24)
        pipe([(0, 0, 0.02), (-0.02, 0.05, 0.27), (0.10, -0.10, 0.48)], 0.0075, STL, 0.02, 8)
        with group((0.10, -0.10, 0.47), (0.55, 0.25, 0)):
            turn([(0.015, 0.05), (0.034, 0.045), (0.050, 0.0), (0.092, -0.085), (0.088, -0.086), (0.046, -0.004), (0.026, 0.036), (0, 0.036)], GRN, segs=24)
            ball(0.026, (0, 0, -0.04), "MAT_FnBulb", segs=12)
    turn([(0, 0), (0.038, 0), (0.040, 0.085), (0.036, 0.086), (0.034, 0.010), (0, 0.010)], BRS, (0.52, 0.30, top + 0.003), segs=18)
    for i in range(4):
        with group((0.52, 0.30, top + 0.012), (0.18 * cos(i * 1.7), 0.18 * sin(i * 1.7), 0)):
            cyl(0.004, 0.16, (0, 0, 0.08), (YEL, RED, BLK, OAK)[i], segs=6)


def locker_row():
    """Quatre taquilles dobles amb sabater i prestatge; una porta mal tancada."""
    for i in range(4):
        with group((-1.38 + 0.92 * i, 0, 0.21)):
            locker()
    for x in (-1.80, -0.92, 0.0, 0.92, 1.80):
        for y in (-0.20, 0.20):
            box((0.05, 0.05, 0.204), (x, y, 0.107), IRON, 0.004)
    box((3.80, 0.46, 0.022), (0, 0, 0.200), GRY, 0.004)
    carton((0.40, 0.32, 0.135), (-1.32, 0.02, 2.099), 0.12, seed=3)
    box((0.30, 0.20, 0.11), (0.62, 0.02, 2.154), "MAT_FnLeather", 0.02, (0, 0, -0.2))
    pipe([(0.54, -0.05, 2.20), (0.56, -0.05, 2.235), (0.68, -0.07, 2.235), (0.70, -0.07, 2.20)], 0.007, "MAT_FnLeather", 0.02, 6)
    for x in (-0.45, 1.30):
        boot(x, -0.02, 0.212)
        boot(x + 0.13, -0.01, 0.212)
    box((3.84, 0.60, 0.014), (0, 0, 0.007), GRY, 0.003)


def boot(x, y, z, a=0.0):
    with group((x, y, z), (0, 0, a)):
        rings = []
        for h, l, w, c in ((0.0, 0.135, 0.046, 0.0), (0.030, 0.138, 0.047, 0.0), (0.065, 0.120, 0.044, 0.012), (0.095, 0.075, 0.042, 0.050), (0.18, 0.055, 0.046, 0.062), (0.23, 0.058, 0.050, 0.062)):
            rings.append([(w * cos(tau * i / 14), c - l * sin(tau * i / 14), h) for i in range(14)])
        o = loft(rings, "Bota", "MAT_FnLeather")
        L._shade(o, 60.0)
        add(o)


def changing_bench():
    for i in range(3):
        box((2.50, 0.135, 0.036), (0, -0.15 + 0.15 * i, 0.462), OAK, 0.008)
    for x in (-1.05, 0.0, 1.05):
        for s in (-1, 1):
            bar((x, s * 0.10, 0.435), (x, s * 0.22, 0.01), 0.045, 0.010, BLK, 0.0015)
            box((0.09, 0.08, 0.010), (x, s * 0.22, 0.005), BLK, 0.002)
        box((0.045, 0.44, 0.010), (x, 0, 0.438), BLK, 0.0015)
        box((0.04, 0.33, 0.010), (x, 0, 0.19), BLK, 0.0)
        for i in range(3):
            cyl(0.009, 0.004, (x, -0.15 + 0.15 * i, 0.481), STL, segs=10)
    sheet(lambda u, v: (0.55 + 0.5 * u + 0.02 * sin(v * 9), -0.28 + 0.36 * v, 0.486 + 0.012 * sin(u * 11 + v * 4) ** 2 - (0.17 * max(0, 0.2 - v) / 0.2 if v < 0.2 else 0)), 12, 12, 0.006, "MAT_FnCheck")
    boot(-0.72, 0.03, 0.001, 0.3)
    boot(-0.56, 0.08, 0.001, -0.1)


def overall(x, y, z, mat, w=0.46, h=1.05, seed=0):
    """Granota penjada pel coll: plecs i cames que se separen."""
    def fn(u, v):
        s = (u - 0.5) * 2
        half = w / 2 * (0.28 + 0.72 * min(1, v / 0.10)) * (1 - 0.18 * max(0, 0.35 - abs(v - 0.42)) / 0.35)
        split = 0.05 * max(0.0, v - 0.55) / 0.45 * (1 if s > 0 else -1)
        xx = s * half + split
        return x + xx, y - 0.035 - 0.035 * cos(s * 1.5) - 0.018 * sin(s * 7 + seed) * min(1, v * 3) + 0.006 * sin(v * 17 + seed), z - h * v - 0.03 * abs(s) * (1 if v < 0.3 else 0)
    sheet(fn, 18, 16, 0.008, mat, 75.0)
    for s in (-1, 1):
        o = loft([[(x + s * (w * 0.46 + 0.055 * t) + 0.045 * cos(tau * i / 10), y - 0.045 + 0.030 * sin(tau * i / 10), z - 0.10 - 0.52 * t) for i in range(10)] for t in (0, 0.3, 0.7, 1.0)], "Maniga", mat)
        L._shade(o, 70.0)
        add(o)


def peg_rail():
    box((2.20, 0.030, 0.13), (0, -0.015, 0.195), OAK, 0.006)
    for i in range(7):
        x = -0.96 + 0.32 * i
        pipe([(x, -0.028, 0.20), (x, -0.105, 0.205), (x, -0.120, 0.245)], 0.007, IRON, 0.02, 8)
        pipe([(x, -0.028, 0.165), (x, -0.075, 0.150), (x, -0.088, 0.175)], 0.006, IRON, 0.015, 8)
        cyl(0.020, 0.006, (x, -0.031, 0.185), IRON, X90, 12)
    overall(-0.64, -0.045, 0.21, "MAT_FnBookBlue", seed=1)
    overall(0.64, -0.045, 0.21, "MAT_FnBlanket", 0.44, 1.08, 4)
    # Casc i gorra
    turn([(0.105, 0.0), (0.108, 0.02), (0.092, 0.07), (0.05, 0.105), (0, 0.115), (0, 0.108), (0.09, 0.03), (0.100, 0.0)], YEL, (0.0, -0.105, 0.17), (0.55, 0, 0), 24)
    box((0.02, 0.18, 0.012), (0, -0.16, 0.235), YEL, 0.004, (0.55, 0, 0))


def wash_basin():
    """Pica llarga de porcellana amb dues aixetes, mirall i sabonera."""
    p = "MAT_FnPorcelain"
    outer = [(-0.42, 0.0), (0.42, 0.0), (0.42, -0.44), (-0.42, -0.44)]
    for x in (-0.405, 0.405):
        box((0.03, 0.44, 0.16), (x, -0.22, 0.02), p, 0.010)
    for y in (-0.425, -0.035):
        box((0.80, 0.03 if y < -0.1 else 0.07, 0.16), (0, y, 0.02), p, 0.010)
    box((0.80, 0.42, 0.02), (0, -0.22, -0.055), p, 0.006)
    box((0.84, 0.020, 0.24), (0, -0.010, 0.20), p, 0.008)
    cyl(0.022, 0.006, (0, -0.22, -0.043), STL, segs=14)
    pipe([(0, -0.22, -0.06), (0, -0.22, -0.13), (0, -0.10, -0.15), (0, 0.0, -0.15)], 0.018, ZNC, 0.05, 10)
    for x in (-0.20, 0.20):
        pipe([(x, -0.018, 0.21), (x, -0.10, 0.21), (x, -0.13, 0.17)], 0.010, BRS, 0.03, 8)
        cyl(0.013, 0.05, (x, -0.055, 0.235), BRS, segs=10)
        for a in (0, pi / 2):
            box((0.062, 0.012, 0.010), (x, -0.055, 0.262), BRS, 0.003, (0, 0, a))
    box((0.78, 0.018, 0.62), (0, -0.009, 0.75), GRY, 0.006)
    box((0.72, 0.006, 0.56), (0, -0.019, 0.75), "MAT_FnMirror", 0.0)
    box((0.10, 0.10, 0.17), (0.545, -0.052, 0.36), CRM, 0.012)
    cyl(0.014, 0.05, (0.545, -0.065, 0.255), STL, segs=10)
    box((0.12, 0.08, 0.02), (-0.33, -0.07, 0.114), "MAT_FnFoam", 0.008)


# --- Llums --------------------------------------------------------------------

def hanging_lamp():
    turn([(0, 0), (0.07, 0), (0.07, -0.014), (0.045, -0.04), (0.012, -0.05), (0, -0.05)], IRON, segs=20)
    n = 46
    for i in range(n):
        z = -0.055 - 0.0475 * i
        ring(0.013, 0.0030, (0, 0, z), IRON, (pi / 2, 0, pi / 2 * (i % 2)), 10, 5)
    pipe([(0.010, 0, -0.04), (0.020, 0.012, -0.8), (0.012, -0.010, -1.6), (0.010, 0, -2.30)], 0.0045, BLK, 0.2, 6)
    turn([(0, -2.24), (0.022, -2.25), (0.040, -2.28), (0.055, -2.31), (0.055, -2.44), (0.075, -2.47), (0.075, -2.50), (0, -2.50)], IRON, segs=24)
    outer = [(0.075, -2.485), (0.11, -2.50), (0.20, -2.56), (0.29, -2.65), (0.345, -2.74), (0.360, -2.775), (0.380, -2.785), (0.378, -2.797)]
    turn(outer + [(0.356, -2.788), (0.334, -2.744), (0.28, -2.662), (0.19, -2.575), (0.10, -2.515), (0, -2.51)], GRN, segs=44, angle=50.0)
    ball(0.062, (0, 0, -2.66), "MAT_FnBulb", (1, 1, 1.25), 18)
    cyl(0.030, 0.09, (0, 0, -2.55), CRM, segs=14)
    for r, z in ((0.23, -2.845), (0.12, -2.872)):
        ring(r, 0.004, (0, 0, z), IRON, a=28, b=5)
    for i in range(6):
        a = tau * i / 6
        pipe([(0.355 * cos(a), 0.355 * sin(a), -2.785), (0.23 * cos(a), 0.23 * sin(a), -2.845), (0.0, 0.0, -2.875)], 0.0036, IRON, 0.05, 5, 3)


def linear_light():
    """Pantalla industrial de dos tubs fluorescents."""
    prof = [(-0.105, -0.075), (-0.100, -0.075), (-0.045, -0.036), (0.045, -0.036), (0.100, -0.075), (0.105, -0.075), (0.050, 0.0), (-0.050, 0.0)]
    o = loft([[(x, a, b) for a, b in prof] for x in (-0.79, 0.79)], "Pantalla", GRN)
    L._shade(o, 20.0)
    add(o)
    for s in (-1, 1):
        box((0.018, 0.205, 0.10), (s * 0.79, 0, -0.045), GRN, 0.004)
        for y in (-0.042, 0.042):
            box((0.030, 0.028, 0.045), (s * 0.755, y, -0.075), CRM, 0.004)
            cyl(0.0145, 0.03, (s * 0.725, y, -0.082), STL, Y90, 12)
    for y in (-0.042, 0.042):
        cyl(0.0135, 1.44, (0, y, -0.082), "MAT_FnGlobe", Y90, 14)
    for i in range(7):
        pipe([(-0.66 + 0.22 * i, -0.100, -0.077), (-0.66 + 0.22 * i, -0.09, -0.125), (-0.66 + 0.22 * i, 0.0, -0.166), (-0.66 + 0.22 * i, 0.09, -0.125), (-0.66 + 0.22 * i, 0.100, -0.077)], 0.0022, STL, 0.03, 5, 2)


# --- Moll ---------------------------------------------------------------------

def pallet(w=1.12, d=1.00, rng=None):
    rng = rng or random.Random(2)
    for i in range(7):
        box((w, d * 0.115, 0.020), (0, -d * 0.44 + d * 0.147 * i, 0.132), PINE, 0.003, (0, 0, rng.uniform(-0.006, 0.006)))
    for y in (-d * 0.42, 0.0, d * 0.42):
        box((w - 0.02, 0.095, 0.018), (0, y, 0.010), PINE, 0.003)
    for x in (-w * 0.44, 0.0, w * 0.44):
        box((0.10, d * 0.98, 0.018), (x, 0, 0.1125), PINE, 0.003)
        for y in (-d * 0.42, 0.0, d * 0.42):
            box((0.13, 0.090, 0.084), (x, y, 0.0615), PINE, 0.004)


def pallet_crates():
    pallet()
    with group((-0.27, 0.0, 0.1430), (0, 0, 0.02)):
        crate_body(0.50, 0.94, 0.42, seed=3)
    with group((0.275, 0.01, 0.1430), (0, 0, -0.03)):
        crate_body(0.50, 0.92, 0.42, seed=8)
    with group((0.03, 0.05, 0.6080), (0, 0, 0.12)):
        crate_body(0.80, 0.62, 0.36, seed=9)


def hand_truck():
    """Carretó de magatzem de tub, amb una caixa oblidada."""
    for s in (-1, 1):
        pipe([(s * 0.20, 0.06, 0.05), (s * 0.20, 0.14, 1.05), (s * 0.20, 0.27, 1.44), (s * 0.12, 0.30, 1.485)], 0.015, BLU, 0.10, 10)
        with group((s * 0.27, 0.16, 0.13), Y90):
            turn([(0.055, -0.02), (0.10, -0.030), (0.125, -0.022), (0.130, 0), (0.125, 0.022), (0.10, 0.030), (0.055, 0.02)], RUB, segs=26)
            turn([(0, -0.03), (0.022, -0.03), (0.024, -0.010), (0.06, -0.010), (0.06, 0.010), (0.024, 0.010), (0.022, 0.03), (0, 0.03)], STL, segs=18)
        bar((s * 0.20, 0.07, 0.18), (s * 0.20, 0.16, 0.13), 0.02, 0.05, BLU)
        ring(0.019, 0.007, (s * 0.20, 0.215, 1.28), RUB, (0.33, 0, 0), 12, 5)
    cyl(0.012, 0.62, (0, 0.16, 0.13), STL, Y90, 12)
    pipe([(-0.12, 0.30, 1.485), (0.12, 0.30, 1.485)], 0.015, BLU, 0, 10, 1)
    for i, z in enumerate((0.25, 0.50, 0.75, 1.0)):
        y = 0.06 + 0.08 * z
        pipe([(-0.20, y, z), (0.0, y - 0.03, z), (0.20, y, z)], 0.010, BLU, 0.1, 8)
    box((0.46, 0.33, 0.010), (0, -0.105, 0.012), BLU, 0.003)
    box((0.46, 0.010, 0.10), (0, 0.055, 0.06), BLU, 0.002)
    carton((0.40, 0.29, 0.30), (0.01, -0.105, 0.0185), 0.05, seed=9)


def _open_crate(fill):
    rng = random.Random(4)
    crate_body(1.05, 0.62, 0.53, False, 12)
    box((0.95, 0.50, 0.30), (0, 0, 0.235), "MAT_FnRush", 0.02)
    fill(rng)
    with group((0.66, -0.10, 0.02), (0, 0, 0.5)):
        box((0.50, 0.13, 0.018), (0, 0, 0.010), PINE, 0.003)
    box((0.46, 0.12, 0.018), (0.55, -0.30, 0.012), PINE, 0.003, (0, 0, -0.25))


def crate_open_cans():
    def fill(rng):
        for i in range(7):
            for j in range(4):
                if rng.random() < 0.82:
                    can(-0.42 + 0.14 * i, -0.18 + 0.12 * j, 0.386, k=i + j)
        for i in range(3):
            with group((-0.25 + 0.27 * i, 0.02 * i, 0.555), (0, pi / 2, 0.4 + i)):
                can(0, 0, -0.057, k=i)
        can(0.67, -0.14, 0.031, k=1)
        can_lying(-0.30, -0.375, 1.2, 2)
    _open_crate(fill)


def crate_open_parts():
    def fill(rng):
        for i in range(5):
            wheel(0.075 + 0.012 * (i % 3), 0.035, (-0.36 + 0.18 * i, 0.06 * (-1) ** i, 0.44 + 0.01 * i), (0.5 * (i % 3), 0.7 - 0.2 * i, i), (IRON, RST, STL)[i % 3], 5, 0.3)
        for i in range(6):
            a = rng.uniform(0, pi)
            x, y = rng.uniform(-0.3, 0.3), rng.uniform(-0.12, 0.12)
            pipe([(x - 0.14 * cos(a), y - 0.14 * sin(a), 0.40), (x + 0.14 * cos(a), y + 0.14 * sin(a), 0.50)], 0.012, (STL, RST)[i % 2], 0, 8, 1)
        for i in range(9):
            cyl(0.02, 0.022, (rng.uniform(-0.42, 0.42), rng.uniform(-0.2, 0.2), 0.398), STL, (rng.uniform(-0.4, 0.4), 0, 0), 6)
        wheel(0.07, 0.03, (0.68, -0.06, 0.066), (0.25, 0, 0), RST, 5, 0.3)
    _open_crate(fill)


def cardboard_collapsed():
    """Capsa xafada: panells doblegats, solapes i papers."""
    def flap(cx, cy, w, d, z, tilt, a, seed):
        with group((cx, cy, z), (0, 0, a)):
            sheet(lambda u, v: ((u - 0.5) * w, (v - 0.5) * d * cos(tilt), v * d * sin(tilt) + 0.012 + 0.010 * sin(u * 7 + seed) * sin(v * 5 + seed)), 8, 6, 0.006, CARD, 60.0)
    flap(0.0, 0.0, 0.78, 0.62, 0.0, 0.03, 0.1, 1)
    flap(-0.36, 0.05, 0.60, 0.44, 0.02, 0.55, 1.67, 2)
    flap(0.05, 0.36, 0.76, 0.40, 0.015, 1.15, 0.12, 3)
    flap(0.42, -0.02, 0.58, 0.36, 0.02, 0.22, -1.5, 4)
    flap(0.02, -0.40, 0.74, 0.26, 0.0, 0.05, 0.13, 5)
    box((0.06, 0.60, 0.003), (0.0, 0.0, 0.045), "MAT_FnTape", 0.0, (0, 0, 0.1))
    papers(-0.52, -0.30, 0.001, 4, 5, 0.12)
    papers(0.58, 0.30, 0.001, 3, 8, 0.10)
    papers(0.0, -0.10, 0.048, 3, 2, 0.10)


def scrap_pile():
    """Ferralla: tubs, angles, planxes doblegades i una roda."""
    rng = random.Random(11)
    for i in range(3):
        sheet(lambda u, v, i=i: (-0.42 + 0.30 * i + 0.55 * u - 0.1 * v, -0.42 + 0.22 * i + 0.62 * v, 0.02 + 0.10 * i + 0.13 * sin(u * 3 + i) * v + 0.04 * u), 6, 6, 0.006, (RST, GRY, RST)[i])
    for i in range(9):
        a, l = rng.uniform(0, pi), rng.uniform(0.35, 0.56)
        z0, z1 = rng.uniform(0.04, 0.16), rng.uniform(0.16, 0.36)
        q, r = (rng.uniform(-0.12, 0.12), rng.uniform(-0.12, 0.12)), rng.uniform(0.012, 0.030)
        p0, p1 = (q[0] - l * cos(a), q[1] - l * sin(a), z0), (q[0] + l * cos(a), q[1] + l * sin(a), z1)
        if i % 3 == 0:
            bar(p0, p1, 0.055, 0.008, (RST, IRON)[i % 2])
            bar(p0, p1, 0.008, 0.055, (RST, IRON)[i % 2])
        else:
            pipe([p0, p1], r, (RST, IRON, STL)[i % 3], 0, 12, 1)
    wheel(0.20, 0.05, (0.22, -0.20, 0.22), (1.15, 0.3, 0), RST, 6)
    for i in range(3):
        ring(0.16 + 0.015 * i, 0.007, (-0.24, 0.18, 0.21 + 0.018 * i), RST, (0.25, 0.15 * i, 0), 26, 5)
    box((0.22, 0.03, 0.03), (0.03, 0.02, 0.44), RST, 0.004, (0.1, 0.1, 0.6))


def fire_extinguisher():
    """Extintor de pols en el seu suport de terra."""
    turn([(0, 0.02), (0.074, 0.02), (0.080, 0.03), (0.080, 0.44), (0.072, 0.49), (0.045, 0.525), (0.024, 0.535), (0.024, 0.56), (0, 0.56)], RED, segs=30)
    cyl(0.0815, 0.15, (0, 0, 0.27), PAPER, segs=30)
    turn([(0, 0.0), (0.095, 0.0), (0.095, 0.022), (0.088, 0.03), (0, 0.03)], BLK, segs=26)
    cyl(0.026, 0.05, (0, 0, 0.58), BRS, segs=14)
    bar((0, 0.03, 0.605), (0, -0.13, 0.625), 0.022, 0.008, BLK)
    bar((0, 0.03, 0.625), (0, -0.12, 0.675), 0.022, 0.008, BLK)
    gauge(0.034, -0.012, 0.582, 0.016)
    pipe([(0, 0.02, 0.58), (0.05, 0.05, 0.60), (0.105, 0.0, 0.42), (0.092, -0.03, 0.16)], 0.010, RUB, 0.09, 8)
    turn([(0.011, 0), (0.024, -0.09), (0.020, -0.09), (0, -0.03)], BLK, (0.092, -0.03, 0.16), segs=14)


def hose_reel():
    """Mànega d'incendis de paret (l'esquena a y = 0)."""
    box((0.12, 0.05, 0.62), (0, -0.025, 0), RED, 0.006)
    with group((0, -0.15, 0), X90):
        for z in (-0.085, 0.085):
            turn([(0.10, z - 0.004), (0.27, z - 0.004), (0.285, z), (0.27, z + 0.004), (0.10, z + 0.004)], RED, segs=36)
        cyl(0.10, 0.17, (0, 0, 0), RED, segs=22)
        for k in range(3):
            for i in range(6):
                ring(0.125 + 0.026 * k + 0.0001 * i, 0.0125, (0, 0, -0.066 + 0.0265 * i), RUB, a=36, b=6)
        cyl(0.022, 0.32, (0, 0, -0.02), STL, segs=12)
    pipe([(0.20, -0.13, 0.0), (0.23, -0.14, -0.25), (0.16, -0.17, -0.42), (0.08, -0.15, -0.30)], 0.0125, RUB, 0.10, 8)
    turn([(0.013, 0), (0.017, 0.02), (0.010, 0.13), (0.007, 0.13), (0, 0.05)], BRS, (0.08, -0.15, -0.30), (0.2, -0.3, 0), 14)


def traffic_cone():
    """Con de goma amb faixes, una mica torçat."""
    box((0.36, 0.36, 0.026), (0, 0, 0.013), BLK, 0.012, segs=3)
    prof = [(0.135, 0.024), (0.125, 0.045), (0.034, 0.52), (0.026, 0.525), (0.020, 0.515), (0, 0.515)]
    turn(prof, RED, segs=28, angle=50.0)
    for z0, z1 in ((0.20, 0.30), (0.37, 0.43)):
        r = lambda z: 0.125 - 0.091 * (z - 0.045) / 0.475 + 0.0012
        turn([(r(z0) - 0.004, z0), (r(z0), z0), (r(z1), z1), (r(z1) - 0.004, z1)], CRM, segs=28)


ASSETS = {
    "FB_OfficeDesk": office_desk, "FB_LockerRow": locker_row, "FB_ChangingBench": changing_bench, "FB_PegRail": peg_rail, "FB_WashBasin": wash_basin,
    "FB_HangingLamp": hanging_lamp, "FB_LinearLight": linear_light, "FB_PalletCrates": pallet_crates, "FB_HandTruck": hand_truck,
    "FB_CrateOpenCans": crate_open_cans, "FB_CrateOpenParts": crate_open_parts, "FB_CardboardCollapsed": cardboard_collapsed, "FB_ScrapPile": scrap_pile,
    "FB_FireExtinguisher": fire_extinguisher, "FB_HoseReel": hose_reel, "FB_TrafficCone": traffic_cone,
}
