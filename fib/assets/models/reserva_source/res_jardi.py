"""Testos, eines i aigua de jardí. Les plantes surten de `res_plantes_lib.py`."""
from math import cos, pi, sin, tau

from mathutils import Vector

import mansion_builder_lib as L
from furn_lib import add, bar, box, cyl, group, pipe, ring, turn
from pilot_car import catmull, loft
from res_plantes_lib import (BROWN, CLAY, DRY, GREEN, GREYWOOD, MOSS, PINK, PURPLE, RED, ROCK, SOIL, STRAW, UP, WHITE, YELLOW, YOUNG, Geo, V, polar)

FAMILY = "natura"
ZINC, IRON, RUST, PINE, STEEL, LEAF = "MAT_RvGalvanized", "MAT_FnIron", "MAT_FnRust", "MAT_FnPine", "MAT_FnSteel", "MAT_FnLeaf"
ROUND = tuple((0.42 - 0.50 * cos(a), 0.52 * sin(a) * (1 + 0.10 * sin(a * 9))) for a in (0.35 + (tau - 0.7) * i / 8 for i in range(9)))
HEART = ((0.0, 0.05), (-0.10, 0.30), (0.12, 0.48), (0.5, 0.36), (1.0, 0.0), (0.5, -0.36), (0.12, -0.48), (-0.10, -0.30), (0.0, -0.05))


# --- Plantes de test ----------------------------------------------------------

def geranium(g, c, r, h, stems, flower=RED, trail=0.0):
    """Gerani: fulla rodona i pomells; `trail` el fa penjar cap a -Y."""
    c = V(c)
    for i in range(stems):
        a, t = i * 2.39996, (i + 0.5) / stems
        o = polar(a)
        e = c + o * r * t ** 0.5 + UP * h * g.u(0.65, 1.05) * (1 - 0.35 * t)
        if trail:
            e += V(0, -trail * g.u(0.3, 1), -trail * g.u(0.2, 1.1))
        m = c + o * r * 0.55 * t + UP * h * 0.55
        g.tube(YOUNG if i % 3 else BROWN, [c + o * r * 0.25 * t - UP * (0.010 + 0.0018 * i), m, e], [0.006, 0.005, 0.003], 5, smooth=2)
        for j in range(6):
            f = 0.30 + 0.68 * j / 6
            q = (c + o * r * 0.25 * t).lerp(m, f * 2) if f < 0.5 else m.lerp(e, f * 2 - 1)
            b = polar(j * 2.4 + a)
            p = q + b * g.u(0.025, 0.05)
            g.tube(YOUNG, [q, p], [0.0022, 0.0018], 3)
            g.lobed(g.pick(GREEN, LEAF, YOUNG, GREEN, DRY if j < 2 else LEAF), p, b - UP * 0.25, UP + b * 0.3, ROUND, g.u(0.058, 0.085), 0.22, 0.2)
        if i % 3 != 2:
            top = e + UP * 0.06 + o * 0.015 + V(0, -0.03 if trail else 0, 0)
            g.tube(YOUNG, [e - UP * 0.02, top], [0.003, 0.0025], 4)
            for j in range(10):
                d = polar(j * 2.4, 1.35 - 1.6 * j / 10)
                g.flower(flower, top + d * 0.024, d, 0.023, 4, None, 0.30, 0.95)


def _pot(prof, loc=(0, 0, 0), mat=CLAY, segs=32):
    turn(prof, mat, loc, segs=segs, angle=35)


def _classic(r, h, loc=(0, 0, 0), mat=CLAY):
    """Test de motlle: cos cònic, llavi gruixut i interior buit fins a la terra."""
    _pot([(0, 0), (r * 0.64, 0), (r * 0.67, 0.008), (r * 0.90, h * 0.74), (r * 0.93, h * 0.755), (r * 1.0, h * 0.775), (r * 1.02, h * 0.80), (r * 1.03, h * 0.97), (r * 1.0, h), (r * 0.92, h * 0.995),
          (r * 0.89, h * 0.96), (r * 0.86, h * 0.80), (0, h * 0.78)], loc, mat)


def _soil(g, r, z, loc=(0, 0)):
    g.soil(r, z, rise=0.012, loc=loc)


def pot_geranium():
    g = Geo(81)
    _classic(0.165, 0.27)
    _pot([(0, 0.0), (0.150, 0.0), (0.176, 0.024), (0.180, 0.030), (0.172, 0.033), (0.145, 0.0115), (0, 0.0105)], (0, 0, -0.012))
    _soil(g, 0.146, 0.232)
    geranium(g, (0, 0, 0.24), 0.17, 0.25, 15, RED)
    g.done(60)


def pot_group():
    """Tres testos de mides diferents, cadascun amb la seva planta."""
    g = Geo(82)
    _pot([(0, 0), (0.12, 0), (0.135, 0.01), (0.205, 0.13), (0.215, 0.24), (0.185, 0.345), (0.175, 0.37), (0.198, 0.392), (0.205, 0.41), (0.195, 0.42), (0.172, 0.41), (0.160, 0.37), (0, 0.365)], (0, 0.08, 0))
    for z, r in ((0.150, 0.2145), (0.225, 0.2195)):
        ring(r, 0.006, (0, 0.08, z), CLAY, a=32, b=6)
    _soil(g, 0.158, 0.372, (0, 0.08))
    _classic(0.115, 0.185, (-0.27, -0.10, 0))
    _soil(g, 0.101, 0.158, (-0.27, -0.10))
    _classic(0.090, 0.14, (0.235, -0.16, 0), "MAT_FnGlaze")
    _soil(g, 0.079, 0.119, (0.235, -0.16))
    for i in range(26):  # aspidistra
        a = i * 2.39996
        t = i / 26
        l = g.u(0.34, 0.52)
        o = polar(a)
        b = V(0, 0.08, 0.38) + o * 0.07 * t
        g.blade(g.pick(GREEN, LEAF, YOUNG), [b, b + o * l * 0.12 + UP * l * 0.45, b + o * l * (0.25 + 0.2 * t) + UP * l * 0.85, b + o * l * (0.55 + 0.25 * t) + UP * l * 0.95, b + o * l * (0.85 + 0.3 * t) + UP * l * 0.72],
                [0.012, 0.045, 0.075, 0.055], UP + o * 0.4, 0.05, 0.22)
    geranium(g, (-0.27, -0.10, 0.165), 0.12, 0.17, 9, PINK)
    for i in range(24):  # cintes
        a = i * 2.4
        o = polar(a)
        l = g.u(0.15, 0.26)
        b = V(0.235, -0.16, 0.124)
        g.blade(g.pick(YOUNG, GREEN, STRAW), [b, b + o * l * 0.35 + UP * l * 0.55, b + o * l * 0.8 + UP * l * 0.45, b + o * l * 1.1 - UP * l * 0.05], [0.010, 0.014, 0.009], UP, 0.08, 0.2)
    g.done(60)


def pot_broken():
    """Test trencat: mitja paret caiguda, terra escampada i la planta seca."""
    g = Geo(83)
    n, r, h = 28, 0.19, 0.31
    edge = [0.42 + 0.40 * abs(sin(i * 0.9 + 0.5)) * (1 if i % 3 else 0.7) if 14 < i < 26 else 1.0 for i in range(n + 1)]
    edge[14], edge[26], edge[n] = 0.80, 0.86, edge[0]

    def wall(k, i):
        a = tau * i / n
        z = h * edge[i % n] * k
        q = r * (0.64 + 0.30 * min(z / h / 0.78, 1)) * (1.10 if z / h > 0.80 else 1.0)
        return a, z, q
    vs, fs = [], []
    ks = (0.0, 0.25, 0.5, 0.75, 0.88, 1.0)
    for side in (0.0, 0.016):
        for k in ks:
            for i in range(n):
                a, z, q = wall(k, i)
                vs.append(polar(a, 0, q - side) + UP * z)
    m = len(ks)
    for s in range(2):
        for k in range(m - 1):
            for i in range(n):
                a, b = (s * m + k) * n + i, (s * m + k) * n + (i + 1) % n
                fs.append((a, b, b + n, a + n))
    fs += [((m - 1) * n + i, (m - 1) * n + (i + 1) % n, (2 * m - 1) * n + (i + 1) % n, (2 * m - 1) * n + i) for i in range(n)]
    fs += [(i, (i + 1) % n, m * n + (i + 1) % n, m * n + i) for i in range(n)]
    g.put(CLAY, vs, fs)
    g.blob(CLAY, (0, 0, 0.011), (r * 0.645, r * 0.645, 0.010), 24, 4)
    # Terra: es queda alta al fons i s'escola per l'esvoranc.
    g.blob(SOIL, (0.005, 0.020, 0.105), (0.108, 0.098, 0.100), 18, 10, g.lumpy(2.0, 0.08))
    for i in range(9):
        a = g.u(3.9, 5.6)
        g.blob(SOIL, polar(a, 0, g.u(0.10, 0.30)) + UP * 0.012, (g.u(0.05, 0.10), g.u(0.04, 0.08), g.u(0.018, 0.045)), 10, 5, g.lumpy(2.5, 0.5, i))
    for i, (a, d, s, tilt) in enumerate(((4.3, 0.33, 0.085, 0.15), (5.1, 0.30, 0.065, -0.2), (4.7, 0.43, 0.05, 0.1), (3.9, 0.29, 0.045, 0.2), (5.6, 0.36, 0.04, -0.1))):  # testos
        c = polar(a, 0, d) + UP * (0.004 + 0.10 * s)
        k = 4
        rows = []
        for u in range(k + 1):
            f = u / k * 2 - 1
            w = s * (0.75 - 0.35 * abs(f) + 0.12 * sin(i * 3 + u * 2))
            x = f * s
            z = -x * x * 2.2 + 0.014
            rows.append([(c.x + x, c.y - w, c.z + z), (c.x + x, c.y + w * 0.8, c.z + z + tilt * w * 0.3), (c.x + x, c.y + w * 0.8, c.z + z + 0.013), (c.x + x, c.y - w, c.z + z + 0.013)])
        add(loft(rows, "Tros", CLAY))
    for i in range(9):
        a = i * 2.4
        b = V(0.02, 0.05, 0.19)
        e = b + polar(a, 0, g.u(0.08, 0.2)) + UP * g.u(0.05, 0.24)
        g.tube(BROWN, [b - UP * 0.03, b.lerp(e, 0.5) + UP * 0.03, e], [0.005, 0.004, 0.002], 5, smooth=2)
        for j in range(3):
            g.leaf8(DRY, b.lerp(e, 0.5 + 0.22 * j), polar(j * 2 + a) - UP * 0.8, UP, 0.055, 0.035, 0.4, 0.4)
    g.done(40)


def window_box():
    """Jardinera de fusta penjada sota l'ampit, amb geranis que cauen."""
    g = Geo(84)
    w, d, h = 0.92, 0.20, 0.19
    with group((0, -0.125, 0)):
        for y in (-d / 2 + 0.010, d / 2 - 0.010):
            for k in range(2):
                box((w - 0.004 * k, 0.018, h / 2 - 0.004), (0, y, h * (0.25 + 0.5 * k)), GREYWOOD, 0.004)
        for x in (-w / 2 + 0.010, w / 2 - 0.010):
            box((0.018, d - 0.040, h - 0.012), (x, 0, h / 2), GREYWOOD, 0.004)
        box((w - 0.03, d - 0.03, 0.016), (0, 0, 0.012), GREYWOOD, 0.002)
        for x in (-w / 2 + 0.05, w / 2 - 0.05):
            box((0.045, 0.012, h + 0.016), (x, -d / 2 - 0.0035, h / 2), GREYWOOD, 0.004)
        L_soil = 0.155
        g.blob(SOIL, (0, -0.125, L_soil), (w / 2 - 0.022, d / 2 - 0.022, 0.018), 24, 5)
    for x in (-0.30, 0.30):  # escaires de ferro clavats a la paret
        box((0.028, 0.006, 0.30), (x, -0.004, -0.055), IRON, 0.002)
        box((0.028, 0.232, 0.006), (x, -0.118, -0.0045), IRON, 0.002)
        pipe([(x, -0.007, -0.17), (x, -0.07, -0.13), (x, -0.16, -0.06), (x, -0.205, -0.006)], 0.007, IRON, 0.05, 8)
        for z in (-0.18, 0.06):
            cyl(0.007, 0.004, (x, -0.0085, z), STEEL, (pi / 2, 0, 0), 8)
    for i, (x, m) in enumerate(((-0.33, RED), (-0.11, PINK), (0.12, RED), (0.34, WHITE))):
        geranium(g, (x, -0.13, 0.165), 0.12, 0.17, 9, m, 0.0 if i % 2 else 0.10)
    g.done(60, False)


# --- Aigua i eines ------------------------------------------------------------

def _tub_shell(r0, r1, h, t, mat, oval=1.0, ribs_=(), segs=40):
    """Recipient de xapa amb vora enrotllada; `oval` l'allarga en X."""
    rings = []
    prof = [(r0 - 0.004, 0.012), (r0, 0.0), (r0 + 0.003, 0.008)]
    for i in range(1, 9):
        z = h * i / 8
        prof.append((r0 + (r1 - r0) * i / 8, z))
    prof += [(r1 - t, h)] + [(r0 + (r1 - r0) * i / 4 - t, max(0.016, h * i / 4)) for i in (3, 2, 1, 0)] + [(r0 * 0.5, 0.015)]
    for a, z in prof:
        rings.append([(cos(tau * j / segs) * a * oval, sin(tau * j / segs) * a, z) for j in range(segs)])
    obj = loft(rings, "Cossi", mat)
    L._shade(obj, 40)
    add(obj)
    for r, z, k in [(r1, h, 0.007)] + [(r0 + (r1 - r0) * z / h, z, 0.0045) for z in ribs_]:
        pipe([(cos(tau * j / segs) * r * oval, sin(tau * j / segs) * r, z) for j in range(segs + 1)], k, mat, 0, 6, 1)


def washtub():
    """Cossi de zinc ovalat amb aigua, fulles i una nansa caiguda."""
    g = Geo(85)
    _tub_shell(0.245, 0.31, 0.30, 0.004, ZINC, 1.35, (0.07, 0.235))
    g.blob("MAT_RvWater", (0, 0, 0.197), (0.284 * 1.35 - 0.012, 0.276, 0.006), 36, 4)
    for s, drop in ((-1, 0.0), (1, 1.0)):
        x = s * 0.418
        for y in (-0.055, 0.055):
            box((0.010, 0.030, 0.045), (x - s * 0.012, y, 0.262), ZINC, 0.003)
            cyl(0.004, 0.006, (x - s * 0.005, y, 0.262), STEEL, (0, pi / 2, 0), 8)
        out = 0.055 if not drop else 0.022
        z = 0.272 + (0.055 if not drop else -0.075)
        pipe([(x - s * 0.004, -0.055, 0.262), (x + s * out * 0.6, -0.052, 0.262 + (z - 0.262) * 0.6), (x + s * out, -0.03, z), (x + s * out, 0.03, z), (x + s * out * 0.6, 0.052, 0.262 + (z - 0.262) * 0.6), (x - s * 0.004, 0.055, 0.262)], 0.0055, STEEL, 0.02, 8)
    for i in range(11):
        r = g.rng.random() ** 0.5 * 0.22
        a = g.u(0, tau)
        g.leaf8(g.pick(DRY, DRY, YOUNG, "MAT_RvLeafRed"), V(cos(a) * r * 1.35, sin(a) * r, 0.206), polar(g.u(0, tau)), UP, 0.055, 0.030, 0.12, 0.0)
    g.done()


def watering_can():
    g = Geo(86)
    turn([(0, 0.006), (0.092, 0.006), (0.098, 0.0), (0.101, 0.010), (0.100, 0.10), (0.099, 0.205), (0.103, 0.212), (0.100, 0.220), (0.084, 0.232), (0.079, 0.232), (0.079, 0.222), (0, 0.200)], ZINC, segs=32)
    for z in (0.055, 0.165):
        ring(0.1005, 0.0035, (0, 0, z), ZINC, a=32, b=6)
    # Mitja tapa davantera, embocada a la vora.
    with group((0, 0, 0.2285)):
        obj = loft([[(cos(a) * 0.092, -sin(a) * 0.092, k) for a in (pi * i / 14 for i in range(15))] for k in (0.0, 0.006)], "Tapa", ZINC)
        L._shade(obj, 40)
        add(obj)
    spout = [V(0, -0.085, 0.045), V(0, -0.16, 0.085), V(0, -0.27, 0.185), V(0, -0.365, 0.275)]
    g.tube(ZINC, spout, [0.027, 0.021, 0.015, 0.0125], 14, smooth=4, tip=False)
    d = (spout[-1] - spout[-2]).normalized()
    with group(spout[-1] + d * 0.002, UP.rotation_difference(d).to_euler()):
        turn([(0.0125, -0.02), (0.0145, 0.0), (0.040, 0.034), (0.043, 0.037), (0.041, 0.041), (0.030, 0.046), (0, 0.049)], "MAT_FnBrass", segs=24)
        for k, n in ((0.012, 6), (0.024, 11), (0.033, 15)):
            for i in range(n):
                cyl(0.0018, 0.002, (cos(tau * i / n) * k, sin(tau * i / n) * k, 0.0485 - k * k * 5.5), "MAT_FnShadow", segs=5)
    pipe([(0, -0.12, 0.225), (0, -0.215, 0.143)], 0.0045, ZINC, 0, 8)
    pipe([(0, -0.075, 0.236), (0, -0.12, 0.225)], 0.0045, ZINC, 0, 8)
    pipe([(0, -0.050, 0.231), (0, -0.045, 0.30), (0, 0.03, 0.345), (0, 0.125, 0.32), (0, 0.175, 0.215), (0, 0.155, 0.105), (0, 0.096, 0.062)], 0.0075, ZINC, 0.06, 10)
    ring(0.0105, 0.0025, (0, 0.055, 0.337), BROWN, (1.25, 0, 0), 14, 6)
    g.done()


def wheelbarrow():
    """Carretó de paleta reciclat al jardí: ple de terra i amb la pala clavada."""
    g = Geo(87)
    red = "MAT_RvPaintForest"

    def tray(k, z, y0, y1, w0, w1):
        pts = []
        for x, y in ((-1, 0), (1, 0), (1, 1), (-1, 1)):
            pts.append((x * (w0 if y == 0 else w1) / 2 * k, (y0 if y == 0 else y1), z))
        out = []
        n = len(pts)
        for i in range(n):  # cantonades rodones
            p, a, b = V(pts[i]), V(pts[i - 1]), V(pts[(i + 1) % n])
            for t in (0.0, 0.35, 0.7, 1.0):
                q0, q1 = p + (a - p).normalized() * 0.07, p + (b - p).normalized() * 0.07
                out.append(q0 * (1 - t) ** 2 + p * 2 * t * (1 - t) + q1 * t * t)
        return out
    rows = [tray(1, 0.30, -0.18, 0.28, 0.32, 0.36), tray(1, 0.32, -0.21, 0.30, 0.38, 0.41), tray(1, 0.46, -0.36, 0.365, 0.52, 0.55), tray(1, 0.575, -0.47, 0.41, 0.62, 0.64),
            tray(1, 0.575, -0.462, 0.402, 0.606, 0.626), tray(1, 0.46, -0.350, 0.355, 0.50, 0.53), tray(1, 0.33, -0.20, 0.29, 0.36, 0.39)]
    obj = loft(rows, "Caixa", red)
    L._shade(obj, 45)
    add(obj)
    rim = tray(1, 0.578, -0.473, 0.413, 0.626, 0.646)
    pipe(rim + [rim[0]], 0.0085, red, 0, 7, 1)
    for s in (-1, 1):  # xassís d'un sol tub, del braç a la roda
        pipe([(s * 0.265, 0.95, 0.60), (s * 0.265, 0.72, 0.575), (s * 0.225, 0.36, 0.335), (s * 0.165, 0.18, 0.286), (s * 0.150, -0.20, 0.283), (s * 0.052, -0.60, 0.200), (s * 0.052, -0.66, 0.192)], 0.0155, IRON, 0.09, 10)
        cyl(0.0205, 0.125, (s * 0.265, 0.905, 0.594), "MAT_FnRubber", (pi / 2 - 0.12, 0, 0), 14, 0.004)
        pipe([(s * 0.205, 0.30, 0.300), (s * 0.235, 0.42, 0.02), (s * 0.235, 0.47, 0.013), (s * 0.235, 0.52, 0.013)], 0.013, IRON, 0.04, 8)
        bar((s * 0.228, 0.385, 0.12), (s * 0.150, -0.02, 0.278), 0.022, 0.005, IRON)
        pipe([(s * 0.147, -0.22, 0.285), (s * 0.15, -0.37, 0.42), (s * 0.155, -0.425, 0.52)], 0.009, IRON, 0.04, 8)
    pipe([(-0.232, 0.40, 0.11), (0.232, 0.40, 0.11)], 0.010, IRON, 0, 8)
    with group((0, -0.625, 0.192), (0, pi / 2, 0)):
        tyre = Geo()
        tyre.hoop("MAT_FnRubber", [(0.120, -0.030), (0.145, -0.036), (0.175, -0.030), (0.190, -0.012), (0.192, 0), (0.190, 0.012), (0.175, 0.030), (0.145, 0.036), (0.120, 0.030)], 32)
        tyre.done(60, False)
        turn([(0, -0.012), (0.10, -0.018), (0.124, -0.030), (0.127, -0.020), (0.127, 0.020), (0.124, 0.030), (0.10, 0.018), (0, 0.012)], RUST, segs=28)
        cyl(0.024, 0.09, (0, 0, 0), IRON, segs=14)
        cyl(0.008, 0.135, (0, 0, 0), STEEL, segs=10)
    # Terra amuntegada, mai a ran de la vora.
    g.blob(SOIL, (0, -0.02, 0.515), (0.283, 0.385, 0.155), 28, 12, lambda q: (1 + 0.10 * sin(q.x * 5 + q.y * 4) + 0.06 * sin(q.y * 11)) if q.z > 0 else 0.80)
    for i in range(20):
        a = g.u(0, tau)
        g.blob(SOIL if i % 3 else ROCK, V(cos(a) * 0.19 * g.rng.random(), sin(a) * 0.27 * g.rng.random(), 0.655), (g.u(0.012, 0.028),) * 3, 6, 4, g.lumpy(2, 0.6, i))
    for i in range(24):
        a = g.u(0, tau)
        g.grass(g.pick(GREEN, YOUNG), V(cos(a) * 0.16, 0.05 + sin(a) * 0.20, 0.62), a, g.u(0.08, 0.17), 0.007)
    with group((0.05, -0.10, 0.525), (-0.38, 0.16, 0.5)):
        _spade(1.0, -0.17)
    g.done(60)


def _handle_d(z, mat=BROWN):
    """Mànec amb agafador en D."""
    pipe([(0, 0, z - 0.10), (-0.052, 0, z - 0.035), (-0.054, 0, z + 0.015)], 0.0085, mat, 0.03, 8)
    pipe([(0, 0, z - 0.10), (0.052, 0, z - 0.035), (0.054, 0, z + 0.015)], 0.0085, mat, 0.03, 8)
    cyl(0.0125, 0.128, (0, 0, z + 0.010), mat, (0, pi / 2, 0), 12, 0.003)


def _spade(l, z0=0.0, point=True):
    """Pala: fulla còncava amb punta, coll soldat i mànec en D."""
    from furn_lib import sheet

    def fn(u, v):
        x = u * 2 - 1
        w = 0.105 * (1 if v > 0.45 or not point else (0.30 + 0.70 * sin(pi / 2 * v / 0.45)))
        return V(x * w, -0.020 * (1 - x * x) - 0.03 * (1 - v) ** 2 + 0.02, z0 + 0.29 * v + 0.012 * x * x * (0 if v < 0.99 else 1))
    sheet(fn, 8, 9, 0.0035, STEEL)
    for s in (-1, 1):
        pipe([(s * 0.025, 0.008, z0 + 0.292), (s * 0.104, 0.017, z0 + 0.300)], 0.006, STEEL, 0, 7)
    turn([(0.012, 0), (0.021, 0.02), (0.0215, 0.17), (0.0195, 0.175), (0.016, 0.175)], STEEL, (0, 0.006, z0 + 0.19), segs=14)
    pipe([(0, 0.006, z0 + 0.22), (0, 0.008, z0 + 0.6 * l), (0, 0.0, z0 + l - 0.09)], 0.0165, PINE, 0.1, 10)
    _handle_d(z0 + l, PINE)


def garden_tools():
    """Aixada, rasclet, forca i pala recolzades a la paret, sobre un travesser."""
    lean = -0.16
    with group((-0.46, -0.215, 0), (lean, 0.03, 0)):
        _spade(1.06, 0.012)
    with group((-0.15, -0.245, 0), (lean, -0.03, 0)):  # forca
        for i in range(4):
            x = -0.081 + 0.054 * i
            pipe([(x, -0.030, 0.012), (x, 0.004, 0.13), (x, 0.010, 0.25), (x * 0.55, 0.008, 0.305), (0, 0.006, 0.325)], 0.0062, IRON, 0.05, 7)
        turn([(0.010, 0), (0.018, 0.02), (0.0195, 0.16), (0.0165, 0.165)], IRON, (0, 0.006, 0.30), segs=12)
        pipe([(0, 0.006, 0.38), (0, 0.006, 1.02)], 0.0165, GREYWOOD, 0, 10)
        _handle_d(1.11, GREYWOOD)
    with group((0.18, -0.245, 0), (lean, 0.04, 0)):  # rasclet, cap amunt
        pipe([(0, 0, 0.004), (0.006, 0, 0.75), (0, 0, 1.47)], 0.0145, PINE, 0.2, 10)
        turn([(0.0155, 0), (0.0185, 0.004), (0.0185, 0.10), (0.010, 0.13)], IRON, (0, 0, 1.40), segs=12)
        box((0.36, 0.014, 0.024), (0, 0, 1.525), IRON, 0.004)
        pipe([(-0.13, 0, 1.522), (-0.05, 0, 1.475), (0, 0, 1.462), (0.05, 0, 1.475), (0.13, 0, 1.522)], 0.005, IRON, 0.05, 7)
        for i in range(13):
            x = -0.168 + 0.028 * i
            pipe([(x, -0.004, 1.527), (x, -0.045, 1.528), (x + (0.006 if i == 4 else 0), -0.078, 1.518)], 0.0042, IRON, 0.02, 6, 3, 0.002)
    with group((0.50, -0.235, 0), (lean, -0.02, 0)):  # aixada, cap amunt
        pipe([(0, 0, 0.004), (-0.008, 0, 0.7), (0, 0, 1.36)], 0.0165, GREYWOOD, 0.2, 10)
        turn([(0.017, 0), (0.027, 0.0), (0.028, 0.055), (0.017, 0.055)], IRON, (0, 0, 1.29), segs=14)
        rows = []
        for y, z, w, t in ((-0.022, 1.325, 0.022, 0.010), (-0.07, 1.330, 0.045, 0.008), (-0.12, 1.310, 0.075, 0.006), (-0.24, 1.225, 0.090, 0.003)):
            rows.append([(-w, y, z - t), (w, y, z - t), (w, y, z + t), (-w, y, z + t)])
        obj = loft(rows, "Aixada", IRON)
        L._shade(obj, 40)
        add(obj)
    # Travesser amb claus de fusta, on descansen els mànecs.
    box((1.26, 0.024, 0.085), (0.02, -0.0125, 1.04), GREYWOOD, 0.005)
    for x in (-0.56, -0.32, -0.05, 0.28, 0.40, 0.60):
        pipe([(x, -0.016, 1.04), (x, -0.085, 1.055)], 0.0105, PINE, 0, 8)


def hose_reel():
    """Mànega enrotllada en un suport de paret, amb la llança penjant."""
    g = Geo(88)
    green = "MAT_RvPlasticGreen"
    box((0.17, 0.010, 0.24), (0, -0.0055, 0.02), RUST, 0.004)
    for x, z in ((-0.065, 0.115), (0.065, 0.115), (-0.065, -0.075), (0.065, -0.075)):
        cyl(0.007, 0.006, (x, -0.0125, z), STEEL, (pi / 2, 0, 0), 6)
    for s in (-1, 1):  # bressol corbat
        pipe([(s * 0.05, -0.008, 0.06), (s * 0.05, -0.17, 0.075), (s * 0.05, -0.19, 0.125)], 0.008, RUST, 0.03, 8)
    obj = loft([[(cos(a) * 0.115 * k, y, sin(a) * 0.115 * k - 0.030) for a in (pi * (0.12 + 0.76 * i / 10) for i in range(11)) for k in (1.0,)] +
                [(cos(a) * 0.109, y, sin(a) * 0.109 - 0.030) for a in (pi * (0.88 - 0.76 * i / 10) for i in range(11))] for y in (-0.012, -0.172)], "Bressol", RUST)
    L._shade(obj, 40)
    add(obj)
    pts = []
    for i in range(6 * 18 + 1):  # sis voltes que cauen pel seu pes
        a = pi / 2 + tau * i / 18
        k = i / 108
        lay = int(i / 18)
        r = 0.128 + 0.013 * (lay % 2)
        drop = 0.115 + 0.022 * sin(lay * 1.9)
        z = sin(a) * r - 0.030 if sin(a) > 0 else sin(a) * (r + drop) - 0.030
        pts.append(V(cos(a) * r * (1.0 + 0.10 * max(0, -sin(a))), -0.030 - 0.125 * k + 0.004 * sin(a * 3 + lay), z))
    g.tube(green, pts, [0.0105] * len(pts), 7)
    tail = [pts[-1], pts[-1] + V(-0.075, -0.018, -0.02), V(-0.175, -0.165, -0.16), V(-0.165, -0.15, -0.36), V(-0.13, -0.13, -0.47)]
    g.tube(green, tail, [0.0105] * 5, 8, smooth=4)
    d = (tail[-1] - tail[-2]).normalized()
    with group(tail[-1] - d * 0.01, UP.rotation_difference(d).to_euler()):
        turn([(0, 0), (0.015, 0), (0.0165, 0.004), (0.0165, 0.032), (0.0135, 0.036), (0.012, 0.060), (0.0145, 0.066), (0.0145, 0.078), (0.0105, 0.084), (0.0072, 0.125), (0.0085, 0.130), (0.005, 0.131), (0, 0.120)], "MAT_FnBrass", segs=16)
    head = [pts[0], pts[0] + V(0.08, 0.004, 0.012), V(0.175, -0.035, -0.02), V(0.20, -0.040, -0.22), V(0.185, -0.04, -0.39)]
    g.tube(green, head, [0.0105] * 5, 8, smooth=4)
    turn([(0, 0), (0.014, 0), (0.0155, 0.003), (0.0155, 0.026), (0.012, 0.030), (0.011, 0.05)], "MAT_FnBrass", (0.185, -0.04, -0.425), segs=14)
    g.done(60, False)


def garden_bench():
    """Banc de jardí de foneria: laterals de volutes i llistons amb un de trencat."""
    ir = "MAT_RvPaintForest"
    for s in (-1, 1):
        x = s * 0.66
        pipe([(x, -0.300, 0.012), (x, -0.270, 0.10), (x, -0.245, 0.27), (x, -0.262, 0.405)], 0.016, ir, 0.08, 10)
        pipe([(x, 0.275, 0.012), (x, 0.215, 0.14), (x, 0.185, 0.36), (x, 0.235, 0.60), (x, 0.310, 0.86), (x, 0.345, 0.90), (x, 0.375, 0.875), (x, 0.355, 0.85)], 0.017, ir, 0.06, 10)
        pipe([(x, -0.262, 0.402), (x, -0.10, 0.372), (x, 0.10, 0.362), (x, 0.190, 0.375)], 0.014, ir, 0.1, 10)
        pipe([(x, -0.262, 0.40), (x, -0.285, 0.52), (x, -0.270, 0.625), (x, -0.17, 0.662), (x, 0.05, 0.640), (x, 0.245, 0.632)], 0.0145, ir, 0.07, 10)

        def curl(cy, cz, r, a0, turns, d=1, k=0.0085):
            q = [(x, cy + cos(a0 + d * tau * turns * i / 16) * r * (1 - 0.72 * i / 16), cz + sin(a0 + d * tau * turns * i / 16) * r * (1 - 0.72 * i / 16)) for i in range(17)]
            pipe(q, k, ir, 0, 7, 1, k * 0.8)
        curl(-0.125, 0.515, 0.118, -pi / 2, 1.35)
        curl(0.115, 0.505, 0.115, -pi / 2, 1.35, -1)
        curl(-0.135, 0.275, 0.108, pi / 2, 1.35, -1)
        curl(0.090, 0.270, 0.100, pi / 2, 1.35)
        pipe([(x, -0.262, 0.17), (x, -0.13, 0.135), (x, 0.03, 0.150), (x, 0.205, 0.17)], 0.010, ir, 0.1, 8)
        for y in (-0.300, 0.275):
            turn([(0, 0), (0.028, 0), (0.030, 0.006), (0.020, 0.014), (0.017, 0.030), (0, 0.030)], ir, (x, y, 0), segs=14)
        turn([(0, -0.022), (0.021, -0.020), (0.021, 0.020), (0, 0.022)], ir, (x, -0.275, 0.618), (0, pi / 2, 0), segs=16)
    pipe([(-0.66, 0.13, 0.155), (0.66, 0.13, 0.155)], 0.009, IRON, 0, 8)
    for i in range(5):
        y = -0.225 + 0.092 * i
        z = 0.408 - 0.030 * sin(pi * i / 4 * 0.8)
        if i == 2:  # llistó partit, amb la punta caiguda
            with group((-0.36, y, z), (0, 0.10, 0)):
                box((0.70, 0.068, 0.026), (0.0, 0, 0.022), "MAT_RvWoodRed", 0.007)
            with group((0.52, y, z), (0, 0.0, 0.02)):
                box((0.40, 0.068, 0.026), (0, 0, 0), "MAT_RvWoodRed", 0.007)
            continue
        box((1.44, 0.068, 0.026), (0, y, z), "MAT_RvWoodRed", 0.007)
        for s in (-1, 1):
            cyl(0.009, 0.006, (s * 0.66, y, z + 0.014), IRON, segs=10)
    for z, y in ((0.535, 0.198), (0.640, 0.232), (0.745, 0.262)):
        with group((0, y, z), (-0.29, 0, 0)):
            box((1.44, 0.026, 0.074), (0, 0, 0), "MAT_RvWoodRed", 0.007)
            for s in (-1, 1):
                cyl(0.009, 0.006, (s * 0.66, -0.014, 0), IRON, (pi / 2, 0, 0), 10)


ASSETS = {
    "RV_PotGeranium": (pot_geranium, "Test de fang amb plat i gerani vermell", "terra", ["exterior", "pati", "balcó", "jardí"]),
    "RV_PotGroup": (pot_group, "Tres testos amb aspidistra, gerani i cintes", "terra", ["exterior", "pati", "casa", "jardí"]),
    "RV_PotBroken": (pot_broken, "Test trencat amb la terra escampada i la planta seca", "terra", ["exterior", "pati", "ruïnes", "jardí"]),
    "RV_WindowBox": (window_box, "Jardinera de finestra amb geranis (z = 0 al fons de la caixa)", "paret", ["exterior", "façana", "balcó"]),
    "RV_WashtubWater": (washtub, "Cossi de zinc amb aigua i fulles", "terra", ["exterior", "pati", "hort", "ranxo"]),
    "RV_WateringCan": (watering_can, "Regadora de zinc amb rosa de llautó", "terra", ["exterior", "hort", "jardí", "magatzem"]),
    "RV_WheelbarrowSoil": (wheelbarrow, "Carretó amb terra i una pala clavada", "terra", ["exterior", "hort", "jardí", "obra"]),
    "RV_GardenToolsLeaning": (garden_tools, "Pala, forca, rasclet i aixada recolzats a la paret (base a z = 0)", "paret", ["exterior", "hort", "magatzem", "ranxo"]),
    "RV_GardenHoseWall": (hose_reel, "Mànega enrotllada en un suport de paret", "paret", ["exterior", "jardí", "garatge", "pati"]),
    "RV_GardenBenchIron": (garden_bench, "Banc de jardí de foneria amb un llistó partit", "terra", ["exterior", "jardí", "plaça", "cementiri"]),
}
