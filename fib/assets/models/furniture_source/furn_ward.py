"""Equipament de sales, espera i recepció de l'Hospital Central (BH_*)."""
import random
from math import cos, pi, radians, sin, tau

from mathutils import Vector, noise

from furn_lib import (L, add, bar, bottle, box, caster, cushion, cyl, ecg, group, label, loft, pipe, pull, ring, sheet, turn)

WHT, GRN, GRY, BLK = "MAT_FnEnamel", "MAT_FnEnamelGreen", "MAT_FnEnamelGrey", "MAT_FnBlack"
CHR, STL, RUB, VIN = "MAT_FnChrome", "MAT_FnSteel", "MAT_FnRubber", "MAT_FnVinylGreen"


def drape(x0, y0, y1, top, drop, mat, nx=24, ny=22, seed=0.0, thick=0.008, edge=0.80):
    """Roba de llit: plana a sobre i amb plecs als costats."""
    def fn(u, v):
        s = (u - 0.5) * 2
        y = y0 + (y1 - y0) * v
        n = noise.noise(Vector((s * 2.6, y * 3.1, seed)))
        if abs(s) < edge:
            return s / edge * x0, y, top + 0.012 * n + 0.010 * max(0.0, noise.noise(Vector((s * 5 + y * 4, y * 2, seed + 9))))
        k = (abs(s) - edge) / (1 - edge)
        return (1 if s > 0 else -1) * (x0 + 0.016 * sin(min(1, k * 3) * pi / 2) + sin(y * 21 + n * 3) * 0.011 * k), y, top - 0.005 - drop * k + 0.014 * n
    return sheet(fn, nx, ny, thick, mat)


def rail(x, y0, y1, z0, z1, n=5, mat=CHR):
    """Barana lateral abatible."""
    pipe([(x, y0, z0), (x, y0, z1), (x, y1, z1), (x, y1, z0)], 0.011, mat, 0.07, 10)
    pipe([(x, y0, z0 + 0.03), (x, y1, z0 + 0.03)], 0.009, mat, 0, 8, 1)
    for i in range(1, n):
        y = y0 + (y1 - y0) * i / n
        pipe([(x, y, z0 + 0.03), (x, y, z1)], 0.006, mat, 0, 6, 1)


def hospital_bed():
    """Llit articulat: capçals de tub i plafó, baranes, manivela i roba."""
    for y, h in ((1.03, 1.12), (-1.03, 0.90)):
        pipe([(-0.47, y, 0.14), (-0.47, y, h), (0.47, y, h), (0.47, y, 0.14)], 0.019, WHT, 0.10, 14, 6)
        box((0.90, 0.018, 0.33), (0, y, h - 0.24), "MAT_FnFormicaGreen", 0.006)
        pipe([(-0.47, y, 0.30), (0.47, y, 0.30)], 0.014, WHT, 0, 10, 1)
        for s in (-1, 1):
            caster(s * 0.47, y, 0.058, 0.17, 0.5 * s)
    # Fitxa clínica penjada als peus
    box((0.23, 0.010, 0.30), (0.12, -1.050, 0.66), "MAT_FnBakelite", 0.004)
    box((0.20, 0.004, 0.26), (0.12, -1.057, 0.65), "MAT_FnPaper", 0.0)
    box((0.09, 0.012, 0.024), (0.12, -1.060, 0.795), STL, 0.004)
    for i in range(6):
        box((0.15 - 0.02 * (i % 3), 0.001, 0.004), (0.11, -1.0598, 0.73 - 0.028 * i), "MAT_FnInk", 0.0)
    for s in (-1, 1):
        box((0.032, 2.02, 0.055), (s * 0.435, 0, 0.455), WHT, 0.005)
    for i in range(7):
        pipe([(-0.42, -0.84 + 0.28 * i, 0.455), (0.42, -0.84 + 0.28 * i, 0.455)], 0.010, GRY, 0, 8, 1)
    box((0.86, 1.98, 0.010), (0, 0, 0.487), GRY, 0.002)
    pipe([(0, 0.80, 0.42), (0, -0.92, 0.37)], 0.012, STL, 0, 8, 1)
    pipe([(0, -0.90, 0.372), (0, -1.09, 0.365), (0, -1.10, 0.27), (0.07, -1.105, 0.265)], 0.008, STL, 0.025, 8)
    # Matalàs amb el respatller una mica aixecat
    cushion((0.88, 1.36, 0.135), (0, -0.33, 0.565), "MAT_FnSheet", 0.05, r=0.045, wrinkle=0.005, n=8, seed=1)
    cushion((0.88, 0.70, 0.135), (0, 0.655, 0.640), "MAT_FnSheet", 0.05, (radians(14), 0, 0), 0.045, 0.005, 8, seed=2)
    cushion((0.62, 0.38, 0.13), (0.02, 0.74, 0.775), "MAT_FnSheet", 0.75, (radians(20), 0, 0.05), 0.062, 0.014, 12, seed=4)
    drape(0.452, 0.22, -0.98, 0.647, 0.20, "MAT_FnBlanketWard", seed=2.0)
    drape(0.455, 0.34, 0.14, 0.659, 0.18, "MAT_FnSheet", ny=4, seed=2.0, thick=0.006)
    for s in (-1, 1):
        rail(s * 0.500, -0.18, 0.72, 0.52, 0.86)


def stand_base(r=0.27, n=5, mat=CHR):
    for i in range(n):
        a = tau * i / n + 0.3
        pipe([(0.02 * cos(a), 0.02 * sin(a), 0.125), (r * 0.55 * cos(a), r * 0.55 * sin(a), 0.115), (r * cos(a), r * sin(a), 0.082)], 0.013, mat, 0.05, 8, 3)
        caster(r * cos(a), r * sin(a), 0.030, 0.085, a)
    turn([(0, 0.09), (0.034, 0.09), (0.040, 0.10), (0.036, 0.15), (0.019, 0.17), (0, 0.17)], mat, segs=20)


def iv_stand():
    """Portasèrums amb bossa mig plena, degoteig i bomba."""
    stand_base(0.255)
    pipe([(0, 0, 0.12), (0, 0, 1.10)], 0.0125, CHR, 0, 12, 1)
    pipe([(0, 0, 1.05), (0, 0, 1.92)], 0.0085, CHR, 0, 10, 1)
    turn([(0.013, 0), (0.022, 0.004), (0.022, 0.045), (0.010, 0.052)], "MAT_FnBakelite", (0, 0, 1.07), segs=16)
    pipe([(-0.17, 0, 1.955), (-0.185, 0, 1.925), (-0.14, 0, 1.905), (0.14, 0, 1.905), (0.185, 0, 1.925), (0.17, 0, 1.955)], 0.0055, CHR, 0.02, 8)
    cushion((0.115, 0.034, 0.215), (0.155, 0, 1.765), "MAT_FnGlassClear", 0.0, r=0.016, wrinkle=0.002, n=8)
    cushion((0.104, 0.026, 0.115), (0.155, 0, 1.720), "MAT_FnFluid", 0.0, r=0.012, wrinkle=0.001, n=6)
    box((0.070, 0.0015, 0.075), (0.155, -0.0185, 1.79), "MAT_FnPaper", 0.0)
    pipe([(0.155, 0, 1.87), (0.160, 0, 1.915)], 0.003, "MAT_FnPlastic", 0, 6, 1)
    cyl(0.011, 0.055, (0.155, 0, 1.615), "MAT_FnGlassClear", segs=12)
    pipe([(0.155, 0, 1.655), (0.155, 0, 1.40), (0.12, -0.05, 1.20), (0.05, -0.075, 1.14)], 0.0028, "MAT_FnGlassClear", 0.08, 6)
    pipe([(0.05, -0.075, 0.96), (0.09, -0.08, 0.80), (0.16, -0.05, 0.86), (0.13, 0.0, 1.05)], 0.0028, "MAT_FnGlassClear", 0.08, 6)
    box((0.13, 0.095, 0.185), (0.03, -0.065, 1.05), "MAT_FnPlastic", 0.012, segs=3)
    box((0.085, 0.004, 0.045), (0.03, -0.113, 1.095), "MAT_FnScreen", 0.002)
    for i in range(6):
        box((0.018, 0.006, 0.012), (0.004 + 0.026 * (i % 3), -0.114, 1.045 - 0.022 * (i // 3)), GRY, 0.002)


def bedside_cabinet():
    """Tauleta clínica amb rodes, gerra, got i caixa de pastilles."""
    for s in (-1, 1):
        for t in (-1, 1):
            caster(s * 0.18, t * 0.165, 0.030, 0.085, 0.4 * s)
    box((0.44, 0.43, 0.70), (0, 0.008, 0.435), WHT, 0.008)
    box((0.415, 0.004, 0.665), (0, -0.2085, 0.435), "MAT_FnShadow", 0.0)
    box((0.42, 0.018, 0.150), (0, -0.218, 0.690), WHT, 0.005)
    box((0.42, 0.018, 0.495), (0, -0.218, 0.360), WHT, 0.005)
    pull(0, -0.227, 0.690, 0.12)
    pull(0.165, -0.227, 0.46, 0.12, vertical=True)
    label(-0.12, -0.227, 0.69, 0.05, 0.022)
    box((0.47, 0.465, 0.022), (0, 0, 0.798), "MAT_FnFormicaGreen", 0.008, segs=3)
    pipe([(-0.215, -0.20, 0.808), (-0.215, -0.20, 0.835), (-0.215, 0.215, 0.835), (0.215, 0.215, 0.835), (0.215, -0.20, 0.835), (0.215, -0.20, 0.808)], 0.0045, CHR, 0.03, 8)
    turn([(0, 0), (0.044, 0), (0.050, 0.02), (0.045, 0.09), (0.036, 0.13), (0.042, 0.150), (0.039, 0.150), (0, 0.012)], "MAT_FnGlassClear", (-0.10, 0.08, 0.809), segs=20)
    turn([(0, 0), (0.026, 0), (0.031, 0.085), (0.029, 0.085), (0, 0.006)], "MAT_FnGlassClear", (0.0, 0.10, 0.809), segs=16)
    turn([(0, 0), (0.016, 0), (0.016, 0.04), (0, 0.04)], "MAT_FnGlassAmber", (0.10, 0.02, 0.809), segs=14)
    cyl(0.017, 0.014, (0.10, 0.02, 0.856), WHT, segs=14)
    box((0.10, 0.05, 0.022), (0.08, -0.10, 0.8205), "MAT_FnPaper", 0.001, (0, 0, 0.4))


def crt(w, h, d, loc, mat="MAT_FnPlastic", trace=True):
    """Monitor de tub: carcassa aprimada pel darrere, bisell i vidre fosc."""

    x, y, z = loc
    rings = []
    for k, yy in ((0.62, d), (0.70, d * 0.82), (0.97, d * 0.40), (1.0, d * 0.32), (1.0, 0.012), (0.97, 0.0), (0.86, 0.0), (0.83, 0.014)):
        pts = []
        for q, (sx, sz) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
            for i in range(4):
                t = pi / 2 * (q + i / 3)
                r = 0.018
                pts.append((x + sx * (w / 2 * k - r) + r * cos(t), y + yy, z + sz * (h / 2 * k - r) + r * sin(t)))
        rings.append(pts)
    obj = loft(rings, "Tub", mat)
    L._shade(obj, 40.0)
    add(obj)
    box((w * 0.80, 0.006, h * 0.78), (x, y + 0.013, z), "MAT_FnScreen", 0.002)
    if trace:
        ecg(x - w * 0.02, y + 0.0085, z + h * 0.13, w * 0.68, h * 0.22)
        ecg(x - w * 0.02, y + 0.0085, z - h * 0.16, w * 0.68, h * 0.10, "MAT_FnPilotAmber")


def floor_monitor():
    """Monitor de constants sobre peu amb rodes, cables i cistella."""
    stand_base(0.245)
    pipe([(0, 0, 0.12), (0, 0, 1.18)], 0.016, CHR, 0, 12, 1)
    box((0.12, 0.12, 0.022), (0, 0.02, 1.185), GRY, 0.005)
    box((0.42, 0.24, 0.022), (0, 0.045, 1.205), GRY, 0.005)
    crt(0.40, 0.28, 0.26, (0, -0.08, 1.358))
    for i in range(4):
        turn([(0, 0), (0.011, 0), (0.010, 0.013), (0, 0.014)], "MAT_FnBakelite", (-0.10 + 0.05 * i, -0.079, 1.2365), (pi / 2, 0, 0), 12)
    cyl(0.005, 0.004, (0.14, -0.080, 1.2365), "MAT_FnPilotRed", (pi / 2, 0, 0), 10)
    for s in (-1, 1):
        pipe([(s * 0.13, -0.03, 0.82), (s * 0.13, -0.20, 0.82), (-s * 0.0, -0.20, 0.82)], 0.004, CHR, 0.03, 6)
    for z in (0.70, 0.76, 0.82):
        pipe([(-0.13, -0.02, z), (-0.13, -0.20, z), (0.13, -0.20, z), (0.13, -0.02, z), (-0.13, -0.02, z)], 0.003, CHR, 0.02, 6, 2)
    for i in range(7):
        pipe([(-0.12 + 0.04 * i, -0.02, 0.70), (-0.12 + 0.04 * i, -0.20, 0.70), (-0.12 + 0.04 * i, -0.20, 0.82)], 0.002, CHR, 0.01, 5, 2)
    pipe([(0.16, 0.10, 1.26), (0.22, 0.02, 1.05), (0.10, -0.10, 0.90), (0.06, -0.12, 0.73)], 0.0045, "MAT_FnBakelite", 0.12, 7)
    pipe([(0.12, 0.12, 1.25), (0.16, 0.10, 0.92), (0.03, -0.03, 0.60), (-0.04, -0.03, 0.30)], 0.0045, GRY, 0.12, 7)


def stretcher():
    """Llitera de passadís: xassís de tub, columnes, rodes i coixí de vinil."""
    for s in (-1, 1):
        pipe([(s * 0.27, -0.86, 0.26), (s * 0.27, 0.86, 0.26)], 0.019, STL, 0, 12, 1)
        for t in (-1, 1):
            caster(s * 0.27, t * 0.80, 0.075, 0.25, 0.35 * s * t)
            ring(0.080, 0.008, (s * 0.27, t * 0.80, 0.245), RUB, a=24, b=8)
        rail(s * 0.345, -0.42, 0.52, 0.66, 0.96, 4)
    for t in (-1, 1):
        pipe([(-0.27, t * 0.62, 0.26), (0.27, t * 0.62, 0.26)], 0.016, STL, 0, 10, 1)
        for s in (-1, 1):
            pipe([(s * 0.16, t * 0.62, 0.26), (s * 0.16, -t * 0.55, 0.63)], 0.013, STL, 0, 10, 1)
    box((0.50, 1.10, 0.014), (0, 0, 0.283), GRY, 0.004)
    cyl(0.055, 0.62, (0.10, 0.05, 0.347), GRN, (pi / 2, 0, 0), 20, 0.02)
    pipe([(-0.33, -0.97, 0.655), (-0.33, 0.97, 0.655), (0.33, 0.97, 0.655), (0.33, -0.97, 0.655), (-0.33, -0.97, 0.655)], 0.016, STL, 0.09, 12, 5)
    box((0.60, 1.86, 0.012), (0, 0, 0.660), GRY, 0.003)
    cushion((0.60, 1.18, 0.085), (0, -0.33, 0.710), VIN, 0.05, r=0.028, wrinkle=0.003, n=8, piping=VIN)
    cushion((0.60, 0.68, 0.085), (0, 0.575, 0.795), VIN, 0.05, (radians(15), 0, 0), 0.028, 0.003, 8, piping=VIN)
    cushion((0.46, 0.28, 0.095), (0, 0.72, 0.915), "MAT_FnSheet", 0.7, (radians(18), 0, 0.08), 0.045, 0.012, 11, seed=6)
    for t in (-1, 1):
        pipe([(-0.27, t * 0.96, 0.655), (-0.27, t * 1.045, 0.74), (0.27, t * 1.045, 0.74), (0.27, t * 0.96, 0.655)], 0.012, CHR, 0.05, 10)
    for y in (-0.62, 0.02):
        box((0.612, 0.050, 0.004), (0, y, 0.7585), BLK, 0.001)
        for s in (-1, 1):
            box((0.004, 0.050, 0.085), (s * 0.306, y, 0.718), BLK, 0.0)
        box((0.055, 0.060, 0.008), (0.05, y, 0.763), CHR, 0.002)
    drape(0.305, -0.55, -0.93, 0.778, 0.17, "MAT_FnBlanketWard", 16, 9, 5.0)


def wheel(x, y, r, spokes=20, tilt=0.0):
    ring(r - 0.016, 0.0155, (x, y, r), RUB, (0, pi / 2, 0), 44, 8)
    ring(r - 0.037, 0.008, (x, y, r), CHR, (0, pi / 2, 0), 40, 7)
    cyl(0.024, 0.055, (x, y, r), CHR, (0, pi / 2, 0), 16, 0.004)
    for i in range(spokes):
        a = tau * i / spokes
        bar((x + (0.016 if i % 2 else -0.016), y + 0.02 * cos(a), r + 0.02 * sin(a)), (x, y + (r - 0.04) * cos(a), r + (r - 0.04) * sin(a)), 0.0028, 0.0028, CHR, 0.0)


def wheelchair():
    """Cadira de rodes plegable de tub cromat amb seient de vinil."""
    for s in (-1, 1):
        x = s * 0.235
        wheel(s * 0.300, 0.16, 0.305)
        ring(0.262, 0.0072, (s * 0.345, 0.16, 0.305), CHR, (0, pi / 2, 0), 40, 7)
        for i in range(3):
            a = tau * i / 3
            bar((s * 0.312, 0.16 + 0.262 * cos(a), 0.305 + 0.262 * sin(a)), (s * 0.343, 0.16 + 0.262 * cos(a), 0.305 + 0.262 * sin(a)), 0.008, 0.008, CHR, 0.0)
        caster(x, -0.29, 0.078, 0.24, pi)
        # Laterals: muntants, reposabraços i empunyadures
        pipe([(x, 0.30, 0.955), (x, 0.235, 0.945), (x, 0.215, 0.72), (x, 0.19, 0.16)], 0.0115, CHR, 0.06, 12)
        pipe([(x, 0.355, 0.957), (x, 0.265, 0.952)], 0.0165, RUB, 0, 12, 1)
        pipe([(x, 0.205, 0.68), (x, -0.20, 0.68), (x, -0.29, 0.60), (x, -0.29, 0.24)], 0.0115, CHR, 0.06, 12)
        pipe([(x, 0.20, 0.46), (x, -0.29, 0.46), (x, -0.40, 0.42), (x, -0.475, 0.15)], 0.0115, CHR, 0.07, 12)
        pipe([(x, 0.19, 0.20), (x, -0.285, 0.20)], 0.0105, CHR, 0, 10, 1)
        cushion((0.055, 0.32, 0.034), (x, 0.0, 0.703), "MAT_FnVinylBlack", 0.1, r=0.016, wrinkle=0.001, n=6)
        box((0.005, 0.30, 0.17), (x, 0.0, 0.575), GRY, 0.001)
        box((0.150, 0.155, 0.010), (s * 0.150, -0.535, 0.130), "MAT_FnBakelite", 0.004, (0.18, 0, 0))
        box((0.020, 0.012, 0.070), (s * 0.285, -0.04, 0.60), RUB, 0.003)
    for s in (-1, 1):
        bar((s * 0.225, 0.02, 0.205), (-s * 0.225, 0.02 + 0.014 * s, 0.455), 0.020, 0.010, CHR, 0.003)
    cushion((0.44, 0.43, 0.038), (0, -0.05, 0.475), VIN, -0.25, r=0.014, wrinkle=0.002, n=10, sag=0.020)
    sheet(lambda u, v: ((u - 0.5) * 0.475, 0.222 + 0.022 * v + 0.035 * sin(pi * u), 0.515 + 0.40 * v), 14, 6, 0.012, VIN)


def drawers(w, front, z0, heights, mat, x=0.0, open_=None, gap=0.008, labels=True):
    """Columna de calaixos de baix a dalt; en torna l'alçada final."""
    z = z0
    for i, h in enumerate(heights):
        out = 0.15 if open_ == i else 0.0
        box((w, 0.018, h), (x, front - out, z + h / 2), mat, 0.004)
        pull(x, front - out - 0.009, z + h * 0.62, min(0.14, w * 0.4))
        if labels:
            label(x - w * 0.32, front - out - 0.009, z + h * 0.62, 0.045, 0.02)
        if out:
            box((w - 0.04, out, 0.008), (x, front - out / 2 + 0.008, z + 0.02), STL, 0.0)
            for s in (-1, 1):
                box((0.006, out, h * 0.7), (x + s * (w / 2 - 0.02), front - out / 2 + 0.008, z + h * 0.42), STL, 0.0)
        z += h + gap
    return z


def med_cart():
    """Carro de medicació: calaixos, safata, flascons i cubell de xeringues."""
    for s in (-1, 1):
        for t in (-1, 1):
            caster(s * 0.36, t * 0.205, 0.055, 0.15, 0.4 * t)
    box((0.84, 0.50, 0.045), (0, 0, 0.170), GRY, 0.012, segs=3)
    box((0.80, 0.46, 0.70), (0, 0.010, 0.5425), WHT, 0.008)
    box((0.775, 0.004, 0.68), (0, -0.2215, 0.5425), "MAT_FnShadow", 0.0)
    drawers(0.772, -0.231, 0.206, (0.225, 0.155, 0.140, 0.128), "MAT_FnEnamelBlue")
    box((0.86, 0.53, 0.020), (0, 0, 0.904), STL, 0.006)
    for s in (-1, 1):
        box((0.84, 0.012, 0.030), (0, s * 0.255, 0.922), STL, 0.004)
    box((0.012, 0.50, 0.030), (-0.422, 0, 0.922), STL, 0.004)
    pipe([(0.42, -0.19, 0.80), (0.485, -0.19, 0.86), (0.485, 0.19, 0.86), (0.42, 0.19, 0.80)], 0.0125, CHR, 0.05, 12)
    for i, (x, r, h, m) in enumerate(((-0.33, 0.026, 0.12, "MAT_FnGlassAmber"), (-0.26, 0.032, 0.16, "MAT_FnGlassClear"), (-0.18, 0.024, 0.11, "MAT_FnGlassAmber"), (-0.12, 0.030, 0.145, "MAT_FnGlassGreen"))):
        bottle(x, 0.14 - 0.03 * (i % 2), 0.9145, r, h, m)
    box((0.30, 0.20, 0.016), (0.13, -0.08, 0.923), STL, 0.006, (0, 0, 0.12))
    for i in range(4):
        with group((0.05 + 0.05 * i, -0.08, 0.936), (0, 0, 0.12)):
            pipe([(0, -0.05, 0), (0, 0.04, 0)], 0.005, "MAT_FnGlassClear", 0, 8, 1)
            pipe([(0, 0.04, 0), (0, 0.07, 0)], 0.0022, STL, 0, 5, 1)
            cyl(0.008, 0.003, (0, -0.052, 0), WHT, (pi / 2, 0, 0), 10)
    turn([(0, 0), (0.060, 0), (0.070, 0.12), (0.074, 0.125), (0.055, 0.145), (0, 0.147)], "MAT_FnYellow", (0.32, 0.13, 0.9145), segs=22)
    box((0.13, 0.09, 0.07), (0.12, 0.15, 0.950), "MAT_FnPaper", 0.002, (0, 0, -0.15))


def cleaning_cart():
    """Carro de neteja: sac, galleda amb escorredor, fregona i ampolles."""
    for s in (-1, 1):
        for t in (-1, 1):
            caster(s * 0.31, t * 0.18, 0.050, 0.135, 0.5 * s)
            pipe([(s * 0.33, t * 0.195, 0.14), (s * 0.33, t * 0.195, 0.93)], 0.0115, STL, 0, 10, 1)
    box((0.70, 0.43, 0.035), (0, 0, 0.152), GRY, 0.010, segs=3)
    box((0.34, 0.41, 0.026), (0.155, 0, 0.60), GRY, 0.008, segs=3)
    for s in (-1, 1):
        pipe([(-0.33, s * 0.195, 0.93), (0.33, s * 0.195, 0.93)], 0.0115, STL, 0, 10, 1)
    for s in (-1, 1):
        pipe([(s * 0.33, -0.195, 0.93), (s * 0.33, 0.195, 0.93)], 0.0115, STL, 0, 10, 1)

    def sack(u, v):
        a = tau * u
        k = 1 + 0.10 * sin(pi * v) + 0.035 * sin(a * 7 + v * 5) * (0.4 + v * 0.6)
        c, s_ = cos(a), sin(a)
        ex = 0.55
        return (-0.165 + 0.145 * abs(c) ** ex * (1 if c > 0 else -1) * k, 0.170 * abs(s_) ** ex * (1 if s_ > 0 else -1) * k, 0.945 - 0.70 * v + 0.010 * sin(a * 3))
    sheet(sack, 40, 9, 0.006, "MAT_FnTicking")
    box((0.27, 0.32, 0.03), (-0.165, 0, 0.24), "MAT_FnTicking", 0.012)
    # Galleda groga amb escorredor
    turn([(0, 0), (0.105, 0), (0.135, 0.255), (0.142, 0.258), (0.142, 0.270), (0.130, 0.270), (0.100, 0.012), (0, 0.012)], "MAT_FnYellow", (0.165, 0, 0.170), segs=28)
    turn([(0.050, 0.0), (0.085, 0.10), (0.092, 0.10), (0.092, 0.115), (0.082, 0.115), (0.044, 0.0)], GRY, (0.185, 0.02, 0.38), segs=20)
    pipe([(0.03, 0, 0.42), (0.05, -0.12, 0.47), (0.165, -0.15, 0.49), (0.28, -0.12, 0.47), (0.30, 0, 0.42)], 0.0035, STL, 0.06, 6)
    pipe([(0.185, 0.02, 0.36), (0.225, 0.150, 1.27)], 0.012, "MAT_FnPine", 0, 10, 1)
    for i in range(16):
        a = tau * i / 16
        pipe([(0.185, 0.02, 0.42), (0.185 + 0.045 * cos(a), 0.02 + 0.045 * sin(a), 0.34), (0.185 + 0.05 * cos(a), 0.02 + 0.05 * sin(a), 0.22 + 0.02 * sin(i * 3))], 0.008, "MAT_FnCrochet", 0.03, 5, 2)
    for i, (x, y, m) in enumerate(((0.06, -0.11, "MAT_FnEnamelBlue"), (0.14, -0.12, "MAT_FnYellow"), (0.06, 0.06, WHT))):
        turn([(0, 0), (0.034, 0), (0.037, 0.01), (0.037, 0.13), (0.015, 0.17), (0.015, 0.19), (0, 0.19)], m, (x, y, 0.6135), segs=16)
        box((0.022, 0.055, 0.022), (x, y - 0.012, 0.815), GRY, 0.004)
        pipe([(x, y - 0.018, 0.805), (x, y - 0.034, 0.780)], 0.004, GRY, 0, 6, 1)
    cushion((0.15, 0.16, 0.055), (0.255, -0.08, 0.643), "MAT_FnCheck", 0.3, r=0.022, wrinkle=0.008, n=8)
    pipe([(-0.33, 0.195, 0.93), (-0.375, 0.195, 1.0), (-0.375, -0.195, 1.0), (-0.33, -0.195, 0.93)], 0.0125, CHR, 0.04, 12)


def reception():
    """Taulell de recepció: panells de xapa, sobre de fórmica i costat de treball."""
    w = 5.70
    box((w - 0.12, 0.05, 0.10), (0, -0.375, 0.05), "MAT_FnShadow", 0.002)
    n = 6
    pw = (w - 0.10) / n
    for i in range(n):
        x = -(w - 0.10) / 2 + pw * (i + 0.5)
        box((pw - 0.012, 0.030, 0.90), (x, -0.430, 0.56), "MAT_FnOak", 0.004)
        box((0.010, 0.020, 0.90), (x + pw / 2, -0.424, 0.56), "MAT_FnShadow", 0.0) if i < n - 1 else None
    box((w - 0.10, 0.022, 0.92), (0, -0.400, 0.56), "MAT_FnShadow", 0.0)
    box((w - 0.10, 0.012, 0.045), (0, -0.449, 0.145), STL, 0.002)
    for s in (-1, 1):
        box((0.045, 0.93, 1.02), (s * (w / 2 - 0.0225), 0.03, 0.51), "MAT_FnOak", 0.004)
    # Sobre alt per al públic i taula interior de treball
    box((w + 0.08, 0.36, 0.042), (0, -0.335, 1.043), "MAT_FnFormicaGreen", 0.012, segs=3)
    box((w - 0.086, 0.66, 0.032), (0, 0.165, 0.745), "MAT_FnFormica", 0.006)
    box((w - 0.09, 0.020, 0.27), (0, -0.165, 0.885), "MAT_FnOak", 0.0)
    for x in (-1.9, -0.05, 1.85):
        box((0.42, 0.56, 0.65), (x, 0.17, 0.402), GRY, 0.006)
        with group((x, 0.45, 0), (0, 0, pi)):
            drawers(0.40, -0.012, 0.10, (0.27, 0.16, 0.16), GRY)
    # Mampara de vidre amb muntants i finestreta
    for x in (-2.70, -1.35, -0.46, 0.46, 1.35, 2.70):
        box((0.026, 0.026, 0.58), (x, -0.30, 1.353), CHR, 0.003)
    for a, b in ((-2.70, -1.35), (-1.35, -0.46), (0.46, 1.35), (1.35, 2.70)):
        box((b - a - 0.030, 0.008, 0.50), ((a + b) / 2, -0.30, 1.375), "MAT_FnGlassDirty", 0.0)
    box((5.426, 0.030, 0.024), (0, -0.30, 1.650), CHR, 0.003)
    # Timbre, llibre de registre, telèfon, monitor i papers
    turn([(0, 0), (0.040, 0), (0.042, 0.006), (0.034, 0.012), (0.030, 0.030), (0.010, 0.042), (0, 0.043)], CHR, (0.32, -0.40, 1.065), segs=24)
    cyl(0.005, 0.014, (0.32, -0.40, 1.113), CHR, segs=8)
    for s in (-1, 1):
        box((0.21, 0.30, 0.014), (s * 0.106 - 0.05, -0.36, 1.072), "MAT_FnPaper", 0.004, (0, s * 0.05, 0))
    with group((-1.0, 0.12, 0.761), (0, 0, pi)):
        crt(0.40, 0.33, 0.34, (0, -0.10, 0.205), trace=False)
        box((0.26, 0.24, 0.035), (0, 0.08, 0.0185), "MAT_FnPlastic", 0.006)
        box((0.44, 0.15, 0.026), (0, -0.26, 0.014), "MAT_FnPlastic", 0.006)
        box((0.41, 0.115, 0.010), (0, -0.26, 0.0305), GRY, 0.002)
    with group((0.75, 0.10, 0.762), (0, 0, pi - 0.2)):
        box((0.19, 0.20, 0.060), (0, 0, 0.030), "MAT_FnBakelite", 0.014, segs=3)
        cyl(0.052, 0.010, (0, -0.030, 0.064), "MAT_FnPlastic", segs=24)
        pipe([(-0.10, 0.065, 0.088), (-0.085, 0.065, 0.112), (0.085, 0.065, 0.112), (0.10, 0.065, 0.088)], 0.016, "MAT_FnBakelite", 0.03, 12)
        for s in (-1, 1):
            cyl(0.026, 0.026, (s * 0.10, 0.065, 0.082), "MAT_FnBakelite", segs=16, bevel=0.004)
    rng = random.Random(3)
    for i in range(9):
        box((0.21, 0.30, 0.0016), (1.35 + rng.uniform(-0.2, 0.6), 0.15 + rng.uniform(-0.1, 0.1), 0.7625 + 0.0021 * i), "MAT_FnPaper", 0.0, (0, 0, rng.uniform(-0.8, 0.8)))


def waiting_bench():
    """Banc d'espera: quatre closques de plàstic sobre una biga d'acer."""
    box((2.20, 0.060, 0.050), (0, 0.045, 0.375), BLK, 0.005)
    for s in (-1, 1):
        x = s * 0.82
        pipe([(x, 0.045, 0.36), (x, 0.045, 0.045)], 0.024, BLK, 0, 14, 1)
        pipe([(x, -0.25, 0.012), (x, -0.20, 0.045), (x, 0.045, 0.060), (x, 0.24, 0.045), (x, 0.285, 0.012)], 0.019, BLK, 0.08, 12)
        for y in (-0.25, 0.285):
            cyl(0.026, 0.012, (x, y, 0.006), RUB, segs=14)
    prof = ((-0.285, 0.418), (-0.265, 0.446), (-0.18, 0.441), (0.0, 0.418), (0.12, 0.422), (0.185, 0.470), (0.215, 0.58), (0.245, 0.76), (0.270, 0.88), (0.283, 0.915))
    for i in range(4):
        cx = -0.855 + 0.57 * i

        def shell(u, v):
            t = v * (len(prof) - 1)
            k = min(int(t), len(prof) - 2)
            f = t - k
            f = f * f * (3 - 2 * f)
            y, z = (prof[k][q] * (1 - f) + prof[k + 1][q] * f for q in (0, 1))
            s = (u - 0.5) * 2
            half = 0.238 + 0.016 * sin(pi * min(1, v * 1.6)) - 0.030 * max(0.0, v - 0.75) * 4 * abs(s) ** 3
            up = 0.034 * abs(s) ** 3.2
            back = min(1.0, max(0.0, (v - 0.40) * 5))
            return cx + s * half, y - up * back * 1.2, z + up * (1 - back)
        sheet(shell, 14, 22, 0.009, "MAT_FnShellGreen", 80.0)
        for s in (-1, 1):
            box((0.030, 0.10, 0.012), (cx + s * 0.09, 0.045, 0.405), BLK, 0.003)
    for i in range(5):
        x = -1.140 + 0.57 * i
        if i in (0, 2, 4):
            pipe([(x, 0.06, 0.38), (x, 0.09, 0.60), (x, -0.16, 0.62)], 0.011, CHR, 0.05, 10)
            box((0.046, 0.25, 0.022), (x, -0.045, 0.637), "MAT_FnBakelite", 0.010, segs=3)


def office_chair():
    """Cadira giratòria amb entapissat de vinil i estrella de cinc braços."""
    for i in range(5):
        a = tau * i / 5 + 0.3
        pipe([(0, 0, 0.115), (0.14 * cos(a), 0.14 * sin(a), 0.105), (0.245 * cos(a), 0.245 * sin(a), 0.078)], 0.016, BLK, 0.05, 8, 3)
        caster(0.245 * cos(a), 0.245 * sin(a), 0.030, 0.085, a)
    turn([(0, 0.08), (0.032, 0.08), (0.036, 0.13), (0.026, 0.15), (0.026, 0.27), (0.016, 0.275), (0.016, 0.40), (0, 0.40)], CHR, segs=18)
    box((0.22, 0.24, 0.030), (0, 0.01, 0.408), BLK, 0.006)
    cushion((0.48, 0.46, 0.085), (0, -0.015, 0.465), VIN, 0.30, r=0.036, wrinkle=0.003, n=12, piping="MAT_FnVinylBlack")
    pipe([(0, 0.10, 0.405), (0, 0.235, 0.415), (0, 0.265, 0.62), (0, 0.250, 0.80)], 0.013, CHR, 0.07, 10)
    with group((0, 0.215, 0.80), (pi / 2 - 0.10, 0, 0)):
        cushion((0.42, 0.34, 0.075), (0, 0, 0), VIN, 0.25, r=0.034, wrinkle=0.003, n=12, piping="MAT_FnVinylBlack")
    for s in (-1, 1):
        pipe([(s * 0.10, 0.03, 0.408), (s * 0.265, 0.03, 0.410), (s * 0.265, 0.045, 0.635)], 0.011, CHR, 0.04, 10)
        cushion((0.050, 0.25, 0.032), (s * 0.265, 0.02, 0.650), "MAT_FnBakelite", 0.05, r=0.015, wrinkle=0.0, n=6)
    pipe([(0.03, -0.03, 0.395), (0.17, -0.13, 0.385)], 0.005, CHR, 0, 8, 1)


def filing_cabinet():
    """Arxivador de quatre calaixos, un de mig obert amb carpetes."""
    box((0.58, 0.60, 0.055), (0, 0.045, 0.030), BLK, 0.003)
    box((0.60, 0.62, 1.31), (0, 0.045, 0.713), GRN, 0.007)
    box((0.565, 0.004, 1.27), (0, -0.2665, 0.713), "MAT_FnShadow", 0.0)
    drawers(0.560, -0.277, 0.082, (0.308, 0.308, 0.308, 0.308), GRN, open_=2)
    z = 0.082 + 2 * 0.316
    rng = random.Random(8)
    for i in range(9):
        y = -0.285 - 0.013 * i
        box((0.47, 0.0022, 0.215), (0.004 * (i % 3), y, z + 0.135), "MAT_FnFolder" if i % 3 else "MAT_FnPaper", 0.0, (0.05, 0, 0))
        box((0.07, 0.0022, 0.022), (-0.18 + 0.08 * (i % 5), y - 0.006, z + 0.250), "MAT_FnFolder", 0.0, (0.05, 0, 0))
    cyl(0.009, 0.006, (0.245, -0.289, 1.345), CHR, (pi / 2, 0, 0), 12)
    for i in range(4):
        box((0.24, 0.32, 0.016), (-0.10 + rng.uniform(-0.015, 0.015), 0.04, 1.3775 + 0.0168 * i), ("MAT_FnFolder", "MAT_FnPaper")[i % 2], 0.001, (0, 0, rng.uniform(-0.2, 0.2)))


ASSETS = {"BH_HospitalBed": hospital_bed, "BH_IVStand": iv_stand, "BH_BedsideCabinet": bedside_cabinet, "BH_FloorMonitor": floor_monitor,
          "BH_Stretcher": stretcher, "BH_Wheelchair": wheelchair, "BH_MedCart": med_cart, "BH_CleaningCart": cleaning_cart,
          "BH_ReceptionCounter": reception, "BH_WaitingBench": waiting_bench, "BH_OfficeChair": office_chair, "BH_FilingCabinet": filing_cabinet}
