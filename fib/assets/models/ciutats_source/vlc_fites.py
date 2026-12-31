"""Puerto Hundido, fites gòtiques: Torres de Serrans, Micalet i Llotja de la Seda (a dos terços)."""
from vlc_parts import *  # noqa: F401,F403


@asset("VLC_TorresSerrans", "Torres de Serrans", "infra", "valencia", budget=26000)
def serrans():
    """23 × 14 m i 21 m d'alt. S'hi passa per sota (terra a 0,60 m) i una escala al darrere puja a la terrassa, a 5,28 m."""
    zt, hb = 5.28, 13.2
    base = [(-3.7, 2.0), (-3.7, -3.85), (-1.55, -6.0), (1.55, -6.0), (3.7, -3.85), (3.7, 2.0)]
    front = [(-3.7, -1.2), (-3.7, -3.85), (-1.55, -6.0), (1.55, -6.0), (3.7, -3.85), (3.7, -1.2)]
    for s in (-1, 1):
        cx = s * 7.3
        at = lambda pts, cx=cx: [(x + cx, y) for x, y in pts]
        # Cos massís del davant, amb talús al peu
        prism(at(front), 0.0, hb, COURSE)
        prism(offset(at(front), 0.42), 0.0, 1.35, GODELLA, taper=0.985)
        prism(offset(at(front), 0.22), 1.30, 1.75, GODELLA, taper=0.97)
        for z in (5.1, 9.7):
            edges(at(front), lambda i, ln: moulding("s", -ln / 2, ln / 2, 0.0, z, STRING, GODELLA, True), False)
        # Darrere obert: dues sales gòtiques l'una sobre l'altra
        holes = [rect_hole(cx, zt, 4.6, 4.25), rect_hole(cx, 10.0, 3.6, 2.98)]
        add(wall("n", cx - 3.7, cx + 3.7, 0, hb, 1.45, 2.0, COURSE, holes, None, 0.0))
        for (z, w, h_) in ((zt, 4.6, 4.25), (10.0, 3.6, 2.98)):
            c = arch_panel("n", cx, z, w, h_, z + h_ - rise_of(w), "apuntat", 1.45, 2.0, COURSE, None, 10)
            arch_band("n", c, 2.0, 0.22, 0.08, GODELLA, 0.4)
            box((7.0, 3.1, 0.20), (cx, 0.15, z - 0.10), GODELLA, 0.0, segs=1)
            box((6.5, 0.10, h_ + 0.1), (cx, -1.16, z + h_ / 2), STONE_DARK, 0.0, segs=1)
            for q in (-1, 1):                    # nervis de la volta contra el mur del fons
                k = [(cx + q * w * 0.5 * (1 - i / 5), 1.40 - 2.45 * i / 5, z + 0.6 + (h_ - 0.75) * sin(pi / 2 * i / 5) ** 0.8) for i in range(6)]
                add(tube(k, 0.09, GODELLA, 1, 5))
                add(tube([(a, 0.5 - b, z_) for a, b, z_ in k], 0.09, GODELLA, 1, 5))
            ball(0.20, (cx, -1.02, z + h_ - 0.10), GODELLA, segs=8)
        for q in (-1, 1):
            box((0.55, 3.2, hb), (cx + q * 3.425, 0.10, hb / 2), COURSE, 0.0, segs=1)
            solid((0.6, 3.2, hb), (cx + q * 3.4, 0.10, hb / 2))
        box((6.4, 3.2, 0.3), (cx, 0.10, hb - 0.15), COURSE, 0.0, segs=1)
        solid((7.4, 3.2, hb - 9.6), (cx, 0.4, (hb + 9.6) / 2))
        solid((7.4, 3.2, zt), (cx, 0.4, zt / 2))
        solid((7.4, 2.7, hb), (cx, -2.5, hb / 2))
        solid((4.6, 2.2, hb), (cx, -4.9, hb / 2))
        # Matacà i coronament baix
        full = at(base)
        edges(full, lambda i, ln: corbels(-ln / 2 + 0.12, ln / 2 - 0.12, 0.0, hb + 0.55, 0.55, 1.05, 1.28, 0.42, GODELLA))
        belt = offset(full, 0.62)
        prism(belt, hb + 0.50, hb + 1.45, COURSE)
        miss = {-1: {2: (1,), 4: (0, 1)}, 1: {1: (2, 3), 2: (0,)}}[s]
        edges(belt, lambda i, ln: crenels(-ln / 2 + 0.05, ln / 2 - 0.05, 0.0, hb + 1.42, 0.42, 0.72, 0.55, 0.85, COURSE, "s", skip=miss.get(i, ())))
        # Cos alt reculat
        up = offset(full, -0.75)
        prism(up, hb + 1.40, 19.3, COURSE)
        edges(up, lambda i, ln: moulding("s", -ln / 2, ln / 2, 0.0, 17.0, STRING, GODELLA, True))
        edges(up, lambda i, ln: corbels(-ln / 2 + 0.1, ln / 2 - 0.1, 0.0, 19.45, 0.35, 0.60, 1.25, 0.38, GODELLA))
        crest = offset(up, 0.40)
        prism(crest, 19.40, 20.15, COURSE)
        miss2 = {-1: {1: (0,)}, 1: {3: (0, 1), 0: (2,)}}[s]
        edges(crest, lambda i, ln: crenels(-ln / 2 + 0.05, ln / 2 - 0.05, 0.0, 20.12, 0.38, 0.62, 0.48, 0.78, COURSE, "s", skip=miss2.get(i, ())))
        solid((6.0, 6.0, 20.1 - hb), (cx, -2.0, (20.1 + hb) / 2))
        # Espitlleres i finestres gòtiques petites
        for z in (3.2, 7.3, 11.3):
            f("s", cx, 6.005, z, 0.34, 0.05, 1.25, GODELLA, 0.0)
            f("s", cx, 6.02, z, 0.13, 0.05, 0.95, DARK, 0.0)
        with group((cx, 0, 0)):
            f("s", 0, 5.33, 18.1, 0.95, 0.06, 1.5, GODELLA, 0.0)
            f("s", 0, 5.345, 18.05, 0.55, 0.06, 1.15, DARK, 0.0)
        tide_pts = offset(at(base), 0.42)
        waterline(tide_pts, 7 + s, 1.02, 0.9, True)
        f("n", cx, 2.0 - 0.02, 1.75, 1.15, 0.10, 2.3, SLEEPER, 0.0)
        for k in range(4):
            f("n", cx - 0.42 + 0.28 * k, 2.04, 1.75, 0.25, 0.05, 2.2, PLANKG, 0.0)
    # Cos central: portal de mig punt, escuts i galeria calada
    w, hg = 3.3, 5.0
    add(wall("s", -3.75, 3.75, 0, 11.6, 3.3, 4.25, COURSE, [rect_hole(0, 0, w, hg)], None, 0.0))
    c = arch_panel("s", 0, 0, w, hg, hg - 1.68, "mig", 3.3, 4.25, COURSE, None, 14)
    arch_band("s", c, 4.25, 0.95, 0.06, GODELLA, 2.6)
    arch_band("s", [(a * 1.62, 3.32 + (b - 3.32) * 1.62) for a, b in c], 4.29, 0.14, 0.12, GODELLA, 0.0)
    for i in range(1, 14):                       # juntes radials de les dovelles
        a = pi * i / 14
        p, q = (1.68 * cos(a), 3.32 + 1.62 * sin(a)), (2.55 * cos(a), 3.32 + 2.55 * sin(a))
        add(bar3((p[0], -4.315, p[1]), (q[0], -4.315, q[1]), 0.025, 0.02, STONE_DARK, 0.0))
    for u, s_ in ((-1.9, 0.62), (0.0, 0.80), (1.9, 0.62)):
        shield("s", u, 4.26, 6.62 if u == 0 else 6.5, s_, GODELLA)
    f("s", 0, 4.25, 7.42, 7.4, 0.22, 0.16, GODELLA, 0.0)
    n, lw = 9, 0.80
    f("s", 0, 4.26, 9.0, 7.3, 0.03, 3.0, STONE_DARK, 0.0)
    fboxes("s", [(-3.6 + lw * i, 4.32, 9.0, 0.11, 0.18, 3.0) for i in range(n + 1)], GODELLA)
    for i in range(n):
        u = -3.6 + lw * (i + 0.5)
        k = arc_curve("apuntat", lw - 0.11, 6)
        arch_band("s", [(u + a, 9.25 + b) for a, b in k], 4.32, 0.09, 0.08, GODELLA)
        arch_band("s", [(u + a * 0.62, 8.35 + b * 0.6) for a, b in arc_curve("lobulat", lw - 0.11, 6)], 4.31, 0.07, 0.05, GODELLA)
        ring(0.20, 0.035, (u, -4.35, 10.10), GODELLA, (pi / 2, 0, 0), 6, 3)
    cornice(-3.75, 3.75, -4.25, 0, 10.45, "s", STRING, GODELLA)
    corbels(-3.5, 3.5, 4.25, 11.55, 0.42, 0.75, 0.70, 0.28, GODELLA)
    box((7.5, 1.4, 0.75), (0, -4.0, 11.95), COURSE, 0.0, segs=1)
    crenels(-3.65, 3.65, 4.70, 12.30, 0.40, 0.72, 0.52, 0.85, COURSE, skip=(4,))
    box((7.4, 3.6, 0.3), (0, -2.0, 11.70), COURSE, 0.0, segs=1)
    add(wall("n", -3.75, 3.75, zt, 11.6, 0.3, 0.8, COURSE, [rect_hole(0, zt, 3.0, 4.3)], None, 0.0))
    c = arch_panel("n", 0, zt, 3.0, 4.3, zt + 4.3 - rise_of(3.0), "apuntat", 0.3, 0.8, COURSE, None, 10)
    arch_band("n", c, 0.8, 0.20, 0.08, GODELLA, 1.2)
    box((7.3, 3.2, 0.1), (0, -1.75, zt - 0.05), GODELLA, 0.0, segs=1)
    solid((7.5, 1.0, 12.0 - hg), (0, -3.8, (12.0 + hg) / 2))
    solid((7.5, 0.5, 2.0), (0, -0.55, 10.6))
    solid((7.5, 4.0, 0.4), (0, -2.0, 11.8))
    for s in (-1, 1):
        solid((2.2, 0.5, 6.3), (s * 2.6, -0.55, zt + 3.1))
        solid((2.0, 9.25, zt), (s * 2.7, 0.375, zt / 2))
    # Passadís cobert i terrassa del darrere
    for s in (-1, 1):
        box((0.40, 8.6, 4.9), (s * 1.86, 0.70, 2.45), COURSE, 0.0, segs=1)
    box((22.0, 3.4, 0.42), (0, 3.40, zt - 0.21), GODELLA, 0.0, segs=1)
    box((7.3, 1.85, 0.40), (0, 0.775, zt - 0.20), GODELLA, 0.0, segs=1)
    solid((22.0, 7.2, 0.4), (0, 1.4, zt - 0.2))
    gate = [rect_hole(0, 0, 3.3, 4.7)] + [rect_hole(u, 0.5, 2.9, 3.6) for u in (-8.6, -4.9, 4.9, 8.6)]
    add(wall("n", -11.0, 11.0, 0, zt - 0.40, 4.45, 5.0, COURSE, gate, None, 0.0))
    c = arch_panel("n", 0, 0, 3.3, 4.7, 4.7 - 1.68, "mig", 4.45, 5.0, COURSE, None, 12)
    arch_band("n", c, 5.0, 0.35, 0.06, GODELLA, 2.4)
    for u in (-8.6, -4.9, 4.9, 8.6):
        gothic("n", u, 0.5, 2.9, 3.6, 4.45, 5.0, COURSE, 2, None, 0.35, 0.12, False, 8, None, STONE_DARK)
    for s in (-1, 1):
        box((0.5, 2.6, zt - 0.4), (s * 10.75, 3.3, (zt - 0.4) / 2), COURSE, 0.0, segs=1)
        solid((9.0, 3.0, zt), (s * 6.5, 3.5, zt / 2))
    waterline([(11.0, 5.0), (1.7, 5.0)], 3, 1.0, 0.6)
    waterline([(-1.7, 5.0), (-11.0, 5.0)], 4, 1.0, 0.6)
    deck(-1.66, 1.66, -4.6, 5.2, DECK, 3, "y", 0.24)
    for y in (-4.3, -1.0, 2.2, 4.9):
        box((3.3, 0.16, 0.14), (0, y, 0.49), SLEEPER, 0.0, segs=1)
    # Fulles de la porta obertes i rastell penjat
    for s in (-1, 1):
        box((0.12, 1.55, 3.55), (s * 1.58, -2.45, DECK + 1.79), SLEEPER, 0.0, segs=1)
        boxes([(s * 1.50, -3.05 + 0.30 * i, DECK + 0.4 + 0.55 * k, 0.05, 0.07, 0.07) for i in range(4) for k in range(5)], IRON)
    boxes([(-1.4 + 0.4 * i, -3.05, 4.40, 0.08, 0.08, 1.3) for i in range(8)] + [(0, -3.05, z, 3.2, 0.09, 0.09) for z in (4.1, 4.6)], IRON)
    # Escala del darrere: 33 graons arrambats a la terrassa
    n, rise, run = 33, zt / 33, 0.28
    x0 = 11.15
    pts = [(x0, 0.0)]
    for i in range(n):
        x = x0 - run * (i + 0.5)
        box((run + 0.02, 1.75, 0.16), (x, 5.92, rise * (i + 1) - 0.08), GODELLA, 0.0, segs=1)
        solid((run, 1.75, rise * (i + 1)), (x, 5.92, rise * (i + 1) / 2))
    add(loft([[(x0, y, 0.0), (x0 - run * n, y, 0.0), (x0 - run * n, y, zt - 0.10), (x0 - 0.05, y, 0.06)] for y in (5.05, 6.78)], "Massis", COURSE))
    waterline([(x0, 6.79), (1.9, 6.79)], 9, 0.98, 0.6)
    box((1.0, 0.30, 1.0), (1.85, 6.65, zt + 0.40), GODELLA, 0.02, segs=1)
    box((0.95, 1.85, 0.30), (1.45, 5.88, zt - 0.15), GODELLA, 0.0, segs=1)
    solid((0.95, 1.85, 0.3), (1.45, 5.88, zt - 0.15))
    pile(1.10, 6.65, zt - 0.2, 0.12, 4, 0.7)
    a, b = (x0 - 0.2, 6.62, rise + 0.95), (2.2, 6.62, zt + 0.80)
    add(bar3(a, b, 0.07, 0.07, SLEEPER, 0.0))
    for i in range(9):
        p = Vector(a).lerp(Vector(b), i / 8)
        box((0.06, 0.06, 1.0), (p.x, p.y, p.z - 0.5), SLEEPER, 0.0, segs=1)
    rope_rail([(-10.8, 4.75), (-5.4, 4.8), (-0.6, 4.8), (0.75, 4.8)], zt, 0.95, 0.08, 3, base=0.05)
    rope_rail([(2.35, 4.8), (6.5, 4.75), (10.8, 4.8)], zt, 0.95, 0.08, 8, base=0.05)
    # Vida: sostre de lona, roba, foguer i penó
    laundry((-10.65, 2.3, zt + 2.78), (-3.5, 2.3, zt + 2.78), 3, n=5)
    for u in (-10.9, -3.75):
        pipe([(u, 1.9, zt + 2.75), (u + 0.25, 2.3, zt + 2.78)], 0.02, IRON, 0, 5)
    sheet(lambda a, b: (4.2 + 6.2 * a, 2.05 + 2.4 * b, 8.9 - 1.0 * b - 0.18 * sin(pi * a) * sin(pi * b) + 0.03 * sin(a * 14)), 10, 5, 0.012, "MAT_KcTarpOrange")
    for x in (4.25, 10.35):
        pile(x, 4.4, 7.95, 0.05, int(x), 0, z0=zt - 0.05, segs=6)
    for x, y, z in ((0.0, -0.2, 4.85), (7.3, 1.35, zt + 4.0), (-7.3, 1.35, zt + 4.0)):
        lantern_oil(x, y, z, 0.35)
    box((3.4, 0.12, 0.12), (0, -0.2, 4.86), SLEEPER, 0.0, segs=1)
    pipe([(7.3, 1.45, zt + 4.12), (7.3, 1.35, zt + 3.98)], 0.02, IRON, 0, 5)
    pipe([(-7.3, 1.45, zt + 4.12), (-7.3, 1.35, zt + 3.98)], 0.02, IRON, 0, 5)
    sheet(lambda a, b: (-7.3 + (a - 0.5) * 1.5, -6.12 - 0.05 * sin(a * 5 + b * 8), 12.2 - 4.4 * b + 0.25 * abs(2 * a - 1) * b), 6, 10, 0.012, "MAT_KcTarpBlue")
    f("s", -7.3, 6.08, 12.22, 1.7, 0.10, 0.08, SLEEPER, 0.0)
    f("s", -7.3, 6.02, 12.22, 0.12, 0.14, 0.14, SLEEPER, 0.0)
    for i in range(3):
        f("s", -7.3, 6.165, 11.0 - 0.55 * i, 0.75 - 0.18 * i, 0.08, 0.16, "MAT_KcClothWhite", 0.0)
    anchor("npc", (-5.0, 3.4, zt), 180)
    anchor("npc", (0.6, -5.2, DECK), 0)
    thrift({STONE: GODELLA, "MAT_KcClothRed": "MAT_KcTarpOrange", RUST: IRON, PLANK: PLANKG, DRIFT: PLANKG})


@asset("VLC_Micalet", "Micalet", "infra", "valencia", budget=26000)
def micalet():
    """Torre octogonal de 11,5 m d'ample; terrassa a 33 m i espadanya fins a 42. Porta al sud, amb llindar a 0,60 m."""
    ap = 4.75
    oc = octagon(ap)
    side = 2 * ap * 0.41421
    # Quatre cossos, separats per impostes; el de dalt és el de campanes
    prism(offset(oc, 0.55), 0.0, 1.5, GODELLA, taper=0.985)
    prism(offset(oc, 0.28), 1.45, 2.1, GODELLA, taper=0.97)
    door = rect_hole(0, 0.0, 1.5, 3.9)
    def skin(i, ln):
        add(wall("s", -ln / 2, ln / 2, 2.0, 23.6, -0.5, 0.0, COURSE, [], None, 0.0))
    prism(offset(oc, -0.02), 1.9, 23.6, COURSE)
    for z in (9.4, 16.8, 23.4, 31.0):
        edges(offset(oc, 0.0), lambda i, ln, z=z: moulding("s", -ln / 2, ln / 2, 0.0, z, ((0.05, 0.0), (0.16, 0.06), (0.24, 0.16), (0.24, 0.30), (0.10, 0.46)), GODELLA, True))
    # Contraforts a les arestes
    k = ap / cos(pi / 8)
    for i in range(8):
        a = pi / 8 + tau * i / 8
        for z0, z1, d, w in ((0.0, 9.6, 0.34, 1.10), (9.6, 17.0, 0.27, 0.98), (17.0, 23.6, 0.20, 0.88), (23.6, 31.2, 0.14, 0.78)):
            with group((k * cos(a), k * sin(a), 0), (0, 0, a + pi / 2)):
                box((w, 0.9, z1 - z0), (0, 0.45 - d, (z0 + z1) / 2), COURSE if z0 < 23 else GODELLA, 0.03, segs=1)
                add(loft([[(x, y, z) for x, y in ((-w / 2, -d), (w / 2, -d), (w / 2, 0.4), (-w / 2, 0.4))] for z in (z1 - 0.02,)] + [[(-w / 2, 0.0, z1 + 0.34), (w / 2, 0.0, z1 + 0.34), (w / 2, 0.4, z1 + 0.34), (-w / 2, 0.4, z1 + 0.34)]], "Aiguavers", GODELLA))
    # Cos de campanes: un finestral obert a cada cara
    def belfry(i, ln):
        z, h_ = 24.6, 5.0
        add(wall("s", -ln / 2, ln / 2, 23.6, 31.2, -0.75, 0.0, GODELLA, [rect_hole(0, z, 1.75, h_)], None, 0.0))
        gothic("s", 0, z, 1.75, h_, -0.75, 0.0, GODELLA, 2, None, 0.36, 0.14, True, 10, None, None)
        gablet("s", 0, 0.05, z + h_ - 0.75, 2.45, 2.1, GODELLA)
        for s in (-1, 1):
            f("s", s * 1.36, 0.06, 27.2, 0.16, 0.16, 5.6, GODELLA, 0.0)
        if i in (0, 3):                          # dos finestrals tapats amb taulons
            fboxes("s", [(0.0, -0.52, z + 0.25 + 0.34 * q, 1.80, 0.05, 0.28) for q in range(9)], PLANKG)
    edges(oc, belfry)
    prism(offset(oc, -0.6), 23.55, 23.95, GODELLA)
    prism(offset(oc, -0.55), 30.75, 31.15, GODELLA)
    for i in range(8):                           # espitlleres de l'escala i lancetes cegues del segon i tercer cos
        a = -pi / 2 + tau * i / 8
        with group((ap * cos(a), ap * sin(a), 0), (0, 0, a + pi / 2)):
            if i % 2 == 0:
                for z in (6.2, 13.0, 20.2):
                    f("s", 0.3 * ((i + int(z)) % 3 - 1), 0.0, z, 0.42, 0.10, 1.5, GODELLA, 0.0)
                    f("s", 0.3 * ((i + int(z)) % 3 - 1), 0.03, z, 0.15, 0.08, 1.15, DARK, 0.0)
            for u in (-0.82, 0.82):              # traceria cega sota les campanes
                arch_band("s", [(u + q, 20.7 + r) for q, r in arc_curve("apuntat", 1.30, 8)], 0.0, 0.12, 0.09, GODELLA, 2.6)
    # Campanes
    bell(0, 0, 25.6, 1.15)
    for i in (1, 2, 4, 5, 6):
        a = -pi / 2 + tau * i / 8
        with group((3.0 * cos(a), 3.0 * sin(a), 0), (0, 0, a + pi / 2)):
            bell(0, 0, 26.2 + 0.2 * (i % 2), 0.55)
            box((0.18, 0.18, 3.4), (0, 0, 29.1), SLEEPER, 0.0, segs=1)
    for a in (0, pi / 2):
        with group((0, 0, 0), (0, 0, a + pi / 8)):
            box((9.0, 0.26, 0.30), (0, 0, 28.55 + (0.3 if a else 0)), SLEEPER, 0.0, segs=1)
            if not a:
                box((0.22, 0.22, 2.1), (0, 0, 29.7), SLEEPER, 0.0, segs=1)
    # Terrassa: balustrada calada i pinacles
    zt = 31.9
    prism(offset(oc, 0.30), 31.10, zt, GODELLA)
    top = offset(oc, 0.12)
    def parapet(i, ln):
        if i == 6:                               # un tram caigut, amb corda
            line((-ln / 2, 0, zt + 0.9), (ln / 2, 0, zt + 0.9), 0.15, 0.02, ROPE, 6)
            line((-ln / 2, 0, zt + 0.5), (ln / 2, 0, zt + 0.5), 0.15, 0.02, ROPE, 6)
            f("s", -ln / 2 + 0.5, -0.12, zt + 0.25, 0.9, 0.22, 0.5, GODELLA, 0.0)
            return
        fboxes("s", [(0, -0.12, zt + 0.10, ln, 0.26, 0.22), (0, -0.12, zt + 1.02, ln, 0.28, 0.16)] + [(-ln / 2 + ln * (q + 0.5) / 7, -0.12, zt + 0.55, 0.12, 0.16, 0.8) for q in range(7)], GODELLA)
        for q in range(6):
            ring(0.17, 0.04, (-ln / 2 + ln * (q + 1) / 7, 0.12, zt + 0.66), GODELLA, (pi / 2, 0, 0), 6, 3)
    edges(top, parapet)
    for i, (x, y) in enumerate(top):
        h_ = 1.3 if i in (3, 6) else 2.5
        box((0.55, 0.55, h_ - 0.9), (x * 0.98, y * 0.98, zt + (h_ - 0.9) / 2), GODELLA, 0.02, segs=1)
        if h_ > 2:
            turn([(0.36, 0), (0.36, 0.10), (0.26, 0.16), (0.05, 1.05), (0.12, 1.14), (0, 1.3)], GODELLA, (x * 0.98, y * 0.98, zt + 1.58), segs=6, angle=20)
    # Espadanya barroca amb la campana de les hores
    ze = zt
    add(wall("s", -1.9, 1.9, ze, ze + 6.0, -0.45, 0.45, GODELLA, [rect_hole(0, ze + 2.2, 1.9, 3.3)], None, 0.0))
    c = arch_panel("s", 0, ze + 2.2, 1.9, 3.3, ze + 4.5, "mig", -0.45, 0.45, GODELLA, None, 14)
    for face in "sn":
        arch_band(face, c, 0.45, 0.18, 0.06, GODELLA, 1.8)
        for s in (-1, 1):
            f(face, s * 1.55, 0.50, ze + 3.6, 0.34, 0.14, 4.4, GODELLA, 0.0)
    for z, w, d in ((ze + 1.35, 4.3, 1.25), (ze + 6.0, 4.4, 1.35)):
        box((w, d, 0.22), (0, 0, z), GODELLA, 0.02, segs=1)
        box((w - 0.3, d - 0.2, 0.16), (0, 0, z - 0.18), GODELLA, 0.02, segs=1)
    for s in (-1, 1):                            # aletes amb voluta
        add(flat("s", [(s * 1.88, ze + 1.4), (s * 2.95, ze + 1.4), (s * 2.65, ze + 2.0), (s * 2.25, ze + 2.7), (s * 1.88, ze + 4.0)][::s], -0.25, 0.25, GODELLA, "Aleta"))
        ring(0.24, 0.10, (s * 2.72, 0, ze + 1.72), GODELLA, (pi / 2, 0, 0), 12, 5)
        turn([(0.24, 0), (0.24, 0.12), (0.12, 0.22), (0.20, 0.42), (0.05, 0.75), (0, 0.95)], GODELLA, (s * 1.85, 0, ze + 6.1), segs=8)
    add(wall("s", -0.95, 0.95, ze + 6.1, ze + 7.9, -0.32, 0.32, GODELLA, [rect_hole(0, ze + 6.35, 0.85, 1.25)], None, 0.0))
    arch_panel("s", 0, ze + 6.35, 0.85, 1.25, ze + 7.15, "mig", -0.32, 0.32, GODELLA, None, 10)
    for face in "sn":
        pediment(face, 0, 0.34, ze + 7.9, 2.3, 0.6, GODELLA)
    bell(0, 0, ze + 2.95, 0.70, "MAT_KcCopperGreen", False)
    box((2.0, 0.22, 0.22), (0, 0, ze + 4.2), SLEEPER, 0.0, segs=1)
    bell(0, 0, ze + 6.55, 0.26, "MAT_KcCopperGreen", False)
    box((0.9, 0.12, 0.12), (0, 0, ze + 7.05), SLEEPER, 0.0, segs=1)
    box((0.55, 0.9, 0.34), (0, 0, ze + 8.24), GODELLA, 0.0, segs=1)
    pipe([(0, 0, ze + 8.3), (0, 0, ze + 9.9)], 0.045, IRON, 0, 6)
    box((0.75, 0.05, 0.06), (0, 0, ze + 9.35), IRON, 0.0, segs=1)
    # Portal al peu
    add(wall("s", -1.75, 1.75, 0, 5.3, ap - 0.3, ap + 1.0, GODELLA, [rect_hole(0, 0, 1.5, 4.0)], None, 0.02))
    c = arch_panel("s", 0, 0, 1.5, 4.0, 4.0 - rise_of(1.5), "apuntat", ap - 0.3, ap + 1.0, GODELLA, None, 12)
    for q, d in ((0.16, 0.10), (0.34, 0.05)):
        arch_band("s", [(a * (1 + q * 1.1), 2.74 + (b - 2.74) * (1 + q)) for a, b in c] if q > 0.2 else c, ap + 1.0, 0.13, d, GODELLA, 2.0)
    gablet("s", 0, ap + 0.98, 3.7, 3.2, 2.5, GODELLA)
    f("s", 0, ap + 0.45, 2.0, 1.5, 0.06, 4.0, DARK, 0.0)
    leaf("s", 0, ap + 0.52, DECK, 1.42, 2.35, SLEEPER, "taulons")
    f("s", 0, ap + 0.52, DECK + 2.42, 1.48, 0.12, 0.12, GODELLA, 0.0)
    f("s", 0, ap + 0.75, DECK / 2, 1.5, 0.6, DECK, GODELLA, 0.0)
    anchor("door", (0, -ap - 1.0, DECK), 0, 1.4, 2.35)
    # Vida de guaita: foguer, politja amb cove, roba i penó
    turn([(0, 0), (0.18, 0), (0.12, 0.35), (0.12, 0.75), (0.62, 1.15), (0.70, 1.35), (0.60, 1.35), (0, 1.05)], RUST, (2.6, -2.2, zt), segs=12)
    flames(2.6, -2.2, zt + 1.1, 0.75, 3)
    anchor("light", (2.6, -2.2, zt + 1.8))
    a = -pi / 2 + tau * 7 / 8
    d = Vector((cos(a), sin(a), 0))
    p, q = d * 3.4 + Vector((0, 0, 29.35)), d * 6.9 + Vector((0, 0, 29.55))
    add(bar3(p, q, 0.16, 0.18, SLEEPER, 0.0))
    add(bar3(d * 4.7 + Vector((0, 0, 28.1)), d * 6.2 + Vector((0, 0, 29.45)), 0.10, 0.10, SLEEPER, 0.0))
    e = d * 6.7
    line((e.x, e.y, 29.5), (e.x, e.y, 5.4), 0.0, 0.022, ROPE, 1)
    turn([(0, 0), (0.42, 0), (0.55, 0.7), (0.51, 0.7), (0.38, 0.06), (0, 0.06)], "MAT_KcThatch", (e.x, e.y, 4.1), segs=12)
    for i in range(3):
        b = tau * i / 3
        pipe([(e.x + 0.53 * cos(b), e.y + 0.53 * sin(b), 4.78), (e.x, e.y, 5.45)], 0.014, ROPE, 0, 4)
    for i in range(4):
        with group((d.x * 4.78, d.y * 4.78, 24.2), (0, 0, a + pi / 2)):
            pass
    sheet(lambda a_, b_: (-ap - 0.16 - 0.06 * sin(a_ * 5 + b_ * 9), (0.5 - a_) * 1.5, 22.8 - 6.0 * b_ + 0.3 * abs(2 * a_ - 1) * b_), 6, 12, 0.012, "MAT_KcTarpBlue")
    box((0.10, 1.8, 0.10), (-ap - 0.12, 0, 22.82), SLEEPER, 0.0, segs=1)
    box((0.3, 0.12, 0.12), (-ap - 0.02, 0, 22.9), SLEEPER, 0.0, segs=1)
    waterline([(x, y) for x, y in offset(oc, 0.55)], 6, 1.02, 0.5, True)
    waterline([(-1.75, -ap - 1.0), (-0.75, -ap - 1.0)], 8, 0.95, 0.4)
    waterline([(0.75, -ap - 1.0), (1.75, -ap - 1.0)], 9, 0.95, 0.4)
    solid((2 * ap + 0.6, 4.4, zt), (0, 0, zt / 2))
    solid((4.4, 2 * ap + 0.6, zt), (0, 0, zt / 2))
    for q in (45, -45):
        solid((2 * ap + 0.6, 4.4, zt), (0, 0, zt / 2), q)
    solid((3.5, 1.4, 5.3), (0, -ap - 0.3, 2.65))
    solid((3.8, 0.9, 6.1), (0, 0, zt + 3.05))
    for i in range(8):
        a = -pi / 2 + tau * i / 8
        solid((side, 0.3, 1.1), (ap * cos(a), ap * sin(a), zt + 0.55), math_deg(a) + 90)
    thrift({RUST: IRON, "MAT_KcAlgae": WEED})


def salo_window(face, u, o):
    gothic(face, u, 2.9, 2.0, 5.4, o - 0.7, o, GODELLA, 2, "MAT_GlassDirty", 0.45, 0.16, True, 8)


@asset("VLC_LlotjaSeda", "Llotja de la Seda", "edifici", "valencia", budget=26000)
def llotja():
    """34 × 12 m: Saló Columnari a l'oest, torre al mig (17 m) i Consolat de Mar a l'est. Porta amb llindar a 0,60 m."""
    xa, xb, xc, xd, y0, y1, o = -17.0, -2.6, 2.6, 17.0, -6.0, 6.0, 6.0
    h1, h2, h3 = 11.0, 15.4, 11.0
    # Saló Columnari
    door = rect_hole(-9.8, 0.0, 2.3, 4.7)
    wins = [rect_hole(u, 2.9, 2.0, 5.4) for u in (-14.5, -5.1)]
    side_ = [rect_hole(u, 2.9, 2.0, 5.4) for u in (-2.6, 2.6)]
    body(xa, xb, y0, y1, h1, {"s": [door] + wins, "w": side_, "n": [rect_hole(-13.4, 2.9, 2.0, 5.4), rect_hole(-6.2, 2.9, 2.0, 5.4)]}, t=0.70, mat=GODELLA, faces="snw", bevel=0.0)
    for u in (-14.5, -5.1):
        salo_window("s", u, o)
    for u in (-2.6, 2.6):
        salo_window("w", u, 17.0)
    for u in (-13.4, -6.2):
        salo_window("n", u, o)
    # Portal amb arquivoltes, timpà i gablet
    c = arch_panel("s", -9.8, 0, 2.3, 4.7, 4.7 - rise_of(2.3), "apuntat", o - 0.7, o, GODELLA, None, 8)
    zs = 4.7 - rise_of(2.3)
    for q, d, w in ((0.0, 0.07, 0.16), (0.17, 0.16, 0.17), (0.35, 0.26, 0.18), (0.54, 0.36, 0.14)):
        arch_band("s", [(-9.8 + (a + 9.8) * (1 + q), zs + (b - zs) * (1 + q)) for a, b in c], o, w, d, GODELLA, zs - 0.05)
    gablet("s", -9.8, o + 0.18, 5.6, 4.0, 3.4, GODELLA, 0.18, 4)
    shield("s", -9.8, o + 0.05, 7.35, 0.75, GODELLA)
    for s in (-1, 1):
        u = -9.8 + s * 2.25
        f("s", u, o + 0.18, 3.6, 0.42, 0.5, 7.2, GODELLA, 0.02)
        for z in (2.4, 4.9):
            f("s", u, o + 0.20, z, 0.56, 0.62, 0.14, GODELLA, 0.0)
        turn([(0.30, 0), (0.22, 0.15), (0.05, 1.35), (0.12, 1.45), (0, 1.62)], GODELLA, (u, -o - 0.18, 7.2), segs=4, angle=20)
    f("s", -9.8, o - 0.55, 2.3, 2.3, 0.05, 4.6, DARK, 0.0)
    for s in (-1, 1):
        leaf("s", -9.8 + s * 0.56, o - 0.45, DECK, 1.08, 2.62, SLEEPER, "taulons")
    f("s", -9.8, o - 0.45, DECK + 2.72, 2.3, 0.16, 0.18, GODELLA, 0.0)
    orange = arc_curve("apuntat", 1.7, 10)
    arch_band("s", [(-9.8 + a, zs + 0.62 + b * 0.62) for a, b in orange], o - 0.48, 0.10, 0.08, GODELLA)
    f("s", -9.8, o - 0.30, DECK / 2, 2.3, 0.75, DECK, GODELLA, 0.0)
    anchor("door", (-9.8, y0, DECK), 0, 2.1, 2.6)
    # Contraforts, gàrgoles, impostes i merlets
    for face, us, oo in (("s", (-16.75, -12.65, -6.85), o), ("n", (-16.75, -9.8, -2.95), o), ("w", (-5.75, 0.0, 5.75), 17.0)):
        for u in us:
            f(face, u, oo + 0.14, 4.7, 0.62, 0.40, 9.4, GODELLA, 0.02)
            f(face, u, oo + 0.22, 1.0, 0.78, 0.62, 2.0, GODELLA, 0.02)
            add(bar3(place(face, u, oo - 0.15, 9.80), place(face, u, oo + 1.0, 10.0), 0.26, 0.28, GODELLA, 0.03))
            ball(0.17, place(face, u, oo + 1.02, 10.05), GODELLA, (1, 1, 0.9), 8)
    for z, pr in ((2.05, STRING), (9.35, CORNICE)):
        for face, u0, u1, oo in (("s", xa, xb, o), ("n", xa, xb, o), ("w", y0, y1, 17.0)):
            if z < 3 and face == "s":
                for a, b in ((xa, -12.3), (-7.3, xb)):
                    moulding(face, a, b, oo, z, pr, GODELLA)
            else:
                moulding(face, u0, u1, oo, z, pr, GODELLA)
    for face, u0, u1, oo, sk in (("s", xa, xb, o, (3,)), ("n", xa, xb, o, (5, 6)), ("w", y0, y1, 17.0, ())):
        crown_merlons(face, u0 + 0.05, u1 - 0.05, oo, h1, skip=sk)
    box((xb - xa - 0.8, 11.2, 0.3), ((xa + xb) / 2, 0, h1 - 0.5), ROOF, 0.0, segs=1)
    # Torre
    small = [rect_hole(0, 3.4, 1.0, 2.0), rect_hole(0, 8.6, 1.3, 2.7)]
    prism([(xb, -6.45), (xc, -6.45), (xc, 6.2), (xb, 6.2)], 0, 2.1, GODELLA)
    body(xb, xc, -6.35, 6.10, h2, {"s": small, "n": [rect_hole(0, 8.6, 1.3, 2.7)]}, t=0.6, z0=2.0, mat=GODELLA, bevel=0.0)
    f("s", 0, 6.35 - 0.36, 4.4, 1.0, 0.03, 2.0, GLASS, 0.0)
    fboxes("s", [(u, 6.35 - 0.28, 4.4, 0.05, 0.05, 2.0) for u in (-0.25, 0, 0.25)] + [(0, 6.35 - 0.28, z, 1.0, 0.05, 0.05) for z in (3.9, 4.4, 4.9)], IRON)
    for face, oo in (("s", 6.35), ("n", 6.10)):
        gothic(face, 0, 8.6, 1.3, 2.7, oo - 0.6, oo, GODELLA, 2, "MAT_GlassDirty", 0.35, 0.13, True, 10)
        for z in (7.6, 12.4):
            moulding(face, xb, xc, oo, z, STRING, GODELLA, True)
    for face in "ew":
        moulding(face, -6.35, 6.10, 2.6, 12.4, STRING, GODELLA, True)
    cornice(xb, xc, -6.35, 6.10, 14.9, "snew", CORNICE, GODELLA)
    for face, a, b, oo in (("s", xb, xc, 6.35), ("n", xb, xc, 6.10), ("e", -6.35, 6.10, 2.6), ("w", -6.35, 6.10, 2.6)):
        crown_merlons(face, a + 0.05, b - 0.05, oo, h2, skip=(1,) if face == "n" else ())
    box((4.6, 11.8, 0.3), (0, -0.12, h2 - 0.4), ROOF, 0.0, segs=1)
    shield("s", 0, 6.36, 13.65, 0.85, GODELLA)
    # Consolat de Mar: reixes a baix, finestres quadrades al noble, galeria a dalt
    us = [xc + 2.0 + 3.47 * i for i in range(4)]
    low = [rect_hole(u, 1.5, 1.5, 1.9) for u in us]
    mid = [rect_hole(u, 4.9, 1.5, 2.3) for u in us]
    gal = rect_hole((xc + xd) / 2, 8.35, 13.2, 1.75)
    sm = [rect_hole(u, 4.9, 1.5, 2.3) for u in (-3.0, 3.0)]
    sl = [rect_hole(u, 1.5, 1.5, 1.9) for u in (-3.0, 3.0)]
    sg = rect_hole(0, 8.35, 10.6, 1.75)
    body(xc, xd, y0, y1, h3, {"s": low + mid + [gal], "e": sl + sm + [sg], "n": mid + low}, t=0.6, mat=GODELLA, faces="sne", bevel=0.0)
    for face, ls, ms, oo in (("s", low, mid, o), ("e", sl, sm, 17.0), ("n", low, mid, o)):
        for q in ls:
            f(face, q[0], oo - 0.32, q[1], q[2], 0.03, q[3], GLASS, 0.0)
            fboxes(face, [(q[0] + 0.25 * (k - 2), oo - 0.10, q[1], 0.03, 0.03, q[3]) for k in range(5)] + [(q[0], oo - 0.10, q[1] + 0.45 * (k - 1), q[2], 0.03, 0.03) for k in range(3)], IRON)
            f(face, q[0], oo + 0.03, q[1] - 1.02, 1.9, 0.22, 0.14, GODELLA, 0.0)
        for q in ms:                             # finestra coronella de creu amb guardapols
            u, z, w, h_ = q
            f(face, u, oo - 0.34, z, w, 0.03, h_, "MAT_GlassDirty", 0.0)
            fboxes(face, [(u, oo - 0.22, z, 0.12, 0.16, h_), (u, oo - 0.22, z + 0.35, w, 0.16, 0.12), (u, oo + 0.05, z + h_ / 2 + 0.16, w + 0.7, 0.24, 0.16), (u - w / 2 - 0.27, oo + 0.04, z + h_ / 2 - 0.15, 0.14, 0.20, 0.5), (u + w / 2 + 0.27, oo + 0.04, z + h_ / 2 - 0.15, 0.14, 0.20, 0.5), (u, oo + 0.05, z - h_ / 2 - 0.07, w + 0.4, 0.24, 0.14)], GODELLA)
            for s in (-1, 1):
                arch_band(face, [(u + s * w / 4 + a, z + 0.42 + b * 0.9) for a, b in arc_curve("lobulat", w / 2 - 0.12, 6)], oo - 0.20, 0.07, 0.05, GODELLA) if face == "s" else None
    for face, a, b, oo, n in (("s", gal[0] - 6.6, gal[0] + 6.6, o, 12), ("e", -5.3, 5.3, 17.0, 10)):
        st = (b - a) / n                         # galeria d'arquets lobulats amb columnetes
        f(face, (a + b) / 2, oo - 0.95, 9.2, b - a, 0.04, 1.8, DARK, 0.0)
        fboxes(face, [(a + st * i, oo - 0.25, 8.35 + 0.62, 0.13, 0.13, 1.24) for i in range(n + 1)] + [(a + st * i, oo - 0.25, 8.42, 0.24, 0.24, 0.14) for i in range(n + 1)] + [(a + st * i, oo - 0.25, 9.50, 0.26, 0.26, 0.12) for i in range(n + 1)], GODELLA)
        for i in range(n):
            arch_band(face, [(a + st * (i + 0.5) + p, 9.52 + q * 0.75) for p, q in arc_curve("apuntat", st - 0.10, 4)], oo - 0.20, 0.10, 0.10, GODELLA)
            box((0.24, 0.24, 0.30), place(face, a + st * (i + 0.5), oo + 0.03, 7.80), GODELLA, 0.0, (0.3, 0.3, 0.78), 1)   # caps en medallons
            ring(0.25, 0.04, place(face, a + st * (i + 0.5), oo + 0.01, 7.80), GODELLA, (pi / 2, 0, 0) if face == "s" else (0, pi / 2, 0), 6, 3)
    for z, pr in ((4.25, STRING), (7.32, STRING), (8.12, STRING), (10.2, CORNICE)):
        cornice(xc, xd, y0, y1, z, "sne", pr, GODELLA)
    for face, a, b, oo, sk in (("s", xc, xd, o, (8, 9)), ("n", xc, xd, o, ()), ("e", y0, y1, 17.0, (2,))):
        crown_merlons(face, a + 0.05, b - 0.05, oo, h3, skip=sk)
    box((xd - xc - 0.8, 11.2, 0.3), ((xc + xd) / 2, 0, h3 - 0.5), ROOF, 0.0, segs=1)
    # Marca de l'aigua
    waterline([(xa, y0), (-12.1, y0)], 3, 1.02, 0.6)
    waterline([(-7.5, y0), (xb, y0)], 4, 1.02, 0.6)
    waterline([(xb, -6.45), (xc, -6.45)], 5, 1.02, 0.6)
    waterline([(xc, y0), (xd, y0), (xd, y1), (xc, y1)], 6, 1.02, 1.1)
    waterline([(xb, y1), (xa, y1), (xa, y0)], 7, 1.02, 1.1)
    # Vida: embarcador a la porta, tendals de la llotja, roba a la galeria, xarxa i barca al terrat
    laundry((5.0, -6.35, 10.0), (9.0, -6.35, 10.05), 5, n=4, drop=0.6)
    for u in (5.0, 9.0):
        pipe([(u, -5.9, 10.05), (u, -6.37, 10.03)], 0.02, IRON, 0, 5)
    for s in (-1, 1):
        lantern_oil(-9.8 + s * 1.65, -6.75, 4.15, 0.12)
        pipe([(-9.8 + s * 1.65, -5.95, 4.25), (-9.8 + s * 1.65, -6.77, 4.15)], 0.02, IRON, 0, 5)
    water_tank(-14.8, 2.0, h1 - 0.38, 0.62, 1.2, ZINC)
    for i in range(4):
        box((1.5, 0.6, 0.35), (-8.5 + 1.9 * i, 1.5, h1 - 0.18), PLANKG, 0.0, segs=1)
        plant(-8.9 + 1.9 * i, 1.5, h1 - 0.02, 0.6, 8, i, "MAT_KcLeafLight")
        plant(-8.2 + 1.9 * i, 1.5, h1 - 0.02, 0.5, 8, i + 5, "MAT_KcLeafLight")
    thrift({"MAT_GlassDirty": GLASS, RUST: IRON, "MAT_KcTarpBlue": W_BLUE, PLANK: PLANKG, DRIFT: PLANKG, STONE: GODELLA})
