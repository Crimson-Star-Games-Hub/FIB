"""Obra de la Platja del Naufragi: far, casa de la confraria, embarcador, mur i escullera.

Far i casa emblanquinats, amb cantonades i marcs de carreu; l'embarcador és de
fusta. Mateixes mides i orígens que el kit de formigó que substitueixen.
"""
from math import cos, pi, radians, sin, tau
from random import Random

import bmesh
from mathutils import Vector, noise

import mansion_builder_lib as L
import pilot_yard
from mansion_builder_lib import bar3, box, cylinder, lathe, torus
from pilot_car import cut, cutter, loft, new_object, one_material
from pilot_facade import building, fbox, finish, flat, grille, wall, window
from pilot_props import tube
from pilot_roof import chimney, gable_x

LIME, STONE, CEMENT, BLUE = "MAT_CoastLime", "MAT_CoastStone", "MAT_CoastConcrete", "MAT_CoastJoinery"
DARK = "MAT_ShipVoid"
IRON, RUST, WOOD, OLD, ROPE = "MAT_Iron", "MAT_Rust", "MAT_DriftWood", "MAT_DriftWoodDark", "MAT_MooringRope"



def ring(r, z, n=32, cx=0.0, cy=0.0):
    return [(cx + r * cos(tau * i / n), cy + r * sin(tau * i / n), z) for i in range(n)]


def round_wall(p, rows, mat, n=32, angle=30.0):
    """Cos rodó per anelles [(radi, z)], amb la paret una mica irregular."""
    out = []
    for r, z in rows:
        out.append([(x * (1 + 0.006 * noise.noise(Vector((x, y, z)) * 0.9)), y * (1 + 0.006 * noise.noise(Vector((x, y, z)) * 0.9)), z) for x, y, z in ring(r, z, n)])
    o = loft(out, "Torre", mat)
    L._shade(o, angle)
    p.append(o)


def quoins(p, face_a, u, o, h, z0=0.0, a=0.42, b=0.26, step=0.30, side=1):
    """Cantonada de carreus alternats; `u` és el cantell i `side` cap on entra."""
    for i in range(int((h - z0) / step)):
        w = a if i % 2 else b
        p.append(fbox(face_a, u - side * w / 2, o - 0.10, z0 + step * (i + 0.5), w, 0.24, step - 0.012, STONE, 0.012))


def surround(p, face, u, z, w, h, o, k=0.16):
    """Marc de pedra d'una obertura, amb llinda i ampit."""
    for s in (-1, 1):
        p.append(fbox(face, u + s * (w / 2 + k / 2 - 0.014), o - 0.05, z, k, 0.18, h, STONE, 0.012))
    p.append(fbox(face, u, o - 0.045, z + h / 2 + k / 2 - 0.013, w + 2 * k + 0.06, 0.20, k, STONE, 0.012))
    p.append(fbox(face, u, o - 0.02, z - h / 2 - 0.037, w + 2 * k + 0.08, 0.28, 0.10, STONE, 0.012))


def plank_door(p, face, u, o, w, h, z0=0.0, mat=BLUE, seed=0):
    """Porta de posts amb travessers, frontisses de forja i anella."""
    rng = Random(seed)
    n = max(4, round(w / 0.15))
    for i in range(n):
        p.append(fbox(face, u - w / 2 + w * (i + 0.5) / n, o + rng.uniform(-0.004, 0.004), z0 + h / 2 + 0.01, w / n - 0.008, 0.05, h - 0.02 - rng.uniform(0, 0.02), mat, 0.004))
    for z in (0.24, 0.55, 0.86):
        p.append(fbox(face, u, o + 0.035, z0 + h * z, w - 0.06, 0.035, 0.11, mat, 0.006))
        if z != 0.55:
            p.append(fbox(face, u - w * 0.16, o + 0.058, z0 + h * z, w * 0.62, 0.010, 0.045, IRON, 0.0))
    p.append(fbox(face, u + w * 0.36, o + 0.06, z0 + 1.05, 0.05, 0.02, 0.16, IRON, 0.0))


def lighthouse():
    p = building()
    rng = Random(3)
    # Plataforma de carreu amb graons davant.
    for r, z0, z1 in ((3.55, 0.0, 0.34), (3.28, 0.30, 0.66)):
        o = loft([ring(r, z0, 16), ring(r, z1 - 0.03, 16), ring(r - 0.04, z1, 16)], "Sòcol", STONE)
        L._shade(o, 20.0)
        p.append(o)
    p.append(box((4.6, 5.0, 0.54), (4.0, 0.1, 0.27), mat_name=STONE, bevel=0.03))
    for i in range(3):
        p.append(box((2.4 - i * 0.2, 0.36, 0.22 * (i + 1)), (0, -3.36 + i * 0.30, 0.11 * (i + 1)), mat_name=STONE, bevel=0.015, segs=1))

    def r_at(z):
        return 2.42 - 0.82 * ((z - 0.6) / 16.0) ** 0.85 if z > 0.6 else 2.42

    zs = [0.6 + i * 0.5 for i in range(33)]
    round_wall(p, [(2.62, 0.6), (2.62, 1.45), (2.46, 1.6)], STONE)
    round_wall(p, [(r_at(z), z) for z in [1.5] + zs[2:]], LIME)
    for z in (6.2, 11.2, 15.9):
        r = r_at(z)
        round_wall(p, [(r - 0.05, z - 0.14), (r + 0.09, z - 0.10), (r + 0.12, z + 0.08), (r - 0.05, z + 0.14)], STONE)
    # El portal s'obre dins la torre i el sòcol.
    for i, o in enumerate(p):
        if o.name.startswith("Torre") and min(v.co.z for v in o.data.vertices) < 3.0:
            cut(o, [cutter((3.42, 0.9, 1.3), (0, -2.55 + 0.012 * i, 1.20)), cutter((1.24 + 0.01 * i, 1.6, 2.62), (0, -2.0, 1.88))])
            one_material(o)
    p.append(box((1.5, 0.10, 2.7), (0, -1.62, 1.85), mat_name=DARK, bevel=0.0))
    # Portalada: cos de carreu fins sota el rètol.
    p.append(wall("s", -1.75, 1.75, 0.6, 5.30, 1.2, 2.40, LIME, [(0, 1.85, 1.16, 2.5)], bevel=0.012))
    for s in (-1, 1):
        quoins(p, "s", s * 1.80, 2.44, 5.25, 0.6, 0.40, 0.25, 0.29, s)
        p.append(fbox("s", s * 0.685, 2.40, 1.80, 0.24, 0.16, 2.40, STONE, 0.015))
    p.append(fbox("s", 0, 2.42, 3.16, 1.86, 0.20, 0.30, STONE, 0.015))
    p.append(fbox("s", 0, 2.45, 3.40, 2.10, 0.28, 0.12, STONE, 0.02))
    p.append(fbox("s", 0, 2.44, 5.36, 3.9, 0.42, 0.14, STONE, 0.02))
    p.append(flat("s", [(-1.8, 5.42), (1.8, 5.42), (0, 6.05)], 1.4, 2.42, LIME))
    for s in (-1, 1):
        p.append(bar3((s * 1.98, -2.50, 5.42), (0, -2.50, 6.12), 0.55, 0.10, STONE, 0.01))
    plank_door(p, "s", 0, 2.02, 1.14, 2.40, 0.62, BLUE, 1)
    p.append(torus(0.36, 0.05, (0, -2.44, 4.10), (pi / 2, 0, 0), mat_name=STONE, major_seg=22, minor_seg=6))
    p.append(cylinder(0.33, 0.04, (0, -2.41, 4.10), (pi / 2, 0, 0), "MAT_GlassDirty", 20))
    # Finestres de l'escala de cargol.
    for z, a in ((7.6, -pi / 2), (9.4, 0.25), (12.6, -pi / 2), (10.4, pi), (13.8, 0.35), (13.0, pi / 2)):
        r = r_at(z)
        def at(du, dz, d):
            c, s = cos(a), sin(a)
            return ((r + d) * c - du * s, (r + d) * s + du * c, z + dz)
        rot = (0, 0, a + pi / 2)
        p.append(box((0.42, 0.12, 0.95), at(0, 0, -0.02), rot, DARK, 0.0))
        for s in (-1, 1):
            p.append(box((0.15, 0.24, 0.95), at(s * 0.285, 0, 0.0), rot, STONE, 0.012, segs=1))
            p.append(box((0.035, 0.05, 0.93), at(s * 0.19, 0, 0.055), rot, BLUE, 0.0))
        p.append(box((0.035, 0.04, 0.93), at(0, 0, 0.052), rot, BLUE, 0.0))
        p.append(box((0.40, 0.04, 0.035), at(0, 0.05, 0.050), rot, BLUE, 0.0))
        p.append(box((0.80, 0.27, 0.17), at(0, 0.555, 0.015), rot, STONE, 0.012, segs=1))
        p.append(box((0.84, 0.34, 0.11), at(0, -0.525, 0.03), rot, STONE, 0.012, segs=1))
    # Cornisa de mènsules, balconada i llanterna (la llum és a z = 18,6).
    round_wall(p, [(1.60, 16.3), (1.70, 16.45), (1.74, 16.9)], LIME)
    for i in range(16):
        a = tau * i / 16
        p.append(box((0.62, 0.17, 0.40), (1.93 * cos(a), 1.93 * sin(a), 16.72), (0, 0, a), STONE, 0.03, segs=1))
    round_wall(p, [(1.6, 16.90), (2.42, 16.92), (2.46, 17.0), (2.46, 17.10), (2.40, 17.14), (1.2, 17.16)], STONE)
    for z, r in ((18.10, 0.024), (17.78, 0.012), (17.46, 0.012)):
        p.append(torus(2.32, r, (0, 0, z), mat_name=IRON, major_seg=40, minor_seg=6))
    for i in range(24):
        a = tau * i / 24
        p.append(bar3((2.32 * cos(a), 2.32 * sin(a), 17.1), (2.32 * cos(a), 2.32 * sin(a), 18.10), 0.030, 0.030, IRON, 0.0))
    round_wall(p, [(1.34, 17.12), (1.34, 17.72), (1.42, 17.78), (1.42, 17.84), (1.30, 17.86)], LIME, 24)
    o = loft([ring(1.22, 17.84, 12), ring(1.22, 19.72, 12)], "Vidre", "MAT_FnGlassClear")
    L._shade(o, 10.0)
    p.append(o)
    for i in range(12):
        a, b = tau * i / 12, tau * (i + 1) / 12
        p.append(bar3((1.25 * cos(a), 1.25 * sin(a), 17.8), (1.25 * cos(a), 1.25 * sin(a), 19.75), 0.055, 0.055, BLUE, 0.0))
        for z in (18.48, 19.12):
            p.append(bar3((1.25 * cos(a), 1.25 * sin(a), z), (1.25 * cos(b), 1.25 * sin(b), z), 0.035, 0.035, BLUE, 0.0))
    # Òptica: lent de Fresnel sobre pedestal.
    p.append(lathe([(0, 17.84), (0.34, 17.84), (0.28, 17.95), (0.13, 18.05), (0.13, 18.2), (0.40, 18.25), (0.40, 18.3), (0, 18.3)], mat_name="MAT_ChurchBronze", segments=18))
    prof = [(0, 18.3)]
    for i in range(11):
        z = 18.32 + i * 0.058
        r = 0.30 + 0.16 * sin(pi * (i + 0.5) / 11)
        prof += [(r - 0.03, z), (r + 0.02, z + 0.030), (r - 0.03, z + 0.055)]
    p.append(lathe(prof + [(0, 18.97)], mat_name="MAT_BeaconLamp", segments=20))
    p.append(lathe([(0.24, 18.97), (0.38, 18.97), (0.30, 19.10), (0.1, 19.2), (0, 19.2)], mat_name="MAT_ChurchBronze", segments=18))
    round_wall(p, [(1.30, 19.70), (1.52, 19.74), (1.52, 19.84), (1.40, 19.90), (1.18, 20.28), (0.78, 20.64), (0.30, 20.84), (0.16, 20.9), (0.16, 21.05), (0.26, 21.10), (0.20, 21.30), (0.04, 21.36)], "MAT_CoastCopper", 24, 40.0)
    p.append(cylinder(0.018, 0.95, (0, 0, 21.80), mat_name=IRON, segments=6))
    p.append(loft([[(-0.36, y, 21.86), (0.10, y, 21.80), (0.10, y, 21.96)] for y in (-0.008, 0.008)], "Penell", IRON))
    # Casa del faroner, adossada a llevant.
    X0, X1, Y0, Y1, H = 1.9, 6.0, -1.95, 2.15, 3.35
    top, yr = gable_x(p, X0, X1 - 0.02, Y0, Y1, H + 0.10, 0.95, LIME, 0.28)
    south = [(3.35, 1.75, 0.85, 1.25), (5.05, 1.62, 0.9, 2.2)]
    p.append(wall("s", X0, X1, 0.5, H, 1.60, 1.95, LIME, south, bevel=0.02))
    p.append(wall("n", X0, X1, 0.5, H, 1.80, 2.15, LIME, [(4.4, 1.9, 0.8, 1.0)], bevel=0.02))
    p.append(wall("e", Y0 + 0.02, Y1 - 0.02, 0.5, H, X1 - 0.35, X1, LIME, [(0.1, 1.9, 0.8, 1.1)], top(H), 0.02, (yr,)))
    window(p, "s", 3.35, 1.75, 0.85, 1.25, 1.74, frame=BLUE, cols=2, rows=2, sill=None)
    window(p, "n", 4.4, 1.9, 0.8, 1.0, 1.94, frame=BLUE, cols=2, rows=2, sill=None)
    window(p, "e", 0.1, 1.9, 0.8, 1.1, X1 - 0.21, frame=BLUE, cols=2, rows=2, sill=None, closed=0.6)
    for f, u, z, w, h, o in (("s", 3.35, 1.75, 0.85, 1.25, 1.95), ("n", 4.4, 1.9, 0.8, 1.0, 2.15), ("e", 0.1, 1.9, 0.8, 1.1, X1)):
        surround(p, f, u, z, w, h, o)
    grille(p, "s", 3.35, 2.0, 1.75, 0.92, 1.32)
    plank_door(p, "s", 5.05, 1.78, 0.88, 2.16, 0.53, BLUE, 2)
    for s in (-1, 1):
        p.append(fbox("s", 5.05 + s * 0.517, 1.91, 1.62, 0.16, 0.18, 2.24, STONE, 0.012))
    p.append(fbox("s", 5.05, 1.92, 2.82, 1.36, 0.20, 0.18, STONE, 0.012))
    quoins(p, "s", X1 + 0.02, 1.98, H, 0.5, side=1)
    quoins(p, "n", X1 + 0.02, 2.18, H, 0.5, side=1)
    p.append(box((3.6, 0.10, 0.40), (4.1, -1.98, 0.70), mat_name=CEMENT, bevel=0.02, segs=1))
    # Parallamps i reixa de ferro per fora de la torre.
    pts = [(-(r_at(z) + 0.05) * 0.70, (r_at(z) + 0.05) * 0.714, z) for z in (0.7, 4, 8, 12, 15.6)]
    for a, b in zip(pts, pts[1:]):
        p.append(bar3(a, b, 0.022, 0.022, IRON, 0.0))
    _ = rng, radians
    return finish(p, "PB_Lighthouse")


def coast_station():
    """Casa de la confraria: una planta, teulada de teula i estris de pesca a la porta."""
    p = building()
    rng = Random(6)
    H, F, B, X = 3.30, 1.96, 2.35, 3.72
    top, yr = gable_x(p, -X, X, -F, B, H + 0.08, 1.15, LIME, 0.42)
    south = [(-2.55, 1.62, 1.15, 1.25), (-0.65, 1.62, 1.15, 1.25), (1.90, 1.36, 1.10, 2.34)]
    p.append(box((7.9, 4.75, 0.17), (0, 0.18, 0.085), mat_name=CEMENT, bevel=0.03))
    p.append(wall("s", -X, X, 0.16, H, F - 0.40, F, LIME, south, bevel=0.022))
    p.append(wall("n", -X, X, 0.16, H, B - 0.40, B, LIME, [(-1.8, 1.8, 0.8, 0.9), (1.6, 1.8, 0.8, 0.9)], bevel=0.022))
    for f in "ew":
        p.append(wall(f, -F + 0.02, B - 0.02, 0.16, H, X - 0.40, X, LIME, [(0.2, 1.75, 0.9, 1.1)], top(H), 0.022, (yr,)))
        window(p, f, 0.2, 1.75, 0.9, 1.1, X - 0.26, frame=BLUE, cols=2, rows=2, sill=None, closed=0.45 if f == "e" else 0.0)
        surround(p, f, 0.2, 1.75, 0.9, 1.1, X)
    for u in (-2.55, -0.65):
        window(p, "s", u, 1.62, 1.15, 1.25, F - 0.26, frame=BLUE, cols=2, rows=2, sill=None)
        surround(p, "s", u, 1.62, 1.15, 1.25, F)
        for s in (-1, 1):
            if (u, s) == (-0.65, 1):
                continue
            n = 4
            for i in range(n):
                p.append(fbox("s", u + s * (0.78 + 0.15 * i), F + 0.035, 1.62, 0.142, 0.03, 1.22, BLUE, 0.003))
            for z in (1.18, 2.06):
                p.append(fbox("s", u + s * 1.0, F + 0.058, z, 0.58, 0.022, 0.08, BLUE, 0.0))
    for u in (-1.8, 1.6):
        window(p, "n", u, 1.8, 0.8, 0.9, B - 0.26, frame=BLUE, cols=2, rows=1, sill=None, closed=0.3)
        surround(p, "n", u, 1.8, 0.8, 0.9, B, 0.13)
    plank_door(p, "s", 1.90, F - 0.20, 1.08, 2.30, 0.18, BLUE, 4)
    for s in (-1, 1):
        p.append(fbox("s", 1.90 + s * 0.636, F - 0.03, 1.35, 0.20, 0.18, 2.36, STONE, 0.014))
        quoins(p, "s", s * (X + 0.02), F + 0.03, H, 0.18, side=s)
        quoins(p, "n", s * (X + 0.02), B + 0.03, H, 0.18, side=s)
    p.append(fbox("s", 1.90, F - 0.02, 2.617, 1.62, 0.20, 0.20, STONE, 0.014))
    p.append(box((1.7, 0.55, 0.15), (1.9, -2.16, 0.075), mat_name=STONE, bevel=0.015, segs=1))
    for a, b in ((-X, 1.12), (2.68, X)):
        p.append(fbox("s", (a + b) / 2, F - 0.02, 0.50, b - a, 0.10, 0.62, CEMENT, 0.02))
    p.append(fbox("n", 0, B - 0.02, 0.50, 2 * X, 0.10, 0.62, CEMENT, 0.02))
    chimney(p, -2.6, 0.9, 3.9, 5.05, LIME, 0.56)
    # Fanal de la porta (la llum és a x = 0,75, z = 2,8).
    p.append(tube([(0.75, -1.95, 2.98), (0.75, -2.12, 3.06), (0.75, -2.25, 3.0)], 0.013, IRON, 5, 7))
    p.append(lathe([(0, 0.05), (0.03, 0.05), (0.15, -0.03), (0.16, -0.05), (0, -0.05)], mat_name=BLUE, segments=18, loc=(0.75, -2.25, 2.96)))
    p.append(lathe([(0, 0), (0.05, 0), (0.06, -0.08), (0.03, -0.15), (0, -0.16)], mat_name="MAT_PorchLamp", segments=14, loc=(0.75, -2.25, 2.90)))
    # Antena, banc, bigues i caixes de peix, xarxa penjada amb suros, rem.
    p.append(cylinder(0.022, 1.9, (2.9, 0.5, 4.95), mat_name=IRON, segments=8))
    for z, w in ((5.75, 0.7), (5.55, 0.95), (5.35, 1.15)):
        p.append(bar3((2.9 - w / 2, 0.5, z), (2.9 + w / 2, 0.5, z), 0.018, 0.018, IRON, 0.0))
    p.append(box((1.7, 0.30, 0.05), (-1.6, -2.22, 0.60), mat_name=WOOD, bevel=0.012, segs=1))
    for x in (-2.25, -0.95):
        p.append(box((0.08, 0.26, 0.42), (x, -2.22, 0.37), mat_name=OLD, bevel=0.01, segs=1))
    for k, (x, y, z, a) in enumerate(((3.25, -2.18, 0.17, 0.05), (3.22, -2.17, 0.36, -0.06))):
        for s in (-1, 1):
            p.append(box((0.60, 0.018, 0.17), (x, y + s * 0.19, z + 0.095), (0, 0, a), WOOD, 0.0))
            p.append(box((0.018, 0.38, 0.17), (x + s * 0.30, y, z + 0.095), (0, 0, a), WOOD, 0.0))
        p.append(box((0.58, 0.36, 0.016), (x, y, z + 0.015), (0, 0, a), OLD, 0.0))
    p.append(bar3((3.30, -2.30, 0.18), (3.52, -2.02, 2.35), 0.045, 0.045, WOOD, 0.012))
    p.append(box((0.15, 0.025, 0.62), (3.56, -2.02, 2.55), (0, 0.1, 0.5), WOOD, 0.01, segs=1))
    net = []
    for i in range(15):
        u = -3.55 + 0.52 * i / 14 * 1.0
        net.append((u, 1.15 + 0.10 * sin(i * 1.9)))
    p.append(loft([[(u, -2.02 - 0.05 * abs(sin(i * 1.3)) - d, z0 if t else 2.55 - 0.06 * (i % 3)) for i, (u, z0) in enumerate(net) for t in (0,)]
                   + [(u, -2.02 - 0.05 * abs(sin(i * 1.3)) - d, z0) for i, (u, z0) in reversed(list(enumerate(net)))] for d in (0.0, 0.035)], "Xarxa", "MAT_FnNet"))
    for i in range(5):
        p.append(cylinder(0.055, 0.045, (-3.48 + 0.10 * i, -2.10, 1.25 + 0.11 * (i % 3)), (pi / 2, 0, rng.uniform(-0.4, 0.4)), "MAT_FnCork", 12, bevel=0.01))
    p.append(torus(0.30, 0.075, (-3.30, -2.06, 2.05), (pi / 2, 0, 0), mat_name="MAT_BoatOrange", major_seg=24, minor_seg=10))
    return finish(p, "PB_CoastStation")


def pile(p, x, y, z0, z1, r, seed):
    rows = []
    for i in range(9):
        t = i / 8
        rows.append([(x + r * (1 + 0.14 * noise.noise(Vector((cos(a) * 2, sin(a) * 2, t * 3 + seed)))) * cos(a), y + r * (1 + 0.14 * noise.noise(Vector((cos(a) * 2, sin(a) * 2, t * 3 + seed + 9)))) * sin(a), z0 + (z1 - z0) * t) for a in (tau * k / 12 for k in range(12))])
    low = loft(rows[:5], "Pilot", "MAT_CoastAlgae")
    top = loft(rows[4:], "Pilot", OLD)
    for o in (low, top):
        L._shade(o, 40.0)
        p.append(o)
    p.append(torus(r * 1.06, 0.025, (x, y, z1 - 0.32), mat_name=RUST, major_seg=14, minor_seg=5))


def boards(p, y0, y1, seed, missing=(), jag=False):
    rng = Random(seed)
    n = round((y1 - y0) / 0.205)
    for i in range(n):
        if i in missing:
            continue
        l = 3.06 + rng.uniform(-0.05, 0.07)
        x = rng.uniform(-0.03, 0.03)
        if jag and i < 5:
            l *= rng.uniform(0.35, 0.75)
            x = rng.uniform(-0.6, 0.6)
        p.append(box((l, 0.186, 0.055), (x, y0 + (y1 - y0) * (i + 0.5) / n, -0.028 + rng.uniform(-0.004, 0.0)), (rng.uniform(-0.012, 0.012), rng.uniform(-0.006, 0.006), rng.uniform(-0.012, 0.012)), WOOD if i % 5 else OLD, 0.006, segs=1))


def jetty_slab():
    """Tram de moll de fusta: pilots, travessers, posts i barana de corda."""
    p = building()
    for y in (-2.1, 2.1):
        for s in (-1, 1):
            pile(p, s * 1.22, y, -2.3, 0.10 if s > 0 else 1.02, 0.15, y + s)
        p.append(box((3.0, 0.16, 0.24), (0, y + 0.22, -0.30), mat_name=OLD, bevel=0.012, segs=1))
        p.append(bar3((-1.1, y - 0.17, -1.55), (1.1, y - 0.17, -0.45), 0.12, 0.08, OLD, 0.01))
    for x in (-1.15, 0.0, 1.15):
        p.append(box((0.12, 5.98, 0.16), (x, 0, -0.14), mat_name=OLD, bevel=0.008, segs=1))
    boards(p, -3.0, 3.0, 5, (11,))
    for z, sag in ((0.92, 0.16), (0.50, 0.12)):
        p.append(tube([(-1.22, -3.0, z - 0.10), (-1.22, -2.1, z)] + [(-1.22, -2.1 + 4.2 * t, z - sag * sin(pi * t)) for t in (0.25, 0.5, 0.75)] + [(-1.22, 2.1, z), (-1.22, 3.0, z - 0.10)], 0.022, ROPE, 4, 7))
    p.append(lathe([(0, 0), (0.17, 0), (0.13, 0.05), (0.11, 0.24), (0.18, 0.30), (0.17, 0.36), (0, 0.38)], mat_name=RUST, segments=16, loc=(1.24, -0.9, 0.0)))
    return finish(p, "PB_JettySlab")


def jetty_broken():
    """Cap de l'embarcador esfondrat: posts partits i un travesser penjant."""
    p = building()
    rng = Random(9)
    for x, y, z in ((-1.22, 0.9, 1.02), (1.22, 0.9, 0.08), (-1.22, -1.1, 0.42), (1.22, -1.0, -0.55)):
        pile(p, x, y, -2.3, z, 0.15, x + y)
    p.append(box((3.0, 0.16, 0.24), (0, 1.12, -0.30), mat_name=OLD, bevel=0.012, segs=1))
    for x, l, a in ((-1.15, 3.0, 0.0), (0.0, 2.4, 0.04), (1.15, 2.0, 0.10)):
        p.append(bar3((x, 1.34, -0.14), (x, 1.34 - l, -0.14 - l * a * 2.2), 0.12, 0.16, OLD, 0.008))
    boards(p, -0.75, 1.34, 12, (2,), True)
    for i in range(5):
        p.append(box((rng.uniform(0.9, 1.8), 0.18, 0.05), (rng.uniform(-0.7, 0.9), -1.2 - 0.36 * i, -0.62 - 0.16 * i), (rng.uniform(0.2, 0.6), rng.uniform(-0.3, 0.3), rng.uniform(-0.9, 0.9)), WOOD, 0.005, segs=1))
    p.append(tube([(-1.22, 1.34, 0.86), (-1.22, 0.9, 0.95), (-1.26, 0.2, 0.55), (-1.32, -0.4, -0.10), (-1.35, -0.7, -0.75)], 0.022, ROPE, 5, 7))
    return finish(p, "PB_JettyBroken")


def rough_block(size, seed, chips=0.05, cuts=9):
    """Bloc gastat per l'aigua: cares rugoses, cantells menjats."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.subdivide_edges(bm, edges=list(bm.edges), cuts=cuts, use_grid_fill=True)
    s = Vector(size)
    for v in bm.verts:
        q = v.co * 2
        near = sorted(1 - abs(c) for c in q)
        edge = max(0.0, 1 - near[1] / 0.16)
        w = Vector((q.x * s.x / 2, q.y * s.y / 2, q.z * s.z / 2))
        n = noise.noise(w * 1.6 + Vector((seed, 0, 0)))
        m = noise.noise(w * 5.5 + Vector((0, seed, 0)))
        w -= w.normalized() * (edge ** 2 * (0.10 + 0.16 * max(0.0, n + 0.25)) + chips * 0.35 * m + chips * 0.5 * max(0.0, n))
        v.co = w
    return bm


def breakwater():
    """Cub d'escullera de formigó en massa, amb els cantells menjats i algues al peu."""
    p = building()
    o = new_object(rough_block((2.2, 2.2, 1.90), 4.0), "Cub", CEMENT)
    o.location = (0, 0, 0.94)
    L._shade(o, 35.0)
    p.append(o)
    # Pellofa d'algues: la vora de dalt fa ones i es fon dins el formigó.
    bm = rough_block((2.235, 2.235, 0.80), 4.0, 0.03)
    for v in bm.verts:
        if v.co.z > 0.05:
            k = (v.co.z - 0.05) / 0.35
            v.co.x *= 1 - 0.045 * k
            v.co.y *= 1 - 0.045 * k
            v.co.z += 0.16 * k * noise.noise(Vector((v.co.x * 1.7, v.co.y * 1.7, 3.0)))
    o = new_object(bm, "Algues", "MAT_CoastAlgae")
    o.location = (0, 0, 0.40)
    L._shade(o, 35.0)
    p.append(o)
    for s in (-1, 1):
        p.append(tube([(s * 0.42 - 0.13, 0, 1.78), (s * 0.42 - 0.12, 0, 1.90), (s * 0.42, 0, 1.95), (s * 0.42 + 0.12, 0, 1.90), (s * 0.42 + 0.13, 0, 1.78)], 0.026, RUST, 4, 7))
    return finish(p, "PB_BreakwaterBlock")


def seawall():
    """Mur de contenció de paredat, coronat amb lloses i amb una argolla d'amarrar."""
    p = building()
    rng = Random(12)
    p.append(box((6.0, 0.86, 2.10), (0, 0.10, 1.05), mat_name=CEMENT, bevel=0.0))
    z, row = 0.0, 0
    while z < 2.06:
        h = min(rng.uniform(0.30, 0.44), 2.12 - z)
        x = -3.0 - (0.35 if row % 2 else 0.0)
        while x < 3.0:
            w = rng.uniform(0.42, 0.86)
            a, b = max(-3.0, x), min(3.0, x + w)
            if b - a > 0.10:
                batter = 0.10 * (1 - z / 2.1)
                o = box((b - a - 0.025, 0.26, h - 0.025), ((a + b) / 2, -0.42 - batter + rng.uniform(-0.018, 0.018), z + h / 2), (rng.uniform(-0.015, 0.015), 0, 0), STONE, 0.035, segs=2)
                p.append(o)
            x += w
        z += h
        row += 1
    for i in range(5):
        p.append(box((1.19, 1.24, 0.21), (-2.4 + i * 1.2, -0.06 + rng.uniform(-0.012, 0.012), 2.22 + rng.uniform(-0.01, 0.01)), (0, 0, rng.uniform(-0.006, 0.006)), STONE, 0.025, segs=2))
    p.append(torus(0.15, 0.022, (1.6, -0.62, 1.25), (0.25, 0, 0), mat_name=RUST, major_seg=18, minor_seg=7))
    p.append(cylinder(0.035, 0.16, (1.6, -0.56, 1.40), (pi / 2, 0, 0), RUST, 10))
    return finish(p, "PB_SeaWallSegment")


def guardrail():
    """Barana del camí: pals de fusta clavats i dues cordes d'espart."""
    p = building()
    rng = Random(2)
    for x in (-1.40, 0.0, 1.40):
        h = 1.16 + rng.uniform(-0.06, 0.08)
        rows = []
        lean = rng.uniform(-0.05, 0.05)
        for i in range(8):
            t = i / 7
            r = 0.068 * (1 - 0.18 * t) if i < 7 else 0.030
            rows.append([(x + lean * t + r * (1 + 0.16 * noise.noise(Vector((cos(a), sin(a), t * 2 + x)))) * cos(a), r * sin(a), h * t) for a in (tau * k / 10 for k in range(10))])
        o = loft(rows, "Pal", OLD)
        L._shade(o, 40.0)
        p.append(o)
        for z in (0.98, 0.56):
            p.append(torus(0.075, 0.017, (x + lean * z, 0, z), mat_name=ROPE, major_seg=12, minor_seg=6))
    for z, sag in ((0.98, 0.10), (0.56, 0.09)):
        for a, b in ((-1.4, 0.0), (0.0, 1.4)):
            p.append(tube([(a + (b - a) * t, -0.075, z - sag * sin(pi * t)) for t in (0, 0.2, 0.4, 0.6, 0.8, 1)], 0.017, ROPE, 3, 7))
        for s in (-1, 1):
            p.append(tube([(s * 1.4, -0.075, z), (s * 1.47, -0.075, z - 0.05), (s * 1.49, -0.07, z - 0.22)], 0.015, ROPE, 4, 6))
    return finish(p, "PB_GuardRail")


def fita():
    """Fita de camí de pedra caliza amb cap rodó i creu de terme."""
    p = building()
    o = new_object(rough_block((1.02, 0.72, 0.26), 2.0, 0.03, 7), "Base", STONE)
    o.location = (0, 0, 0.125)
    L._shade(o, 35.0)
    p.append(o)
    rows = []
    for i in range(16):
        z = 0.22 + 1.64 * i / 15
        over = max(0.0, (z - 1.46) / 0.40)
        hx = 0.34 * max(0.10, 1 - over ** 2.2) ** 0.5
        hy = 0.215 * max(0.30, 1 - over ** 2.6) ** 0.5
        ring_ = []
        for k in range(28):
            a = tau * k / 28
            c, s = cos(a), sin(a)
            q = Vector((abs(c) ** 0.22 * hx * (1 if c > 0 else -1), abs(s) ** 0.22 * hy * (1 if s > 0 else -1), z))
            ring_.append(q * 1.0 + Vector((noise.noise(q * 6), noise.noise(q * 6 + Vector((5, 0, 0))), 0)) * 0.007)
        rows.append(ring_)
    o = loft(rows, "Fita", STONE)
    L._shade(o, 35.0)
    p.append(o)
    p.append(box((0.52, 0.06, 0.26), (0, -0.205, 1.22), mat_name=LIME, bevel=0.012))
    p.append(box((0.045, 0.02, 0.34), (0, -0.219, 0.76), mat_name=DARK, bevel=0.0))
    p.append(box((0.22, 0.02, 0.045), (0, -0.219, 0.82), mat_name=DARK, bevel=0.0))
    return finish(p, "PB_FitaMarker")


def container(paint, name):
    """El contenidor d'El Raso amb la pintura de la naviliera."""
    def build():
        old = pilot_yard.PAINT, pilot_yard.finish, pilot_yard.PLATE, pilot_yard.DARK
        pilot_yard.PAINT, pilot_yard.finish, pilot_yard.PLATE, pilot_yard.DARK = paint, lambda parts, _name: finish(parts, name), "MAT_ShipWhite", DARK
        try:
            return pilot_yard.container()
        finally:
            pilot_yard.PAINT, pilot_yard.finish, pilot_yard.PLATE, pilot_yard.DARK = old
    return build


def hull_plate():
    """Tros de folre arrencat: planxa corbada amb quadernes i vora esquinçada."""
    p = building()
    rng = Random(5)
    n, m = 40, 14
    bm = bmesh.new()

    def at(i, j, d):
        u, v = i / n * 2 - 1, j / m * 2 - 1
        ragged = 0.16 * noise.noise(Vector((v * 3, u * 3, 1.0))) + 0.10 * noise.noise(Vector((v * 9, u * 9, 4.0)))
        x = u * (2.62 + (ragged if abs(u) > 0.93 else 0)) 
        y = v * (1.20 + (ragged if abs(v) > 0.9 else 0))
        z = 0.10 + 0.10 * (1 - v * v) + 0.03 * noise.noise(Vector((x * 1.3, y * 1.3, 0))) + 0.55 * max(0.0, u - 0.80) ** 1.3 * 2.2 + 0.30 * max(0.0, -v - 0.75) * (0.5 + noise.noise(Vector((x * 2, 0, 0))))
        return (x, y, z + d)
    top = [[bm.verts.new(at(i, j, 0.016)) for i in range(n + 1)] for j in range(m + 1)]
    low = [[bm.verts.new(at(i, j, 0.0)) for i in range(n + 1)] for j in range(m + 1)]
    for j in range(m):
        for i in range(n):
            bm.faces.new((top[j][i], top[j][i + 1], top[j + 1][i + 1], top[j + 1][i]))
            bm.faces.new((low[j + 1][i], low[j + 1][i + 1], low[j][i + 1], low[j][i]))
    for i in range(n):
        bm.faces.new((low[0][i], low[0][i + 1], top[0][i + 1], top[0][i]))
        bm.faces.new((top[m][i], top[m][i + 1], low[m][i + 1], low[m][i]))
    for j in range(m):
        bm.faces.new((top[j][0], top[j + 1][0], low[j + 1][0], low[j][0]))
        bm.faces.new((low[j][n], low[j + 1][n], top[j + 1][n], top[j][n]))
    o = new_object(bm, "Planxa", HULLPAINT)
    L._shade(o, 30.0)
    p.append(o)
    for x in (-2.0, -1.2, -0.4, 0.4, 1.2, 2.0):
        l = rng.uniform(0.7, 1.05)
        p.append(tube([(x, -l, 0.10), (x, 0, 0.165), (x, l, 0.10)], 0.035, RUST, 5, 6))
    for x in (-2.35, -0.8, 0.8, 1.6):
        for k in range(9):
            y = -1.05 + k * 0.26
            i, j = round((x / 2.62 + 1) / 2 * n), round((y / 1.2 + 1) / 2 * m)
            q = at(i, max(0, min(m, j)), 0.018)
            p.append(cylinder(0.016, 0.010, (q[0], y, q[2]), mat_name=RUST, segments=6))
    return finish(p, "PB_HullPlate")


HULLPAINT = "MAT_ShipHull"
ASSETS = {
    "PB_Lighthouse": lighthouse, "PB_CoastStation": coast_station, "PB_JettySlab": jetty_slab, "PB_JettyBroken": jetty_broken,
    "PB_BreakwaterBlock": breakwater, "PB_SeaWallSegment": seawall, "PB_GuardRail": guardrail, "PB_FitaMarker": fita, "PB_HullPlate": hull_plate,
    "PB_ContainerBlue": container("MAT_ContainerBlue", "PB_ContainerBlue"), "PB_ContainerOrange": container("MAT_ContainerOrange", "PB_ContainerOrange"),
    "PB_ContainerGreen": container("MAT_ContainerGreen", "PB_ContainerGreen"), "PB_ContainerWhite": container("MAT_ContainerWhite", "PB_ContainerWhite"),
}

