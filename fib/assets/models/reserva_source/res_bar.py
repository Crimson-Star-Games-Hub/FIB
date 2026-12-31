"""Bar: barra, contrabarra, vitrines, bótes i màquines de la barra."""
import random
from math import cos, pi, sin, tau

from furn_lib import ball, bar, box, cushion, cyl, group, knob, pipe, pull, ring, sheet
from furn_stalls import fruit
from mathutils import Vector
from res_comerc_lib import (AMBER, B, BAK, C, CLEAR, ENAM, GREEN, I, INK, MAHO, OAK, PAPER, PORC, RUB, S, SHADOW, W, Z, coffee, ex, offset, oval, panels,
                            rrect, skin, spirit, spirits, sweep, text, turn, tumbler)

FAMILY = "comerc"


# --- Barra modular --------------------------------------------------------------

def _counter(path, brackets):
    """Tram de barra: sòcol, plafons, sobre de zinc amb cantell rodó i barra reposapeus."""
    sweep([(-0.19, 0), (0.155, 0), (0.155, 0.083), (-0.19, 0.083)], path, SHADOW)
    sweep([(0.150, 0.085), (0.212, 0.085), (0.212, 0.150), (0.200, 0.172), (0.150, 0.172)], path, "MAT_RvEbony")
    sweep([(0.150, 0.968), (0.200, 0.968), (0.206, 0.985), (0.232, 1.012), (0.236, 1.040), (0.150, 1.040)], path, W)
    for a, b in zip(path, path[1:]):
        o = offset(path, 0.20)
        p, q = Vector(o[path.index(a)]), Vector(o[path.index(b)])
        d = q - p
        with group(((p.x + q.x) / 2, (p.y + q.y) / 2, 0), (0, 0, Vector((1, 0)).angle_signed(d) * -1)):
            panels(-d.length / 2 + 0.001, d.length / 2 - 0.001, 0.0, 0.160, 0.975, max(1, round(d.length / 0.5)), W)
    # Lleixes de treball i envans per dins
    for z in (0.12, 0.56):
        sweep([(-0.235, z), (0.1475, z), (0.1475, z + 0.022), (-0.235, z + 0.022)], path, OAK)
    for (x, y), a in brackets:
        with group((x, y, 0), (0, 0, a)):
            box((0.028, 0.385, 0.925), (0, 0.035, 0.575), OAK, 0.002)
            pipe([(0, -0.195, 0.23), (0, -0.330, 0.23)], 0.011, B, 0, 10, 1)
            cyl(0.026, 0.008, (0, -0.203, 0.23), B, (pi / 2, 0, 0), 16, 0.002)
            ring(0.0245, 0.0055, (0, -0.330, 0.23), B, (0, pi / 2, 0), 16, 6)
    # Sobre
    sweep([(-0.275, 1.036), (0.250, 1.036), (0.250, 1.056), (-0.275, 1.056)], path, W)
    sweep([(-0.290, 1.057), (-0.290, 1.094), (-0.262, 1.094), (-0.252, 1.080), (0.262, 1.080), (0.278, 1.088), (0.294, 1.086), (0.306, 1.072), (0.306, 1.048), (0.296, 1.036), (0.284, 1.036), (0.284, 1.057)], path, Z, 50)
    pipe([(x, y, 0.23) for x, y in offset(path, 0.330)], 0.0195, B, 0.12, 14, 6)


def bar_straight():
    _counter([(-1.0, 0), (1.0, 0)], [((-0.75, 0), 0), ((0.25, 0), 0)])
    for x in (-0.62, -0.53, -0.44, 0.02):
        tumbler(x, 0.03 + 0.05 * (x > 0), 0.582)
    spirits(0.32, 0.95, 0.04, 0.582, 4)


def bar_corner():
    """Cantonada en L: els clients queden a -Y i a +X."""
    p = [(-0.80, -0.20), (0.40, -0.20), (0.40, 1.00)]
    _counter(p, [((-0.55, -0.20), 0), ((0.40, 0.75), pi / 2)])


def bar_taps():
    """Tram amb columna de tres aixetes, safata d'escórrer, gots i un drap."""
    _counter([(-1.0, 0), (1.0, 0)], [((-0.75, 0), 0), ((0.75, 0), 0)])
    z = 1.080
    with group((0.05, 0.0, z)):
        for s in (-1, 1):
            turn([(0, -0.004), (0.045, -0.004), (0.046, 0.010), (0.027, 0.022), (0.025, 0.250), (0.031, 0.260), (0.031, 0.272), (0, 0.272)], C, (s * 0.19, 0.03, 0), segs=20)
        prof = rrect(0.10, 0.115, 0.045, 4)
        xs = [(-0.33, 0.55), (-0.325, 0.82), (-0.31, 1.0), (0.31, 1.0), (0.325, 0.82), (0.33, 0.55)]
        skin([[(x, 0.03 + a * k, 0.320 + b * k) for a, b in prof] for x, k in xs], C)
        for x, m in ((-0.21, "MAT_FnRed"), (0.0, "MAT_FnBookGreen"), (0.21, "MAT_FnMustardPlastic")):
            cyl(0.017, 0.045, (x, -0.040, 0.315), B, (pi / 2, 0, 0), 14)
            pipe([(x, -0.055, 0.315), (x, -0.100, 0.312), (x, -0.112, 0.215)], 0.0095, B, 0.035, 10, 4)
            turn([(0, 0), (0.006, 0), (0.006, 0.03), (0.013, 0.05), (0.017, 0.125), (0.012, 0.150), (0, 0.153)], m, (x, -0.062, 0.328), (0.22, 0, 0), 14)
            cyl(0.027, 0.006, (x, -0.0285, 0.350), PORC, (pi / 2, 0, 0), 18, 0.001)
        ex([(-0.20, -0.003), (-0.055, -0.003), (-0.055, 0.016), (-0.062, 0.016), (-0.066, 0.004), (-0.190, 0.004), (-0.194, 0.016), (-0.20, 0.016)], -0.36, 0.36, S)
        for i in range(34):
            box((0.007, 0.128, 0.004), (-0.345 + 0.0209 * i, -0.128, 0.0125), S, 0.0)
    for i in range(5):
        tumbler(0.55 + 0.085 * (i % 3), 0.05 - 0.085 * (i // 3), z, 0.036, 0.13, upside=i % 2 == 0)
    sheet(lambda u, v: (-0.74 + 0.20 * u + 0.02 * sin(v * 5), -0.312 - 0.006 * sin(u * 9) + max(0, v - 0.45) * 0.42, z - 0.17 + (0.38 * v if v < 0.45 else 0.171 + 0.0035 * sin(u * 14 + v * 20) + 0.004)), 12, 12, 0.003, "MAT_FnCheck")
    spirit(-0.42, 0.08, z, 0, AMBER)


# --- Contrabarra ------------------------------------------------------------------

def back_bar():
    """Contrabarra art déco: armari baix, sobre de marbre, mirall, lleixes i cornisa esglaonada."""
    w = 2.60
    box((w - 0.10, 0.44, 0.10), (0, 0.02, 0.05), SHADOW, 0.0)
    box((w - 0.02, 0.44, 0.80), (0, 0.025, 0.50), MAHO, 0.004)
    n = 4
    cw = (w - 0.06) / n
    for i in range(n):
        x = -w / 2 + 0.03 + cw * (i + 0.5)
        op = 0.55 if i == 2 else 0.0
        if op:
            box((cw - 0.05, 0.006, 0.60), (x, -0.1965, 0.44), SHADOW, 0.0)
        with group((x - cw / 2 + 0.012, -0.200, 0), (0, 0, -op)):
            panels(0, cw - 0.024, -0.026, 0.125, 0.70, 1, MAHO, "MAT_FnBurl", 0.06, 0.06)
            knob(cw - 0.055, -0.026, 0.45, 0.012, B)
            for z in (0.20, 0.62):
                cyl(0.006, 0.05, (0.0, -0.022, z), B, segs=8)
        box((cw - 0.024, 0.024, 0.15), (x, -0.210, 0.79), MAHO, 0.005)
        pull(x, -0.222, 0.79, 0.12, B)
    sweep([(-0.236, 0.898), (0.262, 0.898), (0.270, 0.906), (0.270, 0.930), (0.262, 0.938), (-0.236, 0.938)], [(-w / 2 - 0.02, 0), (w / 2 + 0.02, 0)], "MAT_FnMarble")
    # Cos alt: laterals, pilastres estriades, mirall
    box((w - 0.06, 0.02, 1.32), (0, 0.222, 1.595), MAHO, 0.0)
    for s in (-1, 1):
        box((0.045, 0.27, 1.32), (s * (w / 2 - 0.045), 0.098, 1.595), MAHO, 0.004)
        x = s * 0.62
        for k in range(5):
            cyl(0.0125, 1.24, (x - 0.044 + 0.022 * k, 0.190, 1.590), MAHO, segs=8)
        box((0.135, 0.075, 0.07), (x, 0.18, 0.972), "MAT_FnBurl", 0.006)
        box((0.135, 0.075, 0.06), (x, 0.18, 2.222), "MAT_FnBurl", 0.006)
        for z in (1.33, 1.70, 2.02):
            box((0.565, 0.225, 0.020), (s * 0.957, 0.100, z), MAHO, 0.005)
            pipe([(s * 0.68, -0.008, z + 0.034), (s * 1.23, -0.008, z + 0.034)], 0.004, B, 0, 6, 1)
            for q in (0.70, 0.955, 1.21):
                cyl(0.004, 0.036, (s * q, -0.008, z + 0.018), B, segs=6)
        box((0.52, 0.006, 1.24), (s * 0.957, 0.2070, 1.59), "MAT_FnMirror", 0.0)
    skin([[(x, y, z) for x, z in [(-0.53, 0.955), (0.53, 0.955), (0.53, 1.98), (0.46, 1.98), (0.46, 2.06), (0.36, 2.06), (0.36, 2.14), (-0.36, 2.14), (-0.36, 2.06), (-0.46, 2.06), (-0.46, 1.98), (-0.53, 1.98)]] for y in (0.216, 0.205)], "MAT_FnMirror", 30)
    for a, b in (((-0.53, 0.955), (-0.53, 1.98)), ((-0.53, 1.98), (-0.46, 1.98)), ((-0.46, 1.98), (-0.46, 2.06)), ((-0.46, 2.06), (-0.36, 2.06)), ((-0.36, 2.06), (-0.36, 2.14)), ((-0.36, 2.14), (0, 2.14))):
        for s in (-1, 1):
            bar((s * a[0], 0.200, a[1]), (s * b[0], 0.200, b[1]), 0.018, 0.018, B, 0.003)
    # Cornisa i frontó en tres graons
    sweep([(-0.236, 2.252), (0.055, 2.252), (0.055, 2.275), (0.085, 2.300), (0.085, 2.345), (-0.236, 2.345)], [(-w / 2 - 0.02, 0), (w / 2 + 0.02, 0)], MAHO)
    for k, (a, h) in enumerate(((0.80, 0.05), (0.56, 0.045), (0.32, 0.045))):
        box((a * 2, 0.16 - 0.02 * k, h), (0, 0.10, 2.340 + 0.045 * k + h / 2), MAHO, 0.006)
    text("BAR", 0.10, (0, 0.028, 2.40), B, deep=0.006)
    for s in (-1, 1):
        for k, z in enumerate((0.938, 1.340, 1.710, 2.030)):
            spirits(s * 0.957 - 0.27, s * 0.957 + 0.27, 0.10, z, 11 + k * 7 + s, 0.30, h=0.27 if k < 3 else 0.185)
    for i in range(7):
        tumbler(-0.36 + 0.085 * i, 0.06 + 0.03 * (i % 2), 0.938, 0.033, 0.095, upside=i > 3)
    coffee(0.40, -0.10, 0.938, 0.6)


# --- Cafè ---------------------------------------------------------------------------

def espresso():
    """Cafetera de palanca de dos grups: cos cromat, manòmetres, vapor i tasses a sobre."""
    for sx in (-1, 1):
        for y in (-0.20, 0.20):
            turn([(0, 0), (0.024, 0), (0.026, 0.012), (0.016, 0.022), (0.016, 0.05), (0, 0.05)], BAK, (sx * 0.30, y, 0), segs=14)
    box((0.80, 0.52, 0.075), (0, 0, 0.082), "MAT_FnRed", 0.018, segs=3)
    ex([(-0.262, 0.108), (0.0, 0.108), (0.0, 0.132), (-0.250, 0.132), (-0.262, 0.126)], -0.37, 0.37, S)
    for i in range(30):
        box((0.008, 0.215, 0.004), (-0.348 + 0.024 * i, -0.130, 0.1335), C, 0.0)
    box((0.74, 0.23, 0.30), (0, 0.130, 0.26), "MAT_FnRed", 0.02, segs=3)
    for x in (-0.27, -0.09, 0.09, 0.27):
        box((0.012, 0.010, 0.22), (x, 0.012, 0.25), C, 0.003)
    # Caldera horitzontal amb testeres abombades
    prof = [(a - 0.02, b) for a, b in rrect(0.34, 0.24, 0.11, 6)]
    xs = [(-0.435, 0.35), (-0.428, 0.62), (-0.408, 0.86), (-0.380, 0.99), (-0.372, 1.0), (0.372, 1.0), (0.380, 0.99), (0.408, 0.86), (0.428, 0.62), (0.435, 0.35)]
    skin([[(x, 0.02 + a * k, 0.505 + b * k) for a, b in prof] for x, k in xs], C, 60)
    for x in (-0.33, 0.33):
        skin([[(x + d, 0.02 + a * 1.025, 0.505 + b * 1.03) for a, b in prof] for d in (-0.012, 0.012)], B, 60)
    text("EXPRÉS", 0.062, (0, -0.1725, 0.535), "MAT_FnRed", deep=0.004)
    # Grups amb palanca
    for x, up in ((-0.17, 0.0), (0.17, 1.0)):
        cyl(0.045, 0.10, (x, -0.165, 0.42), C, (pi / 2, 0, 0), 20, 0.004)
        turn([(0, 0.300), (0.044, 0.300), (0.047, 0.306), (0.047, 0.345), (0.038, 0.352), (0.036, 0.440), (0.040, 0.446), (0.040, 0.470), (0.026, 0.486), (0.024, 0.600), (0.017, 0.610), (0, 0.612)], C, (x, -0.235, 0), segs=22)
        a = -0.35 if up else -1.15
        with group((x, -0.235, 0.595), (-a, 0, 0)):
            pipe([(0, 0, -0.005), (0, 0, 0.20)], 0.0085, C, 0, 10, 1)
            turn([(0, 0.18), (0.012, 0.18), (0.017, 0.22), (0.015, 0.29), (0.008, 0.306), (0, 0.307)], BAK, segs=14)
        if not up:
            turn([(0, 0.262), (0.026, 0.262), (0.036, 0.275), (0.038, 0.302), (0, 0.302)], C, (x, -0.235, 0), segs=20)
            for s in (-1, 1):
                pipe([(x, -0.235, 0.266), (x + s * 0.020, -0.235, 0.255), (x + s * 0.022, -0.235, 0.236)], 0.0055, C, 0.01, 8, 2)
            turn([(0, 0), (0.008, 0), (0.010, 0.05), (0.015, 0.08), (0.013, 0.17), (0, 0.176)], BAK, (x, -0.265, 0.286), (pi / 2 - 0.12, 0, 0), 14)
            coffee(x, -0.17, 0.1355, 0.4, False)
    # Vapor, aixeta d'aigua i manòmetre
    for s in (-1, 1):
        cyl(0.017, 0.05, (s * 0.365, -0.155, 0.47), C, (pi / 2, 0, 0), 14)
        turn([(0, 0), (0.020, 0), (0.022, 0.01), (0.018, 0.022), (0, 0.024)], BAK, (s * 0.365, -0.180, 0.47), (pi / 2, 0, 0), 12)
        pipe([(s * 0.365, -0.165, 0.46), (s * 0.375, -0.20, 0.42), (s * 0.385, -0.215, 0.20)], 0.0055, C, 0.05, 8, 4)
    cyl(0.043, 0.030, (0, -0.160, 0.425), C, (pi / 2, 0, 0), 24, 0.004)
    cyl(0.036, 0.004, (0, -0.1745, 0.425), PAPER, (pi / 2, 0, 0), 24)
    for i in range(9):
        a = -2.2 + 4.4 * i / 8
        box((0.002, 0.001, 0.008), (0.029 * sin(a), -0.1770, 0.425 + 0.029 * cos(a)), INK, 0.0, (0, a, 0))
    box((0.0026, 0.001, 0.034), (-0.008, -0.1778, 0.430), "MAT_FnRed", 0.0, (0, -0.8, 0))
    # Baraneta i tasses
    pipe([(-0.34, -0.095, 0.655), (0.34, -0.095, 0.655), (0.34, 0.125, 0.655), (-0.34, 0.125, 0.655), (-0.34, -0.095, 0.655)], 0.0055, B, 0.03, 8, 4)
    for x in (-0.30, 0, 0.30):
        for y in (-0.095, 0.125):
            cyl(0.0045, 0.060, (x, y, 0.627), B, segs=8)
    for i in range(12):
        if i != 7:
            coffee(-0.27 + 0.092 * (i % 6) + 0.02 * (i // 6), -0.035 + 0.090 * (i // 6), 0.6245, i * 1.7, False)


def coffee_grinder():
    """Molinet de bar: base, motor, dosificador amb palanca i tremuja amb gra."""
    skin([oval(0.090, 0.150, 0.0, 28, 3.2, 0, -0.01), oval(0.095, 0.155, 0.010, 28, 3.2, 0, -0.01), oval(0.093, 0.152, 0.034, 28, 3.2, 0, -0.01), oval(0.070, 0.085, 0.052, 28, 2.6, 0, 0.055), oval(0.064, 0.068, 0.110, 28, 2.3, 0, 0.062),
          oval(0.072, 0.074, 0.200, 28, 2.1, 0, 0.060), oval(0.076, 0.078, 0.300, 28, 2, 0, 0.058), oval(0.066, 0.068, 0.330, 28, 2, 0, 0.058)], "MAT_RvPaintCream")
    turn([(0.064, 0.320), (0.074, 0.322), (0.076, 0.330), (0.076, 0.348), (0.068, 0.356), (0, 0.356)], C, (0, 0.058, 0), segs=28)
    for k in range(10):
        a = tau * k / 10
        box((0.006, 0.006, 0.018), (0.0755 * cos(a), 0.058 + 0.0755 * sin(a), 0.339), C, 0.001, (0, 0, a))
    # Dosificador
    turn([(0, 0.170), (0.046, 0.170), (0.052, 0.178), (0.052, 0.200), (0.050, 0.204)], C, (0, -0.075, 0), segs=24)
    turn([(0.049, 0.203), (0.050, 0.290), (0.047, 0.290), (0.046, 0.203)], CLEAR, (0, -0.075, 0), segs=24)
    turn([(0, 0.225), (0.040, 0.218), (0.046, 0.204), (0, 0.204)], "MAT_FnStain", (0, -0.075, 0), segs=18)
    turn([(0, 0.288), (0.052, 0.288), (0.053, 0.296), (0.030, 0.310), (0.010, 0.314), (0.010, 0.322), (0, 0.324)], C, (0, -0.075, 0), segs=24)
    box((0.05, 0.07, 0.05), (0, -0.015, 0.275), C, 0.012, segs=3)
    pipe([(0.050, -0.080, 0.186), (0.085, -0.105, 0.186), (0.092, -0.150, 0.186)], 0.0055, C, 0.03, 8, 4)
    ball(0.013, (0.092, -0.156, 0.186), BAK, segs=12)
    for s in (-1, 1):
        pipe([(s * 0.010, -0.040, 0.135), (s * 0.034, -0.075, 0.135), (s * 0.030, -0.140, 0.135)], 0.0045, C, 0.02, 8, 3)
    box((0.045, 0.045, 0.012), (0, -0.018, 0.135), C, 0.003)
    # Tremuja
    turn([(0.036, 0.350), (0.040, 0.372), (0.096, 0.470), (0.100, 0.560), (0.097, 0.560), (0.093, 0.472), (0.036, 0.374)], CLEAR, (0, 0.058, 0), segs=28)
    turn([(0, 0.362), (0.034, 0.362), (0.036, 0.374), (0.078, 0.448), (0.05, 0.456), (0, 0.465)], "MAT_FnStain", (0, 0.058, 0), segs=20)
    rng = random.Random(3)
    for i in range(34):
        a, q = i * 2.4, 0.070 * (i / 34) ** 0.5
        ball(0.0065, (q * cos(a), 0.058 + q * sin(a), 0.463 - q * 0.17), "MAT_FnStain", (1.3, 0.85, 0.7), 6).rotation_euler = (rng.random(), rng.random(), rng.random() * 3)
    turn([(0, 0.556), (0.103, 0.556), (0.105, 0.566), (0.060, 0.584), (0.018, 0.588), (0.014, 0.600), (0.018, 0.612), (0, 0.615)], BAK, (0, 0.058, 0), segs=28)
    cyl(0.010, 0.008, (0.076, 0.055, 0.15), "MAT_FnRed", (0, pi / 2, 0), 10).location.x = 0.068


# --- Vitrina de tapes i neveres -------------------------------------------------------

def _dish(x, y, z, kind, rng):
    skin([oval(0.075, 0.105, z, 20), oval(0.105, 0.140, z + 0.026, 20), oval(0.110, 0.145, z + 0.028, 20), oval(0.108, 0.143, z + 0.032, 20), oval(0.072, 0.102, z + 0.007, 20)], PORC if kind != "olives" else "MAT_FnTerracotta")


def tapas_case():
    """Vitrina de tapes de sobre la barra: vidre corbat, safates i platets amb menjar."""
    w, rng = 1.20, random.Random(8)
    for sx in (-1, 1):
        for y in (-0.14, 0.14):
            cyl(0.016, 0.022, (sx * 0.52, y, 0.011), RUB, segs=12)
    box((w, 0.40, 0.085), (0, 0, 0.0625), S, 0.012, segs=3)
    box((w - 0.04, 0.006, 0.040), (0, -0.2015, 0.0625), "MAT_FnRed", 0.002)
    text("TAPAS   VARIADAS", 0.030, (0, -0.2052, 0.0625), B, deep=0.001)
    arc = [(-0.186, 0.103)] + [(-0.075 - 0.111 * cos(a), 0.245 + 0.125 * sin(a)) for a in [pi / 2 * i / 7 for i in range(8)]] + [(0.13, 0.372)]
    ex(arc + [(y * 0.985 + 0.002, z - 0.005) for y, z in reversed(arc)], -w / 2 + 0.022, w / 2 - 0.022, CLEAR, 60)
    for s in (-1, 1):
        pipe([(s * (w / 2 - 0.012), y, z) for y, z in arc] + [(s * (w / 2 - 0.012), 0.180, 0.372), (s * (w / 2 - 0.012), 0.180, 0.100)], 0.0085, C, 0.01, 8, 1)
        side = [(y, z) for y, z in arc] + [(0.172, 0.368), (0.172, 0.104)]
        ex(side, s * (w / 2 - 0.013) - 0.002, s * (w / 2 - 0.013) + 0.002, CLEAR)
    for z in (0.110, 0.240, 0.372):
        pipe([(-w / 2 + 0.01, 0.180, z), (w / 2 - 0.01, 0.180, z)], 0.0075, C, 0, 8, 1)
    box((w - 0.05, 0.17, 0.006), (0, 0.090, 0.2400), CLEAR, 0.0)
    # Portella corredissa mig oberta
    for x, y in ((-0.29, 0.176), (-0.10, 0.187)):
        box((0.58, 0.004, 0.245), (x, y, 0.240), CLEAR, 0.0)
    # Platets
    kinds = ["bread", "olives", "fish", "cheese", "sausage"]
    for i, kind in enumerate(kinds):
        x, y, z = -0.46 + 0.23 * i, -0.030, 0.1045
        with group((x, y, z), (0, 0, rng.uniform(-0.12, 0.12))):
            _dish(0, 0, 0, kind, rng)
            if kind == "bread":
                for k in range(5):
                    with group((0, -0.075 + 0.036 * k, 0.040), (0.5, 0, 0)):
                        skin([oval(0.052, 0.032, 0, 14, 2.4), oval(0.055, 0.035, 0.006, 14, 2.4), oval(0.052, 0.032, 0.013, 14, 2.4)], "MAT_RvBread")
            elif kind == "olives":
                for k in range(44):
                    a, q = k * 2.4, 0.080 * (k / 44) ** 0.5
                    ball(0.0105, (q * cos(a), q * 1.3 * sin(a), 0.033 - q * 0.10 + 0.006 * (k % 2)), "MAT_RvLeafOlive", (1, 1.25, 1), 7)
            elif kind == "fish":
                for k in range(5):
                    skin([[(-0.052 + 0.026 * k + r * cos(tau * j / 8) * 0.6, yy, 0.020 + abs(k - 2) * 0.002 + r * sin(tau * j / 8)) for j in range(8)] for yy, r in ((-0.085, 0.003), (-0.07, 0.009), (-0.03, 0.013), (0.03, 0.009), (0.070, 0.004), (0.078, 0.004), (0.095, 0.011))], "MAT_FnFishDry", 60)
            elif kind == "cheese":
                for k in range(6):
                    a = 0.5 * k
                    with group((0.012 * cos(a), -0.055 + 0.022 * k, 0.020 + 0.004 * k), (0.20, 0, -0.9 + 0.05 * k)):
                        skin([[(0, 0, h), (0.085, -0.024, h), (0.090, 0.0, h), (0.085, 0.024, h)] for h in (0, 0.014)], "MAT_RvCheese", 30)
            else:
                for k in range(9):
                    cyl(0.021, 0.007, (0.03 * ((k % 3) - 1), -0.055 + 0.050 * (k // 3), 0.026 + 0.0035 * (k % 3)), "MAT_RvMeat", (0.25, 0.10 * (k % 3), 0), 14, 0.001)
    for x, m in ((-0.40, "MAT_RvBread"), (0.02, "MAT_RvBread"), (0.38, "MAT_RvCheese")):
        turn([(0, 0), (0.075, 0), (0.095, 0.010), (0.092, 0.013), (0.074, 0.006), (0, 0.006)], PORC, (x, 0.085, 0.2435), segs=24)
        a0, a1 = 0.6, 5.2 if x < 0 else 6.1 if x > 0.2 else 3.8
        pts = [(0.0, 0.0)] + [(0.068 * cos(a0 + (a1 - a0) * k / 16), 0.068 * sin(a0 + (a1 - a0) * k / 16)) for k in range(17)]
        skin([[(x + a, 0.085 + b, zz) for a, b in pts] for zz in (0.250, 0.284)], m, 40)


def drinks_chest():
    """Nevera de begudes de bagul, dels anys cinquanta: tapa oberta, ampolles i obridor."""
    w = 1.06
    for sx in (-1, 1):
        for y in (-0.22, 0.22):
            turn([(0, 0), (0.022, 0), (0.022, 0.01), (0.030, 0.07), (0, 0.07)], S, (sx * 0.42, y, 0), segs=14)
    rows = [(0.06, 0.955), (0.075, 0.985), (0.11, 1.0), (0.70, 1.0)]
    skin([[(a * k, b * k, z) for a, b in rrect(w, 0.62, 0.075, 5)] for z, k in rows], "MAT_FnRed", 50)
    for z, m, h in ((0.725, C, 0.052), (0.145, C, 0.016), (0.60, "MAT_RvPaintCream", 0.012)):
        skin([[(a, b, zz) for a, b in rrect(w + 0.012, 0.632, 0.081, 5)] for zz in (z - h / 2, z + h / 2)], m, 50)
    text("BEBIDAS FRÍAS", 0.105, (0, -0.3105, 0.40), "MAT_RvPaintCream", deep=0.003)
    # Boca: cubeta de zenc, amb la meitat esquerra oberta
    box((w - 0.10, 0.50, 0.010), (0, 0, 0.7500), Z, 0.0)
    for y in (-0.2475, 0.2475):
        box((w - 0.09, 0.028, 0.072), (0, y, 0.775), C, 0.006)
    for x in (-w / 2 + 0.057, 0.0, w / 2 - 0.057):
        box((0.028, 0.47, 0.070), (x, 0, 0.775), C, 0.006)
    with group((0.245, 0, 0.811)):
        box((0.46, 0.50, 0.040), (0, 0, 0.018), "MAT_FnRed", 0.016, segs=3)
        pipe([(-0.09, -0.19, 0.034), (-0.09, -0.19, 0.062), (0.09, -0.19, 0.062), (0.09, -0.19, 0.034)], 0.007, C, 0.02, 8, 3)
    with group((-0.245, 0.255, 0.815), (-1.25, 0, 0)):
        box((0.46, 0.50, 0.040), (0, -0.25, 0.020), "MAT_FnRed", 0.016, segs=3)
        box((0.40, 0.44, 0.006), (0, -0.25, -0.0025), Z, 0.002)
        pipe([(-0.09, -0.44, 0.034), (-0.09, -0.44, 0.062), (0.09, -0.44, 0.062), (0.09, -0.44, 0.034)], 0.007, C, 0.02, 8, 3)
    for x in (-0.38, -0.11):
        cyl(0.010, 0.08, (x, 0.262, 0.815), C, (0, pi / 2, 0), 10)
    rng = random.Random(2)
    for i in range(12):
        if i not in (4, 9):
            spirit(-0.41 + 0.108 * (i % 4), -0.15 + 0.14 * (i // 4), 0.7545, 1, rng.choice((GREEN, AMBER)), 0.030, 0.21, None, "MAT_FnRed", 10)
    # Obridor amb caixeta per a les xapes
    box((0.07, 0.014, 0.05), (0.33, -0.3145, 0.645), S, 0.004)
    pipe([(0.31, -0.318, 0.640), (0.31, -0.345, 0.648), (0.35, -0.345, 0.648), (0.35, -0.318, 0.640)], 0.004, S, 0.01, 8, 3)
    ex([(-0.312, 0.50), (-0.365, 0.50), (-0.372, 0.575), (-0.366, 0.575), (-0.360, 0.506), (-0.312, 0.506)], 0.26, 0.40, S)
    for x in (0.262, 0.398):
        ex([(-0.312, 0.501), (-0.364, 0.501), (-0.370, 0.574), (-0.312, 0.574)], x - 0.002, x + 0.002, S)


def drinks_upright():
    """Nevera alta de bar amb porta de vidre, cantells rodons i lleixes de reixeta."""
    w, d = 0.72, 0.64
    box((w - 0.08, d - 0.08, 0.08), (0, 0.02, 0.04), SHADOW, 0.0)
    pts = rrect(w, 1.80, 0.07, 5)
    # Moble buit: marc arrodonit extrudit i fons
    def shell(x0, y0, y1, k, mat):
        skin([[(a * k, y, 0.98 + b * k) for a, b in pts] for y in (y0, y1)], mat, 50)
    shell(0, 0.262, 0.30, 1.0, "MAT_RvPaintMint")
    for s in (-1, 1):
        box((0.045, 0.56, 1.70), (s * 0.3375, -0.012, 0.98), "MAT_RvPaintMint", 0.010, segs=3)
    box((0.66, 0.56, 0.36), (0, -0.012, 0.262), "MAT_RvPaintMint", 0.010, segs=3)
    box((0.66, 0.56, 0.20), (0, -0.012, 1.778), "MAT_RvPaintMint", 0.030, segs=3)
    box((0.62, 0.02, 1.26), (0, 0.250, 1.06), ENAM, 0.0)
    for s in (-1, 1):
        box((0.012, 0.50, 1.24), (s * 0.3100, 0.0, 1.06), ENAM, 0.0)
    for i in range(9):
        box((0.46, 0.010, 0.010), (0, -0.2935, 0.17 + 0.026 * i), SHADOW, 0.0)
    for z in (0.46, 0.78, 1.08, 1.38):
        for y in (-0.24, 0.20):
            pipe([(-0.306, y, z), (0.306, y, z)], 0.0045, C, 0, 6, 1)
        for i in range(17):
            pipe([(-0.288 + 0.036 * i, -0.24, z + 0.0055), (-0.288 + 0.036 * i, 0.20, z + 0.0055)], 0.0022, C, 0, 5, 1)
    rng = random.Random(6)
    for q, z in enumerate((0.4685, 0.7885, 1.0885, 1.3885)):
        for i in range(7):
            for y in (-0.14, 0.02):
                if rng.random() < (0.75, 0.55, 0.4, 0.6)[q]:
                    spirit(-0.24 + 0.08 * i, y + rng.uniform(-0.01, 0.01), z, 1 if q % 2 else 0, rng.choice((GREEN, AMBER, CLEAR)), 0.030, 0.235, "MAT_FnRed" if q % 2 else PAPER, C, 8)
    # Porta entreoberta amb vidre
    with group((-0.352, -0.300, 0), (0, 0, -0.30)):
        for x in (0.032, 0.672):
            box((0.062, 0.040, 1.24), (x, -0.012, 1.06), C, 0.010, segs=3)
        for z in (0.472, 1.648):
            box((0.60, 0.038, 0.062), (0.352, -0.012, z), C, 0.010, segs=3)
        box((0.585, 0.008, 1.13), (0.352, -0.010, 1.06), CLEAR, 0.0)
        pipe([(0.672, -0.028, 0.92), (0.672, -0.075, 0.94), (0.672, -0.075, 1.18), (0.672, -0.028, 1.20)], 0.011, C, 0.03, 10, 4)
    for z in (0.52, 1.60):
        cyl(0.013, 0.07, (-0.356, -0.302, z), C, segs=12)
    # Condensador del darrere
    zz = [0.36 + 0.075 * i for i in range(17)]
    pipe([(x, 0.322, z) for i, z in enumerate(zz) for x in ((-0.27, 0.27) if i % 2 == 0 else (0.27, -0.27))], 0.0055, SHADOW, 0.03, 6, 2)
    for x in (-0.24, -0.08, 0.08, 0.24):
        box((0.010, 0.022, 1.30), (x, 0.310, 0.96), SHADOW, 0.0)
    text("CERVEZA", 0.085, (0, -0.2925, 1.778), "MAT_FnRed", deep=0.004)


# --- Bótes ------------------------------------------------------------------------------

def _staves(l, r, wood, n=20, belly=1.17):
    """Bóta ajaguda al llarg de Y: dogues amb junta, testes de posts i cèrcols."""
    rings = []
    m = 9
    for j in range(m):
        t = -1 + 2 * j / (m - 1)
        q = r * (1 + (belly - 1) * (1 - t * t))
        ring_ = []
        for i in range(n):
            for da, k in ((0.0, 0.990), (0.10, 1.0), (0.90, 1.0)):
                a = tau * (i + da) / n
                ring_.append((q * k * cos(a), t * l / 2, q * k * sin(a)))
        rings.append(ring_)
    # Galze i fons encastat a cada cap
    n3 = len(rings[0])
    rad = lambda k, y: [(r * k * cos(tau * i / n3), y, r * k * sin(tau * i / n3)) for i in range(n3)]
    rings = [rad(0.90, -l / 2 + 0.032), rad(0.915, -l / 2)] + rings + [rad(0.915, l / 2), rad(0.90, l / 2 - 0.032)]
    skin(rings, wood, 30)
    k = 6
    for s in (-1, 1):
        for i in range(k):
            x = r * 0.90 * (-1 + 2 * (i + 0.5) / k)
            h = 2 * r * 0.905 * (1 - (abs(x) / (r * 0.90) * 0.93) ** 2) ** 0.5
            box((r * 1.8 / k - 0.003, 0.018, h), (x, s * (l / 2 - 0.026), 0), wood, 0.003, segs=1)
    for t in (-0.93, -0.62, -0.30, 0.30, 0.62, 0.93):
        def rr(y):
            u = 2 * y / l
            return r * (1 + (belly - 1) * (1 - u * u))
        y, hw = t * l / 2, 0.018
        turn([(rr(y - hw) * 0.98, -hw), (rr(y - hw) * 1.012, -hw), (rr(y + hw) * 1.012, hw), (rr(y + hw) * 0.98, hw)], I, (0, y, 0), (-pi / 2, 0, 0), 36)
        a = 0.8 + t
        for da in (-0.03, 0.03):
            ball(0.0065, (rr(y) * 1.013 * cos(a + da), y, rr(y) * 1.013 * sin(a + da)), I, segs=6)


def _tap(y):
    cyl(0.017, 0.030, (0, y - 0.010, 0), OAK, (pi / 2, 0, 0), 14)
    turn([(0, 0), (0.011, 0), (0.012, 0.05), (0.018, 0.058), (0.018, 0.105), (0.012, 0.112), (0.011, 0.135), (0, 0.135)], B, (0, y - 0.02, 0), (pi / 2, 0, 0), 14)
    pipe([(0, y - 0.140, 0.002), (0, y - 0.168, -0.002), (0, y - 0.170, -0.045)], 0.0085, B, 0.02, 10, 3)
    cyl(0.008, 0.045, (0, y - 0.102, 0.028), B, segs=10)
    box((0.060, 0.010, 0.016), (0, y - 0.102, 0.054), B, 0.005, segs=3)


def _cradle(l, r, h):
    """Cavallet: dues bancades amb la mossa de la bóta i travessers."""
    for y in (-l * 0.30, l * 0.30):
        pts = [(-r * 1.02, h - 0.09), (r * 1.02, h - 0.09), (r * 1.02, h + 0.04)]
        pts += [(r * 1.155 * cos(a), h + r * 1.10 + r * 1.155 * sin(a)) for a in [-pi / 2 + 0.80 - 1.60 * i / 10 for i in range(11)]]
        pts += [(-r * 1.02, h + 0.04)]
        skin([[(x, y + d, z) for x, z in pts] for d in (-0.035, 0.035)], OAK, 30)
        for s in (-1, 1):
            bar((s * r * 0.80, y, h - 0.07), (s * r * 0.98, y, 0.006), 0.07, 0.062, OAK, 0.004)
    for s in (-1, 1):
        box((0.045, l * 0.72, 0.06), (s * r * 0.88, 0, h * 0.42), OAK, 0.004)


def wine_barrel():
    """Bóta de vi en un cavallet, amb aixeta de llautó, tap, gerra i got."""
    l, r, h = 0.92, 0.285, 0.46
    _cradle(l, r, h)
    cz = h + r * 1.10
    with group((0, 0, cz)):
        _staves(l, r, "MAT_FnOak")
        with group((0, 0, -r * 0.62)):
            _tap(-l / 2 + 0.018)
        turn([(0, 0), (0.024, 0), (0.028, 0.030), (0, 0.032)], "MAT_FnCork", (0, 0.03, r * 1.165), segs=12)
        text("VINO TINTO", 0.062, (0, -l / 2 + 0.0150, 0.055), PAPER, deep=0.0008)
        text("16 L.", 0.045, (0, -l / 2 + 0.0150, -0.03), PAPER, deep=0.0008)
    turn([(0, 0), (0.070, 0), (0.098, 0.05), (0.100, 0.10), (0.060, 0.175), (0.050, 0.205), (0.064, 0.235), (0.058, 0.235), (0.044, 0.205), (0.052, 0.170), (0, 0.165)], "MAT_FnTerracotta", (0, -0.60, 0), segs=24, angle=60)
    pipe([(0.055, -0.60, 0.218), (0.125, -0.60, 0.20), (0.120, -0.60, 0.10), (0.088, -0.60, 0.085)], 0.010, "MAT_FnTerracotta", 0.04, 10, 4)


def barrel_stack():
    """Pila de tres bótes falcades: dues a baix i una al mig."""
    l, r = 0.80, 0.255
    R = r * 1.17
    g = 0.012
    for y in (-0.22, 0.22):
        box((1.32, 0.085, 0.07), (0, y, 0.035), "MAT_RvWoodGrey", 0.006)
    base = 0.070 + r * 1.150
    dx = R * 1.012 + g / 2
    for i, (x, z, a, dy, m) in enumerate(((-dx, base, 0.3, 0.01, OAK), (dx, base, 1.1, -0.02, "MAT_RvWoodGrey"), (0.0, base + ((2 * R * 1.013) ** 2 - dx ** 2) ** 0.5, 2.0, 0.015, OAK))):
        with group((x, dy, z), (0, a, 0)):
            _staves(l, r, m)
            turn([(0, 0), (0.022, 0), (0.026, 0.028), (0, 0.030)], "MAT_FnCork", (0, 0.0, r * 1.165), segs=12)
        with group((x, dy, z)):
            text(("JUMILLA", "YECLA", "BULLAS")[i], 0.062, (0, -l / 2 + 0.0150, 0.02), PAPER, deep=0.0008)
    for s in (-1, 1):
        for y in (-0.22, 0.22):
            skin([[(s * (dx + 0.12), y + d, 0.069), (s * (dx + 0.285), y + d, 0.069), (s * (dx + 0.285), y + d, 0.175)] for d in (-0.035, 0.035)], "MAT_RvWoodGrey", 30)


ASSETS = {
    "RV_BarCounter": (bar_straight, "Barra de bar de zinc i noguera, tram recte de 2 m encadenable", "terra", ["bar", "cafeteria", "hotel"]),
    "RV_BarCounterCorner": (bar_corner, "Barra de bar de zinc, cantonada en L (clients a -Y i +X); continua els trams rectes", "terra", ["bar", "cafeteria", "hotel"]),
    "RV_BarCounterTaps": (bar_taps, "Barra de bar de 2 m amb aixetes de cervesa, safata i gots", "terra", ["bar", "cafeteria", "hotel"]),
    "RV_BackBar": (back_bar, "Contrabarra art déco amb mirall, lleixes i ampolles", "terra", ["bar", "hotel", "casino"]),
    "RV_EspressoLever": (espresso, "Cafetera exprés de palanca de dos grups", "sobretaula", ["bar", "cafeteria"]),
    "RV_CoffeeGrinderBar": (coffee_grinder, "Molinet de cafè professional amb dosificador", "sobretaula", ["bar", "cafeteria"]),
    "RV_TapasCase": (tapas_case, "Vitrina de tapes de sobre la barra, amb menjar", "sobretaula", ["bar", "mercat"]),
    "RV_DrinksChest": (drinks_chest, "Nevera de begudes de bagul dels anys cinquanta", "terra", ["bar", "botiga", "platja", "gasolinera"]),
    "RV_DrinksFridge": (drinks_upright, "Nevera alta de bar amb porta de vidre entreoberta", "terra", ["bar", "botiga", "supermercat"]),
    "RV_WineBarrelTap": (wine_barrel, "Bóta de vi amb aixeta sobre cavallet i gerra", "terra", ["bar", "celler", "magatzem"]),
    "RV_BarrelStack": (barrel_stack, "Pila de tres bótes falcades", "terra", ["bar", "celler", "magatzem"]),
}
