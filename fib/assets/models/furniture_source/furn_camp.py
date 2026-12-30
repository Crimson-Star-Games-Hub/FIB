"""Camp dels Vàndalos: ajudants (tronc, tauló, xapa, pneumàtic, drap, filferro) i peces del perímetre."""
import random
from math import cos, pi, sin, tau

from mathutils import Matrix, Vector, noise

import furn_bones as bones
import mansion_builder_lib as L
from furn_bones import long_bone, skull
from furn_lib import P, add, bar, group, pipe, ring, sheet, turn
from pilot_car import loft

BARK, WOOD, DARK, IRON, SHEET, ROPE = "MAT_CampBark", "MAT_CampWood", "MAT_CampWoodDark", "MAT_CampIron", "MAT_ScrapCorrugated", "MAT_MooringRope"
RED, BLACK, RUBBER, RUST = "MAT_CampClothRed", "MAT_CampClothDark", "MAT_RubberTire", "MAT_FnRust"
BLUE, WHITE, GREEN = "MAT_ContainerBlue", "MAT_ContainerWhite", "MAT_ContainerGreen"


def camp(fn, detail=0.10):
    """Els ossos del camp tenen material propi i calaveres més lleugeres."""
    def build():
        old = bones.BONE, bones.TEETH, bones.DETAIL
        bones.BONE, bones.TEETH, bones.DETAIL = "MAT_VandalBone", "MAT_VandalTeeth", detail
        try:
            fn()
        finally:
            bones.BONE, bones.TEETH, bones.DETAIL = old
    return build


def centre():
    """Deixa el conjunt centrat en planta (les col·lisions en depenen)."""
    import bpy
    bpy.context.view_layer.update()
    pts = [o.matrix_world @ v.co for o in P for v in o.data.vertices]
    cx, cy = ((min(q[i] for q in pts) + max(q[i] for q in pts)) / 2 for i in (0, 1))
    for o in P:
        o.matrix_world = Matrix.Translation((-cx, -cy, 0)) @ o.matrix_world


def frame(a, b):
    d = (b - a).normalized()
    s = d.cross(Vector((0, 1, 0)) if abs(d.y) < 0.9 else Vector((1, 0, 0))).normalized()
    return d, s, d.cross(s)


def log(a, b, r0, r1, seed, mat=BARK, tip=0.0, segs=13, n=9, bow=0.02):
    """Tronc amb escorça irregular; amb `tip`, punta tallada a cops de destral."""
    a, b = Vector(a), Vector(b)
    d, s, u = frame(a, b)
    length = (b - a).length
    body = length - tip
    rows = []
    for i in range(n + 1):
        t = i / n
        r = r0 + (r1 - r0) * t * body / length
        c = a + d * body * t + (s * sin(seed * 2.1) + u * cos(seed * 1.7)) * bow * length * sin(pi * t) * 0.5
        rows.append([c + (s * cos(q) + u * sin(q)) * r * (1 + 0.11 * noise.noise(Vector((cos(q) * 1.5, sin(q) * 1.5, t * length * 1.3 + seed * 3.7))) + 0.06 * noise.noise(Vector((cos(q) * 4, sin(q) * 4, t * 1.2 + seed))))
                     for q in (tau * k / segs for k in range(segs))])
    o = loft(rows, "Tronc", mat)
    L._shade(o, 50.0)
    add(o)
    if tip:
        c = sum((Vector(q) for q in rows[-1]), Vector()) / segs
        k = 6
        base = [c - d * 0.03 + (s * cos(q) + u * sin(q)) * r1 * 0.985 for q in (tau * (j + 0.3 * (seed % 3)) / k for j in range(k))]
        end = c + d * tip + (s * sin(seed * 5) + u * cos(seed * 3)) * r1 * 0.22
        mid = [p.lerp(end, 0.55) + (p - c) * 0.10 for p in base]
        o = loft([base, mid, [end + (p - c) * 0.07 for p in base]], "Punta", WOOD)
        L._shade(o, 20.0)
        add(o)
    else:
        for c, r in ((rows[0], 0), (rows[-1], 1)):
            m = sum((Vector(q) for q in c), Vector()) / segs
            o = loft([[m + (Vector(q) - m) * 0.86 + d * (0.004 if r else -0.004) for q in c], [m + (Vector(q) - m) * 0.86 - d * (0.02 if r else -0.02) for q in c]], "Tall", WOOD)
            add(o)


def board(a, b, w, t, face, seed, mat=WOOD, jag=0.05):
    """Tauló vell: una mica guerxo i amb els caps esberlats."""
    rng = random.Random(seed)
    a, b, face = Vector(a), Vector(b), Vector(face).normalized()
    d = (b - a).normalized()
    s = d.cross(face).normalized()
    face = s.cross(d)
    m = 4
    ja, jb = [rng.uniform(0, jag) for _ in range(m + 1)], [rng.uniform(0, jag) for _ in range(m + 1)]
    if rng.random() < 0.4:
        jb[rng.choice((0, m))] += jag * 1.6
    warp, twist = rng.uniform(-0.010, 0.010), rng.uniform(-0.03, 0.03)
    length = (b - a).length
    rows = []
    for i in range(5):
        k = (0.0, 0.04, 0.5, 0.96, 1.0)[i]
        half = w / 2 * (0.94 if i in (0, 4) else 1.0)
        row = []
        for side in (1, -1):
            for j in (range(m + 1) if side > 0 else range(m, -1, -1)):
                x = (j / m * 2 - 1) * half
                along = k * length + (ja[j] if i == 0 else -jb[j] if i == 4 else 0)
                row.append(a + d * along + s * x + face * (side * t / 2 + warp * 4 * k * (1 - k) + twist * x * (k - 0.5)))
        rows.append(row)
    o = loft(rows, "Tauló", mat)
    L._shade(o, 30.0)
    return add(o)


def tin(w, h, loc, rot, mat=SHEET, seed=0, amp=0.010, pitch=0.095, curl=0.10):
    """Xapa ondulada de debò: ones verticals, bonys, i una cantonada doblegada."""
    nu = max(8, int(w / pitch * 4))
    side = 1 if seed % 2 else -1

    def fn(u, v):
        x, z = (u - 0.5) * w, (v - 0.5) * h
        q = noise.noise(Vector((x * 1.7, z * 1.7, seed * 5.3)))
        y = amp * sin(tau * x / pitch) + 0.022 * q
        k = max(0.0, (u if side > 0 else 1 - u) + v - 1.55) / 0.45
        return Vector((x, y - curl * k * k, z - 0.4 * curl * k * k + 0.012 * noise.noise(Vector((x * 9, seed, v * 3))) * (1 if v in (0.0, 1.0) else 0)))
    with group(loc, rot):
        sheet(fn, nu, 6, 0.004, mat, 50.0)


def tyre(loc, rot=(0, 0, 0), k=1.0, segs=26, rim=False):
    """Pneumàtic buit de debò (es veu el forat), amb els solcs de la banda; la
    versió de menys de 24 costats estalvia els solcs."""
    import bmesh
    from pilot_car import new_object
    half = [(0.185, 0.075), (0.215, 0.094), (0.262, 0.096), (0.294, 0.078)] + ([(0.307, 0.052), (0.298, 0.045), (0.309, 0.036), (0.309, 0.008), (0.300, 0.0)] if segs >= 24 else [(0.309, 0.045)])
    prof = half + [(r, -z) for r, z in reversed(half) if z > 0] + [(0.200, -0.066), (0.272, -0.070), (0.272, 0.070), (0.200, 0.066)]
    bm = bmesh.new()
    rows = [[bm.verts.new((r * cos(tau * i / segs), r * sin(tau * i / segs), z)) for r, z in prof] for i in range(segs)]
    for i in range(segs):
        a, b = rows[i], rows[(i + 1) % segs]
        for j in range(len(prof)):
            m = (j + 1) % len(prof)
            bm.faces.new((a[j], a[m], b[m], b[j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    with group(loc, rot, k):
        o = new_object(bm, "Pneumatic", RUBBER)
        L._shade(o, 50.0)
        add(o)
        if rim:
            turn([(0.0, 0.03), (0.055, 0.045), (0.13, 0.012), (0.165, 0.03), (0.186, 0.074), (0.190, 0.060), (0.176, 0.02), (0.176, -0.075), (0.19, -0.08), (0.0, -0.08)], RUST, segs=20)


def rag(a, b, length, mat=RED, seed=0, out=(0, -1, 0), fold=0.030, nu=18, nv=9):
    """Drap penjat d'una corda entre dos punts, amb plecs i la vora esqueixada."""
    a, b, out = Vector(a), Vector(b), Vector(out).normalized()
    d = b - a
    drop = []
    for i in range(nu + 1):
        u = i / nu
        k = 1 - 0.30 * abs(noise.noise(Vector((u * 4.3, seed * 2.7, 1)))) - (0.26 if noise.noise(Vector((u * 9.1, seed * 1.9, 7))) > 0.22 else 0)
        drop.append(length * k)

    def fn(u, v):
        l = drop[min(nu, int(u * nu + 0.5))]
        q = a + d * (0.03 + 0.94 * u) + Vector((0, 0, -0.018 * abs(sin(u * pi * 3)) - l * v))
        w = fold * (0.35 + v) * (sin(u * tau * 2.6 + seed) + 0.5 * sin(u * tau * 4.7 + seed * 2.0 + v * 2))
        return q + out * (0.022 + w * 0.8 + abs(fold) * 1.2) + d.normalized() * (0.02 * sin(v * 5 + seed) * v + (0.5 - u) * 0.10 * v)
    sheet(fn, nu, nv, 0.006, mat, 75.0)
    e = d.normalized() * 0.07
    pipe([a - e, a + d * 0.5 + out * 0.02 + Vector((0, 0, -0.015)), b + e], 0.010, ROPE, 0.05, 6, 2)
    for i in range(4):
        q = a + d * (0.05 + 0.30 * i) + out * 0.022
        ring(0.016, 0.005, q, ROPE, (0, pi / 2, 0) if abs(d.x) > abs(d.y) else (pi / 2, 0, 0), 8, 4)


def lash(c, r, rot=(0, 0, 0), n=4, k=0.013, mat=ROPE):
    """Lligada de corda: voltes juntes i un cap que penja."""
    with group(c, rot):
        for i in range(n):
            ring(r + 0.003 * (i % 2), k, (0, 0, (i - (n - 1) / 2) * k * 1.8), mat, (0.05 * ((i % 3) - 1), 0.04 * ((i % 2) * 2 - 1), 0), 14, 5)


def chain(top, bottom, r=0.020):
    top, bottom = Vector(top), Vector(bottom)
    d, s, u = frame(top, bottom)
    n = max(2, int((bottom - top).length / (r * 2.5)))
    for i in range(n):
        c = top.lerp(bottom, (i + 0.5) / n)
        w = s if i % 2 else u
        pts = [c + d * (r * 1.7 * cos(q)) + w * (r * 0.95 * sin(q)) for q in (tau * j / 8 for j in range(8))]
        rows = []
        for j, p in enumerate(pts):
            m = (p - c).normalized()
            z = d.cross(w)
            rows.append([p + m * r * 0.32 * cos(q) + z * r * 0.32 * sin(q) for q in (tau * h / 5 for h in range(5))])
        o = loft(rows + [rows[0]], "Baula", IRON)
        L._shade(o, 60.0)
        add(o)


def wire(a, b, seed, sag=0.03, r=0.0055, barbs=0.17):
    """Filferro punxós entre dos punts."""
    a, b = Vector(a), Vector(b)
    rng = random.Random(seed)
    pts = [a.lerp(b, i / 6) + Vector((0, rng.uniform(-0.008, 0.008), -sag * sin(pi * i / 6) + rng.uniform(-0.006, 0.006))) for i in range(7)]
    pipe(pts, r, IRON, 0.0, 4, 1)
    n = int((b - a).length / barbs)
    for i in range(n):
        t = (i + 0.5) / n * 6
        c = pts[int(t)].lerp(pts[int(t) + 1], t - int(t))
        for q in (rng.uniform(0, pi), rng.uniform(0, pi)):
            e = Vector((0.012 * cos(q * 3), cos(q), sin(q))) * 0.030
            pipe([c - e, c + e], r * 0.6, IRON, 0.0, 3, 1)


def rock(k, loc, seed, flat=0.62, mat="MAT_CampStone"):
    """Pedra de camp: cantell rodó i cares irregulars."""
    import bmesh
    from pilot_car import new_object
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=0.5)
    rng = random.Random(seed)
    turn_, sx, sy = rng.uniform(0, tau), rng.uniform(0.8, 1.1), rng.uniform(0.65, 0.95)
    planes = [(Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.gauss(0, 1))).normalized(), rng.uniform(0.30, 0.42)) for _ in range(9)]
    for v in bm.verts:
        q = v.co.copy()
        for n, d in planes:
            over = q.dot(n) - d
            if over > 0:
                q -= n * over * 0.9
        q += noise.noise_vector(q * 5 + Vector((seed * 1.7, 0, 0))) * 0.03
        x, y = q.x * sx * k, q.y * sy * k
        v.co = Vector(loc) + Vector((x * cos(turn_) - y * sin(turn_), x * sin(turn_) + y * cos(turn_), q.z * k * flat))
    o = new_object(bm, "Pedra", mat)
    L._shade(o, 38.0)
    return add(o)


def scatter_stones(n, r0, r1, seed, k=0.13, mat="MAT_CampStone"):
    """Pedres que falquen el peu d'un pal."""
    rng = random.Random(seed)
    for i in range(n):
        q = tau * i / n + rng.uniform(-0.2, 0.2)
        r, s = rng.uniform(r0, r1), k * rng.uniform(0.8, 1.35)
        rock(s, (r * cos(q), r * sin(q), s * 0.20), seed * 20 + i, 0.66, mat)


# --- Palissada i porta ------------------------------------------------------------

def palisade_wall():
    rng = random.Random(21)
    n = 14
    for i in range(n):
        x = -2.12 + 4.24 * (i + 0.5) / n + rng.uniform(-0.02, 0.02)
        r = rng.uniform(0.125, 0.165)
        h = rng.uniform(2.45, 3.0)
        y = rng.uniform(-0.05, 0.05)
        log((x, y, -0.06), (x + rng.uniform(-0.07, 0.07), y + rng.uniform(-0.07, 0.07), h), r, r * 0.80, 30 + i, tip=rng.uniform(0.24, 0.44), segs=9, n=5)
    for z, s in ((0.78, 1), (1.92, 1)):
        log((-2.28, s * 0.215, z + 0.05), (2.28, s * 0.215, z - 0.04), 0.068, 0.055, int(z * 10), n=7, segs=9)
        for x in (-1.5, -0.3, 0.95, 1.85):
            lash((x, 0.13, z), 0.17, (0, pi / 2, 0.1), 3, 0.012)
    # Remendos: xapa clavada, taulons i draps de la banda.
    tin(1.05, 0.95, (-1.10, -0.215, 1.12), (0.03, 0.05, 0.0), SHEET, 3)
    for i in range(3):
        board((0.55 + rng.uniform(-0.05, 0.05), -0.205 - 0.012 * i, 0.72 + 0.27 * i), (1.78 + rng.uniform(-0.05, 0.05), -0.205 - 0.012 * i, 0.68 + 0.29 * i), 0.20, 0.030, (0, -1, 0), 50 + i)
    rag((-0.42, -0.20, 2.02), (0.22, -0.20, 1.99), 0.80, RED, 4)
    rag((1.25, -0.20, 2.10), (1.62, -0.20, 2.08), 0.55, BLACK, 9)
    wire((-2.1, -0.10, 2.36), (2.1, -0.10, 2.32), 5, 0.05)


def palisade_post():
    """Pilar de la porta: tres troncs lligats, calavera i draps."""
    log((0.0, 0.0, -0.06), (0.01, 0.0, 3.66), 0.24, 0.185, 3, tip=0.52, segs=16, n=10, bow=0.008)
    log((-0.29, 0.14, -0.06), (-0.25, 0.12, 2.96), 0.18, 0.14, 5, tip=0.40, segs=13)
    log((0.27, 0.16, -0.06), (0.23, 0.13, 2.68), 0.17, 0.14, 8, tip=0.36, segs=13)
    for z in (0.62, 1.55, 2.30):
        with group((0, 0.06, z), (0.03, 0.02, 0)):
            rows = []
            for i in range(5):
                pts = [(0.47 * cos(q), 0.31 * sin(q) + 0.01, (i - 2) * 0.026) for q in (tau * j / 18 for j in range(18))]
                pipe(pts + [pts[0]], 0.0145, ROPE, 0.0, 5, 1)
    pipe([(0.0, -0.05, 2.92), (0.0, -0.34, 2.95)], 0.018, IRON, 0, 7, 1, 0.006)
    skull((0, -0.255, 2.80), 0.06, 0.12, 0.05, seed=4, scale=1.12)
    rag((-0.24, -0.27, 2.60), (0.22, -0.27, 2.62), 0.95, RED, 12)
    chain((0.33, -0.10, 2.28), (0.35, -0.12, 1.72))
    with group((0.35, -0.14, 1.50)):
        skull((0, 0, 0), 0.7, 0.1, 0.1, seed=9, scale=0.95)
    pipe([(0.34, 0.16, 2.02), (0.60, 0.05, 2.18)], 0.020, IRON, 0, 6, 1, 0.004)
    pipe([(-0.34, 0.14, 1.94), (-0.62, 0.00, 2.10)], 0.020, IRON, 0, 6, 1, 0.004)
    scatter_stones(9, 0.42, 0.52, 5, 0.22)


def barbed_fence():
    rng = random.Random(6)
    tops = []
    for i, x in enumerate((-2.0, 0.0, 2.0)):
        lean = rng.uniform(-0.06, 0.06)
        log((x, 0, -0.06), (x + lean, rng.uniform(-0.05, 0.05), 1.98 + rng.uniform(-0.10, 0.12)), 0.066, 0.050, 60 + i, tip=0.12, segs=10, n=6)
        pipe([(x + lean, 0, 1.80), (x + lean * 1.3, -0.10, 2.06), (x + lean * 1.3, -0.32, 2.26)], 0.013, IRON, 0.05, 6, 3)
        tops.append(x + lean)
    for k in range(6):
        z = 0.22 + 0.30 * k
        for a, b in ((0, 1), (1, 2)):
            wire((-2.0 + 2 * a, -0.066, z), (-2.0 + 2 * b, -0.066, z + rng.uniform(-0.03, 0.03)), 70 + k * 2 + a, 0.03 + 0.03 * (k % 2))
    for k in range(2):
        for a, b in ((0, 1), (1, 2)):
            wire((tops[a], -0.14 - 0.13 * k, 2.08 + 0.12 * k), (tops[b], -0.14 - 0.13 * k, 2.09 + 0.12 * k), 90 + k * 2 + a, 0.06)
    wire((-2.0, -0.070, 1.68), (0.0, -0.070, 0.28), 99, 0.0)
    rag((-1.45, -0.075, 1.40), (-1.18, -0.075, 1.40), 0.42, BLACK, 5, fold=0.018, nu=10, nv=7)
    tin(0.62, 0.42, (1.10, -0.092, 0.98), (0, 0.09, 0), SHEET, 5, 0.008, 0.075)
    centre()


def barbed_coil():
    """Concertina: hèlix de filferro amb ganivetes, una mica aixafada."""
    rng = random.Random(8)
    turns, m = 10, 14
    pts = []
    for i in range(turns * m + 1):
        q = tau * i / m
        t = i / (turns * m)
        r = 0.46 + 0.05 * noise.noise(Vector((t * 9, 3, 1)))
        pts.append(Vector((-1.28 + 2.56 * t + 0.07 * sin(q * 0.5), r * cos(q), max(0.012, 0.44 + r * sin(q)))))
    pipe(pts, 0.0065, IRON, 0.0, 4, 1)
    for i in range(2, len(pts) - 2, 1):
        c, d = pts[i].lerp(pts[i + 1], 0.5), (pts[i + 1] - pts[i]).normalized()
        o = d.cross(Vector((1, 0, 0))).normalized()
        w = o * 0.030 + Vector((rng.uniform(-0.01, 0.01), 0, 0))
        if (c - w).z < 0.004 or (c + w).z < 0.004:
            continue
        add(loft([[c + d * 0.030 + o * 0.002, c + d * 0.030 - o * 0.002, c + d * 0.028], [c + w + Vector((0.001, 0, 0)), c - w + Vector((0.001, 0, 0)), c - Vector((0.004, 0, 0))], [c - d * 0.030 + o * 0.002, c - d * 0.030 - o * 0.002, c - d * 0.028]], "Ganiveta", IRON))
    for x in (-1.15, 1.15):
        log((x, 0.0, -0.05), (x + 0.02, 0.02, 0.98), 0.035, 0.026, int(x * 10) + 40, DARK, tip=0.08, segs=8, n=4)
    centre()


def scrap_barrier():
    """Barricada: cavallet de troncs amb xapes, pneumàtics al peu i estaques."""
    for x in (-1.45, 0.0, 1.45):
        log((x, 0.42, -0.04), (x, -0.06, 1.95), 0.085, 0.07, int(x * 7) + 20, DARK)
        log((x, -0.20, -0.04), (x + 0.05, 0.10, 1.85), 0.08, 0.07, int(x * 7) + 21, DARK)
    log((-1.70, 0.10, 1.70), (1.70, 0.08, 1.74), 0.075, 0.065, 31)
    log((-1.70, 0.02, 0.72), (1.70, 0.04, 0.68), 0.07, 0.06, 32)
    tin(1.22, 1.55, (-1.08, -0.135, 0.98), (0.10, 0.03, 0.02), BLUE, 1)
    tin(1.10, 1.70, (0.02, -0.165, 1.02), (0.11, -0.03, -0.02), SHEET, 2)
    tin(1.16, 1.45, (1.08, -0.135, 0.92), (0.10, 0.04, 0.0), WHITE, 5)
    for i, (a, b) in enumerate((((-1.68, -0.26, 0.55), (-0.30, -0.22, 0.62)), ((-0.5, -0.17, 1.52), (0.95, -0.16, 1.44)), ((0.52, -0.25, 0.60), (1.70, -0.22, 0.50)))):
        board(a, b, 0.17, 0.034, (0, -1, 0.1), 20 + i, DARK)
    rng = random.Random(3)
    for i in range(7):
        x = -1.5 + 0.5 * i
        log((x, 0.16, 1.30), (x + rng.uniform(-0.15, 0.15), -0.42 + rng.uniform(-0.04, 0.04), 2.28 + rng.uniform(-0.10, 0.12)), 0.042, 0.032, 80 + i, tip=0.22, segs=9, n=4)
    for x, z, y, k in ((-1.36, 0.098, -0.44, 0), (-1.33, 0.292, -0.42, 1), (-0.70, 0.098, -0.42, 2), (1.30, 0.098, -0.44, 3), (1.34, 0.292, -0.43, 4)):
        tyre((x, y, z), (0.02, 0.02, k), 1.0, 22)
    tyre((0.62, -0.39, 0.30), (pi / 2 - 0.24, 0, 0.12), 1.02, 24, True)
    wire((-1.65, -0.10, 1.88), (0.0, -0.12, 1.92), 40, 0.05)
    wire((0.0, -0.12, 1.92), (1.65, -0.10, 1.88), 41, 0.05)
    rag((-0.25, -0.28, 1.52), (0.30, -0.28, 1.50), 0.75, RED, 6)
    skull((-0.95, -0.40, 0.0), 0.3, 0.1, 0.0, seed=2)
    centre()


def torch_post():
    """Torxa: pal clavat entre pedres, cistella de ferro amb brases i calavera."""
    log((0, 0, -0.06), (0, 0, 2.64), 0.080, 0.062, 7, DARK, segs=13, n=8, bow=0.012)
    scatter_stones(8, 0.13, 0.20, 9, 0.17)
    for z in (0.95, 2.20):
        lash((0, 0, z), 0.080, n=5)
    ring(0.072, 0.012, (0, 0, 2.55), IRON, a=16, b=6)
    turn([(0, 2.612), (0.085, 2.612), (0.10, 2.66), (0.085, 2.67), (0, 2.67)], IRON, segs=16)
    for i in range(10):
        q = tau * i / 10
        pipe([(0.08 * cos(q), 0.08 * sin(q), 2.655), (0.165 * cos(q), 0.165 * sin(q), 2.70), (0.215 * cos(q), 0.215 * sin(q), 2.86), (0.235 * cos(q), 0.235 * sin(q), 3.02)], 0.009, IRON, 0.05, 6, 2, 0.006)
    for r, z in ((0.178, 2.735), (0.228, 2.90)):
        ring(r, 0.010, (0, 0, z), IRON, a=24, b=6)
    rng = random.Random(2)
    for i in range(16):
        q, r = rng.uniform(0, tau), rng.uniform(0, 0.13)
        rock(rng.uniform(0.06, 0.095), (r * cos(q), r * sin(q), 2.70 + rng.uniform(0, 0.07)), i, 0.8, "MAT_CampChar" if i % 3 else "MAT_Ember")
    skull((0, -0.10, 2.02), 0.0, 0.10, 0.04, seed=5, scale=1.05)
    pipe([(0, -0.02, 2.12), (0, -0.13, 2.12)], 0.010, IRON, 0, 6, 1)
    pipe([(-0.20, -0.095, 1.90), (0.22, -0.095, 1.92)], 0.018, DARK, 0, 7, 1)
    rag((-0.15, -0.10, 1.885), (0.17, -0.10, 1.895), 0.80, RED, 8, nu=14)
    centre()


def skull_pike():
    log((0, 0.02, -0.06), (0.02, 0.0, 2.32), 0.066, 0.042, 11, BARK, tip=0.20, segs=12, n=8, bow=0.03)
    scatter_stones(8, 0.13, 0.20, 3, 0.17)
    skull((0.01, -0.02, 1.98), 0.10, 0.10, 0.08, seed=1, scale=1.18)
    pipe([(-0.27, -0.065, 1.78), (0.0, -0.07, 1.80), (0.27, -0.065, 1.77)], 0.018, DARK, 0.05, 7, 1)
    lash((0.01, 0.0, 1.79), 0.062, n=4)
    rag((-0.22, -0.085, 1.755), (0.0, -0.085, 1.77), 0.74, RED, 3, nu=12)
    rag((0.05, -0.085, 1.765), (0.23, -0.085, 1.752), 0.50, BLACK, 7, nu=10)
    chain((-0.255, -0.07, 1.77), (-0.255, -0.07, 1.45), 0.014)
    long_bone((-0.10, -0.075, 1.86), (0.13, -0.075, 1.93), 0.012, 2)
    long_bone((0.12, -0.080, 1.85), (-0.11, -0.080, 1.94), 0.012, 3)
    ring(0.050, 0.010, (0.015, 0.0, 1.70), IRON, a=14, b=5)
    centre()


# --- Torre -----------------------------------------------------------------------

def watchtower():
    rng = random.Random(101)
    F = 4.58

    def leg(sx, sy, z):
        k = 1.72 - 0.36 * z / 4.45
        return Vector((sx * k, sy * k, z))
    C = ((-1, -1), (1, -1), (1, 1), (-1, 1))
    for i, (sx, sy) in enumerate(C):
        log(leg(sx, sy, -0.05), leg(sx, sy, 4.50), 0.145, 0.115, i + 1, segs=14, n=9, bow=0.006)
        log((sx * 2.50, sy * 2.04, 0.0), leg(sx, sy, 2.30), 0.075, 0.062, i + 9, DARK, segs=10, n=5)
        lash(leg(sx, sy, 2.34), 0.150, (sy * 0.08, -sx * 0.08, 0), 5, 0.016)
        lash(leg(sx, sy, 4.18), 0.140, (sy * 0.08, -sx * 0.08, 0), 5, 0.016)
    for i in range(4):
        a, b = C[i], C[(i + 1) % 4]
        out = Vector((a[0] + b[0], a[1] + b[1], 0)) * 0.075
        for z0, z1, r in ((2.34, 2.36, 0.062), (4.18, 4.18, 0.070)):
            p, q = leg(*a, z0) + out, leg(*b, z1) + out
            d = (q - p).normalized() * 0.18
            log(p - d, q + d, r, r * 0.88, 20 + i, DARK, segs=9, n=5)
        if i:
            log(leg(*a, 0.35) + out * 1.5, leg(*b, 2.25) + out * 1.5, 0.048, 0.042, 30 + i, DARK, segs=8, n=4)
        log(leg(*a, 2.50) + out * 1.5, leg(*b, 4.05) + out * 1.5, 0.045, 0.04, 40 + i, DARK, segs=8, n=4)
        if i:
            log(leg(*b, 0.40) - out * 0.4, leg(*a, 2.22) - out * 0.4, 0.045, 0.04, 50 + i, DARK, segs=8, n=4)
    # Plataforma: bigues, corretges i taulons.
    for y in (-1.25, 0.0, 1.25):
        log((-1.72, y, 4.36), (1.72, y, 4.36), 0.085, 0.078, int(y * 4) + 60, DARK, segs=10, n=5)
    for x in (-1.2, 0.0, 1.2):
        bar((x, -1.68, 4.485), (x, 1.68, 4.485), 0.10, 0.08, DARK, 0.01)
    for i in range(12):
        x = -1.54 + 0.28 * i
        board((x, -1.72 + rng.uniform(-0.05, 0.05), F - 0.024 + rng.uniform(-0.003, 0.003)), (x + rng.uniform(-0.01, 0.01), 1.72 + rng.uniform(-0.05, 0.05), F - 0.024), 0.262, 0.045, (0, 0, 1), i, WOOD)
    # Pals fins a la coberta i barana.
    for sx, sy in C:
        log((sx * 1.44, sy * 1.44, F - 0.35), (sx * 1.44, sy * 1.44, 6.90 if sy < 0 else 7.45), 0.065, 0.055, 70 + sx * 2 + sy, DARK, segs=10, n=5, bow=0.004)
    for sx in (-1, 1):
        for h in (0.55, 1.05):
            log((sx * 1.50, -1.55, F + h), (sx * 1.50, 1.55, F + h), 0.040, 0.036, int(h * 9) + sx, WOOD, segs=8, n=4)
    for h in (0.55, 1.05):
        log((-1.55, 1.50, F + h), (1.55, 1.50, F + h), 0.040, 0.036, int(h * 13), WOOD, segs=8, n=4)
        log((-0.22, -1.50, F + h), (1.55, -1.50, F + h), 0.040, 0.036, int(h * 17), WOOD, segs=8, n=4)
    log((-0.22, -1.50, F - 0.02), (-0.22, -1.50, F + 1.14), 0.045, 0.04, 77, DARK, segs=8, n=3)
    # Blindatge: xapes i taulons lligats a la barana.
    tin(1.20, 0.90, (0.70, -1.565, F + 0.55), (0.03, 0.02, 0), WHITE, 3)
    tin(1.45, 1.05, (1.565, 0.55, F + 0.60), (0, 0.03, pi / 2), SHEET, 4)
    tin(1.35, 1.10, (-0.72, 1.565, F + 0.62), (0, 0.02, 0), SHEET, 6)
    tin(1.25, 0.95, (0.72, 1.572, F + 0.55), (0, -0.03, 0), BLUE, 7)
    for i in range(3):
        board((-1.565, -1.30 + 0.05 * i, F + 0.18 + 0.27 * i), (-1.565, 0.55 - 0.1 * i, F + 0.20 + 0.27 * i), 0.22, 0.03, (-1, 0, 0), 90 + i, DARK)
    # Coberta d'un sol vessant: corretges i xapes encavalcades.
    slope = 0.187

    def rz(y):
        return 6.96 + (y + 1.44) * 0.191
    for x in (-1.44, 1.44):
        log((x, -2.12, rz(-2.12)), (x, 2.12, rz(2.12)), 0.065, 0.058, int(x) + 90, DARK, segs=9, n=5, bow=0.004)
    for y in (-1.75, -0.6, 0.6, 1.75):
        log((-2.05, y, rz(y) + 0.105), (2.05, y, rz(y) + 0.105), 0.045, 0.040, int(y * 5) + 95, DARK, segs=8, n=4, bow=0.004)
    for i in range(5):
        x = -1.68 + 0.84 * i
        tin(0.93, 4.30, (x, 0.02 * (i % 2), rz(0) + 0.178 + 0.012 * (i % 2)), (-(pi / 2 - slope), 0, rng.uniform(-0.012, 0.012)), (SHEET, SHEET, GREEN, SHEET, WHITE)[i], i * 2, 0.012, 0.10, 0.05)
    tyre((-0.7, 0.4, rz(0.4) + 0.31), (slope, 0, 0.3), 1.0, 20)
    tyre((1.0, -0.6, rz(-0.6) + 0.31), (slope, 0, 1.3), 0.95, 20)
    # Escala lligada a la façana, a ponent.
    for x in (-0.95, -0.42):
        log((x, -2.12, -0.02), (x, -1.62, F + 0.95), 0.042, 0.036, int(x * 20), WOOD, segs=9, n=6, bow=0.004)
    for i in range(15):
        t = (i + 0.6) / 17.0
        y, z = -2.12 + 0.50 * t, -0.02 + (F + 0.97) * t
        log((-1.03, y - 0.045, z), (-0.34, y - 0.045, z + rng.uniform(-0.01, 0.01)), 0.022, 0.020, i, DARK, segs=7, n=2)
        for x in (-0.95, -0.42):
            ring(0.050, 0.009, (x, y - 0.02, z), ROPE, (0.3, 0.5, 0), 9, 4)
    # Fanal de petroli, megàfon, draps i trofeus.
    chain((-0.95, -1.45, 6.98), (-0.95, -1.45, 6.20), 0.017)
    with group((-0.95, -1.45, 5.82)):
        turn([(0, 0), (0.10, 0), (0.105, 0.02), (0.10, 0.075), (0.045, 0.095), (0, 0.095)], RUST, segs=18)
        turn([(0.045, 0.09), (0.075, 0.13), (0.082, 0.19), (0.060, 0.26), (0.045, 0.28)], "MAT_PorchLamp", segs=16)
        turn([(0, 0.275), (0.062, 0.275), (0.080, 0.29), (0.040, 0.335), (0.030, 0.36), (0, 0.365)], RUST, segs=16)
        for s in (-1, 1):
            pipe([(s * 0.098, 0, 0.04), (s * 0.112, 0, 0.18), (s * 0.055, 0, 0.33)], 0.006, IRON, 0.05, 6, 3)
        ring(0.035, 0.005, (0, 0, 0.385), IRON, (pi / 2, 0, 0), 12, 5)
    rag((-1.40, -1.53, 6.86), (-0.30, -1.53, 6.86), 1.25, RED, 11, nu=26, nv=12)
    rag((1.53, 0.95, 7.10), (1.53, 1.42, 7.15), 1.05, BLACK, 5, (1, 0, 0))
    chain((1.86, -0.95, 4.10), (1.86, -0.95, 3.55), 0.017)
    skull((1.86, -0.95, 3.34), 0.9, 0.1, 0, seed=3, scale=1.1)
    with group((1.44, -1.60, 6.25), (pi / 2 + 0.15, 0, 0.15)):
        turn([(0.030, -0.16), (0.045, -0.15), (0.050, 0.0), (0.085, 0.12), (0.17, 0.24), (0.176, 0.24), (0.092, 0.11), (0.030, -0.14)], WHITE, segs=20)
    centre()


def gate_beam():
    """Llinda de la porta del camp: dos troncs lligats, banyes i draps curts."""
    with group((0, 0, 0.555)):
        log((-4.02, 0, 0.0), (4.02, 0, 0.02), 0.155, 0.135, 2, segs=14, n=14, bow=0.004)
        log((-3.75, 0.05, 0.255), (3.80, 0.04, 0.265), 0.10, 0.085, 6, DARK, segs=11, n=12, bow=0.004)
        for x in (-3.55, -1.2, 1.2, 3.55):
            lash((x, 0.02, 0.12), 0.255, (0, pi / 2, 0), 5, 0.017)
        for i, x in enumerate((-2.6, -0.45, 0.45, 2.5)):
            rag((x - 0.28, -0.165, 0.02), (x + 0.28, -0.165, 0.02), 0.42 + 0.1 * (i % 2), RED if i % 2 else BLACK, 20 + i)
        skull((0, -0.02, 0.33), 0.0, 0.05, 0, seed=8, scale=1.25)
        for s in (-1, 1):
            pipe([(s * 0.10, 0.03, 0.42), (s * 0.34, 0.02, 0.52), (s * 0.55, -0.02, 0.74), (s * 0.56, -0.05, 0.98)], 0.048, "MAT_CampHorn", 0.12, 10, 4, 0.006)
    centre()


ASSETS = {"CV_PalisadeWall": camp(palisade_wall), "CV_PalisadePost": camp(palisade_post), "CV_BarbedFence": barbed_fence, "CV_BarbedCoil": barbed_coil,
          "CV_ScrapBarrier": camp(scrap_barrier), "CV_TorchPost": camp(torch_post, 0.07), "CV_SkullPike": camp(skull_pike), "CV_Watchtower": camp(watchtower, 0.07), "CV_GateBeam": camp(gate_beam)}
