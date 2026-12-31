"""Confederació de l'Ebre, poder: bandera, estendard, tribuna, urna i cabina, tauler de lleis i bust.

La tribuna i el bust són l'únic lloc on la CdE es permet Art Déco: esglaonat, vertical i amb un fil daurat.
"""
from cde_parts import *  # noqa: F401,F403


def tiers(rows, mat=CON, r=0.02):
    """Grades quadrades apilades: [(mig ample x, mig ample y, z0, z1)]."""
    for a, b, z0, z1 in rows:
        box((2 * a, 2 * b, z1 - z0 + 0.02), (0, 0, (z0 + z1) / 2 - 0.01), mat, r, segs=1)


@asset("CDE_Bandera", "Bandera i màstil", "carrer", "cde", budget=5000)
def bandera():
    """Màstil d'acer de 9 m sobre grades de formigó; la bandera (2,7 × 1,7 m) voleia cap a +X."""
    tiers(((0.95, 0.95, 0.0, 0.16), (0.70, 0.70, 0.16, 0.34)), CON)
    pier([(0.33, 0.42, 0.42), (0.95, 0.36, 0.36)], CON, 0.10)
    pier([(0.93, 0.40, 0.40), (1.02, 0.40, 0.40)], GREEN, 0.11)
    H = 9.0
    turn([(0, 0.98), (0.13, 0.98), (0.13, 1.16), (0.085, 1.22), (0.075, 3.2), (0.082, 3.2), (0.082, 3.3), (0.066, 3.32), (0.042, H), (0, H)], GREEN, segs=14)
    turn([(0, 0), (0.09, 0), (0.12, 0.05), (0.12, 0.09), (0.04, 0.14), (0.03, 0.22), (0, 0.30)], WHITE, (0, 0, H - 0.01), segs=14)
    w, h = 2.7, 1.7

    def fn(a, b):
        amp = 0.17 * a ** 0.8
        return (0.07 + a * w * 0.965, amp * sin(a * 7.0 + b * 1.0 + 0.6), H - 0.22 - h * b - 0.20 * a * a + 0.03 * sin(a * 5 + b * 3) * a)
    cloth_with_emblem(fn, w, h, 0.56, 0.50, 0.52)
    for z in (H - 0.24, H - 1.05, H - 1.88):
        turn([(0.04, -0.03), (0.068, -0.03), (0.068, 0.03), (0.04, 0.03), (0.04, -0.03)], STEEL, (0, 0, z), segs=10)
        box((0.06, 0.02, 0.05), (0.08, 0.03, z), STEEL, 0.0)
    # Drissa, cornamusa i politja
    cable((-0.06, 0, H - 0.05), (-0.115, 0, 1.75), 0.02, 0.007, "MAT_KcClothWhite", 8)
    box((0.03, 0.03, 0.24), (-0.115, 0, 1.72), STEEL, 0.004)
    box((0.09, 0.03, 0.03), (-0.09, 0, 1.72), STEEL, 0.0)
    emblem_cde("s", 0, 0.375, 0.68, 0.17, GREEND, 0.03)
    inventory_plate("n", 0, 0.39, 0.66, "CE-0012", 0.055)
    solid((1.9, 1.9, 0.16), (0, 0, 0.08))
    solid((1.4, 1.4, 0.18), (0, 0, 0.25))
    solid((0.82, 0.82, 0.70), (0, 0, 0.68))
    solid((0.2, 0.2, 7.9), (0, 0, 5.0))
    anchor("rail", (0, 0, H))


@asset("CDE_Estendard", "Estendard de façana", "carrer", "cde", budget=6000)
def estendard():
    """Tela d'1,4 × 5 m tesada entre dos braços; origen al pla de paret i base a la vora de baix (pengeu-lo a l'alçada que calgui)."""
    w, h, o, z1 = 1.40, 4.70, 0.42, 5.02
    for z in (0.20, 5.05):
        f("s", 0, 0.012, z, 1.10, 0.03, 0.20, GREEND, 0.004)
        for s in (-1, 1):
            add(bar3(place("s", s * 0.45, 0.0, z), place("s", s * 0.45, o + 0.04, z), 0.05, 0.05, GREEN, 0.0))
            f("s", s * 0.45, 0.035, z + 0.06, 0.04, 0.03, 0.04, STEEL, 0.0)
            f("s", s * 0.45, 0.035, z - 0.06, 0.04, 0.03, 0.04, STEEL, 0.0)
        pipe([place("s", -w / 2 - 0.10, o, z), place("s", w / 2 + 0.10, o, z)], 0.032, GREEN, 0, 10, 1)
        for s in (-1, 1):
            turn([(0, 0), (0.05, 0), (0.05, 0.05), (0, 0.08)], GREEND, place("s", s * (w / 2 + 0.09), o, z), (0, s * pi / 2, 0), 10)
    for s in (-1, 1):
        add(bar3(place("s", s * 0.45, 0.0, 4.62), place("s", s * 0.45, o - 0.05, z1), 0.035, 0.035, GREEN, 0.0))

    def fn(a, b):
        sag = 0.030 * sin(a * tau * 1.5 + 0.4) * sin(pi * b) + 0.05 * sin(pi * b) * sin(b * 5.0 + a)
        return place("s", (a - 0.5) * w * (1 - 0.02 * sin(pi * b)), o + sag, z1 - (h + 0.10) * b)
    n0 = len(P)
    cloth_with_emblem(fn, w, h + 0.10, 0.50, 0.50, 0.24, nu=10, nv=22)
    # Faixes: dos rivets i tres línies d'aigua cap a baix
    n = len(P)
    t = 0.045
    for u in (-0.60, 0.60):
        f("s", u, 0, 0, 0.035, t, h, WHITE, 0.0)
    for k in range(3):
        zz = -1.25 - 0.26 * k
        line = [(-0.46 + 0.92 * i / 16, 0.045 * sin(i * pi / 4 + k)) for i in range(17)]
        add(flat("s", [(a, zz + b) for a, b in line] + [(a, zz + b - 0.085) for a, b in reversed(line)], -t / 2, t / 2, WHITE, "Aigua"))
    words("s", 0, 0.002, 0.02, "EBRO", 0.26, WHITE, 0.022)

    def on(px, py, pz):
        a, b = 0.5 + px / w, 0.5 - pz / (h + 0.10)
        p = fn(a, b)
        return (p[0], p[1] + py, p[2])
    warp(P[n:], on, 0.14, 0.22)
    for b in (0.004, 0.996):
        f("s", 0, o, z1 - (h + 0.10) * b, w, 0.075, 0.06, BANNER, 0.0)
    solid((w, 0.12, h), (0, -o, 2.65))


def fan(face, u, o, z, r0, r1, count, a0, a1, w, mat, depth=0.03):
    """Raigs plans en ventall entre dos radis."""
    for i in range(count):
        a = radians(a0 + (a1 - a0) * i / (count - 1))
        d, e = Vector((cos(a), sin(a))), Vector((-sin(a), cos(a)))
        pts = [Vector((u, z)) + d * r + e * k for r, k in ((r0, -w * 0.45), (r1, -w), (r1, w), (r0, w * 0.45))]
        add(flat(face, [tuple(q) for q in pts], o - 0.01, o + depth, mat, "Raig"))


@asset("CDE_Tribuna", "Tribuna d'assemblea", "edifici", "cde", budget=15000)
def tribuna():
    """Estrada de 9 × 4,8 m i 0,90 d'alt amb faristol, dues escales laterals i teló Déco esglaonat de 5,6 m."""
    X, y0, y1, Z = 3.3, -2.0, 2.4, 0.90
    # Estrada: sòcol, cos amb estries horitzontals i cavallet
    box((2 * X + 0.30, y1 - y0 + 0.15, 0.20), (0, (y0 + y1) / 2 - 0.075, 0.10), COND, 0.0)
    box((2 * X, y1 - y0, Z - 0.10), (0, (y0 + y1) / 2, (Z + 0.10) / 2 - 0.05), CON, 0.0)
    for z in (0.36, 0.50, 0.64):
        for face, u, w, o in (("s", -2.15, 2.1, -y0), ("s", 2.15, 2.1, -y0), ("w", 0.95, 2.6, X), ("e", 0.95, 2.6, X)):
            f(face, u, o, z, w, 0.06, 0.05, CON, 0.0)
            f(face, u, o + 0.002, z + 0.05, w, 0.01, 0.02, GOLD, 0.0)
    box((2 * X + 0.12, y1 - y0 + 0.06, 0.10), (0, (y0 + y1) / 2 - 0.03, Z - 0.05), CON, 0.015)
    box((2 * X - 0.3, y1 - y0 - 0.5, 0.02), (0, (y0 + y1) / 2, Z + 0.002), COND, 0.0)
    solid((2 * X, y1 - y0, Z), (0, (y0 + y1) / 2, Z / 2))
    # Cos central avançat, amb el nom
    box((1.9, 0.46, Z + 0.06), (0, y0 - 0.17, (Z + 0.06) / 2), CON, 0.02)
    for s in (-1, 1):
        for k in range(3):
            f("s", s * (0.62 + 0.13 * k), -y0 + 0.40, 0.55, 0.06, 0.05 - 0.01 * k, 0.62, GOLD if k == 0 else CON, 0.0)
    emblem_cde("s", 0, -y0 + 0.395, 0.52, 0.36, GOLD, 0.04)
    solid((1.9, 0.46, Z), (0, y0 - 0.17, Z / 2))
    # Escales laterals: cinc graons de 18 cm
    for s in (-1, 1):
        for i in range(4):
            h = 0.18 * (4 - i)
            x = s * (X + 0.15 + 0.30 * i)
            box((0.32, 1.40, h), (x, -0.95, h / 2), CON, 0.015)
            box((0.04, 1.36, 0.012), (x + s * 0.12, -0.95, h + 0.001), GREEND, 0.0)
            solid((0.30, 1.40, h), (x, -0.95, h / 2))
        for y in (-1.70, -0.20):
            pipe([(s * (X - 0.10), y, Z + 0.0), (s * (X - 0.10), y, Z + 0.98), (s * (X + 0.05), y, Z + 0.98), (s * (X + 1.12), y, 1.12), (s * (X + 1.12), y, 0.06)], 0.026, GREEN, 0.10, 8, 2)
            add(bar3((s * (X + 0.60), y, 0.30), (s * (X + 0.60), y, 1.40), 0.03, 0.03, GREEN, 0.0))
            box((0.18, 0.18, 0.08), (s * (X + 1.12), y, 0.04), COND, 0.0)
            f("s", s * (X + 0.60), -y, 0.22, 0.10, 0.10, 0.44, COND, 0.0)
    # Teló: cos central i pilastres que baixen cap als costats
    yb = 1.92
    box((6.6, 0.24, 2.6), (0, yb + 0.12, Z + 1.28), CON, 0.0)
    rows = ((0.0, 2.3, 5.6, 0.46), (1.42, 0.50, 5.05, 0.36), (1.95, 0.50, 4.50, 0.28), (2.48, 0.50, 3.95, 0.20))
    for x, w, h, d in rows:
        for s in ((1,) if x == 0 else (-1, 1)):
            f("s", s * x, -yb + d / 2 - 0.05, (Z + h) / 2 - 0.02, w, d + 0.1, h - Z + 0.04, CON, 0.015)
            f("s", s * x, -yb + d / 2 - 0.05, h + 0.04, w + 0.06, d + 0.16, 0.09, GREEN, 0.0)
            if x:
                for q in (-0.14, 0.0, 0.14):
                    f("s", s * x + q, -yb + d + 0.005, (Z + h) / 2 + 0.1, 0.05, 0.03, h - Z - 0.7, CON if q else GOLD, 0.0)
                f("n", s * x, yb + 0.26, (Z + h) / 2, w, 0.10, h - Z, CON, 0.0)
    f("n", 0, yb + 0.30, (Z + 5.6) / 2, 1.5, 0.16, 5.6 - Z, CON, 0.015)
    solid((6.6, 0.5, 2.6), (0, yb + 0.05, Z + 1.3))
    solid((2.4, 0.5, 2.3), (0, yb - 0.05, 4.5))
    # Emblema gran amb raigs, sota un llum
    oo = -yb + 0.465
    f("s", 0, oo - 0.02, 3.55, 1.86, 0.05, 3.05, GREEN, 0.0)
    for z in (2.02, 5.08):
        f("s", 0, oo, z, 1.94, 0.07, 0.05, GOLD, 0.0)
    fan("s", 0, oo + 0.005, 3.72, 0.80, 1.18, 11, 22, 158, 0.035, GOLD, 0.02)
    emblem_cde("s", 0, oo + 0.005, 3.72, 0.68, WHITE, 0.05)
    words("s", 0, oo + 0.012, 2.42, "LEY Y AGUA", 0.185, WHITE, 0.025, 2)
    f("s", 0, oo + 0.16, 5.32, 1.7, 0.34, 0.07, GREEN, 0.0)
    f("s", 0, oo + 0.18, 5.27, 1.5, 0.16, 0.04, LAMP, 0.0)
    f("s", 0, oo + 0.02, 5.36, 1.8, 0.06, 0.14, GREEND, 0.0)
    anchor("light", (0, -oo - 0.6, 5.0))
    # Taula de la mesa i cinc seients
    for s in (-1, 1):
        box((1.75, 0.50, 0.06), (s * 1.95, 0.72, Z + 0.77), GREEN, 0.008)
        box((1.75, 0.05, 0.74), (s * 1.95, 0.52, Z + 0.38), CON, 0.0)
        for q in (-1, 1):
            box((0.06, 0.46, 0.74), (s * 1.95 + q * 0.83, 0.74, Z + 0.38), CON, 0.0)
        f("s", s * 1.95, -0.495, Z + 0.70, 1.70, 0.02, 0.03, GOLD, 0.0)
        box((0.30, 0.22, 0.012), (s * 1.65, 0.72, Z + 0.806), "MAT_FnPaper", 0.0)
        for x in (1.50, 2.38):
            box((0.46, 0.44, 0.07), (s * x, 1.22, Z + 0.44), GREEND, 0.015)
            box((0.46, 0.06, 0.50), (s * x, 1.44, Z + 0.70), GREEND, 0.015)
            for q in (-0.19, 0.19):
                for r in (1.04, 1.42):
                    box((0.035, 0.035, 0.42), (s * x + q, r, Z + 0.21), STEEL, 0.0)
        solid((1.75, 0.50, 0.80), (s * 1.95, 0.72, Z + 0.40))
    # Faristol amb tres micròfons
    yl = -1.62
    add(loft([[(q * k, yl + d, z) for q, d in ((-1, -0.24), (1, -0.24), (1, 0.20), (-1, 0.20))] for z, k in ((Z, 0.46), (Z + 0.10, 0.46), (Z + 0.10, 0.38), (Z + 1.02, 0.38))], "Faristol", CON))
    add(loft([[(q * 0.50, yl + d, z) for d, z in ((-0.32, Z + 1.00), (0.26, Z + 1.00), (0.26, Z + 1.06), (-0.32, Z + 1.20))] for q in (-1, 1)], "Taulell", GREEN))
    for q in (-0.28, -0.20, 0.20, 0.28):
        f("s", q, -yl + 0.245, Z + 0.55, 0.035, 0.03, 0.80, GOLD, 0.0)
    emblem_cde("s", 0, -yl + 0.24, Z + 0.60, 0.13, GOLD, 0.025)
    for q in (-0.20, 0.0, 0.20):
        pipe([(q, yl - 0.18, Z + 1.10), (q, yl - 0.22, Z + 1.34), (q * 0.7, yl - 0.05, Z + 1.44)], 0.009, STEEL, 0.06, 6, 3)
        turn([(0, 0), (0.026, 0.01), (0.034, 0.06), (0.030, 0.10), (0, 0.12)], GREEND, (q * 0.7, yl - 0.07, Z + 1.435), (radians(-65), 0, 0), 10, 50)
    box((0.42, 0.30, 0.012), (0, yl - 0.02, Z + 1.135), "MAT_FnPaper", 0.0, (radians(-13.5), 0, 0))
    solid((0.95, 0.50, 1.15), (0, yl, Z + 0.57))
    # Banderes als costats, megafonia i placa
    for s in (-1, 1):
        def fn(a, b, s=s):
            return (s * 3.02 + (a - 0.5) * 0.52, yb - 0.17 - 0.04 * sin(a * 9) * b, 3.42 - 2.25 * b)
        sheet(fn, 10, 8, 0.012, BANNER)
        cyl(0.02, 0.64, (s * 3.02, yb - 0.17, 3.43), GOLD, AXIS["x"], 8)
        box((0.05, 0.24, 0.05), (s * 3.02, yb - 0.08, 3.43), GREEND, 0.0)
        flood((s * 2.95, y0 + 0.35, Z), pi - s * 0.45, -0.40, 0.8)
    inventory_plate("n", 0, yb + 0.38, 2.2, "CE-0002", 0.12)
    for z in (1.9, 3.2, 4.5):
        for q in (-0.55, 0.55):
            tie("n", q, yb + 0.38, z, 0.04)
    anchor("npc", (0, -1.05, Z))
    anchor("sign", (0, -oo - 0.05, 2.5))


@asset("CDE_UrnaCabina", "Urna i cabina de vot", "carrer", "cde", True, 6000)
def urna_cabina():
    """Dues cabines amb cortina (una d'oberta) i taula amb urna transparent; tarima de 4 × 1,9 m."""
    box((4.0, 1.9, 0.10), (0, 0, 0.05), COND, 0.01)
    box((3.9, 1.8, 0.02), (0, 0, 0.10), GREEN, 0.0)
    # Cabines a l'esquerra
    xs, H = (-1.92, -0.92, 0.08), 2.25
    for x in xs:
        for y in (-0.62, 0.80):
            box((0.055, 0.055, H - 0.1), (x, y, H / 2 + 0.05), GREEND, 0.0)
        box((0.025, 1.36, 1.72), (x, 0.09, 1.24), GREEN, 0.0)
        for z in (0.40, 2.08):
            box((0.045, 1.40, 0.045), (x, 0.09, z), GREEND, 0.0)
    for a, b in zip(xs, xs[1:]):
        m = (a + b) / 2
        box((0.94, 0.025, 1.86), (m, 0.80, 1.25), GREEN, 0.0)
        box((0.90, 0.40, 0.04), (m, 0.60, 1.05), CON, 0.005)
        box((0.24, 0.17, 0.008), (m - 0.1, 0.58, 1.073), "MAT_FnPaper", 0.0)
        box((0.70, 0.07, 0.03), (m, 0.74, 1.95), LAMP, 0.0)
        cyl(0.014, 0.96, (m, -0.62, 2.02), STEEL, AXIS["x"], 8)
    box((2.10, 1.52, 0.05), (-0.92, 0.09, H + 0.02), GREEND, 0.0)
    for k, (a, b, tight) in enumerate(((-1.88, -0.96, 1.0), (-0.88, 0.04, 0.34))):
        folds = 9

        def curtain(u, v, a=a, w=(b - a) * tight):
            return (a + w * u * (1 - 0.05 * v), -0.62 + (0.030 if tight == 1.0 else 0.055) * sin(u * tau * folds / 2) * (0.6 + 0.4 * v), 2.01 - 1.52 * v)
        sheet(curtain, 36, 3, 0.008, CANVAS)
    f("s", -0.92, 0.66, H - 0.06, 2.06, 0.05, 0.22, GREEN, 0.006)
    words("s", -0.92, 0.684, H - 0.115, "VOTO SECRETO", 0.105, WHITE)
    for x, d in ((-1.42, "1"), (-0.42, "2")):
        f("s", x, 0.66, H + 0.13, 0.20, 0.03, 0.22, WHITE, 0.0)
        words("s", x, 0.673, H + 0.07, d, 0.13, GREEND)
    solid((0.06, 1.45, H), (xs[0], 0.09, H / 2 + 0.05))
    solid((0.06, 1.45, H), (xs[1], 0.09, H / 2 + 0.05))
    solid((0.06, 1.45, H), (xs[2], 0.09, H / 2 + 0.05))
    solid((2.0, 0.42, H), (-0.92, 0.62, H / 2 + 0.05))
    # Taula amb l'urna, el registre i el llum
    tx = 1.12
    box((1.45, 0.72, 0.05), (tx, 0.05, 0.86), GREEN, 0.008)
    for q in (-1, 1):
        box((0.07, 0.62, 0.74), (tx + q * 0.64, 0.05, 0.47), CON, 0.01)
    box((1.25, 0.04, 0.50), (tx, -0.10, 0.58), CON, 0.0)
    emblem_cde("s", tx, 0.118, 0.57, 0.15, GREEND, 0.02)
    ux, uy, uz, w, d, h = tx - 0.22, 0.05, 0.885, 0.52, 0.40, 0.46
    box((w - 0.03, d - 0.03, h - 0.03), (ux, uy, uz + h / 2), "MAT_KcGlassFrost", 0.0)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.028, 0.028, h), (ux + sx * (w - 0.028) / 2, uy + sy * (d - 0.028) / 2, uz + h / 2), GREEND, 0.0)
    for z in (0.015, h - 0.015):
        for s in (-1, 1):
            box((w - 0.05, 0.026, 0.03), (ux, uy + s * (d - 0.028) / 2, uz + z), GREEND, 0.0)
            box((0.026, d - 0.05, 0.03), (ux + s * (w - 0.028) / 2, uy, uz + z), GREEND, 0.0)
    box((w + 0.02, d + 0.02, 0.03), (ux, uy, uz + h + 0.013), GREEN, 0.004)
    box((0.26, 0.05, 0.012), (ux, uy, uz + h + 0.032), STEEL, 0.0)
    box((0.22, 0.018, 0.016), (ux, uy, uz + h + 0.034), DARK, 0.0)
    box((0.13, 0.004, 0.10), (ux + 0.02, uy, uz + h + 0.07), "MAT_FnPaper", 0.0, (0.12, 0, 0))
    box((0.055, 0.03, 0.06), (ux, uy - d / 2 - 0.012, uz + h - 0.05), ORANGE, 0.006)
    ring(0.018, 0.005, (ux, uy - d / 2 - 0.012, uz + h - 0.015), STEEL, AXIS["y"], 10, 5)
    rng = Random(3)
    for i in range(9):
        box((0.14, 0.09, 0.006), (ux + rng.uniform(-0.14, 0.14), uy + rng.uniform(-0.09, 0.09), uz + 0.018 + 0.007 * i), "MAT_FnPaper", 0.0, (rng.uniform(-0.2, 0.2), rng.uniform(-0.2, 0.2), rng.uniform(0, 3)))
    inventory_plate("s", ux, 0.155, uz + 0.15, "U-07", 0.05)
    box((0.42, 0.30, 0.035), (tx + 0.42, 0.02, 0.90), GREEND, 0.004)
    box((0.39, 0.27, 0.02), (tx + 0.40, 0.02, 0.925), "MAT_FnPaper", 0.0)
    box((0.012, 0.28, 0.022), (tx + 0.40, 0.02, 0.927), GREEND, 0.0)
    pipe([(tx + 0.66, 0.30, 0.88), (tx + 0.66, 0.30, 1.42), (tx + 0.46, 0.10, 1.46)], 0.012, GREEND, 0.10, 6, 3)
    turn([(0, 0.07), (0.03, 0.07), (0.11, 0.0), (0.10, -0.004), (0.02, 0.05), (0, 0.05)], GREEN, (tx + 0.45, 0.09, 1.41), segs=14)
    turn([(0, 0), (0.045, 0.01), (0.04, 0.05), (0, 0.06)], LAMP, (tx + 0.45, 0.09, 1.415), segs=10)
    anchor("light", (tx + 0.45, 0.05, 1.3))
    solid((1.45, 0.72, 0.9), (tx, 0.05, 0.45))
    # Cordó de pas al davant de la taula
    for x in (0.42, 1.86):
        turn([(0, 0), (0.13, 0), (0.12, 0.025), (0.025, 0.04), (0.022, 0.92), (0.04, 0.94), (0.03, 0.99), (0, 1.0)], GREEN, (x, -0.76, 0.108), segs=12)
    cable((0.42, -0.76, 1.03), (1.86, -0.76, 1.03), 0.16, 0.016, BANNER, 10)
    solid((3.9, 1.8, 0.11), (0, 0, 0.055))
    anchor("npc", (tx, 0.75, 0.11), 0)


@asset("CDE_Tauler", "Tauler de lleis i torns", "carrer", "cde", True, 9000)
def tauler():
    """Tauler de 3,4 × 2,8 m: ordenances a l'esquerra, torns d'aigua amb fitxes a la dreta i rellotge al mig."""
    for x in (-1.62, 1.62):
        with group((x, 0, 0)):
            pier([(0, 0.26, 0.30), (0.24, 0.26, 0.30)], COND, 0.05)
            pier([(0.22, 0.13, 0.17), (1.10, 0.13, 0.17), (2.52, 0.13, 0.17)], CON, 0.04)
        solid((0.30, 0.38, 2.5), (x, 0, 1.25))
    box((3.10, 0.10, 1.72), (0, 0, 1.52), GREEN, 0.0)
    for z in (0.66, 2.38):
        box((3.04, 0.20, 0.08), (0, 0, z), GREEND, 0.006)
    for x in (-1.46, 0.0, 1.46):
        box((0.07, 0.18, 1.70), (x, 0, 1.52), GREEND, 0.0)
    box((3.75, 0.95, 0.07), (0, 0, 2.60), CON, 0.012)
    box((3.80, 1.0, 0.05), (0, 0, 2.645), GREEN, 0.0)
    for x in (-1.62, 1.62):
        box((0.20, 0.70, 0.08), (x, 0, 2.53), CON, 0.0)
    for y in (-0.30, 0.30):
        box((2.7, 0.10, 0.05), (0, y, 2.545), GREEND, 0.0)
        box((2.6, 0.06, 0.03), (0, y, 2.52), LAMP, 0.0)
    anchor("light", (0, -0.6, 2.35))
    o = 0.05
    f("s", -0.73, o + 0.012, 2.20, 1.30, 0.03, 0.18, WATER, 0.0)
    words("s", -0.73, o + 0.025, 2.155, "ORDENANZAS", 0.09, WHITE)
    f("s", 0.73, o + 0.012, 2.20, 1.30, 0.03, 0.18, WATER, 0.0)
    words("s", 0.73, o + 0.025, 2.155, "TURNOS DE AGUA", 0.075, WHITE)
    # Ordenances: fulls numerats amb ratlles i segell
    f("s", -0.73, o + 0.004, 1.40, 1.30, 0.012, 1.32, CON, 0.0)
    rng = Random(21)
    for i in range(3):
        for k in range(2):
            u, z = -1.15 + 0.42 * i, 1.74 - 0.64 * k
            if (i, k) == (2, 1):
                continue
            f("s", u, o + 0.014, z, 0.36, 0.010, 0.56, "MAT_FnPaper", 0.0)
            words("s", u, o + 0.018, z + 0.185, "ART. %d" % (i + 1 + 3 * k), 0.042, GREEND, 0.005)
            for j in range(7):
                w = 0.28 * rng.uniform(0.7, 1.0) if j != 6 else 0.13
                f("s", u - 0.14 + w / 2, o + 0.0195, z + 0.125 - 0.048 * j, w, 0.004, 0.012, GREEND, 0.0)
            add(flat("s", [(u + 0.10 + 0.036 * cos(tau * j / 10), z - 0.215 + 0.036 * sin(tau * j / 10)) for j in range(10)], o + 0.015, o + 0.022, ORANGE, "Segell"))
    f("s", -0.31, o + 0.016, 1.12, 0.36, 0.014, 0.50, WHITE, 0.0)          # l'última norma, en planxa
    emblem_cde("s", -0.31, o + 0.022, 1.24, 0.085, GREEND, 0.008)
    for j, t in enumerate(("QUIEN NO", "TRABAJA", "NO BEBE")):
        words("s", -0.31, o + 0.022, 1.075 - 0.062 * j, t, 0.036, GREEND, 0.006)
    # Torns: graella de set dies per sis sectors, amb fitxes que es mouen
    gx0, gx1, gz0, gz1 = 0.12, 1.36, 0.78, 2.06
    f("s", 0.73, o + 0.004, 1.40, 1.30, 0.012, 1.32, WHITE, 0.0)
    cw, ch = (gx1 - gx0) / 8, (gz1 - gz0) / 7
    for i in range(1, 8):
        f("s", gx0 + cw * i, o + 0.012, (gz0 + gz1) / 2, 0.010, 0.012, gz1 - gz0, GREEND, 0.0)
    for k in range(1, 7):
        f("s", (gx0 + gx1) / 2, o + 0.0125, gz0 + ch * k, gx1 - gx0, 0.012, 0.010, GREEND, 0.0)
    for i, d in enumerate("LMXJVSD"):
        words("s", gx0 + cw * (i + 1.5), o + 0.012, gz1 - ch * 0.72, d, 0.080, GREEND, 0.006)
    for k in range(6):
        words("s", gx0 + cw * 0.5, o + 0.012, gz1 - ch * (k + 1.72), "ABCDEF"[k], 0.080, GREEND, 0.006)
        for i in range(7):
            if (i + k * 2) % 3 != 1:
                f("s", gx0 + cw * (i + 1.5), o + 0.018, gz1 - ch * (k + 1.5), 0.095, 0.024, 0.10, ORANGE if (i, k) == (3, 4) else WATER if (i + k * 2) % 3 == 0 else GREEN, 0.0)
    # Rellotge de dues cares damunt la coberta i cara del darrere
    box((0.10, 0.10, 0.22), (0, 0, 2.76), GREEND, 0.0)
    for s in (-1, 1):
        with group((0, 0, 3.12), (0, 0, 0 if s < 0 else pi)):
            turn([(0, 0), (0.31, 0), (0.31, 0.09), (0.28, 0.115), (0.265, 0.095), (0, 0.095)], GREEND, (0, 0, 0), (pi / 2, 0, 0), 24, 40)
            turn([(0, 0.08), (0.262, 0.08), (0.262, 0.100), (0, 0.100)], WHITE, (0, 0, 0), (pi / 2, 0, 0), 24, 40)
            for i in range(12):
                a = tau * i / 12
                box((0.014, 0.008, 0.045), (0.225 * sin(a), -0.102, 0.225 * cos(a)), GREEND, 0.0, (0, a, 0))
            for a, k, w in ((radians(212), 0.14, 0.024), (radians(24), 0.21, 0.016)):
                add(bar3((0, -0.106, 0), (k * sin(a), -0.106, k * cos(a)), w, 0.006, GREEND, 0.0))
    f("n", 0.73, o + 0.012, 2.20, 1.30, 0.03, 0.18, GREEND, 0.0)
    words("n", 0.73, o + 0.025, 2.155, "TRIBUTARIOS", 0.075, WHITE)
    f("n", -0.73, o + 0.012, 2.20, 1.30, 0.03, 0.18, GREEND, 0.0)
    words("n", -0.73, o + 0.025, 2.155, "VACANTES", 0.075, WHITE)
    for u in (-0.73, 0.73):
        f("n", u, o + 0.004, 1.40, 1.30, 0.012, 1.32, CON, 0.0)
        for i in range(3):
            f("n", u + 0.42 * (i - 1), o + 0.014, 1.42, 0.37, 0.010, 1.18, "MAT_FnPaper", 0.0)
            for j in range(8):
                f("n", u + 0.42 * (i - 1), o + 0.0195, 1.92 - 0.14 * j, 0.29, 0.004, 0.016, GREEND, 0.0)
    inventory_plate("n", 0, 0.10, 0.665, "CE-0810", 0.04)
    solid((3.2, 0.25, 1.95), (0, 0, 1.55))


@asset("CDE_Bust", "Bust d'enginyer fundador", "carrer", "cde", budget=10500)
def bust():
    """Enginyer amb casc, ulleres i bigoti, de bronze, sobre un pedestal Déco esglaonat; 3,2 m d'alt en total."""
    metal = "MAT_KcCdeBronze"
    tiers(((1.05, 1.05, 0.0, 0.17), (0.82, 0.82, 0.17, 0.34), (0.60, 0.60, 0.34, 0.50)), CON)
    # Fust: tres cossos encaixats amb arestes daurades
    box((0.72, 0.72, 1.45), (0, 0, 1.20), COND, 0.012, segs=1)
    box((0.86, 0.50, 1.33), (0, 0, 1.15), CON, 0.012, segs=1)
    box((0.50, 0.86, 1.33), (0, 0, 1.15), CON, 0.012, segs=1)
    for face in "snew":
        for u in (-0.19, 0.19):
            f(face, u, 0.432, 1.15, 0.022, 0.016, 1.29, GOLD, 0.0)
    tiers(((0.46, 0.46, 1.90, 1.98), (0.38, 0.38, 1.98, 2.08), (0.27, 0.25, 2.08, 2.20)), CON, 0.012)
    f("s", 0, 0.435, 1.52, 0.33, 0.02, 0.33, GREEN, 0.0)
    emblem_cde("s", 0, 0.443, 1.53, 0.125, GOLD, 0.02)
    f("s", 0, 0.62, 0.42, 1.10, 0.03, 0.13, GREEND, 0.0)
    words("s", 0, 0.633, 0.387, "AL INGENIERO FUNDADOR", 0.052, WHITE, 0.012)
    for j, t in enumerate(("LA PRESA", "NOS DIO", "LA LEY")):
        words("s", 0, 0.43, 1.12 - 0.13 * j, t, 0.050, GREEND, 0.012)
    inventory_plate("n", 0, 0.43, 1.45, "CE-0003", 0.045)
    # Escultura fosa d'una sola peça
    parts, head, n = [], [], 28

    def body_ring(z, rx, ry, cy=0.0, sq=0.80):
        out = []
        for i in range(n):
            c, s = cos(tau * i / n), sin(tau * i / n)
            out.append((rx * abs(c) ** sq * (1 if c > 0 else -1), cy + ry * abs(s) ** sq * (1 if s > 0 else -1), z))
        return out
    parts.append(loft([body_ring(*r) for r in ((0.0, 0.17, 0.14, 0.0, 1), (0.05, 0.21, 0.15, 0.0, 1), (0.15, 0.29, 0.165), (0.26, 0.335, 0.175), (0.35, 0.350, 0.168), (0.41, 0.325, 0.150), (0.455, 0.255, 0.135, 0.005), (0.49, 0.175, 0.125, 0.01), (0.53, 0.118, 0.118, 0.01), (0.66, 0.105, 0.108, 0.0))], "Tors", metal))
    for s in (-1, 1):
        parts.append(L.sphere(0.150, (s * 0.245, 0.005, 0.285), mat_name=metal, scale=(0.95, 1.10, 0.98), segments=18, rings=12))
        # Solapes i coll de la jaqueta, i, al cap, orelles, pòmuls, ulls i bigoti
        parts.append(tube([(s * 0.095, 0.09, 0.545), (s * 0.135, -0.03, 0.515), (s * 0.105, -0.135, 0.43), (s * 0.03, -0.185, 0.24)], 0.030, metal, 4, 8, 0.022))
        parts.append(L.box((0.10, 0.018, 0.15), (s * 0.125, -0.168, 0.345), (0.16, s * 0.42, 0), mat_name=metal, bevel=0.0))
        head.append(L.sphere(0.040, (s * 0.128, 0.015, 0.775), mat_name=metal, scale=(0.42, 0.75, 1.15), segments=10, rings=8))
        head.append(L.sphere(0.042, (s * 0.068, -0.108, 0.755), mat_name=metal, scale=(1.0, 0.65, 0.75), segments=10, rings=8))
        head.append(L.sphere(0.021, (s * 0.050, -0.128, 0.802), mat_name=metal, segments=10, rings=8))
        head.append(tube([(s * 0.004, -0.152, 0.728), (s * 0.045, -0.146, 0.718), (s * 0.088, -0.115, 0.700)], 0.020, metal, 3, 7, 0.009))
    head.append(L.sphere(0.142, (0, 0.0, 0.825), mat_name=metal, scale=(0.88, 1.04, 1.12), segments=18, rings=14))
    head.append(L.sphere(0.108, (0, -0.030, 0.725), mat_name=metal, scale=(0.94, 1.0, 0.98), segments=16, rings=12))
    head.append(L.sphere(0.042, (0, -0.112, 0.655), mat_name=metal, scale=(1.05, 0.8, 0.85), segments=10, rings=8))
    head.append(tube([(0, -0.135, 0.825), (0, -0.172, 0.770), (0, -0.176, 0.750), (0, -0.140, 0.738)], 0.017, metal, 3, 7, 0.022))
    head.append(tube([(-0.095, -0.100, 0.835), (-0.05, -0.138, 0.842), (0, -0.138, 0.834), (0.05, -0.138, 0.842), (0.095, -0.100, 0.835)], 0.016, metal, 3, 7))
    head.append(tube([(-0.032, -0.136, 0.690), (0, -0.142, 0.688), (0.032, -0.136, 0.690)], 0.012, metal, 2, 6))
    # Corbata, butxaca amb llapis i regle
    parts.append(tube([(0, -0.130, 0.475), (0, -0.168, 0.38), (0, -0.178, 0.22)], 0.026, metal, 3, 7, 0.036))
    parts.append(L.box((0.10, 0.025, 0.10), (0.20, -0.158, 0.235), (0.0, 0, 0.30), mat_name=metal, bevel=0.0))
    parts.append(tube([(0.18, -0.170, 0.25), (0.185, -0.165, 0.34)], 0.010, metal, 1, 6))
    # Casc: closca, visera i cresta
    shell_ = [(0.0, 0.158, 0.182), (0.05, 0.156, 0.178), (0.10, 0.135, 0.152), (0.135, 0.095, 0.107), (0.155, 0.04, 0.045)]
    head.append(loft([body_ring(0.868 + z, rx, ry, 0.0, 1.0) for z, rx, ry in shell_], "Casc", metal))
    head.append(loft([body_ring(0.858, 0.170, 0.205, -0.012, 1.0), body_ring(0.880, 0.170, 0.205, -0.012, 1.0)], "Visera", metal))
    head.append(tube([(0, -0.175, 0.90), (0, -0.140, 0.995), (0, 0, 1.03), (0, 0.140, 0.995), (0, 0.175, 0.90)], 0.018, metal, 4, 8))
    # El cap, una mica més gran que el natural i ben assentat damunt del coll
    grow = Matrix.Translation((0, -0.012, -0.161)) @ Matrix.Scale(1.17, 4)
    bpy.context.view_layer.update()
    for part in head:
        part.matrix_world = grow @ part.matrix_world
    bpy.context.view_layer.update()
    parts += head
    obj = fuse(parts, metal, 0.0095, 6400, 3)
    k = 1.12
    obj.location, obj.scale = (0, 0, 2.17), (k, k, k)
    add(obj)
    with group((0, -0.012 * k, 2.17 - 0.161 * k), scale=1.17 * k):
        for s in (-1, 1):
            ring(0.036, 0.0045, (s * 0.050, -0.153, 0.802), metal, (pi / 2, 0, s * 0.18), 18, 6)
            pipe([(s * 0.085, -0.146, 0.806), (s * 0.128, -0.05, 0.806), (s * 0.130, 0.02, 0.80)], 0.0045, metal, 0.03, 5, 2)
        pipe([(-0.015, -0.158, 0.806), (0.015, -0.158, 0.806)], 0.0045, metal, 0, 5, 1)
    for s in (-1, 1):
        flood((s * 0.68, -0.62, 0.34), pi - s * 0.72, -0.75, 0.55)
    anchor("light", (0, -1.0, 2.4))
    solid((2.1, 2.1, 0.17), (0, 0, 0.085))
    solid((1.64, 1.64, 0.17), (0, 0, 0.255))
    solid((1.2, 1.2, 0.16), (0, 0, 0.42))
    solid((0.88, 0.88, 1.6), (0, 0, 1.3))
    solid((0.75, 0.45, 1.15), (0, 0, 2.7))
