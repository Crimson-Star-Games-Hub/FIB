"""Interior art déco de la mansió: un model per ala i planta.

La planta és la de `fib/scripts/art_deco_builder.gd`: aquí només hi ha el que es
veu, i les col·lisions són allà.
"""
import bmesh

import mansion_builder_lib as L
from pilot_car import new_object
from pilot_deco_kit import (BLACK, BRASS, BRONZE, BURL, FANS, GLOW, LILIES, MIRROR, PAINT, PLASTER, SCALES, STONE, TILE, WOOD, cells, crown, fan,
                            field, free_spans, noble, rail, shell, side_of)
from pilot_facade import building, fbox, finish
from pilot_room_kit import CAP, CORNICE, SKIRT, ceiling, ring_strip, strip


def stairs(p):
    """Escala de 14 graons: marbre, cantonera de llautó, catifa i ampits."""
    n, rise, run, w = 14, 0.5, 0.5, 10.0
    carpet = []
    for i in range(n):
        top, zf = rise * (i + 1), 2.0 - run * i
        y = -(zf - run / 2)
        p.append(L.box((w, run + 0.03, 0.06), (0, y - 0.015, top - 0.03), mat_name=BLACK, bevel=0.010, segs=2))
        for s in (-1, 1):
            p.append(L.box((3.46, 0.03, rise - 0.055), (s * 3.24, y - run / 2 + 0.02, top - rise / 2 - 0.03), mat_name=STONE, bevel=0.0, segs=1))
            p.append(L.box((3.30, 0.010, 0.016), (s * 3.24, y - run / 2 + 0.003, top - 0.42), mat_name=BRASS, bevel=0.0, segs=1))
        p.append(L.box((w, 0.05, 0.007), (0, y - run / 2 + 0.03, top + 0.001), mat_name=BRASS, bevel=0.0, segs=1))
        f = y - run / 2 - 0.015
        carpet += [(f + 0.020, top - rise + 0.012), (f + 0.004, top - 0.055), (f - 0.014, top - 0.030), (f - 0.010, top + 0.004), (f + 0.018, top + 0.013)]
        # Barra que subjecta la catifa
        p.append(L.bar3((-1.52, y + run / 2 - 0.045, top + 0.022), (1.52, y + run / 2 - 0.045, top + 0.022), 0.018, 0.018, BRASS, 0.004))
    carpet.append((5.0, 7.012))
    for half, lift, mat in ((1.40, 0.0, "MAT_ManRunner"), (1.50, -0.004, "MAT_ManRunnerEdge")):
        quads = []
        for (y0, h0), (y1, h1) in zip(carpet, carpet[1:]):
            quads.append([(-half, y0 - lift, h0 + lift), (half, y0 - lift, h0 + lift), (half, y1 - lift, h1 + lift), (-half, y1 - lift, h1 + lift)])
        bm = bmesh.new()
        for q in quads:
            bm.faces.new([bm.verts.new(v) for v in q])
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0005)
        obj = new_object(bm, "Catifa", mat)
        m = obj.modifiers.new("Gruix", "SOLIDIFY")
        m.thickness = 0.008
        L._apply_mods(obj)
        L._shade(obj, 60.0)
        p.append(obj)
    # Ampits massissos esglaonats, de dos en dos graons
    for s in (-1, 1):
        for k in range(7):
            top, zc = 1.0 * (k + 1), 2.0 - 1.0 * k - 0.5
            p.append(L.box((0.36, 1.0, top + 0.42), (s * 5.12, -zc, (top + 0.42) / 2), mat_name=STONE, bevel=0.0, segs=1))
            p.append(L.box((0.46, 1.06, 0.09), (s * 5.12, -zc, top + 0.465), mat_name=BLACK, bevel=0.012, segs=2))
            p.append(L.box((0.385, 1.02, 0.018), (s * 5.12, -zc, top + 0.36), mat_name=BRASS, bevel=0.0, segs=1))
        # Peu de l'escala amb llanterna
        p.append(L.box((0.62, 0.62, 1.70), (s * 5.12, -2.32, 0.85), mat_name=BLACK, bevel=0.016, segs=2))
        for g, z, h, m in ((0.74, 0.12, 0.24, BLACK), (0.70, 1.72, 0.07, BLACK), (0.64, 1.60, 0.025, BRASS), (0.54, 1.79, 0.08, BRONZE)):
            p.append(L.box((g, g, h), (s * 5.12, -2.32, z), mat_name=m, bevel=0.010, segs=2))
        for k, (g, h) in enumerate(((0.40, 0.42), (0.29, 0.17), (0.18, 0.12))):
            z = 1.83 + sum((0.42, 0.17, 0.12)[:k])
            p.append(L.box((g, g, h - 0.015), (s * 5.12, -2.32, z + h / 2), mat_name="MAT_FnGlobe", bevel=0.010, segs=2))
            p.append(L.box((g + 0.05, g + 0.05, 0.022), (s * 5.12, -2.32, z + h - 0.006), mat_name=BRONZE, bevel=0.004, segs=1))
            for a in (-1, 1):
                for b in (-1, 1):
                    p.append(L.box((0.022, 0.022, h), (s * 5.12 + a * g / 2, -2.32 + b * g / 2, z + h / 2), mat_name=BRONZE, bevel=0.0, segs=1))


VEST, HALL = (-13.5, 13.5, -4.5, 21.5), (-13.5, 13.5, 22.5, 27.5)
VOID = (-14.0, 14.0, -5.0, 22.0)
MARBLED = dict(grand=True, wall=STONE, dado="stone", fields="stone", reed=BLACK, trim=BLACK, inner=BURL, cornice=0.46, casing=BLACK, cloth="MAT_FnVelvetGreen")


def mirror(ops):
    flip = {"e": "w", "w": "e", "n": "n", "s": "s"}
    return [(flip[s], -c if s in "ns" else c, w, a, b, k) for s, c, w, a, b, k in ops]


def flip_rect(r):
    return (-r[1], -r[0], r[2], r[3])


def vestibule():
    p = building()
    L.AO_MIN_VALUE = 0.86
    ops = [("w", 1, 5, 0, 5, "door"), ("w", 13.5, 5, 0, 5, "door"), ("e", 1, 5, 0, 5, "door"), ("e", 13.5, 5, 0, 5, "door"), ("s", 0, 16, 0, 5, "door")]
    noble(p, VEST, 0.0, 6.0, ops, MARBLED)
    # Cornisa, gola de llum i front estriat del forjat de la galeria
    crown(p, VEST, 5.90, PLASTER)
    p.append(ring_strip(VEST, 5.93, [(-0.03, 0.0), (0.20, 0.0), (0.20, 0.035), (-0.03, 0.035)], GLOW))
    p.append(ring_strip(VOID, 6.0, [(-0.02, -0.02), (0.30, -0.02), (0.30, 0.16), (0.10, 0.20), (0.10, 0.80), (0.16, 0.86), (0.16, 0.93), (0.24, 0.96), (0.24, 1.02), (-0.02, 1.02)], WOOD))
    for h in (0.24, 0.74):
        p.append(ring_strip(VOID, 6.0, [(0.09, h), (0.112, h), (0.112, h + 0.02), (0.09, h + 0.02)], BRASS))
    for side in "nsew":
        o, a, b = side_of(VOID, side)
        n = round((b - a) / 2.0)
        for i in range(n):
            u = a + (b - a) * (i + 0.5) / n
            if side == "n" and abs(u) < 5.3:
                continue
            for k in (-1, 0, 1):
                p.append(fbox(side, u + k * 0.09, o - 0.115, 6.51, 0.045, 0.05, 0.40, BRASS if k == 0 else WOOD, 0.004))
    hall_ops = [("n", 0, 16, 0, 5, "door"), ("s", -8.5, 7, 1.2, 5.2, "drape"), ("s", 8.5, 7, 1.2, 5.2, "drape"), ("s", 0, 5.6, 0, 4.6, "door")]
    noble(p, HALL, 0.0, 6.0, hall_ops, MARBLED)
    crown(p, HALL, 5.72, PLASTER)
    cells(p, -13.2, 22.8, 11, 2, 2.4, 2.2, 5.70, PLASTER, border=HALL)
    entrance(p)
    return finish(p, "AD_MansionHall")


def grand_stairs():
    p = building()
    L.AO_MIN_VALUE = 0.86
    stairs(p)
    for a, b in (((-13.95, 5.0), (-5.35, 5.0)), ((5.35, 5.0), (13.95, 5.0)), ((-14.0, -22.0), (14.0, -22.0)), ((-14.0, 5.0), (-14.0, -22.0)), ((14.0, 5.0), (14.0, -22.0))):
        rail(p, a, b, 7.0)
    return finish(p, "AD_MansionStairs")


def entrance(p):
    """Porta principal vista des de dins: dues fulles de noguera i llautó."""
    o = 27.5
    for s in (-1, 1):
        u = s * 1.295
        p.append(fbox("s", u, o + 0.33, 2.2, 2.57, 0.10, 4.4, WOOD, 0.010))
        field(p, "s", u, 2.55, 2.05, 3.0, o + 0.275, WOOD, BURL)
        field(p, "s", u, 0.58, 2.05, 0.72, o + 0.275, WOOD, BURL)
        fan(p, "s", u, 1.25, 0.86, o + 0.268, BRASS, 11, 0.022)
        for k in range(5):
            p.append(fbox("s", u + (k - 2) * 0.17, o + 0.265, 3.05, 0.035, 0.022, 1.45 - abs(k - 2) * 0.28, BRASS, 0.004))
        p.append(fbox("s", s * 0.14, o + 0.21, 2.0, 0.045, 0.05, 1.10, BRASS, 0.012))
        for z in (1.55, 2.45):
            p.append(fbox("s", s * 0.14, o + 0.25, z, 0.07, 0.07, 0.07, BRASS, 0.010))
    p.append(fbox("s", 0, o + 0.27, 2.2, 0.05, 0.05, 4.4, BRASS, 0.008))


def banquet(east):
    """Menjador de gala (oest) o saló de ball (est): la mateixa caixa."""
    p = building()
    L.AO_MIN_VALUE = 0.86
    rect = (-33.5, -14.5, -4.5, 27.5)
    ops = [("e", 1, 5, 0, 5, "door"), ("e", 13.5, 5, 0, 5, "door"), ("n", -25.5, 3, 0, 4.5, "door"), ("s", -24, 8, 1.2, 5.2, "drape")]
    ops += [("w", z, 6, 1.2, 5.2, "drape") for z in (0, 10, 20)]
    if east:
        rect, ops = flip_rect(rect), mirror(ops)
        style = dict(grand=True, wall=PLASTER, dado="stone", fields="stone", reed=PLASTER, trim=PLASTER, inner=MIRROR, cornice=0.46, casing=BLACK, cloth="MAT_FnVelvetGold")
        noble(p, rect, 0.0, 6.0, ops, style)
        cells(p, 15.0, -3.6, 5, 8, 3.6, 3.6, 5.70, PLASTER, border=rect)
    else:
        style = dict(grand=True, wall=FANS, dado="high", fields="high", trim=WOOD, cornice=0.46, casing=WOOD, cloth="MAT_FnVelvetGreen")
        noble(p, rect, 0.0, 6.0, ops, style)
        cells(p, -32.375, -4.125, 5, 9, 3.25, 3.25, 5.70, PLASTER, border=rect)
    crown(p, rect, 5.72, PLASTER)
    return finish(p, "AD_MansionBallroom" if east else "AD_MansionBanquet")


SERVICE = dict(grand=False, wall=PAINT, portal=PAINT, casing=PAINT)


def service():
    """Cuina, rebost i passadís: rajola blanca, pintura i bigues."""
    p = building()
    L.AO_MIN_VALUE = 0.86
    kitchen = [("s", -25.5, 3, 0, 4.5, "door"), ("e", -23, 2, 0, 4.5, "door"), ("n", -23, 6, 1.2, 5.2, "win"), ("w", -25, 6, 2.6, 5.0, "win")]
    rooms = [((-33.5, -3.5, -32.5, -5.5), kitchen, [-28.5, -23.5, -18.5, -13.5, -8.5], [-23.5, -14.5]),
             ((3.5, 33.5, -32.5, -5.5), mirror(kitchen), [28.5, 23.5, 18.5, 13.5, 8.5], [-23.5, -14.5]),
             ((-2.5, 2.5, -32.5, -5.5), [("w", -23, 2, 0, 4.5, "door"), ("e", -23, 2, 0, 4.5, "door"), ("n", 0, 2, 0, 4.5, "door")], [], [-28, -23, -18, -13, -8.5])]
    for rect, ops, bx, bz in rooms:
        shell(p, rect, 0.0, 6.0, ops, PAINT, SERVICE)
        low = [q for q in ops if q[5] == "door"]
        for side in "nsew":
            o, _, _ = side_of(rect, side)
            for a, b in free_spans(rect, side, low, 0.0):
                for u0, u1, top in tile_runs(rect, side, ops, a, b):
                    p.append(fbox(side, (u0 + u1) / 2, o - 0.004, top / 2, u1 - u0, 0.022, top, TILE, 0.0))
                p.append(strip(side, a, b, o - 0.012, 0.0, SKIRT, BLACK))
        ceiling(p, rect, 5.96, PLASTER, bx, bz, 0.34, 0.30)
        p.append(ring_strip(rect, 5.94, CORNICE, PLASTER))
    return finish(p, "AD_MansionService")


def tile_runs(rect, side, ops, a, b):
    """Sòcol de rajola de 2 m que s'atura sota l'ampit de les finestres."""
    cuts = []
    for s, c, w, sill, top, kind in ops:
        if s == side and kind != "door" and sill < 2.0:
            u = c if side in "ns" else -c
            cuts.append((u - w / 2 - 0.17, u + w / 2 + 0.17, sill - 0.06))
    out, cur = [], a
    for c0, c1, t in sorted(cuts):
        if c1 <= a or c0 >= b:
            continue
        if c0 > cur:
            out.append((cur, c0, 2.0))
        out.append((max(c0, a), min(c1, b), t))
        cur = c1
    if b > cur:
        out.append((cur, b, 2.0))
    return out


GALLERY = (-16.5, 16.5, -7.5, 27.5)


def gallery():
    p = building()
    L.AO_MIN_VALUE = 0.86
    z, h = 7.0, 6.0
    ops = [("n", 0, 6, 0, 4.5, "door"), ("s", 0, 16, 1, 5, "drape")] + [(s, c, 2, 0, 4.5, "door") for s in "ew" for c in (2, 13)]
    noble(p, GALLERY, z, h, ops, MARBLED)
    crown(p, GALLERY, 12.62, PLASTER)
    cells(p, -16.5, -5.6667, 11, 9, 3.0, 3.3333, 12.60, PLASTER, rise=0.36, rib=0.20, border=GALLERY)
    # Passadís de l'ala nord
    corr = (-2.5, 2.5, -32.5, -8.5)
    noble(p, corr, z, h, [("s", 0, 6, 0, 4.5, "door"), ("w", -21, 2, 0, 4.5, "door"), ("e", -21, 2, 0, 4.5, "door")], dict(MARBLED, wall=SCALES, dado="wood", fields="none"))
    crown(p, corr, 12.62, PLASTER)
    cells(p, -2.4, -32.4, 2, 10, 2.4, 2.38, 12.60, PLASTER, border=corr)
    return finish(p, "AD_MansionGallery")


def suites(east):
    """Despatx i habitacions de l'ala oest, o les quatre de l'ala est."""
    p = building()
    L.AO_MIN_VALUE = 0.86
    z, h = 7.0, 6.0
    north = [("e", -21, 2, 0, 4.5, "door"), ("n", -23, 6, 1, 5, "drape"), ("w", -21, 6, 1, 5, "drape")]
    side_n = [("e", 2, 2, 0, 4.5, "door"), ("w", -2, 4, 1, 5, "drape"), ("w", 2, 2, 0, 4.5, "door")]
    side_s = [("e", 13, 2, 0, 4.5, "door"), ("w", 13, 2, 0, 4.5, "door"), ("w", 20, 4, 1, 5, "drape"), ("s", -23, 6, 1, 5, "drape")]
    room = dict(grand=True, dado="wood", fields="none", trim=WOOD, cornice=0.4, casing=WOOD, portal=WOOD)
    rects = [((-33.5, -17.5, -7.5, 8.5), side_n, SCALES, "MAT_FnVelvetGold"), ((-33.5, -17.5, 9.5, 27.5), side_s, LILIES, "MAT_FnVelvetGreen")]
    if east:
        rects = [(flip_rect(r), mirror(o), LILIES if w == SCALES else FANS, c) for r, o, w, c in rects]
        rects.append(((3.5, 17.5, -32.5, -8.5), [("w", -21, 2, 0, 4.5, "door"), ("e", -21, 2, 0, 4.5, "door")], FANS, None))
        rects.append(((18.5, 33.5, -32.5, -8.5), [("w", -21, 2, 0, 4.5, "door"), ("n", 23, 6, 1, 5, "win"), ("e", -21, 6, 1, 5, "drape")], SCALES, "MAT_FnVelvetGold"))
    else:
        office = (-33.5, -3.5, -32.5, -8.5)
        noble(p, office, z, h, north, dict(room, wall=SCALES, dado="high", fields="high", cloth="MAT_FnVelvetGreen"))
        crown(p, office, 12.62, WOOD)
        cells(p, -33.0, -32.1, 9, 7, 3.2222, 3.3143, 12.60, WOOD, border=office)
    for rect, ops, paper, cloth in rects:
        noble(p, rect, z, h, ops, dict(room, wall=paper, cloth=cloth))
        for side in "nsew":
            o, _, _ = side_of(rect, side)
            for a, b in free_spans(rect, side, ops, 0.45):
                p.append(strip(side, a, b, o, z + 4.05, CAP, WOOD))
        crown(p, rect, 12.62, PLASTER)
        x0, x1, z0, z1 = rect
        cells(p, x0 + 1.2, z0 + 1.2, 1, 1, x1 - x0 - 2.4, z1 - z0 - 2.4, 12.60, PLASTER, rib=0.10, rise=0.36, border=rect)
    return finish(p, "AD_MansionSuites" + ("East" if east else "West"))


ASSETS = {"AD_MansionHall": vestibule, "AD_MansionStairs": grand_stairs, "AD_MansionBanquet": lambda: banquet(False), "AD_MansionBallroom": lambda: banquet(True),
          "AD_MansionService": service, "AD_MansionGallery": gallery, "AD_MansionSuitesWest": lambda: suites(False), "AD_MansionSuitesEast": lambda: suites(True)}
