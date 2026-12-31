"""Projecció, so, càlcul i comandament (tercera part de l'oficina)."""
import random
from math import cos, pi, sin, tau

import mansion_builder_lib as L
from furn_lib import (add, ball, bar, box, caster, cyl, group, knob, merge, pipe, pull, ring, sheet, turn)
from furn_ward import crt
from mathutils import Vector
from pilot_car import loft
from res_oficina_lib import (INK, OLD, PAPER, coil, handset, page, pile, printed, prism, reel, rrect, screw, shell, text)

FAMILY = "institucional"
STEEL, CHROME, BLACK, IRON, BRASS = "MAT_FnSteel", "MAT_FnChrome", "MAT_FnBakelite", "MAT_FnIron", "MAT_FnBrass"
GREY, SHADOW, ALU, PLAST, RUBBER = "MAT_FnEnamelGrey", "MAT_FnShadow", "MAT_RvAluminium", "MAT_FnPlastic", "MAT_FnRubber"

# Materials gairebé iguals que s'unifiquen als armaris d'ordinador.
SAME = {"MAT_RvPlasticWhite": PAPER, STEEL: ALU, BLACK: "MAT_RvPlasticBlack", "MAT_FnBlack": "MAT_RvPlasticBlack", "MAT_RvPlasticGrey": GREY, "MAT_FnRed": "MAT_RvPlasticRed"}


def slide_projector():
    """Projector de diapositives de carro rodó, amb una diapositiva mig sortida."""
    shell([(0.27, 0.25, 0.010, 0.03), (0.285, 0.265, 0.018, 0.035), (0.285, 0.265, 0.070, 0.035), (0.270, 0.250, 0.084, 0.035)], "MAT_RvPlasticGrey", 40)
    box((0.262, 0.004, 0.030), (0, -0.1325, 0.040), "MAT_RvPlasticBlack", 0.001)
    for i in range(12):
        box((0.004, 0.008, 0.040), (-0.10 + 0.018 * i, 0.131, 0.045), SHADOW, 0.0)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(0.014, 0.012, (sx * 0.10, sy * 0.09, 0.006), RUBBER, segs=12)
    # Objectiu
    turn([(0, 0), (0.036, 0), (0.036, 0.045), (0.041, 0.047), (0.041, 0.075), (0.035, 0.078), (0.033, 0.070), (0, 0.062)], "MAT_RvPlasticBlack", (0.055, -0.128, 0.048), (pi / 2, 0, 0), 28)
    turn([(0, 0.0655), (0.020, 0.0650), (0.032, 0.0625)], "MAT_RvGlassSmoke", (0.055, -0.1295, 0.048), (pi / 2, 0, 0), 24)
    for k in range(20):
        a = tau * k / 20
        box((0.004, 0.022, 0.003), (0.055 + cos(a) * 0.0415, -0.189, 0.048 + sin(a) * 0.0415), "MAT_RvPlasticBlack", 0.0, (0, -a + pi / 2, 0))
    # Carro: corona de diapositives
    turn([(0.060, 0.080), (0.128, 0.080), (0.131, 0.088), (0.131, 0.116), (0.126, 0.118), (0.126, 0.094), (0.066, 0.094), (0.066, 0.128), (0.060, 0.130)], "MAT_RvPlasticBlack", segs=44, angle=40)
    for k in range(44):
        if k in (5, 6, 17, 30, 31, 32):
            continue
        a = tau * k / 44
        up = 0.030 if k == 33 else 0.0
        box((0.050, 0.0024, 0.050), (cos(a) * 0.0965, sin(a) * 0.0965, 0.120 + up), "MAT_RvPlasticWhite" if k % 5 else OLD, 0.0, (0, 0, a))
        if up:
            box((0.034, 0.0032, 0.024), (cos(a) * 0.0965, sin(a) * 0.0965, 0.152), "MAT_RvGlassSmoke", 0.0, (0, 0, a))
    turn([(0, 0.078), (0.052, 0.078), (0.054, 0.112), (0.040, 0.122), (0.020, 0.124), (0.018, 0.134), (0, 0.135)], "MAT_RvPlasticGrey", segs=30)
    ring(0.047, 0.0022, (0, 0, 0.1175), CHROME, a=30, b=5)
    for i, m in enumerate(("MAT_RvPlasticRed", "MAT_RvPlasticWhite", "MAT_RvPlasticWhite")):
        box((0.018, 0.010, 0.012), (-0.10 + 0.027 * i, -0.136, 0.040), m, 0.002)
    pipe([(-0.09, 0.130, 0.025), (-0.12, 0.19, 0.005), (-0.02, 0.24, 0.004), (0.10, 0.22, 0.004)], 0.0035, "MAT_RvPlasticBlack", 0.05, 6, 4)


def film_projector():
    """Projector de cinema de 16 mm amb dues bobines i la pel·lícula muntada."""
    m = "MAT_FnShellGreen"
    box((0.30, 0.42, 0.030), (0.03, 0, 0.029), "MAT_FnBlack", 0.006)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(0.016, 0.014, (0.03 + sx * 0.12, sy * 0.17, 0.007), RUBBER, segs=12)
    prism([(-0.13, 0.044), (0.17, 0.044), (0.17, 0.26), (0.13, 0.31), (-0.06, 0.31), (-0.13, 0.22)], -0.02, 0.150, m, "x", 0.012, segs=3)
    # Casa del llum, amb aletes
    for i in range(7):
        box((0.10, 0.135, 0.005), (0.075, 0.095, 0.318 + 0.011 * i), "MAT_FnBlack", 0.001)
    cyl(0.042, 0.080, (0.075, 0.095, 0.352), m, segs=24)
    turn([(0, 0), (0.055, 0), (0.055, 0.008), (0.035, 0.020), (0, 0.022)], m, (0.075, 0.095, 0.395), segs=26)
    # Objectiu i porta de pel·lícula
    box((0.060, 0.070, 0.090), (-0.048, -0.100, 0.200), STEEL, 0.006)
    turn([(0, 0), (0.024, 0), (0.024, 0.030), (0.029, 0.032), (0.029, 0.075), (0.026, 0.080), (0.023, 0.072), (0, 0.068)], BRASS, (-0.048, -0.133, 0.200), (pi / 2, 0, 0), 26)
    turn([(0, 0.0705), (0.014, 0.0700), (0.022, 0.0680)], "MAT_RvGlassSmoke", (-0.048, -0.135, 0.200), (pi / 2, 0, 0), 20)
    # Braços i bobines al pla x = -0.055
    xr = -0.055
    top, low = (-0.17, 0.560), (0.255, 0.470)
    for (y, z), (y0, z0) in ((top, (-0.055, 0.285)), (low, (0.13, 0.24))):
        bar((-0.026, y0, z0), (-0.026, y, z), 0.012, 0.030, STEEL, 0.004)
        cyl(0.018, 0.016, (-0.026, y0, z0), STEEL, (0, pi / 2, 0), 16, 0.003)
        cyl(0.0055, 0.070, (xr + 0.004, y, z), CHROME, (0, pi / 2, 0), 10)
        cyl(0.011, 0.010, (xr - 0.024, y, z), BRASS, (0, pi / 2, 0), 12, 0.002)
    for (y, z), r, f in ((top, 0.148, 0.82), (low, 0.148, 0.48)):
        with group((xr, y, z), (0, pi / 2, 0)):
            reel(r, 0.0, ALU, "MAT_FnBookTan" if f > 1 else "MAT_RvPlasticBlack", f, 0.018, 5)
    # Rodets dentats i pel·lícula
    rol = [(-0.085, 0.290), (-0.085, 0.120), (0.055, 0.105)]
    for y, z in rol:
        cyl(0.018, 0.022, (xr, y, z), CHROME, (0, pi / 2, 0), 18, 0.002)
        cyl(0.007, 0.050, (xr + 0.018, y, z), STEEL, (0, pi / 2, 0), 10)
    film = [(-0.170 + 0.118, 0.548), (-0.064, 0.300), (-0.064, 0.285), (-0.105, 0.262), (-0.098, 0.150), (-0.104, 0.120), (-0.085, 0.100), (0.055, 0.085), (0.075, 0.108), (0.200, 0.427)]

    def strip(u, v):
        t = v * (len(film) - 1)
        k = min(int(t), len(film) - 2)
        a, b = Vector(film[k]), Vector(film[k + 1])
        p = a.lerp(b, t - k)
        return Vector((xr + (u - 0.5) * 0.015, p.x, p.y))
    sheet(strip, 1, 27, 0.0008, "MAT_RvPlasticBlack", 80)
    for i, (y, z) in enumerate(((0.02, 0.24), (0.07, 0.20), (0.02, 0.16))):
        turn([(0, 0), (0.014, 0), (0.012, 0.014), (0, 0.015)], BLACK, (-0.019, y, z), (0, -pi / 2, 0), 16)
    prism(rrect(0.10, 0.030, 0.006, 0.045, 0.262), -0.024, -0.018, BRASS, "x")
    pipe([(0.06, -0.05, 0.300), (0.06, -0.05, 0.360), (0.06, 0.025, 0.360), (0.06, 0.025, 0.300)], 0.008, "MAT_FnLeather", 0.03, 10)
    pipe([(0.10, 0.165, 0.08), (0.12, 0.24, 0.005), (0.20, 0.30, 0.004)], 0.004, RUBBER, 0.05, 6)


def screen():
    """Pantalla de projecció amb trípode, un xic plegada per baix."""
    for k in range(3):
        a = tau * k / 3 + pi / 2
        pipe([(0, 0.04, 0.55), (cos(a) * 0.42, 0.04 + sin(a) * 0.42, 0.015)], 0.0095, ALU, segs=8)
        turn([(0, 0), (0.014, 0), (0.013, 0.03), (0, 0.03)], RUBBER, (cos(a) * 0.42, 0.04 + sin(a) * 0.42, 0.0), segs=10)
        bar((0, 0.04, 0.30), (cos(a) * 0.20, 0.04 + sin(a) * 0.20, 0.295), 0.012, 0.004, STEEL, 0.001)
    cyl(0.026, 0.05, (0, 0.04, 0.55), BLACK, segs=16, bevel=0.004)
    cyl(0.022, 0.03, (0, 0.04, 0.30), BLACK, segs=14)
    cyl(0.013, 2.02, (0, 0.04, 1.25), ALU, segs=12)
    # Tub on s'enrotlla
    with group((0, 0, 0.72)):
        o = loft([[(x, y, z) for y, z in rrect(0.062, 0.070, 0.020)] for x in (-0.80, 0.80)], "Caixa", GREY)
        L._shade(o, 40)
        add(o)
        for s in (-1, 1):
            prism([(y * 1.10, z * 1.10) for y, z in rrect(0.062, 0.070, 0.020)], s * 0.808 - 0.010, s * 0.808 + 0.010, "MAT_RvPlasticBlack", "x", 0.003)
        box((0.05, 0.035, 0.06), (0, 0.040, 0), STEEL, 0.005)
    sheet(lambda u, v: Vector(((u - 0.5) * 1.52, -0.012 - 0.012 * sin(pi * v) + 0.004 * sin(u * 9) * (1 - v), 0.742 + 1.44 * v)), 16, 12, 0.0016, "MAT_RvPlasticWhite", 70)
    for s in (-1, 1):
        sheet(lambda u, v, s=s: Vector((s * 0.738 + (u - 0.5) * 0.044, -0.0150 - 0.012 * sin(pi * v) + 0.004 * sin((0.5 + s * 0.485) * 9) * (1 - v), 0.744 + 1.436 * v)), 1, 12, 0.0014, "MAT_RvPlasticBlack", 70)
    box((1.55, 0.020, 0.030), (0, -0.010, 2.192), ALU, 0.004)
    pipe([(-0.04, -0.006, 2.205), (-0.02, 0.03, 2.245), (0.02, 0.03, 2.245), (0.04, -0.006, 2.205)], 0.004, STEEL, 0.02, 7)
    cyl(0.017, 0.03, (0, 0.04, 2.255), BLACK, segs=12, bevel=0.003)


def tape_recorder():
    """Gravadora de cinta oberta en maleta, amb micròfon."""
    c = "MAT_FnVinylTan"
    box((0.42, 0.34, 0.135), (0, 0, 0.074), c, 0.012, segs=3)
    for z in (0.028, 0.120):
        for sx in (-1, 1):
            for sy in (-1, 1):
                ball(0.012, (sx * 0.203, sy * 0.163, z), BRASS, (1, 1, 0.8), 8)
    prism(rrect(0.40, 0.32, 0.012), 0.139, 0.1455, STEEL, "z", 0.0015)
    for x, f in ((-0.095, 0.86), (0.095, 0.50)):
        with group((x, 0.055, 0.162)):
            reel(0.088, 0.0, "MAT_RvPlasticGrey", "MAT_FnBookTan", f, 0.012, 3)
            cyl(0.008, 0.030, (0, 0, -0.002), CHROME, segs=12)
            for k in range(3):
                box((0.018, 0.004, 0.007), (cos(tau * k / 3) * 0.008, sin(tau * k / 3) * 0.008, 0.010), CHROME, 0.001, (0, 0, tau * k / 3))
    box((0.17, 0.052, 0.036), (0, -0.075, 0.163), PLAST, 0.008, segs=3)
    pipe([(-0.168, 0.02, 0.162), (-0.115, -0.060, 0.162), (-0.088, -0.074, 0.162)], 0.0022, "MAT_FnBookTan", 0.02, 5)
    pipe([(0.088, -0.074, 0.162), (0.115, -0.060, 0.162), (0.137, 0.04, 0.162)], 0.0022, "MAT_FnBookTan", 0.02, 5)
    for i in range(5):
        box((0.028, 0.036, 0.016), (-0.070 + 0.032 * i, -0.130, 0.1515 - 0.003 * (i == 2)), "MAT_FnRed" if i == 4 else BLACK, 0.003)
    for s in (-1, 1):
        cyl(0.021, 0.016, (s * 0.150, -0.122, 0.153), BLACK, segs=20, bevel=0.003)
        box((0.003, 0.016, 0.002), (s * 0.150, -0.112, 0.1618), PAPER, 0.0)
    cyl(0.024, 0.006, (-0.150, -0.066, 0.148), PAPER, segs=20)
    # Frontal: altaveu
    box((0.30, 0.006, 0.075), (-0.02, -0.1715, 0.072), "MAT_FnFeltGreen", 0.002)
    for i in range(5):
        box((0.30, 0.004, 0.0035), (-0.02, -0.1760, 0.046 + 0.013 * i), BRASS, 0.001)
    # Tapa oberta
    with group((0, 0.170, 0.142), (-0.30, 0, 0)):
        box((0.42, 0.055, 0.335), (0, 0.028, 0.172), c, 0.012, segs=3)
        box((0.385, 0.004, 0.300), (0, 0.0005, 0.172), "MAT_FnFeltGreen", 0.001)
        for s in (-1, 1):
            box((0.05, 0.010, 0.030), (s * 0.13, 0.004, 0.0), BRASS, 0.002)
    # Micròfon de taula
    with group((0.32, -0.12, 0), (0, 0, 0.35)):
        turn([(0, 0), (0.048, 0), (0.050, 0.008), (0.030, 0.018), (0.008, 0.026), (0.007, 0.080), (0, 0.080)], BLACK, segs=24)
        with group((0, 0, 0.105), (0.25, 0, 0)):
            prism([(x, y) for x, y in rrect(0.046, 0.030, 0.012)], -0.030, 0.034, CHROME, "z", 0.006, 40, 2)
            for i in range(6):
                box((0.040, 0.0315, 0.0032), (0, 0, -0.018 + 0.0085 * i), SHADOW, 0.0)
    pipe([(0.33, -0.075, 0.012), (0.36, 0.02, 0.004), (0.30, 0.07, 0.004), (0.213, 0.06, 0.05)], 0.0032, RUBBER, 0.05, 6, 4)


def _cabinet(w, d, h, side=PLAST, body=GREY):
    box((w - 0.03, d - 0.03, 0.09), (0, 0, 0.046), "MAT_RvPlasticBlack", 0.003)
    for s in (-1, 1):
        box((0.022, d, h - 0.09), (s * (w / 2 - 0.011), 0, 0.09 + (h - 0.09) / 2), side, 0.006)
    box((w - 0.046, d - 0.02, 0.030), (0, 0.004, h - 0.016), side, 0.004)
    box((w - 0.046, 0.016, h - 0.13), (0, d / 2 - 0.012, 0.09 + (h - 0.13) / 2), body, 0.002)
    for i in range(9):
        box((w * 0.62, 0.004, 0.012), (0, d / 2 - 0.0035, h * 0.72 + 0.026 * i), SHADOW, 0.001)
    box((w - 0.046, d - 0.06, 0.020), (0, 0, 0.105), body, 0.0)


def mainframe_tape():
    """Armari de cintes d'ordinador dels 70: dues bobines, columnes de buit i pilots."""
    w, d, h = 0.72, 0.70, 1.82
    f = -d / 2
    _cabinet(w, d, h)
    box((w - 0.046, 0.030, 0.80), (0, f + 0.050, 1.33), "MAT_FnBlack", 0.003)
    for x, z, fl in ((-0.165, 1.47, 0.86), (0.165, 1.47, 0.55)):
        with group((x, f + 0.012, z), (pi / 2, 0, 0)):
            reel(0.152, 0.0, ALU if x < 0 else "MAT_RvPlasticBlue", "MAT_FnBookTan", fl, 0.018, 3)
            cyl(0.034, 0.034, (0, 0, 0.002), CHROME, segs=22, bevel=0.004)
            cyl(0.050, 0.030, (0, 0, -0.020), "MAT_RvPlasticBlack", segs=18)
    for x, z in ((-0.225, 1.245), (0.225, 1.245), (-0.075, 1.20), (0.075, 1.20)):
        cyl(0.017, 0.040, (x, f + 0.018, z), CHROME, (pi / 2, 0, 0), 16, 0.002)
    box((0.115, 0.050, 0.085), (0, f + 0.022, 1.150), STEEL, 0.008, segs=3)
    pipe([(-0.315, f + 0.014, 1.44), (-0.243, f + 0.014, 1.240), (-0.075, f + 0.014, 1.180), (0.075, f + 0.014, 1.180), (0.243, f + 0.014, 1.240), (0.262, f + 0.014, 1.47)], 0.0030, "MAT_FnBookTan", 0.02, 5, 3)
    # Porta de vidre amb marc
    for s in (-1, 1):
        box((0.022, 0.018, 0.80), (s * (w / 2 - 0.036), f - 0.020, 1.33), ALU, 0.003)
    for z in (0.941, 1.719):
        box((w - 0.096, 0.018, 0.022), (0, f - 0.020, z), ALU, 0.003)
    box((w - 0.092, 0.003, 0.76), (0, f - 0.020, 1.33), "MAT_RvGlassPane", 0.0)
    pull(w / 2 - 0.036, f - 0.028, 1.33, 0.10, CHROME, True, 0.022)
    # Tauler de pilots
    box((w - 0.046, 0.020, 0.130), (0, f + 0.012, 0.855), ALU, 0.003)
    text("UNIDAD DE CINTA 04", 0.020, (-0.16, f + 0.0010, 0.895), INK)
    mats = ("MAT_FnPilotRed", "MAT_FnPilotAmber", "MAT_RvPlasticWhite", "MAT_RvPlasticGreen", "MAT_FnPilotAmber", "MAT_RvPlasticRed")
    for i in range(12):
        box((0.030, 0.012, 0.022), (-0.275 + 0.036 * i, f + 0.000, 0.845), mats[(i * 5) % 6], 0.002)
    for i in range(3):
        cyl(0.013, 0.018, (0.20 + 0.042 * i, f - 0.002, 0.850), BLACK, (pi / 2, 0, 0), 14, 0.003)
    # Columnes de buit darrere de reixeta i sòcol
    box((w - 0.046, 0.020, 0.655), (0, f + 0.020, 0.455), GREY, 0.003)
    for s in (-1, 1):
        box((0.150, 0.012, 0.52), (s * 0.165, f + 0.006, 0.46), "MAT_FnBlack", 0.003)
        box((0.120, 0.004, 0.48), (s * 0.165, f - 0.0015, 0.46), "MAT_RvGlassSmoke", 0.0)
        pipe([(s * 0.165 - 0.045, f - 0.005, 0.69), (s * 0.165 - 0.045, f - 0.005, 0.36 + 0.06 * s), (s * 0.165 + 0.045, f - 0.005, 0.36 + 0.06 * s), (s * 0.165 + 0.045, f - 0.005, 0.69)], 0.0024, "MAT_FnBookTan", 0.044, 5, 4)
    merge(SAME)


def mainframe_cpu():
    """Unitat central: panells de llumetes, interruptors i mòduls; una porta oberta amb cables."""
    w, d, h = 1.10, 0.70, 1.82
    f = -d / 2
    rng = random.Random(9)
    _cabinet(w, d, h, "MAT_RvPaintSky", GREY)
    box((0.020, d - 0.06, h - 0.14), (0.05, 0.0, 0.11 + (h - 0.14) / 2), GREY, 0.0)
    # Esquerra: panell de control
    with group((-0.245, 0, 0)):
        box((0.555, 0.024, 0.62), (0, f + 0.016, 1.46), "MAT_FnBlack", 0.003)
        for r in range(6):
            z = 1.70 - 0.052 * r
            box((0.500, 0.003, 0.0022), (0, f + 0.0030, z - 0.024), PAPER, 0.0)
            for c in range(18):
                x = -0.238 + 0.028 * c
                k = rng.random()
                cyl(0.0062, 0.010, (x, f + 0.0015, z), "MAT_FnPilotAmber" if k < 0.22 else "MAT_FnPilotRed" if k < 0.30 else "MAT_FnGlassAmber", (pi / 2, 0, 0), 8)
        for r in range(2):
            z = 1.335 - 0.065 * r
            for c in range(16):
                x = -0.234 + 0.0312 * c
                box((0.017, 0.016, 0.034), (x, f - 0.001, z), ("MAT_RvPlasticWhite", "MAT_RvPlasticBlue", "MAT_RvPlasticRed")[(c // 4) % 2 if (c + r) % 13 else 2], 0.003, (0.22 if rng.random() < 0.6 else -0.22, 0, 0), 1)
        for i in range(3):
            turn([(0, 0), (0.024, 0), (0.022, 0.012), (0.014, 0.014), (0.012, 0.026), (0, 0.027)], BLACK, (-0.17 + 0.085 * i, f + 0.005, 1.195), (pi / 2, 0, 0), 20)
        turn([(0, 0), (0.024, 0), (0.027, 0.010), (0.024, 0.022), (0, 0.024)], "MAT_RvPlasticRed", (0.17, f + 0.005, 1.195), (pi / 2, 0, 0), 20)
        box((0.555, 0.20, 0.030), (0, f - 0.060, 1.105), PLAST, 0.006)
        page(-0.10, f - 0.075, 1.1202, 0.2, 3, 0.19, 0.17, lines=2)
        for i in range(2):
            box((0.555, 0.020, 0.455), (0, f + 0.016, 0.860 - 0.465 * i), GREY, 0.005)
            for k in range(12):
                box((0.42, 0.004, 0.009), (0, f + 0.0055, 0.72 - 0.465 * i + 0.020 * k), SHADOW, 0.0)
            box((0.09, 0.008, 0.022), (0.20, f + 0.0035, 1.045 - 0.465 * i), CHROME, 0.003)
    # Dreta: bastidor amb plaques i cablatge
    with group((0.295, 0, 0)):
        box((0.468, 0.012, 1.62), (0, 0.06, 0.94), "MAT_FnBlack", 0.0)
        for r in range(5):
            z = 0.30 + 0.31 * r
            for zz in (z - 0.115, z + 0.115):
                box((0.462, 0.30, 0.012), (0, -0.090, zz), ALU, 0.002)
            for c in range(17):
                if rng.random() < 0.10:
                    continue
                box((0.0035, 0.26, 0.205), (-0.205 + 0.0256 * c, -0.085, z), "MAT_RvPlasticGreen", 0.0)
                box((0.014, 0.010, 0.030), (-0.205 + 0.0256 * c, -0.219, z + 0.080), ("MAT_RvPlasticWhite", "MAT_RvPlasticRed", "MAT_RvPlasticYellow")[(c + r) % 3], 0.0)
        for i in range(9):
            x0, x1 = rng.uniform(-0.19, 0.19), rng.uniform(-0.19, 0.19)
            z0, z1 = 0.30 + 0.31 * rng.randrange(5), 0.30 + 0.31 * rng.randrange(5)
            if abs(z0 - z1) < 0.1:
                z1 = z0 + (0.31 if z0 < 1.3 else -0.31)
            pipe([(x0, -0.21, z0), (x0, -0.27, z0 - 0.03), ((x0 + x1) / 2 + 0.04, -0.29, (z0 + z1) / 2 - 0.08), (x1, -0.26, z1 - 0.03), (x1, -0.21, z1)], 0.0042, ("MAT_RvPlasticRed", "MAT_RvPlasticBlue", "MAT_RvPlasticYellow")[i % 3], 0.10, 6, 5)
    with group((w / 2 + 0.002, f - 0.002, 0.10), (0, 0, 1.92)):
        # Porta batent, frontissa a la dreta
        with group((-0.243, 0.0, 0.84)):
            box((0.480, 0.026, 1.66), (0, 0, 0), "MAT_RvPaintSky", 0.006)
            for k in range(20):
                box((0.34, 0.004, 0.010), (0, -0.0135, -0.20 + 0.022 * k), SHADOW, 0.0)
                box((0.34, 0.004, 0.010), (0, 0.0135, -0.20 + 0.022 * k), SHADOW, 0.0)
            box((0.022, 0.012, 0.10), (-0.205, -0.0165, 0.06), CHROME, 0.003)
    merge(SAME)


def terminal():
    """Terminal d'ordinador amb pantalla verda encesa i teclat integrat."""
    prof = [(-0.29, 0.010), (0.24, 0.010), (0.24, 0.12), (0.18, 0.34), (0.10, 0.385), (-0.045, 0.385), (-0.068, 0.365), (-0.105, 0.100), (-0.118, 0.082), (-0.280, 0.045)]
    prism(prof, -0.225, 0.225, PLAST, "x", 0.016, 40, 3)
    box((0.40, 0.46, 0.012), (0, -0.02, 0.006), "MAT_RvPlasticBlack", 0.002)
    # Bisell i pantalla: el pla frontal va de (-0.068, .365) a (-0.105, .100)
    tilt = -0.1387
    with group((0, -0.0880, 0.2340), (tilt, 0, 0)):
        o = loft([[(x, y, z) for x, z in rrect(a, b, r, 0, 0, 5)] for a, b, y, r in ((0.375, 0.225, 0.006, 0.02), (0.375, 0.225, -0.008, 0.02), (0.355, 0.205, -0.010, 0.02), (0.300, 0.190, 0.0015, 0.03), (0.300, 0.190, 0.006, 0.03))], "Bisell", "MAT_RvPlasticBlack")
        L._shade(o, 35)
        add(o)
        printed(0.262, 0.182, (-0.0, -0.0035, 0), "MAT_RvTexGlow_terminal_verde")
    slope = 0.187
    with group((0, -0.196, 0.0645), (slope, 0, 0)):
        prism(rrect(0.395, 0.160, 0.010), -0.004, 0.0025, "MAT_RvPlasticBlack", "z")
        for r in range(4):
            for c in range(13):
                box((0.0205, 0.0205, 0.012), (-0.168 + 0.0235 * c + 0.006 * (r % 2), 0.054 - 0.0245 * r, 0.0085), GREY if c in (0, 12) else "MAT_RvPlasticWhite", 0.003, segs=1)
            for c in range(3):
                box((0.0205, 0.0205, 0.012), (0.140 + 0.0235 * c - 0.004, 0.054 - 0.0245 * r, 0.0085), "MAT_FnRed" if (r, c) == (3, 2) else GREY, 0.003, segs=1)
        box((0.17, 0.018, 0.011), (-0.03, -0.047, 0.008), "MAT_RvPlasticWhite", 0.003)
    for i in range(9):
        box((0.30, 0.004, 0.007), (0, 0.2395 - 0.003 * i * 0.0, 0.030 + 0.010 * i), SHADOW, 0.0)
    pipe([(0.10, 0.236, 0.05), (0.11, 0.31, 0.005), (0.20, 0.35, 0.005)], 0.005, "MAT_RvPlasticBlack", 0.05, 7)


def command_console():
    """Consola de comandament en angle: tres cossos amb pantalles, palanques i telèfon."""
    rng = random.Random(21)
    prof = [(-0.36, 0.0), (0.36, 0.0), (0.36, 1.12), (0.20, 1.16), (0.10, 1.13), (-0.02, 0.86), (-0.40, 0.755), (-0.40, 0.700), (-0.24, 0.660), (-0.24, 0.10), (-0.36, 0.08)]
    face = -(pi / 2 - 1.1526)

    def unit(w, kind):
        prism(prof, -w / 2, w / 2, "MAT_RvPaintOlive", "x", 0.008, 35, 2)
        box((w - 0.05, 0.014, 0.50), (0, -0.2435, 0.38), GREY, 0.004)
        for s in (-1, 1):
            for z in (0.16, 0.60):
                screw(s * (w / 2 - 0.05), -0.2508, z, 0.007)
        for k in range(7):
            box((w * 0.55, 0.004, 0.010), (0, -0.2510, 0.22 + 0.022 * k), SHADOW, 0.0)
        with group((0, -0.21, 0.8075), (0.2697, 0, 0)):
            box((w - 0.05, 0.335, 0.008), (0, 0.0, 0.0005), "MAT_FnBlack", 0.002)
            if kind == 0:
                for r in range(3):
                    for c in range(int((w - 0.36) / 0.040)):
                        box((0.026, 0.026, 0.014), (-w / 2 + 0.075 + 0.040 * c, 0.100 - 0.045 * r, 0.009), rng.choice(("MAT_RvPlasticWhite", "MAT_RvPlasticWhite", "MAT_FnPilotAmber", "MAT_RvPlasticGreen", "MAT_RvPlasticRed")), 0.003, segs=1)
                for i in range(6):
                    x = -w / 2 + 0.085 + 0.055 * i
                    box((0.010, 0.10, 0.003), (x, -0.085, 0.0052), SHADOW, 0.0)
                    y = -0.085 + rng.uniform(-0.035, 0.035)
                    box((0.022, 0.016, 0.022), (x, y, 0.015), "MAT_RvPlasticGrey", 0.004)
                for i, x in enumerate((w / 2 - 0.20, w / 2 - 0.12)):
                    box((0.045, 0.16, 0.008), (x, 0.02, 0.0075), STEEL, 0.002)
                    pipe([(x, 0.02, 0.005), (x, 0.045 - 0.10 * i, 0.105)], 0.0065, CHROME, segs=9)
                    ball(0.018, (x, 0.047 - 0.105 * i, 0.112), ("MAT_RvPlasticRed", "MAT_RvPlasticBlack")[i], segs=12)
            else:
                for i in range(4):
                    x = -w / 2 + 0.09 + (w - 0.18) * i / 3
                    turn([(0, 0), (0.024, 0), (0.021, 0.014), (0, 0.016)], "MAT_RvPlasticBlack", (x, 0.09, 0.004), segs=18)
                    box((0.0035, 0.016, 0.002), (x, 0.100, 0.0205), PAPER, 0.0, (0, 0, 0))
                for c in range(int((w - 0.10) / 0.045)):
                    x = -w / 2 + 0.07 + 0.045 * c
                    cyl(0.007, 0.006, (x, 0.030, 0.0055), STEEL, segs=8)
                    bar((x, 0.030, 0.006), (x, 0.030 + (0.012 if rng.random() < 0.6 else -0.012), 0.030), 0.006, 0.006, CHROME, 0.002)
                    cyl(0.006, 0.006, (x, -0.005, 0.0060), rng.choice(("MAT_FnPilotRed", "MAT_FnPilotAmber", "MAT_FnGlassAmber")), segs=8)
        with group((0, 0.0400, 0.9950), (face, 0, 0)):
            box((w - 0.05, 0.008, 0.250), (0, 0.0005, 0.0), "MAT_FnBlack", 0.002)
            if kind == 0:
                for s in (-1, 1):
                    o = loft([[(s * 0.215 + x, y, z) for x, z in rrect(a, b, r, 0, 0, 5)] for a, b, y, r in ((0.275, 0.215, 0.002, 0.02), (0.275, 0.215, -0.020, 0.02), (0.260, 0.200, -0.022, 0.02), (0.232, 0.176, -0.012, 0.03), (0.232, 0.176, 0.0, 0.03))], "Bisell", GREY)
                    L._shade(o, 35)
                    add(o)
                    printed(0.205, 0.155, (s * 0.215, -0.0165, 0), "MAT_RvTexGlow_terminal_verde") if s < 0 else box((0.215, 0.004, 0.162), (s * 0.215, -0.0145, 0), "MAT_FnScreen", 0.0)
                for i in range(5):
                    cyl(0.010, 0.012, (0, -0.008, 0.085 - 0.042 * i), ("MAT_FnPilotRed", "MAT_FnPilotAmber", "MAT_FnGlassAmber")[i % 3], (pi / 2, 0, 0), 12)
            else:
                for i in range(2):
                    x = (i - 0.5) * 0.20
                    turn([(0, 0), (0.074, 0), (0.078, 0.010), (0.070, 0.018), (0.066, 0.008), (0, 0.007)], CHROME, (x, -0.003, 0.025), (pi / 2, 0, 0), 28)
                    cyl(0.065, 0.002, (x, -0.0110, 0.025), PAPER, (pi / 2, 0, 0), 26)
                    for k in range(11):
                        a = pi * (1.2 - 1.4 * k / 10)
                        box((0.0022, 0.001, 0.011), (x + cos(a) * 0.054, -0.0126, 0.025 + sin(a) * 0.054), INK if k < 8 else "MAT_FnRed", 0.0, (0, -a + pi / 2, 0))
                    with group((x, -0.0140, 0.025), (0, -0.9 + 1.3 * i, 0)):
                        box((0.0028, 0.001, 0.056), (0, 0, 0.018), "MAT_FnRed", 0.0)
                    cyl(0.006, 0.006, (x, -0.0140, 0.025), BLACK, (pi / 2, 0, 0), 10)
                for i in range(8):
                    box((0.026, 0.010, 0.020), (-0.135 + 0.038 * i, -0.0065, -0.088), rng.choice(("MAT_FnPilotRed", "MAT_FnPilotAmber", "MAT_RvPlasticWhite", "MAT_RvPlasticGreen")), 0.002)
    unit(0.94, 0)
    for s in (-1, 1):
        with group((s * 0.475, -0.36, 0), (0, 0, -s * 0.50)):
            with group((s * 0.262, 0.36, 0)):
                unit(0.50, 1)
        # Falca que tanca l'angle pel darrere
        for pts, top in ((((0.468, -0.02), (0.468, 0.355), (0.845, 0.268), (0.69, -0.005)), 1.125), (((0.468, -0.235), (0.468, 0.0), (0.70, 0.0), (0.575, -0.235)), 0.800)):
            prism([(s * x, y) for x, y in pts], 0.004, top, "MAT_RvPaintOlive", "z")
    with group((0.0, 0.27, 1.150), (0, 0, 0)):
        for x in (-0.055, 0.055):
            box((0.030, 0.050, 0.020), (x, 0, 0.004), BLACK, 0.004)
        with group((0, 0, 0.012)):
            handset(BLACK)
    merge(SAME)


def card_punch():
    """Perforadora de targetes: taula amb teclat, tremuja i pila de targetes."""
    m = GREY
    prism(rrect(1.05, 0.66, 0.03), 0.690, 0.722, PLAST, "z", 0.005)
    for s in (-1, 1):
        prism([(-0.27, 0), (-0.23, 0), (-0.19, 0.69), (-0.27, 0.69)], s * 0.47 - 0.018, s * 0.47 + 0.018, STEEL, "x", 0.004)
        prism([(0.26, 0), (0.30, 0), (0.30, 0.69), (0.22, 0.69)], s * 0.47 - 0.018, s * 0.47 + 0.018, STEEL, "x", 0.004)
        box((0.030, 0.50, 0.030), (s * 0.47, 0.01, 0.13), STEEL, 0.004)
    box((0.90, 0.020, 0.38), (0, 0.27, 0.50), m, 0.004)
    box((0.42, 0.40, 0.30), (0.24, 0.05, 0.54), m, 0.008)
    # Cos superior: llit de targetes amb finestra
    prism([(-0.02, 0.720), (0.31, 0.720), (0.31, 1.06), (0.12, 1.06), (0.00, 0.90)], -0.50, 0.50, m, "x", 0.012, segs=3)
    with group((0, 0.0585, 0.9785), (-(pi / 2 - 0.927), 0, 0)):
        box((0.92, 0.006, 0.150), (0, -0.002, 0), "MAT_FnBlack", 0.002)
        for x in (-0.31, -0.10, 0.11):
            box((0.187, 0.002, 0.082), (x, -0.0062, 0.010), OLD, 0.0)
            for i in range(16):
                box((0.0030, 0.0012, 0.007), (x - 0.080 + 0.0105 * i, -0.0076, 0.010 + 0.007 * ((i * 7) % 9 - 4)), INK, 0.0)
        for z in (-0.045, 0.062):
            box((0.90, 0.010, 0.010), (0, -0.0080, z), CHROME, 0.002)
        cyl(0.030, 0.026, (0.36, -0.014, 0.0), CHROME, (pi / 2, 0, 0), 22, 0.004)
        for i in range(4):
            box((0.018, 0.010, 0.012), (0.28 + 0.045 * i, -0.008, -0.060), ("MAT_RvPlasticRed", "MAT_RvPlasticWhite")[i > 0], 0.002)
    # Tremuges: entrada dreta, sortida esquerra
    for s, n in ((1, 40), (-1, 22)):
        with group((s * 0.36, 0.215, 1.058), (0.14, 0, 0)):
            box((0.215, 0.012, 0.13), (0, 0.075, 0.062), STEEL, 0.003)
            box((0.215, 0.150, 0.006), (0, 0.0, 0.001), STEEL, 0.002)
            for q in (-1, 1):
                box((0.006, 0.150, 0.045), (q * 0.105, 0, 0.022), STEEL, 0.002)
            t = 0.0030 * n
            box((0.187, t, 0.082), (0, 0.066 - t / 2, 0.046), OLD, 0.0)
            box((0.187, 0.0014, 0.083), (0, 0.0645 - t, 0.047), PAPER, 0.0, (0.05, 0, 0))
    # Teclat inclinat amb el seu cable
    with group((-0.12, -0.185, 0.722)):
        prism([(-0.105, 0.0), (0.105, 0.0), (0.105, 0.062), (0.090, 0.070), (-0.095, 0.030), (-0.105, 0.020)], -0.19, 0.19, m, "x", 0.007, segs=2)
        with group((0, 0.0, 0.0505), (0.2130, 0, 0)):
            box((0.345, 0.160, 0.004), (0, 0, 0.0008), "MAT_FnBlack", 0.001)
            for r in range(4):
                for c in range(12):
                    box((0.0215, 0.0215, 0.012), (-0.142 + 0.0252 * c + 0.007 * (r % 2 - 0.5), 0.052 - 0.0262 * r, 0.0080), ("MAT_RvPlasticWhite", m)[c in (0, 11)], 0.003, segs=1)
            box((0.18, 0.018, 0.011), (0, -0.054, 0.0075), "MAT_RvPlasticWhite", 0.003)
        pipe([(0.16, 0.10, 0.03), (0.17, 0.15, 0.008), (0.18, 0.172, 0.03)], 0.006, RUBBER, 0.03, 8)
    for x, y, a, n in ((0.26, -0.20, 0.15, 16), (0.42, -0.14, -0.3, 6)):
        for i in range(n // 2):
            box((0.187, 0.082, 0.0055), (x + 0.0015 * (i % 3), y, 0.7252 + 0.0058 * i), OLD if i % 2 else PAPER, 0.0, (0, 0, a + 0.02 * (i % 3)))


ASSETS = {
    "RV_SlideProjector": (slide_projector, "Projector de diapositives de carro rodó", "sobretaula", ["escola", "oficina", "museu"]),
    "RV_FilmProjector16": (film_projector, "Projector de cinema de 16 mm amb bobines", "sobretaula", ["cinema", "escola", "teatre", "búnker"]),
    "RV_ProjectionScreen": (screen, "Pantalla de projecció amb trípode", "terra", ["escola", "oficina", "cinema"]),
    "RV_TapeRecorder": (tape_recorder, "Gravadora de cinta en maleta amb micròfon", "sobretaula", ["oficina", "comissaria", "ràdio", "búnker"]),
    "RV_MainframeTape": (mainframe_tape, "Armari de cintes d'ordinador dels 70", "terra", ["búnker", "oficina", "laboratori"]),
    "RV_MainframeCPU": (mainframe_cpu, "Unitat central d'ordinador amb una porta oberta i cables", "terra", ["búnker", "oficina", "laboratori"]),
    "RV_TerminalGreen": (terminal, "Terminal d'ordinador amb pantalla verda encesa", "sobretaula", ["búnker", "oficina", "laboratori"]),
    "RV_CommandConsole": (command_console, "Consola de comandament en angle amb pantalles i palanques", "terra", ["búnker", "central", "vaixell"]),
    "RV_CardPunch": (card_punch, "Perforadora de targetes amb teclat i tremuges", "terra", ["búnker", "oficina", "ajuntament"]),
}
