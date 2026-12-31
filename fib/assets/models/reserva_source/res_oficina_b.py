"""Correus, projeccions, càlcul i comandament (segona part de l'oficina)."""
import random
from math import cos, pi, sin, tau

import mansion_builder_lib as L
from furn_home_small import frame
from furn_lib import (add, ball, bar, box, caster, cushion, cyl, group, knob, label, pipe, pull, ring, sheet, turn)
from furn_ward import crt
from mathutils import Vector, noise
from res_oficina_lib import (INK, OLD, PAPER, crumple, letter, page, parcel, pile, printed, prism, reel, rrect, screw, shell, text)

FAMILY = "institucional"
STEEL, CHROME, BLACK, OAK, IRON, BRASS = "MAT_FnSteel", "MAT_FnChrome", "MAT_FnBakelite", "MAT_FnOak", "MAT_FnIron", "MAT_FnBrass"
GREY, SHADOW, ALU, PLAST, WALNUT = "MAT_FnEnamelGrey", "MAT_FnShadow", "MAT_RvAluminium", "MAT_FnPlastic", "MAT_FnWalnut"


def mimeograph():
    """Multicopista de tambor amb maneta, safates i pila de còpies."""
    b = "MAT_FnBlack"
    box((0.44, 0.34, 0.030), (0, 0, 0.022), b, 0.008)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(0.014, 0.012, (sx * 0.19, sy * 0.14, 0.006), "MAT_FnRubber", segs=10)
        prism([(-0.13, 0.036), (0.13, 0.036), (0.12, 0.10), (0.055, 0.29), (0.0, 0.325), (-0.055, 0.29), (-0.12, 0.10)], sx * 0.165 - 0.011, sx * 0.165 + 0.011, "MAT_FnMachineGreen", "x", 0.005, segs=2)
        cyl(0.030, 0.012, (sx * 0.179, 0, 0.215), STEEL, (0, pi / 2, 0), 18, 0.003)
    cyl(0.098, 0.290, (0, 0, 0.215), STEEL, (0, pi / 2, 0), 40, 0.003)
    cyl(0.1005, 0.225, (0, 0, 0.215), "MAT_FnFolder", (0, pi / 2, 0), 40)
    box((0.235, 0.022, 0.014), (0, -0.030, 0.3125), STEEL, 0.003, (0.30, 0, 0))
    cyl(0.026, 0.285, (0, 0.0, 0.082), "MAT_FnRubber", (0, pi / 2, 0), 18)
    pipe([(0.183, 0, 0.215), (0.215, 0, 0.215), (0.222, -0.05, 0.150), (0.225, -0.062, 0.135)], 0.008, STEEL, 0.02, 10)
    turn([(0, 0), (0.012, 0), (0.015, 0.02), (0.012, 0.055), (0.015, 0.075), (0, 0.080)], OAK, (0.220, -0.060, 0.135), (0, pi / 2, 0), 14)
    for s, a in ((-1, 0.13), (1, -0.20)):
        with group((0, s * 0.165, 0.105 if s < 0 else 0.125), (-a if s > 0 else a, 0, 0)):
            box((0.26, 0.31, 0.004), (0, s * 0.150, 0), STEEL, 0.001)
            for q in (-1, 1):
                box((0.004, 0.29, 0.032), (q * 0.122, s * 0.150, 0.016), STEEL, 0.001)
            for i in range(5 if s > 0 else 9):
                box((0.21, 0.27, 0.0035), (0.004 * (i % 3 - 1), s * 0.150, 0.0042 + 0.0038 * i), PAPER if i % 4 else OLD, 0.0, (0, 0, 0.03 * ((i * 7) % 5 - 2)))
    cyl(0.021, 0.045, (0.10, 0.055, 0.342), "MAT_FnRed", (0.5, 0, 0), 14, 0.004)
    text("COPIAS", 0.028, (0, -0.1712, 0.022), "MAT_FnGilt")


def stamp_set():
    """Carrusel de tampons de fusta amb coixinet de tinta i safata."""
    box((0.30, 0.20, 0.014), (0, 0, 0.008), WALNUT, 0.005)
    with group((-0.075, 0.015, 0.015)):
        turn([(0, 0), (0.040, 0), (0.042, 0.006), (0.012, 0.014), (0.007, 0.03), (0.007, 0.150), (0.012, 0.156), (0.008, 0.170), (0, 0.172)], BRASS, segs=24)
        turn([(0, 0), (0.052, 0), (0.054, 0.004), (0.052, 0.008), (0, 0.008)], WALNUT, (0, 0, 0.115), segs=26)
        for k in range(8):
            if k == 6:
                continue
            a = tau * k / 8 + 0.2
            with group((cos(a) * 0.050, sin(a) * 0.050, 0.030), (0, 0, a)):
                box((0.018, 0.034, 0.012), (0, 0, 0.012), OAK, 0.002)
                box((0.016, 0.030, 0.004), (0, 0, 0.0045), "MAT_FnRed", 0.0)
                turn([(0, 0), (0.0080, 0), (0.0050, 0.014), (0.0055, 0.040), (0.0105, 0.058), (0.0095, 0.072), (0, 0.076)], ("MAT_RvMahogany", OAK, "MAT_RvEbony")[k % 3], (0, 0, 0.017), segs=12)
                box((0.022, 0.012, 0.004), (-0.004, 0, 0.0855), BRASS, 0.001)
    with group((0.075, 0.035, 0.0152), (0, 0, 0.10)):
        box((0.105, 0.070, 0.011), (0, 0, 0.0058), "MAT_FnBlack", 0.003)
        box((0.092, 0.057, 0.003), (0, 0, 0.0118), "MAT_FnBookBlue", 0.0008)
        with group((0, 0.036, 0.012), (1.15, 0, 0)):
            box((0.105, 0.070, 0.006), (0, 0.035, 0.0), "MAT_FnBlack", 0.002)
    with group((0.055, -0.060, 0.0155), (0, 0, -0.5)):
        box((0.034, 0.048, 0.012), (0, 0, 0.011), OAK, 0.002)
        box((0.030, 0.044, 0.004), (0, 0, 0.0030), "MAT_FnRed", 0.0)
        turn([(0, 0), (0.010, 0), (0.006, 0.016), (0.007, 0.045), (0.013, 0.064), (0.012, 0.080), (0, 0.085)], "MAT_RvEbony", (0, 0, 0.016), segs=14)


def letter_trays():
    """Safates de filferro de dos pisos amb papers i cartes."""
    for z in (0.012, 0.115):
        for zz, r in ((z, 0.0028), (z + 0.052, 0.0032)):
            pipe([(x, y, zz) for x, y in ((-0.13, 0.17), (-0.13, -0.17), (0.13, -0.17), (0.13, 0.17), (-0.13, 0.17))], r, "MAT_FnBlack", 0.02, 6, 3)
        for i in range(9):
            x = -0.112 + 0.028 * i
            pipe([(x, -0.17, z + 0.018 * 0), (x, 0.17, z), (x, 0.17, z + 0.052)], 0.0016, "MAT_FnBlack", 0.008, 5, 2)
        for s in (-1, 1):
            for i in range(9):
                y = -0.14 + 0.035 * i
                pipe([(s * 0.13, y, z), (s * 0.13, y, z + 0.052)], 0.0016, "MAT_FnBlack", segs=5)
        pile(0.0, 0.0, z + 0.003, 5 if z < 0.05 else 8, int(z * 100), 0.006)
    for sx in (-1, 1):
        for sy in (-1, 1):
            pipe([(sx * 0.133, sy * 0.135, 0.0), (sx * 0.133, sy * 0.135, 0.168)], 0.0036, "MAT_FnBlack", segs=8)
    with group((0.01, -0.02, 0.171), (0.02, 0, 0.5)):
        letter(0.16, 0.10, OLD, 2)


def shredder():
    """Destructora de papers dels 70 sobre cubell, amb tires penjant."""
    g = "MAT_FnGrey"
    for s in (-1, 1):
        box((0.014, 0.32, 0.50), (s * 0.193, 0, 0.262), g, 0.004)
        for y in (-0.12, 0.12):
            cyl(0.014, 0.014, (s * 0.193, y, 0.0068), "MAT_FnRubber", segs=10)
    box((0.374, 0.012, 0.50), (0, 0.152, 0.262), g, 0.002)
    box((0.374, 0.300, 0.014), (0, 0, 0.026), g, 0.002)
    # Cubell que es treu, mig sortit
    with group((0.0, -0.075, 0.035)):
        rng = random.Random(3)
        for s in (-1, 1):
            box((0.008, 0.26, 0.34), (s * 0.160, 0, 0.170), PLAST, 0.003)
            box((0.310, 0.008, 0.34), (0, s * 0.127, 0.170), PLAST, 0.002)
        box((0.316, 0.250, 0.006), (0, 0, 0.004), PLAST, 0.0)
        box((0.10, 0.004, 0.024), (0, -0.1320, 0.285), SHADOW, 0.001)
        sheet(lambda u, v: Vector(((u - 0.5) * 0.305, (v - 0.5) * 0.242, 0.285 + 0.05 * sin(pi * u) * sin(pi * v) + 0.018 * noise.noise(Vector((u * 9, v * 9, 2))))), 12, 10, 0.004, PAPER, 15)
        for i in range(46):
            x, y = rng.uniform(-0.13, 0.13), rng.uniform(-0.10, 0.10)
            a, z = rng.uniform(0, tau), 0.300 + 0.045 * (1 - (x / 0.15) ** 2) * (1 - (y / 0.12) ** 2)
            ln = rng.uniform(0.03, 0.06)
            pts = [Vector((x + cos(a) * ln * t, y + sin(a) * ln * t, z + 0.022 * sin(pi * (t + 1) / 2 * rng.uniform(0.7, 1.0)) - 0.006)) for t in (-1, -0.4, 0.2, 0.8)]
            sheet(lambda u, v, pts=pts, a=a: pts[int(round(v * 3))] + Vector((-sin(a), cos(a), 0)) * (u - 0.5) * 0.005, 1, 3, 0.0006, PAPER if i % 4 else OLD)
    # Capçal
    prism([(-0.180, 0.515), (0.172, 0.515), (0.172, 0.640), (0.130, 0.668), (-0.090, 0.668), (-0.180, 0.610)], -0.212, 0.212, PLAST, "x", 0.010, segs=3)
    prism(rrect(0.30, 0.034, 0.012, 0, 0.010), 0.660, 0.6700, SHADOW, "z")
    for s in (-1, 1):
        box((0.32, 0.010, 0.010), (0, 0.010 + s * 0.024, 0.670), STEEL, 0.003)
    sheet(lambda u, v: Vector((-0.09 + 0.21 * u, 0.010 + 0.040 * v * v, 0.655 + 0.19 * v)), 3, 6, 0.0009, PAPER)
    for i, m in enumerate(("MAT_RvPlasticGreen", "MAT_RvPlasticRed")):
        box((0.030, 0.018, 0.010), (0.12 + 0.040 * i, -0.137, 0.641), m, 0.003, (0.575, 0, 0))
    rng = random.Random(8)
    for i in range(15):
        x = -0.13 + 0.0185 * i
        ln, q = rng.uniform(0.05, 0.13), rng.uniform(-0.03, 0.03)
        sheet(lambda u, v, x=x, ln=ln, q=q: Vector((x + 0.005 * u + q * v * v, -0.02 + q * 0.6 * sin(v * 3), 0.520 - ln * v)), 1, 4, 0.0006, PAPER)


def bin_full():
    """Paperera de xapa plena a vessar, amb boles de paper per terra."""
    m = "MAT_FnEnamelGreen"
    turn([(0, 0.004), (0.118, 0.004), (0.122, 0.0), (0.126, 0.010), (0.155, 0.330), (0.160, 0.336), (0.158, 0.342), (0.151, 0.338), (0.120, 0.016), (0, 0.016)], m, segs=36, angle=50)
    for z, r in ((0.07, 0.1318), (0.275, 0.1505)):
        ring(r, 0.0032, (0, 0, z), m, a=36, b=6)
    rng = random.Random(12)
    for i in range(17):
        a, r = rng.uniform(0, tau), rng.uniform(0.03, 0.105)
        crumple(rng.uniform(0.036, 0.052), (cos(a) * r, sin(a) * r, 0.285 + 0.075 * (1 - r / 0.12) + rng.uniform(0, 0.03)), i, PAPER if i % 4 else OLD)
    with group((-0.02, 0.045, 0.455), (1.25, 0.12, 0.35)):
        page(0, 0, 0, 0.3, 4, curl=0.05, lines=5)
    for i, (x, y) in enumerate(((0.24, -0.12), (-0.21, -0.17), (0.17, -0.26), (-0.28, 0.06))):
        crumple(0.042, (x, y, 0.034), 30 + i)
    page(-0.10, -0.30, 0.0005, 0.7, 9, curl=0.04, lines=4)
    with group((0.11, 0.05, 0.39), (0.0, 0.6, 0.4)):
        cyl(0.022, 0.20, (0, 0, 0), "MAT_FnFolder", (0.4, 0, 0), 14)


def post_window():
    """Finestreta de correus: marc de fusta, barrots de llautó i taulell."""
    m, w = WALNUT, 1.06
    box((w, 0.10, 0.80), (0, -0.052, 0.402), m, 0.004)
    for x in (-0.255, 0.255):
        frame_ = [(-0.215, 0.10), (0.215, 0.10), (0.215, 0.70), (-0.215, 0.70)]
        for (a, b), (c, d) in zip(frame_, frame_[1:] + frame_[:1]):
            bar((x + a, -0.106, b), (x + c, -0.106, d), 0.030, 0.016, m, 0.006)
    box((w + 0.06, 0.135, 0.10), (0, -0.068, 0.052), m, 0.010)
    prism([(-0.36, 0.835), (-0.002, 0.835), (-0.002, 0.800), (-0.34, 0.800)], -w / 2 - 0.05, w / 2 + 0.05, m, "x", 0.007, segs=2)
    for s in (-1, 1):
        prism([(-0.10, 0.800), (-0.30, 0.800), (-0.29, 0.765), (-0.20, 0.725), (-0.145, 0.65), (-0.135, 0.56), (-0.10, 0.54)], s * 0.44 - 0.022, s * 0.44 + 0.022, m, "x", 0.006)
    # Marc amb arc
    for s in (-1, 1):
        box((0.11, 0.10, 0.99), (s * 0.475, -0.052, 1.33), m, 0.006)
        box((0.060, 0.018, 0.85), (s * 0.475, -0.109, 1.30), m, 0.006)
    arch = [(-0.424, 1.45)] + [(-cos(pi * i / 16) * 0.400, 1.45 + sin(pi * i / 16) * 0.24) for i in range(17)] + [(0.424, 1.45)]
    prism(arch + [(0.424, 1.825), (-0.424, 1.825)], -0.098, -0.008, m, "y", 0.0)
    box((w + 0.04, 0.13, 0.05), (0, -0.066, 1.845), m, 0.010)
    box((w + 0.10, 0.17, 0.035), (0, -0.086, 1.885), m, 0.012, segs=3)
    box((0.46, 0.012, 0.085), (0, -0.103, 1.762), BRASS, 0.004)
    text("CORREOS", 0.062, (0, -0.1102, 1.762), INK)
    # Reixa
    y = -0.055
    for i in range(9):
        x = -0.32 + 0.08 * i
        top = 1.45 + 0.24 * (1 - (x / 0.40) ** 2) ** 0.5
        low = 0.838 if abs(x) > 0.18 else 1.095
        pipe([(x, y, low), (x, y, top + 0.006)], 0.0068, BRASS, segs=9)
        for z in (1.22, 1.40):
            ball(0.0115, (x, y, z), BRASS, segs=8)
    for z in (1.095, 1.45):
        box((0.845, 0.010, 0.022), (0, y, z), BRASS, 0.003)
    pipe([(cos(pi * i / 12) * 0.12, y, 1.452 + sin(pi * i / 12) * 0.12) for i in range(13)], 0.0055, BRASS, 0, 8, 1)
    for s in (-1, 1):
        box((0.018, 0.022, 0.255), (s * 0.200, y, 0.965), BRASS, 0.003)
    # Porteta de guillotina mig abaixada i safata gastada
    box((0.378, 0.006, 0.135), (0, y + 0.012, 1.045), "MAT_FnGlassDirty", 0.0)
    box((0.384, 0.016, 0.020), (0, y + 0.012, 0.972), BRASS, 0.004)
    knob(0, y + 0.004, 0.972, 0.010, BRASS)
    turn([(0, 0.006), (0.10, 0.0015), (0.115, 0.0), (0.115, 0.004), (0.10, 0.006), (0, 0.0075)], BRASS, (0, -0.215, 0.8345), segs=30)
    with group((-0.33, -0.20, 0.8355), (0, 0, 0.4)):
        letter(0.16, 0.10, OLD, 2)
    with group((0.34, -0.22, 0.8355)):
        turn([(0, 0), (0.032, 0), (0.034, 0.010), (0.030, 0.020), (0, 0.020)], IRON, segs=18)
        turn([(0, 0), (0.007, 0), (0.007, 0.03), (0.015, 0.05), (0.013, 0.085), (0, 0.09)], OAK, (0, 0, 0.019), segs=12)


def pigeonholes():
    """Casellers de correu de fusta amb cartes i etiquetes."""
    m, w, h, d, z0 = OAK, 1.24, 1.10, 0.30, 0.78
    for s in (-1, 1):
        box((0.024, d, h), (s * (w / 2 - 0.012), 0, z0 + h / 2), m, 0.004)
    for z in (z0, z0 + h):
        box((w + 0.03, d + 0.02, 0.024), (0, 0, z), m, 0.006)
    box((w - 0.05, 0.012, h - 0.03), (0, d / 2 - 0.010, z0 + h / 2), m, 0.0)
    cols, rows = 7, 6
    cw, ch = (w - 0.048) / cols, (h - 0.024) / rows
    for c in range(1, cols):
        box((0.010, d - 0.030, h - 0.030), (-w / 2 + 0.024 + cw * c, -0.004, z0 + h / 2), m, 0.0)
    for r in range(1, rows):
        box((w - 0.052, d - 0.026, 0.010), (0, -0.004, z0 + 0.012 + ch * r), m, 0.0)
    rng = random.Random(6)
    for r in range(rows):
        for c in range(cols):
            x, z = -w / 2 + 0.024 + cw * (c + 0.5), z0 + 0.012 + ch * r + 0.0065
            box((0.060, 0.003, 0.0066), (x, -d / 2 + 0.0095, z - 0.0068), PAPER, 0.0)
            kind = rng.random()
            if kind < 0.45:
                zz = z
                for i in range(rng.randint(2, 7)):
                    t = rng.uniform(0.002, 0.008)
                    box((cw * rng.uniform(0.62, 0.84), rng.uniform(0.17, 0.23), t), (x + rng.uniform(-0.008, 0.008), -0.02 + rng.uniform(-0.035, 0.01), zz + t / 2), rng.choice((PAPER, OLD, PAPER, "MAT_FnFolder")), 0.0, (0, 0, rng.uniform(-0.08, 0.08)))
                    zz += t + 0.0004
            elif kind < 0.75:
                for i in range(rng.randint(2, 5)):
                    box((0.0035, 0.20, ch * rng.uniform(0.60, 0.76)), (x - 0.045 + 0.020 * i, -0.03, z + ch * 0.375), rng.choice((PAPER, OLD)), 0.0, (0, 0.16, 0))
    # Potes amb travessers i un calaix ample
    for sx in (-1, 1):
        for sy in (-1, 1):
            prism([(-0.024, 0), (0.024, 0), (0.030, z0 - 0.012), (-0.030, z0 - 0.012)], sx * (w / 2 - 0.04) - 0.026, sx * (w / 2 - 0.04) + 0.026, m, "x", 0.005)
            P_last = add.__globals__["P"][-1]
            P_last.location.y += sy * (d / 2 - 0.035)
        box((0.022, d - 0.12, 0.06), (sx * (w / 2 - 0.04), 0, 0.18), m, 0.003)
    box((w - 0.12, 0.024, 0.05), (0, 0.0, 0.18), m, 0.003)
    box((w - 0.13, d - 0.05, 0.13), (0, 0.0, z0 - 0.078), m, 0.003)
    for s in (-1, 1):
        box((0.52, 0.014, 0.10), (s * 0.272, -d / 2 + 0.020, z0 - 0.078), m, 0.004)
        pull(s * 0.272, -d / 2 + 0.013, z0 - 0.078, 0.10, BRASS, out=0.022)


def mail_sack(open_=True):
    """Sac de correu dret, mig enfonsat, amb cartes que vessen."""
    m = "MAT_RvCanvasSand"

    def fn(u, v):
        a = tau * u
        r = 0.02 + 0.265 * min(1, v * 5) ** 0.5 if v < 0.2 else 0.285 - 0.05 * max(0, v - 0.45) - 0.075 * max(0, (v - 0.72) / 0.28) ** 1.5
        r *= 1 + 0.06 * sin(2 * a + 0.6) + 0.035 * sin(5 * a + v * 6) * v + 0.020 * sin(11 * a + 2) * max(0, v - 0.4)
        r += 0.018 * noise.noise(Vector((cos(a) * 2, sin(a) * 2, v * 5)))
        z = 0.004 + 0.72 * max(0.0, (v - 0.12) / 0.88) ** 1.0 - 0.05 * max(0, v - 0.8) / 0.2 * (1 + sin(a + 0.8))
        slump = 0.05 * sin(v * 7.0)
        return Vector((cos(a) * r * 1.02 + 0.10 * v * v, sin(a) * r * 0.84 + slump * 0.3, max(0.004, z)))
    sack = sheet(fn, 36, 22, 0.006, m, 60)
    pts = [fn(i / 24, 0.90) for i in range(25)]
    c = sum(pts[:-1], Vector()) / 24
    pipe([c + (p - c) * 1.03 for p in pts], 0.006, "MAT_RvRope", 0, 6, 1)
    pipe([c + (pts[17] - c) * 1.03, c + (pts[17] - c) * 1.25 + Vector((0, 0, -0.10)), c + (pts[17] - c) * 1.32 + Vector((0.02, 0, -0.26))], 0.006, "MAT_RvRope", 0.05, 6)
    # Les lletres pintades s'adapten a la panxa del sac
    o = text("CORREOS", 0.095, (0, 0, 0), "MAT_FnBookRed", (0, 0, 0))
    for v in o.data.vertices:
        x, z, k = v.co.x + 0.02, v.co.y + 0.36, v.co.z
        ok, hit, _, _ = sack.ray_cast(Vector((x, -1.0, z)), Vector((0, 1, 0)))
        v.co = Vector((x, (hit.y if ok else -0.22) - 0.0035 - k, z))
    rng = random.Random(4)
    for i in range(17):
        a, r = rng.uniform(0, tau), rng.uniform(0, 0.13)
        with group((0.10 + cos(a) * r, sin(a) * r * 0.8, 0.625 + 0.05 * (1 - r / 0.13) + 0.004 * i), (rng.uniform(-0.8, 0.8), rng.uniform(-0.8, 0.8), a)):
            letter(rng.uniform(0.15, 0.20), rng.uniform(0.10, 0.12), PAPER if i % 3 else OLD, i)
    for i, (x, y) in enumerate(((0.30, -0.26), (0.18, -0.38), (0.40, -0.12), (-0.12, -0.38), (0.32, -0.36))):
        with group((x, y, 0.0006 + 0.0036 * i), (0, 0, 1.3 * i)):
            letter(0.17, 0.11, PAPER if i % 2 else OLD, 50 + i)


def parcel_scale():
    """Bàscula de paquets amb esfera, plat i un paquet a sobre."""
    m = "MAT_FnMachineGreen"
    shell([(0.36, 0.44, 0.012, 0.03), (0.37, 0.45, 0.020, 0.035), (0.36, 0.44, 0.070, 0.035), (0.30, 0.36, 0.098, 0.04), (0.26, 0.30, 0.104, 0.04)], m, 45)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(0.017, 0.016, (sx * 0.145, sy * 0.18, 0.0078), "MAT_FnRubber", segs=12)
    cyl(0.028, 0.05, (0, -0.045, 0.118), STEEL, segs=16)
    prism(rrect(0.42, 0.34, 0.03, 0, -0.045), 0.140, 0.150, STEEL, "z", 0.003)
    for i in range(6):
        box((0.36, 0.007, 0.004), (0, -0.165 + 0.048 * i, 0.1512), STEEL, 0.0015)
    prism([(0.135, 0.09), (0.205, 0.08), (0.200, 0.36), (0.150, 0.36)], -0.045, 0.045, m, "x", 0.010, segs=2)
    with group((0, 0.165, 0.485), (-0.10, 0, 0)):
        turn([(0, -0.045), (0.135, -0.045), (0.160, -0.030), (0.166, 0.0), (0.166, 0.035), (0.158, 0.046), (0.148, 0.042), (0.148, 0.030), (0, 0.030)], m, (0, 0, 0), (pi / 2, 0, 0), 44, 45)
        ring(0.153, 0.006, (0, -0.044, 0), CHROME, (pi / 2, 0, 0), 40, 7)
        cyl(0.147, 0.004, (0, -0.0325, 0), PAPER, (pi / 2, 0, 0), 40)
        for k in range(41):
            a = tau * k / 41 + pi / 2
            big = k % 5 == 0
            box((0.0030 if big else 0.0014, 0.001, 0.018 if big else 0.009), (cos(a) * (0.132 if big else 0.136), -0.0352, sin(a) * (0.132 if big else 0.136)), INK, 0.0, (0, -a + pi / 2, 0))
        for k in range(8):
            a = pi / 2 - tau * k * 5 / 41
            text(str(k * 5), 0.024, (cos(a) * 0.106, -0.0352, sin(a) * 0.106), INK)
        text("KILOS", 0.018, (0, -0.0352, -0.045), "MAT_FnRed")
        with group((0, -0.039, 0), (0, 1.15, 0)):
            prism([(-0.006, -0.035), (0.006, -0.035), (0.0014, 0.118), (-0.0014, 0.118)], -0.001, 0.001, "MAT_FnRed", "y")
        cyl(0.011, 0.007, (0, -0.040, 0), BRASS, (pi / 2, 0, 0), 14)
        cyl(0.149, 0.0025, (0, -0.0465, 0), "MAT_FnGlassClear", (pi / 2, 0, 0), 40)
    parcel((0.24, 0.17, 0.12), (0.02, -0.06, 0.1535), 0.25, 4)


def parcels():
    """Paquets lligats amb cordill, apilats."""
    parcel((0.46, 0.34, 0.24), (-0.08, 0.03, 0), 0.08, 1)
    parcel((0.34, 0.26, 0.17), (-0.13, 0.02, 0.247), -0.20, 2, "MAT_FnFolder")
    parcel((0.22, 0.15, 0.10), (-0.10, 0.02, 0.424), 0.35, 3)
    parcel((0.28, 0.22, 0.30), (0.33, 0.05, 0), -0.15, 4)
    parcel((0.30, 0.20, 0.09), (0.12, -0.28, 0), 0.40, 5, "MAT_FnFolder")
    with group((-0.24, -0.30, 0.031), (0, 0, 0.7)):
        pipe([(-0.26, 0, 0), (0.26, 0, 0)], 0.031, "MAT_FnCard", segs=18)
        for x in (-0.2, 0.0, 0.2):
            ring(0.0320, 0.0022, (x, 0, 0), "MAT_RvRope", (0, pi / 2, 0), 20, 5)


def school_map():
    """Mapa físic emmarcat amb vidre brut; paret, z = 0 al centre."""
    box((1.30, 0.012, 0.98), (0, -0.007, 0), WALNUT, 0.0)
    frame(1.36, 1.04, 0.060, 0.045, WALNUT, 0.0, -0.001)
    frame(1.25, 0.93, 0.014, 0.020, BRASS, 0.0, -0.0135)
    printed(1.236, 0.916, (0, -0.0155, 0), "MAT_RvTex_mapa_escolar")
    box((1.236, 0.0025, 0.916), (0, -0.0220, 0), "MAT_RvGlassPane", 0.0)
    box((0.20, 0.004, 0.030), (0, -0.0455, -0.489), BRASS, 0.001)
    for s in (-1, 1):
        screw(s * 0.088, -0.0476, -0.489, 0.004, STEEL)


def map_roller():
    """Mapa escolar enrotllable penjat d'un llistó; paret, z = 0 a dalt."""
    for z, r in ((-0.03, 0.017), (-0.995, 0.015)):
        y = -0.030 if z > -0.5 else -0.036
        cyl(r, 1.30, (0, y, z), OAK, (0, pi / 2, 0), 16)
        for s in (-1, 1):
            turn([(0, 0), (r * 1.2, 0), (r * 1.5, 0.012), (r * 0.9, 0.026), (0, 0.032)], "MAT_FnBlack", (s * 0.648, y, z), (0, s * pi / 2, 0), 14)
    o = sheet(lambda u, v: Vector(((u - 0.5) * 1.24, -0.034 - 0.010 * sin(pi * v) + 0.004 * sin(u * 7 + v * 3) * sin(pi * v), -0.047 - 0.934 * v)), 12, 12, 0.001, "MAT_FnLinen")
    o = printed(1.18, 0.88, (0, -0.0505, -0.51), "MAT_RvTex_mapa_escolar")
    # La làmina segueix la tela: mateixa malla corbada amb UV pròpies
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=9, use_grid_fill=True)
    for v in bm.verts:
        u, k = v.co.x / 1.24 + 0.5, (0.51 - v.co.z - 0.047) / 0.934
        v.co.y = 0.0505 - 0.0395 - 0.010 * sin(pi * k) + 0.004 * sin(u * 7 + k * 3) * sin(pi * k)
    bm.to_mesh(o.data)
    bm.free()
    L._shade(o, 60)
    pipe([(-0.42, -0.03, -0.012), (0, -0.012, 0.115), (0.42, -0.03, -0.012)], 0.0028, "MAT_RvRope", 0.01, 6)
    turn([(0, 0), (0.014, 0), (0.014, 0.004), (0.004, 0.007), (0.004, 0.022), (0.009, 0.026), (0, 0.030)], IRON, (0, 0.0, 0.112), (pi / 2, 0, 0), 12)


def detective_board():
    """Tauler de suro amb fotos, notes i fils vermells; paret, z = 0 al centre."""
    w, h = 1.50, 0.98
    box((w - 0.05, 0.014, h - 0.05), (0, -0.010, 0), "MAT_FnCork", 0.0)
    frame(w, h, 0.045, 0.034, OAK, 0.0, -0.001)
    y = -0.0186
    mat = "MAT_RvTex_fotos_caso"
    spots = [(-0.55, 0.26, 0.17, 0), (-0.20, 0.30, 0.15, 1), (0.02, -0.02, 0.22, 2), (0.50, 0.27, 0.18, 3), (-0.56, -0.13, 0.19, 5), (-0.27, -0.29, 0.16, 6), (0.33, -0.27, 0.20, 4), (0.56, -0.09, 0.17, 7), (0.22, 0.32, 0.14, 0)]
    rng = random.Random(2)
    pins = []
    for i, (x, z, s, k) in enumerate(spots):
        a = rng.uniform(-0.10, 0.10)
        with group((x, y - 0.0016 * (i % 3), z), (0.03, a, 0)):
            box((s, 0.0008, s), (0, 0.0009, 0), PAPER, 0.0)
            printed(s * 0.99, s * 0.99, (0, -0.0008, 0), mat, uv=(k % 4 / 4 + 0.003, 0.503 - 0.5 * (k // 4), k % 4 / 4 + 0.247, 0.997 - 0.5 * (k // 4)))
        pins.append((x, y - 0.013, z + s * 0.44))
    for i, (x, z, s, m) in enumerate(((-0.38, 0.05, 0.10, "MAT_RvPlasticYellow"), (0.27, 0.07, 0.11, PAPER), (-0.05, -0.33, 0.12, OLD), (0.60, -0.33, 0.09, "MAT_RvPlasticYellow"), (-0.40, 0.38, 0.08, PAPER))):
        with group((x, y - 0.0012, z), (0.05, rng.uniform(-0.15, 0.15), 0)):
            box((s, 0.0010, s * 1.1), (0, 0, 0), m, 0.0)
            for q in range(4):
                box((s * rng.uniform(0.45, 0.8), 0.0008, 0.0045), (-s * 0.04, -0.0012, s * (0.25 - 0.17 * q)), INK, 0.0)
        pins.append((x, y - 0.012, z + s * 0.44))
    for i, p in enumerate(pins):
        turn([(0, -0.008), (0.0012, -0.008), (0.0012, 0.0), (0.0055, 0.002), (0.0040, 0.007), (0.0062, 0.012), (0, 0.014)], ("MAT_RvPlasticRed", "MAT_RvPlasticBlue", "MAT_RvPlasticWhite")[i % 3], p, (pi / 2, 0, 0), 9)
    for a, b in ((0, 2), (1, 2), (3, 2), (4, 2), (5, 2), (2, 7), (2, 6), (3, 7), (4, 5), (8, 3), (0, 1)):
        p, q = Vector(pins[a]), Vector(pins[b])
        mid = (p + q) / 2 + Vector((0, -0.003, -0.012))
        pipe([p, mid, q], 0.0016, "MAT_FnPaintRed", 0.05, 5, 3)


ASSETS = {
    "RV_Mimeograph": (mimeograph, "Multicopista de tambor amb safates i còpies", "sobretaula", ["oficina", "escola", "premsa"]),
    "RV_StampSet": (stamp_set, "Carrusel de tampons amb coixinet de tinta", "sobretaula", ["oficina", "correus", "ajuntament"]),
    "RV_LetterTrays": (letter_trays, "Safates de filferro de dos pisos amb papers", "sobretaula", ["oficina", "correus"]),
    "RV_PaperShredder": (shredder, "Destructora de papers sobre cubell ple de tires", "terra", ["oficina", "búnker", "banc"]),
    "RV_WasteBinFull": (bin_full, "Paperera de xapa plena a vessar", "terra", ["oficina", "escola", "casa"]),
    "RV_PostWindow": (post_window, "Finestreta de correus amb reixa de llautó (z = 0 a la base)", "paret", ["correus", "banc", "estació"]),
    "RV_MailPigeonholes": (pigeonholes, "Casellers de correu amb cartes, sobre potes", "terra", ["correus", "hotel", "ajuntament"]),
    "RV_MailSack": (mail_sack, "Sac de correu ple de cartes", "terra", ["correus", "estació", "magatzem"]),
    "RV_ParcelScale": (parcel_scale, "Bàscula de paquets amb esfera i un paquet a sobre", "sobretaula", ["correus", "botiga", "magatzem"]),
    "RV_ParcelsTied": (parcels, "Paquets lligats amb cordill, apilats", "terra", ["correus", "magatzem", "estació"]),
    "RV_MapFramed": (school_map, "Mapa físic d'Espanya emmarcat (z = 0 al centre)", "paret", ["oficina", "escola", "ajuntament", "búnker"]),
    "RV_MapRoller": (map_roller, "Mapa escolar enrotllable penjat d'un clau (z = 0 a dalt)", "paret", ["escola", "oficina"]),
    "RV_DetectiveBoard": (detective_board, "Tauler de suro amb fotos i fils vermells (z = 0 al centre)", "paret", ["comissaria", "oficina", "amagatall"]),
}
