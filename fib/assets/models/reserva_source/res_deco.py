"""Mobles art déco de la reserva: bar, seients, taules, biombo, miralls i consoles."""
from math import cos, pi, sin, tau

from furn_lib import bar, ball, box, caster, cushion, cyl, group, pipe, ring, sheet
from mathutils import Vector
from res_deco_lib import (turn, ALA, BAKE, BURL, CHR, EB, G, GA, GC, GG, GS, IVORY, LAC, M, MAH, MG, MIR, PAPER, VB, VG, VK, VR, VY, W, arc, arc_band, coupe, fan,
                          foot, rays, reeded, shaker, slab, spirits, tumbler, xy, xz)

FAMILY = "artdeco"
DISC = (pi / 2, 0, 0)


def cocktail_cabinet():
    """Moble bar obert: interior de mirall amb llum, ampolles i copes a les portes."""
    slab(1.12, 0.40, 0.0, 0.075, LAC, 0.10)
    slab(1.30, 0.46, 0.07, 0.80, EB, 0.13, 0.006, corners=(1, 1, 0, 0))
    for z in (0.115, 0.140, 0.735):
        slab(1.308, 0.468, z, z + 0.009, G, 0.134, 0.002, corners=(1, 1, 0, 0))
    for s in (-1, 1):
        box((0.492, 0.020, 0.545), (s * 0.249, -0.232, 0.4375), BURL, 0.005)
        # Mig sol a cada porta: tancades fan un disc
        arc_band(s * 0.008, 0.4375, 0.0, 0.150, -pi / 2 if s > 0 else pi / 2, pi / 2 if s > 0 else 3 * pi / 2, -0.247, -0.240, LAC, 18)
        arc_band(s * 0.010, 0.4375, 0.128, 0.142, -pi / 2 if s > 0 else pi / 2, pi / 2 if s > 0 else 3 * pi / 2, -0.252, -0.244, G, 18)
        a0 = -pi / 2 + 0.14 if s > 0 else pi / 2 + 0.14
        rays(s * 0.012, 0.4375, -0.246, 0.035, (0.122, 0.095), 9, 0.016, 0.007, G, a0, a0 + pi - 0.28)
        pipe([(s * 0.022, -0.244, 0.33), (s * 0.022, -0.272, 0.35), (s * 0.022, -0.272, 0.525), (s * 0.022, -0.244, 0.545)], 0.006, G, 0.015, 8, 3)
        for k in range(3):
            box((0.007, 0.010, 0.545), (s * (0.535 + 0.022 * k), -0.2305 + 0.002 * k, 0.4375), G, 0.002)
    slab(1.36, 0.50, 0.802, 0.835, LAC, 0.15, 0.010, corners=(1, 1, 0, 0))
    slab(1.352, 0.492, 0.796, 0.804, G, 0.146, 0.002, corners=(1, 1, 0, 0))
    # Cos alt obert
    box((1.10, 0.022, 0.64), (0, 0.215, 1.150), EB, 0.003)
    box((1.052, 0.006, 0.585), (0, 0.202, 1.140), MIR, 0.0)
    for x in (-0.35, 0, 0.35):
        box((0.006, 0.006, 0.579), (x, 0.1985, 1.140), G, 0.001)
    for s in (-1, 1):
        box((0.028, 0.385, 0.64), (s * 0.538, 0.024, 1.150), EB, 0.004)
        box((0.007, 0.007, 0.62), (s * 0.538, -0.170, 1.150), G, 0.002)
    for w, d, z0, z1 in ((1.16, 0.44, 1.468, 1.515), (0.86, 0.38, 1.512, 1.555), (0.56, 0.32, 1.552, 1.592)):
        slab(w, d, z0, z1, LAC, 0.06, 0.006, (0, 0.01), corners=(1, 1, 0, 0))
        slab(w + 0.005, d + 0.005, z0 + 0.007, z0 + 0.014, G, 0.062, 0.001, (0, 0.01), corners=(1, 1, 0, 0))
    arc_band(0, 1.588, 0.0, 0.175, 0, pi, -0.10, -0.060, LAC, 24)
    fan(0, 1.592, 0.165, -0.0985, GG, 11, 0.012)
    box((0.96, 0.030, 0.018), (0, -0.05, 1.459), ALA, 0.005)
    # Prestatge de vidre, ampolles i copes
    box((1.046, 0.20, 0.008), (0, 0.092, 1.155), GC, 0.002)
    box((1.046, 0.007, 0.012), (0, -0.010, 1.155), G, 0.002)
    for i, (x, k) in enumerate(((-0.44, 0), (-0.33, 1), (-0.22, 2), (-0.08, 5), (0.33, 4), (0.44, 3))):
        spirits(x, 0.10 + 0.02 * (i % 2), 0.8345, k)
    for i in range(6):
        coupe(-0.44 + 0.115 * i, 0.11 - 0.05 * (i % 2), 1.1585, 0.95)
    for i, k in enumerate((2, 1, 5)):
        spirits(0.27 + 0.10 * i, 0.105, 1.1585, k, 0.9)
    shaker(0.09, 0.0, 0.8345)
    tumbler(0.20, -0.08, 0.8345)
    tumbler(-0.13, -0.13, 0.8345, drink=None)
    # Portes de dalt obertes, amb guies per a gots
    for s in (-1, 1):
        with group((s * 0.556, -0.172, 1.15), (0, 0, s * 1.93)):
            box((0.535, 0.026, 0.625), (-s * 0.270, 0, 0), BURL, 0.005)
            for k in range(3):
                box((0.44 - 0.12 * k, 0.006, 0.008), (-s * 0.27, -0.0145, -0.20 + 0.05 * k), G, 0.002)
            box((0.455, 0.006, 0.545), (-s * 0.270, 0.0135, 0), MIR, 0.0)
            for z in (-0.245, 0.02):
                box((0.455, 0.080, 0.009), (-s * 0.270, 0.052, z), EB, 0.002)
                pipe([(-s * 0.05, 0.018, z + 0.055), (-s * 0.05, 0.088, z + 0.055), (-s * 0.49, 0.088, z + 0.055), (-s * 0.49, 0.018, z + 0.055)], 0.0035, G, 0.02, 6, 3)
                for i in range(4):
                    tumbler(-s * (0.11 + 0.105 * i), 0.052, z + 0.0043, 0.86, None)
            for z in (-0.24, 0.24):
                cyl(0.007, 0.07, (0.001 * s, -0.004, z), G, segs=10)


def bar_cart():
    """Carret de begudes: dos cèrcols daurats que porten dos vidres fumats."""
    R, zc, yy = 0.40, 0.515, 0.215
    for y in (-yy, yy):
        ring(R, 0.0115, (0, y, zc), GG, (pi / 2, 0, 0), a=56, b=10)
    for z, half in ((zc + 0.165, 0.3643), (zc - 0.235, 0.3237)):
        box((half * 2 - 0.012, yy * 2 - 0.004, 0.010), (0, 0, z), GS, 0.003)
        for s in (-1, 1):
            cyl(0.0085, yy * 2, (s * half, 0, z), GG, (pi / 2, 0, 0), 12)
            box((half * 2, 0.010, 0.022), (0, s * (yy - 0.001), z), GG, 0.003)
    for s in (-1, 1):
        z = zc + 0.165
        pipe([(s * 0.355, -yy, z + 0.02), (s * 0.44, -yy, z + 0.10), (s * 0.44, yy, z + 0.10), (s * 0.355, yy, z + 0.02)], 0.009, GG, 0.05, 10, 4)
        for y in (-yy, yy):
            caster(s * 0.235, y, 0.048, zc - (R * R - 0.235 ** 2) ** 0.5, 0.4 * s + y, GG)

    cyl(0.013, 0.24, (0.44, 0, zc + 0.265), EB, (pi / 2, 0, 0), 14)
    zt, zb = zc + 0.1705, zc - 0.2297
    spirits(-0.27, 0.09, zt, 1)
    spirits(-0.17, 0.12, zt, 3)
    spirits(-0.28, -0.03, zt, 5)
    # Cubell de gel amb una ampolla
    with group((0.02, 0.05, zt)):
        turn([(0.0, 0), (0.060, 0), (0.064, 0.006), (0.085, 0.16), (0.089, 0.165), (0.085, 0.170), (0.080, 0.165), (0.060, 0.03), (0, 0.03)], CHR, segs=28)
        for a in (0, pi):
            ring(0.020, 0.0035, (0.092 * cos(a), 0, 0.125), G, (0, pi / 2, 0), a=14, b=6)
        turn([(0, 0.125), (0.078, 0.128), (0.06, 0.146), (0.03, 0.140), (0, 0.150)], GC, segs=9, angle=15)
        with group((0.015, 0, 0.035), (0.10, 0.26, 0)):
            spirits(0, 0, 0, 4, 0.95)
    shaker(0.20, 0.10, zt)
    for x, y, q in ((0.16, -0.07, GA), (0.27, 0.0, None), (0.05, -0.12, GA), (-0.08, -0.10, None)):
        coupe(x, y, zt, 1.0, q)
    for i, (x, k) in enumerate(((-0.22, 0), (-0.12, 4), (-0.02, 0))):
        spirits(x, 0.06 - 0.05 * (i % 2), zb, k)
    for i in range(5):
        a = tau * i / 5
        tumbler(0.17 + 0.052 * cos(a), 0.052 * sin(a), zb + 0.007, 0.9, None)
    turn([(0, 0), (0.115, 0), (0.122, 0.007), (0.119, 0.008), (0.112, 0.003), (0, 0.003)], CHR, (0.17, 0, zb + 0.0005), segs=28)
    # Tovalló penjat de la nansa
    sheet(lambda u, v: (-0.44 + 0.014 * cos(pi * (v * 2 - 0.5)) if 0.4 < v < 0.6 else -0.44 + (-0.014 if v < 0.5 else 0.014) - 0.006 * sin(u * 9 + v * 3),
                        -0.12 + 0.17 * u, zc + 0.265 + 0.013 * (1 if 0.4 < v < 0.6 else 0) - abs(v - 0.5) * (0.44 if v < 0.5 else 0.34)), 8, 14, 0.003, "MAT_FnLinen")


def chaise():
    """Chaise longue amb respatller de canals que s'enrotlla i base de lacat."""
    slab(1.62, 0.62, 0.075, 0.150, LAC, 0.20, 0.010, (0.08, 0))
    slab(1.628, 0.628, 0.108, 0.120, GG, 0.204, 0.002, (0.08, 0))
    for x in (-0.55, 0.70):
        for y in (-0.21, 0.21):
            turn([(0, 0), (0.026, 0), (0.034, 0.012), (0.034, 0.028), (0.022, 0.042), (0.030, 0.056), (0.030, 0.085), (0, 0.085)], G, (x, y, 0), segs=16)
    cushion((1.56, 0.66, 0.15), (0.12, 0, 0.215), VG, 0.0, r=0.07, wrinkle=0.0015, n=16)
    cushion((1.36, 0.63, 0.13), (0.20, 0, 0.335), VG, 0.30, r=0.055, wrinkle=0.0035, n=16, piping=VY, sag=0.014)
    # Respatller: rotllos horitzontals sobre una corba
    curve = [(-0.44, 0.33), (-0.505, 0.425), (-0.575, 0.515), (-0.655, 0.600), (-0.745, 0.670), (-0.845, 0.700)]
    for i, (x, z) in enumerate(curve):
        a, b = curve[max(0, i - 1)], curve[min(len(curve) - 1, i + 1)]
        with group((x, 0, z), (0, -(pi / 2 + 0.0) + 0.0, 0)):
            pass
        r = 0.066 - 0.003 * i
        cushion((r * 2, 0.64 - 0.004 * i, r * 2), (x, 0, z), VG, 0.0, r=r * 0.98, wrinkle=0.001, n=8, rot=(0, 0.6 + 0.08 * i, 0))
        _ = (a, b)
    # Costats de lacat que segueixen la corba, amb voluta de llautó
    for s in (-1, 1):
        y = s * 0.322
        out = [(-0.30, 0.16), (-0.35, 0.30), (-0.42, 0.42), (-0.49, 0.51), (-0.57, 0.595), (-0.66, 0.665), (-0.76, 0.722), (-0.86, 0.745), (-0.905, 0.71), (-0.90, 0.66),
               (-0.84, 0.635), (-0.76, 0.60), (-0.69, 0.53), (-0.63, 0.44), (-0.60, 0.33), (-0.62, 0.16)]
        xz(out, min(y, y + s * 0.026), max(y, y + s * 0.026), LAC, 0.004)
        for k, r in enumerate((0.036, 0.022)):
            turn([(0, 0), (r, 0), (r * 0.9, 0.006), (0, 0.008)], (GG, LAC)[k], (-0.848, y + s * (0.0255 + 0.0055 * k), 0.692), (-s * pi / 2, 0, 0), segs=20)
        pipe([(x + 0.012, y + s * 0.027, z - 0.018) for x, z in out[1:8]], 0.0035, GG, 0.02, 6, 2)
    # Braç llarg esglaonat del costat de la paret
    for i in range(7):
        x = -0.27 + 0.105 * i
        h = 0.42 - 0.045 * i
        cushion((0.110, 0.12, h), (x, 0.300, 0.19 + h / 2), VG, 0.0, r=0.052, wrinkle=0.0008, n=6)
    with group((-0.40, -0.02, 0.475), (pi / 2, 0, pi / 2)):
        pass
    with group((-0.36, -0.03, 0.545), (0, 0.85, 0)):
        turn([(0, -0.24), (0.045, -0.238), (0.075, -0.20), (0.080, 0), (0.075, 0.20), (0.045, 0.238), (0, 0.24)], VY, (0, 0, 0), (pi / 2, 0, 0), segs=20, smooth=2)
        for s in (-1, 1):
            ball(0.012, (0, s * 0.243, 0), GG, segs=10)


def curule_bench():
    """Banqueta curul: arcs de llautó creuats i coixí amb corrons als caps."""
    for x in (-0.36, 0.36):
        with group((x, 0, 0), (0, 0, pi / 2)):
            for s, dy in ((1, -0.012), (-1, 0.012)):
                # Dos semicercles oposats: un puja i l'altre baixa
                c = 0.02 if s > 0 else 0.43
                pts = [(0.205 * cos(a), dy, c + s * 0.225 * sin(a)) for a in [pi * k / 12 for k in range(13)]]
                pipe(pts, 0.014, GG, 0.0, 10, 1)
            turn([(0, -0.03), (0.034, -0.03), (0.040, -0.02), (0.040, 0.02), (0.034, 0.03), (0, 0.03)], G, (0, 0, 0.225), DISC, segs=20)
            for q in (-1, 1):
                turn([(0, 0), (0.022, 0), (0.026, 0.006), (0.022, 0.026), (0, 0.028)], LAC, (q * 0.205, -0.012, 0), segs=16)
    cyl(0.010, 0.74, (0, 0, 0.225), GG, (0, pi / 2, 0), 12)
    ball(0.028, (0, 0, 0.225), G, segs=14)
    slab(0.92, 0.42, 0.415, 0.455, LAC, 0.03, 0.006)
    slab(0.926, 0.426, 0.430, 0.439, GG, 0.032, 0.002)
    cushion((0.90, 0.41, 0.11), (0, 0, 0.5125), VR, 0.28, r=0.045, wrinkle=0.003, n=14, piping=VY, sag=0.010)
    for s in (-1, 1):
        turn([(0, -0.222), (0.045, -0.222), (0.062, -0.205), (0.064, 0), (0.062, 0.205), (0.045, 0.222), (0, 0.222)], VR, (s * 0.445, 0, 0.545), DISC, segs=20)
        for q in (-1, 1):
            turn([(0, 0), (0.040, 0), (0.036, 0.007), (0.014, 0.009), (0.010, 0.016), (0, 0.018)], GG, (s * 0.445, q * 0.2215, 0.545), (-q * pi / 2, 0, 0), segs=20)


def bar_stool():
    """Tamboret de bar amb respatller curt de canals i anella per als peus."""
    turn([(0, 0), (0.215, 0), (0.220, 0.006), (0.220, 0.020), (0.180, 0.026), (0.178, 0.042), (0.130, 0.048), (0.128, 0.066), (0.050, 0.074), (0.046, 0.10), (0, 0.10)], LAC, segs=36, angle=30)
    for r, z in ((0.2205, 0.0225), (0.1795, 0.044), (0.129, 0.068)):
        ring(r - 0.004, 0.0045, (0, 0, z), GG, a=36, b=6)
    reeded(0.030, 0.09, 0.62, 10, GG)
    for z in (0.12, 0.36, 0.60):
        turn([(0, -0.012), (0.042, -0.010), (0.046, 0), (0.042, 0.010), (0, 0.012)], G, (0, 0, z), segs=20)
    ring(0.175, 0.011, (0, 0, 0.255), GG, a=36, b=8)
    for k in range(3):
        a = tau * k / 3 + pi / 6
        pipe([(0.03 * cos(a), 0.03 * sin(a), 0.36), (0.12 * cos(a), 0.12 * sin(a), 0.33), (0.175 * cos(a), 0.175 * sin(a), 0.255)], 0.007, GG, 0.05, 8, 4)
    turn([(0, 0.615), (0.10, 0.615), (0.185, 0.645), (0.190, 0.668), (0, 0.668)], LAC, segs=36)
    ring(0.189, 0.005, (0, 0, 0.664), GG, a=36, b=6)
    turn([(0, 0.665), (0.180, 0.665), (0.200, 0.682), (0.203, 0.715), (0.190, 0.742), (0.13, 0.756), (0, 0.750)], VK, segs=36, smooth=2, angle=80)
    ring(0.2015, 0.0045, (0, 0, 0.7225), VY, a=36, b=6)
    for i in range(9):
        a = pi / 2 + (i - 4) * 0.27
        h = 0.27 - 0.045 * (abs(i - 4) / 4) ** 2 * 4 * 0.6
        with group((0.180 * cos(a), 0.180 * sin(a), 0.70), (0.10 * sin(a) * -1, 0.10 * cos(a), a - pi / 2)):
            cushion((0.056, 0.052, h), (0, 0, h / 2), VK, 0.0, r=0.025, wrinkle=0.0006, n=5)
    band = [(0.212 * cos(pi / 2 + t * 1.20), 0.212 * sin(pi / 2 + t * 1.20), 0.775) for t in [k / 7 - 1 for k in range(15)]]
    pipe(band, 0.006, GG, 0.0, 8, 1)


def marble_table():
    """Taula rodona de marbre negre sobre quatre aletes i tambor de canyes."""
    turn([(0, 0), (0.33, 0), (0.335, 0.008), (0.335, 0.035), (0.29, 0.043), (0.288, 0.070), (0.24, 0.078), (0, 0.078)], M, segs=48, angle=30)
    ring(0.331, 0.005, (0, 0, 0.039), GG, a=48, b=6)
    ring(0.284, 0.005, (0, 0, 0.074), GG, a=48, b=6)
    reeded(0.075, 0.07, 0.68, 18, EB)
    for z in (0.10, 0.655):
        ring(0.084, 0.007, (0, 0, z), GG, a=32, b=8)
    prof = [(0.07, 0.076), (0.225, 0.076), (0.19, 0.13), (0.150, 0.22), (0.135, 0.34), (0.150, 0.46), (0.21, 0.57), (0.33, 0.655), (0.42, 0.690), (0.07, 0.690)]
    for k in range(4):
        with group((0, 0, 0), (0, 0, pi / 4 + k * pi / 2)):
            xz(prof, -0.021, 0.021, LAC, 0.004)
            pipe([(x + 0.002, 0, z) for x, z in prof[1:9]], 0.0065, GG, 0.05, 8, 2)
    turn([(0, 0.688), (0.44, 0.688), (0.45, 0.692), (0.45, 0.706), (0, 0.706)], EB, segs=48)
    turn([(0, 0.704), (0.535, 0.704), (0.550, 0.712), (0.550, 0.730), (0.540, 0.740), (0, 0.740)], M, segs=56, angle=30)
    ring(0.5505, 0.0045, (0, 0, 0.721), GG, a=56, b=6)
    # Estrella de llautó encastada al sobre
    for r in (0.445, 0.468):
        turn([(r - 0.004, 0), (r, 0), (r, 0.0022), (r - 0.004, 0.0022), (r - 0.004, 0)], GG, (0, 0, 0.7395), segs=56)
    for k in range(12):
        a = tau * k / 12
        r1 = 0.44 if k % 2 == 0 else 0.30
        u, v = (cos(a), sin(a)), (-sin(a), cos(a))
        q = [(0.07, -0.0), (0.07 + (r1 - 0.07) * 0.18, -0.016), (r1, 0), (0.07 + (r1 - 0.07) * 0.18, 0.016)]
        xy([(p * u[0] + w * v[0], p * u[1] + w * v[1]) for p, w in q], 0.7385, 0.7417, GG)


def smoker_table():
    """Tauleta de fumador: tres plats en un arc daurat, amb cigarrera, encenedor i cendrer."""
    turn([(0, 0), (0.17, 0), (0.175, 0.006), (0.175, 0.022), (0.14, 0.028), (0.135, 0.045), (0, 0.045)], LAC, segs=36, angle=30)
    ring(0.1725, 0.004, (0, 0, 0.0255), GG, a=36, b=6)
    for s in (-1, 1):
        for y in (-0.030, 0.030):
            pipe([(0, y, 0.040), (s * 0.10, y, 0.055), (s * 0.215, y, 0.20), (s * 0.215, y, 0.62), (s * 0.12, y, 0.735), (0, y, 0.745)], 0.0085, GG, 0.10, 10, 6)
    for z, r in ((0.235, 0.205), (0.515, 0.225)):
        turn([(0, 0), (r - 0.008, 0), (r, 0.004), (r, 0.018), (r - 0.012, 0.018), (r - 0.016, 0.012), (0, 0.012)], BURL, (0, 0, z), segs=40, angle=30)
        ring(r - 0.004, 0.005, (0, 0, z + 0.018), GG, a=40, b=6)
        for s in (-1, 1):
            box((0.018, 0.080, 0.012), (s * (0.207), 0, z - 0.004), GG, 0.003)
    turn([(0, 0), (0.030, 0), (0.024, 0.008), (0.012, 0.012), (0.016, 0.03), (0, 0.045)], G, (0, 0, 0.745), segs=16)
    zt = 0.5275
    with group((-0.075, 0.055, zt), (0, 0, 0.25)):
        box((0.17, 0.10, 0.050), (0, 0, 0.025), MAH, 0.004)
        for x in (-0.05, 0.0, 0.05):
            box((0.006, 0.103, 0.044), (x, 0, 0.025), GG, 0.001)
        with group((0, 0.050, 0.051), (0.95, 0, 0)):
            box((0.17, 0.10, 0.012), (0, -0.050, 0.006), MAH, 0.003)
        for i in range(5):
            cyl(0.0075, 0.082, (-0.055 + 0.0275 * i, 0, 0.0535), "MAT_FnBookTan", DISC, 10)
    turn([(0, 0), (0.055, 0), (0.060, 0.010), (0.060, 0.030), (0.052, 0.032), (0.044, 0.016), (0, 0.013)], "MAT_RvJade", (0.10, -0.06, zt), segs=24)
    with group((0.10, -0.06, zt + 0.030), (0, 0.16, 0.6)):
        cyl(0.0065, 0.075, (0.045, 0, 0.006), "MAT_FnBookTan", (0, pi / 2, 0), 10)
        cyl(0.0066, 0.010, (0.006, 0, 0.006), "MAT_RvAsh", (0, pi / 2, 0), 10)
    turn([(0, 0), (0.026, 0), (0.028, 0.004), (0.020, 0.012), (0.032, 0.035), (0.030, 0.055), (0.014, 0.066), (0.014, 0.078), (0, 0.080)], CHR, (0.045, 0.115, zt), segs=18)
    cushion((0.16, 0.11, 0.022), (-0.03, 0.01, 0.2585), "MAT_FnBookRed", 0.0, r=0.004, wrinkle=0.0, n=4, rot=(0, 0, 0.4))
    cushion((0.15, 0.105, 0.018), (-0.02, 0.015, 0.2795), "MAT_FnBookGreen", 0.0, r=0.004, wrinkle=0.0, n=4, rot=(0, 0, 0.75))


def _panel(h, k):
    """Full de biombo de 0,56 m amb ventalls encavalcats."""
    w = 0.56
    top = [(-w / 2, 0.06), (w / 2, 0.06), (w / 2, h - 0.12), (w / 2 - 0.09, h - 0.12), (w / 2 - 0.09, h - 0.05), (w / 2 - 0.18, h - 0.05), (w / 2 - 0.18, h),
           (-w / 2 + 0.18, h), (-w / 2 + 0.18, h - 0.05), (-w / 2 + 0.09, h - 0.05), (-w / 2 + 0.09, h - 0.12), (-w / 2, h - 0.12)]
    xz(top, -0.014, 0.014, LAC, 0.003)
    edge = top[2:] + top[:1]
    for a, b in zip(edge, edge[1:]):
        e = Vector((b[0] - a[0], 0, b[1] - a[1])).normalized() * 0.004
        bar(Vector((a[0], 0, a[1])) - e, Vector((b[0], 0, b[1])) + e, 0.012, 0.038, GG, 0.003)
    bar((w / 2, 0, 0.055), (w / 2, 0, h - 0.116), 0.012, 0.038, GG, 0.003)
    box((w + 0.012, 0.036, 0.075), (0, 0, 0.080), GG, 0.004)
    for s in (-1, 1):
        turn([(0, 0), (0.016, 0), (0.020, 0.010), (0.014, 0.022), (0.018, 0.045), (0, 0.045)], G, (s * 0.25, 0, 0), segs=12)
    for y0, sgn in ((-0.0135, 1),):
        rows = [(z, i) for i, z in enumerate((0.135, 0.335, 0.535, 0.735))]
        for z, i in reversed(rows):
            xs = (-0.135, 0.135) if (i + k) % 2 == 0 else (0.0,)
            for x in xs:
                r = 0.128 if len(xs) == 2 else 0.20
                q = 0.0009 * (4 - i)
                for m, (rr_, mat) in enumerate(((1.0, GG), (0.90, ("MAT_RvMarbleRed", "MAT_RvMarbleGreen")[i % 2]), (0.62, GG), (0.54, LAC))):
                    arc_band(x, z + 0.0016 * m, 0.0, r * rr_, 0, pi, y0 - 0.0045 - 0.0018 * m - q, y0 + 0.002 + 0.0011 * m + 0.005 * i, mat, 18)
                rays(x, z + 0.008, y0 - 0.0098 - q, r * 0.12, (r * 0.52, r * 0.42), 9, r * 0.07, 0.003, GG, 0.18, pi - 0.18)
    # Sol alt amb raigs llargs
    zc = h - 0.52
    rays(0, zc, -0.0138, 0.105, (0.30, 0.21), 20, 0.026, 0.007, GG)
    turn([(0, 0), (0.098, 0), (0.098, 0.006), (0.088, 0.010), (0.082, 0.006), (0, 0.006)], GG, (0, -0.012, zc), DISC, segs=36)
    turn([(0, 0), (0.080, 0), (0.060, 0.012), (0, 0.018)], "MAT_RvMarbleRed", (0, -0.0165, zc), DISC, segs=32)
    # Revers: marqueteria senzilla
    box((w - 0.10, 0.006, h - 0.40), (0, 0.0155, (h - 0.40) / 2 + 0.17), BURL, 0.002)
    for x in (-0.12, 0.0, 0.12):
        box((0.006, 0.005, h - 0.42), (x, 0.0182, (h - 0.40) / 2 + 0.17), GG, 0.001)


def folding_screen():
    """Biombo de tres fulles, la del mig més alta."""
    _panel(1.95, 0)
    for s in (-1, 1):
        with group((s * 0.289, -0.004, 0), (0, 0, -s * 0.62)):
            with group((s * 0.291, 0, 0)):
                _panel(1.78, 1)
        for z in (0.40, 0.95, 1.50):
            cyl(0.0085, 0.10, (s * 0.289, -0.004, z), G, segs=10)


def sun_mirror():
    """Mirall de sol: lluna bombada, dos cèrcols i raigs de tres llargades."""
    turn([(0, 0), (0.245, 0), (0.245, 0.018), (0, 0.018)], EB, (0, 0, 0), DISC, segs=48)
    rays(0, 0, -0.006, 0.225, (0.60, 0.40, 0.50, 0.40), 48, 0.028, 0.018, GG)
    for i in range(12):
        a = tau * i / 12
        turn([(0, 0), (0.008, 0.001), (0.0135, 0.010), (0.008, 0.019), (0, 0.020)], GG, (0.60 * cos(a), -0.002, 0.60 * sin(a)), DISC, segs=10)
    turn([(0.196, 0.003), (0.258, 0.003), (0.262, 0.012), (0.250, 0.026), (0.232, 0.028), (0.226, 0.036), (0.210, 0.038), (0.198, 0.028), (0.196, 0.003)], GG, (0, 0, 0), DISC, segs=56, angle=30)
    ring(0.229, 0.006, (0, -0.029, 0), LAC, (pi / 2, 0, 0), a=56, b=6)
    turn([(0, 0.012), (0.203, 0.012), (0.203, 0.022), (0.15, 0.0305), (0.08, 0.036), (0, 0.038)], MIR, (0, 0, 0), DISC, segs=48, angle=60)


def hall_console():
    """Consola de rebedor de mitja lluna amb mirall esglaonat i làmpades de columna."""
    def half(rx, ry, n=22):
        return [(rx * cos(pi + pi * i / n), ry * sin(pi + pi * i / n)) for i in range(n + 1)]
    xy([(x, y - 0.004) for x, y in half(0.36, 0.25)], 0.0, 0.06, LAC, 0.004)
    xy([(x, y - 0.006) for x, y in half(0.366, 0.254)], 0.030, 0.038, GG)
    xy(half(0.56, 0.38), 0.812, 0.845, M, 0.006)
    xy([(x, y - 0.002) for x, y in half(0.545, 0.366)], 0.770, 0.814, BURL, 0.003)
    xy([(x, y - 0.0045) for x, y in half(0.552, 0.3705)], 0.783, 0.793, GG)
    box((0.60, 0.018, 0.74), (0, -0.0170, 0.42), BURL, 0.003)
    # Volutes: dos arcs grans que s'obren cap a fora
    for s in (-1, 1):
        for y in (-0.10, -0.17):
            pts = [(s * (0.12 + 0.30 * sin(pi * t * 0.5) ** 1.6), y, 0.06 + 0.72 * t) for t in [k / 10 for k in range(11)]]
            pipe(pts, 0.016, GG, 0.0, 10, 1)
        for k, z in enumerate((0.22, 0.36, 0.50)):
            t = (z - 0.06) / 0.72
            cyl(0.007, 0.09, (s * (0.12 + 0.30 * sin(pi * t * 0.5) ** 1.6), -0.135, z), G, DISC, 10)
    reeded(0.055, 0.06, 0.77, 14, EB, (0, -0.13))
    for z in (0.085, 0.745):
        ring(0.063, 0.006, (0, -0.13, z), GG, a=28, b=6)
    fan(0, 0.775, 0.085, -0.374, GG, 9, 0.006)
    # Mirall esglaonat
    for w, z0, z1, d in ((0.86, 0.846, 1.52, 0.014), (0.64, 0.846, 1.72, 0.022), (0.42, 0.846, 1.88, 0.030)):
        box((w, d, z1 - z0), (0, -d / 2 - 0.001, (z0 + z1) / 2), LAC, 0.003)
        for s in (-1, 1):
            box((0.009, 0.008, z1 - z0 - 0.012), (s * (w / 2 - 0.010), -d - 0.0025, (z0 + z1) / 2), GG, 0.002)
        box((w - 0.030, 0.008, 0.009), (0, -d - 0.0025, z1 - 0.012), GG, 0.002)
    for w0, w1, z1, d in ((0.665, 0.835, 1.500, 0.014), (0.445, 0.615, 1.700, 0.022)):
        for s in (-1, 1):
            box(((w1 - w0) / 2, 0.004, z1 - 0.862), (s * (w0 + w1) / 4, -d - 0.0022, (z1 + 0.862) / 2), MIR, 0.0)
    box((0.395, 0.004, 0.99), (0, -0.0325, 1.357), MIR, 0.0)
    fan(0, 1.884, 0.13, -0.004, GG, 9, 0.020)
    # Aplics de tub de vidre
    for s in (-1, 1):
        turn([(0, 0), (0.045, 0), (0.048, 0.006), (0.034, 0.014), (0.032, 0.03), (0, 0.03)], GG, (s * 0.425, -0.095, 0.8445), segs=20)
        cyl(0.021, 0.26, (s * 0.425, -0.095, 1.002), ALA, segs=16)
        for z in (0.93, 1.00, 1.07):
            ring(0.0215, 0.003, (s * 0.425, -0.095, z), GG, a=16, b=6)
        turn([(0, 0), (0.026, 0), (0.026, 0.012), (0.014, 0.018), (0.010, 0.035), (0, 0.04)], GG, (s * 0.425, -0.095, 1.130), segs=16)
    # Safata amb claus i correu
    turn([(0, 0), (0.075, 0), (0.092, 0.012), (0.089, 0.013), (0.074, 0.004), (0, 0.004)], G, (0.16, -0.21, 0.8445), segs=28)
    for i in range(3):
        box((0.115, 0.075, 0.0016), (0.15 + 0.006 * i, -0.205, 0.8585 + 0.0045 * i), PAPER, 0.0, rot=(0.03 * i, 0.04, 0.35 + 0.5 * i))


def light_column():
    """Columna baixa de llum: fust d'alabastre entre aletes daurades, per posar-hi un gerro."""
    slab(0.44, 0.44, 0.0, 0.075, M, 0.05, 0.006)
    slab(0.38, 0.38, 0.073, 0.135, M, 0.045, 0.006)
    slab(0.387, 0.387, 0.079, 0.089, GG, 0.047, 0.001)
    slab(0.32, 0.32, 0.133, 0.185, LAC, 0.04, 0.005)
    slab(0.327, 0.327, 0.139, 0.147, GG, 0.042, 0.001)
    turn([(0, 0.18), (0.105, 0.18), (0.105, 1.00), (0, 1.00)], ALA, segs=32)
    for k in range(12):
        a = tau * k / 12
        h = 0.80 if k % 3 == 0 else 0.62
        with group((0, 0, 0), (0, 0, a)):
            box((0.045, 0.0085, h), (0.118, 0, 0.183 + h / 2), GG, 0.002)
            box((0.010, 0.020, h * 0.9), (0.140, 0, 0.183 + h * 0.45), GG, 0.004)
    for z in (0.36, 0.58, 0.78):
        turn([(0.10, 0), (0.128, 0), (0.132, 0.006), (0.128, 0.012), (0.10, 0.012), (0.10, 0)], GG, (0, 0, z), segs=32)
    slab(0.32, 0.32, 0.983, 1.025, LAC, 0.04, 0.005)
    slab(0.327, 0.327, 1.006, 1.014, GG, 0.042, 0.001)
    slab(0.38, 0.38, 1.023, 1.065, M, 0.045, 0.006)
    for s in range(4):
        with group((0, 0, 0), (0, 0, s * pi / 2)):
            fan(0, 0.030, 0.10, -0.2195, GG, 9, 0.006) if False else fan(0, 0.012, 0.055, -0.2195, GG, 9, 0.005)


def ashtray_stand():
    """Cendrer de peu amb nansa d'arc i cendrer de jade."""
    turn([(0, 0), (0.125, 0), (0.130, 0.006), (0.128, 0.018), (0.095, 0.024), (0.092, 0.036), (0.050, 0.042), (0.024, 0.060), (0.014, 0.10), (0, 0.10)], LAC, segs=36, angle=30)
    ring(0.1265, 0.004, (0, 0, 0.0205), GG, a=36, b=6)
    turn([(0, 0.07), (0.013, 0.07), (0.013, 0.24), (0.026, 0.262), (0.032, 0.285), (0.026, 0.308), (0.013, 0.33), (0.013, 0.50), (0.03, 0.525), (0.085, 0.545), (0.095, 0.560), (0, 0.560)], GG, segs=28, angle=50)
    turn([(0, 0.271), (0.034, 0.274), (0.037, 0.285), (0.034, 0.296), (0, 0.299)], "MAT_RvJade", segs=20)
    turn([(0, 0.558), (0.098, 0.558), (0.108, 0.572), (0.108, 0.600), (0.098, 0.604), (0.088, 0.586), (0.045, 0.572), (0, 0.572)], "MAT_RvJade", segs=36)
    ring(0.103, 0.0035, (0, 0, 0.603), GG, a=36, b=6)
    pipe([(-0.112, 0, 0.575), (-0.125, 0, 0.66), (-0.055, 0, 0.785), (0.055, 0, 0.785), (0.125, 0, 0.66), (0.112, 0, 0.575)], 0.0065, GG, 0.08, 8, 5)
    for s in (-1, 1):
        ball(0.012, (s * 0.110, 0, 0.576), G, segs=10)
    turn([(0, -0.045), (0.010, -0.043), (0.013, 0), (0.010, 0.043), (0, 0.045)], EB, (0, 0, 0.785), (0, pi / 2, 0), segs=14)
    for i, (x, y, a) in enumerate(((0.03, 0.02, 0.4), (-0.03, 0.03, 2.2), (0.0, -0.035, 4.0), (0.02, -0.02, 5.2))):
        with group((x, y, 0.5815), (0, 0.1, a)):
            cyl(0.0040, 0.022, (0, 0, 0), PAPER, (0, pi / 2, 0), 8)
            cyl(0.0041, 0.012, (0.016, 0, 0), "MAT_FnBookTan", (0, pi / 2, 0), 8)
    turn([(0, 0), (0.05, 0.001), (0.03, 0.006), (0, 0.009)], "MAT_RvAsh", (0, 0, 0.5715), segs=12)


def shoe_bench():
    """Tamboret puf rodó de canals verticals amb botó daurat."""
    turn([(0, 0), (0.215, 0), (0.220, 0.006), (0.220, 0.045), (0.21, 0.050), (0, 0.050)], LAC, segs=40, angle=30)
    ring(0.2185, 0.006, (0, 0, 0.049), GG, a=40, b=6)
    n = 16
    for i in range(n):
        a = tau * i / n
        with group((0.198 * cos(a), 0.198 * sin(a), 0.052), (0, 0, a - pi / 2)):
            cushion((0.081, 0.075, 0.30), (0, 0, 0.150), VB, 0.0, r=0.034, wrinkle=0.0006, n=5)
    turn([(0, 0.06), (0.19, 0.06), (0.19, 0.33), (0, 0.33)], VB, segs=24)
    turn([(0, 0.32), (0.205, 0.32), (0.232, 0.340), (0.236, 0.368), (0.215, 0.396), (0.13, 0.414), (0.05, 0.408), (0, 0.396)], VB, segs=40, smooth=2, angle=80)
    ring(0.2345, 0.0045, (0, 0, 0.362), VY, a=40, b=6)
    turn([(0, 0), (0.020, 0), (0.021, 0.005), (0.010, 0.011), (0, 0.012)], GG, (0, 0, 0.397), segs=18)
    for i in range(24):
        a = tau * i / 24
        pipe([(0.226 * cos(a), 0.226 * sin(a), 0.350), (0.2275 * cos(a), 0.2275 * sin(a), 0.30), (0.236 * cos(a), 0.236 * sin(a), 0.268)], 0.0045, VY, 0.0, 5, 1, 0.0065)


_ = (BAKE, IVORY, MG, W, arc, foot)

ASSETS = {
    "RV_DecoCocktailCabinet": (cocktail_cabinet, "Moble bar de còctels obert, amb interior de mirall, ampolles i copes", "terra", ["art déco", "saló", "bar", "hotel", "mansió"]),
    "RV_DecoBarCart": (bar_cart, "Carret de begudes de cèrcols daurats amb vidre fumat, gelera i coctelera", "terra", ["art déco", "saló", "bar", "hotel", "mansió"]),
    "RV_DecoChaise": (chaise, "Chaise longue de vellut amb respatller de canals i base de lacat", "terra", ["art déco", "saló", "dormitori", "mansió"]),
    "RV_DecoCuruleBench": (curule_bench, "Banqueta curul d'arcs de llautó, entapissada amb corrons", "terra", ["art déco", "rebedor", "dormitori", "mansió"]),
    "RV_DecoBarStool": (bar_stool, "Tamboret de bar entapissat amb respatller de canals i anella per als peus", "terra", ["art déco", "bar", "casino", "hotel"]),
    "RV_DecoPouf": (shoe_bench, "Puf rodó de canals verticals amb serrell daurat", "terra", ["art déco", "dormitori", "vestidor", "saló"]),
    "RV_DecoMarbleTable": (marble_table, "Taula rodona de marbre negre amb estrella de llautó encastada", "terra", ["art déco", "saló", "vestíbul", "hotel"]),
    "RV_DecoSmokerTable": (smoker_table, "Tauleta de fumador amb cigarrera oberta, cendrer i encenedor", "terra", ["art déco", "saló", "despatx", "casino"]),
    "RV_DecoAshtrayStand": (ashtray_stand, "Cendrer de peu amb nansa d'arc i plat de jade", "terra", ["art déco", "vestíbul", "casino", "hotel"]),
    "RV_DecoFoldingScreen": (folding_screen, "Biombo lacat de tres fulles amb ventalls i sol daurat", "terra", ["art déco", "dormitori", "vestidor", "saló"]),
    "RV_DecoSunMirror": (sun_mirror, "Mirall de sol de raigs daurats, z = 0 al centre", "paret", ["art déco", "rebedor", "saló", "mansió"]),
    "RV_DecoHallConsole": (hall_console, "Consola de mitja lluna amb mirall esglaonat; el darrere va contra la paret (y = 0)", "terra", ["art déco", "rebedor", "vestíbul", "mansió"]),
    "RV_DecoLightColumn": (light_column, "Columna baixa lluminosa d'alabastre i aletes daurades, amb sobre per a un gerro", "terra", ["art déco", "vestíbul", "casino", "teatre"]),
}
