"""Ajudants dels objectes petits: blocs arrodonits, volums orgànics, cadenes i cares impreses dels atles."""
from math import cos, pi, sin, tau

import bmesh
import bpy
from mathutils import Matrix, Vector, noise

import mansion_builder_lib as L
from furn_lib import add, pipe, ring
from pilot_car import catmull, loft, new_object

PAPER, FACES = "MAT_RvTex_objectes_paper", "MAT_RvTex_objectes_cares"
# Retall de cada cara impresa als atles que pinta `pinta_objectes.ps1`: material, x, y, ample i alt en píxels.
CELLS = {
    "diari": (PAPER, 0, 0, 400, 560), "diari_dalt": (PAPER, 0, 0, 400, 280), "mapa": (PAPER, 400, 0, 624, 440),
    "pag_e": (PAPER, 400, 440, 210, 290), "pag_d": (PAPER, 610, 440, 210, 290), "carta": (PAPER, 822, 442, 200, 286),
    "foto_casa": (PAPER, 400, 730, 200, 145), "foto_platja": (PAPER, 600, 730, 200, 145), "foto_grup": (PAPER, 800, 730, 224, 145),
    "home": (PAPER, 400, 875, 110, 149), "dona": (PAPER, 510, 875, 110, 149), "b100": (PAPER, 0, 560, 300, 130), "b500": (PAPER, 0, 690, 300, 130),
    "sobre": (PAPER, 0, 820, 260, 165), "tren": (PAPER, 300, 560, 100, 260), "postal": (PAPER, 620, 875, 404, 149),
    "hores": (FACES, 0, 0, 256, 256), "romans": (FACES, 256, 0, 256, 256), "rosa": (FACES, 512, 0, 256, 256), "escacs": (FACES, 768, 0, 256, 256),
    "dial": (FACES, 0, 256, 512, 96), "geiger": (FACES, 512, 256, 256, 160), "bar": (FACES, 780, 256, 160, 160), "cinta": (FACES, 0, 352, 512, 32),
    "tabac": (FACES, 0, 570, 130, 200), "municio": (FACES, 140, 570, 300, 150), "botiqui": (FACES, 440, 570, 200, 200),
    "hotel": (FACES, 640, 570, 128, 128), "cartagena": (FACES, 768, 570, 128, 128), "fragil": (FACES, 896, 570, 128, 128),
    "azahar": (FACES, 0, 920, 160, 104), "extintor": (FACES, 160, 920, 200, 104), "gasolina": (FACES, 360, 920, 200, 104),
    "oli": (FACES, 560, 920, 200, 104), "esmalt": (FACES, 760, 920, 200, 104),
}
CELLS.update({"naip%d" % i: (FACES, 96 * i, 420, 96, 140) for i in range(8)})
CELLS.update({"domino%d" % i: (FACES, 64 * i, 780, 64, 128) for i in range(8)})


def _uv(cell, u, v):
    _, x, y, w, h = CELLS[cell]
    return (x + w * u) / 1024, 1 - (y + h * (1 - v)) / 1024


def printed(fn, cell, nu=1, nv=1, turned=False):
    """Superfície impresa: `fn(u, v)` dona el punt; u cap a la dreta i v cap amunt del dibuix."""
    bm = bmesh.new()
    layer = bm.loops.layers.uv.new("UVMap")
    rows = [[bm.verts.new(fn(u / nu, v / nv)) for u in range(nu + 1)] for v in range(nv + 1)]
    for v in range(nv):
        for u in range(nu):
            ks = ((u, v), (u + 1, v), (u + 1, v + 1), (u, v + 1))
            face = bm.faces.new([rows[b][a] for a, b in ks])
            for loop, (a, b) in zip(face.loops, ks):
                p = (a / nu, b / nv)
                loop[layer].uv = _uv(cell, *((p[1], 1 - p[0]) if turned else p))
    return _mesh(bm, cell)


def _mesh(bm, cell):
    mesh = bpy.data.meshes.new("Imprès")
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("Imprès", mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, CELLS[cell][0])
    L._shade(obj, 60.0)
    return add(obj)


def decal(w, h, cell, loc, rot=(0, 0, 0), turned=False):
    """Làmina impresa plana, de cara amunt; amb rot=(pi/2, 0, 0) mira a -Y."""
    obj = printed(lambda u, v: Vector(((u - 0.5) * w, (v - 0.5) * h, 0)), cell, turned=turned)
    obj.location, obj.rotation_euler = loc, rot
    return obj


def disc(r, cell, loc, rot=(0, 0, 0), k=0.465, segs=28):
    """Esfera impresa rodona."""
    bm = bmesh.new()
    layer = bm.loops.layers.uv.new("UVMap")
    pts = [(cos(tau * i / segs), sin(tau * i / segs)) for i in range(segs)]
    face = bm.faces.new([bm.verts.new((a * r, b * r, 0)) for a, b in pts])
    for loop, (a, b) in zip(face.loops, pts):
        loop[layer].uv = _uv(cell, 0.5 + a * k, 0.5 + b * k)
    obj = _mesh(bm, cell)
    obj.location, obj.rotation_euler = loc, rot
    return obj


def place(obj, loc, rot):
    obj.location, obj.rotation_euler = loc, rot
    return obj


def rrect(w, d, r, n=4):
    """Rectangle de cantonades rodones, en sentit antihorari."""
    r = min(r, w * 0.499, d * 0.499)
    out = []
    for q, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        for i in range(n + 1):
            a = pi / 2 * (q + i / n)
            out.append((sx * (w / 2 - r) + r * cos(a), sy * (d / 2 - r) + r * sin(a)))
    return out


def slab(w, d, h, mat, loc=(0, 0, 0), rot=(0, 0, 0), r=0.01, e=0.003, n=4, k=2, top=1.0, angle=50.0):
    """Bloc de cantonades rodones i cantells suaus, amb la base a z = 0; `top` l'estreny a dalt."""
    e = min(e, h * 0.49)
    levels = [(e * (1 - sin(pi / 2 * i / k)), e * (1 - cos(pi / 2 * i / k))) for i in range(k + 1)]
    levels += [(b, h - a) for b, a in reversed([(x, y) for x, y in levels])]
    rows = []
    for inset, z in levels:
        s = 1 + (top - 1) * z / h
        rows.append([(x, y, z) for x, y in rrect(w * s - 2 * inset, d * s - 2 * inset, max(r - inset, 0.0002), n)])
    obj = loft(rows, "Bloc", mat)
    L._shade(obj, angle)
    return place(add(obj), loc, rot)


def poly(pts, t, mat, loc=(0, 0, 0), rot=(0, 0, 0), e=0.0, angle=35.0):
    """Planxa de gruix `t` amb contorn lliure (x, y) i base a z = 0."""
    obj = loft([[(x, y, z) for x, y in pts] for z in (0.0, t)], "Planxa", mat)
    if e:
        md = obj.modifiers.new("Bevell", "BEVEL")
        md.width, md.segments, md.limit_method, md.angle_limit = e, 1, "ANGLE", 0.7
        L._apply_mods(obj)
    L._shade(obj, angle)
    return place(add(obj), loc, rot)


def rod(a, b, r, mat, segs=10, taper=None):
    return pipe([a, b], r, mat, 0, segs, 1, taper)


def organic(pts, radii, mat, segs=12, steps=3, cap=(True, True), lump=0.0, seed=0, freq=30.0, angle=80.0):
    """Volum suau que segueix un camí; radis (a, b): a queda cap a X (o Y si el camí va per X)."""
    radii = [(q, q) if isinstance(q, (int, float)) else q for q in radii]
    path = catmull([Vector(q) for q in pts], steps)
    rad = catmull([Vector((a, b, 0)) for a, b in radii], steps)
    rows, side = [], None
    n = len(path)
    dirs = [(path[min(i + 1, n - 1)] - path[max(i - 1, 0)]).normalized() for i in range(n)]
    items = [(path[i], dirs[i], rad[i].x, rad[i].y) for i in range(n)]
    for end, first in ((0, True), (-1, False)):
        if cap[end]:
            q, d, a, b = items[end]
            m, s = min(a, b), -1 if first else 1
            extra = [(q + d * s * m * sin(t), d, a - m * (1 - cos(t)), b - m * (1 - cos(t))) for t in (0.5, 0.95, 1.35)]
            items = extra[::-1] + items if first else items + extra
    for q, d, a, b in items:
        if side is None:
            side = Vector((1, 0, 0)) if abs(d.x) < 0.8 else Vector((0, 1, 0))
        side = (side - d * side.dot(d)).normalized()
        up = d.cross(side)
        row = []
        for j in range(segs):
            t = tau * j / segs
            v = q + side * cos(t) * max(a, 1e-4) + up * sin(t) * max(b, 1e-4)
            if lump:
                v = v + noise.noise_vector(v * freq + Vector((seed * 3.7, 1, 2))) * lump
            row.append(v)
        rows.append(row)
    obj = loft(rows, "Orgànic", mat)
    L._shade(obj, angle)
    return add(obj)


def sack(levels, mat, segs=20, p=2.0, steps=2, folds=0, amp=0.0, lump=0.0, seed=0, freq=12.0, angle=70.0):
    """Volum per nivells (z, rx, ry[, cx, cy]) de secció superel·líptica, amb plecs i bonys."""
    full = [tuple(q) + (0.0,) * (5 - len(q)) for q in levels]
    a = catmull([Vector(q[:3]) for q in full], steps) if steps > 1 else [Vector(q[:3]) for q in full]
    b = catmull([Vector((q[3], q[4], 0)) for q in full], steps) if steps > 1 else [Vector((q[3], q[4], 0)) for q in full]
    rows = []
    for (z, rx, ry), c in zip(a, b):
        row = []
        for j in range(segs):
            t = tau * j / segs
            x, y = cos(t), sin(t)
            f = 1 + amp * sin(folds * t + seed) if folds else 1
            q = Vector((c.x + max(rx, 1e-4) * f * abs(x) ** (2 / p) * (1 if x > 0 else -1), c.y + max(ry, 1e-4) * f * abs(y) ** (2 / p) * (1 if y > 0 else -1), z))
            if lump:
                q += noise.noise_vector(q * freq + Vector((seed * 5.1, 3, 1))) * lump * min(1.0, rx / 0.02)
            row.append(q)
        rows.append(row)
    obj = loft(rows, "Sac", mat)
    L._shade(obj, angle)
    return add(obj)


def links(path, mat, r=0.0042, wire=0.0009, step=None, a=10, b=4):
    """Cadena d'anelles alternades al llarg d'una corba."""
    fine = catmull([Vector(q) for q in path], 24)
    step = step or r * 1.55
    acc, i, last = 0.0, 0, fine[0]
    for q, nxt in zip(fine, fine[1:]):
        acc += (nxt - q).length
        if acc >= step:
            d = (nxt - last).normalized()
            obj = ring(r, wire, nxt, mat, (0, 0, 0), a, b)
            obj.scale = (1.25, 0.8, 1)
            quat = d.to_track_quat("X", "Z")
            obj.rotation_euler = (quat.to_matrix() @ Matrix.Rotation(pi / 2 if i % 2 else 0.25, 3, "X")).to_euler()
            i, acc, last = i + 1, 0.0, nxt


def rope(path, r, mat, segs=6, steps=5):
    """Corda o cable solt que passa suaument per tots els punts."""
    pts = catmull([Vector(q) for q in path], steps)
    return tube(pts, r, mat, segs)


def coil(R, r, turns, mat, z0=0.0, pitch=None, wobble=0.0, segs=6, per=18, grow=0.0):
    """Rotlle de corda o cable estirat a terra."""
    pitch = pitch if pitch is not None else 2 * r * 0.9
    n = int(turns * per)
    pts = []
    for i in range(n + 1):
        t = tau * i / per
        q = R + grow * i / per + wobble * sin(t * 1.37 + 1)
        pts.append((q * cos(t), q * sin(t), z0 + r + pitch * i / per + wobble * 0.4 * (1 + sin(t * 2.3))))
    tube(pts, r, mat, segs)
    return pts


def hands(r, a, b, z=0.0, mat="MAT_FnInk"):
    """Agulles d'hora i minut sobre una esfera de cara amunt (angles horaris en radians)."""
    for ang, l, w, dz in ((a, 0.52, 0.09, 0.0), (b, 0.80, 0.055, 0.0012)):
        d, s = Vector((sin(ang), cos(ang), 0)), Vector((cos(ang), -sin(ang), 0))
        poly([tuple((d * q + s * k)[:2]) for q, k in ((-r * 0.16, -w * r * 0.5), (r * l * 0.6, -w * r * 0.7), (r * l, 0), (r * l * 0.6, w * r * 0.7), (-r * 0.16, w * r * 0.5))], 0.0008, mat, (0, 0, z + dz))


def tube(pts, r, mat, segs=6):
    """Tub d'un sol anell per punt (més lleuger que `pipe` a les corbes llargues)."""
    pts = [Vector(q) for q in pts]
    rows, side = [], None
    for i, q in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        if side is None:
            side = d.cross(Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((0, 1, 0)))
        side = (side - d * side.dot(d)).normalized()
        up = d.cross(side)
        rows.append([q + (side * cos(tau * j / segs) + up * sin(tau * j / segs)) * r for j in range(segs)])
    obj = loft(rows, "Tub", mat)
    L._shade(obj, 60.0)
    return add(obj)


def grounded(fn, mount="sobretaula"):
    """Construeix la peça i la deixa centrada i tocant el pla on va."""
    from furn_lib import P

    def build():
        fn()
        if mount == "paret":
            return
        bpy.context.view_layer.update()
        pts = [o.matrix_world @ v.co for o in P for v in o.data.vertices]
        lo, hi = ([f(q[i] for q in pts) for i in range(3)] for f in (min, max))
        shift = Matrix.Translation((-(lo[0] + hi[0]) / 2, -(lo[1] + hi[1]) / 2, -lo[2]))
        for o in P:
            o.matrix_world = shift @ o.matrix_world
    return build


def catalogue(rows):
    return {name: (grounded(fn, mount), text, mount, tags) for name, (fn, text, mount, tags) in rows.items()}


def lining(rows, mat, end=True, angle=50.0):
    """Com `loft`, però obert pel primer anell (i pel darrer si `end` és fals): folres i vores."""
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in row] for row in rows]
    n = len(vs[0])
    for a, b in zip(vs, vs[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    if end:
        bm.faces.new(vs[-1])
    obj = new_object(bm, "Folre", mat)
    L._shade(obj, angle)
    return add(obj)


def hoop(profile, mat, loc=(0, 0, 0), rot=(0, 0, 0), segs=28, angle=40.0):
    """Peça tornejada foradada: el perfil es tanca sobre si mateix, sense les tapes de `turn`."""
    bm = bmesh.new()
    vs = [[bm.verts.new((r * cos(tau * i / segs), r * sin(tau * i / segs), z)) for r, z in profile] for i in range(segs)]
    n = len(profile)
    for a, b in zip(vs, vs[1:] + vs[:1]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    obj = new_object(bm, "Anell", mat)
    L._shade(obj, angle)
    return place(add(obj), loc, rot)
