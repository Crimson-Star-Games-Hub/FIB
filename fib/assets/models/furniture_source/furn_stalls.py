"""Gènere del mercat d'El Raso: parades, prestatgeria i caixes de fruita.

L'estructura de la parada (pals i tendal) ve de `pilot_market.stall_frame`.
"""
from math import cos, pi, sin, tau
from random import Random

from furn_home_small import radio, tools
from furn_lib import P, add, ball, bar, books, bottle, box, carton, cushion, cyl, group, loft, merge, pipe, ring, sheet, turn
from pilot_market import stall_frame
from pilot_yard import OLD_WOOD

PINE, OAK, STEEL = "MAT_FnPine", OLD_WOOD, "MAT_FnSteel"
SACK = "MAT_SackCloth"
TOMATO, LEAF, ORANGE, EARTH = "MAT_FruitRed", "MAT_FruitGreen", "MAT_FruitOrange", "MAT_FruitEarth"
LEMON, AUBERGINE, ONION = "MAT_FnLemon", "MAT_FnAubergine", "MAT_FnOnion"
TIN_MATS = ("MAT_FnZinc", "MAT_FnRed", "MAT_FnZinc", "MAT_FnPaperOld", "MAT_FnOilCan", "MAT_FnZinc")


MERGED = {ONION: EARTH, LEMON: "MAT_FnMustardPlastic", "MAT_FnMustard": "MAT_FnMustardPlastic", "MAT_FnPaperOld": "MAT_FnPaper", "MAT_FnPorcelain": "MAT_FnPaper", "MAT_FnSheet": "MAT_FnTicking",
          "MAT_FnInk": AUBERGINE, "MAT_FnBakelite": AUBERGINE, "MAT_FnRubber": AUBERGINE, "MAT_FnPlastic": AUBERGINE, "MAT_FnRed": TOMATO, "MAT_FnFeltRed": "MAT_FnBookRed",
          "MAT_FnCoir": SACK, "MAT_FnCrochet": "MAT_FnTicking", "MAT_FnZinc": "MAT_FnSteel", "MAT_FnChrome": "MAT_FnSteel", "MAT_FnEnamel": "MAT_FnPaper",
          "MAT_FnFeltGreen": "MAT_FnBookGreen", "MAT_FnGlaze": "MAT_FnBookGreen", "MAT_FnBookCream": "MAT_FnPaper", "MAT_FnBookBlue": "MAT_FnBookGreen", "MAT_FnCheck": "MAT_FnBlanket",
          "MAT_FnTape": "MAT_FnCard", "MAT_FnDrape": "MAT_FnTicking", "MAT_FnBookTan": "MAT_FnCard", "MAT_FnGlassAmber": "MAT_FnGlassGreen", "MAT_FnGlassDirty": "MAT_FnGlassClear", "MAT_FnOak": OLD_WOOD}


def fruit(kind, x, y, z, rng, segs=8):
    """Una peça de fruita, girada i de mida pròpia."""
    if kind == LEAF:
        # Col: cabdell i fulles obertes
        ball(0.074, (x, y, z + 0.010), LEAF, (1, 1, 0.88), 10)
        for i in range(5):
            a = tau * i / 5 + rng.random()
            sheet(lambda u, v, a=a: (x + (0.052 + 0.050 * v) * cos(a + (u - 0.5) * 1.5 * (1 - 0.35 * v)), y + (0.052 + 0.050 * v) * sin(a + (u - 0.5) * 1.5 * (1 - 0.35 * v)),
                                    z - 0.045 + 0.105 * v + 0.010 * sin(u * 14) * v - 0.02 * v * v), 4, 2, 0.003, LEAF)
        return
    r, sc = {TOMATO: (0.043, (1, 1, 0.80)), ORANGE: (0.045, (1, 1, 0.95)), EARTH: (0.043, (1.3, 0.9, 0.78)), LEMON: (0.036, (1.28, 1, 1)),
             ONION: (0.041, (1, 1, 0.86)), AUBERGINE: (0.040, (1.0, 1.0, 1.0))}[kind]
    r *= rng.uniform(0.86, 1.10)
    with group((x, y, z), (rng.uniform(-0.7, 0.7), rng.uniform(-0.7, 0.7), rng.uniform(0, tau))):
        if kind == AUBERGINE:
            turn([(0, -0.085), (r * 0.8, -0.070), (r, -0.030), (r * 0.72, 0.030), (r * 0.42, 0.070), (0, 0.080)], kind, rot=(pi / 2, 0, 0), segs=segs, angle=80.0)
            cyl(0.007, 0.03, (0, -0.090, 0), LEAF, (pi / 2, 0, 0), 5)
        else:
            ball(r, (0, 0, 0), kind, sc, segs)
        if kind == TOMATO:
            for k in range(3):
                a = tau * k / 3
                box((0.024, 0.006, 0.0015), (0.008 * cos(a), 0.008 * sin(a), r * 0.80), LEAF, 0.0, (0, 0, a))
        elif kind == ONION:
            turn([(0, 0), (0.007, 0), (0.003, 0.018), (0, 0.022)], kind, (0, 0, r * 0.80), segs=5)


def heap(kind, cx, cy, z, w, d, rng, dome=0.055):
    """Munt en portell amb una segona capa al mig, com quan s'omple a grapats."""
    pitch = {LEAF: 0.150, AUBERGINE: 0.105, LEMON: 0.080}.get(kind, 0.088)
    for layer in range(2):
        ww, dd = w - layer * pitch * 1.9, d - layer * pitch * 1.6
        if ww < pitch or dd < pitch or (layer and kind == LEAF):
            continue
        rows = max(1, round(dd / (pitch * 0.87)))
        for k in range(rows):
            n = max(1, int(ww / pitch) - k % 2)
            for i in range(n):
                if layer and rng.random() < 0.22:
                    continue
                x = cx + (i - (n - 1) / 2) * pitch + rng.uniform(-0.007, 0.007)
                y = cy - dd / 2 + dd * (k + 0.5) / rows + rng.uniform(-0.007, 0.007)
                t = (1 - (2 * (x - cx) / w) ** 2) * (1 - (2 * (y - cy) / d) ** 2)
                fruit(kind, x, y, z + dome * t + layer * pitch * 0.62 + rng.uniform(-0.004, 0.004), rng)


def crate(cx, cy, z, w, d, h, kind, rng, rot=0.0):
    """Caixa de llistons plena fins a dalt."""
    with group((cx, cy, z), (0, 0, rot)):
        n = max(2, round(h / 0.085))
        sh = h / n
        for i in range(n):
            for s in (-1, 1):
                box((w, 0.010, sh - 0.016), (rng.uniform(-0.003, 0.003), s * (d / 2 - 0.005), sh * (i + 0.5)), PINE, 0.0015, (0, rng.uniform(-0.008, 0.008), 0), 1)
                box((0.010, d - 0.021, sh - 0.016), (s * (w / 2 - 0.008), 0, sh * (i + 0.5)), PINE, 0.0015, segs=1)
        for sx in (-1, 1):
            for sy in (-1, 1):
                box((0.026, 0.024, h + 0.012), (sx * (w / 2 - 0.0275), sy * (d / 2 - 0.0225), h / 2 + 0.006), PINE, 0.002, segs=1)
        box((w - 0.03, d - 0.024, 0.008), (0, 0, 0.012), PINE, 0.0)
        box((w - 0.024, d - 0.024, 0.004), (0, 0, h * 0.60), "MAT_FnPaperOld", 0.0)
        heap(kind, 0, 0, h * 0.60 + 0.034, w - 0.10, d - 0.09, rng)


def sack(x, y, z, r, h, kind=None, rng=None):
    """Sac de jute; amb `kind`, obert, arremangat i ple."""
    prof = [(0.55, 0.0), (0.94, 0.05), (1.0, 0.30), (0.96, 0.60)]
    prof += [(0.90, 0.78), (1.0, 0.80), (1.03, 0.86), (0.96, 0.92), (0.88, 0.89)] if kind else [(0.72, 0.80), (0.34, 0.88), (0.29, 0.91), (0.46, 1.0), (0.28, 0.985)]
    rings = [[(x + r * f * cos(tau * i / 18) * (1 + 0.045 * sin(i * 2.1 + t * 5)), y + r * 0.86 * f * sin(tau * i / 18) * (1 + 0.05 * sin(i * 1.4 + t * 4)), z + h * t)
              for i in range(18)] for f, t in prof]
    add(loft(rings, "Sac", SACK))
    if kind:
        for i in range(26):
            a, q = i * 2.4, r * 0.76 * (i / 26) ** 0.5
            fruit(kind, x + q * cos(a), y + 0.86 * q * sin(a), z + h * 0.92 + 0.045 * (1 - (q / r) ** 2) + rng.uniform(-0.01, 0.01), rng, 7)
    else:
        ring(r * 0.31, 0.008, (x, y, z + h * 0.895), "MAT_FnCoir", a=14, b=5)


def tin(x, y, z, r, h, rng):
    m = rng.choice(TIN_MATS)
    turn([(0, 0), (r * 0.97, 0), (r, 0.004), (r * 0.97, 0.008), (r * 0.97, h - 0.008), (r, h - 0.004), (r * 0.95, h), (r * 0.92, h - 0.005), (0, h - 0.005)], "MAT_FnZinc", (x, y, z), segs=12)
    if m != "MAT_FnZinc":
        cyl(r * 0.985, h * 0.66, (x, y, z + h * 0.5), m, segs=12)


def jar(x, y, z, r, h, fill):
    """Pot de conserva: vidre, contingut i tapa de roscar."""
    turn([(0, 0), (r * 0.94, 0), (r, 0.010), (r, h * 0.70), (0, h * 0.70)], fill, (x, y, z), segs=12)
    turn([(r * 0.95, h * 0.69), (r, h * 0.72), (r, h * 0.76), (r * 0.76, h * 0.86), (r * 0.76, h * 0.9)], "MAT_FnGlassClear", (x, y, z), segs=12)
    cyl(r * 0.82, h * 0.12, (x, y, z + h * 0.94), "MAT_FnZinc", segs=12)


def trestles(rng):
    """Tauler de taulons sobre cavallets, amb lleixa baixa."""
    for i in range(5):
        box((2.24 + rng.uniform(-0.05, 0.03), 0.2125, 0.035), (rng.uniform(-0.015, 0.015), -0.43 + i * 0.215, 0.86), PINE, 0.005, (0, 0, rng.uniform(-0.003, 0.003)), 1)
    for x in (-0.82, 0.82):
        box((0.07, 0.98, 0.07), (x, 0, 0.8065), OAK, 0.006, segs=1)
        for sy in (-1, 1):
            for dx in (-0.13, 0.13):
                bar((x + dx * 0.3, sy * 0.36, 0.785), (x + dx, sy * 0.45, 0.0), 0.05, 0.035, OAK, 0.004)
        box((0.03, 0.80, 0.06), (x, 0, 0.34), OAK, 0.004, segs=1)
    for y in (-0.21, 0.0, 0.21):
        box((1.74, 0.20, 0.022), (rng.uniform(-0.02, 0.02), y, 0.3815), PINE, 0.003, segs=1)


def cloth(x0, x1, mat, drop=0.42, seed=0.0, y0=-0.10):
    def fn(u, v):
        x = x0 + (x1 - x0) * u
        if v < 0.4:
            return x, y0 - (0.555 + y0) * v / 0.4, 0.8835 + 0.003 * sin(u * 17 + seed) ** 2
        t = (v - 0.4) / 0.6
        return x + 0.02 * t * sin(seed), -0.560 - 0.010 * t - 0.020 * sin(u * 34 + seed) * t, 0.878 - drop * t - 0.025 * sin(u * 8 + seed) * t
    sheet(fn, 34, 10, 0.004, mat)


def scale(x, y, z):
    """Bàscula de botiga amb rellotge i plat de llautó."""
    turn([(0, 0), (0.12, 0), (0.125, 0.02), (0.07, 0.05), (0.06, 0.14), (0.085, 0.19), (0, 0.19)], "MAT_FnOilCan", (x, y, z), segs=20)
    cyl(0.105, 0.055, (x, y - 0.02, z + 0.27), "MAT_FnOilCan", (pi / 2, 0, 0), 28, 0.008)
    cyl(0.093, 0.004, (x, y - 0.0495, z + 0.27), "MAT_FnPorcelain", (pi / 2, 0, 0), 28)
    for i in range(12):
        a = tau * i / 12
        box((0.004, 0.001, 0.014), (x + 0.079 * sin(a), y - 0.0522, z + 0.27 + 0.079 * cos(a)), "MAT_FnInk", 0.0, (0, a, 0))
    box((0.005, 0.001, 0.075), (x + 0.022, y - 0.0535, z + 0.29), "MAT_FnRed", 0.0, (0, 0.75, 0))
    cyl(0.012, 0.05, (x, y, z + 0.39), STEEL, segs=10)
    turn([(0, 0.0), (0.09, 0.002), (0.165, 0.030), (0.170, 0.034), (0.160, 0.034), (0.088, 0.008), (0, 0.006)], "MAT_FnBrass", (x, y, z + 0.41), segs=28)


def price(x, y, z, rot=0.0):
    """Tauleta de pissarra clavada a la caixa, amb el preu a guix."""
    with group((x, y, z), (-0.18, 0, rot)):
        box((0.105, 0.006, 0.075), (0, 0, 0.060), "MAT_FnBakelite", 0.002)
        box((0.010, 0.005, 0.06), (0, 0.004, 0.010), PINE, 0.0)
        for i, w in enumerate((0.060, 0.034)):
            box((w, 0.001, 0.006), (-0.008 + 0.010 * i, -0.0036, 0.072 - 0.024 * i), "MAT_FnPaper", 0.0, (0, 0.05 - 0.09 * i, 0))


def stall_canvas():
    """Parada de verdura."""
    stall_frame(P)
    rng = Random(21)
    trestles(rng)
    cloth(-1.06, 0.62, "MAT_FnTicking", 0.40, 1.0)
    for x, kind, rot in ((-0.80, TOMATO, 0.03), (-0.29, LEAF, -0.02), (0.22, ORANGE, 0.02)):
        crate(x, -0.24, 0.889, 0.47, 0.36, 0.13, kind, rng, rot)
        price(x + 0.10, -0.452, 0.93, rot)
    for x, kind, rot in ((-0.80, LEMON, -0.02), (-0.29, AUBERGINE, 0.03), (0.22, ONION, 0.0)):
        crate(x, 0.19, 0.889, 0.47, 0.36, 0.17, kind, rng, rot)
    scale(0.84, 0.20, 0.878)
    for i in range(3):
        jar(0.66 + i * 0.135, -0.13, 0.878, 0.048, 0.15, (TOMATO, ORANGE, "MAT_FnMustardPlastic")[i])
    # Paper d'embolicar i un ganivet
    for i in range(3):
        box((0.26, 0.20, 0.002), (0.84 + 0.006 * i, -0.36, 0.8795 + 0.0024 * i), "MAT_FnPaperOld", 0.0, (0, 0, 0.12 * i))
    box((0.17, 0.022, 0.0025), (0.80, -0.36, 0.889), STEEL, 0.0005, (0, 0, 0.4))
    box((0.10, 0.022, 0.016), (0.925, -0.307, 0.895), OAK, 0.004, (0, 0, 0.4))
    # A sota: un sac obert de patates, un de tancat i una caixa
    sack(-0.52, 0.0, 0.394, 0.20, 0.33, EARTH, rng)
    sack(-0.05, 0.03, 0.394, 0.18, 0.36)
    crate(0.46, 0.0, 0.393, 0.52, 0.38, 0.17, EARTH, rng)
    # Rests d'alls penjats del travesser
    for x, n in ((0.55, 15), (0.70, 11)):
        pipe([(x, -0.80, 1.95), (x, -0.80, 1.90 - 0.021 * n)], 0.004, "MAT_FnCoir", 0, 5, 1)
        for i in range(n):
            a = i * 2.4
            ball(0.024, (x + 0.019 * cos(a), -0.80 + 0.019 * sin(a), 1.90 - 0.021 * i), "MAT_FnPaper", (1, 1, 0.9), 7)
    merge({**MERGED, "MAT_FnBrass": "MAT_FnSteel", "MAT_FnGlassClear": "MAT_FnPaper"})


def stall_goods():
    """Parada de vell: teles, eines, llibres, una ràdio i vaixella."""
    stall_frame(P)
    rng = Random(34)
    trestles(rng)
    cloth(-1.04, 1.00, "MAT_FnBlanket", 0.34, 2.2)
    with group((-0.78, 0.14, 0.889), (0, 0, 0.18)):
        radio()
    # Piles de teles i mantes plegades
    for x, y, n, mats in ((-0.26, 0.16, 6, ("MAT_FnBlanket", "MAT_FnCheck", "MAT_FnMustard", "MAT_FnTicking", "MAT_FnFeltRed", "MAT_FnDrape")),
                          (0.14, 0.18, 4, ("MAT_FnFeltGreen", "MAT_FnSheet", "MAT_FnBookTan", "MAT_FnCheck"))):
        z = 0.888
        for i in range(n):
            h = rng.uniform(0.032, 0.046)
            cushion((0.34 + rng.uniform(-0.03, 0.02), 0.27, h), (x + rng.uniform(-0.012, 0.012), y, z + h / 2), mats[i], puff=0.06, rot=(0, 0, rng.uniform(-0.07, 0.07)), r=0.014, wrinkle=0.002, n=5, seed=i)
            z += h + 0.001
    # Llibres dins d'una caixa baixa
    for s in (-1, 1):
        box((0.46, 0.010, 0.10), (0.62, 0.20 + s * 0.12, 0.939), PINE, 0.002)
        box((0.010, 0.228, 0.10), (0.62 + s * 0.225, 0.20, 0.939), PINE, 0.002)
    box((0.44, 0.228, 0.008), (0.62, 0.20, 0.893), PINE, 0.0)
    books(0.41, 0.83, 0.20, 0.897, 0.17, 5)
    # Fila de davant: eines, llums i plats
    with group((-0.80, -0.28, 0.890), (0, 0, 0.1)):
        tools()
    for i in range(6):
        turn([(0, 0.004), (0.055, 0.004), (0.058, 0.0), (0.095, 0.012), (0.115, 0.018), (0.116, 0.021), (0.094, 0.016), (0.055, 0.008), (0, 0.008)], "MAT_FnPorcelain" if i % 3 else "MAT_FnGlaze", (-0.24, -0.30, 0.888 + 0.007 * i), segs=24)
    for i in range(3):
        with group((-0.02 + 0.115 * i, -0.36 + 0.06 * (i % 2), 0.888), (0, 0, i * 1.1)):
            turn([(0, 0), (0.026, 0), (0.030, 0.006), (0.040, 0.075), (0.038, 0.076), (0.028, 0.008), (0, 0.008)], "MAT_FnEnamel", segs=16)
            pipe([(0.036, 0, 0.062), (0.066, 0, 0.060), (0.062, 0, 0.022), (0.031, 0, 0.018)], 0.0045, "MAT_FnEnamel", 0.014, 7)
    lantern(0.44, -0.28, 0.888)
    for i, m in enumerate(("MAT_FnGlassGreen", "MAT_FnGlassAmber", "MAT_FnGlassClear", "MAT_FnGlassGreen")):
        bottle(0.62 + 0.105 * i, -0.24 - 0.09 * (i % 2), 0.888, 0.036, 0.26, m, tag=i % 2 == 0)
    # A sota: capses, una galleda i sabates velles
    carton((0.44, 0.34, 0.28), (-0.52, 0.0, 0.393), 0.08, seed=3)
    carton((0.36, 0.30, 0.20), (-0.02, 0.02, 0.393), -0.12, open_=True, seed=4)
    turn([(0, 0.004), (0.095, 0.0), (0.100, 0.006), (0.130, 0.235), (0.134, 0.240), (0.126, 0.238), (0.096, 0.012), (0, 0.012)], "MAT_FnZinc", (0.46, 0.0, 0.393), segs=26)
    # Roba penjada del travesser de darrere
    pipe([(-1.0, 0.66, 1.98), (0.30, 0.66, 1.98)], 0.006, "MAT_FnCoir", 0, 6, 1)
    for x, w, h, m in ((-0.72, 0.44, 0.62, "MAT_FnMustard"), (-0.20, 0.42, 0.56, "MAT_FnBlanket")):
        sheet(lambda u, v, x=x, w=w, h=h: (x + (u - 0.5) * w * (0.86 + 0.14 * v), 0.652 + 0.020 * sin(u * 19) * (0.25 + v), 1.985 - h * v - 0.03 * sin(u * pi) * (1 - v)), 22, 8, 0.004, m)
    merge({**MERGED, "MAT_FnWalnut": OLD_WOOD, "MAT_FnCopper": "MAT_FnBrass", TOMATO: "MAT_FnBookRed", "MAT_FnRed": "MAT_FnBookRed"})


def lantern(x, y, z):
    """Llum de petroli."""
    turn([(0, 0), (0.070, 0), (0.074, 0.012), (0.070, 0.045), (0.030, 0.060), (0.030, 0.080), (0, 0.080)], "MAT_FnOilCan", (x, y, z), segs=20)
    turn([(0.030, 0.080), (0.052, 0.115), (0.052, 0.150), (0.030, 0.200)], "MAT_FnGlassDirty", (x, y, z), segs=18, smooth=1)
    turn([(0, 0.255), (0.020, 0.250), (0.024, 0.225), (0.048, 0.210), (0.046, 0.200), (0, 0.200)], "MAT_FnOilCan", (x, y, z), segs=18)
    for s in (-1, 1):
        pipe([(x + s * 0.060, y, z + 0.030), (x + s * 0.078, y, z + 0.080), (x + s * 0.070, y, z + 0.200), (x + s * 0.020, y, z + 0.235)], 0.0045, STEEL, 0.03, 7)
    pipe([(x - 0.070, y, z + 0.190), (x - 0.050, y + 0.03, z + 0.310), (x + 0.050, y + 0.03, z + 0.310), (x + 0.070, y, z + 0.190)], 0.0022, STEEL, 0.04, 6)


def shelf_goods():
    """Prestatgeria de fusta plena: sacs, llaunes, conserves, capses i ampolles."""
    rng = Random(33)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.05, 0.05, 2.06), (sx * 0.985, sy * 0.235, 1.03), OAK, 0.006, segs=2)
        for z in (0.135, 0.635, 1.115, 1.575):
            box((0.030, 0.42, 0.045), (sx * 0.985, 0, z), OAK, 0.003, segs=1)
    levels = (0.16, 0.66, 1.14, 1.60)
    for z in levels:
        for y in (-0.165, 0.0, 0.165):
            box((1.915 + (0.05 if y == 0 else 0), 0.158, 0.026), (0, y, z), PINE, 0.004, (0, rng.uniform(-0.003, 0.003), 0), 1)
    for a, b in ((0.25, 1.75), (1.75, 0.25)):
        bar((-0.95, 0.270 if a < b else 0.288, a), (0.95, 0.270 if a < b else 0.288, b), 0.045, 0.014, OAK, 0.0)
    z = 0.1745
    sack(-0.74, 0.0, z, 0.20, 0.36, ONION, rng)
    sack(-0.34, 0.01, z, 0.18, 0.38)
    crate(0.16, 0.0, z, 0.50, 0.40, 0.18, EARTH, rng, 0.02)
    turn([(0, 0.004), (0.115, 0.0), (0.12, 0.008), (0.12, 0.30), (0.124, 0.305), (0.112, 0.31), (0, 0.312)], "MAT_FnOilCan", (0.60, 0.02, z), segs=24)
    box((0.20, 0.16, 0.30), (0.83, 0.03, z + 0.1505), "MAT_FnZinc", 0.012)
    z = 0.6745
    x = -0.90
    while x < 0.90:
        r, h = rng.uniform(0.040, 0.052), rng.uniform(0.095, 0.12)
        if rng.random() < 0.88:
            for k in range(2 if rng.random() < 0.62 else 1):
                for row in range(2):
                    if row == 0 or rng.random() < 0.7:
                        tin(x + rng.uniform(-0.004, 0.004), 0.045 - 0.125 * (1 - row) + rng.uniform(-0.008, 0.008), z + k * (h + 0.0008), r, h, rng)
        x += 0.108
    z = 1.1545
    carton((0.36, 0.30, 0.22), (-0.74, 0.03, z), 0.06, seed=8)
    carton((0.24, 0.22, 0.13), (-0.75, 0.02, z + 0.2235), -0.12, seed=9)
    books(-0.50, -0.14, 0.03, z, 0.17, 12)
    fills = (TOMATO, ORANGE, "MAT_FnMustardPlastic", LEAF, TOMATO, AUBERGINE, ORANGE)
    for i in range(14):
        if i != 9:
            jar(-0.02 + 0.112 * (i % 7) + rng.uniform(-0.006, 0.006), -0.10 + 0.13 * (i // 7), z, 0.047, 0.17, fills[(i * 3) % 7])
    carton((0.22, 0.30, 0.17), (0.86, 0.02, z), 0.0, seed=10)
    z = 1.6145
    for i in range(9):
        if i != 4:
            bottle(-0.90 + 0.098 * i, -0.02 + rng.uniform(-0.08, 0.06), z, 0.037, rng.uniform(0.25, 0.30), rng.choice(("MAT_FnGlassGreen", "MAT_FnGlassAmber", "MAT_FnGlassClear", "MAT_FnGlassDirty")), tag=rng.random() < 0.6)
    lantern(0.12, -0.04, z)
    for i, m in enumerate(("MAT_FnBlanket", "MAT_FnMustard", "MAT_FnTicking", "MAT_FnFeltRed")):
        cushion((0.44, 0.32, 0.055), (0.54, 0.0, z + 0.029 + 0.0565 * i), m, puff=0.06, rot=(0, 0, rng.uniform(-0.05, 0.05)), r=0.018, wrinkle=0.002, n=5, seed=i)
    merge({**MERGED, "MAT_FnTicking": "MAT_FnPaper", "MAT_FnBrass": "MAT_FnSteel", "MAT_FnBookRed": TOMATO, "MAT_FnFeltRed": TOMATO})


def crate_produce():
    crate(0, 0, 0.0, 0.80, 0.55, 0.28, LEAF, Random(4))
    # La de sobre reposa als muntants, una mica de través
    crate(0.02, 0.01, 0.345, 0.76, 0.52, 0.16, TOMATO, Random(9), 0.05)
    for s in (-1, 1):
        box((0.05, 0.60, 0.050), (s * 0.30, 0, 0.3185), PINE, 0.003)


def string_lights():
    """Garlanda de bombetes entre dos pilars de la marquesina (15,4 m)."""
    def at(t):
        return (-7.7 + 15.4 * t, 0.03 * sin(t * 9), 0.62 * (2 * t - 1) ** 2 - 0.62)
    pipe([at(i / 24) for i in range(25)], 0.007, "MAT_FnRubber", 0, 6, 1)
    for s in (0, 1):
        ring(0.022, 0.005, (at(s)[0], 0, at(s)[2]), STEEL, (pi / 2, 0, 0), 14, 6)
    for i in range(11):
        x, y, z = at((i + 0.5) / 11)
        pipe([(x, y, z), (x, y, z - 0.055)], 0.005, "MAT_FnRubber", 0, 6, 1)
        cyl(0.017, 0.045, (x, y, z - 0.072), "MAT_FnBakelite", segs=12)
        if i != 7:
            turn([(0, 0.0), (0.018, 0.004), (0.030, 0.022), (0.030, 0.038), (0.016, 0.062), (0, 0.062)], "MAT_FnBulb", (x, y, z - 0.152), segs=14, smooth=1)


ASSETS = {"RB_StallCanvas": stall_canvas, "RB_StallGoods": stall_goods, "RB_ShelfGoods": shelf_goods, "RB_CrateProduce": crate_produce,
          "RB_StringLights": string_lights}
