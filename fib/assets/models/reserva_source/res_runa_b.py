"""Runa (segona part): terres aixecats, vidres, fusteria arrencada, instal·lacions i ornaments caiguts."""
import random
from math import cos, pi, sin, tau

import bmesh
import bpy
from mathutils import Matrix, Vector

import mansion_builder_lib as L
from furn_lib import P, add, ball, bar, box, cyl, group, knob, pipe, ring, turn
from pilot_car import loft, new_object
from res_runa_lib import (BRICK, CONC, DARK, DUST, GYPSUM, PINE, PLASTER, RUST, _bisect, blob, chunk, dome, ground, hollow, jag, n3, plank, plate, rebar,
                          rebars, rest, shard, strew, terrain, timber)

FAMILY = "runa"
ZONE = ["ruïna", "carrer", "interior", "enderroc"]
GLASS = "MAT_FnGlassDirty"


def _sector(q0, q1, r0, r1, seed, mid=3):
    """Placa de terra en forma de sector, amb els costats esquerdats."""
    pts = [(cos(q0 + (q1 - q0) * i / mid) * r0, sin(q0 + (q1 - q0) * i / mid) * r0) for i in range(mid + 1)] if r0 > 0.06 else [(0.03 * cos((q0 + q1) / 2), 0.03 * sin((q0 + q1) / 2))]
    pts += [(cos(q1 + (q0 - q1) * i / mid) * r1, sin(q1 + (q0 - q1) * i / mid) * r1) for i in range(mid + 1)]
    return jag(pts, None, 0.09, 0.022, seed)


def _heave(mat, under, r_in, r_out, lift, seed, t, base, n_in=6, n_out=9, paint=None):
    rng = random.Random(seed)
    fn = dome(r_out * 0.70, r_out * 0.70, lift * 0.42, seed, 0.25)
    terrain(fn, -r_out, r_out, -r_out, r_out, 22, 22, base)
    for n, a, b, k in ((n_in, 0.0, r_in, 1.0), (n_out, r_in, r_out, 0.35)):
        for i in range(n):
            q0, q1 = tau * i / n + 0.12 * (i % 2), tau * (i + 1) / n + 0.12 * ((i + 1) % 2 if i + 1 < n else 0)
            qm = (q0 + q1) / 2
            up = rng.uniform(0.35, 1.0) * k
            out = Vector((cos(qm), sin(qm)))
            outer = k < 1.0
            if outer:
                b = r_out * rng.uniform(0.74, 1.16)
            # Cada placa s'aixeca per la banda de dins i gira sobre la de fora
            piv = out * b
            tilt = up * lift / max(0.05, (b - a))
            with group((piv.x, piv.y, (0.004 - t if outer else 0.022) + 0.0015 * i), (0, 0, 0)):
                m = Matrix.Rotation(min(0.75, tilt), 4, Vector((-out.y, out.x, 0)) * 1.0)
                start = len(P)
                pts = [(x - piv.x, y - piv.y) for x, y in ((q.x, q.y) for q in _sector(q0, q1, a, b, seed * 10 + i + int(100 * k)))]
                plate(pts, t, mat, i + seed, 0.012, 0.012)
                if under:
                    with group((0, 0, -t * 0.98)):
                        c = Vector((sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts)))
                        plate([(c.x + (p[0] - c.x) * 0.93, c.y + (p[1] - c.y) * 0.93) for p in pts], t, under, i + seed + 50, 0.02, 0.012)
                bpy.context.view_layer.update()
                for o in P[start:]:
                    o.matrix_world = m @ o.matrix_world


def floor_heave():
    """Terra de rajola esquerdat amb les lloses del mig aixecades."""
    _heave("MAT_FnTerrazzo", CONC, 0.48, 1.05, 0.24, 3, 0.035, DUST)
    strew(dome(0.5, 0.5, 0.12, 3), 0.55, 0.55, 26, 3, (CONC, "MAT_FnTerrazzo", CONC), 0.02, 0.10, 0.4)
    strew(lambda x, y: 0.0, 1.2, 1.2, 22, 4, (CONC, "MAT_FnTerrazzo"), 0.015, 0.05, 0.4)
    ground()


def glass_shards():
    rng = random.Random(4)
    for i in range(74):
        q, r = rng.uniform(0, tau), rng.random() ** 0.75
        k = rng.uniform(0.012, 0.075) * (1.25 - 0.6 * r)
        shard((cos(q) * r * 0.62, sin(q) * r * 0.44, 0.001 + 0.0006 * i), k, GLASS if i % 3 else "MAT_RvGlassPane", i, (rng.uniform(-0.12, 0.12), rng.uniform(-0.12, 0.12), 0))
    for i, (x, y, k, tilt, yaw) in enumerate(((-0.12, 0.05, 0.17, 0.35, 0.4), (0.16, -0.08, 0.14, 0.5, 2.0), (0.05, 0.20, 0.12, 0.28, 4.0))):
        shard((x, y, 0.045), k, GLASS, 90 + i, (tilt, 0.12, yaw), 0.005)
    # Restes del llistó i de la massilla
    plank((-0.42, -0.16, 0.014), (0.05, -0.26, 0.016), 0.022, 0.018, "MAT_RvWoodWhite", 2)
    plank((0.24, 0.22, 0.014), (0.50, 0.02, 0.02), 0.022, 0.018, "MAT_RvWoodWhite", 5)
    ground()


def _sash(w, h, mat, seed, glass=True):
    """Fulla de finestra amb travesser; vidre trencat clavat a les ranures. Pla XZ, base a z = 0."""
    s, d = 0.052, 0.034
    for x in (-w / 2 + s / 2, w / 2 - s / 2):
        box((s, d, h), (x, 0, h / 2), mat, 0.004)
    for z in (s / 2, h * 0.52, h - s / 2):
        box((w - 2 * s + 0.004, d - 0.004, s if z != h * 0.52 else 0.028), (0, 0, z), mat, 0.004)
    if glass:
        for k, (z0, z1) in enumerate(((s, h * 0.52 - 0.012), (h * 0.52 + 0.012, h - s))):
            a, b = -w / 2 + s - 0.004, w / 2 - s + 0.004
            tri = [(a, z0 - 0.003), (b, z0 - 0.003), (b, z0 + (z1 - z0) * 0.45), (b * 0.45, z0 + (z1 - z0) * 0.20), (0, z0 + (z1 - z0) * 0.50), (a * 0.55, z0 + (z1 - z0) * 0.12), (a, z0 + (z1 - z0) * (0.95 if k else 0.6))]
            if k:
                tri = [(-x, z) for x, z in tri][::-1]
            add(loft([[(x, y, z) for x, z in tri] for y in (-0.002, 0.002)], "Vidre", GLASS))


def window_torn():
    """Finestra de fusta arrencada de cop: bastiment tombat, una fulla a dins i l'altra desencaixada."""
    W = "MAT_RvWoodWhite"
    first = len(P)
    with group((0.0, -0.42, 0.075), (-pi / 2 + 0.05, 0.05, 0.12)):
        w, h = 1.10, 1.28
        for x in (-w / 2, w / 2):
            box((0.07, 0.075, h), (x, 0, h / 2), W, 0.004)
        box((w - 0.066, 0.071, 0.07), (0, 0, h - 0.036), W, 0.004)
        box((w + 0.12, 0.13, 0.045), (0, -0.02, 0.0), W, 0.006)
        with group((-w / 4 + 0.012, 0.004, 0.030)):
            _sash(w / 2 - 0.055, h - 0.105, W, 1)
        with group((w / 2 - 0.045, -0.02, 0.03), (0, 0, 0.62)):
            with group((-w / 4 + 0.03, 0, 0), (0, 0.06, 0)):
                _sash(w / 2 - 0.055, h - 0.105, W, 2)
        for z in (0.25, 1.0):
            for x in (-w / 2 + 0.036, w / 2 - 0.036):
                cyl(0.008, 0.07, (x, -0.042, z), RUST, segs=8)
        # Grapes amb guix que l'aguantaven al mur
        for x, z in ((-w / 2 - 0.05, 0.3), (-w / 2 - 0.05, 0.95), (w / 2 + 0.05, 0.6)):
            chunk((0.09, 0.08, 0.13), (x, 0.005, z), GYPSUM, int(z * 10), (0.1, 0.2, 0.1), 4)
    rest(first)
    rng = random.Random(3)
    for i in range(26):
        q, r = rng.uniform(0, tau), rng.random() ** 0.6
        shard((cos(q) * 0.75 * r, 0.1 + sin(q) * 0.75 * r, 0.001 + 0.0007 * i), rng.uniform(0.015, 0.07), GLASS, i)
    strew(lambda x, y: 0.0, 0.85, 0.8, 22, 9, (GYPSUM, BRICK, PLASTER), 0.02, 0.09, bricks=False)
    ground()


def door_fallen():
    """Porta de plafons tombada, amb un muntant i el tapajunts encara enganxats a la frontissa."""
    M, T = "MAT_RvWoodGreen", "MAT_RvWoodGreen"
    w, h = 0.82, 2.03
    first = len(P)
    with group((0.0, -h / 2, 0.085), (-pi / 2 + 0.045, 0.035, 0.0)):
        for x in (-w / 2 + 0.055, w / 2 - 0.055):
            box((0.11, 0.040, h), (x, 0, h / 2), M, 0.004)
        for z, k in ((0.11, 0.22), (0.95, 0.16), (h - 0.06, 0.12)):
            box((w - 0.212, 0.037, k), (0, 0, z), M, 0.004)
        for x, z0, z1 in ((0, 0.22, 0.87), (0, 1.03, h - 0.12)):
            if z0 < 1:
                box((w - 0.215, 0.016, z1 - z0 + 0.02), (x, 0, (z0 + z1) / 2), T, 0.002)
                box((w - 0.32, 0.028, z1 - z0 - 0.10), (x, 0, (z0 + z1) / 2), T, 0.010)
            else:
                # Plafó superior esbotzat: queden els costats estellats
                for s in (-1, 1):
                    a, b = s * (w / 2 - 0.105), s * 0.08
                    pts = [(a, z0 - 0.01), (a, z1 + 0.01), (b * 1.6, z1 + 0.01), (b * 0.6, z1 - 0.18), (b * 1.8, z0 + 0.45), (b * 0.9, z0 + 0.30), (b * 2.0, z0 + 0.10), (b * 0.5, z0 - 0.01)]
                    pts = pts if s < 0 else pts[::-1]
                    add(loft([[(x_, y, z) for x_, z in pts] for y in (-0.008, 0.008)], "Plafo", T))
        for y, sgn in ((-0.020, 1), (0.020, -1)):
            with group((0, 0, 0), (0, 0, 0 if sgn > 0 else pi)):
                box((0.045, 0.006, 0.20), (sgn * (w / 2 - 0.055), -0.021, 0.98), "MAT_FnBrass", 0.002)
                knob(sgn * (w / 2 - 0.055), -0.024, 1.02, 0.026, "MAT_FnBrass")
        for z in (0.25, 1.0, 1.75):
            cyl(0.008, 0.10, (-w / 2 - 0.004, -0.016, z), RUST, segs=8)
            box((0.030, 0.003, 0.095), (-w / 2 - 0.018, -0.019, z), RUST, 0.0)
        # Muntant del marc arrencat, amb guix
        with group((-w / 2 - 0.045, 0.0, 0.55), (0, 0.05, 0)):
            timber((0, 0.01, 0.0), (0, 0.01, 1.52), 0.055, 0.085, "MAT_RvWoodWhite", 3, 0.07)
            chunk((0.07, 0.10, 0.20), (-0.05, 0.02, 0.35), GYPSUM, 3, (0, 0.1, 0.1), 4)
            chunk((0.06, 0.09, 0.15), (-0.05, 0.02, 1.12), GYPSUM, 5, (0, -0.1, 0.2), 4)
    rest(first, -0.006)
    for i, (a, b) in enumerate((((0.12, 0.30, 0.012), (0.52, 0.62, 0.02)), ((-0.62, 0.85, 0.012), (-0.35, 0.45, 0.015)), ((0.55, -0.4, 0.012), (0.62, 0.02, 0.012)))):
        plank(a, b, 0.05, 0.014, T, i + 3)
    strew(lambda x, y: 0.0, 0.7, 1.1, 24, 19, (GYPSUM, BRICK, PLASTER), 0.02, 0.10, bricks=False)
    ground()


def stairs():
    """Tram d'escala de formigó partit: tres graons drets i el tram de dalt ensorrat a sobre."""
    w, tread, rise = 1.15, 0.28, 0.175

    def flight(n, seed, loc, rot, cut=0.0):
        rng = random.Random(seed)
        prof = [(0, 0)]
        for i in range(n):
            prof += [(i * tread, (i + 1) * rise), ((i + 1) * tread, (i + 1) * rise)]
        prof += [(n * tread + 0.03, n * rise - 0.14), (n * tread * 0.55, n * rise * 0.55 - 0.20), (0.20, -0.06)]
        xs = [-w / 2, -w / 2 + 0.04, 0, w / 2 - 0.05, w / 2]
        with group(loc, rot):
            rows = []
            for k, x in enumerate(xs):
                ragged = 1 if k in (0, 4) else 0
                rows.append([(x + ragged * 0.05 * n3(i * 1.7, seed), y + (rng.uniform(-0.07, 0.07) if i >= len(prof) - 4 and i < len(prof) - 1 else rng.uniform(-0.008, 0.008)), z + rng.uniform(-0.006, 0.006)) for i, (y, z) in enumerate(prof)])
            o = loft(rows, "Tram", CONC)
            L._shade(o, 28.0)
            add(o)
            for i in range(n):
                plate_pts = [(-w / 2 + 0.03, i * tread - 0.022), (w / 2 - 0.05 - 0.25 * (i == seed % n), i * tread - 0.022), (w / 2 - 0.05, (i + 1) * tread - 0.015), (-w / 2 + 0.03, (i + 1) * tread - 0.015)]
                with group((0, 0, (i + 1) * rise - 0.004)):
                    plate(jag(plate_pts, (False, i == seed % n, False, False), 0.05, 0.02, i), 0.030, "MAT_FnTerrazzo", i, 0.003)
            rebars((-w / 2 + 0.12, n * tread, n * rise - 0.09), (w / 2 - 0.12, n * tread, n * rise - 0.09), 6, (0, 0.26, 0.10), 0.0075, seed + 2)
    flight(3, 4, (-0.05, -1.15, 0.0), (0, 0, 0))
    fn = dome(0.95, 0.85, 0.48, 7, 0.3, cy=0.45)
    terrain(fn, -1.1, 1.1, -0.55, 1.40, 24, 22, DUST)
    flight(4, 9, (0.10, 0.02, 0.36), (-0.62, 0.16, -0.22))
    strew(fn, 0.95, 0.85, 62, 24, kmax=0.28, cy=0.45, region=lambda x, y: y > 0.75 or abs(x) > 0.55 or y < -0.1)
    strew(lambda x, y: 0.0, 1.15, 1.3, 20, 25, kmin=0.02, kmax=0.09, region=lambda x, y: abs(x) > 0.66)
    # Barana de ferro doblegada
    I = "MAT_FnIron"
    pipe([(-0.56, -1.02, 0.17), (-0.56, -1.02, 1.05), (-0.58, -0.45, 1.36), (-0.80, 0.10, 1.10), (-1.05, 0.55, 0.45), (-1.12, 0.80, 0.03)], 0.016, I, 0.12, 8, 4)
    for t, (x, y, z0) in enumerate(((-0.56, -0.80, 0.18), (-0.565, -0.52, 0.355), (-0.57, -0.24, 0.53))):
        pipe([(x, y, z0), (x - 0.01, y + 0.01, 0.75 + 0.1 * t), (x - 0.01 - 0.03 * t, y + 0.015, (1.17, 1.31, 1.265)[t])], 0.008, I, 0.05, 6, 2)
    ground()


def asphalt():
    """Runa d'asfalt: crostes amb la grava a sota i un tros de línia blanca."""
    fn = dome(0.85, 0.65, 0.26, 21, 0.3)
    terrain(fn, -1.05, 1.05, -0.85, 0.85, 22, 18, DUST)
    rng = random.Random(2)
    spots = ((-0.35, -0.10, 0.17, 0.42, 0.34, 0.45, 0.10), (0.30, 0.10, 0.20, 0.46, 0.34, -0.32, 0.35), (0.05, -0.42, 0.10, 0.36, 0.28, 0.42, -0.10), (-0.55, 0.32, 0.09, 0.32, 0.26, -0.25, -0.30),
             (0.72, -0.30, 0.05, 0.28, 0.24, 0.18, 0.28), (0.02, 0.12, 0.33, 0.36, 0.26, 0.22, -0.35), (0.45, 0.55, 0.05, 0.28, 0.22, -0.30, 0.10), (-0.85, -0.25, 0.03, 0.24, 0.20, 0.10, -0.2))
    for i, (x, y, z, rx, ry, a, b) in enumerate(spots):
        with group((x, y, z), (a, b, rng.uniform(0, tau))):
            pts = jag(blob(rx, ry, i + 2, 9, 0.25), None, 0.07, 0.022, i)
            plate(pts, 0.055, "MAT_RvAsphalt", i, 0.02, 0.012)
            with group((0, 0, -0.050)):
                plate([(p.x * 0.90, p.y * 0.90) for p in pts], 0.056, "MAT_RvRock", i + 30, 0.03, 0.012)
            if i in (1, 5):
                with group((0, 0, 0.0535)):
                    plate(jag([(-0.055, -ry * 0.62), (0.055, -ry * 0.62), (0.055, ry * 0.62), (-0.055, ry * 0.62)], None, 0.03, 0.008, i), 0.005, "MAT_RvPaintWhite", i, 0.001, 0.012)
    strew(fn, 1.0, 0.80, 58, 26, ("MAT_RvAsphalt", "MAT_RvAsphalt", DUST), 0.025, 0.16, 0.55)
    ground()


def crater():
    """Cràter: anell de terra i plaques d'asfalt aixecades al voltant d'un fons cremat."""
    def fn(x, y):
        r = (x * x + y * y) ** 0.5 * (1 + 0.14 * n3(x * 0.9, y * 0.9, 4))
        rim = 0.42 * max(0, 1 - abs((r - 1.15) / 0.62)) ** 1.1
        return rim + min(0.012, (1.78 - r) * 0.10) + 0.05 * n3(x * 4, y * 4, 5) * min(1, max(0, 1.72 - r) * 3) + (0.03 if r < 0.7 else 0)
    terrain(fn, -2.0, 2.0, -2.0, 2.0, 40, 40, "MAT_FnSoil")
    with group((0, 0, 0)):
        inner = lambda x, y: fn(x, y) + 0.010 - 0.20 * max(0, (x * x + y * y) ** 0.5 + 0.12 * n3(x * 2.5, y * 2.5, 9) - 0.62)
        terrain(lambda x, y: inner(x, y) if (x * x + y * y) ** 0.5 < 0.95 else -1, -1.0, 1.0, -1.0, 1.0, 24, 24, "MAT_RvAsh", 0.0)
    rng = random.Random(9)
    n = 11
    for i in range(n):
        q = tau * i / n + rng.uniform(-0.12, 0.12)
        r = 1.42 + rng.uniform(-0.08, 0.14)
        with group((cos(q) * r, sin(q) * r, 0.22 + rng.uniform(-0.05, 0.06)), (0, 0, q)):
            with group((0, 0, 0), (rng.uniform(-0.15, 0.15), rng.uniform(0.35, 0.80), 0)):
                pts = jag(blob(rng.uniform(0.26, 0.36), rng.uniform(0.26, 0.40), i, 8, 0.25), None, 0.08, 0.03, i)
                plate(pts, 0.06, "MAT_RvAsphalt", i, 0.02, 0.012)
                with group((0, 0, -0.055)):
                    plate([(p.x * 0.9, p.y * 0.9) for p in pts], 0.06, DUST, i + 20, 0.03, 0.012)
    strew(fn, 1.75, 1.75, 90, 31, (DUST, "MAT_RvAsphalt", CONC, "MAT_FnSoil"), 0.03, 0.22, region=lambda x, y: (x * x + y * y) ** 0.5 > 0.6)
    pipe([(-0.95, 0.35, 0.20), (-0.55, 0.22, 0.17), (-0.32, 0.10, 0.27)], 0.055, "MAT_RvCastIron", 0.10, 12, 3)
    ground()


def pipe_burst():
    """Canonada de fosa rebentada pel gel: llavis oberts i abraçadores rovellades."""
    I, r, y0 = "MAT_RvCastIron", 0.055, -0.115
    n = 16

    def tube(x0, x1, rough0=0, rough1=0):
        rows = []
        for j, (t, k) in enumerate(((0, 0.86), (0, 1), (0.5, 1), (1, 1), (1, 0.86))):
            ro = rough0 if t == 0 else rough1 if t == 1 else 0
            rows.append([(x0 + (x1 - x0) * t + ro * n3(i * 0.9, j // 3 + 2), y0 + cos(tau * i / n) * r * k, sin(tau * i / n) * r * k) for i in range(n)])
        bm = bmesh.new()
        vs = [[bm.verts.new(q) for q in row] for row in rows]
        for a, b in zip(vs, vs[1:]):
            for i in range(n):
                bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
        for i in range(n):
            bm.faces.new((vs[-1][i], vs[-1][(i + 1) % n], vs[0][(i + 1) % n], vs[0][i]))
        o = new_object(bm, "Tub", I)
        L._shade(o, 45.0)
        add(o)
    tube(-0.90, -0.20, 0, 0.05)
    tube(0.22, 0.90, 0.05, 0)
    # Tires de paret del tub, badades cap enfora
    for i in range(7):
        q = tau * i / 7 + 0.3
        half = pi / 7 * 0.92
        out = 0.022 + 0.075 * max(0, 0.45 - 0.55 * sin(q) * 0.2 - 0.6 * cos(q))
        rows = []
        whole = i in (0, 6)
        for j in range(9):
            t = j / 8
            x = -0.21 + (0.44 if whole else (0.17 + 0.05 * sin(i * 2.1))) * t
            bulge = out * (sin(pi * t) if whole else t ** 1.5 * 1.6)
            w = half * ((1 - 0.25 * sin(pi * t)) if whole else (1 - 0.88 * t ** 1.4))
            row = []
            for rr, s in ((r, -1), (r, 0), (r, 1), (r - 0.007, 1), (r - 0.007, 0), (r - 0.007, -1)):
                a = q + s * w
                row.append((x, y0 + cos(a) * rr + cos(q) * bulge, sin(a) * rr + sin(q) * bulge))
            rows.append(row)
        o = loft(rows, "Llavi", I)
        L._shade(o, 45.0)
        add(o)
        if not whole and i % 2:
            rows = [[(0.44 - a, b, c) for a, b, c in [(p[0] + 0.21 - 0.01 + 0.012, p[1], p[2]) for p in row]] for row in rows]
            rows = [[(x - 0.20, y, z) for x, y, z in row] for row in rows]
            o = loft(rows, "Llavi", I)
            L._shade(o, 45.0)
            add(o)
    for x in (-0.90, 0.90):
        s = 1 if x > 0 else -1
        turn([(r * 0.9, 0), (r * 1.42, 0), (r * 1.42, 0.030), (r * 1.18, 0.040), (r * 1.10, 0.075), (r * 0.9, 0.075)], I, (x + 0.002 * s, y0, 0), (0, -s * pi / 2, 0), 18)
    for x in (-0.62, 0.62):
        ring(r + 0.004, 0.006, (x, y0, 0), RUST, (0, pi / 2, 0), 18, 6)
        box((0.030, 0.062, 0.014), (x, -0.030, 0), RUST, 0.002)
        box((0.055, 0.008, 0.09), (x, -0.004, 0), RUST, 0.002)


def cables():
    """Manat de cables que surt d'un forat del sostre, amb tub corrugat, caixa i portalàmpades."""
    rng = random.Random(7)
    pts = jag(blob(0.27, 0.22, 3, 14, 0.3), None, 0.05, 0.02, 3)
    with group((0, 0, -0.020)):
        plate(pts, 0.021, PLASTER, 3, 0.02)
    with group((0, 0, -0.024)):
        plate([(p.x * 0.66, p.y * 0.66) for p in pts], 0.010, "MAT_FnShadow", 5, 0.004)
    mats = ("MAT_FnRubber", "MAT_RvPlasticGrey", "MAT_FnRubber", "MAT_FnRed", "MAT_RvPlasticBlack", "MAT_RvPlasticWhite")
    for i in range(12):
        q = tau * i / 12
        x, y = cos(q) * 0.085, sin(q) * 0.065
        d = rng.uniform(0.45, 1.35)
        s = rng.uniform(0.6, 2.2)
        end = (x * s * 2.4 + rng.uniform(-0.10, 0.10), y * s * 2.4 + rng.uniform(-0.08, 0.08))
        r = rng.choice((0.0035, 0.0045, 0.006))
        path = [(x, y, -0.018), (x * 1.1, y * 1.1, -0.16), (x * 0.5 + end[0] * 0.4, y * 0.5 + end[1] * 0.4, -d * 0.45), (end[0], end[1], -d * 0.85), (end[0] * 1.25, end[1] * 1.2, -d)]
        if i % 4 == 0:
            path += [(end[0] * 1.6, end[1] * 1.5, -d * 0.93)]
        pipe(path, r, mats[i % 6], 0.14, 6, 4)
        a, b = Vector(path[-2]), Vector(path[-1])
        dr = (b - a).normalized()
        for k in range(2):
            pipe([b - dr * 0.004, b + dr * 0.018, b + dr * 0.034 + Vector((0.008 * (k * 2 - 1), 0.004, 0))], 0.0014, "MAT_FnCopper", 0.01, 5, 1)
    # Dos cables que fan garlanda i tornen al sostre
    pipe([(0.05, 0.03, -0.018), (0.10, 0.02, -0.30), (0.30, -0.04, -0.52), (0.48, -0.05, -0.25), (0.52, -0.05, -0.002)], 0.006, "MAT_FnRubber", 0.18, 6, 5)
    # Tub corrugat amb caixa de derivació despresa
    path = [(-0.05, -0.04, -0.018), (-0.10, -0.07, -0.28), (-0.22, -0.12, -0.50), (-0.24, -0.13, -0.60)]
    pipe(path, 0.011, "MAT_RvPlasticGrey", 0.12, 8, 5)
    with group((-0.245, -0.135, -0.655), (0.25, 0.30, 0.4)):
        box((0.11, 0.045, 0.11), (0, 0, 0), "MAT_FnBakelite", 0.008)
        cyl(0.043, 0.006, (0, -0.024, 0), "MAT_RvPlasticGrey", (pi / 2, 0, 0), 18)
        with group((0.055, -0.03, -0.05), (0.3, 0.9, 0.2)):
            cyl(0.045, 0.005, (0, 0, 0), "MAT_FnBakelite", (pi / 2, 0, 0), 18)
    # Portalàmpades amb la bombeta trencada
    pipe([(0.0, 0.05, -0.018), (-0.01, 0.06, -0.5), (0.0, 0.07, -0.98)], 0.0045, "MAT_FnRubber", 0.1, 6, 4)
    turn([(0, 0.0), (0.012, 0.0), (0.016, -0.012), (0.019, -0.045), (0.016, -0.050), (0, -0.050)], "MAT_FnBakelite", (0.0, 0.07, -0.975), segs=14)
    turn([(0, 0), (0.0135, 0), (0.0135, -0.022), (0.010, -0.026), (0, -0.026)], "MAT_FnBrass", (0.0, 0.07, -1.024), segs=12)
    for i in range(4):
        q = tau * i / 4
        shard((0.0 + cos(q) * 0.013, 0.07 + sin(q) * 0.013, -1.062), 0.016, GLASS, i, (pi / 2, 0, q + pi / 2), 0.0012)


def lamp_fallen():
    """Llum déco estavellat: corona de llautó escalonada, tulipes de vidre i la cadena recargolada."""
    B_ = "MAT_FnBrass"
    first = len(P)
    with group((0.0, 0.0, 0.135), (0.27, 0.0, 0.3)):
        turn([(0.0, -0.09), (0.05, -0.085), (0.11, -0.05), (0.13, -0.02), (0.125, 0.0), (0.20, 0.005), (0.205, 0.03), (0.13, 0.035), (0.12, 0.06), (0.07, 0.065), (0.065, 0.12), (0.03, 0.13), (0.022, 0.30), (0, 0.30)], B_, segs=32)
        ring(0.345, 0.010, (0, 0, 0.018), B_, a=36, b=8)
        ring(0.345, 0.006, (0, 0, 0.055), B_, a=36, b=6)
        for i in range(8):
            q = tau * i / 8
            bent = 0.05 if i in (5, 6) else 0.0
            with group((0, 0, 0), (0, 0, q)):
                bar((0.19, 0, 0.018), (0.345, 0, 0.018), 0.018, 0.010, B_)
                bar((0.345, 0, 0.012), (0.345, 0, 0.060), 0.014, 0.010, B_)
                if i in (4, 5):
                    # Braç buit: només el portalàmpades
                    cyl(0.016, 0.040, (0.385, 0, 0.030 - bent * 0.2), "MAT_FnBakelite", segs=12)
                    bar((0.34, 0, 0.018), (0.38, 0, 0.018), 0.016, 0.008, B_)
                else:
                    with group((0.395, 0, 0.020), (0, 0.12, 0)):
                        turn([(0.0, -0.006), (0.026, -0.006), (0.030, 0.004), (0, 0.006)], B_, segs=16)
                        turn([(0.024, 0.004), (0.040, 0.030), (0.048, 0.075), (0.058, 0.115), (0.055, 0.115), (0.045, 0.076), (0.037, 0.032), (0.020, 0.006)], "MAT_RvGlassMilk", segs=16, smooth=2)
    rest(first)
    # Cadena: baules alternes des de la tija fins a terra
    from pilot_car import catmull
    path = catmull([Vector(q) for q in ((-0.065, -0.08, 0.42), (-0.16, -0.14, 0.38), (-0.34, -0.16, 0.13), (-0.44, -0.05, 0.012), (-0.34, 0.12, 0.012), (-0.50, 0.22, 0.012), (-0.64, 0.08, 0.012))], 7)
    d, i, last = 0.0, 0, path[0]
    for q in path[1:]:
        while (q - last).length > 0.030:
            nxt = last + (q - last).normalized() * 0.030
            dr = (nxt - last).normalized()
            from mathutils import Euler
            o = L.torus(0.013, 0.0032, (0, 0, 0), (0, 0, 0), mat_name=B_, major_seg=8, minor_seg=4)
            rot = dr.to_track_quat("X", "Z").to_matrix().to_4x4() @ Matrix.Rotation(pi / 2 * (i % 2) + 0.35, 4, "X") @ Matrix.Diagonal((1.5, 0.85, 1, 1))
            o.matrix_world = Matrix.Translation(nxt) @ rot
            add(o)
            last, i = nxt, i + 1
    with group((-0.70, 0.02, 0.035), (0.9, 0.3, 0)):
        turn([(0, 0), (0.060, 0), (0.062, 0.008), (0.045, 0.020), (0.020, 0.032), (0.012, 0.045), (0, 0.045)], B_, segs=20)
    rng = random.Random(8)
    for i in range(34):
        q, r = rng.uniform(0, tau), 0.18 + 0.50 * rng.random()
        shard((cos(q) * r, sin(q) * r, 0.001 + 0.0008 * i), rng.uniform(0.010, 0.042), "MAT_RvGlassMilk", i)
    strew(lambda x, y: 0.0, 0.6, 0.5, 16, 7, (PLASTER, GYPSUM), 0.02, 0.08)
    ground()


def plaster_dust():
    """Polsim de guix amb crostes d'arrebossat, per embrutar el terra sota una esquerda."""
    fn = lambda x, y: 0.030 * max(0, 1 - ((x / 0.85) ** 2 + (y / 0.60) ** 2) ** 0.5 * (1 + 0.45 * n3(x * 2.2, y * 2.2, 6))) ** 0.8 + 0.006 * n3(x * 8, y * 8, 2) - 0.0125
    terrain(fn, -1.0, 1.0, -0.75, 0.75, 34, 26, GYPSUM)
    rng = random.Random(4)
    for i in range(24):
        q, r = rng.uniform(0, tau), rng.random() ** 0.7
        x, y = cos(q) * 0.80 * r, sin(q) * 0.55 * r
        k = rng.uniform(0.03, 0.14) * (1.2 - 0.6 * r)
        with group((x, y, max(0.0, fn(x, y)) + 0.003), (rng.uniform(-0.16, 0.16), rng.uniform(-0.16, 0.16), rng.uniform(0, tau))):
            plate(jag(blob(k, k * 0.75, i, 7), None, 0.035, 0.010, i), 0.012, (PLASTER, "MAT_RvPaintMint", PLASTER)[i % 3], i, 0.006)
    strew(fn, 0.9, 0.62, 70, 8, (GYPSUM, PLASTER), 0.012, 0.055, 0.6)
    ground()


def cornice():
    """Cornisa déco caiguda en tres trossos, amb motllures, dentellons i ventall daurat."""
    prof = [(0, 0), (0.05, 0), (0.06, 0.03), (0.10, 0.04), (0.10, 0.075), (0.15, 0.09), (0.19, 0.13), (0.21, 0.17), (0.27, 0.175), (0.27, 0.215), (0.31, 0.22), (0.31, 0.27), (0, 0.27)]

    def piece(w, seed, sun):
        rows = []
        xs = [-w / 2, -w / 2 + 0.05, -w * 0.2, w * 0.2, w / 2 - 0.05, w / 2]
        for k, x in enumerate(xs):
            e = 1 if k in (0, 5) else 0
            s = 0.88 if e else 1
            rows.append([(x + (0.10 * n3(a * 9, b * 9, seed + k) if k in (0, 1, 4, 5) else 0), -a * s, 0.13 + (b - 0.13) * s) for a, b in prof])
        o = loft(rows, "Cornisa", PLASTER)
        L._shade(o, 28.0)
        add(o)
        m = int(w / 0.10)
        rng = random.Random(seed)
        for i in range(1, m):
            if rng.random() < 0.85:
                box((0.048, 0.046, 0.040), (-w / 2 + w * i / m, -0.228, 0.155), PLASTER, 0.004)
        for a, b in ((0.106, 0.0575), (0.276, 0.195)):
            box((w * 0.86, 0.012, 0.012), (0, -a + 0.003, b), "MAT_FnGilt", 0.003)
        if sun:
            with group((0, -0.155, 0.11), (0.85, 0, 0)):
                for i in range(7):
                    q = pi * (i + 0.5) / 7
                    k = 0.13 if i % 2 else 0.10
                    bar((cos(q) * 0.035, -0.012, sin(q) * 0.035), (cos(q) * k, -0.012, sin(q) * k), 0.016, 0.016, "MAT_FnGilt", 0.004)
                cyl(0.034, 0.024, (0, -0.008, 0), "MAT_FnGilt", (pi / 2, 0, 0), 16, 0.004)
    for loc, rot, w, seed, sun in (((-0.35, -0.05, 0), (-1.18, 0.04, 0.16), 1.25, 3, True), ((0.74, -0.28, 0), (-1.62, 0.10, -0.55), 0.70, 5, False), ((0.45, 0.38, 0), (-0.75, 0.25, 0.9), 0.38, 8, False)):
        first = len(P)
        with group(loc, rot):
            piece(w, seed, sun)
        rest(first, -0.004)
    fn = dome(1.0, 0.45, 0.07, 9, 0.4)
    terrain(fn, -1.15, 1.15, -0.6, 0.6, 22, 12, GYPSUM)
    strew(fn, 1.10, 0.58, 52, 37, (PLASTER, GYPSUM, PLASTER), 0.02, 0.15)
    ground()


def _goddess():
    """Figura drapada d'una sola pell: volums tancats fosos amb vòxels."""
    first = len(P)
    M = "MAT_FnMarble"
    rows = []
    n = 56
    for z, rx, ry, cy in ((0.0, 0.235, 0.20, 0.0), (0.02, 0.24, 0.205, 0.0), (0.20, 0.205, 0.175, 0.0), (0.42, 0.185, 0.155, -0.005), (0.62, 0.182, 0.140, 0.0), (0.72, 0.160, 0.122, 0.0), (0.80, 0.132, 0.102, 0.0),
                          (0.92, 0.140, 0.106, -0.005), (1.05, 0.160, 0.118, -0.008), (1.14, 0.168, 0.105, 0.0), (1.21, 0.150, 0.082, 0.005), (1.25, 0.075, 0.062, 0.005), (1.30, 0.050, 0.050, 0.0), (1.42, 0.046, 0.050, -0.005)):
        k = max(0.0, 1 - z / 0.80)
        ring_ = []
        for i in range(n):
            a = tau * i / n
            f = sin(a * 9 + 2.2 * n3(cos(a) * 1.5, sin(a) * 1.5, z * 1.2))
            f = abs(f) ** 0.7 * (1 if f > 0 else -1)
            d = f * (0.006 + 0.020 * k) if z < 1.2 else 0
            ring_.append((cos(a) * (rx + d), cy + sin(a) * (ry + d), z))
        rows.append(ring_)
    add(loft(rows, "Tunica", M))
    for loc, r, s in (((-0.066, -0.082, 1.06), 0.055, (1, 1, 1)), ((0.066, -0.082, 1.06), 0.055, (1, 1, 1)), ((-0.165, 0.0, 1.175), 0.055, (1, 0.95, 1)), ((0.165, 0.0, 1.175), 0.055, (1, 0.95, 1)),
                      ((0.0, -0.005, 1.500), 0.10, (0.76, 0.92, 1.08)), ((0.0, -0.060, 1.445), 0.05, (0.90, 0.80, 1.05)), ((0.0, -0.088, 1.408), 0.021, (1.1, 0.9, 0.9)), ((0.0, 0.098, 1.500), 0.046, (1.0, 1.0, 0.9)),
                      ((0.0, 0.015, 1.535), 0.10, (0.86, 0.95, 0.82)), ((0.0, -0.101, 1.438), 0.013, (1.5, 0.8, 0.7))):
        ball(r, loc, M, s, 20)
    # Nas i celles
    pipe([(0, -0.092, 1.512), (0, -0.110, 1.484), (0, -0.116, 1.464)], 0.0085, M, 0.01, 8, 2, 0.013)
    for s in (-1, 1):
        pipe([(s * 0.006, -0.096, 1.512), (s * 0.030, -0.091, 1.519), (s * 0.056, -0.066, 1.508)], 0.009, M, 0.02, 8, 2, 0.006)
    # Braç esquerre trencat a mitja alçada; el dret recull el mantell
    pipe([(-0.170, 0.0, 1.185), (-0.215, 0.01, 1.06), (-0.225, 0.0, 0.965)], 0.050, M, 0.08, 14, 4, 0.040)
    pipe([(0.170, 0.0, 1.185), (0.232, 0.02, 0.98), (0.215, -0.02, 0.925), (0.09, -0.155, 0.90)], 0.050, M, 0.07, 14, 4, 0.028)
    ball(0.034, (0.070, -0.165, 0.90), M, (1.3, 0.9, 0.9), 14)
    # Mantell en bandolera amb caiguda
    for k in range(3):
        pipe([(-0.13 + 0.03 * k, -0.045 - 0.02 * k, 1.235 - 0.01 * k), (-0.08 + 0.03 * k, -0.125, 1.10), (0.04 + 0.02 * k, -0.135, 0.96 - 0.02 * k), (0.07 + 0.02 * k, -0.170, 0.89), (0.10 + 0.03 * k, -0.165, 0.62), (0.11 + 0.035 * k, -0.170, 0.34 + 0.05 * k)], 0.022, M, 0.08, 10, 4, 0.016)
    parts = P[first:]
    del P[first:]
    bpy.context.view_layer.update()
    bm = bmesh.new()
    for o in parts:
        o.data.transform(o.matrix_world)
        bm.from_mesh(o.data)
        bpy.data.objects.remove(o, do_unlink=True)
    body = new_object(bm, "Figura", M)
    for q in body.data.polygons:
        q.material_index = 0
    m = body.modifiers.new("Volum", "REMESH")
    m.mode, m.voxel_size = "VOXEL", 0.0095
    m = body.modifiers.new("Suau", "SMOOTH")
    m.factor, m.iterations = 0.5, 3
    L._apply_mods(body)
    now = sum(len(q.vertices) - 2 for q in body.data.polygons)
    m = body.modifiers.new("Menys", "DECIMATE")
    m.ratio = min(1.0, 7500 / now)
    L._apply_mods(body)
    return body


def statue():
    """Estàtua femenina trencada: la peanya amb la faldilla, el bust tombat i el cap rodolat."""
    body = _goddess()
    top = max(v.co.z for v in body.data.vertices)

    def part(planes, seed):
        """Tros entre plans, amb la fractura subdividida i rosegada."""
        b = bmesh.new()
        b.from_mesh(body.data)
        for co, no in planes:
            _bisect(b, Vector(co), Vector(no).normalized())
        caps = [f for f in b.faces if len(f.verts) > 8]
        r = bmesh.ops.poke(b, faces=caps)
        for f in b.faces:
            f.material_index = 0
        for v in r["verts"]:
            v.co += Vector((0.01, 0, 0.03 * n3(seed, 3)))
        bmesh.ops.subdivide_edges(b, edges=[e for v in r["verts"] for e in v.link_edges], cuts=1)
        o = new_object(b, "Tros", "MAT_FnMarble")
        o.data.validate()
        L._shade(o, 50.0)
        return add(o)
    waist, neck = 0.76, 1.33
    with group((-0.45, 0.10, 0.34)):
        part([((0, 0, waist), (0.35, -0.10, 1))], 1)
    with group((-0.45, 0.10, 0)):
        for k, (w, z0, h) in enumerate(((0.80, 0.0, 0.10), (0.68, 0.097, 0.17), (0.74, 0.263, 0.081))):
            box((w, w, h), (0, 0, z0 + h / 2), "MAT_FnLimestone", 0.010)
    with group((0.42, -0.30, 0.235), (pi / 2 - 0.10, 0.25, 0.9)):
        with group((0, 0, -(waist + neck) / 2 + 0.05)):
            part([((0, 0, waist), (-0.35, 0.10, -1)), ((0, 0, neck), (0.15, -0.25, 1))], 2)
    with group((0.80, 0.42, 0.10), (1.35, 0.5, 0.5)):
        with group((0, 0, -(neck + top) / 2)):
            part([((0, 0, neck), (-0.15, 0.25, -1))], 3)
    bpy.data.objects.remove(body, do_unlink=True)
    strew(lambda x, y: 0.0, 1.05, 0.70, 44, 39, ("MAT_FnMarble", "MAT_FnMarble", "MAT_FnLimestone"), 0.02, 0.13, cx=0.15, region=lambda x, y: x > 0.0 or abs(y - 0.1) > 0.45)
    ground()


def bell():
    """Campana de bronze caiguda de costat, amb el jou partit i el batall a fora."""
    M = "MAT_FnBronzeDark"
    with group((0, 0, 0.36), (pi / 2 - 0.22, 0.0, 0.5)):
        with group((0, 0, -0.32)):
            hollow(turn([(0.425, 0.0), (0.440, 0.015), (0.435, 0.05), (0.375, 0.13), (0.315, 0.26), (0.280, 0.42), (0.262, 0.54), (0.235, 0.61), (0.16, 0.655), (0.06, 0.67), (0, 0.67),
                  (0, 0.640), (0.13, 0.628), (0.20, 0.59), (0.235, 0.52), (0.252, 0.41), (0.285, 0.26), (0.340, 0.13), (0.392, 0.045), (0.405, 0.012), (0.425, 0.0)], M, segs=44, angle=60))
            for z, r in ((0.085, 0.409), (0.105, 0.394), (0.50, 0.270), (0.525, 0.2655), (0.565, 0.255)):
                ring(r, 0.006, (0, 0, z), M, a=44, b=6)
            # Creu en relleu i corona d'anses
            box((0.022, 0.020, 0.15), (0, -0.300, 0.31), M, 0.004, (0.165, 0, 0))
            box((0.085, 0.020, 0.022), (0, -0.294, 0.335), M, 0.004, (0.165, 0, 0))
            for q in (0, pi / 2, pi / 4, -pi / 4):
                c, s = cos(q), sin(q)
                pipe([(-0.085 * c, -0.085 * s, 0.655), (-0.075 * c, -0.075 * s, 0.735), (0.075 * c, 0.075 * s, 0.735), (0.085 * c, 0.085 * s, 0.655)], 0.017, M, 0.06, 8, 4)
            # Batall
            pipe([(0, 0, 0.62), (0.02, 0.10, 0.35), (0.03, 0.24, 0.06), (0.03, 0.27, -0.03)], 0.016, "MAT_FnIron", 0.06, 8, 3, 0.024)
            turn([(0, -0.06), (0.030, -0.055), (0.052, -0.015), (0.050, 0.02), (0.026, 0.055), (0, 0.06)], "MAT_FnIron", (0.03, 0.275, -0.045), segs=16, smooth=2)
    # Jou partit al costat, amb les abraçadores
    timber((-0.95, 0.40, 0.095), (-0.30, 0.78, 0.10), 0.17, 0.19, "MAT_FnOak", 3, 0.13, (False, True))
    timber((0.35, -0.72, 0.09), (0.92, -0.50, 0.22), 0.17, 0.18, "MAT_FnOak", 5, 0.13, (True, False))
    for x, y in ((-0.80, 0.488), (-0.58, 0.616)):
        with group((x, y, 0.096), (0, 0, 0.53)):
            for a, b, c in ((0.0, -0.092, (0.045, 0.008, 0.205)), (0.0, 0.092, (0.045, 0.008, 0.205)), (0.102, 0, (0.045, 0.19, 0.008))):
                box(c, (0, b, a), RUST, 0.002)
    strew(lambda x, y: 0.0, 1.05, 0.85, 48, 47, (BRICK, "MAT_FnLimestone", GYPSUM, "MAT_FnLimestone"), 0.025, 0.17, region=lambda x, y: (x * x + y * y) ** 0.5 > 0.42)
    ground()


ASSETS = {
    "RV_FloorHeave": (floor_heave, "Terra de terratzo esquerdat amb les lloses aixecades", "terra", ZONE),
    "RV_GlassShards": (glass_shards, "Vidres trencats escampats a terra", "terra", ZONE),
    "RV_WindowTornOut": (window_torn, "Finestra de fusta arrencada, a terra i amb vidres", "terra", ZONE + ["casa"]),
    "RV_DoorFallen": (door_fallen, "Porta de plafons esbotzada i tombada a terra", "terra", ZONE + ["casa", "motel"]),
    "RV_StairCollapsed": (stairs, "Escala de formigó ensorrada amb la barana doblegada", "terra", ZONE),
    "RV_AsphaltRubble": (asphalt, "Munt de crostes d'asfalt", "terra", ["ruïna", "carrer", "carretera"]),
    "RV_Crater": (crater, "Cràter amb l'asfalt aixecat al voltant", "terra", ["ruïna", "carrer", "carretera", "camp"]),
    "RV_PipeBurst": (pipe_burst, "Canonada de fosa rebentada, amb abraçadores rovellades (z = 0 a l'eix del tub)", "paret", ["ruïna", "clavegueram", "fàbrica", "hospital"]),
    "RV_CablesHanging": (cables, "Cables i portalàmpades penjant d'un forat del sostre", "sostre", ["ruïna", "hospital", "fàbrica", "casa"]),
    "RV_LampFallen": (lamp_fallen, "Llum déco de llautó estavellat a terra", "terra", ["ruïna", "mansió", "ajuntament", "teatre"]),
    "RV_PlasterDust": (plaster_dust, "Polsim i crostes de guix escampats", "terra", ZONE),
    "RV_CorniceFallen": (cornice, "Cornisa déco caiguda en tres trossos", "terra", ["ruïna", "mansió", "ajuntament", "teatre"]),
    "RV_StatueBroken": (statue, "Estàtua de marbre trencada: peanya, bust i cap", "terra", ["ruïna", "mansió", "jardí", "església"]),
    "RV_BellFallen": (bell, "Campana caiguda amb el jou partit", "terra", ["ruïna", "església", "carrer"]),
}
_ = (DARK, PINE, rebar)
