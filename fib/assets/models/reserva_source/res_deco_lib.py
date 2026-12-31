"""Ajudants comuns dels mòduls art déco i de casino (`res_deco*.py`, `res_casino*.py`)."""
from math import atan2, cos, pi, sin, tau

import bmesh
import bpy
import furn_lib as F
import mansion_builder_lib as L
from furn_deco import fan, reeded, slab  # noqa: F401
from furn_lib import P, add, ball, box, cyl, group, pipe, ring, sheet  # noqa: F401
from mathutils import Vector
from pilot_car import catmull, loft, new_object

LAC, G, GG, M = "MAT_FnLacquer", "MAT_FnBrass", "MAT_RvGold", "MAT_FnMarbleBlack"
BURL, W, EB, MAH = "MAT_FnBurl", "MAT_FnWalnut", "MAT_RvEbony", "MAT_RvMahogany"
ALA, BRZ, CHR, MIR = "MAT_FnAlabaster", "MAT_FnBronzeDark", "MAT_FnChrome", "MAT_FnMirror"
VG, VR, VY, VK, VB = "MAT_FnVelvetGreen", "MAT_FnVelvetRed", "MAT_FnVelvetGold", "MAT_RvVelvetBlack", "MAT_RvVelvetBlue"
MG, MW, JADE, IVORY = "MAT_RvMarbleGreen", "MAT_RvMarbleWhite", "MAT_RvJade", "MAT_RvIvory"
GC, GA, GN, GS = "MAT_FnGlassClear", "MAT_FnGlassAmber", "MAT_FnGlassGreen", "MAT_RvGlassSmoke"
BAKE, PAPER, INK, FELT = "MAT_FnBakelite", "MAT_FnPaper", "MAT_FnInk", "MAT_FnFeltGreen"


def turn(profile, mat, loc=(0, 0, 0), rot=(0, 0, 0), segs=24, angle=40.0, smooth=0):
    """Com `furn_lib.turn`, però un perfil tancat (cèrcol) queda buit: allà s'hi posa un disc de tapa."""
    a, b = profile[0], profile[-1]
    if a[0] < 1e-6 or abs(a[0] - b[0]) + abs(a[1] - b[1]) > 1e-6:
        return F.turn(profile, mat, loc, rot, segs, angle, smooth)
    bm = bmesh.new()
    rows = [[bm.verts.new((r * cos(tau * j / segs), r * sin(tau * j / segs), z)) for j in range(segs)] for r, z in profile[:-1]]
    for i, p in enumerate(rows):
        q = rows[(i + 1) % len(rows)]
        for j in range(segs):
            k = (j + 1) % segs
            bm.faces.new((p[j], p[k], q[k], q[j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    obj = new_object(bm, "Cercol", mat)
    L._shade(obj, angle)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def closed(rings, mat, angle=40.0):
    """Secció que dona tota la volta i es tanca sobre ella mateixa, sense tapes."""
    bm = bmesh.new()
    rows = [[bm.verts.new(p) for p in q] for q in rings]
    for i, a in enumerate(rows):
        b = rows[(i + 1) % len(rows)]
        for j in range(len(a)):
            k = (j + 1) % len(a)
            bm.faces.new((a[j], a[k], b[k], b[j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    obj = new_object(bm, "Volta", mat)
    L._shade(obj, angle)
    return add(obj)


def boa(path, r, mat, rng, step=7, tufts=9):
    """Estola de plomes: ànima fina i flocs de pues que en surten a tot el volt."""
    q = catmull([Vector(p) for p in path], step)
    pipe(q, r * 0.40, mat, 0.0, 8, 1)
    bm = bmesh.new()
    for i, c in enumerate(q):
        d = (q[min(i + 1, len(q) - 1)] - q[max(i - 1, 0)]).normalized()
        s = d.cross(Vector((0.31, 0.95, 0.1))).normalized()
        u = d.cross(s)
        for k in range(tufts):
            a = tau * (k + 0.5 * (i % 2)) / tufts + rng.uniform(-0.2, 0.2)
            out = s * cos(a) + u * sin(a)
            tan = (d * cos(a * 3 + i) + out.cross(d) * sin(a * 3 + i)).normalized()
            ln = r * rng.uniform(0.95, 1.35)
            tip = c + out * ln + d * r * rng.uniform(-0.5, 0.5) - Vector((0, 0, r * 0.25))
            mid = c + out * ln * 0.55
            f = [c, mid + tan * r * 0.34, tip, mid - tan * r * 0.34]
            bm.faces.new([bm.verts.new(p) for p in f])
            bm.faces.new([bm.verts.new(p) for p in reversed(f)])
    add(new_object(bm, "Plomes", mat))


def xz(pts, y0, y1, mat, bevel=0.0, angle=35.0):
    """Prisma d'un contorn (x, z) entre dos plans y; admet contorns còncaus."""
    obj = loft([[(x, y0, z) for x, z in pts], [(x, y1, z) for x, z in pts]], "Prisma", mat)
    return add(L._finish_part(obj, mat, bevel, 2, angle, "Prisma"))


def yz(pts, x0, x1, mat, bevel=0.0, angle=35.0):
    """Prisma d'un perfil (y, z) estirat al llarg de x."""
    obj = loft([[(x0, y, z) for y, z in pts], [(x1, y, z) for y, z in pts]], "Perfil", mat)
    return add(L._finish_part(obj, mat, bevel, 2, angle, "Perfil"))


def xy(pts, z0, z1, mat, bevel=0.0, angle=35.0):
    """Placa d'un contorn en planta (x, y)."""
    obj = loft([[(x, y, z0) for x, y in pts], [(x, y, z1) for x, y in pts]], "Placa", mat)
    return add(L._finish_part(obj, mat, bevel, 2, angle, "Placa"))


def arc(cx, cz, r, a0, a1, n):
    return [(cx + r * cos(a0 + (a1 - a0) * i / n), cz + r * sin(a0 + (a1 - a0) * i / n)) for i in range(n + 1)]


def arc_band(x, z, r0, r1, a0, a1, y0, y1, mat, n=16):
    """Sector de corona circular al pla xz."""
    if a1 - a0 > tau - 0.01:
        turn([(r0, -y1), (r1, -y1), (r1, -y0), (r0, -y0), (r0, -y1)], mat, (x, 0, z), (pi / 2, 0, 0), segs=n)
        return
    pts = arc(x, z, r1, a0, a1, n) + (arc(x, z, r0, a1, a0, n) if r0 > 1e-4 else [(x, z)])
    xz(pts, y0, y1, mat)


def rays(x, z, y, r0, lengths, n, w, depth, mat, a0=0.0, a1=tau):
    """Raigs en aresta (dues aigües); `lengths` es va repetint."""
    bm = bmesh.new()
    full = a1 - a0 > tau - 0.01
    for i in range(n):
        a = a0 + (a1 - a0) * (i / n if full else i / (n - 1))
        r1 = lengths[i % len(lengths)]
        u, v = Vector((cos(a), 0, sin(a))), Vector((-sin(a), 0, cos(a)))
        c = Vector((x, y, z))
        q = [bm.verts.new(p) for p in (c + u * r0 - v * w / 2, c + u * r0 + v * w / 2, c + u * r1, c + u * r0 + Vector((0, -depth, 0)))]
        for f in ((0, 2, 3), (2, 1, 3), (0, 3, 1), (0, 1, 2)):
            bm.faces.new([q[k] for k in f])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    obj = new_object(bm, "Raigs", mat)
    L._shade(obj, 20.0)
    return add(obj)


def limb(pts, mat, segs=12, steps=5, ref=(1, 0, 0), angle=80.0):
    """Volum orgànic de secció el·líptica: punts (x, y, z, rx[, ry]) corbats."""
    path = catmull([Vector(q[:3]) for q in pts], steps)
    radii = catmull([Vector((q[3], q[4] if len(q) > 4 else q[3], 0)) for q in pts], steps)
    side = Vector(ref)
    rings = []
    for i, q in enumerate(path):
        d = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
        s = side - d * side.dot(d)
        if s.length < 0.15:
            s = Vector((0, 1, 0)) - d * d.y
        side = s.normalized()
        up = d.cross(side)
        a, b = max(0.0006, radii[i].x), max(0.0006, radii[i].y)
        rings.append([q + side * a * cos(tau * j / segs) + up * b * sin(tau * j / segs) for j in range(segs)])
    obj = loft(rings, "Volum", mat)
    L._shade(obj, angle)
    return add(obj)


class fused:
    """Fon en una sola superfície contínua tot el que es modela dins del bloc."""

    def __init__(self, mat, voxel, tris, smooth=4, angle=70.0):
        self.a = (mat, voxel, tris, smooth, angle)

    def __enter__(self):
        self.i = len(P)

    def __exit__(self, *exc):
        mat, voxel, tris, smooth, angle = self.a
        bpy.context.view_layer.update()
        bm = bmesh.new()
        for obj in P[self.i:]:
            me = obj.data.copy()
            me.transform(obj.matrix_world)
            bm.from_mesh(me)
            bpy.data.objects.remove(obj, do_unlink=True)
        del P[self.i:]
        obj = new_object(bm, "Fusio", mat)
        mod = obj.modifiers.new("Remesh", "REMESH")
        mod.mode, mod.voxel_size = "VOXEL", voxel
        mod = obj.modifiers.new("Suau", "SMOOTH")
        mod.factor, mod.iterations = 0.5, smooth
        L._apply_mods(obj)
        n = sum(len(q.vertices) - 2 for q in obj.data.polygons)
        if n > tris:
            mod = obj.modifiers.new("Reduccio", "DECIMATE")
            mod.ratio = tris / n
            L._apply_mods(obj)
        L._assign(obj, mat)
        L._shade(obj, angle)
        add(obj)


def rr(w, d, r, z, cy=0.0, cx=0.0, n=5):
    """Anell rectangular de cantons rodons."""
    out = []
    r = min(r, w / 2 - 1e-4, d / 2 - 1e-4)
    for sx, sy, a0 in ((1, -1, -pi / 2), (1, 1, 0), (-1, 1, pi / 2), (-1, -1, pi)):
        for i in range(n + 1):
            a = a0 + pi / 2 * i / n
            out.append((cx + sx * (w / 2 - r) + r * cos(a), cy + sy * (d / 2 - r) + r * sin(a), z))
    return out


def stack(rows, mat, n=5, angle=40.0, smooth=0):
    """Cos per seccions: files (amplada, fons, radi, z[, cy])."""
    if smooth:
        a = catmull([Vector(q[:3]) for q in rows], smooth)
        b = catmull([Vector((q[3], q[4] if len(q) > 4 else 0, 0)) for q in rows], smooth)
        rows = [(p.x, p.y, p.z, q.x, q.y) for p, q in zip(a, b)]
    obj = loft([rr(q[0], q[1], q[2], q[3], q[4] if len(q) > 4 else 0.0, 0.0, n) for q in rows], "Cos", mat)
    L._shade(obj, angle)
    return add(obj)


def textured(pts, uvs, mat, faces=None):
    """Malla plana o corba amb UV pròpies."""
    bm = bmesh.new()
    layer = bm.loops.layers.uv.new("UVMap")
    vs = [bm.verts.new(q) for q in pts]
    for f in faces or [range(len(pts))]:
        face = bm.faces.new([vs[i] for i in f])
        for loop, i in zip(face.loops, f):
            loop[layer].uv = uvs[i]
        face.smooth = True
    mesh = bpy.data.meshes.new("Impres")
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("Impres", mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    return add(obj)


def printed_xy(pts, z, mat, lo, hi):
    """Polígon horitzontal amb la imatge estesa entre els cantons `lo` i `hi`."""
    return textured([(x, y, z) for x, y in pts], [((x - lo[0]) / (hi[0] - lo[0]), (y - lo[1]) / (hi[1] - lo[1])) for x, y in pts], mat)


def printed_grid(fn, uv, nu, nv, mat):
    """Superfície paramètrica impresa: `fn(u, v)` punt, `uv(u, v)` coordenada."""
    pts, uvs, faces = [], [], []
    for j in range(nv + 1):
        for i in range(nu + 1):
            pts.append(fn(i / nu, j / nv))
            uvs.append(uv(i / nu, j / nv))
    for j in range(nv):
        for i in range(nu):
            a = j * (nu + 1) + i
            faces.append((a, a + 1, a + nu + 2, a + nu + 1))
    return textured(pts, uvs, mat, faces)


def horn(path, radii, petals, mat, thick=0.0022, segs=48, steps=5, rim=None):
    """Trompa de gramòfon: pètals que es marquen cap a la boca."""
    q = catmull([Vector(p) for p in path], steps)
    r = [v.x for v in catmull([Vector((k, 0, 0)) for k in radii], steps)]
    n = len(q) - 1
    frames, side = [], Vector((1, 0, 0))
    for i in range(n + 1):
        d = (q[min(i + 1, n)] - q[max(i - 1, 0)]).normalized()
        side = (side - d * side.dot(d)).normalized()
        frames.append((side, d.cross(side), d))

    def at(u, v):
        i = min(n, int(round(v * n)))
        t = i / n
        a = tau * u - pi / 2
        lobe = abs(sin(a * petals / 2))
        k = max(0.0, (t - 0.35) / 0.65) ** 1.6
        s, up, d = frames[i]
        rad = r[i] * (1 + k * (0.13 * lobe ** 0.7 - 0.05))
        return q[i] + (s * cos(a) + up * sin(a)) * rad + d * (k * k * 0.10 * r[i] * lobe)
    sheet(at, segs, n, thick, mat, 60)
    if rim:
        pipe([at(j / segs, 1.0) for j in range(segs + 1)], 0.0028, rim, 0, 5, 1)


def frond(base, a, reach, rise, droop, leaflets, length, mat, width=0.018, lift=0.25, start=0.12, stem=0.003):
    """Fronda (falguera o ploma): tija arquejada amb fulles fines a banda i banda."""
    d, side = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
    base = Vector(base)

    def at(t):
        return base + d * reach * (t * 0.55 + 0.45 * t * t) + Vector((0, 0, rise * (2 * t - t * t) - droop * t ** 3))
    pipe([at(k / 7) for k in range(8)], stem, mat, 0, 5, 1, stem * 0.35)
    bm = bmesh.new()
    for i in range(leaflets):
        t = start + (1 - start) * (i + 0.5) / leaflets
        c, tan = at(t), (at(min(1, t + 0.02)) - at(t - 0.02)).normalized()
        nrm = side.cross(tan).normalized()
        ln = length * (sin(pi * min(1.0, (t - start) / (1 - start) * 0.86 + 0.14)) ** 0.6) + 0.004
        for s in (-1, 1):
            out = (side * s + tan * 0.45 + nrm * lift).normalized()
            tip = c + out * ln - Vector((0, 0, ln * ln * 1.4))
            mid = c + out * ln * 0.5
            q = [bm.verts.new(p) for p in (c, mid + tan * width / 2, tip, mid - tan * width / 2)]
            bm.faces.new(q)
            bm.faces.new([bm.verts.new(v.co) for v in reversed(q)])
    obj = new_object(bm, "Fulles", mat)
    add(obj)


def letters(text, x, y, z, h, mat, depth=0.008, spread=1.12, width=1.0):
    """Rètol de lletres en relleu, de cara a -Y i centrat a (x, z)."""
    cu = bpy.data.curves.new("Rotul", "FONT")
    cu.body, cu.size, cu.extrude, cu.resolution_u = text, h * 1.42, depth / 2, 2
    cu.align_x, cu.align_y, cu.space_character = "CENTER", "CENTER", spread
    obj = bpy.data.objects.new("Rotul", cu)
    bpy.context.scene.collection.objects.link(obj)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(obj)
    bpy.data.objects.remove(obj, do_unlink=True)
    out = bpy.data.objects.new("Rotul", me)
    bpy.context.scene.collection.objects.link(out)
    me.materials.clear()
    L._assign(out, mat)
    out.scale, out.rotation_euler, out.location = (width, 1, 1), (pi / 2, 0, 0), (x, y - depth / 2, z)
    bpy.context.view_layer.update()
    me.transform(out.matrix_world)
    out.matrix_world.identity()
    return add(out)


def spirits(x, y, z, kind=0, k=1.0):
    """Ampolles de licor de siluetes diferents."""
    kind %= 6
    if kind == 0:
        F.bottle(x, y, z, 0.038 * k, 0.30 * k, GN, BAKE)
    elif kind == 1:      # quadrada de whisky
        with group((x, y, z), (0, 0, 0.12), k):
            stack([(0.072, 0.072, 0.012, 0), (0.078, 0.078, 0.014, 0.008), (0.078, 0.078, 0.014, 0.14), (0.05, 0.05, 0.02, 0.165), (0.028, 0.028, 0.013, 0.18), (0.026, 0.026, 0.0125, 0.225)], GA, 3)
            box((0.058, 0.0035, 0.062), (0, -0.0395, 0.075), PAPER, 0.0)
            turn([(0, 0), (0.017, 0), (0.019, 0.01), (0.017, 0.035), (0, 0.037)], G, (0, 0, 0.222), segs=12)
    elif kind == 2:      # conyac panxuda
        turn([(0, 0), (0.050 * k, 0), (0.060 * k, 0.02 * k), (0.058 * k, 0.09 * k), (0.030 * k, 0.135 * k), (0.015 * k, 0.16 * k), (0.015 * k, 0.225 * k), (0, 0.225 * k)], GA, (x, y, z), segs=16)
        turn([(0, 0), (0.017 * k, 0), (0.017 * k, 0.03 * k), (0, 0.032 * k)], BAKE, (x, y, z + 0.215 * k), segs=12)
        cyl(0.0607 * k, 0.045 * k, (x, y, z + 0.052 * k), PAPER, segs=16)
    elif kind == 3:      # ginebra clara
        turn([(0, 0), (0.036 * k, 0), (0.038 * k, 0.01 * k), (0.038 * k, 0.17 * k), (0.030 * k, 0.20 * k), (0.014 * k, 0.215 * k), (0.014 * k, 0.27 * k), (0, 0.27 * k)], GC, (x, y, z), segs=14)
        turn([(0, 0), (0.0165 * k, 0), (0.0165 * k, 0.035 * k), (0, 0.036 * k)], CHR, (x, y, z + 0.258 * k), segs=12)
        cyl(0.0387 * k, 0.075 * k, (x, y, z + 0.085 * k), PAPER, segs=14)
    elif kind == 4:      # xampany
        turn([(0, 0), (0.042 * k, 0), (0.044 * k, 0.015 * k), (0.043 * k, 0.14 * k), (0.020 * k, 0.23 * k), (0.016 * k, 0.30 * k), (0, 0.30 * k)], GN, (x, y, z), segs=16)
        turn([(0.0205 * k, 0), (0.0245 * k, 0), (0.0195 * k, 0.075 * k), (0.021 * k, 0.085 * k), (0.015 * k, 0.10 * k), (0, 0.105 * k)], GG, (x, y, z + 0.215 * k), segs=14)
        cyl(0.0447 * k, 0.055 * k, (x, y, z + 0.075 * k), PAPER, segs=16)
    else:                # licorera tallada amb tap de vidre
        turn([(0, 0), (0.045 * k, 0), (0.050 * k, 0.012 * k), (0.050 * k, 0.085 * k), (0.036 * k, 0.12 * k), (0.014 * k, 0.135 * k), (0.014 * k, 0.17 * k), (0.022 * k, 0.178 * k), (0, 0.18 * k)], GC, (x, y, z), segs=8, angle=20)
        turn([(0, 0.004 * k), (0.043 * k, 0.004 * k), (0.043 * k, 0.07 * k), (0, 0.07 * k)], GA, (x, y, z), segs=8, angle=20)
        turn([(0, 0), (0.012 * k, 0), (0.024 * k, 0.022 * k), (0.012 * k, 0.045 * k), (0, 0.046 * k)], GC, (x, y, z + 0.172 * k), segs=8, angle=20)


def coupe(x, y, z, k=1.0, drink=None):
    """Copa ampla de xampany."""
    turn([(0, 0), (0.030 * k, 0), (0.028 * k, 0.003 * k), (0.004 * k, 0.010 * k), (0.0035 * k, 0.085 * k), (0.012 * k, 0.092 * k), (0.040 * k, 0.108 * k), (0.047 * k, 0.130 * k),
          (0.045 * k, 0.130 * k), (0.038 * k, 0.110 * k), (0, 0.096 * k)], GC, (x, y, z), segs=16)
    if drink:
        turn([(0, 0.098 * k), (0.036 * k, 0.1115 * k), (0.041 * k, 0.119 * k), (0, 0.119 * k)], drink, (x, y, z), segs=14)


def tumbler(x, y, z, k=1.0, drink=GA):
    turn([(0, 0), (0.033 * k, 0), (0.038 * k, 0.085 * k), (0.0355 * k, 0.085 * k), (0.031 * k, 0.012 * k), (0, 0.012 * k)], GC, (x, y, z), segs=12, angle=25)
    if drink:
        turn([(0, 0.0135 * k), (0.0300 * k, 0.0135 * k), (0.0325 * k, 0.040 * k), (0, 0.040 * k)], drink, (x, y, z), segs=12)


def shaker(x, y, z):
    turn([(0, 0), (0.036, 0), (0.038, 0.006), (0.045, 0.13), (0.045, 0.138), (0.043, 0.14), (0.036, 0.175), (0.022, 0.19), (0.022, 0.20), (0.024, 0.202), (0.022, 0.225), (0, 0.232)], CHR, (x, y, z), segs=20)
    for dz in (0.05, 0.08, 0.11):
        ring(0.0385 + dz * 0.052, 0.0018, (x, y, z + dz), G, a=20, b=5)


def chips(x, y, z, n, mat, r=0.0195, top=True):
    """Pila de fitxes amb els cantells clars; les piles altes marquen menys juntes."""
    h = 0.0034
    m = min(n, 4)
    pts = []
    for i in range(m):
        e = n * h / m
        pts += [(r * 0.955, i * e), (r, i * e + 0.0008)]
    turn([(0, 0)] + pts + [(r * 0.97, n * h), (0, n * h)], mat, (x, y, z), segs=12, angle=30)
    if top:
        cyl(0.0112, 0.0012, (x, y, z + n * h), IVORY, segs=10)
    bm = bmesh.new()
    for k in range(6):
        a = tau * k / 6 + x * 40
        for zz in ((0.0006, n * h - 0.0018),):
            u, v = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
            c = Vector((x, y, z))
            q = [c + u * rad + v * w + Vector((0, 0, hh)) for hh in zz for rad, w in ((r - 0.004, -0.003), (r + 0.0006, -0.003), (r + 0.0006, 0.003), (r - 0.004, 0.003))]
            vs = [bm.verts.new(p) for p in q]
            for f in ((4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6)):
                bm.faces.new([vs[i] for i in f])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    add(new_object(bm, "Cantells", IVORY))


def card(x, y, z, a, idx, tilt=0.0):
    """Carta de cara amunt; idx 0-6 cares, 7 dors."""
    w, h = 0.063, 0.089
    u0, v0 = (idx % 4) / 4, 1 - (idx // 4 + 1) / 2
    with group((x, y, z), (tilt, 0, a)):
        textured([(-w / 2, -h / 2, 0.0006), (w / 2, -h / 2, 0.0006), (w / 2, h / 2, 0.0006), (-w / 2, h / 2, 0.0006)],
                 [(u0, v0), (u0 + 0.25, v0), (u0 + 0.25, v0 + 0.5), (u0, v0 + 0.5)], "MAT_RvTex_cartas")


def foot(x, y, z0, z1, r0, r1, mat=LAC, tip=0.05, dx=0.0, dy=0.0, segs=12):
    """Pota cònica amb punta de llautó."""
    pipe([(x, y, z1), (x + dx, y + dy, z0 + tip * 0.6)], r1, mat, 0, segs, 1, r0)
    turn([(0, 0), (r0 * 1.0, 0), (r0 * 1.15, 0.004), (r0 * 1.12, tip), (0, tip)], G, (x + dx, y + dy, z0), segs=segs)


_ = (atan2, ball)
