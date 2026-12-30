"""Interior de l'església d'El Raso: nau amb arcades, sostre de parell i nuet i presbiteri.

La planta és la de `fib/scripts/church_shell.gd` (X ±12, Z ±16, nau de ±8 i
10,6 m, naus laterals de 5,2 m). Les cares són les de `pilot_facade` vistes des
de dins: `o` creix cap a fora i, a 'e' i 'w', `u` és menys la Z de Godot.
"""
from math import cos, pi, sin, sqrt

import bmesh
from mathutils import Vector

import mansion_builder_lib as L
from pilot_car import loft, new_object
from pilot_facade import _frame, _lines, building, fbox, finish, place

WALL, STONE, TRIM = "MAT_NaveWall", "MAT_NaveStone", "MAT_NaveTrim"
DADO, BEAM, BOARD = "MAT_NaveDado", "MAT_NaveBeam", "MAT_NaveBoard"
IRON, GLASS, ROSE, FLOOR = "MAT_NaveIron", "MAT_NaveGlass", "MAT_NaveRose", "MAT_NaveSanctuary"
X, Z, NAVE, AISLE_H, NAVE_H = 11.75, 15.75, 7.75, 5.2, 10.6
STATIONS = [-9.15, -6.1, -3.05, 0.0, 3.05, 6.1, 9.15]
CLERESTORY = [-12.0, -8.0, -4.0, 0.0, 4.0, 8.0, 12.0]
PIERS = [-8.0, -4.0, 0.0, 4.0, 8.0]
SPRING = 3.15


def hole(u, w, sill, spring, rise=0.0, drop=0.0):
    return dict(u=u, w=w, sill=sill, spring=spring, rise=rise, drop=drop)


def arch_wall(face, u0, u1, z0, z1, o0, o1, mat, holes=(), steps=14):
    """Mur massís amb forats d'arc de mig punt (rise), rodons (drop) o rectes."""
    us = set(_lines(u0, u1, []))
    for h in holes:
        us = {u for u in us if not h["u"] - h["w"] / 2 < u < h["u"] + h["w"] / 2}
        n = steps if h["rise"] else 1
        us |= {h["u"] - h["w"] / 2 * cos(pi * i / n) for i in range(n + 1)}
    us = sorted({round(u, 5) for u in us})
    bm, cache = bmesh.new(), {}

    def at(u, z, o):
        key = (round(u, 4), round(z, 4), o)
        if key not in cache:
            cache[key] = bm.verts.new(place(face, u, o, z))
        return cache[key]

    def face_(*pts):
        vs = []
        for q in pts:
            v = at(*q)
            if v not in vs:
                vs.append(v)
        if len(vs) > 2:
            bm.faces.new(vs)

    def limits(h, u):
        t = sqrt(max(0.0, 1 - ((u - h["u"]) / (h["w"] / 2)) ** 2))
        return (h["spring"] - h["drop"] * t if h["drop"] else h["sill"]), h["spring"] + h["rise"] * t

    def panel(a, b, za, zb, ta, tb):
        n = max(1, int((min(ta, tb) - max(za, zb)) / 3.0 + 0.5))
        for k in range(n):
            f, g = k / n, (k + 1) / n
            q = [(a, za + (ta - za) * f), (b, zb + (tb - zb) * f), (b, zb + (tb - zb) * g), (a, za + (ta - za) * g)]
            for o in (o0, o1):
                face_(*[(u, z, o) for u, z in q])

    def rim(p, q):
        face_((*p, o0), (*q, o0), (*q, o1), (*p, o1))
    for a, b in zip(us, us[1:]):
        inside = [h for h in holes if h["u"] - h["w"] / 2 < (a + b) / 2 < h["u"] + h["w"] / 2]
        inside.sort(key=lambda h: h["spring"])
        la = lb = z0
        for h in inside:
            (sa, ta), (sb, tb) = limits(h, a), limits(h, b)
            if max(sa, sb) - z0 > 1e-4 or la > z0:
                panel(a, b, la, lb, sa, sb)
                rim((a, sa), (b, sb))
            rim((a, ta), (b, tb))
            la, lb = ta, tb
        panel(a, b, la, lb, z1, z1)
        rim((a, z1), (b, z1))
    for h in holes:
        for s in (-1, 1):
            u = h["u"] + s * h["w"] / 2
            if not h["drop"]:
                rim((u, h["sill"]), (u, h["spring"]))
    for u in (u0, u1):
        rim((u, z0), (u, z1))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    obj = new_object(bm, "MurArcs", mat)
    L._shade(obj, 32.0)
    return obj


def arch_band(face, h, o, width, proj, mat, legs=True, n=18):
    """Rosca de l'arc (i brancals) sortida `proj` cap a dins de la sala."""
    r, rise = h["w"] / 2, h["rise"]
    path = [(h["u"] - r * cos(pi * i / n), h["spring"] + rise * sin(pi * i / n), -cos(pi * i / n), sin(pi * i / n)) for i in range(n + 1)]
    if legs:
        path = [(h["u"] - r, h["sill"], -1, 0)] + path + [(h["u"] + r, h["sill"], 1, 0)]
    if h["drop"]:
        path = [(h["u"] - r * cos(2 * pi * i / 36), h["spring"] + r * sin(2 * pi * i / 36), -cos(2 * pi * i / 36), sin(2 * pi * i / 36)) for i in range(37)]
    rings, root = [], 0.03 if proj > 0 else -0.03
    for u, z, nu, nz in path:
        prof = ((-0.012, root), (-0.012, -proj * 0.7), (width * 0.22, -proj), (width * 0.78, -proj), (width, -proj * 0.35), (width, root))
        rings.append([place(face, u + nu * d, o + e, z + nz * d) for d, e in prof])
    obj = loft(rings, "Rosca", mat)
    L._shade(obj, 35.0)
    return obj


def mould(face, u0, u1, o, z, profile, mat):
    """Motllura recta: perfil [(sortint, alçada)] arran del mur."""
    obj = loft([[place(face, u, o - d, z + h) for d, h in profile] for u in (u0, u1)], "Motllura", mat)
    L._shade(obj, 30.0)
    return obj


CORNICE = [(-0.03, -0.20), (0.05, -0.20), (0.06, -0.14), (0.12, -0.10), (0.20, -0.03), (0.21, 0.06), (0.27, 0.08), (0.27, 0.15), (-0.03, 0.15)]
STRING = [(-0.03, -0.09), (0.04, -0.09), (0.09, -0.03), (0.09, 0.03), (0.05, 0.07), (-0.03, 0.07)]


def _glass(p, face, h, o, mat):
    """Vidre emplomat amb UV en metres des del centre de l'ampit."""
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    lo = h["spring"] - h["drop"] if h["drop"] else h["sill"]
    hi, w = h["spring"] + h["rise"], h["w"]
    flip = face in "nw"
    pts = [(-1, 0), (1, 0), (1, 1), (-1, 1)]
    face_ = bm.faces.new([bm.verts.new(place(face, h["u"] + a * w / 2, o, lo + b * (hi - lo))) for a, b in pts])
    for loop, (a, b) in zip(face_.loops, pts):
        loop[uv].uv = ((a if flip else -a) * w / 2, 1.0 - b * (hi - lo))
    c = face_.calc_center_median()
    if face_.normal.dot(Vector((-c.x, -c.y, 0))) < 0:
        face_.normal_update()
        face_.normal_flip()
    face_.normal_update()
    inward = Vector(place(face, 0, -1, 0))
    if face_.normal.dot(inward) < 0:
        face_.normal_flip()
    p.append(new_object(bm, "Vitrall", mat))


def _window(p, face, h, inner, depth, glass=GLASS):
    _glass(p, face, h, inner + depth, glass)
    for k in range(1, int((h["spring"] - h["sill"] + h["rise"]) / 0.62) + 1):
        p.append(fbox(face, h["u"], inner + depth - 0.03, h["sill"] + 0.62 * k, h["w"], 0.022, 0.022, IRON, 0.0))
    p.append(arch_band(face, h, inner, 0.15, 0.045, STONE))
    p.append(fbox(face, h["u"], inner + 0.06, h["sill"] - 0.035, h["w"] + 0.36, 0.26, 0.09, STONE, 0.02))


def _aisle(p, face):
    holes = [hole(-z, 0.86, 2.86, 4.22, 0.43) for z in STATIONS]
    p.append(arch_wall(face, -16.1, 16.1, -0.02, AISLE_H + 0.2, X, X + 0.42, WALL, holes))
    for h in holes:
        _window(p, face, h, X, 0.30)
    _dado(p, face, [(-Z, 9.75), (10.25, Z)], X)
    # Bigues i revoltons, de paret a paret
    s = 1 if face == "e" else -1
    n, step = 40, 31.5 / 40
    cx, half = s * 10.0, 1.78
    for i in range(n + 1):
        y = -Z + step * i
        if abs(abs(y) - 10) < 0.3 and y > 0:
            continue
        p.append(L.box((2 * half + 0.1, 0.12, 0.17), (cx, y, AISLE_H - 0.06 + 0.006 * sin(i * 2.7)), mat_name=BEAM, bevel=0.012, segs=1))
    for i in range(n):
        a, b = -Z + step * i + 0.02, -Z + step * (i + 1) - 0.02
        low = [(a + (b - a) * k / 6, AISLE_H + 0.005 + 0.10 * sin(pi * k / 6)) for k in range(7)]
        ring = low + [(b, AISLE_H + 0.18), (a, AISLE_H + 0.18)]
        v = loft([[(x, py, pz) for py, pz in ring] for x in (cx - half - 0.06, cx + half + 0.06)], "Revolto", "MAT_NaveVault")
        L._shade(v, 40.0)
        p.append(v)


def _dado(p, face, spans, o, h=1.24):
    for a, b in spans:
        c, w = (a + b) / 2, b - a
        p.append(fbox(face, c, o - 0.004, h / 2, w, 0.030, h, DADO, 0.0))
        p.append(fbox(face, c, o - 0.010, 0.07, w, 0.060, 0.14, STONE, 0.012))
        p.append(mould(face, a, b, o, h + 0.02, [(-0.02, -0.03), (0.035, -0.03), (0.045, 0.0), (0.03, 0.03), (-0.02, 0.04)], STONE))


def _nave_wall(p, face):
    """Arcada, cornisa i finestres altes; s'aguanta en pilastres de pedra."""
    spans = [(-10.25, -8.36), (-7.64, -4.36), (-3.64, -0.36), (0.36, 3.64), (4.36, 7.64), (8.36, 9.75)]
    arches = [hole(-(a + b) / 2, b - a + 0.008, 0.0, SPRING, min(1.5, (b - a) * 0.5)) for a, b in spans]
    side = hole(-12.7, 2.6, 0.0, 2.62, 0.62)
    highs = [hole(-z, 1.06, 6.15, 7.75, 0.53) for z in CLERESTORY]
    low = arch_wall(face, -Z - 0.1, Z + 0.1, -0.02, 5.6, NAVE, NAVE + 0.5, WALL, arches + [side], 16)
    p.append(low)
    p.append(arch_wall(face, -Z - 0.1, Z + 0.1, 5.6, 9.6, NAVE, NAVE + 0.44, WALL, highs))
    for h in arches:
        p.append(arch_band(face, h, NAVE, 0.24, 0.035, STONE, legs=False))
        back = arch_band(face, h, 0.0, 0.24, -0.035, STONE, legs=False)
        s = 1 if face == "e" else -1
        for v in back.data.vertices:
            v.co.x += s * (NAVE + 0.5)
        p.append(back)
    p.append(arch_band(face, side, NAVE, 0.20, 0.035, STONE))
    for h in highs:
        _window(p, face, h, NAVE, 0.30, "MAT_NaveGlassHigh")
    o = NAVE + 0.25
    for z in PIERS:
        p.append(fbox(face, -z, o, 1.70, 0.72, 0.74, 2.75, STONE, 0.045))
        for du, hh, zz in ((0.90, 0.20, 0.10), (0.82, 0.14, 0.27)):
            p.append(fbox(face, -z, o, zz, du, du, hh, STONE, 0.03))
        for du, hh, zz in ((0.78, 0.06, 2.93), (0.86, 0.09, 3.03), (0.96, 0.07, 3.115)):
            p.append(fbox(face, -z, o, zz, du, du, hh, STONE, 0.02))
        # Pilastra que puja fins a la cornisa, entre finestra i finestra
        p.append(fbox(face, -z, NAVE - 0.02, 4.25, 0.46, 0.09, 2.2, STONE, 0.012))
    p.append(mould(face, -Z, Z, NAVE, 5.45, CORNICE, STONE))
    p.append(mould(face, -Z, Z, NAVE, 9.12, CORNICE, TRIM))
    _dado(p, face, [(10.3, Z), (-11.3, -9.8), (-Z, -14.1)], NAVE)


def _ends(p):
    door_n = hole(4.0, 2.3, 0.594, 3.3)
    p.append(arch_wall("n", -12.2, 12.2, -0.02, 10.9, Z, Z + 0.42, WALL, [door_n]))
    door_s = hole(0.0, 2.9, -0.02, 3.35)
    rose = hole(0.0, 2.9, 0.0, 8.05, 1.45, 1.45)
    p.append(arch_wall("s", -12.2, 12.2, -0.02, 10.9, Z, Z + 0.42, WALL, [door_s, rose], 24))
    _glass(p, "s", rose, Z + 0.26, ROSE)
    p.append(arch_band("s", rose, Z, 0.30, 0.09, STONE))
    # Traceria del rosetó
    for i in range(8):
        a = 2 * pi * i / 8 + pi / 8
        p.append(L.bar3(place("s", cos(a) * 0.36, Z + 0.17, 8.05 + sin(a) * 0.36), place("s", cos(a) * 1.46, Z + 0.17, 8.05 + sin(a) * 1.46), 0.075, 0.10, STONE, 0.02))
    p.append(L.torus(0.36, 0.055, place("s", 0, Z + 0.17, 8.05), (pi / 2, 0, 0), mat_name=STONE, major_seg=28, minor_seg=8))
    # Portalades de pedra amb llinda i cornisa
    for face, u, z0, w, h in (("s", 0.0, 0.0, 2.92, 3.42), ("n", 4.0, 0.6, 2.36, 2.66)):
        for s in (-1, 1):
            p.append(fbox(face, u + s * (w / 2 + 0.14), Z - 0.03, z0 + h / 2, 0.26, 0.12, h, STONE, 0.02))
            p.append(fbox(face, u + s * (w / 2 + 0.14), Z - 0.045, z0 + 0.16, 0.32, 0.15, 0.32, STONE, 0.02))
        p.append(fbox(face, u, Z - 0.03, z0 + h + 0.10, w + 0.60, 0.12, 0.22, STONE, 0.02))
        if face == "s":
            p.append(mould(face, u - w / 2 - 0.42, u + w / 2 + 0.42, Z, z0 + h + 0.30, [(-0.02, -0.08), (0.09, -0.08), (0.12, 0.0), (0.20, 0.04), (0.20, 0.10), (-0.02, 0.12)], STONE))
    for face in "ns":
        p.append(mould(face, -NAVE, NAVE, Z, 9.12, CORNICE, TRIM))
    p.append(mould("s", -NAVE, NAVE, Z, 5.45, CORNICE, STONE))
    for a, b in ((-NAVE, -2.75), (5.6, NAVE)):
        p.append(mould("n", a, b, Z, 5.45, CORNICE, STONE))
    _dado(p, "s", [(-X, -8.3), (-NAVE, -1.95), (1.95, NAVE), (8.3, X)], Z)
    _dado(p, "n", [(-X, -8.3), (8.3, X)], Z)
    # Envans de la capella i la sagristia
    for s in (-1, 1):
        h = hole(s * 10.0, 1.8, 0.0, 2.14, 0.62)
        p.append(arch_wall("n", min(s * 8.2, s * 11.8), max(s * 8.2, s * 11.8), -0.02, 5.4, 9.75, 10.25, WALL, [h]))
        p.append(arch_band("n", h, 9.75, 0.18, 0.04, STONE))


def _ceiling(p):
    """Parell i nuet: faldons de taules, almizate de cassetons i tirants."""
    z0, z1, hx = 9.20, NAVE_H, 2.72
    for s in (-1, 1):
        a, b = (s * (NAVE + 0.1), z0 - 0.03), (s * hx, z1)
        n = 10
        for i in range(n):
            t0, t1 = i / n, (i + 1) / n
            q0 = (a[0] + (b[0] - a[0]) * t0, a[1] + (b[1] - a[1]) * t0)
            q1 = (a[0] + (b[0] - a[0]) * t1, a[1] + (b[1] - a[1]) * t1)
            lift = 0.012 * (i % 2)
            ring = [(q0[0], q0[1] + lift), (q1[0], q1[1] + lift), (q1[0], q1[1] + 0.12), (q0[0], q0[1] + 0.12)]
            p.append(loft([[(x, y, z) for x, z in ring] for y in (-Z - 0.05, 0, Z + 0.05)], "Taula", BOARD))
        for k in range(43):
            y = -Z + 31.5 * k / 42
            p.append(L.bar3((a[0], y, a[1] - 0.05), (b[0], y, b[1] - 0.05), 0.10, 0.15, BEAM, 0.010))
    p.append(L.box((2 * hx + 0.1, 31.6, 0.06), (0, 0, z1 + 0.06), mat_name=BOARD, bevel=0.0, segs=1))
    for k in range(43):
        y = -Z + 31.5 * k / 42
        p.append(L.box((2 * hx + 0.06, 0.10, 0.13), (0, y, z1 - 0.045), mat_name=BEAM, bevel=0.010, segs=1))
    for x in (-hx, -hx / 3, hx / 3, hx):
        p.append(L.box((0.12, 31.5, 0.16), (x, 0, z1 - 0.05), mat_name=BEAM, bevel=0.012, segs=1))
    for k in range(42):
        for x in (-2 * hx / 3, 0, 2 * hx / 3):
            if (k + round(x)) % 2 == 0:
                p.append(L.lathe([(0, 0.05), (0.05, 0.045), (0.075, 0.02), (0.13, 0.015), (0.15, 0.045), (0.15, 0.06)], mat_name="MAT_FnGilt", segments=8,
                                 loc=(x, -Z + 31.5 * (k + 0.5) / 42, z1 + 0.034), rot=(pi, 0, 0), angle=30))
    # Tirants amb mènsules
    for y in (-14, -10, -6, -2, 2, 6, 10, 14):
        for d in (-0.16, 0.16):
            p.append(L.box((2 * NAVE + 0.2, 0.15, 0.24), (0, y + d, 9.40), mat_name=BEAM, bevel=0.016, segs=1))
        for s in (-1, 1):
            prof = [(NAVE + 0.02, 9.27), (NAVE - 0.95, 9.27), (NAVE - 0.90, 9.18), (NAVE - 0.55, 9.10), (NAVE - 0.45, 8.98), (NAVE + 0.02, 8.80)]
            p.append(loft([[(s * x, y + dy, z) for x, z in prof] for dy in (-0.15, 0.15)], "Mensula", BEAM))


def _sanctuary(p):
    p.append(L.box((11.2, 5.76, 0.60), (0, 12.88, 0.30), mat_name=FLOOR, bevel=0.0, segs=1))
    for i in range(3):
        h, y = 0.15 * (i + 1), 9.10 + 0.36 * i
        p.append(L.box((11.0, 0.40, h - 0.035), (0, y + 0.02, (h - 0.035) / 2), mat_name=STONE, bevel=0.006, segs=1))
        p.append(L.box((11.06, 0.42, 0.04), (0, y + 0.01, h - 0.02), mat_name="MAT_NaveMarble", bevel=0.014, segs=2))
    p.append(L.box((11.26, 0.10, 0.045), (0, 9.99, 0.582), mat_name="MAT_NaveMarble", bevel=0.014, segs=2))
    # Catifa del passadís, una mica bombada i amb sanefa
    for w, dz, mat in ((2.20, 0.0, "MAT_NaveRunnerEdge"), (1.86, 0.004, "MAT_NaveRunner")):
        rows = []
        for k in range(40):
            y = -14.45 + 23.3 * k / 39
            bump = 0.004 * sin(k * 1.9) + 0.003 * sin(k * 4.3 + 1)
            rows.append([(-w / 2 + 0.012 * sin(k * 1.1), y, 0.002), (-w / 2 + 0.02, y, 0.011 + dz), (0, y, 0.013 + dz + max(0, bump)),
                         (w / 2 - 0.02, y, 0.011 + dz), (w / 2 + 0.012 * sin(k * 1.4), y, 0.002)])
        obj = loft(rows, "Catifa", mat)
        L._shade(obj, 50.0)
        p.append(obj)


def church():
    p = building()
    L.AO_MIN_VALUE = 0.86
    for face in "ew":
        _aisle(p, face)
        _nave_wall(p, face)
    _ends(p)
    _ceiling(p)
    _sanctuary(p)
    return finish(p, "RB_ChurchInterior")


ASSETS = {"RB_ChurchInterior": church}
