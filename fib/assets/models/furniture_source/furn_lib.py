"""Eines per modelar mobles: cada funció afegeix la peça a la llista en curs.

Davant de cada moble cap a -Y (Godot +Z), base a z = 0.
"""
import random
from math import cos, pi, sin, tau

import bmesh
import bpy
from mathutils import Euler, Matrix, Vector, noise

import mansion_builder_lib as L
from pilot_car import catmull, loft, new_object

P = []


def start():
    P.clear()
    L.AO_MIN_VALUE = 0.55


def finish(name):
    return L.finish_asset(list(P), name)


def add(obj):
    P.append(obj)
    return obj


def box(size, loc, mat, r=0.006, rot=(0, 0, 0), segs=2):
    r = min(r, min(size) * 0.45)
    return add(L.box(size, loc, rot, mat_name=mat, bevel=r, segs=segs))


def cyl(r, h, loc, mat, rot=(0, 0, 0), segs=20, bevel=0.0):
    return add(L.cylinder(r, h, loc, rot, mat_name=mat, segments=segs, bevel=bevel))


def _hoop(profile, mat, loc, rot, segs, angle):
    """Anell de secció tancada: `L.lathe` n'hauria tapat el forat amb un disc (pneumàtics massissos)."""
    bm = bmesh.new()
    cols = [[bm.verts.new((r * cos(tau * i / segs), r * sin(tau * i / segs), z)) for r, z in profile] for i in range(segs)]
    for a, b in zip(cols, cols[1:] + cols[:1]):
        for j in range(len(profile)):
            k = (j + 1) % len(profile)
            bm.faces.new((a[j], b[j], b[k], a[k]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    obj = new_object(bm, "Anell", mat)
    L._shade(obj, angle)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def turn(profile, mat, loc=(0, 0, 0), rot=(0, 0, 0), segs=24, angle=40.0, smooth=0):
    """Peça tornejada; amb `smooth` el perfil es corba entre punts. Un perfil que acaba on comença és un anell foradat."""
    if smooth:
        profile = [(max(0.0, q.x), q.y) for q in catmull([Vector((a, b, 0)) for a, b in profile], smooth)]
    (r0, z0), (r1, z1) = profile[0], profile[-1]
    if len(profile) > 3 and r0 > 1e-6 and abs(r0 - r1) < 1e-4 and abs(z0 - z1) < 1e-4:
        return _hoop(profile[:-1], mat, loc, rot, segs, angle)
    return add(L.lathe(profile, mat_name=mat, segments=segs, loc=loc, rot=rot, angle=angle))


def ring(major, minor, loc, mat, rot=(0, 0, 0), a=28, b=8):
    return add(L.torus(major, minor, loc, rot, mat_name=mat, major_seg=a, minor_seg=b))


def ball(r, loc, mat, scale=(1, 1, 1), segs=16):
    return add(L.sphere(r, loc, mat_name=mat, scale=scale, segments=segs, rings=max(6, segs // 2)))


def _fillet(points, bend, steps):
    pts = [Vector(q) for q in points]
    out = [pts[0]]
    for a, b, c in zip(pts, pts[1:], pts[2:]):
        d0, d1 = a - b, c - b
        r = min(bend, d0.length * 0.49, d1.length * 0.49)
        p0, p1 = b + d0.normalized() * r, b + d1.normalized() * r
        for i in range(steps + 1):
            t = i / steps
            out.append(p0 * (1 - t) ** 2 + b * 2 * t * (1 - t) + p1 * t * t)
    out.append(pts[-1])
    return out


def pipe(points, r, mat, bend=0.05, segs=10, steps=4, taper=None):
    """Tub que uneix els punts amb els colzes arrodonits."""
    path = _fillet(points, bend, steps)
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
    L._shade(obj, 50.0)
    return add(obj)


def bar(a, b, w, d, mat, r=0.003):
    return add(L.bar3(a, b, w, d, mat, r))


def cushion(size, loc, mat, puff=0.25, rot=(0, 0, 0), r=0.045, wrinkle=0.004, n=10, piping=None, seed=0, sag=0.0):
    """Coixí: caixa de cantells molt rodons, inflada pel mig i arrugada."""
    sx, sy, sz = (s / 2 for s in size)
    nx, ny, nz = max(4, int(n)), max(4, int(n * min(1.6, sy / sx) + 0.5)), 4
    bm, seen = bmesh.new(), {}

    def vert(i, j, k):
        key = (i, j, k)
        if key in seen:
            return seen[key]
        a = Vector((2 * i / nx - 1, 2 * j / ny - 1, 2 * k / nz - 1))
        q = Vector((a.x * sx, a.y * sy, a.z * sz))
        inner = Vector([max(-(s - rr), min(s - rr, c)) for s, c, rr in
                        ((sx, q.x, min(r, sx)), (sy, q.y, min(r, sy)), (sz, q.z, min(r, sz) * 0.98))])
        off = q - inner
        if off.length > 1e-6:
            q = inner + Vector((off.x / max(r, 1e-6), off.y / max(r, 1e-6), off.z / max(min(r, sz), 1e-6))).normalized() * min(r, sz)
        dome = (1 - a.x ** 2) * (1 - a.y ** 2)
        q.z += a.z * sz * puff * dome
        if a.z > 0:
            q.z -= sag * dome
        q += noise.noise_vector(q * 11 + Vector((seed * 3.1, 7, loc[0] + loc[1]))) * wrinkle
        seen[key] = bm.verts.new(q)
        return seen[key]

    def quad(*ks):
        bm.faces.new([vert(*k) for k in ks])
    for i in range(nx):
        for j in range(ny):
            for k in (0, nz):
                quad((i, j, k), (i + 1, j, k), (i + 1, j + 1, k), (i, j + 1, k))
    for i in range(nx):
        for k in range(nz):
            for j in (0, ny):
                quad((i, j, k), (i + 1, j, k), (i + 1, j, k + 1), (i, j, k + 1))
    for j in range(ny):
        for k in range(nz):
            for i in (0, nx):
                quad((i, j, k), (i, j + 1, k), (i, j + 1, k + 1), (i, j, k + 1))
    obj = new_object(bm, "Coixi", mat)
    L._shade(obj, 80.0)
    m = Matrix.Translation(loc) @ Euler(rot).to_matrix().to_4x4()
    obj.matrix_world = m
    add(obj)
    if piping:
        c = min(r, sx, sy) * 0.9
        rz = min(r, sz)
        lift = max(0.0, sz * 0.72 - (sz - rz)) / rz
        dip = min(r, sx, sy) * (1 - (1 - lift * lift) ** 0.5) - 0.001
        sx, sy = sx - dip, sy - dip
        for z in (sz * 0.72, -sz * 0.72):
            pts = [(-sx + c, -sy, z), (sx - c, -sy, z), (sx, -sy + c, z), (sx, sy - c, z), (sx - c, sy, z), (-sx + c, sy, z), (-sx, sy - c, z), (-sx, -sy + c, z), (-sx + c, -sy, z)]
            pipe([m @ Vector(q) for q in pts], 0.0045, piping, bend=c, segs=5, steps=2)
    return obj


def sheet(fn, nu, nv, thick, mat, angle=70.0):
    """Tela: `fn(u, v)` dona el punt (0..1); se li dona gruix."""
    bm = bmesh.new()
    rows = [[bm.verts.new(fn(u / nu, v / nv)) for u in range(nu + 1)] for v in range(nv + 1)]
    for v in range(nv):
        for u in range(nu):
            bm.faces.new((rows[v][u], rows[v][u + 1], rows[v + 1][u + 1], rows[v + 1][u]))
    obj = new_object(bm, "Tela", mat)
    mod = obj.modifiers.new("Gruix", "SOLIDIFY")
    mod.thickness = thick
    mod.offset = 0.0
    L._apply_mods(obj)
    L._shade(obj, angle)
    return add(obj)


class group:
    """Tot el que es modela dins del bloc es mou i gira junt."""

    def __init__(self, loc=(0, 0, 0), rot=(0, 0, 0), scale=1.0):
        self.m = Matrix.Translation(loc) @ Euler(rot).to_matrix().to_4x4() @ Matrix.Scale(scale, 4)

    def __enter__(self):
        self.i = len(P)

    def __exit__(self, *a):
        bpy.context.view_layer.update()
        for obj in P[self.i:]:
            obj.matrix_world = self.m @ obj.matrix_world
        bpy.context.view_layer.update()


# --- Peces que es repeteixen --------------------------------------------------

def pull(x, y, z, w, mat="MAT_FnChrome", vertical=False, out=0.028):
    """Tirador de tub, muntat al pla y (surt cap a -Y)."""
    h = w / 2
    ends = ((x, y + 0.004, z - h), (x, y - out, z - h), (x, y - out, z + h), (x, y + 0.004, z + h)) if vertical else \
        ((x - h, y + 0.004, z), (x - h, y - out, z), (x + h, y - out, z), (x + h, y + 0.004, z))
    pipe(ends, 0.0055, mat, bend=0.014, segs=8, steps=3)


def knob(x, y, z, r=0.014, mat="MAT_FnBakelite"):
    turn([(0, -0.004), (r * 0.55, -0.004), (r * 0.5, 0.010), (r, 0.016), (r * 0.94, 0.027), (r * 0.5, 0.031), (0, 0.031)],
         mat, (x, y, z), (pi / 2, 0, 0), segs=14)


def cup(x, y, z, w=0.09, mat="MAT_FnSteel"):
    """Tirador de cassoleta amb portaetiquetes a sobre."""
    n = 8
    rings = []
    for i in range(n + 1):
        a = pi * i / n
        rings.append([(x - w / 2 * cos(a), y - 0.022 * sin(a) * s, z + dz) for s, dz in ((1.0, -0.010), (1.0, 0.004), (0.55, 0.014), (0.0, 0.016), (0.0, -0.010))])
    obj = loft(rings, "Cassoleta", mat)
    L._shade(obj, 45.0)
    add(obj)


def label(x, y, z, w=0.06, h=0.028):
    box((w + 0.012, 0.004, h + 0.012), (x, y - 0.001, z), "MAT_FnSteel", 0.0015)
    box((w, 0.004, h), (x, y - 0.0035, z), "MAT_FnPaper", 0.0)


def caster(x, y, r=0.04, z_top=None, turn_=0.0, mat="MAT_FnSteel"):
    """Roda giratòria amb forquilla; `z_top` és on es clava l'espiga."""
    z_top = z_top if z_top is not None else r * 2.6
    with group((x, y, 0), (0, 0, turn_)):
        turn([(0, -0.012), (r * 0.8, -0.012), (r * 0.97, -0.009), (r, 0), (r * 0.97, 0.009), (r * 0.8, 0.012), (0, 0.012)],
             "MAT_FnRubber", (0, r * 0.45, r), (0, pi / 2, 0), segs=20)
        cyl(r * 0.42, 0.030, (0, r * 0.45, r), mat, (0, pi / 2, 0), 12)
        for s in (-1, 1):
            bar((s * 0.019, r * 0.45, r * 0.85), (s * 0.017, 0.0, r * 2.15), r * 0.55, 0.004, mat)
        box((0.044, r * 1.0, 0.006), (0, 0.0, r * 2.17), mat, 0.002)
        cyl(0.010, max(0.01, z_top - r * 2.1), (0, 0, (z_top + r * 2.1) / 2), mat, segs=10)


def books(x0, x1, y, z, depth=0.17, seed=0, lean=True):
    """Llibres drets entre x0 i x1, amb llom rodó, pàgines i algun d'inclinat."""
    rng = random.Random(seed)
    x = x0
    mats = ("MAT_FnBookRed", "MAT_FnBookGreen", "MAT_FnBookTan", "MAT_FnBookBlue", "MAT_FnBookTan", "MAT_FnBookCream")
    while True:
        t, h, d = rng.uniform(0.018, 0.045), rng.uniform(0.17, 0.25), depth * rng.uniform(0.8, 1.0)
        if x + t > x1:
            break
        tilt = rng.uniform(0.10, 0.22) if lean and rng.random() < 0.12 and x + t + 0.05 < x1 else 0.0
        with group((x + t / 2, y, z + 0.001), (0, tilt, 0)):
            book(t, d, h, rng.choice(mats), rng.random() < 0.6)
        x += t + 0.0015 + tilt * h


def book(t, d, h, mat, bands=True):
    """Llibre dret amb el llom cap a -Y."""
    for s in (-1, 1):
        box((0.003, d, h), (s * (t / 2 - 0.0015), 0, h / 2), mat, 0.0)
    box((t - 0.004, d - 0.014, h - 0.010), (0, 0.004, h / 2), "MAT_FnPaper", 0.0)
    pts = [(-t / 2 + t * i / 6, -d / 2 - 0.006 * sin(pi * i / 6)) for i in range(7)]
    pts += [(t / 2, -d / 2 + 0.004), (-t / 2, -d / 2 + 0.004)]
    add(loft([[(a, b, zz) for a, b in pts] for zz in (0.0, h)], "Llom", mat))
    if bands and t > 0.022:
        for zz in (0.16, 0.80):
            box((t * 0.9, 0.002, h * 0.035), (0, -d / 2 - 0.0062, h * zz), "MAT_FnBrass", 0.0)


def bottle(x, y, z, r, h, mat="MAT_FnGlassGreen", cap="MAT_FnBakelite", tag=True):
    turn([(0, 0), (r * 0.92, 0), (r, r * 0.15), (r, h * 0.55), (r * 0.8, h * 0.66), (r * 0.32, h * 0.78), (r * 0.30, h * 0.95), (0, h * 0.95)],
         mat, (x, y, z), segs=16)
    cyl(r * 0.36, h * 0.07, (x, y, z + h * 0.965), cap, segs=12)
    if tag:
        cyl(r * 1.012, h * 0.24, (x, y, z + h * 0.32), "MAT_FnPaper", segs=16)


def carton(size, loc, rot=0.0, tape="MAT_FnTape", open_=False, seed=0):
    """Capsa de cartró amb solapes, cinta i etiqueta; vora trencada si és oberta."""
    sx, sy, sz = size
    rng = random.Random(seed)
    with group(loc, (0, 0, rot)):
        if not open_:
            cushion((sx, sy, sz), (0, 0, sz / 2), "MAT_FnCard", puff=0.0, r=0.006, wrinkle=0.0012, n=6, seed=seed)
            box((sx * 1.004, 0.05, 0.004), (0, 0, sz + 0.0005), tape, 0.0)
            for s in (-1, 1):
                box((0.0014, 0.05, sz * 0.25), (s * sx * 0.502, 0, sz * 0.875), tape, 0.0)
        else:
            t = 0.006
            for s in (-1, 1):
                box((t, sy, sz), (s * (sx - t) / 2, 0, sz / 2), "MAT_FnCard", 0.001)
                box((sx - 2 * t, t, sz), (0, s * (sy - t) / 2, sz / 2), "MAT_FnCard", 0.001)
                a = rng.uniform(0.25, 0.7)
                with group((s * (sx / 2 - t / 2), 0, sz), (0, s * a, 0)):
                    box((t * 0.8, sy * 0.97, sy * 0.36), (0, 0, sy * 0.18), "MAT_FnCard", 0.001)
            box((sx - 2 * t, sy - 2 * t, t), (0, 0, t), "MAT_FnCard", 0.0)
        box((sx * 0.34, 0.0016, sz * 0.24), (sx * 0.22, -sy * 0.503 - 0.001, sz * 0.62), "MAT_FnPaper", 0.0)
        for i in range(3):
            box((sx * (0.26 - 0.05 * i), 0.001, 0.005), (sx * 0.20, -sy * 0.503 - 0.0022, sz * (0.68 - 0.05 * i)), "MAT_FnInk", 0.0)


def ecg(x, y, z, w, h, mat="MAT_FnTrace"):
    """Traç de constants sobre una pantalla apagada (una sola cinta)."""
    prof = [0, 0, 0.05, 0, -0.1, 0.9, -0.35, 0, 0.12, 0.18, 0, 0]
    pts = [(x - w / 2 + w * i / 23, z + h * 0.5 * prof[i % 12]) for i in range(24)]
    pipe([(a, y, b) for a, b in pts], 0.0014, mat, 0, 4, 1)

def picture(w, h, loc, mat, rot=(0, 0, 0)):
    """Làmina dreta cap a -Y amb UV pròpies, per a les teles i catifes pintades."""
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    vs = [bm.verts.new((sx * w / 2, 0, sz * h / 2)) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    face = bm.faces.new(vs)
    for loop, c in zip(face.loops, ((0, 0), (1, 0), (1, 1), (0, 1))):
        loop[uv].uv = c
    mesh = bpy.data.meshes.new("Lamina")
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("Lamina", mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def merge(pairs):
    """Unifica materials gairebé iguals: cada un és una crida de dibuix més."""
    for obj in P:
        name = obj.data.materials[0].name if obj.data.materials else ""
        if name in pairs:
            L._assign(obj, pairs[name])


def settle(floor=0.0):
    """Aixeca les peces soltes que queden enfonsades sota terra."""
    bpy.context.view_layer.update()
    for obj in P:
        low = min((obj.matrix_world @ v.co).z for v in obj.data.vertices)
        if low < floor:
            obj.matrix_world = Matrix.Translation((0, 0, floor - low)) @ obj.matrix_world
