"""Ajudants dels vehicles grans: carrosseries per seccions amb finestres, juntes i passos de roda.

Davant cap a +Y, dreta cap a +X. `Body` talla la carrosseria i hi adapta gomes, vidres i motllures
projectant-les sobre la superfície, de manera que segueixen la corba.
"""
from math import asin, cos, pi, radians, sin, tau

import bmesh
import bpy
from mathutils import Vector, noise
from mathutils.bvhtree import BVHTree

import mansion_builder_lib as L
from furn_lib import P, add, bar, box, cushion, cyl, group, merge, pipe, ring, sheet, turn
from pilot_car import cut, loft, new_object, one_material, prism

CHROME, STEEL, RUBBER, DARK, IRON = "MAT_CarChrome", "MAT_CarSteel", "MAT_FnRubber", "MAT_Charcoal", "MAT_FnIron"
GLASS, LENS, TAIL, AMBER, RUST = "MAT_CarGlass", "MAT_CarLens", "MAT_CarTail", "MAT_CarAmber", "MAT_Rust"
DIRS = {"R": Vector((-1, 0, 0)), "L": Vector((1, 0, 0)), "F": Vector((0, -1, 0)), "B": Vector((0, 1, 0)), "T": Vector((0, 0, -1))}


def smooth(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def _at(v, y):
    return v(y) if callable(v) else v


def section(hw, zb, zt, rt, rb, tumble, belt, crown, m=4):
    """Mitja secció (x, z) de baix a dalt: baixos, costat i sostre bombat."""
    rt, rb = min(rt, (zt - zb) * 0.45, hw * 0.8), min(rb, (zt - zb) * 0.4, hw * 0.4)
    half = [(0.5 * hw, zb)]
    half += [(hw - rb + rb * sin(pi / 6 * i), zb + rb - rb * cos(pi / 6 * i)) for i in range(4)]
    lo, hi = zb + rb, zt - rt
    half += [(hw, lo + (hi - lo) * i / (m + 1)) for i in range(1, m + 1)]
    half += [(hw - rt + rt * cos(pi / 12 * i), zt - rt + rt * sin(pi / 12 * i)) for i in range(7)]
    half += [((hw - rt) * 0.5, zt), (0.0, zt)]
    out = []
    for x, z in half:
        k = max(0.0, (z - belt) / max(0.01, zt - belt))
        top = max(0.0, (z - (zt - rt)) / rt)
        out.append((x * (1 - tumble * k ** 1.5), z + crown * top * (1 - (x / hw) ** 2)))
    return out


def hull(y0, y1, hw, zb, zt, rt=0.2, rb=0.08, rf=0.3, rr=0.3, tumble=0.0, belt=1.0, crown=0.0, warp=None,
         step=0.5, top=1.0, bot=0.4, bulge=0.03, m=4, n=5):
    """Anells d'una carrosseria tancada; `hw`, `zb` i `zt` poden dependre de y."""
    st = [(y0 + rr * (1 - cos(pi / 2 * i / n)), rr * (1 - sin(pi / 2 * i / n))) for i in range(n + 1)]
    a, b = y0 + rr, y1 - rf
    k = max(1, int((b - a) / step + 0.5))
    st += [(a + (b - a) * i / k, 0.0) for i in range(1, k)]
    st += [(y1 - rf * (1 - cos(pi / 2 * i / n)), rf * (1 - sin(pi / 2 * i / n))) for i in range(n, -1, -1)]
    rings = []
    for y, e in st:
        half = section(_at(hw, y) - e, _at(zb, y) + e * bot, _at(zt, y) - e * top, rt, rb, tumble, belt, crown, m)
        rings.append([(x, y, z) for x, z in half] + [(-x, y, z) for x, z in reversed(half[:-1])])

    def caps(row, s):
        zc = (min(q[2] for q in row) + max(q[2] for q in row)) / 2
        return [[(x * f, y + s * bulge * (1 - f * f), zc + (z - zc) * f) for x, y, z in row] for f in (0.7, 0.36, 0.05)]
    rings = caps(rings[0], -1)[::-1] + rings + caps(rings[-1], 1)
    return [[warp(*q) for q in row] for row in rings] if warp else rings


def tube(path, r, mat, segs=5, closed=False, flat=1.0):
    """Tub sense arrodonir colzes; `flat` aixafa la secció en vertical."""
    path = [Vector(q) for q in path]
    path = [q for i, q in enumerate(path) if i == 0 or (q - path[i - 1]).length > 1e-4]
    if closed and (path[0] - path[-1]).length < 1e-4:
        path.pop()
    n = len(path)
    bm, rows, side = bmesh.new(), [], None
    for i, q in enumerate(path):
        nxt, prv = (path[(i + 1) % n], path[i - 1]) if closed else (path[min(i + 1, n - 1)], path[max(i - 1, 0)])
        d = (nxt - prv).normalized()
        if side is None:
            side = d.cross(Vector((0, 0, 1)))
            if side.length < 0.15:
                side = d.cross(Vector((0, 1, 0)))
        side = (side - d * side.dot(d)).normalized()
        up = d.cross(side)
        rows.append([bm.verts.new(q + side * cos(tau * j / segs) * r + up * sin(tau * j / segs) * r * flat) for j in range(segs)])
    for i in range(n if closed else n - 1):
        a, b = rows[i], rows[(i + 1) % n]
        k = 0
        if closed and i == n - 1:
            k = min(range(segs), key=lambda s: sum((a[j].co - b[(j + s) % segs].co).length for j in range(segs)))
        for j in range(segs):
            bm.faces.new((a[j], a[(j + 1) % segs], b[(j + 1 + k) % segs], b[(j + k) % segs]))
    if not closed:
        bm.faces.new(rows[0])
        bm.faces.new(rows[-1])
    obj = new_object(bm, "Tub", mat)
    L._shade(obj, 60.0)
    return add(obj)


def rounded(u0, u1, v0, v1, r, n=3):
    r = min(r, (u1 - u0) * 0.49, (v1 - v0) * 0.49)
    out = []
    for cu, cv, a0 in ((u1 - r, v1 - r, 0), (u0 + r, v1 - r, 90), (u0 + r, v0 + r, 180), (u1 - r, v0 + r, 270)):
        out += [(cu + r * cos(radians(a0 + 90 * i / n)), cv + r * sin(radians(a0 + 90 * i / n))) for i in range(n + 1)]
    return out


def dense(pts, step, closed=False):
    out = []
    seq = list(pts) + ([pts[0]] if closed else [])
    for (a, b), (c, d) in zip(seq, seq[1:]):
        k = max(1, int((((c - a) ** 2 + (d - b) ** 2) ** 0.5) / step + 0.5))
        out += [(a + (c - a) * i / k, b + (d - b) * i / k) for i in range(k)]
    return out if closed else out + [tuple(pts[-1])]


class Body:
    """Carrosseria buida: es construeix, s'hi demanen obertures i al final es talla amb `done()`."""

    def __init__(self, mat, wall=0.045, floor=None, solid=False, **kw):
        self.kw, self.mat, self.wall = kw, mat, wall
        self.o = add(loft(hull(**kw), "Carrosseria", mat))
        bm = bmesh.new()
        bm.from_mesh(self.o.data)
        self.bvh = BVHTree.FromBMesh(bm)
        bm.free()
        self.tools = {"in": [], "arch": [], "side": [], "end": []}
        if not solid:
            k = dict(kw)
            w, f = wall, floor if floor is not None else wall
            for key, dv in (("hw", -w), ("zb", f), ("zt", -w)):
                k[key] = (lambda y, v=kw[key], d=dv: _at(v, y) + d)
            k["y0"], k["y1"] = kw["y0"] + w, kw["y1"] - w
            for key, dflt in (("rf", 0.3), ("rr", 0.3), ("rt", 0.2), ("rb", 0.08)):
                k[key] = max(0.03, kw.get(key, dflt) - w)
            self.tools["in"].append(loft(hull(**k), "Buit", mat))

    def hit(self, d, a, b, out=0.0):
        """Punt de la superfície vist des de la direcció `d`."""
        v = DIRS[d]
        o = Vector((0, a, b)) if d in "RL" else Vector((a, 0, b)) if d in "FB" else Vector((a, b, 0))
        q = self.bvh.ray_cast(o - v * 30, v)[0]
        if q is None:
            q = self.bvh.find_nearest(o - v * 3)[0]
        return q - v * out

    def line(self, d, pts, r=0.006, mat=CHROME, closed=False, step=0.25, segs=4, out=0.0, flat=1.0):
        return tube([self.hit(d, a, b, out) for a, b in dense(pts, step, closed)], r, mat, segs, closed, flat)

    def seam(self, d, u0, u1, v0, v1, r=0.04):
        """Junta de porta o de tapa: una ranura fosca arran de la xapa."""
        self.line(d, rounded(u0, u1, v0, v1, r, 2), 0.0045, DARK, True, 0.4, 4)

    def hole(self, d, pts, depth=0.4):
        zs = [self.hit(d, a, b) for a, b in pts]
        if d in "RL":
            s = 1 if d == "R" else -1
            x = max(abs(q.x) for q in zs)
            lo, hi = sorted((s * (x - depth), s * (x + 0.1)))
            self.tools["side"].append(prism(pts, "x", lo, hi))
        else:
            s = 1 if d == "F" else -1
            far, near = max(s * q.y for q in zs), min(s * q.y for q in zs)
            lo, hi = sorted((s * (near - depth), s * (far + 0.1)))
            self.tools["end"].append(prism(pts, "y", lo, hi))

    def window(self, d, u0=0, u1=0, v0=0, v1=0, r=0.07, glass=GLASS, gasket=RUBBER, gr=0.013, depth=0.25, pts=None, n=3, back=0.014):
        pts = pts or rounded(u0, u1, v0, v1, r, n)
        self.hole(d, pts, depth)
        if gasket:
            self.line(d, pts, gr, gasket, True, 0.45, 4)
        if glass:
            self.pane(d, pts, glass, back)

    def pane(self, d, pts, mat, back):
        pts = dense(pts, 0.6, True)
        cu, cv = sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts)
        bm = bmesh.new()
        rows = [[bm.verts.new(self.hit(d, cu + (a - cu) * s, cv + (b - cv) * s, -back)) for a, b in pts] for s in (1.0, 0.45)]
        mid, n = bm.verts.new(self.hit(d, cu, cv, -back)), len(pts)
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new((rows[0][i], rows[0][j], rows[1][j], rows[1][i]))
            bm.faces.new((rows[1][i], rows[1][j], mid))
        bm.normal_update()
        if sum((f.normal for f in bm.faces), Vector()).dot(DIRS[d]) > 0:
            bmesh.ops.reverse_faces(bm, faces=list(bm.faces))
        mesh = bpy.data.meshes.new("Vidre")
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new("Vidre", mesh)
        bpy.context.scene.collection.objects.link(obj)
        L._assign(obj, mat)
        L._shade(obj, 60.0)
        return add(obj)

    def arch(self, y, z, r, mat=None, inner=0.42, lip=0.013, sides=(-1, 1)):
        hw = _at(self.kw["hw"], y)
        low = _at(self.kw["zb"], y) + 0.05
        a0 = asin(max(-0.95, min(0.95, (low - z) / r)))
        for s in sides:
            self.tools["arch"].append(L.cylinder(r, inner + 0.2, (s * (hw - inner / 2 + 0.1), y, z), (0, pi / 2, 0),
                                                 mat_name=self.mat, segments=36, bevel=0.0))
            pts = [(y + r * cos(a0 + (pi - 2 * a0) * i / 14), z + r * sin(a0 + (pi - 2 * a0) * i / 14)) for i in range(15)]
            self.line("R" if s > 0 else "L", pts, lip, mat or self.mat, False, 1.0, 6)

            def liner(u, v, s=s):
                a = radians(-8 + 196 * u)
                k = r - 0.006 if v < 0.75 else 0.02
                return Vector((s * (hw - 0.03 - (inner - 0.03) * min(1.0, v / 0.5)), y + k * cos(a), z + k * sin(a)))
            sheet(liner, 14, 2, 0.006, DARK)

    def done(self, inner_mat=None, split=None, split_mat=None, shade=32.0):
        for key in ("in", "arch", "side", "end"):
            tools = self.tools[key]
            if not tools:
                continue
            if key in ("side", "end") and len(tools) > 1:
                bpy.ops.object.select_all(action="DESELECT")
                for t in tools:
                    t.select_set(True)
                bpy.context.view_layer.objects.active = tools[0]
                bpy.ops.object.join()
                tools = tools[:1]
            cut(self.o, tools)
        one_material(self.o)
        me = self.o.data
        slots = 1
        if split_mat:
            me.materials.append(L.mat(split_mat))
            bm = bmesh.new()
            bm.from_mesh(me)
            bmesh.ops.bisect_plane(bm, geom=list(bm.verts) + list(bm.edges) + list(bm.faces), plane_co=(0, 0, split), plane_no=(0, 0, 1), dist=1e-5)
            for f in bm.faces:
                f.material_index = 1 if f.calc_center_median().z > split else 0
            bm.to_mesh(me)
            bm.free()
            slots = 2
        if inner_mat:
            me.materials.append(L.mat(inner_mat))
            for f in me.polygons:
                q = self.bvh.find_nearest(f.center)
                if q[3] is not None and q[3] > self.wall * 0.7:
                    f.material_index = slots
        L._shade(self.o, shade)
        return self.o


# --- Peces comunes -------------------------------------------------------------

def wheel(x, y, r=0.48, w=0.22, rim=STEEL, z=None, deep=False, flat=0.0, segs=20, solid=False, cap=None):
    """Roda de camió amb llanta, forats i femelles; `deep` és la dual del darrere, `flat` la desinfla."""
    s = 1 if x > 0 else -1
    z = r - flat if z is None else z
    ri = r * (0.52 if solid else 0.58)
    a = -w * 0.15 if deep else w * 0.30
    rot = (0, s * pi / 2, 0)
    half = [(ri, w * 0.40), (ri + 0.02, w * 0.48), (r * 0.80, w * 0.52), (r * 0.94, w * 0.47), (r, w * 0.36), (r, w * 0.15), (r - 0.014, w * 0.13), (r - 0.014, w * 0.05)]
    tyre = turn(half + [(q, -o) for q, o in reversed(half)], "MAT_Rubber", (x, y, z), rot, segs, 45)
    if flat:
        bpy.context.view_layer.update()
        world = tyre.matrix_world.copy()
        inv = world.inverted()
        for v in tyre.data.vertices:
            p = world @ v.co
            if p.z < 0.14:
                k = (0.14 - p.z) / 0.14
                p.x += (p.x - x) * 0.45 * k
            p.z = max(p.z, 0.0)
            v.co = inv @ p
    turn([(0, a + 0.055), (0.045, a + 0.055), (0.055, a + 0.04), (0.058, a + 0.004), (ri * 0.55, a), (ri * 0.66, a - 0.012), (ri * 0.86, a - 0.055 if not deep else a),
          (ri * 0.93, w * 0.30), (ri * 0.96, w * 0.42), (ri + 0.014, w * 0.47), (ri + 0.014, w * 0.36), (ri * 0.9, w * 0.2), (ri * 0.9, -w * 0.44), (ri + 0.01, -w * 0.45), (0, -w * 0.44)],
         rim, (x, y, z), rot, 16, 38)
    if cap:
        turn([(0, a + 0.07), (ri * 0.3, a + 0.066), (ri * 0.5, a + 0.04), (ri * 0.62, a + 0.012), (ri * 0.62, a - 0.01), (0, a - 0.01)], cap, (x, y, z), rot, 20, 50)
        return
    for i in range(6):
        t = tau * i / 6 + 0.3
        cyl(0.012, 0.03, (x + s * (a + 0.008), y + ri * 0.42 * cos(t), z + ri * 0.42 * sin(t)), IRON, (0, pi / 2, 0), 6)
        cyl(ri * 0.12, 0.05, (x + s * (a - 0.052 if not deep else a - 0.027), y + ri * 0.76 * cos(t + 0.5), z + ri * 0.76 * sin(t + 0.5)), DARK, (0, pi / 2, 0), 8)


def lamp(q, r, mat=LENS, rim=CHROME, rear=False, pod=None, rot=0.0):
    """Far encastat a `q`; amb `pod` duu una carcassa en forma de bol cap enrere."""
    s = -1 if rear else 1
    with group(q, (0, 0, rot)):
        turn([(0, 0.030), (r * 0.5, 0.024), (r * 0.85, 0.010), (r * 0.95, 0.0), (0, -0.02)], mat, rot=(-pi / 2 * s, 0, 0), segs=16)
        turn([(r * 0.90, 0.0), (r * 0.93, 0.014), (r * 1.04, 0.012), (r * 1.12, -0.004), (r * 1.12, -0.03), (r * 0.9, -0.03)], rim, rot=(-pi / 2 * s, 0, 0), segs=16)
        if pod:
            turn([(0, -r * 1.7), (r * 0.45, -r * 1.55), (r * 0.85, -r * 0.95), (r * 1.06, -r * 0.25), (r * 1.06, -0.01), (0, -0.01)], pod, rot=(-pi / 2 * s, 0, 0), segs=20, smooth=2)


def sweep(path, sect, mat, angle=40.0):
    """Perfil (enfora, amunt) que recorre un camí horitzontal; enfora és a la dreta del camí."""
    path = [Vector(q) for q in path]
    rows = []
    for i, p in enumerate(path):
        d = path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]
        d.z = 0
        d.normalize()
        rows.append([(p.x + d.y * a, p.y - d.x * a, p.z + b) for a, b in sect])
    obj = loft(rows, "Perfil", mat)
    L._shade(obj, angle)
    return add(obj)


def bumper(hw, y, z, h=0.16, front=True, mat=CHROME, wrap=0.35, bow=0.06, t=0.035, c=0.10):
    s = 1 if front else -1
    pts = [(-hw, y - s * wrap)]
    pts += [(-hw + c * (1 - cos(pi / 2 * i / 4)), y - s * (c + bow) + s * c * sin(pi / 2 * i / 4)) for i in range(5)]
    k = hw - c
    pts += [(-k + 2 * k * i / 8, y - s * bow * ((-1 + i / 4) ** 2)) for i in range(1, 8)]
    pts += [(-a, b) for a, b in reversed(pts[:6])]
    path = [Vector((a, b, z)) for a, b in pts]
    out = -1 if front else 1
    sect = [(0, -h / 2), (t * 0.6, -h * 0.46), (t, -h * 0.25), (t * 0.8, 0), (t, h * 0.25), (t * 0.6, h * 0.46), (0, h / 2), (-0.006, 0)]
    return sweep(path, [(a * out, b) for a, b in sect], mat)


def fender(x0, x1, y, z, r, mat, a0=0.0, a1=180.0, grow=None, drop=0.07, thick=0.012, nu=14):
    """Parafang corbat de x0 (interior) a x1 (exterior), amb la vora de fora caiguda."""
    def fn(u, v):
        a = radians(a0 + (a1 - a0) * u)
        k = r * (grow(u) if grow else 1.0) - (drop * ((v - 0.55) / 0.45) ** 2 if v > 0.55 else 0.0)
        return Vector((x0 + (x1 - x0) * v ** 0.85, y + k * cos(a), z + k * sin(a)))
    return sheet(fn, nu, 6, thick, mat)


def steering(x, y, z, r=0.2, tilt=60, mat=DARK, foot=(0, 0.3, -0.45)):
    ring(r, 0.012, (x, y, z), mat, (radians(tilt), 0, 0), 24, 6)
    c = Vector((x, y, z)) + Vector((0, sin(radians(tilt)), -cos(radians(tilt)))) * 0.05
    for i in range(3):
        t = tau * i / 3 + pi / 2
        q = Vector((x + r * cos(t), y + r * sin(t) * cos(radians(tilt)), z + r * sin(t) * sin(radians(tilt))))
        tube([q, c], 0.007, mat, 5)
    tube([c, Vector((x, y, z)) + Vector(foot)], 0.018, mat, 8)


def bench(x, y, z, w=0.86, mat="MAT_CarSeat", back=0.55, frame=CHROME, tilt=12):
    """Seient de tub i escai; mira cap a +Y."""
    box((w, 0.42, 0.10), (x, y, z + 0.42), mat, 0.035, (radians(4), 0, 0), 1)
    box((w, 0.08, back), (x, y - 0.24, z + 0.42 + back / 2), mat, 0.032, (radians(tilt), 0, 0), 1)
    for s in (-1, 1):
        tube([(x + s * (w / 2 - 0.05), y + 0.16, z - 0.004), (x + s * (w / 2 - 0.05), y + 0.14, z + 0.38), (x + s * (w / 2 - 0.05), y - 0.16, z + 0.36), (x + s * (w / 2 - 0.05), y - 0.18, z - 0.004)], 0.012, frame, 4)


def mirror(q, out, up=0.12, w=0.13, h=0.22, mat=CHROME):
    q = Vector(q)
    e = q + Vector((out, 0.10, up))
    tube([q, q + Vector((out * 0.6, 0.08, up)), e, e - Vector((0, 0, h))], 0.009, mat, 6)
    box((w, 0.025, h), (e.x, e.y - 0.016, e.z - h * 0.6), DARK, 0.011)
    box((w - 0.02, 0.004, h - 0.02), (e.x, e.y - 0.031, e.z - h * 0.6), "MAT_Mirror", 0.0)


def plate(x, y, z, front=True, w=0.46):
    box((w, 0.010, 0.11), (x, y, z), "MAT_SignWhite", 0.004)
    s = 1 if front else -1
    for i in range(6):
        box((0.034, 0.004, 0.062), (x - 0.15 + 0.06 * i, y + s * 0.0055, z), DARK, 0.0)


def decal(kind, w, h, q, side, tilt=0.0):
    """Rètol pintat; `side` és la cara cap on mira (R, L, F, B)."""
    from furn_lib import picture
    return picture(w, h, q, kind, (tilt, 0, {"B": 0.0, "R": pi / 2, "F": pi, "L": -pi / 2}[side]))


def dent(objs, amp=0.02, seed=0.0, freq=1.6, hits=()):
    """Abonyega la xapa: soroll suau i cops (centre, radi, desplaçament)."""
    bpy.context.view_layer.update()
    for obj in objs:
        world = obj.matrix_world.copy()
        inv = world.inverted()
        for v in obj.data.vertices:
            p = world @ v.co
            d = noise.noise_vector(p * freq + Vector((seed, 0, 0))) * amp
            for c, r, move in hits:
                k = max(0.0, 1 - (p - Vector(c)).length / r)
                d += Vector(move) * k * k * (3 - 2 * k)
            v.co = inv @ (p + d)


def cut_box(size, loc, rot=(0, 0, 0)):
    return L.box(size, loc, rot, mat_name=DARK, bevel=0.0)


def spoked_frame(hw, y0, y1, z, h=0.12, mat=IRON, cross=4):
    """Bastidor de dos perfils en U i travessers."""
    for s in (-1, 1):
        x = s * hw
        sect = [(0, -h / 2), (0.06, -h / 2), (0.06, -h / 2 + 0.01), (0.012, -h / 2 + 0.01), (0.012, h / 2 - 0.01), (0.06, h / 2 - 0.01), (0.06, h / 2), (0, h / 2)]
        add(loft([[(x - s * a, y, z + b) for a, b in sect] for y in (y0, y1)], "Perfil", mat))
    for i in range(cross):
        y = y0 + 0.05 + (y1 - y0 - 0.1) * i / max(1, cross - 1)
        box((hw * 2 - 0.02, 0.07, h * 0.8), (0, y, z), mat, 0.006)


def _plain_box(size, loc, mat, r=0.006, rot=(0, 0, 0), segs=None):
    """Com `box` de furn_lib, però les peces petites porten un bisell d'un sol pas."""
    return _furn_box(size, loc, mat, r, rot, segs or (2 if r > 0.02 else 1))


_furn_box, box = box, _plain_box
# Materials gairebé iguals que s'unifiquen per estalviar crides de dibuix.
COMMON = {"MAT_FnRubber": "MAT_Rubber", "MAT_Mirror": CHROME, "MAT_FnVinylBlack": DARK, "MAT_RvLeatherBlack": DARK, "MAT_FnPaper": "MAT_SignWhite",
          "MAT_FnEnamel": "MAT_RvPaintMint", "MAT_FnBakelite": DARK, AMBER: TAIL}


def simplified(fn, extra=None):
    """Embolcalla el constructor d'una peça i n'unifica els materials."""
    def run():
        fn()
        merge({**COMMON, **(extra or {})})
    return run
