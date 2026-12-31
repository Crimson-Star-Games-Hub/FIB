"""Peces comunes dels vehicles del kit: carrosseries per seccions, vidres, rodes i para-xocs.

La carrosseria és una superfície contínua per seccions (`hull`), buidada per
dins i amb finestres i passos de roda tallats de debò. Davant a -Y.
"""
from pilot_car import cut, glass_quad

from city_parts import *  # noqa: F401,F403
from kit_calle import box, hoop  # noqa: F401

CHROME, TYRE, INSIDE, RIM = "MAT_CarChrome", "MAT_Rubber", "MAT_Charcoal", "MAT_CarSteel"


class Hull:
    """Carrosseria: cintura `belt`, inclinació lateral `k` (m per m) i talls pendents."""

    def __init__(self, belt, k):
        self.belt, self.k, self.tools, self.after = belt, k, [], []

    def x(self, w, z):
        return w - self.k * max(0.0, z - self.belt)

    def ring(self, y, w, z0, z1, rt=0.10, rb=0.05, lean=0.0, crown=0.02):
        pts = []
        for i in range(4):                       # cantonada de sota
            a = -pi / 2 + pi / 2 * i / 3
            pts.append((w - rb + rb * cos(a), z0 + rb + rb * sin(a)))
        lo, hi = z0 + rb, z1 - rt
        belt = min(max(self.belt, lo + 0.05), hi - 0.05) if hi - lo > 0.12 else (lo + hi) / 2
        for z in ((lo + belt) / 2, belt, (belt + hi) / 2):
            pts.append((w, z))
        for i in range(5):
            a = pi / 2 * i / 4
            pts.append((w - rt + rt * cos(a), z1 - rt + rt * sin(a)))
        pts.append(((w - rt) * 0.5, z1 + crown * 0.75))
        pts = [(self.x(x, z), z) for x, z in pts]
        full = pts + [(0.0, z1 + crown)] + [(-x, z) for x, z in reversed(pts)]
        return [(x, y + lean * (z - z0) / max(0.01, z1 - z0), z) for x, z in full]

    def shell(self, stations, mat, step=0.45):
        """`stations`: (y, w, z0, z1[, rt, rb, lean, crown]); hi intercala seccions perquè la xapa es pugui abonyegar."""
        rows = []
        for a, b in zip(stations, stations[1:]):
            n = max(1, int(abs(b[0] - a[0]) / step))
            a, b = [tuple(s) + (0.10, 0.05, 0.0, 0.02)[len(s) - 4:] for s in (a, b)]
            rows += [tuple(p + (q - p) * i / n for p, q in zip(a, b)) for i in range(n)]
        rows.append(tuple(stations[-1]) + (0.10, 0.05, 0.0, 0.02)[len(stations[-1]) - 4:])
        self.obj = loft([self.ring(*r) for r in rows], "Carrosseria", mat)
        return self.obj

    def hollow(self, outline, half):
        """Buida l'habitacle: contorn [(y, z)] i mitja amplada."""
        self.tools.append(loft([[(x, y, z) for y, z in outline] for x in (-half, half)], "Buit", INSIDE))

    def arch(self, y, z, r, w, depth=0.32):
        for s in (-1, 1):
            self.tools.append(L.cylinder(r, depth, (s * (w + 0.05 - depth / 2 + 0.05), y, z), (0, pi / 2, 0), mat_name=INSIDE, segments=26, bevel=0.0))

    def pane(self, pts, hint, glass=True, depth=0.16, gasket=0.024, mat="MAT_CarGlass"):
        """Finestra: forat de debò, goma al voltant i, si `glass`, el vidre."""
        pts = [Vector(p) for p in pts]
        n = (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized()
        if n.dot(Vector(hint)) < 0:
            n = -n
        self.tools.append(loft([[p - n * depth for p in pts], [p + n * 0.12 for p in pts]], "Finestra", INSIDE))
        self.after.append((pts, n, glass, gasket, mat))

    def side(self, s, w, corners, glass=True, **kw):
        self.pane([(s * self.x(w, z), y, z) for y, z in corners], (s, 0, 0), glass, **kw)

    def seam(self, s, w, line, width=0.012):
        """Junta de porta: solc fi seguint [(y, z)]."""
        for (y0, z0), (y1, z1) in zip(line, line[1:]):
            a, b = Vector((s * self.x(w, z0), y0, z0)), Vector((s * self.x(w, z1), y1, z1))
            self.tools.append(bar3(a, b, 0.024, width, INSIDE, 0.0) if abs(z1 - z0) > abs(y1 - y0) else bar3(a, b, width, 0.024, INSIDE, 0.0))

    def finish(self, tone=None, dents=(), seed=1):
        """Aplica els talls; `tone` = (z, material) pinta la franja de dalt i `dents` = [(centre, radi, fondària)]."""
        cut(self.obj, self.tools)
        if tone:
            self.obj.data.materials.append(L.mat(tone[1]))
            k = len(self.obj.data.materials) - 1
            for f_ in self.obj.data.polygons:
                if f_.material_index == 0 and f_.center.z > tone[0]:
                    f_.material_index = k
        dent([self.obj], dents)
        add(self.obj)
        L._shade(self.obj, 34.0)
        for i, (pts, n, glass, gasket, mat) in enumerate(self.after):
            if gasket:
                for a, b in zip(pts, pts[1:] + pts[:1]):
                    bar(a - n * 0.004, b - n * 0.004, gasket, gasket, TYRE, 0)
            if glass is True:
                add(glass_quad([p - n * 0.018 for p in pts], "Vidre", mat))
            elif glass == "trencat":
                rng = Random(seed + i)
                a, b, c, d = pts[0], pts[1], pts[-1], pts[-2]
                tooth = [a.lerp(b, t).lerp(c.lerp(d, t), rng.uniform(0.12, 0.5)) for t in (1.0, 0.8, 0.62, 0.4, 0.2, 0.0)]
                add(glass_quad([p - n * 0.018 for p in [a, b] + tooth], "Vidre", mat))


def dent(objs, dents):
    for obj in objs:
        for v in obj.data.vertices:
            for c, r, d in dents:
                q = v.co - Vector(c)
                if q.length < r:
                    v.co += Vector(d) * (1 - (q.length / r) ** 2) ** 2


def wheel(x, y, r, w, flat=False, bare=False, hub=0.62, mat=RIM, twin=False):
    """Roda: pneumàtic esclafat si és `flat`, llanda amb botons i forats foscos."""
    s = 1 if x > 0 else -1
    z = r - (0.10 * r if flat else 0.0)
    ri = r * hub
    if bare:
        z = ri + 0.02
    else:
        prof = [(ri * 0.96, w * 0.40), (ri * 1.10, w * 0.50), (r * 0.88, w * 0.52), (r * 0.965, w * 0.42), (r, w * 0.26), (r * 0.985, w * 0.06), (r * 0.985, -w * 0.06), (r, -w * 0.26),
                (r * 0.965, -w * 0.42), (r * 0.88, -w * 0.52), (ri * 1.10, -w * 0.50), (ri * 0.96, -w * 0.40)]

        def squash(p):
            q = Vector((x + p.z, y + p.x, z + p.y))
            low = 0.42 * r
            if flat and q.z < low:
                q.x += (q.x - x) * 0.7 * (low - q.z) / low
            q.z = max(q.z, 0.0)
            return q
        hoop(prof, TYRE, 18, squash)
        if twin:
            hoop(prof[::2], TYRE, 14, lambda p: squash(p) - Vector((s * w * 1.12, 0, 0)))
    turn([(0, w * 0.30), (ri * 0.22, w * 0.30), (ri * 0.27, w * 0.18), (ri * 0.55, w * 0.10), (ri * 0.80, w * 0.20), (ri * 0.90, w * 0.42), (ri, w * 0.45), (ri, -w * 0.42), (0, -w * 0.42)],
         mat, (x, y, z), (0, s * pi / 2, 0), 14)
    for i in range(5):
        a = tau * i / 5 + 0.3
        cyl(ri * 0.055, 0.03, (x + s * w * 0.19, y + ri * 0.40 * cos(a), z + ri * 0.40 * sin(a)), IRON, (0, pi / 2, 0), 6)


def lip(x, y, z, r, mat, a0=0, a1=180):
    """Aleta: vora doblegada al voltant del pas de roda."""
    s = 1 if x > 0 else -1
    rings = []
    for i in range(13):
        a = radians(a0 + (a1 - a0) * i / 12)
        rings.append([(x + s * dx, y + (r + dr) * cos(a), z + (r + dr) * sin(a)) for dx, dr in ((-0.03, -0.004), (0.016, -0.004), (0.022, 0.012), (0.010, 0.045), (-0.03, 0.055))])
    obj = loft(rings, "Aleta", mat)
    L._shade(obj, 40)
    return add(obj)


def bumper(y, w, z, mat=CHROME, h=0.075, back=0.22, droop=0.0):
    """Para-xocs corbat; `y` negatiu, davant; positiu, darrere."""
    s = -1 if y < 0 else 1
    path = catmull([(-w, y - s * back, 0), (-w * 0.985, y - s * 0.07, 0), (-w * 0.86, y - s * 0.005, 0), (0, y + s * 0.03, 0), (w * 0.86, y - s * 0.005, 0), (w * 0.985, y - s * 0.07, 0), (w, y - s * back, 0)], 3)
    rings = []
    for i, p in enumerate(path):
        d = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
        n = Vector((d.y, -d.x)) * (-s)
        zz = z + droop * p.x
        rings.append([(p.x + n.x * a, p.y + n.y * a, zz + b) for a, b in ((-0.02, -h), (0.02, -h * 0.9), (0.04, -h * 0.35), (0.04, h * 0.35), (0.02, h * 0.9), (-0.02, h))])
    obj = loft(rings, "ParaXocs", mat)
    L._shade(obj, 40)
    return add(obj)


def lamp(x, y, z, r, mat="MAT_CarLens", rim=CHROME):
    s = -1 if y < 0 else 1
    rot = (pi / 2 if s < 0 else -pi / 2, 0, 0)
    turn([(0, -0.05), (r * 1.14, -0.05), (r * 1.16, 0.004), (r * 1.05, 0.016), (r * 0.96, 0.004), (0, 0.0)], rim, (x, y, z), rot, 14)
    if mat:
        turn([(0, 0.0), (r * 0.94, 0.004), (r * 0.7, 0.022), (r * 0.35, 0.032), (0, 0.035)], mat, (x, y, z), rot, 12)


def seat(x, y, z, w=0.46, back=1):
    """Seient: coixí i respatller cap a `back` (+1, el conductor mira a -Y)."""
    box((w, 0.44, 0.13), (x, y, z), "MAT_CarSeat", 0.035, (radians(-3 * back), 0, 0), 1)
    box((w, 0.10, 0.52), (x, y + back * 0.24, z + 0.28), "MAT_CarSeat", 0.035, (radians(-10 * back), 0, 0), 1)


def wheelhouse(x, y, z, r=0.19):
    """Volant amb columna."""
    ring(r, 0.013, (x, y, z), TYRE, (radians(-28), 0, 0), 14, 4)
    bar((x, y, z), (x, y - 0.30, z - 0.16), 0.03, 0.03, IRON, 0)
    bar((x - r, y, z), (x + r, y, z), 0.022, 0.012, IRON, 0)


def side_text(words, s, x, y, z, h, mat, res=0):
    text(words, (s * x, y, z), h, mat, 0.006, (pi / 2, 0, s * pi / 2), res=res)
