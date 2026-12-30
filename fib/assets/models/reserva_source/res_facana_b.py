"""Obra, escales, art déco i teulada del kit de reserva (finestres i aparadors a `res_facana.py`)."""
from math import atan2, cos, pi, radians, sin, tau
from random import Random

from furn_lib import L, box, cyl, group, pipe, ring, turn
from pilot_car import catmull, loft
from res_obra_lib import (Vector, add, circle, frame, plan, poly, prof, raw_poly, rod, rooftile, screw, slab, spiral, stone, strap, wall, wires)

FAMILY = "arquitectura"
IRON, RUST, BRASS, STEEL, CAST = "MAT_FnIron", "MAT_FnRust", "MAT_FnBrass", "MAT_FnSteel", "MAT_RvCastIron"
CONC, SAND, LIME, BRICK, TILE = "MAT_RvConcrete", "MAT_RvSandstone", "MAT_RvPlasterWhite", "MAT_RvBrickPlain", "MAT_FnTerracotta"
PANE, GREY, GALV, DARK = "MAT_RvGlassPane", "MAT_RvWoodGrey", "MAT_RvGalvanized", "MAT_FnShadow"


# --- Escales -----------------------------------------------------------------------

def fire_escape():
    """Mòdul d'una planta (3 m): replà a z = 3 i tram que hi puja. S'apila cada 3 m."""
    paint, H, W, D = "MAT_RvPaintMaroon", 3.0, 3.6, 1.50
    x0, x1, yin = -1.05, 1.15, -0.76           # forat de l'escala: carril de fora
    # Marc i reixeta del replà
    for y, a, b in ((-0.02, -W / 2, W / 2), (-D, -W / 2, W / 2), (yin, x0 - 0.3, x1)):
        slab((b - a, 0.05, 0.10), ((a + b) / 2, y, H - 0.052), paint, 0.004)
    for x, ya, yb in ((-W / 2, -D, 0), (W / 2, -D, 0), (x1, -D, yin), (x0 - 0.3, -D, yin)):
        slab((0.05, abs(yb - ya) - 0.04, 0.094), (x, (ya + yb) / 2, H - 0.052), paint, 0.004)
    n = 21
    for i in range(1, n):
        y = -D * i / n
        spans = [(-W / 2, W / 2)] if y > yin else [(-W / 2, x0 - 0.3), (x1, W / 2)]
        for a, b in spans:
            rod((a + 0.02, y, H - 0.018), (b - 0.02, y, H - 0.018), 0.007, paint, 0.026) if False else slab((b - a - 0.04, 0.007, 0.026), ((a + b) / 2, y, H - 0.018), paint, 0.0)
    for i in range(1, 12):
        x = -W / 2 + W * i / 12
        ya = yin if x0 - 0.3 < x < x1 else -D
        slab((0.008, -ya - 0.04, 0.010), (x, ya / 2, H - 0.028), paint, 0.0)
    # Tornapuntes a la paret
    for x in (-W / 2 + 0.05, W / 2 - 0.05):
        rod((x, -0.03, H - 0.95), (x, -D + 0.08, H - 0.11), 0.045, paint)
        slab((0.12, 0.016, 0.24), (x, -0.008, H - 0.98), RUST, 0.004)
        for z in (-0.08, 0.08):
            screw(x, -0.015, H - 0.98 + z, IRON, 0.016, 0.014)
    # Tram d'escala
    steps = 14
    yc, w = (-D + yin) / 2, 0.62
    xb, xt = -1.15, x1
    for s in (-1, 1):
        y = yc + s * (w / 2 + 0.012)
        rod((xb, y, 0.03), (xt, y, H - 0.05), 0.016, paint, 0.016) if False else poly([(xb - 0.10, 0.0), (xb + 0.10, 0.0), (xt + 0.015, H - 0.17), (xt + 0.015, H - 0.004), (xt - 0.10, H - 0.004)], y - 0.006, y + 0.006, paint, 0.0)
        # Passamà del tram
        off = 0.86
        pipe([(xb + 0.02, y, 0.05), (xb + 0.02, y, off), (xt - 0.02, y, H - 0.06 + off), (xt - 0.02, y, H - 0.05)], 0.016, paint, 0.06, 8, 3) if s < 0 else None
        if s < 0:
            for t in (0.33, 0.66):
                rod((xb + (xt - xb) * t, y, H * t), (xb + (xt - xb) * t, y, H * t + off - 0.02), 0.018, paint)
            rod((xb + 0.02, y, 0.47), (xt - 0.02, y, H + 0.37), 0.014, paint)
    for i in range(1, steps):
        z = H * i / steps
        x = xb + (xt - xb) * i / steps
        for k in range(4):
            slab((0.008 if k in (1, 2) else 0.012, w - 0.002, 0.028), (x - 0.09 + 0.06 * k, yc, z), paint, 0.0)
        for yy in (-0.2, 0.0, 0.2):
            slab((0.18, 0.006, 0.014), (x, yc + yy, z - 0.004), paint, 0.0)
    # Barana del replà
    pts = [(-W / 2, -0.03), (-W / 2, -D), (W / 2, -D), (W / 2, -0.03)]
    for z in (H + 0.52, H + 1.02):
        pipe([(x, y, z) for x, y in pts], 0.016, paint, 0.05, 8, 3)
    for (xa, ya), (xx, yy) in zip(pts[:-1], pts[1:]):
        k = 4 if abs(xx - xa) > 1 else 2
        for i in range(0 if xa == pts[0][0] and ya == pts[0][1] else 1, k + 1):
            t = i / k
            rod((xa + (xx - xa) * t, ya + (yy - ya) * t, H - 0.04), (xa + (xx - xa) * t, ya + (yy - ya) * t, H + 1.02), 0.030, paint)
    pipe([(x1 + 0.0, yin, H + 1.02), (x0 - 0.3, yin, H + 1.02), (x0 - 0.3, -D, H + 1.02)], 0.016, paint, 0.05, 8, 3)
    pipe([(x1 + 0.0, yin, H + 0.52), (x0 - 0.3, yin, H + 0.52), (x0 - 0.3, -D, H + 0.52)], 0.012, paint, 0.05, 8, 3)
    for x in (x0 - 0.3, -0.1, x1):
        rod((x, yin, H - 0.04), (x, yin, H + 1.035), 0.030, paint)


def wood_stairs():
    """Tram de 13 graons: puja 2,4 m cap a +Y; 1 m d'ample."""
    n, run, rise, w = 13, 0.25, 2.4 / 13, 1.0
    y0 = -n * run / 2
    rng = Random(3)
    for s in (-1, 1):
        x = s * (w / 2 - 0.03)
        prof([(y0 - 0.02, 0.0), (y0 + 0.24, 0.0), (y0 + n * run, 2.4 - rise - 0.10), (y0 + n * run, 2.4 - 0.032), (y0 + n * run - 0.12, 2.4 - 0.032), (y0 - 0.02, 0.12)], x - 0.024, x + 0.024, GREY, 0.004)
    for i in range(n):
        y, z = y0 + run * i, rise * (i + 1)
        worn = rng.uniform(-0.006, 0.006)
        box((w + 0.02, run + 0.045, 0.040), (0, y + run / 2 - 0.02, z - 0.020), "MAT_FnPine", 0.010, (worn * 0.5, worn, 0))
        if i not in (4,):
            slab((w - 0.12, 0.018, rise - 0.035), (0, y + 0.018, z - rise / 2 - 0.02), GREY, 0.0)
    for s in (1,):
        x = s * (w / 2 - 0.02)
        for i, t in ((0, 0.10), (4, 0), (8, 0), (12, 0)):
            y, z = y0 + run * (i + 0.5), rise * (i + 1)
            if i in (0, 12):
                box((0.085, 0.085, 1.08), (x, y, z + 0.50), "MAT_FnPine", 0.008)
                turn([(0.060, 0), (0.060, 0.02), (0.03, 0.035), (0.055, 0.075), (0.045, 0.11), (0, 0.13)], "MAT_FnPine", (x, y, z + 1.035), segs=16)
            else:
                slab((0.05, 0.05, 0.92), (x, y, z + 0.45), "MAT_FnPine", 0.005)
        a, b = (x, y0 + run * 0.5, rise + 0.90), (x, y0 + run * 12.5, rise * 13 + 0.90)
        rod(a, b, 0.065, "MAT_FnPine", 0.050)
        rod((x, a[1], a[2] - 0.42), (x, b[1], b[2] - 0.42), 0.026, "MAT_FnPine", 0.10)


def spiral_stairs():
    """Escala de cargol de ferro colat: 14 graons, 2,8 m d'alçada, 1,5 m de diàmetre."""
    n, H, R, da = 14, 2.8, 0.76, radians(26)
    cyl(0.055, H + 0.95, (0, 0, (H + 0.95) / 2), CAST, segs=20)
    turn([(0.17, 0), (0.17, 0.02), (0.10, 0.045), (0.075, 0.10), (0.055, 0.12)], CAST, segs=24)
    turn([(0.055, 0), (0.075, 0.02), (0.05, 0.05), (0.085, 0.11), (0.07, 0.17), (0, 0.20)], BRASS, (0, 0, H + 0.945), segs=20)
    rail = []
    for i in range(n):
        z, a = H * (i + 1) / n, da * i - pi / 2
        with group((0, 0, z), (0, 0, a)):
            half = 0.262
            pts = [(0.06, -0.045), (R * cos(half), -R * sin(half)), (R, 0), (R * cos(half), R * sin(half)), (0.06, 0.045)]
            if i == n - 1:
                pts = [(0.06, -0.045), (R * cos(half), -R * sin(half)), (R, 0), (R * 0.72, R * 0.76), (0.0, R * 0.80), (-0.06, 0.045)]
            plan(pts, -0.016, 0.0, CAST)
            # Relleu antilliscant i mènsula calada
            for k in range(6):
                r = 0.20 + 0.095 * k
                hw = r * 0.215
                slab((0.012, hw * 2, 0.005), (r, 0, 0.0015), CAST, 0.0)
            rod((0.0, 0, -0.10), (0.0, 0, -0.012), 0.13, CAST, 0.13)
            with group((0, -0.03, 0)):
                strap([(0.05 + 0.68 * t / 8, -0.030 - 0.11 * (1 - t / 8) ** 1.6) for t in range(9)], 0.012, 0.018, CAST)
                strap(circle(0.17, -0.058, 0.034, 12), 0.012, 0.009, CAST, 0, True)
                strap(circle(0.27, -0.046, 0.024, 12), 0.012, 0.009, CAST, 0, True)
            q = (R - 0.035, -0.10)
            rod((q[0], q[1], -0.03), (q[0], q[1], 0.90), 0.016, CAST)
            turn([(0.008, -0.045), (0.020, -0.015), (0.014, 0), (0.020, 0.015), (0.008, 0.045)], CAST, (q[0], q[1], 0.45), segs=8)
        rail.append(Vector(((R - 0.035) * cos(a) + 0.10 * sin(a), (R - 0.035) * sin(a) - 0.10 * cos(a), z + 0.90)))
    path = [tuple(v) for v in catmull(rail, 4)]
    pipe(path, 0.021, "MAT_FnWalnut", 0.01, 10, 1)
    wires([[(x, y, z - 0.60) for x, y, z in path], [(x, y, z - 0.30) for x, y, z in path]], 0.007, CAST, 6)


def stone_stairs():
    """Escala de pedra adossada: 8 graons fins a un replà d'1,1 m a z = 1,36; puja cap a +X."""
    n, run, rise, D = 8, 0.28, 0.17, 1.05
    x0 = -1.67
    top = n * rise
    xl = x0 + n * run
    # Cos amb arc sota el replà
    arch = [(xl + 0.60 + 0.33 * cos(a), 0.55 + 0.33 * sin(a)) for a in [pi * i / 10 for i in range(11)]]
    body = [(x0 + run, 0.0), (xl + 0.27, 0.0)] + list(reversed(arch)) + [(xl + 0.93, 0.0), (xl + 1.10, 0.0), (xl + 1.10, top - 0.06), (xl, top - 0.06)]
    for i in range(n - 1, 0, -1):
        body += [(x0 + run * (i + 0.0) + 0.02, rise * (i + 1) - 0.055), (x0 + run * i + 0.02, rise * i - 0.055)] if i > 1 else [(x0 + run + 0.02, rise * 2 - 0.055)]
    poly(body, -D + 0.03, -0.004, LIME)
    rng = Random(4)
    slab((0.80, 0.02, 0.92), (xl + 0.60, -0.03, 0.466), DARK, 0.0)
    for i in range(n):
        x, z = x0 + run * i, rise * (i + 1)
        w = 1.10 + 0.03 if i == n - 1 else run + 0.045
        if i == n - 1:
            stone((run + 1.12, D - 0.07, 0.058), (x + (run + 1.10) / 2, -(D - 0.07) / 2 - 0.004, z - 0.029), SAND, i, (0, 0, 0), 2, 0.04, 0.008)
        else:
            stone((w, D - 0.07, 0.060), (x + w / 2 - 0.03, -(D - 0.07) / 2 - 0.004, z - 0.030), SAND, i, (0, rng.uniform(-0.006, 0.006), 0), 2, 0.05, 0.010)
        if i == 0:
            slab((run, D - 0.03, 0.118), (x + run / 2 + 0.005, -D / 2 + 0.010, 0.062), SAND, 0.01)
    # Dovelles de l'arc
    for i in range(9):
        a = pi * (i + 0.5) / 9
        with group((xl + 0.60 + 0.41 * cos(a), -D + 0.055, 0.55 + 0.41 * sin(a)), (0, pi / 2 - a, 0)):
            stone((0.135, 0.09, 0.17), (0, 0, 0), SAND, 30 + i, (0, 0, 0), 1, 0.08, 0.02)
    # Ampit massís que acompanya els graons
    par = [(xl, top - 0.27), (x0 + 0.40, 0.004), (x0 + 0.02, 0.004), (x0 + 0.02, 0.86), (x0 + 0.22, 0.90), (xl + 0.05, top + 0.88), (xl + 1.106, top + 0.88), (xl + 1.106, top - 0.27)]
    poly(par, -D - 0.001, -D + 0.16, LIME, 0.01)
    cop = [(x0 - 0.02, 0.855), (x0 + 0.23, 0.895), (xl + 0.05, top + 0.875), (xl + 1.14, top + 0.875), (xl + 1.14, top + 0.93), (xl + 0.04, top + 0.93), (x0 + 0.21, 0.952), (x0 - 0.02, 0.912)]
    poly(cop, -D - 0.035, -D + 0.195, SAND, 0.008)


# --- Art déco -------------------------------------------------------------------------

def _steps(levels, mat, bevel=0.006, corner=0.0):
    """Dau esglaonat: (mig ample, z0, z1); `corner` retalla els cantons."""
    for a, z0, z1 in levels:
        c = a * corner
        pts = [(a, -a + c), (a, a - c), (a - c, a), (-a + c, a), (-a, a - c), (-a, -a + c), (-a + c, -a), (a - c, -a)] if corner else [(a, -a), (a, a), (-a, a), (-a, -a)]
        plan(pts, z0, z1, mat, bevel)


def column_fluted():
    """Columna de marbre negre estriada amb capitell de llautó en cascada, 3,2 m."""
    blk = "MAT_FnMarbleBlack"
    _steps(((0.34, 0, 0.14), (0.30, 0.137, 0.24), (0.265, 0.237, 0.30)), blk, 0.008)
    n, seg = 16, 5
    rings = []
    for z, r in ((0.29, 0.215), (1.2, 0.212), (2.2, 0.200), (2.66, 0.190)):
        ring_ = []
        for i in range(n * seg):
            a = tau * i / (n * seg)
            ring_.append((r * (1 - 0.085 * sin(pi * (i % seg) / seg)) * cos(a), r * (1 - 0.085 * sin(pi * (i % seg) / seg)) * sin(a), z))
        rings.append(ring_)
    o = loft(rings, "Fust", blk)
    L._shade(o, 28.0)
    add(o)
    for z, r in ((0.315, 0.228), (0.36, 0.222), (2.56, 0.203), (2.60, 0.205)):
        ring(r, 0.011, (0, 0, z), BRASS, a=40, b=8)
    turn([(0.19, 2.64), (0.235, 2.66), (0.235, 2.69), (0.20, 2.70), (0.21, 2.84), (0.27, 2.99), (0, 2.99)], blk, segs=32)
    for k in range(16):
        with group((0, 0, 0), (0, 0, tau * k / 16)):
            hh = (0.26, 0.17)[k % 2]
            poly([(0.200, 2.70), (0.228, 2.70), (0.232, 2.70 + hh * 0.6), (0.262 + 0.02 * (1 - k % 2), 2.70 + hh), (0.245, 2.70 + hh + 0.012), (0.205, 2.70 + hh * 0.7)], -0.022, 0.022, BRASS, 0.004)
    _steps(((0.27, 2.985, 3.05), (0.31, 3.047, 3.12), (0.35, 3.117, 3.20)), blk, 0.006)
    for z in (3.083,):
        frame_ = [(0.3125, -0.3125), (0.3125, 0.3125), (-0.3125, 0.3125), (-0.3125, -0.3125)]
        plan(frame_, z - 0.012, z + 0.012, BRASS)


def column_octagon():
    """Pilar octogonal de pedra amb bisells i galons, 3,2 m."""
    c = 0.42
    _steps(((0.36, 0, 0.20), (0.32, 0.197, 0.34), (0.285, 0.337, 0.42)), SAND, 0.012, c)
    _steps(((0.235, 0.41, 2.55),), SAND, 0.0, 0.5858 * 0.99)
    for side in range(4):
        with group((0, 0, 0), (0, 0, side * pi / 2)):
            poly([(-0.055, 0.42), (0.055, 0.42), (0.055, 2.40), (0, 2.50), (-0.055, 2.40)], -0.262, -0.22, SAND, 0.008)
            poly([(-0.018, 0.421), (0.018, 0.421), (0.018, 2.30), (0, 2.34), (-0.018, 2.30)], -0.275, -0.25, "MAT_RvGold", 0.004)
            for k in range(5):
                z = 2.50 + 0.105 * k
                h = 0.10 + 0.012 * k
                poly([(-h, z - 0.04), (0, z + 0.05), (h, z - 0.04), (h, z + 0.02), (0, z + 0.11), (-h, z + 0.02)], -0.262 - 0.018 * k, -0.20, SAND if k % 2 else "MAT_RvGold", 0.005)
    _steps(((0.25, 2.54, 2.72), (0.275, 2.717, 2.86), (0.31, 2.857, 2.99), (0.35, 2.987, 3.10), (0.39, 3.097, 3.20)), SAND, 0.010, c)


def column_palm():
    """Columna de vestíbul: feix de tubs verds i capitell de fulles de palma daurades, 3,4 m."""
    grn, gold = "MAT_RvMarbleGreen", "MAT_RvGold"
    turn([(0.36, 0), (0.36, 0.10), (0.33, 0.12), (0.33, 0.20), (0.28, 0.23), (0.28, 0.30), (0, 0.30)], "MAT_FnMarbleBlack", segs=40, angle=30)
    ring(0.335, 0.010, (0, 0, 0.16), gold, a=40, b=6)
    cyl(0.150, 2.44, (0, 0, 1.50), "MAT_FnMarbleBlack", segs=24)
    for k in range(10):
        a = tau * k / 10
        cyl(0.052, 2.42, (0.165 * cos(a), 0.165 * sin(a), 1.50), grn, segs=12)
        cyl(0.007, 2.42, (0.200 * cos(a + tau / 20), 0.200 * sin(a + tau / 20), 1.50), gold, segs=6)
    for z in (0.34, 0.40, 2.44, 2.50, 2.56):
        ring(0.222, 0.015, (0, 0, z), gold, a=40, b=8)
    for tier, (m, r1, z0, hh, off) in enumerate(((10, 0.40, 2.58, 0.44, 0.0), (10, 0.52, 2.62, 0.64, tau / 20))):
        for k in range(m):
            with group((0, 0, 0), (0, 0, tau * k / m + off)):
                rings = []
                for i in range(9):
                    t = i / 8
                    x = 0.17 + 0.02 * tier + (r1 - 0.19) * t ** 2.4
                    z = z0 + hh * sin(t * pi * 0.56) / sin(pi * 0.56) if t < 1 else z0 + hh * 0.93
                    w = 0.030 + 0.080 * sin(pi * min(1, t * 0.80 + 0.10)) * (1 if t < 0.98 else 0.4)
                    nx, nz = 0.016 * (1 - 0.6 * t), 0.004 + 0.010 * t
                    rings.append([(x + nx * 0.2, -w, z - 0.008), (x - nx, 0, z + nz), (x + nx * 0.2, w, z - 0.008), (x + nx * 1.6, 0, z - nz * 1.4 - 0.004)])
                o = loft(rings, "Palma", gold)
                L._shade(o, 40.0)
                add(o)
    turn([(0.17, 2.55), (0.18, 2.85), (0.24, 3.10), (0.33, 3.24), (0, 3.24)], "MAT_FnMarbleBlack", segs=32)
    turn([(0.42, 0), (0.47, 0.03), (0.47, 0.08), (0.52, 0.10), (0.52, 0.17), (0, 0.17)], "MAT_FnMarbleBlack", (0, 0, 3.23), segs=8, angle=30)


def deco_cornice():
    """Cornisa modular de 2 m; z = 0 a la base, 0,62 m d'alçada; els extrems empalmen."""
    prof([(-0.002, 0), (-0.05, 0), (-0.05, 0.05), (-0.08, 0.05), (-0.08, 0.30), (-0.16, 0.34), (-0.16, 0.38), (-0.22, 0.42), (-0.30, 0.44), (-0.30, 0.50), (-0.35, 0.50), (-0.35, 0.57), (-0.33, 0.585), (-0.002, 0.62)], -1.0, 1.0, SAND)
    for i in range(20):
        x = -0.95 + 0.1 * i
        k = i % 5
        h = (0.10, 0.155, 0.21, 0.155, 0.10)[k]
        slab((0.062, 0.05, h), (x, -0.094, 0.052 + h / 2), SAND, 0.008)
    for i in range(4):
        c = -0.75 + 0.5 * i
        strap(circle(c, 0.262, 0.045, 14, 0, pi) if False else [(c - 0.24, 0.085), (c - 0.24, 0.20), (c - 0.14, 0.20), (c - 0.14, 0.255), (c - 0.045, 0.255), (c - 0.045, 0.290), (c + 0.045, 0.290), (c + 0.045, 0.255), (c + 0.14, 0.255), (c + 0.14, 0.20), (c + 0.24, 0.20), (c + 0.24, 0.085)], 0.020, 0.010, "MAT_RvGold", -0.086)
    for i in range(20):
        slab((0.05, 0.075, 0.045), (-0.95 + 0.1 * i, -0.225, 0.3985), SAND, 0.004)


def deco_pediment():
    """Frontó esglaonat amb sol naixent, 3 m; corona la cornisa. Base a z = 0."""
    out = [(-1.5, 0), (1.5, 0), (1.5, 0.30), (1.28, 0.30), (1.28, 0.52), (1.02, 0.52), (1.02, 0.78), (0.72, 0.78), (0.72, 1.02), (0.36, 1.02), (0.36, 1.18), (-0.36, 1.18), (-0.36, 1.02), (-0.72, 1.02), (-0.72, 0.78), (-1.02, 0.78), (-1.02, 0.52), (-1.28, 0.52), (-1.28, 0.30), (-1.5, 0.30)]
    poly(out, -0.10, 0.14, SAND, 0.010)
    for (a, z) in ((1.39, 0.30), (1.15, 0.52), (0.87, 0.78), (0.54, 1.02)):
        for s in (-1, 1):
            w = {1.39: 0.26, 1.15: 0.30, 0.87: 0.34, 0.54: 0.40}[a]
            slab((w, 0.31, 0.05), (s * (a + 0.005), 0.018, z + 0.022), SAND, 0.010)
    slab((0.80, 0.33, 0.07), (0, 0.018, 1.21), SAND, 0.012)
    slab((3.06, 0.32, 0.07), (0, 0.018, 0.036), SAND, 0.012)
    # Sol: disc, raigs i núvols
    c = 0.10
    for i in range(15):
        a = pi * (i + 0.5) / 15
        r0, half = 0.30, 0.050 if i % 2 == 0 else 0.032
        lim = min(1.22 / max(abs(cos(a)), 1e-3), 0.94 / max(sin(a), 1e-3), 0.88 + 0.32 * abs(cos(a)))
        lim *= 1.0 if i % 2 == 0 else 0.80
        n, d = (-sin(a), cos(a)), (cos(a), sin(a))
        poly([(d[0] * r0 + n[0] * half * 0.4, c + d[1] * r0 + n[1] * half * 0.4), (d[0] * r0 - n[0] * half * 0.4, c + d[1] * r0 - n[1] * half * 0.4),
              (d[0] * lim - n[0] * half, c + d[1] * lim - n[1] * half), (d[0] * (lim + 0.03), c + d[1] * (lim + 0.03)), (d[0] * lim + n[0] * half, c + d[1] * lim + n[1] * half)], -0.135 - 0.0012 * (i % 3), -0.088 + 0.004 * (i % 2), "MAT_RvGold" if i % 2 == 0 else SAND, 0.005)
    poly([(0.27 * cos(pi * i / 20), c - 0.02 + 0.27 * sin(pi * i / 20)) for i in range(21)], -0.170, -0.080, "MAT_RvGold", 0.012)
    strap(circle(0, c - 0.02, 0.305, 21, 0, pi), 0.09, 0.022, SAND, -0.125)
    for s in (-1, 1):
        for k, (x, r) in enumerate(((0.62, 0.15), (0.86, 0.12), (1.07, 0.09))):
            poly([(s * x + r * cos(pi * i / 12), 0.073 + r * sin(pi * i / 12)) for i in range(13)], -0.160 - 0.008 * k, -0.076, SAND, 0.008)
    for x in (-1.39, 1.39):
        turn([(0.10, 0), (0.10, 0.03), (0.05, 0.05), (0.05, 0.08), (0.10, 0.15), (0.085, 0.24), (0.03, 0.32), (0, 0.33)], SAND, (x, 0.018, 0.345), segs=8, angle=30)


def deco_relief():
    """Relleu de façana: font amb dos ibis i cel de raigs, 1,3 x 1,9 m; z = 0 al centre."""
    w, h, g = 1.3, 1.9, "MAT_RvGold"
    slab((w, 0.05, h), (0, -0.027, 0), SAND, 0.008)
    for k, t in enumerate((0.0, 0.055)):
        frame(w + 0.05 - 2 * t, h + 0.05 - 2 * t, 0.045, -0.115 + 0.025 * k, -0.02, SAND, (0, 0), 0, 0.008)
    # Raigs de fons des de la font
    for i in range(13):
        a = pi * (i + 0.5) / 13
        lim = min(0.50 / max(abs(cos(a)), 1e-3), 0.86 / max(sin(a), 1e-3))
        n, d = (-sin(a), cos(a)), (cos(a), sin(a))
        poly([(d[0] * 0.05, -0.05 + d[1] * 0.05), (d[0] * lim - n[0] * 0.030, -0.05 + d[1] * lim - n[1] * 0.030), (d[0] * lim + n[0] * 0.030, -0.05 + d[1] * lim + n[1] * 0.030)], -0.066 - 0.0011 * (i % 2), -0.04, SAND, 0.0)
    # Dolls d'aigua que cauen en volutes
    for s in (-1, 1):
        for k in range(4):
            r = 0.085 + 0.052 * k
            top = 0.10 + 0.145 * k
            pts = [(s * 0.016, -0.325 - 0.004 * k), (s * (0.016 + 0.004 * k), top)]
            pts += [(s * (0.02 + r - r * cos(pi * i / 12)), top + r * 1.1 * sin(pi * i / 12)) for i in range(1, 13)]
            pts += [(s * (0.02 + 2 * r), top - 0.10 - 0.05 * k)]
            pts += [(s * (0.02 + 2 * r) + s * 0.030 * (cos(-tau * i / 10) - 1) * -1 * 0.6, top - 0.10 - 0.05 * k - 0.030 * sin(tau * i / 10)) for i in range(1, 8)]
            strap(pts, 0.034, 0.016, g if k % 2 else SAND, -0.075 - 0.002 * k)
    # Tasses de la font
    for z, hw, hh in ((-0.30, 0.16, 0.07), (-0.50, 0.30, 0.10), (-0.76, 0.46, 0.14)):
        poly([(-hw, z), (hw, z)] + [(hw * cos(pi * i / 14), z - hh * sin(pi * i / 14)) for i in range(1, 14)], -0.135, -0.04, SAND, 0.010)
        slab((hw * 2 + 0.05, 0.11, 0.026), (0, -0.090, z + 0.010), g, 0.006)
    slab((0.09, 0.075, 0.60), (0, -0.075, -0.58), SAND, 0.01)
    # Ibis afrontats
    for s in (-1, 1):
        body = [(0.20, -0.36), (0.24, -0.22), (0.33, -0.15), (0.42, -0.17), (0.50, -0.30), (0.53, -0.44), (0.44, -0.40), (0.37, -0.42), (0.30, -0.40), (0.25, -0.42)]
        poly([(s * (x + 0.02), z + 0.02) for x, z in body], -0.118, -0.045, SAND, 0.012)
        for k in range(4):
            strap([(s * (0.32 + 0.045 * k), -0.19 - 0.012 * k), (s * (0.40 + 0.036 * k), -0.29 - 0.01 * k), (s * (0.44 + 0.032 * k), -0.385 - 0.012 * k)], 0.02, 0.012, g, -0.117)
        neck = [(0.26, -0.30), (0.20, -0.20), (0.22, -0.09), (0.28, -0.02), (0.27, 0.06), (0.21, 0.075), (0.16, 0.03), (0.13, -0.05)]
        pts = catmull([Vector((s * x, 0, z)) for x, z in neck], 4)
        rings = []
        for i, q in enumerate(pts):
            t = i / (len(pts) - 1)
            r = 0.050 * (1 - t) ** 1.3 + 0.017 if t < 0.72 else (0.030 if t < 0.84 else 0.014 * (1 - t) / 0.16 + 0.004)
            d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
            k = Vector((-d.z, 0, d.x))
            rings.append([q + k * r * cos(tau * j / 8) + Vector((0, -0.085 + 0.034 * sin(tau * j / 8) * min(1, r / 0.02), 0)) for j in range(8)])
        o = loft(rings, "Coll", SAND)
        L._shade(o, 60.0)
        add(o)
        for x in (0.36, 0.42):
            strap([(s * x, -0.40), (s * (x + 0.012), -0.56), (s * (x - 0.012), -0.72), (s * (x - 0.05), -0.735)], 0.028, 0.014, g, -0.070)


def brick_arch():
    """Arc de maó exempt: buit d'1,4 x 2,4 m, pilars de 0,46 m i 0,38 m de fondo."""
    d, half, pw, zs = 0.38, 0.70, 0.46, 1.70
    rng, course = Random(9), 0.068
    n = round(zs / course)
    course = zs / n
    for s in (-1, 1):
        cx = s * (half + pw / 2)
        slab((pw - 0.03, d - 0.03, zs), (cx, 0, zs / 2), CONC, 0.0)
        for k in range(n):
            z = course * (k + 0.5)
            if k % 2:
                for e in (-1, 1):
                    slab((pw + rng.uniform(-0.006, 0.006), d / 2 - 0.006, course - 0.011), (cx + rng.uniform(-0.003, 0.003), e * d / 4, z), BRICK, 0.005)
            else:
                for e in (-1, 0, 1):
                    slab((pw / 3 - 0.010, d + rng.uniform(-0.006, 0.006), course - 0.011), (cx + e * pw / 3, rng.uniform(-0.003, 0.003), z), BRICK, 0.005)
        slab((pw + 0.09, d + 0.08, 0.07), (cx, 0, zs + 0.033), SAND, 0.012)
        slab((pw + 0.08, d + 0.07, 0.16), (cx, 0, 0.079), SAND, 0.014)
    z0 = zs + 0.066
    for r0, r1, m in ((half - 0.012, half + 0.218, 27), (half + 0.226, half + 0.288, 0)):
        if m:
            core = circle(0, z0, r1 - 0.012, 28, 0, pi) + list(reversed(circle(0, z0, r0 + 0.012, 28, 0, pi)))
            poly(core, -d / 2 + 0.015, d / 2 - 0.015, CONC)
            for i in range(m):
                a = pi * (i + 0.5) / m
                q = [(r0, -1), (r1, -1), (r1, 1), (r0, 1)]
                key = i == m // 2
                b = pi / m / 2
                pts = []
                for r, e in q:
                    aa = a + e * (b - 0.0045 / r)
                    rr = r + (0.05 if key and r == r1 else -0.03 if key else 0)
                    pts.append((rr * cos(aa), z0 + rr * sin(aa)))
                j = rng.uniform(-0.004, 0.004)
                poly(pts, -d / 2 + j - (0.03 if key else 0), d / 2 + j + (0.03 if key else 0), SAND if key else BRICK, 0.005)
        else:
            m = 17
            for i in range(m):
                a0, a1 = pi * i / m + 0.006, pi * (i + 1) / m - 0.006
                if i == 13:
                    continue
                if i == 8:
                    continue
                poly([(r0 * cos(a0), z0 + r0 * sin(a0)), (r1 * cos(a0), z0 + r1 * sin(a0)), (r1 * cos(a1), z0 + r1 * sin(a1)), (r0 * cos(a1), z0 + r0 * sin(a1))], -d / 2 - 0.03, d / 2 + 0.03, BRICK, 0.005)


# --- Teulada --------------------------------------------------------------------------

def skylight():
    """Claraboia de teulada a dues aigües sobre ampit d'obra, 2,2 x 1,5 m."""
    W, D, z1, rise, paint = 2.2, 1.5, 0.42, 0.55, "MAT_RvPaintForest"
    for y in (-D / 2 + 0.06, D / 2 - 0.06):
        slab((W, 0.12, 0.40), (0, y, 0.20), LIME, 0.01)
    for x in (-W / 2 + 0.06, W / 2 - 0.06):
        slab((0.118, D - 0.20, 0.396), (x, 0, 0.199), LIME, 0.0)
    slab((W - 0.21, D - 0.215, 0.02), (0, 0, 0.012), DARK, 0.0)
    for y in (-D / 2, D / 2):
        slab((W + 0.08, 0.10, 0.05), (0, y, 0.415), "MAT_RvLead", 0.008)
    for x in (-W / 2, W / 2):
        slab((0.10, D - 0.08, 0.046), (x, 0, 0.415), "MAT_RvLead", 0.008)
    n = 6
    for s in (-1, 1):
        for i in range(n + 1):
            x = -W / 2 + W * i / n
            rod((x, s * D / 2, z1 + 0.02), (x, 0, z1 + rise), 0.028, paint, 0.035)
        for t in (0.0, 0.5):
            y, z = s * D / 2 * (1 - t), z1 + 0.02 + (rise - 0.02) * t
            slab((W + 0.028, 0.030, 0.034), (0, y, z), paint, 0.003)
        for i in range(n):
            xa, xb = -W / 2 + W * i / n, -W / 2 + W * (i + 1) / n
            if (i, s) == (1, -1):
                continue
            with group((0, 0, 0), (0, 0, 0)):
                k = 0.012
                a = Vector((0, s * D / 2 * 1.02, z1 + 0.035))
                b = Vector((0, s * 0.01, z1 + rise + 0.010))
                mat = "MAT_RvGlassMilk" if (i + (s > 0)) % 3 == 0 else PANE
                add(loft([[(x, a.y, a.z), (x, b.y, b.z), (x, b.y, b.z + 0.006), (x, a.y, a.z + 0.006)] for x in (xa + k, xb - k)], "Vidre", mat))
    # Vidre partit que ha caigut a mig
    add(loft([[(-0.72, -0.76, z1 + 0.035), (-0.38, -0.76, z1 + 0.035), (-0.50, -0.52, z1 + 0.20), (-0.72, -0.58, z1 + 0.16)], [(-0.72, -0.76, z1 + 0.041), (-0.38, -0.76, z1 + 0.041), (-0.50, -0.52, z1 + 0.206), (-0.72, -0.58, z1 + 0.166)]], "Vidre", PANE))
    for x in (-W / 2, W / 2):
        poly([(-D / 2, z1 + 0.02), (D / 2, z1 + 0.02), (0, z1 + rise - 0.01)], -0.003, 0.003, PANE) if False else prof([(-D / 2 + 0.03, z1 + 0.02), (D / 2 - 0.03, z1 + 0.02), (0, z1 + rise - 0.03)], x - 0.003, x + 0.003, PANE)
        rod((x, 0, z1), (x, 0, z1 + rise), 0.026, paint)
    prof([(-0.07, z1 + rise - 0.015), (0, z1 + rise + 0.035), (0.07, z1 + rise - 0.015), (0.07, z1 + rise - 0.002), (0, z1 + rise + 0.050), (-0.07, z1 + rise - 0.002)], -W / 2 - 0.05, W / 2 + 0.05, "MAT_RvLead")
    for x in (-W / 2 - 0.04, W / 2 + 0.04):
        turn([(0.03, 0), (0.012, 0.03), (0.028, 0.06), (0.02, 0.09), (0, 0.13)], "MAT_RvLead", (x, 0, z1 + rise + 0.04), segs=10)


def roof_tank():
    """Dipòsit d'uralita sobre pilarets de maó, amb tapa descol·locada i tubs."""
    for x in (-0.45, 0.45):
        for y in (-0.28, 0.28):
            for k in range(5):
                slab((0.24, 0.115, 0.055) if k % 2 else (0.115, 0.24, 0.055), (x, y + (0.0605 if k % 2 else 0), 0.030 + 0.062 * k), BRICK, 0.004)
                slab((0.24, 0.115, 0.055) if k % 2 else (0.115, 0.24, 0.055), (x + (0 if k % 2 else 0.1215), y - (0.0605 if k % 2 else 0), 0.030 + 0.062 * k), BRICK, 0.004)
    for y in (-0.28, 0.28):
        slab((1.25, 0.09, 0.09), (0.03, y, 0.355), GREY, 0.006)

    def rr(a, b, r, z, st=5):
        out = []
        for k, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
            for i in range(st + 1):
                t = pi / 2 * (k + i / st)
                out.append((sx * (a - r) + r * cos(t), sy * (b - r) + r * sin(t), z))
        return out
    o = loft([rr(0.56, 0.40, 0.10, 0.402), rr(0.58, 0.42, 0.12, 0.43), rr(0.64, 0.48, 0.12, 1.12), rr(0.68, 0.52, 0.12, 1.125), rr(0.68, 0.52, 0.12, 1.19), rr(0.645, 0.485, 0.11, 1.19), rr(0.62, 0.46, 0.11, 0.98)], "Diposit", CONC)
    L._shade(o, 35.0)
    add(o)
    for z, g_ in ((0.62, 0.598), (0.86, 0.619)):
        o = loft([rr(g_, g_ - 0.16, 0.12, z), rr(g_ + 0.018, g_ - 0.142, 0.12, z + 0.015), rr(g_ + 0.020, g_ - 0.140, 0.12, z + 0.05), rr(g_ + 0.006, g_ - 0.154, 0.12, z + 0.065)], "Nervi", CONC)
        L._shade(o, 35.0)
        add(o)
    o = loft([rr(0.60, 0.44, 0.10, 0.99), rr(0.60, 0.44, 0.10, 0.995)], "Aigua", "MAT_RvWater")
    add(o)
    with group((0.16, 0.05, 1.205), (0.02, 0.035, 0.10)):
        o = loft([rr(0.70, 0.54, 0.12, -0.03), rr(0.71, 0.55, 0.12, 0.0), rr(0.68, 0.52, 0.12, 0.018), rr(0.50, 0.34, 0.10, 0.045), rr(0.20, 0.14, 0.05, 0.055)], "Tapa", CONC)
        L._shade(o, 35.0)
        add(o)
        pipe([(-0.09, 0, 0.05), (-0.09, 0, 0.10), (0.09, 0, 0.10), (0.09, 0, 0.05)], 0.009, RUST, 0.03, 8, 3)
    pipe([(0.60, -0.20, 1.08), (0.82, -0.20, 1.08), (0.82, -0.20, 0.03), (1.15, -0.20, 0.03)], 0.016, "MAT_RvLead", 0.05, 10, 4)
    pipe([(-0.50, -0.05, 0.50), (-0.78, -0.05, 0.50), (-0.78, -0.05, 0.04), (-1.05, -0.05, 0.04)], 0.020, "MAT_RvLead", 0.05, 10, 4)
    turn([(0.028, -0.04), (0.034, -0.03), (0.034, 0.03), (0.028, 0.04)], BRASS, (-0.78, -0.05, 0.27), segs=12)
    pipe([(-0.78, -0.08, 0.27), (-0.78, -0.12, 0.27), (-0.78, -0.12, 0.33)], 0.007, BRASS, 0.015, 8, 2)
    for x, y, z in ((0.82, -0.20, 1.08), (0.82, -0.20, 0.03)):
        ring(0.018, 0.005, (x, y, z - 0.07 if z > 1 else z + 0.07), BRASS, a=14, b=6)


def roof_antennas():
    """Màstils amb antenes de televisió, una de torta, i tirants."""
    for x, y, h in ((-0.35, 0.0, 2.9), (0.55, 0.15, 2.1)):
        cyl(0.018, h, (x, y, h / 2 + 0.02), GALV, segs=10)
        turn([(0.17, 0), (0.17, 0.14), (0.14, 0.17), (0.03, 0.18), (0, 0.18)], CONC, (x, y, 0), segs=16)
        ring(0.022, 0.006, (x, y, h * 0.72), RUST, a=12, b=5)
        wires([[(x, y, h * 0.72), (x + dx, y + dy, 0.02)] for dx, dy in ((-0.62, -0.55), (0.60, -0.50), (0.05, 0.75))], 0.0022, STEEL, 4)
        for dx, dy in ((-0.62, -0.55), (0.60, -0.50), (0.05, 0.75)):
            ring(0.022, 0.004, (x + dx, y + dy, 0.022), RUST, (pi / 2, 0, 0), 12, 5)
            slab((0.07, 0.07, 0.008), (x + dx, y + dy, 0.004), RUST, 0.002)

    def yagi(ln, els, bend=()):
        rod((-ln / 2, 0, 0), (ln / 2, 0, 0), 0.016, "MAT_RvAluminium")
        for i in range(els):
            x, half = -ln / 2 + 0.04 + (ln - 0.08) * i / (els - 1), 0.34 - 0.018 * i
            k = {0: 0.0}.get(i, 0.0)
            if i in bend:
                wires([[(x, -half, 0.012), (x, 0, 0.012), (x + 0.02, half * 0.45, 0.012), (x + 0.10, half * 0.75, -0.13)]], 0.0045, "MAT_RvAluminium", 6)
            else:
                wires([[(x, -half, 0.012), (x, half, 0.012)]], 0.0045, "MAT_RvAluminium", 6)
        x = -ln / 2 + 0.14
        pipe([(x, -0.02, 0.03), (x, -0.27, 0.03), (x, -0.27, 0.085), (x, 0.27, 0.085), (x, 0.27, 0.03), (x, 0.02, 0.03)], 0.005, "MAT_RvAluminium", 0.025, 6, 3)
        slab((0.05, 0.07, 0.04), (x, 0, 0.025), "MAT_FnBakelite", 0.006)
    with group((-0.35, 0, 2.72), (0, 0, 0.35)):
        yagi(1.15, 9, (3, 6))
    with group((-0.35, 0, 2.18), (0, 0, 1.3)):
        yagi(0.75, 5)
    with group((0.55, 0.15, 1.95), (0.10, 0.50, -0.5)):
        yagi(0.95, 7, (1, 2, 5))
    for x, y, h in ((-0.35, 0.0, 2.72), (-0.35, 0, 2.18), (0.55, 0.15, 1.95)):
        slab((0.055, 0.06, 0.06), (x, y, h - 0.002), RUST, 0.006)
    pipe([(-0.36, -0.03, 2.70), (-0.375, -0.03, 1.6), (-0.37, -0.03, 0.4), (-0.42, -0.20, 0.186), (-0.55, -0.42, 0.010), (-0.10, -0.62, 0.008)], 0.005, "MAT_FnRubber", 0.08, 6, 4)


def house_chimney():
    """Xemeneia emblanquinada amb fumera d'arquets i teuladeta, 2,1 m."""
    slab((0.62, 0.62, 1.12), (0, 0, 0.56), LIME, 0.02)
    slab((0.72, 0.72, 0.12), (0, 0, 0.062), CONC, 0.016)
    slab((0.72, 0.72, 0.06), (0, 0, 1.13), LIME, 0.014)
    slab((0.66, 0.66, 0.05), (0, 0, 1.18), TILE, 0.008)
    slab((0.26, 0.26, 0.38), (0, 0, 1.38), "MAT_FnCoal", 0.0)
    for side in range(4):
        with group((0, 0, 1.20), (0, 0, side * pi / 2)):
            pts = [(-0.29, 0.0), (-0.19, 0.0)] + [(-0.10 + 0.09 * cos(pi - pi * i / 8), 0.17 + 0.09 * sin(pi * i / 8)) for i in range(9)] + [(-0.01, 0.0), (0.01, 0.0)]
            pts += [(0.10 + 0.09 * cos(pi - pi * i / 8), 0.17 + 0.09 * sin(pi * i / 8)) for i in range(9)] + [(0.19, 0.0), (0.29, 0.0), (0.29, 0.36), (-0.29, 0.36)]
            k = 0.0015 * (side % 2)
            poly([(x * (1 - k), z) for x, z in pts], -0.29 - k, -0.21, LIME)
    slab((0.70, 0.70, 0.055), (0, 0, 1.58), LIME, 0.014)
    b = [(-0.37, -0.37), (0.37, -0.37), (0.37, 0.37), (-0.37, 0.37)]
    add(loft([[(x, y, 1.605) for x, y in b], [(x * 0.24, y * 0.24, 1.875) for x, y in b]], "Teuladeta", LIME))
    for side in range(4):
        with group((0, 0, 0), (0, 0, side * pi / 2)):
            for x, k in ((-0.29, 0.40), (-0.145, 0.75), (0.0, 1.0), (0.145, 0.75), (0.29, 0.40)):
                ln = 0.36 * k
                rooftile(ln, 0.074, (x, -0.41 + ln / 2 * 0.86, 1.625 + ln / 2 * 0.54), TILE, (0.56, 0, 0), True, 0.86)
        with group((0, 0, 0), (0, 0, side * pi / 2 + pi / 4)):
            rooftile(0.52, 0.062, (0, -0.30, 1.755), TILE, (0.46, 0, 0), True, 0.85)
    turn([(0.10, 0), (0.09, 0.04), (0.05, 0.06), (0.085, 0.12), (0.06, 0.19), (0.02, 0.22), (0, 0.23)], TILE, (0, 0, 1.86), segs=16)


def roof_hut():
    """Badalot: caseta de sortida al terrat amb porta oberta (1,0 x 2,1 m), 2,2 x 2,2 m."""
    W, D, H = 2.2, 2.2, 2.45
    wall(-W / 2, W / 2, 0, H, -D / 2, -D / 2 + 0.16, LIME, ((-0.535, 0.535, -0.01, 2.14),))
    for s in (-1, 1):
        prof([(-D / 2 + 0.158, 0), (D / 2, 0), (D / 2, H - 0.45), (-D / 2 + 0.158, H - 0.002)], s * (W / 2 - 0.08) - 0.079, s * (W / 2 - 0.08) + 0.079, LIME)
    slab((W - 0.31, 0.16, H - 0.46), (0, D / 2 - 0.082, (H - 0.46) / 2), LIME, 0.0)
    slab((W - 0.33, D - 0.34, 0.02), (0, 0, 0.012), CONC, 0.0)
    # Sostre de teula a una aigua amb ràfec
    a = atan2(0.45, D)
    with group((0, 0, H - 0.20), (-a, 0, 0)):
        slab((W + 0.20, D + 0.24, 0.07), (0, 0, 0.030), LIME, 0.01)
        n = 12
        for i in range(n):
            x = -W / 2 - 0.01 + (W + 0.02) * i / (n - 1)
            for k in range(5):
                rooftile(0.56, 0.098, (x, D / 2 + 0.05 - 0.255 - 0.445 * k, 0.082 + 0.004 * (k % 2)), TILE, (0.028, 0, pi), True, 0.86, 5)
    for s in (-1, 1):
        box((0.09, 0.20, 2.12), (s * 0.565, -D / 2 + 0.07, 1.064), "MAT_RvWoodBlue", 0.008)
    box((1.30, 0.20, 0.10), (0, -D / 2 + 0.068, 2.168), "MAT_RvWoodBlue", 0.008)
    slab((1.06, 0.34, 0.05), (0, -D / 2 + 0.02, 0.026), SAND, 0.012)
    with group((-0.515, -D / 2 - 0.02, 0.055), (0, 0, radians(-112))):
        for i in range(6):
            slab((0.166, 0.030, 2.04 - 0.02 * (i % 3)), (0.086 + 0.170 * i, 0, 1.03), "MAT_RvWoodBlue", 0.004)
        for z in (0.25, 1.02, 1.80):
            slab((0.98, 0.028, 0.11), (0.51, 0.027, z), "MAT_RvWoodBlue", 0.005)
        for z in (0.25, 1.80):
            slab((0.55, 0.006, 0.05), (0.27, -0.018, z), IRON, 0.002)
        pipe([(0.93, -0.012, 0.95), (0.93, -0.06, 0.97), (0.93, -0.06, 1.09), (0.93, -0.012, 1.11)], 0.008, IRON, 0.02, 8, 3)
    # Respirall lateral i sòcol
    with group((W / 2, 0.15, 1.55), (0, 0, pi / 2)):
        frame(0.52, 0.40, 0.05, -0.035, 0.03, SAND, (0, 0), 0, 0.006)
        slab((0.44, 0.012, 0.32), (0, -0.002, 0), DARK, 0.0)
        for i in range(5):
            slab((0.43, 0.030, 0.010), (0, -0.012, -0.14 + 0.07 * i), IRON, 0.0, (0.6, 0, 0))
    for s in (-1, 1):
        slab((0.485, 0.012, 0.24), (s * (0.61 + 0.2425), -D / 2 - 0.004, 0.125), CONC, 0.003)
        slab((0.012, D, 0.24), (s * (W / 2 + 0.004), 0, 0.125), CONC, 0.003)


def gutter_gargoyle():
    """Canaló de zinc de 2 m amb gàrgola de drac i baixant; z = 0 a la vora de dalt."""
    n = 10
    ro, ri = 0.080, 0.074
    c = [(-0.10 + ro * cos(pi + pi * i / n), -0.012 + ro * sin(pi + pi * i / n)) for i in range(n + 1)] + [(-0.10 + ri * cos(tau - pi * i / n), -0.012 + ri * sin(tau - pi * i / n)) for i in range(n + 1)]
    prof(c, -1.0, 1.0, "MAT_FnZinc")
    pipe([(-1.0, -0.182, -0.010), (1.0, -0.182, -0.010)], 0.009, "MAT_FnZinc", 0, 8, 1)
    for x in (-0.80, -0.27, 0.27, 0.80):
        with group((x, 0, 0), (0, 0, pi / 2)):
            strap([(-0.003, 0.03), (-0.004, -0.02)] + [(-0.10 - 0.086 * cos(pi - pi * i / 10), -0.012 - 0.086 * sin(pi * i / 10)) for i in range(11)] + [(-0.190, 0.012)], 0.026, 0.005, RUST)
            screw(0, 0, 0) if False else None
    # Gàrgola: coll que surt de la paret, cap de drac amb la boca oberta
    lead, x0 = "MAT_RvLead", 0.0
    spine = [(-0.02, -0.21, 0.095, 0.085), (-0.14, -0.215, 0.085, 0.080), (-0.28, -0.20, 0.070, 0.070), (-0.42, -0.175, 0.062, 0.064), (-0.52, -0.155, 0.078, 0.070), (-0.60, -0.150, 0.082, 0.062), (-0.68, -0.160, 0.062, 0.042), (-0.76, -0.166, 0.048, 0.030), (-0.82, -0.160, 0.040, 0.026), (-0.845, -0.158, 0.020, 0.012)]
    rings = [[(x0 + w * cos(tau * j / 14), y, z + h * sin(tau * j / 14) * (1.0 if sin(tau * j / 14) > 0 else 0.75)) for j in range(14)] for y, z, w, h in spine]
    o = loft(rings, "Drac", lead)
    L._shade(o, 60.0)
    add(o)
    jaw = [(-0.50, -0.205, 0.060, 0.030), (-0.60, -0.232, 0.055, 0.026), (-0.70, -0.262, 0.042, 0.018), (-0.77, -0.275, 0.030, 0.014), (-0.79, -0.272, 0.012, 0.006)]
    o = loft([[(x0 + w * cos(tau * j / 12), y, z + h * sin(tau * j / 12)) for j in range(12)] for y, z, w, h in jaw], "Barra", lead)
    L._shade(o, 60.0)
    add(o)
    for s in (-1, 1):
        pipe([(s * 0.045, -0.53, -0.105), (s * 0.075, -0.47, -0.05), (s * 0.085, -0.40, -0.02), (s * 0.07, -0.33, -0.015)], 0.017, lead, 0.05, 8, 4, 0.004)
        turn([(0, -0.012), (0.014, -0.006), (0.017, 0.0), (0.012, 0.010), (0, 0.013)], BRASS, (s * 0.056, -0.610, -0.108), (0.5, s * 1.0, 0), segs=10)
        strap([(0, 0), (0.001, 0)], 0.001, 0.001, lead) if False else None
        add_ear = [(s * 0.070, -0.50, -0.14), (s * 0.150, -0.40, -0.095), (s * 0.160, -0.36, -0.15), (s * 0.125, -0.38, -0.175), (s * 0.13, -0.40, -0.22), (s * 0.065, -0.46, -0.20)]
        add(loft([add_ear, [(x, y + 0.012, z) for x, y, z in add_ear]], "Orella", lead))
        for k in range(4):
            y = -0.68 - 0.032 * k
            turn([(0.007, 0), (0.005, 0.014), (0, 0.026)], lead, (s * (0.040 - 0.004 * k), y, -0.186), (pi, 0, 0), segs=6)
        # Aleta plegada contra la paret
        wing = [(s * 0.07, -0.05, -0.17), (s * 0.21, -0.035, -0.075), (s * 0.30, -0.03, -0.10), (s * 0.25, -0.03, -0.155), (s * 0.27, -0.03, -0.215), (s * 0.20, -0.035, -0.225), (s * 0.18, -0.035, -0.285), (s * 0.08, -0.05, -0.265)]
        add(loft([wing, [(x, y + 0.022, z) for x, y, z in wing]], "Ala", lead))
    for k in range(7):
        y = -0.10 - 0.062 * k
        z = -0.125 + 0.018 * k - (0.004 if k > 4 else 0)
        prof([(y - 0.026, z - 0.02), (y + 0.018, z + 0.036), (y + 0.022, z - 0.02)], -0.006, 0.006, lead)
    slab((0.30, 0.02, 0.26), (0, -0.011, -0.20), SAND, 0.008)
    # Bústia i baixant a l'extrem dret
    slab((0.20, 0.17, 0.17), (0.93, -0.092, -0.165), "MAT_FnZinc", 0.01)
    prof([(-0.02, -0.25), (-0.165, -0.25), (-0.135, -0.33), (-0.05, -0.33)], 0.87, 0.99, "MAT_FnZinc")
    pipe([(0.93, -0.092, -0.31), (0.93, -0.092, -0.52), (0.93, -0.060, -0.62), (0.93, -0.060, -1.45)], 0.040, "MAT_FnZinc", 0.05, 14, 4)
    for z in (-0.80, -1.30):
        ring(0.041, 0.006, (0.93, -0.060, z), RUST, a=18, b=6)
        slab((0.03, 0.03, 0.03), (0.93, -0.014, z), RUST, 0.003)


def dovecote():
    """Colomar octogonal de fusta sobre peu, amb arquets i teulada de llata, 3,3 m."""
    n, R, z0, z1 = 8, 0.52, 1.75, 2.62
    turn([(0.10, 0.004), (0.095, 0.9), (0.085, 1.72)], "MAT_FnBark", segs=14)
    for k in range(4):
        with group((0, 0, 0), (0, 0, pi / 2 * k)):
            rod((0.07, 0, 1.18), (0.44, 0, 1.70), 0.065, GREY, 0.055)
            rod((0.05, 0, 0.03), (0.50, 0, 0.03), 0.06, GREY, 0.08)
            rod((0.45, 0, 0.05), (0.075, 0, 0.55), 0.055, GREY, 0.05)
    def octo(r, z):
        return [(r * cos(tau * (i + 0.5) / n), r * sin(tau * (i + 0.5) / n), z) for i in range(n)]
    for r, a, b in ((0.66, 1.70, 1.74), (0.62, 2.165, 2.195)):
        o = loft([octo(r, a), octo(r, b)], "Post", GREY)
        L._shade(o, 30.0)
        add(o)
    o = loft([octo(0.40, z0 - 0.012), octo(0.40, z1 - 0.01)], "Nucli", DARK)
    add(o)
    ap = R * cos(pi / n)
    side = 2 * R * sin(pi / n)
    for i in range(n):
        with group((0, 0, 0), (0, 0, tau * i / n)):
            for t, (za, zb) in enumerate(((z0 - 0.012, 2.167), (2.193, z1))):
                hw, zc = 0.058, za + 0.18
                left = [(-side / 2 + 0.002, za), (-hw, za + 0.03), (-hw, zc)] + [(hw * cos(pi - pi * j / 8), zc + hw * 1.2 * sin(pi * j / 8)) for j in range(1, 8)] + [(hw, zc), (hw, za + 0.03), (side / 2 - 0.002, za), (side / 2 - 0.002, zb), (-side / 2 + 0.002, zb)]
                poly(left, -ap, -ap + 0.022, "MAT_RvWoodWhite")
            slab((0.030, 0.030, z1 - z0 + 0.012), (side / 2, -ap - 0.002, (z0 + z1) / 2), "MAT_RvWoodGreen", 0.004)
    # Teulada: faldons de llistons amb ràfec
    zr, zt, Rr = z1 - 0.035, 3.18, 0.78
    for k in range(5):
        t0, t1 = k / 5, (k + 1) / 5
        r0, r1 = Rr * (1 - t0) + 0.03 * t0, Rr * (1 - t1) + 0.03 * t1
        za, zb = zr + (zt - zr) * t0, zr + (zt - zr) * t1
        o = loft([octo(r0 + 0.012, za - 0.004), octo(r0 + 0.012, za + 0.016), octo(r1 + 0.004, zb + 0.012), octo(r1 - 0.012, zb - 0.010)], "Faldo", "MAT_RvWoodGreen")
        L._shade(o, 25.0)
        add(o)
    turn([(0.06, 0), (0.05, 0.02), (0.018, 0.04), (0.012, 0.10), (0.035, 0.14), (0.028, 0.18), (0, 0.22)], "MAT_FnZinc", (0, 0, zt - 0.005), segs=14)
    from res_obra_lib import leaves
    leaves((0.30, -0.42, 1.765), (0.10, 0.08, 0.03), 16, "MAT_RvStraw", 4, 0.07)


T, W_ = "terra", "paret"
ASSETS = {
    "RV_FireEscape": (fire_escape, "Escala d'incendis; mòdul d'una planta que s'apila cada 3 m (replà a z = 3), 3,6 x 1,5 m; el darrere va a la paret", T, ["carrer", "hotel", "fàbrica", "escala"]),
    "RV_StairsWood": (wood_stairs, "Escala de fusta de 13 graons: puja 2,4 m cap al darrere (+Y), 1 m d'ample", T, ["casa", "golfes", "magatzem", "escala"]),
    "RV_StairsSpiral": (spiral_stairs, "Escala de cargol de ferro colat, 2,8 m d'alçada i 1,5 m de diàmetre", T, ["biblioteca", "bar", "mansió", "escala"]),
    "RV_StairsStone": (stone_stairs, "Escala de pedra adossada amb ampit i arc, 8 graons fins a un replà a 1,36 m; puja cap a +X, el darrere va a la paret", T, ["casa", "pati", "ranxo", "escala"]),
    "RV_DecoColumnFluted": (column_fluted, "Columna de marbre negre estriada amb capitell de llautó, 3,2 m", T, ["art déco", "vestíbul", "teatre", "banc"]),
    "RV_DecoColumnOctagon": (column_octagon, "Pilar octogonal de pedra amb galons daurats, 3,2 m", T, ["art déco", "vestíbul", "façana", "cinema"]),
    "RV_DecoColumnPalm": (column_palm, "Columna de tubs verds amb capitell de palmes daurades, 3,4 m", T, ["art déco", "vestíbul", "hotel", "casino"]),
    "RV_DecoCornice": (deco_cornice, "Cornisa déco; mòdul de 2 m que empalma, 0,62 m d'alçada, base a z = 0", W_, ["art déco", "façana", "teulada"]),
    "RV_DecoPediment": (deco_pediment, "Frontó déco esglaonat amb sol naixent, 3 m; va dalt d'un mur, base a z = 0", T, ["art déco", "façana", "teatre", "cinema"]),
    "RV_DecoRelief": (deco_relief, "Relleu déco amb font i dos ibis, 1,35 x 1,95 m; z = 0 al centre", W_, ["art déco", "façana", "vestíbul"]),
    "RV_BrickArch": (brick_arch, "Arc de maó exempt, buit d'1,4 x 2,4 m", T, ["pati", "celler", "carrer", "jardí"]),
    "RV_Skylight": (skylight, "Claraboia de teulada amb un vidre partit, 2,2 x 1,5 m", T, ["teulada", "fàbrica", "taller"]),
    "RV_RoofTank": (roof_tank, "Dipòsit d'uralita sobre pilarets de maó", T, ["teulada", "casa", "terrat"]),
    "RV_RoofAntennas": (roof_antennas, "Antenes de televisió amb tirants, 2,9 m", T, ["teulada", "casa", "terrat"]),
    "RV_HouseChimney": (house_chimney, "Xemeneia emblanquinada amb arquets i teuladeta, 2,1 m", T, ["teulada", "casa", "ranxo"]),
    "RV_RoofHut": (roof_hut, "Badalot de sortida al terrat amb porta oberta (1,0 x 2,1 m)", T, ["teulada", "terrat", "casa"]),
    "RV_GutterGargoyle": (gutter_gargoyle, "Canaló de zinc de 2 m amb gàrgola de drac i baixant; z = 0 a la vora de dalt", W_, ["façana", "teulada", "església", "mansió"]),
    "RV_Dovecote": (dovecote, "Colomar octogonal de fusta sobre peu, 3,4 m", T, ["ranxo", "jardí", "terrat", "camp"]),
}
