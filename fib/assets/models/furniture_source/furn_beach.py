"""Restes del naufragi i de la platja: caixes, bidons, toldilla, bot, boia, troncs, posidònia i herba de duna."""
import random
from math import cos, pi, sin, tau

import bmesh
from mathutils import Vector, noise

import mansion_builder_lib as L
from furn_lib import P, add, ball, bar, box, cyl, group, pipe, ring, sheet, turn
from furn_plant import pallet
from pilot_car import loft, new_object

WOOD, OLD, ROPE, RUST, IRON, TARP = "MAT_DriftWood", "MAT_DriftWoodDark", "MAT_MooringRope", "MAT_Rust", "MAT_Iron", "MAT_Tarp"
PINE, BOAT, WHITE = "MAT_FnPine", "MAT_BoatOrange", "MAT_ShipWhite"


def solid(rings, mat, angle=35.0):
    o = loft(rings, "Cos", mat)
    L._shade(o, angle)
    return add(o)


# --- Càrrega -------------------------------------------------------------------

def _crate(open_):
    """Caixa d'exportació: posts, marc clavat i diagonal; mides 0,94 × 0,78 × 0,90."""
    rng = random.Random(4 + open_)
    w, d, h = 0.90, 0.74, 0.86
    for y in (-0.27, 0.27):
        box((0.90, 0.09, 0.07), (0, y, 0.035), OLD, 0.006)
    z0 = 0.07
    box((w - 0.06, d - 0.06, 0.03), (0, 0, z0 + 0.03), OLD, 0.0)
    n = 6
    for i in range(n):
        ph = (h - z0) / n
        z = z0 + ph * (i + 0.5)
        for s in (-1, 1):
            if open_ and s < 0 and i == n - 1:
                continue
            box((w - rng.uniform(0, 0.015), 0.018, ph - 0.008), (0, s * (d / 2 - 0.018), z), PINE, 0.003, (0, rng.uniform(-0.006, 0.006), 0))
            box((0.018, d - 0.05, ph - 0.008), (s * (w / 2 - 0.018), 0, z), PINE, 0.003, (rng.uniform(-0.006, 0.006), 0, 0))
    if not open_:
        box((w - 0.05, d - 0.05, h - z0 - 0.06), (0, 0, (h + z0) / 2), "MAT_FnShadow", 0.0)
    # Marc exterior i diagonals.
    for s in (-1, 1):
        for sx in (-1, 1):
            box((0.085, 0.022, h - z0), (sx * (w / 2 - 0.035), s * (d / 2 + 0.002), (h + z0) / 2), OLD, 0.004)
            box((0.022, 0.085, h - z0), (sx * (w / 2 + 0.002), s * (d / 2 - 0.045), (h + z0) / 2), OLD, 0.004)
        for z in (z0 + 0.045, h - 0.045):
            box((w - 0.17, 0.022, 0.085), (0, s * (d / 2 + 0.001), z), OLD, 0.004)
            box((0.022, d - 0.18, 0.085), (s * (w / 2 + 0.001), 0, z), OLD, 0.004)
        bar((-s * 0.34, s * (d / 2 + 0.001), 0.17), (s * 0.34, s * (d / 2 + 0.001), 0.75), 0.018, 0.075, OLD, 0.003)
    for sx in (-1, 1):
        for y in (-d / 2 - 0.012,):
            for z in (0.10, 0.13, 0.80, 0.83):
                cyl(0.006, 0.006, (sx * (w / 2 - 0.035), y, z), RUST, (pi / 2, 0, 0), 6)

    def lid():
        for i in range(5):
            box((w + 0.02, d / 5 - 0.008, 0.020), (rng.uniform(-0.006, 0.006), -d / 2 + d * (i + 0.5) / 5, 0), PINE, 0.003)
        for sx in (-1, 1):
            box((0.085, d + 0.02, 0.022), (sx * 0.34, 0, 0.020), OLD, 0.004)
    if open_:
        with group((0.70, -0.05, 0.40), (0.05, 1.13, 0.06)):
            lid()
        # Encenalls i llaunes a dins.
        for i in range(130):
            x, y = rng.uniform(-0.40, 0.40), rng.uniform(-0.32, 0.32)
            a, k = rng.uniform(0, tau), rng.uniform(0.05, 0.12)
            z = 0.52 + 0.10 * noise.noise(Vector((x * 4, y * 4, 1))) + rng.uniform(-0.02, 0.05)
            pipe([(x - cos(a) * k, y - sin(a) * k, z), (x, y, z + 0.03), (x + cos(a) * k, y + sin(a) * k, z - 0.01)], 0.004, "MAT_FnRush", 0.03, 3, 1)
        box((w - 0.05, d - 0.05, 0.02), (0, 0, 0.47), "MAT_FnRush", 0.0)
        for x, y, a in ((-0.2, 0.1, 0.2), (0.12, -0.12, 0.9), (0.22, 0.16, 0.0)):
            turn([(0, 0), (0.062, 0), (0.062, 0.15), (0.058, 0.155), (0, 0.150)], "MAT_FnZinc", (x, y, 0.50), (a * 0.6, a * 0.4, 0), segs=16)
    else:
        with group((0, 0, h + 0.010)):
            lid()


def barrel(paint):
    """Bidó de 200 litres amb cèrcols, abonyegat, i la tapa rovellada."""
    def build():
        prof = [(0.0, 0.015), (0.268, 0.015), (0.285, 0.0), (0.297, 0.014), (0.285, 0.032)]
        for z in (0.30, 0.60):
            for i in range(7):
                a = pi * i / 6
                prof.append((0.285 + 0.018 * sin(a), z - 0.03 * cos(a)))
        prof += [(0.285, 0.878), (0.297, 0.894), (0.297, 0.910), (0.282, 0.914), (0.274, 0.884)]
        o = turn(prof + [(0.268, 0.882), (0, 0.880)], paint, segs=36, angle=35.0)
        for v in o.data.vertices:
            c = v.co
            r = (c.x ** 2 + c.y ** 2) ** 0.5
            if r > 0.2 and 0.05 < c.z < 0.86:
                k = 0.020 * noise.noise(Vector((c.x * 5, c.y * 5, c.z * 4))) - 0.035 * max(0.0, 1 - ((c.z - 0.46) ** 2 * 18 + (c.y + 0.285) ** 2 * 9 + (c.x - 0.12) ** 2 * 14))
                c.x += c.x / r * k
                c.y += c.y / r * k
        cyl(0.030, 0.018, (0.17, 0.06, 0.890), RUST, segs=10)
        cyl(0.016, 0.014, (-0.19, -0.03, 0.888), RUST, segs=8)
    return build


def rope_coil():
    """Cap de corda adujat, amb el xicot escampat."""
    pts = []
    for i in range(5 * 24 + 1):
        a = tau * i / 24
        t = i / (5 * 24)
        r = 0.31 - 0.03 * sin(t * 9) + 0.02 * noise.noise(Vector((cos(a) * 2, sin(a) * 2, t * 6)))
        pts.append((r * cos(a), r * sin(a), 0.032 + 0.215 * t + 0.008 * sin(a * 3)))
    pts += [(0.36, 0.12, 0.20), (0.48, 0.02, 0.09), (0.60, -0.10, 0.032), (0.72, -0.02, 0.030), (0.66, 0.14, 0.032)]
    pipe(pts, 0.030, ROPE, 0.02, 7, 1)
    for k in range(5):
        a = 0.9 * k
        pipe([(0.66, 0.14, 0.032), (0.655 + 0.02 * cos(a), 0.17, 0.03 + 0.012 * sin(a)), (0.64 + 0.04 * cos(a), 0.21, 0.014)], 0.007, ROPE, 0.02, 4, 1)


# --- Campament -------------------------------------------------------------------

def tent():
    """Toldilla feta amb una vela: pals de fusta, lona que cedeix i vents a la sorra."""
    X, Y = 2.05, 1.75

    def top(u, v):
        x, y = (u * 2 - 1) * X * 1.10, (v * 2 - 1) * Y * 1.12
        ridge = 2.46 - 0.62 * v
        sag = 0.20 * sin(pi * u) * (0.35 + 0.65 * sin(pi * v)) + 0.05 * sin(u * 13 + v * 4) * sin(pi * v) + 0.03 * sin(v * 17)
        return Vector((x, y, ridge - sag))
    sheet(top, 34, 26, 0.012, TARP)

    def back(u, v):
        x = (u * 2 - 1) * X * 1.10
        q = top(u, 1.0)
        return Vector((x, q.y + 0.03 + 0.08 * sin(u * 16) * v + 0.22 * v, q.z - (q.z - 0.02) * v))
    sheet(back, 34, 10, 0.012, TARP)
    for sx in (-1, 1):
        for sy, h in ((-1, 2.50), (1, 1.92)):
            solid([[(sx * X + 0.045 * cos(a) * k + sx * 0.02 * i, sy * Y + 0.045 * sin(a) * k + 0.02 * noise.noise(Vector((i, sx, sy))), h * i / 5) for a in (tau * j / 9 for j in range(9))]
                   for i, k in zip(range(6), (1.15, 1.05, 1.0, 0.95, 0.9, 0.85))], OLD)
            ring(0.055, 0.016, (sx * (X + 0.08), sy * Y, h - 0.12), ROPE, a=12, b=6)
            end = (sx * 2.62, sy * 2.48, 0.06)
            pipe([(sx * (X + 0.09), sy * Y, h - 0.10), end], 0.011, ROPE, 0.0, 6, 1)
            bar((end[0] - sx * 0.05, end[1] - sy * 0.05, -0.01), (end[0] + sx * 0.05, end[1] + sy * 0.06, 0.26), 0.045, 0.045, OLD, 0.008)
    bar((-X, -Y, 2.42), (X, -Y, 2.42), 0.07, 0.07, OLD, 0.015)
    # Jaç de lona i manta.
    from furn_lib import cushion
    cushion((0.80, 1.85, 0.16), (-1.05, 0.45, 0.09), "MAT_FnTicking", 0.3, wrinkle=0.012, r=0.05, seed=3)
    cushion((0.88, 1.0, 0.06), (-1.03, 0.80, 0.20), "MAT_FnBlanket", 0.6, wrinkle=0.020, r=0.025, seed=8)
    cushion((0.50, 0.32, 0.14), (-1.05, -0.30, 0.22), "MAT_FnLinen", 0.7, wrinkle=0.014, r=0.05, seed=5)


# --- Barques i boies ---------------------------------------------------------------

def lifeboat():
    """Bot salvavides de tingladillo, mig escorat i amb la pintura saltada."""
    n, S = 26, 9
    half, H = 2.66, 0.86

    def beam(t):
        return 0.98 * max(0.02, 1 - abs(t) ** 2.7) ** 0.72

    def sheer(t):
        return H + 0.18 * abs(t) ** 2.4

    def skin(t, k, inset):
        # k: 0 quilla, 1 regala. Cada traca munta sobre la de sota.
        b = max(0.012, beam(t) - inset)
        a = k * pi / 2
        keel = 0.02 + 0.30 * max(0.0, abs(t) - 0.72) ** 1.4 * 2.2
        return (b * sin(a) ** 0.80, half * t * (0.90 + 0.10 * k), keel + (sheer(t) - keel) * (1 - cos(a)) ** 0.86 + inset * (1 - k) * 0.9)
    for s in (-1, 1):
        for i in range(S):
            k0, k1 = i / S, (i + 1) / S
            rows = []
            for j in range(n + 1):
                t = j / n * 2 - 1
                a, b = Vector(skin(t, k0, 0.0)), Vector(skin(t, min(1.0, k1 + 0.02), 0.0))
                c, d = Vector(skin(t, min(1.0, k1 + 0.02), 0.022)), Vector(skin(t, k0, 0.022))
                out = 0.016
                rows.append([(s * (q.x + e), q.y, q.z) for q, e in ((a, out), (b, 0.0), (c, 0.0), (d, 0.0))])
            solid(rows, WHITE if i >= S - 1 else BOAT, 25.0)
    # Regala, quilla i roda.
    for s in (-1, 1):
        for j in range(n):
            a, b = (skin(j / n * 2 - 1, 1.0, 0.0), skin((j + 1) / n * 2 - 1, 1.0, 0.0))
            bar((s * a[0], a[1], a[2] + 0.012), (s * b[0], b[1], b[2] + 0.012), 0.065, 0.045, OLD, 0.0)
    for j in range(n):
        a, b = (skin(j / n * 2 - 1, 0.0, 0.0), skin((j + 1) / n * 2 - 1, 0.0, 0.0))
        bar((0, a[1], a[2] - 0.01), (0, b[1], b[2] - 0.01), 0.07, 0.09, OLD, 0.0)
    for s in (-1, 1):
        bar((0, s * 2.42, 0.24), (0, s * 2.68, 1.06), 0.07, 0.10, OLD, 0.012)
    # Quadernes, bancades, panells i sorra que hi ha entrat.
    for j in range(3, n - 2, 2):
        t = j / n * 2 - 1
        for s in (-1, 1):
            pipe([(s * q[0], q[1], q[2]) for q in (skin(t, k, 0.034) for k in (0.05, 0.3, 0.55, 0.8, 0.98))], 0.016, OLD, 0.05, 5, 1)
    for y, miss in ((-1.55, 0), (-0.55, 0), (0.55, 1), (1.55, 0)):
        w = beam(y / half) - 0.05
        if miss:
            box((w * 1.1, 0.24, 0.035), (w * 0.35, y, 0.34), WOOD, 0.006, (0, 0.42, 0.10))
        else:
            box((w * 2, 0.26, 0.035), (0, y, 0.60), WOOD, 0.008)
    bm = bmesh.new()
    rows = []
    for j in range(17):
        t = -0.80 + 1.6 * j / 16
        y = half * t * 0.92
        w = beam(t) * 0.80
        rows.append([bm.verts.new((w * (i / 5 - 1), y, 0.20 + 0.06 * noise.noise(Vector((i * 0.5, j * 0.4, 2))) + 0.10 * abs(t))) for i in range(11)])
    for a, b in zip(rows, rows[1:]):
        for i in range(10):
            bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
    o = new_object(bm, "Sorra", "MAT_CoastSand")
    if sum(f.normal.z for f in o.data.polygons) < 0:
        o.data.flip_normals()
    L._shade(o, 60.0)
    add(o)
    for s, y in ((-1, -0.1), (1, 0.4)):
        with group((s * 0.30, y, 0.68), (0.03, 0.0, 0.05 * s)):
            cyl(0.022, 2.7, (0, 0, 0), WOOD, (pi / 2, 0, 0), 10)
            box((0.14, 0.62, 0.018), (0, 1.50, 0), WOOD, 0.008)
    pipe([(0, -2.62, 0.98), (0.12, -2.55, 0.92), (0.25, -2.2, 0.72), (0.05, -1.9, 0.46), (-0.2, -1.7, 0.40)], 0.018, ROPE, 0.1, 7, 3)


def buoy():
    """Boia d'amarratge de ferro amb torreta i fanal apagat."""
    turn([(0, 0.0), (0.20, 0.02), (0.44, 0.14), (0.60, 0.38), (0.645, 0.62), (0.645, 0.70), (0.58, 0.92), (0.40, 1.10), (0.20, 1.16), (0, 1.17)], "MAT_ShipRed", segs=36, angle=30.0, smooth=3)
    ring(0.645, 0.035, (0, 0, 0.66), RUST, a=36, b=7)
    for k in range(20):
        a = tau * k / 20
        ball(0.014, (0.655 * cos(a), 0.655 * sin(a), 0.72), RUST, segs=6)
    for i in range(4):
        a = tau * (i + 0.5) / 4
        b = tau * (i + 1.5) / 4
        p0, p1 = Vector((0.42 * cos(a), 0.42 * sin(a), 1.02)), Vector((0.17 * cos(a), 0.17 * sin(a), 2.02))
        bar(p0, p1, 0.045, 0.045, RUST)
        for t, u in ((0.12, 0.62), (0.62, 0.12)):
            q0 = p0.lerp(p1, t)
            r0, r1 = Vector((0.42 * cos(b), 0.42 * sin(b), 1.02)), Vector((0.17 * cos(b), 0.17 * sin(b), 2.02))
            bar(q0, r0.lerp(r1, u), 0.02, 0.02, RUST)
    turn([(0, 2.0), (0.22, 2.0), (0.22, 2.03), (0.09, 2.05), (0.09, 2.10), (0, 2.10)], RUST, segs=18)
    turn([(0, 2.10), (0.08, 2.10), (0.095, 2.16), (0.095, 2.26), (0.07, 2.32), (0, 2.34)], "MAT_FnGlassAmber", segs=16)
    turn([(0, 2.33), (0.10, 2.33), (0.06, 2.38), (0, 2.39)], RUST, segs=16)
    ring(0.09, 0.022, (0.0, -0.66, 0.40), RUST, (0.2, 0, 0), 16, 6)
    for i in range(7):
        ring(0.062, 0.017, (0.02 * (i % 2), -0.74 - 0.075 * i, max(0.02, 0.32 - 0.05 * i)), RUST, (0.5 if i % 2 else 1.3, 0.3, 0.2), 10, 5)


# --- Natura ------------------------------------------------------------------------

def drift(length, r0, seed, roots):
    """Tronc polit pel mar: torsió suau, nusos, brancam trencat i arrels a un cap."""
    def build():
        rng = random.Random(seed)
        n, m = 34, 18
        rows = []

        def center(t):
            return Vector((length * (t - 0.5), 0.16 * length * 0.5 * sin(t * 2.6 + seed) * (t - 0.5), r0 * 0.80 + 0.07 * length * max(0.0, t - 0.55) ** 1.6 + 0.02 * sin(t * 9)))

        def radius(t):
            return r0 * (1.0 - 0.52 * t) * (1 + 0.45 * max(0.0, 0.14 - t) / 0.14)
        for i in range(n + 1):
            t = i / n
            c, r = center(t), radius(t)
            if i in (0, n):
                r *= 0.72
            rows.append([c + Vector((0.03 * r * cos(k * 2.1 + seed) if i in (0, n) else 0, cos(a), sin(a) * 0.94)) * r * (1 + 0.13 * noise.noise(Vector((cos(a) * 1.8, sin(a) * 1.8, t * 5 + seed))) + 0.05 * sin(a * 5 + t * 7))
                         for k, a in ((k, tau * k / m + t * 0.9) for k in range(m))])
        solid(rows, WOOD, 45.0)

        def limb(t, a, l, r, up=0.5):
            c = center(t)
            d = Vector((rng.uniform(0.1, 0.5), cos(a), sin(a) * 0.9)).normalized()
            pts = [c + d * radius(t) * 0.4, c + d * (radius(t) + l * 0.35) + Vector((0.05, 0, 0)), c + d * (radius(t) + l * 0.7) + Vector((0.12, 0, up * l * 0.10)), c + d * (radius(t) + l) + Vector((0.12, 0.05, up * l * 0.24))]
            low = min(q.z for q in pts)
            if low < 0.03:
                pts = [q + Vector((0, 0, (0.03 - low) * j / 3)) for j, q in enumerate(pts)]
            pipe(pts, r, WOOD, 0.2, 8, 3, r * 0.42)
        for t, a, l, r in ((0.40, 1.2, 0.32, 0.045), (0.62, 2.4, 0.42, 0.036), (0.78, 0.5, 0.36, 0.026), (0.90, 1.9, 0.30, 0.018)):
            limb(t, a, l * length / 4.0, r * r0 / 0.24)
        if roots:
            for i in range(8):
                a = tau * i / 8 + rng.uniform(-0.2, 0.2)
                c = center(0.02)
                l = rng.uniform(0.28, 0.62)
                e = Vector((-rng.uniform(0.05, 0.30), cos(a) * l, sin(a) * l))
                q = [c, c + Vector((-0.06, cos(a) * r0 * 0.9, sin(a) * r0 * 0.9)), c + e * 0.8 + Vector((0, 0, 0.02)), c + e * 1.15 + Vector((-0.08, 0.04 * rng.uniform(-1, 1), 0.05))]
                pipe([Vector((v.x, v.y, max(0.03, v.z))) for v in q], 0.055, WOOD, 0.12, 8, 3, 0.012)
    return build


def posidonia():
    """Restes de posidònia a la línia de marea: munt baix de fulles en cinta."""
    rng = random.Random(17)
    for i in range(420):
        q, r = rng.uniform(0, tau), rng.random() ** 0.55
        x, y = cos(q) * r * 0.56, sin(q) * r * 0.42
        a, l, w = rng.uniform(0, pi), rng.uniform(0.10, 0.30), rng.uniform(0.006, 0.011)
        base = 0.060 * max(0.0, 1 - (r * 1.02) ** 1.7) + 0.004
        c, s = cos(a), sin(a)
        curl = rng.uniform(-0.5, 0.5)
        ring_ = []
        for j in range(5):
            t = j / 4 - 0.5
            px, py = x + c * l * t - s * curl * l * t * t, y + s * l * t + c * curl * l * t * t
            pz = max(0.004, base + rng.uniform(0.0, 0.012) * (1 - 4 * t * t) - 0.05 * t * t)
            k = w * (1 - 1.2 * t * t * 1.5)
            ring_.append([(px - s * k, py + c * k, pz), (px + s * k, py - c * k, pz + 0.002), (px, py, pz + 0.004)])
        solid(ring_, "MAT_Seaweed" if i % 7 else "MAT_DuneGrass", 80.0)


def dune_grass():
    """Mata d'herba de duna: fulles llargues que s'obren i es dobleguen, algunes seques."""
    rng = random.Random(3)
    for i in range(110):
        q, r = rng.uniform(0, tau), rng.random() ** 0.7 * 0.17
        x, y = cos(q) * r, sin(q) * r
        a = q + rng.uniform(-0.7, 0.7)
        h, lean = rng.uniform(0.45, 1.0) * (1.05 - r * 1.6), rng.uniform(0.10, 0.52)
        w = rng.uniform(0.0035, 0.0060)
        c, s = cos(a), sin(a)
        rows = []
        for j in range(6):
            t = j / 5
            bend = lean * t ** 1.9
            z = h * (t - 0.36 * lean * t ** 3) - (0.03 if j == 0 else 0)
            k = w * (1 - t) ** 0.6 + 0.0006
            px, py = x + c * bend, y + s * bend
            rows.append([(px - s * k, py + c * k, z), (px + s * k, py - c * k, z), (px + c * k * 0.5, py + s * k * 0.5, z - 0.002)])
        solid(rows, "MAT_DuneGrass" if i % 3 else "MAT_DuneGrassGreen", 80.0)


def flotsam_pallet():
    pallet(1.18, 1.00, random.Random(11))
    _ = P


ASSETS = {
    "PB_CargoCrate": lambda: _crate(False), "PB_CargoCrateOpen": lambda: _crate(True), "PB_OilBarrelBlue": barrel("MAT_ContainerBlue"), "PB_OilBarrelRust": barrel("MAT_FnRust"),
    "PB_Pallet": flotsam_pallet, "PB_RopeCoil": rope_coil, "PB_ScavTent": tent, "PB_Lifeboat": lifeboat, "PB_WreckBuoy": buoy,
    "PB_DriftLogA": drift(4.3, 0.24, 3, True), "PB_DriftLogB": drift(2.9, 0.19, 8, False), "PB_KelpDebris": posidonia, "PB_DuneGrass": dune_grass,
}
