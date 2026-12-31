"""Cases d'El Raso: sis tipus d'habitatge de poble, cadascun amb el seu reflex.

Davant cap a -Y (Godot +Z). La porta és sempre a x = 0, dins d'un nínxol de la
façana (y = -5); la posa `raso_world.gd`. Les col·lisions, les finestres que
s'encenen i el fum són a `scripts/raso_houses.gd`: si aquí es mou un volum o una
finestra, s'ha de moure també allà.

`MAT_BrickRaw` és la paret i `MAT_HouseJoinery` la fusta pintada: Godot els
canvia pel color de cada casa.
"""
from math import pi, sin
from random import Random

from mansion_builder_lib import bar3, box, cylinder
from pilot_car import loft
from pilot_facade import arch, building, fbox, finish, grille, mirror, railing, shutters, wall, window
from pilot_props import chunk, mound, tube
from pilot_roof import TILE, TIMBER, chimney, gable_x, gable_y, hip, tiles, verge

WALL, JOINERY = "MAT_BrickRaw", "MAT_HouseJoinery"
STONE, TRIM, DARK = "MAT_FountainStone", "MAT_TrimConcrete", "MAT_Charcoal"
IRON, ZINC = "MAT_Iron", "MAT_DownpipeZinc"
BEVEL = 0.03
DOOR = (0.0, 1.23, 1.62, 2.46)


def volume(p, x0, x1, y0, y1, h, holes=None, tops=None, t=0.42, faces="snew", z0=0.0):
    """Quatre parets amb gruix. `holes` i `tops` van per façana."""
    holes, tops = holes or {}, tops or {}
    for face in faces:
        u0, u1 = (x0, x1) if face in "sn" else (y0 + 0.025, y1 - 0.025)
        o = {"s": -y0, "n": y1, "e": x1, "w": -x0}[face]
        top, marks = tops.get(face, (None, ()))
        p.append(wall(face, u0, u1, z0, h, o - t, o, WALL, holes.get(face, ()), top, BEVEL, marks))


def dado(p, face, u0, u1, o, h=0.85, mat=TRIM):
    """Sòcol arrebossat, una mica més gruixut que la paret."""
    p.append(fbox(face, (u0 + u1) / 2, o - 0.04, h / 2, u1 - u0, 0.16, h, mat, 0.02))


def entrance(p, o=5.0):
    """Nínxol de la porta: fons fosc, brancals i llinda de pedra, llindar."""
    p.append(fbox("s", 0, o - 0.40, 1.23, 1.60, 0.04, 2.44, DARK, 0.0))
    for s in (-1, 1):
        p.append(fbox("s", s * 0.885, o - 0.10, 1.25, 0.17, 0.30, 2.50, STONE, 0.02))
    p.append(fbox("s", 0, o - 0.09, 2.56, 2.10, 0.32, 0.22, STONE, 0.025))
    p.append(fbox("s", 0, o + 0.02, 0.025, 1.9, 0.60, 0.05, STONE, 0.012))


def opening(p, face, hole, o, kind="porticons", closed=0.0, cols=2, rows=2, keep=(True, True)):
    """Finestra enfonsada amb reixa, porticons o persiana."""
    u, z, w, h = hole
    window(p, face, u, z, w, h, o - 0.24, frame=JOINERY, cols=cols, rows=rows, sill=STONE, closed=closed)
    if kind == "reixa":
        grille(p, face, u, o + 0.05, z, w + 0.06, h + 0.10)
    elif kind == "porticons":
        shutters(p, face, u, o, z, w, h, JOINERY, *keep)


def balcony(p, u, z, w, out=0.85):
    """Balcó de llosa fina amb barana de forja i mènsules."""
    p.append(fbox("s", u, 5.0 + out / 2 - 0.03, z, w, out + 0.06, 0.11, STONE, 0.02))
    for s in (-1, 1):
        x = u + s * (w / 2 - 0.25)
        p.append(loft([[(x + d, -4.98, z - 0.45), (x + d, -5.0 - out * 0.7, z - 0.05), (x + d, -4.98, z - 0.05)] for d in (-0.05, 0.05)], "Mensula", IRON))
    y = -5.0 - out + 0.06
    a, b = u - w / 2 + 0.05, u + w / 2 - 0.05
    railing(p, (a, y), (b, y), z + 0.06, IRON, 0.95, 0.125, 3.0)
    for x in (a, b):
        railing(p, (x, y), (x, -5.02), z + 0.06, IRON, 0.95, 0.125, 3.0)


def pot(p, x, y, z=0.0, r=0.17):
    """Test de fang amb una planta seca."""
    p.append(cylinder(r, r * 1.6, (x, y, z + r * 0.8), mat_name=TILE, segments=12, bevel=0.015))
    for i in range(4):
        a = i * 1.7 + x
        p.append(bar3((x, y, z + r * 1.4), (x + 0.14 * sin(a), y + 0.14 * sin(a + 1.6), z + r * 1.6 + 0.35), 0.012, 0.012, "MAT_BarkDead", 0.0))


def downpipe(p, face, u, o, z1):
    from pilot_facade import place
    p.append(tube([place(face, u, o + 0.07, z1), place(face, u, o + 0.07, 0.15)], 0.045, ZINC, 1, 8))


def aircon(p, face, u, o, z):
    p.append(fbox(face, u, o + 0.18, z, 0.80, 0.30, 0.54, "MAT_FrameWhite", 0.02))
    p.append(fbox(face, u - 0.1, o + 0.335, z, 0.44, 0.02, 0.42, DARK, 0.0))
    p.append(fbox(face, u, o + 0.14, z - 0.30, 0.66, 0.30, 0.05, IRON, 0.0))


def casa_balco():
    """Dues plantes amb balcó, cos baix amb terrat i pati davant."""
    p = building()
    top, yr = gable_x(p, -5.0, 1.6, -5.0, 5.0, 6.25, 1.75, WALL)
    south = [DOOR, (-2.95, 1.55, 1.0, 1.25), (-1.75, 4.62, 1.05, 2.2), (0.62, 4.85, 0.72, 1.05)]
    side = [(-2.6, 1.6, 0.85, 1.05), (2.2, 4.7, 0.85, 1.05), (-2.3, 4.7, 0.85, 1.05)]
    back = [(-3.0, 1.7, 0.8, 0.9), (-1.0, 4.7, 0.8, 1.0)]
    volume(p, -5.0, 1.6, -5.0, 5.0, 6.15, {"s": south, "w": side, "e": [(0.6, 5.1, 0.85, 1.0)], "n": back},
           {"w": (top(6.15), (yr,)), "e": (top(6.15), (yr,))})
    entrance(p)
    opening(p, "s", south[1], 5.0, "reixa")
    opening(p, "s", south[2], 5.0, "porticons", 0.0, 2, 3)
    opening(p, "s", south[3], 5.0, "", 0.6)
    balcony(p, -1.75, 3.45, 2.7)
    pot(p, -2.8, -5.55, 3.52, 0.13)
    for i, h in enumerate(side):
        opening(p, "w", h, 5.0, ("reixa", "porticons", "")[i], (0.0, 0.0, 0.7)[i], keep=(True, False))
    opening(p, "e", (0.6, 5.1, 0.85, 1.0), 1.6, "", 0.4)
    for h in back:
        opening(p, "n", h, 5.0, "", 0.5)
    dado(p, "s", -5.04, -0.98, 5.02)
    dado(p, "s", 0.98, 1.64, 5.02)
    dado(p, "w", -5.0, 5.0, 5.02)
    dado(p, "n", -5.04, 5.0, 5.02)
    chimney(p, -3.7, 1.7, 6.6, 8.5, WALL)
    # Cos baix amb terrat, ampit i dipòsit.
    low = [(3.35, 1.5, 1.25, 1.2)]
    volume(p, 1.6, 5.0, -2.7, 4.6, 3.95, {"s": low, "e": [(-0.6, 1.6, 0.8, 1.0), (2.6, 1.6, 0.8, 1.0)]}, faces="sne")
    opening(p, "s", low[0], 2.7, "porticons", 0.0, keep=(True, False))
    for y in (-0.6, 2.6):
        opening(p, "e", (y, 1.6, 0.8, 1.0), 5.0, "reixa")
    p.append(box((3.5, 7.0, 0.16), (3.2, 0.95, 3.12), mat_name=TILE, bevel=0.0))
    for face, u, o, w in (("s", 3.3, 2.66, 3.5), ("n", 3.3, 4.56, 3.5), ("e", 0.95, 4.96, 7.45)):
        p.append(fbox(face, u, o - 0.16, 3.98, w, 0.52, 0.09, TILE, 0.02))
    dado(p, "e", -2.7, 4.6, 5.02)
    p.append(cylinder(0.55, 1.0, (4.0, 3.4, 4.25), mat_name=TRIM, segments=18, bevel=0.03))
    p.append(cylinder(0.58, 0.07, (4.0, 3.4, 4.78), mat_name=ZINC, segments=18, bevel=0.0))
    for y in (-2.0, 1.6):
        p.append(cylinder(0.03, 2.2, (2.3, y, 4.25), mat_name=IRON, segments=8))
    p.append(bar3((2.3, -2.0, 5.2), (2.3, 1.6, 5.2), 0.012, 0.012, IRON, 0.0))
    p.append(loft([[(2.3 + 0.03 * sin(i * 2.1), -1.5 + i * 0.32, 5.19), (2.3 + 0.10 * sin(i * 1.7), -1.5 + i * 0.32, 4.45)] + [(2.32 + 0.10 * sin(i * 1.7), -1.5 + i * 0.32, 4.45), (2.32 + 0.03 * sin(i * 2.1), -1.5 + i * 0.32, 5.19)] for i in range(5)], "Llençol", "MAT_CanvasTarp"))
    # Pati davant del cos baix.
    p.append(wall("s", 1.62, 4.98, 0.0, 1.05, 4.62, 4.85, WALL, bevel=BEVEL))
    p.append(wall("e", -4.80, -2.72, 0.0, 1.05, 4.74, 4.97, WALL, bevel=BEVEL))
    p.append(fbox("s", 3.3, 4.735, 1.09, 3.42, 0.34, 0.08, TILE, 0.02))
    p.append(fbox("e", -3.66, 4.855, 1.092, 1.85, 0.34, 0.08, TILE, 0.02))
    for x in (2.1, 2.6, 4.5):
        pot(p, x, -3.1, 0.0, 0.19)
    downpipe(p, "s", 1.35, 5.0, 6.0)
    aircon(p, "w", 0.1, 5.0, 3.3)
    return p


def casa_parra():
    """Casa baixa i llarga, teulada desigual, xemeneia de costat i parra."""
    p = building()
    top, yr = gable_x(p, -5.0, 5.0, -5.0, 4.7, 2.98, 1.95, WALL, yr=-0.9, z_back=2.45, courses=6, sag=0.09)
    south = [DOOR, (-3.0, 1.5, 1.15, 1.25), (2.95, 1.5, 1.15, 1.25)]
    side = [(-2.9, 1.5, 0.8, 1.0), (2.4, 1.5, 0.8, 1.0)]
    volume(p, -5.0, 5.0, -5.0, 4.7, 2.36, {"w": side, "e": [side[1]], "n": [(-2.4, 1.5, 0.8, 0.8), (2.4, 1.5, 0.8, 0.8)]},
           {"w": (top(2.36), (yr,)), "e": (top(2.36), (yr,))}, faces="new")
    p.append(wall("s", -5.0, 5.0, 0.0, 2.9, 4.58, 5.0, WALL, south, bevel=BEVEL))
    entrance(p)
    opening(p, "s", south[1], 5.0, "reixa")
    opening(p, "s", south[2], 5.0, "porticons", keep=(True, True))
    for i, h in enumerate(side):
        opening(p, "w", h, 5.0, "reixa" if i else "", 0.55)
    opening(p, "e", side[1], 5.0, "porticons", keep=(False, True))
    for x in (-2.4, 2.4):
        opening(p, "n", (x, 1.5, 0.8, 0.8), 4.7, "", 0.4)
    dado(p, "s", -5.04, -0.98, 5.02, 0.75)
    dado(p, "s", 0.98, 5.04, 5.02, 0.75)
    for face in "we":
        dado(p, face, -5.0, 4.7, 5.02, 0.75)
    # Xemeneia de la llar, per fora de la paret de llevant.
    p.append(loft([[(4.9, -1.9 + g, z), (5.42 - g * 0.3, -1.9 + g, z), (5.42 - g * 0.3, -0.1 - g, z), (4.9, -0.1 - g, z)]
                   for z, g in ((0.0, 0.0), (2.0, 0.0), (3.1, 0.42), (5.0, 0.5))], "Llar", WALL))
    chimney(p, 5.10, -1.0, 4.9, 5.9, WALL, 0.58)
    # Parra: pals torts, llates i la cep seca que s'hi enfila.
    rng = Random(7)
    for x in (-4.55, -2.75, -1.15):
        p.append(tube([(x, -6.45, 0.0), (x + rng.uniform(-.05, .05), -6.43, 1.2), (x, -6.45, 2.42)], 0.065, TIMBER, 2, 8))
        p.append(bar3((x, -6.75, 2.44), (x, -4.95, 2.66), 0.09, 0.11, TIMBER, 0.01))
    p.append(bar3((-4.85, -6.45, 2.40), (-0.95, -6.45, 2.38), 0.10, 0.10, TIMBER, 0.01))
    for i in range(13):
        x = -4.8 + i * 0.315
        p.append(bar3((x, -6.8 + rng.uniform(-.1, .1), 2.53), (x + rng.uniform(-.06, .06), -5.02, 2.74), 0.032, 0.026, "MAT_ShutterWood", 0.0))
    p.append(tube([(-4.75, -6.6, 0.0), (-4.65, -6.55, 1.1), (-4.72, -6.5, 2.2), (-4.2, -6.2, 2.72), (-3.2, -6.0, 2.80), (-1.9, -5.6, 2.86)], 0.05, "MAT_BarkDead", 3, 7))
    for i in range(7):
        x = -4.2 + i * 0.45
        p.append(tube([(x, -6.1 + 0.07 * i, 2.76), (x + 0.3, -5.8 - rng.random() * 0.8, 2.84), (x + 0.45, -6.3, 2.45 + rng.random() * 0.2)], 0.014, "MAT_BarkDead", 2, 5))
    # Banc de fusta sota la parra.
    p.append(box((1.7, 0.36, 0.06), (-3.0, -5.42, 0.46), mat_name=TIMBER, bevel=0.012, segs=1))
    for x in (-3.65, -2.35):
        p.append(box((0.08, 0.32, 0.43), (x, -5.42, 0.215), mat_name=TIMBER, bevel=0.01, segs=1))
    pot(p, -1.35, -5.35, 0.0, 0.2)
    pot(p, 1.35, -5.35, 0.0, 0.17)
    pot(p, 4.4, -5.4, 0.0, 0.22)
    downpipe(p, "s", 4.75, 5.0, 2.6)
    return p


def casa_porxo():
    """Tester al carrer i, al costat, porxo d'arcs amb terrassa a sobre."""
    p = building()
    top, xr = gable_y(p, -5.0, 1.0, -5.0, 5.0, 5.55, 1.45, WALL)
    south = [DOOR, (-3.15, 1.55, 1.15, 1.3), (-2.0, 4.45, 1.15, 1.45)]
    side = [(-2.4, 1.6, 0.85, 1.05), (-2.4, 4.4, 0.85, 1.1), (2.0, 4.4, 0.85, 1.1)]
    volume(p, -5.0, 1.0, -5.0, 5.0, 5.45, {"s": south, "w": side, "e": [(-3.3, 4.25, 0.95, 2.05)], "n": [(-2.0, 4.4, 0.9, 1.0)]},
           {"s": (top(5.45), (xr,)), "n": (top(5.45), (xr,))})
    entrance(p)
    opening(p, "s", south[1], 5.0, "reixa")
    opening(p, "s", south[2], 5.0, "porticons", keep=(True, True), rows=3)
    for i, h in enumerate(side):
        opening(p, "w", h, 5.0, ("reixa", "porticons", "")[i], 0.5 * (i == 2), keep=(False, True))
    opening(p, "e", (-3.3, 4.25, 0.95, 2.05), 1.0, "", 0.35, 2, 3)
    opening(p, "n", (-2.0, 4.4, 0.9, 1.0), 5.0, "", 0.3)
    # Ull de bou cec i ràfec del tester
    p.append(cylinder(0.26, 0.10, (xr, -5.02, 6.05), (pi / 2, 0, 0), STONE, 20, 0.02))
    p.append(cylinder(0.18, 0.12, (xr, -5.03, 6.05), (pi / 2, 0, 0), DARK, 16))
    dado(p, "s", -5.04, -0.98, 5.02)
    dado(p, "w", -5.0, 5.0, 5.02)
    # Cos del darrere, més baix, amb un sol vessant.
    volume(p, 1.0, 5.0, -1.9, 5.0, 3.5, {"s": [(3.4, 1.5, 1.2, 1.25)], "e": [(1.6, 1.6, 0.85, 1.05)]}, faces="sne")
    volume(p, 1.0, 5.0, -1.88, 4.98, 4.3, {}, {"s": (lambda x: 0.9 - (x - 1.0) * 0.27, (3.0,)), "n": (lambda x: 0.9 - (x - 1.0) * 0.27, (3.0,))}, faces="sne", z0=3.45)
    tiles(p, (5.35, -2.2, 4.20), (5.35, 5.2, 4.20), (0.98, -2.2, 5.38), (0.98, 5.2, 5.38), 5)
    for y in (-2.2, 5.2):
        verge(p, (5.35, y, 4.20), (0.98, y, 5.38), WALL)
    opening(p, "s", (3.4, 1.5, 1.2, 1.25), 1.9, "porticons")
    opening(p, "e", (1.6, 1.6, 0.85, 1.05), 5.0, "reixa")
    dado(p, "e", -1.9, 5.0, 5.02)
    # Porxo de dos arcs
    holes = [(2.05, 1.22, 1.45, 2.44), (3.92, 1.22, 1.45, 2.44)]
    p.append(wall("s", 1.02, 5.0, 0.0, 3.0, 4.26, 4.62, WALL, holes, bevel=BEVEL))
    p.append(wall("e", -4.28, -1.92, 0.0, 3.0, 4.64, 5.0, WALL, [(-3.05, 1.22, 1.5, 2.44)], bevel=BEVEL))
    for u, _z, w, _h in holes:
        arch(p, "s", u, 1.80, w, 0.645, 4.26, 4.62, WALL)
    arch(p, "e", -3.05, 1.80, 1.5, 0.645, 4.64, 5.0, WALL)
    p.append(box((4.0, 2.75, 0.18), (3.02, -3.24, 3.06), mat_name=TRIM, bevel=0.02, segs=1))
    p.append(box((3.9, 2.7, 0.06), (3.0, -3.2, 0.03), mat_name=STONE, bevel=0.0))
    for a, b in (((1.10, -4.52), (4.90, -4.52)), ((4.90, -4.52), (4.90, -2.0))):
        railing(p, a, b, 3.16, IRON, 0.92, 0.14, 2.0)
    pot(p, 4.45, -4.1, 3.15, 0.18)
    pot(p, 4.5, -2.3, 0.06, 0.2)
    chimney(p, -3.7, 2.4, 5.9, 7.8, WALL)
    downpipe(p, "w", 4.7, 5.0, 5.2)
    aircon(p, "w", 0.2, 5.0, 3.0)
    return p


def casa_pati():
    """Casa baixa amb pati tancat i una miranda al darrere."""
    p = building()
    top, yr = gable_x(p, -1.4, 5.0, -5.0, 0.6, 3.05, 1.15, WALL, courses=4)
    south = [DOOR, (2.75, 1.5, 1.2, 1.25)]
    volume(p, -1.4, 5.0, -5.0, 0.6, 2.98, {"s": south, "e": [(-2.6, 1.5, 0.85, 1.05)]},
           {"w": (top(2.98), (yr,)), "e": (top(2.98), (yr,))}, faces="swe")
    entrance(p)
    opening(p, "s", south[1], 5.0, "porticons")
    opening(p, "e", (-2.6, 1.5, 0.85, 1.05), 5.0, "reixa")
    dado(p, "s", -1.44, -0.98, 5.02)
    dado(p, "s", 0.98, 5.04, 5.02)
    dado(p, "e", -5.0, 5.0, 5.02)
    # Miranda
    tall = {"s": [(1.75, 4.75, 0.95, 1.1), (3.75, 4.75, 0.95, 1.1)], "e": [(2.8, 4.75, 0.95, 1.1), (2.8, 1.6, 0.85, 1.05)],
            "w": [(2.8, 4.75, 0.95, 1.1)], "n": [(2.8, 4.75, 0.95, 1.1)]}
    volume(p, 0.5, 5.0, 0.55, 5.0, 5.85, tall)
    hip(p, 0.5, 5.0, 0.55, 5.0, 5.86, 1.15)
    opening(p, "s", tall["s"][0], -0.55, "", 0.35)
    opening(p, "s", tall["s"][1], -0.55, "", 0.0)
    opening(p, "e", tall["e"][0], 5.0, "porticons", keep=(True, False))
    opening(p, "e", tall["e"][1], 5.0, "reixa")
    opening(p, "w", tall["w"][0], -0.5, "", 0.6)
    opening(p, "n", tall["n"][0], 5.0, "", 0.2)
    # Ala de ponent amb terrat
    volume(p, -5.0, 0.5, -0.9, 5.0, 3.6, {"s": [(-3.3, 1.5, 1.1, 1.2)], "w": [(2.4, 1.6, 0.85, 1.05)]}, faces="snw")
    opening(p, "s", (-3.3, 1.5, 1.1, 1.2), 0.9, "", 0.3)
    opening(p, "w", (2.4, 1.6, 0.85, 1.05), 5.0, "reixa")
    p.append(box((5.2, 5.6, 0.14), (-2.3, 2.05, 3.08), mat_name=TILE, bevel=0.0))
    for face, u, o, w in (("s", -2.3, 0.86, 5.5), ("n", -2.3, 4.96, 5.5), ("w", 2.05, 4.96, 6.0)):
        p.append(fbox(face, u, o - 0.16, 3.63, w, 0.52, 0.09, TILE, 0.02))
    chimney(p, -3.9, 3.7, 3.1, 5.0, WALL)
    # Tàpia del pati, amb cantó arrodonit i un arbre que treu el cap.
    p.append(wall("s", -4.98, -1.42, 0.0, 2.05, 4.66, 4.92, WALL, bevel=BEVEL, top=lambda u: 0.10 * sin(u * 1.3), marks=(-4.1, -3.2, -2.3)))
    p.append(wall("w", -4.88, -0.92, 0.0, 2.0, 4.72, 4.98, WALL, bevel=BEVEL))
    for i in range(9):
        u = -4.8 + i * 0.4
        p.append(fbox("s", u, 4.79, 2.11 + 0.10 * sin(u * 1.3), 0.39, 0.42, 0.08, TILE, 0.025))
    for i in range(10):
        p.append(fbox("w", -4.5 + i * 0.4, 4.85, 2.05, 0.39, 0.42, 0.08, TILE, 0.025))
    dado(p, "w", -4.9, 5.0, 5.02)
    dado(p, "s", -5.0, -1.44, 4.94)
    rng = Random(3)
    p.append(tube([(-3.4, -2.9, 0.0), (-3.3, -2.8, 1.5), (-3.5, -3.0, 2.4)], 0.12, "MAT_BarkDead", 3, 9))
    for i in range(9):
        a = i * 0.72
        q = (-3.5 + 0.7 * sin(a), -3.0 + 0.7 * sin(a + 1.57), 3.0 + rng.random() * 0.4)
        p.append(tube([(-3.5, -3.0, 2.35), q, (q[0] * 1.0 + 0.5 * sin(a + 0.4), q[1] + 0.5 * sin(a + 2.0), q[2] + 0.5)], 0.045, "MAT_BarkDead", 2, 6, taper=0.012))
    pot(p, 1.25, -5.3, 0.0, 0.18)
    downpipe(p, "s", -1.2, 5.0, 2.8)
    return p


def _jag(seed, low, high, span):
    """Coronament trencat: funció d'alçada i els seus trencalls."""
    rng = Random(seed)
    u0, u1 = span
    n = max(3, round((u1 - u0) / 0.27))
    us = [u0 + (u1 - u0) * i / n for i in range(n + 1)]
    # Pas a pas, com quan cauen filades: trams plans i algun esglaó.
    hs, h = [], rng.random()
    for _ in us:
        if rng.random() < 0.62:
            h = min(1.0, max(0.0, h + rng.uniform(-0.32, 0.32)))
        hs.append(low + (high - low) * h + rng.uniform(-0.02, 0.02))
    table = {round(u, 4): h for u, h in zip(us, hs)}
    return (lambda u: table[min(table, key=lambda k: abs(k - u))]), us[1:-1]


def _debris(p, x, y, r, h, seed, count=16):
    """Munt de runa amb totxos, morter i teules."""
    heap = mound(r, h, "MAT_Dust", seed)
    heap.location = (x, y, 0.0)
    p.append(heap)
    rng = Random(seed)
    for i in range(count):
        d, a = r * 0.85 * rng.random() ** 0.6, rng.random() * 6.28
        z = h * (1 - d / r) * 0.9
        mat = ("MAT_RuinBrick", "MAT_RuinPlaster", TILE)[i % 3]
        p.append(chunk(rng, (rng.uniform(0.2, 0.42), rng.uniform(0.14, 0.26), rng.uniform(0.09, 0.18)), mat, (x + d * sin(a), y + d * sin(a + 1.57), z + 0.06), rough=0.03))


def casa_ruina_baixa():
    """Casa baixa amb mitja teulada ensorrada i les bigues a l'aire."""
    p = building()
    split = 1.35
    top, yr = gable_x(p, -5.0, split - 0.3, -5.0, 5.0, 2.98, 1.7, WALL, courses=5, sag=0.13)
    south = [DOOR, (-3.0, 1.5, 1.1, 1.2)]
    volume(p, -5.0, split, -5.0, 5.0, 2.9, {"s": south, "w": [(-2.4, 1.5, 0.85, 1.0), (2.2, 1.5, 0.85, 1.0)], "n": [(-2.2, 1.6, 0.8, 0.8)]},
           {"w": (top(2.9), (yr,)), "e": (top(2.9), (yr,))})
    entrance(p)
    opening(p, "s", south[1], 5.0, "reixa")
    opening(p, "w", (-2.4, 1.5, 0.85, 1.0), 5.0, "porticons", keep=(True, False))
    opening(p, "w", (2.2, 1.5, 0.85, 1.0), 5.0, "", 0.8)
    opening(p, "n", (-2.2, 1.6, 0.8, 0.8), 5.0, "")
    dado(p, "s", -5.04, -0.98, 5.02, 0.75)
    dado(p, "w", -5.0, 5.0, 5.02, 0.75)
    # Meitat ensorrada: parets que baixen, amb el buit d'una finestra.
    jag, marks = _jag(4, 0.0, 0.9, (split, 5.0))
    fall = lambda u: max(0.0, 1.15 - (u - split) * 0.33) + jag(u) * 0.6
    p.append(wall("s", split - 0.02, 5.0, 0.0, 2.05, 4.58, 5.0, WALL, [(3.2, 1.45, 1.15, 1.19)], fall, BEVEL, marks))
    jag_n, marks_n = _jag(9, 0.1, 1.2, (split, 5.0))
    p.append(wall("n", split - 0.02, 5.0, 0.0, 1.5, 4.58, 5.0, WALL, (), jag_n, BEVEL, marks_n))
    jag_e, marks_e = _jag(12, 0.0, 1.5, (-4.975, 4.975))
    p.append(wall("e", -4.975, 4.975, 0.0, 1.4, 4.58, 5.0, WALL, (), jag_e, BEVEL, marks_e))
    p.append(fbox("s", 3.2, 4.92, 0.84, 1.35, 0.42, 0.09, STONE, 0.02))
    p.append(fbox("s", 3.1, 4.80, 2.08, 1.5, 0.30, 0.14, TIMBER, 0.015))
    dado(p, "s", 0.98, 5.04, 5.02, 0.75)
    dado(p, "e", -5.0, 5.0, 5.02, 0.75)
    # Bigues que queden: unes aguanten i les altres han caigut.
    z_ridge, z_eave = 4.55, 2.86
    p.append(bar3((split - 0.3, 0.0, z_ridge), (4.1, 0.12, z_ridge - 0.5), 0.17, 0.22, TIMBER, 0.02))
    for i, x in enumerate((1.75, 2.45, 3.2)):
        z = z_ridge - 0.10 - 0.18 * (x - 1.0)
        p.append(bar3((x, 0.0, z), (x + 0.05 * i, -4.9, z_eave - 0.10 - 0.25 * i), 0.10, 0.14, TIMBER, 0.012))
    p.append(bar3((2.2, 0.0, 4.2), (2.4, 4.8, 2.35), 0.10, 0.14, TIMBER, 0.012))
    p.append(bar3((3.7, -4.4, 0.4), (2.3, 0.6, 2.9), 0.10, 0.14, TIMBER, 0.012))
    p.append(bar3((4.7, 3.6, 0.3), (2.0, 1.4, 1.9), 0.10, 0.14, TIMBER, 0.012))
    _debris(p, 3.1, -1.8, 1.75, 1.05, 21, 20)
    _debris(p, 3.0, 2.4, 1.7, 0.9, 5, 14)
    chimney(p, -3.6, 1.5, 3.7, 5.5, WALL)
    pot(p, -1.4, -5.3, 0.0, 0.18)
    return p


def casa_ruina_alta():
    """Dues plantes; la cantonada de dalt s'ha ensorrat."""
    p = building()
    split = 0.9
    top, yr = gable_x(p, -5.0, split - 0.25, -5.0, 5.0, 6.05, 1.7, WALL, courses=5, sag=0.12)
    south = [DOOR, (-3.0, 1.55, 1.1, 1.25), (-2.2, 4.62, 1.05, 2.15)]
    side = [(-2.4, 1.6, 0.85, 1.05), (2.2, 4.6, 0.85, 1.05)]
    volume(p, -5.0, split, -5.0, 5.0, 5.95, {"s": south, "w": side, "n": [(-2.5, 4.6, 0.85, 1.0)]},
           {"w": (top(5.95), (yr,)), "e": (top(5.95), (yr,))}, faces="snw")
    # Envà interior, que ara fa de façana de la part oberta.
    p.append(wall("e", -4.95, 4.95, 3.2, 5.95, split - 0.30, split, "MAT_RuinPlaster", [(-1.4, 4.3, 0.95, 2.0)], top(5.95), BEVEL, (yr,)))
    p.append(fbox("e", -1.4, split - 0.26, 4.3, 0.95, 0.04, 2.0, DARK, 0.0))
    entrance(p)
    opening(p, "s", south[1], 5.0, "reixa")
    opening(p, "s", south[2], 5.0, "porticons", 0.0, 2, 3, (True, False))
    balcony(p, -2.2, 3.45, 2.4)
    opening(p, "w", side[0], 5.0, "reixa")
    opening(p, "w", side[1], 5.0, "", 0.6)
    opening(p, "n", (-2.5, 4.6, 0.85, 1.0), 5.0, "", 0.3)
    dado(p, "s", -5.04, -0.98, 5.02)
    dado(p, "s", 0.98, 5.04, 5.02)
    for face in "we":
        dado(p, face, -5.0, 5.0, 5.02)
    # Planta baixa sencera i, a sobre, parets trencades.
    jag, marks = _jag(8, 0.0, 0.8, (split, 5.0))
    fall = lambda u: max(0.0, 1.55 - (u - split) * 0.42) + jag(u) * 0.7
    p.append(wall("s", split - 0.02, 5.0, 0.0, 3.55, 4.58, 5.0, WALL, [(3.1, 1.55, 1.15, 1.25)], fall, BEVEL, marks))
    jag_n, marks_n = _jag(3, 0.2, 1.7, (split, 5.0))
    p.append(wall("n", split - 0.02, 5.0, 0.0, 3.5, 4.58, 5.0, WALL, (), jag_n, BEVEL, marks_n))
    jag_e, marks_e = _jag(15, 0.0, 1.5, (-4.975, 4.975))
    p.append(wall("e", -4.975, 4.975, 0.0, 3.45, 4.58, 5.0, WALL, [(-2.2, 1.6, 0.85, 1.05), (2.2, 1.6, 0.85, 1.05)], jag_e, BEVEL, marks_e))
    opening(p, "s", (3.1, 1.55, 1.15, 1.25), 5.0, "reixa")
    opening(p, "e", (-2.2, 1.6, 0.85, 1.05), 5.0, "", 0.9)
    opening(p, "e", (2.2, 1.6, 0.85, 1.05), 5.0, "porticons", keep=(True, False))
    p.append(box((4.0, 9.5, 0.22), (2.75, 0.0, 3.18), mat_name=TIMBER, bevel=0.0))
    # Bigues trencades i runa a la planta oberta.
    for i, (y, length) in enumerate(((-3.8, 1.7), (-2.4, 3.0), (-0.9, 2.2), (0.8, 3.4), (2.4, 1.3))):
        p.append(bar3((split - 0.2, y, 6.3 - 0.12 * i), (split + length, y + 0.1, 6.15 - 0.25 * i - 0.08 * length), 0.12, 0.17, TIMBER, 0.015))
    p.append(bar3((1.4, -4.0, 3.4), (4.7, -1.2, 5.0), 0.12, 0.17, TIMBER, 0.015))
    p.append(bar3((4.5, 3.6, 3.4), (1.6, 1.6, 5.2), 0.12, 0.17, TIMBER, 0.015))
    for x, y, r, h, seed in ((2.6, -2.6, 1.6, 0.8, 31), (3.0, 1.8, 1.7, 0.7, 14)):
        n = len(p)
        _debris(p, x, y, r, h, seed, 13)
        for part in p[n:]:
            part.location.z += 3.28
    chimney(p, -3.7, 1.6, 6.5, 8.2, WALL)
    downpipe(p, "s", -4.75, 5.0, 5.8)
    return p


TYPES = {"RB_CasaBalco": casa_balco, "RB_CasaParra": casa_parra, "RB_CasaPorxo": casa_porxo,
         "RB_CasaPati": casa_pati, "RB_CasaRuinaBaixa": casa_ruina_baixa, "RB_CasaRuinaAlta": casa_ruina_alta}
ASSETS = {}
for _name, _build in TYPES.items():
    ASSETS[_name] = lambda n=_name, b=_build: finish(b(), n)
    ASSETS[_name + "M"] = lambda n=_name + "M", b=_build: finish(mirror(b()), n)
