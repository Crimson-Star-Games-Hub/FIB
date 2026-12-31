"""Indústria (3): peces de paret i de sostre, armari d'eines, antena i torre elèctrica."""
import random
from math import cos, pi, sin, tau

from furn_home_small import hammer, spanner, toolbox
from furn_lib import ball, bar, cyl, group, merge, picture, pipe, ring, turn
from furn_plant import X90, Y90, bolts, motor, rods
from res_industria_lib import box, cloth_sack, door, prism, rrect, solid, tyre

FAMILY = "industria"
GRN, BLU, GRY, RED, ORG = "MAT_FnMachineGreen", "MAT_FnEnamelBlue", "MAT_FnGrey", "MAT_FnPaintRed", "MAT_RvPaintOrange"
IRON, STL, CAST, RST, RUB, GALV, BRS, SHADOW = ("MAT_FnIron", "MAT_FnSteel", "MAT_RvCastIron", "MAT_FnRust", "MAT_FnRubber", "MAT_RvGalvanized", "MAT_FnBrass", "MAT_FnShadow")
OAK, PINE, PLY, WAL = "MAT_FnOak", "MAT_FnPine", "MAT_RvPlywood", "MAT_FnWalnut"


def duct():
    """Conducte de ventilació de 2 m penjat del sostre, amb reixeta."""
    w, h, z = 0.62, 0.42, -0.42
    for x0 in (-1.0, 0.0):
        solid([[(x0 + u, sy * (w / 2 - q), z + sz * (h / 2 - q)) for sy, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for u, q in ((0.0, 0.0), (0.03, 0.0), (0.5, -0.010), (0.97, 0.0), (1.0, 0.0))], GALV, 8)
    for x in (-0.985, -0.018, 0.018, 0.985):
        for s in (-1, 1):
            box((0.028, w + 0.085, 0.040), (x, 0, z + s * (h / 2 + 0.020)), GALV, 0.002)
            box((0.0265, 0.040, h + 0.01), (x, s * (w / 2 + 0.020), z), GALV, 0.002)
    for x in (-0.62, 0.62):
        box((0.045, w + 0.22, 0.040), (x, 0, z - h / 2 - 0.032), IRON, 0.002)
        for s in (-1, 1):
            cyl(0.006, 0.66, (x, s * (w / 2 + 0.075), -0.33), STL, segs=8)
            cyl(0.014, 0.012, (x, s * (w / 2 + 0.075), z - h / 2 - 0.057), RST, segs=6)
            box((0.06, 0.06, 0.008), (x, s * (w / 2 + 0.075), -0.004), STL, 0.0)
    box((0.52, 0.012, 0.28), (0.47, -w / 2 - 0.010, z), SHADOW, 0.0)
    for i in range(7):
        box((0.50, 0.032, 0.004), (0.47, -w / 2 - 0.026, z - 0.12 + 0.04 * i), GALV, 0.0, (0.6, 0, 0))
    for s in (-1, 1):
        box((0.024, 0.030, 0.33), (0.47 + s * 0.265, -w / 2 - 0.022, z), GALV, 0.003)
        box((0.55, 0.028, 0.024), (0.47, -w / 2 - 0.022, z + s * 0.153), GALV, 0.003)


def tool_cabinet():
    """Armari d'eines de xapa amb les dues portes obertes i calaixos."""
    w, d, h, m = 1.0, 0.48, 1.85, BLU
    for s in (-1, 1):
        box((0.022, d, h - 0.08), (s * (w / 2 - 0.011), 0, h / 2 + 0.04), m, 0.003)
        for y in (-0.19, 0.19):
            box((0.05, 0.05, 0.085), (s * 0.45, y, 0.0425), IRON, 0.003)
    box((w - 0.03, 0.016, h - 0.10), (0, d / 2 - 0.010, h / 2 + 0.04), m, 0.0)
    for z in (0.092, h - 0.012):
        box((w - 0.004, d - 0.004, 0.028), (0, 0, z), m, 0.003)
    for z in (0.62, 0.98):
        box((w - 0.05, d - 0.05, 0.018), (0, 0, z), m, 0.002)
    # Calaixos, un d'obert
    for i in range(3):
        out = 0.24 if i == 1 else 0.0
        z = 0.20 + 0.155 * i
        box((w - 0.066, 0.018, 0.142), (0, -d / 2 + 0.030 - out, z), GRY, 0.004)
        box((0.22, 0.022, 0.014), (0, -d / 2 + 0.012 - out, z + 0.035), STL, 0.003)
        if out:
            for s in (-1, 1):
                box((0.008, 0.36, 0.10), (s * (w / 2 - 0.045), -d / 2 + 0.21 - out, z - 0.012), GRY, 0.0)
            box((w - 0.09, 0.36, 0.008), (0, -d / 2 + 0.21 - out, z - 0.060), GRY, 0.0)
            for k in range(6):
                with group((-0.36 + 0.14 * k, -d / 2 + 0.13 - out, z - 0.055), (0, 0, pi / 2 + 0.1 * (k % 3 - 1))):
                    spanner(0.12 + 0.02 * (k % 4))
    # Prestatges: caixa, llaunes i trepant de mà
    with group((-0.19, -0.01, 0.990), (0, 0, 0.06)):
        toolbox()
    for i, c in enumerate(("MAT_RvPaintCream", RED, GRY)):
        turn([(0, 0), (0.050, 0), (0.050, 0.13), (0.053, 0.133), (0.045, 0.133), (0.045, 0.115), (0, 0.115)], c, (0.20 + 0.115 * i, 0.06 - 0.05 * (i % 2), 0.990), segs=16)
    for i in range(5):
        cyl(0.004, 0.17, (0.20 + 0.012 * (i - 2), 0.06 + 0.010 * (i % 3), 1.18), (STL, "MAT_FnBakelite")[i % 2], (0.10 * (i - 2), 0.08 * (i - 2), 0), 6)
    with group((-0.12, -0.03, 0.630), (0, 0, 0.4)):
        solid([rrect(0.34, 0.15, 0.0, 0.03), rrect(0.34, 0.15, 0.11, 0.03), rrect(0.30, 0.11, 0.13, 0.03)], GRN)
        pipe([(-0.09, 0, 0.12), (-0.08, 0, 0.17), (0.08, 0, 0.17), (0.09, 0, 0.12)], 0.007, STL, 0.02, 8)
    for i in range(3):
        with group((0.26 + 0.012 * i, 0.0, 0.645 + 0.030 * i)):
            ring(0.095, 0.014, (0, 0, 0), ("MAT_FnRubber", RED, "MAT_FnRubber")[i], a=22, b=6)
    # Plafó interior amb claus penjades per mida
    for i in range(8):
        l = 0.12 + 0.018 * i
        with group((-0.38 + 0.108 * i, d / 2 - 0.022, 1.72 - l / 2 - 0.03), (pi / 2, pi / 2, 0)):
            spanner(l)
        cyl(0.004, 0.03, (-0.38 + 0.108 * i, d / 2 - 0.028, 1.715), STL, X90, 6)
    with group((-0.10, d / 2 - 0.022, 1.34), (pi / 2, 0, 0)):
        hammer()
    for hinge, op in ((-1, 1.95), (1, 1.60)):
        door(hinge * w / 4, -d / 2 - 0.002, h / 2 + 0.045, w / 2 - 0.006, h - 0.13, m, hinge, op)
    merge({"MAT_FnRed": RED, "MAT_FnChrome": STL, "MAT_FnBlack": RUB})


def saw(l=0.52):
    prism([(-l / 2, -0.030), (l * 0.3, -0.055), (l * 0.3, 0.055), (-l / 2, 0.022)], "z", 0.002, 0.0045, STL)
    prism([(l * 0.27, -0.060), (l * 0.46, -0.075), (l * 0.53, -0.03), (l * 0.50, 0.05), (l * 0.38, 0.068), (l * 0.27, 0.058), (l * 0.34, 0.028), (l * 0.44, 0.022), (l * 0.455, -0.03), (l * 0.35, -0.032)], "z", 0.0, 0.022, OAK)


def tool_board():
    """Tauler d'eines de paret amb prestatgeta; z = 0 al centre."""
    box((1.60, 0.022, 0.92), (0, -0.011, 0), PLY, 0.002)
    for s in (-1, 1):
        box((1.66, 0.034, 0.045), (0, -0.0175, s * 0.462), PINE, 0.004)
        box((0.045, 0.032, 0.88), (s * 0.807, -0.0165, 0), PINE, 0.004)
    def hang(x, z, ang=0.0):
        return group((x, -0.026, z), (pi / 2, ang, 0))
    def pegs(*q):
        for x, z in q:
            cyl(0.004, 0.05, (x, -0.044, z), STL, X90, 6)
    with hang(-0.42, 0.30, 0.04):
        saw(0.56)
    pegs((-0.24, 0.345), (-0.60, 0.33))
    with hang(-0.60, 0.02, pi / 2):
        hammer()
    with hang(-0.44, 0.02, pi / 2 + 0.06):
        hammer()
    pegs((-0.635, 0.165), (-0.565, 0.165), (-0.475, 0.165), (-0.405, 0.165))
    for i in range(7):
        l = 0.28 - 0.025 * i
        with hang(-0.26 + 0.075 * i, 0.16 - l / 2, pi / 2):
            spanner(l)
        pegs((-0.26 + 0.075 * i, 0.165),)
    # Tornavisos, alicates i arc de serra
    for i in range(6):
        x = 0.36 + 0.062 * i
        turn([(0, 0), (0.012, 0), (0.014, 0.02), (0.012, 0.06), (0.014, 0.075), (0.008, 0.085), (0, 0.085)], (RED, "MAT_RvPlasticYellow", "MAT_FnBakelite")[i % 3], (x, -0.050, 0.10), segs=10)
        cyl(0.0035, 0.10 + 0.012 * i, (x, -0.050, 0.105 - (0.10 + 0.012 * i) / 2), STL, segs=6)
    box((0.42, 0.050, 0.014), (0.515, -0.045, 0.088), PINE, 0.002)
    pipe([(0.16, -0.040, 0.28), (0.16, -0.040, 0.38), (0.52, -0.040, 0.38), (0.52, -0.040, 0.28)], 0.008, STL, 0.03, 8)
    box((0.40, 0.003, 0.016), (0.34, -0.040, 0.284), STL, 0.0)
    pipe([(0.52, -0.040, 0.30), (0.60, -0.040, 0.31), (0.61, -0.040, 0.22)], 0.012, OAK, 0.03, 10)
    pegs((0.34, 0.368),)
    for s in (-1, 1):
        pipe([(0.715 + s * 0.004, -0.038, 0.40), (0.715 - s * 0.012, -0.038, 0.33), (0.715 + s * 0.034, -0.038, 0.24), (0.715 + s * 0.022, -0.038, 0.17)], 0.008, (RED, RED)[s > 0], 0.03, 8, 4, 0.007)
    pegs((0.715, 0.300),)
    # Prestatgeta amb pots i un rotlle de filferro
    box((1.50, 0.16, 0.022), (0, -0.100, -0.30), PINE, 0.003)
    for x in (-0.60, 0, 0.60):
        prism([(-0.022, -0.311), (-0.15, -0.311), (-0.022, -0.42)], "x", x - 0.009, x + 0.009, PINE)
    for i in range(6):
        x = -0.65 + 0.115 * i
        turn([(0, 0), (0.038, 0), (0.040, 0.004), (0.040, 0.085), (0.034, 0.095), (0, 0.095)], "MAT_FnGlassClear", (x, -0.105, -0.289), segs=14)
        cyl(0.033, 0.045, (x, -0.105, -0.262), (RST, STL, BRS)[i % 3], segs=12)
        cyl(0.036, 0.016, (x, -0.105, -0.187), RED, segs=14)
    turn([(0, 0), (0.055, 0), (0.055, 0.12), (0.058, 0.123), (0.050, 0.123), (0.050, 0.10), (0, 0.10)], "MAT_RvPaintCream", (0.16, -0.10, -0.289), segs=18)
    for i in range(4):
        box((0.018, 0.010, 0.16), (0.14 + 0.014 * i, -0.10 + 0.012 * (i % 2), -0.13), OAK, 0.002, (0.08 * (i - 1), 0.12 * (i - 1.5), 0))
    for i in range(4):
        ring(0.052 + 0.003 * (i % 2), 0.007, (0.42, -0.10, -0.281 + 0.013 * i), "MAT_FnCopper", a=20, b=6)
    with group((0.62, -0.105, -0.289)):
        turn([(0, 0), (0.030, 0), (0.030, 0.06), (0.018, 0.075), (0, 0.075)], "MAT_FnOilCan", segs=14)
        pipe([(0, 0, 0.07), (0.01, 0, 0.12), (0.06, 0, 0.17)], 0.006, "MAT_FnOilCan", 0.03, 8, 4, 0.003)


def extractor_fan():
    """Extractor de paret amb reixa i motor; z = 0 al centre."""
    r = 0.30
    n = 32
    sq = []
    for i in range(n):
        a = tau * i / n
        k = 0.385 / max(abs(cos(a)), abs(sin(a)))
        sq.append((k * cos(a), k * sin(a)))
    ci = [(r * 1.03 * cos(tau * i / n), r * 1.03 * sin(tau * i / n)) for i in range(n)]
    solid([[(u, 0.0, v) for u, v in sq], [(u, -0.030, v) for u, v in sq], [(u, -0.045, v) for u, v in ci], [(u, -0.13, v) for u, v in ci], [(u * 0.975, -0.13, v * 0.975) for u, v in ci], [(u * 0.975, 0.0, v * 0.975) for u, v in ci], [(u, 0.0, v) for u, v in sq]], GRN, 25)
    cyl(r, 0.006, (0, -0.006, 0), SHADOW, X90, 32)
    bolts([(sx * 0.345, -0.034, sz * 0.345) for sx in (-1, 1) for sz in (-1, 1)], 0.012, "y", RST)
    for i in range(5):
        a = tau * i / 5
        with group((0, -0.065, 0), (0, a, 0)):
            solid([[(-0.035 - 0.055 * t + u * (0.07 + 0.10 * t), (0.028 - 0.056 * u) * (1 - 0.35 * t) + th, 0.05 + 0.235 * t) for u, th in ((0, 0), (0.5, -0.004), (1, 0), (1, 0.003), (0.5, 0.0), (0, 0.003))] for t in (0, 0.35, 0.7, 1.0)], GALV, 50)
    turn([(0, 0), (0.060, 0), (0.060, 0.035), (0.045, 0.050), (0, 0.055)], GRY, (0, -0.045, 0), X90, 22)
    turn([(0, 0), (0.072, 0), (0.078, 0.01), (0.078, 0.13), (0.060, 0.155), (0, 0.16)], GRY, (0, -0.115, 0), X90, 24)
    for i in range(3):
        a = tau * i / 3 + pi / 2
        bar((0.06 * cos(a), -0.128, 0.06 * sin(a)), (0.302 * cos(a), -0.120, 0.302 * sin(a)), 0.022, 0.008, GRN, 0.0)
    for q in (0.13, 0.18, 0.23, 0.28):
        ring(q, 0.003, (0, -0.136, 0), STL, X90, 32, 5)
    rods([((0.075 * cos(a), -0.138, 0.075 * sin(a)), (0.300 * cos(a), -0.138, 0.300 * sin(a)), 0.005) for a in [tau * i / 12 + 0.13 for i in range(12)]], STL)
    pipe([(0.0, -0.24, -0.077), (0.0, -0.22, -0.20), (0.06, -0.12, -0.33), (0.10, -0.045, -0.36)], 0.008, RUB, 0.06, 8)


def siren():
    """Sirena de motor sobre suport de paret; z = 0 al centre."""
    box((0.20, 0.014, 0.34), (0, -0.007, 0), IRON, 0.003)
    bolts([(sx * 0.075, -0.016, sz * 0.14) for sx in (-1, 1) for sz in (-1, 1)], 0.011, "y", RST)
    bar((0, -0.010, -0.09), (0, -0.33, -0.09), 0.07, 0.014, IRON)
    bar((0, -0.012, -0.155), (0, -0.25, -0.092), 0.012, 0.03, IRON)
    with group((0, -0.24, 0.04), (0, 0, 0)):
        turn([(0, -0.13), (0.055, -0.13), (0.070, -0.115), (0.070, 0.02), (0.080, 0.03), (0.135, 0.035), (0.140, 0.040), (0.140, 0.120), (0.135, 0.125), (0.10, 0.14), (0.05, 0.155), (0, 0.16)], RED, rot=(0, 0, 0), segs=34, angle=32)
        for i in range(14):
            with group((0, 0, 0.080), (0, 0, tau * i / 14)):
                box((0.006, 0.030, 0.058), (0.1390, 0, 0), SHADOW, 0.0)
                box((0.012, 0.007, 0.068), (0.1400, 0.031, 0), RED, 0.0)
        turn([(0.10, 0.17), (0.20, 0.150), (0.205, 0.155), (0.12, 0.215), (0.03, 0.232), (0, 0.232), (0, 0.17), (0.10, 0.17)], RED, segs=32, angle=40)
        for i in range(3):
            cyl(0.006, 0.06, (0.09 * cos(tau * i / 3), 0.09 * sin(tau * i / 3), 0.165), STL, segs=8)
        for i in range(8):
            with group((0, 0, -0.045), (0, 0, tau * i / 8)):
                box((0.012, 0.012, 0.10), (0.069, 0, 0), RED, 0.0)
    pipe([(0.0, -0.18, -0.06), (0.05, -0.12, -0.03), (0.055, -0.030, -0.06), (0.055, -0.024, -0.17)], 0.008, RUB, 0.04, 8)


def time_clock():
    """Rellotge de fitxar de fusta amb els casellers de targetes; z = 0 al centre."""
    x0 = -0.28
    box((0.36, 0.20, 0.62), (x0, -0.10, 0), WAL, 0.008)
    prism([(x0 - 0.20, 0.309), (x0 + 0.20, 0.309), (x0 + 0.20, 0.335), (x0 + 0.13, 0.37), (x0 + 0.07, 0.385), (x0 - 0.07, 0.385), (x0 - 0.13, 0.37), (x0 - 0.20, 0.335)], "y", -0.215, -0.001, WAL)
    box((0.39, 0.215, 0.035), (x0, -0.1085, -0.322), WAL, 0.006)
    turn([(0.125, 0), (0.150, 0), (0.150, 0.012), (0.138, 0.024), (0.125, 0.018), (0.125, 0)], BRS, (x0, -0.198, 0.135), X90, 34)
    cyl(0.127, 0.006, (x0, -0.199, 0.135), "MAT_FnPaperOld", X90, 32)
    for i in range(12):
        a = tau * i / 12
        box((0.007 if i % 3 else 0.012, 0.002, 0.022 if i % 3 else 0.030), (x0 + 0.103 * sin(a), -0.2030, 0.135 + 0.103 * cos(a)), "MAT_FnInk", 0.0, (0, a, 0))
    for a, l, w in ((-0.95, 0.060, 0.010), (0.75, 0.090, 0.006)):
        with group((x0, -0.2065, 0.135), (0, a, 0)):
            box((w, 0.002, l), (0, 0, l * 0.42), "MAT_FnInk", 0.0)
    cyl(0.007, 0.008, (x0, -0.207, 0.135), BRS, X90, 12)
    box((0.27, 0.045, 0.17), (x0, -0.215, -0.13), CAST, 0.012)
    box((0.10, 0.030, 0.012), (x0, -0.232, -0.042), SHADOW, 0.0)
    box((0.082, 0.002, 0.07), (x0, -0.226, -0.030), "MAT_FnPaper", 0.0, (0.10, 0, 0))
    box((0.16, 0.004, 0.045), (x0, -0.2385, -0.10), BRS, 0.001)
    pipe([(x0 + 0.13, -0.215, -0.15), (x0 + 0.165, -0.225, -0.15), (x0 + 0.165, -0.30, -0.12)], 0.008, STL, 0.02, 8)
    ball(0.017, (x0 + 0.165, -0.306, -0.118), "MAT_FnBakelite", segs=12)
    # Caseller
    cx, w, h = 0.24, 0.46, 0.80
    box((w, 0.012, h), (cx, -0.006, 0), WAL, 0.0)
    for s in (-1, 0, 1):
        box((0.018, 0.075, h - 0.002), (cx + s * (w / 2 - 0.009), -0.0385, 0), WAL, 0.002)
    for s in (-1, 1):
        box((w + 0.02, 0.080, 0.020), (cx, -0.040, s * (h / 2 + 0.008)), WAL, 0.003)
    rng = random.Random(4)
    for c in (-1, 1):
        for i in range(12):
            z = -h / 2 + 0.030 + 0.062 * i
            box((0.200, 0.046, 0.004), (cx + c * 0.110, -0.034, z), WAL, 0.0, (0.55, 0, 0))
            box((0.200, 0.004, 0.022), (cx + c * 0.110, -0.056, z + 0.006), BRS, 0.0)
            if rng.random() < 0.72:
                box((0.088, 0.0015, 0.105), (cx + c * 0.110 + rng.uniform(-0.03, 0.03), -0.040, z + 0.050), ("MAT_FnPaper", "MAT_FnFolder")[rng.random() < 0.3], 0.0, (0.32, rng.uniform(-0.08, 0.08), 0))


def dish_antenna():
    """Antena parabòlica de 2,6 m sobre pedestal, mirant al davant i amunt."""
    for i in range(3):
        a = tau * i / 3 - pi / 2
        bar((0.95 * cos(a), 0.95 * sin(a), 0.07), (0.10 * cos(a), 0.10 * sin(a), 0.07), 0.12, 0.10, IRON)
        bar((0.85 * cos(a), 0.85 * sin(a), 0.12), (0.09 * cos(a), 0.09 * sin(a), 0.95), 0.05, 0.05, GRY)
        box((0.26, 0.26, 0.10), (0.92 * cos(a), 0.92 * sin(a), 0.05), "MAT_RvConcrete", 0.012, (0, 0, a))
    cyl(0.11, 1.45, (0, 0, 0.77), GRY, segs=24)
    turn([(0, 0), (0.17, 0), (0.17, 0.05), (0.14, 0.07), (0.14, 0.16), (0, 0.16)], GRY, (0, 0, 1.45), segs=26, angle=30)
    for s in (-1, 1):
        prism([(-0.20, 1.60), (0.16, 1.60), (0.12, 2.05), (0.04, 2.13), (-0.08, 2.13), (-0.14, 2.05)], "x", s * 0.17 - 0.012, s * 0.17 + 0.012, GRY)
    cyl(0.035, 0.44, (0, -0.02, 2.02), STL, Y90, 16)
    r, f = 1.30, 0.95
    with group((0, -0.02, 2.02), (pi / 2 - 0.60, 0, 0)):
        off = 0.24
        dish = lambda q: q * q / (4 * f) + off
        front = [(r * i / 9, dish(r * i / 9)) for i in range(10)]
        turn([(0, off - 0.014)] + [(q, z - 0.014) for q, z in front[1:]] + [(r + 0.018, dish(r) - 0.010), (r + 0.018, dish(r) + 0.012), (r - 0.004, dish(r) + 0.006)] + front[::-1][1:], "MAT_RvPaintWhite", segs=48, angle=50)
        for i in range(12):
            a = tau * i / 12
            pts = [(0.22, 0.10), (0.70, 0.225), (r - 0.02, dish(r) - 0.05)]
            pipe([(q * cos(a), q * sin(a), z) for q, z in pts], 0.016, GALV, 0.1, 6, 3)
            rods([((q * cos(a), q * sin(a), zz), (q * cos(a), q * sin(a), dish(q) - 0.008), 0.016) for q, zz in ((0.70, 0.215), (r - 0.05, dish(r) - 0.07))], GALV)
        ring(0.72, 0.013, (0, 0, 0.222), GALV, a=36, b=6)
        turn([(0, 0.02), (0.20, 0.02), (0.24, 0.06), (0.24, 0.15), (0.16, 0.20), (0.12, off), (0, off)], GRY, segs=26, angle=30)
        box((0.29, 0.20, 0.16), (0, 0, 0.0), GRY, 0.012)
        # Alimentador
        for i in range(3):
            a = tau * i / 3 + pi / 6
            pipe([(1.12 * cos(a), 1.12 * sin(a), dish(1.12) - 0.004), (0.07 * cos(a), 0.07 * sin(a), off + f - 0.02)], 0.014, GALV, 0, 8, 1)
        turn([(0, -0.10), (0.085, -0.10), (0.05, -0.03), (0.05, 0.02), (0.085, 0.03), (0.085, 0.19), (0.06, 0.21), (0, 0.21)], GRY, (0, 0, off + f), segs=22, angle=30)
        cyl(0.075, 0.004, (0, 0, off + f - 0.1005), SHADOW, segs=20)
    box((0.30, 0.18, 0.40), (0, 0.19, 0.95), GRY, 0.012)
    pipe([(0.0, 0.20, 1.14), (0.0, 0.26, 1.35), (0.0, 0.32, 1.80), (0.0, 0.14, 2.10)], 0.014, RUB, 0.10, 8)
    # Husillo d'elevació
    pipe([(0.0, 0.14, 1.62), (0.0, 0.44, 1.92)], 0.026, STL, 0, 12, 1)
    pipe([(0.0, 0.44, 1.92), (0.0, 0.30, 2.16)], 0.018, STL, 0, 10, 1)


def pylon():
    """Torre elèctrica de gelosia de 9 m amb tres creuetes i aïlladors."""
    H, b, t = 8.6, 0.78, 0.20
    k = lambda z: b + (t - b) * min(1.0, z / 6.8) ** 0.9
    cs = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
    at = lambda c, z: (c[0] * k(z), c[1] * k(z), z)
    lv = [0.20, 1.35, 2.45, 3.45, 4.35, 5.15, 5.85, 6.45, 6.95, 7.45, 7.95]
    legs, thin = [], []
    for c in cs:
        box((0.42, 0.42, 0.24), (c[0] * b, c[1] * b, 0.12), "MAT_RvConcrete", 0.02)
        legs += [(at(c, z0), at(c, z1 + 0.01), 0.075) for z0, z1 in zip(lv, lv[1:])] + [(at(c, 7.95), (0, 0, H), 0.055)]
    for i in range(4):
        c, d = cs[i], cs[(i + 1) % 4]
        for n, (z0, z1) in enumerate(zip(lv, lv[1:])):
            thin += [(at(c, z0), at(d, z1), 0.036), (at(d, z0), at(c, z1), 0.036)]
            thin.append((at(c, z1), at(d, z1), 0.040))
    arms = []
    for z, l in ((6.45, 1.55), (7.20, 1.20), (7.95, 0.90)):
        for s in (-1, 1):
            q = k(z)
            tip = (s * l, 0, z + 0.05)
            for sy in (-1, 1):
                arms += [((s * q, sy * q, z), tip, 0.050), ((s * q, sy * q, z + 0.45 if z < 7.9 else z + 0.28), tip, 0.040)]
                m0 = tuple((p + r) / 2 for p, r in zip((s * q, sy * q, z), tip))
                m1 = tuple((p + r) / 2 for p, r in zip((s * q, sy * q, z + 0.45 if z < 7.9 else z + 0.28), tip))
                arms += [(m0, m1, 0.026), ((s * q, sy * q, z), m1, 0.026)]
            # Cadena d'aïlladors
            prof = [(0, 0)]
            for j in range(5):
                zz = -0.10 - 0.085 * j
                prof += [(0.018, zz + 0.04), (0.030, zz + 0.030), (0.080, zz + 0.004), (0.082, zz - 0.004), (0.030, zz - 0.008), (0.018, zz - 0.020)]
            turn(prof + [(0.014, -0.52), (0, -0.52)], "MAT_FnGlaze", (tip[0], 0, tip[2] - 0.03), segs=14, angle=45)
            cyl(0.020, 0.30, (tip[0], 0, tip[2] - 0.565), STL, X90, 8)
    rods(legs, GALV)
    rods(thin, GALV)
    rods(arms, GALV)
    # Graons d'escalada, anell antiescalada i cartell
    c = cs[0]
    rods([((at(c, z)[0], at(c, z)[1], z), (at(c, z)[0] - 0.15, at(c, z)[1], z), 0.018) for z in [2.7 + 0.32 * i for i in range(14)]], RST)
    q = k(2.45) + 0.16
    ringp = [(-q, -q, 2.45), (q, -q, 2.45), (q, q, 2.45), (-q, q, 2.45)]
    for dz, e in ((0.0, 0.0), (0.12, 0.08), (0.24, 0.16)):
        pp = [(x * (1 + e), y * (1 + e), z + dz) for x, y, z in ringp]
        rods([(pp[i], pp[(i + 1) % 4], 0.012) for i in range(4)], RST)
    rods([((cx * k(2.45), cy * k(2.45), 2.45), (cx * q * 1.18, cy * q * 1.18, 2.71), 0.030) for cx, cy in cs], GALV)
    y = -k(1.95)
    box((0.42, 0.010, 0.52), (0, y - 0.034, 1.93), STL, 0.0)
    rods([((-k(1.80), -k(1.80) - 0.006, 1.80), (k(1.80), -k(1.80) - 0.006, 1.80), 0.032), ((-k(2.06), -k(2.06) - 0.006, 2.06), (k(2.06), -k(2.06) - 0.006, 2.06), 0.032)], GALV)
    picture(0.40, 0.50, (0, y - 0.0415, 1.93), "MAT_RvTex_ind_alta_tension")


def platform_trolley():
    """Carro de càrrega de plataforma amb sacs i una caixa."""
    w, l = 0.72, 1.25
    for s in (-1, 1):
        box((0.045, l, 0.065), (s * (w / 2 - 0.03), 0, 0.265), ORG, 0.004)
        box((w - 0.10, 0.045, 0.060), (0, s * (l / 2 - 0.03), 0.265), ORG, 0.004)
        tyre(0.115, 0.045, (s * 0.27, 0.42, 0.115), rim=GRY)
        for q in (-1, 1):
            box((0.006, 0.075, 0.14), (s * 0.27 + q * 0.034, 0.42, 0.165), STL, 0.001)
        with group((s * 0.27, -0.42, 0), (0, 0, 0.5 * s + 0.2)):
            tyre(0.100, 0.042, (0, 0.045, 0.100), rim=GRY)
            for q in (-1, 1):
                bar((q * 0.032, 0.045, 0.095), (q * 0.030, 0.0, 0.215), 0.05, 0.005, STL, 0.0)
            box((0.080, 0.080, 0.022), (0, 0, 0.223), STL, 0.002)
    for i in range(5):
        box((0.139, l - 0.01, 0.026), (-0.288 + 0.144 * i, 0, 0.3095), PINE, 0.003)
    pipe([(-0.31, 0.585, 0.24), (-0.31, 0.60, 0.95), (-0.31, 0.72, 1.06), (0.31, 0.72, 1.06), (0.31, 0.60, 0.95), (0.31, 0.585, 0.24)], 0.016, ORG, 0.07, 12)
    for z in (0.55, 0.80):
        cyl(0.011, 0.62, (0, 0.592, z), ORG, Y90, 8)
    for i, (y, z, r) in enumerate(((0.30, 0.3225, 0.04), (0.30, 0.4725, -0.06), (0.29, 0.6225, 0.05))):
        cloth_sack((0.42, 0.62, 0.17), (0.0, y, z), "MAT_RvBurlap", pi / 2 + r, i + 5, 0.3)
    with group((0.02, -0.33, 0.3225), (0, 0, 0.10)):
        for k in range(3):
            for s in (-1, 1):
                box((0.54, 0.018, 0.092), (0, s * 0.19, 0.050 + 0.105 * k), "MAT_RvWoodGrey", 0.003)
                box((0.018, 0.362, 0.092), (s * 0.261, 0, 0.050 + 0.105 * k), "MAT_RvWoodGrey", 0.003)
        for sx in (-1, 1):
            for sy in (-1, 1):
                box((0.034, 0.034, 0.29), (sx * 0.235, sy * 0.164, 0.150), "MAT_RvWoodGrey", 0.002)
        box((0.50, 0.36, 0.014), (0, 0, 0.012), "MAT_RvWoodGrey", 0.0)
        with group((-0.02, 0.02, 0.020), (0, 0, 0.3)):
            motor((0, 0, 0), 0.105, 0.30, GRN)
        pipe([(0.10, -0.10, 0.05), (0.18, 0.05, 0.12), (0.12, 0.12, 0.22), (0.02, 0.10, 0.27)], 0.012, RUB, 0.08, 8)


ASSETS = {
    "RV_VentDuct": (duct, "Conducte de ventilació rectangular de 2 m amb reixeta, eix X", "sostre", ["fàbrica", "búnker", "hospital", "soterrani"]),
    "RV_ToolCabinetOpen": (tool_cabinet, "Armari d'eines obert, amb un calaix estirat", "terra", ["taller", "fàbrica", "búnker"]),
    "RV_ToolBoard": (tool_board, "Tauler d'eines de paret amb prestatgeta", "paret", ["taller", "fàbrica", "garatge"]),
    "RV_ExtractorFan": (extractor_fan, "Extractor industrial amb reixa i motor", "paret", ["fàbrica", "taller", "cuina", "búnker"]),
    "RV_Siren": (siren, "Sirena de motor sobre suport", "paret", ["fàbrica", "búnker", "poble", "exterior"]),
    "RV_TimeClock": (time_clock, "Rellotge de fitxar amb caseller de targetes", "paret", ["fàbrica", "oficina", "ajuntament"]),
    "RV_DishAntenna": (dish_antenna, "Antena parabòlica de 2,6 m sobre pedestal", "terra", ["exterior", "terrat", "búnker", "militar"]),
    "RV_PowerPylon": (pylon, "Torre elèctrica de gelosia (8,6 m) amb aïlladors", "terra", ["exterior", "carretera", "camp", "energia"]),
    "RV_PlatformTrolley": (platform_trolley, "Carro de plataforma amb sacs i caixa", "terra", ["magatzem", "moll", "fàbrica", "mercat"]),
}
