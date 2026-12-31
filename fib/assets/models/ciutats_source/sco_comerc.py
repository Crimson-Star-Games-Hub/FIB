"""Sindicat Comercial de l'Onyer: pavelló, taulells, subhasta i presència al carrer.

Diners que viatgen: fusta envernissada, verd fosc, llautó i lona de ratlles. Tot es
plega i es carrega al camió. L'interior dels casinos surt del kit de reserva (`RV_*`).
"""
from ciutats_parts import *  # noqa: F401,F403

WOOD, GREEN, CREAM, BAIZE = "MAT_KcVarnishedWood", "MAT_KcScoGreen", "MAT_KcScoCream", "MAT_KcBaizeGreen"
STRIPE_A, STRIPE_B = "MAT_KcScoStripeGreen", "MAT_KcScoStripeCream"


def striped(fn, stripes, nv, thick=0.012):
    """Lona de ratlles: `fn(u, v)` dona el punt; cada ratlla és una tira amb el seu color."""
    for i in range(stripes):
        a, b = i / stripes, (i + 1) / stripes
        sheet(lambda u, v, a=a, b=b: fn(a + (b - a) * u, v), 2, nv, thick, STRIPE_A if i % 2 == 0 else STRIPE_B)


def scallops(p0, p1, z, stripes, drop=0.28):
    """Serrell de mitges llunes entre dos punts (x, y)."""
    p0, p1 = Vector(p0), Vector(p1)
    for i in range(stripes):
        a, b = i / stripes, (i + 1) / stripes

        def fn(u, v, a=a, b=b):
            q = p0.lerp(p1, a + (b - a) * u)
            return (q.x, q.y, z - v * drop * (0.45 + 0.55 * sin(pi * u)))
        sheet(fn, 5, 2, 0.010, STRIPE_A if i % 2 == 0 else STRIPE_B)


def panelled(face, u, o, z0, w, h, n, mat=WOOD, field=GREEN):
    """Frontal de moble: plafons verds emmarcats amb rivet de llautó."""
    f(face, u, o - 0.02, z0 + h / 2, w, 0.04, h, mat, 0.004)
    step = w / n
    for i in range(n):
        c = u - w / 2 + step * (i + 0.5)
        f(face, c, o + 0.006, z0 + h / 2, step - 0.16, 0.016, h - 0.18, BRASS, 0.0)
        f(face, c, o + 0.014, z0 + h / 2, step - 0.20, 0.018, h - 0.22, field, 0.004)
    for t in (0.05, h - 0.05):
        f(face, u, o + 0.012, z0 + t, w + 0.02, 0.035, 0.05, mat, 0.006)


def crate(x, y, z, sx, sy, sz, yaw=0.0):
    """Caixa de mercaderia amb cantoneres de llautó."""
    with group((x, y, z), (0, 0, yaw)):
        box((sx, sy, sz), (0, 0, sz / 2), WOOD, 0.008)
        for t in (0.10, sz - 0.10):
            box((sx + 0.02, sy + 0.02, 0.05), (0, 0, t), "MAT_KcPlanks", 0.004)
        for a in (-1, 1):
            for b in (-1, 1):
                box((0.06, 0.06, sz + 0.012), (a * (sx / 2 - 0.02), b * (sy / 2 - 0.02), sz / 2), BRASS, 0.004)


@asset("SCO_Pabellon", "Pavelló plegable de lona", "edifici", "sindicat", budget=18500)
def pabellon():
    """Tenda de comerç de 6 × 5 m, alçada lliure de 2,5 m, oberta per davant i amb taulell als costats."""
    X, Y, H, top = 3.0, 2.5, 2.75, 4.3
    for x in (-X, 0, X):
        for y in (-Y, Y):
            if x == 0 and y == -Y:
                continue
            turn([(0, 0), (0.10, 0), (0.10, 0.06), (0.05, 0.10), (0.045, H - 0.1), (0.06, H - 0.08), (0.06, H), (0, H)], WOOD, (x, y, 0), segs=12)
            for z in (0.9, 1.9):
                ring(0.052, 0.010, (x, y, z), BRASS, a=14, b=5)
            solid((0.16, 0.16, H), (x, y, H / 2))
    for y in (-Y, Y):
        add(bar3((-X, y, H - 0.03), (X, y, H - 0.03), 0.07, 0.07, WOOD, 0.0))
    for x in (-X, X):
        add(bar3((x, -Y, H - 0.05), (x, Y, H - 0.05), 0.07, 0.07, WOOD, 0.0))
    add(bar3((-1.5, 0, top - 0.06), (1.5, 0, top - 0.06), 0.09, 0.09, WOOD, 0.0))
    for s in (-1, 1):
        add(bar3((s * X, -Y, H), (s * 1.5, 0, top - 0.06), 0.06, 0.06, WOOD, 0.0))
        add(bar3((s * X, Y, H), (s * 1.5, 0, top - 0.06), 0.06, 0.06, WOOD, 0.0))
        turn([(0.03, 0), (0.09, 0.08), (0.03, 0.20), (0.05, 0.26), (0, 0.42)], BRASS, (s * 1.5, 0, top - 0.02), segs=10)
        # Vessants llargs i curts, amb la caiguda natural de la lona
        striped(lambda u, v, s=s: ((-1.5 + 3 * u) * (1 - v) + (-3.12 + 6.24 * u) * v, s * 2.62 * v, top - (top - H + 0.02) * v - 0.16 * sin(pi * v)), 13, 5)
        striped(lambda u, v, s=s: (s * (1.5 * (1 - v) + 3.12 * v), (-2.62 + 5.24 * u) * v, top - (top - H + 0.02) * v - 0.12 * sin(pi * v)), 11, 5)
        scallops((-3.12, s * 2.62), (3.12, s * 2.62), H + 0.0, 13)
        scallops((s * 3.12, -2.62), (s * 3.12, 2.62), H + 0.0, 11)
    # Fons de lona i costats recollits
    sheet(lambda u, v: (-X + 2 * X * u, Y + 0.02 + 0.05 * sin(u * 34) * (0.3 + v), H - 0.05 - (H - 0.12) * v), 44, 2, 0.012, STRIPE_A)
    for s in (-1, 1):
        for y in (-Y + 0.12, Y - 0.12):
            sheet(lambda u, v, s=s, y=y: (s * (X - 0.02) + 0.11 * cos(tau * u) * (0.55 + 0.45 * abs(v - 0.55) * 2), y + 0.11 * sin(tau * u) * (0.55 + 0.45 * abs(v - 0.55) * 2), H - 0.06 - (H - 0.2) * v), 10, 6, 0.01, STRIPE_B)
            ring(0.075, 0.016, (s * (X - 0.02), y, H - 0.06 - (H - 0.2) * 0.55), BRASS, a=14, b=5)
        # Taulells laterals amb mercaderia
        with group((s * 2.35, 0.25, 0), (0, 0, s * -pi / 2)):
            panelled("s", 0, 0.32, 0.0, 3.0, 0.86, 4)
            box((3.0, 0.60, 0.80), (0, 0.0, 0.42), WOOD, 0.006)
            box((3.12, 0.76, 0.05), (0, 0, 0.90), WOOD, 0.012)
            box((2.9, 0.58, 0.012), (0, 0, 0.928), BAIZE, 0.0)
        solid((0.76, 3.12, 0.92), (s * 2.35, 0.25, 0.46))
    add(L.box((6.3, 5.2, 0.03), (0, 0, 0.0), mat_name="MAT_KcClothSand", bevel=0.0))
    crate(-2.35, -0.6, 0.93, 0.42, 0.32, 0.26, 0.2)
    crate(-2.35, 0.9, 0.93, 0.36, 0.30, 0.34, -0.1)
    for i in range(3):
        turn([(0, 0), (0.085, 0), (0.105, 0.10), (0.09, 0.22), (0.05, 0.27), (0.055, 0.31), (0, 0.31)], ("MAT_KcGlazeTurquoise", CREAM, BRASS)[i], (2.35, -0.5 + 0.38 * i, 0.93), segs=14)
    ball(0.11, (2.35, 1.1, 1.03), BRASS)
    crate(-1.6, 1.75, 0, 0.9, 0.7, 0.62, 0.1)
    crate(-1.65, 1.78, 0.62, 0.62, 0.5, 0.42, -0.25)
    crate(1.5, 1.8, 0, 0.8, 0.6, 0.7, -0.15)
    solid((0.95, 0.8, 1.0), (-1.6, 1.75, 0.5))
    solid((0.85, 0.65, 0.7), (1.5, 1.8, 0.35))
    f("s", 0, 2.60, H - 0.28, 2.3, 0.05, 0.42, GREEN, 0.01)
    f("s", 0, 2.61, H - 0.28, 2.36, 0.035, 0.48, BRASS, 0.01)
    text("ONYER", (0, -2.635, H - 0.38), 0.21, "MAT_KcGoldDirty", 0.02)
    emblem_sco("s", -0.93, 2.625, H - 0.28, 0.15)
    emblem_sco("s", 0.93, 2.625, H - 0.28, 0.15)
    pipe([(0, 0, top - 0.1), (0, 0, 2.95)], 0.012, BRASS, 0.0, 6)
    turn([(0, 0), (0.15, 0.04), (0.17, 0.18), (0.10, 0.30), (0, 0.32)], "MAT_LampWarm", (0, 0, 2.62), segs=12)
    turn([(0.19, 0.0), (0.06, 0.10), (0, 0.12)], BRASS, (0, 0, 2.90), segs=12)
    anchor("light", (0, 0, 2.5))
    anchor("sign", (0, -2.65, H - 0.28))
    anchor("npc", (0, 1.2, 0))


@asset("SCO_Cambio", "Taulell de canvi amb reixa", "interior", "sindicat", budget=9000)
def cambio():
    """Moble de 3 m per canviar moneda: finestreta amb reixa de llautó a cada banda."""
    panelled("s", 0, 0.36, 0.08, 3.0, 0.94, 4)
    box((2.98, 0.66, 0.98), (0, 0, 0.51), WOOD, 0.006)
    box((3.04, 0.74, 0.10), (0, 0, 0.05), "MAT_Charcoal", 0.006)
    box((3.16, 0.92, 0.055), (0, -0.04, 1.045), "MAT_KcMarbleWhite", 0.012)
    for x in (-1.5, -0.5, 0.5, 1.5):
        turn([(0, 0), (0.055, 0), (0.055, 0.05), (0.035, 0.09), (0.035, 1.10), (0.055, 1.14), (0.055, 1.20), (0, 1.20)], WOOD, (x, 0, 1.07), segs=10)
    box((3.2, 0.22, 0.12), (0, 0, 2.32), WOOD, 0.015)
    box((3.3, 0.30, 0.05), (0, 0, 2.40), WOOD, 0.012)
    box((3.22, 0.235, 0.02), (0, 0, 2.27), BRASS, 0.0)
    for i in range(3):
        c = -1.0 + i
        for k in range(1, 8):
            x = c - 0.465 + 0.93 * k / 8
            low = 1.42 if 2 <= k <= 6 else 1.09
            add(L.cylinder(0.009, 2.26 - low, (x, 0, (2.26 + low) / 2), mat_name=BRASS, segments=6))
        for z in (1.42, 1.80, 2.16):
            box((0.94, 0.022, 0.028), (c, 0, z), BRASS, 0.0)
        curve = [(c + 0.29 * cos(pi * j / 10), 0, 1.42 + 0.20 * sin(pi * j / 10)) for j in range(11)]
        add(tube(curve, 0.013, BRASS, 1, 6))
        box((0.52, 0.34, 0.02), (c, -0.12, 1.082), BRASS, 0.004)
    text("CAMBIO", (0, -0.118, 2.275), 0.085, "MAT_KcScoCream", 0.012)
    # Piles de monedes, balança petita i llibre
    for i, (x, y, n) in enumerate(((-1.25, 0.15, 6), (-1.17, 0.18, 4), (-1.21, 0.09, 8), (0.72, 0.16, 5), (0.80, 0.20, 9))):
        for k in range(n):
            cyl(0.026, 0.008, (x + 0.002 * (k % 3), y, 1.077 + 0.009 * k), "MAT_KcGoldDirty", segs=10)
    add(book_open(0.05, 0.17, 1.078))
    turn([(0, 0), (0.09, 0), (0.09, 0.02), (0.015, 0.05), (0.012, 0.36), (0, 0.38)], BRASS, (1.15, 0.17, 1.073), segs=12)
    add(bar3((0.97, 0.17, 1.41), (1.33, 0.17, 1.44), 0.012, 0.012, BRASS, 0.0))
    for x, z in ((0.97, 1.22), (1.33, 1.25)):
        for d in (-0.05, 0.05):
            add(bar3((x, 0.17, z + 0.19), (x + d, 0.17, z + 0.012), 0.004, 0.004, BRASS, 0.0))
        turn([(0, 0), (0.05, 0.008), (0.07, 0.025), (0.06, 0.02), (0, 0.006)], BRASS, (x, 0.17, z), segs=12)
    solid((3.16, 0.92, 1.07), (0, -0.04, 0.535))
    solid((3.2, 0.12, 1.35), (0, 0, 1.75))
    anchor("npc", (0, 0.85, 0), 0)
    anchor("light", (0, -0.4, 2.2))


def book_open(x, y, z):
    pts = [(-0.20, 0.0), (0.20, 0.0), (0.19, 0.018), (0.10, 0.032), (0.0, 0.012), (-0.10, 0.032), (-0.19, 0.018)]
    return loft([[(x + a, y + d, z + b) for a, b in pts] for d in (-0.14, 0.14)], "Llibre", CREAM)


@asset("SCO_CajaFuerte", "Caixa forta sobre carro", "carrer", "sindicat", True, budget=6000)
def caja_fuerte():
    """Caixa forta d'1,4 m sobre un carro de quatre rodes amb timó; la mou un tir o quatre homes."""
    box((1.25, 1.75, 0.10), (0, 0, 0.56), WOOD, 0.01)
    for s in (-1, 1):
        box((0.10, 1.9, 0.14), (s * 0.45, 0, 0.45), IRON, 0.01)
        for y in (-0.62, 0.62):
            wheel_spoked(s * 0.66, y, 0.36, 0.07)
    for y in (-0.62, 0.62):
        cyl(0.03, 1.36, (0, y, 0.36), IRON, (0, pi / 2, 0), 10)
        box((0.9, 0.07, 0.07), (0, y, 0.385), IRON, 0.0)
    pipe([(0, -0.60, 0.46), (0, -1.7, 0.42), (0, -2.05, 0.85)], 0.028, IRON, 0.12, 8)
    pipe([(-0.24, -2.05, 0.85), (0.24, -2.05, 0.85)], 0.024, BRASS, 0, 8)
    box((1.02, 0.92, 1.30), (0, 0.10, 1.26), GREEN, 0.035, segs=3)
    for z in (0.68, 1.84):
        box((1.08, 0.98, 0.07), (0, 0.10, z), GREEN, 0.02)
    box((0.86, 0.05, 1.04), (0, -0.375, 1.26), BRASS, 0.01)
    box((0.80, 0.07, 0.98), (0, -0.385, 1.26), GREEN, 0.02)
    for z in (0.92, 1.60):
        cyl(0.035, 0.18, (-0.45, -0.38, z), BRASS, segs=10)
    turn([(0, 0), (0.09, 0), (0.09, 0.02), (0.055, 0.03), (0.05, 0.06), (0, 0.065)], BRASS, (0.14, -0.42, 1.42), (pi / 2, 0, 0), 20)
    for i in range(3):
        a = tau * i / 3 + 0.4
        add(bar3((0.14, -0.475, 1.12), (0.14 + 0.15 * cos(a), -0.475, 1.12 + 0.15 * sin(a)), 0.022, 0.022, BRASS, 0.004))
        ball(0.026, (0.14 + 0.15 * cos(a), -0.475, 1.12 + 0.15 * sin(a)), BRASS, segs=8)
    cyl(0.03, 0.09, (0.14, -0.445, 1.12), BRASS, (pi / 2, 0, 0), 12)
    emblem_sco("s", -0.16, 0.42, 1.28, 0.16)
    for s in (-1, 1):
        for y in (-0.45, 0.62):
            pipe([(s * 0.60, y, 0.62), (s * 0.53, y, 1.86), (0, y, 1.89), (-s * 0.0, y, 1.89)], 0.018, "MAT_KcPlanksGrey", 0.08, 6)
        box((0.03, 0.40, 0.03), (s * 0.52, 0.10, 1.35), BRASS, 0.006)
    solid((1.4, 1.9, 1.95), (0, 0.05, 0.98))


def wheel_spoked(x, y, r, w, rim=IRON, wood=WOOD, n=10):
    """Roda de carro de fusta amb llanda de ferro."""
    rot = (0, pi / 2, 0)
    ring_prof = [(r, -w / 2), (r, w / 2), (r - 0.018, w / 2), (r - 0.018, -w / 2), (r, -w / 2)]
    turn(ring_prof, rim, (x, y, r), rot, 24)
    turn([(r - 0.016, -w * 0.45), (r - 0.016, w * 0.45), (r - 0.09, w * 0.45), (r - 0.09, -w * 0.45), (r - 0.016, -w * 0.45)], wood, (x, y, r), rot, 24)
    turn([(0, -w * 0.9), (r * 0.17, -w * 0.9), (r * 0.21, 0), (r * 0.17, w * 0.9), (0, w * 0.9)], wood, (x, y, r), rot, 12)
    cyl(r * 0.09, w * 2.2, (x, y, r), BRASS, rot, 10)
    for i in range(n):
        a = tau * i / n
        add(bar3((x, y + r * 0.15 * cos(a), r + r * 0.15 * sin(a)), (x, y + (r - 0.07) * cos(a), r + (r - 0.07) * sin(a)), w * 0.55, 0.035, wood, 0.0))


@asset("SCO_Bascula", "Bàscula de mercaderies", "carrer", "sindicat", True, budget=6000)
def bascula():
    """Bàscula de plataforma amb columna, esfera i contrapesos."""
    box((1.10, 1.30, 0.10), (0, -0.10, 0.05), GREEN, 0.012)
    box((0.98, 1.10, 0.05), (0, -0.16, 0.13), "MAT_KcPlanks", 0.006)
    for s in (-1, 1):
        box((0.05, 1.12, 0.07), (s * 0.50, -0.16, 0.135), BRASS, 0.004)
        cyl(0.05, 0.04, (s * 0.42, 0.42, 0.05), IRON, (0, pi / 2, 0), 12)
    turn([(0, 0), (0.17, 0), (0.17, 0.05), (0.10, 0.12), (0.075, 0.25), (0.075, 1.05), (0.12, 1.12), (0, 1.12)], GREEN, (0, 0.42, 0.10), segs=16)
    for z in (0.42, 1.02):
        ring(0.082, 0.012, (0, 0.42, z), BRASS, a=18, b=6)
    turn([(0, -0.07), (0.30, -0.07), (0.33, -0.05), (0.33, 0.07), (0.31, 0.09), (0.28, 0.09), (0.28, 0.07), (0, 0.07)], BRASS, (0, 0.42, 1.50), (pi / 2, 0, 0), 30)
    cyl(0.275, 0.01, (0, 0.345, 1.50), CREAM, (pi / 2, 0, 0), 30)
    for i in range(12):
        a = radians(-120 + 240 * i / 11) + pi / 2
        add(bar3((0.20 * cos(a), 0.337, 1.50 + 0.20 * sin(a)), (0.255 * cos(a), 0.337, 1.50 + 0.255 * sin(a)), 0.008, 0.006, "MAT_Charcoal", 0.0))
    add(bar3((0.03, 0.332, 1.47), (-0.13, 0.332, 1.66), 0.012, 0.006, "MAT_KcMetalRed", 0.0))
    ball(0.02, (0, 0.332, 1.50), BRASS, segs=8)
    emblem_sco("s", 0, -0.355, 0.86, 0.10)
    crate(-0.12, -0.15, 0.155, 0.62, 0.5, 0.42, 0.15)
    for i, r in enumerate((0.075, 0.06, 0.045)):
        turn([(0, 0), (r, 0), (r, r * 1.2), (r * 0.4, r * 1.35), (r * 0.35, r * 1.6), (r * 0.5, r * 1.9), (0, r * 2.0)], BRASS, (0.36, -0.45 + 0.19 * i, 0.155), segs=12)
    solid((1.10, 1.30, 0.16), (0, -0.10, 0.08))
    solid((0.68, 0.26, 1.85), (0, 0.42, 0.93))
    anchor("npc", (0.95, 0.3, 0), 0)


@asset("SCO_TarimaSubasta", "Tarima de subhasta", "carrer", "sindicat", budget=11000)
def tarima():
    """Escenari plegable de 5 × 3 m amb faristol, cortina i graons laterals; el terra és a 0,68 m."""
    h = 0.68
    for i in range(9):
        box((5.0, 0.325, 0.05), (0, -1.33 + 0.333 * i, h - 0.025), "MAT_KcPlanks", 0.004)
    for x in (-2.35, -0.8, 0.8, 2.35):
        for y in (-1.35, 0, 1.35):
            box((0.10, 0.10, h - 0.05), (x, y, (h - 0.05) / 2), WOOD, 0.006)
        box((0.08, 2.9, 0.10), (x, 0, h - 0.11), WOOD, 0.0)
    panelled("s", 0, 1.50, 0.04, 5.0, h - 0.06, 6)
    for s in (-1, 1):
        panelled("e" if s > 0 else "w", 0, 2.50, 0.04, 3.0, h - 0.06, 3)
    solid((5.0, 3.0, h), (0, 0, h / 2))
    for k in range(3):
        z = h - 0.17 * (k + 1)
        box((0.30, 1.0, 0.05), (2.68 + 0.30 * k, 0.75, z - 0.025), "MAT_KcPlanks", 0.004)
        solid((0.30, 1.0, z), (2.68 + 0.30 * k, 0.75, z / 2))
    for y in (0.27, 1.23):
        add(flat("s", [(2.52, 0.0), (3.44, 0.0), (3.44, 0.14), (2.52, 0.62)], -y - 0.02, -y + 0.02, WOOD, "Llimona"))
    # Marc del fons amb cortina i emblema
    for x in (-2.35, 2.35):
        turn([(0, 0), (0.09, 0), (0.09, 0.08), (0.05, 0.13), (0.05, 2.45), (0.08, 2.50), (0.08, 2.58), (0, 2.58)], WOOD, (x, 1.35, h), segs=12)
        turn([(0, 0), (0.05, 0.02), (0.10, 0.12), (0.05, 0.24), (0, 0.32)], BRASS, (x, 1.35, h + 2.58), segs=12)
    add(bar3((-2.35, 1.35, h + 2.42), (2.35, 1.35, h + 2.42), 0.09, 0.09, WOOD, 0.0))
    sheet(lambda u, v: (-2.28 + 4.56 * u, 1.36 + 0.055 * sin(u * 92) * (0.4 + 0.6 * v), h + 2.40 - 2.34 * v), 96, 3, 0.012, STRIPE_A)
    scallops((-2.35, 1.27), (2.35, 1.27), h + 2.47, 13, 0.34)
    emblem_sco("s", 0, -1.285, h + 1.55, 0.36, depth=0.05)
    for x in (-0.20, 0.20):
        add(bar3((x, 1.262, h + 1.80), (x, 1.32, h + 2.42), 0.014, 0.014, BRASS, 0.0))
    # Faristol del subhastador i peanya de la peça
    with group((-1.45, -0.55, h)):
        panelled("s", 0, 0.27, 0.0, 0.70, 1.02, 1)
        box((0.68, 0.50, 1.02), (0, 0, 0.51), WOOD, 0.008)
        box((0.84, 0.66, 0.05), (0, -0.01, 1.06), WOOD, 0.012, (radians(9), 0, 0))
        cyl(0.028, 0.13, (0.20, -0.05, 1.103), WOOD, (0, pi / 2, 0.4), 10)
        cyl(0.010, 0.22, (0.165, -0.13, 1.088), WOOD, (0, pi / 2, 0.4 + pi / 2), 8)
    solid((0.84, 0.66, 1.1), (-1.45, -0.55, h + 0.55))
    turn([(0, 0), (0.34, 0), (0.34, 0.08), (0.28, 0.12), (0.26, 0.62), (0.32, 0.68), (0.32, 0.74), (0, 0.74)], WOOD, (1.15, -0.35, h), segs=8, angle=20)
    cyl(0.29, 0.02, (1.15, -0.35, h + 0.745), BAIZE, segs=20)
    turn([(0, 0), (0.09, 0), (0.05, 0.04), (0.14, 0.16), (0.16, 0.28), (0.07, 0.42), (0.09, 0.50), (0, 0.50)], "MAT_KcGoldDirty", (1.15, -0.35, h + 0.755), segs=16)
    solid((0.64, 0.64, 1.2), (1.15, -0.35, h + 0.6))
    solid((4.8, 0.2, 2.6), (0, 1.38, h + 1.3))
    for s in (-1, 1):
        turn([(0, 0), (0.05, 0.02), (0.075, 0.10), (0.05, 0.18), (0, 0.20)], "MAT_LampWarm", (s * 2.2, -1.38, h + 0.02), segs=10)
        turn([(0.09, 0), (0.09, 0.02), (0.085, 0.02), (0, 0.02)], BRASS, (s * 2.2, -1.38, h), segs=12)
        anchor("light", (s * 2.2, -1.5, h + 0.4))
    anchor("npc", (-1.45, 0.1, h), 0)


@asset("SCO_Cotizaciones", "Tauler de cotitzacions", "carrer", "sindicat", budget=9000)
def cotizaciones():
    """Pissarra de 3,2 m amb pals: mercaderies i preus en vaines. Els números són peces que es canvien."""
    for s in (-1, 1):
        turn([(0, 0), (0.12, 0), (0.12, 0.10), (0.06, 0.16), (0.055, 3.05), (0.09, 3.10), (0, 3.12)], WOOD, (s * 1.62, 0, 0), segs=12)
        ball(0.085, (s * 1.62, 0, 3.19), BRASS)
        for y in (-0.45, 0.45):
            add(bar3((s * 1.62, y, 0.03), (s * 1.62, 0, 0.75), 0.05, 0.05, WOOD, 0.0))
    box((3.16, 0.09, 1.90), (0, 0, 1.75), WOOD, 0.012)
    box((3.0, 0.03, 1.74), (0, -0.045, 1.75), "MAT_KcScoGreen", 0.0)
    box((3.4, 0.24, 0.07), (0, 0, 2.76), WOOD, 0.015)
    box((3.2, 0.12, 0.30), (0, 0, 2.93), GREEN, 0.012)
    text("COTIZACIONES", (0, -0.066, 2.87), 0.15, "MAT_KcScoCream", 0.014)
    rows = (("AGUA", "014"), ("TRIGO", "022"), ("SAL", "009"), ("COBRE", "061"), ("MEDICINA", "180"), ("NUCLEO", "940"))
    for i, (name, price) in enumerate(rows):
        z = 2.42 - 0.27 * i
        text(name, (-1.36, -0.063, z), 0.115, "MAT_KcScoCream", 0.008, align="LEFT", res=1)
        for k, digit in enumerate(price):
            x = 0.62 + 0.24 * k
            box((0.20, 0.02, 0.225), (x, -0.066, z + 0.055), CREAM, 0.004)
            text(digit, (x, -0.079, z), 0.125, "MAT_Charcoal", 0.006, res=1)
            cyl(0.008, 0.03, (x, -0.075, z + 0.152), BRASS, (pi / 2, 0, 0), 6)
        box((2.9, 0.008, 0.010), (0, -0.062, z - 0.05), BRASS, 0.0)
        # Agulla de puja o baixa
        up = i % 3 != 1
        c = z + 0.05
        tri = [(1.36, c - 0.05), (1.46, c - 0.05), (1.41, c + 0.06)] if up else [(1.36, c + 0.05), (1.41, c - 0.06), (1.46, c + 0.05)]
        add(flat("s", tri, 0.055, 0.072, "MAT_KcSignalGreen" if up else "MAT_KcMetalRed", "Fletxa"))
    box((3.0, 0.14, 0.04), (0, -0.09, 0.84), WOOD, 0.006)
    box((3.1, 0.05, 1.7), (0, 0.055, 1.75), "MAT_KcPlanks", 0.004)
    for x in (-0.9, 0.9):
        box((0.12, 0.05, 1.8), (x, 0.10, 1.75), WOOD, 0.006)
    solid((3.4, 0.24, 2.35), (0, 0, 1.95))
    for s in (-1, 1):
        solid((0.24, 0.9, 0.8), (s * 1.62, 0, 0.4))
        pipe([(s * 0.9, -0.05, 3.07), (s * 0.9, -0.10, 3.25), (s * 0.9, -0.45, 3.22)], 0.012, BRASS, 0.08, 6)
        turn([(0.10, 0.0), (0.04, 0.09), (0, 0.10)], BRASS, (s * 0.9, -0.45, 3.13), segs=10)
        ball(0.045, (s * 0.9, -0.45, 3.135), "MAT_LampWarm", segs=8)
        anchor("light", (s * 0.9, -0.45, 3.0))
    anchor("sign", (0, -0.1, 1.75))
    anchor("npc", (0.4, -0.9, 0), 180)
