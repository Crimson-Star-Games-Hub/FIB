"""Moll i pesca: norays, xarxes, nasses, àncores, passera, grua, cabrestant, balisa i caseta."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector, noise

from furn_lib import P, ball, bar, box, cyl, group, pipe, ring, sheet
from res_barques import fish_box
from res_mar_lib import BRASS, turn, GREY, IRON, PINE, ROPE, RUST, coil, drop, fish, limb, rope, slim, solid, sweep

FAMILY = "mar"
STEEL, NET, CORK, OLD = "MAT_FnSteel", "MAT_FnNet", "MAT_FnCork", "MAT_DriftWoodDark"
STONE, CONC = "MAT_RvSandstone", "MAT_RvConcrete"


# --- Amarratge -------------------------------------------------------------------------

def _wraps(r, z, n, thick, seed=0):
    pts = []
    for i in range(n * 18 + 1):
        a = tau * i / 18
        pts.append(((r + thick) * cos(a), (r + thick) * sin(a), z + thick * 1.9 * i / 18 + 0.006 * sin(a * 2 + seed)))
    return pts


def bollard():
    """Noray de fosa amb cap decantat i un cap d'amarra donat."""
    turn([(0, 0), (0.29, 0), (0.30, 0.012), (0.30, 0.045), (0.27, 0.060), (0.185, 0.085), (0.150, 0.14), (0.138, 0.24), (0.142, 0.33), (0.0, 0.33)], IRON, segs=32, smooth=0, angle=50)
    rows = []
    for z, r, o in ((0.31, 0.140, 0.0), (0.355, 0.175, 0.035), (0.40, 0.205, 0.055), (0.445, 0.200, 0.060), (0.475, 0.150, 0.058), (0.487, 0.075, 0.055), (0.490, 0.01, 0.055)):
        rows.append([(r * cos(a), -o + r * sin(a) * 1.10, z) for a in (tau * j / 28 for j in range(28))])
    solid(rows, IRON, 60.0)
    for i in range(6):
        a = tau * (i + 0.5) / 6
        cyl(0.021, 0.022, (0.238 * cos(a), 0.238 * sin(a), 0.073), RUST, segs=6, bevel=0.003)
    pts = _wraps(0.142, 0.115, 3, 0.021)
    pts += [(0.19, -0.10, 0.20), (0.30, -0.26, 0.06), (0.46, -0.42, 0.022), (0.68, -0.46, 0.022), (0.86, -0.36, 0.022)]
    pipe(pts, 0.021, ROPE, 0.02, 8, 1)
    for k in range(4):
        pipe([(0.85, -0.365, 0.022), (0.90, -0.34 + 0.025 * k, 0.022 + 0.008 * (k % 2)), (0.95, -0.33 + 0.05 * k, 0.010)], 0.008, ROPE, 0.02, 5, 2)


def bitts():
    """Bita doble de moll amb corda en vuit."""
    box((1.12, 0.40, 0.045), (0, 0, 0.0225), IRON, 0.010)
    for s in (-1, 1):
        turn([(0, 0.03), (0.135, 0.03), (0.115, 0.07), (0.110, 0.40), (0.135, 0.43), (0.138, 0.465), (0.115, 0.49), (0, 0.50)], "MAT_RvPaintYellow" if False else IRON, (s * 0.32, 0, 0), segs=26)
        cyl(0.018, 0.40, (s * 0.32, 0, 0.35), IRON, (pi / 2, 0, 0), 12, 0.004)
        for sy in (-1, 1):
            cyl(0.020, 0.020, (s * 0.50, sy * 0.145, 0.054), RUST, segs=6, bevel=0.003)
    pts = []
    n = 26
    for i in range(int(2.75 * n) + 1):
        a = tau * i / n
        x = 0.32 * 1.44 * sin(a)
        y = 0.150 * sin(2 * a) * 1.12
        pts.append((x, y, 0.115 + 0.075 * i / n + 0.022 * cos(a)))
    pts += [(-0.475, 0.10, 0.27), (-0.50, 0.17, 0.12), (-0.53, 0.25, 0.022), (-0.66, 0.30, 0.021)]
    pipe(pts, 0.020, ROPE, 0.0, 7, 1)
    pipe([pts[0], (0.10, 0.12, 0.09), (0.30, 0.30, 0.035), (0.55, 0.42, 0.020), (0.80, 0.34, 0.020)], 0.020, ROPE, 0.12, 7, 4)


# --- Peix i arts ------------------------------------------------------------------------------

def fish_box_single():
    fish_box(True, seed=4)


def fish_boxes():
    """Piles de caixes: tres columnes desiguals, una de caiguda."""
    for (x, y, n, a, full) in ((-0.32, 0.05, 5, 0.03, False), (0.33, 0.0, 3, -0.06, True)):
        for i in range(n):
            with group((x + 0.012 * (-1) ** i, y + 0.010 * (i % 3 - 1), 0.181 * i), (0, 0, a + 0.05 * (i % 3 - 1))):
                fish_box(full and i == n - 1, PINE if i % 2 else GREY, 3 + i)
    with group((0.62, -0.46, 0.178), (pi / 2 + 0.09, 0, 0.35)):
        fish_box(False, GREY)
    with group((0.18, -0.52, 0.0), (0, 0, 0.5)):
        fish(0.34, seed=1)


def _pot(l=0.62, r=0.21, seed=0, sag=True):
    """Nansa mig cilíndrica de cèrcols i filat, eix al llarg de X, base plana."""
    rng = random.Random(seed)
    for y in (-r + 0.02, 0, r - 0.02):
        box((l, 0.032, 0.018), (0, y, 0.010), OLD, 0.003)
    for x in (-l / 2 + 0.015, 0, l / 2 - 0.015):
        pts = [(x, r * cos(pi * i / 12), 0.018 + r * 1.28 * sin(pi * i / 12) ** 0.85) for i in range(13)]
        pipe(pts, 0.010, "MAT_RvWicker", 0.0, 6, 1)
        box((0.030, 2 * r, 0.016), (x, 0, 0.024), OLD, 0.003)
    for k in range(1, 10):
        a = pi * k / 10
        pts = [(x, r * cos(a) * 0.985, 0.018 + r * 1.27 * sin(a) ** 0.85 - 0.010 * abs(sin(2 * pi * x / l))) for x in (l * (i / 5 - 0.5) for i in range(6))]
        pipe(pts, 0.0036, "MAT_RvWicker", 0.0, 3, 1)
    for i in range(1, 7):
        x = l * (i / 7 - 0.5)
        pipe([(x, r * cos(pi * j / 9) * 0.992, 0.018 + r * 1.27 * sin(pi * j / 9) ** 0.85 - 0.010 * abs(sin(2 * pi * x / l))) for j in range(10)], 0.0026, "MAT_FnNet", 0.0, 3, 1)
    # Embuts d'entrada als dos caps.
    for s in (-1, 1):
        n = 12
        for j in range(n):
            a = pi * (j + 0.5) / n
            p0 = Vector((s * l / 2 * 0.95, r * 0.95 * cos(a), 0.02 + r * 1.20 * sin(a) ** 0.85))
            b = tau * j / n
            p1 = Vector((s * l * 0.20, 0.045 * cos(a), 0.11 + 0.05 * sin(a)))
            pipe([p0, p1], 0.0028, "MAT_FnNet", 0, 4)
        ring(0.048, 0.006, (s * l * 0.20, 0, 0.125), "MAT_RvWicker", (0, pi / 2, 0), 14, 5)
    _ = rng


def lobster_pots():
    """Nanses apilades amb caps i suros."""
    for x, y, z, a in ((-0.36, 0.0, 0, pi / 2 + 0.05), (0.08, 0.03, 0, pi / 2 - 0.04), (0.53, -0.02, 0, pi / 2 + 0.08)):
        with group((x, y, z), (0, 0, a)):
            _pot(seed=int(x * 10))
    for x, y, a in ((-0.14, 0.02, 0.03), (0.31, 0.03, -0.05)):
        box((0.36, 0.05, 0.02), (x, y - 0.22, 0.289), OLD, 0.003)
        box((0.36, 0.05, 0.02), (x, y + 0.22, 0.289), OLD, 0.003)
        with group((x, y, 0.300), (0, 0, pi / 2 + a)):
            _pot(seed=int(x * 30))
    coil(-0.10, -0.62, 0.0, 0.17, 4, 0.013)
    rope([(0.05, -0.60, 0.10), (0.16, -0.48, 0.05), (0.22, -0.36, 0.10), (0.22, -0.29, 0.20)], 0.009)
    for i, (x, y) in enumerate(((0.40, -0.52), (0.62, -0.48), (0.50, -0.70))):
        turn([(0, 0), (0.040, 0), (0.052, 0.018), (0.052, 0.062), (0.040, 0.080), (0, 0.080)], "MAT_RvWoodRed" if i == 1 else CORK, (x, y, 0.052), (pi / 2, 0, i * 1.1), 14)
    slim()


def _mesh_net(fn, nu, nv, r=0.004, mat=NET, skip=None, diag=True):
    """Xarxa de debò: fils en diagonal sobre la superfície `fn(u, v)`."""
    for d in (1, -1):
        for k in range(-nv, nu + 1):
            pts = []
            for j in range(nv + 1):
                i = k + j if d > 0 else k + nv - j
                if 0 <= i <= nu and not (skip and skip(i / nu, j / nv)):
                    pts.append(fn(i / nu, j / nv))
                else:
                    if len(pts) > 1:
                        pipe(pts, r, mat, 0, 3, 1)
                    pts = []
            if len(pts) > 1:
                pipe(pts, r, mat, 0, 3, 1)


def net_heap():
    """Xarxa amuntegada: plecs que cauen, corda de suros i ploms."""
    rng = random.Random(9)

    def height(x, y):
        r = (x * x / 0.72 + y * y / 0.40) ** 0.5
        w = max(0.0, 1 - r ** 1.5)
        q = Vector((x * 2.6, y * 2.6, 0))
        fold = abs(noise.noise(q * 1.3 + Vector((3, 0, 0)))) * 0.24 + 0.05 * sin(9 * x + 6 * noise.noise(q) * 2) + 0.03 * sin(14 * y + 5 * x)
        return max(0.0, 0.34 * w ** 1.15 + fold * min(1, w * 1.6))
    rows = []
    for i in range(23):
        t = i / 22
        ring_ = []
        for j in range(44):
            a = tau * j / 44
            k = 1.0 - t
            rim = 1 + 0.12 * noise.noise(Vector((cos(a) * 1.8, sin(a) * 1.8, 4)))
            x, y = 0.86 * k * cos(a) * rim, 0.64 * k * sin(a) * rim
            ring_.append((x, y, max(0.004 if i else 0.0, height(x, y)) + (0.022 if i else 0.0)))
        rows.append(ring_)
    solid(rows, "MAT_RvMoss", 80.0)
    # Malla per sobre, plecs i fils solts.
    def mesh(u, v):
        a, k = tau * u, 1.0 - 0.94 * v
        x, y = 0.90 * k * cos(a), 0.68 * k * sin(a)
        return Vector((x, y, height(x, y) + 0.030 + 0.012 * noise.noise(Vector((x * 9, y * 9, 1)))))
    _mesh_net(mesh, 32, 9, 0.0048)
    for i in range(22):
        a, r = rng.uniform(0, tau), rng.uniform(0.0, 0.62)
        x, y, d = 0.86 * r * cos(a), 0.64 * r * sin(a), rng.uniform(0, tau)
        pts = []
        for j in range(12):
            d += rng.uniform(-0.55, 0.55)
            x, y = x + 0.055 * cos(d), y + 0.055 * sin(d)
            pts.append((x, y, max(0.0, height(x, y)) + 0.030 + 0.006 * sin(j)))
        pipe(pts, rng.uniform(0.005, 0.013), NET if i % 4 else "MAT_FnCoir", 0.03, 5, 2)
    pts = []
    for j in range(34):
        t = j / 33
        x, y = -0.66 + 1.42 * t, 0.26 * sin(t * 7.5) - 0.10
        pts.append(Vector((x, y, max(0.0, height(x, y)) + 0.045)))
    pipe(pts, 0.008, ROPE, 0.03, 6, 2)
    for j in range(1, 33, 2):
        q, d = pts[j], (pts[j + 1] - pts[j - 1]).normalized()
        limb([q - d * 0.040, q - d * 0.026, q + d * 0.026, q + d * 0.040], [0.012, 0.036, 0.036, 0.012], CORK if j % 6 != 1 else "MAT_RvWoodRed", 10, steps=1, angle=40, ref=(0, 0, 1))
    slim()


def net_drying():
    """Xarxa estesa entre pals, amb un estrip."""
    for x, lean in ((-1.75, 0.05), (0.0, -0.03), (1.75, -0.05)):
        limb([(x, 0, -0.0), (x + lean, 0.01, 1.0), (x + lean * 2.2, 0.02, 2.12)], [0.050, 0.044, 0.034], GREY, 10)
        for s in (-1, 1):
            if x == 0 and s > 0:
                continue
            bar((x + 0.02, s * 0.62, 0.01), (x + lean, s * 0.03, 0.95), 0.045, 0.045, GREY, 0.006)

    def top(x):
        return 2.02 - 0.15 * (1 - ((abs(x) - 0.875) / 0.875) ** 2)

    def fn(u, v):
        x = -1.66 + 3.32 * u
        z = top(x) * (1 - v) + (0.32 + 0.16 * sin(u * 9) + 0.10 * sin(u * 21)) * v
        return Vector((x + 0.05 * sin(v * 5 + u * 4), -0.05 + 0.12 * v * sin(u * 11 + v * 2), z))
    _mesh_net(fn, 28, 15, 0.0034, NET, lambda u, v: ((u - 0.72) / 0.10) ** 2 + ((v - 0.52) / 0.24) ** 2 < 1)
    rope([(-1.70, 0, 2.03)] + [(x, -0.04, top(x) + 0.012) for x in (-1.66 + 3.32 * i / 20 for i in range(21))] + [(1.66, 0, 2.03)], 0.011, bend=0.03, steps=2)
    for i in range(13):
        x = -1.5 + 0.25 * i
        if abs(x) > 0.1:
            turn([(0, -0.045), (0.028, -0.045), (0.038, -0.03), (0.038, 0.03), (0.028, 0.045), (0, 0.045)], CORK, (x, -0.04, top(x) - 0.012), (0, pi / 2, 0), 12)
    for i in range(24):
        q = fn((i + 0.5) / 24, 1.0)
        limb([q + Vector((-0.03, 0, 0)), q, q + Vector((0.03, 0, 0))], [0.006, 0.013, 0.006], "MAT_RvLead", 7, steps=2)
    coil(-1.70, -0.26, 0, 0.15, 3, 0.012)


# --- Àncores i cadena ------------------------------------------------------------------------------

def link(q, d, up, r=0.05, t=0.012, mat=RUST, n=12, m=5):
    """Baula ovalada."""
    q, d, up = Vector(q), Vector(d).normalized(), Vector(up)
    s = d.cross(up).normalized()
    pts = [q + d * (cos(a) * r + (0.55 * r if cos(a) > 0 else -0.55 * r)) + s * sin(a) * r * 0.78 for a in (tau * i / n + 0.26 for i in range(n))]
    u = d.cross(s).normalized()
    rows = []
    for i in range(n):
        a, b = pts[i - 1], pts[(i + 1) % n]
        o = (b - a).normalized().cross(u)
        rows.append([pts[i] + (o * cos(k) + u * sin(k)) * t for k in (tau * j / m for j in range(m))])
    rows.append(rows[0])
    import bmesh
    from pilot_car import new_object
    import mansion_builder_lib as L
    from furn_lib import add
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in row] for row in rows[:-1]]
    for i in range(n):
        for j in range(m):
            bm.faces.new((vs[i][j], vs[i][(j + 1) % m], vs[(i + 1) % n][(j + 1) % m], vs[(i + 1) % n][j]))
    o = new_object(bm, "Baula", mat)
    L._shade(o, 70.0)
    add(o)


def chain(pts, r=0.05, t=0.012, mat=RUST):
    """Cadena al llarg d'un camí, amb baules alternades."""
    pts = [Vector(q) for q in pts]
    step, k, acc = r * 2.05, 0, 0.0
    a = pts[0]
    for b in pts[1:]:
        d = b - a
        l = d.length
        while acc <= l:
            q = a + d * (acc / l)
            dn = d.normalized()
            up = Vector((0, 0, 1)) if abs(dn.z) < 0.9 else Vector((0, 1, 0))
            sd = dn.cross(up).normalized()
            up = sd.cross(dn)
            ang = 0.55 if k % 2 else -0.75
            link(q, dn, up * cos(ang) + sd * sin(ang), r, t, mat)
            acc += step
            k += 1
        acc -= l
        a = b


def _fluke(c, d, w, l, th, mat):
    """Pala d'àncora en forma de cor, amb punta."""
    c, d = Vector(c), Vector(d).normalized()
    n = Vector((0, 1, 0)).cross(d).normalized()
    rows = []
    for e in (-th / 2, th / 2):
        rows.append([c + Vector((0, 1, 0)) * (a * w) + d * (b * l) + n * e for a, b in ((-0.42, 0.0), (0.42, 0.0), (0.50, 0.28), (0.36, 0.62), (0.0, 1.0), (-0.36, 0.62), (-0.50, 0.28))])
    solid(rows, mat, 30.0)


def anchor_admiral():
    """Àncora d'almirallat de 2,2 m ajaguda, amb cep de fusta i cadena."""
    z = 0.24
    with group((0, 0, 0), (0.028, 0, 0)):
        limb([(0, -1.05, z), (0, -0.2, z), (0, 0.92, z), (0, 1.05, z)], [0.075, 0.070, 0.055, 0.055], RUST, 10, steps=3, angle=40)
        pts = [(0.80 * sin(a), -1.05 + 0.80 * (1 - cos(a)) * 0.95, z) for a in (-1.15 + 2.30 * i / 12 for i in range(13))]
        limb(pts, [0.035 + 0.045 * (1 - abs(i / 6 - 1) ** 1.5) for i in range(13)], RUST, 10, steps=1, angle=50, ref=(0, 0, 1))
        for s in (-1, 1):
            a = 1.15 * s
            c = Vector((0.80 * sin(a), -1.05 + 0.80 * (1 - cos(a)) * 0.95, z))
            d = Vector((s * 0.34, 0.94, 0)).normalized()
            nn = Vector((-s * 0.94, 0.34, 0))
            rows = []
            for e in (0.030, 0.056):
                rows.append([c - d * 0.24 + nn * e + Vector((0, 0, a_ * 0.36)) + d * (b * 0.52) for a_, b in ((-0.36, 0.0), (0.36, 0.0), (0.50, 0.32), (0.32, 0.68), (0.0, 1.0), (-0.32, 0.68), (-0.50, 0.32))])
            solid(rows, RUST, 30.0)
        # Cep de fusta en dues meitats, creuat, amb cèrcols; un cap toca terra.
        with group((0, 0.86, z), (0, 0.17, 0)):
            for s in (-1, 1):
                solid([[(x, s * 0.006 + (s * 0.105 * k if yy else 0), zz * 0.10 * k) for yy, zz in ((0, -1), (1, -0.9), (1, 0.9), (0, 1))] for x, k in ((-0.98, 0.62), (-0.93, 0.68), (-0.2, 1.0), (0.2, 1.0), (0.93, 0.68), (0.98, 0.62))], OLD, 25.0)
            for x, k in ((-0.72, 0.80), (-0.28, 0.99), (0.28, 0.99), (0.72, 0.80)):
                box((0.045, 0.228 * k + 0.012, 0.21 * k + 0.012), (x, 0, 0), IRON, 0.008)
        ring(0.115, 0.022, (0, 1.13, z), RUST, (0, 0.5, 0), 22, 8)
    drop()
    chain([(0.02, 1.26, 0.23), (0.05, 1.42, 0.09), (0.16, 1.62, 0.042), (0.40, 1.80, 0.042), (0.72, 1.76, 0.042), (0.92, 1.52, 0.042)], 0.062, 0.017)


def anchor_small():
    """Ruixó de quatre ungles amb corda, recolzat a terra."""
    with group((0, 0, 0.0), (1.79, 0.0, 0.3)):
        limb([(0, 0, 0), (0, 0, 0.35), (0, 0, 0.72)], [0.024, 0.021, 0.018], IRON, 10)
        for i in range(4):
            a = tau * i / 4 + 0.78
            c, s = cos(a), sin(a)
            limb([(0, 0, 0.02), (0.10 * c, 0.10 * s, -0.01), (0.20 * c, 0.20 * s, 0.06), (0.255 * c, 0.255 * s, 0.19)], [0.020, 0.019, 0.016, 0.006], IRON, 9)
            with group((0.232 * c, 0.232 * s, 0.125), (0, 0, a)):
                with group((0, 0, 0), (0, 0.38, 0)):
                    solid([[(e, u * 0.052, v) for u, v in ((-0.7, -0.03), (0.7, -0.03), (1, 0.02), (0, 0.095), (-1, 0.02))] for e in (-0.012, -0.003)], IRON, 30.0)
        turn([(0.018, 0.30), (0.030, 0.31), (0.030, 0.335), (0.018, 0.345)], IRON, segs=12)
        ring(0.042, 0.008, (0, 0, 0.755), IRON, (pi / 2, 0, 0.5), 16, 6)
    drop()
    rope([(0.215, -0.70, 0.045), (0.26, -0.80, 0.030), (0.18, -0.90, 0.015), (-0.05, -0.80, 0.012), (-0.18, -0.62, 0.012)], 0.012)
    coil(-0.26, -0.42, 0, 0.17, 4, 0.012)


def chain_heap():
    """Munt de cadena d'àncora."""
    rng = random.Random(12)
    placed = []
    for i in range(114):
        a, r = rng.uniform(0, tau), rng.random() ** 0.65 * 0.52
        x, y = r * cos(a) * 1.15, r * sin(a) * 0.9
        base = max([0.0] + [pz + 0.040 * max(0, 1 - ((px - x) ** 2 + (py - y) ** 2) ** 0.5 / 0.13) for px, py, pz in placed if (px - x) ** 2 + (py - y) ** 2 < 0.013])
        z = min(base, 0.34 * max(0.05, 1 - r / 0.55))
        placed.append((x, y, z))
        th = rng.uniform(0, tau)
        d = Vector((cos(th), sin(th), rng.uniform(-0.18, 0.18)))
        k = rng.uniform(-0.7, 0.7) if z > 0.02 else rng.uniform(-0.2, 0.2)
        link((x, y, z + 0.020 + 0.03 * abs(k)), d, (-sin(th) * k, cos(th) * k, 1.0), 0.062, 0.0165)
    chain([(0.48, 0.05, 0.06), (0.66, 0.0, 0.035), (0.86, -0.12, 0.035), (1.02, -0.32, 0.035)], 0.062, 0.0165)
    drop()


# --- Boia, llum i balisa --------------------------------------------------------------------------------

def bell_buoy():
    """Boia de canal verda, cònica, amb campana, reflector de radar i llum."""
    G = "MAT_RvPaintForest"
    with group((0, 0, 0), (0.0, 0.54, 0.3)):
        turn([(0, 0), (0.16, 0.0), (0.16, 0.16), (0.24, 0.20), (0.72, 0.34), (0.80, 0.42), (0.80, 0.80), (0.74, 0.88), (0.30, 0.97), (0, 0.98)], G, segs=40, angle=30)
        turn([(0.80, 0.56), (0.86, 0.565), (0.88, 0.61), (0.86, 0.655), (0.80, 0.66)], "MAT_FnRubber", segs=40)
        for i in range(6):
            a = tau * i / 6
            box((0.09, 0.05, 0.018), (0.60 * cos(a), 0.60 * sin(a), 0.92), RUST, 0.004, (0, 0.13, a))
        for s in (-1, 1):
            pipe([(s * 0.52, -0.09, 0.90), (s * 0.52, -0.09, 1.03), (s * 0.52, 0.09, 1.03), (s * 0.52, 0.09, 0.90)], 0.018, RUST, 0.05, 8)
        legs = []
        for i in range(4):
            a = tau * i / 4 + pi / 4
            p, q = Vector((0.42 * cos(a), 0.42 * sin(a), 0.92)), Vector((0.20 * cos(a), 0.20 * sin(a), 2.45))
            legs.append((p, q))
            bar(p, q, 0.05, 0.05, G, 0.006)
        for t in (0.42, 0.80):
            for i in range(4):
                a, b = legs[i][0].lerp(legs[i][1], t), legs[(i + 1) % 4][0].lerp(legs[(i + 1) % 4][1], t)
                bar(a, b, 0.032, 0.028, G)
        # Panells de marca (con verd) i campana.
        for i in range(2):
            a = pi / 2 * i + pi / 4
            c, s = cos(a), sin(a)
            solid([[(c * x - s * e, s * x + c * e, z) for x, z in ((-0.30, 2.02), (0.30, 2.02), (0.0, 2.62))] for e in (-0.006, 0.006)], G, 20.0)
        q0 = legs[0][0].lerp(legs[0][1], 0.42).z
        for i in range(2):
            a, b = legs[i][0].lerp(legs[i][1], 0.42), legs[i + 2][0].lerp(legs[i + 2][1], 0.42)
            bar(a, b, 0.036, 0.034 - 0.004 * i, G)
        turn([(0, 0), (0.035, 0.0), (0.075, -0.04), (0.10, -0.14), (0.125, -0.22), (0.155, -0.26), (0.145, -0.262), (0.09, -0.16), (0.06, -0.05), (0, -0.03)], BRASS, (0, 0, q0 - 0.03), segs=26)
        for i in range(3):
            a = tau * i / 3
            pipe([(0.12 * cos(a), 0.12 * sin(a), q0 - 0.01), (0.20 * cos(a), 0.20 * sin(a), q0 - 0.06), (0.185 * cos(a), 0.185 * sin(a), q0 - 0.25)], 0.008, RUST, 0.03, 6)
            ball(0.030, (0.185 * cos(a), 0.185 * sin(a), q0 - 0.255), IRON, segs=10)
        turn([(0, 2.44), (0.24, 2.44), (0.24, 2.47), (0, 2.47)], RUST, segs=22)
        turn([(0, 2.62), (0.055, 2.62), (0.065, 2.64), (0.065, 2.68), (0.05, 2.70), (0, 2.70)], RUST, segs=16)
        turn([(0, 2.70), (0.060, 2.70), (0.075, 2.74), (0.075, 2.84), (0.055, 2.90), (0, 2.92)], "MAT_FnGlassGreen", segs=18)
        for i in range(4):
            a = tau * i / 4
            pipe([(0.18 * cos(a), 0.18 * sin(a), 2.46), (0.14 * cos(a), 0.14 * sin(a), 2.86), (0.0, 0.0, 3.0)], 0.009, RUST, 0.1, 6)
        cyl(0.05, 0.16, (0, 0, 2.55), RUST, segs=12)
    drop()


def beacon():
    """Far petit de bocana, de 5,4 m: base de formigó, torre de fosa vermella, balcó i llanterna."""
    turn([(0, 0), (1.10, 0), (1.10, 0.38), (1.05, 0.44), (0.90, 0.46), (0.90, 0.80), (0.86, 0.85), (0, 0.86)], CONC, segs=8, angle=20)
    R, W = "MAT_FnPaintRed", "MAT_RvPaintWhite"
    prof = [(0.66, 0.855), (0.66, 0.93), (0.58, 0.96), (0.55, 1.0)]
    turn([(0, 0.85)] + prof + [(0.49, 1.9), (0.493, 1.9), (0, 1.9)], R, segs=30)
    turn([(0, 1.885), (0.47, 1.885), (0.49, 1.905), (0.44, 2.74), (0, 2.74)], W, segs=30)
    turn([(0, 2.73), (0.42, 2.73), (0.443, 2.745), (0.40, 3.55), (0.44, 3.60), (0.60, 3.72), (0.74, 3.76), (0.76, 3.80), (0.74, 3.83), (0, 3.83)], R, segs=30)
    for z, r in ((1.90, 0.497), (2.75, 0.449)):
        turn([(r - 0.03, z - 0.035), (r + 0.015, z - 0.03), (r + 0.015, z + 0.03), (r - 0.03, z + 0.035)], IRON, segs=30)
        for i in range(16):
            a = tau * i / 16
            ball(0.013, ((r + 0.014) * cos(a), (r + 0.014) * sin(a), z), IRON, segs=6)
    # Porta de xapa corbada amb ulls de bou i esgraons.
    rows = []
    for i in range(7):
        a = -pi / 2 + (i / 6 - 0.5) * 0.92
        rows.append([(r * cos(a), r * sin(a), z) for r, z in ((0.545, 0.99), (0.590, 0.99), (0.545, 1.80 + 0.06 * sin(pi * i / 6)), (0.485, 1.80 + 0.06 * sin(pi * i / 6)))])
    solid(rows, "MAT_RvPaintNavy", 40.0)
    with group((0, -0.560, 1.56), (pi / 2 - 0.055, 0, 0)):
        turn([(0, 0), (0.085, 0), (0.085, 0.020), (0.065, 0.026), (0.06, 0.012), (0, 0.012)], BRASS, segs=18)
        turn([(0, 0.010), (0.062, 0.010), (0, 0.022)], "MAT_RvGlassSmoke", segs=16)
    for z in (1.12, 1.70):
        box((0.13, 0.020, 0.035), (-0.17, -0.545 + (z - 1.0) * 0.066, z), IRON, 0.004, (0, 0, -0.30))
    pipe([(0.18, -0.52, 1.36), (0.185, -0.575, 1.36), (0.185, -0.575, 1.26), (0.18, -0.53, 1.26)], 0.009, BRASS, 0.015, 7)
    for i in range(2):
        box((0.70, 0.30, 0.22 * (2 - i)), (0, -1.05 - 0.28 * i, 0.11 * (2 - i) + 0.0), CONC, 0.012)
    for i in range(13):
        z, r = 1.15 + 0.20 * i, 0.55 - (0.15 / 2.55) * (0.20 * i + 0.15)
        x0 = r - 0.01
        pipe([(x0, -0.15, z), (x0 + 0.10, -0.15, z), (x0 + 0.10, 0.15, z), (x0, 0.15, z)], 0.011, IRON, 0.025, 7, 2)
    # Balcó.
    n = 12
    for i in range(n):
        a = tau * i / n
        cyl(0.012, 0.72, (0.70 * cos(a), 0.70 * sin(a), 4.17), IRON, segs=8)
        if i % 2:
            pipe([(0.42 * cos(a), 0.42 * sin(a), 3.45), (0.62 * cos(a), 0.62 * sin(a), 3.62), (0.70 * cos(a), 0.70 * sin(a), 3.77)], 0.015, IRON, 0.05, 6)
    for z, t in ((4.53, 0.016), (4.30, 0.009), (4.07, 0.009)):
        ring(0.70, t, (0, 0, z), IRON, a=36, b=6)
    # Llanterna.
    turn([(0, 3.82), (0.40, 3.82), (0.40, 4.10), (0.42, 4.12), (0.42, 4.16), (0, 4.16)], R, segs=24)
    turn([(0, 4.17), (0.12, 4.17), (0.10, 4.22), (0.13, 4.28), (0.165, 4.40), (0.165, 4.56), (0.13, 4.68), (0.08, 4.72), (0, 4.72)], "MAT_FnGlassWater", segs=20)
    for i in range(8):
        a = tau * i / 8
        bar((0.37 * cos(a), 0.37 * sin(a), 4.15), (0.37 * cos(a), 0.37 * sin(a), 4.80), 0.028, 0.028, IRON, 0.004)
        b = a + tau / 8
        solid([[(r * cos(q), r * sin(q), z) for r, z in ((0.360, 4.16), (0.366, 4.16), (0.366, 4.79), (0.360, 4.79))] for q in (a + 0.04, b - 0.04)], "MAT_RvGlassPane", 20.0)
    turn([(0.0, 4.78), (0.46, 4.78), (0.47, 4.81), (0.42, 4.86), (0.24, 5.05), (0.10, 5.13), (0.09, 5.20), (0.12, 5.25), (0.10, 5.32), (0, 5.35)], R, segs=24)
    cyl(0.012, 0.45, (0, 0, 5.52), IRON, segs=8)
    solid([[(e, y, z) for y, z in ((0.0, 5.58), (0.24, 5.60), (0.17, 5.655), (0.24, 5.71), (0.0, 5.70))] for e in (-0.004, 0.004)], IRON, 20.0)


def port_lamp():
    """Fanal de moll: màstil de fusta, braç de forja i pantalla esmaltada."""
    limb([(0, 0, 0), (0.01, 0, 1.6), (0.0, 0.01, 3.25)], [0.085, 0.078, 0.064], GREY, 12)
    turn([(0, 0), (0.078, 0), (0.05, 0.03), (0, 0.045)], "MAT_RvLead", (0, 0.01, 3.24), segs=12)
    turn([(0.08, 0), (0.135, 0), (0.12, 0.16), (0.09, 0.19)], RUST, (0, 0, 0.003), segs=14)
    pipe([(0, -0.03, 2.98), (0, -0.40, 3.10), (0, -0.78, 3.04), (0, -0.84, 2.88)], 0.019, IRON, 0.18, 10, 5)
    pipe([(0, -0.055, 2.55), (0, -0.20, 2.60), (0, -0.42, 2.86), (0, -0.46, 3.055)], 0.012, IRON, 0.16, 8, 5)
    for z in (2.98, 2.55):
        ring(0.074, 0.012, (0, 0.006, z), IRON, a=18, b=6)
    turn([(0, 0.0), (0.05, 0.0), (0.06, -0.05), (0.075, -0.09), (0.20, -0.16), (0.235, -0.21), (0.245, -0.215), (0.232, -0.222), (0.19, -0.175), (0.07, -0.115), (0, -0.10)], "MAT_FnShadeEnamel", (0, -0.84, 2.90), segs=28)
    turn([(0, 0), (0.05, 0), (0.078, -0.05), (0.075, -0.12), (0.045, -0.165), (0, -0.18)], "MAT_RvGlassMilk", (0, -0.84, 2.79), segs=18)
    for i in range(4):
        a = tau * i / 4 + 0.4
        pipe([(0.088 * cos(a), -0.84 + 0.088 * sin(a), 2.79), (0.092 * cos(a), -0.84 + 0.092 * sin(a), 2.66), (0, -0.84, 2.598)], 0.0045, IRON, 0.05, 5)
    ring(0.091, 0.0045, (0, -0.84, 2.70), IRON, a=20, b=5)
    box((0.17, 0.09, 0.26), (0, -0.110, 1.45), "MAT_RvPaintOlive", 0.012)
    box((0.03, 0.016, 0.055), (0.05, -0.160, 1.46), "MAT_FnBakelite", 0.004)
    pipe([(0.0, -0.09, 1.57), (0.02, -0.092, 2.2), (0.02, -0.085, 2.86), (0.015, -0.12, 2.98)], 0.009, "MAT_FnRubber", 0.04, 7)
    pipe([(0, -0.06, 0.86), (0, -0.17, 0.85), (0, -0.18, 0.89)], 0.012, IRON, 0.03, 8, 3)
    with group((0, -0.120, 0.71), (pi / 2, 0, 0)):
        coil(0, 0, -0.03, 0.14, 4, 0.011)


ASSETS = {
    "RV_MooringBollard": (bollard, "Noray de fosa amb amarra donada", "terra", ["port", "moll"]),
    "RV_MooringBitts": (bitts, "Bita doble amb corda en vuit", "terra", ["port", "moll", "vaixell"]),
    "RV_FishBox": (fish_box_single, "Caixa de fusta amb peix i sal", "sobretaula", ["port", "mercat", "pesca", "menjar"]),
    "RV_FishBoxStack": (fish_boxes, "Piles de caixes de peix, una de caiguda", "terra", ["port", "mercat", "pesca"]),
    "RV_LobsterPots": (lobster_pots, "Nanses de vímet apilades amb corda i suros", "terra", ["port", "platja", "pesca"]),
    "RV_NetHeap": (net_heap, "Xarxa amuntegada amb corda de suros", "terra", ["port", "platja", "pesca"]),
    "RV_NetDrying": (net_drying, "Xarxa estesa en pals, amb un estrip", "terra", ["port", "platja", "pesca"]),
    "RV_AnchorLarge": (anchor_admiral, "Àncora d'almirallat amb cep de fusta i cadena", "terra", ["port", "platja", "museu"]),
    "RV_AnchorGrapnel": (anchor_small, "Ruixó de quatre ungles amb corda", "terra", ["port", "platja", "embarcacions"]),
    "RV_ChainHeap": (chain_heap, "Munt de cadena d'àncora", "terra", ["port", "drassana", "vaixell"]),
    "RV_BellBuoy": (bell_buoy, "Boia de canal verda amb campana i llum, decantada", "terra", ["port", "platja", "mar"]),
    "RV_HarborBeacon": (beacon, "Far petit de bocana (5,7 m) amb balcó i llanterna", "terra", ["port", "escullera"]),
    "RV_QuayLamp": (port_lamp, "Fanal de moll amb pantalla esmaltada", "terra", ["port", "moll", "platja"]),
}
_ = (P, sheet, sweep, STEEL, STONE)
