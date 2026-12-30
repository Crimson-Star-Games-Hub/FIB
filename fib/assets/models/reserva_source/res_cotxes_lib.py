"""Carrosseria paramètrica dels cotxes de la reserva.

La carrosseria surt de taules (amplada, capota, faldó, habitacle) passades a seccions de
superel·lipse i unides en un sol volum; vidres, motllures, juntes, fars i rètols es projecten
sobre aquesta superfície (`Shell.on`). L'equipament és a `res_cotxes_fit_lib.py`. Davant del cotxe cap a +Y.
"""

from math import cos, hypot, pi, radians, sin, tau

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

import mansion_builder_lib as L
from furn_lib import add
from furn_lib import turn as solid_turn
from pilot_car import loft, new_object, one_material

PAINT = "MAT_CarPaint"
CHROME, STEEL, DARK, IRON = "MAT_CarChrome", "MAT_RvGalvanized", "MAT_Charcoal", "MAT_Iron"
GLASS, LENS, TAIL, AMBER = "MAT_CarGlass", "MAT_CarLens", "MAT_CarTail", "MAT_CarAmber"
SEAT, RUBBER, WHITE, INK = "MAT_CarSeat", "MAT_Rubber", "MAT_SignWhite", "MAT_FnInk"


# --- Corbes i polígons --------------------------------------------------------

def tab(points):
    """Interpolació cúbica monòtona (PCHIP): sense ondulacions ni sobrepuigs."""
    xs, vs = [p[0] for p in points], [p[1] for p in points]
    n = len(xs)
    if n == 1:
        return lambda x: vs[0]
    d = [(vs[i + 1] - vs[i]) / (xs[i + 1] - xs[i]) for i in range(n - 1)]
    m = [d[0]] + [0.0 if a * b <= 0 else 2 * a * b / (a + b) for a, b in zip(d, d[1:])] + [d[-1]]

    def at(x):
        if x <= xs[0]:
            return vs[0]
        for i in range(n - 1):
            if x <= xs[i + 1]:
                h = xs[i + 1] - xs[i]
                t = (x - xs[i]) / h
                return (vs[i] * (1 + 2 * t) * (1 - t) ** 2 + m[i] * h * t * (1 - t) ** 2
                        + vs[i + 1] * t * t * (3 - 2 * t) + m[i + 1] * h * t * t * (t - 1))
        return vs[-1]
    return at


_QUARTERS = {}


def quarter(n, m):
    """Quart de superel·lipse amb els punts repartits entre recta i corba."""
    key = (round(n, 2), m)
    if key not in _QUARTERS:
        raw = [(cos(pi / 2 * i / 400) ** (2 / n), sin(pi / 2 * i / 400) ** (2 / n)) for i in range(401)]
        raw[-1] = (0.0, 1.0)
        acc, last = [0.0], None
        for a, b in zip(raw, raw[1:]):
            dx, dy = b[0] - a[0], b[1] - a[1]
            ln = hypot(dx, dy)
            turned = 0.0
            if last and ln > 1e-9:
                turned = abs((last[0] * dy - last[1] * dx) / max(1e-12, hypot(*last) * ln))
            last = (dx, dy)
            acc.append(acc[-1] + ln + 0.9 * min(turned, 0.5))
        out, k = [], 0
        for i in range(m + 1):
            want = acc[-1] * i / m
            while k < 399 and acc[k + 1] < want:
                k += 1
            t = (want - acc[k]) / max(1e-9, acc[k + 1] - acc[k])
            out.append((raw[k][0] + (raw[k + 1][0] - raw[k][0]) * t, raw[k][1] + (raw[k + 1][1] - raw[k][1]) * t))
        out[0], out[-1] = (1.0, 0.0), (0.0, 1.0)
        _QUARTERS[key] = out
    return _QUARTERS[key]


def ccw(pts):
    area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(pts, pts[1:] + pts[:1]))
    return list(pts) if area > 0 else list(reversed(pts))


def grow(pts, d):
    """Engreixa (o aprima) un polígon tancat."""
    pts = ccw(pts)
    out = []
    for a, b, c in zip(pts[-1:] + pts[:-1], pts, pts[1:] + pts[:1]):
        u, v = Vector((b[0] - a[0], b[1] - a[1])).normalized(), Vector((c[0] - b[0], c[1] - b[1])).normalized()
        n0, n1 = Vector((u.y, -u.x)), Vector((v.y, -v.x))
        k = (n0 + n1) / max(0.35, 1 + n0.dot(n1))
        out.append((b[0] + k.x * d, b[1] + k.y * d))
    return out


def rounded(pts, r, k=3):
    pts = ccw(pts)
    out = []
    for a, b, c in zip(pts[-1:] + pts[:-1], pts, pts[1:] + pts[:1]):
        a, b, c = Vector(a), Vector(b), Vector(c)
        q = min(r, (a - b).length * 0.45, (c - b).length * 0.45)
        p0, p1 = b + (a - b).normalized() * q, b + (c - b).normalized() * q
        for i in range(k + 1):
            t = i / k
            out.append(tuple(p0 * (1 - t) ** 2 + b * 2 * t * (1 - t) + p1 * t * t))
    return out


def dense(pts, step=0.07, closed=True):
    out = []
    for a, b in zip(pts, pts[1:] + (pts[:1] if closed else [])):
        n = max(1, int(hypot(b[0] - a[0], b[1] - a[1]) / step + 0.5))
        out += [(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n) for i in range(n)]
    return out if closed else out + [pts[-1]]


def inside(p, poly):
    hit = False
    for a, b in zip(poly, poly[1:] + poly[:1]):
        if (a[1] > p[1]) != (b[1] > p[1]) and p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]:
            hit = not hit
    return hit


# --- Booleans i malles --------------------------------------------------------

def volume(obj):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    v = abs(bm.calc_volume(signed=True))
    bm.free()
    return v


def boolean(target, tool, op="DIFFERENCE", keep=False):
    """Tall comprovat: si el resultat perd volum de més, es repeteix amb un altre solucionador."""
    bpy.context.view_layer.update()
    before, own = volume(target), volume(tool)
    source = target.data.copy()
    for solver, nudge in (("EXACT", 0.0), ("MANIFOLD", 0.0), ("EXACT", 0.0007), ("MANIFOLD", 0.0013), ("FLOAT", 0.0021)):
        if nudge:
            tool.location += Vector((nudge, nudge * 0.7, nudge * 0.4))
        mod = target.modifiers.new("Tall", "BOOLEAN")
        mod.operation, mod.solver, mod.object = op, solver, tool
        L._apply_mods(target)
        v = volume(target)
        good = {"DIFFERENCE": before - own * 1.02 - 1e-5 <= v <= before * 1.001 and v > 1e-6,
                "INTERSECT": 1e-7 < v <= min(before, own) * 0.93,
                "UNION": max(before, own) * 0.995 <= v <= (before + own) * 1.001}[op]
        if good:
            break
        target.data = source.copy()
    else:
        print("RESERVA AVIS: tall sense bon resultat", op, tool.name, round(before, 4), round(own, 4), round(v, 4))
    if not keep:
        bpy.data.objects.remove(tool, do_unlink=True)
    one_material(target)


def prism(points, axis, lo, hi):
    at = {"x": lambda u, v, w: (w, u, v), "y": lambda u, v, w: (u, w, v), "z": lambda u, v, w: (u, v, w)}[axis]
    return loft([[at(u, v, lo) for u, v in points], [at(u, v, hi) for u, v in points]], "Tallador", PAINT)


def duplicate(obj):
    new = obj.copy()
    new.data = obj.data.copy()
    bpy.context.scene.collection.objects.link(new)
    return new


def tube(rings, mat, name="Tira"):
    """Anells units en cercle tancat (sense tapes)."""
    bm = bmesh.new()
    rows = [[bm.verts.new(p) for p in r] for r in rings]
    n = len(rows[0])
    for a, b in zip(rows, rows[1:] + rows[:1]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    return new_object(bm, name, mat)


def turn(profile, mat, loc=(0, 0, 0), rot=(0, 0, 0), segs=24, angle=40.0):
    """Com `furn_lib.turn`, però un perfil que no toca l'eix fa una anella sense tapes."""
    if min(profile[0][0], profile[-1][0]) < 1e-6:
        return solid_turn(profile, mat, loc, rot, segs, angle)
    obj = tube([[(r * cos(tau * i / segs), r * sin(tau * i / segs), z) for r, z in profile] for i in range(segs)], mat, "Anella")
    obj.location, obj.rotation_euler = loc, rot
    L._shade(obj, angle)
    return add(obj)


def sweep(pts, normals, section, mat, closed=False, angle=40.0):
    """Perfil `section` (de costat, cap enfora) seguint una línia sobre la xapa."""
    rings, n = [], len(pts)
    for i in range(n):
        a = pts[i - 1] if i or closed else pts[0]
        b = pts[(i + 1) % n] if i < n - 1 or closed else pts[-1]
        t = (b - a).normalized()
        nn = (normals[i] - t * normals[i].dot(t)).normalized()
        s = t.cross(nn)
        rings.append([pts[i] + s * u + nn * v for u, v in section])
    obj = tube(rings, mat) if closed else loft(rings, "Tira", mat)
    L._shade(obj, angle)
    return obj


def bead(w, h, sink=0.003, thin=False):
    if thin:
        return [(-w / 2, -sink), (-w * 0.32, h), (w * 0.32, h), (w / 2, -sink)]
    return [(-w / 2, -sink), (-w / 2, h * 0.55), (-w * 0.28, h), (w * 0.28, h), (w / 2, h * 0.55), (w / 2, -sink)]


# --- La carrosseria -----------------------------------------------------------

DIRS = {"L": (Vector((1, 0, 0)), lambda u, v: Vector((-3, u, v))), "R": (Vector((-1, 0, 0)), lambda u, v: Vector((3, u, v))),
        "F": (Vector((0, -1, 0)), lambda u, v: Vector((u, 6, v))), "B": (Vector((0, 1, 0)), lambda u, v: Vector((u, -6, v))),
        "T": (Vector((0, 0, -1)), lambda u, v: Vector((u, v, 5)))}
# Cap on creix el text vist de cara.
READ = {"L": -1, "R": 1, "F": -1, "B": 1, "T": 1}


class Shell:
    def __init__(self, paint=PAINT, **k):
        self.paint, self.k = paint, k
        for name in ("width", "deck", "sill", "waist", "upper", "lower"):
            setattr(self, name, tab(k[name]))
        self.y0, self.y1 = k["width"][0][0], k["width"][-1][0]
        self.axles, self.wr = k["axles"], k["wheel"]
        self.floor = k.get("floor", 0.30)
        self.cab = k.get("cab")
        if self.cab:
            rows = self.cab["rows"]
            self.cf, self.cr, self.ch = (tab([(r[0], r[i]) for r in rows]) for i in (1, 2, 3))
            self.belt, self.rail = self.cab["glass"]
        self.shell = self._hull()

    def _hull(self):
        k = self.k
        span = self.y1 - self.y0
        edge = [0.0, 0.012, 0.035, 0.07, 0.12, 0.18]
        n = 24
        ys = [self.y0 + e for e in edge] + [self.y0 + 0.18 + (span - 0.36) * i / n for i in range(1, n)] + [self.y1 - e for e in reversed(edge)]
        ns, nl, ts, tl = k.get("nose", (0.10, 0.0)) + k.get("tail", (0.08, 0.0))
        rings = []

        def place(x, y, z, w):
            f, r = max(0.0, 1 - (self.y1 - y) / 0.75) ** 2, max(0.0, 1 - (y - self.y0) / 0.75) ** 2
            q = (x / max(w, 0.2)) ** 2
            return (x, y - f * (ns * q + nl * (z - 0.55)) + r * (ts * q + tl * (z - 0.55)), z)
        for y in ys:
            w, top, sill, waist = self.width(y), self.deck(y), self.sill(y), self.waist(y)
            tuck, tumble = k.get("tuck", 0.07), k.get("tumble", 0.05)
            low, up = quarter(self.lower(y), 6), quarter(self.upper(y), 11)
            half = [(w * c * (1 - tuck * s * s), waist - (waist - sill) * s) for c, s in reversed(low[1:])]
            half += [(w + k.get("crease", 0.004), waist)]
            half += [(w * c * (1 - tumble * s * s), waist + (top - waist) * s) for c, s in up[1:]]
            pts = half + [(-x, z) for x, z in reversed(half[1:-1])]
            rings.append([place(x, y, z, w) for x, z in pts])
        for end, first in ((rings[0], True), (rings[-1], False)):
            c = Vector((0, sum(p[1] for p in end) / len(end), sum(p[2] for p in end) / len(end)))
            for f in (0.72, 0.36, 0.10):
                new = [tuple(c + (Vector(p) - c) * f) for p in end]
                new = [(p[0], self._cap_y(end, p, c), p[2]) for p in new]
                rings.insert(0, new) if first else rings.append(new)
        body = loft(rings, "Carrosseria", self.paint)
        for f in k.get("fenders", ()):
            for s in (-1, 1):
                boolean(body, self._fender(f, s), "UNION")
        if self.cab:
            boolean(body, self._cabin(0.0), "UNION")
        self._ref(body)
        return body

    @staticmethod
    def _cap_y(end, p, c):
        """La tapa continua la curvatura de la vora."""
        near = sorted(end, key=lambda q: (q[0] - p[0]) ** 2 + 0.2 * (q[2] - p[2]) ** 2)[:3]
        return sum(q[1] for q in near) / 3

    def _fender(self, f, s):
        t = [tab([(r[0], r[i]) for r in f]) for i in (1, 2, 3, 4)]
        ya, yb = f[0][0], f[-1][0]
        rings = []
        for i in range(21):
            u = 0.5 - 0.5 * cos(pi * i / 20)
            y = ya + (yb - ya) * u
            x, hw, lo, hi = (g(y) for g in t)
            pts = []
            q = quarter(2.5, 5)
            mid = lo + (hi - lo) * 0.45
            loop = [(c, d) for c, d in q[:-1]] + [(-c, d) for c, d in reversed(q[1:])] + [(-c, -d) for c, d in q[:-1]] + [(c, -d) for c, d in reversed(q[1:])]
            for c, d in loop:
                pts.append((s * (x + hw * c), y, mid + (hi - mid if d > 0 else mid - lo) * d))
            rings.append(pts)
        return loft(rings, "Aleta", self.paint)

    def _cab_ring(self, z, inset, zz=None):
        """Anell de l'habitacle a la cota `z`; al sostre s'estreny amb `inset` i puja a `zz`."""
        cab, m = self.cab, 8
        h, slim = self.ch(z) - inset, 1.0
        if zz is not None:  # sostre curt: que la volta no es pleg'ui sobre ella mateixa
            slim = min(1.0, 0.5 * (self.cf(z) - self.cr(z)) / self.ch(z))
        f, r = self.cf(z) - inset * slim, self.cr(z) + inset * slim
        cy, bow = 0.5 * (f + r), cab.get("bow", 0.05)
        z = z if zz is None else zz
        fy, ry = max(0.05, f + inset * slim - cy), max(0.05, cy - r + inset * slim)
        q = quarter(cab.get("n", 5.0), m)
        quad = [(c, s) for c, s in q[:-1]]
        loop = quad + [(-c, s) for c, s in reversed(q[1:])] + [(-c, -s) for c, s in quad] + [(c, -s) for c, s in reversed(q[1:])]
        out = []
        lo, hi = cab["rows"][0][0], cab["rows"][-1][0]
        for c, s in loop:
            y = cy + (f - cy) * s if s >= 0 else cy + (cy - r) * s
            y += (bow if s > 0 else -bow * 0.7) * (1 - c * c) * abs(s) ** 3 - (bow if s > 0 else -bow * 0.7) * abs(s) ** 3
            t = max(0.0, min(1.2, (z - lo) / (hi - lo)))
            e = (y - cy) / (fy if s >= 0 else ry)
            out.append((h * c, y, z - cab.get("crown", 0.03) * e * e * t * t))
        return out

    def _cabin(self, inset):
        cab = self.cab
        lo, hi = cab["rows"][0][0], cab["rows"][-1][0]
        rings = [self._cab_ring(lo + (hi - lo) * i / 6, inset) for i in range(7)]
        reach = self.ch(hi) * 0.86
        height = cab.get("dome", 0.07)
        if inset:
            height -= 0.022
        for g in (0.012, 0.035, 0.075, 0.14, 0.24, 0.36, reach):
            if g <= reach:
                rings.append(self._cab_ring(hi, inset + g, hi + height * (1 - (1 - g / reach) ** 2.8)))
        bm = bmesh.new()
        rows = [[bm.verts.new(p) for p in r] for r in rings]
        n = len(rows[0])
        for a, b in zip(rows, rows[1:]):
            for i in range(n):
                bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
        q = n // 4
        for row in (rows[0], rows[-1]):
            pairs = [(row[(q - i) % n], row[(q + i) % n]) for i in range(2 * q + 1)]
            for (a, b), (c, d) in zip(pairs, pairs[1:]):
                bm.faces.new([v for v in dict.fromkeys((a, b, d, c))])
        return new_object(bm, "Habitacle", self.paint)

    def _ref(self, obj):
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        self.bvh = BVHTree.FromBMesh(bm)
        bm.free()

    # --- Projecció ---
    def on(self, side, u, v):
        """Punt i normal de la xapa vista des de L, R, F, B o T."""
        ray, start = DIRS[side]
        o = start(u, v)
        p, n, _i, _d = self.bvh.ray_cast(o, ray)
        if p is None:
            p, n, _i, _d = self.bvh.find_nearest(o + ray * 3)
        return p, (n if n.dot(ray) < 0 else -n)

    def line(self, side, pts, w, h, mat, closed=False, lift=0.0, step=0.10, thin=False):
        """Motllura sobre la xapa."""
        hits = [self.on(side, u, v) for u, v in dense(list(pts), step, closed)]
        return add(sweep([p + n * lift for p, n in hits], [n for _p, n in hits], bead(w, h, thin=thin), mat, closed))

    def patch(self, side, poly, lift, thick, mat, r=0.0, nu=6, nv=5):
        """Làmina gruixuda que segueix la xapa: vidres, pilots, franges i plaques."""
        ray = DIRS[side][0]
        poly = rounded(poly, r) if r else ccw(poly)
        lo, hi = min(p[1] for p in poly) + 0.0008, max(p[1] for p in poly) - 0.0008
        bm, top, low = bmesh.new(), [], []
        for j in range(nv + 1):
            v = lo + (hi - lo) * j / nv
            xs = [a[0] + (b[0] - a[0]) * (v - a[1]) / (b[1] - a[1]) for a, b in zip(poly, poly[1:] + poly[:1]) if (a[1] > v) != (b[1] > v)]
            rows = [self.on(side, min(xs) + (max(xs) - min(xs)) * i / nu, v)[0] for i in range(nu + 1)]
            top.append([bm.verts.new(p - ray * lift) for p in rows])
            low.append([bm.verts.new(p - ray * (lift - thick)) for p in rows])
        for g in (top, low):
            for j in range(nv):
                for i in range(nu):
                    bm.faces.new((g[j][i], g[j][i + 1], g[j + 1][i + 1], g[j + 1][i]))
        rim = [(0, i) for i in range(nu)] + [(j, nu) for j in range(nv)] + [(nv, i) for i in range(nu, 0, -1)] + [(j, 0) for j in range(nv, 0, -1)]
        for a, b in zip(rim, rim[1:] + rim[:1]):
            bm.faces.new((top[a[0]][a[1]], top[b[0]][b[1]], low[b[0]][b[1]], low[a[0]][a[1]]))
        obj = new_object(bm, "Lamina", mat)
        L._shade(obj, 35.0)
        return add(obj)

    def text(self, side, body, u, v, size, mat, lift=0.002, flat=None):
        """Rètol pintat; `flat` = coordenada fixa si va sobre una placa."""
        cu = bpy.data.curves.new("Text", "FONT")
        cu.body, cu.size, cu.align_x, cu.align_y, cu.resolution_u = body, size, "CENTER", "CENTER", 2
        tmp = bpy.data.objects.new("Text", cu)
        bpy.context.scene.collection.objects.link(tmp)
        bpy.context.view_layer.update()
        me = bpy.data.meshes.new_from_object(tmp.evaluated_get(bpy.context.evaluated_depsgraph_get()))
        bpy.data.objects.remove(tmp, do_unlink=True)
        ray = DIRS[side][0]
        for vert in me.vertices:
            a, b = u + READ[side] * vert.co.x, v + vert.co.y
            p = self.on(side, a, b)[0] if flat is None else Vector((flat if q == "." else q for q in ((".", a, b) if side in "LR" else (a, ".", b))))
            vert.co = p - ray * lift
        me.update()
        if sum(q.normal.dot(ray) * q.area for q in me.polygons) > 0:
            me.flip_normals()
        obj = bpy.data.objects.new("Text", me)
        bpy.context.scene.collection.objects.link(obj)
        L._assign(obj, mat)
        return add(obj)

    # --- Talls ---
    def groove(self, side, poly, w=0.008, depth=0.020, closed=True, r=0.035):
        """Junta entre dues planxes."""
        ray = DIRS[side][0]
        pts = dense(rounded(poly, r) if closed else poly, 0.11, closed)
        hits = [self.on(side, u, v)[0] for u, v in pts]
        rings, n = [], len(hits)
        for i, p in enumerate(hits):
            a = hits[i - 1] if i or closed else hits[0]
            b = hits[(i + 1) % n] if i < n - 1 or closed else hits[-1]
            t = b - a
            t = (t - ray * t.dot(ray)).normalized()
            s = t.cross(ray) * w / 2
            rings.append([p - s + ray * depth, p + s + ray * depth, p + s - ray * 0.03, p - s - ray * 0.03])
        boolean(self.shell, tube(rings, PAINT) if closed else loft(rings, "Junta", PAINT))

    def side_windows(self, posts=(), front=0.085, rear=0.10, r=0.035):
        """Polígons dels vidres laterals entre muntants [(centre, mig ample)]."""
        zs = [self.belt, 0.5 * (self.belt + self.rail), self.rail]
        cuts = [("f", front)] + [(y, hw) for y, hw in posts] + [("r", rear)]
        out = []
        for a, b in zip(cuts, cuts[1:]):
            fa = [self.cf(z) - a[1] for z in zs] if a[0] == "f" else [a[0] - a[1]] * 3
            fb = [self.cr(z) + b[1] for z in zs] if b[0] == "r" else [b[0] + b[1]] * 3
            out.append([(fa[0], zs[0]), (fb[0], zs[0]), (fb[1], zs[1]), (fb[2], zs[2]), (fa[2], zs[2]), (fa[1], zs[1])])
        return out

    def screen(self, margin=0.09, low=0.0, high=0.0):
        zb, zt = self.belt + low, self.rail - high
        return [(-self.ch(zb) + margin, zb), (self.ch(zb) - margin, zb), (self.ch(zt) - margin, zt), (-self.ch(zt) + margin, zt)]

    def carve(self, sides, front, back, r=0.04):
        """Buida l'habitacle i obre finestres i passos de roda."""
        self.sides, self.front, self.back = sides, front, back
        ya, yb = self.cr(self.belt) + 0.02, self.cf(self.belt) - 0.03
        rings = []
        for i in range(9):
            y = ya + (yb - ya) * i / 8
            w, top, wst = self.width(y) - 0.075, self.deck(y) - 0.065, self.waist(y)
            up = [(w * c * (1 - 0.05 * s * s), wst + (top - wst) * s) for c, s in quarter(self.upper(y), 7)[:-1]]
            cap = self.belt - 0.055
            half = [(w - 0.03, self.floor), (w, self.floor + 0.05)] + [(x, min(z, cap)) for x, z in up]
            rings.append([(x, y, z) for x, z in half] + [(-x, y, z) for x, z in reversed(half)])
        boolean(self.shell, loft(rings, "Tallador", PAINT))
        boolean(self.shell, self._cabin(0.042))
        for poly in sides:
            boolean(self.shell, prism(rounded(poly, r), "x", -1.4, 1.4))
        mid = 0.5 * (self.cf(self.rail) + self.cr(self.rail))
        if front:
            boolean(self.shell, prism(rounded(front, r), "y", mid, self.cf(self.belt) + 0.15))
        if back:
            boolean(self.shell, prism(rounded(back, r), "y", self.cr(self.belt) - 0.15, mid))
        self.arches()

    def arches(self, inner=0.44):
        r = self.k.get("arch", self.wr + 0.055)
        for y in self.axles:
            for s in (-1, 1):
                boolean(self.shell, L.cylinder(r, 0.9, (s * (inner + 0.45), y, self.wr + 0.02), (0, pi / 2, 0), PAINT, segments=44, bevel=0.0))

    def lips(self, w=0.022, h=0.012, mat=None, a0=-2.0, a1=182.0):
        """Vora girada dels passos de roda."""
        r = self.k.get("arch", self.wr + 0.055) + w * 0.4
        for y in self.axles:
            for side in "LR":
                pts = []
                for i in range(21):
                    a = radians(a0 + (a1 - a0) * i / 20)
                    q = (y + r * cos(a), self.wr + 0.02 + r * sin(a))
                    if q[1] > self.sill(q[0]) + 0.03:
                        pts.append(q)
                self.line(side, pts, w, h, mat or self.paint, step=1.0)

    def glaze(self, skip=(), trim=CHROME, w=0.016, r=0.04, mat=GLASS, gone=()):
        """Vidres i juntes de goma o cromades. `skip`: L0, R1, F, B sense vidre; `gone`: ni vidre ni marc (la porta no hi és)."""
        jobs = [(s + str(i), s, p) for i, p in enumerate(self.sides) for s in "LR"]
        jobs += [("F", "F", self.front), ("B", "B", self.back)]
        for key, side, poly in jobs:
            if not poly or key in gone:
                continue
            if key not in skip:
                self.patch(side, grow(poly, 0.008), -0.014, 0.004, mat, nu=8 if side in "FB" else 4, nv=5)
            if trim:
                self.line(side, rounded(grow(poly, w * 0.35), r, 1), w, 0.006, trim, True, step=0.16, thin=True)

    def panel(self, poly, side, hinge, angle, axis="z", depth=0.0):
        """Separa una porta o capó de la carrosseria i el gira sobre la frontissa."""
        ax = {"L": "x", "R": "x", "T": "z", "B": "y"}[side]
        lo, hi = {"L": (-1.4, -0.38), "R": (0.38, 1.4), "T": (0.45, 1.6), "B": (self.y0 - 0.4, self.y0 + depth)}[side]
        leaf = duplicate(self.shell)
        boolean(leaf, prism(rounded(grow(poly, -0.004), 0.035), ax, lo, hi), "INTERSECT")
        if side == "T":
            under = duplicate(self.shell)
            under.location.z = -0.022
            bpy.context.view_layer.update()
            boolean(leaf, under)
        boolean(self.shell, prism(rounded(grow(poly, 0.002), 0.035), ax, lo, hi))
        leaf.matrix_world = Matrix.Translation(hinge) @ Matrix.Rotation(angle, 4, axis.upper()) @ Matrix.Translation(-Vector(hinge))
        bpy.context.view_layer.update()
        return self.finish(leaf)

    def finish(self, obj=None):
        """Neteja i afegeix la xapa a la peça."""
        obj = obj or self.shell
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0004)
        bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=0.0003)
        bm.to_mesh(obj.data)
        bm.free()
        L._shade(obj, 34.0)
        return add(obj)


