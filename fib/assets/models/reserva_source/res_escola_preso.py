"""Presó, comissaria i sala d'interrogatoris."""
import random
from math import cos, pi, sin, tau

import mansion_builder_lib as L
from furn_lib import (add, ball, bar, box, cushion, cyl, group, knob, pipe, pull, ring, sheet, turn)
from mathutils import Vector, noise
from pilot_car import loft
from res_oficina_lib import (INK, OLD, PAPER, page, pile, prism, rrect, screw, shell, text)

FAMILY = "institucional"
STEEL, CHROME, OAK, IRON, BRASS = "MAT_FnSteel", "MAT_FnChrome", "MAT_FnOak", "MAT_FnIron", "MAT_FnBrass"
GREY, SHADOW, LEATHER, CAST = "MAT_FnGrey", "MAT_FnShadow", "MAT_FnLeather", "MAT_RvCastIron"


def chain(points, mat=IRON, link=0.030, r=0.0032):
    """Cadena de baules ovalades alternades al llarg d'una línia."""
    pts = [Vector(p) for p in points]
    segs = [(b - a).length for a, b in zip(pts, pts[1:])]
    n = max(2, int(sum(segs) / (link * 0.72)))
    for i in range(n):
        q, k = sum(segs) * (i + 0.5) / n, 0
        while k < len(segs) - 1 and q > segs[k]:
            q -= segs[k]
            k += 1
        c, d = pts[k].lerp(pts[k + 1], q / segs[k]), (pts[k + 1] - pts[k]).normalized()
        s = d.cross(Vector((0, 0, 1)))
        s = (s if s.length > 0.05 else Vector((1, 0, 0))).normalized()
        u = d.cross(s) if i % 2 else s
        h, w = link / 2, link * 0.30
        v = d.cross(u)
        rings = []
        for j in range(9):
            e = d * cos(tau * j / 8) + u * sin(tau * j / 8)
            o = c + d * (cos(tau * j / 8) * h) + u * (sin(tau * j / 8) * w)
            rings.append([o + (e * cos(tau * q / 4) + v * sin(tau * q / 4)) * r for q in range(4)])
        o = loft(rings, "Baula", mat)
        L._shade(o, 95.0)
        add(o)


def sag(a, b, drop, n=6):
    a, b = Vector(a), Vector(b)
    return [a.lerp(b, i / n) + Vector((0, 0, -drop * 4 * (i / n) * (1 - i / n))) for i in range(n + 1)]


def strap(points, w, mat=LEATHER, t=0.004, axis=(1, 0, 0)):
    """Corretja plana que segueix una línia; `axis` és la direcció de l'amplada."""
    ax = Vector(axis) * w / 2
    rings = []
    pts = [Vector(p) for p in points]
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        nn = d.cross(ax.normalized()) * t / 2
        rings.append([p - ax - nn, p + ax - nn, p + ax + nn, p - ax + nn])
    o = loft(rings, "Corretja", mat)
    L._shade(o, 30.0)
    add(o)


def buckle(loc, rot=(0, 0, 0), w=0.05):
    with group(loc, rot):
        for a, b in (((-w / 2, -0.018), (w / 2, -0.018)), ((w / 2, -0.018), (w / 2, 0.018)), ((w / 2, 0.018), (-w / 2, 0.018)), ((-w / 2, 0.018), (-w / 2, -0.018))):
            pipe([(a[0], a[1], 0.003), (b[0], b[1], 0.003)], 0.0026, BRASS, segs=6)
        pipe([(0, -0.018, 0.005), (0, 0.021, 0.006)], 0.0020, BRASS, segs=5)


def _frame_z(w, d, z, r, mat):
    pipe([(x, y, z) for x, y in ((0, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2), (-w / 2, -d / 2), (0.001, -d / 2))], r, mat, 0.05, 10, 3)


def _mattress(z, seed, blanket=True, l=1.84, w=0.68):
    cushion((l, w, 0.095), (0, 0, z + 0.05), "MAT_FnTicking", 0.10, r=0.035, wrinkle=0.007, n=14, seed=seed, sag=0.018)
    cushion((0.34, 0.50, 0.10), (-l / 2 + 0.21, 0.01, z + 0.135), "MAT_FnSheet", 0.45, (0, 0.05, 0.06), r=0.045, wrinkle=0.009, n=9, seed=seed + 3, sag=0.02)
    if blanket:
        def fn(u, v):
            x = -0.20 + u * 1.10 + 0.05 * sin(v * 5 + seed)
            y = (v - 0.5) * (w + 0.36)
            over = max(0.0, abs(y) - w / 2 - 0.012)
            zz = z + 0.112 + 0.012 * noise.noise(Vector((x * 5, y * 6, seed))) + 0.016 * max(0, 1 - u * 8) - over * 1.0
            yy = y if over == 0 else (1 if y > 0 else -1) * (w / 2 + 0.018 + 0.006 * sin(x * 22 + seed))
            return Vector((x, yy, zz))
        sheet(fn, 22, 14, 0.009, "MAT_RvKnitGrey", 70)


def prison_bunk():
    """Llitera de presó: dos llits abatibles penjats de cadenes; al llarg de X, paret a y = 0."""
    for i, z in enumerate((0.46, 1.34)):
        with group((0, -0.40, z)):
            pipe([(-0.95, 0.37, 0), (-0.95, -0.35, 0), (0.95, -0.35, 0), (0.95, 0.37, 0), (-0.94, 0.37, 0)], 0.019, GREY, 0.05, 10, 4)
            for k in range(9):
                x = -0.80 + 0.20 * k
                box((0.030, 0.72, 0.003), (x, 0.01, 0.004), STEEL, 0.0)
            for k in range(3):
                box((1.88, 0.030, 0.003), (0, -0.18 + 0.19 * k, 0.0075), STEEL, 0.0)
            for s in (-1, 1):
                box((0.09, 0.012, 0.12), (s * 0.70, 0.393, 0), IRON, 0.003)
                cyl(0.013, 0.12, (s * 0.70, 0.376, 0), IRON, (0, pi / 2, 0), 12)
                ring(0.020, 0.0045, (s * 0.80, -0.352, 0.026), IRON, (0, pi / 2, 0), 14, 6)
                box((0.09, 0.010, 0.09), (s * 0.80, 0.394, 0.66), IRON, 0.003)
                ring(0.022, 0.005, (s * 0.80, 0.376, 0.66), IRON, (0, pi / 2, 0), 14, 6)
                chain([(s * 0.80, -0.350, 0.045), (s * 0.80, 0.365, 0.645)], IRON, 0.064, 0.0052)
                for q in (-1, 1):
                    screw(s * 0.70 + q * 0.030, 0.386, 0.042, 0.007)
            _mattress(0.026, 3 + i * 4, i == 0)
            if i:
                cushion((0.46, 0.34, 0.075), (0.55, 0.0, 0.156), "MAT_RvKnitGrey", 0.2, (0, 0, 0.1), r=0.03, wrinkle=0.006, n=8, seed=5)
                box((0.462, 0.343, 0.006), (0.55, 0.0, 0.156), "MAT_FnBlanket", 0.002, (0, 0, 0.1))


BAR_H = 2.30


def _bars(x0, x1, n, z0=0.0, z1=BAR_H, mat=GREY, r=0.0105):
    for i in range(n):
        x = x0 + (x1 - x0) * i / max(1, n - 1)
        cyl(r, z1 - z0, (x, 0, (z0 + z1) / 2), mat, segs=10)


def _rail(x0, x1, z, holes=(), mat=GREY):
    box((x1 - x0, 0.012, 0.060), ((x0 + x1) / 2, 0, z), mat, 0.003)
    for x in holes:
        turn([(0, 0), (0.017, 0), (0.019, 0.003), (0.012, 0.010), (0, 0.011)], mat, (x, -0.0055, z), (pi / 2, 0, 0), 8)


def cell_bars():
    """Tram fix de reixa de cel·la de 2 m, encaixa amb la porta."""
    for z in (0.045, 0.80, 1.55, 2.255):
        _rail(-1.0, 1.0, z)
    for s in (-1, 1):
        box((0.050, 0.050, BAR_H), (s * 0.975, 0, BAR_H / 2), GREY, 0.004)
        box((0.12, 0.12, 0.010), (s * 0.94, 0, 0.005), GREY, 0.002)
        for y in (-0.042, 0.042):
            screw(s * 0.90, y, 0.0095, 0.009, IRON, (0, 0, 0))
    _bars(-0.86, 0.86, 15, 0.020, BAR_H - 0.020)
    for i in range(15):
        x = -0.86 + 1.72 * i / 14
        for z in (0.80, 1.55):
            turn([(0.0100, -0.040), (0.0165, -0.033), (0.0165, 0.033), (0.0100, 0.040)], GREY, (x, 0, z), segs=8)


def cell_door():
    """Porta de cel·la amb el bastiment, mig oberta, pany de caixa i passaplats."""
    w = 0.98
    for s in (-1, 1):
        box((0.060, 0.060, BAR_H), (s * (w / 2 + 0.032), 0, BAR_H / 2), GREY, 0.004)
        box((0.13, 0.13, 0.010), (s * (w / 2 + 0.045), 0, 0.005), GREY, 0.002)
    box((w + 0.12, 0.058, 0.060), (0, 0, BAR_H - 0.028), GREY, 0.004)
    _rail(-w / 2, w / 2, 2.12)
    for i in range(7):
        cyl(0.0105, 0.16, (-0.40 + 0.80 * i / 6, 0, 2.19), GREY, segs=10)
    box((0.016, 0.070, 0.17), (w / 2 - 0.004, 0.0, 1.05), IRON, 0.003)
    # Full obert cap enfora
    with group((-w / 2 + 0.012, -0.045, 0.02), (0, 0, -0.62)):
        dw, dh = w - 0.03, 2.05
        for x in (0.022, dw - 0.022):
            box((0.044, 0.030, dh), (x, 0, dh / 2), GREY, 0.004)
        for z in (0.030, 0.72, 0.94, 1.18, 1.52, dh - 0.030):
            box((dw - 0.080, 0.012, 0.056), (dw / 2, 0, z), GREY, 0.003)
        for i in range(7):
            x = 0.135 + (dw - 0.27) * i / 6
            if 1 < i < 5:
                cyl(0.0105, 0.72, (x, 0, 0.36), GREY, segs=10)
                cyl(0.0105, dh - 0.98, (x, 0, 0.94 + (dh - 0.98) / 2), GREY, segs=10)
            else:
                cyl(0.0105, dh - 0.04, (x, 0, dh / 2), GREY, segs=10)
        # Passaplats
        box((0.36, 0.17, 0.008), (dw / 2, -0.085, 0.752), GREY, 0.002)
        for s in (-1, 1):
            prism([(-0.165, 0.752), (0.0, 0.752), (0.0, 0.66)], dw / 2 + s * 0.165 - 0.003, dw / 2 + s * 0.165 + 0.003, GREY, "x")
        turn([(0, 0), (0.075, 0), (0.105, 0.016), (0.102, 0.018), (0.072, 0.004), (0, 0.004)], STEEL, (dw / 2, -0.085, 0.7565), segs=22)
        # Pany de caixa
        box((0.17, 0.070, 0.24), (dw - 0.095, -0.012, 1.060), IRON, 0.006)
        box((0.19, 0.008, 0.27), (dw - 0.095, -0.050, 1.060), GREY, 0.003)
        for sx in (-1, 1):
            for sz in (-1, 1):
                turn([(0, 0), (0.009, 0), (0.008, 0.005), (0, 0.007)], IRON, (dw - 0.095 + sx * 0.078, -0.0535, 1.06 + sz * 0.118), (pi / 2, 0, 0), 8)
        cyl(0.017, 0.006, (dw - 0.095, -0.056, 1.085), BRASS, (pi / 2, 0, 0), 16)
        box((0.006, 0.004, 0.018), (dw - 0.095, -0.0585, 1.080), SHADOW, 0.0)
        box((0.045, 0.020, 0.045), (dw + 0.012, 0.0, 1.090), STEEL, 0.004)
        pipe([(dw - 0.095, -0.050, 0.985), (dw - 0.095, -0.100, 0.985), (dw - 0.095, -0.100, 0.870), (dw - 0.095, -0.012, 0.870)], 0.010, IRON, 0.03, 10)
        for z in (0.25, 1.02, 1.80):
            cyl(0.017, 0.11, (-0.006, 0.006, z), IRON, segs=12, bevel=0.003)
            box((0.10, 0.007, 0.055), (0.050, -0.0175, z), IRON, 0.002)
    for z in (0.27, 1.04, 1.82):
        box((0.07, 0.007, 0.050), (-w / 2 - 0.028, -0.0325, z), IRON, 0.002)


def cell_toilet():
    """Vàter i lavabo d'acer d'una sola peça; paret a y = 0, z = 0 a terra."""
    s = STEEL
    prism([(-0.255, 0.02), (-0.004, 0.02), (-0.004, 1.12), (-0.255, 0.98)], -0.19, 0.19, s, "x", 0.012, segs=3)
    # Lavabo enfonsat: anella inclinada i fons
    with group((0, -0.140, 1.058), (0.508, 0, 0)):
        o = loft([[(x, y, z) for x, y in rrect(w, d, r, n=5)] for w, d, z, r in ((0.36, 0.235, -0.004, 0.05), (0.36, 0.235, 0.010, 0.05), (0.33, 0.205, 0.012, 0.055), (0.31, 0.185, 0.004, 0.055))], "Vora", s)
        L._shade(o, 40)
        add(o)
        prism(rrect(0.300, 0.176, 0.05, n=5), 0.0035, 0.0060, GREY, "z")
        cyl(0.017, 0.004, (0, -0.02, 0.0075), SHADOW, segs=14)
        pipe([(0, 0.105, 0.005), (0, 0.100, 0.055), (0, 0.045, 0.060), (0, 0.040, 0.042)], 0.0085, CHROME, 0.025, 10)
        for q in (-1, 1):
            cyl(0.012, 0.018, (q * 0.075, 0.102, 0.016), CHROME, segs=14, bevel=0.003)
    # Tassa
    c = [(0.27, 0.20, 0.0, 0.08, -0.25), (0.25, 0.22, 0.02, 0.08, -0.26), (0.24, 0.26, 0.17, 0.10, -0.29), (0.33, 0.42, 0.33, 0.15, -0.40), (0.37, 0.48, 0.395, 0.17, -0.43), (0.375, 0.485, 0.412, 0.17, -0.433), (0.37, 0.48, 0.420, 0.17, -0.432), (0.26, 0.35, 0.420, 0.125, -0.435), (0.24, 0.33, 0.405, 0.115, -0.435), (0.17, 0.22, 0.300, 0.08, -0.42), (0.10, 0.12, 0.270, 0.045, -0.40)]
    shell(c, s, 45, 7)
    prism(rrect(0.155, 0.20, 0.07, 0, -0.42, 6), 0.296, 0.299, "MAT_RvWater", "z")
    for q in (-1, 1):
        box((0.045, 0.25, 0.012), (q * 0.158, -0.435, 0.4245), "MAT_RvWoodGrey", 0.005)
    cyl(0.019, 0.012, (0.10, -0.255, 0.72), CHROME, (pi / 2, 0, 0), 16, 0.003)
    cyl(0.012, 0.010, (0.10, -0.262, 0.72), GREY, (pi / 2, 0, 0), 12)
    prism([(x - 0.07, z + 0.68) for x, z in rrect(0.145, 0.135, 0.02)], -0.2585, -0.2545, SHADOW, "y")
    cyl(0.050, 0.10, (-0.07, -0.235, 0.68), PAPER, (0, pi / 2, 0), 20)
    for x in (-0.165, 0.165):
        for z in (0.08, 0.50, 0.92):
            screw(x, -0.2555, z, 0.006, GREY)


def interrogation_table():
    """Taula d'interrogatori d'acer amb argolla, manilles i llum orientable."""
    w, d, h = 1.40, 0.72, 0.76
    prism(rrect(w, d, 0.03), h - 0.030, h, STEEL, "z", 0.004)
    box((w - 0.10, d - 0.10, 0.045), (0, 0, h - 0.050), GREY, 0.004)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.045, 0.045, h - 0.045), (sx * (w / 2 - 0.08), sy * (d / 2 - 0.08), (h - 0.045) / 2 + 0.004), GREY, 0.005)
            box((0.11, 0.11, 0.008), (sx * (w / 2 - 0.08), sy * (d / 2 - 0.08), 0.004), GREY, 0.002)
            for q in (-1, 1):
                screw(sx * (w / 2 - 0.08) + q * 0.040, sy * (d / 2 - 0.08) + q * 0.040, 0.0076, 0.007, IRON, (0, 0, 0))
        box((0.030, d - 0.20, 0.030), (sx * (w / 2 - 0.08), 0, 0.16), GREY, 0.004)
    box((w - 0.18, 0.030, 0.030), (0, 0, 0.163), GREY, 0.004)
    # Argolla
    box((0.13, 0.075, 0.008), (0.12, 0.16, h + 0.0035), IRON, 0.003)
    for q in (-1, 1):
        screw(0.12 + q * 0.050, 0.16, h + 0.007, 0.008, STEEL, (0, 0, 0))
    pipe([(0.085, 0.16, h + 0.004), (0.085, 0.16, h + 0.050), (0.155, 0.16, h + 0.050), (0.155, 0.16, h + 0.004)], 0.0075, IRON, 0.03, 10, 5)
    with group((0.12, 0.14, h)):
        _cuffs(((-0.16, 0.03, 0.3), (0.17, 0.05, -0.5)), (0, 0.02, 0.045))
    # Llum de braç
    with group((-0.50, 0.20, h)):
        turn([(0, 0), (0.085, 0), (0.088, 0.008), (0.075, 0.022), (0.020, 0.032), (0.012, 0.045), (0, 0.045)], "MAT_FnBlack", segs=26)
        pipe([(0, 0, 0.03), (0, 0, 0.26), (0.08, -0.03, 0.40), (0.17, -0.07, 0.43)], 0.0075, CHROME, 0.09, 10, 7)
        with group((0.19, -0.078, 0.425), (-0.35, -0.60, 0)):
            turn([(0, 0.055), (0.018, 0.055), (0.026, 0.045), (0.030, 0.015), (0.075, -0.055), (0.088, -0.075), (0.090, -0.082), (0.084, -0.076), (0.070, -0.050), (0.024, 0.010), (0, 0.012)], "MAT_FnShadeEnamel", segs=28)
            turn([(0, -0.058), (0.018, -0.052), (0.027, -0.032), (0.022, -0.012), (0.012, 0.004), (0, 0.012)], "MAT_FnBulb", segs=16)
        pipe([(-0.08, 0.02, 0.012), (-0.14, 0.09, 0.004), (-0.13, 0.17, 0.004), (-0.13, 0.182, -0.02), (-0.13, 0.182, -0.10)], 0.0035, "MAT_FnBlack", 0.03, 6)
    box((0.24, 0.33, 0.008), (-0.12, -0.12, h + 0.0045), "MAT_FnFolder", 0.002, (0, 0, 0.12))
    page(-0.115, -0.125, h + 0.0092, 0.18, 2, lines=7)
    with group((0.46, -0.16, h)):
        turn([(0, 0), (0.062, 0), (0.066, 0.006), (0.066, 0.024), (0.056, 0.026), (0.052, 0.009), (0, 0.008)], "MAT_FnGlassAmber", segs=24)
        for i in range(5):
            a = 1.3 * i
            pipe([(cos(a) * 0.03, sin(a) * 0.03, 0.014), (cos(a + 0.6) * 0.012, sin(a + 0.6) * 0.012, 0.016 + 0.004 * i)], 0.0038, OLD, segs=6)


def _cuffs(ends, centre=(0, 0, 0.01)):
    """Parell de manilles ajagudes: braçal amb dents, caixa del pany i cadeneta."""
    for (x, y, a) in ends:
        with group((x, y, 0.0065), (0, 0, a)):
            ring(0.034, 0.0042, (0, 0, 0), CHROME, a=30, b=7)
            box((0.030, 0.021, 0.0125), (0.036 if x < centre[0] else -0.036, 0.004, 0), CHROME, 0.003)
            for k in range(7):
                t = 1.2 + 0.16 * k + (0 if x < 0 else 0)
                box((0.0030, 0.0040, 0.0060), (cos(t) * 0.0385, sin(t) * 0.0385, 0), CHROME, 0.0, (0, 0, t))
            box((0.0025, 0.007, 0.001), (0.036 if x < centre[0] else -0.036, 0.004, 0.0065), SHADOW, 0.0)
        s = 1 if x < centre[0] else -1
        p = (x + s * 0.052 * cos(a), y + s * 0.052 * sin(a) + 0.004, 0.007)
        chain([p, Vector(p).lerp(Vector(centre), 0.5) - Vector((0, 0, 0.0)), centre], CHROME, 0.017, 0.0018)


def handcuffs():
    """Manilles d'acer amb la clau."""
    _cuffs(((-0.075, 0.0, 0.25), (0.070, 0.018, -0.35)), (0.0, -0.018, 0.0055))
    with group((0.02, -0.075, 0.003), (0, 0, 0.6)):
        ring(0.010, 0.0020, (-0.020, 0, 0), STEEL, a=16, b=6)
        pipe([(-0.010, 0, 0), (0.028, 0, 0)], 0.0022, STEEL, segs=7)
        box((0.004, 0.008, 0.002), (0.024, 0.004, 0), STEEL, 0.0)


def shackles():
    """Grillons antics de paret amb cadena; z = 0 a la placa."""
    box((0.16, 0.014, 0.20), (0, -0.008, 0), CAST, 0.005)
    for sx in (-1, 1):
        for sz in (-1, 1):
            turn([(0, 0), (0.013, 0), (0.011, 0.007), (0, 0.010)], CAST, (sx * 0.055, -0.0145, sz * 0.072), (pi / 2, 0, 0), 9)
    ring(0.036, 0.0075, (0, -0.034, -0.026), CAST, (0.25, 0.0, 0), 22, 8)
    pipe([(-0.022, -0.012, 0.010), (-0.022, -0.042, 0.010), (0.022, -0.042, 0.010), (0.022, -0.012, 0.010)], 0.0085, CAST, 0.02, 9)
    for s, ln in ((-1, 0.62), (1, 0.50)):
        end = Vector((s * 0.17, -0.052, -ln))
        chain([(s * 0.012, -0.040, -0.062), (s * 0.075, -0.046, -ln * 0.5), end + Vector((0, 0, 0.066))], CAST, 0.048, 0.0055)
        with group(end, (0, s * 0.12, 0)):
            # Dues meitats amb frontissa i passador
            for q in (-1, 1):
                pts = [(q * cos(t) * 0.050, sin(t) * 0.050) for t in [-pi / 2 + 0.12 + (pi - 0.24) * i / 12 for i in range(13)]]
                rings = [[(x * k, y0, z * k) for k, y0 in ((0.93, -0.017), (1.07, -0.017), (1.07, 0.017), (0.93, 0.017))] for x, z in pts]
                o = loft(rings, "Grillo", CAST)
                L._shade(o, 40.0)
                add(o)
            for z in (-0.052, 0.052):
                box((0.024, 0.040, 0.016), (0, 0, z), CAST, 0.004)
            cyl(0.006, 0.056, (0, 0, -0.053), IRON, (pi / 2, 0, 0), 10)
            ring(0.013, 0.0045, (0, 0, 0.069), CAST, (pi / 2, 0, 0), 14, 6)


def ball_chain():
    """Bola de presidiari amb cadena i grilló obert."""
    ball(0.105, (0, 0, 0.104), CAST, segs=28)
    turn([(0, 0), (0.030, 0), (0.028, 0.010), (0.012, 0.014), (0, 0.014)], CAST, (0.060, -0.030, 0.183), (0.28, 0.62, 0), 14)
    ring(0.017, 0.0055, (0.071, -0.036, 0.199), CAST, (pi / 2, 0.3, 0.5), 16, 6)
    chain([(0.085, -0.050, 0.192), (0.135, -0.09, 0.10), (0.18, -0.13, 0.012), (0.28, -0.12, 0.009), (0.36, -0.03, 0.009), (0.46, 0.02, 0.009), (0.513, 0.034, 0.016)], CAST, 0.046, 0.0052)
    with group((0.59, -0.09, 0.021), (0, 0, 0.5)):
        for q, op in ((-1, 0.0), (1, 0.55)):
            with group((0, -0.060, 0), (0, 0, op)):
                pts = [(q * cos(t) * 0.058, sin(t) * 0.058 + 0.060) for t in [-pi / 2 + 0.10 + (pi - 0.20) * i / 12 for i in range(13)]]
                o = loft([[(x * 1.0 + (k - 1) * x, y0 * 1.0 + (k - 1) * (y0 - 0.060), z) for k, z in ((0.93, -0.019), (1.07, -0.019), (1.07, 0.019), (0.93, 0.019))] for x, y0 in pts], "Grillo", CAST)
                L._shade(o, 40.0)
                add(o)
                box((0.018, 0.020, 0.038), (q * 0.010, 0.123, 0), CAST, 0.004)
        cyl(0.008, 0.050, (0, -0.062, 0), IRON, segs=10)
        ring(0.012, 0.0042, (-0.010, 0.137, 0), CAST, (0, pi / 2, 0), 12, 6)


def restraint_chair():
    """Cadira de contenció de roure amb corretges i reposapeus."""
    m = OAK
    for s in (-1, 1):
        box((0.062, 0.062, 0.656), (s * 0.29, -0.25, 0.332), m, 0.008)
        prism([(0.20, 0.004), (0.262, 0.004), (0.262, 0.44), (0.345, 1.28), (0.285, 1.28), (0.20, 0.46)], s * 0.29 - 0.031, s * 0.29 + 0.031, m, "x", 0.008)
        prism([(-0.36, 0.662), (0.235, 0.662), (0.240, 0.700), (-0.33, 0.700), (-0.362, 0.688)], s * 0.29 - 0.052, s * 0.29 + 0.052, m, "x", 0.008, segs=2)
        for z in (0.15, 0.40):
            box((0.040, 0.44, 0.070), (s * 0.29, -0.015, z), m, 0.005)
        # Corretja de braç, mig descordada en un costat
        x = s * 0.29
        strap([(x - 0.058, -0.20, 0.672), (x - 0.058, -0.20, 0.704), (x - 0.045, -0.20, 0.745), (x, -0.20, 0.768), (x + 0.045, -0.20, 0.745), (x + 0.058, -0.20, 0.704), (x + 0.058, -0.20, 0.672)], 0.046, axis=(0, 1, 0))
        buckle((x + 0.020, -0.20, 0.7625), (0, 0.42, pi / 2), 0.056)
        strap([(s * 0.24, -0.286, 0.26), (s * 0.24, -0.33, 0.255), (s * 0.17, -0.375, 0.25), (s * 0.10, -0.33, 0.255), (s * 0.10, -0.286, 0.26)], 0.045, axis=(0, 0, 1))
        buckle((s * 0.17, -0.3780, 0.25), (pi / 2, 0, 0), 0.054)
    for y in (-0.25,):
        box((0.53, 0.040, 0.10), (0, y, 0.40), m, 0.006)
        box((0.53, 0.030, 0.12), (0, y, 0.26), m, 0.006)
    box((0.53, 0.036, 0.09), (0, 0.232, 0.40), m, 0.006)
    box((0.62, 0.52, 0.036), (0, -0.02, 0.466), m, 0.010, segs=3)
    cushion((0.50, 0.42, 0.05), (0, -0.03, 0.505), "MAT_FnVinylBlack", 0.3, r=0.022, wrinkle=0.003, n=9)
    with group((0, 0.245, 0.50), (-0.098, 0, 0)):
        for i in range(4):
            box((0.53, 0.024, 0.135), (0, 0, 0.13 + 0.165 * i), m, 0.006)
        cushion((0.30, 0.18, 0.06), (0, -0.045, 0.66), "MAT_FnVinylBlack", 0.25, (pi / 2, 0, 0), r=0.024, wrinkle=0.003, n=8)
        strap([(-0.27, -0.016, 0.36), (-0.24, -0.09, 0.355), (-0.12, -0.17, 0.345), (0.05, -0.185, 0.335), (0.19, -0.13, 0.345), (0.27, -0.016, 0.36)], 0.058, axis=(0, 0, 1))
        buckle((0.01, -0.186, 0.340), (pi / 2, 0, -0.08), 0.064)
        # Corretja del cap, solta
        for s in (-1, 1):
            strap([(s * 0.15, -0.014, 0.70), (s * 0.19, -0.06, 0.685), (s * 0.20, -0.075, 0.60), (s * 0.185, -0.055, 0.52)], 0.036, axis=(0, 1, 0))
    with group((0, -0.42, 0.10), (0.30, 0, 0)):
        box((0.48, 0.24, 0.024), (0, 0, 0), m, 0.006)
        for i in range(5):
            box((0.44, 0.008, 0.004), (0, -0.08 + 0.04 * i, 0.0135), "MAT_FnRubber", 0.0)
    for s in (-1, 1):
        bar((s * 0.20, -0.25, 0.13), (s * 0.20, -0.50, 0.045), 0.030, 0.030, m, 0.004)
        for y in (-0.25, 0.231):
            box((0.09, 0.09, 0.012), (s * 0.29, y, 0.006), IRON, 0.003)


def electric_chair():
    """Cadira elèctrica: roure massís, casc amb elèctrode, corretges i cables."""
    with group((0, 0, 0.034)):
        _electric()


def _electric():
    m = "MAT_FnWalnut"
    for s in (-1, 1):
        prism([(-0.31, 0), (-0.23, 0), (-0.23, 0.70), (-0.31, 0.70)], s * 0.32 - 0.040, s * 0.32 + 0.040, m, "x", 0.008)
        prism([(0.20, 0), (0.29, 0), (0.29, 0.46), (0.40, 1.42), (0.325, 1.46), (0.20, 0.48)], s * 0.32 - 0.040, s * 0.32 + 0.040, m, "x", 0.008)
        prism([(-0.42, 0.700), (0.255, 0.700), (0.262, 0.745), (-0.40, 0.745), (-0.425, 0.728)], s * 0.32 - 0.070, s * 0.32 + 0.070, m, "x", 0.010, segs=2)
        box((0.050, 0.46, 0.10), (s * 0.32, -0.015, 0.42), m, 0.006)
        box((0.050, 0.46, 0.07), (s * 0.32, -0.015, 0.13), m, 0.006)
        x = s * 0.32
        for y in (-0.28, -0.02):
            strap([(x - 0.076, y, 0.708), (x - 0.074, y, 0.752), (x - 0.050, y, 0.800), (x, y, 0.820), (x + 0.050, y, 0.800), (x + 0.074, y, 0.752), (x + 0.076, y, 0.708)], 0.050, axis=(0, 1, 0))
            buckle((x + 0.022, y, 0.8135), (0, 0.42, pi / 2), 0.060)
        for y in (-0.27, 0.245):
            turn([(0, 0), (0.055, 0), (0.060, 0.010), (0.052, 0.030), (0.045, 0.036), (0, 0.036)], "MAT_FnPorcelain", (x, y, -0.034), segs=20)
    box((0.60, 0.050, 0.11), (0, -0.27, 0.42), m, 0.006)
    box((0.60, 0.050, 0.10), (0, 0.245, 0.42), m, 0.006)
    box((0.70, 0.55, 0.045), (0, -0.03, 0.490), m, 0.010, segs=3)
    with group((0, 0.262, 0.52), (-0.114, 0, 0)):
        for i in range(3):
            box((0.565, 0.034, 0.20), (0, 0.0, 0.17 + 0.27 * i), m, 0.007)
        box((0.80, 0.075, 0.07), (0, 0.010, 0.955), m, 0.010, segs=3)
        strap([(-0.30, -0.02, 0.42), (-0.27, -0.11, 0.415), (-0.13, -0.20, 0.40), (0.06, -0.21, 0.395), (0.21, -0.15, 0.40), (0.30, -0.02, 0.42)], 0.070, axis=(0, 0, 1))
        buckle((0.02, -0.2135, 0.400), (pi / 2, 0, -0.06), 0.078)
        # Capçal i casc
        box((0.10, 0.026, 0.42), (0, -0.026, 0.78), m, 0.006)
        cushion((0.17, 0.12, 0.05), (0, -0.060, 0.80), LEATHER, 0.25, (pi / 2, 0, 0), r=0.02, wrinkle=0.002, n=7)
        pipe([(0, 0.01, 0.94), (0, 0.01, 1.13), (0, -0.14, 1.13), (0, -0.14, 1.04)], 0.010, IRON, 0.05, 10, 5)
        with group((0, -0.14, 0.90)):
            turn([(0.098, 0.0), (0.100, 0.03), (0.088, 0.075), (0.058, 0.108), (0.020, 0.121), (0, 0.122), (0, 0.117), (0.018, 0.116), (0.054, 0.103), (0.083, 0.072), (0.094, 0.03), (0.093, 0.0), (0.098, 0.0)], LEATHER, segs=26, angle=70)
            ring(0.0985, 0.0050, (0, 0, 0.004), IRON, a=28, b=6)
            for a in (0, pi / 2):
                pipe([(cos(a) * cos(t) * 0.1015, sin(a) * cos(t) * 0.1015, 0.02 + sin(t) * 0.103) for t in [pi * i / 10 for i in range(11)]], 0.0042, "MAT_FnCopper", 0, 7, 1)
            turn([(0, 0), (0.024, 0), (0.024, 0.008), (0.012, 0.012), (0.012, 0.026), (0.018, 0.028), (0.018, 0.036), (0, 0.040)], BRASS, (0, 0, 0.118), segs=16)
            for s in (-1, 1):
                strap([(s * 0.097, 0, 0.01), (s * 0.103, -0.01, -0.06), (s * 0.085, -0.02, -0.14)], 0.026, axis=(0, 1, 0))
            pipe([(0, 0, 0.150), (0.05, 0.02, 0.19), (0.18, 0.13, 0.12), (0.30, 0.20, -0.20), (0.30, 0.17, -0.62)], 0.0085, "MAT_FnRubber", 0.12, 8, 6)
    # Elèctrode de la cama i caixa de connexions
    box((0.60, 0.030, 0.17), (0, -0.318, 0.27), m, 0.006)
    for s in (-1, 1):
        strap([(s * 0.23, -0.334, 0.27), (s * 0.23, -0.39, 0.265), (s * 0.15, -0.44, 0.26), (s * 0.07, -0.39, 0.265), (s * 0.07, -0.334, 0.27)], 0.055, axis=(0, 0, 1))
        buckle((s * 0.15, -0.4435, 0.26), (pi / 2, 0, 0), 0.062)
    box((0.055, 0.018, 0.075), (0.15, -0.344, 0.27), "MAT_FnCopper", 0.003)
    box((0.20, 0.10, 0.15), (0.14, 0.345, 0.115), GREY, 0.008)
    turn([(0, 0), (0.030, 0), (0.030, 0.012), (0.018, 0.018), (0, 0.020)], BRASS, (0.14, 0.396, 0.12), (-pi / 2, 0, 0), 16)
    pipe([(0.15, -0.350, 0.24), (0.22, -0.40, 0.10), (0.43, -0.28, -0.024), (0.44, 0.12, -0.024), (0.34, 0.32, -0.024), (0.20, 0.36, 0.06)], 0.0085, "MAT_FnRubber", 0.10, 8, 5)
    pipe([(0.06, 0.35, 0.08), (-0.10, 0.42, -0.022), (-0.30, 0.52, -0.022)], 0.011, "MAT_FnRubber", 0.08, 8, 5)


ASSETS = {
    "RV_PrisonBunk": (prison_bunk, "Llitera de presó abatible penjada de cadenes (z = 0 a terra)", "paret", ["presó", "comissaria", "búnker"]),
    "RV_CellBars": (cell_bars, "Tram fix de reixa de cel·la de 2 m", "terra", ["presó", "comissaria", "ajuntament"]),
    "RV_CellDoor": (cell_door, "Porta de reixa de cel·la mig oberta, amb passaplats", "terra", ["presó", "comissaria", "ajuntament"]),
    "RV_CellToilet": (cell_toilet, "Vàter i lavabo d'acer d'una peça (z = 0 a terra)", "paret", ["presó", "comissaria"]),
    "RV_InterrogationTable": (interrogation_table, "Taula d'interrogatori amb argolla, manilles i llum", "terra", ["presó", "comissaria", "búnker"]),
    "RV_Handcuffs": (handcuffs, "Manilles amb la clau", "sobretaula", ["presó", "comissaria"]),
    "RV_ShacklesWall": (shackles, "Grillons de paret amb cadena (z = 0 a la placa)", "paret", ["presó", "catacumbes", "soterrani"]),
    "RV_BallAndChain": (ball_chain, "Bola de presidiari amb cadena i grilló", "terra", ["presó", "catacumbes", "museu"]),
    "RV_RestraintChair": (restraint_chair, "Cadira de contenció amb corretges", "terra", ["presó", "hospital", "búnker"]),
    "RV_ElectricChair": (electric_chair, "Cadira elèctrica amb casc i cables", "terra", ["presó", "búnker"]),
}
