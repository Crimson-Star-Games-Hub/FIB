"""Ajudants comuns de la família «industria»: xapes, reixetes, portes, escales, brides i lones."""
import random
from math import cos, pi, sin, tau

import bmesh
from mathutils import Vector

import furn_lib
import mansion_builder_lib as L
from furn_lib import add, ball, bar, cushion, cyl, group, loft, pipe, ring, sheet, turn
from pilot_car import new_object
from furn_plant import X90, Y90, bolts, rods

SHADOW, INK, BAK = "MAT_FnShadow", "MAT_FnInk", "MAT_FnBakelite"


def box(size, loc, mat, r=0.006, rot=(0, 0, 0), segs=None):
    """La `box` de furn_lib amb els cantells més barats a les peces petites."""
    if max(size) < 0.05:
        r = 0.0
    return furn_lib.box(size, loc, mat, r, rot, segs or (1 if min(size) < 0.08 else 2))


def solid(rings, mat, angle=35.0):
    """Volum tancat per anells, amb cantells vius a partir de `angle`."""
    o = loft(rings, "Cos", mat)
    L._shade(o, angle)
    return add(o)


def rect(w, d, z, x=0.0, y=0.0):
    return [(x + sx * w / 2, y + sy * d / 2, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]


def rrect(w, d, z, r=0.03, x=0.0, y=0.0, n=4):
    """Anell rectangular de cantonades rodones."""
    out = []
    r = min(r, w * 0.49, d * 0.49)
    for k, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        for i in range(n + 1):
            a = pi / 2 * (k + i / n)
            out.append((x + sx * (w / 2 - r) + r * cos(a), y + sy * (d / 2 - r) + r * sin(a), z))
    return out


def prism(pts, axis, lo, hi, mat, angle=30.0):
    """Perfil extruït: axis x -> (y, z), y -> (x, z), z -> (x, y)."""
    def at(u, v, w):
        return {"x": (w, u, v), "y": (u, w, v), "z": (u, v, w)}[axis]
    return solid([[at(u, v, lo) for u, v in pts], [at(u, v, hi) for u, v in pts]], mat, angle)


def shell(outer, inner, mat, angle=30.0):
    """Recipient obert per dalt: anells de fora de baix a dalt i de dins de dalt a baix."""
    return solid(list(outer) + list(inner), mat, angle)


def beam(a, b, h, w, mat, t=0.012):
    """Biga en I entre dos punts horitzontals (eix x o y)."""
    alongx = abs(b[0] - a[0]) > abs(b[1] - a[1])
    e, f = w / 2, h / 2
    s = t * 0.45
    prof = [(-e, -f), (e, -f), (e, -f + t), (s, -f + t * 1.4), (s, f - t * 1.4), (e, f - t), (e, f), (-e, f), (-e, f - t), (-s, f - t * 1.4), (-s, -f + t * 1.4), (-e, -f + t)]
    if alongx:
        return prism([(a[1] + u, a[2] + v) for u, v in prof], "x", a[0], b[0], mat)
    return prism([(a[0] + u, a[2] + v) for u, v in prof], "y", a[1], b[1], mat)


def louvre(x, y, z, w, h, n, mat):
    """Reixeta de lames sobre una cara a `y` que mira cap a -Y."""
    box((w + 0.008, 0.008, h + 0.006), (x, y - 0.001, z), SHADOW, 0.0)
    for s in (-1, 1):
        box((0.018, 0.020, h + 0.036), (x + s * (w / 2 + 0.005), y - 0.006, z), mat, 0.003, segs=1)
        box((w + 0.024, 0.018, 0.018), (x, y - 0.0075, z + s * (h / 2 + 0.007)), mat, 0.003, segs=1)
    for i in range(n):
        box((w + 0.004, 0.004, h / n * 1.05), (x, y - 0.012, z - h / 2 + h * (i + 0.5) / n), mat, 0.0, (-0.55, 0, 0))


def door(x, y, z, w, h, mat, hinge=-1, open_=0.0, handle=True, t=0.022):
    """Porta de xapa: `x` centre, `y` pla del moble, `z` centre; `hinge` costat de la frontissa."""
    for q in (-0.36, 0.36):
        cyl(0.010, 0.07, (x + hinge * (w / 2 + 0.004), y - 0.012, z + q * h), "MAT_FnSteel", segs=10)
    with group((x + hinge * w / 2, y - 0.003, z), (0, 0, hinge * open_)):
        c = -hinge * w / 2
        box((w - 0.004, t, h), (c, -t / 2, 0), mat, 0.005)
        box((w - 0.09, 0.008, h - 0.09), (c, -t - 0.001, 0), mat, 0.004, segs=1)
        if handle:
            hx = -hinge * (w - 0.055)
            box((0.034, 0.012, 0.10), (hx, -t - 0.004, 0), "MAT_FnSteel", 0.003)
            pipe([(hx, -t - 0.004, 0.02), (hx, -t - 0.035, 0.02), (hx, -t - 0.035, -0.09)], 0.007, "MAT_FnSteel", 0.012, 8, 3)


def ladder(x, y, z0, z1, w, mat, step=0.28, r=0.016, wall=0.0):
    """Escala de gat dreta, mirant a -Y; `wall` és la distància a la paret on s'agafa."""
    for s in (-1, 1):
        box((0.012, 0.050, z1 - z0), (x + s * w / 2, y, (z0 + z1) / 2), mat, 0.002, segs=1)
        if wall:
            for i in range(3):
                z = z0 + (z1 - z0) * (0.12 + 0.36 * i)
                box((0.010, wall, 0.045), (x + s * (w / 2 - 0.008), y + wall / 2, z), mat, 0.0)
    n = int((z1 - z0) / step)
    for i in range(n):
        cyl(r * 0.7, w, (x, y, z0 + step * (i + 0.6)), mat, Y90, 7)


def flange(c, r, axis="x", mat="MAT_FnGrey", t=0.028, n=8, both=True):
    """Brida amb els caps de cargol; `c` és el centre de la cara."""
    rot = {"x": Y90, "y": X90, "z": (0, 0, 0)}[axis]
    with group(c, rot):
        cyl(r * 1.52, t, (0, 0, 0), mat, segs=28, bevel=0.004)
        for i in range(n):
            a = tau * (i + 0.5) / n
            cyl(r * 0.095, t + (0.030 if both else 0.016), (r * 1.29 * cos(a), r * 1.29 * sin(a), 0), "MAT_FnRust", segs=6)


def rivets(c, r, n, z, mat, size=0.011, x0=0.0):
    """Corona de reblons al voltant de l'eix Z."""
    studs([((c[0] + r * cos(tau * i / n), c[1] + r * sin(tau * i / n), z), (cos(tau * i / n), sin(tau * i / n), 0)) for i in range(n)], size, mat)


def dial(x, y, z, r, needle=-0.6, frame="MAT_FnBrass"):
    """Instrument rodó amb agulla, cap a -Y."""
    turn([(0, 0), (r, 0), (r * 1.04, 0.012), (r * 0.94, 0.030), (r * 0.86, 0.022), (0, 0.022)], frame, (x, y, z), X90, 20)
    cyl(r * 0.84, 0.004, (x, y - 0.0232, z), "MAT_FnPaperOld", X90, 20)
    with group((x, y - 0.0265, z), (0, needle, 0)):
        box((r * 0.05, 0.002, r * 0.95), (0, 0, r * 0.22), INK, 0.0)
        cyl(r * 0.10, 0.005, (0, 0, 0), INK, X90, 10)
    for i in range(9):
        a = -2.1 + 4.2 * i / 8
        box((r * 0.04, 0.0015, r * 0.14), (x + r * 0.70 * sin(a), y - 0.0255, z + r * 0.70 * cos(a)), INK, 0.0, (0, a, 0))


def cloth_sack(size, loc, mat, rot=0.0, seed=0, puff=0.45, tilt=(0, 0)):
    """Sac ple ajagut, amb les puntes cosides."""
    w, d, h = size
    with group(loc, (tilt[0], tilt[1], rot)):
        cushion((w, d, h), (0, 0, h / 2), mat, puff=puff, r=h * 0.46, wrinkle=0.012, n=9, seed=seed, sag=0.008)
        for s in (-1, 1):
            sheet(lambda u, v: ((u - 0.5) * w * 0.88, s * (d / 2 - 0.012 + 0.045 * v), h * 0.46 + 0.010 * sin(u * 17 + seed) * v), 9, 1, 0.006, mat)


def rubble(n, rx, ry, z, lo, hi, mats, seed=0, dome=0.0):
    """Runa: blocs irregulars escampats en un oval, més alts pel mig."""
    rng = random.Random(seed)
    for i in range(n):
        a, q = rng.uniform(0, tau), rng.random() ** 0.55
        s = rng.uniform(lo, hi)
        ks = [rng.uniform(0.55, 1.0) for _ in range(3)]
        with group((rx * q * cos(a), ry * q * sin(a), z + dome * (1 - q * q) + s * 0.25), (rng.uniform(-0.7, 0.7), rng.uniform(-0.7, 0.7), rng.uniform(0, 3))):
            m = 5
            bottom = [(s * 0.5 * ks[0] * rng.uniform(0.8, 1.1) * cos(tau * j / m), s * 0.5 * ks[1] * rng.uniform(0.8, 1.1) * sin(tau * j / m), -s * 0.3 * ks[2]) for j in range(m)]
            top = [(x * rng.uniform(0.6, 0.95), y * rng.uniform(0.6, 0.95), s * 0.3 * ks[2] * rng.uniform(0.7, 1.2)) for x, y, _ in bottom]
            solid([bottom, top], mats[i % len(mats)], 20.0)


def tyre(r, w, loc, rot=Y90, rim="MAT_FnGrey"):
    """Roda de carretó: goma amb flanc, llanta de xapa i boteró."""
    with group(loc, rot):
        k = r * 0.62
        turn([(k, -w * 0.42), (r * 0.90, -w * 0.5), (r * 0.985, -w * 0.34), (r, 0), (r * 0.985, w * 0.34), (r * 0.90, w * 0.5), (k, w * 0.42), (k, -w * 0.42)], "MAT_FnRubber", segs=26, angle=50)
        turn([(0, -w * 0.55), (r * 0.17, -w * 0.55), (r * 0.18, -w * 0.12), (k * 0.92, -w * 0.10), (k * 1.03, -w * 0.46), (k * 1.03, w * 0.46), (k * 0.92, w * 0.10), (r * 0.18, w * 0.12), (r * 0.17, w * 0.55), (0, w * 0.55)], rim, segs=24, angle=30)


def studs(items, size, mat):
    """Caps de rebló en una sola malla: [(punt, normal)]."""
    bm = bmesh.new()
    for p, n in items:
        p, n = Vector(p), Vector(n).normalized()
        s = n.cross(Vector((0.3, 0.2, 1.0))).normalized()
        t = n.cross(s)
        lo, hi = ([bm.verts.new(p + n * h + (s * cos(tau * j / 6) + t * sin(tau * j / 6)) * size * k) for j in range(6)] for h, k in ((-0.002, 1.0), (size * 0.65, 0.55)))
        for j in range(6):
            bm.faces.new((lo[j], lo[(j + 1) % 6], hi[(j + 1) % 6], hi[j]))
        bm.faces.new(hi)
    return add(new_object(bm, "Reblons", mat))
