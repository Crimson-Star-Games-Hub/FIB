"""Sala de casino art déco: barra modular, ampoller, gramola, caixa, guarda-roba, cabina i reixa d'ascensor."""
import random
from math import cos, pi, sin, tau

import furn_lib as F
import mansion_builder_lib as L
from furn_lib import ball, bar, box, cushion, cyl, group, picture, pipe, ring, sheet
from mathutils import Vector
from pilot_car import loft
from res_deco_lib import (ALA, BAKE, BURL, CHR, EB, G, GC, GG, INK, IVORY, LAC, M, MAH, MIR, PAPER, VG, VK, VR, arc_band, coupe, fan, letters, limb, rays,
                          reeded, shaker, slab, spirits, stack, tumbler, turn, xy, xz, yz)

FAMILY = "artdeco"
DISC = (pi / 2, 0, 0)
LEATHER = "MAT_RvLeatherOxblood"


class _Run:
    """Tirada de barra: recta (llarg 2 m) o cantonada de quart de cercle amb la mateixa secció."""

    def __init__(self, corner):
        self.corner = corner
        self.R, self.c = 0.85, (-0.425, 0.425)
        self.len = 0.5 * pi * (self.R - 0.06) if corner else 2.0

    def sweep(self, prof, mat, angle=35.0):
        """`prof` són punts (t, z); t és la distància cap a dins des del davant."""
        # Cada material acaba 1,5 mm abans o després: als caps no hi ha cares al mateix pla
        cut = {EB: 0.0015, BURL: 0.0030, GG: -0.0015}.get(mat, 0.0)
        if not self.corner:
            yz([(-0.30 + t, z) for t, z in prof], -1.0 + cut, 1.0 - cut, mat, 0.0, angle)
            return
        n = 20
        rings = []
        for i in range(n + 1):
            a = -pi / 2 + cut / 0.6 + (pi / 2 - 2 * cut / 0.6) * i / n
            rings.append([(self.c[0] + (self.R - t) * cos(a), self.c[1] + (self.R - t) * sin(a), z) for t, z in prof])
        obj = loft(rings, "Barra", mat)
        L._shade(obj, angle)
        F.add(obj)

    def at(self, s):
        """Grup situat a la fracció `s` de la tirada, amb el davant a y = 0 mirant a -Y."""
        if not self.corner:
            return group((-1.0 + 2.0 * s, -0.30, 0))
        a = -pi / 2 + pi / 2 * s
        return group((self.c[0] + self.R * cos(a), self.c[1] + self.R * sin(a), 0), (0, 0, a + pi / 2))


def _rect(t0, t1, z0, z1):
    return [(t0, z0), (t1, z0), (t1, z1), (t0, z1)]


def _tube(t, z, r, n=10):
    return [(t + r * cos(tau * i / n), z + r * sin(tau * i / n)) for i in range(n)]


def _bar(corner):
    run = _Run(corner)
    run.sweep(_rect(0.100, 0.520, 0.0, 0.115), LAC)
    run.sweep(_rect(0.080, 0.150, 0.112, 1.024), EB)
    run.sweep(_rect(0.060, 0.100, 0.118, 0.165), LAC)
    run.sweep(_rect(0.040, 0.100, 0.860, 1.022), BURL)
    for z in (0.168, 0.848, 0.872, 0.998):
        run.sweep(_rect(0.032, 0.090, z, z + 0.009), GG)
    # Sobre de marbre amb llavi i reposabraços encoixinat
    run.sweep([(0.012, 1.020), (0.560, 1.020), (0.560, 1.064), (0.020, 1.064), (0.012, 1.056)], M)
    run.sweep(_rect(0.004, 0.030, 1.028, 1.040), GG)
    run.sweep(_tube(-0.026, 1.038, 0.036), LEATHER, 80)
    # Barra per als peus
    run.sweep(_tube(-0.105, 0.205, 0.021), GG, 80)
    # Prestatges de servei
    run.sweep(_rect(0.145, 0.500, 0.112, 0.135), EB)
    run.sweep(_rect(0.145, 0.500, 0.560, 0.582), EB)
    n = round(run.len / 0.125)
    for i in range(n):
        with run.at((i + 0.5) / n):
            cushion((run.len / n * 1.0, 0.075, 0.675), (0, 0.070, 0.512), LEATHER, 0.0, r=0.034, wrinkle=0.0006, n=5)
    k = 4 if not corner else 3
    for i in range(k):
        with run.at((i + 0.5) / k):
            fan(0, 0.893, 0.092, 0.0415, GG, 9, 0.008)
            pipe([(0, 0.080, 0.225), (0, -0.03, 0.262), (0, -0.105, 0.228)], 0.010, GG, 0.04, 8, 4)
            turn([(0, 0), (0.026, 0), (0.022, 0.008), (0, 0.010)], GG, (0, 0.036, 0.232), DISC, segs=16)
        with run.at(i / k + (0.5 / k if corner else 0.02 if i == 0 else 0)):
            box((0.022, 0.345, 0.905), (0, 0.325, 0.565), EB, 0.003) if not corner or i != 1 else None
    return run


def bar_straight():
    """Mòdul recte de barra de 2 m."""
    _bar(False)
    box((0.022, 0.345, 0.905), (0.985, 0.025, 0.565), EB, 0.003)
    for i in range(6):
        tumbler(-0.42 + 0.085 * (i % 3), 0.06 + 0.09 * (i // 3), 0.5815, 1.0, None)
    for i, k in enumerate((0, 4, 1, 2)):
        spirits(0.12 + 0.11 * i, 0.10, 0.5815, k, 0.95)
    for i in range(3):
        coupe(0.62 + 0.11 * i, 0.08, 0.5815, 1.05)
    box((0.30, 0.20, 0.12), (-0.75, 0.06, 0.194), "MAT_RvPlywood", 0.004)
    shaker(0.55, 0.10, 1.0635)
    coupe(-0.30, -0.08, 1.0635, 1.0, "MAT_FnGlassAmber")
    turn([(0, 0), (0.05, 0), (0.062, 0.010), (0.062, 0.022), (0.054, 0.022), (0.046, 0.010), (0, 0.009)], GG, (-0.12, -0.02, 1.0635), segs=24)


def bar_corner():
    """Mòdul de cantonada corba de la mateixa barra."""
    _bar(True)


def back_bar():
    """Ampoller il·luminat de mirall esglaonat amb calaixeres."""
    def box(size, loc, mat, r=0.006, rot=(0, 0, 0)):   # bisell simple: aquí n'hi ha moltes
        return F.box(size, loc, mat, r, rot, 1)

    slab(1.92, 0.40, 0.0, 0.085, LAC, 0.01, 0.003, (0, -0.21))
    slab(2.00, 0.45, 0.083, 0.90, EB, 0.02, 0.004, (0, -0.228))
    for z in (0.110, 0.868):
        slab(2.006, 0.456, z, z + 0.009, GG, 0.021, 0.001, (0, -0.228))
    for i in range(4):
        x = -0.735 + 0.49 * i
        a = 0.0
        with group((x, -0.4565, 0), (0, 0, a)):
            box((0.462, 0.018, 0.50), (0, 0, 0.395), BURL, 0.004)
            box((0.462, 0.018, 0.165), (0, 0, 0.755), BURL, 0.004)
            for k in range(3):
                box((0.19 - 0.045 * k, 0.010, 0.008), (0, -0.0125, 0.795 - 0.016 * k), GG, 0.002)
            pipe([(-0.05, -0.006, 0.725), (-0.05, -0.030, 0.725), (0.05, -0.030, 0.725), (0.05, -0.006, 0.725)], 0.0055, GG, 0.012, 8, 3)
            s = 1 if i % 2 == 0 else -1
            fan(0, 0.33, 0.125, -0.0085, GG, 9, 0.007)
            ball(0.013, (s * 0.200, -0.018, 0.52), GG, segs=10)
    slab(2.06, 0.50, 0.898, 0.940, M, 0.02, 0.006, (0, -0.251))
    # Fons de mirall esglaonat
    for w, z1, y in ((1.94, 1.86, 0.020), (1.42, 2.06, 0.028), (0.88, 2.24, 0.036)):
        box((w, y, z1 - 0.938), (0, -y / 2 - 0.001, (z1 + 0.938) / 2), LAC, 0.003)
        box((w - 0.01, 0.010, 0.012), (0, -y - 0.003, z1 - 0.012), GG, 0.002)
        for s in (-1, 1):
            box((0.012, 0.010, z1 - 0.945), (s * (w / 2 - 0.012), -y - 0.003, (z1 + 0.938) / 2 - 0.004), GG, 0.002)
    for s in (-1, 1):
        box((0.225, 0.003, 0.885), (s * 0.835, -0.0225, 1.398), MIR, 0.0)
        box((0.235, 0.003, 1.085), (s * 0.571, -0.0305, 1.498), MIR, 0.0)
    box((0.835, 0.003, 1.265), (0, -0.0385, 1.588), MIR, 0.0)
    fan(0, 2.244, 0.17, -0.006, GG, 11, 0.024)
    # Columnes de llum als costats
    for s in (-1, 1):
        x = s * 0.945
        cyl(0.034, 0.80, (x, -0.115, 1.355), ALA, segs=18)
        for z, r in ((0.948, 0.052), (1.745, 0.052)):
            turn([(0, -0.012), (r, -0.012), (r, 0.004), (r - 0.010, 0.014), (0, 0.014)], GG, (x, -0.115, z), segs=20)
        for z in (1.12, 1.35, 1.58):
            ring(0.035, 0.0045, (x, -0.115, z), GG, a=20, b=6)
        for k in range(3):
            slab(0.075 - 0.018 * k, 0.075 - 0.018 * k, 1.756 + 0.022 * k, 1.780 + 0.022 * k, (LAC, GG, LAC)[k], 0.006, 0.002, (x, -0.115))
        bar((x, -0.02, 1.70), (x, -0.10, 1.745), 0.02, 0.010, GG, 0.002)
    # Prestatges de vidre amb llum a sota
    levels = ((1.22, 1.70), (1.50, 1.70), (1.80, 1.10))
    for z, w in levels:
        box((w, 0.20, 0.010), (0, -0.135, z), GC, 0.002)
        box((w, 0.008, 0.016), (0, -0.237, z), GG, 0.002)
        box((w - 0.10, 0.018, 0.012), (0, -0.052, z - 0.0115), ALA, 0.003)
        for x in (-w / 2 + 0.12, 0.0, w / 2 - 0.12):
            bar((x, -0.024, z - 0.045), (x, -0.215, z - 0.008), 0.010, 0.012, GG, 0.002)
    rng = random.Random(12)
    for z, w, n in ((0.940, 1.55, 7), (1.225, 1.50, 6), (1.505, 1.50, 5), (1.805, 0.95, 4)):
        for i in range(n):
            x = -w / 2 + w * (i + 0.5) / n + rng.uniform(-0.02, 0.02)
            if rng.random() < 0.18:
                continue
            spirits(x, -0.135 + rng.uniform(-0.03, 0.03), z - (0.0005 if z < 1 else 0.0002), rng.choice((0, 1, 2, 3, 4, 5, 1, 2)), 0.82)
    for i in range(4):
        tumbler(-0.86 + 0.095 * i, -0.36, 0.9395, 1.0, None)


def jukebox():
    """Gramola d'arc amb tubs de llum, discos a la vista i títols il·luminats."""
    zs, R = 1.02, 0.43

    def arch(r, z0, n=22):
        return [(-r, z0)] + [(r * cos(pi - pi * i / n), zs + r * sin(pi - pi * i / n)) for i in range(n + 1)] + [(r, z0)]

    def band(r0, r1, z0, y0, y1, mat):
        a, b = arch(r1, z0), arch(r0, z0)
        xz(a + b[::-1], y0, y1, mat)
    slab(0.90, 0.60, 0.0, 0.060, LAC, 0.04, 0.005, (0, 0.0))
    slab(0.905, 0.605, 0.030, 0.040, GG, 0.042, 0.001, (0, 0.0))
    xz(arch(R, 0.055), -0.08, 0.27, MAH, 0.006)
    band(0.300, R - 0.002, 0.057, -0.225, -0.07, MAH)
    band(R - 0.030, R + 0.006, 0.058, -0.236, -0.205, GG)
    band(0.292, 0.318, 0.058, -0.236, -0.205, GG)
    # Tubs de llum entre els filets
    for r, m in ((0.340, "MAT_RvNeonRed"), (0.369, "MAT_FnAlabaster")):
        pts = [(x, -0.232, z) for x, z in arch(r, 0.085)]
        pipe(pts, 0.0125, m, 0.0, 10, 1)
    for s in (-1, 1):
        for z in (0.075, 0.42, 0.74):
            box((0.088, 0.045, 0.030), (s * 0.355, -0.232, z), GG, 0.006)
        for k in (0.75, 1.15):
            a = k if s > 0 else pi - k
            with group((0.355 * cos(a), -0.232, zs + 0.355 * sin(a)), (0, -a, 0)):
                box((0.088, 0.040, 0.022), (0, 0, 0), GG, 0.005)
    xz([(x, z) for x, z in ((-0.060, 1.435), (0.060, 1.435), (0.045, 1.50), (0.022, 1.50), (0.022, 1.535), (-0.022, 1.535), (-0.022, 1.50), (-0.045, 1.50))], -0.245, -0.10, GG, 0.004)
    # Bloc de sota: reixa de cascada sobre vellut
    box((0.61, 0.16, 0.92), (0, -0.140, 0.515), MAH, 0.004)
    box((0.52, 0.010, 0.52), (0, -0.2215, 0.345), VR, 0.002)
    rays(0, 0.095, -0.2255, 0.06, (0.46, 0.36), 13, 0.034, 0.010, GG, 0.22, pi - 0.22)
    for q in (0.16, 0.27, 0.38):
        arc_band(0, 0.095, q - 0.012, q, 0.0, pi, -0.2335, -0.222, G if q == 0.27 else GG, 20)
    arc_band(0, 0.095, 0.0, 0.065, 0, pi, -0.245, -0.222, GG, 14)
    for s in (-1, 1):
        box((0.022, 0.022, 0.545), (s * 0.268, -0.226, 0.345), GG, 0.004)
    box((0.558, 0.022, 0.022), (0, -0.226, 0.622), GG, 0.004)
    # Panell de títols inclinat, tecles i ranura
    with group((0, -0.248, 0.775), (-0.16, 0, 0)):
        box((0.52, 0.060, 0.235), (0, 0.0225, 0), CHR, 0.006)
        picture(0.455, 0.165, (0, -0.0092, 0.022), "MAT_RvTexGlow_gramola_titulos")
        for i in range(12):
            box((0.028, 0.014, 0.018), (-0.198 + 0.036 * i, -0.012, -0.088), "MAT_RvPlasticRed" if i in (0, 11) else IVORY, 0.003)
    box((0.055, 0.014, 0.075), (0.235, -0.226, 0.936), CHR, 0.004)
    box((0.004, 0.004, 0.028), (0.235, -0.2345, 0.941), INK, 0.0)
    turn([(0, 0), (0.017, 0), (0.017, 0.012), (0.012, 0.016), (0, 0.016)], GG, (-0.235, -0.220, 0.930), DISC, segs=16)
    # Cambra: fons, pila de discos, plat i braç darrere del vidre
    xz([(x * 0.985, z) for x, z in arch(0.300, 0.965)], -0.088, -0.0785, "MAT_FnVelvetGold")
    rays(0, zs, -0.0875, 0.05, (0.285, 0.22), 13, 0.022, 0.006, GG, 0.12, pi - 0.12)
    for i in range(11):
        cyl(0.088, 0.0032, (-0.13, -0.150, 0.985 + 0.0115 * i), BAKE, (0, 0.03 * sin(i * 2.0), 0), 24)
    cyl(0.006, 0.17, (-0.13, -0.150, 1.055), CHR, segs=10)
    turn([(0, 0), (0.085, 0), (0.088, 0.010), (0, 0.012)], CHR, (0.125, -0.150, 1.010), segs=28)
    cyl(0.090, 0.003, (0.125, -0.150, 1.0245), BAKE, segs=28)
    cyl(0.030, 0.0036, (0.125, -0.150, 1.0265), "MAT_RvPlasticRed", segs=18)
    cyl(0.020, 0.045, (0.125, -0.150, 0.992), CHR, segs=14)
    pipe([(0.235, -0.115, 0.975), (0.235, -0.115, 1.065), (0.150, -0.165, 1.050), (0.140, -0.170, 1.030)], 0.006, GG, 0.02, 8, 3)
    xz([(x * 0.99, z) for x, z in arch(0.295, 0.978)], -0.2145, -0.2105, GC)
    box((0.60, 0.030, 0.022), (0, -0.216, 0.977), GG, 0.004)
    # Darrere amb porta, reixeta i cable
    box((0.62, 0.012, 0.80), (0, 0.272, 0.50), "MAT_RvPlywood", 0.003)
    for i in range(7):
        box((0.30, 0.004, 0.010), (0, 0.2785, 0.60 + 0.030 * i), INK, 0.0)
    pipe([(0.25, 0.27, 0.14), (0.27, 0.315, 0.05), (0.20, 0.34, 0.006), (-0.10, 0.33, 0.006)], 0.0055, "MAT_FnRubber", 0.04, 6, 4)


def cash_register():
    """Caixa registradora daurada amb tecles rodones, visor i calaix obert."""
    slab(0.47, 0.44, 0.0, 0.020, MAH, 0.015, 0.004)
    slab(0.45, 0.42, 0.018, 0.125, MAH, 0.012, 0.004)
    slab(0.456, 0.426, 0.104, 0.112, GG, 0.014, 0.001)
    # Calaix entreobert
    with group((0, -0.085, 0)):
        box((0.40, 0.020, 0.078), (0, -0.205, 0.062), MAH, 0.004)
        fan(0, 0.040, 0.045, -0.2135, GG, 9, 0.005)
        for s in (-1, 1):
            box((0.010, 0.17, 0.055), (s * 0.182, -0.115, 0.058), "MAT_RvBirch", 0.001)
        box((0.36, 0.17, 0.006), (0, -0.115, 0.036), "MAT_RvBirch", 0.0)
        for i in range(4):
            box((0.006, 0.17, 0.040), (-0.108 + 0.072 * i, -0.115, 0.057), "MAT_RvBirch", 0.0)
        rng = random.Random(6)
        for i in range(16):
            c = -0.145 + 0.072 * rng.randrange(5)
            cyl(0.0105, 0.0022, (c + rng.uniform(-0.018, 0.018), -0.150 + rng.uniform(-0.03, 0.04), 0.0405 + 0.002 * (i % 4)), G if i % 3 else CHR, (rng.uniform(-0.15, 0.15), 0, 0), 10)
    prof = [(0.185, 0.122), (0.185, 0.40), (0.150, 0.435), (0.020, 0.435), (-0.010, 0.405), (-0.015, 0.335), (-0.050, 0.290), (-0.125, 0.235), (-0.185, 0.190), (-0.200, 0.160), (-0.200, 0.122)]
    yz(prof, -0.190, 0.190, GG, 0.005)
    for s in (-1, 1):
        q = [(y * 1.035, 0.122 + (z - 0.122) * 1.03) for y, z in prof]
        yz(q, min(s * 0.188, s * 0.208), max(s * 0.188, s * 0.208), LAC, 0.004)
        with group((0, 0, 0), (0, 0, s * pi / 2)):
            fan(s * 0.085, 0.20, 0.080, -0.2065, GG, 9, 0.004)
    # Quatre files de tecles en graons
    for row in range(4):
        y, z = -0.170 + 0.037 * row, 0.206 + 0.0235 * row
        for i in range(8):
            x = -0.140 + 0.040 * i
            bar((x, y + 0.018, z - 0.022), (x, y - 0.004, z + 0.014), 0.005, 0.005, CHR, 0.0)
            with group((x, y - 0.006, z + 0.016), (0.55, 0, 0)):
                turn([(0, 0), (0.0135, 0), (0.0140, 0.002), (0.0130, 0.006), (0, 0.006)], GG, segs=12)
                cyl(0.0108, 0.002, (0, 0, 0.0063), IVORY if (i + row) % 5 else "MAT_RvPlasticRed", segs=12)
    # Visor amb els imports
    slab(0.34, 0.105, 0.430, 0.455, LAC, 0.01, 0.003, (0, 0.085))
    arc = [(-0.155, 0.452), (-0.155, 0.535), (-0.115, 0.535), (-0.115, 0.560), (-0.070, 0.560), (-0.070, 0.580), (0.070, 0.580), (0.070, 0.560), (0.115, 0.560), (0.115, 0.535), (0.155, 0.535), (0.155, 0.452)]
    xz(arc, 0.050, 0.120, GG, 0.003)
    box((0.255, 0.008, 0.062), (0, 0.0495, 0.497), BAKE, 0.002)
    for i, t in enumerate(("1", "7", "50")):
        x = -0.080 + 0.080 * i
        box((0.060, 0.003, 0.046), (x, 0.0445, 0.497), PAPER, 0.001)
        letters(t, x, 0.0432, 0.497, 0.030, INK, 0.0016)
    fan(0, 0.545, 0.028, 0.0505, G, 7, 0.004)
    # Manovella
    turn([(0, 0), (0.030, 0), (0.028, 0.008), (0.012, 0.012), (0, 0.013)], GG, (0.207, 0.06, 0.245), (0, pi / 2, 0), segs=20)
    pipe([(0.215, 0.06, 0.245), (0.238, 0.06, 0.245), (0.240, -0.035, 0.265)], 0.0065, CHR, 0.012, 8, 3)
    turn([(0, 0), (0.009, 0), (0.013, 0.012), (0.012, 0.040), (0.006, 0.050), (0, 0.050)], EB, (0.238, -0.036, 0.265), (0, pi / 2, 0), segs=12)
    box((0.33, 0.006, 0.20), (0, 0.187, 0.27), LAC, 0.002)


def rope_posts():
    """Dos pals daurats amb cordó de vellut."""
    for x in (-0.70, 0.70):
        turn([(0, 0), (0.155, 0), (0.160, 0.005), (0.160, 0.016), (0.120, 0.024), (0.118, 0.036), (0.070, 0.044), (0.030, 0.062), (0.020, 0.09), (0, 0.09)], LAC, (x, 0, 0), segs=36, angle=30)
        ring(0.1565, 0.004, (x, 0, 0.019), GG, a=36, b=6)
        reeded(0.0165, 0.08, 0.86, 8, GG, (x, 0))
        for z in (0.105, 0.845):
            turn([(0, -0.014), (0.026, -0.012), (0.030, 0), (0.026, 0.012), (0, 0.014)], GG, (x, 0, z), segs=20)
        turn([(0, 0.855), (0.030, 0.855), (0.034, 0.865), (0.034, 0.895), (0.040, 0.900), (0.040, 0.910), (0.026, 0.920), (0.014, 0.930), (0.024, 0.950), (0.026, 0.968), (0.014, 0.990), (0.004, 1.015), (0, 1.02)], GG, (x, 0, 0), segs=24)
        for k in range(4):
            a = k * pi / 2
            ring(0.016, 0.0035, (x + 0.047 * cos(a), 0.047 * sin(a), 0.876), GG, (pi / 2, 0, a), a=14, b=6)
    pts = []
    for i in range(23):
        t = i / 22 * 2 - 1
        pts.append((0.600 * t, 0, 0.500 + 0.360 * (0.62 * t * t + 0.38 * t ** 4)))
    pipe(pts, 0.0185, VR, 0.0, 12, 1)
    for s in (-1, 1):
        d = Vector((s * 0.055, 0, 0.052)).normalized()
        e = Vector((s * 0.590, 0, 0.848))
        pipe([e - d * 0.045, e + d * 0.018], 0.0225, GG, 0, 14, 1)
        pipe([e + d * 0.014, Vector((s * 0.628, 0, 0.892)), Vector((s * 0.650, 0, 0.892)), Vector((s * 0.655, 0, 0.868))], 0.0055, GG, 0.012, 8, 3)
    pipe([(-0.70 - 0.047, 0, 0.862), (-0.752, 0, 0.80), (-0.755, 0.004, 0.42), (-0.75, 0.0, 0.30)], 0.0165, VR, 0.05, 10, 4)
    turn([(0, 0), (0.021, 0.002), (0.023, 0.03), (0.018, 0.055), (0, 0.058)], GG, (-0.75, 0, 0.255), segs=16)


def _coat(x, y, z, a, mat, ln, w=0.44, fur=None):
    """Abric penjat: espatlles, solapes i mànigues que cauen."""
    with group((x, y, z), (0, 0, a)):
        pipe([(0, 0, 0.0), (0.018, 0, 0.035), (0.0, 0, 0.055), (-0.016, 0, 0.038)], 0.0025, CHR, 0.012, 6, 4)
        rows = [(0.10, 0.075, 0.035, 0.0), (0.20, 0.105, 0.05, -0.030), (w * 0.86, 0.125, 0.06, -0.075), (w, 0.13, 0.06, -0.13), (w * 0.95, 0.15, 0.06, -0.35), (w * 0.98, 0.17, 0.06, -ln * 0.75), (w * 1.05, 0.18, 0.06, -ln)]
        stack(rows, mat, 5, 80, 2)
        for s in (-1, 1):
            limb([(s * (w / 2 - 0.05), 0, -0.095, 0.055, 0.058), (s * (w / 2 + 0.012), -0.004, -0.22, 0.052, 0.058), (s * (w / 2 + 0.026), -0.012, -0.45, 0.048, 0.054), (s * (w / 2 + 0.020), -0.020, -0.66, 0.045, 0.050)], mat, 10, 2)
            limb([(s * 0.030, -0.055, -0.005, 0.022, 0.012), (s * 0.075, -0.078, -0.11, 0.040, 0.010), (s * 0.040, -0.086, -0.27, 0.026, 0.008), (s * 0.006, -0.088, -0.40, 0.004, 0.005)], fur or mat, 8, 2)
        for k in range(3):
            turn([(0, 0), (0.010, 0), (0.009, 0.004), (0, 0.003)], BAKE, (0.030, -0.0795 - 0.004 * k, -0.45 - 0.11 * k), DISC, segs=10)


def cloakroom():
    """Taquilla de guarda-roba: taulell, dintell retolat i abrics penjats al darrere."""
    W_ = 2.00
    box((W_ - 0.30, 0.50, 0.08), (0, 0.05, 0.04), LAC, 0.004)
    box((W_ - 0.20, 0.55, 0.94), (0, 0.05, 0.546), EB, 0.004)
    for i in range(4):
        x = -0.66 + 0.44 * i
        box((0.405, 0.016, 0.70), (x, -0.230, 0.55), BURL, 0.004)
        fan(x, 0.52, 0.155, -0.2370, GG, 11, 0.008)
        box((0.32, 0.008, 0.010), (x, -0.2395, 0.505), GG, 0.002)
    for z in (0.125, 0.965):
        box((W_ - 0.19, 0.014, 0.012), (0, -0.230, z), GG, 0.002)
    box((W_ - 0.18, 0.68, 0.042), (0, 0.02, 1.036), M, 0.008)
    box((W_ - 0.174, 0.012, 0.012), (0, -0.318, 1.034), GG, 0.003)
    for s in (-1, 1):   # pilars
        x = s * (W_ / 2 - 0.02)
        box((0.24, 0.30, 0.10), (x, -0.10, 0.05), M, 0.005)
        box((0.20, 0.26, 2.12), (x, -0.10, 1.15), EB, 0.005)
        for k in (-1, 0, 1):
            box((0.022, 0.016, 1.86 - 0.16 * abs(k)), (x + 0.050 * k, -0.236, 1.12), GG, 0.004)
        fan(x, 2.085, 0.075, -0.2295, GG, 9, 0.010)
    box((W_ + 0.24, 0.32, 0.12), (0, -0.10, 2.255), LAC, 0.006)
    box((W_ + 0.246, 0.326, 0.012), (0, -0.10, 2.212), GG, 0.003)
    box((1.70, 0.28, 0.12), (0, -0.10, 2.370), LAC, 0.006)
    box((1.706, 0.286, 0.012), (0, -0.10, 2.330), GG, 0.003)
    box((1.10, 0.24, 0.09), (0, -0.10, 2.470), LAC, 0.006)
    box((1.106, 0.246, 0.012), (0, -0.10, 2.440), GG, 0.003)
    letters("GUARDARROPA", 0, -0.2595, 2.265, 0.062, GG, 0.010, 1.35)
    fan(0, 2.513, 0.15, -0.17, GG, 11, 0.022)
    # Barra, abrics i lleixa de barrets
    cyl(0.014, W_ - 0.21, (0, 0.24, 1.985), CHR, (0, pi / 2, 0), 12)
    for s in (-1, 1):
        box((0.03, 0.42, 0.03), (s * (W_ / 2 - 0.111), 0.10, 1.985), EB, 0.004)
        box((0.05, 0.05, 1.40), (s * (W_ / 2 - 0.119), 0.30, 1.31), EB, 0.004)
    box((W_ - 0.20, 0.30, 0.022), (0, 0.22, 2.085), EB, 0.004)
    for x, a, m, ln, fur in ((-0.68, 1.25, "MAT_RvTweedBrown", 0.86, None), (-0.44, 1.42, VK, 0.88, "MAT_FnVelvetGold"), (-0.20, 1.10, VG, 0.80, None), (0.52, 0.55, "MAT_RvKnitGrey", 0.84, None)):
        _coat(x, 0.24, 1.944, a, m, ln, 0.42, fur)
    for x, m, r in ((-0.55, BAKE, 0.085), (-0.05, "MAT_RvTweedBrown", 0.080), (0.45, VK, 0.082)):
        turn([(0, 0), (r * 1.65, 0.004), (r * 1.70, 0.012), (r * 1.1, 0.012), (r * 1.02, 0.020), (r * 0.98, 0.10), (r * 0.85, 0.122), (0, 0.112)], m, (x, 0.20, 2.0955), segs=26, smooth=1)
        turn([(r * 1.00, 0.016), (r * 1.06, 0.016), (r * 1.045, 0.045), (r * 0.99, 0.045), (r * 1.00, 0.016)], VR if m != VK else GG, (x, 0.20, 2.0955), segs=26)
    # Timbre, números de llautó i safata de propines
    turn([(0, 0), (0.045, 0), (0.046, 0.010), (0.038, 0.014), (0.036, 0.018), (0.026, 0.038), (0.006, 0.046), (0.006, 0.056), (0, 0.057)], GG, (0.35, -0.12, 1.0565), segs=24)
    turn([(0, 0), (0.070, 0), (0.088, 0.014), (0.084, 0.015), (0.068, 0.005), (0, 0.005)], CHR, (-0.42, -0.10, 1.0565), segs=26)
    for i in range(5):
        cyl(0.020, 0.0022, (0.02 + 0.050 * (i % 3), -0.16 + 0.05 * (i // 3), 1.0585), GG, (0, 0, i), 16)
    for i in range(4):
        cyl(0.011, 0.002, (-0.44 + 0.021 * i, -0.10 + 0.012 * (i % 2), 1.0627 + 0.0004 * i), G, segs=10)


def phone_booth():
    """Cabina telefònica interior amb porta plegable mig oberta i telèfon de paret."""
    W_, D, H = 0.98, 0.98, 2.16
    slab(1.04, 1.04, 0.0, 0.070, LAC, 0.02, 0.005)
    box((W_ - 0.06, D - 0.06, 0.012), (0, 0, 0.074), "MAT_FnTerrazzo", 0.0)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.075, 0.075, H - 0.06), (sx * (W_ / 2 - 0.0375), sy * (D / 2 - 0.0375), 0.066 + (H - 0.06) / 2), MAH, 0.006)
            for z in (0.12, 2.02):
                box((0.081, 0.081, 0.012), (sx * (W_ / 2 - 0.0375), sy * (D / 2 - 0.0375), z), GG, 0.002)
    # Costats: plafó, vidre amb barretes i ventall
    for s in (-1, 1):
        with group((s * (W_ / 2 - 0.040), 0, 0), (0, 0, s * pi / 2)):
            box((D - 0.145, 0.040, 0.085), (0, 0, 0.115), MAH, 0.004)
            box((D - 0.149, 0.024, 0.62), (0, 0, 0.46), BURL, 0.003)
            fan(0, 0.38, 0.20, -0.0115, GG, 11, 0.008)
            box((D - 0.145, 0.040, 0.050), (0, 0, 0.785), MAH, 0.004)
            box((D - 0.140, 0.006, 1.25), (0, 0, 1.425), GC, 0.0)
            box((D - 0.145, 0.040, 0.120), (0, 0, 2.100), MAH, 0.004)
            for x in (-0.20, 0.20):
                box((0.012, 0.018, 1.245), (x, 0, 1.425), GG, 0.002)
            for z in (1.05, 1.80):
                box((D - 0.146, 0.016, 0.012), (0, 0, z), GG, 0.002)
    box((W_ - 0.149, 0.026, 2.09), (0, D / 2 - 0.040, 1.125), BURL, 0.003)
    for x in (-0.28, 0.0, 0.28):
        box((0.010, 0.010, 1.96), (x, D / 2 - 0.0565, 1.09), GG, 0.002) if x else None
    # Porta plegable de dues fulles, mig oberta
    def leaf(w):
        box((w, 0.030, 0.09), (w / 2, 0, 0.130), MAH, 0.004)
        box((w - 0.02, 0.016, 0.62), (w / 2, 0, 0.475), BURL, 0.002)
        box((w, 0.030, 0.050), (w / 2, 0, 0.800), MAH, 0.004)
        box((w - 0.05, 0.006, 1.22), (w / 2, 0, 1.425), GC, 0.0)
        box((w, 0.030, 0.060), (w / 2, 0, 2.050), MAH, 0.004)
        for x in (0.016, w - 0.016):
            box((0.034, 0.032, 1.99), (x, 0, 1.085), MAH, 0.004)
        fan(w / 2, 0.40, w * 0.36, -0.0075, GG, 9, 0.007)
    y = -D / 2 + 0.045
    a = -0.95
    with group((-W_ / 2 + 0.078, y, 0), (0, 0, a)):
        leaf(0.40)
    ex, ey = -W_ / 2 + 0.078 + 0.408 * cos(a), y + 0.408 * sin(a)
    with group((ex, ey, 0), (0, 0, -a)):
        leaf(0.40)
        pipe([(0.35, -0.014, 1.02), (0.35, -0.050, 1.04), (0.35, -0.050, 1.20), (0.35, -0.014, 1.22)], 0.0075, GG, 0.015, 8, 3)
    for z in (0.35, 1.05, 1.80):
        cyl(0.009, 0.09, (ex - 0.004, ey, z), GG, segs=10)
    # Cornisa amb rètol il·luminat
    slab(1.05, 1.05, H + 0.002, H + 0.050, LAC, 0.02, 0.005)
    slab(1.056, 1.056, H + 0.020, H + 0.031, GG, 0.022, 0.001)
    slab(0.94, 0.94, H + 0.048, H + 0.195, LAC, 0.02, 0.005)
    box((0.78, 0.016, 0.100), (0, -0.4715, H + 0.122), ALA, 0.004)
    letters("TELÉFONO", 0, -0.4790, H + 0.119, 0.058, LAC, 0.007, 1.20)
    for s in (-1, 1):
        fan(s * 0.427, H + 0.085, 0.034, -0.4695, GG, 7, 0.005)
    slab(0.80, 0.80, H + 0.193, H + 0.235, LAC, 0.02, 0.005)
    slab(0.806, 0.806, H + 0.207, H + 0.216, GG, 0.022, 0.001)
    turn([(0, 0), (0.12, 0), (0.115, -0.020), (0.07, -0.050), (0, -0.060)], ALA, (0, 0.05, H + 0.004), segs=28)
    ring(0.12, 0.008, (0, 0.05, H - 0.002), GG, a=32, b=6)
    # Telèfon de paret amb moneder
    yb = D / 2 - 0.053
    box((0.30, 0.024, 0.56), (0.05, yb - 0.010, 1.42), LAC, 0.005)
    box((0.22, 0.115, 0.36), (0.05, yb - 0.078, 1.42), BAKE, 0.014)
    box((0.226, 0.121, 0.012), (0.05, yb - 0.078, 1.285), GG, 0.003)
    box((0.226, 0.121, 0.012), (0.05, yb - 0.078, 1.555), GG, 0.003)
    with group((0.05, yb - 0.136, 1.435), DISC):
        turn([(0, 0), (0.062, 0), (0.062, 0.006), (0.058, 0.010), (0, 0.010)], LAC, segs=32)
        turn([(0, 0.009), (0.053, 0.009), (0.053, 0.012), (0, 0.012)], IVORY, segs=32)
        turn([(0, 0.0130), (0.026, 0.0130), (0.024, 0.0185), (0, 0.0190)], GG, segs=24)
        turn([(0.047, 0.0128), (0.053, 0.0128), (0.053, 0.0160), (0.048, 0.0175), (0.047, 0.0128)], GG, segs=32)
        for i in range(13):
            q = -0.5 + tau * 0.86 * i / 12
            box((0.026, 0.005 if 0 < i < 12 else 0.014, 0.003), (0.0365 * cos(q), 0.0365 * sin(q), 0.0152), GG, 0.0008, (0, 0, q))
    for i in range(3):
        box((0.040, 0.010, 0.016), (-0.010 + 0.060 * i, yb - 0.137, 1.525), CHR, 0.002)
        box((0.016 + 0.003 * i, 0.003, 0.003), (-0.010 + 0.060 * i, yb - 0.1425, 1.525), INK, 0.0)
    box((0.060, 0.020, 0.040), (0.095, yb - 0.137, 1.318), CHR, 0.004)
    hx, hy = -0.095, yb - 0.085
    pipe([(-0.055, hy, 1.545), (hx, hy, 1.545), (hx, hy - 0.035, 1.555)], 0.008, GG, 0.012, 8, 3)
    limb([(hx, hy + 0.012, 1.600, 0.013), (hx, hy, 1.565, 0.0135), (hx, hy - 0.004, 1.47, 0.0125), (hx, hy, 1.375, 0.0135), (hx, hy + 0.012, 1.340, 0.013)], BAKE, 12, 4)
    for z in (1.598, 1.342):
        turn([(0, -0.012), (0.024, -0.012), (0.030, 0.004), (0.028, 0.018), (0, 0.020)], BAKE, (hx, hy + 0.004, z), DISC, segs=20)
    pipe([(hx, hy + 0.010, 1.335), (hx - 0.01, hy, 1.20), (hx + 0.05, hy - 0.01, 1.10), (0.03, hy, 1.16), (0.05, yb - 0.075, 1.250)], 0.0045, "MAT_FnRubber", 0.06, 8, 5)
    # Lleixa amb guia i seient
    box((0.52, 0.22, 0.022), (0.10, yb - 0.115, 1.02), MAH, 0.005)
    box((0.526, 0.010, 0.010), (0.10, yb - 0.226, 1.02), GG, 0.002)
    box((0.21, 0.155, 0.045), (0.20, yb - 0.115, 1.0545), "MAT_FnBookRed", 0.004, (0, 0, 0.15))
    turn([(0, 0), (0.14, 0), (0.15, 0.008), (0.15, 0.020), (0, 0.020)], MAH, (-0.24, 0.24, 0.50), segs=30)
    turn([(0, 0.018), (0.140, 0.018), (0.148, 0.032), (0.135, 0.055), (0, 0.062)], LEATHER, (-0.24, 0.24, 0.50), segs=30, smooth=1)
    pipe([(-0.24, 0.24, 0.505), (-0.24, 0.24, 0.42), (-0.24, yb - 0.004, 0.30)], 0.016, GG, 0.06, 10, 4)


def lift_gate():
    """Portal d'ascensor amb reixa daurada de dues fulles i indicador de pisos."""
    # Marc esglaonat de marbre
    for w0, w1, top, d, m in ((0.70, 0.83, 2.33, 0.26, M), (0.82, 0.95, 2.47, 0.21, LAC), (0.94, 1.07, 2.60, 0.16, M)):
        for s in (-1, 1):
            box((w1 - w0, d, top), (s * (w0 + w1) / 2, 0, top / 2), m, 0.006)
            box((0.012, 0.010, top - 0.06), (s * (w1 - 0.020), -d / 2 - 0.002, top / 2), GG, 0.002)
    box((1.42, 0.255, 0.14), (0, 0, 2.260), M, 0.006)
    box((1.66, 0.205, 0.15), (0, 0, 2.394), LAC, 0.006)
    box((1.90, 0.155, 0.14), (0, 0, 2.529), M, 0.006)
    for w, d, z in ((1.40, 0.262, 2.205), (1.64, 0.212, 2.340), (1.88, 0.162, 2.470)):
        box((w, d, 0.012), (0, 0, z), GG, 0.002)
    # Indicador de mitja lluna
    arc_band(0, 2.394, 0.0, 0.345, 0, pi, -0.150, 0.060, LAC, 32)
    arc_band(0, 2.400, 0.300, 0.352, 0, pi, -0.162, -0.140, GG, 32)
    arc_band(0, 2.397, 0.0, 0.285, 0, pi, -0.1545, -0.145, IVORY, 32)
    box((0.72, 0.030, 0.022), (0, -0.150, 2.392), GG, 0.004)
    for i, t in enumerate(("S", "B", "1", "2", "3", "4")):
        a = pi - pi * (i + 0.5) / 6
        letters(t, 0.232 * cos(a), -0.1535, 2.400 + 0.232 * sin(a), 0.044, INK, 0.004)
    rays(0, 2.400, -0.1540, 0.055, (0.165, 0.135), 13, 0.018, 0.004, GG, 0.10, pi - 0.10)
    a = pi - pi * 2.62 / 6
    xz([(-0.016 * sin(a), 2.405 + 0.016 * cos(a)), (0.200 * cos(a), 2.400 + 0.200 * sin(a)), (0.016 * sin(a), 2.405 - 0.016 * cos(a))], -0.169, -0.1625, "MAT_RvPlasticRed")
    arc_band(0, 2.4015, 0.0, 0.048, 0, pi, -0.178, -0.150, GG, 14)
    fan(0, 2.755, 0.115, -0.02, GG, 9, 0.024)
    # Llindar i guies
    box((1.42, 0.36, 0.022), (0, 0, 0.011), G, 0.003)
    for y in (-0.030, 0.030):
        box((1.40, 0.012, 0.010), (0, y, 0.0245), BAKE, 0.001)
    box((1.402, 0.070, 0.035), (0, 0, 2.178), G, 0.003)

    def gate(s, w=0.69):
        """Fulla de reixa; `s` és el costat on queda recollida."""
        h0, h1 = 0.032, 2.158
        for x in (0.014, w - 0.014):
            box((0.028, 0.026, h1 - h0), (x, 0, (h0 + h1) / 2), GG, 0.004)
        for z, t in ((h0 + 0.045, 0.09), (0.82, 0.030), (1.36, 0.030), (h1 - 0.020, 0.04)):
            box((w - 0.05, 0.024, t), (w / 2, 0, z), GG, 0.004)
        for i in range(6):
            x = w * (i + 1) / 7
            box((0.010, 0.012, h1 - h0 - 0.10), (x, 0, (h0 + h1) / 2 + 0.02), GG, 0.002)
        # Ventalls grans encarats a la junta: tancada, la porta fa un sol sencer
        cx = w - 0.028 if s < 0 else 0.028
        a0, a1 = (pi / 2, 3 * pi / 2) if s < 0 else (-pi / 2, pi / 2)
        for r in (0.10, 0.165, 0.245):
            arc_band(cx, 1.09, r - 0.012, r, a0, a1, -0.0155, 0.0105, G if r < 0.2 else GG, 18)
        arc_band(cx, 1.09, 0.0, 0.055, a0, a1, -0.020, 0.0145, GG, 12)
        rays(cx, 1.09, -0.0085, 0.05, (0.235, 0.16), 9, 0.018, 0.009, GG, a0 + 0.12, a1 - 0.12)
        for q, z in ((1, 0.34), (-1, 1.84)):     # angles esglaonats
            for k in range(4):
                r = 0.24 - 0.055 * k
                pipe([(w / 2 - r, -0.004, z - q * 0.10), (w / 2, -0.004, z - q * 0.10 + q * r), (w / 2 + r, -0.004, z - q * 0.10)], 0.0055, G, 0.0, 6, 1)
        gx = w - 0.045 if s < 0 else 0.045
        pipe([(gx, -0.012, 0.98), (gx, -0.055, 1.00), (gx, -0.055, 1.18), (gx, -0.012, 1.20)], 0.0085, GG, 0.02, 8, 3)
    with group((-0.695, -0.030, 0)):
        gate(-1)
    with group((0.330, 0.030, 0)):
        gate(1, 0.69) if False else gate(1, 0.42)
    # Botonera
    box((0.075, 0.016, 0.20), (0.885, -0.110, 1.18), GG, 0.004)
    for z, m in ((1.225, IVORY), (1.150, "MAT_FnPilotAmber")):
        turn([(0, 0), (0.021, 0), (0.021, 0.004), (0.015, 0.006), (0, 0.006)], LAC, (0.885, -0.117, z), DISC, segs=18)
        turn([(0, 0.004), (0.013, 0.004), (0.012, 0.011), (0, 0.012)], m, (0.885, -0.117, z), DISC, segs=16)


def fortune_wheel():
    """Roda de la fortuna vertical sobre peu de lacat."""
    n, R, zc = 24, 0.70, 1.32
    cols = (VR, LAC, "MAT_FnVelvetGreen", IVORY)
    turn([(0, -0.030), (R, -0.030), (R, 0.018), (0, 0.018)], EB, (0, 0, zc), DISC, segs=n * 2)
    for i in range(n):
        a0, a1 = tau * i / n + 0.012, tau * (i + 1) / n - 0.012
        m = GG if i == 0 else ("MAT_RvPlasticRed", LAC, "MAT_RvPlasticGreen")[i % 3]
        arc_band(0, zc, 0.235, R - 0.055, a0, a1, -0.0215, -0.0125, m, 3)
        a = tau * i / n
        cyl(0.0075, 0.060, (0.672 * cos(a), -0.042, zc + 0.672 * sin(a)), GG, DISC, 8)
        b = tau * (i + 0.5) / n
        with group((0.555 * cos(b), 0, zc + 0.555 * sin(b)), (0, pi / 2 - b, 0)):
            letters(("100", "5", "20", "2", "10", "5", "50", "2")[i % 8], 0, -0.0205, 0, 0.050, LAC if i == 0 else IVORY, 0.004)
    ring(R - 0.004, 0.018, (0, -0.012, zc), GG, DISC, a=72, b=8)
    ring(R - 0.058, 0.006, (0, -0.020, zc), GG, DISC, a=60, b=6)
    turn([(0, 0.018), (0.235, 0.018), (0.235, 0.030), (0.215, 0.036), (0, 0.036)], LAC, (0, 0, zc), DISC, segs=40)
    rays(0, zc, -0.0350, 0.07, (0.215, 0.155), 24, 0.020, 0.010, GG)
    turn([(0, 0.035), (0.080, 0.035), (0.082, 0.045), (0.050, 0.062), (0.030, 0.085), (0, 0.092)], GG, (0, 0, zc), DISC, segs=28, smooth=1)
    # Peu: dos muntants corbs, eix i base esglaonada
    slab(0.96, 0.52, 0.0, 0.050, LAC, 0.06, 0.006, (0, 0.10))
    slab(0.78, 0.40, 0.048, 0.095, LAC, 0.05, 0.006, (0, 0.10))
    slab(0.788, 0.408, 0.055, 0.064, GG, 0.052, 0.001, (0, 0.10))
    for s in (-1, 1):
        prof = [(s * 0.34, 0.090), (s * 0.24, 0.090), (s * 0.15, 0.45), (s * 0.05, 1.00), (s * 0.012, 1.42), (s * 0.075, 1.42), (s * 0.13, 1.00), (s * 0.23, 0.45)]
        xz(prof, 0.055, 0.125, EB, 0.006)
        pipe([(s * 0.29, 0.054, 0.10), (s * 0.19, 0.054, 0.45), (s * 0.09, 0.054, 1.00), (s * 0.045, 0.054, 1.40)], 0.006, GG, 0.10, 6, 4)
    turn([(0, -0.140), (0.055, -0.140), (0.060, -0.130), (0.060, -0.026), (0, -0.026)], G, (0, 0, zc), DISC, segs=24)
    fan(0, 0.105, 0.13, 0.054, GG, 9, 0.012)
    box((0.50, 0.050, 0.05), (0, 0.09, 0.125), EB, 0.005)
    # Llengüeta de cuir i corona
    pipe([(0, 0.090, 1.40), (0, 0.090, 2.10), (0, 0.02, 2.135), (0, -0.045, 2.10)], 0.014, GG, 0.05, 10, 4)
    xz([(-0.018, 2.105), (0.018, 2.105), (0.010, 1.985), (-0.010, 1.985)], -0.048, -0.042, "MAT_FnLeather")
    fan(0, 2.135, 0.10, 0.030, GG, 9, 0.014)


_ = (sheet, CHR, xy, stack)

TAGS = ["casino", "art déco", "bar", "hotel"]
ASSETS = {
    "RV_CasinoBarStraight": (bar_straight, "Mòdul recte de barra de bar de 2 m; el client és a -Y i encaixa per x = ±1", "terra", TAGS + ["modular"]),
    "RV_CasinoBarCorner": (bar_corner, "Cantonada corba de la barra: enllaça un tram a -X i un altre a +Y", "terra", TAGS + ["modular"]),
    "RV_CasinoBackBar": (back_bar, "Ampoller il·luminat de mirall esglaonat; va contra la paret (y = 0)", "terra", TAGS),
    "RV_CasinoJukebox": (jukebox, "Gramola d'arc amb tubs de llum i discos a la vista", "terra", TAGS + ["música"]),
    "RV_CasinoCashRegister": (cash_register, "Caixa registradora daurada amb el calaix obert", "sobretaula", TAGS + ["botiga"]),
    "RV_CasinoRopePosts": (rope_posts, "Dos pals daurats amb cordó de vellut", "terra", ["casino", "art déco", "teatre", "museu", "hotel"]),
    "RV_CasinoCloakroom": (cloakroom, "Taquilla de guarda-roba amb abrics i barrets", "terra", ["casino", "art déco", "teatre", "hotel", "vestíbul"]),
    "RV_CasinoPhoneBooth": (phone_booth, "Cabina telefònica interior amb porta plegable mig oberta", "terra", ["casino", "art déco", "hotel", "estació", "vestíbul"]),
    "RV_CasinoLiftGate": (lift_gate, "Portal d'ascensor amb reixa daurada mig oberta i indicador de pisos", "terra", ["casino", "art déco", "hotel", "ajuntament", "vestíbul"]),
    "RV_CasinoFortuneWheel": (fortune_wheel, "Roda de la fortuna vertical", "terra", ["casino", "art déco", "fira"]),
}
