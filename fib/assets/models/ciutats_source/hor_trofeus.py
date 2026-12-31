"""Segona Gran Horda, trofeus: tot el que han pres, clavat ben amunt perquè es vegi."""
import kit_arrabal_mercado as M
from kit_militar import sack

from hor_parts import *  # noqa: F401,F403
from hor_parts import A, _frame


@asset("HOR_TotemCascos", "Tòtem de cascos i matrícules", "carrer", "horda", budget=14000)
def totem():
    """Pal de 6,4 m amb un casc per cada vençut; al peu, pneumàtics falcats amb runa."""
    rng = Random(5)
    ibeam((0, 0, 0), (0.05, 0.02, 4.9), 0.26, 0.24, MELT, up=(1, 0, 0))
    spike((0.05, 0.02, 4.3), (0.02, 0.0, 6.4), 0.085, SLEEPER, 0.5, 7)
    lash((0.05, 0.02, 4.55), (0, 0, 1), 0.13, 0.22)
    for i in range(3):
        A.tyre((0.03 * i, -0.02 * i, 0.12 + 0.21 * i), (0.03 * i, 0, i), 0.52 - 0.04 * i, 0.23)
    rock_heap(rng, [(0.62 * cos(a), 0.62 * sin(a), 0) for a in (0.3, 1.5, 2.4, 3.6, 4.4, 5.5)])
    mats, n = (SOOT, OCHRE, RED, "MAT_KcCdeSteel", CREAM, "MAT_KcMetalGrey", "MAT_CarRust"), 0
    for k in range(6):
        z = 0.86 + 0.58 * k
        for i in range(3):
            a = tau * i / 3 + 0.62 * k + rng.uniform(-0.15, 0.15)
            x, y = 0.235 * sin(a), -0.235 * cos(a)
            helmet((x + 0.03, y, z), (0, 0, 1, 2, 0)[n % 5], mats[(n * 3 + k) % 7], (0.42, rng.uniform(-0.2, 0.2), a), rng.uniform(1.32, 1.5))
            n += 1
        a = 0.62 * k + 1.0
        if k > 0:
            p = Vector((0.44 * sin(a), -0.44 * cos(a), z + 0.05))
            A.beam((0.04, 0, z + 0.30), p + Vector((0, 0, 0.23)), 0.03, 0.03, IRON)
            number_plate(p + Vector((0, 0, 0.0)), (0, rng.uniform(-0.25, 0.25), a), 1.05, k)
            for s in (-0.12, 0.12):
                chain(p + Vector((s * cos(a), s * sin(a), 0.04)), p + Vector((0, 0, 0.24)), 0.0, 0.05)
    # Braços amb banyes i una tira de matrícules
    A.beam((-1.05, 0.05, 4.62), (1.12, 0.0, 4.80), 0.10, 0.12, SLEEPER)
    for i, (x, m) in enumerate(((-0.92, 3), (-0.48, 2), (0.55, 2), (1.0, 4))):
        z = 4.62 + 0.083 * (x + 1.05)
        chain((x, 0.0, z), (x, 0.0, z - 0.25), 0.0, 0.07)
        for j in range(m):
            number_plate((x, 0.0, z - 0.30 - 0.155 * j), (0, rng.uniform(-0.16, 0.16), rng.uniform(-0.3, 0.3)), 0.92, 20 + i * 5 + j, WHITE if (i + j) % 3 else OCHRE)
            if j:
                box((0.03, 0.008, 0.10), (x, 0.0, z - 0.225 - 0.155 * j), IRON, 0.0)
    bull_skull((0.0, -0.15, 5.30), 1.35, 0.0, 1.1, paint=RED)
    hang([(-0.45, 0.10, 4.72), (0.0, 0.13, 4.75), (0.55, 0.08, 4.80)], 1.7, CAPE, (0, 1, 0), 4, 0.07, 6, 0.45)
    for x, y in ((-0.35, -0.42), (0.18, -0.52), (0.42, -0.30)):
        candle(x, y, 0.27, 0.035, 0.22, True, int(x * 50), 0.05)
    anchor("light", (0, -0.7, 0.7))
    solid((1.05, 1.05, 0.7), (0, 0, 0.35))
    solid((0.7, 0.7, 4.0), (0, 0, 2.5))


@asset("HOR_ArcoCuernos", "Arc de banyes", "infra", "horda", budget=23000)
def arco():
    """Arc fet només de banyes trenades: 4 m de llum i 3,7 m d'alt sota la clau."""
    rng = Random(12)
    path = catmull([Vector(p) for p in ((-2.62, 0, 0.0), (-2.58, 0.03, 1.5), (-2.15, 0, 3.05), (-1.1, -0.03, 4.10), (0, 0, 4.42), (1.15, 0.03, 4.12), (2.2, 0, 3.02), (2.6, -0.03, 1.5), (2.60, 0, 0.0))], 10)
    m = len(path) - 1
    add(tube(path[::8], 0.10, MELT, 4, 6))
    for i in range(216):
        t = ((i + rng.random()) / 216) * m
        k = min(m - 1, int(t))
        p, d = path[k].lerp(path[k + 1], t - k), (path[k + 1] - path[k]).normalized()
        fat = 0.40 - 0.13 * sin(pi * t / m)
        side = Vector((0, 1, 0))
        out = side.cross(d)
        a = rng.random() * tau
        q = p + (side * cos(a) + out * sin(a)) * fat * rng.uniform(0.35, 0.75)
        s = 1 if rng.random() < 0.5 else -1
        go = (d * s * rng.uniform(0.75, 1.0) + (side * cos(a) + out * sin(a)) * rng.uniform(0.12, 0.62)).normalized()
        size = rng.uniform(0.80, 1.30)
        b, e = q - go * size * 0.42, q + go * size * 0.55
        b.z, e.z = max(0.04, b.z), max(0.06, e.z)
        bow = (side * rng.uniform(-1, 1) + out * rng.uniform(-0.3, 1.0)) * size * 0.16
        horn(b, e, rng.uniform(0.060, 0.092), bow, HORN if rng.random() < 0.25 else BONE, 4, 6)
    for t in (6, 15, 24, 33, 47, 56, 65, 74):
        p, d = path[t], path[t + 1] - path[t - 1]
        q = 0.40 - 0.12 * sin(pi * t / m)
        _, side, top = _frame(d)
        for k in range(2):
            pipe([p + d.normalized() * (0.05 * k) + (side * cos(tau * j / 10) + top * sin(tau * j / 10)) * q for j in range(11)], 0.022, ROPE, 0.02, 5, 1)
    bull_skull((0, -0.36, 4.72), 1.75, 0.02, 1.1, paint=RED)
    A.beam((0, -0.10, 4.05), (0, -0.05, 5.0), 0.09, 0.09, SLEEPER)
    A.beam((0, -0.22, 4.55), (0, 0.10, 4.45), 0.09, 0.09, SLEEPER)
    for q in (-1, 1):
        for i in range(2):
            A.tyre((q * 2.62, 0, 0.12 + 0.22 * i), (0, 0, i), 0.60 - 0.04 * i, 0.24)
        rock_heap(rng, [(q * 2.62 + 0.66 * cos(a), 0.66 * sin(a), 0) for a in (0.5, 1.9, 3.3, 4.6, 5.6)])
        chain((q * 1.80, -0.30, 3.45), (q * 0.15, -0.36, 4.22), 0.35, 0.10)
        solid((0.95, 0.95, 2.9), (q * 2.5, 0, 1.45))
    for x in (-1.0, 0.95):
        chain((x, 0.0, 4.13), (x, 0.0, 3.25), 0.0, 0.10)
        ball(0.11, (x, 0.0, 3.17), DARK, segs=8)
    solid((3.6, 0.6, 0.7), (0, 0, 4.25))


@asset("HOR_BanderaCapote", "Bandera i capot gegant", "carrer", "horda", budget=11000)
def bandera():
    """Màstil de 9,5 m fet d'una biga i un pal, amb la bandera negra i un capot de 4,4 m estès sota la verga."""
    rng = Random(2)
    ibeam((0, 0, 0), (0.12, 0.05, 5.9), 0.26, 0.22, MELT, up=(1, 0, 0))
    spike((0.13, -0.14, 4.7), (-0.05, -0.05, 9.6), 0.09, SLEEPER, 0.4, 8)
    for z in (4.95, 5.7):
        lash((0.10, -0.06, z), (0, 0, 1), 0.20, 0.20, ROPE)
    rock_heap(rng, [(0.45 * cos(a), 0.45 * sin(a), 0) for a in (0.2, 1.2, 2.2, 3.3, 4.2, 5.3)], size=(0.35, 0.55))
    A.tyre((0, 0, 0.12), (0, 0, 0), 0.62, 0.24)
    for a in (0.15, 1.1, 2.1, 3.0):
        q = Vector((1.75 * cos(a), 1.75 * sin(a), 0.12))
        cable((0.1, 0.0, 5.6), q, 0.10, 0.014, ROPE)
        spike(q + Vector((0.10 * cos(a), 0.10 * sin(a), 0.22)), q - Vector((0.05 * cos(a), 0.05 * sin(a), 0.22)), 0.03, RAIL, 0.12, 5)

    def flag(u, v):
        return (0.02 + 0.09 + 2.9 * u, -0.05 + 0.16 * u ** 0.6 * sin(u * 6.2 + v * 1.0), 9.0 - 1.9 * v - 0.30 * u * u)
    sheet(flag, 20, 9, 0.012, BLACK)
    cloth_mark(flag, 0.47, 0.50, 0.50, 0.78, RED, 0.034)
    for z in (8.95, 7.2):
        lash((-0.02, -0.07, z), (0, 0, 1), 0.105, 0.10, ROPE)
        A.beam((-0.02, -0.06, z), (0.16, -0.05, z), 0.03, 0.05, ROPE)
    # Capot: rosa per fora, groc per dins, penjat d'una verga torta
    A.pole((-2.35, -0.30, 6.05), (2.30, -0.24, 6.42), 0.075, SLEEPER)
    lash((0.05, -0.22, 6.24), (1, 0, 0.08), 0.13, 0.22, ROPE)
    top_ = [(-2.1, -0.36, 6.06), (-1.0, -0.38, 6.13), (0, -0.37, 6.22), (1.1, -0.36, 6.32), (2.1, -0.34, 6.40)]
    curve = lambda a: 3.0 + 1.5 * sin(pi * a) ** 0.7
    hang(top_, curve, PINK, (0, -1, 0), 6, 0.16, 5, 0.05, 0.10, 10, 0.02)
    hang([(x, y + 0.03, z) for x, y, z in top_], lambda a: curve(a) - 0.05, YELLOW, (0, -1, 0), 6, 0.16, 5, 0.03, 0.10, 10, 0.02)
    # Coll girat que ensenya el folre, amb vora daurada
    hang([(-0.75, -0.40, 6.18), (0, -0.40, 6.25), (0.75, -0.39, 6.32)], lambda a: 0.35 + 0.35 * sin(pi * a), YELLOW, (0, -1, 0), 3, 0.05, 7, 0.0, 0.05, 4, 0.03)
    for i in range(7):
        x = -1.95 + 0.65 * i
        lash((x, -0.30 + 0.013 * i, 6.08 + 0.052 * i), (1, 0, 0.08), 0.095, 0.07, ROPE)
    bull_skull((0.1, -0.32, 6.72), 1.1, 0.0)
    A.beam((0.06, -0.12, 6.6), (0.1, -0.30, 6.65), 0.07, 0.07, SLEEPER)
    for q in (-1, 1):
        chain((q * 2.2, -0.28, 6.22 + 0.17 * q), (q * 2.2, -0.28, 5.72 + 0.17 * q), 0.0, 0.08)
        horn((q * 2.2, -0.28, 5.76 + 0.17 * q), (q * 2.2, -0.42, 5.25 + 0.17 * q), 0.05, (q * 0.12, 0, 0), BONE, 6)
    solid((0.9, 0.9, 1.0), (0, 0, 0.5))
    solid((0.36, 0.36, 5.0), (0.05, 0, 3.0))


@asset("HOR_MuroEscudos", "Mur d'escuts de facció robats", "modul", "horda", budget=15000)
def muro_escudos():
    """Tram de 4 m × 3,4 m: els emblemes de les altres faccions, clavats i ratllats amb pintura vermella."""
    rng = Random(8)
    for x in (-1.92, 0.05, 1.90):
        A.beam((x, 0.14, 0), (x + 0.02, 0.14, 3.35), 0.15, 0.15, SLEEPER)
        A.beam((x, 0.20, 2.5), (x, 1.15, 0.05), 0.11, 0.12, SLEEPER)
    for z in (0.5, 1.6, 2.75):
        A.beam((-2.0, 0.09, z), (2.0, 0.09, z + 0.04), 0.10, 0.12, SLEEPER)
    A.boards("s", -2.0, 2.0, 0.0, 0.0, ragged(2.75, 3.4, 3, 0.215), (), GREY, 31)
    scrap(1.4, 1.0, (0.75, 0.24, 1.3), TIN_RUST, (0, 0.05, pi), 3)
    # Confederació de l'Ebre: placa partida
    with group((-1.22, -0.05, 2.28), (0, -0.10, 0)):
        f("s", 0, 0.0, 0, 1.05, 0.05, 1.05, "MAT_KcCdeSteel", 0.012)
        emblem_cde("s", 0, 0.024, 0.02, 0.40)
        for x in (-0.44, 0.44):
            for z in (-0.44, 0.44):
                ball(0.035, (x, -0.03, z), RUST, segs=6)
    inventory_plate("s", -1.28, 0.030, 1.665, "CE-0732", 0.10)
    daub("s", [(-1.70, 2.72), (-1.25, 2.30), (-0.78, 1.90)], 0.13, 0.115)
    daub("s", [(-0.80, 2.66), (-1.20, 2.26), (-1.68, 1.86)], 0.13, 0.119)
    # Tecnat: estel arrencat, penjat d'una cadena
    with group((0.02, -0.09, 2.38), (0, 0.32, 0.0)):
        emblem_tec("s", 0, 0, 0, 0.46)
    chain((0.02, -0.03, 3.12), (0.16, -0.12, 2.80), 0.0, 0.08)
    spike((0.02, -0.40, 2.45), (0.02, 0.05, 2.36), 0.035, RAIL, 0.1, 6)
    ball(0.055, (0.02, -0.41, 2.452), RAIL, segs=8)
    # Sindicat: moneda travessada per dos estocs
    with group((1.25, -0.035, 2.32), (0, -0.2, 0)):
        emblem_sco("s", 0, 0, 0, 0.46)
    for q in (-1, 1):
        sword((1.25 + q * 0.52, -0.13, 2.92), (-q * 0.72, 0.02, -0.70), 1.35, s=1.1, up=(0, 1, 0))
    # Escut de pedra d'una casa noble, aguantat amb una mènsula
    shield("s", -1.22, 0.02, 0.76, 0.78, STONE)
    ibeam((-1.75, -0.12, 0.28), (-0.70, -0.12, 0.25), 0.12, 0.16, RUST)
    for x in (-1.6, -0.85):
        A.beam((x, -0.08, 0.22), (x, 0.05, 0.0), 0.07, 0.07, RUST)
    # Senyals, tapa de claveguera i tires de bandera
    tri = [(0.0, 0.40), (-0.38, -0.24), (0.38, -0.24)]
    add(flat("s", [(0.02 + a, 1.52 + b) for a, b in tri], 0.03, 0.05, RED, "Senyal"))
    add(flat("s", [(0.02 + a * 0.70, 1.505 + b * 0.70) for a, b in tri], 0.045, 0.058, WHITE, "Senyal"))
    turn([(0, 0), (0.34, 0), (0.34, 0.035), (0.29, 0.035), (0.29, 0.022), (0, 0.022)], CAST, (1.55, -0.02, 1.38), (pi / 2, 0, 0), 20)
    for i in range(3):
        ring(0.08 + 0.08 * i, 0.012, (1.55, -0.045, 1.38), CAST, (pi / 2, 0, 0), 16, 4)
    hang([(0.42, -0.07, 1.98), (0.72, -0.08, 1.95), (1.05, -0.07, 1.99)], 1.35, "MAT_KcCdeBanner", folds=2, deep=0.05, seed=4, torn=0.4)
    hang([(1.10, -0.06, 0.98), (1.45, -0.07, 0.95), (1.85, -0.06, 0.98)], 0.85, "MAT_KcTecBanner", folds=2, deep=0.05, seed=9, torn=0.4)
    for x, z in ((0.42, 1.98), (1.05, 1.99), (1.10, 0.98), (1.85, 0.98)):
        spike((x, -0.12, z), (x, 0.02, z - 0.02), 0.022, RAIL, 0.05, 5)
    bull_mark("s", 0.02, 0.035, 0.78, 1.05, RED)
    # Coronament
    bull_skull((0.0, -0.14, 3.28), 1.15, 0.05)
    A.beam((0.03, 0.05, 2.8), (0.02, -0.02, 3.42), 0.09, 0.09, SLEEPER)
    for i, x in enumerate((-1.75, -1.2, -0.7, 0.8, 1.3, 1.78)):
        spike((x, 0.10, 2.7), (x * 1.03, 0.02, 3.75 + 0.22 * (i % 2)), 0.045, RAIL if i % 2 else SLEEPER, 0.3)
        if i in (1, 4):
            helmet((x * 1.03, 0.02, 3.62 + 0.0 * i), 0, "MAT_KcCdeSteel" if i == 1 else CREAM, (0.15, 0.1, 0.2), 1.0)
    solid((4, 0.36, 3.3), (0, 0.10, 1.65))


def _chest(loc, yaw, s=1.0, mat="MAT_KcVarnishedWood", open_=True):
    with group(loc, (0, 0, yaw), s):
        box((0.80, 0.46, 0.38), (0, 0, 0.19), mat, 0.01)
        for x in (-0.30, 0.30):
            box((0.05, 0.475, 0.385), (x, 0, 0.192), GOLD, 0.0)
        with group((0, 0.23, 0.38), (-1.0 if open_ else 0.0, 0, 0)):
            add(loft([[(x, -0.23 + 0.235 * cos(pi * i / 8), 0.17 * sin(pi * i / 8)) for i in range(9)] for x in (-0.40, 0.40)], "Tapa", mat))
        if open_:
            ingots((0, -0.02, 0.38), 0.34, 0.16, 16, 5)


def ingots(c, rx, ry, n, seed, up=None):
    """Escampall d'or: lingots i monedes grosses."""
    rng = Random(seed)
    for i in range(n):
        a, d = rng.random() * tau, rng.random() ** 0.5
        x, y = c[0] + rx * d * cos(a), c[1] + ry * d * sin(a)
        z = up(x, y) + c[2] if up else c[2] + 0.05 * (1 - d) * rng.random()
        box((0.15, 0.07, 0.045) if i % 2 else (0.09, 0.09, 0.016), (x, y, z + 0.015), GOLD, 0.0, (rng.uniform(-0.4, 0.4), rng.uniform(-0.4, 0.4), rng.random() * tau))


@asset("HOR_MontanaBotin", "Muntanya de botí", "interior", "horda", budget=17000)
def botin():
    """Munt de 4,6 m d'ample i 2,2 m d'alt: tot el que brilla, amuntegat sobre sacs, teles i cendra."""
    rng = Random(17)
    R, H = 2.25, 1.55
    real = surface(ash_bed(0, 0, R, H, ASH, 4))
    up = lambda x, y: H * (cos(pi * min(1.0, (x * x + y * y) ** 0.5 / R)) * 0.5 + 0.5)

    drapes = []

    def drape(cx, cy, w, d, mat, seed):
        drapes.append((cx, cy, w, d))
        sheet(lambda u, v: Vector((cx + (u - 0.5) * w, cy + (v - 0.5) * d, 0)) + Vector((0, 0, up(cx + (u - 0.5) * w, cy + (v - 0.5) * d) + 0.055 + 0.05 * noise.noise(Vector((u * 5, v * 5, seed))))), 12, 9, 0.014, mat, 70.0)
    drape(-0.75, -0.85, 1.7, 1.5, CAPE, 1)
    drape(0.95, 0.65, 1.6, 1.7, PURPLE, 2)
    drape(-0.7, 1.0, 1.4, 1.2, PINK, 3)
    drape(0.95, -0.95, 1.3, 1.2, YELLOW, 4)
    drape(-1.1, 0.05, 1.3, 0.9, PURPLE, 5)
    for i in range(13):
        a = tau * i / 13 + 0.2
        r = 1.75 + rng.uniform(-0.1, 0.15)
        sack(rng, (r * cos(a), r * sin(a), up(r * cos(a), r * sin(a)) + 0.10), a + 0.9, (0.62, 0.40, 0.26), HIDE_PALE)
    _chest((-0.85, -1.15, up(-0.85, -1.15) - 0.02), 0.25, 1.1)
    _chest((1.15, -0.65, up(1.15, -0.65) - 0.04), -0.6, 0.95, RED)
    _chest((-0.35, 1.25, up(-0.35, 1.25) - 0.04), 2.9, 1.0, "MAT_KcVarnishedWood", False)
    for i, (x, y, r) in enumerate(((-0.85, -1.55, 0.45), (0.35, -1.25, 0.55), (0.0, -0.45, 0.6), (1.35, 0.5, 0.5), (-1.25, 0.4, 0.5))):
        ingots((x, y, 0.018), r, r * 0.6, 16, 40 + i, lambda x, y: up(x, y) if any(abs(x - a) < c / 2 - 0.10 and abs(y - b) < d / 2 - 0.10 for a, b, c, d in drapes) else real(x, y) - 0.02)
    # Canelobres, copes i calzes
    def cup_(x, y, s, tilt=0.0):
        turn([(0, 0), (0.10, 0), (0.09, 0.02), (0.02, 0.05), (0.02, 0.15), (0.045, 0.17), (0.02, 0.19), (0.075, 0.24), (0.095, 0.34), (0.08, 0.34), (0.05, 0.25), (0, 0.24)], GOLD, (x, y, up(x, y) + 0.01), (tilt, tilt * 0.6, 0), 12)
        P[-1].scale = (s, s, s)
    for x, y, s, t in ((0.55, -1.0, 1.2, 0.1), (-0.25, -0.95, 1.0, -0.2), (0.75, 0.15, 1.3, 0.1), (-1.05, -0.25, 1.1, 1.2), (0.2, 0.9, 1.2, 0.2)):
        cup_(x, y, s, t)
    for x, y, h, ln in ((-0.45, -0.30, 1.05, -0.12), (0.62, -0.42, 0.9, 0.2), (-0.15, 0.65, 0.95, 0.1)):
        z = up(x, y)
        with group((x, y, z), (0, ln, 0.4)):
            turn([(0, 0), (0.17, 0), (0.15, 0.04), (0.035, 0.09), (0.03, h * 0.5), (0.055, h * 0.54), (0.025, h * 0.6), (0.025, h), (0, h)], GOLD, segs=10)
            for q in (-1, 0, 1):
                if q:
                    pipe([(0, 0, h * 0.72), (q * 0.14, 0, h * 0.66), (q * 0.24, 0, h * 0.78), (q * 0.24, 0, h * 0.90)], 0.013, GOLD, 0.06, 5, 2)
                turn([(0, 0), (0.05, 0.0), (0.055, 0.035), (0, 0.03)], GOLD, (q * 0.24, 0, h * (0.9 if q else 1.0)), segs=8)
                candle(q * 0.24, 0, h * (0.9 if q else 1.0) + 0.03, 0.02, 0.12, q != 1, q + 5)
    anchor("light", (0, -1.2, 2.1))
    # Quadres, rellotge i mirall
    def frame_(x, y, w, h, tilt, yaw, mat):
        with group((x, y, up(x, y) - 0.08), (tilt, 0.12 * (1 if x > 0 else -1), yaw)):
            box((w - 0.10, 0.03, h - 0.10), (0, 0, h / 2), mat, 0.0)
            for q in (-1, 1):
                box((0.09, 0.07, h), (q * (w / 2 - 0.045), 0, h / 2), GOLD, 0.012)
                box((w - 0.02, 0.065, 0.09), (0, 0, h / 2 + q * (h / 2 - 0.045)), GOLD, 0.012)
    frame_(-0.95, 0.35, 0.95, 1.25, -0.22, 0.45, "MAT_KcSgraffito")
    frame_(0.95, 0.35, 1.15, 0.85, -0.28, -0.5, "MAT_KcClothPurple")
    frame_(0.35, 1.25, 0.8, 1.0, 0.25, 0.2, RED)
    # Campana, bust, trompeta, bidó i televisor
    turn([(0.40, 0), (0.43, 0.02), (0.36, 0.14), (0.27, 0.36), (0.24, 0.52), (0.15, 0.62), (0, 0.64), (0, 0.58), (0.20, 0.48), (0.30, 0.12)], GOLD, (0.10, 0.05, H - 0.10), (0.35, 0.25, 0), 18)
    robed((-0.38, 0.10, H - 0.35), 0.35, 0.68, GOLD, 1400, False)
    with group((1.35, -1.25, up(1.35, -1.25) + 0.02), (0.1, -0.12, -0.5)):
        box((0.62, 0.46, 0.46), (0, 0, 0.23), "MAT_KcVarnishedWood", 0.02)
        box((0.42, 0.03, 0.34), (-0.07, -0.235, 0.24), DARK, 0.03)
        for z in (0.16, 0.30):
            cyl(0.03, 0.03, (0.22, -0.24, z), GOLD, (pi / 2, 0, 0), 8)
    A.drum(-1.55, 0.95, up(-1.55, 0.95) - 0.10, RED, 0.80, 0.26, True, (0.35, -0.3, 0))
    turn([(0.02, 0), (0.02, 0.45), (0.035, 0.58), (0.075, 0.68), (0.15, 0.74), (0.14, 0.74), (0.05, 0.62), (0, 0.55)], GOLD, (-0.55, -1.0, 0.75), (0.9, 0.7, 0), 12)
    for x, y, d in ((0.15, -0.55, (0.25, -0.1, 1)), (0.42, 0.35, (-0.2, 0.15, 1)), (-0.75, 0.05, (0.3, 0.1, 1))):
        sword(Vector((x, y, up(x, y) + 0.72)), (-d[0], -d[1], -d[2]), 0.95, s=1.05)
    A.tyre((1.85, 0.75, 0.24), (0.7, 0.2, 0))
    for i, (x, y, w, yaw) in enumerate(((-1.45, -0.35, 0.62, 0.5), (0.80, 1.35, 0.66, 2.2), (1.72, 0.10, 0.55, 1.4), (-0.95, 1.55, 0.55, 2.6))):
        M.crate(x, y, up(x, y) - 0.04, w, w * 0.72, 0.36, yaw, PLANKS)
        ingots((x, y, up(x, y) + 0.185), w * 0.28, w * 0.20, 7, 60 + i)
    for i, (x, y, s_) in enumerate(((0.25, -1.62, 1.1), (1.0, -1.15, 0.9), (-1.70, 0.25, 1.0), (0.05, 1.70, 1.05), (1.45, 1.10, 1.1))):   # gerros
        turn([(0, 0), (0.10, 0), (0.17, 0.12), (0.18, 0.24), (0.11, 0.36), (0.065, 0.42), (0.10, 0.48), (0.08, 0.48), (0, 0.40)], ("MAT_KcCabanyalPlainBlue", GOLD)[i % 2], (x, y, up(x, y) - 0.02), (0.15 * (i - 2), 0.2, 0), 12)
        P[-1].scale = (s_, s_, s_)
    for i, (x, y) in enumerate(((0.62, -1.55), (-0.25, -1.75), (-1.35, 1.15))):
        helmet((x, y, up(x, y) + 0.02), 0, (OCHRE, SOOT, RED)[i], (0.3, 0.2, i), 1.2)
    turn([(0.17, 0), (0.19, 0.0), (0.20, 0.07), (0.17, 0.07)], GOLD, (-0.30, -0.62, up(-0.3, -0.62) + 0.05), (-0.3, 0.1, 0), 12)      # corona
    for i in range(6):
        a = tau * i / 6
        spike((-0.30 + 0.18 * cos(a), -0.64 + 0.18 * sin(a), up(-0.3, -0.62) + 0.10 - 0.05 * sin(a)), (-0.30 + 0.215 * cos(a), -0.61 + 0.215 * sin(a), up(-0.3, -0.62) + 0.23 - 0.05 * sin(a)), 0.03, GOLD, 0.1, 4)
    bull_skull((0.10, -0.62, H + 0.42), 0.85, 0.1, tilt=-0.15)
    A.beam((0.10, -0.58, H - 0.45), (0.10, -0.50, H + 0.45), 0.06, 0.06, SLEEPER)
    solid((3.4, 3.2, 0.8), (0, 0, 0.4))
    solid((1.9, 1.7, 1.3), (0, 0, 1.0))


# Fosc com un toro de debò: acer cremat i fosa, amb retalls de color
BLACK_BULL = (MELT, "MAT_CarRust", MELT, SHEET, CAST, "MAT_KcMetalGrey", MELT, RED, "MAT_CarRust", CAST, TIN_RUST)


@asset("HOR_ToroChatarra", "Toro de ferralla gegant", "infra", "horda", budget=26000)
def toro():
    """L'emblema fet monument: 6,5 m d'alt i 10 m de llarg, a punt d'envestir. S'hi pot passar per sota."""
    rng = Random(1)
    body = body_surf([(3.05, 3.55, .30, .40), (2.85, 3.50, .85, 1.00), (2.1, 3.42, 1.12, 1.22), (1.1, 3.28, 1.02, 1.15), (0.1, 3.22, 1.10, 1.22), (-0.9, 3.42, 1.32, 1.52),
                      (-1.8, 3.72, 1.38, 1.72), (-2.6, 3.62, 1.12, 1.45), (-3.25, 3.40, .84, 1.08), (-3.75, 3.22, .66, .86)])
    core(body, 0.93, MELT, 16, 16)
    hole = [(0.40, 0.60, -2.15, -1.05)]
    skin(body, 0.03, 0.97, -2.75, 2.75, 10, 8, BLACK_BULL, 3, 0.03, 0.09, 0.03, holes=hole)
    # Costellam de tubs d'escapament amb foc a dins
    sheet(lambda u, v: body(0.375 + 0.25 * u, -2.2 + 1.2 * v) * 1.0 + Vector((0.055, 0, 0)), 6, 5, 0.02, FIRE)
    for i in range(6):
        t = 0.39 + 0.044 * i
        pipe([body(t, a) + Vector((-0.07, 0, 0)) for a in (-2.35, -2.0, -1.6, -1.2, -0.85)], 0.050, RAIL if i % 2 else RUST, 0.2, 7, 2)
    anchor("light", (-1.6, 0.2, 2.9))
    # Filera de llandes i punxes pel llom
    for i in range(8):
        t = 0.14 + 0.095 * i
        p = body(t, 0.0)
        spike(p - Vector((0, 0, 0.15)), p + Vector((rng.uniform(-0.1, 0.1), 0.25, 0.62 + 0.45 * sin(pi * t))), 0.095, (RAIL, BONE, BONE)[i % 3], 0.4, 6)

    def limb(path, radii, seed, joints):
        surf = tube_surf(path, radii)
        core(surf, 0.90, MELT, 9, 8)
        skin(surf, 0.0, 0.98, 0.0, tau, 5, 4, BLACK_BULL, seed, 0.02, 0.05, 0.0, (2, 2))
        for t, r in joints:
            p = sum((surf(t, tau * j / 8) for j in range(8)), Vector()) / 8
            turn([(0, -r * 1.02), (r * 0.30, -r * 1.02), (r * 0.36, -r * 0.85), (r * 0.80, -r * 0.75), (r * 0.92, -r * 0.92), (r, -r * 0.92), (r, r * 0.92), (r * 0.92, r * 0.92), (r * 0.80, r * 0.75), (r * 0.36, r * 0.85), (r * 0.30, r * 1.02), (0, r * 1.02)],
                 RUST, p, (0, pi / 2, 0), 14)

    def hoof(x, y, z, pitch=0.0):
        with group((x, y, z), (pitch, 0, 0)):
            for q in (-1, 1):
                add(loft([[(q * (0.125 + a * w), b * d + o, h) for a, b in ((-1, -1), (0.2, -1.15), (1, -0.6), (1, 0.8), (0.4, 1), (-1, 1))] for w, d, o, h in ((0.115, 0.30, -0.06, 0.0), (0.110, 0.27, -0.03, 0.14), (0.085, 0.18, 0.03, 0.40))], "Peulla", CAST))
    for q in (-1, 1):
        limb([(q * 0.72, 2.25, 3.35), (q * 0.98, 1.72, 2.25), (q * 0.95, 2.62, 1.30), (q * 0.95, 2.36, 0.36)], [0.82, 0.46, 0.26, 0.20], 20 + q, ((0.36, 0.36), (0.68, 0.27)))
        hoof(q * 0.95, 2.28, 0.0)
    limb([(-0.85, -1.70, 3.15), (-1.05, -1.95, 1.95), (-1.05, -1.72, 1.15), (-1.05, -1.85, 0.36)], [0.80, 0.40, 0.25, 0.20], 24, ((0.34, 0.34), (0.68, 0.25)))
    hoof(-1.05, -1.92, 0.0)
    # Pota dreta alçada, gratant el terra
    limb([(0.85, -1.75, 3.15), (1.02, -2.55, 2.20), (1.02, -2.60, 1.45), (1.02, -1.95, 0.98)], [0.80, 0.40, 0.25, 0.20], 26, ((0.36, 0.34), (0.68, 0.25)))
    hoof(1.02, -1.70, 0.70, -0.75)
    with group((0, -3.55, 3.45), (0.62, 0, 0.0)):
        head = body_surf([(0.45, -0.10, .66, .80), (0.05, -0.05, .84, .84), (-0.40, -0.10, .74, .76), (-0.85, -0.22, .54, .58), (-1.25, -0.30, .50, .46), (-1.52, -0.32, .48, .40), (-1.66, -0.32, .38, .30)], 0.72)
        core(head, 0.93, MELT, 10, 14)
        skin(head, 0.05, 0.93, -2.9, 2.9, 5, 6, BLACK_BULL, 31, 0.02, 0.05, 0.0, (2, 2))
        scrap(1.05, 1.05, (0, -0.30, 0.70), SHEET, (-pi / 2 + 0.30, 0, 0), 5, 0.04, 0.10)       # capó al front
        turn([(0.30, 0), (0.42, 0.02), (0.44, 0.16), (0.36, 0.30), (0.20, 0.34), (0, 0.34)], RUST, (0, -1.44, -0.32), (pi / 2, 0, 0), 16)
        P[-1].scale = (1.22, 0.98, 1.0)
        for q in (-1, 1):
            turn([(0.06, 0), (0.10, 0), (0.10, 0.20), (0.07, 0.20), (0.06, 0.02)], DARK, (q * 0.26, -1.62, -0.20), (pi / 2 - 0.3, 0, q * 0.45), 10)
            anchor("smoke", (q * 0.3, -5.4, 2.1))
            # Ulls: fars encesos sota una cella de xapa
            with group((q * 0.70, -0.62, 0.22), (0, 0, q * 0.95)):
                turn([(0, -0.10), (0.17, -0.10), (0.18, 0.05), (0.15, 0.05), (0.14, 0.0), (0, 0.0)], RAIL, (0, 0, 0), (pi / 2, 0, 0), 14)
                turn([(0, -0.02), (0.138, -0.02), (0.09, 0.03), (0, 0.045)], FIRE, (0, 0, 0), (pi / 2, 0, 0), 12)
                box((0.48, 0.24, 0.04), (0, -0.04, 0.20), RUST, 0.0, (0.35, -q * 0.30, 0))
            # Orelles de planxa i banyes de virolles
            add(loft([[(q * (0.70 + 0.75 * t), 0.10 + 0.10 * t + b * w, 0.02 - 0.20 * t + c * w) for b, c in ((-1, 0), (0, 0.45), (1, 0), (0, 0.15))] for t, w in ((0, 0.10), (0.35, 0.20), (0.7, 0.17), (1.0, 0.02))], "Orella", "MAT_CarRust"))
            turn([(0.30, 0), (0.36, 0.05), (0.34, 0.22), (0.28, 0.24)], CAST, (q * 0.50, -0.05, 0.42), (0, q * 1.15, 0), 14)
        pipe([(0.24 * cos(a), -1.74 - 0.08 * abs(sin(a)), -0.56 + 0.26 * sin(a)) for a in [tau * i / 12 for i in range(13)]], 0.040, GOLD, 0.05, 7, 1)
        box((0.66, 0.85, 0.12), (0, -1.00, -0.78), "MAT_CarRust", 0.02, (0.14, 0, 0))              # barra
    for q in (-1, 1):
        big_horn([(q * 0.52, -3.80, 3.74), (q * 1.30, -3.95, 3.84), (q * 2.05, -4.40, 4.25), (q * 2.30, -5.00, 5.05), (q * 1.90, -5.30, 6.00)], 0.33, 0.035, 9, (BONE, BONE, BONE, SHEET), 11)
    # Banderilles clavades al morrillo i cua de cable
    for i, (t, a, lx, m) in enumerate(((0.70, 0.35, 0.40, (CAPE, WHITE)), (0.70, -0.35, -0.45, (PINK, OCHRE)), (0.62, -0.18, -0.15, (CAPE, OCHRE)))):
        banderilla(body(t, a), (lx, 0.55, 1.0), s=2.7, mats=m)
    tail = [(0, 2.95, 3.75), (0.05, 3.50, 4.15), (0.12, 3.95, 3.55), (0.10, 4.00, 2.60), (0.0, 4.05, 2.05)]
    add(tube(tail, 0.10, CAST, 5, 8, 0.055))
    for i in range(12):
        a = tau * i / 12
        pipe([(0.0, 4.05, 2.12), (0.16 * cos(a), 4.05 + 0.16 * sin(a), 1.75), (0.13 * cos(a), 4.07 + 0.13 * sin(a), 1.05 + 0.15 * (i % 3))], 0.030, (RUST, DARK)[i % 2], 0.1, 5, 2, 0.008)
    # Lligat a terra amb cadenes, sobre cendra i ofrenes
    ash_bed(0, -0.2, 3.7, 0.12, SAND, 3)
    for q in (-1, 1):
        chain(body(0.93, q * 1.9), (q * 2.60, -2.75, 0.20), 0.25, 0.26, MELT)
        spike((q * 2.67, -2.82, 0.55), (q * 2.55, -2.68, -0.05), 0.07, RAIL, 0.2)
        rock_heap(rng, [(q * 2.55 + 0.2, -2.95, 0), (q * 2.45, -2.55, 0)], size=(0.4, 0.55))
    candles([(-1.05 + 0.42 * cos(a), -1.90 + 0.45 * sin(a), 0.05) for a in (2.6, 3.4, 4.2, 5.0)], 9, 1.0)
    solid((2.6, 6.2, 2.5), (0, -0.3, 3.45))
    solid((1.7, 2.0, 2.4), (0, -4.2, 2.9))
    for x, y in ((-0.95, 2.4), (0.95, 2.4), (-1.05, -1.85)):
        solid((0.7, 1.0, 2.3), (x, y, 1.15))
