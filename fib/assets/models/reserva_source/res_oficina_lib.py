"""Ajudants comuns dels mòduls institucionals (oficina, escola i presó)."""
import random
from math import cos, pi, sin, tau

import bmesh
import bpy
from mathutils import Vector

import mansion_builder_lib as L
from furn_lib import add, box, cyl, group, picture, pipe, sheet, turn
from pilot_car import loft

PAPER, INK, OLD = "MAT_FnPaper", "MAT_FnInk", "MAT_FnPaperOld"


def prism(points, lo, hi, mat, axis="x", bevel=0.0, angle=35.0, segs=1):
    """Polígon extruït: `axis` x → punts (y, z); y → (x, z); z → (x, y)."""
    def at(u, v, w):
        return (w, u, v) if axis == "x" else ((u, w, v) if axis == "y" else (u, v, w))
    obj = loft([[at(u, v, w) for u, v in points] for w in (lo, hi)], "Prisma", mat)
    return add(L._finish_part(obj, mat, bevel, segs, angle))


def rrect(w, d, r, cx=0.0, cy=0.0, n=4):
    """Rectangle de cantells rodons, en sentit antihorari."""
    r = min(r, w / 2 - 1e-4, d / 2 - 1e-4)
    out = []
    for q, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        for i in range(n + 1):
            t = pi / 2 * (q + i / n)
            out.append((cx + sx * (w / 2 - r) + r * cos(t), cy + sy * (d / 2 - r) + r * sin(t)))
    return out


def shell(stations, mat, angle=40.0, n=4):
    """Carcassa emmotllada: seccions (ample, fons, z, radi, desplaçament y)."""
    obj = loft([[(x, y, s[2]) for x, y in rrect(s[0], s[1], s[3], 0.0, s[4] if len(s) > 4 else 0.0, n)] for s in stations], "Carcassa", mat)
    L._shade(obj, angle)
    return add(obj)


def crumple(r, loc, seed=0, mat=PAPER):
    """Bola de paper rebregat."""
    rng = random.Random(seed)
    o = L.sphere(r, loc, mat_name=mat, segments=9, rings=6)
    for v in o.data.vertices:
        v.co *= rng.uniform(0.74, 1.12)
    L._shade(o, 10.0)
    return add(o)


def page(x, y, z, a=0.0, seed=0, w=0.21, h=0.297, mat=PAPER, curl=0.02, lines=0):
    """Full amb una punta aixecada i, si es vol, ratlles d'escrit."""
    rng = random.Random(seed)
    cu, cv = rng.choice((0, 1)), rng.choice((0, 1))

    def fn(u, v):
        k = max(0.0, 1 - ((u - cu) ** 2 + (v - cv) ** 2) ** 0.5 / 0.7)
        return Vector(((u - 0.5) * w, (v - 0.5) * h, 0.0012 + curl * k * k))
    with group((x, y, z), (0, 0, a)):
        sheet(fn, 6, 6, 0.0009, mat)
        # Les ratlles segueixen el plec del full, prou separades perquè no parpellegin
        for i in range(lines):
            half, cy = rng.uniform(0.2, 0.36), 0.80 - 0.085 * i
            sheet(lambda u, v: fn(0.46 + (u - 0.5) * 2 * half, cy + (v - 0.5) * 0.014) + Vector((0, 0, 0.0022)), 3, 1, 0.0004, INK)


def pile(x, y, z, n=8, seed=0, spread=0.01, w=0.21, h=0.297, a=0.0, mat=PAPER):
    """Pila de fulls: blocs prims girats i un full solt a dalt."""
    rng = random.Random(seed)
    zz = z
    for i in range(n):
        t = rng.uniform(0.003, 0.008)
        box((w, h, t), (x + rng.uniform(-spread, spread), y + rng.uniform(-spread, spread), zz + t / 2 + 0.0003), mat if i % 3 else OLD, 0.0, (0, 0, a + rng.uniform(-0.14, 0.14)))
        zz += t + 0.0004
    page(x, y, zz, a + rng.uniform(-0.3, 0.3), seed, w, h, lines=5)
    return zz


def text(s, size, loc, mat=INK, rot=(pi / 2, 0, 0), depth=0.0008):
    """Lletres amb gruix mínim, centrades; de sèrie miren cap a -Y."""
    cu = bpy.data.curves.new("Text", "FONT")
    cu.body, cu.size, cu.extrude, cu.resolution_u = s, size, depth, 1
    cu.align_x, cu.align_y = "CENTER", "CENTER"
    tmp = bpy.data.objects.new("Text", cu)
    bpy.context.scene.collection.objects.link(tmp)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(tmp)
    bpy.data.objects.remove(tmp, do_unlink=True)
    # Sense cara del darrere: quedaria coplanar amb el suport
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.normal.z < -0.9], context="FACES")
    bm.to_mesh(me)
    bm.free()
    obj = bpy.data.objects.new("Text", me)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def printed(w, h, loc, mat, rot=(0, 0, 0), uv=(0, 0, 1, 1)):
    """Làmina impresa amb un retall de la textura (u0, v0, u1, v1)."""
    obj = picture(w, h, loc, mat, rot)
    lay = obj.data.uv_layers[0]
    for loop, (u, v) in zip(lay.data, ((uv[0], uv[1]), (uv[2], uv[1]), (uv[2], uv[3]), (uv[0], uv[3]))):
        loop.uv = (u, v)
    return obj


def screw(x, y, z, r=0.006, mat="MAT_FnSteel", rot=(pi / 2, 0, 0)):
    turn([(0, -0.002), (r, -0.002), (r * 0.9, 0.0012), (r * 0.4, 0.0024), (0, 0.0025)], mat, (x, y, z), rot, 8)


def coil(points, r, wire, mat, turns, segs=5, per=9):
    """Cable en espiral al llarg d'una línia de punts."""
    from pilot_car import catmull
    path = catmull([Vector(p) for p in points], 8)
    n = turns * per
    out = []
    for i in range(n + 1):
        t = i / n * (len(path) - 1)
        k = min(int(t), len(path) - 2)
        c = path[k].lerp(path[k + 1], t - k)
        d = (path[k + 1] - path[k]).normalized()
        s = d.cross(Vector((0.13, 0.21, 1))).normalized()
        out.append(c + (s * cos(tau * i / per) + d.cross(s) * sin(tau * i / per)) * r)
    pipe(out, wire, mat, 0, segs, 1)


def handset(mat="MAT_FnBakelite", length=0.20):
    """Auricular ajagut al llarg de X, mirant avall; el mànec queda a z ≈ 0.045."""
    h = length / 2
    rings = []
    for i in range(11):
        t = i / 10 * 2 - 1
        x, z = t * h * 0.94, 0.040 - 0.016 * t * t
        w = 0.013 + 0.006 * abs(t) ** 3
        rings.append([(x, w * 1.15 * cos(tau * j / 10), z + w * 0.8 * sin(tau * j / 10)) for j in range(10)])
    o = loft(rings, "Manec", mat)
    L._shade(o, 60.0)
    add(o)
    for s in (-1, 1):
        turn([(0, -0.012), (0.023, -0.012), (0.028, -0.008), (0.028, 0.004), (0.022, 0.016), (0.010, 0.024), (0, 0.025)], mat, (s * h * 0.86, 0, 0.012), (0, s * 0.16, 0), 18)


def dial(r=0.045, face=PAPER, mat="MAT_FnBakelite", hub="MAT_FnChrome"):
    """Disc de marcar pla a z = 0, mirant amunt; deu forats i el topall."""
    cyl(r * 1.10, 0.006, (0, 0, 0.003), mat, segs=28)
    cyl(r * 0.98, 0.003, (0, 0, 0.0070), face, segs=28)
    turn([(r * 0.44, 0), (r * 0.95, 0), (r * 0.95, 0.003), (r * 0.44, 0.003)], hub, (0, 0, 0.0100), segs=28)
    for k in range(10):
        t = tau * k / 12.5 + 0.9
        cyl(r * 0.135, 0.0024, (cos(t) * r * 0.71, sin(t) * r * 0.71, 0.0128), INK, segs=9)
    cyl(r * 0.40, 0.006, (0, 0, 0.0115), mat, segs=18, bevel=0.0015)
    with group((0, 0, 0.0145), (0, 0, 0.35)):
        box((0.006, r * 0.55, 0.003), (r * 0.80, -r * 0.30, 0), hub, 0.001, (0, 0, 0.5))


def reel(r, z=0.0, mat="MAT_RvAluminium", tape="MAT_RvPlasticBlack", fill=0.72, t=0.014, holes=3):
    """Bobina plana centrada a z: dues galtes amb finestres i la cinta enrotllada."""
    seg = 40
    for s in (-1, 1):
        zz = z + s * t / 2
        turn([(r * 0.93, zz - 0.0010), (r, zz - 0.0010), (r, zz + 0.0010), (r * 0.93, zz + 0.0010), (r * 0.93, zz - 0.0010)], mat, segs=seg)
        turn([(0, zz - 0.0010), (r * 0.34, zz - 0.0010), (r * 0.34, zz + 0.0010), (0, zz + 0.0010)], mat, segs=24)
        for k in range(holes):
            a0, span = tau * k / holes, tau / holes * 0.34
            pts = [(cos(a0 + span * (i / 4 - 0.5)) * rr, sin(a0 + span * (i / 4 - 0.5)) * rr) for rr, order in ((r * 0.33, range(5)), (r * 0.94, range(4, -1, -1))) for i in order]
            prism(pts, zz - 0.0008, zz + 0.0008, mat, "z")
    q = t / 2 - 0.0026
    turn([(r * 0.30, z - q), (r * fill, z - q), (r * fill, z + q), (r * 0.30, z + q), (r * 0.30, z - q)], tape, segs=seg)


def letter(w, h, mat=PAPER, seed=0):
    """Sobre pla a z = 0 amb la solapa i un segell."""
    box((w, h, 0.0022), (0, 0, 0.0012), mat, 0.0)
    rng = random.Random(seed)
    if rng.random() < 0.6:
        box((w * 0.12, h * 0.26, 0.0012), (w * 0.40, h * 0.30, 0.0030), rng.choice(("MAT_FnRed", "MAT_FnBookBlue", "MAT_FnBookGreen")), 0.0)
        for i in range(3):
            box((w * (0.36 - 0.06 * i), 0.0035, 0.001), (0, -h * 0.02 - h * 0.14 * i, 0.0028), INK, 0.0)
    else:
        for s in (-1, 1):
            box((w * 0.56, 0.0025, 0.001), (s * w * 0.23, h * 0.20, 0.0028), OLD, 0.0, (0, 0, s * 0.42))


def parcel(size, loc, a=0.0, seed=0, mat="MAT_FnCard", string="MAT_RvRope", tilt=(0, 0)):
    """Paquet embolicat amb paper, plecs als caps, cordill en creu i etiqueta."""
    from furn_lib import cushion
    sx, sy, sz = size
    rng = random.Random(seed)
    with group(loc, (tilt[0], tilt[1], a)):
        cushion((sx, sy, sz), (0, 0, sz / 2), mat, puff=0.015, r=0.010, wrinkle=0.0022, n=8, seed=seed)
        for s in (-1, 1):
            prism([(-sy * 0.40, 0.02), (sy * 0.40, 0.02), (0.0, sz * 0.62)], s * sx / 2 - 0.004, s * sx / 2 + 0.0035, mat, "x")
        ox, oy = rng.uniform(-0.12, 0.12) * sx, rng.uniform(-0.12, 0.12) * sy
        e = 0.0025
        pipe([(ox, -sy / 2 - e, e), (ox, -sy / 2 - e, sz + e * 1.6), (ox, sy / 2 + e, sz + e * 1.6), (ox, sy / 2 + e, e)], 0.0024, string, 0.008, 6, 2)
        pipe([(-sx / 2 - e * 2, oy, e), (-sx / 2 - e * 2, oy, sz + e * 1.6), (sx / 2 + e * 2, oy, sz + e * 1.6), (sx / 2 + e * 2, oy, e)], 0.0024, string, 0.008, 6, 2)
        for s in (-1, 1):
            pipe([(ox, oy, sz + 0.005), (ox + s * 0.020, oy + 0.014, sz + 0.017), (ox + s * 0.034, oy, sz + 0.008), (ox + s * 0.006, oy - 0.004, sz + 0.006)], 0.0022, string, 0.012, 5, 3)
            pipe([(ox, oy, sz + 0.006), (ox + s * 0.022, oy - 0.030, sz + 0.0055)], 0.0020, string, segs=5)
        box((sx * 0.32, sy * 0.26, 0.0016), (sx * 0.27 - ox * 0.2, -sy * 0.28, sz * 1.012 + 0.0016), PAPER, 0.0, (0, 0, 0.05))


def tube(points, r, mat, segs=6):
    """Tub que passa pels punts tal com són, sense arrodonir colzes (més barat que `pipe`)."""
    path = [Vector(p) for p in points]
    side, rings = None, []
    for i, q in enumerate(path):
        d = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
        if side is None:
            side = d.cross(Vector((0, 0, 1)))
            side = side if side.length > 0.1 else d.cross(Vector((0, 1, 0)))
        side = (side - d * side.dot(d)).normalized()
        up = d.cross(side)
        rings.append([q + (side * cos(tau * j / segs) + up * sin(tau * j / segs)) * r for j in range(segs)])
    o = loft(rings, "Fil", mat)
    L._shade(o, 80.0)
    return add(o)
