"""Església i motel d'El Raso (exteriors). Davant cap a -Y (Godot +Z).

Mantenen l'empremta, les portes, el campanar, el balcó i el pas de l'escala dels
models anteriors: les col·lisions i les portes de `raso_world.gd` no canvien.
"""
from math import pi

from mansion_builder_lib import bar3, box, cylinder, lathe
from pilot_car import loft
from pilot_facade import building, fbox, finish, place, railing, wall, window
from pilot_props import tube

RAW, BOARD, STONE = "MAT_TrimConcrete", "MAT_BoardConcrete", "MAT_FountainStone"
STEEL, ZINC, IRON, DARK = "MAT_Steel", "MAT_DownpipeZinc", "MAT_Iron", "MAT_Charcoal"


def _steps(p, y_front, width, count, rise, depth, mat=STONE):
    for i in range(count):
        h = rise * (i + 1)
        y = y_front - depth * (count - i) + depth / 2
        p.append(box((width - i * 0.3, depth + (0.02 if i < count - 1 else 0.0), h), (0, y, h / 2), mat_name=mat, bevel=0.02, segs=2))


def _tiles(side, y0, y1, x_out, z_out, z_top):
    """Vessant de teula corba: el perfil ondulat corre fins al carener."""
    pitch, n = 0.40, int((y1 - y0) / 0.40)
    prof = []
    for i in range(n * 3 + 1):
        prof.append((y0 + i * pitch / 3, 0.06 if i % 3 == 0 else 0.0))

    def ring(x, z):
        return [(x, y, z + h) for y, h in prof] + [(x, prof[-1][0], z - 0.06), (x, y0, z - 0.06)]

    return loft([ring(side * x_out, z_out), ring(0.0, z_top)], "Teules", "MAT_RoofTile")


def church():
    p = building()
    wall_mat, brick = "MAT_ChurchWall", "MAT_TowerBrick"
    slope = 0.27

    def gable(u):
        return slope * (7.75 - abs(u))

    # Façana: rosassa de gelosia i portal; darrere, tres fenedures.
    p.append(wall("s", -3.7, 7.75, 0.0, 10.55, 9.1, 9.62, wall_mat, [(0, 2.1, 3.2, 4.2), (0, 7.65, 3.8, 4.4)], gable))
    p.append(wall("n", -7.75, 7.75, 0.0, 10.55, 9.3, 9.82, wall_mat, [(x, 6.4, 0.6, 5.0) for x in (-1.6, 0, 1.6)], gable))
    for x in (-1.6, 0, 1.6):
        window(p, "n", x, 6.4, 0.6, 5.0, 9.45, frame=IRON, cols=1, rows=5)
    for face, y in (("s", 9.36), ("n", 9.56)):
        for s in (-1, 1):
            if face == "s" and s < 0:
                continue
            p.append(bar3(place(face, s * 7.95, y, 10.55), place(face, 0.0, y, 10.55 + slope * 7.95 + 0.03), 0.17, 0.66, BOARD, 0.02))
    # Laterals: contraforts atalussats i grups de tres vidrieres.
    bays = (-5.4, -1.8, 1.8, 5.4)
    for face, s in (("w", -1), ("e", 1)):
        slits = [(b + d, 5.5, 0.44, 5.0) for b in bays for d in (-0.78, 0, 0.78)]
        p.append(wall(face, -9.2, 9.4, 0.0, 9.65, 7.05, 7.5, wall_mat, slits))
        p.append(fbox(face, 0.1, 7.36, 9.9, 18.7, 0.62, 0.55, BOARD, 0.02))
        for i, (u, z, w, h) in enumerate(slits):
            window(p, face, u, z, w, h, 7.16, "MAT_StainedAmber" if i % 5 == 1 else "MAT_StainedBlue" if i % 5 == 3 else "MAT_GlassWindow",
                   IRON, 1, 4, None, bar=0.04)
        for b in bays:
            p.append(fbox(face, b, 7.50, 2.90, 2.35, 0.34, 0.13, BOARD, 0.015))
            p.append(fbox(face, b, 7.52, 8.12, 2.35, 0.30, 0.13, BOARD, 0.015))
        for y in (-7.2, -3.6, 0.0, 3.6, 7.2):
            low, high = 8.425, 7.72
            ring = [(7.3, y - 0.24), (7.3, y + 0.24)]
            p.append(loft([[(s * low, y - 0.27, 0), (s * low, y + 0.27, 0), (s * 7.3, y + 0.27, 0), (s * 7.3, y - 0.27, 0)],
                           [(s * low, y - 0.27, 1.0), (s * low, y + 0.27, 1.0), (s * 7.3, y + 0.27, 1.0), (s * 7.3, y - 0.27, 1.0)],
                           [(s * high, *ring[0][1:], 9.3), (s * high, *ring[1][1:], 9.3), (s * 7.3, *ring[1][1:], 9.62), (s * 7.3, *ring[0][1:], 9.62)]],
                          "Contrafort", BOARD))
        p.append(tube([(s * 7.62, 9.05, 9.7), (s * 7.62, 9.05, 0.25)], 0.055, ZINC, 1, 8))
    # Coberta de teula
    for s in (-1, 1):
        p.append(_tiles(s, -9.12, 9.3, 8.2, 10.27, 10.27 + slope * 8.2))
    p.append(cylinder(0.13, 18.3, (0, 0.1, 10.32 + slope * 8.2), (pi / 2, 0, 0), "MAT_RoofTile", 10))
    # Sòcol de pedra
    for face, u0, u1, o in (("s", 2.2, 7.83, 9.66), ("n", -7.83, 7.83, 9.86), ("e", -9.66, 9.86, 7.54), ("w", -4.9, 9.86, 7.54)):
        p.append(fbox(face, (u0 + u1) / 2, o - 0.1, 0.45, u1 - u0, 0.28, 0.9, STONE, 0.025))
    # Gelosia de formigó amb la creu; vidre de colors al darrere.
    cu, cz, cw, ch = 0.0, 7.65, 3.8, 4.4
    nx, nz = 7, 9
    for i in range(nx):
        for k in range(nz):
            tone = (i * 5 + k * 3) % 7
            mat = "MAT_StainedAmber" if tone in (0, 4) else "MAT_StainedBlue" if tone in (1, 5, 6) else "MAT_GlassWindow"
            p.append(fbox("s", cu - cw / 2 + cw * (i + 0.5) / nx, 9.22, cz - ch / 2 + ch * (k + 0.5) / nz, cw / nx, 0.02, ch / nz, mat, 0.0))
    for i in range(nx + 1):
        p.append(fbox("s", cu - cw / 2 + cw * i / nx, 9.36, cz, 0.085, 0.26, ch, BOARD, 0.012))
    for k in range(nz + 1):
        p.append(fbox("s", cu, 9.35, cz - ch / 2 + ch * k / nz, cw, 0.22, 0.085, BOARD, 0.012))
    p.append(fbox("s", cu, 9.55, cz, 0.50, 0.50, ch + 0.5, BOARD, 0.02))
    p.append(fbox("s", cu, 9.54, cz + ch / nz * 1.5, cw + 0.4, 0.46, 0.50, BOARD, 0.02))
    # Portal: brancals gruixuts, llinda i marquesina en voladís.
    p.append(box((3.0, 0.24, 4.1), (0, -10.03, 2.05), mat_name=DARK, bevel=0.0))
    for s in (-1, 1):
        p.append(loft([[(s * 1.42, -10.18, z), (s * 1.62, -10.95, z), (s * 2.2, -10.95, z), (s * 2.2, -9.5, z), (s * 1.42, -9.5, z)] for z in (0.0, 4.35)], "Brancal", BOARD))
    p.append(box((4.6, 1.46, 0.62), (0, -10.23, 4.12), mat_name=BOARD, bevel=0.02, segs=1))
    p.append(loft([[(-2.9, y, a), (2.9, y, a), (2.9, y, b), (-2.9, y, b)] for y, a, b in ((-9.5, 4.42, 4.86), (-12.38, 4.62, 4.80))], "Marquesina", RAW))
    p.append(box((5.86, 0.05, 0.10), (0, -12.40, 4.80), mat_name=ZINC, bevel=0.008, segs=1))
    p.append(cylinder(0.15, 0.10, (0, -11.5, 4.60), mat_name=IRON, segments=14))
    p.append(cylinder(0.11, 0.05, (0, -11.5, 4.545), mat_name="MAT_LampWarm", segments=14))
    _steps(p, -10.05, 5.4, 3, 0.16, 0.42)
    p.append(box((4.3, 0.62, 0.478), (0, -9.76, 0.239), mat_name=STONE, bevel=0.0))
    # Campanar: pilars de formigó, plafons de totxo i cambra oberta.
    tx, ty, half = -6.0, -7.4, 2.5
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.62, 0.62, 19.0), (tx + sx * 2.19, ty + sy * 2.19, 9.5), mat_name=BOARD, bevel=0.025, segs=1))
    for ax, sign in (("x", -1), ("x", 1), ("y", -1), ("y", 1)):
        face = {("x", -1): "w", ("x", 1): "e", ("y", -1): "s", ("y", 1): "n"}[(ax, sign)]
        mid = ty if ax == "x" else tx
        plane = sign * (tx if ax == "x" else ty) + half - 0.16
        slits = [(mid, z, 0.5, 1.5) for z in (3.4, 7.8, 12.7)] if face in "sw" else [(mid, 12.7, 0.5, 1.5)]
        p.append(wall(face, mid - 1.95, mid + 1.95, 0.0, 15.2, plane - 0.4, plane, brick, slits))
        for u, z, w, h in slits:
            window(p, face, u, z, w, h, plane - 0.24, frame=IRON, cols=1, rows=3)
        for z in (5.4, 10.2, 15.2):
            p.append(fbox(face, mid, plane + 0.02, z, 3.8, 0.42, 0.34, BOARD, 0.018))
        p.append(fbox(face, mid, plane + 0.02, 0.45, 3.8, 0.24, 0.9, STONE, 0.02))
        p.append(fbox(face, mid, plane - 0.06, 15.78, 3.8, 0.16, 0.85, BOARD, 0.015))
        for d in (-0.95, 0.0, 0.95):
            p.append(fbox(face, mid + d, plane - 0.12, 17.6, 0.16, 0.42, 2.85, BOARD, 0.012))
    p.append(box((4.5, 4.5, 0.2), (tx, ty, 15.3), mat_name=RAW, bevel=0.0))
    p.append(box((5.9, 5.9, 0.34), (tx, ty, 19.17), mat_name=BOARD, bevel=0.03, segs=1))
    p.append(loft([[(tx - r, ty - r, z), (tx + r, ty - r, z), (tx + r, ty + r, z), (tx - r, ty + r, z)] for r, z in ((2.98, 19.35), (2.98, 19.42), (0.3, 20.1))], "Tapa", ZINC))
    p.append(lathe([(0.0, 0.62), (0.16, 0.62), (0.30, 0.55), (0.36, 0.35), (0.42, 0.0), (0.52, -0.32), (0.66, -0.52), (0.62, -0.56), (0.45, -0.42), (0.0, -0.35)],
                   "MAT_ChurchBronze", 16, (tx, ty, 17.3)))
    p.append(box((4.2, 0.24, 0.28), (tx, ty, 18.1), mat_name="MAT_PoleWood", bevel=0.015, segs=1))
    p.append(box((0.20, 0.16, 2.8), (tx, ty, 21.4), mat_name=IRON, bevel=0.015, segs=1))
    p.append(box((1.8, 0.14, 0.20), (tx, ty, 21.95), mat_name=IRON, bevel=0.015, segs=1))
    return finish(p, "RB_Church")


def motel():
    p = building()
    plaster, dado, white = "MAT_MotelWall", "MAT_MotelAccent", "MAT_FrameWhite"
    door_x, up_x = 2.0, 9.0
    wide = [(-9.6, 1.9), (-6.4, 1.9), (-3.2, 1.9), (-0.6, 1.3), (5.0, 1.9), (8.0, 1.9), (10.5, 1.3)]
    upper = [(-9.6, 1.9), (-6.4, 1.9), (-3.2, 1.9), (0.0, 1.9), (3.2, 1.9), (6.4, 1.9)]
    zl, zu, hh = 1.95, 5.95, 1.45
    front = [(x, zl, w, hh) for x, w in wide] + [(x, zu, w, hh) for x, w in upper]
    front += [(door_x, 1.40, 2.1, 2.8), (up_x, 5.49, 1.3, 2.36)]
    p.append(wall("s", -11.8, 11.8, 0.0, 7.75, 9.4, 9.8, plaster, front))
    closed = [0.0, 0.55, 0.0, 0.3, 1.0, 0.0, 0.7, 0.35, 0.0, 1.0, 0.0, 0.45, 0.15]
    for i, (x, z, w, h) in enumerate(front[:-2]):
        window(p, "s", x, z, w, h, 9.54, frame=white, cols=2 if w > 1.5 else 1, closed=closed[i % len(closed)])
    side = [(y, z, 1.3, 1.3) for y in (-5.5, 0.0, 5.5) for z in (2.0, 5.95)]
    for j, face in enumerate("we"):
        p.append(wall(face, -9.4, 9.4, 0.0, 7.75, 11.4, 11.8, plaster, side))
        for i, (u, z, w, h) in enumerate(side):
            window(p, face, u, z, w, h, 11.54, frame=white, closed=closed[(i * 3 + j * 5) % len(closed)])
    back = [(x, z, 1.0, 0.8) for x in (-9, -6, -3, 0, 3, 6, 9) for z in (2.3, 6.25)]
    p.append(wall("n", -11.8, 11.8, 0.0, 7.75, 9.4, 9.8, plaster, back))
    for i, (u, z, w, h) in enumerate(back):
        window(p, "n", u, z, w, h, 9.54, frame=white, cols=1, closed=0.0, sill=None)
    # Arrambador pintat, sòcol i faixa del forjat
    p.append(wall("s", -11.86, 0.93, 0.30, 1.10, 9.7, 9.83, dado))
    p.append(wall("s", 3.07, 11.86, 0.30, 1.10, 9.7, 9.83, dado))
    for face, half, o in (("e", 9.83, 11.83), ("w", 9.83, 11.83), ("n", 11.83, 9.83)):
        p.append(wall(face, -half + 0.13, half - 0.13, 0.30, 1.10, o - 0.13, o, dado))
        p.append(fbox(face, 0, o - 0.06, 4.05, 2 * half + 0.02, 0.24, 0.26, BOARD, 0.015))
        p.append(fbox(face, 0, o - 0.04, 0.16, 2 * half + 0.10, 0.24, 0.32, RAW, 0.02))
    for u0, u1 in ((-11.92, 0.94), (3.06, 11.92)):
        p.append(fbox("s", (u0 + u1) / 2, 9.79, 0.16, u1 - u0, 0.24, 0.32, RAW, 0.02))
    # Galeria: vorera, llosa, ràfec i pilars prims
    p.append(box((25.0, 2.9, 0.09), (0, -11.05, 0.02), mat_name=RAW, bevel=0.015, segs=1))
    p.append(box((25.0, 2.72, 0.22), (0, -11.14, 4.20), mat_name=RAW, bevel=0.02, segs=1))
    p.append(box((24.7, 0.10, 0.34), (0, -12.44, 4.10), mat_name=BOARD, bevel=0.012, segs=1))
    p.append(loft([[(x, -9.7, 7.72), (x, -12.62, 7.90), (x, -12.62, 8.08), (x, -9.7, 8.08)] for x in (-12.45, 12.45)], "Ràfec", RAW))
    p.append(box((24.94, 0.05, 0.13), (0, -12.64, 8.06), mat_name=ZINC, bevel=0.008, segs=1))
    for x in (-12.05, -7.8, -3.4, 7.8, 12.05):
        p.append(cylinder(0.14, 4.02, (x, -12.15, 2.05), mat_name=white, segments=12, bevel=0.0))
        p.append(cylinder(0.20, 0.10, (x, -12.15, 0.11), mat_name=RAW, segments=16, bevel=0.012))
    for x in (-12.05, -7.8, -3.4, 3.4, 7.8, 12.05):
        p.append(cylinder(0.05, 3.6, (x, -12.32, 6.1), mat_name=white, segments=10))
    # Barana: ampit baix de formigó i barrots; el tester sud deixa pas a l'escala
    runs = [((-12.42, -12.42), (12.42, -12.42)), ((-12.42, -12.42), (-12.42, -9.98)),
            ((12.42, -12.42), (12.42, -11.72)), ((12.42, -10.28), (12.42, -9.98))]
    for a, b in runs:
        dx, dy = abs(a[0] - b[0]), abs(a[1] - b[1])
        p.append(box((dx + 0.12, dy + 0.12 if dy < 1 or dx else dy + 0.12, 0.20), ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 4.40),
                     mat_name=BOARD, bevel=0.012, segs=1))
        railing(p, a, b, 4.48)
    # Portal de recepció
    p.append(box((2.06, 0.10, 2.76), (door_x, -10.07, 1.42), mat_name=DARK, bevel=0.0))
    for s in (-1, 1):
        p.append(box((0.16, 0.60, 2.95), (door_x + s * 1.03, -9.86, 1.475), mat_name="MAT_WoodWarm", bevel=0.012, segs=1))
        p.append(cylinder(0.05, 3.5, (door_x + s * 1.7, -12.25, 1.78), mat_name=white, segments=12))
        p.append(box((0.10, 0.16, 0.26), (door_x + s * 1.45, -9.88, 2.35), mat_name="MAT_LampWarm", bevel=0.02, segs=1))
    p.append(box((2.22, 0.60, 0.16), (door_x, -9.86, 2.93), mat_name="MAT_WoodWarm", bevel=0.012, segs=1))
    p.append(box((4.0, 2.85, 0.14), (door_x, -11.10, 3.60), mat_name=BOARD, bevel=0.02, segs=1))
    p.append(box((4.06, 0.06, 0.20), (door_x, -12.54, 3.62), mat_name="MAT_PaintRedFaded", bevel=0.01, segs=1))
    p.append(box((2.6, 0.09, 0.66), (door_x, -12.60, 3.52), mat_name="MAT_PaintRedFaded", bevel=0.012, segs=1))
    # Porta de dalt
    p.append(box((1.26, 0.10, 2.32), (up_x, -10.07, 5.48), mat_name=DARK, bevel=0.0))
    for s in (-1, 1):
        p.append(box((0.10, 0.52, 2.38), (up_x + s * 0.66, -9.88, 5.50), mat_name="MAT_WoodWarm", bevel=0.01, segs=1))
    p.append(box((1.42, 0.52, 0.10), (up_x, -9.88, 6.73), mat_name="MAT_WoodWarm", bevel=0.01, segs=1))
    p.append(box((0.24, 0.12, 0.16), (up_x - 1.05, -9.85, 6.35), mat_name="MAT_LampWarm", bevel=0.02, segs=1))
    # Coberta i ampit
    p.append(box((23.4, 19.3, 0.40), (0, 0, 7.90), mat_name="MAT_AsphaltRoof", bevel=0.0))
    for face, half, o in (("s", 12.05, 10.05), ("n", 12.05, 10.05), ("e", 9.7, 12.05), ("w", 9.7, 12.05)):
        p.append(fbox(face, 0, o - 0.16, 8.20, half * 2, 0.32, 0.92, plaster, 0.02))
        p.append(fbox(face, 0, o - 0.16, 8.70, half * 2 + (0.1 if face in "sn" else -0.02), 0.44, 0.09, BOARD, 0.015))
    p.append(box((4.4, 3.6, 2.1), (-7.0, 4.2, 9.15), mat_name=plaster, bevel=0.03, segs=1))
    p.append(box((4.9, 4.1, 0.20), (-7.0, 4.2, 10.28), mat_name=BOARD, bevel=0.025, segs=1))
    p.append(box((0.9, 0.08, 1.9), (-7.0, 2.38, 9.05), mat_name="MAT_PaintTeal", bevel=0.01, segs=1))
    for x, y in ((5.5, 3.0), (8.2, -1.8)):
        p.append(box((1.7, 0.8, 1.1), (x, y, 8.75), mat_name="MAT_PaintedMetal", bevel=0.03, segs=1))
        p.append(cylinder(0.38, 0.06, (x, y - 0.42, 8.8), (pi / 2, 0, 0), DARK, 18))
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(bar3((4.0 + sx * 0.95, 7.0 + sy * 0.95, 8.1), (4.0 + sx * 0.8, 7.0 + sy * 0.8, 9.9), 0.08, 0.08, STEEL, 0.008))
    p.append(cylinder(1.25, 1.9, (4.0, 7.0, 10.85), mat_name=ZINC, segments=24, bevel=0.03))
    p.append(cylinder(0.035, 4.3, (9.8, -5.0, 10.2), mat_name=STEEL, segments=8))
    for z, w in ((11.0, 1.5), (11.6, 1.2), (12.2, 0.9)):
        p.append(box((w, 0.03, 0.03), (9.8, -5.0, z), mat_name=STEEL, bevel=0.0))
    # Baixants, comptadors i unitats exteriors
    for x in (-11.5, 11.55):
        p.append(tube([(x, -9.90, 7.7), (x, -9.90, 4.6)], 0.05, ZINC, 1, 8))
        p.append(tube([(x, -9.90, 4.1), (x, -9.90, 0.3)], 0.05, ZINC, 1, 8))
    for face, u in (("w", -2.7), ("w", 2.8), ("e", 2.7), ("n", -7.5), ("n", 4.5)):
        o = 11.83 if face in "we" else 9.83
        p.append(tube([place(face, u, o + 0.05, 7.8), place(face, u, o + 0.05, 0.3)], 0.055, ZINC, 1, 8))
    for face, u, z in (("w", 1.6, 5.0), ("e", -2.3, 5.0), ("n", 1.5, 5.2), ("n", -4.5, 1.7)):
        o = (11.8 if face in "we" else 9.8) + 0.24
        p.append(fbox(face, u, o, z, 0.84, 0.32, 0.56, white, 0.02))
        p.append(fbox(face, u - 0.12, o + 0.165, z, 0.46, 0.02, 0.44, DARK, 0.0))
        p.append(fbox(face, u, o - 0.06, z - 0.31, 0.7, 0.34, 0.05, STEEL, 0.0))
    return finish(p, "RB_MotelBlock")


ASSETS = {"RB_Church": church, "RB_MotelBlock": motel}
