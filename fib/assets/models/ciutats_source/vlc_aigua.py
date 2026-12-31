"""Puerto Hundido, viure sobre l'aigua: plataformes, passeres, ponts, mercat, casa, hort, sínia i embarcador.

Tot té el terra a 0,60 m i acaba a múltiples de 4 m: les peces s'enfilen costat per
costat sense graons. Els trams llargs van al llarg de X.
"""
from vlc_parts import *  # noqa: F401,F403
from vlc_parts import A, _closed_loft
from kit_arrabal_mercado import crate, fish


def raft(x0, x1, y0, y1, seed=0, along="y", floats=True, mats=(PLANKG, DRIFT, PLANK), colors=(BLUE, CREAM, BLUE, RED, YELLOW)):
    """Bastida de bigues sobre bidons amb el terra de taulons a `DECK`."""
    rng = Random(seed)
    deck(x0, x1, y0, y1, DECK, seed, along, mats=mats)
    ys = [y0 + 0.10 + (y1 - y0 - 0.20) * i / 4 for i in range(5)]
    boxes([((x0 + x1) / 2, y, 0.515, x1 - x0 - 0.06, 0.10, 0.09) for y in ys] if along == "y" else
          [(x0 + 0.10 + (x1 - x0 - 0.20) * i / 4, (y0 + y1) / 2, 0.515, 0.10, y1 - y0 - 0.06, 0.09) for i in range(5)], SLEEPER)
    if floats:
        n = max(1, int((x1 - x0) / 0.95))
        st = (x1 - x0 - 0.10) / n
        for k, y in enumerate((y0 + 0.30, (y0 + y1) / 2, y1 - 0.30)):
            for i in range(n):
                barrel(x0 + 0.05 + st * (i + 0.5), y, 0.0, "x", colors[(i * 2 + k + seed) % len(colors)], 0.238, min(0.88, st - 0.04), rng.randrange(9))


@asset("VLC_PlataformaBidons", "Plataforma de bidons", "modul", "valencia", budget=9000)
def plataforma():
    """Rajola de 4 × 4 m: es pot enganxar pels quatre costats."""
    raft(-2, 2, -2, 2, 3)
    # Lligades que abracen bidó i travesser, i dues argolles d'unió a cada costat
    for x in (-1.45, -0.50, 0.50, 1.45):
        for y in (-1.70, 0.0, 1.70):
            pipe([(x, y - 0.245, 0.50), (x, y - 0.19, 0.10), (x, y, 0.012), (x, y + 0.19, 0.10), (x, y + 0.245, 0.50)], 0.013, ROPE, 0.1, 5, 2)
    for s in (-1, 1):
        for q in (-1, 1):
            ring(0.05, 0.010, (q * 1.2, s * 1.90, DECK + 0.006), RUST, a=10, b=4)
            ring(0.05, 0.010, (s * 1.90, q * 1.2, DECK + 0.006), RUST, a=10, b=4)
    # Pedaços: una porta vella i una planxa clavada
    with group((0.72, 0.62, DECK + 0.012), (pi / 2, 0, 0.06)):
        f("n", 0, 0.0, 0, 0.78, 0.03, 1.55, W_BLUE, 0.004)
        for z in (-0.40, 0.36):
            f("n", 0, 0.016, z, 0.52, 0.016, 0.52, W_BLUE, 0.006)
    box((0.85, 0.62, 0.012), (-1.05, -0.85, DECK + 0.006), "MAT_KcCorrugatedZinc", 0.0, (0, 0, -0.10))
    boxes([(-1.05 + a * 0.36, -0.85 + b * 0.25, DECK + 0.014, 0.03, 0.03, 0.012) for a in (-1, 1) for b in (-1, 1)], RUST)
    # Bita de cantonada amb corda adujada
    pile(-1.86, 1.86, 1.35, 0.075, 5, 0.55)
    lash(-1.86, 1.86, 1.10, 0.075, 4)
    M.coil(-1.45, 1.52, DECK + 0.01, 0.20, 3, 0.016, ROPE)


@asset("VLC_PasseraPenjada", "Passera penjada", "modul", "valencia", budget=9000)
def passera():
    """Tram de 8 m (X) × 1,6 m entre dos cavallets; penja de dos cables i cedeix 8 cm al mig."""
    sag = lambda x: 0.08 * (1 - (x / 4.0) ** 2)
    rng = Random(4)
    n = 40
    sets = {PLANK: [], PLANKG: []}
    for i in range(n):
        x = -4 + 8 * (i + 0.5) / n
        if i in (17, 27):
            continue
        sets[PLANKG if rng.random() < 0.7 else PLANK].append((x, rng.uniform(-0.03, 0.03), DECK - 0.02 - sag(x) - rng.random() * 0.008, 0.2 - rng.uniform(0.012, 0.03), 1.42 + rng.uniform(-0.05, 0.08), 0.04, rng.uniform(-0.02, 0.02), 0.04 * x / 4))
    for mat, rows in sets.items():
        boxes(rows, mat)
    for s in (-1, 1):
        y = s * 0.62
        pts = [(x, y, DECK - 0.055 - sag(x)) for x in [-4 + 0.5 * i for i in range(17)]]
        add(tube(pts, 0.022, ROPE, 1, 6))
        top = lambda x: 2.35 - 1.30 * (1 - (x / 3.86) ** 2)
        add(tube([(x, s * 0.74, top(x)) for x in [-3.86 + 7.72 * i / 16 for i in range(17)]], 0.024, ROPE, 1, 6))
        for x in (-3.86, 3.86):
            pile(x, s * 0.74, 2.62, 0.085, int(x * 3) + s, 0.75)
            lash(x, s * 0.74, 2.34, 0.082, 4)
            line((x, s * 0.74, 2.38), (x * 1.032, s * 0.74, 2.38), 0.0, 0.02, ROPE, 1)
            add(bar3((x, s * 0.74, 1.95), (x * 0.86, s * 0.74, 2.50), 0.05, 0.05, SLEEPER, 0.0))
        xs = [-3.0 + 0.75 * i for i in range(9)]
        for x in xs:
            add(L.cylinder(0.011, top(x) - (DECK - sag(x)) + 0.09, (x, s * 0.74, (top(x) + DECK - sag(x) - 0.09) / 2), mat_name=ROPE, segments=5))
            pipe([(x, s * 0.74, DECK - 0.085 - sag(x)), (x, s * 0.60, DECK - 0.085 - sag(x))], 0.011, ROPE, 0, 5)
        # Corda de mà baixa perquè ningú no caigui per sota del cable
        add(tube([(x, s * 0.755, DECK + 0.48 - sag(x)) for x in [-3.86 + 7.72 * i / 10 for i in range(11)]], 0.013, ROPE, 1, 5))
        solid((8.0, 0.08, 0.95), (0, y * 1.21, DECK + 0.42))
    for x in (-3.86, 3.86):
        add(bar3((x, -0.95, 2.50), (x, 0.95, 2.52), 0.11, 0.13, SLEEPER, 0.01))
        add(bar3((x, -0.84, DECK - 0.09), (x, 0.84, DECK - 0.09), 0.10, 0.10, SLEEPER, 0.0))
        for s in (-1, 1):
            lash(x, s * 0.74, DECK - 0.09, 0.09, 3)
        solid((0.2, 0.2, 2.6), (x, -0.74, 1.3))
        solid((0.2, 0.2, 2.6), (x, 0.74, 1.3))
    lantern_oil(-3.86, 0.0, 2.44, 0.10)
    # Banderoles de drap que avisen les barques del pas baix
    for i, x in enumerate((-0.75, 0.0, 0.75)):
        c = (ORANGE, "MAT_KcClothWhite", "MAT_KcClothRed")[i]
        z = 2.35 - 1.30 * (1 - (x / 3.86) ** 2)
        sheet(lambda a, b, x=x, z=z: (x + (a - 0.5) * 0.24 * (1 - 0.75 * b), -0.765 - 0.03 * b * sin(a * 5 + x), z - 0.02 - 0.34 * b), 3, 3, 0.006, c if c != ORANGE else "MAT_KcTarpOrange")
    strands([(x, s * 0.62, DECK - 0.08 - sag(x)) for x in (-2.4, -0.9, 0.3, 1.8) for s in (-1, 1)], 3, 4, 0.30)
    for i in range(16):
        x0 = -4 + 0.5 * i
        solid((0.5, 1.5, 0.12), (x0 + 0.25, 0, DECK - 0.06 - sag(x0 + 0.25)))


@asset("VLC_PontBarques", "Pont de barques", "modul", "valencia", budget=14000)
def pont_barques():
    """Tram de 8 m (X) × 2 m sobre tres bots buidats, amb barana de corda a banda i banda."""
    paints = ((W_CREAM, W_BLUE), (W_RED, W_CREAM), (W_GREEN, W_CREAM))
    for i, x in enumerate((-2.70, 0.0, 2.70)):
        rowboat(x, 0, 0.0, pi if i == 1 else 0.0, 3.7, 1.30, 0.44, *paints[i], oars=False, seed=i, strakes=4)
        boxes([(x, y, 0.475, 1.34, 0.12, 0.05) for y in (-0.62, 0.62)], SLEEPER)
        for y in (-0.62, 0.62):
            for s in (-1, 1):
                pipe([(x + s * 0.55, y - 0.075, 0.50), (x + s * 0.60, y - 0.03, 0.36), (x + s * 0.60, y + 0.03, 0.36), (x + s * 0.55, y + 0.075, 0.50)], 0.011, ROPE, 0.04, 5, 2)
    boxes([(0, y, 0.53, 7.98, 0.12, 0.075) for y in (-0.74, 0.0, 0.74)], SLEEPER)
    deck(-4, 4, -1.0, 1.0, DECK, 8, "y", 0.21, jag=0.07)
    for s in (-1, 1):
        rope_rail([(x, s * 0.93) for x in (-3.9, -1.95, 0.0, 1.95, 3.9)], seed=11 + s, base=0.18)
        boxes([(x, s * 0.86, 0.53, 0.10, 0.20, 0.07) for x in (-3.9, -1.95, 0.0, 1.95, 3.9)], SLEEPER)
    # Pneumàtics entre bots i un salvavides vell
    for x, s in ((-1.35, -1), (1.35, 1)):
        fender(x, s * 1.09, 0.28, 0.25, "s")
        line((x, s * 1.09, 0.75), (x, s * 0.80, 0.62), 0.0, 0.012, ROPE, 1)
    M.turn([(0.21, -0.05), (0.31, -0.06), (0.36, 0), (0.31, 0.06), (0.21, 0.05), (0.18, 0), (0.21, -0.05)], ORANGE, (0.98, -0.99, 1.08), (pi / 2, 0, 0), 18, 60)
    pile(-3.9, 0.93, 2.35, 0.055, 31, 0, z0=0.55, segs=6)
    pipe([(-3.9, 0.93, 2.25), (-3.62, 0.93, 2.28)], 0.014, RUST, 0, 6)
    lantern_oil(-3.64, 0.93, 2.28, 0.05)
    solid((0.14, 0.14, 1.8), (-3.9, 0.93, 1.45))


def oyster_basket(x, y, z, r=0.24, h=0.24, mat=MUSSEL, seed=0):
    """Cove de vímet ple."""
    turn([(0, 0), (r * 0.78, 0), (r, h), (r + 0.02, h + 0.01), (r - 0.02, h + 0.01), (r - 0.03, h - 0.04), (0, h - 0.04)], "MAT_KcThatch", (x, y, z), segs=12)
    for t in (0.35, 0.7):
        ring(r * (0.79 + 0.22 * t), 0.010, (x, y, z + h * t), "MAT_KcThatch", a=12, b=4)
    heap = turn([(0, 0.10), (r * 0.5, 0.085), (r * 0.93, 0.0), (0, -0.02)], mat, (x, y, z + h - 0.03), segs=10, angle=80)
    for v in heap.data.vertices:
        v.co.z += 0.02 * noise.noise(v.co * 30 + Vector((seed, x, y)))


@asset("VLC_MercatFlotant", "Parada de mercat flotant", "carrer", "valencia", budget=15000)
def mercat_flotant():
    """Mòdul de 4 × 4 m: el davant (1,5 m) és passera i al darrere hi ha la barcassa amb el taulell."""
    raft(-2, 2, -2, -0.45, 5, "y", False)
    n = 4
    for i in range(n):
        barrel(-1.5 + i, -1.60, 0.0, "x", (BLUE, RED, BLUE, CREAM)[i], 0.238, 0.88, i)
    # Barcassa de fons pla
    low, x0, x1 = 0.05, -1.92, 1.92
    ringz = [(-0.42, 0.0), (1.86, 0.0)]
    add(loft([[(x, y, z) for y, z in ((ringz[0][0], 0.02), (ringz[1][0] - 0.10, 0.02), (ringz[1][0], 0.62), (ringz[1][0], 0.66), (ringz[0][0], 0.56))] for x in (x0, x0 + 0.02, x1 - 0.02, x1)], "Barcassa", W_GREEN))
    for y, z in ((1.84, 0.70),):
        box((3.92, 0.09, 0.09), (0, y, z), SLEEPER, 0.01, segs=1)
    for s in (-1, 1):
        box((0.09, 2.2, 0.16), (s * 1.90, 0.74, 0.66), SLEEPER, 0.01, segs=1)
    deck(-1.85, 1.85, -0.44, 1.80, DECK + 0.015, 9, "x", 0.22)
    tide_box(x0, x1, -0.40, 1.80, 3, 0.46, 0.4)
    # Taulell inclinat amb caixes: fruita, peix i musclos
    top = 1.42
    for x in (-1.70, 0.0, 1.70):
        boxes([(x, 0.02, (DECK + top) / 2 - 0.05, 0.07, 0.07, top - DECK - 0.10), (x, 0.72, (DECK + top) / 2, 0.07, 0.07, top - DECK)], SLEEPER)
    boxes([(-1.78 + 0.356 * (i + 0.5), 0.0, 1.0, 0.345, 0.03, 0.72) for i in range(10)], W_CREAM)
    with group((0, 0.36, top - 0.04), (0.14, 0, 0)):
        box((3.60, 0.92, 0.04), (0, 0, 0), PLANK, 0.004, segs=1)
        box((3.62, 0.04, 0.10), (0, -0.46, 0.03), W_BLUE, 0.006, segs=1)
        rng = Random(2)
        for x, m in ((-1.42, "MAT_FruitOrange"), (-0.80, "MAT_FnLemon")):
            crate(x, -0.02, 0.02, 0.56, 0.74, 0.17, 0, PLANKG)
            for i in range(4):
                for j in range(5):
                    ball(0.068, (x - 0.20 + 0.133 * i + 0.02 * (j % 2), -0.29 + 0.135 * j, 0.135 + rng.uniform(0, 0.02)), m, segs=6)
        crate(0.0, -0.02, 0.02, 0.80, 0.74, 0.11, 0, PLANKG)
        box((0.72, 0.66, 0.07), (0, -0.02, 0.07), "MAT_KcSaltCrust", 0.01, segs=1)
        for i in range(5):
            fish(-0.02 + 0.02 * (i % 2), -0.27 + 0.125 * i, 0.10, 0.52 - 0.03 * (i % 3), 0.12 * (i % 3 - 1) + (pi if i % 2 else 0))
        oyster_basket(0.72, -0.05, 0.02, 0.25, 0.20, MUSSEL, 1)
        oyster_basket(1.32, 0.02, 0.02, 0.23, 0.22, "MAT_KcAlgae", 2)
    # Pals, tendal de ratlles i penjolls
    for x in (-1.80, 1.80):
        for y, h in ((-0.14, 2.75), (1.70, 3.05)):
            pile(x, y, h, 0.045, int(x * 7 + y * 3), 0, z0=DECK - 0.05, segs=6)
            solid((0.12, 0.12, h - DECK), (x, y, (h + DECK) / 2))
        add(bar3((x, -0.62, 2.70), (x, 1.80, 3.03), 0.06, 0.06, SLEEPER, 0.0))
    for y, z in ((-0.14, 2.70), (1.70, 2.96)):
        add(bar3((-1.95, y, z), (1.95, y, z), 0.06, 0.07, SLEEPER, 0.0))
    k = 8
    for i in range(k):
        a0, a1 = -2.0 + 4.0 * i / k, -2.0 + 4.0 * (i + 1) / k
        m = ("MAT_KcTarpBlue", "MAT_KcClothWhite")[i % 2]
        sheet(lambda a, b, a0=a0, a1=a1: (a0 + (a1 - a0) * a, -0.72 + 2.58 * b, 2.745 + 0.355 * b - 0.05 * sin(pi * b) * (1 + 0.3 * sin((a0 + a) * 5))), 3, 6, 0.007, m)
        sheet(lambda a, b, a0=a0, a1=a1: (a0 + (a1 - a0) * a, -0.725 - 0.03 * b, 2.745 - (0.26 - 0.10 * (2 * a - 1) ** 2) * b), 4, 1, 0.007, m)
    for i, x in enumerate((-1.2, -0.95, -0.7, 0.75, 1.0)):
        z = 2.67
        add(L.cylinder(0.005, 0.35, (x, -0.14, z - 0.17), mat_name=ROPE, segments=4))
        with group((x, -0.14, z - 0.50), (0, pi / 2, 0)):
            fish(0, 0, -0.03, 0.42, 0)
    lantern_oil(0.25, -0.14, 2.67, 0.20)
    # Balança de plats i rètol
    pipe([(0.42, 0.78, 1.42), (0.42, 0.78, 1.95)], 0.013, "MAT_BrassAged", 0, 6)
    box((0.24, 0.16, 0.05), (0.42, 0.78, 1.45), IRON, 0.01, segs=1)
    boxes([(0.42, 0.78, 1.93, 0.52, 0.02, 0.025)], "MAT_BrassAged")
    for s in (-1, 1):
        for q in (-1, 1):
            add(bar3((0.42 + s * 0.25, 0.78, 1.925), (0.42 + s * 0.25 + q * 0.09, 0.78, 1.66), 0.006, 0.006, "MAT_BrassAged", 0.0))
        turn([(0, 0), (0.06, 0.005), (0.11, 0.035), (0, 0.03)], "MAT_BrassAged", (0.42 + s * 0.25, 0.78, 1.63), segs=10)
    f("s", 0, 0.045, 1.05, 2.10, 0.03, 0.34, W_BLUE, 0.006)
    text("PEIX I TARONGES", (0, -0.065, 0.96), 0.17, "MAT_KcSignWhite", 0.012, res=1)
    crate(-1.35, 1.35, DECK + 0.02, 0.6, 0.45, 0.3, 0.1)
    turn([(0, 0), (0.20, 0), (0.24, 0.35), (0.20, 0.62), (0, 0.62)], PLANK, (1.35, 1.35, DECK + 0.01), segs=12)
    for z in (0.10, 0.50):
        ring(0.222, 0.012, (1.35, 1.35, DECK + z), RUST, a=14, b=4)
    thrift({IRON: RUST, "MAT_KcAlgae": WEED, RED: BLUE, CREAM: BLUE})
    solid((3.7, 1.0, 0.95), (0, 0.38, DECK + 0.45))
    solid((3.9, 0.10, 0.4), (0, 1.86, 0.60))
    solid((4.0, 2.4, 0.15), (0, 0.55, 3.0))
    anchor("npc", (0, 1.30, DECK + 0.02), 0)
    anchor("npc", (0, -1.2, DECK), 180)


@asset("VLC_CasaBarcassa", "Casa sobre barcassa", "edifici", "valencia", budget=16000)
def casa_barcassa():
    """Barcassa de 12 × 4 m amb la coberta a 0,60 m; s'hi puja pel costat del davant, entre x = -1 i 3."""
    pts = [(-6.0, -1.15), (-5.2, -1.75), (4.6, -1.98), (5.9, -1.35), (5.9, 1.35), (4.6, 1.98), (-5.2, 1.75), (-6.0, 1.15)]
    big = lambda k: [(x * (1 - 0.02 * (1 - k)), y * (0.90 + 0.10 * k)) for x, y in pts]
    for z0, z1, k0, k1, mat in ((0.0, 0.24, 0.0, 0.6, "MAT_ShipRed"), (0.24, 0.56, 0.6, 1.0, "MAT_ShipHull")):
        obj = add(loft([[(x, y, z) for x, y in big(k)] for z, k in ((z0, k0), (z1, k1))], "Buc", mat))
        L._shade(obj, 25.0)
    sweep(pts, 0.44, closed_profile(((0.02, 0.0), (0.07, 0.02), (0.07, 0.12), (0.02, 0.145)), -0.10), "MAT_ShipRust")
    waterline(big(0.5), 6, 0.40, 0.5, True)
    deck(-5.15, 4.6, -1.70, 1.70, DECK, 12, "y", 0.24, jag=0.03, collide=False)
    solid((10.2, 3.6, 0.6), (-0.1, 0, 0.30))
    solid((1.2, 2.5, 0.6), (5.2, 0, 0.30))
    # Casa: fusta, xapa i una finestra de barraca
    x0, x1, y0, y1, zf = -4.0, 1.4, -1.30, 1.45, DECK
    holes = {"s": [(-0.35, zf + 1.02, 0.90, 2.04), (-2.6, zf + 1.35, 1.0, 0.80)], "n": [(-2.9, zf + 1.35, 0.8, 0.7), (-0.2, zf + 1.35, 0.8, 0.7)], "e": [(0.2, zf + 1.35, 0.9, 0.8)]}
    A.core(x0 + 0.08, x1 - 0.08, y0 + 0.08, y1 - 0.08, zf + 2.35, zf + 2.35, zf - 0.02)
    A.boards("s", x0, x1, -y0, zf, lambda u: zf + 2.45, holes["s"], W_BLUE, 3, 0.18, 0.0)
    A.boards("n", x0, x1, y1, zf, lambda u: zf + 2.45, holes["n"], PLANKG, 4, 0.20, 0.0)
    ridge_ = lambda y: zf + 2.45 + 0.85 * (1 - abs(y - 0.075) / 1.375)
    A.boards("e", y0, y1, x1, zf, ridge_, holes["e"], W_BLUE, 5, 0.18, 0.0)
    A.boards("w", y0, y1, -x0, zf, ridge_, (), PLANKG, 6, 0.20, 0.0)
    for x in (x0, x1):
        for y in (y0, y1):
            box((0.12, 0.12, 2.5), (x, y, zf + 1.22), W_CREAM, 0.008, segs=1)
    A.door("s", -0.35, 1.30, 0.86, 2.0, zf, W_CREAM, "plafons")
    A.hatch("s", -2.6, 1.30, zf + 1.35, 0.96, 0.76, "vidre", W_CREAM)
    for u in (-2.9, -0.2):
        A.hatch("n", u, 1.45, zf + 1.35, 0.76, 0.66, "vidre", W_CREAM)
    A.hatch("e", 0.2, 1.4, zf + 1.35, 0.86, 0.76, "vidre", W_CREAM)
    gable_x(P, x0, x1, y0, y1, zf + 2.45, 0.85, W_CREAM, 0.30, courses=4, rafters=False)
    solid((x1 - x0 + 0.1, y1 - y0 + 0.1, 2.6), ((x0 + x1) / 2, (y0 + y1) / 2, zf + 1.3))
    solid((x1 - x0, 1.5, 0.8), ((x0 + x1) / 2, 0.07, zf + 2.95))
    A.stovepipe(-3.1, 0.72, zf + 2.6, zf + 3.75)
    # Timó, cadira i pèrgola a popa (est)
    for y in (-1.45, 1.45):
        pile(4.3, y, zf + 2.25, 0.05, int(y * 9), 0, z0=zf - 0.06, segs=6)
        add(bar3((1.45, y * 0.86, zf + 2.30), (4.5, y, zf + 2.18), 0.06, 0.08, SLEEPER, 0.0))
        solid((0.12, 0.12, 2.2), (4.3, y, zf + 1.1))
    for i in range(6):
        x = 1.9 + 0.48 * i
        z = zf + 2.365 - 0.12 * (x - 1.45) / 3.05
        add(bar3((x, -1.60, z), (x, 1.60, z), 0.04, 0.05, PLANKG, 0.0))
    sheet(lambda a, b: (1.55 + 1.75 * a, -1.5 + 3.0 * b, zf + 2.40 - 0.07 * a - 0.04 * sin(a * pi * 3.6) ** 2), 10, 5, 0.008, "MAT_KcTarpOrange")
    pipe([(5.9, 0, 0.35), (5.98, 0, 1.15), (5.0, 0, 1.45), (4.3, 0.1, 1.50)], 0.035, SLEEPER, 0.1, 7)
    box((0.05, 0.05, 0.35), (5.93, 0, 0.62), IRON, 0.0, segs=1)
    # Barana de darrere i proa
    rope_rail([(-5.0, 1.62), (-3.3, 1.66), (-1.6, 1.70), (0.1, 1.74), (1.8, 1.78), (4.3, 1.80)], zf, 0.62, 0.05, 4, r=0.035)
    rope_rail([(-5.0, 1.62), (-5.55, 0.0), (-5.0, -1.62), (-3.2, -1.66), (-1.35, -1.70)], zf, 0.62, 0.05, 9, r=0.035)
    # Vida: testos, bidó de pluja, cadira, roba i xarxa
    for i, (x, m) in enumerate(((1.75, ROOF), (2.15, P_BLUE), (-4.35, ROOF), (-1.75, P_GREEN))):
        y = 1.42 if i < 2 else (-1.0 if i == 2 else -1.50)
        turn([(0, 0), (0.12, 0), (0.17, 0.24), (0.19, 0.24), (0.19, 0.29), (0.15, 0.29), (0.14, 0.24), (0, 0.24)], m, (x, y, zf), segs=10)
        plant(x, y, zf + 0.24, 0.42, 10, i, ("MAT_KcLeafLight", "MAT_KcLeaf")[i % 2])
    A.drum(1.78, -1.0, zf, BLUE, 0.88, 0.29, False)
    pipe([(1.55, -1.62, zf + 2.36), (1.78, -1.35, zf + 2.0), (1.78, -1.05, zf + 0.75)], 0.035, ZINC, 0.15, 6)
    laundry((1.5, 1.30, zf + 2.02), (4.3, 1.42, zf + 1.98), 1, n=4)
    crossed_net(lambda a, b: (-3.9 + 1.7 * a, 1.80 + 0.02 * sin(a * 9), zf + 0.60 - 1.05 * b * (0.75 + 0.25 * sin(a * 6))), 12, 7)
    for i in range(4):
        buoy(-3.8 + 0.5 * i, 1.84, zf + 0.62, 0.075, (ORANGE, YELLOW)[i % 2])
    for x in (-4.6, 3.6):
        fender(x, -2.02 if x > 0 else -1.94, 0.33, 0.25)
        box((0.10, 0.36, 0.05), (x, -1.80, 0.60), IRON, 0.01, segs=1)
    lantern_oil(1.62, -1.45, zf + 2.24, 0.10)
    text("LA GAVINA", (-2.6, -1.322, zf + 2.0), 0.20, W_CREAM, 0.02, res=1)
    box((0.62, 0.62, 0.05), (3.1, 0.35, zf + 0.68), PLANK, 0.008, segs=1)
    pipe([(3.1, 0.35, zf), (3.1, 0.35, zf + 0.66)], 0.04, IRON, 0, 6)
    crate(3.05, -0.55, zf, 0.42, 0.42, 0.42, 0.3)
    solid((0.62, 0.62, 0.7), (3.1, 0.35, zf + 0.35))
    thrift({"MAT_KcTarpBlue": "MAT_KcClothWhite"}, True)
    anchor("npc", (2.4, -0.4, zf), 0)


@asset("VLC_HortFlotant", "Hort flotant", "modul", "valencia", budget=14000)
def hort_flotant():
    """Mòdul de 4 × 4 m amb un pas d'1,2 m al llarg de X entre dos bancals."""
    raft(-2, 2, -2, 2, 7, "x", True, (PLANKG, DRIFT, PLANK), (BLUE, YELLOW, CREAM, BLUE))
    rng = Random(5)
    for s in (-1, 1):
        yc, hz = s * 1.27, 0.34
        boxes([(0, yc + q * 0.62, DECK + hz / 2, 3.84, 0.05, hz) for q in (-1, 1)] + [(q * 1.90, yc, DECK + hz / 2, 0.05, 1.2, hz) for q in (-1, 0, 1)], PLANK if s < 0 else W_GREEN)
        boxes([(q * 1.90, yc + r_ * 0.60, DECK + hz / 2 + 0.03, 0.08, 0.08, hz + 0.08) for q in (-1, 0, 1) for r_ in (-1, 1)], SLEEPER)
        bed = lambda a, b: (-1.88 + 3.76 * a, yc - 0.60 + 1.20 * b, DECK + hz - 0.05 + 0.05 * sin(b * pi * 5) ** 2 + 0.02 * noise.noise(Vector((a * 9, b * 7, s))))
        sheet(bed, 16, 10, 0.03, "MAT_KcEarth")
        solid((3.9, 1.30, 0.36), (0, yc, DECK + 0.18))
    z = DECK + 0.30
    # Davant: encisams i cols
    for i in range(6):
        for j in range(2):
            x, y = -1.62 + 0.30 * i + (0.35 if i > 2 else 0) * 0 + (0.18 if i > 2 else 0), -1.52 + 0.46 * j
            plant(x, y, z, 0.24, 9, i * 7 + j, "MAT_KcLeafLight" if (i + j) % 3 else "MAT_KcLeaf", 0.95, 0.15)
    for i in range(3):
        plant(0.42 + 0.48 * i, -1.28, z, 0.40, 14, 40 + i, "MAT_KcAgave", 1.0, 0.20)
        ball(0.09, (0.42 + 0.48 * i, -1.28, z + 0.08), "MAT_KcLeafLight", segs=8)
    # Darrere: tomaqueres lligades a canyes
    for i in range(5):
        x = -1.6 + 0.8 * i
        for q in (-1, 1):
            pipe([(x + q * 0.20, 1.27 + 0.30 * q, z - 0.02), (x, 1.27, z + 1.62)], 0.012, "MAT_KcThatch", 0, 5)
    pipe([(-1.75, 1.27, z + 1.55), (1.75, 1.27, z + 1.57)], 0.014, "MAT_KcThatch", 0, 5)
    rows = []
    for i in range(170):
        x, h = rng.uniform(-1.72, 1.72), rng.uniform(0.05, 1.45)
        x = round((x + 1.6) / 0.8) * 0.8 - 1.6 + rng.gauss(0, 0.12)
        side = rng.choice((-1, 1))
        p = Vector((x, 1.27 + side * 0.30 * (1 - h / 1.6) + rng.uniform(-0.05, 0.05), z + h))
        rows.append(leaf_blade(p, Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.uniform(-0.7, 0.4))), rng.uniform(0.13, 0.24), rng.uniform(0.07, 0.12), 0.05))
    blades(rows, "MAT_KcLeaf")
    for i in range(16):
        c, h, side = -1.6 + 0.8 * rng.randrange(5), rng.uniform(0.25, 1.1), rng.choice((-1, 1))
        k = 1 - (h + 0.02) / 1.64
        ball(0.042, (c + side * 0.20 * k + 0.03, 1.27 + side * 0.30 * k, z + h), "MAT_FruitRed" if i % 4 else "MAT_FruitGreen", segs=6)
    # Aigua dolça: bidó de pluja amb aixeta, regadora i espantaocells de llaunes
    turn([(0, 0), (0.11, 0), (0.11, 0.24), (0.07, 0.27), (0, 0.27)], ZINC, (1.55, -0.40, DECK), segs=10)
    pipe([(1.65, -0.40, DECK + 0.05), (1.86, -0.40, DECK + 0.30)], 0.014, ZINC, 0, 5)
    pipe([(1.47, -0.40, DECK + 0.26), (1.50, -0.40, DECK + 0.38), (1.62, -0.40, DECK + 0.34), (1.62, -0.40, DECK + 0.22)], 0.009, ZINC, 0.05, 5)
    pile(-1.86, -1.90, 2.3, 0.04, 3, 0.4, segs=6)
    line((-1.86, -1.90, 2.2), (-1.60, 1.27, z + 1.56), 0.12, 0.007, ROPE, 6)
    for t in (0.25, 0.5, 0.75):
        p = Vector((-1.86, -1.90, 2.2)).lerp(Vector((-1.60, 1.27, z + 1.56)), t) - Vector((0, 0, 0.12 * 4 * t * (1 - t)))
        add(L.cylinder(0.04, 0.11, p - Vector((0, 0, 0.055)), (0.2, 0.1, 0), ZINC, 8))
    solid((3.6, 0.30, 1.6), (0, 1.27, z + 0.8))


@asset("VLC_SiniaMarea", "Sínia de marea", "infra", "valencia", budget=20000)
def sinia():
    """Roda de 4,2 m entre dos castellets sobre bidons; omple una bassa i el sobrant va a un canal. 8 × 4 m de planta."""
    raft(-4, 4, 0.75, 2.0, 2, "y", False)
    raft(-4, 4, -2.0, -0.75, 6, "y", False)
    for y in (-1.38, 1.38):
        for i in range(8):
            barrel(-3.5 + i, y, 0.0, "x", (BLUE, CREAM, RED, BLUE, YELLOW)[(i + (y > 0) * 2) % 5], 0.238, 0.90, i)
    for x in (-3.7, 3.7):
        box((0.6, 4.0, 0.10), (x, 0, DECK - 0.05), SLEEPER, 0.01, segs=1)
        deck(x - 0.3, x + 0.3, -0.76, 0.76, DECK, 5, "x")
    cx, cz, R = -0.7, 2.55, 2.10
    # Castellets
    for s in (-1, 1):
        y = s * 0.98
        for q in (-1, 1):
            add(bar3((cx + q * 1.25, y + s * 0.10, DECK - 0.05), (cx + q * 0.13, y, cz + 0.42), 0.16, 0.16, SLEEPER, 0.012))
            solid((0.8, 0.30, 1.9), (cx + q * 0.85, y + s * 0.05, DECK + 0.95))
        add(bar3((cx - 0.95, y + s * 0.02, 1.35), (cx + 0.95, y + s * 0.02, 1.35), 0.10, 0.14, SLEEPER, 0.0))
        box((0.52, 0.26, 0.24), (cx, y, cz - 0.05), SLEEPER, 0.02, segs=1)
        box((0.40, 0.29, 0.06), (cx, y, cz + 0.12), RUST, 0.0, segs=1)
        lash(cx, y, cz + 0.36, 0.13, 3)
    cyl(0.085, 2.60, (cx, 0.10, cz), SLEEPER, (pi / 2, 0, 0), 10)
    for y in (-0.36, 0.36):
        cyl(0.20, 0.10, (cx, y, cz), RUST, (pi / 2, 0, 0), 12)
    # Roda: dues corones, radis i catúfols
    n = 16
    for y in (-0.36, 0.36):
        for r_, w in ((R, 0.13), (R * 0.72, 0.08)):
            rings = []
            for i in range(n * 2):
                a = tau * i / (n * 2)
                rings.append([(cx + q * cos(a), yy, cz + q * sin(a)) for q, yy in ((r_ - w, y - 0.03), (r_, y - 0.03), (r_, y + 0.03), (r_ - w, y + 0.03))])
            L._shade(add(_closed_loft(rings, "Corona", PLANKG if r_ == R else SLEEPER)), 30.0)
        for i in range(8):
            a = tau * i / 8 + 0.1
            add(bar3((cx + 0.10 * cos(a), y + 0.035, cz + 0.10 * sin(a)), (cx + R * 0.97 * cos(a), y, cz + R * 0.97 * sin(a)), 0.07, 0.05, SLEEPER, 0.0))
    for i in range(n):
        a = tau * i / n
        with group((cx + (R - 0.18) * cos(a), 0, cz + (R - 0.18) * sin(a)), (0, -a, 0)):
            box((0.48, 0.70, 0.025), (0.05, 0, 0), PLANK, 0.0, segs=1)
            # Catúfol de llauna obert cap al sentit de gir
            turn([(0, 0), (0.085, 0), (0.11, 0.30), (0.095, 0.30), (0.075, 0.02), (0, 0.02)], ("MAT_KcCorrugatedZinc", ROOF)[i % 2], (0.05, 0.50, -0.15), segs=8)
            box((0.05, 0.16, 0.05), (0.05, 0.42, 0.0), RUST, 0.0, segs=1)
    low = [(cx + (R + 0.02) * cos(a), 0.5, cz + (R + 0.02) * sin(a)) for a in (-1.2, -1.5, -1.8)]
    strands(low + [(p[0], -0.36, p[2]) for p in low], 4, 6, 0.35)
    # Canaló alt, bassa i canal de sortida
    zt = cz + 0.72
    for q in (-1, 1):
        box((2.9, 0.03, 0.18), (cx + 1.62, 0.62 + 0.0 + q * 0.13 + 0.10, zt), PLANK, 0.0, segs=1)
    box((2.9, 0.26, 0.03), (cx + 1.62, 0.72, zt - 0.08), PLANK, 0.0, segs=1)
    box((2.86, 0.22, 0.02), (cx + 1.62, 0.72, zt + 0.01), "MAT_KcGlassWaterTank", 0.0, segs=1)
    for x in (cx + 1.2, cx + 2.8):
        for q in (-1, 1):
            add(bar3((x, 0.72 + q * 0.22 + 0.1, DECK - 0.04), (x, 0.72 + q * 0.17, zt - 0.02), 0.07, 0.07, SLEEPER, 0.0))
        box((0.09, 0.5, 0.08), (x, 0.72, zt - 0.135), SLEEPER, 0.0, segs=1)
    tx, ty, tr = 2.95, 0.90, 0.80
    M.turn([(tr * 0.92, 0), (tr, 0), (tr * 1.04, 1.25), (tr * 0.98, 1.25), (tr * 0.90, 0.06), (tr * 0.92, 0)], PLANK, (tx, ty, DECK), segs=22, angle=20)
    turn([(0, 0), (tr * 0.93, 0), (tr * 0.93, 0.05), (0, 0.05)], PLANKG, (tx, ty, DECK), segs=22)
    turn([(0, 1.04), (tr * 0.97, 1.04), (0, 1.045)], "MAT_KcGlassWaterTank", (tx, ty, DECK), segs=22)
    for z in (0.18, 0.62, 1.08):
        ring(tr * (1.0 + 0.032 * z) + 0.012, 0.018, (tx, ty, DECK + z), RUST, a=22, b=4)
    pipe([(tx, ty - tr * 0.98, DECK + 0.30), (tx, ty - tr - 0.22, DECK + 0.30), (tx, ty - tr - 0.22, DECK + 0.20)], 0.025, "MAT_BrassAged", 0.04, 7)
    solid((1.65, 1.65, 1.25), (tx, ty, DECK + 0.62))
    # Engranatge que mou una mola petita
    for i in range(12):
        a = tau * i / 12
        add(bar3((cx + 0.36 * cos(a), -1.22, cz + 0.36 * sin(a)), (cx + 0.58 * cos(a), -1.22, cz + 0.58 * sin(a)), 0.06, 0.05, SLEEPER, 0.0))
    turn([(0, -0.05), (0.44, -0.05), (0.44, 0.05), (0, 0.05)], PLANKG, (cx, -1.22, cz), (pi / 2, 0, 0), 16)
    pipe([(cx, -1.52, DECK), (cx, -1.52, cz + 0.1)], 0.06, SLEEPER, 0, 8)
    turn([(0, 0), (0.42, 0), (0.42, 0.10), (0, 0.10)], PLANKG, (cx, -1.52, cz - 0.62), segs=14)
    for i in range(10):
        a = tau * i / 10
        add(L.cylinder(0.028, 0.18, (cx + 0.36 * cos(a), -1.52 + 0.36 * sin(a), cz - 0.46), mat_name=SLEEPER, segments=5))
    turn([(0, 0), (0.46, 0), (0.46, 0.22), (0.40, 0.25), (0, 0.25)], "MAT_KcLimestoneDark", (cx, -1.52, DECK), segs=18)
    turn([(0, 0), (0.40, 0), (0.40, 0.18), (0, 0.18)], "MAT_KcLimestone", (cx, -1.52, DECK + 0.26), segs=18)
    solid((0.95, 0.95, 0.5), (cx, -1.52, DECK + 0.25))
    solid((4.2, 0.85, 4.1), (cx, 0, 2.6))
    for s in (-1, 1):
        solid((0.2, 0.25, 1.4), (cx, s * 0.98, 2.4))
    pile(-3.85, -1.88, 2.4, 0.055, 7, 0.5, segs=6)
    pipe([(-3.85, -1.88, 2.3), (-3.55, -1.88, 2.34)], 0.014, RUST, 0, 6)
    lantern_oil(-3.57, -1.88, 2.34, 0.06)
    anchor("npc", (-2.6, -1.4, DECK), 0)


@asset("VLC_EmbarcadorFacana", "Embarcador de façana", "modul", "valencia", budget=8000)
def embarcador():
    """Tram de 4 m (X) × 2 m: la paret és a y = 0. A l'est hi ha tres graons que baixen a l'aigua."""
    deck(-2.0, 1.05, -2.0, 0.0, DECK, 6, "y", 0.2)
    deck(1.05, 2.0, -0.95, 0.0, DECK, 7, "y", 0.2)
    for i, x in enumerate((-1.85, -0.40, 0.98, 1.87)):
        for y in (-1.86, -0.12):
            if i == 3 and y < -1:
                y = -0.86
            up = i in (0, 2) and y < -1
            pile(x, y, 1.75 if up else DECK - 0.05, 0.085, i * 3 + int(y * 5), 0.55)
            if up:
                lash(x, y, 1.15, 0.082, 4)
        ye = -0.95 if i == 3 else -1.95
        box((0.11, -ye, 0.11), (x, ye / 2, DECK - 0.10), SLEEPER, 0.006, segs=1)
    # Tornapuntes clavades a la façana
    for x in (-1.85, -0.40, 0.98):
        add(bar3((x + 0.09, -0.02, 0.12), (x + 0.09, -1.15, DECK - 0.13), 0.09, 0.09, SLEEPER, 0.0))
    for i in range(3):
        z = DECK - 0.17 * (i + 1)
        y = -0.95 - 0.33 * (i + 0.5)
        boxes([(1.53, y - 0.085, z - 0.02, 0.88, 0.155, 0.04), (1.53, y + 0.08, z - 0.02, 0.88, 0.155, 0.04)], PLANK)
        solid((0.92, 0.33, max(0.06, z)), (1.53, y, max(0.06, z) / 2))
    for x in (1.10, 1.96):
        add(bar3((x, -0.92, DECK - 0.12), (x, -1.96, 0.04), 0.05, 0.16, SLEEPER, 0.0))
    strands([(1.2 + 0.2 * i, -1.93, 0.10) for i in range(4)], 5, 4, 0.12)
    rope_rail([(-1.85, -1.86), (-0.40, -1.90)], seed=2, base=0.2)
    solid((0.18, 0.18, 1.7), (0.98, -1.86, 0.9))
    # Pal del fanal, amb la tarifa
    pile(-1.88, -0.14, 3.0, 0.06, 12, 0.0, z0=DECK - 0.1, segs=7)
    pipe([(-1.88, -0.14, 2.90), (-1.88, -0.62, 2.96)], 0.018, RUST, 0, 6)
    lantern_oil(-1.88, -0.58, 2.95, 0.10)
    solid((0.14, 0.14, 2.4), (-1.88, -0.14, 1.8))
    with group((-1.10, -0.07, 0)):
        box((1.12, 0.04, 0.58), (0, 0, 1.95), W_BLUE, 0.006, segs=1)
        boxes([(0, -0.02, 1.95 + q * 0.29, 1.18, 0.05, 0.05) for q in (-1, 1)], W_CREAM)
        text("AMARRE", (0, -0.03, 2.01), 0.15, "MAT_KcSignWhite", 0.01, res=1)
        text("2 VAINES / NIT", (0, -0.03, 1.80), 0.095, "MAT_KcSignWhite", 0.01, res=1)
    anchor("sign", (-1.10, -0.10, 1.95), 0, 1.12, 0.58)
    boxes([(-1.10 + q * 0.42, -0.035, 1.44, 0.05, 0.07, 1.74) for q in (-1, 1)], SLEEPER)
    # Cornamusa, argolla, corda i fanguera
    boxes([(0.35, -1.80, DECK + 0.03, 0.08, 0.08, 0.06), (0.35, -1.80, DECK + 0.075, 0.34, 0.05, 0.04)], IRON)
    M.coil(-0.25, -0.62, DECK, 0.19, 3, 0.015, ROPE)
    fender(0.30, -2.04, 0.33, 0.25)
    fender(-1.10, -2.04, 0.35, 0.25)
    pipe([(1.93, -0.86, DECK - 0.1), (1.93, -0.86, 1.45), (1.93, -0.10, 1.45)], 0.025, RUST, 0.10, 7)
    solid((0.08, 0.8, 0.95), (1.93, -0.48, DECK + 0.45))
    crate(-1.45, -0.42, DECK, 0.55, 0.40, 0.30, 0.08)
    solid((0.55, 0.40, 0.30), (-1.45, -0.42, DECK + 0.15))
    crossed_net(lambda a, b: (-1.75 + 0.75 * a, -0.42 - 0.30 * (b - 0.5) * 1.6, DECK + 0.33 + 0.06 * sin(a * 7) * sin(b * 5) - 0.28 * max(0, abs(2 * b - 1) - 0.75)), 9, 7)
    anchor("npc", (0.3, -1.0, DECK), 0)
