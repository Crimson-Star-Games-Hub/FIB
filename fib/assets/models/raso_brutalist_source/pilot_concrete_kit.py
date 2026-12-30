"""Kit de formigó encofrat: murs i sostres de taulons, pòrtics, desguassos i runa.

El fan servir el clavegueram i el búnker. Les cares són les de `pilot_facade`
vistes des de dins (`o` creix cap a fora) i `point()` és el de les catacumbes:
(a, t) són les coordenades de Godot (x, z) o (z, x) segons l'eix.
"""
import random
from math import cos, pi, sin, tau

import bmesh
import bpy
from mathutils import Vector, noise

import furn_lib as F
import mansion_builder_lib as L
from pilot_car import loft, new_object
from pilot_catacumbes_inside import point
from pilot_facade import fbox, place
from pilot_props import chunk

DARK = "MAT_FnShadow"
X90, Y90 = (pi / 2, 0, 0), (0, pi / 2, 0)


def pipe(p, points, r, mat, bend=0.12, segs=12):
    F.pipe(points, r, mat, bend, segs)
    p.append(F.P.pop())


def _lines(lo, hi, step, marks=()):
    n = max(1, round((hi - lo) / step))
    vals = {round(lo + (hi - lo) * i / n, 4) for i in range(n + 1)}
    vals |= {round(m, 4) for m in marks if lo < m < hi}
    out = []
    for v in sorted(vals):
        if not out or v - out[-1] > 0.012:
            out.append(v)
    return out


def boards(p, pt, inward, us, vs, holes, mat, seed=0, depth=0.007, panel=1):
    """Superfície encofrada: cada tauló queda a una fondària diferent.

    `pt(u, v, d)` dona el punt sortit `d` cap a la sala; `panel` és cada quantes
    divisions de `u` canvia el plafó.
    """
    rng = random.Random(seed)
    inward = Vector(inward)
    lift = {}

    def off(i, k):
        key = (i // panel, k)
        if key not in lift:
            lift[key] = rng.uniform(0.0, depth)
        return lift[key]

    def open_(i, k):
        if not (0 <= i < len(us) - 1 and 0 <= k < len(vs) - 1):
            return True
        cu, cv = (us[i] + us[i + 1]) / 2, (vs[k] + vs[k + 1]) / 2
        return any(a < cu < b and c < cv < d for a, b, c, d in holes)
    bm = bmesh.new()
    facing = bm.faces.layers.float_vector.new(L.FACING)

    def quad(pts, normal):
        bm.faces.new([bm.verts.new(q) for q in pts])[facing] = normal
    for i in range(len(us) - 1):
        for k in range(len(vs) - 1):
            if open_(i, k):
                continue
            a, b, c, d, h = us[i], us[i + 1], vs[k], vs[k + 1], off(i, k)
            quad([pt(a, c, h), pt(b, c, h), pt(b, d, h), pt(a, d, h)], inward)
            for ni, nk, e0, e1 in ((i + 1, k, (b, c), (b, d)), (i, k + 1, (a, d), (b, d))):
                if open_(ni, nk):
                    continue
                g = off(ni, nk)
                if abs(g - h) < 0.0008:
                    continue
                toward = Vector(pt(us[i] + 1, vs[k], 0)) - Vector(pt(us[i], vs[k], 0)) if ni != i else Vector(pt(us[i], vs[k] + 1, 0)) - Vector(pt(us[i], vs[k], 0))
                quad([pt(*e0, h), pt(*e1, h), pt(*e1, g), pt(*e0, g)], toward * (1 if h > g else -1))
    mesh = bpy.data.meshes.new("Taulons")
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("Taulons", mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    p.append(obj)


def board_wall(p, face, u0, u1, z0, z1, o, mat, holes=(), seed=0, row=0.22, panel=1.5, depth=0.007):
    """Mur de taulons horitzontals; `holes` són [u0, u1, z0, z1]."""
    us = _lines(u0, u1, panel, [v for h in holes for v in h[:2]])
    vs = _lines(z0, z1, row, [v for h in holes for v in h[2:]])
    boards(p, lambda u, z, d: place(face, u, o - d, z), place(face, 0, -1, 0), us, vs, holes, mat, seed, depth)


def board_ceiling(p, x0, x1, z0, z1, y, mat, holes=(), seed=0, along="z", row=0.24, panel=1.8, depth=0.006):
    """Sostre de taulons (coordenades de Godot); `along` diu cap on corren."""
    hs = [(a, b, -d, -c) for a, b, c, d in holes]
    us = _lines(x0, x1, row if along == "z" else panel, [v for h in hs for v in h[:2]])
    vs = _lines(-z1, -z0, panel if along == "z" else row, [v for h in hs for v in h[2:]])
    boards(p, lambda u, v, d: (u, v, y - d), (0, 0, -1), us, vs, hs, mat, seed, depth)


def plugs(p, face, items, mat, r=0.024):
    """Taps de morter dels forats de tirant: [(u, o, z)]."""
    bm = bmesh.new()
    for u, o, z in items:
        rows = [[bm.verts.new(place(face, u + k * cos(tau * i / 8), o - d, z + k * sin(tau * i / 8))) for i in range(8)] for k, d in ((r, -0.004), (r, 0.009), (r * 0.72, 0.004))]
        for a, b in zip(rows, rows[1:]):
            for i in range(8):
                bm.faces.new((a[i], a[(i + 1) % 8], b[(i + 1) % 8], b[i]))
        bm.faces.new(rows[-1])
        bm.faces.new(rows[0][::-1])
    if items:
        p.append(new_object(bm, "Taps", mat))
    else:
        bm.free()


def frame(p, axis, a0, a1, t, floor, ceil, mat, width=0.36, leg=0.22, drop=0.34, haunch=(0.75, 0.52), sides="lr", chamfer=0.028):
    """Pòrtic de formigó d'una peça: pilars, cartel·les i jàssera.

    `a0` i `a1` són les cares dels murs; sense pilar a un costat, la jàssera hi
    entra directament.
    """
    soffit = ceil - drop
    inner, outer = [], []

    def leg_path(a, s, on):
        if not on:
            return [((a, soffit), (a, ceil + 0.05))]
        x = a + s * leg
        out = [((x, floor + (soffit - haunch[1] - floor) * k / 4), (a - s * 0.05, floor + (soffit - haunch[1] - floor) * k / 4)) for k in range(5)]
        return out + [((x + s * haunch[0], soffit), (a - s * 0.05, ceil + 0.05))]
    left = leg_path(a0, 1, "l" in sides)
    right = leg_path(a1, -1, "r" in sides)
    b0, b1 = left[-1][0][0], right[-1][0][0]
    mid = [((b0 + (b1 - b0) * k / 6, soffit), (b0 + (b1 - b0) * k / 6, ceil + 0.05)) for k in range(1, 6)]
    for q in left + mid + right[::-1]:
        inner.append(q[0])
        outer.append(q[1])
    rings = []
    w = width / 2
    for a, b in zip(inner, outer):
        a, b = Vector(a), Vector(b)
        c = a + (b - a).normalized() * chamfer
        rings.append([point(axis, q.x, t + d, q.y) for q, d in ((a, -w + chamfer), (a, w - chamfer), (c, w), (b, w), (b, -w), (c, -w))])
    obj = loft(rings, "Portic", mat)
    L._shade(obj, 24.0)
    p.append(obj)


def beam(p, a, b, w, h, mat, bevel=0.022):
    """Jàssera recta penjada: `a` i `b` són els punts de l'eix a la cara de sota."""
    a, b = Vector(a), Vector(b)
    p.append(L.bar3(a + Vector((0, 0, h / 2)), b + Vector((0, 0, h / 2)), w, h, mat, bevel))


def door_case(p, face, u, w, top, o0, o1, floor, mat, t=0.20, proj=0.045, head=0.30):
    """Brancals i llinda que travessen el mur entre `o0` (dins) i `o1`."""
    o, d = (o0 + o1) / 2, o1 - o0 + 2 * proj
    for s in (-1, 1):
        p.append(fbox(face, u + s * (w / 2 + t / 2 - 0.004), o, (floor + top) / 2 - 0.02, t, d, top - floor + 0.04, mat, 0.022))
    p.append(fbox(face, u, o, top + head / 2 - 0.004, w + 2 * t + 0.10, d + 0.03, head, mat, 0.026))


def band(p, face, spans, o, z0, z1, mat, proj=0.016, lip=0.012):
    """Faixa arran de mur amb el cantell de dalt matat."""
    prof = [(-0.02, z0), (proj, z0), (proj, z1 - lip), (proj * 0.4, z1), (-0.02, z1)]
    for a, b in spans:
        if b - a < 0.06:
            continue
        n = max(1, round((b - a) / 1.6))
        obj = loft([[place(face, a + (b - a) * i / n, o - d, z) for d, z in prof] for i in range(n + 1)], "Faixa", mat)
        L._shade(obj, 30.0)
        p.append(obj)


def cuts(a, b, holes):
    """Trams lliures de `a` a `b` descomptant els intervals `holes`."""
    out, at = [], a
    for c0, c1 in sorted(holes):
        if c0 > at + 0.02:
            out.append((at, min(c0, b)))
        at = max(at, c1)
    if b > at + 0.02:
        out.append((at, b))
    return out


def drip(p, pt, us, height, mat, seed=0, thick=0.012):
    """Vora de llot enganxada: `pt(u, h, d)` i l'alçada irregular `height(u)`."""
    rings = []
    for u in us:
        h = max(0.02, height(u))
        wob = 0.5 + 0.5 * noise.noise(Vector((u * 5.3, seed, 0.3)))
        d = thick * (0.5 + wob)
        rings.append([pt(u, *q) for q in ((-0.03, -0.012), (-0.03, d), (h * 0.35, d * 1.15), (h * 0.8, d * 0.6), (h, -0.004), (h, -0.012))])
    obj = loft(rings, "Llot", mat)
    L._shade(obj, 60.0)
    p.append(obj)


def slime_edge(p, face, u0, u1, o, z, mat, h=0.11, seed=0):
    n = max(3, int((u1 - u0) / 0.22))
    us = [u0 + (u1 - u0) * i / n for i in range(n + 1)]

    def height(u):
        return h * (0.65 + 0.55 * noise.noise(Vector((u * 0.9, seed, 1.0))) + 0.35 * noise.noise(Vector((u * 4.1, seed, 2.0))))
    drip(p, lambda u, a, d: place(face, u, o - d, z + a), us, height, mat, seed)


def tongue(p, face, u, w, o, z0, z1, mat, seed=0):
    """Regalim de llot que baixa d'un desguàs."""
    n, m = 9, 8
    rng = random.Random(seed)
    phase = rng.uniform(0, 9)
    rows = []
    for k in range(n + 1):
        t = k / n
        z = z1 + (z0 - z1) * t
        half = w / 2 * (0.75 + 0.5 * t + 0.35 * noise.noise(Vector((t * 4, phase, 0))))
        mid = u + 0.05 * noise.noise(Vector((t * 3, phase, 5)))
        ring = []
        for i in range(m + 1):
            s = 2 * i / m - 1
            d = 0.020 * (1 - s * s) * (0.7 + 0.5 * noise.noise(Vector((s * 3, t * 6, phase))))
            ring.append(place(face, mid + s * half, o - d - 0.001, z))
        ring += [place(face, mid + half, o + 0.012, z), place(face, mid - half, o + 0.012, z)]
        rows.append(ring)
    obj = loft(rows, "Regalim", mat)
    L._shade(obj, 60.0)
    p.append(obj)


def outfall(p, face, u, z, r, o, collar, metal, slime, floor=0.0, cover="bars", seed=0):
    """Boca de desguàs amb anell de formigó, fons fosc i reixa o clapeta."""
    c = Vector(place(face, u, o, z))
    n = Vector(place(face, 0, -1, 0))
    rot = n.to_track_quat("Z", "Y").to_euler()

    def turned(prof, mat, segs=36, angle=35.0):
        p.append(L.lathe(prof, mat_name=mat, segments=segs, loc=c, rot=rot, angle=angle))
    turned([(r + 0.02, -0.03), (r + 0.17, -0.03), (r + 0.17, 0.09), (r + 0.145, 0.115), (r + 0.03, 0.125), (r, 0.10), (r, -0.02), (r + 0.02, -0.03)], collar)
    turned([(0, 0.004), (r + 0.01, 0.004), (r + 0.01, -0.02), (0, -0.02)], DARK, 24)
    if cover == "bars":
        turned([(r - 0.035, 0.112), (r + 0.02, 0.112), (r + 0.02, 0.140), (r - 0.035, 0.140), (r - 0.035, 0.112)], metal)
        k = max(3, int(r * 2 / 0.12))
        for i in range(1, k):
            x = -r + 2 * r * i / k
            h = (r * r - x * x) ** 0.5
            for a, b in (((u + x, z - h), (u + x, z + h)),):
                p.append(L.bar3(place(face, a[0], o - 0.127, a[1]), place(face, b[0], o - 0.127, b[1]), 0.020, 0.020, metal, 0.0))
        p.append(L.bar3(place(face, u - r, o - 0.140, z), place(face, u + r, o - 0.140, z), 0.036, 0.012, metal, 0.0))
    elif cover == "flap":
        hinge = Vector(place(face, u, o - 0.15, z + r + 0.05))
        tilt = 0.32
        q = Vector(place(face, u, o - 0.15 - sin(tilt) * r, z + r + 0.05 - cos(tilt) * r * 1.06))
        rot2 = (n * cos(tilt) + Vector((0, 0, 1)) * sin(tilt)).to_track_quat("Z", "Y").to_euler()
        p.append(L.lathe([(0, 0.032), (r * 0.30, 0.030), (r * 0.34, 0.018), (r * 0.9, 0.012), (r * 0.94, 0.024), (r + 0.045, 0.024), (r + 0.045, -0.008), (0, -0.008)], mat_name=metal, segments=36, loc=q, rot=rot2, angle=30.0))
        for s in (-1, 1):
            a = Vector(place(face, u + s * r * 0.42, o - 0.02, z + r + 0.10))
            b = Vector(place(face, u + s * r * 0.42, o - 0.16, z + r + 0.05))
            e = Vector(place(face, u + s * r * 0.42, o - 0.17 - sin(tilt) * r * 0.55, z + r + 0.04 - cos(tilt) * r * 0.55))
            p.append(L.bar3(a, b, 0.05, 0.03, metal, 0.004))
            p.append(L.bar3(b, e, 0.05, 0.022, metal, 0.004))
        p.append(L.bar3(hinge + Vector(place(face, -r * 0.55, 0, 0)), hinge + Vector(place(face, r * 0.55, 0, 0)), 0.028, 0.028, metal, 0.006))
    if slime:
        tongue(p, face, u, r * 0.8, o, floor, z - r * 0.98 - 0.10, slime, seed)


def flanged(p, pts, r, mat, flange, bend=0.0, every=2.6, start=0.6):
    """Canonada amb brides reblades cada tram recte."""
    pipe(p, pts, r, mat, bend, 14)
    for a, b in zip(pts, pts[1:]):
        a, b = Vector(a), Vector(b)
        d = b - a
        rot = d.to_track_quat("Z", "Y").to_euler()
        n = int((d.length - start) / every) + 1 if d.length > start * 1.5 else 0
        for i in range(n):
            q = a + d.normalized() * (start + every * i)
            for k in (-1, 1):
                p.append(L.lathe([(r - 0.004, -0.009), (r + 0.036, -0.009), (r + 0.036, 0.009), (r - 0.004, 0.009)], mat_name=flange, segments=18, loc=q + d.normalized() * 0.0105 * k, rot=rot, angle=30.0))


def hanger(p, face, u, o, z, r, mat, reach):
    """Mènsula amb abraçadora que aguanta una canonada."""
    p.append(fbox(face, u, o - reach / 2, z - r - 0.022, 0.045, reach + 0.02, 0.040, mat, 0.0))
    p.append(fbox(face, u, o - 0.006, z - r - 0.04, 0.10, 0.018, 0.20, mat, 0.003))
    c = Vector(place(face, u, o - reach + r + 0.02, z))
    rot = Vector(place(face, 1, 0, 0)).to_track_quat("Z", "Y").to_euler()
    p.append(L.lathe([(r + 0.001, -0.02), (r + 0.009, -0.02), (r + 0.009, 0.02), (r + 0.001, 0.02)], mat_name=mat, segments=18, loc=c, rot=rot, angle=30.0))


def slab_chunk(p, rng, size, loc, rot, mat, steel, bars=5):
    """Llosa arrencada: cares planes, cantells trencats i armadura sortint."""
    sx, sy, sz = size
    n = 26
    bm = bmesh.new()
    edge = []
    for i in range(n):
        a = tau * i / n
        c, s = cos(a), sin(a)
        k = 1 / max(abs(c), abs(s))
        edge.append((c * k * sx / 2 * rng.uniform(0.84, 1.0), s * k * sy / 2 * rng.uniform(0.84, 1.0)))
    rows = []
    for z, g in ((-sz / 2, 0.94), (-sz / 6, 1.0), (sz / 6, 1.03), (sz / 2, 0.96)):
        rows.append([bm.verts.new((x * g * rng.uniform(0.96, 1.02), y * g * rng.uniform(0.96, 1.02), z)) for x, y in edge])
    for a, b in zip(rows, rows[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bm.faces.new(rows[0])
    bm.faces.new(rows[-1])
    obj = new_object(bm, "Llosa", mat)
    L._shade(obj, 20.0)
    with F.group(loc, rot):
        F.P.append(obj)
        for i in range(bars):
            y = -sy * 0.38 + sy * 0.76 * i / max(1, bars - 1)
            x = sx * 0.42
            F.pipe([(x - 0.2, y, 0), (x + 0.16, y + rng.uniform(-0.05, 0.05), rng.uniform(-0.05, 0.05)), (x + rng.uniform(0.3, 0.6), y + rng.uniform(-0.16, 0.16), rng.uniform(-0.32, 0.12))], 0.009, steel, 0.12, 6)
    p.extend(F.P)
    F.P.clear()


def spoil(p, axis_len, half, z_of, mat, seed=0, nx=26, nz=22):
    """Talús de terra i runa: `z_of(x, t)` dona l'alçada; tanca una galeria."""
    bm = bmesh.new()
    facing = bm.faces.layers.float_vector.new(L.FACING)
    rows = []
    t0, t1 = axis_len
    for j in range(nz + 1):
        t = t0 + (t1 - t0) * j / nz
        row = []
        for i in range(nx + 1):
            x = -half + 2 * half * i / nx
            q = Vector((x * 1.3, t * 1.3, seed))
            z = z_of(x, t) + 0.22 * noise.noise(q) + 0.09 * noise.noise(q * 3.1) + 0.04 * noise.noise(q * 7.3)
            row.append(bm.verts.new((x, -t, z)))
        rows.append(row)
    for a, b in zip(rows, rows[1:]):
        for i in range(nx):
            bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))[facing] = (0.0, 0.0, 1.0)
    mesh = bpy.data.meshes.new("Talus")
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("Talus", mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    L._shade(obj, 45.0)
    p.append(obj)


def stones(p, rng, items, mats):
    """Trossos solts: [(x, z, y, mida)]."""
    for x, z, y, s in items:
        p.append(chunk(rng, (s, s * rng.uniform(0.6, 1.0), s * rng.uniform(0.4, 0.75)), rng.choice(mats), (x, -z, y)))
