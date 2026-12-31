"""Cotxes de la reserva (segona part): cupè, berlina oficial, taxi, patrulla, descapotable."""
from math import pi, radians, sin

from mathutils import Vector, noise

import mansion_builder_lib as L
from furn_lib import P, add, ball, bar, box, cushion, group, pipe, sheet
from pilot_car import loft
from res_cotxes import mouth, quad, tail_lamp
from res_cotxes_fit_lib import (AMBER, CHROME, DARK, GLASS, INK, IRON, LENS, RUBBER, SEAT, STEEL, TAIL, WHITE, Car, boolean,
                            bead, grow, made, prism, rounded, sweep, turn, underbody)

FAMILY = "vehicles"
BRASS = "MAT_FnBrass"


# --- Cupè esportiu dels setanta -----------------------------------------------

def coupe():
    c = Car(
        "MAT_RvCarOrange", axles=(1.30, -1.18), wheel=0.300, arch=0.352, floor=0.25,
        width=[(-2.08, 0.72), (-1.95, 0.78), (-1.3, 0.85), (-0.5, 0.80), (0.3, 0.79), (1.25, 0.82), (1.9, 0.76), (2.14, 0.66)],
        deck=[(-2.08, 0.80), (-1.95, 0.865), (-1.25, 0.90), (-0.5, 0.825), (0.4, 0.815), (1.2, 0.80), (1.8, 0.71), (2.05, 0.63), (2.14, 0.56)],
        sill=[(-2.08, 0.40), (-1.75, 0.28), (-0.8, 0.195), (0.9, 0.195), (1.75, 0.25), (2.14, 0.34)],
        waist=[(-2.08, 0.62), (-1.2, 0.60), (0, 0.54), (1.2, 0.56), (2.14, 0.47)],
        upper=[(-2.08, 4.0), (-1.2, 3.0), (0, 3.6), (1.3, 3.0), (2.14, 3.6)], lower=[(0, 3.2)], tuck=0.10, tumble=0.05, crease=0.012,
        nose=(0.13, -0.18), tail=(0.05, 0.14),
        cab=dict(rows=[(0.74, 0.62, -1.78, 0.735), (0.87, 0.40, -1.52, 0.690), (1.04, 0.08, -1.13, 0.615), (1.18, -0.22, -0.78, 0.550)],
                 glass=(0.885, 1.155), n=5.0, bow=0.07, dome=0.06, crown=0.03))
    side = [[(0.205, 0.885), (-0.34, 1.15), (-0.56, 1.155), (-0.56, 0.885)], [(-0.64, 0.895), (-0.64, 1.15), (-0.72, 1.145), (-0.95, 1.02), (-1.10, 0.93)]]
    c.carve(side, c.screen(0.10), c.screen(0.12, 0.03, 0.01), 0.035)
    door = [(0.42, 0.27), (0.40, 0.81), (0.24, 0.87), (-0.31, 1.185), (-0.60, 1.19), (-0.60, 0.80), (-0.48, 0.27)]
    for s in "LR":
        c.groove(s, door)
        for i in range(3):  # ganyes darrere la roda del davant
            boolean(c.shell, prism([(0.80 - i * 0.06, 0.50), (0.835 - i * 0.06, 0.50), (0.80 - i * 0.06, 0.64), (0.765 - i * 0.06, 0.64)], "x", *sorted(((-1 if s == "L" else 1) * 0.72, (-1 if s == "L" else 1) * 1.0))))
        c.line(s, [(0.86, 0.265), (-0.74, 0.265)], 0.05, 0.010, "MAT_RvPlasticBlack")
        c.mirror(0.30, 0.86, s, c.paint)
        c.handle(-0.45, 0.76, "flap", CHROME, s)
    hood = [(-0.60, 0.56), (0.60, 0.56), (0.50, 1.82), (-0.50, 1.82)]
    c.groove("T", hood, r=0.05)
    c.groove("T", [(-0.62, -1.98), (0.62, -1.98), (0.60, -1.60), (-0.60, -1.60)], r=0.04)
    # Franges esportives i presa d'aire del capó.
    for s in (-1, 1):
        for a, b in ((0.70, 1.21), (1.24, 1.78)):
            c.patch("T", [(s * 0.10, a), (s * 0.27, a), (s * 0.25, b), (s * 0.09, b)], 0.0016, 0.004, "MAT_RvPlasticBlack", 0, 4, 8)
        rings = []
        for t, h, w in ((0.0, 0.002, 0.10), (0.25, 0.018, 0.10), (0.7, 0.036, 0.095), (1.0, 0.040, 0.09)):
            y = 0.86 + 0.30 * t
            z = c.on("T", s * 0.40, y)[0].z
            rings.append([(s * 0.40 + w * u * 0.6, y, z + h * v - 0.006) for u, v in ((-1, 0), (-0.9, 1), (0.9, 1), (1, 0))])
        o = add(loft(rings, "Presa", c.paint))
        L._shade(o, 35)
        box((0.095, 0.006, 0.026), (s * 0.40, 1.1615, c.on("T", s * 0.40, 1.16)[0].z + 0.014), DARK, 0.002)
    mouth(c, rounded(quad(-0.60, 0.60, 0.435, 0.565), 0.05), 0.08)
    for i in range(4):
        c.line("F", [(-0.32, 0.460 + i * 0.027), (0.32, 0.460 + i * 0.027)], 0.007, 0.012, STEEL, lift=-0.03)
    c.line("F", rounded(quad(-0.608, 0.608, 0.427, 0.573), 0.055), 0.013, 0.009, CHROME, True)
    for s in (-1, 1):
        c.headlamp(s * 0.500, 0.500, 0.056, -0.020, back=0.06)
        c.headlamp(s * 0.375, 0.500, 0.056, -0.020, back=0.06)
        c.patch("F", quad(s * 0.47 - 0.08, s * 0.47 + 0.08, 0.355, 0.385), 0.010, 0.03, AMBER, 0.01, 3, 2)
        for u in (0.40, 0.55):
            c.headlamp(s * u, 0.69, 0.052, 0.010, TAIL, back=0.06, side="B")
        c.headlamp(s * 0.255, 0.69, 0.042, 0.008, AMBER, back=0.06, side="B")
        pipe([(s * 0.42, -1.6, 0.27), (s * 0.42, -2.04, 0.262)], 0.026, CHROME, 0, 12, 1)
        pipe([(s * 0.35, -1.6, 0.27), (s * 0.35, -2.04, 0.262)], 0.026, CHROME, 0, 12, 1)
    # Aleró: llavi continu a la cua.
    lip = [c.on("T", x, -1.99 + 0.05 * (x / 0.7) ** 2)[0] for x in [-0.70 + 0.14 * i for i in range(11)]]
    o = add(loft([[p + Vector((0, 0.09, -0.004)), p + Vector((0, 0.02, 0.030)), p + Vector((0, -0.055, 0.062)), p + Vector((0, -0.062, 0.050)), p + Vector((0, -0.03, -0.01))] for p in lip], "Alero", c.paint))
    L._shade(o, 35)
    c.lips(0.02, 0.012)
    c.glaze((), RUBBER, 0.016, 0.035)
    for x in (-1, 1):
        for front in (True, False):  # defenses partides
            s = 1 if front else -1
            pts = [c.on("F" if front else "B", x * u, 0.385 if front else 0.50) for u in (0.20, 0.34, 0.48, 0.60)]
            add(sweep([p + n * 0.035 for p, n in pts], [n for _p, n in pts], bead(0.075, 0.035, 0.012), CHROME))
            bar(pts[1][0] - pts[1][1] * 0.03, pts[1][0] + pts[1][1] * 0.03, 0.03, 0.03, IRON)
    c.plate(True, 0.375, "MU·6604·C", y=2.20, w=0.36)
    c.plate(False, 0.55, "MU·6604·C", lift=0.012, mount=False)
    for i in range(5):  # persiana de la lluneta
        z = 0.95 + i * 0.045
        a = [c.on("B", x, z) for x in (-0.44 + 0.02 * i, 0, 0.44 - 0.02 * i)]
        o = add(loft([[p + Vector((0, -0.004, 0)), p + Vector((0, -0.055, 0.004)), p + Vector((0, -0.055, 0.010)), p + Vector((0, -0.004, 0.008))] for p, _n in a], "Lama", "MAT_RvPlasticBlack"))
        L._shade(o, 30)
    c.wipers(2, 0.42)
    c.cabin_fit(0.26, seat_y=-0.36, rear=None, seat="MAT_RvLeatherBlack", rests=True)
    underbody(c)
    c.wheels("alloy", wide=0.098, rim=STEEL)
    c.finish()


# --- Berlina oficial negra ----------------------------------------------------

def limo():
    """Berlina de respecte dels anys quaranta, amb aletes separades, estreps i llautó."""
    c = Car(
        "MAT_RvCarBlack", axles=(1.72, -1.58), wheel=0.375, arch=0.425, floor=0.46,
        width=[(-2.55, 0.46), (-2.35, 0.60), (-1.8, 0.73), (-0.9, 0.785), (0.3, 0.775), (0.85, 0.70), (1.4, 0.54), (2.1, 0.41), (2.30, 0.33)],
        deck=[(-2.55, 0.80), (-2.40, 0.98), (-2.05, 1.12), (-1.5, 1.18), (0.4, 1.17), (0.9, 1.15), (1.9, 1.10), (2.18, 1.06), (2.30, 0.98)],
        sill=[(-2.55, 0.52), (-2.1, 0.44), (-1.0, 0.36), (1.0, 0.36), (1.9, 0.42), (2.30, 0.48)],
        waist=[(-2.55, 0.66), (-1.5, 0.84), (0, 0.86), (1.5, 0.80), (2.30, 0.74)],
        upper=[(-2.55, 2.5), (-1.2, 3.4), (0.5, 3.6), (1.3, 2.7), (2.30, 2.4)], lower=[(0, 3.6), (2.3, 3.0)], tuck=0.05, tumble=0.03, crease=0.006,
        nose=(0.06, -0.06), tail=(0.12, 0.10),
        fenders=[
            [(0.62, 0.735, 0.13, 0.34, 0.42), (0.95, 0.735, 0.165, 0.34, 0.60), (1.30, 0.735, 0.190, 0.36, 0.86), (1.70, 0.735, 0.198, 0.40, 0.965), (2.10, 0.730, 0.190, 0.42, 0.90), (2.42, 0.715, 0.160, 0.44, 0.76), (2.55, 0.700, 0.085, 0.49, 0.65)],
            [(-2.66, 0.700, 0.085, 0.46, 0.62), (-2.45, 0.720, 0.165, 0.42, 0.78), (-2.05, 0.740, 0.195, 0.40, 0.925), (-1.60, 0.745, 0.205, 0.38, 0.975), (-1.15, 0.745, 0.190, 0.36, 0.86), (-0.80, 0.740, 0.165, 0.34, 0.60), (-0.52, 0.735, 0.13, 0.34, 0.42)]],
        cab=dict(rows=[(1.09, 0.72, -1.92, 0.705), (1.22, 0.63, -1.80, 0.690), (1.42, 0.50, -1.60, 0.655), (1.60, 0.33, -1.36, 0.600)],
                 glass=(1.225, 1.565), n=4.2, bow=0.06, dome=0.115, crown=0.055))
    sides = [[(0.40, 1.225), (0.15, 1.555), (-0.14, 1.565), (-0.14, 1.225)], [(-0.28, 1.225), (-0.28, 1.565), (-0.82, 1.560), (-0.95, 1.225)], [(-1.06, 1.235), (-0.95, 1.545), (-1.16, 1.525), (-1.36, 1.250)]]
    c.carve(sides, c.screen(0.12), [(-0.44, 1.27), (0.44, 1.27), (0.40, 1.53), (-0.40, 1.53)], 0.06)
    front_d = [(0.62, 0.42), (0.62, 1.15), (0.43, 1.215), (0.17, 1.60), (-0.20, 1.61), (-0.20, 0.42)]
    rear_d = [(-0.215, 0.42), (-0.215, 1.61), (-0.86, 1.60), (-1.02, 1.22), (-1.02, 1.02), (-0.80, 0.72), (-0.70, 0.42)]
    for s in "LR":
        c.groove(s, front_d, r=0.06)
        c.groove(s, rear_d, r=0.06)
        k = -1 if s == "L" else 1
        # Estrep amb goma i cantell de llautó.
        cushion((0.24, 1.42, 0.05), (k * 0.80, 0.06, 0.365), c.paint, 0, r=0.018, wrinkle=0, n=6)
        for i in range(5):
            box((0.012, 1.30, 0.010), (k * (0.74 + i * 0.034), 0.06, 0.392), RUBBER, 0.003, segs=1)
        bar((k * 0.921, -0.64, 0.368), (k * 0.921, 0.76, 0.368), 0.010, 0.026, BRASS, 0.004)
        c.line(s, [(1.95, 1.050), (0.6, 1.095), (-0.6, 1.09), (-1.75, 1.03)], 0.016, 0.009, BRASS)
        for i in range(3):  # reixes del capó
            boolean(c.shell, prism(rounded(quad(0.95, 1.42, 1.018 - i * 0.034, 1.032 - i * 0.034), 0.006), "x", *sorted((k * (c.on(s, 1.42, 1.0)[0].x * k - 0.03), k * 0.9))))
        c.handle(-0.08, 1.115, "lever", CHROME, s)
        c.handle(-0.33, 1.115, "lever", CHROME, s)
        # Fars en torpede damunt de les aletes.
        x, y = k * 0.60, 2.16
        z = c.on("T", x, y)[0].z + 0.13
        turn([(0, -0.26), (0.030, -0.245), (0.075, -0.17), (0.108, -0.06), (0.120, 0.03), (0.121, 0.055)], c.paint, (x, y, z), (-pi / 2, 0, 0), 26, 60)
        turn([(0.112, 0.045), (0.127, 0.045), (0.131, 0.060), (0.126, 0.075), (0.112, 0.078), (0.108, 0.064)], BRASS, (x, y, z), (-pi / 2, 0, 0), 26)
        turn([(0, 0.040), (0.112, 0.040), (0.112, 0.066), (0.08, 0.080), (0, 0.088)], LENS, (x, y, z), (-pi / 2, 0, 0), 24, 60)
        pipe([(x, y - 0.05, z - 0.10), (x, y - 0.05, z - 0.19)], 0.026, CHROME, 0, 12, 1, 0.045)
        for yy, mat, face in ((2.40, AMBER, 1), (-2.42, TAIL, -1)):
            p = c.on("T", k * 0.735, yy)[0]
            turn([(0, -0.10), (0.018, -0.07), (0.030, -0.01), (0.031, 0.02)], CHROME, (p.x, p.y, p.z + 0.018), (-face * pi / 2, 0, 0), 16, 60)
            turn([(0, 0.0), (0.028, 0.0), (0.029, 0.021), (0.018, 0.036), (0, 0.040)], mat, (p.x, p.y, p.z + 0.018), (-face * pi / 2, 0, 0), 14, 60)
        # Banderí oficial a cada aleta.
        p = c.on("T", k * 0.80, 2.22)[0]
        pipe([(p.x, p.y, p.z - 0.01), (p.x, p.y, p.z + 0.40)], 0.005, CHROME, 0, 8, 1)
        ball(0.011, (p.x, p.y, p.z + 0.405), BRASS, segs=8)
        sheet(lambda u, v, p=p: (p.x + 0.012 * sin(u * 7 + p.x), p.y - 0.004 - 0.23 * u + 0.05 * v * u, p.z + 0.25 + 0.13 * v * (1 - 0.35 * u) - 0.07 * u * u), 8, 3, 0.0025, "MAT_FnVelvetRed" if k < 0 else "MAT_FnVelvetGold")
    # Capó de dues fulles amb frontissa, mascaró i graella de cascada.
    c.line("T", [(0, 0.80), (0, 2.12)], 0.022, 0.010, BRASS)
    for k in (-1, 1):
        c.groove("T", [(k * 0.60, 0.86), (0, 0.86)], closed=False)
    nose = [(-0.22, 0.56), (0.22, 0.56), (0.26, 0.92), (0.17, 1.035), (-0.17, 1.035), (-0.26, 0.92)]
    mouth(c, rounded(nose, 0.06), 0.07)
    c.line("F", rounded(grow(nose, 0.008), 0.07), 0.034, 0.024, BRASS, True)
    for i in range(-5, 6):
        x = i * 0.040
        top = 1.030 - 0.10 * max(0, abs(x) - 0.15) / 0.06 * 0.9
        a, b = c.on("F", x, 0.57)[0], c.on("F", x * 0.95, top)[0]
        m = c.on("F", x, 0.80)[0]
        pipe([a + Vector((0, 0.002, 0)), m + Vector((0, 0.008, 0)), b + Vector((0, 0.002, 0))], 0.0095, CHROME if i else BRASS, 0.2, 8, 3)
    p = c.on("T", 0, 2.12)[0]
    # Mascaró: ala art déco.
    turn([(0, 0), (0.028, 0), (0.022, 0.012), (0.010, 0.022), (0, 0.024)], BRASS, p, segs=16)
    for k in (-1, 0, 1):
        o = add(loft([[Vector((k * (0.004 + 0.030 * t) + w, p.y + 0.03 - 0.17 * t, p.z + 0.018 + h)) for w, h in ((-0.004, 0), (0.004, 0), (0.003, 0.012 + 0.055 * t * (1 if k == 0 else 0.7)), (-0.003, 0.012 + 0.055 * t * (1 if k == 0 else 0.7)))] for t in (0, 0.35, 0.7, 1.0)], "Ala", BRASS))
        L._shade(o, 40)
    c.glaze((), CHROME, 0.016, 0.06)
    c.lips(0.016, 0.010, c.paint, 6, 174)
    c.line("B", [(-0.34, 0.90), (-0.20, 0.985), (0.20, 0.985), (0.34, 0.90)], 0.014, 0.009, BRASS)
    c.groove("B", [(-0.44, 0.60), (0.44, 0.60), (0.46, 0.92), (0.36, 1.10), (-0.36, 1.10), (-0.46, 0.92)], r=0.10)
    for front in (True, False):
        k = 1 if front else -1
        end = 2.60 if front else -2.72
        pts = [Vector((x, end - k * 0.10 * (x / 0.9) ** 2 - k * (0.22 if abs(x) > 0.92 else 0), 0.50)) for x in (-0.95, -0.90, -0.72, -0.4, 0, 0.4, 0.72, 0.90, 0.95)]
        pipe(pts, 0.032, CHROME, 0.10, 10, 3)
        pipe([q + Vector((0, 0, -0.085)) for q in pts[1:-1]], 0.018, CHROME, 0.10, 8, 2)
        for x in (-0.36, 0.36):
            cushion((0.045, 0.07, 0.24), (x, end - k * 0.005, 0.475), CHROME, 0, r=0.022, wrinkle=0, n=4)
            bar((x, end - k * 0.50, 0.50), (x, end, 0.49), 0.05, 0.02, IRON)
    c.plate(True, 0.63, "MU·0001", y=2.665, w=0.36, mount=False)
    bar((0, 2.62, 0.52), (0, 2.655, 0.62), 0.05, 0.010, IRON)
    c.plate(False, 0.72, "MU·0001", w=0.36, lift=0.035)
    c.mirror(0.50, 1.24, "LR", CHROME, True)
    c.wipers(2, 0.36)
    c.cabin_fit(0.42, seat_y=-0.10, rear=-1.18, seat="MAT_FnLeather", bench=True, dash="MAT_FnWalnut")
    # Cortinetes de respecte al darrere.
    for k in (-1, 1):
        sheet(lambda u, v, k=k: (k * (0.605 - 0.055 * v + 0.007 * sin(u * 24)), -0.95 - 0.13 * u, 1.24 + 0.27 * v), 14, 2, 0.003, "MAT_FnVelvetGold")
    underbody(c)
    c.wheels("disc", half=0.79, wide=0.088, white=True)
    c.finish()


# --- Berlina de tres volums: taxi, patrulla i estats --------------------------

def saloon_spec(paint):
    return Car(
        paint, axles=(1.27, -1.25), wheel=0.305, arch=0.360, floor=0.31,
        width=[(-2.18, 0.70), (-2.05, 0.755), (-1.4, 0.80), (0.2, 0.815), (1.4, 0.79), (1.95, 0.745), (2.12, 0.68)],
        deck=[(-2.18, 0.80), (-2.05, 0.885), (-1.5, 0.935), (-0.6, 0.945), (0.8, 0.935), (1.2, 0.91), (1.85, 0.845), (2.04, 0.79), (2.12, 0.71)],
        sill=[(-2.18, 0.42), (-1.85, 0.31), (-0.9, 0.24), (1.0, 0.24), (1.75, 0.28), (2.12, 0.38)],
        waist=[(-2.18, 0.70), (-1.2, 0.72), (0.5, 0.70), (2.12, 0.62)],
        upper=[(-2.18, 3.4), (0, 3.7), (1.4, 3.2), (2.12, 3.0)], lower=[(0, 3.4)], tuck=0.08, tumble=0.04, crease=0.013,
        nose=(0.09, -0.04), tail=(0.06, -0.06),
        cab=dict(rows=[(0.86, 0.90, -1.36, 0.745), (0.99, 0.77, -1.28, 0.715), (1.20, 0.55, -1.12, 0.665), (1.38, 0.31, -0.92, 0.605)],
                 glass=(0.995, 1.350), n=4.8, bow=0.065, dome=0.080, crown=0.04))


FRONT_D = [(0.72, 0.33), (0.72, 0.95), (0.57, 1.00), (0.145, 1.388), (-0.20, 1.395), (-0.20, 0.33)]
REAR_D = [(-0.214, 0.33), (-0.214, 1.395), (-0.825, 1.385), (-1.155, 0.99), (-1.15, 0.82), (-1.03, 0.70), (-0.92, 0.56), (-0.84, 0.33)]


def saloon_dress(c, glass=(), wheels=True, seat=SEAT, plate="MU·18240", seams=True, front=True, open_=None, **kw):
    sides = c.side_windows([(-0.207, 0.034)], 0.24, 0.165)
    c.carve(sides, c.screen(0.11), c.screen(0.16, 0.02, 0.02), 0.045)
    for s in "LR":
        k = -1 if s == "L" else 1
        if open_ == s:
            c.panel(FRONT_D, s, (k * 0.80, 0.72, 0.6), k * radians(48))
        else:
            c.groove(s, FRONT_D)
            c.handle(-0.07, 0.855, "pull", sides=s)
        c.groove(s, REAR_D)
        c.handle(-0.98, 0.855, "pull", sides=s)
        c.line(s, [(1.95, 0.745), (0.74, 0.772)] + [], 0.018, 0.010, CHROME)
        c.line(s, [(-0.23, 0.775), (-1.0, 0.770)], 0.018, 0.010, CHROME)
        c.line(s, [(-1.08, 0.768), (-2.08, 0.745)], 0.018, 0.010, CHROME)
        if open_ != s:
            c.line(s, [(0.70, 0.773), (-0.185, 0.775)], 0.018, 0.010, CHROME)
        c.line(s, [(0.88, 0.285), (-0.86, 0.285)], 0.028, 0.008, CHROME)
        if s != open_:
            c.mirror(0.64, 0.985, s)
    c.groove("T", [(-0.62, 0.92), (0.62, 0.92), (0.56, 1.98), (-0.56, 1.98)], r=0.06)
    c.groove("T", [(-0.58, -2.06), (0.58, -2.06), (0.60, -1.42), (-0.60, -1.42)], r=0.05)
    if front:
        g = rounded(quad(-0.62, 0.62, 0.575, 0.725), 0.06)
        mouth(c, g, 0.085)
        for i in range(-9, 10):
            x = i * 0.042
            a, b = c.on("F", x, 0.588)[0], c.on("F", x, 0.712)[0]
            bar(a - Vector((0, 0.022, 0)), b - Vector((0, 0.022, 0)), 0.008, 0.016, CHROME, 0.0)
        c.line("F", [(-0.42, 0.65), (0.42, 0.65)], 0.018, 0.014, CHROME, lift=-0.012)
        c.line("F", grow(g, 0.006), 0.020, 0.012, CHROME, True)
        for s in (-1, 1):
            c.headlamp(s * 0.515, 0.650, 0.071, 0.004, back=0.09)
            c.headlamp(s * 0.545, 0.525, 0.032, 0.010, AMBER, back=0.05)
        c.wipers(2, 0.46)
        tail_lamp(c, 0.615, 0.70, 0.085, 0.17, 0.035, 0.12)
        c.plate(True, 0.40, plate, y=2.225)
        c.plate(False, 0.60, plate, lift=0.03)
    c.lips(0.018, 0.010)
    c.bumper(True, 0.455, 0.775, h=0.115, wrap=0.42, riders=(0.33,), power=3.4)
    c.bumper(False, 0.485, 0.775, h=0.115, wrap=0.42, riders=(0.40,), power=3.4)
    c.glaze(glass, CHROME, 0.017, 0.045)
    c.cabin_fit(0.63, seat_y=0.06, rear=-0.68, seat=seat, bench=True)
    if wheels:
        c.wheels("cap", wide=0.078, **kw)
    return c


def taxi():
    """Taxi negre amb franja groga, llum al sostre i taxímetre."""
    c = saloon_dress(saloon_spec("MAT_RvCarBlack"), seat="MAT_FnVinylBlack", plate="MU·18240", rim="MAT_RvPaintCream")
    for s in "LR":
        c.patch(s, [(0.70, 0.60), (-0.185, 0.60), (-0.185, 0.735), (0.70, 0.735)], 0.0035, 0.007, "MAT_RvPaintYellow", 0, 9, 6)
        c.patch(s, [(-0.23, 0.60), (-1.04, 0.60), (-1.04, 0.735), (-0.23, 0.735)], 0.0035, 0.007, "MAT_RvPaintYellow", 0, 9, 6)
        c.patch(s, [(1.72, 0.62), (0.74, 0.60), (0.74, 0.735), (1.80, 0.72)], 0.0035, 0.007, "MAT_RvPaintYellow", 0, 9, 6)
        c.patch(s, [(-1.08, 0.61), (-2.00, 0.63), (-2.02, 0.715), (-1.08, 0.735)], 0.0035, 0.007, "MAT_RvPaintYellow", 0, 9, 6)
        c.text(s, "TAXI", 0.26, 0.665, 0.125, INK, 0.0062)
        c.text(s, "Nº 27", -0.63, 0.665, 0.085, INK, 0.0062)
    z = c.on("T", 0, 0.05)[0].z
    box((0.44, 0.11, 0.022), (0, 0.05, z + 0.004), CHROME, 0.006)
    cushion((0.40, 0.095, 0.115), (0, 0.05, z + 0.070), "MAT_RvPlasticWhite", 0.05, r=0.030, wrinkle=0, n=6)
    for face, k in (("F", 1), ("B", -1)):
        c.text(face, "TAXI", 0, z + 0.068, 0.095, INK, 0.0018, flat=0.05 + k * 0.0535)
    turn([(0, 0), (0.022, 0), (0.024, 0.02), (0.014, 0.045), (0, 0.05)], "MAT_RvNeonGreen", (0.26, 0.05, c.on("T", 0.26, 0.05)[0].z - 0.004), segs=14)
    cushion((0.15, 0.10, 0.12), (0.10, 0.50, 1.02), "MAT_FnBakelite", 0, r=0.012, wrinkle=0, n=4)
    pipe([(0.10, 0.44, 1.06), (0.10, 0.41, 1.13)], 0.005, CHROME, 0, 6, 1)
    box((0.05, 0.012, 0.032), (0.10, 0.408, 1.14), "MAT_RvPlasticRed", 0.003)
    underbody(c)
    c.finish()


def patrol():
    """Cotxe patrulla: portes blanques, sirena i pilot al sostre, focus i defensa."""
    c = Car(
        "MAT_RvCarNavy", axles=(1.30, -1.26), wheel=0.318, arch=0.374, floor=0.33,
        width=[(-2.16, 0.62), (-2.02, 0.72), (-1.4, 0.795), (0.2, 0.825), (1.4, 0.80), (1.92, 0.72), (2.10, 0.62)],
        deck=[(-2.16, 0.74), (-2.02, 0.87), (-1.6, 0.97), (-0.9, 1.01), (0.8, 1.01), (1.2, 0.985), (1.75, 0.92), (2.0, 0.83), (2.10, 0.72)],
        sill=[(-2.16, 0.42), (-1.85, 0.32), (-0.9, 0.26), (1.0, 0.26), (1.75, 0.30), (2.10, 0.40)],
        waist=[(-2.16, 0.62), (-1.2, 0.74), (0.5, 0.74), (2.10, 0.60)],
        upper=[(-2.16, 2.4), (-0.9, 2.9), (0.6, 3.0), (1.5, 2.5), (2.10, 2.3)], lower=[(0, 3.0)], tuck=0.08, tumble=0.03, crease=0.008,
        nose=(0.12, 0.02), tail=(0.12, 0.04),
        cab=dict(rows=[(0.92, 0.86, -1.42, 0.730), (1.06, 0.74, -1.32, 0.705), (1.27, 0.55, -1.14, 0.660), (1.45, 0.33, -0.90, 0.600)],
                 glass=(1.070, 1.420), n=3.9, bow=0.07, dome=0.105, crown=0.05))
    sides = c.side_windows([(-0.207, 0.036)], 0.24, 0.21)
    c.carve(sides, c.screen(0.12), c.screen(0.14, 0.03, 0.03), 0.06)
    front_d = [(0.70, 0.35), (0.70, 1.01), (0.525, 1.07), (0.155, 1.458), (-0.20, 1.466), (-0.20, 0.35)]
    rear_d = [(-0.214, 0.35), (-0.214, 1.466), (-0.765, 1.455), (-1.14, 1.06), (-1.14, 0.84), (-1.05, 0.74), (-0.93, 0.60), (-0.84, 0.35)]
    for s in "LR":
        k = -1 if s == "L" else 1
        for poly in (front_d, rear_d):  # portes blanques: fulles a part, tancades
            L._assign(c.panel(poly, s, (0, 0, 0), 0.0), "MAT_RvCarWhite")
        c.handle(-0.07, 0.93, "pull", sides=s)
        c.handle(-0.98, 0.93, "pull", sides=s)
        c.line(s, [(0.84, 0.305), (-0.84, 0.305)], 0.030, 0.008, CHROME)
        c.text(s, "POLI", 0.25 if s == "L" else -0.53, 0.66, 0.20, INK, 0.0045)
        c.text(s, "CÍA", -0.53 if s == "L" else 0.25, 0.66, 0.20, INK, 0.0045)
        c.mirror(0.62, 1.055, s, round_=True)
    c.groove("T", [(-0.56, 0.90), (0.56, 0.90), (0.44, 1.86), (-0.44, 1.86)], r=0.12)
    c.groove("T", [(-0.50, -1.98), (0.50, -1.98), (0.58, -1.50), (-0.58, -1.50)], r=0.10)
    g = [(-0.36, 0.52), (0.36, 0.52), (0.42, 0.62), (0.26, 0.70), (-0.26, 0.70), (-0.42, 0.62)]
    mouth(c, rounded(g, 0.05), 0.07)
    for i in range(5):
        half = 0.37 + (0.03 if 0 < i < 3 else -0.07 if i == 4 else 0)
        c.line("F", [(-half, 0.540 + i * 0.034), (0, 0.540 + i * 0.034), (half, 0.540 + i * 0.034)], 0.015, 0.012, CHROME, lift=-0.008)
    c.line("F", rounded(grow(g, 0.008), 0.06), 0.022, 0.014, CHROME, True)
    c.line("T", [(0, 0.92), (0, 1.84)], 0.020, 0.012, CHROME)
    for s in (-1, 1):
        c.headlamp(s * 0.545, 0.700, 0.088, 0.045, back=0.18)
        c.headlamp(s * 0.560, 0.545, 0.034, 0.018, AMBER, back=0.07)
        c.headlamp(s * 0.545, 0.720, 0.046, 0.020, TAIL, back=0.10, side="B")
        # Defensa de tub.
        pipe([(s * 0.30, 1.98, 0.36), (s * 0.30, 2.27, 0.36), (s * 0.30, 2.27, 0.74), (s * 0.24, 2.23, 0.80), (0, 2.23, 0.80)], 0.019, "MAT_FnBlack", 0.06, 10, 3)
    pipe([(-0.30, 2.27, 0.60), (0.30, 2.27, 0.60)], 0.014, "MAT_FnBlack", 0, 8, 1)
    c.lips(0.018, 0.010)
    c.bumper(True, 0.465, 0.775, h=0.12, wrap=0.40, riders=(), power=2.9)
    c.bumper(False, 0.495, 0.775, h=0.12, wrap=0.40, riders=(0.36,), power=2.9)
    c.glaze(("R1",), CHROME, 0.017, 0.06)
    c.plate(False, 0.60, "PGE·1147", lift=0.03)
    # Pont del sostre: llum giratori blau i sirena.
    for y in (0.0,):
        for s in (-1, 1):
            q = c.on("T", s * 0.40, y)[0]
            box((0.035, 0.12, 0.055), (s * 0.40, y, q.z + 0.018), DARK, 0.006)
    z = c.on("T", 0, 0)[0].z + 0.035
    box((1.0, 0.09, 0.022), (0, 0, z + 0.012), STEEL, 0.006)
    turn([(0, 0), (0.085, 0), (0.088, 0.018), (0.080, 0.026), (0, 0.028)], CHROME, (-0.20, 0, z + 0.022), segs=24)
    turn([(0.074, 0.0), (0.076, 0.075), (0.066, 0.115), (0.038, 0.135), (0, 0.140)], "MAT_RvGlassBlue", (-0.20, 0, z + 0.048), segs=24, angle=60)
    turn([(0, 0), (0.020, 0), (0.024, 0.04), (0.018, 0.075), (0, 0.08)], LENS, (-0.20, 0, z + 0.050), segs=12)
    turn([(0, -0.13), (0.030, -0.125), (0.045, -0.08), (0.030, -0.02), (0.045, 0.05), (0.085, 0.13), (0.090, 0.13), (0.050, 0.04), (0.038, 0.0)], CHROME, (0.20, 0, z + 0.080), (-pi / 2, 0, 0), 22, 60)
    bar((0.20, 0, z + 0.02), (0.20, 0, z + 0.06), 0.04, 0.03, STEEL)
    # Focus orientable al costat del parabrisa.
    p = c.on("L", 0.66, 1.05)[0]
    pipe([p, p + Vector((-0.07, 0.03, 0.03)), p + Vector((-0.09, 0.04, 0.11))], 0.008, CHROME, 0.03, 8, 3)
    with group(p + Vector((-0.09, 0.05, 0.17)), (0.12, 0, 0.25)):
        turn([(0, -0.09), (0.035, -0.08), (0.062, -0.03), (0.070, 0.02), (0.073, 0.03), (0.064, 0.032)], CHROME, (0, 0, 0), (-pi / 2, 0, 0), 20, 60)
        turn([(0, 0.0), (0.063, 0.0), (0.063, 0.022), (0.04, 0.032), (0, 0.035)], LENS, (0, 0, 0), (-pi / 2, 0, 0), 18, 60)
    q = c.on("T", 0.60, -1.55)[0]
    pipe([q - Vector((0, 0, 0.01)), q + Vector((0.01, -0.02, 0.12)), q + Vector((0.03, -0.18, 1.05))], 0.0055, IRON, 0.1, 6, 3, 0.002)
    c.wipers(2, 0.44)
    c.cabin_fit(0.61, seat_y=0.06, rear=-0.66, seat="MAT_FnVinylBlack", bench=True)
    # Reixa entre els seients.
    for x in range(-6, 7):
        bar((x * 0.09, -0.30, 0.86), (x * 0.09, -0.30, 1.40), 0.006, 0.006, IRON, 0.0)
    for zz in (0.86, 1.13, 1.40):
        bar((-0.56, -0.30, zz), (0.56, -0.30, zz), 0.016, 0.016, IRON, 0.0)
    underbody(c)
    c.wheels("cap", wide=0.080, flat=(0,), rim="MAT_FnBlack")
    c.finish()


# --- Descapotable -------------------------------------------------------------

def cabrio():
    """Descapotable dels cinquanta amb la capota plegada i una porta oberta."""
    c = Car(
        "MAT_RvCarMint", axles=(1.24, -1.12), wheel=0.300, arch=0.350, floor=0.28,
        width=[(-2.12, 0.60), (-1.98, 0.70), (-1.2, 0.79), (0.0, 0.775), (1.2, 0.79), (1.8, 0.71), (2.04, 0.58)],
        deck=[(-2.12, 0.72), (-1.95, 0.835), (-1.2, 0.905), (-0.45, 0.855), (0.3, 0.865), (0.7, 0.875), (1.2, 0.865), (1.75, 0.79), (1.95, 0.70), (2.04, 0.61)],
        sill=[(-2.12, 0.42), (-1.75, 0.30), (-0.8, 0.22), (0.9, 0.22), (1.65, 0.27), (2.04, 0.36)],
        waist=[(-2.12, 0.60), (-1.1, 0.62), (0, 0.57), (1.2, 0.60), (2.04, 0.50)],
        upper=[(-2.12, 2.5), (-1.1, 2.7), (0, 3.2), (1.2, 2.6), (2.04, 2.4)], lower=[(0, 3.0)], tuck=0.10, tumble=0.03, crease=0.009,
        nose=(0.13, 0.02), tail=(0.10, 0.02))
    c.belt = 0.90
    c.cf, c.cr, c.ch = (lambda z: 0.55 - (z - 0.86) * 0.62), (lambda z: -0.95), (lambda z: 0.62 - (z - 0.86) * 0.22)
    # Banyera: folrada fins a la floor, amb el llavi arrodonit.
    def tub(g):
        return rounded([(-0.62 - g, -0.98 - g), (0.62 + g, -0.98 - g), (0.655 + g, -0.3), (0.60 + g, 0.40 + g), (-0.60 - g, 0.40 + g), (-0.655 - g, -0.3)], 0.13, 5)
    boolean(c.shell, prism(tub(0.0), "z", c.floor, 1.6))
    c.arches()
    c.line("T", tub(0.012), 0.050, 0.020, SEAT, True, step=0.12)
    door = [(0.42, 0.32), (0.42, 1.05), (-0.42, 1.05), (-0.42, 0.32)]
    c.panel(door, "R", (0.79, 0.42, 0.6), radians(42))
    c.groove("L", [(0.42, 1.0), (0.42, 0.32), (-0.42, 0.32), (-0.42, 1.0)], closed=False)
    c.groove("T", [(-0.50, 0.70), (0.50, 0.70), (0.42, 1.74), (-0.42, 1.74)], r=0.12)
    c.groove("T", [(-0.46, -1.92), (0.46, -1.92), (0.50, -1.36), (-0.50, -1.36)], r=0.10)
    # Marc i vidre del parabrisa, inclinat i una mica corbat.
    def wind(u, v):
        half = 0.60 - 0.055 * v
        return Vector((u * half, 0.56 - 0.20 * v - 0.10 * u * u, 0.865 + 0.36 * v))
    frame = [wind(-1, -0.06 / 0.36)] + [wind(-1, 0.5), wind(-1, 1)] + [wind(-0.5, 1.02), wind(0, 1.03), wind(0.5, 1.02)] + [wind(1, 1), wind(1, 0.5), wind(1, -0.06 / 0.36)]
    pipe(frame, 0.015, CHROME, 0.05, 8, 3)
    pipe([wind(u, 0.02) for u in (-1, -0.5, 0, 0.5, 1)], 0.014, CHROME, 0.1, 8, 2)
    sheet(lambda u, v: wind(u * 1.96 - 0.98, 0.03 + 0.97 * v), 10, 4, 0.005, GLASS)
    pipe([wind(0, 0.98), wind(0, 0.86) - Vector((0, 0.04, 0))], 0.006, CHROME, 0, 6, 1)
    box((0.20, 0.018, 0.055), wind(0, 0.80) - Vector((0, 0.055, 0)), DARK, 0.008)
    # Capota plegada: tres plecs de lona sobre l'arc de darrere.
    for i, (r, h) in enumerate(((0.075, 0.905), (0.062, 0.985), (0.045, 1.045))):
        pts = [(s * (0.69 - 0.02 * i), -0.62 - 0.04 * i, h - 0.02) for s in (-1,)] + [(-0.60, -0.98 - 0.03 * i, h), (-0.2, -1.08 - 0.03 * i, h + 0.012), (0.2, -1.08 - 0.03 * i, h + 0.004), (0.60, -0.98 - 0.03 * i, h), (0.69 - 0.02 * i, -0.62 - 0.04 * i, h - 0.02)]
        o = pipe(pts, r, "MAT_RvCanvasSand", 0.22, 14, 6)
        for v in o.data.vertices:
            v.co += noise.noise_vector(v.co * 9) * 0.016 + noise.noise_vector(v.co * 26) * 0.005
            v.co.y = v.co.y - 0.02 * abs(sin(v.co.x * 9))
        L._shade(o, 80)
    for s in (-1, 1):
        for y in (-0.72, -0.88):
            pipe([(s * 0.672, y, 0.80), (s * 0.70, y - 0.03, 1.00)], 0.008, STEEL, 0, 6, 1)
        c.headlamp(s * 0.525, 0.665, 0.082, 0.050, back=0.18)
        c.headlamp(s * 0.500, 0.515, 0.036, 0.020, AMBER, back=0.07)
        side = "L" if s < 0 else "R"
        c.line(side, [(1.75, 0.70), (0.44, 0.66)], 0.020, 0.012, CHROME)
        c.line(side, [(-0.44, 0.63), (-1.0, 0.60), (-1.95, 0.70)], 0.020, 0.012, CHROME)
        c.headlamp(s * 0.500, 0.665, 0.050, 0.030, TAIL, back=0.12, side="B")
    c.line("L", [(0.40, 0.655), (-0.40, 0.632)], 0.020, 0.012, CHROME)
    c.handle(-0.32, 0.755, "pull", sides="L")
    g = [(-0.40, 0.475), (0.40, 0.475), (0.44, 0.545), (0.36, 0.605), (-0.36, 0.605), (-0.44, 0.545)]
    mouth(c, rounded(g, 0.04), 0.07)
    for j in range(2):
        c.line("F", [(-0.41, 0.520 + j * 0.043), (0.41, 0.520 + j * 0.043)], 0.010, 0.010, CHROME, lift=-0.012)
    for i in range(-8, 9):
        a, b = c.on("F", i * 0.047, 0.488)[0], c.on("F", i * 0.047, 0.594)[0]
        bar(a - Vector((0, 0.020, 0)), b - Vector((0, 0.020, 0)), 0.007, 0.012, CHROME, 0.0)
    c.line("F", rounded(grow(g, 0.010), 0.05), 0.026, 0.018, CHROME, True)
    c.lips(0.018, 0.010, CHROME)
    c.bumper(True, 0.420, 0.745, h=0.115, wrap=0.42, riders=(0.30,), power=2.8)
    c.bumper(False, 0.465, 0.745, h=0.115, wrap=0.42, riders=(0.34,), power=2.8)
    c.plate(True, 0.375, "MU·11902", y=2.155, w=0.36)
    c.plate(False, 0.585, "MU·11902", w=0.36, lift=0.03)
    c.mirror(0.46, 0.90, "L", round_=True)
    c.cabin_fit(0.40, seat_y=-0.22, rear=-0.76, seat="MAT_RvLeatherCream", bench=True, lower=0.02, dash=c.paint, cards=(-1,))
    underbody(c)
    c.wheels("cap", wide=0.076, white=True, flat=(2,), rim=c.paint)
    c.finish()


ASSETS = {
    "RV_CarCoupe70": (made(coupe), "Cupè esportiu dels setanta amb franges al capó", "terra", ["carrer", "garatge", "cotxe", "platja"]),
    "RV_CarLimoDeco": (made(limo), "Berlina oficial negra art déco amb estreps i banderins", "terra", ["mansió", "ambaixada", "cotxe", "art déco"]),
    "RV_CarTaxi": (made(taxi), "Taxi negre amb franja groga i llum al sostre", "terra", ["carrer", "motel", "hospital", "cotxe"]),
    "RV_CarPatrol": (made(patrol), "Cotxe patrulla antic amb sirena, focus i reixa", "terra", ["carrer", "comissaria", "ajuntament", "cotxe"]),
    "RV_CarCabrio50": (made(cabrio), "Descapotable dels cinquanta amb la capota plegada", "terra", ["platja", "motel", "mansió", "cotxe"]),
}
