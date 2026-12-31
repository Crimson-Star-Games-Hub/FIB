"""Defenses del refugi: torre, niu de metralladora, llums, portes, reixes i camp de tir."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector, noise

import furn_camp as camp
import mansion_builder_lib as L
import pilot_car as car
from furn_lib import P, add, bar, cushion, cyl, group, picture, pipe, ring, sheet, turn
from pilot_car import loft
from refugi_lib import (BURLAP, GALV, GREY, IRON, PINE, PLY, ROPE, RUBBER, RUST, SHADOW, STEEL, TINROOF, angle_iron, asset, bolt,
                        bx, coupler, heap, plank, plate, profile, sandbag, sash, sheet_uv)

FAMILY = "refugi"
OLIVE = "MAT_RvPaintOlive"


def car_barrier():
    """Berlina travessada, amb planxes soldades a les finestres i als baixos."""
    i0 = len(P)
    with group((0, 0, 0), (0, 0, pi / 2)):
        for o in (car.body_shell(False), car.cabin(False), car.bumper(2.13, 0.47, True), car.bumper(-2.13, 0.49, False)):
            car.one_material(o)
            L._shade(o, 32.0)
            add(o)
        for s in (-1, 1):
            for o in car.lamp(s * 0.53, 2.115, 0.60, 0.085, "MAT_CarLens"):
                add(o)
            bx((0.26, 0.035, 0.115), (s * 0.53, -2.115, 0.665), "MAT_CarTail")
        bx((1.30, 0.02, 0.16), (0, 2.062, 0.60), SHADOW)
        for i in range(4):
            bx((1.30, 0.022, 0.010), (0, 2.095, 0.545 + i * 0.034), "MAT_CarChrome")
        bx((1.02, 3.6, 0.18), (0, 0, 0.36), SHADOW)
        for o in car.seat(-0.33, 0.10) + car.seat(0.33, 0.10) + car.seat(0.0, -0.62, True):
            add(o)
        for s in (-1, 1):
            for y in (car.AXLE_FRONT, car.AXLE_REAR):
                bx((0.34, 0.60, 0.40), (s * 0.44, y, 0.50), SHADOW)
    for o in P[i0:]:
        if o.data.materials[0].name == "MAT_CarPaint":
            L._assign(o, "MAT_RvCarSky")
    for x in (-1.28, 1.22):
        for s in (-1, 1):
            camp.tyre((x, s * 0.70, 0.28), (pi / 2 * s, 0, 0), 0.93, 18, True)
    # Planxes soldades: baixos, finestres i parabrisa (de cara a l'enemic, -Y).
    for i, (x, w, h, m) in enumerate(((-1.62, 0.92, 0.55, RUST), (-0.60, 1.10, 0.66, IRON), (0.55, 1.16, 0.60, "MAT_RvRustLight"), (1.58, 0.90, 0.52, RUST))):
        k = (i % 2) * 0.012
        plate([(-w / 2, 0.02), (w / 2, -0.02), (w / 2 - 0.03, h), (-w / 2 + 0.05, h - 0.03)], 0.008, (x, -0.858 - k, 0.10 + 0.03 * (i % 2)), (0.0, 0.015 * (i - 1.5), 0), m)
    for x, w in ((-0.20, 0.74), (0.58, 0.72)):
        for z, h, m in ((0.93, 0.17, IRON), (1.16, 0.17, RUST)):
            y = -0.752 + (z - 0.93) * 0.31
            plate([(-w / 2, 0), (w / 2, 0.01), (w / 2 - 0.02, h), (-w / 2 + 0.03, h - 0.01)], 0.007, (x, y - 0.012 - 0.008 * (x > 0), z), (-0.30, 0, 0), m)
    # Reixa de rodons sobre el parabrisa i punxes al morro.
    for i in range(6):
        y = -0.52 + 0.208 * i
        pipe([(-0.86, y, 0.93), (-0.50, y * 0.88, 1.24), (-0.14, y * 0.80, 1.42)], 0.009, RUST, 0.1, 6, 2)
    for x, z, y in ((-0.72, 1.06, 0.60), (-0.34, 1.355, 0.52)):
        pipe([(x, -y, z), (x, y, z)], 0.009, RUST, 0, 6, 1)
    rng = random.Random(4)
    for i in range(7):
        x = -1.9 + 0.62 * i
        a = Vector((x, -0.88, 0.70 if abs(x) < 1.6 else 0.60))
        pipe([a + Vector((0, 0.05, -0.05)), a + Vector((rng.uniform(-0.08, 0.08), -0.36, rng.uniform(0.10, 0.22)))], 0.013, RUST, 0, 7, 1, 0.002)
    for x, y, a, k in ((-0.35, -0.12, 0.1, 0), (0.18, -0.05, -0.2, 0), (-0.08, -0.08, 0.05, 1)):
        sandbag((x, y, 1.405 + 0.11 * k), a, int(x * 9) + 60)


def scaffold_tower():
    """Torre de guaita de bastida, amb plataforma de taulons, sacs i coberta de xapa."""
    W, D, F, T = 0.95, 0.72, 2.90, 4.95
    tube = GALV
    for sx in (-1, 1):
        for sy in (-1, 1):
            top = T if sy < 0 else T - 0.22
            pipe([(sx * W, sy * D, 0.02), (sx * W, sy * D, top)], 0.024, tube, 0, 10, 1)
            bx((0.17, 0.17, 0.012), (sx * W, sy * D, 0.030), RUST)
            bx((0.30, 0.24, 0.024), (sx * W, sy * D, 0.012), GREY)
            for z in (0.32, 1.60, 2.80, 3.86):
                coupler((sx * W, sy * D, z))
    for z in (0.32, 1.60, 2.80, 3.86):
        for s in (-1, 1):
            if not (z == 3.86 and s > 0):
                pipe([(-W - 0.12, s * (D + 0.046), z), (W + 0.12, s * (D + 0.046), z)], 0.022, tube, 0, 9, 1)
            pipe([(s * (W + 0.046), -D - 0.10, z + 0.05), (s * (W + 0.046), D + 0.10, z + 0.05)], 0.022, tube, 0, 9, 1)
    for s in (-1, 1):
        pipe([(-W, s * (D + 0.095), 0.36), (W, s * (D + 0.095), 1.56)], 0.018, RUST, 0, 8, 1)
        pipe([(W, s * (D + 0.095), 1.66), (-W, s * (D + 0.095), 2.76)], 0.018, RUST, 0, 8, 1)
        pipe([(s * (W + 0.095), -D * s, 0.40), (s * (W + 0.095), D * s, 1.60)], 0.018, RUST, 0, 8, 1)
        pipe([(s * (W + 0.095), D * s, 1.70), (s * (W + 0.095), -D * s, 2.80)], 0.018, RUST, 0, 8, 1)
    for i in range(6):
        plank((-W - 0.24, -D + 0.12 + 0.242 * i, F), (W + 0.24 + 0.05 * (i % 2), -D + 0.12 + 0.242 * i, F), 0.232, 0.045, (0, 0, 1), i, (PINE, GREY)[i % 3 == 1], 0.02)
    # Escala de mà per darrere.
    for s in (-1, 1):
        pipe([(0.32 + s * 0.20, 1.32, 0.0), (0.32 + s * 0.20, D + 0.12, 3.75)], 0.020, PINE, 0, 8, 1)
    for i in range(12):
        t = (0.28 + 0.29 * i) / 3.75
        pipe([(0.10, 1.32 - (1.32 - D - 0.12) * t, 3.75 * t), (0.54, 1.32 - (1.32 - D - 0.12) * t, 3.75 * t)], 0.014, PINE, 0, 7, 1)
    # Parapet: xapes al davant, lona als costats i sacs a dalt.
    camp.tin(1.05, 0.86, (-0.46, -D - 0.090, 3.44), (0.02, 0.02, 0), TINROOF, 3, 0.009, 0.076, 0.05)
    camp.tin(0.90, 0.78, (0.50, -D - 0.110, 3.38), (0.02, -0.03, 0), "MAT_FnRust", 4, 0.009, 0.076, 0.08)
    for s in (-1, 1):
        def tarp(u, v, s=s):
            y = -D + 2 * D * u
            return Vector((s * (W + 0.082 + 0.030 * sin(u * 15 + s) * v), y, 3.90 - 0.05 * abs(sin(u * pi * 3)) - (0.92 + 0.05 * sin(u * 9)) * v))
        sheet(tarp, 14, 7, 0.006, "MAT_RvCanvasOlive")
        for i in range(4):
            ring(0.034, 0.005, (s * (W + 0.055), -D + 0.02 + 2 * (D - 0.02) * i / 3, 3.89), ROPE, (pi / 2, 0, 0), 9, 4)
    for x, z, a in ((-0.62, 0, 0.05), (0.0, 0, -0.04), (0.62, 0, 0.06), (-0.32, 0.12, -0.05), (0.33, 0.12, 0.04)):
        sandbag((x, -D + 0.18, F + 0.024 + z), a, int(x * 7) + 80)
    for i, x in enumerate((-0.72, 0.0, 0.72)):
        with group((x * 0.98, 0.0, T - 0.055 + 0.012 * (i % 2)), (pi / 2 - 0.155, 0, 0)):
            camp.tin(0.80, 1.95, (0, 0, 0), (0, 0, 0), TINROOF if i != 1 else "MAT_RvPaintSand", 10 + i, 0.010, 0.080, 0.03)
    for y, z in ((-D, T - 0.10), (D, T - 0.32)):
        pipe([(-W - 0.15, y, z), (W + 0.15, y, z)], 0.020, tube, 0, 8, 1)
    cushion((0.34, 0.24, 0.26), (0.66, 0.42, F + 0.155), OLIVE, 0, r=0.012, wrinkle=0.0, n=5)
    camp.lash((-0.95, D, 4.2), 0.030, (0, 0, 0), 3, 0.008)


def _machine_gun():
    """Metralladora genèrica de cinta: camisa foradada, receptor, culata i trípode."""
    steel = "MAT_RvCastIron"
    with group((0, 0, 0.70), (0.02, 0, 0)):
        bx((0.075, 0.46, 0.105), (0, 0.06, 0), steel, r=0.006)
        bx((0.083, 0.30, 0.020), (0, 0.02, 0.058), steel, r=0.005)
        turn([(0, 0), (0.030, 0), (0.033, 0.02), (0.033, 0.50), (0.028, 0.53), (0.016, 0.535), (0.016, 0.62), (0.024, 0.625), (0.026, 0.68), (0.012, 0.68), (0, 0.66)], steel, (0, -0.16, 0.012), (pi / 2, 0, 0), 14)
        for i in range(6):
            for a in range(4):
                q = tau * a / 4 + 0.785
                cyl(0.0085, 0.004, (0.0325 * cos(q), -0.24 - 0.07 * i, 0.012 + 0.0325 * sin(q)), SHADOW, (0, pi / 2 - q, 0), 6)
        bx((0.012, 0.018, 0.045), (0, -0.66, 0.062), steel)
        bx((0.032, 0.014, 0.040), (0, 0.18, 0.085), steel)
        pipe([(0.0375, 0.06, 0.02), (0.075, 0.06, 0.02)], 0.007, STEEL, 0, 7, 1)
        for s in (-1, 1):
            pipe([(s * 0.030, 0.28, 0.02), (s * 0.055, 0.34, 0.02), (s * 0.055, 0.36, -0.03), (s * 0.055, 0.36, -0.10)], 0.008, steel, 0.02, 7, 2)
            pipe([(s * 0.055, 0.36, -0.02), (s * 0.055, 0.36, -0.115)], 0.016, "MAT_FnWalnut", 0, 9, 1)
        # Cinta de munició fins a la caixa.
        for i in range(17):
            t = i / 16
            x, z = -0.045 - 0.13 * t, 0.010 + 0.055 * sin(pi * min(1, t * 1.7)) - 0.24 * t * t
            cyl(0.0055, 0.058, (x, -0.02, z), "MAT_FnBrass", (pi / 2, 0, 0), 6)
            turn([(0.005, 0), (0.0035, 0.012), (0, 0.020)], "MAT_FnCopper", (x, -0.049, z), (pi / 2, 0, 0), 6)
    bx((0.10, 0.25, 0.17), (-0.20, 0.0, 0.40), OLIVE)
    bx((0.106, 0.256, 0.018), (-0.258, 0.0, 0.485), OLIVE, (0, -1.2, 0))
    bx((0.20, 0.10, 0.012), (-0.11, 0, 0.315), steel)
    turn([(0, 0), (0.045, 0), (0.045, 0.03), (0.028, 0.05), (0.024, 0.15), (0.034, 0.16), (0.034, 0.19), (0, 0.19)], steel, (0, 0, 0.455), segs=14)
    pipe([(0, 0, 0.28), (0, 0, 0.47)], 0.026, steel, 0, 10, 1)
    for a in (-pi / 2 - 0.62, -pi / 2 + 0.62, pi / 2):
        e = Vector((0.62 * cos(a), 0.62 * sin(a), 0.02))
        pipe([(0.02 * cos(a), 0.02 * sin(a), 0.40), e], 0.016, steel, 0, 8, 1)
        cyl(0.045, 0.016, e - Vector((0, 0, 0.012)), steel, segs=12)
    # Escut: dues planxes en angle amb espitllera.
    for s in (-1, 1):
        with group((s * 0.055, -0.27, 0.42), (-0.14, 0, s * 0.30)):
            pts = [(0, 0.0), (s * 0.42, 0.06), (s * 0.44, 0.48), (s * 0.33, 0.62), (0, 0.64)]
            add(L.prism_xz(pts if s > 0 else pts[::-1], 0.009, 0, OLIVE, 0.002))
            for x, z in ((0.05, 0.05), (0.38, 0.11), (0.39, 0.46), (0.05, 0.59)):
                bolt((s * x, -0.008, z), 0.012, mat=RUST)
            bx((0.13, 0.014, 0.045), (s * 0.20, -0.001, 0.46), SHADOW)
            bx((0.16, 0.020, 0.012), (s * 0.20, -0.008, 0.492), OLIVE)
        pipe([(s * 0.035, -0.12, 0.66), (s * 0.20, -0.29, 0.64)], 0.010, steel, 0, 7, 1)
    bx((0.12, 0.010, 0.17), (0, -0.285, 0.505), OLIVE, (-0.14, 0, 0))
    bx((0.12, 0.010, 0.20), (0, -0.337, 0.93), OLIVE, (-0.14, 0, 0))


def gun_nest():
    r = 1.30
    for c in range(4):
        n = 7
        for i in range(n):
            a = -pi / 2 + (i - (n - 1) / 2) * 0.40 + (0.20 if c % 2 else 0)
            if c == 3 and abs(a + pi / 2) < 0.45 or a > 0.05:
                continue
            sandbag((r * cos(a), 0.10 + r * sin(a), 0.120 * c), a + pi / 2 + 0.06 * sin(i * 5 + c), i + c * 10 + 100, (0.62, 0.36, 0.150), BURLAP if (i + c * 2) % 5 else "MAT_RvCanvasSand")
    with group((0, 0.05, 0.0)):
        _machine_gun()
    with group((0.62, 0.52, 0), (0, 0, 0.4)):
        bx((0.32, 0.17, 0.20), (0, 0, 0.10), OLIVE, r=0.006)
        bx((0.326, 0.176, 0.022), (0, 0, 0.195), OLIVE)
        pipe([(-0.05, 0, 0.205), (-0.05, 0, 0.235), (0.05, 0, 0.235), (0.05, 0, 0.205)], 0.006, IRON, 0.015, 6, 2)
        bx((0.18, 0.002, 0.05), (0, -0.087, 0.10), "MAT_RvPaintYellow", r=0)
    rng = random.Random(3)
    for i in range(26):
        a = rng.uniform(0, tau)
        x, y = 0.22 + rng.gauss(0, 0.13), 0.28 + rng.gauss(0, 0.13)
        cyl(0.0058, 0.05, (x, y, 0.0062), "MAT_FnBrass", (pi / 2, 0, a), 6)
    cushion((0.62, 0.44, 0.06), (0, 0.72, 0.03), "MAT_FnBlanket", 0.3, r=0.02, wrinkle=0.012, n=8)


def searchlight():
    """Reflector antiaeri petit sobre trípode, amb cable enrotllat."""
    for i in range(3):
        a = pi / 2 + tau * i / 3
        d = Vector((cos(a), sin(a), 0))
        pipe([d * 0.07 + Vector((0, 0, 0.92)), d * 0.56 + Vector((0, 0, 0.03))], 0.020, OLIVE, 0, 10, 1)
        pipe([d * 0.36 + Vector((0, 0, 0.40)), Vector((0, 0, 0.50))], 0.010, IRON, 0, 7, 1)
        turn([(0, 0), (0.05, 0), (0.05, 0.012), (0.022, 0.030), (0, 0.032)], IRON, d * 0.57, segs=14)
        cyl(0.030, 0.05, d * 0.355 + Vector((0, 0, 0.415)), IRON, (0, 0.52 * 0, a), 10)
    turn([(0, 0), (0.055, 0), (0.085, 0.03), (0.085, 0.07), (0.045, 0.10), (0.040, 0.17), (0.07, 0.19), (0.07, 0.21), (0, 0.21)], IRON, (0, 0, 0.88), segs=20)
    pipe([(0, 0, 0.48), (0, 0, 0.90)], 0.022, IRON, 0, 10, 1)
    # Forca i tambor.
    pipe([(-0.33, 0, 1.44), (-0.33, 0, 1.16), (-0.22, 0, 1.095), (0.22, 0, 1.095), (0.33, 0, 1.16), (0.33, 0, 1.44)], 0.020, OLIVE, 0.10, 10, 4)
    with group((0, 0, 1.44), (-0.16, 0, 0)):
        turn([(0, -0.24), (0.10, -0.235), (0.20, -0.20), (0.265, -0.12), (0.285, -0.02), (0.285, 0.17), (0.300, 0.175), (0.302, 0.205), (0.270, 0.205), (0.262, 0.17), (0.18, 0.02), (0, -0.05)],
             OLIVE, rot=(pi / 2, 0, 0), segs=30)
        turn([(0.262, 0.168), (0.20, 0.052), (0.12, -0.005), (0, -0.030), (0, -0.034)], "MAT_FnChrome", rot=(pi / 2, 0, 0), segs=26)
        turn([(0, 0.196), (0.271, 0.186), (0.271, 0.181), (0, 0.190)], GLASS_LENS, rot=(pi / 2, 0, 0), segs=26)
        turn([(0, 0), (0.022, 0), (0.022, 0.05), (0.030, 0.09), (0.020, 0.12), (0, 0.125)], "MAT_FnGlassClear", (0, 0.03, 0), (pi / 2, 0, 0), 14)
        for i in range(-3, 4):
            if i:
                h = (0.268 ** 2 - (0.075 * i) ** 2) ** 0.5
                pipe([(0.075 * i, -0.208, -h), (0.075 * i, -0.208, h)], 0.0045, IRON, 0, 5, 1)
        for i in range(5):
            bx((0.20, 0.008, 0.05), (0, 0.035 + 0.034 * i, 0.295 - 0.012 * max(0, i - 2) ** 2), OLIVE)
        for s in (-1, 1):
            cyl(0.045, 0.05, (s * 0.305, 0, 0), IRON, (0, pi / 2, 0), 14, 0.005)
            turn([(0, 0), (0.026, 0), (0.026, 0.02), (0, 0.022)], "MAT_FnBakelite", (s * 0.345, 0, 0), (0, s * pi / 2, 0), 10)
        pipe([(-0.10, 0.215, 0.05), (-0.10, 0.29, 0.05), (0.10, 0.29, 0.05), (0.10, 0.215, 0.05)], 0.010, IRON, 0.03, 8, 3)
    pipe([(0.0, 0.24, 1.39), (0.03, 0.34, 1.20), (0.05, 0.22, 0.60), (0.12, 0.30, 0.012), (0.42, 0.42, 0.012)], 0.008, RUBBER, 0.12, 7, 4)
    for i in range(4):
        ring(0.13 + 0.010 * (i % 2), 0.008, (0.55, 0.42, 0.010 + 0.0145 * i), RUBBER, (0.02 * (i % 3), 0, 0), 20, 5)


GLASS_LENS = "MAT_RvGlassPane"


def alarm_bell():
    """Pal amb campana de vaixell, teuladet i corda per tocar a sometent."""
    camp.log((0, 0, 0.0), (0.02, 0, 2.62), 0.080, 0.066, 4, segs=12, n=8, bow=0.006)
    bar((-0.12, 0, 2.36), (0.74, 0, 2.36), 0.075, 0.075, GREY, 0.006)
    bar((0.05, 0, 1.86), (0.48, 0, 2.33), 0.055, 0.055, GREY, 0.005)
    camp.lash((0.015, 0, 2.36), 0.085, (0, 0, 0), 4, 0.010)
    with group((0.31, 0, 2.66)):
        for s in (-1, 1):
            for i in range(3):
                x0, z0 = s * (0.02 + 0.13 * i), 0.145 - 0.085 * i
                plank((x0 + s * 0.065, -0.24, z0 - 0.02), (x0 + s * 0.065, 0.24, z0 - 0.02), 0.155, 0.014, (s * 0.55, 0, 1), i + s, (GREY, PINE)[i % 2], 0.012)
        for y in (-0.17, 0.17):
            add(L.prism_xz([(-0.36, -0.115), (0.36, -0.115), (0.0, 0.105)], 0.022, y, GREY, 0.002))
    for x in (0.05, 0.60):
        bar((x, 0, 2.39), (x, 0, 2.56), 0.05, 0.05, GREY)
    pipe([(0.47, 0, 2.325), (0.47, 0, 2.27)], 0.012, IRON, 0, 8, 1)
    turn([(0.0, 0.0), (0.03, 0.0), (0.032, -0.02), (0.085, -0.035), (0.105, -0.075), (0.115, -0.16), (0.135, -0.235), (0.170, -0.275), (0.172, -0.287), (0.150, -0.285), (0.120, -0.235), (0.098, -0.15), (0.085, -0.07), (0, -0.055)][::-1],
         "MAT_FnBrass", (0.47, 0, 2.275), segs=28)
    ring(0.119, 0.0045, (0.47, 0, 2.115), "MAT_FnBrass", a=28, b=6)
    pipe([(0.47, 0, 2.21), (0.475, 0, 1.97)], 0.008, IRON, 0, 7, 1)
    turn([(0, 0), (0.026, 0.012), (0.030, 0.030), (0.016, 0.055), (0, 0.06)], IRON, (0.475, 0, 1.945), segs=12)
    pipe([(0.475, 0, 1.955), (0.44, -0.01, 1.65), (0.40, -0.02, 1.32), (0.41, -0.02, 1.02)], 0.009, ROPE, 0.2, 7, 4)
    for z in (1.30, 1.06):
        turn([(0, 0), (0.018, 0.006), (0.022, 0.024), (0.015, 0.042), (0, 0.046)], ROPE, (0.40, -0.02, z), segs=10)
    pipe([(0.41, -0.02, 1.03), (0.40, -0.025, 0.93)], 0.012, ROPE, 0, 8, 1, 0.020)
    camp.scatter_stones(9, 0.17, 0.24, 6, 0.17)
    camp.lash((0.012, 0, 1.25), 0.076, (0, 0, 0), 3, 0.009)


def boarded_window():
    """Finestra tapiada amb taulons (mur a y = 0, centrada)."""
    w, h = 1.10, 1.30
    bx((w - 0.06, 0.010, h - 0.06), (0, -0.010, 0), SHADOW)
    for s in (-1, 1):
        bx((0.085, 0.060, h + 0.085), (s * w / 2, -0.030, 0), "MAT_RvWoodWhite", r=0.006)
    bx((w - 0.083, 0.056, 0.085), (0, -0.030, h / 2), "MAT_RvWoodWhite", r=0.006)
    bx((w + 0.20, 0.10, 0.045), (0, -0.050, -h / 2 - 0.022), "MAT_RvWoodWhite", r=0.008)
    with group((0, -0.034, -h / 2 + 0.042)):
        for s in (-1, 1):
            with group((s * 0.250, 0, 0)):
                sash(0.50, h - 0.090, cols=1, rows=2, t=0.028, missing=((0, 0), (0, 1)))
        # Trossos de vidre que encara aguanten al marc.
        for x, z, pts in ((-0.25, 0.08, [(-0.19, -0.035), (0.10, -0.035), (0.02, 0.10), (-0.08, 0.05), (-0.19, 0.22)]), (0.25, 1.09, [(-0.19, 0.03), (0.19, 0.03), (0.19, -0.20), (0.09, -0.08), (-0.05, -0.12)]),
                          (0.25, 0.60, [(0.02, 0.01), (0.19, 0.01), (0.19, 0.30)])):
            add(L.prism_xz(pts, 0.003, 0, "MAT_FnGlassDirty", 0.0, (x, 0, z)))
    rng = random.Random(7)
    for i, (z0, z1) in enumerate(((0.50, 0.44), (0.20, 0.29), (-0.02, -0.06), (-0.36, -0.25), (-0.53, -0.56))):
        a, b = (-0.68 + rng.uniform(-0.05, 0.05), -0.079 - 0.004 * (i % 2), z0), (0.68 + rng.uniform(-0.06, 0.05), -0.079 - 0.004 * (i % 2), z1)
        plank(a, b, rng.choice((0.15, 0.17, 0.19)), 0.026, (0, -1, 0), 20 + i, (PINE, GREY, PLY)[i % 3], 0.03)
        for s, x in ((-1, -0.55), (1, 0.55)):
            for d in (-0.035, 0.035):
                z = z0 + (z1 - z0) * (x + 0.68) / 1.36 + d
                bolt((x + 0.02 * s * (d > 0), -0.096, z), 0.007, h=0.017)
    plank((-0.60, -0.108, -0.60), (0.46, -0.108, 0.62), 0.14, 0.024, (0, -1, 0), 31, GREY, 0.03)
    for x, z in ((-0.52, -0.53), (-0.46, -0.44), (0.38, 0.50), (0.34, 0.45)):
        bolt((x, -0.121, z), 0.007, h=0.015)


def reinforced_door():
    """Porta d'habitatge blindada amb planxes, dins del seu bastiment."""
    w, h = 0.90, 2.05
    for s in (-1, 1):
        bx((0.10, 0.16, h + 0.10), (s * (w / 2 + 0.055), 0, (h + 0.10) / 2), GREY, r=0.006)
    bx((w + 0.206, 0.166, 0.10), (0, 0, h + 0.055), GREY, r=0.006)
    with group((-w / 2, 0.0, 0.0), (0, 0, -0.16)):
        bx((w - 0.012, 0.042, h - 0.012), (w / 2, 0, h / 2 + 0.002), "MAT_FnWalnut", r=0.005)
        for i, (z, hh, m, dx) in enumerate(((0.05, 0.60, RUST, 0), (0.68, 0.50, IRON, 0.02), (1.21, 0.78, "MAT_RvRustLight", -0.01))):
            plate([(-0.40, 0), (0.41, 0.01), (0.40, hh), (-0.41, hh - 0.012)], 0.006, (w / 2 + dx, -0.0245 - 0.001 * i, z), (0, 0, 0), m)
        for z in (0.32, 1.72):
            bx((0.78, 0.012, 0.060), (w / 2 - 0.03, -0.037, z), IRON)
            cyl(0.016, 0.13, (0.0, -0.034, z), IRON, segs=10)
            for x in (0.18, 0.42, 0.68):
                bolt((x, -0.046, z), 0.012)
        bx((0.21, 0.012, 0.075), (w / 2, -0.036, 1.52), SHADOW)
        bx((0.24, 0.010, 0.095), (w / 2 + 0.13, -0.044, 1.52), IRON)
        for z in (1.465, 1.575):
            bx((0.50, 0.016, 0.012), (w / 2 + 0.05, -0.040, z), IRON)
        pipe([(w - 0.10, -0.03, 1.00), (w - 0.10, -0.075, 1.00), (w - 0.10, -0.075, 1.18), (w - 0.10, -0.03, 1.18)], 0.010, IRON, 0.02, 8, 3)
        cyl(0.030, 0.012, (w - 0.10, -0.034, 0.90), "MAT_FnBrass", (pi / 2, 0, 0), 14)
        # Per dins: barra travessera sobre ganxos, forrellats i puntal.
        for x in (0.15, 0.75):
            pipe([(x, 0.02, 1.00), (x, 0.085, 1.00), (x, 0.088, 1.10)], 0.011, IRON, 0.02, 8, 2)
        for z in (0.55, 1.50):
            cyl(0.011, 0.30, (w - 0.16, 0.044, z), STEEL, (0, pi / 2, 0), 10)
            for x in (0.63, 0.80):
                bx((0.030, 0.036, 0.045), (x, 0.038, z), IRON)
            pipe([(w - 0.18, 0.044, z), (w - 0.18, 0.085, z)], 0.007, STEEL, 0, 7, 1)
        for i in range(4):
            bx((0.82, 0.020, 0.09), (w / 2, 0.032, 0.22 + 0.42 * i if i < 2 else 0.80 + 0.30 * i), PINE)
        bar((0.02, 0.055, 1.055), (0.90, 0.055, 1.045), 0.075, 0.05, PINE, 0.005)
    camp.chain((w / 2 + 0.06, 0.088, 1.42), (w / 2 + 0.05, 0.095, 1.12), 0.016)


def scrap_gate():
    """Reixa feta de sòmier, rodons i xapa, amb dues rodes de carretó."""
    for s in (-1, 1):
        camp.log((s * 1.62, 0.05, 0.0), (s * 1.60, 0.05, 2.45), 0.105, 0.088, 6 + s, segs=11, n=7, bow=0.006)
        camp.log((s * 1.60, 0.10, 1.55), (s * 1.66, 1.00, 0.02), 0.060, 0.054, 9 + s, segs=9, n=4)
    y = -0.10
    for a, b in (((-1.46, 0.16), (1.44, 0.16)), ((-1.46, 2.02), (1.44, 2.02)), ((-1.44, 0.12), (-1.44, 2.06)), ((1.42, 0.12), (1.42, 2.06)), ((0.04, 0.16), (0.04, 2.02))):
        pipe([(a[0], y, a[1]), (b[0], y, b[1])], 0.026, GALV if a[0] < 0 else RUST, 0, 10, 1)
    # Mitja esquerra: capçal de llit de ferro i malla de rodons.
    pipe([(-1.30, y + 0.012, 0.16), (-1.30, y + 0.012, 1.30), (-1.20, y + 0.012, 1.66), (-0.70, y + 0.012, 1.84), (-0.20, y + 0.012, 1.66), (-0.10, y + 0.012, 1.30), (-0.10, y + 0.012, 0.16)], 0.018, "MAT_RvPaintCream", 0.22, 9, 4)
    for i in range(7):
        x = -1.15 + 0.15 * i
        top = 1.66 + 0.15 * sin(pi * (x + 1.30) / 1.20)
        pipe([(x, y + 0.012, 0.16), (x, y + 0.012, top)], 0.008, "MAT_RvPaintCream", 0, 7, 1)
        ring(0.052, 0.006, (x, y + 0.012, 0.98), "MAT_RvPaintCream", (pi / 2, 0, 0), 14, 5) if i % 2 else None
    pipe([(-1.30, y + 0.012, 0.80), (-0.10, y + 0.012, 0.80)], 0.010, "MAT_RvPaintCream", 0, 7, 1)
    pipe([(-1.30, y + 0.012, 1.16), (-0.10, y + 0.012, 1.16)], 0.010, "MAT_RvPaintCream", 0, 7, 1)
    # Mitja dreta: xapa i senyal vell retallat, i rodons.
    camp.tin(1.24, 1.02, (0.73, y - 0.030, 0.72), (0, 0.015, 0), TINROOF, 6, 0.009, 0.080, 0.04)
    for i in range(9):
        x = 0.16 + 0.15 * i
        pipe([(x, y + 0.012, 1.10), (x + 0.01 * (i % 3 - 1), y + 0.012, 2.02), (x + 0.03 * (i % 3 - 1), y - 0.03, 2.28 + 0.05 * (i % 2))], 0.008, RUST, 0, 6, 1, 0.005)
    for z in (1.42, 1.74):
        pipe([(0.04, y + 0.022, z), (1.42, y + 0.022, z)], 0.007, RUST, 0, 6, 1)
    with group((0.80, y - 0.045, 1.52), (0, 0.10, 0)):
        turn([(0, 0), (0.25, 0), (0.26, 0.006), (0.25, 0.010), (0, 0.008)], "MAT_RvPaintWhite", rot=(pi / 2, 0, 0), segs=28)
        ring(0.225, 0.020, (0, -0.007, 0), "MAT_FnPaintRed", (pi / 2, 0, 0), 28, 4)
        for x, z in ((0.0, 0.17), (0.0, -0.17)):
            bolt((x, -0.012, z), 0.010)
    for x in (-1.20, 1.18):
        camp.tyre((x, y, 0.165), (pi / 2, 0, 0), 0.53, 18, True)
        for s in (-1, 1):
            bar((x, y + s * 0.066, 0.165), (x, y + s * 0.030, 0.34), 0.03, 0.006, IRON)
    camp.wire((-1.44, y - 0.02, 2.14), (1.42, y - 0.02, 2.16), 4, 0.03)
    for x in (-1.44, 1.42):
        pipe([(x, y, 2.02), (x, y - 0.02, 2.20)], 0.010, RUST, 0, 6, 1)
    camp.chain((1.44, y - 0.03, 1.16), (1.66, -0.075, 1.10), 0.018)
    for i in range(3):
        ring(0.112, 0.009, (1.61, 0.05, 1.09 + 0.02 * i), IRON, (0.08, 0.05 * i, 0), 16, 5)
    with group((1.50, y - 0.045, 1.02)):
        bx((0.060, 0.026, 0.052), (0, 0, 0), "MAT_FnBrass", r=0.006)
        pipe([(-0.018, 0, 0.02), (-0.018, 0, 0.058), (0.018, 0, 0.058), (0.018, 0, 0.02)], 0.005, STEEL, 0.018, 7, 3)


def neutral_banner():
    """Banderola de terra neutral: sol i aigua sobre lona, en un pal amb creuera."""
    camp.log((0, 0.05, 0.0), (0.01, 0.05, 3.35), 0.052, 0.038, 5, segs=11, n=8, bow=0.004, tip=0.12)
    camp.log((-0.52, -0.012, 3.02), (0.54, -0.012, 3.00), 0.026, 0.024, 7, segs=9, n=4)
    camp.lash((0.008, 0.02, 3.01), 0.056, (0.5, 0, 0), 4, 0.008)

    def cloth(u, v):
        x = (u - 0.5) * 0.86
        ruck = 0.022 * sin(u * 13 + 1.0) * (0.3 + v) + 0.030 * sin(v * 5 + u * 3) * v
        fray = -0.03 * abs(sin(u * 23)) - 0.02 * noise.noise(Vector((u * 14, 2, 1))) if v == 1 else 0.0
        return Vector((x * (1 - 0.05 * v), -0.055 - ruck - 0.02 * v, 2.985 - 0.015 * abs(sin(u * pi * 4)) - 1.70 * v - fray))
    sheet_uv(cloth, 18, 20, "MAT_RvTexCloth_refugi_bandera")
    for i in range(5):
        x = -0.41 + 0.205 * i
        ring(0.034, 0.005, (x, -0.022, 3.0), ROPE, (0, pi / 2, 0), 10, 4)
    pipe([(-0.50, -0.012, 3.02), (-0.30, 0.02, 3.18), (0.0, 0.05, 3.24), (0.30, 0.02, 3.17), (0.52, -0.012, 3.0)], 0.006, ROPE, 0.05, 6, 2)
    camp.scatter_stones(8, 0.13, 0.20, 4, 0.17)
    for s in (-1, 1):
        camp.rag((s * 0.50, -0.03, 3.00), (s * 0.545, -0.03, 3.0), 0.55, "MAT_RvCanvasRed", 3 + s, nu=5, nv=7, fold=0.008)


def shooting_target():
    """Diana de silueta sobre cavallet, amb bala de palla al darrere."""
    for s in (-1, 1):
        plank((s * 0.33, -0.06, 0.0), (s * 0.31, 0.06, 1.88), 0.075, 0.035, (0, -1, 0), 4 + s, PINE)
        plank((s * 0.33, 0.70, 0.0), (s * 0.32, 0.075, 1.40), 0.065, 0.032, (0, 1, 0.4), 7 + s, GREY)
        plank((s * 0.375, 0.62, 0.22), (s * 0.375, -0.09, 0.26), 0.07, 0.022, (1, 0, 0), 9 + s, GREY)
    for z in (0.60, 1.80):
        plank((-0.42, -0.052 + (z - 0.6) * 0.066, z), (0.42, -0.052 + (z - 0.6) * 0.066, z), 0.075, 0.024, (0, -1, 0), 11 + int(z), PINE)
    with group((0, -0.050, 1.22), (-0.064, 0, 0.0)):
        bx((0.70, 0.012, 1.02), (0, 0, 0), PLY)
        picture(0.66, 0.985, (0, -0.0085, 0), "MAT_RvTex_refugi_diana", (0, 0.012, 0))
        for x in (-0.31, 0.31):
            for z in (-0.47, 0.47):
                bolt((x, -0.012, z), 0.008, h=0.006)
        rng = random.Random(3)
        for i in range(9):
            x, z = rng.uniform(-0.22, 0.22), rng.uniform(-0.38, 0.28)
            turn([(0, 0), (0.013, 0), (0.017, 0.007), (0, 0.004)], PINE, (x, 0.005, z), (-pi / 2, 0, 0), 7)
    with group((0.02, 0.32, 0.0), (0, 0, 0.04)):
        for k, (z, dx) in enumerate(((0.0, 0), (0.37, 0.03))):
            cushion((0.55, 0.42, 0.36), (dx * 0.5, 0, z + 0.182), "MAT_RvStraw", 0.12, r=0.05, wrinkle=0.028, n=12, seed=k)
            for x in (-0.15, 0.15):
                pipe([(dx + x, -0.222, z + 0.03), (dx + x, -0.222, z + 0.34), (dx + x, 0.222, z + 0.34), (dx + x, 0.222, z + 0.03), (dx + x, -0.222, z + 0.03)], 0.006, ROPE, 0.05, 5, 2)
    sandbag((-0.42, -0.18, 0.0), 0.3, 71, (0.46, 0.27, 0.13))
    sandbag((0.44, -0.16, 0.0), -0.25, 72, (0.46, 0.27, 0.13))


def training_dummy():
    """Ninot d'entrenament: cos de sac farcit de palla, braços de pal i olla per casc."""
    camp.log((0, 0.0, 0.03), (0.0, 0.0, 1.62), 0.050, 0.044, 5, segs=10, n=5, bow=0.003)
    for a in (0.785, 2.356):
        d = Vector((cos(a), sin(a), 0)) * 0.46
        bar(-d + Vector((0, 0, 0.040 + 0.055 * (a > 1))), d + Vector((0, 0, 0.040 + 0.055 * (a > 1))), 0.075, 0.055, GREY, 0.004)
    for i in range(4):
        a = 0.785 + pi / 2 * i
        bar((0.30 * cos(a), 0.30 * sin(a), 0.10), (0.03 * cos(a), 0.03 * sin(a), 0.46), 0.045, 0.04, GREY, 0.003)
    camp.log((-0.62, 0.0, 1.30), (0.62, 0.01, 1.34), 0.034, 0.030, 8, segs=9, n=4)

    def body(levels, mat, seed, segs=16):
        rows = []
        for z, rx, ry, ox, oy in levels:
            row = []
            for i in range(segs):
                q = tau * i / segs
                p = Vector((ox + rx * cos(q), oy + ry * sin(q), z))
                k = noise.noise(p * 7 + Vector((seed, 0, 0))) * 0.026 + 0.008 * sin(q * 7 + z * 9)
                row.append(p + Vector((cos(q), sin(q), 0)) * k)
            rows.append(row)
        o = loft(rows, "Cos", mat)
        L._shade(o, 70.0)
        add(o)
    body([(0.60, 0.055, 0.050, 0, 0), (0.63, 0.12, 0.10, 0, 0), (0.70, 0.185, 0.135, 0, 0), (0.82, 0.20, 0.145, 0, -0.01), (0.96, 0.165, 0.12, 0, 0), (1.10, 0.20, 0.135, 0, -0.01), (1.25, 0.235, 0.135, 0, -0.005), (1.36, 0.215, 0.115, 0, 0), (1.42, 0.12, 0.08, 0, 0), (1.45, 0.058, 0.055, 0, 0)], BURLAP, 1)
    body([(1.44, 0.062, 0.060, 0, 0), (1.48, 0.085, 0.085, 0, 0), (1.55, 0.115, 0.118, 0, -0.01), (1.64, 0.118, 0.122, 0, -0.012), (1.71, 0.095, 0.10, 0, 0), (1.755, 0.04, 0.04, 0, 0)], "MAT_RvCanvasSand", 5)
    for s in (-1, 1):
        with group((0, 0, 1.315), (0, 0, 0)):
            rows = []
            for j, (x, r) in enumerate(((0.19, 0.055), (0.26, 0.078), (0.38, 0.070), (0.48, 0.060), (0.52, 0.036), (0.56, 0.055))):
                rows.append([(s * x, r * cos(tau * i / 10) + 0.008 * sin(i * 3 + j), r * sin(tau * i / 10) + 0.012 * noise.noise(Vector((i, j, s)))) for i in range(10)])
            o = loft(rows, "Braç", BURLAP)
            L._shade(o, 70.0)
            add(o)
        ring(0.044, 0.007, (s * 0.52, 0.004, 1.318), ROPE, (0, pi / 2, 0), 10, 5)
        rng = random.Random(9 + s)
        for i in range(12):
            a = rng.uniform(0, tau)
            pipe([(s * 0.52, 0.02 * cos(a), 1.32 + 0.02 * sin(a)), (s * rng.uniform(0.63, 0.70), 0.07 * cos(a), 1.30 + 0.07 * sin(a))], 0.0035, "MAT_RvStraw", 0, 3, 1, 0.001)
    ring(0.064, 0.010, (0, 0, 1.445), ROPE, a=14, b=6)
    for z in (0.945, 0.965):
        with group((0, 0, z), (0.03, 0, 0), 1.0):
            pts = [(0.182 * cos(tau * i / 18), 0.140 * sin(tau * i / 18), 0) for i in range(19)]
            pipe(pts, 0.011, ROPE, 0, 6, 1)
    # Vestit amb pneumàtic, diana pintada i olla al cap.
    with group((0, -0.142, 1.18), (-0.02, 0, 0)):
        for r in (0.095, 0.052):
            pts = [(r * cos(tau * i / 20), 0.016 * (r * cos(tau * i / 20) / 0.1) ** 2 * 1.6, r * sin(tau * i / 20)) for i in range(21)]
            pipe(pts, 0.0075, "MAT_FnPaintRed", 0, 5, 1)
        turn([(0, 0), (0.017, 0), (0.014, 0.008), (0, 0.010)], "MAT_FnPaintRed", (0, 0.0, 0), (pi / 2, 0, 0), 10)
    with group((0.005, -0.006, 1.690), (0.12, 0.06, 0.3)):
        turn([(0.150, -0.045), (0.140, -0.040), (0.136, 0.05), (0.118, 0.080), (0, 0.086), (0, 0.082), (0.114, 0.076), (0.131, 0.048), (0.134, -0.042)], "MAT_FnEnamelBlue", segs=22)
        for s in (-1, 1):
            pipe([(s * 0.134, -0.035, 0.0), (s * 0.175, -0.032, 0.0), (s * 0.175, 0.032, 0.0), (s * 0.134, 0.035, 0.0)], 0.007, "MAT_FnEnamelBlue", 0.02, 6, 2)
    for s in (-1, 1):
        turn([(0, 0), (0.017, 0), (0.017, 0.004), (0, 0.006)], SHADOW, (s * 0.042, -0.130, 1.605), (pi / 2, 0, 0), 10)
    pipe([(-0.05, -0.128, 1.535), (0.0, -0.130, 1.525), (0.055, -0.126, 1.545)], 0.004, SHADOW, 0.02, 5, 2)
    for x, z, a in ((0.11, 0.86, 0.5), (-0.07, 1.31, -0.4), (0.02, 0.78, 0.2)):
        for i in range(5):
            pipe([(x + 0.012 * (i - 2), -0.10, z), (x + 0.020 * (i - 2) + 0.03 * a, -0.185 - 0.01 * (i % 2), z - 0.02 - 0.01 * i)], 0.003, "MAT_RvStraw", 0, 3, 1, 0.001)


ASSETS = {
    "RV_CarBarrier": (asset(car_barrier), "Cotxe travessat amb planxes soldades i punxes", "terra", ["defensa", "carretera", "control", "vehicle"]),
    "RV_ScaffoldTower": (asset(scaffold_tower), "Torre de guaita de bastida amb parapet i escala", "terra", ["refugi", "defensa", "torre", "exterior"]),
    "RV_GunNest": (asset(gun_nest), "Niu de metralladora amb escut i sacs", "terra", ["defensa", "militar", "refugi", "control"]),
    "RV_SearchlightTripod": (asset(searchlight), "Reflector sobre trípode amb cable", "terra", ["defensa", "militar", "refugi", "llum"]),
    "RV_AlarmBell": (asset(alarm_bell), "Pal amb campana d'alarma i corda", "terra", ["refugi", "defensa", "poble", "exterior"]),
    "RV_BoardedWindow": (asset(boarded_window, False), "Finestra tapiada amb taulons (z = 0 al centre)", "paret", ["casa", "edifici", "defensa"]),
    "RV_ReinforcedDoor": (asset(reinforced_door), "Porta blindada amb planxes, mig oberta, amb bastiment", "terra", ["refugi", "defensa", "edifici", "porta"]),
    "RV_ScrapGate": (asset(scrap_gate), "Reixa improvisada de capçal de llit, rodons i xapa", "terra", ["refugi", "defensa", "exterior", "porta"]),
    "RV_NeutralBanner": (asset(neutral_banner), "Banderola de zona neutral amb sol i aigua", "terra", ["refugi", "carretera", "mercat", "senyal"]),
    "RV_ShootingTarget": (asset(shooting_target), "Diana de silueta amb bales de palla", "terra", ["refugi", "militar", "entrenament"]),
    "RV_TrainingDummy": (asset(training_dummy), "Ninot d'entrenament amb olla per casc", "terra", ["refugi", "militar", "entrenament"]),
}
