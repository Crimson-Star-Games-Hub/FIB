"""Les obres aturades de l'Ensanche: estructures, torre a mitges, grua, material d'obra i
un bloc que s'ha plegat planta sobre planta."""
from city_parts import *  # noqa: F401,F403
from kit_ensanche import BOARD, BRICK, FRAME, SHEET, STAINED, rail, ramp, shaft, slab

PLANK, YELLOW = "MAT_KcPlanksGrey", "MAT_KcMetalYellow"


def rebar(x, y, z, r=0.14, h=1.0, seed=0):
    """Esperes d'un pilar: quatre rodons rovellats, algun de doblegat, i un estrep."""
    rng = Random(seed)
    for sx in (-1, 1):
        for sy in (-1, 1):
            a, hh = (x + sx * r, y + sy * r, z - 0.1), h * rng.uniform(0.7, 1.05)
            if rng.random() < 0.3:
                add(tube([a, (a[0], a[1], z + hh * 0.45), (a[0] + rng.uniform(-0.5, 0.5), a[1] + rng.uniform(-0.5, 0.5), z + hh * 0.8)], 0.014, RUST, 3, 5))
            else:
                add(bar3(a, (a[0] + rng.uniform(-0.05, 0.05), a[1] + rng.uniform(-0.05, 0.05), z + hh), 0.022, 0.022, RUST, 0.0))
    for d in (-1, 1):
        add(bar3((x - r - 0.02, y + d * r, z + h * 0.3), (x + r + 0.02, y + d * r, z + h * 0.3), 0.014, 0.014, RUST, 0.0))
        add(bar3((x + d * r, y - r - 0.02, z + h * 0.3), (x + d * r, y + r + 0.02, z + h * 0.3), 0.014, 0.014, RUST, 0.0))


def pillar(x, y, z0, z1, a=0.36, collide=True, mat=CONCRETE):
    box((a, a, z1 - z0), (x, y, (z0 + z1) / 2), mat, 0.025, segs=1)
    if collide:
        solid((a, a, z1 - z0), (x, y, (z0 + z1) / 2))


def deck(x0, x1, y0, y1, z, hole=None, t=0.26, mat=BOARD):
    """Forjat amb un forat d'escala opcional (hx0, hx1, hy0, hy1)."""
    parts = [(x0, x1, y0, y1)]
    if hole:
        a, b, c, d = hole
        parts = [q for q in ((x0, a, y0, y1), (b, x1, y0, y1), (a, b, y0, c), (a, b, d, y1)) if q[1] - q[0] > 0.05 and q[3] - q[2] > 0.05]
    for a, b, c, d in parts:
        slab(a, b, c, d, z - t, z, mat, 0.0)
        solid((b - a, d - c, t), ((a + b) / 2, (c + d) / 2, z - t / 2))


def prop(x, y, z0, z1, lean=0.0):
    """Puntal telescòpic."""
    m = z0 + (z1 - z0) * 0.55
    add(bar3((x, y, z0), (x + lean * 0.55, y, m), 0.06, 0.06, YELLOW, 0.0))
    add(bar3((x + lean * 0.55, y, m - 0.1), (x + lean, y, z1), 0.042, 0.042, RUST, 0.0))
    box((0.16, 0.16, 0.012), (x, y, z0 + 0.006), RUST, 0.0)
    box((0.16, 0.16, 0.012), (x + lean, y, z1 - 0.004), RUST, 0.0)


def bricks(x, y, z, nx=4, ny=2, nz=4, seed=0, mat="MAT_KcBrickIndustrial"):
    """Palet de totxos: el munt és un bloc amb la filera de dalt desfeta."""
    rng = Random(seed)
    for d in (-0.4, 0.0, 0.4):
        box((1.1, 0.10, 0.10), (x, y + d, z + 0.05), PLANK, 0.0)
    box((1.15, 1.0, 0.03), (x, y, z + 0.115), PLANK, 0.0)
    box((1.0, 0.9, nz * 0.15), (x, y, z + 0.13 + nz * 0.075), mat, 0.012, segs=1)
    for i in range(nx):
        if rng.random() < 0.7:
            box((0.22, 0.42, 0.14), (x - 0.38 + i * 0.25, y + rng.choice((-0.22, 0.22)), z + 0.20 + nz * 0.15), mat, 0.008, (0, 0, rng.uniform(-0.12, 0.12)), 1)
    solid((1.1, 1.0, 0.2 + nz * 0.15), (x, y, z + 0.1 + nz * 0.075))


def stairs(x0, x1, y0, y1, levels):
    """Trams rectes sempre en el mateix sentit, un per planta."""
    for a, b in zip(levels, levels[1:]):
        ramp(x0, x1, y0, y1, a, b, BOARD, 0.2, treads=16)


@asset("KC_EstructuraHormigon", "Estructura de formigó de quatre plantes", "edifici", "ensanche")
def estructura_hormigon():
    """Pilars, forjats i escala: s'hi pot pujar fins a dalt. L'últim forjat encara està apuntalat."""
    xs, ys, fl = (-6.6, -2.2, 2.2, 6.6), (-4.4, 0.0, 4.4), 3.1
    lv = [0.0, fl, 2 * fl, 3 * fl, 4 * fl]
    hole = (2.6, 3.9, -3.2, 1.6)
    slab(-7.2, 7.2, -5.0, 5.0, -0.12, 0.0, STAINED, 0.0)
    for k in range(4):
        last = k == 3
        for i, x in enumerate(xs):
            for j, y in enumerate(ys):
                if last and i > 2:
                    continue
                pillar(x, y, lv[k] - 0.02, lv[k + 1] - 0.2)
        if last:
            deck(-7.1, 2.35, -4.9, 4.9, lv[4])
        else:
            deck(-7.1, 7.1, -4.9, 4.9, lv[k + 1], hole)
        for y in ys:
            slab(-7.0, 2.3 if last else 7.0, y - 0.15, y + 0.15, lv[k + 1] - 0.46, lv[k + 1] - 0.24, BOARD, 0.0) if y else [slab(a, b, -0.15, 0.15, lv[k + 1] - 0.46, lv[k + 1] - 0.24, BOARD, 0.0) for a, b in (((-7.0, 2.3),) if last else ((-7.0, 2.58), (3.92, 7.0)))]
    stairs(2.65, 3.85, -3.2, 1.6, lv[:4])
    for i, x in enumerate(xs):
        for j, y in enumerate(ys):
            if i < 3:
                rebar(x, y, lv[4], 0.12, 1.1, i * 7 + j)
            else:
                rebar(x, y, lv[3], 0.12, 1.4, i * 7 + j)
    rng = Random(4)
    for i in range(7):  # rodons que surten del cantell del forjat tallat
        y = -4.5 + i * 1.45 + rng.uniform(-0.2, 0.2)
        add(tube([(2.2, y, lv[4] - 0.12), (2.8, y, lv[4] - 0.14), (3.1 + rng.uniform(0, 0.4), y + rng.uniform(-0.1, 0.1), lv[4] - rng.uniform(0.2, 0.6))], 0.013, RUST, 2, 5))
    for x in (-5.4, -3.4, -1.0, 1.0):
        for y in (-3.0, -1.4, 1.4, 3.0):
            if rng.random() < 0.8:
                prop(x + rng.uniform(-0.1, 0.1), y, lv[3], lv[4] - 0.30, rng.uniform(-0.05, 0.05))
    for y in (-3.0, 1.4):
        box((8.6, 0.16, 0.05), (-2.4, y, lv[4] - 0.284), PLANK, 0.0)
    # Encofrat del cantell, que ningú no va treure
    for u, w in ((-5.0, 3.6), (-1.2, 3.2)):
        f("s", u, 4.915, lv[4] - 0.06, w, 0.04, 0.56, PLANK, 0.0)
        for d in (-0.4, 0.0, 0.4):
            f("s", u + d * w, 4.965, lv[4] - 0.06, 0.08, 0.07, 0.62, TIMBER, 0.0)
    bricks(-4.6, 2.2, lv[1], seed=1)
    bricks(-3.2, 2.4, lv[1], nz=2, seed=2)
    bricks(5.2, 2.9, 0.0, nz=5, seed=3)
    for k, (a, b) in ((1, ((-6.9, -4.75), (-2.0, -4.75))), (2, ((-6.9, -4.75), (6.9, -4.75)))):
        rail(a, b, lv[k], 0.95, RUST, (0.5,), 2.4)
    debris(5.0, -3.2, 1.0, 0.28, 5, 8)
    anchor("climb", (3.25, -3.6, 0.0))
    anchor("npc", (-3.5, 0.8, lv[2]))


@asset("KC_ObraTapiada", "Edifici a mig fer, tancat amb totxo i habitat", "edifici", "ensanche")
def obra_tapiada():
    """Tres plantes: la meitat tancada amb totxo i lones, l'altra encara a l'aire."""
    xs, ys, fl = (-5.4, -1.8, 1.8, 5.4), (-3.9, 0.0, 3.9), 3.0
    lv = [0.0, fl, 2 * fl, 3 * fl]
    slab(-5.9, 5.9, -4.4, 4.4, -0.12, 0.0, STAINED, 0.0)
    for k in range(3):
        for x in xs:
            for y in ys:
                pillar(x, y, lv[k] - 0.02, lv[k + 1] - 0.2, 0.34)
        deck(-5.8, 5.8, -4.3, 4.3, lv[k + 1], (2.3, 3.5, -2.6, 1.9) if k < 2 else None)
        for y in ys:
            for a, b in ((-5.7, 5.7),) if y or k == 2 else ((-5.7, 2.28), (3.52, 5.7)):
                slab(a, b, y - 0.14, y + 0.14, lv[k + 1] - 0.44, lv[k + 1] - 0.24, BOARD, 0.0)
    stairs(2.32, 3.48, -2.6, 1.9, lv[:3])
    for i, x in enumerate(xs):
        for j, y in enumerate(ys):
            rebar(x, y, lv[3], 0.11, 0.9, i * 5 + j)
    # Tancaments: (cara, centre, amplada, planta, forat, material)
    hs, hw = 2.54, 3.24
    fills = [("s", -3.6, 0, "porta", BRICK), ("s", 0.0, 0, "finestra", "MAT_KcBrickSooty"), ("s", -3.6, 1, "finestra", BRICK), ("s", 0.0, 1, "balco", BRICK),
             ("s", -3.6, 2, "finestra", "MAT_KcBrickIndustrial"), ("s", 3.6, 1, "mitja", BRICK), ("n", -3.6, 0, "", BRICK), ("n", 0.0, 0, "finestra", BRICK),
             ("n", -3.6, 1, "finestra", BRICK), ("n", 0.0, 1, "", "MAT_KcBrickSooty"), ("n", -3.6, 2, "finestra", BRICK), ("n", 0.0, 2, "mitja", BRICK), ("n", 3.6, 0, "mitja", BRICK)]
    for face, u, k, kind, mat in fills:
        z, o = lv[k], 3.98
        if kind == "mitja":
            fn, marks = jag(int(u * 10) + k, 0.0, 0.9, u - hw / 2, u + hw / 2, 0.4)
            add(wall(face, u - hw / 2, u + hw / 2, z, z + 0.9, o - 0.14, o, mat, (), fn, 0.0, marks))
            solid((hw, 0.14, 1.2), tuple(place(face, u, o - 0.07, z + 0.6)))
            continue
        hole = {"porta": (u + 0.5, z + 1.1, 1.0, 2.2), "finestra": (u - 0.2, z + 1.5, 1.3, 1.1), "balco": (u, z + 1.15, 1.5, 2.3)}.get(kind)
        add(wall(face, u - hw / 2, u + hw / 2, z, z + hs, o - 0.14, o, mat, [hole] if hole else (), None, 0.0))
        if kind == "porta":
            f(face, hole[0], o - 0.07, z + 2.275, 1.4, 0.18, 0.16, CONCRETE, 0.0)
            solid((1.62, 0.14, hs), tuple(place(face, u - 0.81, o - 0.07, z + hs / 2)))
            solid((0.62, 0.14, hs), tuple(place(face, u + 1.31, o - 0.07, z + hs / 2)))
            leaf(face, hole[0], o - 0.10, z, 0.98, 2.18, PAINT, "xapa")
            anchor("door", tuple(place(face, hole[0], o, z)), 0, 1.0, 2.2)
        else:
            solid((hw, 0.14, hs), tuple(place(face, u, o - 0.07, z + hs / 2)))
        if kind == "finestra":
            f(face, hole[0], o - 0.07, z + 2.13, 1.6, 0.18, 0.14, CONCRETE, 0.0)
            window(P, face, *hole, o - 0.08, "MAT_GlassDirty", JOINERY, 2, 1, None, 0.0)
    for face, o in (("w", 5.48),):
        for k in range(3):
            for u in (-1.95, 1.95):
                hole = [(u, lv[k] + 1.6, 1.0, 1.0)] if (k + (u > 0)) % 2 else []
                add(wall(face, u - 1.77, u + 1.77, lv[k], lv[k] + 2.74, o - 0.14, o, BRICK, hole, None, 0.0))
                solid((0.14, 3.54, 2.74), tuple(place(face, u, o - 0.07, lv[k] + 1.37)))
                for h_ in hole:
                    window(P, face, *h_, o - 0.08, "MAT_GlassDirty", JOINERY, 1, 1, None, 0.6)
    # Lones a les obertures que falten, lligades al forjat i al pilar
    for u, k, mat, w in ((0.0, 2, CLOTH, 3.2), (3.6, 1, "MAT_KcTarpOrange", 1.7)):
        z1 = lv[k + 1] - 0.42
        sheet(lambda a, b: (u + (0.5 - a) * w * (1 - 0.10 * b), -4.03 - 0.10 * sin(a * 11) * b - 0.05 * b, z1 - (1.6 + 0.35 * sin(a * 5)) * b), 14, 5, 0.012, mat)
        f("s", u, 4.03, z1, w + 0.1, 0.07, 0.07, TIMBER, 0.0)
    corrugated(3.2, 1.5, (3.6, -4.06, lv[2] + 0.72), SHEET, pitch=0.16, amp=0.02, bend=0.03, seed=3)
    for x in (2.15, 5.05):
        box((0.08, 0.06, 1.6), (x, -4.02, lv[2] + 0.75), TIMBER, 0.0)
    solid((3.2, 0.1, 1.5), (3.6, -4.05, lv[2] + 0.75))
    f("s", 0.0, 4.75, lv[1] - 0.07, 2.4, 0.95, 0.12, CONCRETE, 0.0)
    railing(P, (-1.15, -5.15), (1.15, -5.15), lv[1], IRON, 0.95, 0.13)
    for s in (-1, 1):
        railing(P, (s * 1.15, -4.35), (s * 1.15, -5.15), lv[1], IRON, 0.95, 0.13)
    solid((2.4, 0.95, 0.12), (0, -4.75, lv[1] - 0.07))
    solid((2.4, 0.06, 0.95), (0, -5.15, lv[1] + 0.48))
    water_tank(-3.6, 1.6, lv[3])
    pipe([(-4.6, 4.0, 0.2), (-4.6, 4.0, lv[3] + 0.5), (-4.6, 3.6, lv[3] + 1.0)], 0.05, ZINC, segs=6)
    pipe([(-0.9, -3.95, lv[1] + 2.0), (-0.9, -4.5, lv[1] + 2.0), (-0.9, -4.5, lv[1] + 2.9)], 0.06, SHEET, segs=8)
    anchor("smoke", (-0.9, -4.5, lv[1] + 3.0))
    antenna(-4.8, -3.0, lv[3], 2.4, 3)
    bricks(4.6, 3.0, lv[1], nz=3, seed=4)
    bricks(4.4, 3.0, 0.0, nz=5, seed=6)
    pot(-0.9, -4.9, lv[1], 0.13, True, 2)
    anchor("npc", (0.6, 1.0, lv[1]))


@asset("KC_TorreInacabada", "Torre a mitges amb el nucli a la vista", "edifici", "ensanche", budget=18000)
def torre_inacabada():
    """El nucli d'ascensors va anar per davant dels forjats i hi va quedar."""
    fl, n, core = 3.2, 6, 9
    xs, ys = (-6.4, -2.6, 2.6, 6.4), (-6.4, -2.6, 2.6, 6.4)
    top = core * fl
    doors = [(0.0, k * fl + 1.1, 1.3, 2.2) for k in range(core - 1)]
    shaft(-2.4, 2.4, -2.4, 2.4, [k * fl for k in range(core + 1)], {"s": doors, "n": doors[::2]}, collide=False)
    solid((4.8, 4.5, top), (0, 0.15, top / 2))
    f("s", 0, 2.09, top / 2, 2.2, 0.03, top - 0.6, DARK, 0.0)
    f("n", 0, 2.09, top / 2, 2.2, 0.03, top - 0.6, DARK, 0.0)
    for k in range(core):  # junta de cada tongada i forats dels ancoratges
        for face in "snew":
            f(face, 0, 2.40, k * fl + 3.04, 4.86 if face in "sn" else 4.78, 0.05, 0.08, STAINED, 0.0)
    slab(-7.0, 7.0, -7.0, 7.0, -0.12, 0.0, STAINED, 0.0)
    rng = Random(9)
    for k in range(n):
        z = (k + 1) * fl
        cut = 7.0 if k < 4 else (2.9 if k == 4 else -2.45)
        for a, b, c, d in ((-7.0, -2.42, -7.0, 7.0), (2.42, cut, -7.0, 7.0), (-2.42, 2.42, -7.0, -2.42), (-2.42, 2.42, 2.42, 7.0)):
            b = min(b, cut)
            if b - a > 0.2:
                slab(a, b, c, d, z - 0.26, z, BOARD, 0.0)
                solid((b - a, d - c, 0.26), ((a + b) / 2, (c + d) / 2, z - 0.13))
        for x in xs:
            for y in ys:
                if abs(x) < 3 and abs(y) < 3 or x > cut + 0.1:
                    continue
                pillar(x, y, z - fl - 0.02, z - 0.2, 0.40, collide=abs(x) > 5 or abs(y) > 5)
        if k in (1, 2, 3):
            for y in (-6.85, 6.85):
                if rng.random() < 0.7:
                    rail((-6.8, y), (rng.choice((0.0, 6.8)), y), z, 0.95, RUST, (0.5,), 2.6)
    for x in xs:
        for y in ys:
            if abs(x) < 3 and abs(y) < 3:
                continue
            z = n * fl if x < -2.45 else (5 * fl if x < 2.9 else 4 * fl)
            rebar(x, y, z, 0.13, 1.2, int(x * 3 + y * 11) % 97)
    for i in range(13):  # esperes del nucli
        for x, y in ((-2.25 + i * 0.375, -2.25), (-2.25 + i * 0.375, 2.25)):
            add(bar3((x, y, top - 0.1), (x + rng.uniform(-0.08, 0.08), y + rng.uniform(-0.08, 0.08), top + rng.uniform(0.6, 1.2)), 0.022, 0.022, RUST, 0.0))
    for i in range(9):  # rodons dels cantells tallats
        y = -6.4 + i * 1.6
        for x, z in ((2.9, 5 * fl), (-2.45, 6 * fl)):
            if x > 0 or abs(y) > 2.6:
                add(tube([(x - 0.1, y, z - 0.12), (x + 0.4, y, z - 0.14), (x + rng.uniform(0.6, 0.9), y + 0.1, z - rng.uniform(0.25, 0.6))], 0.013, RUST, 2, 5))
    # Encofrat enfilador encara penjat del nucli
    for face in "se":
        f(face, 0, 2.47, top - 1.1, 4.5, 0.10, 2.2, "MAT_Plywood", 0.0)
        for d in (-1.8, -0.6, 0.6, 1.8):
            f(face, d, 2.56, top - 1.1, 0.12, 0.10, 2.5, YELLOW, 0.0)
        for z in (top - 1.9, top - 0.4):
            f(face, 0, 2.64, z, 4.7, 0.08, 0.12, YELLOW, 0.0)
        f(face, 0, 2.98, top - 2.30, 4.9, 0.90, 0.05, PLANK, 0.0)
        for d in (-1.8, 1.8):
            add(bar3(place(face, d, 3.35, top - 2.32), place(face, d, 2.42, top - 3.3), 0.07, 0.07, YELLOW, 0.0))
            add(bar3(place(face, d, 3.40, top - 2.35), place(face, d, 3.40, top - 1.3), 0.05, 0.05, YELLOW, 0.0))
        add(bar3(place(face, -2.3, 3.40, top - 1.32), place(face, 2.3, 3.40, top - 1.32), 0.05, 0.05, YELLOW, 0.0))
    # Xarxa de protecció esfilagarsada
    for a, b, k in ((-6.4, -2.6, 2), (2.6, 6.4, 3), (-2.6, 2.6, 4)):
        z = k * fl + 2.9
        sheet(lambda u, v: (b + (a - b) * u, -7.03 - 0.25 * sin(pi * v) - 0.06 * sin(u * 13), z - (2.6 + 0.8 * sin(u * 7 + k)) * v), 12, 5, 0.008, "MAT_KcTarpOrange" if k == 3 else "MAT_KcTarpGreen")
        box((b - a + 0.2, 0.05, 0.05), ((a + b) / 2, -7.03, z), RUST, 0.0)
        for x in (a, b):
            add(bar3((x, -7.03, z), (x, -6.5, z + 0.05), 0.04, 0.04, RUST, 0.0))
    bricks(-4.6, 4.4, 0.0, nz=5, seed=2)
    bricks(-4.6, -4.6, 2 * fl, nz=4, seed=8)
    debris(4.8, 4.6, 1.4, 0.4, 3, 12)
    ladder("w", -4.2, 6.98, 0.0, fl + 1.0, 0.5, YELLOW, False)
    anchor("climb", (-7.2, 4.2, 0))


def lattice(a, b, w0, w1, n, mat, chord=0.10, web=0.05, up=(0, 0, 1), tri=False):
    """Gelosia d'acer entre dos punts, de secció quadrada o triangular."""
    a, b, up = Vector(a), Vector(b), Vector(up)
    d = (b - a).normalized()
    side = d.cross(up).normalized()
    up = side.cross(d)
    shape = ((-0.5, 0.0), (0.5, 0.0), (0.0, 0.9)) if tri else ((-0.5, -0.5), (0.5, -0.5), (0.5, 0.5), (-0.5, 0.5))
    def at(i, t):
        w = w0 + (w1 - w0) * t
        return a.lerp(b, t) + side * shape[i][0] * w + up * shape[i][1] * w
    m = len(shape)
    for i in range(m):
        add(bar3(at(i, 0), at(i, 1), chord, chord, mat, 0.0))
        for k in range(n):
            p, q = (i, (i + 1) % m) if k % 2 else ((i + 1) % m, i)
            add(bar3(at(p, k / n), at(q, (k + 1) / n), web, web, mat, 0.0))
    for k in range(0, n + 1, 2):
        for i in range(m):
            add(bar3(at(i, k / n), at((i + 1) % m, k / n), web, web, mat, 0.0))


@asset("KC_GruaTorre", "Grua torre rovellada", "infra", "ensanche", budget=12000)
def grua_torre():
    """Ploma cap a +X, contraploma cap a -X. El ganxo penja a la meitat de la ploma."""
    h, y = 29.0, YELLOW
    box((4.4, 4.4, 0.5), (0, 0, 0.25), BOARD, 0.04)
    solid((4.4, 4.4, 0.5), (0, 0, 0.25))
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((1.0, 1.6, 0.75), (sx * 1.55, sy * 1.2, 0.87), "MAT_KcConcreteStained", 0.04)
            add(bar3((sx * 1.4, sy * 1.4, 0.9), (sx * 0.78, sy * 0.78, 4.2), 0.12, 0.12, y, 0.0))
    solid((4.1, 4.0, 1.25), (0, 0, 0.62))
    lattice((0, 0, 0.4), (0, 0, h), 1.6, 1.6, 18, y, 0.14, 0.065, (0, 1, 0))
    solid((1.75, 1.75, h), (0, 0, h / 2))
    ladder("e", 0.0, 0.42, 1.2, h - 0.6, 0.42, RUST, False)
    for z in (9.8, 19.4):
        box((1.45, 1.45, 0.05), (0, 0, z), RUST, 0.0)
    # Corona de gir, cabina i cap
    cyl(1.05, 0.45, (0, 0, h + 0.2), "MAT_KcMetalGrey", segs=20, bevel=0.03)
    box((1.9, 1.9, 0.12), (0, 0, h + 0.48), y, 0.02)
    lattice((0, 0, h + 0.5), (0, 0, h + 7.0), 1.5, 0.35, 4, y, 0.12, 0.06, (0, 1, 0))
    box((1.35, 1.25, 1.0), (0.75, -1.50, h - 0.05), "MAT_KcMetalCream", 0.05)
    box((1.25, 1.15, 0.9), (0.75, -1.50, h + 0.86), "MAT_GlassDirty", 0.0)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.08, 0.08, 0.95), (0.75 + sx * 0.62, -1.50 + sy * 0.57, h + 0.88), "MAT_KcMetalCream", 0.0)
    box((1.5, 1.4, 0.10), (0.75, -1.50, h + 1.38), "MAT_KcMetalCream", 0.03)
    # Ploma triangular i contraploma
    lattice((0.7, 0, h + 1.0), (25.0, 0, h + 1.35), 1.25, 1.0, 22, y, 0.10, 0.05, tri=True)
    lattice((-0.7, 0, h + 1.0), (-9.0, 0, h + 1.0), 1.2, 1.2, 8, y, 0.10, 0.05, tri=True)
    box((8.0, 0.9, 0.05), (-4.9, 0, h + 1.03), RUST, 0.0)
    for i in range(4):
        box((0.42, 1.5, 2.2), (-8.6 + i * 0.47, 0, h + 0.55), "MAT_KcConcreteStained", 0.03)
    box((1.4, 0.95, 0.8), (-5.4, 0, h + 1.42), "MAT_KcMetalGrey", 0.04)
    cyl(0.32, 0.9, (-4.3, 0, h + 1.40), RUST, (pi / 2, 0, 0), 14)
    head = (0, 0, h + 6.9)
    for q in ((9.0, 0, h + 2.15), (19.0, 0, h + 2.2), (-8.4, 0, h + 1.95)):
        for s in (-0.07, 0.07):
            add(bar3((0, s, head[2]), (q[0], s, q[2]), 0.045, 0.045, RUST, 0.0))
    # Carro i ganxo
    x = 13.5
    box((1.3, 1.45, 0.16), (x, 0, h + 1.08), RUST, 0.02)
    for d in (-0.22, 0.22):
        add(bar3((x + d, 0, h + 1.0), (x + d * 0.6, 0, 17.6), 0.022, 0.022, DARK, 0.0))
    box((0.5, 0.26, 0.7), (x, 0, 17.35), y, 0.05)
    pipe([(x, 0, 17.05), (x, 0, 16.75), (x + 0.17, 0, 16.55), (x + 0.02, 0, 16.36), (x - 0.17, 0, 16.52)], 0.045, RUST, 0.06, 8)
    box((0.42, 0.42, 0.08), (0, 0, h + 7.02), y, 0.0)
    ball(0.13, (0, 0, h + 7.15), "MAT_KcSignalRed", segs=8)
    anchor("light", (0, 0, h + 7.2))
    anchor("climb", (0.6, 0, 1.3))


@asset("KC_ConjuntoObra", "Contenidor, formigonera, encofrats i ferralla", "carrer", "ensanche", prop=True, budget=9000)
def conjunto_obra():
    rng = Random(77)
    # Contenidor de runa
    with group((-2.6, 0.6, 0), (0, 0, 0.12)):
        out = [[(sx * (1.75 - a), sy * (0.92 - b), z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for a, b, z in ((0.55, 0.12, 0.14), (0.0, 0.0, 1.30), (0.05, 0.05, 1.30), (0.58, 0.17, 0.22))]
        add(loft(out, "Contenidor", "MAT_KcMetalYellow"))
        for sy in (-1, 1):
            box((3.6, 0.09, 0.10), (0, sy * 0.94, 1.27), YELLOW, 0.012)
            for d in (-0.9, 0.0, 0.9):
                add(bar3((d, sy * 0.80, 0.16), (d, sy * 0.955, 1.24), 0.09, 0.06, YELLOW, 0.0))
        for sx in (-1, 1):
            box((0.09, 1.95, 0.10), (sx * 1.77, 0, 1.27), YELLOW, 0.012)
            box((0.16, 1.5, 0.16), (sx * 0.95, 0, 0.08), RUST, 0.01)
            for sy in (-1, 1):
                cyl(0.055, 0.18, (sx * 0.95, sy * 1.0, 0.95), RUST, (pi / 2, 0, 0), 10)
        heap = mound(1.0, 0.55, "MAT_KcConcreteStained", 5)
        heap.data.transform(Matrix.Diagonal((1.45, 0.78, 1.0, 1.0)))
        heap.data.transform(Matrix.Translation((0, 0, 0.92)))
        add(heap)
        for i in range(9):
            add(chunk(rng, (rng.uniform(0.2, 0.45), rng.uniform(0.15, 0.3), rng.uniform(0.1, 0.2)), rng.choice((CONCRETE, "MAT_KcBrickIndustrial")), (rng.uniform(-0.5, 0.5), rng.uniform(-0.22, 0.22), rng.uniform(1.12, 1.24))))
        add(bar3((-1.2, 0.2, 1.0), (0.7, -1.15, 1.75), 0.18, 0.035, PLANK, 0.0))
    solid((3.6, 1.95, 1.35), (-2.6, 0.6, 0.67), 7)
    # Formigonera
    with group((0.9, -0.9, 0), (0, 0, -0.5)):
        turn([(0, -0.42), (0.24, -0.42), (0.44, -0.18), (0.46, 0.12), (0.27, 0.50), (0.27, 0.54), (0.24, 0.54), (0.24, 0.48), (0.40, 0.10), (0, 0.0)], "MAT_KcMetalOchre", (0, 0, 1.05), (radians(52), 0, 0), 20)
        for sx in (-1, 1):
            add(bar3((sx * 0.55, 0.45, 0.05), (sx * 0.55, 0.0, 1.1), 0.06, 0.06, RUST, 0.0))
            add(bar3((sx * 0.55, -0.45, 0.05), (sx * 0.55, 0.0, 1.1), 0.06, 0.06, RUST, 0.0))
            cyl(0.23, 0.10, (sx * 0.66, 0.45, 0.23), "MAT_Charcoal", (0, pi / 2, 0), 16, 0.02)
            cyl(0.09, 0.13, (sx * 0.66, 0.45, 0.23), RUST, (0, pi / 2, 0), 10)
        for yy in (-0.377, 0.377):
            add(bar3((-0.6, yy, 0.22), (0.6, yy, 0.22), 0.05, 0.05, RUST, 0.0))
        cyl(0.03, 1.15, (0, 0, 1.05), RUST, (0, pi / 2, 0), 8)
        box((0.34, 0.42, 0.42), (0.72, 0.0, 0.86), "MAT_KcMetalOchre", 0.03)
        pipe([(-0.56, 0, 1.05), (-0.72, 0, 1.05), (-0.72, -0.3, 1.35), (-0.72, 0.1, 1.55)], 0.018, RUST, segs=6)
    solid((1.4, 1.2, 1.5), (0.9, -0.9, 0.75), -29)
    # Feixos de ferralla sobre calçons
    for i in (-1.2, 0.0, 1.2):
        box((0.10, 1.0, 0.10), (2.9 + i, 1.25, 0.05), TIMBER, 0.0)
    for j, yy in enumerate((0.95, 1.5)):
        for k in range(13):
            a = k * 2.4
            r = 0.03 * k ** 0.5
            e = rng.uniform(-0.25, 0.25)
            add(bar3((1.0 + e, yy + r * cos(a), 0.165 + r * sin(a) * 0.8), (4.8 + e, yy + r * cos(a) * 1.3, 0.165 + r * sin(a) * 0.8), 0.018, 0.018, RUST, 0.0))
        for x in (1.9, 3.9):
            box((0.03, 0.27, 0.24), (x, yy, 0.19), DARK, 0.008)
    solid((4.0, 0.95, 0.35), (2.9, 1.23, 0.17))
    # Plafons d'encofrat apilats i un de recolzat al contenidor
    for i in range(6):
        box((2.3, 1.15, 0.045), (2.9 + rng.uniform(-0.05, 0.05), -1.05 + rng.uniform(-0.04, 0.04), 0.14 + i * 0.052), "MAT_Plywood" if i % 2 else PLANK, 0.004, (0, 0, rng.uniform(-0.04, 0.04)), 1)
    for x in (2.1, 3.7):
        box((0.1, 1.2, 0.11), (x, -1.05, 0.055), TIMBER, 0.0)
    solid((2.35, 1.2, 0.45), (2.9, -1.05, 0.22))
    for i in range(4):  # puntals sobre els plafons
        add(bar3((1.85, -1.4 + i * 0.12, 0.46), (4.4 - i * 0.12, -1.35 + i * 0.13, 0.46), 0.055, 0.055, YELLOW, 0.0))
    # Sacs de ciment endurits
    for i, (x, yy, z, a) in enumerate(((-0.35, 1.7, 0.09, 0.1), (0.35, 1.72, 0.09, -0.1), (-0.05, 1.7, 0.25, 0.3))):
        cushion((0.62, 0.40, 0.17), (x, yy, z), "MAT_KcSandbag", rot=(0, 0, a))
    solid((1.4, 0.45, 0.34), (0, 1.7, 0.17))
    debris(0.0, -1.9, 0.7, 0.10, 6, 6, collide=False)


@asset("KC_BloqueColapsado", "Bloc plegat planta sobre planta", "ruina", "ensanche")
def bloque_colapsado():
    """Sis forjats caiguts l'un sobre l'altre, amb el nucli d'escala encara dret."""
    rng = Random(21)
    z, tilt = 0.55, [(0.02, -0.04), (0.05, -0.06), (0.03, -0.08), (0.08, -0.09), (0.05, -0.12), (0.10, -0.15)]
    for k, (rx, ry) in enumerate(tilt):
        w, d = 12.6 - k * 0.5, 8.6 - k * 0.35
        cx, cy = -0.3 + k * 0.22 + rng.uniform(-0.15, 0.15), rng.uniform(-0.3, 0.3)
        m = (cx, cy, z + 0.3)
        # Llosa amb un costat trencat
        pts = [(-w / 2, -d / 2), (w / 2 - rng.uniform(0.6, 1.6), -d / 2), (w / 2 - rng.uniform(0.2, 0.6), -d * 0.22), (w / 2 - rng.uniform(0.9, 1.9), 0.0), (w / 2, d * 0.2), (w / 2 - rng.uniform(0.3, 1.2), d / 2), (-w / 2, d / 2)]
        with group(m, (rx, ry, rng.uniform(-0.05, 0.05))):
            add(prism_xy(pts, -0.13, 0.13, BOARD if k % 2 else STAINED))
            for y in (-d / 2 + 0.5, 0.0, d / 2 - 0.5):
                box((w - 2.6, 0.32, 0.26), (-1.0, y, -0.25), BOARD, 0.02, segs=1)
            for i in range(6):
                y = -d / 2 + 0.7 + i * (d - 1.4) / 5
                add(tube([(w / 2 - 2.1, y, 0.0), (w / 2 + 0.1, y, 0.0), (w / 2 + rng.uniform(0.3, 0.8), y + rng.uniform(-0.2, 0.2), -rng.uniform(0.15, 0.6))], 0.014, RUST, 2, 5))
            # Trossos de façana i d'envà atrapats entre plantes
            for u, side in ((-4.2, -1), (-1.0, -1), (2.0, -1), (-3.0, 1), (0.8, 1)):
                if rng.random() < 0.75:
                    box((rng.uniform(1.0, 2.6), 0.22, rng.uniform(0.42, 0.60)), (u + rng.uniform(-0.4, 0.4), side * (d / 2 - 0.30), 0.34), rng.choice((WALL, WALL, BRICK)), 0.03, (rng.uniform(-0.25, 0.25), rng.uniform(-0.12, 0.12), rng.uniform(-0.2, 0.2)), 1)
            for u in (-4.6, -0.6, 3.0):
                box((0.36, 0.36, 0.62), (u, rng.choice((-1, 1)) * (d / 2 - 0.9), 0.40), BOARD, 0.02, (0, rng.uniform(-0.25, 0.25), 0), 1)
            if k == 5:
                f("s", -1.0, d / 2 - 0.12, 0.45, w - 4.0, 0.2, 0.66, WALL, 0.02)
                for u in (-4.0, 1.5):
                    cyl(0.4, 0.75, (u, 1.0, 0.48), "MAT_KcMetalGrey", segs=14)
        z += 0.66
    mid = z / 2
    solid((11.6, 8.2, 2.6), (-0.4, 0, 1.3))
    solid((7.5, 7.2, 2.2), (-1.9, 0, 3.4))
    # Nucli d'escala dret, escapçat
    fn, marks = jag(8, -1.2, 0.6, -8.6, -5.4, 0.45)
    fy, my = jag(5, -1.4, 0.5, -2.2, 2.2, 0.45)
    body(-9.4, -6.2, -2.2, 2.2, 9.6, {"w": [(0, 2.8 * k + 1.7, 0.9, 1.1) for k in range(3)], "n": [(-7.8, 1.1, 1.0, 2.2)]}, {"w": (fy, my)}, t=0.28, mat=WALL, faces="nwe", bevel=0.0)
    for k in range(3):  # trams d'escala a la vista per la cara arrencada
        a, b = k * 2.8, (k + 1) * 2.8
        s = 1 if k % 2 else -1
        add(loft([[(x, yy, zz) for yy, zz in ((-1.8 * s, a), (1.4 * s, b), (1.4 * s, b - 0.24), (-1.8 * s, a - 0.24 if k else a))] for x in (-9.1, -7.9)], "Tram", BOARD))
        slab(-9.15, -6.45, 1.3 if s > 0 else -1.95, 1.95 if s > 0 else -1.3, b - 0.2, b, CONCRETE, 0.0)
    # Runa al voltant
    heap = mound(1.0, 1.0, STAINED, 11)
    heap.data.transform(Matrix.Diagonal((8.0, 6.0, 1.5, 1.0)))
    heap.data.transform(Matrix.Translation((0.2, 0, -0.02)))
    add(heap)
    for i in range(34):
        a = tau * i / 34 + rng.uniform(-0.1, 0.1)
        k = rng.uniform(0.86, 1.06)
        size = (rng.uniform(0.4, 1.3), rng.uniform(0.4, 0.8), rng.uniform(0.32, 0.5))
        add(chunk(rng, size, rng.choice((BOARD, BOARD, CONCRETE, BRICK, WALL)), (0.2 + 7.2 * k * cos(a), 5.3 * k * sin(a), 0.12)))
    for x, yy, r, hh, sd in ((4.6, -4.4, 2.0, 0.9, 1), (-2.6, -4.9, 1.7, 0.7, 2), (6.4, 1.6, 1.8, 0.8, 3), (1.2, 4.9, 1.9, 0.8, 4), (-6.4, -3.6, 1.6, 0.7, 5)):
        debris(x, yy, r, hh, sd, 9, collide=False)
    solid((3.0, 1.6, 0.6), (4.6, -4.6, 0.3))
    solid((2.6, 1.5, 0.5), (-2.6, -4.9, 0.25))
    solid((1.6, 2.6, 0.5), (6.3, 1.6, 0.25))
    solid((2.8, 1.5, 0.5), (1.2, 4.9, 0.25))
