"""Confederació de l'Ebre, aigua i energia: aqüeducte de canonada, suport, bombeig, font, dipòsit, turbina i transformador.

L'aqüeducte va en trams de 8 m que es toquen brida amb brida. Els suports van a cada junta
(cada 8 m) i el tram es posa a z = 5,00, damunt de les seves plaques. L'eix de la canonada
queda a y = 0,40 i z = 6,25; l'estació de bombeig hi arriba a la mateixa alçada.
"""
from cde_parts import *  # noqa: F401,F403

PIPE_Y, PIPE_Z, PIPE_R, DECK = 0.40, 1.25, 0.55, 0.52


@asset("CDE_Aqueducte", "Aqüeducte de canonada, tram de 8 m", "infra", "cde", budget=9000)
def aqueducte():
    """Tram de 8 m exactes en X: canonada de 1,1 m sobre dues bigues, passera de servei al davant (transitable) i conducte petit."""
    for y in (-0.75, 0.75):
        beam((-4, y, 0.25), (4, y, 0.25), 0.50, 0.24, GREEN, 0.035)
        for x in (-3, -1, 1, 3):
            box((0.03, 0.22, 0.43), (x, y, 0.25), GREEN, 0.0)
    for x in (-3.0, -1.0, 1.0, 3.0):
        beam((x, -1.18, 0.36), (x, 1.12, 0.36), 0.22, 0.16, GREEND, 0.025)
        # Sella de formigó tallada a mida de la canonada i abraçadora d'acer
        r = PIPE_R + 0.004
        arc = [(PIPE_Y + r * sin(a), PIPE_Z - r * cos(a)) for a in [radians(-62 + 124 * i / 8) for i in range(9)]]
        prof = [(PIPE_Y - 0.66, 0.47), (PIPE_Y - 0.60, arc[0][1])] + arc + [(PIPE_Y + 0.60, arc[-1][1]), (PIPE_Y + 0.66, 0.47)]
        add(loft([[(x + d, a, b) for a, b in prof] for d in (-0.16, 0.16)], "Sella", CON))
        rows = [[(x + d, PIPE_Y + (PIPE_R + e) * cos(a), PIPE_Z + (PIPE_R + e) * sin(a)) for d, e in ((-0.05, -0.01), (0.05, -0.01), (0.05, 0.022), (-0.05, 0.022))] for a in [radians(-28 + 236 * i / 12) for i in range(13)]]
        L._shade(add(loft(rows, "Abracadora", GREEND)), 40.0)
        for s in (-1, 1):
            box((0.14, 0.07, 0.10), (x, PIPE_Y + s * 0.54, PIPE_Z - 0.27), GREEND, 0.0)
    for s in (-1, 1):
        for a, b in ((-3, -1), (-1, 1), (1, 3)):
            add(bar3((a, -0.70 * s, 0.12 + 0.012 * s), (b, 0.70 * s, 0.12 + 0.012 * s), 0.06, 0.02, GREEND, 0.0))
    # Canonada: brida a cada cap (mitja junta), junta de dilatació al mig i una abraçadora de reparació
    cyl(PIPE_R, 8.0, (0, PIPE_Y, PIPE_Z), GREEN, AXIS["x"], 28)
    for s in (-1, 1):
        flange((s * 3.96, PIPE_Y, PIPE_Z), "x", PIPE_R, 0.08, GREEND, 14, 0.10, -s)
    for d in (-0.10, 0.10):
        cyl(PIPE_R + 0.05, 0.06, (d, PIPE_Y, PIPE_Z), GREEND, AXIS["x"], 28)
    cyl(PIPE_R + 0.02, 0.20, (0, PIPE_Y, PIPE_Z), DARK, AXIS["x"], 28)
    cyl(PIPE_R + 0.03, 0.62, (2.0, PIPE_Y, PIPE_Z), ZN, AXIS["x"], 28)
    for d in (-0.2, 0.0, 0.2):
        box((0.06, 0.10, 0.12), (2.0 + d, PIPE_Y - PIPE_R - 0.05, PIPE_Z), GREEND, 0.0)
    # Faixa blava i rètol enrotllats a la canonada (dues cares)
    for x in (-3.55, -0.62):
        cyl(PIPE_R + 0.006, 0.14, (x, PIPE_Y, PIPE_Z), WATER, AXIS["x"], 28)
    for face, sg in (("s", 1), ("n", -1)):
        n = len(P)
        words(face, -2.28, 0, 0, "AGUA", 0.24, WHITE, 0.03)
        add(flat(face, [(-2.0 + a, b) for a, b in ((0.28, 0.09), (0.50, 0.09), (0.50, 0.01), (0.67, 0.12), (0.50, 0.23), (0.50, 0.15), (0.28, 0.15))], -0.01, 0.015, WHITE, "Fletxa"))

        def onto(px, py, pz, s=sg):
            a = (pz + 0.0) / PIPE_R
            d = PIPE_R - py * s
            return (px, PIPE_Y - s * d * cos(a), PIPE_Z + d * sin(a))
        warp(P[n:], onto, 0, 0.07)
    # Purga amb volant i aixeta de mostra
    turn([(0, 0), (0.12, 0), (0.12, 0.10), (0.17, 0.10), (0.17, 0.15), (0.08, 0.17), (0.05, 0.28), (0.02, 0.28), (0.02, 0.36), (0, 0.36)], GREEN, (3.45, PIPE_Y, PIPE_Z + PIPE_R - 0.04), segs=12)
    handwheel((3.45, PIPE_Y, PIPE_Z + PIPE_R + 0.32), 0.15)
    # Conducte petit i safata de cables pel darrere
    cyl(0.10, 8.0, (0, 1.04, 0.60), WATER, AXIS["x"], 12)
    for s in (-1, 1):
        flange((s * 3.975, 1.04, 0.60), "x", 0.10, 0.05, GREEND, 4, 0.05, -s)
    for x in (-3, -1, 1, 3):
        box((0.06, 0.24, 0.05), (x, 1.04, 0.485), GREEND, 0.0)
        box((0.05, 0.02, 0.24), (x, 0.93, 0.58), GREEND, 0.0)
    # Passera amb barana, contínua entre trams
    grating(-4, 4, -1.20, -0.42, DECK + 0.015, GREEN, 0.25)
    for y in (-1.20, -0.42):
        box((8.0, 0.05, 0.12), (0, y, DECK - 0.02), GREEND, 0.0)
    for z, d in ((1.02, 0.045), (0.55, 0.030)):
        box((8.0, d, d), (0, -1.20, DECK + z), GREEN, 0.0)
    for x in (-3, -1, 1, 3):
        box((0.045, 0.045, 1.02), (x, -1.20, DECK + 0.52), GREEN, 0.0)
    inventory_plate("s", 0.95, 1.225, DECK + 0.78, "CE-3108", 0.09)
    solid((8.0, 0.80, 0.14), (0, -0.80, DECK - 0.055))
    solid((8.0, 0.06, 1.05), (0, -1.20, DECK + 0.52))
    solid((8.0, 1.10, 1.10), (0, PIPE_Y, PIPE_Z))
    solid((8.0, 1.75, 0.5), (0, 0, 0.25))


@asset("CDE_SuportAlt", "Suport en alt de l'aqüeducte", "infra", "cde", budget=5000)
def suport_alt():
    """Pila de formigó de 5,00 m amb cap de martell: va a cada junta de l'aqüeducte (cada 8 m), centrada a la junta."""
    H = 4.93
    pier([(0, 1.05, 1.15), (0.42, 1.05, 1.15)], COND, 0.16)
    pier([(0.40, 0.52, 0.66), (1.45, 0.50, 0.64), (2.55, 0.48, 0.62), (3.62, 0.46, 0.60)], CON, 0.12)
    for z, a, b, m in ((1.98, 0.50, 0.64, GREEN),):
        pier([(z, a, b), (z + 0.10, a, b)], m, 0.12)
    # Cap de martell: s'eixampla en Y per rebre les dues bigues
    add(loft([[(sx * a, sy * b, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for z, a, b in ((3.60, 0.46, 0.60), (4.25, 0.56, 1.32), (H, 0.56, 1.36))], "Martell", CON))
    box((1.16, 2.76, 0.08), (0, 0, H - 0.16), GREEN, 0.0)
    for x in (-0.28, 0.28):
        for y in (-0.75, 0.75):
            box((0.34, 0.40, 0.045), (x, y, H + 0.015), DARK, 0.0)
            box((0.28, 0.34, 0.045), (x, y, H + 0.0475), GREEND, 0.0)
    for y in (-1.02, 1.02):
        box((0.9, 0.08, 0.20), (0, y, H + 0.08), GREEND, 0.0)
    for face, k in (("s", 0.60), ("n", 0.60)):
        for u in (-0.26, 0.26):
            for z in (1.02, 3.05) if face == "n" else (1.02, 2.12):
                tie(face, u, 0.60 + 0.012 + 0.0105 * (3.62 - z) * 1.2, z, 0.035)
    words("s", -0.03, 0.625, 2.76, "112", 0.33, GREEND, 0.045, 2)
    inventory_plate("s", 0, 0.625, 2.40, "CE-3112", 0.075)
    # Baixant de purga amb vàlvula i escala de mà fins al cap
    pipe([(0.60, 0.28, 4.66), (0.60, 0.28, 0.62), (0.60, -0.55, 0.62), (0.60, -0.95, 0.62), (0.60, -0.95, 0.47)], 0.055, WATER, 0.12, 10)
    for z in (1.2, 2.4, 3.6):
        box((0.20, 0.16, 0.05), (0.53, 0.28, z), GREEND, 0.0)
    valve((0.60, -0.30, 0.62), 0.07, "y", GREEN)
    ladder("w", 0.0, 0.60, 0.42, 5.55, 0.42, GREEND)
    for z in (1.3, 2.5, 3.6):
        for s in (-1, 1):
            f("w", s * 0.21, 0.61, z, 0.03, 0.34, 0.03, GREEND, 0.0)
    bulkhead("s", 0, 0.60, 3.50, 0.46)
    solid((2.1, 2.3, 0.42), (0, 0, 0.21))
    solid((1.04, 1.30, 3.3), (0, 0, 2.0))
    solid((1.14, 2.70, 1.30), (0, 0, 4.30))
    anchor("climb", (-0.95, 0, 0.42), -90, 0.42, 4.6)


@asset("CDE_Bombeig", "Estació de bombeig", "edifici", "cde", budget=16500)
def bombeig():
    """Caseta de 8 × 4,6 m amb tres bombes al davant; el muntant de la dreta puja fins a la cota de l'aqüeducte (eix a z = 6,25, brida a x = 6,2)."""
    X, y0, y1, H = 4.0, 0.0, 4.6, 3.9
    front = [(-2.55, 1.40, 1.5, 2.5), (0.0, 2.35, 1.9, 1.15), (2.55, 2.35, 1.9, 1.15)]
    rear = [(u, 2.75, 1.7, 0.75) for u in (-2.55, 0, 2.55)]
    shell(-X, X, y0, y1, H, {"s": front, "n": rear, "e": [(2.3, 2.6, 1.7, 1.0)], "w": [(2.3, 2.6, 1.7, 1.0)]}, t=0.28, mat=BRICK)
    for face, a, b, o in (("s", -X, X, -y0), ("n", -X, X, y1), ("e", y0, y1, X), ("w", y0, y1, X)):
        m = (a + b) / 2
        f(face, m, o + 0.02, 0.22, b - a + (0.16 if face in "sn" else -0.02), 0.12, 0.44, COND, 0.0) if face != "s" else None
        f(face, m, o + 0.02, H - 0.20, b - a + (0.16 if face in "sn" else -0.02), 0.12, 0.40, CON, 0.0)
        for i in range(4 if face in "sn" else 3):
            n = 3 if face in "sn" else 2
            u = a + (b - a) * i / n
            u += 0.17 if i == 0 else -0.17 if i == n else 0
            f(face, u, o + 0.04, (H - 0.4) / 2, 0.34, 0.16, H - 0.4, CON, 0.0)

            tie(face, u, o + 0.12, 2.9)
    flat_roof(-X, X, y0, y1, H, 0.55, 0.24, CON, GREEN)
    for u, z, w, h in front[1:]:
        strip_window("s", u, z, w, h, 0, 3, 2, 0.14)
    for u, z, w, h in rear:
        strip_window("n", u, z, w, h, y1, 3, 1, 0.14)
    for face in "ew":
        strip_window(face, 2.3, 2.6, 1.7, 1.0, X, 3, 1, 0.14)
    # Porta de dues fulles
    for s in (-1, 1):
        f("s", -2.55 + s * 0.375, -0.12, 1.40, 0.74, 0.06, 2.48, GREEN, 0.0)
        for z in (0.62, 1.42, 2.22):
            f("s", -2.55 + s * 0.375, -0.085, z, 0.58, 0.03, 0.62, GREEN, 0.010)
        f("s", -2.55 + s * 0.80, 0.0, 1.40, 0.10, 0.30, 2.5, GREEND, 0.0)
        f("s", -2.55 + s * 0.09, -0.05, 1.20, 0.035, 0.08, 0.30, ORANGE, 0.0)
    f("s", -2.55, 0.0, 2.70, 1.70, 0.30, 0.10, GREEND, 0.0)
    bulkhead("s", -2.55, 0.0, 2.98, 0.6)
    anchor("door", (-2.55, 0, 0.15), 0, 1.5, 2.5)
    # Solera, amb canal de reixa
    box((8.6, 4.5, 0.15), (0.3, -2.22, 0.075), CON, 0.0)
    solid((8.6, 4.5, 0.15), (0.3, -2.22, 0.075))
    grating(-0.95, 4.2, -1.02, -0.72, 0.165, GREEND, 0.3)
    # Rètol de coronament
    f("s", 0, 0.10, H + 0.32, 5.6, 0.14, 0.62, GREEN, 0.0)
    words("s", 0.30, 0.165, H + 0.17, "ESTACIÓN DE BOMBEO 3", 0.27, WHITE, 0.03)
    emblem_cde("s", -2.45, 0.165, H + 0.32, 0.21, WHITE, 0.03)
    # Tres bombes: aspiració a sota, voluta, motor vertical i impulsió a dalt
    zs, zd, ys, yd = 0.62, 1.85, -3.55, -1.55
    run((-1.35, ys, zs), (4.45, ys, zs), 0.26, WATER)
    turn([(0, 0), (0.36, 0), (0.36, 0.05), (0, 0.09)], GREEND, (-1.35, ys, zs), (0, -pi / 2, 0), 18)
    run((-1.35, yd, zd), (3.95, yd, zd), 0.26, GREEN)
    turn([(0, 0), (0.36, 0), (0.36, 0.05), (0, 0.09)], GREEND, (-1.35, yd, zd), (0, -pi / 2, 0), 18)
    for i, x in enumerate((-0.55, 1.35, 3.25)):
        y = -2.55
        box((0.95, 0.95, 0.24), (x, y, 0.27), COND, 0.01)
        turn([(0, 0), (0.30, 0), (0.34, 0.08), (0.46, 0.14), (0.52, 0.28), (0.46, 0.42), (0.30, 0.50), (0.24, 0.62), (0.30, 0.64), (0.30, 0.70), (0, 0.70)], GREEN, (x, y, 0.36), segs=16)
        turn([(0, 0), (0.27, 0), (0.27, 0.62), (0.31, 0.62), (0.31, 0.70), (0.24, 0.80), (0.08, 0.84), (0, 0.84)], GREEN, (x, y, 1.05), segs=14)
        for k in range(7):
            a = tau * k / 7
            box((0.09, 0.022, 0.54), (x + 0.30 * cos(a), y + 0.30 * sin(a), 1.36), GREEN, 0.0, (0, 0, a))
        box((0.16, 0.10, 0.18), (x, y - 0.33, 1.30), GREEND, 0.0)
        words("s", x, -y + 0.455, 0.94 - 0.28, str(i + 1), 0.20, WHITE, 0.05)
        cyl(0.15, 0.75, (x, ys + 0.38, zs), WATER, AXIS["y"], 14)
        valve((x, ys + 0.42, zs), 0.15, "y", GREEN, 0.50)
        pipe([(x, y + 0.35, zs), (x, yd, zs), (x, yd, zd)], 0.15, GREEN, 0.20, 12, 3)
        flange((x, yd, 1.20), "z", 0.15, 0.06, GREEND, 6, 0.07)
        gauge("s", x + 0.62, -yd + 0.27, zd, 0.10, 0.4 + 0.5 * i)
        solid((0.95, 0.95, 1.75), (x, y, 1.02))
    for x in (0.4, 2.3):
        box((0.12, 0.24, 1.46), (x, yd, 0.87), COND, 0.0)
        box((0.12, 0.30, 0.30), (x, ys, 0.29), COND, 0.0)
    # Muntant cap a l'aqüeducte: colze a dalt i brida a x = 6,2
    rx, ry, R = 4.95, -0.60, 0.55
    pipe([(3.95, yd, zd), (rx, yd, zd), (rx, ry, zd)], 0.26, GREEN, 0.4, 14, 3)
    turn([(0, 0), (0.80, 0), (0.80, 0.30), (0.62, 0.36), (0, 0.36)], COND, (rx, ry, 0.0), segs=20)
    cyl(R, 4.9, (rx, ry, 2.75), GREEN, segs=22)
    flange((rx, ry, 0.42), "z", R, 0.10, GREEND, 10)
    flange((rx, ry, 4.55), "z", R, 0.10, GREEND, 10)
    pipe([(rx, ry, 5.0), (rx, ry, 6.25), (6.20, ry, 6.25)], R, GREEN, 1.0, 22, 5)
    flange((6.16, ry, 6.25), "x", R, 0.08, GREEND, 14, 0.10, -1)
    for z in (2.4, 3.6):
        cyl(R + 0.03, 0.10, (rx, ry, z), GREEND, segs=26)
        add(bar3((rx - 0.35, ry + 0.3, z), (X, 0.45, z), 0.10, 0.10, GREEND, 0.0))
    n = len(P)
    words("s", 0, 0, 3.82, "AGUA", 0.21, WHITE, 0.03)
    add(flat("s", [(a, 2.78 + b) for a, b in ((-0.09, 0), (0.09, 0), (0.09, 0.28), (0.20, 0.28), (0, 0.50), (-0.20, 0.28), (-0.09, 0.28))], -0.01, 0.015, WHITE, "Fletxa"))
    wrap(P[n:], R, rx, ry, 0.0, 0.10)
    # Quadre de comandament i comptador general
    f("s", 1.27, 0.12, 1.02, 0.95, 0.26, 1.35, GREEN, 0.01)
    f("s", 1.27, 0.25, 1.28, 0.80, 0.02, 0.62, WHITE, 0.0)
    for i in range(3):
        gauge("s", 1.00 + 0.27 * i, 0.27, 1.42, 0.09, 2.2 - 0.6 * i)
        f("s", 1.00 + 0.27 * i, 0.28, 1.12, 0.06, 0.05, 0.12, ORANGE, 0.0)
    f("s", 1.27, 0.05, 0.30, 0.6, 0.12, 0.35, GREEND, 0.0)
    meter("s", 3.35, 0.0, 1.15, "88140")
    inventory_plate("s", -1.33, 0.12, 1.75, "CE-3003", 0.055)
    guard([(-1.75, -4.35), (4.5, -4.35)], 0.15, GREEN)
    solid((6.25, 0.06, 1.05), (1.375, -4.35, 0.65))
    solid((5.8, 0.55, 0.9), (1.55, ys, 0.55))
    solid((5.3, 0.55, 0.6), (1.3, yd, zd))
    solid((1.15, 1.15, 5.8), (rx, ry, 2.9))
    turn([(0, 0), (0.24, 0), (0.24, 0.22), (0.40, 0.26), (0.40, 0.32), (0.06, 0.50), (0, 0.50)], GREEN, (-2.4, 2.4, H), segs=14)
    turn([(0, 0), (0.24, 0), (0.24, 0.22), (0.40, 0.26), (0.40, 0.32), (0.06, 0.50), (0, 0.50)], GREEN, (2.4, 2.4, H), segs=14)
    anchor("sign", (0, -0.17, H + 0.3))
    anchor("npc", (0.5, -0.45, 0.17))


@asset("CDE_Font", "Font pública amb comptador", "carrer", "cde", True, 6000)
def font():
    """Monòlit de 2,3 m amb aixeta, pica i comptador de fitxes; llosa de 2,4 × 2,2 m amb reixa de desguàs."""
    box((2.4, 2.2, 0.10), (0, -0.55, 0.05), CON, 0.015)
    pier([(0.08, 0.62, 0.34), (0.40, 0.62, 0.34)], COND, 0.06)
    pier([(0.38, 0.55, 0.27), (1.02, 0.55, 0.27), (2.12, 0.55, 0.27)], CON, 0.06)
    pier([(2.10, 0.64, 0.38), (2.20, 0.64, 0.38), (2.30, 0.50, 0.22)], CON, 0.06)
    box((1.14, 0.58, 0.05), (0, 0, 2.03), GREEN, 0.0)
    # Rètol, emblema i tarifa
    f("s", 0, 0.28, 1.83, 1.02, 0.03, 0.22, WATER, 0.004)
    words("s", 0.09, 0.293, 1.795, "AGUA POTABLE", 0.068, WHITE, 0.01)
    emblem_cde("s", -0.415, 0.293, 1.83, 0.065, WHITE, 0.01)
    f("s", 0.29, 0.28, 1.18, 0.34, 0.03, 0.30, WHITE, 0.004)
    for z, s, h in ((1.24, "1 FICHA", 0.042), (1.155, "5 LITROS", 0.034), (1.08, "TURNO A-B-C", 0.025)):
        words("s", 0.29, 0.293, z, s, h, GREEND, 0.006)
    # Comptador, ranura de fitxes i palanca
    meter("s", -0.24, 0.27, 1.50, "30718", 1.25)
    f("s", 0.29, 0.30, 1.50, 0.30, 0.07, 0.26, GREEN, 0.008)
    f("s", 0.29, 0.337, 1.565, 0.10, 0.012, 0.045, GREEND, 0.0)
    f("s", 0.29, 0.342, 1.565, 0.06, 0.012, 0.010, DARK, 0.0)
    pipe([place("s", 0.29, 0.33, 1.44), place("s", 0.29, 0.44, 1.44), place("s", 0.29, 0.47, 1.33)], 0.013, STEEL, 0.03, 8)
    ball(0.028, place("s", 0.29, 0.47, 1.325), ORANGE, segs=10)
    # Aixeta
    turn([(0, 0), (0.075, 0), (0.075, 0.02), (0.045, 0.035), (0, 0.035)], "MAT_CarChrome", place("s", -0.24, 0.26, 1.12), (pi / 2, 0, 0), 14)
    pipe([place("s", -0.24, 0.27, 1.12), place("s", -0.24, 0.52, 1.13), place("s", -0.24, 0.55, 0.98)], 0.024, "MAT_CarChrome", 0.10, 10, 5)
    box((0.12, 0.03, 0.03), place("s", -0.24, 0.36, 1.165), ORANGE, 0.004)
    cyl(0.012, 0.05, place("s", -0.24, 0.36, 1.145), STEEL, segs=6)
    # Pica amb buit de debò, reixeta i vessament
    a0, a1 = (-0.52, 0.52), (0.24, 0.86)
    for u in a0:
        f("s", u * 0.94, 0.55, 0.46, 0.09, 0.62, 0.36, CON, 0.012)
    f("s", 0, 0.82, 0.46, 1.06, 0.09, 0.36, CON, 0.012)
    f("s", 0, 0.55, 0.32, 0.92, 0.56, 0.08, COND, 0.0)
    f("s", 0, 0.54, 0.455, 0.90, 0.48, 0.012, "MAT_KcGlassWaterTank", 0.0)
    for i in range(7):
        f("s", -0.24 + 0.062 * (i - 3), 0.54, 0.60, 0.022, 0.50, 0.020, GREEND, 0.0)
    for o in (0.30, 0.78):
        f("s", -0.24, o, 0.60, 0.46, 0.03, 0.026, GREEND, 0.0)
    f("s", 0, 0.60, 0.19, 0.62, 0.34, 0.20, COND, 0.0)
    # Bidó de cinc litres esperant sota el raig
    box((0.20, 0.15, 0.26), place("s", -0.24, 0.55, 0.742), WATER, 0.025, segs=2)
    pipe([place("s", -0.31, 0.52, 0.86), place("s", -0.31, 0.52, 0.915), place("s", -0.20, 0.52, 0.915), place("s", -0.20, 0.52, 0.86)], 0.011, WATER, 0.02, 6)
    # Canonada a la vista pel darrere i pel costat, amb vàlvula precintada
    pipe([(0.80, 0.30, 0.05), (0.80, 0.30, 1.50), (0.30, 0.30, 1.50)], 0.04, WATER, 0.10, 10)
    flange((0.80, 0.30, 0.55), "z", 0.04, 0.03, GREEND, 4, 0.04)
    turn([(0.045, -0.07), (0.07, -0.04), (0.07, 0.04), (0.045, 0.07)], GREEN, (0.80, 0.30, 0.90), segs=12)
    handwheel((0.80, 0.18, 0.90), 0.075, "y")
    cyl(0.012, 0.12, (0.80, 0.23, 0.90), GREEND, AXIS["y"], 6)
    for z in (0.35, 1.25):
        box((0.27, 0.05, 0.04), (0.68, 0.28, z), GREEND, 0.0)
    f("n", 0.0, 0.27, 1.05, 0.62, 0.03, 0.95, GREEN, 0.006)
    f("n", 0.24, 0.30, 1.05, 0.03, 0.04, 0.12, ORANGE, 0.0)
    for i in range(4):
        f("n", 0, 0.29, 1.28 + 0.05 * i, 0.40, 0.02, 0.018, GREEND, 0.0)
    inventory_plate("n", 0, 0.27, 1.72, "CE-0933", 0.08)
    # Visera de llum, reixa a terra i línia d'espera
    f("s", 0, 0.42, 2.17, 0.80, 0.24, 0.05, GREEN, 0.0)
    f("s", 0, 0.44, 2.135, 0.64, 0.12, 0.03, LAMP, 0.0)
    anchor("light", (0, -0.55, 2.0))
    box((1.2, 0.42, 0.02), (0, -1.12, 0.095), DARK, 0.0)
    for i in range(12):
        box((0.045, 0.42, 0.03), (-0.55 + 0.10 * i, -1.12, 0.098), GREEND, 0.0)
    box((1.9, 0.07, 0.012), (0, -1.50, 0.102), WHITE, 0.0)
    solid((2.4, 2.2, 0.10), (0, -0.55, 0.05))
    solid((1.24, 0.68, 2.25), (0, 0, 1.15))
    solid((1.06, 0.60, 0.58), (0, -0.57, 0.35))
    anchor("npc", (0, -1.75, 0))


@asset("CDE_Diposit", "Dipòsit elevat amb número", "infra", "cde", budget=14000)
def diposit():
    """Cuba de formigó de 5,8 m de diàmetre damunt de vuit pilars; 13,4 m d'alt. Caseta de claus a baix i escala amb gàbia al darrere."""
    R, Z0, Z1, C = 2.90, 7.55, 11.45, 2.45
    turn([(1.9, 0), (3.15, 0), (3.15, 0.30), (3.05, 0.36), (1.95, 0.36), (1.9, 0.30)], COND, segs=24, angle=25)
    turn([(0, 0), (0.75, 0), (0.75, 0.34), (0, 0.34)], COND, segs=16, angle=25)
    pts = [(C * cos(pi / 8 + tau * i / 8), C * sin(pi / 8 + tau * i / 8)) for i in range(8)]
    for i, (x, y) in enumerate(pts):
        a = pi / 8 + tau * i / 8
        with group((x, y, 0), (0, 0, a)):
            box((0.44, 0.40, 7.2), (0, 0, 3.75), CON, 0.03, segs=1)
            box((0.56, 0.52, 0.30), (0, 0, 7.05), CON, 0.03, segs=1)
        q = pts[(i + 1) % 8]
        for z in (2.75, 5.0):
            add(bar3((x, y, z), (*q, z), 0.26, 0.38, CON, 0.02))
        solid((0.5, 0.5, 7.2), (x, y, 3.6))
    # Cuba: anell de càrrega, fons bombat, paret amb nervis i coberta cònica
    turn([(0, 7.75), (1.5, 7.60), (2.2, 7.18), (2.95, 7.18), (3.02, 7.24), (3.02, 7.52), (R, 7.62), (R, Z1), (R + 0.16, Z1 + 0.02), (R + 0.16, Z1 + 0.24), (R + 0.05, Z1 + 0.30), (1.0, Z1 + 0.86), (0.55, Z1 + 0.95), (0, Z1 + 0.95)], CON, segs=40, angle=24)
    turn([(R - 0.02, 7.75), (R + 0.03, 7.75), (R + 0.03, 7.95), (R - 0.02, 7.95)], GREEN, segs=40, angle=24)
    turn([(R - 0.02, Z1 - 0.42), (R + 0.03, Z1 - 0.42), (R + 0.03, Z1 - 0.20), (R - 0.02, Z1 - 0.20)], GREEN, segs=40, angle=24)
    for z in (8.95, 10.05):
        turn([(R - 0.02, z - 0.012), (R + 0.006, z - 0.012), (R + 0.006, z + 0.012), (R - 0.02, z + 0.012)], COND, segs=40, angle=24)
    for i in range(16):
        a = tau * (i + 0.5) / 16
        if abs(cos(a)) > 0.45:
            with group((0, 0, 0), (0, 0, a)):
                box((0.12, 0.16, Z1 - 8.35 + 0.0), (R, 0, (Z1 - 0.42 + 7.95) / 2), CON, 0.0)
    n = len(P)
    words("s", 0, 0, 8.55, "3", 2.05, GREEND, 0.05, 3)
    words("s", 0, 0, 8.14, "90.000 LITROS", 0.21, GREEND, 0.04)
    wrap(P[n:], R, step=0.25)
    n = len(P)
    words("s", 1.65, 0, 8.75, "3", 1.75, GREEND, 0.05, 3)
    emblem_cde("s", -1.65, -0.005, 9.70, 0.55, GREEND, 0.04)
    wrap(P[n:], R, yaw=pi, step=0.25)
    # Regla de nivell amb flotador
    n = len(P)
    f("s", 0, 0.02, 9.65, 0.34, 0.07, 2.9, WHITE, 0.0)
    for i in range(11):
        f("s", -0.07 if i % 5 else 0.0, 0.06, 8.35 + 0.26 * i, 0.12 if i % 5 else 0.26, 0.02, 0.035, GREEND, 0.0)
    f("s", 0.08, 0.10, 9.96, 0.26, 0.08, 0.14, ORANGE, 0.0)
    f("s", 0.08, 0.075, 10.45, 0.02, 0.05, 1.9, GREEND, 0.0)
    wrap(P[n:], R, yaw=radians(38), step=1.0)
    # Muntant central, sobreeixidor i brides
    cyl(0.34, 7.3, (0, 0, 3.95), WATER, segs=18)
    for z in (0.45, 3.9, 7.0):
        flange((0, 0, z), "z", 0.34, 0.10, GREEND, 8)
    pipe([(2.98, 0.45, 11.2), (3.12, 0.45, 11.2), (3.12, 0.45, 0.75), (3.12, 0.45, 0.5)], 0.075, WATER, 0.06, 10, 2)
    for z in (2.75, 5.0):
        box((0.75, 0.05, 0.05), (2.75, 0.45, z), GREEND, 0.0)
    for z in (7.4, 9.5):
        box((0.22, 0.20, 0.05), (3.03, 0.45, z), GREEND, 0.0)
    # Caseta de claus entre els dos pilars del davant
    shell(-0.95, 0.95, -2.75, -1.35, 2.35, {"s": [(0, 1.41, 0.9, 2.1)]}, t=0.14, mat=BRICK)
    box((2.2, 1.7, 0.14), (0, -2.05, 2.42), CON, 0.0)
    box((2.26, 1.76, 0.05), (0, -2.05, 2.50), GREEN, 0.0)
    steel_door("s", 0, 2.75, 0.9, 2.1, 0.36, None)
    box((1.3, 0.55, 0.18), (0, -3.32, 0.09), CON, 0.01)
    bulkhead("s", 0, 2.90, 2.42, 0.42)
    inventory_plate("s", 0.72, 2.75, 1.6, "CE-3300", 0.045)
    pipe([(0.95, -1.8, 0.8), (1.45, -1.8, 0.8), (1.45, -0.2, 0.8), (0.30, -0.2, 0.8)], 0.14, WATER, 0.25, 12)
    valve((1.45, -1.05, 0.8), 0.14, "y", GREEN)
    box((0.16, 0.16, 0.66), (1.45, -0.45, 0.34), COND, 0.0)
    # Escala amb gàbia, barana de coberta i pilot
    ladder("n", 0, 3.02, 0.36, Z1 + 1.15, 0.44, GREEND, True)
    for i in range(int((Z1 - 1.41) / 0.9) + 1):
        box((0.76, 0.022, 0.022), (0, 3.18, 2.56 + 0.9 * i), GREEND, 0.0)
    for z, y in ((2.75, 2.2), (5.0, 2.2), (7.35, 2.95), (9.2, 2.85), (Z1 + 0.12, 3.0)):
        for s in (-1, 1):
            add(bar3((s * 0.22, y, z), (s * 0.22, 3.19, z), 0.04, 0.04, GREEND, 0.0))
    k = 2.80
    guard([(k * cos(a), k * sin(a)) for a in [pi / 2 + 0.16 + (tau - 0.32) * i / 12 for i in range(13)]], Z1 + 0.32, GREEN, 0.95, 1.6, 0.02, False)
    turn([(0, 0), (0.35, 0), (0.35, 0.25), (0.48, 0.30), (0.05, 0.55), (0, 0.55)], GREEN, (0, 0, Z1 + 0.90), segs=14)
    turn([(0, 0), (0.08, 0), (0.08, 0.08), (0.05, 0.18), (0, 0.20)], "MAT_KcSignalRed", (0, 0, Z1 + 1.42), segs=10)
    solid((4.6, 4.6, Z1 + 0.6 - 7.2), (0, 0, (Z1 + 0.6 + 7.2) / 2))
    solid((5.6, 3.0, Z1 + 0.3 - 7.2), (0, 0, (Z1 + 0.3 + 7.2) / 2))
    solid((3.0, 5.6, Z1 + 0.3 - 7.2), (0, 0, (Z1 + 0.3 + 7.2) / 2))
    solid((0.9, 0.9, 7.2), (0, 0, 3.6))
    solid((0.5, 1.9, 1.1), (1.45, -1.0, 0.55))
    anchor("climb", (0, 3.6, 0.36), 180, 0.44, Z1)
    anchor("light", (0, 0, Z1 + 1.7))
