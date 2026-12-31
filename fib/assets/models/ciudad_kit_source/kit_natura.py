"""Vegetació de l'horta i el secà: cítrics, palmeres, figuera de pala i atzavara.

Els xiprers no hi són: ja existeix `RF_Cypress` al bosc d'El Raso.
"""
from mathutils import noise

from city_parts import *  # noqa: F401,F403

BARK, LEAF, LEAF_LIGHT, DRY, CACTUS = "MAT_BarkDead", "MAT_KcLeaf", "MAT_KcLeafLight", "MAT_KcDryLeaf", "MAT_KcCactus"


def blades(rows, mat, name="Fulles"):
    """Fulles en una sola malla de dues cares; cada fulla és (base, esquerra, punta, dreta), plegada pel nervi."""
    bm = bmesh.new()
    for a, b, c, d in rows:
        for flip in (False, True):
            off = Vector((0, 0, -0.002)) if flip else Vector()
            v = [bm.verts.new(Vector(p) + off) for p in (a, b, c, d)]
            for tri in ((v[0], v[2], v[1]), (v[0], v[3], v[2])):
                bm.faces.new(tuple(reversed(tri)) if flip else tri)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    for poly in mesh.polygons:
        poly.use_smooth = True
    return add(obj)


def trunk(points, radii, mat, segs=10, rough=0.12, seed=0, steps=5):
    """Tronc o branca: tub de radi variable amb bonys."""
    pts = catmull(points, steps)
    rows, side = [], None
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        side = (d.orthogonal() if side is None else (side - d * side.dot(d))).normalized()
        other = d.cross(side)
        t = i / (len(pts) - 1) * (len(radii) - 1)
        k = min(int(t), len(radii) - 2)
        r = radii[k] + (radii[k + 1] - radii[k]) * (t - k)
        rows.append([p + (side * cos(tau * j / segs) + other * sin(tau * j / segs)) * r *
                     (1 + rough * 2 * noise.noise(Vector((cos(tau * j / segs) * 1.5, sin(tau * j / segs) * 1.5 + seed, p.z * 2.2)))) for j in range(segs)])
    obj = add(loft(rows, "Tronc", mat))
    L._shade(obj, 60.0)
    return obj


def leaf_blade(base, d, length, width, droop, up=Vector((0, 0, 1))):
    """Fulla llanceolada amb la punta caiguda i les vores una mica aixecades."""
    d = d.normalized()
    side = d.cross(up)
    side = side.normalized() if side.length > 0.05 else Vector((1, 0, 0))
    lift = side.cross(d) * width * 0.22
    mid = base + d * length * 0.42 + Vector((0, 0, -droop * 0.2))
    return base, mid - side * width / 2 + lift, base + d * length + Vector((0, 0, -droop)), mid + side * width / 2 + lift


def citrus(fruit_mat, seed, lean, fruit_scale):
    rng = Random(seed)
    top = Vector((lean, 0.05, 1.15))
    trunk([(0, 0, -0.05), (0.03, 0.02, 0.5), top], [0.17, 0.115, 0.12], BARK, 12, 0.14, seed)
    for i in range(4):
        a = tau * i / 4 + 0.4 + seed
        trunk([(cos(a) * 0.08, sin(a) * 0.08, 0.16), (cos(a) * 0.22, sin(a) * 0.22, 0.03), (cos(a) * 0.36, sin(a) * 0.36, -0.06)], [0.07, 0.05, 0.02], BARK, 6, 0.1, i, 2)
    clusters = []
    for i in range(6):
        a = tau * i / 6 + rng.uniform(-0.25, 0.25)
        r, z = rng.uniform(0.75, 1.0), rng.uniform(1.8, 2.35)
        tip = Vector((lean + cos(a) * r, sin(a) * r, z))
        trunk([top + Vector((0, 0, -0.06)), top.lerp(tip, 0.5) + Vector((0, 0, 0.12)), tip], [0.075, 0.045, 0.018], BARK, 6, 0.1, i, 3)
        clusters += [(tip, 0.55), (tip + Vector((cos(a) * 0.28, sin(a) * 0.28, -0.42)), 0.44)]
        for s in (-1, 1):
            b = a + s * 0.5
            t2 = top.lerp(tip, 0.6) + Vector((cos(b) * 0.45, sin(b) * 0.45, 0.42))
            trunk([top.lerp(tip, 0.55), t2], [0.03, 0.01], BARK, 5, 0.05, i, 1)
            if s == 1:
                clusters.append((t2, 0.48))
    clusters += [(Vector((lean, 0, 2.62)), 0.55), (Vector((lean + 0.3, -0.25, 2.45)), 0.5), (Vector((lean - 0.3, 0.3, 2.40)), 0.5)]
    groups = {LEAF: [], LEAF_LIGHT: []}
    for i, (c, r) in enumerate(clusters):
        # Massa interior fosca que tanca la capçada; les fulles la tapen.
        heart = ball(r * 0.34, (0, 0, 0), LEAF, (1, 1, 0.8), 6)
        for v in heart.data.vertices:
            v.co *= 1 + 0.45 * noise.noise(v.co * 4.5 + Vector((i * 3.1, seed, 0)))
        heart.location = c
        for _ in range(108):
            v = Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.gauss(0, 1))).normalized()
            # Teules de fulla: segueixen la massa, amb la punta cap avall i enfora.
            p = c + Vector((v.x, v.y, v.z * 0.9)) * r * rng.uniform(0.30, 0.92)
            out = v * rng.uniform(0.15, 0.6) + Vector((rng.uniform(-0.7, 0.7), rng.uniform(-0.7, 0.7), rng.uniform(-0.9, 0.2)))
            groups[LEAF if rng.random() < 0.5 else LEAF_LIGHT].append(leaf_blade(p, out, rng.uniform(0.20, 0.32), rng.uniform(0.10, 0.15), 0.04, v + Vector((rng.uniform(-0.4, 0.4), rng.uniform(-0.4, 0.4), 0.3))))
    for mat, rows in groups.items():
        blades(rows, mat)
    for i in range(17):
        c, r = clusters[rng.randrange(len(clusters) - 3)]
        a = rng.uniform(0, tau)
        p = c + Vector((cos(a) * r * 0.86, sin(a) * r * 0.86, -r * rng.uniform(0.1, 0.5)))
        ball(0.045, p, fruit_mat, fruit_scale, 8)
        add(tube([p + Vector((0, 0, 0.035)), p + Vector((0.01, 0, 0.16))], 0.004, BARK, 1, 4))
    solid((0.4, 0.4, 1.7), (lean * 0.4, 0, 0.85))


@asset("KC_Limonero", "Llimoner", "natura", "rural", budget=13000)
def limonero():
    citrus("MAT_FnLemon", 3, 0.10, (0.85, 0.85, 1.15))


@asset("KC_Naranjo", "Taronger", "natura", "rural", budget=13000)
def naranjo():
    citrus("MAT_FruitOrange", 8, -0.12, (1.0, 1.0, 0.95))


def palm_trunk(points, r0, r1, seed, segs=12, step=0.17):
    """Estípit amb les bases de palma tallades en espiral."""
    pts = catmull(points, 8)
    trunk(points, [r0 * 1.35, r0, (r0 + r1) / 2, r1], BARK, segs, 0.05, seed, 8)
    total = sum((b - a).length for a, b in zip(pts, pts[1:]))
    rng = Random(seed)
    count = int(total / step) * 6
    stubs = []
    for i in range(count):
        t = (i + 0.5) / count
        q = t * (len(pts) - 1)
        k = min(int(q), len(pts) - 2)
        p = pts[k].lerp(pts[k + 1], q - k)
        d = (pts[k + 1] - pts[k]).normalized()
        side = d.orthogonal().normalized()
        side = side - Vector((side.x * 0, 0, 0))
        a = i * 2.39996
        e = (Matrix.Rotation(a, 3, d) @ side).normalized()
        g = d.cross(e)
        r = (r0 + (r1 - r0) * t) * 0.93
        w, hh = r * 0.50, step * rng.uniform(0.75, 1.0)
        b = p + e * r
        lip = p + e * (r + rng.uniform(0.045, 0.075)) + d * hh
        stubs.append([b - g * w, b + g * w, lip + g * w * 0.6, lip - g * w * 0.6, p + e * r * 0.9 + d * hh * 1.05 - g * w * 0.6, p + e * r * 0.9 + d * hh * 1.05 + g * w * 0.6])
    bm = bmesh.new()
    for s in stubs:
        v = [bm.verts.new(c) for c in s]
        bm.faces.new((v[0], v[1], v[2], v[3]))
        bm.faces.new((v[3], v[2], v[5], v[4]))
        bm.faces.new((v[1], v[5], v[2]))
        bm.faces.new((v[0], v[3], v[4]))
    mesh = bpy.data.meshes.new("Escates")
    for fc in bm.faces:
        c = fc.calc_center_median()
        near = min(pts, key=lambda q: (q - c).length)
        if fc.normal.length == 0:
            fc.normal_update()
        if fc.normal.dot(c - near) < 0:
            fc.normal_flip()
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("Escates", mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, "MAT_PoleWood")
    add(obj)
    return pts[-1]


def frond(base, a, elev, length, droop, mat_rows, rng, leaflets=20):
    """Palma pinnada: raquis corbat i folíols en V."""
    out = Vector((cos(a), sin(a), 0))
    side = Vector((-sin(a), cos(a), 0))
    spine = []
    for i in range(9):
        t = i / 8
        ang = elev - droop * t ** 1.3
        prev = spine[-1] if spine else base
        spine.append(prev + (out * cos(ang) + Vector((0, 0, sin(ang)))) * (length / 8) if spine else Vector(base))
    add(tube(spine, 0.028, "MAT_FnRush" if mat_rows is None else LEAF_LIGHT, 1, 5, 0.006))
    rows = []
    for i in range(leaflets):
        t = 0.16 + 0.83 * i / leaflets
        q = t * 8
        k = min(int(q), 7)
        p = spine[k].lerp(spine[k + 1], q - k)
        d = (spine[k + 1] - spine[k]).normalized()
        up = side.cross(d)
        ln = length * 0.20 * (sin(pi * min(1, t * 0.86 + 0.12)) ** 0.7)
        for s in (-1, 1):
            v = d * 0.65 + side * s * 0.85 + up * (0.35 if up.z > 0 else -0.35) + Vector((0, 0, rng.uniform(-0.25, 0.05)))
            rows.append(leaf_blade(p, v, ln * rng.uniform(0.85, 1.1), 0.050, ln * 0.35, d.cross(v)))
    return rows


@asset("KC_PalmeraDatilera", "Palmera datilera", "natura", "rural", budget=13000)
def palmera():
    rng = Random(7)
    top = palm_trunk([(0, 0, -0.05), (0.10, 0.02, 2.4), (0.06, 0.05, 5.0), (0.22, 0.10, 7.4)], 0.23, 0.19, 4, 12, 0.24)
    live, dry = [], []
    for i in range(23):
        a = i * 2.39996
        t = i / 22
        live += frond(top + Vector((cos(a) * 0.07, sin(a) * 0.07, -0.10 + 0.25 * t)), a, -0.15 + 1.45 * t, rng.uniform(2.5, 3.1), rng.uniform(1.0, 1.4), live, rng, 17)
    for i in range(9):
        a = i * 2.39996 + 0.7
        dry += frond(top + Vector((cos(a) * 0.12, sin(a) * 0.12, -0.25)), a, -0.85, rng.uniform(1.6, 2.1), 0.65, None, rng, 9)
    blades(live, LEAF)
    blades(dry, DRY)
    for i in range(4):
        a = i * 1.7 + 0.3
        p = top + Vector((cos(a) * 0.15, sin(a) * 0.15, -0.05))
        tip = p + Vector((cos(a) * 0.55, sin(a) * 0.55, -0.55))
        add(tube([p, p + Vector((cos(a) * 0.4, sin(a) * 0.4, 0.05)), tip], 0.018, "MAT_FnRush", 3, 5, 0.010))
        for k in range(9):
            b = rng.uniform(0, tau)
            add(tube([tip, tip + Vector((cos(b) * 0.12, sin(b) * 0.12, -0.25)), tip + Vector((cos(b) * 0.13, sin(b) * 0.13, -0.55))], 0.012, "MAT_FruitOrange", 1, 4, 0.016))
    solid((0.5, 0.5, 7.2), (0.1, 0.04, 3.6))


@asset("KC_PalmeraSeca", "Estípit de palmera morta", "natura", "rural", budget=5000)
def palmera_seca():
    top = palm_trunk([(0, 0, -0.05), (0.12, 0, 1.8), (0.35, 0.08, 3.9), (0.80, 0.12, 5.6)], 0.22, 0.17, 9, 11, 0.24)
    rng = Random(9)
    for i in range(9):
        a = tau * i / 9
        ln = rng.uniform(0.2, 0.7)
        trunk([top + Vector((cos(a) * 0.08, sin(a) * 0.08, -0.15)), top + Vector((cos(a) * (0.10 + ln * 0.3), sin(a) * (0.10 + ln * 0.3), ln * 0.6))], [0.045, 0.012], "MAT_PoleWood", 5, 0.1, i, 2)
    dry = []
    for i in range(5):
        dry += frond(top + Vector((cos(i * 1.3) * 0.12, sin(i * 1.3) * 0.12, -0.2)), i * 1.3, -1.15, 1.5, 0.40, None, rng, 9)
    blades(dry, DRY)
    solid((0.5, 0.5, 3.0), (0.08, 0, 1.5))
    solid((0.8, 0.4, 2.4), (0.45, 0.1, 4.2))


def pad(base, d, face_dir, length, width, thick, mat, seed):
    """Pala de figuera: el·lipse gruixuda, lleugerament torta."""
    d = d.normalized()
    side = face_dir - d * face_dir.dot(d)
    side.normalize()
    n = d.cross(side)
    rows = []
    for i in range(8):
        t = i / 7
        w = width / 2 * max(0.14, sin(pi * (0.05 + 0.93 * t ** 0.86)) ** 0.62)
        th = thick / 2 * max(0.22, sin(pi * (0.08 + 0.88 * t)) ** 0.5)
        c = base + d * length * t + n * 0.05 * length * sin(t * 2.5 + seed)
        rows.append([c + side * cos(tau * j / 10) * w + n * sin(tau * j / 10) * th for j in range(10)])
    obj = add(loft(rows, "Pala", mat))
    L._shade(obj, 75.0)
    return base + d * length, side, n


@asset("KC_Chumbera", "Figuera de pala", "natura", "rural", budget=10000)
def chumbera():
    rng = Random(16)
    count = [0]

    def grow(base, d, facing, depth):
        count[0] += 1
        ln = (0.52, 0.46, 0.40, 0.33)[min(depth, 3)] * rng.uniform(0.85, 1.12)
        tip, side, n = pad(base, d, facing, ln, ln * 0.76, 0.062 if depth else 0.10, CACTUS, count[0])
        d = d.normalized()
        if depth >= 2 and rng.random() < 0.8:
            for k in range(rng.randint(1, 3)):
                a = rng.uniform(-0.8, 0.8)
                p = base + d * ln * (0.52 + 0.47 * cos(a)) + side * ln * 0.31 * sin(a)
                q = (d * cos(a) + side * sin(a)).normalized()
                turn([(0, -0.02), (0.020, 0), (0.032, 0.035), (0.030, 0.062), (0.018, 0.070), (0, 0.060)], "MAT_KcMetalOchre" if k % 2 else "MAT_KcMetalRed", p, q.to_track_quat("Z", "Y").to_euler(), 7)
        if depth >= 3 or count[0] > 42:
            return
        for a in ((-0.75, 0.6) if depth else (-0.7, 0.05, 0.75)):
            if depth == 2 and rng.random() < 0.35:
                continue
            a += rng.uniform(-0.2, 0.2)
            nd = d * cos(a) + side * sin(a) + n * rng.uniform(-0.45, 0.45) + Vector((0, 0, 0.12))
            start = base + d * ln * (0.50 + 0.44 * cos(a)) + side * ln * 0.27 * sin(a)
            grow(start, nd, side + n * rng.uniform(-0.9, 0.9), depth + 1)
    for x, y, a in ((0, 0, 0.3), (-0.65, 0.2, 1.7), (0.62, 0.15, -0.8)):
        grow(Vector((x, y, -0.06)), Vector((x * 0.35, y * 0.3 - 0.05, 1)), Vector((cos(a), sin(a), 0)), 0)
    solid((1.9, 0.9, 1.3), (0, 0.1, 0.65))


@asset("KC_Agave", "Atzavara amb pitero", "natura", "rural", budget=6000)
def agave():
    rng = Random(5)
    for i in range(27):
        t = i / 26
        a = i * 2.39996
        elev = 0.18 + 1.18 * t
        ln = (1.15 - 0.35 * t) * rng.uniform(0.9, 1.08)
        out, side = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        dry = i < 4
        p = out * 0.07 + Vector((0, 0, 0.05 + 0.18 * t))
        rows = []
        for k in range(8):
            u = k / 7
            ang = elev + (0.35 - 0.55 * u if not dry else -0.1 - 0.35 * u)
            d = out * cos(ang) + Vector((0, 0, sin(ang)))
            up = side.cross(d) * -1
            if up.z < 0:
                up = -up
            w = 0.105 * (0.75 + 0.55 * sin(pi * min(1.0, u * 1.25))) * (1 - u ** 3.2) + 0.003
            th = 0.030 * (1 - u) + 0.004
            c = Vector((p.x, p.y, max(p.z, 0.03)))
            rows.append([c - side * w + up * w * 0.42, c + up * 0.004, c + side * w + up * w * 0.42, c + side * w * 0.6 - up * th * 0.5, c - up * th, c - side * w * 0.6 - up * th * 0.5])
            p = p + d * ln / 7
        obj = add(loft(rows, "Fulla", DRY if dry else "MAT_KcAgave"))
        L._shade(obj, 50.0)
        tip = rows[-1][1]
        add(tube([tip, tip + (tip - rows[-2][1]).normalized() * 0.05], 0.005, DARK, 1, 4, 0.001))
    # Pitero: la tija florida, ja seca.
    trunk([(0, 0, 0.1), (0.04, 0.02, 1.6), (0.16, 0.05, 3.2), (0.34, 0.06, 4.5)], [0.065, 0.05, 0.035, 0.015], "MAT_PoleWood", 8, 0.06, 2, 4)
    for i in range(12):
        z = 2.7 + i * 0.15
        a = i * 2.39996
        x = 0.04 + 0.12 * ((z - 1.6) / 1.6) ** 1.3
        r = 0.62 * (1 - (z - 2.7) / 2.4)
        b, e = Vector((x, 0.04, z)), Vector((x + cos(a) * r, 0.04 + sin(a) * r, z + 0.18))
        add(tube([b, b.lerp(e, 0.6) + Vector((0, 0, 0.01)), e], 0.012, "MAT_PoleWood", 2, 5, 0.007))
        for k in range(5):
            c = e + Vector((rng.uniform(-0.09, 0.09), rng.uniform(-0.09, 0.09), 0.0))
            add(tube([e, c + Vector((0, 0, 0.06)), c + Vector((0, 0, 0.12))], 0.006, DRY, 1, 4, 0.016))
    solid((1.0, 1.0, 0.8), (0, 0, 0.4))
