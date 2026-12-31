"""Confederació de l'Ebre, habitatge: barracó de tributaris i bloc estàndard."""
from cde_parts import *  # noqa: F401,F403


@asset("CDE_Barraco", "Barracó de tributaris", "edifici", "cde", budget=15000)
def barraco():
    """Nau de 12 × 5,2 m i 4,4 d'alt amb coberta de volta de xapa: dues portes, llits numerats i rentador a fora."""
    X, Y, H, RISE = 6.0, 2.6, 2.75, 1.25
    bay = 2.4
    doors, wins = (-4.8 + bay, 4.8 - bay), (-4.8, 0.0, 4.8)
    front = [(u, 1.05, 1.0, 2.1) for u in doors] + [(u, 1.72, 1.45, 0.95) for u in wins]
    rear = [(u, 2.02, 1.30, 0.55) for u in (-4.8, -2.4, 0.0, 2.4, 4.8)]
    shell(-X, X, -Y, Y, H, {"s": front, "n": rear}, t=0.20, mat=CON, faces="sn")
    # Testers de totxo sota la volta
    for face in "ew":
        def crown_(u):
            return RISE * (max(0.0, 1 - (u / (Y + 0.02)) ** 2)) ** 0.5 * 0.985
        us = [-Y + 2 * Y * i / 16 for i in range(17)]
        hole = [(0.0, 1.05, 1.1, 2.1)] if face == "e" else [(-1.2, 1.72, 0.9, 0.95), (1.2, 1.72, 0.9, 0.95)]
        add(wall(face, -Y + 0.2, Y - 0.2, 0, H, X - 0.24, X, BRICK, hole, crown_, 0.0, us[1:-1]))
        f(face, 0, X, 0.16, 2 * Y - 0.4, 0.06, 0.32, COND, 0.0) if face == "w" else None
        f(face, 0, X + 0.02, H + 0.02, 2 * Y + 0.06, 0.10, 0.16, CON, 0.0)
        for i in range(4):                                       # reixeta de ventilació
            f(face, 0, X + 0.02, H + 0.46 + 0.10 * i, 0.9, 0.07, 0.03, GREEN, 0.0)
        f(face, 0, X, H + 0.60, 0.96, 0.03, 0.52, GREEND, 0.0)
    for u in (-1.2, 1.2):
        strip_window("w", u, 1.72, 0.9, 0.95, X, 1, 1)
    steel_door("e", 0, X, 1.1, 2.1, number="C")
    box((0.9, 1.7, 0.16), (X + 0.45, 0, 0.0), CON, 0.0)
    # Pilars cada 2,4 m, junta de plafó i forats
    for face, o in (("s", Y), ("n", Y)):
        for i in range(6):
            u = -X + bay * i
            c = u + (0.11 if i == 0 else -0.11 if i == 5 else 0)
            f(face, c, o + 0.03, H / 2, 0.22, 0.12, H, CON, 0.0)
            f(face, c, o + 0.05, 0.18, 0.30, 0.20, 0.36, COND, 0.0)
        for i in range(5):
            u = -X + bay * (i + 0.5)
            for s in (-1, 1):
                tie(face, u + s * 0.88, o, 0.55)
                tie(face, u + s * 0.88, o, 2.40)
        f(face, 0, o + 0.02, H - 0.05, 2 * X + 0.06, 0.16, 0.14, GREEN, 0.0)
    for u in wins:
        strip_window("s", u, 1.72, 1.45, 0.95, Y, 3)
    for u, z, w, h in rear:
        strip_window("n", u, z, w, h, Y, 2)
    for k, u in enumerate(doors):
        steel_door("s", u, Y, 1.0, 2.1, number="AB"[k])
        bulkhead("s", u, Y, 2.44, 0.5)
        box((1.5, 0.9, 0.14), (u, -Y - 0.45, 0.0), CON, 0.012)
        box((0.8, 0.5, 0.02), (u, -Y - 0.40, 0.075), "MAT_Rubber", 0.0)
    # Franja de llits a cada finestra i rètol del barracó
    for k, u in enumerate(wins):
        words("s", u, Y + (0.62 if k == 1 else 0.0), 0.70 if k == 1 else 0.98 if k == 0 else 0.86, "%02d-%02d" % (k * 8 + 1, k * 8 + 8), 0.15, GREEND, 0.012)
    f("s", 0, Y + 0.04, 2.44, 1.95, 0.05, 0.30, GREEN, 0.006)
    words("s", 0.14, Y + 0.063, 2.365, "BARRACÓN 12", 0.16, WHITE)
    emblem_cde("s", -0.80, Y + 0.06, 2.44, 0.105, WHITE, 0.015)
    # Una placa refeta amb totxo i una planxa
    f("s", 3.62 + 0.62, Y + 0.012, 0.72, 0.0 + 0.62, 0.03, 0.72, BRICK, 0.0)
    plate("s", -5.55, Y, 1.35, 0.42, 0.62)
    # Volta de xapa amb nervis
    n = 14
    arc = [(-(Y + 0.16) * cos(pi * i / n), RISE * sin(pi * i / n) * 1.03) for i in range(n + 1)]
    ring_ = arc + [(a * 0.985, b - 0.05) for a, b in reversed(arc)]
    obj = add(loft([[(x, a, H + b + 0.03) for a, b in ring_] for x in (-X - 0.22, X + 0.22)], "Volta", "MAT_KcCorrugatedZinc"))
    L._shade(obj, 40.0)
    for i in range(11):
        x = -X - 0.18 + (2 * X + 0.36) * i / 10
        rib_ = arc[1:-1]
        L._shade(add(loft([[(x + dx, a * k, H + 0.03 + b * k + dz) for dx, k, dz in ((-0.035, 1.0, -0.02), (0.035, 1.0, -0.02), (0.035, 1.012, 0.03), (-0.035, 1.012, 0.03))] for a, b in [arc[0]] + rib_ + [arc[-1]]], "Nervi", ZN)), 40.0)
    for x in (-3.6, 0.0, 3.6):
        turn([(0, 0), (0.20, 0), (0.20, 0.30), (0.34, 0.34), (0.34, 0.40), (0.05, 0.56), (0, 0.56)], GREEN, (x, 0, H + RISE - 0.05), segs=12)
    pipe([(4.9, 0.9, H + 0.7), (4.9, 0.9, H + 2.0)], 0.085, GREEND, 0, 10, 1)
    turn([(0, 0.0), (0.16, 0.0), (0.02, 0.14), (0, 0.14)], GREEND, (4.9, 0.9, H + 1.99), segs=10)
    anchor("smoke", (4.9, 0.9, H + 2.2))
    # Aigua a la vista: canonada pel darrere amb comptador, i rentador amb cinc aixetes a la cara de davant
    pipe([(-X + 0.2, Y + 0.16, 0.0), (-X + 0.2, Y + 0.16, 1.45), (X - 0.4, Y + 0.16, 1.45)], 0.055, WATER, 0.12, 10)
    for i in range(6):
        f("n", -X + bay * i + (0.4 if i == 0 else -0.5 if i == 5 else 0), Y + 0.12, 1.45, 0.06, 0.13, 0.15, GREEND, 0.0)
    meter("n", 1.2, Y + 0.18, 1.45, "02961")
    inventory_plate("n", 1.2, Y, 0.98, "CE-2212", 0.075)
    for x in (-0.95, 0.95):
        box((0.10, 0.42, 0.62), (x, -Y - 0.34, 0.31), COND, 0.0)
    add(loft([[(x, -Y - 0.34 + a, b) for a, b in ((-0.28, 0.62), (0.28, 0.62), (0.28, 0.92), (0.22, 0.92), (0.18, 0.70), (-0.18, 0.70), (-0.22, 0.92), (-0.28, 0.92))] for x in (-1.15, 1.15)], "Pica", CON))
    for s in (-1, 1):
        box((0.05, 0.52, 0.27), (s * 1.125, -Y - 0.34, 0.775), CON, 0.0)
    pipe([(1.25, -Y - 0.02, 0.0), (1.25, -Y - 0.10, 1.10), (-1.05, -Y - 0.10, 1.10)], 0.025, WATER, 0.08, 8)
    for i in range(5):
        x = -0.9 + 0.45 * i
        pipe([(x, -Y - 0.10, 1.10), (x, -Y - 0.27, 1.12), (x, -Y - 0.28, 1.03)], 0.014, "MAT_CarChrome", 0.03, 6, 2)
        box((0.07, 0.02, 0.02), (x, -Y - 0.17, 1.128), ORANGE, 0.0)
    # Banc corregut i penjador numerat
    box((1.9, 0.34, 0.06), (4.8, -Y - 0.32, 0.45), CON, 0.01)
    for x in (4.1, 5.5):
        box((0.10, 0.30, 0.43), (x, -Y - 0.32, 0.215), COND, 0.0)
    f("s", -4.8, Y + 0.03, 1.02, 1.5, 0.04, 0.08, "MAT_KcPlanksGrey", 0.0)
    for i in range(6):
        f("s", -5.35 + 0.22 * i, Y + 0.08, 1.00, 0.025, 0.10, 0.03, GREEND, 0.0)
    for i, m in ((0, CANVAS), (2, "MAT_KcTarpGrey"), (3, CANVAS)):
        cushion((0.17, 0.10, 0.46), (-5.35 + 0.22 * i, -Y - 0.10, 0.77), m, 0.3, r=0.04, wrinkle=0.02, n=5, seed=i)
    solid((12.4, 5.3, 1.0), (0, 0, H + 0.45))
    solid((9.0, 3.2, 0.4), (0, 0, H + 1.1))
    solid((2.3, 0.6, 0.95), (0, -Y - 0.32, 0.475))
    solid((1.9, 0.34, 0.48), (4.8, -Y - 0.32, 0.24))


@asset("CDE_Bloc", "Bloc d'habitatge estàndard", "edifici", "cde", budget=15000)
def bloc():
    """Quatre plantes de 3,2 m, 16,8 × 9,2 m: plafons iguals, caixa d'escala de pavès, baixants d'aigua amb comptador a cada pis."""
    X, Y, F, N = 8.4, 4.6, 3.2, 4
    H = F * N
    cols = (-6.6, -3.0, 3.0, 6.6)
    front, rear = [], []
    for k in range(N):
        z = F * k
        front += [(u - s * 0.75, z + 1.72, 1.45, 1.30) for u, s in zip(cols, (-1, 1, -1, 1))]
        front += [(u + s * 0.85, z + (1.92 if k == 0 else 1.33), 0.80, 0.90 if k == 0 else 2.08) for u, s in zip(cols, (-1, 1, -1, 1))]
        rear += [(u, z + 1.72, 1.30, 1.20) for u in (-7.0, -4.4, 4.4, 7.0)] + [(u, z + 2.0, 0.55, 0.65) for u in (-2.2, 2.2)]
    front += [(0, 1.2, 1.7, 2.4), (0, 8.0, 1.35, 8.4)]
    sides = [(0, F * k + 1.72, 1.2, 1.2) for k in range(N)]
    shell(-X, X, -Y, Y, H, {"s": front, "n": rear, "e": sides, "w": sides}, t=0.30, mat=CON)
    flat_roof(-X, X, -Y, Y, H, 0.8, 0.22, CON, GREEN)
    # Juntes: faixa a cada forjat i ranura vertical entre plafons
    for face, a, b, o in (("s", -X, X, Y), ("n", -X, X, Y), ("e", -Y, Y, X), ("w", -Y, Y, X)):
        for k in range(N + 1):
            f(face, 0, o + 0.01, F * k if k else 0.17, b - a + (0.10 if face in "sn" else -0.02), 0.08, 0.14 if k else 0.34, COND if k == 0 else CON, 0.0)
        for u in {"s": (-4.8, -1.2, 1.2, 4.8), "n": (-3.1, 3.1)}.get(face, (-1.55, 1.55)):
            f(face, u, o, H / 2 + 0.2, 0.035, 0.014, H - 0.5, COND, 0.0)
        for k in range(N):
            for u in {"s": (-8.1, 8.1), "n": ()}.get(face, (-4.2, 4.2)):
                tie(face, u, o, F * k + 0.62, 0.045) if face == "s" or k else None
                tie(face, u, o, F * k + 2.75, 0.045) if face == "s" else None
    # Plafons refets
    f("s", 3.0, Y + 0.02, 5 * F / 2 - F / 2 + 0.60, 3.48, 0.05, 0.94, PATCH, 0.0)
    f("s", -6.6 + 0.0, Y + 0.02, F * 3 + 0.60, 3.48, 0.05, 0.94, BRICK, 0.0)
    f("n", -3.4, Y + 0.02, F + 0.60, 3.0, 0.05, 0.94, BRICK, 0.0)
    f("n", 5.7, Y + 0.02, F * 2 + 0.60, 3.6, 0.05, 0.94, PATCH, 0.0)
    f("e", 3.05, X + 0.02, F * 2 + 1.6, 2.6, 0.05, 2.9, PATCH, 0.0)
    f("w", -3.05, X + 0.02, F + 1.6, 2.6, 0.05, 2.9, BRICK, 0.0)
    # Finestres; a la planta baixa, reixa
    rng = Random(14)
    for k in range(N):
        z = F * k
        for u, s in zip(cols, (-1, 1, -1, 1)):
            w1, w2 = u - s * 0.75, u + s * 0.85
            opening("s", (w1, z + 1.72, 1.45, 1.30), Y, "reixa" if k == 0 else "", rng.choice((0, 0, 0.35, 0.6)), 2, 1, glass=GLASS, frame=WHITE, sill=CON, depth=0.16)
            if k == 0:
                opening("s", (w2, 1.92, 0.80, 0.90), Y, "reixa", 0, 1, 1, glass=GLASS, frame=WHITE, sill=CON, depth=0.16)
                continue
            strip_window("s", w2, z + 1.33, 0.80, 2.08, Y, 1, 2, 0.16, WHITE, sill=None)
            # Balcó de safata: llosa, ampit de plafó i passamà
            out = 0.85
            f("s", w2, Y + out / 2, z + 0.22, 1.60, out, 0.14, CON, 0.0)
            f("s", w2, Y + out - 0.04, z + 0.72, 1.60, 0.07, 0.86, GREEN if (k + (u > 0)) % 2 else CON, 0.0)
            for q in (-1, 1):
                f("s", w2 + q * 0.77, Y + out / 2, z + 0.72, 0.06, out, 0.86, CON, 0.0)
            f("s", w2, Y + out - 0.04, z + 1.18, 1.68, 0.10, 0.06, GREEND, 0.0)
            solid((1.6, out, 1.1), (w2, -Y - out / 2, z + 0.68))
    for u, z, w, h in rear:
        strip_window("n", u, z, w, h, Y, 2 if w > 1 else 1, 1, 0.16, WHITE)
    for face in "ew":
        for u, z, w, h in sides:
            strip_window(face, u, z, w, h, X, 2, 1, 0.16, WHITE)
    # Caixa d'escala de pavès i portal amb marquesina
    f("s", 0, Y - 0.12, 8.0, 1.33, 0.06, 8.38, "MAT_KcGlassFrost", 0.0)
    f("s", 0, Y - 0.20, 8.0, 1.33, 0.04, 8.38, GREEND, 0.0)
    for i in range(1, 20):
        f("s", 0, Y - 0.08, 3.8 + 0.4 * i, 1.33, 0.05, 0.035, CON, 0.0)
    for i in range(1, 4):
        f("s", -0.665 + 0.3325 * i, Y - 0.08, 8.0, 0.035, 0.05, 8.38, CON, 0.0)
    for s in (-1, 1):
        f("s", s * 0.80, Y + 0.05, H / 2 + 1.5, 0.20, 0.26, H - 1.9, CON, 0.0)
        f("s", s * 0.42, Y - 0.10, 1.2, 0.82, 0.05, 2.36, GREEN, 0.0)
        f("s", s * 0.42, Y - 0.07, 1.62, 0.50, 0.04, 0.95, "MAT_CarGlass", 0.0)
        f("s", s * 0.10, Y - 0.04, 1.05, 0.04, 0.09, 0.30, ORANGE, 0.0)
    f("s", 0, Y - 0.20, 1.2, 1.7, 0.03, 2.4, DARK, 0.0)
    f("s", 0, Y + 0.70, 2.78, 3.2, 1.5, 0.16, CON, 0.02)
    f("s", 0, Y + 1.47, 2.78, 3.24, 0.05, 0.20, GREEN, 0.0)
    for s in (-1, 1):
        f("s", s * 1.40, Y + 1.25, 1.35, 0.14, 0.14, 2.72, CON, 0.0)
        solid((0.16, 0.16, 2.7), (s * 1.40, -Y - 1.25, 1.35))
    f("s", 0, Y + 0.78, 0.07, 3.4, 1.7, 0.14, CON, 0.015)
    solid((3.4, 1.7, 0.14), (0, -Y - 0.78, 0.07))
    f("s", 0, Y + 1.42, 3.16, 2.9, 0.06, 0.62, GREEN, 0.0)
    words("s", 0, Y + 1.445, 2.98, "BLOQUE 14", 0.36, WHITE, 0.03)
    f("s", 0, Y + 1.42, 3.49, 3.0, 0.10, 0.05, GREEND, 0.0)
    f("s", 0, Y + 0.7, 2.68, 0.9, 0.16, 0.05, LAMP, 0.0)
    anchor("door", (0, -Y, 0.14), 0, 1.6, 2.3)
    anchor("light", (0, -Y - 0.8, 2.45))
    f("s", 1.55, Y + 0.06, 1.45, 0.50, 0.12, 0.62, GREEN, 0.0)          # bústies
    for i in range(8):
        f("s", 1.43 + 0.24 * (i % 2), Y + 0.13, 1.23 + 0.145 * (i // 2), 0.20, 0.02, 0.11, WHITE, 0.0)
    # Baixants d'aigua blaus amb un comptador per planta
    for u in (-4.8, 4.8):
        add(L.cylinder(0.065, H + 0.4, place("s", u, Y + 0.13, H / 2 + 0.2), mat_name=WATER, segments=10))
        for k in range(N):
            f("s", u, Y + 0.10, F * k + 1.15, 0.30, 0.22, 0.24, WATER, 0.0)
            f("s", u, Y + 0.215, F * k + 1.19, 0.20, 0.012, 0.07, WHITE, 0.0)
            f("s", u, Y + 0.08, F * k + 2.4, 0.20, 0.16, 0.05, GREEND, 0.0)
        inventory_plate("s", u + (0.55 if u < 0 else -0.55), Y, 0.75, "CE-14%s" % ("A" if u < 0 else "B"), 0.09)
    for u in (-5.7, 5.7):
        downpipe("n", u, Y, H, 0.2, ZN)
    # Conducte de ventilació comú, amb una reixeta per planta, al mig del darrere
    f("n", 0, Y + 0.28, H / 2 + 0.55, 1.5, 0.60, H + 1.1, CON, 0.0)
    f("n", 0, Y + 0.28, H + 1.16, 1.7, 0.80, 0.12, GREEN, 0.0)
    for k in range(N):
        f("n", 0, Y + 0.585, F * k + 2.3, 0.9, 0.03, 0.62, GREEND, 0.0)
        for i in range(4):
            f("n", 0, Y + 0.605, F * k + 2.06 + 0.16 * i, 0.9, 0.05, 0.03, GREEN, 0.0) if i < 3 else None
        f("n", 0, Y + 0.29, F * k + (0.17 if k == 0 else 0), 1.6, 0.70, 0.34 if k == 0 else 0.14, COND if k == 0 else CON, 0.0)
    # Número gegant als testers i emblema
    for face in "ew":
        words(face, 3.05 if face == "w" else -3.05, X, H - 2.55, "14", 1.75, GREEND, 0.03, 1)
        emblem_cde(face, 3.05 if face == "w" else -3.05, X - 0.005, H - 3.75, 0.62, GREEND, 0.03)
    # Terrat: caixeta d'escala, dipòsits numerats, plaques, antena i megafonia
    shell(-1.5, 1.5, -1.6, 1.4, H + 2.5, {"n": [(0, H + 1.05, 1.0, 2.1)]}, t=0.18, mat=CON, z0=H - 0.05)
    f("s", 0, 0.10, H + 2.56, 3.3, 3.3, 0.14, COND, 0.0)
    steel_door("n", 0, 1.4, 0.96, 2.06, H, None, link=False)
    for i, x in enumerate((-5.6, -3.9, 4.2)):
        turn([(0, 0), (0.70, 0), (0.72, 0.05), (0.72, 1.55), (0.76, 1.58), (0.76, 1.66), (0.2, 1.82), (0, 1.82)], GREEN, (x, 0.6, H + 0.35), segs=14)
        for a in (-0.5, 0.5):
            box((1.5, 0.16, 0.36), (x, 0.6 + a, H + 0.17), COND, 0.0)
    pipe([(-3.9, -0.1, H + 0.55), (-3.9, -1.2, H + 0.55), (-4.8, -1.2, H + 0.55), (-4.8, -Y - 0.13, H + 0.98)], 0.06, WATER, 0.15, 8)
    antenna(6.4, 1.6, H, 2.8, 2)
    for x in (6.0, 7.6):
        box((0.06, 0.06, 1.9), (x, -2.4, H + 0.95), GREEND, 0.0)
    for z in (1.55,):
        cable((6.0, -2.4, H + z), (7.6, -2.4, H + z), 0.05, 0.008, GREEND, 3)
    sheet(lambda a, b: (6.25 + 0.9 * a, -2.4 + 0.05 * sin(a * 9) * b, H + 1.52 - 0.72 * b), 8, 4, 0.01, "MAT_KcClothWhite")
    horn_speaker((X - 0.5, -Y + 0.12, H + 1.25), 0.5, 1.0)
    cyl(0.035, 0.55, (X - 0.5, -Y + 0.12, H + 0.95), GREEND, segs=8)
    solid((3, 3, 2.6), (0, -0.1, H + 1.3))
