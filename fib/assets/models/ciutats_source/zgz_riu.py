"""Zaragoza, enginyeria del riu: assut, sala de turbines i resclosa.

És el cor de la ciutat. Tot comparteix cotes: passeig i passeres a z = 5,00, aigua alta a 4,00,
aigua baixa a 1,00.
"""
from zgz_parts2 import *  # noqa: F401,F403


def sluice(u, lift, number, o=0.0):
    """Comporta de 5,2 × 3,1 m amb nervis, guies, dues cremalleres i el seu grup motor a dalt."""
    z0 = 1.15 + lift
    f("s", u, o, z0 + 1.55, 5.30, 0.12, 3.10, GREEN, 0.0)
    many("s", [(u, o + 0.15, z0 + z, 5.24, 0.22, 0.12) for z in (0.08, 0.80, 1.55, 2.30, 3.02)] + [(u + q, o + 0.13, z0 + 1.55, 0.10, 0.18, 3.0) for q in (-2.5, -1.25, 0.0, 1.25, 2.5)], GREEN)
    f("s", u, o, z0 - 0.03, 5.30, 0.16, 0.10, DARK, 0.0)
    for s in (-1, 1):
        rack("s", u + s * 1.55, o + 0.32, z0 + 2.2, z0 + 7.9, side=-s)
        f("s", u + s * 1.55, o + 0.26, z0 + 2.45, 0.36, 0.26, 0.50, GREEND, 0.0)
        # Pinyó, eix i caixa reductora sobre la plataforma
        gear(place("s", u + s * 1.55 - s * 0.36, o + 0.32, 9.28), "y", 0.27, 0.12, 12, "MAT_KcBrassPolished")
        f("s", u + s * 1.02, o + 0.32, 9.02, 0.10, 0.62, 1.04, GREEND, 0.0)
        f("s", u + s * 1.72, o + 0.32, 9.25, 0.12, 0.44, 0.56, GREEND, 0.0)
        cyl(0.045, 0.55, place("s", u + s * 1.19, o + 0.12, 9.28), STEEL, AXIS["y"], 8)
        gear(place("s", u + s * 1.19, o - 0.12, 9.28), "y", 0.36, 0.09, 16, GREEND)
        gear(place("s", u + s * 0.68, o - 0.12, 9.28), "y", 0.17, 0.10, 8, STEEL)
        cyl(0.045, 0.40, place("s", u + s * 0.68, o + 0.02, 9.28), STEEL, AXIS["y"], 8)
    f("s", u, o + 0.10, 9.12, 1.10, 0.62, 0.95, GREEN, 0.02)
    turn([(0, 0), (0.25, 0), (0.25, 0.62), (0.18, 0.70), (0, 0.70)], GREEN, place("s", u, o + 0.10, 9.58), segs=12)
    many("s", [(u + 0.09 * k, o + 0.355, 9.90, 0.03, 0.04, 0.46) for k in (-2, -1, 0, 1, 2)], GREEND)
    handwheel(place("s", u, o + 0.62, 9.12), 0.24, "y")
    cyl(0.03, 0.26, place("s", u, o + 0.50, 9.12), STEEL, AXIS["y"], 8)
    words("s", u, 3.80, 4.56, "C" + number, 0.24, WHITE, 0.02)


@asset("ZGZ_Assut", "Assut amb comportes", "infra", "zaragoza", budget=26000)
def assut():
    """Presa de 21,6 m amb tres comportes de cremallera; passera transitable a z = 5,00 de costat a costat. Aigua alta (z = 4,00) a +Y, baixa (1,00) a -Y."""
    piers, bays_, W = (-10.05, -3.35, 3.35, 10.05), (-6.7, 0.0, 6.7), 0.75
    for i, x in enumerate(piers):
        n = [(x - W, -4.6), (x - W * 0.55, -5.35), (x + W * 0.55, -5.35), (x + W, -4.6), (x + W, 3.6), (x, 5.0), (x - W, 3.6)]
        obj = add(prism_xy(n, 0.0, 4.72, CON))
        sweep(n, 4.70, closed_profile(((0.0, 0.0), (0.10, 0.08), (0.10, 0.28), (0.0, 0.30)), -0.3), COND)
        add(prism_xy([(x + (a - x) * 0.99, b * 0.995) for a, b in n], 4.7, 4.96, CON))
        sweep(n, 0.0, closed_profile(((0.10, 0.0), (0.10, 0.95), (0.0, 1.08))), COND)
        for z in (1.95, 3.35):
            sweep(n, z, closed_profile(((0.004, 0.0), (0.004, 0.035)), -0.02), COND)
        solid((2 * W, 8.2, 5.0), (x, -0.5, 2.5))
        solid((0.8, 1.2, 5.0), (x, 4.2, 2.5))
        solid((0.9, 0.7, 5.0), (x, -4.95, 2.5))
        words("s", x, 5.35, 3.72, str(i + 1), 0.62, GREEND, 0.03)
        level_rule("s", x, 5.355, 0.95, 3.25, i in (0, 3))
        # Pòrtic de formigó que aguanta la plataforma de maniobra
        for y in (-0.62, 1.05):
            box((0.62, 0.42, 3.75), (x, y, 6.80), CON, 0.03, segs=1)
        box((0.66, 2.35, 0.36), (x, 0.22, 8.50), CON, 0.03, segs=1)
        for face, o in (("e", x + W), ("w", -(x - W))):
            if (i, face) in ((0, "w"), (3, "e")):
                continue
            for u in (-0.16, 0.18):                                 # guies de la comporta
                f(face, u - 0.0 + 0.0, o + 0.02, 5.0, 0.09, 0.18, 7.4, GREEND, 0.0)
    # Plataforma de maniobra
    for y in (-0.62, 1.05):
        beam((-10.7, y, 8.82), (10.7, y, 8.82), 0.30, 0.20, GREEN, 0.03)
    for x0, x1 in ((-10.8, -8.6), (-4.8, -1.9), (1.9, 4.8), (8.6, 10.8)):
        grating(x0, x1, -0.82, 1.25, 9.0, GREEN, 0.30)
    for u in bays_:
        grating(u - 1.9, u + 1.9, 0.02, 1.25, 9.0, GREEN, 0.30)
        grating(u - 1.25, u + 1.25, -0.82, 0.02, 9.0, GREEN, 0.30)
        for s in (-1, 1):
            box((0.10, 0.84, 0.10), (u + s * 1.9, -0.40, 8.94), GREEND, 0)
    solid((21.6, 2.07, 0.12), (0, 0.215, 8.94))
    for y in (-0.82, 1.25):
        solid((21.5, 0.06, 1.1), (0, y, 9.55))
    guard([(-10.75, -0.82), (10.75, -0.82), (10.75, 1.25), (-10.75, 1.25)], 9.0, GREEN, step=1.9, close=True)
    # Umbral, aigua i comportes; la del mig és oberta i raja
    for u, lift, num in zip(bays_, (0.0, 1.55, 0.0), "123"):
        prof = [(4.4, 0.0), (4.4, 0.75), (1.2, 1.12), (0.2, 1.15), (-0.8, 0.95), (-1.9, 0.45), (-3.2, 0.22), (-5.2, 0.22), (-5.2, 0.0)]
        L._shade(add(loft([[(u + s * 2.62, y, z) for y, z in prof] for s in (-1, 1)], "Llindar", COND)), 40.0)
        many("s", [(u + q, 4.3, 0.40, 0.42, 0.55, 0.42) for q in (-1.9, -0.65, 0.65, 1.9)], CON, 0.8)
        sluice(u, lift, num)
        water(u - 2.6, u + 2.6, 0.08, 4.45, 0.7, HIGH, RIVER)
        water(u - 2.6, u + 2.6, -5.25, -2.3 if lift else -0.7, 0.21, LOW, RIVER)
        solid((5.2, 0.35, 3.1), (u, 0, 2.7 + lift))
        solid((5.2, 6.0, 0.9), (u, 0, 0.45))
        if lift:
            nappe("s", u, 5.1, [(-0.3, 2.68, 1.40), (0.3, 2.66, 1.42), (1.0, 2.45, 1.30), (1.7, 1.95, 1.05), (2.4, 1.35, 0.75), (3.0, 1.06, 0.6)])
            sheet(lambda a, b, u=u: place("s", u - 2.5 + 5.0 * a, 0.35 + 2.55 * b, 2.70 - 1.55 * b ** 1.9 + 0.05 * sin(a * 40)), 30, 5, 0.03, "MAT_KcGlassFrost")
            foam([(u - 2.1 + 0.6 * i, -2.75 - 0.2 * (i % 2), 0.98) for i in range(8)] + [(u - 1.8 + 1.2 * i, -3.7, 0.98) for i in range(4)], 3, n=4)
        else:
            foam([(u + q, -0.55 - 0.12 * (k % 2), 1.0) for k, q in enumerate((-2.2, -1.3, -0.2, 0.7, 1.9))], 5, (0.05, 0.12), n=3)
    # Passera de servei per aigües avall
    for u in (-6.7, 0.0, 6.7):
        for y in (-3.75, -1.55):
            beam((u - 2.65, y, 4.70), (u + 2.65, y, 4.70), 0.32, 0.18, GREEN, 0.03)
        box((5.24, 2.5, 0.14), (u, -2.65, 4.93), CON, 0.0)
    many_top([(-10.0 + 1.25 * i, -2.65, 0.05, 2.4) for i in range(17)], 4.99, 0.012, COND)
    guard([(-10.78, -3.86), (10.78, -3.86)], DECK, GREEN, step=1.8)
    for a, b in ((-10.78, -7.6), (-5.8, 5.8), (7.6, 10.78)):
        guard([(a, -1.42), (b, -1.42)], DECK, GREEN, step=1.8)
    solid((21.6, 2.5, 0.3), (0, -2.65, 4.85))
    solid((21.5, 0.08, 1.1), (0, -3.86, 5.55))
    # Quadre de control, escala a la plataforma, llums i rètol
    f("s", -6.7, 1.30, 5.62, 1.5, 0.30, 1.25, GREEN, 0.02)
    many("s", [(-6.7 + 0.42 * k, 1.47, 5.95, 0.30, 0.05, 0.30) for k in (-1, 0, 1)], WHITE)
    for k in (-1, 0, 1):
        gauge("s", -6.7 + 0.42 * k, 1.50, 5.95, 0.11, 0.9 - 0.7 * k)
        f("s", -6.7 + 0.42 * k, 1.50, 5.52, 0.07, 0.14, 0.20, ORANGE, 0.0)
    solid((1.5, 0.35, 1.25), (-6.7, -1.30, 5.62))
    anchor("npc", (-6.7, -2.2, DECK), 180)
    ladder("s", 10.05, 0.83, 4.98, 10.0, 0.44, GREEND)
    anchor("climb", (10.05, -1.2, DECK), 0, 0.44, 4.2)
    for x in piers[1:3]:
        bulkhead("s", x, 0.83, 7.6, 0.6)
    for x in (-3.35, 3.35):
        f("s", x, 0.90, 9.42, 2.7, 0.05, 0.52, GREEN, 0.0)
        words("s", x, 0.925, 9.29, "AZUD 1 · EBRO" if x < 0 else "COTA 4,00", 0.24, WHITE)
        for q in (-1.2, 1.2):
            f("s", x + q, 0.86, 9.35, 0.06, 0.08, 0.6, GREEND, 0.0)
    inventory_plate("s", 3.35, 0.815, 6.2, "CE-0101", 0.10)
    anchor("sign", (-3.35, -1.1, 9.4))


def generator(x, y, z, num, turnk=0.0):
    """Grup turbina-alternador d'eix vertical, 2,9 m a la vista."""
    turn([(0, 0), (1.75, 0), (1.75, 0.16), (1.55, 0.22), (1.55, 0.50), (1.28, 0.56), (1.28, 1.70), (1.40, 1.76), (1.40, 1.92), (1.0, 2.02), (0.62, 2.10), (0.62, 2.62), (0.70, 2.68), (0.70, 2.78), (0.25, 2.95), (0, 2.95)], GREEN, (x, y, z), segs=24, angle=35)
    turn([(1.29, 1.02), (1.30, 1.02), (1.30, 1.26), (1.29, 1.26)], WATER, (x, y, z), segs=24, angle=35)
    for i in range(12):
        a = tau * i / 12
        box((0.16, 0.07, 1.05), (x + 1.32 * cos(a), y + 1.32 * sin(a), z + 1.13), GREEND, 0, (0, 0, a))
    turn([(0, 0), (0.20, 0), (0.20, 0.30), (0.10, 0.36), (0, 0.36)], "MAT_KcBrassPolished", (x, y, z + 2.94), segs=12)
    n = len(P)
    words("s", 0, 0, z + 1.42, num, 0.36, WHITE, 0.02)
    wrap(P[n:], 1.30, x, y, 0.0, 0.12)
    solid((2.9, 2.9, 2.8), (x, y, z + 1.4))


@asset("ZGZ_SalaTurbines", "Sala de turbines", "edifici", "zaragoza", budget=24000)
def sala_turbines():
    """Central de 21 × 11 m: basament de 5 m al riu amb tres desguassos i, a sobre, la sala de vidre amb tres grups. S'hi entra pel darrere, a z = 5,00."""
    X, Y0, Y1, Z, H = 10.5, -5.5, 5.5, DECK, 11.2
    bays_ = (-6.6, 0.0, 6.6)
    # Basament amb voltes de sortida
    holes = [rect_hole(u, 0.0, 4.2, 3.5) for u in bays_]
    shell(-X, X, Y0, Y1, Z - 0.05, {"s": holes}, t=1.6, mat=CON, collide=False)
    box((2 * X - 0.5, Y1 - Y0 - 0.5, 0.30), (0, 0, Z - 0.17), CON, 0)
    solid((2 * X, 9.0, Z), (0, 1.0, Z / 2))
    solid((2 * X, 2.0, 1.4), (0, -4.5, Z - 0.7))
    for x in (-9.6, -3.3, 3.3, 9.6):
        solid((1.8 if abs(x) > 5 else 2.4, 2.0, Z), (x, -4.5, Z / 2))
        # Contraforts en proa entre desguassos
        w = 0.62
        add(loft([[(x + s * w * k, y, z) for s, y in ((-1, Y0 + 0.05), (-0.45, Y0 - g), (0.45, Y0 - g), (1, Y0 + 0.05))] for z, g, k in ((0, 1.25, 1.0), (2.6, 1.05, 1.0), (4.2, 0.35, 0.9), (4.7, 0.10, 0.85))], "Proa", COND))
    for i, u in enumerate(bays_):
        curve = [(u + a, 2.2 + b) for a, b in low_arc(4.16, 1.15, 0.0, 12)]
        spandrel("s", curve, 3.52, -Y0 - 1.6 + 0.01, -Y0 - 0.01, CON)
        ribbon("s", [(u + 2.12, 0.2)] + [(p * 1.02 - u * 0.02, q + 0.13) for p, q in curve] + [(u - 2.12, 0.2)], -Y0 - 0.02, 0.26, 0.10, COND)
        f("s", u, 3.6, 1.8, 4.3, 0.10, 3.6, DARK, 0.0)
        many("s", [(u - 1.8 + 0.4 * k, 3.72, 2.4, 0.06, 0.08, 2.0) for k in range(10)], GREEND)
        nappe("s", u, 4.1, [(3.7, 1.65, 1.0), (4.6, 1.62, 1.0), (5.5, 1.45, 1.0), (6.3, 1.12, 0.8), (7.0, 1.0, 0.75)])
        foam([(u - 1.7 + 0.68 * k, Y0 - 1.0 - 0.25 * (k % 2), 1.02) for k in range(6)], i, n=4)
        words("s", u, -Y0, 4.02, "ABC"[i], 0.42, GREEND, 0.03)
        for s in (-1, 1):
            tie("s", u + s * 1.4, -Y0, 4.25, 0.05)
    water(-X, X, Y0 - 1.6, Y0 + 1.0, 0.0, LOW - 0.02, RIVER)
    # Imposta i balcó de servei cap al riu
    moulding("s", -X, X, -Y0, Z - 0.35, ((0.06, 0), (0.30, 0.14), (0.30, 0.34), (0.0, 0.34)), COND)
    # Estructura: pilars de formigó cada 3,3 m, vidre a tota alçada i coberta
    cols = [-X + 0.35 + (2 * X - 0.7) * i / 6 for i in range(7)]
    for x in cols:
        for y, s in ((Y0 + 0.40, -1), (Y1 - 0.40, 1)):
            low = Z + 2.85 if s > 0 and abs(x) < 0.1 else Z - 0.06    # el pilar de la porta penja de la llinda
            add(loft([[(x + a, y + b, z) for a, b in ((-0.20, -0.32 * s), (0.20, -0.32 * s), (0.20, 0.32 * s + g * s), (-0.20, 0.32 * s + g * s))] for z, g in ((low, 0.0), (H - 0.6, 0.0), (H, 0.28))], "Pilar", CON))
        beam((x, Y0 + 0.4, H - 0.05), (x, Y1 - 0.4, H - 0.05), 0.60, 0.26, GREEN, 0.04)
    for x in (-X + 0.35, X - 0.35):
        for y in (-1.8, 1.8):
            box((0.36, 0.40, H - Z), (x, y, (H + Z) / 2), CON, 0.02, segs=1)
    gl = "MAT_KcGlassClear"
    for face, o, a, b in (("s", -Y0 - 0.42, -X + 0.35, X - 0.35), ("n", Y1 - 0.42, -X + 0.35, X - 0.35), ("e", X - 0.36, Y0 + 0.4, Y1 - 0.4), ("w", X - 0.36, Y0 + 0.4, Y1 - 0.4)):
        m, w = (a + b) / 2, b - a
        door = face == "n"
        if door:
            for c, d in ((a, -1.65), (1.65, b)):
                f(face, (c + d) / 2, o, (Z + H) / 2, d - c, 0.03, H - Z, gl, 0.0)
                solid((d - c, 0.4, 2.6), place(face, (c + d) / 2, o, Z + 1.3))
            f(face, 0, o, (Z + 2.75 + H) / 2, 3.3, 0.03, H - Z - 2.75, gl, 0.0)
        else:
            if face == "s":                                         # filada de finestres pivotants, obertes per la calor de les màquines
                f(face, m, o + 0.02, Z + 0.70, w, 0.16, 0.62, COND, 0.0)
                f(face, m, o, (Z + 2.75 + H) / 2, w, 0.03, H - Z - 2.75, gl, 0.0)
                for k in range(18):
                    c = a + w * (k + 0.5) / 18
                    x, y, z = place(face, c, o, Z + 1.88)
                    with group((x, y, z), (1.12, 0, 0)):
                        box((w / 18 - 0.10, 0.02, 1.62), (0, 0, 0), gl, 0)
                        many("s", [(0, 0, q * 0.81, w / 18 - 0.06, 0.05, 0.05) for q in (-1, 1)] + [(q * (w / 36 - 0.05), 0, 0, 0.05, 0.05, 1.62) for q in (-1, 1)], GREEN, back=True)
            else:
                f(face, m, o, (Z + H) / 2, w, 0.03, H - Z, gl, 0.0)
            solid((w, 0.4, 5.5) if face == "s" else (0.4, w, 5.5), place(face, m, o, Z + 2.75))
        n = 18 if face in "sn" else 9
        items = [(a + w * i / n, o + 0.02, (Z + H) / 2, 0.06, 0.12, H - Z) for i in range(n + 1) if not (door and abs(a + w * i / n) < 1.5)]
        for zz in (1.0, 2.75, 4.4):
            if door and zz < 2.7:
                items += [((c + d) / 2, o + 0.02, Z + zz, d - c, 0.10, 0.07) for c, d in ((a, -1.65), (1.65, b))]
            else:
                items.append((m, o + 0.02, Z + zz, w, 0.10, 0.07))
        many(face, items, GREEN, back=True)
        f(face, m, o + 0.02, Z + 0.20, w, 0.16, 0.42, COND, 0.0) if not door else [f(face, (c + d) / 2, o + 0.02, Z + 0.20, d - c, 0.16, 0.42, COND, 0.0) for c, d in ((a, -1.65), (1.65, b))]
    # Coberta: llosa amb fris, lluernari en serra i rètol
    box((2 * X + 0.9, Y1 - Y0 + 0.9, 0.34), (0, 0, H + 0.40), CON, 0.04, segs=1)
    box((2 * X + 1.3, Y1 - Y0 + 1.3, 0.16), (0, 0, H + 0.63), COND, 0.0)
    solid((2 * X + 0.9, Y1 - Y0 + 0.9, 0.9), (0, 0, H + 0.4))
    for i in range(5):
        x = -7.6 + 3.8 * i
        add(loft([[(x + a, y, H + 0.70 + b) for a, b in ((-1.3, 0), (1.3, 0), (1.3, 0.15), (-1.05, 1.25), (-1.3, 1.25))] for y in (-3.6, 3.6)], "Serra", ZN))
        f("w", 0, -(x - 1.32), H + 1.36, 6.8, 0.05, 0.86, GLASS, 0.0)
        many("w", [(-3.4 + 0.85 * k, -(x - 1.35), H + 1.36, 0.06, 0.06, 0.9) for k in range(9)], GREEND)
    f("s", 0, -Y0 + 0.30, H + 1.23, 11.4, 0.20, 1.14, GREEN, 0.02)
    words("s", 0.75, -Y0 + 0.40, H + 1.04, "CENTRAL DEL EBRO", 0.52, WHITE, 0.05, 4)
    emblem_cde("s", -4.75, -Y0 + 0.40, H + 1.27, 0.40, WHITE, 0.05)
    anchor("sign", (0, Y0 - 0.5, H + 1.2))
    # Interior: tres grups, quadres, pont grua i llums
    for i, u in enumerate(bays_):
        generator(u, -1.2, Z, "ABC"[i])
        for z in (H - 0.62,):
            box((1.7, 0.28, 0.10), (u, 1.5, z + 0.05), GREEND, 0)
            many_top([(u - 0.6, 1.5, 0.04, 0.04), (u + 0.6, 1.5, 0.04, 0.04)], H - 0.57, 0.84, GREEND)
            box((1.55, 0.18, 0.04), (u, 1.5, z - 0.02), LAMP, 0)
        anchor("light", (u, 1.5, H - 1.1))
        guard([(u - 2.1, 1.0), (u + 2.1, 1.0)], Z, GREEN, step=1.4, toe=False)
        solid((4.2, 0.08, 1.1), (u, 1.0, Z + 0.55))
    for y in (-4.55, 4.55):
        box((2 * X - 1.0, 0.22, 0.30), (0, y, 9.55), GREEN, 0)
    for x in cols:
        for y, s in ((-4.72, 1), (4.72, -1)):
            box((0.24, 0.42, 0.24), (x, y - 0.0, 9.30), CON, 0)
    for dx in (-0.55, 0.55):
        box((0.26, 9.4, 0.48), (3.3 + dx, 0, 9.93), ORANGE, 0)
    box((1.7, 1.1, 0.50), (3.3, 0.8, 10.35), GREEND, 0.02)
    cable((3.3, 0.8, 10.1), (3.3, 0.8, 8.3), 0.0, 0.025, DARK, 2)
    box((0.34, 0.26, 0.40), (3.3, 0.8, 8.15), ORANGE, 0.03)
    ring(0.13, 0.03, (3.3, 0.8, 7.85), STEEL, (pi / 2, 0, 0), 12, 5)
    for x in (-7.4, 7.4):
        f("s", x, -4.55, Z + 1.05, 2.6, 0.45, 2.1, GREEN, 0.01)
        many("s", [(x - 0.95 + 0.38 * k, -4.30, Z + 1.55, 0.28, 0.06, 0.28) for k in range(6)], WHITE)
        many("s", [(x - 0.95 + 0.38 * k, -4.30, Z + 1.05, 0.08, 0.10, 0.18) for k in range(6)], ORANGE)
        solid((2.6, 0.5, 2.1), (x, 4.55, Z + 1.05))
    # Entrada: marquesina i fulles corredisses obertes
    for s in (-1, 1):
        f("n", s * 2.45, Y1 - 0.30, Z + 1.35, 1.5, 0.06, 2.65, GREEN, 0.0)
        many("n", [(s * 2.45, Y1 - 0.25, Z + 1.75, 1.1, 0.05, 1.3)], GLASS)
    f("n", 0, Y1 + 0.45, Z + 2.95, 4.6, 1.9, 0.16, CON, 0.02)
    f("n", 0, Y1 + 1.36, Z + 2.95, 4.6, 0.08, 0.30, GREEN, 0.0)
    words("n", 0, Y1 + 1.40, Z + 2.86, "TURNOS A · B · C", 0.17, WHITE)
    bulkhead("n", 0, Y1 - 0.38, Z + 3.35, 0.6)
    anchor("door", (0, Y1 - 0.4, Z), 180, 3.0, 2.7)
    anchor("npc", (-3.3, 2.4, Z), 0)
    inventory_plate("s", 9.6, -Y0 + 0.0, 4.35, "CE-0102", 0.10)


@asset("ZGZ_Resclosa", "Resclosa de canal", "infra", "zaragoza", budget=18000)
def resclosa():
    """Resclosa de 8,6 × 17 m amb dues portes de busca; cambra de 5 m d'ample. Es travessa a peu per damunt de les portes (z = 5,00)."""
    A, W, Y = 2.5, 1.8, 8.5
    for s in (-1, 1):
        x = s * (A + W / 2)
        # Mur amb nínxol per a cada fulla oberta
        box((W, 2 * Y, 4.70), (x, 0, 2.35), CON, 0.0)
        for i in range(8):
            f("w" if s > 0 else "e", -Y + 2.125 * (i + 0.5), -A + 0.006, 2.75, 0.03, 0.03, 3.4, COND, 0.0)
        for z in (1.55, 3.1):
            f("w" if s > 0 else "e", 0, -A + 0.006, z, 2 * Y, 0.03, 0.04, COND, 0.0)
        box((W + 0.12, 2 * Y, 0.30), (x, 0, 4.85), CON, 0.0)
        box((0.34, 2 * Y, 0.34), (s * (A + 0.10), 0, 4.85), ALAB, 0.0)
        f("w" if s < 0 else "e", 0, A + W + 0.03, 0.35, 2 * Y, 0.16, 0.70, COND, 0.0)
        for i in range(4):
            f("w" if s < 0 else "e", -6.0 + 4.0 * i, A + W + 0.05, 2.4, 0.42, 0.22, 4.4, CON, 0.0)
        solid((W, 2 * Y, DECK), (x, 0, DECK / 2))
        for y in (-7.6, -1.6, 1.6, 7.6):
            bollard(s * (A + 0.62), y, DECK)
        # Escala de mà encastada a la cambra
        for y in (0.0,):
            f("w" if s > 0 else "e", y, -A + 0.02, 2.7, 0.62, 0.05, 4.4, DARK, 0.0)
            ladder("w" if s > 0 else "e", y, -A - 0.02, 0.5, 5.0, 0.42, STEEL)
        guard([(s * (A + W - 0.10), -Y + 0.1), (s * (A + W - 0.10), Y - 0.1)], DECK, GREEN, step=2.1)
        solid((0.08, 2 * Y - 0.2, 1.1), (s * (A + W - 0.10), 0, DECK + 0.55))
    box((2 * A + 0.1, 2 * Y, 0.24), (0, 0, 0.12), COND, 0)
    solid((2 * A, 2 * Y, 0.24), (0, 0, 0.12))
    # Dues parelles de fulles en angle, encarades a l'aigua alta (+Y)
    for yk, zh, num in ((-5.6, 2.55, "1"), (4.6, HIGH, "2")):
        rise = 0.95
        for s in (-1, 1):
            a, b = Vector((s * (A - 0.02), yk)), Vector((s * 0.015, yk + rise))
            d = (b - a).normalized()
            ang = atan2_(d.y, d.x) if s < 0 else atan2_(-d.y, -d.x)
            c = (a + b) / 2
            ln = (b - a).length
            with group((c.x, c.y, 0), (0, 0, ang)):
                f("s", 0, 0, 2.55, ln, 0.16, 4.55, GREEN, 0.0)
                for face in "sn":
                    many(face, [(0, 0.15, z, ln - 0.06, 0.16, 0.14) for z in (0.42, 1.25, 2.10, 2.95, 3.80, 4.72)] + [(q * ln * 0.46, 0.14, 2.55, 0.16, 0.14, 4.5) for q in (-1, 0, 1)], GREEN)
                f("s", 0, 0.42, 4.93, ln, 0.70, 0.07, GREEND, 0.0)
                for q in (-0.42, 0.0, 0.42):
                    f("s", q * ln, 0.40, 4.82, 0.06, 0.72, 0.12, GREEND, 0.0)
                for z in (0.52, 1.04):
                    f("s", 0, 0.76, 4.96 + z, ln, 0.045, 0.045, GREEN, 0.0)
                many("s", [(q * ln * 0.47, 0.76, 5.45, 0.045, 0.045, 1.05) for q in (-1, 0, 1)], GREEN, back=True)
                words("s", 0.61 * s, 0.085, 3.17, num + ("A" if s < 0 else "B"), 0.40, WHITE, 0.035)
                f("s", 0.0, 0.13, 0.86, 0.62, 0.14, 0.50, GREEND, 0.0)
            solid((ln, 0.95, DECK - 0.03), (c.x, c.y - 0.25, (DECK - 0.03) / 2), round(ang * 57.29578, 1))
            # Maniobra: corona dentada, cremallera de braç i cabrestant
            hx, hy = s * (A + 0.95), yk + 0.55
            gear((hx, hy, DECK + 0.62), "z", 0.34, 0.12, 14, "MAT_KcBrassPolished")
            turn([(0, 0), (0.42, 0), (0.42, 0.10), (0.24, 0.16), (0.20, 0.52), (0, 0.52)], GREEN, (hx, hy, DECK), segs=14)
            turn([(0, 0), (0.12, 0), (0.12, 0.34), (0.20, 0.40), (0.20, 0.46), (0, 0.46)], GREEN, (hx, hy, DECK + 0.68), segs=12)
            box((1.05, 0.06, 0.06), (hx, hy, DECK + 1.06), ORANGE, 0)
            add(bar3((hx - s * 0.15, hy - 0.12, DECK + 0.58), (a.x + (b.x - a.x) * 0.55, a.y + (b.y - a.y) * 0.55 - 0.12, DECK + 0.10), 0.14, 0.12, GREEND, 0.0))
            solid((0.8, 0.8, 1.1), (hx, hy, DECK + 0.55))
    # Aigua: baixa davant, a mig omplir dins i alta al darrere; filtracions a les portes
    water(-A, A, -Y, -5.45, 0.2, LOW, RIVER)
    water(-A, A, -4.55, 4.85, 0.2, 2.55, RIVER)
    water(-A, A, 5.75, Y, 0.2, HIGH, RIVER)
    for q, y, z in ((-0.9, -5.35, 1.35), (0.04, -4.75, 2.1), (1.2, 5.10, 2.9)):
        nappe("s", q, 0.16, [(-y, z, 0.04), (-y + 0.45, z - 0.15, 0.04), (-y + 0.85, z - 0.65, 0.05), (-y + 1.0, max(1.0 if y < 0 else 2.5, z - 1.4), 0.05)], "MAT_KcGlassFrost")
    foam([(-0.9, -6.4, 1.0), (0.1, -5.9, 1.0), (1.2, 4.0, 2.55)], 2, (0.08, 0.18), n=4)
    # Caseta de comandament, semàfor de pas, regles i fanals
    x, y = 3.40, 0.0
    level_rule("w", -7.6, -A + 0.0, 0.8, 4.6)
    level_rule("e", -7.6, -A + 0.0, 0.8, 4.6)
    for s in (-1, 1):
        px = s * (A + 0.35)
        box((0.10, 0.10, 2.6), (px, -8.2, DECK + 1.3), GREEN, 0)
        box((0.26, 0.20, 0.62), (px, -8.24, DECK + 2.5), GREEND, 0.01)
        turn([(0, 0), (0.08, 0), (0.08, 0.03), (0, 0.03)], "MAT_KcSignalRed" if s < 0 else "MAT_KcSignalGreen", (px, -8.34, DECK + (2.64 if s < 0 else 2.36)), (pi / 2, 0, 0), 10)
    quay_lamp(-3.55, 3.2, DECK, 3.6, pi / 2)
    quay_lamp(3.55, -3.2, DECK, 3.6, -pi / 2)
    f("s", -3.4, Y + 0.02, 3.9, 1.4, 0.05, 0.62, GREEN, 0.0)
    words("s", -3.4, Y + 0.045, 3.97, "ESCLUSA 2", 0.16, WHITE)
    words("s", -3.4, Y + 0.045, 3.72, "ESLORA 10 m", 0.105, WHITE)
    inventory_plate("s", 3.4, Y, 3.9, "CE-0103", 0.10)
    anchor("npc", (3.35, -2.0, DECK), 90)
    anchor("sign", (-3.4, -Y - 0.2, 3.9))


def atan2_(y, x):
    from math import atan2
    return atan2(y, x)
