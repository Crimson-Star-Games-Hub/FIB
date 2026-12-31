"""Barcelona, casa d'escates i ossos: disseny propi amb llom de ceràmica, balcons com màscares i columnes d'os."""
from bcn_parts import *  # noqa: F401,F403

BONE = "MAT_KcStoneAlabaster"
W, FRONT = 5.0, -6.0


def bone(x, y, z0, z1, r=0.17, mat=BONE):
    """Columna com un os llarg: caps inflats i un nus al mig."""
    h = z1 - z0
    turn([(r * 1.7, 0), (r * 1.95, h * 0.05), (r * 1.25, h * 0.14), (r * 0.80, h * 0.34), (r * 1.15, h * 0.47), (r * 1.15, h * 0.53),
          (r * 0.80, h * 0.66), (r * 1.25, h * 0.86), (r * 1.95, h * 0.95), (r * 1.6, h)], mat, (x, y, z0), segs=10, angle=70)


def mask(u, o, z, w=1.75, out=0.72, h=1.02, mat="MAT_KcScoCream"):
    """Balcó en forma de màscara: closca corba amb dos ulls i el nas marcat."""
    def fn(a, b, d):
        # a: -1..1 (de costat a costat), b: 0..1 (de baix a dalt)
        t = a * pi / 2
        k = 0.62 + 0.38 * sin(pi * min(1.0, 0.18 + b * 0.9)) ** 0.8
        nose = 0.10 * max(0.0, 1 - abs(a) / 0.16) * max(0.0, 1 - abs(b - 0.45) / 0.45)
        top = h * (0.92 + 0.10 * cos(2 * t) - 0.12 * max(0.0, 1 - abs(a) / 0.22))
        return Vector(((w / 2 * k + d) * sin(t) + u, -(o + (out * k + nose + d) * cos(t)), z + b * top))
    eyes = [(s * 0.40 - 0.24, s * 0.40 + 0.24, 0.42, 0.78) for s in (-1, 1)]
    skin(fn, [-1, -0.82, -0.64, -0.40, -0.16, 0, 0.16, 0.40, 0.64, 0.82, 1], [0, 0.18, 0.42, 0.60, 0.78, 1.0], eyes, 0.05, mat, back=True, shade=55)
    soft_corners(fn, eyes, 0.17, 0.05, mat, low=True, n=2)
    bars([([fn(a / 5, 1.0, -0.02) for a in range(-5, 6)], (0, 0, 1))], 0.09, mat, 0.06)
    bars([([fn(s * 0.40 + 0.22 * q, b, -0.03) for b in (0.40, 0.80)], (0, -1, 0)) for s in (-1, 1) for q in (-0.4, 0.4)], 0.02, IRON)
    rim = [fn(a / 6, 0.02, 0) for a in range(-6, 7)]
    add(loft([[Vector((q.x, q.y, z + d)) for q in rim] + [Vector((u + w * 0.3, -o + 0.1, z + d)), Vector((u - w * 0.3, -o + 0.1, z + d))] for d in (-0.02, 0.07)], "Terra", BONE))
    add(loft([[(u + (p.x - u) * k, -o + (p.y + o) * k, z + d) for p in rim] for k, d in ((1.0, 0.0), (0.72, -0.20), (0.30, -0.42), (0.10, -0.60))], "Repisa", BONE))
    solid((w * 0.9, out, 1.1), (u, -(o + out / 2), z + 0.5))


@asset("BCN_CasaEscates", "Casa d'escates i ossos", "edifici", "barcelona", budget=26000)
def casa_escates():
    """Casa entre mitgeres de 10 × 12 m i 27 m d'alt: baixos d'os, façana de trencadís i teulada de llom. Encaixa amb les cases de 8 m de fons."""
    z1, z2, eave = 4.6, 8.5, 18.6
    wave = lambda x, z: 0.10 * sin(x * 1.5 + z * 0.5) + 0.07 * sin(z * 1.3 + x)

    # Baixos i pis noble: pedra modelada com carn sobre ossos
    def low(u, z, o):
        w = wave(u, z) * 0.7
        w += 0.95 * max(0.0, 1 - (abs(u) / 4.7) ** 4) * max(0.0, 1 - ((z - 6.35) / 2.0) ** 4) ** 0.7
        w += 0.35 * 2.718 ** (-((z - z1 - 0.1) / 0.35) ** 2) + 0.28 * max(0.0, 1 - z / 1.0) ** 2
        return Vector((u, FRONT - w - o, z))
    lows = [(-4.3, -1.75, 0.0, 3.3), (-1.15, 1.15, 0.0, 3.5), (1.75, 4.3, 0.0, 3.3), (-2.05, 2.05, 5.35, 7.55), (-4.25, -2.55, 5.55, 7.35), (2.55, 4.25, 5.55, 7.35)]
    us = grid(-W, W, 0.5, [v for h in lows for v in h[:2]], 0.22)
    skin(low, us, [0, 0.4, 1.0, 2.2, 3.3, 3.5, 4.0, 4.4, 4.7, 5.0, 5.35, 5.55, 6.4, 7.35, 7.55, 7.9, 8.2, z2], lows, 0.45, MONT, shade=60)
    soft_corners(low, lows[:3], 0.85, 0.43, MONT, n=5)
    soft_corners(low, lows[3:], 0.72, 0.43, MONT, low=True, n=5)
    bars([([low(u + dx, z, 0.02) for dx, z in pts], (0, -1, 0)) for u, pts in ((0, [(2.12 * cos(t), 6.45 + 1.18 * sin(t)) for t in (tau * i / 20 for i in range(21))]),
          (-3.4, [(0.92 * cos(t), 6.45 + 0.98 * sin(t)) for t in (tau * i / 14 for i in range(15))]), (3.4, [(0.92 * cos(t), 6.45 + 0.98 * sin(t)) for t in (tau * i / 14 for i in range(15))]))], 0.20, BONE, 0.14, shade=60)
    for h, c in ((lows[3], 4), (lows[4], 2), (lows[5], 2)):
        pane(low, h, -0.36, c, 1, JOINERY, GLASS, 0.07, 4)
        pane(low, (h[0], h[1], h[3] - 0.62, h[3]), -0.30, c * 2, 1, JOINERY, "MAT_StainedBlue", 0.045, 4)
    for x in (-1.05, 1.05, -3.4, 3.4):
        q = low(x, 6.4, -0.12)
        bone(x, q.y, 5.38 if abs(x) < 2 else 5.58, 7.54 if abs(x) < 2 else 7.34, 0.12)
    for x in (-4.62, -1.45, 1.45, 4.62):
        q = low(x, 1.5, 0.10)
        bone(x, q.y, 0.0, 3.55, 0.24)
        ball(0.42, (x, q.y, 3.70), BONE, (1.0, 0.9, 0.55), 12)
        solid((0.5, 0.6, 3.6), (x, q.y, 1.8))
    # Botigues tapiades amb fusta i porta de casa
    for s in (-1, 1):
        f("s", s * 3.02, 5.52, 1.65, 2.52, 0.05, 3.28, DARK, 0.0)
        for i in range(8 if s < 0 else 6):
            f("s", s * 3.02 + 0.02 * (i % 3), 5.555 + 0.015 * (i % 2), (0.22 + i * 0.30 if s < 0 else 1.75 + i * 0.28), 2.54, 0.04, 0.25, PLANKG, 0.0)
    leaf("s", 0, 5.58, 0, 2.28, 2.65, JOINERY)
    f("s", 0, 5.56, 3.05, 2.28, 0.03, 0.85, "MAT_StainedBlue", 0.0)
    f("s", 0, 5.60, 2.68, 2.3, 0.10, 0.09, JOINERY, 0.0)
    anchor("door", (0, -6.4, 0), 0, 2.2, 2.6)

    # Façana de trencadís amb discos de ceràmica
    def high(u, z, o):
        return Vector((u, FRONT - wave(u, z) - 0.55 * max(0.0, (z - eave + 0.9) / 0.9) ** 2 - o, z))
    fl = 3.3
    wins = [(u - 0.62, u + 0.62, z2 + fl * k + 0.35, z2 + fl * k + 2.55) for k in range(3) for u in (-3.35, 0.0, 3.35)]
    skin(high, grid(-W, W, 0.8, [v for h in wins for v in h[:2]], 0.3), sorted({z2 - 0.02, eave - 0.5, eave - 0.2, eave} | {round(z2 + fl * k + d, 3) for k in range(3) for d in (0.35, 1.4, 2.55, 3.0)}), wins, 0.40, TREN, shade=55)
    soft_corners(high, wins, 0.40, 0.38, TREN, n=3)
    rng = Random(4)
    for i, h in enumerate(wins):
        pane(high, h, -0.32, 2, 2 if i % 2 else 1, JOINERY, GLASS if i % 4 else DARKG, 0.08, 1)
        c = (h[0] + h[1]) / 2
        q = high(c, h[2], 0)
        mask(c, -q.y - 0.02, h[2] - 0.05, 1.72 if abs(c) > 1 else 1.9)
        bars([([high(c + dx, z, 0.02) for dx, z in [(0.70, h[2]), (0.72, h[3] - 0.35), (0.52, h[3] + 0.02), (0, h[3] + 0.14), (-0.52, h[3] + 0.02), (-0.72, h[3] - 0.35), (-0.70, h[2])]], (0, -1, 0))], 0.15, BONE, 0.12, shade=60)
    kinds = (BONE, "MAT_KcScaleBlue", "MAT_KcScaleGreen", "MAT_KcScaleYellow")
    for i in range(34):
        u, z = rng.uniform(-4.7, 4.7), rng.uniform(z2 + 0.3, eave - 0.6)
        if all(not (h[0] - 0.3 < u < h[1] + 0.3 and h[2] - 0.6 < z < h[3] + 0.3) for h in wins):
            r = rng.uniform(0.10, 0.20)
            q = high(u, z, 0)
            turn([(r, -0.05), (r, 0.03), (r * 0.6, 0.06), (0, 0.06)], kinds[i % 4], tuple(q), (pi / 2, 0, 0), segs=9, angle=60)

    # Teulada: llom arquejat, amb filades d'escates que canvien de color de la cua al cap
    spine = lambda x: 21.0 + 1.35 * sin((x + 5.0) * 0.36) + 0.35 * sin(x * 1.25 + 0.6)
    belly = lambda x: eave - 0.05 + 0.32 * sin(x * 1.05 + 1.0)
    rows = 7

    def hide(x, t, o):
        """t: 0 al ràfec, 1 al carener."""
        yb, zb, zs = FRONT - 0.78, belly(x), spine(x)
        y = yb + 3.5 * (t ** 1.25)
        z = zb + (zs - zb) * sin(pi / 2 * t) ** 0.85
        return Vector((x, y - o * (1 - t * 0.8), z + o * (0.3 + t * 0.7)))
    bands = ((-5.0, -3.4, "MAT_KcScaleGreen"), (-3.4, -1.3, "MAT_KcScaleBlue"), (-1.3, 1.2, "MAT_KcScaleGreen"), (1.2, 3.4, "MAT_KcScaleYellow"), (3.4, 5.0, "MAT_KcScaleGreen"))
    for j, (a, b, m) in enumerate(bands):
        n = max(3, round((b - a) / 0.42))
        for r in range(rows):
            # Cada filada munta sobre la de sota i fa puntes rodones
            t0, t1 = r / rows - 0.02, (r + 1) / rows + 0.02
            pts = []
            for i in range(n * 2 + 1):
                x = a + (b - a) * i / (n * 2)
                pts.append((x, t0 - (0.028 if (i + r) % 2 else 0.0)))
            add(loft([[hide(x, max(0.0, t), 0.10), hide(x, max(0.0, t) + 0.001, 0.02), hide(x, min(1.0, t1), 0.0), hide(x, min(1.0, t1), 0.035)] for x, t in pts], "Escates", m))
            L._shade(P[-1], 35.0)
    back = [[(x, FRONT - 0.78 + 3.5, spine(x) + 0.02), (x, FRONT + 5.4, spine(x) - 1.7), (x, FRONT + 6.4, eave + 0.05), (x, FRONT + 6.4, eave - 0.10), (x, FRONT + 1.0, eave - 0.10)] for x in (-5.0 + i * 0.625 for i in range(17))]
    L._shade(add(loft(back, "Llom", ROOF)), 40.0)
    f("s", 0, -3.0, eave - 0.06, 2 * W - 0.56, 5.4, 0.16, ROOF, 0.0)
    f("n", 0, 5.8, eave + 0.35, 2 * W - 0.2, 0.34, 0.8, CREAM, 0.0)
    f("n", 0, 5.8, eave + 0.78, 2 * W - 0.1, 0.44, 0.08, MONT, 0.0)
    # Espinada de boles i cadires de ceràmica
    for i in range(17):
        x = -4.85 + i * 0.606
        z, y = spine(x) + 0.10, FRONT + 2.72
        if i % 2:
            ball(0.27, (x, y, z + 0.08), ("MAT_KcScaleGreen", "MAT_KcScaleBlue", "MAT_KcScaleYellow")[i % 3], segs=10)
        else:
            turn([(0.20, -0.33), (0.29, -0.20), (0.24, 0.0), (0.29, 0.20), (0.20, 0.33)], TREN, (x, y, z), (0, pi / 2, 0), segs=10, angle=60)
    # Torreta amb bulb i brot de ferro
    tx, ty = -2.9, FRONT + 0.75
    turn([(0.62, 0), (0.78, 1.0), (0.70, 2.4), (0.66, 3.4), (0.92, 3.7), (0.86, 3.95), (0.66, 4.05)], TREN, (tx, ty, 18.2), segs=16, angle=50)
    for i in range(4):
        a = pi / 4 + pi / 2 * i
        with group((tx, ty, 20.5), (0, 0, a)):
            f("s", 0, 0.70, 0, 0.26, 0.10, 0.9, DARK, 0.02)
    lob = [[(tx + r * (1 + 0.07 * cos(6 * a)) * cos(a), ty + r * (1 + 0.07 * cos(6 * a)) * sin(a), 22.2 + z) for a in (tau * j / 24 for j in range(24))] for z, r in ((0, .62), (.35, .95), (.8, 1.02), (1.25, .74), (1.6, .36), (2.0, .20), (2.5, .15))]
    L._shade(add(loft(lob, "Bulb", BONE)), 60.0)
    ball(0.26, (tx, ty, 24.75), "MAT_KcScaleBlue", segs=10)
    bars([[Vector((tx, ty, 24.9)), Vector((tx + 0.1 * cos(a), ty + 0.1 * sin(a), 25.4)), Vector((tx + 0.42 * cos(a), ty + 0.42 * sin(a), 25.75))] for a in (0.4, 0.4 + tau / 3, 0.4 + 2 * tau / 3)] + [[Vector((tx, ty, 24.9)), Vector((tx, ty, 26.4))]], 0.06, IRON, caps=True)
    solid((1.6, 1.6, 5.5), (tx, ty, 21.2))

    # Cos de la casa, mitgeres i darrere amb galeria
    for s in (-1, 1):
        f("s", s * (W - 0.15), -0.27, eave / 2, 0.30, 11.5, eave, BRICK, 0.0)
        for z in (z1, z2, z2 + fl, z2 + 2 * fl):
            f("s", s * (W + 0.002), -0.27, z, 0.04, 11.2, 0.20, MONT, 0.0)
        patch("e" if s > 0 else "w", 1.5, W + 0.0, 12.5, 4.5, 3.4, 5 + s, CREAM)
        for x in (1.7, 3.6):
            chimney(P, s * x, 2.6 + 0.5 * s, eave - 0.1, eave + 1.7, BRICK, 0.55)
    holes = [(u, z2 + fl * k + 1.45, 2.6, 2.2) for k in range(-1, 3) for u in (-3.2, 0, 3.2)] + [(-2.6, 1.7, 2.2, 1.8), (2.4, 1.15, 1.1, 2.3)]
    holes = [(u, z if z > 4.6 else z, w, h) for u, z, w, h in holes]
    add(wall("n", -W + 0.31, W - 0.31, 0, eave, 5.6, 5.98, CREAM, holes, None, 0.0))
    for i, (u, z, w, h) in enumerate(holes[:-1]):
        if w > 2.5:
            window(P, "n", u, z, w, h, 5.72, GLASS if i % 5 else DARKG, JOINERY, 4, 2, MONT, 0.0)
        else:
            opening("n", (u, z, w, h), 5.98, "reixa")
    doorway("n", 2.4, 5.98, 1.1, 2.3)
    for k in range(4):
        z = z2 + fl * (k - 1)
        f("n", 0, 6.45, z - 0.06, 9.2, 0.95, 0.14, MONT, 0.0)
        q = [place("n", u, o, 0)[:2] for u, o in ((-4.55, 5.98), (-4.55, 6.86), (4.55, 6.86), (4.55, 5.98))]
        forja(q[::-1], z, 0.98, 0.30, FERRO, 0, None, posts=True)
    solid((9.2, 0.95, 14.0), (0, 6.45, 12.0))
    patch("n", -3.0, 5.98, 4.0, 2.6, 1.0, 9)
    patch("n", 1.6, 5.98, 17.9, 1.8, 0.9, 10)
    solid((2 * W, 11.9, eave), (0, -0.02, eave / 2))
    solid((2 * W, 5.0, 2.4), (0, -2.6, eave + 1.2))
    solid((3.6, 0.8, 2.2), (0, -6.4, 6.4))
    # Cofa de vigia darrere del llom i bandera d'illa
    for x in (0.4, 1.9):
        for y in (0.2, 1.6):
            add(L.box((0.09, 0.09, 5.2), (x, y, eave + 2.4), mat_name=TIMBER, bevel=0.0))
    f("s", 1.15, -0.9, eave + 4.1, 1.9, 1.8, 0.08, PLANKG, 0.0)
    for face, o in (("s", -0.15), ("n", 1.65)):
        for z in (4.45, 4.75, 5.0):
            f(face, 1.15, o, eave + z, 1.8, 0.03, 0.2, PLANKG, 0.0)
    ladder("n", 1.15, 1.66, eave - 1.0, eave + 5.0)
    island_pole(1.9, 0.2, eave + 4.9, 2.6, "verd", 1.6, 1.0, 0.3, 2)
    anchor("npc", (1.15, 0.9, eave + 4.14))
    anchor("light", (0, -6.9, 3.9))
