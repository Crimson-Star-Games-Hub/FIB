"""Ajudants dels rètols: lletres amb volum, neons, plaques, marcs, bombetes i suports de ferro."""
import os
from math import cos, hypot, pi, sin, tau

import bmesh
import bpy
from mathutils import Matrix, Vector

import mansion_builder_lib as L
from furn_lib import P, add, box, cyl, group, pipe, ring, turn
from pilot_car import loft, new_object

FONTS = "C:/Windows/Fonts/"
GILL, GILLX, DECO, SLAB, FAT = "GILB____.TTF", "GILSANUB.TTF", "BROADW.TTF", "ROCKB.TTF", "COOPBL.TTF"
ROMAN, TITLE, COND, HAND, BRUSH = "PERTIBD.TTF", "CASTELAR.TTF", "TCCB____.TTF", "segoeprb.ttf", "FORTE.TTF"
PLAY, SCRIPT, STENCIL, BERN, TWCEN = "PLAYBILL.TTF", "MAGNETOB.TTF", "STENCIL.TTF", "BERNHC.TTF", "TCB_____.TTF"
IRON, BRASS, BLACK, STEEL, RUST = "MAT_FnIron", "MAT_FnBrass", "MAT_FnBlack", "MAT_FnSteel", "MAT_FnRust"
GOLD, GILT, ZINC, BRONZE = "MAT_RvGold", "MAT_FnGilt", "MAT_RvGalvanized", "MAT_FnBronzeDark"
SIGN = "MAT_RvSignGold"  # daurat pintat: el metall pur surt negre si no hi ha res a reflectir
MILK, BULB, SHADOW = "MAT_RvGlassMilk", "MAT_RvBulbWarm", "MAT_FnShadow"
LAST = []  # escala de l'últim text, perquè la cara d'una lletra corpòria quadri amb el caixó
FACE = (pi / 2, 0, 0)  # gira un tornejat perquè miri cap a -Y


def _text_mesh(body, font, res, space, offset=0.0):
    cu = bpy.data.curves.new("Lletres", "FONT")
    path = FONTS + font
    if os.path.exists(path):
        cu.font = bpy.data.fonts.load(path, check_existing=True)
    cu.body, cu.size, cu.resolution_u, cu.extrude, cu.space_character = body, 1.0, res, 0.5, space
    cu.align_x, cu.offset = "CENTER", offset
    o = bpy.data.objects.new("Lletres", cu)
    bpy.context.scene.collection.objects.link(o)
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(o)
    bpy.data.objects.remove(o)
    return me


def _solid(me, place):
    """Volum tancat a partir de la tapa del text. Amb `offset`, Blender deixa la tapa i els costats
    sense soldar, i en unir-ho tot les cares de davant quedaven del revés (invisibles a Godot)."""
    src = bmesh.new()
    src.from_mesh(me)
    bmesh.ops.delete(src, geom=[f for f in src.faces if any(v.co.z < 0.49 for v in f.verts)], context="FACES")
    bmesh.ops.remove_doubles(src, verts=src.verts, dist=1e-5)
    bmesh.ops.dissolve_degenerate(src, edges=src.edges, dist=1e-6)
    out, pairs = bmesh.new(), {}

    def pair(v):
        if v not in pairs:
            pairs[v] = [out.verts.new(place(v.co.x, v.co.y, z)) for z in (0.5, -0.5)]
        return pairs[v]
    for f in src.faces:
        f.normal_update()
        vs = list(f.verts) if f.normal.z > 0 else list(f.verts)[::-1]
        out.faces.new([pair(v)[0] for v in vs])
        out.faces.new([pair(v)[1] for v in vs[::-1]])
        for a, b in zip(vs, vs[1:] + vs[:1]):
            if len(src.edges.get((a, b)).link_faces) == 1:
                out.faces.new((pair(b)[0], pair(a)[0], pair(a)[1], pair(b)[1]))
    src.free()
    return out


def letters(body, loc, mat, h, w=None, depth=0.012, font=GILL, res=2, space=1.0, offset=0.0, squeeze=0.75, like=None):
    """Text amb volum cap a -Y: `loc` és el centre de les majúscules al pla del darrere. `w` n'és l'amplada màxima."""
    cap = max(v.co.y for v in _text_mesh("H", font, 1, 1.0).vertices)
    me = _text_mesh(body, font, res, space, offset)
    xs = [v.co.x for v in me.vertices]
    k = kx = h / cap
    if w and (max(xs) - min(xs)) * k > w:
        kx = w / (max(xs) - min(xs))
        k = min(k, kx / squeeze)
    mid = (max(xs) + min(xs)) / 2
    if like:
        k, kx, mid, cap = like
    LAST[:] = (k, kx, mid, cap)
    bm = _solid(me, lambda x, y, z: ((x - mid) * kx, -(z + 0.5) * depth, (y - cap / 2) * k))
    obj = new_object(bm, "Lletres", mat)
    L._shade(obj, 35.0)
    obj.matrix_world = Matrix.Translation(loc)
    return add(obj)


def channel(body, loc, side, face, h, w=None, depth=0.05, font=GILL, res=2, space=1.05, inset=0.018):
    """Lletra corpòria: caixó de planxa i cara d'un altre color, una mica encastada als cantells."""
    letters(body, loc, side, h, w, depth, font, res, space)
    x, y, z = loc
    letters(body, (x, y - 0.004, z), face, h, w, depth - 0.0015, font, res, space, -inset, like=tuple(LAST))


def slab(pts, y, thick, mat, bevel=0.0, angle=35.0):
    """Placa retallada amb contorn (x, z) qualsevol: cara de davant a `y`, gruix cap a +Y."""
    bm = bmesh.new()
    f = [bm.verts.new((a, y, b)) for a, b in pts]
    g = [bm.verts.new((a, y + thick, b)) for a, b in pts]
    bm.faces.new(f)
    bm.faces.new(g)
    n = len(pts)
    for i in range(n):
        bm.faces.new((f[i], f[(i + 1) % n], g[(i + 1) % n], g[i]))
    obj = new_object(bm, "Placa", mat)
    return add(L._finish_part(obj, mat, bevel, 1, angle))


def arc(cx, cz, rx, rz, a0, a1, n=8):
    """Punts d'arc en graus: 0 = dreta, 90 = amunt."""
    return [(cx + rx * cos(a0 + (a1 - a0) * i / n), cz + rz * sin(a0 + (a1 - a0) * i / n)) for a0, a1 in ((a0 * pi / 180, a1 * pi / 180),) for i in range(n + 1)]


def rrect(w, h, r, n=4, cx=0.0, cz=0.0):
    a, b = w / 2 - r, h / 2 - r
    pts = (arc(cx + a, cz + b, r, r, 0, 90, n) + arc(cx - a, cz + b, r, r, 90, 180, n)
            + arc(cx - a, cz - b, r, r, 180, 270, n) + arc(cx + a, cz - b, r, r, 270, 360, n))
    return [q for q, p in zip(pts, pts[-1:] + pts[:-1]) if hypot(q[0] - p[0], q[1] - p[1]) > 1e-5]


def oval(rx, rz, n=32, cx=0.0, cz=0.0):
    return arc(cx, cz, rx, rz, 0, 360 - 360 / n, n - 1)


def grow(pts, d):
    """Contorn desplaçat `d` cap enfora (punts en sentit antihorari)."""
    out, n = [], len(pts)
    for i in range(n):
        a, b, c = Vector(pts[i - 1]), Vector(pts[i]), Vector(pts[(i + 1) % n])
        e0, e1 = (b - a).normalized(), (c - b).normalized()
        m = Vector((e0.y + e1.y, -(e0.x + e1.x)))
        m = m.normalized() if m.length > 1e-6 else Vector((e0.y, -e0.x))
        k = max(0.45, m.dot(Vector((e0.y, -e0.x))))
        out.append(tuple(b + m * d / k))
    return out


def rim(pts, profile, mat, angle=40.0):
    """Motllura tancada que ressegueix un contorn; `profile` = [(cap enfora, y)]."""
    rows = [[(a, y, b) for a, b in grow(pts, o)] for o, y in profile]
    bm = bmesh.new()
    vs = [[bm.verts.new(q) for q in row] for row in rows]
    n, m = len(pts), len(profile)
    for i in range(m):
        for j in range(n):
            bm.faces.new((vs[i][j], vs[i][(j + 1) % n], vs[(i + 1) % m][(j + 1) % n], vs[(i + 1) % m][j]))
    obj = new_object(bm, "Motllura", mat)
    L._shade(obj, angle)
    return add(obj)


def tube(pts, y, r, mat, closed=True, bend=0.02, segs=6, steps=2):
    q = [(a, y, b) for a, b in pts]
    if closed:
        m = tuple((a + b) / 2 for a, b in zip(q[0], q[-1]))
        q = [m] + q + [m]
    return pipe(q, r, mat, bend, segs, steps)


# --- Neó ---------------------------------------------------------------------
GLYPHS = {
    "A": (0.62, [[(0, 0), (0.31, 1), (0.62, 0)], [(0.13, 0.34), (0.49, 0.34)]]),
    "B": (0.52, [[(0, 0.52), (0, 1)] + arc(0.26, 0.77, 0.22, 0.23, 90, -90) + [(0.04, 0.54)],
                 [(0.04, 0.47)] + arc(0.27, 0.235, 0.25, 0.235, 90, -90) + [(0, 0), (0, 0.44)]]),
    "C": (0.60, [arc(0.32, 0.5, 0.32, 0.5, 48, 312, 14)]),
    "E": (0.46, [[(0.46, 1), (0, 1), (0, 0), (0.46, 0)], [(0.05, 0.52), (0.38, 0.52)]]),
    "H": (0.56, [[(0, 0), (0, 1)], [(0.56, 0), (0.56, 1)], [(0.05, 0.52), (0.51, 0.52)]]),
    "I": (0.04, [[(0.02, 0), (0.02, 1)]]),
    "L": (0.44, [[(0, 1), (0, 0), (0.44, 0)]]),
    "N": (0.58, [[(0, 0), (0, 1), (0.58, 0), (0.58, 1)]]),
    "O": (0.68, [arc(0.34, 0.5, 0.34, 0.5, 100, 440, 20)]),
    "R": (0.54, [[(0, 0), (0, 1)] + arc(0.27, 0.75, 0.24, 0.25, 90, -90) + [(0.04, 0.50)], [(0.22, 0.47), (0.54, 0)]]),
    "S": (0.50, [arc(0.25, 0.75, 0.24, 0.25, 40, 270, 9) + arc(0.25, 0.25, 0.25, 0.25, 90, -140, 9)[1:]]),
    "T": (0.60, [[(0, 1), (0.60, 1)], [(0.30, 0.95), (0.30, 0)]]),
    "U": (0.56, [[(0, 1), (0, 0.28)] + arc(0.28, 0.28, 0.28, 0.28, 180, 360, 8)[1:-1] + [(0.56, 0.28), (0.56, 1)]]),
}


def neon_line(pts, y_wall, mat, r=0.007, out=0.035, bend=0.02):
    """Tub de neó sobre (x, z): surt de la planxa, fa el traç i hi torna, amb casquets i ganxets."""
    y = y_wall - out
    q = [(pts[0][0], y_wall + 0.002, pts[0][1])] + [(a, y, b) for a, b in pts] + [(pts[-1][0], y_wall + 0.002, pts[-1][1])]
    pipe(q, r, mat, bend, 6, 2)
    for a, b in (pts[0], pts[-1]):
        cyl(r * 1.45, out * 0.5, (a, y_wall - out * 0.25 + 0.003, b), BLACK, FACE, 8)
    total = sum(hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(pts, pts[1:]))
    if total > 0.25:
        a, b = pts[len(pts) // 2 - 1], pts[len(pts) // 2]
        cyl(r * 0.5, out, ((a[0] + b[0]) / 2, y_wall - out / 2 + 0.002, (a[1] + b[1]) / 2), STEEL, FACE, 6)


def neon_width(body, h, gap):
    return sum(GLYPHS[c][0] * h for c in body) + gap * (len(body) - 1)


def neon(body, cx, z0, h, y_wall, mat, r=0.008, gap=0.06, out=0.035):
    x = cx - neon_width(body, h, gap) / 2
    for c in body:
        w, strokes = GLYPHS[c]
        for s in strokes:
            neon_line([(x + a * h, z0 + b * h) for a, b in s], y_wall, mat, r, out, bend=h * 0.06)
        x += w * h + gap


def bulb(x, y, z, r=0.018, mat=BULB):
    """Bombeta de marquesina amb portalàmpades, cap a -Y."""
    turn([(0, -0.003), (r * 1.25, -0.003), (r * 1.15, r * 0.5), (0, r * 0.5)], BRASS, (x, y, z), FACE, 8)
    turn([(r * 0.62, r * 0.42), (r, r * 1.35), (r * 0.72, r * 2.1), (0, r * 2.45)], mat, (x, y, z), FACE, 8, 80)


def spread(pts, step, closed=True):
    """Punts a distància regular sobre un contorn."""
    q = list(pts) + ([pts[0]] if closed else [])
    seg = [hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(q, q[1:])]
    n = max(2, round(sum(seg) / step))
    out, i, base = [], 0, 0.0
    for k in range(n if closed else n + 1):
        t = sum(seg) * k / n
        while i < len(seg) - 1 and t > base + seg[i]:
            base += seg[i]
            i += 1
        f = (t - base) / max(seg[i], 1e-9)
        out.append((q[i][0] + (q[i + 1][0] - q[i][0]) * f, q[i][1] + (q[i + 1][1] - q[i][1]) * f))
    return out


# --- Suports -----------------------------------------------------------------
def screws(pts, y, r=0.007, mat=STEEL):
    for a, b in pts:
        turn([(0, -0.003), (r, -0.003), (r, 0.001), (r * 0.6, 0.0035), (0, 0.004)], mat, (a, y, b), FACE, 8)


def both(fn):
    """Dibuixa la mateixa cara per davant i per darrere d'un rètol de dues cares."""
    fn()
    with group((0, 0, 0), (0, 0, pi)):
        fn()


def blade(y, z):
    """Bloc per a un rètol en bandera: el que es modela mirant a -Y queda perpendicular a la paret."""
    return group((0, y, z), (0, 0, pi / 2))


def spiral(cy, cz, r0, r1, a0, turns, n=18):
    return [(0, cy + (r0 + (r1 - r0) * i / n) * cos(a0 + turns * tau * i / n), cz + (r0 + (r1 - r0) * i / n) * sin(a0 + turns * tau * i / n)) for i in range(n + 1)]


def bracket(length, z=0.0, drop=0.30, mat=IRON):
    """Mènsula de ferro forjat al pla YZ: placa de paret, braç, tornapunta i volutes. El braç queda a `z`."""
    slab([(a, b + z - drop / 2) for a, b in rrect(0.07, drop + 0.14, 0.03, 4)], -0.012, 0.012, mat, 0.003)
    screws([(0, z + 0.035), (0, z - drop - 0.035)], -0.012, 0.010)
    pipe([(0, -0.006, z), (0, -length, z)], 0.011, mat, 0, 8, 1)
    turn([(0, -0.012), (0.012, -0.010), (0.022, 0.010), (0.013, 0.030), (0, 0.052)], mat, (0, -length, z), FACE, 10)
    s = min(length * 0.62, drop * 1.6)
    pipe([(0, -0.008, z - drop), (0, -s * 0.32, z - drop * 0.92), (0, -s * 0.85, z - drop * 0.36), (0, -s, z - 0.004)], 0.009, mat, 0.18, 8, 5)
    pipe(spiral(-s * 0.36, z - drop * 0.36, drop * 0.26, drop * 0.05, -pi * 0.55, -1.5), 0.0065, mat, 0.004, 6, 1)
    pipe(spiral(-s - 0.055, z - 0.050, 0.047, 0.010, pi * 0.5, 1.4, 14), 0.006, mat, 0.003, 6, 1)


def chain(x, y, z0, z1, mat=IRON, r=0.0028):
    """Cadena de baules alternades entre dues altures."""
    n = max(2, round((z1 - z0) / 0.026))
    p = (z1 - z0) / n
    for i in range(n):
        with group((x, y, z0 + p * (i + 0.5)), (0, 0, pi / 2 * (i % 2))):
            ring(p * 0.62, r, (0, 0, 0), mat, FACE, 8, 4).scale = (0.62, 1.0, 1.0)


def leaf_strip(pts, width, mat, thick=0.004):
    """Cinta plana al llarg d'un traç (x, y, z), punxeguda als dos caps."""
    n = len(pts)
    rows = []
    for i, q in enumerate(pts):
        d = (Vector(pts[min(i + 1, n - 1)]) - Vector(pts[max(i - 1, 0)])).normalized()
        s = d.cross(Vector((0, 1, 0))).normalized() * width * (0.06 + sin(pi * min(1, (i + 0.3) / (n - 0.4))))
        q = Vector(q)
        rows.append([q - s, q - Vector((0, thick, 0)), q + s, q + Vector((0, thick, 0))])
    return add(loft(rows, "Fulla", mat))
