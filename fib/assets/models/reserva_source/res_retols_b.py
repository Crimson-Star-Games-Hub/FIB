"""Rètols de botiga i d'edifici: fusta, xapa, ferro forjat, emblemes penjats, plaques de carrer i números."""
import random
from math import cos, pi, sin, tau

import mansion_builder_lib as L
from furn_lib import add, ball, bar, box, cyl, group, pipe, ring, sheet, turn
from pilot_car import loft
from res_retols import _arms
from res_retols_lib import (BERN, BLACK, BRASS, BRONZE, BRUSH, COND, DECO, FACE, FAT, GILL, GILLX, GILT, GOLD, IRON, MILK, PLAY, ROMAN, RUST,
                            SCRIPT, SHADOW, SIGN, SLAB, STEEL, TITLE, TWCEN, ZINC, arc, blade, both, bracket, chain, channel, grow, leaf_strip, letters,
                            oval, rim, rrect, screws, slab, spread, tube)

FAMILY = "retols"
CREAM, WHITE, MAROON, NAVY, FOREST = "MAT_RvPaintCream", "MAT_RvPaintWhite", "MAT_RvPaintMaroon", "MAT_RvPaintNavy", "MAT_RvPaintForest"
WOODEN = [(0.012, -0.004), (0.012, -0.050), (0.000, -0.062), (-0.020, -0.060), (-0.032, -0.046), (-0.040, -0.042), (-0.040, -0.030)]


def board(pts, mat, frame, t=0.036):
    """Tauler amb motllura."""
    slab(pts, -t, t, mat)
    rim(pts, WOODEN, frame, 45)


def ear(x, z, tilt, h=0.40, mat=GILT, y=-0.046):
    """Espiga de blat en relleu."""
    with group((x, y, z), (0, tilt, 0)):
        pipe([(0, 0, 0), (0.012, -0.004, h * 0.45), (0, 0, h * 0.92)], 0.004, mat, 0.10, 6, 4)
        for i in range(6):
            zz = h * (0.50 + 0.075 * i)
            for s in (-1, 1):
                o = turn([(0, 0), (0.012, 0.016), (0.011, 0.034), (0, 0.058)], mat, (s * 0.005, -0.004, zz), (0, s * 0.42, 0), 8, 60)
                o.scale = (1, 0.8, 1)
            pipe([(0, -0.004, zz + 0.03), (0.02 * (1 if i % 2 else -1), -0.006, zz + 0.12)], 0.0014, mat, 0, 4, 1)
        leaf_strip([(0.006, 0, h * 0.10), (0.05, -0.006, h * 0.26), (0.10, -0.003, h * 0.30)], 0.012, mat)


def bakery():
    pts = [(1.15, -0.24), (1.15, 0.12)] + arc(0, 0.12, 1.02, 0.24, 0, 180, 20) + [(-1.15, 0.12), (-1.15, -0.24)]
    
    board(pts, CREAM, "MAT_FnOak")
    channel("PANADERÍA", (0, -0.034, 0.03), "MAT_FnWalnut", SIGN, 0.19, 1.45, 0.026, FAT, 3, 1.04)
    letters("PAN DE LEÑA · BOLLERÍA", (0, -0.034, -0.145), "MAT_FnWalnut", 0.055, 1.35, 0.008, GILL, 2, 1.1)
    for s in (-1, 1):
        ear(s * 0.86, -0.16, s * 0.42, 0.36)
        ear(s * 0.92, -0.17, s * 0.10, 0.32)
    # Pa de pagès tallat, a dalt de tot.
    with group((0, -0.040, 0.215)):
        o = turn([(0, -0.02), (0.10, -0.02), (0.112, 0.0), (0.095, 0.035), (0.05, 0.052), (0, 0.056)], "MAT_RvBread", (0, 0, 0), FACE, 24, 60)
        o.scale = (1.25, 0.72, 1)
        for k in (-1, 0, 1):
            pipe([(k * 0.05 - 0.02, -0.047 + abs(k) * 0.010, -0.045), (k * 0.05, -0.060 + abs(k) * 0.008, 0), (k * 0.05 + 0.02, -0.047 + abs(k) * 0.010, 0.045)], 0.006, CREAM, 0.03, 6, 3)


def bull(mat=GILT, horn="MAT_RvIvory"):
    """Cap de bou en relleu, mirant a -Y; origen al mig del front."""
    secs = [(0.15, 0.00, 0.085, 0.05), (0.135, -0.05, 0.120, 0.075), (0.07, -0.085, 0.128, 0.095), (0.0, -0.105, 0.118, 0.095), (-0.08, -0.125, 0.092, 0.085),
            (-0.16, -0.145, 0.074, 0.076), (-0.215, -0.155, 0.080, 0.074), (-0.25, -0.150, 0.074, 0.062), (-0.272, -0.135, 0.046, 0.036)]
    rows = [[(rx * (abs(cos(a)) ** 0.85) * (1 if cos(a) > 0 else -1), y + ry * sin(a), z) for a in [tau * i / 20 for i in range(20)]] for z, y, rx, ry in secs]
    o = loft(rows, "Bou", mat)
    L._shade(o, 70)
    add(o)
    turn([(0, 0), (0.15, 0), (0.165, 0.012), (0.12, 0.05), (0.09, 0.07), (0, 0.07)], mat, (0, 0, 0.02), FACE, 24, 60)
    for s in (-1, 1):
        pipe([(s * 0.07, -0.05, 0.135), (s * 0.18, -0.055, 0.155), (s * 0.27, -0.075, 0.22), (s * 0.265, -0.11, 0.345)], 0.032, horn, 0.12, 12, 5, 0.004)
        ring(0.033, 0.007, (s * 0.098, -0.052, 0.142), BRASS, (0, pi / 2, 0), 14, 6)
        sheet(lambda u, v, s=s: (s * (0.105 + 0.16 * u), -0.055 - 0.035 * sin(pi * v) * (1 - u) + 0.02 * u, 0.075 - 0.02 * u + (v - 0.5) * 0.095 * (0.35 + sin(pi * min(1, u * 0.9 + 0.12)))), 8, 5, 0.012, mat)
        ball(0.017, (s * 0.092, -0.166, 0.015), "MAT_FnLacquer", (0.75, 0.6, 0.62), 12)
        pipe([(s * 0.066, -0.183, 0.022), (s * 0.090, -0.180, 0.040), (s * 0.114, -0.148, 0.026)], 0.007, mat, 0.02, 6, 3)
        ball(0.016, (s * 0.036, -0.218, -0.212), SHADOW, (0.9, 0.45, 0.65), 10)
    pipe([(-0.034, -0.222, -0.220), (-0.030, -0.235, -0.262), (0.030, -0.235, -0.262), (0.034, -0.222, -0.220)], 0.0055, BRASS, 0.035, 8, 5)
    pipe([(-0.055, -0.200, -0.243), (0, -0.214, -0.250), (0.055, -0.200, -0.243)], 0.003, SHADOW, 0.05, 5, 4)


def butcher():
    """CARNICERÍA: xapa esmaltada granat amb el cap de bou al mig."""
    pts = [(1.45, -0.22), (1.45, 0.22), (0.30, 0.22)] + arc(0, 0.22, 0.30, 0.24, 0, 180, 14)[1:-1] + [(-0.30, 0.22), (-1.45, 0.22), (-1.45, -0.22)]
    slab(pts, -0.045, 0.045, MAROON, 0.004)
    rim(pts, [(0.004, -0.010), (0.004, -0.056), (-0.012, -0.060), (-0.020, -0.044)], CREAM, 40)
    channel("CARNI", (-0.86, -0.043, 0), GILT, CREAM, 0.22, 0.92, 0.028, SLAB, 2, 1.05)
    channel("CERÍA", (0.86, -0.043, 0), GILT, CREAM, 0.22, 0.92, 0.028, SLAB, 2, 1.05)
    with group((0, -0.044, 0.09), (0, 0, 0), 0.92):
        bull()
    screws([(s * 1.41, z) for s in (-1, 1) for z in (-0.18, 0.18)], -0.045, 0.010)


def fish(mat, fin):
    """Peix sencer de perfil, cap a +X; uns 70 cm."""
    secs = [(-0.27, 0.010, 0.030, 0.0), (-0.20, 0.022, 0.045, 0.002), (-0.08, 0.044, 0.090, 0.0), (0.06, 0.056, 0.115, -0.002), (0.17, 0.054, 0.105, -0.002),
            (0.26, 0.043, 0.078, -0.006), (0.325, 0.026, 0.045, -0.012), (0.352, 0.012, 0.022, -0.014)]
    rows = [[(x, ry * cos(a), c + rz * sin(a)) for a in [tau * i / 16 for i in range(16)]] for x, ry, rz, c in secs]
    o = loft(rows, "Peix", mat)
    L._shade(o, 70)
    add(o)
    slab([(-0.255, 0.028), (-0.33, 0.075), (-0.41, 0.135), (-0.385, 0.05), (-0.365, 0.0), (-0.385, -0.05), (-0.41, -0.135), (-0.33, -0.075), (-0.255, -0.028)][::-1], -0.007, 0.014, fin, 0.003)
    slab([(0.13, 0.10), (0.09, 0.165), (0.0, 0.155), (-0.09, 0.115), (-0.12, 0.068), (0.0, 0.09)], -0.005, 0.010, fin, 0.002)
    slab([(-0.02, -0.095), (-0.10, -0.15), (-0.15, -0.105), (-0.14, -0.055)], -0.005, 0.010, fin, 0.002)
    slab([(0.15, -0.02), (0.05, -0.012), (0.035, -0.055), (0.08, -0.065)], -0.067, 0.014, fin, 0.003)
    ring(0.022, 0.005, (0.268, -0.038, 0.018), fin, FACE, 14, 6)
    ball(0.016, (0.268, -0.038, 0.018), "MAT_FnLacquer", (1, 0.6, 1), 10)
    pipe([(0.205, -0.050, 0.075), (0.180, -0.058, 0.0), (0.205, -0.048, -0.075)], 0.005, fin, 0.08, 6, 4)
    pipe([(0.350, -0.012, -0.016), (0.310, -0.032, -0.028)], 0.003, SHADOW, 0, 5, 1)


def fishmonger():
    """PESCADERÍA: tauler blau amb la vora de baix en onades i un peix de zinc."""
    low = [(-1.35 + 2.7 * i / 54, -0.20 - 0.032 * cos(tau * i / 9)) for i in range(55)]
    pts = low + [(1.35, 0.24), (-1.35, 0.24)]
    slab(pts, -0.035, 0.035, "MAT_RvWoodBlue", 0.004)
    tube([(x, z + 0.050) for x, z in low], -0.037, 0.008, CREAM, False, 0, 6, 1)
    box((2.76, 0.075, 0.035), (0, -0.040, 0.252), CREAM, 0.008)
    channel("PESCADERÍA", (0.38, -0.033, 0.045), NAVY, CREAM, 0.23, 1.72, 0.026, GILLX, 2, 1.04)
    with group((-0.92, -0.082, 0.045), (0, -0.10, 0), 1.0):
        fish("MAT_FnZinc", "MAT_RvPaintSky")
    for x in (-1.05, -0.80):
        cyl(0.008, 0.05, (x, -0.050, 0.045), STEEL, FACE, 8)


def barber_pole():
    """Pal de barber de paret: vidre amb espiral vermella i blava, caps cromats i globus."""
    chrome = "MAT_FnChrome"
    y = -0.16
    for z in (-0.30, 0.30):
        turn([(0, -0.002), (0.045, -0.002), (0.045, 0.008), (0.030, 0.016), (0, 0.016)], chrome, (0, 0, z), FACE, 20)
        pipe([(0, -0.01, z), (0, y, z)], 0.013, chrome, 0, 10, 1)
    for s in (-1, 1):
        prof = [(0, 0.215), (0.078, 0.215), (0.084, 0.225), (0.084, 0.250), (0.070, 0.262), (0.074, 0.290), (0.074, 0.312), (0.055, 0.335), (0.030, 0.350), (0, 0.352)]
        turn([(r, z * s) for r, z in prof][::s], chrome, (0, y, 0), segs=28)
    ball(0.062, (0, y, 0.395), "MAT_FnGlobe", (1, 1, 1), 18)
    turn([(0, -0.40), (0.008, -0.395), (0.016, -0.38), (0.012, -0.36), (0.022, -0.345), (0, -0.345)], chrome, (0, y, 0), segs=14)
    cyl(0.058, 0.436, (0, y, 0), "MAT_RvPlasticWhite", segs=28)
    for k, m in enumerate(("MAT_RvPlasticRed", "MAT_RvPlasticBlue") * 2):
        rows = []
        for i in range(25):
            t = i / 24
            a0 = k * pi / 2 + t * tau * 0.75
            rows.append([((r * cos(a0 + d)), y + r * sin(a0 + d), -0.217 + 0.434 * t) for r, d in ((0.0595, 0), (0.0595, 0.18), (0.0595, 0.36), (0.055, 0.36), (0.055, 0.18), (0.055, 0))])
        o = loft(rows, "Espiral", m)
        L._shade(o, 50)
        add(o)
    turn([(0.0745, -0.216), (0.0745, 0.216), (0.072, 0.216), (0.072, -0.216)], "MAT_FnGlassClear", (0, y, 0), segs=28)


def hairdresser():
    """PELUQUERÍA: tauler blanc de cantons escantonats amb tisores i pinta; el pal va a la dreta."""
    c = 0.10
    pts = [(-1.25 + c, -0.22), (0.98 - c, -0.22), (0.98, -0.22 + c), (0.98, 0.22 - c), (0.98 - c, 0.22), (-1.25 + c, 0.22), (-1.25, 0.22 - c), (-1.25, -0.22 + c)]
    board(pts, WHITE, NAVY)
    channel("PELUQUERÍA", (0.13, -0.034, 0.035), "MAT_FnRed", "MAT_FnRed", 0.18, 1.35, 0.022, BERN, 2, 1.18)
    letters("SEÑORAS Y CABALLEROS", (0.13, -0.034, -0.120), NAVY, 0.050, 1.2, 0.007, GILL, 2, 1.15)
    with group((-0.95, -0.044, 0.0), (0, 0.5, 0)):
        for s in (-1, 1):
            with group((0, -0.004 * s, 0), (0, s * 0.17, 0)):
                slab([(-0.012, -0.02), (0.010, -0.02), (0.012, 0.05), (0.002, 0.165), (-0.004, 0.165), (-0.012, 0.05)], -0.003, 0.0065, STEEL, 0.001)
                pipe([(0, 0, -0.015), (s * -0.012, 0, -0.06), (s * 0.002, 0, -0.085)], 0.006, STEEL, 0.03, 8, 3)
                ring(0.032, 0.0065, (s * 0.004, 0, -0.115), STEEL, FACE, 18, 6).scale = (0.8, 1.25, 1)
        cyl(0.007, 0.018, (0, -0.004, 0.0), BRASS, FACE, 10)
    with group((1.14, 0, 0.0), (0, 0, 0), 0.80):
        barber_pole()


def grocery():
    """ULTRAMARINOS: façana de fusta verda amb cornisa, mènsules i lletres daurades."""
    box((3.0, 0.05, 0.50), (0, -0.025, 0), "MAT_RvWoodGreen", 0.004)
    prof = [(0, -0.004), (0, -0.075), (0.020, -0.080), (0.034, -0.115), (0.050, -0.150), (0.066, -0.155), (0.072, -0.172), (0.098, -0.172), (0.106, -0.004)]
    rows = [[(x, y, 0.246 + z) for z, y in prof] for x in (-1.60, 1.60)]
    o = loft(rows, "Cornisa", "MAT_RvWoodGreen")
    L._shade(o, 30)
    add(o)
    box((3.02, 0.075, 0.045), (0, -0.040, -0.262), "MAT_RvWoodGreen", 0.012)
    for s in (-1, 1):
        prof = [(-0.29, -0.050), (-0.27, -0.085), (-0.16, -0.090), (-0.05, -0.082), (0.06, -0.095), (0.15, -0.135), (0.20, -0.158), (0.248, -0.158), (0.248, -0.003), (-0.29, -0.003)]
        rows = [[(s * 1.44 + dx, y, z) for z, y in prof] for dx in (-0.055, 0.055)]
        o = loft(rows, "Mensula", CREAM)
        L._shade(o, 40)
        add(o)
        turn([(0, 0), (0.030, 0), (0.034, 0.010), (0.022, 0.018), (0.016, 0.012), (0, 0.022)], GILT, (s * 1.44, -0.086, -0.11), FACE, 16)
    rim(rrect(2.66, 0.40, 0.03, 3), [(0.006, -0.048), (0.006, -0.058), (-0.006, -0.058), (-0.006, -0.048)], GILT, 40)
    channel("ULTRAMARINOS", (0, -0.048, 0.045), "MAT_FnWalnut", SIGN, 0.19, 2.35, 0.022, ROMAN, 2, 1.08)
    letters("COLONIALES · CONSERVAS · VINOS", (0, -0.048, -0.120), CREAM, 0.055, 1.9, 0.008, GILL, 2, 1.18)


def hardware():
    """FERRETERÍA: lletres de ferro soltes sobre dos passamans, amb serra i clau grossa."""
    for z in (-0.085, 0.085):
        box((2.70, 0.012, 0.030), (0, -0.056, z), IRON, 0.002)
        for x in (-1.25, -0.42, 0.42, 1.25):
            cyl(0.010, 0.052, (x, -0.027, z), IRON, FACE, 10)
            cyl(0.024, 0.006, (x, -0.003, z), IRON, FACE, 14)
    channel("FERRETERÍA", (-0.02, -0.060, 0.0), IRON, "MAT_FnRed", 0.27, 1.95, 0.045, SLAB, 2, 1.06)
    # Clau grossa.
    with group((-1.26, -0.080, 0.02)):
        pipe([(0, 0, 0.16), (0, 0, -0.26)], 0.016, "MAT_RvCastIron", 0, 12, 1)
        ring(0.062, 0.014, (0, 0, 0.215), "MAT_RvCastIron", FACE, 24, 8).scale = (1.15, 0.95, 1)
        for z in (0.15, 0.10):
            ring(0.018, 0.007, (0, 0, z), "MAT_RvCastIron", (0, 0, 0), 16, 6)
        slab([(0.008, -0.24), (0.095, -0.24), (0.095, -0.205), (0.070, -0.205), (0.070, -0.185), (0.095, -0.185), (0.095, -0.145), (0.008, -0.145)], -0.007, 0.014, "MAT_RvCastIron", 0.002)
    # Martell i clau anglesa creuats.
    with group((1.26, -0.082, 0.0), (0, 0.45, 0)):
        pipe([(0, 0, -0.24), (0, 0, 0.19)], 0.014, "MAT_FnOak", 0, 10, 1, 0.011)
        slab([(-0.080, 0.180), (-0.045, 0.172), (0.03, 0.175), (0.075, 0.170), (0.075, 0.225), (0.03, 0.220), (-0.02, 0.222), (-0.075, 0.205)], -0.018, 0.036, "MAT_FnSteel", 0.004)
    with group((1.26, -0.052, 0.0), (0, -0.45, 0)):
        slab([(-0.014, -0.24), (0.014, -0.24), (0.011, 0.13), (0.045, 0.17), (0.045, 0.235), (0.020, 0.245), (0.018, 0.195), (-0.018, 0.195), (-0.020, 0.245), (-0.045, 0.235), (-0.045, 0.17), (-0.011, 0.13)], -0.006, 0.012, STEEL, 0.002)


def boot():
    """Sabata d'home amb cordons: punta cap a +X, sola a z = 0, uns 45 cm."""
    #       x, mig ample, baix, alt, centre y
    secs = [(-0.205, 0.020, 0.060, 0.150), (-0.195, 0.046, 0.044, 0.205), (-0.150, 0.062, 0.036, 0.222), (-0.090, 0.062, 0.034, 0.212), (-0.030, 0.060, 0.030, 0.196),
            (0.030, 0.064, 0.022, 0.158), (0.090, 0.074, 0.017, 0.122), (0.150, 0.080, 0.016, 0.098), (0.205, 0.070, 0.019, 0.082), (0.240, 0.044, 0.026, 0.066), (0.252, 0.016, 0.034, 0.052)]
    rows = [[(x + 0.0, w * (abs(cos(a)) ** 0.75) * (1 if cos(a) > 0 else -1) * (1 - 0.35 * max(0, sin(a))), (lo + hi) / 2 + (hi - lo) / 2 * (abs(sin(a)) ** 0.8) * (1 if sin(a) > 0 else -1)) for a in [tau * i / 20 for i in range(20)]]
            for x, w, lo, hi in secs]
    o = loft(rows, "Sabata", "MAT_RvLeatherOxblood")
    L._shade(o, 65)
    add(o)
    sole = [(-0.215, 0.028), (-0.200, 0.050), (-0.150, 0.066), (-0.08, 0.060), (0.0, 0.056), (0.08, 0.078), (0.16, 0.088), (0.22, 0.072), (0.255, 0.040), (0.266, 0.0)]
    out = sole + [(x, -w) for x, w in sole[-2::-1]]
    add(L.prism_xy(out, 0.012, 0.030, mat_name="MAT_FnLeather", bevel=0.003))
    heel = [q for q in out if q[0] < -0.06]
    add(L.prism_xy([(x * 0.985, y * 0.97) for x, y in heel], -0.022, 0.014, mat_name=BLACK, bevel=0.002))
    mouth = [(-0.115 + a, b) for a, b in oval(0.066, 0.033, 16)]
    add(L.prism_xy(mouth, 0.150, 0.2235, mat_name=SHADOW))
    pipe([(x, y, 0.2235 - max(0, x + 0.10) * 0.12) for x, y in mouth + mouth[:1]], 0.0065, "MAT_FnLeather", 0.01, 6, 1)
    for i in range(4):
        x, z = -0.012 + i * 0.030, 0.192 - i * 0.0195
        pipe([(x, -0.032, z - 0.018), (x + 0.004, 0, z), (x, 0.032, z - 0.018)], 0.0042, CREAM, 0.03, 6, 3)
    for s in (-1, 1):
        pipe([(-0.015, 0, 0.197), (-0.02, s * 0.035, 0.210), (0.0, s * 0.055, 0.188), (0.0, s * 0.020, 0.190)], 0.0035, CREAM, 0.02, 5, 3)
    pipe([(0.105, -0.069, 0.040), (0.128, -0.045, 0.098), (0.130, 0, 0.112), (0.128, 0.045, 0.098), (0.105, 0.069, 0.040)], 0.0035, "MAT_FnLeather", 0.05, 5, 4)


def hang_sign(z_arm, length, dys, z_sign):
    bracket(length, z_arm)
    for y in dys:
        chain(0, y, z_sign, z_arm - 0.006)


def shoemaker():
    """ZAPATERÍA: mènsula de forja amb rètol oval i una sabata penjada a sota."""
    hang_sign(0.36, 0.86, (-0.20, -0.72), 0.232)
    pts = oval(0.39, 0.135, 36)
    with blade(-0.46, 0.115):
        slab(pts, -0.016, 0.032, FOREST, 0.004)

        def face():
            rim(pts, [(0.005, -0.004), (0.005, -0.020), (-0.008, -0.026), (-0.018, -0.018), (-0.018, -0.010)], GILT, 45)
            letters("ZAPATERÍA", (0, -0.0145, 0.0), SIGN, 0.105, 0.60, 0.010, SLAB, 2, 1.0)
        both(face)
        for x in (-0.26, 0.26):
            ring(0.012, 0.003, (x, 0, 0.108), IRON, FACE, 10, 5)
        for x in (-0.175, -0.035):
            chain(x, 0, -0.200 if x < -0.1 else -0.214, -0.118)
        with group((0.0, 0, -0.415), (0, 0.06, 0)):
            boot()


def clock():
    """RELOJERÍA: rellotge de dues cares amb caixa de ferro colat i placa a sota."""
    bracket(0.74, 0.36)
    cyl(0.012, 0.13, (0, -0.42, 0.305), IRON, segs=10)
    with blade(-0.42, 0.0):
        turn([(0.0, -0.075), (0.225, -0.075), (0.245, -0.085), (0.262, -0.070), (0.250, -0.045), (0.262, 0.0), (0.250, 0.045), (0.262, 0.070), (0.245, 0.085), (0.225, 0.075), (0, 0.075)], "MAT_RvCastIron", rot=FACE, segs=40)
        for s in (-1, 1):
            pipe([(s * 0.06, 0, 0.245), (s * 0.10, 0, 0.30), (s * 0.03, 0, 0.315), (0, 0, 0.27)], 0.010, "MAT_RvCastIron", 0.05, 8, 4)
        pts = [(-0.27, -0.29), (0.27, -0.29), (0.31, -0.345), (0.27, -0.40), (-0.27, -0.40), (-0.31, -0.345)]
        slab(pts, -0.014, 0.028, "MAT_RvCastIron", 0.004)
        cyl(0.02, 0.07, (0, 0, -0.265), "MAT_RvCastIron", segs=12)

        def face():
            cyl(0.226, 0.010, (0, -0.0745, 0), "MAT_FnEnamel", FACE, 40)
            for i, n in enumerate(("XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI")):
                a = tau * i / 12
                with group((sin(a) * 0.176, -0.0785, cos(a) * 0.176), (0, a, 0)):
                    letters(n, (0, 0, 0), BLACK, 0.040, 0.066, 0.0030, ROMAN, 1)
            for i in range(60):
                if i % 5 == 0:
                    a = tau * i / 60
                    box((0.006, 0.004, 0.012), (sin(a) * 0.210, -0.0795, cos(a) * 0.210), BLACK, 0.0, (0, a, 0))
            for ln, w, a, y in ((0.105, 0.016, tau * 0.846, -0.0855), (0.158, 0.011, tau * 0.155, -0.0895)):
                with group((0, y, 0), (0, a, 0)):
                    slab([(-w * 0.4, -0.035), (w * 0.4, -0.035), (w * 0.35, ln * 0.55), (w, ln * 0.70), (0, ln), (-w, ln * 0.70), (-w * 0.35, ln * 0.55)], -0.001, 0.0025, BLACK)
            cyl(0.012, 0.016, (0, -0.086, 0), BRASS, FACE, 14)
            letters("RELOJERÍA", (0, -0.0125, -0.345), SIGN, 0.062, 0.44, 0.008, ROMAN, 2, 1.05)
        both(face)


def optician():
    """ÓPTICA: ulleres gegants penjades de la mènsula, amb el nom a sota."""
    bracket(0.98, 0.36)
    for y in (-0.27, -0.77):
        chain(0, y, 0.135, 0.354)
    with blade(-0.52, 0.0):
        for s in (-1, 1):
            pts = arc(s * 0.25, 0, 0.185, 0.145, 0, 337, 26)
            rim(pts, [(0.020, -0.018), (0.020, 0.018), (0.0, 0.024), (-0.008, 0.0), (0.0, -0.024)], "MAT_FnBakelite", 50)
            slab(grow(pts, 0.004), -0.004, 0.008, "MAT_RvGlassBlue")
            pipe([(s * 0.448, 0, 0.055), (s * 0.485, 0.0, 0.060), (s * 0.495, 0.05, 0.060), (s * 0.480, 0.13, 0.055)], 0.013, "MAT_FnBakelite", 0.03, 8, 3)
            cyl(0.005, 0.045, (s * 0.445, 0, 0.055), BRASS, FACE, 8)
        pipe([(-0.075, 0, 0.035), (-0.045, 0, 0.072), (0.045, 0, 0.072), (0.075, 0, 0.035)], 0.016, "MAT_FnBakelite", 0.05, 10, 4)
        for x in (-0.25, 0.25):
            pipe([(x, 0, -0.160), (x, 0, -0.245)], 0.004, IRON, 0, 6, 1)
        pts = rrect(0.80, 0.17, 0.04, 4, 0, -0.325)
        slab(pts, -0.013, 0.026, CREAM, 0.004)

        def face():
            rim(pts, [(0.003, -0.006), (0.003, -0.018), (-0.010, -0.018), (-0.010, -0.010)], NAVY, 40)
            letters("ÓPTICA", (0, -0.0115, -0.33), NAVY, 0.095, 0.62, 0.010, TWCEN, 2, 1.25)
        both(face)


def workshop():
    """TALLER: planxa de zinc doblegada pintada, amb roda dentada i clau."""
    def bent(u, v):
        x, z = (u - 0.5) * 2.3, (v - 0.5) * 0.56
        return (x, -0.045 - 0.012 * max(0, (abs(u - 0.93) < 0.07) * (0.07 - abs(u - 0.93)) / 0.07) * (1 - v) * 3 - 0.004 * sin(u * 9), z)
    sheet(bent, 24, 6, 0.003, "MAT_RvPaintYellow", 30)
    for z in (-0.22, 0.22):
        box((2.24, 0.030, 0.030), (0, -0.022, z), RUST, 0.002)
    for x in (-1.08, -0.4, 0.4, 1.08):
        for z in (-0.22, 0.22):
            turn([(0, -0.009), (0.011, -0.009), (0.011, 0.001), (0.0066, 0.0035), (0, 0.004)], STEEL, (x, bent(x / 2.3 + 0.5, z / 0.56 + 0.5)[1] - 0.0025, z), FACE, 8)
    channel("TALLER", (0.30, -0.032, 0.045), BLACK, BLACK, 0.24, 1.25, 0.032, GILLX, 2, 1.1)
    letters("MOTORES · SOLDADURA · RUEDAS", (0.30, -0.036, -0.155), "MAT_FnRed", 0.050, 1.45, 0.022, COND, 1, 1.15)
    with group((-0.78, -0.052, 0.0)):
        teeth = []
        for i in range(12):
            for da, r in ((-0.17, 0.165), (-0.10, 0.205), (0.10, 0.205), (0.17, 0.165)):
                a = tau * i / 12 + da
                teeth.append((cos(a) * r, sin(a) * r))
        slab(teeth, -0.020, 0.030, "MAT_RvCastIron", 0.003)
        ring(0.125, 0.008, (0, -0.020, 0), "MAT_RvCastIron", FACE, 32, 6)
        cyl(0.045, 0.02, (0, -0.024, 0), RUST, FACE, 18, 0.003)
        with group((0, -0.034, 0), (0, 0.75, 0)):
            slab([(-0.018, -0.25), (0.018, -0.25), (0.015, 0.15), (0.055, 0.19), (0.055, 0.275), (0.026, 0.29), (0.022, 0.225), (-0.022, 0.225), (-0.026, 0.29), (-0.055, 0.275), (-0.055, 0.19), (-0.015, 0.15)], -0.012, 0.014, STEEL, 0.003)


def chemist():
    """FARMACIA: vidre negre déco amb lletres daurades i copa amb serp."""
    pts = rrect(2.5, 0.48, 0.24, 8)
    slab(pts, -0.03, 0.03, "MAT_FnLacquer", 0.003)
    rim(pts, [(0.010, -0.004), (0.010, -0.044), (-0.010, -0.044), (-0.010, -0.025)], BRASS, 40)
    rim(grow(pts, -0.045), [(0.003, -0.028), (0.003, -0.034), (-0.003, -0.034), (-0.003, -0.028)], BRASS, 30)
    channel("FARMACIA", (0.20, -0.028, 0), BRASS, SIGN, 0.22, 1.65, 0.020, DECO, 3, 1.06)
    with group((-0.92, -0.055, -0.165)):
        turn([(0, 0), (0.060, 0), (0.062, 0.010), (0.022, 0.026), (0.011, 0.05), (0.010, 0.15), (0.018, 0.165), (0.055, 0.19), (0.080, 0.235), (0.084, 0.258), (0.076, 0.258), (0.050, 0.215), (0, 0.20)], GILT, segs=24, smooth=0)
        q = [(0.034 * cos(1.0 + i * 0.62), 0.030 * sin(1.0 + i * 0.62), 0.030 + i * 0.0085) for i in range(17)]
        q += [(0.075, -0.035, 0.185), (0.112, -0.03, 0.235), (0.098, -0.025, 0.290), (0.050, -0.022, 0.292)]
        pipe(q, 0.0085, "MAT_RvJade", 0.02, 8, 2)
        ball(0.014, (0.044, -0.022, 0.291), "MAT_RvJade", (1.35, 0.8, 0.7), 10)


def post_office():
    """CORREOS: escut oval esmaltat amb corneta de llautó i banda amb el nom."""
    pts = oval(0.40, 0.46, 40, 0, 0.18)
    slab(pts, -0.035, 0.035, "MAT_RvPaintYellow", 0.004)
    rim(pts, [(0.012, -0.004), (0.012, -0.045), (-0.006, -0.052), (-0.022, -0.040), (-0.022, -0.025)], MAROON, 45)
    with group((0, -0.062, 0.27)):
        ring(0.105, 0.016, (0, 0, 0), BRASS, FACE, 32, 8)
        pipe([(0.0, -0.016, -0.108), (-0.09, -0.012, -0.112), (-0.19, 0, -0.085), (-0.235, 0, -0.045)], 0.016, BRASS, 0.08, 10, 4, 0.009)
        turn([(0, 0), (0.017, 0), (0.009, 0.012), (0, 0.012)], BRASS, (-0.243, 0, -0.038), (0, -0.85, 0), 12)
        rows = []
        for t, r in ((0, 0.016), (0.10, 0.021), (0.17, 0.032), (0.215, 0.052), (0.235, 0.072), (0.232, 0.066), (0.18, 0.028), (0.10, 0.012)):
            rows.append([(0.0 + t * 0.95 + r * sin(a) * 0.32, 0.013 * (1 - t * 4) + r * cos(a), -0.106 + t * 0.32 - r * sin(a) * 0.95) for a in [tau * i / 14 for i in range(14)]])
        o = loft(rows, "Pavello", BRASS)
        L._shade(o, 50)
        add(o)
        pipe([(-0.09, 0.0, 0.055), (-0.02, -0.02, 0.155), (0.06, -0.01, 0.075)], 0.006, "MAT_FnRed", 0.05, 6, 4)
        for s in (-1, 1):
            pipe([(-0.02, -0.018, 0.140), (-0.02 + s * 0.05, -0.02, 0.175), (-0.02 + s * 0.035, -0.02, 0.125), (-0.02, -0.02, 0.138)], 0.005, "MAT_FnRed", 0.02, 6, 3)
    ribbon = [(-0.60, -0.23), (0.60, -0.23), (0.55, -0.125), (0.60, -0.02), (-0.60, -0.02), (-0.55, -0.125)]
    slab(ribbon, -0.058, 0.045, MAROON, 0.004)
    channel("CORREOS", (0, -0.056, -0.125), BRASS, CREAM, 0.125, 0.92, 0.018, ROMAN, 2, 1.12)


def police():
    """POLICÍA: caixa de llum en bandera blava i blanca amb estrella de sis puntes."""
    _arms(0.12, 0.5, 0.10, 0.12)
    _arms(0.12, 0.5, -0.14, 0)
    with blade(-0.50, 0):
        slab(rrect(0.78, 0.46, 0.05, 5), -0.09, 0.18, NAVY, 0.006)

        def face():
            slab(rrect(0.70, 0.38, 0.03, 4), -0.094, 0.008, "MAT_FnGlobe", 0.0)
            rim(rrect(0.70, 0.38, 0.03, 4), [(0.018, -0.088), (0.018, -0.102), (-0.004, -0.102), (-0.004, -0.088)], STEEL, 40)
            letters("POLICÍA", (0, -0.092, -0.095), NAVY, 0.105, 0.60, 0.010, GILLX, 2, 1.05)
            star = [(cos(tau * i / 16 + pi / 2) * (0.085 if i % 2 == 0 else 0.056), 0.075 + sin(tau * i / 16 + pi / 2) * (0.085 if i % 2 == 0 else 0.056)) for i in range(16)]
            slab(star, -0.103, 0.011, NAVY, 0.002)
            cyl(0.030, 0.012, (0, -0.103, 0.075), BRASS, FACE, 18, 0.002)
            for s in (-1, 1):
                for z in (0.045, 0.075, 0.105):
                    box((0.17, 0.010, 0.013), (s * 0.215, -0.096, z), NAVY, 0.0)
        both(face)
        for x in (-0.22, 0.0, 0.22):
            box((0.10, 0.10, 0.010), (x, 0, 0.233), STEEL, 0.002)


def school():
    """ESCUELA: placa de pedra amb frontó corbat, llibre obert i ploma."""
    pts = [(-0.95, -0.27), (0.95, -0.27), (0.95, 0.10)] + arc(0, 0.10, 0.52, 0.30, 0, 180, 16) + [(-0.95, 0.10)]
    stone = "MAT_RvSandstone"
    slab(pts, -0.07, 0.07, stone, 0.006)
    rim(pts, [(0.030, -0.006), (0.030, -0.085), (0.0, -0.100), (-0.020, -0.090), (-0.034, -0.068)], stone, 40)
    letters("ESCUELA", (0, -0.068, -0.045), BRONZE, 0.155, 1.45, 0.018, ROMAN, 2, 1.15)
    letters("NIÑOS Y NIÑAS", (0, -0.068, -0.195), BRONZE, 0.050, 0.9, 0.010, GILL, 2, 1.3)
    with group((0, -0.080, 0.215)):
        for s in (-1, 1):
            sheet(lambda u, v, s=s: (s * 0.19 * u, -0.012 - 0.022 * sin(pi * min(1, u * 1.15)), (v - 0.5) * 0.17 + 0.020 * sin(pi * u * 0.8)), 8, 2, 0.012, "MAT_FnGesso")
            for k in range(4):
                bar((s * 0.035, -0.036 - 0.003, 0.050 - k * 0.028), (s * 0.150, -0.032, 0.055 - k * 0.028), 0.004, 0.005, BRONZE, 0.0)
        pipe([(0, -0.012, -0.095), (0, -0.018, 0.085)], 0.008, "MAT_FnLeather", 0, 8, 1)


def station():
    """ESTACIÓN: tauler esmaltat de dues cares penjat de mènsules de ferro colat."""
    bracket(1.62, 0.34, 0.46, "MAT_RvCastIron")
    for y in (-0.36, -1.30):
        pipe([(0, y, 0.34), (0, y, 0.18)], 0.010, "MAT_RvCastIron", 0, 8, 1)
    with blade(-0.84, 0.0):
        pts = rrect(1.38, 0.36, 0.05, 4)
        slab(pts, -0.018, 0.036, WHITE, 0.0)

        def face():
            rim(pts, [(0.014, -0.004), (0.014, -0.034), (-0.004, -0.040), (-0.018, -0.030), (-0.018, -0.012)], "MAT_RvCastIron", 45)
            rim(grow(pts, -0.038), [(0.006, -0.014), (0.006, -0.0205), (-0.006, -0.0205), (-0.006, -0.014)], NAVY, 30)
            letters("ESTACIÓN", (0, -0.0165, 0.012), NAVY, 0.165, 1.12, 0.008, GILL, 2, 1.1)
            letters("EL RASO", (0, -0.0165, -0.112), "MAT_FnRed", 0.040, 0.5, 0.007, GILL, 2, 1.5)
        both(face)


def market():
    """MERCADO: arc de ferro forjat sobre dos peus amb lletres retallades; va a sobre d'una porta o d'un mur."""
    y = -0.10
    R = 1.42
    a0, a1 = 28, 152
    for r, w in ((R, 0.016), (R - 0.40, 0.016)):
        pipe([(x, y, z) for x, z in arc(0, -0.72, r, r, a0, a1, 24)], w, "MAT_RvCastIron", 0.02, 8, 1)
    for i, c in enumerate("MERCADO"):
        a = (142 - i * 104 / 6) * pi / 180
        r = R - 0.20
        with group((cos(a) * r, y + 0.018, -0.72 + sin(a) * r), (0, pi / 2 - a, 0)):
            channel(c, (0, 0, 0), IRON, SIGN, 0.27, 0.30, 0.036, SLAB, 2)
            for z in (-0.160, 0.160):
                box((0.012, 0.012, 0.080), (0, -0.018, z), IRON, 0.0)
    for s in (-1, 1):
        x0, z0 = cos(a0 * pi / 180) * R * s, -0.72 + sin(a0 * pi / 180) * R
        x1, z1 = cos(a0 * pi / 180) * (R - 0.40) * s, -0.72 + sin(a0 * pi / 180) * (R - 0.40)
        bar((x0, y, z0), (x1, y, z1), 0.03, 0.03, "MAT_RvCastIron")
        bar((s * 1.253, y, z0 + 0.02), (s * 1.253, y, -0.36), 0.05, 0.05, "MAT_RvCastIron")
        for z in (-0.02, -0.28):
            bar((s * 1.253, y, z), (s * 1.253, -0.004, z), 0.03, 0.03, "MAT_RvCastIron")
            box((0.10, 0.010, 0.10), (s * 1.253, -0.005, z), "MAT_RvCastIron", 0.002)
        with group((s * 1.253, y, -0.37)):
            turn([(0, -0.10), (0.014, -0.085), (0.024, -0.055), (0.016, -0.03), (0.034, -0.01), (0.034, 0.012), (0, 0.012)], "MAT_RvCastIron", segs=14)
        q = [(p[1] * s, y, p[2]) for p in spiral_xz(1.07, -0.16, 0.13, 0.02, 1.3, -1.6)]
        pipe(q, 0.009, "MAT_RvCastIron", 0.004, 6, 1)
        bar((s * 1.20, y, -0.16), (s * 1.253, y, -0.16), 0.014, 0.014, "MAT_RvCastIron")
    # Corona: cistell de fruita sobre l'arc.
    with group((0, y, 0.70)):
        turn([(0, 0), (0.10, 0), (0.115, 0.02), (0.150, 0.09), (0.165, 0.10), (0.160, 0.115), (0, 0.115)], GILT, segs=24)
        rng = random.Random(4)
        for i in range(11):
            a = i * 2.4
            r = 0.115 * (1 - i / 14)
            ball(rng.uniform(0.038, 0.050), (cos(a) * r, sin(a) * r, 0.125 + i * 0.010), ("MAT_RvFruitOrange", "MAT_FnLemon", "MAT_RvFlowerRed")[i % 3], (1, 1, rng.uniform(0.9, 1.1)), 10)
        for a in (0.3, 2.2, 3.6, 5.2):
            leaf_strip([(cos(a) * 0.10, sin(a) * 0.10, 0.13), (cos(a) * 0.18, sin(a) * 0.17, 0.165), (cos(a) * 0.23, sin(a) * 0.20, 0.13)], 0.020, "MAT_RvLeafOlive")


def spiral_xz(x, z, r0, r1, a0, turns):
    from res_retols_lib import spiral
    return spiral(x, z, r0, r1, a0, turns, 22)



T = ["carrer", "façana", "botiga"]
E = ["carrer", "façana", "edifici públic"]
W = "paret"
ASSETS = {
    "RV_SignMercado": (market, "MERCADO: arc de ferro forjat amb lletres daurades i cistell de fruita", W, T + ["mercat"]),
    "RV_SignPanaderia": (bakery, "PANADERÍA: tauler crema amb espigues i pa", W, T + ["forn", "menjar"]),
    "RV_SignCarniceria": (butcher, "CARNICERÍA: xapa granat amb cap de bou", W, T + ["carnisseria", "mercat"]),
    "RV_SignPescaderia": (fishmonger, "PESCADERÍA: tauler blau amb onades i peix de zinc", W, T + ["peixateria", "port", "mercat"]),
    "RV_SignPeluqueria": (hairdresser, "PELUQUERÍA amb tisores i pal de barber", W, T + ["barberia"]),
    "RV_BarberPole": (barber_pole, "Pal de barber de paret amb globus", W, T + ["barberia"]),
    "RV_SignUltramarinos": (grocery, "ULTRAMARINOS: façana de fusta verda amb cornisa i mènsules", W, T + ["colmado", "menjar"]),
    "RV_SignFerreteria": (hardware, "FERRETERÍA: lletres de ferro amb clau, martell i clau fixa", W, T + ["ferreteria", "taller"]),
    "RV_SignZapateria": (shoemaker, "ZAPATERÍA: mènsula de forja amb oval i sabata penjada", W, T + ["sabateria"]),
    "RV_SignRelojeria": (clock, "RELOJERÍA: rellotge de dues cares en mènsula", W, T + ["rellotgeria", "plaça"]),
    "RV_SignOptica": (optician, "ÓPTICA: ulleres gegants penjades d'una mènsula", W, T + ["òptica"]),
    "RV_SignTaller": (workshop, "TALLER: planxa groga amb roda dentada i clau", W, T + ["taller", "garatge", "indústria"]),
    "RV_SignFarmacia": (chemist, "FARMACIA: vidre negre déco amb copa i serp", W, T + ["farmàcia", "déco"]),
    "RV_SignCorreos": (post_office, "CORREOS: escut oval amb corneta de llautó", W, E + ["correus"]),
    "RV_SignPolicia": (police, "POLICÍA: caixa de llum en bandera", W, E + ["policia"]),
    "RV_SignEscuela": (school, "ESCUELA: placa de pedra amb llibre obert", W, E + ["escola"]),
    "RV_SignEstacion": (station, "ESTACIÓN: tauler esmaltat de dues cares en mènsula", W, E + ["estació", "ferrocarril"]),
}
