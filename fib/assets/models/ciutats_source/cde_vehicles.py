"""Confederació de l'Ebre, vehicles: camió blindat, remolc de nuclis i patrulla de sis rodes. Davant a -Y.

El ganxo del camió i l'anella del remolc són tots dos a z = 0,82: l'anella del remolc (y = -4,02)
encaixa al ganxo del camió (y = 4,42), o sigui que el remolc va 8,44 m darrere de l'origen del camió.
"""
from math import atan2

from cde_parts import *  # noqa: F401,F403
from veh_parts import CHROME, Hull, INSIDE, TYRE, bumper, lamp, seat, wheel, wheelhouse

HITCH = 0.82


def slab(profile, xs, mat=GREEN):
    """Cos de planxa per perfil lateral [(y, z)]; `xs` = [(x, escala)] i les vores s'aixamfranen."""
    cy, cz = (sum(p[i] for p in profile) / len(profile) for i in (0, 1))
    return loft([[(x, cy + (y - cy) * k, cz + (z - cz) * k) for y, z in profile] for x, k in xs], "Blindatge", mat)


def studs(s, x, y0, y1, z, n, r=0.016):
    """Filera de caps de rebló al costat `s`."""
    for i in range(n):
        box((0.018, r * 2, r * 2), (s * x, y0 + (y1 - y0) * i / max(1, n - 1), z), GREEND, 0.0)


def strut(a, b, r=0.03, mat=GREEND):
    add(bar3(a, b, r * 2, r * 2, mat, 0.0))


def whip(x, y, z, h):
    """Antena de vara amb molla a la base."""
    turn([(0, 0), (0.045, 0), (0.045, 0.05), (0.028, 0.07), (0.028, 0.16), (0.010, 0.19), (0.004, h), (0, h)], GREEND, (x, y, z), segs=8)
    turn([(0, 0), (0.014, 0.01), (0.014, 0.03), (0, 0.04)], ORANGE, (x, y, z + h - 0.02), segs=6)


def axle(y, z, x, rail):
    """Eix amb diferencial i ballestes fins al xassís."""
    cyl(0.06, 2 * x, (0, y, z), IRON, AXIS["x"], 8)
    turn([(0, -0.17), (0.12, -0.13), (0.17, 0), (0.12, 0.13), (0, 0.17)], IRON, (0, y, z), AXIS["y"], 10)
    for s in (-1, 1):
        for k in range(3):
            box((0.08, 0.95 - 0.24 * k, 0.026), (s * rail, y, z + 0.13 - 0.028 * k), IRON, 0.0)
        for q in (-1, 1):
            strut((s * rail, y + q * 0.45, z + 0.13), (s * rail, y + q * 0.45, z + 0.32), 0.025, IRON)
        box((0.10, 0.12, 0.10), (s * rail, y, z + 0.04), IRON, 0.0)


def flat_emblem(s, x, y, z, r, mat=WHITE):
    emblem_cde("e" if s > 0 else "w", y, x, z, r, mat, 0.012)


@asset("CDE_CamioBlindat", "Camió blindat de comboi", "vehicle", "cde", True, 16000)
def camio_blindat():
    """Camió de tres eixos i 8,7 m: cabina de planxa amb espitlleres, caixa blindada, escotilla i ganxo de remolc al darrere."""
    W = 1.22
    h = Hull(1.0, 0.0)
    h.obj = slab([(-4.02, 0.74), (-4.24, 1.16), (-4.12, 1.72), (-2.86, 1.98), (-2.36, 2.72), (-2.18, 2.80), (-0.78, 2.84), (-0.70, 2.72), (-0.70, 0.86), (-2.2, 0.74)],
                 [(-W, 0.93), (-W + 0.10, 1.0), (W - 0.10, 1.0), (W, 0.93)])
    h.hollow([(-2.62, 1.30), (-2.20, 2.62), (-0.86, 2.66), (-0.86, 1.30)], 1.02)
    h.arch(-3.02, 0.55, 0.72, W, 0.46)
    zy = lambda z: -2.86 + 0.50 * (z - 1.98) / 0.74
    for s in (-1, 1):
        h.pane([(s * 0.10, zy(2.12), 2.12), (s * 0.92, zy(2.12), 2.12), (s * 0.92, zy(2.44), 2.44), (s * 0.10, zy(2.44), 2.44)], (0, -0.8, 0.5), True, depth=0.34)
        h.side(s, W, [(-2.12, 2.08), (-1.32, 2.08), (-1.32, 2.40), (-2.04, 2.40)], True, depth=0.26)
        h.seam(s, W, [(-2.36, 1.02), (-2.36, 1.96), (-2.12, 2.52), (-1.10, 2.52), (-1.10, 1.02), (-2.36, 1.02)], 0.022)
    h.finish(None, [((0.5, -4.2, 1.3), 0.35, (0, 0.05, 0))])
    # Morro: reixa de làmines, protector, llums i cabrestant
    for i in range(6):
        box((1.16, 0.05, 0.045), (0, -4.235 + 0.018 * i, 1.13 + 0.092 * i), GREEND, 0.0, (radians(-25), 0, 0))
    for s in (-1, 1):
        box((0.06, 0.10, 0.62), (s * 0.60, -4.21, 1.36), GREEND, 0.0, (radians(-12), 0, 0))
    box((2.42, 0.20, 0.30), (0, -4.34, 0.86), GREEND, 0.02)
    for x in (-0.95, -0.55, 0.55, 0.95):
        box((0.12, 0.10, 0.26), (x, -4.45, 0.86), ORANGE if abs(x) > 0.7 else WHITE, 0.0)
    cyl(0.085, 0.50, (0, -4.46, 0.88), STEEL, AXIS["x"], 12)
    for s in (-1, 1):
        box((0.05, 0.22, 0.24), (s * 0.27, -4.44, 0.88), GREEND, 0.0)
        ring(0.065, 0.018, (s * 0.76, -4.49, 0.72), STEEL, AXIS["x"], 10, 5)
        box((0.10, 0.36, 0.18), (s * 0.42, -4.10, 0.84), IRON, 0.0)
        lamp(s * 0.86, -4.235, 1.33, 0.115, "MAT_CarLens", GREEND)
        for q in (-0.07, 0.07):
            box((0.30, 0.02, 0.018), (s * 0.86, -4.30, 1.33 + q), GREEND, 0.0)
        for q in (-0.14, 0.14):
            box((0.018, 0.12, 0.17), (s * 0.86 + q, -4.25, 1.33), GREEND, 0.0)
        box((0.15, 0.05, 0.07), (s * 0.86, -4.19, 1.57), "MAT_CarAmber", 0.0)
        # Planxes de persiana aixecades damunt del parabrisa
        with group((s * 0.51, zy(2.50), 2.50), (radians(20), 0, 0)):
            box((0.88, 0.36, 0.022), (0, -0.18, 0.02), GREEN, 0.0)
            box((0.90, 0.03, 0.05), (0, 0.0, 0.015), GREEND, 0.0)
        strut((s * 0.90, zy(2.14), 2.15), (s * 0.90, zy(2.50) - 0.30, 2.38), 0.009, STEEL)
        # Miralls, nansa, graó i parafang de planxa
        pipe([(s * 1.17, -2.52, 2.10), (s * 1.40, -2.66, 2.12), (s * 1.40, -2.66, 1.72), (s * 1.17, -2.56, 1.70)], 0.014, GREEND, 0.05, 6, 2)
        box((0.15, 0.045, 0.32), (s * 1.40, -2.67, 1.93), GREEND, 0.0)
        box((0.12, 0.01, 0.28), (s * 1.40, -2.643, 1.93), CHROME, 0.0)
        box((0.03, 0.16, 0.035), (s * (W + 0.02), -1.30, 1.72), ORANGE, 0.0)
        for z in (0.44, 0.76):
            box((0.24, 0.62, 0.035), (s * 1.06, -1.72, z), GREEND, 0.0)
        for q in (-2.00, -1.44):
            strut((s * 1.02, q, 0.42), (s * 1.02, q, 0.92), 0.018)
        add(loft([[(s * x, -3.02 + 0.78 * cos(a) * k, 0.55 + 0.78 * sin(a) * k) for x, k in ((W - 0.16, 1.0), (W + 0.10, 1.0), (W + 0.10, 0.955), (W - 0.16, 0.955))] for a in [radians(6 + 21 * i) for i in range(9)]], "Parafang", GREEND))
        studs(s, W, -1.95, -1.25, 2.62, 5)
        wheel(s * 1.02, -3.02, 0.55, 0.36, hub=0.56, mat=GREEN)
        for y in (1.62, 2.86):
            wheel(s * 1.02, y, 0.55, 0.36, hub=0.56, mat=GREEN)
        box((0.10, 8.2, 0.20), (s * 0.42, 0.06, 0.98), IRON, 0.0)
    for y in (-3.02, 1.62, 2.86):
        axle(y, 0.55, 0.92, 0.42)
    pipe([(0, -2.6, 0.80), (0, 1.62, 0.62), (0, 2.8, 0.60)], 0.05, IRON, 0.1, 8, 2)
    for s in (-1, 1):
        seat(s * 0.52, -1.42, 1.48)
        box((0.46, 0.42, 0.20), (s * 0.52, -1.42, 1.34), INSIDE, 0.0)
    box((2.0, 0.26, 0.42), (0, -2.42, 1.62), INSIDE, 0.03)
    wheelhouse(-0.52, -2.12, 1.98, 0.21)
    # Caixa blindada: secció amb els costats alts inclinats
    y0, y1 = -0.52, 3.98
    sec = [(-1.10, 1.14), (1.10, 1.14), (1.25, 1.34), (1.25, 2.42), (1.02, 3.10), (0.92, 3.16), (-0.92, 3.16), (-1.02, 3.10), (-1.25, 2.42), (-1.25, 1.34)]
    add(loft([[(x * k, y, 2.1 + (z - 2.1) * k) for x, z in sec] for y, k in ((y0, 0.94), (y0 + 0.10, 1.0), (y1 - 0.10, 1.0), (y1, 0.94))], "Caixa", GREEN))
    box((2.0, 4.3, 0.10), (0, 1.73, 1.11), IRON, 0.0)
    for y in (-0.20, 0.55, 2.24, 3.60):
        box((2.1, 0.09, 0.12), (0, y, 1.05), IRON, 0.0)
    for s in (-1, 1):
        # Planxes sobreposades amb reblons, tres espitlleres i el rètol
        for i, (a, b) in enumerate(((-0.36, 1.02), (1.06, 2.44), (2.48, 3.82))):
            box((0.05, b - a, 0.98), (s * 1.255, (a + b) / 2, 1.88), GREEN if i != 2 else PATCH_STEEL, 0.008)
            for z in (1.44, 2.32):
                studs(s, 1.284, a + 0.07, b - 0.07, z, 3)
        for y in (0.33, 1.75, 3.15):
            # Espitllera sobre el pla inclinat: marc, tapa giratòria i ranura
            t = 0.42
            px, pz = 1.25 - 0.23 * t, 2.42 + 0.68 * t
            with group((s * px, y, pz), (0, -s * atan2(0.23, 0.68), 0)):
                box((0.05, 0.52, 0.26), (0, 0, 0), GREEND, 0.0)
                box((0.03, 0.34, 0.09), (s * 0.022, 0, -0.01), DARK, 0.0)
                box((0.018, 0.40, 0.13), (s * 0.05, 0.02, 0.135), GREEN, 0.0, (0, s * radians(50), 0))
        for y in (-0.30, 1.04, 2.46, 3.76):
            add(bar3((s * 1.245, y, 2.44), (s * 1.025, y, 3.08), 0.05, 0.05, GREEND, 0.0))
        flat_emblem(s, 1.28, 0.33, 1.90, 0.27)
        words("e" if s > 0 else "w", 1.75, 1.287 - 0.003, 1.76, "C-07", 0.36, WHITE, 0.009)
        words("e" if s > 0 else "w", 1.75, 1.287 - 0.003, 1.58, "CONFEDERACIÓN", 0.105, WHITE, 0.009)
        box((0.03, 0.9, 0.36), (s * 1.284, 3.15, 1.86), WHITE, 0.0)
        words("e" if s > 0 else "w", 3.15, 1.303 - 0.003, 1.78, "AGUA", 0.20, GREEND, 0.009)
        # Faldó amb caixes d'eines, dipòsit i parafangs plans dels eixos
        box((0.40, 1.02, 0.44), (s * 1.0, 0.36, 0.84), GREEND, 0.015)
        for q in (-0.25, 0.25):
            box((0.03, 0.42, 0.34), (s * 1.205, 0.36 + q, 0.84), GREEN, 0.0)
            box((0.03, 0.09, 0.03), (s * 1.225, 0.36 + q, 0.95), STEEL, 0.0)
        box((0.42, 2.55, 0.035), (s * 1.02, 2.24, 1.13), GREEND, 0.0)
        for y, a in ((0.99, 25), (3.49, -25)):
            box((0.42, 0.03, 0.42), (s * 1.02, y, 0.95), TYRE, 0.0, (radians(a * 0.4), 0, 0))
    # Entre cabina i caixa: tub d'escapament i presa d'aire
    for s in (-1, 1):
        pipe([(s * 0.95, -0.61, 1.0), (s * 0.95, -0.61, 3.12), (s * 0.95, -0.44, 3.30)], 0.058, STEEL if s > 0 else GREEND, 0.08, 10, 3)
        box((0.18, 0.15, 0.05), (s * 0.95, -0.61, 1.6), GREEND, 0.0)
        box((0.18, 0.15, 0.05), (s * 0.95, -0.61, 2.5), GREEND, 0.0)
    # Sostre de la caixa: escotilla oberta, baca amb lona i far de cerca
    turn([(0.40, 0), (0.46, 0), (0.46, 0.10), (0.40, 0.10), (0.40, 0)], GREEND, (0, 0.35, 3.15), segs=18)
    cyl(0.39, 0.02, (0, 0.35, 3.165), DARK, segs=18)
    with group((0, 0.82, 3.25), (radians(-75), 0, 0)):
        cyl(0.43, 0.04, (0, -0.43, 0.02), GREEN, segs=18)
        ring(0.10, 0.012, (0, -0.52, 0.05), STEEL, (0, 0, 0), 12, 5)
    strut((0, 0.76, 3.2), (0, 0.84, 3.3), 0.03)
    for s in (-1, 1):
        for y in (1.45, 2.55, 3.65):
            strut((s * 0.86, y, 3.12), (s * 0.86, y, 3.42), 0.016)
        for z in (3.30, 3.42):
            pipe([(s * 0.86, 1.45, z), (s * 0.86, 3.65, z)], 0.016, GREEND, 0, 6, 1)
    for y in (1.45, 3.65):
        pipe([(-0.86, y, 3.42), (0.86, y, 3.42)], 0.016, GREEND, 0, 6, 1)
    cushion((1.30, 0.95, 0.30), (-0.12, 2.10, 3.30), CANVAS, 0.3, r=0.10, wrinkle=0.025, n=6, seed=4)
    for x in (-0.50, 0.25):
        box((0.05, 0.98, 0.32), (x, 2.10, 3.30), GREEND, 0.0)
    for i in range(3):
        box((0.36, 0.20, 0.46), (-0.45 + 0.42 * i, 3.10, 3.38), (WATER, WATER, ORANGE)[i], 0.03)
        box((0.16, 0.05, 0.04), (-0.45 + 0.42 * i, 3.10, 3.625), GREEND, 0.0)
    flood((0.0, -1.1, 2.82), 0.0, 0.05, 1.0)
    whip(-0.75, -0.25, 3.14, 1.5)
    # Darrere: dues portes amb frontisses, espiell, escala, pneumàtic de recanvi i ganxo
    yb = y1
    for s in (-1, 1):
        box((0.84, 0.07, 1.55), (s * 0.43, yb + 0.01, 2.02), GREEN, 0.010)
        for z in (1.45, 2.05, 2.62):
            box((0.26, 0.05, 0.07), (s * 0.80, yb + 0.05, z), GREEND, 0.0)
        cyl(0.018, 1.58, (s * 0.10, yb + 0.075, 2.02), STEEL, segs=8)
        box((0.05, 0.05, 0.20), (s * 0.14, yb + 0.085, 1.80), ORANGE, 0.0)
        box((0.34, 0.03, 0.12), (s * 0.45, yb + 0.055, 2.50), DARK, 0.0)
        box((0.24, 0.07, 0.11), (s * 0.92, yb + 0.05, 1.02), "MAT_CarTail", 0.0)
        box((0.26, 0.06, 0.13), (s * 0.92, yb + 0.02, 1.02), GREEND, 0.0)
        strut((s * 0.92, yb - 0.10, 1.10), (s * 0.92, yb + 0.02, 1.06), 0.03)
    inventory_plate("n", 0.40, yb + 0.045, 1.36, "CE-V07", 0.07)
    box((2.2, 0.14, 0.16), (0, yb + 0.12, 0.74), GREEND, 0.0)
    for s in (-1, 1):
        box((0.10, 0.22, 0.34), (s * 0.42, yb + 0.05, 0.86), IRON, 0.0)
        for i in range(4):
            box((0.13, 0.02, 0.14), (s * (0.38 + 0.21 * i), yb + 0.192, 0.74), ORANGE if i % 2 else WHITE, 0.0)
    box((0.62, 0.24, 0.03), (-0.62, yb + 0.20, 0.38), GREEND, 0.0)
    for x in (-0.90, -0.34):
        strut((x, yb + 0.12, 0.37), (x, yb + 0.12, 0.70), 0.018)
    box((0.26, 0.26, 0.16), (0, yb + 0.20, HITCH - 0.02), IRON, 0.0)
    ring(0.075, 0.028, (0, 4.42, HITCH), STEEL, AXIS["x"], 12, 6)
    solid((2.44, 1.55, 1.05), (0, -3.42, 1.42))
    solid((2.44, 1.95, 1.90), (0, -1.68, 1.87))
    solid((2.50, 4.5, 2.02), (0, 1.73, 2.14))
    solid((2.35, 8.4, 0.72), (0, -0.05, 0.62))
    anchor("tow", (0, 4.42, HITCH), 180)
    anchor("light", (0, -1.4, 3.1))


@asset("CDE_RemolcNuclis", "Remolc de nuclis de fusió", "vehicle", "cde", True, 16000)
def remolc_nuclis():
    """Remolc de dos eixos i 6,9 m amb vuit càpsules de nucli, mampara de formigó al davant i radiador al darrere."""
    Z, X, y0, y1 = 1.02, 1.16, -2.55, 2.75
    box((2 * X, y1 - y0, 0.09), (0, (y0 + y1) / 2, Z - 0.045), GREEND, 0.0)
    for s in (-1, 1):
        beam((s * 0.48, y0, Z - 0.20), (s * 0.48, y1, Z - 0.20), 0.24, 0.12, GREEN)
        box((0.07, y1 - y0 + 0.02, 0.18), (s * X, (y0 + y1) / 2, Z - 0.06), GREEN, 0.0)
        for i in range(9):
            box((0.02, 0.22, 0.09), (s * (X + 0.036), y0 + 0.34 + 0.578 * i, Z - 0.06), ORANGE if i % 2 else WHITE, 0.0)
        # Llança en V fins a l'anella
        beam((s * 0.48, y0 + 0.05, Z - 0.20), (s * 0.05, -3.78, HITCH), 0.16, 0.09, GREEN)
        for y in (0.70, 1.86):
            wheel(s * 0.98, y, 0.44, 0.30, hub=0.58, mat=GREEN)
        box((0.36, 2.32, 0.03), (s * 0.99, 1.28, 0.925), GREEND, 0.0)
        for y in (0.13, 2.43):
            box((0.36, 0.03, 0.40), (s * 0.99, y, 0.74), TYRE, 0.0)
    for y in (0.70, 1.86):
        axle(y, 0.44, 0.88, 0.48)
    for y in (-1.6, -0.4):
        box((0.90, 0.10, 0.16), (0, y, Z - 0.20), GREEN, 0.0)
    box((0.16, 0.30, 0.16), (0, -3.80, HITCH), GREEND, 0.0)
    ring(0.085, 0.030, (0, -4.02, HITCH), STEEL, (0, 0, 0), 12, 5)
    cable((0.10, -3.75, HITCH + 0.05), (0.30, -2.6, Z - 0.02), 0.12, 0.016, WATER, 8)
    cable((-0.10, -3.75, HITCH + 0.05), (-0.30, -2.6, Z - 0.02), 0.14, 0.016, DARK, 8)
    cyl(0.045, 0.86, (0, -3.25, 0.62), STEEL, segs=10)                   # pota de suport amb manovella
    cyl(0.062, 0.46, (0, -3.25, 0.86), GREEND, segs=10)
    box((0.40, 0.14, 0.12), (0, -3.25, HITCH + 0.02), GREEND, 0.0)
    cyl(0.14, 0.03, (0, -3.25, 0.195 - 0.18), GREEND, segs=12)
    cyl(0.045, 0.22, (0, -3.25, 0.12), STEEL, segs=10)
    pipe([(0, -3.25, 1.08), (0, -3.25, 1.16), (0.16, -3.25, 1.16), (0.16, -3.25, 1.24)], 0.012, STEEL, 0, 6, 1)
    # Mampara: llosa de formigó encofrat dins d'un marc, entre el camió i la càrrega
    box((2.24, 0.24, 1.72), (0, y0 + 0.16, Z + 0.86), CON, 0.0)
    for s in (-1, 1):
        box((0.10, 0.32, 1.80), (s * 1.12, y0 + 0.16, Z + 0.90), GREEN, 0.0)
        strut((s * 1.05, y0 + 0.25, Z + 1.5), (s * 1.05, y0 + 0.72, Z + 0.02), 0.035, GREEN)
        for z in (0.35, 1.38):
            tie("s", s * 0.82, -y0 - 0.04, Z + z, 0.05)
    box((2.34, 0.34, 0.10), (0, y0 + 0.16, Z + 1.77), GREEN, 0.0)
    emblem_cde("s", 0, -y0 - 0.045, Z + 1.12, 0.36, GREEND, 0.03)
    words("s", 0, -y0 - 0.042, Z + 0.30, "NÚCLEOS", 0.20, GREEND, 0.02)
    # Vuit càpsules: bressol, cos de plom, tres finestres de llum, tapa amb aletes i anella
    ys = [-1.62 + 0.98 * i for i in range(4)]
    for i, y in enumerate(ys):
        for s in (-1, 1):
            with group((s * 0.56, y, Z)):
                box((0.86, 0.86, 0.10), (0, 0, 0.05), GREEND, 0.0)
                turn([(0, 0.08), (0.39, 0.08), (0.41, 0.14), (0.41, 0.34), (0.34, 0.42), (0.27, 0.42), (0.27, 1.10), (0.34, 1.10), (0.41, 1.18), (0.41, 1.36), (0.36, 1.42), (0.20, 1.50), (0.10, 1.50), (0.10, 1.56), (0, 1.56)], GREEN, segs=14)
                turn([(0.275, 0.47), (0.292, 0.49), (0.292, 1.03), (0.275, 1.05)], LAMP, segs=14)
                for k in range(6):
                    a = tau * k / 6 + 0.26
                    box((0.075, 0.07, 0.72), (0.325 * cos(a), 0.325 * sin(a), 0.76), GREEND, 0.0, (0, 0, a))
                ring(0.315, 0.022, (0, 0, 0.76), GREEND, (0, 0, 0), 14, 4)
                ring(0.075, 0.016, (0, 0, 1.62), STEEL, AXIS["x"], 10, 4)
                words("e" if s > 0 else "w", 0, 0.405, 1.215, str(1 + i + (4 if s < 0 else 0)), 0.115, WHITE, 0.02)
                box((0.03, 0.10, 0.10), (s * 0.405, 0.18, 0.24), ORANGE if (i, s) == (2, 1) else WHITE, 0.0)
    # Gàbia: muntants, passamans i barres que travessen per damunt
    yy = [ys[0] - 0.49, ys[1] - 0.49, ys[2] - 0.49, ys[3] - 0.49, ys[3] + 0.49]
    for y in yy:
        for s in (-1, 1):
            box((0.06, 0.06, 1.78), (s * 1.10, y, Z + 0.89), GREEN, 0.0)
        box((2.26, 0.06, 0.06), (0, y, Z + 1.76), GREEN, 0.0)
        box((0.05, 0.05, 1.74), (0, y, Z + 0.88), GREEND, 0.0)
    for s in (-1, 1):
        for z in (0.55, 1.76):
            box((0.05, yy[-1] - yy[0], 0.05), (s * 1.10, (yy[0] + yy[-1]) / 2, Z + z), GREEN, 0.0)
    # Refrigeració: col·lector al mig, tubs als bressols i radiador amb dos ventiladors
    pipe([(0, yy[0] + 0.1, Z + 0.24), (0, y1 - 0.40, Z + 0.24)], 0.06, WATER, 0, 10, 1)
    for y in ys:
        pipe([(-0.24, y, Z + 0.24), (0.24, y, Z + 0.24)], 0.035, WATER, 0, 8, 1)
        cyl(0.075, 0.07, (0, y, Z + 0.24), GREEND, AXIS["y"], 10)
    yr = 2.42
    box((2.16, 0.36, 1.52), (0, yr, Z + 0.78), GREEN, 0.02)
    f("n", 0, yr + 0.18, Z + 0.80, 2.0, 0.03, 1.34, GREEND, 0.0)
    for s in (-1, 1):
        with group((s * 0.50, yr + 0.20, Z + 0.86), (-pi / 2, 0, 0)):
            turn([(0.40, 0), (0.46, 0), (0.46, 0.12), (0.42, 0.12), (0.40, 0)], GREEN, segs=18)
            cyl(0.40, 0.015, (0, 0, 0.012), DARK, segs=22)
            turn([(0, 0.02), (0.09, 0.02), (0.08, 0.09), (0, 0.10)], GREEND, segs=10)
            for k in range(6):
                a = tau * k / 6
                box((0.31, 0.12, 0.012), (0.235 * cos(a), 0.235 * sin(a), 0.05), STEEL, 0.0, (radians(24), 0, a))
            for r in (0.16, 0.28):
                ring(r, 0.007, (0, 0, 0.115), GREEND, (0, 0, 0), 16, 3)
            for a in (0, pi / 2):
                box((0.88, 0.014, 0.014), (0, 0, 0.115), GREEND, 0.0, (0, 0, a))
        for i in range(8):
            f("e" if s > 0 else "w", yr, 1.08, Z + 0.26 + 0.15 * i, 0.30, 0.05, 0.05, GREEND, 0.0)
        box((0.24, 0.05, 0.12), (s * 0.92, y1 + 0.02, Z - 0.20), "MAT_CarTail", 0.0)
        box((0.26, 0.05, 0.14), (s * 0.92, y1 - 0.02, Z - 0.20), GREEND, 0.0)
        box((0.06, 0.05, 0.14), (s * 0.92, y1 - 0.03, Z - 0.10), GREEND, 0.0)
    f("n", 0, yr + 0.20, Z + 0.27, 1.90, 0.03, 0.22, WHITE, 0.0)
    words("n", 0, yr + 0.215, Z + 0.215, "NO ACERCARSE", 0.13, GREEND, 0.012)
    for s in (-1, 1):
        f("n", s * 0.80, yr + 0.21, Z + 0.27, 0.10, 0.03, 0.22, ORANGE, 0.0)
    # Quadre de control i pilots al costat del radiador
    box((0.12, 0.30, 0.42), (1.16, yr, Z + 0.98), GREEND, 0.0)
    for i in range(2):
        gauge("e", yr - 0.07 + 0.14 * i, 1.22, Z + 1.09, 0.05, 0.6 + 0.8 * i)
    for i, m in enumerate((LAMP, LAMP, ORANGE)):
        box((0.02, 0.05, 0.05), (1.225, yr - 0.09 + 0.09 * i, Z + 0.90), m, 0.0)
    turn([(0, 0), (0.07, 0), (0.06, 0.12), (0, 0.15)], ORANGE, (0.92, yr, Z + 1.53), segs=10)
    inventory_plate("w", yr, 1.08, Z + 1.42, "CE-R31", 0.05)
    solid((2.4, 5.35, 0.62), (0, 0.10, 0.72))
    solid((2.3, 5.2, 1.80), (0, 0.05, Z + 0.90))
    solid((0.5, 1.45, 0.24), (0, -3.28, HITCH))
    anchor("light", (0, 0, Z + 0.8))
    anchor("tow", (0, -4.02, HITCH))


@asset("CDE_PatrullaSisRodes", "Patrulla de sis rodes", "vehicle", "cde", True, 15500)
def patrulla():
    """Vehicle lleuger de 5,4 m i sis rodes iguals: buc de barca, habitacle de planxa inclinada i torreta amb projector."""
    W, B = 1.02, 1.24
    h = Hull(1.0, 0.0)
    h.obj = slab([(-2.40, 0.56), (-2.66, 0.86), (-2.60, 1.00), (-1.42, 1.30), (2.42, 1.30), (2.62, 1.10), (2.56, 0.66), (2.34, 0.52)],
                 [(-W, 0.95), (-W + 0.08, 1.0), (W - 0.08, 1.0), (W, 0.95)])
    for y in AX:
        h.arch(y, 0.46, 0.57, W, 0.40)
    h.hollow([(-1.02, 0.80), (-1.02, 1.6), (0.55, 1.6), (0.55, 0.80)], 0.72)
    h.finish(None, [((-0.5, -2.5, 0.95), 0.4, (0.0, 0.05, -0.02))])
    # Habitacle en tronc de piràmide
    k = (0.98 - 0.72) / 0.80
    c = Hull(B, k)
    base, top = [(-0.98, -1.50), (0.98, -1.50), (0.98, 1.10), (-0.98, 1.10)], [(-0.72, -0.92), (0.72, -0.92), (0.72, 0.92), (-0.72, 0.92)]
    c.obj = loft([[(x, y, B) for x, y in base], [(x, y, 2.04) for x, y in top], [(x * 0.93, y * 0.95, 2.09) for x, y in top]], "Habitacle", GREEN)
    c.tools.append(loft([[(x * 0.90, y * 0.93, B - 0.1) for x, y in base], [(x * 0.90, y * 0.93, 1.98) for x, y in top]], "Buit", INSIDE))
    fy = lambda z: -1.50 + 0.58 * (z - B) / 0.80
    ry = lambda z: 1.10 - 0.18 * (z - B) / 0.80
    for s in (-1, 1):
        c.pane([(s * 0.05, fy(1.52), 1.52), (s * 0.78, fy(1.52), 1.52), (s * 0.67, fy(1.90), 1.90), (s * 0.05, fy(1.90), 1.90)], (0, -0.8, 0.6), True, depth=0.24)
        c.side(s, 0.98, [(-0.98, 1.50), (-0.20, 1.50), (-0.20, 1.88), (-0.76, 1.88)], True, depth=0.22)
        c.side(s, 0.98, [(-0.04, 1.50), (0.72, 1.50), (0.66, 1.88), (-0.04, 1.88)], True, depth=0.22)
        c.seam(s, 0.98, [(-1.10, 1.30), (-0.80, 1.96), (-0.12, 1.96), (-0.12, 1.30)], 0.02)
    c.pane([(-0.42, ry(1.56), 1.56), (0.42, ry(1.56), 1.56), (0.38, ry(1.86), 1.86), (-0.38, ry(1.86), 1.86)], (0, 1, 0.3), True, depth=0.22)
    c.finish()
    for s in (-1, 1):
        seat(s * 0.36, -0.42, 1.06, 0.44)
        box((0.44, 0.40, 0.26), (s * 0.36, -0.42, 0.90), INSIDE, 0.0)
        for i, y in enumerate(AX):
            wheel(s * 0.98, y, 0.46, 0.30, hub=0.58, mat=GREEN)
            cyl(0.05, 0.36, (s * 0.76, y, 0.46), IRON, AXIS["x"], 8)
            add(loft([[(s * x, y + 0.60 * cos(a) * q, 0.46 + 0.60 * sin(a) * q) for x, q in ((W - 0.10, 1.0), (W + 0.12, 1.0), (W + 0.12, 0.95), (W - 0.10, 0.95))] for a in [radians(28 + 20.7 * j) for j in range(7)]], "Parafang", GREEND))
    box((1.3, 0.22, 0.26), (0, -1.12, 1.33), INSIDE, 0.02)
    wheelhouse(-0.36, -0.86, 1.46, 0.18)
    # Morro: llums protegits, reixeta, ganxos, ploma i roda de recanvi al glacis
    for s in (-1, 1):
        lamp(s * 0.72, -2.64, 0.86, 0.10, "MAT_CarLens", GREEND)
        for q in (-0.12, 0.12):
            box((0.016, 0.12, 0.24), (s * 0.72 + q, -2.66, 0.86), GREEND, 0.0)
        box((0.26, 0.016, 0.016), (s * 0.72, -2.715, 0.86), GREEND, 0.0)
        ring(0.055, 0.016, (s * 0.38, -2.62, 0.70), STEEL, AXIS["x"], 10, 5)
        box((0.13, 0.05, 0.07), (s * 0.90, -2.50, 1.045), "MAT_CarAmber", 0.0)
        pipe([(s * 0.90, -1.24, 1.50), (s * 1.14, -1.34, 1.54), (s * 1.14, -1.34, 1.80)], 0.012, GREEND, 0.05, 6, 2)
        box((0.14, 0.035, 0.24), (s * 1.14, -1.34, 1.80), GREEND, 0.0)
        box((0.11, 0.01, 0.20), (s * 1.14, -1.318, 1.80), CHROME, 0.0)
    box((1.70, 0.12, 0.18), (0, -2.52, 0.62), GREEND, 0.01)
    for i in range(6):
        box((0.13, 0.02, 0.15), (-0.70 + 0.28 * i, -2.585, 0.62), ORANGE if i % 2 else WHITE, 0.0)
    sl = atan2(0.30, 1.18)
    with group((0, -2.02, 1.155), (sl, 0, 0)):
        turn([(0.20, 0), (0.42, 0.01), (0.46, 0.08), (0.46, 0.18), (0.42, 0.25), (0.26, 0.25), (0.24, 0.20), (0.20, 0.20)], TYRE, segs=20)
        turn([(0, 0.0), (0.25, 0.0), (0.25, 0.20), (0.10, 0.16), (0.08, 0.27), (0, 0.27)], GREEN, segs=14)
        for a in (0.6, 0.6 + pi / 2):
            box((0.80, 0.04, 0.012), (0, 0, 0.254), CANVAS, 0.0, (0, 0, a))
    # Flancs: emblema, número, pala, cable i caixes
    for s in (-1, 1):
        face = "e" if s > 0 else "w"
        with group((s * (0.98 + 0.012 - k * 0.12), 0.0, B + 0.12), (0, -s * atan2(k, 1), 0)):
            box((0.02, 0.50, 0.17), (0, 0.28, 0.02), WHITE, 0.0)
            text("P-31", (s * 0.011, 0.28, -0.035), 0.125, GREEND, 0.006, (pi / 2, 0, s * pi / 2), res=2)
        box((0.24, 0.78, 0.30), (s * 0.84, 1.62, 1.44), GREEN, 0.012)
        for y in (1.42, 1.82):
            box((0.03, 0.09, 0.09), (s * 0.965, y, 1.50), STEEL, 0.0)
        flat_emblem(s, 0.955, 1.62, 1.40, 0.085)
        box((0.03, 0.14, 0.03), (s * 0.935, -0.24, 1.46), ORANGE, 0.0)
    # Part del darrere: motor sota reixeta, bidons, escapament i fars
    box((1.30, 1.10, 0.16), (0, 1.72, 1.36), GREEN, 0.012)
    for i in range(8):
        box((1.10, 0.06, 0.03), (0, 1.32 + 0.11 * i, 1.452), GREEND, 0.0, (radians(25), 0, 0))
    pipe([(0.60, 1.25, 1.30), (0.60, 1.25, 1.96), (0.60, 1.42, 2.08)], 0.045, STEEL, 0.06, 10, 3)
    box((0.13, 0.13, 0.40), (0.60, 1.25, 1.64), GREEND, 0.0)
    for s in (-1, 1):
        box((0.20, 0.05, 0.10), (s * 0.80, 2.61, 1.02), "MAT_CarTail", 0.0)
        box((0.34, 0.18, 0.44), (s * 0.40, 2.70, 1.00), (WATER, ORANGE)[s > 0], 0.025)
        box((0.15, 0.04, 0.05), (s * 0.40, 2.70, 1.24), GREEND, 0.0)
        box((0.36, 0.20, 0.04), (s * 0.40, 2.70, 0.98), GREEND, 0.0)
    box((1.24, 0.24, 0.04), (0, 2.68, 0.76), GREEND, 0.0)
    box((0.24, 0.14, 0.14), (0, 2.62, HITCH - 0.17), IRON, 0.0)
    ring(0.06, 0.02, (0, 2.74, HITCH - 0.17), STEEL, AXIS["x"], 10, 5)
    inventory_plate("n", 0, 2.60, 1.18, "P-31", 0.06)
    # Torreta: corona, escut de tres cares, escotilla i projector gran
    turn([(0, 0), (0.46, 0), (0.46, 0.07), (0.42, 0.09), (0.42, 0.16), (0, 0.16)], GREEND, (0, 0.18, 2.08), segs=22)
    cyl(0.30, 0.05, (0, 0.24, 2.26), GREEN, segs=16)
    ring(0.08, 0.012, (0, 0.24, 2.30), STEEL, (0, 0, 0), 10, 5)
    for u, a in ((-0.42, 0.75), (0.0, 0.0), (0.42, -0.75)):
        yy = -0.20 + abs(u) * 0.42
        box((0.40 if u else 0.52, 0.03, 0.42), (u, yy, 2.42), GREEN, 0.0, (radians(-10), 0, -a))
    for s in (-1, 1):
        strut((s * 0.24, 0.02, 2.22), (s * 0.24, -0.18, 2.46), 0.018)
        strut((s * 0.13, -0.20, 2.60), (s * 0.13, -0.20, 2.76), 0.02)
    box((0.36, 0.10, 0.05), (0, -0.20, 2.62), GREEND, 0.0)
    with group((0, -0.20, 2.78), (radians(6), 0, 0)):
        turn([(0, -0.18), (0.12, -0.17), (0.19, -0.06), (0.21, 0.16), (0.225, 0.17), (0.225, 0.20), (0.195, 0.20), (0.185, 0.17), (0, 0.17)], GREEN, (0, 0, 0), (pi / 2, 0, 0), 20, 40)
        turn([(0, 0.172), (0.188, 0.172), (0.12, 0.195), (0, 0.205)], LAMP, (0, 0, 0), (pi / 2, 0, 0), 18)
        for x in (-0.09, 0.0, 0.09):
            box((0.012, 0.012, 0.40), (x, -0.215, 0), GREEND, 0.0)
        cyl(0.03, 0.52, (0, 0, 0), STEEL, AXIS["x"], 8)
        for s in (-1, 1):
            strut((s * 0.245, 0, 0.0), (s * 0.245, 0, -0.17), 0.014)
    box((0.52, 0.05, 0.03), (0, -0.20, 2.61), GREEND, 0.0)
    whip(-0.58, 0.72, 2.07, 1.3)
    anchor("light", (0, -0.6, 2.8))
    anchor("tow", (0, 2.74, HITCH - 0.17), 180)
    solid((2.1, 5.2, 0.95), (0, 0, 0.80))
    solid((1.8, 2.5, 0.80), (0, -0.18, 1.68))
    solid((1.8, 1.1, 0.30), (0, 1.62, 1.42))
    solid((0.95, 0.90, 0.60), (0, 0.10, 2.38))


AX = (-1.72, 0.10, 1.82)
PATCH_STEEL = GREEND
