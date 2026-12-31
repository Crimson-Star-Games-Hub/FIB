"""Parc infantil i jardí: jocs de ferro dels anys cinquanta, taules, pèrgola i porta."""
import random
from math import cos, pi, radians, sin, tau

import mansion_builder_lib as L
from furn_deco import fan, slab
from furn_lib import P, add, ball, box, cushion, cyl, group, picture, pipe, ring, sheet, turn
from mathutils import Vector
from pilot_car import loft
from res_carrer_lib import (BRASS, CONC, CREAM, FOREST, GALV, GREYWOOD, IRON, RED, RUST, SHADOW, STEEL, STONE, WHITE, bolts, chain, debris,
                            leaf, plate, rod, scroll, shell, tube, tuft)

FAMILY = "carrer"
BLUE, YEL, MINT, SKY = "MAT_FnEnamelBlue", "MAT_RvPaintYellow", "MAT_RvPaintMint", "MAT_RvPaintSky"
GREEN = ("MAT_RvLeafOlive", "MAT_RvLeafGreen", "MAT_FnLeafDry")


def _pads(points, r=0.10):
    """Daus de formigó arran de terra."""
    for x, y in points:
        turn([(0, 0), (r, 0), (r * 0.94, 0.022), (r * 0.6, 0.034), (0, 0.036)], CONC, (x, y, 0), segs=12)


def _swing_seat(x, z, y0, yaw=0.0, roll=0.0, cut_=None, top=2.34):
    """Seient de fusta amb dues cadenes; `cut_` és el costat amb la cadena trencada."""
    if cut_ is None:
        for s in (-1, 1):
            chain((x + s * 0.21, 0, top), (x + s * 0.21 + 0.02 * yaw * s, y0, z + 0.03), 0.004, 0.0150, IRON)
        with group((x, y0, z), (-y0 * 0.25, 0, yaw)):
            box((0.47, 0.19, 0.030), (0, 0, 0), GREYWOOD, 0.007)
            for s in (-1, 1):
                box((0.040, 0.205, 0.006), (s * 0.21, 0, 0.0165), RUST, 0.001)
                ring(0.018, 0.005, (s * 0.21, 0, 0.032), RUST, (0, pi / 2, 0), 12, 5)
        return
    s = cut_
    # Un costat penja i l'altre toca a terra
    hi = Vector((x - s * 0.21, 0, 0.64))
    lo = Vector((x + s * 0.10, 0.02, 0.25))
    chain((x - s * 0.21, 0, top), hi + Vector((0, 0, 0.02)), 0.0, 0.0150, IRON)
    d = lo - hi
    ang = pi / 2 - 0.65
    with group((x - s * 0.21, 0, 0.64), (0, s * ang, 0)):
        box((0.47, 0.19, 0.030), (s * 0.215, 0, -0.012), GREYWOOD, 0.007)
        for q in (0.01, 0.42):
            box((0.040, 0.205, 0.006), (s * q, 0, 0.0045), RUST, 0.001)
    e = Vector((x - s * 0.21 + s * 0.42 * cos(ang), 0, 0.64 - 0.42 * sin(ang)))
    chain(e, (e.x + s * 0.04, 0.02, 0.020), 0.0, 0.0150, IRON)
    chain((e.x + s * 0.04, 0.02, 0.012), (e.x + s * 0.34, 0.16, 0.012), 0.0, 0.0150, IRON)
    chain((x + s * 0.21, 0, top), (x + s * 0.21, 0, top - 0.42), 0.0, 0.0150, IRON)


def swings(broken=False):
    H, W = 2.40, 1.75
    for s in (-1, 1):
        pipe([(s * (W + 0.20), -0.85, 0.02), (s * W, -0.06, H - 0.05)], 0.030, BLUE, 0, 12, 1)
        pipe([(s * (W + 0.20), 0.85, 0.02), (s * W, 0.06, H - 0.05)], 0.030, BLUE, 0, 12, 1)
        rod((s * (W + 0.125), -0.545, 0.90), (s * (W + 0.125), 0.545, 0.90), 0.020, BLUE, 10)
        box((0.17, 0.20, 0.13), (s * W, 0, H - 0.02), BLUE, 0.016)
        for y in (-0.065, 0.065):
            cyl(0.012, 0.19, (s * W, y, H - 0.05), RUST, (0, pi / 2, 0), 6)
    _pads([(s * (W + 0.20), t * 0.85) for s in (-1, 1) for t in (-1, 1)], 0.13)
    rod((-W - 0.05, 0, H), (W + 0.05, 0, H), 0.036, BLUE, 14)
    for x in (-0.80, 0.80):
        for t in (-1, 1):
            ring(0.037, 0.009, (x + t * 0.21, 0, H), RUST, (0, pi / 2, 0), 16, 6)
            ring(0.016, 0.006, (x + t * 0.21, 0, H - 0.055), RUST, (pi / 2, 0, 0), 12, 5)
    _swing_seat(-0.80, 0.50, 0.10 if broken else -0.05, 0.10)
    _swing_seat(0.80, 0.50, 0.12, -0.08, cut_=1 if broken else None)
    tuft(1, 10, (-1.95, -0.80, 0), 0.26, GREEN, 0.10, 0.015)
    tuft(2, 8, (1.98, 0.88, 0), 0.22, GREEN, 0.10, 0.014)


def slide():
    """Tobogan de xapa amb escala de tub i barana corba."""
    path = [(-0.85, 1.86), (-0.55, 1.85), (-0.30, 1.72), (0.30, 1.28), (0.95, 0.80), (1.50, 0.45), (1.90, 0.335), (2.25, 0.32), (2.32, 0.27)]
    from pilot_car import catmull
    q = [(p.x, p.y) for p in catmull([Vector((a, b, 0)) for a, b in path], 3)]
    n = len(q) - 1

    def bed(u, v):
        i = min(n - 1, int(v * n))
        t = v * n - i
        y, z = q[i][0] + (q[i + 1][0] - q[i][0]) * t, q[i][1] + (q[i + 1][1] - q[i][1]) * t
        e = (u - 0.5) * 2
        return Vector((0.25 * max(-1, min(1, e * 1.25)), -y, z + 0.15 * max(0.0, abs(e) - 0.80) / 0.20 + 0.012 * e * e))
    sheet(bed, 10, n, 0.006, STEEL, 40)
    for s in (-1, 1):
        rail = [(s * 0.262, -y, z + 0.165) for y, z in q[4:-1:2]] + [(s * 0.262, -q[-2][0], q[-2][1] + 0.16)]
        tube(rail, 0.017, RED, 2, 8)
        # Barana de dalt, contínua amb l'escala
        pipe([(s * 0.262, 1.62, 0.03), (s * 0.262, 0.98, 1.84), (s * 0.262, 0.92, 2.50), (s * 0.262, 0.50, 2.50), (s * 0.262, 0.32, 1.90)], 0.019, RED, 0.12, 10, 4)
        pipe([(s * 0.262, 0.62, 1.80), (s * 0.30, 0.60, 1.0), (s * 0.42, 0.50, 0.03)], 0.021, RED, 0.12, 10, 3)
        pipe([(s * 0.262, -1.10, 0.68), (s * 0.31, -1.10, 0.03)], 0.019, RED, 0, 10, 1)
    rod((-0.36, 0.55, 0.62), (0.36, 0.55, 0.62), 0.014, RED, 8)
    rod((-0.29, -1.10, 0.40), (0.29, -1.10, 0.40), 0.014, RED, 8)
    rod((-0.262, 0.58, 1.82), (0.262, 0.58, 1.82), 0.017, RED, 8)
    rod((-0.262, -1.10, 0.66), (0.262, -1.10, 0.66), 0.014, RED, 8)
    for i in range(7):
        t = (i + 0.8) / 7.6
        y, z = 1.62 - 0.64 * t, 0.03 + 1.81 * t
        box((0.52, 0.085, 0.022), (0, y, z), GALV, 0.005)
        for k in (-0.024, 0.0, 0.024):
            box((0.44, 0.007, 0.006), (0, y + k, z + 0.0125), GALV, 0.001, segs=1)
    _pads([(s * 0.262, 1.62) for s in (-1, 1)] + [(s * 0.42, 0.50) for s in (-1, 1)] + [(s * 0.31, -1.10) for s in (-1, 1)], 0.10)
    tuft(5, 9, (0.30, 1.70, 0), 0.25, GREEN, 0.08, 0.014)


def seesaw():
    """Balancí de tauló amb nanses, sobre pivot de tub; un extrem a terra."""
    pipe([(-0.24, -0.34, 0.02), (-0.24, -0.06, 0.56), (-0.24, 0.06, 0.56), (-0.24, 0.34, 0.02)], 0.024, YEL, 0.08, 10, 4)
    pipe([(0.24, -0.34, 0.02), (0.24, -0.06, 0.56), (0.24, 0.06, 0.56), (0.24, 0.34, 0.02)], 0.024, YEL, 0.08, 10, 4)
    rod((-0.29, 0, 0.555), (0.29, 0, 0.555), 0.022, RUST, 12)
    _pads([(s * 0.24, t * 0.34) for s in (-1, 1) for t in (-1, 1)], 0.09)
    with group((0, 0, 0.60), (radians(-18.4), 0, 0)):
        box((0.24, 3.40, 0.048), (0, 0, 0.022), "MAT_RvWoodRed", 0.010)
        for s in (-1, 1):
            box((0.05, 0.16, 0.05), (s * 0.075, 0, -0.022), RUST, 0.006)
            with group((0, s * 1.45, 0.045)):
                sheet(lambda u, v: Vector(((u - 0.5) * (0.30 - 0.10 * abs(v - 0.55)), (v - 0.5) * 0.36, 0.014 + 0.030 * (2 * v - 1) ** 2 + 0.012 * (2 * u - 1) ** 2)), 6, 8, 0.014, RED)
                pipe([(-0.09, -s * 0.36, 0.0), (-0.12, -s * 0.36, 0.20), (0.12, -s * 0.36, 0.20), (0.09, -s * 0.36, 0.0)], 0.013, STEEL, 0.06, 9, 4)
                for x in (-1, 1):
                    rod((x * 0.108, -s * 0.36, 0.198), (x * 0.040, -s * 0.36, 0.203), 0.018, "MAT_FnRubber", 10)
            sheet(lambda u, v: Vector(((u - 0.5) * 0.16, s * 1.52 + 0.105 * cos(pi * v), 0.002 - 0.112 * sin(pi * v) ** 0.8)), 2, 12, 0.018, "MAT_FnRubber", 50)


def carousel():
    """Carrusel de plat giratori amb barres i volant central."""
    turn([(0, 0), (0.30, 0), (0.30, 0.03), (0.13, 0.05), (0.10, 0.10), (0, 0.10)], CONC, segs=24)
    R = 1.10
    turn([(0, 0.09), (0.10, 0.09), (0.12, 0.125), (R - 0.06, 0.150), (R, 0.150), (R + 0.012, 0.165), (R + 0.012, 0.195), (R, 0.21), (R - 0.03, 0.212), (0, 0.212)], RED, segs=48)
    n = 8
    for i in range(n):
        a0, a1 = tau * i / n + 0.012, tau * (i + 1) / n - 0.012
        pts = [(0.12 * cos((a0 + a1) / 2), 0.12 * sin((a0 + a1) / 2))] + [((R - 0.045) * cos(a0 + (a1 - a0) * k / 6), (R - 0.045) * sin(a0 + (a1 - a0) * k / 6)) for k in range(7)]
        add(L.prism_xy(pts, 0.205, 0.219 if i % 2 else 0.2205, mat_name=GREYWOOD if i not in (2,) else RUST, bevel=0.003))
    turn([(0, 0.20), (0.075, 0.20), (0.075, 0.235), (0.045, 0.26), (0.040, 0.80), (0.055, 0.82), (0.055, 0.86), (0, 0.87)], YEL, segs=20)
    ring(0.24, 0.016, (0, 0, 0.90), STEEL, a=32, b=8)
    for i in range(3):
        a = tau * i / 3
        rod((0, 0, 0.855), (0.235 * cos(a), 0.235 * sin(a), 0.90), 0.011, STEEL, 8)
    for i in range(4):
        a = tau * i / 4 + pi / 8
        with group((0, 0, 0), (0, 0, a)):
            bent = 0.12 if i == 1 else 0.0
            pipe([(R - 0.10, -0.34, 0.21), (R - 0.12 + bent, -0.34, 0.92 - bent * 0.4), (R - 0.12 + bent, 0.34, 0.92), (R - 0.10, 0.34, 0.21)], 0.018, (BLUE, YEL)[i % 2], 0.10, 10, 4)
            rod((0.045, 0, 0.62), (R - 0.115 + bent * 0.55, 0, 0.62), 0.014, (BLUE, YEL)[i % 2], 8)
            rod((R - 0.112 + bent * 0.55, -0.34, 0.62), (R - 0.112 + bent * 0.55, 0.34, 0.62), 0.014, (BLUE, YEL)[i % 2], 8)
            for y in (-0.34, 0.34):
                turn([(0, 0), (0.036, 0), (0.034, 0.008), (0.020, 0.014), (0, 0.014)], STEEL, (R - 0.10, y, 0.2185), segs=12)


def igloo():
    """Iglú de barres per enfilar-s'hi."""
    R, m, n = 1.50, 12, 5
    ph = [radians(q) for q in (0, 20, 40, 58, 75)]
    cols = (RED, YEL, BLUE, MINT)

    def pt(i, j):
        a = tau * (i + 0.5 * (j % 2)) / m
        f = ph[j]
        return Vector((R * cos(f) * cos(a), R * cos(f) * sin(a), 0.03 + R * 1.02 * sin(f)))
    for j in range(1, n):
        for i in range(m):
            rod(pt(i, j), pt(i + 1, j), 0.015, cols[j % 4], 7)
    for j in range(n - 1):
        for i in range(m):
            if j == 0 and i in (8, 9):
                continue
            k = 0 if j % 2 == 0 else 1
            if (i, j) != (3, 2):
                rod(pt(i, j), pt(i, j + 1), 0.015, cols[(j + 1) % 4], 7)
            if (i, j) != (6, 1):
                rod(pt(i, j) if k else pt(i + 1, j), pt(i + k, j + 1), 0.015, cols[(j + 1) % 4], 7)
    for j in range(1, n):
        for i in range(m):
            ball(0.028, pt(i, j), GALV, segs=8)
    for i in range(m):
        if i not in (9,):
            turn([(0, 0), (0.08, 0), (0.07, 0.022), (0.03, 0.035), (0, 0.036)], CONC, (pt(i, 0).x, pt(i, 0).y, 0), segs=10)
    top = [pt(i, n - 1) for i in range(m)]
    for i in range(0, m // 2, 2):
        rod(top[i], top[i + m // 2], 0.013, cols[0], 7)


def spring_horse():
    """Cavallet de molla: silueta de fusta gruixuda sobre molla d'acer."""
    slab(0.46, 0.46, 0, 0.05, CONC, 0.05, 0.012)
    turn([(0, 0.045), (0.12, 0.045), (0.12, 0.060), (0, 0.062)], RUST, segs=20)
    helix = [(0.085 * cos(a), 0.085 * sin(a), 0.062 + 0.30 * a / (tau * 5)) for a in (tau * 5 * i / 70 for i in range(71))]
    tube(helix, 0.012, IRON, 1, 7)
    turn([(0, 0.355), (0.12, 0.355), (0.12, 0.372), (0, 0.374)], RUST, segs=20)
    box((0.60, 0.13, 0.05), (0, 0, 0.395), RUST, 0.008)
    # Cos: silueta de cavall tallada (davant cap a -X girat després cap a -Y)
    prof = [(-0.30, 0.42), (-0.10, 0.40), (0.12, 0.40), (0.30, 0.42), (0.40, 0.50), (0.42, 0.62), (0.37, 0.70), (0.22, 0.73), (0.05, 0.70), (-0.08, 0.72), (-0.16, 0.82), (-0.19, 0.96),
            (-0.17, 1.06), (-0.20, 1.13), (-0.26, 1.09), (-0.36, 1.02), (-0.50, 0.94), (-0.54, 0.88), (-0.50, 0.83), (-0.42, 0.84), (-0.33, 0.87), (-0.30, 0.78), (-0.36, 0.66), (-0.41, 0.55), (-0.39, 0.47)]
    from pilot_car import catmull
    fine = catmull([Vector((a, b, 0)) for a, b in prof + prof[:1]], 3)[:-1]

    def body(th, mat, y=0.0, inset=1.0, pts=fine, c=(-0.05, 0.62)):
        import bmesh
        from pilot_car import new_object
        bm = bmesh.new()
        rows = []
        for yy, k in ((-th / 2, 0.955), (-th / 2 + 0.018, 1.0), (th / 2 - 0.018, 1.0), (th / 2, 0.955)):
            rows.append([bm.verts.new((c[0] + (p.x - c[0]) * k * inset, y + yy, c[1] + (p.y - c[1]) * k * inset)) for p in pts])
        for a, b in zip(rows, rows[1:]):
            for i in range(len(a)):
                bm.faces.new((a[i], a[(i + 1) % len(a)], b[(i + 1) % len(a)], b[i]))
        for r in (rows[0], rows[-1]):
            f = bm.faces.new(r)
            f.normal_update()
            bmesh.ops.triangulate(bm, faces=[f])
        o = new_object(bm, "Cavall", mat)
        L._shade(o, 35.0)
        return add(o)
    with group((0, 0, 0), (0.05, 0, pi / 2)):
        body(0.15, WHITE)
        # Crinera, cua i sella
        mane = [(-0.11, 0.78), (-0.145, 0.92), (-0.135, 1.05), (-0.17, 1.125), (-0.205, 1.15), (-0.225, 1.07), (-0.215, 0.94), (-0.18, 0.81)]
        body(0.175, RED, pts=catmull([Vector((a, b, 0)) for a, b in mane + mane[:1]], 3)[:-1], c=(-0.17, 0.98))
        for y in (-0.03, 0.0, 0.03):
            tube([(0.36, y * 0.5, 0.66), (0.46, y, 0.68), (0.51, y * 1.6, 0.58), (0.47, y * 1.8, 0.45)], 0.026, RED, 4, 8, 0.008)
        sheet(lambda u, v: Vector((-0.06 + 0.32 * v, (u - 0.5) * 0.25, 0.725 - 0.065 * (2 * u - 1) ** 2 + 0.05 * (2 * v - 1) ** 2 + 0.015 * v)), 8, 8, 0.020, BLUE)
        for s in (-1, 1):
            turn([(0, 0), (0.020, 0), (0.016, 0.005), (0, 0.007)], "MAT_FnBlack", (-0.335, s * 0.0745, 1.00), (-s * pi / 2, 0, 0), 12)
            tube([(-0.49, s * 0.0755, 0.885), (-0.42, s * 0.079, 0.905), (-0.31, s * 0.079, 0.94), (-0.235, s * 0.082, 0.88)], 0.006, BRASS, 3, 5)
        for z, x in ((0.90, -0.235), (0.52, -0.22)):
            rod((x, -0.20, z), (x, 0.20, z), 0.013, STEEL, 9)
            for s in (-1, 1):
                rod((x, s * 0.12, z), (x, s * 0.205, z), 0.018, "MAT_FnRubber", 10)


def sandbox():
    """Sorral de troncs amb seients als cantons, sorra remoguda, galleda i pala."""
    W, H = 2.20, 0.24
    for s in (-1, 1):
        for z in (0.065, 0.175):
            cyl(0.066, W + 0.12 * (z > 0.1), (0, s * W / 2, z), "MAT_FnPine", (0, pi / 2, 0), 12, 0.008)
            cyl(0.0655, W + 0.12 * (z < 0.1), (s * W / 2, 0, z - 0.004 if z > 0.1 else z), "MAT_FnPine", (pi / 2, 0, 0), 12, 0.008)
    for sx in (-1, 1):
        for sy in (-1, 1):
            c = [(0.10 * sx + sx * W / 2, 0.10 * sy + sy * W / 2), (sx * (W / 2 - 0.44), sy * (W / 2 + 0.10)), (sx * (W / 2 + 0.10), sy * (W / 2 - 0.44))]
            if (sx, sy) == (1, 1):
                continue
            add(L.prism_xy(c, 0.240, 0.268, mat_name="MAT_RvWoodGreen", bevel=0.006))

    def sand(u, v):
        x, y = (u - 0.5) * (W - 0.06), (v - 0.5) * (W - 0.06)
        z = 0.13 + 0.10 * (abs(2 * u - 1) ** 3 + abs(2 * v - 1) ** 3) * 0.35
        for cx, cy, r, h in ((0.35, 0.25, 0.42, 0.20), (-0.45, -0.35, 0.36, -0.09), (-0.2, 0.55, 0.30, 0.09)):
            q = ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5
            z += h * max(0.0, 1 - q / r) ** 1.6
        return Vector((x, y, max(0.02, z + 0.008 * sin(x * 31 + 3 * sin(y * 7)) * sin(y * 23))))
    sheet(sand, 26, 26, 0.004, "MAT_RvSand", 80)
    with group((-0.38, -0.30, 0.085), (0.35, 0.5, 0.3)):
        turn([(0, 0), (0.060, 0), (0.063, 0.006), (0.085, 0.145), (0.092, 0.150), (0.090, 0.155), (0.080, 0.150), (0.058, 0.010), (0, 0.010)], "MAT_RvPlasticRed", segs=22)
        tube([(-0.088, 0, 0.140), (-0.075, 0.07, 0.125), (0, 0.115, 0.115), (0.075, 0.07, 0.125), (0.088, 0, 0.140)], 0.004, "MAT_RvPlasticYellow", 4, 6)
    with group((0.36, 0.22, 0.32), (0.45, 0.25, 0.8)):
        tube([(0, 0, 0.0), (0, 0, 0.16)], 0.010, "MAT_RvPlasticBlue", segs=8)
        rod((-0.030, 0, 0.165), (0.030, 0, 0.165), 0.011, "MAT_RvPlasticBlue", 8)
        sheet(lambda u, v: Vector(((u - 0.5) * 0.085 * (0.4 + 0.6 * min(1, v * 2.5)), 0.012 * (2 * u - 1) ** 2, -0.12 + 0.13 * v)), 5, 6, 0.004, "MAT_RvPlasticBlue")
    for i in range(3):
        turn([(0, 0), (0.060 - 0.004 * i, 0), (0.046, 0.075), (0, 0.078)], "MAT_RvSand", (-0.10 + 0.17 * i, -0.72 + 0.05 * i, 0.150), segs=14)
    tuft(7, 9, (1.20, 0.75, 0), 0.24, GREEN, 0.08, 0.014)
    tuft(8, 8, (0.95, 0.90, 0.16), 0.20, GREEN, 0.07, 0.012)


def chess_table():
    """Taula d'escacs de pedra amb quatre tamborets i peces a mitja partida."""
    turn([(0, 0), (0.30, 0), (0.30, 0.05), (0.24, 0.08), (0.16, 0.12), (0.13, 0.30), (0.14, 0.52), (0.24, 0.64), (0.28, 0.66), (0, 0.66)], CONC, segs=8, angle=30)
    slab(0.92, 0.92, 0.655, 0.735, CONC, 0.08, 0.014)
    slab(0.60, 0.60, 0.725, 0.739, "MAT_FnMarble", 0.004, 0.002)
    q = 0.068
    for i in range(8):
        for j in range(8):
            if (i + j) % 2 == 0 and (i, j) != (6, 1):
                box((q - 0.001, q - 0.001, 0.006), ((i - 3.5) * q, (j - 3.5) * q, 0.7382), "MAT_FnMarbleBlack", 0.0)

    def piece(i, j, kind, mat, fallen=False):
        body = {"p": [(0, 0), (0.017, 0), (0.017, 0.006), (0.008, 0.014), (0.006, 0.030), (0.011, 0.033), (0.007, 0.036), (0.011, 0.043), (0.009, 0.051), (0, 0.054)],
                "r": [(0, 0), (0.021, 0), (0.021, 0.007), (0.012, 0.016), (0.011, 0.044), (0.017, 0.050), (0.017, 0.064), (0.011, 0.064), (0.011, 0.058), (0, 0.058)],
                "k": [(0, 0), (0.022, 0), (0.022, 0.008), (0.011, 0.020), (0.008, 0.058), (0.016, 0.062), (0.009, 0.066), (0.016, 0.086), (0.010, 0.092), (0.003, 0.094), (0.003, 0.106), (0, 0.107)]}[kind]
        z = 0.7405
        turn(body, mat, ((i - 3.5) * q, (j - 3.5) * q, z + (0.012 if fallen else 0)), (1.45, 0, 0.7) if fallen else (0, 0, 0), 12)
    for i, j, k, m, f in ((0, 0, "r", "MAT_RvIvory", 0), (4, 0, "k", "MAT_RvIvory", 0), (1, 1, "p", "MAT_RvIvory", 0), (3, 3, "p", "MAT_RvIvory", 0), (5, 2, "p", "MAT_RvIvory", 0), (6, 1, "p", "MAT_RvIvory", 0),
                          (3, 4, "p", "MAT_RvEbony", 0), (5, 6, "k", "MAT_RvEbony", 0), (7, 7, "r", "MAT_RvEbony", 0), (1, 5, "p", "MAT_RvEbony", 0), (6, 6, "p", "MAT_RvEbony", 0), (2, 3, "r", "MAT_RvEbony", 1)):
        piece(i, j, k, m, f)
    for k in range(4):
        a = pi / 2 * k
        x, y = 0.86 * cos(a), 0.86 * sin(a)
        with group((x, y, -0.012 if k == 1 else 0), (0.06 if k == 1 else 0, 0, a)):
            turn([(0, 0), (0.16, 0), (0.16, 0.04), (0.11, 0.09), (0.095, 0.20), (0.11, 0.32), (0.17, 0.375), (0, 0.38)], CONC, segs=8, angle=30)
            turn([(0, 0.372), (0.185, 0.372), (0.198, 0.385), (0.198, 0.425), (0.185, 0.440), (0, 0.443)], CONC, segs=28)
    tuft(11, 7, (0.30, -0.10, 0), 0.16, GREEN, 0.05, 0.012)


def picnic_table():
    """Taula de pícnic de taulons amb un banc trencat i restes de berenar."""
    rng = random.Random(3)
    for i in range(5):
        box((1.84 + rng.uniform(-0.015, 0.015), 0.138, 0.040), (rng.uniform(-0.01, 0.01), -0.292 + 0.146 * i, 0.745 + rng.uniform(-0.002, 0.002)), GREYWOOD, 0.007, (rng.uniform(-0.012, 0.012), 0, 0))
    for s in (-1, 1):
        x = s * 0.68
        box((0.045, 0.70, 0.080), (x, 0, 0.686), GREYWOOD, 0.005)
        box((0.045, 1.52, 0.090), (x, 0, 0.375), GREYWOOD, 0.005)
        for t in (-1, 1):
            add(L.bar3((x - s * 0.043, t * 0.60, 0.0), (x - s * 0.043, t * 0.24, 0.720), 0.040, 0.090, GREYWOOD, 0.005))
            for z, y in ((0.375, t * 0.42), (0.660, t * 0.265)):
                cyl(0.011, 0.012, (x + s * 0.0265, y, z), RUST, (0, pi / 2, 0), 6)
        add(L.bar3((x - s * 0.02, 0, 0.36), (x - s * 0.40, 0, 0.715), 0.075, 0.036, GREYWOOD, 0.004))
    for t in (-1, 1):
        for k in range(2):
            y = t * (0.615 + 0.145 * k)
            if t == 1 and k == 1:
                box((1.02, 0.136, 0.038), (-0.40, y, 0.441), GREYWOOD, 0.007)
                box((0.80, 0.136, 0.038), (0.52, y + 0.30, 0.022), GREYWOOD, 0.007, (0, 0, 0.35))
            else:
                box((1.84, 0.136, 0.038), (rng.uniform(-0.01, 0.01), y, 0.441), GREYWOOD, 0.007)
    turn([(0, 0), (0.075, 0), (0.115, 0.014), (0.118, 0.018), (0.075, 0.006), (0, 0.005)], "MAT_FnEnamel", (-0.45, -0.14, 0.767), segs=24)
    turn([(0, 0), (0.034, 0), (0.036, 0.004), (0.036, 0.085), (0.033, 0.085), (0.032, 0.006), (0, 0.006)], "MAT_FnEnamel", (-0.22, 0.05, 0.767), segs=18)
    ring(0.022, 0.004, (-0.18, 0.05, 0.812), "MAT_FnEnamel", (pi / 2, 0, 0), 14, 5)
    from furn_lib import bottle
    bottle(0.30, 0.10, 0.767, 0.036, 0.27)


def pergola():
    """Pèrgola de pilars de maó i bigues, amb parra mig seca."""
    W, D, H = 3.4, 2.4, 2.45
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * (W / 2 - 0.25), sy * (D / 2 - 0.22)
            slab(0.46, 0.46, 0, 0.16, STONE, 0.02, 0.014, (x, y))
            slab(0.34, 0.34, 0.155, H - 0.28, "MAT_RvBrick", 0.006, 0.004, (x, y))
            slab(0.42, 0.42, H - 0.285, H - 0.20, STONE, 0.02, 0.014, (x, y))
    rng = random.Random(14)
    for s in (-1, 1):
        prof = [(-W / 2 - 0.12, 0.09), (-W / 2 + 0.02, 0.0), (W / 2 - 0.02, 0.0), (W / 2 + 0.12, 0.09), (W / 2 + 0.12, 0.17), (-W / 2 - 0.12, 0.17)]
        plate([(a, H - 0.205 + b) for a, b in prof], 0.11, s * (D / 2 - 0.22), GREYWOOD, 0.007)
    for i in range(9):
        x = -W / 2 + 0.12 + (W - 0.24) * i / 8
        if i == 6:
            # Biga caiguda, recolzada de terra a la carrera
            a, b = Vector((x + 0.10, -D / 2 - 0.10, 0.045)), Vector((x - 0.06, D / 2 - 0.16, H + 0.045))
            add(L.bar3(a, b, 0.062, 0.11, GREYWOOD, 0.006))
            continue
        ya, yb = -D / 2 - 0.16, D / 2 + 0.16
        pts = [(ya, 0.08), (ya + 0.14, 0.0), (yb - 0.14, 0.0), (yb, 0.08), (yb, 0.12), (ya, 0.12)]
        o = plate([(p, q) for p, q in pts], 0.065, 0, GREYWOOD, 0.006)
        o.rotation_euler = (0, rng.uniform(-0.03, 0.03), pi / 2 + rng.uniform(-0.012, 0.012))
        o.location = (x, 0, H - 0.040)
    # Parra: soca que s'enfila per un pilar i sarments per damunt
    px, py = -W / 2 + 0.25, -D / 2 + 0.22
    tube([(px - 0.24, py - 0.20, 0.0), (px - 0.21, py - 0.10, 0.5), (px - 0.23, py + 0.02, 1.1), (px - 0.20, py - 0.12, 1.75), (px - 0.24, py - 0.04, 2.25), (px - 0.02, py + 0.06, H + 0.10)], 0.040, "MAT_FnBark", 5, 9, 0.026)
    mats = ("MAT_RvLeafOlive", "MAT_RvLeafGreen", "MAT_FnLeafDry")
    for k in range(6):
        p = Vector((px, py + 0.04, H + 0.10))
        pts = [p]
        d = Vector((cos(0.10 + 0.27 * k), sin(0.10 + 0.27 * k), 0))
        for s in range(5):
            d = (d + Vector((rng.uniform(-0.25, 0.25), rng.uniform(-0.25, 0.25), 0))).normalized()
            p = p + d * 0.50
            p = Vector((max(-W / 2, min(W / 2, p.x)), max(-D / 2, min(D / 2, p.y)), H + rng.uniform(0.085, 0.13)))
            pts.append(p)
        if k % 2 == 0:
            pts.append(pts[-1] + Vector((0.10, -0.08, -0.55)))
        tube(pts, 0.014, "MAT_FnBark", 3, 6, 0.005)
        from pilot_car import catmull
        for c in catmull(pts, 7)[3:]:
            for _ in range(1 + (rng.random() < 0.55)):
                a = rng.uniform(0, tau)
                leaf(c, (cos(a), sin(a), rng.uniform(-0.3, 0.5)), rng.uniform(0.11, 0.19), 0.12, rng.choice(mats), 0.5, 3)
    for i, (x, y) in enumerate(((px - 0.30, py - 0.15), (1.60, 1.10), (1.55, -1.12))):
        tuft(70 + i, 9, (x, y, 0), 0.24, GREEN, 0.07, 0.014)


def football_goal():
    """Porteria petita de tub amb la xarxa esparracada."""
    W, H, D = 3.0, 2.0, 0.95
    pipe([(-W / 2, 0, 0.012), (-W / 2, 0, H), (W / 2, 0, H), (W / 2, 0, 0.012)], 0.040, WHITE, 0.03, 14, 2)
    for s in (-1, 1):
        pipe([(s * W / 2, 0.0, H - 0.02), (s * W / 2, 0.34, H - 0.04), (s * W / 2, D, 0.03), (s * W / 2, 0.02, 0.03)], 0.016, GALV, 0.10, 8, 3)
    rod((-W / 2 - 0.006, D, 0.03), (W / 2 + 0.006, D, 0.03), 0.016, GALV, 8)
    rng = random.Random(5)
    nx, nz = 20, 13

    def net(i, j):
        u, t = i / nx, j / nz
        x = -W / 2 + W * u
        y = 0.36 + (D - 0.36) * t ** 0.9 if j else 0.34
        z = (H - 0.05) * (1 - t) + 0.035
        sag = sin(pi * u) * sin(pi * min(1, t * 1.05))
        return Vector((x, y + 0.13 * sag, z - 0.05 * sin(pi * u) * (1 - t)))

    def torn(i, j):
        return ((i - 13.5) / 3.2) ** 2 + ((j - 6.5) / 3.0) ** 2 < 1.0
    for i in range(nx + 1):
        for j in range(nz):
            if not (torn(i, j) and torn(i, j + 1)):
                rod(net(i, j), net(i, j + 1), 0.0035, "MAT_RvRope", 3)
    for j in range(1, nz + 1):
        for i in range(nx):
            if not (torn(i, j) and torn(i + 1, j)):
                rod(net(i, j), net(i + 1, j), 0.0035, "MAT_RvRope", 3)
    for i in range(nx + 1):
        x = -W / 2 + W * i / nx
        rod((x, 0.0, H + 0.0), net(i, 0), 0.0035, "MAT_RvRope", 3)
    for i, j in ((11, 5), (12, 4), (14, 4), (15, 5), (16, 6)):
        p = net(i, j)
        tube([p, p + Vector((0.03, -0.03, -0.12)), p + Vector((rng.uniform(-0.05, 0.05), -0.05, -0.30))], 0.0035, "MAT_RvRope", 2, 3)
    for s in (-1, 1):
        turn([(0, 0), (0.09, 0), (0.08, 0.02), (0.041, 0.03), (0.041, 0.028), (0, 0.028)], CONC, (s * W / 2, 0, 0), segs=14)


def basket_hoop():
    """Cistella de carrer: pal amb braç corbat, tauler de fusta i xarxa de cadena."""
    turn([(0, 0), (0.30, 0), (0.29, 0.05), (0.12, 0.09), (0, 0.09)], CONC, (0, 0.95, 0), segs=20)
    pipe([(0, 0.95, 0.05), (0, 0.95, 2.75), (0, 0.10, 3.32)], 0.050, "MAT_FnGrey", 0.45, 14, 7)
    pipe([(0, 0.95, 2.05), (0, 0.10, 3.02)], 0.025, "MAT_FnGrey", 0, 10, 1)
    y = 0.045
    for i in range(6):
        w = (1.795, 1.80)[i % 2]
        z = 2.985 + 0.176 * i - 0.0
        zc = z + 0.0
        cut_ = {5: 0.86, 0: 0.93}.get(i, 1.0)
        box((w * cut_, 0.030, 0.172), (0, y, zc - 0.10 + 0.10), "MAT_RvWoodWhite", 0.005)
    for x in (-0.62, 0.62):
        box((0.075, 0.034, 1.02), (x, y + 0.031, 3.425), GREYWOOD, 0.004)
    for z in (3.02, 3.32):
        box((0.34, 0.030, 0.070), (0, y + 0.030, z), RUST, 0.004)
    for a, b in (((-0.30, 3.60), (0.30, 3.60)), ((-0.30, 3.16), (0.30, 3.16)), ((-0.30, 3.16), (-0.30, 3.60)), ((0.30, 3.16), (0.30, 3.60))):
        dx, dz = abs(a[0] - b[0]) + 0.05, abs(a[1] - b[1]) + (0.05 if a[1] == b[1] else -0.052)
        box((dx if a[1] == b[1] else 0.05, 0.004, dz if a[1] != b[1] else 0.05), ((a[0] + b[0]) / 2, y - 0.0165, (a[1] + b[1]) / 2), RED, 0.0)
    r = 0.225
    c = Vector((0, -0.39, 3.06))
    with group(c, (0.07, 0, 0)):
        ring(r, 0.010, (0, 0, 0), "MAT_RvPaintOrange", a=32, b=8)
        for s in (-1, 1):
            tube([(s * 0.15, 0.165, -0.004), (s * 0.11, 0.30, -0.03), (s * 0.08, 0.425, -0.05)], 0.008, "MAT_RvPaintOrange", 3, 7)
        for i in range(12):
            a = tau * i / 12
            if i in (3, 4, 5):
                chain((r * cos(a), r * sin(a), -0.008), (r * 0.98 * cos(a), r * 0.98 * sin(a), -0.13 - 0.05 * (i % 2)), 0, 0.007, GALV)
                continue
            b = a + (0.26 if i % 2 else -0.26)
            chain((r * cos(a), r * sin(a), -0.008), (0.15 * cos(b), 0.15 * sin(b), -0.36), -0.01, 0.0075, GALV)
    box((0.20, 0.055, 0.13), (0, 0.008, 3.02), "MAT_RvPaintOrange", 0.006)


def park_gate():
    """Porta de parc: dos pilars de pedra, arc de ferro amb rètol i fulles amb volutes."""
    W = 2.8
    for s in (-1, 1):
        x = s * (W / 2 + 0.28)
        slab(0.66, 0.66, 0, 0.22, STONE, 0.02, 0.018, (x, 0))
        for i in range(5):
            slab(0.52 - 0.008 * (i % 2), 0.52 - 0.008 * (i % 2), 0.215 + 0.42 * i, 0.215 + 0.42 * (i + 1) - 0.006, STONE, 0.015, 0.014, (x, 0))
        slab(0.70, 0.70, 2.305, 2.42, STONE, 0.02, 0.025, (x, 0))
        slab(0.50, 0.50, 2.415, 2.50, STONE, 0.02, 0.018, (x, 0))
        turn([(0, 0), (0.13, 0), (0.10, 0.04), (0.07, 0.07), (0.15, 0.14), (0.19, 0.24), (0.17, 0.35), (0.09, 0.43), (0.03, 0.50), (0, 0.55)], STONE, (x, 0, 2.49), segs=24, smooth=2)
    # Arc amb rètol
    def ar(r0, k):
        return [(W / 2 * -cos(pi * i / 24) * 1.02, 0, 2.30 + r0 * sin(pi * i / 24) * k) for i in range(25)]
    tube(ar(0.90, 1.0), 0.026, IRON, 1, 8)
    tube(ar(0.52, 1.0), 0.020, IRON, 1, 8)
    for i in range(3, 22, 2):
        a, b = ar(0.90, 1)[i], ar(0.52, 1)[i]
        if i not in (9, 11, 13, 15):
            rod(a, b, 0.010, IRON, 6)
    box((1.36, 0.035, 0.32), (0, -0.030, 2.94), FOREST, 0.008)
    for s in (0, 1):
        with group((0, -0.030, 2.94), (0, 0, pi * s)):
            picture(1.22, 0.29, (0, -0.0195, 0), "MAT_RvTex_carrer_rotulo_parque")
    fan(0, 3.18, 0.30, 0, BRASS, 9, 0.03)
    # Fulles
    def wing(s):
        w = W / 2 - 0.06
        hc = lambda t: 1.72 + 0.34 * t * t
        for x, h in ((0.0, hc(0)), (w, hc(1))):
            rod((s * x, 0, 0.07), (s * x, 0, h), 0.022, IRON, 8)
        for z in (0.16, 0.72, 0.84):
            box((w, 0.026, 0.036), (s * w / 2, 0, z), IRON, 0.004)
        tube([(s * w * i / 8, 0, hc(i / 8) - 0.10) for i in range(9)], 0.017, IRON, 1, 7)
        for i in range(1, 10):
            t = i / 10
            x = w * t
            rod((s * x, 0, 0.16), (s * x, 0, hc(t) + 0.04), 0.010, IRON, 6)
            turn([(0, 0), (0.017, 0.005), (0.024, 0.035), (0.010, 0.085), (0, 0.13)], BRASS, (s * x, 0, hc(t) + 0.03), segs=8)
            if i % 2:
                ring(0.050, 0.007, (s * (x + w * 0.05), 0, 0.78), BRASS, (pi / 2, 0, 0), 14, 5)
        for i in range(3):
            c = w * (0.2 + 0.3 * i)
            for q in (-1, 1):
                scroll(s * c + q * 0.075, 1.12, 0.070, 0.015, -pi / 2, 1.2 * q, IRON, 0.008, y=-0.012, n=12, segs=5)
        plate([(s * 0.03, 0.18), (s * (w - 0.03), 0.18), (s * (w - 0.03), 0.70), (s * 0.03, 0.70)], 0.006, 0.0, FOREST)
    with group((-W / 2 + 0.03, 0, 0), (0, 0, -0.95)):
        wing(1)
    with group((W / 2 - 0.03, 0, 0), (0, 0, 0.06)):
        with group((0, 0, 0), (0, -0.022, 0)):
            wing(-1)
        ring(0.035, 0.007, (-W / 2 + 0.11, -0.04, 1.0), RUST, (pi / 2, 0, 0), 14, 6)
        chain((-W / 2 + 0.11, -0.045, 0.98), (-W / 2 + 0.16, -0.05, 0.42), 0, 0.012, RUST)
    for s in (-1, 1):
        for z in (0.31, 1.54):
            box((0.12, 0.040, 0.050), (s * (W / 2 + 0.0), 0, z), RUST, 0.004)
    for i, x in enumerate((-2.02, -1.30, 2.0, 1.36)):
        tuft(80 + i, 9, (x, -0.28, 0), 0.26, GREEN, 0.06, 0.014)


ASSETS = {
    "RV_ParkSwings": (swings, "Gronxador doble de tub blau", "terra", ["parc", "escola", "jocs"]),
    "RV_ParkSwingsBroken": (lambda: swings(True), "Gronxador doble amb una cadena trencada", "terra", ["parc", "escola", "jocs", "ruïna"]),
    "RV_ParkSlide": (slide, "Tobogan de xapa amb escala", "terra", ["parc", "escola", "jocs"]),
    "RV_ParkSeesaw": (seesaw, "Balancí de tauló vermell", "terra", ["parc", "escola", "jocs"]),
    "RV_ParkCarousel": (carousel, "Carrusel de plat giratori", "terra", ["parc", "escola", "jocs"]),
    "RV_ParkIgloo": (igloo, "Iglú de barres de colors", "terra", ["parc", "escola", "jocs"]),
    "RV_ParkSpringHorse": (spring_horse, "Cavallet de molla", "terra", ["parc", "escola", "jocs"]),
    "RV_ParkSandbox": (sandbox, "Sorral de troncs amb galleda i pala", "terra", ["parc", "escola", "jocs"]),
    "RV_ParkChessTable": (chess_table, "Taula d'escacs de pedra amb tamborets", "terra", ["parc", "plaça", "jocs"]),
    "RV_ParkPicnicTable": (picnic_table, "Taula de pícnic amb un banc trencat", "terra", ["parc", "bosc", "platja"]),
    "RV_ParkPergola": (pergola, "Pèrgola de maó i bigues amb parra", "terra", ["parc", "jardí", "mansió", "pati"]),
    "RV_ParkFootballGoal": (football_goal, "Porteria de futbol amb la xarxa esparracada", "terra", ["parc", "escola", "esport"]),
    "RV_ParkBasketHoop": (basket_hoop, "Cistella de carrer amb xarxa de cadena", "terra", ["parc", "escola", "esport"]),
    "RV_ParkGate": (park_gate, "Porta de parc amb pilars, arc i fulles de ferro", "terra", ["parc", "jardí", "cementiri"]),
}
