"""Infraestructura de carretera: ponts, senyals d'autopista, peatge i línia elèctrica.

La calçada va al llarg de X a `KC_PuentePiedra` (22 m), `KC_PasoElevado` (16 m) i
`KC_Guardarrail` (4 m), que es repeteixen en aquest eix. A `KC_PorticoAutopista`,
`KC_Peaje` i `KC_BocaTunel` els cotxes hi passen al llarg de Y.
"""
from city_parts import *  # noqa: F401,F403

RUBBLE, ROAD = "MAT_KcStoneCourse", "MAT_KcAsphalt"
GALV = "MAT_KcCorrugatedZinc"
BLUE, WHITE_SIGN, YELLOW = "MAT_KcSignBlue", "MAT_KcSignWhite", "MAT_KcMetalYellow"


@asset("KC_PuentePiedra", "Pont de pedra de dos ulls", "infra", "rural")
def puente_piedra():
    half, w, deck, r, spring = 11.0, 2.6, 4.6, 3.3, 0.75
    centres = (-4.55, 4.55)
    pts = [(-half, deck), (-half, 0)]
    for c in centres:
        pts += [(c - r, 0)] + [(c - r * cos(pi * i / 16), spring + r * sin(pi * i / 16)) for i in range(17)] + [(c + r, 0)]
    pts += [(half, 0), (half, deck)]
    add(flat("s", pts, -w, w, RUBBLE, "Pont"))
    for s in (-1, 1):
        for c in centres:
            n = 19
            for i in range(n):
                a = pi * (i + 0.5) / n
                key = i == n // 2
                with group((c, s * w, spring), (0, pi / 2 - a, 0)):
                    box((pi * r / n * 1.06, 0.16 if not key else 0.24, 0.52 if not key else 0.66), (0, 0, r + (0.27 if not key else 0.32)), STONE, 0.03, segs=1)
        # Tallamars del pilar i dels estreps.
        for x, d, z1 in ((0, 1.35, 3.0), (-9.6, 0.5, 4.2), (9.6, 0.5, 4.2)):
            hw = 1.12 if x == 0 else 0.9
            add(loft([[(x - hw * k, s * (w - 0.1), z), (x + hw * k, s * (w - 0.1), z), (x + (0.02 if x == 0 else hw * k), s * (w + d * k), z), (x - (0.02 if x == 0 else hw * k), s * (w + d * k), z)]
                      for k, z in ((1.08, 0), (1.0, 0.4), (1.0, z1), (0.25, z1 + 0.75))], "Tallamar", RUBBLE))
            solid((1.3 if x == 0 else 1.8, d, z1), (x, s * (w + d / 2), z1 / 2))
        # Imposta, ampit i coronament amb un tram caigut.
        for i in range(11):
            box((1.985, 0.50, 0.20), (-10 + 2 * i, s * (w - 0.02), deck - 0.06), STONE, 0.03, segs=1)
        for i in range(11):
            x = -10 + 2 * i
            if (s, i) == (-1, 7):
                stone_h = 0.35
            else:
                stone_h = 0.80
                box((1.97, 0.52, 0.17), (x, s * (w - 0.21), deck + 0.86), STONE, 0.04, (0, 0.004 * (i % 3 - 1), 0.006 * (i % 2)), 1)
            box((1.985, 0.40, stone_h), (x, s * (w - 0.21), deck + stone_h / 2), RUBBLE, 0.03, segs=1)
            solid((2.0, 0.42, stone_h + 0.15), (x, s * (w - 0.21), deck + (stone_h + 0.15) / 2))
    # Calçada de llosa amb roderes i carener central.
    rng = Random(3)
    for i in range(22):
        for j in range(6):
            box((0.985, 0.69, 0.16), (-10.5 + i + (0.25 if j % 2 else -0.0) * (0 < i < 21), -1.75 + 0.70 * j, deck + 0.02 + rng.uniform(-0.015, 0.015) - (0.02 if j in (1, 4) else 0)), "MAT_KcLimestoneDark" if rng.random() < 0.6 else STONE, 0.0, (rng.uniform(-0.008, 0.008), 0, 0))
    solid((22, 4.4, 0.5), (0, 0, deck - 0.15))
    solid((2.3, 5.2, 4.2), (0, 0, 2.1))
    for s in (-1, 1):
        solid((3.0, 5.2, 4.2), (s * 9.4, 0, 2.1))
        for c in centres:
            solid((1.0, 5.2, 1.4), (c + s * 2.95, 0, 3.5))
    debris(6.0, -4.4, 1.0, 0.3, 4, 12, (STONE, RUBBLE, STONE))


@asset("KC_PasoElevado", "Pas elevat d'autopista, tram de 16 m", "modul", "comu", budget=9000)
def paso_elevado():
    half, w, deck = 8.0, 5.0, 6.6
    conc = "MAT_KcConcreteCold"
    # Tauler, bigues doble T i cartel·les.
    box((15.99, 2 * w, 0.30), (0, 0, deck - 0.25), CONCRETE, 0.03)
    box((15.97, 2 * w - 1.0, 0.10), (0, 0, deck - 0.06), ROAD, 0.0)
    for y in (-3.6, -1.2, 1.2, 3.6):
        prof = [(-0.36, 0), (0.36, 0), (0.36, 0.20), (0.12, 0.34), (0.12, 0.85), (0.42, 0.98), (0.42, 1.10), (-0.42, 1.10), (-0.42, 0.98), (-0.12, 0.85), (-0.12, 0.34), (-0.36, 0.20)]
        for x0, x1 in ((-7.99, -0.03), (0.03, 7.99)):
            add(loft([[(x, y + a, deck - 1.47 + b) for a, b in prof] for x in (x0, x1)], "Biga", CONCRETE))
        for x in (-0.45, 0.45):
            box((0.40, 0.50, 0.10), (x, y, deck - 1.50), DARK, 0.01)
    add(loft([[(-0.95, y, z0), (0.95, y, z0), (0.95, y, deck - 1.54), (-0.95, y, deck - 1.54)] for y, z0 in ((-4.6, deck - 2.05), (-2.6, deck - 2.75), (2.6, deck - 2.75), (4.6, deck - 2.05))], "Capçal", conc))
    L._finish_part(P[-1], conc, 0.04, 1)
    for y in (-2.0, 2.0):
        cyl(0.62, deck - 2.5, (0, y, (deck - 2.5) / 2), conc, segs=22, bevel=0.0)
        turn([(0.62, 0.0), (0.95, 0.0), (0.95, 0.30), (0.66, 0.42)], CONCRETE, (0, y, 0), segs=22)
        solid((1.3, 1.3, deck - 2.4), (0, y, (deck - 2.4) / 2))
    # Barreres New Jersey, una de trencada, i junta de dilatació.
    nj = [(-0.30, 0), (0.30, 0), (0.30, 0.08), (0.12, 0.33), (0.08, 0.85), (-0.08, 0.85), (-0.12, 0.33), (-0.30, 0.08)]
    for s in (-1, 1):
        for i in range(4):
            x = -6.0 + 4 * i
            if (s, i) == (-1, 2):
                add(loft([[(xx, s * 4.66 + a, deck - 0.12 + b * k) for a, b in nj] for xx, k in ((x - 1.98, 1.0), (x - 1.1, 0.95), (x - 0.75, 0.42), (x - 0.2, 0.30))], "Barrera", CONCRETE))
                for a in (0.0, 0.35, 0.7):
                    pipe([(x - 0.4 + a * 0.4, s * 4.66, deck - 0.2), (x - 0.1 + a * 0.5, s * 4.70, deck + 0.4), (x + 0.2 + a * 0.6, s * 4.8, deck + 0.45 - a * 0.3)], 0.010, RUST, 0.1, 5)
                solid((1.8, 0.6, 0.85), (x - 1.1, s * 4.66, deck + 0.30))
                continue
            add(loft([[(xx, s * 4.66 + a, deck - 0.12 + b) for a, b in nj] for xx in (x - 1.985, x + 1.985)], "Barrera", CONCRETE))
            solid((4.0, 0.6, 0.85), (x, s * 4.66, deck + 0.30))
        for x in (-5, 3):
            pipe([(x, s * 4.75, deck - 0.45), (x, s * 5.05, deck - 0.55), (x, s * 5.05, deck - 1.0)], 0.06, "MAT_KcCastIron", 0.08, 8)
        for i in range(6):
            box((1.5, 0.12, 0.012), (-7 + 2.8 * i, s * 3.9, deck - 0.004), CONCRETE, 0.0)
    for i in range(4):
        box((1.9, 0.12, 0.012), (-6 + 4 * i, 0, deck - 0.004), CONCRETE, 0.0)
    box((0.22, 8.9, 0.03), (0, 0, deck - 0.0), RUST, 0.0)
    solid((16, 10, 1.55), (0, 0, deck - 0.775))
    solid((1.9, 8.6, 0.9), (0, 0, deck - 2.0))


@asset("KC_VallaPublicitaria", "Tanca publicitària de carretera", "infra", "rural", budget=6000)
def valla():
    w, h, z = 8.0, 3.2, 2.6
    for x in (-3.0, 0.0, 3.0):
        for sx in (-1, 1):
            box((0.10, 0.16, z + h + 0.1), (x + sx * 0.09, 0.22, (z + h + 0.1) / 2), RUST, 0.008)
        bar((x, 0.25, z + h - 0.5), (x, 1.9, 0.05), 0.10, 0.10, RUST, 0.006)
        bar((x, 0.25, z + 0.3), (x, 1.05, z * 0.72 - 0.05), 0.06, 0.06, RUST, 0.0)
        for y in (0.22, 1.9):
            box((0.6, 0.55, 0.26), (x, y, 0.10), CONCRETE, 0.03)
            solid((0.35, 0.35, 2.6), (x, y, 1.3)) if y < 1 else None
    for k in range(4):
        box((w, 0.07, 0.10), (0, 0.10, z + 0.35 + k * 0.85), RUST, 0.0)
    # Plafons de planxa, un de despenjat.
    n = 8
    for i in range(n):
        x = -w / 2 + w / n * (i + 0.5)
        if i == 6:
            with group((x - 0.45, 0.02, z + h * 0.98), (0.05, 0.16, 0)):
                box((w / n - 0.02, 0.035, h - 0.06), (0.45, 0, -h / 2), "MAT_KcMetalCream", 0.004)
            continue
        box((w / n - 0.012, 0.035, h - 0.04), (x, 0.03 + 0.006 * (i % 2), z + h / 2), "MAT_KcMetalCream", 0.004)
        box((w / n - 0.012, 0.012, 0.80), (x, 0.008, z + 0.44), "MAT_KcSignRed", 0.0)
    for s in (-1, 1):
        box((w + 0.16, 0.12, 0.10), (0, 0.03, z + h / 2 + s * (h / 2 + 0.03)), "MAT_KcMetalGrey", 0.01)
        box((0.10, 0.12, h + 0.1), (s * (w / 2 + 0.03), 0.028, z + h / 2), "MAT_KcMetalGrey", 0.01)
    text("LIMONES", (-1.45, 0.002, z + 1.95), 0.72, "MAT_KcSignGreen", 0.03)
    text("LA HUERTA", (-1.45, 0.002, z + 1.10), 0.62, "MAT_KcSignGreen", 0.03)
    text("El sabor de Murcia", (-1.45, -0.004, z + 0.32), 0.34, WHITE_SIGN, 0.03)
    # Llimona pintada: planxa retallada amb la fulla.
    lemon = [(1.52 + (0.50 + 0.10 * abs(cos(a)) ** 6) * cos(a) * 1.25, z + 1.95 + 0.52 * sin(a)) for a in [tau * i / 28 for i in range(28)]]
    add(flat("s", lemon, 0.0, 0.03, YELLOW, "Llimona"))
    add(flat("s", [(1.75, z + 2.42), (2.05, z + 2.75), (2.45, z + 2.80), (2.25, z + 2.50)], 0.0, 0.035, "MAT_KcSignGreen", "Fulla"))
    box((7.6, 0.55, 0.04), (0, 0.42 - 0.95, z - 0.28), GALV, 0.0)
    for x in (-3.0, 0.0, 3.0):
        bar((x, 0.2, z - 0.33), (x, -0.80, z - 0.33), 0.06, 0.06, RUST, 0.0)
    for x in (-2.6, 0.0, 2.6):
        pipe([(x, -0.72, z - 0.26), (x, -0.95, z - 0.05), (x, -0.90, z + 0.10)], 0.018, IRON, 0.05, 6)
        box((0.34, 0.16, 0.14), (x, -0.86, z + 0.14), "MAT_KcMetalGrey", 0.02, (0.6, 0, 0))
        anchor("light", (x, -0.8, z + 0.25))
    anchor("sign", (0, 0, z + h / 2), 0, w, h)
    ladder("n", 3.75, -0.16, 0.0, z + 0.2, 0.36, RUST)


@asset("KC_PorticoAutopista", "Pòrtic de senyalització d'autopista", "infra", "comu", budget=9000)
def portico():
    span, z0, z1, d = 7.6, 6.3, 7.4, 0.45
    for s in (-1, 1):
        for x in (s * span - 0.35, s * span + 0.35):
            box((0.20, 0.20, z1 + 0.1), (x, 0, (z1 + 0.1) / 2), GALV, 0.012)
        for k in range(8):
            a, b = (-0.35, 0.35) if k % 2 else (0.35, -0.35)
            bar((s * span + a, 0, 0.7 + 0.78 * k), (s * span + b, 0, 0.7 + 0.78 * (k + 1)), 0.06, 0.06, GALV, 0.0)
        box((1.5, 0.9, 0.55), (s * span, 0, 0.27), CONCRETE, 0.04)
        solid((1.5, 0.9, 0.6), (s * span, 0, 0.3))
        solid((0.95, 0.25, 7.4), (s * span, 0, 3.7))
    for y in (-d, d):
        for z in (z0, z1):
            box((2 * span + 1.2, 0.10, 0.10), (0, y, z), GALV, 0.006)
        n = 14
        for i in range(n):
            xa, xb = -span + 2 * span * i / n, -span + 2 * span * (i + 1) / n
            bar((xa, y, z0 if i % 2 else z1), (xb, y, z1 if i % 2 else z0), 0.05, 0.05, GALV, 0.0)
    for i in range(8):
        x = -span + 2 * span * i / 7
        for z in (z0, z1):
            box((0.06, 2 * d, 0.06), (x, 0, z), GALV, 0.0)
    for s in (-1, 1):
        for z in (z0, z1):
            box((0.95, 2 * d + 0.12, 0.12), (s * span, 0, z), GALV, 0.008)
    # Tres plafons; el de sortida, una mica penjat.
    def panel(x, w, h, z, tilt, board, lines, exit_=None):
        with group((x, -d - 0.11, z), (0, tilt, 0)):
            box((w, 0.05, h), (0, 0, 0), board, 0.01)
            for s in (-1, 1):
                box((w - 0.12, 0.012, 0.05), (0, -0.028, s * (h / 2 - 0.09)), WHITE_SIGN, 0.0)
                box((0.05, 0.012, h - 0.13), (s * (w / 2 - 0.09), -0.0285, 0), WHITE_SIGN, 0.0)
                bar((s * w * 0.3, 0.05, -h / 2 + 0.1), (s * w * 0.3, 0.05, h / 2 - 0.1), 0.07, 0.06, GALV, 0.0)
            for words, size, zz in lines:
                text(words, (0, -0.032, zz), size, WHITE_SIGN, 0.02)
            if exit_:
                box((0.98, 0.05, 0.42), (w / 2 - 0.55, 0.002, h / 2 + 0.24), board, 0.01)
                text(exit_, (w / 2 - 0.55, -0.026, h / 2 + 0.13), 0.22, WHITE_SIGN, 0.02)

    def arrow(x, z, down=True):
        q = -1 if down else 1
        add(flat("s", [(x - 0.07, z - q * 0.28), (x + 0.07, z - q * 0.28), (x + 0.07, z), (x + 0.22, z), (x, z + q * 0.30), (x - 0.22, z), (x - 0.07, z)], d + 0.13, d + 0.155, WHITE_SIGN, "Fletxa"))
    panel(-4.3, 4.6, 2.3, 7.0, 0.0, BLUE, (("MURCIA", 0.42, 0.45), ("Alicante", 0.34, -0.12)))
    panel(0.75, 4.4, 2.3, 7.0, 0.0, BLUE, (("CARTAGENA", 0.42, 0.45), ("San Javier", 0.34, -0.12)))
    panel(5.0, 3.0, 1.7, 6.85, 0.05, WHITE_SIGN, ())
    with group((5.0, -d - 0.11, 6.85), (0, 0.05, 0)):
        box((2.86, 0.012, 1.56), (0, -0.030, 0), "MAT_KcSignGreen", 0.0)
        text("El Raso", (0, -0.036, 0.12), 0.40, WHITE_SIGN, 0.02)
        text("500 m", (0, -0.036, -0.45), 0.32, WHITE_SIGN, 0.02)
    for x in (-5.2, -3.4, 0.75):
        arrow(x, 6.42)
    # Passarel·la de manteniment i escala.
    box((2 * span, 0.62, 0.05), (0, 0.02, z0 + 0.08), "MAT_KcCorrugatedRust", 0.0)
    ladder("e", 0, span + 0.36, 2.4, z1, 0.40, GALV)
    anchor("sign", (-4.3, -0.65, 7.0), 0, 4.6, 2.3)
    anchor("sign", (0.75, -0.65, 7.0), 0, 4.4, 2.3)


@asset("KC_Peaje", "Peatge d'autopista de dos carrils", "infra", "comu", budget=12000)
def peaje():
    # Tres illetes, dues cabines i marquesina; els carrils fan 3,4 m.
    islands = (-4.9, 0.0, 4.9)
    for i, x in enumerate(islands):
        pts = [(x - 0.75, -3.6), (x - 0.45, -4.3), (x, -4.55), (x + 0.45, -4.3), (x + 0.75, -3.6), (x + 0.75, 3.9), (x + 0.4, 4.3), (x - 0.4, 4.3), (x - 0.75, 3.9)]
        add(prism_xy(pts, 0, 0.22, CONCRETE))
        solid((1.5, 8.6, 0.22), (x, -0.1, 0.11))
        for y in (-2.7, 2.9):
            box((0.32, 0.32, 5.0), (x, y, 2.7), "MAT_KcMetalCream", 0.02)
            box((0.52, 0.52, 0.30), (x, y, 0.36), CONCRETE, 0.03)
            solid((0.5, 0.5, 5.0), (x, y, 2.5))
        cyl(0.13, 1.0, (x, -3.95, 0.70), YELLOW, segs=16)
        cyl(0.135, 0.16, (x, -3.95, 0.80), DARK, segs=16)
        ball(0.13, (x, -3.95, 1.20), YELLOW, (1, 1, 0.45), 14)
        solid((0.3, 0.3, 1.25), (x, -3.95, 0.62))
    # Marquesina.
    box((13.2, 8.2, 0.10), (0, 0.1, 5.24), DARK, 0.0)
    for y in (-2.7, 2.9):
        box((12.6, 0.18, 0.30), (0, y, 5.08), RUST, 0.008)
    for x in [-6 + 1.5 * i for i in range(9)]:
        box((0.08, 7.9, 0.14), (x, 0.1, 5.16), RUST, 0.0)
    for s in (-1, 1):
        box((13.5, 0.12, 0.90), (0, 0.1 + s * 4.15, 5.52), CONCRETE, 0.012)
        box((0.12, 8.18, 0.90), (s * 6.69, 0.1, 5.52), CONCRETE, 0.012)
        box((13.53, 0.13, 0.12), (0, 0.1 + s * 4.155, 5.10), BLUE, 0.008)
    text("PEAJE", (0, -4.115, 5.36), 0.50, WHITE_SIGN, 0.04)
    anchor("sign", (0, -4.12, 5.55), 0, 3, 0.8)
    solid((13.5, 8.4, 0.9), (0, 0.1, 5.52))
    # Semàfors de carril sota la marquesina.
    for x, lamp in ((-2.45, "MAT_KcSignGreen"), (2.45, "MAT_KcSignRed")):
        box((0.70, 0.16, 0.70), (x, -4.0, 4.55), "MAT_KcMetalBlack", 0.02)
        for sx in (-1, 1):
            bar((x + sx * 0.25, -4.0, 4.88), (x + sx * 0.25, -4.0, 5.2), 0.04, 0.04, IRON, 0.0)
        cyl(0.22, 0.03, (x, -4.09, 4.55), lamp, (pi / 2, 0, 0), 18)
        ring(0.24, 0.018, (x, -4.09, 4.55), IRON, (pi / 2, 0, 0), 20, 6)
        box((0.50, 0.12, 0.10), (x, 0.1, 5.14), "MAT_KcMetalGrey", 0.01)
        anchor("light", (x, 0.1, 4.95))
    # Cabines amb vidres, taulell i porta.
    for x, broken in ((0.0, False), (4.9, True)):
        z = 0.22
        box((1.30, 2.3, 0.10), (x, 0, z + 0.05), CONCRETE, 0.01)
        for s in (-1, 1):
            box((1.24, 0.07, 1.0), (x, s * 1.08, z + 0.60), "MAT_KcMetalBlue", 0.01)
            box((1.24, 0.05, 1.12), (x, s * 1.08, z + 1.68), "MAT_GlassDirty" if not (broken and s < 0) else DARK, 0.0) if not (broken and s < 0) else None
            for sx in (-1, 1):
                box((0.07, 0.09, 2.2), (x + sx * 0.60, s * 1.08, z + 1.2), "MAT_KcMetalGrey", 0.006)
        for sx in (-1, 1):
            box((0.05, 1.30 if sx > 0 else 2.08, 1.0), (x + sx * 0.60, -0.40 if sx > 0 else 0, z + 0.60), "MAT_KcMetalBlue", 0.01)
            box((0.04, 1.24 if sx > 0 else 2.0, 1.10), (x + sx * 0.60, -0.42 if sx > 0 else 0, z + 1.68), "MAT_GlassDirty", 0.0)
            box((0.10, 2.1, 0.06), (x + sx * 0.60, 0, z + 1.12), "MAT_KcMetalGrey", 0.006)
        box((0.045, 0.74, 2.06), (x + 0.64, 0.64, z + 1.12), "MAT_KcMetalBlue", 0.01)
        box((0.05, 0.03, 0.14), (x + 0.675, 0.36, z + 1.05), STEEL, 0.004)
        box((1.60, 2.62, 0.16), (x, 0, z + 2.38), "MAT_KcMetalCream", 0.03)
        box((0.50, 1.5, 0.05), (x - 0.32, -0.2, z + 0.98), "MAT_KcPlanksGrey", 0.006)
        box((0.32, 0.30, 0.26), (x - 0.32, -0.3, z + 1.13), "MAT_KcMetalGrey", 0.02)
        box((0.30, 0.30, 0.5), (x + 0.1, 0.1, z + 0.35), DARK, 0.03)
        solid((1.35, 2.35, 2.5), (x, 0, z + 1.25))
        anchor("door", (x + 0.68, 0.64, z), 90, 0.75, 2.05)
        aircon("n", x, 1.12, z + 1.85) if not broken else None
    # Barreres: una alçada, l'altra partida a terra.
    for x, up in ((0.35, True), (-4.5, False)):
        box((0.34, 0.34, 1.0), (x, 1.9, 0.72), YELLOW, 0.02)
        solid((0.34, 0.34, 1.1), (x, 1.9, 0.6))
        a = 1.35 if up else 0.0
        with group((x, 1.70, 1.05), (0, -a, 0)):
            ln = 2.9 if up else 1.3
            for i in range(int(ln / 0.36)):
                box((0.36, 0.05, 0.11), (0.18 + 0.36 * i, 0, 0), "MAT_KcSignRed" if i % 2 else WHITE_SIGN, 0.004)
    with group((-2.3, 1.2, 0.06), (0, 0, 0.5)):
        for i in range(4):
            box((0.36, 0.11, 0.05), (0.18 + 0.36 * i, 0, 0), "MAT_KcSignRed" if i % 2 else WHITE_SIGN, 0.004)


@asset("KC_Guardarrail", "Tanca de seguretat, tram de 4 m", "modul", "comu", prop=True, budget=2500)
def guardarrail():
    prof = [(0.0, 0.0), (0.055, 0.03), (0.075, 0.075), (0.055, 0.115), (0.0, 0.155), (0.055, 0.195), (0.075, 0.235), (0.055, 0.28), (0.0, 0.31)]
    rows = []
    for i in range(17):
        x = -2.0 + 4.0 * i / 16
        dent = 0.16 * max(0.0, 1 - abs(x - 0.75) / 0.8) ** 2
        rows.append([(x, -0.10 - a + dent, 0.44 + b - dent * 0.25) for a, b in prof] + [(x, -0.095 - a + dent + 0.004, 0.44 + b - dent * 0.25) for a, b in reversed(prof)])
    L._shade(add(loft(rows, "Banda", GALV)), 50.0)
    for x, lean in ((-1.0, 0.0), (1.0, 0.13)):
        with group((x, 0.02, 0), (-lean, 0, 0)):
            box((0.10, 0.012, 0.95), (0, 0.05, 0.36), GALV, 0.0)
            for s in (-1, 1):
                box((0.012, 0.07, 0.95), (s * 0.05, 0.02, 0.36), GALV, 0.0)
            box((0.09, 0.16, 0.22), (0, -0.06, 0.60), GALV, 0.006)
            cyl(0.018, 0.03, (0, -0.125, 0.595), RUST, (pi / 2, 0, 0), 6)
    box((0.07, 0.03, 0.11), (-1.0, -0.13, 0.80), "MAT_KcSignRed", 0.004)
    solid((4.0, 0.24, 0.80), (0, -0.06, 0.40))


@asset("KC_TorreElectrica", "Torre d'alta tensió", "infra", "comu", budget=9000)
def torre_electrica():
    def corner(z):
        return 1.95 - 1.45 * min(z, 15.0) / 15.0 if z < 15 else 0.50 - 0.18 * (z - 15) / 7.0
    mat, thin = GALV, 0.06
    levels = [0.25, 3.2, 5.9, 8.3, 10.5, 12.4, 14.0, 15.4, 17.0, 18.6, 20.2, 22.0]
    signs = ((-1, -1), (1, -1), (1, 1), (-1, 1))
    for z0, z1 in zip(levels, levels[1:]):
        a, b = corner(z0), corner(z1)
        for i, (sx, sy) in enumerate(signs):
            tx, ty = signs[(i + 1) % 4]
            bar((sx * a, sy * a, z0), (sx * b, sy * b, z1), 0.13, 0.13, mat, 0.0)
            bar((sx * a, sy * a, z0), (tx * b, ty * b, z1), thin, thin, mat, 0.0)
            bar((tx * a, ty * a, z0), (sx * b, sy * b, z1), thin, thin, mat, 0.0)
            bar((sx * b, sy * b, z1), (tx * b, ty * b, z1), thin, thin, mat, 0.0)
    for sx, sy in signs:
        box((0.75, 0.75, 0.50), (sx * 1.95, sy * 1.95, 0.20), CONCRETE, 0.05)
        solid((0.75, 0.75, 2.6), (sx * 1.9, sy * 1.9, 1.3))
    # Tres creuetes amb cadenes d'aïlladors; una amb el braç vençut.
    for z, reach in ((15.4, 4.0), (18.6, 3.3), (21.6, 2.4)):
        r = corner(z)
        for s in (-1, 1):
            drop = 0.9 if (s, z) == (1, 15.4) else 0.0
            tip = Vector((s * reach, 0, z - drop))
            for sy in (-1, 1):
                bar((s * r, sy * r, z), tip, 0.08, 0.08, mat, 0.0)
                bar((s * r, sy * r, z + 0.95 if z < 21 else z + 0.4), tip, 0.06, 0.06, mat, 0.0)
                for t in (0.33, 0.66):
                    q0 = Vector((s * r, sy * r, z)).lerp(tip, t)
                    q1 = Vector((s * r, sy * r, z + (0.95 if z < 21 else 0.4))).lerp(tip, t)
                    bar(q0, q1, 0.045, 0.045, mat, 0.0)
            q0, q1 = Vector((s * r, -r, z)).lerp(tip, 0.5), Vector((s * r, r, z)).lerp(tip, 0.5)
            bar(q0, q1, 0.045, 0.045, mat, 0.0)
            prof = [(0, 0.05), (0.02, 0.05)]
            for k in range(7):
                prof += [(0.03, -0.04 - 0.14 * k), (0.12, -0.10 - 0.14 * k), (0.03, -0.12 - 0.14 * k)]
            prof += [(0.02, -1.12), (0, -1.12)]
            turn(prof, "MAT_KcTileGreen", tip, segs=9)
            if not drop:
                for sy in (-1, 1):
                    cable(tip + Vector((0, 0, -1.1)), tip + Vector((0.15 * s, sy * 2.2, -1.45 - 0.5 * (s > 0))), 0.10, 0.018)
            else:
                cable(tip + Vector((0, 0, -1.1)), (s * reach + 0.3, -0.5, 7.5), -0.2, 0.018)
    bar((0, 0, 21.9), (0, 0, 23.6), 0.09, 0.09, mat, 0.0)
    for sx, sy in signs:
        bar((sx * 0.32, sy * 0.32, 22.0), (0, 0, 23.0), 0.07, 0.07, mat, 0.0)
    # Placa de perill, muntada sobre dos travessers.
    f("s", 0, 1.64, 3.2, 3.4, 0.05, 0.07, mat, 0.0)
    f("s", 0, 1.675, 3.2, 0.80, 0.03, 0.55, "MAT_KcMetalYellow", 0.006)
    text("PELIGRO", (0, -1.695, 3.24), 0.13, DARK, 0.012)
    text("ALTA TENSIÓN", (0, -1.695, 3.06), 0.075, DARK, 0.012)


@asset("KC_BocaTunel", "Boca de túnel de carretera", "infra", "comu", budget=10000)
def boca_tunel():
    r, spring, d0, d1 = 4.2, 2.2, 0.0, 9.0
    n = 20
    arc = [(-r, 0.0)] + [(-r * cos(pi * i / n), spring + r * 0.92 * sin(pi * i / n)) for i in range(n + 1)] + [(r, 0.0)]
    outer = [(8.4, 0), (8.4, 4.6), (6.6, 6.2), (5.6, 7.6), (-5.6, 7.6), (-6.6, 6.2), (-8.4, 4.6), (-8.4, 0)]
    add(flat("s", arc + outer, -0.7, 0.0, CONCRETE, "Front"))
    # Volta interior: lloses de formigó amb junta cada 3 m.
    thick = [((r + 0.45) * (a / r), b + (0.45 if b > spring else 0)) for a, b in arc]
    for k in range(3):
        y0, y1 = 0.62 + k * 3.0, 0.62 + (k + 1) * 3.0 - 0.03
        ring_ = [(a * 1.004 if abs(a) >= r else a, b) for a, b in arc] + list(reversed(thick))
        add(flat("s", ring_, -y1, -y0, "MAT_KcConcreteStained" if k % 2 else CONCRETE, "Volta"))
    # Dovelles, coronament i ales de contenció.
    for i in range(17):
        a = pi * (i + 0.5) / 17
        with group((-r * cos(a), -0.02, spring + r * 0.92 * sin(a)), (0, pi / 2 - (pi - a), 0)):
            box((0.80, 0.24, 0.58 if i != 8 else 0.80), (0, 0, 0.31 if i != 8 else 0.42), STONE, 0.04)
    for s in (-1, 1):
        box((0.62, 0.24, spring), (s * (r + 0.30), -0.02, spring / 2), STONE, 0.04)
        for (xa, za), (xb, zb) in (((5.6, 7.6), (6.6, 6.2)), ((6.6, 6.2), (8.4, 4.6))):
            bar((s * xa, 0.35, za + 0.06), (s * xb, 0.35, zb + 0.06), 1.0, 0.20, STONE, 0.03)
        # Ala que baixa cap endavant.
        add(loft([[(s * 8.0, y, 0), (s * 8.6, y, 0), (s * 8.6, y, z), (s * 8.0, y, z)] for y, z in ((0.1, 4.6), (-5.5, 1.3))], "Ala", CONCRETE))
        bar((s * 8.3, 0.0, 4.68), (s * 8.3, -5.55, 1.36), 0.80, 0.16, STONE, 0.03)
        solid((0.6, 2.8, 3.8), (s * 8.3, -1.4, 1.9))
        solid((0.6, 2.8, 2.2), (s * 8.3, -4.1, 1.1))
        solid((4.0, 0.8, 6.5), (s * 6.4, 0.35, 3.25))
        solid((0.6, 9.0, 4.2), (s * (r + 0.3), 5.1, 2.1))
        solid((1.4, 9.6, 1.2), (s * 3.45, 4.8, 5.4))
        # Vorera de servei i canal.
        box((0.75, 9.5, 0.24), (s * 3.80, 4.87, 0.12), CONCRETE, 0.02)
        solid((0.75, 9.5, 0.24), (s * 3.80, 4.87, 0.12))
        # Làmpades de la volta: una penja.
        for k in range(3):
            y = 2.0 + 2.9 * k
            hang = 0.35 if (s, k) == (1, 1) else 0.0
            with group((s * 2.55, y, 5.10 + 0.0), (0, s * (0.65 + hang), 0)):
                box((0.26, 1.10, 0.14), (0, 0, 0), "MAT_KcMetalGrey", 0.02)
                box((0.18, 1.0, 0.03), (0, 0, -0.08), "MAT_KcLampSodium" if (s, k) in ((-1, 0), (1, 0)) else "MAT_GlassDirty", 0.0)
            for q in (-0.35, 0.35):
                bar((s * 2.58, y + q, 5.13), (s * 2.85, y + q, 5.52), 0.04, 0.04, IRON, 0.0)
            if (s, k) in ((-1, 0), (1, 0)):
                anchor("light", (s * 2.45, y, 4.9))
    solid((6.4, 9.6, 0.7), (0, 4.8, 6.40))
    solid((12.0, 0.8, 1.2), (0, 0.35, 7.0))
    box((11.6, 1.0, 0.26), (0, 0.33, 7.70), STONE, 0.04)
    box((7.0, 9.4, 0.05), (0, 4.9, 0.015), ROAD, 0.0)
    for k in range(3):
        box((0.12, 1.6, 0.012), (0, 1.6 + 3 * k, 0.042), CONCRETE, 0.0)
    signboard("s", 0, 0.0, 7.12, 4.4, 0.55, "TÚNEL DEL PUERTO", BLUE, WHITE_SIGN, 0.28)
    # Senyals de gàlib i de llums a la dreta.
    box((0.07, 0.07, 2.9), (6.3, -0.75, 1.45), GALV, 0.004)
    cyl(0.34, 0.025, (6.3, -0.80, 2.55), "MAT_KcSignRed", (pi / 2, 0, 0), 24)
    cyl(0.265, 0.03, (6.3, -0.803, 2.55), WHITE_SIGN, (pi / 2, 0, 0), 24)
    text("4,5 m", (6.3, -0.82, 2.49), 0.15, DARK, 0.012)
