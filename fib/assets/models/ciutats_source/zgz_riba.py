"""Zaragoza, riba: mur amb escala, sortida de canal i pont de canonades.

Mateixes cotes que `zgz_riu.py`: passeig a z = 5,00, aigua alta a 4,00 i baixa a 1,00.
El pont de canonades continua els trams de `CDE_Aqueducte` posats a z = 5,00.
"""
from zgz_parts2 import *  # noqa: F401,F403


def bank(u0, u1, holes=(), t=1.5, mat=CON):
    """Mur de riba (cara 's'): plafons amb junta, sòcol moll, cavallet de pedra; el passeig és a z = 5,00."""
    plain_wall("s", u0, u1, 0, 4.72, -t, 0.0, mat, holes)
    f("s", (u0 + u1) / 2, -t / 2 + 0.06, 4.86, u1 - u0, t + 0.24, 0.28, ALAB, 0.0)


@asset("ZGZ_MurRiba", "Mur de riba amb escala", "infra", "zaragoza", budget=9000)
def mur_riba():
    """Tram de 8 m, passeig a z = 5,00 i embarcador a z = 1,20 al davant; s'enrajola en X amb la cara a y = 0."""
    X = 4.0
    bank(-X, X)
    solid((2 * X, 1.5, DECK), (0, 0.75, DECK / 2))
    ashlar(flat_fn("s", 0.0), -X, X, 0.0, 4.68, STONES, 1.25, 0.585, 31, out=(0.03, 0.07))
    f("s", 0, 0.12, 0.60, 2 * X, 0.10, 1.20, COND, 0.0)
    # Embarcador i escala adossada
    D = 1.55
    box((2.2, D, 1.20), (-2.9, -D / 2, 0.60), CON, 0.0)
    solid((2.2, D, 1.20), (-2.9, -D / 2, 0.60))
    stair_run("x", -1.8, 3.98 - 0.0, -D, -0.02, 1.20, DECK - 0.0, CON, ALAB)
    box((2.24, 0.22, 0.10), (-2.9, -D + 0.08, 1.22), ALAB, 0.0)
    for x in (-3.7, -2.1):
        bollard(x, -D + 0.30, 1.20, 0.8)
    for z in (0.45, 0.85):                                         # defenses de fusta
        box((2.1, 0.12, 0.16), (-2.9, -D - 0.05, z), TIMBER, 0.0)
    ashlar(flat_fn("s", D), -1.8, X, 0.0, DECK - 0.1, STONES, 1.1, 0.55, 33, top=lambda u: 1.15 + (u + 1.8) * 0.66 - 0.35, out=(0.0, 0.04))
    # Baranes
    guard([(-3.98, 0.10), (2.3, 0.10)], DECK, GREEN, step=1.57)
    solid((6.3, 0.08, 1.1), (-0.85, 0.10, DECK + 0.55))
    n = 5
    for z in (0.55, 1.02):
        add(bar3((-1.7, -D + 0.08, 1.20 + z), (3.94, -D + 0.08, DECK + z), 0.05, 0.05, GREEN, 0.0))
    for i in range(n):
        t = (i + 0.02) / (n - 1) * 0.98
        x = -1.7 + 5.64 * t
        z = 1.2 + 3.8 * t
        box((0.05, 0.05, 1.15), (x, -D + 0.08, z + 0.46), GREEN, 0.0)
    # Desguàs, anelles, regla de nivell, llum i número
    cyl(0.16, 0.24, place("s", -3.2, 0.12, 3.05), GREEND, AXIS["y"], 12)
    cyl(0.12, 0.27, place("s", -3.2, 0.13, 3.05), DARK, AXIS["y"], 10)
    level_rule("s", -3.72, 0.075, 1.25, 4.5)
    f("s", -2.35, 0.03, 3.55, 1.45, 0.12, 0.62, COND, 0.0)
    words("s", -2.35, 0.095, 3.35, "K-14", 0.42, WHITE, 0.03)
    bulkhead("s", -2.3, 0.045, 2.75, 0.55)
    quay_lamp(-1.2, 0.85, DECK, 3.6, 0.0)
    anchor("npc", (-2.9, -0.8, 1.2), 0)


@asset("ZGZ_SortidaCanal", "Sortida de canal amb reixa", "infra", "zaragoza", budget=10000)
def sortida_canal():
    """Boca de canal de 3,4 m dins d'un tram de riba de 8 m (mateixa cara i cota que `ZGZ_MurRiba`), amb reixa inclinada, rasclet i aletes."""
    X, w, zs = 4.0, 3.4, 1.9
    bank(-X, X, [rect_hole(0, 0.0, w, 3.7)], 3.0)
    curve = [(a, zs + b) for a, b in low_arc(w - 0.02, w / 2 - 0.02, 0.0, 16)]
    spandrel("s", curve, 3.72, -2.998, -0.002, CON)
    n = 15
    dense, outer = low_arc(w, w / 2 - 0.01, 0, n), low_arc(w + 1.1, w / 2 + 0.54, 0, n)
    for i in range(n):
        q = [dense[i], dense[i + 1], outer[i + 1], outer[i]]
        add(flat("s", [(p[0] * 0.997, zs + p[1]) for p in q], -0.05, 0.13 if i != n // 2 else 0.22, ALAB if i % 2 == 0 else "MAT_KcLimestone", "Dovella"))
    ashlar(flat_fn("s", 0.0), -X, X, 0.0, 4.68, STONES, 1.25, 0.585, 41, out=(0.02, 0.06), skip=lambda u, z: abs(u) < 3.0 and z < zs + 2.25 * max(0, 1 - (u / 2.9) ** 2) ** 0.5 + 0.35 and abs(u) < 2.9)
    for s in (-1, 1):
        f("s", s * 2.02, 0.02, 0.95, 0.60, 0.20, 1.92, ALAB, 0.0)
        solid((X - w / 2, 3.0, DECK), (s * (X + w / 2) / 2, 1.5, DECK / 2))
        # Aletes que baixen cap al riu
        add(loft([[(s * 2.35 + s * dx + s * q * 0.35, -y, z) for y, z in ((-0.05, 0.0), (-0.05, 3.4), (0.5, 3.4), (3.2, 1.35), (3.2, 0.0))] for dx, q in ((0.0, 0), (0.48, 0))], "Aleta", CON))
        add(bar3((s * 2.59, -0.5, 3.47), (s * 2.59, -3.25, 1.40), 0.64, 0.14, ALAB, 0.0))
        solid((0.5, 1.6, 2.9), (s * 2.59, -0.8, 1.45))
        solid((0.5, 1.6, 1.8), (s * 2.59, -2.4, 0.9))
    solid((w, 3.0, 1.4), (0, 1.5, DECK - 0.7))
    solid((w, 0.4, 3.4), (0, 0.3, 1.7))
    f("s", 0, -2.9, 1.8, w, 0.10, 3.6, DARK, 0.0)
    # Reixa inclinada amb travessers i marc
    for i in range(15):
        u = -1.54 + 0.22 * i
        top = zs + (max(0.0, (w / 2 - 0.05) ** 2 - u * u)) ** 0.5
        add(bar3((u, -0.42, 0.25), (u, -0.42 + 0.22 * top, top - 0.02), 0.035, 0.075, GREEND, 0.0))
    for z in (0.95, 1.9, 2.75):
        h = (w / 2 - 0.05) if z <= zs else ((w / 2 - 0.05) ** 2 - (z - zs) ** 2) ** 0.5
        box((2 * h, 0.06, 0.09), (0, -0.42 + 0.22 * z - 0.05, z), GREEN, 0.0)
    # Llera, aigua que surt i escuma
    box((4.7, 3.3, 0.24), (0, -1.65, 0.12), COND, 0.0)
    solid((4.7, 3.3, 0.24), (0, -1.65, 0.12))
    nappe("s", 0, w - 0.06, [(-2.8, 1.35, 1.1), (0.0, 1.32, 1.08), (1.2, 1.24, 1.0), (2.3, 1.08, 0.86), (3.3, 0.98, 0.76)])
    foam([(-1.1 + 0.55 * i, -2.6 - 0.2 * (i % 2), 1.035) for i in (0, 1, 3, 4)] + [(-1.2 + 0.6 * i, -0.62, 1.30) for i in range(5)], 8, (0.10, 0.17), n=3)
    # Rasclet mecànic al passeig: pòrtic, cadena, pinta i contenidor de brossa
    for s in (-1, 1):
        box((0.16, 0.16, 2.3), (s * 1.75, 0.22, DECK + 1.15), GREEN, 0.0)
        cable((s * 1.35, 0.08, DECK + 2.2), (s * 1.35, -0.30, 3.70), 0.0, 0.02, STEEL, 2)
        gear((s * 1.35, 0.20, DECK + 2.22), "x", 0.20, 0.08, 10, STEEL)
    box((3.8, 0.24, 0.26), (0, 0.22, DECK + 2.30), GREEN, 0.0)
    cyl(0.05, 3.3, (0, 0.20, DECK + 2.02), STEEL, AXIS["x"], 8)
    box((0.62, 0.50, 0.46), (0, 0.24, DECK + 2.62), GREEN, 0.02)
    box((3.0, 0.16, 0.22), (0, -0.32, 3.68), ORANGE, 0.0)
    many("s", [(-1.4 + 0.2 * i, 0.32 + 0.0, 3.50, 0.05, 0.10, 0.22) for i in range(15)], GREEND)
    solid((3.8, 0.35, 2.3), (0, 0.22, DECK + 1.2))
    add(loft([[(x * k, 1.55 + y * k, DECK + z) for x, y in ((-1.15, -0.55), (1.15, -0.55), (1.15, 0.55), (-1.15, 0.55))] for z, k in ((0.0, 0.88), (0.95, 1.0))], "Contenidor", GREEN))
    box((2.42, 1.22, 0.08), (0, 1.55, DECK + 0.95), GREEND, 0.0)
    rng = Random(3)
    for i in range(12):
        x, y = rng.uniform(-0.9, 0.9), 1.55 + rng.uniform(-0.35, 0.35)
        add(bar3((x, y, DECK + 0.98), (x + rng.uniform(-0.5, 0.5), y + rng.uniform(-0.3, 0.3), DECK + 1.12 + 0.12 * rng.random()), 0.05, 0.05, "MAT_KcDryLeaf" if i % 2 else TIMBER, 0.0))
    solid((2.3, 1.1, 1.0), (0, 1.55, DECK + 0.5))
    for s in (-1, 1):
        guard([(s * 1.9, 0.10), (s * 3.98, 0.10)], DECK, GREEN, step=1.04)
        solid((2.1, 0.08, 1.1), (s * 2.94, 0.10, DECK + 0.55))
    f("s", -3.35, 0.03, 3.74, 1.05, 0.12, 0.58, COND, 0.0)
    words("s", -3.35, 0.095, 3.55, "C-7", 0.40, WHITE, 0.03)
    level_rule("s", 3.55, 0.065, 0.6, 4.4)
    bulkhead("s", 0, 0.0, 4.45, 0.6)
    inventory_plate("s", -3.35, 0.045, 3.15, "CE-0107", 0.075)


@asset("ZGZ_PontCanonades", "Pont de canonades", "infra", "zaragoza", budget=16000)
def pont_canonades():
    """Arc d'acer de 16 m que porta la canonada de la CdE (eix y = 0,40, z = 6,25) i dues més; passera transitable a z = 5,53. Substitueix dos trams d'aqüeducte."""
    Z, PY, PZ, R = DECK, 0.40, 6.25, 0.55
    S = 8.0
    # Dues bigues baixes, travessers i arrencada sobre daus de formigó
    for y in (-1.55, 1.55):
        beam((-S, y, Z + 0.25), (S, y, Z + 0.25), 0.50, 0.26, GREEN, 0.04)
    xs = [-7.0 + 2.0 * i for i in range(8)]
    for x in xs:
        beam((x, -1.55, Z + 0.33), (x, 1.55, Z + 0.33), 0.26, 0.18, GREEND, 0.03)
        # Sella de cada canonada
        add(loft([[(x + d, PY + a, Z + b) for a, b in ((-0.62, 0.46), (0.62, 0.46), (0.56, 0.86), (0.30, 0.74), (0.0, 0.69), (-0.30, 0.74), (-0.56, 0.86))] for d in (-0.13, 0.13)], "Sella", CON))
        turn([(R + 0.002, -0.05), (R + 0.035, -0.05), (R + 0.035, 0.05), (R + 0.002, 0.05)], GREEND, (x, PY, PZ), AXIS["x"], 24, 30)

    def arch_z(x):
        return Z + 0.45 + 3.55 * (1 - (x / 7.6) ** 2)
    # Arcs, tirants i creus de vent
    kn = [-7.6 + 15.2 * i / 12 for i in range(13)]
    for y in (-1.55, 1.55):
        rows = []
        for i, x in enumerate(kn):
            a, b = kn[max(0, i - 1)], kn[min(12, i + 1)]
            d = Vector((b - a, 0, arch_z(b) - arch_z(a))).normalized()
            up = Vector((-d.z, 0, d.x))
            c = Vector((x, y, arch_z(x)))
            rows.append([c + up * v + Vector((0, u, 0)) for u, v in ((-0.15, -0.17), (0.15, -0.17), (0.15, 0.17), (-0.15, 0.17))])
        L._shade(add(loft(rows, "Arc", GREEN)), 25.0)
        for x in xs[0:]:
            if abs(x) < 7.4:
                add(bar3((x, y, Z + 0.45), (x, y, arch_z(x) - 0.1), 0.07, 0.07, GREEND, 0.0))
                box((0.24, 0.32, 0.05), (x, y, Z + 0.52), GREEND, 0)
    for i in range(3, 10):
        x = kn[i]
        add(bar3((x, -1.5, arch_z(x) + 0.05), (x, 1.5, arch_z(x) + 0.05), 0.12, 0.12, GREEND, 0.0))
        if i < 9:
            x2, k = kn[i + 1], 1 if i % 2 else -1
            add(bar3((x, -1.45 * k, arch_z(x)), (x2, 1.45 * k, arch_z(x2)), 0.06, 0.06, GREEND, 0.0))
    # Canonada principal i dues de secundàries
    cyl(R, 2 * S, (0, PY, PZ), GREEN, AXIS["x"], 26)
    for s in (-1, 1):
        flange((s * (S - 0.04), PY, PZ), "x", R, 0.08, GREEND, 14, 0.10, -s)
    for x in (-2.0, 2.0):
        for d in (-0.05, 0.05):
            flange((x + d, PY, PZ), "x", R, 0.06, GREEND, 14, 0.10, 1 if d > 0 else -1)
    for x in (-6.0, 6.0):
        cyl(R + 0.006, 0.16, (x, PY, PZ), WATER, AXIS["x"], 26)
    n = len(P)
    for x in (-4.0, 4.0):                # a cada banda de la vàlvula: sempre se'n veu un entre tirants
        words("s", x, 0.010, 0, "RIBERA N", 0.23, WHITE, 0.03)

    def onto(px, py, pz):
        a, d = pz / R, R - py
        return (px, PY - d * cos(a), PZ + d * sin(a))
    warp(P[n:], onto, 0, 0.08)
    cyl(0.10, 2 * S, (0, 1.04, Z + 0.60), WATER, AXIS["x"], 12)
    cyl(0.16, 2 * S, (0, 1.30, Z + 1.05), GREEND, AXIS["x"], 12)
    for x in xs:
        box((0.06, 0.30, 0.05), (x, 1.10, Z + 0.485), GREEND, 0)
        box((0.07, 0.08, 0.62), (x, 1.49, Z + 0.72), GREEND, 0)
        box((0.07, 0.36, 0.06), (x, 1.34, Z + 0.87), GREEND, 0)
    valve((0.0, PY, PZ), R * 0.92, "x", GREEN, 1.75)
    # Passera: mateixa línia que la de l'aqüeducte
    grating(-S, S, -1.36, -0.42, Z + 0.535, GREEN, 0.27)
    for z, d in ((1.02, 0.045), (0.55, 0.030)):
        box((2 * S, d, d), (0, -1.36, Z + 0.52 + z), GREEN, 0)
    for x in xs:
        box((0.045, 0.045, 1.02), (x, -1.36, Z + 1.04), GREEN, 0)
    solid((2 * S, 0.94, 0.16), (0, -0.89, Z + 0.455))
    solid((2 * S, 0.06, 1.1), (0, -1.38, Z + 1.05))
    solid((2 * S, 1.1, 1.3), (0, PY, PZ - 0.1))
    solid((2 * S, 0.35, 4.0), (0, 1.5, Z + 2.0))
    # Estreps: mitja pila a cada cap
    for s in (-1, 1):
        x = s * (S - 0.62)
        with group((x, 0, 0)):
            pier([(0, 0.62, 2.25), (0.75, 0.62, 2.25), (0.85, 0.55, 2.05), (2.35, 0.55, 2.0), (3.7, 0.55, 2.0), (4.3, 0.60, 2.15), (4.90, 0.60, 2.15)], CON, 0.16)
            for y in (-1.55, 1.55):
                box((0.8, 0.46, 0.11), (0, y, 4.94), GREEND, 0)
        solid((1.2, 4.2, 4.95), (x, 0, 2.48))
        words("s", x, 2.02, 2.72, "P" + ("1" if s < 0 else "2"), 0.50, GREEND, 0.05)
        bulkhead("s", x, 2.0, 3.85, 0.5)
    inventory_plate("s", 3.0, 1.375, Z + 1.32, "CE-0110", 0.10)
    anchor("light", (0, -1.0, Z + 3.0))
    box((0.7, 0.16, 0.10), (0, -1.0, Z + 3.86), GREEND, 0)
    box((0.62, 0.10, 0.04), (0, -1.0, Z + 3.80), LAMP, 0)
    box((0.10, 0.10, 0.40), (0, -1.0, Z + 3.98), GREEND, 0)
