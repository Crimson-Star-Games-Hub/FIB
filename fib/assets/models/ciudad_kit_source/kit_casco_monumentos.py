"""Casco Viejo: façana barroca, mòdul de porxo, porta de ciutat, font, creu, pou i estàtua."""
from casco_parts import *  # noqa: F401,F403
from casco_parts import CORNICE, STRING


def octagon(r, turn_=pi / 8):
    """Contorn octogonal antihorari; `r` és l'apotema."""
    k = r / cos(pi / 8)
    return [(k * cos(turn_ + tau * i / 8), k * sin(turn_ + tau * i / 8)) for i in range(8)]


def niche(u, o, z, w, h, figure=True, s=1.0):
    """Nínxol amb petxina, brancals, peanya i sant (cara 's')."""
    top = z + h - w / 2
    pts = [(u - w / 2, z), (u + w / 2, z), (u + w / 2, top)] + [(u + w / 2 * cos(pi * i / 8), top + w / 2 * sin(pi * i / 8)) for i in range(1, 8)] + [(u - w / 2, top)]
    add(flat("s", pts, o - 0.03, o + 0.03, STONE_DARK, "Ninxol"))
    archivolt("s", u, top, w, o, 0.20, 0.22, n=10)
    for q in (-1, 1):
        f("s", u + q * (w / 2 + 0.10), o + 0.10, z + (h - w / 2) / 2, 0.20, 0.26, h - w / 2, STONE, 0.02)
    for i in range(1, 7):
        a = pi * i / 7
        add(bar3(place("s", u, o + 0.05, top + 0.02), place("s", u + w * 0.45 * cos(a), o + 0.05, top + w * 0.45 * sin(a)), 0.05, 0.05, STONE, 0.0))
    f("s", u, o + 0.22, z - 0.09, w + 0.6, 0.56, 0.18, STONE, 0.03)
    f("s", u, o + 0.16, z - 0.28, w * 0.7, 0.36, 0.22, STONE, 0.05)
    if figure:
        robed((u, -(o + 0.26), z), 0, s, STONE, 1300)


@asset("KC_FachadaIglesia", "Façana d'església barroca", "modul", "casco", budget=22000)
def fachada_iglesia():
    """Frontis de 14 m: el pla de darrere és a y = 0 i s'hi pot adossar qualsevol nau."""
    o, W = 1.1, 6.8
    gate = arc_hole(0, 3.0, 2.8)
    add(wall("s", -W, W, 0, 8.6, 0.0, o, WALL, [gate], None, 0.03))
    arched("s", 0, 3.0, 2.8, 0.0, o)
    add(wall("s", -3.7, 3.7, 8.58, 14.4, 0.02, o - 0.02, WALL, [(0, 11.2, 2.0, 2.0)], None, 0.03))
    solid((2 * W, 1.3, 8.6), (0, -0.6, 4.3))
    solid((7.4, 1.2, 7.4), (0, -0.6, 12.2))
    # Portada.
    f("s", 0, 0.52, 2.2, 2.78, 0.04, 4.38, DARK, 0.0)
    leaf("s", 0, 0.60, 0, 2.76, 3.0, JOINERY)
    f("s", 0, 0.62, 3.06, 2.78, 0.14, 0.14, JOINERY, 0.01)
    for i in range(1, 8):
        a = pi * i / 8
        add(bar3(place("s", 0, 0.6, 3.1), place("s", 1.36 * cos(a), 0.6, 3.05 + 1.34 * sin(a)), 0.035, 0.035, IRON, 0.0))
    archivolt("s", 0, 3.0, 2.8, o, 0.36, 0.16)
    anchor("door", (0, -o, 0), 0, 2.8, 3.0)
    for s in (-1, 1):
        f("s", s * 1.595, o - 0.02, 1.48, 0.38, 0.26, 2.94, STONE, 0.02)
        f("s", s * 2.42, o + 0.32, 0.55, 0.62, 0.74, 1.10, STONE, 0.03)
        column(s * 2.42, -(o + 0.36), 1.10, 5.05, 0.25, segs=16)
        f("s", s * 2.42, o + 0.03, 3.0, 0.72, 0.14, 3.9, STONE, 0.02)
        for u in (3.55, 6.25):
            pilaster("s", s * u, o, 0.0, 7.9, 0.72, 0.18)
        pilaster("s", s * 3.2, o - 0.02, 9.2, 13.7, 0.62, 0.16)
        niche(s * 4.9, o, 3.1, 1.05, 2.5, True, 0.92)
        shield("s", s * 4.9, o, 7.0, 0.62)
        # Aletó amb voluta entre el cos baix i l'alt.
        curve = [(3.68, 8.7), (6.5, 8.7), (6.5, 9.15)] + [(6.45 - 2.75 * (t / 8), 9.2 + 3.6 * (t / 8) ** 2.4) for t in range(1, 9)]
        add(flat("s", [(s * a, b) for a, b in curve], 0.12, o - 0.12, WALL, "Aleto"))
        add(tube([place("s", s * a, o / 2, b + 0.05) for a, b in curve[2:]], 0.15, STONE, 1, 8))
        volute("s", s * 5.95, o - 0.14, 9.55, 0.55, s, depth=0.20)
        volute("s", s * 3.98, o - 0.14, 12.2, 0.30, -s, depth=0.16)
        f("s", s * 6.35, o / 2, 9.35, 0.66, 0.66, 0.9, STONE, 0.04)
        turn([(0, 0), (0.24, 0), (0.28, 0.12), (0.14, 0.28), (0.30, 0.62), (0.26, 0.82), (0.08, 1.05), (0.10, 1.18), (0, 1.32)], STONE, (s * 6.35, -o / 2, 9.8), segs=14)
    f("s", 0, o + 0.30, 5.22, 5.9, 0.86, 0.36, STONE, 0.03)
    f("s", 0, o + 0.36, 5.46, 6.2, 1.04, 0.14, STONE, 0.03)
    pediment("s", 0, o + 0.42, 5.64, 5.7, 1.15, broken=0.45, curved=True)
    niche(0, o, 6.05, 0.95, 1.9, True, 0.74)
    # Entaulaments.
    for a, b, z, off in ((-W, W, 8.0, o), (-3.7, 3.7, 13.75, o - 0.02)):
        f("s", (a + b) / 2, off + 0.03, z + 0.14, b - a + 0.06, 0.16, 0.34, STONE, 0.015)
        moulding("s", a - 0.1, b + 0.1, off + 0.08, z + 0.32, CORNICE)
        f("s", (a + b) / 2, off / 2 + 0.10, z + 0.68, b - a + 0.3, off + 0.35, 0.09, STONE, 0.02)
    # Òcul motllurat amb vitrall.
    eye = sweep([(cos(tau * i / 28), sin(tau * i / 28)) for i in range(28)], 0.0, [(-0.16, -0.30), (0.46, -0.02), (0.42, 0.12), (0.30, 0.12), (0.10, 0.20), (-0.02, 0.16), (-0.08, 0.22), (-0.20, 0.16)])
    eye.location, eye.rotation_euler = (0, -o + 0.02, 11.2), (pi / 2, 0, 0)
    f("s", 0, 0.55, 11.2, 1.96, 0.04, 1.96, "MAT_StainedBlue", 0.0)
    for i in range(4):
        a = pi * i / 4
        add(bar3(place("s", -0.96 * cos(a), 0.6, 11.2 - 0.96 * sin(a)), place("s", 0.96 * cos(a), 0.6, 11.2 + 0.96 * sin(a)), 0.05, 0.05, STONE, 0.0))
    ring(0.42, 0.04, (0, -0.62, 11.2), STONE, (pi / 2, 0, 0))
    # Frontó de coronament i creu.
    add(flat("s", [(-3.6, 14.4), (3.6, 14.4)] + [(3.6 * cos(pi * i / 14), 14.4 + 1.75 * sin(pi * i / 14)) for i in range(1, 14)], 0.06, o - 0.06, WALL, "Timpa"))
    pediment("s", 0, o - 0.1, 14.55, 7.7, 1.85, curved=True)
    shield("s", 0, o - 0.04, 15.35, 0.62)
    f("s", 0, o / 2, 16.32, 0.7, 0.7, 0.5, STONE, 0.05)
    f("s", 0, o / 2, 17.25, 0.08, 0.08, 1.7, IRON, 0.01)
    f("s", 0, o / 2, 17.6, 0.8, 0.07, 0.08, IRON, 0.01)
    for a, b in ((-W - 0.06, -2.85), (2.85, W + 0.06)):
        f("s", (a + b) / 2, o - 0.02, 0.42, b - a, 0.30, 0.84, STONE_DARK, 0.03)
    steps("s", 0, o + 0.02, 4.0, 1, 0.14, 1.3)


@asset("KC_PorcheModulo", "Mòdul de porxo de 4 m", "modul", "casco", prop=False, budget=5000)
def porche_modulo():
    """S'enrajola cada 4 m en X. La paret de l'edifici és a y = 0; el porxo fa 3,2 m de fons i a sobre hi ha terrat."""
    zs, w, d = 2.7, 2.9, 3.2
    hole = arc_hole(0, zs, w)
    add(wall("s", -2.0, 2.0, 0, 4.7, d - 0.6, d, STONE, [hole], None, 0.0))
    arched("s", 0, zs, w, d - 0.6, d, STONE)
    archivolt("s", 0, zs, w, d, 0.26, 0.09, STONE_DARK)
    for s in (-1, 1):
        f("s", s * 1.73, d - 0.3, 0.32, 0.54, 0.76, 0.64, STONE_DARK, 0.03)
        f("s", s * 1.90, d + 0.03, 2.62, 0.20, 0.12, 4.0, STONE, 0.0)
        solid((0.55, 0.62, 4.7), (s * 1.725, -d + 0.3, 2.35))
    solid((4.0, d, 0.4), (0, -d / 2, 4.55))
    f("s", 0, (d - 0.6) / 2, 4.52, 4.0, d - 0.62, 0.16, "MAT_KcPlanks", 0.0)
    for i in range(5):
        f("s", -1.6 + i * 0.8, (d - 0.55) / 2, 4.32, 0.16, d - 0.6, 0.24, TIMBER, 0.015)
    f("s", 0, 0.10, 4.12, 4.0, 0.18, 0.18, TIMBER, 0.0)
    f("s", 0, d / 2 - 0.02, 4.68, 4.0, d - 0.06, 0.14, "MAT_KcTileCream", 0.0)
    moulding("s", -2.0, 2.0, d, 4.42, CORNICE)
    # Balustrada: sòcol, balustres tornejats i passamà.
    f("s", 0, d - 0.16, 4.84, 4.0, 0.30, 0.16, STONE, 0.0)
    f("s", 0, d - 0.16, 5.62, 4.0, 0.34, 0.13, STONE, 0.0)
    for s in (-1, 1):
        f("s", s * 1.86, d - 0.16, 5.24, 0.28, 0.27, 0.66, STONE, 0.0)
    for i in range(9):
        if i != 6:
            turn([(0.085, 0), (0.085, 0.05), (0.05, 0.09), (0.085, 0.24), (0.045, 0.44), (0.07, 0.5), (0.08, 0.64)], STONE, (-1.44 + i * 0.36, -d + 0.16, 4.92), segs=8)
    solid((4.0, 0.34, 0.95), (0, -d + 0.16, 5.2))
    pipe([(0, -d / 2, 4.22), (0, -d / 2, 3.62)], 0.012, IRON, 0.0, 6)
    turn([(0.0, 0.40), (0.05, 0.38), (0.17, 0.28), (0.13, 0.0), (0.11, 0.0), (0.0, 0.02)], "MAT_LampWarm", (0, -d / 2, 3.26), segs=6)
    turn([(0.0, 0.16), (0.21, 0.0), (0.18, 0.0), (0.0, 0.06)], IRON, (0, -d / 2, 3.55), segs=6)
    anchor("light", (0, -d / 2, 3.3))


@asset("KC_PuertaCiudad", "Porta monumental de la ciutat", "edifici", "casco", budget=14000)
def puerta_ciudad():
    """Tres passos d'arc: el central fa 3,8 m i hi cap un cotxe; els laterals, 1,3 m."""
    W, D = 6.4, 1.3
    holes = [arc_hole(0, 3.6, 3.8)] + [arc_hole(s * 4.1, 2.1, 1.3) for s in (-1, 1)]
    add(wall("s", -W, W, 0, 7.6, -D, D, STONE, holes, None, 0.04))
    arched("s", 0, 3.6, 3.8, -D, D, STONE)
    for s in (-1, 1):
        arched("s", s * 4.1, 2.1, 1.3, -D, D, STONE)
        solid((1.55, 2 * D, 7.6), (s * 2.675, 0, 3.8))
        solid((1.65, 2 * D, 7.6), (s * 5.575, 0, 3.8))
        solid((1.3, 2 * D, 4.7), (s * 4.1, 0, 5.2))
    solid((3.8, 2 * D, 2.0), (0, 0, 6.6))
    for face in "sn":
        archivolt(face, 0, 3.6, 3.8, D, 0.48, 0.16, n=18)
        for s in (-1, 1):
            archivolt(face, s * 4.1, 2.1, 1.3, D, 0.24, 0.10, STONE_DARK, n=10)
            f(face, s * 4.1, D + 0.02, 4.75, 1.5, 0.10, 1.7, STONE_DARK, 0.03)
            f(face, s * 4.1, D + 0.05, 4.75, 1.2, 0.10, 1.4, STONE, 0.03)
            for u in (2.78, 5.6):
                f(face, s * u, D + 0.14, 0.55, 0.86, 0.60, 1.10, STONE_DARK, 0.04)
                x, y, _ = place(face, s * u, D + 0.12, 0)
                turn([(0, 0), (0.36, 0), (0.36, 0.10), (0.30, 0.20), (0.29, 2.0), (0.26, 4.9), (0.31, 5.0), (0.27, 5.1), (0.38, 5.35), (0, 5.35)], STONE, (x, y, 1.1), segs=18)
                f(face, s * u, D + 0.12, 6.52, 0.92, 0.72, 0.16, STONE, 0.02)
        f(face, 0, D + 0.12, 6.78, 2 * W + 0.12, 0.50, 0.36, STONE, 0.02)
        moulding(face, -W - 0.1, W + 0.1, D + 0.30, 6.98, CORNICE)
        # Àtic.
        for s in (-1, 1):
            pilaster(face, s * 2.75, D - 0.2, 7.7, 10.0, 0.5, 0.12)
            volute(face, s * 3.75, D - 0.62, 8.15, 0.50, s, depth=0.22)
        moulding(face, -3.25, 3.25, D - 0.2, 9.95, CORNICE)
        pediment(face, 0, D - 0.32, 10.36, 6.6, 1.15)
    f("s", 0, 0, 7.5, 2 * W + 0.8, 2 * D + 1.2, 0.36, STONE, 0.04)
    f("s", 0, 0, 8.9, 6.4, 2 * D - 0.4, 2.7, STONE, 0.04)
    add(flat("s", [(-3.15, 10.2), (3.15, 10.2), (0, 11.42)], 0.32 - D, D - 0.32, STONE_DARK))
    solid((6.4, 2.2, 3.4), (0, 0, 9.3))
    for s in (-1, 1):
        add(flat("s", [(s * a, b) for a, b in [(3.18, 7.66), (4.75, 7.66)] + [(4.7 - 1.5 * t / 6, 7.75 + 1.9 * (t / 6) ** 2.2) for t in range(1, 7)]], -0.6, 0.6, STONE))
        for y in (-0.8, 0.8):
            f("s", s * 5.75, y, 8.0, 0.7, 0.7, 0.7, STONE, 0.04)
            turn([(0, 0), (0.24, 0), (0.24, 0.08), (0.12, 0.16), (0.26, 0.42), (0.20, 0.62), (0.05, 1.5), (0, 1.52)], STONE, (s * 5.75, y, 8.35), segs=12)
    shield("s", 0, D - 0.2, 8.75, 1.15)
    f("n", 0, D - 0.17, 8.8, 3.4, 0.10, 1.2, STONE_DARK, 0.03)
    # Pivots i una fulla de fusta que encara hi és, plegada contra el pas.
    for z in (0.7, 3.2):
        f("w", 0.65, -1.84, z, 0.18, 0.16, 0.14, IRON, 0.01)
    with group((1.84, 0.62, 0)):
        for i in range(6):
            add(L.box((0.09, 0.27, 3.45 - 0.05 * (i % 3)), (-0.05, -0.28 * i, 1.78), mat_name=TIMBER, bevel=0.012, segs=1))
        for z in (0.7, 1.9, 3.1):
            add(L.box((0.03, 1.66, 0.10), (-0.105, -0.70, z), mat_name=IRON, bevel=0.0))
    anchor("npc", (0, -2.6, 0))


@asset("KC_FuenteTaza", "Font barroca de tassa gallonada", "modul", "casco", budget=9000)
def fuente_taza():
    """Pica vuitavada de 6 m; seca, amb fullaraca i fang."""
    for r, z in ((3.7, 0.16), (3.35, 0.32)):
        add(prism_xy(octagon(r), z - 0.17, z, STONE_DARK, 0.025))
        solid((2 * r, 2 * r * 0.72, z), (0, 0, z / 2))
        solid((2 * r * 0.72, 2 * r, z), (0, 0, z / 2))
    sweep(octagon(2.7), 0.30, [(-0.16, 0.0), (0.22, 0.0), (0.22, 0.14), (0.10, 0.22), (0.02, 0.36), (0.06, 0.52), (0.20, 0.60), (0.24, 0.68), (0.20, 0.76), (-0.20, 0.76), (-0.20, 0.68), (-0.16, 0.62)])
    for i in range(8):
        a = tau * i / 8
        with group((2.72 * cos(a), 2.72 * sin(a), 0), (0, 0, a + pi / 2)):
            f("s", 0, 0.08, 0.66, 1.35, 0.06, 0.24, STONE_DARK, 0.02)
        solid((2.3, 0.42, 0.78), (2.7 * cos(a), 2.7 * sin(a), 0.68), a * 180 / pi + 90)
    add(prism_xy(octagon(2.62), 0.28, 0.44, "MAT_Dust"))
    # Peu central amb quatre carteles i mascarons.
    add(prism_xy(octagon(0.78), 0.40, 0.86, STONE, 0.03))
    turn([(0.62, 0), (0.62, 0.10), (0.48, 0.20), (0.40, 0.55), (0.52, 0.95), (0.44, 1.12), (0.30, 1.22), (0.36, 1.32), (0.55, 1.42), (0.55, 1.5)], STONE, (0, 0, 0.84), segs=20)
    for i in range(4):
        a = tau * i / 4 + pi / 4
        with group((0, 0, 0), (0, 0, a)):
            add(tube([(0.62, 0, 0.90), (0.82, 0, 1.05), (0.74, 0, 1.32), (0.55, 0, 1.55), (0.62, 0, 1.85), (0.50, 0, 2.05)], 0.13, STONE, 3, 8, 0.07))
        with group((0, 0, 0), (0, 0, a + pi / 4)):
            add(L.sphere(0.17, (0.50, 0, 1.62), mat_name=STONE, scale=(0.7, 0.9, 1.15), segments=12, rings=8))
            add(tube([(0.60, 0.10, 1.70), (0.63, 0, 1.68), (0.60, -0.10, 1.70)], 0.030, STONE, 2, 6))
            pipe([(0.55, 0, 1.56), (0.78, 0, 1.54), (0.84, 0, 1.49)], 0.022, "MAT_KcCastIron", 0.05, 8)
    # Tassa gallonada.
    rows = []
    for r, z, k in ((0.34, 2.30, 0.0), (0.62, 2.34, 0.05), (1.02, 2.48, 0.09), (1.30, 2.70, 0.07), (1.42, 2.84, 0.0), (1.50, 2.88, 0.0), (1.50, 2.95, 0.0), (1.36, 2.95, 0.0), (1.26, 2.84, 0.0), (0.9, 2.66, 0.0), (0.3, 2.60, 0.0)):
        rows.append([((r + k * (abs(sin(8 * t)) - 0.5)) * cos(t), (r + k * (abs(sin(8 * t)) - 0.5)) * sin(t), z) for t in (tau * i / 64 for i in range(64))])
    o = add(loft(rows, "Tassa", STONE))
    L._shade(o, 40.0)
    # Remat: balustre i pinya d'escates.
    turn([(0.30, 0), (0.30, 0.08), (0.16, 0.18), (0.14, 0.42), (0.24, 0.62), (0.13, 0.80), (0.26, 0.90), (0.26, 0.96)], STONE, (0, 0, 2.58), segs=16)
    turn([(0, 0), (0.17, 0.02), (0.24, 0.16), (0.21, 0.36), (0.10, 0.54), (0, 0.6)], STONE, (0, 0, 3.52), segs=12)
    for k in range(5):
        r, z = (0.20, 0.25, 0.235, 0.18, 0.10)[k], 3.60 + 0.105 * k
        n = (10, 11, 10, 8, 5)[k]
        for i in range(n):
            a = tau * (i + 0.5 * (k % 2)) / n
            add(bar3((r * 0.8 * cos(a), r * 0.8 * sin(a), z - 0.05), (r * 1.12 * cos(a), r * 1.12 * sin(a), z + 0.07), 0.10, 0.05, STONE, 0.0))
    solid((1.5, 1.5, 2.0), (0, 0, 1.4))
    solid((2.6, 2.6, 0.6), (0, 0, 2.6))
    rng = Random(4)
    for i in range(26):
        a, d = rng.random() * tau, rng.uniform(1.0, 2.3)
        with group((d * cos(a), d * sin(a), 0.445 + 0.004 * (i % 4)), (rng.uniform(-0.2, 0.2), 0, a * 3)):
            add(L.box((0.16, 0.09, 0.012), (0, 0, 0), mat_name="MAT_KcDryLeaf", bevel=0.0))


@asset("KC_CruzTermino", "Creu de terme sobre graons", "modul", "casco", budget=4000)
def cruz_termino():
    for i, (r, z) in enumerate(((1.7, 0.22), (1.32, 0.44), (0.94, 0.66))):
        add(prism_xy(octagon(r), z - 0.24, z, STONE_DARK if i < 2 else STONE, 0.03))
        solid((2 * r, 1.5 * r, z), (0, 0, z / 2))
        solid((1.5 * r, 2 * r, z), (0, 0, z / 2))
    f("s", 0, 0, 1.02, 0.78, 0.78, 0.76, STONE, 0.04)
    f("s", 0, 0, 1.45, 0.94, 0.94, 0.13, STONE, 0.03)
    for face in "senw":
        f(face, 0, 0.40, 1.04, 0.5, 0.05, 0.46, STONE_DARK, 0.02)
    rows = [octagon(r) for r in (0.27, 0.27, 0.20, 0.185, 0.15, 0.19, 0.15, 0.17, 0.27, 0.27)]
    zs = (1.50, 1.62, 1.72, 2.4, 4.1, 4.16, 4.22, 4.30, 4.52, 4.62)
    L._shade(add(loft([[(x, y, z) for x, y in row] for row, z in zip(rows, zs)], "Fust", STONE)), 30.0)
    solid((0.8, 0.8, 4.0), (0, 0, 2.6))
    # Creu florejada: braços aixamfranats i caps trilobulats; el braç dret és escapçat.
    f("s", 0, 0, 5.32, 0.17, 0.15, 1.42, STONE, 0.035)
    f("s", -0.12, 0, 5.50, 0.92, 0.14, 0.17, STONE, 0.035)
    for x, z, turn_ in ((-0.62, 5.50, pi), (0.0, 6.08, pi / 2)):
        rows = []
        for y, k in ((-0.075, 0.80), (-0.045, 1.0), (0.045, 1.0), (0.075, 0.80)):
            rows.append([(x + k * (0.085 + 0.085 * abs(cos(2 * t)) ** 0.7) * cos(t + turn_), y, z + k * (0.085 + 0.085 * abs(cos(2 * t)) ** 0.7) * sin(t + turn_)) for t in (tau * i / 32 for i in range(32))])
        L._shade(add(loft(rows, "Trevol", STONE)), 40.0)
    add(chunk(Random(3), (0.16, 0.15, 0.20), STONE, (0.36, 0, 5.50), rough=0.03))
    ring(0.27, 0.035, (0, 0, 5.50), STONE, (pi / 2, 0, 0))
    add(chunk(Random(8), (0.34, 0.2, 0.18), STONE, (0.7, -1.0, 0.52), rough=0.03))


@asset("KC_PozoHierro", "Pou de pedra amb arc de forja", "carrer", "casco", prop=True, budget=4800)
def pozo_hierro():
    add(prism_xy(octagon(1.45), -0.05, 0.12, STONE_DARK, 0.02))
    rng, n = Random(6), 11
    for k in range(3):
        for i in range(n):
            a0, a1 = (tau * (i + 0.5 * (k % 2) + d) / n for d in (0.012, 0.988))
            r1 = 0.86 + rng.uniform(-0.018, 0.018)
            z0, z1 = 0.11 + 0.25 * k, 0.11 + 0.25 * (k + 1) - 0.012
            pts = [(r1 * cos(a), r1 * sin(a)) for a in (a0, (a0 + a1) / 2, a1)] + [(0.60 * cos(a), 0.60 * sin(a)) for a in (a1, a0)]
            add(prism_xy(pts, z0, z1, STONE, 0.018))
    sweep([(0.75 * cos(tau * i / 26), 0.75 * sin(tau * i / 26)) for i in range(26)], 0.855, [(-0.19, 0.0), (0.17, 0.0), (0.20, 0.04), (0.20, 0.11), (0.16, 0.15), (-0.15, 0.15), (-0.20, 0.11)])
    cyl(0.60, 0.05, (0, 0, 0.28), DARK, segs=20)
    solid((1.75, 1.3, 1.0), (0, 0, 0.5))
    solid((1.3, 1.75, 1.0), (0, 0, 0.5))
    # Arc de forja amb volutes, politja, corda i galleda.
    arc = [(-0.76, 0, 0.95), (-0.78, 0, 1.9), (-0.60, 0, 2.45), (0, 0, 2.72), (0.60, 0, 2.45), (0.78, 0, 1.9), (0.76, 0, 0.95)]
    add(tube(arc, 0.028, IRON, 5, 8))
    for s in (-1, 1):
        f("s", s * 0.76, 0, 1.02, 0.13, 0.13, 0.05, IRON, 0.005)
        for r, z, q in ((0.15, 2.20, 1), (0.11, 1.80, 1)):
            pts = [(s * (0.765 - r) + q * s * r * (1 - 0.7 * t / 14) * cos(tau * 1.4 * t / 14), 0, z + r * (1 - 0.7 * t / 14) * sin(tau * 1.4 * t / 14)) for t in range(15)]
            add(tube(pts, 0.013, IRON, 1, 6))
        pipe([(s * 0.10, 0, 2.70), (s * 0.14, 0, 2.92), (0, 0, 3.08)], 0.014, IRON, 0.05, 6)
    f("s", 0, 0, 3.22, 0.025, 0.02, 0.36, IRON, 0.0)
    f("s", 0, 0, 3.27, 0.20, 0.018, 0.025, IRON, 0.0)
    f("s", 0, 0, 2.60, 0.03, 0.05, 0.22, IRON, 0.0)
    turn([(0.03, -0.03), (0.13, -0.03), (0.105, 0), (0.13, 0.03), (0.03, 0.03)], RUST, (0, 0, 2.42), (pi / 2, 0, 0), 16)
    pipe([(-0.11, 0, 2.42), (-0.11, 0, 1.36)], 0.011, "MAT_KcSandbag", 0.0, 6)
    pipe([(0.11, 0, 2.42), (0.16, -0.1, 1.5), (0.42, -0.62, 1.05), (0.60, -0.98, 0.7), (0.56, -0.96, 0.4)], 0.011, "MAT_KcSandbag", 0.1, 6)
    turn([(0, 0), (0.12, 0), (0.165, 0.27), (0.172, 0.28), (0.158, 0.27), (0.112, 0.02), (0, 0.02)], ZINC, (-0.11, 0, 0.98), segs=16)
    pipe([(-0.27, 0, 1.24), (-0.24, 0, 1.36), (-0.11, 0, 1.41), (0.02, 0, 1.36), (0.05, 0, 1.24)], 0.008, IRON, 0.05, 6)


@asset("KC_EstatuaSanto", "Estàtua d'un sant sobre pedestal", "modul", "casco", budget=7000)
def estatua_santo():
    for r, z in ((1.25, 0.18), (1.0, 0.36)):
        f("s", 0, 0, z - 0.10, 2 * r, 2 * r, 0.20, STONE_DARK, 0.03)
    f("s", 0, 0, 0.50, 1.5, 1.5, 0.30, STONE, 0.04)
    f("s", 0, 0, 1.45, 1.12, 1.12, 1.64, STONE, 0.03)
    sq = [(-0.56, -0.56), (0.56, -0.56), (0.56, 0.56), (-0.56, 0.56)]
    sweep(sq, 0.64, [(-0.05, 0.0), (0.17, 0.0), (0.15, 0.06), (0.06, 0.14), (0.02, 0.24), (-0.05, 0.24)])
    sweep(sq, 2.12, [(-0.05, 0.0), (0.02, 0.0), (0.05, 0.06), (0.14, 0.12), (0.18, 0.22), (0.18, 0.28), (-0.05, 0.28)])
    f("s", 0, 0, 2.40, 1.42, 1.42, 0.10, STONE, 0.02)
    f("s", 0, 0, 2.52, 0.92, 0.84, 0.18, STONE, 0.05)
    for face in "senw":
        f(face, 0, 0.565, 1.50, 0.78, 0.05, 0.88, STONE_DARK, 0.02)
    shield("s", 0, 0.58, 1.52, 0.42)
    solid((2.5, 2.5, 0.36), (0, 0, 0.18))
    solid((1.4, 1.4, 2.3), (0, 0, 1.4))
    solid((0.8, 0.8, 2.1), (0, 0, 3.6))
    robed((0, 0, 2.58), 0, 1.12, STONE, 4200)
    add(chunk(Random(2), (0.14, 0.11, 0.2), STONE, (0.8, -0.85, 0.42), rough=0.02))
