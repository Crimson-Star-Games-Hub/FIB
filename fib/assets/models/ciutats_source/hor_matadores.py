"""Segona Gran Horda, els Matadores: arena, capot vermell i rosa, espases i or brut.

Es creuen herois d'una festa que ningú no recorda bé: ho copien tot, però amb ferralla.
"""
from hor_parts import *  # noqa: F401,F403
from hor_parts import A


def montera(loc, s=1.0, yaw=0.0):
    """Barret de torero, amb les dues boles als costats."""
    with group(loc, (0.05, 0.04, yaw), s):
        turn([(0, 0), (0.105, 0), (0.115, 0.03), (0.105, 0.09), (0.085, 0.12), (0, 0.125)], BLACK, segs=14, angle=50)
        for q in (-1, 1):
            ball(0.050, (q * 0.115, 0, 0.055), BLACK, (0.9, 1, 1.15), 8)


def golden_bull(loc, yaw=0.0, s=1.0, mat=GOLD):
    """Toro daurat d'1,5 m de llarg, plantat; sencer i llis, l'única cosa ben feta del carro."""
    with group(loc, (0, 0, yaw), s):
        core(body_surf([(0.72, 0.86, .05, .08), (0.68, 0.86, .17, .22), (0.45, 0.84, .22, .26), (0.15, 0.80, .20, .24), (-0.18, 0.85, .25, .30), (-0.42, 0.92, .25, .34), (-0.62, 0.95, .18, .25), (-0.74, 0.96, .12, .16)]), 1.0, mat, 16, 14)
        for q in (-1, 1):
            for path in (((q * 0.13, 0.52, 0.84), (q * 0.17, 0.42, 0.55), (q * 0.17, 0.58, 0.30), (q * 0.17, 0.54, 0.0)), ((q * 0.14, -0.36, 0.86), (q * 0.17, -0.42, 0.50), (q * 0.17, -0.37, 0.28), (q * 0.17, -0.40, 0.0))):
                L._shade(add(tube(path, 0.135, mat, 4, 9, 0.045)), 60.0)
        with group((0, -0.72, 0.98), (0.75, 0, 0)):
            core(body_surf([(0.08, 0, .12, .14), (-0.04, 0, .15, .15), (-0.18, -0.02, .12, .12), (-0.34, -0.03, .085, .085), (-0.42, -0.03, .06, .06)], 0.85), 1.0, mat, 9, 12)
        for q in (-1, 1):
            horn((q * 0.10, -0.76, 1.06), (q * 0.34, -0.90, 1.36), 0.036, (q * 0.13, -0.04, -0.06), BONE, 7)
            spike((q * 0.12, -0.70, 1.03), (q * 0.30, -0.66, 0.98), 0.040, mat, 0.12, 5)
        add(tube([(0, 0.70, 0.98), (0.02, 0.84, 0.92), (0.04, 0.86, 0.55), (0.03, 0.88, 0.32)], 0.022, mat, 4, 6))


@asset("HOR_BarreraArena", "Barrera d'arena amb burladero", "modul", "horda", budget=9000)
def barrera():
    """Tram de 4 m: tanca vermella d'1,55 m amb estrep, obertura d'1,5 m i burladero a 1 m. L'arena és a -Y."""
    rng = Random(4)
    ground_sheet(-2.0, 2.0, -2.35, 0.55, 0.055, SAND, 3)
    for s in (-1, 1):
        a, b = sorted((s * 0.75, s * 2.0))
        n = 7
        for i in range(n):
            w = (b - a) / n
            h = 1.50 + rng.uniform(-0.05, 0.03)
            if (s, i) == (1, 4):
                h = 0.95
            f("s", a + w * (i + 0.5), 0.0 + rng.uniform(-0.006, 0.008), h / 2 + 0.02, w - 0.012, 0.045, h, RED if (s, i) != (-1, 2) else SHEET, 0.0)
        f("s", (a + b) / 2, 0.034, 1.12, b - a - 0.01, 0.03, 0.14, WHITE, 0.0)
        A.beam((a, -0.10, 0.46), (b, -0.10, 0.44 + 0.02 * s), 0.13, 0.09, WHITE)          # estrep
        for x in (a + 0.2, b - 0.2):
            A.beam((x, 0.02, 0.44), (x, -0.13, 0.44), 0.05, 0.08, RUST)
        A.beam((a, 0.03, 1.55), (b, 0.03, 1.53), 0.16, 0.08, SLEEPER)
        for x in (s * 0.80, s * 1.85):
            A.beam((x, 0.10, -0.02), (x, 0.09, 1.52), 0.12, 0.12, SLEEPER)
            A.beam((x, 0.12, 1.20), (x + 0.04, 0.50, 0.04), 0.08, 0.09, SLEEPER)
        A.beam((a, 0.085, 0.75), (b, 0.085, 0.72), 0.07, 0.10, SLEEPER)
        solid((1.25, 0.26, 1.58), (s * 1.375, 0.0, 0.79))
    scrap(0.60, 0.62, (1.42, -0.045, 0.80), TIN_RUST, (0, 0.12, 0), 3, 0.03, 0.10)
    # Burladero: panell gruixut amb la marca, falcat amb puntals i pneumàtics
    y = -1.18
    for i in range(9):
        f("s", -0.92 + 0.23 * i, -y + rng.uniform(-0.006, 0.008), 0.82 + rng.uniform(-0.04, 0.05), 0.218, 0.06, 1.66, RED if i not in (6,) else OCHRE, 0.0)
    f("s", 0, -y + 0.045, 1.46, 2.08, 0.03, 0.11, WHITE, 0.0)
    f("s", 0, -y + 0.045, 0.17, 2.08, 0.03, 0.11, WHITE, 0.0)
    bull_mark("s", -0.05, -y + 0.036, 0.80, 0.98, WHITE)
    for x in (-0.86, 0.86):
        A.beam((x, y + 0.08, -0.03), (x, y + 0.07, 1.88), 0.12, 0.12, SLEEPER)
        A.beam((x, y + 0.10, 1.15), (x * 0.96, y + 0.62, 0.02), 0.08, 0.09, SLEEPER)
        horn((x, y + 0.07, 1.82), (x * 1.18, y - 0.22, 2.30), 0.065, (x * 0.16, 0, 0), BONE, 7)
    A.beam((-0.98, y + 0.06, 0.75), (0.98, y + 0.06, 0.78), 0.06, 0.10, SLEEPER)
    solid((2.08, 0.24, 1.7), (0, y, 0.85))
    # Una banya clavada, solcs a la fusta i estris a l'altra banda
    horn((0.62, y + 0.02, 0.98), (0.42, y - 0.30, 0.86), 0.055, (0.03, 0, 0.05), HORN, 7)
    for x, z in ((-1.55, 0.72), (-1.05, 0.86), (0.35, 0.52)):
        yy = -y + 0.040 if abs(x) < 1 else 0.034
        daub("s", [(x, z), (x + 0.10, z + 0.08), (x + 0.24, z + 0.11)], 0.028, yy, DARK, 0.004)
    hang([(-1.62, -0.10, 1.60), (-1.35, -0.12, 1.61), (-1.02, -0.10, 1.60)], 1.05, PINK, folds=3, deep=0.05, seed=3, torn=0.1)
    sheet(lambda u, v: (-1.62 + 0.60 * u, -0.10 + 0.24 * v, 1.605 + 0.03 * sin(pi * v)), 4, 4, 0.012, PINK)
    hang([(-1.60, 0.14, 1.60), (-1.35, 0.15, 1.61), (-1.04, 0.14, 1.60)], 0.55, YELLOW, (0, 1, 0), 2, 0.04, 5, 0.1)
    for i, x in enumerate((1.10, 1.22, 1.33)):
        banderilla((x, 0.13, 0.95), (0.05 * i, 0.03, 1), 0.72, ((CAPE, WHITE), (PINK, OCHRE), (CAPE, OCHRE))[i])
    box((0.42, 0.14, 0.30), (1.22, 0.17, 0.99), RUST, 0.0)
    A.beam((1.22, 0.10, 0.80), (1.22, 0.22, 0.90), 0.30, 0.05, SLEEPER)
    anchor("npc", (0, -0.58, 0.04), 0)


@asset("HOR_TronoMatador", "Tron del Gran Matador", "interior", "horda", budget=16000)
def trono():
    """Tarima de tres graons i 3,4 m d'ample; el respatller, amb el ventall d'estocs, arriba a 4 m."""
    rng = Random(6)
    for i in range(3):       # lloses de tombes i d'altars, travesses i més lloses: cap no fa joc
        w, d, z = 3.5 - 0.55 * i, 3.2 - 0.62 * i, 0.17 * i
        cy = 0.31 * i
        solid((w, d, 0.17), (0, cy, z + 0.085))
        box((w - 0.16, d - 0.16, 0.15), (0, cy, z + 0.078), SLEEPER, 0.0)
        cols, rows = (4, 3) if i != 1 else (9, 1)
        x = -w / 2
        for c in range(cols):
            wc = w / cols * (1.0 if c == cols - 1 else rng.uniform(0.85, 1.12))
            wc = min(wc, w / 2 - x) if c < cols - 1 else w / 2 - x
            for r in range(rows):
                dr = d / rows
                box((wc - 0.018, dr - 0.018 + (rng.uniform(-0.08, 0.08) if rows == 1 else 0), 0.10), (x + wc / 2, cy - d / 2 + dr * (r + 0.5), z + 0.12 + rng.uniform(-0.003, 0.004)),
                    GREY if i == 1 else rng.choice((STONE, "MAT_KcStoneSmoked", STONE, "MAT_KcMarbleWhite")), 0.010, (rng.uniform(-0.006, 0.006), 0, 0))
            x += wc
    rock_heap(rng, [(-1.72, 0.9, 0), (1.70, -0.6, 0), (1.55, 1.62, 0), (-1.5, -1.62, 0)], (STONE, "MAT_KcStoneSmoked"), (0.2, 0.36))
    # Catifa feta d'un capot
    prof = [(-1.95, 0.012), (-1.625, 0.02), (-1.610, 0.185), (-1.0, 0.187), (-0.99, 0.357), (-0.37, 0.359), (-0.355, 0.528), (0.10, 0.53)]
    sheet(lambda u, v: ((u - 0.5) * (1.05 - 0.04 * sin(v * 9)), prof[round(v * 7)][0] - (0.016 if v < 1 else 0), prof[round(v * 7)][1] + 0.016), 4, 7, 0.016, CAPE, 25.0)
    z0 = 0.51
    # Butaca: base de motlle daurat, coixins i braços de toro
    box((1.10, 0.90, 0.40), (0, 0.62, z0 + 0.20), GOLD, 0.03)
    f("s", 0, -0.165, z0 + 0.20, 0.86, 0.03, 0.24, RED, 0.01)
    bull_mark("s", 0, -0.150, z0 + 0.215, 0.38, GOLD, 0.012, 0.03)
    cushion((0.98, 0.84, 0.22), (0, 0.58, z0 + 0.48), PINK, 0.35, r=0.08, wrinkle=0.012, n=8, seed=3)
    for q in (-1, 1):
        box((0.20, 0.90, 0.46), (q * 0.62, 0.62, z0 + 0.50), GOLD, 0.05)
        box((0.24, 0.80, 0.07), (q * 0.62, 0.62, z0 + 0.76), HIDE, 0.03)
        bull_skull((q * 0.62, 0.14, z0 + 0.72), 0.55, q * 0.1)
        for y in (0.22, 1.02):
            horn((q * 0.60, y, z0 + 0.06), (q * 0.82, y - 0.10, z0 - 0.0), 0.05, (q * 0.05, 0, 0.05), BONE, 5)
    # Respatller: capó daurat amb farcit rosa i marc de banyes
    back = [(-0.62, 0.55), (-0.66, 1.65), (-0.50, 2.20), (-0.20, 2.42), (0.20, 2.42), (0.50, 2.20), (0.66, 1.65), (0.62, 0.55)]
    y0 = 1.06
    add(loft([[(x * k, y, z0 + z) for x, z in back] for y, k in ((y0, 1.0), (y0 + 0.10, 1.0), (y0 + 0.16, 0.9))], "Respatller", GOLD))
    add(loft([[(x * k, y, z0 + 0.60 + (z - 0.55) * (0.94 if k > 0.7 else 0.88)) for x, z in back] for y, k in ((y0 + 0.02, 0.86), (y0 - 0.05, 0.84), (y0 - 0.09, 0.66))], "Farcit", CAPE))
    for x in (-0.28, 0.0, 0.28):
        for z in (1.0, 1.4, 1.8):
            ball(0.028, (x, y0 - 0.092, z0 + z), GOLD, segs=6)
    # Estructura del darrere que ho aguanta tot
    for q in (-1, 1):
        ibeam((q * 0.45, y0 + 0.24, 0.45), (q * 0.42, y0 + 0.22, z0 + 2.35), 0.12, 0.10, MELT, up=(1, 0, 0))
        A.beam((q * 0.45, y0 + 0.26, z0 + 1.6), (q * 0.62, 1.80, 0.32), 0.08, 0.09, SLEEPER)
        big_horn([(q * 0.52, y0 + 0.10, z0 + 1.35), (q * 1.05, y0 + 0.02, z0 + 1.55), (q * 1.55, y0 - 0.12, z0 + 2.15), (q * 1.50, y0 - 0.35, z0 + 3.05)], 0.15, 0.02, 6, (BONE,), 9)
    A.beam((-0.62, y0 + 0.27, z0 + 1.35), (0.62, y0 + 0.27, z0 + 1.42), 0.10, 0.10, SLEEPER)
    # Ventall d'estocs
    for i in range(11):
        a = radians(-68 + 13.6 * i)
        d = Vector((sin(a), 0, cos(a)))
        c = Vector((0, y0 + 0.165 + 0.012 * (i % 2), z0 + 1.78))
        sword(c + d * 1.62, -d, 1.35, s=1.12, grip=CAPE if i % 2 else PINK, up=(0, 1, 0))
    bull_skull((0, y0 - 0.06, z0 + 2.62), 0.95, 0, 1.15, paint=RED, tilt=0.1)
    A.beam((0, y0 + 0.12, z0 + 2.2), (0, y0 + 0.06, z0 + 2.72), 0.08, 0.08, SLEEPER)
    # Capot abandonat sobre un braç, montera i copes
    hang([(0.55, 0.25, z0 + 0.80), (0.60, 0.55, z0 + 0.82), (0.56, 0.95, z0 + 0.80)], 0.05, PINK, (1, 0, 0), 2, 0.02, 4, 0.0)
    sheet(lambda u, v: Vector((0.50 + 0.26 * min(1, v * 3) + 0.05 * sin(u * 14) * max(0, v - 0.3) + 0.10 * max(0, v - 0.33), 0.25 + 0.72 * u, z0 + 0.812 - 0.95 * max(0.0, v - 0.30) - 0.06 * sin(u * 5) * v)), 14, 9, 0.014, PINK, 70.0)
    montera((-0.62, 0.62, z0 + 0.795), 1.1, 0.3)
    for q in (-1, 1):
        x = q * 1.32
        A.drum(x, -0.95, 0.17, RED if q < 0 else "MAT_CarRust", 0.62, 0.24)
        fire_bowl(x, -0.95, 0.76, 0.34, 0.6, 7 + q)
        solid((0.5, 0.5, 0.62), (x, -0.95, 0.48))
    for x, y, z in ((-1.25, 0.1, 0.17), (-1.05, 0.42, 0.34), (1.12, 0.30, 0.34)):
        turn([(0, 0), (0.09, 0), (0.08, 0.02), (0.02, 0.05), (0.02, 0.15), (0.07, 0.21), (0.09, 0.30), (0.075, 0.30), (0, 0.20)], GOLD, (x, y, z), segs=11)
    solid((1.45, 1.0, 0.65), (0, 0.68, z0 + 0.32))
    solid((1.35, 0.35, 2.4), (0, y0 + 0.12, z0 + 1.2))
    anchor("npc", (0, 0.45, z0 + 0.58))


@asset("HOR_CarroDesfile", "Carro de desfilada", "vehicle", "horda", budget=23000)
def carro_desfile():
    """Remolc de 5,6 m amb el toro daurat, tambors i torxes; el timó surt cap a -Y per a qui l'arrossegui."""
    zd = 0.92
    for y in (-1.55, 1.65):
        cyl(0.055, 2.3, (0, y, 0.46), RUST, (0, pi / 2, 0), 8)
        box((1.2, 0.16, 0.30), (0, y, 0.64), SLEEPER, 0.0)
        for q in (-1, 1):
            wheel(q * 1.06, y, 0.46, 0.22, q * y > 0, mat=RUST)
            solid((0.26, 0.9, 0.9), (q * 1.06, y, 0.45))
            for i in range(6):
                a = tau * i / 6 + 0.2
                spike((q * 1.05, y + 0.20 * cos(a), 0.44 + 0.20 * sin(a)), (q * 1.36, y + 0.12 * cos(a), 0.44 + 0.12 * sin(a)), 0.025, RAIL, 0.1, 5)
    for q in (-1, 1):
        ibeam((q * 0.55, -2.4, zd - 0.12), (q * 0.55, 2.45, zd - 0.12), 0.18, 0.12, MELT)
    for i in range(20):
        box((2.12 + 0.05 * (i % 3), 0.232, 0.05), (0.01 * (i % 2), -2.30 + 0.243 * i, zd - 0.01 + 0.004 * (i % 2)), PLANKS if i % 4 else RED, 0.0)
    solid((2.15, 4.9, 0.30), (0, 0, zd - 0.13))
    # Timó amb travesser per a l'arrossegament
    A.beam((-0.45, -2.35, zd - 0.15), (0.0, -3.55, 0.62), 0.10, 0.12, SLEEPER)
    A.beam((0.45, -2.35, zd - 0.15), (0.0, -3.55, 0.62), 0.10, 0.12, SLEEPER)
    A.beam((0, -3.35, 0.66), (0, -4.05, 0.60), 0.12, 0.12, SLEEPER)
    A.beam((-0.95, -3.95, 0.66), (0.95, -3.95, 0.64), 0.09, 0.09, SLEEPER)
    A.beam((0, -3.70, 0.60), (0.04, -3.66, 0.0), 0.07, 0.07, RUST)
    for q in (-1, 1):
        lash((q * 0.75, -3.95, 0.65), (1, 0, 0), 0.075, 0.14, ROPE)
        chain((q * 0.90, -3.95, 0.62), (q * 0.48, -2.42, zd - 0.12), 0.22, 0.10)
    # Faldons rosa i daurats en ones
    for face, L_, o in (("e", 4.75, 1.11), ("w", 4.75, 1.11), ("n", 2.1, 2.44), ("s", 2.1, 2.46)):
        n = round(L_ / 0.8)
        for i in range(n):
            u0 = -L_ / 2 + L_ * i / n
            w = L_ / n

            def swag(a, b, u0=u0, w=w):
                return place(face, u0 + w * a, o + 0.03 + 0.05 * sin(pi * a) * b + 0.015 * sin(a * 19) * b, zd + 0.02 - (0.16 + 0.27 * sin(pi * a)) * b)
            sheet(swag, 8, 4, 0.014, (PINK, CAPE)[i % 2], 60.0)
            ball(0.060, place(face, u0, o + 0.05, zd - 0.01), GOLD, segs=8)
        f(face, 0, o + 0.035, zd + 0.045, L_ + 0.06, 0.05, 0.07, GOLD, 0.0)
    # Baranes baixes de barrots i pannells
    for q in (-1, 1):
        for i in range(7):
            y = -2.32 + 0.775 * i
            turn([(0, 0), (0.035, 0), (0.05, 0.12), (0.025, 0.24), (0.045, 0.40), (0.03, 0.48), (0, 0.48)], GOLD, (q * 1.02, y, zd + 0.01), segs=8)
        A.beam((q * 1.02, -2.4, zd + 0.51), (q * 1.02, 2.4, zd + 0.51), 0.09, 0.06, RED)
        solid((0.12, 4.8, 0.55), (q * 1.02, 0, zd + 0.28))
    # Pedestal amb el toro daurat i ofrenes
    box((1.25, 2.15, 0.34), (0, -0.55, zd + 0.18), SLEEPER, 0.02)
    box((1.10, 2.00, 0.22), (0, -0.55, zd + 0.45), RED, 0.02)
    box((1.12, 2.02, 0.05), (0, -0.55, zd + 0.565), HIDE, 0.0)
    for q in (-1, 1):
        box((0.06, 2.10, 0.07), (q * 0.56, -0.55, zd + 0.565), GOLD, 0.0)
        box((1.06, 0.06, 0.07), (0, -0.55 + q * 1.02, zd + 0.565), GOLD, 0.0)
    golden_bull((0, -0.52, zd + 0.59), 0, 1.22)
    for i, (x, y, dx, dy, m) in enumerate(((-0.10, -0.92, -0.35, 0.35, (CAPE, WHITE)), (0.12, -0.88, 0.35, 0.40, (PINK, OCHRE)), (0.02, -0.78, 0.02, 0.6, (CAPE, OCHRE)))):
        banderilla((x, y, zd + 0.59 + 1.38), (dx, dy, 1), 0.8, m, 1.0)
    solid((1.25, 2.15, 0.6), (0, -0.55, zd + 0.3))
    solid((0.6, 1.9, 1.4), (0, -0.6, zd + 1.3))
    # Arc del darrere amb banyes, capot i tambors
    for q in (-1, 1):
        ibeam((q * 0.95, 2.18, zd), (q * 0.88, 2.20, zd + 2.35), 0.14, 0.12, RUST, up=(1, 0, 0))
        big_horn([(q * 0.80, 2.20, zd + 2.30), (q * 1.30, 2.15, zd + 2.45), (q * 1.62, 2.02, zd + 2.95), (q * 1.45, 1.85, zd + 3.55)], 0.14, 0.02, 6, (BONE,), 9)
        solid((0.16, 0.16, 2.35), (q * 0.92, 2.19, zd + 1.17))
        torch(q * 0.98, -2.32, zd, 1.15, (q * 0.10, -0.05), 3 + q)
    ibeam((-1.02, 2.20, zd + 2.28), (1.02, 2.20, zd + 2.36), 0.18, 0.14, RUST)
    hang([(-0.82, 2.12, zd + 2.22), (0, 2.10, zd + 2.24), (0.82, 2.12, zd + 2.28)], lambda a: 1.75 + 0.3 * sin(pi * a), PINK, (0, -1, 0), 5, 0.06, 2, 0.06)
    hang([(-0.82, 2.16, zd + 2.22), (0, 2.14, zd + 2.24), (0.82, 2.16, zd + 2.28)], lambda a: 1.70 + 0.3 * sin(pi * a), YELLOW, (0, -1, 0), 5, 0.06, 2, 0.05)
    bull_skull((0, 2.06, zd + 2.42), 0.95, 0.0, paint=RED)
    for q in (-1, 1):      # timbals fets de bidons, amb pell tibada
        x, y = q * 0.52, 1.28
        A.drum(x, y, zd + 0.01, RED if q < 0 else BLUE, 0.78, 0.33)
        turn([(0, 0.0), (0.345, -0.015), (0.350, -0.10), (0.335, -0.10), (0.33, 0.0)], HIDE_PALE, (x, y, zd + 0.81), segs=16)
        for i in range(8):
            a = tau * i / 8
            bar((x + 0.352 * cos(a), y + 0.352 * sin(a), zd + 0.72), (x + 0.33 * cos(a + 0.3), y + 0.33 * sin(a + 0.3), zd + 0.42), 0.012, 0.012, ROPE, 0)
        solid((0.66, 0.66, 0.8), (x, y, zd + 0.4))
    bar((0.40, 1.15, zd + 0.83), (0.62, 1.42, zd + 0.84), 0.03, 0.03, SLEEPER, 0)
    ball(0.045, (0.40, 1.15, zd + 0.86), HIDE, segs=8)
    anchor("npc", (0, 1.95, zd + 0.02))


@asset("HOR_SoporteEspadas", "Suport d'espases i banderilles", "carrer", "horda", True, budget=6500)
def soporte():
    """Armer de 2,3 m amb set estocs, una muleta i un bidó de banderilles."""
    rng = Random(3)
    for q in (-1, 1):
        A.beam((q * 0.82, 0, 0.05), (q * 0.78, 0, 1.52), 0.10, 0.12, SLEEPER)
        A.beam((q * 0.82, -0.36, 0.05), (q * 0.82, 0.36, 0.05), 0.12, 0.10, SLEEPER)
        A.beam((q * 0.81, 0.32, 0.08), (q * 0.79, 0.03, 0.80), 0.06, 0.07, RUST)
    ibeam((-0.98, 0, 1.50), (0.98, 0, 1.55), 0.12, 0.16, RUST)
    A.beam((-0.86, 0.0, 0.36), (0.86, 0.0, 0.33), 0.07, 0.12, SLEEPER)
    scrap(1.42, 0.62, (0.0, 0.06, 0.86), SHEET, (0, 0.03, 0), 5, 0.03, 0.08)
    bull_mark("s", 0.0, -0.030, 0.92, 0.55, RED, 0.006, 0.03)
    for i in range(7):
        x = -0.60 + 0.20 * i
        if i == 4:
            continue
        for q in (-1, 1):
            bar((x + q * 0.035, -0.02, 1.47), (x + q * 0.035, -0.135, 1.455), 0.016, 0.03, IRON, 0)
        sword((x, -0.10, 1.475), (rng.uniform(-0.03, 0.03), 0.03, -1), 0.95 + rng.uniform(-0.05, 0.1), s=1.1, grip=(CAPE, PINK)[i % 2], up=(0, 1, 0))
    # Muleta penjada del cap del suport
    bar((0.78, -0.02, 1.40), (1.02, -0.42, 1.38), 0.028, 0.028, PLANKS, 0)
    hang([(0.80, -0.05, 1.395), (0.90, -0.22, 1.39), (1.01, -0.40, 1.38)], lambda a: 0.95 + 0.12 * sin(pi * a), CAPE, (0.86, 0.5, 0), 2, 0.05, 8, 0.12)
    # Banderilles en un bidó tallat i barret al damunt
    A.drum(-1.18, -0.05, 0.0, BLUE, 0.52, 0.22, False)
    for i in range(11):
        a = tau * i / 11 + 0.2
        r = 0.05 + 0.10 * (i % 3) / 2
        banderilla((-1.18 + r * cos(a), -0.05 + r * sin(a), 0.38), (0.24 * cos(a), 0.24 * sin(a), 1), 0.74, ((CAPE, WHITE), (PINK, OCHRE), (CAPE, OCHRE))[i % 3])
    montera((-0.35, 0.0, 1.575), 1.05, 0.4)
    horn((0.55, 0, 1.58), (0.92, -0.05, 1.98), 0.05, (0.14, 0, -0.03), BONE, 6)
    horn((0.42, 0, 1.58), (0.10, -0.05, 1.98), 0.05, (-0.14, 0, -0.03), BONE, 6)
    # Pedra d'esmolar recolzada
    turn([(0.05, -0.04), (0.20, -0.04), (0.21, 0.0), (0.20, 0.04), (0.05, 0.04), (0.05, -0.04)], "MAT_KcStoneGranite", (0.52, -0.28, 0.205), (1.25, 0, 0.3), 18)
    solid((1.95, 0.5, 1.6), (0, 0, 0.8))
    solid((0.46, 0.46, 0.9), (-1.18, -0.05, 0.45))


@asset("HOR_Toril", "Toril de ferro", "infra", "horda", budget=15000)
def toril():
    """Corral de 4 × 4 m i 3 m d'alt; la porta de guillotina és alçada i deixa un pas de 1,5 × 2,2 m."""
    rng = Random(10)
    H = 2.95
    ground_sheet(-1.95, 1.95, -2.35, 1.95, 0.045, SAND, 7)
    posts = [(-1.9, -1.9), (1.9, -1.9), (-1.9, 1.9), (1.9, 1.9), (-1.9, 0), (1.9, 0), (0, 1.9)]
    for i, (x, y) in enumerate(posts):
        ibeam((x, y, -0.02), (x + rng.uniform(-0.04, 0.04), y + rng.uniform(-0.04, 0.04), H + rng.uniform(-0.1, 0.2)), 0.20, 0.18, MELT if i % 2 else RUST, up=(1, 0, 0) if i < 4 else (0, 1, 0))
    # Costats: bandes de guarda-rail i barrots, bombats per dins a cops
    for face in "wen":
        for k, z in enumerate((0.42, 0.98, 1.54, 2.10, 2.66)):
            bulge = 0.22 if (face, k) in (("w", 1), ("w", 2), ("n", 1)) else rng.uniform(0, 0.04)
            c = rng.uniform(-0.6, 0.6)
            prof = ((-0.15, 0.0), (-0.10, 0.05), (-0.04, 0.0), (0.04, 0.0), (0.10, 0.05), (0.15, 0.0), (0.15, -0.012), (0.10, 0.035), (0.04, -0.014), (-0.04, -0.014), (-0.10, 0.035), (-0.15, -0.012))
            rows = []
            for i in range(11):
                u = -1.95 + 0.39 * i
                o = 1.96 + bulge * max(0.0, 1 - ((u - c) / 0.95) ** 2)
                rows.append([place(face, u, o + b, z + a + 0.02 * k * (u / 2) * (1 if k % 2 else -1) * 0.5) for a, b in prof])
            L._shade(add(loft(rows, "Rail", (RAIL, "MAT_CarRust", "MAT_KcMetalGrey", RED, RAIL)[(k + "wen".index(face)) % 5])), 35.0)
        c = {"w": (-1.98, 0), "e": (1.98, 0), "n": (0, 1.98)}[face]
        solid((0.22, 4.0, 2.9) if face in "we" else (4.0, 0.22, 2.9), (*c, 1.45))
    for x in (-1.25, 1.2):
        spike((x, 1.90, 0.3), (x, 1.92, 3.35), 0.05, RAIL, 0.3, 6)
    for i, y in enumerate((-1.2, -0.65, 0.7, 1.25)):
        for q in (-1, 1):
            spike((q * 1.92, y, 0.0), (q * 1.95, y, 3.15 + 0.2 * (i % 2)), 0.042, RUST if (i + q) % 2 else RAIL, 0.28, 6)
    # Façana: dos plafons folrats i la guia de la guillotina
    for q in (-1, 1):
        ibeam((q * 0.88, -1.92, -0.02), (q * 0.88, -1.92, 4.75), 0.18, 0.16, RUST, up=(0, 1, 0))
        A.tin("s", min(q * 0.92, q * 1.98), max(q * 0.92, q * 1.98), 1.98, 0.02, ragged(2.5, 3.0, 3 + q), TIN_RUST if q < 0 else RED, 4 + q)
        for z in (0.55, 1.55, 2.45):
            A.beam((q * 0.88, -1.90, z), (q * 1.98, -1.90, z + 0.03 * q), 0.08, 0.12, SLEEPER)
        solid((1.14, 0.24, 2.9), (q * 1.43, -1.93, 1.45))
        A.beam((q * 0.88, -1.86, 4.3), (q * 1.55, 0.0, 2.95), 0.08, 0.10, SLEEPER)
    ibeam((-1.15, -1.92, 4.72), (1.15, -1.92, 4.80), 0.20, 0.16, MELT)
    # Fulla de ferro alçada
    g0 = 2.24
    box((1.58, 0.07, 1.95), (0, -1.93, g0 + 0.975), "MAT_CarRust", 0.0)
    for z in (0.06, 0.98, 1.88):
        box((1.62, 0.12, 0.10), (0, -1.93, g0 + z), RAIL, 0.0)
    for i in range(5):
        spike((-0.64 + 0.32 * i, -1.93, g0 + 0.08), (-0.64 + 0.32 * i, -1.93, g0 - 0.18), 0.035, RAIL, 0.14, 5)
    bull_mark("s", 0, 1.975, g0 + 0.93, 1.18, WHITE, 0.008, 0.04)
    solid((1.6, 0.16, 1.95), (0, -1.93, g0 + 1.0))
    # Politja i contrapès de motor i pneumàtic
    for x in (-0.35, 1.32):
        turn([(0, -0.05), (0.13, -0.05), (0.10, -0.015), (0.10, 0.015), (0.13, 0.05), (0, 0.05)], CAST, (x, -1.92, 4.98), (pi / 2, 0, 0), 14)
        box((0.05, 0.16, 0.28), (x, -1.92, 4.92), IRON, 0.0)
    ibeam((1.0, -1.92, 4.80), (1.50, -1.92, 4.84), 0.12, 0.12, MELT)
    chain((-0.35, -1.92, 5.09), (1.32, -1.92, 5.09), 0.01, 0.12)
    chain((-0.45, -1.95, 4.95), (-0.45, -1.93, g0 + 1.92), 0.0, 0.12)
    chain((1.45, -1.92, 4.95), (1.45, -2.22, 3.35), 0.0, 0.12)
    box((0.42, 0.34, 0.40), (1.45, -2.24, 3.15), CAST, 0.03, (0, 0.1, 0.2))
    for i in range(3):
        box((0.44, 0.05, 0.10), (1.45, -2.36 + 0.10 * i, 3.38), RUST, 0.0, (0, 0.1, 0.2))
    A.tyre((1.45, -2.24, 2.86), (0.1, 0, 0), 0.36, 0.20)
    chain((1.45, -2.24, 3.0), (1.45, -2.24, 2.80), 0.0, 0.10)
    # Banyes a la llinda, cobertora de barrots i abeurador
    for q in (-1, 1):
        horn((q * 1.0, -1.95, 4.80), (q * 1.75, -2.25, 5.70), 0.13, (q * 0.42, 0, -0.10), BONE, 9)
    for i, y in enumerate((-1.0, 0.0, 1.0)):
        ibeam((-2.0, y, H - 0.12), (2.0, y + 0.03, H - 0.12), 0.14, 0.12, RUST if i % 2 else MELT)
    A.drum(-1.35, 1.35, 0.33, BLUE, 1.0, 0.30, False, (pi / 2, 0, 0.3))
    chain((1.80, 0.5, 1.2), (1.05, 0.15, 0.06), 0.15, 0.13)
    ring(0.24, 0.022, (0.88, 0.10, 0.06), IRON, (0.2, 0, 0), 16, 5)
    for x, y in ((0.5, 0.9), (-0.4, 0.3), (0.2, 1.4)):
        ash_bed(x, y, 0.42, 0.10, "MAT_KcThatch", int(x * 10))
    anchor("door", (0, -1.93, 0), 0, 1.5, 2.05)
