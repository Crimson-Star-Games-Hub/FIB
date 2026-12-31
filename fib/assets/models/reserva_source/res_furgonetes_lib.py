"""Ajudants de les furgonetes i camions: carrosseria buida per seccions, talls,
vidres i juntes que segueixen la corba de la xapa, rodes i peces de cotxe.

Davant del vehicle cap a +Y. Cares: "R" (x > 0), "L" (x < 0), "F" (davant), "B" (darrere);
els polígons es donen en (y, z) als costats i en (x, z) al davant i al darrere.
"""
from math import asin, ceil, cos, pi, radians, sin, tau

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

import mansion_builder_lib as L
import furn_lib
from furn_lib import P, add, bar, cushion, cyl, group, pipe, ring, turn
from pilot_car import catmull, loft, new_object, one_material

DARK, RUBBER, CHROME, STEEL = "MAT_Charcoal", "MAT_Rubber", "MAT_CarChrome", "MAT_CarSteel"
GLASS, IRON, SEAT = "MAT_CarGlass", "MAT_Iron", "MAT_CarSeat"
WALL = 0.04


def box(size, loc, mat, r=0.006, rot=(0, 0, 0), segs=1):
    """Com el de `furn_lib` amb els cantells d'un sol pas: aquí n'hi ha moltes."""
    return furn_lib.box(size, loc, mat, r, rot, segs)


def carve(target, tools):
    """Com `cut`, però vigila el resultat: si el tall trenca la xapa el repeteix amb un altre solucionador."""
    def box_of(me):
        return [f(v.co[i] for v in me.vertices) for i in range(3) for f in (min, max)] if len(me.vertices) else [0.0] * 6
    for k, tool in enumerate(tools):
        want, faces = box_of(target.data), len(target.data.polygons)
        for solver in ("MANIFOLD", "EXACT", "FLOAT"):
            backup = target.data.copy()
            mod = target.modifiers.new("Tall", "BOOLEAN")
            mod.operation, mod.solver, mod.object = "DIFFERENCE", solver, tool
            bpy.ops.object.select_all(action="DESELECT")
            bpy.context.view_layer.objects.active = target
            target.select_set(True)
            bpy.ops.object.modifier_apply(modifier=mod.name)
            got = box_of(target.data)
            if max(abs(a - b) for a, b in zip(want, got)) < 0.03 and len(target.data.polygons) > faces * 0.45:
                break
            print("AVIS tall %d (%s) amb %s falla: %d -> %d cares" % (k, tool.name, solver, faces, len(target.data.polygons)))
            target.data = backup
        bpy.data.objects.remove(tool, do_unlink=True)


def lin(table, z, soft=0.0):
    """Taula lineal; `soft` arrodoneix els angles fent la mitjana del voltant."""
    if soft:
        return sum(lin(table, z + soft * k / 3) for k in range(-3, 4)) / 7
    if z <= table[0][0]:
        return table[0][1]
    for (a, va), (b, vb) in zip(table, table[1:]):
        if z <= b:
            return va + (vb - va) * (z - a) / (b - a)
    return table[-1][1]


def rounded(poly, r, steps=3, closed=True, seg=0.24):
    """Polígon amb els angles arrodonits i les vores repartides en trams curts."""
    pts = [Vector(q) for q in poly]
    n, out = len(pts), []
    for i in range(n):
        if not closed and i in (0, n - 1):
            out.append(pts[i])
            continue
        a, b, c = pts[i - 1], pts[i], pts[(i + 1) % n]
        k = min(r, (a - b).length * 0.45, (c - b).length * 0.45)
        p0, p1 = b + (a - b).normalized() * k, b + (c - b).normalized() * k
        out += [p0 * (1 - t) ** 2 + b * 2 * t * (1 - t) + p1 * t * t for t in (j / steps for j in range(steps + 1))]
    full = []
    for i in range(len(out) if closed else len(out) - 1):
        a, b = out[i], out[(i + 1) % len(out)]
        m = max(1, ceil((b - a).length / seg))
        full += [a + (b - a) * (j / m) for j in range(m)]
    if not closed:
        full.append(out[-1])
    return full


def sweep(path, section, mat, closed=True, name="Tira", shade=40.0):
    """Tira que segueix `path` [(punt, normal)]; `section` en (normal, costat)."""
    n, rings = len(path), []
    for i, (p, nor) in enumerate(path):
        a = path[(i - 1) % n if closed else max(i - 1, 0)][0]
        b = path[(i + 1) % n if closed else min(i + 1, n - 1)][0]
        side = (b - a).normalized().cross(nor).normalized()
        rings.append([p + nor * u + side * v for u, v in section])
    if not closed:
        obj = loft(rings, name, mat)
    else:
        bm = bmesh.new()
        rows = [[bm.verts.new(q) for q in r] for r in rings]
        k = len(section)
        for i in range(n):
            a, b = rows[i], rows[(i + 1) % n]
            for j in range(k):
                bm.faces.new((a[j], a[(j + 1) % k], b[(j + 1) % k], b[j]))
        obj = new_object(bm, name, mat)
    L._shade(obj, shade)
    return obj


class Body:
    """Carrosseria: s'hi acumulen talls i s'hi enganxen peces sobre la xapa."""

    def __init__(self, obj, trees, paint):
        self.obj, self.trees, self.paint, self.tools = obj, trees, paint, []

    def at(self, face, u, v):
        d = {"R": (-1, 0, 0), "L": (1, 0, 0), "F": (0, -1, 0), "B": (0, 1, 0), "T": (0, 0, -1)}[face]
        d = Vector(d)
        o = Vector((0, u, v)) if face in "RL" else (Vector((u, 0, v)) if face in "FB" else Vector((u, v, 0)))
        best = None
        for tree in self.trees:
            hit = tree.ray_cast(o - d * 6, d)
            if hit[0] is not None and (best is None or (hit[0] - best[0]).dot(d) < 0):
                best = (hit[0], hit[1] if hit[1].dot(d) < 0 else -hit[1])
        return best or (o - d * 0.8, -d)

    def on(self, face, u, v, off=0.0):
        p, n = self.at(face, u, v)
        return p + n * off

    def path(self, face, poly, r=0.06, closed=True, steps=3):
        return [self.at(face, q.x, q.y) for q in rounded(poly, r, steps, closed)]

    def prism(self, face, poly, r=0.06, lo=0.30, hi=3.2, grow=0.0):
        pts = rounded(poly, r, 4)
        if grow:
            c = sum(pts, Vector((0, 0))) / len(pts)
            pts = [q + (q - c).normalized() * grow for q in pts]
        s = 1 if face in "RF" else -1
        at = (lambda q, w: (s * w, q.x, q.y)) if face in "RL" else (lambda q, w: (q.x, s * w, q.y))
        return loft([[at(q, lo) for q in pts], [at(q, hi) for q in pts]], "Tallador", self.paint)

    def hole(self, face, poly, r=0.06, lo=None):
        if lo is None:
            s = 1 if face == "F" else -1
            lo = 0.30 if face in "RL" else min(s * self.at(face, u, v)[0].y for u, v in poly) - 0.14
        self.tools.append(self.prism(face, poly, r, lo))

    def glaze(self, face, poly, r=0.06, glass=GLASS, seal=RUBBER, fat=1.0, steps=3):
        """Goma i vidre corbat d'una finestra ja oberta."""
        if seal:
            sec = [(-0.006, 0.013), (0.007, 0.011), (0.010, 0.0), (0.007, -0.010), (-0.020, -0.013)]
            add(sweep(self.path(face, poly, r, steps=steps), [(a * fat, b * fat) for a, b in sec], seal, name="Goma"))
        if not glass:
            return
        pts = rounded(poly, r, 3, seg=0.3)
        c = sum(pts, Vector((0, 0))) / len(pts)
        bm = bmesh.new()
        layers = []
        for depth in (0.014, 0.019):
            rows = []
            for k in ((1.0, 0.6) if face == "F" else (1.0,)):
                row = []
                for q in pts:
                    p, n = self.at(face, *(c + (q - c) * k))
                    row.append(bm.verts.new(p - n * depth))
                rows.append(row)
            p, n = self.at(face, *c)
            mid = bm.verts.new(p - n * depth)
            m = len(pts)
            for i in range(m):
                j = (i + 1) % m
                if len(rows) > 1:
                    bm.faces.new((rows[0][i], rows[0][j], rows[1][j], rows[1][i]))
                bm.faces.new((rows[-1][i], rows[-1][j], mid))
            layers.append(rows[0])
        for i in range(len(pts)):
            j = (i + 1) % len(pts)
            bm.faces.new((layers[0][i], layers[0][j], layers[1][j], layers[1][i]))
        obj = new_object(bm, "Vidre", glass)
        L._shade(obj, 40.0)
        add(obj)

    def window(self, face, poly, r=0.06, **kw):
        self.hole(face, poly, r)
        self.glaze(face, poly, r, **kw)

    def groove(self, face, poly, r=0.05, closed=True, w=0.0055, deep=0.012):
        """Junta de porta: solc tallat a la xapa amb el fons fosc."""
        path = self.path(face, poly, r, closed, 3)
        self.tools.append(sweep(path, [(-deep, -w), (0.03, -w), (0.03, w), (-deep, w)], self.paint, closed))
        add(sweep(path, [(-deep - 0.010, -w - 0.003), (-deep + 0.004, -w - 0.003), (-deep + 0.004, w + 0.003), (-deep - 0.010, w + 0.003)], DARK, closed, shade=20))

    def trim(self, face, poly, w=0.011, h=0.008, mat=CHROME, r=0.05, closed=False):
        """Llistó que segueix la xapa."""
        add(sweep(self.path(face, poly, r, closed, 3), [(-0.005, -w), (h * 0.6, -w), (h, -w * 0.5), (h, w * 0.5), (h * 0.6, w), (-0.005, w)], mat, closed))

    def arch(self, y, zc, r, low, depth=0.34, lip=True):
        """Passos de roda dels dos costats, amb la caixa fosca de dins i la vora girada."""
        a0 = asin(max(-0.9, min(0.9, (low - zc) / r))) - 0.02
        for face, s in (("R", 1), ("L", -1)):
            x = abs(self.on(face, y, zc + r + 0.03).x)
            self.tools.append(L.cylinder(r, depth + 0.5, (s * (x - depth - 0.006 + (depth + 0.5) / 2), y, zc), (0, pi / 2, 0), mat_name=self.paint, segments=32, bevel=0.0))
            arc = [a0 + (pi - 2 * a0) * i / 16 for i in range(17)]
            sec = [(x - 0.02, r), (x - 0.02, r + 0.012), (x - depth - 0.012, r + 0.012), (x - depth - 0.012, 0.03), (x - depth, 0.03), (x - depth, r)]
            tub = loft([[(s * u, y + v * cos(a), zc + v * sin(a)) for u, v in sec] for a in arc], "Tub", DARK)
            L._shade(tub, 35)
            add(tub)
            if lip:
                path = [self.at(face, y + (r + 0.012) * cos(a), zc + (r + 0.012) * sin(a)) for a in arc]
                add(sweep(path, [(-0.03, -0.013), (0.010, -0.014), (0.014, -0.006), (0.010, 0.008), (-0.006, 0.020)], self.paint, False, "Arc", 60))

    def finish(self, two_tone=None):
        carve(self.obj, self.tools)
        self.tools = []
        one_material(self.obj)
        if two_tone:
            z, mat = two_tone
            bm = bmesh.new()
            bm.from_mesh(self.obj.data)
            bmesh.ops.bisect_plane(bm, geom=list(bm.verts) + list(bm.edges) + list(bm.faces), plane_co=(0, 0, z), plane_no=(0, 0, 1))
            self.obj.data.materials.append(L.mat(mat))
            for f in bm.faces:
                f.material_index = 1 if f.calc_center_median().z > z else 0
            bm.to_mesh(self.obj.data)
            bm.free()
        L._shade(self.obj, 32.0)
        return add(self.obj)

    def detach(self, face, poly, r=0.05, gap=0.006, lo=0.45):
        """Separa una porta de la xapa ja tallada; cal moure-la dins d'un `group`."""
        door = self.obj.copy()
        door.data = self.obj.data.copy()
        bpy.context.scene.collection.objects.link(door)
        tool = self.prism(face, poly, r, lo)
        keep = [m for m in self.obj.data.materials]
        for target, op, t in ((door, "INTERSECT", tool), (self.obj, "DIFFERENCE", self.prism(face, poly, r, lo, grow=gap))):
            mod = target.modifiers.new("Porta", "BOOLEAN")
            mod.operation, mod.solver, mod.object = op, "MANIFOLD", t
            bpy.ops.object.select_all(action="DESELECT")
            bpy.context.view_layer.objects.active = target
            target.select_set(True)
            bpy.ops.object.modifier_apply(modifier=mod.name)
            bpy.data.objects.remove(t, do_unlink=True)
            if len(keep) == 1:
                one_material(target)
            L._shade(target, 32.0)
        return add(door)


# --- Carrosseria de furgoneta -------------------------------------------------

def _skin(s, d, ribs, name, paint):
    """Volum tancat de la furgoneta `s`, encongit `d` cap a dins."""
    z0, z1, rx, rz = s["sill"] + d, s["roof"] - d, s["roof_r"][0], s["roof_r"][1]
    half = lambda z: lin(s["half"], z, 0.05) - d
    rf, rr = s["round"][0] - d * 0.5, s["round"][1] - d * 0.5
    bow_f, bow_r = s["bow"]
    zc, hh = (z0 + z1) / 2, (z1 - z0) / 2
    rb = 0.05
    levels = [z0 + rb + (z1 - rz - z0 - rb) * i / 9 for i in range(10)] + [q for q in s.get("levels", []) if z0 + rb + 0.01 < q < z1 - rz - 0.01]
    pitch, amp, r0, r1 = s.get("ribs", (0.06, 0.0, 0, 0))
    ribbed = ribs and amp > 0
    if ribbed:
        k = r0
        levels = [q for q in levels if q < r0 - 0.01 or q > r1 + 0.01]
        while k < r1 - pitch * 0.5:
            levels += [k + pitch * f for f in (0.0, 0.46, 0.72)]
            k += pitch
    levels = sorted(set(round(q, 4) for q in levels))

    def bump(z):
        if not ribbed or not r0 <= z <= r1:
            return 0.0
        f = ((z - r0) / pitch + 1e-4) % 1.0
        return amp if 0.60 < f < 0.85 else 0.0
    sec = [(0.0, z0, 0.0), (0.6 * half(z0), z0, 0.0)]
    hb = half(z0 + rb)
    sec += [(hb - rb + rb * sin(a), z0 + rb - rb * cos(a), 0.0) for a in (0.0, 0.5, 1.0)]
    sec += [(half(z), z, bump(z)) for z in levels]
    hw = half(z1 - rz)
    sec += [(hw - rx + rx * cos(a), z1 - rz + rz * sin(a), 0.0) for a in (0.26, 0.52, 0.79, 1.05, 1.31, pi / 2)]
    xe = hw - rx
    sec += [(xe * k, z1 + s["crown"] * (1 - k * k), 0.0) for k in (0.66, 0.33, 0.0)]
    wide = max(q[0] for q in sec)

    def front(x, z):
        return lin(s["front"], z, s.get("soft", 0.035)) - d - bow_f * (abs(x) / wide) ** 2.2

    def rear(x, z):
        return lin(s["rear"], z, 0.05) + d + bow_r * (abs(x) / wide) ** 2.2

    def point(x, z, extra, kind, t):
        if kind == "mid":
            x += extra
            return Vector((x, (rear(x, z) + rr) * (1 - t) + (front(x, z) - rf) * t, z))
        r = rf if kind == "f" else rr
        e = r * (1 - cos(t))
        xx, zz = (x + extra * cos(t)) * (1 - e / wide), zc + (z - zc) * (1 - e / hh)
        y = front(xx, zz) - r * (1 - sin(t)) if kind == "f" else rear(xx, zz) + r * (1 - sin(t))
        return Vector((xx, y, zz))
    turns = [radians(q) for q in ((90, 60, 30) if ribbed else (90, 72, 54, 36, 18))]
    stations = [("b", t) for t in turns] + [("mid", i / (3 if ribbed else 6)) for i in range(4 if ribbed else 7)] + [("f", t) for t in reversed(turns)]
    bm = bmesh.new()
    m = len(sec)
    rows = []
    for kind, t in stations:
        right = [point(x, z, q, kind, t) for x, z, q in sec]
        left = [Vector((-p.x, p.y, p.z)) for p in reversed(right[1:-1])]
        rows.append([bm.verts.new(p) for p in right + left])
    n = len(rows[0])
    for a, b in zip(rows, rows[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    # Davant i darrere: files horitzontals, perquè el morro segueixi el seu perfil.
    for row, fn, nu in ((rows[0], rear, 3 if ribbed else 6), (rows[-1], front, 8 if ribbed else 10)):
        grid = []
        for i in range(1, m - 1):
            a, b = row[i], row[n - i]
            line = [a]
            for j in range(1, nu):
                x = a.co.x + (b.co.x - a.co.x) * j / nu
                line.append(bm.verts.new((x, fn(x, a.co.z), a.co.z)))
            grid.append(line + [b])
        for a, b in zip(grid, grid[1:]):
            for j in range(nu):
                bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
        for tip, line in ((row[0], grid[0]), (row[m - 1], grid[-1])):
            for j in range(nu):
                bm.faces.new((tip, line[j], line[j + 1]))
    return new_object(bm, name, paint)


def _tree(obj):
    return BVHTree.FromPolygons([v.co.copy() for v in obj.data.vertices], [tuple(q.vertices) for q in obj.data.polygons])


def van_body(s, paint):
    outer = _skin(s, 0.0, True, "Carrosseria", paint)
    if s.get("ribs"):
        flat = _skin(s, 0.0, False, "Llisa", paint)
        tree = _tree(flat)
        bpy.data.objects.remove(flat, do_unlink=True)
    else:
        tree = _tree(outer)
    body = Body(outer, [tree], paint)
    body.tools.append(_skin(s, WALL, False, "Buit", paint))
    return body


# --- Cabina amb morro (pick-up i camioneta) -----------------------------------

def cab_body(s, paint):
    """Morro amb parafangs i portes (secció variable) més l'habitacle, tots dos buits."""
    rings = []
    y0, y1 = s["ends"]
    ys = [y0, y0 + 0.015, y0 + 0.05] + [y0 + 0.13 + (y1 - y0 - 0.31) * i / 17 for i in range(18)] + [y1 - 0.11, y1 - 0.05, y1 - 0.018, y1]
    for y in ys:
        w, f, t, h, sl = (lin(s[k], y, 0.07) for k in ("half", "fender", "hood", "hood_w", "sill"))
        e = {y0: 0.022, y0 + 0.015: 0.007, y1: 0.05, y1 - 0.018: 0.022, y1 - 0.05: 0.007}.get(y, 0.0)
        w, f, t, sl, h = w - e, f - e, t - e, sl + e, h - e
        mid = (sl + f) / 2 + 0.05
        half = catmull([(0.0, sl), (0.55 * w, sl), (0.93 * w, sl + 0.01), (0.985 * w, sl + 0.08), (w, mid), (0.99 * w, f - 0.13),
                        (0.955 * w, f - 0.045), (0.89 * w, f - 0.006), ((0.80 * w + h + 0.03) / 2, f), (h + 0.012, f + 0.12 * (t - f)),
                        (h - 0.012, t - 0.35 * (t - f)), (h - 0.07, t - 0.006), (0.5 * h, t + 0.012), (0.0, t + 0.02)], 2)
        right = [(max(0.0, q.x), y, q.y) for q in half]
        rings.append(right + [(-x, yy, z) for x, yy, z in reversed(right[1:-1])])
    lower = loft(rings, "Carrosseria", paint)
    c = s["cab"]

    def level(z, grow):
        t = (z - c["z"][0]) / (c["z"][1] - c["z"][0])
        fr = c["front"][0] + (c["front"][1] - c["front"][0]) * t - grow
        re = c["rear"][0] + (c["rear"][1] - c["rear"][0]) * t + grow
        hw = c["half"][0] + (c["half"][1] - c["half"][0]) * t - grow
        out, pw = [], c.get("power", 0.26)
        for i in range(36):
            a = tau * (i + 0.5) / 36
            u, v = cos(a), sin(a)
            out.append((hw * abs(u) ** pw * (1 if u >= 0 else -1), (fr + re) / 2 + (fr - re) / 2 * abs(v) ** pw * (1 if v >= 0 else -1), z))
        return out
    zb, zt = c["z"]
    lv = [level(zb + (zt - zb) * i / 6, 0.0) for i in range(7)]
    k = c.get("dome", 1.0)
    for grow, dz in ((0.008, 0.028), (0.028, 0.050), (0.065, 0.068), (0.115, 0.079), (0.175, 0.086), (0.235, 0.089)):
        lv.append([(x, y, zt + dz * k) for x, y, _ in level(zt, grow)])
    upper = loft(lv, "Habitacle", paint)
    body = Body(upper, [_tree(lower), _tree(upper)], paint)
    inner = loft([level(zb - 0.02 + (zt - zb + 0.02) * i / 5, WALL) for i in range(6)] + [[(x, y, zt + 0.045 * k) for x, y, _ in level(zt, 0.11)]], "Buit", paint)
    body.tools.append(inner)
    body.lower = Body(lower, body.trees, paint)
    a, b = c["rear"][0] + 0.05, c["front"][0] - 0.03
    hw = c["half"][0] - 0.05
    body.lower.tools.append(L.box((2 * hw, b - a, zb + 0.3 - c["floor"]), (0, (a + b) / 2, (zb + 0.3 + c["floor"]) / 2), mat_name=paint, bevel=0.0))
    return body


# --- Peces --------------------------------------------------------------------

def wheel(x, y, r=0.32, w=0.17, flat=False, bare=False, cap=CHROME, dual=False):
    """Roda; `flat` la desinfla, `bare` en deixa la llanta, `dual` en posa dues."""
    s = 1 if x > 0 else -1
    k, q = r / 0.309, w / 0.188
    z = r - (0.03 if flat else 0.0)
    rot = (0, s * pi / 2, 0)
    if bare:
        z = r
    rim = [(0.0, 0.03), (0.055, 0.045), (0.075, 0.03), (0.13, 0.012), (0.165, 0.03), (0.178, 0.07), (0.19, 0.075), (0.192, 0.055),
           (0.176, 0.02), (0.176, -0.075), (0.19, -0.08), (0.0, -0.08)]
    turn([(a * k, b * q) for a, b in rim], "MAT_Rust" if bare else STEEL, (x, y, z), rot, 20)
    if cap and not bare:
        turn([(a * k, b * q + 0.002) for a, b in [(0.0, 0.056), (0.05, 0.053), (0.075, 0.042), (0.10, 0.036), (0.115, 0.022), (0.0, 0.015)]], cap, (x, y, z), rot, 16)
    for i in range(5):
        a = tau * i / 5 + 0.4
        cyl(0.009, 0.02, (x + s * 0.026 * q, y + 0.128 * k * cos(a), z + 0.128 * k * sin(a)), IRON, (0, pi / 2, 0), 6)
    if bare:
        return
    tyre = [(0.185, 0.075), (0.215, 0.092), (0.262, 0.094), (0.294, 0.080), (0.309, 0.050), (0.309, 0.016), (0.299, 0.010),
            (0.299, -0.010), (0.309, -0.016), (0.309, -0.050), (0.294, -0.080), (0.262, -0.094), (0.185, -0.075)]
    for off in ((0.0, -s * (w + 0.03)) if dual else (0.0,)):
        t = turn([(a * k, b * q) for a, b in tyre], RUBBER, (x + off, y, z), rot, 26)
        bpy.context.view_layer.update()
        world = t.matrix_world.copy()
        inv = world.inverted()
        for v in t.data.vertices:
            p = world @ v.co
            if flat and p.z < 0.12:
                g = (0.12 - p.z) / 0.15
                p.x += (p.x - x - off) * 0.55 * g
                p.y += (p.y - y) * 0.10 * g
            p.z = max(p.z, 0.0)
            v.co = inv @ p


def axle(y, z, half, ball=True):
    cyl(0.035, 2 * half, (0, y, z), DARK, (0, pi / 2, 0), 12)
    if ball:
        turn([(0, -0.10), (0.06, -0.09), (0.12, -0.03), (0.12, 0.03), (0.06, 0.09), (0, 0.10)], DARK, (0, y, z), (pi / 2, 0, 0), 16)


def headlamp(p, r=0.09, rim=CHROME, lens="MAT_CarLens", tilt=0.0):
    """Far rodó amb cassoleta, cèrcol i vidre bombat, mirant cap a +Y."""
    rot = (radians(-90) + tilt, 0, 0)
    turn([(0, -0.07), (r * 0.9, -0.07), (r * 1.14, -0.01), (r * 1.16, 0.008), (r * 1.08, 0.018), (r * 0.98, 0.014), (r * 0.94, 0.002), (0, 0.0)], rim, p, rot, 22)
    turn([(0, 0.032), (r * 0.5, 0.027), (r * 0.85, 0.013), (r * 0.955, 0.004), (0, 0.003)], lens, p, rot, 18)


def tail(body, x, z, w=0.10, h=0.24, face="B"):
    """Pilot vertical de tres colors sobre base cromada."""
    p, n = body.at(face, x, z)
    a = 0.55 * (n.x / max(0.3, abs(n.y)))
    with group((p.x, p.y, p.z), (0, 0, a)):
        box((w + 0.02, 0.04, h + 0.02), (0, 0.004, 0), CHROME, 0.012)
        box((w, 0.045, h * 0.62), (0, -0.006, -h * 0.17), "MAT_CarTail", 0.014)
        box((w, 0.045, h * 0.32), (0, -0.006, h * 0.32), "MAT_CarAmber", 0.014)


def handle(body, face, u, v, mat=CHROME, w=0.13):
    p, n = body.at(face, u, v)
    s = 1 if n.x > 0 else -1
    if face in "RL":
        with group(p, (0, 0, s * pi / 2)):
            _handle(mat, w)
    else:
        with group(p, (0, 0, pi if n.y > 0 else 0)):
            _handle(mat, w)


def _handle(mat, w):
    box((0.035, 0.012, 0.045), (-w * 0.38, -0.002, 0), mat, 0.005)
    pipe([(-w * 0.38, 0.0, 0), (-w * 0.38, -0.034, 0), (w * 0.5, -0.030, 0), (w * 0.5, -0.008, 0)], 0.0085, mat, 0.02, 8, 3)


def hinge(body, face, u, v):
    p, n = body.at(face, u, v)
    cyl(0.011, 0.085, p + n * 0.007, body.paint, segs=8)


def mirror(body, face, u, v, out=0.20, rise=0.12, mat=CHROME, big=False):
    """Retrovisor de braç corbat."""
    s = 1 if face == "R" else -1
    p = body.on(face, u, v, -0.004)
    q = Vector((p.x + s * out, p.y + 0.05, p.z + rise))
    pipe([p, (p.x + s * out * 0.7, p.y + 0.05, p.z + 0.02), q], 0.008, mat, 0.05, 8, 3)
    h = 0.24 if big else 0.13
    box((0.15, 0.035, h), (q.x, q.y - 0.008, q.z + 0.02), mat, 0.016, (0, 0, s * 0.12), 3)
    box((0.13, 0.006, h - 0.02), (q.x - s * 0.002, q.y - 0.026, q.z + 0.02), "MAT_CarSteel", 0.002, (0, 0, s * 0.12))


def wiper(body, x0, z0, x1, z1):
    a, b = body.on("F", x0, z0, 0.008), body.on("F", x1, z1, 0.016)
    cyl(0.012, 0.03, a, IRON, (pi / 2, 0, 0), 10)
    bar(a + Vector((0, 0.012, 0)), b, 0.007, 0.006, IRON, 0.0)
    d = (b - a).normalized() * 0.17
    c, e = body.on("F", b.x - d.x, b.z - d.z, 0.014), body.on("F", b.x + d.x, b.z + d.z, 0.014)
    bar(c, e, 0.008, 0.012, RUBBER, 0.0)


def bumper(y, z, half, front, mat=CHROME, h=0.06, wrap=0.26, bow=0.05):
    """Para-xocs corbat que gira cap als costats."""
    s = 1 if front else -1
    pts = [(-half, y - s * wrap), (-half + 0.004, y - s * 0.10), (-half + 0.06, y - s * 0.025), (-half * 0.62, y + s * bow * 0.5), (0, y + s * bow),
           (half * 0.62, y + s * bow * 0.5), (half - 0.06, y - s * 0.025), (half - 0.004, y - s * 0.10), (half, y - s * wrap)]
    path = catmull(pts, 3)
    sec = [(0.0, -h), (0.018, -h * 0.88), (0.03, -h * 0.4), (0.026, 0.0), (0.03, h * 0.4), (0.018, h * 0.88), (0.0, h), (-0.008, 0.0)]
    rings = []
    for i, p in enumerate(path):
        d = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
        n = Vector((d.y, -d.x)) * (-s)
        rings.append([(p.x + n.x * a, p.y + n.y * a, z + b) for a, b in sec])
    obj = loft(rings, "ParaXocs", mat)
    L._shade(obj, 40)
    add(obj)
    for q in (-1, 1):
        bar((q * half * 0.5, y - s * 0.25, z - 0.01), (q * half * 0.5, y + s * bow * 0.6, z - 0.01), 0.04, 0.05, DARK)


def plate(p, front=True, w=0.42, h=0.115):
    box((w + 0.02, 0.012, h + 0.02), p, DARK, 0.003)
    box((w, 0.012, h), (p[0], p[1] + (0.005 if front else -0.005), p[2]), "MAT_SignWhite", 0.003)


def seats(y, z, w=0.50, xs=(-0.42, 0.42), mat=SEAT, back=0.55, burnt=False):
    """Seients davanters mirant cap a +Y sobre peu de xapa."""
    for i, x in enumerate(xs):
        if burnt:
            for a in range(4):
                pipe([(x - w / 2 + 0.02, y - 0.2 + a * 0.13, z + 0.05), (x + w / 2 - 0.02, y - 0.2 + a * 0.13, z + 0.05)], 0.006, mat, 0, 5, 1)
                pipe([(x - w / 2 + 0.06 + a * (w - 0.12) / 3, y - 0.24, z + 0.05), (x - w / 2 + 0.06 + a * (w - 0.12) / 3, y - 0.36, z + back)], 0.006, mat, 0, 5, 1)
            pipe([(x - w / 2, y + 0.24, z + 0.05), (x - w / 2, y - 0.24, z + 0.05), (x - w / 2 + 0.03, y - 0.37, z + back), (x + w / 2 - 0.03, y - 0.37, z + back),
                  (x + w / 2, y - 0.24, z + 0.05), (x + w / 2, y + 0.24, z + 0.05), (x - w / 2 + 0.01, y + 0.24, z + 0.05)], 0.011, mat, 0.06, 7, 3)
            box((w * 0.8, 0.36, 0.06), (x, y, z - 0.01), mat, 0.01)
            continue
        cushion((w, 0.48, 0.15), (x, y, z + 0.06), mat, 0.22, (radians(4), 0, 0), 0.05, 0.004, 6, None, i, 0.02)
        cushion((w, back, 0.12), (x, y - 0.28, z + 0.08 + back / 2), mat, 0.25, (radians(76), 0, 0), 0.05, 0.004, 6, None, i + 3)
        box((w * 0.84, 0.40, 0.10), (x, y, z - 0.035), DARK, 0.01)


def dash(y, z, half, wheel_x=-0.42, r=0.205, lean=62, mat=DARK, steer=RUBBER, reach=0.26):
    """Quadre de comandaments amb rellotge, volant i palanca."""
    ys = [(-0.06, -0.13), (0.10, -0.15), (0.13, 0.05), (0.05, 0.10), (-0.06, 0.08), (-0.10, 0.03)]
    obj = loft([[(x, y + a, z + b) for a, b in ys] for x in (-half, -half * 0.5, 0, half * 0.5, half)], "Quadre", mat)
    L._shade(obj, 30)
    add(obj)
    c = Vector((wheel_x, y - reach, z + 0.10))
    tilt = radians(90 - lean)
    turn([(0, 0), (0.055, 0), (0.06, 0.02), (0.05, 0.03), (0, 0.03)], CHROME, (wheel_x, y - 0.115, z + 0.055), (radians(75), 0, 0), 16)
    rot = (radians(90 - lean), 0, 0)
    ring(r, 0.012, c, steer, rot, 28, 6)
    m = Matrix.Rotation(rot[0], 3, "X")
    for a in (0.0, 2.5, -2.5):
        bar(c - m @ Vector((0, 0, 0.02)), c + m @ Vector((sin(a) * r, -cos(a) * r, 0)), 0.018, 0.008, steer)
    cyl(0.032, 0.05, c - m @ Vector((0, 0, 0.012)), steer, rot, 14)
    pipe([c - m @ Vector((0, 0, 0.02)), (wheel_x, y + 0.02, z - 0.10)], 0.017, mat, 0, 8, 1)


def lever(x, y, z, h=0.36):
    pipe([(x, y, z), (x, y + 0.02, z + h * 0.6), (x + 0.02, y - 0.04, z + h)], 0.007, CHROME, 0.08, 7, 3)
    turn([(0, 0), (0.014, 0.004), (0.021, 0.022), (0.013, 0.040), (0, 0.043)], RUBBER, (x + 0.02, y - 0.04, z + h - 0.01), segs=12)
    turn([(0.045, 0), (0.035, 0.03), (0.012, 0.06), (0, 0.06)], RUBBER, (x, y, z - 0.005), segs=12)


def underbody(y0, y1, z, exhaust=True, half=0.40):
    for s in (-1, 1):
        box((0.07, y1 - y0, 0.11), (s * half, (y0 + y1) / 2, z), DARK, 0.008)
    for i in range(4):
        box((2 * half, 0.06, 0.07), (0, y0 + 0.2 + (y1 - y0 - 0.4) * i / 3, z), DARK, 0.006)
    if exhaust:
        pipe([(0.2, 0.5, z - 0.04), (0.24, -0.4, z - 0.05), (0.30, y0 + 0.3, z - 0.05), (0.32, y0 - 0.02, z - 0.05)], 0.022, "MAT_Rust", 0.1, 10, 3)
        turn([(0, -0.24), (0.06, -0.24), (0.075, -0.21), (0.075, 0.21), (0.06, 0.24), (0, 0.24)], "MAT_Rust", (0.27, 0.0, z - 0.05), (pi / 2, 0, 0), 16)


def lettering(body, text, face, u, v, h, mat, off=0.005, weight=0.0):
    """Lletres pintades que segueixen la xapa."""
    cu = bpy.data.curves.new("Text", "FONT")
    cu.body, cu.size, cu.resolution_u, cu.offset = text, h, 2 if h > 0.25 else 1, weight
    cu.align_x, cu.align_y = "CENTER", "CENTER"
    tmp = bpy.data.objects.new("Text", cu)
    bpy.context.scene.collection.objects.link(tmp)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(tmp.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(tmp, do_unlink=True)
    s = 1 if face in "RB" else -1
    for vert in me.vertices:
        p, n = body.at(face, u + s * vert.co.x, v + vert.co.y)
        vert.co = p + n * off
    me.materials.clear()
    obj = bpy.data.objects.new("Lletres", me)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    me.update()
    want = body.at(face, u, v)[1]
    if sum((q.normal.dot(want) * q.area for q in me.polygons)) < 0:
        me.flip_normals()
    return add(obj)


def curtain(body, face, u0, u1, z0, z1, mat, inset=0.055, folds=7, sag=0.0):
    """Cortineta prisada darrere d'una finestra lateral."""
    from furn_lib import sheet

    def fn(a, b):
        z = z0 + (z1 - z0) * b
        u = u0 + (u1 - u0) * (a + (0.5 - a) * sag * (1 - b))
        return body.on(face, u, z, -inset - 0.012 * (1 + sin(a * folds * tau)) * (1.0 - 0.4 * b))
    sheet(fn, folds * 6, 4, 0.002, mat)
    pipe([body.on(face, u0, z1, -inset - 0.012), body.on(face, u1, z1, -inset - 0.012)], 0.004, CHROME, 0, 6, 1)


# --- Càrrega ------------------------------------------------------------------

def crate(size, loc, rot=0.0, mat="MAT_FnPine", lid=False):
    """Caixa de fusta de llistons."""
    sx, sy, sz = size
    with group(loc, (0, 0, rot)):
        box((sx - 0.02, sy - 0.02, 0.012), (0, 0, 0.012), mat, 0.0)
        n = max(2, int(sz / 0.10))
        gap = sz / n
        for i in range(n):
            z = gap * (i + 0.5)
            for s in (-1, 1):
                box((sx, 0.012, gap - 0.018), (0, s * (sy / 2 - 0.006), z), mat, 0.0)
                box((0.012, sy - 0.026, gap - 0.018), (s * (sx / 2 - 0.007), 0, z), mat, 0.0)
        for a in (-1, 1):
            for b in (-1, 1):
                box((0.03, 0.03, sz - 0.006), (a * (sx / 2 - 0.029), b * (sy / 2 - 0.028), sz / 2), mat, 0.0)
        if lid:
            m = max(2, int(sy / 0.11))
            for i in range(m):
                box((sx + 0.004, sy / m - 0.012, 0.012), (0, -sy / 2 + sy * (i + 0.5) / m, sz + 0.007), mat, 0.0)


def drum(x, y, z, r=0.285, h=0.86, mat="MAT_FnRust", lay=False):
    prof = [(0, 0.012), (r - 0.02, 0.012), (r - 0.015, 0), (r, 0.004), (r, 0.03), (r - 0.004, h * 0.32), (r + 0.010, h * 0.335), (r - 0.004, h * 0.35),
            (r - 0.004, h * 0.65), (r + 0.010, h * 0.665), (r - 0.004, h * 0.68), (r, h - 0.03), (r, h - 0.004), (r - 0.015, h), (r - 0.02, h - 0.014), (0, h - 0.014)]
    turn(prof, mat, (x, y, z), (0, pi / 2, 0) if lay else (0, 0, 0), 28)


def sack(x, y, z, rot=0.0, mat="MAT_RvBurlap", size=(0.62, 0.40, 0.20), seed=0, tilt=0.0):
    cushion(size, (x, y, z + size[2] / 2), mat, 0.35, (tilt, 0, rot), 0.09, 0.012, 8, None, seed)


# Materials gairebé iguals que s'unifiquen, per ordre, només si la peça en té massa.
SPARE = [("MAT_Rust", STEEL), ("MAT_FnTape", "MAT_FnCard"), ("MAT_FnInk", DARK), ("MAT_FnBakelite", RUBBER), ("MAT_RvGlassRed", "MAT_FnGlassGreen"),
         ("MAT_RvGlassPane", GLASS), ("MAT_FnPaper", "MAT_SignWhite"), ("MAT_RvRope", "MAT_RvBurlap"), ("MAT_RvPlasticWhite", "MAT_FnSheet"), (IRON, DARK),
         ("MAT_RvCarGrey", CHROME), ("MAT_FnOak", "MAT_FnCard"), ("MAT_FnLeather", "MAT_RvPaintMaroon"), ("MAT_RvPaintNavy", "MAT_FnRust")]


def tidy(limit=17):
    """Deixa la peça dins del màxim de materials."""
    for old, new in SPARE:
        used = {m.name for o in P for m in o.data.materials}
        if len(used) <= limit:
            return
        if old in used and new in used:
            for o in P:
                if len(o.data.materials) == 1 and o.data.materials[0].name == old:
                    L._assign(o, new)


def slim(limit=29000):
    """Alleugereix coixins, pneumàtics, gomes i tubs quan la peça passa del pressupost."""
    size = lambda o: sum(len(q.vertices) - 2 for q in o.data.polygons)
    soft = [o for o in P if o.name.split(".")[0] in ("Coixi", "Tub", "Goma", "ParaXocs", "Lathe", "Tira", "Tela") and size(o) > 150]
    total, room = sum(map(size, P)), sum(map(size, soft))
    if total <= limit:
        return
    ratio = max(0.5, 1.0 - (total - limit) / max(1, room))
    for o in soft:
        mod = o.modifiers.new("Alleuger", "DECIMATE")
        mod.ratio = ratio
        L._apply_mods(o)
        L._shade(o, 45.0)


def made(assets):
    """Embolcalla les funcions d'un mòdul perquè acabin amb `tidy`."""
    def wrap(fn):
        def run():
            fn()
            tidy()
            slim()
            for o in P:
                if o.data.validate():
                    print("AVIS malla corregida:", o.name)
        return run
    return {k: (wrap(v[0]),) + tuple(v[1:]) for k, v in assets.items()}
