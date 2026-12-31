"""Horta i camp de Múrcia: cases de pagès, molí, ermita, cementiri i murs.

Mòduls (`KC_MuroPiedraSeca`, `KC_NichosModulo`): origen al centre de la base; es
repeteixen al llarg de X cada `size.x` metres.
"""
from math import atan

from mathutils import noise

from city_parts import *  # noqa: F401,F403

WHITE, RUBBLE, THATCH = "MAT_KcWhitewash", "MAT_KcStoneCourse", "MAT_KcThatch"
STRAW = "MAT_KcDryLeaf"


def stone(size, loc, seed, mat="MAT_KcLimestoneDark", rough=0.10, rot=(0, 0, 0)):
    """Pedra sense picar: bloc arrodonit i deformat."""
    obj = L.box(size, (0, 0, 0), mat_name=mat, bevel=min(size) * 0.22, segs=1)
    for v in obj.data.vertices:
        v.co += noise.noise_vector(v.co * 5.0 + Vector((seed * 7.3, seed * 1.9, 3))) * rough * max(size)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def rough_tower(x, y, profile, mat=RUBBLE, segs=36, amp=0.05, seed=0, rows=0.5):
    """Torre rodona de maçoneria: superfície irregular, sense línies de torn."""
    prof = []
    for (r0, z0), (r1, z1) in zip(profile, profile[1:]):
        n = max(1, round((z1 - z0) / rows))
        prof += [(r0 + (r1 - r0) * i / n, z0 + (z1 - z0) * i / n) for i in range(n)]
    prof.append(profile[-1])
    obj = turn([(0, prof[0][1])] + prof + [(0, prof[-1][1])], mat, segs=segs, angle=50)
    for v in obj.data.vertices:
        if v.co.x ** 2 + v.co.y ** 2 > 0.01:
            d = Vector((v.co.x, v.co.y, 0)).normalized()
            v.co += d * noise.noise(v.co * 1.7 + Vector((seed, 0, 0))) * amp * 2
    obj.location = (x, y, 0)
    return obj


def ring_solid(x, y, r, z0, z1):
    """Col·lisió d'un cos rodó: tres caixes girades."""
    for yaw in (0, 30, 60):
        solid((r * 1.93, r * 1.0, z1 - z0), (x, y, (z0 + z1) / 2), yaw)
        solid((r * 1.0, r * 1.93, z1 - z0), (x, y, (z0 + z1) / 2), yaw)


@asset("KC_Cortijo", "Cortijo amb pati tancat", "edifici", "rural")
def cortijo():
    # Casa principal al fons, ala de llevant i pati davant.
    h = 5.7
    top, yr = gable_x(P, -8.0, 4.6, 1.6, 8.0, h + 0.1, 1.5, WALL, courses=4, sag=0.08)
    south = [(-1.7, 1.2, 1.3, 2.4), (-5.6, 1.6, 1.0, 1.2), (2.4, 1.6, 1.0, 1.2)] + [(u, 4.4, 0.95, 1.3) for u in (-5.6, -1.7, 2.4)]
    north = [(-5.0, 4.4, 0.8, 0.9), (0.5, 1.7, 0.8, 0.9), (2.8, 4.4, 0.8, 0.9)]
    west = [(4.8, 1.7, 0.85, 1.0), (4.8, 4.4, 0.85, 1.0)]
    body(-8.0, 4.6, 1.6, 8.0, h, {"s": south, "n": north, "w": west}, {"w": (top(h), (yr,)), "e": (top(h), (yr,))})
    doorway("s", -1.7, -1.6, 1.3, 2.4, style="taulons")
    for i, hole in enumerate(south[1:]):
        opening("s", hole, -1.6, "reixa" if i < 2 else "porticons", 0.0, 2, 2, (True, i != 4))
    for hole in north:
        opening("n", hole, 8.0, "reixa" if hole[1] < 3 else "", 0.4)
    for hole in west:
        opening("w", hole, 8.0, "reixa" if hole[1] < 3 else "porticons")
    chimney(P, -6.6, 5.9, 6.4, 8.6, WALL, 0.8)
    # Ala baixa: quadra i pallissa.
    t2, xr = gable_y(P, 4.6, 9.0, -4.4, 7.6, 3.5, 1.1, WALL, courses=3)
    body(4.6, 9.0, -4.4, 7.6, 3.4, {"s": [(6.8, 1.3, 1.9, 2.6)], "e": [(-1.5, 1.8, 0.8, 0.7), (3.5, 1.8, 0.8, 0.7)], "w": [(-2.2, 1.15, 1.1, 2.3)]},
         {"s": (t2(3.4), (xr,)), "n": (t2(3.4), (xr,))})
    doorway("s", 6.8, 4.4, 1.9, 2.6, style="taulons", surround=None)
    f("s", 6.8, 4.42, 2.72, 2.5, 0.30, 0.24, TIMBER, 0.02)
    doorway("w", -2.2, -4.6, 1.1, 2.3, style="taulons", surround=None)
    f("w", -2.2, -4.58, 2.41, 1.6, 0.30, 0.22, TIMBER, 0.02)
    for u in (-1.5, 3.5):
        opening("e", (u, 1.8, 0.8, 0.7), 9.0, "reixa")
    # Tàpia i portal amb teulat propi.
    holes = [(-2.0, 1.5, 2.8, 3.0)]
    add(wall("s", -8.0, -3.8, 0, 2.5, 7.55, 8.0, WALL, bevel=0.03, top=lambda u: 0.07 * sin(u * 1.1), marks=(-7, -6, -5)))
    add(wall("s", -0.2, 9.0, 0, 2.5, 7.55, 8.0, WALL, bevel=0.03, top=lambda u: 0.07 * sin(u * 1.1), marks=(1, 2.5, 4, 5.5, 7.2)))
    add(wall("w", -7.55, 1.6, 0, 2.45, 7.55, 8.0, WALL, bevel=0.03))
    add(wall("e", -7.55, -4.4, 0, 2.45, 8.55, 9.0, WALL, bevel=0.03))
    add(wall("s", -3.9, -0.1, 0, 3.7, 7.45, 8.12, WALL, holes, bevel=0.03))
    arch(P, "s", -2.0, 2.2, 2.8, 0.80, 7.45, 8.12, WALL)
    for s in (-1, 1):
        f("s", -2.0 + s * 1.5, 7.79, 0.5, 0.28, 0.80, 1.0, STONE, 0.03)
    gable_x(P, -3.9, -0.1, -8.12, -7.45, 3.72, 0.35, WALL, over=0.25, courses=2, sag=0.02, rafters=False)
    for x in [-7.55 + 0.8 * i for i in range(5)] + [0.25 + 0.8 * i for i in range(11)]:
        f("s", x, 7.775, 2.54 + 0.07 * sin(x * 1.1), 0.79, 0.66, 0.10, ROOF, 0.0)
    for i in range(11):
        f("w", -7.0 + 0.8 * i, 7.775, 2.50, 0.79, 0.66, 0.10, ROOF, 0.0)
    for s, w, c in (((4.2, 0.45, 2.5), 0, (-5.9, -7.775, 1.25)), ((9.2, 0.45, 2.5), 0, (4.4, -7.775, 1.25)), ((0.45, 9.15, 2.5), 0, (-7.775, -2.975, 1.25)),
                    ((0.45, 3.15, 2.5), 0, (8.775, -5.975, 1.25)), ((0.5, 0.67, 3.0), 0, (-3.65, -7.785, 1.5)), ((0.5, 0.67, 3.0), 0, (-0.35, -7.785, 1.5))):
        solid(s, c, w)
    # Batent obert del portal, banc de pedra, pou i tests.
    for i, (x, r) in enumerate(((-3.30, 1.25), (-0.70, -1.45))):
        with group((x, -7.35, 0.05), (0, 0, r)):
            leaf("s", 0.66 * (1 if i == 0 else -1), 0.0, 0.0, 1.3, 2.2, JOINERY, "taulons")
    box((2.6, 0.45, 0.12), (-5.0, 1.32, 0.46), STONE, 0.03)
    for x in (-6.0, -4.0):
        box((0.35, 0.40, 0.40), (x, 1.34, 0.20), STONE, 0.04)
    well(1.6, -3.2)
    for x, y in ((-3.0, 1.3), (-0.5, 1.25), (0.7, 1.3), (3.9, 1.2)):
        pot(x, y, 0, 0.2, seed=3)
    downpipe("s", 4.3, -1.6, h - 0.2)
    wall_lamp("s", -0.6, -1.6, 2.6)


def well(x, y):
    """Pou de brocal rodó amb bastiment de ferro."""
    turn([(0.52, 0.05), (0.78, 0.0), (0.76, 0.80), (0.84, 0.82), (0.84, 0.92), (0.50, 0.92), (0.52, 0.05)], STONE, (x, y, 0), segs=20)
    cyl(0.54, 0.04, (x, y, 0.35), DARK, segs=20)
    pipe([(x - 0.66, y, 0.9), (x - 0.66, y, 2.2), (x, y, 2.55), (x + 0.66, y, 2.2), (x + 0.66, y, 0.9)], 0.025, IRON, 0.35, 8)
    ring(0.13, 0.025, (x, y, 2.36), IRON, (pi / 2, 0, 0), 16, 6)
    cyl(0.008, 1.2, (x + 0.12, y, 1.75), "MAT_MooringRope", segs=6)
    turn([(0, 0), (0.11, 0), (0.14, 0.24), (0.125, 0.24), (0.10, 0.02), (0, 0.02)], ZINC, (x + 0.12, y, 0.93), segs=12)
    solid((1.5, 1.5, 0.95), (x, y, 0.475))


@asset("KC_MolinoViento", "Molí de vent del camp de Cartagena", "edifici", "rural", budget=12000)
def molino():
    rough_tower(0, 0, [(2.75, 0), (2.62, 0.4), (2.15, 7.3)], WALL, 40, 0.035, 2)
    ring_solid(0, 0, 2.65, 0, 3.2)
    ring_solid(0, 0, 2.3, 3.2, 7.3)
    turn([(2.55, 0.0), (2.98, 0.0), (2.90, 0.34), (2.5, 0.42)], STONE, segs=40)
    turn([(1.9, 7.18), (2.28, 7.18), (2.40, 7.30), (2.40, 7.42), (1.9, 7.42)], STONE, segs=40)
    # Porta i finestres amb marc de pedra, encastades a la corba.
    for face, u, z, w, h, o in (("s", 0, 1.1, 1.05, 2.2, 2.62), ("s", 0.1, 4.6, 0.6, 0.8, 2.35), ("e", 0, 3.2, 0.55, 0.7, 2.46), ("n", 0, 5.4, 0.55, 0.7, 2.30)):
        for s in (-1, 1):
            f(face, u + s * (w / 2 + 0.11), o - 0.10, z, 0.22, 0.42, h, STONE, 0.03)
        f(face, u, o - 0.09, z + h / 2 + 0.12, w + 0.5, 0.46, 0.24, STONE, 0.03)
        f(face, u, o - 0.05, z - h / 2 + 0.01, w + 0.4, 0.5, 0.10, STONE, 0.02)
        if h > 2:
            leaf(face, u, o - 0.06, z - h / 2, w, h, JOINERY, "taulons")
            anchor("door", place(face, u, o + 0.1, 0), 0, w, h)
        else:
            f(face, u, o - 0.05, z, w, 0.05, h, DARK, 0.0)
            f(face, u, o - 0.01, z, 0.05, 0.05, h, JOINERY, 0.0)
            f(face, u, o - 0.012, z, w, 0.045, 0.05, JOINERY, 0.0)
    # Capell cònic de fusta, amb taulons que falten.
    n = 22
    for i in range(n):
        if i in (6, 15):
            continue
        a0, a1 = tau * i / n, tau * (i + 0.94) / n
        lift = 0.03 * sin(i * 2.4)
        add(loft([[(r * cos(a), r * sin(a), z + d) for a, d in ((a0, 0), (a1, 0), (a1, 0.045), (a0, 0.045))]
                  for r, z in ((2.62, 7.30 + lift), (1.35, 8.55 + lift), (0.10, 9.65))], "Tauló", "MAT_KcPlanksGrey"))
    turn([(2.2, 7.42), (2.42, 7.42), (1.28, 8.48), (0.05, 9.5), (0.0, 9.5)], DARK, segs=22)
    turn([(0, 9.55), (0.20, 9.52), (0.16, 9.72), (0.05, 9.85), (0.04, 10.3), (0, 10.3)], ZINC, segs=12)
    # Arbre, vuit antenes, tirants i veles llatines esparracades.
    c = Vector((0, -3.35, 7.95))
    bar((0, 1.0, 8.15), c + Vector((0, -0.25, -0.03)), 0.26, 0.26, TIMBER, 0.05)
    bar(c, c + Vector((0, -1.5, 0.0)), 0.10, 0.10, TIMBER, 0.03)
    cyl(0.30, 0.34, c, IRON, (pi / 2, 0, 0), 12, 0.04)
    tips = []
    for i in range(8):
        a = tau * i / 8 + 0.18
        length = 3.7 if i != 5 else 1.7
        tip = c + Vector((cos(a) * length, 0.02, sin(a) * length))
        tips.append(tip)
        add(tube([c, c.lerp(tip, 0.5) + Vector((0, 0.03, 0)), tip], 0.065, TIMBER, 2, 7, 0.035))
        if length > 3:
            cable(c + Vector((0, -1.48, 0)), tip, 0.0, 0.010, "MAT_MooringRope", 2)
    for a, b in zip(tips, tips[1:] + tips[:1]):
        if (a - c).length > 3 and (b - c).length > 3:
            cable(a, b, 0.04, 0.010, "MAT_MooringRope", 3)
    for i, cut_ in ((0, 1.0), (1, 0.55), (3, 0.8), (6, 0.35)):
        a, b = tips[i] - c, tips[(i + 1) % 8] - c

        def sail(u, v, a=a, b=b, cut_=cut_, i=i):
            edge = (0.62 + 0.10 * sin(v * 9 + i)) * cut_
            low = a * (0.16 + 0.80 * v)
            q = low.lerp(b * (0.16 + 0.80 * v), u * edge * (0.25 + 0.75 * v))
            return c + q + Vector((0, -0.05 - 0.30 * sin(pi * u) * v, 0)) + Vector((0, 0, -0.05 * sin(u * 14 + v * 5) * u))
        sheet(sail, 7, 9, 0.008, "MAT_KcSailCloth")
    # Pal de govern, fins a terra, i mola abandonada.
    add(tube([(0.3, 2.1, 7.7), (0.5, 4.0, 4.0), (0.6, 5.2, 0.15)], 0.08, TIMBER, 4, 8))
    turn([(0.12, 0), (0.62, 0.0), (0.65, 0.04), (0.65, 0.20), (0.60, 0.25), (0.12, 0.22), (0.12, 0)], STONE, (3.75, -2.2, -0.02), (0.05, 0.03, 0), 24)
    steps("s", 0, 2.98, 1.6, 1, 0.16, 0.45)


@asset("KC_BarracaHuertana", "Barraca de l'horta amb sostre de canya", "edifici", "rural", budget=12500)
def barraca():
    x, y0, y1, h, ridge_z = 2.7, -4.0, 4.0, 2.1, 5.3
    slope = (ridge_z - h) / x
    tops = {"s": (lambda u: (x - abs(u)) * slope - 0.12, (0.0,)), "n": (lambda u: (x - abs(u)) * slope - 0.12, (0.0,))}
    holes = {"s": [(0, 1.05, 1.05, 2.05)], "n": [(0, 1.05, 0.9, 2.05)], "e": [(-0.9, 1.25, 0.6, 0.6)], "w": [(1.1, 1.25, 0.6, 0.6)]}
    body(-x, x, y0, y1, h, holes, tops, 0.36, mat=WHITE, bevel=0.05)
    doorway("s", 0, 4.0, 1.05, 2.05, style="taulons", surround=None)
    doorway("n", 0, 4.0, 0.9, 2.05, style="taulons", surround=None)
    f("s", 0, 3.98, 2.16, 1.6, 0.30, 0.16, TIMBER, 0.02)
    f("n", 0, 3.98, 2.16, 1.4, 0.30, 0.16, TIMBER, 0.02)
    opening("e", holes["e"][0], x, "reixa")
    opening("w", holes["w"][0], x, "")
    add(L.cylinder(0.20, 0.1, (0, -4.0, 3.75), (pi / 2, 0, 0), DARK, 16))
    # Sostre: gavells de mantell sobreposats, amb la vora esfilagarsada.
    rng = Random(4)
    courses, n, span = 6, 46, y1 - y0 + 0.9
    size = (1 + slope ** 2) ** 0.5
    for s in (-1, 1):
        for k in range(courses):
            gap = (s == 1 and k in (2, 3))
            for ia, ib in (((0, 16 + 2 * k), (28 - k, n)) if gap else ((0, n),)):
                rows = []
                for i in range(ia, ib + 1):
                    yy = y0 - 0.45 + span * i / n
                    t0 = k / courses - 0.02 + rng.uniform(-0.028, 0.022)
                    t1 = min(1.0, (k + 1.3) / courses)
                    lift = 0.23 + rng.uniform(-0.025, 0.035) + 0.03 * sin(yy * 1.7 + k)
                    ring_ = []
                    for t, d in ((t0 + 0.02, 0.05), (t0, lift * 0.7), (t0 + 0.03, lift), ((t0 + t1) / 2, lift * 0.93 + rng.uniform(-0.012, 0.012)), (t1, 0.16), (t1, 0.05)):
                        ring_.append((s * ((x + 0.42) * (1 - t) + slope / size * d), yy, h - 0.50 + (ridge_z - h + 0.50) * t + d / size))
                    rows.append(ring_)
                L._shade(add(loft(rows, "Mantell", THATCH)), 32.0)
        # Bigues i canyes que es veuen on falta sostre i al ràfec.
        for i in range(9):
            yy = y0 - 0.3 + (y1 - y0 + 0.6) * i / 8
            bar((s * (x + 0.36), yy, h - 0.42), (0, yy, ridge_z), 0.08, 0.08, TIMBER, 0.01)
        for k in range(7):
            t = 0.08 + k * 0.13
            bar((s * (x + 0.4) * (1 - t), y0 - 0.40, h - 0.44 + (ridge_z - h + 0.44) * t + 0.03), (s * (x + 0.4) * (1 - t), y1 + 0.40, h - 0.44 + (ridge_z - h + 0.44) * t + 0.03), 0.04, 0.04, "MAT_KcPlanks", 0.0)
    rows = []
    for i in range(31):
        yy = y0 - 0.50 + (span + 0.1) * i / 30
        w, up = 0.40 + rng.uniform(-0.04, 0.04), 0.03 * sin(yy * 2.1) + rng.uniform(-0.015, 0.015)
        rows.append([(-w, yy, ridge_z - 0.30 + up), (-w * 0.98, yy, ridge_z - 0.17 + up), (-w * 0.45, yy, ridge_z + 0.22 + up), (0, yy, ridge_z + 0.34 + up),
                     (w * 0.45, yy, ridge_z + 0.22 + up), (w * 0.98, yy, ridge_z - 0.17 + up), (w, yy, ridge_z - 0.30 + up), (0, yy, ridge_z + 0.02)])
    L._shade(add(loft(rows, "Carener", THATCH)), 40.0)
    for i in range(7):
        yy = y0 + 0.1 + (y1 - y0 - 0.2) * i / 6
        pipe([(-0.46, yy, ridge_z - 0.14), (-0.20, yy, ridge_z + 0.24), (0, yy, ridge_z + 0.345), (0.20, yy, ridge_z + 0.24), (0.46, yy, ridge_z - 0.14)], 0.014, "MAT_MooringRope", 0.1, 5)
    for yy in (y0 - 0.32, y1 + 0.32):
        bar((0, yy, ridge_z), (0, yy, ridge_z + 1.05), 0.06, 0.06, TIMBER, 0.01)
        bar((-0.28, yy, ridge_z + 0.78), (0.28, yy, ridge_z + 0.78), 0.055, 0.055, TIMBER, 0.01)
    # Banc de fang, gerra i eines.
    box((1.5, 0.42, 0.42), (-1.75, -4.2, 0.20), WHITE, 0.06)
    turn([(0, 0), (0.16, 0), (0.30, 0.30), (0.28, 0.52), (0.13, 0.70), (0.17, 0.78), (0, 0.78)], ROOF, (1.2, -4.35, 0), segs=16, smooth=3)
    bar((1.9, -4.28, 0.0), (2.15, -4.04, 1.75), 0.035, 0.035, TIMBER, 0.005)
    box((0.22, 0.03, 0.20), (2.14, -4.10, 1.72), RUST, 0.004, (0.1, 0.1, 0))


@asset("KC_Ermita", "Ermita amb espadanya", "edifici", "rural")
def ermita():
    x, y0, y1, h = 3.0, -4.6, 4.6, 4.2
    gable_y(P, -x, x, y0 + 0.78, y1, h + 0.1, 1.15, WHITE, courses=5, sag=0.07)
    slope = 1.15 / x
    side = [(-1.6, 2.6, 0.5, 1.1), (1.8, 2.6, 0.5, 1.1)]
    top = lambda u: (x - abs(u)) * slope + 0.02
    body(-x, x, y0, y1, h, {"s": [(0, 1.35, 1.5, 2.7)], "e": side, "w": side}, {"n": (top, (0,))}, faces="snew", mat=WHITE)
    # Façana: portal de pedra d'arc, ull de bou i espadanya amb campana.
    arch(P, "s", 0, 1.95, 1.5, 0.755, 4.18, 4.6, WHITE)
    doorway("s", 0, 4.6, 1.5, 2.7, depth=0.26, style="taulons", surround=None)
    for i in range(11):
        a = pi * (i + 0.5) / 11
        with group((0.0, -4.62, 1.95), (0, pi / 2 - a, 0)):
            box((0.25, 0.20, 0.38 if i != 5 else 0.52), (0, 0, 0.97 if i != 5 else 1.02), STONE, 0.025)
    for s in (-1, 1):
        for k in range(5):
            f("s", s * (0.956 if k % 2 else 0.91), 4.62, 0.195 + k * 0.39, 0.40 if k % 2 else 0.31, 0.20, 0.375, STONE, 0.02)
        quoins("s", s * x, 4.6, 0.0, h, -s)
    turn([(0.33, 0), (0.50, 0), (0.52, 0.10), (0.36, 0.13), (0.33, 0)], STONE, (0, -4.55, 3.75), (pi / 2, 0, 0), 24)
    cyl(0.35, 0.06, (0, -4.60, 3.75), "MAT_StainedAmber", (pi / 2, 0, 0), 20)
    add(flat("s", [(-x - 0.05, h), (x + 0.05, h), (x + 0.05, h + 0.35), (1.55, h + 1.45), (1.35, h + 1.55), (-1.35, h + 1.55), (-1.55, h + 1.45), (-x - 0.05, h + 0.35)], 4.12, 4.60, WHITE, "Penya"))
    moulding("s", -x - 0.02, x + 0.02, 4.58, h - 0.12, STRING)
    for s in (-1, 1):
        for (a, za), (b, zb_) in (((3.08, h + 0.36), (1.56, h + 1.47)),):
            bar((s * a, -4.36, za), (s * b, -4.36, zb_), 0.60, 0.10, STONE, 0.02)
    zb = h + 1.5
    add(wall("s", -1.2, 1.2, zb, zb + 2.0, 4.16, 4.58, WHITE, [(0, zb + 1.0, 0.95, 1.5)], bevel=0.03))
    arch(P, "s", 0, zb + 1.27, 0.95, 0.482, 4.16, 4.58, WHITE)
    moulding("s", -1.42, 1.42, 4.58, zb - 0.06, STRING)
    f("s", 0, 4.37, zb + 2.06, 2.7, 0.62, 0.14, STONE, 0.03)
    add(flat("s", [(-1.2, zb + 2.12), (1.2, zb + 2.12), (0, zb + 2.75)], 4.18, 4.56, WHITE, "Remat"))
    for s in (-1, 1):
        bar((s * 1.36, -4.37, zb + 2.12), (0, -4.37, zb + 2.80), 0.56, 0.09, STONE, 0.02)
    f("s", 0, 4.37, zb + 3.10, 0.07, 0.07, 0.95, IRON, 0.008)
    f("s", 0, 4.37, zb + 3.25, 0.48, 0.065, 0.07, IRON, 0.008)
    for s in (-1, 1):
        turn([(0, 0), (0.15, 0), (0.15, 0.10), (0.08, 0.16), (0.17, 0.32), (0.10, 0.48), (0, 0.55)], STONE, (s * 2.72, -4.36, h + 0.66), segs=12)
    turn([(0, 0.60), (0.10, 0.60), (0.19, 0.50), (0.23, 0.22), (0.33, 0.0), (0.29, 0.0), (0.0, 0.40)], "MAT_ChurchBronze", (0, -4.37, zb + 0.62), segs=18)
    f("s", 0, 4.37, zb + 1.30, 0.98, 0.10, 0.14, TIMBER, 0.02)
    for hole in side:
        opening("e", hole, x, "reixa", cols=1, glass="MAT_StainedBlue")
        opening("w", hole, x, "reixa", cols=1, glass="MAT_StainedAmber")
    for s in (-1, 1):
        for yy in (-0.0, 3.6):
            add(loft([[(s * a, yy - 0.3, z), (s * a, yy + 0.3, z), (s * (x - 0.1), yy + 0.3, z), (s * (x - 0.1), yy - 0.3, z)]
                      for a, z in ((x + 0.75, 0), (x + 0.62, 1.8), (x + 0.10, 3.3))], "Contrafort", WHITE))
            solid((0.7, 0.6, 2.4), (s * (x + 0.33), yy, 1.2))
    # Absis baix, sòcol, graó i bancs.
    turn([(0, 0), (1.9, 0), (1.86, 2.9), (2.02, 2.95), (2.02, 3.05), (0.2, 3.95), (0, 3.95)], WHITE, (0, 4.5, 0), segs=28)
    turn([(1.86, 3.02), (2.08, 3.02), (0.25, 4.02), (0.12, 4.02)], ROOF, (0, 4.5, 0.02), segs=28)
    solid((3.2, 1.7, 3.2), (0, 5.4, 1.6))
    steps("s", 0, 4.6, 2.6, 2, 0.13, 0.36)
    for s in (-1, 1):
        box((1.0, 0.42, 0.44), (s * 2.2, -4.85, 0.22), STONE, 0.04)


@asset("KC_Pajar", "Pallissa de pedra mig sense teulada", "ruina", "rural")
def pajar():
    x0, x1, y0, y1, h = -5.5, 5.5, -3.2, 3.2, 3.6
    split = 0.4
    top, yr = gable_x(P, x0, split - 0.3, y0, y1, h + 0.1, 1.5, RUBBLE, courses=4, sag=0.13)
    south = [(-3.0, 1.45, 2.4, 2.9)]
    body(x0, split, y0, y1, h, {"s": south, "n": [(-3.0, 2.0, 0.5, 0.8)], "w": [(0, 4.0 - 0.9, 0.9, 0.9)]}, {"w": (top(h), (yr,))}, 0.5, "snw", mat=RUBBLE, bevel=0.05, collide=False)
    js, ms = jag(4, -1.9, 0.0, split, x1)
    jn, mn = jag(8, -1.2, 0.2, split, x1)
    je, me = jag(2, -1.0, 1.0, y0 + 0.025, y1 - 0.025)
    add(wall("s", split, x1, 0, h, -y0 - 0.5, -y0, RUBBLE, [(3.0, 1.2, 1.1, 1.0)], js, 0.05, ms))
    add(wall("n", split, x1, 0, h, y1 - 0.5, y1, RUBBLE, (), jn, 0.05, mn))
    add(wall("e", y0 + 0.025, y1 - 0.025, 0, 2.7, x1 - 0.5, x1, RUBBLE, (), je, 0.05, me))
    f("s", -3.0, 2.97, 3.04, 3.1, 0.55, 0.28, TIMBER, 0.03)
    f("s", 3.0, 2.95, 1.76, 1.5, 0.56, 0.14, TIMBER, 0.02)
    for s, c in (((1.3, 0.5, 3.6), (-4.85, -2.95, 1.8)), ((2.2, 0.5, 3.6), (-0.7, -2.95, 1.8)), ((5.1, 0.5, 2.6), (2.95, -2.95, 1.3)),
                 ((11, 0.5, 3.4), (0, 2.95, 1.7)), ((0.5, 5.4, 3.6), (-5.25, 0, 1.8)), ((0.5, 5.4, 2.4), (5.25, 0, 1.2))):
        solid(s, c)
    anchor("door", (-3.0, -3.2, 0), 0, 2.4, 2.9)
    # Batent penjant, bigues caigudes, palla i runa.
    with group((-4.15, -3.28, 0.06), (0, 0.04, -2.0)):
        leaf("s", 0.6, 0.0, 0, 1.15, 2.6, "MAT_KcPlanksGrey", "taulons")
    bar((split - 0.4, 0, 5.05), (4.4, 0.15, 4.0), 0.20, 0.24, TIMBER, 0.02)
    bar((4.4, 0.15, 4.1), (4.6, 0.3, 0.0), 0.20, 0.20, TIMBER, 0.02)
    for i, x in enumerate((1.0, 1.9, 2.8)):
        z = 4.88 - 0.23 * (x - 0.4)
        bar((x, 0.0, z), (x + 0.1, -2.95, 3.15 - 0.45 * i), 0.10, 0.13, TIMBER, 0.012)
    bar((1.6, 0.05, 4.65), (1.9, 2.95, 3.2), 0.10, 0.13, TIMBER, 0.012)
    bar((3.9, 2.4, 0.2), (2.2, -0.6, 1.9), 0.10, 0.13, TIMBER, 0.012)
    debris(2.9, 1.0, 1.6, 0.8, 6, 18, (RUBBLE, "MAT_RoofTile", RUBBLE))
    debris(4.6, -3.7, 0.9, 0.30, 9, 8, (RUBBLE, RUBBLE, "MAT_RoofTile"))
    for i, (x, y, z, r) in enumerate(((-1.0, 1.7, 0, 0.1), (-1.1, 0.95, 0, -0.1), (-1.05, 1.4, 0.44, 0.2), (-4.0, 1.6, 0, 1.5))):
        cushion((1.05, 0.55, 0.44), (x, y, z + 0.22), STRAW, 0.12, (0, 0, r), 0.07, 0.02, 8, seed=i)


@asset("KC_Aljibe", "Aljub de volta", "edifici", "rural", budget=8000)
def aljibe():
    r, y0, y1, z = 1.9, -3.4, 3.4, 1.0
    arc = [(r * cos(pi * i / 14), z + r * 0.86 * sin(pi * i / 14)) for i in range(15)]
    n = 14
    rings_ = []
    for k in range(n + 1):
        yy = y0 + (y1 - y0) * k / n
        rings_.append([(r, yy, 0)] + [(a * (1 + 0.012 * sin(yy * 2 + i)), yy, b + 0.025 * noise.noise(Vector((a, yy * 0.9, b)))) for i, (a, b) in enumerate(arc)] + [(-r, yy, 0)])
    obj = add(loft(rings_, "Volta", WHITE))
    L._shade(obj, 40.0)
    # Testers amb portella, cornisa que segueix la corba i respirall.
    for yy, s in ((y0, -1), (y1, 1)):
        for i in range(14):
            (a0, b0), (a1, b1) = arc[i], arc[i + 1]
            bar((a0 * 1.05, yy - s * 0.1, z + (b0 - z) * 1.05), (a1 * 1.05, yy - s * 0.1, z + (b1 - z) * 1.05), 0.34, 0.17, STONE, 0.02)
        for sx in (-1, 1):
            box((0.22, 0.34, z), (sx * r * 1.03, yy - s * 0.1, z / 2), STONE, 0.02)
    doorway("s", 0, 3.42 + 0.22, 0.9, 1.45, depth=0.12, style="taulons")
    box((1.7, 0.30, 1.9), (0, -3.42, 0.95), WHITE, 0.04)
    box((0.5, 0.5, 0.5), (0, 1.2, 2.75), WHITE, 0.05)
    box((0.7, 0.7, 0.09), (0, 1.2, 3.03), STONE, 0.02)
    solid((3.9, 6.9, 2.1), (0, 0, 1.05))
    solid((2.4, 6.9, 0.55), (0, 0, 2.35))
    # Abeurador, canaló i bassa de decantació.
    for s_, c in (((2.3, 0.16, 0.6), (3.2, -2.6, 0.3)), ((2.3, 0.16, 0.6), (3.2, -1.8, 0.3)), ((0.16, 0.66, 0.6), (2.13, -2.2, 0.3)), ((0.16, 0.66, 0.6), (4.27, -2.2, 0.3)), ((2.0, 0.66, 0.2), (3.2, -2.2, 0.1))):
        box(s_, c, STONE, 0.03)
    solid((2.3, 0.96, 0.6), (3.2, -2.2, 0.3))
    pipe([(1.85, -2.2, 1.0), (2.5, -2.2, 1.0), (2.55, -2.2, 0.72)], 0.035, IRON, 0.1, 8)
    box((2.0, 0.5, 0.14), (-2.9, 0.6, 0.86), STONE, 0.02, (0, -0.06, 0))
    for x in (-3.6, -2.6):
        box((0.26, 0.46, 0.80), (x, 0.6, 0.40), STONE, 0.04)
    for s in (-1, 1):
        for i in range(9):
            stone((0.42, 0.26, 0.24), (s * 2.02, -2.9 + i * 0.72, 0.12), i + 20 * s)


@asset("KC_Noria", "Sènia de regar", "infra", "rural", budget=12000)
def noria():
    R, w, cz = 2.6, 0.85, 2.55
    for s in (-1, 1):
        yy = s * 1.05
        add(loft([[(-hw, yy - 0.28, z), (hw, yy - 0.28, z), (hw, yy + 0.28, z), (-hw, yy + 0.28, z)] for hw, z in ((1.25, 0), (1.0, 1.1), (0.42, cz - 0.1), (0.40, cz + 0.12))], "Pilar", RUBBLE))
        L._finish_part(P[-1], RUBBLE, 0.05, 1)
        box((0.95, 0.66, 0.14), (0, yy, cz + 0.19 - 0.02), STONE, 0.03)
        cyl(0.20, 0.20, (0, s * 0.70, cz + 0.42), IRON, (pi / 2, 0, 0), 16, 0.02)
        box((0.44, 0.40, 0.26), (0, yy, cz + 0.36), TIMBER, 0.03)
        solid((2.2, 0.56, 1.6), (0, yy, 0.8))
        solid((1.0, 0.56, 1.1), (0, yy, 2.15))
    c = Vector((0, 0, cz + 0.42))
    cyl(0.10, 2.5, c, IRON, (pi / 2, 0, 0), 14)
    n = 16
    for s in (-1, 1):
        y = s * w / 2
        pts = [c + Vector((R * cos(tau * i / n), y, R * sin(tau * i / n))) for i in range(n)]
        for i in range(n):
            if (s, i) not in ((1, 3), (1, 4)):
                bar(pts[i], pts[(i + 1) % n], 0.05, 0.16, "MAT_KcPlanksGrey", 0.008)
            if i % 2 == 0 and (s, i) != (1, 4):
                bar(c + Vector((0, y, 0)), pts[i], 0.07, 0.08, "MAT_KcPlanksGrey", 0.01)
        ring(1.35, 0.028, c + Vector((0, y, 0)), IRON, (pi / 2, 0, 0), 32, 6)
        cyl(0.26, 0.07, c + Vector((0, y, 0)), IRON, (pi / 2, 0, 0), 16, 0.01)
    for i in range(n):
        a = tau * i / n
        q = c + Vector((R * cos(a), 0, R * sin(a)))
        if i in (3, 11):
            continue
        with group(q, (0, -a, 0)):
            box((0.06, w - 0.02, 0.30), (0.0, 0, 0), "MAT_KcPlanks", 0.006)
            box((0.24, w - 0.10, 0.03), (0.10, 0, -0.13), "MAT_KcPlanks", 0.004)
            for s in (-1, 1):
                box((0.24, 0.025, 0.26), (0.10, s * (w / 2 - 0.07), 0.0), "MAT_KcPlanks", 0.004)
    solid((3.0, 0.9, 4.4), (0, 0, 2.6))
    # Sèquia: caixer de pedra per sota de la roda i aqüeducte elevat al costat.
    for s in (-1, 1):
        box((8.4, 0.30, 0.55), (0, s * 1.48, 0.275), STONE, 0.04)
        solid((8.4, 0.3, 0.55), (0, s * 1.48, 0.275))
    box((8.3, 2.66, 0.10), (0, 0, 0.05), "MAT_KcEarth", 0.0)
    for x in (2.75, 4.0):
        box((0.42, 0.55, 1.75), (x, 2.15, 0.875), STONE, 0.05)
        solid((0.42, 0.55, 1.75), (x, 2.15, 0.875))
    box((2.0, 0.66, 0.10), (3.35, 2.15, 1.80), "MAT_KcPlanksGrey", 0.01)
    for s in (-1, 1):
        box((2.0, 0.06, 0.26), (3.35, 2.15 + s * 0.30, 1.96), "MAT_KcPlanksGrey", 0.01)


@asset("KC_NaveAgricola", "Magatzem de la cooperativa agrícola", "edifici", "rural")
def nave_agricola():
    x, y0, y1, h, rise = 6.5, -9.0, 9.0, 5.0, 1.9
    slope = rise / x
    top = lambda u: (x - abs(u)) * slope
    south = [(0, 2.1, 4.2, 4.2), (-4.7, 1.15, 1.0, 2.3), (4.6, 1.8, 1.5, 1.2)]
    side = [(v, 3.7, 2.2, 0.9) for v in (-6.75, -2.25, 2.25, 6.75)]
    body(-x, x, y0, y1, h, {"s": south, "e": side, "w": side, "n": [(0, 3.7, 3.0, 0.9)]}, {"s": (top, (0,)), "n": (top, (0,))}, 0.35)
    for face in "ew":
        for i, hole in enumerate(side):
            opening(face, hole, x, "", 0, 4, 1, glass="MAT_GlassDirty", frame="MAT_KcMetalGrey", depth=0.2)
        for v in (-8.8, -4.5, 0, 4.5, 8.8):
            f(face, v, x + 0.10, h / 2, 0.40, 0.30, h, CONCRETE, 0.02)
        f(face, 0, x + 0.03, 0.45, 18.0, 0.12, 0.9, TRIM, 0.02)
    opening("n", (0, 3.7, 3.0, 0.9), 9.0, "", 0, 5, 1, glass="MAT_GlassDirty", frame="MAT_KcMetalGrey")
    # Portalada corredissa mig oberta, porta i finestra d'oficina.
    f("s", 0, 8.72, 2.1, 4.2, 0.04, 4.2, DARK, 0.0)
    for i in range(2):
        cx = -1.35 if i == 0 else 3.05
        for k in range(9):
            f("s", cx - 1.05 + 0.2625 * k, 9.10, 2.1, 0.05, 0.05, 4.1, PAINT, 0.0)
        f("s", cx, 9.07, 2.1, 2.2, 0.04, 4.15, PAINT, 0.006)
        for z in (0.15, 2.1, 4.05):
            f("s", cx, 9.12, z, 2.2, 0.06, 0.14, PAINT, 0.01)
    f("s", 0.9, 9.07, 4.33, 6.8, 0.22, 0.12, STEEL, 0.01)
    doorway("s", -4.7, 9.0, 1.0, 2.3, style="xapa", surround=None, mat="MAT_KcMetalGrey")
    f("s", -4.7, 9.25, 2.46, 1.6, 0.6, 0.10, CONCRETE, 0.02)
    anchor("door", (0.75, -9.0, 0), 0, 2.0, 4.1)
    # Teulada de fibrociment: planxes amb onda, claraboies i una de caiguda.
    n = 8
    length = (x + 0.35) * (1 + slope ** 2) ** 0.5
    for s in (-1, 1):
        for i in range(n):
            yy = y0 - 0.2 + (y1 - y0 + 0.4) * (i + 0.5) / n
            for k in range(2):
                if (s, i, k) == (1, 5, 0):
                    continue
                t = 0.25 + 0.5 * k
                mat = "MAT_GlassDirty" if (i % 3 == 1 and k == 1) else "MAT_KcConcreteStained" if (i + k) % 4 else "MAT_KcCorrugatedZinc"
                px = s * (x + 0.35) * (1 - t)
                pz = h + rise + 0.10 - abs(px) * slope + 0.02 * k
                obj = corrugated((y1 - y0 + 0.4) / n - 0.01, length / 2 + 0.10, (0, 0, 0), mat, pitch=0.30, amp=0.03, thick=0.012, seed=i)
                obj.matrix_world = Matrix.Translation((px, yy, pz)) @ Matrix.Rotation(s * (pi / 2 + atan(slope)), 4, "Y") @ Matrix.Rotation(pi / 2, 4, "Z")
        for t in (0.02, 0.35, 0.68, 0.97):
            px = s * (x + 0.2) * (1 - t)
            bar((px, y0 + 0.02, h + rise - 0.03 - abs(px) * slope), (px, y1 - 0.02, h + rise - 0.03 - abs(px) * slope), 0.10, 0.12, RUST, 0.0)
        add(tube([(s * (x + 0.42), y0 - 0.2, h - 0.02), (s * (x + 0.42), y1 + 0.2, h - 0.06)], 0.09, ZINC, 1, 8))
    box((0.55, 18.5, 0.06), (0, 0, h + rise + 0.17), "MAT_KcCorrugatedZinc", 0.01)
    signboard("s", 0.0, 9.0, 5.35, 6.6, 0.75, "COOPERATIVA AGRÍCOLA", "MAT_KcSignWhite", "MAT_KcSignGreen", 0.36)
    downpipe("e", -8.4, x + 0.05, h - 0.1)
    downpipe("w", 8.4, x + 0.05, h - 0.1)
    # Moll de càrrega amb caixes i sacs.
    box((3.0, 1.5, 0.75), (4.9, -9.85, 0.375), CONCRETE, 0.03)
    solid((3.0, 1.5, 0.75), (4.9, -9.85, 0.375))
    for i, (cx, cy, cz, r) in enumerate(((4.2, -9.7, 0.75, 0.1), (5.0, -9.6, 0.75, -0.2), (4.6, -9.65, 1.07, 0.3))):
        crate(cx, cy, cz, r)
    for i, (cx, cy, r) in enumerate(((5.9, -9.5, 0.2), (5.8, -10.0, -0.3))):
        cushion((0.75, 0.45, 0.24), (cx, cy, 0.87), "MAT_KcSandbag", 0.35, (0, 0, r), 0.09, 0.012, 8, seed=i)
    window(P, "s", 4.6, 1.8, 1.5, 1.2, 8.80, "MAT_GlassDirty", "MAT_KcMetalGrey", 3, 1, CONCRETE)
    grille(P, "s", 4.6, 9.04, 1.8, 1.56, 1.3)




def crate(x, y, z, yaw=0.0, w=0.60, d=0.42, h=0.32, mat="MAT_KcPlanks"):
    """Caixa de fruita de llistons."""
    with group((x, y, z), (0, 0, yaw)):
        for sx in (-1, 1):
            for sy in (-1, 1):
                box((0.04, 0.04, h), (sx * (w / 2 - 0.02), sy * (d / 2 - 0.02), h / 2), mat, 0.0)
        for k in range(3):
            zz = 0.05 + k * (h - 0.1) / 2
            for s in (-1, 1):
                box((w, 0.012, 0.07), (0, s * (d / 2 + 0.006), zz), mat, 0.0)
                box((0.012, d - 0.01, 0.07), (s * (w / 2 + 0.006), 0, zz), mat, 0.0)
        box((w - 0.02, d - 0.02, 0.015), (0, 0, 0.02), mat, 0.0)
