"""Confederació de l'Ebre, energia: turbina a la vista i transformador tancat."""
from cde_parts import *  # noqa: F401,F403


@asset("CDE_Turbina", "Turbina a la vista", "infra", "cde", budget=15000)
def turbina():
    """Turbina Francis amb la voluta en espiral, el rodet descobert al davant i el generador al darrere; llosa de 7 × 5,6 m."""
    yc, zc, r0 = -0.95, 2.72, 0.98
    box((7.0, 5.6, 0.30), (0, 0, 0.15), CON, 0.02)
    box((7.06, 5.66, 0.08), (0, 0, 0.24), GREEN, 0.0)
    # Voluta: secció circular que s'estreny tot fent la volta sencera
    rows, n, m = [], 34, 18
    s0 = 0.60
    for x in (-3.42, -2.3, -1.2):
        rows.append([(x, yc + s0 * cos(tau * j / m), zc - r0 - s0 * 0.92 + s0 * sin(tau * j / m)) for j in range(m)])
    for i in range(n + 1):
        t = i / n
        a = -pi / 2 + (tau - 0.10) * t
        s = s0 * (1 - 0.80 * t)
        c = r0 + s * 0.92
        rows.append([(( c - s * sin(tau * j / m)) * cos(a), yc + s * cos(tau * j / m), zc + (c - s * sin(tau * j / m)) * sin(a)) for j in range(m)])
    L._shade(add(loft(rows, "Voluta", GREEN)), 45.0)
    # Costures cargolades entre virolles
    for i in range(1, 9):
        t = i / 9
        a, s = -pi / 2 + (tau - 0.10) * t, s0 * (1 - 0.80 * t)
        c = r0 + s * 0.92
        rows = []
        for d in (-0.028, 0.028):
            for k in (s + 0.028,):
                rows.append([((c - k * sin(tau * j / m)) * cos(a) - d * sin(a), yc + k * cos(tau * j / m), zc + (c - k * sin(tau * j / m)) * sin(a) + d * cos(a)) for j in range(m)])
        L._shade(add(loft(rows, "Costura", GREEND)), 45.0)
    flange((-3.38, yc, zc - r0 - s0 * 0.92), "x", s0, 0.08, GREEND, 12, 0.10, 1)
    flange((-1.75, yc, zc - r0 - s0 * 0.92), "x", s0, 0.09, GREEND, 12, 0.10)
    # Anell fix, àleps directrius i rodet descobert
    rot = AXIS["y"]
    turn([(r0 - 0.10, -0.34), (r0 + 0.10, -0.34), (r0 + 0.10, 0.34), (r0 - 0.10, 0.34)][::1] + [(r0 - 0.10, -0.34)], GREEND, (0, yc, zc), rot, 32, 30)
    for i in range(20):
        a = tau * i / 20
        box((0.05, 0.06, 0.05), (r0 * cos(a), yc - 0.355, zc + r0 * sin(a)), STEEL, 0.0, (0, -a, 0))
    cyl(r0 - 0.06, 0.06, (0, yc + 0.28, zc), GREEN, rot, 32)
    for i in range(16):
        a = tau * i / 16
        with group((0, yc, zc), (0, -a, 0)):
            box((0.22, 0.42, 0.035), (0.80, 0.02, 0), ZN, 0.0, (0, 0.75, 0))
    blade = []
    for i in range(13):
        with group((0, yc, zc), (0, -tau * i / 13, 0)):
            def fn(u, v):
                q = 0.16 + 0.55 * u
                a = 0.95 * (1 - u) ** 1.3 + 0.35 * (v - 0.5) * (1 - u * 0.5)
                return (q * cos(a), 0.22 - 0.46 * v - 0.10 * (1 - u), q * sin(a))
            sheet(fn, 6, 3, 0.022, BRASS)
    turn([(0, -0.52), (0.05, -0.50), (0.13, -0.38), (0.19, -0.18), (0.21, 0.05), (0.21, 0.26), (0, 0.26)][::-1], BRASS, (0, yc, zc), (-pi / 2, 0, 0), 20, 50)
    turn([(0.69, 0.06), (0.74, 0.06), (0.74, 0.22), (0.69, 0.22), (0.69, 0.06)], BRASS, (0, yc, zc), rot, 32, 30)
    # Eix, coixinet i generador
    cyl(0.17, 1.2, (0, yc + 0.80, zc), STEEL, rot, 16)
    box((0.80, 0.50, 0.70), (0, 0.02, zc), GREEN, 0.05)
    box((0.62, 0.42, zc - 0.55), (0, 0.02, 0.30 + (zc - 0.65) / 2), CON, 0.0)
    y0, y1, R = 0.55, 2.25, 1.18
    turn([(0, y0 - 0.12), (0.45, y0 - 0.12), (0.55, y0 - 0.02), (R - 0.16, y0), (R - 0.04, y0 + 0.06), (R - 0.04, y1 - 0.06), (R - 0.16, y1), (0.62, y1 + 0.04), (0.50, y1 + 0.26), (0, y1 + 0.30)], GREEN, (0, 0, zc), (-pi / 2, 0, 0), 32, 30)
    for y in (y0 + 0.12, y1 - 0.12):
        cyl(R + 0.05, 0.10, (0, y, zc), GREEND, rot, 32)
    for i in range(20):
        a = tau * i / 20
        if sin(a) > -0.75:
            box((0.12, y1 - y0 - 0.36, 0.045), ((R + 0.0) * cos(a), (y0 + y1) / 2, zc + (R + 0.0) * sin(a)), GREEN, 0.0, (0, -a, 0))
    for y in (y0 + 0.22, y1 - 0.22):
        add(loft([[(x, y + d, z) for x, z in ((-1.25, 0.28), (1.25, 0.28), (1.05, zc - 0.62), (0.0, zc - 1.02), (-1.05, zc - 0.62))] for d in (-0.16, 0.16)], "Bancada", CON))
    box((0.60, 0.80, 0.40), (0, 1.40, zc + R + 0.16), GREEND, 0.02)
    for q in (-0.18, 0.0, 0.18):
        pipe([(q, 1.40, zc + R + 0.34), (q, 1.40, zc + R + 0.62), (q, 2.62, zc + R + 0.62), (q, 2.62, 0.28)], 0.035, DARK, 0.22, 7, 3)
    for z in (1.0, 2.4):
        box((0.62, 0.05, 0.06), (0, 2.66, z), GREEND, 0.0)
    box((0.10, 0.10, zc + R + 0.42), (0.34, 2.68, (zc + R + 0.42) / 2 + 0.28), GREEND, 0.0)
    box((0.70, 0.08, 0.06), (0.05, 2.66, zc + R + 0.55), GREEND, 0.0)
    # Bancada de la voluta
    for x, w, h in ((-2.45, 0.40, 0.50), (0.05, 1.10, 0.34)):
        box((w, 1.10, h), (x, yc, 0.28 + h / 2), CON, 0.01)
    add(loft([[(x, yc + d, z) for x, z in ((1.05, 0.28), (1.95, 0.28), (1.95, zc - 0.55), (1.75, zc - 0.55), (1.30, zc - 1.0))] for d in (-0.22, 0.22)], "Puntal", CON))
    # Regulador: servo, tirant i manòmetre
    box((0.36, 0.36, 1.05), (2.55, -1.15, 0.80), GREEN, 0.02)
    gauge("s", 2.55, 1.33, 1.12, 0.12, 0.9)
    handwheel((2.55, -1.15, 1.50), 0.20)
    cyl(0.03, 0.22, (2.55, -1.15, 1.40), GREEND, segs=8)
    pipe([(2.40, -1.42 + 0.27, 0.90), (1.62, -1.42, 1.30), (0.92, -1.36, zc - 0.30)], 0.035, STEEL, 0.1, 8)
    # Faristol amb la fitxa de la màquina, barana i emblema
    add(loft([[(x, y, z) for y, z in ((-2.52, 0.28), (-2.30, 0.28), (-2.30, 1.22), (-2.58, 1.02))] for x in (-0.62, 0.62)], "Faristol", CON))
    guard([(-3.40, -2.70), (-0.75, -2.70)], 0.30, GREEN)
    guard([(0.75, -2.70), (3.40, -2.70), (3.40, 2.70)], 0.30, GREEN)
    box((1.6, 0.32, 0.15), (2.4, 2.95, 0.075), CON, 0.01)
    words("s", 0, 2.548, 0.62, "TURBINA 1", 0.135, GREEND, 0.02)
    words("s", 0, 2.533, 0.42, "12 MW - 214 RPM", 0.075, GREEND, 0.02)
    inventory_plate("e", yc + 0.0, 1.95, 1.4, "CE-0001", 0.055)
    flood((3.1, -2.40, 0.28), -2.36, -0.45, 1.0)
    flood((-3.1, -2.40, 0.28), 2.36, -0.45, 1.0)
    anchor("light", (0, -2.2, 3.2))
    anchor("sign", (0, -2.62, 0.8))
    anchor("npc", (0, -3.2, 0))
    solid((7.0, 5.6, 0.30), (0, 0, 0.15))
    solid((3.9, 1.25, 4.1), (0.05, yc, 2.45))
    solid((1.6, 1.25, 1.6), (-2.6, yc, 1.1))
    solid((2.5, 2.1, 3.8), (0, 1.35, 2.1))
    for x in (-2.07, 2.07):
        solid((2.65, 0.08, 1.05), (x, -2.70, 0.82))
    solid((0.08, 5.4, 1.05), (3.40, 0, 0.82))
    solid((1.24, 0.28, 0.95), (0, -2.44, 0.75))
    solid((0.4, 0.4, 1.3), (2.55, -1.15, 0.9))


def bushing(x, y, z, h, r=0.10, mat="MAT_Ceramic"):
    """Aïllador de campanes amb el born a dalt."""
    prof, n = [(0, 0), (r * 0.55, 0)], 5
    for i in range(n):
        a = h * 0.86 * i / n
        prof += [(r * 0.55, a + 0.01), (r * (1.0 - 0.06 * i), a + h * 0.05), (r * 0.55, a + h * 0.12)]
    turn(prof + [(r * 0.30, h * 0.88), (r * 0.30, h), (0, h)], mat, (x, y, z), segs=10, angle=30)


@asset("CDE_Transformador", "Transformador tancat", "infra", "cde", budget=12000)
def transformador():
    """Recinte de 5 × 4 m: tres murs de formigó i porta de barrots al davant; a dins, transformador amb radiadors i sortida aèria."""
    X, Y, H = 2.5, 2.0, 2.55
    box((5.0, 4.0, 0.14), (0, 0, 0.05), CON, 0.01)
    box((4.5, 3.4, 0.04), (0, 0, 0.125), "MAT_KcBallast", 0.0)
    for face, w, o in (("n", 2 * X, Y), ("e", 2 * Y - 0.44, X), ("w", 2 * Y - 0.44, X)):
        c = 0.0
        f(face, c, o - 0.11, H / 2, w, 0.16, H, COND, 0.0)
        k = 3 if face == "n" else 2
        for i in range(k):
            for z0, z1 in ((0.14, 1.32), (1.32, H)):
                a, b = -w / 2 + w * i / k, -w / 2 + w * (i + 1) / k
                panel(face, a, b, z0, z1, o - 0.05, ties=0.25)
                f(face, (a + b) / 2, o - 0.20, (z0 + z1) / 2, b - a - 0.03, 0.05, z1 - z0 - 0.03, CON, 0.0)
        coping(face, -w / 2 - (0.0 if face == "n" else 0.20), w / 2, o - 0.24, o, H, 0.14, 0.05)
        inventory_plate(face, 0.6, o, 1.95, "CE-4410", 0.09)
    # Front: pilars, bastiment, fulla fixa i porta de barrots
    for x in (-2.38, 2.38):
        box((0.24, 0.36, H + 0.10), (x, -Y + 0.16, H / 2 + 0.05), CON, 0.02)
        box((0.32, 0.44, 0.10), (x, -Y + 0.16, H + 0.14), CON, 0.02)
    yy = -Y + 0.12
    for x in (-2.2, -0.62, 0.62, 2.2):
        box((0.07, 0.07, H - 0.12), (x, yy, H / 2 + 0.04), GREEND, 0.0)
    for z in (0.22, 1.28, H - 0.06):
        for a, b in ((-2.2, -0.62), (-0.58, 0.58), (0.62, 2.2)):
            box((b - a, 0.045, 0.06), ((a + b) / 2, yy, z), GREEN, 0.0)
    for i in range(34):
        x = -2.12 + 4.24 * i / 33
        if min(abs(x + 0.62), abs(x - 0.62)) > 0.05:
            box((0.022, 0.022, H - 0.30), (x, yy, H / 2 + 0.08), GREEN, 0.0)
    box((0.12, 0.10, 0.20), (0.44, yy - 0.03, 1.08), ORANGE, 0.008)
    # Senyals de perill elèctric
    for x in (-1.41, 1.41):
        box((0.72, 0.02, 0.56), (x, yy - 0.020, 1.66), WHITE, 0.0)
        o = Y - 0.12 + 0.030
        tri = lambda k, d: [(x + k * a, 1.70 + k * b) for a, b in ((-0.21, -0.14), (0.21, -0.14), (0, 0.22))]
        add(flat("s", tri(1.0, 0), o - 0.004, o + 0.004, DARK))
        add(flat("s", tri(0.80, 0), o, o + 0.008, "MAT_KcMetalYellow"))
        bolt = [(0.02, 0.10), (-0.05, 0.0), (-0.005, 0.0), (-0.03, -0.09), (0.05, 0.02), (0.005, 0.02)]
        add(flat("s", [(x + a, 1.69 + b) for a, b in bolt], o + 0.004, o + 0.013, DARK))
        words("s", x, o, 1.435, "ALTA TENSIÓN", 0.055, GREEND, 0.008)
    # Transformador
    y = 0.25
    box((2.1, 1.3, 0.22), (0, y, 0.23), COND, 0.01)
    for s in (-1, 1):
        box((1.9, 0.10, 0.12), (0, y + s * 0.40, 0.39), RUST, 0.0)
    box((1.60, 0.92, 1.25), (0, y, 1.07), GREEN, 0.04)
    box((1.74, 1.06, 0.07), (0, y, 1.72), GREEND, 0.01)
    for i in range(9):
        for s in (-1, 1):
            box((0.05, 0.30, 0.98), (-0.68 + 0.17 * i, y + s * 0.60, 1.08), GREEN, 0.0)
    for s in (-1, 1):
        for z in (0.68, 1.48):
            box((1.50, 0.07, 0.07), (0, y + s * 0.64, z), GREEND, 0.0)
        for i in range(4):
            box((0.30, 0.05, 0.98), (s * 0.94, y - 0.27 + 0.18 * i, 1.08), GREEN, 0.0)
    cyl(0.19, 1.15, (-0.10, y + 0.40, 2.16), GREEN, AXIS["x"], 18, 0.02)
    for x in (-0.50, 0.30):
        box((0.08, 0.10, 0.30), (x, y + 0.40, 1.88), GREEND, 0.0)
    gauge("w", y + 0.40, 0.675 + 0.01, 2.16, 0.09, 0.8)
    turn([(0, 0), (0.05, 0), (0.05, 0.2), (0, 0.2)], WHITE, (0.62, y + 0.36, 1.74), segs=10)
    for i, x in enumerate((-0.5, 0.0, 0.5)):
        bushing(x, y - 0.18, 1.74, 0.72, 0.12)
        # Pòrtic de sortida al mur del darrere
        bushing(x * 1.9, Y - 0.12, 4.02, 0.42, 0.10)
        pipe([(x, y - 0.18, 2.44), (x, y - 0.18, 2.75), (x * 1.9, Y - 0.12, 4.60), (x * 1.9, Y - 0.12, 4.42)], 0.016, DARK, 0.2, 5, 3)
    for x in (-1.45, 1.45):
        beam((x, Y - 0.12, H + 0.02), (x, Y - 0.12, 4.02), 0.16, 0.14, GREEND, 0.02)
        add(bar3((x, Y - 0.12, 3.35), (x * 0.60, Y - 0.12, 3.96), 0.06, 0.05, GREEND, 0.0))
    beam((-1.62, Y - 0.12, 3.96), (1.62, Y - 0.12, 3.96), 0.14, 0.16, GREEN, 0.02)
    for q in (-0.2, 0.0, 0.2):
        pipe([(0.85 + q * 0.35, y + 0.0, 1.70), (0.85 + q * 0.35, y, 1.92), (1.55 + q * 0.35, y, 1.92), (1.55 + q * 0.35, y, 0.12)], 0.03, DARK, 0.15, 7, 3)
    f("w", 1.05, -X + 0.24 + 0.10, 1.30, 0.60, 0.20, 0.90, GREEN, 0.01)
    f("w", 1.05, -X + 0.24 + 0.21, 1.42, 0.40, 0.02, 0.34, WHITE, 0.0)
    bulkhead("s", 1.05, -Y + 0.225, 2.28, 0.5)
    for face, x in (("n", 0), ):
        words(face, 0.0, Y, 0.62, "SUBESTACIÓN 4", 0.24, WHITE, 0.02)
    solid((5.0, 0.28, H + 0.1), (0, Y - 0.14, H / 2))
    solid((5.0, 0.28, H + 0.1), (0, -Y + 0.14, H / 2))
    for s in (-1, 1):
        solid((0.28, 3.6, H + 0.1), (s * (X - 0.14), 0, H / 2))
    solid((2.2, 1.6, 2.2), (0, y, 1.1))
