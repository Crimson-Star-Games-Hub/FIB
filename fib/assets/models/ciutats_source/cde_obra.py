"""Confederació de l'Ebre, obra: mur prefabricat, cantonada, porta de control i torre de guaita.

Els murs fan 4 m i 0,40 de gruix, amb mig pilar a cada cap: en repetir-los, els dos mitjos
fan un pilar sencer. Origen al mig de la base, al pla de fora; la paret va cap endins (+Y).
"""
from cde_parts import *  # noqa: F401,F403

T, WH = 0.40, 3.10


def wall_run(face, u0, u1, o, posts=(True, True), wires=True):
    """Tros de mur de `u0` a `u1`: sòcol, ànima, plafons a dues cares, mitjos pilars i cavallet."""
    um, w = (u0 + u1) / 2, u1 - u0
    f(face, um, o - T / 2, 0.16, w, T + 0.14, 0.32, COND, 0.0)
    f(face, um, o - T / 2, (0.32 + WH) / 2, w, T - 0.10, WH - 0.32, COND, 0.0)
    back = {"s": "n", "n": "s", "e": "w", "w": "e"}[face]
    a, b = u0 + (0.15 if posts[0] else 0.0), u1 - (0.15 if posts[1] else 0.0)
    for here, oo in ((face, o - 0.05), (back, -o + T - 0.05)):
        n = max(1, round((b - a) / 1.85))
        for i in range(n):
            for z0, z1 in ((0.32, 1.72), (1.72, WH)):
                panel(here, a + (b - a) * i / n, a + (b - a) * (i + 1) / n, z0, z1, oo, ties=0.30)
    for on, s, u in ((posts[0], 1, u0), (posts[1], -1, u1)):
        if on:
            f(face, u + s * 0.075, o - T / 2, WH / 2 + 0.02, 0.15, T + 0.09, WH + 0.04, CON, 0.0)
    coping(face, u0, u1, o - T, o, WH, 0.20)
    if wires:
        n = max(1, round(w))
        for i in range(n):
            u = u0 + w * (i + 0.5) / n
            add(bar3(place(face, u, o - T / 2, WH + 0.10), place(face, u, o - T / 2, WH + 0.34), 0.05, 0.05, GREEND, 0.0))
            add(bar3(place(face, u, o - T / 2, WH + 0.32), place(face, u, o + 0.16, WH + 0.68), 0.04, 0.05, GREEND, 0.0))
        for t in (0.15, 0.55, 0.95):
            p = o - T / 2 + (T / 2 + 0.16) * t
            f(face, um, p, WH + 0.33 + 0.36 * t, w, 0.012, 0.012, ZN, 0.0)


@asset("CDE_Mur", "Mur prefabricat de 4 m", "modul", "cde", budget=3500)
def mur():
    """Tram de 4 × 0,40 m i 3,3 d'alt (3,8 amb el filat); es repeteix cada 4 m. Una placa refeta i una planxa."""
    wall_run("s", -2, 2, 0.0)
    # Reparacions: morter nou en un cantó i planxa cargolada; tot recte i numerat
    f("s", 1.40, 0.016, 0.74, 0.78, 0.022, 0.80, PATCH, 0.004)
    plate("s", -0.42, 0.0, 2.42, 0.56, 0.44)
    inventory_plate("s", 0.95, 0.0, 2.42, "CE-0417", 0.10)
    bulkhead("s", -1.10, 0.0, 2.80)
    f("s", 0, 0.004, 1.72, 3.70, 0.03, 0.07, GREEN, 0.0)
    # Conducte i caixa per la cara de dins
    f("n", 0, T + 0.035, 2.78, 4.0, 0.05, 0.05, ZN, 0.0)
    f("n", -1.10, T + 0.06, 2.55, 0.26, 0.12, 0.34, GREEN, 0.01)
    f("n", -1.10, T + 0.035, 2.74, 0.04, 0.04, 0.10, ZN, 0.0)
    inventory_plate("n", 0.95, T, 1.95, "CE-0417", 0.08)
    solid((4, T, 3.3), (0, T / 2, 1.65))


@asset("CDE_MurCantonada", "Cantonada de mur", "modul", "cde", budget=6000)
def mur_cantonada():
    """Cantonada: l'origen és el vèrtex de fora; un braç de 2 m va cap a -X (mira a -Y) i l'altre cap a +Y (mira a +X)."""
    wall_run("s", -2, -0.52, 0.0, (True, False))
    wall_run("e", 0.52, 2, 0.0, (False, True))
    with group((-0.20, 0.20, 0)):
        pier([(0.0, 0.46, 0.46), (0.40, 0.46, 0.46)], COND, 0.10)
        pier([(0.38, 0.39, 0.39), (1.72, 0.39, 0.39), (3.10, 0.39, 0.39), (3.86, 0.39, 0.39)], CON, 0.09)
        pier([(3.84, 0.47, 0.47), (3.94, 0.47, 0.47), (4.10, 0.22, 0.22)], CON, 0.10)
        for face in "se":
            emblem_cde(face, 0, 0.385, 3.46, 0.24, WHITE, 0.03)
            f(face, 0, 0.386, 3.10, 0.60, 0.03, 0.07, GREEN, 0.0)
        for face in "nw":
            for z in (1.2, 2.5):
                tie(face, 0, 0.39, z)
        bulkhead("s", 0, 0.39, 2.72, 0.46)
        inventory_plate("s", 0, 0.39, 1.95, "CE-0420", 0.085)
    solid((1.55, T, 3.3), (-1.225, T / 2, 1.65))
    solid((T, 1.55, 3.3), (-T / 2, 1.225, 1.65))
    solid((0.80, 0.80, 4.0), (-0.20, 0.20, 2.0))


@asset("CDE_PortaControl", "Porta de control amb barrera i garita", "edifici", "cde", budget=15000)
def porta_control():
    """Ocupa dos trams de mur (8 m). Pas de vehicles de 4 m i 4,2 d'alt amb la barrera alçada i les fulles obertes; garita a la dreta."""
    H = 5.3
    # Pilars i biga
    for x0, x1 in ((-4.0, -3.3), (3.30, 4.0)):
        xm = (x0 + x1) / 2
        f("s", xm, -0.30, 0.20, 0.70, 1.14, 0.40, COND, 0.0)
        f("s", xm, -0.30, H / 2 - 0.45, 0.70, 0.94, H - 0.9, CON, 0.02)
        for z in (1.55, 2.95):
            f("s", xm, -0.30, z, 0.71, 0.95, 0.022, COND, 0.0)
        for face, o in (("s", 0.17), ("n", 0.77)):
            for z in (1.0, 2.2, 3.6):
                tie(face, xm, o, z)
    f("s", 0, -0.30, H - 0.45, 8.0, 1.06, 0.92, CON, 0.02)
    coping("s", -4, 4, -0.83, 0.23, H, 0.16, 0.05)
    for face, o in (("s", 0.23), ("n", 0.83)):
        for z in (H - 0.86, H - 0.06):
            f(face, 0, o + 0.012, z, 8.0, 0.05, 0.06, GREEN, 0.0)
        f(face, 0, o + 0.02, H - 0.46, 6.9, 0.05, 0.56, GREEN, 0.008)
        words(face, 0.35 if face == "s" else -0.35, o + 0.045, H - 0.60, "CONFEDERACIÓN DEL EBRO", 0.30, WHITE, 0.03, 1)
        emblem_cde(face, -2.95 if face == "s" else 2.95, o + 0.04, H - 0.46, 0.25, WHITE, 0.03)
    for x in (-2.4, -0.4):
        for y in (0.02, 0.58):
            box((0.9, 0.12, 0.05), (x, y, H - 0.93), GREEND, 0.0)
            box((0.8, 0.08, 0.03), (x, y, H - 0.96), LAMP, 0.0)
        anchor("light", (x, 0.30, H - 1.25))
    # Fulles obertes cap endins
    for x, s in ((-3.36, 1), (0.98, -1)):
        with group((x, 0.79, 0)):
            for y in (0.05, 2.0):
                box((0.08, 0.09, 3.9), (0, y, 2.03), GREEND, 0.0)
            for z in (0.12, 1.35, 2.65, 3.94):
                box((0.07, 1.96, 0.10), (0, 1.02, z), GREEND, 0.0)
            box((0.035, 1.90, 3.84), (0, 1.02, 2.03), GREEN, 0.0)
            for i in range(6):
                box((0.06, 0.06, 3.80), (0, 0.30 + 0.29 * i, 2.03), GREEN, 0.0)
            for z in (0.55, 3.3):
                box((0.14, 0.14, 0.20), (-s * 0.02, 0.0, z), GREEND, 0.01)
            box((0.10, 0.05, 0.32), (s * 0.04, 1.86, 1.15), ORANGE, 0.008)
            solid((0.10, 2.05, 4.0), (x, 0.79 + 1.02, 2.0))
    # Garita entre el pas i el pilar dret
    x0, x1, y0, y1, h = 0.95, 3.32, -1.55, 0.72, 2.90
    holes = {"s": [(2.13, 1.70, 1.70, 1.05)], "w": [(-0.55, 1.70, 1.45, 1.05)], "n": [(2.55, 1.05, 0.9, 2.1), (1.60, 1.85, 0.6, 0.7)], "e": [(-0.95, 1.70, 0.8, 1.05)]}
    shell(x0, x1, y0, y1, h, holes, t=0.16, mat=CON, collide=False)
    strip_window("s", 2.13, 1.70, 1.70, 1.05, -y0, 3, 1, 0.09, glass="MAT_CarGlass")
    strip_window("w", -0.55, 1.70, 1.45, 1.05, -x0, 2, 1, 0.09, glass="MAT_CarGlass")
    strip_window("e", -0.95, 1.70, 0.8, 1.05, x1, 1, 1, 0.09, glass="MAT_CarGlass")
    strip_window("n", 1.60, 1.85, 0.6, 0.7, y1, 1, 1, 0.09, glass="MAT_CarGlass")
    steel_door("n", 2.55, y1, 0.9, 2.1, number="01", depth=0.08)
    for face, a, b, o in (("s", x0, x1, -y0), ("w", y0, y1, -x0)):
        f(face, (a + b) / 2, o, 0.15, b - a + 0.05, 0.06, 0.30, COND, 0.0)
        f(face, (a + b) / 2, o, 1.02, b - a + 0.02, 0.03, 0.10, GREEN, 0.0)
        for u in (a + 0.28, b - 0.28):
            tie(face, u, o, 0.66)
    box((2.75, 2.55, 0.14), (2.10, -0.48, h + 0.07), CON, 0.015)
    box((2.82, 2.62, 0.06), (2.10, -0.48, h + 0.15), GREEND, 0.0)
    box((2.1, 2.0, 0.05), (2.13, -0.42, 0.03), COND, 0.0)
    f("s", 2.13, -y0 + 0.02, 2.56, 1.9, 0.04, 0.30, GREEN, 0.006)
    words("s", 2.13, -y0 + 0.04, 2.49, "IDENTIFICACIÓN", 0.135, WHITE)
    # Taulell, cadira, fitxer i telèfon
    box((2.0, 0.46, 0.05), (2.13, -1.14, 1.00), GREEN, 0.006)
    box((1.9, 0.03, 0.9), (2.13, -1.0, 0.52), GREEND, 0.0)
    box((0.34, 0.24, 0.10), (1.75, -1.14, 1.07), DARK, 0.02)
    box((0.42, 0.30, 0.03), (2.45, -1.14, 1.035), "MAT_FnPaper", 0.0)
    box((0.42, 0.42, 1.30), (3.05, 0.35 - 0.05, 0.70), GREEN, 0.01)
    turn([(0, 0), (0.20, 0), (0.03, 0.05), (0.03, 0.62), (0.19, 0.64), (0.19, 0.70), (0, 0.70)], GREEND, (2.1, -0.55, 0.05), segs=12)
    # Barrera alçada, amb contrapès
    bx, by = 0.62, -0.62
    box((0.46, 0.60, 0.10), (bx, by, 0.05), COND, 0.01)
    box((0.30, 0.42, 1.00), (bx, by, 0.58), GREEN, 0.02)
    box((0.31, 0.43, 0.10), (bx, by, 0.92), GREEND, 0.0)
    inventory_plate("w", by, -bx + 0.15, 0.62, "B-01", 0.07)
    cyl(0.07, 0.30, (bx, by - 0.30, 0.98), GREEND, (pi / 2, 0, 0), 10)
    a, d = Vector((bx, by - 0.36, 0.98)), Vector((-cos(radians(68)), 0, sin(radians(68))))
    n = 9
    for i in range(n):
        p, q = a + d * (0.10 + 0.42 * i), a + d * (0.10 + 0.42 * (i + 1))
        add(bar3(p, q, 0.075, 0.11 - 0.004 * i, ORANGE if i % 2 else WHITE, 0.0))
    add(bar3(a + d * 0.12, a - d * 0.55, 0.06, 0.10, GREEND, 0.0))
    add(bar3(a - d * 0.32, a - d * 0.62, 0.16, 0.26, COND, 0.015))
    # Forqueta, bol·lards i marques de terra
    box((0.12, 0.12, 0.95), (-3.12, by - 0.36, 0.475), GREEN, 0.01)
    for s in (-1, 1):
        box((0.03, 0.10, 0.16), (-3.12 + s * 0.06, by - 0.36, 1.0), GREEND, 0.0)
    for x, y in ((-3.05, -1.45), (0.60, -1.55), (0.62, 0.05)):
        turn([(0, 0), (0.13, 0), (0.13, 0.78), (0.10, 0.86), (0, 0.88)], CON, (x, y, 0), segs=12)
        turn([(0.10, 0), (0.137, 0), (0.137, 0.16), (0.10, 0.16)], ORANGE, (x, y, 0.55), segs=12)
        solid((0.26, 0.26, 0.88), (x, y, 0.44))
    box((7.96, 3.4, 0.05), (0, -0.05, -0.005), CON, 0.0)
    for k, y in enumerate((-1.35, 0.30)):
        box((3.5, 0.22, 0.012), (-1.25, y, 0.024), WHITE, 0.0)
    for i in range(2):
        box((0.10, 3.2, 0.012), (-2.75 + 3.0 * i, 0.0, 0.0225), COND, 0.0)
    # Megafonia, càmera i antena
    horn_speaker((3.65, -0.30, 3.75), 0.0, 0.8)
    box((0.10, 0.14, 0.10), (3.65, -0.20, 3.68), GREEND, 0.0)
    antenna(3.65, 0.35, H + 0.05, 1.9, 4)
    inventory_plate("s", -3.65, 0.17, 1.95, "P-01", 0.12)
    bulkhead("s", -3.65, 0.17, 2.75, 0.46, False)
    bulkhead("n", 2.55, y1, 2.45, 0.5)
    for xm in (-3.65, 3.65):
        solid((0.70, 0.94, H), (xm, 0.30, H / 2))
    solid((8.0, 1.06, 1.0), (0, 0.30, H - 0.45))
    solid((x1 - x0, y1 - y0, h + 0.18), ((x0 + x1) / 2, (y0 + y1) / 2, h / 2 + 0.09))
    solid((0.46, 0.60, 1.1), (bx, by, 0.55))
    anchor("npc", (-2.4, -1.9, 0.0))
    anchor("sign", (0.35, -0.30, H - 0.45))


@asset("CDE_TorreGuaita", "Torre de guaita de formigó", "infra", "cde", budget=12000)
def torre():
    """Fust encofrat per tongades, passera volada a 6,2 m amb barana i cabina vidrada; escala de gat al darrere. 4,6 × 4,6 × 11 m."""
    Z = 6.20
    pier([(0, 1.55, 1.55), (0.35, 1.55, 1.55)], COND, 0.30)
    pier([(0.33, 1.25, 1.25), (1.45, 1.21, 1.21), (2.60, 1.17, 1.17), (3.75, 1.13, 1.13), (4.90, 1.09, 1.09), (5.10, 1.09, 1.09)], CON, 0.26)
    add(loft([[(x * k, y * k, z) for x, y in ((-0.76, -1), (0.76, -1), (1, -0.76), (1, 0.76), (0.76, 1), (-0.76, 1), (-1, 0.76), (-1, -0.76))] for z, k in ((5.06, 1.09), (5.75, 1.75), (5.98, 2.0))], "Capitell", CON))
    box((4.6, 4.6, 0.24), (0, 0, Z - 0.12), CON, 0.03)
    box((4.66, 4.66, 0.07), (0, 0, Z - 0.045), GREEN, 0.0)
    for face in "sew":
        for z in (0.95, 2.05, 3.20):
            for u in (-0.72, 0.72):
                k = 1.25 - 0.0355 * (z - 0.33)
                tie(face, u, k, z, 0.04)
    # Número i emblema; porta de servei
    words("s", 0, 1.13, 3.95, "T-07", 0.62, GREEND, 0.05, 2)
    f("s", 0, 1.13, 2.78, 1.5, 0.10, 0.10, CON, 0.01)
    steel_door("s", 0, 1.27, 0.9, 2.1, 0.02, None, depth=0.06)
    box((1.3, 0.55, 0.12), (0, -1.70, 0.06), CON, 0.015)
    bulkhead("s", 0, 1.17, 2.62, 0.5)
    inventory_plate("s", 0.86, 1.20, 1.60, "CE-1107", 0.065)
    # Cabina: ampit de formigó, pilarets, vidre a tot el volt i volada
    c = 1.35
    for face in "snew":
        u = c if face in "sn" else c - 0.14
        if face == "n":
            f(face, -1.08, c - 0.07, Z + 1.60, 0.26, 0.12, 1.24, CON, 0.0)
            for a, b in ((-c, -0.95), (-0.05, c)):
                f(face, (a + b) / 2, c - 0.07, Z + 0.50, b - a, 0.14, 1.0, CON, 0.0)
        else:
            f(face, 0, c - 0.07, Z + 0.50, 2 * u, 0.14, 1.0, CON, 0.0)
            f(face, 0, c - 0.02, Z + 1.03, 2 * u + 0.10, 0.24, 0.07, GREEN, 0.0)
        a = -0.05 if face == "n" else -u + 0.10
        b = u - 0.10
        f(face, (a + b) / 2, c - 0.08, Z + 1.60, b - a, 0.02, 1.10, "MAT_CarGlass", 0.0)
        for i in range(1, 3):
            f(face, a + (b - a) * i / 3, c - 0.06, Z + 1.60, 0.05, 0.07, 1.10, GREEN, 0.0)
        f(face, 0, c - 0.07, Z + 2.22, 2 * u, 0.14, 0.16, GREEN, 0.0)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.16, 0.16, 2.3), (sx * (c - 0.07), sy * (c - 0.07), Z + 1.15), CON, 0.0)
    with group((0.95, c - 0.03, Z), (0, 0, radians(100))):    # porta de la cabina, oberta
        box((0.88, 0.05, 2.08), (0.44, 0, 1.05), GREEN, 0.006)
        box((0.50, 0.056, 0.50), (0.44, 0, 1.55), "MAT_CarGlass", 0.0)
        box((0.05, 0.14, 0.14), (0.80, 0, 1.05), ORANGE, 0.0)
    box((4.1, 4.1, 0.16), (0, 0, Z + 2.38), CON, 0.03)
    box((4.16, 4.16, 0.06), (0, 0, Z + 2.45), GREEND, 0.0)
    box((2.5, 2.5, 0.10), (0, 0, Z + 2.50), COND, 0.0)
    # Dins: taula de ràdio i tamboret
    box((1.9, 0.45, 0.05), (0, -0.95, Z + 0.92), GREEN, 0.0)
    for s in (-1, 1):
        box((0.05, 0.42, 0.92), (s * 0.90, -0.95, Z + 0.46), GREEND, 0.0)
    box((0.42, 0.28, 0.24), (-0.5, -0.95, Z + 1.06), GREEND, 0.015)
    gauge("n", -0.42, -0.815, Z + 1.08, 0.06)
    turn([(0, 0), (0.20, 0), (0.03, 0.05), (0.03, 0.66), (0.18, 0.68), (0.18, 0.74), (0, 0.74)], GREEND, (0.35, -0.35, Z), segs=10)
    box((1.1, 0.16, 0.05), (0, 0, Z + 2.28), LAMP, 0.0)
    e = 2.22
    guard([(0.30, e), (-e, e), (-e, -e), (e, -e), (e, e), (1.10, e)], Z, GREEN)
    # Sostre: reflectors, sirena, antena i pilot
    flood((-1.55, -1.75, Z + 2.47), 0.35, 0.45, 1.25)
    flood((1.55, -1.75, Z + 2.47), -0.35, 0.45, 1.25)
    horn_speaker((-1.2, 1.2, Z + 2.86), pi * 0.75, 0.9)
    cyl(0.03, 0.36, (-1.2, 1.2, Z + 2.62), GREEND, segs=8)
    antenna(1.1, 1.1, Z + 2.50, 2.2, 5)
    turn([(0, 0), (0.09, 0), (0.09, 0.08), (0.06, 0.20), (0, 0.22)], "MAT_KcSignalRed", (0, 0, Z + 2.55), segs=10)
    # Escala de gat amb gàbia fins a la passera
    ladder("n", 0.70, 2.23, 0.0, Z + 1.10, 0.44, GREEND, True)
    for i in range(6):
        box((0.76, 0.022, 0.022), (0.70, 2.39, 2.2 + 0.9 * i), GREEND, 0.0)
    for zz in (1.2, 2.8, 4.4):
        for s in (-1, 1):
            add(bar3((0.70 + s * 0.22, 2.39, zz), (0.70 + s * 0.22, 1.05, zz), 0.04, 0.04, GREEND, 0.0))
    solid((3.1, 3.1, 0.35), (0, 0, 0.17))
    solid((2.4, 2.4, 5.0), (0, 0, 2.8))
    solid((3.4, 3.4, 0.7), (0, 0, 5.6))
    solid((4.6, 4.6, 0.24), (0, 0, Z - 0.12))
    for face in "sew":
        solid((2.7, 0.14, 2.3) if face == "s" else (0.14, 2.7, 2.3), place(face, 0, c - 0.07, Z + 1.15))
        solid((4.5, 0.10, 1.05) if face == "s" else (0.10, 4.5, 1.05), place(face, 0, e, Z + 0.52))
    solid((0.40, 0.14, 2.3), (-1.15, c - 0.07, Z + 1.15))
    solid((1.40, 0.14, 2.3), (0.65, c - 0.07, Z + 1.15))
    solid((2.5, 0.10, 1.05), (-0.97, e, Z + 0.52))
    solid((1.1, 0.10, 1.05), (1.67, e, Z + 0.52))
    solid((4.1, 4.1, 0.2), (0, 0, Z + 2.40))
    anchor("climb", (0.70, 2.55, 0), 180, 0.5, Z)
    anchor("npc", (0, -1.8, Z))
    anchor("light", (0, -2.3, Z + 2.5))
