"""Deixalles (segona part): esquelets, tombes, taques, teranyines, nius, sorra i rates."""
import random
from math import cos, pi, sin, tau

import bmesh
from mathutils import Vector

import furn_bones as B
import mansion_builder_lib as L
from furn_lib import P, add, bar, box, cushion, cyl, group, pipe, ring, sheet, turn
from pilot_car import loft, new_object
from res_runa_lib import (RUST, blob, bones, boot, dome, film, ground, hollow, jag, lump, n3, plank, plate, rag, shirt, skeleton_pose, strew, terrain, timber,
                          trouser)

FAMILY = "runa"
DEAD = ["mort", "abandonat", "interior"]


def _dress(spine, face, legs, hip, shirt_mat, pants, seed, shoes=True, hem=0.06):
    shirt(spine, face, shirt_mat, seed, hem=hem)
    for sd, (kn, an, toe) in legs.items():
        side = hip[sd]
        short = 0.94 if sd > 0 else 0.72
        a = Vector(kn).lerp(Vector(an), short)
        trouser([side, Vector(side).lerp(Vector(kn), 0.5), kn, Vector(kn).lerp(a, 0.5), a], 0.082, 0.055, pants, seed + sd, 0.6, 0.06)
        if shoes:
            boot(an, toe, seed=seed + sd, up=(0, 0, 1) if abs((Vector(toe) - Vector(an)).normalized().z) < 0.75 else (0, -1, 0.2))


def skeleton_sitting():
    """Assegut a terra amb l'esquena a la paret (pla del darrere a l'origen)."""
    sp = [(0.0, -0.20, 0.115), (0.0, -0.135, 0.28), (0.01, -0.105, 0.45), (0.03, -0.12, 0.60), (0.05, -0.155, 0.70)]
    legs = {1: ((0.24, -0.62, 0.34), (0.20, -0.92, 0.105), (0.25, -1.10, 0.10)), -1: ((-0.17, -0.63, 0.105), (-0.24, -1.04, 0.10), (-0.32, -1.08, 0.28))}
    arms = {1: (None, (0.30, -0.22, 0.42), (0.27, -0.42, 0.40)), -1: (None, (-0.24, -0.16, 0.36), (-0.33, -0.33, 0.045))}
    skeleton_pose(sp, (0.05, -1, 0.05), (0.28, -0.62, 0.75), (0.15, -0.75, -0.62), arms, legs, 3)
    _dress(sp, (0.05, -1, 0.05), legs, {1: (0.09, -0.22, 0.13), -1: (-0.09, -0.22, 0.12)}, "MAT_RvCanvasSand", "MAT_RvTweedBrown", 3)
    # Ampolla que li va caure de la mà
    turn([(0, 0), (0.034, 0), (0.036, 0.012), (0.036, 0.15), (0.030, 0.18), (0.014, 0.21), (0.012, 0.26), (0.015, 0.265), (0.015, 0.275), (0, 0.275)], "MAT_FnGlassGreen", (-0.50, -0.36, 0.036), (pi / 2, 0, 2.0), 16)
    film(0.0, -0.32, 0.34, 0.26, 3, 0.003)
    ground(-0.006, walls=[((0, 0, 0), (0, 1, 0))])


def skeleton_lying():
    """Estirat de costat a terra, amb un braç allargat cap endavant."""
    sp = [(0.0, 0.16, 0.105), (0.03, 0.02, 0.10), (0.02, -0.14, 0.105), (-0.03, -0.30, 0.10), (-0.07, -0.41, 0.09)]
    face = (1, -0.05, 0.42)
    legs = {1: ((0.36, 0.42, 0.06), (0.14, 0.78, 0.05), (0.27, 0.90, 0.05)), -1: ((0.18, 0.56, 0.12), (-0.08, 0.92, 0.055), (0.06, 1.06, 0.055))}
    arms = {1: ((0.05, -0.36, 0.03), (0.30, -0.46, 0.028), (0.50, -0.62, 0.024)), -1: ((-0.03, -0.26, 0.24), (0.20, -0.10, 0.12), (0.34, -0.28, 0.03))}
    skeleton_pose(sp, face, (-0.30, -1, 0.05), (1, -0.25, 0.35), arms, legs, 5)
    _dress(sp, face, legs, {1: (0.03, 0.20, 0.06), -1: (0.02, 0.20, 0.17)}, "MAT_RvCanvasBlue", "MAT_RvCanvasOlive", 5, hem=0.04)
    film(0.12, 0.0, 0.40, 0.60, 6, 0.003)
    # Motxilla al costat
    with group((-0.42, 0.05, 0.0), (0, 0, 0.5)):
        lump(0.17, 0.12, 0.20, (0, 0, 0), "MAT_RvCanvasOlive", 8, (0, 0, 0), 18, 9, 0.12, 0.45, 1.8, 0.05)
        lump(0.10, 0.06, 0.07, (0.0, -0.125, 0.03), "MAT_RvCanvasOlive", 9, (0, 0, 0), 12, 7, 0.10, 0.5)
        for s in (-1, 1):
            pipe([(s * 0.06, 0.09, 0.24), (s * 0.08, 0.17, 0.15), (s * 0.07, 0.14, 0.03)], 0.011, "MAT_FnLeather", 0.06, 6, 3)
    ground(-0.006)


def skeleton_bed():
    """Al llit: catre de ferro, matalàs, coixí i l'ossamenta mig tapada per la manta."""
    I = "MAT_FnIron"
    w, l = 0.88, 1.92
    for y, h in ((-l / 2, 0.72), (l / 2, 0.98)):
        pipe([(-w / 2, y, 0.005), (-w / 2, y, h - 0.12), (-w / 2 + 0.12, y, h), (w / 2 - 0.12, y, h), (w / 2, y, h - 0.12), (w / 2, y, 0.005)], 0.016, I, 0.10, 10, 5)
        pipe([(-w / 2, y, 0.44), (w / 2, y, 0.44)], 0.010, I, 0, 8, 1)
        for i in range(5):
            x = -w / 2 + w * (i + 1) / 6
            pipe([(x, y, 0.44), (x, y, h - 0.004)], 0.007, I, 0, 7, 1)
        for x in (-w / 2, w / 2):
            turn([(0, 0), (0.021, 0), (0.024, 0.02), (0.018, 0.035), (0, 0.035)], "MAT_FnRubber", (x, y, 0.0), segs=12)
    for x in (-w / 2 + 0.01, w / 2 - 0.01):
        box((0.028, l, 0.045), (x, 0, 0.345), I, 0.004)
    for i in range(10):
        box((w - 0.03, 0.035, 0.014), (0, -l / 2 + l * (i + 0.5) / 10, 0.346), I, 0.0)
    cushion((0.85, 1.86, 0.13), (0, 0, 0.42), "MAT_FnTicking", 0.06, r=0.05, wrinkle=0.010, n=14, seed=3, sag=0.035)
    cushion((0.56, 0.34, 0.11), (0.02, 0.74, 0.515), "MAT_FnLinen", 0.5, (0.12, 0, 0.05), 0.05, 0.010, 12, seed=5, sag=0.05)
    z = 0.505
    sp = [(0.0, -0.06, z + 0.035), (0.0, 0.10, z + 0.03), (0.0, 0.28, z + 0.045), (0.01, 0.46, z + 0.055), (0.02, 0.57, z + 0.075)]
    face = (0.05, 0, 1)
    legs = {1: ((-0.13, -0.46, z + 0.03), (-0.10, -0.84, z + 0.02), (-0.13, -0.86, z + 0.18)), -1: ((0.13, -0.46, z + 0.03), (0.11, -0.84, z + 0.02), (0.15, -0.86, z + 0.18))}
    arms = {1: (None, (-0.27, 0.27, z + 0.03), (-0.08, 0.13, z + 0.165)), -1: (None, (0.26, 0.24, z + 0.03), (0.28, -0.01, z + 0.03))}
    skeleton_pose(sp, face, (0.12, 1, 0.12), (0.35, -0.12, 1), arms, legs, 7, 0.095)
    shirt(sp, face, "MAT_FnSheet", 7, hem=0.02, d=0.12)
    # Manta: baixa pels costats i marca les cames

    def cover(u, v):
        x = (u - 0.5) * 1.22
        y = -0.90 + 0.98 * v
        body = 0.10 * max(0, 1 - ((abs(x) - 0.12) / 0.13) ** 2) * (1 - 0.35 * v) + (0.13 * max(0, 1 - ((y + 0.84) / 0.10) ** 2) * max(0, 1 - ((abs(x) - 0.13) / 0.10) ** 2))
        top = 0.508 + max(0, body) + 0.010 * sin(x * 16 + y * 5)
        edge = 0.462
        if abs(x) > edge:
            return ((edge + 0.02 + 0.02 * sin(y * 12)) * (1 if x > 0 else -1), y + 0.03 * sin(u * 9), 0.50 - (abs(x) - edge) * 1.7)
        return (x, y - 0.05 * sin(u * 5), top)
    rag(cover, 26, 20, "MAT_FnBlanketWard", 0.008, 4, 0.03, 0.010)
    ground()


def skeleton_chair():
    """Assegut en una cadira de braços, amb la jaqueta feta parracs."""
    W, V = "MAT_FnWalnut", "MAT_FnVinylGreen"
    for s in (-1, 1):
        timber((s * 0.27, -0.24, 0.0), (s * 0.27, -0.25, 0.64), 0.038, 0.042, W, 3, 0.0, (False, False))
        timber((s * 0.27, 0.30, 0.0), (s * 0.26, 0.24, 0.45), 0.036, 0.042, W, 4, 0.0, (False, False))
        timber((s * 0.26, 0.24, 0.42), (s * 0.25, 0.36, 1.00), 0.034, 0.040, W, 5, 0.0, (False, False))
        pipe([(s * 0.27, -0.29, 0.655), (s * 0.285, -0.10, 0.668), (s * 0.262, 0.27, 0.640)], 0.021, W, 0.2, 8, 3)
        box((0.022, 0.50, 0.06), (s * 0.262, 0.0, 0.395), W, 0.004)
    for y in (-0.235, 0.245):
        box((0.50, 0.022, 0.06), (0, y, 0.394), W, 0.004)
    cushion((0.51, 0.50, 0.085), (0, -0.005, 0.455), V, 0.4, r=0.035, wrinkle=0.006, n=7, piping=V, sag=0.035)
    with group((0, 0.285, 0.75), (-0.20, 0, 0)):
        cushion((0.46, 0.055, 0.44), (0, 0, 0), V, 0.0, r=0.026, wrinkle=0.005, n=6)
    box((0.49, 0.026, 0.05), (0, 0.355, 0.985), W, 0.008, (-0.2, 0, 0))
    z = 0.535
    sp = [(0.0, 0.08, z), (0.0, 0.14, z + 0.16), (-0.01, 0.17, z + 0.33), (-0.03, 0.14, z + 0.47), (-0.05, 0.09, z + 0.56)]
    legs = {1: ((0.14, -0.33, z + 0.01), (0.16, -0.38, 0.105), (0.19, -0.56, 0.10)), -1: ((-0.13, -0.34, z + 0.01), (-0.12, -0.50, 0.105), (-0.17, -0.67, 0.10))}
    arms = {1: (None, (0.275, 0.05, 0.705), (0.275, -0.20, 0.695)), -1: (None, (-0.30, 0.08, 0.74), (-0.36, -0.06, 0.50))}
    skeleton_pose(sp, (0, -1, 0.08), (-0.38, -0.50, 0.78), (0.0, -0.8, -0.6), arms, legs, 9, 0.070)
    _dress(sp, (0, -1, 0.08), legs, {1: (0.09, 0.05, z + 0.015), -1: (-0.09, 0.05, z + 0.015)}, "MAT_FnVinylBlack", "MAT_RvDenim", 9, hem=0.0)
    ground()


def bone_heap():
    """Munt d'ossos amb tres calaveres, sobre terra fosca."""
    rng = random.Random(4)
    fn = dome(0.52, 0.42, 0.20, 5, 0.2)
    terrain(fn, -0.62, 0.62, -0.52, 0.52, 18, 16, "MAT_FnSoil")
    with bones(0.08):
        for i in range(34):
            q, r = rng.uniform(0, tau), rng.random() ** 0.6
            x, y, a = cos(q) * r * 0.48, sin(q) * r * 0.38, rng.uniform(0, pi)
            h = rng.uniform(0.12, 0.21)
            d = Vector((cos(a), sin(a), 0)) * h
            p0, p1 = Vector((x, y, 0)) - d, Vector((x, y, 0)) + d
            for p in (p0, p1):
                p.z = max(0.0, fn(p.x, p.y)) + 0.018 + 0.030 * (i % 3)
            B.long_bone(p0, p1, rng.uniform(0.008, 0.0145), i, 1.0 if i % 3 else 0.7)
        for i in range(14):
            q, r = rng.uniform(0, tau), rng.random() ** 0.5
            x, y = cos(q) * r * 0.48, sin(q) * r * 0.38
            B.rib((x, y, max(0, fn(x, y)) + 0.055), (rng.uniform(-0.3, 0.3), rng.uniform(-0.3, 0.3), rng.uniform(0, tau)), 0.10, 0.14)
        for i in range(9):
            q, r = rng.uniform(0, tau), 0.7 + 0.5 * rng.random()
            x, y = cos(q) * r * 0.5, sin(q) * r * 0.4
            B.vertebra((x, y, max(0, fn(x, y)) + 0.004), q, 0.016)
        B.skull((0.03, -0.12, 0.168), 0.25, 0.10, 0.12, seed=2)
        B.skull((-0.30, -0.26, 0.055), -0.5, 0.05, 0.35, True, seed=5)
        B.skull((0.26, 0.10, 0.150), 1.9, 0.25, -0.2, seed=7)
    ground()


def _grave(seed, cross, stones=16):
    """Tomba: monticle de terra amb pedres al voltant i una creu al cap."""
    rng = random.Random(seed)
    fn = lambda x, y: 0.24 * max(0, 1 - (abs(x / 0.46) ** 2.4 + abs(y / 1.02) ** 3.2) * (1 + 0.35 * n3(x * 2, y * 2, seed))) ** 0.7 + 0.03 * n3(x * 7, y * 7, seed) * (1 if abs(x) < 0.4 and abs(y) < 0.95 else 0) - 0.010
    terrain(fn, -0.62, 0.62, -1.2, 1.2, 18, 30, "MAT_FnSoil")
    for i in range(stones):
        q = tau * i / stones + rng.uniform(-0.1, 0.1)
        if rng.random() < 0.12:
            continue
        k = rng.uniform(0.06, 0.10)
        x, y = 0.47 * abs(cos(q)) ** 0.7 * (1 if cos(q) > 0 else -1), 1.02 * abs(sin(q)) ** 0.8 * (1 if sin(q) > 0 else -1)
        lump(k, k * 0.8, k * 0.75, (x, y, -0.006), "MAT_RvRock" if i % 3 else "MAT_FnLimestone", seed * 20 + i, (0, 0, rng.uniform(0, 6)), 10, 6, 0.28, 0.5, 1.6, angle=38)
    with group((0.0, 1.06, 0.0), (0.05, 0.04 * (-1) ** seed, 0.05)):
        if cross == "fusta":
            timber((0, 0, -0.05), (0, 0, 1.02), 0.085, 0.030, "MAT_RvWoodGrey", seed, 0.05)
            timber((-0.33, -0.032, 0.72), (0.31, -0.032, 0.755), 0.030, 0.080, "MAT_RvWoodGrey", seed + 3, 0.04)
            for z, s in ((0.70, 1), (0.725, -1), (0.75, 1), (0.775, -1)):
                pipe([(-0.055, -0.052, z - 0.03 * s), (0.055, -0.052, z + 0.03 * s), (0.058, 0.020, z + 0.03 * s), (-0.055, 0.022, z - 0.03 * s), (-0.056, -0.050, z - 0.03 * s)], 0.006, "MAT_RvRope", 0.012, 6, 2)
        elif cross == "ferro":
            pipe([(0, 0, -0.05), (0.01, 0, 0.85)], 0.014, RUST, 0, 8, 1)
            pipe([(-0.24, -0.020, 0.60), (0.25, -0.020, 0.63)], 0.013, RUST, 0, 8, 1)
            pipe([(-0.028, -0.036, 0.59), (0.032, -0.036, 0.64), (0.030, 0.018, 0.64), (-0.026, 0.018, 0.59), (-0.028, -0.034, 0.60)], 0.005, "MAT_FnSteel", 0.01, 6, 2)
        else:
            plank((-0.05, 0, -0.05), (-0.03, 0.01, 0.62), 0.24, 0.025, "MAT_FnPine", 4)
    return fn


def _helmet(loc, rot):
    with group(loc, rot):
        hollow(turn([(0.150, 0.0), (0.162, -0.004), (0.150, 0.014), (0.128, 0.03), (0.122, 0.075), (0.095, 0.120), (0.05, 0.142), (0, 0.147), (0, 0.142), (0.048, 0.137), (0.090, 0.116), (0.116, 0.073), (0.122, 0.026), (0.150, 0.0)], "MAT_RvPaintOlive", segs=26, angle=60))


def grave():
    fn = _grave(2, "fusta")
    _helmet((0.0, 1.045, 0.985), (-0.12, 0.10, 0.3))
    # Ram sec lligat
    rng = random.Random(5)
    with group((0.05, 0.42, max(0, fn(0.05, 0.42)) + 0.03), (0, 0, 0.7)):
        for i in range(10):
            a = rng.uniform(-0.25, 0.25)
            pipe([(0.0, 0.004 * i - 0.02, 0.01), (0.16, a * 0.10, 0.025 + 0.004 * i), (0.30, a * 0.36, 0.02 + 0.006 * i)], 0.003, "MAT_FnLeafDry", 0.05, 5, 2)
            lump(0.022, 0.020, 0.016, (0.31, a * 0.37, 0.010 + 0.006 * i), "MAT_RvFlowerRed" if i % 3 == 0 else "MAT_FnLeafDry", i, (0, 0.3, a), 9, 5, 0.5, 0.6, 3.5)
        ring(0.022, 0.006, (0.07, 0, 0.022), "MAT_RvRope", (0, pi / 2, 0), 12, 6)
    ground()


def grave_row():
    """Filera de tres tombes, amb creus diferents i la pala clavada."""
    for i, (x, c) in enumerate(((-1.45, "fusta"), (0.0, "ferro"), (1.45, "post"))):
        with group((x, 0.06 * (-1) ** i, 0), (0, 0, 0.05 * (i - 1))):
            _grave(4 + i, c, 13)
    with group((2.12, -0.55, -0.10), (0.12, 0.16, 0.6)):
        pipe([(0, 0, 0.28), (0.004, 0, 1.12)], 0.016, "MAT_FnPine", 0, 10, 1)
        pipe([(-0.05, 0, 1.13), (0.058, 0, 1.13)], 0.014, "MAT_FnPine", 0, 8, 1)
        sheet(lambda u, v: ((u - 0.5) * 0.20 * (1 if v > 0.25 else 0.45 + 2.2 * v), 0.018 * cos((u - 0.5) * pi) - 0.008, 0.02 + 0.28 * v), 8, 8, 0.003, RUST, 60.0)
        pipe([(0, 0.006, 0.24), (0, 0, 0.42)], 0.021, RUST, 0, 10, 1, 0.018)
    ground()


def stain():
    """Toll sec: capa fina amb la vora aixecada i esquitxos."""
    film(0, 0, 0.52, 0.38, 3, 0.0035)
    film(0.10, -0.40, 0.10, 0.16, 5, 0.0026)
    rng = random.Random(2)
    for i in range(16):
        q, r = rng.uniform(0, tau), rng.uniform(0.62, 1.0)
        k = rng.uniform(0.008, 0.035)
        x, y = cos(q) * 0.68 * r, sin(q) * 0.52 * r
        pts = blob(k * rng.uniform(1, 1.8), k, i, 10, 0.3)
        c, s = cos(q), sin(q)
        o = loft([[(x + (a * c - b * s) * m, y + (a * s + b * c) * m, z) for a, b in pts] for m, z in ((1, -0.004), (1, 0.0012 + 0.0001 * i), (0.7, 0.0025 + 0.0001 * i))], "Gota", "MAT_FnStain")
        L._shade(o, 80.0)
        add(o)


def cobweb():
    """Teranyina de racó de sostre: el vèrtex és a l'origen, amb les parets a x = 0 i al darrere (y = 0)."""
    rng = random.Random(6)
    W = "MAT_RvGlassMilk"
    o_ = Vector((0.012, -0.012, -0.012))
    anchors = [Vector(q) for q in ((0.62, -0.004, -0.02), (0.52, -0.004, -0.30), (0.30, -0.004, -0.52), (0.004, -0.02, -0.66), (0.004, -0.30, -0.50), (0.004, -0.50, -0.28), (0.02, -0.60, -0.004), (0.30, -0.50, -0.004), (0.50, -0.28, -0.004))]
    n = len(anchors)

    def spoke(i, t):
        q = o_.lerp(anchors[i % n], t)
        return q + Vector((0, 0, -0.055 * sin(pi * t)))
    for i in range(n):
        pipe([spoke(i, t / 6) for t in range(7)], 0.0011, W, 0, 3, 1)
    # Fils de travessa que fan panxa entre radi i radi
    for k in range(15):
        t = 0.10 + 0.058 * k
        for i in range(n):
            if rng.random() < 0.08 + 0.010 * k:
                continue
            a, b = spoke(i, t + rng.uniform(-0.015, 0.015)), spoke(i + 1, t + rng.uniform(-0.015, 0.015))
            c = (a + b) / 2
            c = c + (o_ - c) * 0.13 + Vector((0, 0, -0.018 * t))
            pipe([a, a.lerp(c, 0.62) + (c - (a + b) / 2) * 0.25, c, b.lerp(c, 0.62) + (c - (a + b) / 2) * 0.25, b], 0.0008, W, 0, 3, 1)
    # Fils solts que pengen
    for i, (k, t) in enumerate(((2, 0.9), (4, 0.75), (8, 0.8), (0, 0.6))):
        a = spoke(k, t)
        pipe([a, a + Vector((0.01, -0.01, -0.10)), a + Vector((0.02 * (-1) ** i, -0.01, -0.20 - 0.05 * i))], 0.0011, W, 0.03, 3, 2)


def nest():
    """Niu de branquillons amb tres ous."""
    rng = random.Random(3)
    turn([(0, 0.0), (0.10, 0.0), (0.155, 0.030), (0.172, 0.075), (0.150, 0.092), (0.115, 0.065), (0.07, 0.038), (0, 0.030)], "MAT_FnBark", segs=20)
    for i in range(110):
        q = rng.uniform(0, tau)
        r = rng.uniform(0.115, 0.185)
        span = rng.uniform(0.35, 1.0) * (1 if rng.random() < 0.5 else -1)
        z = rng.uniform(0.012, 0.098) if r < 0.16 else rng.uniform(0.012, 0.075)
        dz = rng.uniform(-0.02, 0.03)
        pts = [(cos(q + span * t) * r * (1 + 0.14 * t * t * (1 if i % 5 == 0 else 0)), sin(q + span * t) * r * (1 + 0.14 * t * t), max(0.004, z + dz * t)) for t in (0, 0.34, 0.67, 1.0)]
        pipe(pts, rng.uniform(0.0016, 0.0034), ("MAT_FnBark", "MAT_RvWoodGrey", "MAT_RvStraw")[i % 3], 0, 4, 1)
    for i, (x, y) in enumerate(((-0.026, 0.010), (0.028, 0.018), (0.004, -0.030))):
        turn([(0, -0.024), (0.011, -0.021), (0.0175, -0.009), (0.018, 0.002), (0.0135, 0.016), (0.006, 0.025), (0, 0.027)], "MAT_RvIvory", (x, y, 0.056), (pi / 2 - 0.2, 0.2 * i, 2.1 * i), 14, smooth=2)
    # Plomes
    for i, (x, y, a) in enumerate(((0.19, -0.10, 0.6), (-0.17, 0.14, 2.6))):
        with group((x, y, 0.006 + 0.004 * i), (0, 0.05, a)):
            sheet(lambda u, v: ((u - 0.5) * 0.12, (v - 0.5) * 0.026 * sin(pi * min(1, u * 0.9 + 0.12)), 0.010 * u * u + 0.003 * abs(v - 0.5)), 10, 2, 0.0008, "MAT_RvKnitGrey")
            pipe([(-0.085, 0, 0.001), (0, 0, 0.003), (0.055, 0, 0.011)], 0.0011, "MAT_RvIvory", 0, 4, 1)


def wasp_nest():
    """Vesper de paper penjat del sostre."""
    rows = []
    prof = [(0.018, 0.0), (0.022, -0.02), (0.05, -0.035), (0.098, -0.070), (0.122, -0.120), (0.124, -0.175), (0.105, -0.230), (0.068, -0.275), (0.032, -0.298), (0.022, -0.296), (0.020, -0.270)]
    from pilot_car import catmull
    pts = catmull([Vector((a, b, 0)) for a, b in prof], 4)
    n = 26
    for j, q in enumerate(pts):
        ridge = 0.0045 * (j % 3 == 0) + 0.002 * (j % 3 == 1)
        rows.append([(cos(tau * i / n) * (q.x * (1 + 0.10 * n3(cos(tau * i / n) * 1.6, sin(tau * i / n) * 1.6, q.y * 8)) + ridge), sin(tau * i / n) * (q.x * (1 + 0.10 * n3(cos(tau * i / n) * 1.6, sin(tau * i / n) * 1.6, q.y * 8)) + ridge), q.y + 0.004 * n3(i * 0.8, j)) for i in range(n)])
    o = loft(rows, "Vesper", "MAT_FnPaperOld")
    L._shade(o, 28.0)
    add(o)
    turn([(0, 0), (0.055, 0), (0.040, -0.008), (0.024, -0.020), (0, -0.022)], "MAT_FnPaperOld", segs=16)
    cyl(0.019, 0.004, (0, 0, -0.284), "MAT_FnShadow", segs=14)
    for i in range(5):
        q = 1.3 * i
        k = (0.121, -0.15 - 0.02 * i) if i < 3 else (0.075, -0.275)
        with group((cos(q) * k[0] * 1.05, sin(q) * k[0] * 1.05, k[1]), (0, 0, q + pi / 2)):
            pipe([(-0.010, 0, 0), (-0.002, 0, 0.003), (0.001, 0, 0.003), (0.008, 0, 0.002)], 0.0028, "MAT_RvPlasticYellow" if i % 2 else "MAT_FnInk", 0, 6, 1, 0.0022)


def guano():
    """Guano acumulat sota un joquer, amb plomes i closques."""
    fn = dome(0.42, 0.34, 0.075, 7, 0.45)
    terrain(fn, -0.52, 0.52, -0.44, 0.44, 26, 22, "MAT_RvGypsum")
    rng = random.Random(9)
    for i in range(46):
        q, r = rng.uniform(0, tau), rng.random() ** 0.6 * 1.25
        x, y = cos(q) * r * 0.42, sin(q) * r * 0.34
        k = rng.uniform(0.010, 0.028)
        lump(k * 1.3, k, k * 0.55, (x, y, max(0.0, fn(x, y)) - 0.002), ("MAT_RvGypsum", "MAT_FnSalt", "MAT_RvAsh")[i % 3], i, (0.13, -0.09, q), 9, 5, 0.45, 0.4, 2.5)
    for i in range(6):
        q, r = rng.uniform(0, tau), 0.2 + 0.7 * rng.random()
        x, y = cos(q) * r * 0.45, sin(q) * r * 0.36
        with group((x, y, max(0, fn(x, y)) + 0.014), (rng.uniform(-0.1, 0.1), -0.05, rng.uniform(0, tau))):
            k = rng.uniform(0.09, 0.15)
            sheet(lambda u, v, k=k: ((u - 0.5) * k, (v - 0.5) * k * 0.22 * sin(pi * min(1, u * 0.9 + 0.12)), 0.012 * u * u + 0.003 * abs(v - 0.5)), 10, 2, 0.0008, "MAT_RvKnitGrey" if i % 2 else "MAT_FnInk")
    ground()


def sand_drift():
    """Sorra que ha entrat per una porta: cua llarga contra la paret del darrere (y = 0), amb ondes del vent."""
    def fn(x, y):
        t = -y / 1.15
        w = 1 - (abs(x + 0.15 * t) / (1.30 - 0.35 * t)) ** 2.6
        h = 0.40 * max(0, 1 - t * (1 + 0.35 * n3(x * 1.3, 2))) ** 1.7 * max(0, w) ** 0.8
        rip = 0.007 * sin((y + 0.10 * sin(x * 3) + 0.05 * n3(x * 3, y * 3)) * 62) * min(1, h * 14)
        return h + rip + 0.010 * n3(x * 3, y * 3, 4) * min(1, h * 14) - 0.004
    terrain(fn, -1.40, 1.40, -1.30, 0.0, 44, 60, "MAT_RvSand")
    rng = random.Random(4)
    for i in range(7):
        x, y = rng.uniform(-0.9, 0.9), rng.uniform(-0.75, -0.1)
        lump(0.028, 0.022, 0.016, (x, y, max(0, fn(x, y)) - 0.004), "MAT_RvRock", i, (0, 0, i), 9, 5, 0.3, 0.5)
    # Fusta i mata seca mig colgades
    plank((-0.75, -0.62, 0.03), (-0.05, -0.30, 0.17), 0.10, 0.022, "MAT_RvWoodGrey", 5)
    for i in range(16):
        q = tau * i / 16
        k = 0.12 + 0.08 * rng.random()
        pipe([(0.62, -0.32, 0.14), (0.62 + cos(q) * 0.05, -0.32 + sin(q) * 0.05, 0.22 + k * 0.4), (0.62 + cos(q) * k, -0.32 + sin(q) * k, 0.20 + k * 0.7 * rng.random())], 0.0028, "MAT_RvStraw", 0.05, 4, 2, 0.0008)
    ground()


def _rat(loc, rot, seed=0, side=True):
    """Rata morta de costat: cos, cap i anques en una sola pell; cua corba, potes encongides."""
    F_, SKIN = "MAT_RvTweedBrown" if seed % 2 else "MAT_RvKnitGrey", "MAT_RvPlasticPink"
    n = 18
    # (x, z del centre, mig ample, mig alt) del morro a la gropa
    prof = [(-0.128, 0.020, 0.003, 0.003), (-0.124, 0.021, 0.0075, 0.0065), (-0.108, 0.024, 0.0125, 0.0115), (-0.088, 0.028, 0.0175, 0.0170), (-0.068, 0.030, 0.0195, 0.0190), (-0.050, 0.030, 0.0190, 0.0185), (-0.025, 0.032, 0.0235, 0.0225),
            (0.010, 0.034, 0.0275, 0.0260), (0.045, 0.036, 0.0315, 0.0300), (0.075, 0.034, 0.0310, 0.0290), (0.096, 0.030, 0.0215, 0.0200), (0.108, 0.027, 0.0085, 0.0085), (0.111, 0.026, 0.003, 0.003)]
    with group(loc, rot):
        rows = []
        for x, z, w, h in prof:
            curl = 0.9 * max(0, x) ** 2 * 3 + 0.8 * max(0, -x - 0.05) ** 2 * 3
            rows.append([(x, cos(tau * i / n) * w - curl, 0.004 + z + sin(tau * i / n) * h + 0.0012 * n3(i * 0.9, x * 60, seed)) for i in range(n)])
        o = loft(rows, "Rata", F_)
        L._shade(o, 80.0)
        add(o)
        pts = [(0.106, -0.034, 0.028), (0.135, -0.052, 0.012), (0.165, -0.040, 0.0045), (0.20, -0.005, 0.004), (0.235, -0.010, 0.004), (0.255, -0.040, 0.0035)]
        pipe(pts, 0.0052, SKIN, 0.03, 7, 4, 0.0012)
        # Potes encongides cap a la panxa (-y)
        for x, y, z, k in ((-0.045, -0.018, 0.024, 0.8), (-0.030, -0.020, 0.040, 0.8), (0.058, -0.030, 0.022, 1.2), (0.072, -0.030, 0.042, 1.2)):
            a = (x, y, z)
            b = (x - 0.014 * k, y - 0.020 * k, z + 0.001)
            c = (x + 0.008 * k, y - 0.034 * k, z - 0.003)
            pipe([a, b, c], 0.0058 * k, F_, 0.01, 7, 2, 0.0026)
            for t in (-1, 0, 1):
                pipe([c, (c[0] - 0.012 * k + 0.002 * t, c[1] - 0.006 * k, c[2] + 0.0035 * t)], 0.0014, SKIN, 0, 4, 1, 0.0007)
        for s in (-1, 1):
            # Orelles primes i corbes
            sheet(lambda u, v, s=s: (-0.074 + 0.005 * v + 0.004 * cos(u * pi), (0.004 if s > 0 else -0.010) + (u - 0.5) * 0.017 * sin(pi * (0.25 + 0.75 * v)) , 0.047 + 0.016 * v * (1 if s > 0 else 0.9)), 6, 4, 0.0010, SKIN)
        lump(0.0026, 0.0020, 0.0022, (-0.107, 0.0045 - 0.006, 0.0355), "MAT_FnInk", 1, n=8, m=5, rough=0)
        for i in range(6):
            q = (i - 2.5) * 0.35
            pipe([(-0.121, -0.012, 0.024), (-0.123 + 0.004 * abs(q), -0.012 + 0.030 * sin(q), 0.026 + 0.018 * cos(q * 1.4))], 0.0004, "MAT_RvIvory", 0, 3, 1)
        # Dents
        box((0.003, 0.004, 0.006), (-0.123, -0.0135, 0.0165), "MAT_RvIvory", 0.0005)


def rats():
    _rat((-0.10, 0.09, 0.0), (0, 0, 0.35), 0)
    _rat((0.12, -0.10, 0.0), (0, 0, 2.5), 1)
    film(-0.10, 0.04, 0.085, 0.055, 4, 0.0015)
    rng = random.Random(3)
    for i in range(16):
        x, y = rng.uniform(-0.26, 0.28), rng.uniform(-0.20, 0.20)
        lump(0.006, 0.0028, 0.0028, (x, y, 0), "MAT_FnInk", i, (0, 0, rng.uniform(0, 3)), 7, 4, 0.2)
    ground(-0.003)


def rat_traps():
    """Dues rateres de molla (una amb la presa) i una gàbia de filferro amb formatge."""
    I = "MAT_FnSteel"

    def snap(loc, yaw, closed):
        with group(loc, (0, 0, yaw)):
            box((0.17, 0.085, 0.012), (0, 0, 0.006), "MAT_FnPine", 0.0015)
            pts = [(0.0125 * 0 + 0.005 * cos(t), -0.030 + 0.060 * t / (tau * 8), 0.019 + 0.005 * sin(t)) for t in [tau * j / 7 for j in range(57)]]
            pipe(pts, 0.0011, I, 0, 4, 1)
            a = 0.05 if closed else 2.95
            with group((0, 0, 0.019), (0, -a if closed else a + pi, 0)):
                pipe([(0, -0.034, 0), (0.072, -0.034, 0), (0.072, 0.034, 0), (0, 0.034, 0)], 0.0017, I, 0.006, 6, 3)
            box((0.030, 0.022, 0.002), (0.045, 0, 0.0165), "MAT_FnBrass", 0.0)
            for y in (-0.036, 0.036):
                pipe([(0, y, 0.010), (0, y, 0.024), (0.006, y, 0.024), (0.006, y, 0.010)], 0.0012, I, 0.003, 5, 2)
            if not closed:
                lump(0.009, 0.008, 0.007, (0.045, 0, 0.0173), "MAT_RvCheese", 3, n=8, m=5, rough=0.2, angle=30)
    snap((-0.20, -0.14, 0), 0.4, False)
    snap((0.02, -0.17, 0), -0.5, True)
    with group((0.02, -0.17, 0), (0, 0, -0.5)):
        _rat((0.165, -0.005, 0.010), (0, 0, 0.0), 1)
    # Gàbia
    with group((-0.02, 0.10, 0.0), (0, 0, 0.12)):
        w, d, h = 0.34, 0.15, 0.14
        box((w + 0.02, d + 0.02, 0.012), (0, 0, 0.006), "MAT_RvPlywood", 0.002)
        for i in range(12):
            x = -w / 2 + w * i / 11
            pipe([(x, -d / 2, 0.010), (x, -d / 2, h * 0.72), (x, -d / 4, h), (x, d / 4, h), (x, d / 2, h * 0.72), (x, d / 2, 0.010)], 0.0012, I, 0.02, 4, 2)
        for y, z in ((-d / 2, 0.035), (-d / 2, 0.070), (-d / 2, h * 0.70), (d / 2, 0.035), (d / 2, 0.070), (d / 2, h * 0.70), (-d / 4, h), (0, h), (d / 4, h)):
            pipe([(-w / 2 - 0.002, y, z), (w / 2 + 0.002, y, z)], 0.0014, I, 0, 4, 1)
        for i in range(5):
            y = -d / 2 + d * (i + 0.5) / 5
            pipe([(w / 2, y, 0.010), (w / 2, y, h * 0.86)], 0.0012, I, 0, 4, 1)
        # Portella alçada amb la palanca
        with group((-w / 2, 0, h * 0.90), (0, -0.55, 0)):
            box((0.002, d * 0.86, 0.115), (0, 0, -0.045), "MAT_FnZinc", 0.0)
        pipe([(-w / 2, 0, h + 0.012), (0.0, 0, h + 0.030), (0.10, 0, h + 0.004), (0.10, 0, 0.055), (0.085, 0, 0.045)], 0.0018, I, 0.02, 5, 3)
        lump(0.018, 0.015, 0.014, (0.090, 0, 0.030), "MAT_RvCheese", 6, n=9, m=5, rough=0.15, angle=30)
    ground(-0.003)


ASSETS = {
    "RV_SkeletonSitting": (skeleton_sitting, "Esquelet vestit assegut contra la paret (darrere pla a l'origen)", "terra", DEAD),
    "RV_SkeletonLying": (skeleton_lying, "Esquelet vestit estirat a terra amb una motxilla", "terra", DEAD + ["carrer"]),
    "RV_SkeletonBed": (skeleton_bed, "Esquelet al llit, mig tapat amb la manta", "terra", DEAD + ["hospital", "motel", "casa"]),
    "RV_SkeletonChair": (skeleton_chair, "Esquelet assegut en una cadira de braços", "terra", DEAD + ["ajuntament", "casa"]),
    "RV_BoneHeap": (bone_heap, "Munt d'ossos amb tres calaveres", "terra", ["mort", "catacumbes", "campament", "cova"]),
    "RV_GraveMakeshift": (grave, "Tomba improvisada amb creu de fusta i casc", "terra", ["mort", "camp", "bosc", "carretera"]),
    "RV_GraveRow": (grave_row, "Filera de tres tombes amb una pala clavada", "terra", ["mort", "camp", "bosc", "església"]),
    "RV_StainDried": (stain, "Toll de líquid sec amb esquitxos, en relleu fi", "terra", ["brutícia", "hospital", "fàbrica", "interior"]),
    "RV_CobwebCorner": (cobweb, "Teranyina de racó de sostre (vèrtex a l'origen, parets a x = 0 i al darrere)", "sostre", ["brutícia", "abandonat", "interior", "catacumbes"]),
    "RV_BirdNest": (nest, "Niu d'ocell amb tres ous", "sobretaula", ["natura", "abandonat", "campanar"]),
    "RV_WaspNest": (wasp_nest, "Vesper de paper penjat", "sostre", ["natura", "abandonat"]),
    "RV_GuanoPile": (guano, "Guano acumulat amb plomes", "terra", ["brutícia", "campanar", "abandonat", "fàbrica"]),
    "RV_SandDrift": (sand_drift, "Munt de sorra entrada, contra la paret (darrere pla a l'origen)", "terra", ["platja", "abandonat", "interior", "carrer"]),
    "RV_RatsDead": (rats, "Dues rates mortes", "terra", ["brutícia", "clavegueram", "abandonat"]),
    "RV_RatTraps": (rat_traps, "Rateres de molla i gàbia, amb una rata atrapada", "terra", ["brutícia", "clavegueram", "cuina", "magatzem"]),
}
_ = (P, bar)
