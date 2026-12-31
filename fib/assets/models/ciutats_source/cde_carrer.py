"""Confederació de l'Ebre, carrer: fanal, banc, quiosc de racions, megàfon, tanca de cua i carro de repartiment."""
from cde_parts import *  # noqa: F401,F403
from veh_parts import wheel


def pole(h, r0, r1, z0=0.0, mat=GREEN, segs=8):
    """Pal vuitavat cònic amb registre i placa de base cargolada."""
    box((r0 * 5.2, r0 * 5.2, 0.025), (0, 0, z0 + 0.012), GREEND, 0.0)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(0.016, 0.05, (sx * r0 * 2.0, sy * r0 * 2.0, z0 + 0.045), STEEL, segs=6)
            add(prism_xz([(sx * r0 * 0.7, z0 + 0.02), (sx * r0 * 2.1, z0 + 0.02), (sx * r0 * 0.7, z0 + 0.26)], 0.012, 0.0, mat_name=GREEND)) if sy > 0 else None
    turn([(0, z0), (r0 * 1.12, z0), (r0 * 1.12, z0 + 0.9), (r0, z0 + 0.94), (r1, h), (0, h)], mat, (0, 0, 0), (0, 0, pi / 8), segs, 20)


@asset("CDE_Fanal", "Fanal estàndard", "carrer", "cde", True, 3000)
def fanal():
    """Pal d'acer de 5,4 m amb braç recte i lluminària plana de llum blanca cap a -Y."""
    pier([(0, 0.30, 0.30), (0.22, 0.30, 0.30)], COND, 0.07)
    H = 5.4
    pole(H, 0.085, 0.055, 0.21)
    f("s", 0, 0.092, 0.75, 0.10, 0.02, 0.34, GREEND, 0.0)
    f("s", 0.03, 0.105, 0.75, 0.016, 0.02, 0.05, ORANGE, 0.0)
    inventory_plate("s", 0, 0.070, 1.95, "F-0236", 0.050)
    for z in (1.70, 2.20):
        cyl(0.086, 0.05, (0, 0, z), WHITE, segs=8)
    box((0.09, 1.75, 0.09), (0, -0.62, H - 0.10), GREEN, 0.006)
    add(bar3((0, -0.04, H - 0.85), (0, -0.78, H - 0.13), 0.05, 0.05, GREEN, 0.0))
    box((0.17, 0.17, 0.26), (0, 0, H - 0.10), GREEND, 0.008)
    # Lluminària: safata d'alumini amb aletes i difusor
    add(loft([[(x * k, -1.36 + y * k, z) for x, y in ((-0.19, -0.48), (0.19, -0.48), (0.19, 0.48), (-0.19, 0.48))] for z, k in ((H - 0.15, 1.0), (H - 0.08, 1.0), (H - 0.02, 0.72))], "Lluminaria", GREEN))
    box((0.30, 0.84, 0.03), (0, -1.36, H - 0.158), LAMP, 0.0)
    for i in range(6):
        box((0.24, 0.02, 0.06), (0, -1.66 + 0.12 * i, H - 0.015), GREEND, 0.0)
    for y in (-1.62, -1.10):
        box((0.32, 0.02, 0.016), (0, y, H - 0.176), GREEND, 0.0)
    # Contrapès elèctric i cable que entra pel darrere
    box((0.20, 0.16, 0.32), (0, 0.13, 3.05), GREEN, 0.01)
    pipe([(0, 0.13, 3.20), (0, 0.13, 4.6), (0, 0.10, H - 0.12)], 0.014, DARK, 0.05, 6, 2)
    for z in (3.7, 4.4):
        box((0.05, 0.12, 0.03), (0, 0.09, z), GREEND, 0.0)
    solid((0.60, 0.60, 0.22), (0, 0, 0.11))
    solid((0.22, 0.22, H - 0.2), (0, 0, H / 2 + 0.1))
    anchor("light", (0, -1.36, H - 0.35))


@asset("CDE_Banc", "Banc de formigó", "carrer", "cde", True, 2500)
def banc():
    """Banc de 2,4 m: seient i respatller de llosa sobre dos cavallets, amb un reposabraços d'acer cada plaça i un tros refet."""
    # Seient amb el cantell del davant arrodonit i respatller lleugerament inclinat
    seat = [(-0.30, 0.36), (0.24, 0.36), (0.24, 0.45), (-0.22, 0.475), (-0.29, 0.465), (-0.32, 0.43)]
    back = [(0.17, 0.52), (0.245, 0.51), (0.335, 0.93), (0.325, 0.965), (0.295, 0.97), (0.265, 0.945)]
    for x0, x1, mat in ((-1.20, 0.60, CON), (0.604, 1.20, PATCH)):
        L._shade(add(loft([[(x, y, z) for y, z in seat] for x in (x0, x1)], "Seient", mat)), 30.0)
    L._shade(add(loft([[(x, y, z) for y, z in back] for x in (-1.20, 1.20)], "Respatller", CON)), 30.0)
    for x in (-0.80, 0.80):
        add(loft([[(x + d, y, z) for y, z in ((-0.25, 0.0), (0.30, 0.0), (0.30, 0.10), (0.17, 0.20), (0.20, 0.365), (-0.22, 0.365), (-0.12, 0.20), (-0.25, 0.10))] for d in (-0.09, 0.09)], "Cavallet", COND))
        add(loft([[(x + d, y, z) for y, z in ((0.16, 0.36), (0.30, 0.36), (0.375, 0.80), (0.325, 0.80), (0.235, 0.44))] for d in (-0.05, 0.05)], "Muntant", GREEN))
    # Grapes de la reparació i reposabraços
    for y in (-0.18, 0.06):
        box((0.22, 0.045, 0.012), (0.602, y, 0.468 - 0.06 * (y + 0.18)), GREEND, 0.0)
    for x in (-1.12, 0.0, 1.12):
        pipe([(x, -0.20, 0.45), (x, -0.20, 0.66), (x, 0.24, 0.68), (x, 0.27, 0.68)], 0.018, GREEN, 0.06, 8, 3)
    for x in (-0.95, -0.55, -0.15, 0.25, 0.95):
        tie("s", x, 0.318, 0.415, 0.016)
    inventory_plate("n", -0.45, 0.292, 0.72, "CE-1580", 0.05)
    solid((2.4, 0.56, 0.47), (0, -0.03, 0.235))
    solid((2.4, 0.18, 0.50), (0, 0.27, 0.72))


def tin(x, y, z, r=0.045, h=0.11, mat=WHITE):
    turn([(0, 0), (r, 0), (r, h), (r * 0.9, h), (0, h - 0.004)], ZN, (x, y, z), segs=8)
    turn([(r * 0.98, h * 0.18), (r * 1.04, h * 0.20), (r * 1.04, h * 0.80), (r * 0.98, h * 0.82)], mat, (x, y, z), segs=8)


@asset("CDE_QuioscRacions", "Quiosc de racions", "carrer", "cde", budget=10000)
def quiosc():
    """Caseta de 3,2 × 2,2 m amb finestró de servei, bàscula, prestatges de conserves i passamà per a la cua; porta al darrere."""
    X, Y, H = 1.6, 1.1, 2.75
    shell(-X, X, -Y, Y, H, {"s": [(0, 1.62, 2.35, 1.18)], "n": [(0.75, 1.10, 0.9, 2.1), (-0.7, 1.95, 0.9, 0.5)], "e": [(0.1, 1.95, 0.9, 0.5)]}, t=0.12, mat=CON, collide=False)
    box((2 * X - 0.2, 2 * Y - 0.2, 0.06), (0, 0, 0.03), COND, 0.0)
    for face, a, b, o in (("s", -X, X, Y), ("n", -X, X, Y), ("e", -Y, Y, X), ("w", -Y, Y, X)):
        if face != "n":
            f(face, 0, o, 0.14, b - a + 0.05, 0.05, 0.28, COND, 0.0)
        f(face, 0, o, H - 0.33, b - a + 0.03, 0.04, 0.10, GREEN, 0.0)
        for u in (a + 0.14, b - 0.14):
            tie(face, u, o, 0.62, 0.026)
            tie(face, u, o, 2.15, 0.026)
    # Coberta volada amb llum i rètol
    box((2 * X + 0.55, 2 * Y + 0.95, 0.13), (0, -0.20, H + 0.065), CON, 0.015)
    box((2 * X + 0.61, 2 * Y + 1.01, 0.05), (0, -0.20, H + 0.14), GREEND, 0.0)
    f("s", 0, Y + 0.42, H + 0.40, 2.9, 0.07, 0.48, GREEN, 0.006)
    words("s", 0.24, Y + 0.455, H + 0.285, "RACIONES", 0.25, WHITE, 0.02)
    emblem_cde("s", -1.12, Y + 0.452, H + 0.40, 0.17, WHITE, 0.02)
    for x in (-1.1, 1.1):
        add(bar3((x, -Y - 0.40, H + 0.30), (x, -0.55, H + 0.15), 0.04, 0.04, GREEND, 0.0))
    box((2.3, 0.14, 0.05), (0, -Y - 0.26, H - 0.02), GREEND, 0.0)
    box((2.2, 0.09, 0.03), (0, -Y - 0.26, H - 0.05), LAMP, 0.0)
    anchor("light", (0, -Y - 0.45, H - 0.25))
    # Finestró: taulell, persiana recollida i reixa correguda
    box((2.55, 0.52, 0.06), (0, -Y - 0.08, 1.02), GREEN, 0.008)
    for x in (-1.0, 0.0, 1.0):
        add(prism_yz_(x, [(-Y + 0.01, 0.70), (-Y - 0.28, 0.99), (-Y + 0.01, 0.99)], 0.04, GREEND))
    f("s", 0, Y + 0.06, 2.28, 2.45, 0.20, 0.20, GREEN, 0.012)
    add(blind("s", 0, Y - 0.05, 2.21, 2.33, 0.22, GREEN, 0.055))
    for s in (-1, 1):
        f("s", s * 1.17, Y - 0.03, 1.62, 0.05, 0.10, 1.18, GREEND, 0.0)
    # Bàscula, talonari, bitllera de torn i timbre
    box((0.34, 0.28, 0.09), (-0.62, -Y - 0.06, 1.095), GREEND, 0.01)
    box((0.30, 0.24, 0.02), (-0.62, -Y - 0.06, 1.165), STEEL, 0.004)
    box((0.05, 0.05, 0.06), (-0.62, -Y - 0.06, 1.145), STEEL, 0.0)
    gauge("s", -0.62, Y + 0.21, 1.095, 0.040, 1.0)
    cushion((0.24, 0.12, 0.10), (-0.62, -Y - 0.06, 1.22), "MAT_FnCard", 0.4, r=0.045, wrinkle=0.006, n=5)
    box((0.22, 0.16, 0.03), (0.15, -Y - 0.10, 1.065), "MAT_FnPaper", 0.0)
    for i, m in enumerate((WHITE, GREEN, WHITE)):
        tin(0.52 + 0.11 * i, -Y - 0.02, 1.05, mat=m)
    tin(0.57, -Y - 0.02, 1.16, mat=GREEN)
    # Prestatges del fons plens i ordenats
    for z in (0.62, 1.05, 1.48, 1.91):
        box((1.55, 0.34, 0.03), (-0.62, 0.78, z), GREEND, 0.0)
    for x in (-1.38, 0.14):
        box((0.04, 0.34, 2.0), (x, 0.78, 1.06), GREEND, 0.0)
    for k, z in enumerate((1.065, 1.495)):
        for i in range(9):
            tin(-1.25 + 0.155 * i, 0.70, z, 0.058, 0.17, (WHITE, GREEN)[(i // 3 + k) % 2])
    for i in range(3):
        cushion((0.44, 0.28, 0.26), (-1.12 + 0.50 * i, 0.77, 0.765), "MAT_SackCloth", 0.3, r=0.09, wrinkle=0.02, n=6, seed=i)
        box((0.40, 0.26, 0.20), (-1.12 + 0.50 * i, 0.77, 2.03), "MAT_FnCard", 0.0)
    box((1.0, 0.07, 0.03), (0, 0.1, H - 0.03), LAMP, 0.0)
    steel_door("n", 0.75, Y, 0.9, 2.1, 0.05, "R-3", depth=0.06)
    strip_window("n", -0.7, 1.95, 0.9, 0.5, Y, 2, 1, 0.06, sill=None)
    strip_window("e", 0.1, 1.95, 0.9, 0.5, X, 2, 1, 0.06, sill=None)
    # Tauler de racions a la dreta del finestró i placa
    f("w", 0.0, X + 0.015, 1.55, 1.25, 0.03, 1.10, WHITE, 0.004)
    f("w", 0.0, X + 0.022, 1.98, 1.25, 0.03, 0.24, WATER, 0.0)
    words("w", 0.0, X + 0.036, 1.925, "RACIÓN DIARIA", 0.095, WHITE)
    for j, (a, b) in enumerate((("CIUDADANO", "4"), ("CONFEDERADO", "3"), ("TRIBUTARIO", "2"))):
        z = 1.66 - 0.24 * j
        words("w", 0.14, X + 0.029, z, a, 0.072, GREEND, 0.008)
        words("w", -0.46, X + 0.029, z - 0.02, b, 0.13, GREEND, 0.008)
        f("w", 0, X + 0.031, z - 0.07, 1.12, 0.006, 0.012, GREEND, 0.0)
    inventory_plate("w", 0.0, X, 0.72, "CE-0730", 0.08)
    # Passamà de cua i caixes al costat
    guard([(-1.30, -2.05), (1.30, -2.05)], 0.0, GREEN, 0.95, 1.3, 0.022, False)
    for x in (-1.30, 0.0, 1.30):
        box((0.20, 0.14, 0.02), (x, -2.05, 0.01), GREEND, 0.0)
    for x, y, z, r in ((2.02, -0.55, 0.0, 0.05), (2.04, 0.12, 0.0, -0.04), (2.02, -0.25, 0.37, 0.02)):
        with group((x, y, z), (0, 0, r)):
            box((0.60, 0.56, 0.35), (0, 0, 0.18), "MAT_KcPlanksGrey", 0.0)
            for q in (0.05, 0.31):
                box((0.63, 0.59, 0.045), (0, 0, q), GREEN, 0.0)
        solid((0.62, 0.58, 0.36), (x, y, z + 0.18))
    solid((3.2, 0.12, 1.05), (0, -Y + 0.06, 0.525))
    solid((3.2, 0.12, 0.55), (0, -Y + 0.06, H - 0.27))
    for s in (-1, 1):
        solid((0.43, 0.12, 1.2), (s * 1.385, -Y + 0.06, 1.62))
        solid((0.12, 2.2, H), (s * (X - 0.06), 0, H / 2))
    solid((3.2, 0.12, H), (0, Y - 0.06, H / 2))
    solid((2.55, 0.50, 0.40), (0, -Y - 0.09, 0.86))
    solid((3.7, 3.1, 0.16), (0, -0.20, H + 0.08))
    solid((2.7, 0.08, 0.98), (0, -2.05, 0.49))
    anchor("npc", (0.2, -0.30, 0.06))
    anchor("sign", (0, -Y - 0.5, H + 0.40))


def prism_yz_(x, pts, t, mat):
    """Cartel·la plana: polígon (y, z) amb gruix `t` en X."""
    return loft([[(x + d, y, z) for y, z in pts] for d in (-t / 2, t / 2)], "Cartella", mat)


@asset("CDE_Megafon", "Megàfon de pal", "carrer", "cde", True, 5000)
def megafon():
    """Pal de 5,8 m amb quatre botzines a dues alçades, caixa d'amplificador i pilot."""
    pier([(0, 0.32, 0.32), (0.26, 0.32, 0.32)], COND, 0.07)
    H = 5.8
    pole(H, 0.095, 0.06, 0.25)
    for z in (4.55, 5.35):
        cyl(0.10, 0.12, (0, 0, z), GREEND, segs=10)
    for z, yaws in ((5.35, (0, pi)), (4.55, (pi / 2, -pi / 2))):
        for a in yaws:
            d = Vector((sin(a), -cos(a), 0))
            add(bar3((0, 0, z - 0.06), Vector((0, 0, z - 0.06)) + d * 0.26, 0.045, 0.05, GREEND, 0.0))
            horn_speaker(tuple(Vector((0, 0, z + 0.07)) + d * 0.22), a, 1.15)
    # Amplificador amb reixeta, dos pilots i cable amb grapes
    box((0.36, 0.22, 0.58), (0, -0.18, 1.72), GREEN, 0.012)
    box((0.30, 0.02, 0.24), (0, -0.295, 1.84), GREEND, 0.0)
    for i in range(5):
        box((0.28, 0.02, 0.018), (0, -0.302, 1.75 + 0.045 * i), GREEN, 0.0)
    gauge("s", -0.09, 0.295, 1.57, 0.045, 1.1)
    for x, m in ((0.04, ORANGE), (0.11, WHITE)):
        cyl(0.018, 0.03, (x, -0.30, 1.57), m, AXIS["y"], 8)
    box((0.40, 0.26, 0.025), (0, -0.18, 2.02), GREEND, 0.0)
    pipe([(0.10, -0.14, 2.02), (0.10, -0.05, 2.35), (0.085, -0.03, 4.5)], 0.013, DARK, 0.06, 6, 2)
    for z in (2.6, 3.3, 4.0):
        cyl(0.098, 0.03, (0, 0, z), GREEND, segs=8)
    f("s", 0, 0.10, 2.86, 0.84, 0.02, 0.24, WHITE, 0.003)
    words("s", 0, 0.110, 2.785, "ZONA 4", 0.125, GREEND, 0.01)
    f("s", 0, 0.088, 2.86, 0.10, 0.03, 0.10, GREEND, 0.0)
    inventory_plate("s", 0, 0.29, 1.27 + 0.18, "V-0044", 0.035)
    turn([(0, 0), (0.05, 0), (0.05, 0.05), (0.03, 0.13), (0, 0.14)], "MAT_KcSignalRed", (0, 0, H - 0.01), segs=10)
    solid((0.64, 0.64, 0.26), (0, 0, 0.13))
    solid((0.24, 0.24, H - 0.3), (0, 0, H / 2 + 0.1))
    solid((0.36, 0.24, 0.60), (0, -0.18, 1.72))


@asset("CDE_TancaCua", "Tanca de cua", "carrer", "cde", True, 2500)
def tanca_cua():
    """Mòdul de 2 m exactes en X i 1,06 d'alt, amb quatre places numerades; es repeteix en línia i el passamà queda continu."""
    for z, d in ((1.03, 0.055), (0.90, 0.030), (0.22, 0.040)):
        box((2.0, d, d), (0, 0, z), GREEN, 0.0)
    for x in (-0.75, 0.75):
        box((0.055, 0.055, 1.02), (x, 0, 0.51), GREEN, 0.0)
        box((0.13, 0.50, 0.07), (x, 0, 0.035), COND, 0.008)
        for s in (-1, 1):
            add(bar3((x, s * 0.20, 0.06), (x, s * 0.02, 0.34), 0.03, 0.03, GREEND, 0.0))
            cyl(0.012, 0.03, (x, s * 0.22, 0.08), STEEL, segs=6)
    # Plafó de planxa amb plec i barrots als costats
    box((1.40, 0.018, 0.52), (0, 0, 0.56), GREEN, 0.0)
    for z in (0.31, 0.81):
        box((1.42, 0.034, 0.03), (0, 0, z), GREEND, 0.0)
    for x in (-0.90, 0.90):
        box((0.02, 0.02, 0.68), (x, 0, 0.56), GREEND, 0.0)
    for face in "sn":
        emblem_cde(face, 0, 0.008, 0.565, 0.15, WHITE, 0.012)
        for i in range(4):
            u = -0.75 + 0.5 * i
            f(face, u, 0.024, 0.965, 0.13, 0.016, 0.115, WHITE, 0.0)
            words(face, u, 0.032, 0.925, str(i + 1), 0.08, GREEND, 0.006)
        f(face, 0.50, 0.010, 0.46, 0.22, 0.008, 0.012, WHITE, 0.0)
    solid((2.0, 0.12, 1.06), (0, 0, 0.53))


@asset("CDE_CarroRepartiment", "Carro de repartiment", "carrer", "cde", True, 6500)
def carro():
    """Carro de mà d'1,9 m amb bidó d'aigua i aixeta, caixes de racions i lona plegada; el maneig és a +X."""
    for y in (-0.40, 0.40):
        box((1.75, 0.05, 0.07), (0, y, 0.50), GREEND, 0.0)
        for x in (-0.86, -0.10, 0.62):
            box((0.035, 0.035, 0.42), (x, y, 0.72), GREEN, 0.0)
        for z in (0.72, 0.91):
            box((1.51, 0.022, 0.05), (-0.12, y * 1.03, z), GREEN, 0.0)
    for x in (-0.86, 0.0, 0.84):
        box((0.05, 0.80, 0.06), (x, 0, 0.50), GREEND, 0.0)
    for i in range(5):
        box((1.72, 0.155, 0.03), (0, -0.33 + 0.165 * i, 0.548), "MAT_KcPlanksGrey", 0.0)
    cyl(0.024, 1.06, (-0.25, 0, 0.33), STEEL, AXIS["y"], 8)
    with group((-0.25, 0, 0), (0, 0, pi / 2)):
        for s in (-1, 1):
            wheel(s * 0.53, 0, 0.33, 0.085, hub=0.66, mat=GREEN)
    for y in (-0.36, 0.36):
        box((0.10, 0.04, 0.16), (-0.25, y, 0.41), GREEND, 0.0)
        pipe([(0.74, y, 0.47), (0.74, y, 0.02)], 0.018, GREEND, 0, 6, 1)
        box((0.09, 0.09, 0.02), (0.74, y, 0.01), GREEND, 0.0)
        pipe([(0.62, y, 0.50), (0.95, y, 0.60), (1.10, y, 0.98)], 0.020, GREEN, 0.10, 8, 3)
    pipe([(1.10, -0.40, 0.98), (1.10, 0.40, 0.98)], 0.024, "MAT_Rubber", 0, 8, 1)
    box((0.03, 0.80, 0.36), (-0.87, 0, 0.74), GREEN, 0.0)
    # Bidó d'aigua ajagut amb cèrcols, boca i aixeta
    turn([(0, 0), (0.23, 0), (0.26, 0.03), (0.26, 0.70), (0.23, 0.73), (0, 0.73)], WATER, (-0.50, 0.365, 0.86), (pi / 2, 0, 0), 16, 40)
    for y in (-0.22, 0.22):
        ring(0.262, 0.010, (-0.50, y, 0.86), GREEND, AXIS["y"], 16, 4)
        box((0.36, 0.05, 0.10), (-0.50, y, 0.60), GREEND, 0.0)
    turn([(0, 0), (0.05, 0), (0.05, 0.05), (0, 0.06)], GREEND, (-0.50, 0, 1.11), segs=10)
    pipe([(-0.50, -0.36, 0.70), (-0.50, -0.47, 0.70), (-0.50, -0.48, 0.63)], 0.016, "MAT_CarChrome", 0.03, 7, 3)
    box((0.07, 0.02, 0.02), (-0.50, -0.43, 0.724), ORANGE, 0.0)
    emblem_cde("s", -0.50, 0.355, 0.90, 0.10, WHITE, 0.018)
    # Caixes numerades, una d'oberta amb llaunes
    for x, y, z, n in ((0.10, -0.17, 0.563, "A"), (0.10, 0.20, 0.563, "B"), (0.10, 0.02, 0.80, "C")):
        box((0.46, 0.33, 0.23), (x, y, z + 0.116), "MAT_KcPlanksGrey" if n != "C" else GREEN, 0.0)
        box((0.48, 0.35, 0.03), (x, y, z + 0.03), GREEND, 0.0)
        f("s", x, -y + 0.168, z + 0.13, 0.13, 0.01, 0.13, WHITE, 0.0)
        words("s", x, -y + 0.173, z + 0.09, n, 0.085, GREEND, 0.006)
    for i in range(3):
        for k in range(4):
            tin(0.45 + 0.105 * i, -0.24 + 0.115 * k, 0.70, 0.046, 0.12, (WHITE, GREEN)[(i + k) % 2])
    for a, b, c, d in ((0.385, 0, 0.018, 0.56), (0.73, 0, 0.018, 0.56)):
        box((c, d, 0.21), (a, -0.07, 0.668), "MAT_KcPlanksGrey", 0.0)
    for y in (-0.342, 0.202):
        box((0.36, 0.018, 0.21), (0.557, y, 0.668), "MAT_KcPlanksGrey", 0.0)
    box((0.34, 0.54, 0.14), (0.557, -0.07, 0.633), "MAT_KcPlanksGrey", 0.0)
    cushion((0.34, 0.62, 0.13), (0.10, 0.02, 1.10), CANVAS, 0.3, r=0.05, wrinkle=0.012, n=6, seed=2)
    for y in (-0.12, 0.16):
        box((0.37, 0.03, 0.155), (0.10, y, 1.10), GREEND, 0.0)
    # Rètol, campaneta i número
    f("s", 0.20, 0.425, 0.815, 0.62, 0.02, 0.16, WHITE, 0.003)
    words("s", 0.20, 0.435, 0.775, "REPARTO 12", 0.070, GREEND, 0.008)
    f("n", 0.20, 0.425, 0.815, 0.62, 0.02, 0.16, WHITE, 0.003)
    words("n", 0.20, 0.435, 0.775, "REPARTO 12", 0.070, GREEND, 0.008)
    pipe([(0.98, -0.36, 0.72), (0.98, -0.36, 1.10)], 0.008, STEEL, 0, 6, 1)
    turn([(0, 0.075), (0.02, 0.07), (0.032, 0.02), (0.045, 0.0), (0, 0.0)], BRASS, (0.98, -0.36, 1.09), segs=12)
    solid((1.75, 1.0, 0.62), (0, 0, 0.62))
    solid((0.95, 0.75, 0.25), (-0.25, 0, 1.03))
    anchor("npc", (1.55, 0, 0), 90)
