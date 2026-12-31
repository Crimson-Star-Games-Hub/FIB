"""Casco Viejo: Múrcia barroca i neoclàssica, edificis sencers i pòrtics."""
from casco_parts import *  # noqa: F401,F403
from casco_parts import CORNICE, STRING
import kit_lib

# --- Cases --------------------------------------------------------------------

@asset("KC_CasaBalcones", "Casa de veïns amb balcons i botiga", "edifici", "casco")
def casa_balcones():
    x0, x1, y0, y1, h = -4.6, 4.6, -5.0, 5.0, 11.2
    south = [(-2.7, 1.45, 2.5, 2.9), (0.0, 1.3, 1.25, 2.6), (2.7, 1.45, 2.5, 2.9)]
    upper = [(u, z, 1.15, 2.35) for z in (5.05, 8.55) for u in (-2.9, 0.0, 2.9)]
    side = [(u, z, 0.95, 1.35) for z in (5.1, 8.6) for u in (-2.6, 1.8)]
    back = [(u, z, 0.9, 1.2) for z in (1.9, 5.1, 8.6) for u in (-2.6, 2.6)]
    body(x0, x1, y0, y1, h, {"s": south + upper, "e": side, "w": side, "n": back})
    shopfront("s", -2.7, 5.0, 2.5, 2.9, closed=1.0)
    shopfront("s", 2.7, 5.0, 2.5, 2.9, closed=0.45)
    doorway("s", 0.0, 5.0, 1.25, 2.6)
    for i, hole in enumerate(upper):
        opening("s", hole, 5.0, "porticons" if i in (0, 4) else "", (0, 0.4, 0, 0.8, 0, 0.2)[i], 2, 3, (True, i != 4), surround=STONE)
    balco("s", 0.0, 5.0, 3.85, 8.2, 0.7, gap=0.2)
    for u in (-2.9, 0.0, 2.9):
        balco("s", u, 5.0, 7.35, 1.9, 0.6, gap=0.2)
    for face in "ew":
        for i, hole in enumerate(side):
            opening(face, hole, 4.6, "reixa" if i == 1 else "", 0.5 * (i == 2))
    for i, hole in enumerate(back):
        opening("n", hole, 5.0, "reixa" if i < 2 else "", 0.4 * (i % 2))
    cornice(x0, x1, y0, y1, 3.25, "s", STRING)
    cornice(x0, x1, y0, y1, h - 0.25)
    quoins("s", x0, 5.0, 3.5, h - 0.3, 1)
    quoins("s", x1, 5.0, 3.5, h - 0.3, -1)
    for a, b in ((-4.64, -4.0), (-1.4, -0.95), (0.95, 1.4), (4.0, 4.64)):
        f("s", (a + b) / 2, 4.98, 1.5, b - a, 0.16, 3.0, STONE, 0.02)
    flat_roof(x0, x1, y0, y1, h + 0.1, 0.7)
    signboard("s", -2.7, 5.0, 3.08, 2.4, 0.36, "ULTRAMARINOS")
    wall_lamp("s", 1.25, 5.05, 2.95)
    downpipe("s", 4.35, 5.05, h - 0.4)
    aircon("e", -0.3, 4.6, 5.0)
    water_tank(2.6, 2.4, h + 0.1)
    antenna(-3.0, 1.5, h + 0.1)


@asset("KC_CasaEstrecha", "Casa estreta de quatre plantes amb sòcol de rajola", "edifici", "casco")
def casa_estrecha():
    x0, x1, y0, y1, h = -2.7, 2.7, -4.5, 4.5, 12.0
    top, yr = gable_x(P, x0, x1, y0, y1, h + 0.1, 1.35, WALL, over=0.55, courses=5)
    south = [(-1.15, 1.25, 1.15, 2.5), (1.25, 1.65, 1.15, 1.35)]
    tall = [(u, z, 0.95, 2.15) for z in (4.55, 7.55) for u in (-1.2, 1.2)]
    attic = [(u, 10.6, 0.8, 1.0) for u in (-1.2, 1.2)]
    side = [(1.6, 5.0, 0.8, 1.1), (-1.8, 8.0, 0.8, 1.1)]
    back = [(0.0, z, 1.0, 1.2) for z in (1.9, 4.9, 7.9, 10.4)]
    body(x0, x1, y0, y1, h, {"s": south + tall + attic, "w": side, "n": back}, {"w": (top(h), (yr,)), "e": (top(h), (yr,))})
    doorway("s", -1.15, 4.5, 1.15, 2.5)
    opening("s", south[1], 4.5, "reixa", surround=STONE)
    for i, hole in enumerate(tall):
        opening("s", hole, 4.5, "", (0.0, 0.75, 0.3, 0.0)[i], 2, 3)
    balco("s", 0.0, 4.5, 3.45, 4.5, 0.62, gap=0.2)
    balco("s", -1.2, 4.5, 6.45, 1.7, 0.55, gap=0.2)
    balco("s", 1.2, 4.5, 6.45, 1.7, 0.55, gap=0.2)
    for hole in attic:
        opening("s", hole, 4.5, "porticons", keep=(hole[0] > 0, True))
    for i, hole in enumerate(side):
        opening("w", hole, 2.7, "", 0.6 * i)
    for i, hole in enumerate(back):
        opening("n", hole, 4.5, "reixa" if i == 0 else "", 0.3 * (i % 2))
    # Arrambador de rajola, amb un tros on ja no n'hi ha.
    for a, b, z in ((-2.72, -1.98, 1.35), (-0.32, 0.55, 1.35), (0.55, 1.95, 0.86), (1.95, 2.72, 1.35)):
        f("s", (a + b) / 2, 4.49, z / 2, b - a, 0.07, z, "MAT_KcTileBlue", 0.006)
    moulding("s", x0 - 0.02, x1 + 0.02, 4.5, 2.92, STRING)
    moulding("s", x0 - 0.02, x1 + 0.02, 4.5, 9.45, STRING)
    # Tornapuntes del ràfec.
    for i in range(7):
        f("s", -2.5 + i * 5.0 / 6, 4.72, h - 0.24, 0.10, 0.50, 0.14, TIMBER, 0.01)
    # Nínxol de rajola amb una làmpada d'oli i la politja del carener.
    f("s", 0.05, 4.53, 2.25, 0.46, 0.06, 0.62, "MAT_KcTileCream", 0.01)
    f("s", 0.05, 4.62, 2.60, 0.62, 0.26, 0.05, ROOF, 0.01)
    f("s", 0.05, 4.61, 1.90, 0.52, 0.18, 0.05, STONE, 0.01)
    downpipe("s", 2.55, 4.55, h - 0.35)
    aircon("s", 0.0, 4.5, 9.05)
    chimney(P, -1.4, 2.2, h + 0.4, h + 2.6, WALL, 0.55)
    antenna(1.3, 1.0, h + 1.0, 2.6, 4)
    for x in (-2.0, 1.7):
        pot(x, -4.86, 3.45, 0.12)


@asset("KC_PalacioBarroco", "Palauet barroc amb portada, escut", "edifici", "casco", budget=22000)
def palacio_barroco():
    x0, x1, y0, y1, h = -8.5, 8.5, -5.5, 5.5, 9.6
    us = (-6.6, -3.9, 3.9, 6.6)
    low = [(u, 1.95, 1.25, 1.7) for u in us]
    high = [(u, 6.05, 1.3, 2.5) for u in us]
    gate = (0.0, 1.95, 2.3, 3.9)
    hall = (0.0, 6.3, 1.7, 3.0)
    eyes = [(u, 8.6, 0.7, 0.5) for u in us]
    side = [(u, z, 1.05, 1.5) for z in (2.0, 5.9) for u in (-2.6, 2.6)]
    body(x0, x1, y0, y1, h, {"s": low + high + eyes + [gate, hall], "e": side, "w": side, "n": [(u, z, 1.0, 1.4) for z in (2.0, 5.9) for u in (-5.4, 0, 5.4)]}, bevel=0.0)
    hipped(x0, x1, y0, y1, h + 0.22, 2.3, 0.55, 2)
    # Portada: columnes sobre pedestals, arc, balcó i segon cos amb escut.
    arched("s", 0, 2.75, 2.3, 5.08, 5.5)
    archivolt("s", 0, 2.75, 2.3, 5.5, 0.30, 0.14)
    for s in (-1, 1):
        f("s", s * 1.31, 5.48, 1.34, 0.30, 0.20, 2.67, STONE, 0.02)
        f("s", s * 2.05, 5.92, 0.52, 0.78, 0.90, 1.04, STONE, 0.025)
        column(s * 2.05, -5.98, 1.04, 4.05, 0.24, segs=12)
        f("s", s * 2.05, 5.52, 2.6, 0.62, 0.12, 3.1, STONE, 0.02)
        pilaster("s", s * 1.5, 5.5, 4.72, 8.05, 0.40)
        volute("s", s * 2.05, 5.5, 5.35, 0.48, s, depth=0.16)
    leaf("s", 0, 5.20, 0.0, 2.28, 2.72, JOINERY)
    f("s", 0, 5.17, 1.95, 2.28, 0.04, 3.88, DARK, 0.0)
    f("s", 0, 5.24, 2.76, 2.28, 0.10, 0.12, JOINERY, 0.01)
    for i in range(1, 6):
        a = pi * i / 6
        add(bar3(place("s", 0, 5.24, 2.8), place("s", 1.1 * cos(a), 5.24, 2.8 + 1.1 * sin(a)), 0.03, 0.03, IRON, 0.0))
    anchor("door", (0, -5.5, 0), 0, 2.3, 2.7)
    f("s", 0, 5.86, 4.22, 5.1, 0.86, 0.34, STONE, 0.02)
    f("s", 0, 5.94, 4.45, 5.4, 1.06, 0.14, STONE, 0.025)
    f("s", 0, 5.98, 4.59, 5.6, 1.16, 0.12, STONE, 0.025)
    solid((5.4, 1.0, 1.5), (0, -6.0, 4.9))
    for a, b in (((-2.7, 6.48), (2.7, 6.48)), ((-2.7, 6.48), (-2.7, 5.55)), ((2.7, 6.48), (2.7, 5.55))):
        railing(P, (a[0], -a[1]), (b[0], -b[1]), 4.68, IRON, 0.98, 0.17, 2.7)
    opening("s", hall, 5.5, "", 0.0, 2, 4, sill=None)
    pediment("s", 0, 5.62, 8.12, 3.9, 1.05, broken=0.42)
    shield("s", 0, 5.62, 9.0, 0.95)
    # Finestres: reixes de panxa a baix i frontons alternats a dalt.
    for i, u in enumerate(us):
        opening("s", low[i], 5.5, "reixa", surround=STONE)
        opening("s", high[i], 5.5, "porticons" if i == 2 else "", (0.0, 0.55, 0.0, 0.25)[i], 2, 3, (True, False), surround=STONE)
        balco("s", u, 5.5, 4.72, 1.95, 0.50, gap=0.2)
        pediment("s", u, 5.52, 7.60, 1.85, 0.42, curved=i in (1, 2))
        f("s", u, 5.36, 8.6, 0.68, 0.06, 0.48, DARK, 0.0)
        for s in (-1, 1):
            f("s", u + s * 0.2, 5.44, 8.6, 0.03, 0.03, 0.5, IRON, 0.0)
    for face in "ew":
        for i, hole in enumerate(side):
            opening(face, hole, 8.5, "reixa" if i < 2 else "", 0.5 * (i == 3))
    for i, hole in enumerate([(u, z, 1.0, 1.4) for z in (2.0, 5.9) for u in (-5.4, 0, 5.4)]):
        opening("n", hole, 5.5, "", 0.7 * (i == 4))
    cornice(x0, x1, y0, y1, h - 0.18, mat=STONE)
    for a, b in ((x0, -2.62), (2.62, x1)):
        moulding("s", a, b, 5.5, 4.05, STRING)
        f("s", (a + b) / 2, 5.47, 0.42, b - a + 0.04, 0.20, 0.84, STONE_DARK, 0.03)
    for face in "ew":
        f(face, 0, 8.47, 0.42, 11.0, 0.20, 0.84, STONE_DARK, 0.03)
    for s in (-1, 1):
        quoins("s", s * 8.5, 5.5, 0.9, h - 0.25, -s, h=0.52, w=0.72, narrow=0.46)
        wall_lamp("s", s * 3.0, 5.52, 3.55)
        downpipe("s", s * 7.75, 5.52, h - 0.3)
    chimney(P, -4.4, 2.6, h + 0.9, h + 3.2, WALL, 0.75)


@asset("KC_CasaMiradores", "Casa de cantonada amb xamfrà i miradors", "edifici", "casco", budget=16500)
def casa_miradores():
    """El xamfrà és a la cantonada davantera dreta (+X, -Y)."""
    a, c, h = 5.0, 2.7, 13.4
    plan = [(-a, -a), (a - c, -a), (a, -a + c), (a, a), (-a, a)]
    win = [(u, z, 1.05, 2.2) for z in (5.0, 8.3, 11.4) for u in (-3.4, -0.1)]
    shops = [(-3.3, 1.5, 2.3, 3.0), (0.2, 1.5, 2.3, 3.0)]
    east = [(u, z, 1.05, 2.2) for z in (5.0, 8.3, 11.4) for u in (0.1, 3.4)]
    add(wall("s", -a, a - c + 0.1, 0, h, a - 0.42, a, WALL, shops + win, None, 0.03))
    add(wall("e", -a + c - 0.1, a - 0.025, 0, h, a - 0.42, a, WALL, [(0.1, 1.5, 2.3, 3.0), (3.4, 1.8, 1.0, 1.5)] + east, None, 0.0))
    add(wall("n", -a, a, 0, h, a - 0.42, a, WALL, [(u, z, 0.95, 1.3) for z in (2.0, 5.2, 8.5, 11.6) for u in (-2.6, 2.4)], None, 0.0))
    add(wall("w", -a + 0.025, a - 0.025, 0, h, a - 0.42, a, WALL, (), None, 0.03))
    solid((2 * a, 2 * a - c, h), (0, c / 2, h / 2))
    solid((2 * a - c, c, h), (-c / 2, -a + c / 2, h / 2))
    solid((c * 1.36, c * 0.62, h), (a - c * 0.72, -a + c * 0.72, h / 2), 45)
    # Xamfrà: porta de botiga i torre de miradors.
    w = c * 1.4142
    with group((a - c / 2, -a + c / 2, 0), (0, 0, pi / 4)):
        add(wall("s", -w / 2 - 0.02, w / 2 + 0.02, 0, h, -0.42, 0.0, WALL, [(0, 1.45, 1.7, 2.9)] + [(0, 5.0 + 3.2 * i, 1.9, 2.3) for i in range(3)], None, 0.03))
        f("s", 0, -0.36, 1.45, 1.7, 0.03, 2.9, DARK, 0.0)
        leaf("s", 0, -0.28, 0, 1.68, 2.88)
        for s in (-1, 1):
            f("s", s * 0.97, 0.0, 1.5, 0.22, 0.16, 3.0, STONE, 0.02)
            for i in range(3):
                f("s", s * 0.6, -0.3, 5.0 + 3.2 * i, 1.1, 0.03, 2.28, DARK, 0.0)
        f("s", 0, 0.06, 3.12, 2.5, 0.30, 0.22, STONE, 0.02)
        mirador(0, 0.0, 3.95, 2.5, 3.2, 3)
    solid((2.3, 0.8, 10.2), (a - c / 2 + 0.28, -a + c / 2 - 0.28, 8.9), 45)
    anchor("door", (a - c / 2, -a + c / 2, 0), 45, 1.7, 2.9)
    shopfront("s", -3.3, a, 2.3, 3.0, closed=1.0, mat="MAT_KcMetalCream")
    shopfront("s", 0.2, a, 2.3, 3.0, closed=0.3, mat="MAT_KcMetalCream")
    shopfront("e", 0.1, a, 2.3, 3.0, closed=0.75, mat="MAT_KcMetalCream")
    opening("e", (3.4, 1.8, 1.0, 1.5), a, "reixa", surround=STONE)
    signboard("s", -3.3, a, 3.24, 2.3, 0.38, "SASTRERÍA", "MAT_KcSignRed")
    for i, hole in enumerate(win):
        opening("s", hole, a, "porticons" if i in (1, 4) else "", (0.4, 0, 0, 0.8, 0, 0.3)[i], 2, 3, (i == 1, True), surround=STONE)
        balco("s", hole[0], a, hole[1] - 1.12, 1.7, 0.45, gap=0.2)
    for i, hole in enumerate(east):
        opening("e", hole, a, "", (0, 0.5, 0.2, 0, 0.9, 0)[i], 2, 3, surround=STONE)
        balco("e", hole[0], a, hole[1] - 1.12, 1.7, 0.45, gap=0.2)
    for z in (2.0, 5.2, 8.5, 11.6):
        for u in (-2.6, 2.4):
            opening("n", (u, z, 0.95, 1.3), a, "reixa" if z < 3 else "", 0.4 * (u > 0))
    sweep(plan, 3.48, closed_profile(STRING))
    sweep(plan, h - 0.15, closed_profile(CORNICE))
    # Ampit i terrat, que segueixen el xamfrà.
    add(prism_xy([(x * 0.99, y * 0.99) for x, y in plan], h - 0.1, h + 0.06, ASPHALT))
    sweep(plan, h + 0.1, [(-0.24, 0.0), (0.0, 0.0), (0.0, 0.85), (-0.24, 0.85)], WALL)
    sweep(plan, h + 0.945, [(-0.30, 0.0), (0.06, 0.0), (0.06, 0.09), (-0.30, 0.09)])
    # Templet del xamfrà.
    with group((a - c / 2 - 0.5, -a + c / 2 + 0.5, h + 0.06), (0, 0, pi / 4)):
        for sx in (-1, 1):
            for sy in (-1, 1):
                f("s", sx * 0.75, sy * 0.6, 1.0, 0.24, 0.24, 2.0, WALL, 0.02)
        f("s", 0, 0, 2.08, 2.1, 1.8, 0.20, STONE, 0.03)
        add(loft([[(s * 1.0 * k, t * 0.85 * k, 2.18 + b) for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for k, b in ((1, 0), (0.92, 0.25), (0.66, 0.55), (0.3, 0.8), (0.08, 1.1))], "Cupula", "MAT_KcTileBlue"))
        cyl(0.02, 0.9, (0, 0, 3.6), IRON, segs=6)
    downpipe("s", -4.75, a + 0.02, h - 0.3)
    water_tank(-2.6, 2.6, h + 0.06)


@asset("KC_CasaSoportales", "Casa sobre porxos transitables", "edifici", "casco", budget=17000)
def casa_soportales():
    """El porxo ocupa y = -6 … -3,2 i s'hi passa de banda a banda."""
    x0, x1, h = -5.6, 5.6, 10.2
    us, zs, w = (-3.62, 0.0, 3.62), 2.35, 2.75
    crown = 2.35 + 1.25
    add(wall("s", x0, x1, 0, 4.1, 5.48, 6.0, STONE, [arc_hole(u, zs, w, 1.25) for u in us], None, 0.03))
    for u in us:
        arched("s", u, zs, w, 5.48, 6.0, STONE, 1.25)
        archivolt("s", u, zs, w, 6.0, 0.24, 0.08, STONE_DARK, 1.25)
    for face in "ew":
        add(wall(face, -5.98, -3.2, 0, 4.1, 5.08, 5.6, STONE, [arc_hole(-4.42, zs, 1.8, 0.95)], None, 0.03))
        arched(face, -4.42, zs, 1.8, 5.08, 5.6, STONE, 0.95)
    for u in (-5.3, -1.81, 1.81, 5.3):
        ww = 0.6 if abs(u) > 3 else 0.87
        solid((ww, 0.55, 4.1), (u, -5.74, 2.05))
        f("s", u, 5.76, 0.30, ww + 0.16, 0.66, 0.60, STONE_DARK, 0.03)
    # Planta baixa retirada, amb botigues sota el porxo.
    ground = [(-3.5, 1.5, 2.4, 2.9), (0.0, 1.3, 1.2, 2.6), (3.5, 1.5, 2.4, 2.9)]
    back = [(u, z, 1.0, 1.3) for z in (1.9, 5.7, 8.6) for u in (-3.4, 0, 3.4)]
    add(wall("s", x0 + 0.05, x1 - 0.05, 0, 4.1, 2.8, 3.2, WALL, ground, None, 0.03))
    solid((11.2, 8.7, 4.1), (0, 1.15, 2.05))
    shopfront("s", -3.5, 3.2, 2.4, 2.9, closed=0.6, mat="MAT_KcMetalBlue")
    shopfront("s", 3.5, 3.2, 2.4, 2.9, closed=1.0, mat="MAT_KcMetalBlue")
    doorway("s", 0, 3.2, 1.2, 2.6)
    add(L.box((11.1, 2.9, 0.12), (0, -4.6, 4.05), mat_name="MAT_KcPlanks", bevel=0.0))
    for i in range(9):
        add(L.box((0.18, 2.6, 0.24), (-4.8 + i * 1.2, -4.4, 3.88), mat_name=TIMBER, bevel=0.02, segs=1))
    # Cos alt sobre els porxos.
    up = [(u, z, 1.15, zh) for z, zh in ((5.55, 2.2), (8.6, 1.5)) for u in (-3.62, 0, 3.62)]
    side = [(u, z, 1.0, 1.4) for z in (5.6, 8.6) for u in (-3.6, 0.2, 3.4)]
    top, yr = gable_x(P, x0, x1, -6.0, 5.5, h + 0.1, 2.1, WALL, over=0.55, courses=4)
    body(x0, x1, -6.0, 5.5, h, {"s": up, "e": side, "w": side, "n": back[3:]}, {"w": (top(h), (yr,)), "e": (top(h), (yr,))}, z0=4.1, bevel=0.0)
    for face, holes in (("n", back[:3]), ("e", [(1.0, 1.8, 1.0, 1.4)]), ("w", [(1.0, 1.8, 1.0, 1.4)])):
        u0, u1 = (x0, x1) if face == "n" else (-3.2, 5.475)
        o = 5.5 if face == "n" else 5.6
        add(wall(face, u0, u1, 0, 4.1, o - 0.42, o, WALL, holes, None, 0.03))
        for hole in holes:
            opening(face, hole, o, "reixa")
    for i, hole in enumerate(up):
        opening("s", hole, 6.0, "porticons" if i in (0, 4) else "", (0, 0.35, 0, 0.7, 0, 0)[i], 2, 3 if i < 3 else 2, (True, i == 0), surround=STONE)
    balco("s", 0, 6.0, 4.42, 10.4, 0.62, gap=0.2, solid_=False)
    solid((10.4, 0.62, 1.2), (0, -6.31, 4.85))
    for face in "ew":
        for i, hole in enumerate(side):
            opening(face, hole, 5.6, "", 0.5 * (i % 3 == 1))
    for i, hole in enumerate(back[3:]):
        opening("n", hole, 5.5, "", 0.3 * (i % 2))
    moulding("s", x0 - 0.02, x1 + 0.02, 6.0, 7.05, STRING)
    cornice(x0, x1, -6.0, 5.5, 4.0, "new", STRING)
    chimney(P, 3.6, 2.2, h + 0.7, h + 2.9, WALL)
    downpipe("s", -5.4, 6.02, h - 0.3, 4.2)
    with group((-1.81, -5.48, 3.05), (0, 0, pi)):
        wall_lamp("s", 0, 0, 0)
    kit_lib._anchors.pop()
    anchor("light", (-1.81, -5.06, 2.6))
    for x in (-4.6, -2.2, 3.0):
        pot(x, -6.4, 4.42, 0.13)



@asset("KC_Convento", "Convent amb torre mirador de gelosies", "edifici", "casco", budget=17000)
def convento():
    """Cos llarg gairebé cec; la torre és a l'esquerra (-X)."""
    x0, x1, y0, y1, h, tx, th = -8.0, 8.0, -3.4, 3.4, 6.6, -4.2, 11.6
    top, yr = gable_x(P, tx - 0.1, x1, y0, y1, h + 0.1, 1.5, WALL, over=0.45, courses=3)
    low = [(-1.2, 1.35, 1.7, 2.7)]
    grid = [(u, 5.0, 0.9, 1.0) for u in (-2.9, 0.6, 3.0, 5.4, 7.0)]
    body(tx, x1, y0, y1, h, {"s": low + grid, "e": [(0, 4.8, 0.9, 1.2)], "n": [(u, z, 0.8, 1.0) for z in (1.9, 5.0) for u in (-1.5, 2.2, 5.6)]},
         {"e": (top(h), (yr,))}, faces="sne", t=0.6, bevel=0.0)
    # Portal de pedra amb nínxol i sant.
    doorway("s", -1.2, 3.4, 1.7, 2.7, depth=0.42, style="taulons")
    for s in (-1, 1):
        pilaster("s", -1.2 + s * 1.38, 3.4, 0.0, 3.3, 0.34, 0.14)
    f("s", -1.2, 3.52, 3.42, 3.5, 0.36, 0.22, STONE, 0.02)
    add(flat("s", [(-1.85, 3.5), (-0.55, 3.5), (-0.55, 4.85)] + [(-1.2 + 0.65 * cos(pi * i / 8), 4.85 + 0.6 * sin(pi * i / 8)) for i in range(1, 8)] + [(-1.85, 4.85)], 3.36, 3.46, STONE_DARK))
    archivolt("s", -1.2, 4.75, 1.1, 3.42, 0.20, 0.20, n=10, imposts=False)
    for s in (-1, 1):
        f("s", -1.2 + s * 0.66, 3.50, 4.14, 0.20, 0.24, 1.25, STONE, 0.02)
    robed((-1.2, -3.66, 3.53), 0, 0.66, STONE, 900)
    for hole in grid:
        lattice("s", hole, 3.4)
        f("s", hole[0], 3.42, 4.45, 1.2, 0.20, 0.08, STONE, 0.012)
    opening("e", (0, 4.8, 0.9, 1.2), 8.0, "reixa")
    for i, u in enumerate((-1.5, 2.2, 5.6)):
        opening("n", (u, 1.9, 0.8, 1.0), 3.4, "reixa")
        opening("n", (u, 5.0, 0.8, 1.0), 3.4, "", 0.5 * (i == 1))
    for face, a, b in (("s", tx + 0.02, -2.75), ("s", 0.35, x1 + 0.02), ("e", -3.42, 3.42), ("n", tx, x1 + 0.02)):
        f(face, (a + b) / 2, (8.0 if face == "e" else 3.4) - 0.02, 0.45, b - a, 0.18, 0.9, STONE_DARK, 0.03)
    for u in (2.0, 5.9):
        add(loft([[place("s", u + d, a, z) for a, z in ((3.35, 0), (4.35, 0), (4.15, 0.9), (3.62, 4.0), (3.35, 4.3))] for d in (-0.38, 0.38)], "Contrafort", WALL))
        solid((0.76, 0.8, 4.0), (u, -3.8, 2.0))
    # Torre.
    with_ = [(u, 9.9, 1.05, 1.9) for u in (-6.95, -5.25)]
    side = [(u, 9.9, 1.05, 1.9) for u in (-0.95, 0.95)]
    y2, y3 = -3.8, 0.2
    body(x0, tx, y2, y3, th, {"s": with_ + [(-6.1, 2.2, 0.9, 1.3), (-6.1, 5.4, 0.8, 1.1)], "e": [(u - 1.8, *r) for u, *r in side],
                              "w": [(u - 1.8, *r) for u, *r in side], "n": with_}, t=0.5, bevel=0.0)
    add(wall("w", 0.2, 3.38, 0, h, 7.4, 8.0, WALL, [(1.8, 4.6, 0.8, 1.0)], None, 0.03))
    add(wall("n", x0 + 0.02, tx, 0, h, 2.8, 3.4, WALL, (), None, 0.03))
    solid((3.8, 3.2, h), (-6.1, 1.8, h / 2))
    add(L.box((3.7, 3.1, 0.2), (-6.1, 1.8, h - 0.05), mat_name=ASPHALT, bevel=0.0))
    opening("w", (1.8, 4.6, 0.8, 1.0), 8.0, "reixa")
    opening("s", (-6.1, 2.2, 0.9, 1.3), 3.8, "reixa", surround=STONE)
    opening("s", (-6.1, 5.4, 0.8, 1.1), 3.8)
    for hole in with_:
        lattice("s", hole, 3.8)
        lattice("n", hole, 0.2)
    for u, *r in side:
        lattice("e", (u - 1.8, *r), 4.2 * -1)
        lattice("w", (u - 1.8, *r), 8.0)
    cornice(x0, tx, y2, y3, 8.5, profile=STRING)
    cornice(x0, tx, y2, y3, th - 0.2)
    hipped(x0, tx, y2, y3, th + 0.09, 1.5, 0.5, 3)
    ball(0.13, (-6.1, -1.8, th + 1.85), STONE)
    cyl(0.018, 1.0, (-6.1, -1.8, th + 2.4), IRON, segs=6)
    f("s", -6.1, 1.8, th + 2.65, 0.5, 0.03, 0.03, IRON, 0.0)
    wall_lamp("s", 0.75, 3.42, 2.9)
    downpipe("s", 7.6, 3.42, h - 0.3, 0.9)
