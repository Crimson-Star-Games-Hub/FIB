"""Interior de l'ajuntament d'El Raso: plantes, escala, barana i lluerna.

La planta és la de `fib/scripts/ajuntament_shell.gd`: X ±10, Z ±9, atri de
6 × 8 m, 3,8 m entre plantes i passos de 2,6 m. Cada GLB és una planta sola i
Godot l'aixeca a la seva cota.
"""
from math import cos, pi, sin

import bmesh

import mansion_builder_lib as L
from pilot_car import loft, new_object
from pilot_church_inside import arch_wall, hole
from pilot_facade import building, fbox, finish, place
from pilot_room_kit import CORNICE, balustrade, casing, ceiling, ring_strip, strip, tall_window, tile_dado, wood_dado

WALL, CEIL, TRIM, WOOD = "MAT_HallWall", "MAT_HallCeiling", "MAT_HallTrim", "MAT_HallWood"
TILE, MARBLE, FRAME, IRON, GLASS = "MAT_HallTile", "MAT_HallMarble", "MAT_HallFrame", "MAT_FnIron", "MAT_InnerWindow"
X, Z, FH, CH, DH, T = 10.0, 9.0, 3.8, 3.56, 2.6, 0.125
STAIR_X, STAIR_Z = -5.9, 0.6
DADO = 1.10


def _spans(a, b, gaps, margin=0.13):
    out, cur = [], a
    for g0, g1 in sorted(gaps):
        if g0 - margin > cur + 0.05:
            out.append((cur, g0 - margin))
        cur = max(cur, g1 + margin)
    if b - cur > 0.05:
        out.append((cur, b))
    return out


def _outer(p, ground, seed):
    downs = (0.0, 0.32, 0.0, 0.55, 0.18, 0.0, 0.85, 0.0, 0.28)
    k = seed
    for face, inner, us, half in (("n", Z, (-7.0, -3.5, 3.5, 7.0), X + 0.4), ("s", Z, (-7.0, -3.5, 3.5, 7.0), X + 0.4),
                                  ("w", X, (-6.5, -2.0, 2.0, 6.5), Z), ("e", X, (-6.5, -2.0, 2.0, 6.5), Z)):
        holes = [hole(u, 1.6, 0.70, 3.0) for u in us]
        if ground and face == "s":
            holes.append(hole(0.0, 3.0, -0.02, DH))
        p.append(arch_wall(face, -half, half, -0.02, FH, inner, inner + 0.4, WALL, holes))
        for u in us:
            tall_window(p, face, u, 1.85, 1.6, 2.3, inner, FRAME, GLASS, MARBLE, TRIM, down=downs[k % 9])
            k += 1
        # Arrambador, partit a les finestres (l'ampit és a 0,70) i als envans
        lim = Z if face in "ew" else X
        gaps = [(u - 0.8, u + 0.8) for u in us]
        cuts = [(-4.125 + 0.13, -3.875 - 0.13), (3.875 + 0.13, 4.125 - 0.13)] if face in "ew" else []
        if ground and face == "s":
            gaps.append((-1.5, 1.5))
        if face == "w":
            cuts = [(3.875 + 0.13, 4.125 - 0.13), (-4.125 + 0.13, -3.875 - 0.13)]
        for a, b in _spans(-lim, lim, gaps, 0.12):
            for c, d in _spans(a, b, cuts):
                (tile_dado if ground else wood_dado)(p, face, [(c, d)], inner, DADO, *((TILE, TRIM) if ground else (WOOD,)))
        for u in us:
            p.append(fbox(face, u, inner, 0.32, 1.84, 0.03, 0.64, TRIM, 0.006))
            p.append(fbox(face, u, inner - 0.01, 0.36, 1.50, 0.03, 0.36, TRIM, 0.012))


def _partitions(p, ground, north, south, east):
    walls = (("n", 4.0, STAIR_X, X, north), ("s", 4.0, -X, X, south), ("e", 3.0, -4.0, 4.0, east))
    for face, o, a, b, doors in walls:
        p.append(arch_wall(face, a, b, -0.02, FH, o - T, o + T, WALL, [hole((c + d) / 2, d - c, -0.02, DH) for c, d in doors]))
        for c, d in doors:
            casing(p, face, (c + d) / 2, 0.0, d - c, DH, o - T, o + T, WOOD, 0.14)
        # Cara de les sales (+1) i cara de l'atri i la galeria (−1)
        for side in (1, -1):
            lo, hi = a, b
            if side == -1:
                if face in "ns":
                    hi = 3.0 - T if ground else -3.05
                lo = a + (0.0 if face == "n" else 0.0)
                if face == "e" and not ground:
                    continue
            if face == "e":
                lo, hi = -4.0 + T, 4.0 - T
            spans = _spans(lo, hi, doors)
            if side == -1 and face in "ns" and ground:
                tile_dado(p, face, _spans(3.0 + T, X, doors), o - T, DADO, TILE, TRIM, -1)
            if side == -1 and face in "ns" and not ground:
                wood_dado(p, face, _spans(3.0 + T, X, doors), o - T, DADO, WOOD, -1)
            if ground:
                tile_dado(p, face, spans, o + side * T, DADO, TILE, TRIM, side)
            else:
                wood_dado(p, face, spans, o + side * T, DADO, WOOD, side)
    # Pilastres dels encontres
    for x, z in ((3.0, -4.0), (3.0, 4.0), (STAIR_X, -4.0), (STAIR_X, 4.0)):
        c = (x, -z)
        p.append(L.box((0.36, 0.36, FH + 0.01), (*c, FH / 2 - 0.005), mat_name=WALL, bevel=0.018, segs=2))
        for z0, w, h in ((0.09, 0.44, 0.18), (0.22, 0.41, 0.08), (3.20, 0.40, 0.05), (3.30, 0.44, 0.12), (3.39, 0.49, 0.06)):
            p.append(L.box((w, w, h), (*c, z0), mat_name=TRIM, bevel=0.012, segs=2))


def _ceilings(p, top):
    k = X / 3
    ceiling(p, (-X, X, -Z, -4.0), CH, CEIL, [-2.5 * k, -1.5 * k, -0.5 * k, 0.5 * k, 1.5 * k, 2.5 * k], [-6.5])
    ceiling(p, (-X, X, 4.0, Z), CH, CEIL, [-2.5 * k, -1.5 * k, -0.5 * k, 0.5 * k, 1.5 * k, 2.5 * k], [6.5])
    ceiling(p, (3.0, X, -4.0, 4.0), CH, CEIL, [5.33, 7.67], [-1.33, 1.33])
    for rect in ((-X, X, -Z, -4.0 - T), (-X, X, 4.0 + T, Z), (3.0 + T, X, -4.0 + T, 4.0 - T)):
        p.append(ring_strip(rect, CH, CORNICE, TRIM))
    # Jàssera sobre la boca de l'escala
    p.append(L.box((4.1, 0.25, 0.27), (-7.95, 4.125, CH - 0.115), mat_name=CEIL, bevel=0.02, segs=2))
    if top:
        ceiling(p, (-X, -3.0, -4.0, 4.0), CH, CEIL, [-5.9], [-1.33, 1.33])
        p.append(ring_strip((-X, -3.12, -4.0 + T, 4.0 - T), CH, CORNICE, TRIM))
        p.append(L.box((0.26, 7.8, 0.30), (-3.0, 0, CH - 0.10), mat_name=CEIL, bevel=0.02, segs=2))
    else:
        ceiling(p, (STAIR_X, -3.0, -4.0, 4.0), CH, CEIL, [], [-1.33, 1.33])
        ceiling(p, (-X, STAIR_X, STAIR_Z, 4.0), CH, CEIL)
        p.append(strip("n", STAIR_X, -3.0, 4.0 - T, CH, CORNICE, TRIM))
        p.append(strip("s", -X, -3.0, 4.0 - T, CH, CORNICE, TRIM))
        p.append(strip("w", -4.0 + T, -STAIR_Z, X, CH, CORNICE, TRIM))


def _edges(p):
    """Cantells del forjat a l'atri i al forat de l'escala (plantes altes)."""
    prof = [(-0.05, -0.25), (0.02, -0.25), (0.03, -0.17), (0.055, -0.13), (0.055, -0.06), (0.075, -0.03), (0.075, 0.028), (-0.05, 0.028)]
    p.append(strip("w", -4.0 + T, 4.0 - T, 3.0, 0.0, prof, MARBLE, -1))
    p.append(strip("e", -STAIR_Z, 4.0 - T, STAIR_X, 0.0, prof, MARBLE, -1))
    p.append(strip("n", -X, STAIR_X, -STAIR_Z, 0.0, prof, MARBLE, 1))
    for face, a, b in (("n", STAIR_X, 3.0), ("s", STAIR_X, 3.0), ("e", -4.0 + T, 4.0 - T)):
        o = 3.0 - T if face == "e" else 4.0 - T
        lo = -3.0 if face != "e" else a
        p.append(strip(face, lo, b - (T if face != "e" else 0), o, 0.0, [(-0.01, -0.22), (0.03, -0.22), (0.05, -0.12), (0.05, 0.0), (0.08, 0.03), (0.08, 0.07), (-0.01, 0.09)], TRIM, -1))
    balustrade(p, (-3.0, -3.86, 0.03), (-3.0, 3.86, 0.03), IRON, WOOD, 1.05, 0.128, (0.0, 0.25, 0.5, 0.75, 1.0))


def floor(kind):
    p = building()
    L.AO_MIN_VALUE = 0.86
    ground, top = kind == 0, kind == 3
    side = [(-5.5, -3.5), (5.0, 7.0)]
    _outer(p, ground, kind * 4)
    if ground:
        _partitions(p, True, [(-1.5, 1.5), (6.0, 8.0)], [(-2.0, 2.0)], [(-1.5, 1.5)])
    else:
        _partitions(p, False, [(5.0, 7.0)] if top else side, side, [])
        _edges(p)
    _ceilings(p, top)
    if top:
        balustrade(p, (-X + 0.05, -STAIR_Z, 0.03), (STAIR_X, -STAIR_Z, 0.03), IRON, WOOD, 1.05, 0.128, (0.0, 0.5, 1.0))
    return finish(p, "RB_TownHallFloor" + "AB_C"[kind])


def stairs():
    """Un tram: sota de volta de guix, graons de marbre i barana de forja."""
    p = building()
    L.AO_MIN_VALUE = 0.86
    n, rise, run = 9, 0.38, 0.5
    pts = []
    for i in range(n):
        y0 = -0.5 + run * i
        pts += [(y0, rise * i), (y0, rise * (i + 1))]
    pts += [(4.0, rise * n), (4.0, 3.60), (4.13, 3.60), (4.13, rise * n - 0.30), (-0.5 + 0.55, 0.0)]
    pts = [pts[0]] + pts[1:]
    p.append(loft([[(x, y, z) for y, z in pts] for x in (-X - 0.02, STAIR_X)], "Tram", TRIM))
    for i in range(n + 1):
        top, y = rise * (i + 1), -0.5 + run * i
        if i < n:
            p.append(L.box((4.16, run + 0.045, 0.045), (-7.94, y + run / 2 - 0.02, top - 0.012), mat_name=MARBLE, bevel=0.012, segs=2))
        p.append(L.box((4.10, 0.024, rise - 0.05), (-7.945, y - 0.008, top - rise / 2 - 0.005), mat_name=TRIM if i % 2 else TRIM, bevel=0.0, segs=1))
        p.append(L.box((3.6, 0.014, rise * 0.52), (-7.945, y - 0.020, top - rise / 2 - 0.005), mat_name=TILE, bevel=0.0, segs=1))
    # Gualdera calada que segueix els graons
    for i in range(n):
        top, y = rise * (i + 1), -0.5 + run * i
        p.append(L.lathe([(0, 0), (0.055, 0), (0.05, 0.012), (0.02, 0.018), (0.028, 0.03), (0, 0.034)], mat_name=TRIM, segments=12, loc=(STAIR_X, y + run / 2, top - 0.16), rot=(0, pi / 2, 0), angle=35))
    balustrade(p, (STAIR_X - 0.05, -0.36, 0.42), (STAIR_X - 0.05, 3.95, 3.72), IRON, WOOD, 1.0, 0.125, (0.0, 1.0))
    return finish(p, "RB_TownHallStairs")


def skylight():
    """Lluerna de ferro a quatre vessants sobre l'atri (origen al nivell del sostre)."""
    p = building()
    a, b, h, r = 3.0, 4.0, 1.35, 2.0
    for face, o, half in (("n", b, a), ("s", b, a), ("e", a, b), ("w", a, b)):
        p.append(fbox(face, 0, o + 0.11, 0.14, 2 * half + 0.5, 0.24, 0.86, CEIL, 0.0))
        p.append(strip(face, -half - 0.02, half + 0.02, o, 0.50, [(-0.01, -0.12), (0.05, -0.10), (0.09, 0.0), (0.09, 0.06), (-0.01, 0.06)], TRIM))
    z = 0.56
    ridge = [(0, -r), (0, r)]
    quads = [[(-a, -b), (-a, b), ridge[1], ridge[0]], [(a, b), (a, -b), ridge[0], ridge[1]], [(-a, b), (a, b), ridge[1]], [(a, -b), (-a, -b), ridge[0]]]
    bm = bmesh.new()
    for q in quads:
        f = bm.faces.new([bm.verts.new((x * 1.03, y * 1.03, z + 0.03 + (h if (x, y) in ridge else 0))) for x, y in q])
        f.normal_update()
        if f.normal.z > 0:
            f.normal_flip()
    p.append(new_object(bm, "Vidres", GLASS))

    def bar(q0, q1, w=0.05, d=0.07):
        p.append(L.bar3((q0[0], q0[1], q0[2]), (q1[0], q1[1], q1[2]), w, d, IRON, 0.006))
    R0, R1 = (0, -r, z + h), (0, r, z + h)
    bar(R0, R1, 0.09, 0.11)
    for x, y, q in ((-a, -b, R0), (a, -b, R0), (-a, b, R1), (a, b, R1)):
        bar((x, y, z), q, 0.08, 0.10)
    for i in range(1, 12):
        y = -b + 2 * b * i / 12
        t = min(1.0, (b - abs(y)) / (b - r))
        for s in (-1, 1):
            bar((s * a, y, z), (s * a * (1 - t), y, z + h * t))
    for i in range(1, 8):
        x = -a + 2 * a * i / 8
        t = 1 - abs(x) / a
        for s in (-1, 1):
            bar((x, s * b, z), (x, s * (b - (b - r) * t), z + h * t))
    for t in (0.34, 0.67):
        x, y, q = a * (1 - t), b - (b - r) * t, z + h * t
        for s in (-1, 1):
            bar((s * x, -y, q), (s * x, y, q), 0.035, 0.05)
            bar((-x, s * y, q), (x, s * y, q), 0.035, 0.05)
    for y in (-2.0, 0.0, 2.0):
        bar((-a, y, z + 0.02), (a, y, z + 0.02), 0.035, 0.05)
    return finish(p, "RB_TownHallSkylight")


ASSETS = {"RB_TownHallFloorA": lambda: floor(0), "RB_TownHallFloorB": lambda: floor(1), "RB_TownHallFloorC": lambda: floor(3),
          "RB_TownHallStairs": stairs, "RB_TownHallSkylight": skylight}
_ = (cos, sin, place)
