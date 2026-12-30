"""Ajudants comuns del mobiliari de carrer i de parc del kit de reserva."""
import random
from math import cos, pi, sin, tau

import bmesh
import mansion_builder_lib as L
from furn_lib import add, box, cyl, group, ring, turn
from mathutils import Vector
from pilot_car import catmull, glass_quad, loft, new_object
from pilot_props import chunk

IRON, STEEL, BRASS, RUST = "MAT_RvCastIron", "MAT_FnSteel", "MAT_FnBrass", "MAT_FnRust"
CONC, STONE, GALV = "MAT_RvConcrete", "MAT_RvSandstone", "MAT_RvGalvanized"
RED, WHITE, FOREST, CREAM = "MAT_FnRed", "MAT_RvPaintWhite", "MAT_RvPaintForest", "MAT_RvPaintCream"
SHADOW, GREYWOOD = "MAT_FnShadow", "MAT_RvWoodGrey"


def tube(points, r, mat, steps=4, segs=8, taper=None, smooth=True):
    """Tub que passa per tots els punts (corba suau o línia trencada)."""
    path = catmull(points, steps) if smooth and len(points) > 2 else [Vector(q) for q in points]
    d = (path[1] - path[0]).normalized()
    side = d.cross(Vector((0, 0, 1)))
    if side.length < 0.1:
        side = d.cross(Vector((0, 1, 0)))
    side.normalize()
    rings = []
    for i, q in enumerate(path):
        d = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
        side = (side - d * side.dot(d)).normalized()
        up = d.cross(side)
        k = r if taper is None else r + (taper - r) * i / (len(path) - 1)
        rings.append([q + (side * cos(tau * j / segs) + up * sin(tau * j / segs)) * k for j in range(segs)])
    obj = loft(rings, "Tub", mat)
    L._shade(obj, 55.0)
    return add(obj)


def rod(a, b, r, mat, segs=6):
    return tube([a, b], r, mat, segs=segs)


def arc(cx, cz, r, a0, a1, n, y=0.0):
    return [(cx + r * cos(a0 + (a1 - a0) * i / n), y, cz + r * sin(a0 + (a1 - a0) * i / n)) for i in range(n + 1)]


def scroll(cx, cz, r0, r1, a0, turns, mat, w=0.010, y=0.0, n=14, segs=6):
    """Voluta de ferro al pla XZ, de fora cap a dins."""
    pts = []
    for i in range(n + 1):
        t = i / n
        a, r = a0 + tau * turns * t, r0 + (r1 - r0) * t
        pts.append((cx + r * cos(a), y, cz + r * sin(a)))
    return tube(pts, w, mat, 1, segs)


def plate(pts, depth, y, mat, bevel=0.0):
    """Planxa retallada (x, z) centrada a `y`."""
    return add(L.prism_xz(pts, depth, y=y, mat_name=mat, bevel=bevel))


def shell(r, a0, a1, z0, z1, t, mat, n=12, loc=(0, 0), r1=None):
    """Planxa corba gruixuda; l'angle -pi/2 és el davant."""
    r1 = r if r1 is None else r1
    rows = []
    for z, q in ((z0, r), (z1, r1)):
        rows.append([(q, z), (q + t, z)])
    rings = []
    for i in range(n + 1):
        a = a0 + (a1 - a0) * i / n
        rings.append([Vector((loc[0] + q * cos(a), loc[1] + q * sin(a), z)) for q, z in (rows[0][0], rows[0][1], rows[1][1], rows[1][0])])
    obj = loft(rings, "Planxa", mat)
    L._shade(obj, 35.0)
    return add(obj)


def _uv_mesh(rows, mat, thick=0.0):
    """Malla de files de (punt, uv)."""
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    grid = [[(bm.verts.new(p), c) for p, c in row] for row in rows]
    for a, b in zip(grid, grid[1:]):
        for i in range(len(a) - 1):
            quad = (a[i], a[i + 1], b[i + 1], b[i])
            f = bm.faces.new([v for v, _ in quad])
            for loop, (_, c) in zip(f.loops, quad):
                loop[uv].uv = c
    import bpy
    me = bpy.data.meshes.new("Paper")
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new("Paper", me)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    L._shade(obj, 80.0)
    return add(obj)


def wrap(r, a0, a1, z0, z1, mat, n=10, curl=0.0):
    """Cartell enganxat a un cilindre; `curl` desenganxa el cantó de baix a la dreta."""
    rows = []
    m = 6 if curl else 1
    for j in range(m + 1):
        v = j / m
        row = []
        for i in range(n + 1):
            u = i / n
            a = a0 + (a1 - a0) * u
            k = max(0.0, u + (1 - v) - 1.25) / 0.75
            q = r + curl * k ** 1.5
            row.append((Vector((q * cos(a), q * sin(a), z0 + (z1 - z0) * v + curl * 0.6 * k * k)), (u, v)))
        rows.append(row)
    return _uv_mesh(rows, mat)


def disc(r, loc, mat, rot=(0, 0, 0), n=32):
    """Disc dret cap a -Y amb UV pròpies."""
    import bpy
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    f = bm.faces.new([bm.verts.new((r * cos(tau * i / n), 0, r * sin(tau * i / n))) for i in range(n)])
    for i, loop in enumerate(f.loops):
        loop[uv].uv = (0.5 + 0.5 * cos(tau * i / n), 0.5 + 0.5 * sin(tau * i / n))
    bmesh.ops.triangulate(bm, faces=bm.faces)
    me = bpy.data.meshes.new("Disc")
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new("Disc", me)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def paper(w, d, loc, mat, rot=0.0, lift=0.012):
    """Full estirat amb un cantó aixecat i UV pròpies."""
    ca, sa = cos(rot), sin(rot)
    rows = []
    for j in range(5):
        row = []
        for i in range(5):
            u, v = i / 4, j / 4
            x, y = (u - 0.5) * w, (v - 0.5) * d
            z = lift * max(0.0, u + 1 - v - 1.2) ** 2 + 0.001
            row.append((Vector((loc[0] + x * ca - y * sa, loc[1] + x * sa + y * ca, loc[2] + z)), (u, v)))
        rows.append(row)
    return _uv_mesh(rows, mat)


def bolts(r, z, n, s, mat, loc=(0, 0), h=None, a0=0.0):
    for i in range(n):
        a = a0 + tau * i / n
        cyl(s, h or s * 1.2, (loc[0] + r * cos(a), loc[1] + r * sin(a), z), mat, segs=6)


def chain(a, b, sag, link, mat=IRON):
    """Cadena de baules penjada entre dos punts."""
    a, b = Vector(a), Vector(b)
    fine = [a.lerp(b, i / 60) - Vector((0, 0, sag * 4 * (i / 60) * (1 - i / 60))) for i in range(61)]
    total = sum((q - p).length for p, q in zip(fine, fine[1:]))
    n = max(2, int(total / (link * 2.5)))
    for i in range(n):
        want, run = total * (i + 0.5) / n, 0.0
        for p, q in zip(fine, fine[1:]):
            s = (q - p).length
            if run + s >= want:
                break
            run += s
        c, d = p.lerp(q, (want - run) / s), (q - p).normalized()
        side = d.cross(Vector((0, 0, 1)) if abs(d.z) < 0.95 else Vector((0, 1, 0))).normalized()
        w = side if i % 2 else d.cross(side)
        z = d.cross(w)
        rows = []
        for j in range(6):
            u = tau * j / 6
            m = d * (link * 1.7 * cos(u)) + w * (link * 0.95 * sin(u))
            e = m.normalized()
            rows.append([c + m + (e * cos(k) + z * sin(k)) * link * 0.30 for k in (tau * h / 4 for h in range(4))])
        o = loft(rows + [rows[0]], "Baula", mat)
        L._shade(o, 60.0)
        add(o)


def stripes(w, h, t, n, loc, mat, lean=1.0):
    """Franges inclinades que sobresurten 2 mm d'un tauló de gruix `t`."""
    step = w / n
    for i in range(0, n, 2):
        x = loc[0] - w / 2 + step * i
        k = h * 0.5 * lean
        lo = loc[0] - w / 2 + 0.004
        hi = loc[0] + w / 2 - 0.004
        pts = [(x, -h / 2 + 0.003), (x + step, -h / 2 + 0.003), (x + step + k, h / 2 - 0.003), (x + k, h / 2 - 0.003)]
        pts = [(min(max(a, lo), hi), loc[2] + b) for a, b in pts]
        if pts[1][0] - pts[0][0] > 0.01:
            plate(pts, t + 0.005, loc[1], mat)


def debris(seed, n, spread, size, mats, loc=(0, 0, 0), hole=0.0):
    """Trossos de runa escampats a terra."""
    rng = random.Random(seed)
    for _ in range(n):
        a, r = rng.uniform(0, tau), rng.uniform(hole, spread)
        s = rng.uniform(size * 0.35, size)
        add(chunk(rng, (s, s * rng.uniform(0.6, 1), s * rng.uniform(0.35, 0.7)), rng.choice(mats), (loc[0] + r * cos(a), loc[1] + r * sin(a), loc[2] + s * 0.18)))


def shard(points, mat="MAT_FnGlassDirty"):
    return add(glass_quad([Vector(p) for p in points], "Vidre", mat))


def leaf(base, direction, length, width, mat, droop=0.4, n=5):
    """Fulla de cinta corbada, de dues cares."""
    b, d = Vector(base), Vector(direction).normalized()
    side = d.cross(Vector((0, 0, 1)))
    side = side.normalized() if side.length > 0.05 else Vector((1, 0, 0))
    bm = bmesh.new()
    rows = []
    for i in range(n + 1):
        t = i / n
        c = b + d * length * t - Vector((0, 0, droop * length * t * t))
        w = width * 0.5 * (sin(pi * min(1.0, 0.12 + t * 0.88)) ** 0.7 if i < n else 0.05)
        rows.append([bm.verts.new(c - side * w), bm.verts.new(c - Vector((0, 0, w * 0.35))), bm.verts.new(c + side * w)])
    for p, q in zip(rows, rows[1:]):
        for k in range(2):
            bm.faces.new((p[k], p[k + 1], q[k + 1], q[k]))
    dup = bmesh.ops.duplicate(bm, geom=list(bm.faces))
    fs = [g for g in dup["geom"] if isinstance(g, bmesh.types.BMFace)]
    bmesh.ops.reverse_faces(bm, faces=fs)
    for v in {v for f in fs for v in f.verts}:
        v.co.z -= 0.002
    import bpy
    me = bpy.data.meshes.new("Fulla")
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new("Fulla", me)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    L._shade(obj, 80.0)
    return add(obj)


def tuft(seed, n, loc, length, mats, spread=0.03, width=0.02):
    """Mata d'herba o de planta."""
    rng = random.Random(seed)
    for i in range(n):
        a = tau * i / n + rng.uniform(-0.4, 0.4)
        q = rng.uniform(0.2, 1.0)
        leaf((loc[0] + cos(a) * spread * q, loc[1] + sin(a) * spread * q, loc[2] - 0.01), (cos(a) * q * 0.8, sin(a) * q * 0.8, 1.0),
             length * rng.uniform(0.6, 1.0), width * rng.uniform(0.7, 1.2), rng.choice(mats), rng.uniform(0.2, 0.7), 4)


def hoop(profile, mat, loc=(0, 0, 0), rot=(0, 0, 0), segs=24, angle=40.0):
    """Anell obert pel mig: perfil tancat [(radi, z)] que gira al voltant de Z (`turn` hi posaria tapes)."""
    bm = bmesh.new()
    rows = [[bm.verts.new((r * cos(tau * i / segs), r * sin(tau * i / segs), z)) for r, z in profile] for i in range(segs)]
    m = len(profile)
    for i in range(segs):
        p, q = rows[i], rows[(i + 1) % segs]
        for k in range(m):
            bm.faces.new((p[k], q[k], q[(k + 1) % m], p[(k + 1) % m]))
    obj = new_object(bm, "Anell", mat)
    L._shade(obj, angle)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)
