"""Barcelona, interior: vestíbul modernista amb escala i ascensor."""
from bcn_parts import *  # noqa: F401,F403
from bcn_carrer import BLUES, YEL, whip


@asset("BCN_VestibulModernista", "Vestíbul modernista amb escala i ascensor", "interior", "barcelona", budget=20000)
def vestibul():
    """8,4 × 9,4 m i 7,9 d'alt, obert al sud: escala de dos trams fins a la galeria (z = 4,08), ascensor de gàbia encallat i claraboia de colors."""
    X, Y, H, Z1 = 4.0, 4.5, 7.6, 4.08
    f("s", 0, 0, 0.0, 8.0, 9.0, 0.08, "MAT_KcHydraulic", 0.0)
    boxes("s", [(0, s * 4.25, 0.045, 8.0, 0.30, 0.02) for s in (-1, 1)], MONT)
    solid((8.4, 9.4, 0.08), (0, 0, 0.0))
    # Murs amb arrambador de rajola i esgrafiat
    for face, a, o in (("w", Y, X), ("e", Y, X), ("n", X, Y)):
        f(face, 0, o + 0.10, H / 2, 2 * a + (0.4 if face == "n" else 0.0), 0.20, H, "MAT_KcScoCream", 0.0)
        f(face, 0, o - 0.012, 2.76, 2 * a, 0.03, 1.98, "MAT_KcSgraffitoGreen", 0.0)
        f(face, 0, o - 0.012, 5.72, 2 * a, 0.03, 2.95, "MAT_KcSgraffitoGreen", 0.0)
        boxes(face, [(0, o - 0.03, z, 2 * a, 0.08, h) for z, h in ((3.80, 0.12), (4.20, 0.12), (7.22, 0.10))], PALE)
        f(face, 0, o - 0.02, 0.88, 2 * a, 0.04, 1.62, YEL, 0.0)
        boxes(face, [(0, o - 0.03, z, 2 * a, 0.07, h) for z, h in ((1.74, 0.12), (0.12, 0.16))], BLUES)
        f(face, 0, o - 0.10, H - 0.16, 2 * a, 0.24, 0.32, "MAT_KcScoCream", 0.0)
        size = (0.2, 9.4, H) if face in "ew" else (8.4, 0.2, H)
        solid(size, place(face, 0, o + 0.10, H / 2))
    # Arc d'entrada parabòlic
    cv = [(-3.3 * cos(pi * i / 16), 5.9 * sin(pi * i / 16) ** 0.75) for i in range(17)]
    out_ = []
    for u, z in cv:
        dx, dz = u, z - 1.6
        k = min(4.2 / abs(dx) if abs(dx) > 1e-6 else 1e9, (H - 1.6) / dz if dz > 1e-6 else 1e9)
        out_.append((max(-4.2, min(4.2, dx * k)), max(0.0, 1.6 + dz * k)))
    rings = []
    for i, (p, q) in enumerate(zip(cv, out_)):
        if i and (abs(q[1] - H) < 1e-6) != (abs(out_[i - 1][1] - H) < 1e-6):
            m = [(cv[i - 1][k] + p[k]) / 2 for k in (0, 1)]
            c = (4.2 if m[0] > 0 else -4.2, H)
            rings.append([(m[0], -4.7, m[1]), (m[0], -4.4, m[1]), (c[0], -4.4, c[1]), (c[0], -4.7, c[1])])
        rings.append([(p[0], -4.7, p[1]), (p[0], -4.4, p[1]), (q[0], -4.4, q[1]), (q[0], -4.7, q[1])])
    L._shade(add(loft(rings, "Arc", MONT)), 40.0)
    bars([([(u * 1.03, -4.72, z * 1.015) for u, z in cv], (0, -1, 0))], 0.22, PALE, 0.10, shade=50)
    for s in (-1, 1):
        solid((0.9, 0.3, 3.4), (s * 3.75, -4.55, 1.7))
    solid((8.4, 0.3, 1.8), (0, -4.55, 6.7))
    anchor("door", (0, -4.7, 0.04), 0, 5.6, 4.6)
    # Sostre amb claraboia
    boxes("s", [(-3.0, 0, H + 0.06, 2.4, 9.4, 0.14), (3.0, 0, H + 0.06, 2.4, 9.4, 0.14), (0, 3.3, H + 0.06, 3.6, 2.8, 0.14), (0, -3.3, H + 0.06, 3.6, 2.8, 0.14)], "MAT_KcScoCream")
    solid((8.4, 9.4, 0.14), (0, 0, H + 0.06))
    for i in range(6):
        for j in range(6):
            if (i, j) not in ((4, 1), (2, 4)):
                zz = lambda a, b: H + 0.12 + 0.62 * (1 - (a / 1.8) ** 2) * (1 - (b / 1.9) ** 2)
                x, y = -1.8 + 0.6 * i, -1.9 + 0.6333 * j
                add(loft([[(x + a * 0.6, y + b * 0.6333, zz(x + a * 0.6, y + b * 0.6333) + q) for a, b in ((0, 0), (1, 0), (1, 1), (0, 1))] for q in (0.0, 0.015)], "Claraboia", ("MAT_StainedBlue", "MAT_StainedAmber", DARKG)[(min(i, 5 - i) + min(j, 5 - j)) % 3]))
    grid_ = [[(-1.8 + 0.6 * i, -1.9 + 3.8 * k / 6, H + 0.13 + 0.62 * (1 - ((-1.8 + 0.6 * i) / 1.8) ** 2) * (1 - ((-1.9 + 3.8 * k / 6) / 1.9) ** 2)) for k in range(7)] for i in range(7)]
    bars(grid_ + [[row[k] for row in grid_] for k in range(7)], 0.05, FERRO)
    # Escala: dos trams de graons de marbre amb rajola a la contrapetja
    rise, run = 0.17, 0.30
    tread, front, picks, line = [], [], [], []
    for i in range(12):
        y, z = -0.5 + run * (i + 0.5), rise * (i + 1)
        tread.append((-3.25, -y + 0.02, z - 0.02, 1.5, run + 0.05, 0.05))
        front.append((-3.25, -y, z / 2 - 0.01, 1.46, run - 0.005, z - 0.03))
        solid((1.5, run, z), (-3.25, y, z / 2))
        picks.append([(-2.56, y, z), (-2.56, y, z + 0.90)])
        line.append((-2.56, y, z + 0.92))
    f("s", -3.25, -3.8, 1.02, 1.5, 1.4, 2.04, YEL, 0.0)
    f("s", -3.25, -3.8, 2.02, 1.52, 1.42, 0.05, "MAT_KcMarbleWhite", 0.0)
    solid((1.5, 1.4, 2.04), (-3.25, 3.8, 1.02))
    line.append((-2.56, 3.16, 2.98))
    for i in range(12):
        x, z = -2.5 + run * (i + 0.5), 2.04 + rise * (i + 1)
        tread.append((x - 0.02, -3.8, z - 0.02, run + 0.05, 1.4, 0.05))
        front.append((x, -3.8, z - 0.26, run - 0.005, 1.36, 0.46))
        solid((run, 1.4, 0.5), (x, 3.8, z - 0.25))
        picks.append([(x, 3.16, z), (x, 3.16, z + 0.90)])
        line.append((x, 3.16, z + 0.92))
    boxes("s", tread, "MAT_KcMarbleWhite")
    boxes("s", front, YEL)
    bars(picks, 0.026, FERRO)
    items = []
    for a, b in zip(picks[::2], picks[1::2]):
        d = (Vector(b[0]) - Vector(a[0])) / 2
        m = (Vector(a[0]) + Vector(b[0])) / 2 + Vector((0, 0, 0.50))
        h_ = Vector((d.x, d.y, 0)).normalized()
        items.append(([m + h_ * u * 0.8 + Vector((0, 0, v)) for u, v in curl(0, 0, 0.17, pi / 2, 1.4, 1, 10)], h_.cross(Vector((0, 0, 1)))))
    bars(items, 0.02, FERRO, 0.026, sides=3)
    add(tube(catmull([Vector(p) for p in [(-2.40, -0.95, 0.98), (-2.50, -0.62, 1.03)] + line[::3] + [line[12], line[13], line[-1]]], 3), 0.042, "MAT_KcVarnishedWood", 1, 8))
    # Pilar d'arrencada amb llum
    turn([(0.24, 0), (0.24, 0.12), (0.15, 0.22), (0.19, 0.60), (0.13, 0.95), (0.22, 1.08), (0.22, 1.14), (0, 1.16)], TREN, (-2.36, -0.95, 0.04), segs=10, angle=50)
    whip([(-2.36, -0.95, 1.15), (-2.32, -0.98, 1.7), (-2.40, -0.92, 2.1), (-2.36, -0.95, 2.35)], 0.045, 0.025)
    ball(0.17, (-2.36, -0.95, 2.50), "MAT_LampWarm", segs=10)
    turn([(0.17, 0), (0.19, 0.03), (0.17, 0.06)], FERRO, (-2.36, -0.95, 2.36), segs=10)
    solid((0.45, 0.45, 2.4), (-2.36, -0.95, 1.2))
    anchor("light", (-2.36, -0.95, 2.75))
    # Galeria del primer pis sobre columnes-arbre
    slab = [(1.10, 3.10), (2.30, 3.10), (2.30, -4.4), (4.0, -4.4), (4.0, 4.5), (1.10, 4.5)]
    add(prism_xy(slab, Z1 - 0.30, Z1 - 0.02, "MAT_KcScoCream", 0.0))
    add(prism_xy([(1.12, 3.12), (2.32, 3.12), (2.32, -4.38), (3.98, -4.38), (3.98, 4.48), (1.12, 4.48)], Z1 - 0.03, Z1, "MAT_KcHydraulic", 0.0))
    solid((1.7, 8.9, 0.3), (3.15, 0.05, Z1 - 0.15))
    solid((1.25, 1.4, 0.3), (1.70, 3.8, Z1 - 0.15))
    for y in (-2.6, 1.0):
        # Columna-arbre: fust estriat que es torça, capitell de trencadís i quatre branques fins al forjat
        rows = [[(2.66 + r * (1.0 if j % 2 else 0.86) * cos(tau * j / 16 + z * 0.35), y + r * (1.0 if j % 2 else 0.86) * sin(tau * j / 16 + z * 0.35), z) for j in range(16)] for z, r in ((0.3, 0.24), (0.9, 0.21), (1.6, 0.19), (2.45, 0.18))]
        L._shade(add(loft(rows, "Fust", MONT)), 30.0)
        turn([(0.40, 0), (0.40, 0.14), (0.27, 0.32)], MONT, (2.66, y, 0.04), segs=8, angle=30)
        turn([(0.17, 0), (0.27, 0.10), (0.29, 0.26), (0.20, 0.42), (0, 0.44)], TREN, (2.66, y, 2.36), segs=10, angle=60)
        for j in range(4):
            a = tau * (j + 0.5) / 4
            add(tube([(2.66, y, 2.65), (2.66 + 0.26 * cos(a), y + 0.45 * sin(a), 3.15), (2.66 + (0.95 if cos(a) > 0 else 0.30) * abs(cos(a)) * (1 if cos(a) > 0 else -1), y + 1.0 * sin(a), Z1 - 0.26)], 0.11, MONT, 2, 7, 0.085))
        solid((0.5, 0.5, Z1 - 0.3), (2.66, y, (Z1 - 0.3) / 2))
    forja([(2.36, -4.38), (2.36, 3.14), (1.12, 3.14)][::-1], Z1, 1.0, 0.15, FERRO, 0.10, "flor", 0.75)
    solid((0.1, 7.5, 1.0), (2.36, -0.6, Z1 + 0.5))
    solid((1.25, 0.1, 1.0), (1.72, 3.14, Z1 + 0.5))
    # Portes dels pisos, amb marc ondulat i número
    for u, z, num in ((-2.4, 0.04, "BAIXOS"), (1.6, 0.04, ""), (-2.4, Z1, "1r 1a"), (1.6, Z1, "1r 2a")):
        f("e", u, X - 0.03, z + 1.12, 1.05, 0.08, 2.24, "MAT_KcVarnishedWood", 0.0)
        boxes("e", [(u + q * 0.25, X - 0.08, z + h, 0.36, 0.04, k) for q in (-1, 1) for h, k in ((0.52, 0.72), (1.55, 1.0))], "MAT_KcVarnishedWood")
        bars([([place("e", u + 0.66 * a, X - 0.05, z + b) for a, b in ((-1, 0), (-0.94, 1.2), (-1.04, 2.0), (-0.7, 2.44), (0, 2.62), (0.7, 2.44), (1.04, 2.0), (0.94, 1.2), (1, 0))], (-1, 0, 0))], 0.20, PALE, 0.14, shade=50)
        turn([(0.035, 0), (0.035, 0.04), (0, 0.05)], BRASS, place("e", u - 0.40, X - 0.08, z + 1.08), (0, -pi / 2, 0), segs=8)
        if num:
            f("e", u, X - 0.12, z + 2.50, 0.50, 0.03, 0.19, "MAT_KcMarbleWhite", 0.0)
            text(num, place("e", u, X - 0.145, z + 2.45), 0.10, FERRO, 0.02, (pi / 2, 0, -pi / 2), res=1)
        anchor("door", place("e", u, X - 0.1, z), -90, 1.0, 2.2)
    # Ascensor: gàbia de forja, cabina de caoba encallada entre plantes i contrapès
    ex, ey, e = -1.35, 1.95, 0.72
    posts = [(ex + a * e, ey + b * e) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    bars([[(x, y, 0.04), (x, y, H)] for x, y in posts] + [[(x, y, z) for x, y in posts + posts[:1]] for z in (0.10, 1.2, 2.4, 3.55, 4.3, 5.5, 6.7, H - 0.1)], 0.07, FERRO)
    mesh_ = []
    for k, (za, zb) in enumerate(((0.10, 1.2), (1.2, 2.4), (2.4, 3.55), (4.3, 5.5), (5.5, 6.7))):
        for i in range(4):
            if i == 0 and k < 2:
                continue
            (x0, yy0), (x1, yy1) = posts[i], posts[(i + 1) % 4]
            for t in (0.2, 0.4, 0.6, 0.8):
                x, y = x0 + (x1 - x0) * t, yy0 + (yy1 - yy0) * t
                bow = 0.09 * (1 if t in (0.2, 0.6) else -1)
                dx, dy = (x1 - x0) / (2 * e), (yy1 - yy0) / (2 * e)
                mesh_.append([(x, y, za), (x + dx * bow, y + dy * bow, za + (zb - za) * 0.33), (x - dx * bow, y - dy * bow, za + (zb - za) * 0.66), (x, y, zb)])
    bars(mesh_, 0.022, FERRO, sides=3)
    solid((1.55, 1.55, H), (ex, ey, H / 2))
    with group((ex, ey, 1.15), (0, 0.05, 0)):
        for z, h in ((0.06, 0.12), (2.16, 0.16)):
            box((1.22, 1.22, h), (0, 0, z), "MAT_KcVarnishedWood", 0.0)
        for face in "snew":
            f(face, 0, 0.58, 0.52, 1.18, 0.05, 0.84, "MAT_KcVarnishedWood", 0.0)
            f(face, 0, 0.58, 1.50, 1.10, 0.02, 1.12, "MAT_StainedAmber" if face in "ew" else GLASS, 0.0)
            boxes(face, [(q * 0.56, 0.585, 1.10, 0.08, 0.07, 2.1) for q in (-1, 1)] + [(0, 0.59, 1.0, 1.1, 0.06, 0.07)], "MAT_KcVarnishedWood")
    bars([[(ex + a, ey, 3.4), (ex + a, ey, H + 0.02)] for a in (-0.06, 0.06)], 0.022, FERRO)
    f("s", ex + 0.0, -ey, H - 0.18, 1.44, 0.18, 0.14, FERRO, 0.0)
    turn([(0.05, -0.06), (0.24, -0.06), (0.20, 0), (0.24, 0.06), (0.05, 0.06)], FERRO, (ex, ey, H - 0.30), (pi / 2, 0, 0), segs=14)
    # Porta oberta de la gàbia, i qui hi viu ara: matalassos, bústies, bicicleta de llum i roba
    with group((ex - e, ey - e, 0.0), (0, 0, radians(-68))):
        bars([[(0, 0, 0.12), (0, 0, 2.3), (1.3, 0, 2.3), (1.3, 0, 0.12), (0, 0, 0.12)]] + [[(0.13 + 0.17 * k, 0, 0.12), (0.13 + 0.17 * k, 0, 2.3)] for k in range(7)], 0.035, FERRO)
    boxes("e", [(-0.42 + 0.21 * i, X - 0.10, 1.35 + 0.19 * k, 0.19, 0.16, 0.17) for i in range(5) for k in range(4)], "MAT_KcVarnishedWood")
    boxes("e", [(-0.42 + 0.21 * i, X - 0.185, 1.38 + 0.19 * k, 0.11, 0.012, 0.022) for i in range(5) for k in range(4)], BRASS)
    for y, m, z in ((-3.4, "MAT_KcClothRed", 0.05), (-3.35, "MAT_KcClothWhite", 0.21)):
        box((0.95, 1.9, 0.16), (-3.35, y, z + 0.08), m, 0.05)
    sheet(lambda a, b: Vector((-3.88 + 1.05 * a, -4.0 + 1.35 * b, 0.40 + 0.015 * sin(a * 11 + b * 7) - 0.22 * max(0, a - 0.88) * 8 * 0.4)), 9, 7, 0.02, "MAT_KcClothRed")
    solid((1.0, 1.95, 0.4), (-3.35, -3.4, 0.2))
    sacks((0.9, -4.0), (2.9, -4.0), 4, 0.04, 3, 0.05)
    solid((2.1, 0.4, 0.6), (1.9, -4.0, 0.33))
    testos([(3.6, -0.55 - 0.0, 0.04, 0.22), (3.65, 3.9, Z1, 0.20), (2.75, -4.0, Z1, 0.18)], 3, 1.0)

    sheet(lambda a, b: Vector((-0.75 + 1.5 * a, Y - 0.06 - 0.02 * sin(a * 9 + b * 3), 7.05 - 1.7 * b)), 9, 5, 0.012, "MAT_KcClothRed")
    f("s", 0, -Y + 0.07, 7.06, 1.7, 0.05, 0.05, BRASS, 0.0)
    for x, y, zt, zl in ((0.4, -2.4, H, 4.6), (3.2, -0.8, Z1 - 0.3, 3.0)):
        pipe([(x, y, zt), (x, y, zl + 0.45)], 0.012, BRASS, 0, 5)
        turn([(0, 0), (0.16, 0.08), (0.20, 0.24), (0.10, 0.42), (0.03, 0.48)], "MAT_LampWarm", (x, y, zl), segs=8, angle=20)
        ring(0.195, 0.018, (x, y, zl + 0.24), FERRO, a=10, b=5)
        anchor("light", (x, y, zl - 0.1))
    anchor("npc", (0.6, -1.2, 0.05))
    anchor("npc", (3.2, -1.0, Z1))
