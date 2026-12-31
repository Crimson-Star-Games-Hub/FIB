"""Mobiliari de carrer (1): telèfon, correus, premsa, senyals i peces de ferro."""
import random
from math import cos, pi, radians, sin, tau

import mansion_builder_lib as L
from furn_deco import reeded, slab
from furn_lib import P, add, ball, box, cyl, group, picture, pipe, ring, sheet, turn
from mathutils import Vector
from res_carrer_lib import (BRASS, CONC, CREAM, FOREST, GALV, GREYWOOD, IRON, RED, RUST, SHADOW, STEEL, STONE, WHITE, arc, bolts, chain,
                            debris, disc, hoop, paper, plate, rod, scroll, shard, shell, stripes, tube, wrap)

FAMILY = "carrer"
MAROON, BLACK, RUBBER = "MAT_RvPaintMaroon", "MAT_FnBlack", "MAT_FnRubber"


# --- Cabina telefònica ---------------------------------------------------------

def _glazed(w, z0, z1, cols, rows, missing=(), cracked=(), mat=MAROON):
    """Bastidor amb vidres al pla XZ, centrat a x = 0."""
    h = z1 - z0
    for s in (-1, 1):
        box((0.045, 0.036, h), (s * (w - 0.045) / 2, 0, (z0 + z1) / 2), mat, 0.006)
    for z in (z0 + 0.03, z1 - 0.03):
        box((w - 0.08, 0.034, 0.06), (0, 0, z), mat, 0.005)
    iw, ih = w - 0.09, h - 0.12
    for i in range(1, cols):
        box((0.018, 0.028, ih + 0.01), (-iw / 2 + iw * i / cols, 0, z0 + 0.06 + ih / 2), mat, 0.003)
    for j in range(1, rows):
        box((iw + 0.01, 0.024, 0.018), (0, 0, z0 + 0.06 + ih * j / rows), mat, 0.003)
    cw, ch = iw / cols, ih / rows
    for i in range(cols):
        for j in range(rows):
            x, z = -iw / 2 + cw * (i + 0.5), z0 + 0.06 + ch * (j + 0.5)
            a, b = cw / 2, ch / 2
            if (i, j) in cracked:
                shard([(x - a, 0, z - b), (x + a, 0, z - b), (x + a * 0.7, 0, z - b * 0.2), (x - a * 0.2, 0, z - b * 0.6), (x - a, 0, z + b * 0.4)])
                shard([(x + a, 0, z + b), (x + a * 0.1, 0, z + b), (x + a, 0, z + b * 0.2)])
            elif (i, j) not in missing:
                box((cw, 0.005, ch), (x, 0, z), "MAT_FnGlassDirty", 0.0)


def _handset(rot=(0, 0, 0), loc=(0, 0, 0)):
    with group(loc, rot):
        tube([(0, 0, -0.085), (0, -0.022, -0.045), (0, -0.028, 0), (0, -0.022, 0.045), (0, 0, 0.085)], 0.012, "MAT_FnBakelite", 3, 10)
        for s in (-1, 1):
            turn([(0, 0), (0.026, 0), (0.031, 0.010), (0.028, 0.024), (0.014, 0.032), (0, 0.032)], "MAT_FnBakelite", (0, 0.020, s * 0.085), (pi / 2, 0, 0), 14)


def _payphone(hang):
    """Telèfon de monedes; el pla del darrere és y = 0."""
    plate([(-0.12, -0.20), (0.12, -0.20), (0.12, 0.17), (0.09, 0.21), (-0.09, 0.21), (-0.12, 0.17)], 0.13, -0.065, "MAT_FnEnamelGrey", 0.010)
    turn([(0, 0), (0.062, 0), (0.062, 0.008), (0.052, 0.013), (0, 0.013)], STEEL, (0.02, -0.129, 0.04), (pi / 2, 0, 0), 24)
    for i in range(10):
        a = radians(60 + 27 * i)
        cyl(0.0075, 0.004, (0.02 + 0.040 * cos(a), -0.142, 0.04 + 0.040 * sin(a)), SHADOW, (pi / 2, 0, 0), 8)
    cyl(0.017, 0.006, (0.02, -0.142, 0.04), "MAT_FnPaper", (pi / 2, 0, 0), 14)
    box((0.10, 0.012, 0.030), (0.03, -0.132, 0.155), STEEL, 0.003)
    for i in range(3):
        box((0.016, 0.006, 0.004), (0 + 0.03 * i, -0.138, 0.155), SHADOW, 0.0)
    box((0.075, 0.030, 0.055), (0.04, -0.135, -0.145), STEEL, 0.006)
    box((0.055, 0.012, 0.034), (0.04, -0.148, -0.143), SHADOW, 0.002)
    for z in (0.10, -0.02):
        pipe([(-0.115, -0.05, z), (-0.150, -0.075, z), (-0.150, -0.105, z + 0.012)], 0.006, STEEL, 0.02, 6, 2)
    if hang:
        _handset((0.25, 0.5, 0.3), (-0.17, -0.12, -0.72))
        cord = [(-0.10, -0.08, -0.19), (-0.15, -0.12, -0.32), (-0.16, -0.11, -0.50), (-0.165, -0.12, -0.63)]
    else:
        _handset((0, 0, 0), (-0.150, -0.100, 0.045))
        cord = [(-0.150, -0.09, -0.06), (-0.17, -0.12, -0.22), (-0.12, -0.12, -0.30), (-0.08, -0.08, -0.19)]
    tube(cord, 0.0065, "MAT_FnChrome", 5, 7)


def phone_booth(broken=False):
    w, h = 0.94, 2.16
    slab(w + 0.10, w + 0.10, 0.0, 0.13, CONC, 0.03, 0.012)
    slab(w - 0.06, w - 0.06, 0.120, 0.142, "MAT_RvAluminium", 0.02, 0.003)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.07, 0.07, h), (sx * (w - 0.07) / 2, sy * (w - 0.07) / 2, 0.125 + h / 2), MAROON, 0.012)
    top = 0.125 + h
    side = w - 0.13
    miss = {(0, 1), (1, 3), (0, 4)} if broken else set()
    with group(((w - 0.07) / 2, 0, 0), (0, 0, pi / 2)):
        _glazed(side, 0.36, 2.142, 2, 5, miss, {(1, 1), (0, 2)} if broken else ())
        box((side, 0.030, 0.22), (0, 0, 0.255), MAROON, 0.006)
    with group((-(w - 0.07) / 2, 0, 0), (0, 0, -pi / 2)):
        _glazed(side, 0.36, 2.142, 2, 5, {(1, 2), (1, 3)} if broken else (), {(0, 3)} if broken else ())
        box((side, 0.030, 0.22), (0, 0, 0.255), MAROON, 0.006)
    # Fons cec amb el telèfon i la lleixa del llistí
    box((side, 0.030, 2.005), (0, (w - 0.07) / 2, 1.141), MAROON, 0.006)
    box((side - 0.10, 0.012, 1.66), (0, (w - 0.07) / 2 - 0.019, 1.13), "MAT_FnEnamelGrey", 0.004)
    with group((0.06, (w - 0.07) / 2 - 0.022, 1.42)):
        _payphone(broken)
    box((0.62, 0.24, 0.022), (0, 0.29, 1.03), "MAT_FnWalnut", 0.006)
    for x in (-0.24, 0.24):
        pipe([(x, 0.40, 0.84), (x, 0.36, 0.90), (x, 0.22, 1.017)], 0.009, STEEL, 0.05, 6, 3)
    with group((0.16 if not broken else -0.10, 0.29, 1.042 if not broken else 0.143), (0, 0, 0.12 if not broken else 0.9)):
        box((0.21, 0.155, 0.040), (0, 0, 0.0205), "MAT_FnPaper", 0.002)
        box((0.216, 0.160, 0.003), (0, 0, 0.0425), "MAT_FnYellow", 0.0008)
    # Porta
    a = -0.42 if not broken else -1.25
    with group((side / 2, -(w - 0.07) / 2, 0), (0, 0, -a)):
        with group((-side / 2, 0, 0), (0, 0, 0)):
            _glazed(side - 0.008, 0.17, 2.125, 2, 5, {(0, 0), (1, 1), (1, 4), (0, 2)} if broken else (), {(1, 0), (0, 3)} if broken else ())
            box((side - 0.10, 0.014, 0.24), (0, -0.018, 0.33), STEEL, 0.004)
            pipe([(-side / 2 + 0.05, -0.012, 0.98), (-side / 2 + 0.05, -0.062, 1.0), (-side / 2 + 0.05, -0.062, 1.30), (-side / 2 + 0.05, -0.012, 1.32)], 0.010, BRASS, 0.03, 8, 3)
        for z in (0.40, 1.10, 1.85):
            cyl(0.011, 0.10, (0.006, 0.0, z), STEEL, segs=10)
    # Capçal amb els rètols, i coberta esglaonada
    box((w - 0.005, w - 0.005, 0.20), (0, 0, top - 0.05), MAROON, 0.010)
    for i, r in enumerate((0, pi / 2, pi, -pi / 2)):
        with group((0, 0, top - 0.045), (0, 0, r)):
            picture(0.70, 0.13, (0, -(w - 0.005) / 2 - 0.003, 0), "MAT_RvTex_carrer_rotulo_telefono")
            for s in (-1, 1):
                box((0.73, 0.012, 0.010), (0, -(w - 0.005) / 2 - 0.004, s * 0.070), BRASS, 0.002)
    slab(w + 0.09, w + 0.09, top + 0.045, top + 0.10, MAROON, 0.05, 0.015)
    slab(w - 0.10, w - 0.10, top + 0.095, top + 0.155, MAROON, 0.09, 0.025)
    slab(w - 0.36, w - 0.36, top + 0.150, top + 0.195, MAROON, 0.12, 0.020)
    turn([(0, 0), (0.05, 0), (0.045, 0.02), (0.02, 0.03), (0.028, 0.055), (0, 0.075)], BRASS, (0, 0, top + 0.192), segs=16)
    turn([(0, 0), (0.09, 0), (0.10, -0.015), (0.075, -0.045), (0, -0.055)], "MAT_RvGlassMilk", (0, 0, top - 0.148), segs=20)
    if broken:
        debris(5, 14, 0.42, 0.055, ("MAT_FnGlassDirty",), (0, 0, 0.142))
        debris(6, 12, 0.30, 0.050, ("MAT_FnGlassDirty",), (-0.42, -0.95, 0.0))


def letter_box():
    """Bústia de columna, de fosa groga, amb visera i porta de recollida."""
    Y = "MAT_FnYellow"
    turn([(0, 0), (0.300, 0), (0.300, 0.05), (0.285, 0.075), (0.262, 0.085), (0.255, 0.12)], BLACK, segs=36)
    turn([(0.250, 0.10), (0.248, 1.14), (0.258, 1.15), (0.262, 1.17), (0.258, 1.19), (0.250, 1.20), (0.250, 1.40), (0, 1.40)], Y, segs=36)
    turn([(0.24, 1.385), (0.292, 1.395), (0.302, 1.42), (0.296, 1.455), (0.270, 1.475), (0.262, 1.50), (0.215, 1.575), (0.13, 1.625), (0.05, 1.645), (0.045, 1.67), (0, 1.68)], Y, segs=36)
    n = 26
    for i in range(n):
        a = tau * i / n
        box((0.016, 0.018, 0.030), (0.296 * cos(a), 0.296 * sin(a), 1.418), Y, 0.004, (0, 0, a), 1)
    # Boca: visera corba i ombra a sota
    f = -pi / 2
    shell(0.2495, f - 0.52, f + 0.52, 1.268, 1.325, 0.006, SHADOW, 10)
    shell(0.244, f - 0.62, f + 0.62, 1.322, 1.345, 0.055, Y, 12, r1=0.246)
    shell(0.244, f - 0.60, f + 0.60, 1.250, 1.267, 0.022, BRASS, 12)
    # Porta de recollida
    shell(0.248, f - 0.60, f + 0.60, 0.22, 0.92, 0.012, Y, 14)
    shell(0.258, f - 0.36, f + 0.36, 0.66, 0.84, 0.005, "MAT_FnPaperOld", 8)
    for z in (0.32, 0.80):
        cyl(0.012, 0.075, (0.262 * cos(f + 0.63), 0.262 * sin(f + 0.63), z), IRON, segs=10)
    turn([(0, 0), (0.020, 0), (0.017, 0.007), (0, 0.008)], BRASS, (0.258 * cos(f - 0.50), 0.258 * sin(f - 0.50), 0.56), (pi / 2, 0, -0.50), 14)
    wrap(0.2525, f - 0.74, f + 0.74, 0.98, 1.09, "MAT_RvTex_carrer_rotulo_correos", 12)
    for z in (0.965, 1.105):
        shell(0.249, f - 0.78, f + 0.78, z - 0.006, z + 0.006, 0.008, BRASS, 12)
    tube([(0.29, 0.05, 0.0), (0.275, 0.07, 0.10), (0.262, 0.09, 0.22)], 0.004, "MAT_RvLeafOlive", 3, 5)


# --- Premsa i cartells ---------------------------------------------------------

def news_kiosk():
    """Quiosc de premsa de xapa verda amb cantons rodons, persiana alçada i expositors."""
    w, d, h = 2.30, 1.60, 2.32
    slab(w + 0.14, d + 0.14, 0, 0.12, CONC, 0.20, 0.015)
    # Cos: davant obert de 0.95 a 2.0
    slab(w, d, 0.115, 0.90, FOREST, 0.18, 0.004)
    for z in (0.20, 0.80):
        slab(w + 0.02, d + 0.02, z, z + 0.022, BRASS, 0.19, 0.004)
    slab(w + 0.10, d + 0.12, 0.895, 0.935, "MAT_FnZinc", 0.20, 0.010)
    box((w - 0.36, 0.05, h - 0.90), (0, d / 2 - 0.035, (h + 0.92) / 2), FOREST, 0.006)
    for s in (-1, 1):
        box((0.05, d - 0.36, h - 0.92), (s * (w / 2 - 0.030), 0, (h + 0.92) / 2), FOREST, 0.006)
        for sy in (-1, 1):
            a0 = {(1, -1): -pi / 2, (1, 1): 0, (-1, 1): pi / 2, (-1, -1): pi}[(s, sy)]
            shell(0.13, a0, a0 + pi / 2, 0.93, h, 0.05, FOREST, 6, (s * (w / 2 - 0.18), sy * (d / 2 - 0.18)))
    slab(w + 0.02, d + 0.02, h - 0.03, h + 0.13, FOREST, 0.18, 0.006)
    # Interior fosc amb lleixes
    box((w - 0.40, 0.012, 1.30), (0, d / 2 - 0.068, 1.62), SHADOW, 0.0)
    rng = random.Random(4)
    for z in (1.28, 1.62, 1.96):
        box((w - 0.30, 0.196, 0.018), (0, d / 2 - 0.153, z), "MAT_FnPine", 0.003)
        x = -0.90
        while x < 0.85:
            t = rng.uniform(0.10, 0.24)
            k = rng.uniform(0.03, 0.15)
            if rng.random() < 0.75:
                box((t - 0.02, 0.15, k), (x + t / 2, d / 2 - 0.165, z + 0.010 + k / 2), rng.choice(("MAT_FnPaper", "MAT_FnPaperOld", "MAT_FnBookRed", "MAT_FnBookBlue")), 0.003)
            x += t
    # Persiana de xapa alçada amb tornapuntes
    ang = radians(-22)
    with group((0, -d / 2 + 0.03, 2.10), (ang, 0, 0)):
        box((w - 0.42, 0.72, 0.022), (0, -0.37, 0), FOREST, 0.005)
        for x in (-0.82, -0.41, 0, 0.41, 0.82):
            box((0.030, 0.68, 0.016), (x, -0.37, -0.016), FOREST, 0.004)
        box((w - 0.40, 0.030, 0.050), (0, -0.735, -0.008), BRASS, 0.006)
    for s in (-1, 1):
        rod((s * 0.86, -d / 2 + 0.01, 1.62), (s * 0.86, -d / 2 - 0.433, 2.272), 0.009, STEEL, 8)
        cyl(0.018, 0.03, (s * 0.86, -d / 2 + 0.01, 1.62), STEEL, (0, pi / 2, 0), 10)
        box((0.030, 0.04, 0.12), (s * 0.90, -d / 2 + 0.03, 1.62), FOREST, 0.004)
    # Diaris al taulell
    for x, n, m, r in ((-0.72, 9, "diario", 0.05), (-0.36, 4, "revista", -0.10), (0.02, 14, "diario", 0.02), (0.62, 6, "revista", 0.16)):
        t = 0.007 * n
        with group((x, -d / 2 + 0.17, 0.935), (0, 0, r)):
            for i in range(0, n, 3):
                k = min(3, n - i) * 0.007
                box((0.245, 0.335, k - 0.0012), (rng.uniform(-0.006, 0.006), rng.uniform(-0.006, 0.006), i * 0.007 + k / 2), "MAT_FnPaperOld", 0.002, (0, 0, rng.uniform(-0.03, 0.03)))
            paper(0.235, 0.325, (0, 0, t + 0.001), "MAT_RvTex_carrer_" + m)
    # Expositors laterals i davanters de revistes amb pinces
    for s in (-1, 1):
        with group((s * (w / 2 + 0.004), 0, 0), (0, 0, s * pi / 2)):
            for z in (1.20, 1.62, 2.04):
                rod((-0.56, -0.022, z + 0.19), (0.56, -0.022, z + 0.19), 0.006, STEEL, 6)
                for x in (-0.56, 0.56):
                    box((0.018, 0.036, 0.018), (x, -0.012, z + 0.19), STEEL, 0.003)
                for i in range(4):
                    if rng.random() < 0.28:
                        continue
                    x, t = -0.42 + 0.28 * i, rng.uniform(-0.05, 0.05)
                    picture(0.20, 0.275, (x, -0.036, z + 0.045), "MAT_RvTex_carrer_" + rng.choice(("diario", "revista", "revista")), (rng.uniform(-0.03, 0.02), t, 0))
                    box((0.022, 0.020, 0.040), (x, -0.036, z + 0.185), "MAT_FnPine", 0.003)
    # Coberta esglaonada i rètol
    slab(w + 0.30, d + 0.30, h + 0.125, h + 0.185, FOREST, 0.30, 0.022)
    slab(w + 0.32, d + 0.32, h + 0.145, h + 0.160, BRASS, 0.31, 0.004)
    slab(w - 0.20, d - 0.20, h + 0.18, h + 0.29, FOREST, 0.30, 0.040)
    slab(w - 0.70, d - 0.70, h + 0.285, h + 0.37, FOREST, 0.30, 0.040)
    box((1.96, 0.07, 0.34), (0, -d / 2 - 0.03, h + 0.345), "MAT_RvPaintMaroon", 0.012)
    picture(1.86, 0.29, (0, -d / 2 - 0.0675, h + 0.345), "MAT_RvTex_carrer_rotulo_prensa")
    for s in (-1, 1):
        rod((s * 0.80, -d / 2, h + 0.44), (s * 0.80, -0.40, h + 0.27), 0.010, IRON, 6)
        for i in range(3):
            box((0.030, 0.05, 0.30 - 0.07 * i), (s * (1.005 + 0.038 * i), -d / 2 - 0.03, h + 0.325 - 0.035 * i), BRASS, 0.005)
    # Porta del darrere
    box((0.66, 0.030, 1.36), (0.42, d / 2 - 0.004, 1.62), FOREST, 0.006)
    box((0.50, 0.012, 0.42), (0.42, d / 2 + 0.014, 1.92), FOREST, 0.004)
    for i in range(5):
        box((0.44, 0.010, 0.020), (0.42, d / 2 + 0.021, 1.76 + 0.08 * i), IRON, 0.002, (0.5, 0, 0))
    turn([(0, 0), (0.018, 0), (0.014, 0.03), (0.024, 0.045), (0, 0.055)], BRASS, (0.16, d / 2 + 0.010, 1.42), (-pi / 2, 0, 0), 12)


def poster_column():
    """Columna anunciadora amb cartells, cornisa de llautó i cúpula d'escates."""
    turn([(0, 0), (0.80, 0), (0.80, 0.10), (0.77, 0.12), (0.74, 0.12), (0.74, 0.30), (0.70, 0.34), (0.66, 0.35), (0, 0.35)], CONC, segs=40)
    turn([(0.60, 0.33), (0.66, 0.34), (0.665, 0.42), (0.625, 0.46), (0.60, 0.47), (0.60, 2.78), (0.63, 2.80), (0.66, 2.86), (0.66, 2.92)], FOREST, segs=48)
    ring(0.665, 0.012, (0, 0, 0.44), BRASS, a=48, b=6)
    turn([(0.62, 2.90), (0.80, 2.94), (0.83, 2.98), (0.83, 3.05), (0.78, 3.09), (0.70, 3.10)], FOREST, segs=48)
    ring(0.832, 0.014, (0, 0, 3.015), BRASS, a=48, b=6)
    for i in range(16):
        a = tau * i / 16
        with group((0.655 * cos(a), 0.655 * sin(a), 2.86), (0, 0, a)):
            tube([(0, 0, -0.10), (0.05, 0, -0.07), (0.10, 0, 0.0), (0.13, 0, 0.085)], 0.013, BRASS, 2, 6)
    turn([(0.72, 3.085), (0.70, 3.16), (0.60, 3.34), (0.42, 3.50), (0.22, 3.60), (0.12, 3.64), (0.10, 3.70), (0, 3.70)], "MAT_FnCopper", segs=32)
    for i in range(12):
        a = tau * i / 12
        tube([(q * cos(a), q * sin(a), z) for q, z in ((0.715, 3.10), (0.705, 3.16), (0.605, 3.345), (0.425, 3.505), (0.225, 3.605), (0.12, 3.645))], 0.010, "MAT_FnCopper", 2, 5)
    turn([(0, 3.69), (0.13, 3.69), (0.13, 3.72), (0.05, 3.75), (0.045, 3.80), (0.09, 3.85), (0.085, 3.92), (0.03, 3.98), (0.012, 4.12), (0, 4.13)], BRASS, segs=20)
    k = 0.6025
    w = 1.26
    for i, (name, z, curl) in enumerate((("baile", 1.62, 0.0), ("circo", 1.72, 0.14), ("costa", 1.58, 0.0), ("baile", 1.70, 0.0), ("circo", 1.56, 0.0))):
        a = -pi / 2 + tau * i / 5
        wrap(k + 0.0018 * (i % 2), a - w / 2, a + w / 2, z - 0.57, z + 0.57, "MAT_RvTex_carrer_cartel_" + name, 12, curl)
    # Restes de cartells antics
    rng = random.Random(9)
    for i in range(9):
        a, z, s = rng.uniform(0, tau), rng.choice((0.62, 0.80, 2.32, 2.52)), rng.uniform(0.12, 0.34)
        shell(k - 0.001, a, a + s, z, z + rng.uniform(0.10, 0.22), 0.0022, rng.choice(("MAT_FnPaper", "MAT_FnPaperOld")), 4)


# --- Senyals -------------------------------------------------------------------

def _signal_head(lit=None):
    """Capçal de tres llums; el centre del cos és l'origen i mira a -Y."""
    box((0.30, 0.20, 0.90), (0, 0, 0), BLACK, 0.035, segs=3)
    box((0.27, 0.030, 0.87), (0, -0.098, 0), BLACK, 0.012)
    for z, m in ((0.285, "MAT_RvGlassRed"), (0, "MAT_FnGlassAmber"), (-0.285, "MAT_FnGlassGreen")):
        hoop([(0.104, 0), (0.116, 0), (0.116, 0.022), (0.104, 0.022)], BLACK, (0, -0.108, z), (pi / 2, 0, 0), 24)
        turn([(0, 0), (0.100, 0), (0.104, 0.003), (0.085, 0.018), (0.045, 0.029), (0, 0.032)], m, (0, -0.110, z), (pi / 2, 0, 0), 24)
        turn([(0, 0), (0.09, 0), (0, 0.001)], STEEL, (0, -0.1145, z), (pi / 2, 0, 0), 16)
        rings = []
        for i in range(15):
            a = radians(-18 + 216 * i / 14)
            deep = 0.05 + 0.15 * max(0.0, sin(a)) ** 0.8
            rings.append([Vector((q * cos(a), y, z + q * sin(a))) for q, y in ((0.112, -0.12), (0.112, -0.125 - deep), (0.118, -0.125 - deep), (0.118, -0.12))])
        from pilot_car import loft
        o = loft(rings, "Visera", BLACK)
        L._shade(o, 40.0)
        add(o)
    for z in (-0.32, 0.32):
        box((0.012, 0.06, 0.05), (0.153, 0.0, z), STEEL, 0.003)


def traffic_light():
    P0 = "MAT_FnGrey"
    turn([(0, 0), (0.17, 0), (0.17, 0.018), (0.10, 0.030), (0.085, 0.05), (0.082, 0.62), (0.076, 0.66), (0.054, 0.70), (0.050, 3.42), (0.056, 3.44), (0.050, 3.48), (0, 3.50)], P0, segs=24)
    bolts(0.135, 0.028, 4, 0.016, STEEL, a0=pi / 4)
    box((0.085, 0.020, 0.26), (0, -0.079, 0.36), P0, 0.006)
    cyl(0.007, 0.008, (0, -0.091, 0.45), STEEL, (pi / 2, 0, 0), 8)
    with group((0, -0.26, 2.88)):
        _signal_head()
    for z in (2.55, 3.21):
        pipe([(0, -0.03, z), (0, -0.18, z)], 0.022, P0, 0, 10, 1)
        ring(0.056, 0.012, (0, 0, z), P0, a=20, b=6)
    # Vianants, girat 90 graus, i polsador
    with group((0.20, 0, 2.05), (0, 0, pi / 2)):
        box((0.24, 0.13, 0.46), (0, 0, 0), BLACK, 0.020)
        for z, m in ((0.105, "MAT_RvGlassRed"), (-0.105, "MAT_FnGlassGreen")):
            box((0.18, 0.012, 0.17), (0, -0.063, z), m, 0.010)
            box((0.215, 0.10, 0.008), (0, -0.105, z + 0.098), BLACK, 0.002)
            for s in (-1, 1):
                box((0.006, 0.09, 0.09), (s * 0.104, -0.10, z + 0.052), BLACK, 0.002)
    rod((0, 0, 2.05), (0.15, 0, 2.05), 0.016, P0, 8)
    box((0.09, 0.055, 0.16), (0, -0.072, 1.10), "MAT_FnYellow", 0.012)
    turn([(0, 0), (0.026, 0), (0.026, 0.008), (0.018, 0.014), (0, 0.016)], STEEL, (0, -0.098, 1.08), (pi / 2, 0, 0), 16)


def traffic_light_fallen():
    """Semàfor tombat: soca trencada, pal doblegat i cables a la vista."""
    P0 = "MAT_FnGrey"
    turn([(0, 0), (0.17, 0), (0.17, 0.018), (0.10, 0.030), (0.085, 0.05), (0.083, 0.46), (0.078, 0.50), (0.070, 0.50), (0.070, 0.30), (0, 0.29)], P0, (-1.55, 0, 0), segs=24)
    bolts(0.135, 0.028, 4, 0.016, STEEL, (-1.55, 0), a0=pi / 4)
    for a, h in ((0.3, 0.12), (1.5, 0.07), (2.6, 0.10), (4.2, 0.05), (5.3, 0.13)):
        shell(0.074, a, a + 0.75, 0.46, 0.50 + h, 0.008, P0, 3, (-1.55, 0), 0.090)
    for i, m in enumerate((RED, "MAT_FnYellow", "MAT_FnEnamelBlue")):
        tube([(-1.55 + 0.02 * i, 0.01 * i, 0.30), (-1.54 + 0.03 * i, 0, 0.55 + 0.04 * i), (-1.42 + 0.04 * i, -0.06 + 0.05 * i, 0.62), (-1.34 + 0.03 * i, -0.10 + 0.08 * i, 0.50)], 0.006, m, 4, 6)
    # Pal estirat, recolzat a la soca trencada
    tube([(-1.30, 0.12, 0.085), (-0.7, 0.10, 0.075), (0.15, 0.02, 0.060), (0.65, 0.0, 0.075), (1.25, 0.10, 0.16)], 0.056, P0, 5, 16, 0.050)
    turn([(0.050, 0), (0.060, 0), (0.060, 0.01), (0.056, 0.02), (0, 0.021)], P0, (1.235, 0.098, 0.158), (0, radians(82), 0.16), 16)
    with group((0.72, -0.235, 0.165), (0, radians(86), radians(5))):
        _signal_head()
    for x in (0.70, 1.10):
        pipe([(x, 0.02, 0.10), (x, -0.16, 0.12)], 0.020, P0, 0, 10, 1)
    debris(3, 16, 0.42, 0.05, (CONC, "MAT_RvConcreteDark"), (-1.55, 0, 0), 0.19)
    debris(8, 9, 0.30, 0.04, ("MAT_RvGlassRed", "MAT_FnGlassAmber"), (0.95, -0.72, 0))


def parking_meter():
    G = "MAT_FnEnamelGrey"
    turn([(0, 0), (0.095, 0), (0.095, 0.012), (0.045, 0.030), (0.034, 0.05), (0.031, 1.02), (0.040, 1.04), (0.052, 1.07), (0.052, 1.10), (0, 1.10)], G, segs=20)
    bolts(0.075, 0.016, 4, 0.009, STEEL)
    top = [(0.092 * cos(a), 0.29 + 0.092 * sin(a)) for a in (pi * i / 14 for i in range(15))]
    plate([(-0.062, 0.0), (0.062, 0.0), (0.086, 0.05), *top, (-0.086, 0.05)], 0.120, 0.0, G, 0.018)
    P[-1].location.z = 1.085
    for s in (-1, 1):
        y = s * 0.0605
        rot = (s * -pi / 2 + pi, 0, 0) if s < 0 else (-pi / 2, 0, 0)
        with group((0, 0, 0), (0, 0, 0 if s < 0 else pi)):
            pts = [(0.070 * cos(a), 1.385 + 0.062 * sin(a)) for a in (pi * i / 12 for i in range(13))]
            plate(pts, 0.012, -0.058, "MAT_FnPaper")
            pts = [(0.076 * cos(a), -0.066, 1.380 + 0.068 * sin(a)) for a in (pi * i / 12 for i in range(13))]
            tube(pts + [pts[0]], 0.006, STEEL, 1, 6, smooth=False)
            for i in range(7):
                a = pi * (0.1 + 0.8 * i / 6)
                box((0.003, 0.002, 0.012), (0.056 * cos(a), -0.0645, 1.385 + 0.050 * sin(a)), "MAT_FnInk", 0.0, (0, pi / 2 - a, 0))
            rod((0, -0.067, 1.388), (-0.030, -0.067, 1.425), 0.0022, RED, 5)
    box((0.062, 0.012, 0.075), (0, -0.063, 1.285), STEEL, 0.006)
    box((0.004, 0.006, 0.030), (-0.012, -0.068, 1.297), SHADOW, 0.0)
    turn([(0, 0), (0.016, 0), (0.014, 0.012), (0, 0.013)], STEEL, (0.012, -0.068, 1.270), (pi / 2, 0, 0), 12)
    box((0.010, 0.012, 0.045), (0.012, -0.084, 1.270), STEEL, 0.003, (0, 0.6, 0))
    box((0.050, 0.008, 0.040), (0, -0.0615, 1.180), G, 0.004)
    cyl(0.006, 0.006, (0, -0.066, 1.180), BRASS, (pi / 2, 0, 0), 8)


# --- Peces de ferro ------------------------------------------------------------

def hydrant():
    R = "MAT_FnPaintRed"
    turn([(0, 0), (0.165, 0), (0.165, 0.030), (0.115, 0.045), (0.105, 0.07), (0.102, 0.42), (0.118, 0.45), (0.118, 0.475), (0.108, 0.485), (0.108, 0.62), (0.140, 0.63), (0.140, 0.665), (0.120, 0.675),
          (0.108, 0.73), (0.075, 0.785), (0.040, 0.80), (0.036, 0.82), (0, 0.82)], R, segs=32)
    bolts(0.138, 0.036, 8, 0.013, IRON)
    bolts(0.128, 0.672, 8, 0.011, IRON, h=0.018)
    cyl(0.024, 0.045, (0, 0, 0.838), IRON, segs=5)
    for i in range(8):
        a = tau * i / 8
        tube([(0.112 * cos(a), 0.112 * sin(a), 0.70), (0.100 * cos(a), 0.100 * sin(a), 0.745), (0.050 * cos(a), 0.050 * sin(a), 0.797)], 0.007, R, 2, 5)
    for rot, r in (((pi / 2, 0, 0), 0.070), ((pi / 2, 0, pi / 2), 0.050), ((pi / 2, 0, -pi / 2), 0.050)):
        with group((0, 0, 0.54), (0, 0, rot[2])):
            turn([(r * 0.95, 0.06), (r * 0.95, 0.130), (r * 1.25, 0.135), (r * 1.25, 0.155), (r * 1.12, 0.158), (r * 1.12, 0.195), (r * 0.9, 0.208), (0, 0.210)], R, (0, 0, 0), (pi / 2, 0, 0), 20)
            for i in range(8):
                a = tau * i / 8
                box((0.010, 0.034, 0.010), (r * 1.12 * cos(a), -0.177, r * 1.12 * sin(a)), R, 0.002, (0, -a, 0), 1)
            cyl(0.018, 0.032, (0, -0.222, 0), IRON, (pi / 2, 0, 0), 5)
            chain((r * 0.5, -0.19, -r * 1.1), (0.03, -0.095, -0.13), 0.03, 0.0065, IRON)


def bollard(kind=0):
    """Bolard de fosa: canyes, collarins i pom."""
    turn([(0, 0), (0.125, 0), (0.125, 0.05), (0.110, 0.075), (0.100, 0.085), (0.105, 0.11), (0.088, 0.14), (0.080, 0.15), (0, 0.15)], IRON, segs=24)
    reeded(0.066, 0.14, 0.72, 12, IRON)
    turn([(0.06, 0.70), (0.088, 0.715), (0.090, 0.74), (0.078, 0.755), (0.072, 0.80), (0.088, 0.82), (0.088, 0.835), (0.060, 0.85), (0, 0.852)], IRON, segs=24)
    turn([(0.055, 0.845), (0.052, 0.87), (0.078, 0.905), (0.084, 0.94), (0.074, 0.98), (0.042, 1.005), (0.020, 1.012), (0.016, 1.028), (0, 1.032)], IRON, segs=24, smooth=3)
    ring(0.0895, 0.0055, (0, 0, 0.728), BRASS, a=24, b=6)


def chained_posts():
    """Dues pilones de pedra amb una cadena que penja."""
    for s in (-1, 1):
        with group((s * 0.95, 0, 0), (0, 0.035 if s > 0 else 0, 0.1 * s)):
            add(L.chamfered_frustum(0.30, 0.30, 0.22, 0.22, -0.02 if s > 0 else 0, 0.68, 0.06, STONE, bevel=0.012))
            add(L.chamfered_frustum(0.27, 0.27, 0.10, 0.10, 0.675, 0.80, 0.06, STONE, bevel=0.012))
            box((0.255, 0.255, 0.030), (0, 0, 0.600), IRON, 0.006)
            pipe([(-s * 0.125, 0, 0.60), (-s * 0.165, 0, 0.60)], 0.013, IRON, 0, 8, 1)
            ring(0.032, 0.008, (-s * 0.185, 0, 0.580), IRON, (pi / 2, 0, 0), 14, 6)
    chain((-0.765, 0, 0.555), (0.765, 0, 0.555), 0.26, 0.020, IRON)


def crowd_barrier():
    """Tanca de vianants de tub galvanitzat amb ganxos als extrems i peus plans."""
    pipe([(-1.10, 0, 0.17), (-1.10, 0, 1.08), (1.10, 0, 1.08), (1.10, 0, 0.17), (-1.10, 0, 0.17)], 0.019, GALV, 0.10, 10, 4)
    rng = random.Random(3)
    for i in range(1, 19):
        x = -1.10 + 2.20 * i / 19
        b = 0.05 if i in (11, 12) else 0.0
        tube([(x, 0, 0.17), (x + b, -b * 2.2, 0.60), (x, 0, 1.08)], 0.0075, GALV, 3 if b else 1, 6, smooth=b > 0)
    for s in (-1, 1):
        pipe([(s * 0.86, -0.30, 0.012), (s * 0.86, -0.16, 0.012), (s * 0.86, -0.03, 0.17), (s * 0.86, 0.03, 0.17), (s * 0.86, 0.16, 0.012), (s * 0.86, 0.30, 0.012)], 0.012, GALV, 0.05, 8, 3)
    for z in (0.35, 0.88):
        pipe([(1.105, 0, z), (1.165, 0, z), (1.165, 0, z - 0.09)], 0.008, GALV, 0.02, 6, 3)
        ring(0.022, 0.006, (-1.14, 0, z), GALV, a=14, b=6)
    box((0.56, 0.003, 0.17), (-0.32, -0.0095, 0.86), "MAT_FnYellow", 0.001)
    for x in (-0.55, -0.09):
        for z in (0.80, 0.92):
            cyl(0.006, 0.006, (x, -0.012, z), STEEL, (pi / 2, 0, 0), 6)


ASSETS = {
    "RV_PhoneBooth": (phone_booth, "Cabina telefònica granat amb la porta entreoberta", "terra", ["carrer", "plaça", "estació", "telèfon"]),
    "RV_PhoneBoothBroken": (lambda: phone_booth(True), "Cabina telefònica rebentada, amb l'auricular penjant", "terra", ["carrer", "plaça", "ruïna", "telèfon"]),
    "RV_LetterBoxPillar": (letter_box, "Bústia de correus de columna, de fosa groga", "terra", ["carrer", "plaça", "correus"]),
    "RV_NewsKiosk": (news_kiosk, "Quiosc de premsa de xapa verda amb diaris i revistes", "terra", ["carrer", "plaça", "botiga", "passeig"]),
    "RV_PosterColumn": (poster_column, "Columna anunciadora amb cartells i cúpula de coure", "terra", ["carrer", "plaça", "teatre", "passeig"]),
    "RV_TrafficLight": (traffic_light, "Semàfor de peu amb llum de vianants", "terra", ["carrer", "cruïlla", "ciutat"]),
    "RV_TrafficLightFallen": (traffic_light_fallen, "Semàfor tombat amb la soca trencada", "terra", ["carrer", "cruïlla", "ruïna"]),
    "RV_ParkingMeter": (parking_meter, "Parquímetre de monedes", "terra", ["carrer", "aparcament", "ciutat"]),
    "RV_FireHydrant": (hydrant, "Boca d'incendis vermella de columna", "terra", ["carrer", "fàbrica", "aigua"]),
    "RV_BollardIron": (bollard, "Bolard de fosa amb canyes i anell de llautó", "terra", ["carrer", "plaça", "port"]),
    "RV_PostsChained": (chained_posts, "Dues pilones de pedra amb cadena", "terra", ["carrer", "plaça", "església", "port"]),
    "RV_CrowdBarrier": (crowd_barrier, "Tanca de vianants galvanitzada", "terra", ["carrer", "obres", "control", "campament"]),
}
