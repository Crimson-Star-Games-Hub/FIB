"""Ajudants d'obra per als tancaments i les façanes del kit de reserva."""
from math import cos, pi, sin, tau
from random import Random

import bmesh
from mathutils import Vector, noise

import mansion_builder_lib as L
from furn_lib import add, box, turn
from pilot_car import cut, loft, new_object, one_material


def slab(size, loc, mat, r=0.004, rot=(0, 0, 0)):
    """Caixa amb un sol xamfrà: per a les peces que es repeteixen molt."""
    return box(size, loc, mat, r, rot, 1)


def raw_poly(pts, y0, y1, mat):
    return loft([[(x, y, z) for x, z in pts] for y in (y0, y1)], "Plafo", mat)


def _done(obj, mat, bevel, angle=32.0):
    if bevel:
        L._finish_part(obj, mat, bevel, 1, angle)
    else:
        L._shade(obj, angle)
    return add(obj)


def poly(pts, y0, y1, mat, bevel=0.0):
    """Contorn (x, z) extruït en Y; pot ser còncau."""
    return _done(raw_poly(pts, y0, y1, mat), mat, bevel)


def prof(pts, x0, x1, mat, bevel=0.0, div=1):
    """Perfil (y, z) extruït en X: cornises, coronaments, passamans."""
    return _done(loft([[(x0 + (x1 - x0) * i / div, y, z) for y, z in pts] for i in range(div + 1)], "Perfil", mat), mat, bevel)


def plan(pts, z0, z1, mat, bevel=0.0):
    """Contorn (x, y) extruït en Z."""
    return _done(loft([[(x, y, z) for x, y in pts] for z in (z0, z1)], "Planta", mat), mat, bevel)


def rod(a, b, s, mat, d=None):
    """Barrot de secció rectangular, sense xamfrà: 12 triangles."""
    a, b = Vector(a), Vector(b)
    t = (b - a).normalized()
    side = t.cross(Vector((0, 1, 0)))
    if side.length < 0.1:
        side = Vector((1, 0, 0))
    side.normalize()
    up = t.cross(side)
    d = s if d is None else d
    ring = [side * (i * s / 2) + up * (j * d / 2) for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    obj = loft([[q + r for r in ring] for q in (a, b)], "Barrot", mat)
    L._shade(obj, 30.0)
    return add(obj)


def wires(paths, r, mat, n=3):
    """Molts filferros en una sola malla."""
    bm = bmesh.new()
    for path in paths:
        path = [Vector(q) for q in path]
        if len(path) < 2:
            continue
        side, prev = None, None
        for i, q in enumerate(path):
            d = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
            if side is None:
                side = d.cross(Vector((0.05, 1, 0.03)))
                if side.length < 0.1:
                    side = d.cross(Vector((1, 0, 0)))
            side = (side - d * side.dot(d)).normalized()
            up = d.cross(side)
            row = [bm.verts.new(q + (side * cos(tau * j / n) + up * sin(tau * j / n)) * r) for j in range(n)]
            if prev:
                for j in range(n):
                    bm.faces.new((prev[j], prev[(j + 1) % n], row[(j + 1) % n], row[j]))
            else:
                bm.faces.new(row)
            prev = row
        bm.faces.new(prev)
    obj = new_object(bm, "Filferro", mat)
    L._shade(obj, 60.0)
    return add(obj)


def strap(pts, w, t, mat, y=0.0, closed=False):
    """Pletina doblegada al pla XZ: `w` de fondària i `t` de gruix."""
    pts = [Vector((q[0], 0, q[1])) for q in pts]
    n, bm, rows = len(pts), bmesh.new(), []
    for i, q in enumerate(pts):
        a, b = (pts[i - 1], pts[(i + 1) % n]) if closed else (pts[max(i - 1, 0)], pts[min(i + 1, n - 1)])
        d = (b - a).normalized()
        k = Vector((-d.z, 0, d.x)) * t / 2
        rows.append([bm.verts.new(q + k * s + Vector((0, y + e * w / 2, 0))) for s, e in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    for i in range(n if closed else n - 1):
        a, b = rows[i], rows[(i + 1) % n]
        for j in range(4):
            bm.faces.new((a[j], a[(j + 1) % 4], b[(j + 1) % 4], b[j]))
    if not closed:
        bm.faces.new(rows[0])
        bm.faces.new(rows[-1])
    obj = new_object(bm, "Pletina", mat)
    L._shade(obj, 40.0)
    return add(obj)


def circle(cx, cz, r, n=18, a0=0.0, a1=tau):
    full = abs(a1 - a0 - tau) < 1e-6
    return [(cx + r * cos(a0 + (a1 - a0) * i / (n if full else n - 1)), cz + r * sin(a0 + (a1 - a0) * i / (n if full else n - 1))) for i in range(n)]


def spiral(cx, cz, r, a0, turns=1.3, n=20, end=0.22):
    """Voluta de fora cap a dins; `turns` negatiu la fa girar al revés."""
    out = []
    for i in range(n + 1):
        t = i / n
        k = r * (1 - (1 - end) * t ** 0.85)
        out.append((cx + k * cos(a0 + tau * turns * t), cz + k * sin(a0 + tau * turns * t)))
    return out


def scroll_s(x0, z0, x1, z1, r, mat, w=0.014, t=0.006, y=0.0, flip=1, n=16):
    """Pletina en C: dues volutes a la mateixa banda de la recta que va de 0 a 1."""
    d = Vector((x1 - x0, 0, z1 - z0))
    length = d.length
    d.normalize()
    k = Vector((-d.z, 0, d.x)) * flip
    pts = []
    for q in reversed(spiral(0, 0, r, -pi / 2, -1.35, n)):
        pts.append((r + q[0], r + q[1]))
    for q in spiral(0, 0, r, -pi / 2, 1.35, n):
        pts.append((length - r + q[0], r + q[1]))
    world = [(x0 + d.x * a + k.x * b, z0 + d.z * a + k.z * b) for a, b in pts]
    return strap(world, w, t, mat, y)


def spear(x, y, z, h, mat, r=0.016):
    turn([(r * 0.5, 0), (r * 0.95, h * 0.06), (r * 0.5, h * 0.13), (r * 0.45, h * 0.2), (r * 1.05, h * 0.42), (r * 0.7, h * 0.7), (0, h)], mat, (x, y, z), segs=8)


def rough(obj, amount, scale=3.0, seed=0.0, floor=-9.0):
    """Irregularitat suau d'una peça acabada de fer (en coordenades pròpies)."""
    for v in obj.data.vertices:
        if v.co.z > floor:
            v.co += noise.noise_vector(v.co * scale + Vector((seed, seed * 1.7, 3.1))) * amount
    return obj


def stone(size, loc, mat, seed=0, rot=(0, 0, 0), cuts=2, soft=0.42, bump=0.10):
    """Pedra irregular de cantells gastats."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=2.0)
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cuts, use_grid_fill=True)
    for v in bm.verts:
        q = v.co.lerp(v.co.normalized() * 1.18, soft)
        q += noise.noise_vector(q * 0.9 + Vector((seed * 5.3, seed * 1.9, 0.7))) * bump * 2
        v.co = Vector((q.x * size[0] / 2, q.y * size[1] / 2, q.z * size[2] / 2))
    obj = new_object(bm, "Pedra", mat)
    L._shade(obj, 32.0)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def rooftile(length, r, loc, mat, rot=(0, 0, 0), up=True, taper=0.82, n=6, thick=0.013):
    """Teula àrab al llarg de Y local (boca ampla a -Y); `up=False` fa de canal."""
    rings = []
    for y, k in ((-length / 2, 1.0), (length / 2, taper)):
        s = 1 if up else -1
        outer = [(r * k * cos(pi * i / n), y, s * r * k * 0.62 * sin(pi * i / n)) for i in range(n + 1)]
        inner = [((r * k - thick) * cos(pi * i / n), y, s * (r * k * 0.62 - thick) * sin(pi * i / n) - (0.0 if up else 0.0)) for i in range(n, -1, -1)]
        rings.append(outer + inner)
    obj = loft(rings, "Teula", mat)
    L._shade(obj, 45.0)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def wall(x0, x1, z0, z1, y0, y1, mat, holes=(), bevel=0.0):
    """Llenç amb buits (x0, x1, z0, z1), d'una sola malla."""
    xs = sorted({x0, x1, *[v for h in holes for v in h[:2] if x0 <= v <= x1]})
    zs = sorted({z0, z1, *[v for h in holes for v in h[2:] if z0 <= v <= z1]})
    bm, seen = bmesh.new(), {}

    def solid(i, k):
        if not (0 <= i < len(xs) - 1 and 0 <= k < len(zs) - 1):
            return False
        cx, cz = (xs[i] + xs[i + 1]) / 2, (zs[k] + zs[k + 1]) / 2
        return not any(h[0] < cx < h[1] and h[2] < cz < h[3] for h in holes)

    def v(i, k, y):
        if (i, k, y) not in seen:
            seen[(i, k, y)] = bm.verts.new((xs[i], y, zs[k]))
        return seen[(i, k, y)]
    for i in range(len(xs) - 1):
        for k in range(len(zs) - 1):
            if not solid(i, k):
                continue
            for y in (y0, y1):
                bm.faces.new((v(i, k, y), v(i + 1, k, y), v(i + 1, k + 1, y), v(i, k + 1, y)))
            for di, dk, a, b in ((-1, 0, (i, k), (i, k + 1)), (1, 0, (i + 1, k), (i + 1, k + 1)), (0, -1, (i, k), (i + 1, k)), (0, 1, (i, k + 1), (i + 1, k + 1))):
                if not solid(i + di, k + dk):
                    bm.faces.new((v(*a, y0), v(*b, y0), v(*b, y1), v(*a, y1)))
    return _done(new_object(bm, "Llenc", mat), mat, bevel)


def frame(w, h, bar, y0, y1, mat, loc=(0, 0), rad=0.0, bevel=0.0, steps=5):
    """Marc rectangular (cantons rodons amb `rad`); (w, h) és la mida de fora i `loc` el centre (x, z)."""
    def contour(g):
        a, b, r = w / 2 - g, h / 2 - g, max(rad - g, 0.0)
        if rad <= 0.0:
            return [(a, b), (-a, b), (-a, -b), (a, -b)]
        out = []
        for k, (sx, sz) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
            for i in range(steps + 1):
                t = pi / 2 * (k + i / steps)
                out.append((sx * (a - r) + r * cos(t), sz * (b - r) + r * sin(t)))
        return out
    return ringed([contour(0.0), contour(bar)], y0, y1, mat, loc, bevel)


def ringed(contours, y0, y1, mat, loc=(0, 0), bevel=0.0):
    """Peça amb forat entre dos contorns (x, z) del mateix nombre de punts."""
    bm, out, inn = bmesh.new(), *contours
    n = len(out)
    rows = [[bm.verts.new((x + loc[0], y, z + loc[1])) for x, z in c] for c, y in ((out, y0), (out, y1), (inn, y1), (inn, y0))]
    for i in range(4):
        a, b = rows[i], rows[(i + 1) % 4]
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    return _done(new_object(bm, "Marc", mat), mat, bevel, 30.0)


def round_hole(x0, x1, z0, z1, cx, cz, r, y0, y1, mat, n=48, bevel=0.0):
    """Placa rectangular amb un forat rodó."""
    from math import atan2
    angs = sorted({round(tau * i / n, 5) for i in range(n)} | {round(atan2(z - cz, x - cx) % tau, 5) for x in (x0, x1) for z in (z0, z1)})
    out, inn = [], []
    for a in angs:
        c, s = cos(a), sin(a)
        k = min((((x1 if c > 0 else x0) - cx) / c) if abs(c) > 1e-6 else 1e9, (((z1 if s > 0 else z0) - cz) / s) if abs(s) > 1e-6 else 1e9)
        out.append((cx + c * k, cz + s * k))
        inn.append((cx + c * r, cz + s * r))
    return ringed([out, inn], y0, y1, mat, (0, 0), bevel)


def blob(cx, cz, rx, rz, seed=0, n=14, jag=0.25):
    """Contorn irregular per a escrostonats i forats."""
    rng = Random(seed)
    return [(cx + rx * (1 + rng.uniform(-jag, jag)) * cos(tau * i / n), cz + rz * (1 + rng.uniform(-jag, jag)) * sin(tau * i / n)) for i in range(n)]


def bitten(obj, bites, y0, y1, mat):
    """Arrenca de `obj` els contorns de `bites`: revoc caigut, xapa menjada."""
    cut(obj, [raw_poly(b, y0, y1, mat) for b in bites])
    one_material(obj)
    L._shade(obj, 32.0)
    return obj


def wavy(w, h, loc, mat, waves=9, amp=0.012, rot=(0, 0, 0), thick=0.0022, bend=0.0, seed=0, ragged=0.0, nv=3):
    """Xapa ondulada dreta; origen al mig de la vora de baix. `ragged` rosega la vora de dalt."""
    rng = Random(seed)
    teeth = [rng.uniform(0, ragged) for _ in range(waves * 4 + 1)]
    nu = waves * 4
    bm = bmesh.new()

    def at(u, v, s):
        x = -w / 2 + w * u / nu
        z = h * v / nv - (teeth[u] if v == nv else 0.0)
        q = noise.noise_vector(Vector((x * 1.5 + seed * 3.3, z * 1.3, 1.0))) * bend
        return Vector((x + q.x * 0.3, amp * sin(pi * u / 2) + q.y + s * thick / 2, z))
    rows = [[[bm.verts.new(at(u, v, s)) for u in range(nu + 1)] for v in range(nv + 1)] for s in (-1, 1)]
    for r in rows:
        for v in range(nv):
            for u in range(nu):
                bm.faces.new((r[v][u], r[v][u + 1], r[v + 1][u + 1], r[v + 1][u]))
    a, b = rows
    edge = [(0, u) for u in range(nu)] + [(v, nu) for v in range(nv)] + [(nv, u) for u in range(nu, 0, -1)] + [(v, 0) for v in range(nv, 0, -1)]
    for i, (v, u) in enumerate(edge):
        v2, u2 = edge[(i + 1) % len(edge)]
        bm.faces.new((a[v][u], a[v2][u2], b[v2][u2], b[v][u]))
    obj = new_object(bm, "Ondulada", mat)
    L._shade(obj, 65.0)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def leaves(center, spread, n, mat, seed=0, size=0.06, droop=0.0):
    """Manyoc de fulles amb una mica de gruix."""
    rng, bm = Random(seed), bmesh.new()
    for _ in range(n):
        a, e, k = rng.uniform(0, tau), rng.uniform(-0.3, 1.4), rng.uniform(0.35, 1.0) ** 0.5
        o = Vector((cos(a) * cos(e) * spread[0], sin(a) * cos(e) * spread[1], sin(e) * spread[2])) * k
        d = (o.normalized() + Vector((rng.uniform(-0.5, 0.5), rng.uniform(-0.5, 0.5), rng.uniform(-0.3, 0.5) - droop))).normalized()
        side = d.cross(Vector((rng.uniform(-0.4, 0.4), rng.uniform(-0.4, 0.4), 1))).normalized()
        up, s = side.cross(d), size * rng.uniform(0.7, 1.3)
        c = Vector(center) + o
        q = [c, c + d * s * 0.5 + side * s * 0.33, c + d * s - up * s * 0.12, c + d * s * 0.5 - side * s * 0.33]
        vs = [bm.verts.new(x) for x in q]
        t, b = bm.verts.new(c + d * s * 0.5 + up * s * 0.05), bm.verts.new(c + d * s * 0.5 - up * s * 0.07)
        for i in range(4):
            bm.faces.new((vs[i], vs[(i + 1) % 4], t))
            bm.faces.new((vs[(i + 1) % 4], vs[i], b))
    obj = new_object(bm, "Fulles", mat)
    L._shade(obj, 40.0)
    return add(obj)


def shard(pts, y, mat, t=0.006):
    return poly(pts, y - t / 2, y + t / 2, mat)


def screw(x, y, z, mat="MAT_FnIron", r=0.011, out=0.008):
    turn([(r, 0), (r, out * 0.4), (r * 0.6, out), (0, out)], mat, (x, y, z), (pi / 2, 0, 0), segs=8)
