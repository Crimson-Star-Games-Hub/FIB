"""Mates, enfiladisses, flors, roques i plantes estranyes. Ajudants a `res_plantes_lib.py`."""
from math import cos, pi, sin, tau

from mathutils import Vector

from furn_lib import turn
from res_plantes_lib import (BARK, BROWN, CLAY, DARK, DRY, GREEN, GREYWOOD, MOSS, OLIVE, PINK, PURPLE, RED, ROCK, SOIL, STRAW, UP, WHITE, YELLOW,
                             YOUNG, Geo, V, leaf_mix, polar, trunk)

FAMILY = "natura"
CACTUS, THORN, SILVER, LEAF = "MAT_RvCactus", "MAT_RvBone", "MAT_RvLeafSilver", "MAT_FnLeaf"


# --- Plantes crasses ----------------------------------------------------------

def _pad(g, base, axis, face, l, mat=CACTUS, thorns=6):
    """Pala de figuera de moro; retorna una funció (angle) -> (punt de la vora, direcció)."""
    axis = axis.normalized()
    s = axis.cross(face).normalized()
    f = s.cross(axis)
    w, t = l * 0.36, l * 0.075
    rows, segs = 6, 9
    vs, fs = [base - axis * l * 0.02], []
    for i in range(1, rows):
        a = pi * i / rows
        k = sin(a) ** 0.8 * (0.72 + 0.34 * i / rows)
        c = base + axis * l * (1 - cos(a)) / 2 + f * l * 0.05 * sin(a)
        for j in range(segs):
            b = tau * j / segs
            vs.append(c + s * cos(b) * w * k + f * sin(b) * t * (k ** 0.5))
    vs.append(base + axis * l)
    fs += [(0, 1 + (j + 1) % segs, 1 + j) for j in range(segs)]
    for i in range(rows - 2):
        for j in range(segs):
            a, b = 1 + i * segs + j, 1 + i * segs + (j + 1) % segs
            fs.append((a, b, b + segs, a + segs))
    e = 1 + (rows - 2) * segs
    fs += [(e + j, e + (j + 1) % segs, len(vs) - 1) for j in range(segs)]
    g.put(mat, vs, fs)
    for i in range(thorns):
        u, v = g.u(-0.7, 0.7), g.u(0.2, 0.85)
        k = 1 if i % 2 else -1
        p = base + axis * l * v + s * u * w * sin(pi * v) + f * k * t * 0.72 * (1 - u * u) ** 0.5 + f * l * 0.04
        for _ in range(2):
            d = f * k + g.dir() * 0.7
            g.leaf(THORN, p, d, axis, 0.035, 0.0035, 0.3, 0)

    def rim(b):
        return base + axis * l * (0.55 + 0.44 * cos(b)) + s * sin(b) * w * 0.98, (axis * cos(b) + s * sin(b)).normalized()
    return rim


def _opuntia(seed, stems, depth, l, fruit):
    g = Geo(seed)

    def grow(base, axis, face, size, level):
        rim = _pad(g, base, axis, face, size, CACTUS)
        if level >= depth or (level > 1 and g.rng.random() < 0.18):
            for i in range(g.rng.randint(1, 5) if g.rng.random() < fruit else 0):
                p, d = rim(-0.9 + 0.42 * i + g.u(-0.1, 0.1))
                g.blob(g.pick(RED, "MAT_RvFruitOrange", RED), p + d * 0.022, (0.021, 0.021, 0.034), 6, 4, lambda q: 0.75 if q.z > 0.9 else 1, d)
            return
        n = 2 if g.rng.random() < 0.75 else 3
        for i in range(n):
            b = (i - (n - 1) / 2) * g.u(0.85, 1.15) + g.u(-0.18, 0.18)
            p, d = rim(b)
            nf = (face + g.dir() * 0.75).normalized()
            grow(p - d * size * 0.03, (d * 0.8 + UP * 0.55 + g.dir() * 0.22), nf, size * g.u(0.80, 0.98), level + 1)
    for i in range(stems):
        a = tau * i / stems + g.u(-0.4, 0.4)
        r = g.u(0.10, 0.26) * l / 0.4
        grow(polar(a, 0, r) - UP * 0.03, UP + polar(a, 0, 0.45), polar(a + g.u(-0.8, 0.8)), l * g.u(0.95, 1.1), 0)
    g.done(60)


def _rosette(g, c, n, l, w, mats, low=0.12, high=1.45, curl=0.35, thick=0.16, teeth=0, tip=None, segs=5, cup=0.16):
    """Roseta de fulles carnoses, les de fora més ajagudes."""
    for i in range(n):
        t = i / max(1, n - 1)
        a = i * 2.39996 + g.u(-0.12, 0.12)
        e = low + (high - low) * t ** 0.85 + g.u(-0.06, 0.06)
        k = l * (1 - 0.30 * t) * g.u(0.9, 1.08)
        o = polar(a)
        pts, q, bend = [], c + o * w * 0.25 * (1 - t), e
        side = Vector((-sin(a), cos(a), 0))
        hook = -curl if g.rng.random() < 0.75 else -curl * 2.2
        for j in range(segs + 1):
            pts.append(q.copy())
            q = q + polar(a, bend) * k / segs
            if q.z < 0.028:  # les de fora descansen a terra
                q.z, bend = 0.028 + 0.004 * (i % 3), max(bend, 0.0)
            bend += hook / segs * (j + 1) * 0.55 * (1 - t * 0.7)
        prof = [0.80, 1.0, 1.06, 0.92, 0.62, 0.3]
        ws = [w * prof[min(5, round(j * 5 / segs))] for j in range(segs)]
        up = polar(a, e + pi / 2)
        g.blade(mats[i % len(mats)], pts, ws, up, thick, cup, True)
        if tip:
            d = (pts[-1] - pts[-2]).normalized()
            g.leaf(tip, pts[-1] - d * 0.012, d, up, 0.045, 0.009, 0.4, 0)
        for j in range(teeth):
            f = (j + 0.6) / teeth * (segs - 0.6)
            m = int(f)
            p = pts[m].lerp(pts[m + 1], f - m)
            ww = (ws[m] + ((ws[m + 1] if m + 1 < segs else 0) - ws[m]) * (f - m)) / 2
            for s in (-1, 1):
                g.leaf(tip or THORN, p + side * s * ww * 0.94 + up * ww * cup * 2, side * s + (pts[m + 1] - pts[m]).normalized() * 0.5, up, 0.018, 0.011, 0.2, 0)


def agave():
    g = Geo(41)
    _rosette(g, V(0, 0, 0.05), 30, 0.98, 0.17, (CACTUS, SILVER, CACTUS, OLIVE), 0.10, 1.42, 0.42, teeth=7, tip="MAT_FnBark")
    _rosette(g, V(0.62, -0.42, 0.02), 11, 0.34, 0.07, (CACTUS, SILVER), 0.25, 1.4, 0.3, tip="MAT_FnBark", segs=4)
    _rosette(g, V(-0.66, 0.30, 0.02), 9, 0.26, 0.055, (CACTUS, SILVER), 0.25, 1.4, 0.3, tip="MAT_FnBark", segs=4)
    g.done(60)


def agave_bloom():
    """Atzavara que ha florit: la mata s'asseca i el pal fa quatre metres i mig."""
    g = Geo(42)
    _rosette(g, V(0, 0, 0.05), 26, 0.95, 0.16, (OLIVE, CACTUS, DRY, STRAW), -0.02, 1.25, 0.75, teeth=0, tip="MAT_FnBark")
    pts = [(0, 0, 0.05), (0.02, 0, 1.3), (0.05, 0.02, 2.7), (0.03, 0.02, 4.4)]
    g.tube(OLIVE, pts, [0.075, 0.058, 0.045, 0.020], 10, 0.05, 3, 4)
    for i in range(12):  # bràctees del pal
        z = 0.5 + i * 0.17
        a = i * 2.4
        g.leaf(DRY, V(0.02, 0, z) + polar(a, 0, 0.05), UP + polar(a, 0, 0.35), polar(a), 0.20, 0.06, 0.3, -0.1)
    for i in range(17):
        t = i / 16
        z = 2.45 + 1.95 * t
        a = i * 2.39996
        l = 0.62 * (1 - 0.72 * t) + 0.05
        p = V(0.045, 0.02, z)
        e = p + polar(a, 0.12, l) + UP * l * 0.32
        g.tube(OLIVE, [p, p + polar(a, -0.02, l * 0.6), e], [0.017, 0.013, 0.010], 5, smooth=2)
        for _ in range(24):  # umbel·la de flors
            o = g.dir()
            o.z = abs(o.z) * 0.8
            g.leaf(YELLOW if g.rng.random() < 0.7 else YOUNG, e, o + UP * 0.35, g.dir(), g.u(0.13, 0.19) * (1.1 - 0.4 * t), 0.034, 0.4, 0)
    g.done(60)


def aloe():
    g = Geo(43)
    for c, n, l, w in ((V(0, 0, 0.03), 22, 0.46, 0.075), (V(0.27, -0.16, 0.02), 13, 0.30, 0.052), (V(-0.22, -0.20, 0.02), 11, 0.26, 0.046), (V(-0.12, 0.27, 0.02), 12, 0.29, 0.05)):
        _rosette(g, c, n, l, w, (CACTUS, YOUNG, CACTUS), 0.35, 1.45, 0.25, 0.26, teeth=5 if l > 0.4 else 0, segs=4, cup=0.22)
    for a, h, l in ((0.4, 0.82, 0.10), (2.6, 0.68, 0.14)):
        e = polar(a, 0, l) + UP * h
        g.tube("MAT_RvLeafRed", [V(0, 0, 0.1), polar(a, 0, l * 0.6) + UP * h * 0.5, e], [0.011, 0.009, 0.005], 6, smooth=2)
        for i in range(44):
            t = i / 44
            q = e - UP * 0.24 * (1 - t) - polar(a, 0, 0.03 * (1 - t))
            g.leaf("MAT_RvFruitOrange" if t < 0.7 else RED, q, polar(i * 2.4) - UP * (0.9 - 1.6 * t), UP, 0.045 * (1.1 - 0.5 * t), 0.013, 0.4, 0)
    g.done(60)


def potted_cacti():
    """Test de terrissa amb un cactus de costelles, un de bola i un fill."""
    g = Geo(44)
    turn([(0, 0.0), (0.105, 0.0), (0.112, 0.012), (0.150, 0.185), (0.166, 0.190), (0.170, 0.198), (0.172, 0.232), (0.166, 0.240), (0.152, 0.238), (0.146, 0.205), (0, 0.200)], CLAY, segs=28)
    g.soil(0.148, 0.207, rise=0.014)
    for i in range(16):
        a = g.u(0, tau)
        g.blob(ROCK, polar(a, 0, g.u(0.03, 0.12)) + UP * 0.220, (g.u(0.006, 0.014),) * 3, 5, 4, g.lumpy(3, 0.5, i))

    def ribbed(c, r, h, n, lean, hairs):
        k = 9
        axis = V(lean[0], lean[1], 1)
        pts = [V(c) + axis * h * i / k for i in range(k + 1)]
        rad = [r * (0.82 + 0.18 * min(1, i / 2)) * (1 if i < k - 1 else 0.80 if i == k - 1 else 0.38) for i in range(k + 1)]
        g.tube(CACTUS, pts, rad, n * 2, ribs=lambda a, t: 1 + 0.13 * cos(a * n))
        for i in range(n):
            for j in range(hairs):
                a = tau * i / n
                t = (j + 0.5) / hairs
                q = V(c) + axis * h * t
                f = min(k - 1, int(t * k))
                s = V(0.13, 1, 0.07)
                side = axis.normalized().cross(s).normalized()
                up = axis.normalized().cross(side)
                o = side * cos(a) + up * sin(a)
                p = q + o * rad[f] * 1.10
                for _ in range(2):
                    g.leaf(THORN, p, o + g.dir() * 0.9, axis, 0.022, 0.0028, 0.3, 0)
    ribbed((-0.035, 0.03, 0.19), 0.052, 0.36, 9, (-0.04, 0.02), 11)
    ribbed((0.035, 0.045, 0.19), 0.034, 0.18, 8, (0.18, 0.06), 6)
    ribbed((0.065, -0.055, 0.19), 0.050, 0.075, 11, (0.05, -0.1), 4)
    g.flower(PINK, V(0.070, -0.063, 0.268), UP + V(0.1, -0.3, 0), 0.032, 9, YELLOW, 0.6, 0.45)
    g.done(60)


# --- Mates i enfiladisses -----------------------------------------------------

def oleander():
    g = Geo(45)
    lance = leaf_mix(0.17, 0.030, ((GREEN, 5), (LEAF, 4), (OLIVE, 2), (YOUNG, 2)), droop=0.1)
    for i in range(30):
        a = i * 2.39996
        t = (i + 0.5) / 30
        lean = 0.20 + 0.62 * t ** 0.5
        h = 1.95 * (1 - 0.32 * t) * g.u(0.88, 1.08)
        b = polar(a, 0, 0.18 * t)
        e = polar(a, 0, lean) + UP * h
        m = polar(a, 0, lean * 0.42) + UP * h * 0.55
        g.tube(BARK, [b - UP * 0.02, m, e], [0.015, 0.011, 0.005], 5, smooth=2)
        for j in range(62):
            f = 0.22 + 0.78 * j / 62
            q = (b.lerp(m, f * 2) if f < 0.5 else m.lerp(e, f * 2 - 1))
            o = polar(j * 2.1 + a + g.u(-0.5, 0.5))
            lance(g, q, o * 0.9 + UP * (0.45 + 0.6 * f) + g.dir() * 0.42, UP + o * 0.2 + g.dir() * 0.3)
        if i % 6 != 5:
            for _ in range(9):
                o = g.dir()
                o.z = abs(o.z)
                g.flower(PINK if i % 7 else "MAT_RvFlowerBlush", e + o * 0.095, o + UP * 0.4, g.u(0.040, 0.054), 5, None, 0.30, 0.9)
    g.done()


def _wall_leaf(g, mat, p, size, outline, out=0.55):
    """Fulla plana contra la paret y = 0, amb la punta cap avall."""
    d = V(g.u(-0.7, 0.7), -out * g.u(0.3, 1.0), -1)
    g.lobed(mat, p, d, V(g.u(-0.35, 0.35), -1, 0.35), outline, size, 0.10, 0.15)


IVY = ((0.0, 0.05), (-0.12, 0.34), (0.30, 0.26), (0.36, 0.52), (0.62, 0.22), (1.0, 0.0), (0.62, -0.22), (0.36, -0.52), (0.30, -0.26), (-0.12, -0.34), (0.0, -0.05))
IVY_S = ((0.0, 0.0), (-0.08, 0.36), (0.42, 0.40), (1.0, 0.0), (0.42, -0.40), (-0.08, -0.36))


def ivy_wall(seed, w, h, density, holes=0.35, leaves=640):
    """Heura: tiges que pugen per la paret i fulles que la tapen més al peu."""
    g = Geo(seed)
    stems = []
    n = max(3, int(w / 0.20))
    for i in range(n):
        x = home = -w / 2 + w * (i + 0.5) / n + g.u(-0.03, 0.03)
        z, pts, dx = 0.0, [], g.u(-0.2, 0.2)
        top = h * g.u(0.66, 0.98)
        while z < top:
            pts.append(V(x, -0.012, z))
            z += 0.16
            dx = dx * 0.6 + g.u(-0.13, 0.13) + (home - x) * 0.5
            x = max(-w / 2 + 0.05, min(w / 2 - 0.05, x + dx * 0.45))
        g.tube(BROWN, pts, [0.016 * (1 - 0.75 * j / len(pts)) for j in range(len(pts))], 5, 0.2, 8)
        stems.append(pts)
        for j in range(2, len(pts) - 1, 2):  # branquillons de costat
            s = 1 if g.rng.random() < 0.5 else -1
            e = pts[j] + V(s * g.u(0.15, 0.36), 0, g.u(0.05, 0.22))
            e.x = max(-w / 2 + 0.04, min(w / 2 - 0.04, e.x))
            b = [pts[j], pts[j].lerp(e, 0.5) + UP * 0.05, e]
            g.tube(BROWN, b, [0.006, 0.004, 0.002], 4)
            stems.append(b)
    pool = [q.lerp(s[k + 1], g.rng.random()) for s in stems for k, q in enumerate(s[:-1]) for _ in range(6)]
    made = 0
    while made < leaves:
        q = g.rng.choice(pool)
        t = q.z / h
        if g.rng.random() < holes * t * t:
            continue
        p = q + V(g.u(-0.13, 0.13), 0, g.u(-0.10, 0.13))
        p.x = max(-w / 2 + 0.05, min(w / 2 - 0.05, p.x))
        p.z = max(0.07, p.z)
        p.y = -g.u(0.025, 0.11 * (1.15 - 0.6 * t))
        big = g.rng.random() < 0.45
        _wall_leaf(g, g.pick(GREEN, GREEN, DARK, LEAF, YOUNG if t > 0.6 else DARK), p, g.u(0.075, 0.125) * (1.1 - 0.3 * t), IVY if big else IVY_S)
        made += 1
    g.done()


def ivy_hanging(seed, w, h, n):
    """Heura que penja d'una cornisa, un balcó o un forat del sostre."""
    g = Geo(seed)
    for i in range(n):
        x = -w / 2 + w * (i + 0.5) / n + g.u(-0.04, 0.04)
        l = h * g.u(0.35, 1.0) * (0.6 + 0.4 * sin(pi * (i + 0.5) / n))
        k = max(3, int(l / 0.15))
        ph = g.u(0, 6)
        y = g.u(-0.05, 0.05)
        pts = [V(x + 0.035 * sin(j * 0.9 + ph), y - 0.05 * sin(min(1, j / 2) * pi / 2) + 0.03 * cos(j * 0.7 + ph), -l * j / k) for j in range(k + 1)]
        g.tube(BROWN, pts, [0.007 * (1 - 0.7 * j / k) for j in range(k + 1)], 4)
        for j in range(int(l * 26)):
            t = (j + g.rng.random()) / (l * 26)
            f = min(t * k, k - 0.01)
            q = pts[int(f)].lerp(pts[int(f) + 1], f - int(f))
            o = polar(g.u(0, tau))
            g.lobed(g.pick(GREEN, GREEN, DARK, LEAF, YOUNG), q + o * 0.03, o * 0.8 - UP, o + UP * 0.6, IVY if g.rng.random() < 0.4 else IVY_S, g.u(0.065, 0.105) * (1.15 - 0.45 * t), 0.1, 0.2)
    for i in range(int(w * 60)):  # coixí de dalt, que amaga l'arrencada
        o = V(g.u(-w / 2, w / 2), g.u(-0.10, 0.08), -g.u(0.012, 0.09))
        d = V(g.u(-0.5, 0.5), -1, -0.8) if o.y < 0 else V(g.u(-0.5, 0.5), 1, -0.8)
        g.lobed(g.pick(GREEN, DARK, LEAF), o, d, UP + d * 0.3, IVY_S, g.u(0.08, 0.11), 0.1, 0.2)
    top = max(q[2] for m in g.parts.values() for q in m[0])
    for m in g.parts.values():
        m[0][:] = [(a, b, c - top - 0.001) for a, b, c in m[0]]
    g.done(floor=False)


def bougainvillea():
    """Buguenvíl·lia: tronc retorçat i capa espessa de bràctees contra la paret."""
    g = Geo(48)
    trunk(g, BARK, [(-0.55, -0.10, -0.03), (-0.62, -0.09, 0.5), (-0.45, -0.07, 1.0), (-0.52, -0.08, 1.6)], [0.052, 0.040, 0.034, 0.028], 9, 0.3, 7)
    nodes = []
    for a, b, c in (((-0.52, 1.55), (0.0, 2.1), (0.95, 2.35)), ((-0.46, 1.05), (0.05, 1.5), (0.75, 1.62)), ((-0.5, 1.5), (-0.8, 2.05), (-0.95, 2.5)), ((-0.5, 1.4), (-0.2, 2.0), (0.15, 2.65))):
        pts = [V(q[0], -0.075, q[1]) for q in (a, b, c)]
        g.tube(BARK, pts, [0.024, 0.017, 0.007], 6, 0.2, 6, 3)
        nodes += [pts[0].lerp(pts[1], k / 4) for k in range(1, 4)] + [pts[1].lerp(pts[2], k / 4) for k in range(5)]
    for i in range(52):
        q = g.rng.choice(nodes)
        c = q + V(g.u(-0.29, 0.29), -g.u(0.03, 0.17), g.u(-0.27, 0.22))
        g.twig(BARK, q, c, 0.007, 0.003, 0.05, 3, 2)
        for _ in range(25):
            o = g.dir()
            p = c + V(o.x * 0.21, -abs(o.y) * 0.12, o.z * 0.20)
            p.y = min(p.y, -0.06)
            n = V(o.x * 0.5, -1, o.z * 0.4 + 0.3)
            if g.rng.random() < 0.52:
                g.flower(g.pick(PINK, PINK, PURPLE, "MAT_RvFlowerMagenta", "MAT_RvFlowerMagenta"), p, n + g.dir() * 0.5, g.u(0.052, 0.070), 3, None, 0.5, 1.1)
            else:
                g.leaf(g.pick(GREEN, LEAF, YOUNG), p, V(o.x, -0.5, o.z - 0.4), n, 0.125, 0.078)
    for i in range(26):  # bràctees caigudes
        g.leaf(g.pick(PINK, "MAT_RvFlowerMagenta"), V(g.u(-0.8, 0.8), -g.u(0.05, 0.5), 0.008), polar(g.u(0, tau)), UP, 0.05, 0.045, 0.25, 0)
    g.done()


def grape_vine():
    """Parra de dos metres i mig sobre pals i filferro, amb raïm."""
    g = Geo(49)
    for x in (-1.25, 1.25):
        g.tube(GREYWOOD, [(x, 0, -0.03), (x * 1.01, 0.01, 0.8), (x, 0, 1.72)], [0.048, 0.043, 0.038], 9, 0.12, 6, 2, tip=False)
    for z in (0.82, 1.18, 1.56):
        g.tube("MAT_RvGalvanized", [(-1.32, -0.052, z), (-0.6, -0.052, z - 0.018), (0, -0.052, z - 0.026), (0.6, -0.052, z - 0.018), (1.32, -0.052, z)], [0.0024] * 5, 5)
    trunk(g, BROWN, [(0.03, -0.05, -0.03), (-0.05, -0.05, 0.28), (0.04, -0.05, 0.55), (0.0, -0.055, 0.80)], [0.052, 0.040, 0.036, 0.042], 9, 0.45, 9)
    shoots = []
    for s in (-1, 1):
        arm = [V(0, -0.055, 0.78), V(s * 0.3, -0.06, 0.83), V(s * 0.75, -0.05, 0.80), V(s * 1.18, -0.055, 0.83)]
        g.tube(BROWN, arm, [0.032, 0.026, 0.020, 0.012], 7, 0.3, 9, 3)
        for i in range(6):
            x = s * (0.12 + i * 0.20)
            e = V(x + g.u(-0.1, 0.1), -0.05 + g.u(-0.06, 0.06), g.u(1.55, 1.92))
            b = V(x, -0.055, 0.82)
            pts = [b, b.lerp(e, 0.35) + V(0, g.u(-0.06, 0.02), 0), b.lerp(e, 0.7) + V(g.u(-0.05, 0.05), g.u(-0.03, 0.03), 0), e]
            g.tube(YOUNG if i % 2 else BARK, pts, [0.009, 0.007, 0.005, 0.0025], 5, smooth=2)
            shoots.append(pts)
    palm = ((0.0, 0.06), (-0.16, 0.28), (0.10, 0.52), (0.34, 0.36), (0.62, 0.50), (0.72, 0.22), (1.0, 0.0), (0.72, -0.22), (0.62, -0.50), (0.34, -0.36), (0.10, -0.52), (-0.16, -0.28), (0.0, -0.06))
    for pts in shoots:
        for j in range(16):
            f = (j + 0.5) / 16 * 2.99
            q = pts[int(f)].lerp(pts[int(f) + 1], f - int(f))
            o = polar(g.u(0, tau))
            p = q + o * g.u(0.05, 0.12)
            if j % 3 == 0:
                g.tube(YOUNG, [q, p], [0.003, 0.002], 3)
            g.lobed(g.pick(LEAF, GREEN, YOUNG, YOUNG, DRY if g.rng.random() < 0.35 else LEAF), p, o - UP * 0.7, o + UP * 0.8, palm, g.u(0.12, 0.18), 0.12, 0.25)
    for i in range(9):  # raïms
        p = V(-1.0 + i * 0.25 + g.u(-0.05, 0.05), -0.10 - g.u(0, 0.05), g.u(0.88, 1.02))
        g.tube(YOUNG, [p + V(0, 0.05, 0.05), p], [0.004, 0.003], 4)
        for j in range(26):
            t = j / 26
            r = 0.044 * (1 - t) ** 0.7
            g.blob(PURPLE if i % 3 else YOUNG, p + polar(j * 2.4, 0, r) - UP * (0.01 + 0.15 * t), 0.0125, 5, 4)
    g.done()


# --- Herbes i flors -----------------------------------------------------------

def rosemary():
    g = Geo(51)
    for i in range(44):
        a, t = i * 2.39996, (i + 0.5) / 44
        lean = 0.42 * t ** 0.6
        h = 0.62 * (1 - 0.35 * t) * g.u(0.85, 1.12)
        b, e = polar(a, 0, 0.08 * t), polar(a, 0, lean) + UP * h
        m = polar(a, 0, lean * 0.75) + UP * h * 0.45
        g.tube(BROWN if i % 3 else BARK, [b, m, e], [0.007, 0.005, 0.0025], 4)
        for j in range(44):
            f = 0.18 + 0.82 * j / 44
            q = b.lerp(m, f * 2) if f < 0.5 else m.lerp(e, f * 2 - 1)
            o = polar(j * 1.9)
            if f > 0.55 and g.rng.random() < 0.10:
                g.leaf("MAT_RvFlowerLilac", q + o * 0.012, o + UP * 0.6, UP, 0.024, 0.018, 0.4, 0)
            g.leaf(g.pick(OLIVE, GREEN, OLIVE, SILVER), q, o + UP * 0.75, UP, 0.064 * (1.1 - 0.35 * f), 0.0145, 0.3, 0.1)
    g.done()


def thyme():
    g = Geo(52)
    for i in range(80):
        a, t = i * 2.39996, (i + 0.5) / 80
        r, h = 0.22 * t ** 0.6, 0.155 * (1 - 0.55 * t) * g.u(0.8, 1.2) + 0.025
        b, e = polar(a, 0, r * 0.35), polar(a, 0, r) + UP * h
        g.tube(BROWN, [b, (b + e) / 2 + polar(a, 0, 0.02), e], [0.0028, 0.002, 0.0012], 3)
        for j in range(15):
            q = b.lerp(e, 0.3 + 0.7 * j / 15)
            g.leaf(g.pick(OLIVE, SILVER, GREEN), q, polar(j * 2.0) + UP * 0.6, UP, 0.020, 0.009, 0.25, 0.1)
        if i % 3 != 2:
            for _ in range(7):
                o = g.dir()
                g.leaf(g.pick("MAT_RvFlowerLilac", "MAT_RvFlowerBlush", "MAT_RvFlowerLilac"), e + o * 0.007, o + UP * 0.5, UP + g.dir() * 0.4, 0.013, 0.012, 0.3, 0)
    g.done()


def esparto():
    g = Geo(53)
    for i in range(540):
        t = (i + 0.5) / 540
        a = i * 2.39996
        p = polar(a, 0, 0.15 * t ** 0.5)
        g.grass(g.pick(OLIVE, STRAW, OLIVE, DRY, "MAT_RvLeafYoung"), p, a + g.u(-0.5, 0.5), g.u(0.5, 0.98), 0.0075, 0.18 + 0.5 * t, 0.35 + 0.65 * t, 4)
    for i in range(9):
        a = g.u(0, tau)
        e = polar(a, 0, g.u(0.12, 0.35)) + UP * g.u(0.95, 1.18)
        g.tube(STRAW, [V(0, 0, 0), e * 0.5 + UP * 0.05, e], [0.004, 0.003, 0.002], 4)
        for j in range(14):
            g.leaf(STRAW, e - UP * 0.17 * j / 14, UP + polar(j * 2.4, 0, 0.4), polar(j), 0.05, 0.010, 0.3, 0)
    g.done()


def reeds(seed, w, n, dry):
    """Canyís de rambla: canyes amb nusos, fulla llarga i plomall."""
    g = Geo(seed)
    for i in range(n):
        p = V(g.u(-w / 2, w / 2), g.u(-0.32, 0.32), -0.02)
        h = g.u(1.7, 2.9)
        a = g.u(0, tau)
        lean = g.u(0.05, 0.32)
        old = g.rng.random() < dry
        m = STRAW if old else g.pick(YOUNG, OLIVE, YOUNG)
        path = [p + polar(a, 0, lean * t * t) + UP * h * t for t in (0, 0.25, 0.5, 0.75, 1.0)]
        r = g.u(0.009, 0.015)
        g.tube(m, path, [r, r * 0.95, r * 0.85, r * 0.65, r * 0.35], 6)
        for z in range(1, 6):  # nusos
            f = z / 6 * 4
            q = path[int(f)].lerp(path[int(f) + 1], f - int(f))
            g.blob(DRY, q, (r * 1.25, r * 1.25, r * 0.7), 6, 3)
        for j in range(8 if not old else 4):
            f = min(3.95, (0.22 + 0.72 * j / 8) * 4)
            q = path[int(f)].lerp(path[int(f) + 1], f - int(f))
            b = j * pi + a + g.u(-0.6, 0.6)
            l = g.u(0.38, 0.62)
            o = polar(b)
            g.blade(DRY if old else g.pick(GREEN, YOUNG, LEAF, STRAW), [q, q + o * l * 0.35 + UP * l * 0.30, q + o * l * 0.75 + UP * l * 0.22, q + o * l * 1.05 - UP * l * 0.10], [0.022, 0.034, 0.022], UP - o * 0.4, 0.06, 0.2)
        if g.rng.random() < 0.55:
            for j in range(20):
                t = j / 20
                g.leaf(STRAW if j % 3 else "MAT_RvBurlap", path[-1] + UP * (0.26 * t - 0.10), UP * 0.8 + polar(j * 2.4, 0, 0.55) + polar(a, 0, 0.3), polar(j), 0.13 * (1.1 - 0.5 * t), 0.022, 0.4, 0.3)
    g.done()


def thistles():
    """Cards secs, amb la flor de punxes i algun de morat."""
    g = Geo(55)
    jag = ((0.0, 0.05), (0.10, 0.22), (0.24, 0.08), (0.36, 0.26), (0.50, 0.08), (0.62, 0.20), (0.76, 0.06), (1.0, 0.0), (0.76, -0.06), (0.62, -0.20), (0.50, -0.08), (0.36, -0.26), (0.24, -0.08), (0.10, -0.22), (0.0, -0.05))
    for i in range(8):
        a = i * 2.4
        p = polar(a, 0, 0.05 + 0.032 * i)
        h = g.u(0.62, 1.15)
        top = p + polar(a, 0, 0.10) + UP * h
        m = g.pick(DRY, STRAW, DRY)
        g.tube(m, [p, p.lerp(top, 0.5) + g.dir() * 0.03, top], [0.009, 0.007, 0.004], 6, smooth=2)
        for j in range(7):
            q = p.lerp(top, 0.04 + 0.11 * j)
            g.lobed(g.pick(DRY, STRAW, OLIVE), q, polar(j * 2.4) + UP * 0.45, UP, jag, 0.30 * (1.05 - 0.09 * j), 0.25, 0.35)
        heads = [top] + [p.lerp(top, f) + polar(b, 0.6, 0.20) for f, b in ((0.62, a + 1.2), (0.74, a - 1.4), (0.84, a + 2.6))][:g.rng.randint(1, 3)]
        for k, e in enumerate(heads):
            if k:
                g.tube(m, [p.lerp(top, 0.55 + 0.08 * k), e], [0.005, 0.003], 4)
            g.blob(m, e, (0.022, 0.022, 0.025), 8, 5)
            for j in range(18):
                g.leaf(m, e + UP * 0.004, polar(j * 2.4, -0.35 + 1.2 * j / 18), UP, 0.050, 0.009, 0.3, 0)
            for j in range(18):
                g.leaf(PURPLE if i % 3 == 0 else STRAW, e + UP * 0.015, UP + polar(j * 2.4, 0, 0.12 + 0.03 * j), polar(j), 0.046, 0.007, 0.3, 0)
    g.done()


def crack_weeds():
    """Rengle d'herbes que surten d'una esquerda del paviment."""
    g = Geo(56)

    def line(x):
        return V(x, 0.05 * sin(x * 5.0) + 0.02 * sin(x * 13), 0)
    for i in range(150):
        x = g.u(-0.72, 0.72)
        g.grass(g.pick(GREEN, YOUNG, OLIVE, STRAW, YOUNG), line(x) + V(0, g.u(-0.012, 0.012), 0), g.u(0, tau), g.u(0.08, 0.27), 0.007, 0.35, g.u(0.3, 0.8), 3)
    dent = ((0.0, 0.03), (0.22, 0.10), (0.30, 0.04), (0.46, 0.16), (0.55, 0.06), (0.78, 0.18), (1.0, 0.0), (0.78, -0.18), (0.55, -0.06), (0.46, -0.16), (0.30, -0.04), (0.22, -0.10), (0.0, -0.03))
    for x, n, s in ((-0.45, 11, 0.17), (0.12, 13, 0.20), (0.52, 9, 0.14)):  # lletsons
        for i in range(n):
            g.lobed(g.pick(GREEN, LEAF, YOUNG), line(x) + UP * (0.004 + 0.0023 * i), polar(i * 2.4) + UP * g.u(0.15, 0.7), UP, dent, s * g.u(0.75, 1.1), 0.15, 0.35)
        for i in range(2):
            e = line(x) + polar(i * 2.5 + x, 0, 0.06) + UP * g.u(0.18, 0.28)
            g.tube(YOUNG, [line(x), (line(x) + e) / 2 + V(0.012, 0, 0), e], [0.0035, 0.003, 0.0025], 5)
            g.flower(YELLOW, e, UP + g.dir() * 0.3, 0.021, 11, "MAT_RvFruitOrange", 0.25, 0.42)
    for i in range(34):
        x = g.u(-0.7, 0.7)
        g.blob(SOIL if i % 3 else MOSS, line(x), (g.u(0.02, 0.05), g.u(0.012, 0.025), 0.008), 6, 4, g.lumpy(3, 0.5, i))
    g.done()


def _meadow(seed, r, kinds):
    g = Geo(seed)
    kinds(g, r)
    for i in range(170):
        a = i * 2.4
        g.grass(g.pick(GREEN, YOUNG, OLIVE, STRAW), polar(a, 0, r * g.rng.random() ** 0.5), g.u(0, tau), g.u(0.12, 0.30), 0.0065, 0.3, 0.6, 3)
    g.done()


def poppies(g, r):
    cut = ((0.0, 0.03), (0.2, 0.18), (0.3, 0.05), (0.5, 0.22), (0.6, 0.05), (1.0, 0.0), (0.6, -0.05), (0.5, -0.22), (0.3, -0.05), (0.2, -0.18), (0.0, -0.03))
    for i in range(24):
        p = polar(i * 2.39996, 0, r * ((i + 0.5) / 24) ** 0.5)
        h = g.u(0.28, 0.52)
        lean = polar(g.u(0, tau), 0, g.u(0.02, 0.09))
        e = p + lean + UP * h
        g.tube(YOUNG, [p, p + lean * 0.3 + UP * h * 0.55, e], [0.0035, 0.003, 0.002], 4, smooth=2)
        for j in range(5):
            g.lobed(g.pick(GREEN, LEAF, YOUNG), p + UP * (0.01 + 0.03 * j), polar(j * 2.4 + i) + UP * 0.7, UP, cut, 0.12, 0.2, 0.4)
        if i % 6 == 5:  # capoll que penja
            g.tube(YOUNG, [e, e + UP * 0.02 + lean * 0.2, e + lean * 0.35 - UP * 0.01], [0.002, 0.002, 0.002], 4, smooth=2)
            g.blob(YOUNG, e + lean * 0.35 - UP * 0.024, (0.009, 0.009, 0.017), 6, 5)
            continue
        n = (UP + lean * 5 + g.dir() * 0.3).normalized()
        k = g.u(0.036, 0.050)
        s = n.cross(V(0.3, 0.8, 0.1)).normalized()
        t = n.cross(s)
        for j in range(4):  # pètals amples i arrugats
            o = s * cos(j * pi / 2 + i) + t * sin(j * pi / 2 + i)
            g.lobed(RED, e + n * 0.002 * (j % 2), o + n * (0.5 if j % 2 else 0.75), n, ((0.0, 0.08), (0.45, 0.62), (0.85, 0.52), (1.0, 0.16), (0.92, -0.14), (0.88, -0.50), (0.45, -0.62), (0.0, -0.08)), k, 0.25, -0.15, 0.02)
        g.blob("MAT_FnInk", e + n * 0.007, (0.0075, 0.0075, 0.008), 7, 4)


def daisies(g, r):
    for i in range(30):
        p = polar(i * 2.39996, 0, r * ((i + 0.5) / 30) ** 0.5)
        h = g.u(0.16, 0.34)
        lean = polar(g.u(0, tau), 0, g.u(0.01, 0.06))
        e = p + lean + UP * h
        g.tube(GREEN, [p, p + lean * 0.3 + UP * h * 0.5, e], [0.003, 0.0025, 0.002], 4)
        for j in range(6):
            q = p + (e - p) * 0.10 * j
            g.leaf8(g.pick(GREEN, LEAF, YOUNG), q, polar(j * 2.4 + i) + UP * 0.6, UP, 0.06, 0.017)
        n = (UP + lean * 4 + g.dir() * 0.35).normalized()
        k = g.u(0.022, 0.030)
        g.flower(WHITE if i % 7 else YELLOW, e, n, k, 12, None, 0.10, 0.36)
        g.blob(YELLOW, e + n * 0.002, (k * 0.32, k * 0.32, k * 0.22), 8, 4, None, n)


def fern():
    g = Geo(59)
    for i in range(15):
        t = i / 14
        a, d = i * 2.39996, 0.55 + 0.75 * t
        q, pts, l = V(0, 0, 0.02) + polar(a, 0, 0.03), [], g.u(0.52, 0.72) * (1 - 0.25 * t)
        for j in range(8):
            pts.append(q.copy())
            q = q + polar(a, d, l / 7)
            d -= 0.05 + 0.055 * j * (1 - 0.4 * t)
        g.tube(YOUNG, pts, [0.005 * (1 - 0.85 * j / 7) for j in range(8)], 4)
        s = V(-sin(a), cos(a), 0)
        m = g.pick(GREEN, LEAF, YOUNG)
        for j in range(20):
            f = (0.16 + 0.83 * j / 20) * 7
            k = min(6, int(f))
            p = pts[k].lerp(pts[k + 1], f - k)
            tan = (pts[k + 1] - pts[k]).normalized()
            w = 0.155 * sin(pi * min(1.0, 0.18 + 0.80 * j / 20)) + 0.012
            for h in (-1, 1):
                o = s * h + tan * 0.35
                up = s.cross(tan)
                g.lobed(m, p, o, up if up.z > 0 else -up, ((0.0, 0.05), (0.25, 0.085), (0.62, 0.06), (1.0, 0.0), (0.62, -0.06), (0.25, -0.085), (0.0, -0.05)), w, 0.0, 0.25)
    for i in range(3):  # brots enrotllats
        a = i * 2.1 + 0.5
        p = polar(a, 0, 0.04)
        g.tube(YOUNG, [p, p + UP * 0.12, p + UP * 0.19 + polar(a, 0, 0.02), p + UP * 0.20 + polar(a, 0, 0.055), p + UP * 0.17 + polar(a, 0, 0.065), p + UP * 0.165 + polar(a, 0, 0.04)], [0.007, 0.006, 0.0055, 0.005, 0.004, 0.003], 5, smooth=2)
    g.done()


def _mushroom(g, p, h, r, cap, stem, lean, flat=0.55, spots=None):
    top = p + lean + UP * h
    g.tube(stem, [p - UP * 0.01, p + lean * 0.4 + UP * h * 0.5, top], [r * 0.30, r * 0.20, r * 0.18], 8, 0.1, 9, 2)
    ax = (UP * h + lean * 0.8).normalized()
    s = ax.cross(V(0.2, 0.9, 0.1)).normalized()
    t = ax.cross(s)
    prof = [(0.16, -0.05), (0.62, -0.02), (0.92, -0.10), (1.0, -0.10), (0.97, 0.10), (0.78, 0.38), (0.45, 0.56), (0.0, 0.62)]
    n = 14
    vs, fs = [], []
    ph = g.u(0, 6)
    for a, b in prof[:-1]:
        for j in range(n):
            q = tau * j / n
            k = 1 + 0.06 * sin(3 * q + ph) * a
            vs.append(top + (s * cos(q) + t * sin(q)) * r * a * k + ax * r * (b * flat * 1.6 + 0.05 * sin(2 * q + ph) * a))
    vs.append(top + ax * r * 0.62 * flat * 1.6)
    for i in range(len(prof) - 2):
        for j in range(n):
            a, b = i * n + j, i * n + (j + 1) % n
            fs.append((a, b, b + n, a + n))
    e = (len(prof) - 2) * n
    fs += [(e + j, e + (j + 1) % n, len(vs) - 1) for j in range(n)] + [tuple(range(n))]
    g.put(cap, vs, fs)
    if spots:
        for i in range(11):
            q, a = i * 2.4, 0.15 + 0.7 * (i / 11) ** 0.5
            z = 0.62 * (1 - a * a) + 0.02
            g.blob(spots, top + (s * cos(q) + t * sin(q)) * r * a + ax * r * z * flat * 1.6, (r * 0.10, r * 0.10, r * 0.05), 6, 4, g.lumpy(3, 0.4, i), ax)


def mushrooms():
    g = Geo(60)
    g.blob(MOSS, (0, 0, 0), (0.24, 0.19, 0.030), 26, 8, g.lumpy(1.8, 0.16))
    for x, y, h, r in ((0.0, 0.0, 0.115, 0.060), (0.10, -0.04, 0.075, 0.042), (-0.09, 0.03, 0.090, 0.050), (0.055, 0.085, 0.060, 0.034), (-0.06, -0.085, 0.050, 0.030),
                       (0.155, 0.045, 0.042, 0.024), (-0.155, -0.03, 0.040, 0.023), (0.02, -0.12, 0.030, 0.018)):
        _mushroom(g, V(x, y, 0.012), h, r, "MAT_RvBread", "MAT_RvIvory", polar(g.u(0, tau), 0, h * 0.18), g.u(0.45, 0.7))
    for i in range(40):
        a = g.u(0, tau)
        g.grass(g.pick(GREEN, YOUNG), polar(a, 0, g.u(0.06, 0.21)) + UP * 0.01, a, g.u(0.04, 0.10), 0.005)
    for i in range(9):
        g.leaf8(DRY, polar(i * 2.4, 0, g.u(0.08, 0.2)) + UP * 0.032, polar(i * 1.7), UP, 0.06, 0.035, 0.3, 0.1)
    g.done(60)


# --- Mutants ------------------------------------------------------------------

def mutant_pitcher():
    """Planta gerra de mig metre llarg: sacs carnosos amb tapa i un que supura."""
    g = Geo(61)
    skin, lip = "MAT_RvLeafRed", "MAT_RvMeat"
    for i, (a, d, h, r) in enumerate(((0.3, 0.16, 0.78, 0.105), (2.3, 0.20, 0.58, 0.090), (4.2, 0.19, 0.66, 0.095), (1.3, 0.34, 0.36, 0.062), (5.3, 0.36, 0.32, 0.058), (3.3, 0.36, 0.40, 0.066))):
        o = polar(a)
        pts = [o * d * 0.25 - UP * 0.02, o * d * 1.15 + UP * h * 0.10, o * d * 1.4 + UP * h * 0.38, o * d * 1.25 + UP * h * 0.75, o * d * 1.3 + UP * h]
        g.tube(CACTUS if i % 2 else skin, pts, [r * 0.18, r * 0.62, r * 1.05, r * 0.72, r * 0.85], 14, 0.12, 6, 3, lambda b, t: 1 + 0.07 * cos(b * 7), False)
        n = (pts[-1] - pts[-2]).normalized()
        s = n.cross(V(0.13, 1, 0.07)).normalized()
        t = n.cross(s)
        rim = [pts[-1] + (s * cos(tau * j / 14) + t * sin(tau * j / 14)) * r * 0.90 for j in range(15)]
        g.tube(lip, rim, [r * 0.15] * 15, 6)
        g.blob("MAT_RvToxic" if i in (0, 3) else "MAT_FnShadow", pts[-1] + n * 0.006, (r * 0.78, r * 0.78, r * 0.05), 12, 4, None, n)
        back = pts[-1] + o * r * 0.86
        g.lobed(skin, back, UP * 0.9 - o * 0.7, o + UP * 0.4, ((0.0, 0.14), (0.25, 0.52), (0.6, 0.62), (0.9, 0.38), (1.08, 0.0), (0.9, -0.38), (0.6, -0.62), (0.25, -0.52), (0.0, -0.14)), r * 2.1, -0.18, 0.25, 0.05)
        for j in range(9):  # dents del llavi
            q = rim[j + 3 if j + 3 < 14 else j - 11]
            g.leaf(THORN, q, (pts[-1] - q) * 5 + n * 0.7, n, r * 0.42, r * 0.10, 0.3, 0)
    for i in range(18):
        a = i * 2.4
        g.blade(g.pick(DARK, GREEN, skin), [polar(a, 0, 0.05), polar(a, 0, 0.24) + UP * 0.17, polar(a, 0, 0.45) + UP * 0.13, polar(a, 0, 0.62) + UP * g.u(0.0, 0.08)], [0.05, 0.085, 0.055], UP, 0.08, 0.2)
    g.done(60)


def mutant_eyes():
    """Mata de tiges negres amb bulbs translúcids que fan llum."""
    g = Geo(62)
    g.blob("MAT_RvMeat", (0, 0, 0.05), (0.21, 0.19, 0.13), 24, 14, g.lumpy(2.2, 0.26))
    for i in range(13):
        a = i * 2.39996
        t = (i + 0.5) / 13
        h, d = g.u(0.62, 1.15) * (1 - 0.3 * t), 0.16 + 0.42 * t
        top = polar(a, 0, d) + UP * h
        g.tube(BROWN, [polar(a, 0, 0.08), polar(a, 0, d * 0.35) + UP * h * 0.45, polar(a, 0, d * 0.6) + UP * h * 1.02, polar(a, 0, d * 0.95) + UP * h * 1.10, top],
               [0.024, 0.016, 0.012, 0.010, 0.014], 7, 0.25, 9, 3)
        r = g.u(0.036, 0.062)
        ax = (polar(a, 0, 0.5) - UP).normalized()
        g.blob("MAT_RvToxic" if i % 3 != 2 else "MAT_RvFormalin", top + ax * r * 0.95, (r, r, r * 1.25), 12, 8, g.lumpy(2, 0.18, i), ax)
        for j in range(5):  # calze que l'aguanta
            b = tau * j / 5
            s = ax.cross(UP).normalized()
            o = s * cos(b) + ax.cross(s) * sin(b)
            q = top - ax * 0.008
            g.blade("MAT_RvLeafRed", [q, q + o * r * 1.0 + ax * r * 0.5, q + o * r * 1.12 + ax * r * 1.3, q + o * r * 0.75 + ax * r * 2.0], [r * 0.6, r * 0.75, r * 0.4], o, 0.1, -0.15)
        for j in range(6):
            q = polar(a, 0, d * 0.35 * j / 6 + 0.05) + UP * h * 0.45 * j / 6
            g.leaf(THORN, q, polar(j * 2.4) + UP * 0.4, UP, 0.045, 0.008, 0.3, 0)
    for i in range(11):
        a = i * 0.571 + 0.2
        l = g.u(0.35, 0.62)
        g.tube(BROWN, [polar(a, 0, 0.10) + UP * 0.05, polar(a, 0, l * 0.6) + UP * 0.03, polar(a + 0.35, 0, l) - UP * 0.004], [0.026, 0.015, 0.004], 6, 0.3, 9, 3)
    g.done(60)


def mutant_fan():
    """Girasol malaltís: disc carnós amb dents i pètals de cuir, vinclat pel pes."""
    g = Geo(63)
    stem = [V(0, 0, -0.02), V(0.05, 0.02, 0.6), V(-0.02, 0.0, 1.2), V(0.02, -0.12, 1.62), V(0.03, -0.34, 1.72)]
    g.tube(CACTUS, stem, [0.050, 0.038, 0.034, 0.030, 0.045], 10, 0.18, 6, 4, lambda a, t: 1 + 0.08 * cos(a * 5), False)
    c, n = V(0.03, -0.36, 1.71), V(0.05, -1, -0.28).normalized()
    s = n.cross(UP).normalized()
    t = n.cross(s)
    g.blob("MAT_RvMeat", c, (0.17, 0.17, 0.055), 20, 8, g.lumpy(3, 0.16), n)
    for ring_, (k, l, w, m) in enumerate(((17, 0.25, 0.085, "MAT_RvLeafRed"), (17, 0.21, 0.07, YELLOW), (13, 0.12, 0.022, THORN))):
        for j in range(k):
            a = tau * (j + 0.5 * ring_) / k + g.u(-0.06, 0.06)
            o = s * cos(a) + t * sin(a)
            b = c + o * (0.135 if ring_ < 2 else 0.10) + n * (0.012 * ring_ + (0.02 if ring_ == 2 else 0))
            q = l * g.u(0.8, 1.15)
            lift = (0.05, 0.22, 1.0)[ring_]
            g.blade(m, [b, b + o * q * 0.35 + n * q * 0.25 * lift, b + o * q * 0.72 + n * q * 0.45 * lift, b + o * q * (1.0 if ring_ < 2 else 0.35) + n * q * lift * 0.8 - UP * q * 0.12], [w * 0.7, w, w * 0.7], n, 0.10, 0.18)
    for j in range(46):
        r, a = 0.145 * ((j + 0.5) / 46) ** 0.5, j * 2.39996
        h = 0.055 * (1 - (r / 0.17) ** 2) ** 0.5
        g.blob("MAT_RvToxic" if j % 5 == 0 else "MAT_FnShadow", c + (s * cos(a) + t * sin(a)) * r + n * h, 0.0095, 6, 4)
    outline = ((0.0, 0.08), (0.08, 0.36), (0.34, 0.44), (0.66, 0.28), (1.0, 0.0), (0.66, -0.28), (0.34, -0.44), (0.08, -0.36), (0.0, -0.08))
    for i in range(9):
        z = 0.25 + 0.14 * i
        a = i * 2.39996 + 1.0
        p = V(0.03, 0, z)
        e = p + polar(a, 0.5, 0.17)
        g.tube(CACTUS, [p, e], [0.010, 0.007], 5)
        g.lobed(g.pick(GREEN, DARK, "MAT_RvLeafRed"), e, polar(a) - UP * 0.25, UP, outline, 0.34 * (1.1 - 0.05 * i), 0.15, 0.45)
    g.done(60)


# --- Arrels, soques i roques --------------------------------------------------

def surface_roots():
    g = Geo(64)
    for i in range(8):
        a = -0.95 + 0.27 * i + g.u(-0.12, 0.12)
        p, l, pts = V(-0.95 + g.u(-0.1, 0.1), -0.35 + 0.1 * i, 0.02), g.u(1.3, 2.1), []
        k = 9
        for j in range(k + 1):
            t = j / k
            hump = 0.10 * max(0.0, sin(t * pi * 2.2 + i)) * (1 - t) + 0.025 * (1 - t) - 0.03 * t
            pts.append(p + polar(a, 0, l * t) + UP * hump + polar(a + pi / 2, 0, 0.13 * sin(t * 5 + i * 1.7) * t))
        r = g.u(0.050, 0.085)
        g.tube(BROWN, pts, [r * (1 - 0.82 * j / k) for j in range(k + 1)], 8, 0.35, 8, 2)
        for f in (3, 5, 7):
            b = a + g.u(0.5, 1.0) * (1 if f % 4 == 1 else -1)
            q = pts[f]
            g.tube(BROWN, [q, q + polar(b, 0, 0.18) + UP * 0.01, q + polar(b + 0.3, 0, 0.42) - UP * (q.z + 0.012)], [r * 0.42, r * 0.28, 0.006], 6, 0.3, 9, 2)
    for i in range(26):
        g.blob(MOSS if i % 2 else SOIL, V(g.u(-0.9, 0.6), g.u(-0.5, 0.6), 0), (g.u(0.05, 0.12), g.u(0.04, 0.10), g.u(0.012, 0.03)), 8, 4, g.lumpy(2.5, 0.5, i))
    g.done(60)


def _cut_face(g, c, n, r, squash=1.0):
    """Cara serrada amb anells de creixement en relleu."""
    s = n.cross(V(0.1, 0.2, 0.97)).normalized() if abs(n.z) < 0.9 else V(1, 0, 0)
    t = n.cross(s)
    k = 20
    prof = [(1.0, 0.0), (0.98, 0.006), (0.80, 0.008), (0.78, 0.004), (0.60, 0.007), (0.58, 0.003), (0.38, 0.006), (0.36, 0.002), (0.16, 0.005)]
    vs = [c + (s * cos(tau * j / k) + t * sin(tau * j / k)) * r * a * (1 + 0.05 * sin(3 * tau * j / k)) + n * b for a, b in prof for j in range(k)] + [c + n * 0.003]
    fs = [(i * k + j, i * k + (j + 1) % k, (i + 1) * k + (j + 1) % k, (i + 1) * k + j) for i in range(len(prof) - 1) for j in range(k)]
    e = (len(prof) - 1) * k
    fs += [(e + j, e + (j + 1) % k, len(vs) - 1) for j in range(k)]
    g.put("MAT_FnPine", vs, fs)


def stump():
    g = Geo(65)

    def ribs(a, t):
        f = max(0, 1 - t * 1.5)
        return 1 + 0.05 * sin(a * 9) + f * f * 0.75 * (0.6 + 0.5 * sin(a * 6 + 1))
    g.tube(BROWN, [(0.02, 0, -0.02), (0.02, 0, 0.12), (0.02, 0, 0.26), (0.02, 0, 0.40), (0.02, 0, 0.43)], [0.27, 0.265, 0.25, 0.245, 0.235], 26, 0.22, 7, 2, ribs, False)
    _cut_face(g, V(0.02, 0, 0.433), UP, 0.222)
    for i in range(16):  # estelles de la destral
        a = 1.7 + g.u(-0.5, 0.5)
        g.leaf("MAT_FnPine", V(0.02, 0, 0.42) + polar(a, 0, g.u(0.17, 0.22)), UP + g.dir() * 0.25, polar(a), g.u(0.05, 0.12), 0.022, 0.4, 0)
    for i in range(15):
        a = g.u(3.4, 5.6)
        g.blob(MOSS, polar(a, 0, 0.27 + 0.10 * g.rng.random()) + UP * g.u(0.0, 0.22), (0.075, 0.07, 0.05), 11, 7, g.lumpy(2.2, 0.25, i))
    for z, a, r in ((0.16, -0.75, 0.085), (0.23, -0.42, 0.065), (0.30, -0.80, 0.055)):  # bolets de soca
        c = polar(a, 0, 0.245) + UP * z
        g.blob("MAT_RvBread", c, (r, r, r * 0.24), 12, 5, g.lumpy(2, 0.2))
        g.blob("MAT_RvIvory", c - UP * r * 0.09, (r * 0.93, r * 0.93, r * 0.20), 12, 5, g.lumpy(2, 0.2))
    for i in range(6):  # rebrot
        e = V(-0.20, 0.10, 0.42) + g.dir() * 0.07 + UP * 0.20
        g.tube(YOUNG, [V(-0.19, 0.10, 0.36), e], [0.004, 0.002], 4)
        for j in range(5):
            g.leaf8(g.pick(YOUNG, GREEN), V(-0.19, 0.10, 0.36).lerp(e, 0.3 + 0.17 * j), polar(j * 2.4) + UP * 0.4, UP, 0.07, 0.035)
    g.done(60)


def fallen_log():
    g = Geo(66)
    pts = [V(-1.35, 0.02, 0.21), V(-0.7, -0.03, 0.205), V(0.1, 0.03, 0.195), V(0.85, 0.0, 0.185), V(1.35, -0.05, 0.20)]
    g.tube(BROWN, pts, [0.215, 0.205, 0.19, 0.175, 0.15], 18, 0.20, 5, 4, lambda a, t: 1 + 0.045 * sin(a * 8 + t * 6), False)
    _cut_face(g, V(-1.352, 0.02, 0.21), V(-1, 0.03, 0), 0.195)
    for i in range(22):  # l'altre cap, esqueixat
        a = tau * i / 22
        r = 0.135 * g.u(0.3, 1.0)
        p = V(1.30, -0.05 + cos(a) * r, 0.20 + sin(a) * r)
        g.leaf(g.pick("MAT_FnPine", BARK), p, V(1, cos(a) * 0.12, sin(a) * 0.12), V(0, cos(a), sin(a)), g.u(0.13, 0.34), 0.055, 0.4, 0)
    for x, a, l, r in ((-0.55, 1.1, 0.42, 0.055), (0.35, 2.3, 0.30, 0.042), (0.75, 0.5, 0.55, 0.036)):  # branques trencades
        b = V(x, cos(a) * 0.12, 0.20 + sin(a) * 0.12)
        o = V(0.45, cos(a), sin(a)).normalized()
        g.tube(BROWN, [b, b + o * l * 0.5, b + o * l + V(0.05, 0, 0.03)], [r, r * 0.75, r * 0.55], 8, 0.25, 8, 2)
        for j in range(3):
            g.leaf("MAT_FnPine", b + o * l, o + g.dir() * 0.25, UP, 0.09, 0.03, 0.4, 0)
    for i in range(46):  # molsa per sobre
        x = g.u(-1.2, 1.1)
        a = pi / 2 + g.u(-0.95, 0.95)
        r = 0.195 - 0.018 * (x + 1.35)
        g.blob(MOSS, V(x, cos(a) * r, 0.20 + sin(a) * r), (g.u(0.07, 0.15), g.u(0.05, 0.10), g.u(0.022, 0.045)), 9, 5, g.lumpy(2.5, 0.55, i), V(0, cos(a), sin(a)))
    for i in range(7):
        _mushroom(g, V(-0.35 + 0.09 * i + g.u(-0.03, 0.03), -0.13 + g.u(-0.03, 0.03), 0.335), g.u(0.035, 0.07), g.u(0.016, 0.030), "MAT_RvBread", "MAT_RvIvory", V(0, -0.02, 0))
    for i in range(40):
        s = g.pick(-1, 1)
        g.grass(g.pick(GREEN, YOUNG, STRAW), V(g.u(-1.2, 1.2), s * g.u(0.17, 0.24), 0), s * pi / 2 + g.u(-0.7, 0.7), g.u(0.10, 0.24), 0.007, segs=3)
    g.done(60)


def rocks_small():
    g = Geo(67)
    for x, y, r in ((0, 0, 0.21), (0.27, 0.10, 0.13), (-0.25, 0.08, 0.15), (0.12, -0.24, 0.10), (-0.17, -0.20, 0.085), (0.36, -0.12, 0.07), (-0.40, -0.08, 0.06), (0.05, 0.30, 0.08), (0.24, -0.33, 0.045), (-0.30, 0.30, 0.05)):
        g.rock((x, y, 0), (r * g.u(0.9, 1.25), r * g.u(0.8, 1.05), r * g.u(0.65, 0.95)), 14, 14, 9)
    for i in range(14):
        a = g.u(0, tau)
        g.blob(ROCK, polar(a, 0, g.u(0.3, 0.5)) + UP * 0.008, (g.u(0.012, 0.025),) * 3, 6, 4, g.lumpy(2, 0.6, i))
    for i in range(46):
        a = g.u(0, tau)
        g.grass(g.pick(GREEN, STRAW, OLIVE), polar(a, 0, g.u(0.16, 0.36)), a, g.u(0.08, 0.2), 0.006, segs=3)
    g.done(28)


def rock_big():
    g = Geo(68)
    g.rock((0, 0, 0), (0.92, 0.70, 0.78), 26, 34, 20, rough=0.035)
    g.rock((0.85, -0.25, 0), (0.36, 0.30, 0.27), 16, 18, 11)
    g.rock((-0.72, -0.42, 0), (0.26, 0.22, 0.20), 16, 16, 10)
    for i in range(22):
        a = g.u(0.4, 2.8)
        g.blob(MOSS, V(cos(a) * 0.80, sin(a) * 0.62, 0), (0.13, 0.11, g.u(0.05, 0.15)), 11, 7, g.lumpy(2.2, 0.25, i))
    for i in range(60):
        a = g.u(0, tau)
        g.grass(g.pick(GREEN, STRAW, OLIVE), V(cos(a) * g.u(0.86, 1.05), sin(a) * g.u(0.68, 0.85), 0), a, g.u(0.12, 0.32), 0.008, segs=3)
    g.done(26)


def rock_slabs():
    """Lloses de calcària estratificada, com les de les rambles."""
    g = Geo(69)
    z = 0.0
    for i, (rx, ry, h, dx, dy, rot) in enumerate(((0.98, 0.68, 0.15, 0, 0, 0.1), (0.90, 0.56, 0.17, 0.05, 0.11, -0.15), (0.80, 0.42, 0.12, -0.10, 0.20, 0.3), (0.52, 0.27, 0.16, -0.24, 0.27, -0.4))):
        cuts = [(tau * k / 9 + g.u(-0.25, 0.25) + rot, g.u(0.74, 1.0)) for k in range(9)]

        def rad(a, k=1.0):
            return min(q / max(0.2, cos(a - b)) for b, q in cuts if cos(a - b) > 0.2) * k
        n = 30
        rows = [(0.93, 0.0), (1.0, 0.12), (0.985, 0.42), (1.01, 0.62), (0.99, 0.88), (0.94, 1.0)]
        vs = []
        for k, f in rows:
            for j in range(n):
                a = tau * j / n
                r = rad(a) * k * (1 + 0.03 * sin(a * 7 + i + f * 5))
                vs.append(V(dx + cos(a) * r * rx, dy + sin(a) * r * ry, z + f * h + 0.05 * cos(a) * h * 2 * f))
        vs.append(V(dx, dy, z + h * 1.06))
        fs = [(r * n + j, r * n + (j + 1) % n, (r + 1) * n + (j + 1) % n, (r + 1) * n + j) for r in range(5) for j in range(n)]
        fs += [(5 * n + j, 5 * n + (j + 1) % n, len(vs) - 1) for j in range(n)] + [tuple(range(n))]
        g.put(ROCK, vs, fs)
        z += h * 0.90
    g.rock((-1.02, -0.30, 0), (0.20, 0.16, 0.12), 14, 14, 9)
    g.rock((0.75, -0.62, 0), (0.25, 0.17, 0.10), 14, 14, 9)
    for i in range(70):
        a = g.u(0, tau)
        g.grass(g.pick(STRAW, OLIVE, YOUNG), V(cos(a) * 0.95, sin(a) * 0.66, 0), a, g.u(0.08, 0.22), 0.007, segs=3)
    g.done(28)


ASSETS = {
    "RV_PricklyPearBig": (lambda: _opuntia(39, 3, 3, 0.44, 0.85), "Figuera de moro gran amb figues", "terra", ["exterior", "camp", "rambla", "ruïnes"]),
    "RV_PricklyPearSmall": (lambda: _opuntia(38, 3, 2, 0.27, 0.6), "Figuera de moro petita", "terra", ["exterior", "camp", "platja", "jardí"]),
    "RV_Agave": (agave, "Atzavara amb dos fills al peu", "terra", ["exterior", "camp", "platja", "jardí"]),
    "RV_AgaveBloom": (agave_bloom, "Atzavara que s'asseca, amb el pal florit de quatre metres", "terra", ["exterior", "camp", "platja", "carretera"]),
    "RV_Aloe": (aloe, "Mata d'àloe amb dues espigues taronges", "terra", ["exterior", "jardí", "pati"]),
    "RV_PottedCacti": (potted_cacti, "Test de terrissa amb tres cactus", "sobretaula", ["interior", "casa", "balcó", "pati"]),
    "RV_Oleander": (oleander, "Baladre florit de rosa", "terra", ["exterior", "carretera", "jardí", "rambla"]),
    "RV_Bougainvillea": (bougainvillea, "Buguenvíl·lia de paret (base a z = 0)", "paret", ["exterior", "façana", "pati", "jardí"]),
    "RV_GrapeVine": (grape_vine, "Parra emparrada sobre pals i filferro, amb raïm", "terra", ["exterior", "camp", "hort"]),
    "RV_IvyWallWide": (lambda: ivy_wall(46, 1.9, 2.5, 1, 0.35, 730), "Heura de paret, tram ample (base a z = 0)", "paret", ["exterior", "façana", "ruïnes", "jardí"]),
    "RV_IvyWallNarrow": (lambda: ivy_wall(47, 0.8, 3.0, 1, 0.55, 560), "Heura de paret, tram estret i alt (base a z = 0)", "paret", ["exterior", "façana", "ruïnes"]),
    "RV_IvyHangingWide": (lambda: ivy_hanging(50, 1.6, 1.5, 17), "Heura que penja d'una cornisa o balcó", "sostre", ["exterior", "façana", "ruïnes", "interior"]),
    "RV_IvyHangingStrand": (lambda: ivy_hanging(70, 0.45, 2.1, 5), "Manat estret d'heura penjant", "sostre", ["ruïnes", "interior", "catacumbes", "exterior"]),
    "RV_Rosemary": (rosemary, "Mata de romaní florit", "terra", ["exterior", "camp", "jardí", "hort"]),
    "RV_Thyme": (thyme, "Mata baixa de farigola", "terra", ["exterior", "camp", "jardí"]),
    "RV_Esparto": (esparto, "Mata d'espart amb espigues", "terra", ["exterior", "camp", "rambla", "platja"]),
    "RV_ReedsClump": (lambda: reeds(54, 0.9, 32, 0.25), "Canyís de rambla amb plomalls", "terra", ["exterior", "rambla", "clavegueram", "platja"]),
    "RV_ReedsDry": (lambda: reeds(71, 1.5, 26, 0.95), "Tram de canyís sec", "terra", ["exterior", "rambla", "camp"]),
    "RV_ThistlesDry": (thistles, "Cards secs", "terra", ["exterior", "camp", "ruïnes", "carretera"]),
    "RV_CrackWeeds": (crack_weeds, "Males herbes en línia, per a una esquerda del paviment", "terra", ["exterior", "carrer", "ruïnes", "interior"]),
    "RV_Poppies": (lambda: _meadow(57, 0.42, poppies), "Clap de roselles amb herba", "terra", ["exterior", "camp", "cementiri"]),
    "RV_Daisies": (lambda: _meadow(58, 0.34, daisies), "Clap de margarides amb herba", "terra", ["exterior", "camp", "jardí", "cementiri"]),
    "RV_Fern": (fern, "Falguera amb brots enrotllats", "terra", ["catacumbes", "clavegueram", "jardí", "interior"]),
    "RV_Mushrooms": (mushrooms, "Colla de bolets sobre molsa", "terra", ["catacumbes", "clavegueram", "bosc", "interior"]),
    "RV_MutantPitcher": (mutant_pitcher, "Planta mutant de gerres carnoses amb dents", "terra", ["clavegueram", "búnquer", "ruïnes", "laboratori"]),
    "RV_MutantGlowBulbs": (mutant_eyes, "Planta mutant de bulbs que fan llum", "terra", ["clavegueram", "búnquer", "catacumbes", "laboratori"]),
    "RV_MutantSunflower": (mutant_fan, "Girasol mutant de disc carnós", "terra", ["exterior", "camp", "laboratori", "hort"]),
    "RV_SurfaceRoots": (surface_roots, "Arrels que surten de terra (el tronc quedaria a l'esquerra)", "terra", ["exterior", "ruïnes", "catacumbes", "carrer"]),
    "RV_TreeStump": (stump, "Soca serrada amb molsa, bolets i un rebrot", "terra", ["exterior", "camp", "bosc", "jardí"]),
    "RV_FallenLogMossy": (fallen_log, "Tronc caigut amb molsa i bolets", "terra", ["exterior", "bosc", "rambla", "camp"]),
    "RV_RocksSmall": (rocks_small, "Grup de pedres petites amb herba", "terra", ["exterior", "camp", "rambla", "platja"]),
    "RV_RockBig": (rock_big, "Roca gran amb dues de petites", "terra", ["exterior", "camp", "rambla", "platja"]),
    "RV_RockSlabs": (rock_slabs, "Lloses de pedra estratificada", "terra", ["exterior", "rambla", "platja", "camp"]),
}
