"""Ajudants dels mobles de sala de la reserva: entapissats, corbats, trenats i mantes."""
from math import cos, pi, sin, tau

import bmesh
from mathutils import Vector, noise

import mansion_builder_lib as L
from furn_lib import add, group, ring, sheet, turn
from pilot_car import catmull, loft, new_object


def tube(path, r, mat, segs=8, closed=False):
    """Tub que segueix tots els punts; `r` és un radi o una llista de radis."""
    path = [Vector(q) for q in path]
    n = len(path)
    rad = r if isinstance(r, (list, tuple)) else [r] * n
    bm, rows, side = bmesh.new(), [], None
    for i, q in enumerate(path):
        a = path[(i - 1) % n] if closed else path[max(i - 1, 0)]
        b = path[(i + 1) % n] if closed else path[min(i + 1, n - 1)]
        d = (b - a).normalized()
        if side is None:
            side = d.cross(Vector((0, 0, 1)))
            if side.length < 0.15:
                side = d.cross(Vector((0, 1, 0)))
        side = (side - d * side.dot(d)).normalized()
        up = d.cross(side)
        rows.append([bm.verts.new(q + (side * cos(tau * j / segs) + up * sin(tau * j / segs)) * rad[i]) for j in range(segs)])
    for i in range(n if closed else n - 1):
        a, b = rows[i], rows[(i + 1) % n]
        for j in range(segs):
            bm.faces.new((a[j], a[(j + 1) % segs], b[(j + 1) % segs], b[j]))
    if not closed:
        bm.faces.new(rows[0])
        bm.faces.new(rows[-1])
    obj = new_object(bm, "Tub", mat)
    L._shade(obj, 50.0)
    return add(obj)


def bend(points, r, mat, steps=5, segs=8):
    """Tub suau; cada punt pot dur un quart valor amb el radi en aquell lloc."""
    path = catmull([Vector(q[:3]) for q in points], steps)
    if len(points[0]) == 4:
        rad = []
        for a, b in zip(points, points[1:]):
            rad += [a[3] + (b[3] - a[3]) * i / steps for i in range(steps)]
        r = rad + [points[-1][3]]
    return tube(path, r, mat, segs)


def loop(points, r, mat, steps=5, segs=8):
    """Tub suau tancat."""
    pts = [Vector(q) for q in points]
    full = catmull(pts[-2:] + pts + pts[:3], steps)
    return tube(full[2 * steps:(2 + len(pts)) * steps], r, mat, segs, True)


def coil(a, b, r, turns, wire, mat, waist=0.75, n=8, segs=4):
    """Molla de matalàs, més estreta pel mig."""
    a, b = Vector(a), Vector(b)
    m = int(turns * n)
    pts = []
    for i in range(m + 1):
        t = i / m
        k = r * (waist + (1 - waist) * abs(2 * t - 1) ** 1.5)
        pts.append(a.lerp(b, t) + Vector((cos(tau * turns * t) * k, sin(tau * turns * t) * k, 0)))
    tube(pts, wire, mat, segs)


def pad(fn, nu, nv, thick, mat, p=5.0, ribs=0, mod=None, wrinkle=0.003, seed=0, rib_depth=0.3):
    """Entapissat: superfície `fn(u, v)` amb gruix, cantells rodons i cantonades arrodonides.

    `p` baix fa el cantell més tou; `ribs` hi fa canals al llarg de v; `mod(u, v)` escala
    el gruix (botons, trossos enfonsats).
    """
    def length(line_):
        pts = [Vector(line_(k / 8)) for k in range(9)]
        return sum((b - a).length for a, b in zip(pts, pts[1:]))
    lu, lv = length(lambda t: fn(t, 0.5)), length(lambda t: fn(0.5, t))
    edge = min(thick / 2 * (1 + max(0.0, 8 - p) * 0.14), 0.42 * min(lu, lv))
    corner = min(edge * 1.5, 0.48 * min(lu, lv))
    lap = [edge * (1 - cos(pi / 2 * k / 3)) for k in range(4)]

    def ticks(total, inner):
        k = [d / total for d in lap]
        return k + [k[3] + (1 - 2 * k[3]) * i / inner for i in range(1, inner)] + [1 - q for q in reversed(k)]
    us = ticks(lu, ribs * 4 if ribs else max(2, nu - 5))
    vs = ticks(lv, max(2, nv - 5))
    a, b = len(us) - 1, len(vs) - 1

    def settle_(u, v):
        """Fa rodona la cantonada i torna també la distància fins a la vora."""
        du, dv = min(u, 1 - u) * lu, min(v, 1 - v) * lv
        x, y = max(0.0, 1 - du / corner), max(0.0, 1 - dv / corner)
        if x > 0 and y > 0:
            m = max(x, y)
            k = m / (x * x + y * y) ** 0.5
            du, dv = corner * (1 - x * k), corner * (1 - y * k)
            return (du / lu if u < 0.5 else 1 - du / lu), (dv / lv if v < 0.5 else 1 - dv / lv), corner * (1 - m)
        return u, v, min(du, dv)
    spot = [[settle_(u, v) for v in vs] for u in us]
    bm, front, back = bmesh.new(), {}, {}
    h = 1e-3
    for i in range(a + 1):
        for j in range(b + 1):
            u, v, d = spot[i][j]
            c = Vector(fn(u, v))
            c = c + noise.noise_vector(c * 9 + Vector((seed * 3.7, seed, 0))) * wrinkle
            if i in (0, a) or j in (0, b):
                front[i, j] = back[i, j] = bm.verts.new(c)
                continue
            du = Vector(fn(min(1, u + h), v)) - Vector(fn(max(0, u - h), v))
            dv = Vector(fn(u, min(1, v + h))) - Vector(fn(u, max(0, v - h)))
            n = du.cross(dv).normalized()
            t = 1 - min(1.0, d / edge)
            e = thick / 2 * max(0.0, 1 - t * t) ** 0.5
            if ribs:
                w = max(0.0, min(1.0, (us[i] - us[3]) / (1 - 2 * us[3])))
                e *= 1 - rib_depth + rib_depth * abs(sin(pi * ribs * w))
            elif p < 6:
                e *= 0.86 + 0.14 * sin(pi * u) * sin(pi * v)
            if mod:
                e *= mod(u, v)
            front[i, j], back[i, j] = bm.verts.new(c + n * e), bm.verts.new(c - n * e)
    for s in (front, back):
        for i in range(a):
            for j in range(b):
                q = (s[i, j], s[i + 1, j], s[i + 1, j + 1], s[i, j + 1])
                if bm.faces.get(q) is None:
                    bm.faces.new(q)
    obj = new_object(bm, "Entapissat", mat)
    L._shade(obj, 85.0)
    return add(obj)


def block(x0, x1, y0, y1, z, thick, mat, n=10, ribs=0, sag=0.0, seed=0, p=7.0, tilt=0.0, sag_at=(0.5, 0.45)):
    """Coixí de seient de cantells rodons, amb enfonsada on s'hi seia."""
    return pad(lambda u, v: (x0 + (x1 - x0) * u, y0 + (y1 - y0) * v, z + tilt * (0.5 - v) - sag * max(0.0, 1 - 4 * (u - sag_at[0]) ** 2) * max(0.0, 1 - 4 * (v - sag_at[1]) ** 2)),
               n, max(8, int(n * 0.9)), thick, mat, p, ribs, None, 0.005, seed)


def side(pts, width, x, mat, bevel=0.006):
    """Peça plana retallada de perfil: punts (y, z), gruix al llarg de X."""
    return add(L.prism_xz(pts, width, 0.0, mat, bevel, (x, 0, 0), (0, 0, pi / 2)))


def face(pts, depth, y, mat, bevel=0.006):
    """Peça plana retallada de cara: punts (x, z), gruix al llarg de Y."""
    return add(L.prism_xz(pts, depth, y, mat, bevel))


def top(pts, z0, z1, mat, bevel=0.006):
    return add(L.prism_xy(pts, z0, z1, mat, bevel))


def smooth2(pts, steps=4, closed=False):
    """Corba un perfil pla de punts (a, b)."""
    if closed:
        n = len(pts)
        q = catmull([Vector((a, b, 0)) for a, b in pts[-2:] + pts + pts[:3]], steps)[2 * steps:(2 + n) * steps]
    else:
        q = catmull([Vector((a, b, 0)) for a, b in pts], steps)
    return [(v.x, v.y) for v in q]


def oval(rx, ry, n=32, p=2.0, cx=0.0, cy=0.0):
    out = []
    for i in range(n):
        c, s = cos(tau * i / n), sin(tau * i / n)
        out.append((cx + rx * abs(c) ** (2 / p) * (1 if c >= 0 else -1), cy + ry * abs(s) ** (2 / p) * (1 if s >= 0 else -1)))
    return out


def blob(fn, nu, nv, mat, angle=70.0):
    """Volum tancat de revolució irregular: `fn(a, v)` amb v de baix (0) a dalt (1)."""
    obj = loft([[fn(tau * i / nu, j / nv) for i in range(nu)] for j in range(nv + 1)], "Volum", mat)
    L._shade(obj, angle)
    return add(obj)


def along(points, steps=6):
    """Camí suau (y, z): torna una funció de 0..1 segons la llargada recorreguda."""
    path = catmull([Vector((0, a, b)) for a, b in points], steps)
    acc = [0.0]
    for a, b in zip(path, path[1:]):
        acc.append(acc[-1] + (b - a).length)

    def at(t):
        d = max(0.0, min(1.0, t)) * acc[-1]
        i = 0
        while i < len(path) - 2 and acc[i + 1] < d:
            i += 1
        q = path[i].lerp(path[i + 1], (d - acc[i]) / max(1e-6, acc[i + 1] - acc[i]))
        return q.y, q.z
    return at


def skin(cells, mat, flip=False):
    """Moltes làmines fines d'una sola cara en una sola malla: (fn, nu, nv)."""
    bm = bmesh.new()
    for fn, nu, nv in cells:
        rows = [[bm.verts.new(fn(u / nu, v / nv)) for u in range(nu + 1)] for v in range(nv + 1)]
        for v in range(nv):
            for u in range(nu):
                q = (rows[v][u], rows[v][u + 1], rows[v + 1][u + 1], rows[v + 1][u])
                bm.faces.new(q[::-1] if flip else q)
    mesh = L.bpy.data.meshes.new("Lamines")
    bm.to_mesh(mesh)
    bm.free()
    obj = L.bpy.data.objects.new("Lamines", mesh)
    L.bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    L._shade(obj, 70.0)
    return add(obj)


def granny(fn, cols, rows, mats, base, flip=False, thick=0.007, seed=0):
    """Manta de quadres de ganxet: base clara i quadrets de colors amb el cor d'un altre color."""
    sheet(fn, cols * 3, rows * 3, thick, base)

    def lifted(u0, u1, v0, v1, off):
        def at(u, v):
            a, b = u0 + (u1 - u0) * u, v0 + (v1 - v0) * v
            q = Vector(fn(a, b))
            n = (Vector(fn(a + 0.004, b)) - Vector(fn(a - 0.004, b))).cross(Vector(fn(a, b + 0.004)) - Vector(fn(a, b - 0.004))).normalized()
            return q + n * (-off if flip else off)
        return at
    cells = {}
    for i in range(cols):
        for j in range(rows):
            for k, (m, off) in enumerate(((0.10, 0.0065), (0.30, 0.0095))):
                mat = mats[(i * 2 + j * 3 + k * (1 + (i + j) % 2) + seed) % len(mats)]
                cells.setdefault(mat, []).append((lifted((i + m) / cols, (i + 1 - m) / cols, (j + m) / rows, (j + 1 - m) / rows, off), 3 if k == 0 else 2, 3 if k == 0 else 2))
    for mat, c in cells.items():
        skin(c, mat, flip)


def fringe(points, drop, mat, every=0.022, r=0.004, sway=0.006):
    """Serrell: brins que pengen al llarg d'una línia de punts."""
    bm = bmesh.new()
    pts = [Vector(q) for q in points]
    k = 0
    for a, b in zip(pts, pts[1:]):
        n = max(1, int((b - a).length / every))
        for i in range(n):
            q = a.lerp(b, i / n)
            d = Vector((sin(k * 2.3) * sway, cos(k * 1.7) * sway, -drop * (0.94 + 0.06 * sin(k * 5.1))))
            k += 1
            top_ = [bm.verts.new(q + Vector((cos(tau * j / 3), sin(tau * j / 3), 0)) * r) for j in range(3)]
            bot = [bm.verts.new(q + d + Vector((cos(tau * j / 3), sin(tau * j / 3), 0)) * r * 0.8) for j in range(3)]
            for j in range(3):
                bm.faces.new((top_[j], top_[(j + 1) % 3], bot[(j + 1) % 3], bot[j]))
            bm.faces.new(bot)
            bm.faces.new(top_)
    return add(new_object(bm, "Serrell", mat))


def studs(points, normal, r, mat, h=0.45):
    """Claus de tapisser: cúpules petites, totes en una malla."""
    nrm = Vector(normal).normalized()
    a = nrm.cross(Vector((0, 0, 1)) if abs(nrm.z) < 0.9 else Vector((1, 0, 0))).normalized()
    b = nrm.cross(a)
    bm = bmesh.new()
    for q in points:
        q = Vector(q)
        rows = [[bm.verts.new(q + (a * cos(tau * j / 6) + b * sin(tau * j / 6)) * r * k + nrm * r * e) for j in range(6)]
                for k, e in ((0.95, -0.3), (1.0, 0.05), (0.6, h * 0.85))]
        tip = bm.verts.new(q + nrm * r * h)
        for m, n in zip(rows, rows[1:]):
            for j in range(6):
                bm.faces.new((m[j], m[(j + 1) % 6], n[(j + 1) % 6], n[j]))
        for j in range(6):
            bm.faces.new((rows[-1][j], rows[-1][(j + 1) % 6], tip))
        bm.faces.new(rows[0])
    obj = new_object(bm, "Claus", mat)
    L._shade(obj, 60.0)
    return add(obj)


def line(a, b, n):
    a, b = Vector(a), Vector(b)
    return [a.lerp(b, i / (n - 1)) for i in range(n)]


def decal(w, h, loc, mat, rot=(0, 0, 0), uv=(0, 0, 1, 1)):
    """Làmina dreta cap a -Y amb un tros de la textura."""
    bm = bmesh.new()
    lay = bm.loops.layers.uv.new("UVMap")
    vs = [bm.verts.new((sx * w / 2, 0, sz * h / 2)) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    f = bm.faces.new(vs)
    for lp, c in zip(f.loops, ((uv[0], uv[1]), (uv[2], uv[1]), (uv[2], uv[3]), (uv[0], uv[3]))):
        lp[lay].uv = c
    mesh = L.bpy.data.meshes.new("Lamina")
    bm.to_mesh(mesh)
    bm.free()
    obj = L.bpy.data.objects.new("Lamina", mesh)
    L.bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def wicker(fn, nu, nv, mat="MAT_RvWicker", amp=0.0045, thick=0.007):
    """Trena de vímet: el pla puja i baixa alternant com l'ordit i la trama."""
    def woven(u, v):
        i, j = round(u * nu), round(v * nv)
        q = Vector(fn(u, v))
        e = 1e-3
        n = (Vector(fn(min(1, u + e), v)) - Vector(fn(max(0, u - e), v))).cross(Vector(fn(u, min(1, v + e))) - Vector(fn(u, max(0, v - e))))
        return q + n.normalized() * (amp if (i // 2 + j) % 2 else -amp)
    return sheet(woven, nu, nv, thick, mat, 28.0)


def cane(fn, nu, nv, mat="MAT_FnRush", r=0.0016, inside=None):
    """Reixeta: canyes fines creuades; `inside(u, v)` retalla la forma."""
    def run(pts):
        cur = []
        for u, v in pts + [(None, None)]:
            if u is not None and (inside is None or inside(u, v)):
                cur.append(fn(u, v))
            else:
                if len(cur) > 1:
                    tube(cur, r, mat, 4)
                cur = []
    for i in range(1, nu):
        run([(i / nu, k / 10) for k in range(11)])
    for j in range(1, nv):
        run([(k / 10, j / nv) for k in range(11)])


def cabriole(x, y, h, dx, dy, mat, r=0.034, segs=10):
    """Pota corbada d'estil, amb el genoll cap enfora i peu de volta."""
    bend([(x, y, h, r), (x + dx * 0.55, y + dy * 0.55, h * 0.80, r * 1.08), (x + dx * 0.35, y + dy * 0.35, h * 0.45, r * 0.62),
          (x + dx * 0.10, y + dy * 0.10, h * 0.16, r * 0.42), (x + dx * 0.75, y + dy * 0.75, 0.020, r * 0.62), (x + dx * 0.95, y + dy * 0.95, 0.011, r * 0.30)], 0, mat, 3, segs)


def rolled_arm(s, x, y0, y1, z0, ztop, R, mat, trim, wood=None):
    """Braç de volta: secció de bolet que corre cap enrere, amb disc al davant."""
    zc = ztop - R
    pts = [(-0.062, z0), (-0.062, zc - R * 0.62)]
    pts += [(R * 0.30 + R * cos(a), zc + R * sin(a)) for a in [pi * (1.17 - 1.52 * i / 14) for i in range(15)]]
    pts += [(0.066, zc - R * 0.90), (0.066, z0)]
    ca, cz = 0.02, (z0 + ztop) / 2
    rings = []
    for y, k in ((y0, 0.93), (y0 + 0.008, 0.975), (y0 + 0.024, 1.0), (y1, 1.0), (y1 + 0.01, 0.97)):
        rings.append([(x + s * (ca + (a - ca) * k), y, cz + (z - cz) * k) for a, z in pts])
    obj = loft(rings, "Brac", mat)
    L._shade(obj, 50.0)
    add(obj)
    c = (x + s * R * 0.30, y0 - 0.001, zc)
    ring(R * 0.80, 0.0055, c, trim, (pi / 2, 0, 0), 24, 6)
    turn([(0, -0.004), (R * 0.42, -0.004), (R * 0.40, 0.008), (R * 0.2, 0.014), (0, 0.015)], wood or trim, c, (pi / 2, 0, 0), 18)


def lie(loc, rot, fn, *a, **k):
    with group(loc, rot):
        fn(*a, **k)
