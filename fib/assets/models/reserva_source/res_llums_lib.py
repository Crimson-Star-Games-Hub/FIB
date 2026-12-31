"""Ajudants comuns dels llums de la reserva: closques amb gruix, cadenes, bombetes, espelmes i foc."""
import random
from math import cos, pi, sin, tau

import bmesh
import bpy
import furn_lib as F
import mansion_builder_lib as L
from furn_lib import add, ball, box, cyl, group, pipe, ring, turn
from mathutils import Vector
from pilot_car import catmull, loft, new_object

G, GOLD, LAC, BRZ = "MAT_FnBrass", "MAT_RvGold", "MAT_FnLacquer", "MAT_FnBronzeDark"
IRON, CHR, STL, BAK = "MAT_RvCastIron", "MAT_FnChrome", "MAT_FnSteel", "MAT_FnBakelite"
GLOBE, ALA, BULB, SHADE, GREEN = "MAT_FnGlobe", "MAT_FnAlabaster", "MAT_RvBulbWarm", "MAT_FnLampShade", "MAT_FnGlassShade"
CLEAR, MILK, FLAME, EMBER, WAX = "MAT_FnGlassClear", "MAT_RvGlassMilk", "MAT_RvFlame", "MAT_RvEmber", "MAT_RvWax"
RUB, BLK = "MAT_FnRubber", "MAT_FnBlack"


def curve(pts, steps=3):
    """Corba suau que passa per tots els punts."""
    return catmull([Vector(p) for p in pts], steps)


def tube(path, r, mat, segs=8, taper=None, flat=1.0):
    """Tub que segueix els punts tal com són; `flat` l'aixafa en platina."""
    path = [Vector(p) for p in path]
    d = (path[1] - path[0]).normalized()
    side = d.cross(Vector((0, 0, 1)))
    if side.length < 0.1:
        side = d.cross(Vector((0, 1, 0)))
    rings, last = [], len(path) - 1
    for i, q in enumerate(path):
        d = (path[min(i + 1, last)] - path[max(i - 1, 0)]).normalized()
        side = (side - d * side.dot(d)).normalized()
        up = d.cross(side)
        k = r if taper is None else r + (taper - r) * i / last
        rings.append([q + (side * cos(tau * j / segs) * flat + up * sin(tau * j / segs)) * k for j in range(segs)])
    obj = loft(rings, "Tub", mat)
    L._shade(obj, 50.0)
    return add(obj)


def arm(pts, r, mat, steps=4, segs=8, taper=None):
    """Braç corbat suau que passa pels punts."""
    return tube(curve(pts, steps), r, mat, segs, taper)


def aim(loc, d):
    """Grup amb l'eix Z local apuntant cap a `d`."""
    return group(loc, Vector(d).to_track_quat("Z", "Y").to_euler())


def revolve(pts, mat, loc=(0, 0, 0), rot=(0, 0, 0), segs=28, angle=40.0, fn=None, closed=False, a0=0.0, a1=tau):
    """Revolució sense tapes; `fn(a, s, r, z)` deforma cada punt i `a0..a1` en fa només un tros."""
    full = a1 - a0 > tau - 1e-4
    n = len(pts)
    m = segs if full else segs + 1
    bm, rows = bmesh.new(), []
    for i, (r, z) in enumerate(pts):
        if r < 1e-5:
            rows.append([bm.verts.new((0, 0, z))])
            continue
        row = []
        for j in range(m):
            a = a0 + (a1 - a0) * j / segs
            q, h = fn(a, i / max(1, n - 1), r, z) if fn else (r, z)
            row.append(bm.verts.new((q * cos(a), q * sin(a), h)))
        rows.append(row)
    for i in range(n if closed else n - 1):
        p, q = rows[i], rows[(i + 1) % n]
        for j in range(segs):
            k = (j + 1) % m
            f = [p[0]] if len(p) == 1 else [p[j], p[k]]
            f += [q[0]] if len(q) == 1 else [q[k], q[j]]
            if len(f) > 2:
                bm.faces.new(f)
    if not full and closed:
        for j in (0, m - 1):
            f = [row[j if len(row) > 1 else 0] for row in rows]
            half = n // 2
            for i in range(half - 1):
                quad = (f[i], f[i + 1], f[n - 2 - i], f[n - 1 - i])
                if len(set(quad)) == 4:
                    bm.faces.new(quad)
    obj = new_object(bm, "Closca", mat)
    L._shade(obj, angle)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def shell(pts, t, mat, loc=(0, 0, 0), rot=(0, 0, 0), segs=28, angle=40.0, smooth=0, fn=None, a0=0.0, a1=tau):
    """Pantalla o campana amb gruix real, oberta pels extrems que no toquin l'eix."""
    if smooth:
        pts = [(max(0.0, q.x), q.y) for q in catmull([Vector((a, b, 0)) for a, b in pts], smooth)]
    n, inner = len(pts), []
    nrm = []
    for i in range(n):
        a, b = pts[max(0, i - 1)], pts[min(n - 1, i + 1)]
        d = Vector((b[0] - a[0], b[1] - a[1]))
        d = d.normalized() if d.length > 1e-9 else Vector((0, 1))
        nrm.append(Vector((-d.y, d.x)))
    if sum(q.x * p[0] for q, p in zip(nrm, pts)) > 0:
        nrm = [-q for q in nrm]
    for (r, z), q in zip(pts, nrm):
        inner.append((0.0, z + q.y * t) if r < 1e-5 else (max(0.0005, r + q.x * t), z + q.y * t))
    loop = list(pts) + inner[::-1]
    f2 = None
    if fn:
        def f2(a, s, r, z):
            k = s * (2 * n - 1)
            return fn(a, (k if k < n else 2 * n - 1 - k) / (n - 1), r, z)
    return revolve(loop, mat, loc, rot, segs, angle, f2, True, a0, a1)


def hoop(r0, r1, z0, z1, mat, segs=32, angle=40.0, loc=(0, 0, 0), rot=(0, 0, 0)):
    """Anella de secció rectangular amb els cantells matats."""
    b = min(r1 - r0, z1 - z0) * 0.22
    return revolve([(r0, z0), (r1 - b, z0), (r1, z0 + b), (r1, z1 - b), (r1 - b, z1), (r0, z1)], mat, loc, rot, segs, angle, None, True)


def chain(a, b, mat=G, link=0.034, r=0.0032):
    """Cadena de baules alternades entre dos punts."""
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    s = d.cross(Vector((0, 1, 0)) if abs(d.y) < 0.9 else Vector((1, 0, 0))).normalized()
    t = d.cross(s)
    pitch = link * 0.74
    n = max(1, round((b - a).length / pitch))
    bm = bmesh.new()
    for i in range(n):
        c = a + (b - a) * (i + 0.5) / n
        u = s if i % 2 else t
        w = t if i % 2 else s
        rows = []
        for j in range(8):
            q = tau * j / 8
            o = d * (link / 2 - r) * cos(q) + u * (link * 0.30) * sin(q)
            e = (d * cos(q) + u * sin(q)).normalized()
            rows.append([bm.verts.new(c + o + (e * cos(tau * k / 4) + w * sin(tau * k / 4)) * r) for k in range(4)])
        for j in range(8):
            for k in range(4):
                bm.faces.new((rows[j][k], rows[j][(k + 1) % 4], rows[(j + 1) % 8][(k + 1) % 4], rows[(j + 1) % 8][k]))
    obj = new_object(bm, "Cadena", mat)
    L._shade(obj, 80.0)
    return add(obj)


def gems(points, mat=CLEAR, long=1.5):
    """Moltes llàgrimes de vidre tallat en una sola malla: (centre, mida)."""
    bm = bmesh.new()
    for c, s in points:
        c = Vector(c)
        top, low = bm.verts.new(c + Vector((0, 0, s))), bm.verts.new(c - Vector((0, 0, s * long)))
        mid = [bm.verts.new(c + Vector((cos(tau * k / 6), sin(tau * k / 6), 0)) * s * 0.72) for k in range(6)]
        for k in range(6):
            bm.faces.new((mid[k], mid[(k + 1) % 6], top))
            bm.faces.new((mid[(k + 1) % 6], mid[k], low))
    return add(new_object(bm, "Vidrets", mat))


def strand(a, b, sag, n, s=0.008):
    """Punts d'una garlanda de vidrets penjada entre dos punts."""
    a, b = Vector(a), Vector(b)
    return [(a.lerp(b, i / n) - Vector((0, 0, sag * 4 * (i / n) * (1 - i / n))), s) for i in range(n + 1)]


def canopy(r=0.07, mat=G, h=0.05):
    """Floró de sostre, de z = 0 cap avall."""
    turn([(0, 0), (r, 0), (r, -h * 0.16), (r * 0.90, -h * 0.30), (r * 0.62, -h * 0.60), (r * 0.26, -h * 0.82), (r * 0.18, -h * 1.15), (0, -h * 1.15)],
         mat, segs=28)


def bulb(loc, d=(0, 0, -1), r=0.030, mat=BULB, base=BAK, s=1.0):
    """Bombeta amb portalàmpades; `loc` és el cul del portalàmpades i `d` cap a on mira."""
    with aim(loc, d):
        k = r / 0.030
        turn([(0, 0), (0.014 * k, 0), (0.019 * k, 0.005 * k), (0.019 * k, 0.034 * k), (0.021 * k, 0.036 * k), (0.021 * k, 0.041 * k), (0.016 * k, 0.043 * k), (0, 0.043 * k)], base, segs=14)
        turn([(0.0125 * k, 0.040 * k), (0.013 * k, 0.052 * k), (0.018 * k, 0.064 * k), (0.029 * k, 0.086 * k), (0.030 * k, 0.100 * k), (0.024 * k, 0.116 * k), (0.011 * k, 0.1245 * k), (0, 0.126 * k)],
             mat, segs=14, angle=80)


def flame(x, y, z, s=0.045, mat=FLAME, lean=0.0):
    """Flama petita d'espelma o de ble."""
    w = s * 0.17
    prof = [(0.25, 0), (0.85, 0.16), (1.0, 0.32), (0.72, 0.56), (0.32, 0.80), (0.04, 1.0)]
    rings = [[(x + w * r * cos(tau * j / 8) + lean * s * h * h, y + w * r * sin(tau * j / 8), z + s * h) for j in range(8)] for r, h in prof]
    obj = loft(rings, "Flama", mat)
    L._shade(obj, 80.0)
    return add(obj)


def candle(x, y, z, r=0.011, h=0.16, lit=True, seed=0, mat=WAX, drips=3, lean=(0.0, 0.0)):
    """Espelma amb la vora fosa, regalims i ble."""
    rng = random.Random(seed * 7 + 3)
    ph = rng.uniform(0, tau)
    with group((x, y, z), (lean[0], lean[1], 0)):
        def melt(a, s, q, zz):
            return (q * (1 + 0.04 * sin(3 * a + ph)), zz + (0.22 * r * sin(a + ph) + 0.12 * r * sin(2 * a - ph) if zz > h * 0.8 else 0))
        revolve([(0, 0), (r * 1.04, 0), (r, h * 0.35), (r * 0.97, h * 0.82), (r * 0.95, h - r * 0.25), (r * 0.80, h), (r * 0.55, h - r * 0.35), (0, h - r * 0.45)],
                mat, segs=14, angle=70, fn=melt)
        for i in range(drips):
            a = ph + tau * i / max(1, drips) + rng.uniform(-0.5, 0.5)
            ln, w = h * rng.uniform(0.18, 0.62), r * rng.uniform(0.16, 0.26)
            c, s = cos(a), sin(a)
            pipe([(c * r * 0.84, s * r * 0.84, h - r * 0.30), (c * r * 0.99, s * r * 0.99, h - r * 0.62), (c * r * 1.02, s * r * 1.02, h - ln)], w * 0.8, mat, r * 0.3, 6, 2, w * 1.25)
            ball(w * 1.35, (c * r * 1.02, s * r * 1.02, h - ln), mat, (1, 1, 1.4), 6)
        pipe([(0, 0, h - r * 0.7), (0.0004, 0, h + 0.006), (0.002, 0, h + 0.011)], 0.0009, "MAT_FnCoal", 0.0, 5, 1)
        if lit:
            flame(0.001, 0, h + 0.004, 0.030 + r * 1.2, lean=0.06)


def candle_bulb(x, y, z, h=0.075, mat=WAX):
    """Falsa espelma elèctrica amb bombeta de flama."""
    cyl(0.0115, h, (x, y, z + h / 2), mat, segs=12)
    turn([(0, 0), (0.0085, 0), (0.0085, 0.010), (0.0150, 0.026), (0.0145, 0.038), (0.0060, 0.062), (0, 0.072)], BULB, (x, y, z + h), segs=10, angle=80)


def fire(x, y, z, r, h, n=9, seed=0, core=EMBER):
    """Foguera: llengües torçades que s'ajunten cap al mig."""
    rng = random.Random(seed)
    for i in range(n):
        a = tau * i / n + rng.uniform(-0.3, 0.3)
        q = r * (0.15 if i % 3 == 0 else rng.uniform(0.45, 0.85))
        hh = h * (rng.uniform(0.75, 1.0) if i % 3 == 0 else rng.uniform(0.35, 0.65))
        w, tw = r * rng.uniform(0.20, 0.32), rng.uniform(0, tau)
        rings = []
        for k in range(8):
            t = k / 7
            cx = x + q * cos(a) * (1 - 0.75 * t) + w * 0.55 * sin(tw + t * 5) * t
            cy = y + q * sin(a) * (1 - 0.75 * t) + w * 0.55 * cos(tw + t * 4) * t
            rad = w * max(0.02, (0.55 + 1.6 * t) * (1 - t) ** 1.1)
            rings.append([(cx + rad * cos(tau * j / 7) * 1.1, cy + rad * sin(tau * j / 7) * 0.7, z - 0.0019 * i + hh * t) for j in range(7)])
        obj = loft(rings, "Flama", core if i % 4 == 3 else FLAME)
        L._shade(obj, 80.0)
        add(obj)


def rocks(x, y, z, r, n, mat, size, seed=0, dome=0.0):
    """Pila de brases, carbons o pedres angulosos."""
    rng = random.Random(seed)
    for i in range(n):
        q, a = r * rng.random() ** 0.5, rng.uniform(0, tau)
        s = size * rng.uniform(0.7, 1.25)
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=1, radius=s)
        for v in bm.verts:
            v.co *= rng.uniform(0.72, 1.12)
        obj = new_object(bm, "Brasa", mat)
        obj.location = (x + q * cos(a), y + q * sin(a), z + dome * (1 - (q / r) ** 2) + rng.uniform(-0.2, 0.2) * s)
        obj.rotation_euler = (rng.uniform(0, 3), rng.uniform(0, 3), 0)
        L._shade(obj, 20.0)
        add(obj)


def log(a, b, r, mat="MAT_RvWoodBurnt", seed=0, segs=9):
    """Tronc o llenya entre dos punts, irregular."""
    rng = random.Random(seed)
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    s = d.cross(Vector((0.3, 0.2, 1))).normalized()
    t = d.cross(s)
    bumps = [rng.uniform(0.86, 1.12) for _ in range(segs)]
    rings = []
    for k in range(5):
        c = a.lerp(b, k / 4) + s * rng.uniform(-0.12, 0.12) * r
        rings.append([c + (s * cos(tau * j / segs) + t * sin(tau * j / segs)) * r * bumps[j] * (1 - 0.05 * k) for j in range(segs)])
    obj = loft(rings, "Tronc", mat)
    L._shade(obj, 40.0)
    return add(obj)


def plate(pts, y0, y1, mat, bevel=0.0015, loc=(0, 0, 0), rot=(0, 0, 0)):
    """Xapa retallada: contorn al pla XZ entre y0 i y1."""
    bm = bmesh.new()
    a, b = [[bm.verts.new((x, y, z)) for x, z in pts] for y in (y0, y1)]
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        bm.faces.new((a[i], a[j], b[j], b[i]))
    # Triangulat per orelles: el contorn pot ser esglaonat
    caps = [bm.faces.new(a), bm.faces.new(b[::-1])]
    bm.normal_update()
    bmesh.ops.triangulate(bm, faces=caps)
    obj = new_object(bm, "Xapa", mat)
    bpy.context.view_layer.update()
    L._finish_part(obj, mat, bevel, 1)
    if any(loc) or any(rot):
        with group(loc, rot):
            add(obj)
        return obj
    return add(obj)


def scroll(c, r0, turns, a0, side=1, n=22, plane="xz"):
    """Punts d'una voluta de ferro forjat que es tanca cap al centre `c`."""
    out = []
    for i in range(n + 1):
        t = i / n
        a, r = a0 + side * tau * turns * t, r0 * (1 - 0.80 * t)
        out.append((c[0] + r * cos(a), c[1], c[2] + r * sin(a)))
    return out


def screws(n, r, loc, mat=STL, s=0.005, rot=(0, 0, 0), a0=0.0):
    """Cercle de caps de cargol sobre una cara horitzontal (o girada amb `rot`)."""
    with group(loc, rot):
        for i in range(n):
            a = a0 + tau * i / n
            turn([(0, -0.002), (s, -0.002), (s * 0.9, s * 0.35), (s * 0.4, s * 0.55), (0, s * 0.55)], mat, (r * cos(a), r * sin(a), 0), segs=8)
