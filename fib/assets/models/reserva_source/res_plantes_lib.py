"""Ajudants de vegetació: fulles, brins, tubs i capçades fets d'un cop amb `from_pydata`.

Cada fulla és un volum tancat de 4-8 triangles doblegat pel mig: es veu per les dues
bandes sense textures alfa ni material de doble cara.
"""
import random
from math import acos, cos, pi, sin, sqrt, tau

import bpy
from mathutils import Matrix, Vector, noise

import mansion_builder_lib as L
from furn_lib import add
from pilot_car import catmull

UP = Vector((0, 0, 1))
GREEN, YOUNG, OLIVE, DARK = "MAT_RvLeafGreen", "MAT_RvLeafYoung", "MAT_RvLeafOlive", "MAT_RvLeafDark"
DRY, STRAW, BARK, BROWN, GREYWOOD = "MAT_FnLeafDry", "MAT_RvStraw", "MAT_FnBark", "MAT_RvBarkBrown", "MAT_RvWoodGrey"
SOIL, MOSS, ROCK, CLAY = "MAT_FnSoil", "MAT_RvMoss", "MAT_RvRock", "MAT_FnTerracotta"
RED, PINK, YELLOW, WHITE, PURPLE = ("MAT_RvFlower" + c for c in ("Red", "Pink", "Yellow", "White", "Purple"))


def V(*a):
    return Vector(a[0]) if len(a) == 1 else Vector(a)


def polar(az, elev=0.0, r=1.0):
    return Vector((cos(az) * cos(elev), sin(az) * cos(elev), sin(elev))) * r


def side_of(d, n):
    s = d.cross(n)
    if s.length < 1e-4:
        s = d.cross(Vector((0.31, 0.77, 0.55)))
    return s.normalized()


class Geo:
    """Acumula cares per material; `done()` en fa un objecte per a cadascun."""

    def __init__(self, seed=0):
        self.parts = {}
        self.rng = random.Random(seed)
        self.seed = seed * 7.13

    def put(self, mat, verts, faces):
        vs, fs = self.parts.setdefault(mat, ([], []))
        o = len(vs)
        vs.extend(tuple(v) for v in verts)
        fs.extend(tuple(i + o for i in f) for f in faces)

    def done(self, angle=50.0, floor=True):
        """`floor` aplana el que quedaria sota terra (cada material a la seva cota)."""
        for k, (mat, (vs, fs)) in enumerate(self.parts.items()):
            if floor:
                low = -0.004 - 0.002 * k
                vs = [(a, b, max(c, low)) for a, b, c in vs]
            me = bpy.data.meshes.new("Planta")
            me.from_pydata(vs, [], fs)
            me.validate()
            obj = bpy.data.objects.new("Planta", me)
            bpy.context.scene.collection.objects.link(obj)
            L._assign(obj, mat)
            L._shade(obj, 85.0 if mat == MOSS else angle)
            add(obj)
        self.parts = {}

    # --- atzar
    def u(self, a, b):
        return self.rng.uniform(a, b)

    def dir(self):
        z = self.u(-1, 1)
        a = self.u(0, tau)
        r = sqrt(1 - z * z)
        return Vector((r * cos(a), r * sin(a), z))

    def pick(self, *mats):
        return self.rng.choice(mats)

    # --- fulles
    def leaf(self, mat, p, d, n, l, w, fold=0.22, droop=0.12):
        """Fulla de 4 triangles doblegada pel nervi."""
        d = d.normalized()
        s = side_of(d, n)
        up = s.cross(d)
        m = p + d * l * 0.42
        self.put(mat, (p, m + s * w / 2 + up * w * fold, p + d * l - up * l * droop, m - s * w / 2 + up * w * fold),
                 ((0, 1, 2), (0, 2, 3), (0, 3, 1), (1, 3, 2)))

    def leaf8(self, mat, p, d, n, l, w, fold=0.2, droop=0.2):
        """Fulla gran: sis punts de contorn i nervi enfonsat (8 triangles)."""
        d = d.normalized()
        s = side_of(d, n)
        up = s.cross(d)
        a, b = p + d * l * 0.28, p + d * l * 0.66 - up * l * droop * 0.35
        self.put(mat, (p, a + s * w / 2 + up * w * fold, b + s * w * 0.38 + up * w * fold, p + d * l - up * l * droop,
                       b - s * w * 0.38 + up * w * fold, a - s * w / 2 + up * w * fold),
                 ((0, 1, 2), (0, 2, 3), (0, 3, 4), (0, 4, 5), (0, 5, 1), (1, 5, 4), (1, 4, 2), (2, 4, 3)))

    def lobed(self, mat, p, d, n, outline, size, cup=0.15, droop=0.2, thick=0.03):
        """Fulla de contorn lliure: `outline` és [(al llarg, de través), ...]."""
        d = d.normalized()
        s = side_of(d, n)
        up = s.cross(d)

        def at(a, b, z=0.0):
            return p + (d * a + s * b + up * (cup * abs(b) - droop * a * a + z)) * size
        k = len(outline)
        vs = [at(a, b) for a, b in outline] + [at(0.45, 0, 0.0), at(0.45, 0, -thick - 0.02)]
        self.put(mat, vs, [(i, (i + 1) % k, k) for i in range(k)] + [((i + 1) % k, i, k + 1) for i in range(k)])

    def blade(self, mat, pts, widths, n=UP, thick=0.25, cup=0.15, fleshy=False):
        """Fulla llarga corbada; `fleshy` li fa llom (atzavares i àloes). Acaba en punta."""
        pts = [Vector(q) for q in pts]
        k = 4 if fleshy else 3
        vs, fs = [], []
        s = None
        for i, q in enumerate(pts[:-1]):
            d = (pts[i + 1] - pts[max(i - 1, 0)]).normalized()
            s2 = side_of(d, n)
            s = s2 if s is None or s2.dot(s) > 0 else -s2
            up = s.cross(d)
            w = widths[i] / 2
            edge = up * w * cup * 2
            vs += [q + s * w + edge] + ([q + edge * 0.2] if fleshy else []) + [q - s * w + edge, q - up * w * thick * 2]
        vs.append(pts[-1])
        rings = len(pts) - 1
        for i in range(rings - 1):
            for j in range(k):
                a, b = i * k + j, i * k + (j + 1) % k
                fs.append((a, b, b + k, a + k))
        e = (rings - 1) * k
        fs += [(e + j, e + (j + 1) % k, len(vs) - 1) for j in range(k)]
        fs.append(tuple(range(k)))
        self.put(mat, vs, fs)

    def grass(self, mat, p, az, l, w, lean=0.4, bend=0.5, segs=2):
        """Brina: surt dreta i es vincla cap a `az`."""
        o = polar(az)
        pts = [p + UP * l * sin(t * pi / 2 * (1 - bend * 0.35)) * (1 - lean * t * 0.4) + o * l * (lean * t + bend * t * t) * 0.6
               for t in (i / segs for i in range(segs + 1))]
        self.blade(mat, pts, [w] + [w * (1.0 - 0.55 * i / segs) for i in range(1, segs)], o + UP * 0.1, 0.18, 0.1)

    # --- troncs i volums
    def tube(self, mat, pts, radii, segs=8, rough=0.0, freq=3.0, smooth=0, ribs=None, tip=True):
        """Tub orgànic: `radii` per punt, `rough` li dona nusos; `ribs(angle, t)` modela la secció."""
        pts = [Vector(q) for q in pts]
        if smooth:
            q4 = catmull([Vector((r, 0, 0)) for r in radii], smooth)
            pts, radii = catmull(pts, smooth), [max(0.0005, q.x) for q in q4]
        d = (pts[1] - pts[0]).normalized()
        s = d.cross(Vector((0.13, 1, 0.07)))
        s = (s if s.length > 0.1 else d.cross(Vector((1, 0, 0)))).normalized()
        vs, fs = [], []
        m = len(pts)
        for i, q in enumerate(pts):
            d = (pts[min(i + 1, m - 1)] - pts[max(i - 1, 0)]).normalized()
            s = (s - d * s.dot(d)).normalized()
            up = d.cross(s)
            for j in range(segs):
                a = tau * j / segs
                o = s * cos(a) + up * sin(a)
                r = radii[i] * (ribs(a, i / (m - 1)) if ribs else 1.0)
                if rough:
                    r *= 1 + rough * noise.noise((q + o * radii[i]) * freq + Vector((self.seed, 0, 0))) * 1.6
                vs.append(q + o * r)
        for i in range(m - 1):
            for j in range(segs):
                a, b = i * segs + j, i * segs + (j + 1) % segs
                fs.append((a, b, b + segs, a + segs))
        fs.append(tuple(range(segs)))
        e = (m - 1) * segs
        if tip:
            vs.append(pts[-1] + (pts[-1] - pts[-2]).normalized() * radii[-1] * 0.7)
            fs += [(e + j, e + (j + 1) % segs, len(vs) - 1) for j in range(segs)]
        else:
            fs.append(tuple(range(e, e + segs)))
        self.put(mat, vs, fs)

    def twig(self, mat, a, b, r0, r1, sag=0.1, segs=4, n=3):
        """Branca fina corbada de `a` a `b`."""
        a, b = V(a), V(b)
        l = (b - a).length
        o = self.dir() * l * 0.07
        self.tube(mat, [a.lerp(b, i / n) + (UP * sag * l + o) * sin(pi * i / n) for i in range(n + 1)],
                  [r0 + (r1 - r0) * i / n for i in range(n + 1)], segs)

    def blob(self, mat, c, r, segs=10, rings=6, fn=None, axis=None):
        """Esfera deformada; `r` pot ser un vector i `fn(dir)` en multiplica el radi."""
        c = V(c)
        r = Vector((r, r, r)) if isinstance(r, (int, float)) else V(r)
        rot = UP.rotation_difference(axis.normalized()).to_matrix() if axis is not None else None
        vs = []
        for i in range(rings + 1):
            t = pi * i / rings
            for j in range(segs if 0 < i < rings else 1):
                o = Vector((sin(t) * cos(tau * j / segs), sin(t) * sin(tau * j / segs), -cos(t)))
                q = o * (fn(o) if fn else 1.0)
                q = Vector((q.x * r.x, q.y * r.y, q.z * r.z))
                vs.append(c + (rot @ q if rot else q))
        fs = [(0, 1 + (j + 1) % segs, 1 + j) for j in range(segs)]
        for i in range(rings - 2):
            for j in range(segs):
                a, b = 1 + i * segs + j, 1 + i * segs + (j + 1) % segs
                fs.append((a, b, b + segs, a + segs))
        e = 1 + (rings - 2) * segs
        fs += [(e + j, e + (j + 1) % segs, len(vs) - 1) for j in range(segs)]
        self.put(mat, vs, fs)

    def hoop(self, mat, profile, segs=36, loc=(0, 0, 0)):
        """Anella de secció tancada (brocals, pneumàtics): `turn` hi posaria tapes."""
        c, k = V(loc), len(profile)
        vs = [c + polar(tau * j / segs, 0, r) + UP * z for r, z in profile for j in range(segs)]
        self.put(mat, vs, [(i * segs + j, i * segs + (j + 1) % segs, (i + 1) % k * segs + (j + 1) % segs, (i + 1) % k * segs + j) for i in range(k) for j in range(segs)])

    def lumpy(self, freq=1.6, amount=0.25, seed=0.0):
        o = Vector((self.seed + seed, seed * 1.7, 3.1))
        return lambda d: 1 + amount * noise.noise(d * freq + o) * 1.6

    def rock(self, c, r, planes=16, segs=18, rings=11, mat=ROCK, rough=0.05, sink=0.45):
        """Roca: esfera retallada per plans a l'atzar, amb el peu enfonsat a terra."""
        r = V(r)
        cuts = [(self.dir(), self.u(0.62, 0.92)) for _ in range(planes)]
        o = Vector((self.seed, self.u(0, 9), 0))

        def fn(d):
            k = 1.0
            for n, h in cuts:
                q = d.dot(n)
                if q > 0.05:
                    k = min(k, h / q)
            return k * (1 + rough * noise.noise(d * 5 + o) * 2)
        c = V(c)
        before = len(self.parts.get(mat, ([],))[0])
        self.blob(mat, c + Vector((0, 0, r.z * (1 - sink) * 0.8)), r, segs, rings, fn)
        vs = self.parts[mat][0]
        for i in range(before, len(vs)):
            if vs[i][2] < c.z:
                vs[i] = (vs[i][0], vs[i][1], c.z + (vs[i][2] - c.z) * 0.02)

    def flower(self, mat, p, n, r, petals=5, heart=YELLOW, cup=0.35, wide=0.75):
        """Flor de pètals doblegats amb botó al mig."""
        n = n.normalized()
        s = side_of(n, Vector((0.2, 0.9, 0.1)))
        t = n.cross(s)
        a0 = self.u(0, tau)
        for i in range(petals):
            a = a0 + tau * i / petals
            o = s * cos(a) + t * sin(a)
            self.leaf(mat, p, o + n * cup, n, r * self.u(0.9, 1.08), r * wide, 0.12, 0.05)
        if heart:
            k = r * 0.24
            ring = [p + n * k * 0.5 + (s * cos(tau * i / 5) + t * sin(tau * i / 5)) * k for i in range(5)]
            self.put(heart, ring + [p + n * k * 1.5, p], [(i, (i + 1) % 5, 5) for i in range(5)] + [((i + 1) % 5, i, 6) for i in range(5)])

    def soil(self, r, z, mat=SOIL, segs=18, rise=0.03, loc=(0, 0)):
        """Terra d'un test: disc bombat i irregular."""
        self.blob(mat, (loc[0], loc[1], z), (r, r, rise * 2), segs, 6, lambda d: 1 + (0.25 * noise.noise(d * 4 + Vector((self.seed, 0, 0))) if abs(d.z) > 0.6 else 0))


def scale_like(fn, k):
    return lambda *a: fn(*a) * k


# --- Capçades -----------------------------------------------------------------

def crown(g, start, centre, radii, bark, leaf, clumps=34, per=70, clump_r=0.42, limbs=5, r0=0.09, low=-0.45,
          weep=0.0, dark=8, dark_size=0.24, twig=0.014, dark_mat=DARK, bare=0.0, inner=0.55):
    """Branques mestres, brancatge i fulles en manyocs. `leaf(g, punt, direcció, normal)` posa cada fulla.

    Retorna els centres dels manyocs (per penjar-hi fruita).
    """
    start, centre, radii = V(start), V(centre), V(radii)
    nodes = []
    a0 = g.u(0, tau)
    for i in range(limbs):
        a = a0 + tau * i / limbs + g.u(-0.3, 0.3)
        end = centre + Vector((cos(a) * radii.x, sin(a) * radii.y, radii.z * g.u(-0.15, 0.75))) * g.u(0.5, 0.66)
        l = (end - start).length
        mid = start.lerp(end, 0.45) + Vector((cos(a), sin(a), -0.3)) * l * 0.12 + g.dir() * l * 0.07
        path = catmull([start - UP * r0 * 0.8, start.lerp(mid, 0.5) + g.dir() * l * 0.04, mid, mid.lerp(end, 0.6) + g.dir() * l * 0.07, end], 2)
        k = len(path)
        g.tube(bark, path, [r0 * (1 - 0.78 * j / (k - 1)) for j in range(k)], 6, 0.12, 5.0)
        nodes += [(q, r0 * (1 - 0.78 * j / (k - 1))) for j, q in enumerate(path) if j > 1]
    out = []
    for i in range(clumps):
        z = 1 - (1 - low) * (i + 0.5) / clumps
        a = i * 2.39996 + a0
        r = sqrt(max(0, 1 - z * z))
        k = g.u(0.72, 0.98) if i % 5 else g.u(inner * 0.5, inner)
        c = centre + Vector((r * cos(a) * radii.x, r * sin(a) * radii.y, z * radii.z)) * k + g.dir() * clump_r * 0.25
        q, rq = min(nodes, key=lambda e: (e[0] - c).length + (0.3 * clump_r if e[0].z > c.z else 0))
        g.twig(bark, q, c, min(rq * 0.7, twig * 1.6), twig * 0.4, 0.08)
        out.append(c)
        if g.rng.random() < bare:
            for _ in range(4):
                g.twig(bark, c, c + (g.dir() + (c - centre).normalized() * 0.8) * clump_r * 0.8, twig * 0.45, twig * 0.15, 0.05, 3, 2)
            continue
        size = clump_r * g.u(0.8, 1.15)
        away = (c - centre)
        away = Vector((away.x / radii.x, away.y / radii.y, away.z / radii.z))
        away = away.normalized() if away.length > 0.01 else UP
        for _ in range(dark):
            o = g.dir()
            g.leaf(dark_mat, c + o * size * 0.35 - away * size * 0.2, o + away * 0.3, away, dark_size * g.u(0.8, 1.2), dark_size * 0.7)
        for _ in range(per):
            o = g.dir()
            if o.dot(away) < -0.35:
                o = -o
            p = c + Vector((o.x, o.y, o.z * 0.8)) * size * g.u(0.35, 1.0) ** 0.6
            d = o * 0.7 + away * 0.4 + g.dir() * 0.6 - UP * weep
            leaf(g, p, d, away + UP * 0.7 + g.dir() * 0.5)
    return out


def leaf_mix(l, w, mats, var=0.25, droop=0.15, fold=0.22):
    """Fulla simple de mida `l`×`w` amb els materials barrejats per pes."""
    bag = [m for m, k in mats for _ in range(k)]

    def one(g, p, d, n):
        k = g.u(1 - var, 1 + var)
        g.leaf(g.rng.choice(bag), p, d, n, l * k, w * k, fold, droop)
    return one


def trunk(g, mat, pts, radii, segs=12, rough=0.22, freq=4.0, smooth=3, flare=0.35, ribs=5):
    """Tronc amb peu eixamplat i costelles que es perden cap amunt."""
    ph = g.u(0, 6)

    def shape(a, t):
        foot = max(0.0, 1 - t * 4.5)
        return 1 + foot ** 2 * flare * (1 + 0.55 * sin(a * ribs + ph)) + 0.07 * sin(a * 3 + ph + t * 5)
    g.tube(mat, pts, radii, segs, rough, freq, smooth, shape, tip=False)


def roots(g, mat, r, n=6, l=0.45, h=0.09):
    """Arrels que surten del peu i s'enfonsen."""
    a0 = g.u(0, tau)
    for i in range(n):
        a = a0 + tau * i / n + g.u(-0.3, 0.3)
        k = l * g.u(0.7, 1.3)
        b = a + g.u(-0.5, 0.5)
        g.tube(mat, [polar(a, 0, r * 0.4) + UP * h * 1.6, polar(a, 0, r + k * 0.25) + UP * h * 0.55, polar(a, 0, r) + polar(b, 0, k * 0.65) + UP * h * 0.12,
                     polar(a, 0, r) + polar(b, 0, k) - UP * h * 0.4], [h * 0.8, h * 0.55, h * 0.36, h * 0.12], 6, 0.2, 7.0, 2)


def frond(g, base, az, elev, l, curl=0.9, leaflets=26, ll=0.45, lw=0.035, mat=GREEN, rachis=YOUNG, r=0.022, start=0.14, vee=0.35, steps=7, twist=0.0):
    """Fulla de palmera: raquis que cau i dues fileres de folíols."""
    base = V(base)
    pts, d, q = [base.copy()], elev, base.copy()
    for i in range(steps):
        q = q + polar(az + twist * i / steps, d, l / steps)
        d -= curl / steps * (0.5 + i / steps)
        pts.append(q.copy())
    g.tube(rachis, pts, [r * (1 - 0.85 * i / steps) for i in range(steps + 1)], 3)
    s = Vector((-sin(az), cos(az), 0))
    for i in range(leaflets):
        t = start + (0.99 - start) * (i + 0.5) / leaflets
        f = t * steps
        k = min(int(f), steps - 1)
        p = pts[k].lerp(pts[k + 1], f - k)
        tan = (pts[k + 1] - pts[k]).normalized()
        up = s.cross(tan)
        up = up if up.z > 0 or abs(up.z) < 0.3 else -up
        size = ll * (0.35 + 0.75 * sin(pi * min(1, (t * 0.92 + 0.1)))) * g.u(0.85, 1.12)
        for k2 in (-1, 1):
            g.leaf(mat if not isinstance(mat, tuple) else g.rng.choice(mat), p, s * k2 * (1.0 - 0.45 * t) + tan * (0.55 + 0.75 * t) + up * (vee + g.u(-0.12, 0.12)), up,
                   size, lw * g.u(0.9, 1.1), 0.12, 0.10 + 0.18 * g.rng.random())
