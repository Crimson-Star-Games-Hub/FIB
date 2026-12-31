"""Barcelona, fites fidels a dos terços de la mida real: Arc de Triomf, Santa Maria del Mar
i columna del navegant."""
from bcn_parts import *  # noqa: F401,F403
from bcn_parts import CORNICE

RED_BRICK, STONE_ = "MAT_KcBrickMadrid", "MAT_KcLimestone"
CAST, BRONZE = "MAT_KcCastIron", "MAT_KcCopperGreen"


def relief(face, u0, u1, o, z, h, mat=STONE_, seed=0, step=0.52):
    """Processó de figures en relleu: cossos drapats i caps, mig encastats al plafó."""
    rng = Random(seed)
    n = max(2, round((u1 - u0) / step))
    bm = bmesh.new()
    for i in range(n):
        u, k = u0 + (u1 - u0) * (i + 0.5) / n, h * rng.uniform(0.86, 1.0)
        lean, w = rng.uniform(-0.10, 0.10) * h, 0.15 * h
        rows = []
        for t, a, d in ((0.0, 1.0, 0.7), (0.45, 0.8, 0.9), (0.72, 1.1, 1.0), (0.80, 0.5, 0.7), (0.84, 0.55, 0.9), (0.93, 0.62, 1.0), (1.0, 0.25, 0.5)):
            rows.append([bm.verts.new(place(face, u + lean * t + w * a * c, o + (0.07 * h * d if c not in (-1, 1) else -0.01), z + k * t)) for c in (-1, -0.45, 0.45, 1)])
        for a, b in zip(rows, rows[1:]):
            for j in range(3):
                bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
            bm.faces.new((a[3], a[0], b[0], b[3]))
        bm.faces.new(rows[-1])
        bm.faces.new(rows[0])
    obj = new_object(bm, "Relleu", mat)
    L._shade(obj, 50.0)
    return add(obj)


def crown_finial(x, y, z, r, mat=STONE_):
    """Corona de pedra: anell amb florons i vuit nervis que es tanquen en una bola."""
    turn([(r * 0.9, 0), (r * 1.12, 0.1 * r), (r * 1.12, 0.45 * r), (r * 0.95, 0.55 * r), (r * 0.7, 0.5 * r)], mat, (x, y, z), segs=16, angle=30)
    turn([(r * 0.55, 0.3 * r), (r * 0.62, 0.9 * r), (r * 0.40, 1.5 * r), (0, 1.75 * r)], "MAT_KcScaleGreen", (x, y, z), segs=12, angle=60)
    ribs = []
    for i in range(8):
        a = tau * i / 8
        ribs.append(([Vector((x + q * r * cos(a), y + q * r * sin(a), z + k * r)) for q, k in ((1.05, 0.5), (1.12, 1.0), (0.85, 1.55), (0.12, 1.95))], (cos(a), sin(a), 0)))
    bars(ribs, r * 0.17, mat, r * 0.14)
    ball(r * 0.24, (x, y, z + 2.12 * r), mat, segs=8)


def plain_shield(face, u, o, z, s=1.0, mat=STONE_):
    """Escut de ciutat sense figures: camp, vora i corona."""
    pts = [(-0.42, 0.5), (0, 0.44), (0.42, 0.5), (0.46, 0.1), (0.36, -0.3), (0.0, -0.62), (-0.36, -0.3), (-0.46, 0.1)]
    for k, d in ((1.16, 0.06), (0.92, 0.13)):
        add(flat(face, [(u + a * s * k, z + b * s * k) for a, b in pts], o - 0.03, o + d * s, mat, "Escut"))
    boxes(face, [(u, o + 0.13 * s, z, 0.08 * s, 0.06 * s, 0.86 * s), (u, o + 0.13 * s, z + 0.05 * s, 0.74 * s, 0.05 * s, 0.08 * s), (u, o + 0.06 * s, z + 0.68 * s, 0.76 * s, 0.22 * s, 0.12 * s)]
          + [(u + 0.16 * s * i, o + 0.06 * s, z + 0.84 * s, 0.08 * s, 0.12 * s, 0.22 * s) for i in range(-2, 3)], mat)


@asset("BCN_ArcTriomf", "Arc de Triomf de maó", "edifici", "barcelona", budget=26000)
def arc_triomf():
    """19 × 5,6 m i 22 m d'alt; el pas central fa 9,4 m de llum i hi caben dos carrils. Terreny neutral: cada illa hi penja la bandera."""
    W, D, H, span, zs = 8.6, 2.3, 17.6, 9.4, 9.2
    crown_ = zs + span / 2
    for s in (-1, 1):
        f("s", s * (W + span / 2) / 2, 0, crown_ / 2 + 0.2, W - span / 2, 2 * D, crown_ + 0.4, RED_BRICK, 0.0)
        solid((W - span / 2 + 0.3, 2 * D + 0.9, H), (s * (W + span / 2 + 0.3) / 2, 0, H / 2))
    f("s", 0, 0, (crown_ + 0.4 + H) / 2, 2 * W, 2 * D, H - crown_ - 0.4, RED_BRICK, 0.0)
    solid((span, 2 * D, H - crown_), (0, 0, (H + crown_) / 2))
    curve = arch_panel("s", 0, 0, span, crown_ + 0.4, zs, "mig", -D, D, RED_BRICK, inner=span - 0.02, n=22)
    # Intradós amb costelles de maó
    for o in (-1.5, 0.0, 1.5):
        ribs = [Vector((a * 0.985, -o, zs + (b - zs) * 0.985)) for a, b in curve]
        bars([([Vector((ribs[0].x, -o, 1.6))] + ribs + [Vector((ribs[-1].x, -o, 1.6))], (0, 1, 0))], 0.22, STONE_, 0.34)
    for face in "sn":
        # Rosca de pedra i escuts
        arch_band(face, curve, D, 0.95, 0.16, STONE_, feet=1.0)
        arch_band(face, [(a * 1.20, zs + (b - zs) * 1.20) for a, b in curve], D, 0.16, 0.24, STONE_)
        items = []
        for i in range(17):
            a = pi * (i + 0.5) / 17
            r = span / 2 + 0.48
            c = (r * cos(a), zs + r * sin(a))
            items.append((c[0], D + 0.17, c[1], 0.42, 0.14, 0.42))
        for u, o, z, *_ in items:
            add(flat(face, [(u + 0.23 * p, z + 0.27 * q) for p, q in ((-1, 0.9), (1, 0.9), (0.9, -0.2), (0, -1), (-0.9, -0.2))], o - 0.05, o + 0.09, STONE_, "Escut"))
        for s in (-1, 1):
            f(face, s * (span / 2 + 0.42), D + 0.12, zs - 1.05, 1.15, 0.46, 0.34, STONE_, 0.02)
            # Carcanyol amb fama alada
            u, z = s * 4.75, 13.7
            add(flat(face, [(s * 6.55, 11.0), (s * 6.55, 15.1), (s * 2.7, 15.1), (s * 4.3, 13.9), (s * 5.7, 12.4)], D - 0.03, D + 0.05, STONE_, "Carcanyol"))
            relief(face, u + s * 0.62 - 0.4, u + s * 0.62 + 0.4, D + 0.05, z - 1.35, 2.3, STONE_, 3, 0.9)
            for k in range(4):
                bars([([Vector(place(face, u + s * 0.7, D + 0.10, z + 0.35)), Vector(place(face, u - s * (0.2 + 0.25 * k), D + 0.14, z + 1.0 - 0.24 * k)), Vector(place(face, u - s * (0.9 - 0.12 * k), D + 0.10, z + 0.95 - 0.36 * k))], (0, -1, 0))], 0.20, STONE_, 0.10, taper=0.3)
            # Pilars: sòcol de pedra, plafó de maó en rombes entre dos cossos rodons
            c = s * (W + span / 2) / 2
            f(face, c, D + 0.10, 0.8, 4.3, 0.55, 1.6, MONT, 0.03)
            f(face, c, D + 0.14, 1.66, 4.45, 0.66, 0.16, STONE_, 0.02)
            for q in (-1, 1):
                x, y, _ = place(face, c + q * 1.42, D + 0.10, 0)
                turn([(0.72, 0), (0.72, 0.5), (0.60, 0.62), (0.60, 6.6)], RED_BRICK, (x, y, 1.7), segs=14, angle=35)
                turn([(0.60, 0), (0.72, 0.1), (0.72, 0.3), (0.60, 0.42), (0.60, 0.9), (0.72, 1.0), (0.72, 1.16), (0.60, 1.26)], STONE_, (x, y, 8.3), segs=14, angle=35)
                turn([(0.60, 0), (0.60, 7.9), (0.74, 8.05), (0.74, 8.4), (0.60, 8.5), (0.60, 9.4)], RED_BRICK, (x, y, 9.5), segs=14, angle=35)
                crown_finial(x, y, 18.7, 0.72)
                for zz in (4.6, 12.4):
                    turn([(0.60, 0), (0.64, 0.03), (0.64, 0.19), (0.60, 0.22)], STONE_, (x, y, zz), segs=14, angle=30)
            rows = []
            for k in range(9):
                for g in (-1, 1):
                    z0 = 2.6 + 0.62 * k
                    rows.append(([Vector(place(face, c - 0.75, D + 0.02, z0 + (0.62 if g < 0 else 0))), Vector(place(face, c + 0.75, D + 0.02, z0 + (0 if g < 0 else 0.62)))], (0, -1, 0)))
            bars(rows, 0.13, RED_BRICK, 0.16)
            f(face, c, D + 0.03, 11.6, 1.35, 0.10, 2.6, STONE_, 0.02)
            plain_shield(face, c, D + 0.08, 11.8, 0.95)
        # Fris de pedra amb la processó, cornisa i escut central
        f(face, 0, D + 0.06, 16.05, 2 * W + 0.1, 0.34, 1.75, STONE_, 0.02)
        relief(face, -5.6, 5.6, D + 0.22, 15.32, 1.42, STONE_, 7)
        for s in (-1, 1):
            relief(face, s * 7.05 - 0.62, s * 7.05 + 0.62, D + 0.22, 15.32, 1.35, STONE_, 9, 0.6)
        moulding(face, -W - 0.05, W + 0.05, D + 0.2, 17.0, CORNICE)
        boxes(face, [(-W + 0.4 + i * (2 * W - 0.8) / 22, D + 0.14, 14.98, 0.26, 0.42, 0.34) for i in range(23)], RED_BRICK)
        boxes(face, [(-4.9 + i * 0.98, D - 0.2, 17.85, 0.55, 0.5, 0.75) for i in range(11) if abs(i - 5) > 1], STONE_)
    f("s", 0, 0, 17.42, 2 * W + 0.6, 2 * D + 0.9, 0.2, STONE_, 0.03)
    for face in "sn":
        shield(face, 0, D - 0.25, 18.35, 1.0, STONE_)
    f("s", 0, 0, 18.3, 1.5, 2 * D - 0.55, 1.7, STONE_, 0.04)
    for face, s in (("e", 1), ("w", -1)):
        f(face, 0, W + 0.12, 0.8, 4.7, 0.42, 1.6, MONT, 0.03)
        for u in (-1.75, 1.75):
            f(face, u, W + 0.10, 8.4, 0.75, 0.34, 13.6, RED_BRICK, 0.0)
        for z in (5.4, 9.2, 13.6):
            f(face, 0, W + 0.14, z, 4.5, 0.46, 0.34, STONE_, 0.02)
        f(face, 0, W + 0.06, 16.05, 4.8, 0.34, 1.75, STONE_, 0.02)
        relief(face, -2.1, 2.1, W + 0.22, 15.32, 1.4, STONE_, 12)
        moulding(face, -D - 0.1, D + 0.1, W + 0.2, 17.0, CORNICE)
        archivolt(face, 0, 11.4, 1.5, W, 0.22, 0.10, STONE_, n=10)
        f(face, 0, W + 0.01, 10.6, 1.5, 0.06, 1.6, DARK, 0.0)
        patch(face, 0.4, W, 3.8, 1.8, 1.6, 4, RUIN)
    # Banderes de les illes que hi pacten, i una taula de tracte a sota
    for i, (u, kind) in enumerate(((-2.9, "forn"), (-0.95, "aigua"), (1.0, "hort"), (2.95, "metro"))):
        z = zs + ((span / 2) ** 2 - u ** 2) ** 0.5 - 0.35
        pipe([(u - 0.55, 0, z), (u - 0.55, 0, z + 0.62)], 0.012, ROPE, 0.0, 5)
        pipe([(u + 0.55, 0, z), (u + 0.55, 0, z + 0.62)], 0.012, ROPE, 0.0, 5)
        island_flag("s", u, -0.06, z, 1.35, 3.0 + 0.4 * (i % 2), kind, i, rod=TIMBER)
    anchor("npc", (0, 0, 0))
    anchor("npc", (3.6, -3.4, 0))
    anchor("light", (0, 0, 8.0))


# --- Santa Maria del Mar ---------------------------------------------------------------------

def pointed(face, u, z0, w, h, o0, o1, W, H, mat=MONT, n=10):
    """Paret de `W` × `H` (base a `z0`) amb una obertura apuntada de `w` × `h`."""
    zs = z0 + h - w * 0.80
    for s in (-1, 1):
        f(face, u + s * (W + w) / 4, (o0 + o1) / 2, z0 + H / 2, (W - w) / 2, o1 - o0, H, mat, 0.0)
    f(face, u, (o0 + o1) / 2, z0 + (h + 0.12 + H) / 2, w, o1 - o0, H - h - 0.12, mat, 0.0)
    return arch_panel(face, u, zs, w, z0 + h + 0.12 - zs, zs, "apuntat", o0, o1, mat, inner=w - 0.01, n=n)


def oct_tower(x, y, r, top):
    """Torre octogonal: fust llis, dos cossos amb finestres apuntades i coronament obert."""
    side = 2 * r * 0.41421
    ring_ = lambda q: [(x + q / cos(pi / 8) * cos(pi / 8 + tau * i / 8), y + q / cos(pi / 8) * sin(pi / 8 + tau * i / 8)) for i in range(8)]
    add(prism_xy(ring_(r), 0, 16.5, MONT))
    prof = closed_profile(((0.02, 0.0), (0.16, 0.10), (0.18, 0.26), (0.05, 0.40)))
    for z in (5.2, 10.6, 16.4, 21.6, 27.8):
        sweep(ring_(r), z, prof, PALE)
    add(prism_xy(ring_(r + 0.16), 0, 1.0, MONT))
    add(prism_xy(ring_(r - 0.55), 16.5, 21.6, DARK))
    for i in range(8):
        with group((x, y, 0), (0, 0, tau * i / 8)):
            pointed("s", 0, 16.7, 0.62, 3.6, r - 0.5, r, side, 5.0, n=6)
            pointed("s", 0, 21.9, 1.05, 5.0, r - 0.42, r, side, 6.0, n=8)
            bars([[place("s", 0, r - 0.2, 21.9), place("s", 0, r - 0.2, 26.4)]], 0.10, PALE)
            f("s", 0, r - 0.2, 24.0, 1.05, 0.12, 0.12, PALE, 0.0)
            # Gablet de remat
            add(flat("s", [(-side / 2, 28.2), (side / 2, 28.2), (0, 29.7)], r - 0.30, r - 0.05, MONT, "Gablet"))
    for a, b in ring_(r - 0.05):
        f("s", a, -b, 28.95, 0.34, 0.34, 1.5, PALE, 0.02)
        add(loft([[(a + sx * q, b + sy * q, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for q, z in ((0.20, 29.7), (0.02, 30.7))], "Agulla", PALE))
    add(prism_xy(ring_(r - 0.1), 27.9, 28.2, MONT))
    add(prism_xy(ring_(r - 0.45), 21.6, 21.95, MONT))
    solid((2 * r, 2 * r * 0.62, top), (x, y, top / 2))
    solid((2 * r * 0.62, 2 * r, top), (x, y, top / 2))


@asset("BCN_SantaMariaMar", "Santa Maria del Mar, façana", "edifici", "barcelona", budget=26000)
def santa_maria():
    """21,5 × 8 m i 31 m d'alt. El portal és obert: es passa cap a la nau, que comença a l'esquena i està esfondrada."""
    Y, top = -1.2, 20.8           # pla de façana i alçada del mur
    o = -Y
    door_w, door_h = 2.6, 5.2
    wall_o = o - 1.3
    # Mur central amb el portal i la rosassa
    R, zr = 3.1, 14.9
    pointed("s", 0, 0, door_w, door_h, wall_o, o, 11.0, 9.6)
    add(wall("s", -5.5, 5.5, 9.6, top, wall_o, o, MONT, [(0, zr, 2 * R, 2 * R)], None, 0.0))
    for i in range(4):
        # Carcanyols de la rosassa
        a0 = pi / 2 * i
        cx, cz = (1 if i in (0, 3) else -1) * R, (1 if i in (0, 1) else -1) * R
        pts = [(cx, zr + cz)] + [(R * cos(a0 + pi / 2 * k / 7), zr + R * sin(a0 + pi / 2 * k / 7)) for k in range(8)]
        add(flat("s", pts, wall_o, o, MONT, "Carcanyol"))
    for s in (-1, 1):
        solid(((11.0 - door_w) / 2, 1.3, top), (s * (5.5 + door_w / 2) / 2, Y + 0.65, top / 2))
    solid((door_w, 1.3, top - door_h), (0, Y + 0.65, (top + door_h) / 2))
    # Rosassa: anells, setze raigs i lòbuls
    circ = lambda r, c=(0, 0), n=32: [Vector(place("s", c[0] + r * cos(tau * i / n), 0, zr + c[1] + r * sin(tau * i / n))) for i in range(n + 1)]
    push = lambda pts, q: [p + Vector((0, -q, 0)) for p in pts]
    bars([(push(circ(R + 0.12), o + 0.02), (0, -1, 0))], 0.42, PALE, 0.36, shade=50)
    bars([(push(circ(R - 0.20), o - 0.25), (0, -1, 0))], 0.50, PALE, 0.5, shade=50)
    items = [push(circ(0.62, n=14), o - 0.4), push(circ(1.72, n=28), o - 0.4)]
    for i in range(12):
        a = tau * i / 12
        q = tau / 24
        p = lambda r, t: Vector(place("s", r * cos(t), o - 0.4, zr + r * sin(t)))
        items += [[p(0.62, a), p(1.72, a)], [p(1.72, a), p(2.25, a + q * 0.35), p(2.62, a + q), p(2.9, a + q)], [p(1.72, a + 2 * q), p(2.25, a + q * 1.65), p(2.62, a + q)]]
        items.append(push(circ(0.20, (2.28 * cos(a + q * 0), 2.28 * sin(a + q * 0)), 8), o - 0.4))
    bars([(it, (0, -1, 0)) for it in items], 0.11, PALE, 0.26)
    glass = ("MAT_StainedBlue", "MAT_StainedAmber")
    for i in range(12):
        a0, a1 = tau * i / 12, tau * (i + 1) / 12
        if i in (4, 9):
            continue
        for r0, r1, k in ((0.62, 1.72, 0), (1.72, 2.86, 1)):
            add(flat("s", [(r * cos(a), zr + r * sin(a)) for r, a in ((r0, a0), (r1, a0), (r1, (a0 + a1) / 2), (r1, a1), (r0, a1))], o - 0.42, o - 0.39, glass[(i + k) % 2], "Vitrall"))
    # Portal: arquivoltes, timpà obert, gablet i pinacles
    base_c = [(a, door_h - door_w * 0.80 + b) for a, b in arc_curve("apuntat", door_w, 12)]
    for k in range(4):
        g = 1 + 0.20 * k
        c = [(a * g, door_h - door_w * 0.80 + (b - door_h + door_w * 0.80) * g) for a, b in base_c]
        arch_band("s", c, o + 0.02 + 0.17 * k, 0.24, 0.20, PALE if k % 2 else MONT, feet=door_h - door_w * 0.80)
    for s in (-1, 1):
        bars([([Vector(place("s", s * 2.9, o + 0.55, 5.2)), Vector(place("s", 0, o + 0.55, 9.3))], (0, -1, 0))], 0.30, PALE, 0.7)
        f("s", s * 2.85, o + 0.45, 3.3, 0.62, 0.95, 6.6, MONT, 0.03)
        add(loft([[place("s", s * 2.85 + sx * q, o + 0.45 + sy * q, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for q, z in ((0.42, 6.5), (0.42, 6.75), (0.30, 6.8), (0.04, 8.9))], "Pinacle", PALE))
        ball(0.12, place("s", s * 2.85, o + 0.45, 8.95), PALE, segs=8)
        solid((0.7, 0.95, 6.6), (s * 2.85, -o - 0.45, 3.3))
        # Nínxols amb els dos sants
        robed(place("s", s * 4.35, o + 0.34, 3.1), 0, 1.05, PALE, 1100)
        f("s", s * 4.35, o + 0.30, 3.0, 0.8, 0.66, 0.22, PALE, 0.03)
        f("s", s * 4.35, o + 0.18, 2.72, 0.5, 0.36, 0.36, PALE, 0.05)
        add(loft([[place("s", s * 4.35 + a * q, o + b * q, z) for a, b in ((-0.45, 0), (-0.32, 0.6), (0.32, 0.6), (0.45, 0))] for q, z in ((1, 5.45), (1, 5.65), (0.72, 5.9), (0.08, 7.0))], "Dosser", PALE))
    add(flat("s", [(-2.75, 5.3), (-1.75, 5.3), (0, 7.4), (1.75, 5.3), (2.75, 5.3), (0, 9.15)], o - 0.02, o + 0.35, MONT, "Gablet"))
    ring(0.42, 0.09, place("s", 0, o + 0.36, 8.05), PALE, (pi / 2, 0, 0), 14, 6)
    ball(0.24, place("s", 0, o + 0.6, 9.3), PALE, segs=8)
    f("s", 0, o + 0.62, 9.85, 0.14, 0.14, 1.3, PALE, 0.0)
    f("s", 0, o + 0.62, 10.05, 0.66, 0.13, 0.14, PALE, 0.0)
    # Galeria cega sota la rosassa i herba a les cornises
    for i in range(9):
        u = -3.52 + 0.88 * i
        c = [(u + a, 10.85 + b) for a, b in arc_curve("apuntat", 0.62, 6)]
        bars([([Vector(place("s", u + 0.36, o + 0.04, 10.1))] + [Vector(place("s", a * 1.0 + (0.05 if a > u else -0.05), o + 0.04, b)) for a, b in c] + [Vector(place("s", u - 0.36, o + 0.04, 10.1))], (0, -1, 0))], 0.12, PALE, 0.16)
        f("s", u, o + 0.006, 10.62, 0.60, 0.03, 1.02, STONE_DARK, 0.0)
    rng = Random(12)
    foliage([place("s", rng.gauss(-2.2, 1.0), o + rng.uniform(0.12, 0.34), 9.98 + rng.random() * 0.25) for _ in range(90)] + [place("s", rng.gauss(2.6, 0.7), o + rng.uniform(0.15, 0.4), top + 0.06 + rng.random() * 0.3) for _ in range(80)], 4, (0.22, 0.42), droop=0.12)
    # Contraforts, motllures horitzontals i ampit
    for s in (-1, 1):
        f("s", s * 4.75, o + 0.40, 15.1, 1.05, 0.86, 11.0, MONT, 0.03)
        for z in (12.6, 16.2):
            f("s", s * 4.75, o + 0.44, z, 1.2, 1.0, 0.22, PALE, 0.02)
        add(loft([[place("s", s * 4.75 + sx * q, o + 0.40 + sy * q * 0.8, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for q, z in ((0.58, 20.6), (0.58, 20.85), (0.42, 20.9), (0.05, 23.2))], "Pinacle", PALE))
    moulding("s", -5.5, 5.5, o, 9.55, ((0.05, 0.0), (0.30, 0.10), (0.34, 0.26), (0.10, 0.42)), PALE)
    moulding("s", -5.5, 5.5, o, top - 0.3, CORNICE, PALE)
    f("s", 0, (wall_o + o) / 2, top + 0.45, 9.2, 0.5, 0.9, MONT, 0.02)
    f("s", 0, (wall_o + o) / 2, top + 0.94, 9.3, 0.66, 0.10, PALE, 0.0)
    for s in (-1, 1):
        oct_tower(s * 7.95, 0.9, 2.55, 27.8)
        f("s", s * 5.5, 0.0, 10.4, 1.2, 1.4, 20.8, MONT, 0.0)
    steps("s", 0, o + 0.9, 7.6, 3, 0.16, 0.36)
    f("s", 0, o + 0.42, 0.24, 7.6, 1.0, 0.48, MONT, 0.02)
    solid((7.6, 1.0, 0.48), (0, -o - 0.42, 0.24))
    f("s", 0, -0.3, 0.24, 10.8, 3.2, 0.47, MONT, 0.0)
    solid((10.8, 3.2, 0.47), (0, 0.3, 0.24))
    # Esquena: arrencada de la nau, amb pilars octogonals i nervis trencats
    for s in (-1, 1):
        x = s * 3.6
        add(prism_xy([(x + 0.62 * cos(pi / 8 + tau * i / 8), 0.55 + 0.62 * sin(pi / 8 + tau * i / 8)) for i in range(8)], 0.4, 16.2, MONT))
        add(loft([[(x + sx * q, 0.55 + sy * q, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for q, z in ((0.60, 16.0), (0.86, 16.5), (0.86, 16.8))], "Capitell", PALE))
        solid((1.2, 1.2, 16.4), (x, 0.55, 8.4))
        bars([[Vector((x, 0.55, 16.7)), Vector((x * 0.93, 1.6, 18.6)), Vector((x * 0.80, 3.0, 20.0))], [Vector((x, 0.55, 16.7)), Vector((x * 0.80, 0.8, 18.7)), Vector((x * 0.45, 1.3, 20.1)), Vector((0, 1.7, 20.7))]], 0.42, PALE, 0.5, caps=True)
        f("n", s * 5.45, 2.4, 6.2, 0.9, 3.4, 12.4, MONT, 0.0)
        for k in range(4):
            f("n", s * (5.45 + 0.05 * (k % 2)), 3.6 + 0.35 * k, 5.6 - 1.45 * k + 0.2, 0.84, 0.9, 11.2 - 2.9 * k, MONT, 0.03)
        solid((0.95, 4.6, 8.0), (s * 5.45, 2.9, 4.0))
    debris(-2.6, 3.7, 1.7, 0.75, 3, 12, (MONT, PALE), 0.0)
    creeper("n", -5.0, 2.0 + 0.3, 0.5, 14.0, 2.6, 420, 6)
    # Refugi de la gent del barri: draps al portal i ciris
    for s in (-1, 1):
        sheet(lambda a, b: Vector((s * (0.62 + 0.62 * a), Y + 0.75 + 0.06 * sin(a * 11), 3.3 - 2.9 * b)), 8, 3, 0.012, RED if s < 0 else SAND)
    bars([[(-1.3, Y + 0.75, 3.3), (1.3, Y + 0.75, 3.3)]], 0.05, TIMBER, caps=True)
    for i, (x, h_) in enumerate(((-1.95, .34), (-2.1, .22), (-2.25, .28), (2.0, .30), (2.2, .18))):
        add(L.cylinder(0.045, h_, (x, Y - 0.75, 0.48 + h_ / 2), mat_name="MAT_KcWaxCandle", segments=7))
        ball(0.028, (x, Y - 0.75, 0.52 + h_), "MAT_KcLampCandle", (0.8, 0.8, 1.7), 6)
    anchor("light", (2.0, Y - 0.9, 1.0))
    anchor("light", (-2.0, Y - 0.9, 1.0))
    anchor("door", (0, Y - 0.9, 0.48), 0, door_w - 0.2, 3.0)
    anchor("npc", (1.6, Y - 2.4, 0))


# --- Columna del navegant ----------------------------------------------------------------------

def lion(x, y, z, yaw, s=1.0, mat=BRONZE):
    """Lleó dret de bronze, esculpit i fos en una pell."""
    sp = lambda r, c, k=(1, 1, 1): L.sphere(r, c, mat_name=mat, scale=k, segments=12, rings=8)
    parts = [sp(0.34, (0, 0.55, 0.98), (0.85, 1.25, 1.0)), sp(0.36, (0, -0.25, 1.02), (0.9, 1.2, 1.08)), sp(0.30, (0, 0.15, 0.95), (0.85, 1.5, 0.9)),
             sp(0.47, (0, -0.66, 1.36), (0.92, 0.78, 1.08)), sp(0.22, (0, -0.98, 1.44), (0.9, 1.0, 1.0)), sp(0.13, (0, -1.18, 1.36), (1.0, 1.1, 0.8))]
    for q in (-1, 1):
        parts.append(tube([(q * 0.17, -0.40, 0.95), (q * 0.19, -0.52 - 0.12 * q, 0.5), (q * 0.19, -0.50 - 0.16 * q, 0.10), (q * 0.19, -0.66 - 0.16 * q, 0.05)], 0.12, mat, 3, 8, 0.10))
        parts.append(tube([(q * 0.18, 0.66, 0.95), (q * 0.21, 0.52, 0.55), (q * 0.20, 0.78, 0.32), (q * 0.20, 0.66, 0.05), (q * 0.20, 0.52, 0.05)], 0.13, mat, 3, 8, 0.09))
        parts.append(sp(0.07, (q * 0.17, -0.86, 1.64)))
    parts.append(tube([(0, 0.92, 1.05), (0, 1.15, 0.85), (0.05, 1.18, 0.45), (0.12, 1.32, 0.28)], 0.05, mat, 3, 6, 0.06))
    obj = fuse(parts, mat, 0.045, 620, 3)
    obj.location, obj.rotation_euler, obj.scale = (x, y, z), (0, 0, yaw), (s, s, s)
    return add(obj)


def mariner(z, s=1.0, mat=BRONZE):
    """El navegant: capa llarga, gorra i el braç dret estès, que assenyala el mar (cap a -Y)."""
    rows, n = [], 28
    for zz, rx, ry, amp in ((0.0, .30, .27, .045), (0.3, .30, .28, .045), (0.8, .27, .25, .035), (1.05, .23, .20, .02), (1.30, .26, .19, .01), (1.46, .25, .16, 0), (1.55, .12, .11, 0), (1.66, .075, .08, 0)):
        rows.append([((rx + amp * sin(t * 7 + zz * 2)) * cos(t), (ry + amp * sin(t * 7 + zz * 2)) * sin(t) + 0.03 * (1 - zz), zz) for t in (tau * i / n for i in range(n))])
    parts = [loft(rows, "Capa", mat), L.sphere(0.115, (0, -0.02, 1.76), mat_name=mat, scale=(0.88, 1.0, 1.2), segments=12, rings=10),
             L.sphere(0.15, (0, 0.02, 1.87), mat_name=mat, scale=(1.05, 1.1, 0.42), segments=12, rings=8), L.sphere(0.04, (0, -0.14, 1.74), mat_name=mat, segments=8, rings=6),
             tube([(-0.22, 0, 1.45), (-0.27, -0.28, 1.44), (-0.22, -0.62, 1.53), (-0.20, -0.80, 1.58)], 0.075, mat, 3, 8, 0.045), tube([(-0.20, -0.78, 1.58), (-0.19, -0.98, 1.61)], 0.028, mat, 1, 6),
             tube([(0.22, 0, 1.45), (0.33, -0.02, 1.20), (0.26, -0.22, 1.08)], 0.075, mat, 3, 8, 0.05), tube([(0.24, -0.26, 0.92), (0.26, -0.24, 1.34)], 0.045, mat, 1, 8)]
    for q in (-1, 1):
        parts.append(tube([(q * 0.12, -0.10, 0.45), (q * 0.13, -0.16, 0.06), (q * 0.13, -0.34, 0.04)], 0.08, mat, 2, 8, 0.06))
        parts.append(L.sphere(0.06, (q * 0.10, 0.03, 1.70), mat_name=mat, scale=(0.8, 1, 1.4), segments=8, rings=6))
    obj = fuse(parts, mat, 0.026, 1500, 2)
    obj.location, obj.scale = (0, 0, z), (s, s, s)
    return add(obj)


@asset("BCN_ColumnaNavegant", "Columna del navegant", "edifici", "barcelona", budget=22000)
def columna():
    """12 m de diàmetre i 38 m d'alt. Graderia, vuit lleons i fust de ferro colat; a la corona hi ha un punt de guaita."""
    for i in range(4):
        r = 6.0 - 0.38 * i
        turn([(0, 0), (r, 0), (r, 0.17), (0, 0.17)], MONT, (0, 0, 0.17 * i), segs=32, angle=30)
        for a in (0, 45):
            solid((r * 1.80, r * 0.82, 0.17), (0, 0, 0.17 * i + 0.085), a)
            solid((r * 0.82, r * 1.80, 0.17), (0, 0, 0.17 * i + 0.085), a)
    z0 = 0.68
    oct_ = lambda q: [(q / cos(pi / 8) * cos(pi / 8 + tau * i / 8), q / cos(pi / 8) * sin(pi / 8 + tau * i / 8)) for i in range(8)]
    add(prism_xy(oct_(2.9), z0, 4.3, MONT, 0.03))
    sweep(oct_(2.9), z0, closed_profile(((0.10, 0.0), (0.16, 0.10), (0.16, 0.42), (0.02, 0.56))), PALE)
    sweep(oct_(2.9), 3.95, closed_profile(((0.02, 0.0), (0.14, 0.10), (0.24, 0.22), (0.24, 0.40), (0.0, 0.46))), PALE)
    for i in range(8):
        a = tau * i / 8
        with group((0, 0, 0), (0, 0, a)):
            f("s", 0, 2.92, 2.6, 1.75, 0.08, 1.95, CAST, 0.02)
            relief("s", -0.75, 0.75, 2.95, 1.75, 1.55, BRONZE, i, 0.42)
        b = a + pi / 8
        x, y = 4.05 * cos(b), 4.05 * sin(b)
        with group((x, y, 0), (0, 0, b + pi / 2)):
            f("s", 0, 0, z0 + 0.42, 0.95, 2.1, 0.84, MONT, 0.03)
            f("s", 0, 0, z0 + 0.87, 1.05, 2.2, 0.10, PALE, 0.02)
        if i != 5:
            lion(4.1 * cos(b), 4.1 * sin(b), z0 + 0.90, b + pi / 2, 0.82)
        solid((2.0, 0.9, 1.9), (x, y, z0 + 0.95), b * 180 / pi)
    # Cos en creu amb quatre contraforts i figures assegudes
    add(prism_xy(oct_(1.75), 4.3, 9.4, MONT, 0.03))
    for i in range(4):
        a = pi / 2 * i
        with group((0, 0, 0), (0, 0, a)):
            prof = [(1.4, 4.35), (3.0, 4.35), (3.0, 5.2), (2.75, 5.35), (2.6, 7.4), (2.2, 8.3), (1.5, 8.9)]
            add(loft([[place("s", d, a_, b_) for a_, b_ in prof] for d in (-0.52, 0.52)], "Contrafort", MONT))
            volute("s", 0.0, 2.25, 7.9, 0.42, 1, PALE, depth=0.3)
            f("s", 0, 3.12, 5.0, 1.2, 0.9, 0.24, PALE, 0.02)
            robed(place("s", 0, 3.10, 5.12), 0, 0.92, PALE, 700, i % 2 == 0)
        with group((0, 0, 0), (0, 0, a + pi / 4)):
            plain_shield("s", 0, 1.75, 6.9, 1.25, CAST)
    sweep(oct_(1.75), 9.1, closed_profile(((0.02, 0.0), (0.14, 0.10), (0.34, 0.24), (0.34, 0.42), (0.0, 0.50))), PALE)
    solid((5.4, 5.4, 4.2), (0, 0, z0 + 2.0))
    solid((3.6, 3.6, 5.0), (0, 0, 7.0))
    # Fust de ferro estriat, amb faixes d'ornament
    turn([(1.45, 0), (1.55, 0.12), (1.40, 0.36), (1.22, 0.5), (1.30, 0.68), (1.06, 0.86)], CAST, (0, 0, 9.55), segs=20, angle=40)
    rows = []
    for z, r in ((10.35, 1.02), (14.0, 1.0), (20.0, 0.93), (27.4, 0.82)):
        rows.append([((r - (0.055 if j % 2 else 0.0)) * cos(tau * j / 40), (r - (0.055 if j % 2 else 0.0)) * sin(tau * j / 40), z) for j in range(40)])
    L._shade(add(loft(rows, "Fust", CAST)), 25.0)
    for z, r, k in ((13.0, 1.02, 1.5), (19.4, 0.95, 0.9), (26.2, 0.85, 0.8)):
        turn([(r - 0.03, 0), (r + 0.10, 0.05), (r + 0.10, 0.16), (r + 0.03, 0.2), (r + 0.03, k - 0.2), (r + 0.10, k - 0.16), (r + 0.10, k - 0.05), (r - 0.03, k)], CAST, (0, 0, z), segs=20, angle=35)
        for i in range(6):
            a = tau * i / 6
            with group((0, 0, 0), (0, 0, a)):
                add(flat("s", [(0.0, z + k * 0.25), (0.20, z + k * 0.5), (0.0, z + k * 0.78), (-0.20, z + k * 0.5)], r, r + 0.10, BRONZE, "Rombe"))
    # Capitell de fulles, corona, mitja esfera i figura
    turn([(0.80, 0), (0.92, 0.10), (0.80, 0.22), (0.84, 1.1), (1.10, 1.8), (1.35, 2.05)], CAST, (0, 0, 27.3), segs=20, angle=50)
    leaves = []
    for row, (z, h, out) in enumerate(((27.5, 1.0, 0.42), (28.1, 1.15, 0.62))):
        for i in range(10):
            a = tau * (i + 0.5 * row) / 10
            c, s_ = cos(a), sin(a)
            leaves.append(([Vector(((0.82 + q * out) * c, (0.82 + q * out) * s_, z + k * h)) for q, k in ((0.0, 0.0), (0.12, 0.45), (0.40, 0.85), (0.85, 1.0), (1.0, 0.78))], (c, s_, 0)))
    bars(leaves, 0.36, CAST, 0.07, taper=0.5)
    f("s", 0, 0, 29.46, 2.9, 2.9, 0.26, CAST, 0.03)
    turn([(1.65, 0), (1.75, 0.06), (1.75, 0.16), (1.2, 0.2), (0, 0.2)], CAST, (0, 0, 29.56), segs=20, angle=30)
    ring_ = [(1.62 * cos(tau * i / 12), 1.62 * sin(tau * i / 12)) for i in range(12, -1, -1)]
    forja([(x, y) for x, y in reversed(ring_)], 29.74, 1.0, 0.24, CAST, 0, "o", 0.85, posts=False)
    turn([(1.02, 0), (1.05, 0.10), (0.92, 0.55), (0.62, 0.95), (0.40, 1.1), (0, 1.12)], CAST, (0, 0, 29.74), segs=18, angle=60)
    mariner(30.80, 2.55)
    for z in (13.0, 21.0):
        solid((1.9, 1.9, 8.0), (0, 0, z + 0.8))
    solid((3.2, 3.2, 0.5), (0, 0, 29.5))
    solid((1.4, 1.4, 5.2), (0, 0, 32.4))
    # La gent del port: escala de corda, garita de lona i caixes al peu
    for x in (-0.18, 0.18):
        pipe([(x, -1.62, 29.8), (x, -1.70, 24.0), (x, -1.45, 15.0), (x, -1.62, 9.6)], 0.018, ROPE, 0.1, 5)
    boxes("s", [(0, 1.62 + 0.08 * sin(pi * min(1.0, (29.7 - z) / 6)) - 0.17 * sin(pi * min(1.0, max(0.0, (24 - z) / 15))), z, 0.40, 0.03, 0.035) for z in (9.9 + 0.42 * k for k in range(47))], TIMBER)
    sheet(lambda a, b: Vector((1.5 * cos(a * 2.6 + 0.3), 1.5 * sin(a * 2.6 + 0.3), 30.72 - 1.0 * b)) * 1.0 + Vector((0.12 * cos(a * 2.6 + .3), 0.12 * sin(a * 2.6 + .3), 0)), 9, 3, 0.012, "MAT_KcTarpOrange")
    island_pole(-1.45, 0.6, 29.7, 3.2, "aigua", 1.5, 0.95, 2.6, 4)

    anchor("npc", (1.2, -4.9 - 0.9, 0.34))
    anchor("npc", (0.95, 0.85, 29.76))
    anchor("climb", (0, -1.8, 9.6))
    anchor("light", (0, -1.7, 30.4))
