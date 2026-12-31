"""Segona Gran Horda, obra: palissada, porta de banyes, torre, passarel·la, contrafort i remat.

Els murs fan trams de 4 m: l'origen és al mig de la base, al pla de fora, i van cap
endins (+Y). Res no és recte, però cada peça s'aguanta amb puntals, pes o cadenes.
"""
from hor_parts import *  # noqa: F401,F403
from hor_parts import A


@asset("HOR_Empalizada", "Palissada de punxes i xapa", "modul", "horda", budget=9000)
def empalizada():
    """Tram de 4 m × 3,2 m: rails i travesses clavats, xapa a mitja alçada i punxes cap enfora."""
    rng = Random(3)
    x, i = -1.93, 0
    while x < 1.95:
        h = rng.uniform(2.55, 3.45)
        lean = (rng.uniform(-0.06, 0.06), rng.uniform(-0.05, 0.05))
        r = rng.uniform(0.062, 0.092)
        spike((x, 0.13, 0), (max(-1.94, min(1.94, x + lean[0])), 0.13 + lean[1], h), r, SLEEPER if i % 4 else RUST, rng.uniform(0.3, 0.5), 7)
        x += r * 2 + rng.uniform(0.0, 0.035)
        i += 1
    for z, dz, y in ((0.62, 0.05, 0.27), (1.95, -0.09, 0.28)):
        ibeam((-2.0, y, z), (2.0, y, z + dz), 0.14, 0.12, RUST)
    # Xapa davant dels pals: planxes de tres procedències
    A.tin("s", -1.98, -0.98, -0.005, 0.02, ragged(1.35, 1.9, 1), TIN_RUST, 1)
    scrap(1.25, 1.55, (-0.42, 0.005, 0.92), SHEET, (0.02, 0.05, 0), 4, 0.05, 0.10)
    A.tin("s", 0.12, 1.12, 0.03, 0.03, ragged(1.55, 2.15, 5), TIN_ZINC, 5)
    scrap(1.02, 1.30, (1.46, 0.0, 0.78), RED, (0, -0.07, 0), 6, 0.05, 0.08)
    bull_mark("s", -0.46, 0.055, 1.05, 0.95, RED)
    daub("s", [(0.25, 0.7), (0.5, 0.95), (0.98, 1.30)], 0.13, 0.045)
    # Punxes cap enfora, travades a la biga de darrere i a un rail a terra
    ibeam((-1.98, -0.42, 0.09), (1.98, -0.48, 0.09), 0.16, 0.14, MELT)
    for i, u in enumerate((-1.7, -1.05, -0.2, 0.42, 1.0, 1.72)):
        k = rng.uniform(0.85, 1.15)
        spike((u, 0.24, 0.22), (u + rng.uniform(-0.25, 0.25), -1.05 * k, 1.30 * k), 0.05, RAIL if i % 3 == 1 else SLEEPER, 0.35)
    # Puntals de darrere
    for u in (-1.35, 1.2):
        A.beam((u, 0.30, 1.92), (u + 0.1, 1.35, 0.0), 0.13, 0.13, SLEEPER)
        box((0.45, 0.40, 0.16), (u + 0.1, 1.33, 0.06), "MAT_KcConcreteStained", 0.02, (0, 0, 0.3))
        A.beam((u, 0.30, 0.55), (u + 0.08, 1.05, 0.38), 0.08, 0.08, RUST)
    scrap(1.5, 1.1, (0.1, 0.36, 1.25), "MAT_CarRust", (0, 0.04, 0), 8)
    chain((-2.0, 0.02, 2.28), (0.1, 0.03, 2.10), 0.22, 0.14)
    barbs((-1.95, 0.13, 2.62), (1.95, 0.13, 2.52), 0.13)
    bull_skull((1.02, -0.02, 2.36), 0.95, 0.12)
    for u, z in ((-1.55, 2.30), (-0.9, 2.18)):
        helmet((u, 0.0, z), 0, (SOOT, OCHRE)[u > -1], (0.35, 0, 0.3), 0.95)
    solid((4, 0.36, 2.7), (0, 0.14, 1.35))
    solid((3.9, 0.62, 0.8), (0, -0.33, 0.4))


@asset("HOR_PuertaCuernos", "Porta de banyes", "modul", "horda", budget=26000)
def puerta_cuernos():
    """Porta de 8 m amb pas lliure de 3,6 × 3,9 m entre dues piles de cotxes; les banyes pugen fins a 9,5 m."""
    paints = (("MAT_CarRust", RED, OCHRE), (OCHRE, "MAT_CarRust", RED))
    for k, q in enumerate((-1, 1)):
        z = 0.0
        for i in range(3):
            squash = (0.45, 0.35, 0.62)[i]
            wreck((q * (2.98 + 0.05 * (i % 2)), 2.0 + (0.10, -0.14, 0.05)[i], z - 0.13 + (0.0 if i else 0.02)), (0.015 * q, 0.02 * (1 if i % 2 else -1), 0.05 * q * (i - 1) + (pi if (i + k) % 3 == 1 else 0)),
                  paints[k][i], 11 + i + 5 * k, squash, ("tt.r", "r..t", ".r.r")[i], 1.02, False)
            z += 0.80 + 0.46 * squash
        zt = z - 0.05
        # Marc de bigues que travessa la pila i la lliga
        for x, y in ((1.98, -0.10), (3.92, -0.12), (1.98, 4.10), (3.92, 4.10)):
            ibeam((q * x, y, 0), (q * (x + 0.04), y, 5.0 if x < 3 else 4.3), 0.20, 0.18, RUST if x < 3 else MELT, up=(1, 0, 0))
        for y in (-0.10, 4.10):
            A.beam((q * 1.9, y, 1.45 + 0.1 * q), (q * 4.0, y, 1.60), 0.10, 0.12, SLEEPER)
            A.beam((q * 1.9, y, 3.72), (q * 4.0, y, 3.62 + 0.08 * q), 0.10, 0.14, SLEEPER)
        A.beam((q * 2.0, -0.02, zt + 0.05), (q * 3.9, 4.0, zt + 0.02), 0.12, 0.12, SLEEPER)
        chain((q * 1.98, -0.24, 3.65), (q * 3.92, -0.26, 1.55), 0.12, 0.17)
        # Banya gegant de virolles, encaixada en un anell de pneumàtics
        for i in range(2):
            A.tyre((q * 2.72, 0.55, zt + 0.16 + 0.24 * i), (0.05, 0.10 * q, i), 0.62, 0.26)
        big_horn([(q * 2.70, 0.55, zt - 0.15), (q * 3.25, 0.45, zt + 1.0), (q * 4.55, 0.15, zt + 2.3), (q * 4.75, -0.35, zt + 4.0), (q * 3.65, -0.95, zt + 5.45)], 0.46, 0.05, 8, (BONE, SHEET, BONE, BONE), 11)
        A.beam((q * 3.1, 0.55, zt + 1.0), (q * 2.75, 3.4, zt + 0.02), 0.13, 0.13, SLEEPER)
        # Escuts de xapa i braser a cada costat
        scrap(1.35, 1.15, (q * 2.98, -0.24, 2.55), RED if q > 0 else SHEET, (0.03, 0.06 * q, 0), 21 + k, 0.06, 0.12)
        bull_mark("s", q * 2.98, 0.30, 2.50, 0.95, WHITE if q > 0 else RED)
        fire_bowl(q * 3.45, 2.95, zt + 0.02, 0.45, 0.95, 5 + k)
        solid((2.08, 4.5, zt), (q * 2.98, 2.0, zt / 2))
        solid((1.0, 0.9, 1.6), (q * 2.95, 0.45, zt + 0.7))
        # Fulles obertes contra els costats del pas
        for z_ in (0.6, 2.0, 3.2):
            box((0.20, 0.26, 0.09), (q * 1.88, 0.08, z_), DARK, 0.0)
        with group((q * 1.86, 0.10, 0.0), (0, 0, q * 0.03)):
            fc = "e" if q < 0 else "w"
            for y in (0.06, 1.72):
                box((0.07, 0.08, 3.25), (0, y, 1.78), RUST, 0.0)
            for z_ in (0.22, 1.75, 3.35):
                box((0.06, 1.68, 0.09), (0, 0.89, z_), RUST, 0.0)
            A.tin(fc, 0.02, 0.92, 0.05, 0.12, ragged(3.2, 3.6, k), TIN_RUST, 5 + k)
            A.tin(fc, 0.86, 1.78, 0.065, 0.16, ragged(3.1, 3.6, k + 4), RED if q < 0 else TIN_ZINC, 6 + k)
            for i in range(4):
                spike((0, 0.25 + 0.42 * i, 3.33), (-q * 0.08, 0.25 + 0.42 * i, 3.95 + 0.12 * (i % 2)), 0.035, RAIL, 0.3, 5)
    # Llindes i crani
    ibeam((-4.15, -0.12, 4.42), (4.15, -0.16, 4.30), 0.34, 0.24, MELT)
    ibeam((-2.35, 4.08, 4.62), (2.35, 4.08, 4.52), 0.26, 0.20, RUST)
    A.beam((-2.3, -0.10, 4.92), (2.3, -0.10, 5.02), 0.18, 0.22, SLEEPER)
    for x in (-1.6, 0.0, 1.55):
        A.beam((x, -0.15, 4.60), (x + 0.1, 4.25, 4.73), 0.12, 0.14, SLEEPER)
    for i in range(14):       # passera de guàrdia damunt del pas
        if i not in (6, 11):
            box((3.7 + 0.4 * noise.noise(Vector((i * 1.7, 0, 0))), 0.24, 0.05), (0.05 * (i % 3), 0.42 + 0.255 * i, 4.703 + 0.0075 * i), GREY if i % 3 else PLANKS, 0.0, (0.03, 0, 0.02 * (i % 3 - 1)))
    for q in (-1, 1):
        hang([(q * 1.05, -0.27, 4.36), (q * 1.45, -0.28, 4.32), (q * 1.86, -0.27, 4.38)], 1.25 + 0.25 * q, CAPE, folds=3, deep=0.06, seed=41 + q, torn=0.35)
    scrap(1.9, 1.05, (-1.05, -0.27, 4.72), "MAT_CarRust", (0.05, 0.05, 0), 31, 0.06, 0.10)
    scrap(1.7, 0.95, (1.05, -0.28, 4.70), SHEET, (0.05, -0.06, 0), 32, 0.06, 0.10)
    bull_skull((0, -0.30, 5.25), 3.0, 0.03, 0.95, tilt=0.12)
    A.beam((0, 0.0, 4.6), (0, 0.02, 6.0), 0.16, 0.16, RUST)
    for i in range(8):
        x = -1.9 + 0.54 * i + 0.05 * (i % 2)
        if abs(x) > 0.75:
            spike((x, -0.10, 4.95), (x * 1.07, -0.32, 5.85 + 0.25 * (i % 3)), 0.05, RAIL if i % 2 else SLEEPER, 0.35)
    for x, h in ((-0.85, 0.55), (0.80, 0.7)):
        chain((x, -0.20, 4.26), (x + 0.02, -0.20, 4.26 - h), 0.0, 0.13)
        horn((x + 0.02, -0.20, 4.30 - h), (x + 0.15, -0.35, 3.85 - h), 0.06, (0.08, 0, 0), BONE, 6)
    solid((8.2, 0.5, 0.75), (0, -0.05, 4.60))
    solid((3.8, 0.4, 0.4), (0, 4.0, 4.65))
    solid((3.8, 3.7, 0.14), (0, 2.05, 4.70))
    anchor("door", (0, 0, 0), 0, 3.6, 3.9)


@asset("HOR_TorreBidones", "Torre de bidons i biga", "infra", "horda", budget=15500)
def torre_bidones():
    """Torre de guaita de 3,2 × 3,2 m: quatre piles de bidons, terra a z = 4,45 i escala de mà al davant."""
    rng = Random(9)
    top = 4.45
    colors = (RED, "MAT_CarRust", BLUE, "MAT_CarRust", OCHRE, "MAT_CarRust", RED, "MAT_CarRust", OCHRE, BLUE)
    n = 0
    for sx in (-1, 1):
        for sy in (-1, 1):
            for i in range(4):
                x, y = sx * 1.22 + rng.uniform(-0.035, 0.035), sy * 1.22 + rng.uniform(-0.035, 0.035)
                A.drum(x, y, i * 0.93, colors[n % len(colors)], 0.93, 0.30, True, (0, 0, rng.random()))
                n += 1
            solid((0.66, 0.66, 3.72), (sx * 1.22, sy * 1.22, 1.86))
            box((0.9, 0.85, 0.10), (sx * 1.22, sy * 1.22, 3.76), SLEEPER, 0.02, (0, 0, 0.1 * sx))
            ibeam((sx * 1.50, sy * 1.47, 0), (sx * 1.54, sy * 1.50, top + (2.35 if sy < 0 else 1.95)), 0.14, 0.12, RUST, up=(1, 0, 0))
            for z in (0.85, 2.7):
                ring(0.325, 0.022, (sx * 1.22, sy * 1.22, z), DARK, (0.05 * sx, 0.04, 0), 16, 5)
    for y in (-1.25, 0.0, 1.25):
        ibeam((-2.15, y, 3.93), (2.05, y + 0.03, 3.93), 0.24, 0.18, MELT)
    for x in (-1.75, -0.9, 0.0, 0.9, 1.7):
        A.beam((x, -1.95, 4.14), (x + 0.03, 1.9, 4.14), 0.14, 0.18, SLEEPER)
    for i in range(16):
        w = 3.35 + rng.uniform(-0.12, 0.2)
        box((w, 0.215, 0.05), (rng.uniform(-0.05, 0.05), -1.70 + 0.226 * i, 4.255 + 0.004 * (i % 2)), GREY, 0.0)
    for i, (x, y, w, h) in enumerate(((-0.75, 0.6, 1.5, 1.2), (0.85, -0.3, 1.3, 1.4))):
        scrap(w, h, (x, y, 4.30), SHEET, (pi / 2, 0, 0.1 - 0.2 * i), 40 + i, 0.01, 0.10)
    for s in (-1, 1):     # creus de cables entre piles
        A.beam((-1.1, s * 1.45, 0.3), (1.1, s * 1.45, 3.5), 0.07, 0.09, RUST if s > 0 else SLEEPER)
        A.beam((s * 1.48, -1.1, 3.4), (s * 1.48, 1.1, 0.4), 0.07, 0.09, SLEEPER)
    solid((3.6, 3.7, 0.4), (0, 0, 4.10))
    # Ampit: portes de cotxe, xapa i rodes; davant hi ha el pas de l'escala
    z0 = 4.27
    A.clad("n", -1.6, 1.6, 1.62, z0, ragged(z0 + 0.9, z0 + 1.35, 2), (), (TIN_RUST, TIN_ZINC, SHEET), 52)
    A.clad("e", -1.6, 1.6, 1.64, z0, ragged(z0 + 0.9, z0 + 1.3, 3), (), (TIN_RUST, RED, TIN_ZINC), 53)
    A.clad("w", -1.6, 1.6, 1.64, z0, ragged(z0 + 0.95, z0 + 1.35, 4), (), (SHEET, TIN_RUST), 54)
    for a, b in ((-1.62, -0.42), (0.42, 1.62)):
        A.clad("s", a, b, 1.62, z0, ragged(z0 + 0.95, z0 + 1.25, 7), (), (RED, TIN_RUST), 55)
        A.beam((a, -1.58, z0 + 0.86), (b, -1.58, z0 + 0.90), 0.06, 0.08, SLEEPER)
        solid((1.2, 0.12, 1.05), ((a + b) / 2, -1.62, z0 + 0.5))
    for a, b in (((-1.58, 1.56), (1.58, 1.56)), ((-1.58, -1.56), (-1.58, 1.56)), ((1.58, -1.56), (1.58, 1.56))):
        A.beam((*a, z0 + 0.88), (*b, z0 + 0.84), 0.06, 0.08, SLEEPER)
    solid((3.3, 0.12, 1.05), (0, 1.62, z0 + 0.5))
    for s in (-1, 1):
        solid((0.12, 3.3, 1.05), (s * 1.64, 0, z0 + 0.5))
    bull_mark("s", 1.02, 1.665, z0 + 0.58, 0.85, WHITE)
    # Punxes que surten del terra de la torre
    for i in range(6):
        s, y = (-1, 1)[i % 2], -1.3 + 1.2 * (i // 2)
        spike((s * 1.5, y, 4.05), (s * (2.55 + 0.2 * rng.random()), y + rng.uniform(-0.2, 0.2), 4.55 + 0.3 * rng.random()), 0.05, SLEEPER if i % 3 else RAIL, 0.35)
    # Coberta de xapa i pell, inclinada cap enrere
    for x in (-1.58, 1.58):
        A.beam((x, -1.95, top + 2.36), (x, 1.85, top + 1.86), 0.09, 0.11, SLEEPER)
    A.beam((-1.85, -1.50, top + 2.40), (1.8, -1.50, top + 2.34), 0.10, 0.12, SLEEPER)
    A.beam((-1.8, 1.50, top + 1.98), (1.85, 1.50, top + 2.02), 0.10, 0.12, SLEEPER)
    at = A.roof(-1.95, 1.95, (-2.05, top + 2.485), (1.95, top + 1.965), 57, (TIN_RUST, SHEET, TIN_ZINC), 3)
    A.weights(at, [(-1.1, 0.35, "roda"), (1.05, 0.6, "roda"), (0.1, 0.8, "roda")], 6)
    pelt((-0.35, -2.02, top + 1.98), (0.05, 0, 0), 1.0, 1.1, HIDE, 4)
    bull_skull((1.0, -2.02, top + 2.22), 1.05, 0.15)
    # Escala
    for x in (-0.26, 0.26):
        A.pole((x, -2.14, 0), (x * 1.02, -1.80, z0 + 1.0), 0.035, GREY)
    for i in range(16):
        z = 0.28 + 0.27 * i
        y = -2.165 + 0.34 * z / 5.27
        A.beam((-0.31, y, z), (0.31, y + rng.uniform(-0.01, 0.01), z + rng.uniform(-0.02, 0.02)), 0.035, 0.045, PLANKS, 0.0)
    torch(-1.85, -1.55, 3.95, 2.0, (-0.15, -0.1), 3)
    A.beam((-1.55, -1.52, 4.05), (-1.9, -1.55, 4.05), 0.06, 0.06, RUST)
    turn([(0, 0.34), (0.05, 0.33), (0.10, 0.22), (0.13, 0.08), (0.19, 0.0), (0.165, 0.0), (0.08, 0.18), (0, 0.24)], GOLD, (0.9, -1.50, top + 1.88), segs=14)
    chain((0.9, -1.50, top + 2.30), (0.9, -1.50, top + 2.18), 0.0, 0.07)
    anchor("climb", (0, -2.2, 0), 180, 0.55, z0)
    anchor("npc", (0.3, 0.2, 4.32))


@asset("HOR_PasarelaColgante", "Passarel·la penjada", "modul", "horda", budget=15000)
def pasarela():
    """Tram de 8 m sobre X amb el terra pla a z = 3,2 i 1,5 m d'ample; els pòrtics dels caps el fan penjar de cadenes."""
    rng = Random(14)
    zf = 3.2
    for q in (-1, 1):
        X = q * 3.72
        for s in (-1, 1):
            ibeam((X + q * 0.05, s * 1.45, 0), (X, s * 0.98, 6.0 + 0.25 * s * q), 0.22, 0.18, RUST if s * q > 0 else MELT, up=(1, 0, 0))
            box((0.62, 0.58, 0.22), (X + q * 0.05, s * 1.44, 0.09), "MAT_KcConcreteStained", 0.03, (0, 0, 0.2 * s))
            solid((0.26, 0.60, 3.0), (X, s * 1.30, 1.5))
            solid((0.24, 0.24, 2.8), (X, s * 1.08, 4.55))
        A.beam((X, -1.35, 3.02), (X, 1.35, 3.02), 0.20, 0.18, SLEEPER)
        ibeam((X, -1.25, 5.55), (X, 1.25, 5.70), 0.18, 0.16, RUST)
        A.beam((X, -1.33, 0.9), (X, 1.16, 2.85), 0.08, 0.10, SLEEPER)
        A.beam((X, 1.33, 0.9), (X, -1.16, 2.85), 0.08, 0.10, RUST)
        for s in (-1, 1):
            horn((X, s * 1.0, 5.85), (X + q * 0.10, s * 2.0, 7.0), 0.15, (0, s * 0.45, -0.25), BONE)
    bull_skull((-3.78, 0, 5.75), 1.05, -pi / 2)
    bull_skull((3.78, 0, 5.80), 1.05, pi / 2)
    # Cadenes mestres i penjolls
    sag = lambda t: 5.35 - 1.05 * 4 * t * (1 - t)
    for s in (-1, 1):
        chain((-3.7, s * 0.95, 5.35), (3.7, s * 0.95, 5.35), 1.05, 0.26, MELT)
        for i in range(1, 8):
            t = i / 8
            x = -3.7 + 7.4 * t
            pipe([(x, s * 0.95, sag(t)), (x + rng.uniform(-0.03, 0.03), s * 0.86, zf - 0.12)], 0.014, STEEL, segs=5)
        ibeam((-4.0, s * 0.80, zf - 0.17), (4.0, s * 0.80, zf - 0.17), 0.16, 0.12, RUST)
    for i in range(8):
        x = -3.45 + 0.985 * i
        A.beam((x, -0.95, zf - 0.105), (x, 0.95, zf - 0.105), 0.09, 0.10, SLEEPER)
    # Terra: taulons, una porta de camió i xapa
    x = -4.0
    while x < 3.99:
        w = min(rng.uniform(0.16, 0.27), 4.0 - x)
        if not (-1.9 < x < -0.9 or 1.55 < x < 2.45):
            box((w - 0.015, 1.5 + rng.uniform(-0.05, 0.16), 0.05), (x + w / 2, rng.uniform(-0.04, 0.04), zf - 0.03), GREY if rng.random() < 0.7 else PLANKS, 0.0, (0, 0, rng.uniform(-0.02, 0.02)))
        x += w
    box((1.20, 1.46, 0.045), (-1.40, 0, zf - 0.035), RED, 0.0)
    for i in range(5):
        box((1.12, 0.05, 0.012), (-1.40, -0.56 + 0.28 * i, zf - 0.009), RED, 0.0)
    box((1.25, 1.5, 0.045), (2.10, 0.01, zf - 0.036), SHEET, 0.0, (0, 0, 0.03))
    solid((8, 1.5, 0.25), (0, 0, zf - 0.125))
    # Baranes desiguals: corda, xapa, pell i una roda
    for s in (-1, 1):
        for k, h in ((0, 1.02), (1, 0.55)):
            cable((-3.72, s * 0.98, zf + h), (0, s * 0.89, zf + h - 0.03), 0.05, 0.014, ROPE)
            cable((0, s * 0.89, zf + h - 0.03), (3.72, s * 0.98, zf + h), 0.05, 0.014, ROPE)
        solid((7.4, 0.10, 1.05), (0, s * 0.92, zf + 0.5))
    scrap(1.45, 0.85, (-2.35, -0.93, zf + 0.52), SHEET, (0, 0.04, 0), 61, 0.04, 0.10)
    scrap(1.30, 0.80, (1.30, -0.92, zf + 0.50), RED, (0, -0.05, 0), 62, 0.04, 0.12)
    bull_mark("s", 1.30, 0.96, zf + 0.50, 0.66, WHITE)
    scrap(1.6, 0.9, (0.7, 0.93, zf + 0.52), "MAT_CarRust", (0, 0.05, 0), 63, 0.04, 0.10)
    pelt((-0.35, -0.94, zf + 0.42), (0, 0.08, 0), 0.8, 1.25, HIDE, 8, 0.03)
    pelt((-2.2, 0.95, zf + 0.40), (0, -0.1, 0), 0.8, 1.2, HIDE, 9, 0.03)
    A.tyre((2.85, -1.02, zf + 0.42), (pi / 2, 0, 0))
    chain((2.85, -0.98, zf + 1.0), (2.85, -1.02, zf + 0.72), 0.0, 0.09)
    for i, x in enumerate((-1.95, 0.4, 2.0)):
        chain((x, -0.88, zf - 0.22), (x, -0.88, zf - 0.75 - 0.2 * i), 0.0, 0.10)
        number_plate((x, -0.89, zf - 0.78 - 0.2 * i), (0, 0.3 - 0.3 * i, 0), 0.9, 70 + i)
    torch(-3.72, -1.18, 4.7, 1.0, (-0.1, -0.35), 5)


@asset("HOR_ContrafuerteCoches", "Contrafort de cotxes apilats", "modul", "horda", budget=20000)
def contrafuerte():
    """Falca de 4 m d'ample i 5 m d'alt; l'esquena (y = 0) va contra el mur i la pila baixa cap a -Y."""
    cars = (  # x, y, z, gir X, gir Y, gir Z, color, sostre, rodes
        (0.02, -0.98, 0.0, 0.0, 0.0, pi / 2, "MAT_CarRust", 0.30, "r..r"),
        (-0.05, -2.78, 0.0, 0.0, 0.0, -pi / 2 + 0.05, BLUE, 0.55, "tr.t"),
        (0.06, -0.95, 1.06, 0.02, 0.0, -pi / 2 - 0.03, RED, 0.35, ".rt."),
        (-0.08, -2.35, 1.22, 0.0, -0.16, pi / 2 - 0.07, CREAM, 0.40, ".r.r"),
        (0.0, -0.98, 2.14, 0.0, 0.02, pi / 2 + 0.03, OCHRE, 0.40, "r.r."),
    )
    for i, (x, y, z, rx, ry, rz, mat, top, wh) in enumerate(cars):
        wreck((x, y, z - 0.13 + (0.02 if z == 0 else 0)), (rx, ry, rz), mat, 71 + i, top, wh, 0.95, i == 1)
    # Un cotxe clavat de morro que travessa la pila de dalt
    wreck((0.42, -1.22, 4.07), (0.88, 0.08, 0.75), "MAT_CarRust", 79, 0.75, "t.tr", 0.86, True)
    for x in (-1.72, 1.70):
        ibeam((x, -0.14, 0), (x + 0.03, -0.14, 4.7 + 0.3 * (x > 0)), 0.20, 0.16, MELT, up=(1, 0, 0))
        ibeam((x * 1.05, -4.0, 0.10), (x, -0.20, 4.25), 0.20, 0.16, RUST)
        box((0.6, 0.5, 0.34), (x * 1.05, -4.0, 0.12), "MAT_KcConcreteStained", 0.03, (0, 0, 0.2))
    A.beam((-1.95, -0.16, 3.32), (1.95, -0.16, 3.42), 0.14, 0.16, SLEEPER)
    A.beam((-1.95, -2.02, 2.36), (1.95, -2.02, 2.30), 0.12, 0.14, SLEEPER)
    chain((-1.80, -3.62, 0.62), (1.72, -1.55, 3.0), 0.04, 0.20)
    chain((1.78, -3.62, 0.66), (-1.74, -1.60, 2.95), 0.04, 0.20)
    for x, y, a in ((-1.45, -3.95, 0.2), (1.35, -3.92, 0.5)):
        A.tyre((x * 0.6, y + 0.0, 0.10), (0, 0, a))
        A.tyre((x * 0.6 + 0.05, y - 0.02, 0.30), (0, 0, a))
    for i in range(5):
        x = -1.5 + 0.72 * i
        spike((x, -3.30, 0.55), (x + 0.12 * (i - 2), -4.45, 1.25 + 0.2 * (i % 2)), 0.045, RAIL if i % 2 else SLEEPER, 0.32)
    bull_skull((-0.85, -2.12, 3.02), 1.25, -0.1)
    A.beam((-0.85, -2.02, 2.2), (-0.85, -2.0, 3.15), 0.10, 0.10, SLEEPER)
    fire_bowl(-1.0, -1.10, 3.04, 0.36, 0.75, 8)
    solid((3.9, 3.7, 1.15), (0, -1.88, 0.575))
    solid((3.9, 3.1, 1.15), (0, -1.60, 1.72))
    solid((3.9, 1.75, 1.15), (0, -0.95, 2.87))
    solid((2.2, 1.6, 1.5), (0.6, -1.0, 4.2))


@asset("HOR_RemateChatarra", "Remat de ferralla per a cornisa", "modul", "horda", budget=9000)
def remate():
    """Cresta de 4 m per posar damunt d'una cornisa o d'un ampit; 0,5 m de fons, amb els puntals cap a +Y."""
    rng = Random(21)
    A.beam((-2.0, 0.02, 0.09), (2.0, 0.02, 0.09), 0.22, 0.18, SLEEPER)
    ibeam((-1.98, 0.14, 0.72), (1.98, 0.14, 0.80), 0.12, 0.10, RUST)
    x, i = -1.88, 0
    while x < 1.95:
        t = 1 - abs(x) / 2.1
        h = 1.0 + 1.25 * t + rng.uniform(-0.18, 0.25)
        spike((x, 0.06, 0.05), (max(-1.96, min(1.96, x * 1.04)), 0.02 - 0.10 * rng.random(), h), rng.uniform(0.035, 0.055), (SLEEPER, RAIL, RUST)[i % 3], 0.35)
        x += rng.uniform(0.17, 0.28)
        i += 1
    A.tin("s", -1.98, -0.95, 0.075, 0.10, ragged(0.85, 1.25, 11), TIN_RUST, 81)
    scrap(1.1, 1.0, (-0.58, -0.09, 0.65), SHEET, (0.04, 0.08, 0), 82)
    scrap(1.0, 1.1, (0.60, -0.10, 0.66), RED, (0.04, -0.10, 0), 83)
    A.tin("s", 0.98, 1.98, 0.085, 0.10, ragged(0.75, 1.2, 12), TIN_ZINC, 84)
    daub("s", [(1.1, 0.35), (1.4, 0.62), (1.85, 0.82)], 0.13, 0.115)
    daub("s", [(1.15, 0.80), (1.45, 0.56), (1.75, 0.28)], 0.12, 0.118)
    bull_skull((0.0, -0.20, 1.42), 1.65, 0.04, 1.15)
    A.beam((0, 0.0, 0.1), (0, 0.0, 1.75), 0.12, 0.12, RUST)
    for q, mat in ((-1, HORN), (1, HORN)):
        horn((q * 1.45, 0.0, 0.55), (q * 1.92, -0.35, 1.95), 0.10, (q * 0.18, -0.12, 0), BONE)
        horn((q * 1.10, 0.0, 0.70), (q * 1.32, -0.40, 1.75), 0.08, (q * 0.15, -0.12, 0), BONE)
    # Llanda, matrícules i puntals que descansen al terrat
    turn([(0, 0.05), (0.07, 0.05), (0.09, 0.0), (0.17, 0.0), (0.20, 0.09), (0.225, 0.09), (0.225, -0.08), (0, -0.08)], RUST, (-1.42, -0.14, 0.62), (pi / 2, 0, 0), 14)
    for i, u in enumerate((-0.75, 0.7)):
        number_plate((u, -0.125, 0.36), (0, 0.12 * (i * 2 - 1), 0), 1.0, 90 + i)
    for u in (-1.3, 0.35, 1.45):
        A.beam((u, 0.12, 0.98), (u + 0.05, 1.15, 0.05), 0.08, 0.10, SLEEPER)
        A.beam((u, 0.08, 0.10), (u + 0.05, 1.22, 0.07), 0.08, 0.10, SLEEPER)
        A.tyre((u + 0.05, 1.05, 0.215), (0, 0, u), 0.30, 0.19)
    chain((-1.9, -0.13, 0.98), (-0.1, -0.16, 0.82), 0.16, 0.11)
    chain((0.1, -0.16, 0.82), (1.9, -0.13, 0.95), 0.18, 0.11)
    torch(1.72, 0.10, 0.1, 1.45, (0.08, 0.0), 4)
    solid((4, 0.5, 1.5), (0, 0, 0.75))
