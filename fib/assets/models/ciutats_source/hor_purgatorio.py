"""Segona Gran Horda, El Purgatorio: creus, ciris fosos, cadenes, cendra i teles morades i negres.

Fan processons cada nit: tot el que és d'ells regalima cera i es pot arrossegar o penjar.
"""
from hor_parts import *  # noqa: F401,F403
from hor_parts import A


def scrap_cross(loc, h=1.2, w=0.7, t=0.07, mat=RUST, yaw=0.0, lean=0.0):
    """Creu de dos ferros lligats; `loc` és el peu."""
    with group(loc, (0, lean, yaw)):
        A.beam((0, 0, 0), (0, 0, h), t, t, mat)
        A.beam((-w / 2, -t * 0.7, h * 0.70), (w / 2, -t * 0.7, h * 0.74), t, t, mat)
        lash((0, -t * 0.35, h * 0.72), (0.7, 0, 0.7), t * 1.05, t * 1.4, IRON)


def capirot(loc, h=0.85, mat=PURPLE, yaw=0.0, lean=0.12):
    """Caputxa de penitent penjada, amb els dos forats dels ulls."""
    with group(loc, (lean, lean * 0.4, yaw)):
        rows = []
        for t, r, b in ((-0.42, 0.215, 0.9), (-0.25, 0.185, 0.85), (0.0, 0.140, 0.95), (0.3, 0.105, 1.0), (0.62, 0.060, 1.0), (1.0, 0.012, 1.0)):
            rows.append([(r * cos(tau * j / 14) * (1 + (0.16 * (t < 0)) * sin(j * 2.6)), r * b * sin(tau * j / 14) * (1 + (0.16 * (t < 0)) * cos(j * 3.1)), h * t + (0.04 * sin(j * 1.7) if t < -0.4 else 0)) for j in range(14)])
        L._shade(add(loft(rows, "Caputxa", mat)), 70.0)
        for q in (-1, 1):
            ball(0.026, (q * 0.052, -0.128, 0.015), DARK, (1, 0.5, 0.75), 8)


def padlock(loc, s=1.0, rot=(0, 0, 0), mat=GOLD):
    """Cadenat: cos bombat, arc i forat de la clau. `loc` és el mig del cos i `s` = 1 fa 10 cm."""
    with group(loc, rot, s):
        if s < 2:
            box((0.085, 0.034, 0.075), (0, 0, 0), mat, 0.006)
            pipe([(-0.028, 0, 0.030), (-0.028, 0, 0.085), (0.028, 0, 0.085), (0.028, 0, 0.030)], 0.007, STEEL, 0.026, 5, 2)
        else:
            box((0.090, 0.034, 0.080), (0, 0, 0), mat, 0.006)
            pipe([(-0.029, 0, 0.030), (-0.029, 0, 0.098), (0.029, 0, 0.098), (0.029, 0, 0.030)], 0.0085, RAIL, 0.028, 10, 5)
            for q in (-1, 1):
                box((0.094, 0.040, 0.008), (0, 0, q * 0.032), RUST, 0.001)
                for x in (-0.037, 0.037):
                    ball(0.0035, (x, -0.0205, q * 0.032), RAIL, segs=6)
            turn([(0, 0), (0.014, 0), (0.014, 0.003), (0.009, 0.004), (0, 0.004)], RAIL, (0, -0.016, 0.004), (pi / 2, 0, 0), 14)
            box((0.004, 0.004, 0.016), (0, -0.0195, 0.000), DARK, 0.0)
            ball(0.0045, (0, -0.0190, 0.008), DARK, (1, 0.7, 1), 8)


@asset("HOR_AltarCirios", "Altar de ciris fosos", "interior", "horda", budget=23000)
def altar():
    """Altar de 3,2 m: motors, lloses i calaixos colgats de cera, amb una corona de ferros al darrere."""
    rng = Random(3)
    tiers = ((3.2, 1.55, 0.0, 0.42, 0.0, "MAT_KcStoneSmoked"), (2.5, 1.10, 0.42, 0.40, 0.18, CAST), (1.7, 0.74, 0.82, 0.38, 0.32, "MAT_KcStoneSmoked"))
    for w, d, z, h, y, mat in tiers:
        n = 3 if w > 2 else 2
        for i in range(n):
            ww = w / n
            box((ww - 0.02, d - rng.uniform(0, 0.08), h + rng.uniform(-0.02, 0.0)), (-w / 2 + ww * (i + 0.5), y, z + h / 2), mat if (i + int(z * 5)) % 2 == 0 else SLEEPER, 0.02, (0, 0, rng.uniform(-0.015, 0.015)))
        solid((w, d, h), (0, y, z + h / 2))
        for k in range(2):
            drips("s", -w / 2 + 0.03 + k * w / 2, -w / 2 - 0.03 + (k + 1) * w / 2, -(y - d / 2) + 0.03, z + h, h * 0.85, int(z * 10) + k, step=0.055)
        for face, o in (("e", w / 2 + 0.01), ("w", w / 2 + 0.01)):
            drips(face, y - d / 2 + 0.06, y + d / 2 - 0.06, o + 0.02, z + h, h * 0.7, int(z * 10) + 5)
        box((w - 0.12, d - 0.10, 0.035), (0, y, z + h + 0.004), WAX, 0.012)
    drips("n", -1.5, 1.5, 0.80, 0.42, 0.3, 8, step=0.08)
    drips("n", -1.15, 1.2, 0.75, 0.82, 0.3, 9, step=0.08)
    # Sagrari: bloc de motor amb foc rere la reixa
    z = 1.21
    box((0.72, 0.50, 0.56), (0, 0.36, z + 0.28), CAST, 0.03)
    for i in range(4):
        cyl(0.075, 0.10, (-0.26 + 0.173 * i, 0.36, z + 0.60), RUST, segs=10)
    box((0.40, 0.03, 0.34), (0, 0.115, z + 0.27), FIRE, 0.0)
    for i in range(6):
        box((0.022, 0.05, 0.40), (-0.18 + 0.072 * i, 0.10, z + 0.27), RUST, 0.0)
    for q in (-1, 1):
        box((0.46, 0.06, 0.05), (0, 0.10, z + 0.27 + q * 0.20), RUST, 0.0)
        pipe([(q * 0.34, 0.36, z + 0.30), (q * 0.55, 0.40, z + 0.35), (q * 0.62, 0.45, z + 0.95), (q * 0.50, 0.50, z + 1.35)], 0.045, RAIL, 0.12, 8)
    # Creu i corona de ferros
    c = Vector((0, 0.56, z + 1.55))
    A.beam((0, 0.56, z + 0.4), (0, 0.56, z + 2.45), 0.11, 0.09, MELT)
    A.beam((-0.62, 0.52, z + 1.78), (0.62, 0.52, z + 1.84), 0.10, 0.09, MELT)
    ring(0.58, 0.030, c + Vector((0, 0.02, 0.25)), RUST, (pi / 2, 0, 0), 26, 6)
    for i in range(20):
        a = tau * i / 20 + 0.08
        d = Vector((cos(a), 0, sin(a)))
        spike(c + Vector((0, 0.03, 0.25)) + d * 0.55, c + Vector((0, 0.03, 0.25)) + d * (0.95 + 0.22 * (i % 2) + 0.05 * rng.random()), 0.020, GOLD if i % 2 else RAIL, 0.25, 5)
    bull_skull((0, 0.40, z + 1.88), 0.62, 0.0, 0.9, tilt=0.15)
    hang([(-0.60, 0.46, z + 1.83), (-0.2, 0.44, z + 1.62), (0.2, 0.44, z + 1.60), (0.60, 0.46, z + 1.88)], lambda a: 0.85 - 0.45 * sin(pi * a), PURPLE, folds=4, deep=0.04, seed=3, torn=0.2)
    for q in (-1, 1):
        chain((q * 0.58, 0.50, z + 1.78), (q * 1.35, 0.30, 0.86), 0.18, 0.085)
    # Drap frontal i cadena que el creua
    hang([(-0.70, -0.86, 0.455), (0, -0.87, 0.455), (0.75, -0.86, 0.455)], 0.40, BLACK, folds=4, deep=0.03, seed=5, torn=0.35)
    # Ciris: densos a dalt, escampats a baix
    spots = []
    for w, d, z_, h, y, _ in tiers:
        n = int(w * 4.6)
        for i in range(n):
            x = -w / 2 + 0.10 + (w - 0.2) * (i + rng.uniform(0.2, 0.8)) / n
            yy = y - d / 2 + rng.uniform(0.07, 0.30 if z_ < 0.8 else 0.2)
            if z_ > 0.8 and abs(x) < 0.42:
                yy = y - d / 2 + 0.07
            spots.append((x, yy, z_ + h + 0.012))
    rng.shuffle(spots)
    candles(spots, 4, 0.75, (0.026, 0.055), (0.10, 0.46))
    for i, a in enumerate((3.4, 3.9, 4.5, 5.1, 5.7)):
        candle(1.85 * cos(a), 0.1 + 1.15 * sin(a), 0.0, 0.05, 0.16 + 0.05 * (i % 3), i != 2, 50 + i)
    ash_bed(0, -0.25, 1.75, 0.05, ASH, 2)
    anchor("light", (0, -0.9, 1.35))
    anchor("light", (0, -0.3, 2.3))
    anchor("npc", (0, -1.6, 0), 180)


@asset("HOR_PasoProcesional", "Pas processional amb rodes", "vehicle", "horda", budget=26000)
def paso():
    """Tron de Setmana Santa de 5,4 × 2,3 m i 4,4 m d'alt, muntat sobre quatre rodes de cotxe."""
    rng = Random(5)
    zd = 1.12
    for y in (-1.6, 1.65):
        cyl(0.05, 1.9, (0, y, 0.34), RUST, (0, pi / 2, 0), 8)
        box((1.4, 0.14, 0.55), (0, y, 0.68), SLEEPER, 0.0)
        for q in (-1, 1):
            A.tyre((q * 1.00, y, 0.325), (0, pi / 2, 0), 0.34, 0.21)
            rim_wheel(q * 1.03, y, 0.325, 0.21, q)
    for q in (-1, 1):
        ibeam((q * 0.62, -3.15, zd - 0.20), (q * 0.62, 3.05, zd - 0.20), 0.18, 0.14, MELT)
    box((2.2, 5.0, 0.12), (0, 0, zd - 0.05), SLEEPER, 0.01)
    # Canastell daurat amb motllures i clavat de matrícules
    for face, half, o in (("s", 1.12, 2.52), ("n", 1.12, 2.52), ("e", 2.52, 1.12), ("w", 2.52, 1.12)):
        moulding(face, -half, half, o, zd - 0.08, ((0.05, 0.0), (0.11, 0.04), (0.06, 0.10), (0.04, 0.24), (0.11, 0.30), (0.13, 0.36), (0.05, 0.38)), GOLD, True)
        n = round(half * 2 / 0.62)
        for i in range(n):
            u = -half + 2 * half * (i + 0.5) / n
            turn([(0, 0), (0.095, 0), (0.095, 0.02), (0.05, 0.05), (0, 0.06)], (RED, RAIL)[i % 2], place(face, u, o + 0.04, zd + 0.10), (pi / 2, 0, {"s": 0, "e": pi / 2, "n": pi, "w": -pi / 2}[face]), 7)
        # Faldó morat amb serrell daurat
        u1 = half + 0.03
        hang([place(face, -u1, o + 0.015, zd - 0.05), place(face, 0, o + 0.02, zd - 0.05), place(face, u1, o + 0.015, zd - 0.05)], 0.80, PURPLE, Vector(place(face, 0, 1, 0)), round(half * 3), 0.035, 4, 0.10, nv=2)
    solid((2.3, 5.1, 1.35), (0, 0, 0.72))
    for x in (-0.62, 0.62):       # barres per empènyer
        for q in (-1, 1):
            lash((x, q * 3.0, zd - 0.20), (0, 1, 0), 0.13, 0.24, HIDE)
    zt = zd + 0.30
    box((2.12, 4.92, 0.08), (0, 0, zt - 0.06), BLACK, 0.0)
    # Pal·li: vuit varals primes, sostre bombat i bambolines
    top = 4.40
    for q in (-1, 1):
        for i in range(4):
            y = -2.30 + 1.533 * i
            turn([(0, 0), (0.075, 0), (0.075, 0.05), (0.030, 0.12), (0.026, 1.0), (0.045, 1.04), (0.026, 1.08), (0.022, top - zt), (0, top - zt)], GOLD if (i + q) % 3 else RAIL, (q * 0.98, y, zt - 0.03), segs=8)
        for y in (-2.32, 2.32):
            horn((q * 1.02, y, top + 0.05), (q * 1.42, y * 1.10, top + 0.75), 0.075, (q * 0.14, 0, -0.10), BONE, 7)
    for q in (-1, 1):
        A.beam((q * 0.98, -2.42, top), (q * 0.98, 2.42, top), 0.07, 0.08, GOLD)
        A.beam((-1.05, q * 2.36, top), (1.05, q * 2.36, top), 0.08, 0.07, GOLD)
    sheet(lambda u, v: ((u - 0.5) * 2.16, (v - 0.5) * 4.86, top + 0.03 + 0.30 * sin(pi * u) ** 0.7 * (0.55 + 0.45 * sin(pi * v)) - 0.06 * sin(pi * u) * sin(v * tau * 1.5) ** 2), 10, 12, 0.02, PURPLE, 60.0)
    for q in (-1, 1):       # timpans que tanquen la volta
        sheet(lambda u, v, q=q: ((u - 0.5) * 2.10, q * (2.36 + 0.02 * sin(u * 9)), top - 0.01 + v * (0.05 + 0.30 * sin(pi * u) ** 0.7 * 0.55)), 10, 2, 0.02, BLACK, 60.0)
        bull_mark("n" if q > 0 else "s", 0, 2.39, top + 0.10, 0.22, GOLD, 0.006, 0.02)
    for face, half, o in (("s", 1.04, 2.42), ("n", 1.04, 2.42), ("e", 2.38, 1.03), ("w", 2.38, 1.03)):
        n = round(half * 2 / 0.40)
        out = Vector(place(face, 0, 1, 0))
        hang([place(face, half * (i / 6 - 1), o, top + 0.03) for i in range(13)], lambda a, n=n: 0.30 + 0.22 * abs(sin(pi * a * n)), BLACK, out, 4 if n == 12 else n, 0.006, 6, 0.0, nv=2)
        f(face, 0, o + 0.02, top - 0.03, half * 2, 0.03, 0.05, GOLD, 0.0)
        for i in range(n):
            ball(0.032, place(face, -half + 2 * half * (i + 0.5) / n, o + 0.004, top - 0.475), GOLD, segs=5)
    # Imatge: una santa robada, amb mantell i aurèola de serra circular
    for i, (w, h) in enumerate(((1.25, 0.18), (0.95, 0.16))):
        box((w, w, h), (0, 0.85, zt - 0.03 + 0.17 * i + h / 2), GOLD if i == 0 else SLEEPER, 0.02)
    zf = zt + 0.30
    robed((0, 0.85, zf - 0.01), 0.0, 0.98, "MAT_KcStoneAlabaster", 1800, False)
    head = Vector((0.03, 0.80, zf + 1.78))

    def mantle(u, v):
        a = (u - 0.5) * pi * 1.12 + pi / 2
        t = v
        r = 0.20 + 0.42 * t ** 1.2 + 0.03 * sin(u * 34) * t
        y = 0.85 + sin(a) * r * (1.0 + 1.1 * max(0.0, t - 0.55) * max(0.0, sin(a)) ** 2 * 2.2)
        return (cos(a) * r * 0.98, y, zf + 1.96 - 1.88 * t ** 0.9 + (0.0 if t < 0.95 else -0.02))
    sheet(mantle, 22, 8, 0.02, PURPLE, 70.0)
    turn([(0.17, -0.012), (0.36, -0.010), (0.36, 0.010), (0.17, 0.012), (0.17, -0.012)], RAIL, head + Vector((0, 0.12, 0.05)), (pi / 2, 0, 0), 20)
    for i in range(14):
        a = pi * (i + 0.5) / 14 - 0.0
        d = Vector((cos(a), 0, sin(a)))
        spike(head + Vector((0, 0.12, 0.05)) + d * 0.33, head + Vector((0, 0.12, 0.05)) + d * (0.52 + 0.10 * (i % 2)), 0.017, GOLD, 0.15, 4)
    A.beam((0, 1.02, zf + 0.8), (0, 0.95, zf + 1.95), 0.05, 0.05, RUST)
    chain((-0.20, 0.60, zf + 1.05), (0.24, 0.60, zf + 1.08), 0.28, 0.07)
    solid((0.9, 0.9, 2.2), (0, 0.85, zt + 1.1))
    # Candeler: files de ciris que pugen cap a la imatge
    spots = []
    for r in range(4):
        y, z = -2.12 + 0.52 * r, zt - 0.02 + 0.13 * r
        if r:
            box((1.62, 0.36, 0.13 * r + 0.04), (0, y, zt - 0.04 + 0.065 * r), SLEEPER, 0.0)
        drips("s", -0.8, 0.8, -y + (0.20 if r else 0.24), z + 0.018, 0.10, r, step=0.07) if r else None
        spots += [(-0.66 + 0.22 * i + rng.uniform(-0.03, 0.03), y + rng.uniform(-0.05, 0.05), z + 0.01) for i in range(7)]
    rng.shuffle(spots)
    candles(spots, 7, 0.85, (0.024, 0.036), (0.30, 0.55))
    for q in (-1, 1):
        bull_skull((q * 0.72, 2.10, zt + 0.55), 0.55, pi + q * 0.2)
        A.beam((q * 0.72, 2.05, zt - 0.05), (q * 0.72, 2.02, zt + 0.6), 0.05, 0.05, SLEEPER)
        chain((q * 1.12, -2.45, zd + 0.02), (q * 1.12, 2.45, zd + 0.0), 0.35, 0.26)
    scrap_cross((0, 1.95, zt - 0.05), 2.1, 1.0, 0.075, RUST)
    solid((2.2, 5.0, 0.3), (0, 0, top + 0.1))
    anchor("light", (0, -1.4, zt + 0.9))
    anchor("light", (0, 0.1, zt + 1.5))


@asset("HOR_CruzVigas", "Creu de bigues", "infra", "horda", budget=16500)
def cruz():
    """Creu de 7,4 m feta amb bigues d'un forjat, ventada amb cables i amb un sudari morat."""
    rng = Random(8)
    ibeam((0, 0.05, 0), (0.10, 0.0, 7.4), 0.44, 0.34, MELT, 0.045, up=(0, 1, 0))
    ibeam((-2.15, -0.17, 5.15), (2.25, -0.20, 5.42), 0.40, 0.30, RUST, 0.04)
    for a, b in (((-0.75, -0.02, 5.2), (0.07, -0.02, 4.35)), ((0.85, -0.02, 5.25), (0.07, -0.02, 4.35))):
        A.beam(a, b, 0.10, 0.12, RUST)
    for q in (-1, 1):
        box((0.10, 0.12, 0.62), (0.07 + q * 0.21, -0.18, 5.29), RAIL, 0.0)
    for i in range(3):       # cadena que lliga el creuer i tomba per darrere del pal
        za, zb = ((5.54, 5.06), (5.06, 5.54), (5.40, 4.96))[i]
        chain((-0.28, -0.345, za), (0.42, -0.350, zb), 0.0, 0.13)
        chain((-0.29, -0.33, za), (-0.17, 0.24, za - 0.12), 0.0, 0.13)
        chain((0.43, -0.33, zb), (0.32, 0.24, zb - 0.12), 0.0, 0.13)
        chain((-0.17, 0.26, za - 0.12), (0.32, 0.26, zb - 0.12), 0.02, 0.13)
    # Anell de ferros corrugats, com una creu celta mal feta
    ring(0.98, 0.032, (0.07, 0.10, 5.27), RUST, (pi / 2, 0, 0), 30, 6)
    for i in range(12):
        t = tau * i / 12 + 0.26
        d = Vector((cos(t), 0, sin(t)))
        c_ = Vector((0.07, 0.10, 5.27))
        spike(c_ + d * 0.94, c_ + d * (1.30 + 0.16 * (i % 2)), 0.026, RAIL if i % 2 else RUST, 0.2, 5)
    # Sudari
    hang([(-1.75, -0.36, 5.375), (-0.9, -0.39, 5.08), (0.08, -0.43, 4.80), (1.0, -0.40, 5.18), (1.85, -0.39, 5.60)], lambda a: 1.0 + 1.15 * abs(2 * a - 1) ** 1.5, PURPLE, folds=7, deep=0.09, seed=5, torn=0.3, nv=8)
    for x, z in ((-1.75, 5.375), (1.85, 5.60)):
        sheet(lambda u, v, x=x, z=z: (x - 0.16 + 0.32 * u, -0.37 + 0.40 * v, z - 0.004 + 0.02 * sin(pi * v)), 4, 4, 0.014, PURPLE)
    # Corona de filferro i punxes
    c = Vector((0.09, -0.02, 6.55))
    for k in range(3):
        pipe([c + Vector((0.42 * cos(t), 0.42 * sin(t), 0.07 * sin(t * 3 + k * 2) + 0.05 * k)) for t in [tau * j / 18 for j in range(19)]], 0.017, RUST, 0.03, 5, 1)
    for i in range(16):
        a = tau * i / 16
        p = c + Vector((0.42 * cos(a), 0.42 * sin(a), 0.05))
        spike(p, p + Vector((0.24 * cos(a), 0.24 * sin(a), rng.uniform(-0.15, 0.18))), 0.017, RAIL, 0.1, 4)
    A.beam((-0.40, 0, 6.58), (0.54, 0, 6.58), 0.05, 0.05, RUST)
    A.beam((0.09, -0.42, 6.60), (0.09, 0.42, 6.60), 0.05, 0.05, RUST)
    # Fanals i cadenes que pengen dels braços
    for x, l, kind in ((-1.95, 1.5, 0), (-1.25, 0.8, 1), (1.35, 0.9, 1), (2.05, 1.7, 0)):
        z = 5.10 + 0.0614 * (x + 2.15)
        chain((x, -0.18, z), (x, -0.18, z - l), 0.0, 0.13)
        if kind:
            ring(0.10, 0.016, (x, -0.18, z - l - 0.09), IRON, (pi / 2, 0, 0.3), 12, 5)
            continue
        zz = z - l
        turn([(0, 0.02), (0.05, 0), (0.17, -0.10), (0.15, -0.10), (0, -0.03)], RUST, (x, -0.18, zz), segs=8)
        for j in range(4):
            a = tau * j / 4 + 0.4
            bar((x + 0.14 * cos(a), -0.18 + 0.14 * sin(a), zz - 0.09), (x + 0.14 * cos(a), -0.18 + 0.14 * sin(a), zz - 0.42), 0.014, 0.014, RUST, 0)
        turn([(0, 0), (0.16, 0), (0.17, 0.05), (0, 0.04)], RUST, (x, -0.18, zz - 0.45), segs=8)
        candle(x, -0.18, zz - 0.41, 0.055, 0.17, True, int(x * 9))
        anchor("light", (x, -0.4, zz - 0.3))
    # Peu: formigó, runa, ciris i vents
    box((1.35, 1.15, 0.55), (0.02, 0.04, 0.24), "MAT_KcConcreteStained", 0.04, (0.02, 0.03, 0.15))
    box((0.95, 0.85, 0.35), (0.04, 0.04, 0.66), "MAT_KcStoneSmoked", 0.04, (0.0, -0.03, -0.2))
    drips("s", -0.42, 0.46, 0.41, 0.84, 0.32, 5)
    drips("s", -0.60, 0.62, 0.58, 0.52, 0.38, 6)
    rock_heap(rng, [(0.95 * cos(a), 0.05 + 0.85 * sin(a), 0) for a in (0.3, 1.1, 1.9, 2.8, 3.5, 5.9)], ("MAT_KcConcreteStained", ASH), (0.3, 0.5))
    ash_bed(0, -0.1, 1.7, 0.08, ASH, 5)
    candles([(-0.36, -0.28, 0.83), (-0.20, -0.33, 0.83), (0.26, -0.31, 0.83), (0.42, -0.26, 0.83), (-0.52, -0.42, 0.51), (0.10, -0.47, 0.51), (0.50, -0.43, 0.51), (-0.25, -0.46, 0.51)] +
            [(1.05 * cos(a), 1.0 * sin(a) - 0.05, 0.04) for a in (3.7, 4.1, 4.5, 4.9, 5.4)], 11, 0.85, (0.03, 0.055), (0.14, 0.42))
    for x, y in ((-2.0, 1.5), (2.1, 1.45), (0.1, 2.2)):
        cable((0.08, 0.10, 6.3), (x, y, 0.10), 0.06, 0.016, STEEL)
        spike((x * 1.04, y * 1.04, 0.35), (x * 0.96, y * 0.96, -0.05), 0.035, RAIL, 0.12, 5)
    solid((1.4, 1.2, 0.85), (0, 0, 0.42))
    solid((0.42, 0.46, 6.5), (0.05, 0, 4.0))
    solid((4.4, 0.36, 0.5), (0.05, -0.18, 5.28))
    anchor("light", (0, -1.1, 0.9))


def _bell(loc, r=0.78, mat="MAT_KcCopperGreen"):
    """Campana amb la llavi escantellat i una esquerda; `loc` és la nansa."""
    x, y, z = loc
    h = r * 1.75
    prof = [(r * 0.90, 0), (r, 0.02), (r * 0.97, r * 0.12), (r * 0.78, r * 0.42), (r * 0.62, r * 0.90), (r * 0.56, r * 1.25), (r * 0.44, r * 1.48), (r * 0.16, r * 1.56), (0, r * 1.56), (0, r * 1.48), (r * 0.36, r * 1.40), (r * 0.52, r * 0.90), (r * 0.72, r * 0.36), (r * 0.90, 0)]
    turn(prof, mat, (x, y, z - h), segs=28, angle=50)
    for k, q in ((0.16, 0.975), (0.24, 0.93), (1.18, 0.590)):
        ring(r * q, r * 0.022, (x, y, z - h + r * k), GOLD if k < 0.2 else mat, a=28, b=5)
    for a in (0, pi / 2):
        pipe([(x + r * 0.14 * cos(a), y + r * 0.14 * sin(a), z - h + r * 1.52), (x + r * 0.16 * cos(a), y + r * 0.16 * sin(a), z - 0.02), (x - r * 0.16 * cos(a), y - r * 0.16 * sin(a), z - 0.02), (x - r * 0.14 * cos(a), y - r * 0.14 * sin(a), z - h + r * 1.52)], r * 0.055, mat, 0.06, 7)
    crack = [(-0.30, 0.02), (-0.24, 0.22), (-0.33, 0.40), (-0.25, 0.62), (-0.29, 0.80)]
    pts = []
    for a, k in crack:
        kk = k * r
        rr = r * (0.97 - (k - 0.12) * 0.63 if k < 0.42 else 0.78 - (k - 0.42) * 0.333) if k > 0.12 else r
        pts.append(Vector((x + (rr + 0.004) * sin(a), y - (rr + 0.004) * cos(a), z - h + kk)))
    pipe(pts, 0.014, DARK, 0.0, 4, 1, 0.004)
    bar((x, y, z - h + r * 1.45), (x + 0.06, y, z - h + 0.05), 0.05, 0.05, IRON, 0)
    ball(r * 0.15, (x + 0.06, y, z - h + 0.02), CAST, segs=10)


@asset("HOR_CampanaGrua", "Campana penjada d'una grua", "infra", "horda", budget=16000)
def campana():
    """Campana robada d'1,6 m de boca penjada d'una ploma de grua de 9 m; la fan sonar a cops de biga."""
    rng = Random(4)
    # Plataforma de la grua: sabates, corona i cabina
    for q in (-1, 1):
        ibeam((q * 0.75, 0.2, 0.16), (q * 0.75, 4.0, 0.16), 0.32, 0.24, MELT)
        ibeam((-1.7, 2.1 + q * 1.5, 0.42), (1.7, 2.1 + q * 1.5, 0.42), 0.22, 0.20, RUST)
        for y in (0.6, 3.6):
            box((0.55, 0.5, 0.52), (q * 1.55, y, 0.26), "MAT_KcConcreteStained", 0.03, (0, 0, 0.1 * q))
    turn([(0, 0), (0.80, 0), (0.80, 0.08), (0.70, 0.10), (0.70, 0.24), (0.86, 0.26), (0.86, 0.34), (0, 0.34)], RUST, (0, 2.1, 0.50), segs=20)
    box((1.95, 2.5, 0.16), (0, 2.25, 0.90), OCHRE, 0.02)
    box((0.80, 1.15, 0.10), (-0.52, 1.75, 2.42), OCHRE, 0.02)
    for x in (-0.88, -0.16):
        for y in (1.22, 2.28):
            box((0.07, 0.07, 1.5), (x, y, 1.70), OCHRE, 0.0)
    box((0.72, 0.05, 0.75), (-0.52, 1.215, 1.33), OCHRE, 0.0)
    box((0.05, 1.05, 0.75), (-0.885, 1.75, 1.33), OCHRE, 0.0)
    box((0.68, 0.015, 0.62), (-0.52, 2.27, 2.05), "MAT_GlassDirty", 0.0)
    box((0.46, 0.44, 0.40), (-0.52, 1.85, 1.18), "MAT_CarSeat", 0.03)
    box((0.46, 0.10, 0.55), (-0.52, 2.08, 1.55), "MAT_CarSeat", 0.03)
    A.tin("w", 1.25, 2.28, 0.925, 1.72, ragged(1.95, 2.35, 3), TIN_RUST, 4)
    box((1.55, 0.75, 0.85), (0.1, 3.15, 1.40), RED, 0.03)      # contrapès
    box((1.75, 0.40, 0.55), (0.1, 3.62, 1.25), "MAT_KcConcreteStained", 0.03)
    for i in range(5):
        box((0.10, 0.03, 0.55), (-0.42 + 0.26 * i, 2.765, 1.40), DARK, 0.0)
    # Ploma de gelosia
    a0, b0 = Vector((0.42, 1.55, 1.05)), Vector((0.10, -1.35, 7.9))
    d = (b0 - a0)
    side = Vector((1, 0, 0))
    up_ = side.cross(d).normalized() * -1
    corner = lambda t, i, j: a0 + d * t + side * i * (0.36 - 0.18 * t) + up_ * j * (0.34 - 0.20 * t)
    n = 9
    for i in (-1, 1):
        for j in (-1, 1):
            add(bar3(corner(0, i, j), corner(1, i, j), 0.075, 0.075, OCHRE, 0.0))
    for k in range(n):
        t0, t1 = k / n, (k + 1) / n
        for (i0, j0), (i1, j1) in (((-1, -1), (1, -1)), ((1, -1), (1, 1)), ((1, 1), (-1, 1)), ((-1, 1), (-1, -1))):
            add(bar3(corner(t0, i0, j0), corner(t1, i1, j1), 0.034, 0.034, RUST if k % 3 else OCHRE, 0.0))
            add(bar3(corner(t1, i0, j0), corner(t1, i1, j1), 0.034, 0.034, OCHRE, 0.0))
    box((0.80, 0.5, 0.3), (0.42, 1.60, 1.05), CAST, 0.03)
    for q in (-1, 1):
        cable(corner(0.97, q, 1), (0.1 + q * 0.6, 3.3, 1.80), 0.08, 0.018, STEEL)
    # Politja, cable, ganxo i campana
    tip = b0 + Vector((0, -0.05, 0.0))
    turn([(0, -0.06), (0.22, -0.06), (0.17, -0.02), (0.17, 0.02), (0.22, 0.06), (0, 0.06)], CAST, tip, (0, pi / 2, 0), 16)
    zb = 4.55
    for q in (-1, 1):
        pipe([tip + Vector((q * 0.03, -0.18, 0)), (0.10 + q * 0.05, -1.58, zb + 0.55)], 0.016, STEEL, segs=5)
    box((0.26, 0.16, 0.34), (0.10, -1.58, zb + 0.45), OCHRE, 0.03)
    pipe([(0.10, -1.58, zb + 0.30), (0.10, -1.58, zb + 0.10), (0.22, -1.58, zb - 0.02), (0.12, -1.58, zb - 0.13), (0.0, -1.58, zb - 0.04)], 0.038, RAIL, 0.08, 8, 3, 0.018)
    _bell((0.10, -1.58, zb - 0.02), 0.80)
    # Biga que pica, penjada de cadenes des de la ploma
    ibeam((0.10, -0.52, 3.45), (0.12, 1.15, 3.55), 0.18, 0.16, RUST)
    A.tyre((0.10, -0.42, 3.45), (pi / 2, 0, 0), 0.24, 0.18)
    chain((0.10, -0.25, 3.52), corner(0.52, 0, 1), 0.0, 0.12)
    chain((0.12, 0.75, 3.60), corner(0.28, 0, 1), 0.0, 0.12)
    for q in (-1, 1):
        cable((0.12, 1.10, 3.48), (0.12 + 0.28 * q, 0.75, 1.15), 0.05, 0.014, ROPE)
    # Penitència al voltant
    hang([(-0.30, -0.84, 5.96), (0.12, -0.83, 5.93), (0.50, -0.84, 5.98)], 1.3, PURPLE, folds=2, deep=0.06, seed=2, torn=0.45)
    A.beam((-0.36, -0.77, 5.96), (0.56, -0.77, 5.98), 0.10, 0.14, SLEEPER)
    bull_skull((0.42, 0.95, 1.55), 0.85, 0.0)
    A.beam((0.42, 1.35, 1.35), (0.42, 0.95, 1.60), 0.08, 0.08, SLEEPER)
    ash_bed(0.1, -1.55, 1.25, 0.07, ASH, 6)
    candles([(0.10 + 1.0 * cos(t), -1.58 + 1.0 * sin(t), 0.035) for t in [tau * i / 13 for i in range(13)]], 5, 0.8, (0.03, 0.05), (0.12, 0.34))
    rock_heap(rng, [(-1.55, 0.05, 0), (1.7, 4.0, 0)], size=(0.3, 0.45))
    solid((3.7, 3.9, 0.95), (0, 2.1, 0.47))
    solid((1.95, 2.6, 1.0), (0, 2.45, 1.45))
    solid((1.5, 1.5, 1.4), (0.10, -1.58, 3.8))
    anchor("light", (0.10, -2.3, 0.6))
    anchor("npc", (0.12, 1.0, 1.0))


@asset("HOR_CadenadoPenitentes", "Cadenat de penitents", "carrer", "horda", budget=19000)
def cadenado():
    """Tram de 4 m: un cadenat d'1,1 m entre dos pals i cadenes on cada penitent deixa el seu; es resa de genolls."""
    rng = Random(9)
    for q in (-1, 1):
        ibeam((q * 1.72, 0.05, 0), (q * 1.66, 0.02, 2.75), 0.24, 0.20, MELT if q < 0 else RUST, up=(1, 0, 0))
        A.beam((q * 1.69, 0.03, 1.92), (q * 1.74, 0.95, 0.05), 0.09, 0.10, SLEEPER)
        rock_heap(rng, [(q * 1.72 + 0.28, -0.12, 0), (q * 1.72 - 0.25, 0.15, 0), (q * 1.72, 0.32, 0)], ("MAT_KcConcreteStained", ASH), (0.28, 0.42))
        spike((q * 1.66, 0.02, 2.6), (q * 1.70, 0.0, 3.25), 0.06, SLEEPER, 0.3)
        solid((0.4, 0.45, 2.75), (q * 1.70, 0.04, 1.37))
    ibeam((-1.95, 0.02, 2.52), (1.95, 0.02, 2.60), 0.20, 0.16, RUST)
    # El cadenat gran
    padlock((0, -0.06, 1.42), 10.5, (0, 0.06, 0.04), OCHRE)
    for q in (-1, 1):
        chain((q * 0.12, 0.0, 2.36), (q * 1.55, 0.0, 2.15), 0.10, 0.22, RAIL)
        chain((q * 0.44, -0.02, 1.20), (q * 1.58, 0.0, 0.72), 0.12, 0.20, RAIL)
    chain((-0.30, -0.32, 1.76), (0.32, -0.34, 1.10), 0.06, 0.15, MELT)
    # Cadenes plenes de cadenats petits
    for k, (z0, z1, sag) in enumerate(((2.02, 1.98, 0.32), (1.50, 1.58, 0.28))):
        for q in (-1, 1):
            a, b = Vector((q * 0.50, -0.02, z0 - 0.25 * k)), Vector((q * 1.60, 0.0, z1))
            chain(a, b, sag, 0.11)
            m = 7
            for i in range(m):
                t = (i + 0.6 + rng.uniform(-0.2, 0.2)) / m
                p = a.lerp(b, t) - Vector((0, 0, sag * 4 * t * (1 - t)))
                s_ = rng.uniform(0.9, 1.6)
                padlock(p + Vector((0, rng.uniform(-0.02, 0.0), -0.075 * s_)), s_, (0, rng.uniform(-0.3, 0.3), rng.uniform(-0.6, 0.6)), rng.choice((GOLD, RAIL, RUST, GOLD, RED)))
    # Grillons i caputxes penjades de la biga
    for x, l in ((-1.18, 0.55), (0.98, 0.70)):
        for q in (-1, 1):
            chain((x, -0.08, 2.46), (x + 0.10 * q, -0.10, 2.46 - l), 0.0, 0.08)
            ring(0.055, 0.013, (x + 0.10 * q, -0.10, 2.40 - l), IRON, (pi / 2 - 0.3, 0, 0.5 * q), 10, 5)
    for x, m, y in ((-1.42, PURPLE, -0.20), (1.38, BLACK, -0.20), (0.62, PURPLE, 0.24)):
        q = 1 if y > 0 else -1
        capirot((x, y, 1.74), 0.80, m, 0.15 if y < 0 else pi - 0.2, -0.14)
        ring(0.03, 0.008, (x, 0.13 * q, 2.52), IRON, (0, pi / 2, 0), 8, 4)
        A.beam((x, 0.0, 2.53), (x, 0.14 * q, 2.53), 0.03, 0.03, IRON)
    # Reclinatoris: lloses gastades amb coixí, cera i cendra
    for i, x in enumerate((-1.05, 0.02, 1.08)):
        box((0.74, 0.50, 0.17), (x, -0.78, 0.075), "MAT_KcStoneSmoked", 0.03, (0, 0, (0.06, -0.04, 0.09)[i]))
        cushion((0.56, 0.32, 0.10), (x, -0.78, 0.20), (PURPLE, HIDE, PURPLE)[i], 0.2, (0, 0, 0.05), r=0.04, wrinkle=0.01, n=6, seed=i, sag=0.03)
        ring(0.07, 0.014, (x + 0.24, -1.06, 0.03), IRON, (0.15, 0, 0), 12, 5)
        chain((x + 0.20, -1.03, 0.04), (x + 0.05, -0.62, 0.17), 0.0, 0.07)
    ash_bed(0, -0.45, 1.75, 0.05, ASH, 8)
    candles([(-1.45, -0.55, 0.03), (-0.55, -0.62, 0.03), (-0.48, -0.50, 0.03), (0.55, -0.58, 0.03), (0.62, -0.45, 0.03), (1.55, -0.62, 0.03), (0.0, -0.36, 0.03), (0.12, -0.42, 0.03), (-0.14, -0.40, 0.03)], 3, 0.9, (0.03, 0.05), (0.14, 0.36))
    solid((3.2, 0.3, 1.7), (0, -0.02, 1.75))
    anchor("light", (0, -0.75, 0.6))
    anchor("npc", (0.02, -0.85, 0.17), 180)


@asset("HOR_PulpitoChatarra", "Púlpit de ferralla", "carrer", "horda", budget=17000)
def pulpito():
    """Trona amb el terra a z = 1,87 i escala de 11 graons per darrere (+Y); l'antena parabòlica fa de tornaveu."""
    rng = Random(7)
    zf, R = 1.87, 1.02
    # Peu: bidons, motor i pneumàtics
    for i in range(3):
        A.tyre((0.03 * i, -0.02, 0.13 + 0.25 * i), (0.03, 0, i), 0.70 - 0.07 * i, 0.27)
    A.drum(0, 0, 0.60, RED, 0.95, 0.36)
    for i in range(6):
        a = tau * i / 6
        A.beam((0.34 * cos(a), 0.34 * sin(a), 0.95), (0.86 * cos(a), 0.86 * sin(a), zf - 0.12), 0.07, 0.08, RUST if i % 2 else SLEEPER)
    # Terra vuitavat
    oct_ = [(R / cos(pi / 8) * cos(pi / 8 + tau * i / 8), R / cos(pi / 8) * sin(pi / 8 + tau * i / 8)) for i in range(8)]
    add(L.prism_xy(oct_, zf - 0.13, zf - 0.03, mat_name=SLEEPER, bevel=0.0))
    for i in range(8):
        x = -0.90 + 0.257 * i
        half = min(R * 0.985, (R / cos(pi / 8) * 1.306) - abs(x) - 0.38) if abs(x) > 0.42 else R * 0.985
        box((0.245, 2 * half, 0.04), (x, 0, zf - 0.02), GREY if i % 3 else PLANKS, 0.0)
    solid((1.9, 1.9, 0.14), (0, 0, zf - 0.07))
    solid((1.3, 1.3, 1.7), (0, 0, 0.85))
    # Parapet: portes i capons a cada cara, obert per darrere
    cols = {0: SHEET, 1: BLUE, 2: None, 3: RED, 4: "MAT_CarRust", 5: OCHRE, 6: PURPLE, 7: "MAT_CarRust"}
    for i in range(8):
        a = tau * i / 8
        x, y = R * cos(a), R * sin(a)
        c0, c1 = Vector((*oct_[i - 1], 0)), Vector((*oct_[i], 0))
        horn_z = zf + 1.12
        if i != 2:
            A.beam((*c1.xy, zf - 0.15), (c1.x * 1.03, c1.y * 1.03, horn_z), 0.06, 0.07, SLEEPER)
            if i == 3:
                A.beam((*c0.xy, zf - 0.15), (c0.x * 1.03, c0.y * 1.03, horn_z), 0.06, 0.07, SLEEPER)
            A.beam((c0.x * 1.03, c0.y * 1.03, horn_z - 0.02), (c1.x * 1.03, c1.y * 1.03, horn_z - 0.02), 0.10, 0.07, SLEEPER)
            scrap(0.86, 1.02, (x * 1.035, y * 1.035, zf + 0.46), cols[i] if i != 6 else SHEET, (0, rng.uniform(-0.04, 0.04), a + pi / 2), 30 + i, 0.035, 0.07)
            solid((0.12, 0.85, 1.1), (x, y, zf + 0.52), degrees_(a))
    # Davant: tela morada amb la creu
    hang([(-0.40, -1.13, horn_z + 0.01), (0, -1.14, horn_z + 0.01), (0.40, -1.13, horn_z + 0.01)], lambda a: 1.30 + 0.35 * sin(pi * a), PURPLE, folds=3, deep=0.03, seed=6, torn=0.12)
    A.beam((0, -1.19, zf + 0.02), (0, -1.20, zf + 0.88), 0.07, 0.03, GOLD)
    A.beam((-0.24, -1.19, zf + 0.60), (0.24, -1.20, zf + 0.62), 0.03, 0.07, GOLD)
    bull_skull((0, -1.20, horn_z + 0.10), 0.72, 0.0, tilt=0.1)
    # Faristol i llibre d'encàrrecs
    A.beam((0, -1.03, horn_z - 0.04), (0, -0.70, horn_z + 0.17), 0.06, 0.06, RUST)
    box((0.52, 0.36, 0.03), (0, -0.72, horn_z + 0.16), SLEEPER, 0.0, (0.45, 0, 0))
    for q in (-1, 1):
        box((0.20, 0.27, 0.04), (q * 0.105, -0.72, horn_z + 0.19), "MAT_FnPaper", 0.0, (0.45, q * 0.10, 0))
    # Megàfons
    for q, a, z in ((-1, -0.5, 0.0), (1, 0.45, 0.05)):
        p = Vector((q * 0.86, -0.78, horn_z + 0.20 + z))
        A.beam((q * 0.80, -0.72, horn_z - 0.05), p, 0.045, 0.045, RUST)
        turn([(0.05, 0.0), (0.06, 0.12), (0.10, 0.26), (0.18, 0.38), (0.27, 0.45), (0.28, 0.47), (0.26, 0.47), (0.16, 0.40), (0.0, 0.20), (0, 0)], CREAM if q < 0 else "MAT_KcMetalGrey", p + Vector((0, 0.10, 0)), (pi / 2, 0, a), 16)
        cable(p + Vector((0, 0.12, 0)), (q * 0.55, 0.35, zf + 0.02), 0.08, 0.012, DARK)
    # Tornaveu: antena girada amb ciris penjats
    for q in (-1, 1):
        ibeam((q * 0.52, 0.93, zf - 0.6), (q * 0.44, 0.80, zf + 2.65), 0.12, 0.10, MELT, up=(1, 0, 0))
        A.beam((q * 0.44, 0.82, zf + 2.50), (q * 0.20, -0.30, zf + 2.80), 0.06, 0.08, RUST)
    prof = [(0, 0.0), (0.35, -0.03), (0.70, -0.13), (1.02, -0.30), (1.05, -0.28), (0.72, -0.09), (0.36, 0.02), (0, 0.05)]
    turn(prof, SHEET, (0, -0.15, zf + 2.84), (0.10, 0.04, 0), 26, 50)
    for i in range(14):
        a = tau * i / 14
        p = Vector((1.02 * cos(a), -0.15 + 1.02 * sin(a), zf + 2.555 - 0.04 * cos(a) + 0.10 * sin(a)))
        spike(p, p + Vector((0.30 * cos(a), 0.30 * sin(a), 0.16 + 0.10 * (i % 2))), 0.026, GOLD if i % 2 else RAIL, 0.15, 5)
    scrap_cross((0, -0.15, zf + 2.84), 0.95, 0.55, 0.06, GOLD, lean=0.06)
    chain((0, -0.22, zf + 2.84), (0, -0.24, zf + 2.25), 0.0, 0.07)
    turn([(0, 0), (0.17, 0), (0.18, 0.03), (0, 0.03)], RUST, (0, -0.24, zf + 2.20), segs=12)
    candles([(0.11 * cos(t), -0.24 + 0.11 * sin(t), zf + 2.22) for t in (0.5, 2.0, 3.6, 5.0)], 2, 1.0, (0.025, 0.035), (0.10, 0.18))
    anchor("light", (0, -0.6, zf + 2.1))
    # Ciris a la barana i al peu
    spots = []
    for i in (4, 5, 7, 0):
        a = tau * i / 8
        for k in (-0.22, 0.05, 0.25):
            spots.append((R * 1.045 * cos(a) - k * sin(a), R * 1.045 * sin(a) + k * cos(a), horn_z + 0.015))
    candles(spots, 6, 0.8, (0.022, 0.038), (0.10, 0.24))
    candles([(0.88 * cos(t), 0.88 * sin(t), 0.02) for t in (3.6, 4.1, 4.6, 5.2, 5.8)], 8, 0.9, (0.03, 0.05), (0.14, 0.3))
    ash_bed(0, 0, 1.25, 0.05, ASH, 9)
    # Escala de darrere
    for i in range(11):
        z, y = zf - 0.17 * (i + 1), R + 0.13 + 0.27 * i
        box((0.94 + 0.04 * (i % 2), 0.29, 0.05), (0.01 * (i % 3 - 1), y, z + 0.145), GREY if i % 3 else RUST, 0.0, (0, 0.01 * (i % 3 - 1), 0))
        solid((0.95, 0.27, max(0.17, z + 0.17)), (0, y, max(0.17, z + 0.17) / 2))
    for q in (-1, 1):
        ibeam((q * 0.40, R - 0.05, zf - 0.125), (q * 0.40, R + 2.95, 0.02), 0.16, 0.10, MELT)
        A.beam((q * 0.47, R + 0.15, zf - 0.15), (q * 0.50, R + 0.12, zf + 0.92), 0.055, 0.055, SLEEPER)
        A.beam((q * 0.47, R + 2.35, 0.20), (q * 0.50, R + 2.35, 1.30), 0.055, 0.055, SLEEPER)
        A.beam((q * 0.50, R + 0.05, zf + 0.92), (q * 0.50, R + 2.50, 1.20), 0.05, 0.07, RUST)
        A.beam((q * 0.40, R + 1.0, 0.0), (q * 0.40, R + 1.0, 1.20), 0.08, 0.08, SLEEPER)
    chain((-0.50, R + 0.15, zf + 0.55), (-0.50, R + 2.35, 0.85), 0.12, 0.10)
    anchor("npc", (0, 0.05, zf))


def degrees_(a):
    return a * 180.0 / pi
