"""Desballestament: motor, pneumàtics, portes, seients, bateria, llandes, gat, escapament i radiador."""
import random
from math import acos, atan2, cos, hypot, pi, sin, tau

from mathutils import Matrix, Vector, noise

import mansion_builder_lib as L
from furn_lib import P, add, ball, bar, box, cushion, cyl, group, pipe, ring, sheet, turn
from pilot_car import loft, new_object
from res_rodes_lib import (ALU, BLACK, CHROME, IRON, RUBBER, RUST, STEEL, about, blocks, hoop, hull, lighten, oval, plate, rods, seat_down, smooth,
                           spring, stack_hull, tread)

FAMILY = "vehicles_lleugers"
CAST, ZINC, SOOT = "MAT_RvCastIron", "MAT_FnZinc", "MAT_FnSootSteel"


def pneu(loc=(0, 0, 0), rot=(0, 0, 0), R=0.31, w=0.17, segs=34, squash=0.0, seed=0, blocks_=True):
    """Pneumàtic de cotxe: talons, flanc amb cordó i banda de rodament amb tacs."""
    h = w * 0.68
    half = [(R - h, w * 0.32), (R - h * 0.94, w * 0.40), (R - h * 0.70, w * 0.485), (R - h * 0.52, w * 0.505), (R - h * 0.48, w * 0.518), (R - h * 0.44, w * 0.505), (R - h * 0.18, w * 0.455), (R - h * 0.05, w * 0.39),
            (R - 0.004, w * 0.24), (R - 0.012, w * 0.225), (R - 0.012, w * 0.175), (R - 0.001, w * 0.160), (R, w * 0.035), (R - 0.011, w * 0.025)]
    prof = half + [(r, -z) for r, z in reversed(half)] + [(R - h * 0.86, -w * 0.29), (R - h * 0.35, -w * 0.43), (R - h * 0.12, -w * 0.25), (R - h * 0.12, w * 0.25), (R - h * 0.35, w * 0.43), (R - h * 0.86, w * 0.29)]
    with group(loc, rot):
        o = hoop(prof, RUBBER, segs, 40)
        if blocks_:
            it = []
            for i in range(segs):
                a = tau * (i + 0.5) / segs
                e, t = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
                for s in (-1, 1):
                    up = (e + Vector((0, 0, s * 0.42))).normalized()
                    it.append((e * (R - h * 0.055) + Vector((0, 0, s * w * 0.355)), up * 0.006, t * 0.017, up.cross(t) * w * 0.085))
            b = blocks(it, RUBBER)
        if squash:
            for q in (o, b) if blocks_ else (o,):
                for v in q.data.vertices:
                    k = 1 + 0.6 * squash * noise.noise(Vector((v.co.x * 3, v.co.y * 3, seed * 2.3)))
                    v.co.z *= k
                    v.co.x *= 1 + squash * 0.18
                    v.co.y *= 1 - squash * 0.18


def rim_pressed(loc=(0, 0, 0), rot=(0, 0, 0), R=0.19, w=0.14, mat="MAT_CarSteel", holes=8, cap=None):
    """Llanda de xapa amb finestres, forats dels espàrrecs i el nas del botó."""
    with group(loc, rot):
        hoop([(R, w * 0.5), (R - 0.004, w * 0.5 - 0.004), (R - 0.014, w * 0.36), (R - 0.018, w * 0.22), (R - 0.034, w * 0.14), (R - 0.034, -w * 0.18), (R - 0.018, -w * 0.28), (R - 0.014, -w * 0.38), (R - 0.004, -w * 0.5 + 0.004), (R, -w * 0.5),
              (R + 0.004, -w * 0.5 + 0.004), (R - 0.008, -w * 0.38), (R - 0.012, -w * 0.28), (R - 0.028, -w * 0.18), (R - 0.028, w * 0.14), (R - 0.012, w * 0.22), (R - 0.008, w * 0.36), (R + 0.004, w * 0.5 - 0.004)], mat, 36)
        # Disc amb finestres: sectors entre dos anells
        r1, r2, r3 = R - 0.030, R - 0.062, R - 0.092
        hoop([(r1, 0.004), (r1, 0.010), (r2 + 0.008, 0.024), (r2, 0.026), (r2, 0.021), (r2 + 0.008, 0.018)], mat, 36)
        it = []
        n = holes
        for i in range(n):
            a = tau * i / n
            e, t = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
            it.append((e * (r2 + r3) / 2 + Vector((0, 0, 0.0245)), e * ((r2 - r3) / 2 + 0.004), t * (r2 * pi / n * 0.52), Vector((0, 0, 0.0026))))
        blocks(it, mat)
        turn([(0.034, 0.030), (0.036, 0.040), (0.040, 0.041), (0.046, 0.026), (0.066, 0.016), (0.080, 0.024), (r3 + 0.002, 0.028), (r3 + 0.002, 0.022), (0.080, 0.018), (0.066, 0.010), (0.034, 0.012)], mat, segs=30)
        for i in range(4):
            a = tau * (i + 0.5) / 4
            cyl(0.0095, 0.012, (0.056 * cos(a), 0.056 * sin(a), 0.023), IRON, segs=6)
        if cap:
            turn([(0, 0.02), (0.092, 0.026), (0.090, 0.040), (0.055, 0.052), (0.045, 0.047), (0, 0.050)], cap, segs=26)


# --- Pneumàtics i llandes ----------------------------------------------------------

def tyre_flat():
    pneu((0, 0, 0.086), (0, 0, 0.3), squash=0.10, seed=2)
    # Fullaraca i aigua bruta a dins
    sheet(lambda u, v: Vector((0.255 * v * cos(tau * u), 0.255 * v * sin(tau * u), 0.012 + 0.03 * v ** 4 + 0.006 * noise.noise(Vector((v * 6 * cos(tau * u), v * 6 * sin(tau * u), 1))))), 24, 5, 0.004, "MAT_FnSoil")
    rng = random.Random(3)
    for i in range(7):
        a, r = rng.uniform(0, tau), rng.uniform(0.02, 0.15)
        with group((r * cos(a), r * sin(a), 0.024 + 0.002 * i), (rng.uniform(-0.3, 0.3), rng.uniform(-0.3, 0.3), a)):
            sheet(lambda u, v: Vector(((u - 0.5) * 0.030 * sin(pi * min(0.97, v + 0.05)), (v - 0.5) * 0.075, 0.008 * (2 * u - 1) ** 2 + 0.006 * sin(v * 4))), 4, 6, 0.0012, "MAT_FnLeafDry")
    seat_down()


def tyre_upright():
    """Roda sencera dreta, falcada amb un tac de fusta."""
    with about((0, 0, 0.05), (0, 1, 0), 0.07):
        pneu((0, 0, 0.310), (0, pi / 2, 0), seed=1)
        rim_pressed((0, 0, 0.310), (0, pi / 2, 0), 0.198, 0.125, "MAT_CarSteel", cap=CHROME)
        cyl(0.0055, 0.032, (0.045, 0.0, 0.472), RUBBER, (0, 1.2, 0), 8)
    for s in (-1, 1):
        plate([(s * 0.085, 0.0), (s * 0.235, 0.0), (s * 0.235, 0.075), (s * 0.200, 0.075)], 0.0, 0.10, "MAT_FnPine", 0.004)
    seat_down()


def tyre_stack():
    """Pila de cinc pneumàtics desiguals i un de recolzat."""
    rng = random.Random(7)
    z = 0
    for i, (R, w) in enumerate(((0.33, 0.185), (0.31, 0.165), (0.32, 0.18), (0.29, 0.155), (0.31, 0.17))):
        h = w * 1.036
        pneu((rng.uniform(-0.035, 0.035), rng.uniform(-0.035, 0.035), z + h / 2), (0.015 * (i % 3 - 1), 0.02 * (i % 2), rng.uniform(0, 1)), R, w, 30, 0.05, i, i != 1)
        z += h * 0.985
    rim_pressed((0.02, 0, z - 0.175 * 0.5), (0, 0, 0.2), 0.195, 0.13, RUST)
    # El recolzat s'aguanta contra la pila amb el peu separat
    a = 0.36
    with group((0.0, -0.335 - 0.09 / cos(a) - 0.10, 0), (0, 0, 0)):
        with group((0, 0, 0.085 * sin(a)), (-a, 0, 0)):
            pneu((0, 0, 0.31), (pi / 2, 0, 0), 0.31, 0.17, 30, 0.0, 9)
    lighten(13500)
    seat_down()


def rim_pile():
    """Llandes apilades, amb tapaboques i una de dreta."""
    z = 0
    mats = (RUST, "MAT_CarSteel", "MAT_RvPaintCream", "MAT_CarSteel")
    for i, m in enumerate(mats):
        rim_pressed((0.012 * (i % 3 - 1), 0.014 * (i % 2), z + 0.071), (0.01 * (i % 2), 0, 0.7 * i), 0.19, 0.142, m, cap=CHROME if i == 3 else None)
        z += 0.1435
    a = 0.30
    with group((0, -0.29, 0), (-a, 0, 0)):
        rim_pressed((0, -0.06, 0.195), (pi / 2, 0, 0.2), 0.19, 0.12, "MAT_CarRust")
    for x, y, r in ((0.30, -0.12, 0.2), (0.34, -0.20, 1.4), (-0.27, -0.10, 0.6)):
        cyl(0.011, 0.018, (x, y, 0.009), IRON, segs=6)
        cyl(0.006, 0.030, (x, y, 0.016), STEEL, segs=8)
    with group((0.33, 0.12, 0.0), (0, 0, 0.4)):
        turn([(0.118, 0.0), (0.122, 0.004), (0.110, 0.018), (0.070, 0.030), (0.045, 0.040), (0, 0.044)], CHROME, segs=28)
    lighten(9500)
    seat_down()


# --- Motor -------------------------------------------------------------------------

def engine_stand():
    """Motor de quatre cilindres penjat d'un cavallet de taller, amb safata a sota."""
    red, z = "MAT_FnPaintRed", 0.72
    # Bloc i càrter (eix del cigonyal al llarg de X)
    def block(x0, x1, pts, mat, bevel=0.010, steps=((0, 0.94), (0.03, 1.0), (0.97, 1.0), (1, 0.94))):
        cy = sum(p[0] for p in pts) / len(pts)
        cz = sum(p[1] for p in pts) / len(pts)
        o = loft([[(x0 + (x1 - x0) * t, cy + (a - cy) * k, cz + (b - cz) * k) for a, b in pts] for t, k in steps], "Bloc", mat)
        add(L._finish_part(o, mat, bevel, 2, 35.0))
    block(-0.27, 0.23, [(-0.125, z), (-0.105, z + 0.17), (-0.090, z + 0.265), (0.090, z + 0.265), (0.105, z + 0.17), (0.125, z), (0.120, z - 0.05), (-0.120, z - 0.05)], CAST)
    block(-0.265, 0.225, [(-0.132, z - 0.045), (0.132, z - 0.045), (0.120, z - 0.115), (0.085, z - 0.150), (-0.085, z - 0.150), (-0.120, z - 0.115)], "MAT_RvPaintNavy", 0.012)
    block(-0.05, 0.215, [(-0.085, z - 0.140), (0.085, z - 0.140), (0.070, z - 0.225), (-0.070, z - 0.225)], "MAT_RvPaintNavy", 0.014)
    block(-0.262, 0.222, [(-0.098, z + 0.262), (0.098, z + 0.262), (0.094, z + 0.345), (-0.094, z + 0.345)], ALU, 0.006)
    block(-0.250, 0.208, [(-0.078, z + 0.340), (0.078, z + 0.340), (0.068, z + 0.392), (0.030, z + 0.408), (-0.030, z + 0.408), (-0.068, z + 0.392)], "MAT_RvPaintNavy", 0.012)
    for x in (-0.16, 0.12):
        cyl(0.012, 0.014, (x, 0, z + 0.413), CHROME, segs=6)
    turn([(0, 0), (0.026, 0), (0.026, 0.020), (0.020, 0.030), (0.034, 0.034), (0.034, 0.048), (0, 0.050)], BLACK, (0.0, 0.0, z + 0.405), segs=16)
    rods([[(-0.245 + 0.075 * i, s * 0.112, z + 0.02), (-0.245 + 0.075 * i, s * 0.100, z + 0.235)] for i in range(7) for s in (-1, 1)], 0.0065, CAST, 6)
    for i in range(9):
        for s in (-1, 1):
            cyl(0.0062, 0.010, (-0.245 + 0.056 * i, s * 0.1325, z - 0.052), IRON, (pi / 2, 0, 0), 6)
    # Davant (-Y): col·lector d'escapament de quatre branques
    pts = [-0.205, -0.085, 0.045, 0.165]
    for i, x in enumerate(pts):
        pipe([(x, -0.085, z + 0.300), (x, -0.165, z + 0.300), (x * 0.45 - 0.01, -0.195, z + 0.150), (-0.01, -0.190, z + 0.070)], 0.0205, RUST, 0.07, 12, 5)
        box((0.075, 0.012, 0.058), (x, -0.100, z + 0.300), RUST, 0.005)
    turn([(0, 0), (0.034, 0), (0.034, 0.045), (0.050, 0.048), (0.050, 0.060), (0.026, 0.060), (0.026, 0.01), (0, 0.01)], RUST, (-0.01, -0.190, z + 0.085), (pi, 0, 0), 20)
    # Filtre d'oli, distribuïdor i cables de bugia
    turn([(0, 0), (0.020, 0), (0.038, 0.012), (0.040, 0.020), (0.040, 0.095), (0.034, 0.108), (0, 0.112)], "MAT_RvPaintOrange", (0.14, -0.118, z + 0.06), (pi / 2 + 0.35, 0, 0), 20)
    with group((-0.215, 0.135, z + 0.20), (-0.5, 0, 0)):
        turn([(0, -0.08), (0.016, -0.08), (0.018, 0.0), (0.040, 0.010), (0.042, 0.040), (0.037, 0.046), (0.038, 0.075), (0.026, 0.092), (0, 0.094)], BLACK, segs=20)
    hv = Vector((-0.215, 0.180, z + 0.282))
    for i, x in enumerate((-0.19, -0.075, 0.055, 0.175)):
        cyl(0.0085, 0.040, (x, 0.098, z + 0.325), "MAT_FnPorcelain", (pi / 2 - 0.5, 0, 0), 10)
        rods([smooth([hv + Vector((0.018 * cos(i * 1.6), 0.018 * sin(i * 1.6), 0.0)), hv + Vector((0.03 + 0.02 * i, 0.03, 0.065 + 0.01 * i)), (x - 0.02, 0.165, z + 0.385), (x, 0.117, z + 0.336)], 6)], 0.0044, RUBBER, 6)
    # Darrere (+Y): admissió, carburador amb filtre rodó, alternador
    for x in (-0.15, 0.11):
        pipe([(x, 0.085, z + 0.285), (x, 0.150, z + 0.285), (-0.02, 0.175, z + 0.320), (-0.02, 0.175, z + 0.345)], 0.021, ALU, 0.05, 12, 4)
    box((0.075, 0.075, 0.075), (-0.02, 0.175, z + 0.385), ZINC, 0.010)
    turn([(0, 0), (0.05, 0), (0.115, 0.010), (0.118, 0.016), (0.118, 0.060), (0.112, 0.066), (0.03, 0.074), (0, 0.074)], "MAT_FnBlack", (-0.02, 0.160, z + 0.421), segs=30)
    cyl(0.013, 0.018, (-0.02, 0.160, z + 0.500), CHROME, segs=6)
    with group((-0.16, 0.185, z + 0.07), (0, pi / 2, 0)):
        turn([(0, -0.08), (0.055, -0.075), (0.066, -0.060), (0.066, 0.050), (0.055, 0.066), (0.020, 0.070), (0, 0.07)], ALU, segs=22)
        for i in range(8):
            box((0.004, 0.012, 0.07), (0.0645 * cos(tau * i / 8), 0.0645 * sin(tau * i / 8), -0.005), SOOT, 0.001, (0, 0, tau * i / 8))
    bar((-0.16, 0.11, z + 0.02), (-0.16, 0.19, z + 0.03), 0.03, 0.02, IRON)
    # Cap de l'esquerra (-X): politges, corretja, bomba i ventilador
    def pulley(y, zz, r, x=-0.300, m=IRON, t=0.022):
        with group((x, y, zz), (0, -pi / 2, 0)):
            turn([(0, -t), (r, -t), (r + 0.003, -t + 0.004), (r - 0.010, 0), (r + 0.003, t - 0.004), (r, t), (r - 0.018, t), (r - 0.022, 0.004), (0.022, 0.006), (0.020, t + 0.012), (0, t + 0.012)], m, segs=28)
    c = [((0, z - 0.02), 0.068), ((0, z + 0.205), 0.055), ((0.185, z + 0.07), 0.036)]
    for (y, zz), r in c:
        pulley(y, zz, r)
        pipe([(-0.21, y, zz), (-0.30, y, zz)], 0.018, IRON, 0, 12)
    belt = []
    order = [c[0], c[2], c[1]]
    for i in range(3):
        (p0, r0), (p1, r1), (p2, r2) = order[i - 1], order[i], order[(i + 1) % 3]

        def normal(a, ra, b, rb):
            d = hypot(b[0] - a[0], b[1] - a[1])
            return atan2(b[1] - a[1], b[0] - a[0]) - acos((ra - rb) / d)
        a0, a1 = normal(p0, r0, p1, r1), normal(p1, r1, p2, r2)
        while a1 < a0:
            a1 += tau
        belt += [(-0.300, p1[0] + (r1 - 0.004) * cos(a0 + (a1 - a0) * k / 8), p1[1] + (r1 - 0.004) * sin(a0 + (a1 - a0) * k / 8)) for k in range(9)]
    rods([belt], 0.0068, RUBBER, 6, True)
    for i in range(6):
        with group((-0.342, 0, z + 0.205), (tau * i / 6, 0, 0)):
            sheet(lambda u, v: Vector((-0.034 * (u - 0.5) * (1.3 - 0.5 * v), (u - 0.5) * (0.040 + 0.055 * v) * (1 - 0.35 * max(0, v - 0.8) * 5 * abs(2 * u - 1)), 0.018 + 0.132 * v)), 6, 8, 0.003, "MAT_FnYellow", 50)
    cyl(0.036, 0.034, (-0.342, 0, z + 0.205), IRON, (0, pi / 2, 0), 16, 0.003)
    # Cap de la dreta: volant dentat i brida del cavallet
    with group((0.245, 0, z), (0, pi / 2, 0)):
        turn([(0, -0.02), (0.135, -0.02), (0.135, 0.004), (0.120, 0.006), (0.118, 0.016), (0.075, 0.020), (0, 0.020)], STEEL, segs=36)
        for i in range(8):
            cyl(0.007, 0.012, (0.098 * cos(tau * i / 8), 0.098 * sin(tau * i / 8), 0.020), IRON, segs=6)
    for i, (y, dz) in enumerate(((-0.10, 0.20), (0.10, 0.20), (-0.11, -0.10), (0.11, -0.10))):
        bar((0.365, y * 0.3, z + 0.05 + (dz - 0.05) * 0.3), (0.365, y, z + dz), 0.014, 0.040, red, 0.004)
        pipe([(0.215, y, z + dz), (0.390, y, z + dz)], 0.0110, STEEL, 0, 10)
        cyl(0.017, 0.014, (0.380, y, z + dz), IRON, (0, pi / 2, 0), 6)
    cyl(0.075, 0.016, (0.378, 0, z + 0.05), red, (0, pi / 2, 0), 24, 0.003)
    pipe([(0.375, 0, z + 0.05), (0.555, 0, z + 0.05)], 0.036, red, 0, 18)
    pipe([(0.520, 0, z + 0.05), (0.520, -0.02, z + 0.10), (0.520, -0.20, z + 0.17)], 0.010, CHROME, 0.02, 8, 3)
    # Cavallet: columna, puntals i travessers amb rodes
    box((0.075, 0.075, 0.70), (0.470, 0, 0.460), red, 0.008)
    bar((0.470, 0, 0.45), (0.165, 0, 0.125), 0.040, 0.050, red, 0.005)
    box((0.95, 0.070, 0.060), (0.035, 0, 0.115), red, 0.007)
    box((0.066, 0.78, 0.058), (0.470, 0, 0.1165), red, 0.007)
    box((0.066, 0.46, 0.058), (-0.420, 0, 0.1165), red, 0.007)
    from furn_lib import caster
    for x, y in ((0.470, -0.36), (0.470, 0.36), (-0.420, -0.20), (-0.420, 0.20)):
        caster(x, y, 0.034, 0.090, 0.5 + x)
    # Safata per a l'oli i un degoteig
    pan = [(0.36, 0.26, 0.147, 0.004), (0.40, 0.30, 0.150, 0.0), (0.44, 0.34, 0.195, 0.0), (0.45, 0.35, 0.196, 0.0), (0.43, 0.33, 0.196, 0), (0.39, 0.29, 0.154, 0)]
    stack_hull([oval(a, b, h, 0.35, 28, -0.09, 0) for a, b, h, _ in pan], ZINC)
    stack_hull([oval(0.397, 0.297, h, 0.35, 28, -0.09, 0) for h in (0.150, 0.166)], "MAT_FnCoal")
    seat_down()


# --- Carrosseria -------------------------------------------------------------------

def car_door():
    """Porta solta, dreta i recolzada cap enrere, amb el vidre mig baixat i el revers a la vista."""
    paint = "MAT_RvCarSky"
    tilt = -0.20
    with group((0, 0, 0), (tilt, 0, 0)):
        # Pell de fora: secció vertical bombada amb una nervadura
        def left(z):
            return -0.52 + 0.045 * max(0, (0.20 - z) / 0.20) ** 2.2
        def right(z):
            return 0.54 - 0.12 * max(0, (0.34 - z) / 0.34) ** 2.0

        def skin(u, v):
            z = 0.006 + 0.614 * v
            x = left(z) + (right(z) - left(z)) * u
            y = -0.045 * sin(pi * min(1, v * 0.92 + 0.08)) - 0.012 * (1 if 0.62 < v < 0.74 else 0) - 0.004 * noise.noise(Vector((x * 6, z * 6, 1)))
            dent = max(0, 1 - ((x - 0.22) ** 2 + (z - 0.24) ** 2) / 0.022)
            return Vector((x, y + 0.028 * dent * dent, z))
        sheet(skin, 26, 18, 0.0022, paint, 45)
        # Calaix de la porta: perfil de vora i revers entapissat
        edge = [skin(0, j / 12) for j in range(13)] + [skin(1, j / 12) for j in range(12, -1, -1)]
        import bmesh
        bm = bmesh.new()
        rows = [[bm.verts.new((p.x * k, y if y > 0 else p.y, 0.31 + (p.z - 0.31) * k)) for p in edge] for k, y in ((1.0, 0), (1.0, 0.040), (0.985, 0.048), (0.93, 0.048), (0.925, 0.040))]
        for a, b in zip(rows, rows[1:]):
            for i in range(len(edge)):
                bm.faces.new((a[i], a[(i + 1) % len(edge)], b[(i + 1) % len(edge)], b[i]))
        bm.faces.new(rows[-1])
        o = new_object(bm, "Calaix", paint)
        L._shade(o, 35)
        add(o)
        cushion((0.86, 0.018, 0.40), (0.015, 0.046, 0.33), "MAT_FnVinylTan", 0.0, r=0.009, wrinkle=0.002, n=10)
        for i in range(6):
            pipe([(-0.36 + 0.15 * i, 0.0565, 0.15), (-0.36 + 0.15 * i, 0.0565, 0.42)], 0.0045, "MAT_FnVinylTan", 0, 6)
        # Recolzabraç, manetes i maneta de l'alçavidres
        hull([(-0.20, 0, 0.012, 0.012, 0.018), (-0.17, 0, 0.026, 0.020, 0.030, 0.8), (0.13, 0.01, 0.026, 0.020, 0.030, 0.8), (0.17, 0.012, 0.012, 0.012, 0.016)], BLACK, 3, 14)
        arm = P.pop()
        arm.matrix_world = Matrix.Translation((0.05, 0.078, 0.44)) @ Matrix.Rotation(-pi / 2, 4, "Z")
        add(arm)
        cyl(0.020, 0.012, (-0.27, 0.060, 0.36), CHROME, (pi / 2, 0, 0), 16, 0.002)
        pipe([(-0.27, 0.066, 0.36), (-0.27, 0.080, 0.36), (-0.20, 0.084, 0.315), (-0.20, 0.110, 0.315)], 0.0055, CHROME, 0.01, 8, 3)
        cyl(0.011, 0.026, (-0.20, 0.110, 0.315), BLACK, (pi / 2, 0, 0), 12, 0.003)
        # Marc de la finestra i vidre trencat
        fr = [(-0.50, 0.012, 0.605), (-0.485, 0.010, 0.68), (-0.225, 0.050, 0.985), (-0.17, 0.058, 1.015), (0.40, 0.060, 1.020), (0.475, 0.055, 0.985), (0.520, 0.012, 0.605)]
        pipe(fr, 0.0135, paint, 0.06, 8, 5)
        pipe([(p[0] * 0.965, p[1] + 0.002, p[2] - 0.016) for p in fr], 0.0090, RUBBER, 0.06, 7, 5)
        pipe([(-0.335, 0.012, 0.605), (-0.315, 0.036, 0.860)], 0.0080, CHROME, 0, 8)
        gl = [(-0.32, 0.60), (-0.305, 0.80), (-0.24, 0.765), (-0.13, 0.735), (-0.03, 0.80), (0.05, 0.715), (0.17, 0.750), (0.28, 0.690), (0.38, 0.775), (0.485, 0.80), (0.505, 0.60)]
        o = loft([[(x, 0.013 + (z - 0.605) * 0.115 + d, z) for x, z in gl] for d in (0, 0.004)], "Vidre", "MAT_CarGlass")
        add(o)
        # Llistons, maneta de fora, pany, retrovisor, frontisses
        rods([[tuple(skin(0.012 + 0.976 * i / 14, 1.0) + Vector((0, -0.004, 0.0))) for i in range(15)]], 0.0075, CHROME, 6)
        rods([[tuple(skin(0.03 + 0.94 * i / 12, 0.50) + Vector((0, -0.003, 0))) for i in range(13)]], 0.0060, CHROME, 6)
        h = skin(0.86, 0.82)
        pipe([h + Vector((-0.075, 0.004, 0)), h + Vector((-0.070, -0.026, 0)), h + Vector((0.050, -0.026, 0)), h + Vector((0.055, 0.004, 0))], 0.0085, CHROME, 0.02, 8, 4)
        cyl(0.013, 0.012, h + Vector((0.078, -0.004, -0.004)), CHROME, (pi / 2, 0, 0), 14, 0.002)
        m = skin(0.10, 0.97)
        pipe([m, m + Vector((0, -0.055, 0.045))], 0.0075, CHROME, 0, 8)
        with group(m + Vector((0.0, -0.075, 0.070)), (pi / 2, 0, 0)):
            turn([(0, -0.03), (0.030, -0.024), (0.052, 0.0), (0.052, 0.010), (0, 0.010)], CHROME, segs=22, angle=60)
        for z in (0.20, 0.50):
            box((0.045, 0.030, 0.055), (left(z) - 0.010, 0.022, z), IRON, 0.004)
            cyl(0.008, 0.075, (left(z) - 0.034, 0.022, z), IRON, segs=10)
        box((0.012, 0.028, 0.075), (0.543, 0.020, 0.40), STEEL, 0.003)
    seat_down()


def car_hood():
    """Capó recolzat dret: nervis i frontisses pel revers, presa d'aire i un cop a la punta."""
    paint = "MAT_RvCarRed"
    with group((0, 0, 0), (-0.30, 0, 0)):
        def top(u, v, d=0.0):
            s = 2 * u - 1
            hw = 0.66 - 0.10 * v ** 1.8 - 0.02 * (1 - v) ** 6
            x = s * hw
            z = 1.02 * v - 0.035 * abs(s) ** 3 * (1 - v) * 0 + 0.045 * (1 - s * s) * v ** 3
            y = -0.075 * (1 - abs(s) ** 2.4) - 0.05 * sin(pi * v) + 0.115 * max(0, v - 0.80) ** 1.6 * 5
            y -= 0.020 * max(0, 1 - ((abs(s) - 0.42) / 0.05) ** 2)
            y += 0.075 * max(0, 1 - ((x - 0.36) ** 2 + (z - 0.93) ** 2) / 0.05) ** 1.5
            y += 0.006 * noise.noise(Vector((x * 4, z * 4, 2)))
            return Vector((x, y + d, z))
        sheet(top, 34, 22, 0.0024, paint, 40)
        # Vora doblegada
        rim = [top(0, j / 14) for j in range(15)] + [top(i / 20, 1) for i in range(1, 20)] + [top(1, j / 14) for j in range(14, -1, -1)] + [top(i / 20, 0) for i in range(19, 0, -1)]
        rods([[p + Vector((0, 0.007, 0)) for p in rim]], 0.0070, paint, 6, True)

        # Nervis en X i travessers del revers: canal de xapa que segueix la curvatura
        def rib(a, b, w=0.045, h=0.026, n=30):
            rows = []
            dx, dz = (b[0] - a[0]) * 1.24, (b[1] - a[1]) * 1.02
            l = (dx * dx + dz * dz) ** 0.5
            for i in range(n + 1):
                t = i / n
                u, v = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
                row = []
                for k, e in ((0.5, 0.006), (0.35, h), (-0.35, h), (-0.5, 0.006)):
                    row.append(top(min(0.985, max(0.015, u - dz / l * w * k / 1.24)), min(0.985, max(0.015, v + dx / l * w * k / 1.02))) + Vector((0, e, 0)))
                rows.append(row)
            o = loft(rows, "Nervi", SOOT)
            L._shade(o, 35)
            add(o)
        rib((0.06, 0.04), (0.60, 0.94), 0.047)
        rib((0.94, 0.04), (0.40, 0.94), 0.044, 0.0235)
        rib((0.05, 0.055), (0.95, 0.055), 0.060, 0.030)
        rib((0.12, 0.93), (0.88, 0.93), 0.050, 0.029)
        for u in (0.10, 0.90):
            p = top(u, 0.055)
            box((0.060, 0.030, 0.090), p + Vector((0, 0.040, 0.02)), IRON, 0.004)
            pipe([p + Vector((0, 0.05, 0.03)), p + Vector((0, 0.13, 0.06)), p + Vector((0, 0.16, 0.0))], 0.009, IRON, 0.04, 8, 4)
        p = top(0.5, 0.95)
        ring(0.020, 0.005, p + Vector((0, 0.045, 0.0)), IRON, (0, 0, 0), 16, 6)
        # Presa d'aire amb lames i fil cromat al mig
        for i in range(5):
            a = top(0.5, 0.18 + 0.035 * i)
            box((0.30, 0.018, 0.010), a + Vector((0, -0.006, 0)), "MAT_FnShadow" if i % 2 else paint, 0.002, (0.5, 0, 0))
        rods([[top(0.5, 0.38 + 0.60 * i / 12) + Vector((0, -0.003, 0)) for i in range(13)]], 0.0055, CHROME, 6)
        hull([(-0.05, 0, 0.010, 0.012, 0.004), (0.0, 0, 0.014, 0.020, 0.004), (0.045, 0.012, 0.006, 0.030, 0.004)], CHROME, 3, 12)
        orn = P.pop()
        orn.matrix_world = Matrix.Translation(top(0.5, 0.94) + Vector((0, 0.002, 0))) @ Matrix.Rotation(pi / 2, 4, "X")
        add(orn)
    seat_down()


# --- Seients -----------------------------------------------------------------------

def _tufted(w, d, t, loc, rot, mat, channels, seed, sag=0.02, bolster=0.02, piping=None):
    """Coixí de cotxe amb canals cosits i galtes laterals; cara bona cap a +Z local."""
    with group(loc, rot):
        def face(u, v):
            s, q = 2 * u - 1, 2 * v - 1
            ex, ey = 1 - abs(s) ** 7, 1 - abs(q) ** 7
            chan = abs(sin(pi * (u * channels))) ** 0.45 if abs(s) < 0.80 else 0.75
            z = t * (0.30 + 0.70 * (max(0, ex) * max(0, ey)) ** 0.40) - 0.014 * (1 - chan) + bolster * max(0, (abs(s) - 0.62) / 0.38) ** 1.5 * ex
            z -= sag * (1 - s * s) * (1 - q * q)
            r = noise.noise(Vector((s * 3, q * 3, seed))) * 0.006
            return Vector((s * w / 2 * (1 - 0.012 * abs(q) ** 6), q * d / 2 * (1 - 0.02 * abs(s) ** 6), z + r))
        sheet(face, channels * 5, 14, 0.004, mat, 65)
        hull([(-d / 2 + 0.004, t * 0.17, w / 2 - 0.006, t * 0.15, t * 0.17, 0.25), (d / 2 - 0.004, t * 0.17, w / 2 - 0.006, t * 0.15, t * 0.17, 0.25)], mat, 1, 28)
        if piping:
            rods([[face(min(1, max(0, 0.5 + 0.5 * a)), min(1, max(0, 0.5 + 0.5 * b))) + Vector((0, 0, 0.002)) for a, b in
                   [(-1, -1 + i / 5) for i in range(11)] + [(-1 + i / 5, 1) for i in range(1, 11)] + [(1, 1 - i / 5) for i in range(1, 11)] + [(1 - i / 5, -1) for i in range(1, 10)]]], 0.0065, piping, 6, True)


def car_seat():
    """Butaca de cotxe a terra: guies, escuma que surt per un estrip i capçal."""
    mat = "MAT_FnVinylTan"
    _tufted(0.52, 0.52, 0.16, (0, -0.02, 0.145), (0.09, 0, 0), mat, 6, 1, 0.022, 0.030, "MAT_FnVinylBlack")
    with group((0, 0.235, 0.235), (0.26, 0, 0)):
        _tufted(0.50, 0.58, 0.13, (0, 0.060, 0.29), (pi / 2, 0, 0), mat, 6, 2, 0.015, 0.028, "MAT_FnVinylBlack")
        box((0.46, 0.018, 0.52), (0, 0.066, 0.28), "MAT_FnVinylBlack", 0.006)
        for s in (-1, 1):
            pipe([(s * 0.075, 0.025, 0.56), (s * 0.075, 0.020, 0.655)], 0.0060, CHROME, 0, 8)
        cushion((0.27, 0.095, 0.155), (0, 0.010, 0.695), mat, 0.05, r=0.042, wrinkle=0.004)
        # Butxaca del revers amb un mapa
        sheet(lambda u, v: Vector(((u - 0.5) * 0.34, 0.079 + 0.040 * sin(pi * u) ** 0.6 * (0.55 + 0.45 * v), 0.08 + 0.20 * v)), 10, 5, 0.004, "MAT_FnVinylBlack")
        box((0.13, 0.008, 0.22), (0.02, 0.0885, 0.215), "MAT_FnPaperOld", 0.002, (0, 0.12, 0))
    # Estrip amb escuma
    with group((0.115, -0.09, 0.262), (0.09, 0, 0.5)):
        cushion((0.13, 0.055, 0.045), (0, 0, 0.0), "MAT_FnFoam", 0.5, r=0.020, wrinkle=0.014, n=9, seed=4)
    # Bastidor, frontisses, palanca i guies
    for s in (-1, 1):
        box((0.030, 0.62, 0.022), (s * 0.19, 0.0, 0.011), IRON, 0.003)
        box((0.040, 0.44, 0.018), (s * 0.19, 0.02, 0.0295), STEEL, 0.003)
        bar((s * 0.19, -0.16, 0.036), (s * 0.19, -0.16, 0.135), 0.030, 0.018, IRON)
        bar((s * 0.19, 0.18, 0.036), (s * 0.19, 0.18, 0.165), 0.030, 0.018, IRON)
        plate([(0.10, 0.130), (0.27, 0.130), (0.335, 0.285), (0.285, 0.310), (0.195, 0.220)], s * 0.268, 0.010, IRON, 0.003)
        cyl(0.030, 0.018, (s * 0.274, 0.225, 0.200), CHROME, (0, pi / 2, 0), 18, 0.003)
    box((0.42, 0.42, 0.012), (0, -0.01, 0.135), IRON, 0.003, (0.05, 0, 0))
    pipe([(0.10, -0.20, 0.10), (0.10, -0.30, 0.095), (-0.06, -0.30, 0.095)], 0.0060, IRON, 0.03, 7, 3)
    pipe([(0.285, 0.225, 0.200), (0.295, 0.18, 0.205), (0.295, 0.09, 0.215)], 0.0060, CHROME, 0.02, 7, 3)
    cyl(0.010, 0.050, (0.295, 0.075, 0.2165), BLACK, (pi / 2 + 0.1, 0, 0), 10, 0.003)
    seat_down()


def bench_sofa():
    """Seient del darrere d'un cotxe convertit en sofà sobre palets i pneumàtics."""
    mat = "MAT_RvLeatherOxblood"
    # Palets apilats
    for k, z in enumerate((0.0, 0.142)):
        with group((0.02 * k, 0.04 - 0.02 * k, z), (0, 0, 0.018 * k)):
            for y in (-0.33, 0.0, 0.33):
                bar((-0.66, y, 0.011), (0.66, y, 0.011), 0.095, 0.020, "MAT_RvWoodGrey", 0.002)
                for x in (-0.60, 0.0, 0.60):
                    box((0.12, 0.085, 0.080), (x, y, 0.061), "MAT_FnPine", 0.004)
            for i in range(7):
                if k == 0 and i == 2:
                    continue
                box((0.095, 0.78, 0.018), (-0.60 + 0.20 * i, 0, 0.1105 + 0.0015 * (i % 2)), "MAT_RvWoodGrey", 0.003, (0, 0, 0.01 * (i % 3 - 1)))
            for y in (-0.33, 0.0, 0.33):
                bar((-0.65, y, 0.1265), (0.65, y, 0.1265), 0.080, 0.014, "MAT_RvWoodGrey", 0.002) if k == 0 else None
    z0 = 0.265
    _tufted(1.30, 0.55, 0.17, (0.0, -0.09, z0), (0.07, 0, 0), mat, 13, 5, 0.030, 0.012, "MAT_RvLeatherCream")
    with group((0, 0.215, z0 + 0.10), (-0.20, 0, 0)):
        _tufted(1.30, 0.52, 0.15, (0, 0.070, 0.27), (pi / 2, 0, 0), mat, 13, 6, 0.018, 0.012, "MAT_RvLeatherCream")
        box((1.24, 0.016, 0.48), (0, 0.077, 0.26), "MAT_FnCard", 0.003)
        # Puntals de fusta del respatller
        for x in (-0.50, 0.50):
            bar((x, 0.10, 0.44), (x, 0.24, -0.33), 0.07, 0.028, "MAT_FnPine", 0.003)
    # Braços: un pneumàtic dret a cada banda
    for s in (-1, 1):
        pneu((s * 0.765, -0.06, 0.310), (0, pi / 2, 0.02 * s), 0.31, 0.165, 28, 0, s, True)
    with group((-0.765, -0.06, 0.628), (0, 0, 0.1)):
        box((0.21, 0.36, 0.022), (0, 0, 0.0), "MAT_FnOak", 0.004)
        turn([(0, 0), (0.036, 0), (0.040, 0.085), (0.037, 0.085), (0.033, 0.006), (0, 0.006)], "MAT_FnEnamel", (0.02, -0.08, 0.011), segs=20)
        pipe([(0.058, -0.08, 0.075), (0.085, -0.08, 0.070), (0.080, -0.08, 0.035), (0.056, -0.08, 0.030)], 0.0045, "MAT_FnEnamel", 0.02, 7, 3)
    # Coixí tirat en un racó
    cushion((0.38, 0.13, 0.36), (-0.36, 0.125, 0.600), "MAT_FnMustard", 0.45, (-0.32, 0.10, 0.10), r=0.055, wrinkle=0.008, seed=3)
    lighten(13500)
    seat_down()


from res_recanvis_b import (battery, bare_chassis, exhaust, inspection_ramp, oil_dispenser, radiator, tool_trolley, trolley_jack)  # noqa: E402

TAGS = ["desballestament", "garatge", "taller"]
ASSETS = {
    "RV_EngineStand": (engine_stand, "Motor de quatre cilindres en un cavallet de taller amb safata d'oli", "terra", TAGS + ["fàbrica"]),
    "RV_TyreStack": (tyre_stack, "Pila de cinc pneumàtics amb una llanda i un de recolzat", "terra", TAGS + ["carrer", "campament"]),
    "RV_TyreFlat": (tyre_flat, "Pneumàtic estirat amb terra i fulles seques a dins", "terra", TAGS + ["carrer", "camp"]),
    "RV_TyreUpright": (tyre_upright, "Roda de cotxe dreta i falcada", "terra", TAGS + ["carrer"]),
    "RV_CarDoorLoose": (car_door, "Porta de cotxe solta, inclinada per recolzar a la paret del darrere (+Y)", "terra", TAGS + ["carrer"]),
    "RV_CarHoodLeaning": (car_hood, "Capó vermell inclinat per recolzar a la paret del darrere (+Y)", "terra", TAGS + ["carrer"]),
    "RV_CarSeatLoose": (car_seat, "Butaca de cotxe solta amb les guies i l'escuma sortida", "terra", TAGS + ["campament", "casa"]),
    "RV_CarBenchSofa": (bench_sofa, "Seient del darrere d'un cotxe fet servir de sofà sobre palets", "terra", TAGS + ["campament", "casa", "vàndals"]),
    "RV_CarBattery": (battery, "Bateria de cotxe amb borns, taps i nansa", "sobretaula", TAGS + ["electricitat"]),
    "RV_RimPile": (rim_pile, "Llandes apilades i una de recolzada, amb cargols per terra", "terra", TAGS),
    "RV_TrolleyJack": (trolley_jack, "Gat hidràulic de carretó", "terra", TAGS),
    "RV_ExhaustMuffler": (exhaust, "Tub d'escapament sencer amb silenciador, a terra", "terra", TAGS),
    "RV_CarRadiator": (radiator, "Radiador de coure amb maniguets, inclinat cap enrere", "terra", TAGS),
    "RV_ChassisBare": (bare_chassis, "Xassís nu amb eixos, ballestes i cardan, sobre cavallets", "terra", TAGS + ["fàbrica"]),
    "RV_ToolTrolley": (tool_trolley, "Carro d'eines de mecànic amb calaixos oberts", "terra", TAGS + ["fàbrica"]),
    "RV_InspectionRamp": (inspection_ramp, "Pont de revisió de ferro amb rampes per pujar-hi un cotxe", "terra", TAGS + ["benzinera"]),
    "RV_OilDispenser": (oil_dispenser, "Sortidor manual d'oli amb got de vidre i maneta", "terra", TAGS + ["benzinera"]),
}
