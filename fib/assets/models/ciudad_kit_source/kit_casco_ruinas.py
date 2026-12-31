"""Casco Viejo en ruïnes: façana apuntalada, cantonada caiguda, nau, campanar i claustre."""
from casco_parts import *  # noqa: F401,F403
from casco_parts import CORNICE, STRING

RUBBLE = ("MAT_RuinBrick", "MAT_RuinPlaster", "MAT_RoofTile")
STONES = (STONE, "MAT_KcRubblework", STONE_DARK)
INNER = "MAT_RuinPlaster"


def beam(a, b, w=0.2, d=0.22, mat=TIMBER):
    add(bar3(a, b, w, d, mat, 0.02))


def broken_floor(points, z, seed, mat="MAT_KcPlanksGrey", t=0.22, bite=0.35):
    """Forjat amb la vora esmicolada: `points` és el contorn; els trams marcats amb True es trenquen."""
    rng, out = Random(seed), []
    n = len(points)
    for i, (x, y, torn) in enumerate(points):
        qx, qy, _ = points[(i + 1) % n]
        out.append((x, y))
        if torn:
            length = ((qx - x) ** 2 + (qy - y) ** 2) ** 0.5
            count = max(2, round(length / 0.38))
            nx, ny = (qy - y) / length, -(qx - x) / length
            for k in range(1, count):
                g = rng.uniform(-bite, bite)
                out.append((x + (qx - x) * k / count + nx * g, y + (qy - y) * k / count + ny * g))
    for k, m, th in ((0.0, mat, 0.06), (0.062, "MAT_RuinBrick", t - 0.06)):
        bm = bmesh.new()
        lo = [bm.verts.new((x, y, z - k - th)) for x, y in out]
        hi = [bm.verts.new((x, y, z - k)) for x, y in out]
        c = len(out)
        for i in range(c):
            bm.faces.new((lo[i], lo[(i + 1) % c], hi[(i + 1) % c], hi[i]))
        caps = [bm.faces.new(hi), bm.faces.new(lo[::-1])]
        bmesh.ops.triangulate(bm, faces=caps)
        add(new_object(bm, "Forjat", m))


@asset("KC_RuinaFachada", "Façana dempeus apuntalada per darrere", "ruina", "casco", budget=13000)
def ruina_fachada():
    """El pla de façana és a y = -2,6; darrere queda el solar amb els puntals."""
    o, x0, x1 = 2.6, -5.2, 5.2
    holes = [(-3.2, 1.4, 1.5, 2.4), (0.0, 1.4, 1.5, 2.8), (3.2, 1.5, 1.5, 2.0)] + [(u, z, 1.15, 2.3) for z in (5.0, 8.4) for u in (-3.2, 0.0, 3.2)]
    broken_wall("s", [(x0, -1.6, 0, 10.4, 11.0, 0.5), (-1.6, 1.6, 0, 11.0, 10.3, 0.7), (1.6, x1, 0, 10.3, 9.8, 0.4)], o - 0.5, o, WALL, holes, 3)
    for face in "ew":
        broken_wall(face, [(-2.12, -0.9, 0, 9.4, 5.2, 0.6), (-0.9, 1.4, 0, 4.4, 1.5, 0.6), (1.4, 2.9, 0, 1.3, 0.3, 0.3)], 4.75, 5.2, WALL, (), 9 if face == "e" else 14)
    for i, (u, z, w, h) in enumerate(holes):
        for s in (-1, 1):
            f("s", u + s * (w / 2 + 0.094), o, z, 0.17, 0.10, h + 0.01, STONE, 0.012)
        if i != 7:
            f("s", u, o + 0.012, z + h / 2 + 0.114, w + 0.46, 0.15, 0.22, STONE, 0.015)
        if i > 2:
            f("s", u, o + 0.02, z - h / 2 + 0.03, w + 0.3, 0.30, 0.08, STONE, 0.012)
            beam(place("s", u - w / 2 - 0.2, o - 0.53, z + h / 2 + 0.1), place("s", u + w / 2 + 0.2, o - 0.53, z + h / 2 + 0.1), 0.12, 0.18)
        if i in (3, 5, 8):
            for s in (-1, 1):
                f("s", u + s * (w / 2 - 0.04), o - 0.24, z, 0.07, 0.08, h - 0.02, JOINERY, 0.0)
            f("s", u, o - 0.24, z + h * 0.18, w - 0.10, 0.06, 0.06, JOINERY, 0.0)
    balco("s", -3.2, o, 3.862, 1.9, 0.55, solid_=False)
    balco("s", 3.2, o, 7.262, 1.9, 0.55, solid_=False)
    for u in (-0.5, 0.5):
        f("s", u, o + 0.12, 3.6, 0.10, 0.5, 0.12, IRON, 0.0)
    moulding("s", x0, 1.1, o, 3.3, STRING)
    moulding("s", x0, -2.4, o, 10.05, CORNICE)
    quoins("s", x0, o, 0.4, 9.9, 1)
    quoins("s", x1, o, 0.4, 9.4, -1)
    # Restes dels forjats: caps de biga encastats i enrajolat enganxat a la paret.
    for z in (3.45, 6.95):
        for i in range(9):
            x = -4.4 + i * 1.1
            beam((x, -2.14, z), (x, -1.75 + 0.5 * ((i * 7) % 5) / 5, z - 0.03 * (i % 3)), 0.14, 0.18)
    f("s", -2.0, 2.075, 5.2, 0.9, 0.06, 1.1, "MAT_KcTileCream", 0.008)
    f("s", 1.6, 2.075, 1.0, 0.7, 0.06, 0.8, "MAT_KcTileCream", 0.008)
    # Puntals d'acer amb daus de formigó.
    for x in (-1.62, 1.62, 4.55):
        for z, y in ((6.6, 2.3), (3.2, 1.0)):
            beam((x, -2.02, z), (x, y, 0.45), 0.16, 0.18, RUST)
        beam((x, -2.02, 0.2), (x, -2.02, 7.3), 0.18, 0.14, RUST)
        beam((x, -1.95, 0.55), (x, 2.4, 0.55), 0.12, 0.12, RUST)
        f("n", x, 1.7, 0.27, 0.9, 1.9, 0.62, CONCRETE, 0.04)
        solid((0.9, 1.9, 0.62), (x, 1.7, 0.3))
    beam((-1.9, -1.94, 6.4), (4.8, -1.94, 6.4), 0.14, 0.14, RUST)
    debris(-3.4, 0.7, 1.7, 0.75, 31, 22, RUBBLE)
    debris(3.2, 0.2, 1.1, 0.4, 32, 12, RUBBLE)
    beam((-4.4, 0.2, 0.35), (-2.0, 1.9, 1.05))
    anchor("npc", (0, 0.4, 0))


@asset("KC_RuinaEsquina", "Casa amb la cantonada caiguda i els pisos a la vista", "ruina", "casco", budget=15500)
def ruina_esquina():
    """Ha caigut la cantonada davantera dreta (+X, -Y); s'hi pot entrar per allà."""
    a, b = 4.8, 4.8
    south = [(-3.2, 1.4, 1.2, 2.5), (-0.9, 1.75, 1.0, 1.5), (-3.2, 5.1, 1.1, 2.1), (-0.9, 5.1, 1.1, 2.1), (-3.2, 8.4, 1.1, 1.9)]
    east = [(3.0, 1.75, 1.0, 1.5), (0.9, 1.75, 1.0, 1.5), (3.0, 5.1, 1.1, 2.1), (3.0, 8.4, 1.1, 1.9)]
    broken_wall("s", [(-a, -1.9, 0, 10.6, 9.9, 0.4), (-1.9, 0.1, 0, 8.4, 6.6, 0.6), (0.1, 1.6, 0, 4.2, 1.9, 0.5), (1.6, 3.2, 0, 1.2, 0.35, 0.3)], b - 0.45, b, WALL, south, 21)
    broken_wall("e", [(-2.4, -0.9, 0, 0.4, 1.4, 0.3), (-0.9, 0.0, 0, 2.0, 3.4, 0.5), (0.0, 1.9, 0, 4.4, 7.4, 0.6), (1.9, a - 0.02, 0, 9.8, 10.7, 0.4)], a - 0.45, a, WALL, east, 27)
    add(wall("w", -b + 0.02, b - 0.02, 0, 10.7, a - 0.45, a, WALL, [(1.5, 5.0, 0.9, 1.2)], None, 0.03))
    add(wall("n", -a, a, 0, 10.7, b - 0.45, b, WALL, [(-2.2, 5.0, 0.9, 1.2), (1.8, 5.0, 0.9, 1.2), (1.8, 8.4, 0.9, 1.2)], None, 0.03))
    _box = ((0.45, 9.6, 10.7), (-4.575, 0, 5.35)), ((9.6, 0.45, 10.7), (0, 4.575, 5.35))
    for size, loc in _box:
        solid(size, loc)
    # Enguixat de dins, d'un color per planta.
    for z0, z1, mat in ((0.0, 3.3, "MAT_KcWhitewash"), (3.62, 6.8, "MAT_KcStuccoBlue"), (7.12, 10.3, "MAT_KcStuccoRose")):
        h, z = z1 - z0, (z0 + z1) / 2
        hn = [q for q in ((-2.2, 5.0, 0.92, 1.22), (1.8, 5.0, 0.92, 1.22), (1.8, 8.4, 0.92, 1.22)) if z0 < q[1] < z1]
        hw = [q for q in ((1.5, 5.0, 0.92, 1.22),) if z0 < q[1] < z1]
        add(wall("n", -4.34, 4.34, z0, z1, 4.32, 4.37, mat, hn, None, 0.0))
        add(wall("w", -4.32, 4.31, z0, z1, 4.32, 4.37, mat, hw, None, 0.0))
    for face, hole, o in (("n", (-2.2, 5.0, 0.9, 1.2), b), ("n", (1.8, 5.0, 0.9, 1.2), b), ("n", (1.8, 8.4, 0.9, 1.2), b), ("w", (1.5, 5.0, 0.9, 1.2), a)):
        opening(face, hole, o, "", 0.3)
    # Forjats amb la vora arrencada i les bigues a l'aire.
    for z, cut_, seed in ((3.6, 1.7, 5), (7.1, 0.4, 8)):
        broken_floor([(-4.33, -4.33, False), (cut_ - 1.6, -4.33, True), (cut_ + 0.2, -0.6 + (z > 5) * 1.0, True), (4.33, 0.6 + (z > 5) * 1.4, False), (4.33, 4.31, False), (-4.33, 4.31, False)], z, seed, "MAT_KcPlanksGrey" if z > 5 else "MAT_KcTileCream")
        for i in range(9):
            x = -3.9 + i * 0.97
            end = (-4.3 if x < cut_ - 1.6 else -0.9 + 0.55 * max(0, x - cut_)) + (z > 5 and x > cut_ - 1.6) * 1.1
            beam((x, 4.4, z - 0.31), (x, end - 0.35 * ((i * 5) % 4) / 4, z - 0.31 - 0.10 * (i % 4 == 3)), 0.14, 0.18)
        solid((4.33 + cut_ - 1.6, 8.6, 0.25), ((-4.33 + cut_ - 1.6) / 2, 0, z - 0.12))
        solid((4.33 - cut_ + 1.6, 3.3, 0.25), ((4.33 + cut_ - 1.6) / 2, 2.7, z - 0.12))
    # Envà interior amb forat de porta, a la planta baixa i la primera.
    for z0, h in ((0.0, 3.25), (3.6, 3.2)):
        broken_wall("w", [(-0.9 - 3.4, -1.5, z0, z0 + h - 0.02, z0 + h - 0.02, 0.0)], 1.10, 1.24, INNER, (), 41)
        broken_wall("w", [(-0.5, 1.6, z0, z0 + h - 0.05, z0 + 1.6, 0.2)], 1.10, 1.24, INNER, (), 43)
    # Teulada que queda al racó del darrere.
    tiles(P, (0.6, 5.25, 10.75), (-5.25, 5.25, 10.75), (-0.8, 1.2, 12.3), (-5.25, 0.6, 12.3), 3, 0.12)
    beam((-4.7, 0.8, 12.1), (0.4, 1.1, 12.05), 0.2, 0.22)
    beam((-2.0, 0.9, 7.1), (-2.0, 0.95, 12.05), 0.16, 0.16)
    broken_wall("w", [(-4.0, -0.9, 10.68, 10.8, 12.05, 0.0), (-0.9, 1.5, 10.68, 12.05, 11.2, 0.25)], a - 0.45, a - 0.005, WALL, (), 47, collide=False)
    for i, hole in enumerate(south):
        if i:
            opening("s", hole, b, "", 0.5 * (i == 2), surround=STONE)
    doorway("s", -3.2, b, 1.2, 2.5, z0=0.15)
    solid((1.2, 0.45, 2.7), (-3.2, -4.575, 1.35))
    for i, hole in enumerate(east):
        opening("e", hole, a, "reixa" if i < 2 else "", 0.4 * (i == 2))
    balco("s", -3.2, b, 4.02, 1.8, 0.5)
    quoins("s", -a, b, 0.2, 10.3, 1)
    moulding("s", -a, -0.4, b, 3.35, STRING)
    # Mobles que van quedar penjats: capçal de llit i lavabo.
    f("n", 0.4, 4.28, 7.64, 1.5, 0.10, 1.12, TIMBER, 0.03)
    f("n", 0.4, 3.3, 7.27, 1.5, 1.9, 0.38, "MAT_KcClothWhite", 0.08)
    f("n", 3.2, 4.13, 4.4, 0.6, 0.42, 0.18, "MAT_KcTileCream", 0.05)
    debris(2.6, -2.7, 2.6, 1.15, 53, 32, RUBBLE, collide=False)
    solid((2.4, 2.2, 0.55), (2.7, -2.7, 0.27))
    debris(4.4, -4.5, 1.3, 0.4, 52, 14, RUBBLE, collide=False)
    beam((0.9, -1.0, 3.2), (2.9, -3.0, 0.7))
    beam((3.9, -0.5, 1.4), (2.0, -4.6, 0.75), 0.16, 0.2)


@asset("KC_RuinaNave", "Nau d'església sense coberta", "ruina", "casco", budget=15500)
def ruina_nave():
    """Transitable: s'entra per la porta de davant (y = -9) i per l'esvoranc de l'est."""
    x, y = 5.4, 9.0
    windows = [(u, 4.9, 1.2, 2.8) for u in (-6.6, -2.2, 2.2, 6.6)]
    broken_wall("w", [(-y + 0.02, -4.4, 0, 8.2, 7.6, 0.6), (-4.4, 0.0, 0, 7.4, 6.9, 0.6), (0.0, 4.4, 0, 7.3, 7.9, 0.5), (4.4, y - 0.02, 0, 7.8, 8.6, 0.4)], x - 0.7, x, WALL, windows, 61)
    broken_wall("e", [(-y + 0.02, -4.4, 0, 8.0, 6.8, 0.6), (-4.4, -2.9, 0, 5.6, 1.4, 0.6), (-2.9, 0.2, 0, 0.5, 0.35, 0.3), (0.2, 1.3, 0, 1.6, 4.6, 0.6), (1.3, 4.4, 0, 6.8, 7.6, 0.6), (4.4, y - 0.02, 0, 7.8, 8.6, 0.4)], x - 0.7, x, WALL, [windows[0], windows[2], windows[3]], 71)
    for face, us in (("w", (-6.6, -2.2, 2.2, 6.6)), ("e", (-6.6, 2.2, 6.6))):
        for u in us:
            arched(face, u, 5.7, 1.2, x - 0.7, x)
            archivolt(face, u, 5.7, 1.2, x, 0.18, 0.07, n=8, key=False, imposts=False)
            f(face, u, x - 0.3, 3.47, 1.4, 0.9, 0.12, STONE, 0.02)
    # Testers: el de davant conserva la portada i mig ull de bou; el de darrere, l'arc de l'absis tapiat.
    broken_wall("s", [(-x, -1.8, 0, 8.4, 10.2, 0.5), (-1.8, 1.8, 0, 6.6, 6.2, 0.7), (1.8, x, 0, 8.6, 7.4, 0.6)], y - 0.8, y, WALL, [arc_hole(0, 2.7, 2.4)], 81)
    arched("s", 0, 2.7, 2.4, y - 0.8, y)
    archivolt("s", 0, 2.7, 2.4, y, 0.34, 0.14)
    for s in (-1, 1):
        pilaster("s", s * 1.95, y, 0, 4.7, 0.45, 0.16)
    f("s", 0, y + 0.12, 4.82, 4.9, 0.42, 0.26, STONE, 0.03)
    add(wall("n", -x, x, 0, 8.4, y - 0.8, y, WALL, [(0, 5.6, 1.6, 1.6)], lambda u: 2.6 * (1 - abs(u) / x), 0.03, (-2.7, 0.0, 2.7)))
    solid((2 * x, 0.8, 9.5), (0, y - 0.4, 4.75))
    rib("n", 0, 3.6, 5.0, y - 1.05, y - 0.78, 0.5)
    for s in (-1, 1):
        f("n", s * 2.75, y - 0.9, 1.8, 0.5, 0.3, 3.6, STONE, 0.03)
    f("n", 0, y - 1.6, 0.16, 6.4, 1.8, 0.32, STONE, 0.03)
    solid((6.4, 1.8, 0.32), (0, y - 1.6, 0.16))
    f("n", 0, y - 1.5, 0.86, 2.4, 0.9, 1.08, STONE, 0.04)
    solid((2.4, 0.9, 1.1), (0, y - 1.5, 0.87))
    # Arcs torals: dos de sencers i dos de trencats, sobre pilars adossats.
    w = 7.9
    for yy, parts in ((-4.4, ((0, 180),)), (0.0, ((0, 47), (142, 180))), (4.4, ((0, 180),))):
        for lo, hi in parts:
            rib("n", 0, 4.6, w, yy - 0.32, yy + 0.32, 0.5, a0=lo, a1=hi, rise=3.0, n=22)
        for s in (-1, 1):
            f("n", s * (w / 2 + 0.38), yy, 2.2, 0.78, 0.72, 4.4, STONE, 0.03)
            f("n", s * (w / 2 + 0.33), yy, 4.5, 1.0, 0.86, 0.22, STONE, 0.03)
            f("n", s * (w / 2 + 0.36), yy, 0.25, 0.94, 0.88, 0.5, STONE_DARK, 0.03)
            solid((0.8, 0.8, 4.6), (s * (w / 2 + 0.38), yy, 2.3))
    for s in (-1, 1):
        for u in (-4.4, 0.0, 4.4) if s < 0 else (4.4,):
            f("w" if s < 0 else "e", u, x + 0.38, 2.6, 0.9, 0.85, 5.2, WALL, 0.04)
            add(loft([[place("w" if s < 0 else "e", u + d, a, z) for a, z in ((x - 0.02, 5.18), (x + 0.86, 5.18), (x - 0.02, 5.9))] for d in (-0.5, 0.5)], "Vessant", STONE))
            solid((0.85, 0.9, 5.2), (s * (x + 0.38), u, 2.6))
    debris(1.2, 0.3, 2.0, 0.6, 91, 26, STONES, collide=False)
    debris(4.9, -1.3, 1.9, 0.7, 92, 24, RUBBLE, collide=False)
    debris(-3.2, 6.0, 1.1, 0.4, 93, 12, STONES, collide=False)
    # Bancs que hi van quedar, un de bolcat.
    for bx, by, tilt in ((-2.3, -6.6, 0), (2.3, -6.6, 0), (-2.3, -2.6, 0), (2.4, -3.0, 0.5)):
        with group((bx, by, 0.0), (0, 0, tilt)):
            f("s", 0, 0, 0.45, 2.6, 0.40, 0.05, TIMBER, 0.01)
            f("s", 0, 0.22, 0.78, 2.6, 0.04, 0.55, TIMBER, 0.01)
            for s in (-1, 1):
                f("s", s * 1.27, 0.06, 0.5, 0.06, 0.56, 1.0, TIMBER, 0.02)
        solid((2.6, 0.6, 0.9), (bx, by, 0.45), degrees_(tilt))


def degrees_(a):
    return a * 180.0 / pi


@asset("KC_RuinaCampanario", "Campanar esberlat amb la campana caiguda", "ruina", "casco", budget=14500)
def ruina_campanario():
    """Queden senceres les cares nord i oest; l'esvoranc mira al sud-est."""
    a = 2.7
    broken_wall("s", [(-a, -1.2, 0, 15.2, 13.4, 0.6), (-1.2, 0.4, 0, 11.6, 7.4, 0.9), (0.4, 1.7, 0, 5.6, 3.4, 0.7), (1.7, a, 0, 2.6, 2.2, 0.4)], a - 0.7, a, STONE, [arc_hole(-0.35, 1.9, 1.1)], 101)
    arched("s", -0.35, 1.9, 1.1, a - 0.7, a, STONE)
    archivolt("s", -0.35, 1.9, 1.1, a, 0.22, 0.08, STONE_DARK, n=8)
    broken_wall("e", [(-a + 0.03, -1.0, 0, 2.2, 3.6, 0.5), (-1.0, 0.7, 0, 5.2, 9.4, 0.9), (0.7, a - 0.03, 0, 12.4, 15.0, 0.7)], a - 0.7, a, STONE, (), 111)
    bell = arc_hole(0.0, 13.0, 1.7, z0=11.2)
    for face, seed in (("n", 121), ("w", 131)):
        broken_wall(face, [(-a + (face == "w") * 0.03, a - (face == "w") * 0.03, 0, 15.3, 15.3, 0.5)], a - 0.7, a, STONE, [bell, (0.2, 6.2, 0.4, 1.3)], seed)
        arched(face, 0, 13.0, 1.7, a - 0.7, a, STONE)
        archivolt(face, 0, 13.0, 1.7, a, 0.24, 0.10, STONE_DARK)
        f(face, 0, a - 0.3, 11.24, 2.1, 0.95, 0.14, STONE_DARK, 0.02)
        moulding(face, -a - 0.02, a + 0.02, a, 10.4, CORNICE, STONE_DARK)
        moulding(face, -a - 0.02, a + 0.02, a, 5.0, STRING, STONE_DARK)
        moulding(face, -a - 0.02, a + 0.02, a, 14.8, STRING, STONE_DARK)
        f(face, 0, a - 0.02, 0.5, 2 * a + 0.3, 0.32, 1.0, STONE_DARK, 0.05)
    moulding("s", -a - 0.02, -1.0, a, 10.4, CORNICE, STONE_DARK)
    moulding("s", -a - 0.02, -0.3, a, 5.0, STRING, STONE_DARK)
    f("s", -1.95, a - 0.02, 0.5, 1.6, 0.32, 1.0, STONE_DARK, 0.05)
    for s, x, y in ((1, -a, a), (1, -a, -a), (1, a, a)):
        add(L.box((0.55, 0.55, 0.9), (x * 0.93, y * 0.93, 15.75 if y > 0 else 15.55), mat_name=STONE_DARK, bevel=0.05))
        if y > 0:
            turn([(0, 0), (0.24, 0), (0.26, 0.1), (0.12, 0.3), (0.22, 0.6), (0.05, 1.1), (0, 1.12)], STONE, (x * 0.93, y * 0.93, 16.18), segs=10)
    # Mitja cúpula de rajola que encara s'aguanta al racó.
    def shell(u, v):
        a = radians(62 + 160 * u)
        p = v * pi * (0.17 + 0.09 * sin(u * 7.0 + 0.6) + 0.035 * sin(u * 23.0)) * (1.0 - 0.5 * abs(2 * u - 1) ** 3)
        return Vector((2.35 * cos(p) * cos(a), 2.35 * cos(p) * sin(a), 15.2 + 2.6 * sin(p)))
    sheet(shell, 22, 5, 0.18, "MAT_KcTileBlue")
    for face, u, side in (("s", -a, 1), ("w", -a, 1), ("w", a, -1), ("n", -a, 1), ("n", a, -1)):
        quoins(face, u, a, 1.05, 10.3, side, STONE_DARK, 0.62, 0.9, 0.56)
    # Pisos i escala de dins.
    broken_floor([(-2.02, -1.9, True), (-0.4, 0.2, True), (2.02, 0.9, False), (2.02, 2.02, False), (-2.02, 2.02, False)], 5.1, 7, "MAT_KcPlanksGrey")
    broken_floor([(-2.02, -1.2, True), (0.1, 0.9, True), (1.6, 2.02, False), (-2.02, 2.02, False)], 10.9, 9, "MAT_KcPlanksGrey")
    for x in (-1.3, 0.0, 1.2):
        beam((x, 2.1, 4.75), (x, -0.6 + 0.4 * x, 4.72), 0.16, 0.2)
    beam((-2.1, 0.4, 13.6), (2.05, 1.6, 13.5), 0.22, 0.26)
    # Campana a terra, mig colgada.
    prof = [(0.0, 0.92), (0.16, 0.92), (0.28, 0.84), (0.33, 0.6), (0.38, 0.3), (0.50, 0.08), (0.55, 0.0), (0.50, 0.0), (0.42, 0.12), (0.32, 0.4), (0.26, 0.76), (0.0, 0.84)]
    turn(prof, "MAT_KcCastIron", (2.6, -2.7, 0.62), (1.05, 0.25, 0.5), 24)
    debris(2.1, -2.1, 2.5, 1.0, 141, 40, STONES, collide=False)
    solid((2.2, 2.2, 0.6), (2.3, -2.2, 0.3))
    debris(-0.6, 0.6, 1.3, 0.35, 142, 14, STONES, collide=False)
    beam((1.2, -0.4, 0.4), (3.4, -3.4, 0.9), 0.2, 0.22)


@asset("KC_RuinaClaustro", "Galeria de claustre amb arcs caiguts", "ruina", "casco", budget=14000)
def ruina_claustro():
    """Set trams de 2,4 m; el jardí queda a -Y i el passadís transitable entre l'arcada i el mur del fons."""
    n, bay, y0, y1 = 7, 2.4, -1.9, 1.9
    x0 = -n * bay / 2
    fallen, half = (4, 5), 3
    # Ampit amb un pas al tram 2.
    for i in range(n):
        if i == 1:
            continue
        broken_wall("s", [(x0 + i * bay + (0.2 if i == 2 else 0), x0 + (i + 1) * bay - (0.2 if i == 0 else 0), 0, *((0.62, 0.62, 0.0) if i not in fallen else (0.5, 0.3, 0.25)))], 1.6, 2.2, STONE, (), 151 + i)
        if i not in fallen:
            f("s", x0 + (i + 0.5) * bay, 1.9, 0.68, bay - (0.2 if i in (0, 2) else 0.0), 0.74, 0.13, STONE_DARK, 0.02)
    for i in range(n + 1):
        x = x0 + i * bay
        base = 0.74
        if i in (0, n):
            f("s", x, 1.9, 1.95, 0.55, 0.62, 3.9, STONE, 0.03)
            solid((0.55, 0.62, 3.9), (x, y0, 1.95))
            continue
        if i in (1, 2):
            f("s", x, 1.9, 0.38, 0.52, 0.66, 0.76, STONE, 0.03)
        if i == 5:
            turn([(0, 0), (0.21, 0), (0.21, 0.05), (0.15, 0.12), (0.145, 0.7), (0.10, 0.86), (0, 0.8)], STONE, (x, y0, 0.45), segs=14)
            continue
        for s in (-1, 1):
            turn([(0, 0), (0.15, 0), (0.15, 0.05), (0.105, 0.12), (0.10, 0.7), (0.088, 1.42), (0.11, 1.46), (0.16, 1.62), (0, 1.62)], STONE, (x, y0 + s * 0.16, base), segs=12)
        f("s", x, 1.9, base + 1.68, 0.44, 0.70, 0.14, STONE, 0.02)
        solid((0.4, 0.6, 2.4), (x, y0, 1.2))
    # Arcs: sencers, mig i dos de caiguts.
    zs, w = 2.49, bay - 0.44
    for i in range(n):
        x = x0 + (i + 0.5) * bay
        if i in fallen:
            continue
        if i == half:
            rib("s", x, zs, w, 1.62, 2.18, 0.24, a0=112, a1=180, n=14)
            continue
        rib("s", x, zs, w, 1.58, 2.22, 0.24, n=12)
        add(wall("s", x - bay / 2, x + bay / 2, zs, 4.1, 1.64, 2.16, WALL, [(x, zs + (w / 2 + 0.2) / 2, w + 0.3, w / 2 + 0.2)], None, 0.0))
        arch(P, "s", x, zs, w + 0.3, w / 2 + 0.2, 1.64, 2.16, WALL)
    add(chunk(Random(5), (0.7, 0.5, 1.5), WALL, (x0 + 3 * bay + 0.12, y0, 3.35), rough=0.05))
    # Mur del fons amb una porta i restes de teulada damunt dels tres primers trams.
    door = arc_hole(x0 + 1.5 * bay, 2.0, 1.3)
    broken_wall("n", [(x0, 0.2, 0, 5.0, 5.0, 0.25), (0.2, 4.4, 0, 4.6, 3.0, 0.6), (4.4, -x0, 0, 2.8, 3.6, 0.5)], 1.9, 2.5, WALL, [door], 171)
    arched("n", door[0], 2.0, 1.3, 1.9, 2.5)
    for face in "sn":
        o = -1.9 if face == "s" else 2.5
        archivolt(face, door[0], 2.0, 1.3, o, 0.2, 0.07, n=10)
    tiles(P, (x0 - 0.15, -2.55, 4.2), (x0 + 3 * bay - 0.3, -2.55, 4.2), (x0 - 0.15, 2.0, 5.15), (x0 + 3 * bay + 0.6, 2.0, 5.15), 4, 0.05, True, False)
    for i in range(12):
        x = x0 + 0.25 + i * 0.72
        beam((x, 2.0, 4.72), (x, (-2.15 if i < 10 else -0.6 + 1.1 * (i - 10)), 3.92 + (0 if i < 10 else 0.3)), 0.12, 0.14)
    f("n", 0, 0.1, 0.03, 16.6, 3.7, 0.10, "MAT_KcTileCream", 0.0)
    # Runa, tambors i capitells pel jardí.
    debris(x0 + 5 * bay, -2.9, 1.9, 0.55, 181, 26, STONES, collide=False)
    debris(x0 + 5.4 * bay, 0.6, 1.2, 0.35, 182, 12, RUBBLE, collide=False)
    for px, py, r in ((3.0, -4.0, 0.4), (5.8, -4.3, 1.9)):
        turn([(0, 0), (0.12, 0), (0.11, 0.6), (0.10, 1.1), (0, 1.12)], STONE, (px, py, 0.11), (0, pi / 2, r), 14)
    f("s", 1.6, 3.6, 0.14, 0.5, 0.6, 0.28, STONE, 0.05)
    anchor("door", (door[0], 2.5, 0), 180, 1.3, 2.6)
