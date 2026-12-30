"""Mobles art déco de la mansió: menjador, salons, dormitoris, despatx i cuina (`mansion_hero/AD_*`)."""
import random
from math import cos, pi, sin, tau

import pilot_deco_kit as DK
from pilot_car import loft
import furn_lib as F
from furn_deco import ALA, BURL, G, IRON, LAC, M, STONE, W, fan, reeded, slab
from furn_lib import (ball, box, books as shelf_books, bottle, cup, cushion, cyl, group, label, picture, pipe, ring, sheet, turn)

GREEN, GOLD, RED = "MAT_FnVelvetGreen", "MAT_FnVelvetGold", "MAT_FnVelvetRed"
PORC, LINEN, CREAM, NICKEL = "MAT_FnPorcelain", "MAT_FnLinen", "MAT_FnFormica", "MAT_FnSteel"


def sabre(x, y, h, dx, dy, r=0.024):
    """Pota de sabre amb punta de llautó."""
    pipe([(x, y, h), (x + dx * 0.15, y + dy * 0.15, h * 0.55), (x + dx, y + dy, 0.035)], r, W, 0.10, 10, 5, r * 0.55)
    cyl(r * 0.72, 0.05, (x + dx * 0.985, y + dy * 0.985, 0.025), G, segs=12)


def half_pull(x, y, z, r=0.05, s=1):
    """Tirador de mig disc; dos de costat fan un sol."""
    n = 10
    pts = [(0, 0)] + [(s * r * sin(pi * i / n), r * cos(pi * i / n)) for i in range(n + 1)]
    import bmesh
    from pilot_car import new_object
    bm = bmesh.new()
    a = [bm.verts.new((x + p, y - 0.014, z + q)) for p, q in pts[1:]]
    b = [bm.verts.new((x + p, y + 0.004, z + q)) for p, q in pts[1:]]
    bm.faces.new(a)
    bm.faces.new(b)
    for i in range(len(a)):
        j = (i + 1) % len(a)
        bm.faces.new((a[i], a[j], b[j], b[i]))
    F.add(new_object(bm, "Tirador", G))


def table():
    """Mòdul de 4 m de la taula de banquet: lacat negre, faixa d'arrel i potes de tambor."""
    box((4.0, 3.02, 0.045), (0, 0, 0.8555), LAC, 0.0)
    box((3.998, 3.034, 0.014), (0, 0, 0.850), G, 0.0)
    box((3.996, 2.86, 0.10), (0, 0, 0.780), BURL, 0.0)
    box((3.994, 2.875, 0.010), (0, 0, 0.738), G, 0.0)
    for x in (-1.0, 1.0):
        for y in (-0.86, 0.86):
            reeded(0.15, 0.10, 0.735, 20, W, (x, y))
            turn([(0, 0), (0.24, 0), (0.24, 0.05), (0.20, 0.07), (0.20, 0.10), (0, 0.10)], LAC, (x, y, 0), segs=36)
            ring(0.215, 0.008, (x, y, 0.072), G)
            ring(0.172, 0.010, (x, y, 0.70), G)
        box((0.09, 1.5, 0.05), (x, 0, 0.20), LAC, 0.010)
    # Camí de taula de lli amb vora brodada
    box((4.0, 0.86, 0.0030), (0, 0, 0.8790), LINEN, 0.0)
    for s in (-1, 1):
        box((3.998, 0.030, 0.0060), (0, s * 0.385, 0.8785), "MAT_FnGilt", 0.0)


def chair():
    """Cadira de respatller esglaonat, entapissada en vellut verd."""
    for s in (-1, 1):
        sabre(s * 0.195, -0.195, 0.42, s * 0.015, -0.045)
        pipe([(s * 0.185, 0.245, 0.035), (s * 0.190, 0.200, 0.44), (s * 0.190, 0.215, 0.80)], 0.021, W, 0.10, 10, 4)
        cyl(0.018, 0.05, (s * 0.185, 0.246, 0.025), G, segs=12)
    slab(0.46, 0.45, 0.385, 0.445, W, 0.06, 0.008, (0, -0.005))
    slab(0.466, 0.456, 0.398, 0.408, G, 0.06, 0.002, (0, -0.005))
    cushion((0.44, 0.43, 0.085), (0, -0.01, 0.482), GREEN, 0.30, r=0.036, wrinkle=0.0015, n=12, piping=GOLD)
    with group((0, 0.212, 0), (-0.05, 0, 0)):
        box((0.44, 0.034, 0.44), (0, 0.015, 0.745), W, 0.012, segs=3)
        box((0.30, 0.034, 0.08), (0, 0.015, 0.985), W, 0.012, segs=3)
        box((0.15, 0.036, 0.055), (0, 0.015, 1.018), BURL, 0.010, segs=3)
        for x, w, h in ((0, 0.125, 0.40), (-0.125, 0.115, 0.34), (0.125, 0.115, 0.34)):
            cushion((w, 0.045, h), (x, -0.014, 0.555 + h / 2), GREEN, 0.0, r=0.022, wrinkle=0.001, n=6)
        fan(0, 0.966, 0.052, 0.0, G, 5, 0.006)


def _seat(w, n, mat, accent):
    """Cos comú del sofà i la butaca: braços rodons amb faixa de noguera."""
    slab(w - 0.10, 0.84, 0.0, 0.055, LAC, 0.14, 0.004, (0, 0.01))
    slab(w, 0.92, 0.055, 0.155, W, 0.18, 0.008)
    slab(w + 0.004, 0.924, 0.094, 0.108, G, 0.18, 0.002)
    cushion((w - 0.02, 0.86, 0.17), (0, 0.02, 0.235), mat, 0.0, r=0.06, wrinkle=0.0015, n=12)
    for s in (-1, 1):
        x = s * (w / 2 - 0.095)
        cushion((0.19, 0.82, 0.42), (x, -0.035, 0.40), mat, 0.0, r=0.094, wrinkle=0.0015, n=8)
        for k in range(3):
            box((0.105 - 0.028 * k, 0.012, 0.012), (x, -0.449, 0.455 - 0.045 * k), G, 0.004)
    # Respatller: canals verticals que pugen cap al mig
    inner = w - 0.36
    m = max(5, round(inner / 0.17))
    cushion((w - 0.12, 0.17, 0.60), (0, 0.365, 0.50), mat, 0.0, r=0.08, wrinkle=0.001, n=12)
    for i in range(m):
        t = abs(i - (m - 1) / 2) / ((m - 1) / 2)
        h = 0.52 - 0.12 * t * t
        with group((-inner / 2 + inner * (i + 0.5) / m, 0.265, 0.40), (-0.13, 0, 0)):
            cushion((inner / m + 0.012, 0.15, h), (0, 0, h / 2 - 0.02), mat, 0.0, r=0.066, wrinkle=0.001, n=6)
    for i in range(n):
        cushion((inner / n + 0.02, 0.62, 0.155), (-inner / 2 + inner * (i + 0.5) / n, -0.115, 0.375), mat, 0.22, r=0.06, wrinkle=0.003, n=12, piping=accent, seed=i, sag=0.008)


def sofa():
    _seat(2.28, 3, GREEN, GOLD)
    for s, m in ((-1, GOLD), (1, RED)):
        cushion((0.40, 0.13, 0.38), (s * 0.70, 0.075, 0.635), m, 0.6, (-0.30, 0, s * 0.12), 0.05, 0.006, 12, G if s < 0 else GOLD, 4 + s)


def armchair():
    _seat(0.96, 1, RED, GOLD)


def coffee_table():
    """Taula baixa ovalada de lacat sobre dos tambors."""
    slab(1.39, 0.74, 0.370, 0.410, LAC, 0.30, 0.008, n=12)
    slab(1.396, 0.746, 0.380, 0.390, G, 0.30, 0.002, n=12)
    slab(1.20, 0.56, 0.12, 0.145, W, 0.22, 0.006, n=10)
    for s in (-1, 1):
        reeded(0.115, 0.05, 0.37, 18, BURL, (s * 0.38, 0))
        turn([(0, 0), (0.165, 0), (0.165, 0.03), (0.14, 0.05), (0, 0.05)], LAC, (s * 0.38, 0, 0), segs=28)
        ring(0.134, 0.006, (s * 0.38, 0, 0.352), G)


def _body(w, d, h, doors, r=0.12, plinth=0.09):
    """Cos de moble baix: arrel de noguera amb costats rodons i sobre lacat."""
    slab(w - 0.08, d - 0.06, 0, plinth, LAC, r, 0.004, (0, 0.01), corners=(1, 1, 0, 0))
    slab(w - 0.02, d - 0.02, plinth, h - 0.034, W, r, 0.006, (0, 0.005), corners=(1, 1, 0, 0))
    slab(w, d, h - 0.034, h, LAC, r + 0.01, 0.008, corners=(1, 1, 0, 0))
    slab(w - 0.012, d - 0.012, h - 0.052, h - 0.036, G, r, 0.002, (0, 0.004), corners=(1, 1, 0, 0))
    slab(w - 0.012, d - 0.012, plinth + 0.006, plinth + 0.016, G, r, 0.002, (0, 0.004), corners=(1, 1, 0, 0))
    y = -d / 2 + 0.013
    zc, dh = (plinth + h) / 2 - 0.012, h - plinth - 0.10
    x = -sum(doors) / 2
    for i, dw in enumerate(doors):
        box((dw - 0.008, 0.022, dh), (x + dw / 2, y - 0.002, zc), BURL, 0.004)
        x += dw
    return y - 0.013, zc, dh


def console():
    """Aparador de tres portes d'arrel de noguera amb sol de llautó al mig."""
    y, zc, dh = _body(2.08, 0.58, 0.83, (0.56, 0.60, 0.56))
    for s in (-1, 1):
        half_pull(s * 0.003, y, zc, 0.115, s)
        for i in range(4):
            box((0.010, 0.008, dh - 0.03), (s * (0.40 + 0.055 * i), y - 0.001, zc), G if i in (0, 3) else LAC, 0.002)
        half_pull(s * 0.62, y, zc, 0.05, s)
    box((0.004, 0.010, dh - 0.006), (0, y + 0.004, zc), "MAT_FnShadow", 0.0)


def nightstand():
    y, zc, dh = _body(0.60, 0.48, 0.59, (0.40,), 0.13, 0.06)
    for k in (-1, 1):
        z = zc + k * dh / 4
        box((0.396, 0.010, dh / 2 - 0.012), (0, y - 0.003, z), BURL, 0.004)
        for s in (-1, 1):
            half_pull(s * 0.002, y - 0.008, z, 0.040, s)


def cabinet_glass(x, z0, z1, w, y):
    """Porta de vidre amb barretes en angle."""
    zc, h = (z0 + z1) / 2, z1 - z0
    DK.field(F.P, "n", x, zc, w + 0.02, h + 0.02, y, W)
    box((w - 0.07, 0.004, h - 0.07), (x, y + 0.004, zc), "MAT_FnGlassClear", 0.0)


def display():
    """Vitrina esglaonada amb porcellana, llibres i ampolles."""
    y, zc, dh = _body(1.88, 0.55, 0.78, (0.40, 0.45, 0.45, 0.40), 0.10)
    for s in (-1, 1):
        half_pull(s * 0.003, y, zc, 0.06, s)
        half_pull(s * 0.453, y, zc, 0.06, s)
    w, d = 1.72, 0.42
    box((w, 0.02, 1.42), (0, 0.255, 1.49), W, 0.0)
    for s in (-1, 1):
        box((0.035, d, 1.42), (s * (w / 2 - 0.0175), 0.055, 1.49), W, 0.004)
        reeded(0.022, 0.770, 2.21, 8, G, (s * (w / 2 - 0.02), -0.168))
    box((0.03, d - 0.02, 1.40), (0, 0.06, 1.49), W, 0.004)
    for z in (0.80, 1.25, 1.70, 2.19):
        box((w - 0.05, d - 0.04, 0.022), (0, 0.06, z), W, 0.003)
    for s in (-1, 1):
        cabinet_glass(s * 0.415, 0.80, 2.18, 0.76, -0.150)
        for q in (-0.14, 0.14):
            box((0.010, 0.010, 1.30), (s * 0.415 + q, -0.158, 1.49), G, 0.002)
        half_pull(s * 0.045, -0.182, 1.48, 0.045, s)
    for ww, dd, z0, z1, m in ((1.80, 0.48, 2.20, 2.27, W), (1.40, 0.42, 2.27, 2.33, BURL), (0.90, 0.36, 2.33, 2.38, W), (0.46, 0.30, 2.38, 2.42, LAC)):
        slab(ww, dd, z0, z1, m, 0.05, 0.006, (0, 0.03), corners=(1, 1, 0, 0))
    slab(1.806, 0.486, 2.206, 2.216, G, 0.05, 0.002, (0, 0.03), corners=(1, 1, 0, 0))
    rng = random.Random(4)
    shelf_books(-0.78, -0.30, 0.08, 1.265, 0.18, 3)
    shelf_books(0.28, 0.76, 0.08, 1.715, 0.18, 8)
    for x, z, m in ((-0.62, 1.715, PORC), (-0.36, 1.715, "MAT_FnGlaze"), (0.20, 1.265, PORC), (0.62, 1.265, "MAT_FnGlaze"), (0.16, 1.715, "MAT_FnGlaze")):
        k = rng.uniform(0.85, 1.2)
        turn([(0, 0), (0.035, 0), (0.030, 0.02), (0.070, 0.09), (0.075, 0.14), (0.028, 0.21), (0.036, 0.24), (0.028, 0.235), (0, 0.10)], m, (x, 0.05, z), segs=24, smooth=2)
        _ = k
    for i in range(5):
        with group((0.40 + 0.09 * i, 0.12, 0.812), (0, 0, 0)):
            bottle(0, 0, 0, 0.036, 0.29, ("MAT_FnGlassAmber", "MAT_FnGlassGreen")[i % 2])
    for x in (-0.66, -0.40, -0.16):
        turn([(0, 0), (0.05, 0), (0.115, 0.012), (0.118, 0.016), (0.05, 0.007), (0, 0.006)], PORC, (x, 0.20, 0.935), (pi / 2 - 0.12, 0, 0), segs=30)
        ring(0.105, 0.002, (x, 0.183, 0.935), G, (pi / 2 - 0.12, 0, 0), 30, 5)


def rug():
    box((4.40, 2.60, 0.022), (0, 0, 0.011), "MAT_FnFeltRed", 0.006)
    picture(4.38, 2.58, (0, 0, 0.0245), "MAT_FnRugDeco", (-pi / 2, 0, 0))
    for s in (-1, 1):
        for i in range(86):
            y = -1.27 + 2.54 * i / 85
            box((0.055, 0.010, 0.004), (s * 2.215, y, 0.005), LINEN, 0.0, (0, 0, 0.10 * sin(i * 2.3)))


def plate():
    """Servei: plats de porcellana amb filet d'or, coberts, tovalló i copa."""
    for r, z in ((0.140, 0.0), (0.108, 0.013)):
        turn([(0, 0), (r * 0.62, 0), (r * 0.70, 0.006), (r, 0.014), (r, 0.017), (r * 0.70, 0.009), (0, 0.006)], PORC, (0, 0, z), segs=36)
        ring(r * 0.985, 0.0016, (0, 0, z + 0.0165), G, a=36, b=5)
    sheet(lambda u, v: ((u - 0.5) * 0.12 * (0.35 + 0.65 * v), -0.055 + 0.11 * v, 0.024 + 0.030 * sin(u * pi * 5) ** 2 * v + 0.008 * v), 20, 4, 0.0015, LINEN)
    for x, k in ((-0.175, 0), (-0.200, 0), (0.172, 1), (0.200, 2)):
        box((0.007, 0.115, 0.0028), (x, -0.050, 0.003), NICKEL, 0.001)
        if k == 0:
            box((0.019, 0.026, 0.0026), (x, 0.020, 0.0035), NICKEL, 0.001)
            for q in (-1, 0, 1):
                box((0.0032, 0.042, 0.0022), (x + q * 0.0070, 0.052, 0.0038), NICKEL, 0.0)
        elif k == 1:
            box((0.017, 0.105, 0.0018), (x, 0.058, 0.003), NICKEL, 0.0006)
        else:
            ball(0.014, (x, 0.024, 0.0045), NICKEL, (0.9, 1.5, 0.22), 12)
    turn([(0, 0), (0.032, 0), (0.032, 0.003), (0.006, 0.007), (0.004, 0.075), (0.012, 0.085), (0.044, 0.105), (0.046, 0.128), (0.044, 0.128), (0.042, 0.107), (0.010, 0.089), (0, 0.089)], "MAT_FnGlassClear", (0.135, 0.160, 0), segs=24)


def book_stack():
    """Pila de llibres enquadernats en pell, amb el llom rodó."""
    z = 0.0
    for i, (w, d, t, m) in enumerate(((0.33, 0.24, 0.045, "MAT_FnBookGreen"), (0.30, 0.22, 0.036, "MAT_FnBookTan"), (0.31, 0.21, 0.040, "MAT_FnBookRed"), (0.25, 0.18, 0.030, "MAT_FnBookBlue"))):
        with group((0.004 * i, 0, z), (0, 0, (0.05, -0.12, 0.16, -0.22)[i])):
            for q in (0.0015, t - 0.0015):
                box((w, d, 0.003), (0, 0, q), m, 0.001)
            box((w - 0.012, d - 0.012, t - 0.007), (0, 0.004, t / 2), "MAT_FnPaper", 0.0)
            box((w, 0.008, t * 0.98), (0, -d / 2 - 0.001, t / 2), m, 0.0035, segs=3)
            for x in (-0.32, -0.12, 0.12, 0.32):
                box((0.006, 0.004, t * 0.9), (x * w, -d / 2 - 0.0055, t / 2), "MAT_FnGilt", 0.001)
        z += t + 0.0006


def bed():
    """Llit amb capçal de petxina entapissat i ales d'arrel de noguera."""
    y0 = 1.10
    slab(1.96, 2.08, 0.0, 0.10, LAC, 0.05, 0.004, (0, -0.06))
    slab(2.10, 2.20, 0.10, 0.30, BURL, 0.08, 0.010, (0, -0.04))
    slab(2.106, 2.206, 0.262, 0.274, G, 0.08, 0.002, (0, -0.04))
    n = 9
    for i in range(n):
        t = (i - (n - 1) / 2) / ((n - 1) / 2)
        h = 0.84 + 0.42 * (1 - t * t)
        cushion((0.198, 0.13, h), (t * 0.784, y0 - 0.055, 0.28 + h / 2), GREEN, 0.0, r=0.058, wrinkle=0.0015, n=6)
    box((1.80, 0.05, 1.02), (0, y0 + 0.028, 0.79), W, 0.01)
    for s in (-1, 1):
        for x, h, w in ((0.965, 1.10, 0.13), (1.065, 0.88, 0.11)):
            box((w, 0.10, h - 0.06), (s * x, y0 - 0.005, 0.06 + (h - 0.06) / 2), BURL, 0.020, segs=3)
            box((w * 0.7, 0.085, 0.012), (s * x, y0 - 0.005, h + 0.004), G, 0.003)
    for w, z in ((1.18, 1.30), (0.76, 1.44), (0.36, 1.53)):
        box((w, 0.055, 0.20), (0, y0 + 0.028, z - 0.06), W, 0.012, segs=3)
    cushion((1.88, 2.02, 0.24), (0, -0.06, 0.40), LINEN, 0.05, r=0.07, wrinkle=0.002, n=14)

    def spread(u, v):
        x, y = -1.045 + 2.09 * u, -1.105 + 1.42 * v
        over = max(0.0, abs(x) - 0.935, -y - 1.035)
        fold = 0.010 * sin(y * 17 + x * 3) * min(1, over * 14) + 0.004 * sin(x * 9 + y * 5) * sin(y * 7)
        return x + (0.012 if x > 0 else -0.012) * min(1, over * 9), y, 0.552 + fold - over * 1.9
    sheet(spread, 46, 34, 0.018, GOLD)
    cushion((1.90, 0.30, 0.045), (0, 0.33, 0.560), LINEN, 0.0, r=0.02, wrinkle=0.004, n=16)
    for s in (-1, 1):
        cushion((0.78, 0.44, 0.17), (s * 0.46, 0.78, 0.62), LINEN, 0.55, (0.28, 0, s * 0.03), 0.075, 0.008, 14, seed=s + 2)
        cushion((0.58, 0.36, 0.14), (s * 0.40, 0.56, 0.66), GREEN, 0.55, (0.55, 0, -s * 0.05), 0.06, 0.005, 12, GOLD, s + 6)
    turn([(0, -0.36), (0.02, -0.36), (0.085, -0.33), (0.092, -0.28), (0.092, 0.28), (0.085, 0.33), (0.02, 0.36), (0, 0.36)], RED, (0, 0.40, 0.665), (0, pi / 2, 0), segs=24)


def desk():
    """Escriptori de despatx amb pedestals corbats, sobre lacat i carpeta de pell."""
    slab(2.50, 1.12, 0.812, 0.850, LAC, 0.20, 0.008, n=10)
    slab(2.506, 1.126, 0.822, 0.832, G, 0.20, 0.002, n=10)
    slab(2.36, 0.98, 0.70, 0.812, BURL, 0.16, 0.004, n=10)
    slab(1.05, 0.60, 0.850, 0.8535, "MAT_FnLeatherGreen", 0.02, 0.001, (0, -0.18))
    for s in (-1, 1):
        x = s * 0.86
        slab(0.62, 0.92, 0.02, 0.07, LAC, 0.12, 0.004, (x, 0))
        slab(0.64, 0.95, 0.07, 0.70, BURL, 0.14, 0.006, (x, 0), n=8)
        for z in (0.09, 0.115, 0.14):
            slab(0.646, 0.956, z, z + 0.008, G, 0.14, 0.002, (x, 0), n=8)
        for k in range(3):
            z = 0.255 + 0.165 * k
            box((0.42, 0.016, 0.150), (x, -0.477, z), W, 0.004)
            for q in (-1, 1):
                half_pull(x + q * 0.002, -0.486, z, 0.034, q)
    box((1.02, 0.016, 0.085), (0, -0.492, 0.755), W, 0.004)
    for q in (-1, 1):
        half_pull(q * 0.002, -0.501, 0.755, 0.028, q)
    # Darrere vist: plafó amb ventall
    box((1.10, 0.03, 0.62), (0, 0.38, 0.39), W, 0.004)
    with group((0, 0.395, 0.12), (0, 0, pi)):
        fan(0, 0, 0.46, 0, G, 11, 0.012)
    # Escrivania
    slab(0.34, 0.13, 0.850, 0.868, M, 0.02, 0.004, (0.10, 0.26))
    for x in (0.0, 0.20):
        turn([(0, 0), (0.026, 0), (0.026, 0.022), (0.018, 0.030), (0.006, 0.034), (0, 0.040)], G, (x, 0.26, 0.868), segs=20)
    pipe([(0.10, 0.245, 0.872), (0.20, 0.262, 0.925)], 0.004, LAC, 0, 8, 1, 0.0025)
    for i in range(5):
        box((0.21, 0.297, 0.0009), (-0.16 + 0.012 * i, -0.20 + 0.004 * i, 0.8542 + 0.0011 * i), "MAT_FnPaper", 0.0, (0, 0, 0.05 * i - 0.08))


def safe():
    """Caixa forta: cos d'acer pintat, porta esglaonada, volant i dial."""
    P, S = "MAT_FnSafeGreen", NICKEL
    slab(1.24, 1.06, 0.0, 0.10, IRON, 0.04, 0.008, (0, 0.04))
    slab(1.29, 1.12, 0.10, 1.94, P, 0.06, 0.018, (0, 0.04), n=8)
    slab(1.18, 1.00, 1.94, 2.00, P, 0.06, 0.016, (0, 0.04), n=8)
    y = -0.52
    box((1.06, 0.05, 1.62), (0, y - 0.005, 1.02), "MAT_FnShadow", 0.004)
    box((1.03, 0.085, 1.59), (0, y - 0.012, 1.02), P, 0.016, segs=3)
    for w, h, d in ((0.90, 1.46, 0.066), (0.78, 1.34, 0.080)):
        box((w, 0.02, h), (0, y - d + 0.012, 1.02), P, 0.008)
    for z in (0.46, 1.02, 1.58):
        cyl(0.030, 0.22, (-0.545, y - 0.035, z), S, segs=16, bevel=0.006)
        box((0.10, 0.02, 0.17), (-0.48, y - 0.060, z), S, 0.004)
    yy = y - 0.080
    for q, r in ((0.0, 0.115), (0.012, 0.085)):
        cyl(r, 0.018, (0, yy - q, 1.24), S if q else G, (pi / 2, 0, 0), 36, 0.004)
    for i in range(20):
        a = tau * i / 20
        box((0.0025, 0.004, 0.014), (0.098 * sin(a), yy - 0.010, 1.24 + 0.098 * cos(a)), LAC, 0.0, (0, a, 0))
    cyl(0.028, 0.05, (0, yy - 0.035, 1.24), S, (pi / 2, 0, 0), 20, 0.004)
    cyl(0.055, 0.03, (0, yy - 0.010, 0.92), S, (pi / 2, 0, 0), 24, 0.006)
    cyl(0.022, 0.10, (0, yy - 0.050, 0.92), S, (pi / 2, 0, 0), 16)
    ring(0.150, 0.014, (0, yy - 0.090, 0.92), S, (pi / 2, 0, 0), 36, 10)
    for i in range(5):
        a = tau * i / 5
        pipe([(0, yy - 0.085, 0.92), (0.150 * sin(a), yy - 0.090, 0.92 + 0.150 * cos(a))], 0.009, S, 0, 8, 1)
    fan(0, 1.42, 0.24, yy + 0.004, G, 9, 0.010)
    box((0.34, 0.010, 0.07), (0, yy - 0.002, 0.56), G, 0.003)


def counter_body(w=2.0):
    """Bancada de servei: armari pintat de crema i taulell de marbre."""
    box((w - 0.0, 0.58, 0.10), (0, 0.03, 0.05), LAC, 0.0)
    box((w - 0.0, 0.66, 0.85), (0, 0.01, 0.525), CREAM, 0.0)
    box((w, 0.71, 0.045), (0, 0, 0.9765), STONE, 0.0)
    for s in (-1, 1):
        for k in (-1, 1):
            x = s * 0.5 + k * 0.243
            DK.field(F.P, "n", x, 0.42, 0.47, 0.60, -0.320, CREAM, None, CREAM)
            box((0.40, 0.008, 0.53), (x, -0.324, 0.42), CREAM, 0.0)
            box((0.47, 0.022, 0.165), (x, -0.329, 0.835), CREAM, 0.005)
            cup(x, -0.341, 0.835, 0.10, NICKEL)
            cyl(0.013, 0.028, (x - k * 0.19, -0.360, 0.66), NICKEL, (pi / 2, 0, 0), 14, 0.003)


def counter():
    counter_body()
    box((1.94, 0.012, 0.50), (0, 0.342, 0.55), W, 0.0)


def sink():
    """Mateixa bancada amb pica doble de porcellana i aixeta de coll de cigne."""
    counter_body()
    for s in (-1, 1):
        x = s * 0.31
        for a, b, w, d in ((x, -0.265, 0.56, 0.030), (x, 0.185, 0.56, 0.030)):
            box((w, d, 0.030), (a, b, 1.008), PORC, 0.010, segs=3)
        for q in (-0.272, 0.272):
            box((0.030, 0.46, 0.030), (x + q, -0.04, 1.008), PORC, 0.010, segs=3)
        box((0.52, 0.42, 0.004), (x, -0.04, 1.001), "MAT_FnShadow", 0.0)
        box((0.50, 0.40, 0.004), (x, -0.04, 1.004), "MAT_FnGrey", 0.0)
        cyl(0.028, 0.006, (x, -0.04, 1.008), NICKEL, segs=20)
    pipe([(0, 0.27, 0.99), (0, 0.27, 1.34), (0, 0.17, 1.375), (0, 0.05, 1.33), (0, 0.045, 1.26)], 0.014, NICKEL, 0.09, 12, 6)
    turn([(0, 0), (0.035, 0), (0.030, 0.02), (0.018, 0.03), (0, 0.03)], NICKEL, (0, 0.27, 0.998), segs=20)
    for s in (-1, 1):
        turn([(0, 0), (0.028, 0), (0.024, 0.03), (0.014, 0.06), (0, 0.06)], NICKEL, (s * 0.14, 0.27, 0.998), segs=18)
        for a in (0, pi / 2):
            box((0.085, 0.012, 0.012), (s * 0.14, 0.27, 1.068), NICKEL, 0.005, (0, 0, a + 0.3))
        ball(0.010, (s * 0.14, 0.27, 1.078), PORC)


def range_oven():
    """Cuina de ferro colat esmaltat, amb quatre focs i dos forns."""
    K = "MAT_FnBlack"
    for sx in (-1, 1):
        for sy in (-1, 1):
            turn([(0, 0), (0.030, 0), (0.022, 0.06), (0.034, 0.14), (0, 0.14)], NICKEL, (sx * 0.68, sy * 0.27, 0), segs=16)
    box((1.52, 0.70, 0.76), (0, 0.02, 0.51), K, 0.014, segs=3)
    box((1.54, 0.74, 0.045), (0, 0, 0.912), "MAT_FnIron", 0.010)
    box((1.50, 0.035, 0.24), (0, 0.352, 1.05), K, 0.010)
    box((1.50, 0.16, 0.022), (0, 0.30, 1.178), NICKEL, 0.006)
    for x in (-0.36, 0.36):
        box((0.64, 0.028, 0.47), (x, -0.340, 0.43), "MAT_FnEnamelGrey", 0.012, segs=3)
        box((0.57, 0.012, 0.40), (x, -0.356, 0.43), K, 0.008)
        cyl(0.055, 0.012, (x, -0.366, 0.50), PORC, (pi / 2, 0, 0), 28, 0.003)
        ring(0.056, 0.006, (x, -0.370, 0.50), NICKEL, (pi / 2, 0, 0), 28, 6)
        F.pull(x, -0.352, 0.63, 0.46, NICKEL)
        box((0.64, 0.024, 0.075), (x, -0.340, 0.72), K, 0.008)
    pipe([(-0.72, -0.40, 0.85), (0.72, -0.40, 0.85)], 0.013, NICKEL, 0, 12, 1)
    for x in (-0.72, 0, 0.72):
        box((0.02, 0.09, 0.02), (x, -0.365, 0.85), NICKEL, 0.004)
    for i in range(6):
        x = -0.55 + 0.22 * i
        cyl(0.026, 0.035, (x, -0.352, 0.795), "MAT_FnBakelite", (pi / 2, 0, 0), 18, 0.004)
        ring(0.029, 0.003, (x, -0.340, 0.795), NICKEL, (pi / 2, 0, 0), 18, 5)
    for x in (-0.50, 0.0, 0.50):
        for y in (-0.17, 0.15):
            if x == 0.0:
                continue
            turn([(0, 0), (0.060, 0), (0.060, 0.018), (0.040, 0.026), (0, 0.026)], "MAT_FnIron", (x, y, 0.935), segs=20)
            for a in range(4):
                box((0.27, 0.012, 0.012), (x, y, 0.968), "MAT_FnIron", 0.002, (0, 0, a * pi / 4))
            ring(0.105, 0.007, (x, y, 0.966), "MAT_FnIron", a=24, b=6)
    box((0.42, 0.60, 0.016), (0, -0.01, 0.943), "MAT_FnIron", 0.004)
    turn([(0, 0), (0.115, 0), (0.125, 0.02), (0.125, 0.15), (0.130, 0.155), (0.118, 0.155), (0.115, 0.03), (0, 0.03)], "MAT_FnCopper", (-0.50, 0.15, 0.976), segs=32)
    pipe([(-0.50 + 0.12, 0.15, 1.10), (-0.50 + 0.36, 0.13, 1.13)], 0.009, "MAT_FnIron", 0, 8, 1)


def fridge():
    """Nevera de compressor a la vista, de porcellana blanca."""
    for sx in (-1, 1):
        for sy in (-1, 1):
            pipe([(sx * 0.33, sy * 0.27, 0.20), (sx * 0.36, sy * 0.30, 0.02)], 0.020, NICKEL, 0.03, 10, 2, 0.014)
    slab(0.80, 0.70, 0.18, 1.52, PORC, 0.06, 0.020, (0, 0.03), n=8)
    box((0.70, 0.045, 1.22), (0, -0.335, 0.85), PORC, 0.018, segs=3)
    box((0.655, 0.006, 1.17), (0, -0.359, 0.85), PORC, 0.002)
    for z in (0.42, 1.28):
        box((0.10, 0.018, 0.055), (0.315, -0.362, z), NICKEL, 0.006)
        cyl(0.014, 0.075, (0.362, -0.355, z), NICKEL, segs=12)
    box((0.07, 0.020, 0.13), (-0.29, -0.364, 0.92), NICKEL, 0.006)
    pipe([(-0.29, -0.375, 0.95), (-0.29, -0.405, 0.93), (-0.29, -0.405, 0.80)], 0.011, NICKEL, 0.02, 10)
    label(0, -0.363, 1.36, 0.11, 0.028)
    turn([(0, 1.52), (0.30, 1.52), (0.30, 1.55), (0.27, 1.56), (0.27, 1.76), (0.255, 1.80), (0.20, 1.83), (0.05, 1.86), (0, 1.86)], PORC, (0, 0.03, 0), segs=48, angle=30)
    for i in range(7):
        ring(0.272, 0.006, (0, 0.03, 1.585 + 0.024 * i), "MAT_FnEnamelGrey", a=44, b=6)


def pantry():
    """Prestatgeria de rebost plena: pots, llaunes, sacs i ampolles."""
    w, d, h = 2.06, 0.50, 2.38
    for x in (-w / 2 + 0.02, 0, w / 2 - 0.02):
        box((0.04, d, h - 0.06), (x, 0.01, h / 2 + 0.03), CREAM, 0.004)
    box((w - 0.04, 0.014, h - 0.10), (0, 0.255, h / 2), CREAM, 0.0)
    box((w - 0.006, d - 0.03, 0.10), (0, 0.018, 0.05), LAC, 0.004)
    for ww, z0, z1 in ((2.08, 2.38, 2.42), (1.90, 2.42, 2.47), (1.50, 2.47, 2.52)):
        slab(ww, 0.54, z0, z1, CREAM, 0.02, 0.005)
    levels = (0.10, 0.62, 1.08, 1.50, 1.92)
    for z in levels:
        box((w - 0.06, d - 0.02, 0.026), (0, 0.01, z), CREAM, 0.003)
    rng = random.Random(9)
    for li, z in enumerate(levels):
        for side in (-1, 1):
            x, x1 = (side - 1) * 0.5 + 0.09 - 0.0, (side + 1) * 0.5 - 0.09
            while x < x1:
                zz = z + 0.013
                if li == 0:
                    r = 0.17
                    if x + 2 * r > x1 + 0.09:
                        break
                    cushion((0.34, 0.30, 0.42), (x + r, 0.03, zz + 0.205), "MAT_FnTicking" if side < 0 else "MAT_FnCard", 0.1, r=0.11, wrinkle=0.012, n=9, seed=li + int(x * 9))
                    x += 0.37
                    continue
                kind = rng.choice(("jar", "tin", "bottle", "jar", "crock")) if li != 2 else rng.choice(("tin", "jar"))
                r = {"jar": 0.055, "tin": 0.048, "bottle": 0.038, "crock": 0.080}[kind]
                for y in ((0.12, -0.05) if kind == "bottle" else (-0.02,) if kind != "crock" else (0.06,)):
                    if kind == "jar":
                        turn([(0, 0), (r * 0.92, 0), (r, 0.012), (r, 0.135), (r * 0.74, 0.158), (0, 0.158)], rng.choice(("MAT_FnGlassAmber", "MAT_FnGlassGreen", "MAT_FnGlassAmber")), (x + r, y, zz), segs=14)
                        cyl(r * 0.80, 0.022, (x + r, y, zz + 0.168), NICKEL, segs=14)
                        box((0.05, 0.003, 0.045), (x + r, y - r, zz + 0.075), "MAT_FnPaper", 0.0)
                    elif kind == "tin":
                        for k in range(2):
                            m = rng.choice(("MAT_FnRed", "MAT_FnYellow", "MAT_FnEnamelBlue", "MAT_FnEnamelGreen"))
                            cyl(r, 0.112, (x + r, y, zz + 0.057 + 0.114 * k), m, segs=18)
                            for q in (0.112,):
                                ring(r, 0.0025, (x + r, y, zz + 0.114 * k + q), NICKEL, a=16, b=4)
                    elif kind == "bottle":
                        bottle(x + r, y, zz, r, 0.30, rng.choice(("MAT_FnGlassGreen", "MAT_FnGlassAmber")))
                    else:
                        turn([(0, 0), (r * 0.8, 0), (r, 0.03), (r, 0.15), (r * 0.8, 0.18), (r * 0.8, 0.20), (0, 0.20)], "MAT_FnTerracotta", (x + r, y, zz), segs=22)
                        cyl(r * 0.84, 0.02, (x + r, y, zz + 0.21), W, segs=18, bevel=0.004)
                x += 2 * r + rng.uniform(0.008, 0.05)


def wardrobe():
    """Armari de dues portes d'arrel amb costats de canya i cercle de llautó."""
    w, d = 1.26, 0.72
    slab(w - 0.10, d - 0.08, 0, 0.09, LAC, 0.10, 0.004, (0, 0.01), corners=(1, 1, 0, 0))
    slab(w - 0.02, d - 0.04, 0.09, 1.90, W, 0.12, 0.006, (0, 0.01), corners=(1, 1, 0, 0))
    for ww, z0, z1, m in ((w, 1.90, 1.945, LAC), (w - 0.18, 1.945, 1.985, W), (w - 0.44, 1.985, 2.025, BURL)):
        slab(ww, d, z0, z1, m, 0.13, 0.006, corners=(1, 1, 0, 0))
    slab(w - 0.008, d - 0.026, 0.105, 0.118, G, 0.12, 0.002, (0, 0.007), corners=(1, 1, 0, 0))
    slab(w - 0.008, d - 0.026, 1.880, 1.893, G, 0.12, 0.002, (0, 0.007), corners=(1, 1, 0, 0))
    y = -d / 2 + 0.028
    for s in (-1, 1):
        box((0.462, 0.024, 1.72), (s * 0.235, y - 0.006, 1.0), BURL, 0.004)
        for i in range(3):
            box((0.012, 0.010, 1.72), (s * (0.40 + 0.030 * i), y - 0.020, 1.0), LAC if i % 2 else G, 0.003)
        half_pull(s * 0.003, y - 0.018, 1.02, 0.10, s)
    fan(0, 1.52, 0.24, y - 0.016, G, 9, 0.008)
    fan(0, 0.24, 0.24, y - 0.016, G, 9, 0.008)


def piano():
    """Piano de cua de lacat negre amb la tapa oberta i la seva banqueta."""
    def outline(g=0.0):
        pts = [(-0.75 - g, -0.95), (0.75 + g, -0.95), (0.75 + g, -0.35), (0.72 + g, 0.10), (0.55 + g, 0.42), (0.28 + g, 0.62), (0.10 + g, 0.88)]
        pts += [(-0.33 + (0.43 + g) * cos(a), 0.92 + (0.27 + g) * sin(a)) for a in (0.25, 0.7, 1.15, pi / 2, 2.0, 2.45, 2.9)]
        return pts + [(-0.75 - g, 0.90)]

    def plate_(z0, z1, mat, g=0.0, cut=None):
        pts = [q for q in outline(g) if cut is None or q[1] > cut]
        if cut is not None:
            pts = [(-0.75 - g, cut), (0.75 + g, cut)] + pts
        F.add(loft([[(x, y, z) for x, y in pts] for z in (z0, z1)], "Caixa", mat))
    plate_(0.62, 0.94, LAC, 0.0, -0.62)
    plate_(0.655, 0.665, G, 0.003, -0.623)
    plate_(0.941, 0.944, "MAT_FnGilt", -0.045, -0.50)
    for i in range(26):
        x = -0.66 + 0.050 * i
        box((0.003, max(0.25, 1.30 - 0.036 * i), 0.003), (x, -0.40 + max(0.25, 1.30 - 0.036 * i) / 2, 0.956), NICKEL, 0.0, (0, 0, -0.10))
    box((1.36, 0.05, 0.035), (0, -0.42, 0.955), IRON, 0.006)
    box((1.50, 0.35, 0.10), (0, -0.78, 0.66), LAC, 0.010)
    for s in (-1, 1):
        box((0.085, 0.36, 0.20), (s * 0.708, -0.78, 0.79), LAC, 0.020, segs=3)
    box((1.33, 0.16, 0.022), (0, -0.865, 0.722), "MAT_FnLinen", 0.002)
    for i in range(1, 52):
        box((0.0014, 0.162, 0.0024), (-0.665 + 1.33 * i / 52, -0.865, 0.7330), LAC, 0.0)
        if i % 7 not in (3, 0):
            box((0.013, 0.095, 0.016), (-0.665 + 1.33 * i / 52, -0.832, 0.740), LAC, 0.002)
    box((1.33, 0.020, 0.13), (0, -0.770, 0.80), LAC, 0.004)
    box((1.33, 0.13, 0.016), (0, -0.70, 0.868), LAC, 0.004)
    box((0.62, 0.014, 0.23), (0, -0.505, 1.065), LAC, 0.006, (-0.22, 0, 0))
    for s in (-1, 1):
        box((0.205, 0.0015, 0.265), (s * 0.106, -0.522, 1.085), "MAT_FnPaper", 0.0, (-0.22, 0, 0))
    # Tapa oberta, amb frontissa al costat recte
    with group((-0.75, 0, 0.952), (0, -0.62, 0)):
        with group((0.75, 0, 0)):
            plate_(0.0, 0.022, LAC, 0.008, -0.50)
    pipe([(0.30, -0.10, 0.95), (0.16, -0.10, 1.62)], 0.009, G, 0, 8, 1)
    for x, y in ((-0.60, -0.55), (0.60, -0.55), (-0.32, 0.85)):
        slab(0.15, 0.15, 0.09, 0.63, LAC, 0.02, 0.006, (x, y))
        for i in range(3):
            slab(0.156, 0.156, 0.13 + 0.03 * i, 0.137 + 0.03 * i, G, 0.02, 0.001, (x, y))
        cyl(0.030, 0.022, (x, y, 0.030), G, (0, pi / 2, 0), 16)
        cyl(0.016, 0.07, (x, y, 0.065), G, segs=12)
    box((0.05, 0.05, 0.44), (0, -0.42, 0.42), LAC, 0.004)
    box((0.22, 0.09, 0.08), (0, -0.43, 0.18), LAC, 0.010)
    for x in (-0.06, 0, 0.06):
        box((0.022, 0.13, 0.012), (x, -0.52, 0.155), G, 0.004)
    slab(0.80, 0.36, 0.40, 0.46, LAC, 0.05, 0.006, (0, -1.38))
    cushion((0.76, 0.33, 0.07), (0, -1.38, 0.485), RED, 0.3, r=0.03, wrinkle=0.0015, n=12, piping=GOLD)
    for s in (-1, 1):
        for t in (-1, 1):
            sabre(s * 0.33, -1.38 + t * 0.12, 0.41, s * 0.02, t * 0.03, 0.022)



ASSETS = {"AD_BanquetTable4m": table, "AD_DiningChair": chair, "AD_Bed": bed, "AD_DeskVIP": desk, "AD_Safe": safe, "AD_Sofa": sofa, "AD_Armchair": armchair,
          "AD_CoffeeTable": coffee_table, "AD_ConsoleCabinet": console, "AD_DisplayCabinet": display, "AD_Rug": rug, "AD_Nightstand": nightstand,
          "AD_PlateSetting": plate, "AD_BookStack": book_stack, "AD_KitchenCounter": counter, "AD_SinkCounter": sink, "AD_RangeOven": range_oven,
          "AD_Refrigerator": fridge, "AD_PantryShelf": pantry, "AD_Wardrobe": wardrobe, "AD_GrandPiano": piano}
_ = (ALA, cup)
