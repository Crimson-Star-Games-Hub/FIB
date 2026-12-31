"""Ajudants de la família «espectacle»: membres orgànics, fusió per vòxels, planxes, teles i caps."""
import random
from math import cos, pi, sin, tau

import bmesh
import bpy
import furn_lib as F
import mansion_builder_lib as L
from furn_lib import add, ball, box, cyl, group, pipe, ring, sheet, turn
from mathutils import Matrix, Vector
from pilot_car import catmull, loft, new_object

FAMILY = "espectacle"
GOLD, BRASS, CHROME, IRON, BLACK = "MAT_FnGilt", "MAT_FnBrass", "MAT_FnChrome", "MAT_FnIron", "MAT_FnBlack"
RED, BLUE, CREAM, GREEN = "MAT_FnRobeRed", "MAT_FnRobeBlue", "MAT_RvPaintCream", "MAT_RvPaintForest"
SHADOW, BULB = "MAT_FnShadow", "MAT_RvGlassMilk"


def limb(pts, rad, mat, segs=12, steps=4, up=(0, 0, 1), cap=0.8):
    """Volum orgànic que segueix `pts`; cada radi és un número o (amplada, alçada)."""
    path = catmull([Vector(q) for q in pts], steps)
    rr = catmull([Vector((r, r, 0)) if not isinstance(r, tuple) else Vector((r[0], r[1], 0)) for r in rad], steps)
    up, rings = Vector(up), []
    n = len(path)
    if cap:
        d0, d1 = (path[1] - path[0]).normalized(), (path[-1] - path[-2]).normalized()
        a, b = rr[0], rr[-1]
        ra, rb = min(a.x, a.y) * cap, min(b.x, b.y) * cap
        path = [path[0] - d0 * ra, path[0] - d0 * ra * 0.7] + path + [path[-1] + d1 * rb * 0.7, path[-1] + d1 * rb]
        rr = [a * 0.3, a * 0.72] + rr + [b * 0.72, b * 0.3]
        n += 4
    for i, q in enumerate(path):
        d = (path[min(i + 1, n - 1)] - path[max(i - 1, 0)]).normalized()
        side = up.cross(d)
        if side.length < 0.15:
            side = Vector((0, 1, 0)).cross(d) if abs(d.y) < 0.9 else Vector((1, 0, 0)).cross(d)
        side.normalize()
        v = d.cross(side)
        w, h = max(1e-4, rr[i].x), max(1e-4, rr[i].y)
        rings.append([q + side * w * cos(tau * j / segs) + v * h * sin(tau * j / segs) for j in range(segs)])
    obj = loft(rings, "Membre", mat)
    L._shade(obj, 70.0)
    return add(obj)


def blend(fn, mat, voxel=0.012, tris=2500, smooth=5):
    """Fon en una sola pell tot el que modela `fn`."""
    i = len(F.P)
    fn()
    bpy.context.view_layer.update()
    objs = F.P[i:]
    del F.P[i:]
    bm = bmesh.new()
    for o in objs:
        me = o.data.copy()
        me.transform(o.matrix_world)
        bm.from_mesh(me)
        bpy.data.meshes.remove(me)
        bpy.data.objects.remove(o, do_unlink=True)
    obj = new_object(bm, "Fos", mat)
    m = obj.modifiers.new("Voxel", "REMESH")
    m.mode, m.voxel_size = "VOXEL", voxel
    if smooth:
        m = obj.modifiers.new("Suau", "SMOOTH")
        m.factor, m.iterations = 0.6, smooth
    L._apply_mods(obj)
    have = sum(len(p.vertices) - 2 for p in obj.data.polygons)
    if have > tris:
        m = obj.modifiers.new("Menys", "DECIMATE")
        m.ratio = tris / have
        L._apply_mods(obj)
    obj.data.materials.clear()
    L._assign(obj, mat)
    for p in obj.data.polygons:
        p.material_index = 0
    L._shade(obj, 80.0)
    return add(obj)


def clone(objs, loc, rot=(0, 0, 0), scale=1.0):
    """Còpies soltes d'un grup de peces."""
    from mathutils import Euler
    m = Matrix.Translation(loc) @ Euler(rot).to_matrix().to_4x4() @ Matrix.Scale(scale, 4)
    bpy.context.view_layer.update()
    for o in objs:
        c = o.copy()
        c.data = o.data.copy()
        bpy.context.scene.collection.objects.link(c)
        c.matrix_world = m @ o.matrix_world
        add(c)
    bpy.context.view_layer.update()


def smooth_closed(ctrl, steps=4):
    """Contorn tancat i corbat a partir d'uns quants punts (x, z)."""
    n = len(ctrl)
    ext = [Vector((*ctrl[(i - 1) % n], 0)) for i in range(n + 3)]
    pts = catmull(ext, steps)[steps:steps * (n + 1)]
    return [(q.x, q.y) for q in pts]


def mirror(half):
    """Completa un contorn simètric: `half` va de dalt a baix pel costat dret."""
    return half + [(-x, z) for x, z in reversed(half) if abs(x) > 1e-5]


def plate(pts, y0, y1, mat, r=0.0, loc=(0, 0, 0), rot=(0, 0, 0), angle=35.0):
    """Planxa retallada: contorn (x, z) amb gruix entre y0 i y1."""
    obj = loft([[(x, y0, z) for x, z in pts], [(x, y1, z) for x, z in pts]], "Planxa", mat)
    L._finish_part(obj, mat, bevel=r, segs=1, angle=angle)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def drape(x0, x1, z0, z1, y, mat, folds=8, amp=0.04, nu=None, nv=6, waist=0.0, thick=0.006, hem=0.0, seed=0):
    """Tela penjada amb plecs; `waist` l'estreny pel mig cap a x0 (cortina recollida)."""
    rng = random.Random(seed)
    ph = [rng.uniform(-0.5, 0.5) for _ in range(8)]
    nu = nu or folds * 4

    def fn(u, v):
        k = 1 - waist * sin(pi * min(1, v * 1.15)) ** 2
        uu = u + 0.05 * sin(u * 9 + ph[0] * 6) * u * (1 - u) * 4
        a = amp * (0.55 + 0.45 * v) * (0.8 + 0.3 * sin(u * 14 + ph[1] * 9))
        return (x0 + (x1 - x0) * uu * k, y + a * sin(folds * tau * u + ph[2] * v), z1 + (z0 - z1) * v + hem * sin(folds * tau * u + 1) * v)
    return sheet(fn, nu, nv, thick, mat, 75)


def twist(r, z0, z1, turns, mat, loc=(0, 0), segs=10, lobe=0.16, per=9):
    """Barra salomònica."""
    n = max(4, int(turns * per))
    rings = []
    for i in range(n + 1):
        a = tau * turns * i / n
        rings.append([(loc[0] + r * (1 + lobe * cos(2 * (b - a))) * cos(b), loc[1] + r * (1 + lobe * cos(2 * (b - a))) * sin(b), z0 + (z1 - z0) * i / n)
                      for b in (tau * j / segs for j in range(segs))])
    obj = loft(rings, "Salomonica", mat)
    L._shade(obj, 60)
    return add(obj)


def disc(r, y, z, mat, x=0.0, t=0.006, segs=20):
    """Disc prim de cara a -Y."""
    return cyl(r, t, (x, y, z), mat, (pi / 2, 0, 0), segs)


def wheel(r, w, loc, mat, hub=BRASS, spokes=10, tyre=IRON, rot=(0, 0, 0)):
    """Roda de carro amb llanda, cercle de ferro i raigs (eix X)."""
    with group(loc, rot):
        rings = []
        for i in range(28):
            a = tau * i / 28
            rings.append([(x, q * cos(a), q * sin(a)) for q, x in ((r * 0.84, -w * 0.38), (r * 0.965, -w * 0.45), (r * 0.965, w * 0.45), (r * 0.84, w * 0.38))])
        hoop(rings, mat)
        hoop([[(x, q * cos(a), q * sin(a)) for q, x in ((r * 0.955, -w * 0.5), (r, -w * 0.5), (r, w * 0.5), (r * 0.955, w * 0.5))]
              for a in (tau * i / 28 for i in range(28))], tyre)
        turn([(0, -w * 0.9), (r * 0.10, -w * 0.9), (r * 0.17, -w * 0.45), (r * 0.17, w * 0.45), (r * 0.10, w * 0.9), (0, w * 0.9)], mat, rot=(0, pi / 2, 0), segs=16)
        turn([(0, 0), (r * 0.075, 0), (r * 0.06, w * 0.25), (0, w * 0.3)], hub, (w * 0.88, 0, 0), (0, pi / 2, 0), 12)
        for i in range(spokes):
            a = tau * i / spokes
            limb([(0, r * 0.14 * cos(a), r * 0.14 * sin(a)), (0, r * 0.5 * cos(a), r * 0.5 * sin(a)), (0, r * 0.87 * cos(a), r * 0.87 * sin(a))],
                 [w * 0.24, w * 0.32, w * 0.20], mat, 6, 2, (1, 0, 0), 0)


def hoop(rings, mat, angle=40):
    """Tor de secció lliure: anells units en cercle tancat."""
    bm = bmesh.new()
    rows = [[bm.verts.new(q) for q in rr] for rr in rings]
    n, k = len(rows), len(rows[0])
    for i in range(n):
        for j in range(k):
            bm.faces.new((rows[i][j], rows[i][(j + 1) % k], rows[(i + 1) % n][(j + 1) % k], rows[(i + 1) % n][j]))
    obj = new_object(bm, "Cercle", mat)
    L._shade(obj, angle)
    return add(obj)


def head(mat, nose=1.0, cheek=1.0, chin=1.0, ears=1.0, lips="MAT_FnRobeRed", brows="MAT_FnHairCarved", iris="MAT_FnInk", smile=0.05, tris=1800, neck=True, lids=True):
    """Cap modelat d'alçada ~1 (z 0..1,05), cara a -Y; s'escala amb `group`."""
    def parts():
        ball(0.5, (0, 0, 0.55), mat, (0.78, 0.90, 1.0), 20)
        ball(0.33, (0, -0.10, 0.26), mat, (0.92, 0.92, 0.90), 16)
        limb([(0, -0.40, 0.66), (0, -0.47, 0.56), (0, -0.46 - 0.12 * nose, 0.44)], [0.045, 0.055, 0.062 + 0.02 * nose], mat, 10, 3)
        for s in (-1, 1):
            ball(0.050 + 0.012 * nose, (s * 0.058, -0.45 - 0.03 * nose, 0.425), mat, segs=10)
            ball(0.115 + 0.03 * cheek, (s * 0.20, -0.27 - 0.025 * cheek, 0.385), mat, segs=12)
            limb([(s * 0.05, -0.415, 0.675), (s * 0.17, -0.385, 0.70), (s * 0.30, -0.27, 0.655)], [0.045, 0.055, 0.035], mat, 8, 3)
            limb([(s * 0.375, 0.03, 0.45), (s * (0.40 + 0.02 * ears), 0.045, 0.53), (s * 0.40, 0.05, 0.62)], [(0.03, 0.04), (0.03, 0.06 * ears), (0.03, 0.055 * ears)], mat, 8, 3)
        ball(0.095 + 0.03 * chin, (0, -0.345 - 0.03 * chin, 0.12), mat, segs=12)
        if neck:
            limb([(0, 0.05, 0.25), (0, 0.06, 0.0), (0, 0.05, -0.18)], [0.20, 0.17, 0.19], mat, 14, 3)
    blend(parts, mat, 0.028, tris, 4)
    for s in (-1, 1):
        ball(0.078, (s * 0.155, -0.360, 0.560), "MAT_FnPorcelain", (1.15, 0.9, 0.85), 12)
        ball(0.036, (s * 0.150, -0.408, 0.558), iris, segs=10)
        if lids:
            limb([(s * 0.062, -0.425, 0.575), (s * 0.155, -0.440, 0.628), (s * 0.248, -0.375, 0.578)], [(0.008, 0.016), (0.012, 0.024), (0.008, 0.014)], mat, 8, 3)
        limb([(s * 0.05, -0.462, 0.695), (s * 0.165, -0.445, 0.758), (s * 0.30, -0.315, 0.700)], [0.014, 0.024, 0.008], brows, 7, 3)
    y = -0.425
    limb([(-0.15, y + 0.055, 0.255 + smile), (-0.06, y - 0.01, 0.268), (0, y - 0.012, 0.255), (0.06, y - 0.01, 0.268), (0.15, y + 0.055, 0.255 + smile)], [0.010, 0.026, 0.022, 0.026, 0.010], lips, 8, 3)
    limb([(-0.13, y + 0.048, 0.245 + smile), (0, y - 0.008, 0.213), (0.13, y + 0.048, 0.245 + smile)], [0.009, 0.032, 0.009], lips, 8, 4)


def bulbs(points, r=0.018, mat=BULB, base=BRASS):
    """Bombetes amb casquet que surten cap a -Y."""
    for x, y, z in points:
        turn([(0, 0), (r * 0.55, 0), (r * 0.6, r * 0.7), (r, r * 1.5), (r * 0.7, r * 2.3), (0, r * 2.6)], mat, (x, y, z), (pi / 2, 0, 0), 8)
        cyl(r * 0.75, r * 0.8, (x, y, z), base, (pi / 2, 0, 0), 8)


def lantern_flame(x, y, z, h=0.03):
    limb([(x, y, z), (x, y, z + h * 0.4), (x, y, z + h)], [h * 0.14, h * 0.24, h * 0.03], "MAT_RvFlame", 7, 2, (0, 1, 0), 0.3)


def candle(x, y, z, h, r=0.014, seed=0, lit=False, drips=2, segs=9):
    """Ciri gastat amb regalims i ble."""
    rng = random.Random(seed)
    turn([(0, 0), (r, 0), (r * 0.98, h * 0.9), (r * 1.06, h * 0.97), (r * 0.8, h), (0, h * 0.985)], "MAT_RvWax", (x, y, z), segs=segs)
    for _ in range(drips):
        a, d = rng.uniform(0, tau), rng.uniform(0.15, 0.45)
        limb([(x + r * cos(a), y + r * sin(a), z + h * 0.97), (x + r * 1.05 * cos(a), y + r * 1.05 * sin(a), z + h * (1 - d))], [r * 0.22, r * 0.32], "MAT_RvWax", 5, 1, (0, 1, 0), 0.8)
    cyl(0.0014, r * 0.9, (x, y, z + h + r * 0.3), "MAT_FnInk", segs=4)
    if lit:
        lantern_flame(x, y, z + h + r * 0.7)


def flower(x, y, z, r, mat, tilt=(0, 0, 0)):
    """Clavell o rosa: dues corones de pètals enrotllats."""
    with group((x, y, z), tilt):
        for k, (q, h, n) in enumerate(((1.0, 0.45, 10), (0.6, 0.75, 7))):
            pr = [[(q * r * (0.25 + 0.75 * t) * (1 + 0.16 * cos(n * a + k)) * cos(a), q * r * (0.25 + 0.75 * t) * (1 + 0.16 * cos(n * a + k)) * sin(a), h * r * t ** 0.6 * (1 + 0.15 * cos(n * a)))
                   for a in (tau * j / 8 for j in range(8))] for t in (0.0, 1.0)]
            pr.append([(p[0] * 0.55, p[1] * 0.55, h * r * 0.7) for p in pr[-1]])
            obj = loft(pr, "Flor", mat)
            L._shade(obj, 60)
            add(obj)


def pad(body, c, rx, rz, mat, out=0.004, n=10, rings_=4):
    """Pegat el·líptic que segueix la superfície de `body`, projectat des de -Y."""
    last = [c[1]]

    def fn(u, v):
        a, q = tau * u, max(0.02, v)
        x, z = c[0] + rx * q * cos(a), c[2] + rz * q * sin(a)
        hit, p, nrm, _ = body.ray_cast(Vector((x, c[1] - 1.0, z)), Vector((0, 1, 0)))
        if hit:
            last[0] = p.y
        return x, last[0] - out * (1 - 0.7 * v ** 4), z
    return sheet(fn, n, rings_, 0.004, mat, 80)
