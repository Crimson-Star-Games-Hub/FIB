"""Oficina administrativa: escriptoris, telèfons, màquines petites i arxiu."""
import random
from math import cos, pi, sin, tau

import mansion_builder_lib as L
from furn_lib import (add, ball, bar, box, caster, cup, cushion, cyl, group, knob, label, pipe, pull, ring, sheet, turn)
from mathutils import Vector
from pilot_car import loft
from res_oficina_lib import (INK, OLD, PAPER, coil, crumple, dial, handset, page, pile, prism, rrect, screw, shell, text)

FAMILY = "institucional"
STEEL, CHROME, BLACK, OAK, IRON, BRASS = "MAT_FnSteel", "MAT_FnChrome", "MAT_FnBakelite", "MAT_FnOak", "MAT_FnIron", "MAT_FnBrass"
GREY, SHADOW = "MAT_FnEnamelGrey", "MAT_FnShadow"


def _drawer(w, d, h, y, z, mat, out=0.0, front=0.018, inside="MAT_FnFolder", n=9, handle=True, seed=0):
    """Calaix que surt cap a -Y des del pla `y`: caixa buida, frontal i carpetes."""
    with group((0, y - out, z)):
        box((w, front, h), (0, -front / 2 - 0.0015, 0), mat, 0.005)
        if out > 0.02:
            t, dd = 0.010, min(d, out + 0.05)
            for s in (-1, 1):
                box((t, dd, h * 0.72), (s * (w / 2 - 0.022), dd / 2, -h * 0.08), mat, 0.0)
            box((w - 0.05, dd, t), (0, dd / 2, -h * 0.42), mat, 0.0)
            rng = random.Random(seed)
            yy = 0.02
            while yy < out - 0.02 and inside:
                hh = h * rng.uniform(0.62, 0.84)
                with group((0, yy, -h * 0.40), (rng.uniform(-0.16, 0.05), 0, 0)):
                    box((w - 0.075, 0.004, hh), (0, 0, hh / 2), inside if rng.random() < 0.75 else PAPER, 0.0)
                    if rng.random() < 0.6:
                        box((0.07, 0.0022, 0.016), (rng.uniform(-0.1, 0.1) * w * 3, 0, hh + 0.006), PAPER, 0.0)
                yy += rng.uniform(0.013, 0.032) * (9 / n)
        if handle:
            cup(0, -front - 0.0005, h * 0.02, 0.10, CHROME)
            label(0, -front - 0.002, h * 0.27, 0.055, 0.024)


def steel_desk():
    """Escriptori de xapa dels 60: sobre de linòleum amb cantell cromat."""
    w, d, top = 1.52, 0.76, 0.75
    slab = [(x, y) for x, y in rrect(w, d, 0.035)]
    prism(slab, top - 0.036, top - 0.004, CHROME, "z", 0.004)
    prism(rrect(w - 0.014, d - 0.014, 0.030), top - 0.010, top, "MAT_FnFormicaGreen", "z", 0.002)
    box((w - 0.07, d - 0.08, 0.05), (0, 0.01, top - 0.058), GREY, 0.006)
    # Bloc de calaixos a l'esquerra, un d'obert
    with group((-0.52, 0, 0)):
        for s in (-1, 1):
            box((0.018, 0.66, 0.565), (s * 0.196, 0.015, 0.40), GREY, 0.004)
        box((0.376, 0.66, 0.018), (0, 0.015, 0.127), GREY, 0.003)
        box((0.376, 0.016, 0.55), (0, 0.332, 0.40), GREY, 0.003)
        for z in (0.355, 0.525):
            box((0.390, 0.62, 0.012), (0, 0.02, z), SHADOW, 0.0)
        _drawer(0.372, 0.6, 0.205, -0.315, 0.243, GREY, seed=2)
        _drawer(0.372, 0.6, 0.155, -0.315, 0.441, GREY, 0.24, inside="MAT_FnFolder", seed=3)
        _drawer(0.372, 0.6, 0.140, -0.315, 0.605, GREY, seed=4)
        for sx in (-1, 1):
            for sy in (-1, 1):
                turn([(0, 0), (0.016, 0), (0.017, 0.012), (0.013, 0.016), (0.018, 0.12), (0, 0.12)], CHROME, (sx * 0.165, 0.015 + sy * 0.29, 0), segs=12)
    # Calaix prim central i potes de tub a la dreta
    with group((0.14, 0, 0)):
        _drawer(0.78, 0.5, 0.062, -0.315, 0.652, GREY, handle=False)
        cup(0, -0.335, 0.645, 0.10, CHROME)
    pipe([(0.70, -0.31, 0.68), (0.70, -0.31, 0.022), (0.70, 0.31, 0.022), (0.70, 0.31, 0.68)], 0.017, CHROME, 0.05, 10, 4)
    for y in (-0.24, 0.24):
        cyl(0.020, 0.022, (0.70, y, 0.010), "MAT_FnRubber", segs=10)
    box((1.05, 0.012, 0.34), (0.165, 0.27, 0.51), GREY, 0.004)
    for i in range(3):
        box((0.92, 0.006, 0.010), (0.165, 0.278, 0.42 + 0.09 * i), CHROME, 0.002)
    # A sobre: carpeta d'escriure, papers, tassa i llapis
    box((0.62, 0.42, 0.006), (0.10, -0.12, top + 0.0035), "MAT_FnVinylBlack", 0.002)
    box((0.50, 0.40, 0.003), (0.10, -0.12, top + 0.0082), "MAT_RvPaintSand", 0.0, (0, 0, 0.01))
    page(0.06, -0.12, top + 0.0100, 0.14, 1, lines=6)
    page(0.22, -0.08, top + 0.0128, -0.35, 5, lines=4)
    pile(-0.52, 0.10, top, 9, 3, 0.012, a=0.1)
    pile(-0.50, -0.20, top, 3, 8, 0.02, a=-0.4)
    with group((0.56, 0.16, top)):
        turn([(0, 0.001), (0.036, 0.001), (0.040, 0.012), (0.040, 0.088), (0.0365, 0.088), (0.036, 0.055), (0, 0.055)], "MAT_FnEnamel", segs=20)
        pipe([(0.038, 0, 0.074), (0.066, 0, 0.070), (0.064, 0, 0.026), (0.038, 0, 0.022)], 0.0045, "MAT_FnEnamel", 0.02, 7, 3)
        for k in range(5):
            a = tau * k / 5
            pipe([(cos(a) * 0.012, sin(a) * 0.012, 0.056), (cos(a) * 0.036, sin(a) * 0.036, 0.15 + 0.012 * (k % 3))], 0.0034, ("MAT_FnPaintRed", "MAT_RvPlasticYellow", "MAT_FnPaintRed")[k % 3], segs=6)
    pipe([(0.30, -0.27, top + 0.0045), (0.46, -0.23, top + 0.0045)], 0.0040, "MAT_RvPlasticYellow", segs=6)


def rolltop():
    """Buró de persiana mig pujada, amb casellers a dins."""
    w, d, m = 1.30, 0.76, OAK
    for s in (-1, 1):
        x = s * 0.44
        for a in (-1, 1):
            box((0.024, 0.66, 0.66), (x + a * 0.178, 0.02, 0.40), m, 0.004)
        box((0.332, 0.018, 0.66), (x, 0.332, 0.40), m, 0.0)
        box((0.40, 0.70, 0.07), (x, 0.02, 0.036), "MAT_FnWalnut", 0.010)
        for i, (z, h) in enumerate(((0.19, 0.20), (0.375, 0.15), (0.530, 0.14), (0.665, 0.11))):
            with group((x, 0, 0)):
                out = 0.16 if s > 0 and i == 2 else 0.0
                _drawer(0.326, 0.6, h, -0.296, z, m, out, handle=False, inside=PAPER if out else None, seed=i)
                box((0.326 - 0.07, 0.008, h - 0.06), (0, -0.3185 - out, z), m, 0.003) if h > 0.12 else None
                pull(0, -0.318 - out, z, 0.10, BRASS, out=0.020)
    box((0.50, 0.014, 0.42), (0, 0.325, 0.50), m, 0.003)
    box((w + 0.05, d + 0.02, 0.030), (0, 0, 0.752), m, 0.009, segs=3)
    # Costats en S
    prof = [(-0.36, 0.768), (0.355, 0.768), (0.355, 1.20), (0.02, 1.20), (-0.07, 1.180), (-0.14, 1.125), (-0.19, 1.045), (-0.25, 0.960), (-0.32, 0.900), (-0.36, 0.870)]
    for s in (-1, 1):
        prism(prof, s * 0.640 - 0.014, s * 0.640 + 0.014, m, "x", 0.004)
        prism([(y * 0.86 + 0.02, 0.985 + (z - 0.985) * 0.72) for y, z in prof], s * 0.654 - 0.004, s * 0.654 + 0.006, m, "x", 0.003)
    box((w + 0.06, 0.40, 0.024), (0, 0.165, 1.2125), m, 0.008, segs=3)
    box((w - 0.05, 0.014, 0.43), (0, 0.345, 0.985), m, 0.0)
    # Persiana: llistons que segueixen la corba, pujada fins a mig camí
    path = [(0.30, 1.178), (0.02, 1.178), (-0.06, 1.160), (-0.125, 1.110), (-0.172, 1.035), (-0.215, 0.975)]
    pts = [Vector((0, y, z)) for y, z in path]
    seg = [(b - a).length for a, b in zip(pts, pts[1:])]
    s0, step = 0.0, 0.0262
    while s0 < sum(seg):
        q, k = s0, 0
        while q > seg[k]:
            q -= seg[k]
            k += 1
        c, dr = pts[k].lerp(pts[k + 1], q / seg[k]), (pts[k + 1] - pts[k]).normalized()
        with group(c, (pi / 2 - (pi / 2 + 0) + 0.0, 0, 0)):
            ang = Vector((dr.y, dr.z)).angle_signed(Vector((1, 0)))
            box((w - 0.052, 0.0245, 0.013), (0, 0, 0), m, 0.005, (ang, 0, 0), 1)
        s0 += step
    with group((0, -0.226, 0.957), (0.85, 0, 0)):
        box((w - 0.052, 0.040, 0.020), (0, 0, 0), "MAT_FnWalnut", 0.005)
        for s in (-1, 1):
            box((0.09, 0.012, 0.012), (s * 0.30, -0.024, 0), BRASS, 0.003)
    # Interior: casellers, calaixets i papers
    for x in (-0.60, -0.36, -0.12, 0.12, 0.36, 0.60):
        box((0.010, 0.20, 0.30), (x, 0.232, 0.918), m, 0.0)
    for z in (0.850, 0.955, 1.062):
        box((1.21, 0.198, 0.009), (0, 0.232, z), m, 0.0)
    for i in range(5):
        x = -0.48 + 0.24 * i
        box((0.222, 0.014, 0.070), (x, 0.140, 0.808), m, 0.004)
        knob(x, 0.133, 0.808, 0.008, BRASS)
        if i != 2:
            for k in range(4):
                box((0.012, 0.15, 0.072 + 0.006 * (k % 3)), (x - 0.07 + 0.022 * k, 0.24, 0.896), (PAPER, "MAT_FnFolder", "MAT_FnBookRed", OLD)[(k + i) % 4], 0.0, (0, 0.10 * (k % 2), 0))
        if i in (1, 3, 4):
            pipe([(x, 0.15, 0.980), (x, 0.32, 0.980)], 0.017, OLD, segs=10)
            pipe([(x + 0.04, 0.14, 0.980), (x + 0.045, 0.32, 0.980)], 0.019, PAPER, segs=10)
    box((0.56, 0.34, 0.004), (0, -0.14, 0.7695), "MAT_FnLeatherGreen", 0.001)
    page(-0.05, -0.15, 0.7725, 0.2, 3, lines=6)
    pile(0.42, -0.10, 0.7675, 5, 4, 0.02)
    turn([(0, 0), (0.030, 0), (0.034, 0.006), (0.030, 0.034), (0.012, 0.044), (0.013, 0.052), (0, 0.052)], "MAT_RvGlassBlue", (-0.36, -0.04, 0.7675), segs=16)
    pipe([(-0.36, -0.04, 0.80), (-0.31, 0.00, 0.95)], 0.003, "MAT_FnBookRed", segs=6)


def swivel_chair():
    """Cadira giratòria de roure: seient de sella, barrots i respatller corbat."""
    m = OAK
    for k in range(4):
        a = tau * (k + 0.5) / 4
        with group((0, 0, 0), (0, 0, a)):
            o = loft([[(x, sy * wy, z + sz * wz) for sy, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for x, z, wy, wz in ((0.0, 0.165, 0.027, 0.045), (0.08, 0.160, 0.027, 0.040), (0.20, 0.115, 0.023, 0.026), (0.29, 0.088, 0.022, 0.020), (0.315, 0.086, 0.017, 0.015))], "Peu", m)
            add(L._finish_part(o, m, 0.005, 2, 40))
        caster(cos(a) * 0.285, sin(a) * 0.285, 0.027, 0.074, a + 1.1 * k, IRON)
    turn([(0, 0.11), (0.040, 0.11), (0.046, 0.13), (0.046, 0.21), (0.036, 0.225), (0.030, 0.23), (0, 0.23)], m, segs=18)
    cyl(0.013, 0.20, (0, 0, 0.31), STEEL, segs=12)
    for i in range(9):
        ring(0.0135, 0.0026, (0, 0, 0.24 + 0.011 * i), STEEL, a=12, b=5)
    turn([(0, 0), (0.05, 0), (0.05, 0.012), (0.022, 0.03), (0, 0.03)], IRON, (0, 0, 0.345), segs=16)
    for s in (-1, 1):
        box((0.030, 0.34, 0.014), (s * 0.10, 0, 0.392), IRON, 0.003)
    box((0.25, 0.05, 0.014), (0, 0.0, 0.380), IRON, 0.003)
    cyl(0.028, 0.10, (0, 0.03, 0.352), IRON, (pi / 2, 0, 0), 14, 0.004)

    def seat(u, v):
        x, y = (u - 0.5) * 2, (v - 0.5) * 2
        k = (1 - 0.14 * y * y * (1 if y > 0 else 0.35))
        dish = 0.016 * (1 - x * x) * (1 - y * y) - 0.010 * max(0, 1 - abs(x) * 4) * max(0, -y)
        return Vector((x * 0.235 * k, y * 0.225 * (1 - 0.10 * x * x), 0.425 - dish - 0.008 * max(0, -y - 0.6)))
    sheet(seat, 16, 14, 0.030, m, 50)
    # Braç i respatller: una sola peça corbada
    n = 22
    rail, top = [], []
    for i in range(n + 1):
        a = -0.42 + (pi + 0.84) * i / n
        x, y = cos(a) * 0.265, sin(a) * 0.235 + 0.01
        back = max(0.0, sin(a)) ** 1.5
        rail.append([(x * (1 + da), y * (1 + da), 0.655 + 0.020 * back + dz) for da, dz in ((-0.09 + 0.03 * back, -0.012), (0.09, -0.012), (0.10, 0.0), (0.09, 0.013), (-0.09 + 0.03 * back, 0.013), (-0.10 + 0.03 * back, 0.0))])
        if 0.16 < i / n < 0.84:
            h = 0.105 * sin(pi * (i / n - 0.16) / 0.68) ** 0.5
            top.append([(x * (1.02 + q * 0.30) + 0.0, y * (1.0 + q * 0.42) + da * y, 0.672 + 0.020 * back + q) for q, da in ((0.0, -0.05), (0.0, 0.06), (h * 0.5 + 0.005, 0.05), (h + 0.008, 0.03), (h + 0.008, -0.03), (h * 0.5 + 0.005, -0.05))])
    for r in (rail, top):
        o = loft(r, "Respatller", m)
        L._shade(o, 50.0)
        add(o)
    for i in range(11):
        a = -0.16 + (pi + 0.32) * i / 10
        x, y = cos(a), sin(a)
        pipe([(x * 0.205, y * 0.180 + 0.01, 0.415), (x * 0.240, y * 0.212 + 0.01, 0.54), (x * 0.262, y * 0.234 + 0.01, 0.660)], 0.0085 if 0 < i < 10 else 0.012, m, 0.2, 8, 3)


def typewriter():
    """Màquina d'escriure dels anys 30 amb full posat."""
    b = "MAT_FnBlack"
    side = [(-0.175, 0.0), (0.155, 0.0), (0.155, 0.135), (0.075, 0.150), (0.010, 0.128), (-0.045, 0.075), (-0.165, 0.030)]
    for s in (-1, 1):
        prism(side, s * 0.150 - 0.013, s * 0.150 + 0.013, b, "x", 0.005, segs=2)
        for y in (-0.14, 0.12):
            cyl(0.015, 0.014, (s * 0.145, y, -0.003), "MAT_FnRubber", segs=10)
    box((0.29, 0.31, 0.012), (0, -0.005, 0.014), b, 0.002)
    box((0.29, 0.014, 0.125), (0, 0.145, 0.072), b, 0.004)
    with group((0, 0.030, 0.128), (0.30, 0, 0)):
        prism([(x * 1.0, y) for x, y in rrect(0.285, 0.085, 0.02)], -0.012, 0.010, b, "z", 0.003)
    # Cistella dels tipus: mitja lluna de palanques
    for i in range(21):
        a = pi * (0.08 + 0.84 * i / 20)
        bar((cos(a) * 0.030, 0.018 + sin(a) * 0.006, 0.105), (cos(a) * 0.092, -0.042 - 0.030 * sin(a), 0.098 + 0.004 * sin(a)), 0.0030, 0.0050, STEEL, 0.0)
    pipe([(cos(pi * i / 10) * 0.105, -0.050 - 0.040 * sin(pi * i / 10), 0.098) for i in range(11)], 0.006, b, 0, 8, 1)
    for s in (-1, 1):
        cyl(0.028, 0.010, (s * 0.088, 0.032, 0.150), CHROME, (0.30, 0, 0), 20, 0.002)
        cyl(0.008, 0.016, (s * 0.088, 0.030, 0.153), b, (0.30, 0, 0), 10)
    # Teclat de quatre rengles
    for r in range(4):
        y, z = -0.160 + 0.027 * r, 0.052 + 0.0125 * r
        for c in range(11 - (r % 2)):
            x = (c - 5 + 0.5 * (r % 2)) * 0.0235
            cyl(0.0088, 0.003, (x, y, z), CHROME, (0.12, 0, 0), 12)
            cyl(0.0072, 0.003, (x, y - 0.0002, z + 0.0016), PAPER if (r + c) % 10 else "MAT_FnRed", (0.12, 0, 0), 10)
            bar((x, y + 0.002, z - 0.002), (x, y + 0.035, z - 0.028), 0.0022, 0.0045, STEEL, 0.0)
    pipe([(-0.075, -0.178, 0.034), (0.075, -0.178, 0.034)], 0.0065, b, segs=8)
    for s in (-1, 1):
        bar((s * 0.065, -0.176, 0.034), (s * 0.065, -0.10, 0.028), 0.004, 0.007, STEEL, 0.0)
    # Carro
    box((0.40, 0.055, 0.016), (0.02, 0.105, 0.160), STEEL, 0.004)
    cyl(0.0205, 0.375, (0.02, 0.098, 0.190), "MAT_FnRubber", (0, pi / 2, 0), 22)
    for s in (-1, 1):
        x = 0.02 + s * 0.194
        prism([(0.062, 0.149), (0.142, 0.149), (0.142, 0.180), (0.118, 0.212), (0.080, 0.212), (0.062, 0.190)], x - 0.004, x + 0.004, b, "x", 0.002)
        turn([(0, 0), (0.008, 0), (0.008, 0.008), (0.017, 0.010), (0.018, 0.024), (0.014, 0.028), (0, 0.028)], b, (x + s * 0.004, 0.098, 0.190), (0, s * pi / 2, 0), 16)
    pipe([(-0.180, 0.080, 0.205), (-0.225, 0.040, 0.212), (-0.245, -0.012, 0.214)], 0.0045, CHROME, 0.02, 8)
    ball(0.008, (-0.246, -0.016, 0.214), b, segs=8)
    pipe([(-0.15, 0.088, 0.217), (0.19, 0.088, 0.217)], 0.004, CHROME, segs=8)

    def paper(u, v):
        a = -1.2 + v * 2.6
        if v < 0.45:
            return Vector((-0.095 + 0.21 * u, 0.098 - cos(a * 1.1) * 0.0232, 0.190 + sin(a * 1.1) * 0.0232))
        k = (v - 0.45) / 0.55
        return Vector((-0.095 + 0.21 * u, 0.0923 + 0.035 * k + 0.045 * k * k, 0.2125 + 0.150 * k - 0.012 * k * k + 0.004 * sin(u * 5)))
    sheet(paper, 6, 14, 0.0009, PAPER)
    for i in range(4):
        box((0.13 - 0.03 * (i == 3), 0.0012, 0.0035), (0.005 - 0.015 * (i == 3), 0.1008 + 0.0075 * i, 0.250 + 0.016 * i), INK, 0.0, (-0.32, 0, 0))
    text("HISPANIA", 0.022, (0, 0.1530, 0.085), "MAT_FnGilt", (pi / 2, 0, pi))


def adding_machine():
    """Sumadora mecànica: teclat complet, maneta i rotlle de paper."""
    g = "MAT_FnShellGreen"
    prof = [(-0.17, 0.0), (0.16, 0.0), (0.165, 0.10), (0.14, 0.165), (0.075, 0.178), (0.050, 0.150), (-0.155, 0.070), (-0.172, 0.050)]
    prism(prof, -0.125, 0.125, g, "x", 0.010, 40, 3)
    box((0.262, 0.335, 0.014), (0, -0.004, 0.006), "MAT_FnBlack", 0.004)
    tilt = 0.372
    with group((0, -0.052, 0.1125), (tilt, 0, 0)):
        box((0.206, 0.190, 0.004), (0, 0, 0.0005), "MAT_FnBlack", 0.001)
        for c in range(8):
            for r in range(9):
                turn([(0.0088, 0.001), (0.0076, 0.0115), (0, 0.0125)], PAPER if (c // 3) % 2 == 0 else "MAT_FnRed" if c > 6 else "MAT_FnEnamelGreen", (-0.0805 + 0.023 * c, -0.082 + 0.0205 * r, 0.001), segs=8)
    box((0.19, 0.012, 0.026), (0, 0.062, 0.1665), "MAT_FnBlack", 0.003, (0.7, 0, 0))
    for c in range(9):
        cyl(0.0085, 0.013, (-0.072 + 0.018 * c, 0.0595, 0.1690), PAPER, (0, pi / 2, 0), 12)
    # Carro del paper
    for s in (-1, 1):
        prism([(0.085, 0.165), (0.155, 0.150), (0.150, 0.225), (0.120, 0.250), (0.095, 0.225)], s * 0.075 - 0.003, s * 0.075 + 0.003, STEEL, "x")
    cyl(0.012, 0.142, (0, 0.108, 0.192), "MAT_FnRubber", (0, pi / 2, 0), 14)
    cyl(0.026, 0.060, (0, 0.128, 0.226), PAPER, (0, pi / 2, 0), 20)
    cyl(0.005, 0.158, (0, 0.128, 0.226), STEEL, (0, pi / 2, 0), 8)
    sheet(lambda u, v: Vector((-0.029 + 0.058 * u, 0.0935 - 0.012 * sin(v * 2.2) - 0.05 * v * v, 0.195 + 0.085 * v - 0.055 * v ** 3)), 3, 10, 0.0008, PAPER)
    # Maneta
    cyl(0.017, 0.016, (0.132, 0.03, 0.085), STEEL, (0, pi / 2, 0), 16, 0.003)
    pipe([(0.146, 0.03, 0.085), (0.146, 0.01, 0.175), (0.150, 0.0, 0.200)], 0.0060, CHROME, 0.02, 8)
    pipe([(0.142, 0.0, 0.203), (0.205, 0.0, 0.203)], 0.012, "MAT_FnBakelite", segs=12)
    text("SUMA", 0.018, (0, -0.1705, 0.034), "MAT_FnGilt", (pi / 2 - 0.05, 0, 0))


def _coil_cord(points, turns, mat=BLACK):
    coil(points, 0.0050, 0.0020, mat, turns, 4, 6)


def phone_wall():
    """Telèfon mural de baquelita, z = 0 al centre."""
    o = loft([[(x, -yy, z) for x, z in rrect(0.165 * k, 0.235 * k, 0.022 * k)] for yy, k in ((0.0, 1.0), (0.030, 1.0), (0.052, 0.95), (0.072, 0.84), (0.078, 0.74))], "Mural", BLACK)
    L._shade(o, 35.0)
    add(o)
    with group((0, -0.077, -0.032), (pi / 2, 0, 0)):
        dial(0.044)
    box((0.066, 0.004, 0.020), (0, -0.0785, -0.092), STEEL, 0.0012)
    box((0.058, 0.004, 0.014), (0, -0.0800, -0.092), PAPER, 0.0)
    for s in (-1, 1):
        pipe([(s * 0.040, -0.060, 0.090), (s * 0.044, -0.098, 0.098), (s * 0.046, -0.112, 0.116)], 0.0085, BLACK, 0.02, 10, 4)
        for i in range(4):
            box((0.028, 0.003, 0.0030), (s * 0.045, -0.0725, 0.022 + 0.008 * i), SHADOW, 0.0)
    with group((0, -0.099, 0.100)):
        handset()
    _coil_cord([(-0.086, -0.099, 0.108), (-0.125, -0.085, 0.02), (-0.128, -0.060, -0.15), (-0.09, -0.040, -0.235), (-0.045, -0.035, -0.20), (-0.040, -0.032, -0.112)], 34)
    pipe([(0.05, -0.012, -0.112), (0.05, -0.008, -0.30)], 0.0035, BLACK, segs=6)


def phone_desk(mat="MAT_FnBookCream", dark="MAT_RvIvory"):
    """Telèfon de sobretaula clar, amb l'auricular despenjat al costat."""
    m = "MAT_RvIvory"
    shell([(0.200, 0.190, 0.006, 0.030), (0.206, 0.196, 0.014, 0.034), (0.200, 0.188, 0.032, 0.034, 0.002), (0.160, 0.140, 0.062, 0.030, 0.016), (0.130, 0.094, 0.090, 0.026, 0.034), (0.122, 0.078, 0.100, 0.024, 0.040)], m, 50, 5)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(0.010, 0.010, (sx * 0.075, sy * 0.068, 0.005), "MAT_FnRubber", segs=10)
        for yy in (0.016, 0.066):
            o = loft([[(sx * (0.048 + a), yy + b * 0.7, z) for a, b in ((-0.012, -0.010), (0.014, -0.010), (0.014, 0.010), (-0.012, 0.010))] for z in (0.094, 0.121)], "Forca", m)
            add(L._finish_part(o, m, 0.005, 2, 45))
        cyl(0.006, 0.013, (sx * 0.048, 0.041, 0.104), CHROME, segs=10)
    with group((0, -0.0530, 0.0600), (0.80, 0, 0)):
        dial(0.043, hub="MAT_FnBrass", mat=m)
    with group((0.205, -0.03, 0.053), (pi, 0, 1.25)):
        handset(m)
    _coil_cord([(0.175, -0.115, 0.036), (0.150, -0.165, 0.009), (0.06, -0.185, 0.009), (-0.06, -0.165, 0.009), (-0.150, -0.10, 0.009), (-0.150, 0.03, 0.010), (-0.098, 0.05, 0.022)], 40, m)
    pipe([(0.03, 0.094, 0.018), (0.04, 0.16, 0.004), (0.12, 0.22, 0.004)], 0.0032, m, 0.04, 6)


def phone_candlestick():
    """Telèfon de candeler amb l'auricular penjat del ganxo."""
    b = "MAT_FnBlack"
    turn([(0, 0), (0.070, 0), (0.074, 0.006), (0.070, 0.020), (0.045, 0.030), (0.020, 0.040), (0.0165, 0.060), (0.0165, 0.215), (0.022, 0.222), (0.022, 0.240), (0.014, 0.250), (0, 0.250)], b, segs=30, angle=50)
    for z, r in ((0.030, 0.046), (0.062, 0.0195), (0.215, 0.021)):
        ring(r, 0.0030, (0, 0, z), BRASS, a=26, b=6)
    ball(0.026, (0, 0, 0.262), b, segs=16)
    turn([(0, 0), (0.014, 0), (0.018, 0.012), (0.019, 0.030), (0.034, 0.058), (0.037, 0.060), (0.034, 0.053), (0.014, 0.022), (0, 0.020)], b, (0, -0.012, 0.264), (pi / 2 - 0.12, 0, 0), 22)
    ring(0.0355, 0.0022, (0, -0.0715, 0.271), BRASS, (pi / 2 - 0.12, 0, 0), 24, 5)
    with group((0, -0.052, 0.024), (0.62, 0, 0)):
        dial(0.030, hub=BRASS, mat=b)
    pipe([(-0.010, 0, 0.190), (-0.048, 0, 0.190), (-0.066, 0, 0.200)], 0.0042, BRASS, 0.01, 8)
    for s in (-1, 1):
        pipe([(-0.052, 0, 0.192), (-0.062, s * 0.012, 0.196), (-0.082, s * 0.014, 0.200)], 0.0036, BRASS, 0.01, 7)
    turn([(0, 0), (0.016, 0), (0.017, 0.010), (0.011, 0.050), (0.012, 0.074), (0.027, 0.098), (0.030, 0.102), (0.030, 0.112), (0.024, 0.116), (0, 0.112)], b, (-0.076, 0, 0.128), (0, -0.06, 0), 20)
    pipe([(-0.076, 0, 0.130), (-0.082, 0.004, 0.06), (-0.13, 0.03, 0.006), (-0.12, 0.10, 0.004), (-0.03, 0.11, 0.004), (0.0, 0.068, 0.010)], 0.0032, "MAT_FnBookRed", 0.05, 6, 5)


def switchboard():
    """Centraleta de clavilles: panell de preses, cordons i auricular."""
    m = "MAT_FnWalnut"
    w = 0.78
    for s in (-1, 1):
        prism([(-0.40, 0.0), (0.24, 0.0), (0.24, 1.44), (0.02, 1.44), (-0.02, 1.36), (-0.06, 0.88), (-0.40, 0.80), (-0.40, 0.69), (-0.32, 0.66), (-0.32, 0.12), (-0.40, 0.08)], s * (w / 2) - 0.016, s * (w / 2) + 0.016, m, "x", 0.005)
    box((w - 0.034, 0.018, 1.436), (0, 0.226, 0.728), m, 0.0)
    box((w + 0.07, 0.30, 0.030), (0, 0.115, 1.455), m, 0.010, segs=3)
    box((w + 0.03, 0.26, 0.024), (0, 0.115, 1.480), m, 0.008)
    box((w - 0.034, 0.018, 0.60), (0, -0.20, 0.36), m, 0.003)
    for s in (-1, 1):
        box((0.29, 0.010, 0.44), (s * 0.18, -0.213, 0.36), m, 0.004)
        box((0.23, 0.008, 0.38), (s * 0.18, -0.220, 0.36), m, 0.006)
    pipe([(-0.37, -0.36, 0.13), (0.37, -0.36, 0.13)], 0.014, BRASS, segs=12)
    with group((0, -0.20, 0.755), (0.09, 0, 0)):
        box((w - 0.034, 0.375, 0.030), (0, 0, 0.0), m, 0.004)
        box((w - 0.07, 0.33, 0.006), (0, 0.0, 0.0165), "MAT_FnBlack", 0.002)
    # Panell vertical
    with group((0, -0.030, 1.115), (-0.075, 0, 0)):
        box((w - 0.036, 0.024, 0.47), (0, 0.012, 0), "MAT_FnBlack", 0.002)
        for z in (-0.185, -0.065, 0.055, 0.175):
            box((w - 0.07, 0.004, 0.010), (0, -0.0005, z + 0.048), PAPER, 0.0)
        for r in range(8):
            z = -0.200 + 0.030 * (r % 2) + 0.12 * (r // 2)
            for c in range(16):
                x = -0.3375 + 0.045 * c
                turn([(0.0088, 0), (0.0078, 0.004), (0.0045, 0.004), (0.0040, 0.001), (0, 0.001)], BRASS, (x, 0.0005, z), (pi / 2, 0, 0), 6)
                if r % 2 and (c * 7 + r) % 11 == 0:
                    cyl(0.0050, 0.006, (x + 0.0225, -0.002, z - 0.015), "MAT_FnPilotAmber", (pi / 2, 0, 0), 8)
    # Clavilles dretes al taulell i cordons endollats
    plugs = [(-0.30 + 0.075 * i) for i in range(9)]
    used = {1: (3, 3), 2: (6, 0), 4: (2, 5), 6: (13, 2), 7: (10, 4)}
    for i, x in enumerate(plugs):
        for row, y in ((0, -0.105), (1, -0.165)):
            z = 0.7775 + (y + 0.20) * 0.09
            cyl(0.0095, 0.005, (x, y, z + 0.0015), BRASS, segs=10)
            if row == 0 and i in used:
                c, r = used[i]
                px, pz = -0.3375 + 0.045 * c, -0.200 + 0.030 * (r % 2) + 0.12 * (r // 2)
                py = -0.030 - pz * 0.075
                turn([(0, 0), (0.0085, 0), (0.0085, 0.030), (0.0060, 0.038), (0.0042, 0.050), (0, 0.050)], ("MAT_FnBookRed", "MAT_FnBakelite")[i % 2], (px, py, 1.115 + pz), (pi / 2, 0, 0), 10)
                pipe([(px, py - 0.045, 1.115 + pz), (px * 0.9 + x * 0.1, py - 0.115, 1.095 + pz), (px * 0.35 + x * 0.65, -0.17, 0.90 + pz * 0.3), (x, -0.108, 0.83), (x, y, z)], 0.0036, ("MAT_FnBookRed", "MAT_FnBookGreen", "MAT_FnBakelite")[i % 3], 0.09, 6, 5)
            else:
                turn([(0, 0), (0.0080, 0), (0.0080, 0.028), (0.0050, 0.036), (0.0036, 0.052), (0, 0.054)], ("MAT_FnBookRed", "MAT_FnBakelite")[i % 2], (x, y, z), segs=9)
        yk = -0.255
        zk = 0.7765 + (yk + 0.20) * 0.09
        box((0.020, 0.034, 0.003), (x, yk, zk), STEEL, 0.0)
        bar((x, yk, zk), (x, yk - 0.010 * (1 if i % 3 else -1), zk + 0.028), 0.006, 0.006, BLACK, 0.002)
    with group((0.325, -0.27, 0.7705), (0.09, 0, 0)):
        dial(0.034)
    # Auricular d'operadora penjat del costat
    pipe([(0.405, -0.05, 1.02), (0.445, -0.05, 1.02), (0.455, -0.05, 1.045)], 0.005, BRASS, 0.01, 8)
    pipe([(0.440 + 0.0, -0.05 + cos(a) * 0.085, 0.945 + sin(a) * 0.090) for a in [pi * i / 10 for i in range(11)]], 0.0042, CHROME, 0, 8, 1)
    for s in (-1, 1):
        cyl(0.030, 0.022, (0.440, -0.05 + s * 0.080, 0.930), BLACK, (pi / 2, 0, 0), 18, 0.005)
    pipe([(0.440, -0.13, 0.905), (0.445, -0.15, 0.70), (0.42, -0.30, 0.60), (0.36, -0.385, 0.72)], 0.0034, BLACK, 0.08, 6, 5)


def intercom():
    """Interfon de despatx: altaveu de llistons i filera de palanques."""
    prof = [(-0.085, 0.004), (0.080, 0.004), (0.080, 0.135), (0.045, 0.150), (-0.020, 0.140), (-0.078, 0.040)]
    prism(prof, -0.130, 0.130, "MAT_FnPlastic", "x", 0.006, segs=2)
    for s in (-1, 1):
        prism([(y * 1.05, 0.0 + z * 1.03) for y, z in prof], s * 0.138 - 0.010, s * 0.138 + 0.010, "MAT_FnWalnut", "x", 0.004)
    ang = -(pi / 2 - 1.045)
    with group((0, -0.0495, 0.0905), (ang, 0, 0)):
        box((0.150, 0.004, 0.082), (-0.046, -0.0010, 0.006), SHADOW, 0.0)
        for i in range(9):
            box((0.152, 0.006, 0.0042), (-0.046, -0.0035, -0.029 + 0.0088 * i), "MAT_FnBrass", 0.0012)
        for i in range(5):
            z = 0.040 - 0.0175 * i
            box((0.052, 0.003, 0.0120), (0.070, -0.0012, z), PAPER, 0.0)
            box((0.030, 0.0012, 0.0022), (0.064, -0.0032, z), INK, 0.0)
            with group((0.108, 0, z), (0.5 if i == 1 else -0.35, 0, 0)):
                box((0.009, 0.026, 0.0065), (0, -0.010, 0), "MAT_FnPlastic" if i != 1 else "MAT_FnRed", 0.002)
        cyl(0.0055, 0.008, (0.108, -0.002, -0.045), "MAT_FnPilotRed", (pi / 2, 0, 0), 10)
        turn([(0, 0), (0.014, 0), (0.013, 0.012), (0, 0.013)], BLACK, (0.070, -0.0005, -0.046), (pi / 2, 0, 0), 16)
    pipe([(0.05, 0.078, 0.03), (0.06, 0.13, 0.004), (0.15, 0.17, 0.004)], 0.0035, BLACK, 0.03, 6)


def desk_fan():
    """Ventilador de sobretaula amb gàbia i pales d'alumini."""
    g = "MAT_FnMachineGreen"
    turn([(0, 0), (0.095, 0), (0.100, 0.008), (0.094, 0.022), (0.060, 0.042), (0.028, 0.058), (0.020, 0.080), (0.018, 0.130), (0.022, 0.145), (0, 0.150)], g, segs=32, angle=55)
    box((0.022, 0.010, 0.012), (0, -0.081, 0.036), BLACK, 0.003, (0.55, 0, 0))
    with group((0, 0.02, 0.245), (0.10, 0, 0.0)):
        prism([(-0.03, -0.115), (0.03, -0.115), (0.022, -0.030), (-0.022, -0.030)], -0.018, 0.018, g, "x", 0.004)
        turn([(0, -0.065), (0.040, -0.065), (0.052, -0.050), (0.056, -0.01), (0.054, 0.045), (0.042, 0.075), (0.020, 0.088), (0, 0.090)], g, (0, 0.01, 0), (-pi / 2, 0, 0), 26, 50)
        for i in range(8):
            a = tau * i / 8
            box((0.006, 0.030, 0.003), (cos(a) * 0.0545, 0.030, sin(a) * 0.0545), SHADOW, 0.0, (0, -a + pi / 2, 0))
        cyl(0.007, 0.055, (0, -0.075, 0), STEEL, (pi / 2, 0, 0), 10)
        turn([(0, 0), (0.026, 0), (0.028, 0.02), (0.020, 0.032), (0, 0.036)], BRASS, (0, -0.075, 0), (pi / 2, 0, 0), 20)
        for k in range(4):
            a0 = tau * k / 4 + 0.35

            def blade(u, v, a0=a0):
                r = 0.022 + 0.125 * v
                wide = 0.28 + 0.42 * sin(pi * min(1, v * 0.85 + 0.12))
                a = a0 + (u - 0.5) * wide * 1.7 + 0.35 * v
                return Vector((cos(a) * r, -0.092 + (u - 0.5) * 0.046 * (0.6 + 0.5 * v), sin(a) * r))
            sheet(blade, 5, 6, 0.0016, "MAT_RvAluminium", 60)
        # Gàbia
        for y, r, t in ((-0.050, 0.060, 0.0028), (-0.092, 0.168, 0.0040), (-0.128, 0.120, 0.0020), (-0.138, 0.062, 0.0022)):
            ring(r, t, (0, y, 0), CHROME, (pi / 2, 0, 0), 36, 6)
        for k in range(18):
            a = tau * k / 18
            pipe([(cos(a) * q, y, sin(a) * q) for y, q in ((-0.050, 0.060), (-0.052, 0.130), (-0.092, 0.168), (-0.122, 0.135), (-0.138, 0.062), (-0.139, 0.024))], 0.0017, CHROME, 0.03, 5, 2)
        cyl(0.028, 0.005, (0, -0.140, 0), BRASS, (pi / 2, 0, 0), 20, 0.002)
        for k in range(3):
            a = tau * k / 3 + 0.5
            bar((cos(a) * 0.045, -0.045, sin(a) * 0.045), (cos(a) * 0.064, -0.051, sin(a) * 0.064), 0.010, 0.004, g, 0.001)
    pipe([(0.02, 0.09, 0.012), (0.05, 0.16, 0.004), (0.16, 0.18, 0.004)], 0.0032, "MAT_FnBookTan", 0.04, 6)


def card_catalog():
    """Fitxer de trenta calaixets sobre potes, amb dos d'oberts."""
    m = OAK
    w, d, z0 = 1.00, 0.46, 0.52
    box((w, d - 0.03, 0.80), (0, 0.015, z0 + 0.40), m, 0.004)
    box((w + 0.05, d + 0.04, 0.028), (0, 0, z0 + 0.814), m, 0.009, segs=3)
    box((w + 0.03, d + 0.02, 0.030), (0, 0, z0 - 0.010), m, 0.008)
    for sx in (-1, 1):
        for sy in (-1, 1):
            turn([(0, 0), (0.017, 0), (0.020, 0.02), (0.014, 0.05), (0.026, 0.25), (0.030, 0.38), (0.022, 0.40), (0.030, 0.42), (0.030, 0.50), (0, 0.50)], m, (sx * (w / 2 - 0.05), sy * (d / 2 - 0.05), 0), segs=14)
        box((0.022, d - 0.14, 0.07), (sx * (w / 2 - 0.05), 0, z0 - 0.055), m, 0.003)
    for sy in (-1, 1):
        box((w - 0.14, 0.022, 0.07), (0, sy * (d / 2 - 0.05), z0 - 0.055), m, 0.003)
    rng = random.Random(3)
    for r in range(6):
        for c in range(5):
            x, z = (c - 2) * 0.194, z0 + 0.075 + 0.130 * r
            out = {(3, 1): 0.27, (4, 3): 0.14}.get((r, c), rng.choice((0, 0, 0, 0.006)))
            y = -d / 2 + 0.028 - out
            box((0.180, 0.018, 0.116), (x, y - 0.010, z), m, 0.004, segs=1)
            if out > 0.1:
                for s in (-1, 1):
                    box((0.008, out + 0.02, 0.070), (x + s * 0.070, y + out / 2 + 0.006, z - 0.018), m, 0.0)
                box((0.140, out + 0.02, 0.008), (x, y + out / 2 + 0.006, z - 0.050), m, 0.0)
                yy = y + 0.012
                while yy < y + out - 0.01:
                    hh = rng.uniform(0.070, 0.082)
                    box((0.124, rng.uniform(0.004, 0.010), hh), (x, yy, z - 0.045 + hh / 2), PAPER if rng.random() < 0.7 else OLD, 0.0, (rng.uniform(-0.12, 0.02), 0, 0))
                    yy += rng.uniform(0.010, 0.017)
            label(x, y - 0.0205, z + 0.022, 0.066, 0.026)
            turn([(0, 0), (0.006, 0), (0.006, 0.008), (0.012, 0.014), (0.010, 0.022), (0, 0.024)], BRASS, (x, y - 0.0185, z - 0.028), (pi / 2, 0, 0), 9)
    box((0.12, 0.075, 0.05), (0.25, 0.02, z0 + 0.854), m, 0.004)
    for i in range(6):
        box((0.108, 0.002, 0.075), (0.25, -0.005 + 0.010 * i, z0 + 0.900), PAPER, 0.0, (-0.12, 0, 0))
    pile(-0.25, 0.0, z0 + 0.828, 4, 5, 0.02, a=0.5)


def filing_fallen():
    """Arxivador metàl·lic bolcat de cara, amb els calaixos fora i papers escampats."""
    g = "MAT_FnGrey"
    w, d, h = 0.47, 0.62, 1.32
    with group((0.10, 0.30, 0.012), (0, 0, 0.10)):
        # Ajagut sobre l'esquena: la cara mira amunt i el cap cap a -Y
        with group((0, 0, d / 2), (-pi / 2, 0, 0)):
            t = 0.012
            for s in (-1, 1):
                box((t, d, h), (s * (w - t) / 2, 0, 0), g, 0.003)
            box((w - 2 * t - 0.002, t, h - 0.004), (0, (d - t) / 2, 0), g, 0.0)
            for z in (-h / 2 + 0.03, h / 2 - 0.012):
                box((w - 2 * t, d - 0.006, 0.02), (0, 0, z), g, 0.003)
            for i in range(3):
                box((w - 2 * t, d - 0.02, 0.010), (0, 0.004, -h / 2 + 0.355 + 0.315 * i), SHADOW, 0.0)
            for i, out in ((0, 0.0), (1, 0.22), (3, 0.36)):
                _drawer(w - 0.034, 0.55, 0.292, -d / 2 + 0.012, -h / 2 + 0.200 + 0.315 * i, g, out, seed=i, n=6)
    # Calaix que ha saltat
    with group((-0.62, -0.26, 0.150), (0.0, 0, 0.75)):
        _drawer(w - 0.034, 0.52, 0.292, 0, 0, g, 0.44, seed=9, n=7)
        box((w - 0.09, 0.010, 0.20), (0, 0.050, -0.03), g, 0.0)
    rng = random.Random(5)
    for i in range(20):
        a, r = rng.uniform(0, tau), rng.uniform(0.1, 0.42)
        x, y = -0.32 + cos(a) * r * 1.25, -0.72 + sin(a) * r * 0.62
        if i % 4 == 0:
            box((0.24, 0.32, 0.006), (x, y, 0.004 + 0.0034 * i), "MAT_FnFolder", 0.0, (0, 0, rng.uniform(0, 3)))
        else:
            page(x, y, 0.0006 + 0.0034 * i + 0.003 * max(0, i - 15), rng.uniform(0, 6), i, lines=5 if i > 15 else 0, curl=rng.uniform(0.01, 0.05))
    for i in range(4):
        page(0.42 + 0.06 * i, -0.62 + 0.10 * (i % 2), 0.001 + 0.0066 * i, i * 1.3, 40 + i, lines=4)


def _binder(t, h, d, mat, seed=0):
    """Arxivador de palanca dret, llom cap a -Y."""
    box((t, d, h), (0, 0, h / 2), mat, 0.003, segs=1)
    box((t - 0.010, d - 0.01, h - 0.012), (0, 0.007, h / 2), PAPER, 0.0)
    box((t * 0.70, 0.0024, h * 0.34), (0, -d / 2 - 0.0008, h * 0.62), PAPER, 0.0)
    for i in range(2):
        box((t * 0.48, 0.0012, 0.005), (0, -d / 2 - 0.0026, h * (0.68 - 0.07 * i)), INK, 0.0)
    ring(0.011, 0.0024, (0, -d / 2 - 0.001, h * 0.20), STEEL, (pi / 2, 0, 0), 12, 5)


def _bundle(w, d, h, loc, a=0.0, seed=0):
    """Expedient lligat amb veta."""
    rng = random.Random(seed)
    with group(loc, (0, 0, a)):
        z = 0.0
        while z < h - 0.006:
            t = rng.uniform(0.008, 0.022)
            box((w * rng.uniform(0.95, 1.0), d * rng.uniform(0.95, 1.0), t), (rng.uniform(-0.006, 0.006), rng.uniform(-0.006, 0.006), z + t / 2), rng.choice((OLD, PAPER, "MAT_FnFolder")), 0.0, (0, 0, rng.uniform(-0.03, 0.03)))
            z += t + 0.0003
        for x in (-w * 0.22, w * 0.22):
            pipe([(x, -d / 2 - 0.005, 0.002), (x, -d / 2 - 0.005, z + 0.004), (x, d / 2 + 0.005, z + 0.004), (x, d / 2 + 0.005, 0.002)], 0.0028, "MAT_FnBookRed", 0.008, 5, 2)
        pipe([(-w * 0.22, 0, z + 0.004), (-w * 0.30, -0.02, z + 0.014), (-w * 0.16, -0.045, z + 0.006)], 0.0026, "MAT_FnBookRed", 0.02, 5, 3)
    return z


def dossier_shelf():
    """Prestatgeria d'angle ranurat amb expedients, arxivadors i caixes."""
    w, d, h = 1.10, 0.40, 2.05
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * w / 2, sy * d / 2
            prism([(x, y), (x - sx * 0.036, y), (x - sx * 0.036, y - sy * 0.003), (x - sx * 0.003, y - sy * 0.003), (x - sx * 0.003, y - sy * 0.036), (x, y - sy * 0.036)], 0.006, h, "MAT_FnGrey", "z")
            box((0.05, 0.05, 0.006), (x - sx * 0.018, y - sy * 0.018, 0.003), "MAT_FnGrey", 0.001)
            if sy < 0:
                for k in range(20):
                    box((0.007, 0.0022, 0.022), (x - sx * 0.020, y - 0.0004, 0.10 + 0.098 * k), SHADOW, 0.0)
    levels = (0.14, 0.60, 1.06, 1.52, 1.98)
    for z in levels:
        box((w - 0.010, d - 0.010, 0.003), (0, 0, z), "MAT_FnGrey", 0.0)
        for sy in (-1, 1):
            box((w - 0.010, 0.003, 0.034), (0, sy * (d / 2 - 0.0055), z - 0.0165), "MAT_FnGrey", 0.0)
        for sx in (-1, 1):
            screw(sx * (w / 2 - 0.02), -d / 2 - 0.0005, z - 0.016, 0.006)
    bar((-w / 2 + 0.02, d / 2 + 0.003, 0.15), (w / 2 - 0.02, d / 2 + 0.003, 1.95), 0.003, 0.022, "MAT_FnGrey", 0.0)
    bar((w / 2 - 0.02, d / 2 + 0.007, 0.15), (-w / 2 + 0.02, d / 2 + 0.007, 1.95), 0.003, 0.022, "MAT_FnGrey", 0.0)
    rng = random.Random(11)
    # Arxivadors a l'alçada dels ulls
    x = -0.50
    for i in range(11):
        t = 0.076
        tilt = 0.0 if i < 8 else 0.17
        if i == 8:
            x += 0.03
        with group((x + t / 2, -0.02, 1.0635 + (0.0065 if tilt else 0)), (0, tilt, 0)):
            _binder(t, 0.315, 0.28, ("MAT_FnBookGreen", "MAT_FnBlack", "MAT_FnBlack", "MAT_FnBookBlue")[rng.randrange(4)])
        x += t + 0.004
    for z0, seed in ((0.6018, 1), (1.5218, 4)):
        x = -0.36
        for c in range(3):
            z = z0
            for k in range(rng.choice((2, 3))):
                hh = rng.uniform(0.07, 0.12)
                z += _bundle(0.30, 0.24, hh, (x, -0.02 + rng.uniform(-0.02, 0.02), z), rng.uniform(-0.06, 0.06), seed + c * 3 + k) + 0.0095
            x += 0.36
    for x, s in ((-0.34, 0), (0.02, 1), (0.37, 2)):
        with group((x, -0.01, 0.1418)):
            _box_file(0.32, 0.34, 0.26, s == 1)
    with group((-0.25, 0, 1.9818), (0, 0, 0.1)):
        _box_file(0.32, 0.34, 0.26, False)
    _bundle(0.30, 0.22, 0.08, (0.25, 0, 1.9818), 0.3, 8)


def _box_file(w, d, h, open_=False, seed=0):
    """Caixa d'arxiu de cartró amb nansa i etiqueta; oberta, amb la tapa al costat."""
    c, t = "MAT_FnCard", 0.005
    for s in (-1, 1):
        box((t, d, h), (s * (w - t) / 2, 0, h / 2), c, 0.0015, segs=1)
        box((w - 2 * t - 0.001, t, h - 0.001), (0, s * (d - t) / 2, h / 2), c, 0.0)
    box((w - 2 * t, d - 2 * t, t), (0, 0, t / 2 + 0.001), c, 0.0)
    pts = rrect(0.085, 0.026, 0.012)
    prism([(x, z + h * 0.72) for x, z in pts], -d / 2 - 0.0012, -d / 2 + 0.002, SHADOW, "y")
    box((w * 0.46, 0.0022, h * 0.27), (0, -d / 2 - 0.0008, h * 0.34), PAPER, 0.0)
    text("ARCHIVO", w * 0.075, (0, -d / 2 - 0.0026, h * 0.405), INK)
    for i in range(2):
        box((w * (0.34 - 0.08 * i), 0.001, 0.004), (0, -d / 2 - 0.0024, h * (0.32 - 0.055 * i)), INK, 0.0)
    if open_:
        rng = random.Random(seed)
        y = -d / 2 + 0.02
        while y < d / 2 - 0.02:
            hh = h * rng.uniform(0.86, 1.06)
            box((w - 0.035, 0.007, hh), (rng.uniform(-0.004, 0.004), y, hh / 2 + 0.008), rng.choice(("MAT_FnFolder", "MAT_FnFolder", PAPER, OLD)), 0.0, (rng.uniform(-0.03, 0.10), 0, 0))
            y += rng.uniform(0.016, 0.026)
    else:
        _lid(w, d, h)


def _lid(w, d, z, h=0.045):
    c, e = "MAT_FnCard", 0.010
    box((w + e, d + e, 0.005), (0, 0, z + 0.0045), c, 0.0015, segs=1)
    for s in (-1, 1):
        box((0.004, d + e, h), (s * (w + e - 0.004) / 2, 0, z + 0.004 - h / 2), c, 0.0)
        box((w + e - 0.009, 0.004, h), (0, s * (d + e - 0.004) / 2, z + 0.004 - h / 2), c, 0.0)


def archive_stack():
    """Tres caixes d'arxiu, la de dalt destapada."""
    with group((-0.20, 0, 0), (0, 0, 0.06)):
        _box_file(0.38, 0.32, 0.27)
    with group((-0.18, 0.01, 0.2785), (0, 0, -0.10)):
        _box_file(0.38, 0.32, 0.27, True, 3)
    with group((0.27, 0.02, 0), (0, 0, -0.22)):
        _box_file(0.38, 0.32, 0.27)
    with group((0.27, 0.02, 0), (0, 0, -0.22)):
        with group((0.05, -0.262, 0.178), (1.27, 0, 0)):
            _lid(0.38, 0.32, 0.0)
    with group((0.27, 0.02, 0.2785)):
        _bundle(0.30, 0.22, 0.06, (0, 0, 0), 0.35, 4)
    page(-0.34, -0.42, 0.0006, 0.5, 2, lines=6)


def archive_box():
    """Caixa d'arxiu oberta amb la tapa recolzada."""
    _box_file(0.38, 0.32, 0.27, True, 7)
    with group((0.235, 0.02, 0.178), (0, 1.27, 0.0)):
        _lid(0.38, 0.32, 0.0)


ASSETS = {
    "RV_DeskSteel60": (steel_desk, "Escriptori metàl·lic dels 60 amb papers i un calaix obert", "terra", ["oficina", "ajuntament", "comissaria"]),
    "RV_DeskRolltop": (rolltop, "Buró de roure amb la persiana mig pujada i casellers", "terra", ["oficina", "banc", "correus", "casa"]),
    "RV_ChairSwivelOak": (swivel_chair, "Cadira giratòria de roure amb barrots i rodes", "terra", ["oficina", "correus", "comissaria", "casa"]),
    "RV_Typewriter": (typewriter, "Màquina d'escriure dels anys 30 amb un full posat", "sobretaula", ["oficina", "casa", "comissaria", "premsa"]),
    "RV_AddingMachine": (adding_machine, "Sumadora mecànica amb maneta i rotlle de paper", "sobretaula", ["oficina", "banc", "botiga"]),
    "RV_PhoneWall": (phone_wall, "Telèfon mural de baquelita (z = 0 al centre)", "paret", ["oficina", "bar", "passadís", "presó"]),
    "RV_PhoneOffHook": (phone_desk, "Telèfon de sobretaula color os, amb l'auricular despenjat", "sobretaula", ["oficina", "casa", "motel"]),
    "RV_PhoneCandlestick": (phone_candlestick, "Telèfon de candeler amb l'auricular al ganxo", "sobretaula", ["oficina", "mansió", "hotel"]),
    "RV_Switchboard": (switchboard, "Centraleta telefònica de clavilles amb cordons endollats", "terra", ["correus", "hotel", "ajuntament", "búnker"]),
    "RV_Intercom": (intercom, "Interfon de despatx amb palanques", "sobretaula", ["oficina", "búnker", "presó"]),
    "RV_DeskFan": (desk_fan, "Ventilador de sobretaula amb gàbia cromada", "sobretaula", ["oficina", "casa", "motel", "bar"]),
    "RV_CardCatalog": (card_catalog, "Fitxer de trenta calaixets amb dos d'oberts", "terra", ["biblioteca", "arxiu", "ajuntament"]),
    "RV_FilingFallen": (filing_fallen, "Arxivador bolcat amb els calaixos fora i papers per terra", "terra", ["oficina", "arxiu", "ruïna"]),
    "RV_DossierShelf": (dossier_shelf, "Prestatgeria metàl·lica plena d'expedients i arxivadors", "terra", ["arxiu", "ajuntament", "jutjat"]),
    "RV_ArchiveBox": (archive_box, "Caixa d'arxiu oberta amb la tapa recolzada", "terra", ["arxiu", "oficina", "magatzem"]),
    "RV_ArchiveBoxStack": (archive_stack, "Pila de caixes d'arxiu, una de destapada", "terra", ["arxiu", "oficina", "magatzem"]),
}
