"""Peces de façana de l'Hospital General d'El Raso. Davant cap a -Y (Godot +Z).

Totes tenen l'origen al pla de la façana (y = 0), menys la torre, que el té al
centre de la planta. Acompanyen les finestres `strip_window` del kit d'hospital.
"""
from math import cos, pi, sin

import bpy

import mansion_builder_lib as L
from mansion_builder_lib import box, cylinder
from pilot_car import loft
from pilot_facade import building, fbox, finish, place, wall, window

TRIM, TILE, RENDER = "MAT_TrimConcrete", "MAT_HospitalTile", "MAT_HospitalRender"
WHITE, STEEL, ZINC, DARK, RED = "MAT_FrameWhite", "MAT_Steel", "MAT_DownpipeZinc", "MAT_Charcoal", "MAT_PaintRed"


def _cross(p, face, u, o, z, size, arm, depth=0.12):
    """Creu d'una sola peça (sense cares coplanars entre els dos braços)."""
    a, s = arm / 2, size / 2
    outline = [(-a, -s), (a, -s), (a, -a), (s, -a), (s, a), (a, a), (a, s), (-a, s), (-a, a), (-s, a), (-s, -a), (-a, -a)]
    p.append(loft([[place(face, u + x, oo, z + y) for x, y in outline] for oo in (o, o + depth)], "Creu", RED))


def text(body, size, loc, mat, depth=0.05):
    """Lletres corpòries verticals mirant a -Y."""
    curve = bpy.data.curves.new("Lletres", "FONT")
    curve.body, curve.size, curve.extrude = body, size, depth
    curve.align_x, curve.align_y = "CENTER", "CENTER"
    curve.resolution_u, curve.space_character = 2, 1.12
    obj = bpy.data.objects.new("Lletres", curve)
    bpy.context.scene.collection.objects.link(obj)
    obj.rotation_euler, obj.location = (pi / 2, 0, 0), loc
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.convert(target="MESH")
    return L._finish_part(bpy.context.active_object, mat, 0.0, 1, 30.0)


def tower():
    """Torre d'escales de 8,4 x 21 x 10 m: gresite, pilars i lluernari vertical."""
    p = building()
    hx, hy, top = 4.2, 5.0, 20.55
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.62, 0.62, top), (sx * (hx - 0.31), sy * (hy - 0.31), top / 2), mat_name=TRIM, bevel=0.025, segs=1))
    levels = (4.70, 8.30, 11.90, 15.50)
    mids = (2.75, 6.50, 10.10, 13.70)
    front = [(0.0, z, 2.3, 3.0) for z in mids] + [(s * 2.45, z, 0.75, 1.5) for s in (-1, 1) for z in mids[1:]]
    p.append(wall("s", -3.62, 3.62, 0.0, top, 4.4, 4.86, TILE, front))
    for i, (u, z, w, h) in enumerate(front):
        big = w > 1
        window(p, "s", u, z, w, h, 4.60, frame=WHITE, cols=3 if big else 1, rows=4 if big else 2, sill=None if big else TRIM,
               closed=(0.0, 0.6, 0.25)[i % 3] if not big else 0.0)
    side = [(u, 18.3, 1.3, 1.6) for u in (-2.4, 0.0, 2.4)]  # més avall, la torre és dins del cos
    for face in "ew":
        p.append(wall(face, -4.42, 4.42, 0.0, top, 3.6, 4.06, TILE, side))
        for i, (u, z, w, h) in enumerate(side):
            window(p, face, u, z, w, h, 3.80, frame=WHITE, closed=(0.4, 0.0, 1.0)[i])
    p.append(wall("n", -3.62, 3.62, 0.0, top, 4.4, 4.86, TILE))
    for z in levels:
        p.append(fbox("s", 0, 4.86, z, 7.2, 0.30, 0.34, TRIM, 0.018))
        for face in "ew":
            p.append(fbox(face, 0, 4.06, z, 8.8, 0.30, 0.34, TRIM, 0.018))
    # Marc del lluernari de l'escala
    for s in (-1, 1):
        p.append(fbox("s", s * 1.28, 4.90, 8.2, 0.24, 0.62, 14.4, TRIM, 0.02))
    # Creu sobre plafó clar
    p.append(fbox("s", 0, 4.92, 18.2, 3.7, 0.30, 3.7, WHITE, 0.03))
    _cross(p, "s", 0, 5.05, 18.2, 2.8, 0.92)
    # Coronament
    p.append(box((8.7, 10.3, 0.42), (0, 0, 20.76), mat_name=TRIM, bevel=0.03, segs=1))
    p.append(box((8.78, 10.38, 0.05), (0, 0, 20.985), mat_name=ZINC, bevel=0.01, segs=1))
    for face, o, n in (("s", 4.93, 7.3), ("e", 4.13, 8.9), ("w", 4.13, 8.9)):
        p.append(fbox(face, 0, o - 0.1, 0.45, n, 0.24, 0.9, TRIM, 0.02))
    return finish(p, "RB_HospitalTower")


def porch():
    """Porxo: marquesina arrodonida de 16 x 5,2 m, pilars prims i vidriera."""
    p = building()
    r, w, d = 1.6, 8.0, 5.15

    def outline(grow, z):
        pts = [(-w - grow, 0.05, z)]
        for cx, a0 in ((-w + r, pi), (w - r, 1.5 * pi)):
            for i in range(7):
                a = a0 + (pi / 2) * i / 6
                pts.append((cx + (r + grow) * cos(a), -d + r + (r + grow) * sin(a), z))
        return pts + [(w + grow, 0.05, z)]

    p.append(loft([outline(-0.10, 4.40), outline(0.0, 4.46), outline(0.0, 4.84), outline(-0.05, 4.90)], "Marquesina", TRIM))
    p.append(loft([outline(0.02, 4.86), outline(0.02, 4.92)], "Goteró", ZINC))
    for x in (-5.2, -1.75, 1.75, 5.2):
        p.append(box((0.26, 4.9, 0.34), (x, -2.4, 4.28), mat_name=TRIM, bevel=0.015, segs=1))
    for x in (-5.2, 5.2):
        for y in (-1.6, -4.0):
            p.append(cylinder(0.19, 4.2, (x, y, 2.1), mat_name=TILE, segments=20))
            p.append(cylinder(0.27, 0.16, (x, y, 0.10), mat_name=TRIM, segments=20, bevel=0.015))
    for x in (-3.5, 0.0, 3.5):
        for y in (-1.4, -3.6):
            p.append(box((1.3, 0.34, 0.07), (x, y, 4.385), mat_name=WHITE, bevel=0.01, segs=1))
            p.append(box((1.14, 0.20, 0.03), (x, y, 4.345), mat_name="MAT_LampWarm" if (x, y) == (0.0, -3.6) else "MAT_GlassWindow", bevel=0.0))
    # Vidriera d'entrada al voltant de la porta (3 x 3,2 m)
    p.append(box((3.3, 0.10, 3.36), (0, -0.09, 1.68), mat_name=DARK, bevel=0.0))
    for s in (-1, 1):
        p.append(box((0.16, 0.30, 4.2), (s * 1.66, -0.13, 2.1), mat_name=WHITE, bevel=0.012, segs=1))
        for x, ww in ((2.62, 1.76), (4.42, 1.76)):
            p.append(box((ww, 0.03, 3.2), (s * x, -0.10, 1.96), mat_name="MAT_GlassWindow", bevel=0.0))
            p.append(box((0.08, 0.16, 3.9), (s * (x + 0.9), -0.12, 2.05), mat_name=WHITE, bevel=0.0))
            for z in (1.25, 2.9):
                p.append(box((ww, 0.10, 0.06), (s * x, -0.12, z), mat_name=WHITE, bevel=0.0))
        p.append(box((3.7, 0.20, 0.42), (s * 3.55, -0.10, 0.21), mat_name=TILE, bevel=0.015, segs=1))
        p.append(box((3.7, 0.18, 0.12), (s * 3.55, -0.12, 3.62), mat_name=WHITE, bevel=0.0))
    p.append(box((3.2, 0.24, 0.14), (0, -0.13, 3.43), mat_name=WHITE, bevel=0.0))
    p.append(box((3.16, 0.03, 0.62), (0, -0.10, 3.84), mat_name="MAT_GlassWindow", bevel=0.0))
    return finish(p, "RB_HospitalPorch")


def sign():
    """Faixa de 26 x 2,7 m amb plafons, lletres corpòries i la creu."""
    p = building()
    n, w = 8, 26.0
    p.append(box((w, 0.56, 2.70), (0, -0.28, 0), mat_name=TRIM, bevel=0.02, segs=1))
    for i in range(n):
        p.append(box((w / n - 0.05, 0.10, 2.36), (-w / 2 + w * (i + 0.5) / n, -0.59, 0), mat_name=WHITE, bevel=0.012, segs=1))
    p.append(box((w + 0.12, 0.80, 0.07), (0, -0.36, 1.385), mat_name=ZINC, bevel=0.01, segs=1))
    p.append(text("HOSPITAL GENERAL", 1.55, (-1.2, -0.73, -0.02), "MAT_PaintTeal", 0.055))
    _cross(p, "s", 10.6, 0.63, 0.0, 1.7, 0.56, 0.12)
    return finish(p, "RB_HospitalSign")


def hood():
    """Visera i ampit per a una finestra de cinta de 5,9 x 2,18 m."""
    p = building()
    p.append(loft([[(x, 0.05, 1.20), (x, -0.86, 1.27), (x, -0.86, 1.35), (x, 0.05, 1.38)] for x in (-3.05, 3.05)], "Visera", TRIM))
    for s in (-1, 1):
        p.append(loft([[(s * x, 0.05, -1.14), (s * x, -0.40, -1.14), (s * x, -0.80, 1.28), (s * x, 0.05, 1.28)] for x in (2.99, 3.07)], "Galta", TRIM))
    p.append(box((6.14, 0.56, 0.10), (0, -0.23, -1.17), mat_name=TRIM, bevel=0.015, segs=1))
    p.append(box((6.10, 0.10, 0.22), (0, 0.0, -1.33), mat_name=TILE, bevel=0.0))
    return finish(p, "RB_HospitalHood")


ASSETS = {"RB_HospitalTower": tower, "RB_HospitalPorch": porch, "RB_HospitalSign": sign, "RB_HospitalHood": hood}
