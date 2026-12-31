"""Ajudants comuns dels mobles de bar i de botiga del kit de reserva."""
import random
from math import atan2, cos, hypot, pi, sin, tau

import bmesh
import bpy
import mansion_builder_lib as L
from furn_lib import add, box, cyl, group, loft, pipe
from furn_lib import turn as _turn
from pilot_car import new_object

W, OAK, PINE, MAHO = "MAT_FnWalnut", "MAT_FnOak", "MAT_FnPine", "MAT_RvMahogany"
B, C, I, S, Z = "MAT_FnBrass", "MAT_FnChrome", "MAT_FnIron", "MAT_FnSteel", "MAT_FnZinc"
PAPER, INK, BAK, SHADOW = "MAT_FnPaper", "MAT_FnInk", "MAT_FnBakelite", "MAT_FnShadow"
CLEAR, GREEN, AMBER, PORC = "MAT_FnGlassClear", "MAT_FnGlassGreen", "MAT_FnGlassAmber", "MAT_FnPorcelain"
RUB, ENAM = "MAT_FnRubber", "MAT_FnEnamel"


def turn(profile, mat, loc=(0, 0, 0), rot=(0, 0, 0), segs=24, angle=40.0, cap=False):
    """Com el torn de `furn_lib`, que tapa els extrems oberts; aquí un perfil sense cap
    punt a l'eix es tanca sobre ell mateix i queda foradat (cèrcols, vasos, vores)."""
    if cap or profile[0][0] <= 1e-6 or profile[-1][0] <= 1e-6:
        return _turn(profile, mat, loc, rot, segs, angle)
    bm = bmesh.new()
    cols = [[bm.verts.new((r * cos(tau * i / segs), r * sin(tau * i / segs), z)) for r, z in profile] for i in range(segs)]
    n = len(profile)
    for i in range(segs):
        a, b = cols[i], cols[(i + 1) % segs]
        for j in range(n):
            bm.faces.new((a[j], b[j], b[(j + 1) % n], a[(j + 1) % n]))
    obj = new_object(bm, "Anell", mat)
    L._shade(obj, angle)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def offset(path, o):
    """Desplaça un recorregut (x, y) cap a la dreta de la marxa, amb caires a biaix."""
    out = []
    for i, (x, y) in enumerate(path):
        ns = []
        for a, b in ((i - 1, i), (i, i + 1)):
            if a >= 0 and b < len(path):
                dx, dy = path[b][0] - path[a][0], path[b][1] - path[a][1]
                q = hypot(dx, dy)
                ns.append((dy / q, -dx / q))
        n1, n2 = ns[0], ns[-1]
        k = 1 + n1[0] * n2[0] + n1[1] * n2[1]
        out.append((x + (n1[0] + n2[0]) / k * o, y + (n1[1] + n2[1]) / k * o))
    return out


def sweep(profile, path, mat, angle=35.0):
    """Motllura: perfil tancat [(sortint, z)] escombrat pel recorregut (x, y)."""
    cols = [offset(path, o) for o, _ in profile]
    rings = [[(cols[j][i][0], cols[j][i][1], z) for j, (_, z) in enumerate(profile)] for i in range(len(path))]
    obj = loft(rings, "Motllura", mat)
    L._shade(obj, angle)
    return add(obj)


def ex(pts, x0, x1, mat, angle=35.0):
    """Prisma al llarg de X amb secció (y, z)."""
    obj = loft([[(x, y, z) for y, z in pts] for x in (x0, x1)], "Prisma", mat)
    L._shade(obj, angle)
    return add(obj)


def skin(rings, mat, angle=50.0):
    obj = loft(rings, "Pell", mat)
    L._shade(obj, angle)
    return add(obj)


def oval(a, b, z, n=24, p=2.0, cx=0.0, cy=0.0):
    """Anella de superel·lipse horitzontal (p > 2, més quadrada)."""
    out = []
    for i in range(n):
        c, s = cos(tau * i / n), sin(tau * i / n)
        out.append((cx + a * abs(c) ** (2 / p) * (1 if c >= 0 else -1), cy + b * abs(s) ** (2 / p) * (1 if s >= 0 else -1), z))
    return out


def rrect(w, h, r, n=4):
    """Rectangle arrodonit centrat, com a llista de punts (a, b)."""
    out = []
    for k, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        for i in range(n + 1):
            a = pi / 2 * (k + i / n)
            out.append((sx * (w / 2 - r) + r * cos(a), sy * (h / 2 - r) + r * sin(a)))
    return out


def panels(x0, x1, y, z0, z1, n, mat, field=None, stile=0.07, rail=0.08):
    """Front de fusta amb muntants, travessers i `n` plafons bisellats; la cara és a y."""
    field = field or mat
    box((x1 - x0 - 0.01, 0.014, z1 - z0 - 0.01), ((x0 + x1) / 2, y + 0.022, (z0 + z1) / 2), mat, 0.0)
    w = (x1 - x0 - stile) / n
    for i in range(n + 1):
        box((stile, 0.026, z1 - z0), (x0 + stile / 2 + w * i, y + 0.013, (z0 + z1) / 2), mat, 0.003, segs=1)
    for z in (z0 + rail / 2, z1 - rail / 2):
        box((x1 - x0 - 0.012, 0.024, rail), ((x0 + x1) / 2, y + 0.0137, z), mat, 0.003, segs=1)
    for i in range(n):
        box((w - stile - 0.022, 0.018, z1 - z0 - 2 * rail - 0.022), (x0 + stile / 2 + w * (i + 0.5), y + 0.012, (z0 + z1) / 2), field, 0.009, segs=1)


def text(body, size, loc, mat, rot=(pi / 2, 0, 0), deep=0.0015):
    """Lletres amb relleu, centrades, que miren cap a -Y."""
    cu = bpy.data.curves.new("Text", "FONT")
    cu.body, cu.size, cu.extrude, cu.resolution_u = body, size, deep, 2
    cu.align_x, cu.align_y = "CENTER", "CENTER"
    tmp = bpy.data.objects.new("Text", cu)
    bpy.context.scene.collection.objects.link(tmp)
    bpy.context.view_layer.update()
    mesh = bpy.data.meshes.new_from_object(tmp.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(tmp)
    obj = bpy.data.objects.new("Lletres", mesh)
    bpy.context.scene.collection.objects.link(obj)
    mesh.materials.clear()
    L._assign(obj, mat)
    obj.location, obj.rotation_euler = loc, rot
    return add(obj)


def art(pts, uvs, mat):
    """Polígon pla amb UV pròpies, per a cares impreses de qualsevol forma."""
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    face = bm.faces.new([bm.verts.new(p) for p in pts])
    for loop, c in zip(face.loops, uvs):
        loop[uv].uv = c
    mesh = bpy.data.meshes.new("Impres")
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("Impres", mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    return add(obj)


def card(w, h, loc, mat, rect=(0, 0, 1, 1), rot=(0, 0, 0)):
    """Làmina dreta cap a -Y amb un retall (u0, v0, u1, v1) de la textura."""
    u0, v0, u1, v1 = rect
    obj = art([(-w / 2, 0, -h / 2), (w / 2, 0, -h / 2), (w / 2, 0, h / 2), (-w / 2, 0, h / 2)], [(u0, v0), (u1, v0), (u1, v1), (u0, v1)], mat)
    obj.location, obj.rotation_euler = loc, rot
    return obj


SPIRITS = (
    [(0.94, 0), (1, 0.03), (1, 0.55), (0.86, 0.64), (0.36, 0.72), (0.31, 0.93)],
    [(0.82, 0), (0.86, 0.03), (0.80, 0.50), (0.52, 0.66), (0.30, 0.78), (0.28, 0.94)],
    [(1.10, 0), (1.22, 0.05), (1.22, 0.32), (0.95, 0.46), (0.40, 0.56), (0.32, 0.93)],
    [(0.90, 0), (0.94, 0.03), (0.94, 0.62), (0.60, 0.68), (0.34, 0.70), (0.34, 0.94)],
)


def spirit(x, y, z, kind, glass=GREEN, r=0.038, h=0.29, tag=PAPER, cap=BAK, segs=10, rot=(0, 0, 0)):
    """Ampolla de licor: quatre siluetes, etiqueta corba i tap."""
    prof = SPIRITS[kind % 4]
    k = max(p[0] for p in prof[:3])
    with group((x, y, z), rot):
        turn([(0, 0)] + [(r * a, h * b) for a, b in prof] + [(0, h * 0.94)], glass, segs=segs, angle=50)
        cyl(r * 0.40, h * 0.075, (0, 0, h * 0.955), cap, segs=8)
        if tag:
            q = r * k * 1.03
            z0, z1 = (h * 0.07, h * 0.29) if kind % 4 == 2 else (h * 0.14, h * 0.44)
            arc = [(q * sin(a), -q * cos(a)) for a in [-1.0 + 2.0 * i / 5 for i in range(6)]]
            back = [(p * 0.9, s * 0.9) for p, s in reversed(arc)]
            skin([[(p, s, zz) for p, s in arc + back] for zz in (z0, z1)], tag, 30)


def spirits(x0, x1, y, z, seed, gap=0.35, glasses=(GREEN, AMBER, CLEAR), h=0.29):
    """Filera d'ampolles diferents, amb buits i alguna de girada."""
    rng = random.Random(seed)
    x = x0 + 0.045
    while x < x1 - 0.04:
        if rng.random() > gap:
            spirit(x, y + rng.uniform(-0.012, 0.012), z, rng.randrange(4), rng.choice(glasses), rng.uniform(0.031, 0.038), h * rng.uniform(0.84, 1.06),
                   rng.choice((PAPER, PAPER, "MAT_FnPaperOld", None)), rng.choice((BAK, "MAT_FnRed")), rot=(0, 0, rng.uniform(-0.7, 0.7)))
        x += rng.uniform(0.086, 0.105)


def tumbler(x, y, z, r=0.032, h=0.10, mat=CLEAR, upside=False):
    prof = [(0, 0), (r * 0.78, 0), (r, h), (r * 0.92, h), (r * 0.70, 0.010), (0, 0.010)]
    turn([(a, h - b) for a, b in reversed(prof)] if upside else prof, mat, (x, y, z), segs=12)


def coffee(x, y, z, rot=0.0, saucer=True):
    """Tassa de cafè amb nansa, plat i cullereta."""
    with group((x, y, z), (0, 0, rot)):
        d = 0.0
        if saucer:
            turn([(0, 0), (0.035, 0), (0.060, 0.010), (0.061, 0.013), (0.034, 0.005), (0, 0.005)], PORC, segs=18)
            pipe([(-0.045, -0.034, 0.0145), (0.02, -0.052, 0.0165)], 0.0018, S, 0, 5, 1)
            d = 0.0055
        turn([(0, 0), (0.019, 0), (0.021, 0.006), (0.032, 0.026), (0.035, 0.052), (0.032, 0.052), (0.028, 0.026), (0, 0.010)], PORC, (0, 0, d), segs=18)
        cyl(0.0305, 0.002, (0, 0, d + 0.038), "MAT_FnStain", segs=18)
        pipe([(0.031, 0, d + 0.044), (0.052, 0, d + 0.042), (0.050, 0, d + 0.020), (0.026, 0, d + 0.018)], 0.0035, PORC, 0.012, 6, 3)


def hang_garment(kind, mat, x, z, seed=0, trim=None):
    """Peça de roba penjada d'una barra que corre per X: perxa, espatlles i caiguda."""
    rng = random.Random(seed)
    w, long_, flare = {"coat": (0.225, 1.02, 1.12), "shirt": (0.205, 0.74, 1.04), "dress": (0.185, 1.08, 1.5), "jacket": (0.215, 0.76, 1.06)}[kind]
    with group((x, 0, z), (0, 0, rng.uniform(-0.16, 0.16))):
        pipe([(0, 0, -0.055), (0, 0, -0.012), (0, 0.022, 0.006), (0, 0.006, 0.024), (0, -0.018, 0.010)], 0.0022, S, 0.012, 6, 3)
        pipe([(0, -w * 0.92, -0.125), (0, 0, -0.055), (0, w * 0.92, -0.125)], 0.007, OAK, 0.05, 6, 3)
        rings = []
        rows = [(0.0, 0.24, 0.5), (0.02, 0.42, 0.8), (0.055, 0.80, 0.95), (0.085, 0.99, 1.0), (0.14, 1.0, 1.1), (0.45, 0.88, 1.15), (0.75, 0.88 * (1 + flare) / 2, 1.25), (1.0, 0.90 * flare, 1.35)]
        n = 26
        for t, a, b in rows:
            ring_ = []
            for i in range(n):
                q = tau * i / n
                fold = 1 + 0.16 * max(0, t - 0.15) * sin(q * 6 + seed) + 0.09 * max(0, t - 0.2) * sin(q * 11 + seed * 2)
                ring_.append((0.036 * b * sin(q) * (1 + 1.3 * (fold - 1)) * (1 if abs(cos(q)) < 0.95 else 0.7), w * a * cos(q) * fold, -0.050 - long_ * t + (0.016 * sin(q * 3 + seed) if t == 1 else 0)))
            rings.append(ring_)
        skin(rings, mat, 80)
        if kind != "dress":
            for s in (-1, 1):
                sl = 0.60 if kind != "shirt" else 0.55
                pts = [(0.0, s * w * 0.93, -0.140), (0.006, s * w * 1.06, -0.26), (0.014, s * w * 1.09, -0.14 - sl * 0.6), (0.026, s * w * 1.04, -0.14 - sl)]
                skin([[(p[0] + r_ * 0.62 * cos(tau * i / 10), p[1] + r_ * sin(tau * i / 10), p[2]) for i in range(10)] for p, r_ in zip(pts, (0.050, 0.058, 0.050, 0.046))], mat, 80)
        if kind in ("coat", "jacket"):
            for s in (-1, 1):
                skin([[(0.040 + 0.004 * k, s * (0.030 + 0.045 * t) - 0.015 * k, -0.070 - 0.26 * t) for k in (0, 1)] + [(0.052, s * (0.075 - 0.055 * t), -0.075 - 0.26 * t), (0.046, s * (0.080 - 0.055 * t), -0.075 - 0.26 * t)] for t in (0.0, 0.5, 1.0)], trim or mat, 40)


def legs4(w, d, h, r, mat, taper=0.6, splay=0.0):
    for sx in (-1, 1):
        for sy in (-1, 1):
            with group((sx * w / 2, sy * d / 2, 0), (sy * splay, -sx * splay, 0)):
                turn([(0, 0), (r * taper, 0), (r * taper, 0.01), (r, h * 0.8), (r, h), (0, h)], mat, segs=14)
