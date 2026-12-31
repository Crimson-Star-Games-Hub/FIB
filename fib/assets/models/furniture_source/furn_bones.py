"""Ossos humans per a les catacumbes: calavera anatòmica, ossos llargs i piles.

La calavera surt d'un camp de distàncies (volta, front, pòmuls, maxil·lar i
conques buidades) mostrejat des del centre; així és una sola superfície, sense
boles enganxades. Es calcula un cop per procés i es copia.
"""
import random
from math import cos, pi, sin, sqrt, tau

import bmesh
import bpy
from mathutils import Euler, Matrix, Vector, noise

import mansion_builder_lib as L
from furn_lib import add, group, pipe
from pilot_car import loft

BONE, CAVITY, TEETH = "MAT_CryptBone", "MAT_CryptCavity", "MAT_CryptBone"
DETAIL = 0.20  # fracció de cares que es conserva de la calavera
CENTRE = Vector((0, -0.02, 0.09))


def _pair(c, r):
    return [((s * c[0], c[1], c[2]), r) for s in (-1, 1)]


SOLID = [((0, -0.046, 0.078), (0.050, 0.046, 0.034)), ((0, 0.015, 0.125), (0.071, 0.092, 0.068)), ((0, -0.045, 0.125), (0.055, 0.045, 0.052)),
         ((0, 0.070, 0.10), (0.050, 0.038, 0.045)), ((0, 0.01, 0.07), (0.043, 0.070, 0.030)),
         ((0, -0.068, 0.046), (0.030, 0.027, 0.034)), ((0, -0.090, 0.088), (0.008, 0.012, 0.022))] \
    + _pair((0.030, -0.079, 0.107), (0.025, 0.014, 0.009)) + _pair((0.048, -0.062, 0.066), (0.018, 0.026, 0.013)) \
    + _pair((0.058, -0.026, 0.066), (0.009, 0.032, 0.008)) + _pair((0.050, 0.022, 0.054), (0.014, 0.020, 0.021))
EYES = _pair((0.0300, -0.094, 0.0840), (0.0180, 0.026, 0.0160))
NOSE = [((0, -0.098, 0.0585), (0.0100, 0.018, 0.0135))]
FOSSA = _pair((0.089, -0.045, 0.098), (0.024, 0.036, 0.032))
_skull = None


def _ell(q, c, r):
    a = Vector(((q.x - c[0]) / r[0], (q.y - c[1]) / r[1], (q.z - c[2]) / r[2]))
    b = Vector((a.x / r[0], a.y / r[1], a.z / r[2]))
    k = a.length
    return k * (k - 1) / max(b.length, 1e-6)


def _smin(a, b, k):
    h = max(k - abs(a - b), 0) / k
    return min(a, b) - h * h * k * 0.25


def _field(q):
    d = 1.0
    for c, r in SOLID:
        d = _smin(d, _ell(q, c, r), 0.014)
    for c, r in EYES + NOSE + FOSSA:
        d = -_smin(-d, _ell(q, c, r), 0.006)
    return d


def _build_skull():
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=5, radius=1.0)
    for v in bm.verts:
        d = v.co.normalized()
        lo = 0.02
        while lo < 0.2 and _field(CENTRE + d * lo) < 0:
            lo += 0.006
        a, b = lo - 0.006, lo
        for _ in range(6):
            m = (a + b) / 2
            a, b = (m, b) if _field(CENTRE + d * m) < 0 else (a, m)
        v.co = CENTRE + d * a
        v.co += v.co.normalized() * 0.0012 * noise.noise(v.co * 60)
    bm.normal_update()
    me = bpy.data.meshes.new("Calavera")
    for name in (BONE, CAVITY):
        me.materials.append(L.mat(name))
    for f in bm.faces:
        q = f.calc_center_median()
        f.material_index = int(any(_ell(q, c, r) < 0.0035 for c, r in EYES + NOSE) and q.y > -0.088 + abs(q.x) * 0.35)
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new("Calavera", me)
    bpy.context.scene.collection.objects.link(obj)
    mod = obj.modifiers.new("D", "DECIMATE")
    mod.ratio = DETAIL
    L._apply_mods(obj)
    L._shade(obj, 70.0)
    return obj


def skull(loc, yaw=0.0, tilt=0.0, roll=0.0, jaw=False, seed=0, scale=1.0):
    """Origen a la base; mira cap a −Y."""
    global _skull
    try:
        alive = _skull is not None and _skull.name in bpy.data.objects
    except ReferenceError:
        alive = False
    if not alive:
        _skull = _build_skull()
        first = _skull
    else:
        first = bpy.data.objects.new("Calavera", _skull.data.copy())
        bpy.context.scene.collection.objects.link(first)
    rng = random.Random(seed)
    with group(loc, (tilt, roll, yaw), scale):
        first.matrix_world = Matrix.Identity(4)
        add(first)
        for i in range(10):
            a = (i - 4.5) * 0.25
            if rng.random() < 0.22:
                continue
            h = rng.uniform(0.010, 0.014)
            o = L.box((0.0068, 0.0065, h), (0.0285 * sin(a * 1.1), -0.064 - 0.027 * cos(a * 1.1), 0.0145 - h / 2 + 0.006), (0, 0, a * 0.9), mat_name=TEETH, bevel=0.0, segs=1)
            add(o)
        if jaw:
            for s in (-1, 1):
                pipe([(s * 0.054, 0.004, 0.056), (s * 0.050, -0.012, 0.000), (s * 0.032, -0.066, -0.020), (0, -0.092, -0.022)], 0.0095, BONE, 0.02, 7, 3)


def long_bone(a, b, r=0.013, seed=0, knob=1.0):
    """Fèmur o húmer: canya lleugerament corba i dos còndils a cada cap."""
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    side = d.cross(Vector((0, 0, 1)))
    side = (side if side.length > 0.1 else d.cross(Vector((0, 1, 0)))).normalized()
    up = d.cross(side)
    rng = random.Random(seed)
    turn = rng.uniform(0, pi)
    side, up = side * cos(turn) + up * sin(turn), up * cos(turn) - side * sin(turn)
    length = (b - a).length
    rows = []
    for t, k, lobe in ((0.0, 0.75, 0.5), (0.02, 1.55, 0.9), (0.06, 1.75, 0.75), (0.13, 1.1, 0.25), (0.30, 0.86, 0), (0.55, 0.84, 0), (0.85, 1.05, 0.2), (0.94, 1.6, 0.8), (0.98, 1.5, 1.0), (1.0, 0.7, 0.6)):
        c = a + d * length * t + up * sin(pi * t) * length * 0.022
        k = 1 + (k - 1) * knob
        ring = []
        for i in range(8):
            q = tau * i / 8
            ring.append(c + (side * cos(q) * (1 + lobe * 0.42) + up * sin(q) * (1 - lobe * 0.12)) * r * k * (1 + 0.06 * noise.noise(c * 40 + Vector((i, seed, 0)))))
        rows.append(ring)
    o = loft(rows, "Os", BONE)
    L._shade(o, 80.0)
    return add(o)


def rib(loc, rot, w=0.12, d=0.16):
    with group(loc, rot):
        pipe([(0, 0, 0), (w * 0.75, 0.02, -0.004), (w, -d * 0.45, -0.02), (w * 0.55, -d * 0.95, -0.045), (w * 0.18, -d, -0.055)], 0.0048, BONE, 0.05, 6, 3, 0.0032)


def vertebra(loc, yaw=0.0, r=0.017):
    with group(loc, (0, 0, yaw)):
        o = loft([[(cos(tau * i / 8) * r * k, sin(tau * i / 8) * r * k * 0.85, z) for i in range(8)] for z, k in ((0, 1), (r * 0.5, 0.82), (r, 1))], "Vertebra", BONE)
        L._shade(o, 40.0)
        add(o)
        for rot in (0, 2.1, -2.1):
            q = pi / 2 + rot
            o = loft([[(cos(q) * t + cos(q + pi / 2) * w * s, sin(q) * t + sin(q + pi / 2) * w * s, r * 0.5 + h) for s, h in ((-1, -0.003), (1, -0.003), (1, 0.003), (-1, 0.003))] for t, w in ((r * 0.6, 0.006), (r * 2.1, 0.003))], "Apofisi", BONE)
            add(o)


def skeleton(z):
    """Esquelet jacent al llarg de X, amb el cap a −X."""
    with group((-0.80, 0, z + 0.075), (0, 0, pi / 2)):
        skull((0, 0.03, 0.05), 0, -pi / 2 + 0.25, 0.25, True, 3)
    for i in range(15):
        vertebra((-0.60 + i * 0.043, 0.006 * sin(i), z + 0.012), pi / 2 + 0.2 * sin(i * 2.0), 0.014 + i * 0.0006)
    for i in range(8):
        for s in (-1, 1):
            k = 0.7 + 0.4 * sin(pi * (i + 1) / 10)
            rib((-0.57 + i * 0.042, s * 0.016, z + 0.03), (pi / 2 * 0.86, 0.0, pi / 2 if s > 0 else -pi / 2), 0.125 * k * (1 if i % 5 else 0.9), 0.10 * k)
    for s in (-1, 1):
        long_bone((-0.55, s * 0.19, z + 0.03), (-0.23, s * 0.235, z + 0.025), 0.011, 5 + s)
        long_bone((-0.22, s * 0.235, z + 0.025), (0.02, s * 0.10, z + 0.055), 0.008, 8 + s, 0.7)
        long_bone((-0.22, s * 0.215, z + 0.022), (0.01, s * 0.08, z + 0.05), 0.007, 11 + s, 0.7)
        long_bone((0.12, s * 0.085, z + 0.035), (0.54, s * 0.10, z + 0.028), 0.0145, 14 + s)
        long_bone((0.57, s * 0.10, z + 0.028), (0.93, s * 0.085, z + 0.025), 0.012, 17 + s)
        long_bone((0.58, s * 0.128, z + 0.02), (0.92, s * 0.11, z + 0.02), 0.006, 20 + s, 0.6)
        # Maluc: ala corba
        rows = []
        for t in range(7):
            q = -0.6 + t * 0.42
            c = Vector((0.09 - 0.07 * cos(q), s * (0.05 + 0.075 * max(0, sin(q))), z + 0.035 + 0.05 * sin(q * 0.7)))
            rows.append([c + Vector(o) for o in ((-0.028, 0, -0.012), (0.02, 0, -0.010), (0.028, 0, 0.012), (-0.02, 0, 0.012))])
        o = loft(rows, "Maluc", BONE)
        L._shade(o, 70.0)
        add(o)
        for k in range(4):
            long_bone((0.95, s * (0.06 + k * 0.016), z + 0.02), (1.02 + 0.01 * k, s * (0.07 + k * 0.02), z + 0.012), 0.004, 30 + k, 0.7)


def stack(w=0.66, rows=4, seed=1):
    """Ossos llargs endreçats de costat amb dues calaveres a sobre."""
    rng = random.Random(seed)
    z = 0.022
    for k in range(rows):
        n = 8 - k
        for i in range(n):
            y = (i - (n - 1) / 2) * 0.050 + rng.uniform(-0.006, 0.006)
            s = 1 if rng.random() < 0.5 else -1
            half = rng.uniform(w * 0.40, w * 0.5)
            off = rng.uniform(-0.02, 0.02)
            long_bone((-s * half + off, y + rng.uniform(-0.015, 0.015), z), (s * half + off, y + rng.uniform(-0.015, 0.015), z + rng.uniform(-0.003, 0.003)), rng.uniform(0.0115, 0.0145), seed * 50 + k * 9 + i)
        z += 0.040
    skull((-0.17, -0.04, z - 0.012), 0.35, 0.10, 0.05, seed=seed)
    skull((0.13, -0.02, z - 0.014), -0.5, 0.05, -0.08, seed=seed + 1)
    skull((-0.02, 0.10, z - 0.010), 0.1, 0.12, 0.0, seed=seed + 2)
    skull((0.0, -0.01, z + 0.150), -0.12, 0.16, 0.06, seed=seed + 3)


def mound(a, b, h, mat, seed=0, rough=0.10, n=26, rows=8):
    """Munt tancat de base irregular."""
    grid = []
    for j in range(rows + 1):
        t = j / rows
        ring = []
        for i in range(n):
            q = tau * i / n
            k = (1 - t) ** 0.62 * (1 + rough * 2.0 * noise.noise(Vector((cos(q) * 1.6, sin(q) * 1.6, seed + t * 1.5))))
            ring.append((cos(q) * a * max(k, 0.02), sin(q) * b * max(k, 0.02), -0.012 + h * (t ** 0.85) + rough * h * 0.8 * noise.noise(Vector((cos(q) * 3, sin(q) * 3, seed + t * 5))) * t * (1 - t) * 3))
        grid.append(ring)
    o = loft(grid, "Munt", mat)
    L._shade(o, 80.0)
    return add(o)


def ossuary_pile():
    a, b, h = 0.78, 0.52, 0.62
    mound(a * 0.95, b * 0.93, h * 0.95, "MAT_CryptRubble", 4, 0.03)
    rng = random.Random(9)

    def surface(q, t):
        k = (1 - t) ** 0.62
        return Vector((cos(q) * a * k, sin(q) * b * k, h * t ** 0.85))
    # Filades d'ossos ajaguts que volten la pila, com un mur de pedra seca
    seed = 0
    for row in range(15):
        t = (row / 15) ** 1.18
        k = (1 - t) ** 0.62
        length = tau * sqrt((a * a + b * b) / 2) * k
        n = max(3, round(length / 0.36))
        for i in range(n):
            q = tau * (i + 0.5 * (row % 2) + rng.uniform(-0.12, 0.12)) / n
            half = pi / n * rng.uniform(0.92, 1.12)
            p0, p1 = surface(q - half, t), surface(q + half, t)
            mid = surface(q, t) - (p0 + p1) / 2
            for p in (p0, p1):
                p += mid * 0.75 + Vector((0, 0, 0.018 + rng.uniform(-0.012, 0.016)))
                p.x, p.y, p.z = max(-0.92, min(0.92, p.x)), max(-0.63, min(0.63, p.y)), max(0.016, p.z)
            long_bone(p0, p1, rng.uniform(0.0125, 0.0165), seed)
            seed += 1
    # Alguns de caiguts per damunt
    for i in range(16):
        c = surface(rng.uniform(0, tau), rng.uniform(0.1, 0.9))
        out = Vector((c.x / a / a, c.y / b / b, 0.9)).normalized()
        d = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), 0))
        d = (d - out * d.dot(out)).normalized() * rng.uniform(0.12, 0.19)
        c += out * 0.034
        p0, p1 = c - d, c + d
        p0.z, p1.z = max(0.02, p0.z), max(0.02, p1.z)
        long_bone(p0, p1, rng.uniform(0.010, 0.014), 200 + i)
    spots = [(5.0, 0.06, 0.02), (4.2, 0.10, 0.02), (5.7, 0.08, 0.02), (4.7, 0.40, 0.02), (5.5, 0.42, 0.02), (3.7, 0.34, 0.02), (0.6, 0.12, 0.02), (1.6, 0.25, 0.02), (2.6, 0.12, 0.02),
             (4.4, 0.72, 0.01), (6.0, 0.74, 0.01), (2.0, 0.72, 0.01)]
    for i, (q, t, dz) in enumerate(spots):
        c = surface(q, t)
        out = Vector((cos(q) * 0.05, sin(q) * 0.05, 0))
        skull(c + out + Vector((0, 0, dz)), q + pi / 2 + rng.uniform(-0.5, 0.5), rng.uniform(-0.1, 0.35), rng.uniform(-0.3, 0.3), seed=i)
    skull((0.01, -0.01, h + 0.01), 0.1, 0.06, 0.05, seed=40)
    for i in range(5):
        vertebra((rng.uniform(-0.85, 0.85), -0.58 + 0.05 * i, 0.0), i, 0.016)


def scatter():
    skull((-0.24, -0.10, 0.012), 0.5, 0.0, 0.16, seed=2)
    skull((0.21, 0.13, 0.060), -0.8, 1.15, 0.4, seed=5)
    for i, (p0, p1, r) in enumerate((((-0.38, 0.14, 0.018), (0.02, 0.22, 0.018), 0.0145), ((-0.12, -0.28, 0.018), (0.28, -0.16, 0.018), 0.014), ((-0.05, 0.02, 0.018), (0.12, -0.32, 0.036), 0.012),
                                 ((0.12, 0.30, 0.016), (0.38, 0.06, 0.016), 0.011), ((-0.38, 0.30, 0.012), (-0.12, 0.10, 0.030), 0.008), ((0.30, -0.30, 0.012), (0.39, -0.04, 0.012), 0.009))):
        long_bone(p0, p1, r, i)
    for i in range(6):
        rib((-0.10 + i * 0.055, 0.05 + 0.03 * sin(i * 2), 0.052 - 0.002 * i), (0, 0, 0.6 * sin(i * 1.7) + (pi if i % 2 else 0)), 0.10, 0.14)
    for i, (x, y) in enumerate(((0.05, -0.08), (0.09, -0.05), (-0.30, 0.05), (0.33, 0.28), (-0.02, 0.33), (-0.20, -0.33))):
        vertebra((x, y, 0.0), i * 1.3)


_ = Euler
