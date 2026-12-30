"""Ajudants de la runa i les deixalles: trossos fracturats, plaques mossegades,
terrenys tancats, parets de maons un per un, ferros, teles i esquelets amb postura."""
import random
from contextlib import contextmanager
from math import cos, pi, sin, tau

import bmesh
import bpy
from mathutils import Euler, Matrix, Vector, noise

import furn_bones as B
import mansion_builder_lib as L
from furn_lib import P, add, group, pipe
from pilot_car import loft, new_object

CONC, DARK, BRICK, PLASTER = "MAT_RvConcrete", "MAT_RvConcreteDark", "MAT_RvBrickPlain", "MAT_RvPlasterWhite"
GYPSUM, DUST, RUST, PINE = "MAT_RvGypsum", "MAT_RvRock", "MAT_FnRust", "MAT_FnPine"
MIX = (CONC, CONC, BRICK, PLASTER, DARK, BRICK)


def n3(x, y=0.0, z=0.0):
    return noise.noise(Vector((x, y, z)))


def place(obj, loc, rot):
    obj.matrix_world = Matrix.Translation(loc) @ Euler(rot).to_matrix().to_4x4()
    return obj


# --- Fractures ----------------------------------------------------------------

def _bisect(bm, co, no, fill=True):
    geom = bm.verts[:] + bm.edges[:] + bm.faces[:]
    r = bmesh.ops.bisect_plane(bm, geom=geom, plane_co=co, plane_no=no, clear_outer=True, dist=1e-5)
    if fill:
        edges = [e for e in r["geom_cut"] if isinstance(e, bmesh.types.BMEdge) and e.is_boundary]
        if edges:
            bmesh.ops.holes_fill(bm, edges=edges, sides=0)


def chunk(size, loc, mat, seed=0, rot=None, cuts=4, flat=False, fine=0, bite=0.10, angle=28.0):
    """Tros trencat: caixa tallada amb plans a l'atzar; `flat` conserva les dues cares grans,
    `fine` la subdivideix i la rosega."""
    rng = random.Random(seed * 7919 + 13)
    s = Vector(size)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co = Vector((v.co.x * s.x, v.co.y * s.y, v.co.z * s.z))
    for _ in range(cuts):
        q = rng.uniform(0, tau)
        n = Vector((cos(q), sin(q), rng.uniform(-0.35, 0.35) if flat else rng.uniform(-1, 1))).normalized()
        reach = (abs(n.x) * s.x + abs(n.y) * s.y + abs(n.z) * s.z) / 2
        _bisect(bm, n * reach * rng.uniform(0.52, 0.86), n)
    for _ in range(fine):
        bmesh.ops.triangulate(bm, faces=bm.faces[:])
        bmesh.ops.subdivide_edges(bm, edges=[e for e in bm.edges if e.calc_length() > min(s) * 0.35], cuts=1, use_grid_fill=True)
    k = min(s) * bite * (1.6 if fine else 1.0)
    for v in bm.verts:
        v.co += noise.noise_vector(v.co * (1.9 / max(min(s), 0.02)) + Vector((seed * 3.3, 1, 0))) * k
    obj = new_object(bm, "Tros", mat)
    L._shade(obj, angle)
    place(obj, loc, rot if rot is not None else (rng.uniform(-0.6, 0.6), rng.uniform(-0.6, 0.6), rng.uniform(0, tau)))
    return add(obj)


def brick(loc, rot, seed=0, mat=BRICK, whole=0.6):
    rng = random.Random(seed * 31 + 5)
    if rng.random() < whole:
        return chunk((0.235, 0.112, 0.055), loc, mat, seed, rot, 1 if rng.random() < 0.5 else 0, False, 0, 0.07)
    return chunk((rng.uniform(0.10, 0.18), 0.112, 0.055), loc, mat, seed, rot, 3, True, 0, 0.12)


def jag(points, broken=None, step=0.09, amp=0.045, seed=0):
    """Contorn 2D on els costats trencats es tornen dents irregulars."""
    rng = random.Random(seed)
    out = []
    n = len(points)
    for i in range(n):
        a, b = Vector(points[i][:2]), Vector(points[(i + 1) % n][:2])
        out.append(a)
        if broken is not None and not broken[i]:
            continue
        d = b - a
        m = max(1, int(d.length / step))
        nrm = Vector((-d.y, d.x)).normalized()
        for k in range(1, m):
            t = (k + rng.uniform(-0.35, 0.35)) / m
            big = n3(k * 0.45 + seed * 1.7, i * 3.1) * amp * 1.6
            out.append(a + d * t + nrm * (big + rng.uniform(-amp, amp) * 0.75))
    return out


def plate(outline, t, mat, seed=0, slant=0.02, wave=0.0, angle=28.0):
    """Placa plana (z 0..t) amb cantell de fractura: el contorn canvia de dalt a baix."""
    rng = random.Random(seed + 99)
    c = sum((Vector(q[:2]) for q in outline), Vector((0, 0))) / len(outline)
    rows = []
    for z, k in ((0.0, rng.uniform(-1, 1)), (t * 0.45, 0.6), (t, 0.0)):
        ring = []
        for i, q in enumerate(outline):
            q = Vector(q[:2])
            out = (q - c).normalized()
            q = q + out * slant * (k + (rng.uniform(-0.7, 0.7) if z < t else 0.0))
            ring.append((q.x, q.y, z + wave * n3(q.x * 2.2, q.y * 2.2, seed)))
        rows.append(ring)
    obj = loft(rows, "Placa", mat)
    L._shade(obj, angle)
    return add(obj)


def blob(rx, ry, seed=0, n=16, rough=0.35):
    """Contorn irregular al voltant de l'origen."""
    return [(cos(tau * i / n) * rx * (1 + rough * 1.6 * n3(cos(tau * i / n) * 1.4, sin(tau * i / n) * 1.4, seed * 2.3) + rough * 0.35 * n3(i * 1.7, seed)),
             sin(tau * i / n) * ry * (1 + rough * 1.6 * n3(cos(tau * i / n) * 1.4, sin(tau * i / n) * 1.4, seed * 2.3) + rough * 0.35 * n3(i * 1.7, seed))) for i in range(n)]


def shaft(r, z0, z1, mat, seed=0, n=20, top=True, bottom=False, flutes=0, amp=0.16, taper=1.0):
    """Fust de columna amb un cap (o tots dos) trencat."""
    def ring(z, k, rough):
        out = []
        for i in range(n):
            q = tau * i / n
            rr = r * k * (1 + (z - z0) / (z1 - z0) * (taper - 1)) * (0.955 if flutes and i % 2 else 1.0)
            x, y = cos(q) * rr, sin(q) * rr
            out.append((x, y, z + rough * (n3(x * 7, y * 7, seed) * 1.4 + 0.5 * n3(x * 19, y * 19, seed + 5))))
        return out
    rows = []
    if bottom:
        rows += [ring(z0 + amp * 0.3, 0.15, amp), ring(z0 + amp * 0.15, 0.6, amp), ring(z0, 0.97, amp)]
    else:
        rows += [ring(z0, 1.0, 0)]
    rows += [ring(z0 + (z1 - z0) * t, 1.0, 0) for t in (0.3, 0.7)]
    rows += [ring(z1, 0.97, amp), ring(z1 + amp * 0.05, 0.6, amp), ring(z1 - amp * 0.1, 0.15, amp)] if top else [ring(z1, 1.0, 0)]
    obj = loft(rows, "Fust", mat)
    L._shade(obj, 32.0)
    return add(obj)


# --- Terreny i escampats ------------------------------------------------------

def terrain(fn, x0, x1, y0, y1, nx, ny, mat, floor=-0.05, angle=60.0):
    """Superfície d'alçada tancada pels costats; on `fn` no passa de zero no hi ha res."""
    bm = bmesh.new()
    grid = [[bm.verts.new((x0 + (x1 - x0) * i / nx, y0 + (y1 - y0) * j / ny, 0)) for i in range(nx + 1)] for j in range(ny + 1)]
    for row in grid:
        for v in row:
            v.co.z = max(fn(v.co.x, v.co.y), floor)
    for j in range(ny):
        for i in range(nx):
            q = (grid[j][i], grid[j][i + 1], grid[j + 1][i + 1], grid[j + 1][i])
            if max(v.co.z for v in q) > floor + 1e-5:
                bm.faces.new(q)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    edges = [e for e in bm.edges if e.is_boundary and max(v.co.z for v in e.verts) > floor + 1e-4]
    if edges:
        r = bmesh.ops.extrude_edge_only(bm, edges=edges)
        for v in r["geom"]:
            if isinstance(v, bmesh.types.BMVert):
                v.co.z = floor
    obj = new_object(bm, "Terreny", mat)
    # Un terreny obert per sota: assegura que les normals miren amunt.
    if sum(f.normal.z * f.area for f in obj.data.polygons) < 0:
        obj.data.flip_normals()
    L._shade(obj, angle)
    return add(obj)


def dome(a, b, h, seed=0, rough=0.25, sharp=1.25, cx=0.0, cy=0.0):
    """Funció d'alçada d'un munt de base irregular."""
    def fn(x, y):
        x, y = x - cx, y - cy
        q = ((x / a) ** 2 + (y / b) ** 2) ** 0.5
        q *= 1 + rough * 0.9 * n3(x / a * 1.3, y / b * 1.3, seed * 1.9)
        base = h * (1 - q ** sharp)
        k = min(1.0, max(0.0, (1 - q) * 3))
        return base + (n3(x * 5, y * 5, seed) * 0.10 + n3(x * 13, y * 13, seed) * 0.045) * rough * 2.2 * min(h, 0.5) * k
    return fn


def strew(fn, a, b, n, seed=0, mats=MIX, kmin=0.03, kmax=0.20, flat=0.7, fine_over=0.24, bricks=True, cx=0.0, cy=0.0, power=2.4, spread=1.0, region=None):
    """Escampa trossos damunt de la funció d'alçada, molts de petits i pocs de grans."""
    rng = random.Random(seed)
    done = tries = 0
    while done < n and tries < n * 12:
        tries += 1
        q, r = rng.uniform(0, tau), rng.random() ** 0.6 * spread
        x, y = cx + cos(q) * a * r, cy + sin(q) * b * r
        if region and not region(x, y):
            continue
        k = kmin + (kmax - kmin) * rng.random() ** power * (1.15 - 0.5 * r)
        e = 0.06
        gx, gy = (fn(x + e, y) - fn(x - e, y)) / (2 * e), (fn(x, y + e) - fn(x, y - e)) / (2 * e)
        z = max(0.0, fn(x, y))
        m = mats[done % len(mats)]
        tilt = (max(-0.9, min(0.9, gy)) * 0.7 + rng.uniform(-0.35, 0.35), -max(-0.9, min(0.9, gx)) * 0.7 + rng.uniform(-0.35, 0.35), rng.uniform(0, tau))
        if m == BRICK and bricks:
            brick((x, y, z + 0.018), tilt, seed * 100 + done, m, 0.45)
        else:
            h = k * rng.uniform(0.35, flat)
            chunk((k * 1.25, k * rng.uniform(0.75, 1.1), h), (x, y, z + h * 0.18), m, seed * 100 + done, tilt, 4, fine=1 if k > fine_over else 0)
        done += 1


def ground(level=-0.002, walls=()):
    """Talla el que queda sota terra (i darrere de `walls` = [(punt, normal cap enfora)])."""
    bpy.context.view_layer.update()
    planes = [((0, 0, level), (0, 0, -1))] + list(walls)
    for obj in list(P):
        m = obj.matrix_world
        pts = [m @ v.co for v in obj.data.vertices]
        todo = [(Vector(c), Vector(n)) for c, n in planes if any((q - Vector(c)).dot(Vector(n)) > 1e-4 for q in pts)]
        if not todo:
            continue
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        bm.transform(m)
        for i, (c, n) in enumerate(todo):
            _bisect(bm, c, n, fill=False)
        if not bm.faces:
            bm.free()
            P.remove(obj)
            bpy.data.objects.remove(obj, do_unlink=True)
            continue
        bm.to_mesh(obj.data)
        bm.free()
        obj.matrix_world = Matrix.Identity(4)
    bpy.context.view_layer.update()


# --- Obra, ferros i fusta -----------------------------------------------------

def _boxes(items, mat, wear=0.006, angle=30.0):
    """Moltes caixes en una sola malla: (centre, mida, gir en z, gir en y)."""
    bm = bmesh.new()
    for i, (c, s, rz, ry) in enumerate(items):
        m = Matrix.Translation(c) @ Euler((0, ry, rz)).to_matrix().to_4x4()
        vs = []
        for x, y, z in ((-1, -1, -1), (1, -1, -1), (1, 1, -1), (-1, 1, -1), (-1, -1, 1), (1, -1, 1), (1, 1, 1), (-1, 1, 1)):
            q = m @ Vector((x * s[0] / 2, y * s[1] / 2, z * s[2] / 2))
            vs.append(bm.verts.new(q + noise.noise_vector(q * 23 + Vector((i, 0, 0))) * wear))
        for f in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
            bm.faces.new([vs[k] for k in f])
    obj = new_object(bm, "Obra", mat)
    L._shade(obj, angle)
    return add(obj)


def brick_wall(x0, x1, h, inside, t=0.24, seed=0, mat=BRICK, joint=GYPSUM, loose=True):
    """Mur de maons un per un on `inside(x, z)` és cert; les vores queden dentades."""
    rng = random.Random(seed)
    pitch, length = 0.070, 0.252
    bricks, mortar = [], []
    for r in range(int(h / pitch)):
        z = r * pitch + 0.030
        x = x0 + (length / 2 if r % 2 == 0 else length)
        cells = []
        if r % 2:
            cells.append((x0 + length / 4, length / 2))
        while x + length / 2 <= x1 + 1e-6:
            cells.append((x, length))
            x += length
        if x - length / 2 < x1 - 0.03:
            cells.append(((x - length / 2 + x1) / 2, x1 - (x - length / 2)))
        run = None
        for c, w in cells:
            ok = inside(c, z)
            if not ok and w > 0.2:
                for s in (-1, 1):
                    if inside(c + s * w / 4, z) and rng.random() < 0.7:
                        c, w, ok = c + s * w / 4, w / 2, True
                        break
            if not ok:
                if run:
                    mortar.append((run, z))
                run = None
                continue
            edge = not (inside(c - 0.26, z) and inside(c + 0.26, z) and inside(c, z + 0.08))
            jy = rng.uniform(-0.007, 0.007) if edge else rng.uniform(-0.003, 0.003)
            bricks.append(((c, jy, z), (w - 0.012, t + rng.uniform(-0.004, 0.004), 0.058), rng.uniform(-0.07, 0.07) if edge and loose else 0, rng.uniform(-0.04, 0.04) if edge and loose else 0))
            lo, hi = c - w / 2, c + w / 2
            if run and abs(run[1] - lo) < 0.02:
                run = (run[0], hi)
            else:
                if run:
                    mortar.append((run, z))
                run = (lo, hi)
        if run:
            mortar.append((run, z))
    _boxes(bricks, mat)
    _boxes([(((a + b) / 2, 0, z + 0.012), (b - a - 0.03, t - 0.044, pitch), 0, 0) for (a, b), z in mortar], joint, 0.004)


def skin(points, y, mat, broken=None, back=False, t=0.026, seed=0, amp=0.035, step=0.08):
    """Arrebossat trencat sobre la cara d'un mur (punts en x, z)."""
    pts = [(-x, z) for x, z in points] if back else list(points)
    if back:
        pts = pts[::-1]
        if broken is not None:
            broken = [broken[(len(points) - 2 - i) % len(points)] for i in range(len(points))]
    with group((0, y, 0), (pi / 2, 0, pi if back else 0)):
        plate(jag(pts, broken, step, amp, seed), t, mat, seed, 0.010)


def rebar(points, r=0.007, mat=RUST, bend=0.10, segs=6):
    return pipe(points, r, mat, bend, segs, 3)


def rebars(a, b, n, out, r=0.007, seed=0, droop=0.10):
    """Ferros que surten d'una fractura entre `a` i `b` cap a `out`."""
    rng = random.Random(seed)
    a, b, out = Vector(a), Vector(b), Vector(out)
    for i in range(n):
        p = a.lerp(b, (i + 0.5) / n)
        k = rng.uniform(0.55, 1.15)
        side = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-1, 0.6))) * out.length * 0.35
        rebar([p - out * 0.3, p + out * 0.35 * k, p + out * 0.75 * k + side * 0.4, p + out * k + side + Vector((0, 0, -droop * k))], r)


def timber(a, b, w, d, mat=PINE, seed=0, split=0.14, ends=(True, True)):
    """Biga de fusta amb guerxesa i caps estellats."""
    rng = random.Random(seed)
    a, b = Vector(a), Vector(b)
    dr = (b - a).normalized()
    side = dr.cross(Vector((0, 0, 1)))
    side = (side if side.length > 0.05 else Vector((1, 0, 0))).normalized()
    up = side.cross(dr)
    prof = [(-1, -1), (-0.35, -1), (0.35, -1), (1, -1), (1, -0.3), (1, 0.35), (1, 1), (0.3, 1), (-0.35, 1), (-1, 1), (-1, 0.3), (-1, -0.35)]
    jit = [[rng.uniform(-0.25, 1.0) ** 1 * split for _ in prof] for _ in range(2)]
    rows = []
    n = 6
    for i in range(n + 1):
        t = i / n
        ring = []
        for k, (x, y) in enumerate(prof):
            q = a.lerp(b, t) + side * x * w / 2 + up * y * d / 2
            q += noise.noise_vector(q * 3.0 + Vector((seed, 0, k * 0.4))) * w * 0.05
            if i == 0 and ends[0]:
                q -= dr * jit[0][k]
            if i == n and ends[1]:
                q += dr * jit[1][k]
            ring.append(q)
        rows.append(ring)
    for e, row in ((0, rows[0]), (1, rows[-1])):
        if ends[e]:
            c = sum(row, Vector()) / len(row)
            inner = [c + (q - c) * 0.35 + dr * (1 if e else -1) * rng.uniform(-0.6, 0.5) * split for q in row]
            rows.insert(0, inner) if e == 0 else rows.append(inner)
    obj = loft(rows, "Biga", mat)
    L._shade(obj, 34.0)
    return add(obj)


def plank(a, b, w, t, mat=PINE, seed=0):
    return timber(a, b, w, t, mat, seed, w * 0.7, (seed % 2 == 0, seed % 3 != 0))


# --- Teles, bosses i papers ---------------------------------------------------

def rag(fn, nu, nv, mat, thick=0.004, seed=0, torn=0.03, wrinkle=0.012, angle=75.0):
    """Tela amb arrugues i vores esfilagarsades."""
    def go(u, v):
        e = torn * (n3(u * 9, seed) * (1 if v > 0.99 else 0) + n3(v * 9, seed + 4) * (1 if u > 0.99 else 0))
        q = Vector(fn(min(1, u + (e if u > 0.99 else 0)), min(1, v + (e if v > 0.99 else 0))))
        return q + noise.noise_vector(q * 9 + Vector((seed, 0, 0))) * wrinkle
    from furn_lib import sheet
    return sheet(go, nu, nv, thick, mat, angle)


def lump(rx, ry, rz, loc, mat, seed=0, rot=(0, 0, 0), n=18, m=9, rough=0.16, flat=0.35, freq=2.2, fold=0.0, angle=75.0):
    """Volum orgànic tou, aplanat per sota."""
    rows = []
    for j in range(m + 1):
        f = -pi / 2 + pi * (j / m)
        ring = []
        for i in range(n):
            q = tau * i / n
            d = Vector((cos(q) * max(cos(f), 0.02), sin(q) * max(cos(f), 0.02), sin(f)))
            k = 1 + rough * (noise.noise(d * freq + Vector((seed * 3.1, 0, 0))) * 1.5 + 0.5 * noise.noise(d * freq * 2.6 + Vector((0, seed, 0))))
            k += fold * abs(sin(q * 7 + seed + d.z * 2)) * max(0, d.z)
            z = d.z * rz * k
            z = max(z, -rz * flat + 0.04 * rz * d.z)
            ring.append((d.x * rx * k, d.y * ry * k, z + rz * flat))
        rows.append(ring)
    obj = loft(rows, "Tou", mat)
    L._shade(obj, angle)
    place(obj, loc, rot)
    return add(obj)


def trash_bag(loc, r=0.30, mat="MAT_TrashBagBlack", seed=0, rot=(0, 0, 0), squash=0.85):
    """Bossa nuada: panxa amb bonys, plecs que pugen cap al nus i orelles."""
    rng = random.Random(seed)
    rows, n = [], 26
    prof = [(0.10, 0.0), (0.72, 0.01), (0.98, 0.16), (1.04, 0.42), (0.94, 0.74), (0.70, 1.02), (0.42, 1.20), (0.19, 1.32), (0.075, 1.40), (0.055, 1.44), (0.11, 1.49), (0.20, 1.60), (0.10, 1.585)]
    for j, (k, z) in enumerate(prof):
        ring = []
        for i in range(n):
            q = tau * i / n
            d = Vector((cos(q), sin(q), z))
            bump = 1 + 0.22 * noise.noise(d * 1.9 + Vector((seed * 2.7, 0, 0))) + 0.10 * noise.noise(d * 5 + Vector((0, seed, 0)))
            pleat = 0.10 * min(1, max(0, z - 0.55) * 1.4) * sin(q * 9 + seed + 2 * n3(q, z, seed))
            ear = 0.05 * (i % 2) if j > 10 else 0
            kk = k * (bump if 0.05 < z < 1.3 else 1) + pleat * k + ear * sin(q * 2 + seed)
            ring.append((cos(q) * r * kk, sin(q) * r * kk, r * z * squash + (0.05 * r * sin(q * 5 + seed) if j > 10 else 0)))
        rows.append(ring)
    obj = loft(rows, "Bossa", mat)
    L._shade(obj, 55.0)
    place(obj, loc, rot if rot != (0, 0, 0) else (rng.uniform(-0.25, 0.25), rng.uniform(-0.25, 0.25), rng.uniform(0, tau)))
    return add(obj)


def paper(w, h, loc, yaw, mat="MAT_FnPaper", seed=0, curl=0.02, nu=3, nv=4):
    """Full solt a terra, amb alguna punta aixecada."""
    rng = random.Random(seed)
    cu, cv, amp = rng.choice((0, 1)), rng.choice((0, 1)), rng.uniform(0.3, 1.6) * curl
    c, s = cos(yaw), sin(yaw)
    bm = bmesh.new()
    vs = []
    for j in range(nv + 1):
        row = []
        for i in range(nu + 1):
            u, v = i / nu, j / nv
            z = amp * max(0, 1 - ((u - cu) ** 2 + (v - cv) ** 2) ** 0.5 * 1.3) ** 2 * 2.5 + 0.004 * n3(u * 3, v * 3, seed)
            x, y = (u - 0.5) * w, (v - 0.5) * h
            row.append(bm.verts.new((loc[0] + x * c - y * s, loc[1] + x * s + y * c, loc[2] + max(0, z) + 0.0011 * u + 0.0007 * v)))
        vs.append(row)
    for j in range(nv):
        for i in range(nu):
            bm.faces.new((vs[j][i], vs[j][i + 1], vs[j + 1][i + 1], vs[j + 1][i]))
    obj = new_object(bm, "Full", mat)
    md = obj.modifiers.new("Gruix", "SOLIDIFY")
    md.thickness, md.offset = 0.0012, 0.0
    L._apply_mods(obj)
    L._shade(obj, 60.0)
    return add(obj)


def shard(loc, r, mat, seed=0, rot=(0, 0, 0), t=0.004):
    """Vidre trencat: polígon punxegut."""
    rng = random.Random(seed)
    n = rng.choice((3, 3, 4, 4, 5))
    q0 = rng.uniform(0, tau)
    pts = [(cos(q0 + tau * (i + rng.uniform(-0.28, 0.28)) / n) * r * rng.uniform(0.35, 1.15), sin(q0 + tau * (i + rng.uniform(-0.28, 0.28)) / n) * r * rng.uniform(0.35, 1.15)) for i in range(n)]
    obj = loft([[(x, y, z) for x, y in pts] for z in (0.0, t)], "Vidre", mat)
    L._shade(obj, 20.0)
    place(obj, loc, rot)
    return add(obj)


# --- Ossos amb postura --------------------------------------------------------

@contextmanager
def bones(detail=0.13):
    old = B.BONE, B.CAVITY, B.TEETH, B.DETAIL
    B.BONE, B.CAVITY, B.TEETH, B.DETAIL = "MAT_RvBone", "MAT_FnShadow", "MAT_RvBone", detail
    try:
        yield
    finally:
        B.BONE, B.CAVITY, B.TEETH, B.DETAIL = old


class frame(group):
    """Grup orientat amb tres eixos."""

    def __init__(self, loc, x, y, z):
        m = Matrix((x, y, z)).transposed().to_4x4()
        self.m = Matrix.Translation(loc) @ m


def ortho(up, face):
    up = Vector(up).normalized()
    face = Vector(face)
    face = (face - up * face.dot(up)).normalized()
    return up, face, up.cross(face).normalized()  # amunt, endavant, costat esquerre


def skeleton_pose(spine, face, head_up, head_face, arms, legs, seed=0, detail=0.13, skull=True, hands=True):
    """`spine`: punts de la pelvis al coll; `face`: direcció del pit; braços i cames
    {+1|-1: (espatlla|None, colze, mà)} i {+1|-1: (genoll, turmell, punta)} — el costat és el del cos."""
    from pilot_car import catmull
    rng = random.Random(seed)
    path = catmull([Vector(q) for q in spine], 6)
    lens = [0.0]
    for a, b in zip(path, path[1:]):
        lens.append(lens[-1] + (b - a).length)

    def at(t):
        d = t * lens[-1]
        for i in range(len(path) - 1):
            if lens[i + 1] >= d or i == len(path) - 2:
                k = (d - lens[i]) / max(1e-6, lens[i + 1] - lens[i])
                return path[i].lerp(path[i + 1], k), (path[i + 1] - path[i]).normalized()
    with bones(detail):
        n = 18
        for i in range(n):
            q, t = at((i + 0.5) / n)
            up, f, s = ortho(t, face)
            r, h = 0.021 - 0.009 * i / n, lens[-1] / n * 0.40
            obj = loft([[q + up * z + (s * cos(tau * k / 8) + f * sin(tau * k / 8) * 0.8) * r * m for k in range(8)] for z, m in ((-h, 1), (0, 0.8), (h, 1))], "Vertebra", B.BONE)
            L._shade(obj, 40.0)
            add(obj)
            pipe([q - f * r * 0.5, q - f * (r + 0.016) - up * 0.008], 0.005, B.BONE, 0, 5, 1, 0.003)
        for i in range(10):
            q, t = at(0.42 + 0.047 * i)
            up, f, s = ortho(t, face)
            k = 0.62 + 0.42 * sin(pi * (10 - i + 1.2) / 12.5)
            w, d = 0.135 * k, 0.175 * k
            for sd in (-1, 1):
                if rng.random() < 0.08:
                    continue
                short = 0.72 if i < 2 else 1.0
                pts = [(0.012, 0.0, 0.0), (w * 0.7, -0.022, -0.004), (w, d * 0.40, -0.028), (w * 0.62, d * 0.92, -0.055)] + ([(0.018, d, -0.045)] if short == 1.0 else [])
                pipe([q + s * sd * x + f * y + up * z for x, y, z in pts], 0.0058, B.BONE, 0.055, 6, 3, 0.0044)
        a, t = at(0.55)
        b, _ = at(0.86)
        up, f, s = ortho(b - a, face)
        pipe([a + f * 0.150, (a + b) / 2 + f * 0.172, b + f * 0.105], 0.012, B.BONE, 0.04, 6, 2, 0.015)
        hip, t = at(0.0)
        up, f, s = ortho(t, face)
        for sd in (-1, 1):
            rows = []
            for k in range(8):
                q = -0.75 + k * 0.42
                c = hip + s * sd * (0.030 + 0.088 * max(0.0, sin(q * 0.8 + 0.5))) + up * (0.085 * sin(q * 0.75) + 0.01) + f * (0.075 * cos(q) - 0.02)
                rows.append([c + up * x + s * sd * y + f * z for x, y, z in ((-0.032, 0.006, 0.0), (0.0, -0.009, 0.006), (0.034, 0.008, 0.0), (0.0, 0.010, -0.004))])
            o = loft(rows, "Maluc", B.BONE)
            L._shade(o, 70.0)
            add(o)
        sq, st = at(0.90)
        up, f, s = ortho(st, face)
        for sd, (sh, el, ha) in arms.items():
            sh = Vector(sh) if sh is not None else sq + s * sd * 0.17 - up * 0.01 + f * 0.01
            el, ha = Vector(el), Vector(ha)
            pipe([sq + f * 0.09 + s * sd * 0.02, sq + f * 0.075 + s * sd * 0.10, sh + up * 0.015], 0.0065, B.BONE, 0.04, 6, 2)
            o = loft([[sq + s * sd * x + up * z - f * (0.022 + y) for x, z, y in ((0.055, 0.0, dy), (0.135, 0.01, dy - 0.02), (0.085, -0.12, dy))] for dy in (0.0, 0.007)], "Omoplat", B.BONE)
            add(o)
            B.long_bone(sh, el, 0.0115, seed + 5 + sd)
            side = (ha - el).cross(Vector((0.3, 0.2, 1))).normalized() * 0.011
            B.long_bone(el + side, ha + side, 0.0080, seed + 9 + sd, 0.7)
            B.long_bone(el - side, ha - side, 0.0070, seed + 12 + sd, 0.7)
            if hands:
                d = (ha - el).normalized()
                hs = d.cross(Vector((0, 0, 1)))
                hs = (hs if hs.length > 0.2 else Vector((1, 0, 0))).normalized()
                for k in range(4):
                    o0 = ha + hs * (k - 1.5) * 0.016
                    tip = o0 + d * 0.15 + hs * (k - 1.5) * 0.013 + Vector((0, 0, -0.012 * (k % 2)))
                    pipe([o0, o0.lerp(tip, 0.5), tip + Vector((0, 0, -0.02))], 0.0048, B.BONE, 0.02, 5, 1, 0.0032)
        for sd, (kn, an, toe) in legs.items():
            top = hip + s * sd * 0.095 + f * 0.01
            kn, an, toe = Vector(kn), Vector(an), Vector(toe)
            B.long_bone(top, kn, 0.0150, seed + 20 + sd)
            side = (an - kn).cross(toe - an).normalized() * 0.014 * sd
            B.long_bone(kn, an, 0.0125, seed + 24 + sd)
            B.long_bone(kn.lerp(an, 0.05) - side * 1.6, an - side * 1.6, 0.0065, seed + 28 + sd, 0.6)
        if skull:
            q, t = at(1.0)
            up, f, s = ortho(head_up, head_face)
            with frame(q + up * 0.004 - f * 0.012, s, -f, up):
                B.skull((0, 0, -0.045), 0, 0, 0, True, seed)
    return hip, sq


def trouser(points, r0, r1, mat, seed=0, flat=0.55, end=0.05, n=12):
    """Camal o màniga buida al voltant de l'os: tub fluix, xafat i esfilagarsat."""
    from pilot_car import catmull
    path = catmull([Vector(q) for q in points], 5)
    rows = []
    side = None
    for i, q in enumerate(path):
        d = (path[min(i + 1, len(path) - 1)] - path[max(0, i - 1)]).normalized()
        if side is None:
            side = d.cross(Vector((0, 0, 1)))
            side = (side if side.length > 0.2 else d.cross(Vector((0, 1, 0)))).normalized()
        side = (side - d * side.dot(d)).normalized()
        up = side.cross(d)
        t = i / (len(path) - 1)
        r = r0 + (r1 - r0) * t
        ring = []
        for k in range(n):
            a = tau * k / n
            w = r * (1 + 0.22 * n3(cos(a) * 1.5 + t * 6, sin(a) * 1.5, seed) + 0.10 * sin(t * 26 + 2 * sin(a) + seed))
            v = q + side * cos(a) * w * 1.12 + up * sin(a) * w * (flat + (1 - flat) * 0.6)
            if i == len(path) - 1:
                v += d * end * n3(k * 1.7, seed) * 1.5
            ring.append(v)
        rows.append(ring)
    bm = bmesh.new()
    vs = [[bm.verts.new(v) for v in ring] for ring in rows]
    for a, b in zip(vs, vs[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    obj = new_object(bm, "Camal", mat)
    md = obj.modifiers.new("Gruix", "SOLIDIFY")
    md.thickness, md.offset = 0.004, -1
    L._apply_mods(obj)
    L._shade(obj, 75.0)
    return add(obj)


def shirt(spine, face, mat, seed=0, w=0.185, d=0.135, open_=1.1, hem=0.0, n=20):
    """Camisa o jaqueta parracada penjada de les costelles, oberta per davant."""
    from pilot_car import catmull
    path = catmull([Vector(q) for q in spine], 4)
    m = len(path) - 1
    bm, rows = bmesh.new(), []
    for i, q in enumerate(path):
        t = i / m
        up, f, s = ortho(path[min(i + 1, m)] - path[max(i - 1, 0)], face)
        k = (0.86 + 0.20 * sin(pi * min(1, t * 1.15))) * (1 if t < 0.86 else 1 - (t - 0.86) * 3.2)
        c = q + f * 0.055 * min(1, t * 1.6)
        row = []
        for j in range(n + 1):
            a = pi / 2 + open_ / 2 * (1.35 - 0.8 * t) + (tau - open_ * (1.35 - 0.8 * t)) * j / n
            g = 1 + 0.10 * n3(cos(a) * 2, sin(a) * 2, seed + t * 3) + 0.05 * sin(a * 7 + seed + t * 5)
            v = c + s * cos(a) * w * k * g + f * sin(a) * d * k * g
            if i == 0:
                v -= up * (hem + 0.10 * n3(j * 0.9, seed) + 0.05 * n3(j * 2.7, seed))
            row.append(bm.verts.new(v))
        rows.append(row)
    for a, b in zip(rows, rows[1:]):
        for j in range(n):
            bm.faces.new((a[j], a[j + 1], b[j + 1], b[j]))
    obj = new_object(bm, "Camisa", mat)
    md = obj.modifiers.new("Gruix", "SOLIDIFY")
    md.thickness, md.offset = 0.005, 0
    L._apply_mods(obj)
    L._shade(obj, 75.0)
    return add(obj)


def boot(ankle, toe, mat="MAT_FnLeather", up=(0, 0, 1), seed=0, high=0.10):
    """Bota buida: sola, puntera rodona i canya oberta."""
    ankle, toe = Vector(ankle), Vector(toe)
    f = (toe - ankle).normalized()
    u = Vector(up)
    u = (u - f * u.dot(f)).normalized()
    s = f.cross(u)
    rows = []
    for x, w, z0, z1 in ((-0.075, 0.020, -0.072, 0.00), (-0.060, 0.036, -0.078, 0.045), (-0.01, 0.040, -0.078, 0.050), (0.05, 0.038, -0.074, 0.030), (0.11, 0.047, -0.078, -0.010), (0.165, 0.046, -0.078, -0.026), (0.200, 0.030, -0.074, -0.040), (0.212, 0.012, -0.066, -0.050)):
        c, h = (z0 + z1) / 2, (z1 - z0) / 2
        rows.append([ankle + f * x + s * (w * abs(cos(tau * k / 14)) ** 0.7 * (1 if cos(tau * k / 14) > 0 else -1)) + u * (c + h * abs(sin(tau * k / 14)) ** 0.8 * (1 if sin(tau * k / 14) > 0 else -1)) for k in range(14)])
    o = loft(rows, "Sabata", mat)
    L._shade(o, 70.0)
    add(o)
    trouser([ankle - f * 0.012 + u * 0.02, ankle - f * 0.016 + u * (0.02 + high * 0.6), ankle - f * 0.02 + u * (0.03 + high)], 0.047, 0.052, mat, seed, 1.0, 0.015)
    pts = [(-0.078, -0.030), (-0.05, -0.043), (0.04, -0.036), (0.12, -0.051), (0.18, -0.046), (0.216, -0.014), (0.216, 0.014), (0.18, 0.046), (0.12, 0.051), (0.04, 0.036), (-0.05, 0.043), (-0.078, 0.030)]
    add(loft([[ankle + f * x + s * y + u * z for x, y in pts] for z in (-0.094, -0.072)], "Sola", "MAT_FnRubber"))


def rest(start, z=0.0):
    """Baixa (o puja) en bloc les peces afegides des de `start` fins que toquen a `z`."""
    bpy.context.view_layer.update()
    low = min((o.matrix_world @ v.co).z for o in P[start:] for v in o.data.vertices)
    for o in P[start:]:
        o.matrix_world = Matrix.Translation((0, 0, z - low)) @ o.matrix_world
    bpy.context.view_layer.update()


def hollow(obj):
    """Treu les tapes que el torn posa als perfils tancats (campanes, pneumàtics, cascos)."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if len(f.verts) > 8], context="FACES")
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(obj.data)
    bm.free()
    return obj


def film(x, y, rx, ry, seed, h, mat="MAT_FnStain", low=-0.004):
    """Capa seca molt fina amb la vora una mica aixecada."""
    pts = blob(rx, ry, seed, 40, 0.42)
    rows = [[(x + a, y + b, low) for a, b in pts], [(x + a, y + b, h) for a, b in pts], [(x + a * 0.965, y + b * 0.965, h * 1.7) for a, b in pts],
            [(x + a * 0.90, y + b * 0.90, h * 0.9) for a, b in pts], [(x + a * 0.45, y + b * 0.45, h * (0.9 + 0.5 * n3(a * 9, b * 9, seed))) for a, b in pts]]
    o = loft(rows, "Toll", mat)
    L._shade(o, 80.0)
    return add(o)
