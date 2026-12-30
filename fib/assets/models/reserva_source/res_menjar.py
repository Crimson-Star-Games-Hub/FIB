"""Menjar: embotits, pa, formatge, fruita, sacs i plats servits."""
from math import acos, cos, pi, radians, sin, tau
from random import Random

from furn_lib import ball, box, cushion, cyl, group, pipe, ring, sheet, turn
from res_cuina_lib import (BAK, BRASS, BREAD, CHEESE, CHR, DARK, FAT, FRONT, GREEN, IRON, L, MEAT, OAK, PAPER, PINE, PORC, RED, YOUNG, ZINC, add, band, board, body,
                           cut, egg, fork, knife, loft, plate, rim_braid, sector, sections, slab, spoon, vessel, weave, worm)

FAMILY = "cuina"
STEEL, STRAW, ROPE = "MAT_FnSteel", "MAT_RvStraw", "MAT_RvRope"


def _outline(fine, zc, k=1.0, x0=-9, x1=9):
    """Contorn del tall horitzontal d'un cos fet amb `body` a l'alçada zc."""
    up, low = [], []
    for x, y, z, ry, rz in fine:
        q = (zc - z) / rz
        if abs(q) < 1 and x0 < x < x1:
            a = ry * (1 - q * q) ** 0.5 * k
            up.append((x, y + a))
            low.append((x, y - a))
    return up + low[::-1]


def ham_stand():
    """Pernil encetat al suport, amb ganivet llarg i talls en un plat."""
    slab(0.46, 0.20, 0.03, [(0, 0.004), (0.004, 0), (0.026, 0), (0.030, 0.004)], OAK, (0, 0, 0), n=4)
    # Pal amb anella i cargols, i dents de l'altra banda
    pipe([(0.185, 0, 0.026), (0.200, 0, 0.300)], 0.011, STEEL, 0, 12, 1)
    turn([(0, 0), (0.024, 0), (0.024, 0.005), (0.014, 0.010), (0, 0.010)], STEEL, (0.185, 0, 0.029), segs=18)
    with group((0.215, 0, 0.335), (0, radians(64), 0)):
        ring(0.038, 0.0065, (0, 0, 0), STEEL, a=26, b=8)
        for i in range(3):
            a = tau * i / 3 + pi / 2
            pipe([(0.030 * cos(a), 0.030 * sin(a), 0), (0.062 * cos(a), 0.062 * sin(a), 0)], 0.0035, STEEL, 0, 8, 1)
            cyl(0.011, 0.005, (0.063 * cos(a), 0.063 * sin(a), 0), STEEL, (0, pi / 2, a), 8, 0.0015)
    slab(0.05, 0.12, 0.01, [(0.028, 0), (0.060, 0), (0.064, 0.004)], OAK, (-0.175, 0, 0), n=3)
    for y in (-0.03, 0.0, 0.03):
        turn([(0, 0), (0.0035, 0), (0, 0.030)], STEEL, (-0.175, y, 0.063), segs=8)
    # Pernil: maça, garró i peülla, inclinat; tall pla per dalt
    with group((-0.155, 0, 0.152), (0, radians(-24), 0)):
        secs = [(-0.135, 0, 0.0, 0.010, 0.010), (-0.128, 0, 0.0, 0.052, 0.045), (-0.09, 0, 0.0, 0.096, 0.077), (-0.02, 0, 0.004, 0.110, 0.084), (0.07, 0, 0.004, 0.096, 0.073), (0.16, 0, -0.002, 0.064, 0.054),
                (0.24, 0, -0.010, 0.038, 0.037), (0.32, 0, -0.012, 0.029, 0.030), (0.40, 0, -0.008, 0.025, 0.026), (0.445, 0, -0.004, 0.026, 0.028)]
        fine = body(secs, "MAT_FnFishDry", 24, 4)
        from furn_lib import P
        cut(P[-1], [L.box((0.60, 0.4, 0.2), (-0.05, 0, 0.132), mat_name=FAT, bevel=0.0)])
        zc = 0.032
        out = _outline(fine, zc, 0.985)
        o = loft([[(a, b, z) for a, b in out] for z in (zc - 0.004, zc + 0.0022)], "Greix", FAT)
        add(o)
        o = loft([[(a, b, z) for a, b in _outline(fine, zc, 0.86, -0.112, 0.16)] for z in (zc, zc + 0.0045)], "Magre", MEAT)
        add(o)
        for i in range(7):
            a = -0.09 + 0.034 * i
            worm([(a, -0.055 + 0.01 * (i % 3), zc + 0.0043, 0.0008), (a + 0.012, 0.0, zc + 0.0046, 0.0022), (a - 0.002, 0.05 - 0.008 * (i % 2), zc + 0.0043, 0.0008)], FAT, 5, 3, 0.5)
        # Peülla negra partida
        for s in (-1, 1):
            worm([(0.436, s * 0.010, -0.004, 0.017), (0.462, s * 0.012, -0.002, 0.017), (0.490, s * 0.010, -0.008, 0.011), (0.502, s * 0.008, -0.013, 0.004)], DARK, 10, 3)
        ring(0.0275, 0.003, (0.405, 0, -0.008), ROPE, (0, pi / 2, 0), 16, 6)
    with group((0.05, -0.155, 0.0005), (0, 0, 0.12)):
        knife(0.27, 0.016, BAK)
    plate(-0.22, -0.20, 0, 0.095)
    for i in range(6):
        a = tau * i / 6
        with group((-0.22 + 0.045 * cos(a), -0.20 + 0.045 * sin(a), 0.014), (0.1, 0.12, a)):
            sheet(lambda u, v: (-0.034 + 0.068 * u, -0.017 + 0.034 * v, 0.005 * sin(u * 7 + i) * v + 0.003 * sin(v * 5)), 7, 3, 0.0012, MEAT if i % 3 else FAT)


def _string_hook(z=0.0):
    slab(0.03, 0.06, 0.008, [(0, 0), (-0.005, 0)], IRON, (0, 0, z), axis="y", n=3)
    pipe([(0, -0.004, z + 0.012), (0, -0.055, z + 0.010), (0, -0.075, z + 0.030)], 0.0045, IRON, 0.018, 8, 4)


def chorizo_string():
    """Ristra de xoriços: ferradures lligades de dues en dues a un cordill."""
    rng = Random(3)
    _string_hook()
    y = -0.055
    pipe([(-0.004, y, 0.020), (-0.007, y, -0.30), (0, y, -0.62)], 0.0022, ROPE, 0.05, 5, 3)
    pipe([(0.004, y, 0.020), (0.007, y, -0.30), (0, y, -0.62)], 0.0022, ROPE, 0.05, 5, 3)
    for i in range(6):
        z = -0.05 - 0.095 * i
        a = (0.10, -0.08, 0.06, -0.10, 0.08, -0.05)[i]
        with group((0, y + (0.019 if i % 2 else -0.019), z), (0, 0, a)):
            r, w, h = 0.0165 * rng.uniform(0.93, 1.06), 0.060 + rng.uniform(-0.006, 0.006), 0.165 + rng.uniform(-0.015, 0.015)
            worm([(-0.006, 0, 0.004, 0.003), (-0.018, 0, -0.012, r * 0.85), (-w * 0.82, 0, -0.05, r), (-w, 0, -h * 0.60, r * 1.04), (-w * 0.62, 0, -h * 0.92, r), (0, 0, -h, r * 1.03), (w * 0.62, 0, -h * 0.92, r), (w, 0, -h * 0.60, r * 1.04),
                  (w * 0.82, 0, -0.05, r), (0.018, 0, -0.012, r * 0.85), (0.006, 0, 0.004, 0.003)], MEAT, 11, 3, wob=0.0035, seed=i)
            ring(0.0085, 0.0028, (0, 0, 0.001), ROPE, a=12, b=5)
            for s in (-1, 1):
                pipe([(s * 0.004, 0, 0.004), (s * 0.016, -0.010, 0.012), (s * 0.026, -0.012, 0.0)], 0.0014, ROPE, 0.006, 4, 2)


def garlic_braid():
    """Ristra d'alls: trena de palla amb cabeces a banda i banda."""
    rng = Random(6)
    _string_hook()
    y = -0.055
    ring(0.018, 0.004, (0, y, 0.003), STRAW, FRONT, 16, 6)
    n = 40
    for ph in (0, tau / 3, 2 * tau / 3):
        pts = [(0.012 * sin(ph + i * 0.62), y + 0.007 * sin(2 * (ph + i * 0.62)), -0.012 - 0.62 * i / n, 0.0085) for i in range(n + 1)]
        worm(pts, STRAW, 6, 1)
    for i in range(18):
        s = 1 if i % 2 else -1
        z = -0.085 - 0.0305 * i
        r = 0.031 * rng.uniform(0.85, 1.1)
        with group((s * (0.012 + 0.004 * rng.random()), y - 0.010 * (i % 4 < 2), z), (rng.uniform(-0.45, 0.05), s * radians(-52), rng.uniform(0, 3))):
            rings = []
            for k, zz in ((0.12, -1.02), (0.55, -0.95), (0.92, -0.55), (1.0, -0.10), (0.84, 0.38), (0.45, 0.80), (0.20, 1.12), (0.15, 1.5)):
                rings.append([(r * k * (1 + 0.075 * cos(7 * tau * j / 14)) * cos(tau * j / 14), r * k * (1 + 0.075 * cos(7 * tau * j / 14)) * sin(tau * j / 14), r * zz * 0.86 - r) for j in range(14)])
            o = loft(rings, "All", "MAT_RvIvory" if i % 5 else "MAT_RvFat")
            L._shade(o, 70)
            add(o)
    for k in range(7):
        a = k * 0.9
        pipe([(0.004 * cos(a), y + 0.004 * sin(a), -0.62), (0.018 * cos(a), y + 0.012 * sin(a), -0.68 - 0.012 * (k % 3))], 0.002, STRAW, 0, 4, 1)


def pepper_string():
    """Enfilall de pebrots de bola i bitxos secs."""
    rng = Random(9)
    _string_hook()
    y = -0.055
    pipe([(0, y, 0.022), (0, y, -0.60)], 0.002, ROPE, 0, 5, 1)
    ring(0.010, 0.002, (0, y, 0.014), ROPE, FRONT, 12, 5)
    for i in range(15):
        a = i * 2.4
        z = -0.05 - 0.036 * i
        with group((0, y, z), (0, 0, a)):
            if i % 3 != 2:
                r = 0.030 * rng.uniform(0.85, 1.1)
                with group((0.012, 0, 0), (0, radians(118), 0)):
                    rings = []
                    for k, zz in ((0.20, 0.02), (0.75, 0.0), (1.0, 0.35), (0.98, 0.85), (0.70, 1.35), (0.25, 1.55)):
                        rings.append([(r * k * (1 + 0.10 * sin(5 * tau * j / 15 + zz * 1.3)) * cos(tau * j / 15), r * k * (1 + 0.10 * sin(5 * tau * j / 15 + zz * 1.3)) * sin(tau * j / 15), r * zz) for j in range(15)])
                    o = loft(rings, "Nyora", "MAT_RvPaintMaroon")
                    L._shade(o, 60)
                    add(o)
                    turn([(0, -0.012), (0.0035, -0.012), (0.003, 0.0), (0.011, 0.002), (0, 0.003)], "MAT_RvLeafOlive", segs=8)
            else:
                worm([(0.006, 0, 0.0, 0.004), (0.020, 0, -0.010, 0.0125), (0.048, 0.006, -0.040, 0.013), (0.060, 0.0, -0.080, 0.009), (0.052, -0.008, -0.115, 0.002)], RED, 9, 3, wob=0.003, seed=i)
                pipe([(0.0, 0, 0.004), (0.010, 0, -0.002)], 0.003, "MAT_RvLeafOlive", 0, 6, 1)


def cheese_cut():
    """Formatge manxec amb una falca tallada, sobre fusta i amb ganivet."""
    slab(0.36, 0.26, 0.05, [(0, 0.004), (0.004, 0), (0.017, 0), (0.021, 0.004)], OAK, (0.02, 0, 0), n=6)
    z = 0.0213
    R, H, t = 0.098, 0.082, 0.004
    rind = [(0.001, 0), (R - 0.012, 0), (R - 0.002, 0.008), (R, 0.02), (R, H - 0.02), (R - 0.002, H - 0.008), (R - 0.012, H), (0.001, H), (0.001, H - t), (R - 0.014, H - t), (R - t, H - 0.020), (R - t, 0.020), (R - 0.014, t), (0.001, t)]
    core = [(0.002, t - 0.001), (R - 0.0145, t - 0.001), (R - t + 0.001, 0.020), (R - t + 0.001, H - 0.020), (R - 0.0145, H - t + 0.001), (0.002, H - t + 0.001)]

    def piece(a0, a1, n):
        sector(rind, a0, a1, "MAT_FnFishDry", n)
        sector(core, a0 + 0.010, a1 - 0.010, CHEESE, n)
    with group((-0.045, 0.012, z)):
        piece(radians(-10), radians(285), 30)
        # Relleu d'espart als costats
        for i in range(34):
            a = radians(-6 + 287 * i / 33)
            with group((0, 0, 0), (0, 0, a)):
                box((0.0024, 0.0042, 0.050), (R + 0.0004, 0, H / 2), "MAT_FnFishDry", 0.0008, (0.5 if i % 2 else -0.5, 0, 0), 1)
    with group((0.030, -0.035, z)):
        piece(radians(-68), radians(-34), 6)
    with group((0.100, 0.062, z + 0.0005), (0, 0, 2.2)):
        board([(0, -0.012), (0.090, -0.003), (0.090, 0.003), (0, 0.012)], 0.0, 0.007, CHEESE, "z")
    with group((0.165, -0.020, z + 0.0004), (0, 0, radians(80))):
        knife(0.12, 0.026)
    for i in range(7):
        box((0.006, 0.004, 0.003), (0.02 + 0.015 * i, -0.105 + 0.011 * (i * 3 % 4), z + 0.0018), CHEESE, 0.001, (0.2, 0.3, i))


def _loaf(l, w, h, x1=None, seed=0, scores=3):
    """Pa de pagès de base plana amb talls a la crosta; `x1` = on s'ha tallat."""
    a = l / 2
    secs = [(-a, 0, h * 0.35, 0.01, 0.01), (-a * 0.95, 0, h * 0.38, w * 0.22, h * 0.36), (-a * 0.7, 0, h * 0.42, w * 0.40, h * 0.52), (-a * 0.25, 0, h * 0.45, w * 0.5, h * 0.58)]
    if x1 is None:
        secs += [(a * 0.25, 0, h * 0.45, w * 0.5, h * 0.58), (a * 0.7, 0, h * 0.42, w * 0.40, h * 0.52), (a * 0.95, 0, h * 0.38, w * 0.22, h * 0.36), (a, 0, h * 0.35, 0.01, 0.01)]
    else:
        secs += [(x1, 0, h * 0.45, w * 0.485, h * 0.565)]
    fine = body(secs, BREAD, 24, 4, wob=0.007 if x1 is None else 0.0, seed=seed, floor=0.0)
    for i in range(scores):
        x = (-0.45 + 0.45 * i) * a if x1 is None else -a * 0.55 + i * (x1 + a * 0.45) / max(1, scores)
        # Obertura de la crosta, més clara
        pts = []
        for k in range(7):
            u = -0.62 + 1.24 * k / 6
            xx = x + 0.10 * w * u
            s = min(fine, key=lambda f: abs(f[0] - xx))
            pts.append((xx, s[3] * sin(u), s[2] + s[4] * cos(u) - 0.0025, 0.0085 * (1 - (k / 3 - 1) ** 2) ** 0.5 + 0.001))
        worm(pts, FAT, 8, 2, 0.7)
    return fine


def _slice(w, h, t=0.014):
    """Llesca: crosta i molla, dreta al pla YZ."""
    def out(k, x):
        return [(x, w * 0.485 * k * cos(tau * j / 24), max(0.0035 * (1 - k) * 60 * 0.02 + (0.004 if k < 1 else 0), h * 0.45 + h * 0.565 * k * sin(tau * j / 24))) for j in range(24)]
    o = loft([out(1, -t / 2), out(1, t / 2)], "Crosta", BREAD)
    L._shade(o, 40)
    add(o)
    o = loft([out(0.93, -t / 2 - 0.0015), out(0.93, t / 2 + 0.0015)], "Molla", FAT)
    add(o)


def bread_loaf():
    """Pa de pagès encetat amb dues llesques, sobre una fusta amb ganivet de serra."""
    slab(0.42, 0.24, 0.03, [(0, 0.004), (0.004, 0), (0.016, 0), (0.020, 0.004)], PINE, (0.02, 0, 0), n=4)
    z = 0.0203
    with group((-0.02, 0.018, z), (0, 0, 0.08)):
        l, w, h, x1 = 0.28, 0.185, 0.112, 0.045
        _loaf(l, w, h, x1, 1, 3)
        with group((x1 - 0.0055, 0, 0)):
            _slice(w, h)
        with group((x1 + 0.055, 0.0, 0.0014), (0, radians(-22), 0.05)):
            _slice(w, h)
    with group((-0.03, -0.100, z + 0.0005), (0, 0, 0.03)):
        knife(0.20, 0.026, OAK)
    rng = Random(2)
    for i in range(22):
        s = rng.uniform(0.0015, 0.004)
        box((s * 1.5, s, s), (0.09 + rng.uniform(-0.05, 0.09), rng.uniform(-0.09, 0.08), z + s / 2), BREAD if i % 2 else FAT, 0, (0.3, 0.2, i))


def bread_basket():
    """Cistell de vímet amb drap, barres, panets i un pa rodó."""
    sy = 0.72

    def R(t):
        return 0.150 + 0.048 * t ** 0.8
    weave(R, 0.004, 0.125, 8, 15, "MAT_RvWicker", sy=sy, r=0.004, amp=0.005)
    with group((0, 0, 0)):
        pts = [(0.150 * cos(tau * i / 30), 0.150 * sy * sin(tau * i / 30)) for i in range(30)]
        o = loft([[(a, b, z) for a, b in pts] for z in (0.0015, 0.010)], "Fons", "MAT_RvWicker")
        add(o)
    rim_braid(R(1) + 0.002, 0.130, "MAT_RvWicker", sy, 0.010, 60)
    for s in (-1, 1):
        pipe([(s * 0.196, -0.045, 0.125), (s * 0.236, -0.038, 0.175), (s * 0.236, 0.038, 0.175), (s * 0.196, 0.045, 0.125)], 0.007, "MAT_RvWicker", 0.03, 8, 4)
    # Drap folrant el cistell amb la punta caient per davant

    def cloth(u, v):
        a = tau * u
        q = R(1) * (0.30 + 0.66 * v) if v < 0.75 else R(1) * 0.80 + (v - 0.75) * 0.24
        f = 1 + 0.03 * sin(9 * a) * v
        z = 0.035 + 0.075 * (v / 0.75) ** 1.5 if v < 0.75 else 0.110 + 0.052 * sin((v - 0.75) / 0.25 * 2.6) * (0.92 + 0.20 * sin(5 * a + 1))
        return (q * f * cos(a), q * f * sin(a) * sy, z)
    sheet(cloth, 54, 12, 0.003, "MAT_FnLinen")
    with group((-0.075, 0.010, 0.062), (0.1, 0, 0.5)):
        _loaf(0.17, 0.14, 0.085, seed=4, scores=2)
    for i, (x, y, a) in enumerate(((0.045, 0.055, 0.25), (0.055, 0.005, 0.05))):
        with group((x, y, 0.120), (0, radians(-17), a)):
            worm([(-0.17, 0, 0, 0.006), (-0.155, 0, 0, 0.020), (-0.08, 0, 0.002, 0.027), (0.05, 0, 0.002, 0.028), (0.135, 0, 0, 0.021), (0.155, 0, 0, 0.005)], BREAD, 14, 4, 0.85, wob=0.003, seed=i)
            for k in range(5):
                x0 = -0.11 + 0.052 * k
                worm([(x0 - 0.018, -0.010, 0.0205, 0.0015), (x0, 0, 0.0238, 0.0055), (x0 + 0.018, 0.010, 0.0205, 0.0015)], FAT, 7, 3, 0.6)
    for x, y, z in ((0.095, -0.060, 0.098), (0.030, -0.070, 0.092), (-0.02, 0.075, 0.105)):
        with group((x, y, z), (0.15, 0.1, x * 30)):
            turn([(0, -0.020), (0.026, -0.018), (0.037, 0.0), (0.030, 0.020), (0.012, 0.029), (0, 0.030)], BREAD, segs=20, angle=80, smooth=2)
            worm([(-0.020, 0, 0.0265, 0.001), (0, 0.001, 0.0305, 0.0045), (0.020, 0, 0.0265, 0.001)], FAT, 7, 3, 0.6)


def pastry_tray():
    """Safata de rebosteria: pastissos de carn, croissants, banyes de crema i borratxos."""
    slab(0.46, 0.32, 0.03, [(0, 0.012), (0.004, 0.006), (0.018, 0), (0.021, -0.004), (0.022, 0.0), (0.008, 0.010)], "MAT_FnSteel", n=5)
    # Paper de blonda festonejat
    pts = []
    for i in range(120):
        a = tau * i / 120
        c, s = cos(a), sin(a)
        k = 1 / (abs(c) ** 6 + abs(s) ** 6) ** (1 / 6)
        q = 1 + 0.018 * abs(sin(a * 18))
        pts.append((0.205 * c * k * q, 0.136 * s * k * q))
    board(pts, 0.0088, 0.0098, PAPER, "z")
    z = 0.0101
    # Pastís de carn murcià: base i tapa de pasta en espiral
    for x in (-0.155, -0.055):
        y = 0.072
        vessel([(0.034, 0), (0.044, 0.026), (0.046, 0.028)], 0.004, BREAD, (x, y, z), segs=26)
        turn([(0, 0.020), (0.0405, 0.020), (0.0405, 0.025), (0, 0.029)], FAT, (x, y, z), segs=24)
        sp = [(x + (0.004 + 0.036 * t / 40) * cos(t * 0.52), y + (0.004 + 0.036 * t / 40) * sin(t * 0.52), z + 0.0315 - 0.004 * (t / 40) ** 2 + 0.001 * sin(t * 2.1), 0.0048) for t in range(41)]
        worm(sp, BREAD, 7, 1, 0.9)
    # Croissants: mitja lluna amb plecs
    for i in range(3):
        with group((0.055 + 0.062 * i, 0.070, z), (0, 0, radians(80 + 6 * i))):
            pts = []
            for k in range(19):
                t = k / 18
                a = pi * (0.10 + 0.80 * t)
                r = 0.0045 + 0.0165 * sin(pi * t) ** 0.8
                r *= 0.90 + 0.14 * ((k * 1.0) % 3) / 2
                pts.append((0.042 * cos(a), 0.042 * sin(a) - 0.028, r * 0.85, r))
            worm(pts, BREAD, 12, 1, 0.9, floor=0.0, angle=35)
    # Banyes de crema
    for i in range(3):
        with group((-0.150 + 0.058 * i, -0.050, z + 0.018), (0, 0, radians(-90))):
            pts = [(-0.045 + 0.090 * k / 16, 0, -0.012 * (1 - k / 16), 0.005 + 0.0135 * k / 16 + (0.0013 if k % 2 else 0)) for k in range(17)]
            worm(pts, BREAD, 12, 1, angle=35)
            worm([(0.040, 0, 0, 0.0165), (0.050, 0, 0.001, 0.0155), (0.058, 0, 0.002, 0.009), (0.061, 0, 0.002, 0.002)], "MAT_RvIvory", 12, 3)
    # Borratxos amb xocolata i cirera
    for i in range(2):
        for j in range(3):
            x, y = 0.045 + 0.056 * j, -0.030 - 0.058 * i
            cushion((0.044, 0.044, 0.024), (x, y, z + 0.0138), BREAD, 0.1, (0, 0, 0.05 * (i - j)), 0.005, 0.0012, 6, seed=i + j)
            cushion((0.046, 0.046, 0.007), (x, y, z + 0.0280), "MAT_FnStain" if (i + j) % 2 else "MAT_RvIvory", 0.5, (0, 0, 0.05 * (i - j)), 0.0034, 0.0015, 6, seed=j)
            if (i, j) != (1, 1):
                ball(0.0075, (x, y, z + 0.0375), RED, segs=10)


def egg_basket():
    """Cistell de filferro amb ous sobre palla."""
    rng = Random(7)

    def R(z):
        return 0.075 + 0.055 * sin(min(1.0, z / 0.085) * pi / 2)
    for z in (0.004, 0.030, 0.056, 0.082, 0.108):
        ring(R(z), 0.0026 if z < 0.1 else 0.004, (0, 0, z), IRON, a=34, b=6)
    for i in range(20):
        a = tau * i / 20
        pipe([(R(z) * cos(a), R(z) * sin(a), z) for z in (0.004, 0.030, 0.056, 0.082, 0.110)], 0.0018, IRON, 0.02, 5, 2)
    for i in range(4):
        a = pi * i / 4
        pipe([(-0.075 * cos(a), -0.075 * sin(a), 0.004), (0.075 * cos(a), 0.075 * sin(a), 0.004)], 0.0018, IRON, 0, 5, 1)
    pipe([(-0.130, 0, 0.108), (-0.120, 0, 0.215), (0, 0, 0.262), (0.120, 0, 0.215), (0.130, 0, 0.108)], 0.004, IRON, 0.09, 8, 6)
    turn([(0, -0.035), (0.007, -0.035), (0.010, 0), (0.007, 0.035), (0, 0.035)], OAK, (0, 0, 0.2405), (0, pi / 2, 0), 12, 60)
    turn([(0, 0.008), (0.070, 0.010), (0.100, 0.040), (0.112, 0.058), (0.06, 0.050), (0, 0.046)], STRAW, segs=22, angle=70)
    for i in range(60):
        a, q = rng.uniform(0, tau), rng.uniform(0.04, 0.115)
        b, l, z = rng.uniform(0, tau), rng.uniform(0.02, 0.04), 0.050 + 0.012 * (q / 0.115) + rng.uniform(0, 0.006)
        pipe([(q * cos(a) - l * cos(b), q * sin(a) - l * sin(b), z), (q * cos(a) + l * 0.6 * cos(b), q * sin(a) + l * 0.6 * sin(b), z + 0.006)], 0.0011, STRAW, 0, 3, 1)
    spots = [(0.072 * cos(tau * i / 8), 0.072 * sin(tau * i / 8), 0.074) for i in range(8)] + [(0.028 * cos(tau * i / 3 + 0.4), 0.028 * sin(tau * i / 3 + 0.4), 0.072) for i in range(3)]
    spots += [(0.045 * cos(tau * i / 4 + 0.3), 0.045 * sin(tau * i / 4 + 0.3), 0.105) for i in range(4)]
    for i, p in enumerate(spots):
        egg(p, ("MAT_RvIvory", FAT, "MAT_FnPolychrome", FAT)[i % 4], (radians(80), 0, rng.uniform(0, tau)), rng.uniform(0.95, 1.06))


def orange_crate():
    """Caixa plana de fruiter amb taronges, unes embolicades en paper de seda i una oberta."""
    rng = Random(12)
    w, d, h = 0.50, 0.32, 0.135
    for sx in (-1, 1):
        for sy in (-1, 1):
            with group((sx * (w / 2 - 0.016), sy * (d / 2 - 0.016), 0), (0, 0, 0)):
                board([(0, 0), (sx * -0.022, 0), (0, sy * -0.022)] if sx * sy > 0 else [(0, 0), (0, sy * -0.022), (sx * -0.022, 0)], 0.0, h + 0.035, PINE, "z")
    for k in range(2):
        for s in (-1, 1):
            box((w, 0.007, 0.052), (0, s * (d / 2 - 0.0085), 0.034 + 0.064 * k), "MAT_RvPlywood", 0.0015, (0, rng.uniform(-0.008, 0.008), 0), 1)
            box((0.009, d - 0.026, 0.056), (s * (w / 2 - 0.0085), 0, 0.034 + 0.064 * k), "MAT_RvPlywood", 0.0015, segs=1)
    for i in range(4):
        box((w - 0.03, 0.063, 0.006), (0, -0.111 + 0.074 * i, 0.007), "MAT_RvPlywood", 0.001, segs=1)
    # Etiqueta de paper al testar: sol i taronja pintats
    box((0.15, 0.0016, 0.044), (0, -d / 2 + 0.0043, 0.098), PAPER, 0.0)
    with group((-0.045, -d / 2 + 0.0035, 0.098), FRONT):
        cyl(0.016, 0.0014, (0, 0, 0.0003), "MAT_RvFruitOrange", segs=20)
        box((0.013, 0.006, 0.0008), (0.010, 0.015, 0.0012), GREEN, 0, (0, 0, 0.5))
    for i, l in enumerate((0.075, 0.055)):
        box((l, 0.0008, 0.007 - 0.003 * i), (0.022, -d / 2 + 0.0034, 0.104 - 0.013 * i), "MAT_RvPaintNavy", 0)
    # Taronges a portell, dues capes
    r, items = 0.0375, []
    for layer in range(2):
        nx, ny = (6, 4) if layer == 0 else (5, 3)
        for j in range(ny):
            for i in range(nx):
                x = (i - (nx - 1) / 2) * 0.0765 + rng.uniform(-0.002, 0.002)
                y = (j - (ny - 1) / 2) * 0.0735 + rng.uniform(-0.002, 0.002)
                items.append((x, y, 0.050 + 0.056 * layer, layer))
    for k, (x, y, z, layer) in enumerate(items):
        if layer == 0 and abs(x) < 0.12 and abs(y) < 0.05:
            continue
        if layer == 1 and k % 7 == 3:
            rings = []
            for q, zz in ((0.30, -1.0), (0.9, -0.55), (1.08, 0.0), (0.88, 0.55), (0.45, 0.92), (0.18, 1.12), (0.42, 1.42), (0.38, 1.44), (0.10, 1.12)):
                rings.append([(x + r * q * (1 + 0.10 * sin(6 * tau * j / 20 + zz)) * cos(tau * j / 20 + zz * 0.4), y + r * q * (1 + 0.10 * sin(6 * tau * j / 20 + zz)) * sin(tau * j / 20 + zz * 0.4), z + r * zz) for j in range(20)])
            o = loft(rings, "Paper", PAPER)
            L._shade(o, 30)
            add(o)
            continue
        with group((x, y, z), (rng.uniform(-0.6, 0.6), rng.uniform(-0.6, 0.6), rng.uniform(0, 6))):
            turn([(0, -r * 0.95), (r * 0.5, -r * 0.84), (r * 0.9, -r * 0.42), (r, 0.02 * r), (r * 0.88, r * 0.46), (r * 0.46, r * 0.87), (r * 0.12, r * 0.93), (0, r * 0.89)], "MAT_RvFruitOrange", segs=14, angle=80)
            cyl(0.0035, 0.004, (0, 0, r * 0.90), GREEN, segs=5)
    for x, y, a in ((0.075, 0.02, 0.4), (-0.12, -0.06, 2.0), (0.155, 0.08, 3.6)):
        for s in (0, 1.1):
            sheet(lambda u, v: (x + cos(a + s) * 0.055 * u + sin(a + s) * 0.016 * (v - 0.5) * 2 * sin(pi * min(1, u * 0.96 + 0.02)), y + sin(a + s) * 0.055 * u - cos(a + s) * 0.016 * (v - 0.5) * 2 * sin(pi * min(1, u * 0.96 + 0.02)),
                                0.1445 + 0.006 * sin(u * 3) + 0.006 * abs(v - 0.5)), 6, 2, 0.0012, GREEN)
    # Mitja taronja i pell a terra
    _half_citrus((0.32, -0.10, 0.0), 0.037)
    _half_citrus((0.315, -0.015, 0.0), 0.036, tilt=0.9)


def _half_citrus(loc, r, skin="MAT_RvFruitOrange", tilt=0.0, pulp="MAT_FnYellow"):
    with group((loc[0], loc[1], loc[2] + (r * 0.97 if not tilt else r)), (tilt, 0, 0.4)):
        prof = [(0, -r * 0.96), (r * 0.5, -r * 0.84), (r * 0.88, -r * 0.44), (r, -r * 0.02), (r * 0.995, 0.0), (0, 0.0)]
        turn(prof, skin, segs=22, angle=60)
        turn([(0, 0.0015), (r * 0.94, 0.0015), (r * 0.94, -0.002), (0, -0.002)], "MAT_RvIvory", segs=22)
        for i in range(9):
            a0, a1 = tau * i / 9 + 0.05, tau * (i + 1) / 9 - 0.05
            pts = [(r * 0.08 * cos((a0 + a1) / 2), r * 0.08 * sin((a0 + a1) / 2))] + [(r * 0.83 * cos(a0 + (a1 - a0) * k / 3), r * 0.83 * sin(a0 + (a1 - a0) * k / 3)) for k in range(4)]
            board(pts, 0.0, 0.0032, pulp if skin != "MAT_RvFruitOrange" else "MAT_RvPlasticOrange", "z")


def watermelon():
    """Síndria partida: mitja, un tall de lluna i el ganivet, sobre fusta."""
    slab(0.56, 0.32, 0.03, [(0, 0.004), (0.004, 0), (0.018, 0), (0.022, 0.004)], PINE, n=4)
    z0, R = 0.0223, 0.125
    skin, pale, flesh = "MAT_RvPaintForest", "MAT_RvLeafYoung", RED

    def stripes(a0, a1, n):
        for i in range(n):
            a = a0 + (a1 - a0) * (i + 0.5) / n
            sheet(lambda u, v: ((R + 0.0009) * sin(0.10 + 1.42 * v) * cos(a + (u - 0.5) * (0.20 + 0.08 * sin(v * 23 + i))), (R + 0.0009) * sin(0.10 + 1.42 * v) * sin(a + (u - 0.5) * (0.20 + 0.08 * sin(v * 23 + i))),
                                -(R + 0.0009) * cos(0.10 + 1.42 * v)), 3, 16, 0.0010, pale)
    # Mitja síndria mirant cap al davant i enlaire
    with group((-0.12, 0.03, z0 + R * 0.975), (radians(62), 0, radians(-12))):
        n = 12
        turn([(R * sin(pi / 2 * i / n), -R * cos(pi / 2 * i / n)) for i in range(n + 1)] + [(0, 0)], skin, segs=44, angle=60)
        stripes(0, tau, 12)
        turn([(0, 0.0012), (R - 0.0025, 0.0012), (R - 0.0025, -0.003), (0, -0.003)], FAT, segs=44)
        turn([(0, 0.0026), (R - 0.0125, 0.0026), (R - 0.0125, -0.001), (0, -0.001)], flesh, segs=40)
        for q, m in ((0.052, 9), (0.078, 14)):
            for i in range(m):
                a = tau * i / m + q * 9
                if (i * 7 + m) % 5 == 0:
                    continue
                with group((q * cos(a), q * sin(a), 0.0030), (0, 0, a)):
                    ball(0.0040, (0, 0, 0), DARK, (1.45, 0.9, 0.35), 8)
    # Tall en falca, ajagut sobre l'escorça

    def wedge(span, n):
        def poly(r0, r1):
            return [(r1 * sin(pi * k / 18), -r1 * cos(pi * k / 18)) for k in range(19)] + [(r0 * sin(pi * k / 18) + 0.001, -r0 * cos(pi * k / 18)) for k in range(18, -1, -1)]
        sector(poly(R - 0.004, R), -span / 2, span / 2, skin, n)
        sector(poly(R - 0.013, R - 0.0035), -span / 2 + 0.006, span / 2 - 0.006, FAT, n)
        sector([((R - 0.0125) * sin(pi * k / 18) + 0.0005, -(R - 0.0125) * cos(pi * k / 18)) for k in range(19)], -span / 2 + 0.003, span / 2 - 0.003, flesh, n)
        for s in (-1, 1):
            for i in range(7):
                b = pi * (i + 0.8) / 7.6
                q = 0.072 + 0.010 * (i % 2)
                a = s * (span / 2 - 0.002)
                with group((q * sin(b) * cos(a), q * sin(b) * sin(a), -q * cos(b)), (0, b - pi / 2, 0)):
                    ball(0.0040, (0, 0, 0), DARK, (1.45, 0.45, 0.9), 8)
    with group((0.135, -0.035, z0 + 0.010 + 0.004), (0, 0, radians(18))):
        with group((0, 0, 0), (0, 0, 0)):
            with group((0, 0, 0.112), (0, radians(90), 0)):
                wedge(radians(42), 8)
    with group((0.02, -0.125, z0 + 0.0004), (0, 0, 0.06)):
        knife(0.24, 0.036)


def _fish(l, mat="MAT_FnZinc", dark="MAT_RvLead", bend=0.0, seed=0):
    """Peix ajagut de costat (pla XY), cap a -X."""
    k = l / 0.30
    f = lambda t: bend * (t ** 2)
    secs = [(-0.150, 0, 0.012, 0.004, 0.004), (-0.138, 0, 0.013, 0.015, 0.010), (-0.105, 0, 0.015, 0.032, 0.015), (-0.055, 0, 0.0165, 0.042, 0.0175), (0.0, 0, 0.016, 0.040, 0.0165), (0.055, f(0.4), 0.013, 0.025, 0.012), (0.095, f(0.75), 0.011, 0.012, 0.0065), (0.108, f(0.9), 0.0105, 0.013, 0.004)]
    with group((0, 0, 0), (0, 0, 0), k):
        fine = body(secs, mat, 18, 4)
        # Llom fosc: mateix cos, estret i desplaçat cap al dors
        body([(x, y + ry * 0.52, z + 0.0008, ry * 0.50, rz * 0.90) for x, y, z, ry, rz in fine[2:-2:2]], dark, 12, 2)
        # Cua forcada i aletes amb gruix
        y = f(0.9)
        board([(0.100, y - 0.009), (0.100, y + 0.009), (0.150, y + 0.042), (0.158, y + 0.040), (0.134, y + 0.002), (0.156, y - 0.036), (0.148, y - 0.039)], 0.009, 0.0115, dark, "z")
        board([(-0.045, 0.036), (-0.035, 0.056), (0.0, 0.053), (0.030, 0.040), (0.045, 0.026)], 0.014, 0.0165, dark, "z")
        board([(0.005, -0.036), (0.012, -0.052), (0.030, -0.040), (0.045, -0.024)], 0.013, 0.0155, dark, "z")
        with group((-0.072, -0.006, 0.0305), (0.0, 0.10, -0.35)):
            board([(0, -0.004), (0.036, -0.011), (0.041, -0.002), (0.034, 0.007), (0, 0.005)], 0.0, 0.0016, dark, "z")
        # Ganya, ull i boca
        pipe([(-0.093, 0.028, 0.0205), (-0.083, 0.012, 0.0300), (-0.083, -0.010, 0.0305), (-0.094, -0.026, 0.0210)], 0.0012, dark, 0.02, 5, 4)
        turn([(0, 0), (0.0058, 0), (0.005, 0.0018), (0, 0.0024)], "MAT_RvIvory", (-0.118, 0.006, 0.0247), (0, -0.18, 0), 14)
        turn([(0, 0), (0.0032, 0), (0.0026, 0.0014), (0, 0.0018)], DARK, (-0.1182, 0.006, 0.0268), (0, -0.18, 0), 12)
        pipe([(-0.151, -0.002, 0.014), (-0.138, -0.007, 0.0195)], 0.0010, DARK, 0, 5, 1)


def fish_plate():
    """Peix sencer en plata ovalada amb llimona i julivert."""
    rings = []
    for q, z in ((0.70, 0), (0.74, 0.003), (0.98, 0.019), (1.0, 0.022), (0.975, 0.023), (0.74, 0.0085), (0.68, 0.0065), (0.02, 0.006)):
        rings.append([(0.205 * (q if q > 0.6 else q) * cos(tau * i / 44), (0.130 * q) * sin(tau * i / 44), z) for i in range(44)])
    o = loft(rings, "Plata", PORC)
    L._shade(o, 60)
    add(o)
    # Anell seccio a seccio: fet per capes, les tapes del loft cobririen el fons de la plata
    rings = [[(0.205 * q * cos(tau * i / 44), 0.130 * q * sin(tau * i / 44), z) for q, z in ((0.92, 0.0165), (0.955, 0.0200), (0.955, 0.0180), (0.92, 0.0150))] for i in range(45)]
    add(loft(rings, "Filet", "MAT_RvTileBlue"))
    with group((0.0, 0.004, 0.0095), (0, 0, 0.05)):
        _fish(0.295, bend=0.012)
    for i in range(3):
        with group((-0.03 + 0.040 * i, -0.064 + 0.004 * i, 0.014 + 0.003 * i), (0.30, 0.10, i)):
            turn([(0, 0), (0.023, 0), (0.024, 0.002), (0.023, 0.004), (0, 0.004)], "MAT_FnLemon", segs=22)
            for k in range(8):
                a = tau * k / 8
                board([(0.002 * cos(a), 0.002 * sin(a)), (0.019 * cos(a - 0.30), 0.019 * sin(a - 0.30)), (0.019 * cos(a + 0.30), 0.019 * sin(a + 0.30))], -0.0008, 0.0050, "MAT_FnYellow", "z")
    rng = Random(3)
    for x, y in ((0.125, -0.035), (-0.10, 0.065), (0.10, 0.065)):
        for i in range(9):
            a, l = rng.uniform(0, tau), rng.uniform(0.012, 0.026)
            q = (x + l * cos(a), y + l * sin(a), 0.017 + rng.uniform(0.003, 0.010))
            pipe([(x, y, 0.014), q], 0.0009, GREEN, 0, 4, 1)
            for k in range(3):
                b = a + (k - 1) * 0.9
                box((0.009, 0.0055, 0.0012), (q[0] + 0.004 * cos(b), q[1] + 0.004 * sin(b), q[2] + 0.0006 * k), GREEN, 0, (0.2, 0.2, b))


def _open_sack(r, h, fill, mound=0.05):
    """Sac de jute obert, amb la boca arremangada i plecs."""
    n = 40
    rings = []

    def at(j, f, t, k=0.0):
        a = tau * j / n
        fold = 0.030 * sin(7 * a + 2.0 * t) + 0.020 * sin(11 * a + 1 + 3 * t)
        sag = 0.030 * sin(3 * a + 5 * t)
        q = r * f * (1 + fold * (0.4 + t) + sag)
        return (q * cos(a), 0.88 * q * sin(a), max(0.0, h * t + k * 0.012 * sin(5 * a + 1)))
    for f, t, k in ((0.62, 0.0, 0), (0.93, 0.03, 0), (1.05, 0.16, 0), (1.06, 0.38, 0), (1.00, 0.62, 0), (0.93, 0.80, 0), (0.95, 0.815, 1), (1.05, 0.80, 1), (1.10, 0.84, 1), (1.09, 0.93, 1), (1.03, 0.99, 1), (0.95, 1.0, 1), (0.88, 0.95, 1), (0.86, 0.86, 0)):
        rings.append([at(j, f, t, k) for j in range(n)])
    o = loft(rings, "Sac", "MAT_RvBurlap")
    L._shade(o, 65)
    add(o)
    turn([(0, h * 0.90 + mound), (r * 0.18, h * 0.90 + mound * 0.93), (r * 0.5, h * 0.90 + mound * 0.55), (r * 0.80, h * 0.90 + mound * 0.12), (r * 0.93, h * 0.90 - 0.012), (0, h * 0.86)], fill, segs=30, angle=70)
    # Costura i orelles dels cantons
    for s in (-1, 1):
        worm([(s * r * 0.80, 0.0, 0.02, 0.020), (s * r * 1.02, 0.01, 0.018, 0.022), (s * r * 1.16, 0.02, 0.028, 0.010)], "MAT_RvBurlap", 9, 3, floor=0.0)


def flour_sack():
    """Sac de farina obert amb paleta de zinc i una mica vessada."""
    _open_sack(0.20, 0.46, "MAT_FnSalt", 0.055)
    with group((0.0, -0.03, 0.492), (0.10, 0.30, 0.7)):
        sheet(lambda u, v: (-0.02 + 0.13 * u, 0.045 * cos(pi * v) * (1 - 0.15 * u), 0.012 - 0.032 * sin(pi * v)), 6, 12, 0.0018, ZINC)
        board([(0.045 * cos(pi * i / 12), 0.012 - 0.032 * sin(pi * i / 12)) for i in range(13)], -0.021, -0.0185, ZINC, "x")
        turn([(0, 0), (0.009, 0), (0.010, 0.010), (0.013, 0.05), (0.011, 0.085), (0, 0.09)], OAK, (-0.020, 0, 0.0), (0, -pi / 2, 0), 14, 60)
    n = 30
    spill = [[(0.13 + q * (1 + 0.22 * sin(3 * tau * j / n) + 0.10 * sin(7 * tau * j / n + 1)) * cos(tau * j / n), -0.21 + 0.7 * q * (1 + 0.22 * sin(3 * tau * j / n) + 0.10 * sin(7 * tau * j / n + 1)) * sin(tau * j / n), z) for j in range(n)]
             for q, z in ((0.085, 0.0), (0.080, 0.0025), (0.050, 0.007), (0.018, 0.015), (0.001, 0.0165))]
    o = loft(spill, "Farina", "MAT_FnSalt")
    L._shade(o, 70)
    add(o)
    # Marca estergida al davant
    for i, l in enumerate((0.13, 0.09)):
        pts = []
        for k in range(9):
            a = -pi / 2 + (k / 8 - 0.5) * l / 0.20
            t = 0.42 - 0.10 * i
            q = 0.20 * 1.062 * (1 + (0.4 + t) * (0.030 * sin(7 * a + 2 * t) + 0.020 * sin(11 * a + 1 + 3 * t)) + 0.030 * sin(3 * a + 5 * t))
            pts.append((q * cos(a), 0.88 * q * sin(a), 0.46 * t))
        pipe(pts, 0.008 - 0.003 * i, "MAT_RvPaintNavy", 0.004, 6, 1)


def chickpea_sack():
    """Sac de cigrons amb mesura de fusta clavada."""
    rng = Random(1)
    _open_sack(0.18, 0.36, "MAT_RvFat", 0.045)
    for i in range(150):
        a, q = i * 2.39996, 0.150 * ((i + 0.5) / 150) ** 0.5
        z = 0.36 * 0.90 + 0.045 * max(0.0, 1 - (q / 0.150) ** 1.5) + 0.0015
        with group((q * cos(a), 0.90 * q * sin(a), z), (rng.uniform(0, 3), rng.uniform(0, 3), 0)):
            ball(0.0078, (0, 0, 0), "MAT_RvFat" if i % 4 else "MAT_FnPolychrome", (1.12, 1, 0.92), 6)
    with group((0.055, 0.02, 0.365), (0.35, -0.55, 0.3)):
        vessel([(0.040, 0), (0.045, 0.004), (0.048, 0.085)], 0.006, OAK, segs=24)
        for z in (0.018, 0.068):
            band([(0.0440, z - 0.005), (0.0492, z - 0.005), (0.0496, z + 0.005), (0.0440, z + 0.005)], IRON, segs=24)
    for i in range(9):
        a = i * 1.7
        ball(0.0078, (0.10 + 0.10 * cos(a) + 0.03, -0.20 + 0.035 * sin(a * 2.3), 0.0074), "MAT_RvFat", (1.12, 1, 0.92), 6)


def milk_churn():
    """Lletera d'alumini amb tapa encadenada, cèrcols i abonyecs."""
    m = "MAT_RvAluminium"
    prof = [(0, 0.012), (0.150, 0.012), (0.150, 0.0), (0.158, 0.0), (0.161, 0.010), (0.161, 0.030), (0.156, 0.036), (0.156, 0.120), (0.159, 0.126), (0.159, 0.138), (0.156, 0.144), (0.156, 0.350), (0.159, 0.356), (0.159, 0.368), (0.155, 0.374),
            (0.146, 0.415), (0.118, 0.470), (0.097, 0.495), (0.092, 0.520), (0.092, 0.565), (0.102, 0.585), (0.110, 0.590), (0.110, 0.598), (0, 0.598)]
    o = turn(prof, m, segs=44, angle=35)
    # Abonyec suau en un costat
    for v in o.data.vertices:
        q = ((v.co.x - 0.10) ** 2 + (v.co.y + 0.13) ** 2 + (v.co.z - 0.24) ** 2) ** 0.5
        if q < 0.09:
            k = 1 - 0.09 * (1 - q / 0.09)
            v.co.x *= k
            v.co.y *= k
    turn([(0, 0.597), (0.090, 0.597), (0.112, 0.602), (0.116, 0.608), (0.114, 0.620), (0.095, 0.632), (0.080, 0.655), (0.030, 0.664), (0, 0.665)], m, segs=40, angle=40)
    pipe([(-0.045, 0, 0.660), (-0.040, 0, 0.700), (0.040, 0, 0.700), (0.045, 0, 0.660)], 0.007, m, 0.02, 10, 4)
    for s in (-1, 1):
        pipe([(s * 0.150, 0, 0.395), (s * 0.196, 0, 0.440), (s * 0.186, 0, 0.545), (s * 0.090, 0, 0.545)], 0.009, m, 0.035, 10, 4)
    # Cadeneta de la tapa a la nansa
    for i in range(8):
        t = i / 7
        with group((0.105 + 0.078 * t, -0.030 * sin(pi * t) - 0.010, 0.622 - 0.105 * t - 0.03 * sin(pi * t)), (pi / 2 * (i % 2), 0.9, 0)):
            ring(0.0072, 0.0015, (0, 0, 0), STEEL, a=10, b=4)
    # Placa de llautó del productor
    pts = [-pi / 2 - 0.26 + 0.52 * k / 6 for k in range(7)]
    add(loft([[(0.1565 * q * cos(t), 0.1565 * q * sin(t), z) for t, q in [(t, 1.012) for t in pts] + [(t, 0.99) for t in reversed(pts)]] for z in (0.255, 0.300)], "Placa", BRASS))
    for k in range(5):
        t = -pi / 2 - 0.16 + 0.08 * k
        box((0.001, 0.0075, 0.010), (0.1586 * cos(t), 0.1586 * sin(t), 0.279), DARK, 0, (0, 0, t))


def stew_pot():
    """Olla d'estofat mig plena, amb cullerot i estovalles a sota."""
    turn([(0, 0), (0.125, 0), (0.128, 0.004), (0.125, 0.012), (0, 0.012)], "MAT_FnCork", segs=30)
    m = "MAT_FnPaintRed"
    with group((0, 0, 0.0122)):
        vessel([(0.105, 0), (0.122, 0.008), (0.130, 0.030), (0.130, 0.130), (0.135, 0.134), (0.135, 0.138)], 0.006, m, segs=40)
        vessel([(0.1185, 0.012), (0.1238, 0.020), (0.1238, 0.1365)], 0.0015, "MAT_RvIvory", segs=40)
        for s in (-1, 1):
            pipe([(s * 0.128, -0.042, 0.108), (s * 0.170, -0.034, 0.112), (s * 0.170, 0.034, 0.112), (s * 0.128, 0.042, 0.108)], 0.0085, m, 0.022, 10, 4)
        turn([(0, 0.098), (0.05, 0.099), (0.1225, 0.097), (0.1225, 0.090), (0, 0.090)], "MAT_FnRust", segs=32, angle=70)
        rng = Random(4)
        for i in range(22):
            a, q = i * 2.4 + 0.4, 0.022 * i ** 0.52
            kind = i % 4
            with group((q * cos(a), q * sin(a), 0.098), (rng.uniform(-0.4, 0.4), rng.uniform(-0.4, 0.4), rng.uniform(0, 3))):
                if kind == 0:
                    cushion((0.036, 0.030, 0.024), (0, 0, 0), MEAT, 0.2, r=0.009, wrinkle=0.005, n=5, seed=i)
                elif kind == 1:
                    cushion((0.032, 0.028, 0.024), (0, 0, 0.001), CHEESE, 0.2, r=0.007, wrinkle=0.002, n=5, seed=i)
                elif kind == 2:
                    turn([(0, -0.004), (0.012, -0.004), (0.012, 0.005), (0, 0.006)], "MAT_RvFruitOrange", segs=12)
                else:
                    for k in range(3):
                        ball(0.0055, (0.010 * cos(k * 2.1), 0.010 * sin(k * 2.1), 0.001), "MAT_RvLeafYoung", segs=6)
        # Cullerot recolzat a la vora
        with group((0.035, 0.030, 0.092), (0, 0, 0.7)):
            vessel([(0.012, -0.014), (0.030, -0.006), (0.036, 0.010)], 0.002, STEEL, segs=20, smooth=2)
            pipe([(0.034, 0, 0.006), (0.088, 0, 0.050), (0.215, 0, 0.165), (0.235, 0, 0.168), (0.238, 0, 0.150)], 0.0042, STEEL, 0.02, 8, 3)
    # Tapa recolzada al costat
    with group((-0.285, -0.02, 0.0)):
        turn([(0, 0.022), (0.05, 0.020), (0.110, 0.008), (0.128, 0.0), (0.133, 0.0), (0.133, 0.006), (0.112, 0.015), (0.05, 0.028), (0, 0.030)], m, segs=36, angle=60)
        turn([(0, 0.029), (0.010, 0.029), (0.009, 0.040), (0.018, 0.048), (0.016, 0.058), (0, 0.061)], BRASS, segs=18)


def rations():
    """Ració militar desplegada: capsa, llaunes, galetes, xocolata i fogonet."""
    olive, kraft = "MAT_RvPaintOlive", "MAT_FnCard"
    # Capsa oberta amb solapes
    t = 0.0025
    with group((-0.10, 0.07, 0), (0, 0, 0.12)):
        sx, sy, sz = 0.20, 0.11, 0.075
        for s in (-1, 1):
            box((t, sy, sz), (s * (sx - t) / 2, 0, sz / 2 + 0.0015), kraft, 0.0006)
            box((sx - 2 * t, t, sz), (0, s * (sy - t) / 2, sz / 2 + 0.0015), kraft, 0.0006)
            with group((0, s * (sy / 2 - t / 2), sz + 0.0015), (s * -1.9 if s > 0 else 2.2, 0, 0)):
                box((sx * 0.98, t * 0.8, 0.052), (0, 0, 0.026), kraft, 0.0006)
        box((sx - 2 * t, sy - 2 * t, t), (0, 0, t / 2 + 0.0015), kraft, 0)
        box((0.11, 0.0012, 0.034), (0, -sy / 2 - 0.0004, 0.045), PAPER, 0)
        for i, l in enumerate((0.085, 0.060, 0.072)):
            box((l, 0.0008, 0.0042), (-0.004 * i, -sy / 2 - 0.0012, 0.054 - 0.009 * i), "MAT_FnInk", 0)
        for i in range(3):
            cushion((0.055, 0.085, 0.020), (-0.06 + 0.058 * i, 0, 0.055 + 0.004 * (i % 2)), "MAT_FnFolder" if i != 1 else olive, 0.3, (0.15, 0, 0.05 * i), 0.006, 0.002, 7, seed=i)
        box((0.17, 0.09, 0.03), (0, 0, 0.022), kraft, 0.002)
    # Llauna oberta amb clau i estofat, i una de tancada
    turn([(0, 0), (0.040, 0), (0.042, 0.002), (0.041, 0.006), (0.041, 0.046), (0.042, 0.050), (0.040, 0.051), (0.0385, 0.046), (0.0385, 0.035), (0, 0.035)], olive, (0.075, -0.035, 0), segs=26)
    turn([(0, 0.0385), (0.02, 0.0395), (0.0385, 0.037), (0.0385, 0.033), (0, 0.033)], "MAT_FnRust", (0.075, -0.035, 0), segs=20, angle=70)
    for i in range(5):
        cushion((0.018, 0.014, 0.010), (0.075 + 0.020 * cos(i * 1.4), -0.035 + 0.020 * sin(i * 1.4), 0.040), MEAT if i % 2 else CHEESE, 0.2, (0, 0, i), 0.004, 0.002, 4)
    with group((0.075, 0.006, 0.052), (radians(62), 0, 0)):
        turn([(0, 0), (0.0385, 0), (0.0395, 0.001), (0.028, 0.0012), (0.026, 0.003), (0, 0.003)], olive, (0, 0.038, 0), segs=24)
    turn([(0, 0), (0.040, 0), (0.042, 0.002), (0.042, 0.005), (0.0405, 0.007), (0.0405, 0.027), (0.042, 0.029), (0.042, 0.033), (0.039, 0.034), (0.037, 0.031), (0.024, 0.031), (0.022, 0.0325), (0, 0.0325)], olive, (0.150, 0.075, 0), segs=26, angle=35)
    # Galetes dures amb forats, unes fora del paper
    for i, (x, y, z, a) in enumerate(((-0.055, -0.060, 0, 0.1), (-0.052, -0.058, 0.0072, -0.15), (-0.005, -0.095, 0, 0.6))):
        with group((x, y, z), (0, 0, a)):
            slab(0.052, 0.052, 0.005, [(0, 0.001), (0.0015, 0), (0.0055, 0), (0.0068, 0.0012)], FAT, n=2)
            if i:
                for k in range(9):
                    cyl(0.0013, 0.0006, (-0.015 + 0.015 * (k % 3), -0.015 + 0.015 * (k // 3), 0.0069), DARK, segs=5)
    # Rajola de xocolata mig desembolicada
    with group((-0.150, -0.070, 0.0), (0, 0, -0.35)):
        for i in range(2):
            for j in range(3):
                slab(0.0165, 0.0225, 0.002, [(0.005, 0), (0.009, 0.0015), (0.0095, 0.003)], "MAT_FnStain", (-0.045 + 0.017 * i, -0.0235 + 0.0235 * j, 0), n=2)
        slab(0.036, 0.072, 0.002, [(0.001, 0), (0.0062, 0)], "MAT_FnStain", (-0.036, 0, 0), n=2)
        slab(0.075, 0.074, 0.003, [(0, 0), (0.0105, 0), (0.011, 0.001)], PAPER, (0.018, 0, 0), n=2)
        box((0.030, 0.0772, 0.0110), (0.030, 0, 0.0070), "MAT_FnRed", 0.001)
        sheet(lambda u, v: (-0.019 - 0.016 * u, -0.040 + 0.080 * v, 0.0008 + 0.012 * u + 0.004 * sin(v * 19) * u), 4, 14, 0.0006, "MAT_RvAluminium")
    # Fogonet plegable amb pastilla i cullera
    with group((0.175, -0.045, 0), (0, 0, 0.4)):
        box((0.085, 0.060, 0.0016), (0, 0, 0.0145), ZINC, 0.0004)
        for s in (-1, 1):
            with group((s * 0.0425, 0, 0.0150), (0, s * 0.10, 0)):
                board([(-0.030, -0.014), (0.030, -0.014), (0.030, 0.024), (0.018, 0.034), (0.010, 0.026), (-0.010, 0.026), (-0.018, 0.034), (-0.030, 0.024)], -0.0007, 0.0007, ZINC, "x")
        slab(0.030, 0.020, 0.002, [(0.0150, 0), (0.0235, 0), (0.0245, 0.001)], "MAT_RvWax", n=2)
    with group((0.060, -0.140, 0.0), (0, 0, 0.08)):
        spoon(0.17)


def _tomato_slice(x, y, z, r=0.026, tilt=(0.15, 0.1, 0)):
    with group((x, y, z), tilt):
        turn([(0, 0), (r * 0.96, 0), (r, 0.002), (r * 0.96, 0.0045), (0, 0.0045)], RED, segs=20)
        for i in range(5):
            a = tau * i / 5
            with group((r * 0.52 * cos(a), r * 0.52 * sin(a), 0.0046), (0, 0, a)):
                turn([(0, -0.001), (r * 0.22, -0.001), (r * 0.2, 0.0006), (0, 0.0008)], CHEESE, segs=9)


def _lettuce(x, y, z, a, l=0.07, w=0.05, mat=YOUNG):
    sheet(lambda u, v: (x + cos(a) * l * v - sin(a) * w * (u - 0.5) * (0.35 + 1.1 * v) * (1.25 - 0.45 * v), y + sin(a) * l * v + cos(a) * w * (u - 0.5) * (0.35 + 1.1 * v) * (1.25 - 0.45 * v),
                        z + 0.022 * sin(v * 2.1) + 0.028 * (u - 0.5) ** 2 * 2 + 0.006 * sin(u * 17 + a * 3) * v + 0.004 * sin(v * 15) * abs(u - 0.5) * 2), 10, 7, 0.0010, mat, 80)


def _fried_egg(x, y, z, s=1.0, seed=0):
    n = 28
    rings = []
    for q, zz in ((1.0, 0.0), (1.02, 0.0012), (0.97, 0.003), (0.75, 0.0042), (0.35, 0.0052), (0.02, 0.0054)):
        rings.append([(x + s * 0.042 * q * (1 + (0.10 * sin(3 * tau * i / n + seed) + 0.06 * sin(7 * tau * i / n)) * q) * cos(tau * i / n), y + s * 0.040 * q * (1 + (0.10 * sin(3 * tau * i / n + seed) + 0.06 * sin(7 * tau * i / n)) * q) * sin(tau * i / n), z + zz) for i in range(n)])
    o = loft(rings, "Clara", "MAT_RvFlowerWhite")
    L._shade(o, 80)
    add(o)
    turn([(0, 0.003), (0.0165, 0.003), (0.0168, 0.007), (0.013, 0.0125), (0.007, 0.0150), (0, 0.0156)], "MAT_RvPlasticYellow", (x + 0.003, y - 0.002, z), segs=20, angle=80)


def combo_plate():
    """Plat combinat de bar: ous ferrats, patates, llonganissa, llom i amanida."""
    rng = Random(6)
    with group((0, 0, 0), (0, 0, 0), 1.18):
        plate(0, 0, 0, 0.130, rim="MAT_FnEnamelGreen")
    z = 0.0070
    _fried_egg(-0.038, -0.048, z, 0.95, 1)
    _fried_egg(0.034, -0.060, z + 0.0012, 0.95, 4)
    for i in range(34):
        x, y = -0.070 + rng.uniform(-0.036, 0.036), 0.034 + rng.uniform(-0.030, 0.034)
        l = rng.uniform(0.045, 0.065)
        box((l, 0.0088, 0.0088), (x, y, z + 0.007 + 0.030 * (1 - i / 34) * max(0, 1 - ((x + 0.07) ** 2 + (y - 0.034) ** 2) / 0.0022) + 0.002), CHEESE, 0.0015, (0, rng.uniform(-0.25, 0.25), rng.uniform(0, pi)), 1)
    for i in range(2):
        worm([(0.002 + 0.026 * i, 0.004, z + 0.012, 0.004), (0.006 + 0.026 * i, 0.012, z + 0.013, 0.0125), (0.018 + 0.026 * i, 0.050, z + 0.0135, 0.0135), (0.010 + 0.026 * i, 0.088, z + 0.0145, 0.0125), (0.004 + 0.026 * i, 0.096, z + 0.015, 0.004)], MEAT, 12, 3, wob=0.002, seed=i)
        for k in range(3):
            pipe([(0.004 + 0.026 * i, 0.030 + 0.022 * k, z + 0.0245), (0.026 + 0.026 * i, 0.036 + 0.022 * k, z + 0.0245)], 0.0014, DARK, 0, 4, 1)
    for a in (0.2, 1.1, -0.6):
        _lettuce(0.070, 0.018, z + 0.002, a, 0.052, 0.045)
    for i in range(3):
        _tomato_slice(0.092, -0.014 + 0.024 * i, z + 0.020 + 0.003 * i, 0.023, (0.25, 0.2, i))
    with group((-0.205, 0, 0.0), (0, 0, pi / 2)):
        fork()
    with group((0.195, -0.03, 0.0), (0, 0, pi / 2)):
        knife(0.11, 0.018, BAK, STEEL)
    worm([(0.215, 0.085, 0.016, 0.008), (0.225, 0.10, 0.020, 0.020), (0.245, 0.125, 0.022, 0.024), (0.262, 0.15, 0.020, 0.018), (0.270, 0.162, 0.016, 0.006)], BREAD, 12, 3, 0.85, floor=0.0)


def salad_bowl():
    """Amanida murciana en bol de fusta amb setrilleres."""
    vessel([(0.055, 0), (0.060, 0.006), (0.105, 0.035), (0.135, 0.080), (0.138, 0.085)], 0.007, "MAT_FnTeak", segs=40, smooth=2)
    turn([(0, 0.052), (0.06, 0.050), (0.100, 0.046), (0.100, 0.036), (0, 0.036)], GREEN, segs=22, angle=70)
    for i in range(13):
        a = i * 2.4
        q = 0.020 + 0.0055 * i
        _lettuce(q * cos(a), q * sin(a), 0.054 + 0.012 * (1 - i / 13), a + 0.3, 0.062, 0.058, YOUNG if i % 3 else GREEN)
    for i in range(6):
        a = i * 1.05 + 0.4
        _tomato_slice(0.060 * cos(a), 0.060 * sin(a), 0.084 + 0.002 * (i % 2), 0.025, (0.35 * sin(a), -0.35 * cos(a), a))
    for i in range(3):
        a = i * 2.1 + 1.2
        with group((0.026 * cos(a), 0.026 * sin(a), 0.099), (0.25 * sin(a), -0.2, a)):
            for r in (0.022, 0.016, 0.010):
                ring(r, 0.0018, (0, 0, 0.001 * r / 0.01), "MAT_RvFlowerWhite", a=18, b=5)
    for i in range(9):
        a = i * 2.4 + 0.2
        q = 0.018 + 0.009 * i
        with group((q * cos(a), q * sin(a), 0.104 - 0.16 * q), (0.4, 0.3, a)):
            ball(0.0082, (0, 0, 0), "MAT_FnAubergine" if i % 3 else "MAT_RvLeafOlive", (1.3, 1, 1), 9)
    for i in range(4):
        a = i * 1.57 + 0.9
        with group((0.080 * cos(a), 0.080 * sin(a), 0.090), (0, 0, a + pi)):
            with group((0, 0, 0), (0, -0.4, 0)):
                sector([(0.0205 * sin(pi * k / 10) + 0.0004, -0.026 * cos(pi * k / 10)) for k in range(11)], -0.75, 0.75, "MAT_RvFlowerWhite", 6, rot=(pi / 2, 0, 0))
                ball(0.0095, (0.008, 0, 0), "MAT_RvPlasticYellow", segs=9)
    # Setrilleres amb oli i vinagre
    for x, m in ((0.185, "MAT_FnGlassAmber"), (0.235, "MAT_RvWine")):
        turn([(0, 0.001), (0.0247, 0.001), (0.0282, 0.006), (0.0267, 0.040), (0.0237, 0.055), (0, 0.055)], m, (x, 0.03, 0), segs=20, angle=60)
        turn([(0, 0), (0.024, 0), (0.0275, 0.006), (0.026, 0.040), (0.018, 0.080), (0.010, 0.105), (0.0095, 0.120), (0.013, 0.126), (0.011, 0.127), (0.008, 0.120)], "MAT_FnGlassClear", (x, 0.03, 0), segs=20, angle=60)
        turn([(0, 0.112), (0.0078, 0.112), (0.0088, 0.128), (0.006, 0.134), (0.0105, 0.146), (0.007, 0.155), (0, 0.157)], "MAT_FnCork", (x, 0.03, 0), segs=14)
        worm([(x, 0.008, 0.050, 0.006), (x, -0.008, 0.078, 0.0035), (x, -0.018, 0.112, 0.0025), (x, -0.024, 0.120, 0.0022)], "MAT_FnGlassClear", 8, 3)


def jug_soup():
    """Escudella de cigrons: bol, cullera i llesca de pa."""
    vessel([(0.045, 0), (0.048, 0.008), (0.040, 0.012), (0.082, 0.040), (0.095, 0.068), (0.097, 0.071)], 0.005, "MAT_FnTerracotta", segs=36, smooth=2)
    turn([(0, 0.0545), (0.05, 0.054), (0.083, 0.053), (0.083, 0.046), (0, 0.046)], "MAT_FnMustard", segs=30, angle=70)
    rng = Random(2)
    for i in range(16):
        a, q = i * 2.4, 0.018 * i ** 0.5
        if i % 3:
            ball(0.0078, (q * cos(a), q * sin(a), 0.055), "MAT_RvFat", (1.1, 1, 0.9), 7)
        else:
            cushion((0.024, 0.018, 0.012), (q * cos(a), q * sin(a), 0.056), GREEN if i % 2 else "MAT_RvFruitOrange", 0.2, (0.2, 0.1, i), 0.004, 0.003, 5, seed=i)
    with group((0.150, -0.01, 0.0), (0, 0, pi / 2)):
        spoon(0.19)
    with group((-0.165, 0.0, 0.0085), (0, 0, 0.5)):
        with group((-0.05, 0, 0), (0, pi / 2, 0)):
            _slice(0.12, 0.085, 0.014)


ASSETS = {
    "RV_HamStand": (ham_stand, "Pernil encetat al suport, amb ganivet i plat de talls", "sobretaula", ["cuina", "bar", "mercat", "mansió"]),
    "RV_ChorizoString": (chorizo_string, "Ristra de xoriços penjada d'un ganxo (z = 0 al ganxo)", "paret", ["cuina", "carnisseria", "mercat", "rebost"]),
    "RV_GarlicBraid": (garlic_braid, "Ristra d'alls trenada (z = 0 al ganxo)", "paret", ["cuina", "mercat", "rebost", "poble"]),
    "RV_PepperString": (pepper_string, "Enfilall de nyores i bitxos secs (z = 0 al ganxo)", "paret", ["cuina", "mercat", "rebost", "poble"]),
    "RV_CheeseCut": (cheese_cut, "Formatge curat amb una falca tallada i ganivet", "sobretaula", ["cuina", "bar", "mercat"]),
    "RV_BreadLoafCut": (bread_loaf, "Pa de pagès encetat amb llesques i ganivet", "sobretaula", ["cuina", "forn", "bar"]),
    "RV_BreadBasket": (bread_basket, "Cistell de pa amb drap, barres i panets", "sobretaula", ["cuina", "forn", "mercat", "menjador"]),
    "RV_PastryTray": (pastry_tray, "Safata de pastissos, croissants i banyes de crema", "sobretaula", ["forn", "bar", "cuina", "mansió"]),
    "RV_EggBasket": (egg_basket, "Cistell de filferro amb ous sobre palla", "sobretaula", ["cuina", "mercat", "ranxo"]),
    "RV_OrangeCrate": (orange_crate, "Caixa de taronges, algunes en paper de seda", "terra", ["mercat", "cuina", "camp", "botiga"]),
    "RV_WatermelonCut": (watermelon, "Síndria partida amb un tall i ganivet", "sobretaula", ["cuina", "mercat", "platja", "camp"]),
    "RV_FishPlate": (fish_plate, "Peix sencer en plata ovalada amb llimona", "sobretaula", ["cuina", "bar", "platja", "menjador"]),
    "RV_FlourSack": (flour_sack, "Sac de farina obert amb paleta", "terra", ["rebost", "forn", "mercat", "fàbrica"]),
    "RV_ChickpeaSack": (chickpea_sack, "Sac de cigrons obert amb mesura de fusta", "terra", ["rebost", "mercat", "botiga"]),
    "RV_MilkChurn": (milk_churn, "Lletera d'alumini amb tapa encadenada", "terra", ["ranxo", "rebost", "mercat", "camp"]),
    "RV_StewPot": (stew_pot, "Olla d'estofat amb cullerot i la tapa al costat", "sobretaula", ["cuina", "campament", "bar"]),
    "RV_RationKit": (rations, "Ració militar desplegada amb fogonet", "sobretaula", ["búnker", "campament", "militar"]),
    "RV_ComboPlate": (combo_plate, "Plat combinat amb ous, patates i llonganissa", "sobretaula", ["bar", "motel", "cuina"]),
    "RV_SaladBowl": (salad_bowl, "Amanida en bol de fusta amb setrilleres", "sobretaula", ["cuina", "bar", "menjador"]),
    "RV_SoupBowl": (jug_soup, "Escudella de cigrons amb cullera i llesca de pa", "sobretaula", ["cuina", "bar", "campament", "església"]),
}
