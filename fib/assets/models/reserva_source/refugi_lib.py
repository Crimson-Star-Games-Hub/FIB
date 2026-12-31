"""Ajudants dels mòduls del refugi: sacs terrers, bidons, caixes, palets, bastiments i plaques."""
import random
from math import cos, pi, sin, tau

import bmesh
import bpy
from mathutils import Matrix, Vector, noise

import furn_camp as camp
import mansion_builder_lib as L
from furn_lib import P, add, ball, bar, box, cyl, group, merge, pipe, sheet, turn
from pilot_car import loft, new_object

PINE, GREY, PLY, DARKW = "MAT_FnPine", "MAT_RvWoodGrey", "MAT_RvPlywood", "MAT_RvBarkBrown"
RUST, IRON, STEEL, GALV = "MAT_FnRust", "MAT_FnIron", "MAT_FnSteel", "MAT_RvGalvanized"
ROPE, BURLAP, RUBBER = "MAT_RvRope", "MAT_RvBurlap", "MAT_FnRubber"
SHADOW, GLASS, SOIL = "MAT_FnShadow", "MAT_RvGlassPane", "MAT_FnSoil"
TINROOF = "MAT_ScrapCorrugated"

# Les peces manllevades del camp vàndal fan servir aquí els materials del refugi.
SWAP = {"MAT_CampBark": DARKW, "MAT_CampWood": PINE, "MAT_CampWoodDark": GREY, "MAT_CampIron": IRON,
        "MAT_MooringRope": ROPE, "MAT_RubberTire": RUBBER, "MAT_CampStone": "MAT_RvRock"}


def asset(fn, floor=True, same=None):
    """Unifica materials (`same`: parelles pròpies de la peça), la centra en planta i la posa a z = 0."""
    def build():
        fn()
        merge(SWAP)
        merge(same or {})
        if not floor:
            return
        bpy.context.view_layer.update()
        low = min((o.matrix_world @ v.co).z for o in P for v in o.data.vertices)
        for o in P:
            o.matrix_world = Matrix.Translation((0, 0, -low)) @ o.matrix_world
        camp.centre()
    return build


def bx(size, loc, mat, rot=(0, 0, 0), r=0.004):
    """Caixa barata: cantell d'un sol tall."""
    return box(size, loc, mat, r, rot, 1)


def plank(a, b, w, t, face, seed, mat=PINE, jag=0.012):
    return camp.board(a, b, w, t, face, seed, mat, jag)


def bolt(loc, r=0.010, rot=(pi / 2, 0, 0), mat=IRON, h=0.012):
    cyl(r, h, loc, mat, rot, 6)


def sandbag(loc, rz=0.0, seed=0, size=(0.56, 0.31, 0.145), mat=BURLAP, tilt=(0, 0)):
    """Sac terrer: panxa plana i les dues puntes cosides."""
    sx, sy, sz = (s / 2 for s in size)
    rings, n = [], 10
    off = Vector((seed * 1.37, seed * 0.71, 3.0))
    for t in (-1.0, -0.90, -0.84, -0.48, 0.0, 0.48, 0.84, 0.90, 1.0):
        k = abs(t)
        if k >= 0.9:
            wy, wz = sy * (0.70 if k < 1 else 0.80), 0.011
        else:
            wy, wz = sy * (1 - 0.20 * k ** 5), sz * (1 - 0.50 * k ** 4)
        row = []
        for i in range(n):
            c, s = cos(tau * i / n), sin(tau * i / n)
            q = Vector((t * sx, wy * abs(c) ** 0.75 * (1 if c > 0 else -1), wz * abs(s) ** 0.7 * (1 if s > 0 else -1)))
            q.z -= 0.020 * k * k
            row.append(q + noise.noise_vector(q * 6 + off) * 0.016)
        rings.append(row)
    o = loft(rings, "Sac", mat)
    L._shade(o, 65.0)
    o.matrix_world = Matrix.Translation(Vector(loc) + Vector((0, 0, sz))) @ Matrix.Rotation(rz, 4, "Z") @ Matrix.Rotation(tilt[0], 4, "X") @ Matrix.Rotation(tilt[1], 4, "Y")
    return add(o)


def sheet_uv(fn, nu, nv, mat, angle=70.0):
    """Tela d'una sola capa amb UV pròpies, per als materials impresos."""
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    rows = [[bm.verts.new(fn(u / nu, v / nv)) for u in range(nu + 1)] for v in range(nv + 1)]
    for v in range(nv):
        for u in range(nu):
            ids = ((u, v), (u, v + 1), (u + 1, v + 1), (u + 1, v))
            face = bm.faces.new([rows[j][i] for i, j in ids])
            for loop, (i, j) in zip(face.loops, ids):
                loop[uv].uv = (i / nu, 1 - j / nv)
    o = new_object(bm, "Tela", mat)
    L._shade(o, angle)
    return add(o)


def drum(loc, mat, r=0.285, h=0.87, open_=False, seed=0, rot=(0, 0, 0), segs=26, dent=0.012):
    """Bidó de 200 litres amb cercols, vora i taps; `open_` el deixa buit."""
    prof = [(0, 0.012), (r - 0.012, 0.012), (r, 0.0), (r + 0.004, 0.010), (r, 0.022)]
    for z in (0.33, 0.66):
        prof += [(r, h * z - 0.022), (r + 0.009, h * z), (r, h * z + 0.022)]
    prof += [(r, h - 0.022), (r + 0.005, h - 0.010), (r, h)]
    prof += [(r - 0.012, h - 0.004), (r - 0.012, 0.03), (0, 0.03)] if open_ else [(r - 0.012, h - 0.016), (0, h - 0.016)]
    with group(loc, rot):
        o = turn(prof, mat, segs=segs, angle=50)
        for v in o.data.vertices:
            k = noise.noise(Vector((v.co.x * 3, v.co.y * 3, v.co.z * 2 + seed * 4.1)))
            v.co.x -= v.co.x * max(0.0, k) * dent * 6
            v.co.y -= v.co.y * max(0.0, k) * dent * 6
        if not open_:
            cyl(0.032, 0.016, (r * 0.62, 0, h - 0.010), IRON, segs=10)
            cyl(0.016, 0.014, (-r * 0.62, 0.02, h - 0.011), IRON, segs=8)
    return o


def crate(loc, w=0.50, d=0.36, h=0.30, rz=0.0, mat=PINE, open_=True, seed=0, rows=3, floor=True):
    """Caixa de llistons amb muntants a les cantonades."""
    rng = random.Random(seed)
    t = 0.013
    with group(loc, (0, 0, rz)):
        for x in (-1, 1):
            for y in (-1, 1):
                bx((0.030, 0.030, h - 0.006), (x * (w / 2 - t - 0.0155), y * (d / 2 - t - 0.0155), h / 2), mat)
        sh = (h - 0.012 * (rows - 1)) / rows
        for i in range(rows):
            z = sh / 2 + i * (sh + 0.012)
            for s in (-1, 1):
                j = rng.uniform(-0.004, 0.004)
                bx((w + j, t, sh), (0, s * (d / 2 - t / 2), z), mat, (0, rng.uniform(-0.008, 0.008), 0))
                bx((t, d - 2 * t - 0.003, sh - 0.002), (s * (w / 2 - t / 2 - 0.003), 0, z), mat)
        if floor:
            bx((w - 2 * t - 0.008, d - 2 * t - 0.004, 0.012), (0, 0, 0.016), mat)
        if not open_:
            n = max(2, round(d / 0.12))
            for i in range(n):
                bx((w + 0.004, d / n - 0.008, 0.014), (0, -d / 2 + d / n * (i + 0.5), h + 0.0065), mat, (0, 0, rng.uniform(-0.01, 0.01)))


def pallet(loc, rot=(0, 0, 0), w=1.2, d=0.8, mat=PINE, seed=0):
    """Palet: tres llates amb tacs a sota i set llistons a sobre."""
    rng = random.Random(seed)
    with group(loc, rot):
        for y in (-d / 2 + 0.05, 0, d / 2 - 0.05):
            bx((w, 0.098, 0.020), (0, y, 0.010), mat)
            for x in (-w / 2 + 0.07, 0, w / 2 - 0.07):
                bx((0.135, 0.092, 0.080), (x, y, 0.058), mat)
        for i in range(7):
            if seed and i == seed % 7:
                continue
            x = -w / 2 + 0.05 + (w - 0.10) * i / 6
            plank((x, -d / 2 + rng.uniform(0, 0.008), 0.107), (x + rng.uniform(-0.006, 0.006), d / 2, 0.107), 0.098, 0.022, (0, 0, 1), seed * 10 + i, mat, 0.006)


def tin_can(x, y, z, r=0.037, h=0.105, mat=GALV, label=None, rot=(0, 0, 0), lid=False):
    with group((x, y, z), rot):
        inner = [(r - 0.003, h - 0.002), (r - 0.003, 0.006), (0, 0.006)] if not lid else [(r - 0.003, h - 0.003), (0, h - 0.003)]
        turn([(0, 0.002), (r - 0.003, 0.002), (r, 0), (r, h)] + inner, mat, segs=14)
        if label:
            cyl(r + 0.0016, h * 0.70, (0, 0, h * 0.48), label, segs=14)


def bucket(loc, r=0.15, h=0.27, mat=GALV, fill=None, rot=(0, 0, 0), handle=0.9):
    with group(loc, rot):
        turn([(0, 0.012), (r * 0.72, 0.012), (r * 0.74, 0), (r * 0.76, 0.004), (r * 0.98, h - 0.012), (r * 1.03, h - 0.004), (r * 1.0, h), (r * 0.96, h - 0.008), (r * 0.72, 0.022), (0, 0.022)], mat, segs=20)
        pts = [(r * 1.02 * cos(q), -r * 1.05 * sin(q) * cos(handle), h - 0.03 + r * 1.05 * sin(q) * sin(handle)) for q in (pi * i / 8 for i in range(9))]
        pipe(pts, 0.004, IRON, 0, 5, 1)
        if fill:
            cyl(r * 0.93, 0.006, (0, 0, h * 0.80), fill, segs=20)


def candle(x, y, z, r=0.025, h=0.12, lit=False, mat="MAT_RvWax", seed=0):
    """Espelma consumida, amb regalims i cera al peu."""
    turn([(0, 0), (r * 1.9, 0), (r * 1.7, 0.005), (r * 1.06, 0.010), (r, h * 0.5), (r * 1.02, h * 0.96), (r * 0.8, h), (r * 0.5, h - 0.008), (0, h - 0.010)], mat, (x, y, z), segs=12)
    rng = random.Random(seed + int(x * 97 + y * 31))
    for i in range(2):
        a, l = rng.uniform(0, tau), h * rng.uniform(0.3, 0.7)
        pipe([(x + r * cos(a), y + r * sin(a), z + h * 0.98), (x + r * 1.05 * cos(a), y + r * 1.05 * sin(a), z + h - l)], 0.0045, mat, 0, 5, 1, 0.006)
    cyl(0.0018, 0.022, (x, y, z + h - 0.002), SHADOW, segs=5)
    if lit:
        turn([(0, 0), (0.0065, 0.010), (0.0045, 0.022), (0, 0.040)], "MAT_RvFlame", (x, y, z + h + 0.004), segs=8)


def jerrycan(loc, rz=0.0, mat="MAT_RvPaintOlive", rot=None):
    """Bidó de vint litres amb la creu estampada i tres nanses."""
    with group(loc, rot or (0, 0, rz)):
        pts = [(-0.165, 0.0), (0.165, 0.0), (0.172, 0.02), (0.172, 0.36), (0.09, 0.425), (-0.165, 0.425), (-0.172, 0.405), (-0.172, 0.02)]
        add(L.prism_xz(pts, 0.155, 0, mat, 0.016))
        for s in (-1, 1):
            for a, b in (((-0.12, 0.07), (0.12, 0.33)), ((0.12, 0.07), (-0.12, 0.33))):
                pipe([(a[0], s * 0.076, a[1]), (b[0], s * 0.076, b[1])], 0.010, mat, 0, 6, 1)
        for y in (-0.045, 0.0, 0.045):
            pipe([(-0.09, y, 0.415), (-0.08, y, 0.462), (0.045, y, 0.462), (0.06, y, 0.415)], 0.008, mat, 0.02, 6, 2)
        cyl(0.030, 0.05, (0.125, 0, 0.415), mat, (0, 0.65, 0), 12)
        cyl(0.034, 0.018, (0.141, 0, 0.437), IRON, (0, 0.65, 0), 12)


def sash(w, h, mat="MAT_RvWoodWhite", cols=2, rows=2, t=0.036, f=0.052, glass=GLASS, missing=()):
    """Full de finestra dret (pla XZ, base a z = 0), amb vidres; `missing` són vidres que falten."""
    for x in (-1, 1):
        bx((f, t, h), (x * (w - f) / 2, 0, h / 2), mat)
    for z in (f / 2, h - f / 2):
        bx((w - 2 * f + 0.004, t - 0.004, f), (0, 0, z), mat)
    iw, ih = w - 2 * f, h - 2 * f
    for i in range(1, cols):
        bx((0.020, t - 0.010, ih + 0.004), (-iw / 2 + iw * i / cols, 0, h / 2), mat)
    for j in range(1, rows):
        bx((iw + 0.004, t - 0.014, 0.020), (0, 0, f + ih * j / rows), mat)
    for i in range(cols):
        for j in range(rows):
            if (i, j) not in missing:
                bx((iw / cols + 0.010, 0.003, ih / rows + 0.010), (-iw / 2 + iw * (i + 0.5) / cols, 0, f + ih * (j + 0.5) / rows), glass, r=0.0)


def plate(pts, t, loc, rot, mat=RUST, bolts=True):
    """Xapa retallada a mà (polígon x, z), amb cargols a les cantonades."""
    with group(loc, rot):
        add(L.prism_xz(pts, t, 0, mat, 0.002))
        if bolts:
            cx, cz = sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts)
            for x, z in pts:
                q = Vector((x - cx, z - cz))
                q *= max(0.0, 1 - 0.05 / q.length)
                bolt((cx + q.x, -t / 2 - 0.003, cz + q.y), 0.011)


def profile(a, b, pts, roll=0.0, mat=RUST):
    """Perfil laminat: secció (x, y) extruïda entre dos punts."""
    a, b = Vector(a), Vector(b)
    d, s, u = camp.frame(a, b)
    s, u = s * cos(roll) + u * sin(roll), u * cos(roll) - s * sin(roll)
    o = loft([[p + s * x + u * y for x, y in pts] for p in (a, b)], "Perfil", mat)
    L._shade(o, 30.0)
    return add(o)


def angle_iron(w=0.05, t=0.006):
    return [(0, 0), (w, 0), (w, t), (t, t), (t, w), (0, w)]


def h_beam(w=0.12, h=0.12, t=0.010):
    w, h = w / 2, h / 2
    return [(-w, -h), (w, -h), (w, t - h), (t / 2, t - h), (t / 2, h - t), (w, h - t), (w, h), (-w, h), (-w, h - t), (-t / 2, h - t), (-t / 2, t - h), (-w, t - h)]


def coupler(loc, r=0.034, axis="z"):
    """Brida de bastida."""
    rot = {"z": (0, 0, 0), "x": (0, pi / 2, 0), "y": (pi / 2, 0, 0)}[axis]
    cyl(r, 0.055, loc, IRON, rot, 10)


def plant(x, y, z, h, seed=0, leaves=7, mat="MAT_RvLeafGreen", fruit=None, w=0.11, stem="MAT_RvLeafOlive"):
    """Mata: tija corbada i fulles amb nervi enfonsat."""
    rng = random.Random(seed)
    lean = Vector((rng.uniform(-0.08, 0.08), rng.uniform(-0.08, 0.08), 0)) * h
    top = Vector((x, y, z + h)) + lean
    base = Vector((x, y, z))
    pipe([base, base.lerp(top, 0.5) - lean * 0.3, top], 0.005, stem, 0.1, 5, 2, 0.003)
    for i in range(leaves):
        t = 0.18 + 0.82 * i / max(1, leaves - 1)
        a = i * 2.4 + rng.uniform(-0.4, 0.4)
        ln, wd = w * rng.uniform(1.0, 1.5) * (1.15 - 0.35 * t), w * rng.uniform(0.38, 0.55)
        o = base.lerp(top, t)
        d, s = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        droop = rng.uniform(0.2, 0.7)

        def leaf(u, v, o=o, d=d, s=s, ln=ln, wd=wd, droop=droop):
            k = sin(pi * min(1.0, 0.06 + v * 0.94)) ** 0.8
            return o + d * ln * v + s * (u - 0.5) * 2 * wd * k + Vector((0, 0, ln * (0.55 * v - droop * 1.3 * v * v) + abs(u - 0.5) * wd * 0.7))
        sheet(leaf, 2, 4, 0.0016, mat, 80)
    if fruit:
        for i in range(2 + seed % 3):
            a, t = rng.uniform(0, tau), rng.uniform(0.35, 0.85)
            q = base.lerp(top, t) + Vector((cos(a), sin(a), 0)) * 0.045
            ball(rng.uniform(0.020, 0.030), q - Vector((0, 0, 0.02)), fruit, (1, 1, 0.92), 10)


def heap(rx, ry, h, loc, mat=SOIL, seed=0, n=14, m=5, square=1.0):
    """Superfície de terra o cendra: cúpula irregular tancada per sota."""
    def fn(k, q, z):
        c, s = cos(q), sin(q)
        c, s = abs(c) ** square * (1 if c >= 0 else -1), abs(s) ** square * (1 if s >= 0 else -1)
        p = Vector((rx * k * c, ry * k * s, z))
        p.z += noise.noise(Vector((p.x * 9, p.y * 9, seed * 2.3))) * h * 0.35 * (1 if z > 0 else 0)
        return p + Vector(loc)
    rows = [[fn(0.98, tau * i / n, -0.004) for i in range(n)]]
    for j in range(m):
        t = j / m
        rows.append([fn(1 - 0.97 * t, tau * i / n, h * (0.12 + 0.88 * sin(t * pi / 2))) for i in range(n)])
    o = loft(rows, "Munt", mat)
    L._shade(o, 60.0)
    return add(o)


def table(w, d, h, seed=0, top=GREY, legs=PINE, n=4, shelf=None, back=0.0):
    """Taula de taulons amb potes escairades, travessers i, si cal, prestatge baix."""
    for i in range(n):
        y = -d / 2 + d / n * (i + 0.5)
        plank((-w / 2, y, h - 0.018), (w / 2 + 0.012 * (i % 2), y, h - 0.018), d / n - 0.006, 0.035, (0, 0, 1), seed + i, top, 0.008)
    for sx in (-1, 1):
        for sy in (-1, 1):
            bar((sx * (w / 2 - 0.10), sy * (d / 2 - 0.05), 0), (sx * (w / 2 - 0.10), sy * (d / 2 - 0.05), h - 0.038), 0.065, 0.065, legs, 0.004)
        bar((sx * (w / 2 - 0.10), -d / 2 + 0.02, h - 0.085), (sx * (w / 2 - 0.10), d / 2 - 0.02, h - 0.085), 0.030, 0.085, legs)
        bar((sx * (w / 2 - 0.10), -d / 2 + 0.03, 0.17), (sx * (w / 2 - 0.10), d / 2 - 0.03, 0.17), 0.028, 0.07, legs)
    for sy in (-1, 1):
        bar((-w / 2 + 0.07, sy * (d / 2 - 0.012), h - 0.080), (w / 2 - 0.07, sy * (d / 2 - 0.012), h - 0.080), 0.080, 0.022, legs)
    if shelf:
        for i in range(3):
            y = -d / 2 + 0.10 + (d - 0.20) / 2 * i
            plank((-w / 2 + 0.05, y, 0.219), (w / 2 - 0.05, y, 0.219), (d - 0.12) / 3, 0.022, (0, 0, 1), seed + 20 + i, shelf, 0.006)
