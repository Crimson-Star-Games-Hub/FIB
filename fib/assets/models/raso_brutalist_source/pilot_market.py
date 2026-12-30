"""El mercat d'El Raso: l'antiga gasolinera dels seixanta i les seves parades.

Davant cap a -Y; Godot gira la botiga 180° i els sortidors 90°.
"""
from math import cos, pi, radians, sin, tau
from random import Random

import bmesh

import mansion_builder_lib as L
from mansion_builder_lib import bar3, box, cylinder, lathe, sphere, torus
from pilot_car import loft, new_object
from pilot_facade import blind, building, fbox, finish, grille, wall, window
from pilot_hospital import text
from pilot_houses import aircon, dado, downpipe, volume
from pilot_props import tube
from pilot_yard import OLD_WOOD, WOOD, rrect, slats

IRON, RUST, DARK, CANVAS = "MAT_Iron", "MAT_Rust", "MAT_Charcoal", "MAT_CanvasTarp"
CREAM, RED, TEAL, BOARD = "MAT_FrameWhite", "MAT_PaintRedFaded", "MAT_PaintTeal", "MAT_BoardConcrete"
SHEET, TRIM = "MAT_SheetRusty", "MAT_TrimConcrete"
TOMATO, LEAF, ORANGE, EARTH = "MAT_FruitRed", "MAT_FruitGreen", "MAT_FruitOrange", "MAT_FruitEarth"


# --- Marquesina -------------------------------------------------------------
def canopy():
    """Llosa prima de cantells rodons sobre quatre pilars acampanats."""
    p = building()
    L.AO_MIN_VALUE = 0.88
    p.append(loft([rrect(9.95, 7.45, 1.0, 4.66, 6), rrect(10.34, 7.84, 1.2, 4.74, 6), rrect(10.40, 7.90, 1.2, 4.84, 6),
                   rrect(10.40, 7.90, 1.2, 5.30, 6), rrect(10.26, 7.76, 1.1, 5.36, 6), rrect(10.10, 7.60, 1.0, 5.36, 6),
                   rrect(10.06, 7.56, 1.0, 5.20, 6)], "Llosa", BOARD))
    p.append(loft([rrect(10.415, 7.915, 1.2, z, 6) for z in (4.92, 5.12)], "Faixa", RED))
    p.append(loft([rrect(10.412, 7.912, 1.2, z, 6) for z in (5.17, 5.21)], "Filet", CREAM))
    # Fals sostre de planxa: n'han caigut unes quantes i es veu l'entramat.
    nx, ny, rng = 10, 7, Random(12)
    gone = {(1, 5), (2, 5), (2, 4), (6, 1), (7, 1), (8, 4), (4, 6), (0, 2)}
    for i in range(nx):
        for k in range(ny):
            cx, cy = -9.7 + 19.4 * (i + 0.5) / nx, -7.2 + 14.4 * (k + 0.5) / ny
            if (i, k) in gone:
                p.append(box((1.94, 0.05, 0.05), (cx, cy + rng.uniform(-0.4, 0.4), 4.635), mat_name=RUST, bevel=0.0))
                continue
            tilt = rng.uniform(-0.006, 0.006)
            p.append(box((1.92, 2.035, 0.02), (cx, cy, 4.625), (tilt, tilt * 0.6, 0), CREAM, 0.0))
    # Una planxa penja d'un costat.
    p.append(box((1.9, 2.0, 0.018), (-9.7 + 19.4 * 0.25 + 0.06, 3.0, 4.30), (0, radians(19), 0), SHEET, 0.0))
    p.append(box((1.99, 14.3, 0.012), (-5.8, 0, 4.652), mat_name=DARK, bevel=0.0))
    for sx in (-8.0, 8.0):
        for sy in (-6.5, 6.5):
            p.append(lathe([(0.0, 0.10), (0.47, 0.10), (0.47, 0.28), (0.44, 0.31), (0.27, 0.31), (0.25, 1.2), (0.24, 3.3), (0.27, 3.75),
                            (0.40, 4.15), (0.66, 4.45), (0.98, 4.62), (0.0, 4.64)], BOARD, 28, (sx, sy, 0)))
            p.append(lathe([(0.0, 0.33), (0.276, 0.33), (0.264, 1.05), (0.0, 1.05)], RED, 28, (sx, sy, 0)))
            p.append(lathe([(0.0, 1.10), (0.262, 1.10), (0.261, 1.16), (0.0, 1.16)], CREAM, 28, (sx, sy, 0)))
    p.append(tube([(8.0, 6.16, 4.5), (8.0, 6.19, 4.0), (8.0, 6.21, 0.2)], 0.04, "MAT_DownpipeZinc", 3, 10))
    for i, x in enumerate((-5.0, 0.0, 5.0)):
        for k, y in enumerate((-3.2, 3.2)):
            lit = (i, k) in ((1, 0), (2, 1), (0, 0))
            sag = 0.10 if (i, k) == (1, 1) else 0.0
            p.append(box((2.2, 0.36, 0.09), (x, y, 4.555 - sag), (0, sag, 0), CREAM, 0.012, segs=1))
            for d in (-0.08, 0.08):
                p.append(cylinder(0.022, 1.95, (x, y + d, 4.488 - sag), (0, radians(90) + sag, 0), "MAT_ColdLight" if lit else "MAT_CarLens", 8))
    return finish(p, "RB_ServiceCanopy")


# --- Botiga -----------------------------------------------------------------
def shop():
    """Botiga i taller: aparador tapiat a mitges, persianes i coberta plana."""
    p = building()
    ox, oy, h = 5.75, 4.35, 3.80
    front = [(0.0, 1.36, 2.0, 2.40), (-3.45, 1.80, 3.3, 1.75), (3.45, 1.85, 1.9, 1.45)]
    gate = (0.4, 1.56, 3.6, 2.80)
    west = [(-2.0, 2.1, 1.3, 1.1), (2.0, 2.1, 1.3, 1.1)]
    back = [(-3.2, 1.30, 1.05, 2.28), (1.2, 2.75, 2.4, 0.62)]
    volume(p, -ox, ox, -oy, oy, h, {"s": front, "e": [gate], "w": west, "n": back}, t=0.34)
    p.append(box((12.1, 9.3, 0.15), (0, 0, 0.075), mat_name=TRIM, bevel=0.025))
    # Entrada amb la persiana baixada
    p.append(fbox("s", 0, oy - 0.30, 1.36, 1.98, 0.03, 2.38, DARK, 0.0))
    p.append(blind("s", 0, oy - 0.20, 2.54, 1.92, 2.30, SHEET, 0.10))
    p.append(fbox("s", 0, oy - 0.19, 0.25, 1.92, 0.07, 0.10, RUST, 0.006))
    for s in (-1, 1):
        p.append(fbox("s", s * 0.97, oy - 0.17, 1.36, 0.07, 0.10, 2.38, IRON, 0.0))
    # Aparador: vidres, un de trencat amb taulons, i ampit de terratzo
    u, z, w, hh = front[1]
    window(p, "s", u, z, w, hh, oy - 0.24, frame=IRON, cols=3, rows=1, sill=BOARD, bar=0.06)
    rng = Random(8)
    for i in range(5):
        p.append(fbox("s", u + 1.08, oy - 0.165 + 0.004 * (i % 2), z - 0.68 + i * 0.33, 1.16, 0.022, 0.27 + rng.uniform(-0.03, 0.02), WOOD, 0.004))
    p.append(fbox("s", u - 0.55, oy - 0.222, z + 0.25, 0.62, 0.010, 0.80, "MAT_ShelterPoster", 0.0))
    u, z, w, hh = front[2]
    window(p, "s", u, z, w, hh, oy - 0.24, frame=IRON, cols=2, rows=2, sill=BOARD)
    for t, tilt in ((0.40, 0.05), (-0.02, -0.07), (-0.42, 0.03)):
        obj = fbox("s", u, oy + 0.022, z + t, 2.25, 0.028, 0.20, OLD_WOOD, 0.005)
        obj.rotation_euler = (0, tilt, 0)
        p.append(obj)
    # Faixa del rètol i ràfec de la coberta
    p.append(fbox("s", -1.6, oy + 0.17, 3.20, 8.0, 0.34, 0.66, CREAM, 0.02))
    for k in (-1, 1):
        p.append(fbox("s", -1.6, oy + 0.18, 3.20 + k * 0.30, 8.06, 0.37, 0.07, RED, 0.008))
    p.append(loft([rrect(6.30, 4.80, 0.25, 3.72, 3), rrect(6.42, 4.95, 0.25, 3.80, 3), rrect(6.42, 4.95, 0.25, 4.14, 3),
                   rrect(6.26, 4.79, 0.20, 4.16, 3), rrect(6.24, 4.77, 0.20, 4.06, 3)], "Coberta", BOARD))
    p.append(box((12.3, 9.4, 0.03), (0, 0, 4.075), mat_name="MAT_AsphaltRoof", bevel=0.0))
    # Taller: persiana ampla, mig rovellada
    u, z, w, hh = gate
    p.append(fbox("e", u, ox - 0.30, z, w - 0.02, 0.03, hh - 0.02, DARK, 0.0))
    p.append(blind("e", u, ox - 0.19, z + hh / 2, w - 0.10, hh - 0.10, SHEET, 0.12))
    p.append(fbox("e", u, ox - 0.18, z - hh / 2 + 0.10, w - 0.10, 0.08, 0.12, RUST, 0.006))
    p.append(fbox("e", u, ox + 0.02, z + hh / 2 + 0.14, w + 0.5, 0.20, 0.26, BOARD, 0.02))
    for u, z, w, hh in west:
        window(p, "w", u, z, w, hh, ox - 0.24, frame=CREAM, cols=2, rows=1, sill=BOARD)
        grille(p, "w", u, ox + 0.05, z, w + 0.08, hh + 0.12)
    u, z, w, hh = back[0]
    p.append(fbox("n", u, oy - 0.20, z, w - 0.02, 0.05, hh - 0.02, SHEET, 0.004))
    for t in (-0.8, 0.0, 0.8):
        p.append(fbox("n", u, oy - 0.165, z + t, w - 0.16, 0.03, 0.09, RUST, 0.004))
    u, z, w, hh = back[1]
    window(p, "n", u, z, w, hh, oy - 0.24, frame=IRON, cols=4, rows=1, sill=BOARD)
    for face, a, b, o in (("s", -ox, -1.05, oy), ("s", 1.05, ox, oy), ("n", -2.62, ox, oy), ("n", -ox, -3.78, oy),
                          ("w", -oy, oy, ox), ("e", -oy, -1.45, ox), ("e", 2.25, oy, ox)):
        dado(p, face, a, b, o, 0.72)
    downpipe(p, "n", 5.3, oy, 3.7)
    downpipe(p, "w", -3.9, ox, 3.7)
    aircon(p, "n", 3.6, oy, 2.7)
    # Coberta: extractor, badalot i tub
    p.append(box((1.5, 1.0, 0.55), (-4.2, 2.2, 4.42), mat_name=SHEET, bevel=0.02))
    p.append(lathe([(0.0, 4.08), (0.20, 4.08), (0.20, 4.62), (0.34, 4.66), (0.34, 4.74), (0.10, 4.90), (0.0, 4.90)], "MAT_DownpipeZinc", 18, (-4.2, -1.6, 0)))
    p.append(cylinder(0.05, 1.1, (-5.3, 0.4, 4.6), mat_name=RUST, segments=10))
    return finish(p, "RB_ServiceShop")


# --- Tòtem i sortidor -------------------------------------------------------
def _flip(obj):
    obj.rotation_euler.z += pi
    obj.location.x, obj.location.y = -obj.location.x, -obj.location.y
    return obj


def totem():
    """Rètol de preus: caixó arrodonit sobre dos pals, amb plafons solts."""
    p = building()
    p.append(box((2.0, 1.1, 0.36), (0, 0, 0.18), mat_name=TRIM, bevel=0.03))
    for s in (-1, 1):
        p.append(cylinder(0.065, 5.9, (s * 0.72, 0, 3.2), mat_name="MAT_LampPaint", segments=16))
        p.append(box((0.26, 0.26, 0.03), (s * 0.72, 0, 0.375), mat_name=RUST, bevel=0.004, segs=1))
    head = [(x, z) for x, z, _ in rrect(0.98, 0.66, 0.30, 0.0, 6)]
    for grow, half, mat in ((1.0, 0.15, RED), (0.93, 0.165, CREAM)):
        p.append(loft([[(x * grow, y, 5.45 + z * grow) for x, z in head] for y in (-half, half)], "Caixo", mat))
    rows = [("SUPER", "11_", RED), ("NORMAL", "_8", CREAM), ("GASOLEO", "7_4", CREAM), ("ACEITE", "", CREAM)]
    for flip in (False, True):
        keep = _flip if flip else (lambda o: o)
        p.append(keep(text("GASOLINA", 0.27, (0, -0.168, 5.60), RED, 0.006)))
        p.append(keep(box((1.25, 0.012, 0.05), (0, -0.168, 5.34), mat_name=TEAL, bevel=0.0)))
        p.append(keep(text("24 HORAS", 0.17, (0, -0.168, 5.16), TEAL, 0.006)))
        for i, (name, price, tone) in enumerate(rows):
            if flip and i == 2:
                continue
            z = 4.40 - i * 0.56
            p.append(keep(box((1.24, 0.07, 0.48), (0, -0.055, z), mat_name=tone, bevel=0.012, segs=1)))
            p.append(keep(text(name, 0.115, (-0.28, -0.094, z), CREAM if tone == RED else RED, 0.005)))
            p.append(keep(box((0.50, 0.012, 0.34), (0.31, -0.092, z), mat_name=DARK, bevel=0.0)))
            if price.strip("_"):
                p.append(keep(text(price.replace("_", " "), 0.26, (0.31, -0.1015, z), CREAM, 0.005)))
    for z in (1.9, 4.70):
        p.append(bar3((-0.72, 0, z), (0.72, 0, z), 0.05, 0.05, "MAT_LampPaint", 0.0))
    p.append(box((0.9, 0.03, 0.55), (0.0, -0.08, 1.45), (0, radians(8), 0), SHEET, 0.004))
    return finish(p, "RB_PriceTotem")


def pump():
    """Sortidor dels seixanta: cos arrodonit, esfera de litres i mànega."""
    p = building()
    p.append(box((1.35, 0.95, 0.18), (0, 0, 0.09), mat_name=TRIM, bevel=0.025, segs=1))
    p.append(box((1.05, 0.72, 0.06), (0, 0, 0.21), mat_name="MAT_ConcreteDark", bevel=0.01, segs=1))
    p.append(loft([rrect(0.31, 0.21, 0.06, z) for z in (0.24, 0.34)], "Peu", DARK))
    p.append(loft([rrect(0.34, 0.24, 0.08, 0.34), rrect(0.35, 0.25, 0.09, 0.38), rrect(0.35, 0.25, 0.09, 1.16)], "Baix", RED))
    p.append(loft([rrect(0.35, 0.25, 0.09, 1.16), rrect(0.35, 0.25, 0.09, 1.72), rrect(0.32, 0.22, 0.09, 1.80), rrect(0.22, 0.14, 0.08, 1.84)], "Dalt", CREAM))
    p.append(loft([rrect(0.356, 0.256, 0.09, z) for z in (1.14, 1.18)], "Filet", "MAT_CarChrome"))
    disc = [(0.21 * cos(tau * i / 24), 0.21 * sin(tau * i / 24)) for i in range(24)]
    p.append(cylinder(0.05, 0.08, (0, 0, 1.86), mat_name="MAT_CarChrome", segments=14))
    for half, r, mat in ((0.05, 1.0, RED), (0.057, 0.86, CREAM)):
        p.append(loft([[(x * r, y, 1.93 + z * r * 0.99) for x, z in disc] for y in (-half, half)], "Corona", mat))
    for s in (-1, 1):
        front = 0.252 * s
        p.append(box((0.50, 0.02, 0.36), (0, front, 1.45), mat_name="MAT_CarChrome", bevel=0.008, segs=1))
        p.append(box((0.45, 0.02, 0.31), (0, front + 0.006 * s, 1.45), mat_name=DARK, bevel=0.0))
        for k, z in enumerate((1.53, 1.44, 1.36)):
            for d in range(4 if k < 2 else 3):
                p.append(box((0.055, 0.008, 0.065), (-0.12 + d * 0.075, front + 0.018 * s, z), mat_name="MAT_CarLens", bevel=0.0))
        p.append(box((0.42, 0.012, 0.52), (0, front, 0.78), mat_name=RED, bevel=0.004, segs=1))
        for i in range(5):
            p.append(box((0.30, 0.012, 0.016), (0, front + 0.008 * s, 0.60 + i * 0.045), mat_name=DARK, bevel=0.0))
    p.append(box((0.07, 0.16, 0.26), (0.375, 0, 1.02), mat_name=DARK, bevel=0.012, segs=1))
    p.append(tube([(0.33, 0.06, 1.62), (0.47, 0.05, 1.60), (0.56, 0.02, 1.25), (0.54, 0.0, 0.70), (0.48, -0.02, 0.42), (0.42, -0.03, 0.60), (0.42, -0.02, 0.92)],
                  0.018, "MAT_Rubber", 5, 8))
    p.append(tube([(0.42, -0.02, 0.90), (0.42, -0.02, 1.04), (0.41, -0.05, 1.12), (0.40, -0.13, 1.10)], 0.022, IRON, 4, 8, taper=0.012))
    return finish(p, "RB_PumpSixties")


# --- Gèneres ----------------------------------------------------------------
def _fruit(p, kind, x, y, z, rng):
    if kind == TOMATO:
        r = rng.uniform(0.038, 0.048)
        p.append(sphere(r, (x, y, z), TOMATO, (1, 1, 0.82), 10, 6))
    elif kind == ORANGE:
        p.append(sphere(rng.uniform(0.042, 0.05), (x, y, z), ORANGE, (1, 1, 0.96), 10, 6))
    elif kind == EARTH:
        p.append(sphere(0.045, (x, y, z), EARTH, (rng.uniform(1.0, 1.4), 0.85, 0.75), 9, 5))
    else:
        # Col: cabdell i quatre fulles obertes
        p.append(sphere(0.078, (x, y, z + 0.02), LEAF, (1, 1, 0.86), 10, 6))
        for i in range(4):
            a = tau * i / 4 + rng.random()
            leaf = sphere(0.075, (x + 0.05 * cos(a), y + 0.05 * sin(a), z), LEAF, (0.95, 0.28, 0.85), 8, 5)
            leaf.rotation_euler = (radians(24), 0, a + pi / 2)
            p.append(leaf)


def _heap(p, kind, cx, cy, z, w, d, rng):
    pitch = 0.165 if kind == LEAF else 0.092
    nx, ny = max(2, int(w / pitch)), max(2, int(d / pitch))
    for i in range(nx):
        for k in range(ny):
            t = 1 - (abs((i + 0.5) / nx - 0.5) + abs((k + 0.5) / ny - 0.5))
            _fruit(p, kind, cx - w / 2 + w * (i + 0.5) / nx + rng.uniform(-0.012, 0.012),
                   cy - d / 2 + d * (k + 0.5) / ny + rng.uniform(-0.012, 0.012), z + 0.05 * t + rng.uniform(-0.008, 0.008), rng)


def _fruit_box(p, cx, cy, z, w, d, h, kind, rng):
    """Caixa de llistons plena fins a dalt."""
    slats(p, cx, cy, z, w, d, h, 2, rng, gap=0.022)
    p.append(box((w - 0.03, d - 0.03, 0.012), (cx, cy, z + 0.012), mat_name=WOOD, bevel=0.0))
    p.append(box((w - 0.05, d - 0.05, h * 0.55), (cx, cy, z + 0.02 + h * 0.28), mat_name=DARK, bevel=0.0))
    _heap(p, kind, cx, cy, z + h * 0.66 + 0.02, w - 0.09, d - 0.09, rng)


def produce_crate():
    p = building()
    _fruit_box(p, 0, 0, 0.0, 0.80, 0.55, 0.30, LEAF, Random(4))
    rng = Random(9)
    _fruit_box(p, 0.02, 0.01, 0.315, 0.74, 0.50, 0.17, TOMATO, rng)
    return finish(p, "RB_CrateProduce")


def _sheet(fn, nu, nv, mat, t=0.014):
    """Tela: superfície `fn(u, v)` amb gruix."""
    bm, rows = bmesh.new(), []
    for dz in (0.0, -t):
        rows.append([[bm.verts.new((x, y, z + dz)) for x, y, z in (fn(i / nu, k / nv) for k in range(nv + 1))] for i in range(nu + 1)])
    for r in rows:
        for i in range(nu):
            for k in range(nv):
                bm.faces.new((r[i][k], r[i + 1][k], r[i + 1][k + 1], r[i][k + 1]))
    edge = [(i, 0) for i in range(nu)] + [(nu, k) for k in range(nv)] + [(i, nv) for i in range(nu, 0, -1)] + [(0, k) for k in range(nv, 0, -1)]
    for a, b in zip(edge, edge[1:] + edge[:1]):
        bm.faces.new((rows[0][a[0]][a[1]], rows[0][b[0]][b[1]], rows[1][b[0]][b[1]], rows[1][a[0]][a[1]]))
    obj = new_object(bm, "Tela", mat)
    L._shade(obj, 50.0)
    return obj


def _striped(p, fn, nu, nv, t):
    """Tendal de nou franges, crema i verdes."""
    for i in range(9):
        p.append(_sheet(lambda u, v, i=i: fn((i + u) / 9, v), nu, nv, "MAT_AwningGreen" if i % 2 else "MAT_AwningCream", t))


def _jar(p, x, y, z, r, h, mat, lid=RUST):
    p.append(lathe([(0.0, z), (r, z), (r, z + h * 0.72), (r * 0.72, z + h * 0.86), (r * 0.72, z + h * 0.9), (0.0, z + h * 0.9)], mat, 10, (x, y, 0)))
    p.append(cylinder(r * 0.78, h * 0.12, (x, y, z + h * 0.95), mat_name=lid, segments=10))


def stall():
    """Parada de pals i lona cosida, amb el tauler ple de verdura."""
    p = building()
    rng = Random(21)
    tops = {(-1, -1): 2.02, (1, -1): 1.97, (-1, 1): 2.26, (1, 1): 2.24}
    for (sx, sy), z in tops.items():
        p.append(tube([(sx * 1.08, sy * 0.80, 0.0), (sx * 1.07 + 0.015, sy * 0.80, z * 0.5), (sx * 1.05, sy * 0.79, z + 0.03)], 0.034, OLD_WOOD, 3, 8, taper=0.027))
    for sy, z0, z1 in ((-0.79, 2.00, 1.95), (0.79, 2.24, 2.22)):
        p.append(bar3((-1.20, sy, z0), (1.20, sy, z1), 0.045, 0.045, OLD_WOOD, 0.006))
    for sx in (-1, 1):
        p.append(bar3((sx * 1.03, -0.80, 1.96), (sx * 1.03, 0.80, 2.20), 0.04, 0.04, OLD_WOOD, 0.006))

    def roof(u, v):
        x, y = -1.29 + 2.58 * u, -0.98 + 1.98 * v
        z = 2.045 + 0.245 * v - 0.05 * u * (1 - v)
        return x, y, z - 0.10 * sin(pi * u) * sin(pi * min(1, max(0, (v - 0.05) / 0.9))) - 0.012 * sin(u * 31)
    _striped(p, roof, 2, 12, 0.014)

    def valance(u, v):
        x, y, z = roof(u, 0)
        return x, y - 0.012 - 0.02 * v * sin(u * 26), z - 0.004 - (0.20 + 0.045 * abs(sin(u * pi * 7))) * v
    _striped(p, valance, 5, 3, 0.010)

    def back(u, v):
        return -1.02 + 1.35 * u, 0.835 + 0.02 * sin(u * 24) * (0.3 + v), 2.20 - 1.18 * v - 0.05 * sin(u * 9) * v
    p.append(_sheet(back, 24, 6, "MAT_SackCloth", 0.010))
    # Tauler de taulons sobre cavallets, amb una roba que penja
    for i in range(5):
        p.append(box((2.24 + rng.uniform(-0.05, 0.03), 0.205, 0.035), (rng.uniform(-0.015, 0.015), -0.43 + i * 0.215, 0.86), (0, 0, rng.uniform(-0.004, 0.004)), WOOD, 0.005, segs=1))
    for x in (-0.82, 0.82):
        p.append(box((0.07, 0.98, 0.07), (x, 0, 0.805), mat_name=OLD_WOOD, bevel=0.006, segs=1))
        for sy in (-1, 1):
            for dx in (-0.13, 0.13):
                p.append(bar3((x + dx * 0.3, sy * 0.36, 0.78), (x + dx, sy * 0.45, 0.0), 0.05, 0.035, OLD_WOOD, 0.004))
        p.append(box((0.03, 0.80, 0.06), (x, 0, 0.34), mat_name=OLD_WOOD, bevel=0.004, segs=1))
    p.append(box((1.70, 0.62, 0.025), (0, 0, 0.385), mat_name=WOOD, bevel=0.004, segs=1))

    def cloth(u, v):
        x = -1.0 + 1.18 * u
        if v < 0.45:
            return x, -0.10 - 0.455 * v / 0.45, 0.893 + 0.003 * sin(u * 17)
        t = (v - 0.45) / 0.55
        return x + 0.02 * t, -0.565 - 0.022 * sin(u * 30) * t, 0.885 - 0.44 * t - 0.03 * sin(u * 8) * t
    p.append(_sheet(cloth, 26, 8, "MAT_SackCloth", 0.010))
    for x, kind in ((-0.72, TOMATO), (-0.16, LEAF), (0.42, ORANGE)):
        _fruit_box(p, x, 0.10, 0.905, 0.50, 0.36, 0.13, kind, rng)
    # Balança, pots i un sac sota el tauler
    p.append(box((0.24, 0.24, 0.10), (0.88, 0.05, 0.93), mat_name=RED, bevel=0.02))
    p.append(cylinder(0.02, 0.10, (0.88, 0.05, 1.02), mat_name=IRON, segments=8))
    p.append(lathe([(0.0, 1.06), (0.09, 1.06), (0.15, 1.10), (0.155, 1.105), (0.09, 1.072), (0.0, 1.072)], "MAT_CarChrome", 18, (0.88, 0.05, 0)))
    p.append(cylinder(0.075, 0.02, (0.88, -0.075, 0.94), (radians(90), 0, 0), "MAT_CarLens", 18))
    for i in range(4):
        _jar(p, 0.76 + (i % 2) * 0.13, 0.30 + (i // 2) * 0.12, 0.878, 0.045, 0.14, ("MAT_FruitOrange", "MAT_GlassDirty")[i % 2])
    _sack(p, -0.45, 0.02, 0.40, 0.21, 0.34)
    _fruit_box(p, 0.38, 0.0, 0.40, 0.55, 0.40, 0.16, EARTH, rng)
    return finish(p, "RB_StallCanvas")


def _sack(p, x, y, z, r, h, lean=0.0):
    prof = [(0.55, 0.0), (0.92, 0.05), (1.0, 0.3), (0.95, 0.6), (0.70, 0.80), (0.34, 0.88), (0.30, 0.92), (0.46, 1.0), (0.30, 0.99)]
    rings = []
    for f, t in prof:
        rings.append([(x + lean * t + r * f * cos(tau * i / 16) * (1 + 0.05 * sin(i * 2.4 + t * 5)),
                       y + r * 0.82 * f * sin(tau * i / 16) * (1 + 0.06 * sin(i * 1.7 + t * 4)), z + h * t) for i in range(16)])
    obj = loft(rings, "Sac", "MAT_SackCloth")
    L._shade(obj, 60.0)
    p.append(obj)


def stall_folded():
    """La mateixa parada, plegada: taulons, pals lligats i lona enrotllada."""
    p = building()
    rng = Random(3)
    for y in (-0.30, 0.30):
        p.append(box((1.9, 0.09, 0.07), (0, y, 0.035), mat_name=OLD_WOOD, bevel=0.006, segs=1))
    for layer in range(2):
        for i in range(3 - layer):
            p.append(box((2.2 + rng.uniform(-0.06, 0.04), 0.205, 0.035), (rng.uniform(-0.05, 0.05), -0.24 + i * 0.23 + layer * 0.10, 0.089 + layer * 0.037), (0, 0, rng.uniform(-0.03, 0.03)), WOOD, 0.005, segs=1))
    for i in range(4):
        p.append(tube([(-1.12 + i * 0.03, 0.26 + (i % 2) * 0.07, 0.145 + (i // 2) * 0.062), (1.08, 0.24 + (i % 2) * 0.075, 0.145 + (i // 2) * 0.062)], 0.033, OLD_WOOD, 1, 8, taper=0.027))
    roll = [[(x, -0.12 + r * cos(tau * i / 18), 0.158 + r * 0.92 + r * 0.92 * sin(tau * i / 18) + 0.006 * sin(i * 3 + x * 9)) for i in range(18)]
            for x, r in ((-0.86, 0.075), (-0.85, 0.105), (-0.45, 0.115), (-0.41, 0.098), (-0.37, 0.114), (0.05, 0.12), (0.45, 0.114), (0.49, 0.098), (0.53, 0.113), (0.86, 0.104), (0.87, 0.07))]
    obj = loft(roll, "Lona", "MAT_AwningCream")
    L._shade(obj, 60.0)
    p.append(obj)
    for x in (-0.41, 0.49):
        p.append(torus(0.099, 0.008, (x, -0.12, 0.250), (0, radians(90), 0), "MAT_SackCloth", 18, 6))
    return finish(p, "RB_StallFolded")


def shelf():
    """Prestatgeria de fusta amb pots, llaunes, sacs i capses."""
    p = building()
    rng = Random(33)
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.05, 0.05, 2.06), (sx * 0.955, sy * 0.235, 1.03), mat_name=OLD_WOOD, bevel=0.006, segs=1))
        p.append(bar3((sx * 0.955, -0.235, 0.35), (sx * 0.955, 0.235, 1.05), 0.03, 0.02, OLD_WOOD, 0.0))
    levels = (0.16, 0.66, 1.14, 1.60)
    for z in levels:
        for y in (-0.165, 0.0, 0.165):
            p.append(box((1.99, 0.155, 0.026), (0, y, z), (0, rng.uniform(-0.004, 0.004), 0), WOOD, 0.004, segs=1))
    p.append(bar3((-0.93, 0.268, 0.25), (0.93, 0.268, 1.75), 0.05, 0.016, OLD_WOOD, 0.0))
    _sack(p, -0.66, 0.0, 0.178, 0.23, 0.42, 0.02)
    _sack(p, -0.20, 0.01, 0.178, 0.20, 0.36, -0.02)
    _fruit_box(p, 0.50, 0.0, 0.178, 0.66, 0.42, 0.20, EARTH, rng)
    for i in range(11):
        x = -0.86 + i * 0.165 + rng.uniform(-0.02, 0.02)
        if i in (4, 9):
            continue
        r, tone = rng.uniform(0.042, 0.055), rng.choice((RED, "MAT_PaintOchre", TEAL, "MAT_DownpipeZinc"))
        p.append(lathe([(0, 0.674), (r, 0.674), (r, 0.68), (r * 0.97, 0.685), (r * 0.97, 0.79), (r, 0.795), (r, 0.802), (r * 0.9, 0.80), (0, 0.797)], tone, 14, (x, rng.uniform(-0.12, 0.0), 0)))
    for x, w, h, tone in ((-0.66, 0.42, 0.24, "MAT_ShelterPoster"), (-0.20, 0.34, 0.30, "MAT_ShelterPoster"), (0.22, 0.36, 0.18, "MAT_PaintOchre")):
        p.append(box((w, 0.32, h), (x, 0.01, 1.153 + h / 2), (0, 0, rng.uniform(-0.12, 0.12)), tone, 0.008, segs=1))
    for i in range(3):
        _jar(p, 0.55 + i * 0.15, -0.04 + 0.05 * (i % 2), 1.153, 0.055, 0.19, (ORANGE, "MAT_GlassDirty", TOMATO)[i])
    for i in range(12):
        x = -0.87 + i * 0.158
        if i in (3, 7, 8):
            continue
        z, r = 1.613, 0.037
        p.append(lathe([(0, z), (r, z), (r, z + 0.16), (r * 0.40, z + 0.22), (r * 0.36, z + 0.28), (0, z + 0.28)], rng.choice(("MAT_GlassDirty", "MAT_StainedAmber", "MAT_GlassDirty")), 10, (x, rng.uniform(-0.12, 0.08), 0)))
    return finish(p, "RB_ShelfGoods")


ASSETS = {"RB_ServiceCanopy": canopy, "RB_ServiceShop": shop, "RB_PriceTotem": totem, "RB_PumpSixties": pump, "RB_StallCanvas": stall,
          "RB_StallFolded": stall_folded, "RB_ShelfGoods": shelf, "RB_CrateProduce": produce_crate}
