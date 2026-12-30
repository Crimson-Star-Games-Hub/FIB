"""Mobiliari i peces de façana de la zona pilot d'El Raso.

Davant de cada peça cap a -Y (Godot +Z). Les peces de façana tenen l'origen al
pla de paret (y = 0) i surten cap a -Y.
"""
import random
from math import cos, pi, radians, sin, tau

import bpy
import bmesh
from mathutils import Vector, noise

import mansion_builder_lib as L
from mansion_builder_lib import bar3, box, cylinder, lathe, torus
from pilot_car import catmull, cut, glass_quad, loft, new_object


def tube(points, radius, material, steps=6, segments=12, taper=None):
    """Tub que segueix una corba; `taper` és el radi al final."""
    path = catmull(points, steps)
    rings = []
    up = Vector((0, 0, 1))
    for i, p in enumerate(path):
        d = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
        side = d.cross(up)
        if side.length < 0.1:
            side = Vector((1, 0, 0))
        side.normalize()
        other = side.cross(d).normalized()
        up = other
        r = radius if taper is None else radius + (taper - radius) * i / (len(path) - 1)
        rings.append([p + (side * cos(tau * k / segments) + other * sin(tau * k / segments)) * r
                      for k in range(segments)])
    return loft(rings, "Tub", material)


def chunk(rng, size, material, loc, flat=1.0, rough=0.05):
    """Tros trencat: embolcall convex de punts a l'atzar, amb la fractura rugosa."""
    bm = bmesh.new()
    for _ in range(rng.randint(11, 17)):
        v = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-1, 1)))
        v /= max(abs(v.x), abs(v.y), abs(v.z)) ** 0.75
        bm.verts.new((v.x * size[0] / 2, v.y * size[1] / 2, v.z * size[2] / 2 * flat))
    hull = bmesh.ops.convex_hull(bm, input=bm.verts)
    bmesh.ops.delete(bm, geom=[g for g in hull["geom_interior"] if isinstance(g, bmesh.types.BMVert)], context="VERTS")
    if max(size) > 0.22:
        bmesh.ops.subdivide_edges(bm, edges=[e for e in bm.edges if e.calc_length() > 0.14], cuts=1, use_grid_fill=True)
        for v in bm.verts:
            v.co += noise.noise_vector(v.co * 9.0 + Vector(loc)) * rough * min(size)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    obj = new_object(bm, "Tros", material)
    L._shade(obj, 18.0)
    obj.rotation_euler = (rng.uniform(-0.5, 0.5), rng.uniform(-0.5, 0.5), rng.uniform(0, tau))
    obj.location = loc
    bpy.context.view_layer.update()
    return obj


def mound(radius, height, material, seed):
    """Con de pols i grava que assenta la runa a terra."""
    bm = bmesh.new()
    rows, segs = 9, 36
    center = bm.verts.new((0, 0, height))
    prev = None
    for r in range(1, rows + 1):
        t = r / rows
        ring = []
        for s in range(segs):
            a = tau * s / segs
            rr = radius * t * (1.0 + 0.22 * noise.noise(Vector((cos(a) * 1.4, sin(a) * 1.4, seed))))
            z = height * (cos(pi * t) * 0.5 + 0.5) + 0.05 * (1 - t) * noise.noise(Vector((cos(a) * rr * 3, sin(a) * rr * 3, seed)))
            ring.append(bm.verts.new((rr * cos(a), rr * sin(a), z if r < rows else -0.05)))
        for s in range(segs):
            if prev is None:
                bm.faces.new((center, ring[s], ring[(s + 1) % segs]))
            else:
                bm.faces.new((prev[s], ring[s], ring[(s + 1) % segs], prev[(s + 1) % segs]))
        prev = ring
    return new_object(bm, "Munt", material)


def rubble():
    rng = random.Random(41)
    parts = [mound(1.55, 0.30, "MAT_Dust", 2.0)]

    def ground(r):
        return 0.30 * (cos(pi * min(r / 1.55, 1.0)) * 0.5 + 0.5)

    for i in range(30):
        r, a = abs(rng.gauss(0, 0.72)), rng.uniform(0, tau)
        s = rng.uniform(0.20, 0.52)
        parts.append(chunk(rng, (s, s * rng.uniform(0.6, 1.0), s * rng.uniform(0.35, 0.6)),
                           rng.choice(("MAT_ConcreteRaw", "MAT_ConcreteDark", "MAT_ConcreteDark")),
                           (r * cos(a), r * sin(a), ground(r) + s * 0.10)))
    for i in range(58):  # totxos sencers i mitjos
        r, a = rng.uniform(0.2, 1.75), rng.uniform(0, tau)
        length = rng.choice((0.25, 0.25, 0.13, 0.17))
        parts.append(box((length, 0.12, 0.065), (r * cos(a), r * sin(a), ground(r) + 0.035),
                         (rng.uniform(-0.5, 0.5), rng.uniform(-0.4, 0.4), rng.uniform(0, tau)),
                         "MAT_BrickRaw", bevel=0.006, segs=1))
    for i in range(90):
        r, a = rng.uniform(0.3, 2.15), rng.uniform(0, tau)
        s = rng.uniform(0.04, 0.13)
        parts.append(chunk(rng, (s, s, s * 0.7), rng.choice(("MAT_ConcreteRaw", "MAT_ConcreteDark", "MAT_BrickRaw")),
                           (r * cos(a), r * sin(a), ground(r) + s * 0.18)))
    # Tros de forjat amb les armadures doblegades.
    parts.append(chunk(rng, (1.05, 0.80, 0.20), "MAT_ConcreteDark", (0.15, -0.1, 0.40), rough=0.10))
    for i in range(6):
        x = -0.3 + 0.16 * i
        parts.append(tube([(x, 0.15, 0.42), (x + 0.02, 0.48, 0.52 + 0.03 * (i % 3)),
                           (x + rng.uniform(-0.1, 0.1), 0.72, 0.72 + rng.uniform(-0.1, 0.16)),
                           (x + rng.uniform(-0.25, 0.25), 0.92, 0.70 + rng.uniform(-0.25, 0.2))],
                          0.008, "MAT_Rust", steps=4, segments=6))
    return L.finish_asset(parts, "RB_RubbleChunks")


def street_lamp():
    """Fanal de carretera: columna d'acer cònica amb braç corbat i lluminària."""
    p = [box((0.50, 0.50, 0.10), (0, 0, 0.05), mat_name="MAT_ConcreteRaw", bevel=0.02),
         box((0.32, 0.32, 0.025), (0, 0, 0.112), mat_name="MAT_Rust", bevel=0.004)]
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(cylinder(0.013, 0.07, (sx * 0.12, sy * 0.12, 0.15), mat_name="MAT_Rust", segments=8))
            p.append(cylinder(0.024, 0.02, (sx * 0.12, sy * 0.12, 0.137), mat_name="MAT_Rust", segments=6))
    p.append(lathe([(0.0, 0.12), (0.115, 0.12), (0.112, 0.16), (0.108, 1.25), (0.092, 1.30), (0.066, 5.0), (0.0, 5.0)],
                   mat_name="MAT_LampPaint", segments=20))
    p.append(box((0.10, 0.018, 0.34), (0, -0.105, 0.72), mat_name="MAT_LampPaint", bevel=0.006))
    p.append(tube([(0, 0, 4.85), (0.02, 0, 5.2), (0.22, 0, 5.52), (0.62, 0, 5.64), (1.0, 0, 5.66)], 0.052,
                  "MAT_LampPaint", steps=7, segments=14, taper=0.034))
    head = []
    for x, w, h, z in ((0.90, 0.05, 0.05, 5.66), (0.95, 0.10, 0.08, 5.665), (1.12, 0.15, 0.12, 5.67),
                       (1.35, 0.15, 0.11, 5.665), (1.52, 0.10, 0.07, 5.655), (1.57, 0.04, 0.03, 5.65)):
        head.append([(x, w * cos(tau * k / 20), z + h * (sin(tau * k / 20) * (0.75 if sin(tau * k / 20) > 0 else 0.32)))
                     for k in range(20)])
    p.append(loft(head, "Lluminaria", "MAT_PaintedMetal"))
    bowl = []
    for x, w, h in ((1.06, 0.04, 0.01), (1.10, 0.10, 0.05), (1.22, 0.12, 0.085), (1.36, 0.11, 0.075), (1.46, 0.05, 0.02)):
        bowl.append([(x, w * cos(pi * k / 12), 5.640 - h * sin(pi * k / 12)) for k in range(13)])
    p.append(loft(bowl, "Difusor", "MAT_LampWarm"))
    return L.finish_asset(p, "RB_LampColumn")


def bench():
    """Banc de passeig: dues potes de fosa corbades i llistons de fusta."""
    p = []
    for sx in (-0.72, 0.72):
        p.append(tube([(sx, -0.27, 0.0), (sx, -0.25, 0.14), (sx, -0.20, 0.34), (sx, -0.24, 0.425), (sx, 0.0, 0.405),
                       (sx, 0.19, 0.42), (sx, 0.27, 0.62), (sx, 0.36, 0.90)], 0.024, "MAT_Iron", steps=5))
        p.append(tube([(sx, 0.32, 0.0), (sx, 0.26, 0.12), (sx, 0.12, 0.24), (sx, 0.0, 0.395)], 0.024, "MAT_Iron", steps=5))
        p.append(tube([(sx, -0.24, 0.42), (sx, -0.27, 0.58), (sx, -0.16, 0.665), (sx, 0.06, 0.655), (sx, 0.27, 0.64)],
                      0.019, "MAT_Iron", steps=5))
        for y in (-0.27, 0.32):
            p.append(cylinder(0.045, 0.02, (sx, y, 0.01), mat_name="MAT_Iron", segments=14, bevel=0.004))
    rng = random.Random(7)
    slats = [(-0.215, 0.452, 0), (-0.125, 0.446, 0), (-0.035, 0.438, 0), (0.055, 0.438, 0), (0.145, 0.446, 0),
             (0.255, 0.54, 68), (0.285, 0.64, 71), (0.315, 0.74, 72), (0.345, 0.84, 73)]
    for i, (y, z, tilt) in enumerate(slats):
        if i == 6:
            # Llistó trencat: en queda un tros, penjant d'un cargol.
            p.append(box((0.78, 0.075, 0.030), (0.47, y, z - 0.015), (radians(tilt), radians(2.5), 0), "MAT_ShutterWood", bevel=0.006))
            continue
        p.append(box((1.74 + rng.uniform(-0.01, 0.01), 0.075, 0.030), (rng.uniform(-0.006, 0.006), y, z + rng.uniform(-0.003, 0.003)),
                     (radians(tilt + rng.uniform(-1.2, 1.2)), radians(rng.uniform(-0.25, 0.25)), 0), "MAT_ShutterWood", bevel=0.006))
    return L.finish_asset(p, "RB_BenchIron")


def bus_shelter():
    """Marquesina dels vuitanta: marc de tub, vidres trencats i sostre de fibra."""
    p = []
    for x in (-1.9, 0.0, 1.9):
        p.append(tube([(x, 0.78, 0.0), (x, 0.78, 1.6), (x, 0.78, 2.3), (x, 0.62, 2.62), (x, 0.1, 2.74), (x, -0.72, 2.80)],
                      0.038, "MAT_LampPaint", steps=6, segments=14))
        p.append(box((0.17, 0.17, 0.012), (x, 0.78, 0.008), mat_name="MAT_Rust", bevel=0.002, segs=1))
    for z in (0.32, 2.18):
        p.append(tube([(-1.9, 0.78, z), (0.0, 0.78, z), (1.9, 0.78, z)], 0.022, "MAT_LampPaint", steps=1, segments=10))
    # Sostre corbat amb nervis.
    rows = catmull([(0.86, 2.52), (0.62, 2.70), (0.1, 2.80), (-0.45, 2.845), (-0.88, 2.85)], 5)
    rings = []
    for q in rows:
        rings.append([(-2.05, q.x, q.y), (2.05, q.x, q.y), (2.05, q.x, q.y + 0.03), (-2.05, q.x, q.y + 0.03)])
    p.append(loft(rings, "Sostre", "MAT_ShelterRoof"))
    p.append(box((4.14, 0.045, 0.12), (0, -0.89, 2.85), mat_name="MAT_LampPaint", bevel=0.01))
    # Vidres del fons: un de sencer i un de trencat, amb les dents que queden al marc.
    p.append(glass_quad([(0.05, 0.775, 0.36), (1.85, 0.775, 0.36), (1.85, 0.775, 2.14), (0.05, 0.775, 2.14)], "Vidre"))
    for shard in ([(-1.85, 0.36), (-0.9, 0.36), (-1.25, 0.62), (-1.5, 0.55), (-1.85, 1.15)],
                  [(-0.05, 0.36), (-0.05, 0.95), (-0.32, 0.50), (-0.6, 0.36)],
                  [(-1.85, 2.14), (-1.85, 1.75), (-1.55, 1.98), (-1.2, 2.14)]):
        p.append(glass_quad([(x, 0.775, z) for x, z in shard], "Dent"))
    # Banc de llistons metàl·lics.
    for x in (-1.35, 0.0, 1.35):
        p.append(tube([(x, 0.78, 0.34), (x, 0.55, 0.42), (x, 0.24, 0.44)], 0.018, "MAT_LampPaint", steps=4, segments=8))
    for y in (0.26, 0.36, 0.46, 0.56):
        p.append(box((3.2, 0.075, 0.028), (0, y, 0.468), mat_name="MAT_ShutterWood", bevel=0.007))
    # Expositor lateral amb el cartell descolorit.
    p.append(box((0.13, 1.18, 1.86), (2.02, 0.12, 1.30), mat_name="MAT_LampPaint", bevel=0.02))
    for s in (-1, 1):
        p.append(box((0.012, 1.02, 1.62), (2.02 + s * 0.064, 0.12, 1.33), mat_name="MAT_ShelterPoster", bevel=0.002, segs=1))
    for y in (-0.38, 0.62):
        p.append(cylinder(0.03, 0.40, (2.02, y, 0.20), mat_name="MAT_LampPaint", segments=12))
    # Pal de parada, amb la placa rodona.
    p.append(cylinder(0.026, 2.7, (-2.25, -0.72, 1.35), mat_name="MAT_LampPaint", segments=14))
    p.append(cylinder(0.24, 0.018, (-2.25, -0.735, 2.52), (radians(90), 0, 0), "MAT_PaintTeal", segments=32, bevel=0.004))
    p.append(cylinder(0.17, 0.018, (-2.25, -0.750, 2.52), (radians(90), 0, 0), "MAT_SignWhite", segments=32, bevel=0.004))
    return L.finish_asset(p, "RB_BusShelter")


def manhole_frame():
    """Marc de fosa de la tapa, a ran de la calçada."""
    p = [lathe([(0.70, -0.06), (0.70, 0.030), (0.715, 0.040), (0.790, 0.040), (0.80, 0.030), (0.80, -0.06)],
               mat_name="MAT_Iron", segments=56)]
    return L.finish_asset(p, "RB_ManholeFrame")


def shutter():
    """Persiana enrotllable de lamel·les, encallada a dues alçades (1,0 m d'ample)."""
    p = []
    rng = random.Random(3)
    for side in (-1, 1):
        p.append(box((0.05, 0.06, 1.0), (side * 0.485, -0.03, 0.0), mat_name="MAT_LampPaint", bevel=0.006, segs=1))
    p.append(box((1.04, 0.13, 0.13), (0, -0.055, 0.50), mat_name="MAT_LampPaint", bevel=0.012))
    for i in range(12):
        sag = 0.0 if i < 8 else (i - 7) * 0.010
        p.append(box((0.935, 0.016, 0.043), (0, -0.034 + rng.uniform(-0.002, 0.002), 0.415 - i * 0.047),
                     (radians(-9), sag, 0), "MAT_ShutterWood", bevel=0.005, segs=1))
    return L.finish_asset(p, "RB_FacadeShutter")


def downpipe():
    """Baixant rodó de 3,2 m amb abraçadores, colze i taca de rovell."""
    p = [cylinder(0.050, 3.0, (0, -0.10, 1.72), mat_name="MAT_DownpipeZinc", segments=16),
         tube([(0, -0.10, 0.30), (0, -0.10, 0.18), (0, -0.16, 0.10), (0, -0.26, 0.07)], 0.052, "MAT_DownpipeZinc", steps=4, segments=16)]
    for z in (0.45, 1.6, 2.75):
        p.append(cylinder(0.060, 0.045, (0, -0.10, z), mat_name="MAT_Rust", segments=16, bevel=0.004))
        p.append(box((0.03, 0.09, 0.03), (0, -0.03, z), mat_name="MAT_Rust", bevel=0.003, segs=1))
    p.append(cylinder(0.058, 0.09, (0, -0.10, 2.1), mat_name="MAT_DownpipeZinc", segments=16, bevel=0.006))
    return L.finish_asset(p, "RB_FacadeDownpipe")


def aircon():
    """Aparell d'aire condicionat de façana, amb suports i tub."""
    p = [box((0.82, 0.30, 0.56), (0, -0.23, 0.0), mat_name="MAT_CarLens", bevel=0.022, segs=3)]
    grille = [torus(0.205 - 0.032 * i, 0.0045, (0.12, -0.386, 0.0), (radians(90), 0, 0), "MAT_Charcoal") for i in range(6)]
    p.append(cylinder(0.215, 0.012, (0.12, -0.378, 0.0), (radians(90), 0, 0), "MAT_Charcoal", segments=32))
    p += grille
    for i in range(3):
        a = tau * i / 3
        p.append(bar3((0.12, -0.389, 0.0), (0.12 + 0.205 * cos(a), -0.389, 0.205 * sin(a)), 0.012, 0.004, "MAT_Iron", 0.0))
    for i in range(8):
        p.append(box((0.15, 0.006, 0.010), (-0.27, -0.383, -0.16 + i * 0.045), mat_name="MAT_Charcoal", bevel=0.0))
    for x in (-0.28, 0.28):
        p.append(box((0.035, 0.40, 0.035), (x, -0.20, -0.30), mat_name="MAT_Rust", bevel=0.004, segs=1))
        p.append(bar3((x, -0.36, -0.315), (x, -0.012, -0.55), 0.022, 0.022, "MAT_Rust", 0.003))
    p.append(tube([(-0.42, -0.2, -0.18), (-0.52, -0.16, -0.24), (-0.54, -0.06, -0.5), (-0.54, -0.04, -1.1)], 0.018, "MAT_Charcoal", steps=5, segments=8))
    return L.finish_asset(p, "RB_FacadeAircon")


ASSETS = {
    "RB_RubbleChunks": rubble, "RB_LampColumn": street_lamp, "RB_BenchIron": bench,
    "RB_BusShelter": bus_shelter, "RB_ManholeFrame": manhole_frame, "RB_FacadeShutter": shutter,
    "RB_FacadeDownpipe": downpipe, "RB_FacadeAircon": aircon,
}
