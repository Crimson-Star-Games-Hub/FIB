"""Obra: formigonera, bastides, puntals, materials apilats i maquinària petita."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector

from furn_camp import chain
from furn_lib import ball, bar, cushion, cyl, group, picture, pipe, ring, sheet, turn
from furn_plant import X90, Y90, belt, bolts, motor, pallet, rods, wheel
from res_industria_lib import beam, box, cloth_sack, door, louvre, prism, rect, rrect, rubble, shell, solid, tyre

FAMILY = "industria"
GRY, RED, YEL, ORG, BLU = "MAT_FnGrey", "MAT_FnPaintRed", "MAT_RvPaintYellow", "MAT_RvPaintOrange", "MAT_FnEnamelBlue"
IRON, STL, CAST, RST, RUB, GALV, ALU = "MAT_FnIron", "MAT_FnSteel", "MAT_RvCastIron", "MAT_FnRust", "MAT_FnRubber", "MAT_RvGalvanized", "MAT_RvAluminium"
PINE, PLANK, CONC, GYP, BRICK, SHADOW = "MAT_FnPine", "MAT_RvWoodGrey", "MAT_RvConcrete", "MAT_RvGypsum", "MAT_RvBrickPlain", "MAT_FnShadow"


def cement_mixer():
    """Formigonera de tambor basculant, amb crostes de morter."""
    for s in (-1, 1):
        pipe([(s * 0.36, -0.42, 0.04), (s * 0.34, -0.10, 0.62), (s * 0.34, 0.02, 0.88)], 0.024, YEL, 0.05, 12)
        pipe([(s * 0.36, 0.42, 0.17), (s * 0.34, 0.10, 0.62), (s * 0.34, 0.02, 0.88)], 0.024, YEL, 0.05, 12)
        tyre(0.17, 0.07, (s * 0.43, 0.44, 0.17), rim=YEL)
        box((0.14, 0.16, 0.012), (s * 0.36, -0.42, 0.014), YEL, 0.003)
        cyl(0.050, 0.09, (s * 0.35, 0.02, 0.90), IRON, Y90, 18, 0.006)
    cyl(0.018, 0.90, (0, 0.44, 0.17), STL, Y90, 10)
    cyl(0.020, 0.70, (0, -0.30, 0.29), YEL, Y90, 10)
    # Forca en U i tambor inclinat cap al davant
    with group((0, 0.02, 0.90), (0.62, 0, 0)):
        pipe([(-0.34, 0, 0), (-0.42, 0, -0.10), (-0.36, 0, -0.42), (0, 0, -0.50), (0.36, 0, -0.42), (0.42, 0, -0.10), (0.34, 0, 0)], 0.026, YEL, 0.14, 12)
        turn([(0, -0.40), (0.17, -0.40), (0.24, -0.375), (0.325, -0.14), (0.335, -0.02), (0.330, 0.06), (0.215, 0.37), (0.215, 0.41), (0.228, 0.415), (0.228, 0.425), (0.205, 0.425), (0.203, 0.36),
              (0.315, 0.05), (0.318, -0.02), (0.305, -0.14), (0.22, -0.35), (0, -0.36)], ORG, segs=40, angle=40)
        turn([(0.334, -0.075), (0.350, -0.075), (0.350, -0.035), (0.334, -0.035)], CAST, segs=40)
        rods([((0.352 * cos(tau * i / 44), 0.352 * sin(tau * i / 44), -0.075), (0.352 * cos(tau * i / 44), 0.352 * sin(tau * i / 44), -0.035), 0.018) for i in range(44)], CAST)
        cyl(0.060, 0.12, (0, 0, -0.45), CAST, segs=18)
        for i in range(3):
            a = tau * i / 3
            bar((0.26 * cos(a), 0.26 * sin(a), -0.18), (0.21 * cos(a + 0.7), 0.21 * sin(a + 0.7), 0.24), 0.10, 0.008, IRON, 0.0)
        # Morter enganxat al coll
        rng = random.Random(6)
        for i in range(22):
            a = rng.uniform(0, tau)
            ball(rng.uniform(0.012, 0.030), (0.212 * cos(a), 0.212 * sin(a), 0.40 + rng.uniform(-0.05, 0.02)), CONC, (1, 1, 0.6), 6)
    with group((0, 0.02, 0.90), (0.62, 0, 0)):
        turn([(0, 0.02), (0.16, 0.0), (0.26, -0.04), (0.29, -0.09), (0, -0.09)], CONC, segs=22, angle=70)
    # Volant de bolcada i motor en caixa
    with group((-0.50, 0.02, 0.90), Y90):
        ring(0.21, 0.013, (0, 0, 0), IRON, a=30)
        for i in range(4):
            a = tau * i / 4 + 0.4
            pipe([(0, 0, 0.0), (0.21 * cos(a), 0.21 * sin(a), 0)], 0.009, IRON, 0, 8, 1)
        cyl(0.030, 0.12, (0, 0, 0.03), IRON, segs=14)
    solid([rrect(0.20, 0.34, 0.60, 0.04, 0.48, 0.10), rrect(0.22, 0.36, 0.63, 0.04, 0.48, 0.10), rrect(0.22, 0.36, 0.90, 0.04, 0.48, 0.10), rrect(0.18, 0.30, 0.95, 0.04, 0.48, 0.10)], YEL)
    louvre(0.48, -0.081, 0.78, 0.13, 0.14, 5, YEL)
    box((0.05, 0.020, 0.05), (0.48, -0.086, 0.655), "MAT_RvPlasticBlack", 0.004)
    cyl(0.011, 0.016, (0.48, -0.098, 0.655), "MAT_RvPlasticRed", X90, 10)


def scaffold():
    """Mòdul de bastida de 2,4 × 0,8 × 2 m amb plataforma, barana i escala; s'apila cada 2 m."""
    X, Y, H = 1.2, 0.40, 2.0
    for x in (-X, X):
        for y in (-Y, Y):
            cyl(0.024, H - 0.06, (x, y, H / 2 + 0.03), GALV, segs=12)
            cyl(0.017, 0.16, (x, y, H + 0.04), STL, segs=10)
            cyl(0.016, 0.10, (x, y, 0.05), STL, segs=10)
            box((0.14, 0.14, 0.010), (x, y, 0.005), STL, 0.002)
            turn([(0.017, 0), (0.034, 0), (0.034, 0.022), (0.017, 0.022)], RST, (x, y, 0.082), segs=8)
        for z in (0.30, 1.05, 1.80):
            cyl(0.019, 0.76, (x, 0, z), GALV, X90, 10)
        rods([((x, -Y, 0.34), (x, 0, 1.02), 0.022), ((x, Y, 0.34), (x, 0, 1.02), 0.022)], GALV)
    rods([((-X, Y + 0.030, 0.30), (X, Y + 0.030, 1.80), 0.026), ((X, Y + 0.056, 0.30), (-X, Y + 0.056, 1.80), 0.026)], GALV)
    for y in (-Y, Y):
        cyl(0.019, 2 * X, (0, y, 1.80 - 0.045), GALV, Y90, 10)
    for x in (-X, X):
        for y in (-Y, Y):
            box((0.066, 0.066, 0.075), (x, y, 1.778), RST, 0.008)
    # Taulons, un de desplaçat
    for i, (y, dx, r) in enumerate(((-0.265, 0.03, 0.008), (0.0, -0.06, -0.012), (0.262, 0.10, 0.02))):
        box((2.62, 0.235, 0.045), (dx, y, 1.843), PLANK, 0.006, (0, 0, r))
        for s in (-1, 1):
            box((0.028, 0.238, 0.049), (dx + s * 1.27, y + s * r * 1.27, 1.843), RST, 0.001, (0, 0, r), 1)
    # Escaleta interior
    for s in (-1, 1):
        bar((0.45, 0.10 + s * 0.15, 0.02), (0.98, 0.10 + s * 0.15, 1.80), 0.022, 0.050, GALV)
    for i in range(6):
        t = (i + 0.6) / 6.3
        cyl(0.012, 0.31, (0.45 + 0.53 * t, 0.10, 0.02 + 1.78 * t), GALV, X90, 8)
    # Galleda penjada
    with group((-0.62, -0.47, 1.02)):
        turn([(0, 0), (0.105, 0), (0.135, 0.25), (0.142, 0.255), (0.130, 0.255), (0.102, 0.012), (0, 0.012)], "MAT_RvPlasticBlack", segs=22)
        cyl(0.122, 0.01, (0, 0, 0.19), CONC, segs=20)
        pipe([(-0.135, 0, 0.24), (-0.10, 0, 0.40), (0, 0, 0.47), (0.10, 0, 0.40), (0.135, 0, 0.24)], 0.004, STL, 0.08, 6)
        pipe([(0, -0.005, 0.46), (0, 0.045, 0.52), (0, 0.075, 0.73), (0, 0.09, 0.745)], 0.007, STL, 0.03, 8)


def props():
    """Quatre puntals telescòpics: tres de drets sota una sopanda i un de recolzat."""
    H = 2.60
    def prop(z1, neck):
        box((0.12, 0.12, 0.008), (0, 0, 0.004), RED, 0.002)
        cyl(0.029, neck, (0, 0, neck / 2), RED, segs=16)
        turn([(0.029, neck - 0.22), (0.037, neck - 0.22), (0.037, neck - 0.02), (0.029, neck - 0.02)], STL, segs=18)
        turn([(0.030, neck - 0.09), (0.055, neck - 0.09), (0.055, neck - 0.06), (0.030, neck - 0.06)], CAST, segs=10)
        for s in (-1, 1):
            cyl(0.008, 0.09, (s * 0.085, 0, neck - 0.075), CAST, Y90, 8)
        cyl(0.022, z1 - neck, (0, 0, (z1 + neck) / 2 - 0.004), GALV, segs=14)
        n = int((z1 - neck - 0.15) / 0.11)
        for i in range(n):
            cyl(0.0065, 0.046, (0, 0, neck + 0.10 + 0.11 * i), SHADOW, X90, 8)
        pipe([(-0.06, 0, neck + 0.005), (0.06, 0, neck + 0.005), (0.075, 0, neck - 0.02), (0.075, 0, neck - 0.12)], 0.006, STL, 0.02, 6)
        box((0.12, 0.12, 0.008), (0, 0, z1 - 0.004), GALV, 0.002)
    for i, x in enumerate((-1.05, 0.02, 1.08)):
        with group((x, 0.02 * (i - 1), 0), (0, 0, 0.7 * i)):
            prop(H, 1.62 + 0.05 * i)
    box((2.75, 0.075, 0.16), (0, 0, H + 0.081), PLANK, 0.006)
    for x in (-0.75, 0.40):
        box((0.10, 1.05, 0.075), (x, 0, H + 0.200), PINE, 0.005)
    with group((0.48, -0.56, 0.012), (-0.165, 0.0, 0)):
        prop(2.72, 1.70)
    with group((-0.55, -0.98, 0.0605), (0, pi / 2, 0.10)):
        with group(rot=(0, 0, pi / 2)):
            prop(1.72, 1.50)


def ladder_wood():
    """Escala de fusta de dues fulles, oberta, amb un graó trencat i pintura."""
    H, sp = 1.95, 0.42
    for q in (-1, 1):
        w0, w1 = 0.50, 0.32
        at = lambda s, z: (s * (w0 + (w1 - w0) * z / H) / 2, q * sp * (1 - z / H) + q * 0.024, z)
        for s in (-1, 1):
            bar(at(s, 0.004), at(s, H), 0.030, 0.065, "MAT_FnOak", 0.004)
        for i in range(6):
            z = 0.28 + 0.29 * i
            a, b = at(-1, z), at(1, z)
            if q < 0:
                if i == 2:
                    box((0.17, 0.085, 0.022), (a[0] + 0.095, a[1], z - 0.022), "MAT_FnOak", 0.003, (0, 0.28, 0))
                    continue
                box((b[0] - a[0] - 0.026, 0.085, 0.024), (0, a[1], z), "MAT_FnOak", 0.004)
            elif i % 2 == 0:
                box((b[0] - a[0] - 0.026, 0.022, 0.045), (0, a[1], z), "MAT_FnOak", 0.003)
    box((0.38, 0.13, 0.026), (0, 0, H + 0.012), "MAT_FnOak", 0.005)
    for s in (-1, 1):
        cyl(0.012, 0.09, (s * 0.185, 0, H - 0.05), STL, X90, 10)
    chain((0.19, -0.23, 0.95), (0.19, 0.23, 0.95), 0.014)
    with group((0.02, 0.0, H + 0.025)):
        turn([(0, 0), (0.055, 0), (0.055, 0.11), (0.059, 0.113), (0.050, 0.113), (0.050, 0.09), (0, 0.09)], GALV, segs=20)
        box((0.03, 0.05, 0.05), (0.056, 0, 0.05), "MAT_RvPaintCream", 0.004)
        pipe([(0.0, 0.0, 0.09), (0.05, 0.02, 0.20)], 0.009, PINE, 0, 8, 1)


def ladder_alu():
    """Escala d'alumini de dos trams, per recolzar: el peu a y = -0,75 i el cap a y = +0,35."""
    a = 0.285
    with group((0, -0.75, 0.0), (-a, 0, 0)):
        for k, (w, y, z0, z1) in enumerate(((0.44, 0.0, 0.03, 3.0), (0.38, -0.058, 1.10, 3.95))):
            for s in (-1, 1):
                x = s * w / 2
                prism([(x - 0.012, y - 0.030), (x + 0.012, y - 0.030), (x + 0.012, y - 0.024), (x + 0.003, y - 0.022), (x + 0.003, y + 0.022), (x + 0.012, y + 0.024), (x + 0.012, y + 0.030),
                       (x - 0.012, y + 0.030), (x - 0.012, y + 0.024), (x - 0.003, y + 0.022), (x - 0.003, y - 0.022), (x - 0.012, y - 0.024)], "z", z0, z1, ALU)
                if k == 0:
                    box((0.040, 0.075, 0.055), (x, y, 0.040), RUB, 0.008, (a, 0, 0))
                else:
                    box((0.034, 0.066, 0.030), (x, y, z1), "MAT_RvPlasticBlack", 0.005)
            for i in range(int((z1 - z0 - 0.1) / 0.28)):
                cyl(0.015, w - 0.004, (0, y, z0 + 0.22 + 0.28 * i), ALU, Y90, 10)
        for s in (-1, 1):
            box((0.05, 0.105, 0.05), (s * 0.215, -0.030, 1.13), STL, 0.004)
            box((0.05, 0.105, 0.05), (s * 0.215, -0.030, 2.96), STL, 0.004)
        pipe([(0.12, -0.02, 2.90), (0.12, 0.05, 2.70), (0.13, 0.045, 1.60), (0.10, 0.06, 1.15), (0.14, 0.05, 0.75)], 0.006, "MAT_RvRope", 0.1, 6)


def trestles():
    """Dos cavallets amb taulons, una serra i restes de pintura."""
    for sx in (-1, 1):
        x = sx * 0.78
        box((0.085, 0.92, 0.085), (x, 0, 0.72), PINE, 0.005)
        for sy in (-1, 1):
            for q in (-1, 1):
                bar((x + q * 0.27, sy * 0.42, 0.004), (x + q * 0.050, sy * 0.36, 0.745), 0.034, 0.075, PINE, 0.004)
            bar((x - 0.185, sy * 0.412, 0.30), (x + 0.185, sy * 0.412, 0.30), 0.022, 0.060, PINE, 0.003)
        bar((x, -0.40, 0.31), (x, 0.40, 0.31), 0.06, 0.022, PINE, 0.003)
    for i, (y, dx) in enumerate(((-0.255, 0.05), (0.0, -0.07), (0.255, 0.02))):
        box((2.45, 0.240, 0.040), (dx, y, 0.7845), PLANK, 0.006, (0, 0, (0.006, -0.008, 0.004)[i]))
    # Xerrac
    with group((-0.35, -0.10, 0.8065), (0, 0, 0.3)):
        prism([(-0.28, -0.035), (0.28, -0.065), (0.28, 0.065), (-0.28, 0.030)], "z", 0.0, 0.0025, STL)
        prism([(0.26, -0.070), (0.38, -0.085), (0.42, -0.04), (0.40, 0.05), (0.33, 0.075), (0.26, 0.066), (0.30, 0.03), (0.355, 0.025), (0.365, -0.035), (0.31, -0.035)], "z", 0.0005, 0.024, "MAT_FnOak")
    # Llata a mig tallar, llapis i pot
    box((1.25, 0.07, 0.035), (0.35, 0.18, 0.8225), PINE, 0.003, (0, 0, 0.07))
    cyl(0.004, 0.17, (0.10, -0.30, 0.8095), RED, (pi / 2, 0, 1.0), 6)
    turn([(0, 0), (0.085, 0), (0.085, 0.19), (0.090, 0.193), (0.078, 0.193), (0.078, 0.16), (0, 0.16)], GALV, (0.72, -0.20, 0.806), segs=24)
    cyl(0.0855, 0.10, (0.72, -0.20, 0.89), "MAT_RvPaintCream", segs=24)
    box((0.045, 0.012, 0.22), (0.735, -0.20, 1.02), PINE, 0.004, (0.1, 0.35, 0))


BW, BD, BH = 0.24, 0.115, 0.052


def bricks(items, mat=BRICK):
    """Maons calats en una sola malla: (centre, gir z, dret)."""
    rows = []
    for c, rz, up in items:
        d = Vector((cos(rz), sin(rz), 0)) if not up else Vector((0, 0, 1))
        rows.append((Vector(c) - d * BW / 2, Vector(c) + d * BW / 2, d))
    for (a, b, d), (c, rz, up) in zip(rows, items):
        with group(c, (0, 0, rz) if not up else (0.0, pi / 2, rz)):
            box((BW, BD, BH), (0, 0, 0), mat, 0.0)


def brick_faces(c, rz, tilt=(0, 0)):
    """Maó proper amb els forats a la vista."""
    with group(c, (tilt[0], tilt[1], rz)):
        box((BW, BD, BH), (0, 0, 0), BRICK, 0.004, segs=1)
        for i in range(3):
            for s in (-1, 1):
                box((0.052, 0.034, 0.003), (-0.074 + 0.074 * i, s * 0.024, BH / 2 + 0.0004), SHADOW, 0.0)


def brick_pallet():
    """Palet de maons fleixat, amb la filera de dalt començada."""
    rng = random.Random(8)
    pallet(1.05, 0.98)
    z0 = 0.144
    for k in range(9):
        for i in range(4):
            for j in range(8):
                edge = i in (0, 3) or j in (0, 7) or k == 8
                if not edge or (k == 8 and (i > 1 or j > 4) and rng.random() < 0.72):
                    continue
                g = 0.0025
                x, y = -0.366 + 0.244 * i, -0.413 + 0.118 * j
                with group((x + rng.uniform(-g, g), y + rng.uniform(-0.001, 0.001), z0 + BH / 2 + k * (BH + 0.0015)), (0, 0, rng.uniform(-0.01, 0.01))):
                    box((BW, BD, BH), (0, 0, 0), BRICK, 0.0)
    box((0.70, 0.66, 8 * BH), (0, 0, z0 + 4 * BH), BRICK, 0.0)
    top = z0 + 9 * (BH + 0.0015)
    for i, (x, y, r) in enumerate(((-0.30, -0.20, 0.3), (-0.05, -0.30, 1.4), (-0.28, 0.05, -0.2))):
        brick_faces((x, y, top + BH / 2 + 0.001), r)
    zt = z0 + 8 * (BH + 0.0015)
    for y in (-0.22, 0.24):
        pts = [(-0.4925, y, 0.13), (-0.4925, y, zt), (0.4925, y, zt), (0.4925, y, 0.13)]
        for a, b in zip(pts[::2], pts[1::2]):
            box((0.002, 0.018, zt - 0.10), (a[0] if a[0] < 0 and b[0] < 0 else 0.4925, y, (zt + 0.10) / 2), IRON, 0.0)
    for i, (x, y, r, t) in enumerate(((0.62, -0.60, 0.5, (0, 0)), (0.40, -0.68, -0.4, (0, 0)), (-0.60, -0.62, 1.1, (0.4, 0)))):
        brick_faces((x, y, BH / 2 if not t[0] else 0.045), r, t)


def brick_pile():
    """Pila de maons solta, mig esfondrada."""
    rng = random.Random(21)
    for k in range(5):
        for i in range(3 if k < 3 else 2):
            for j in range(4 if k < 4 else 2):
                swap = k % 2
                x, y = (-0.50 + 0.246 * i, 0.02 + 0.121 * j) if not swap else (-0.555 + 0.121 * (i * 2), 0.085 + 0.246 * (j % 2))
                if swap:
                    for h in (0, 1):
                        if j < 2:
                            with group((x + 0.121 * h, y, BH / 2 + k * (BH + 0.001)), (0, 0, pi / 2 + rng.uniform(-0.03, 0.03))):
                                box((BW, BD, BH), (0, 0, 0), BRICK, 0.0)
                else:
                    with group((x, y, BH / 2 + k * (BH + 0.001)), (0, 0, rng.uniform(-0.03, 0.03))):
                        box((BW, BD, BH), (0, 0, 0), BRICK, 0.0)
    for k, n in enumerate((17, 12, 8, 4)):
        for i in range(n):
            a, q = tau * i / n + rng.uniform(-0.25, 0.25), (1 - 0.26 * k) * (0.25 + 0.75 * rng.random() ** 0.6)
            t = 0.06 if k == 0 else 0.30
            brick_faces((0.27 + 0.48 * q * cos(a), -0.14 + 0.36 * q * sin(a), 0.034 + 0.056 * k), rng.uniform(0, 3), (rng.uniform(-t, t), rng.uniform(-t, t)))
    rubble(26, 0.70, 0.50, 0.0, 0.03, 0.08, (BRICK, GYP), 4)


def cement_sacks():
    """Sacs de ciment apilats, un d'obert amb la pols escampada."""
    pallet(1.10, 0.92)
    k = 0
    for lay in range(4):
        for i in range(2):
            if lay == 3 and i == 1:
                continue
            for j in range(1):
                with group((-0.265 + 0.53 * i + 0.012 * ((k * 7) % 3 - 1), 0.01 * ((k * 5) % 3 - 1), 0.142 + 0.122 * lay), (0, 0, 0.03 * ((k * 3) % 5 - 2))):
                    cushion((0.50, 0.76, 0.135), (0, 0, 0.0675), "MAT_FnPaperOld", puff=0.18, r=0.058, wrinkle=0.010, n=9, seed=k)
                    for s in (-1, 1):
                        box((0.42, 0.030, 0.012), (0, s * 0.385, 0.066), "MAT_FnPaper", 0.003)
                k += 1
    with group((-0.265, 0.0, 0.142 + 0.366 + 0.150), (0, 0, 0.05)):
        picture(0.34, 0.46, (0, 0, 0.004), "MAT_RvTex_ind_saco_cemento", (-pi / 2, 0, 0))
    with group((0.36, -0.80, 0.0), (0, 0, 0.6)):
        cushion((0.48, 0.70, 0.13), (0, 0, 0.065), "MAT_FnPaperOld", puff=0.10, r=0.055, wrinkle=0.018, n=10, seed=30, sag=0.03)
        with group((0, -0.34, 0.06)):
            sheet(lambda u, v: ((u - 0.5) * (0.42 + 0.06 * v), -0.10 * v, 0.045 * cos(u * pi * 2) * (0.4 + v) + 0.02), 14, 3, 0.004, "MAT_FnPaperOld")
        turn([(0.30, -0.0), (0.20, 0.022), (0.09, 0.085), (0, 0.10)], GYP, (0.02, -0.50, 0.0), segs=22, angle=80)
    with group((-0.62, -0.62, 0), (0, 0, -0.5)):
        bar((0, 0.10, 0.03), (0.05, -0.55, 0.05), 0.03, 0.03, PINE)
        prism([(-0.12, 0.04), (0.12, 0.04), (0.13, 0.30), (0.05, 0.36), (-0.05, 0.36), (-0.13, 0.30)], "z", 0.012, 0.018, STL)


def girder_stack():
    """Bigues d'acer apilades sobre dorments."""
    for x in (-1.25, 1.20):
        box((0.12, 1.05, 0.10), (x, 0, 0.05), PLANK, 0.008)
    rng = random.Random(3)
    for i in range(4):
        dx = rng.uniform(-0.14, 0.14)
        beam((-1.95 + dx, -0.36 + 0.24 * i, 0.201), (1.95 + dx, -0.36 + 0.24 * i, 0.201), 0.20, 0.20, RST, 0.015)
    for x in (-1.10, 1.02):
        box((0.09, 0.95, 0.045), (x, 0.0, 0.3245), PLANK, 0.006)
    for i in range(3):
        dx = rng.uniform(-0.2, 0.2)
        beam((-1.75 + dx, -0.25 + 0.24 * i, 0.427), (1.75 + dx, -0.25 + 0.24 * i, 0.427), 0.16, 0.16, "MAT_RvPaintMaroon", 0.012)
    with group((0.1, 0.02, 0.60), (pi / 2, 0, 0.09)):
        beam((-1.55, 0, 0), (1.55, 0, 0), 0.16, 0.16, RST, 0.012)
    chain((-0.62, -0.46, 0.30), (-0.62, -0.62, 0.02), 0.022)
    chain((-0.62, -0.62, 0.022), (-0.10, -0.75, 0.022), 0.022)


def tube(r, l, loc, mat, wall=0.012, segs=22, rz=0.0):
    """Tub buit ajagut al llarg de X."""
    k = r - wall
    with group(loc, (0, 0, rz)):
        turn([(k, -l / 2), (r, -l / 2), (r, l / 2), (k, l / 2), (k, -l / 2)], mat, rot=Y90, segs=segs, angle=35)


def pipe_stack():
    """Tubs de fibrociment i d'acer apilats i falcats."""
    r = 0.155
    for x in (-0.95, 0.95):
        box((0.10, 1.75, 0.07), (x, 0, 0.035), PLANK, 0.006)
        for s in (-1, 1):
            prism([(s * 0.80, 0.069), (s * 0.63, 0.069), (s * 0.80, 0.20)], "x", x - 0.045, x + 0.045, PINE)
    rng = random.Random(12)
    for k, n in enumerate((4, 3, 2)):
        for i in range(n):
            y = (i - (n - 1) / 2) * r * 2.02
            tube(r, 2.9, (rng.uniform(-0.12, 0.12), y, 0.071 + r + k * r * 1.755), CONC if (i + k) % 3 else "MAT_RvConcreteDark", 0.020, 24)
    for i in range(3):
        tube(0.045, 3.1, (0.05 * i, -0.98 - 0.093 * i, 0.046), RST, 0.005, 14, 0.01 * i)
    tube(0.045, 3.0, (0.10, -1.03, 0.127), RST, 0.005, 14, 0.03)


def plank_stack():
    """Taulons d'encofrar apilats, amb llistons i claus rovellats."""
    rng = random.Random(5)
    for x in (-0.95, 0.0, 0.95):
        box((0.09, 0.98, 0.075), (x, 0, 0.0375), PINE, 0.005)
    z = 0.076
    for k in range(6):
        for i in range(4 if k < 5 else 2):
            l = rng.uniform(2.35, 2.75)
            box((l, 0.222, 0.036), (rng.uniform(-0.09, 0.09), -0.348 + 0.232 * i, z + 0.018), (PLANK, "MAT_RvPlywood", PLANK)[(i * 2 + k) % 3], 0.004, (0, 0, rng.uniform(-0.003, 0.003)), 1)
        z += 0.0365
        if k in (1, 3):
            for x in (-0.95, 0.95):
                box((0.05, 0.94, 0.024), (x, 0, z + 0.012), PINE, 0.002, segs=1)
            z += 0.0245
    with group((0.10, 0.16, z + 0.034), (0.10, 0.012, 0.16)):
        box((2.3, 0.20, 0.034), (0, 0, 0), PLANK, 0.004)
        for x in (-0.95, -0.90, 0.92):
            cyl(0.0022, 0.075, (x, 0.02, 0.035), RST, (0.2, 0.3, 0), 6)
    with group((0.55, -0.62, 0.0), (0.95, 0, 0)):
        box((1.75, 0.20, 0.034), (0, 0.10, 0.02), PLANK, 0.004)


def mortar_barrow():
    """Carretó d'obra amb morter endurit i una pala clavada."""
    outer = [rect(0.40, 0.42, 0.34, 0, 0.06), rect(0.62, 0.88, 0.62, 0, 0.0)]
    inner = [rect(0.606, 0.866, 0.62, 0, 0.0), rect(0.388, 0.408, 0.352, 0, 0.06)]
    shell(outer, inner, "MAT_FnEnamelGreen", 30)
    pipe([(-0.31, -0.44, 0.622), (0.31, -0.44, 0.622), (0.31, 0.44, 0.622), (-0.31, 0.44, 0.622), (-0.31, -0.42, 0.622)], 0.011, "MAT_FnEnamelGreen", 0.05, 8)
    for s in (-1, 1):
        pipe([(s * 0.06, 0.64, 0.20), (s * 0.17, 0.32, 0.315), (s * 0.24, -0.35, 0.345), (s * 0.27, -0.62, 0.52), (s * 0.27, -0.88, 0.55)], 0.017, IRON, 0.08, 10)
        pipe([(s * 0.27, -0.76, 0.536), (s * 0.27, -0.90, 0.553)], 0.022, RUB, 0, 12, 1)
        pipe([(s * 0.235, -0.12, 0.33), (s * 0.24, -0.30, 0.018), (s * 0.24, -0.42, 0.018), (s * 0.245, -0.42, 0.36)], 0.014, IRON, 0.05, 10)
    cyl(0.010, 0.50, (0, -0.36, 0.05), IRON, Y90, 8)
    tyre(0.19, 0.075, (0, 0.66, 0.19), rim="MAT_FnGrey")
    cyl(0.010, 0.16, (0, 0.66, 0.19), STL, Y90, 8)
    box((0.16, 0.05, 0.02), (0, 0.44, 0.285), IRON, 0.003)
    def lump(u, v):
        x, y = (u - 0.5) * 0.53, 0.02 + (v - 0.5) * 0.76
        e = (1 - (2 * u - 1) ** 4) * (1 - (2 * v - 1) ** 4)
        return (x, y, 0.545 + 0.10 * e * (0.7 + 0.3 * sin(u * 9 + v * 7)) + 0.012 * sin(v * 17 + u * 5))
    sheet(lump, 12, 14, 0.012, CONC, 60)
    with group((0.05, 0.12, 0.60), (0.42, -0.18, 0.3)):
        prism([(-0.11, -0.16), (0.11, -0.16), (0.12, 0.10), (0.05, 0.15), (-0.05, 0.15), (-0.12, 0.10)], "y", -0.003, 0.003, STL)
        pipe([(0, 0, 0.10), (0, 0.0, 0.20), (0, 0.02, 0.95)], 0.016, PINE, 0.05, 10)
        pipe([(-0.055, 0.02, 1.05), (-0.05, 0.02, 0.98), (0, 0.02, 0.94), (0.05, 0.02, 0.98), (0.055, 0.02, 1.05)], 0.011, PINE, 0.03, 8)
        cyl(0.013, 0.13, (0, 0.02, 1.05), PINE, Y90, 10)


def pulley_bucket():
    """Politja amb corda i cubell; penja del pla superior (z = 0)."""
    box((0.10, 0.10, 0.012), (0, 0, -0.006), IRON, 0.002)
    bolts([(a * 0.034, b * 0.034, -0.014) for a in (-1, 1) for b in (-1, 1)], 0.009, "z", RST)
    pipe([(0, 0, -0.01), (0, 0, -0.06)], 0.010, STL, 0, 10, 1)
    ring(0.026, 0.007, (0, 0, -0.080), STL, X90, 18, 6)
    ring(0.022, 0.006, (0, 0, -0.114), STL, Y90, 16, 6)
    for s in (-1, 1):
        prism([(-0.022, -0.125), (0.022, -0.125), (0.034, -0.20), (0.034, -0.26), (0.018, -0.335), (-0.018, -0.335), (-0.034, -0.26), (-0.034, -0.20)], "y", s * 0.024 - 0.003, s * 0.024 + 0.003, IRON)
    box((0.044, 0.050, 0.014), (0, 0, -0.130), IRON, 0.002)
    turn([(0, -0.016), (0.088, -0.016), (0.090, -0.012), (0.076, 0.0), (0.090, 0.012), (0.088, 0.016), (0, 0.016)], CAST, (0, 0, -0.235), X90, 30, 30)
    cyl(0.010, 0.068, (0, 0, -0.235), STL, X90, 10)
    arc = [(0.083 * cos(a), 0, -0.235 + 0.083 * sin(a)) for a in [pi - pi * i / 10 for i in range(11)]]
    pipe([(-0.083, 0, -1.55)] + arc + [(0.090, 0.0, -1.2), (0.125, 0.02, -1.9), (0.13, 0.0, -2.35)], 0.0095, "MAT_RvRope", 0.05, 8, 2)
    pipe([(0.13, 0.0, -2.33), (0.16, 0.02, -2.40), (0.12, 0.04, -2.46), (0.09, 0.0, -2.38), (0.14, -0.02, -2.34)], 0.010, "MAT_RvRope", 0.04, 8)
    pipe([(-0.083, 0, -1.53), (-0.10, 0.012, -1.58), (-0.085, -0.012, -1.64), (-0.065, 0.010, -1.58), (-0.083, 0, -1.54)], 0.010, "MAT_RvRope", 0.03, 8)
    with group((-0.083, 0, -2.02), (0.0, 0.03, 0.4)):
        turn([(0, 0), (0.115, 0), (0.122, 0.006), (0.150, 0.27), (0.158, 0.275), (0.158, 0.283), (0.146, 0.283), (0.112, 0.014), (0, 0.014)], GALV, segs=28)
        for z in (0.09, 0.18):
            ring(0.1215 + 0.106 * z, 0.0035, (0, 0, z), GALV, a=28, b=6)
        for s in (-1, 1):
            box((0.012, 0.045, 0.045), (s * 0.150, 0, 0.245), IRON, 0.003)
        pipe([(-0.155, 0, 0.245), (-0.145, 0, 0.34), (-0.05, 0, 0.435), (0, 0, 0.445), (0.05, 0, 0.435), (0.145, 0, 0.34), (0.155, 0, 0.245)], 0.0055, STL, 0.05, 8)
        turn([(0.141, 0.22), (0.10, 0.235), (0.03, 0.25), (0, 0.25), (0, 0.20), (0.13, 0.20)], CONC, segs=22, angle=80)


def jackhammer():
    """Martell pneumàtic dret sobre el cisell, recolzat en un cavallet de runa."""
    with group((0, 0.04, 0.03), (-0.20, 0.06, 0.3)):
        turn([(0, 0.0), (0.004, 0.0), (0.016, 0.07), (0.017, 0.34), (0.026, 0.345), (0.026, 0.37), (0, 0.37)], STL, segs=12)
        turn([(0, 0.36), (0.040, 0.36), (0.045, 0.38), (0.045, 0.47), (0.038, 0.48), (0.038, 0.50), (0.052, 0.51), (0.056, 0.53), (0.056, 0.75), (0.050, 0.78), (0.060, 0.79), (0.062, 0.88), (0.045, 0.92), (0, 0.925)], YEL, segs=26, angle=35)
        for s in (-1, 1):
            cyl(0.009, 0.30, (s * 0.062, 0, 0.64), STL, segs=8)
            for z in (0.49, 0.80):
                box((0.034, 0.034, 0.030), (s * 0.058, 0, z), IRON, 0.004)
            pipe([(s * 0.04, 0, 0.885), (s * 0.12, 0, 0.90), (s * 0.25, 0, 0.93)], 0.014, IRON, 0.04, 10)
            pipe([(s * 0.13, 0, 0.902), (s * 0.255, 0, 0.932)], 0.021, RUB, 0, 14, 1)
        pipe([(0.05, 0, 0.93), (0.16, 0, 0.955), (0.22, 0, 0.955)], 0.006, STL, 0.02, 8)
        for i in range(5):
            box((0.060, 0.012, 0.010), (0, -0.052, 0.56 + 0.032 * i), SHADOW, 0.0)
        cyl(0.020, 0.07, (0, 0.070, 0.84), "MAT_FnBrass", X90, 14)
    pipe([(-0.05, 0.31, 0.83), (-0.08, 0.45, 0.80), (-0.12, 0.58, 0.40), (-0.10, 0.50, 0.018), (0.25, 0.38, 0.018), (0.48, 0.10, 0.018), (0.30, -0.28, 0.018), (-0.10, -0.32, 0.018), (-0.42, -0.10, 0.018)], 0.016, RUB, 0.16, 10, 6)
    turn([(0, -0.03), (0.024, -0.03), (0.024, 0.03), (0, 0.03)], "MAT_FnBrass", (-0.43, -0.09, 0.024), (0, pi / 2, 0.55), 14)
    # Bloc de formigó trencat que aguanta la punta
    with group((0, 0.05, 0), (0, 0, 0.4)):
        solid([rect(0.58, 0.40, 0.0), rect(0.56, 0.37, 0.10, 0.01), rect(0.50, 0.33, 0.135, -0.02)], CONC, 20)
    rubble(20, 0.40, 0.30, 0.0, 0.05, 0.13, (CONC,), 9)


def plate_compactor():
    """Safata vibradora de gasolina."""
    solid([rect(0.42, 0.42, 0.0), rect(0.43, 0.56, 0.055), rect(0.43, 0.62, 0.105), rect(0.41, 0.60, 0.105), rect(0.41, 0.46, 0.040)], CAST, 25)
    box((0.30, 0.34, 0.05), (0, 0.02, 0.060), CAST, 0.006)
    turn([(0, -0.13), (0.055, -0.13), (0.060, -0.12), (0.060, 0.12), (0.055, 0.13), (0, 0.13)], CAST, (0, -0.10, 0.130), Y90, 22)
    for sx in (-1, 1):
        for sy in (-1, 1):
            turn([(0.026, 0), (0.030, 0.006), (0.020, 0.028), (0.030, 0.050), (0, 0.056)], RUB, (sx * 0.13, 0.05 + sy * 0.12, 0.084), segs=14)
    box((0.36, 0.36, 0.014), (0, 0.05, 0.146), YEL, 0.004)
    # Motor
    box((0.20, 0.17, 0.13), (0, 0.08, 0.215), CAST, 0.018)
    for i in range(6):
        box((0.13, 0.13, 0.006), (0.01, 0.09, 0.290 + 0.015 * i), GALV, 0.0)
    box((0.10, 0.10, 0.10), (0.01, 0.09, 0.325), CAST, 0.006)
    solid([rrect(0.24, 0.17, 0.375, 0.04, 0, 0.07), rrect(0.26, 0.19, 0.39, 0.04, 0, 0.07), rrect(0.26, 0.19, 0.44, 0.04, 0, 0.07), rrect(0.20, 0.13, 0.465, 0.04, 0, 0.07)], RED, 45)
    cyl(0.026, 0.024, (-0.05, 0.07, 0.473), "MAT_RvPlasticBlack", segs=16)
    turn([(0, 0), (0.085, 0), (0.090, 0.012), (0.075, 0.040), (0, 0.044)], RED, (0, 0.166, 0.235), (-pi / 2, 0, 0), 24)
    turn([(0, -0.05), (0.040, -0.05), (0.045, -0.04), (0.045, 0.04), (0.040, 0.05), (0, 0.05)], RST, (0.135, 0.07, 0.330), X90, 16)
    solid([rrect(0.05, 0.12, 0.15, 0.02, -0.135, -0.02), rrect(0.05, 0.24, 0.17, 0.02, -0.135, -0.01), rrect(0.05, 0.20, 0.27, 0.02, -0.135, 0.02)], YEL)
    # Marc protector i manillar
    pipe([(-0.165, -0.12, 0.15), (-0.165, -0.12, 0.44), (-0.165, 0.10, 0.52), (0.165, 0.10, 0.52), (0.165, -0.12, 0.44), (0.165, -0.12, 0.15)], 0.012, YEL, 0.05, 10)
    pipe([(-0.18, 0.18, 0.15), (-0.19, 0.42, 0.52), (-0.20, 0.72, 0.92), (0.20, 0.72, 0.92), (0.19, 0.42, 0.52), (0.18, 0.18, 0.15)], 0.014, YEL, 0.07, 10)
    cyl(0.020, 0.26, (0, 0.72, 0.92), RUB, Y90, 14)
    for s in (-1, 1):
        cyl(0.022, 0.03, (s * 0.18, 0.18, 0.165), RUB, Y90, 14)


def rubble_sacks():
    """Sacs de runa plens, un de rebentat."""
    mats = ("MAT_RvCanvasSand", "MAT_RvCanvasBlue")
    def sack(x, y, r, h, seed, mat, rot=(0, 0, 0)):
        rng = random.Random(seed)
        ph = [rng.uniform(0, 6) for _ in range(4)]
        rings = []
        for f, t in ((0.62, 0.0), (0.95, 0.06), (1.04, 0.26), (1.02, 0.50), (0.95, 0.72), (0.97, 0.82), (1.05, 0.93), (1.10, 1.0), (1.03, 0.985), (0.93, 0.84), (0.90, 0.74)):
            rings.append([(r * f * (1 + 0.06 * sin(3 * a + ph[0] + t * 3) + 0.035 * sin(7 * a + ph[1])) * cos(a), r * 0.88 * f * (1 + 0.06 * sin(2 * a + ph[2] - t * 2)) * sin(a), h * (t + (0.05 * sin(4 * a + ph[3]) if t > 0.8 else 0)))
                          for a in [tau * i / 26 for i in range(26)]])
        with group((x, y, 0), rot):
            solid(rings, mat, 80)
            with group((0, 0, 0)):
                rubble(18, r * 0.72, r * 0.62, h * 0.70, 0.07, 0.15, (BRICK, GYP, CONC), seed, 0.09)
    sack(-0.36, 0.05, 0.24, 0.52, 1, mats[0], (0, 0.03, 0))
    sack(0.20, 0.16, 0.25, 0.48, 2, mats[0], (0.02, -0.03, 1))
    sack(-0.02, -0.34, 0.22, 0.42, 3, mats[1], (0, 0.04, 2))
    with group((0.62, -0.30, 0.0), (0, 0, -0.6)):
        cloth_sack((0.42, 0.62, 0.24), (0, 0.10, 0), mats[0], 0, 8, 0.05)
        rubble(24, 0.26, 0.20, 0.0, 0.05, 0.13, (BRICK, GYP, CONC), 14, 0.05)


def site_hut():
    """Caseta d'obra de xapa plegada amb porta entreoberta, finestra i esglaó."""
    w, d, h, z0 = 3.40, 2.10, 2.35, 0.20
    m = "MAT_RvPaintSky"
    for s in (-1, 1):
        beam((-w / 2, s * 0.80, 0.14), (w / 2, s * 0.80, 0.14), 0.12, 0.10, IRON)
        for x in (-1.35, 0, 1.35):
            box((0.20, 0.20, 0.08), (x, s * 0.80, 0.04), CONC, 0.008)
    box((w - 0.01, d - 0.01, 0.10), (0, 0, z0 + 0.045), GRY, 0.004)
    # Parets de xapa ondulada
    def corr(x0, x1, y, za, zb, sgn, axis="y"):
        n = max(2, int(abs(x1 - x0) / 0.15))
        a = []
        for i in range(n):
            u = x0 + (x1 - x0) * i / n
            q = (x1 - x0) / n
            a += [(u, 0.0), (u + q * 0.30, 0.0), (u + q * 0.42, 0.028), (u + q * 0.88, 0.028)]
        a += [(x1, 0.0), (x1, -0.030), (x0, -0.030)]
        pts = [(u, y + sgn * v) if axis == "y" else (y + sgn * v, u) for u, v in a]
        prism(pts, "z", za, zb, m, 20)
    zt = z0 + h
    corr(-w / 2 + 0.05, w / 2 - 0.05, d / 2 - 0.045, z0 + 0.08, zt, 1)
    corr(-d / 2 + 0.05, d / 2 - 0.05, w / 2 - 0.045, z0 + 0.08, zt, 1, "x")
    corr(-d / 2 + 0.05, d / 2 - 0.05, -w / 2 + 0.045, z0 + 0.08, zt, -1, "x")
    fy = -d / 2 + 0.045
    corr(-w / 2 + 0.05, -1.18, fy, z0 + 0.08, zt, -1)
    corr(-0.32, 0.16, fy, z0 + 0.08, zt, -1)
    corr(0.16, 1.22, fy, z0 + 0.08, 1.20, -1)
    corr(0.16, 1.22, fy, 2.02, zt, -1)
    corr(1.22, w / 2 - 0.05, fy, z0 + 0.08, zt, -1)
    corr(-1.18, -0.32, fy, 2.27, zt, -1)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.10, 0.10, h - 0.02), (sx * (w / 2 - 0.045), sy * (d / 2 - 0.045), z0 + h / 2 + 0.02), GRY, 0.006)
    # Sostre amb caiguda enrere
    prism([(-d / 2 - 0.16, zt + 0.13), (-d / 2 - 0.16, zt + 0.07), (-d / 2 - 0.05, zt - 0.005), (d / 2 + 0.03, zt - 0.005), (d / 2 + 0.12, zt + 0.02), (d / 2 + 0.12, zt + 0.05)], "x", -w / 2 - 0.10, w / 2 + 0.10, GRY, 25)
    for i in range(12):
        x = -w / 2 + 0.02 + (w - 0.04) * i / 11
        bar((x, -d / 2 - 0.155, zt + 0.137), (x, d / 2 + 0.115, zt + 0.057), 0.05, 0.022, GRY, 0.0)
    # Interior visible
    box((w - 0.2, 0.012, h - 0.14), (0, d / 2 - 0.082, z0 + h / 2 + 0.03), "MAT_RvPlywood", 0.0)
    for s in (-1, 1):
        box((0.012, d - 0.2, h - 0.14), (s * (w / 2 - 0.082), 0, z0 + h / 2 + 0.03), "MAT_RvPlywood", 0.0)
    box((1.10, 0.55, 0.035), (0.70, 0.68, 0.98), "MAT_RvPlywood", 0.004)
    for x in (0.22, 1.18):
        box((0.04, 0.50, 0.68), (x, 0.68, 0.635), "MAT_RvPlywood", 0.003)
    sheet(lambda u, v: (0.45 + 0.50 * u, 0.50 + 0.34 * v, 1.0 + 0.012 * (1 - u) * sin(v * 5) ** 2), 6, 5, 0.002, "MAT_FnPaper")
    # Porta
    for x in (-1.18, -0.32):
        box((0.06, 0.09, 2.02), (x, fy - 0.004, 1.275), GRY, 0.004)
    box((0.92, 0.088, 0.06), (-0.75, fy - 0.004, 2.285), GRY, 0.004)
    door(-0.75, fy - 0.020, 1.27, 0.79, 1.94, BLU, -1, 0.75, t=0.035)
    # Finestra amb reixa
    for x in (0.16, 1.22):
        box((0.05, 0.10, 0.86), (x, fy - 0.006, 1.61), GRY, 0.004)
    for z in (1.20, 2.02):
        box((1.12, 0.104, 0.05), (0.69, fy - 0.006, z), GRY, 0.004)
    box((1.02, 0.006, 0.78), (0.69, fy + 0.010, 1.61), "MAT_RvGlassPane", 0.0)
    box((0.03, 0.03, 0.77), (0.69, fy + 0.008, 1.61), GRY, 0.002)
    rods([((0.27 + 0.14 * i, fy - 0.040, 1.21), (0.27 + 0.14 * i, fy - 0.040, 2.01), 0.012) for i in range(7)], IRON)
    # Cartell i esglaó
    with group((-0.08, fy - 0.0, 1.72)):
        box((0.42, 0.010, 0.29), (0, -0.034, 0), STL, 0.002)
        picture(0.40, 0.2625, (0, -0.0415, 0), "MAT_RvTex_ind_obra")
    box((0.80, 0.34, 0.045), (-0.75, -d / 2 - 0.20, 0.155), PLANK, 0.004)
    for s in (-1, 1):
        box((0.05, 0.30, 0.134), (-0.75 + s * 0.33, -d / 2 - 0.20, 0.067), PLANK, 0.004)
    for x in (-1.0, 1.0):
        ring(0.055, 0.014, (x, 0, zt + 0.150), IRON, Y90, 18, 6)


def portable_toilet():
    """Vàter d'obra de xapa i plàstic, amb la porta entreoberta."""
    m, w, d, h = "MAT_RvPlasticBlue", 1.10, 1.15, 2.10
    for s in (-1, 1):
        box((0.12, d + 0.10, 0.08), (s * 0.40, 0, 0.04), "MAT_RvPlasticBlack", 0.012)
    box((w + 0.04, d + 0.04, 0.09), (0, 0, 0.123), "MAT_RvPlasticGrey", 0.014)
    z0, zt = 0.165, h
    for s in (-1, 1):
        box((0.030, d - 0.02, zt - z0), (s * (w / 2 - 0.02), 0, (z0 + zt) / 2), m, 0.004)
        for i in range(3):
            solid([[(s * (w / 2 - 0.006 + q), -0.36 + 0.36 * i + sy * (0.15 - q * 0.6), (z0 + zt) / 2 - 0.08 + sz * (0.74 - q * 0.6)) for sy, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for q in (-0.004, 0.018)], m, 20)
        for i in range(5):
            box((0.008, 0.66, 0.018), (s * (w / 2 - 0.003), 0, zt - 0.22 + 0.034 * i), SHADOW, 0.0)
        for sy in (-1, 1):
            box((0.075, 0.075, zt - z0), (s * (w / 2 - 0.025), sy * (d / 2 - 0.025), (z0 + zt) / 2 + 0.001), "MAT_RvPlasticWhite", 0.012)
    box((w - 0.06, 0.030, zt - z0), (0, d / 2 - 0.02, (z0 + zt) / 2), m, 0.004)
    # Sostre translúcid bombat i xemeneia de ventilació
    solid([rrect(w + 0.08, d + 0.08, zt - 0.012, 0.08), rrect(w + 0.10, d + 0.10, zt + 0.03, 0.08), rrect(w + 0.06, d + 0.06, zt + 0.07, 0.08), rrect(0.72, 0.76, zt + 0.17, 0.12), rrect(0.30, 0.30, zt + 0.19, 0.12)], "MAT_RvPlasticWhite", 40)
    cyl(0.045, 0.32, (0.34, 0.38, zt + 0.21), "MAT_RvPlasticBlack", segs=16)
    turn([(0.075, 0), (0.07, 0.02), (0, 0.05)], "MAT_RvPlasticBlack", (0.34, 0.38, zt + 0.36), segs=18)
    # Marc i porta
    box((w - 0.10, 0.05, 0.12), (0, -d / 2 + 0.025, zt - 0.062), "MAT_RvPlasticWhite", 0.006)
    fy = -d / 2 + 0.012
    with group((-0.475, fy, 1.075), (0, 0, -0.62)):
        box((0.94, 0.030, 1.76), (0.475, 0, 0), m, 0.006)
        for z in (-0.44, 0.44):
            solid([[(0.475 + sx * (0.38 - q), -0.012 - q, z + sz * (0.36 - q)) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for q in (0.0, 0.016)], m, 20)
        box((0.07, 0.020, 0.14), (0.88, -0.020, -0.02), "MAT_RvPlasticBlack", 0.006)
        cyl(0.018, 0.012, (0.88, -0.034, 0.015), "MAT_RvPlasticGreen", X90, 14)
        box((0.29, 0.006, 0.20), (0.475, -0.031, 0.50), "MAT_RvPlasticWhite", 0.002)
        picture(0.27, 0.18, (0.475, -0.0355, 0.50), "MAT_RvTex_ind_aseo")
    for z in (0.45, 1.10, 1.75):
        cyl(0.012, 0.09, (-0.485, fy - 0.018, z), STL, segs=10)
    # Tassa i paper
    box((w - 0.09, 0.50, 0.42), (0, 0.285, 0.375), "MAT_RvPlasticGrey", 0.02)
    turn([(0.13, 0), (0.205, 0), (0.21, 0.012), (0.195, 0.028), (0.14, 0.028), (0.13, 0.0)], "MAT_RvPlasticBlack", (0, 0.27, 0.583), segs=26)
    cyl(0.135, 0.003, (0, 0.27, 0.5880), SHADOW, segs=24)
    with group((0, 0.475, 0.60), (-0.12, 0, 0)):
        solid([[(0.20 * cos(a), y, 0.19 + 0.20 * sin(a)) for a in [tau * i / 22 for i in range(22)]] for y in (0.0, 0.016)], "MAT_RvPlasticBlack")
    turn([(0.018, -0.055), (0.055, -0.055), (0.055, 0.055), (0.018, 0.055), (0.018, -0.055)], "MAT_FnPaper", (0.475, 0.06, 0.95), X90, 18)


def rubble_chute():
    """Baixant de runa: cons de plàstic encadenats que penja d'un suport (8 trams, 4,4 m) sobre un piló."""
    n = 7
    for i in range(n):
        k = i / (n - 1)
        x, y = 0.0, -0.05 - 0.42 * max(0.0, k - 0.45) ** 1.5 * 2.2
        a = -0.62 * max(0.0, k - 0.45)
        z = 4.25 - 0.555 * i
        with group((x, y, z), (a, 0.03 * sin(i * 2.0), i * 0.5)):
            turn([(0.262, 0.0), (0.275, -0.004), (0.275, -0.05), (0.262, -0.055), (0.205, -0.66), (0.213, -0.665), (0.213, -0.69), (0.198, -0.69), (0.198, -0.665), (0.252, -0.05), (0.252, 0.0), (0.262, 0.0)], ("MAT_RvPlasticOrange", "MAT_RvPlasticYellow")[i == 3], segs=22, angle=40)
            for s in (-1, 1):
                box((0.030, 0.05, 0.06), (s * 0.275, 0, -0.03), STL, 0.004)
    for s in (-1, 1):
        chain((s * 0.29, -0.05, 4.24), (s * 0.29, -0.06, 2.35), 0.026)
    # Embut i suport
    solid([rrect(0.50, 0.50, 4.20, 0.24, 0, -0.05, 6), rrect(0.90, 0.72, 4.62, 0.05, 0, 0.02, 6), rrect(0.92, 0.74, 4.65, 0.05, 0, 0.02, 6), rrect(0.88, 0.70, 4.65, 0.05, 0, 0.02, 6), rrect(0.86, 0.68, 4.62, 0.05, 0, 0.02, 6), rrect(0.46, 0.46, 4.20, 0.22, 0, -0.05, 6)], "MAT_RvPlasticOrange", 40)
    for s in (-1, 1):
        pipe([(s * 0.44, 0.60, 4.30), (s * 0.44, 0.36, 4.30), (s * 0.44, -0.25, 4.38), (s * 0.36, -0.36, 4.40)], 0.020, IRON, 0.05, 10)
        pipe([(s * 0.44, 0.58, 3.70), (s * 0.44, -0.10, 4.36)], 0.016, IRON, 0, 8, 1)
        cyl(0.022, 4.74, (s * 0.44, 0.58, 2.379), GALV, segs=12)
        box((0.16, 0.16, 0.012), (s * 0.44, 0.58, 0.006), STL, 0.002)
        chain((s * 0.29, -0.05, 4.20), (s * 0.44, -0.05, 4.36), 0.018)
    for z in (1.1, 2.5, 3.70, 4.30):
        cyl(0.018, 0.88, (0, 0.58, z), GALV, Y90, 10)
    rubble(60, 0.75, 0.62, 0.0, 0.09, 0.26, (BRICK, GYP, CONC, CONC), 17, 0.24)


def site_crane():
    """Grueta de cavallet amb cabrestant elèctric, contrapesos i cubell."""
    # Base en H i màstil
    for s in (-1, 1):
        box((0.08, 1.70, 0.08), (s * 0.40, 0.30, 0.082), YEL, 0.006)
        for y in (-0.50, 1.10):
            box((0.16, 0.16, 0.014), (s * 0.40, y, 0.007), IRON, 0.002)
            cyl(0.020, 0.05, (s * 0.40, y, 0.032), STL, segs=10)
        bar((s * 0.40, 0.95, 0.12), (0, 0.10, 1.55), 0.05, 0.05, YEL)
        bar((s * 0.40, -0.45, 0.12), (0, -0.01, 0.95), 0.045, 0.045, YEL)
    box((0.86, 0.075, 0.072), (0, 0.0, 0.083), YEL, 0.006)
    box((0.86, 0.075, 0.072), (0, 1.02, 0.083), YEL, 0.006)
    box((0.10, 0.10, 2.05), (0, 0.04, 1.14), YEL, 0.008)
    cyl(0.075, 0.10, (0, 0.04, 2.20), IRON, segs=22, bevel=0.006)
    # Braç
    box((0.085, 2.05, 0.11), (0, -0.52, 2.32), YEL, 0.008)
    cyl(0.032, 0.62, (0, 0.04, 2.55), YEL, segs=14)
    rods([((0, 0.04, 2.84), (0, -1.45, 2.38), 0.024), ((0, 0.04, 2.84), (0, 0.46, 2.38), 0.024)], STL)
    for s in (-1, 1):
        prism([(-1.62, 2.29), (-1.48, 2.24), (-1.44, 2.42), (-1.58, 2.42)], "x", s * 0.050 - 0.005, s * 0.050 + 0.005, IRON)
    turn([(0, -0.018), (0.075, -0.018), (0.078, -0.014), (0.064, 0), (0.078, 0.014), (0.075, 0.018), (0, 0.018)], CAST, (0, -1.55, 2.31), Y90, 26, 30)
    cyl(0.010, 0.13, (0, -1.55, 2.31), STL, Y90, 8)
    # Cabrestant
    box((0.30, 0.34, 0.014), (0, 0.24, 1.70), YEL, 0.003)
    bar((0, 0.09, 1.50), (0, 0.38, 1.69), 0.05, 0.04, YEL)
    turn([(0, -0.10), (0.11, -0.10), (0.11, -0.085), (0.060, -0.08), (0.060, 0.08), (0.11, 0.085), (0.11, 0.10), (0, 0.10)], IRON, (-0.02, 0.24, 1.82), Y90, 26, 30)
    for i in range(9):
        ring(0.070, 0.008, (-0.095 + 0.0185 * i, 0.24, 1.82), STL, Y90, 20, 5)
    motor((0.21, 0.24, 1.707), 0.095, 0.24, GRY)
    pipe([(-0.02, 0.17, 1.84), (-0.02, 0.13, 2.10), (0, 0.13, 2.236), (0, -1.40, 2.236)], 0.0045, STL, 0.05, 6)
    pipe([(0, -1.625, 2.31), (0, -1.626, 0.98)], 0.0045, STL, 0, 6, 1)
    pipe([(-0.02, 0.33, 1.72), (0.10, 0.44, 1.40), (0.05, 0.42, 0.90)], 0.007, RUB, 0.08, 8)
    box((0.055, 0.045, 0.15), (0.05, 0.42, 0.83), "MAT_RvPlasticYellow", 0.010)
    for q, m in ((0.03, "MAT_RvPlasticGreen"), (-0.02, "MAT_RvPlasticRed")):
        cyl(0.010, 0.012, (0.05, 0.394, 0.83 + q), m, X90, 10)
    # Contrapesos
    for i in range(3):
        box((0.62, 0.30, 0.16), (0, 0.80, 0.200 + 0.163 * i), CONC, 0.02)
        for s in (-1, 1):
            pipe([(s * 0.17, 0.645, 0.18 + 0.163 * i), (s * 0.17, 0.620, 0.20 + 0.163 * i), (s * 0.09, 0.620, 0.20 + 0.163 * i), (s * 0.09, 0.645, 0.18 + 0.163 * i)], 0.006, RST, 0.01, 6)
    # Ganxo i cubell de morter
    ball(0.045, (0, -1.626, 0.97), CAST, segs=14)
    pipe([(0, -1.626, 0.93), (0, -1.626, 0.89), (0.040, -1.626, 0.86), (0.032, -1.626, 0.815), (0.0, -1.626, 0.80), (-0.028, -1.626, 0.83)], 0.009, STL, 0.02, 8, 4, 0.005)
    with group((0, -1.626, 0.28), (0, 0.05, 0.3)):
        turn([(0, 0), (0.15, 0), (0.158, 0.008), (0.195, 0.30), (0.205, 0.305), (0.205, 0.315), (0.190, 0.315), (0.148, 0.014), (0, 0.014)], "MAT_RvPlasticBlack", segs=28)
        pipe([(-0.20, 0, 0.28), (-0.16, 0, 0.42), (-0.03, 0, 0.525), (0.03, 0, 0.525), (0.16, 0, 0.42), (0.20, 0, 0.28)], 0.006, STL, 0.06, 8)
        turn([(0.185, 0.25), (0.12, 0.275), (0, 0.29), (0, 0.22), (0.17, 0.22)], CONC, segs=22, angle=80)


ASSETS = {
    "RV_CementMixer": (cement_mixer, "Formigonera de tambor basculant", "terra", ["obra", "carrer", "exterior"]),
    "RV_ScaffoldModule": (scaffold, "Mòdul de bastida de 2,4 m amb taulons; s'apila cada 2 m", "terra", ["obra", "carrer", "exterior", "façana"]),
    "RV_SteelProps": (props, "Puntals telescòpics sota una sopanda (2,8 m)", "terra", ["obra", "ruïna", "soterrani"]),
    "RV_LadderWood": (ladder_wood, "Escala de fusta de dues fulles amb un graó trencat", "terra", ["obra", "casa", "taller", "magatzem"]),
    "RV_LadderAluminium": (ladder_alu, "Escala d'alumini de dos trams per recolzar a la paret", "terra", ["obra", "façana", "magatzem"]),
    "RV_TrestlePlanks": (trestles, "Cavallets amb taulons, xerrac i pot de pintura", "terra", ["obra", "taller", "campament"]),
    "RV_BrickPallet": (brick_pallet, "Palet de maons fleixat", "terra", ["obra", "exterior"]),
    "RV_BrickPile": (brick_pile, "Pila de maons solta", "terra", ["obra", "ruïna", "exterior"]),
    "RV_CementSacks": (cement_sacks, "Sacs de ciment en un palet, un d'obert, i una pala", "terra", ["obra", "magatzem"]),
    "RV_GirderStack": (girder_stack, "Pila de bigues d'acer sobre dorments", "terra", ["obra", "fàbrica", "exterior"]),
    "RV_SitePipeStack": (pipe_stack, "Pila de tubs de fibrociment i d'acer", "terra", ["obra", "clavegueram", "exterior"]),
    "RV_PlankStack": (plank_stack, "Pila de taulons d'encofrar", "terra", ["obra", "magatzem", "exterior"]),
    "RV_MortarBarrow": (mortar_barrow, "Carretó amb morter endurit i pala", "terra", ["obra", "exterior", "jardí"]),
    "RV_PulleyBucket": (pulley_bucket, "Politja amb corda i cubell penjant (2,5 m)", "sostre", ["obra", "pou", "campament", "façana"]),
    "RV_Jackhammer": (jackhammer, "Martell pneumàtic clavat en un bloc, amb la mànega", "terra", ["obra", "carrer"]),
    "RV_PlateCompactor": (plate_compactor, "Safata vibradora de gasolina", "terra", ["obra", "carrer"]),
    "RV_RubbleSacks": (rubble_sacks, "Sacs de runa plens, un de rebentat", "terra", ["obra", "ruïna", "carrer"]),
    "RV_SiteHut": (site_hut, "Caseta d'obra de xapa amb porta entreoberta", "terra", ["obra", "exterior", "campament"]),
    "RV_PortableToilet": (portable_toilet, "Vàter portàtil d'obra amb la porta entreoberta", "terra", ["obra", "exterior", "carrer"]),
    "RV_RubbleChute": (rubble_chute, "Baixant de runa de trams encadenats (4,7 m)", "terra", ["obra", "façana", "ruïna"]),
    "RV_SiteCrane": (site_crane, "Grueta d'obra amb cabrestant i cubell", "terra", ["obra", "terrat", "exterior"]),
}
