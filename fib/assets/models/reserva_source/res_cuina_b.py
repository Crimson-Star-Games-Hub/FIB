"""Estris de cuina: atuells, aparells petits i objectes per posar sobre la taula o penjar."""
from math import cos, pi, radians, sin, tau
from random import Random

from mathutils import Vector

from furn_lib import ball, box, cushion, cyl, group, pipe, ring, sheet, turn
from res_cuina_lib import (BAK, BRASS, BREAD, CHR, DARK, FRONT, GLASS, GREEN, IRON, L, MEAT, OAK, PAPER, PINE, PORC, RED, ZINC, add, board, catmull, fork, jar, knife,
                           loft, plate, rim_braid, slab, spoon, teacup, tin, tumbler, vessel, weave, worm)

FAMILY = "cuina"
STEEL, ALU, CLAY = "MAT_FnSteel", "MAT_RvAluminium", "MAT_FnTerracotta"


def coffee_grinder():
    """Molinet de caixa: cúpula de llautó, maneta i calaixet amb cafè molt."""
    slab(0.150, 0.150, 0.008, [(0, 0.003), (0.004, 0), (0.014, 0), (0.018, 0.006)], "MAT_FnWalnut", n=3)
    slab(0.126, 0.126, 0.005, [(0.016, 0), (0.118, 0)], "MAT_FnWalnut", n=3)
    slab(0.146, 0.146, 0.008, [(0.116, 0.008), (0.121, 0), (0.130, 0), (0.134, 0.004)], "MAT_FnWalnut", n=3)
    turn([(0, 0.133), (0.056, 0.133), (0.058, 0.137), (0.054, 0.150), (0.040, 0.172), (0.020, 0.186), (0.016, 0.196), (0, 0.197)], BRASS, segs=28, angle=60)
    cyl(0.006, 0.030, (0, 0, 0.205), IRON, segs=10)
    turn([(0, 0), (0.010, 0), (0.010, 0.006), (0.006, 0.010), (0, 0.011)], IRON, (0, 0, 0.216), segs=6)
    worm([(0, 0, 0.218, 0.006), (0.04, 0.0, 0.222, 0.0055), (0.085, 0.0, 0.215, 0.005), (0.125, 0, 0.195, 0.0055), (0.130, 0, 0.193, 0.003)], IRON, 8, 3, 0.7)
    turn([(0, 0), (0.007, 0), (0.008, 0.006), (0.005, 0.012), (0.011, 0.026), (0.013, 0.036), (0.008, 0.045), (0, 0.047)], "MAT_FnWalnut", (0.124, 0, 0.198), segs=16, angle=60, smooth=2)
    # Calaix tret un dit
    slab(0.088, 0.060, 0.004, [(0.0, 0), (-0.030, 0), (-0.032, 0.002)], "MAT_FnOak", (0, -0.062, 0.052), axis="y", n=2)
    slab(0.076, 0.022, 0.003, [(0, 0), (0.006, 0)], "MAT_FnStain", (0, -0.0775, 0.0775), n=2)
    turn([(0, 0), (0.005, 0), (0.004, 0.006), (0.009, 0.012), (0.007, 0.018), (0, 0.019)], BRASS, (0, -0.0935, 0.052), FRONT, 14)
    for s in (-1, 1):
        cyl(0.004, 0.003, (s * 0.064, -0.064, 0.1345), BRASS, segs=8)


def moka():
    """Cafetera italiana de vuit cares."""
    seg = dict(segs=8, angle=20)
    turn([(0, 0), (0.046, 0), (0.049, 0.003), (0.041, 0.072), (0, 0.072)], ALU, **seg)
    turn([(0, 0.070), (0.0405, 0.070), (0.0425, 0.074), (0.0425, 0.084), (0.0405, 0.088), (0, 0.088)], ALU, segs=28)
    vessel([(0.036, 0.086), (0.038, 0.090), (0.049, 0.168)], 0.002, ALU, segs=8, angle=20)
    turn([(0, 0.1665), (0.050, 0.1665), (0.050, 0.1705), (0.014, 0.182), (0, 0.182)], ALU, **seg)
    turn([(0, 0.180), (0.006, 0.180), (0.005, 0.186), (0.010, 0.194), (0.010, 0.206), (0, 0.209)], BAK, segs=8, angle=20)
    turn([(0, 0), (0.007, 0), (0.007, 0.006), (0.003, 0.009), (0, 0.009)], BRASS, (0.0425, 0.0, 0.050), (0, pi / 2, 0), 8)
    # Bec i nansa
    board([(-0.0455, 0.168), (-0.066, 0.170), (-0.043, 0.128)], -0.009, 0.009, ALU)
    worm([(0.044, 0, 0.158, 0.006), (0.062, 0, 0.160, 0.0075), (0.080, 0, 0.156, 0.0085), (0.088, 0, 0.130, 0.0085), (0.094, 0, 0.096, 0.007), (0.095, 0, 0.088, 0.004)], BAK, 10, 4)
    box((0.018, 0.012, 0.006), (0.052, 0, 0.172), ALU, 0.002)


def stand_mixer():
    """Batedora planetària amb bol d'acer i una mica de massa."""
    col = "MAT_RvPaintPink"
    slab(0.23, 0.36, 0.09, [(0.004, 0.012), (0.010, 0.002), (0.022, 0), (0.034, 0.006), (0.042, 0.022)], col, (0, 0.0, 0), n=7, angle=60)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(0.014, 0.010, (sx * 0.07, sy * 0.13, 0.005), "MAT_FnRubber", segs=12)
    # Columna i cap arrodonit (mirant cap a -Y)
    rings = []
    for z, y, a, b in ((0.030, 0.105, 0.062, 0.058), (0.07, 0.112, 0.046, 0.046), (0.14, 0.118, 0.040, 0.040), (0.20, 0.115, 0.045, 0.045), (0.25, 0.108, 0.052, 0.054)):
        rings.append([(a * cos(tau * i / 24), y + b * sin(tau * i / 24), z) for i in range(24)])
    o = loft(rings, "Columna", col)
    L._shade(o, 60)
    add(o)
    with group((0, 0, 0), (0, 0, pi / 2)):
        from res_cuina_lib import body
        body([(-0.205, 0, 0.285, 0.020, 0.020), (-0.200, 0, 0.285, 0.045, 0.045), (-0.17, 0, 0.285, 0.056, 0.055), (-0.05, 0, 0.288, 0.060, 0.060), (0.08, 0, 0.290, 0.062, 0.064), (0.145, 0, 0.286, 0.055, 0.056), (0.170, 0, 0.283, 0.034, 0.034), (0.175, 0, 0.283, 0.012, 0.012)], col, 26, 3)
        o = body([(-0.193, 0, 0.285, 0.0515, 0.0515), (-0.185, 0, 0.285, 0.0555, 0.0550), (-0.176, 0, 0.285, 0.0565, 0.0560)], CHR, 26, 2)
    turn([(0, 0), (0.017, 0), (0.019, 0.006), (0.012, 0.016), (0, 0.017)], CHR, (0, -0.202, 0.285), FRONT, 18)
    turn([(0, 0), (0.030, 0), (0.032, 0.006), (0.040, 0.030), (0, 0.030)], CHR, (0, -0.10, 0.212), segs=24)
    pipe([(0, -0.10, 0.214), (0, -0.10, 0.165)], 0.006, STEEL, 0, 8, 1)
    # Pala batedora
    pipe([(0, -0.10, 0.168), (0.034, -0.10, 0.150), (0.040, -0.10, 0.108), (0, -0.10, 0.075), (-0.040, -0.10, 0.108), (-0.034, -0.10, 0.150), (0, -0.10, 0.168)], 0.005, ALU, 0.03, 8, 4)
    pipe([(0, -0.10, 0.168), (0, -0.10, 0.076)], 0.004, ALU, 0, 6, 1)
    vessel([(0.050, 0.041), (0.052, 0.050), (0.040, 0.056), (0.075, 0.074), (0.098, 0.115), (0.103, 0.165), (0.108, 0.168)], 0.0025, CHR, (0, -0.10, 0.0), segs=34, smooth=2)
    turn([(0, 0.112), (0.02, 0.112), (0.05, 0.107), (0.088, 0.104), (0.088, 0.098), (0, 0.098)], "MAT_RvFat", (0, -0.10, 0), segs=24, angle=60)
    pipe([(0.106, -0.10, 0.158), (0.145, -0.10, 0.158), (0.140, -0.10, 0.095), (0.097, -0.10, 0.100)], 0.005, CHR, 0.02, 8, 4)
    # Palanca, regulador i cable
    pipe([(0.055, 0.03, 0.275), (0.080, 0.03, 0.278)], 0.005, CHR, 0, 8, 1)
    ball(0.010, (0.084, 0.03, 0.279), BAK, segs=10)
    pipe([(0.0, 0.155, 0.06), (0.0, 0.19, 0.05), (0.03, 0.24, 0.006), (0.13, 0.25, 0.006), (0.16, 0.19, 0.006)], 0.004, "MAT_FnRubber", 0.05, 7, 4)


def kitchen_scale():
    """Bàscula de cuina: esfera gran, plat de llautó i pomes."""
    col = "MAT_FnEnamelGreen"
    side = [(0.082, 0.0), (0.082, 0.02), (0.070, 0.06), (0.062, 0.15), (0.045, 0.178), (-0.045, 0.178), (-0.055, 0.17), (-0.075, 0.06), (-0.092, 0.02), (-0.092, 0.0)]
    rings = []
    for x, k in ((-0.088, 0.90), (-0.083, 0.97), (-0.072, 1), (0.072, 1), (0.083, 0.97), (0.088, 0.90)):
        rings.append([(x * (1.0 if z > 0.03 else 1.12), y * k, 0.012 + (z if z < 0.1 else 0.09 + (z - 0.09) * k)) for y, z in side])
    o = loft(rings, "Cos", col)
    L._shade(o, 45)
    add(o)
    for sx in (-1, 1):
        for y in (-0.068, 0.06):
            cyl(0.010, 0.014, (sx * 0.08, y, 0.007), "MAT_FnRubber", segs=10)
    with group((0, -0.0850, 0.104), (radians(83), 0, 0)):
        turn([(0, -0.030), (0.066, -0.030), (0.068, 0.004), (0.064, 0.009), (0.060, 0.004), (0, 0.004)], CHR, segs=36)
        turn([(0, 0.003), (0.0595, 0.003), (0.0595, 0.0056), (0, 0.0056)], PAPER, segs=32)
        for i in range(20):
            a = tau * i / 20
            l = 0.012 if i % 5 == 0 else 0.006
            box((l, 0.0016, 0.0008), ((0.054 - l / 2) * cos(a), (0.054 - l / 2) * sin(a), 0.0058), "MAT_FnInk", 0, (0, 0, a))
        with group((0, 0, 0.0074), (0, 0, 0.7)):
            board([(-0.012, -0.002), (0.044, 0), (-0.012, 0.002)], 0, 0.0012, "MAT_FnRed", "z")
        cyl(0.005, 0.005, (0, 0, 0.0085), BRASS, segs=12)
    turn([(0, 0.186), (0.022, 0.186), (0.020, 0.205), (0.050, 0.212), (0, 0.212)], col, segs=20)
    vessel([(0.045, 0.2105), (0.09, 0.219), (0.118, 0.243), (0.122, 0.245)], 0.0022, BRASS, segs=36, smooth=3)
    for i, (x, y) in enumerate(((-0.040, -0.018), (0.036, -0.028), (0.004, 0.040))):
        with group((x, y, 0.2465), (0.2 * i, 0.3, i)):
            turn([(0, -0.028), (0.012, -0.032), (0.031, -0.016), (0.035, 0.006), (0.026, 0.026), (0.009, 0.029), (0, 0.021)], RED if i != 1 else "MAT_RvLeafYoung", segs=16, angle=80, smooth=2)
            pipe([(0, 0, 0.020), (0.003, 0, 0.036), (0.006, 0, 0.040)], 0.0014, "MAT_RvBarkBrown", 0.004, 5, 1)


def pressure_cooker():
    """Olla exprés amb el pont de cargol i la vàlvula."""
    turn([(0, 0), (0.098, 0), (0.110, 0.008), (0.112, 0.120), (0.117, 0.124), (0.117, 0.134), (0, 0.134)], ALU, segs=36)
    turn([(0, 0.132), (0.112, 0.132), (0.121, 0.136), (0.121, 0.146), (0.112, 0.152), (0.06, 0.166), (0, 0.170)], ALU, segs=36, angle=50)
    # Pont que tanca la tapa per sota de les orelles
    for s in (-1, 1):
        box((0.018, 0.036, 0.018), (s * 0.124, 0, 0.118), ALU, 0.004)
        pipe([(s * 0.135, 0, 0.108), (s * 0.140, 0, 0.165), (s * 0.055, 0, 0.196), (0, 0, 0.200)], 0.0085, STEEL, 0.03, 10, 4)
    cyl(0.016, 0.022, (0, 0, 0.200), STEEL, segs=16, bevel=0.003)
    cyl(0.007, 0.050, (0, 0, 0.192), STEEL, segs=10)
    turn([(0, 0), (0.014, 0), (0.030, 0.008), (0.036, 0.016), (0.030, 0.027), (0, 0.030)], BAK, (0, 0, 0.212), segs=8, angle=30)
    turn([(0, 0), (0.007, 0), (0.007, 0.012), (0.013, 0.014), (0.014, 0.032), (0.008, 0.038), (0, 0.039)], BRASS, (0.030, -0.062, 0.160), segs=14)
    turn([(0, 0), (0.008, 0), (0.007, 0.010), (0, 0.012)], RED, (-0.045, -0.055, 0.161), segs=12)
    # Mànec llarg i nansa petita de baquelita
    with group((0.108, 0, 0.098), (0, 0, 0)):
        box((0.02, 0.034, 0.030), (0.008, 0, -0.012), ALU, 0.005)
    for a, l in ((-pi / 2 - 0.0, 0.17), (pi / 2, 0.055)):
        with group((0, 0, 0.098), (0, 0, a)):
            box((0.020, 0.030, 0.030), (0.116, 0, 0), ALU, 0.004)
            worm([(0.120, 0, 0, 0.012), (0.135, 0, 0, 0.017), (0.12 + l * 0.6, 0, 0.004, 0.0165), (0.12 + l, 0, 0.004, 0.015), (0.126 + l, 0, 0.004, 0.008)], BAK, 12, 3, 0.75)


def paella():
    """Paella gran amb arròs a mig fer sobre el trespeus i el cremador de cèrcols."""
    rng = Random(5)
    for i in range(3):
        a = tau * i / 3 + pi / 2
        c, s = cos(a), sin(a)
        pipe([(0.33 * c, 0.33 * s, 0.0), (0.27 * c, 0.27 * s, 0.60), (0.31 * c, 0.31 * s, 0.655)], 0.011, IRON, 0.03, 10, 4)
        turn([(0, 0), (0.024, 0), (0.024, 0.005), (0, 0.007)], IRON, (0.33 * c, 0.33 * s, 0), segs=14)
        pipe([(0.10 * c, 0.10 * s, 0.592), (0.272 * c, 0.272 * s, 0.592)], 0.006, IRON, 0, 8, 1)
    ring(0.298, 0.006, (0, 0, 0.32), IRON, a=40, b=7)
    for r in (0.085, 0.165, 0.245):
        ring(r, 0.010, (0, 0, 0.606), "MAT_RvBurntMetal", a=36, b=8)
        n = int(r * 90)
        for i in range(n):
            a = tau * i / n
            cyl(0.0028, 0.004, (r * cos(a), r * sin(a), 0.6165), DARK, segs=6)
    pipe([(0.03, -0.24, 0.600), (0.03, -0.44, 0.592)], 0.010, IRON, 0, 10, 1)
    for i in range(3):
        pipe([(0.03 + 0.03 * (i - 1), -0.40, 0.592), (0.03 + 0.03 * (i - 1), -0.455, 0.592)], 0.007, BRASS, 0, 8, 1)
        cyl(0.012, 0.016, (0.03 + 0.03 * (i - 1), -0.462, 0.592), BAK, FRONT, 12, 0.003)
    pipe([(-0.02, -0.41, 0.592), (0.08, -0.41, 0.592)], 0.011, BRASS, 0, 10, 1)
    z = 0.665
    vessel([(0.30, 0), (0.315, 0.004), (0.355, 0.052), (0.362, 0.054)], 0.003, "MAT_FnSteel", (0, 0, z), segs=48)
    for s in (-1, 1):
        pipe([(s * 0.348, -0.055, z + 0.042), (s * 0.405, -0.045, z + 0.062), (s * 0.405, 0.045, z + 0.062), (s * 0.348, 0.055, z + 0.042)], 0.0065, "MAT_FnRed", 0.025, 9, 4)
    # Arròs, trossos de carn, bajoques, pebrot i llimona
    turn([(0, 0.034), (0.10, 0.035), (0.22, 0.032), (0.30, 0.030), (0.333, 0.028), (0.333, 0.022), (0, 0.022)], "MAT_FnYellow", (0, 0, z), segs=36, angle=60)
    for i in range(110):
        a, q = rng.uniform(0, tau), 0.32 * rng.random() ** 0.5
        box((0.009, 0.0045, 0.004), (q * cos(a), q * sin(a), z + 0.0345), "MAT_FnLemon", 0, (rng.uniform(-0.4, 0.4), 0, rng.uniform(0, pi)))
    for i in range(9):
        a, q = i * 2.4, 0.09 + 0.022 * i
        cushion((0.06, 0.042, 0.030), (q * cos(a), q * sin(a), z + 0.040), MEAT if i % 2 else BREAD, 0.3, (0.2, 0.1, a), 0.014, 0.006, 6, seed=i)
    for i in range(16):
        a, q = i * 2.4 + 1, 0.05 + 0.016 * i
        worm([(q * cos(a) - 0.03 * sin(a), q * sin(a) + 0.03 * cos(a), z + 0.036, 0.003), (q * cos(a), q * sin(a), z + 0.041, 0.005), (q * cos(a) + 0.03 * sin(a), q * sin(a) - 0.03 * cos(a), z + 0.036, 0.003)], GREEN if i % 3 else RED, 6, 2)


def _pan(r, depth, l, mat, wood=False):
    """Paella penjada de cara a la paret: el cul mira cap a -Y i el mànec amunt; penja de z = 0."""
    c = -l - r + 0.012
    with group((0, -0.012 - depth, c), (-pi / 2, 0, 0)):
        vessel([(r * 0.80, 0), (r * 0.85, 0.003), (r, depth), (r * 1.02, depth + 0.001)], 0.003, mat, segs=32)
        with group((0, 0, 0)):
            y0 = -r * 0.97
            for x in (-0.010, 0.010):
                cyl(0.004, 0.004, (x, -r * 0.90, depth * 0.6), BRASS if mat != IRON else STEEL, (radians(78), 0, 0), 8)
            if wood:
                pipe([(0, y0 + 0.004, depth * 0.72), (0, y0 - l * 0.35, depth * 0.95)], 0.007, IRON, 0, 8, 1)
                worm([(0, y0 - l * 0.33, depth * 0.95, 0.009), (0, y0 - l * 0.45, depth * 0.97, 0.013), (0, y0 - l * 0.8, depth, 0.011), (0, y0 - l * 0.97, depth, 0.013), (0, y0 - l, depth, 0.007)], "MAT_FnWalnut", 10, 3, 0.8)
            else:
                worm([(0, y0 + 0.006, depth * 0.72, 0.012), (0, y0 - l * 0.25, depth * 0.92, 0.009), (0, y0 - l * 0.85, depth, 0.010), (0, y0 - l + 0.004, depth, 0.013)], mat, 8, 3, 0.45)
            ring(0.010, 0.0028, (0, y0 - l - 0.006, depth), mat if not wood else IRON, a=14, b=6)


def hanging_pans():
    """Barra de ferro a la paret amb paelles, cassó de coure, escumadora i cullerot."""
    pipe([(-0.50, -0.055, 0), (0.50, -0.055, 0)], 0.008, IRON, 0, 10, 1)
    for s in (-1, 1):
        ball(0.013, (s * 0.503, -0.055, 0), IRON, segs=10)
        slab(0.03, 0.10, 0.010, [(0, 0), (-0.005, 0), (-0.006, 0.001)], IRON, (s * 0.40, 0, 0.0), axis="y", n=3)
        pipe([(s * 0.40, -0.004, 0.035), (s * 0.40, -0.055, 0.030), (s * 0.40, -0.062, -0.008), (s * 0.40, -0.046, -0.012)], 0.0055, IRON, 0.02, 8, 4)
    items = ((-0.345, lambda: _pan(0.125, 0.036, 0.17, IRON)), (-0.09, lambda: _pan(0.095, 0.030, 0.14, IRON)), (0.115, lambda: _pan(0.075, 0.075, 0.13, "MAT_FnCopper")))
    for x, fn in items:
        pipe([(x, -0.055, 0.009), (x, -0.066, 0.004), (x, -0.066, -0.032), (x, -0.052, -0.042), (x, -0.040, -0.030)], 0.0026, STEEL, 0.008, 6, 3)
        with group((x, 0.0, -0.040)):
            fn()
    for x, kind in ((0.27, 0), (0.35, 1), (0.43, 2)):
        pipe([(x, -0.055, 0.009), (x, -0.066, 0.004), (x, -0.066, -0.020), (x, -0.052, -0.028), (x, -0.044, -0.018)], 0.0022, STEEL, 0.008, 6, 3)
        ring(0.009, 0.0024, (x, -0.054, -0.034), STEEL, FRONT, 12, 5)
        pipe([(x, -0.054, -0.043), (x, -0.050, -0.20), (x, -0.045, -0.30)], 0.0042, STEEL, 0.05, 7, 2)
        if kind == 0:
            with group((x, -0.040, -0.33), (radians(-60), 0, 0)):
                vessel([(0.012, -0.030), (0.034, -0.012), (0.040, 0.008)], 0.002, STEEL, segs=22, smooth=3)
        elif kind == 1:
            with group((x, -0.044, -0.345), FRONT):
                turn([(0, 0.004), (0.030, 0.002), (0.048, -0.004), (0.048, -0.0025), (0.030, 0.004), (0, 0.006)], STEEL, segs=24)
                for i in range(13):
                    a, q = i * 2.4, 0.010 * i ** 0.5
                    cyl(0.0028, 0.0012, (q * cos(a), q * sin(a), 0.0058), DARK, segs=6)
        else:
            board([(x - 0.012, -0.29), (x + 0.012, -0.29), (x + 0.032, -0.33), (x + 0.032, -0.41), (x - 0.032, -0.41), (x - 0.032, -0.33)], -0.0475, -0.0455, STEEL)
            for i in range(3):
                box((0.006, 0.0045, 0.055), (x - 0.016 + 0.016 * i, -0.0465, -0.368), DARK, 0.001)


def dish_drainer():
    """Escorreplats de filferro sobre safata, amb plats, tasses i coberts."""
    slab(0.46, 0.34, 0.03, [(0, 0.008), (0.004, 0), (0.018, -0.004), (0.018, 0.0), (0.007, 0.006)], ALU, n=4)
    z0, z1 = 0.028, 0.115
    for z, k in ((z0, 0.02), (z1, 0.0), (0.075, 0.008)):
        a, b = 0.205 - k, 0.145 - k
        pipe([(-a, 0, z), (-a, -b, z), (a, -b, z), (a, b, z), (-a, b, z), (-a, -0.001, z)], 0.0035, CHR, 0.03, 7, 3)
    n = 15
    for i in range(n):
        x = -0.17 + 0.34 * i / (n - 1)
        pipe([(x, -0.146, z1), (x, -0.127, z0), (x, 0.127, z0), (x, 0.146, z1)], 0.0021, CHR, 0.012, 5, 2)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(0.009, 0.026, (sx * 0.175, sy * 0.115, 0.018), "MAT_FnRubber", segs=10)
    for i, (r, m) in enumerate(((0.115, PORC), (0.115, PORC), (0.115, PORC), (0.10, "MAT_FnGlaze"), (0.085, PORC), (0.085, PORC))):
        with group((-0.150 + 0.0365 * i, 0.012, z0 + 0.0035 + r * 0.985), (0, radians(78 + i % 2 * 3), 0)):
            turn([(0, 0), (r * 0.55, 0), (r * 0.62, 0.004), (r, 0.018), (r * 0.98, 0.021), (r * 0.60, 0.009), (0, 0.005)], m, segs=28, angle=60)
    teacup(0.105, -0.075, 0.095, mat=PORC, rot=0.4, tilt=(pi - 0.12, 0, 0))
    tumbler(0.105, 0.010, 0.030)
    with group((0.105, 0.075, 0.030)):
        vessel([(0.030, 0), (0.033, 0.10)], 0.002, ALU, segs=18)
        for i in range(5):
            a = tau * i / 5
            with group((0.013 * cos(a), 0.013 * sin(a), 0.098), (0.12 * sin(a), -pi / 2 + 0.12 * cos(a), a)):
                (spoon if i % 2 else fork)(0.17)


def cantir():
    """Càntir blanc de galet i broc gros."""
    m = "MAT_RvGypsum"
    turn([(0, 0), (0.062, 0), (0.068, 0.006), (0.090, 0.045), (0.112, 0.105), (0.108, 0.160), (0.078, 0.200), (0.040, 0.216), (0.022, 0.222), (0, 0.223)], m, segs=36, angle=70, smooth=3)
    for z, r in ((0.128, 0.1135), (0.136, 0.1130)):
        ring(r - 0.0012, 0.0018, (0, 0, z), m, a=36, b=5)
    pipe([(0, -0.052, 0.200), (0, -0.040, 0.268), (0, 0.040, 0.268), (0, 0.052, 0.200)], 0.0125, m, 0.05, 12, 6)
    worm([(0.066, 0, 0.180, 0.024), (0.094, 0, 0.212, 0.013), (0.112, 0, 0.240, 0.008), (0.118, 0, 0.250, 0.0085)], m, 12, 3)
    with group((-0.068, 0, 0.176), (0, radians(-38), 0)):
        vessel([(0.030, 0), (0.022, 0.022), (0.026, 0.040), (0.034, 0.052)], 0.005, m, segs=20, smooth=3)
        cyl(0.018, 0.004, (0, 0, 0.026), DARK, segs=16)


def botijo():
    """Botijo de fang vermell amb nansa d'anella i traços d'engalba, sobre el seu plat."""
    vessel([(0.075, 0), (0.095, 0.006), (0.115, 0.022), (0.118, 0.023)], 0.005, CLAY, segs=32)
    with group((0, 0, 0.0055)):
        turn([(0, 0), (0.055, 0), (0.060, 0.008), (0.100, 0.075), (0.122, 0.130), (0.112, 0.180), (0.070, 0.212), (0.040, 0.220), (0, 0.222)], CLAY, segs=36, angle=70, smooth=3)
        worm([(-0.066, 0, 0.200, 0.018), (-0.060, 0, 0.255, 0.014), (0, 0, 0.292, 0.0135), (0.060, 0, 0.255, 0.014), (0.066, 0, 0.200, 0.018)], CLAY, 12, 5)
        with group((0.0, -0.082, 0.190), (radians(32), 0, 0)):
            turn([(0.026, -0.01), (0.017, 0.010), (0.010, 0.034), (0.0125, 0.040), (0.006, 0.041), (0.004, 0.025), (0.0, 0.025)], CLAY, segs=16, smooth=2)
        with group((0.0, 0.080, 0.190), (radians(-32), 0, 0)):
            vessel([(0.030, -0.01), (0.022, 0.014), (0.030, 0.034)], 0.005, CLAY, segs=18, smooth=2)
        # Ones pintades al ventre
        n = 48
        pts = [(0.1228 * cos(tau * i / n), 0.1228 * sin(tau * i / n), 0.130 + 0.009 * sin(9 * tau * i / n)) for i in range(n + 1)]
        pipe([tuple(p) for p in pts], 0.0022, "MAT_RvPaintCream", 0.003, 5, 1)


def demijohn():
    """Garrafa de vidre folrada de vímet amb dues nanses i tap de suro."""
    prof = [(0, 0.012), (0.12, 0.012), (0.150, 0.04), (0.168, 0.14), (0.160, 0.24), (0.115, 0.325), (0.050, 0.365), (0.028, 0.385), (0.026, 0.440), (0.034, 0.446), (0.034, 0.458), (0.026, 0.462), (0, 0.462)]
    turn(prof, "MAT_FnGlassGreen", segs=34, angle=60, smooth=2)
    turn([(0, 0.455), (0.020, 0.455), (0.022, 0.485), (0, 0.487)], "MAT_FnCork", segs=14)

    def R(t):
        z = 0.02 + 0.235 * t
        return 0.150 + 0.026 * sin(pi * min(1, (z + 0.03) / 0.30)) ** 0.8
    weave(R, 0.0, 0.265, 13, 14, "MAT_RvWicker", r=0.004, amp=0.005)
    turn([(0, 0.0015), (0.150, 0.0015), (0.150, 0.010), (0, 0.010)], "MAT_RvWicker", segs=28)
    rim_braid(R(1.0) + 0.003, 0.268, "MAT_RvWicker", r=0.009, n=56)
    rim_braid(R(0.0) + 0.003, 0.012, "MAT_RvWicker", r=0.008, n=56)
    for s in (-1, 1):
        for k in (0, 0.007):
            pipe([(s * 0.172, -0.045, 0.235), (s * (0.205 + k), -0.040, 0.315 + k), (s * (0.205 + k), 0.040, 0.315 + k), (s * 0.172, 0.045, 0.235)], 0.0062, "MAT_RvWicker", 0.04, 7, 4)


def porron():
    """Porró de vidre amb vi negre."""
    prof = [(0, 0.0), (0.066, 0.0), (0.074, 0.008), (0.064, 0.055), (0.036, 0.105), (0.019, 0.145), (0.017, 0.190), (0.023, 0.225), (0.021, 0.2255), (0.015, 0.190)]
    turn(prof, GLASS, segs=30, angle=60, smooth=2)
    # El vi va un pèl per fora del vidre: dues transparències niades es tapen entre elles
    level = [(r + 0.0007, z) for r, z in ((q.x, q.y) for q in catmull([Vector((a, b, 0)) for a, b in prof[1:6]], 4)) if z < 0.080]
    turn([(0, 0.001)] + level[1:] + [(0, level[-1][1])], "MAT_RvWine", segs=30, angle=60)
    worm([(0.052, 0, 0.040, 0.022), (0.085, 0, 0.080, 0.014), (0.125, 0, 0.135, 0.0075), (0.165, 0, 0.190, 0.004), (0.175, 0, 0.204, 0.0032)], GLASS, 14, 4)
    turn([(0, 0.205), (0.0135, 0.205), (0.0195, 0.232), (0, 0.234)], "MAT_FnCork", segs=14)


def mortar():
    """Morter groc i verd de ceràmica amb mà de fusta i allioli."""
    m = "MAT_FnYellow"
    vessel([(0.050, 0), (0.054, 0.006), (0.050, 0.014), (0.066, 0.040), (0.078, 0.082), (0.085, 0.086), (0.084, 0.094)], 0.010, m, segs=34, angle=60)
    for i in range(4):
        a = tau * i / 4 + pi / 4
        with group((0.080 * cos(a), 0.080 * sin(a), 0.082), (0, 0, a)):
            cushion((0.026, 0.034, 0.022), (0.004, 0, 0), m, 0.1, r=0.009, wrinkle=0, n=5)
    for i in range(7):
        a = tau * i / 7 + 0.2
        worm([(0.0725 * cos(a), 0.0725 * sin(a), 0.066, 0.004), (0.070 * cos(a + 0.05), 0.070 * sin(a + 0.05), 0.050, 0.010), (0.0635 * cos(a - 0.05), 0.0635 * sin(a - 0.05), 0.032, 0.004)], GREEN, 8, 3, 0.6)
    turn([(0, 0.048), (0.03, 0.045), (0.0575, 0.041), (0.050, 0.034), (0, 0.034)], "MAT_RvFat", segs=24, angle=60)
    with group((0.012, 0.004, 0.030), (0.10, radians(33), 0.4)):
        turn([(0, 0), (0.016, 0.003), (0.023, 0.014), (0.021, 0.030), (0.011, 0.048), (0.010, 0.10), (0.014, 0.150), (0.012, 0.165), (0, 0.170)], "MAT_FnOak", segs=18, angle=70, smooth=2)
    # Alls al costat
    for i, (x, y) in enumerate(((0.13, -0.05), (0.155, -0.015), (0.12, 0.015))):
        with group((x, y, 0.009), (0, 0, i * 2.0)):
            worm([(-0.014, 0, 0, 0.004), (-0.005, 0, 0.001, 0.0095), (0.007, 0, 0.001, 0.008), (0.018, 0, 0.003, 0.002)], "MAT_RvIvory", 9, 3)


def meat_grinder():
    """Picadora manual cargolada a un llistó, amb carn sortint del disc."""
    box((0.30, 0.16, 0.030), (0, 0.045, 0.115), PINE, 0.004)
    for x in (-0.115, 0.115):
        box((0.05, 0.14, 0.098), (x, 0.045, 0.052), PINE, 0.004)
        box((0.054, 0.15, 0.008), (x, 0.045, 0.004), PINE, 0.002)
    # Mordassa
    slab(0.050, 0.075, 0.01, [(0.1285, 0), (0.137, 0), (0.140, 0.003)], ALU, (0, 0.0, 0), n=3)
    pipe([(0, -0.045, 0.134), (0, -0.050, 0.060), (0, -0.005, 0.060)], 0.0095, ALU, 0.015, 10, 4)
    pipe([(0, 0.0, 0.035), (0, 0.0, 0.092)], 0.0055, STEEL, 0, 8, 1)
    turn([(0, 0), (0.016, 0), (0.016, 0.004), (0, 0.006)], STEEL, (0, 0, 0.092), segs=16)
    pipe([(-0.022, 0, 0.036), (0.022, 0, 0.036)], 0.004, STEEL, 0, 8, 1)
    # Columna, cos horitzontal i tremuja
    worm([(0, 0.0, 0.136, 0.026), (0, 0.004, 0.17, 0.016), (0, 0.006, 0.21, 0.018), (0, 0.006, 0.235, 0.030)], ALU, 16, 3)
    with group((0, 0.075, 0.258), FRONT):
        turn([(0, -0.012), (0.012, -0.012), (0.016, 0.0), (0.028, 0.012), (0.033, 0.050), (0.036, 0.100), (0.043, 0.104), (0.043, 0.128), (0.038, 0.132), (0.036, 0.126), (0, 0.126)], ALU, segs=28)
        for i in range(8):
            a = tau * i / 8
            box((0.008, 0.006, 0.020), (0.0435 * cos(a), 0.0435 * sin(a), 0.116), ALU, 0.002, (0, 0, a))
        for i in range(19):
            a, q = i * 2.4, 0.0078 * i ** 0.5
            if i % 3 == 0:
                worm([(q * cos(a), q * sin(a), 0.124, 0.0032), (q * cos(a) * 1.1, q * sin(a) - 0.004, 0.140, 0.0034), (q * cos(a) * 1.2, q * sin(a) - 0.024 - 0.001 * i, 0.150, 0.0030)], MEAT, 6, 3)
            else:
                cyl(0.0030, 0.002, (q * cos(a), q * sin(a), 0.1262), DARK, segs=6)
    vessel([(0.024, 0.280), (0.024, 0.315), (0.060, 0.350), (0.075, 0.360), (0.076, 0.366)], 0.003, ALU, (0, 0.015, 0), segs=30, smooth=2)
    cushion((0.075, 0.07, 0.045), (0, 0.015, 0.352), MEAT, 0.2, (0.2, 0.1, 0.5), 0.02, 0.008, 7)
    # Maneta
    pipe([(0, 0.082, 0.258), (0, 0.108, 0.258)], 0.008, STEEL, 0, 10, 1)
    worm([(0, 0.107, 0.258, 0.012), (0.02, 0.110, 0.245, 0.0085), (0.075, 0.118, 0.205, 0.0075), (0.125, 0.122, 0.172, 0.009), (0.130, 0.122, 0.169, 0.005)], ALU, 10, 3)
    turn([(0, 0), (0.008, 0), (0.012, 0.012), (0.015, 0.035), (0.013, 0.060), (0.006, 0.068), (0, 0.069)], "MAT_FnOak", (0.123, 0.124, 0.173), (-pi / 2, 0, 0), 16, 60)
    # Plat que recull la carn
    plate(0, -0.135, 0, 0.095, mat="MAT_FnEnamel", rim="MAT_FnEnamelBlue")
    for i in range(26):
        a, q = i * 2.4, 0.010 * i ** 0.5
        z = 0.012 + 0.030 * (1 - q / 0.055)
        worm([(q * cos(a) - 0.014, q * sin(a) - 0.135, z, 0.0032), (q * cos(a), q * sin(a) - 0.129, z + 0.006, 0.0034), (q * cos(a) + 0.014, q * sin(a) - 0.137, z - 0.001, 0.0032)], MEAT, 5, 2)


def knife_block():
    """Bloc inclinat amb ganivets, xaira i tisores al costat."""
    with group((0, 0, 0)):
        board([(0.085, 0.002), (0.085, 0.10), (0.012, 0.225), (-0.075, 0.175), (-0.050, 0.075), (-0.060, 0.002)], -0.055, 0.055, "MAT_FnTeak", "x", 20)
        box((0.120, 0.160, 0.014), (0, 0.012, 0.007), "MAT_FnTeak", 0.004)
    # Els mànecs surten perpendiculars a la cara de dalt, inclinada 30°
    n = (sin(radians(-30)), cos(radians(30)))
    for i in range(6):
        row, k = divmod(i, 3)
        x = -0.032 + 0.032 * k
        y0, z0 = (-0.052 + 0.052 * row), (0.1885 + 0.030 * row)
        l = (0.105, 0.115, 0.100, 0.090, 0.085, 0.10)[i]
        with group((x, y0, z0), (radians(30), 0, 0)):
            box((0.0035, 0.030 if row == 0 else 0.020, 0.018), (0, 0, 0.006), STEEL, 0.001)
            if i == 5:
                turn([(0, 0.010), (0.013, 0.010), (0.013, 0.014), (0.008, 0.018), (0.011, 0.05), (0.010, 0.09), (0.012, 0.10), (0, 0.105)], BAK, segs=14, smooth=1)
                continue
            slab(0.016, 0.028 if row == 0 else 0.022, 0.006, [(0.014, 0.001), (0.018, 0), (l * 0.6, 0.0015), (l, 0), (l + 0.006, 0.004)], "MAT_FnWalnut" if row == 0 else BAK, n=3)
            for zz in (0.35, 0.72):
                cyl(0.0028, 0.0172, (0, 0, l * zz), BRASS, (0, pi / 2, 0), 8)
    # Tisores
    with group((0.13, -0.03, 0.0005), (0, 0, 0.5)):
        for s in (-1, 1):
            board([(-0.004 * s, 0.0), (0.006 * s, 0.0), (0.0015 * s + 0.006 * -s, 0.10)] if s > 0 else [(0.006, 0.0), (-0.004, 0.0), (0.004, 0.10)], 0.001 if s > 0 else 0.0045, 0.0038 if s > 0 else 0.0072, STEEL, "z")
            pipe([(0, 0.004, 0.0045), (s * 0.012, -0.022, 0.0055)], 0.0045, "MAT_FnRed", 0, 8, 1)
            ring(0.016, 0.0045, (s * 0.021, -0.042, 0.0055), "MAT_FnRed", a=18, b=7)
        cyl(0.005, 0.0085, (0, 0.010, 0.0048), BRASS, segs=10)


def dirty_dishes():
    """Pila inestable de plats bruts, bol, tasses i coberts."""
    rng, z = Random(8), 0.0
    for i in range(9):
        r = (0.125, 0.125, 0.12, 0.125, 0.105, 0.12, 0.105, 0.095, 0.095)[i]
        x, y = 0.004 * i * sin(i * 0.9), 0.0035 * i * cos(i * 1.7)
        plate(x, y, z, r, PORC if i % 4 != 2 else "MAT_FnGlaze", (rng.uniform(-0.035, 0.035) if i else 0, rng.uniform(-0.035, 0.035) if i else 0, 0))
        if i in (2, 5, 7):
            cushion((0.05, 0.035, 0.007), (x + r * 0.72 * cos(i), y + r * 0.72 * sin(i), z + 0.018), "MAT_FnStain", 0.2, (0, 0, i), 0.003, 0.003, 6, seed=i)
        z += 0.0125 if i not in (2, 5) else 0.0165
    with group((0.01, 0.004, z - 0.002), (0.05, -0.04, 0)):
        vessel([(0.035, 0), (0.038, 0.008), (0.066, 0.035), (0.078, 0.060)], 0.004, "MAT_FnGlaze", segs=26, smooth=2)
        turn([(0, 0.026), (0.052, 0.026), (0.052, 0.022), (0, 0.022)], "MAT_FnStain", segs=20)
        with group((0.028, 0, 0.055), (0, -0.75, 0.5)):
            spoon()
        with group((-0.01, 0.03, 0.056), (0, -0.8, 2.2)):
            fork()
    # Plat de sopa i bol a part, copa i tassa caigudes
    plate(-0.23, -0.02, 0, 0.115)
    turn([(0, 0.0062), (0.06, 0.0062), (0.045, 0.009), (0, 0.010)], "MAT_FnStain", (-0.225, -0.03, 0), segs=14)
    with group((-0.235, 0.0, 0.021), (0.03, 0.02, 0)):
        vessel([(0.035, 0), (0.038, 0.006), (0.060, 0.030), (0.070, 0.050)], 0.0035, PORC, segs=24, smooth=2)
    with group((-0.20, -0.055, 0.017), (0, -0.09, -0.6)):
        knife(0.10, 0.018, STEEL, STEEL)
    teacup(0.20, -0.06, 0.0, rot=0.6)
    turn([(0, 0.020), (0.030, 0.020), (0.030, 0.016), (0, 0.016)], "MAT_FnStain", (0.20, -0.06, 0), segs=16)
    teacup(0.21, 0.075, 0.0405, rot=pi / 2, tilt=(0, pi / 2, 0.4))
    tumbler(0.17, 0.0, 0.0, 0.032, 0.095, "MAT_RvGlassSmoke")


def place_setting():
    """Servei parat: estovalla individual, plats, coberts, tovalló, got i copa."""
    n = 26
    sheet(lambda u, v: (-0.23 + 0.46 * u, -0.17 + 0.34 * v, 0.0016 + 0.0008 * sin(u * 17) * sin(v * 13)), n, 14, 0.002, "MAT_FnCheck")
    for k in range(24):
        for s in (-1, 1):
            box((0.010, 0.002, 0.001), (s * 0.234, -0.16 + 0.32 * k / 23, 0.0016), "MAT_FnLinen", 0)
    plate(0, 0, 0.0035, 0.130, rim="MAT_FnGilt")
    with group((0, 0, 0.0125)):
        vessel([(0.050, 0), (0.055, 0.003), (0.082, 0.026), (0.108, 0.034), (0.110, 0.036)], 0.0035, PORC, segs=32)
        ring(0.1085, 0.0018, (0, 0, 0.0358), "MAT_FnGilt", a=32, b=5)
    with group((-0.165, 0, 0.003), (0, 0, pi / 2)):
        fork()
    with group((0.160, -0.02, 0.003), (0, 0, pi / 2)):
        knife(0.11, 0.019, "MAT_RvIvory", STEEL)
    with group((0.190, 0, 0.003), (0, 0, pi / 2)):
        spoon()
    # Tovalló plegat en ventall dins el plat fondo
    with group((0, 0.01, 0.0195)):
        sheet(lambda u, v: (0.012 * (1 - v) * (2 * u - 1) + 0.105 * v * sin(1.9 * (u - 0.5)), 0.010 * cos(u * tau * 6) * (0.35 + v), 0.012 + 0.105 * v * cos(1.9 * (u - 0.5))), 48, 4, 0.0018, "MAT_FnLinen")
        ring(0.013, 0.004, (0, 0, 0.024), "MAT_FnGilt", a=18, b=6)
    # Copa de vi i got d'aigua
    turn([(0, 0), (0.034, 0), (0.034, 0.002), (0.006, 0.006), (0.0038, 0.02), (0.0038, 0.075), (0.012, 0.085), (0.034, 0.108), (0.038, 0.135), (0.032, 0.170), (0.0305, 0.170), (0.0365, 0.135), (0.032, 0.110), (0, 0.088)], GLASS, (0.125, 0.150, 0.003), segs=26, angle=60)
    turn([(0, 0.0845), (0.0125, 0.0848), (0.0346, 0.1078), (0.0382, 0.128), (0, 0.128)], "MAT_RvWine", (0.125, 0.150, 0.003), segs=22, angle=60)
    tumbler(0.19, 0.115, 0.003, 0.031, 0.085)
    with group((-0.16, 0.13, 0.003)):
        plate(0, 0, 0, 0.065, rim="MAT_FnGilt")
        worm([(-0.045, 0, 0.022, 0.010), (-0.03, 0, 0.025, 0.021), (0.0, 0.004, 0.027, 0.024), (0.03, 0, 0.025, 0.020), (0.046, 0, 0.022, 0.008)], BREAD, 12, 3, 0.85)


def tea_kettle():
    """Tetera d'esmalt vermell amb nansa de tub i xiulet."""
    m = "MAT_FnPaintRed"
    turn([(0, 0), (0.092, 0), (0.104, 0.008), (0.112, 0.040), (0.100, 0.085), (0.066, 0.118), (0.048, 0.124), (0.046, 0.130), (0, 0.130)], m, segs=36, angle=60, smooth=2)
    turn([(0.1035, 0.004), (0.1065, 0.006), (0.1085, 0.013), (0.1055, 0.014)], CHR, segs=36)
    turn([(0, 0.128), (0.050, 0.128), (0.050, 0.132), (0.034, 0.142), (0.010, 0.147), (0, 0.147)], m, segs=28)
    turn([(0, 0.145), (0.006, 0.145), (0.006, 0.152), (0.014, 0.160), (0.012, 0.170), (0, 0.173)], BAK, segs=16)
    worm([(0.092, 0, 0.056, 0.026), (0.122, 0, 0.080, 0.019), (0.142, 0, 0.112, 0.013), (0.158, 0, 0.130, 0.012), (0.164, 0, 0.136, 0.0125)], m, 14, 4)
    with group((0.163, 0, 0.135), (0, radians(48), 0)):
        turn([(0, 0), (0.014, 0), (0.015, 0.006), (0.011, 0.016), (0.004, 0.018), (0, 0.018)], CHR, segs=16)
    for x in (-0.072, 0.066):
        box((0.016, 0.022, 0.020), (x, 0, 0.114), CHR, 0.004)
    pipe([(-0.074, 0, 0.114), (-0.092, 0, 0.200), (0.0, 0, 0.238), (0.080, 0, 0.200), (0.068, 0, 0.114)], 0.0055, CHR, 0.07, 9, 5)
    worm([(-0.052, 0, 0.2195, 0.007), (-0.035, 0, 0.225, 0.0115), (0.0, 0, 0.2275, 0.012), (0.035, 0, 0.225, 0.0115), (0.050, 0, 0.2200, 0.007)], BAK, 12, 3)
    for x, z, r in ((0.02, 0.05, 0.007), (-0.05, 0.035, 0.005)):
        with group((x, -0.1105 if x > 0 else -0.099, z), (pi / 2, 0, 0 if x > 0 else -0.5)):
            turn([(0, 0.0005), (r, 0.0), (r * 0.8, 0.0022), (0, 0.0025)], DARK, segs=9)


def thermos():
    """Termos d'esmalt amb tapa-got i quadres escocesos, i el got ple al costat."""
    turn([(0, 0), (0.044, 0), (0.047, 0.004), (0.047, 0.022), (0, 0.022)], CHR, segs=30)
    turn([(0, 0.020), (0.0455, 0.020), (0.0455, 0.215), (0, 0.215)], "MAT_RvPaintMaroon", segs=30)
    for z in (0.055, 0.105, 0.155, 0.195):
        turn([(0.0450, z - 0.006), (0.0463, z - 0.006), (0.0463, z + 0.006), (0.0450, z + 0.006)], "MAT_RvPaintCream", segs=30)
    for i in range(8):
        a = tau * i / 8
        box((0.0025, 0.009, 0.190), (0.0457 * cos(a), 0.0457 * sin(a), 0.1175), "MAT_RvPaintNavy", 0, (0, 0, a))
    turn([(0, 0.212), (0.047, 0.212), (0.047, 0.222), (0.040, 0.238), (0.030, 0.243), (0.030, 0.252), (0, 0.252)], CHR, segs=30)
    turn([(0, 0.250), (0.022, 0.250), (0.020, 0.285), (0, 0.287)], "MAT_FnCork", segs=18)
    pipe([(0.046, 0, 0.190), (0.078, 0, 0.185), (0.078, 0, 0.080), (0.046, 0, 0.075)], 0.006, CHR, 0.025, 10, 4)
    with group((-0.095, -0.03, 0)):
        vessel([(0.028, 0), (0.031, 0.003), (0.036, 0.055), (0.0375, 0.057)], 0.002, CHR, segs=26)
        turn([(0, 0.042), (0.0325, 0.042), (0.0325, 0.038), (0, 0.038)], "MAT_FnStain", segs=22)
        pipe([(0.034, 0, 0.048), (0.054, 0, 0.046), (0.050, 0, 0.018), (0.032, 0, 0.016)], 0.003, CHR, 0.012, 7, 3)


def tin_stack():
    """Piràmide de llaunes amb una d'abonyegada, una d'oberta i un obrellaunes."""
    rng = Random(2)
    for lvl, n in enumerate((4, 3, 2)):
        for i in range(n):
            if (lvl, i) == (2, 1):
                continue
            tin((i - (n - 1) / 2) * 0.079, 0.004 * (-1) ** i, lvl * 0.1105, label=(PAPER, "MAT_FnRed", "MAT_FnFolder", None, "MAT_FnEnamelGreen")[(lvl * 2 + i * 3) % 5])
    for i in range(3):
        tin((i - 1) * 0.079, 0.080, 0, label=(None, PAPER, "MAT_FnRed")[i])
    with group((0.215, -0.060, 0.0378), (0, pi / 2, 0.7)):
        tin(0, 0, -0.055, label="MAT_FnRed")
    with group((-0.20, -0.07, 0)):
        tin(0, 0, 0, 0.040, 0.06, PAPER, True)
        turn([(0, 0.048), (0.034, 0.047), (0.034, 0.040), (0, 0.040)], "MAT_FnOnion", segs=18)
        with group((0, 0.038, 0.060), (radians(68), 0, 0)):
            turn([(0, 0), (0.0365, 0), (0.0365, 0.001), (0.024, 0.001), (0.022, 0.0025), (0, 0.0025)], ZINC, (0, 0.037, 0), segs=20)
        with group((0.012, -0.012, 0.062), (0, -1.0, 0.4)):
            spoon(0.16)
    with group((-0.09, -0.115, 0.004), (0, 0, 0.25)):
        slab(0.10, 0.020, 0.008, [(-0.003, 0.002), (-0.001, 0), (0.008, 0), (0.010, 0.002)], "MAT_FnOak", (-0.02, 0, 0), n=3)
        worm([(0.028, 0, 0.004, 0.0045), (0.055, 0, 0.004, 0.0045), (0.070, 0.012, 0.004, 0.005), (0.078, 0.026, 0.004, 0.0015)], IRON, 7, 3, 0.6)


def preserves():
    """Grup de conserves casolanes: tomàquet, préssec, olives, albergínia i mel."""
    jar(-0.115, 0.02, 0, 0.050, 0.165, RED, a=-0.2)
    jar(-0.005, 0.045, 0, 0.050, 0.165, "MAT_RvFruitOrange", cloth="MAT_FnCheck", a=0.1)
    jar(0.105, 0.03, 0, 0.044, 0.135, "MAT_RvLeafOlive", a=0.25)
    jar(-0.055, -0.060, 0, 0.038, 0.105, "MAT_FnAubergine", cloth="MAT_RvCanvasRed", a=0.0)
    with group((0.055, -0.062, 0)):
        turn([(0, 0.003), (0.033, 0.003), (0.035, 0.010), (0.035, 0.048), (0, 0.048)], "MAT_RvPlasticYellow", segs=18)
        vessel([(0.035, 0), (0.038, 0.006), (0.038, 0.062), (0.032, 0.074), (0.032, 0.085)], 0.0018, GLASS, segs=20)
        with group((0.012, 0, 0.022), (0, 0.42, 0.3)):
            turn([(0, 0), (0.008, 0.002), (0.011, 0.012), (0.008, 0.024), (0.004, 0.028), (0.004, 0.125), (0, 0.127)], "MAT_FnOak", segs=12, smooth=1)
    with group((0.135, -0.055, 0.0005), (0, 0, 0.6)):
        turn([(0, 0), (0.034, 0), (0.035, 0.002), (0.035, 0.013), (0.032, 0.015), (0.032, 0.003), (0, 0.003)], ZINC, segs=22)


def canisters():
    """Joc de pots d'esmalt en escala (cafè, sucre, sal) amb plaques."""
    x = -0.17
    for i, (r, h) in enumerate(((0.062, 0.165), (0.053, 0.140), (0.045, 0.115), (0.037, 0.092))):
        x += r
        with group((x, 0.0, 0), (0, 0, 0.12 * (-1) ** i)):
            turn([(0, 0), (r * 0.97, 0), (r, 0.003), (r, h), (0, h)], "MAT_RvPaintCream", segs=30)
            ring(r, 0.0018, (0, 0, h * 0.12), "MAT_FnEnamelBlue", a=30, b=5)
            lift = 0.0 if i != 1 else 0.0
            turn([(0, h - 0.002), (r * 1.035, h - 0.002), (r * 1.035, h + 0.016), (r * 0.98, h + 0.021), (r * 0.5, h + 0.027), (0, h + 0.028)], "MAT_FnEnamelBlue", segs=30)
            turn([(0, 0), (0.005, 0), (0.004, 0.006), (0.010, 0.012), (0.009, 0.019), (0, 0.022)], BAK, (0, 0, h + 0.0265), segs=14)
            a1, m = 0.52, 6
            pts = [-pi / 2 - a1 + 2 * a1 * k / m for k in range(m + 1)]
            o = loft([[(r * q * cos(t), r * q * sin(t), z) for t, q in [(t, 1.022) for t in pts] + [(t, 0.99) for t in reversed(pts)]] for z in (h * 0.42, h * 0.66)], "Placa", "MAT_FnEnamelBlue")
            add(o)
            for k in range(4 - i % 2):
                t = -pi / 2 - 0.27 + 0.18 * k + (0.09 if i % 2 else 0)
                box((0.0015, 0.0055, h * 0.10), (r * 1.022 * cos(t), r * 1.022 * sin(t), h * 0.54), PAPER, 0, (0, 0, t))
        x += r + 0.012


ASSETS = {
    "RV_CoffeeGrinder": (coffee_grinder, "Molinet de cafè de caixa amb maneta", "sobretaula", ["cuina", "bar", "casa"]),
    "RV_MokaPot": (moka, "Cafetera italiana d'alumini", "sobretaula", ["cuina", "bar", "campament", "casa"]),
    "RV_StandMixer": (stand_mixer, "Batedora planetària dels cinquanta amb bol", "sobretaula", ["cuina", "pastisseria", "casa"]),
    "RV_KitchenScale": (kitchen_scale, "Bàscula de cuina d'esfera amb pomes", "sobretaula", ["cuina", "botiga", "mercat"]),
    "RV_PressureCooker": (pressure_cooker, "Olla exprés d'alumini amb pont de cargol", "sobretaula", ["cuina", "casa"]),
    "RV_PaellaTrivet": (paella, "Paella gran amb arròs sobre trespeus i cremador de gas", "terra", ["cuina", "poble", "platja", "festa", "campament"]),
    "RV_HangingPans": (hanging_pans, "Barra de paret amb paelles, cassó i estris (z = 0 a la barra)", "paret", ["cuina", "bar", "mansió"]),
    "RV_DishDrainer": (dish_drainer, "Escorreplats de filferro amb plats, gots i coberts", "sobretaula", ["cuina", "bar", "casa"]),
    "RV_Cantir": (cantir, "Càntir blanc amb nansa de pont i galet", "sobretaula", ["cuina", "poble", "casa"]),
    "RV_Botijo": (botijo, "Botijo de fang vermell sobre el seu plat", "sobretaula", ["cuina", "poble", "camp"]),
    "RV_DemijohnWicker": (demijohn, "Garrafa de vidre folrada de vímet", "terra", ["cuina", "celler", "rebost", "poble"]),
    "RV_Porron": (porron, "Porró de vidre amb vi negre", "sobretaula", ["cuina", "bar", "poble"]),
    "RV_MortarPestle": (mortar, "Morter de ceràmica amb mà de fusta, allioli i alls", "sobretaula", ["cuina", "poble", "farmàcia"]),
    "RV_MeatGrinder": (meat_grinder, "Picadora de carn manual cargolada a un banc, amb plat", "sobretaula", ["cuina", "carnisseria"]),
    "RV_KnifeBlock": (knife_block, "Bloc de ganivets amb xaira i tisores", "sobretaula", ["cuina", "bar"]),
    "RV_DirtyDishes": (dirty_dishes, "Pila de plats i tasses bruts", "sobretaula", ["cuina", "bar", "motel", "abandonat"]),
    "RV_PlaceSetting": (place_setting, "Servei parat amb plats, coberts, tovalló i copa", "sobretaula", ["menjador", "mansió", "bar", "motel"]),
    "RV_TeaKettle": (tea_kettle, "Tetera d'esmalt vermell escantonada", "sobretaula", ["cuina", "casa", "campament"]),
    "RV_ThermosFlask": (thermos, "Termos de quadres amb el got ple", "sobretaula", ["cuina", "oficina", "campament", "fàbrica"]),
    "RV_TinStack": (tin_stack, "Llaunes apilades, una oberta amb cullera", "sobretaula", ["cuina", "rebost", "búnker", "botiga"]),
    "RV_PreserveJars": (preserves, "Pots de conserva casolana i mel", "sobretaula", ["cuina", "rebost", "mercat"]),
    "RV_CanisterSet": (canisters, "Joc de pots d'esmalt en escala", "sobretaula", ["cuina", "casa", "botiga"]),
}
