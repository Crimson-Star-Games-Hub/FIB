"""Arbres morts, font, pal elèctric i tàpia en ruïnes d'El Raso.

Els arbres són tubs amb nusos que es van bifurcant: la branca principal continua
sempre la direcció del tronc, i així no s'hi veu cap unió.
"""
import random
from math import cos, exp, pi, sin, tau

import bpy
import bmesh
from mathutils import Matrix, Vector, noise

import mansion_builder_lib as L
from mansion_builder_lib import box, cylinder, lathe
from pilot_car import cut, loft, new_object
from pilot_props import chunk, mound, tube

BARK = "MAT_BarkDead"
STONE = "MAT_FountainStone"
POLE = "MAT_PoleWood"


# --- Arbres morts ------------------------------------------------------------

def _limb(rng, path, radii, flare=0.0):
    """Branca: anells que segueixen `path` amb escorça irregular."""
    segs = 14 if radii[0] > 0.12 else 9 if radii[0] > 0.05 else 6 if radii[0] > 0.02 else 4
    rings, side = [], None
    twist = rng.uniform(0, tau)
    for i, p in enumerate(path):
        d = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
        side = (side - d * side.dot(d)).normalized() if side else d.orthogonal().normalized()
        other = d.cross(side)
        ring = []
        for k in range(segs):
            a = tau * k / segs
            r = radii[i]
            if segs > 6:
                r *= 1.0 + 0.16 * sin(3 * a + twist + i * 0.35) + 0.20 * noise.noise(Vector((cos(a) * 1.3, sin(a) * 1.3, p.z * 1.6 + twist)))
            if flare:
                low = exp(-p.z / 0.24)
                r *= 1.0 + flare * low * (0.75 + 0.75 * cos(5 * a + twist))
            ring.append(p + (side * cos(a) + other * sin(a)) * r)
        rings.append(ring)
    return loft(rings, "Branca", BARK)


def _grow(rng, parts, start, direction, length, radius, depth, flare=0.0):
    steps = 9 if depth == 0 else 6 if radius > 0.03 else 4
    path, radii = [start.copy()], [radius]
    d, p = direction.normalized(), start.copy()
    broken = depth >= 2 and rng.random() < 0.16
    end = 0.62 if not broken else 0.8
    bend = 0.17 if depth == 0 else 0.30
    for i in range(1, steps + 1):
        d = (d + Vector((rng.uniform(-bend, bend), rng.uniform(-bend, bend), rng.uniform(-0.10, 0.20)))).normalized()
        p = p + d * length / steps
        path.append(p.copy())
        radii.append(radius * (1.0 + (end - 1.0) * i / steps))
    tip = radii[-1] < 0.009 or depth >= 6
    if tip:
        radii[-1] = 0.0025
    parts.append(_limb(rng, path, radii, flare))
    if tip or broken:
        return
    count = 3 if depth == 0 else 2
    base = rng.uniform(0, tau)
    for k in range(count):
        main = k == 0
        side = Matrix.Rotation(base + tau * k / count + rng.uniform(-0.4, 0.4), 3, d) @ d.orthogonal().normalized()
        spread = rng.uniform(0.16, 0.34) if main else rng.uniform(0.62, 1.05)
        nd = (d + side * spread).normalized()
        r = radii[-1] * (0.97 if main else rng.uniform(0.58, 0.76))
        _grow(rng, parts, path[-1] - d * r * 0.5, nd, length * rng.uniform(0.62, 0.80), r, depth + 1)
    # Branquillons que surten del mig de la branca.
    if depth >= 1:
        for _ in range(2 if radius > 0.03 else 1):
            i = rng.randint(1, steps - 1)
            side = Matrix.Rotation(rng.uniform(0, tau), 3, d) @ d.orthogonal().normalized()
            _grow(rng, parts, path[i], (d * 0.5 + side).normalized(), length * 0.45, max(radii[i] * 0.32, 0.008), 5)


def dead_tree(name, seed, height, radius, lean):
    rng = random.Random(seed)
    parts = []
    _grow(rng, parts, Vector((0, 0, -0.12)), Vector((lean, 0.04, 1)), height, radius, 0, flare=0.75)
    return L.finish_asset(parts, name)


# --- Font de pedra -----------------------------------------------------------

def _gadroon(z0, r0, z1, r1, lip, lobes, segs=64):
    """Tassa de pedra amb gallons per sota i llavi arrodonit."""
    rings = []
    for i in range(9):
        t = i / 8
        r = r0 + (r1 - r0) * sin(t * pi / 2) ** 0.8
        z = z0 + (z1 - z0) * (1 - cos(t * pi / 2))
        amp = 0.055 * sin(t * pi) ** 0.7
        rings.append([(r * (1 + amp * abs(cos(lobes * pi * k / segs))) * cos(tau * k / segs),
                       r * (1 + amp * abs(cos(lobes * pi * k / segs))) * sin(tau * k / segs), z) for k in range(segs)])
    for r, z in ((r1 + lip, z1 + 0.02), (r1 + lip * 1.2, z1 + 0.06), (r1 + lip * 0.8, z1 + 0.10),
                 (r1 - lip, z1 + 0.09), (r1 * 0.80, z1 - 0.04), (r1 * 0.35, z1 - 0.12)):
        rings.append([(r * cos(tau * k / segs), r * sin(tau * k / segs), z) for k in range(segs)])
    return loft(rings, "Tassa", STONE)


def fountain():
    rng = random.Random(12)
    basin = lathe([(3.74, 0.02), (4.60, 0.02), (4.60, 0.13), (4.55, 0.16), (4.30, 0.17), (4.27, 0.22), (4.20, 0.27),
                   (4.17, 0.52), (4.22, 0.57), (4.33, 0.60), (4.36, 0.66), (4.33, 0.72), (4.24, 0.75),
                   (3.92, 0.75), (3.84, 0.71), (3.80, 0.62), (3.76, 0.30), (3.74, 0.02)],
                  mat_name=STONE, segments=72)
    # Vora escantonada: dos bocins que falten.
    tools = []
    for a, s in ((0.72, 0.55), (3.9, 0.40)):
        t = chunk(rng, (s * 1.5, s, s * 0.8), STONE, (4.18 * cos(a), 4.18 * sin(a), 0.78), rough=0.12)
        tools.append(t)
    cut(basin, tools)
    p = [basin]
    for a, r, s in ((0.80, 4.95, 0.34), (0.66, 5.02, 0.20), (3.95, 3.35, 0.30), (0.9, 3.5, 0.16)):
        z = 0.10 if r > 4.6 else 0.24
        p.append(chunk(rng, (s, s * 0.8, s * 0.6), STONE, (min(r, 4.52) * cos(a), min(r, 4.52) * sin(a), z + (0.08 if r > 4.6 else 0))))
    # Fons sec: pols, grava i fulles acumulades.
    silt = mound(3.78, 0.16, "MAT_Dust", 5.0)
    silt.location.z = 0.12
    p.append(silt)
    p.append(cylinder(3.79, 0.10, (0, 0, 0.09), mat_name="MAT_ConcreteDark", segments=48, bevel=0.0))
    # Peu, balustre i les dues tasses.
    p.append(lathe([(0.0, 0.12), (0.98, 0.12), (0.98, 0.42), (0.92, 0.47), (0.80, 0.50), (0.74, 0.60), (0.0, 0.60)],
                   mat_name=STONE, segments=8))
    p.append(lathe([(0.0, 0.58), (0.60, 0.58), (0.62, 0.66), (0.54, 0.73), (0.40, 0.80), (0.36, 0.95), (0.44, 1.18),
                    (0.50, 1.36), (0.45, 1.56), (0.32, 1.74), (0.28, 1.86), (0.36, 1.92), (0.40, 1.98), (0.0, 1.98)],
                   mat_name=STONE, segments=36))
    p.append(_gadroon(1.94, 0.36, 2.34, 1.62, 0.07, 22, 66))
    p.append(lathe([(0.0, 2.22), (0.34, 2.22), (0.36, 2.40), (0.25, 2.48), (0.19, 2.62), (0.24, 2.84), (0.27, 2.96),
                    (0.18, 3.10), (0.22, 3.17), (0.0, 3.17)], mat_name=STONE, segments=28))
    p.append(_gadroon(3.14, 0.20, 3.40, 0.82, 0.05, 14, 56))
    pine = []
    for i in range(12):
        t = i / 11
        r = 0.21 * sin(pi * min(t * 0.92 + 0.08, 1.0)) ** 0.75 + 0.01
        pine.append([(r * (1 + 0.13 * cos(8 * tau * k / 32 + i * pi)) * cos(tau * k / 32),
                      r * (1 + 0.13 * cos(8 * tau * k / 32 + i * pi)) * sin(tau * k / 32), 3.60 + 0.72 * t) for k in range(32)])
    p.append(loft(pine, "Pinya", STONE))
    p.append(lathe([(0.0, 3.30), (0.17, 3.30), (0.13, 3.44), (0.10, 3.54), (0.17, 3.62), (0.0, 3.62)], mat_name=STONE, segments=24))
    for k in range(4):  # brocs de fosa
        a = tau * k / 4 + pi / 4
        c, s = cos(a), sin(a)
        p.append(tube([(0.40 * c, 0.40 * s, 1.36), (0.62 * c, 0.62 * s, 1.40), (0.74 * c, 0.74 * s, 1.34),
                       (0.77 * c, 0.77 * s, 1.24)], 0.030, "MAT_Rust", steps=4, segments=10))
        p.append(cylinder(0.075, 0.03, (0.475 * c, 0.475 * s, 1.36), (0, pi / 2, a), "MAT_Rust", segments=14, bevel=0.005))
    return L.finish_asset(p, "RB_FountainStone")


# --- Pal elèctric ------------------------------------------------------------

def power_pole():
    """Pal de fusta creosotada; els aïlladors aguanten els cables a 6,55 m."""
    rng = random.Random(3)
    rings = []
    for i in range(15):
        t = i / 14
        z = -0.1 + 8.1 * t
        r = 0.165 - 0.055 * t
        rings.append([(r * (1 + 0.035 * noise.noise(Vector((cos(tau * k / 16) * 2, sin(tau * k / 16) * 2, z)))) * cos(tau * k / 16) + 0.03 * sin(z * 0.5),
                       r * sin(tau * k / 16), z) for k in range(16)])
    p = [loft(rings, "Pal", POLE)]
    p.append(cylinder(0.135, 0.05, (0.03 * sin(4.0), 0, 8.02), mat_name="MAT_DownpipeZinc", segments=16, bevel=0.01))
    for z, half in ((6.36, 1.12), (7.25, 0.80)):
        p.append(box((half * 2, 0.10, 0.12), (0, -0.17, z), (0, rng.uniform(-0.012, 0.012), 0), POLE, bevel=0.01))
        for s in (-1, 1):
            p.append(L.bar3((s * half * 0.62, -0.235, z - 0.02), (0, -0.15, z - 0.52), 0.035, 0.008, "MAT_Rust", bevel=0.0))
        p.append(cylinder(0.016, 0.42, (0, -0.10, z), (pi / 2, 0, 0), "MAT_Rust", segments=8))
        for x in ((-0.9, 0.0, 0.9) if half > 1 else (-0.65, 0.65)):
            p.append(cylinder(0.011, 0.14, (x, -0.17, z + 0.10), mat_name="MAT_Rust", segments=8))
            p.append(lathe([(0.0, 0.0), (0.050, 0.0), (0.056, 0.02), (0.034, 0.04), (0.046, 0.055), (0.050, 0.07),
                            (0.030, 0.09), (0.036, 0.11), (0.030, 0.135), (0.0, 0.14)], mat_name="MAT_HospitalWhite",
                           segments=14, loc=(x, -0.17, z + 0.10)))
    # Transformador: cuba cilíndrica amb aletes i passamurs.
    cy = 0.42
    p.append(lathe([(0.0, 0.0), (0.24, 0.0), (0.26, 0.03), (0.26, 0.74), (0.275, 0.75), (0.275, 0.79), (0.20, 0.84), (0.0, 0.86)],
                   mat_name="MAT_LampPaint", segments=24, loc=(0, cy, 5.05)))
    for k in range(9):
        a = pi * (k + 0.5) / 9
        p.append(box((0.09, 0.012, 0.52), (0.30 * cos(a), cy + 0.30 * sin(a), 5.42), (0, 0, a), "MAT_LampPaint", bevel=0.0))
    for x in (-0.11, 0.11):
        p.append(lathe([(0.0, 0.0), (0.035, 0.0), (0.045, 0.04), (0.026, 0.06), (0.040, 0.10), (0.022, 0.13), (0.032, 0.17), (0.0, 0.20)],
                       mat_name="MAT_HospitalWhite", segments=12, loc=(x, cy, 5.88)))
        p.append(tube([(x, cy, 6.06), (x * 1.4, cy * 0.8, 6.30), (x * 3.5, 0.05, 6.45), (x * 8.0, -0.17, 6.58)], 0.007, "MAT_Rubber", steps=4, segments=5))
    for z in (5.22, 5.72):
        p.append(box((0.10, 0.20, 0.05), (0, 0.18, z), mat_name="MAT_Rust", bevel=0.004))
    for i in range(5):  # graons per enfilar-s'hi
        p.append(cylinder(0.010, 0.34, (0.03 * sin(1.2 + 0.4 * i), 0, 2.4 + 0.75 * i), (0, pi / 2, 0.35 if i % 2 else -0.35), "MAT_Rust", segments=6))
    p.append(tube([(0.10, 0.13, 5.1), (0.13, 0.12, 3.6), (0.15, 0.11, 2.0), (0.165, 0.10, 0.0)], 0.016, "MAT_DownpipeZinc", steps=4, segments=8))
    return L.finish_asset(p, "RB_PowerPoleWood")


# --- Tàpia en ruïnes ---------------------------------------------------------

def _slab(cells, dx, dz, x0, z0, y0, y1, material, jitter=None):
    """Làmina feta de cel·les (columna, filera), amb la vora irregular."""
    bm, verts = bmesh.new(), {}

    def at(i, k, y):
        if (i, k, y) not in verts:
            j = jitter(i, k) if jitter else (0.0, 0.0)
            verts[(i, k, y)] = bm.verts.new((x0 + i * dx + j[0], y, z0 + k * dz + j[1]))
        return verts[(i, k, y)]

    for i, k in cells:
        for y in (y0, y1):
            bm.faces.new([at(i, k, y), at(i + 1, k, y), at(i + 1, k + 1, y), at(i, k + 1, y)])
        for (ni, nk), (p, q) in (((i - 1, k), ((i, k), (i, k + 1))), ((i + 1, k), ((i + 1, k), (i + 1, k + 1))),
                                 ((i, k - 1), ((i, k), (i + 1, k))), ((i, k + 1), ((i, k + 1), (i + 1, k + 1)))):
            if (ni, nk) not in cells:
                bm.faces.new([at(*p, y0), at(*q, y0), at(*q, y1), at(*p, y1)])
    obj = new_object(bm, "Mur", material)
    L._shade(obj, 20.0)
    return obj


def ruin_wall():
    """Tram de 4,6 m de tàpia de totxo arrebossada, esgraonada on ha caigut."""
    rng = random.Random(29)
    length, brick, course = 4.6, 0.23, 0.14
    n = int(length / brick)
    rows = []
    for i in range(n):
        t = i / n
        h = 1.40 + 0.95 * noise.noise(Vector((t * 3.1, 0.7, 2.0))) + 0.55 * noise.noise(Vector((t * 9.0, 3.0, 0)))
        rows.append(max(3, round(h / course)))
    tops = [(r - 1) * course for r in rows]
    cells = {(i, k) for i in range(n) for k in range(rows[i])}
    p = [_slab(cells, brick, course, -length / 2, -course, -0.13, 0.13, "MAT_RuinBrick")]

    def shake(i, k):
        return (0.05 * noise.noise(Vector((i * 1.7, k * 1.3, 4.0))), 0.05 * noise.noise(Vector((i * 1.1, k * 1.9, 8.0))))

    for side in (-1, 1):  # l'arrebossat que encara s'aguanta
        cover = set()
        for i in range(n * 2):
            for k in range(1, 2 * rows[i // 2] - 1):
                v = noise.noise(Vector((i * 0.17, k * 0.15, side * 4.0))) + 0.45 * noise.noise(Vector((i * 0.5, k * 0.5, side)))
                if v > -0.10 - (0.12 if 3 < k < 12 else 0.0):
                    cover.add((i, k))
        p.append(_slab(cover, brick / 2, course / 2, -length / 2, -course, side * 0.125, side * 0.150, "MAT_RuinPlaster", shake))
    for i in range(16):  # totxos solts al capdamunt
        k = rng.randrange(1, n - 1)
        p.append(box((0.23, 0.115, 0.062), (-length / 2 + (k + 0.5) * brick, rng.uniform(-0.06, 0.06), tops[k] + 0.03),
                     (0, rng.uniform(-0.06, 0.06), rng.uniform(-0.5, 0.5)), "MAT_RuinBrick", bevel=0.005, segs=1))
    for i in range(46):  # i els que han caigut al peu
        x, y = rng.uniform(-2.3, 2.3), rng.choice((-1, 1)) * (0.22 + abs(rng.gauss(0, 0.32)))
        p.append(box((rng.choice((0.24, 0.13)), 0.115, 0.062), (x, y, 0.03), (rng.uniform(-0.3, 0.3), rng.uniform(-0.3, 0.3), rng.uniform(0, tau)),
                     "MAT_RuinBrick", bevel=0.005, segs=1))
    for i in range(34):
        s = rng.uniform(0.05, 0.16)
        p.append(chunk(rng, (s, s, s * 0.6), rng.choice(("MAT_RuinPlaster", "MAT_RuinBrick")),
                       (rng.uniform(-2.3, 2.3), rng.choice((-1, 1)) * (0.2 + abs(rng.gauss(0, 0.4))), s * 0.2)))
    bed = mound(1.0, 0.13, "MAT_Dust", 9.0)
    bed.scale = (2.35, 0.75, 1.0)
    p.append(bed)
    return L.finish_asset(p, "RB_RuinWall")


ASSETS = {
    "RB_DeadTreeOak": lambda: dead_tree("RB_DeadTreeOak", 7, 1.75, 0.20, 0.10),
    "RB_DeadTreeOlive": lambda: dead_tree("RB_DeadTreeOlive", 23, 1.25, 0.25, -0.22),
    "RB_FountainStone": fountain,
    "RB_PowerPoleWood": power_pole,
    "RB_RuinWall": ruin_wall,
}
