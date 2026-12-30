"""Teatre i música (I): instruments."""
import random
from math import cos, pi, sin, tau

import furn_lib as F
import mansion_builder_lib as L
from furn_lib import add, ball, bar, book, box, cushion, cyl, group, picture, pipe, ring, sheet, turn
from pilot_car import cut, cutter, loft, one_material
from res_espectacle_lib import (BLACK, BLUE, BRASS, CHROME, CREAM, FAMILY, GOLD, GREEN, IRON, RED, SHADOW, blend, candle, disc, drape, hoop, limb,
                                mirror, plate, smooth_closed, twist)

EBONY, WALNUT, SPRUCE, MAHOG, IVORY = "MAT_RvEbony", "MAT_FnWalnut", "MAT_RvBirch", "MAT_RvMahogany", "MAT_RvIvory"
STEEL, FELT, VARNISH = "MAT_FnSteel", "MAT_FnFeltRed", "MAT_FnTeak"

# --- Cordes ---------------------------------------------------------------------

GUITAR = [(0.0, 0.000), (0.10, 0.006), (0.165, 0.045), (0.185, 0.115), (0.165, 0.190), (0.125, 0.250), (0.122, 0.285), (0.142, 0.350), (0.138, 0.415), (0.095, 0.468), (0.030, 0.482), (0.0, 0.482)]
VIOLIN = [(0.0, 0.000), (0.055, 0.004), (0.094, 0.032), (0.104, 0.075), (0.098, 0.108), (0.101, 0.120), (0.080, 0.130), (0.058, 0.165), (0.057, 0.190), (0.072, 0.215), (0.082, 0.222), (0.077, 0.234), (0.083, 0.268), (0.074, 0.318), (0.042, 0.350), (0.0, 0.356)]


def _contour(half, k=1.0, steps=4):
    pts = half + [(-x, z) for x, z in reversed(half[1:-1])]
    return [(x * k, z * k) for x, z in smooth_closed(pts, steps)]


def _inset(pts, d):
    """Contorn encongit `d` cap endins (normal mitjana)."""
    n, out = len(pts), []
    for i in range(n):
        (x0, z0), (x1, z1) = pts[i - 1], pts[(i + 1) % n]
        dx, dz = x1 - x0, z1 - z0
        q = max(1e-6, (dx * dx + dz * dz) ** 0.5)
        out.append((pts[i][0] - dz / q * d, pts[i][1] + dx / q * d))
    return out


def _arched(out, y_edge, y_top, mat, rim=0.012, levels=5):
    """Tapa bombada: cada nivell és el contorn més encongit cap al centre."""
    cz = sum(z for _, z in out) / len(out)
    rows = [[(x, y_edge + (0.004 if y_top < y_edge else -0.004), z) for x, z in out]]
    for i in range(levels + 1):
        t = i / levels
        k = 1 - 0.90 * t
        y = y_edge + (y_top - y_edge) * (1 - (1 - t) ** 2.2)
        rows.append([(x * k, y, cz + (z - cz) * k) for x, z in out])
    o = loft(rows, "Tapa", mat)
    L._shade(o, 60)
    return add(o)


def guitar_body():
    """Guitarra dreta, cul a z = 0, cares cap a -Y."""
    out = _contour(GUITAR)
    plate(out, -0.043, 0.043, MAHOG, 0.0)
    plate(_inset(out, 0.0012), -0.0465, -0.040, SPRUCE, 0.001)
    plate(_inset(out, 0.0012), 0.041, 0.0455, MAHOG, 0.002)
    pts = _inset(out, -0.0008)
    pipe([(x, -0.044, z) for x, z in pts + pts[:1]], 0.0024, WALNUT, 0, 5, 1)
    disc(0.044, -0.0467, 0.330, SHADOW, t=0.002, segs=28)
    for r, m in ((0.050, WALNUT), (0.058, "MAT_FnFeltRed"), (0.062, WALNUT)):
        ring(r, 0.0024, (0, -0.0465, 0.330), m, (pi / 2, 0, 0), 32, 5)
    # Pont, celleta i cordes
    box((0.185, 0.008, 0.028), (0, -0.0495, 0.125), "MAT_RvEbony", 0.003)
    box((0.080, 0.006, 0.004), (0, -0.0555, 0.130), IVORY, 0.001)
    neck = [(0.026, 0.0), (0.0265, 0.0)]
    limb([(0, -0.036, 0.46), (0, -0.040, 0.52), (0, -0.041, 0.70), (0, -0.041, 0.815)], [(0.032, 0.030), (0.028, 0.013), (0.026, 0.0115), (0.0255, 0.0115)], MAHOG, 14, 4, (0, 1, 0), 0.2)
    plate([(0.030, 0.375), (0.026, 0.815), (-0.026, 0.815), (-0.030, 0.375)], -0.0560, -0.0445, EBONY, 0.0015)
    for i in range(1, 17):
        z = 0.815 - 0.685 * (1 - 2 ** (-i / 12))
        box((0.054, 0.0018, 0.0018), (0, -0.0564, z), BRASS, 0)
    box((0.053, 0.010, 0.005), (0, -0.0535, 0.819), IVORY, 0.001)
    with group((0, -0.043, 0.815), (0.20, 0, 0)):
        plate([(0.027, 0.0), (0.037, 0.030), (0.036, 0.165), (0.024, 0.185), (0.010, 0.178), (0.0, 0.190), (-0.010, 0.178), (-0.024, 0.185), (-0.036, 0.165), (-0.037, 0.030), (-0.027, 0.0)], -0.010, 0.010, MAHOG, 0.003)
        for s in (-1, 1):
            box((0.009, 0.005, 0.115), (s * 0.016, -0.0108, 0.095), SHADOW, 0.002)
            for k in range(3):
                z = 0.05 + 0.045 * k
                cyl(0.003, 0.030, (s * 0.045, 0.004, z), STEEL, (0, pi / 2, 0), 8)
                limb([(s * 0.058, 0.004, z - 0.008), (s * 0.058, 0.004, z + 0.008)], [(0.005, 0.008), (0.005, 0.009)], IVORY, 8, 2, (0, 1, 0), 0.5)
                cyl(0.005, 0.030, (s * 0.018, -0.004, z), IVORY, (0, pi / 2, 0), 8)
    for i in range(6):
        x = (i - 2.5)
        if i == 4:
            pipe([(x * 0.0115, -0.059, 0.130), (x * 0.012, -0.075, 0.22), (x * 0.02 + 0.03, -0.085, 0.30), (0.075, -0.075, 0.27)], 0.0006, STEEL, 0.05, 4, 4)
            continue
        pipe([(x * 0.0115, -0.052, 0.112), (x * 0.0115, -0.0592, 0.130), (x * 0.0080, -0.0590, 0.821)], 0.0007, STEEL, 0, 4, 1)


def guitar():
    """Guitarra espanyola tombada de cares amunt."""
    with group((0, 0.50, 0.0), (-pi / 2, 0, 0)):
        with group((0, -0.046, 0)):
            guitar_body()
    for o in F.P:
        pass
    F.settle()


def guitar_stand():
    with group((0, 0.02, 0.10), (0.0, 0, 0)):
        with group((0, 0, 0), (-0.19, 0, 0)):
            guitar_body()
    for s in (-1, 1):
        pipe([(s * 0.10, -0.115, 0.135), (s * 0.10, -0.120, 0.090), (s * 0.10, 0.055, 0.090), (s * 0.03, 0.13, 0.20), (s * 0.018, 0.155, 0.32)], 0.008, IRON, 0.025, 8)
        pipe([(s * 0.10, -0.115, 0.115), (s * 0.10, -0.120, 0.092), (s * 0.10, 0.05, 0.090)], 0.012, "MAT_FnRubber", 0.02, 8)
        pipe([(s * 0.018, 0.155, 0.30), (s * 0.12, 0.02, 0.09), (s * 0.20, -0.16, 0.010)], 0.008, IRON, 0.05, 8)
    pipe([(0, 0.150, 0.34), (0, 0.24, 0.16), (0, 0.32, 0.010)], 0.008, IRON, 0.05, 8)
    pipe([(0, 0.152, 0.26), (0, 0.185, 0.52), (0, 0.20, 0.72)], 0.007, IRON, 0.05, 8)
    pipe([(-0.036, 0.105, 0.735), (-0.036, 0.19, 0.725), (0.036, 0.19, 0.725), (0.036, 0.105, 0.735)], 0.007, "MAT_FnRubber", 0.02, 8)
    box((0.07, 0.03, 0.04), (0, 0.155, 0.31), IRON, 0.006)


def violin_body(k=1.0, wood=VARNISH, strings=4):
    """Família del violí: tapes bombades, efes, mànec amb voluta. Cul a z = 0."""
    out = _contour(VIOLIN, 1.0, 3)
    with group((0, 0, 0), (0, 0, 0), k):
        plate(_inset(out, 0.004), -0.016, 0.016, wood, 0.0)
        _arched(out, -0.016, -0.033, wood)
        _arched(out, 0.016, 0.030, wood)
        for s in (-1, 1):
            pipe([(s * 0.026, -0.0325, 0.212), (s * 0.034, -0.0310, 0.206), (s * 0.033, -0.0300, 0.180), (s * 0.044, -0.0265, 0.152), (s * 0.052, -0.0240, 0.146)], 0.0019, SHADOW, 0.012, 5)
            for x, y, z in ((0.027, -0.0325, 0.207), (0.050, -0.0245, 0.152)):
                ball(0.0034, (s * x, y, z), SHADOW, segs=8)
        limb([(0, -0.012, 0.335), (0, -0.018, 0.365), (0, -0.020, 0.45), (0, -0.018, 0.487)], [(0.014, 0.018), (0.0125, 0.010), (0.0115, 0.009), (0.0115, 0.009)], wood, 10, 3, (0, 1, 0), 0.2)
        plate([(0.0205, 0.215), (0.012, 0.487), (-0.012, 0.487), (-0.0205, 0.215)], -0.0435, -0.0275, EBONY, 0.002, (0, 0, 0))
        # Clavillera i voluta
        limb([(0, -0.018, 0.485), (0, -0.012, 0.520), (0, -0.002, 0.555), (0, 0.004, 0.572)], [(0.012, 0.010), (0.0115, 0.011), (0.009, 0.009), (0.007, 0.007)], wood, 8, 3, (0, 1, 0), 0.2)
        pts = [(0, 0.002 - 0.016 * (1 - t * 0.78) * cos(-0.6 + t * 9.4), 0.582 + 0.016 * (1 - t * 0.78) * sin(-0.6 + t * 9.4)) for t in (i / 20 for i in range(21))]
        pipe(pts, 0.0072, wood, 0, 6, 1, taper=0.0045)
        cyl(0.008, 0.020, (0, 0.002, 0.582), wood, (0, pi / 2, 0), 12, 0.002)
        for i, (s, z) in enumerate(((-1, 0.500), (1, 0.511), (-1, 0.527), (1, 0.538))):
            cyl(0.0028, 0.030, (s * 0.016, -0.012 + i * 0.002, z), EBONY, (0, pi / 2, 0), 8)
            limb([(s * 0.030, -0.012 + i * 0.002, z), (s * 0.042, -0.012 + i * 0.002, z)], [(0.0035, 0.008), (0.0025, 0.008)], EBONY, 8, 2, (0, 0, 1), 0.4)
        # Cordal, pont i barbada
        plate([(0.018, 0.112), (0.021, 0.098), (0.009, 0.012), (-0.009, 0.012), (-0.021, 0.098), (-0.018, 0.112)], -0.043, -0.037, EBONY, 0.002)
        ball(0.006, (0, -0.018, -0.003), EBONY, segs=10)
        pipe([(0, -0.022, -0.004), (0, -0.036, 0.010), (0, -0.040, 0.022)], 0.0022, EBONY, 0.006, 6)
        with group((0, -0.033, 0.182)):
            with group((0, 0, 0), (pi / 2, 0, 0)):
                plate([(0.020, 0.0), (0.012, 0.002), (0.012, 0.012), (0.021, 0.022), (0.012, 0.031), (0, 0.033), (-0.012, 0.031), (-0.021, 0.022), (-0.012, 0.012), (-0.012, 0.002), (-0.020, 0.0), (-0.010, -0.003), (0, 0.006), (0.010, -0.003)], -0.002, 0.002, SPRUCE, 0.0005)
        for i in range(strings):
            x = i - 1.5
            pipe([(x * 0.010, -0.043, 0.106), (x * 0.0105, -0.0665 + 0.0012 * abs(x) ** 2, 0.182), (x * 0.005, -0.0445, 0.488)], 0.0006, STEEL, 0, 4, 1)


def bow(w=0.73, thick=1.0):
    """Arquet al llarg de X, de pla."""
    pipe([(-w / 2, 0, 0.012), (-w * 0.1, 0, 0.004), (w * 0.3, 0, 0.004), (w / 2, 0, 0.014)], 0.0042 * thick, MAHOG, 0.3, 7, 6, 0.0030 * thick)
    plate([(w / 2 - 0.012, 0.012), (w / 2 + 0.006, 0.016), (w / 2 + 0.004, -0.010), (w / 2 - 0.006, -0.012)], -0.004 * thick, 0.004 * thick, IVORY, 0.001)
    box((0.045, 0.011 * thick, 0.020), (-w / 2 + 0.060, 0, -0.004), EBONY, 0.002)
    box((w - 0.05, 0.009 * thick, 0.0012), (0.022, 0, -0.0115), "MAT_FnLinen", 0)
    cyl(0.0048 * thick, 0.022, (-w / 2 - 0.008, 0, 0.012), "MAT_RvAluminium", (0, pi / 2, 0), 8)


def violin_case():
    """Violí dins l'estoig obert, amb l'arquet clavat a la tapa."""
    out = [(-0.40, -0.095), (-0.36, -0.125), (-0.10, -0.135), (0.12, -0.105), (0.36, -0.080), (0.405, -0.055), (0.405, 0.055), (0.36, 0.080), (0.12, 0.105), (-0.10, 0.135), (-0.36, 0.125), (-0.40, 0.095)]
    out = smooth_closed(out, 3)

    def shell(depth, mat, lining):
        rows = [[(x * k, y * k, z) for x, y in out] for k, z in ((0.965, 0.0), (0.995, 0.008), (1.0, 0.02), (1.0, depth), (0.965, depth), (0.955, 0.016))]
        o = loft(rows, "Closca", mat)
        L._shade(o, 45)
        add(o)
        rows = [[(x * k, y * k, z) for x, y in out] for k, z in ((0.5, 0.0172), (0.958, 0.0172), (0.963, depth - 0.006), (0.945, depth - 0.004), (0.93, 0.024), (0.5, 0.020))]
        o = loft(rows, "Folre", lining)
        L._shade(o, 60)
        add(o)
    shell(0.078, "MAT_RvLeatherBlack", "MAT_FnVelvetGreen")
    # Tapa oberta enrere, amb l'arquet lligat per dins
    with group((0, 0.126, 0.080), (-1.85, 0, 0)):
        with group((0, -0.126, 0.047), (pi, 0, 0)):
            shell(0.045, "MAT_RvLeatherBlack", "MAT_FnVelvetGreen")
            with group((-0.01, 0.0, 0.036), (0, 0, 0.08)):
                bow(0.70)
            for x in (-0.26, 0.24):
                box((0.024, 0.060, 0.005), (x, 0.0, 0.052), "MAT_FnLeather", 0.002)
                for s in (-1, 1):
                    box((0.024, 0.005, 0.034), (x, s * 0.030, 0.037), "MAT_FnLeather", 0.002)
    for x in (-0.24, 0.0, 0.22):
        cyl(0.005, 0.036, (x, 0.129 - 0.03 * (x > 0.1), 0.080), BRASS, (0, pi / 2, 0), 8)
    with group((-0.325, 0, 0.055), (0, 0, 0)):
        with group((0, 0, 0), (-pi / 2, 0, -pi / 2)):
            violin_body()
    for x in (-0.22, 0.18):
        box((0.030, 0.006, 0.034), (x, -0.128 + 0.034 * (x > 0), 0.066), BRASS, 0.003)
    pipe([(-0.075, -0.135, 0.045), (-0.075, -0.165, 0.045), (0.075, -0.155, 0.045), (0.075, -0.115, 0.045)], 0.007, "MAT_FnLeather", 0.02, 8)
    cushion((0.055, 0.035, 0.022), (0.33, 0.045, 0.040), "MAT_FnGlassAmber", 0, r=0.006, wrinkle=0, n=4)
    pipe([(0.345, -0.04, 0.034), (0.375, -0.02, 0.036), (0.365, 0.01, 0.036), (0.335, 0.0, 0.034), (0.35, -0.03, 0.040)], 0.0012, STEEL, 0.015, 4, 4)


def double_bass():
    """Contrabaix recolzat en un suport de ferro, amb l'arquet al buirac."""
    with group((0, 0.02, 0.13), (-0.17, 0, 0.0)):
        violin_body(3.05, VARNISH)
        cyl(0.009, 0.16, (0, -0.035, -0.055), STEEL, segs=10)
        with group((0.10, -0.150, 0.33), (0, 0, 0)):
            turn([(0, 0), (0.028, 0.0), (0.036, 0.19), (0.030, 0.19), (0, 0.17)], "MAT_FnLeather", segs=12)
            with group((0, 0, 0.27), (0, pi / 2 - 0.04, 0)):
                bow(0.66, 1.6)
    for s in (-1, 1):
        pipe([(s * 0.30, -0.30, 0.012), (s * 0.24, -0.02, 0.012), (s * 0.16, 0.36, 0.012)], 0.012, IRON, 0.1, 8)
        pipe([(s * 0.24, -0.23, 0.17), (s * 0.24, -0.22, 0.10), (s * 0.24, 0.10, 0.10), (s * 0.20, 0.16, 0.012)], 0.012, IRON, 0.04, 8)
        pipe([(s * 0.24, -0.23, 0.165), (s * 0.24, -0.22, 0.10), (s * 0.24, 0.06, 0.10)], 0.017, "MAT_FnRubber", 0.04, 8)
        bar((s * 0.266, -0.14, 0.012), (s * 0.24, -0.14, 0.10), 0.018, 0.018, IRON)
        pipe([(s * 0.16, 0.355, 0.012), (s * 0.05, 0.345, 0.62), (s * 0.17, 0.340, 0.92), (s * 0.19, 0.18, 0.93)], 0.012, IRON, 0.08, 8)
    pipe([(-0.17, 0.36, 0.012), (0.17, 0.36, 0.012)], 0.012, IRON, 0, 8, 1)
    pipe([(-0.10, 0.352, 0.40), (0.10, 0.352, 0.40)], 0.010, IRON, 0, 8, 1)


# --- Vents i percussió --------------------------------------------------------

def accordion():
    """Acordió de piano mig desplegat, amb corretges."""
    W, H = 0.46, 0.20

    def slab_pts(h, d):
        return [(-d, 0), (d, 0), (d, h), (-d, h)]
    # Caixa dreta (tecles) i esquerra (baixos); manxa en ventall entremig
    with group((0.0, 0, 0.0)):
        for s in (-1, 1):
            tilt = 0.17 * s
            with group((s * 0.135, 0, 0.004), (0, tilt, 0)):
                cushion((0.115 if s > 0 else 0.10, 0.20, 0.42), (s * 0.055, 0, 0.21), "MAT_FnRed", 0.0, r=0.028, wrinkle=0, n=6)
                for y in (-0.101, 0.101):
                    plate(smooth_closed([(s * 0.03, 0.08), (s * 0.085, 0.07), (s * 0.085, 0.35), (s * 0.03, 0.34)], 3), y - 0.003, y + 0.003, CHROME, 0.001)
                    for k in range(6):
                        box((0.036, 0.004, 0.007), (s * 0.057, y * 1.030, 0.13 + 0.032 * k), SHADOW, 0.002)
        n = 13
        for i in range(n + 1):
            t = i / n
            a = 0.17 * (2 * t - 1)
            x = 0.13 * (2 * t - 1)
            with group((x, 0, 0.004), (0, a, 0)):
                box((0.0065, 0.184, 0.40), (0, 0, 0.21), "MAT_RvLeatherBlack", 0.002, segs=1)
                if i < n:
                    dz = 0.26 / n * 0.5
                    with group((dz, 0, 0), (0, 0.013, 0)):
                        box((0.013, 0.164, 0.378), (0, 0, 0.21), "MAT_FnFeltRed", 0.001, segs=1)
                for z in (0.012, 0.408):
                    for y in (-0.088, 0.088):
                        box((0.0075, 0.014, 0.014), (0, y, z), CHROME, 0.001, segs=1)
        # Teclat de piano
        with group((0.135, 0, 0.004), (0, 0.17, 0)):
            box((0.030, 0.10, 0.40), (0.126, -0.045, 0.21), "MAT_FnRed", 0.008)
            nk = 18
            for i in range(nk):
                z = 0.022 + 0.0208 * i
                box((0.012, 0.115, 0.0195), (0.147, -0.055, z + 0.01), IVORY, 0.002, segs=1)
                if i % 7 not in (2, 6) and i < nk - 1:
                    box((0.012, 0.070, 0.010), (0.155, -0.030, z + 0.0205), EBONY, 0.002, segs=1)
            for k in range(5):
                box((0.022, 0.012, 0.026), (0.060, -0.106, 0.095 + 0.0) if False else (0.095, 0.106, 0.12 + 0.045 * k), IVORY, 0.003)
        with group((-0.135, 0, 0.004), (0, -0.17, 0)):
            for i in range(10):
                for j in range(5):
                    cyl(0.0052, 0.008, (-0.108, -0.055 + 0.022 * j, 0.075 + 0.028 * i + 0.004 * j), IVORY if (i + j) % 5 else FELT, (0, pi / 2, 0), 8)
            pipe([(-0.095, 0.095, 0.05), (-0.135, 0.085, 0.10), (-0.142, 0.085, 0.31), (-0.095, 0.095, 0.37)], 0.011, "MAT_FnLeather", 0.05, 8)

    def strap(u, v):
        t = u
        a = pi * t
        return 0.165 - 0.02 * sin(a) + 0.035 * (v - 0.5) * cos(a), 0.10 + 0.20 * sin(a) * (0.8 + 0.2 * t), 0.36 - 0.35 * t ** 1.4 + 0.018 * (v - 0.5)
    sheet(strap, 14, 2, 0.006, "MAT_FnLeather", 60)
    F.settle()


def bell(points, r0, r1, mat, flare=2.6, segs=20):
    """Campana amb gruix al final d'un tub: surt de `points[0]` cap a `points[1]`."""
    from mathutils import Vector
    a, b = Vector(points[0]), Vector(points[1])
    h = (b - a).length
    prof = [(r0 + (r1 - r0) * t ** flare, h * t) for t in (i / 9 for i in range(10))]
    inner = [(max(0.001, r - 0.0014), z) for r, z in reversed(prof[3:])]
    turn([(0, 0)] + prof + [(r1 + 0.0015, h + 0.001)] + inner + [(0, inner[-1][1] - 0.01)], mat, segs=segs, angle=60)
    o = F.P[-1]
    o.rotation_mode = "QUATERNION"
    o.rotation_quaternion = (b - a).to_track_quat("Z", "Y")
    o.location = a
    return o


def trumpet_body():
    """Trompeta al llarg de X, campana cap a +X; eix de pistons vertical."""
    q = 0.0058
    pipe([(-0.255, 0, 0.050), (0.10, 0, 0.050), (0.165, 0, 0.050), (0.165, 0, -0.040), (0.10, 0, -0.040), (0.035, 0.0, -0.040)], q, BRASS, 0.044, 8, 6)
    pipe([(0.22, -0.026, 0.050), (0.0, -0.026, 0.050), (-0.165, -0.026, 0.050), (-0.165, -0.026, -0.040), (-0.10, -0.026, -0.040), (-0.035, -0.014, -0.040)], q, BRASS, 0.044, 8, 6)
    bell(((0.10, -0.026, 0.050), (0.265, -0.026, 0.050)), q * 1.15, 0.061, BRASS, 3.4, 24)
    turn([(0, -0.024), (0.012, -0.024), (0.0135, -0.021), (0.008, -0.010), (0.006, 0.0), (0.0065, 0.055), (0, 0.055)], CHROME, (-0.292, 0, 0.050), (0, pi / 2, 0), 14)
    for i in range(3):
        x = -0.026 + 0.026 * i
        cyl(0.0115, 0.116, (x, 0, -0.003), BRASS, segs=14)
        for z in (-0.064, 0.058):
            cyl(0.0125, 0.012, (x, 0, z), CHROME, segs=14, bevel=0.002)
        down = 0.006 if i == 1 else 0.016
        cyl(0.0028, down, (x, 0, 0.064 + down / 2), CHROME, segs=8)
        turn([(0, 0), (0.0088, 0), (0.0092, 0.003), (0.006, 0.005), (0, 0.0045)], IVORY, (x, 0, 0.064 + down), segs=12)
    for a, b in (((0.035, 0.0, 0.050), (0.035, -0.026, 0.050)), ((-0.10, 0, 0.050), (-0.10, -0.026, 0.050)), ((0.10, 0, 0.044), (0.10, 0, -0.034))):
        pipe([a, b], 0.0032, BRASS, 0, 6, 1)
    pipe([(0.026, 0.008, -0.020), (0.026, 0.040, -0.020), (0.026, 0.040, 0.0), (0.026, 0.008, 0.0)], 0.0046, BRASS, 0.010, 7)
    pipe([(-0.026, 0.008, -0.015), (-0.026, 0.055, -0.015), (-0.026, 0.055, 0.005), (-0.026, 0.008, 0.005)], 0.0046, BRASS, 0.010, 7)
    ring(0.011, 0.0022, (0.065, 0.0, 0.062), BRASS, (pi / 2, 0, 0), 12, 5)
    pipe([(-0.055, 0, 0.055), (-0.058, 0, 0.074), (-0.045, 0.004, 0.078)], 0.0025, BRASS, 0.008, 6)


def trumpet():
    """Trompeta ajaguda sobre la taula."""
    with group((0.0, 0, 0.055), (pi / 2 + 0.06, 0, 0.35)):
        trumpet_body()
    F.settle()


def saxophone():
    """Saxo alt al seu suport plegable."""
    with group((0, 0.0, 0.10), (0.16, 0, 0.35)):
        def body(t):
            return 0.010 + 0.021 * t
        pipe([(0.0, 0, 0.66), (0.0, 0, 0.30), (0.0, 0, 0.14)], 0.0125, BRASS, 0, 14, 8, taper=0.027)
        limb([(0, 0, 0.145), (0, -0.005, 0.085), (0, -0.050, 0.035), (0, -0.105, 0.055), (0, -0.130, 0.115), (0, -0.138, 0.18)], [0.0272, 0.030, 0.033, 0.036, 0.040, 0.044], BRASS, 16, 5, (1, 0, 0), 0.05)
        bell(((0, -0.137, 0.17), (0, -0.165, 0.335)), 0.043, 0.082, BRASS, 2.4, 24)
        # Tudell i broquet
        pipe([(0, 0, 0.655), (0, 0, 0.715), (0, -0.05, 0.745), (0, -0.115, 0.728)], 0.0112, BRASS, 0.05, 10, 5, taper=0.0085)
        limb([(0, -0.105, 0.731), (0, -0.140, 0.720), (0, -0.185, 0.698)], [0.0125, 0.0120, (0.0105, 0.004)], EBONY, 10, 3, (1, 0, 0), 0.2)
        ring(0.0130, 0.0025, (0, -0.135, 0.7215), CHROME, (pi / 2 + 0.3, 0, 0), 14, 5)
        for z in (0.655, 0.44, 0.145):
            r = 0.0145 + (0.66 - z) * 0.028
            ring(r, 0.003, (0, 0, z), BRASS, a=16, b=6)
        # Tapes amb sabatilla, barnilles i guarda
        for i in range(9):
            z = 0.60 - 0.050 * i
            r = 0.0125 + (0.66 - z) * 0.0279
            q = 0.0088 + 0.0011 * i
            s = -1 if i % 3 else 1
            with group((0, 0, z), (0, 0, 0.35 * s)):
                cyl(q * 0.86, 0.012, (0, -r - 0.003, 0), "MAT_FnLeather", (pi / 2, 0, 0), 12)
                turn([(0, 0), (q, 0), (q, 0.003), (q * 0.6, 0.0045), (0, 0.004)], BRASS, (0, -r - 0.007, 0), (pi / 2, 0, 0), 14)
                bar((0, -r - 0.009, 0), (0.024, -r + 0.004, 0.0), 0.004, 0.003, BRASS, 0.001)
        for x in (-0.026, 0.026):
            pipe([(x, -0.018, 0.60), (x * 1.25, -0.024, 0.20)], 0.0022, BRASS, 0, 6, 1)
            for z in (0.60, 0.40, 0.20):
                ball(0.0045, (x * (1.25 - 0.62 * (z - 0.20) * 1.0), -0.0205, z), BRASS, segs=8)
        for k, (x, y, z, q) in enumerate(((0.046, -0.120, 0.115, 0.023), (-0.052, -0.150, 0.20, 0.026))):
            s = 1 if x > 0 else -1
            turn([(0, 0), (q, 0), (q, 0.004), (q * 0.5, 0.007), (0, 0.006)], BRASS, (x, y, z), (0, s * pi / 2, 0), 16)
            ring(q * 1.15, 0.0022, (x + s * 0.010, y, z), BRASS, (0, pi / 2, 0), 16, 5)
        pipe([(0, -0.016, 0.36), (0, -0.06, 0.35), (0, -0.115, 0.29)], 0.0035, BRASS, 0.02, 6)
    # Suport
    pipe([(0, 0.045, 0.02), (0, 0.055, 0.22), (0, 0.04, 0.42)], 0.008, IRON, 0.05, 8)
    pipe([(-0.045, -0.12, 0.44), (-0.045, -0.055, 0.42), (0.045, -0.055, 0.42) if False else (0, 0.04, 0.415), (0.045, -0.10, 0.44)], 0.006, "MAT_FnRubber", 0.03, 8)
    pipe([(-0.09, -0.115, 0.17), (-0.06, -0.06, 0.12), (0, 0.045, 0.12), (0.06, -0.02, 0.12), (0.075, -0.075, 0.17)], 0.007, "MAT_FnRubber", 0.03, 8)
    for a in (0.5, 2.6, 4.71):
        pipe([(0, 0.045, 0.11), (0.09 * cos(a), 0.045 + 0.09 * sin(a), 0.085), (0.21 * cos(a), 0.045 + 0.21 * sin(a), 0.010)], 0.007, IRON, 0.03, 8)
        ball(0.011, (0.21 * cos(a), 0.045 + 0.21 * sin(a), 0.011), "MAT_FnRubber", segs=8)
    cyl(0.013, 0.05, (0, 0.045, 0.105), IRON, segs=12)


def _drum(r, h, loc, rot, shell, lugs=8, heads=("MAT_FnLinen", "MAT_FnLinen"), hoops=CHROME, rope=False):
    with group(loc, rot):
        cyl(r, h, (0, 0, 0), shell, segs=36)
        for s, m in zip((-1, 1), heads):
            turn([(0, 0), (r * 0.94, 0), (r + 0.004, -0.010), (r + 0.004, -0.02), (0, -0.02)] if s > 0 else [(0, 0), (r * 0.94, 0), (r + 0.004, 0.010), (r + 0.004, 0.02), (0, 0.02)], m, (0, 0, s * (h / 2 + 0.010)), segs=36)
            hoop([[(q * cos(a), q * sin(a), s * (h / 2 - 0.006) + dz) for q, dz in ((r + 0.002, -0.014), (r + 0.014, -0.014), (r + 0.014, 0.022 if s > 0 else 0.014), (r + 0.006, 0.022 if s > 0 else 0.014))] if s > 0 else
                  [(q * cos(a), q * sin(a), s * (h / 2 - 0.006) + dz) for q, dz in ((r + 0.002, 0.014), (r + 0.014, 0.014), (r + 0.014, -0.022), (r + 0.006, -0.022))] for a in (tau * i / 36 for i in range(36))], hoops)
        if rope:
            return
        for i in range(lugs):
            a = tau * (i + 0.5) / lugs
            c, sn = cos(a), sin(a)
            cyl(0.0032, h, ((r + 0.012) * c, (r + 0.012) * sn, 0), CHROME, segs=6)
            box((0.016, 0.018, min(0.06, h * 0.45)), ((r + 0.008) * c, (r + 0.008) * sn, 0), CHROME, 0.004, (0, 0, a))


def _tripod(x, y, h, r=0.20, turn_=0.0):
    cyl(0.010, h - 0.08, (x, y, 0.08 + (h - 0.08) / 2), CHROME, segs=10)
    cyl(0.013, h * 0.5, (x, y, 0.08 + h * 0.25), CHROME, segs=10)
    for i in range(3):
        a = tau * i / 3 + turn_
        pipe([(x + 0.012 * cos(a), y + 0.012 * sin(a), 0.30), (x + r * cos(a), y + r * sin(a), 0.014)], 0.007, CHROME, 0, 7, 1)
        pipe([(x + 0.012 * cos(a), y + 0.012 * sin(a), 0.10), (x + r * 0.5 * cos(a), y + r * 0.5 * sin(a), 0.155)], 0.004, CHROME, 0, 6, 1)
        ball(0.013, (x + r * cos(a), y + r * sin(a), 0.013), "MAT_FnRubber", segs=8)


def _cymbal(x, y, z, r, tilt):
    with group((x, y, z), tilt):
        turn([(0, 0.012), (r * 0.10, 0.012), (r * 0.17, 0.002), (r * 0.6, -0.008), (r, -0.022), (r, -0.0235), (r * 0.6, -0.0100), (r * 0.17, 0.0), (0, 0.0)], BRASS, segs=36, angle=60)
        turn([(0, 0.012), (0.012, 0.012), (0.012, 0.020), (0.006, 0.022), (0.006, 0.034), (0, 0.035)], IRON, segs=10)


def drum_kit():
    """Bateria de ball: bombo, caixa, tom, timbal, plats, pedal i tamboret. El músic seu a +Y."""
    sp = "MAT_FnRobeRed"
    _drum(0.28, 0.36, (0, -0.10, 0.295), (pi / 2, 0, 0), sp, 8, ("MAT_FnLinen", CREAM), "MAT_FnLacquer")
    for s in (-1, 1):
        pipe([(s * 0.24, -0.22, 0.17), (s * 0.34, -0.27, 0.010)], 0.007, CHROME, 0, 8, 1)
        box((0.05, 0.06, 0.03), (s * 0.262, -0.10, 0.245), CHROME, 0.008)
    disc(0.10, -0.2865, 0.42, GOLD, 0.0, 0.002, 28)
    picture_pts = [(0.075 * (1 if j % 2 == 0 else 0.42) * sin(pi * j / 5), 0.42 + 0.075 * (1 if j % 2 == 0 else 0.42) * cos(pi * j / 5)) for j in range(10)]
    plate(picture_pts, -0.2895, -0.2860, RED)
    _drum(0.165, 0.20, (-0.16, 0.0, 0.76), (-0.42, 0.12, 0), sp, 6)
    _drum(0.205, 0.38, (0.47, 0.30, 0.42), (0, 0, 0), sp, 8)
    for i in range(3):
        a = tau * i / 3 + 0.3
        pipe([(0.47 + 0.222 * cos(a), 0.30 + 0.222 * sin(a), 0.47), (0.47 + 0.222 * cos(a), 0.30 + 0.222 * sin(a), 0.05), (0.47 + 0.235 * cos(a), 0.30 + 0.235 * sin(a), 0.010)], 0.006, CHROME, 0.02, 8)
    pipe([(0, 0.0, 0.57), (0, 0.02, 0.70), (-0.06, 0.02, 0.76)], 0.009, CHROME, 0.03, 8)
    # Caixa clara al trípode
    _drum(0.178, 0.13, (-0.30, 0.42, 0.66), (-0.10, 0.0, 0), CHROME, 8)
    _tripod(-0.30, 0.42, 0.57, 0.21, 0.4)
    for i in range(3):
        a = tau * i / 3 + 0.4
        pipe([(-0.30, 0.42, 0.55), (-0.30 + 0.16 * cos(a), 0.42 + 0.16 * sin(a), 0.578 - 0.012 * sin(a)), (-0.30 + 0.198 * cos(a), 0.42 + 0.198 * sin(a), 0.62 - 0.02 * sin(a))], 0.006, CHROME, 0.02, 7)
    # Plats
    _tripod(-0.62, 0.20, 0.90, 0.22, 0.2)
    _cymbal(-0.62, 0.20, 0.885, 0.175, (0, 0.02, 0))
    with group((-0.62, 0.20, 0.862), (pi, 0.0, 0)):
        turn([(0, 0.012), (0.018, 0.012), (0.03, 0.002), (0.10, -0.008), (0.175, -0.020), (0.175, -0.0215), (0.10, -0.0100), (0.03, 0.0), (0, 0.0)], BRASS, segs=36, angle=60)
    box((0.07, 0.24, 0.012), (-0.62, 0.34, 0.075), IRON, 0.004, (0.30, 0, 0))
    _tripod(0.50, -0.22, 1.16, 0.24, 0.9)
    _cymbal(0.50, -0.22, 1.165, 0.235, (-0.28, -0.22, 0))
    # Pedal del bombo
    box((0.075, 0.26, 0.010), (0, 0.29, 0.055), IRON, 0.004, (0.26, 0, 0))
    box((0.10, 0.30, 0.012), (0, 0.27, 0.008), IRON, 0.003)
    for s in (-1, 1):
        bar((s * 0.05, 0.15, 0.01), (s * 0.05, 0.15, 0.20), 0.014, 0.010, CHROME)
    cyl(0.005, 0.12, (0, 0.15, 0.195), CHROME, (0, pi / 2, 0), 8)
    pipe([(0, 0.15, 0.195), (0, 0.112, 0.31)], 0.004, CHROME, 0, 6, 1)
    ball(0.024, (0, 0.110, 0.315), "MAT_RvPlasterWhite" if False else "MAT_FnLinen", segs=12)
    # Tamboret i baquetes
    turn([(0, 0), (0.15, 0.0), (0.165, 0.02), (0.16, 0.055), (0.13, 0.07), (0, 0.075)], "MAT_FnVinylBlack", (0.02, 0.86, 0.45), segs=28, angle=60)
    _tripod(0.02, 0.86, 0.47, 0.19, 0.0)
    for a in (0.5, 0.75):
        with group((-0.30, 0.42 - 0.03, 0.7475), (-0.10, 0, a)):
            limb([(-0.19, 0, 0.010), (0.12, 0, 0.010), (0.185, 0, 0.010), (0.20, 0, 0.010)], [0.0072, 0.0072, 0.0042, 0.006], SPRUCE, 7, 2)


def procession_drum():
    """Tambor de processó amb cordes en ziga-zaga, corretja, baquetes i drap de vellut."""
    r, h = 0.20, 0.30
    with group((0, 0, 0.012)):
        _drum(r, h, (0, 0, h / 2 + 0.02), (0, 0, 0), BRASS, 0, ("MAT_FnLinen", "MAT_RvBone"), "MAT_FnVelvetPurple" if False else "MAT_FnRobeRed", True)
        n = 10
        for i in range(n):
            a0, a1, a2 = tau * i / n, tau * (i + 0.5) / n, tau * (i + 1) / n
            q = r + 0.016
            pts = []
            for a, b, z, w in ((a0, a1, 0.05, 0.29), (a1, a2, 0.29, 0.05)):
                pts += [(q * cos(a + (b - a) * t), q * sin(a + (b - a) * t), z + (w - z) * t) for t in (0, 0.33, 0.66)]
            pts.append((q * cos(a2), q * sin(a2), 0.05))
            pipe(pts, 0.0038, "MAT_FnLinen", 0.0, 5, 1)
            # Tensor de cuir que ajunta els dos caps
            with group((q * cos(a1), q * sin(a1), 0.215), (0, 0, a1 + pi / 2)):
                box((0.042, 0.014, 0.040), (0, 0, 0), "MAT_FnLeather", 0.005)
        for k, s in enumerate((-1, 1)):
            with group((0.03 * s, -0.02 * s, h + 0.0385), (0, 0, 0.45 * s + 0.2)):
                limb([(-0.19, 0, 0.010 + 0.019 * k), (0.10, 0, 0.010 + 0.004 * k), (0.17, 0, 0.0095 + 0.0 * k), (0.185, 0, 0.0095)], [0.0088, 0.0080, 0.0048, 0.0078], WALNUT, 8, 2)

        def strap(u, v):
            a = 0.3 + u * 2.6
            q = r + 0.03 + 0.16 * sin(pi * u)
            return q * cos(a), q * sin(a), 0.30 * (1 - u) ** 3 + 0.30 * u ** 6 + 0.004 + 0.036 * (v - 0.0) * (abs(cos(pi * u)) * 0.9 + 0.1) + 0.0
        sheet(strap, 22, 2, 0.005, "MAT_FnLinen", 70)
    F.settle()


ASSETS = {
    "RV_SpanishGuitar": (guitar, "Guitarra espanyola tombada, amb una corda trencada", "sobretaula", ["música", "casa", "bar", "campament"]),
    "RV_GuitarOnStand": (guitar_stand, "Guitarra espanyola en suport", "terra", ["música", "casa", "bar", "teatre"]),
    "RV_ViolinCase": (violin_case, "Violí en estoig obert amb arquet", "sobretaula", ["música", "teatre", "mansió"]),
    "RV_DoubleBass": (double_bass, "Contrabaix al seu suport", "terra", ["música", "teatre", "bar", "mansió"]),
    "RV_Accordion": (accordion, "Acordió mig desplegat", "sobretaula", ["música", "bar", "festa", "casa"]),
    "RV_Trumpet": (trumpet, "Trompeta", "sobretaula", ["música", "teatre", "festa"]),
    "RV_SaxophoneStand": (saxophone, "Saxo en suport", "terra", ["música", "teatre", "bar", "mansió"]),
    "RV_DrumKit": (drum_kit, "Bateria de ball amb tamboret (el músic seu a +Y)", "terra", ["música", "teatre", "bar"]),
    "RV_ProcessionDrum": (procession_drum, "Tambor de processó amb baquetes", "terra", ["música", "església", "setmana santa", "festa"]),
}
