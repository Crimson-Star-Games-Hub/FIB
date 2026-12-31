"""Puerto Hundido, el Cabanyal: cases baixes de rajola amb l'aigua a la porta.

Les portes tenen el llindar a 0,60 m perquè les plataformes s'hi arrambin; la façana és
plana al pla y = -fondària/2 i els costats són mitgeres que es poden enganxar entre elles.
"""
from vlc_parts import *  # noqa: F401,F403
from vlc_parts import A

STUCCO, STUCCO_G, STUCCO_O = "MAT_KcStuccoCream", "MAT_KcStuccoGrey", "MAT_KcStuccoOchre"


def back(x0, x1, y1, h2, holes, mat=STUCCO, seed=0):
    """Darrere viscut: porta apujada, finestres, baixant i un safareig de roba."""
    raised_door("n", holes[0][0], y1, holes[0][2], holes[0][1] + holes[0][3] / 2, W_BROWN, "taulons", fan=False)
    for h in holes[1:]:
        opening("n", h, y1, "", 0.0, 2, 2, frame=W_BROWN)
    pipe([(x1 - 0.35, y1 + 0.07, h2 - 0.1), (x1 - 0.35, y1 + 0.07, 0.4)], 0.05, ZINC, 0, 8)


def side_blind(face, y0, y1, o, z1, mat="MAT_RuinBrick", seed=0):
    """Mitgera: clapes de maó vist, on l'arrebossat ha caigut."""
    rng = Random(seed)
    for _ in range(4):
        u, z = rng.uniform(y0 + 1.2, y1 - 1.2), rng.uniform(1.5, z1 - 1.0)
        n = 9
        pts = [(u + rng.uniform(0.45, 1.0) * cos(tau * i / n), z + rng.uniform(0.25, 0.6) * sin(tau * i / n)) for i in range(n)]
        add(flat(face, pts, o - 0.02, o + 0.012, mat, "Clapa"))


@asset("VLC_CasaVerda", "Casa de rajola verda i blanca", "edifici", "valencia", budget=15000)
def casa_verda():
    """8 × 8 m, planta baixa i andana; 7,6 m al carener. Porta davant i darrere."""
    x0, x1, y0, y1, h = -4.0, 4.0, -4.0, 4.0, 5.7
    door, w1, w2 = (0.0, 1.70, 1.30, 3.40), (-2.45, 2.30, 1.15, 2.20), (2.45, 2.30, 1.15, 2.20)
    eyes = [(-2.45, 4.60, 0.62, 0.62), (0.0, 4.60, 0.62, 0.62), (2.45, 4.60, 0.62, 0.62)]
    north = [(-1.6, 1.36, 1.0, 2.72), (1.3, 2.2, 1.0, 1.2), (-1.6, 4.5, 0.8, 0.9), (1.3, 4.5, 0.8, 0.9)]
    body(x0, x1, y0, y1, h, {"s": [door, w1, w2] + eyes, "n": north, "e": [(1.4, 4.4, 0.6, 0.8)]}, mat=STUCCO)
    core(x0, x1, y0, y1, 0.0, h)
    o = 4.0
    # Quatre rajoles diferents: sòcol, camp, sanefa i faixa de l'andana
    tiled("s", x0, x1, o, 0.0, 1.15, P_WHITE, [door])
    tiled("s", x0, x1, o, 1.15, 3.92, T_GREEN, [door, w1, w2])
    tiled("s", x0, x1, o, 3.92, 5.40, P_WHITE, eyes)
    for z, m, hh in ((1.17, P_GREEN, 0.15), (3.95, P_GREEN, 0.30), (3.72, P_OCHRE, 0.10), (5.32, P_GREEN, 0.15)):
        if z < 3.4:
            for a, b in ((x0, -0.80), (0.80, x1)):
                tile_line("s", a, b, o + 0.02, z, m, hh)
        else:
            tile_line("s", x0, x1, o + 0.02, z, m, hh)
    for u, z, w, hh in (w1, w2):
        tile_frame("s", u, o + 0.02, z, w, hh, P_GREEN)
    fboxes("s", [(s * 0.725, o + 0.03, 1.70, 0.15, 0.06, 3.40) for s in (-1, 1)] + [(0, o + 0.03, 3.475, 1.60, 0.06, 0.15)], P_GREEN)
    for u, z, w, hh in eyes:                     # ulls de bou de l'andana
        arch = [(u + 0.31 * cos(tau * i / 20), z + 0.31 * sin(tau * i / 20)) for i in range(21)]
        arch_band("s", arch[::-1][::-1], o + 0.02, 0.13, 0.04, P_GREEN)
        ring_face("s", u, z, 0.33, 0.30, o, P_WHITE)
        f("s", u, o - 0.26, z, 0.60, 0.03, 0.60, "MAT_GlassDirty", 0.0)
        fboxes("s", [(u, o - 0.23, z, 0.03, 0.03, 0.6), (u, o - 0.23, z, 0.6, 0.03, 0.03)], W_GREEN)
    raised_door("s", 0, o, 1.30, 3.40, W_GREEN)
    opening("s", w1, o, "reixa", 0.0, 2, 3, frame=W_GREEN, sill=STONE)
    opening("s", w2, o, "", 0.4, 2, 3, frame=W_GREEN, sill=STONE)
    # Rètol de rajola amb la data, i un plafó amb una barca
    for u, s in ((-1.22, "19"), (1.22, "06")):
        f("s", u, o + 0.03, 4.60, 0.74, 0.05, 0.60, P_WHITE, 0.004)
        fboxes("s", [(u, o + 0.045, 4.60 + q * 0.29, 0.80, 0.05, 0.05) for q in (-1, 1)] + [(u + q * 0.385, o + 0.045, 4.60, 0.05, 0.05, 0.60) for q in (-1, 1)], P_BLUE)
        letters("s", u, o + 0.058, 4.44, 0.33, s, P_BLUE)
    cornice(x0, x1, y0, y1, 5.42, "s", ((0.05, 0.0), (0.09, 0.05), (0.18, 0.09), (0.26, 0.18), (0.36, 0.20), (0.36, 0.28)), P_WHITE)
    fboxes("s", [(x0 + 0.2 + 0.40 * i, o + 0.12, 5.36, 0.13, 0.22, 0.14) for i in range(20)], P_GREEN)
    bald("s", [(-3.75, 2.2, 5, 7), (1.15, 3.0, 4, 3), (3.35, 1.45, 4, 4), (-1.5, 1.5, 3, 4), (3.2, 5.0, 4, 2)], o + 0.02, seed=3)
    gable_x(P, x0, x1, y0, y1, h, 1.75, STUCCO, 0.42, courses=5)
    testers(x0, x1, y0, y1, h, 1.75, STUCCO)
    solid((8.0, 4.4, 1.2), (0, 0, h + 0.5))
    chimney(P, 2.4, 1.6, 6.4, 7.9, STUCCO)
    anchor("smoke", (2.4, 1.6, 8.3))
    back(x0, x1, y1, h, north)
    side_blind("e", y0, y1, 4.0, h, seed=2)
    side_blind("w", y0, y1, 4.0, h, seed=5)
    A.hatch("e", 1.4, 4.0, 4.4, 0.6, 0.8, "vidre", W_BROWN)
    tide("s", x0, -0.66, o + 0.02, 1, 0.98)
    tide("s", 0.66, x1, o + 0.02, 4, 0.98)
    tide("n", x0, -2.1, o, 2, 0.95)
    tide("n", -1.1, x1, o, 6, 0.95)
    tide("e", y0, y1, o, 7, 0.95)
    tide("w", y0, y1, o, 9, 0.95)
    # Qui hi viu: torreta, corda d'estendre, tines al llindar
    lantern_oil(-0.95, -4.28, 3.35, 0.08)
    pipe([(-0.95, -4.0, 3.42), (-0.95, -4.28, 3.36)], 0.012, IRON, 0, 5)
    laundry((-3.6, 4.35, 3.55), (0.9, 4.35, 3.6), 1, n=5)
    for u in (-3.6, 0.9):
        pipe([(u, 3.98, 3.4), (u, 4.36, 3.58)], 0.016, IRON, 0, 5)
    for u in (2.05, 2.45, 2.85):
        turn([(0, 0), (0.09, 0), (0.13, 0.18), (0.10, 0.18), (0, 0.15)], ROOF, (u, -4.14, 1.24), segs=8)
        plant(u, -4.14, 1.38, 0.34, 8, int(u * 9), "MAT_KcLeafLight")
    f("s", 2.45, o + 0.12, 1.21, 1.2, 0.26, 0.05, STONE, 0.0)
    thrift(HOUSE)


def ring_face(face, u, z, half, r, o, mat):
    """Tapa quadrada amb un forat rodó: converteix un forat quadrat en ull de bou."""
    n = 24
    vs, fs = [], []
    for i in range(n):
        a = tau * i / n + pi / 4
        c, s = cos(a), sin(a)
        k = half / max(abs(c), abs(s))
        vs += [place(face, u + r * c, o + 0.012, z + r * s), place(face, u + k * c, o + 0.012, z + k * s), place(face, u + r * c, o - 0.30, z + r * s)]
    for i in range(n):
        a, b = i * 3, (i + 1) % n * 3
        q = [(a, a + 1, b + 1, b), (a, b, b + 2, a + 2)]
        fs += q if face in "se" else [tuple(reversed(k)) for k in q]
    face_now(raw(vs, fs, mat, 30.0, "UllDeBou"))




@asset("VLC_CasaBlava", "Casa de rajola blava de dues plantes", "edifici", "valencia", budget=16500)
def casa_blava():
    """8 × 8 m i dues plantes; 9,3 m al carener, balcó corregut i mirador de fusta."""
    x0, x1, y0, y1, h = -4.0, 4.0, -4.0, 4.0, 7.7
    door, w1, w2 = (-2.35, 1.72, 1.30, 3.44), (0.15, 2.35, 1.15, 2.20), (2.55, 2.35, 1.15, 2.20)
    b1, b2, b3 = (-2.35, 5.50, 1.10, 2.50), (0.15, 5.50, 1.10, 2.50), (2.55, 5.50, 1.10, 2.50)
    north = [(1.8, 1.36, 1.0, 2.72), (-1.4, 2.2, 1.0, 1.2), (1.8, 5.5, 0.9, 1.2), (-1.4, 5.5, 0.9, 1.2)]
    body(x0, x1, y0, y1, h, {"s": [door, w1, w2, b1, b2, b3], "n": north, "w": [(-0.9, 5.4, 0.8, 1.1)]}, mat=STUCCO_O)
    core(x0, x1, y0, y1, 0.0, h)
    o = 4.0
    tiled("s", x0, x1, o, 0.0, 1.15, P_OCHRE, [door])
    tiled("s", x0, x1, o, 1.15, 3.80, P_WHITE, [door, w1, w2])
    tiled("s", x0, x1, o, 3.80, 7.35, T_BLUE, [b1, b2, b3])
    for a, b in ((x0, -3.16), (-1.54, x1)):
        tile_line("s", a, b, o + 0.02, 1.17, P_BLUE, 0.15)
    tile_line("s", x0, x1, o + 0.02, 7.24, P_BLUE, 0.22)
    tile_line("s", x0, x1, o + 0.02, 3.80, P_BLUE, 0.22)
    for u, z, w, hh in (w1, w2, b1, b2, b3):
        tile_frame("s", u, o + 0.02, z, w, hh, P_BLUE, 0.15, z < 4)
        # Coronament de rajola groga, en ventall
        for i in range(5):
            f("s", u + (i - 2) * 0.24, o + 0.05, z + hh / 2 + 0.21 + 0.035 * (2 - abs(i - 2)), 0.225, 0.05, 0.13 + 0.07 * (2 - abs(i - 2)), P_OCHRE, 0.0)
    fboxes("s", [(-2.35 + s * 0.725, o + 0.03, 1.72, 0.15, 0.06, 3.44) for s in (-1, 1)] + [(-2.35, o + 0.03, 3.515, 1.60, 0.06, 0.15)], P_BLUE)
    for s in (-1, 1):                            # pilastres de rajola a les vores
        for k in range(11):
            f("s", s * 3.86, o + 0.05, 4.10 + k * 0.29, 0.27, 0.05, 0.27, (P_OCHRE, P_BLUE)[k % 2], 0.0)
    raised_door("s", -2.35, o, 1.30, 3.44, W_BLUE)
    opening("s", w1, o, "reixa", 0.0, 2, 3, frame=W_BLUE)
    opening("s", w2, o, "", 0.0, 2, 3, frame=W_BLUE)
    for i, hh in enumerate((b1, b2, b3)):
        opening("s", hh, o, "porticons", 0.35 * (i == 1), 2, 3, (i != 2, True), frame=W_CREAM, sill=STONE, shutter=W_BLUE)
    forged_balcony("s", -1.10, o + 0.01, 4.24, 3.75, 0.62, STONE, P_WHITE)
    forged_balcony("s", 2.55, o + 0.01, 4.24, 1.65, 0.62, STONE, P_WHITE)
    for u in (-1.1, 2.55):
        anchor("balcony", (u, -4.35, 4.24))
    cornice(x0, x1, y0, y1, 7.36, "s", CORNICE, P_WHITE)
    fboxes("s", [(x0 + 0.2 + 0.40 * i, o + 0.11, 7.30, 0.14, 0.20, 0.13) for i in range(20)], P_OCHRE)
    bald("s", [(-0.95, 6.1, 4, 5), (3.35, 4.35, 3, 6), (1.2, 1.7, 4, 5), (-3.7, 6.5, 4, 3), (-1.3, 3.0, 3, 4), (1.05, 4.9, 3, 4)], o + 0.02, seed=6)
    fboxes("s", [(1.35, o + 0.035, 3.17, 0.92, 0.05, 0.42)], P_WHITE)
    fboxes("s", [(1.35, o + 0.045, 3.17 + q * 0.215, 0.98, 0.05, 0.04) for q in (-1, 1)], P_BLUE)
    letters("s", 1.35, o + 0.06, 3.06, 0.15, "V · 1912", P_BLUE)
    gable_x(P, x0, x1, y0, y1, h, 1.65, STUCCO_O, 0.42, courses=5)
    testers(x0, x1, y0, y1, h, 1.65, STUCCO_O)
    solid((8.0, 4.4, 1.2), (0, 0, h + 0.5))
    back(x0, x1, y1, h, north)
    side_blind("e", y0, y1, 4.0, h, seed=12)
    side_blind("w", y0, y1, 4.0, h, seed=15)
    A.hatch("w", -0.9, 4.0, 5.4, 0.8, 1.1, "vidre", W_BROWN)
    tide("s", x0, -3.01, o + 0.02, 11, 0.98)
    tide("s", -1.69, x1, o + 0.02, 14, 0.98)
    tide("n", x0, 1.3, o, 12, 0.95)
    tide("n", 2.3, x1, o, 16, 0.95)
    tide("e", y0, y1, o, 17, 0.95)
    tide("w", y0, y1, o, 19, 0.95)
    # Vida: corriola per pujar coves des de la barca, roba i testos
    pipe([(0.15, -3.98, 7.02), (0.15, -4.95, 7.08)], 0.03, IRON, 0, 6)
    pipe([(0.15, -3.98, 6.62), (0.15, -4.5, 7.03)], 0.02, IRON, 0, 6)
    ring(0.10, 0.025, (0.15, -4.88, 6.94), RUST, (0, pi / 2, 0), 12, 5)
    line((0.15, -4.98, 6.94), (0.15, -4.98, 2.1), 0.0, 0.011, ROPE, 1)
    turn([(0, 0), (0.17, 0), (0.24, 0.30), (0.22, 0.30), (0.15, 0.03), (0, 0.03)], "MAT_KcThatch", (0.15, -4.98, 1.78), segs=10)
    pipe([(0.38, -4.98, 2.06), (0.33, -4.98, 2.28), (0.15, -4.98, 2.38), (-0.03, -4.98, 2.28), (-0.08, -4.98, 2.06)], 0.010, ROPE, 0.08, 5)
    for u in (2.05, 3.0):
        turn([(0, 0), (0.10, 0), (0.15, 0.22), (0.12, 0.22), (0, 0.18)], ROOF, (u, -4.42, 4.24), segs=8)
        plant(u, -4.42, 4.42, 0.45, 10, int(u * 9), "MAT_KcLeafLight")
    lantern_oil(-1.42, -4.28, 3.35, 0.08)
    pipe([(-1.42, -4.0, 3.42), (-1.42, -4.28, 3.36)], 0.012, IRON, 0, 5)
    antenna(-1.8, 0.6, 8.9, 2.0, 3)
    thrift(dict(HOUSE, **{"MAT_RuinPlaster": STUCCO_O}))


@asset("VLC_CasaCantonada", "Casa de cantonada amb frontó", "edifici", "valencia", budget=18000)
def casa_cantonada():
    """8 × 8 m amb façana a sud i a est; 10 m fins a la punta del frontó. Botiga a la cantonada."""
    x0, x1, y0, y1, h = -4.0, 4.0, -4.0, 4.0, 7.6
    o = 4.0
    low = {"s": [(-2.55, 1.72, 1.25, 3.44), (0.0, 2.35, 1.10, 2.20), (2.45, 1.78, 1.50, 3.56)], "e": [(-2.45, 1.78, 1.50, 3.56), (0.0, 2.35, 1.10, 2.20), (2.4, 2.35, 1.10, 2.20)]}
    up = {"s": [(-2.55, 5.45, 1.05, 2.45), (0.0, 5.45, 1.05, 2.45), (2.45, 5.45, 1.05, 2.45)], "e": [(-2.45, 5.45, 1.05, 2.45), (0.0, 5.45, 1.05, 2.45), (2.4, 5.45, 1.05, 2.45)]}
    north = [(-1.6, 1.36, 1.0, 2.72), (1.3, 2.2, 1.0, 1.2), (-1.6, 5.5, 0.9, 1.2), (1.3, 5.5, 0.9, 1.2)]
    body(x0, x1, y0, y1, h, {"s": low["s"] + up["s"], "e": low["e"] + up["e"], "n": north}, mat=STUCCO)
    core(x0, x1, y0, y1, 0.0, h)
    for face in "se":
        doors = [q for q in low[face] if q[3] > 3]
        lows = sorted((q[0] - q[2] / 2, q[0] + q[2] / 2) for q in doors)
        tiled(face, x0, x1, o, 0.0, 1.15, P_GREEN, doors)
        tiled(face, x0, x1, o, 1.15, 3.80, T_YELLOW, low[face])
        tiled(face, x0, x1, o, 3.80, 7.30, P_WHITE, up[face])
        at = x0
        for a, b in lows + [(x1, x1)]:
            if a - at > 0.05:
                tile_line(face, at, a, o + 0.02, 1.17, P_WINE, 0.15)
            at = b
        for z, m, hh in ((3.80, P_WINE, 0.22), (7.18, P_GREEN, 0.24)):
            tile_line(face, x0, x1, o + 0.02, z, m, hh)
        for i in range(27):                      # escacat sota la cornisa
            f(face, x0 + 0.15 + 0.296 * i, o + 0.035, 6.96 + 0.07 * (i % 2 * 2 - 1), 0.147, 0.03, 0.14, P_OCHRE, 0.0)
        for u, z, w, hh in up[face]:
            tile_frame(face, u, o + 0.02, z, w, hh, P_GREEN, 0.15, False)
        for u, z, w, hh in low[face]:
            tile_frame(face, u, o + 0.02, z, w, hh, P_WINE, 0.15, hh < 3)
        for u, z, w, hh in up[face]:
            opening(face, (u, z, w, hh), o, "porticons" if u < 1 else "", 0.0, 2, 3, (True, u < 0), frame=W_CREAM, shutter=W_GREEN)
    raised_door("s", -2.55, o, 1.25, 3.44, W_RED)
    for face, u in (("s", 2.45), ("e", -2.45)):  # botiga de la cantonada, dues portes
        raised_door(face, u, o, 1.50, 3.56, W_GREEN, "plafons")
    for face, u in (("s", 0.0), ("e", 0.0), ("e", 2.4)):
        opening(face, (u, 2.35, 1.10, 2.20), o, "reixa" if face == "s" else "", 0.0, 2, 3, frame=W_GREEN)
    # Balcó que tomba la cantonada
    for face, u in (("s", 2.6), ("e", -2.6)):
        f(face, u + (0.31 if face == "s" else 0), o + 0.30, 4.16, 2.8 + (0.62 if face == "s" else 0), 0.64, 0.09, STONE, 0.0)
        for d in (-1.1, 0.2, 1.2):
            pipe([place(face, u + d, o - 0.02, 3.72), place(face, u + d, o + 0.2, 3.80), place(face, u + d, o + 0.52, 4.10)], 0.018, IRON, 0.15, 5, 2)
    e = 4.58
    for (ax, ay), (bx, by) in (((1.24, -e), (e, -e)), ((e, -e), (e, -1.24)), ((1.24, -e), (1.24, -4.0)), ((e, -1.24), (4.0, -1.24))):
        for hh, d in ((0.96, 0.05), (0.78, 0.022), (0.08, 0.03)):
            add(bar3((ax, ay, 4.21 + hh), (bx, by, 4.21 + hh), d, d * 0.7, IRON, 0.0))
        ln = abs(bx - ax) + abs(by - ay)
        n = max(2, round(ln / 0.115))
        boxes([(ax + (bx - ax) * i / n, ay + (by - ay) * i / n, 4.21 + 0.43, 0.016, 0.016, 0.72) for i in range(1, n)], IRON)
        for i in range(max(1, round(ln / 0.20))):
            t = (i + 0.5) / max(1, round(ln / 0.20))
            ring(0.068, 0.009, (ax + (bx - ax) * t, ay + (by - ay) * t, 4.21 + 0.87), IRON, (pi / 2, 0, 0) if ay == by else (0, pi / 2, 0), 8, 3)
    solid((3.4, 0.62, 1.1), (2.9, -4.30, 4.65))
    solid((0.62, 3.4, 1.1), (4.30, -2.9, 4.65))
    anchor("balcony", (2.6, -4.3, 4.21))
    for s in (0,):
        quoins("s", x1, o + 0.02, 4.3, 7.05, -1, P_WINE, 0.30, 0.42, 0.28)
        quoins("e", -4.0, o + 0.02, 4.3, 7.05, 1, P_WINE, 0.30, 0.42, 0.28)
    cornice(x0, x1, y0, y1, 7.30, "se", CORNICE, P_WHITE)
    # Terrat amb ampit; frontó corb a cada façana
    flat_roof(x0, x1, y0, y1, h, 0.80, 0.24, STUCCO, P_WHITE)
    for face, u in (("s", 0.0), ("e", 0.0)):
        pts = [(-2.4, 7.62), (-2.4, 8.55), (-1.9, 8.62), (-1.5, 8.95), (-1.0, 9.45), (-0.5, 9.75), (0, 9.86), (0.5, 9.75), (1.0, 9.45), (1.5, 8.95), (1.9, 8.62), (2.4, 8.55), (2.4, 7.62)]
        add(flat(face, [(u + a, b) for a, b in pts][::-1] if face in "s" else [(u + a, b) for a, b in pts][::-1], o - 0.32, o + 0.03, P_WHITE, "Fronto"))
        arch_band(face, [(u + a, b) for a, b in pts[1:-1]][::-1], o - 0.02, 0.16, 0.14, P_GREEN)
        pts2 = [(u + 0.62 * cos(tau * i / 24), 8.72 + 0.62 * sin(tau * i / 24)) for i in range(24)]
        add(flat(face, pts2, o, o + 0.055, P_BLUE, "Medallo"))
        add(flat(face, [(u + (a - u) * 0.82, 8.72 + (b - 8.72) * 0.82) for a, b in pts2], o, o + 0.075, P_WHITE, "Medallo"))
        for s in (-1, 1):
            f(face, u + s * 2.55, o - 0.14, 8.45, 0.42, 0.42, 1.65, P_WHITE, 0.02)
            c = place(face, u + s * 2.55, o - 0.14, 9.28)
            turn([(0.24, 0), (0.24, 0.06), (0.10, 0.12), (0.17, 0.28), (0.17, 0.40), (0.05, 0.52), (0, 0.60)], P_GREEN, c, segs=10)
    orange_branch("s", 0, o + 0.07, 8.72, 0.95, 3, 2, leaf_="MAT_KcGlazeTurquoise", flower=False)
    letters("e", 0, o + 0.075, 8.55, 0.36, "1909", P_BLUE)
    for s in (-1, 1):
        star_plate("s", s * 1.35, o + 0.02, 8.42, 0.20, 0.04, P_BLUE, 8)
        star_plate("e", s * 1.35, o + 0.02, 8.42, 0.20, 0.04, P_BLUE, 8)
    f("s", 1.12, o + 0.05, 3.10, 0.92, 0.05, 0.46, "MAT_KcSignBlue", 0.006)
    letters("s", 1.12, o + 0.078, 3.13, 0.13, "FORN", "MAT_KcSignWhite")
    letters("s", 1.12, o + 0.078, 2.95, 0.10, "DEL MAR", "MAT_KcSignWhite")
    bald("s", [(-1.25, 2.0, 3, 6), (0.95, 5.6, 4, 5), (-3.7, 4.6, 3, 5)], o + 0.02, seed=9)
    bald("e", [(-1.1, 1.9, 3, 5), (1.15, 4.7, 4, 6), (3.35, 2.0, 3, 4), (0.9, 1.5, 3, 4)], o + 0.02, seed=8)
    back(x0, x1, y1, h, north)
    side_blind("w", y0, y1, 4.0, h, seed=25)
    tide("s", x0, -3.18, o + 0.02, 21, 0.98)
    tide("s", -1.92, 1.70, o + 0.02, 22, 0.98)
    tide("s", 3.20, x1 + 0.03, o + 0.02, 23, 0.98)
    tide("e", y0 - 0.03, -3.20, o + 0.02, 24, 0.98)
    tide("e", -1.70, y1, o + 0.02, 25, 0.98)
    tide("n", x0, -2.1, o, 26, 0.95)
    tide("n", -1.1, x1, o, 27, 0.95)
    tide("w", y0, y1, o, 28, 0.95)
    # Terrat amb caseta, bassa de pluja i hort
    box((2.2, 2.0, 2.3), (-2.4, 2.4, h + 1.15), WHITE, 0.02, segs=1)
    box((2.5, 2.3, 0.12), (-2.4, 2.4, h + 2.36), ROOF, 0.0, segs=1)
    f("s", -2.4, -1.40 + 0.0, h + 1.05, 0.85, 0.08, 2.05, W_GREEN, 0.006)
    solid((2.2, 2.0, 2.3), (-2.4, 2.4, h + 1.15))
    water_tank(1.9, 2.2, h, 0.62, 1.2, ZINC)
    for x, y in ((-0.6, -2.6), (0.8, -2.6)):
        box((1.1, 0.5, 0.35), (x, y, h + 0.17), PLANKG, 0.0, segs=1)
        for i in range(4):
            plant(x - 0.4 + 0.27 * i, y, h + 0.33, 0.55, 8, i, "MAT_KcLeafLight")
    solid((8.0, 0.3, 0.9), (0, -3.85, h + 0.4))
    solid((0.3, 8.0, 0.9), (3.85, 0, h + 0.4))
    thrift(dict(HOUSE, **{WHITE: STUCCO, "MAT_KcGlazeTurquoise": P_GREEN, "MAT_KcSignBlue": P_BLUE, "MAT_KcSignWhite": P_WHITE}))


@asset("VLC_CasaEnfonsada", "Casa enfonsada fins al primer pis", "ruina", "valencia", budget=14000)
def casa_enfonsada():
    """8 × 8 m: s'ha assentat i vinclat; l'aigua arriba al balcó, que ara fa de moll. S'entra pel balcó."""
    n0 = len(P)
    x0, x1, y0, y1, h = -4.0, 4.0, -4.0, 4.0, 4.05
    o = 4.0
    b = [(-2.45, 1.80, 1.10, 2.40), (0.0, 1.80, 1.10, 2.40), (2.45, 1.80, 1.10, 2.40)]
    north = [(-1.6, 1.9, 0.95, 1.2), (1.5, 1.9, 0.95, 1.2)]
    top = lambda u: 0.0 if u < 1.6 else -0.75 * min(1, (u - 1.6) / 1.6) + 0.10 * (int(u * 5) % 2)
    body(x0, x1, y0, y1, h, {"s": b, "n": north, "w": [(0.6, 1.9, 0.9, 1.2)]}, t=0.42, z0=-0.5, mat=STUCCO, collide=False)
    core(x0, x1, y0, y1, -0.4, h - 0.1)
    tiled("s", x0, x1, o, -0.5, 0.36, P_WHITE)
    tiled("s", x0, x1, o, 0.36, 3.75, T_YELLOW, b)
    tile_line("s", x0, x1, o + 0.02, 0.33, P_BLUE, 0.22)
    tile_line("s", x0, x1, o + 0.02, 3.62, P_BLUE, 0.22)
    for u, z, w, hh in b:
        tile_frame("s", u, o + 0.02, z, w, hh, P_BLUE, 0.15, False)
        # Els arcs de la planta de sota treuen el cap a ran d'aigua
        arch_band("s", [(u + p, -0.32 + q) for p, q in arc_curve("escarser", 1.25, 8)], o + 0.02, 0.16, 0.05, P_BLUE)
    cornice(x0, x1, y0, y1, 3.76, "s", CORNICE, P_WHITE)
    fboxes("s", [(x0 + 0.2 + 0.40 * i, o + 0.11, 3.70, 0.14, 0.20, 0.13) for i in range(20)], P_OCHRE)
    opening("s", b[0], o, "porticons", 0.0, 2, 3, (True, False), frame=W_CREAM, shutter=W_GREEN)
    opening("s", b[2], o, "tapiada")
    boxes([(2.45, -4.06, 1.1 + 0.33 * i, 1.35, 0.03, 0.17, 0, 0.05 * (-1) ** i) for i in range(5)], PLANKG)
    f("s", 0, o - 0.36, 1.80, 1.08, 0.03, 2.38, DARK, 0.0)
    leaf("s", 0, o - 0.22, 0.62, 1.06, 2.12, W_GREEN, "plafons")
    f("s", 0, o - 0.22, 2.87, 1.08, 0.04, 0.25, "MAT_GlassDirty", 0.0)
    f("s", 0, o - 0.14, 2.76, 1.08, 0.08, 0.06, W_GREEN, 0.0)
    for hh in north:
        opening("n", hh, o, "", 0.0, 2, 2, frame=W_BROWN)
    A.hatch("w", 0.6, 4.0, 1.9, 0.9, 1.2, "fusta", W_BROWN)
    bald("s", [(-3.75, 1.2, 4, 8), (1.0, 2.2, 5, 6), (3.3, 0.6, 4, 5), (-1.4, 0.7, 4, 4)], o + 0.02, seed=4)
    # Teulada: vessant del davant mig esfondrat, amb les bigues a la vista
    rise = 1.7
    zr = h + rise
    P0 = len(P)
    tiles(P, (x0 - 0.2, -4.42, h - 0.18), (1.2, -4.42, h - 0.18), (x0 - 0.2, 0, zr), (0.6, 0, zr), 6)
    tiles(P, (x1 + 0.2, 4.42, h - 0.18), (x0 - 0.2, 4.42, h - 0.18), (x1 + 0.2, 0, zr), (x0 - 0.2, 0, zr), 6)
    ridge(P, (x0 - 0.2, 0, zr), (2.8, 0, zr))
    for x in (-3.98, 3.98):
        add(loft([[(x + d, y, z) for y, z in ((-4.0, h - 0.05), (4.0, h - 0.05), (0, zr - 0.06))] for d in (-0.2, 0.2)], "Tester", STUCCO))
    for i in range(5):
        x = 1.35 + 0.62 * i
        cut = (0.0, 0.0, 0.45, 0.25, 0.0)[i]
        a, q = Vector((x, -4.3, h - 0.13)), Vector((x, 0, zr - 0.10))
        add(bar3(a, a.lerp(q, 1 - cut), 0.10, 0.15, SLEEPER, 0.0))
        if cut:
            e_ = a.lerp(q, 1 - cut)
            add(bar3(e_, (x + 0.1, e_.y + 0.5, h - 0.2), 0.09, 0.12, SLEEPER, 0.0))
    add(bar3((x0, 0, zr - 0.16), (x1, 0, zr - 0.16), 0.16, 0.18, SLEEPER, 0.0))
    box((7.0, 3.3, 0.10), (0.2, -2.0, h - 0.12), PLANKG, 0.0, segs=1)
    rng = Random(4)
    for i in range(16):
        add(chunk(rng, (rng.uniform(0.2, 0.42), 0.22, 0.10), (ROOF, "MAT_RuinPlaster")[i % 3 == 0], (rng.uniform(1.4, 3.6), rng.uniform(-3.4, -0.7), h - 0.03)))
    forged = 3.4
    f("s", 0, o + 0.42, 0.55, forged, 0.88, 0.09, STONE, 0.012)
    # Barana arrencada al mig, per on s'atraca
    for u0, u1 in ((-1.65, -0.62), (0.62, 1.65)):
        for hh, d in ((0.96, 0.05), (0.78, 0.022), (0.08, 0.03)):
            add(bar3((u0, -4.80, 0.60 + hh), (u1, -4.80, 0.60 + hh), d, d * 0.7, IRON, 0.0))
        s = -1 if u0 < 0 else 1
        for hh, d in ((0.96, 0.05), (0.08, 0.03)):
            add(bar3((s * 1.65, -4.80, 0.60 + hh), (s * 1.65, -4.0, 0.60 + hh), d, d * 0.7, IRON, 0.0))
        boxes([(u0 + (u1 - u0) * i / 9, -4.80, 1.06, 0.018, 0.018, 0.94) for i in range(10)] + [(s * 1.65, -4.80 + 0.8 * i / 7, 1.06, 0.018, 0.018, 0.94) for i in range(7)], IRON)
    side_blind("e", y0, y1, 4.0, h, seed=33)
    side_blind("w", y0, y1, 4.0, h, seed=35)
    bpy.context.view_layer.update()
    m = Matrix.Rotation(radians(2.2), 4, "Y") @ Matrix.Rotation(radians(-1.1), 4, "X")
    for q in P[n0:]:
        q.matrix_world = m @ q.matrix_world
        clip_floor(q)
    tide_pts = [(x0, y0 - 0.03), (x1, y0 - 0.03), (x1, y1), (x0, y1)]
    waterline([(x + 0.02, y) for x, y in tide_pts], 31, 0.62, 0.34, True, False)
    # Veïns: passera curta de taulons, corda, fanal
    boxes([(-0.42 + 0.21 * i, -4.82, 0.622, 0.19, 1.05, 0.035) for i in range(5)], PLANK)
    pile(0.85, -5.02, 1.75, 0.075, 3, 0.55)
    lash(0.85, -5.02, 1.2, 0.075, 4)
    lantern_oil(0.62, -4.32, 2.62, 0.05)
    pipe([(0.62, -3.95, 2.62), (0.62, -4.34, 2.62)], 0.012, IRON, 0, 5)
    solid((8.0, 7.9, h), (0, 0.02, h / 2))
    solid((8.0, 4.0, 1.2), (0, 0, h + 0.5))
    solid((3.4, 0.95, 0.6), (0, -4.42, 0.30))
    for s in (-1, 1):
        solid((1.05, 0.08, 1.0), (s * 1.13, -4.80, 1.1))
        solid((0.08, 0.8, 1.0), (s * 1.65, -4.4, 1.1))
    anchor("door", (0, -4.0, DECK), 0, 1.06, 2.12)
    thrift(HOUSE)


@asset("VLC_CasaEsventrada", "Casa esventrada amb escala a la vista", "ruina", "valencia", budget=16000)
def casa_esventrada():
    """8 × 8 m: falta la façana i mitja teulada. Plataforma a 0,60 m i escala fins al pis, a 3,92 m."""
    x0, x1, y0, y1 = -4.0, 4.0, -4.0, 4.0
    zf, z1 = DECK, 3.92
    o = 4.0
    north = [(-2.2, 2.4, 1.0, 1.3), (1.2, 2.4, 1.0, 1.3), (-2.2, 5.6, 1.0, 1.5), (1.2, 5.6, 1.0, 1.5)]
    fn, marks = jag(4, -1.3, 0.5, x0, x1)
    body(x0, x1, y0, y1, 7.0, {"n": north}, {"n": (fn, marks)}, faces="n", mat=STUCCO, collide=False)
    for h_ in north:
        opening("n", h_, o, "", 0.0, 2, 2, frame=W_BROWN)
    solid((8.0, 0.42, 6.6), (0, 3.79, 3.3))
    # Mitgeres que baixen cap al carrer
    broken_wall("w", [(-3.98, -2.2, 0, 3.0, 5.0, 0.7), (-2.2, 3.58, 0, 6.6, 7.4, 0.8)], 3.58, o, STUCCO, seed=3)
    broken_wall("e", [(-3.98, -1.0, 0, 1.6, 3.6, 0.6), (-1.0, 3.58, 0, 5.2, 7.2, 0.9)], 3.58, o, STUCCO_O, seed=7)
    # Resta de façana: brancal i un pany de rajola
    hole = [(-2.45, 2.3, 1.1, 2.1)]
    f1, m1 = jag(8, -1.6, 0.4, -4.0, -1.55)
    add(wall("s", -4.0, -1.55, 0, 4.9, 3.58, o, STUCCO, hole, f1, 0.02, m1))
    tiled("s", -4.0, -1.55, o, 0, 1.15, P_WHITE)
    add(wall("s", -4.0, -1.55, 1.15, 4.75, o - 0.02, o + 0.02, T_BLUE, hole, lambda u: f1(u) - 0.12, 0.0, m1))
    tile_line("s", -4.0, -1.56, o + 0.02, 1.17, P_BLUE)
    tile_frame("s", -2.45, o + 0.02, 2.3, 1.1, 2.1, P_BLUE)
    opening("s", hole[0], o, "", 0.0, 2, 3, frame=W_BLUE)
    solid((2.45, 0.42, 4.2), (-2.78, -3.79, 2.1))
    f2, m2 = jag(18, -0.5, 0.35, 2.9, 4.0)
    add(wall("s", 2.9, 4.0, 0, 1.6, 3.58, o, STUCCO, (), f2, 0.02, m2))
    tiled("s", 2.92, 4.0, o, 0, 1.0, P_WHITE)
    solid((1.1, 0.42, 1.4), (3.45, -3.79, 0.7))
    # Terra de baix, apujat amb taulons, i paviment hidràulic que encara s'aguanta al fons
    deck(-3.56, 3.56, -3.98, 1.2, zf, 4, "y", 0.22)
    box((7.15, 2.45, 0.5), (0, 2.38, zf - 0.262), "MAT_KcHydraulic", 0.0, segs=1)
    solid((7.15, 2.45, 0.6), (0, 2.38, 0.3))
    for y in (-3.6, -1.2, 0.95):
        boxes([(0, y, 0.50, 7.1, 0.13, 0.12)], SLEEPER)
        for x in (-3.0, -1.0, 1.0, 3.0):
            pile(x, y, 0.46, 0.08, int(x + y * 3), 0.40)
    # Envà amb portes i colors d'habitació
    hw = [(1.6, zf + 1.05, 0.9, 2.1)]
    add(wall("s", -3.58, 0.55, zf, z1 - 0.2, -1.10, -0.98, "MAT_KcStuccoGreen", (), None, 0.0))
    solid((4.13, 0.12, 3.1), (-1.5, 1.04, 2.2))
    f("s", -1.5, -0.968, zf + 0.62, 4.1, 0.03, 1.2, T_GREEN, 0.0)
    f("s", -1.5, -0.955, zf + 1.27, 4.12, 0.04, 0.12, P_GREEN, 0.0)
    for face, mat, u0, u1, a, b in (("e", "MAT_KcStuccoBlue", -1.95, 3.56, z1, 6.55), ("w", "MAT_KcStuccoRose", -0.8, 3.56, z1, 5.1)):
        s = -1 if face == "e" else 1             # pintura interior de les habitacions de dalt
        x = s * 3.572
        box((0.03, u1 - u0, b - a), (x, (u0 + u1) / 2, (a + b) / 2), mat, 0.0, segs=1)
        box((0.045, u1 - u0, 0.10), (x - s * 0.004, (u0 + u1) / 2, a + 0.95), P_OCHRE, 0.0, segs=1)
    # Pis de dalt: bigues i revoltons, trencat en diagonal cap al davant
    ends = [-1.2, -1.5, -0.8, -1.1, -0.2, 0.1, 0.5, 1.0, 1.1]
    for i, y in enumerate(ends):
        x = -3.2 + 0.80 * i
        if 0.6 < x < 3.0:
            y = max(y, 2.45)
        add(bar3((x, y - 0.35 - 0.15 * (i % 3), z1 - 0.24), (x, 3.62, z1 - 0.24), 0.13, 0.18, SLEEPER, 0.0))
    for i in range(8):
        a, b = -3.58 + 0.80 * i + (0 if i else 0), -3.58 + 0.80 * (i + 1) + (0.76 if i == 7 else 0)
        y = max(ends[i], ends[min(i + 1, 8)])
        if a + 0.4 > 0.6 and a < 2.9:
            y = 2.45
        box((b - a, 3.60 - y, 0.13), ((a + b) / 2, (y + 3.60) / 2, z1 - 0.075), ("MAT_KcHydraulic", "MAT_KcHydraulic", ROOF)[i % 3 == 2 and 2 or 0], 0.0, segs=1)
        solid((b - a, 3.60 - y, 0.24), ((a + b) / 2, (y + 3.60) / 2, z1 - 0.13))
    # Escala de volta: 20 graons al llarg de X, arrambada al fons
    n, rise = 20, (z1 - zf) / 20
    run, xs, yc, w = 0.24, -1.72, 1.86, 1.04
    sx = 2.95
    for i in range(n):
        z = zf + rise * (i + 1)
        x = sx - run * (i + 0.5) + 0.0
        if i >= n - 1:
            break
        box((run + 0.03, w, 0.055), (x, yc, z - 0.027), PLANK, 0.0, segs=1)
        box((0.03, w - 0.02, rise), (x + run / 2, yc, z - rise / 2 - 0.05), T_GREEN if i % 2 else P_WHITE, 0.0, segs=1)
        solid((run, w, 0.20), (x, yc, z - 0.10))
    A_, B_ = Vector((sx, yc, zf - 0.02)), Vector((sx - run * (n - 1), yc, z1 - rise - 0.10))
    add(loft([[(p.x, p.y - w / 2 + 0.03, p.z - t) for t in (0.10, 0.26)] + [(p.x, p.y + w / 2 - 0.03, p.z - t) for t in (0.26, 0.10)] for p in (A_ + Vector((0, 0, 0.06)), B_)], "Volta", "MAT_RuinPlaster"))
    for i in range(0, 19, 3):
        x = sx - run * (i + 0.5)
        box((0.03, 0.03, 0.92), (x, yc - w / 2 + 0.04, zf + rise * (i + 1) + 0.44), IRON, 0.0, segs=1)
    add(bar3((sx - 0.1, yc - w / 2 + 0.04, zf + rise + 0.90), (sx - run * 18.5, yc - w / 2 + 0.04, zf + rise * 19 + 0.90), 0.05, 0.05, W_BROWN, 0.0))
    # Teulada que queda, i la que penja
    tiles(P, (4.1, 4.42, 6.65), (-4.1, 4.42, 6.65), (2.6, 1.3, 7.75), (-4.1, 1.0, 7.95), 5)
    add(bar3((-3.9, 1.15, 7.74), (3.7, 1.25, 7.60), 0.16, 0.18, SLEEPER, 0.0))
    for i in range(6):
        x = -3.5 + 1.3 * i
        add(bar3((x, 3.75, 6.72), (x, 0.7 - 0.5 * (i % 2), 7.86 + 0.17 * (i % 2)), 0.10, 0.13, SLEEPER, 0.0))
    for x in (-3.78, 3.78):
        box((0.36, 0.40, 1.35 if x > 0 else 0.6), (x, 1.2, 6.95 if x > 0 else 7.36), STUCCO if x < 0 else STUCCO_O, 0.0, segs=1)
    # Restes de vida: llit a dalt, quadre, cuina a baix, runa i roba
    box((0.95, 1.9, 0.10), (-2.6, 2.3, z1 + 0.40), "MAT_KcClothWhite", 0.03)
    for y in (1.36, 3.24):
        pipe([(-3.08, y, z1), (-3.08, y, z1 + 0.95), (-2.12, y, z1 + 0.95), (-2.12, y, z1)], 0.022, IRON, 0.12, 6)
    boxes([(-2.6, 2.3, z1 + 0.30, 0.92, 1.88, 0.04)], IRON)
    f("s", -2.2, -0.945, zf + 1.95, 0.5, 0.04, 0.62, W_BROWN, 0.006)
    f("s", -2.2, -0.92, zf + 1.95, 0.40, 0.012, 0.52, "MAT_KcClothWhite", 0.0)
    box((1.6, 0.55, 0.85), (-2.6, 0.62, zf + 0.42), P_WHITE, 0.0, segs=1)
    box((1.7, 0.60, 0.06), (-2.6, 0.61, zf + 0.88), "MAT_KcMarbleWhite", 0.006, segs=1)
    boxes([(-2.6 + q * 0.4, 0.335, zf + 0.42, 0.68, 0.03, 0.62) for q in (-1, 1)], W_GREEN)
    solid((1.7, 0.6, 0.9), (-2.6, 0.62, zf + 0.45))
    turn([(0, 0), (0.15, 0), (0.17, 0.16), (0.15, 0.16), (0, 0.13)], RUST, (-2.9, 0.62, zf + 0.91), segs=10)
    debris(2.6, -2.6, 1.15, 0.75, 4, 14, ("MAT_RuinBrick", "MAT_RuinPlaster", ROOF), zf - 0.02)
    laundry((-3.62, -1.0, 3.3), (3.62, -0.6, 3.15), 3, n=7, sag=0.22)
    lantern_oil(-1.6, -1.05, z1 - 0.32, 0.25)
    tide("s", -4.0, -1.55, o + 0.02, 41, 0.98)
    tide("s", 2.9, 4.0, o + 0.02, 42, 0.90)
    tide("n", x0, x1, o, 43, 0.95)
    tide("e", y0, y1, o, 44, 0.95)
    tide("w", y0, y1, o, 45, 0.95)
    anchor("npc", (0.2, -1.8, zf), 0)
    anchor("npc", (-1.2, 2.6, z1), 0)
    thrift(dict(HOUSE, **{"MAT_KcMarbleWhite": P_WHITE, "MAT_Dust": STUCCO, "MAT_KcTarpBlue": W_BLUE, STUCCO_O: STUCCO, W_GREEN: P_GREEN, P_OCHRE: ROOF}))


@asset("VLC_Barraca", "Barraca valenciana sobre pilots", "edifici", "valencia", budget=15000)
def barraca():
    """Plataforma de 8 × 12 m a 0,60 m amb barraca de 5,2 × 8 m; 6,5 m fins a la creu."""
    zf = DECK
    deck(-4, 4, -6, 6, zf, 5, "y", 0.25)
    for y in (-5.7, -2.9, 0.0, 2.9, 5.7):
        box((7.9, 0.16, 0.16), (0, y, 0.47), SLEEPER, 0.0, segs=1)
        for x in (-3.75, -1.3, 1.3, 3.75):
            pile(x, y, 0.45, 0.11, int(x * 3 + y), 0.40)
    x0, x1, y0, y1 = -2.6, 2.6, -2.6, 5.4
    zw, zr = zf + 2.30, zf + 5.15
    slope = lambda u: zw + (zr - zw) * (1 - abs(u) / 2.6)
    # Testers alts de tova emblanquinada, amb sòcol blau; costats baixos
    hs = [(0.0, zf + 1.06, 1.0, 2.12), (-1.65, zf + 1.35, 0.62, 0.80)]
    hn = [(0.9, zf + 1.35, 0.7, 0.8)]
    for face, o, holes in (("s", 2.6, hs), ("n", 5.4, hn)):
        add(wall(face, x0, x1, zf - 0.03, zw, o - 0.34, o, WHITE, holes, lambda u: slope(u) - zw - 0.02, 0.02, (0.0,)))
        at = x0
        for a, b in ([(-0.5, 0.5)] if face == "s" else []) + [(x1, x1)]:
            f(face, (at + a) / 2, o + 0.005, zf + 0.30, a - at, 0.03, 0.62, "MAT_KcStuccoBlue", 0.0)
            at = b
    for face in "ew":
        hh = [(1.0, zf + 1.35, 0.6, 0.7), (3.6, zf + 1.35, 0.6, 0.7)]
        add(wall(face, y0 + 0.02, y1 - 0.02, zf - 0.03, zw, 2.6 - 0.34, 2.6, WHITE, hh, None, 0.02))
        f(face, 1.4, 2.605, zf + 0.30, 8.0, 0.03, 0.62, "MAT_KcStuccoBlue", 0.0)
        for q in hh:
            opening(face, q, 2.6, "", 0.0, 2, 2, frame=W_BLUE, sill="MAT_KcStuccoBlue")
    box((4.2, 7.0, 2.4), (0, 1.4, zf + 1.2), DARK, 0.0, segs=1)
    f("s", 0, 2.6 - 0.27, zf + 1.06, 1.0, 0.03, 2.12, DARK, 0.0)
    leaf("s", 0, 2.6 - 0.20, zf, 0.98, 2.10, W_BLUE, "taulons")
    opening("s", hs[1], 2.6, "reixa", 0.0, 2, 2, frame=W_BLUE, sill="MAT_KcStuccoBlue")
    for face, hh in (("s", (0.0, zf + 3.05, 0.55, 0.60)), ("n", (0.0, zf + 3.05, 0.5, 0.5))):
        A.hatch(face, hh[0], 2.62 if face == "s" else 5.42, hh[1], hh[2], hh[3], "fusta", W_BLUE)
    opening("n", hn[0], 5.4, "", 0.0, 2, 2, frame=W_BLUE, sill="MAT_KcStuccoBlue")
    thatch(x0, x1, y0, y1, zw, zr)
    for y in (y0 - 0.22, y1 + 0.22):             # creus de fusta als dos caps
        box((0.09, 0.09, 1.30), (0, y, zr + 0.42), SLEEPER, 0.008, segs=1)
        box((0.62, 0.08, 0.08), (0, y, zr + 0.72), SLEEPER, 0.008, segs=1)
    solid((5.2, 8.0, 2.1), (0, 1.4, zf + 1.05))
    solid((3.6, 8.3, 1.4), (0, 1.4, zw + 0.7))
    solid((1.6, 8.3, 1.4), (0, 1.4, zw + 2.1))
    # Porxo de parra davant de la porta, amb banc i gerres
    for x in (-2.4, 2.4):
        pile(x, -5.2, zf + 2.35, 0.06, int(x), 0, z0=zf - 0.05, segs=7)
        add(bar3((x, -5.4, zf + 2.36), (x, -2.5, zf + 2.28), 0.09, 0.10, SLEEPER, 0.0))
        solid((0.15, 0.15, 2.3), (x, -5.2, zf + 1.15))
    for i in range(7):
        y = -5.3 + 0.44 * i
        pipe([(-2.65, y, zf + 2.44), (2.65, y, zf + 2.43)], 0.022, "MAT_KcThatch", 0, 5)
    rng, rows = Random(3), []
    for i in range(170):
        p = Vector((rng.uniform(-2.5, 2.5), rng.uniform(-5.35, -2.75), zf + 2.46 + rng.uniform(-0.03, 0.10)))
        a = rng.random() * tau
        rows.append(leaf_blade(p, Vector((cos(a), sin(a), rng.uniform(-0.2, 0.4))), rng.uniform(0.26, 0.42), rng.uniform(0.18, 0.28), 0.10))
    blades(rows, "MAT_KcLeafLight")
    trunk([(2.25, -5.05, zf), (2.45, -5.15, zf + 1.2), (2.30, -5.0, zf + 2.4), (1.2, -4.4, zf + 2.47)], [0.055, 0.045, 0.035, 0.015], SLEEPER, 7, 0.1, 3, 4)
    box((1.5, 0.36, 0.06), (1.65, -2.95, zf + 0.45), PLANK, 0.006, segs=1)
    boxes([(1.65 + q * 0.6, -2.95, zf + 0.21, 0.07, 0.32, 0.42) for q in (-1, 1)], PLANK)
    solid((1.5, 0.4, 0.48), (1.65, -2.95, zf + 0.24))
    for x, y, s in ((-2.25, -2.95, 1.0), (-1.75, -3.05, 0.75)):
        turn([(0, 0), (0.13 * s, 0), (0.24 * s, 0.28 * s), (0.20 * s, 0.50 * s), (0.11 * s, 0.58 * s), (0.14 * s, 0.66 * s), (0.10 * s, 0.66 * s), (0, 0.55 * s)], ROOF, (x, y, zf), segs=12)
    crossed_net(lambda a, b: (2.64 + 0.10 * b + 0.02 * sin(a * 9), -2.2 + 3.2 * a, zf + 1.85 - 1.1 * b * (0.7 + 0.3 * sin(a * 5))), 16, 7)
    pipe([(2.66, -2.3, zf + 1.86), (2.66, 1.1, zf + 1.86)], 0.025, SLEEPER, 0, 6)
    boxes([(2.60, y, zf + 1.84, 0.14, 0.05, 0.05) for y in (-2.1, 0.9)], SLEEPER)
    for i in range(4):
        buoy(2.70, -1.9 + 0.8 * i, zf + 1.50 + 0.1 * (i % 2), 0.075, ORANGE)
    with group((-3.45, 1.4, zf + 0.30), (0, radians(12), 0)):
        rowboat(0, 0, -0.30, 0.0, 3.6, 0.95, 0.40, W_CREAM, W_GREEN, True, 0.0, 2, 4)
    solid((1.0, 3.6, 0.5), (-3.45, 1.4, zf + 0.25))
    letters("s", 0, 2.605, zf + 2.42, 0.15, "CA LA NURIETA", "MAT_KcStuccoBlue")
    lantern_oil(0.75, -2.70, zf + 2.27, 0.10)
    pipe([(0.75, -2.58, zf + 2.27), (0.75, -2.72, zf + 2.28)], 0.012, IRON, 0, 5)
    anchor("door", (0, -2.6, zf), 0, 0.98, 2.1)
    anchor("npc", (-0.8, -4.2, zf), 0)
    anchor("smoke", (0.6, 4.0, zr + 0.2))


def thatch(x0, x1, y0, y1, zw, zr, over=0.42, thick=0.30):
    """Coberta de palla molt inclinada: capes que es veuen, ràfec espès i carener relligat."""
    a = x1
    k = (zr - zw) / a
    ya, yb = y0 - 0.30, y1 + 0.30
    n = 7
    rng = Random(8)
    for s in (-1, 1):
        rows = []
        us = [(a + over) * (1 - i / n) for i in range(n + 1)]
        for i in range(n):
            u0, u1 = us[i], us[i + 1] - 0.05
            q = lambda u, d: (s * u, zw + (a - u) * k + d)
            m = 13
            vs, fs = [], []
            for j in range(m + 1):
                y = ya + (yb - ya) * j / m
                w = rng.uniform(-0.05, 0.05)
                lo, hi = q(u0 + w, 0.0), q(max(0.0, u1), 0.0)
                vs += [(lo[0], y, lo[1] - 0.02), (lo[0] + s * 0.06, y, lo[1] + thick * 0.95 + rng.uniform(-0.03, 0.03)), (hi[0], y, hi[1] + thick * 0.72), (hi[0], y, hi[1] - 0.02)]
            for j in range(m):
                e, g = j * 4, j * 4 + 4
                for p, r in ((0, 1), (1, 2), (2, 3), (3, 0)):
                    fs.append((e + p, g + p, g + r, e + r) if s < 0 else (e + p, e + r, g + r, g + p))
            fs += [(0, 1, 2, 3) if s < 0 else (3, 2, 1, 0), tuple(m * 4 + v for v in ((3, 2, 1, 0) if s < 0 else (0, 1, 2, 3)))]
            obj = raw(vs, fs, "MAT_KcThatch", 25.0, "Palla")
            bm = bmesh.new()
            bm.from_mesh(obj.data)
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            bm.to_mesh(obj.data)
            bm.free()
    turn([(0, ya - 0.04), (0.26, ya - 0.04), (0.29, (ya + yb) / 2), (0.26, yb + 0.04), (0, yb + 0.04)], "MAT_KcThatch", (0, 0, zr + 0.18), (-pi / 2, 0, 0), 10, 50)
    for i in range(9):
        y = ya + 0.3 + (yb - ya - 0.6) * i / 8
        ring(0.29, 0.018, (0, y, zr + 0.18), ROPE, (pi / 2, 0, 0), 12, 4)
    for s in (-1, 1):                            # canyes que premen la palla
        for t in (0.35, 0.7):
            u = a * t
            z = zw + (a - u) * k + thick * 1.0
            pipe([(s * (u + 0.03), ya + 0.1, z), (s * (u + 0.03), yb - 0.1, z)], 0.022, SLEEPER, 0, 5)
