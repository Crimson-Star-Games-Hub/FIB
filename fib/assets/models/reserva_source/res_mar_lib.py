"""Ajudants de les peces de mar: bucs per loft, cordes, veles, rems i membres de tela."""
import random
from math import cos, pi, sin, tau

import bpy
from mathutils import Matrix, Vector, noise

import mansion_builder_lib as L
import bmesh
from furn_lib import P, add, box, cyl, pipe, ring
from furn_lib import turn as _turn
from pilot_car import catmull, loft, new_object

ROPE, RUST, IRON, BRASS = "MAT_RvRope", "MAT_FnRust", "MAT_RvCastIron", "MAT_FnBrass"
GREY, PINE = "MAT_RvWoodGrey", "MAT_FnPine"


def solid(rings, mat, angle=35.0):
    o = loft(rings, "Cos", mat)
    L._shade(o, angle)
    return add(o)


def turn(profile, mat, loc=(0, 0, 0), rot=(0, 0, 0), segs=24, angle=40.0, smooth=0):
    """Torn de `furn_lib`; un perfil tancat (primer punt = últim) fa un anell buit, sense tapes."""
    a, b = profile[0], profile[-1]
    if a[0] < 1e-6 or abs(a[0] - b[0]) + abs(a[1] - b[1]) > 1e-6:
        return _turn(profile, mat, loc, rot, segs, angle, smooth)
    bm, n = bmesh.new(), len(profile) - 1
    rows = [[bm.verts.new((r * cos(tau * i / segs), r * sin(tau * i / segs), z)) for i in range(segs)] for r, z in profile[:-1]]
    for j in range(n):
        for i in range(segs):
            k = (i + 1) % segs
            bm.faces.new((rows[j][i], rows[j][k], rows[(j + 1) % n][k], rows[(j + 1) % n][i]))
    o = new_object(bm, "Anell", mat)
    L._shade(o, angle)
    o.location, o.rotation_euler = loc, rot
    return add(o)


def drop(sink=0.0, start=0):
    """Baixa o aixeca tot el conjunt fins que toca z = 0."""
    bpy.context.view_layer.update()
    low = min((o.matrix_world @ v.co).z for o in P[start:] for v in o.data.vertices)
    for o in P[start:]:
        o.matrix_world = Matrix.Translation((0, 0, -low - sink)) @ o.matrix_world
    bpy.context.view_layer.update()


def slim(target=14500, floor=0.40):
    """Alleuja les peces més denses fins que el conjunt cap al pressupost."""
    count = lambda o: sum(len(q.vertices) - 2 for q in o.data.polygons)
    total = sum(count(o) for o in P)
    heavy = [o for o in P if count(o) > 250]
    big = sum(count(o) for o in heavy)
    if total <= target or not big:
        return
    for o in heavy:
        mod = o.modifiers.new("Alleuger", "DECIMATE")
        mod.ratio = max(floor, 1 - (total - target) / big)
        L._apply_mods(o)
        L._shade(o, 45.0)


def sweep(path, w, d, mat, ref, angle=35.0, taper=None):
    """Llistó de secció aixamfranada al llarg d'un camí; `w` va en la direcció `ref`."""
    path, ref = [Vector(q) for q in path], Vector(ref)
    rows = []
    for i, q in enumerate(path):
        t = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
        side = t.cross(ref)
        side = side.normalized() if side.length > 1e-4 else Vector((1, 0, 0))
        up = side.cross(t).normalized()
        k = 1.0 if taper is None else 1 + (taper - 1) * i / (len(path) - 1)
        a, b, c = w * k / 2, d * k / 2, min(w, d) * k * 0.16
        rows.append([q + up * u + side * v for u, v in ((-a, -b + c), (-a + c, -b), (a - c, -b), (a, -b + c), (a, b - c), (a - c, b), (-a + c, b), (-a, b - c))])
    return solid(rows, mat, angle)


def limb(path, radii, mat, n=14, wr=0.0, freq=14.0, flat=1.0, seed=0, steps=4, angle=80.0, ref=(0, 1, 0)):
    """Volum orgànic al llarg d'un camí, amb radi variable i arrugues."""
    pts = catmull([Vector(q) for q in path], steps)
    rad = [v.x for v in catmull([Vector((r, 0, 0)) for r in radii], steps)]
    side = Vector(ref)
    rows = []
    for i, q in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        side = side - d * side.dot(d)
        side = side.normalized() if side.length > 1e-4 else d.orthogonal().normalized()
        up = d.cross(side)
        r = max(0.0015, rad[i])
        row = []
        for j in range(n):
            a = tau * j / n
            p = q + (side * cos(a) * flat + up * sin(a)) * r
            row.append(p + noise.noise_vector(p * freq + Vector((seed * 3.7, 1, 2))) * wr)
        rows.append(row)
    return solid(rows, mat, angle)


def rope(pts, r=0.012, mat=ROPE, bend=0.12, segs=7, steps=4):
    return pipe(pts, r, mat, bend, segs, steps)


def coil(x, y, z, r, turns, thick, mat=ROPE, seed=0):
    """Corda adujada: volta sobre volta, una mica irregular."""
    pts = []
    n = 18
    for i in range(turns * n + 1):
        a = tau * i / n
        t = i / (turns * n)
        rr = r * (1 - 0.10 * t) + thick * 0.8 * noise.noise(Vector((cos(a) * 1.7, sin(a) * 1.7, t * 5 + seed)))
        pts.append((x + rr * cos(a), y + rr * sin(a), z + thick + thick * 1.55 * i / n + 0.004 * sin(a * 3)))
    pipe(pts, thick, mat, 0.01, 6, 1)


def furled(a, b, r, mat, seed=0, sag=0.05, ties=8):
    """Vela plegada al llarg d'una verga, amb matafions."""
    a, b = Vector(a), Vector(b)
    n = 40
    rows = []
    d = (b - a).normalized()
    s = d.cross(Vector((0, 0, 1))).normalized()
    u = s.cross(d)
    for i in range(n + 1):
        t = i / n
        pinch = 1 - 0.38 * max(0.0, cos(tau * t * ties)) ** 6
        k = r * (0.30 + 0.70 * sin(pi * min(1, max(0, t * 0.94 + 0.03))) ** 0.6) * pinch
        c = a.lerp(b, t) - u * (k * 0.75 + sag * sin(pi * t))
        row = []
        for j in range(14):
            q = tau * j / 14
            f = 1 + 0.20 * noise.noise(Vector((cos(q) * 2.4, sin(q) * 2.4, t * 9 + seed))) + 0.07 * sin(q * 5 + t * 20)
            row.append(c + (s * cos(q) * 0.85 + u * sin(q) * 1.15) * k * f)
        rows.append(row)
    solid(rows, mat, 80.0)
    for i in range(1, ties):
        t = i / ties
        k = r * (0.30 + 0.70 * sin(pi * t) ** 0.6) * 0.66
        c = a.lerp(b, t) - u * (k * 0.75 + sag * sin(pi * t))
        pts = [c + (s * cos(q) * 1.0 + u * (sin(q) * 1.45 + 0.30)) * (k + 0.012) for q in (tau * j / 12 for j in range(13))]
        pipe(pts, 0.006, ROPE, 0.0, 5, 1)


class Hull:
    """Buc: t va de popa (0) a proa (1) i k de la quilla (0) a la regala (1). Proa cap a +Y."""

    def __init__(self, length, beam, depth, stern=0.7, full=0.75, mid=0.42, rake=0.35, bow_up=0.24, stern_up=0.08, double=False, fore=0.30, stern_rake=0.10, vee=1.45):
        self.l, self.b, self.h, self.stern, self.full, self.mid = length, beam / 2, depth, stern, full, mid
        self.rake, self.bu, self.su, self.double, self.fore, self.sr, self.vee = rake, bow_up, stern_up, double, fore, stern_rake, vee

    def ends(self, t):
        return max(0.0, (t - self.mid) / (1 - self.mid)), max(0.0, (self.mid - t) / self.mid)

    def half(self, t):
        f, a = self.ends(t)
        w = (1 - f ** 2.3) ** 0.80 if f else ((1 - a ** 2.5) ** 0.78 if self.double else 1 - (1 - self.stern) * a ** 2)
        return max(0.0, w) * self.b

    def sheer(self, t):
        f, a = self.ends(t)
        return self.h * (1 + self.bu * f ** 2 + self.su * a ** 2)

    def keel(self, t):
        f, a = self.ends(t)
        k = self.fore * self.h * max(0.0, (f - 0.45) / 0.55) ** 2
        return k + (self.fore * self.h * max(0.0, (a - 0.5) / 0.5) ** 2 if self.double else 0.06 * self.h * a ** 2)

    def at(self, t, k, inset=0.0, out=0.0):
        f, a = self.ends(t)
        e = f ** 1.6 if not self.double else max(f, a) ** 1.6
        p = self.full + (self.vee - self.full) * e
        q = max(0.0, min(1.0, k)) * pi / 2
        zf = (1 - cos(q)) ** (0.92 - 0.24 * e)
        x = self.half(t) * sin(q) ** p
        z0 = self.keel(t)
        y = -self.l / 2 + self.l * t - self.rake * (1 - zf) * f ** 2.5
        y += (self.rake * (1 - zf) if self.double else -self.sr * zf + self.sr) * a ** 2.5
        return Vector((max(0.004, x - inset) + out, y, z0 + (self.sheer(t) - z0) * zf + inset * (1 - k)))

    def width(self, t, z, inset=0.0):
        """Mitja mànega interior a l'alçada z."""
        prev = self.at(t, 0, inset)
        for i in range(1, 25):
            q = self.at(t, i / 24, inset)
            if q.z >= z:
                g = (z - prev.z) / max(1e-6, q.z - prev.z)
                return max(0.0, prev.x + (q.x - prev.x) * max(0.0, g))
            prev = q
        return prev.x

    def t_of(self, y):
        return (y + self.l / 2) / self.l

    def band(self, k0, k1, mat, th=0.018, lap=0.010, nt=24, nk=1, t0=0.0, t1=1.0, sides=(-1, 1), angle=30.0):
        """Traca de folre entre dues alçades; la vora de sota surt `lap`."""
        for s in sides:
            rows = []
            for i in range(nt + 1):
                t = t0 + (t1 - t0) * i / nt
                fade = max(0.35, (1 - t) / 0.06) if t > 0.94 else 1.0
                o = [self.at(t, k0 + (k1 - k0) * j / nk, 0.0, lap * (1 - j / nk) * fade) for j in range(nk + 1)]
                q = [self.at(t, k0 + (k1 - k0) * j / nk, th) for j in range(nk, -1, -1)]
                for j, v in enumerate(q):
                    v.x = max(0.0008, v.x - 0.003 * (1 - j / nk))
                rows.append([(s * v.x, v.y, v.z) for v in o + q])
            solid(rows, mat, angle)

    def planks(self, n, mats, th=0.018, lap=0.012, nt=22, gaps=None, only=None):
        """Folre de `n` traques; `gaps` = {(costat, traca): [(t0, t1), ...]} deixa forats."""
        for i in range(n):
            mat = mats(i) if callable(mats) else mats
            for s in (-1, 1):
                if only and not only(s, i):
                    continue
                spans, t = [], 0.0
                for a, b in (gaps or {}).get((s, i), []):
                    spans.append((t, a))
                    t = b
                spans.append((t, 1.0))
                for a, b in spans:
                    if b - a > 0.01:
                        self.band(i / n, min(1.0, (i + 1) / n + 0.012), mat, th, lap, max(3, round(nt * (b - a))), 1, a, b, (s,))

    def stem(self, w, d, mat, top=0.05, out=0.02, t0=0.0):
        """Quilla i roda (i codast, si és de dues proes) en una sola peça."""
        pts = [self.at(t0 + (1 - t0) * i / 16, 0) for i in range(17)] + [self.at(1.0, i / 6) for i in range(1, 7)]
        if self.double:
            pts = [self.at(0.0, i / 6) for i in range(6, 0, -1)] + pts
        pts = [Vector((0, q.y, q.z - out)) for q in pts]
        end = (pts[-1] - pts[-2]).normalized()
        pts.append(pts[-1] + end * (top + out))
        if self.double:
            e0 = (pts[0] - pts[1]).normalized()
            pts.insert(0, pts[0] + e0 * (top + out))
        sweep(pts, w, d, mat, (1, 0, 0))

    def gunwale(self, w, d, mat, dz=0.0, nt=26, t0=0.0, t1=0.992, k=1.0, out=0.0):
        for s in (-1, 1):
            pts = [self.at(t0 + (t1 - t0) * i / nt, k) for i in range(nt + 1)]
            sweep([(s * (q.x + out), q.y, q.z + dz) for q in pts], d, w, mat, (0, 0, 1))

    def frames(self, ts, mat, w=0.035, d=0.030, inset=0.030, top=1.0):
        for t in ts:
            half = [self.at(t, k, inset) for k in [top * i / 7 for i in range(8)]]
            sweep([(-q.x, half[0].y * 0.5 + q.y * 0.5, q.z) for q in reversed(half)] + [(q.x, half[0].y * 0.5 + q.y * 0.5, q.z) for q in half[1:]], w, d, mat, (0, 1, 0))

    def transom(self, mat, th=0.032, grow=0.004, crown=0.0):
        half = [self.at(0, k / 10, -grow) for k in range(11)]
        half[-1].z -= 0.003
        pts = [(-q.x, q.y, q.z) for q in reversed(half)] + [(q.x, q.y, q.z) for q in half[1:]]
        e = half[-1]
        pts += [(e.x * u, e.y, e.z + crown * (1 - u * u)) for u in (0.75, 0.4, 0.0, -0.4, -0.75)] if crown else []
        solid([[(x, y - th * 0.8, z) for x, y, z in pts], [(x, y + th * 0.2, z) for x, y, z in pts]], mat, 30.0)

    def bulkhead(self, t, mat, th=0.02, inset=0.02, top=None):
        half = [self.at(t, k / 10, inset) for k in range(11)]
        z1 = top if top is not None else half[-1].z
        pts = [(q.x, min(q.z, z1)) for q in half]
        y = half[-1].y
        solid([[(-a, yy, b) for a, b in reversed(pts)] + [(a, yy, b) for a, b in pts[1:]] for yy in (y - th / 2, y + th / 2)], mat, 30.0)

    def deck(self, t0, t1, mat, drop_=0.02, camber=0.04, nt=14, th=0.022, inset=0.012, xa=None, xb=None):
        """Coberta bombada; `xa`/`xb` (funcions de t) en retallen una faixa de costat a costat."""
        n = 8
        for s in ((1,) if xa is None else (-1, 1)):
            rows = []
            for i in range(nt + 1):
                t = t0 + (t1 - t0) * i / nt
                z = self.sheer(t) - drop_
                w = max(0.006, self.width(t, z, inset))
                lo = -w if xa is None else min(xa(t), w - 0.004)
                hi = w if xb is None else min(xb(t), w)
                y = self.at(t, 1).y
                top = []
                for j in range(n + 1):
                    x = lo + (hi - lo) * j / n
                    top.append((s * x, y, z + camber * (1 - (x / max(w, 0.05)) ** 2) * min(1, w / 0.4)))
                rows.append(top + [(x, yy, zz - th) for x, yy, zz in reversed(top)])
            solid(rows, mat, 30.0)

    def sole(self, z, t0, t1, mat, pw=0.13, th=0.016, skip=(), seed=0):
        """Panells del fons, posts llargues retallades segons el buc."""
        rng = random.Random(seed)
        m = int(self.b / pw) + 1
        for i in range(-m, m + 1):
            x = i * pw
            ok = [t for t in [t0 + (t1 - t0) * j / 40 for j in range(41)] if self.width(t, z, 0.05) > abs(x) + pw * 0.45]
            if i in skip or len(ok) < 6:
                continue
            a, b = -self.l / 2 + self.l * ok[0], -self.l / 2 + self.l * ok[-1]
            box((pw - 0.010, b - a, th), (x, (a + b) / 2, z + rng.uniform(-0.002, 0.002)), mat, 0.003)

    def thwart(self, y, z, d, mat, th=0.030, inset=0.022):
        w = min(self.width(self.t_of(y - d / 2), z, inset), self.width(self.t_of(y + d / 2), z, inset))
        box((2 * w, d, th), (0, y, z), mat, 0.006)
        return w


def oar(length=2.5, wood=PINE, tip="MAT_RvWoodRed"):
    """Rem al llarg de +Y, amb el puny a l'origen: guió, folre de cuir i pala bombada."""
    limb([(0, 0, 0), (0, 0.13, 0), (0, 0.16, 0), (0, length * 0.3, 0), (0, length * 0.70, 0), (0, length * 0.76, 0)], [0.015, 0.017, 0.024, 0.026, 0.021, 0.018], wood, 10, steps=2)
    cyl(0.031, 0.24, (0, length * 0.29, 0), "MAT_FnLeather", (pi / 2, 0, 0), 12, 0.003)
    ring(0.031, 0.008, (0, length * 0.29 - 0.10, 0), "MAT_FnLeather", (pi / 2, 0, 0), 14, 5)
    b0, b1 = length * 0.72, length

    def blade(u0, u1, mat, grow):
        rows = []
        for i in range(9):
            u = u0 + (u1 - u0) * i / 8
            w = 0.020 + 0.052 * min(1.0, u * 2.6) ** 0.8 * (1 - 0.35 * max(0, (u - 0.93) / 0.07) ** 2)
            c = 0.012 * sin(pi * u)
            y = b0 + (b1 - b0) * u
            th = 0.006 + 0.012 * (1 - u) + grow
            rows.append([((w + grow) * cos(q), y, -c + 0.010 * cos(q) ** 2 + th * sin(q)) for q in (tau * j / 12 for j in range(12))])
        solid(rows, mat, 60.0)
    blade(0.0, 0.72, wood, 0.0)
    blade(0.70, 1.0, tip, 0.0015)


def rowlock(x, y, z, rot=0.0, mat=BRASS):
    """Escàlem de forqueta."""
    cyl(0.009, 0.07, (x, y, z), mat, segs=8)
    c, s = cos(rot), sin(rot)
    pipe([(x + c * a, y + s * a, z + b) for a, b in ((-0.045, 0.10), (-0.040, 0.045), (0, 0.030), (0.040, 0.045), (0.045, 0.10))], 0.008, mat, 0.03, 7, 3)


def fish(length, mat="MAT_RvLead", belly=None, seed=0):
    """Peix ajagut de costat al llarg de +X, amb cua forcada, aletes i ull."""
    l = length
    prof = [(0.0, 0.010), (0.04, 0.045), (0.12, 0.085), (0.28, 0.118), (0.45, 0.112), (0.62, 0.080), (0.78, 0.042), (0.86, 0.026), (0.92, 0.045), (1.0, 0.115)]
    bend = 0.05 * l * (1 if seed % 2 else -1)
    rows = []
    for u, h in prof:
        flat = 0.55 if u < 0.8 else max(0.05, 0.55 - (u - 0.8) * 4)
        c = bend * sin(pi * u)
        cut = 0.05 * l if u == 1.0 else 0.0
        rows.append([((u - 0.5) * l - cut * (1 - abs(sin(q))), c + h * l * sin(q), h * l * flat * (1 + cos(q)) * 0.98 + 0.001) for q in (tau * j / 12 for j in range(12))])
    solid(rows, mat, 70.0)
    for a, b, h, s in ((0.30, 0.55, 0.05, 1), (0.55, 0.70, 0.035, -1), (0.27, 0.36, 0.045, -1)):
        y0 = 0.10 * s * l
        solid([[((u - 0.5) * l + dx, bend * sin(pi * u) + yy, 0.045 * l + dz) for u, yy, dx in ((a, y0 * 0.8, 0), (b, y0 * 0.6, 0), (b, y0 + h * s * l * 0.5, 0.03 * l), (a + 0.05, y0 + h * s * l, 0.03 * l))] for dz in (-0.002, 0.002)], mat, 30.0)
    turn([(0, 0), (0.016 * l, 0), (0.013 * l, 0.006 * l), (0, 0.008 * l)], "MAT_FnBakelite", (-0.40 * l, bend * 0.3 + 0.018 * l, 0.092 * l), segs=10)
