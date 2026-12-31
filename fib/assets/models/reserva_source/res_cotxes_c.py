"""Cotxes de la reserva (tercera part): els estats, cremat, desballestat, tapat i bolcat."""
from math import atan2, cos, pi, radians, sin, tau

import bmesh
import bpy
from mathutils import Matrix, Vector, noise
from mathutils.bvhtree import BVHTree

import mansion_builder_lib as L
from furn_lib import P, add, bar, cushion, cyl, pipe, ring
from pilot_car import new_object
from res_cotxes import hatch_dress, hatch_spec, mouth, quad
from res_cotxes_b import FRONT_D, REAR_D, saloon_dress, saloon_spec
from res_cotxes_fit_lib import DARK, IRON, PAINT, STEEL, dent, engine, made, rounded, turn, underbody, wheel

FAMILY = "vehicles"


def burnt():
    """Berlina cremada: sense vidres ni gomes, sostre enfonsat i molles dels seients."""
    c = saloon_spec("MAT_RvCarBurnt")
    c.carve(c.side_windows([(-0.207, 0.034)], 0.24, 0.165), c.screen(0.11), c.screen(0.16, 0.02, 0.02), 0.045)
    c.groove("L", FRONT_D)
    c.groove("L", REAR_D)
    c.groove("R", REAR_D)
    i0 = len(P)
    c.panel(FRONT_D, "R", (0.80, 0.72, 0.6), radians(55))
    c.panel([(-0.62, 0.92), (0.62, 0.92), (0.56, 1.98), (-0.56, 1.98)], "T", (0, 0.92, 0.93), radians(24), "x")
    c.groove("T", [(-0.58, -2.06), (0.58, -2.06), (0.60, -1.42), (-0.60, -1.42)], r=0.05)
    mouth(c, rounded(quad(-0.62, 0.62, 0.575, 0.725), 0.06), 0.085, back="MAT_RvBurntMetal")
    for s in (-1, 1):
        for face, x, z, r in (("F", 0.515, 0.65, 0.072), ("B", 0.615, 0.70, 0.045)):
            y = c.on(face, s * x, z)[0].y
            k = 1 if face == "F" else -1
            turn([(0, -0.05), (r * 0.7, -0.045), (r, 0.0), (r * 1.1, 0.012), (r * 1.12, 0.0), (r * 1.05, -0.06), (0, -0.06)], "MAT_RvBurntMetal", (s * x, y, z), (-k * pi / 2, 0, 0), 20)
    c.lips(0.018, 0.010)
    c.bumper(True, 0.455, 0.775, "MAT_RvBurntMetal", 0.115, wrap=0.42, power=3.4)
    c.bumper(False, 0.485, 0.775, "MAT_RvBurntMetal", 0.115, wrap=0.42, power=3.4)
    engine(1.36, 0.60, 0.44)
    # Bastidors de seient amb molles.
    for x, y, w in ((-0.33, 0.06, 0.48), (0.33, 0.06, 0.48), (0, -0.70, 1.20)):
        for s in (-1, 1):
            pipe([(x + s * w / 2, y + 0.24, 0.50), (x + s * w / 2, y - 0.22, 0.46), (x + s * w / 2, y - 0.36, 1.00)], 0.010, IRON, 0.05, 6, 2)
        for yy, zz in ((0.24, 0.50), (-0.22, 0.46), (-0.36, 1.00), (-0.29, 0.74)):
            pipe([(x - w / 2, y + yy, zz), (x + w / 2, y + yy, zz)], 0.009, IRON, 0, 6, 1)
        n = max(3, int(w / 0.12))
        for i in range(n):
            for j in range(3):
                cx, cy = x - w / 2 + w * (i + 0.5) / n, y - 0.14 + 0.15 * j
                pipe([(cx + 0.028 * cos(q * tau / 5), cy + 0.028 * sin(q * tau / 5), 0.35 + 0.0115 * q) for q in range(12)], 0.0028, "MAT_FnRust", 0, 3, 1)
        for i in range(n * 2):
            xx = x - w / 2 + w * (i + 0.5) / (n * 2)
            pipe([(xx, y - 0.22, 0.47), (xx + 0.01, y - 0.27, 0.73), (xx, y - 0.36, 1.00)], 0.003, "MAT_FnRust", 0.05, 4, 1)
    ring(0.185, 0.008, (-0.36, 0.33, 0.93), IRON, (radians(62), 0, 0), 26, 6)
    bar((-0.36, 0.34, 0.925), (-0.36, 0.72, 0.72), 0.03, 0.03, IRON)
    bar((-0.70, 0.66, 0.84), (0.70, 0.66, 0.84), 0.05, 0.07, "MAT_RvBurntMetal")
    cushion((1.36, 1.90, 0.05), (0, -0.25, 0.322), "MAT_RvAsh", 0.6, r=0.02, wrinkle=0.02, n=10)
    c.finish()
    dent(P[i0:], [((0.1, -0.35, 1.50), 0.75, (0, 0, -0.14)), ((0.55, 2.0, 0.65), 0.7, (-0.05, -0.16, 0.03)), ((-0.8, -0.6, 0.65), 0.55, (0.09, 0, 0))], 0.014)
    underbody(c)
    c.wheels("cap", wide=0.078, bare=(0, 1, 2, 3))
    # Sense gomes el cotxe seu damunt les llantes.
    for o in P:
        o.location.z -= 0.105
    bpy.context.view_layer.update()
    for o in P:
        m = o.matrix_world.copy()
        inv = m.inverted()
        for v in o.data.vertices:
            p = m @ v.co
            if p.z < 0.004:
                p.z = 0.004
                v.co = inv @ p


def stripped():
    """Compacte desballestat: sobre maons, sense rodes, portes ni vidres, amb el capó obert."""
    c = hatch_spec("MAT_CarPaintBlue")
    hatch_dress(c, glass=("L0", "R0", "L1", "F"), wheels=False, left_door=False, right_door=radians(52), hood_open=radians(58), seats=("R",))
    for o in P:
        o.location.z += 0.018
    for s, y in ((-1, 0.72), (1, 0.70), (-1, -0.76), (1, -0.74)):
        x = s * 0.52
        for i in range(4):
            for k in (-1, 1):
                a = 0.06 * s * (i - 1)
                off = 0.062 * k
                loc = (x + (off if i % 2 else 0), y + (0 if i % 2 else off), 0.031 + i * 0.0625)
                cushion((0.112, 0.24, 0.060) if i % 2 else (0.24, 0.112, 0.060), loc, "MAT_RvBrickPlain", 0, (0, 0, a), 0.006, 0.0025, 4, seed=i + k)
    for s, y in ((-1, c.axles[0]), (1, c.axles[0]), (-1, c.axles[1]), (1, c.axles[1])):
        turn([(0, 0.06), (0.020, 0.06), (0.028, 0.03), (0.070, 0.022), (0.072, 0.0), (0.125, 0.0), (0.125, -0.014), (0.06, -0.02), (0.05, -0.06), (0, -0.06)], "MAT_FnRust", (s * 0.655, y, c.wr + 0.018), (0, s * pi / 2, 0), 24)
        for i in range(4):
            a = tau * i / 4 + 0.5
            cyl(0.007, 0.03, (s * 0.690, y + 0.05 * cos(a), c.wr + 0.018 + 0.05 * sin(a)), STEEL, (0, pi / 2, 0), 6)
    # Una roda que ningú no s'ha endut, recolzada al costat.
    i0 = len(P)
    wheel(0.5, 0, c.wr, 0.074, "slots", rim_mat="MAT_CarSteel")
    bpy.context.view_layer.update()
    m = Matrix.Translation((-1.22, -1.05, 0.088)) @ Matrix.Rotation(-pi / 2, 4, "Y") @ Matrix.Translation((-0.5, 0, -c.wr))
    for o in P[i0:]:
        o.matrix_world = m @ o.matrix_world


def covered():
    """Berlina tapada amb una lona lligada: se n'endevina la forma i se'n veuen les rodes."""
    c = saloon_spec(PAINT)
    shell = c.shell
    bvh = c.bvh
    n_a, n_r = 72, 26
    spine = 1.25
    prof = []
    for i in range(n_a):
        a = tau * i / n_a
        d = Vector((cos(a), sin(a), 0))
        o = Vector((0, spine * max(-1, min(1, sin(a) * 1.25)) if abs(sin(a)) > 0.02 else 0, 0))
        # Silueta de la xapa en aquesta direcció, engreixada.
        raw = [(0.0, bvh.ray_cast(o + Vector((0, 0, 4)), Vector((0, 0, -1)))[0].z + 0.02)]
        for k in range(1, 60):
            r = k * 0.03
            hit = bvh.ray_cast(o + d * r + Vector((0, 0, 4)), Vector((0, 0, -1)))[0]
            if hit is None:
                break
            raw.append((r, hit.z + 0.02))
        edge = raw[-1][0] + 0.045
        low = 0.17 + 0.035 * noise.noise(Vector((cos(a) * 2, sin(a) * 2, 1)))
        raw += [(edge, raw[-1][1] - 0.02), (edge + 0.035, 0.52), (edge + 0.055, low)]
        hull = []
        for q in raw:
            while len(hull) > 1 and (hull[-1][0] - hull[-2][0]) * (q[1] - hull[-2][1]) - (hull[-1][1] - hull[-2][1]) * (q[0] - hull[-2][0]) >= 0:
                hull.pop()
            hull.append(q)
        prof.append((o, d, raw, hull, edge, low))

    def at(line, r):
        for a, b in zip(line, line[1:]):
            if r <= b[0]:
                return a[1] + (b[1] - a[1]) * (r - a[0]) / max(1e-6, b[0] - a[0])
        return line[-1][1]
    rows = []
    for j in range(n_r + 1):
        row = []
        for i, (o, d, raw, hull, edge, low) in enumerate(prof):
            top = 17
            if j <= top:
                r = edge * j / top
                z = 0.30 * at(raw, r) + 0.70 * at(hull, r) if j < top else at(raw, r - 0.02)
                z = max(z, at(raw, r) + 0.004)
                p = o + d * r
                p.z = z + 0.013 * noise.noise(Vector((p.x * 4.5, p.y * 3, 0))) + 0.006 * noise.noise(Vector((p.x * 12, p.y * 9, 3)))
            else:
                t = (j - top) / (n_r - top)
                z0 = at(raw, edge - 0.02)
                fold = sin(i * tau * 3 / 9 + 1.7 * noise.noise(Vector((i * 0.35, 0, 0))) * 2) * 0.6 + noise.noise(Vector((i * 0.9, t, 4)))
                belly = 0.045 * sin(pi * min(1, t * 1.5)) + 0.03 * t
                p = o + d * (edge + belly + 0.055 * fold * t ** 0.8)
                p.z = z0 + (low - z0) * t
            row.append(p)
        rows.append(row)
    bpy.data.objects.remove(shell, do_unlink=True)
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in row] for row in rows[1:]]
    for a, b in zip(vs, vs[1:]):
        for i in range(n_a):
            bm.faces.new((a[i], b[i], b[(i + 1) % n_a], a[(i + 1) % n_a]))
    # El centre no és un sol punt: la carena és un segment.
    q = n_a // 4
    pairs = [(vs[0][(q - i) % n_a], vs[0][(q + i) % n_a]) for i in range(2 * q + 1)]
    for (a, b), (e, f) in zip(pairs, pairs[1:]):
        bm.faces.new([v for v in dict.fromkeys((a, b, f, e))])
    o = new_object(bm, "Lona", "MAT_RvCanvasOlive")
    sub = o.modifiers.new("Suau", "SMOOTH")
    sub.factor, sub.iterations = 0.35, 2
    sol = o.modifiers.new("Gruix", "SOLIDIFY")
    sol.thickness, sol.offset = 0.004, 1.0
    L._apply_mods(o)
    L._shade(o, 80)
    add(o)
    bm = bmesh.new()
    bm.from_mesh(o.data)
    cloth = BVHTree.FromBMesh(bm)
    bm.free()
    # Cordes per sobre, lligades sota els faldons.
    for y in (0.95, -0.30, -1.55):
        pts = []
        for k in range(41):
            a = pi * k / 40
            org = Vector((1.9 * cos(a), y + 0.02 * sin(k), 0.35 + 2.0 * sin(a)))
            hit = cloth.ray_cast(org, (Vector((0, y, 0.35)) - org).normalized())
            if hit[0]:
                pts.append(hit[0] + hit[1] * 0.004)
        pipe([(pts[0].x - 0.06, y, 0.20)] + pts + [(pts[-1].x + 0.06, y, 0.20)], 0.009, "MAT_RvRope", 0.02, 6, 1)
    for i in range(9):  # traus del voraviu
        a = i * 8
        p = rows[-1][a] + prof[a][1] * 0.006 + Vector((0, 0, 0.045))
        ring(0.014, 0.004, p, "MAT_FnBrass", (0, pi / 2, atan2(prof[a][1].y, prof[a][1].x)), 12, 5)
    c.wheels("cap", half=0.70, wide=0.078, flat=(0, 1, 2, 3))
    cushion((1.30, 3.7, 0.22), (0, 0, 0.42), DARK, 0, r=0.05, wrinkle=0, n=4)
    for x, y, s in ((-0.98, 1.5, 1), (0.99, -0.6, 2), (-1.0, -1.35, 3)):
        cushion((0.20, 0.15, 0.13), (x, y, 0.095), "MAT_RvRock", 0.2, (0, 0, s), 0.06, 0.03, 6, seed=s)


def overturned():
    """Berlina bolcada sobre el costat dret, amb el baix a la vista."""
    c = saloon_spec("MAT_CarPaintOchre")
    saloon_dress(c, glass=("F", "R0", "R1", "L1"), plate="MU·20561", rim="MAT_RvPaintCream", flat=())
    underbody(c, True)
    c.finish()
    dent(P, [((0.80, 0.3, 0.80), 0.8, (-0.07, 0, 0)), ((0.62, -0.3, 1.42), 0.8, (-0.10, 0, -0.07)), ((0.6, 2.05, 0.6), 0.6, (-0.05, -0.12, 0.04))], 0.006)
    bpy.context.view_layer.update()
    m = Matrix.Rotation(radians(97), 4, "Y") @ Matrix.Translation((0, 0, -0.7))
    for o in P:
        o.matrix_world = m @ o.matrix_world
    bpy.context.view_layer.update()
    low = sorted((o.matrix_world @ v.co).z for o in P for v in o.data.vertices)
    base = low[int(len(low) * 0.004)]
    for o in P:
        o.matrix_world = Matrix.Translation((0, 0, -base)) @ o.matrix_world
    bpy.context.view_layer.update()
    for o in P:  # el que tocaria sota terra queda esclafat
        w = o.matrix_world.copy()
        inv = w.inverted()
        for v in o.data.vertices:
            p = w @ v.co
            if p.z < 0.002:
                p.z = 0.002 + 0.10 * (0.0 if p.z > -0.02 else 0.02)
                v.co = inv @ p


ASSETS = {
    "RV_CarBurnt": (made(burnt), "Berlina cremada fins a la xapa, sense gomes ni vidres", "terra", ["carrer", "ruïna", "cotxe", "barricada"]),
    "RV_CarStripped": (made(stripped), "Compacte desballestat sobre maons, sense rodes ni porta", "terra", ["desballestament", "poble", "cotxe", "garatge"]),
    "RV_CarCovered": (made(covered), "Cotxe tapat amb una lona lligada amb cordes", "terra", ["garatge", "pati", "cotxe", "mansió"]),
    "RV_CarOverturned": (made(overturned), "Berlina bolcada de costat amb el baix a la vista", "terra", ["carretera", "ruïna", "cotxe", "barricada"]),
}
