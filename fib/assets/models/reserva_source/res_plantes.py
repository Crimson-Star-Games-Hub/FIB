"""Arbres de l'horta de Múrcia. Els ajudants són a `res_plantes_lib.py`."""
from math import cos, pi, sin, tau

from mathutils import Vector

from res_plantes_lib import (BARK, BROWN, DARK, DRY, GREEN, GREYWOOD, OLIVE, PINK, STRAW, UP, WHITE, YOUNG, Geo, V, crown, frond, leaf_mix,
                             polar, roots, trunk)

FAMILY = "natura"
ORANGE, LEMON = "MAT_RvFruitOrange", "MAT_FnLemon"


# --- Palmeres -----------------------------------------------------------------

def _palm_stem(g, pts, radii, scars, size, broken=0.0):
    """Estípit amb les bases de les fulles velles en espiral."""
    from pilot_car import catmull
    trunk(g, BROWN, pts, radii, 12, 0.10, 6.0, 4, 0.30, 7)
    path = catmull([Vector(q) for q in pts], 12)
    n = len(path) - 1
    for i in range(scars):
        t = (i + 0.5) / scars
        f = t * n
        k = min(int(f), n - 1)
        q = path[k].lerp(path[k + 1], f - k)
        r = radii[0] + (radii[-1] - radii[0]) * t
        a = i * 2.39996
        o = polar(a)
        if g.rng.random() < broken:
            continue
        g.leaf8(BARK if i % 3 else BROWN, q + o * r * 0.86 - UP * size * 0.3, UP * 1.0 + o * g.u(0.35, 0.6), o, size * g.u(0.8, 1.2), size * 0.95, -0.12, -0.15)
    return path[-1]


def palm_tall():
    g = Geo(11)
    top = _palm_stem(g, [(0, 0, -0.05), (0.05, 0, 1.6), (0.22, 0.03, 3.6), (0.30, 0.05, 5.4), (0.28, 0.05, 6.4)], [0.23, 0.18, 0.165, 0.165, 0.20], 230, 0.17, 0.06)
    for i in range(30):
        t = i / 29
        frond(g, top + UP * (0.05 + 0.25 * t) + polar(i * 2.4, 0, 0.10), i * 2.39996, 0.05 + 1.25 * t, 2.7 * g.u(0.88, 1.08), 1.25 - 0.35 * t, 26, 0.44, 0.042, (GREEN, OLIVE, OLIVE, GREEN, YOUNG))
    for i in range(9):  # faldó de fulles seques
        frond(g, top - UP * g.u(0.0, 0.25) + polar(i * 0.7, 0, 0.13), i * 0.7 + g.u(-0.2, 0.2), -0.75 - g.u(0, 0.4), 1.9 * g.u(0.8, 1.1), 0.55, 13, 0.34, 0.034, (DRY, STRAW), DRY, vee=0.1, steps=5)
    for i in range(5):  # raïms de dàtils
        a = i * 1.26 + 0.5
        p = top + UP * 0.12
        e = p + polar(a, 0.15, 0.62) - UP * 0.10
        g.tube(ORANGE, [p, p + polar(a, 0.6, 0.38), e, e - UP * 0.18 + polar(a, 0, 0.08)], [0.016, 0.014, 0.011, 0.006], 4, smooth=2)
        for _ in range(26):
            q = e + Vector((g.u(-0.13, 0.13), g.u(-0.13, 0.13), g.u(-0.50, 0.02)))
            g.blob(ORANGE, q, (0.020, 0.020, 0.030), 5, 3)
    g.done()


def palm_young():
    g = Geo(12)
    top = _palm_stem(g, [(0, 0, -0.05), (0, 0, 0.3), (0.02, 0, 0.65)], [0.27, 0.25, 0.21], 64, 0.24)
    for i in range(30):
        t = i / 29
        frond(g, top + UP * (-0.1 + 0.2 * t) + polar(i * 2.4, 0, 0.12), i * 2.39996, 0.15 + 1.25 * t, 2.1 * g.u(0.85, 1.1), 1.0 - 0.3 * t, 26, 0.38, 0.036, (GREEN, YOUNG, GREEN, OLIVE))
    for i in range(6):
        frond(g, top - UP * 0.18 + polar(i * 1.1, 0, 0.2), i * 1.1, -0.15, 1.5, 0.75, 14, 0.3, 0.032, (DRY, STRAW), DRY, vee=0.05, steps=5)
    g.done()


def palm_dead():
    g = Geo(13)
    top = _palm_stem(g, [(0, 0, -0.05), (-0.06, 0, 1.4), (-0.05, 0.05, 3.0), (0.16, 0.08, 4.6), (0.42, 0.08, 5.5)], [0.24, 0.185, 0.17, 0.155, 0.13], 200, 0.17, 0.28)
    axis = V(0.32, 0, 1).normalized()
    for i in range(16):  # cor podrit i raquis pelats
        a = i * 2.4
        o = polar(a)
        l = g.u(0.35, 1.25)
        g.tube(DRY, [top - axis * 0.12 + o * 0.09, top + axis * 0.12 + o * 0.17, top + axis * (0.16 + 0.25 * l) + o * (0.18 + 0.42 * l), top + o * (0.2 + 0.72 * l) + UP * g.u(-0.35, 0.3) * l],
               [0.030, 0.022, 0.013, 0.005], 4, smooth=2)
    for i in range(5):
        a = i * 1.3 + 0.4
        frond(g, top - axis * 0.12 + polar(a, 0, 0.10), a, -1.15, 1.6 * g.u(0.7, 1.1), 0.3, 11, 0.30, 0.030, (DRY, STRAW), DRY, vee=0.0, steps=5)
    g.done()


# --- Fruiters -----------------------------------------------------------------

def _fruit(g, clumps, centre, mat, n, r, long=1.0, reach=0.38):
    for _ in range(n):
        c = g.rng.choice(clumps)
        away = (c - V(centre)).normalized()
        o = (away + g.dir() * 0.9)
        p = c + o.normalized() * reach * g.u(0.85, 1.1) - UP * 0.08
        k = g.u(0.85, 1.12)
        ax = (UP + g.dir() * 0.4).normalized()
        g.blob(mat, p, (r * k, r * k, r * k * long), 8, 5, (lambda d: 1 + (0.18 if abs(d.z) > 0.95 else 0)) if long > 1.1 else None, ax)
        g.tube(YOUNG, [p + ax * r * k * long * 0.9, p + ax * r * 1.5 + UP * r, p + (c - p) * 0.4 + UP * r * 1.6], [0.004, 0.004, 0.003], 3)


def orange_tree():
    g = Geo(21)
    trunk(g, BARK, [(0, 0, -0.05), (0.03, 0.01, 0.35), (-0.02, 0.0, 0.75), (0.02, 0.0, 1.05)], [0.115, 0.092, 0.088, 0.105])
    c = (0.02, 0, 2.05)
    cl = crown(g, (0.02, 0, 1.02), c, (1.12, 1.08, 0.98), BARK, leaf_mix(0.135, 0.068, ((GREEN, 5), ("MAT_FnLeaf", 4), (YOUNG, 2), (DARK, 2))), 40, 50, 0.40, 5, 0.062, -0.62)
    _fruit(g, cl, c, ORANGE, 34, 0.046)
    for i in range(3):
        a = g.u(0, tau)
        g.blob(ORANGE, polar(a, 0, g.u(0.5, 1.1)) + UP * 0.038, 0.042, 8, 5)
    g.done()


def lemon_tree():
    g = Geo(22)
    trunk(g, BARK, [(0, 0, -0.05), (-0.05, 0.02, 0.28), (0.02, 0.0, 0.55), (0.09, 0.0, 0.80)], [0.10, 0.078, 0.072, 0.082])
    trunk(g, BARK, [(-0.03, 0.02, 0.18), (-0.16, 0.05, 0.48), (-0.24, 0.05, 0.95)], [0.060, 0.050, 0.036], 8, smooth=3, flare=0)
    c = (0.02, 0.0, 1.72)
    cl = crown(g, (0.08, 0, 0.78), c, (0.98, 0.92, 1.08), BARK, leaf_mix(0.135, 0.072, ((YOUNG, 5), ("MAT_FnLeaf", 5), (GREEN, 3))), 32, 54, 0.38, 6, 0.045, -0.5, dark=6)
    _fruit(g, cl, c, LEMON, 42, 0.037, 1.35)
    g.done()


def almond_tree():
    """Ametller florit: branques negres quasi sense fulla, plenes de flor."""
    g = Geo(23)
    trunk(g, BROWN, [(0, 0, -0.05), (0.08, 0.02, 0.4), (0.03, -0.03, 0.85), (0.13, 0, 1.25)], [0.15, 0.115, 0.105, 0.12], rough=0.35)
    c = (0.12, 0, 2.55)

    def bloom(g, p, d, n):
        k = g.rng.random()
        if k < 0.88:
            g.flower(WHITE if k < 0.42 else "MAT_RvFlowerBlush" if k < 0.84 else PINK, p, d + n * 0.4, g.u(0.060, 0.085), 3, None, 0.3, 1.0)
        else:
            g.leaf(YOUNG, p, d, n, 0.07, 0.022)
    cl = crown(g, (0.12, 0, 1.2), c, (1.45, 1.4, 1.15), BROWN, bloom, 44, 21, 0.36, 6, 0.080, -0.35, dark=0, twig=0.016)
    for q in cl:
        for _ in range(2):
            g.twig(BROWN, q, q + (g.dir() + UP * 0.6 + (q - V(c)).normalized()) * 0.27, 0.007, 0.002, 0.03, 3, 2)
    g.done()


def olive_old():
    """Olivera centenària: soca retorçada, oberta en dos cossos i amb forats."""
    g = Geo(24)

    def ribs(a, t):
        foot = max(0, 1 - t * 2.4)
        return 1 + 0.18 * sin(a * 4 + t * 7) + 0.10 * sin(a * 7 - t * 9) + foot ** 2 * 0.42 * (1 + 0.6 * sin(a * 5 + 1))
    g.tube(GREYWOOD, [(0, 0, -0.05), (-0.03, 0, 0.28), (-0.14, 0.03, 0.70), (-0.38, 0.03, 1.10), (-0.52, 0.0, 1.50)], [0.33, 0.29, 0.24, 0.185, 0.145], 22, 0.30, 3.5, 3, ribs, False)
    g.tube(GREYWOOD, [(0.10, 0.02, 0.10), (0.16, 0.0, 0.45), (0.13, -0.08, 0.80), (0.28, -0.04, 1.15), (0.50, 0.02, 1.45)], [0.22, 0.20, 0.165, 0.135, 0.11], 18, 0.30, 3.5, 3, ribs, False)
    for a, z, k in ((-1.9, 0.62, 0.06), (0.8, 0.42, 0.05), (2.7, 0.9, 0.05)):  # nusos
        g.blob(GREYWOOD, (-0.10 + cos(a) * 0.23, sin(a) * 0.23, z), (k * 1.7, k * 1.5, k * 2), 9, 6, g.lumpy(3, 0.5))
    lf = leaf_mix(0.165, 0.046, ((OLIVE, 7), ("MAT_RvLeafSilver", 4), (GREEN, 2)), droop=0.05)
    crown(g, (-0.52, 0, 1.45), (-0.62, 0, 2.35), (1.05, 1.15, 0.72), GREYWOOD, lf, 24, 58, 0.36, 4, 0.085, -0.45, dark=4, dark_size=0.18, dark_mat=OLIVE)
    crown(g, (0.50, 0.02, 1.40), (0.72, 0, 2.15), (0.95, 1.05, 0.66), GREYWOOD, lf, 20, 58, 0.35, 4, 0.070, -0.45, dark=4, dark_size=0.18, dark_mat=OLIVE)
    g.done()


FIG = ((0.0, 0.05), (0.10, 0.20), (0.02, 0.46), (0.36, 0.42), (0.40, 0.26), (0.70, 0.40), (0.72, 0.16), (1.0, 0.0),
       (0.72, -0.16), (0.70, -0.40), (0.40, -0.26), (0.36, -0.42), (0.02, -0.46), (0.10, -0.20), (0.0, -0.05))


def fig_tree():
    g = Geo(25)
    for i, (a, r) in enumerate(((0.3, 0.095), (2.2, 0.085), (4.2, 0.09))):  # diversos peus grisos
        o = polar(a)
        trunk(g, GREYWOOD, [o * 0.07 - UP * 0.05, o * 0.14 + UP * 0.35, o * 0.34 + UP * 0.8, o * 0.55 + UP * 1.25], [r, r * 0.8, r * 0.7, r * 0.55], 9, 0.14, flare=0.5)

    def big(g, p, d, n):
        s = g.u(0.17, 0.26)
        g.lobed(g.pick(GREEN, "MAT_FnLeaf", "MAT_FnLeaf", YOUNG), p, d - UP * 0.35, n + UP * 0.5, FIG if g.rng.random() < 0.55 else FIG_SMALL, s, 0.12, 0.3)
    c = (0, 0, 1.95)
    cl = []
    for i, a in enumerate((0.3, 2.2, 4.2)):
        o = polar(a)
        cl += crown(g, o * 0.55 + UP * 1.2, V(c) + o * 0.55 - UP * 0.1, (0.95, 0.95, 0.80), GREYWOOD, big, 11, 12, 0.34, 3, 0.048, -0.55, dark=4, dark_size=0.26, twig=0.018)
    for _ in range(22):
        q = g.rng.choice(cl) + g.dir() * 0.28
        g.blob("MAT_FnAubergine", q, (0.024, 0.024, 0.032), 7, 5, lambda d: 1 - 0.25 * max(0, d.z))
    g.done()


FIG_SMALL = ((0.0, 0.06), (0.05, 0.36), (0.45, 0.30), (0.62, 0.38), (1.0, 0.0), (0.62, -0.38), (0.45, -0.30), (0.05, -0.36), (0.0, -0.06))


def carob_tree():
    """Garrofer: copa ampla i baixa, fulla composta fosca i garrofes penjant."""
    g = Geo(26)
    trunk(g, BROWN, [(0, 0, -0.05), (-0.05, 0.03, 0.4), (0.06, 0, 0.8), (0.0, 0, 1.15)], [0.27, 0.22, 0.19, 0.20], 16, 0.38, 3.5, flare=0.75)

    def compound(g, p, d, n):
        d = d.normalized()
        s = d.cross(n)
        s = s.normalized() if s.length > 0.05 else Vector((1, 0, 0))
        m = g.pick(GREEN, DARK, "MAT_FnLeaf", GREEN)
        g.leaf(m, p + d * 0.15, d, n, 0.115, 0.080, 0.15, 0.1)
        for i in range(2):
            q = p + d * 0.085 * (i + 0.4)
            for k in (-1, 1):
                g.leaf(m, q, s * k + d * 0.35, n, 0.115, 0.082, 0.15, 0.1)
    c = (0, 0, 2.15)
    cl = crown(g, (0, 0, 1.1), c, (1.75, 1.65, 0.95), BROWN, compound, 38, 13, 0.44, 6, 0.11, -0.5, dark=5, dark_size=0.20, twig=0.018)
    for _ in range(46):
        q = g.rng.choice(cl) + g.dir() * 0.36
        a = g.u(0, tau)
        g.blade("MAT_FnBakelite" if g.rng.random() < 0.6 else "MAT_RvBarkBrown", [q, q - UP * 0.07 + polar(a, 0, 0.012), q - UP * 0.14 + polar(a, 0, 0.035), q - UP * 0.19 + polar(a, 0, 0.07)], [0.018, 0.024, 0.022], polar(a), 0.2, 0.0)
    g.done()


# --- Arbres alts --------------------------------------------------------------

def _cypress(seed, h, r, tufts, lean=0.0):
    g = Geo(seed)
    trunk(g, BROWN, [(0, 0, -0.05), (0.01, 0, 0.35), (lean * 0.3, 0, h * 0.4), (lean, 0, h * 0.86)], [r * 0.30, r * 0.22, r * 0.16, 0.015], 10, 0.15, flare=0.12)

    def prof(t):
        return r * min(1.0, (t * 5.5 + 0.25)) * (1 - t ** 2.3) ** 0.75

    def axis(t):
        return V(lean * t * t, 0, 0.30 + (h - 0.30) * t)
    lump = g.lumpy(2.2, 0.28)
    # Cor fosc: es veu entre els flocs i evita que l'arbre sigui transparent.
    ts = [0.0, 0.05, 0.15, 0.3, 0.45, 0.6, 0.75, 0.88, 0.96]
    g.tube(DARK, [axis(t) for t in ts], [max(0.01, prof(t) * 0.70) for t in ts], 9, 0.25, 3.0)
    for i in range(tufts):
        t = (i / tufts) ** 1.12
        a = i * 2.39996 + g.u(-0.3, 0.3)
        o = polar(a)
        p = axis(t) + o * prof(t) * lump(Vector((cos(a), sin(a), t * h * 0.8))) * g.u(0.78, 1.0) - UP * 0.08
        d = UP * 1.0 + o * g.u(0.12, 0.42) + g.dir() * 0.15
        g.leaf(g.pick(GREEN, GREEN, DARK, OLIVE, "MAT_FnLeaf"), p, d, o, g.u(0.17, 0.30), g.u(0.050, 0.085), -0.3, 0.05)
    g.done()


def eucalyptus():
    """Eucaliptus alt: escorça que es pela a tires i fulla de falç que penja."""
    g = Geo(28)
    from pilot_car import catmull
    pts, radii = [(0, 0, -0.05), (0.06, 0, 1.4), (-0.03, 0.05, 3.0), (0.14, 0, 4.7)], [0.30, 0.235, 0.20, 0.165]
    trunk(g, "MAT_FnLimestone", pts, radii, 14, 0.10, 2.5, 4, 0.5)
    path = catmull([Vector(q) for q in pts], 8)
    for i in range(34):  # tires d'escorça
        k = 1 + int((len(path) - 4) * g.rng.random())
        r = 0.30 - 0.13 * k / len(path)
        a = g.u(0, tau)
        o = polar(a)
        q = path[k] + o * r * 0.98
        l = min(g.u(0.35, 0.9), q.z * 0.9)
        out = g.u(0.02, 0.16)
        g.blade(BROWN, [q + UP * 0.1 - o * 0.03, q - UP * l * 0.3 + o * 0.02, q - UP * l * 0.7 + o * (0.03 + out * 0.4), q - UP * l + o * (0.03 + out)], [0.06, 0.075, 0.05], o, 0.12, -0.15)

    def sickle(g, p, d, n):
        o = polar(g.u(0, tau))
        l = g.u(0.27, 0.42)
        g.leaf(g.pick(OLIVE, OLIVE, GREEN, "MAT_RvLeafSilver", YOUNG), p, -UP + o * 0.5, o, l, 0.062, 0.15, -0.25)
    c = (0.15, 0, 6.6)
    crown(g, (0.14, 0, 4.6), c, (1.75, 1.7, 1.95), "MAT_FnLimestone", sickle, 46, 46, 0.52, 6, 0.105, -0.75, dark=5, dark_size=0.26, twig=0.02, dark_mat=OLIVE)
    g.done()


def tamarisk():
    """Tamariu: tronc ajagut pel vent i plomalls fins amb flor rosada."""
    g = Geo(29)
    trunk(g, BROWN, [(-0.25, 0, -0.05), (-0.12, 0, 0.35), (0.16, 0.04, 0.72), (0.52, 0.02, 1.15)], [0.16, 0.13, 0.11, 0.085], 10, 0.35)
    trunk(g, BROWN, [(-0.2, 0.03, 0.12), (-0.38, 0.08, 0.6), (-0.42, 0.05, 1.1)], [0.09, 0.075, 0.05], 8, 0.3, flare=0)

    def plume(g, p, d, n):
        d = (d + UP * 0.3).normalized()
        flower = g.rng.random() < 0.30
        l = g.u(0.20, 0.34)
        for i in range(5):
            t = (i + 0.5) / 5
            q = p + d * l * t - UP * l * 0.3 * t * t
            o = (g.dir() * 0.8 + d).normalized()
            g.leaf(PINK if flower and i > 1 else g.pick(OLIVE, "MAT_RvLeafSilver", GREEN), q, o, n, 0.165 * (1.2 - t * 0.6), 0.030, 0.3, 0.1)
    for s, c, r, k in (((0.52, 0.02, 1.12), (0.55, 0, 1.85), (1.0, 0.95, 0.72), 21), ((-0.42, 0.05, 1.05), (-0.55, 0.05, 1.65), (0.75, 0.8, 0.62), 15)):
        crown(g, s, c, r, BROWN, plume, k, 15, 0.33, 4, 0.052, -0.5, weep=0.2, dark=2, dark_size=0.12, dark_mat=OLIVE)
    g.done()


def pomegranate_dead():
    """Arbre mort de fruiter: brancatge pelat, per a horts abandonats."""
    g = Geo(30)
    trunk(g, GREYWOOD, [(0, 0, -0.05), (0.07, 0.03, 0.45), (-0.02, 0, 0.95), (0.08, 0, 1.4)], [0.16, 0.12, 0.11, 0.115], 12, 0.4)
    roots(g, GREYWOOD, 0.14, 4, 0.30, 0.07)
    c = V(0.05, 0, 2.5)

    def none(*a):
        pass
    cl = crown(g, (0.08, 0, 1.35), c, (1.25, 1.2, 1.15), GREYWOOD, none, 38, 0, 0.45, 6, 0.085, -0.3, dark=0, twig=0.020)
    for q in cl:
        away = (q - c).normalized()
        for _ in range(4):
            e = q + (away + g.dir() * 0.85 + UP * 0.3).normalized() * g.u(0.28, 0.6)
            g.twig(GREYWOOD, q, e, 0.0085, 0.003, 0.04, 4, 3)
            for _ in range(2):
                g.twig(GREYWOOD, q.lerp(e, g.u(0.4, 0.8)), e + (g.dir() + away * 0.5) * 0.24, 0.004, 0.0015, 0.0, 3, 2)
        if g.rng.random() < 0.4:
            g.leaf(DRY, q, g.dir() - UP, UP, 0.08, 0.04, 0.4, 0.3)
    g.done()


ASSETS = {
    "RV_PalmTall": (palm_tall, "Palmera datilera alta amb faldó de palmes seques i dàtils", "terra", ["exterior", "platja", "plaça", "passeig"]),
    "RV_PalmYoung": (palm_young, "Palmera jove de tronc curt i palmes fins a terra", "terra", ["exterior", "platja", "jardí", "passeig"]),
    "RV_PalmDead": (palm_dead, "Palmera seca, amb el cor podrit i quatre palmes penjant", "terra", ["exterior", "platja", "carrer", "ruïnes"]),
    "RV_OrangeTree": (orange_tree, "Taronger carregat de taronges, amb alguna a terra", "terra", ["exterior", "hort", "plaça", "jardí"]),
    "RV_LemonTree": (lemon_tree, "Llimoner de dos peus amb llimones", "terra", ["exterior", "hort", "pati", "jardí"]),
    "RV_AlmondTreeBloom": (almond_tree, "Ametller florit, de branca fosca", "terra", ["exterior", "camp", "hort"]),
    "RV_OliveTreeOld": (olive_old, "Olivera vella de soca retorçada i partida en dos cossos", "terra", ["exterior", "camp", "plaça", "església"]),
    "RV_FigTree": (fig_tree, "Figuera de diversos peus grisos, amb fulla gran i figues", "terra", ["exterior", "hort", "ruïnes", "pati"]),
    "RV_CarobTree": (carob_tree, "Garrofer de copa ampla i baixa amb garrofes", "terra", ["exterior", "camp", "ranxo"]),
    "RV_CypressSlim": (lambda: _cypress(27, 5.6, 0.46, 2650), "Xiprer prim i alt", "terra", ["exterior", "església", "cementiri", "jardí"]),
    "RV_CypressBroad": (lambda: _cypress(31, 3.6, 0.55, 2500, 0.16), "Xiprer baix i ample, una mica vinclat", "terra", ["exterior", "cementiri", "jardí", "carrer"]),
    "RV_Eucalyptus": (eucalyptus, "Eucaliptus alt amb l'escorça a tires", "terra", ["exterior", "carretera", "camp", "rambla"]),
    "RV_Tamarisk": (tamarisk, "Tamariu tort pel vent, amb plomalls rosats", "terra", ["exterior", "platja", "rambla"]),
    "RV_DeadOrchardTree": (pomegranate_dead, "Fruiter mort, tot brancatge pelat", "terra", ["exterior", "hort", "camp", "ruïnes"]),
}
