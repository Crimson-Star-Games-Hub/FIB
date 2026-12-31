"""Moll de fusta, maquinària de port, platja i restes que hi ha deixat el mar."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector, noise

from furn_lib import ball, bar, box, cyl, group, pipe, ring, sheet
from res_mar_lib import BRASS, turn, GREY, IRON, PINE, ROPE, RUST, Hull, coil, drop, fish, limb, rope, slim, solid
from res_port import chain

FAMILY = "mar"
OLD, STEEL, BONE = "MAT_DriftWoodDark", "MAT_FnSteel", "MAT_RvBone"


# --- Passera -----------------------------------------------------------------------------

def _pier(end):
    """Tram de passera de 3 m al llarg de Y; coberta a 1,10 m."""
    rng = random.Random(21 + end)
    top = 1.10
    for x in (-0.78, 0.78):
        for y in (-1.15, 1.15):
            h = top + (0.42 if (x < 0) == (y < 0) else 0.10) if not end else top + (0.62 if y > 0 else 0.10)
            rows = []
            for i in range(8):
                t = i / 7
                r = 0.105 * (1 - 0.10 * t) * (1.10 if t < 0.35 else 1.0)
                rows.append([(x + r * cos(a) * (1 + 0.06 * noise.noise(Vector((cos(a), sin(a), t * 4 + x + y)))), y + r * sin(a), h * t) for a in (tau * j / 12 for j in range(12))])
            solid(rows, OLD, 45.0)
            turn([(0.095, 0), (0.122, 0), (0.128, 0.10), (0.120, 0.26), (0.112, 0.33), (0.095, 0.34)], "MAT_CoastAlgae", (x, y, 0.004), segs=12)
    for y in (-1.15, 1.15):
        for s in (-1, 1):
            box((1.95, 0.055, 0.17), (0, y + s * 0.122, top - 0.175), GREY, 0.008)
        a, b = (-0.78, y - 0.165, 0.25), (0.78, y - 0.165, 0.86)
        bar(a, b, 0.045, 0.11, GREY, 0.006)
        for x in (-0.78, 0.78):
            cyl(0.018, 0.34, (x, y, top - 0.17), RUST, (pi / 2, 0, 0), 6)
    for x in (-0.62, 0.0, 0.62):
        box((0.09, 3.0, 0.13), (x, 0, top - 0.095 + 0.008), GREY, 0.006)
    n = 18
    for i in range(n):
        y = -1.5 + 3.0 * (i + 0.5) / n
        if i == 11 and not end:
            box((0.80, 0.142, 0.036), (-0.52, y, top), GREY, 0.005, (0, 0, 0.02))
            continue
        w = 1.86 + rng.uniform(-0.05, 0.05)
        box((w, 3.0 / n - rng.uniform(0.012, 0.024), 0.036), (rng.uniform(-0.02, 0.02), y, top + rng.uniform(-0.003, 0.004)), GREY if rng.random() < 0.8 else OLD, 0.005, (0, rng.uniform(-0.005, 0.005), rng.uniform(-0.008, 0.008)))
        for x in (-0.62, 0.62):
            for dy in (-0.035, 0.035):
                cyl(0.006, 0.004, (x, y + dy, top + 0.0215), RUST, segs=5)
    return top


def pier_section():
    _pier(False)
    ring(0.135, 0.018, (-0.78, -1.15, 1.34), ROPE, (0.1, 0, 0), 18, 6)
    ring(0.130, 0.018, (-0.78, -1.15, 1.37), ROPE, (-0.08, 0.05, 0), 18, 6)


def pier_end():
    """Final de passera amb escala de bany, defenses i amarra."""
    top = _pier(True)
    box((1.95, 0.055, 0.20), (0, 1.535, top - 0.09), GREY, 0.008)
    for s in (-1, 1):
        pipe([(s * 0.24, 1.20, top + 0.018), (s * 0.24, 1.22, top + 0.82), (s * 0.24, 1.62, top + 0.82), (s * 0.24, 1.64, top - 0.2), (s * 0.24, 1.64, 0.05)], 0.021, "MAT_FnZinc", 0.16, 10, 5)
        cyl(0.045, 0.012, (s * 0.24, 1.20, top + 0.022), "MAT_FnZinc", segs=12)
        turn([(0, 0), (0.10, 0), (0.115, 0.02), (0.115, 0.10), (0.10, 0.12), (0, 0.12)], "MAT_FnRubber", (s * 0.62, 1.56, top - 0.12), (-pi / 2, 0, 0), 18)
    for i in range(5):
        box((0.47, 0.085, 0.028), (0, 1.64, 0.18 + 0.23 * i), GREY, 0.005)
    ring(0.125, 0.016, (-0.78, 1.15, top + 0.30), ROPE, (0.08, 0, 0), 18, 6)
    ring(0.122, 0.016, (-0.78, 1.15, top + 0.335), ROPE, (-0.08, 0, 0), 18, 6)
    rope([(-0.66, 1.16, top + 0.31), (-0.55, 1.05, top + 0.10), (-0.48, 0.90, top + 0.033)], 0.014)
    coil(-0.45, 0.72, top + 0.018, 0.17, 3, 0.014)


# --- Estris de moll ---------------------------------------------------------------------------

def helm_post():
    """Roda de timó de vaixell en un pedestal de fusta i llautó."""
    W = "MAT_FnWalnut"
    turn([(0, 0), (0.24, 0), (0.24, 0.04), (0.21, 0.06), (0.17, 0.09), (0.13, 0.16), (0.105, 0.32), (0.10, 0.62), (0.115, 0.80), (0.15, 0.90), (0.155, 0.96), (0.12, 1.00), (0, 1.0)], W, segs=8, angle=25)
    ring(0.112, 0.010, (0, 0, 0.30), BRASS, a=20, b=6)
    box((0.22, 0.26, 0.24), (0, 0.02, 1.09), W, 0.02)
    turn([(0, 0), (0.12, 0), (0.12, 0.03), (0.105, 0.075), (0.06, 0.12), (0, 0.13)], BRASS, (0, 0.03, 1.205), segs=24)
    c = Vector((0, -0.20, 1.10))
    cyl(0.026, 0.20, (0, -0.13, 1.10), BRASS, (pi / 2, 0, 0), 14)
    turn([(0, -0.05), (0.075, -0.05), (0.095, -0.03), (0.095, 0.03), (0.075, 0.05), (0.03, 0.065), (0, 0.068)], W, tuple(c), (pi / 2, 0, 0), 24)
    turn([(0, 0.0), (0.045, 0.0), (0.040, 0.012), (0, 0.018)], BRASS, (0, -0.265, 1.10), (pi / 2, 0, 0), 18)
    R = 0.36
    turn([(R - 0.035, -0.020), (R + 0.035, -0.020), (R + 0.040, 0), (R + 0.035, 0.020), (R - 0.035, 0.020), (R - 0.040, 0), (R - 0.035, -0.020)], W, tuple(c), (pi / 2, 0, 0), 40)
    for s in (-1, 1):
        turn([(R - 0.016, 0.0), (R + 0.016, 0.0), (R + 0.016, 0.003), (R - 0.016, 0.003), (R - 0.016, 0.0)], BRASS, (0, c.y + s * 0.0215, c.z), (pi / 2, 0, 0), 40)
    for i in range(8):
        a = tau * i / 8 + 0.12
        d = Vector((cos(a), 0, sin(a)))
        limb([c + d * r for r in (0.07, 0.12, 0.18, 0.24, 0.30, 0.41, 0.44, 0.49, 0.53, 0.55)], [0.016, 0.014, 0.020, 0.013, 0.017, 0.016, 0.011, 0.018, 0.015, 0.005], W, 10, steps=2, ref=(0, 1, 0))
    box((0.05, 0.022, 0.16), (0, -0.105, 0.72), BRASS, 0.006)


def fish_table():
    """Taula de netejar peix: sobre de zinc amb vora, pica, ganivets i escates."""
    for x in (-0.68, 0.68):
        for y in (-0.27, 0.27):
            bar((x * 1.04, y * 1.08, 0), (x, y, 0.84), 0.075, 0.075, GREY, 0.008)
        bar((x * 1.02, -0.27, 0.26), (x * 1.02, 0.27, 0.26), 0.05, 0.05, GREY, 0.006)
    for y in (-0.255, 0.255):
        box((1.44, 0.035, 0.12), (0, y, 0.77), GREY, 0.006)
    for i in range(4):
        box((1.36, 0.115, 0.022), (0, -0.195 + 0.13 * i, 0.297), GREY, 0.004)
    Z = "MAT_FnZinc"
    for x, w in ((-0.265, 1.07), (0.755, 0.10)):
        box((w, 0.70, 0.022), (x, 0, 0.850), Z, 0.004)
    for y in (-0.30, 0.30):
        box((0.44, 0.10, 0.0215), (0.488, y, 0.850), Z, 0.004)
    for s in (-1, 1):
        box((0.42, 0.012, 0.18), (0.488, s * 0.248, 0.765), Z, 0.003)
        box((0.012, 0.50, 0.178), (0.488 + s * 0.212, 0, 0.765), Z, 0.003)
    box((0.42, 0.50, 0.012), (0.488, 0, 0.680), Z, 0.003)
    pipe([(0.488, 0, 0.68), (0.488, 0, 0.45), (0.55, 0.08, 0.38), (0.55, 0.30, 0.36)], 0.020, "MAT_RvLead", 0.05, 10)
    box((1.62, 0.018, 0.18), (0, 0.356, 0.94), Z, 0.004)
    pipe([(0.488, 0.345, 0.98), (0.488, 0.24, 1.10), (0.488, 0.10, 1.08), (0.488, 0.08, 1.02)], 0.013, BRASS, 0.06, 10, 4)
    bar((0.45, 0.31, 1.03), (0.526, 0.31, 1.03), 0.014, 0.014, BRASS, 0.004)
    box((0.62, 0.34, 0.032), (-0.36, -0.06, 0.8775), PINE, 0.006, (0, 0, 0.06))
    with group((-0.36, -0.03, 0.8940), (0, 0, 0.12)):
        fish(0.46, "MAT_RvLead", seed=1)
    with group((-0.70, 0.18, 0.8615), (0, 0, 0.5)):
        fish(0.30, "MAT_RvPlasticPink", seed=2)
    with group((0.02, -0.21, 0.8635), (0, 0, 0.35)):
        solid([[(x, y, z) for x, y in ((0, -0.014), (0.16, -0.012), (0.205, 0.012), (0.10, 0.017), (0, 0.016))] for z in (0, 0.002)], STEEL, 20.0)
        box((0.11, 0.026, 0.017), (-0.054, 0.001, 0.0085), "MAT_FnWalnut", 0.005)
    turn([(0, 0), (0.12, 0), (0.125, 0.006), (0.160, 0.25), (0.166, 0.255), (0.155, 0.255), (0.118, 0.012), (0, 0.012)], Z, (-0.35, 0.0, 0.309), segs=24)
    rng = random.Random(3)
    for i in range(22):
        cyl(rng.uniform(0.004, 0.008), 0.0015, (rng.uniform(-0.74, 0.15), rng.uniform(-0.30, 0.10), 0.8618), "MAT_RvPlasticWhite", segs=6)


def scale():
    """Bàscula de plataforma de port amb columna, braç i pes corredor."""
    F = "MAT_RvPaintForest"
    box((0.62, 0.86, 0.10), (0, -0.14, 0.115), F, 0.016)
    box((0.56, 0.80, 0.025), (0, -0.14, 0.176), "MAT_RvGalvanized", 0.006)
    for i in range(9):
        box((0.50, 0.010, 0.006), (0, -0.46 + 0.08 * i, 0.190), "MAT_RvGalvanized", 0.002)
    for s in (-1, 1):
        for y in (-0.48, 0.22):
            turn([(0, -0.02), (0.052, -0.02), (0.062, -0.016), (0.062, 0.016), (0.052, 0.02), (0, 0.02)], IRON, (s * 0.335, y, 0.062), (0, pi / 2, 0), 18)
        pipe([(s * 0.13, 0.37, 0.12), (s * 0.12, 0.38, 0.75), (s * 0.055, 0.38, 1.02), (s * 0.055, 0.38, 1.18)], 0.022, F, 0.15, 10, 5)
    box((0.30, 0.07, 0.05), (0, 0.375, 0.135), F, 0.01)
    box((0.62, 0.055, 0.075), (0.06, 0.38, 1.20), F, 0.012)
    pipe([(-0.24, 0.38, 1.22), (-0.24, 0.38, 1.35), (-0.24, 0.355, 1.37)], 0.014, F, 0.03, 8)
    pipe([(0.33, 0.38, 1.22), (0.33, 0.38, 1.40), (0.33, 0.30, 1.42), (0.33, 0.30, 1.30)], 0.010, F, 0.03, 8)
    with group((0, 0.33, 1.345), (0, -0.03, 0)):
        box((0.72, 0.012, 0.045), (0.07, 0, 0), BRASS, 0.003)
        for i in range(24):
            box((0.0025, 0.004, 0.020 if i % 4 == 0 else 0.011), (-0.16 + 0.021 * i, -0.0070, 0.008), "MAT_FnInk", 0.0)
        box((0.045, 0.040, 0.075), (0.11, 0, -0.004), BRASS, 0.008)
        turn([(0, -0.05), (0.040, -0.05), (0.045, -0.03), (0.045, 0.03), (0.040, 0.05), (0, 0.05)], IRON, (-0.295, 0, 0), (0, pi / 2, 0), 18)
        cyl(0.004, 0.18, (0.415, 0, -0.10), IRON, segs=8)
        for i in range(3):
            turn([(0, 0), (0.050, 0), (0.053, 0.004), (0.053, 0.020), (0.050, 0.024), (0, 0.024)], IRON, (0.415, 0, -0.20 + 0.026 * i), segs=20)
    pipe([(-0.24, 0.36, 1.345), (-0.24, 0.33, 1.345)], 0.008, STEEL, 0, 8)
    pipe([(-0.10, 0.33, 1.32), (-0.05, 0.38, 1.18)], 0.005, STEEL, 0, 6)


def capstan():
    """Cabrestant de varada: tambor vertical amb barres, trinquet i cable."""
    turn([(0, 0), (0.62, 0), (0.62, 0.05), (0.58, 0.09), (0.44, 0.10), (0.42, 0.14), (0, 0.14)], IRON, segs=36)
    prof = [(0.36, 0.14), (0.37, 0.18), (0.30, 0.24), (0.235, 0.40), (0.225, 0.52), (0.25, 0.68), (0.33, 0.78)]
    turn([(0, 0.14)] + prof + [(0, 0.78)], "MAT_FnOak", segs=28, smooth=2, angle=60)
    for i in range(8):
        a = tau * i / 8
        limb([(r * cos(a) * 1.02, r * sin(a) * 1.02, z) for r, z in ((0.30, 0.25), (0.238, 0.40), (0.228, 0.52), (0.252, 0.67), (0.32, 0.765))], [0.030, 0.034, 0.034, 0.034, 0.028], GREY, 8, steps=2, angle=40)
    turn([(0, 0.775), (0.37, 0.775), (0.39, 0.79), (0.39, 0.94), (0.36, 0.97), (0.10, 1.00), (0, 1.0)], "MAT_FnOak", segs=32, angle=30)
    ring(0.390, 0.012, (0, 0, 0.805), IRON, a=36, b=6)
    ring(0.390, 0.012, (0, 0, 0.925), IRON, a=36, b=6)
    for i in range(8):
        a = tau * i / 8 + 0.2
        with group((0.388 * cos(a), 0.388 * sin(a), 0.865), (0, 0, a)):
            box((0.012, 0.075, 0.075), (0, 0, 0), "MAT_FnShadow", 0.0)
    for i in (0, 3, 5):
        a = tau * i / 8 + 0.2
        d = Vector((cos(a), sin(a), 0))
        limb([d * 0.32 + Vector((0, 0, 0.865)), d * 0.9 + Vector((0, 0, 0.862)), d * 1.62 + Vector((0, 0, 0.850))], [0.036, 0.036, 0.024], "MAT_FnOak", 10)
    for i in range(24):
        a = tau * i / 24
        box((0.05, 0.05, 0.03), (0.47 * cos(a), 0.47 * sin(a), 0.108), IRON, 0.004, (0, 0, a))
    box((0.16, 0.035, 0.03), (0.38, -0.17, 0.165), RUST, 0.006, (0, 0, 0.9))
    pts = []
    for i in range(4 * 18 + 1):
        a = tau * i / 18
        z = 0.36 + 0.040 * i / 18
        r = 0.272 + 0.02 * abs((z - 0.45) / 0.1) ** 2 * 0.5
        pts.append((r * cos(a), r * sin(a), z))
    pipe(pts + [(0.30, 0.30, 0.52), (0.36, 0.80, 0.30), (0.40, 1.15, 0.022), (0.55, 1.45, 0.022)], 0.017, ROPE, 0.02, 7, 1)
    for i in range(8):
        a = tau * i / 8
        cyl(0.020, 0.022, (0.545 * cos(a), 0.545 * sin(a), 0.105), RUST, segs=6, bevel=0.003)


def crane():
    """Grua de moll petita de fosa: columna, ploma corba, engranatge i ganxo."""
    B = "MAT_RvPaintNavy"
    turn([(0, 0), (0.55, 0), (0.55, 0.16), (0.50, 0.20), (0, 0.20)], "MAT_RvConcrete", segs=8, angle=20)
    turn([(0, 0.195), (0.36, 0.195), (0.37, 0.215), (0.34, 0.245), (0.24, 0.27), (0.20, 0.36), (0.175, 0.7), (0.165, 1.2), (0.20, 1.26), (0.20, 1.34), (0.15, 1.38), (0, 1.38)], B, segs=28)
    for i in range(8):
        a = tau * i / 8
        cyl(0.020, 0.028, (0.30 * cos(a), 0.30 * sin(a), 0.262), RUST, segs=6, bevel=0.003)
    # Ploma de dues galtes corbades.
    path = [(0.10, 1.36), (0.12, 1.9), (0.0, 2.55), (-0.45, 3.15), (-1.15, 3.42), (-1.85, 3.38)]
    for s in (-1, 1):
        limb([(s * 0.095, y, z) for y, z in path], [0.10, 0.095, 0.085, 0.075, 0.062, 0.045], B, 10, flat=0.28, ref=(1, 0, 0), angle=40)
    for y, z in ((0.10, 1.75), (0.02, 2.45), (-0.42, 3.12), (-1.10, 3.41)):
        cyl(0.022, 0.24, (0, y, z), RUST, (0, pi / 2, 0), 10)
    limb([(0.0, 0.14, 1.40), (0, -0.55, 2.35), (0, -1.55, 3.36)], [0.022, 0.024, 0.018], RUST, 8)
    turn([(0, -0.045), (0.13, -0.045), (0.135, -0.03), (0.10, 0), (0.135, 0.03), (0.13, 0.045), (0, 0.045)], IRON, (0, -1.85, 3.38), (0, pi / 2, 0), 24)
    cyl(0.022, 0.26, (0, -1.85, 3.38), STEEL, (0, pi / 2, 0), 10)
    turn([(0, -0.07), (0.11, -0.07), (0.11, -0.06), (0.065, -0.05), (0.065, 0.05), (0.11, 0.06), (0.11, 0.07), (0, 0.07)], IRON, (0, 0.27, 1.62), (0, pi / 2, 0), 22)
    for s in (-1, 1):
        bar((s * 0.095, 0.12, 1.58), (s * 0.095, 0.33, 1.635), 0.09, 0.022, B, 0.005)
    with group((0.155, 0.27, 1.62), (0, pi / 2, 0)):
        turn([(0.17, -0.018), (0.205, -0.018), (0.205, 0.018), (0.17, 0.018), (0.17, -0.018)], IRON, segs=32)
        turn([(0, -0.03), (0.04, -0.03), (0.04, 0.03), (0, 0.03)], IRON, segs=14)
        for i in range(5):
            a = tau * i / 5
            bar((0.03 * cos(a), 0.03 * sin(a), 0), (0.18 * cos(a), 0.18 * sin(a), 0), 0.028, 0.018, IRON)
        for i in range(30):
            a = tau * i / 30
            box((0.020, 0.018, 0.034), (0.211 * cos(a), 0.211 * sin(a), 0), IRON, 0.003, (0, 0, a))
    turn([(0, -0.02), (0.05, -0.02), (0.05, 0.02), (0, 0.02)], IRON, (0.155, 0.20, 1.385), (0, pi / 2, 0), 12)
    pipe([(-0.05, 0.20, 1.385), (0.30, 0.20, 1.385), (0.30, 0.38, 1.18), (0.44, 0.38, 1.18)], 0.015, STEEL, 0.02, 8, 3)
    cyl(0.021, 0.13, (0.40, 0.38, 1.18), PINE, (0, pi / 2, 0), 12, 0.004)
    rope([(0, 0.335, 1.62), (0.0, 0.20, 2.45), (0.0, -0.40, 3.26), (0.0, -1.15, 3.53), (0, -1.85, 3.50)], 0.011, STEEL, 0.3, 6)
    rope([(0, -1.965, 3.38), (0, -1.965, 1.62)], 0.011, STEEL, 0, 6)
    turn([(0, 0), (0.03, 0.0), (0.075, 0.06), (0.075, 0.12), (0.035, 0.17), (0, 0.17)], RUST, (0, -1.965, 1.47), segs=16)
    pipe([(0, -1.965, 1.48), (0, -1.965, 1.38), (0, -2.05, 1.31), (0, -2.04, 1.22), (0, -1.96, 1.19), (0, -1.89, 1.25)], 0.020, IRON, 0.06, 9, 4, 0.010)


def launch_trolley():
    """Carro de varada: bastidor amb quatre rodes, bressols folrats i llança."""
    P_ = "MAT_RvPaintSky"
    for s in (-1, 1):
        pipe([(s * 0.52, -1.45, 0.42), (s * 0.52, 0.85, 0.42), (0.0, 1.75, 0.42)], 0.035, P_, 0.2, 10, 5)
        for y in (-0.95, 0.55):
            with group((s * 0.74, y, 0.27), (0, pi / 2, 0)):
                turn([(0.17, -0.062), (0.235, -0.070), (0.262, -0.045), (0.268, 0), (0.262, 0.045), (0.235, 0.070), (0.17, 0.062), (0.185, 0), (0.17, -0.062)], "MAT_FnRubber", segs=26)
                turn([(0, -0.05), (0.045, -0.05), (0.05, -0.02), (0.13, -0.012), (0.182, -0.045), (0.182, 0.045), (0.13, 0.012), (0.05, 0.02), (0.045, 0.05), (0, 0.05)], RUST, segs=20)
    for y in (-0.95, 0.55):
        cyl(0.024, 1.55, (0, y, 0.27), STEEL, (0, pi / 2, 0), 12)
        for s in (-1, 1):
            box((0.07, 0.10, 0.16), (s * 0.52, y, 0.335), P_, 0.008)
        box((1.10, 0.09, 0.09), (0, y - 0.12, 0.475), GREY, 0.008)
        for s in (-1, 1):
            bar((s * 0.16, y - 0.12, 0.50), (s * 0.60, y - 0.12, 0.80), 0.09, 0.07, GREY, 0.008)
            bar((s * 0.52, y - 0.12, 0.50), (s * 0.565, y - 0.12, 0.76), 0.06, 0.05, GREY, 0.006)
            limb([(s * 0.20, y - 0.12, 0.575), (s * 0.40, y - 0.12, 0.705), (s * 0.60, y - 0.12, 0.845)], [0.040, 0.046, 0.040], "MAT_FnCoir", 10, 0.006, 20)
    turn([(0, -0.07), (0.06, -0.07), (0.04, 0), (0.06, 0.07), (0, 0.07)], "MAT_FnRubber", (0, 1.15, 0.51), (0, pi / 2, 0), 16)
    for s in (-1, 1):
        bar((s * 0.085, 1.15, 0.40), (s * 0.085, 1.15, 0.54), 0.04, 0.010, RUST)
    pipe([(0, 1.70, 0.42), (0, 2.45, 0.44), (0, 2.70, 0.55)], 0.030, P_, 0.2, 10)
    pipe([(-0.24, 2.70, 0.55), (0.24, 2.70, 0.55)], 0.018, STEEL, 0, 10)
    coil(0, 1.42, 0.445, 0.11, 3, 0.012)


# --- Casetes i mobles de platja -----------------------------------------------------------------------

def _boards_x(x0, x1, y, z0, ztop, w, mats, th=0.022, skip=lambda x: None):
    """Posts verticals entre x0 i x1; `ztop(x)` en dona l'alçada."""
    n = round((x1 - x0) / w)
    for i in range(n):
        x = x0 + (x1 - x0) * (i + 0.5) / n
        s = skip(x)
        if s is True:
            continue
        lo = s if s else z0
        hi = ztop(x)
        box(((x1 - x0) / n - 0.004, th, hi - lo), (x, y, (hi + lo) / 2), mats[i % len(mats)], 0.003)


def _boards_y(x, y0, y1, z0, z1, w, mats, th=0.022):
    n = round((y1 - y0) / w)
    for i in range(n):
        y = y0 + (y1 - y0) * (i + 0.5) / n
        box((th, (y1 - y0) / n - 0.004, z1 - z0), (x, y, (z0 + z1) / 2), mats[i % len(mats)], 0.003)


def _gable(hw, d0, d1, ze, zr, mat, over=0.12, th=0.024, trim="MAT_RvWoodWhite"):
    """Teulada de posts horitzontals a dos vessants, amb testeres."""
    from math import atan2, hypot
    a = atan2(zr - ze, hw)
    l = hypot(hw, zr - ze) + over
    n = 6
    for s in (-1, 1):
        for i in range(n):
            u = (i + 0.5) / n * l
            x, z = s * u * cos(a), zr - u * sin(a) + 0.030 - 0.006 * (i % 2)
            box((l / n + 0.030, d1 - d0, th), (x, (d0 + d1) / 2, z), mat, 0.004, (0, s * (a + 0.05), 0))
        for y in (d0 - 0.012, d1 + 0.012):
            bar((s * 0.0, y, zr + 0.010), (s * l * cos(a), y, zr - l * sin(a) + 0.010), 0.095 if y < 0 else 0.085, 0.022, trim, 0.004)
    limb([(0, d0 - 0.02, zr + 0.055), (0, 0, zr + 0.055), (0, d1 + 0.02, zr + 0.055)], [0.024, 0.024, 0.024], trim, 8, steps=2)


def beach_hut(stripe, open_):
    """Barraca de bany ratllada amb porxo de fusta, porta amb ull i ganxos."""
    def build():
        W = "MAT_RvWoodWhite"
        hw, y0, y1, z0, ze, zr = 0.80, -0.55, 0.95, 0.30, 2.05, 2.62
        for x in (-0.72, 0.72):
            for y in (-1.05, -0.45, 0.85):
                box((0.12, 0.12, 0.24), (x, y, 0.12), GREY, 0.01)
        for i in range(15):
            box((1.72, 0.133, 0.030), (0, -1.10 + 0.142 * i + 0.03, 0.262), GREY, 0.005)
        for x in (-0.72, 0.72):
            box((0.08, 2.12, 0.10), (x, -0.07, 0.195), GREY, 0.006)
        roof = lambda x: zr - (zr - ze) * abs(x) / hw - 0.012
        dw = 0.36
        _boards_x(-hw + 0.02, hw - 0.02, y0, z0 - 0.02, roof, 0.095, (W, stripe), skip=lambda x: 2.10 if abs(x) < dw else None)
        _boards_x(-hw + 0.02, hw - 0.02, y1, z0 - 0.02, roof, 0.095, (W, stripe))
        for s in (-1, 1):
            _boards_y(s * (hw - 0.011), y0 + 0.02, y1 - 0.02, z0 - 0.02, ze - 0.01, 0.097, (stripe, W))
            for y in (y0 - 0.006, y1 + 0.006):
                box((0.075, 0.055, ze - z0 + 0.03), (s * (hw - 0.018), y, (ze + z0) / 2), W, 0.006)
            box((0.06, 0.05, 1.83), (s * (dw + 0.026), y0 - 0.010, 1.20), W, 0.005)
        box((2 * dw + 0.13, 0.052, 0.075), (0, y0 - 0.011, 2.125), W, 0.006)
        ang = -1.25 if open_ else -0.0
        with group((-dw + 0.004, y0 - 0.020, 0), (0, 0, ang)):
            n = 5
            for i in range(n):
                box((0.70 / n - 0.004, 0.022, 1.78), (0.70 * (i + 0.5) / n, 0, 1.185), stripe, 0.003)
            for z in (0.48, 1.20, 1.92):
                box((0.64, 0.020, 0.085), (0.35, 0.020, z), W, 0.004)
                box((0.20, 0.006, 0.030), (0.10, -0.0135, z), IRON, 0.002)
            turn([(0.055, 0), (0.085, 0), (0.085, 0.014), (0.055, 0.014), (0.055, 0)], W, (0.35, -0.010, 1.68), (pi / 2, 0, 0), 20)
            cyl(0.057, 0.006, (0.35, -0.014, 1.68), "MAT_RvGlassSmoke", (pi / 2, 0, 0), 18)
            pipe([(0.62, -0.010, 1.24), (0.62, -0.045, 1.23), (0.62, -0.045, 1.13), (0.62, -0.010, 1.12)], 0.008, IRON, 0.02, 7)
        _gable(hw + 0.02, -1.08, y1 + 0.10, ze, zr, stripe if not open_ else GREY)
        for s in (-1, 1):
            box((0.060, 0.060, ze - 0.27), (s * 0.74, -1.02, (ze + 0.27) / 2 + 0.0), W, 0.008)
            bar((s * 0.72, -1.02, 1.72), (s * 0.40, -1.02, 2.24), 0.05, 0.035, W, 0.005)
        box((1.54, 0.050, 0.075), (0, -1.02, ze - 0.02), W, 0.006)
        turn([(0, 0), (0.032, 0), (0.045, 0.05), (0.022, 0.13), (0, 0.17)], W, (0, -1.09, zr + 0.06), segs=12)
        box((1.10, 0.34, 0.12), (0, -1.38, 0.06), GREY, 0.008)
        # Banc i penjador de dins.
        box((1.46, 0.36, 0.030), (0, 0.72, 0.74), GREY, 0.006)
        for s in (-1, 1):
            box((0.04, 0.32, 0.44), (s * 0.45, 0.74, 0.50), GREY, 0.005)
        box((1.30, 0.022, 0.09), (0, 0.925, 1.70), GREY, 0.004)
        for x in (-0.42, 0.0, 0.42):
            pipe([(x, 0.915, 1.70), (x, 0.86, 1.68), (x, 0.85, 1.72)], 0.008, IRON, 0.02, 7)
        if open_:
            sheet(lambda u, v: Vector((-0.42 + (u - 0.5) * (0.16 + 0.34 * v), 0.85 - 0.03 * sin(u * 19) * (0.3 + v), 1.71 - 0.72 * v - 0.04 * abs(2 * u - 1))), 16, 8, 0.008, "MAT_RvCanvasBlue")
    return build


def fisher_hut():
    """Caseta de pescador de 2,6 × 2,2 m, amb porta, finestra, xemeneia de tub i estris."""
    rng = random.Random(8)
    hw, y0, y1, ze, zr = 1.30, -1.1, 1.1, 2.05, 2.85
    for x in (-1.15, 0, 1.15):
        for y in (-0.95, 0.95):
            turn([(0, 0), (0.15, 0), (0.13, 0.17), (0, 0.17)], "MAT_RvRock", (x, y, 0), segs=9)
    box((2.5, 2.1, 0.09), (0, 0, 0.205), GREY, 0.008)
    mats = (GREY, "MAT_RvWoodBlue", GREY, "MAT_RvWoodBlue", "MAT_RvWoodBlue")
    roof = lambda x: zr - (zr - ze) * abs(x) / hw - 0.015
    # Paret de davant amb porta (esquerra) i finestra (dreta).
    n = 18
    for i in range(n):
        x = -hw + 0.03 + (2 * hw - 0.06) * (i + 0.5) / n
        w = (2 * hw - 0.06) / n - 0.005
        m = mats[i % 5]
        if -0.95 < x < -0.17:
            parts = ((2.08, roof(x)),)
        elif 0.33 < x < 0.95:
            parts = ((0.17, 1.08), (1.72, roof(x)))
        else:
            parts = ((0.17 + rng.uniform(-0.03, 0.02), roof(x)),)
        for a, b in parts:
            box((w, 0.026, b - a), (x, y0, (a + b) / 2), m, 0.003)
        box((w, 0.026, roof(x) - 0.17), (x, y1, (roof(x) + 0.17) / 2), mats[(i + 2) % 5], 0.003)
    for s in (-1, 1):
        _boards_y(s * (hw - 0.013), y0 + 0.02, y1 - 0.02, 0.18, ze - 0.01, 0.145, mats, 0.026)
        for y in (y0 - 0.008, y1 + 0.008):
            box((0.09, 0.065, ze - 0.14), (s * (hw - 0.025), y, (ze + 0.17) / 2), OLD, 0.008)
    # Porta mig oberta.
    for x in (-0.985, -0.135):
        box((0.075, 0.075, 1.90), (x, y0 - 0.010, 1.17), OLD, 0.006)
    box((0.93, 0.076, 0.08), (-0.56, y0 - 0.011, 2.127), OLD, 0.006)
    with group((-0.94, y0 - 0.02, 0), (0, 0, -0.62)):
        for i in range(5):
            box((0.148, 0.026, 1.80), (0.075 + 0.153 * i, 0, 1.165), "MAT_RvWoodGreen", 0.003)
        for z in (0.50, 1.82):
            box((0.72, 0.022, 0.10), (0.38, 0.022, z), "MAT_RvWoodGreen", 0.004)
            box((0.46, 0.006, 0.040), (0.235, -0.0155, z), IRON, 0.002)
        bar((0.08, 0.022, 0.58), (0.68, 0.022, 1.75), 0.021, 0.09, "MAT_RvWoodGreen", 0.004)
        pipe([(0.68, -0.012, 1.18), (0.68, -0.05, 1.17), (0.68, -0.05, 1.05), (0.68, -0.012, 1.04)], 0.009, IRON, 0.02, 7)
    # Finestra amb porticó.
    fx = 0.645
    for s in (-1, 1):
        box((0.06, 0.07, 0.72), (fx + s * 0.345, y0 - 0.008, 1.40), "MAT_RvWoodWhite", 0.005)
    for z in (1.06, 1.74):
        box((0.76, 0.074, 0.055), (fx, y0 - 0.010, z), "MAT_RvWoodWhite", 0.005)
    box((0.028, 0.030, 0.64), (fx, y0, 1.40), "MAT_RvWoodWhite", 0.003)
    box((0.64, 0.0305, 0.028), (fx, y0, 1.40), "MAT_RvWoodWhite", 0.003)
    box((0.63, 0.006, 0.63), (fx, y0 + 0.004, 1.40), "MAT_FnGlassDirty", 0.0)
    with group((fx + 0.38, y0 - 0.05, 1.40), (0, 0, 0.28)):
        for i in range(3):
            box((0.110, 0.020, 0.68), (0.058 + 0.114 * i - 0.0, 0, 0), "MAT_RvWoodGreen", 0.003)
        for z in (-0.22, 0.22):
            box((0.32, 0.016, 0.06), (0.17, -0.017, z), "MAT_RvWoodGreen", 0.003)
    _gable(hw + 0.02, y0 - 0.28, y1 + 0.18, ze, zr, OLD, 0.20, 0.030, GREY)
    pipe([(0.72, 0.45, 2.10), (0.72, 0.45, 3.12)], 0.065, RUST, 0, 14)
    turn([(0, 0.10), (0.15, 0.02), (0.155, 0.0), (0.0, 0.07)], RUST, (0.72, 0.45, 3.16), segs=16)
    for i in range(3):
        a = tau * i / 3
        bar((0.72 + 0.062 * cos(a), 0.45 + 0.062 * sin(a), 3.08), (0.72 + 0.09 * cos(a), 0.45 + 0.09 * sin(a), 3.215), 0.014, 0.005, RUST)
    box((0.95, 0.40, 0.14), (-0.56, -1.36, 0.07), GREY, 0.01)
    # Xarxa penjada al costat i boies a la façana.
    for x, z, m in ((0.12, 1.86, "MAT_RvWoodRed"), (0.17, 1.62, "MAT_FnCork"), (0.10, 1.40, "MAT_RvWoodRed")):
        turn([(0, -0.09), (0.03, -0.09), (0.062, -0.05), (0.062, 0.05), (0.03, 0.09), (0, 0.09)], m, (x, y0 - 0.075, z), segs=14)
        rope([(x, y0 - 0.075, z + 0.085), (x + 0.01, y0 - 0.03, z + 0.17), (x + 0.01, y0 - 0.010, z + 0.18)], 0.006)
    limb([(hw + 0.02, -0.75, 1.86), (hw + 0.075, -0.45, 1.60), (hw + 0.075, 0.0, 1.50), (hw + 0.075, 0.45, 1.62), (hw + 0.02, 0.75, 1.88)], [0.02, 0.075, 0.10, 0.075, 0.02], "MAT_FnNet", 12, 0.05, 8)
    for y in (-0.76, 0.76):
        cyl(0.013, 0.12, (hw + 0.03, y, 1.88), IRON, (0, pi / 2, 0), 8)


def lifeguard_tower():
    """Cadira alta de socorrista amb tendal, escala i salvavides."""
    W = "MAT_RvWoodWhite"
    zt = 1.85
    legs = {}
    for sx in (-1, 1):
        for sy in (-1, 1):
            a, b = Vector((sx * 0.68, sy * 0.72, 0)), Vector((sx * 0.42, sy * 0.36, zt))
            legs[sx, sy] = (a, b)
            bar(a, b, 0.085, 0.085, W, 0.008)
    for t in (0.30, 0.68):
        for s in (-1, 1):
            bar(legs[s, -1][0].lerp(legs[s, -1][1], t), legs[s, 1][0].lerp(legs[s, 1][1], t), 0.07, 0.035, W, 0.005)
        bar(legs[-1, 1][0].lerp(legs[-1, 1][1], t), legs[1, 1][0].lerp(legs[1, 1][1], t), 0.035, 0.07, W, 0.005)
    for s in (-1, 1):
        bar(legs[s, -1][0].lerp(legs[s, -1][1], 0.32), legs[s, 1][0].lerp(legs[s, 1][1], 0.66), 0.03, 0.06, W, 0.005)
    for i in range(6):
        t = 0.13 + 0.155 * i
        a, b = legs[-1, -1][0].lerp(legs[-1, -1][1], t), legs[1, -1][0].lerp(legs[1, -1][1], t)
        box((b.x - a.x + 0.10, 0.10, 0.032), (0, a.y - 0.035, a.z), GREY, 0.006)
    for i in range(8):
        box((1.12, 0.118, 0.030), (0, -0.52 + 0.128 * i, zt + 0.012), GREY, 0.005)
    # Seient, respatller i braços.
    for s in (-1, 1):
        box((0.06, 0.06, 0.70), (s * 0.40, -0.16, zt + 0.37), W, 0.006)
        bar((s * 0.40, 0.30, zt + 0.02), (s * 0.40, 0.42, zt + 1.82), 0.06, 0.06, W, 0.006)
        box((0.10, 0.62, 0.030), (s * 0.40, 0.04, zt + 0.735), W, 0.008)
        box((0.045, 0.52, 0.07), (s * 0.395, 0.08, zt + 0.42), W, 0.005)
    for i in range(5):
        box((0.84, 0.090, 0.024), (0, -0.15 + 0.098 * i, zt + 0.468), "MAT_RvWoodRed", 0.005)
    for i in range(4):
        z = zt + 0.60 + 0.125 * i
        box((0.74, 0.022, 0.105), (0, 0.305 + 0.12 / 1.8 * (z - zt), z), "MAT_RvWoodRed", 0.005, (-0.066, 0, 0))
    for s in (-1, 1):
        bar((s * 0.40, 0.40, zt + 1.80), (s * 0.40, -0.62, zt + 1.74), 0.045, 0.045, W, 0.005)
        bar((s * 0.40, 0.375, zt + 1.35), (s * 0.40, -0.12, zt + 1.76), 0.035, 0.035, W, 0.005)
    for y, z in ((-0.62, 1.74), (0.40, 1.80)):
        cyl(0.022, 0.98, (0, y, zt + z), W, (0, pi / 2, 0), 10)

    def awn(u, v):
        x = (u - 0.5) * 1.06
        if v < 0.8:
            k = v / 0.8
            return Vector((x, 0.42 - 1.05 * k, zt + 1.835 - 0.06 * k - 0.07 * sin(pi * k) * (1 - 0.3 * abs(2 * u - 1))))
        k = (v - 0.8) / 0.2
        return Vector((x, -0.645 - 0.02 * sin(u * 25) * k, zt + 1.775 - (0.15 + 0.035 * abs(sin(u * 6 * pi))) * k))
    sheet(awn, 30, 20, 0.008, "MAT_RvCanvasRed")
    from res_barques_b import life_ring
    with group((0.0, 0.0, 0.0), (0, 0, pi / 2)):
        with group((0, -0.70, 1.28), (-0.13, 0, 0), 0.82):
            life_ring()
    pipe([(0.44, -0.0, 1.50), (0.66, 0.0, 1.56), (0.72, 0, 1.62)], 0.013, IRON, 0.04, 8)
    # Bandera enrotllada a l'asta.
    limb([(-0.47, 0.36, zt - 0.2), (-0.47, 0.40, zt + 1.6), (-0.47, 0.42, zt + 2.55)], [0.020, 0.018, 0.013], PINE, 8)
    sheet(lambda u, v: Vector((-0.475 - 0.42 * u * (1 - 0.35 * v), 0.42 + 0.06 * sin(u * 9 + v * 2) * u, zt + 2.50 - 0.40 * v - 0.26 * u ** 1.4 * (1 - 0.3 * v))), 14, 8, 0.004, "MAT_RvCanvasRed")


def deck_chair(cloth):
    """Hamaca de lona plegable: dos bastidors en X i tela que cedeix."""
    def build():
        for s in (-1, 1):
            bar((s * 0.275, 0.62, 0.90), (s * 0.275, -0.52, 0.02), 0.022, 0.048, "MAT_RvBirch", 0.005)
            bar((s * 0.245, -0.50, 0.44), (s * 0.245, 0.46, 0.02), 0.022, 0.048, "MAT_RvBirch", 0.005)
            bar((s * 0.302, 0.36, 0.695), (s * 0.302, 0.44, 0.045), 0.020, 0.036, "MAT_RvBirch", 0.004)
            cyl(0.008, 0.075, (s * 0.262, 0.0, 0.215 + 0.206), "MAT_FnSteel", (0, pi / 2, 0), 8)
            cyl(0.007, 0.066, (s * 0.290, 0.365, 0.70), "MAT_FnSteel", (0, pi / 2, 0), 8)
        for y, z, w in ((0.605, 0.888, 0.57), (-0.485, 0.433, 0.51), (0.435, 0.060, 0.62), (0.42, 0.040, 0.47), (-0.44, 0.080, 0.53)):
            cyl(0.013, w, (0, y, z), "MAT_RvBirch", (0, pi / 2, 0), 10)

        def cl(u, v):
            y = -0.497 + (0.612 + 0.497) * v
            z = 0.445 + (0.900 - 0.445) * v - 0.36 * sin(pi * v ** 0.86) ** 0.9 * (1 - 0.05 * (2 * u - 1) ** 2)
            return Vector(((u - 0.5) * 0.44, y + 0.05 * sin(pi * v), z + 0.004 * sin(u * 14 + v * 9)))
        sheet(cl, 10, 26, 0.006, cloth)
        for k in (-0.13, 0.0, 0.13):
            sheet(lambda u, v, k=k: cl(0.5 + k * 2.0 + (u - 0.5) * 0.10, 0.02 + 0.96 * v) + Vector((0, -0.0050 * v, 0.0055)), 2, 26, 0.002, "MAT_FnLinen")
        for y, z in ((0.605, 0.888), (-0.485, 0.433)):
            cyl(0.0185, 0.44, (0, y, z), cloth, (0, pi / 2, 0), 12)
    return build


def sun_lounger():
    """Gandula de fusta amb respatller alçat, rodes i matalasset enrotllat."""
    for s in (-1, 1):
        box((0.035, 1.95, 0.075), (s * 0.31, 0, 0.32), "MAT_FnTeak", 0.007)
        box((0.05, 0.065, 0.32), (s * 0.31, -0.82, 0.16), "MAT_FnTeak", 0.007)
        turn([(0, -0.018), (0.10, -0.018), (0.115, -0.012), (0.115, 0.012), (0.10, 0.018), (0, 0.018)], "MAT_FnTeak", (s * 0.352, 0.70, 0.116), (0, pi / 2, 0), 22)
        box((0.045, 0.06, 0.24), (s * 0.31, 0.70, 0.20), "MAT_FnTeak", 0.006)
        cyl(0.018, 0.018, (s * 0.374, 0.70, 0.116), BRASS, (0, pi / 2, 0), 12)
    cyl(0.013, 0.70, (0, 0.70, 0.116), IRON, (0, pi / 2, 0), 10)
    for y in (-0.94, 0.94):
        box((0.585, 0.035, 0.074), (0, y, 0.32), "MAT_FnTeak", 0.006)
    for i in range(15):
        box((0.584, 0.058, 0.018), (0, -0.88 + 0.077 * i, 0.352), "MAT_FnTeak", 0.004)
    with group((0, 0.27, 0.362), (0.72, 0, 0)):
        for s in (-1, 1):
            box((0.032, 0.70, 0.042), (s * 0.255, 0.35, 0), "MAT_FnTeak", 0.005)
        for i in range(9):
            box((0.556, 0.056, 0.016), (0, 0.035 + 0.077 * i, 0.026), "MAT_FnTeak", 0.004)
    for s in (-1, 1):
        bar((s * 0.20, 0.64, 0.66), (s * 0.20, 0.86, 0.335), 0.028, 0.022, "MAT_FnTeak", 0.004)
    # Tovallola oblidada.
    sheet(lambda u, v: Vector((-0.30 + 0.50 * u - 0.075 * max(0, 0.12 - u) / 0.12, -0.80 + 0.50 * v + 0.02 * sin(u * 7), 0.3665 + 0.006 * abs(sin(u * 11 + v * 6)) - 0.16 * max(0, 0.12 - u) / 0.12)), 22, 14, 0.006, "MAT_RvCanvasBlue")


def beach_umbrella(cloth, tilt=0.22, open_=True):
    """Ombrel·la de platja de vuit falques, clavada en un munt de sorra."""
    def build():
        rows = []
        for i in range(8):
            t = i / 7
            rows.append([(0.36 * (1 - t) ** 0.8 * cos(a) * (1 + 0.12 * noise.noise(Vector((cos(a), sin(a), 2)))) + 0.001, 0.34 * (1 - t) ** 0.8 * sin(a), 0.13 * t ** 0.8 if i else -0.0) for a in (tau * j / 22 for j in range(22))])
        solid(rows, "MAT_RvSand", 80.0)
        with group((0, 0, 0.0), (tilt, 0, 0.2)):
            cyl(0.019, 1.15, (0, 0, 0.60), PINE, segs=12)
            turn([(0, 0), (0.026, 0), (0.026, 0.09), (0, 0.09)], BRASS, (0, 0, 1.10), segs=14)
            cyl(0.016, 1.05, (0, 0, 1.68), PINE, segs=12)
            turn([(0, 0), (0.022, 0), (0.030, 0.03), (0.012, 0.09), (0, 0.10)], PINE, (0, 0, 2.20), segs=12)
            R, zt = 1.05, 2.20
            n = 8
            if open_:
                for k in range(n):
                    a0, a1 = tau * k / n, tau * (k + 1) / n

                    def f(u, v, a0=a0, a1=a1, k=k):
                        a = a0 + (a1 - a0) * u
                        r = 0.03 + (R - 0.03) * v
                        c = cos((u - 0.5) * tau / n) / cos(tau / n / 2)
                        rr = r / max(c, 1.0) * (1 - 0.035 * sin(pi * u) * v)
                        z = zt - 0.42 * v ** 1.75 - 0.028 * sin(pi * u) * v * (1.3 - v) * 2
                        return Vector((rr * cos(a), rr * sin(a), z))
                    sheet(f, 6, 9, 0.004, cloth if k % 2 else "MAT_FnLinen")

                    def g(u, v, a0=a0, a1=a1):
                        q = f(u, 1.0, a0, a1)
                        return Vector((q.x * (1 + 0.004), q.y * 1.004, q.z + 0.004 - (0.075 + 0.045 * abs(sin(u * 2 * pi))) * v))
                    sheet(g, 10, 2, 0.003, "MAT_FnLinen" if k % 2 else cloth)
                    limb([(0.02 * cos(a0), 0.02 * sin(a0), zt - 0.015)] + [(R * v * cos(a0), R * v * sin(a0), zt - 0.42 * v ** 1.75 - 0.012) for v in (0.33, 0.66, 1.0)], [0.004] * 4, STEEL, 5, steps=2)
                    pipe([(0.02 * cos(a0), 0.02 * sin(a0), 1.76), (R * 0.5 * cos(a0), R * 0.5 * sin(a0), zt - 0.42 * 0.5 ** 1.75 - 0.014)], 0.0035, STEEL, 0, 5)
                turn([(0.014, 0), (0.028, 0), (0.028, 0.045), (0.014, 0.045)], "MAT_FnBakelite", (0, 0, 1.735), segs=12)
        drop(0.0)
    return build


def straw_parasol():
    """Para-sol de palla sobre tronc, amb capes de bri i prestatge rodó."""
    rng = random.Random(6)
    limb([(0, 0, 0), (0.02, 0.0, 1.0), (0, 0, 2.35)], [0.075, 0.066, 0.055], "MAT_RvBarkBrown", 12, 0.008, 7)
    n = 8
    for i in range(n):
        a = tau * i / n
        c, s = cos(a), sin(a)
        limb([(0.03 * c, 0.03 * s, 2.52), (0.65 * c, 0.65 * s, 2.30), (1.22 * c, 1.22 * s, 2.03)], [0.026, 0.022, 0.016], "MAT_RvBarkBrown", 7, steps=2)
        limb([(0.05 * c, 0.05 * s, 1.92), (0.60 * c, 0.60 * s, 2.27)], [0.018, 0.016], "MAT_RvBarkBrown", 6, steps=2)
    for r in (0.62, 1.12):
        ring(r, 0.012, (0, 0, 2.56 - 0.43 * r + 0.0), "MAT_RvBarkBrown", a=28, b=6)
    turn([(0, 2.60), (0.10, 2.57), (0.60, 2.36), (1.16, 2.10), (1.16, 2.085), (0.6, 2.335), (0.0, 2.555)], "MAT_RvStraw", segs=24)
    for L_, (r0, r1, m, w) in enumerate(((0.80, 1.36, 58, 0.060), (0.42, 1.02, 44, 0.056), (0.04, 0.60, 30, 0.052))):
        for i in range(m):
            a = tau * (i + rng.uniform(-0.3, 0.3)) / m
            c, s = cos(a), sin(a)
            e = r1 * rng.uniform(0.93, 1.06)
            rows = []
            for j in range(4):
                t = j / 3
                r = r0 + (e - r0) * t
                z = 2.625 - 0.447 * r + 0.022 * L_ - 0.10 * max(0, r - 1.15) - 0.018 * t * L_ + rng.uniform(-0.004, 0.004)
                k = w * (0.7 + 0.5 * t) * (1 if t < 1 else 0.75) * (0.55 if r < 0.1 else 1)
                o = rng.uniform(-0.015, 0.015) * t
                rows.append([(r * c - s * (k * p + o), r * s + c * (k * p + o), z + q) for p, q in ((-1, 0), (0, 0.016), (1, 0), (0, -0.006))])
            solid(rows, "MAT_RvStraw", 40.0)
    turn([(0, 0), (0.13, 0), (0.11, 0.06), (0.07, 0.10), (0.085, 0.16), (0.03, 0.24), (0, 0.26)], "MAT_RvStraw", (0, 0, 2.60), segs=14)
    ring(0.085, 0.012, (0, 0, 2.70), ROPE, a=16, b=6)
    turn([(0.06, 0), (0.30, 0), (0.31, 0.012), (0.30, 0.026), (0.06, 0.026)], GREY, (0.01, 0, 1.02), segs=24)
    for i in range(3):
        a = tau * i / 3
        bar((0.06 * cos(a), 0.06 * sin(a), 0.84), (0.25 * cos(a), 0.25 * sin(a), 1.022), 0.026, 0.026, GREY, 0.004)


def beach_shower():
    """Dutxa de platja: plataforma de llates, pal i carxofa de coure."""
    box((0.98, 0.98, 0.07), (0, 0, 0.035), "MAT_RvConcrete", 0.012)
    for i in range(8):
        box((0.092, 0.86, 0.026), (-0.378 + 0.108 * i, 0, 0.113), GREY, 0.005)
    for y in (-0.33, 0.33):
        box((0.84, 0.06, 0.035), (0, y, 0.085), GREY, 0.004)
    box((0.15, 0.13, 2.30), (0, 0.405, 1.21), "MAT_RvWoodBlue", 0.014)
    turn([(0, 0), (0.115, 0), (0.105, 0.02), (0.02, 0.08), (0, 0.085)], "MAT_RvWoodWhite", (0, 0.405, 2.355), (0, 0, pi / 4), 4, 10)
    pipe([(0.0, 0.318, 0.10), (0.0, 0.318, 2.12), (0, 0.24, 2.20), (0, 0.05, 2.20), (0, 0.02, 2.13)], 0.013, "MAT_FnCopper", 0.08, 10, 5)
    turn([(0, 0), (0.105, 0), (0.108, 0.010), (0.09, 0.022), (0.03, 0.045), (0.018, 0.075), (0, 0.075)], "MAT_FnCopper", (0, 0.017, 2.075), (0.06, 0, 0), 24)
    for z in (0.60, 1.60):
        box((0.055, 0.020, 0.03), (0, 0.332, z), BRASS, 0.004)
    with group((0, 0.300, 1.12), (pi / 2, 0, 0)):
        turn([(0, -0.02), (0.022, -0.02), (0.022, 0.03), (0.012, 0.04), (0, 0.04)], BRASS, segs=14)
        for i in range(4):
            a = tau * i / 4 + 0.3
            limb([(0, 0, 0.032), (0.035 * cos(a), 0.035 * sin(a), 0.034), (0.050 * cos(a), 0.050 * sin(a), 0.034)], [0.007, 0.007, 0.010], BRASS, 8, steps=2)
    pipe([(0, 0.318, 0.50), (0.08, 0.300, 0.50), (0.08, 0.22, 0.50), (0.08, 0.20, 0.44)], 0.011, "MAT_FnCopper", 0.03, 9)
    box((0.26, 0.10, 0.016), (0.0, 0.275, 1.36), "MAT_RvWoodWhite", 0.004)
    box((0.075, 0.05, 0.030), (-0.05, 0.268, 1.383), "MAT_RvWax", 0.012, (0, 0, 0.2))
    pipe([(-0.076, 0.42, 1.80), (-0.13, 0.42, 1.79), (-0.14, 0.42, 1.84)], 0.009, IRON, 0.02, 7)


def chiringuito_table():
    """Taula rodona de xiringuito amb dos tamborets, got, ampolla i cendrer."""
    B = "MAT_RvPaintSky"
    turn([(0, 0.725), (0.36, 0.725), (0.375, 0.735), (0.375, 0.752), (0.365, 0.757), (0.350, 0.750), (0, 0.750)], "MAT_RvAluminium", segs=36)
    for i in range(3):
        a = tau * i / 3 + 0.5
        c, s = cos(a), sin(a)
        pipe([(0.25 * c, 0.25 * s, 0.728), (0.10 * c, 0.10 * s, 0.50), (0.08 * c, 0.08 * s, 0.32), (0.30 * c, 0.30 * s, 0.012)], 0.013, B, 0.12, 9, 5)
    ring(0.090, 0.008, (0, 0, 0.40), B, a=20, b=6)
    from furn_lib import bottle
    bottle(0.10, 0.10, 0.7515, 0.034, 0.26, "MAT_FnGlassAmber", "MAT_FnSteel")
    for x, y in ((-0.12, -0.06), (0.06, -0.17)):
        turn([(0, 0), (0.028, 0), (0.034, 0.10), (0.0315, 0.10), (0.026, 0.008), (0, 0.008)], "MAT_FnGlassClear", (x, y, 0.7515), segs=16)
    turn([(0, 0), (0.055, 0), (0.062, 0.028), (0.056, 0.030), (0.046, 0.010), (0, 0.009)], "MAT_FnGlaze", (-0.16, 0.13, 0.7515), segs=20)
    for x, y, m, lay in ((-0.62, -0.18, "MAT_RvWoodRed", 0), (0.50, 0.46, "MAT_RvWoodBlue", 1)):
        with group((x, y, 0) if not lay else (x, y, 0.21), (0, 0, 0.4) if not lay else (pi / 2 + 0.32, 0, 0.9)):
            turn([(0, 0.425), (0.165, 0.425), (0.175, 0.435), (0.172, 0.455), (0.15, 0.460), (0, 0.452)], m, segs=26)
            for i in range(4):
                a = tau * i / 4 + pi / 4
                pipe([(0.12 * cos(a), 0.12 * sin(a), 0.428), (0.20 * cos(a), 0.20 * sin(a), 0.010)], 0.012, B, 0, 9)
            ring(0.170, 0.007, (0, 0, 0.16), B, a=24, b=6)
    drop()


# --- El que ha deixat el mar --------------------------------------------------------------------------

def mussel_pile():
    """Pilar de moll tallat, tot cobert de musclos, lapes i algues."""
    rng = random.Random(4)
    H_ = 1.75

    def rad(z, a):
        return (0.15 - 0.012 * z) * (1 + 0.07 * noise.noise(Vector((cos(a) * 1.4, sin(a) * 1.4, z * 1.6)))) * (1 - 0.10 * max(0, 1 - abs(z - 1.15) / 0.3))
    rows = []
    for i in range(16):
        z = H_ * i / 15
        rows.append([(rad(z, a) * cos(a), rad(z, a) * sin(a), z + (0.022 * sin(a * 2 + 1) + 0.010 * sin(a * 5) if i == 15 else 0)) for a in (tau * j / 20 for j in range(20))])
    solid(rows, OLD, 50.0)
    for i in range(205):
        z = H_ * 0.56 * rng.random() ** 1.35 + 0.03
        a = rng.uniform(0, tau)
        r = rad(z, a) - 0.006
        l = rng.uniform(0.048, 0.078)
        n = Vector((cos(a), sin(a), 0))
        t = Vector((-sin(a), cos(a), 0))
        d = (n * rng.uniform(0.35, 1.0) + Vector((0, 0, 1)) * rng.uniform(-0.9, 0.9) + t * rng.uniform(-0.9, 0.9)).normalized()
        w = d.cross(n + t * 0.3).normalized()
        u = w.cross(d)
        c = n * r + Vector((0, 0, z))
        solid([[c + d * l * p + w * l * q * cos(k) + u * l * q * 0.62 * sin(k) for k in (tau * j / 6 for j in range(6))] for p, q in ((-0.10, 0.10), (0.18, 0.27), (0.55, 0.30), (0.88, 0.20), (1.0, 0.05))],
              "MAT_RvPlasticBlack" if i % 5 else "MAT_RvPaintNavy", 60.0)
    for i in range(46):
        z, a = rng.uniform(0.75, 1.35), rng.uniform(0, tau)
        with group((rad(z, a) * cos(a) * 0.99, rad(z, a) * sin(a) * 0.99, z), (0, pi / 2, a)):
            k = rng.uniform(0.008, 0.017)
            turn([(0, 0), (k, 0), (k * 0.45, k * 0.9), (k * 0.25, k * 0.75), (0, k * 0.7)], "MAT_FnSalt", segs=7)
    for i in range(20):
        a, z = rng.uniform(0, tau), rng.uniform(0.35, 1.05)
        n, t = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        l = rng.uniform(0.18, 0.40)
        rows = []
        for j in range(5):
            k = j / 4
            c = n * (rad(z, a) + 0.035 + 0.03 * sin(k * 5 + i)) + t * 0.03 * sin(k * 4 + i) + Vector((0, 0, max(0.006, z - l * k)))
            w = 0.012 * (1 - 0.6 * k)
            rows.append([c - t * w, c + n * 0.003, c + t * w])
        solid(rows, "MAT_Seaweed", 80.0)
    ring(0.155, 0.016, (0, 0, 1.42), ROPE, (0.12, 0.05, 0), 18, 6)
    slim()


def whale_bones():
    """Ossada de balena mig enterrada: crani, mandíbules, vèrtebres i costelles."""
    rng = random.Random(14)

    def spine(t):
        return Vector((0.35 * sin(t * 2.2), 2.4 - 6.4 * (1.35 * t - 0.35 * t * t), 0.62 - 0.57 * t + 0.05 * sin(t * 6)))
    n = 25
    for i in range(n):
        t = i / (n - 1)
        c = spine(t)
        d = (spine(min(1, t + 0.02)) - spine(max(0, t - 0.02))).normalized()
        k = 1.0 - 0.72 * t
        k *= 1 if i else 0.9
        with group(tuple(c), (0, rng.uniform(-0.10, 0.10), -d.x * -1.0 + rng.uniform(-0.06, 0.06))):
            turn([(0, -0.095 * k - 0.022), (0.115 * k, -0.095 * k - 0.022), (0.125 * k, -0.08 * k), (0.095 * k, 0), (0.125 * k, 0.08 * k), (0.115 * k, 0.095 * k + 0.022), (0, 0.095 * k + 0.022)], BONE, (0, 0, 0), (pi / 2, 0, 0), 12, 50)
            if t < 0.85:
                limb([(0, 0, 0.08 * k), (0, -0.05 * k, 0.26 * k), (0, -0.12 * k, 0.44 * k)], [0.045 * k, 0.050 * k, 0.040 * k], BONE, 8, flat=2.0, steps=2)
                for s in (-1, 1):
                    limb([(s * 0.08 * k, 0, 0.0), (s * 0.24 * k, -0.02, 0.01), (s * 0.40 * k, -0.05 * k, -0.02)], [0.030 * k, 0.034 * k, 0.026 * k], BONE, 7, flat=1.7, steps=2)
    for i in range(1, 11):
        t = i / (n - 1) + 0.005
        c = spine(t)
        g = sin(pi * (i + 1.2) / 13) ** 0.6
        for s in (-1, 1):
            if (i, s) in ((3, 1), (8, -1)):
                continue
            w, h = 0.98 * g, 0.95 * g
            top = c + Vector((s * 0.13, 0, 0.05))
            end = 0.62 if (i, s) == (6, 1) else 1.0
            pts = [top, c + Vector((s * w * 0.55, -0.05, 0.05 + h * 0.36)), c + Vector((s * w * 0.98, -0.14, h * 0.10)), c + Vector((s * w * 0.95, -0.24, -h * 0.32)), Vector((c.x + s * w * 0.66, c.y - 0.32, -0.10))]
            pts = pts[:4] if end < 1 else pts
            limb(pts, [0.040, 0.044, 0.041, 0.036, 0.028][:len(pts)], BONE, 9, 0.006, 5, flat=1.35, ref=(0, 1, 0))
    # Crani: caixa ampla que s'aprima en un rostre llarg i arquejat.
    y0 = 2.55
    rows = []
    for u, w, h, z in ((0, 0.24, 0.16, 0.58), (0.08, 0.50, 0.28, 0.58), (0.20, 0.62, 0.30, 0.56), (0.32, 0.56, 0.25, 0.60), (0.42, 0.36, 0.17, 0.64), (0.60, 0.26, 0.11, 0.62), (0.80, 0.17, 0.075, 0.50), (0.95, 0.09, 0.05, 0.34), (1.0, 0.04, 0.03, 0.28)):
        rows.append([(0.25 * u * u + w * cos(a) * (1 - 0.18 * max(0, sin(a))), y0 + 2.35 * u, z + h * sin(a) * (0.62 if sin(a) < 0 else 1) - 0.05 * (1 - abs(cos(a))) * (sin(a) > 0)) for a in (tau * j / 22 for j in range(22))])
    solid(rows, BONE, 60.0)
    for s in (-1, 1):
        limb([(s * 0.52, y0 + 0.42, 0.50), (s * 0.70, y0 + 0.62, 0.56), (s * 0.60, y0 + 0.92, 0.60), (s * 0.36, y0 + 0.98, 0.66)], [0.09, 0.075, 0.06, 0.05], BONE, 9, 0.01, 6)
        turn([(0, 0), (0.095, 0), (0.06, 0.012), (0, 0.014)], "MAT_FnShadow", (s * 0.575, y0 + 0.70, 0.66), (0, s * 1.15, 0), 14)
        limb([(s * 0.60, y0 + 0.30, 0.16), (s * 0.98, y0 + 1.0, 0.12), (s * 0.90, y0 + 1.75, 0.13), (s * 0.34 + 0.2, y0 + 2.42, 0.09)], [0.11, 0.095, 0.08, 0.045], BONE, 10, 0.01, 4)
    for k in range(5):
        a = rng.uniform(0, tau)
        limb([(1.25 + 0.2 * k * cos(a), -0.6 + 0.5 * k, 0.02), (1.35 + 0.2 * k * cos(a), -0.52 + 0.5 * k, 0.03), (1.42 + 0.2 * k * cos(a), -0.42 + 0.5 * k, 0.02)], [0.035, 0.022, 0.032], BONE, 8, steps=3)


def jellyfish():
    """Medusa mutant varada: campana esclafada, llavis carnosos i tentacles escampats."""
    rng = random.Random(23)
    rows = []
    for i in range(17):
        t = i / 16
        row = []
        for j in range(48):
            a = tau * j / 48
            lob = 1 + 0.055 * cos(a * 12) * t ** 5 + 0.08 * noise.noise(Vector((cos(a) * 1.3, sin(a) * 1.3, 1)))
            r = 0.62 * sin(t * pi / 2) ** 0.85 * lob
            z = 0.30 * cos(t * pi / 2) ** 0.75 * (1 + 0.25 * noise.noise(Vector((r * cos(a) * 3, r * sin(a) * 3, 5)))) + 0.018 + 0.014 * abs(cos(a * 6)) * t ** 6
            row.append((r * cos(a) if i else 0.004 * cos(a), r * sin(a) * 0.9 if i else 0.004 * sin(a), z))
        rows.append(row)
    rows.append([(x * 0.93, y * 0.93, 0.006) for x, y, z in rows[-1]])
    solid(rows, "MAT_FnGlassWater", 80.0)
    # Òrgans que es veuen a través de la campana.
    for i in range(4):
        a = tau * i / 4 + 0.4
        pts = [(0.17 * cos(a) + 0.10 * cos(b) , 0.16 * sin(a) + 0.09 * sin(b), 0.145 + 0.012 * sin(b * 2)) for b in (a + 0.7 + 5.0 * k / 9 for k in range(10))]
        pipe(pts, 0.026, "MAT_RvFlowerPink", 0.02, 8, 2)
    for i in range(16):
        a = tau * i / 16
        limb([(0.10 * cos(a), 0.09 * sin(a), 0.25), (0.36 * cos(a), 0.32 * sin(a), 0.225), (0.555 * cos(a), 0.50 * sin(a), 0.105)], [0.004, 0.007, 0.004], "MAT_RvFlowerPurple", 5, steps=3)
    for i in range(6):
        a = -pi / 2 + (i - 2.5) * 0.36
        pts, r = [], 0.42
        x, y, d = r * cos(a), r * sin(a), a
        for j in range(8):
            pts.append((x, y, 0.045 + 0.02 * sin(j * 1.9 + i)))
            d += rng.uniform(-0.35, 0.35)
            x, y = x + 0.16 * cos(d), y + 0.16 * sin(d)
        limb(pts, [0.050, 0.058, 0.052, 0.046, 0.040, 0.030, 0.018, 0.006], "MAT_RvFat", 10, 0.022, 24, 1.3, i, 4)
    for i in range(26):
        a = rng.uniform(-pi * 0.95, 0.0) if i % 4 else rng.uniform(0, pi)
        x, y, d = 0.57 * cos(a), 0.51 * sin(a), a + rng.uniform(-0.3, 0.3)
        pts = []
        for j in range(rng.randint(7, 13) if i % 4 else 5):
            pts.append((x, y, 0.009 + 0.004 * (j % 2)))
            d += rng.uniform(-0.65, 0.65)
            x, y = x + 0.10 * cos(d), y + 0.10 * sin(d)
        pipe(pts, 0.0085, "MAT_RvFlowerPurple", 0.05, 6, 2, 0.002)
    for i in range(9):
        a, r = rng.uniform(0, tau), rng.uniform(0.1, 0.42)
        ball(rng.uniform(0.018, 0.034), (r * cos(a), r * sin(a) * 0.9, 0.31 * cos(r / 0.62 * pi / 2) ** 0.75 + 0.012), "MAT_RvFlowerPink", (1, 1, 0.55), 10)
    slim()


def mutant_fish():
    """Peix abissal mutant de 1,7 m, varat de costat: boca oberta, dents, segon ull i espines."""
    rng = random.Random(31)
    S = "MAT_RvLeatherBlack"
    rows = []
    prof = ((0.0, 0.235, 0.17), (0.05, 0.285, 0.21), (0.14, 0.325, 0.235), (0.26, 0.315, 0.235), (0.40, 0.255, 0.20), (0.55, 0.185, 0.15), (0.70, 0.12, 0.10), (0.84, 0.07, 0.06), (0.90, 0.060, 0.045))

    def cen(u):
        return Vector((-0.85 + 1.55 * u, 0.10 * sin(u * 3.0), 0.0))
    for u, h, w in prof:
        c = cen(u)
        row = []
        for j in range(26):
            a = tau * j / 26
            q = Vector((c.x + (0.10 * cos(a) ** 2 if u == 0 else 0), c.y + h * sin(a), w * 0.86 + w * cos(a)))
            q += noise.noise_vector(q * 9) * 0.020
            row.append((q.x, q.y, max(0.0, q.z)))
        rows.append(row)
    # Gola: el primer anell es replega cap endins.
    mouth = [[(x + 0.06, y * 0.80, 0.03 + (z - 0.03) * 0.80) for x, y, z in rows[0]], [(x + 0.22, y * 0.45, 0.08 + (z - 0.08) * 0.45) for x, y, z in rows[0]]]
    solid(list(reversed(mouth)) + rows, S, 80.0)
    solid([[(x + 0.055, y * 0.79, 0.03 + (z - 0.03) * 0.79) for x, y, z in rows[0]], [(x + 0.075, y * 0.7, 0.04 + (z - 0.04) * 0.7) for x, y, z in rows[0]]], "MAT_RvMeat", 60.0)
    lip = [Vector(q) for q in rows[0]]
    limb([q + Vector((-0.005, 0, 0)) for q in lip[:26:2]] + [lip[0]], [0.028] * 14, S, 8, 0.008, 20, steps=2)
    for j in range(26):
        q = lip[j]
        c = Vector((q.x, 0.02, 0.15))
        d = (c - q)
        d.x = 0
        d.normalize()
        if q.z < 0.015:
            continue
        l = rng.uniform(0.045, 0.115)
        limb([q + d * 0.012 + Vector((-0.012, 0, 0)), q + d * l * 0.6 + Vector((-0.035, 0, 0)), q + d * l + Vector((-0.020, 0, 0))], [0.010, 0.007, 0.0015], "MAT_RvIvory", 6, steps=2)

    def surf(u, a):
        for (u0, h0, w0), (u1, h1, w1) in zip(prof, prof[1:]):
            if u <= u1:
                k = (u - u0) / (u1 - u0)
                h, w = h0 + (h1 - h0) * k, w0 + (w1 - w0) * k
                c = cen(u)
                return Vector((c.x, c.y + h * sin(a), w * 0.86 + w * cos(a)))
        return cen(1)
    for u, a, r in ((0.13, 0.62, 0.050), (0.20, 0.20, 0.028), (0.10, 0.10, 0.020)):
        q = surf(u, a)
        n = Vector((0, sin(a), cos(a)))
        ball(r, q - n * r * 0.45, "MAT_RvGlassMilk", segs=14)
        ball(r * 0.52, q + n * r * 0.16, "MAT_FnShadow", (1, 1, 1), 10)
        ang = -a
        ring(r * 1.02, r * 0.26, tuple(q - n * r * 0.10), S, (ang, 0, 0), 16, 7)
    # Aletes esquinçades amb radis.
    def fin(u0, u1, a, l, lean, m=7):
        base = [surf(u0 + (u1 - u0) * i / m, a) for i in range(m + 1)]
        n = Vector((0, sin(a), max(0.05, cos(a)))).normalized()
        tips = [b + n * l * (0.55 + 0.45 * sin(pi * (i + 1) / (m + 2))) * rng.uniform(0.75, 1.05) + Vector((lean, 0, 0)) for i, b in enumerate(base)]
        for t in tips:
            t.z = max(0.012, t.z)
        for i in range(m):
            a_, b_, c_, d_ = base[i] - n * 0.02, base[i + 1] - n * 0.02, tips[i + 1], tips[i]
            mid = (c_ + d_) / 2 * 0.80 + (a_ + b_) / 2 * 0.20
            solid([[p + Vector((0, 0, e)) for p in (a_, b_, c_, mid, d_)] for e in (-0.002, 0.002)], "MAT_RvPaintMaroon", 30.0)
        for b, t in zip(base, tips):
            limb([b - n * 0.02, (b + t) / 2, t + (t - b) * 0.08], [0.009, 0.007, 0.002], S, 6, steps=2)
    fin(0.24, 0.66, pi / 2 - 0.05, 0.26, 0.10, 9)
    fin(0.42, 0.70, -pi / 2 + 0.05, 0.17, 0.10, 6)
    fin(0.30, 0.40, 0.15 - pi / 2 * 0.5, 0.24, 0.16, 4)
    base = cen(0.90) + Vector((0, 0, 0.04))
    tips = [base + Vector((0.30 + 0.10 * abs(k) / 4, 0.085 * k, -0.02 + 0.006 * abs(k))) for k in range(-4, 5)]
    for p, q in zip(tips, tips[1:]):
        solid([[v + Vector((0, 0, e)) for v in (base, p, (p + q) / 2 * 0.88 + base * 0.12, q)] for e in (-0.002, 0.003)], "MAT_RvPaintMaroon", 30.0)
    for p in tips:
        limb([base, base.lerp(p, 0.5), p + (p - base) * 0.10], [0.012, 0.008, 0.002], S, 6, steps=2)
    # Esquer lluminós al front.
    q = surf(0.10, 1.35)
    limb([q - Vector((0, 0.03, 0)), q + Vector((-0.06, 0.12, 0.05)), q + Vector((-0.24, 0.16, -0.02)), q + Vector((-0.38, 0.06, -0.10))], [0.014, 0.009, 0.007, 0.006], S, 7)
    e = q + Vector((-0.40, 0.045, -0.115))
    turn([(0, -0.035), (0.020, -0.025), (0.028, 0), (0.018, 0.026), (0, 0.034)], "MAT_RvToxic", tuple(e), segs=12)
    drop()


def seashells():
    """Grapat de petxines: cargol gran, petxines de pelegrí, navalles, estrella i eriçó."""
    rng = random.Random(7)

    def conch(l, mat):
        rows = []
        n = 60
        for i in range(n + 1):
            t = i / n
            a = t * tau * 4.2
            k = l * 0.95 ** ((1 - t) * 38)
            c = Vector((0.24 * k * cos(a), 0.24 * k * sin(a), l * 0.92 - 0.78 * k))
            d = Vector((cos(a), sin(a), 0))
            r = 0.27 * k * (1 + 0.10 * abs(sin(a * 2.5)))
            rows.append([c + d * r * cos(q) + Vector((0, 0, 1)) * r * 1.25 * sin(q) for q in (tau * j / 9 for j in range(9))])
        solid(rows, mat, 70.0)
    with group((-0.06, 0.03, 0.046), (1.45, 0.3, 0.5)):
        conch(0.125, "MAT_RvIvory")
    with group((0.13, 0.10, 0.022), (1.5, 0, 2.2)):
        conch(0.060, "MAT_RvPlasticPink")
    with group((0.02, -0.13, 0.018), (1.5, 0, -1.2)):
        conch(0.048, "MAT_FnTerracotta")

    def scallop(r, mat):
        def f(u, v):
            a = (u - 0.5) * 2.5
            k = r * v * (1 + 0.035 * cos(a * 16) * v)
            return Vector((k * sin(a), k * cos(a) - r * 0.5, 0.30 * r * sin(pi * min(1, v * 0.80 + 0.06)) * cos(a * 0.62) + 0.030 * r * cos(a * 16) * v + 0.002))
        sheet(f, 36, 8, 0.0025, mat, 50.0)
        box((r * 0.62, r * 0.14, 0.004), (0, -r * 0.47, 0.006), mat, 0.0015)
    for x, y, r, a, m in ((0.11, -0.05, 0.052, 0.6, "MAT_FnTerracotta"), (-0.15, -0.07, 0.042, -0.8, "MAT_RvIvory"), (-0.03, 0.15, 0.034, 2.0, "MAT_RvPlasticPink")):
        with group((x, y, 0.0), (0, 0, a)):
            scallop(r, m)
    for x, y, a in ((0.02, 0.03, 0.3), (0.05, -0.20, 1.3)):
        with group((x, y, 0.002), (0, 0, a)):
            sheet(lambda u, v: Vector(((v - 0.5) * 0.115 + 0.004 * sin(u * pi), 0.017 * (u - 0.5), 0.008 * sin(pi * u))), 6, 10, 0.0018, "MAT_FnFishDry", 60.0)
    for i in range(5):
        a = tau * i / 5 + 0.2
        limb([(0.21, -0.14, 0.012), (0.21 + 0.025 * cos(a), -0.14 + 0.025 * sin(a), 0.012), (0.21 + 0.062 * cos(a + 0.12), -0.14 + 0.062 * sin(a + 0.12), 0.007)], [0.015, 0.012, 0.004], "MAT_RvPaintOrange", 9, 0.002, 60, 1.0, i, 3)
    turn([(0, 0.0), (0.020, 0.0), (0.034, 0.010), (0.038, 0.020), (0.030, 0.034), (0.012, 0.041), (0.006, 0.040), (0, 0.036)], "MAT_RvFlowerPurple", (-0.20, 0.08, 0), segs=20, smooth=2)
    for i in range(10):
        for z, r in ((0.010, 0.034), (0.020, 0.0385), (0.030, 0.0335)):
            a = tau * i / 10
            ball(0.0018, (-0.20 + r * cos(a), 0.08 + r * sin(a), z), "MAT_RvIvory", segs=6)
    _ = rng


def drift_root():
    """Soca de deriva amb les arrels enlaire, polida pel mar."""
    rng = random.Random(19)
    W = "MAT_DriftWood"
    limb([(0.95, 0.30, 0.16), (0.55, 0.18, 0.20), (0.15, 0.02, 0.30), (-0.20, -0.05, 0.42), (-0.42, -0.06, 0.52)], [0.09, 0.15, 0.17, 0.21, 0.16], W, 18, 0.045, 4, steps=5)
    limb([(0.50, 0.16, 0.25), (0.62, -0.10, 0.42), (0.90, -0.28, 0.56), (1.02, -0.32, 0.74)], [0.07, 0.055, 0.04, 0.014], W, 10, 0.02, 7)
    c = Vector((-0.38, -0.06, 0.50))
    for i in range(13):
        a = tau * i / 13 + rng.uniform(-0.15, 0.15)
        l = rng.uniform(0.42, 0.85)
        d = Vector((-rng.uniform(0.15, 0.55), cos(a), sin(a))).normalized()
        w = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-1, 1))) * 0.13
        pts = [c - d * 0.02, c + d * l * 0.35, c + d * l * 0.68 + w * 0.5, c + d * l + w * 1.4]
        for q in pts:
            q.z = max(0.03, q.z)
        r = rng.uniform(0.045, 0.075)
        limb(pts, [r * 1.25, r, r * 0.55, 0.007], W, 9, 0.014, 9, seed=i)
        if i % 2:
            e = pts[2]
            f = [e, e + (pts[3] - e) * 0.4 + Vector((0.05, -w.y, 0.07)), e + (pts[3] - e) * 0.7 + Vector((0.10, -w.y * 2, 0.13))]
            for q in f:
                q.z = max(0.02, q.z)
            limb(f, [r * 0.45, r * 0.30, 0.005], W, 7, steps=3)
    drop(0.02)


def message_bottle():
    """Ampolla tapada amb un paper enrotllat a dins, ajaguda."""
    with group((0, 0, 0.041), (0, pi / 2 - 0.0, 0.35)):
        turn([(0, -0.125), (0.034, -0.128), (0.040, -0.118), (0.040, 0.035), (0.034, 0.062), (0.017, 0.088), (0.0145, 0.135), (0.017, 0.137), (0.017, 0.148), (0.012, 0.150), (0, 0.150)], "MAT_RvGlassPane", segs=26)
        turn([(0, 0.128), (0.0105, 0.128), (0.0125, 0.168), (0.011, 0.172), (0, 0.172)], "MAT_FnCork", segs=14)
        pts = []
        rows = []
        for e in (-0.085, 0.075):
            o, q = [], []
            for i in range(30):
                a = tau * 2.2 * i / 29
                r = 0.007 + 0.0065 * i / 29
                o.append((0.020 + r * cos(a), r * sin(a), e))
                q.append((0.020 + (r - 0.0010) * cos(a), (r - 0.0010) * sin(a), e))
            rows.append(o + q[::-1])
        solid(rows, "MAT_FnPaperOld", 60.0)
        ring(0.0140, 0.0016, (0.020, 0, -0.005), "MAT_RvRope", a=16, b=5)
        _ = pts
    pipe([(0.018 * cos(a) * 1.0 + 0.0, 0, 0) for a in (0, 0.01)], 0.0001, "MAT_FnCork", 0, 3) if False else None
    drop()


def sea_chest():
    """Cofre de mariner de tapa bombada, mig obert, amb nanses de corda."""
    W, w, d, h = "MAT_FnWalnut", 0.86, 0.48, 0.36
    for i in range(3):
        z = 0.05 + (h - 0.05) * (i + 0.5) / 3
        for s in (-1, 1):
            box((w, 0.022, (h - 0.05) / 3 - 0.004), (0, s * (d / 2 - 0.011), z), W, 0.003)
            box((0.022, d - 0.046, (h - 0.05) / 3 - 0.004), (s * (w / 2 - 0.012), 0, z), W, 0.003)
    box((w - 0.02, d - 0.02, 0.022), (0, 0, 0.055), W, 0.003)
    for s in (-1, 1):
        box((0.10, d + 0.02, 0.045), (s * 0.32, 0, 0.0225), OLD, 0.008)

    def band(x, bw=0.045):
        for s in (-1, 1):
            box((bw, 0.005, h - 0.05), (x, s * (d / 2 + 0.0015), (h + 0.055) / 2), IRON, 0.0015)
            for z in (0.10, 0.20, 0.31):
                ball(0.008, (x, s * (d / 2 + 0.004), z), BRASS, (1, 0.7, 1), 8)
    for x in (-0.30, 0.30):
        band(x)
    for s in (-1, 1):
        for sy in (-1, 1):
            box((0.05, 0.006, h - 0.055), (s * (w / 2 - 0.026), sy * (d / 2 + 0.0015), (h + 0.055) / 2), IRON, 0.0015)
            box((0.006, 0.05, h - 0.055), (s * (w / 2 + 0.0015), sy * (d / 2 - 0.024), (h + 0.055) / 2), IRON, 0.0015)
            box((0.022, 0.045, 0.05), (s * (w / 2 + 0.010), sy * 0.09, 0.24), W, 0.005)
        rope([(s * (w / 2 + 0.010), -0.12, 0.235), (s * (w / 2 + 0.035), -0.09, 0.215), (s * (w / 2 + 0.050), 0, 0.15), (s * (w / 2 + 0.035), 0.09, 0.215), (s * (w / 2 + 0.010), 0.12, 0.235)], 0.012)
    box((0.11, 0.008, 0.13), (0, -d / 2 - 0.003, 0.28), BRASS, 0.003)
    cyl(0.009, 0.006, (0, -d / 2 - 0.008, 0.27), "MAT_FnShadow", (pi / 2, 0, 0), 10)
    # Tapa.
    with group((0, d / 2 - 0.005, h + 0.004), (-0.62, 0, 0)):
        r = d / 2
        n = 9
        for i in range(n):
            a = pi * (i + 0.5) / n
            y, z = -r + 0.005 + (r - 0.012) * cos(a), 0.012 + 0.165 * sin(a)
            tang = (-(r) * sin(a), 0.165 * cos(a))
            from math import atan2, hypot
            box((w + 0.012, hypot(*tang) * pi / n - 0.002, 0.020), (0, y, z), W, 0.003, (atan2(tang[1], tang[0]), 0, 0))
        for s in (-1, 1):
            pts = [(-r + 0.005 + (r - 0.024) * cos(a), 0.004 + 0.152 * sin(a)) for a in (pi * i / 14 for i in range(15))]
            solid([[(s * (w / 2 - 0.022) + e, y, z) for y, z in pts] for e in (-0.009, 0.009)], W, 30.0)
        for x in (-0.30, 0.30):
            arc = [((-r + 0.005 + (r + 0.0035) * cos(a)), 0.012 + 0.1795 * sin(a)) for a in (pi * i / 14 for i in range(15))]
            inn = [((-r + 0.005 + (r - 0.004) * cos(a)), 0.012 + 0.172 * sin(a)) for a in (pi * i / 14 for i in range(14, -1, -1))]
            solid([[(x + e, y, z) for y, z in arc + inn] for e in (-0.0225, 0.0225)], IRON, 35.0)
        box((0.06, 0.010, 0.10), (0, -2 * r + 0.004, -0.012), BRASS, 0.003)
    # A dins: manta, mapa enrotllat i sextant de butxaca.
    from furn_lib import cushion
    cushion((w - 0.09, d - 0.09, 0.14), (0, 0, 0.14), "MAT_FnBlanket", 0.25, r=0.04, wrinkle=0.014, seed=4)
    limb([(-0.30, -0.08, 0.245), (0.0, -0.02, 0.250), (0.28, 0.06, 0.250)], [0.024, 0.023, 0.024], "MAT_FnPaperOld", 12)
    turn([(0, 0), (0.050, 0), (0.054, 0.006), (0.054, 0.026), (0.048, 0.030), (0.045, 0.026), (0, 0.026)], BRASS, (0.16, -0.10, 0.222), segs=22)


ASSETS = {
    "RV_PierSection": (pier_section, "Tram de passera de fusta de 3 m (al llarg de Z, coberta a 1,10 m)", "terra", ["port", "platja", "llac", "moll"]),
    "RV_PierEnd": (pier_end, "Final de passera amb escala de bany i amarra", "terra", ["port", "platja", "llac", "moll"]),
    "RV_ShipHelm": (helm_post, "Roda de timó en pedestal de fusta i llautó", "terra", ["port", "vaixell", "museu", "mansió"]),
    "RV_FishCleaningTable": (fish_table, "Taula de netejar peix amb pica, peixos i galleda", "terra", ["port", "mercat", "pesca"]),
    "RV_HarborScale": (scale, "Bàscula de plataforma amb pes corredor", "terra", ["port", "mercat", "fàbrica", "magatzem"]),
    "RV_Capstan": (capstan, "Cabrestant de varada amb barres i cable", "terra", ["port", "platja", "drassana"]),
    "RV_QuayCrane": (crane, "Grua de moll petita de fosa amb ganxo", "terra", ["port", "moll", "fàbrica"]),
    "RV_BoatTrolley": (launch_trolley, "Carro de varada de quatre rodes amb bressols", "terra", ["port", "platja", "drassana"]),
    "RV_FishermanHut": (fisher_hut, "Caseta de pescador amb porta mig oberta, buida per dins", "terra", ["port", "platja", "pesca", "caseta"]),
    "RV_BeachHutBlue": (beach_hut("MAT_RvWoodBlue", False), "Barraca de bany ratllada blava, tancada", "terra", ["platja", "caseta"]),
    "RV_BeachHutRed": (beach_hut("MAT_RvWoodRed", True), "Barraca de bany ratllada vermella, oberta, amb banc i tovallola", "terra", ["platja", "caseta"]),
    "RV_LifeguardTower": (lifeguard_tower, "Cadira alta de socorrista amb tendal i salvavides", "terra", ["platja", "piscina"]),
    "RV_SunLounger": (sun_lounger, "Gandula de fusta amb rodes i tovallola", "terra", ["platja", "piscina", "hotel", "jardí"]),
    "RV_DeckChairBlue": (deck_chair("MAT_RvCanvasBlue"), "Hamaca plegable de lona blava", "terra", ["platja", "piscina", "vaixell", "jardí"]),
    "RV_DeckChairRed": (deck_chair("MAT_RvCanvasRed"), "Hamaca plegable de lona vermella", "terra", ["platja", "piscina", "vaixell", "jardí"]),
    "RV_BeachUmbrella": (beach_umbrella("MAT_RvCanvasOrange"), "Ombrel·la de platja inclinada en un munt de sorra", "terra", ["platja", "piscina"]),
    "RV_StrawParasol": (straw_parasol, "Para-sol de palla amb prestatge rodó", "terra", ["platja", "xiringuito", "hotel"]),
    "RV_BeachShower": (beach_shower, "Dutxa de platja amb plataforma i carxofa de coure", "terra", ["platja", "piscina", "campament"]),
    "RV_ChiringuitoTable": (chiringuito_table, "Taula de xiringuito amb ampolla i dos tamborets", "terra", ["platja", "xiringuito", "bar"]),
    "RV_MusselPile": (mussel_pile, "Pilar de moll cobert de musclos i algues", "terra", ["port", "platja", "mar"]),
    "RV_WhaleSkeleton": (whale_bones, "Ossada de balena mig enterrada (9 m)", "terra", ["platja", "museu", "natura"]),
    "RV_MutantJellyfish": (jellyfish, "Medusa mutant varada amb tentacles", "terra", ["platja", "mar", "mutant"]),
    "RV_MutantFish": (mutant_fish, "Peix abissal mutant varat, amb esquer lluminós", "terra", ["platja", "mar", "mutant"]),
    "RV_Seashells": (seashells, "Petxines, cargols, estrella i eriçó", "sobretaula", ["platja", "decoració"]),
    "RV_DriftwoodRoot": (drift_root, "Soca de deriva amb les arrels enlaire", "terra", ["platja", "natura", "llac"]),
    "RV_MessageBottle": (message_bottle, "Ampolla amb un paper enrotllat a dins", "sobretaula", ["platja", "decoració"]),
    "RV_SeaChest": (sea_chest, "Cofre de mariner mig obert amb manta i mapa", "terra", ["port", "vaixell", "mansió", "platja"]),
}
_ = (Hull, chain)
