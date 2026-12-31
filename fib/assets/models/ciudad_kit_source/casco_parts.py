"""Peces barroques compartides pel Casco Viejo: arcs, pilastres, frontons, escuts, estàtues i murs trencats."""
from city_parts import *  # noqa: F401,F403
from city_parts import CORNICE, STRING
from pilot_roof import ridge, tiles
import kit_lib


# --- Elements barrocs ---------------------------------------------------------

def arched(face, u, z_spring, w, o0, o1, mat=WALL, rise=None):
    """Forat [u, z, w, h] d'un arc que arrenca a `z_spring` des de terra, i els seus carcanyols."""
    rise = rise or w / 2
    n = len(P)
    arch(P, face, u, z_spring, w, rise, o0, o1, mat)
    return P[n:]


def arc_hole(u, z_spring, w, rise=None, z0=0.0):
    h = z_spring + (rise or w / 2) - z0
    return (u, z0 + h / 2, w, h)


def archivolt(face, u, z_spring, w, o, width=0.26, depth=0.10, mat=STONE, rise=None, n=14, key=True, imposts=True):
    """Rosca de pedra que segueix un arc, amb clau i impostes."""
    rise = rise or w / 2
    rings = []
    for i in range(n + 1):
        a = pi * i / n
        ca, sa = cos(a), sin(a)
        pin, pout = (w / 2 + 0.006, rise + 0.006), (w / 2 + width, rise + width)
        rings.append([place(face, u + r[0] * ca, oo, z_spring + r[1] * sa)
                      for r, oo in ((pin, o - 0.05), (pin, o + depth * 0.7), ((pin[0] + 0.05, pin[1] + 0.05), o + depth), (pout, o + depth), (pout, o - 0.05))])
    obj = add(loft(rings, "Rosca", mat))
    L._shade(obj, 30.0)
    if key:
        k = [(u - 0.12, z_spring + rise + 0.008), (u + 0.12, z_spring + rise + 0.008), (u + 0.18, z_spring + rise + width + 0.07), (u - 0.18, z_spring + rise + width + 0.07)]
        add(flat(face, k, o - 0.04, o + depth + 0.06, mat, "Clau"))
    if imposts:
        for s in (-1, 1):
            f(face, u + s * (w / 2 + width / 2 + 0.03), o + 0.01, z_spring - 0.08, width + 0.12, depth * 2 + 0.10, 0.15, mat, 0.015)


def pilaster(face, u, o, z0, z1, w=0.5, d=0.12, mat=STONE):
    """Pilastra amb sòcol, fust amb plafó enfonsat i capitell."""
    f(face, u, o + d / 2 - 0.03, (z0 + z1) / 2, w, d + 0.06, z1 - z0, mat, 0.018)
    f(face, u, o + d / 2, z0 + 0.22, w + 0.14, d + 0.14, 0.44, mat, 0.02)
    for dz, g, h in ((0.12, 0.20, 0.13), (0.24, 0.12, 0.10), (0.46, 0.05, 0.05)):
        f(face, u, o + d / 2, z1 - dz, w + g, d + g * 0.8, h, mat, 0.018)
    for s in (-1, 1):
        f(face, u + s * w * 0.34, o + d + 0.006, (z0 + z1) / 2, w * 0.14, 0.024, z1 - z0 - 1.4, mat, 0.006)


def pediment(face, u, o, z, w, h, mat=STONE, broken=0.0, curved=False):
    """Frontó triangular o corb; `broken` obre un buit al mig."""
    n = 8 if curved else 1
    for s in (-1, 1):
        pts = []
        for i in range(n + 1):
            t = i / n * (1.0 - broken)
            pts.append((u + s * w / 2 * (1 - t), z + (h * sin(pi / 2 * t) if curved else h * t)))
        rings = []
        for i, (a, b) in enumerate(pts):
            q, r = pts[max(i - 1, 0)], pts[min(i + 1, n)]
            d = Vector((r[0] - q[0], r[1] - q[1])).normalized()
            nx, nz = (-d.y, d.x) if s < 0 else (d.y, -d.x)
            nx, nz = (nx, nz) if nz > 0 else (-nx, -nz)
            rings.append([place(face, a + nx * k, oo, b + nz * k) for k, oo in ((0, o - 0.04), (0, o + 0.14), (0.07, o + 0.18), (0.10, o + 0.27), (0.17, o + 0.27), (0.17, o - 0.04))])
        L._shade(add(loft(rings, "Fronto", mat)), 30.0)
    if not broken:
        add(flat(face, [(u - w / 2 + 0.1, z), (u + w / 2 - 0.1, z)] + [(u + w / 2 * cos(a), z + h * (sin(a) if curved else 1 - abs(cos(a)))) for a in [pi * i / 8 for i in range(1, 8)]], o - 0.03, o + 0.05, mat))
    f(face, u, o + 0.10, z - 0.05, w + 0.12, 0.34, 0.11, mat, 0.015)


def shield(face, u, o, z, s=1.0, mat=STONE):
    """Escut heràldic amb corona, volutes i quarters gastats."""
    pts = [(-0.42, 0.5), (0, 0.44), (0.42, 0.5), (0.46, 0.1), (0.36, -0.3), (0.0, -0.62), (-0.36, -0.3), (-0.46, 0.1)]
    add(flat(face, [(u + a * s * 1.18, z + b * s * 1.14) for a, b in pts], o - 0.03, o + 0.07 * s, mat, "Escut"))
    add(flat(face, [(u + a * s, z + b * s) for a, b in pts], o - 0.03, o + 0.13 * s, mat, "Escut"))
    f(face, u, o + 0.14 * s, z - 0.02 * s, 0.05 * s, 0.05 * s, 0.86 * s, mat, 0.008)
    f(face, u, o + 0.14 * s, z + 0.06 * s, 0.76 * s, 0.045 * s, 0.05 * s, mat, 0.008)
    for a, b in ((-0.2, 0.27), (0.2, -0.16)):
        add(L.sphere(0.10 * s, place(face, u + a * s, o + 0.13 * s, z + b * s), mat_name=mat, segments=8, rings=5))
    for a, b in ((0.2, 0.27), (-0.2, -0.16)):
        f(face, u + a * s, o + 0.14 * s, z + b * s, 0.10 * s, 0.05 * s, 0.22 * s, mat, 0.01)
    f(face, u, o + 0.06 * s, z + 0.64 * s, 0.74 * s, 0.24 * s, 0.10 * s, mat, 0.015)
    for i in range(5):
        x = (i - 2) * 0.16 * s
        f(face, u + x, o + 0.06 * s, z + (0.78 - 0.02 * abs(i - 2)) * s, 0.07 * s, 0.10 * s, 0.22 * s, mat, 0.02)
    for q in (-1, 1):
        volute(face, u + q * 0.60 * s, o, z - 0.05 * s, 0.17 * s, q, mat)


def volute(face, u, o, z, r, side, mat=STONE, turns=1.6, depth=0.10):
    """Espiral de pedra en relleu."""
    n = int(turns * 9)
    pts = []
    for i in range(n + 1):
        t = i / n
        a, k = tau * turns * t - pi / 2, r * (1.0 - 0.82 * t)
        pts.append(place(face, u + side * k * cos(a), o + depth * 0.45, z + k * sin(a)))
    add(tube(pts, r * 0.24, mat, 1, 6, r * 0.12))


def sweep(points, z, profile, mat=STONE):
    """Motllura que segueix un contorn tancat `points` (x, y) en sentit antihorari."""
    n, rings = len(points), []
    for i in range(n + 1):
        a, b, c = (Vector(points[(i + k) % n]) for k in (-1, 0, 1))
        d0, d1 = (b - a).normalized(), (c - b).normalized()
        n0, n1 = Vector((d0.y, -d0.x)), Vector((d1.y, -d1.x))
        m = (n0 + n1) / max(0.3, 1.0 + n0.dot(n1))
        rings.append([(b.x + m.x * o, b.y + m.y * o, z + h) for o, h in profile])
    obj = add(loft(rings, "Correguda", mat))
    L._shade(obj, 30.0)
    return obj


def closed_profile(profile, inner=-0.05):
    return [(inner, profile[0][1])] + list(profile) + [(inner, profile[-1][1])]


def lattice(face, hole, o, mat=JOINERY, gap=0.26):
    """Gelosia de fusta: llistons en diagonal dins d'un marc."""
    u, z, w, h = hole
    f(face, u, o - 0.06, z, w - 0.02, 0.02, h - 0.02, DARK, 0.0)
    for s in (-1, 1):
        f(face, u + s * (w / 2 - 0.03), o, z, 0.07, 0.09, h, mat, 0.0)
        f(face, u, o + 0.003, z + s * (h / 2 - 0.03), w, 0.085, 0.07, mat, 0.0)
    n = int((w + h) / gap)
    for s in (-1, 1):
        for i in range(1, n):
            c = -(w + h) / 2 + (w + h) * i / n
            lo, hi = max(-w / 2, c - h / 2), min(w / 2, c + h / 2)
            if hi - lo > 0.06:
                add(bar3(place(face, u + s * lo, o - 0.012 * s, z + lo - c), place(face, u + s * hi, o - 0.012 * s, z + hi - c), 0.03, 0.022, mat, 0.0))


def mirador(u, o, z, w, h, floors, out=0.75):
    """Mirador de fusta i vidre (cara 's'): mènsula, ampits amb plafó i coronament de zinc."""
    prof = [(0.10, -0.62), (0.22, -0.50), (0.45, -0.26), (out, -0.10), (out, 0.0)]
    add(loft([[place("s", u + s * (w / 2 - 0.02 - (out - a) * 0.35), a + o - 0.04, z + b) for s, a, b in
               ((-1, 0.0, k), (-1, d, k), (1, d, k), (1, 0.0, k))] for d, k in prof], "Repisa", STONE))
    edge = o + out
    for i in range(floors):
        b = z + h * i
        f("s", u, o + out / 2 - 0.02, b + 0.08, w + 0.08, out + 0.10, 0.16, JOINERY, 0.02)
        f("s", u, edge - 0.05, b + 0.52, w - 0.02, 0.06, 0.72, JOINERY, 0.0)
        for k in range(3):
            f("s", u + (k - 1) * w / 3, edge - 0.012, b + 0.52, w / 3 - 0.22, 0.03, 0.48, JOINERY, 0.01)
        f("s", u, edge - 0.03, b + 0.90, w + 0.05, 0.13, 0.07, JOINERY, 0.01)
        f("s", u, edge - 0.07, b + (0.93 + h) / 2, w - 0.06, 0.02, h - 0.95, GLASS, 0.0)
        for s in (-1, 1):
            x = u + s * (w / 2 - 0.04)
            f("s", x, o + out / 2 - 0.05, b + 0.52, 0.05, out - 0.06, 0.72, JOINERY, 0.0)
            f("s", x, o + out / 2 - 0.05, b + (0.93 + h) / 2, 0.02, out - 0.08, h - 0.95, GLASS, 0.0)
            f("s", x, o + out / 2 - 0.05, b + 0.90, 0.10, out - 0.02, 0.07, JOINERY, 0.01)
        for k in range(4):
            f("s", u - w / 2 + 0.05 + (w - 0.10) * k / 3, edge - 0.05, b + h / 2 + 0.05, 0.09, 0.11, h - 0.1, JOINERY, 0.01)
        f("s", u, edge - 0.055, b + h - 0.62, w - 0.02, 0.07, 0.06, JOINERY, 0.0)
    t = z + h * floors
    f("s", u, o + out / 2, t + 0.08, w + 0.24, out + 0.22, 0.16, JOINERY, 0.02)
    add(loft([[place("s", u + s * (w / 2 + 0.16) * k, a, t + b) for s, a in ((-1, o - 0.02), (-1, o + (out + 0.14) * k), (1, o + (out + 0.14) * k), (1, o - 0.02))]
              for k, b in ((1.0, 0.16), (1.0, 0.20), (0.72, 0.42), (0.25, 0.58))], "Zinc", ZINC))


def balco(face, u, o, z, w, out=0.6, gap=0.2, solid_=True):
    """Com `balcony`, però la barana és una sola peça de tres costats (gasta un terç dels triangles)."""
    f(face, u, o + out / 2 - 0.03, z - 0.055, w, out + 0.06, 0.11, STONE, 0.02)
    f(face, u, o + out / 2 - 0.08, z - 0.14, w - 0.16, out - 0.08, 0.08, STONE, 0.0)
    for s in (-1, 1):
        x = u + s * (w / 2 - 0.25)
        add(loft([[place(face, x + d, a, b) for a, b in ((o - 0.02, z - 0.58), (o + 0.12, z - 0.52), (o + out * 0.72, z - 0.16), (o - 0.02, z - 0.16))]
                  for d in (-0.06, 0.06)], "Mensula", STONE))
    edge, a = o + out - 0.06, w / 2 - 0.05
    runs = (((u - a, edge), (u + a, edge)), ((u - a, edge), (u - a, o)), ((u + a, edge), (u + a, o)))
    for (a0, b0), (a1, b1) in runs:
        for h, d in ((0.98, 0.05), (0.10, 0.03)):
            add(bar3(place(face, a0, b0, z + h), place(face, a1, b1, z + h), d, d * 0.8, IRON, 0.0))
        n = max(2, round((abs(a1 - a0) + abs(b1 - b0)) / gap))
        for i in range(1, n):
            t = i / n
            f(face, a0 + (a1 - a0) * t, b0 + (b1 - b0) * t, z + 0.54, 0.018, 0.018, 0.88, IRON, 0.0)
    for s in (-1, 1):
        f(face, u + s * a, edge, z + 0.50, 0.045, 0.045, 1.08, IRON, 0.006)
    if solid_:
        solid((w, out, 1.2) if face in "sn" else (out, w, 1.2), place(face, u, o + out / 2, z + 0.4))


def hipped(x0, x1, y0, y1, z, rise, over=0.4, courses=3):
    """Teulada de pavelló lleugera; si la planta és quadrada acaba en punta."""
    a, b, c, d = x0 - over, x1 + over, y0 - over, y1 + over
    half, ym = min(b - a, d - c) / 2, (c + d) / 2
    k = half * (0.8 if b - a > d - c + 0.5 else 1.0)
    r0, r1 = (a + k, ym, z + rise), (b - k, ym, z + rise)
    for e0, e1, t0, t1 in (((a, c, z), (b, c, z), r0, r1), ((b, d, z), (a, d, z), r1, r0), ((b, c, z), (b, d, z), r1, r1), ((a, d, z), (a, c, z), r0, r0)):
        tiles(P, e0, e1, t0, t1, courses, rafters=False)
    if r1[0] - r0[0] > 0.2:
        ridge(P, r0, r1)
    for corner, top in (((a, c, z), r0), ((a, d, z), r0), ((b, c, z), r1), ((b, d, z), r1)):
        ridge(P, corner, top, 0.0, 0.10)


def broken_wall(face, strips, o0, o1, mat=WALL, holes=(), seed=1, collide=True, step=0.3):
    """Mur que ha perdut alçada. `strips`: [(u0, u1, z0, alçada a u0, alçada a u1, dent)] de costat a costat."""
    for i, (u0, u1, z0, h0, h1, tooth) in enumerate(strips):
        low = min(h0, h1)
        fn, marks = jag(seed + i, 0.0, tooth, u0, u1, step)
        mine = [h for h in holes if u0 <= h[0] <= u1 and z0 <= h[1] <= low]
        add(wall(face, u0, u1, z0, low, o0, o1, mat, mine, lambda u, g=fn, a=u0, b=u1, p=h0, q=h1, m=low: p + (q - p) * (u - a) / (b - a) - m + g(u), 0.02, marks))
        if not collide:
            continue
        doors = sorted((h[0] - h[2] / 2, h[0] + h[2] / 2, h[1] + h[3] / 2) for h in mine if h[1] - h[3] / 2 < z0 + 0.25)
        at, mean = u0, (h0 + h1) / 2 + tooth / 2
        for a, b, t in doors + [(u1, u1, 0)]:
            if a - at > 0.05:
                _wall_solid(face, at, a, z0, mean, o0, o1)
            if b > a and mean - t > 0.1:
                _wall_solid(face, a, b, t, mean, o0, o1)
            at = b


def _wall_solid(face, u0, u1, z0, z1, o0, o1):
    size = (u1 - u0, o1 - o0) if face in "sn" else (o1 - o0, u1 - u0)
    solid((*size, z1 - z0), place(face, (u0 + u1) / 2, (o0 + o1) / 2, (z0 + z1) / 2))


def rib(face, u, z_spring, w, o0, o1, width=0.45, mat=STONE, a0=0.0, a1=180.0, rise=None, n=16):
    """Arc exempt de dovelles entre els angles `a0` i `a1` (180 = sencer); a mitges queda penjat."""
    rise = rise or w / 2
    count = max(2, round(n * (a1 - a0) / 180.0))
    for i in range(count):
        t0, t1 = (radians(a0 + (a1 - a0) * (i + k) / count) for k in (0.0, 1.0))
        out = width + (0.05 if i % 2 else 0.0)
        pts = [(u + (w / 2 + g) * cos(t), z_spring + (rise + g) * sin(t)) for t, g in ((t0, 0), (t0 + 0.002, out), (t1 - 0.002, out), (t1, 0))]
        inset = 0.012 * (i % 3)
        add(flat(face, pts, o0 + inset, o1 - inset, mat, "Dovella"))


def fuse(objs, mat, voxel=0.02, faces=2600, smooth=6):
    """Fon volums solapats en una sola superfície esculpida."""
    bm = bmesh.new()
    for o in objs:
        bpy.context.view_layer.update()
        me = o.data.copy()
        me.transform(o.matrix_world)
        bm.from_mesh(me)
        bpy.data.objects.remove(o, do_unlink=True)
    obj = new_object(bm, "Escultura", mat)
    m = obj.modifiers.new("R", "REMESH")
    m.mode, m.voxel_size = "VOXEL", voxel
    m = obj.modifiers.new("S", "SMOOTH")
    m.factor, m.iterations = 0.5, smooth
    obj.modifiers.new("D", "DECIMATE").ratio = 1.0
    deps = bpy.context.evaluated_depsgraph_get()
    count = len(obj.evaluated_get(deps).data.polygons) * 2
    obj.modifiers["D"].ratio = min(1.0, faces / max(count, 1))
    bpy.context.view_layer.update()
    me = bpy.data.meshes.new_from_object(obj.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    obj.modifiers.clear()
    obj.data = me
    me.materials.clear()
    me.materials.append(bpy.data.materials.get(mat) or bpy.data.materials.new(mat))
    L._shade(obj, 60.0)
    return obj


def robed(loc, yaw=0.0, s=1.0, mat=STONE, faces=2600, broken=True):
    """Sant amb hàbit i mantell, 2 m d'alt a escala 1; esculpit i fos en una sola pell."""
    parts, n = [], 44
    prof = [(0.0, .33, .29, .050), (0.06, .335, .295, .052), (0.35, .30, .26, .046), (0.70, .265, .225, .036), (1.0, .235, .20, .024),
            (1.16, .215, .175, .014), (1.32, .245, .175, .008), (1.46, .255, .165, .004), (1.54, .215, .145, 0), (1.60, .12, .11, 0), (1.70, .075, .08, 0)]
    rings = []
    for z, rx, ry, amp in prof:
        cx = 0.045 * sin(z * 2.1)
        ring_ = []
        for i in range(n):
            t = tau * i / n
            fold = amp * (abs(sin(t * 4.5 + z * 0.9)) * 1.6 - 1.0) * (1.0 + 0.4 * sin(t * 2 + 1))
            ring_.append((cx + (rx + fold) * cos(t), (ry + fold) * sin(t), z))
        rings.append(ring_)
    parts.append(loft(rings, "Habit", mat))
    head = Vector((0.035, -0.045, 1.80))
    parts.append(L.sphere(0.10, head, mat_name=mat, scale=(0.86, 1.02, 1.26), segments=16, rings=12))
    parts.append(L.sphere(0.05, head + Vector((0, -0.045, -0.075)), mat_name=mat, scale=(0.9, 1.0, 1.0), segments=10, rings=8))
    parts.append(tube([head + Vector(v) for v in ((0, -0.095, 0.035), (0, -0.125, -0.015), (0, -0.10, -0.03))], 0.016, mat, 2, 6))
    parts.append(tube([head + Vector(v) for v in ((-0.07, -0.075, 0.035), (0, -0.102, 0.045), (0.07, -0.075, 0.035))], 0.014, mat, 2, 6))
    # Caputxa: volta per darrere el cap i cau damunt les espatlles.
    parts.append(tube([head + Vector(v) for v in ((-0.13, -0.05, -0.24), (-0.125, -0.02, -0.05), (-0.09, 0.0, 0.10), (0, 0.0, 0.155), (0.09, 0.0, 0.10), (0.125, -0.02, -0.05), (0.13, -0.05, -0.24))], 0.036, mat, 3, 8))
    parts.append(L.sphere(0.135, head + Vector((0, 0.05, 0.02)), mat_name=mat, scale=(0.95, 0.85, 1.12), segments=14, rings=10))
    parts.append(tube([head + Vector(v) for v in ((0, 0.09, 0.0), (0, 0.12, -0.18), (-0.02, 0.16, -0.40))], 0.10, mat, 3, 10, 0.13))
    for q in (-1, 1):
        parts.append(tube([head + Vector(v) for v in ((q * 0.075, 0.03, 0.0), (q * 0.085, 0.03, -0.12), (q * 0.11, 0.03, -0.34))], 0.062, mat, 3, 9, 0.085))
    # Mantell: feix de plecs de l'espatlla esquerra a la cadera dreta, i caiguda per l'esquena.
    for k in range(5):
        d = 0.05 * k
        parts.append(tube([(0.22, 0.02, 1.50 - d * 0.6), (0.13, -0.17, 1.36 - d), (-0.05, -0.215, 1.12 - d), (-0.215, -0.13, 0.92 - d * 1.2), (-0.26, 0.05, 0.84 - d)], 0.032, mat, 4, 7, 0.026))
    for k in range(4):
        parts.append(tube([(-0.25 + 0.03 * k, -0.06 - 0.03 * k, 0.88), (-0.30 + 0.035 * k, -0.09 - 0.035 * k, 0.55), (-0.32 + 0.05 * k, -0.11 - 0.04 * k, 0.22 + 0.07 * k)], 0.030, mat, 3, 7, 0.018))
    # Braços: el dret alçat (trencat pel canell si `broken`), l'esquerre aguanta un llibre.
    parts.append(tube([(-0.20, 0.0, 1.46), (-0.31, -0.02, 1.24), (-0.30, -0.20, 1.27), (-0.26, -0.30, 1.44)], 0.075, mat, 4, 10, 0.052))
    parts.append(tube([(-0.30, -0.16, 1.24), (-0.30, -0.19, 1.05), (-0.29, -0.17, 0.90)], 0.055, mat, 3, 8, 0.02))
    if not broken:
        parts.append(tube([(-0.26, -0.29, 1.43), (-0.25, -0.33, 1.53), (-0.25, -0.33, 1.60)], 0.034, mat, 3, 8, 0.022))
    parts.append(tube([(0.21, 0.0, 1.46), (0.32, -0.02, 1.22), (0.24, -0.20, 1.10), (0.10, -0.27, 1.13)], 0.076, mat, 4, 10, 0.05))
    parts.append(tube([(0.28, -0.12, 1.12), (0.28, -0.16, 0.92), (0.26, -0.15, 0.74)], 0.06, mat, 3, 8, 0.02))
    book = L.box((0.20, 0.07, 0.27), (0.10, -0.31, 1.20), mat_name=mat, bevel=0.01)
    book.rotation_euler = (0.35, 0.0, 0.25)
    parts.append(book)
    obj = fuse(parts, mat, 0.017, faces, 3)
    obj.location, obj.rotation_euler, obj.scale = loc, (0, 0, yaw), (s, s, s)
    return add(obj)
