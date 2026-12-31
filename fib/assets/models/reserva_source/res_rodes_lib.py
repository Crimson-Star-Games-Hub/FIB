"""Ajudants dels vehicles lleugers i els recanvis: rodes de radis, cadenes, guardafangs i volums corbats.

Els vehicles miren cap a +Y; les rodes giren al voltant de X.
"""
from math import acos, atan2, cos, hypot, pi, radians, sin, tau

import bmesh
import bpy
from mathutils import Matrix, Vector

import furn_lib as F
import mansion_builder_lib as L
from furn_lib import P, add, group, ring, sheet, turn
from pilot_car import catmull, loft, new_object

CHROME, STEEL, IRON, RUST = "MAT_FnChrome", "MAT_FnSteel", "MAT_FnIron", "MAT_FnRust"
RUBBER, BLACK, ALU = "MAT_FnRubber", "MAT_RvPlasticBlack", "MAT_RvAluminium"
LEATHER, LENS, RED = "MAT_FnLeather", "MAT_CarLens", "MAT_CarTail"


class about(group):
    """Gira el que es modela a dins al voltant d'un eix que passa per `p`."""

    def __init__(self, p, axis, ang):
        self.m = Matrix.Translation(p) @ Matrix.Rotation(ang, 4, Vector(axis)) @ Matrix.Translation(-Vector(p))


def seat_down(centre=True):
    """Posa el conjunt a z = 0 i, si cal, centrat en planta."""
    bpy.context.view_layer.update()
    pts = [o.matrix_world @ v.co for o in P for v in o.data.vertices]
    lo = [min(q[i] for q in pts) for i in range(3)]
    hi = [max(q[i] for q in pts) for i in range(3)]
    d = Vector((-(lo[0] + hi[0]) / 2 if centre else 0, -(lo[1] + hi[1]) / 2 if centre else 0, -lo[2]))
    for o in P:
        o.matrix_world = Matrix.Translation(d) @ o.matrix_world


def rods(paths, r, mat, n=4, close=False):
    """Molts filferros en una sola malla: cada camí és una llista de punts."""
    bm = bmesh.new()
    for path in paths:
        path = [Vector(q) for q in path]
        m = len(path)
        d = (path[1] - path[0]).normalized()
        side = d.cross(Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((0, 1, 0))).normalized()
        rows = []
        for i, q in enumerate(path):
            a = path[(i - 1) % m] if close else path[max(i - 1, 0)]
            b = path[(i + 1) % m] if close else path[min(i + 1, m - 1)]
            d = (b - a).normalized()
            side = (side - d * side.dot(d)).normalized()
            up = d.cross(side)
            rows.append([bm.verts.new(q + (side * cos(tau * (j + 0.5) / n) + up * sin(tau * (j + 0.5) / n)) * r) for j in range(n)])
        for a, b in zip(rows, rows[1:] + ([rows[0]] if close else [])):
            for j in range(n):
                bm.faces.new((a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]))
        if not close:
            bm.faces.new(rows[0])
            bm.faces.new(rows[-1])
    o = new_object(bm, "Filferros", mat)
    L._shade(o, 60.0)
    return add(o)


def smooth(points, steps=5):
    return catmull([Vector(q) for q in points], steps)


def blocks(items, mat):
    """Moltes caixetes en una malla: (centre, semieix u, semieix v, semieix w)."""
    bm = bmesh.new()
    for c, u, v, w in items:
        c, u, v, w = Vector(c), Vector(u), Vector(v), Vector(w)
        q = [bm.verts.new(c + u * a + v * b + w * d) for a in (-1, 1) for b in (-1, 1) for d in (-1, 1)]
        for f in ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)):
            bm.faces.new([q[i] for i in f])
    o = new_object(bm, "Tacs", mat)
    L._shade(o, 30.0)
    return add(o)


def hoop(profile, mat, segs=32, angle=50.0):
    """Anell de secció tancada (r, z) al voltant de Z, sense tapes."""
    bm = bmesh.new()
    rows = [[bm.verts.new((r * cos(tau * i / segs), r * sin(tau * i / segs), z)) for r, z in profile] for i in range(segs)]
    m = len(profile)
    for i in range(segs):
        a, b = rows[i], rows[(i + 1) % segs]
        for j in range(m):
            bm.faces.new((a[j], a[(j + 1) % m], b[(j + 1) % m], b[j]))
    o = new_object(bm, "Cercle", mat)
    L._shade(o, angle)
    return add(o)


def hull(st, mat, steps=4, n=20, e=1.0, x=0.0, angle=60.0):
    """Volum corbat al llarg de Y; cada estació és (y, z, semiample, amunt, avall[, e])."""
    st = [Vector(tuple(q) + ((e,) if len(q) == 5 else ())) for q in st]
    rings = []
    for q in catmull(st, steps) if steps > 1 else st:
        y, z, w, up, dn, k = q
        w, up, dn, k = max(w, 0.0015), max(up, 0.0015), max(dn, 0.0015), max(k, 0.12)
        row = []
        for i in range(n):
            a = tau * (i + 0.5) / n
            c, s = cos(a), sin(a)
            row.append((x + w * abs(c) ** k * (1 if c > 0 else -1), y, z + (up if s > 0 else dn) * abs(s) ** k * (1 if s > 0 else -1)))
        rings.append(row)
    o = loft(rings, "Volum", mat)
    L._shade(o, angle)
    return add(o)


def plate(pts, x, t, mat, r=0.002, axis="x"):
    """Planxa retallada: polígon (u, v) extrudit `t` al llarg de l'eix."""
    def at(u, v, w):
        return (w, u, v) if axis == "x" else (u, w, v) if axis == "y" else (u, v, w)
    o = loft([[at(u, v, x + s * t / 2) for u, v in pts] for s in (-1, 1)], "Planxa", mat)
    return add(L._finish_part(o, mat, r, 1, 35.0))


def fender(y, z, r, a0, a1, w, depth, mat, x=0.0, nv=14, nu=6, t=0.003, k=2.0, bead=None):
    """Guardafang bombat, de l'angle `a0` a l'`a1` (graus, 0 = davant, 90 = dalt)."""
    def fn(u, v):
        a, s = radians(a0 + (a1 - a0) * v), 2 * u - 1
        rr = r - depth * abs(s) ** k
        return Vector((x + w / 2 * s, y + rr * cos(a), z + rr * sin(a)))
    sheet(fn, nu, nv, t, mat, 60.0)
    if bead:
        for s in (0, 1):
            rods([[fn(s, i / nv) for i in range(nv + 1)]], t * 1.3, bead, 5)
    return fn


def axle_group(y, z, x=0.0, side=1):
    return group((x, y, z), (0, side * pi / 2, 0))


def tread(R, w, grooves=True):
    """Secció de pneumàtic buida per dins, de talons a banda."""
    h = w * 0.92
    half = [(R - h, w * 0.30), (R - h * 0.80, w * 0.44), (R - h * 0.45, w * 0.50), (R - h * 0.16, w * 0.40)]
    half += [(R - h * 0.03, w * 0.22), (R - h * 0.09, w * 0.19), (R - h * 0.08, w * 0.13), (R, w * 0.10)] if grooves else [(R, w * 0.14)]
    return half + [(r, -z) for r, z in reversed(half)] + [(R - h * 0.85, -w * 0.20), (R - h * 0.85, w * 0.20)]


def lacing(rh, zh, rr, n, cross=0.9):
    """Radis creuats de les dues ales del botó fins a la llanda."""
    out = []
    for i in range(n):
        s = 1 if i % 2 else -1
        a = tau * i / n
        b = a + cross * (1 if (i // 2) % 2 else -1)
        out.append([(rh * cos(b), rh * sin(b), s * zh), (rr * cos(a), rr * sin(a), s * 0.003)])
    return out


def bike_wheel(y, z, R, x=0.0, tw=0.036, n=32, rim=CHROME, spoke=STEEL, tyre=RUBBER, hub=0.032, broken=0, segs=36):
    """Roda de bicicleta: coberta, llanda, radis fins creuats, botó i eix."""
    with axle_group(y, z, x):
        if tyre:
            ring(R - tw / 2, tw / 2, (0, 0, 0), tyre, a=segs, b=8)
        ro = R - tw * 0.72
        hoop([(ro, 0.012), (ro - 0.004, 0.015), (ro - 0.016, 0.010), (ro - 0.018, 0), (ro - 0.016, -0.010), (ro - 0.004, -0.015), (ro, -0.012)], rim, segs)
        sp = lacing(0.017, hub * 0.8, ro - 0.012, n)
        rods([q for i, q in enumerate(sp) if not (broken and i % broken == 0)], 0.0013, spoke, 4)
        turn([(0, -hub - 0.012), (0.008, -hub - 0.012), (0.009, -hub), (0.021, -hub * 0.86), (0.021, -hub * 0.74), (0.012, -hub * 0.62),
              (0.012, hub * 0.62), (0.021, hub * 0.74), (0.021, hub * 0.86), (0.009, hub), (0.008, hub + 0.012), (0, hub + 0.012)], rim, segs=14)
        F.cyl(0.0045, hub * 2 + 0.062, (0, 0, 0), IRON, segs=8)
        for s in (-1, 1):
            F.cyl(0.009, 0.008, (0, 0, s * (hub + 0.021)), IRON, segs=6)


def moto_wheel(y, z, R, x=0.0, tw=0.085, n=36, rim=CHROME, drum=ALU, knob=False, drum_side=1):
    """Roda de moto: pneumàtic amb solcs o tacs, llanda ampla, radis gruixuts i fre de tambor."""
    with axle_group(y, z, x):
        hoop(tread(R - (0.008 if knob else 0), tw, not knob), RUBBER, 34)
        if knob:
            it = []
            for i in range(44):
                a = tau * i / 44
                e, t = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
                for zz, tilt in ((0.0, 0), ) if i % 2 else ((tw * 0.30, 0.6), (-tw * 0.30, -0.6)):
                    up = (e * cos(tilt) + Vector((0, 0, sin(tilt)))).normalized()
                    it.append((e * (R - 0.010 - abs(tilt) * 0.022) + Vector((0, 0, zz)), up * 0.013, t * 0.012, up.cross(t) * (tw * 0.15)))
            blocks(it, RUBBER)
        rr = R - tw * 0.92
        hw = tw * 0.36
        hoop([(rr + 0.014, hw), (rr + 0.012, hw - 0.004), (rr - 0.004, hw * 0.55), (rr - 0.007, 0), (rr - 0.004, -hw * 0.55), (rr + 0.012, -hw + 0.004), (rr + 0.014, -hw),
              (rr + 0.004, -hw * 0.6), (rr + 0.002, 0), (rr + 0.004, hw * 0.6)], rim, 34)
        rods(lacing(0.070, 0.026, rr, n, 0.5), 0.0021, STEEL, 4)
        s = drum_side
        turn([(0, -0.040), (0.018, -0.040), (0.024, -0.034), (0.074, -0.032), (0.076, -0.022), (0.050, -0.018), (0.050, 0.016), (0.078, 0.020), (0.080, 0.036), (0.070, 0.041), (0.030, 0.045), (0.020, 0.052), (0, 0.052)]
             if s > 0 else [(0, -0.052), (0.020, -0.052), (0.030, -0.045), (0.070, -0.041), (0.080, -0.036), (0.078, -0.020), (0.050, -0.016), (0.050, 0.018), (0.076, 0.022), (0.074, 0.032), (0.024, 0.034), (0.018, 0.040), (0, 0.040)], drum, segs=26)
        F.cyl(0.0085, 0.20, (0, 0, 0), IRON, segs=10)
        for q in (-1, 1):
            F.cyl(0.015, 0.012, (0, 0, q * 0.102), IRON, segs=6, bevel=0.002)


def disc_wheel(y, z, R, x=0.0, tw=0.09, rim="MAT_RvPaintCream", nuts=5, side=1, cap=CHROME, segs=30):
    """Roda de xapa estampada amb cargols i tapa."""
    with axle_group(y, z, x, side):
        hoop(tread(R, tw), RUBBER, segs)
        r = R - tw * 0.86
        hoop([(r + 0.010, tw * 0.36), (r - 0.002, tw * 0.33), (r - 0.012, 0), (r - 0.002, -tw * 0.33), (r + 0.010, -tw * 0.36), (r - 0.004, -tw * 0.40), (r - 0.020, 0), (r - 0.004, tw * 0.40)], rim, segs)
        turn([(0, -0.012), (r * 0.6, -0.010), (r - 0.013, -0.004), (r - 0.013, 0.004), (r * 0.80, 0.014), (r * 0.62, 0.022), (r * 0.40, 0.010), (0, 0.010)], rim, segs=26)
        for i in range(nuts):
            a = tau * i / nuts
            F.cyl(r * 0.058, 0.014, (r * 0.50 * cos(a), r * 0.50 * sin(a), 0.020), IRON, segs=6)
        if cap:
            turn([(0, 0.004), (r * 0.27, 0.006), (r * 0.26, 0.020), (r * 0.15, 0.030), (0, 0.033)], cap, segs=18)


def sprocket(y, z, x, r, teeth, mat=STEEL, t=0.004, arms=5):
    with axle_group(y, z, x):
        bm = bmesh.new()
        n = teeth * 2
        rows = []
        for k, zz in (("o", -t / 2), ("o", t / 2), ("i", t / 2), ("i", -t / 2)):
            rows.append([bm.verts.new((q * cos(tau * i / n), q * sin(tau * i / n), zz)) for i in range(n) for q in ((r + 0.004 if i % 2 else r - 0.003) if k == "o" else r * 0.80,)])
        for a, b in zip(rows, rows[1:] + rows[:1]):
            for i in range(n):
                bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
        o = new_object(bm, "Plat", mat)
        L._shade(o, 30.0)
        add(o)
        for i in range(arms):
            a = tau * i / arms
            F.bar((0, 0, 0), (r * 0.84 * cos(a), r * 0.84 * sin(a), 0), t * 0.7, r * 0.20, mat, 0.0)
        F.cyl(r * 0.24, t * 2.6, (0, 0, 0), mat, segs=14, bevel=0.001)


def drive_chain(c0, r0, c1, r1, x, mat=IRON, pitch=0.021, h=0.0042, sag=0.0):
    """Cadena de baules al voltant de dos pinyons (y, z)."""
    dy, dz = c1[0] - c0[0], c1[1] - c0[1]
    d, phi = hypot(dy, dz), atan2(dz, dy)
    al = acos((r0 - r1) / d)
    path = [(c0[0] + r0 * cos(phi + al + (tau - 2 * al) * i / 16), c0[1] + r0 * sin(phi + al + (tau - 2 * al) * i / 16)) for i in range(17)]
    path += [(c1[0] + r1 * cos(phi - al + 2 * al * i / 12), c1[1] + r1 * sin(phi - al + 2 * al * i / 12)) for i in range(13)]
    path.append(path[0])
    pts = [Vector((x, a, b)) for a, b in path]
    lens = [(b - a).length for a, b in zip(pts, pts[1:])]
    total = sum(lens)
    n = int(total / pitch) // 2 * 2
    items = []
    for i in range(n):
        s, k = total * i / n, 0
        while s > lens[k]:
            s -= lens[k]
            k += 1
        t = (pts[k + 1] - pts[k]).normalized()
        c = pts[k] + t * s
        if k == 16 and sag:
            u = s / lens[k]
            c.z -= sag * 4 * u * (1 - u)
        up = Vector((1, 0, 0)).cross(t)
        items.append((c, t * pitch * 0.56, up * h, Vector((0.0032 if i % 2 else 0.0046, 0, 0))))
    blocks(items, mat)


def spring(a, b, r, turns, wire, mat=CHROME, per=10):
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    s = d.cross(Vector((1, 0, 0)) if abs(d.x) < 0.9 else Vector((0, 1, 0))).normalized()
    u = d.cross(s)
    n = int(turns * per)
    rods([[a.lerp(b, i / n) + (s * cos(tau * i / per) + u * sin(tau * i / per)) * r for i in range(n + 1)]], wire, mat, 5)


def headlamp(loc, r, depth=0.10, shell=CHROME, rim=CHROME, tilt=0.0, grid=False):
    """Far rodó cap a +Y: closca bombada, cèrcol i vidre."""
    with group(loc, (-pi / 2 + tilt, 0, 0)):
        turn([(0, -depth), (r * 0.45, -depth * 0.92), (r * 0.80, -depth * 0.60), (r * 0.97, -depth * 0.2), (r * 0.98, 0.0), (0, 0.0)], shell, segs=26, smooth=0, angle=60)
        turn([(0, -0.004), (r * 0.92, -0.004), (r * 0.90, 0.006), (r * 0.55, 0.018), (0, 0.022)], LENS, segs=24, angle=60)
        ring(r * 0.965, r * 0.075, (0, 0, 0.002), rim, a=26, b=8)
        if grid:
            rods([[(-r * 0.95, q * r, 0.024), (r * 0.95, q * r, 0.024)] for q in (-0.45, 0, 0.45)] + [[(q * r, -r * 0.95, 0.027), (q * r, r * 0.95, 0.027)] for q in (-0.45, 0, 0.45)], 0.0022, IRON, 5)
            ring(r * 1.0, 0.004, (0, 0, 0.022), IRON, a=22, b=5)


def tail_lamp(loc, r=0.026, mat=BLACK):
    with group(loc, (pi / 2, 0, 0)):
        turn([(0, -0.030), (r * 0.8, -0.028), (r * 1.1, -0.006), (r * 1.1, 0.002), (0, 0.002)], mat, segs=16)
        turn([(0, 0), (r, 0), (r * 0.92, 0.012), (r * 0.5, 0.020), (0, 0.022)], RED, segs=16)


def grip(a, b, r, mat=BLACK):
    a, b = Vector(a), Vector(b)
    d = b - a
    q = d.to_track_quat("Z", "Y").to_euler()
    l = d.length
    with group(a, q):
        prof = [(0, 0), (r * 1.25, 0), (r * 1.25, l * 0.05), (r, l * 0.08)]
        for i in range(5):
            t = 0.12 + 0.155 * i
            prof += [(r * 1.08, l * t), (r * 1.08, l * (t + 0.10)), (r * 0.96, l * (t + 0.115)), (r * 0.96, l * (t + 0.15))]
        turn(prof + [(r * 1.18, l * 0.93), (r * 1.1, l), (0, l)], mat, segs=12)


def lever(a, b, mat=CHROME, drop=0.03):
    """Maneta de fre o embragatge, de la brida `a` a la punta `b`."""
    a, b = Vector(a), Vector(b)
    m = a.lerp(b, 0.45) + Vector((0, drop, -0.004))
    F.pipe([a, a.lerp(m, 0.6) + Vector((0, drop * 0.3, 0)), m, b + Vector((0, drop * 0.6, 0))], 0.0045, mat, 0.03, 7, 3, 0.0035)
    F.ball(0.0065, b + Vector((0, drop * 0.6, 0)), mat, segs=8)
    F.box((0.020, 0.024, 0.018), a + Vector((0, 0.004, 0)), mat, 0.004)


def plank(a, b, w, t, face, seed, mat, jag=0.02):
    from furn_camp import board
    return board(a, b, w, t, face, seed, mat, jag)


def stack_hull(rings, mat, angle=45.0):
    o = loft(rings, "Safata", mat)
    L._shade(o, angle)
    return add(o)


def oval(w, d, z, e=0.5, n=28, x=0.0, y=0.0):
    """Anell superel·líptic horitzontal, per a safates i dipòsits."""
    out = []
    for i in range(n):
        a = tau * (i + 0.5) / n
        c, s = cos(a), sin(a)
        out.append((x + w / 2 * abs(c) ** e * (1 if c > 0 else -1), y + d / 2 * abs(s) ** e * (1 if s > 0 else -1), z))
    return out


def lighten(target, keep=("Filferros", "Tacs", "Plat", "Vidre"), over=130, floor=0.45):
    """Redueix les malles corbes més denses fins a acostar-se al pressupost `target` de triangles."""
    def count(o):
        return sum(len(p.vertices) - 2 for p in o.data.polygons)
    sizes = {o: count(o) for o in P}
    total = sum(sizes.values())
    big = [o for o in P if sizes[o] > over and not o.name.startswith(keep)]
    pool = sum(sizes[o] for o in big)
    if total <= target or not pool:
        return
    ratio = max(floor, 1 - (total - target) / pool)
    for o in big:
        mod = o.modifiers.new("Alleuger", "DECIMATE")
        mod.ratio = ratio
        L._apply_mods(o)
        L._shade(o, 60.0)
    kinds = {}
    for o in P:
        k = o.name.split(".")[0]
        kinds[k] = kinds.get(k, 0) + count(o)
    print("ALLEUGERIT", total, "->", sum(kinds.values()), "ratio %.2f" % ratio, kinds)
