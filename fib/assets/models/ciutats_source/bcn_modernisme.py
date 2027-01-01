"""Barcelona, les tres fites modernistes: temple inacabat, casa ondulada i casa d'escates.

Són dissenys propis amb l'esperit de l'època (arcs parabòlics, pedra que fa onades, ossos i
escates), no còpies de cap edifici concret.
"""
from bcn_parts import *  # noqa: F401,F403

SCALES = ("MAT_KcScaleBlue", "MAT_KcScaleGreen", "MAT_KcScaleYellow")
BONE = "MAT_KcStoneAlabaster"


# --- Temple inacabat ----------------------------------------------------------------

def tower_r(z, r, h):
    return r * max(0.0, 1 - (z / h) ** 2.3) ** 0.74


def bell_tower(x, y, r, h, z0, cut=None, seed=0, finial_=0, n=8):
    """Campanar parabòlic: fust massís fins a `z0` i, a dalt, costelles i lames obertes. `cut`: alçada on es va parar l'obra."""
    top = cut or h * 0.955
    shaft_ = [z0 * k / 6 for k in range(7)]
    fn = lambda u, z, o: Vector((x + (tower_r(z, r, h) + o) * cos(u), y + (tower_r(z, r, h) + o) * sin(u), z))
    us = [tau * i / 16 for i in range(17)]
    holes = [(us[i], us[i + 1], shaft_[k] , shaft_[k + 1]) for k in (3, 5) for i in range((k // 2) % 2, 16, 2)]
    skin(fn, us, shaft_, holes, 0.35, MONT, closed=True)
    turn([(tower_r(z, r, h) - 0.34, z) for z in (0.5, z0 * 0.5, z0)], DARK, (x, y, 0), segs=12)
    turn([(tower_r(z0, r, h) + q, z0 + d) for q, d in ((-0.4, 0.0), (0.16, 0.0), (0.22, 0.18), (0.10, 0.36), (-0.4, 0.36))], PALE, (x, y, 0), segs=16)
    m = 7
    zs = [z0 + (top - z0) * k / m for k in range(m + 1)]
    ribs = [([Vector((x + (tower_r(z, r, h) - 0.10) * cos(a), y + (tower_r(z, r, h) - 0.10) * sin(a), z)) for z in zs], (cos(a), sin(a), 0)) for a in (tau * (i + 0.5) / n for i in range(n))]
    bars(ribs, 0.34, MONT if cut else PALE, 0.36, caps=bool(cut))
    # Lames inclinades entre costelles, com una persiana de pedra
    z, i = z0 + 0.9, 0
    while z < top - 0.5:
        q = tower_r(z, r, h)
        if q > 0.35:
            turn([(q - 0.42, z + 0.14), (q - 0.02, z - 0.16), (q - 0.02, z - 0.04), (q - 0.42, z + 0.28)], MONT, (x, y, 0), segs=n * 2, angle=30)
        z += 1.10
        i += 1
    if cut:
        rng = Random(seed)
        for i in range(n):
            a = tau * (i + 0.5) / n
            q = tower_r(top, r, h) - 0.10
            for d in (-0.08, 0.08):
                p = Vector((x + (q + d) * cos(a), y + (q + d) * sin(a), top - 0.1))
                bars([[p, p + Vector((0, 0, 0.8)), p + Vector((rng.uniform(-.2, .2), rng.uniform(-.2, .2), rng.uniform(1.2, 1.9)))]], 0.045, RUST)
    else:
        pinnacle(x, y, top - 0.25, 0.8 + r * 0.22, finial_)
    solid((r * 1.75, r * 1.75, z0), (x, y, z0 / 2))
    solid((r * 1.1, r * 1.1, top - z0), (x, y, (top + z0) / 2))


def pinnacle(x, y, z, s, kind=0):
    """Remat de trencadís: calze de card amb punxes i boles vidrades."""
    a, b = (("MAT_KcScaleYellow", TREN), (TREN, "MAT_KcGlazeWhite"), ("MAT_KcScaleGreen", TREN))[kind % 3]
    turn([(0.36 * s, 0), (0.30 * s, 0.5 * s), (0.46 * s, 0.9 * s), (0.62 * s, 1.35 * s), (0.34 * s, 1.55 * s), (0, 1.6 * s)], a, (x, y, z), segs=8, angle=30)
    items = []
    for i in range(6):
        c = tau * i / 6
        items.append(([Vector((x + q * s * cos(c), y + q * s * sin(c), z + k * s)) for q, k in ((0.40, 1.25), (0.80, 1.65), (0.78, 2.15), (0.95, 2.5))], (cos(c), sin(c), 0)))
    bars(items, 0.24 * s, b, 0.12 * s, taper=0.25)
    turn([(0.16 * s, 1.5 * s), (0.11 * s, 2.3 * s), (0.11 * s, 2.5 * s)], a, (x, y, z), segs=6)
    ball(0.34 * s, (x, y, z + 2.72 * s), b, segs=10)
    ball(0.16 * s, (x, y, z + 3.14 * s), a, segs=7)


def parabola_wall(u, w, h, W, H, o0, o1, mat, sharp=2.0, z0=0.0):
    """Paret `W` × `H` (cara 's') amb un pas parabòlic de `w` × `h`."""
    m = 8
    for s in (-1, 1):
        rings = []
        for k in range(m + 1):
            z = h * (k / m) ** 0.8
            q = w / 2 * max(0.0, 1 - z / h) ** (1 / sharp)
            rings.append([place("s", u + s * a, o, z0 + z) for a, o in ((q, o0), (q, o1), (W / 2, o1), (W / 2, o0))])
        L._shade(add(loft(rings, "Brancal", mat)), 35.0)
        solid(((W - w) / 2, o1 - o0, H), (u + s * (W + w) / 4, -(o0 + o1) / 2, z0 + H / 2))
    f("s", u, (o0 + o1) / 2, z0 + (h + H) / 2, W, o1 - o0, H - h, mat, 0.0)
    solid((w, o1 - o0, H - h), (u, -(o0 + o1) / 2, z0 + (h + H) / 2))


def lattice_box(a, b, w, panel, mat=RUST, leg=0.12, tri=False, skip=()):
    """Gelosia de grua entre dos punts: tres o quatre cordons i travessers en diagonal."""
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    side = d.cross(Vector((0, 0, 1)))
    side = side.normalized() if side.length > 0.1 else Vector((1, 0, 0))
    up = side.cross(d).normalized()
    c = [side * -w / 2 + up * -w / 2, side * w / 2 + up * -w / 2] + ([up * w / 2] if tri else [side * w / 2 + up * w / 2, side * -w / 2 + up * w / 2])
    n = max(1, round((b - a).length / panel / 1.25))
    bars([[a + q, b + q] for q in c], leg, mat)
    items = []
    for i in range(n):
        p, q = a.lerp(b, i / n), a.lerp(b, (i + 1) / n)
        for j in range(len(c)):
            k = (j + 1) % len(c)
            items.append([p + c[j], q + c[k]] if (i + j) % 2 else [p + c[k], q + c[j]])
            if i % 2 == 0:
                items.append([p + c[j], p + c[k]])
    bars(items, leg * 0.55, mat)


def crane(x, y, z0, h, yaw, jib, load=6.0, broken=False):
    """Grua torre rovellada; amb `broken` el braç penja, doblegat."""
    lattice_box((x, y, z0), (x, y, z0 + h), 1.15, 1.9, RUST, 0.15)
    d = Vector((cos(yaw), sin(yaw), 0))
    top = Vector((x, y, z0 + h))
    f("s", x, -y, z0 + h + 0.10, 1.7, 1.7, 0.24, RUST, 0.0)
    with group((x, y, z0 + h), (0, 0, yaw)):
        add(L.box((1.3, 1.1, 1.7), (0.3, -1.15, -0.6), mat_name="MAT_KcMetalYellow", bevel=0.03, segs=1))
        add(L.box((0.03, 0.9, 0.8), (0.97, -1.15, -0.35), mat_name=DARKG, bevel=0.0))
        add(L.box((1.6, 1.3, 1.5), (-jib * 0.30, 0, 0.1), mat_name="MAT_KcConcreteStained", bevel=0.03, segs=1))
    apex = top + Vector((0, 0, 3.0))
    bars([[top + d * 0.5, apex], [top - d * 0.5, apex]], 0.16, RUST)
    lattice_box(top - d * jib * 0.32 + Vector((0, 0, 0.7)), top + Vector((0, 0, 0.7)), 0.9, 1.6, RUST, 0.12, True)
    k = 0.42 if broken else 1.0
    end = top + d * jib * k + Vector((0, 0, 0.7))
    lattice_box(top + Vector((0, 0, 0.7)), end, 0.9, 1.6, RUST, 0.12, True)
    stays = [[apex, top - d * jib * 0.30 + Vector((0, 0, 1.0))], [apex, top + d * jib * k * 0.92 + Vector((0, 0, 1.0))]]
    if broken:
        tip = end + d * jib * 0.20 + Vector((0, 0, -jib * 0.45))
        lattice_box(end + Vector((0, 0, -0.1)), tip, 0.9, 1.6, RUST, 0.12, True)
    else:
        q = top + d * jib * 0.72 + Vector((0, 0, 0.3))
        stays += [[q, q - Vector((0, 0, load))]]
        with group(q - Vector((0, 0, load + 0.38)), (0, 0, yaw + 0.5)):
            add(L.box((1.5, 1.0, 0.8), (0, 0, 0), mat_name=PALE, bevel=0.04, segs=1))
    bars(stays, 0.06, RUST)
    solid((1.3, 1.3, h), (x, y, z0 + h / 2))


def tree_column(x, y, z, h, spread, seed=0, arms=(1, 1, 1, 1)):
    """Columna-arbre: tronc que es retorça i quatre branques; les que falten van quedar a mitges."""
    rows = []
    for k in range(6):
        t = k / 5
        rows.append([(x + 0.52 * (1 - 0.25 * t) * (1.0 if j % 2 else 0.84) * cos(tau * j / 12 + t * 0.5), y + 0.52 * (1 - 0.25 * t) * (1.0 if j % 2 else 0.84) * sin(tau * j / 12 + t * 0.5), z + h * t) for j in range(12)])
    L._shade(add(loft(rows, "Tronc", MONT)), 30.0)
    turn([(0.85, 0), (0.85, 0.3), (0.60, 0.55)], MONT, (x, y, z), segs=8, angle=30)
    turn([(0.38, 0), (0.62, 0.25), (0.62, 0.55), (0.30, 0.85)], PALE, (x, y, z + h - 0.1), segs=10, angle=60)
    for i, on in enumerate(arms):
        a = pi / 4 + pi / 2 * i
        k = 1.0 if on else 0.4
        add(tube([(x, y, z + h + 0.2), (x + spread * 0.5 * k * cos(a), y + spread * 0.5 * k * sin(a), z + h + 2.0 * k), (x + spread * k * cos(a), y + spread * k * sin(a), z + h + 4.4 * k)], 0.27, MONT, 2, 8, 0.20))
    solid((0.95, 0.95, h + 1.5), (x, y, z + (h + 1.5) / 2))


TEMPLE = 1.55      # el temple es dibuixa a mida petita i creix sencer; la torre central l'ha de seguir


@asset("BCN_TempleInacabat", "Temple inacabat amb grues", "edifici", "barcelona", budget=26000)
def temple():
    """36 × 36 m i 63 m d'alt; la torre central, de 78 m, és `BCN_TempleCimbori`. Es passa pels tres portals fins a la nau, oberta al cel; pel darrere se'n surt per banda i banda de l'absis."""
    z0 = 0.51
    for i in range(3):
        k = 0.4 * (2 - i)
        add(L.box((21.4 + 2 * k, 21.0 + 2 * k, 0.17), (0, 1.6, 0.085 + 0.17 * i), mat_name=MONT, bevel=0.02, segs=1))
        solid((21.4 + 2 * k, 21.0 + 2 * k, 0.17), (0, 1.6, 0.085 + 0.17 * i))
    f("s", 0, -3.4, z0 + 0.008, 13.2, 14.6, 0.03, "MAT_KcHydraulic", 0.0)
    # Mur dels portals, entre els quatre campanars
    parabola_wall(0, 4.4, 8.2, 6.2, 15.0, 3.0, 4.6, MONT, 2.4, z0)
    for s in (-1, 1):
        parabola_wall(s * 5.75, 2.5, 5.8, 5.3, 11.0, 3.2, 4.4, MONT, 2.4, z0)
        for k, (g, o) in enumerate(((0.16, 4.40), (0.50, 4.60))):
            arch_ = [place("s", s * 5.75 + a, o, z0 + b) for a, b in catenary(2.5 + g * 2, 5.8 + g * 1.4, 14, 2.4)]
            bars([([Vector(p) for p in arch_], (0, -1, 0))], 0.36, (PALE, MONT)[k], 0.5, caps=True)
        f("s", s * 5.75, 3.8, z0 + 11.1, 5.4, 1.5, 0.3, PALE, 0.03)
    for k, (g, o) in enumerate(((0.18, 4.60), (0.56, 4.85), (0.98, 5.15))):
        arch_ = [place("s", a, o, z0 + b) for a, b in catenary(4.4 + g * 2, 8.2 + g * 1.5, 18, 2.4)]
        bars([([Vector(p) for p in arch_], (0, -1, 0))], 0.42, (PALE, MONT, PALE)[k], 0.6, caps=True)
    # Frontó parabòlic amb òculs i crosta de trencadís
    gable = [(a, z0 + 15.0 + b) for a, b in catenary(6.1, 6.4, 14, 1.7)]
    add(flat("s", gable, 3.3, 4.3, MONT, "Fronto"))
    bars([([Vector(place("s", a, 3.8, b)) for a, b in gable], (0, -1, 0))], 0.36, PALE, 1.3)
    for u, z, r in ((0, 17.6, 0.95), (-1.5, 16.4, 0.48), (1.5, 16.4, 0.48), (0, 19.7, 0.42)):
        for o in (4.31, 3.29):
            add(flat("s", [(u + r * cos(tau * i / 14), z + r * sin(tau * i / 14)) for i in range(14)], o - 0.03, o + 0.03, "MAT_StainedAmber" if r > 0.5 else "MAT_StainedBlue", "Ocul"))
        ring(r, 0.13, (u, -4.36, z), TREN, (pi / 2, 0, 0), 14, 6)
    # Porxo: columnes d'os inclinades i una vela de pedra
    sail = lambda x: 7.4 + 4.4 * (1 - abs(x / 9.6) ** 1.5)
    rings = []
    for i in range(17):
        x = -9.6 + 1.2 * i
        zf, w = sail(x), 0.22 * sin(i * 2.4)
        rings.append([(x, -4.5, zf + 1.3), (x, -6.4, zf + 0.9 + w), (x, -8.4 + w, zf), (x, -8.55 + w, zf + 0.30), (x, -6.4, zf + 1.35 + w), (x, -4.5, zf + 1.9)])
    L._shade(add(loft(rings, "Vela", MONT)), 50.0)
    bars([([Vector(r[2]) + Vector((0, -0.02, 0.14)) for r in rings], (0, 0, 1))], 0.34, TREN, 0.42, caps=True)
    bars([[Vector(r[k]) + Vector((0, 0, 0.05)) for k in (3, 4, 5)] for r in rings[1:-1:2]], 0.26, PALE, 0.30)
    for x, lean in ((-8.4, 0.6), (-3.9, 0.9), (3.9, -0.9), (8.4, -0.6)):
        foot, head = Vector((x - lean, -8.1, z0)), Vector((x + lean * 0.4, -7.7, sail(x) + 0.45))
        add(tube([foot, foot.lerp(head, 0.12), foot.lerp(head, 0.5), foot.lerp(head, 0.88), head], 0.40, BONE, 2, 9))
        for p, r in ((foot, 0.62), (foot.lerp(head, 0.90), 0.56)):
            ball(r, p + Vector((0, 0, 0.12)), BONE, (1, 1, 0.55), 10)
        solid((0.8, 0.8, 3.0), (foot.x + lean * 0.2, -8.05, z0 + 1.5))
    # Campanars
    bell_tower(-3.45, -2.4, 1.72, 36.0, 15.0, finial_=0)
    bell_tower(3.45, -2.4, 1.72, 36.0, 15.0, cut=24.5, seed=3)
    bell_tower(-9.3, -2.2, 1.62, 28.0, 11.5, finial_=1)
    bell_tower(9.3, -2.2, 1.62, 30.5, 11.5, finial_=2)
    # Bastida que abraça el campanar a mitges
    q, items = 1.95, []
    for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        items.append([(3.45 + sx * q, -2.4 + sy * q, 15.6), (3.45 + sx * q, -2.4 + sy * q, 27.6)])
    for z in (17.8, 20.2, 22.6, 25.0):
        c = [(3.45 + sx * q, -2.4 + sy * q) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        for a, b in zip(c, c[1:] + c[:1]):
            items += [[(*a, z), (*b, z)], [(*a, z + 1.0), (*b, z + 1.0)], [(*a, z - 2.2), (*b, z)]]
        for y in (-q, q):
            f("s", 3.45, 2.4 + y, z + 0.05, 2 * q + 0.7, 0.62, 0.05, PLANKG, 0.0)
    bars(items, 0.07, RUST)
    # Nau sense sostre: murs amb finestrals, arbres de pedra i un tros de volta
    for s, face in ((-1, "w"), (1, "e")):
        fn, marks = jag(11 + s, 0.0, 3.2, -0.6, 9.4, 0.8)
        holes = [(2.2, z0 + 6.6, 2.4, 9.0), (6.6, z0 + 6.6, 2.4, 9.0)]
        add(wall(face, -0.6, 9.4, z0 - 0.02, 12.6, 6.5, 7.3, MONT, holes, fn, 0.0, marks))
        solid((0.8, 10.0, 12.6), (s * 6.9, 4.4, 6.5))
        for u, z, w, h in holes:
            for g in (-1, 1):
                m = [(u + g * (w / 2 * max(0.0, 1 - (k / 6)) ** 0.42), z - h / 2 + 4.5 + (h - 4.5) * k / 6) for k in range(7)]
                add(flat(face, m + [(u + g * w / 2, z + h / 2)], 6.52, 7.28, MONT, "Punta"))
            bars([[place(face, u, 6.9, z - h / 2), place(face, u, 6.9, z + h / 2)], [place(face, u - 1.2, 6.9, z - 1.2), place(face, u + 1.2, 6.9, z - 1.2)], [place(face, u - 1.2, 6.9, z + 1.3), place(face, u + 1.2, 6.9, z + 1.3)]], 0.16, PALE, 0.3)
            f(face, u, 7.0, z - h / 2 + 1.3, 2.38, 0.05, 2.6, ("MAT_StainedBlue", "MAT_StainedAmber")[int(u > 4) ^ int(s > 0)], 0.0)
    for x, y, arms in ((-3.1, 1.6, (1, 1, 1, 1)), (3.1, 1.6, (1, 0, 1, 1)), (-3.1, 6.2, (1, 1, 1, 0)), (3.1, 6.2, (0, 1, 0, 0))):
        tree_column(x, y, z0, 6.0, 1.7, arms=arms)
    # Volta: petals de pedra sobre les branques senceres
    for x, y in ((-3.1, 1.6),):
        fn = lambda a, b: Vector((x + (a - .5) * 5.0, y + (b - .5) * 4.6, z0 + 10.25 + 0.9 * ((a - .5) ** 2 + (b - .5) ** 2) * 4 * (0.6 + 0.4 * cos(8 * (a - .5)))))
        sheet(fn, 8, 8, 0.22, PALE)
    crane(9.6, 7.6, z0, 24.0, radians(100), 17.0, broken=True)
    grow(TEMPLE)
    # Qui hi viu, a mida de persona: passarel·les de corda, lones, llums i foc a la nau
    z0 *= TEMPLE
    for (a, b, za, zb, mat) in (((-13.3, -3.6), (-6.8, -3.7), 22.3, 25.1, SAND), ((-10.4, 5.6), (-5.0, 9.6), 6.6, 7.6, "MAT_KcSailCloth"), ((5.2, 2.6), (10.3, 7.0), 7.4, 6.2, SAND)):
        p, q = Vector((*a, za)), Vector((*b, zb))
        n = (q - p).cross(Vector((0, 0, 1))).normalized()
        sheet(lambda s, t: p.lerp(q, s) + n * (t - .5) * 3.4 + Vector((0, 0, -0.9 * sin(pi * s) + 0.2 * cos(pi * t))), 8, 4, 0.015, mat)
    for u in (-8.9, 8.9):
        wall_lamp("s", u + 2.7, 6.82, z0 + 3.2)
    flames(-0.3, 6.5, z0 + 0.02, 0.38, 0.8, 7, 4)
    ring(0.55, 0.12, (-0.3, 6.5, z0 + 0.08), PALE, a=10, b=5)
    for u, w in ((0, 6.8), (-8.9, 3.9), (8.9, 3.9)):
        anchor("door", (u, -7.1, z0), 0, w, 7.5)
    for p in ((2.0, 6.2, z0), (-7.7, 7.1, z0), (3.1, -9.6, z0)):
        anchor("npc", p)


@asset("BCN_TempleCimbori", "Torre central del temple inacabat", "edifici", "barcelona", budget=24000)
def cimbori():
    """La torre gran, aturada a 78 m amb la grua a dins, i les dues torres de l'absis. Va al mateix punt i amb el mateix gir que `BCN_TempleInacabat`."""
    cx, cy, R, H, TOP, n = 0.0, 9.0, 3.25, 66.0, 49.0, 16
    rad = lambda z: tower_r(z, R, H)
    rng = Random(8)
    us = [tau * i / n for i in range(n + 1)]
    zs = [0.4, 4.0, 9.0, 13.0, 16.5, 20.0, 23.5, 27.0, 30.5, 34.0, 37.5, 41.0, 44.5, 47.0]
    hs = [TOP + 2.2 * sin(i * 0.9) + rng.uniform(-0.6, 0.6) for i in range(n)]
    drum = lambda u, z, o: Vector((cx + (rad(z) + o) * cos(u), cy + (rad(z) + o) * sin(u), z if z < 46.9 else hs[round(u / tau * n) % n]))
    holes = [(us[i], us[i + 1], zs[k], zs[k + 1]) for k in range(2, 12) if k != 7 for i in range(k % 2, n, 2)]
    skin(drum, us, zs, holes, 0.5, MONT, back=True, closed=True)
    turn([(rad(z) - 0.75, z) for z in (0.5, 12.0, 24.0, 34.0, 43.0)] + [(0, 43.0)], DARK, (cx, cy, 0), segs=12)
    for z in (4.0, 8.8, 19.8, 30.3, 40.8):
        q = rad(z)
        turn([(q - 0.1, 0), (q + 0.26, 0), (q + 0.34, 0.2), (q + 0.16, 0.4), (q - 0.1, 0.4)], PALE, (cx, cy, z), segs=n, angle=30)
    bars([([Vector((cx + (rad(z) + 0.10) * cos(a), cy + (rad(z) + 0.10) * sin(a), z)) for z in (0.5, 8.7, 17.6, 27.0, 36.0, 45.5)], (cos(a), sin(a), 0)) for a in us[:-1:2]], 0.46, PALE, 0.55, caps=True)
    for i in range(n):      # armadures a l'aire
        a = us[i] + 0.1
        p = Vector((cx + (rad(TOP) - 0.22) * cos(a), cy + (rad(TOP) - 0.22) * sin(a), hs[i] - 1.3))
        bars([[p, p + Vector((0, 0, 1.9)), p + Vector((rng.uniform(-.3, .3), rng.uniform(-.3, .3), rng.uniform(2.4, 3.3)))]], 0.05, RUST)
    # Mènsules on havien d'anar les escultures
    for i in range(0, n, 2):
        a = us[i]
        with group((cx, cy, 0), (0, 0, a + pi / 2)):
            f("s", 0, rad(13.2) + 0.35, 13.3, 0.7, 0.7, 0.35, PALE, 0.03)
    solid((R * 1.75, R * 1.75, 18.0), (cx, cy, 9.0))
    solid((R * 1.45, R * 1.45, TOP - 18.0), (cx, cy, (TOP + 18.0) / 2))
    crane(cx, cy, 42.5, 15.5, radians(203), 20.0, 9.0)
    # Torres de l'absis: una d'acabada i l'altra a mitges
    bell_tower(-5.7, 12.3, 1.55, 42.0, 13.0, finial_=2)
    bell_tower(5.7, 12.3, 1.55, 42.0, 13.0, cut=29.0, seed=5)
    grow(TEMPLE)


# --- Casa ondulada ---------------------------------------------------------------------

def rounded_path(w, d, rf, rb):
    """Contorn antihorari d'un rectangle amb radis de davant `rf` i de darrere `rb`: (longitud, u -> (punt, normal))."""
    x, y = w / 2, d / 2
    parts = []
    corners = ((x - rf, -y + rf, rf, -90), (x - rb, y - rb, rb, 0), (-x + rb, y - rb, rb, 90), (-x + rf, -y + rf, rf, 180))
    at = Vector((-x + rf, -y))
    for cx, cy, r, a0 in corners:
        a = radians(a0)
        p = Vector((cx + r * cos(a), cy + r * sin(a)))
        parts.append(("l", (p - at).length, at, p, Vector((cos(a), sin(a)))))
        parts.append(("c", r * pi / 2, Vector((cx, cy)), r, a))
        at = Vector((cx + r * cos(a + pi / 2), cy + r * sin(a + pi / 2)))
    total = sum(q[1] for q in parts)

    def fn(u):
        u %= total
        for q in parts:
            if u <= q[1] or q is parts[-1]:
                if q[0] == "l":
                    return q[2].lerp(q[3], u / q[1]), q[4]
                a = q[4] + u / q[3]
                n = Vector((cos(a), sin(a)))
                return q[2] + n * q[3], n
            u -= q[1]
    return total, fn


def algae(fn, a, b, z, out, h=0.95, seed=0):
    """Balcó de ferro recargolat: llosa arran d'onada i cintes que s'entortolliguen com algues."""
    rng = Random(seed)
    o = lambda u: 0.10 + out * max(0.0, sin(pi * (u - a) / (b - a))) ** 0.6
    us = [a + (b - a) * i / 8 for i in range(9)]
    add(loft([[fn(u, z - 0.10, -0.2), fn(u, z - 0.10, o(u) + 0.03), fn(u, z + 0.03, o(u) + 0.06), fn(u, z + 0.03, -0.2)] for u in us], "Llosa", MONT))
    nrm = lambda u: fn(u, z, 1) - fn(u, z, 0)
    items = [([fn(u, z + h + 0.05 * sin(u * 5 + seed), o(u)) for u in us], (0, 0, 1))]
    bars(items, 0.06, IRON, 0.05)
    items, knots = [], []
    for i in range(6):
        c = a + (b - a) * (i + 0.5) / 6
        amp, ph = rng.uniform(0.15, 0.34), rng.uniform(0, tau)
        pts = []
        for k in range(6):
            t = k / 5
            u = min(b - 0.02, max(a + 0.02, c + amp * sin(ph + t * 4.4)))
            pts.append(fn(u, z + 0.02 + (h - 0.02) * t, o(u) + 0.05 * sin(ph + t * 7)))
            knots.append((u, z + 0.02 + (h - 0.02) * t, 0.05 * sin(ph + t * 7)))
        items.append((pts, nrm(c)))
    bars(items, 0.085, IRON, 0.014)
    for i in range(3):
        c, zc, d0 = knots[6 * (2 * i) + rng.randint(2, 4)]
        r = rng.uniform(0.13, 0.20)
        rim = [(c + r * (1 + 0.35 * sin(3 * t + i)) * cos(t), zc + r * (1 + 0.35 * cos(2 * t)) * sin(t)) for t in (tau * j / 7 for j in range(7))]
        add(loft([[fn(p, q, o(c) + d0 + d) for p, q in rim] for d in (-0.03, 0.03)], "Fulla", IRON))


def smoke_stack(x, y, z, h=2.6, kind=0, turn_=1.0):
    """Xemeneia de terrat: fust que es retorça i barret de ceràmica trencada."""
    rows = []
    for k in range(7):
        t = k / 6
        r = 0.36 + 0.10 * (1 - t) ** 2 + 0.07 * sin(pi * t)
        rows.append([(x + r * (1.0 if j % 2 else 0.72) * cos(tau * j / 10 + turn_ * t * 1.6), y + r * (1.0 if j % 2 else 0.72) * sin(tau * j / 10 + turn_ * t * 1.6), z + h * 0.70 * t) for j in range(10)])
    L._shade(add(loft(rows, "Fust", (CREAM, MONT, TREN)[kind % 3])), 28.0)
    prof = (((0.30, 0), (0.52, 0.06), (0.50, 0.30), (0.26, 0.62), (0.10, 0.80), (0, 0.84)),
            ((0.28, 0), (0.40, 0.10), (0.30, 0.22), (0.46, 0.34), (0.44, 0.56), (0.18, 0.72), (0, 0.76)),
            ((0.30, 0), (0.58, 0.18), (0.62, 0.30), (0.30, 0.40), (0.20, 0.70), (0.05, 1.0), (0, 1.0)))[kind % 3]
    turn(prof, (TREN, "MAT_KcScaleWhite", "MAT_KcScaleGreen")[kind % 3], (x, y, z + h * 0.68), segs=10, angle=50)


@asset("BCN_CasaOnades", "Casa ondulada de pedra", "edifici", "barcelona", budget=26000)
def casa_onades():
    """Cantonada exempta de 21 × 14 m i 25 m amb les xemeneies: la pedra fa onades i cada balcó és diferent."""
    total, base = rounded_path(20.0, 13.0, 4.6, 1.4)
    pb, fl, n = 4.4, 3.1, 4
    top = pb + fl * n
    front0, front1 = -5.8, 10.8 + 4.6 * pi / 2 + 5.8          # del tram de façana ondulat, en u

    def calm(u):
        v = (u + total / 2) % total - total / 2
        d = max(front0 - 1 - v, v - front1, 0.0)
        return max(0.12, 1 - d / 5.0)

    def wall_(u, z, o):
        p, nrm = base(u)
        k = calm(u)
        w = 0.52 * k * sin(tau * u / 7.35 + z * 0.16) + 0.16 * k * sin(tau * u / 4.1 + 1 + z * 0.35)
        for i in range(n + 1):
            zz = z - (pb + fl * i) + 0.17 * k * sin(tau * u / 8.2 + i * 1.9)
            w += (0.46 if i < n else 0.62) * (0.35 + 0.65 * k) * 2.718 ** (-(zz / 0.36) ** 2)
        w += 0.50 * k * max(0.0, 1 - z / 1.5) ** 2
        q = p + nrm * (w + o)
        return Vector((q.x, q.y, z))
    rng = Random(6)
    m = 20
    step = total / m
    holes, wide = [], []
    for i in range(m):
        c = step * (i + 0.5) + 0.35
        for k in range(n):
            w = 1.08 if i % 3 else 0.82
            z = pb + fl * k
            holes.append((c - w, c + w, z + 0.32, z + 2.42))
            wide.append((i, k))
        if i != 2:
            holes.append((c - w, c + w, 1.05 if i in (6, 9, 10, 13) else 0.45, 3.35))
        else:
            holes.append((c - 1.35, c + 1.35, 0.0, 3.35))
    us = grid(0, total, 0.75, [v for h in holes for v in h[:2]], 0.42)
    zs = [0, 0.45, 1.05, 2.2, 3.35, 3.85, pb]
    for k in range(n):
        z = pb + fl * k
        zs += [z + d for d in (0.32, 2.42, 2.78, 3.1)]
    skin(wall_, us, zs, holes, 0.42, MONT, closed=True, shade=50)
    soft_corners(wall_, [h for h in holes if calm(h[0]) > 0.13], 0.45, 0.40, MONT, n=2)
    for h in holes:
        k = rng.random()
        if h[2] == 0.0:
            continue
        if k < 0.12:
            add(loft([[wall_(u, z, -0.30 + d) for u, z in ((h[0], h[2]), (h[1], h[2]), (h[1], h[3]), (h[0], h[3]))] for d in (0.0, 0.03)], "Fosc", DARK))
            bars([([wall_(h[0], h[2] + q, -0.2), wall_(h[1], h[2] + q + 0.12, -0.2)], wall_(h[0], 5, 1) - wall_(h[0], 5, 0)) for q in (0.5, 0.95, 1.5)], 0.2, PLANKG, 0.04)
        else:
            pane(wall_, h, -0.34, 2 if h[1] - h[0] < 2.0 else 3, 1, JOINERY, GLASS if k < 0.8 else DARKG, 0.09, 2 if calm(h[0]) > 0.9 else 1)
    # Porta de ferro i vidre, amb cèl·lules desiguals
    h = [q for q in holes if q[2] == 0.0][0]
    c = (h[0] + h[1]) / 2
    add(loft([[wall_(u, z, -0.36 + d) for u, z in ((h[0], 0), (h[1], 0), (h[1], h[3]), (h[0], h[3]))] for d in (0.0, 0.02)], "Vidre", DARKG))
    nrm = wall_(c, 1, 1) - wall_(c, 1, 0)
    items = []
    for u, z, r, s in ((-.92, .55, .40, .1), (-.95, 1.5, .42, .5), (-.35, 1.02, .34, .9), (.35, .62, .44, .3), (.95, 1.0, .38, .7), (.42, 1.62, .36, .2), (-.30, 1.95, .40, .6), (.98, 2.05, .40, .4), (-.90, 2.55, .42, .8), (.25, 2.72, .46, .1), (.98, 2.92, .30, .5)):
        items.append(([wall_(c + u + r * (1 + 0.2 * sin(3 * t + s * 6)) * cos(t), max(0.04, z + r * 1.12 * sin(t)), -0.31) for t in (tau * j / 9 for j in range(10))], nrm))
    bars(items, 0.055, IRON, 0.05)
    q, d = base(c)
    yaw = 0.0
    anchor("door", (wall_(c, 0, 0).x, wall_(c, 0, 0).y, 0), yaw, 2.6, 3.2)
    # Balcons, només a la façana ondulada
    for (i, k), h in zip(wide, [q for q in holes if q[2] >= pb]):
        cu = (h[0] + h[1]) / 2
        if calm(cu) > 0.8 and (i * 2 + k) % 5 in (0, 2):
            algae(wall_, h[0] - 0.35, h[1] + 0.35, h[2] - 0.12, 0.55, 0.92, i * 7 + k)
    # Golfes enretirades, més clares, amb finestretes
    attic = lambda u, z, o: Vector((*(base(u)[0] + base(u)[1] * (-1.25 + o + 0.34 * calm(u) * sin(tau * u / 6.4 + 1)))[:], z + (0.45 * calm(u) * sin(tau * u / 10 + 0.6) if z > top + 1.5 else 0)))
    ah = [(step * (i + 0.5) - 0.38, step * (i + 0.5) + 0.38, top + 0.55, top + 1.25) for i in range(m)]
    skin(attic, grid(0, total, 1.5, [v for h in ah for v in h[:2]], 0.6), [top - 0.25, top + 0.55, top + 1.25, top + 2.3], ah, 0.3, "MAT_KcScaleWhite", closed=True, shade=60)
    for h in ah:
        add(loft([[attic(u, z, -0.2 + d) for u, z in ((h[0], h[2]), (h[1], h[2]), (h[1], h[3]), (h[0], h[3]))] for d in (0.0, 0.02)], "Fosc", DARK))
    ring_ = [step * i / 2 for i in range(m * 2)]
    add(loft([[wall_(u, top + 0.02, -0.05 if j == 0 else 0) if j == 0 else attic(u, top + 0.10, -0.1) for u in ring_] for j in (0, 1)], "Pas", "MAT_KcTileCream"))
    zt = top + 2.0
    add(loft([[attic(u, top + 1.0, -0.12) + Vector((0, 0, zt - top - 1.0 + d)) for u in ring_] for d in (-0.2, 0.0)], "Terrat", "MAT_RoofTile"))
    # Terrat: xemeneies i badalots de cargol
    for i, (x, y, h_) in enumerate(((-6.0, -2.8, 2.9), (-5.0, -2.2, 2.5), (-5.9, -1.4, 2.2), (0.6, -3.6, 2.7), (1.6, -3.1, 2.3), (6.4, 1.6, 2.8), (5.5, 2.3, 2.4), (-1.6, 3.4, 2.6))):
        smoke_stack(x, y, zt - 0.12, h_ * 1.1, i, 1 if i % 2 else -1)
    for x, y, s, m_ in ((4.6, -2.0, 1.0, TREN), (-5.6, 2.6, 0.86, "MAT_KcScaleWhite")):
        rows = [[(x + s * r * (1 + 0.10 * sin(4 * a + z * 1.6)) * cos(a), y + s * r * (1 + 0.10 * sin(4 * a + z * 1.6)) * sin(a), zt - 0.1 + s * z) for a in (tau * j / 16 for j in range(16))]
                for z, r in ((0, 1.35), (0.9, 1.40), (1.8, 1.22), (2.5, 0.92), (3.0, 0.52), (3.3, 0.30), (3.9, 0.20))]
        L._shade(add(loft(rows, "Badalot", m_)), 55.0)
        ball(0.36 * s, (x, y, zt + 3.95 * s), "MAT_KcScaleGreen" if s == 1.0 else TREN, segs=10)
        bars([[(x + 0.75 * s * cos(a), y + 0.75 * s * sin(a), zt + 4.05 * s), (x - 0.75 * s * cos(a), y - 0.75 * s * sin(a), zt + 4.05 * s)] for a in (0.3, 0.3 + pi / 2)], 0.17 * s, TREN, caps=True)
        solid((2.2 * s, 2.2 * s, 3.0 * s), (x, y, zt + 1.5 * s))
    # Qui hi viu: baranes de taulons al terrat, tendal, bidons i la bandera de l'illa
    island_pole(-0.4, -2.0, zt - 0.15, 4.6, "lila", 2.2, 1.4, -0.5, 3)
    sheet(lambda a, b: Vector((1.0 + 3.4 * a, 0.6 + 2.8 * b, zt + 2.0 - 0.35 * sin(pi * a) - 0.25 * sin(pi * b) + 0.25 * b)), 7, 6, 0.015, "MAT_KcTarpOrange")
    for x, y in ((1.05, 0.65), (4.35, 0.65), (1.05, 3.35), (4.35, 3.35)):
        add(L.box((0.08, 0.08, 2.2), (x, y, zt + 0.95), mat_name=TIMBER, bevel=0.0))
    for x, y in ((3.0, 2.4), (3.65, 2.5), (3.3, 1.8)):
        turn([(0, 0), (0.29, 0), (0.30, 0.3), (0.29, 0.32), (0.30, 0.6), (0.29, 0.88), (0, 0.86)], "MAT_KcMetalBlue", (x, y, zt - 0.02), segs=10)
    pts = []
    for _ in range(170):
        u = 1.0 + rng.gauss(0, 1.3)
        t = rng.random() ** 1.4
        pts.append(wall_(u, top + 0.25 - 6.5 * t * (1 - 0.35 * abs(sin(u * 2.2))), 0.06 + 0.15 * rng.random()))
    foliage(pts, 5, (0.22, 0.42), droop=0.14, up=-0.4)
    solid((20.0, 9.0, top), (0, 2.0, top / 2))
    solid((12.5, 4.4, top), (0, -4.6, top / 2))
    for s in (-1, 1):
        solid((4.6, 4.6, top), (s * 6.0, -3.6, top / 2), 45)
    solid((17.0, 10.0, 2.2), (0, 0.4, top + 0.9))
    anchor("npc", (2.4, 0.2, zt))
    anchor("light", (wall_(c, 3.5, 0.6).x, wall_(c, 3.5, 0.6).y, 3.7))
