"""Equipament de magatzem i passadís de l'Hospital Central (BH_*)."""
import random
from math import cos, pi, radians, sin, tau

from furn_lib import (add, bar, bottle, box, carton, cushion, cyl, group, label, loft, pipe, pull, sheet, turn)

WHT, GRN, GRY, BLK = "MAT_FnEnamel", "MAT_FnEnamelGreen", "MAT_FnEnamelGrey", "MAT_FnBlack"
CHR, STL, RUB, PINE, IRON = "MAT_FnChrome", "MAT_FnSteel", "MAT_FnRubber", "MAT_FnPine", "MAT_FnIron"


def locker():
    """Taquilla doble de xapa: reixetes, cadenat i una porta mal tancada."""
    w, d, h = 0.92, 0.48, 1.76
    for s in (-1, 1):
        for q in (-1, 1):
            box((0.040, 0.040, 0.12), (s * 0.42, q * 0.19, 0.06), BLK, 0.003)
    for x in (-w / 2 + 0.008, 0.0, w / 2 - 0.008):
        box((0.016, d, h), (x, 0.015, 0.115 + h / 2), GRN, 0.003)
    for z in (0.122, 0.115 + h - 0.008):
        box((w - 0.026, d - 0.003, 0.016), (0, 0.015, z), GRN, 0.0)
    box((w - 0.026, 0.006, h - 0.02), (0, d / 2 + 0.008, 0.115 + h / 2), GRN, 0.0)
    box((w + 0.02, d + 0.03, 0.022), (0, 0.004, 0.115 + h + 0.006), GRN, 0.006)
    for s in (-1, 1):
        hx = s * (w / 2 - 0.012)
        ajar = radians(7) if s > 0 else 0.0
        with group((hx, -0.238, 0), (0, 0, ajar)):
            x = -s * 0.215
            box((0.428, 0.018, h - 0.045), (x, 0, 0.115 + h / 2), GRN, 0.004)
            for z0 in (1.70, 0.36):
                for i in range(6):
                    with group((x, -0.010, z0 - 0.026 * i), (0.55, 0, 0)):
                        box((0.20, 0.014, 0.0035), (0, 0, 0), GRN, 0.0)
                    box((0.20, 0.003, 0.010), (x, -0.0085, z0 - 0.011 - 0.026 * i), BLK, 0.0)
            label(x, -0.009, 1.49, 0.075, 0.030)
            hxx = x - s * 0.165
            box((0.036, 0.006, 0.15), (hxx, -0.010, 1.03), STL, 0.002)
            pipe([(hxx, -0.010, 1.075), (hxx, -0.034, 1.065), (hxx, -0.034, 0.995), (hxx, -0.010, 0.985)], 0.006, CHR, 0.012, 8)
            for z in (0.32, 1.70):
                cyl(0.006, 0.07, (s * 0.004, -0.006, z), STL, segs=8)
    with group((-0.050, -0.283, 0.985), (0.10, 0, 0.1)):
        box((0.034, 0.014, 0.030), (0, 0, -0.020), "MAT_FnBrass", 0.004)
        pipe([(-0.011, 0, -0.006), (-0.011, 0, 0.022), (0.011, 0, 0.022), (0.011, 0, -0.006)], 0.0030, CHR, 0.011, 7)


def shelf_unit():
    """Prestatgeria d'acer ranurat amb caixes, flascons, mantes i carpetes."""
    w, d, h = 1.96, 0.48, 2.10
    for s in (-1, 1):
        for q in (-1, 1):
            x, y = s * (w / 2 - 0.002), q * (d / 2 - 0.002)
            box((0.003, 0.042, h - 0.003), (x, y - q * 0.019, h / 2 + 0.0015), GRY, 0.0)
            box((0.042, 0.003, h - 0.003), (x - s * 0.0225, y + q * 0.0005, h / 2 + 0.0015), GRY, 0.0)
            box((0.055, 0.055, 0.006), (x - s * 0.014, y - q * 0.014, 0.003), BLK, 0.0)
        bar((s * (w / 2 - 0.006), -d / 2 + 0.03, 0.25), (s * (w / 2 - 0.006), d / 2 - 0.03, 1.10), 0.004, 0.022, GRY, 0.0)
        bar((s * (w / 2 - 0.010), d / 2 - 0.03, 1.10), (s * (w / 2 - 0.010), -d / 2 + 0.03, 1.95), 0.004, 0.022, GRY, 0.0)
    bar((-w / 2 + 0.04, d / 2 - 0.008, 0.20), (w / 2 - 0.04, d / 2 - 0.008, 1.95), 0.022, 0.003, GRY, 0.0)
    bar((w / 2 - 0.04, d / 2 - 0.012, 0.20), (-w / 2 + 0.04, d / 2 - 0.012, 1.95), 0.022, 0.003, GRY, 0.0)
    levels = (0.14, 0.58, 1.02, 1.46, 1.90)
    for z in levels:
        box((w - 0.012, d - 0.012, 0.004), (0, 0, z), GRY, 0.0)
        for q in (-1, 1):
            box((w - 0.012, 0.003, 0.036), (0, q * (d / 2 - 0.008), z - 0.015), GRY, 0.0)
    top = [z + 0.0025 for z in levels]
    carton((0.46, 0.36, 0.32), (-0.68, 0.01, top[0]), 0.05, seed=1)
    carton((0.40, 0.34, 0.26), (-0.18, 0.0, top[0]), -0.06, seed=2)
    turn([(0, 0), (0.125, 0), (0.130, 0.01), (0.130, 0.285), (0.120, 0.300), (0.05, 0.305), (0.045, 0.33), (0, 0.33)], "MAT_FnEnamelBlue", (0.28, 0.0, top[0]), segs=26)
    turn([(0, 0), (0.125, 0), (0.130, 0.01), (0.130, 0.285), (0.120, 0.300), (0.05, 0.305), (0.045, 0.33), (0, 0.33)], WHT, (0.62, 0.02, top[0]), segs=26)
    for i in range(4):
        cushion((0.46, 0.34, 0.075), (-0.66, 0.0, top[1] + 0.036 + 0.070 * i), ("MAT_FnBlanketWard", "MAT_FnSheet")[i % 2], 0.08, r=0.032, wrinkle=0.006, n=8, seed=i)
    rng = random.Random(4)
    for i in range(8):
        bottle(-0.27 + 0.085 * i, 0.06 * (-1) ** i, top[1], 0.034, rng.uniform(0.20, 0.26), ("MAT_FnGlassAmber", "MAT_FnGlassClear")[i % 2], BLK)
    carton((0.34, 0.32, 0.24), (0.72, 0.0, top[1]), 0.08, seed=5)
    carton((0.38, 0.32, 0.30), (-0.70, 0.0, top[2]), -0.05, open_=True, seed=6)
    x = -0.42
    for i in range(11):
        t = rng.uniform(0.045, 0.065)
        with group((x + t / 2, -0.02, top[2])):
            box((t - 0.002, 0.28, 0.31), (0, 0, 0.156), ("MAT_FnBookTan", BLK, "MAT_FnEnamelBlue")[i % 3], 0.003)
            box((t * 0.62, 0.002, 0.10), (0, -0.1412, 0.21), "MAT_FnPaper", 0.0)
        x += t
    turn([(0, 0), (0.10, 0), (0.17, 0.09), (0.175, 0.094), (0.155, 0.09), (0.09, 0.008), (0, 0.008)], STL, (0.42, 0.0, top[2]), segs=28)
    box((0.30, 0.24, 0.16), (0.76, 0.0, top[2] + 0.081), STL, 0.014, segs=3)
    pull(0.76, -0.119, top[2] + 0.09, 0.10, mat=STL)
    carton((0.44, 0.36, 0.28), (-0.62, 0.0, top[3]), 0.04, seed=9)
    for i in range(3):
        box((0.30, 0.22, 0.085), (-0.12 + 0.01 * i, 0.0, top[3] + 0.043 + 0.0865 * i), ("MAT_FnPaper", "MAT_FnEnamelBlue", "MAT_FnPaper")[i], 0.003, (0, 0, 0.06 * (i - 1)))
    for i in range(5):
        with group((0.30 + 0.088 * i, 0.0, top[3] + 0.0435), (pi / 2, 0, 0)):
            turn([(0.018, -0.16), (0.042, -0.16), (0.042, 0.16), (0.018, 0.16), (0.018, -0.16)], "MAT_FnSheet", segs=18)
    carton((0.40, 0.34, 0.22), (-0.55, 0.0, top[4]), 0.10, seed=12)
    carton((0.52, 0.36, 0.25), (0.42, 0.0, top[4]), -0.07, seed=13)


def crate_body(w, d, h, lid=True, seed=0, z0=0.0):
    """Caixa de transport de taulons amb reforços, claus i llistons d'elevació."""
    rng = random.Random(seed)
    n = 4
    ph = (h - 0.07) / n
    for s in (-1, 1):
        box((w * 0.96, 0.080, 0.060), (0, s * (d / 2 - 0.10), z0 + 0.030), PINE, 0.004)
        for i in range(n):
            z = z0 + 0.065 + ph * (i + 0.5)
            box((w, 0.020, ph - 0.005), (0, s * (d / 2 - 0.030), z), PINE, 0.003, (0, rng.uniform(-0.003, 0.003), 0))
            box((0.020, d - 0.082, ph - 0.005), (s * (w / 2 - 0.030), 0, z), PINE, 0.003)
        for x in (-w / 2 + 0.050, w / 2 - 0.050):
            box((0.085, 0.020, h - 0.062), (x, s * (d / 2 - 0.0095), z0 + 0.064 + (h - 0.062) / 2), PINE, 0.004)
            for i in range(n):
                cyl(0.0055, 0.003, (x, s * (d / 2 + 0.0008), z0 + 0.065 + ph * (i + 0.5)), IRON, (pi / 2, 0, 0), 8)
        bar((-w / 2 + 0.10, s * (d / 2 - 0.011), z0 + 0.11), (w / 2 - 0.10, s * (d / 2 - 0.011), z0 + h - 0.05), 0.018, 0.075, PINE, 0.003)
        for y in (-d / 2 + 0.085, d / 2 - 0.085):
            box((0.020, 0.080, h - 0.064), (s * (w / 2 - 0.0095), y, z0 + 0.064 + (h - 0.064) / 2), PINE, 0.004)
        pipe([(s * (w / 2 - 0.018), -0.10, z0 + h * 0.62), (s * (w / 2 + 0.020), -0.08, z0 + h * 0.50), (s * (w / 2 + 0.020), 0.08, z0 + h * 0.50), (s * (w / 2 - 0.018), 0.10, z0 + h * 0.62)], 0.0095, "MAT_FnRush", 0.05, 8)
    if lid:
        k = 5
        pw = (d - 0.006) / k
        for i in range(k):
            box((w + 0.012, pw - 0.005, 0.020), (rng.uniform(-0.004, 0.004), -d / 2 + 0.003 + pw * (i + 0.5), z0 + h + 0.0125), PINE, 0.003)
        for s in (-1, 1):
            box((0.090, d - 0.03, 0.020), (s * (w / 2 - 0.16), 0, z0 + h + 0.032), PINE, 0.004)
    else:
        box((w - 0.09, d - 0.10, 0.012), (0, 0, z0 + 0.075), PINE, 0.0)
    with group((0.0, -d / 2 - 0.0008, z0 + h * 0.50)):
        box((0.20, 0.003, 0.13), (-w * 0.16, 0.017, h * 0.20), "MAT_FnPaper", 0.0)
        for i in range(4):
            box((0.15 - 0.03 * (i % 2), 0.001, 0.006), (-w * 0.16 - 0.01, 0.0150, h * 0.20 + 0.038 - 0.024 * i), "MAT_FnInk", 0.0)


def crate():
    crate_body(1.05, 0.80, 0.72, seed=1)


def crate_open():
    """Caixa oberta amb palla i ampolles; la tapa hi reposa al costat."""
    crate_body(1.05, 0.80, 0.66, False, 2)
    cushion((0.94, 0.68, 0.36), (0, 0, 0.30), "MAT_FnRush", 0.18, r=0.05, wrinkle=0.045, n=16, seed=3)
    for i in range(6):
        with group((-0.32 + 0.13 * i, 0.10 * (-1) ** i, 0.43), (0.9 if i % 2 else 0.35, 0.3, i * 0.9)):
            bottle(0, 0, -0.05, 0.038, 0.27, ("MAT_FnGlassAmber", "MAT_FnGlassGreen", "MAT_FnGlassClear")[i % 3])
    with group((0.02, -0.505, 0.365), (radians(74), 0, 0.03)):
        for i in range(5):
            box((1.04, 0.140, 0.018), (0.008 * (i % 2), -0.29 + 0.145 * i, 0), PINE, 0.003)
        for s in (-1, 1):
            box((0.085, 0.72, 0.018), (s * 0.36, 0, -0.0185), PINE, 0.003)


def crate_taped():
    """Dues caixes de cartró grans, una sobre l'altra i ben precintades."""
    carton((0.98, 0.72, 0.44), (0, 0, 0.0), 0.0, seed=21)
    carton((0.62, 0.52, 0.32), (-0.12, 0.03, 0.4435), 0.16, seed=22)
    box((0.30, 0.20, 0.10), (0.33, -0.05, 0.4945), "MAT_FnPaper", 0.003, (0, 0, -0.3))


def crate_stack():
    crate_body(1.00, 0.78, 0.46, seed=5)
    with group((0.04, 0.0, 0.504), (0, 0, 0.09)):
        crate_body(0.82, 0.62, 0.36, seed=6)


def pallet_load():
    """Palet europeu amb càrrega de cartró fleixada."""
    rng = random.Random(7)
    for i in range(7):
        box((1.20, 0.105, 0.020), (0, -0.445 + 0.1483 * i, 0.132), PINE, 0.003)
    for y in (-0.42, 0.0, 0.42):
        box((1.18, 0.095, 0.018), (0, y, 0.010), PINE, 0.003)
    for x in (-0.53, 0.0, 0.53):
        box((0.10, 0.99, 0.018), (x, 0, 0.1125), PINE, 0.003)
        for y in (-0.42, 0.0, 0.42):
            box((0.13, 0.090, 0.084), (x, y, 0.0615), PINE, 0.004)
    z = 0.1425
    for k, (hh, seed) in enumerate(((0.36, 1), (0.34, 4))):
        for i, (x, y) in enumerate(((-0.285, -0.235), (0.285, -0.235), (-0.285, 0.235), (0.285, 0.235))):
            carton((0.555, 0.455, hh), (x + rng.uniform(-0.008, 0.008), y + rng.uniform(-0.006, 0.006), z), rng.uniform(-0.015, 0.015), seed=seed + i)
        z += hh + 0.006
    carton((0.52, 0.42, 0.28), (-0.22, 0.10, z), 0.12, seed=11)
    cushion((0.44, 0.40, 0.17), (0.32, -0.12, z + 0.083), "MAT_FnTicking", 0.35, r=0.075, wrinkle=0.014, n=11, seed=2)
    for x in (-0.30, 0.30):
        for s in (-1, 1):
            box((0.018, 0.0022, 0.72), (x, s * 0.4775, 0.50), BLK, 0.0)
        box((0.018, 0.955, 0.0022), (x, 0, 0.8565), BLK, 0.0) if x < 0 else None


def drum():
    """Bidó d'acer de 200 litres amb nervis laminats i taps."""
    r = 0.292
    prof = [(0, 0.018), (r - 0.012, 0.018), (r - 0.010, 0.0), (r + 0.004, 0.0), (r + 0.008, 0.008), (r + 0.004, 0.020), (r, 0.026), (r, 0.285), (r + 0.012, 0.297), (r + 0.013, 0.310), (r + 0.012, 0.323), (r, 0.335),
            (r, 0.575), (r + 0.012, 0.587), (r + 0.013, 0.600), (r + 0.012, 0.613), (r, 0.625)]
    prof += [(r, 0.905), (r + 0.004, 0.912), (r + 0.008, 0.924), (r + 0.004, 0.934), (r - 0.010, 0.934), (r - 0.012, 0.915), (0, 0.915)]
    turn(prof, "MAT_FnEnamelBlue", segs=52, angle=35.0)
    for k in (0.10, 0.16, 0.22, 0.745, 0.80):
        turn([(r + 0.0002, k), (r + 0.0035, k + 0.006), (r + 0.0035, k + 0.014), (r + 0.0002, k + 0.020)], "MAT_FnEnamelBlue", segs=52)
    for x, y, q in ((0.17, 0.05, 0.034), (-0.18, -0.06, 0.020)):
        turn([(0, 0), (q + 0.010, 0), (q + 0.008, 0.007), (q, 0.009), (q, 0.018), (q * 0.7, 0.018), (q * 0.7, 0.010), (0, 0.010)], STL, (x, y, 0.915), segs=20)
        box((q * 1.5, 0.007, 0.010), (x, y, 0.930), STL, 0.0)
    n = 9
    rings = [[((r + e) * sin(a), -(r + e) * cos(a), z) for a in [-0.42 + 0.84 * i / n for i in range(n + 1)]] for z, e in ((0.38, 0.0016), (0.54, 0.0016))]
    rings += [[((r - 0.002) * sin(a), -(r - 0.002) * cos(a), z) for a in [-0.42 + 0.84 * i / n for i in range(n + 1)]] for z in (0.54, 0.38)]
    add(loft(rings + [rings[0]], "Etiqueta", "MAT_FnPaper"))
    for i in range(4):
        a = -0.12 + 0.02 * i
        with group(((r + 0.0022) * sin(a), -(r + 0.0022) * cos(a), 0.505 - 0.032 * i), (0, 0, a)):
            box((0.115 - 0.02 * (i % 2), 0.0012, 0.009 if i else 0.016), (0, 0, 0), "MAT_FnInk", 0.0)


def oxygen():
    """Bombona d'oxigen amb vàlvula, manòmetre i base de goma."""
    turn([(0, 0.004), (0.112, 0.0), (0.120, 0.006), (0.120, 0.050), (0.110, 0.055), (0, 0.055)], RUB, segs=32)
    turn([(0, 0.02), (0.108, 0.02), (0.108, 0.80)], WHT, segs=36)
    turn([(0.1082, 0.795), (0.1082, 0.80), (0.106, 0.865), (0.092, 0.925), (0.066, 0.965), (0.036, 0.985), (0.032, 1.01), (0, 1.01)], GRN, segs=36)
    turn([(0.1095, 0.60), (0.1105, 0.603), (0.1105, 0.618), (0.1095, 0.621)], GRN, segs=36)
    turn([(0, 1.0), (0.024, 1.0), (0.024, 1.05), (0.018, 1.06), (0.018, 1.10), (0, 1.10)], "MAT_FnBrass", segs=18)
    cyl(0.012, 0.085, (-0.045, 0, 1.055), "MAT_FnBrass", (0, pi / 2, 0), 12)
    turn([(0, 0), (0.030, 0), (0.030, 0.020), (0, 0.022)], CHR, (-0.080, -0.006, 1.055), (pi / 2, 0, 0), 20)
    turn([(0, 0.0222), (0.026, 0.0222), (0, 0.0232)], "MAT_FnPaper", (-0.080, -0.006, 1.055), (pi / 2, 0, 0), 20)
    turn([(0, 1.13), (0.044, 1.128), (0.050, 1.140), (0.044, 1.152), (0, 1.150)], BLK, segs=10)
    pipe([(0, 0, 1.09), (0, 0, 1.14)], 0.007, CHR, 0, 8, 1)
    pipe([(0.018, 0, 1.055), (0.060, 0, 1.055), (0.115, -0.02, 0.98), (0.125, -0.04, 0.72), (0.085, -0.095, 0.60)], 0.0055, "MAT_FnPlastic", 0.06, 8, 5)
    n = 8
    rings = [[(0.1092 * sin(a), -0.1092 * cos(a), z) for a in [-0.55 + 1.1 * i / n for i in range(n + 1)]] for z in (0.40, 0.55)]
    rings += [[(0.106 * sin(a), -0.106 * cos(a), z) for a in [-0.55 + 1.1 * i / n for i in range(n + 1)]] for z in (0.55, 0.40)]
    add(loft(rings + [rings[0]], "Etiqueta", "MAT_FnPaper"))
    for i in range(3):
        box((0.055 - 0.010 * i, 0.0016, 0.008), (0, -0.1100, 0.515 - 0.030 * i), "MAT_FnInk", 0.0)


def vending():
    """Màquina expenedora mig buida: vidre brut, espirals, productes i monedero."""
    w, d, h = 0.96, 0.78, 1.94
    for s in (-1, 1):
        for q in (-1, 1):
            cyl(0.026, 0.055, (s * 0.41, q * 0.32, 0.0275), RUB, segs=14)
        box((0.024, d, h), (s * (w / 2 - 0.012), 0.02, 0.05 + h / 2), "MAT_FnRed", 0.010, segs=3)
    box((w - 0.040, d - 0.004, 0.030), (0, 0.02, 0.05 + h - 0.017), "MAT_FnRed", 0.004)
    box((w - 0.040, 0.020, h - 0.04), (0, 0.395, 0.05 + h / 2), "MAT_FnRed", 0.0)
    box((w - 0.040, d - 0.02, 0.030), (0, 0.02, 0.070), "MAT_FnRed", 0.0)
    y = -0.365
    # Frontal: marc, capçalera, calaix de recollida i columna de monedes
    box((w - 0.044, 0.045, 0.155), (0, y, 1.888), WHT, 0.008)
    box((0.60, 0.006, 0.075), (-0.06, y - 0.0245, 1.888), "MAT_FnRed", 0.002)
    box((w - 0.044, 0.045, 0.415), (0, y, 0.300), "MAT_FnRed", 0.006)
    box((0.50, 0.012, 0.160), (-0.115, y - 0.0205, 0.300), BLK, 0.004)
    with group((-0.115, y - 0.028, 0.372), (-0.12, 0, 0)):
        box((0.48, 0.007, 0.145), (0, 0, -0.072), STL, 0.003)
    box((0.225, 0.045, 1.302), (0.3455, y, 1.159), STL, 0.004)
    box((0.026, 0.045, 1.302), (-0.445, y, 1.159), "MAT_FnRed", 0.004)
    box((0.662, 0.005, 1.302), (-0.100, y - 0.004, 1.159), "MAT_FnGlassDirty", 0.0)
    box((0.145, 0.006, 0.055), (0.345, y - 0.0245, 1.62), "MAT_FnScreen", 0.003)
    for i in range(12):
        box((0.034, 0.010, 0.026), (0.300 + 0.045 * (i % 3), y - 0.026, 1.52 - 0.038 * (i // 3)), "MAT_FnPlastic", 0.004)
    box((0.10, 0.012, 0.065), (0.345, y - 0.026, 1.30), BLK, 0.004)
    box((0.006, 0.006, 0.036), (0.345, y - 0.0325, 1.30), STL, 0.0)
    turn([(0, 0), (0.020, 0), (0.018, 0.014), (0, 0.015)], CHR, (0.345, y - 0.022, 1.19), (pi / 2, 0, 0), 16)
    box((0.11, 0.014, 0.080), (0.345, y - 0.026, 0.92), BLK, 0.006)
    # Interior
    box((0.68, 0.012, 1.38), (-0.10, 0.30, 1.18), WHT, 0.0)
    rng = random.Random(9)
    for k in range(5):
        z = 0.58 + 0.255 * k
        box((0.67, 0.56, 0.010), (-0.100, 0.010, z), STL, 0.0)
        box((0.667, 0.010, 0.040), (-0.100, -0.272, z), WHT, 0.0)
        for j in range(5):
            x = -0.355 + 0.1275 * j
            pts = [(x + 0.042 * cos(i * pi / 2), -0.25 + 0.024 * i, z + 0.058 + 0.042 * sin(i * pi / 2)) for i in range(13)]
            pipe(pts, 0.0022, STL, 0, 4, 1)
            box((0.040, 0.004, 0.018), (x, -0.279, z), "MAT_FnPaper", 0.0)
            for q in range(rng.choice((0, 0, 1, 2, 3))):
                yy = -0.20 + 0.115 * q
                if (j + k) % 3 == 0:
                    cyl(0.031, 0.115, (x, yy, z + 0.064), ("MAT_FnRed", "MAT_FnEnamelBlue", GRN)[(j + k) // 3 % 3], segs=14, bevel=0.004)
                else:
                    cushion((0.090, 0.034, 0.135), (x, yy, z + 0.076), ("MAT_FnYellow", "MAT_FnEnamelBlue", "MAT_FnRed")[(j + 2 * k) % 3], 0.0, r=0.014, wrinkle=0.004, n=4, seed=q)


def privacy_screen():
    """Mampara plegable de tres cossos amb tela arrufada."""
    xs = ((-0.88, -0.30, -0.10, 0.07), (-0.29, 0.29, 0.07, 0.07), (0.30, 0.88, 0.07, -0.10))
    for k, (x0, x1, y0, y1) in enumerate(xs):
        pipe([(x0, y0, 0.10), (x0, y0, 1.67), (x1, y1, 1.67), (x1, y1, 0.10)], 0.0125, CHR, 0.05, 12)
        for z in (0.27, 1.60):
            pipe([(x0, y0, z), (x1, y1, z)], 0.005, CHR, 0, 6, 1)

        def cloth(u, v, x0=x0, x1=x1, y0=y0, y1=y1, k=k):
            f = 0.010 * sin(u * 58 + k + 0.6 * sin(v * 4)) * (0.8 + 0.4 * abs(2 * v - 1))
            p = 0.028 + 0.944 * u
            return x0 + (x1 - x0) * p, y0 + (y1 - y0) * p + f, 1.612 - 1.355 * v
        sheet(cloth, 74, 4, 0.0025, "MAT_FnBlanketWard", 80.0)
        for x, y in ((x0, y0), (x1, y1)):
            pipe([(x, y - 0.13, 0.055), (x, y - 0.09, 0.10), (x, y + 0.09, 0.10), (x, y + 0.13, 0.055)] if k != 1 else [(x, y, 0.10), (x, y, 0.06)], 0.011, CHR, 0.04, 8)
            if k != 1:
                for s in (-1, 1):
                    turn([(0, -0.010), (0.022, -0.010), (0.027, 0), (0.022, 0.010), (0, 0.010)], RUB, (x, y + s * 0.13, 0.027), (0, pi / 2, 0), 16)
    for x in (-0.295, 0.295):
        for z in (0.40, 1.45):
            cyl(0.019, 0.05, (x, 0.07, z), STL, segs=12)


def caution_sign():
    """Cavallet groc de terra mullat (rètol de servei, en castellà)."""
    for s in (-1, 1):
        with group((0, 0, 0.592), (s * 0.225, 0, 0)):
            pts = [(-0.165, -0.60), (0.165, -0.60), (0.135, -0.03), (0.105, 0.0), (-0.105, 0.0), (-0.135, -0.03)]
            add(loft([[(x, yy, z) for x, z in pts] for yy in (-0.006, 0.006)], "Full", "MAT_FnYellow"))
            f = -s
            y = -0.0068 * f
            tri = lambda k: [(-0.090 * k, -0.075 * k), (0.090 * k, -0.075 * k), (0.0, 0.085 * k)]
            for k, m, e in ((1.0, "MAT_FnInk", 0.0), (0.74, "MAT_FnYellow", 0.0008)):
                add(loft([[(x, y - f * (e + q), z - 0.205 - 0.006 * (1 - k)) for x, z in tri(k)] for q in (-0.0004, 0.0006)], "Senyal", m))
            box((0.013, 0.002, 0.052), (0, y - f * 0.0016, -0.195), "MAT_FnInk", 0.0)
            box((0.013, 0.002, 0.012), (0, y - f * 0.0016, -0.243), "MAT_FnInk", 0.0)
            for i, w_ in enumerate((0.20, 0.15)):
                box((w_, 0.002, 0.022), (0, y - f * 0.0008, -0.355 - 0.045 * i), "MAT_FnInk", 0.0)
    cyl(0.011, 0.20, (0, 0, 0.592), "MAT_FnYellow", (0, pi / 2, 0), 14)


def waste_bin():
    """Paperera d'acer amb pedal, tapa basculant i sac."""
    r = 0.262
    turn([(0, 0.0), (r - 0.006, 0.0), (r, 0.010), (r, 0.032), (r - 0.012, 0.040), (r - 0.012, 0.52), (r - 0.004, 0.530), (r - 0.004, 0.545), (r - 0.022, 0.545), (r - 0.024, 0.10), (0, 0.10)], WHT, segs=44)
    turn([(r - 0.0035, 0.505), (r + 0.006, 0.500), (r + 0.004, 0.546), (r - 0.018, 0.550), (r - 0.020, 0.520)], "MAT_FnVinylBlack", segs=44)
    with group((0, 0.235, 0.558), (0.05, 0, 0)):
        turn([(0, 0.0), (r + 0.004, 0.0), (r + 0.010, 0.008), (r + 0.006, 0.030), (r * 0.80, 0.078), (r * 0.45, 0.104), (0, 0.112)], STL, (0, -0.235, 0), segs=44)
    turn([(r - 0.0118, 0.20), (r - 0.0105, 0.202), (r - 0.0105, 0.212), (r - 0.0118, 0.214)], BLK, segs=44)
    box((0.12, 0.060, 0.050), (0, 0.268, 0.545), BLK, 0.008)
    box((0.105, 0.075, 0.014), (0, -0.282, 0.030), RUB, 0.005)
    bar((0, -0.28, 0.022), (0, -0.20, 0.022), 0.030, 0.008, STL, 0.0)
    for s in (-1, 1):
        pipe([(s * (r - 0.014), -0.05, 0.40), (s * (r + 0.026), -0.045, 0.40), (s * (r + 0.026), 0.045, 0.40), (s * (r - 0.014), 0.05, 0.40)], 0.006, CHR, 0.02, 8)


ASSETS = {"BH_SteelLocker": locker, "BH_ShelfUnit": shelf_unit, "BH_Crate": crate, "BH_CrateOpen": crate_open,
          "BH_CrateTaped": crate_taped, "BH_CrateStack": crate_stack, "BH_PalletLoad": pallet_load, "BH_Drum": drum,
          "BH_OxygenTank": oxygen, "BH_VendingMachine": vending, "BH_PrivacyScreen": privacy_screen,
          "BH_CautionSign": caution_sign, "BH_WasteBin": waste_bin}
