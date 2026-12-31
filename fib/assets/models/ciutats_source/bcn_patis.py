"""Barcelona, els patis de les illes: l'hort i la coberta de mercat."""
from bcn_parts import *  # noqa: F401,F403
from kit_arrabal_mercado import crate
from kit_calle2 import soil
from math import atan2


def bed(x0, x1, y0, y1, h=0.42, seed=0, mat="MAT_KcPlanksGrey"):
    """Bancal de travesses ple de terra."""
    boxes("s", [((x0 + x1) / 2, -y, h / 2, x1 - x0, 0.12, h) for y in (y0 + 0.06, y1 - 0.06)] + [(x, -(y0 + y1) / 2, h / 2, 0.12, y1 - y0 - 0.24, h) for x in (x0 + 0.06, x1 - 0.06)], mat)
    boxes("s", [(x, -y, h / 2 + 0.05, 0.14, 0.14, h + 0.1) for x in (x0 + 0.05, x1 - 0.05) for y in (y0 + 0.05, y1 - 0.05)], TIMBER)
    soil(x1 - x0 - 0.2, y1 - y0 - 0.2, (x0 + x1) / 2, (y0 + y1) / 2, h - 0.05, seed)
    solid((x1 - x0, y1 - y0, h), ((x0 + x1) / 2, (y0 + y1) / 2, h / 2))


@asset("BCN_HortPati", "Hort de pati d'illa", "modul", "barcelona", budget=15000)
def hort():
    """8 × 8 m, repetible en totes direccions: bancals amb corredors d'1,2 m, un llimoner, banyeres i un espantaocells."""
    f("s", 0, 0, 0.0, 8, 8, 0.06, "MAT_KcEarth", 0.0)
    boxes("s", [(0.0, 0, 0.04, 1.2, 8, 0.06), (-2.3, 0.0, 0.035, 3.38, 1.1, 0.05), (2.3, 0.0, 0.035, 3.38, 1.1, 0.05)], "MAT_KcPanot")
    rng = Random(8)
    # Bancal de tomaqueres amb canyes
    bed(-3.7, -0.8, -3.6, -0.8, seed=1)
    canes, leaves, fruit = [], [], []
    for y in (-3.0, -2.2, -1.4):
        for k in range(5):
            x = -3.35 + 0.55 * k
            canes += [[(x - 0.16, y, 0.35), (x + 0.03, y + 0.02, 2.0)], [(x + 0.16, y, 0.35), (x - 0.03, y - 0.02, 2.0)]]
            leaves += [(x + rng.gauss(0, 0.13), y + rng.gauss(0, 0.13), 0.45 + 1.35 * rng.random() ** 1.3) for _ in range(30)]
            for s in (-1, 1):
                q = rng.uniform(0.1, 0.62)
                fruit.append((x + s * (0.16 - 0.19 * q), y - 0.035, 0.35 + 1.65 * q))
        canes.append([(-3.5, y, 1.9), (-1.0, y, 1.9)])
    bars(canes, 0.028, "MAT_KcPlanks", sides=3)
    foliage(leaves, 3, (0.22, 0.38), droop=0.12, width=0.62)
    for i, p in enumerate(fruit):
        ball(0.055, p, "MAT_KcScaleYellow" if i % 4 == 0 else "MAT_KcMetalRed", segs=6)
    # Bancal de cols
    bed(0.8, 3.7, -3.6, -0.8, seed=2)
    rows = {"MAT_KcLeafLight": [], "MAT_KcLeaf": []}
    for i in range(4):
        for j in range(4):
            c = Vector((1.2 + 0.7 * i, -3.2 + 0.66 * j, 0.38))
            s = rng.uniform(0.75, 1.15)
            for ring_, (n, el, ln) in enumerate(((8, 0.40, 0.42), (7, 0.95, 0.34))):
                for k in range(n):
                    a = tau * k / n + ring_ + i
                    d = Vector((cos(a) * cos(el), sin(a) * cos(el), sin(el)))
                    rows["MAT_KcLeafLight" if ring_ else "MAT_KcLeaf"].append(leaf_blade(c, d, ln * s, 0.33 * s, 0.05))
            ball(0.14 * s, c + Vector((0, 0, 0.13)), "MAT_KcLeafLight", (1, 1, 0.85), 7)
    for m, r in rows.items():
        blades(r, m)
    # Bancal amb arc de canyes i mongetera, i l'espantaocells
    bed(-3.7, -0.8, 0.8, 3.6, seed=3)
    arcs = [[(-3.3 + 2.1 * (1 - cos(pi * t / 8)) / 2, y, 0.38 + 1.55 * sin(pi * t / 8)) for t in range(9)] for y in (1.2, 1.9, 2.6, 3.3)]
    bars(arcs, 0.032, "MAT_KcPlanks", sides=3)
    bars([[a[k] for a in arcs] for k in (2, 4, 6)], 0.022, ROPE, sides=3)
    foliage([Vector(rng.choice(arcs)[rng.randrange(1, 8)]) + Vector((rng.gauss(0, .1), rng.gauss(0, .22), rng.gauss(0, .1))) for _ in range(330)], 5, (0.18, 0.32), droop=0.12, width=0.6)
    # Llimoner dins d'un anell de rajola
    tx, ty = 2.35, 2.35
    turn([(1.0, 0), (1.0, 0.5), (0.98, 0.54), (0.82, 0.54), (0.80, 0.40), (0, 0.42)], TREN, (tx, ty, 0), segs=16, angle=35)
    turn([(0.80, 0), (0.4, 0.05), (0, 0.06)], "MAT_KcEarth", (tx, ty, 0.41), segs=12)
    solid((1.9, 1.9, 0.5), (tx, ty, 0.25))
    add(trunk([(tx, ty, 0.35), (tx + 0.05, ty, 1.0), (tx - 0.04, ty + 0.05, 1.7), (tx, ty, 2.2)], (0.13, 0.10, 0.07), "MAT_BarkDead", 8))
    tips = []
    for i in range(6):
        a = tau * i / 6 + 0.3
        t = Vector((tx + 0.95 * cos(a), ty + 0.95 * sin(a), 2.55 + 0.35 * (i % 2)))
        add(trunk([(tx, ty, 1.6 + 0.08 * i), (tx + 0.45 * cos(a), ty + 0.45 * sin(a), 2.15), tuple(t)], (0.06, 0.02), "MAT_BarkDead", 6, steps=3))
        tips.append(t)
    tips.append(Vector((tx, ty, 3.0)))
    foliage([tips[k % 7] + Vector((rng.gauss(0, .33), rng.gauss(0, .33), rng.gauss(0.05, .27))) for k in range(560)], 9, (0.24, 0.38), droop=0.05)
    for k in range(14):
        a = tau * (k % 6) / 6 + 0.3
        p = Vector((tx + 0.45 * cos(a), ty + 0.45 * sin(a), 2.15)).lerp(tips[k % 6], 0.35 + 0.5 * (k // 6) / 2) - Vector((0, 0, 0.06))
        ball(0.06, p, "MAT_KcScaleYellow", (1, 1, 1.25), 6)
    # Banyera de potes que fa de bassa i mànega
    with group((3.0, 0.15, 0.06), (0, 0, 0.12)):
        rings = []
        for sc, z in ((0.70, 0.12), (0.92, 0.26), (1.0, 0.55), (1.05, 0.60), (0.96, 0.60), (0.90, 0.48), (0.90, 0.46)):
            rings.append([(0.80 * sc * cos(t), 0.38 * sc * sin(t), z) for t in (tau * j / 16 for j in range(16))])
        add(loft(rings, "Banyera", "MAT_KcMarbleWhite"))
        boxes("s", [(sx * 0.5, sy * 0.2, 0.09, 0.07, 0.07, 0.18) for sx in (-1, 1) for sy in (-1, 1)], FERRO)
        add(prism_xy([(0.70 * cos(t), 0.33 * sin(t)) for t in (tau * j / 14 for j in range(14))], 0.45, 0.49, "MAT_StainedBlue", 0.0))
    solid((1.7, 0.85, 0.65), (3.0, 0.15, 0.33))
    # Espantaocells amb granota de xapa i gorra de plat
    sx, sy = -2.25, 3.35
    bars([[(sx, sy + 0.05, 0.3), (sx, sy + 0.05, 2.25)], [(sx - 0.72, sy + 0.05, 1.72), (sx + 0.72, sy + 0.05, 1.80)]], 0.06, TIMBER, caps=True)
    sheet(lambda a, b: Vector((sx + (a - 0.5) * (1.30 - 0.55 * b), sy - 0.03 + 0.06 * sin(a * 11) * b, 1.84 - 0.95 * b)), 9, 4, 0.012, CLOTH)
    ball(0.15, (sx, sy, 2.10), "MAT_KcSandbag", (0.9, 0.9, 1.15), 8)
    turn([(0.30, 0), (0.29, 0.03), (0.16, 0.05), (0.13, 0.17), (0, 0.19)], "MAT_KcPlanksGrey", (sx, sy, 2.20), (0.1, 0.12, 0), segs=10)
    # Eines, regadora, cabàs i bandera
    bars([[(-0.72, -0.62, 0.05), (-0.86, -0.82, 1.35)], [(-0.95, -0.60, 0.05), (-1.02, -0.84, 1.45)]], 0.035, TIMBER)
    boxes("s", [(-0.72, 0.60, 0.17, 0.20, 0.03, 0.26)], STEEL)
    crate(-1.7, 0.18, 0.07, yaw=0.3, mat=PLANKG)
    for i in range(7):
        ball(0.07, (-1.88 + 0.12 * (i % 4), 0.10 + 0.15 * (i // 4), 0.21), "MAT_KcMetalRed" if i % 3 else "MAT_KcLeafLight", segs=6)
    turn([(0, 0), (0.15, 0), (0.15, 0.26), (0.10, 0.30), (0, 0.30)], ZINC, (1.3, 0.2, 0.06), segs=10)
    pipe([(1.43, 0.2, 0.12), (1.62, 0.2, 0.30), (1.72, 0.2, 0.40)], 0.022, ZINC, 0.04, 6)
    pipe([(1.17, 0.2, 0.12), (1.02, 0.2, 0.22), (1.10, 0.2, 0.36), (1.24, 0.2, 0.34)], 0.012, ZINC, 0.06, 5)
    island_pole(3.75, 3.75, 0.03, 4.0, "hort", 1.4, 0.95, 3.5, 4)
    solid((8, 8, 0.10), (0, 0, 0.0))
    anchor("npc", (0.0, -1.0, 0.08))
    anchor("npc", (-1.9, 0.0, 0.07))


@asset("BCN_MercatPati", "Coberta de mercat de pati", "modul", "barcelona", budget=15000)
def mercat():
    """12 × 8 m i 5,6 d'alt, oberta pels quatre costats: columnes de foneria, coberta apedaçada i quatre parades. Corredor central de 2,4 m."""
    f("s", 0, 0, 0.03, 12, 8, 0.07, "MAT_KcPanot", 0.0)
    solid((12, 8, 0.10), (0, 0, 0.015))
    xs, ys, ze, zr = (-5.2, 0.0, 5.2), (-3.0, 3.0), 3.6, 5.0
    for x in xs:
        for y in ys:
            turn([(0.20, 0), (0.20, 0.12), (0.13, 0.22), (0.10, 0.9), (0.13, 0.96), (0.085, 1.04), (0.07, 2.9), (0.12, 3.0), (0.09, 3.08), (0.17, 3.35), (0.17, 3.42)], FERRO, (x, y, 0.06), segs=10, angle=35)
            solid((0.3, 0.3, 3.5), (x, y, 1.75))
            for d in ((1, 0), (-1, 0), (0, -y / 3)):
                if abs(x + d[0]) < 5.9:
                    p = [Vector((x + d[0] * 0.95 * (1 - cos(t)), y + d[1] * 0.95 * (1 - cos(t)), ze - 0.95 + 0.93 * sin(t))) for t in (pi / 2 * j / 5 for j in range(6))]
                    bars([p], 0.05, FERRO, 0.04)
        # Encavallada
        bars([[(x, -3.9, ze - 0.10), (x, 0, zr)], [(x, 3.9, ze - 0.10), (x, 0, zr)], [(x, -3.0, ze), (x, 3.0, ze)]], 0.09, FERRO, 0.13)
        bars([[(x, 0, ze), (x, 0, zr)]] + [[(x, s * 1.5, ze), (x, s * 1.5, ze + 0.80)] for s in (-1, 1)] + [[(x, 0, ze), (x, s * 1.5, ze + 0.80)] for s in (-1, 1)] + [[(x, s * 1.5, ze), (x, s * 3.0, ze + 0.25)] for s in (-1, 1)], 0.055, FERRO)
        for s in (-1, 1):
            pts = curl(s * 0.42, ze + 0.40, 0.28, pi / 2, 1.3, s, 10)
            bars([([Vector((x, a, b)) for a, b in pts], (1, 0, 0))], 0.035, FERRO, 0.04)
    slope = (zr - ze + 0.10) / 3.9
    zat = lambda y: zr - slope * abs(y)
    bars([[(-6, s * y, zat(y) + 0.04), (6, s * y, zat(y) + 0.04)] for s in (-1, 1) for y in (0.95, 2.4, 3.8)], 0.09, FERRO, 0.10)
    for s in (-1, 1):
        # Volada de fusta retallada al ràfec
        boxes("s", [(-5.88 + 0.24 * i, s * 3.93, ze - 0.185 - 0.05 * (i % 2), 0.20, 0.03, 0.30 + 0.10 * (i % 2)) for i in range(50) if i % 9 != 4], JOINERY)
        # Coberta a trossos: zinc, vidre brut, xapa i lona
        kinds = (("MAT_KcCorrugatedZinc", DARKG, SHEET, "MAT_KcCorrugatedZinc", DARKG), (DARKG, "MAT_KcCorrugatedZinc", "tela", SHEET, "MAT_KcCorrugatedZinc"))[s > 0]

        for i, m in enumerate(kinds):
            c, w = -4.8 + 2.4 * i, 2.44
            mid = 2.42
            ang = atan2(slope, 1.0)
            ln = 3.35 / cos(ang)
            if m == "tela":
                sheet(lambda u, v, c=c, s=s: Vector((c - 1.2 + 2.4 * u, s * (0.80 + 3.25 * v), zat(0.80 + 3.25 * v) + 0.17 - 0.05 * sin(pi * u) * sin(pi * min(1, v * 1.2)))), 7, 6, 0.012, "MAT_KcTarpOrange")
            elif m == DARKG:
                with group((c, s * mid, zat(mid) + 0.12), (-s * ang, 0, 0)):
                    box((w - 0.05, ln, 0.02), (0, 0, 0), m, 0.0)
                    bars([[(q * 0.6, -ln / 2, 0.02), (q * 0.6, ln / 2, 0.02)] for q in (-2, -1, 0, 1, 2)], 0.05, FERRO)
            else:
                with group((c, s * mid, zat(mid) + 0.12 + 0.012 * (i % 2)), (pi / 2 - s * ang, 0, 0)):
                    corrugated(w, ln, (0, 0, 0), m, (0, 0, 0), 0.24, 0.028, 1, 0.02, seed=i)
        # Llanternó
        bars([[(x, s * 0.72, zat(0.72) + 0.02), (x, s * 0.72, zr + 0.36)] for x in (-5.9, -3.9, -1.95, 0, 1.95, 3.9, 5.9)], 0.06, FERRO)
        f("s", 0, s * 0.72, zr + 0.10, 11.8, 0.02, 0.42, DARKG, 0.0)
        with group((0, s * 0.45, zr + 0.48), (-s * 0.38, 0, 0)):
            box((12.0, 1.05, 0.035), (0, 0, 0), ZINC, 0.0)
    solid((12, 8, 0.3), (0, 0, zr - 0.35))
    # Parades: taulell, gènere i tendal petit
    rng = Random(3)
    goods = (("MAT_KcMetalRed", "MAT_KcLeafLight"), ("MAT_KcScaleYellow", "MAT_KcMetalRed"), ("MAT_KcLeafLight", "MAT_KcScaleYellow"), ("MAT_RoofTile", ZINC))
    for i, (cx, s) in enumerate(((-2.6, -1), (2.6, -1), (-2.6, 1), (2.6, 1))):
        y = s * 2.35
        f("s", cx, -y, 0.45, 3.4, 0.85, 0.80, (JOINERY, "MAT_KcPlanksGrey")[i % 2], 0.0)
        f("s", cx, -y, 0.89, 3.6, 1.05, 0.08, PALE, 0.0)
        boxes("n" if s < 0 else "s", [((-cx if s < 0 else cx) - 1.36 + 0.68 * k, -abs(y) + 0.44, 0.45, 0.55, 0.05, 0.56) for k in range(5)], JOINERY if i % 2 else "MAT_KcPlanksGrey")
        solid((3.6, 1.05, 0.93), (cx, y, 0.46))
        if i < 3:
            for k in range(3):
                x = cx - 1.15 + 1.1 * k
                crate(x, y - s * 0.12, 0.93, 0.70, 0.55, 0.20, 0.0, PLANK)
                for j in range(6):
                    ball(0.12, (x - 0.20 + 0.20 * (j % 3), y - s * 0.12 - 0.12 + 0.24 * (j // 3), 1.045 + 0.02 * (j % 2)), goods[i][k % 2], (1, 1, 0.9), 6)
        else:
            for k in range(7):
                r = 0.13 + 0.05 * (k % 3)
                turn([(0, 0), (r * 0.6, 0), (r, r * 1.1), (r * 0.62, r * 2.0), (r * 0.78, r * 2.25), (r * 0.55, r * 2.25), (0, r * 1.9)], goods[i][k % 3 == 1], (cx - 1.45 + 0.48 * k, y - s * 0.05 * (k % 2), 0.93), segs=9, angle=40)
    # Balança, pissarra i penjolls
    f("s", 0.9, 2.35, 0.98, 0.34, 0.26, 0.10, FERRO, 0.0)
    bars([[(0.9, -2.35, 1.0), (0.9, -2.35, 1.45)], [(0.66, -2.35, 1.42), (1.14, -2.35, 1.46)]], 0.025, BRASS)
    for x in (0.66, 1.14):
        turn([(0, 0), (0.12, 0.03), (0.13, 0.045), (0, 0.015)], BRASS, (x, -2.35, 1.18), segs=10)
        bars([[(x, -2.35, 1.19), (x, -2.35, 1.45)]], 0.012, BRASS)
    signboard("s", 0, 3.94, 3.95, 3.6, 0.55, "MERCAT DEL PATI", JOINERY, CREAM)
    boxes("s", [(u, 3.92, 3.75, 0.06, 0.05, 0.6) for u in (-1.5, 1.5)], FERRO)
    anchor("sign", (0, -4.05, 3.95))
    for x in (-3.4, 0.0, 3.4):
        pipe([(x, 0, zr + 0.05), (x, 0, 3.12)], 0.010, DARK, 0, 5)
        turn([(0.05, 0.22), (0.24, 0.02), (0.22, 0.02), (0, 0.16)], "MAT_KcMetalGreen", (x, 0, 2.95), segs=10)
        ball(0.085, (x, 0, 3.05), "MAT_LampWarm", segs=7)
        anchor("light", (x, 0, 2.9))
    bars([[(-5.9, 0, zr + 0.02), (5.9, 0, zr + 0.02)]], 0.09, FERRO, 0.12, caps=True)
    island_flag("s", -5.2, 3.13, 3.42, 0.85, 1.7, "verd", 2)
    island_flag("s", 5.2, 3.13, 3.42, 0.85, 1.7, "verd", 4)
    for i, (cx, s) in enumerate(((-2.6, -1), (2.6, -1), (-2.6, 1), (2.6, 1))):
        anchor("npc", (cx, s * 3.35, 0.07), 0 if s > 0 else 180)
