"""Escalfor, rebedor i racons de la casa: llar de foc, estufes, rellotge, penja-robes, biombo..."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector, noise

from furn_lib import (ball, bar, box, bottle, caster, cushion, cyl, group, knob, pipe, ring, sheet, turn)
from furn_plant_cloth import _sewing_head
from res_gas import _bottle
from res_sala_b import pan
from res_sala_lib import (along, bend, blob, cabriole, coil, decal, face, fringe, granny, line, loop, oval, pad, side, skin, smooth2, studs, top, tube)

FAMILY = "mobiliari"
WAL, OAK, BRASS, CHROME, IRON = "MAT_FnWalnut", "MAT_FnOak", "MAT_FnBrass", "MAT_FnChrome", "MAT_RvCastIron"
MAH, BURL, SHADOW, BAK, CROCHET = "MAT_RvMahogany", "MAT_FnBurl", "MAT_FnShadow", "MAT_FnBakelite", "MAT_FnCrochet"
TILE = "MAT_RvTex_sala_rajola"


# --- Foc ------------------------------------------------------------------------

def _log(a, b, r, mat, seed=0):
    a, b = Vector(a), Vector(b)
    n = 6
    pts = [a.lerp(b, i / n) + noise.noise_vector(Vector((i * 0.9, seed, 2))) * r * 0.35 for i in range(n + 1)]
    tube(pts, [r * (1 + 0.16 * noise.noise(Vector((i * 1.7, seed * 2.1, 5)))) for i in range(n + 1)], mat, 9)


def fireplace():
    """Xemeneia de rajola amb biga de repisa, campana de coure, morillos i troncs cremats."""
    plas, brick = "MAT_RvPlasterWhite", "MAT_RvBrickPlain"
    yb = 0.24
    # Pilars, llinda i fons
    for s in (-1, 1):
        box((0.330, 0.430, 1.020), (s * 0.535, yb - 0.215, 0.560), plas, 0.010)
        decal(0.300, 0.900, (s * 0.535, yb - 0.4325, 0.590), TILE, (0, 0, 0), (0, 0, 0.5, 1) if s < 0 else (0.5, 0, 1, 1))
        for z in (0.128, 1.052):
            pan((0.336, 0.012, 0.018), (s * 0.535, yb - 0.434, z), "MAT_RvTileBlue", 0.004)
        for q in (-1, 1):
            pan((0.014, 0.012, 0.930), (s * 0.535 + q * 0.158, yb - 0.4335, 0.590), "MAT_RvTileBlue", 0.004)
        box((0.060, 0.330, 0.700), (s * 0.352, yb - 0.180, 0.420), brick, 0.003)
    box((0.760, 0.426, 0.330), (0, yb - 0.2155, 0.908), plas, 0.008)
    decal(0.720, 0.180, (0, yb - 0.4315, 0.955), TILE, (0, 0, 0), (0, 0.0, 1, 0.25))
    for q in (-1, 1):
        pan((0.738, 0.012, 0.014), (0, yb - 0.4325, 0.955 + q * 0.097), "MAT_RvTileBlue", 0.004)
    box((0.700, 0.040, 0.720), (0, yb - 0.022, 0.420), brick, 0.0)
    for k in range(9):
        pan((0.655, 0.006, 0.007), (0, yb - 0.0425, 0.110 + 0.078 * k), SHADOW, 0.0)
    # Solera i repisa
    box((1.500, 0.636, 0.075), (0, yb - 0.322, 0.0375), "MAT_FnTerracotta", 0.008)
    box((1.560, 0.520, 0.085), (0, yb - 0.258, 1.108), "MAT_FnBark", 0.014, segs=3)
    for s in (-1, 1):
        side(smooth2([(yb - 0.425, 1.070), (yb - 0.500, 1.070), (yb - 0.495, 1.030), (yb - 0.465, 1.000), (yb - 0.450, 0.950), (yb - 0.425, 0.930)], 2), 0.075, s * 0.62, "MAT_FnBark", 0.006)
    # Campana petita de coure repussat
    sheet(lambda u, v: ((u - 0.5) * (0.66 - 0.04 * v), yb - 0.430 - 0.085 * sin(pi * u) ** 0.6 * (1 - v) ** 1.2 - 0.004, 0.665 + 0.150 * v + 0.022 * sin(pi * u) * (1 - v)), 24, 6, 0.004, "MAT_FnCopper", 60)
    studs([(-0.30 + 0.06 * i, yb - 0.4405, 0.806) for i in range(11)], (0, -1, 0), 0.007, BRASS)
    # Morillos, graella, troncs i cendra
    for s in (-1, 1):
        turn([(0, 0), (0.030, 0), (0.014, 0.018), (0.010, 0.050), (0.018, 0.075), (0.009, 0.10), (0.012, 0.20), (0.022, 0.225), (0.026, 0.250), (0.012, 0.272), (0, 0.280)], IRON, (s * 0.20, yb - 0.420, 0.074), segs=14)
        bend([(s * 0.20, yb - 0.420, 0.150), (s * 0.20, yb - 0.30, 0.142), (s * 0.20, yb - 0.10, 0.142), (s * 0.20, yb - 0.075, 0.075)], 0.010, IRON, 4, 8)
        for t in (-1, 1):
            bend([(s * 0.20, yb - 0.420, 0.110), (s * 0.20 + t * 0.035, yb - 0.425, 0.115), (s * 0.20 + t * 0.055, yb - 0.430, 0.073)], 0.008, IRON, 4, 7)
    _log((-0.27, yb - 0.17, 0.195), (0.26, yb - 0.19, 0.198), 0.046, "MAT_RvWoodBurnt", 1)
    _log((-0.25, yb - 0.30, 0.190), (0.27, yb - 0.27, 0.193), 0.040, "MAT_RvWoodBurnt", 4)
    _log((-0.20, yb - 0.27, 0.268), (0.24, yb - 0.20, 0.276), 0.042, "MAT_FnBark", 7)
    blob(lambda a, v: (0.29 * cos(a) * (1 - v ** 2) ** 0.8, yb - 0.215 + 0.135 * sin(a) * (1 - v ** 2) ** 0.8, 0.072 + 0.052 * v + 0.008 * sin(3 * a) * v * (1 - v) * 4), 24, 5, "MAT_RvAsh")
    # Repisa: canelobres, gerra i un marc
    for x, h in ((-0.60, 0.13), (-0.48, 0.07)):
        turn([(0, 0), (0.045, 0), (0.040, 0.010), (0.012, 0.024), (0.018, 0.060), (0.009, 0.085), (0.016, 0.115), (0.026, 0.150), (0.024, 0.155), (0, 0.150)], BRASS, (x, yb - 0.27, 1.150), segs=18)
        turn([(0, 0), (0.012, 0), (0.0115, h), (0.007, h + 0.004), (0, h - 0.002)], "MAT_RvWax", (x, yb - 0.27, 1.298), segs=12)
        cyl(0.0012, 0.014, (x, yb - 0.27, 1.302 + h), "MAT_FnInk", segs=5)
    with group((0.02, yb - 0.13, 1.281), (-0.14, 0, 0.06)):
        box((0.30, 0.018, 0.24), (0, 0, 0), WAL, 0.005)
        box((0.255, 0.008, 0.195), (0, -0.0075, 0), "MAT_FnPaperOld", 0.0)
        bar((0, 0.01, 0.02), (0, 0.075, -0.112), 0.03, 0.004, WAL, 0.001)
    turn([(0, 0), (0.05, 0), (0.085, 0.07), (0.07, 0.15), (0.032, 0.19), (0.036, 0.225), (0.030, 0.225), (0.024, 0.19), (0, 0.17)], "MAT_FnTerracotta", (0.56, yb - 0.24, 1.150), segs=24, smooth=2)
    bend([(0.59, yb - 0.24, 1.362), (0.66, yb - 0.24, 1.350), (0.655, yb - 0.24, 1.275), (0.634, yb - 0.24, 1.262)], 0.009, "MAT_FnTerracotta", 4, 8)
    # Ferros del foc, repenjats
    for i, (x, dx) in enumerate(((0.715, -0.02), (0.755, 0.015))):
        pipe([(x, yb - 0.520, 0.082), (x + dx, yb - 0.452, 0.800)], 0.006, IRON, 0, 8, 1)
        ball(0.013, (x + dx, yb - 0.452, 0.805), BRASS, segs=10)
        if i:
            box((0.090, 0.012, 0.105), (x, yb - 0.516, 0.128), IRON, 0.004, (-0.09, 0, 0))


def stove_iron():
    """Estufa de llenya de fosa, panxuda, amb tub, bullidor i galleda de carbó."""
    box((0.80, 0.80, 0.012), (0, 0, 0.0061), "MAT_RvGalvanized", 0.003)
    for i in range(4):
        a = pi / 4 + pi / 2 * i
        cabriole(0.150 * cos(a), 0.150 * sin(a), 0.205, 0.055 * cos(a), 0.055 * sin(a), IRON, 0.026, 8)
    turn([(0, 0.170), (0.150, 0.170), (0.205, 0.185), (0.212, 0.200), (0.195, 0.212), (0.170, 0.225), (0.165, 0.285), (0.175, 0.300), (0.215, 0.36), (0.236, 0.45), (0.232, 0.54), (0.205, 0.625), (0.172, 0.680),
          (0.168, 0.700), (0.182, 0.706), (0.182, 0.720), (0.165, 0.728), (0.160, 0.835), (0.172, 0.845), (0.222, 0.855), (0.228, 0.868), (0.220, 0.880), (0, 0.882)], IRON, segs=40, angle=30)
    for z, r in ((0.330, 0.200), (0.450, 0.238), (0.570, 0.2255)):
        ring(r, 0.0055, (0, 0, z), IRON, a=40, b=6)
    # Porta corbada amb finestretes de mica
    def curved(x0, x1, z0, z1, off, mat, n=8):
        def rad(z):
            return 0.236 - 1.55 * (z - 0.475) ** 2
        sheet(lambda u, v: ((rad(z0 + (z1 - z0) * v) + off) * sin((x0 + (x1 - x0) * u) / 0.236), -(rad(z0 + (z1 - z0) * v) + off) * cos((x0 + (x1 - x0) * u) / 0.236), z0 + (z1 - z0) * v), n, 7, 0.012, mat, 45)
    curved(-0.115, 0.115, 0.375, 0.590, 0.012, IRON)
    for k in range(3):
        curved(-0.080 + 0.056 * k, -0.034 + 0.056 * k, 0.455, 0.560, 0.0165, "MAT_FnGlassAmber", 3)
    for z in (0.415, 0.555):
        cyl(0.010, 0.040, (-0.128, -0.212, z), IRON, segs=10)
    coil((0.118, -0.232, 0.480), (0.128, -0.315, 0.480), 0.010, 5, 0.0025, CHROME, 1.0, 8, 4)
    cyl(0.0045, 0.10, (0.122, -0.268, 0.480), IRON, (pi / 2, 0, -0.12), 8)
    # Portella de cendra amb rosca de tiratge
    pan((0.150, 0.030, 0.060), (0, -0.160, 0.252), IRON, 0.005)
    turn([(0, 0), (0.024, 0), (0.024, 0.008), (0.008, 0.012), (0.006, 0.022), (0, 0.023)], BRASS, (0, -0.174, 0.252), (pi / 2, 0, 0), 16)
    pan((0.300, 0.100, 0.014), (0, -0.215, 0.196), IRON, 0.005)
    # Tapes, bullidor
    ring(0.085, 0.003, (0.0, -0.075, 0.882), SHADOW, a=28, b=4)
    ring(0.050, 0.003, (0.0, -0.075, 0.882), SHADOW, a=22, b=4)
    with group((0.01, -0.090, 0.883), (0, 0, 0.5)):
        turn([(0, 0), (0.085, 0), (0.092, 0.010), (0.090, 0.050), (0.068, 0.098), (0.046, 0.110), (0.046, 0.116), (0.030, 0.126), (0, 0.130)], "MAT_FnEnamelBlue", segs=28, smooth=2)
        turn([(0, 0.128), (0.006, 0.128), (0.011, 0.142), (0, 0.150)], BAK, segs=12)
        bend([(0.075, 0, 0.040, 0.017), (0.110, 0, 0.070, 0.012), (0.135, 0, 0.108, 0.009), (0.150, 0, 0.116, 0.010)], 0, "MAT_FnEnamelBlue", 3, 10)
        bend([(-0.058, 0, 0.098), (-0.060, 0, 0.165), (0, 0, 0.200), (0.060, 0, 0.165), (0.058, 0, 0.098)], 0.0042, CHROME, 5, 7)
    # Tub amb colze i collarets
    pipe([(0, 0.110, 0.875), (0, 0.110, 1.62), (0, 0.330, 1.62), (0, 0.330, 2.30)], 0.058, "MAT_FnSootSteel", 0.10, 20, 6)
    for loc, rot in (((0, 0.110, 0.895), 0), ((0, 0.110, 1.30), 0), ((0, 0.330, 1.90), 0)):
        turn([(0.056, -0.018), (0.063, -0.018), (0.066, 0), (0.063, 0.018), (0.056, 0.018)], "MAT_FnSootSteel", loc, segs=22)
    turn([(0, 0), (0.020, 0), (0.006, 0.010), (0.006, 0.040), (0, 0.042)], BRASS, (0.056, 0.110, 1.12), (0, pi / 2, 0), 10)
    # Galleda de carbó i dos troncs
    with group((0.295, -0.255, 0.012), (0, 0, -0.5)):
        blob(lambda a, v: ((0.075 + 0.040 * v) * cos(a) + 0.030 * v * max(0, cos(a)) ** 2, (0.070 + 0.030 * v) * sin(a), 0.21 * v + 0.045 * v * max(0, cos(a)) ** 2 + 0.02 * v * max(0, -cos(a)) ** 2), 28, 5, "MAT_FnBlack", 40)
        for k in range(12):
            cushion((0.055, 0.045, 0.040), (0.055 * cos(k * 2.4) * (0.4 + k / 14), 0.055 * sin(k * 2.4) * (0.4 + k / 14), 0.222 + 0.012 * (k % 3)), "MAT_FnCoal", 0.1, (k, k * 0.7, k * 1.3), 0.012, 0.010, 4, seed=k)
        bend([(0.0, -0.100, 0.205), (-0.045, -0.085, 0.275), (-0.060, 0, 0.300), (-0.045, 0.085, 0.275), (0.0, 0.100, 0.205)], 0.0035, IRON, 4, 6)
    _log((-0.34, -0.34, 0.057), (-0.30, 0.10, 0.055), 0.042, "MAT_FnBark", 3)
    _log((-0.255, -0.31, 0.054), (-0.245, 0.06, 0.053), 0.038, "MAT_FnBark", 9)


def stove_butane():
    """Estufa de butà amb plaques ceràmiques, reixa i la bombona al darrere."""
    c = "MAT_RvPaintSand"
    w, d, h = 0.44, 0.40, 0.74
    for s in (-1, 1):
        for t in (-1, 1):
            caster(s * 0.180, t * 0.155, 0.026, 0.080, 0.6 * s + t)
        box((0.012, d, h - 0.10), (s * (w / 2 - 0.006), 0, 0.085 + (h - 0.10) / 2), c, 0.005)
        for k in range(5):
            pan((0.004, 0.16, 0.008), (s * (w / 2 + 0.0005), 0.05, 0.50 + 0.024 * k), SHADOW, 0.0)
    pan((w - 0.02, d - 0.004, 0.012), (0, 0, 0.088), c, 0.002)
    # Coberta arrodonida amb comandament
    side(smooth2([(-0.205, 0.700), (-0.212, 0.735), (-0.185, 0.762), (-0.05, 0.775), (0.12, 0.775), (0.195, 0.768), (0.205, 0.735)], 3) + [(0.200, 0.705)], w + 0.012, 0, c, 0.006)
    pan((0.16, 0.10, 0.008), (0.10, -0.02, 0.777), BAK, 0.003)
    turn([(0, 0), (0.030, 0), (0.028, 0.014), (0.018, 0.018), (0.016, 0.030), (0, 0.031)], "MAT_RvPlasticBlack", (0.13, -0.02, 0.780), segs=18)
    cyl(0.009, 0.012, (0.065, -0.02, 0.785), "MAT_FnPaintRed", segs=12)
    # Frontal: reflector, tres plaques i reixa
    pan((w - 0.022, 0.014, 0.165), (0, -d / 2 + 0.010, 0.180), c, 0.003)
    for k in range(4):
        pan((0.30, 0.004, 0.008), (0, -d / 2 + 0.002, 0.135 + 0.028 * k), SHADOW, 0.0)
    pan((w - 0.022, 0.010, 0.440), (0, -d / 2 + 0.085, 0.480), "MAT_FnSteel", 0.0)
    for s in (-1, 1):
        pan((0.008, 0.085, 0.440), (s * (w / 2 - 0.022), -d / 2 + 0.046, 0.480), "MAT_FnSteel", 0.0, (0, 0, s * 0.16))
    for k in range(3):
        z = 0.345 + 0.135 * k
        box((0.350, 0.030, 0.116), (0, -d / 2 + 0.064, z), "MAT_FnSootSteel", 0.004)
        for q in (-1, 1):
            box((0.158, 0.012, 0.094), (q * 0.084, -d / 2 + 0.046, z), "MAT_RvBrickPlain" if (k, q) != (2, 1) else "MAT_RvIvory", 0.003, segs=1)
            for i in range(4):
                pan((0.152, 0.003, 0.0035), (q * 0.084, -d / 2 + 0.0395, z - 0.030 + 0.020 * i), SHADOW, 0.0)
    for k in range(8):
        z = 0.285 + 0.055 * k
        pipe([(-0.196, -d / 2 + 0.010, z), (-0.180, -d / 2 - 0.016, z), (0.180, -d / 2 - 0.016, z), (0.196, -d / 2 + 0.010, z)], 0.0026, CHROME, 0.02, 6, 2)
    for x in (-0.12, 0, 0.12):
        pipe([(x, -d / 2 - 0.0205, 0.280), (x, -d / 2 - 0.0205, 0.675)], 0.0026, CHROME, 0, 6, 1)
    # Bombona, regulador i goma
    with group((0, 0.085, 0.094), scale=0.98):
        _bottle("MAT_RvPaintOrange")
    pipe([(0.02, 0.075, 0.645), (0.10, 0.08, 0.69), (0.17, 0.10, 0.60), (0.18, 0.02, 0.45), (0.15, -0.05, 0.36)], 0.007, "MAT_FnPaintRed", 0.06, 8, 4)


# --- Rellotge i rebedor -----------------------------------------------------------

def grandfather_clock():
    """Rellotge de peu amb caixa de noguera, pèndol, peses i fus de llautó."""
    m = WAL
    box((0.50, 0.285, 0.060), (0, 0, 0.030), m, 0.008)
    box((0.460, 0.255, 0.380), (0, 0, 0.245), m, 0.006)
    pan((0.330, 0.020, 0.250), (0, -0.128, 0.245), BURL, 0.009)
    box((0.500, 0.280, 0.024), (0, 0, 0.440), m, 0.010, segs=3)
    # Tronc buit amb porta de vidre
    for s in (-1, 1):
        box((0.030, 0.215, 1.000), (s * 0.178, 0, 0.945), m, 0.004)
        turn([(0, 0), (0.017, 0), (0.017, 0.030), (0.011, 0.045), (0.0125, 0.45), (0.011, 0.90), (0.017, 0.925), (0.017, 0.955), (0, 0.955)], m, (s * 0.186, -0.112, 0.470), segs=14)
        for z in (0.500, 1.392):
            ring(0.0145, 0.0035, (s * 0.186, -0.112, z), BRASS, a=16, b=6)
    pan((0.332, 0.012, 0.990), (0, 0.098, 0.945), m, 0.0)
    for s in (-1, 1):
        pan((0.040, 0.018, 0.940), (s * 0.138, -0.106, 0.945), m, 0.004)
        pan((0.238, 0.0175, 0.050), (0, -0.106, 0.945 + s * 0.447), m, 0.004)
    pan((0.240, 0.003, 0.850), (0, -0.103, 0.945), "MAT_RvGlassPane", 0.0)
    knob(0.138, -0.114, 0.965, 0.009, BRASS)
    box((0.500, 0.285, 0.026), (0, 0, 1.455), m, 0.010, segs=3)
    # Pèndol i peses
    with group((0, -0.030, 1.430), (0, 0.045, 0)):
        bar((0, 0, 0), (0, 0, -0.70), 0.012, 0.004, BRASS, 0.001)
        turn([(0, -0.008), (0.058, -0.004), (0.062, 0), (0.058, 0.004), (0.050, 0.006), (0.030, 0.012), (0, 0.014)], BRASS, (0, -0.004, -0.735), (pi / 2, 0, 0), 30)
    for x, z in ((-0.070, 0.96), (0.070, 0.70)):
        cyl(0.0012, 1.44 - z - 0.17, (x, 0.030, (1.44 + z + 0.17) / 2), "MAT_FnSteel", segs=5)
        turn([(0, 0), (0.021, 0.004), (0.023, 0.010), (0.023, 0.150), (0.018, 0.158), (0.004, 0.166), (0.004, 0.180), (0, 0.180)], BRASS, (x, 0.030, z), segs=18)
    # Cap amb arc, columnetes i esfera
    box((0.440, 0.240, 0.440), (0, 0.010, 1.688), m, 0.004)
    decal(0.300, 0.300, (0, -0.1135, 1.680), "MAT_RvTex_sala_esfera")
    ring(0.148, 0.006, (0, -0.114, 1.680), BRASS, (pi / 2, 0, 0), 40, 8)
    for s in (-1, 1):
        pan((0.026, 0.020, 0.360), (s * 0.166, -0.118, 1.680), m, 0.004)
        pan((0.350, 0.0195, 0.026), (0, -0.118, 1.680 + s * 0.170), m, 0.004)
        turn([(0, 0), (0.018, 0), (0.018, 0.020), (0.010, 0.032), (0.013, 0.10), (0.016, 0.20), (0.010, 0.345), (0.018, 0.358), (0.018, 0.385), (0, 0.385)], m, (s * 0.205, -0.128, 1.482), segs=14)
    for a, l, w in ((-0.95, 0.080, 0.010), (2.35, 0.115, 0.007)):
        with group((0, -0.120, 1.680), (0, a, 0)):
            face([(-0.004, -0.020), (0.004, -0.020), (0.0035, l * 0.55), (w, l * 0.68), (0, l), (-w, l * 0.68), (-0.0035, l * 0.55)], 0.0018, -0.0025 * (l > 0.1), "MAT_FnInk", 0.0)
    cyl(0.007, 0.010, (0, -0.121, 1.680), BRASS, (pi / 2, 0, 0), 12)
    box((0.500, 0.290, 0.022), (0, -0.004, 1.878), m, 0.009, segs=3)
    # Frontó partit amb volutes i pinacles
    for s in (-1, 1):
        prof = smooth2([(0.235, 1.886), (0.235, 1.912), (0.170, 1.928), (0.110, 1.975), (0.070, 2.028), (0.040, 2.035), (0.030, 2.010), (0.045, 1.985), (0.060, 1.940), (0.040, 1.886)], 3)
        face([(s * a, b) for a, b in prof], 0.030, -0.110, m, 0.005)
        turn([(0, -0.004), (0.016, -0.004), (0.014, 0.004), (0, 0.007)], BRASS, (s * 0.047, -0.125, 2.012), (pi / 2, 0, 0), 14)
        turn([(0, 0), (0.014, 0), (0.008, 0.012), (0.019, 0.034), (0.008, 0.056), (0.003, 0.085), (0, 0.088)], BRASS, (s * 0.215, -0.110, 1.888), segs=14)
    turn([(0, 0), (0.016, 0), (0.009, 0.020), (0.022, 0.048), (0.010, 0.078), (0.003, 0.125), (0, 0.128)], BRASS, (0, -0.110, 1.888), segs=14)


def _coat(loc, a, mat, l=1.02, seed=0, lining=None):
    """Abric penjat pel coll: plecs que s'obren cap avall i mànigues toves."""
    with group(loc, (0, 0, a)):
        def body(t, v):
            h = 1 - v
            w = 0.155 + 0.035 * h if v < 0.80 else 0.155 - 0.125 * ((v - 0.80) / 0.20) ** 1.5
            dp = 0.060 + 0.040 * h if v < 0.80 else 0.060 - 0.028 * ((v - 0.80) / 0.20)
            f = 1 + 0.13 * h ** 0.7 * sin(5 * t + seed + 1.4 * h) + 0.06 * h * sin(9 * t + 2 * seed)
            return w * f * cos(t), dp * f * sin(t) - 0.02 * h, -l * h - 0.012 * sin(3 * t) * (1 if v == 0 else 0)
        blob(body, 44, 14, mat)
        # Obertura del davant, solapes i butxaques
        for s in (-1, 1):
            pad(lambda u, v: (s * (0.012 + 0.066 * u * (0.3 + 0.7 * v)), -0.064 - 0.006 * u - 0.014 * (1 - v), -0.31 + 0.27 * v + 0.03 * u * v), 6, 8, 0.016, mat, 5, seed=seed + s)
            bend([(s * 0.120, 0, -0.095, 0.050), (s * 0.168, -0.012, -0.24, 0.056), (s * 0.185, -0.024, -0.44, 0.050), (s * 0.176, -0.044, -0.64, 0.043), (s * 0.172, -0.046, -0.67, 0.044)], 0, mat, 4, 12)
        for k in range(3):
            turn([(0, 0), (0.011, 0), (0.010, 0.003), (0, 0.004)], BAK, (0.015, -0.084 - 0.012 * k, -0.40 - 0.13 * k), (pi / 2, 0, 0), 10)
        blob(lambda t, v: ((0.062 - 0.012 * v) * cos(t), (0.042 - 0.006 * v) * sin(t) - 0.004, -0.050 + 0.062 * v + 0.012 * sin(t) * v), 18, 4, lining or mat)


def coat_stand():
    """Penja-robes de fusta corbada amb dos abrics, bufanda i barret."""
    w = "MAT_RvEbony"
    turn([(0, 0.17), (0.021, 0.17), (0.022, 0.60), (0.017, 1.70), (0.022, 1.74), (0.014, 1.765), (0.026, 1.80), (0.018, 1.835), (0, 1.845)], w, segs=16)
    for i in range(4):
        a = pi / 4 + pi / 2 * i
        c, s = cos(a), sin(a)
        bend([(0.020 * c, 0.020 * s, 0.56), (0.060 * c, 0.060 * s, 0.40), (0.135 * c, 0.135 * s, 0.24), (0.250 * c, 0.250 * s, 0.075), (0.300 * c, 0.300 * s, 0.012), (0.262 * c, 0.262 * s, 0.018), (0.215 * c, 0.215 * s, 0.075), (0.120 * c, 0.120 * s, 0.155), (0.018 * c, 0.018 * s, 0.185)], 0.0115, w, 5, 9)
    loop([(0.150 * cos(tau * i / 12), 0.150 * sin(tau * i / 12), 0.262) for i in range(12)], 0.0095, w, 3, 8)
    for i in range(6):
        a = tau * i / 6 + 0.26
        c, s = cos(a), sin(a)
        bend([(0.018 * c, 0.018 * s, 1.50), (0.075 * c, 0.075 * s, 1.545), (0.110 * c, 0.110 * s, 1.62), (0.090 * c, 0.090 * s, 1.700), (0.115 * c, 0.115 * s, 1.775), (0.165 * c, 0.165 * s, 1.795), (0.190 * c, 0.190 * s, 1.830)], 0.0100, w, 4, 8)
        ball(0.0145, (0.191 * c, 0.191 * s, 1.833), w, segs=8)
        bend([(0.075 * c, 0.075 * s, 1.545), (0.130 * c, 0.130 * s, 1.520), (0.160 * c, 0.160 * s, 1.555)], 0.0085, w, 4, 7)
    _coat((-0.165, -0.115, 1.555), -0.55, "MAT_RvTweedBrown", 1.02, 1, "MAT_RvSilkGold")
    _coat((0.155, 0.125, 1.545), pi - 0.75, "MAT_FnVelvetGreen", 0.92, 4)

    def scarf(u, v):
        t = v * 2 - 1
        x = 0.165 + 0.055 * (u - 0.5) + 0.012 * sin(v * 9)
        y = -0.095 - 0.030 * t
        z = 1.625 - 0.62 * abs(t) ** 1.12 * (1.0 if t > 0 else 0.72)
        return x + 0.022 * t, y - 0.012 * sin(u * 8 + v * 3), z + 0.010 * sin(u * 5)
    sheet(scarf, 6, 26, 0.008, "MAT_RvCanvasRed")
    fringe([scarf(i / 6, 1.0) for i in range(7)], 0.05, "MAT_RvCanvasRed", 0.010, 0.0028)
    with group((-0.012, 0.0, 1.822), (0.10, -0.16, 0.4)):
        blob(lambda a, v: ((0.148 - 0.004 * v) * cos(a), (0.125 - 0.004 * v) * sin(a), 0.018 * abs(cos(a)) ** 3 + 0.006 * v), 30, 1, "MAT_FnFeltGreen")
        blob(lambda a, v: ((0.094 - 0.016 * v ** 2 - 0.030 * max(0, v - 0.8) * 5) * cos(a) * (1 - 0.10 * v * max(0, -sin(a)) ** 2), (0.078 - 0.010 * v ** 2 - 0.026 * max(0, v - 0.8) * 5) * sin(a), 0.004 + 0.112 * v - 0.022 * max(0, v - 0.75) * 4 * abs(cos(a))), 28, 8, "MAT_FnFeltGreen")
        turn([(0.088, 0.008), (0.097, 0.008), (0.095, 0.034), (0.086, 0.034)], "MAT_RvVelvetBlack", (0, 0, 0), segs=26)


def _umbrella(loc, rot, mat, l=0.86, hook=True, seed=0):
    with group(loc, rot):
        cyl(0.004, 0.09, (0, 0, 0.045), "MAT_FnSteel", segs=8)
        blob(lambda a, v: ((0.007 + 0.031 * sin(pi * min(1, 0.05 + v * 0.80)) ** 0.8 * (1 + 0.30 * sin(a * 8 + v * 5 + seed))) * cos(a), (0.007 + 0.031 * sin(pi * min(1, 0.05 + v * 0.80)) ** 0.8 * (1 + 0.30 * sin(a * 8 + v * 5 + seed))) * sin(a), 0.085 + (l - 0.30) * v), 40, 9, mat, 50)
        ring(0.030, 0.0055, (0, 0, 0.42), mat, (0.15, 0, 0), 16, 5)
        cyl(0.0055, 0.20, (0, 0, l - 0.13), "MAT_FnSteel", segs=8)
        if hook:
            bend([(0, 0, l - 0.08), (0, 0, l + 0.01), (0.020, 0, l + 0.055), (0.055, 0, l + 0.050), (0.066, 0, l + 0.005), (0.064, 0, l - 0.015)], 0.0095, "MAT_FnTeak", 4, 9)
        else:
            turn([(0, 0), (0.009, 0), (0.012, 0.05), (0.017, 0.085), (0.010, 0.105), (0, 0.108)], BRASS, (0, 0, l - 0.05), segs=12)


def umbrella_stand():
    """Paraigüer de llautó repussat amb tres paraigües i un bastó."""
    def body(a, v):
        r = 0.112 + 0.016 * (2 * v - 1) ** 2 + 0.0035 * abs(sin(a * 9)) * (1 if 0.16 < v < 0.84 else 0)
        return r * cos(a), r * sin(a), 0.012 + 0.50 * v
    sheet(lambda u, v: body(tau * u, v), 72, 14, 0.004, BRASS, 45)
    turn([(0, 0.004), (0.120, 0.004), (0.134, 0.0), (0.137, 0.012), (0.130, 0.024), (0, 0.024)], BRASS, segs=36)
    for z, r in ((0.090, 0.124), (0.434, 0.124), (0.514, 0.130)):
        ring(r, 0.0065, (0, 0, z), BRASS, a=40, b=7)
    for s in (-1, 1):
        turn([(0, 0), (0.022, 0), (0.018, 0.008), (0.008, 0.012), (0, 0.013)], BRASS, (s * 0.118, 0, 0.40), (0, s * pi / 2, 0), 14)
        ring(0.026, 0.0042, (s * 0.132, 0, 0.374), BRASS, (0, pi / 2, 0), 20, 6)
    _umbrella((-0.030, 0.035, 0.026), (0.05, -0.085, 0.6), "MAT_RvVelvetBlack", 0.88, True, 1)
    _umbrella((0.035, -0.030, 0.026), (0.095, 0.075, 2.2), "MAT_RvCanvasRed", 0.80, True, 3)
    _umbrella((0.020, 0.045, 0.026), (-0.045, 0.11, 4.0), "MAT_FnVelvetGreen", 0.84, False, 5)
    with group((-0.045, -0.035, 0.026), (0.075, -0.045, 3.6)):
        bend([(0, 0, 0, 0.007), (0, 0, 0.45, 0.0095), (0, 0, 0.83, 0.011), (0.018, 0, 0.90, 0.012), (0.055, 0, 0.905, 0.012), (0.095, 0, 0.890, 0.008)], 0, OAK, 4, 10)
        cyl(0.009, 0.02, (0, 0, 0.010), "MAT_FnRubber", segs=10)


# --- Racons -------------------------------------------------------------------------

def sewing_machine():
    """Màquina de cosir de pedal: peus de fosa calats, roda, corretja i calaixets."""
    tz = 0.735
    top(oval(0.44, 0.215, 40, 10.0), tz - 0.026, tz, OAK, 0.007)
    for s in (-1, 1):
        x = s * 0.275
        for q in (-1, 1):
            bend([(x, q * 0.205, 0.012), (x, q * 0.175, 0.045), (x, q * 0.095, 0.155), (x, q * 0.050, 0.300), (x, q * 0.080, 0.470), (x, q * 0.155, 0.600), (x, q * 0.178, 0.705)], 0.0125, IRON, 5, 9)
            bend([(x, q * 0.050, 0.300), (x, q * 0.105, 0.340), (x, q * 0.120, 0.400), (x, q * 0.080, 0.415), (x, q * 0.075, 0.375)], 0.0070, IRON, 5, 7)
            bend([(x, q * 0.165, 0.610), (x, q * 0.070, 0.640), (x, q * 0.030, 0.560), (x, q * 0.055, 0.520), (x, q * 0.085, 0.545)], 0.0070, IRON, 5, 7)
            turn([(0, 0), (0.019, 0), (0.019, 0.010), (0.010, 0.018), (0, 0.018)], IRON, (x, q * 0.205, 0), segs=12)
        pipe([(x, -0.095, 0.155), (x, 0.095, 0.155)], 0.010, IRON, 0, 8, 1)
        pipe([(x, -0.052, 0.300), (x, 0.052, 0.300)], 0.009, IRON, 0, 8, 1)
        pan((0.028, 0.390, 0.012), (x, 0, 0.7035), IRON, 0.002)
        ring(0.036, 0.007, (x, 0, 0.440), IRON, (0, pi / 2, 0), 20, 6)
        # Calaixets penjats a banda i banda
        cx = s * 0.368
        for k in range(2):
            pan((0.132, 0.330, 0.112), (cx, 0.020, 0.634 - 0.122 * k), OAK, 0.004)
            pan((0.112, 0.016, 0.090), (cx, -0.150 - (0.0), 0.634 - 0.122 * k), "MAT_FnTeak", 0.006)
            ring(0.013, 0.0024, (cx, -0.166, 0.628 - 0.122 * k), BRASS, (pi / 2, 0, 0), 14, 5)
            ball(0.0048, (cx, -0.160, 0.641 - 0.122 * k), BRASS, segs=8)
    # Creu de rigidesa
    bend([(-0.275, 0.095, 0.155), (0, 0.105, 0.250), (0.275, 0.095, 0.155)], 0.010, IRON, 6, 8)
    bend([(-0.275, 0.075, 0.460), (0, 0.095, 0.270), (0.275, 0.075, 0.460)], 0.010, IRON, 6, 8)
    # Pedal calat i biela
    with group((0.02, -0.02, 0.118), (0.20, 0, 0)):
        loop([(a, b, 0) for a, b in oval(0.160, 0.105, 20, 6.0)], 0.0085, IRON, 1, 7)
        for k in range(9):
            pan((0.0085, 0.196, 0.010), (-0.128 + 0.032 * k, 0, 0), IRON, 0.002)
        for q in (-1, 1):
            pan((0.300, 0.010, 0.009), (0, q * 0.040, 0), IRON, 0.001)
    pipe([(-0.272, -0.02, 0.118), (0.272, -0.02, 0.118)], 0.008, IRON, 0, 8, 1)
    # Roda amb radis, i corretja fins al volant
    wx = 0.234
    ring(0.142, 0.011, (wx, 0.010, 0.320), IRON, (0, pi / 2, 0), 40, 7)
    turn([(0, -0.014), (0.022, -0.014), (0.022, 0.014), (0, 0.014)], IRON, (wx, 0.010, 0.320), (0, pi / 2, 0), 14)
    for k in range(6):
        a = tau * k / 6 + 0.2
        bend([(wx, 0.010 + 0.015 * cos(a), 0.320 + 0.015 * sin(a)), (wx, 0.010 + 0.080 * cos(a + 0.18), 0.320 + 0.080 * sin(a + 0.18)), (wx, 0.010 + 0.140 * cos(a), 0.320 + 0.140 * sin(a))], 0.0060, IRON, 4, 6)
    pipe([(wx - 0.012, 0.070, 0.360), (0.165, -0.060, 0.128)], 0.0050, "MAT_FnSteel", 0, 7, 1)
    with group((0.030, 0.030, tz), scale=0.80):
        _sewing_head()
    for q in (-1, 1):
        pipe([(wx - 0.018, 0.010 + q * 0.142, 0.320), (wx - 0.018, 0.030 + q * 0.062, tz + 0.216)], 0.0032, "MAT_FnLeather", 0, 6, 1)
    # Roba sota l'agulla, bobines i tisores
    sheet(lambda u, v: (-0.360 + 0.300 * u, -0.235 + 0.330 * v, tz + 0.012 + 0.018 * sin(u * 9 + v * 6) ** 2 * (1 - 0.6 * v) - (0.17 * ((0.20 - v) / 0.20) if v < 0.20 else 0)), 16, 14, 0.004, "MAT_FnCheck")
    for i, m in enumerate(("MAT_RvCanvasRed", "MAT_RvSilkGold", "MAT_RvCanvasBlue")):
        with group((0.340 + 0.028 * (i % 2), -0.150 + 0.050 * i, tz)):
            turn([(0, 0), (0.015, 0), (0.015, 0.004), (0.007, 0.006), (0.007, 0.034), (0.015, 0.036), (0.015, 0.040), (0, 0.040)], "MAT_FnPine", segs=12)
            turn([(0.006, 0.0055), (0.0125, 0.007), (0.0130, 0.020), (0.0125, 0.033), (0.006, 0.0345)], m, segs=12)


def folding_screen():
    """Biombo lacat de quatre fulles amb grues i cirerer sobre fons daurat."""
    lac, w, h = "MAT_FnLacquer", 0.46, 1.74
    a = 0.42
    x = -2 * w * cos(a)
    for i in range(4):
        s = 1 if i % 2 == 0 else -1
        with group((x + w * cos(a) / 2, 0, 0), (0, 0, s * a)):
            for q in (-1, 1):
                box((0.030, 0.026, h), (q * (w / 2 - 0.0165), 0, h / 2 + 0.012), lac, 0.005)
                turn([(0, 0), (0.012, 0), (0.014, 0.008), (0.012, 0.020), (0, 0.020)], BRASS, (q * (w / 2 - 0.0165), 0, 0), segs=12)
            for z, hh in ((0.130, 0.036), (1.722, 0.040), (0.335, 0.024)):
                box((w - 0.062, 0.022, hh), (0, 0, z), lac, 0.003)
            pan((w - 0.060, 0.010, 0.186), (0, 0, 0.236), "MAT_FnVelvetRed", 0.0)
            pan((w - 0.060, 0.010, 1.370), (0, 0, 1.025), "MAT_FnVelvetRed", 0.0)
            decal(w - 0.064, 1.356, (0, -0.0070, 1.025), "MAT_RvTex_sala_biombo", (0, 0, 0), (i / 4, 0, (i + 1) / 4, 1))
            for q in (-1, 1):
                pan((0.005, 0.004, 1.352), (q * (w / 2 - 0.037), -0.0085, 1.025), "MAT_RvGold", 0.001)
                pan((w - 0.074, 0.0042, 0.005), (0, -0.0085, 1.025 + q * 0.674), "MAT_RvGold", 0.001)
            # Calat del sòcol
            for k in range(5):
                bar((-0.150 + 0.075 * k - 0.03, -0.007, 0.160), (-0.150 + 0.075 * k + 0.03, -0.007, 0.312), 0.007, 0.004, "MAT_RvGold", 0.0)
        if i < 3:
            for z in (0.30, 0.95, 1.60):
                cyl(0.0065, 0.075, (x + w * cos(a), s * (w * sin(a) / 2 + 0.004), z), BRASS, segs=10)
        x += w * cos(a)


def bird_cage():
    """Gàbia de llautó de cúpula penjada d'un peu corbat, amb la porteta oberta."""
    turn([(0, 0), (0.155, 0), (0.160, 0.012), (0.130, 0.026), (0.050, 0.040), (0.018, 0.065), (0, 0.07)], IRON, segs=32)
    bend([(0, 0, 0.05), (0.0, 0.02, 0.30), (0.0, 0.13, 0.62), (0.0, 0.245, 0.92), (0.0, 0.265, 1.20), (0.0, 0.24, 1.52), (0.0, 0.12, 1.74), (0.0, 0.0, 1.735), (0.0, -0.012, 1.665), (0.0, 0.022, 1.655)], 0.0105, IRON, 6, 10)
    bend([(0, 0.004, 0.22), (0, -0.085, 0.30), (0, -0.080, 0.42), (0, -0.020, 0.41), (0, -0.030, 0.355)], 0.0065, IRON, 5, 7)
    with group((0, 0, 0.97)):
        R, H, n = 0.180, 0.36, 26
        turn([(0, 0), (R + 0.010, 0), (R + 0.014, 0.006), (R + 0.012, 0.040), (R + 0.004, 0.044), (R + 0.004, 0.010), (0, 0.010)], BRASS, segs=36)
        turn([(0, 0.0095), (R, 0.0095), (R, 0.013), (0, 0.015)], "MAT_FnPaperOld", segs=26)
        for k in range(n):
            a = tau * (k + 0.5) / n - pi / 2
            c, s = cos(a), sin(a)
            gate = k in (0, 1, n - 1, n - 2)
            pts = [(R, 0.035), (R, H * 0.5), (R, H), (R * 0.93, H + 0.085), (R * 0.68, H + 0.160), (R * 0.32, H + 0.205), (0.012, H + 0.222)]
            if gate:
                pts = [(R, 0.225)] + pts[2:]
                tube([(R * c, R * s, 0.035), (R * c, R * s, 0.085)], 0.0016, BRASS, 5)
            bend([(r * c, r * s, z) for r, z in pts], 0.0016, BRASS, 3, 5)
        for z, r in ((0.085, R), (0.225, R), (H, R), (H + 0.085, R * 0.93)):
            ring(r, 0.0028, (0, 0, z), BRASS, a=40, b=5)
        turn([(0, 0), (0.016, 0), (0.018, 0.008), (0.007, 0.018), (0.009, 0.030), (0, 0.036)], BRASS, (0, 0, H + 0.216), segs=14)
        ring(0.026, 0.0030, (0, 0, H + 0.276), BRASS, (pi / 2, 0, 0), 20, 6)
        ring(0.022, 0.0028, (0, 0.010, H + 0.318), IRON, (0, pi / 2, 0), 18, 6)
        tube([(0, 0.010, H + 0.338), (0, 0.016, H + 0.325 + 0.0)], 0.003, IRON, 5)
        # Porteta oberta
        with group((-0.075, -R * 0.915, 0.155), (0, 0, -1.9)):
            pipe([(0, 0, -0.066), (0.145, 0, -0.066), (0.145, 0, 0.066), (0, 0, 0.066), (0, 0, -0.066)], 0.0024, BRASS, 0.01, 6, 2)
            for k in range(5):
                tube([(0.024 * (k + 1), 0, -0.066), (0.024 * (k + 1), 0, 0.066)], 0.0015, BRASS, 5)
        # Barra, gronxador, abeurador i plomes
        pipe([(-R, 0.03, 0.170), (R, 0.03, 0.170)], 0.0055, "MAT_FnPine", 0, 8, 1)
        for s in (-1, 1):
            tube([(s * 0.045, 0, 0.285), (s * 0.030, 0, H + 0.205)], 0.0012, BRASS, 5)
        pipe([(-0.055, 0, 0.285), (0.055, 0, 0.285)], 0.005, "MAT_FnPine", 0, 8, 1)
        turn([(0, 0), (0.024, 0), (0.026, 0.030), (0.023, 0.030), (0.021, 0.005), (0, 0.005)], "MAT_FnPorcelain", (0.105, 0.075, 0.0145), segs=16)
        for k in range(4):
            aa = 1.3 * k
            sheet(lambda u, v: (-0.03 + 0.05 * k + (0.030 * v) * cos(aa) + 0.006 * (u - 0.5) * sin(pi * v) * -sin(aa), -0.07 + 0.03 * (k % 2) + (0.030 * v) * sin(aa) + 0.006 * (u - 0.5) * sin(pi * v) * cos(aa), 0.017 + 0.005 * v), 2, 5, 0.0008, "MAT_RvFlowerYellow")


def cradle():
    """Bressol-balancí amb barrots tornejats, capota de lli i vànova de ganxet."""
    w = OAK
    L_, W0 = 0.42, 0.215
    for s in (-1, 1):
        x = s * L_
        side(smooth2([(-0.34, 0.075), (-0.20, 0.018), (0, 0.0), (0.20, 0.018), (0.34, 0.075), (0.345, 0.105), (0.20, 0.062), (0, 0.050), (-0.20, 0.062), (-0.345, 0.105)], 3, True), 0.032, x, w, 0.006)
        hh = 0.62 if s < 0 else 0.56
        side([(-0.170, 0.150)] + smooth2([(-0.245, 0.500), (-0.230, 0.545), (-0.12, hh - 0.02), (0, hh + 0.02), (0.12, hh - 0.02), (0.230, 0.545), (0.245, 0.500)], 3) + [(0.170, 0.150)], 0.022, x, w, 0.005)
        for q in (-1, 1):
            bar((x, q * 0.165, 0.045), (x, q * 0.200, 0.300), 0.034, 0.040, w, 0.004)
        ring(0.034, 0.008, (x + s * 0.008, 0, 0.44), w, (0, pi / 2, 0), 20, 6)
    for q in (-1, 1):
        pipe([(-L_, q * 0.238, 0.500), (L_, q * 0.238, 0.500)], 0.015, w, 0, 10, 1)
        pipe([(-L_, q * 0.172, 0.205), (L_, q * 0.172, 0.205)], 0.013, w, 0, 10, 1)
        for k in range(9):
            x = -0.352 + 0.088 * k
            with group((x, q * 0.172, 0.205), (-q * 0.22, 0, 0)):
                turn([(0, 0), (0.0065, 0), (0.011, 0.055), (0.006, 0.105), (0.012, 0.150), (0.006, 0.195), (0.011, 0.245), (0.0065, 0.300), (0, 0.302)], w, segs=8)
    pan((2 * L_ - 0.02, 0.330, 0.014), (0, 0, 0.200), w, 0.002)
    pipe([(-L_, 0, 0.115), (L_, 0, 0.115)], 0.014, w, 0, 10, 1)
    pad(lambda u, v: (-0.395 + 0.79 * u, -0.180 + 0.36 * v, 0.262), 14, 9, 0.105, "MAT_FnTicking", 9, seed=2)
    pad(lambda u, v: (-0.375 + 0.21 * u, -0.140 + 0.28 * v, 0.345), 9, 9, 0.085, "MAT_FnLinen", 4, wrinkle=0.006, seed=5)

    def quilt(u, v):
        t = 2 * v - 1
        y = 0.268 * t if abs(t) < 0.88 else (0.236 + 0.028 * min(1, (abs(t) - 0.88) / 0.05)) * (1 if t > 0 else -1)
        lift = 0.330 + 0.050 * (1 - t * t) + 0.225 * max(0.0, (abs(t) - 0.55) / 0.33) ** 1.7 if abs(t) < 0.88 else 0.547 - (abs(t) - 0.88) * 0.9
        x = -0.115 + 0.500 * u
        return x, y, min(lift, 0.549) + 0.008 * sin(u * 10 + v * 6) * (1 - abs(t))
    granny(quilt, 6, 9, ("MAT_RvPlasticPink", "MAT_FnMustard", "MAT_RvCanvasBlue"), CROCHET)
    # Capota: arcs de vímet i tela plissada
    def hood(u, v):
        a = pi * u
        k = v ** 0.8
        x = -0.418 + 0.40 * k * (0.35 + 0.65 * sin(a)) + 0.03 * k
        r = 1.0 + 0.012 * sin(k * 5 * pi)
        return x, -0.246 * cos(a) * r, 0.505 + 0.365 * sin(a) ** 0.8 * r * (1 - 0.18 * (1 - k)) + 0.0
    sheet(hood, 28, 16, 0.005, "MAT_FnLinen")
    sheet(lambda u, v: Vector((-0.422, 0, 0.52)) * (1 - v) + Vector(hood(u, 0.0)) * v, 28, 3, 0.004, "MAT_FnLinen")
    for v in (0.0, 0.5, 1.0):
        tube([Vector(hood(i / 24, v)) + Vector((0.002, 0, 0.003)) for i in range(25)], 0.006, w if v < 1 else CROCHET, 7)
    fringe([hood(i / 24, 1.0) for i in range(25)], 0.045, CROCHET, 0.016, 0.003, 0.003)
    # Sonall penjat de la barana
    turn([(0, -0.02), (0.018, -0.012), (0.024, 0.004), (0.016, 0.022), (0.006, 0.028), (0.005, 0.090), (0, 0.092)], "MAT_RvPlasticRed", (0.250, -0.262, 0.445), (pi, 0.1, 0), 14)
    pipe([(0.250, -0.262, 0.360), (0.250, -0.262, 0.500), (0.250, -0.236, 0.519)], 0.002, CROCHET, 0.01, 5, 2)


CASA = ["casa", "sala", "saló"]
ASSETS = {
    "RV_FireplaceTile": (fireplace, "Xemeneia de rajola pintada amb repisa de biga, morillos i troncs cremats", "terra", CASA + ["masia", "mansió"]),
    "RV_StoveIronPot": (stove_iron, "Estufa de llenya de fosa amb tub, bullidor i galleda de carbó", "terra", CASA + ["masia", "taller", "estació"]),
    "RV_StoveButane": (stove_butane, "Estufa de butà amb plaques ceràmiques i bombona al darrere", "terra", CASA + ["pis", "bar", "gas"]),
    "RV_GrandfatherClock": (grandfather_clock, "Rellotge de peu de noguera amb pèndol i peses", "terra", CASA + ["mansió", "ajuntament", "rebedor"]),
    "RV_CoatStand": (coat_stand, "Penja-robes de peu amb dos abrics, bufanda i barret", "terra", ["casa", "rebedor", "despatx", "bar"]),
    "RV_UmbrellaStand": (umbrella_stand, "Paraigüer de llautó amb tres paraigües i un bastó", "terra", ["casa", "rebedor", "mansió"]),
    "RV_SewingMachineTreadle": (sewing_machine, "Màquina de cosir de pedal amb peus de fosa", "terra", ["casa", "sala", "sastreria", "dormitori"]),
    "RV_FoldingScreen": (folding_screen, "Biombo lacat de quatre fulles amb grues pintades", "terra", ["casa", "dormitori", "mansió", "teatre"]),
    "RV_BirdCageStand": (bird_cage, "Gàbia d'ocell de llautó amb peu i la porteta oberta", "terra", CASA + ["porxo", "mansió"]),
    "RV_CradleRocking": (cradle, "Bressol-balancí amb capota de lli i vànova de ganxet", "terra", ["casa", "dormitori"]),
}
