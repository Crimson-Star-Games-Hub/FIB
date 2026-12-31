"""Sindicat Comercial de l'Onyer: bandera, marquesina, guàrdia, fanal, camió i gavarra."""
from sco_comerc import *  # noqa: F401,F403
from sco_comerc import BAIZE, CREAM, GREEN, STRIPE_A, STRIPE_B, WOOD, crate, panelled, scallops, striped  # noqa: F401
from veh_parts import *  # noqa: F401,F403


@asset("SCO_Bandera", "Bandera i estendard del Sindicat", "carrer", "sindicat", True, budget=5000)
def bandera():
    """Pal de 5 m amb peu de fusta i llautó, bandera de dos colors i estendard penjat."""
    turn([(0, 0), (0.42, 0), (0.42, 0.12), (0.34, 0.18), (0.30, 0.42), (0.18, 0.50), (0, 0.50)], WOOD, segs=8, angle=20)
    turn([(0.31, 0), (0.33, 0.03), (0.31, 0.06)], BRASS, (0, 0, 0.36), segs=8, angle=20)
    pole_flag(0, 0, 0.45, 4.6, 1.9, 1.2, STRIPE_A, BRASS, 0.045, 0.0, 3)
    add(bar3((-0.42, -0.045, 3.02), (0.42, -0.045, 3.02), 0.03, 0.03, BRASS, 0.0))
    banner("s", 0, 0.01, 3.0, 0.72, 1.7, STRIPE_A, 2, 0.05, 1, rod=None)
    sheet(lambda a, b: (-0.36 + 0.10 * a, -0.075 - 0.05 * b * (0.6 + 0.4 * sin(1.5)), 3.0 - 1.45 * b), 2, 6, 0.014, STRIPE_B)
    sheet(lambda a, b: (0.26 + 0.10 * a, -0.075 - 0.05 * b * (0.6 + 0.4 * sin(1.5)), 3.0 - 1.45 * b), 2, 6, 0.014, STRIPE_B)
    emblem_sco("s", 0, 0.085, 2.30, 0.21, depth=0.05)
    solid((0.7, 0.7, 0.5), (0, 0, 0.25))


@asset("SCO_MarquesinaCasino", "Marquesina de casino", "modul", "sindicat", budget=15000)
def marquesina():
    """Es posa davant de qualsevol portal: 5 m d'ample, vola 2,6 m; la paret de l'edifici és a y = 0."""
    d, z = 2.6, 3.3
    for s in (-1, 1):
        turn([(0, 0), (0.17, 0), (0.17, 0.10), (0.10, 0.16), (0.07, 0.30), (0.07, z - 0.35), (0.12, z - 0.22), (0.12, z - 0.15), (0, z - 0.15)], BRASS, (s * 2.2, -d + 0.3, 0), segs=16)
        solid((0.24, 0.24, z), (s * 2.2, -d + 0.3, z / 2))
        f("s", s * 2.2, 0.08, z / 2, 0.36, 0.16, z, WOOD, 0.012)
        f("s", s * 2.2, 0.165, z / 2, 0.20, 0.02, z - 0.5, GREEN, 0.0)
    # Cos esglaonat amb cantells corbs
    out = [(-2.6, -0.0), (-2.6, -d + 0.7)] + [(-1.9 - 0.7 * cos(pi / 2 * i / 6), -d + 0.7 - 0.7 * sin(pi / 2 * i / 6)) for i in range(1, 7)]
    out += [(-a, b) for a, b in reversed(out)]
    out = [(a, b) for a, b in out]

    def tier(z0, z1, k, mat):
        rows = [[(a * k, b * (k if b < 0 else 1), zz) for a, b in out] for zz in (z0, z1)]
        obj = add(loft(rows, "Marquesina", mat))
        L._shade(obj, 35.0)
    tier(z - 0.16, z - 0.10, 1.01, BRASS)
    tier(z - 0.10, z + 0.34, 1.0, GREEN)
    tier(z + 0.34, z + 0.40, 1.02, BRASS)
    tier(z + 0.40, z + 0.62, 0.90, CREAM)
    tier(z + 0.62, z + 0.67, 0.92, BRASS)
    tier(z + 0.67, z + 0.84, 0.78, GREEN)
    # Bombetes al voltant i al sostre
    n = 0
    edge = [Vector((a, b)) for a, b in out]
    for p, q in zip(edge, edge[1:]):
        k = max(1, round((q - p).length / 0.24))
        for i in range(k):
            m = p.lerp(q, (i + 0.5) / k)
            if m.y < -0.05:
                ball(0.034, (m.x * 1.012, m.y * 1.012, z + 0.27), "MAT_LampWarm", segs=6)
                n += 1
    for i in range(6):
        for k in range(3):
            ball(0.05, (-1.9 + 0.76 * i, -0.5 - 0.75 * k, z - 0.17), "MAT_LampWarm", segs=6)
    text("CASINO", (0, -d - 0.012, z - 0.04), 0.24, "MAT_LampWarm", 0.04)
    # Coronament amb emblema i raigs
    f("s", 0, 1.1, z + 1.42, 0.16, 0.16, 1.2, WOOD, 0.0)
    for i in range(9):
        a = radians(18 + 18 * i)
        add(bar3((0.45 * cos(a), -1.22, z + 1.35 + 0.45 * sin(a)), ((1.05 + 0.18 * (i % 2)) * cos(a), -1.2, z + 1.35 + (1.05 + 0.18 * (i % 2)) * sin(a)), 0.06, 0.04, BRASS, 0.0))
    f("s", 0, 1.2, z + 0.98, 2.2, 0.10, 0.30, GREEN, 0.02)
    emblem_sco("s", 0, 1.20, z + 1.35, 0.52, depth=0.05)
    for s in (-1, 1):
        add(bar3((s * 1.9, -1.9, z + 0.66), (s * 1.9, 0.0, z + 1.75), 0.03, 0.03, BRASS, 0.0))
        f("s", s * 1.9, 0.02, z + 1.75, 0.16, 0.05, 0.16, BRASS, 0.01)
    # Catifa i cordons
    add(L.box((1.9, 3.4, 0.03), (0, -1.75, 0.012), mat_name="MAT_KcClothRed", bevel=0.0))
    for s in (-1, 1):
        add(L.box((0.06, 3.4, 0.034), (s * 0.90, -1.75, 0.014), mat_name="MAT_KcGoldDirty", bevel=0.0))
        for y in (-2.3 - 0.75, -1.0):
            turn([(0, 0), (0.14, 0), (0.14, 0.02), (0.03, 0.05), (0.022, 0.90), (0.05, 0.94), (0.03, 1.0), (0, 1.01)], BRASS, (s * 1.12, y, 0), segs=12)
        cable((s * 1.12, -3.05, 0.90), (s * 1.12, -1.0, 0.90), 0.22, 0.024, "MAT_KcClothRed", 12)
        solid((0.12, 2.2, 1.0), (s * 1.12, -2.03, 0.5))
    solid((5.2, d, 0.55), (0, -d / 2, z + 0.12))
    anchor("light", (0, -1.4, z - 0.4))
    anchor("light", (0, -d - 0.5, z))
    anchor("sign", (0, -d, z + 0.1))
    anchor("npc", (1.6, -1.6, 0), 0)


@asset("SCO_Garita", "Caseta de guàrdia", "carrer", "sindicat", budget=8000)
def garita():
    """Garita de fusta d'1,3 m amb teuladet vuitavat; oberta per davant, hi cap un guàrdia dret."""
    w = 0.65
    box((1.42, 1.42, 0.12), (0, 0, 0.06), "MAT_KcPlanks", 0.01)
    for face in "new":
        panelled(face, 0, w, 0.12, 1.24, 1.0, 2)
        f(face, 0, w - 0.03, 1.69, 1.24, 0.03, 1.20, WOOD, 0.0) if face == "n" else None
        if face != "n":
            f(face, 0, w - 0.03, 2.12, 1.24, 0.05, 0.10, WOOD, 0.0)
            f(face, 0, w - 0.03, 1.16, 1.24, 0.12, 0.05, WOOD, 0.008)
            f(face, 0, w - 0.035, 1.64, 1.16, 0.012, 0.92, GLASS, 0.0)
            f(face, 0, w - 0.03, 1.64, 0.04, 0.045, 0.92, WOOD, 0.0)
    for x in (-w, w):
        for y in (-w, w):
            box((0.10, 0.10, 2.16), (x * 0.97, y * 0.97, 1.20), WOOD, 0.012)
            box((0.12, 0.12, 0.05), (x * 0.97, y * 0.97, 1.18), BRASS, 0.004)
    curve = arch_panel("s", 0, 0.12, 1.16, 2.12, 1.86, "carpanell", w - 0.06, w - 0.02, WOOD, inner=1.12)
    arch_band("s", curve, w - 0.02, 0.04, 0.02, BRASS)
    box((1.50, 1.50, 0.10), (0, 0, 2.32), WOOD, 0.015)
    # Lona de ratlles en vuit faldons
    r0, r1 = 1.10, 0.10
    for i in range(8):
        a0, a1 = tau * i / 8 + pi / 8, tau * (i + 1) / 8 + pi / 8

        def fn(u, v, a0=a0, a1=a1):
            r = r0 + (r1 - r0) * v
            p = Vector((r * cos(a0), r * sin(a0), 0)).lerp(Vector((r * cos(a1), r * sin(a1), 0)), u)
            return (p.x, p.y, 2.40 + 0.95 * v ** 1.35)
        sheet(fn, 3, 6, 0.012, STRIPE_A if i % 2 else STRIPE_B)
        p0, p1 = (r0 * cos(a0), r0 * sin(a0)), (r0 * cos(a1), r0 * sin(a1))
        a, b = Vector(p0), Vector(p1)
        sheet(lambda u, v, a=a, b=b: (a.lerp(b, u).x, a.lerp(b, u).y, 2.405 - 0.22 * v * (0.6 + 0.4 * sin(pi * ((u * 2) % 1.0001)))), 8, 2, 0.010, STRIPE_B if i % 2 else STRIPE_A)
    for i in range(4):
        a = tau * i / 4 + pi / 4
        add(bar3((0.6 * cos(a), 0.6 * sin(a), 2.36), (1.06 * cos(a), 1.06 * sin(a), 2.385), 0.03, 0.03, WOOD, 0.0))
    turn([(0.12, 0), (0.13, 0.05), (0.04, 0.12), (0.10, 0.24), (0.03, 0.36), (0, 0.52)], BRASS, (0, 0, 3.32), segs=12)
    emblem_sco("s", 0, w + 0.03, 2.33, 0.085, depth=0.015)
    turn([(0, 0), (0.06, 0.02), (0.08, 0.10), (0.05, 0.16), (0, 0.17)], "MAT_LampWarm", (0, 0, 2.10), segs=10)
    box((1.0, 0.30, 0.04), (0, 0.44, 0.62), WOOD, 0.006)
    solid((1.42, 1.42, 0.12), (0, 0, 0.06))
    solid((1.30, 0.10, 2.2), (0, 0.62, 1.2))
    for s in (-1, 1):
        solid((0.10, 1.30, 2.2), (s * 0.62, 0, 1.2))
    solid((1.5, 1.5, 0.9), (0, 0, 2.75))
    anchor("light", (0, 0, 2.0))
    anchor("npc", (0, -0.1, 0.12), 0)


@asset("SCO_Farol", "Fanal de llautó", "carrer", "sindicat", True, budget=4000)
def farol():
    """Fanal de 3,4 m amb dos braços i ratlles verdes al peu; el desmunten en dos trams."""
    turn([(0, 0), (0.26, 0), (0.26, 0.10), (0.19, 0.16), (0.17, 0.55), (0.10, 0.66), (0, 0.66)], GREEN, segs=8, angle=20)
    turn([(0.10, 0), (0.12, 0.05), (0.055, 0.12), (0.045, 0.75), (0.07, 0.80), (0.07, 0.88), (0.045, 0.92), (0.04, 2.0), (0.07, 2.06), (0, 2.10)], BRASS, (0, 0, 0.64), segs=14)
    emblem_sco("s", 0, 0.158, 0.35, 0.10, depth=0.014)
    for s in (-1, 1):
        pts = [(s * 0.03, 0, 2.45), (s * 0.30, 0, 2.38), (s * 0.55, 0, 2.55), (s * 0.55, 0, 2.86)]
        pipe(pts, 0.018, BRASS, 0.16, 8)
        volute("s", s * 0.20, -0.018, 2.56, 0.15, -s, BRASS, depth=0.036)
    for x, z in ((-0.55, 2.86), (0.55, 2.86), (0, 2.725)):
        turn([(0, 0), (0.05, 0), (0.09, 0.05), (0.0, 0.05)], BRASS, (x, 0, z), segs=8, angle=20)
        turn([(0.075, 0.05), (0.125, 0.38), (0, 0.38), (0, 0.05)], "MAT_LampWarm", (x, 0, z), segs=8, angle=20)
        turn([(0.155, 0.38), (0.155, 0.41), (0.07, 0.50), (0.03, 0.54), (0.045, 0.59), (0, 0.65)], BRASS, (x, 0, z), segs=8, angle=20)
        for i in range(8):
            a = tau * i / 8
            add(bar3((x + 0.078 * cos(a), 0.078 * sin(a), z + 0.05), (x + 0.130 * cos(a), 0.130 * sin(a), z + 0.38), 0.012, 0.012, BRASS, 0.0))
        anchor("light", (x, 0, z + 0.2))
    solid((0.46, 0.46, 0.66), (0, 0, 0.33))
    solid((0.16, 0.16, 2.1), (0, 0, 1.7))


@asset("SCO_CamionCaravana", "Camió de caravana", "vehicle", "sindicat", True, budget=17500)
def camion():
    """Camió de sis rodes amb caixa de fusta que s'obre en botiga pel costat dret (+X); 7,4 m."""
    h = Hull(1.60, 0.03)
    paint = GREEN
    h.shell([(-3.80, 0.92, 0.74, 2.30, 0.16, 0.08, 0.20), (-3.76, 1.01, 0.68, 2.42, 0.16, 0.08, 0.21), (-3.62, 1.06, 0.64, 2.52, 0.16, 0.08, 0.20, 0.03), (-3.35, 1.08, 0.64, 2.60, 0.16, 0.08, 0.05, 0.05),
             (-2.25, 1.08, 0.64, 2.60, 0.16, 0.08, 0, 0.05), (-2.14, 1.05, 0.68, 2.54, 0.16, 0.08)], paint)
    h.hollow([(-3.52, 1.10), (-3.36, 2.36), (-2.30, 2.42), (-2.30, 1.10)], 0.93)
    h.arch(-2.95, 0.46, 0.55, 1.08)

    def yy(z):
        return -3.80 + 0.20 * (z - 0.74) / 1.56 - 0.002
    for s in (-1, 1):
        h.pane([(s * 0.03, yy(1.56), 1.56), (s * 0.84, yy(1.56), 1.56), (s * 0.79, yy(2.14), 2.14), (s * 0.03, yy(2.14), 2.14)], (0, -1, 0.1), False, depth=0.30)
        h.side(s, 1.08, [(-3.42, 1.66), (-2.52, 1.66), (-2.52, 2.26), (-3.30, 2.26)], False)
        h.seam(s, 1.08, [(-3.5, 1.05), (-3.5, 1.60), (-3.38, 2.38), (-2.42, 2.38), (-2.42, 0.80)])
    h.tools.append(L.box((1.30, 0.12, 0.34), (0, -3.77, 1.16), mat_name=INSIDE, bevel=0.0))
    h.finish(None, [])
    for i in range(6):
        box((1.28, 0.025, 0.022), (0, -3.736 + i * 0.005, 1.03 + i * 0.052), BRASS, 0.003)
    emblem_sco("s", 0, 3.70, 1.46, 0.12, depth=0.045)
    for s in (-1, 1):
        lamp(s * 0.80, -3.775, 1.08, 0.115, "MAT_CarLens", BRASS)
        lip(s * 1.075, -2.95, 0.46, 0.55, paint, 10, 176)
        box((0.32, 0.42, 0.04), (s * 0.80, -2.28, 0.66), IRON, 0.006)
        pipe([(s * 1.05, -3.48, 2.2), (s * 1.24, -3.60, 2.2), (s * 1.24, -3.60, 1.65), (s * 1.06, -3.49, 1.60)], 0.012, BRASS, 0.05, 6)
        box((0.16, 0.045, 0.34), (s * 1.24, -3.60, 1.93), INSIDE, 0.018)
        wheel(s * 0.93, -2.95, 0.46, 0.24, mat=paint)
        for y in (1.35, 2.42):
            wheel(s * 0.93, y, 0.46, 0.24, mat=paint, twin=True)
        box((0.09, 7.0, 0.20), (s * 0.42, -0.10, 0.74), IRON, 0.008)
        box((0.70, 0.02, 0.50), (s * 0.80, 3.05, 0.62), TYRE, 0.003)
        cyl(0.05, 0.85, (s * 1.10, -2.12, 2.35), BRASS, segs=10)
        cyl(0.26, 1.10, (s * 0.72, -0.60, 0.62), GREEN, (pi / 2, 0, 0), 16, 0.02)
        for y in (-0.95, -0.25):
            ring(0.265, 0.014, (s * 0.72, y, 0.62), BRASS, (pi / 2, 0, 0), 18, 5)
    bumper(-3.90, 1.04, 0.62, BRASS, 0.12, 0.30)
    for x in (-0.42, 0.42):
        box((0.09, 0.45, 0.10), (x, -3.66, 0.66), IRON, 0)
        seat(x * 1.07, -2.70, 1.22)
        box((0.44, 0.40, 0.16), (x * 1.07, -2.70, 1.12), INSIDE, 0.01)
    for y in (-2.95, 1.35, 2.42):
        cyl(0.055, 1.7, (0, y, 0.46), IRON, (0, pi / 2, 0), 10)
        box((0.95, 0.10, 0.24), (0, y, 0.60), IRON, 0.01)
    box((1.8, 0.24, 0.26), (0, -3.42, 1.36), INSIDE, 0.05, segs=2)
    wheelhouse(-0.45, -3.14, 1.64, 0.23)
    # Caixa de fusta: terra, tres parets i costat dret obert en botiga
    z0, z1, y0, y1, w = 0.92, 3.10, -1.95, 3.15, 1.14
    ym, yl = (y0 + y1) / 2, y1 - y0
    box((2 * w, yl, 0.10), (0, ym, z0 + 0.02), WOOD, 0.008)
    f("w", ym, w - 0.02, (z0 + z1) / 2, yl, 0.05, z1 - z0, WOOD, 0.0)
    for face in ("n", "s"):
        f(face, 0, (y1 if face == "n" else -y0) - 0.025, (z0 + z1) / 2, 2 * w - 0.06, 0.05, z1 - z0, WOOD, 0.0)
    for i in range(5):
        c = y0 + yl * (i + 0.5) / 5
        f("w", c, w + 0.012, (z0 + z1) / 2, yl / 5 - 0.18, 0.02, z1 - z0 - 0.34, GREEN, 0.004)
    f("w", ym, w + 0.03, 2.10, 2.9, 0.014, 0.50, CREAM, 0.004)
    side_text("SINDICATO", -1, w + 0.040, ym, 2.12, 0.18, GREEN)
    side_text("DEL ONYER", -1, w + 0.040, ym, 1.92, 0.13, "MAT_KcGoldDirty")
    panelled("n", 0, y1 + 0.02, z0 + 0.10, 2.1, 1.9, 2)
    for s in (-1, 1):
        for y in (y0, y1):
            box((0.10, 0.10, z1 - z0 + 0.06), (s * (w - 0.02), y, (z0 + z1) / 2), BRASS, 0.012)
        box((0.24, 0.05, 0.10), (s * 0.82, y1 + 0.01, 0.83), "MAT_CarTail", 0.012)
    # Sostre corb amb lona
    prof = [(w * 1.03 * cos(pi * i / 10), 0.34 * sin(pi * i / 10)) for i in range(11)]
    add(loft([[(a, y, z1 + b) for a, b in prof] for y in (y0 - 0.05, y1 + 0.05)], "Sostre", STRIPE_B))
    for y in (y0 + 0.5, ym - 0.55, ym + 0.55, y1 - 0.5):
        add(tube([(a * 1.01, y, z1 + b * 1.03) for a, b in prof], 0.022, BRASS, 1, 6))
    # Botiga: taulell abatut, prestatges i tendal
    f("e", ym, w + 0.22, z0 + 0.30, yl - 0.3, 0.52, 0.05, WOOD, 0.008)
    f("e", ym, w - 0.02, z0 + 0.17, yl - 0.1, 0.05, 0.30, WOOD, 0.0)
    for y in (y0 + 0.5, y1 - 0.5):
        add(bar3((w - 0.02, y, z0 + 0.05), (w + 0.42, y, z0 + 0.28), 0.03, 0.03, BRASS, 0.0))
    f("e", ym, w - 0.03, z1 - 0.12, yl - 0.1, 0.05, 0.24, WOOD, 0.0)
    for k, z in enumerate((1.55, 2.05, 2.55)):
        box((0.36, yl - 0.2, 0.03), (-0.90, ym, z), WOOD, 0.004)
        rng = Random(k + 5)
        y = y0 + 0.35
        while y < y1 - 0.4:
            kind, s = rng.randrange(4), rng.uniform(0.8, 1.2)
            if kind == 0:
                box((0.24, 0.26 * s, 0.20 * s), (-0.90, y, z + 0.015 + 0.10 * s), ("MAT_KcPlanks", CREAM, GREEN)[rng.randrange(3)], 0.008)
            elif kind == 1:
                turn([(0, 0), (0.07, 0), (0.09, 0.10), (0.05, 0.22), (0.03, 0.25), (0.035, 0.30), (0, 0.30)], ("MAT_KcGlazeTurquoise", BRASS, "MAT_RoofTile")[rng.randrange(3)], (-0.90, y, z + 0.015), segs=10)
            elif kind == 2:
                for q in range(3):
                    cyl(0.055, 0.42, (-0.90, y - 0.07 + 0.07 * q, z + 0.07 + (0.09 if q == 1 else 0)), ("MAT_KcClothRed", STRIPE_A, STRIPE_B)[q], (0, pi / 2, 0), 10)
            else:
                cyl(0.08, 0.17, (-0.90, y, z + 0.10), BRASS, segs=12)
            y += rng.uniform(0.38, 0.55)
    striped(lambda u, v: (w + 0.02 + 1.35 * v, y0 + 0.1 + (yl - 0.2) * u, z1 - 0.02 - 0.42 * v - 0.05 * sin(pi * v)), 13, 5)
    scallops((w + 1.37, y0 + 0.1), (w + 1.37, y1 - 0.1), z1 - 0.44, 13, 0.24)
    for y in (y0 + 0.15, y1 - 0.15):
        add(bar3((w, y, z1 - 0.85), (w + 1.35, y, z1 - 0.46), 0.028, 0.028, BRASS, 0.0))
    for y in (ym - 1.3, ym + 1.3):
        turn([(0, 0), (0.05, 0.02), (0.07, 0.09), (0.04, 0.15), (0, 0.16)], "MAT_LampWarm", (w + 0.15, y, z1 - 0.38), segs=8)
        add(bar3((w - 0.02, y, z1 - 0.18), (w + 0.15, y, z1 - 0.21), 0.02, 0.02, BRASS, 0.0))
        anchor("light", (w + 0.6, y, z1 - 0.6))
    solid((2.16, 1.75, 1.95), (0, -2.97, 1.60))
    solid((2.28, yl, 2.5), (0, ym, 2.15))
    solid((2.1, 6.9, 0.92), (0, -0.2, 0.46))
    solid((0.5, yl - 0.3, 0.35), (w + 0.22, ym, z0 + 0.15))
    anchor("npc", (w + 1.0, ym, 0), 90)


@asset("SCO_Gabarra", "Gavarra de mercaderies", "vehicle", "sindicat", budget=15000)
def gabarra():
    """Barcassa de 13 × 4,2 m; z = 0 és el fons. La línia de flotació és a 0,55 m i la coberta a 1,10 m."""
    H = 1.10
    stations = [(-6.5, 0.55, 0.75), (-6.1, 1.25, 0.42), (-5.3, 1.80, 0.12), (-4.2, 2.05, 0.0), (0, 2.10, 0.0), (4.6, 2.08, 0.0), (5.8, 1.95, 0.18), (6.4, 1.75, 0.50)]
    rows, rail_ = [], []
    for y, w, zb in stations:
        rows.append([(-w, y, H), (-w * 0.98, y, zb + (H - zb) * 0.45), (-w * 0.80, y, zb), (w * 0.80, y, zb), (w * 0.98, y, zb + (H - zb) * 0.45), (w, y, H)])
        rail_.append((w, y))
    hull = add(loft(rows, "Buc", GREEN))
    L._shade(hull, 30.0)
    for s in (-1, 1):
        for z, r, mat in ((H + 0.02, 0.075, WOOD), (0.72, 0.045, BRASS)):
            add(tube([(s * (w + 0.02) * (1.0 if z > 1 else 0.985), y, z) for w, y in rail_], r, mat, 1, 8))
        # Amurada
        obj = loft([[(s * w, y, H), (s * (w - 0.06), y, H), (s * (w - 0.06), y, H + 0.36), (s * w, y, H + 0.36)] for w, y in rail_], "Amurada", GREEN)
        L._shade(add(obj), 30.0)
        add(tube([(s * (w - 0.03), y, H + 0.38) for w, y in rail_], 0.05, WOOD, 1, 8))
        for i in range(5):
            y = -3.8 + 2.1 * i
            with group((s * 2.20, y, 0.62)):
                turn([(0.13, -0.10), (0.26, -0.08), (0.28, 0.0), (0.26, 0.08), (0.13, 0.10), (0.13, -0.10)], "MAT_Rubber", rot=(0, pi / 2, 0), segs=16)
                pipe([(-s * 0.02, 0, 0.25), (-s * 0.14, 0, 0.80)], 0.012, "MAT_KcPlanksGrey", 0, 6)
        solid((0.14, 11.6, 1.5), (s * 2.02, 0.4, 0.75))
    n = 24
    for i in range(n):
        y = -5.9 + 12.0 * (i + 0.5) / n
        w = next((w0 + (w1 - w0) * (y - y0) / (y1 - y0) for (y0, w0, _), (y1, w1, _) in zip(stations, stations[1:]) if y0 <= y <= y1), 1.0)
        box((2 * w - 0.10, 12.0 / n - 0.015, 0.05), (0, y, H + 0.012), "MAT_KcPlanks", 0.0)
    box((3.4, 0.10, 0.40), (0, 6.38, H + 0.18), GREEN, 0.01)
    box((0.95, 0.10, 0.40), (0, -6.42, H + 0.18), GREEN, 0.02)
    solid((4.2, 11.6, H), (0, 0.3, H / 2))
    # Caseta de govern a popa
    with group((0, 4.3, H + 0.03)):
        body(-1.25, 1.25, -1.1, 1.1, 2.1, {"s": [(0.55, 1.0, 0.80, 2.0), (-0.45, 1.45, 0.85, 0.75)], "e": [(0, 1.45, 1.3, 0.75)], "w": [(0, 1.45, 1.3, 0.75)], "n": [(0, 1.45, 1.6, 0.75)]}, t=0.06, mat=WOOD, bevel=0.0, collide=False)
        for face, o, holes in (("s", 1.1, [(-0.45, 0.85)]), ("e", 1.25, [(0, 1.3)]), ("w", 1.25, [(0, 1.3)]), ("n", 1.1, [(0, 1.6)])):
            for u, ww in holes:
                window(P, face, u, 1.45, ww, 0.75, o - 0.05, GLASS, BRASS, 2, 1, None, bar=0.035)
        for face, o, ww in (("e", 1.25, 2.1), ("w", 1.25, 2.1), ("n", 1.1, 2.4)):
            panelled(face, 0, o + 0.02, 0.05, ww, 0.92, 3)
        prof = [(1.42 * cos(pi * i / 10), 0.30 * sin(pi * i / 10)) for i in range(11)]
        add(loft([[(a, y, 2.10 + b) for a, b in prof] for y in (-1.35, 1.28)], "Sostre", CREAM))
        for y in (-1.33, 1.26):
            add(tube([(a * 1.01, y, 2.10 + b) for a, b in prof], 0.03, BRASS, 1, 6))
        turn([(0.10, 0), (0.10, 0.75), (0.14, 0.78), (0.14, 0.88), (0.08, 0.88), (0.08, 0.0)], BRASS, (0.75, 0.5, 2.22), segs=12)
        anchor("smoke", (0.75, 0.5, 3.2))
        turn([(0, 0), (0.06, 0.02), (0.08, 0.10), (0.05, 0.17), (0, 0.18)], "MAT_LampWarm", (0, -1.28, 1.93), segs=8)
        ring(0.30, 0.018, (0, 0.62, 1.12), BRASS, (radians(70), 0, 0), 20, 6)
        for i in range(3):
            a = pi * i / 3
            add(bar3((0.30 * cos(a), 0.62 - 0.10 * sin(a), 1.12 + 0.28 * sin(a)), (-0.30 * cos(a), 0.62 + 0.10 * sin(a), 1.12 - 0.28 * sin(a)), 0.02, 0.02, WOOD, 0.0))
        box((0.20, 0.30, 1.1), (0, 0.78, 0.55), WOOD, 0.01)
    # `anchor` i `solid` no segueixen el grup: aquí van en coordenades de la peça
    _fix_anchor()
    for s in (-1, 1):
        solid((0.08, 2.2, 2.1), (s * 1.21, 4.3, H + 1.05))
    solid((2.5, 0.08, 2.1), (0, 5.36, H + 1.05))
    solid((1.35, 0.08, 2.1), (-0.55, 3.24, H + 1.05))
    solid((2.6, 2.4, 0.4), (0, 4.3, H + 2.3))
    anchor("light", (0, 2.9, H + 1.85))
    # Càrrega amb lona i caixes
    rng = Random(4)
    for x, y, sx, sy, sz in ((-0.95, -2.9, 1.1, 1.0, 0.9), (0.35, -3.0, 1.2, 1.1, 0.75), (-0.9, -1.6, 1.2, 1.2, 0.8), (0.45, -1.7, 1.0, 1.1, 1.05), (-0.85, -2.3, 0.8, 0.8, 0.0)):
        if sz:
            crate(x, y, H + 0.035, sx, sy, sz, rng.uniform(-0.08, 0.08))
            solid((sx, sy, sz), (x, y, H + sz / 2))
    crate(-0.9, -2.3, H + 0.93, 0.8, 0.7, 0.5, 0.2)
    box((2.35, 1.9, 0.95), (0, 0.55, H + 0.50), WOOD, 0.02)
    sheet(lambda u, v: ((-1.36 + 2.72 * u), -0.55 + 2.2 * v, H + 1.02 + 0.10 * sin(pi * u) * sin(pi * v) - 0.72 * max(0, abs(2 * u - 1) - 0.86) / 0.14 * (0.9 + 0.1 * sin(v * 30)) - 0.05 * sin(u * 17) * sin(v * 13) * 0.4), 26, 12, 0.014, STRIPE_A)
    for y in (0.0, 1.1):
        pipe([(-1.42, y, H + 0.08), (-1.24, y, H + 1.06), (0, y, H + 1.16), (1.24, y, H + 1.06), (1.42, y, H + 0.08)], 0.014, "MAT_KcPlanks", 0.08, 6)
    solid((2.6, 2.1, 1.1), (0, 0.55, H + 0.55))
    for x in (0.95, 1.35):
        for y in (-3.9, -4.35):
            turn([(0, 0), (0.17, 0), (0.21, 0.28), (0.17, 0.56), (0, 0.56)], WOOD, (x - 0.4, y, H + 0.03), segs=14)
            for z in (0.08, 0.46):
                ring(0.188, 0.012, (x - 0.4, y, H + 0.03 + z), BRASS, a=16, b=5)
    # Proa: bita, cabrestant, fanal i bandera
    for s in (-1, 1):
        for y in (-5.4, 5.75):
            turn([(0, 0), (0.09, 0), (0.07, 0.05), (0.06, 0.22), (0.10, 0.27), (0.10, 0.32), (0, 0.33)], IRON, (s * 1.25, y, H + 0.03), segs=10)
    pole_flag(0, -5.75, H + 0.03, 2.6, 1.1, 0.7, STRIPE_A, BRASS, 0.03, 0.4, 2)
    emblem_sco("s", 0, 6.47, H + 0.20, 0.15, depth=0.02)
    anchor("npc", (0.55, 2.4, H + 0.04), 0)


def _fix_anchor():
    """Trasllada a la caseta l'ancoratge de fum, que `group` no mou."""
    import kit_lib
    a = kit_lib._anchors.pop()
    anchor(a[0], (a[1], -a[3] + 4.3, a[2] + 1.13), a[4], a[5], a[6])
