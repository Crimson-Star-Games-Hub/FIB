"""Ajuntament d'El Raso: quatre plantes de totxo amb torre del rellotge.

Manté l'empremta (22 x 20 m), el porxo de dues columnes, els graons, el centre
del rellotge (0, 14,45) i el pal de la bandera: les col·lisions, la porta, les
agulles i la bandera són a Godot. Davant cap a -Y.
"""
from math import cos, pi, sin

from mansion_builder_lib import box, cylinder
from pilot_facade import arch, building, fbox, finish, railing, wall, window
from pilot_houses import downpipe
from pilot_roof import hip

BRICK, STONE, RAW, BOARD = "MAT_CivicBrick", "MAT_FountainStone", "MAT_TrimConcrete", "MAT_BoardConcrete"
IRON, DARK, WHITE = "MAT_Iron", "MAT_Charcoal", "MAT_FrameWhite"
FLOORS = (6.35, 9.85, 13.2)


def _bay(p, face, u, z, w, h, o, closed=0.0, cols=2, rows=3, bevel=0.0):
    """Finestra amb llinda i ampit de pedra."""
    window(p, face, u, z, w, h, o - 0.30, frame=WHITE, cols=cols, rows=rows, sill=STONE, closed=closed)
    p.append(fbox(face, u, o + 0.02, z + h / 2 + 0.182, w + 0.44, 0.20, 0.34, STONE, bevel))


def town_hall():
    p = building()
    ox, oy = 10.8, 9.8
    closed = (0.0, 0.35, 0.0, 0.0, 0.7, 0.0, 0.2, 0.0, 1.0, 0.0, 0.5)
    # Planta baixa: arcs de pedra a banda i banda del portal
    arcs = [(u, 2.35, 1.9, 2.7) for u in (-9.0, -5.9, 5.9)]
    p.append(wall("s", -ox, -3.2, 0.0, 4.35, oy - 0.5, oy, BRICK, arcs[:2], bevel=0.02))
    p.append(wall("s", 3.2, 7.9, 0.0, 4.35, oy - 0.5, oy, BRICK, arcs[2:], bevel=0.02))
    for i, (u, z, w, h) in enumerate(arcs):
        window(p, "s", u, z, w, h, oy - 0.32, frame=IRON, cols=3, rows=4, sill=STONE, closed=0.0)
        arch(p, "s", u, 2.78, w + 0.02, 0.93, oy - 0.5, oy, BRICK, 8)
        for k in range(9):
            a = pi * k / 8
            p.append(box((0.30, 0.16, 0.42), (u + cos(a) * 1.175, -oy - 0.02, 2.78 + sin(a) * 1.155), (0, pi / 2 - a, 0), STONE, 0.0))
        for s in (-1, 1):
            p.append(fbox("s", u + s * 1.16, oy + 0.02, 1.92, 0.30, 0.16, 1.50, STONE, 0.02))
    # Plantes altes: pilastres de totxo i finestres altes entremig
    cols_u = (-9.0, -5.9, 5.9)
    upper = [(u, z, 1.35, 2.1) for z in FLOORS for u in cols_u]
    p.append(wall("s", -ox, -3.2, 4.35, 15.35, oy - 0.5, oy, BRICK, [h for h in upper if h[0] < 0], bevel=0.02))
    p.append(wall("s", 3.2, 7.9, 4.35, 15.35, oy - 0.5, oy, BRICK, [h for h in upper if h[0] > 0], bevel=0.02))
    for i, h in enumerate(upper):
        _bay(p, "s", *h, oy, closed[i % len(closed)])
        p.append(fbox("s", h[0], oy - 0.02, h[1] - 1.42, 1.35, 0.12, 0.44, RAW, 0.015))
    for u in (-10.55, -7.45, -4.1, 4.1, 7.6):
        p.append(fbox("s", u, oy + 0.10, 9.9, 0.55, 0.36, 10.7, BRICK, 0.02))
        p.append(fbox("s", u, oy + 0.12, 4.72, 0.70, 0.44, 0.34, STONE, 0.025))
        p.append(fbox("s", u, oy + 0.12, 15.12, 0.70, 0.44, 0.30, STONE, 0.025))
    # Laterals i darrere
    for j, face in enumerate("we"):
        us = (-6.6, -2.2, 2.2, 6.6) if face == "w" else (-2.6, 1.6, 6.0)
        holes = [(u, z, 1.35, 2.0) for z in (2.35,) + FLOORS for u in us]
        p.append(wall(face, -9.75 if face == "w" else -4.75, 9.75, 0.0, 15.35, ox - 0.5, ox, BRICK, holes, bevel=0.0))
        for i, h in enumerate(holes):
            _bay(p, face, *h, ox, closed[(i * 3 + j) % len(closed)], 2, 1)
        for u in (-8.9, -4.4, 0.0, 4.4, 8.9) if face == "w" else (-0.5, 3.8, 8.9):
            p.append(fbox(face, u, ox + 0.08, 7.9, 0.50, 0.30, 14.6, BRICK, 0.0))
    back = [(u, z, 1.2, 1.5) for z in (2.6,) + FLOORS for u in (-8, -4, 0, 4, 8)]
    p.append(wall("n", -ox, ox, 0.0, 15.35, oy - 0.5, oy, BRICK, back, bevel=0.0))
    for i, h in enumerate(back):
        window(p, "n", *h, oy - 0.3, frame=WHITE, cols=2, rows=1, sill=None, closed=closed[(i * 2) % len(closed)])
    # Sòcol, imposta i cornisa volada
    for face, u0, u1, o in (("s", -ox - 0.1, -3.3, oy), ("s", 3.3, 7.9, oy), ("n", -ox - 0.1, ox + 0.1, oy),
                            ("w", -oy, oy, ox), ("e", -4.7, oy, ox)):
        mid, w = (u0 + u1) / 2, u1 - u0
        p.append(fbox(face, mid, o + 0.02, 0.45, w, 0.32, 0.9, STONE, 0.03))
        p.append(fbox(face, mid, o + 0.04, 4.35, w, 0.30, 0.26, STONE, 0.02))
        p.append(fbox(face, mid, o + 0.14, 15.42, w + (0.7 if face in "sn" else 0), 0.62, 0.20, STONE, 0.02))
        p.append(fbox(face, mid, o + 0.06, 15.24, w, 0.40, 0.18, BOARD, 0.02))
        p.append(fbox(face, mid, o - 0.12, 15.98, w, 0.30, 0.95, BRICK, 0.02))
        p.append(fbox(face, mid, o - 0.12, 16.50, w + 0.06, 0.46, 0.12, STONE, 0.02))
    for i in range(24):
        u = -10.5 + i * 0.62
        if u < -3.4 or u > 3.4:
            p.append(fbox("s", u, oy + 0.18, 15.17, 0.20, 0.36, 0.24, STONE, 0.0))
    p.append(box((21.0, 19.0, 0.3), (0, 0, 15.45), mat_name="MAT_AsphaltRoof", bevel=0.0))
    # Cos central: torre del rellotge, que surt de la façana
    fo = 10.0
    trio = [(u, z, 1.05, 2.35) for z in (7.0, 10.65) for u in (-1.75, 0.0, 1.75)]
    p.append(wall("s", -3.25, 3.25, 5.55, 17.6, fo - 0.6, fo, BRICK, trio, bevel=0.02))
    for i, h in enumerate(trio):
        window(p, "s", *h, fo - 0.32, frame=WHITE, cols=2, rows=4, sill=None, closed=(0, 0.3, 0, 0.5, 0, 0)[i])
    for z in (5.62, 8.45, 9.25, 12.1):
        p.append(fbox("s", 0, fo + 0.02, z, 5.6, 0.24, 0.22, STONE, 0.02))
    for u in (-2.62, -0.87, 0.87, 2.62):
        for z in (7.02, 10.67):
            p.append(fbox("s", u, fo + 0.03, z, 0.34, 0.26, 2.75, STONE, 0.02))
    p.append(wall("s", -3.25, 3.25, 4.3, 5.55, fo - 0.6, fo, BRICK, bevel=0.02))
    for s, face in ((-1, "w"), (1, "e")):
        p.append(wall(face, -9.95, -6.0, 15.3, 17.6, 2.75, 3.25, BRICK, bevel=0.02))
        p.append(fbox("s", s * 3.05, fo + 0.10, 10.9, 0.62, 0.42, 13.3, BRICK, 0.025))
        p.append(fbox(face, -9.88, 3.20, 9.8, 0.35, 0.20, 11.0, BRICK, 0.0))
    p.append(wall("n", -3.25, 3.25, 15.3, 17.6, -6.5, -6.0, BRICK, bevel=0.02))
    p.append(box((7.1, 4.75, 0.22), (0, -8.0, 17.66), mat_name=STONE, bevel=0.03, segs=1))
    hip(p, -3.35, 3.35, -10.1, -5.9, 17.85, 1.25, 0.18)
    # Rellotge
    p.append(cylinder(1.36, 0.24, (0, -fo - 0.02, 14.45), (pi / 2, 0, 0), STONE, 32, 0.0))
    p.append(cylinder(1.12, 0.12, (0, -fo - 0.10, 14.45), (pi / 2, 0, 0), IRON, 32, 0.0))
    p.append(cylinder(0.98, 0.22, (0, -fo - 0.10, 14.45), (pi / 2, 0, 0), "MAT_SignWhite", 32))
    p.append(cylinder(0.94, 0.27, (0, -fo - 0.10, 14.45), (pi / 2, 0, 0), "MAT_SignWhite", 32))
    # Portal: brancals, fons fosc i porxo amb balcó de discursos
    p.append(wall("s", -3.2, 3.2, 0.0, 4.35, oy - 0.5, oy + 0.02, BRICK, [(0.0, 1.95, 2.9, 3.9)], bevel=0.02))
    p.append(fbox("s", 0, 10.02, 2.1, 2.85, 0.36, 4.0, DARK, 0.0))
    for s in (-1, 1):
        p.append(fbox("s", s * 1.52, 10.10, 2.0, 0.46, 0.66, 4.0, STONE, 0.03))
    p.append(fbox("s", 0, 10.10, 3.98, 3.50, 0.66, 0.44, STONE, 0.03))
    p.append(fbox("s", 0, 10.24, 3.52, 2.6, 0.10, 0.46, WHITE, 0.01))
    p.append(box((7.0, 3.0, 0.52), (0, -11.30, 4.85), mat_name=BOARD, bevel=0.03, segs=1))
    p.append(box((7.3, 3.2, 0.16), (0, -11.36, 5.16), mat_name=STONE, bevel=0.03, segs=1))
    for sx in (-2.55, 2.55):
        p.append(box((0.62, 0.62, 4.6), (sx, -12.40, 2.3), mat_name="MAT_ConcreteRaw", bevel=0.05, segs=2))
        p.append(box((0.86, 0.86, 0.28), (sx, -12.40, 0.14), mat_name="MAT_ConcreteDark", bevel=0.02, segs=1))
        p.append(box((0.80, 0.80, 0.22), (sx, -12.40, 4.44), mat_name=STONE, bevel=0.03, segs=1))
    for a, b in (((-3.45, -12.78), (3.45, -12.78)), ((-3.45, -12.78), (-3.45, -10.2)), ((3.45, -12.78), (3.45, -10.2))):
        railing(p, a, b, 5.28, IRON, 1.0, 0.24, 2.4)
    for i in range(3):
        d = 0.42
        y = -10.15 - d * (3 - i) + d / 2
        p.append(box((5.6 - i * 0.3, d + (0.02 if i < 2 else 0.0), 0.16 * (i + 1)), (0, y, 0.08 * (i + 1)), mat_name="MAT_ConcreteRaw", bevel=0.02, segs=1))
    p.append(box((4.6, 0.40, 0.478), (0, -9.98, 0.239), mat_name="MAT_ConcreteRaw", bevel=0.0))
    # Torre d'escales a llevant: gelosia de formigó de dalt a baix
    p.append(wall("s", 7.9, 11.0, 0.0, 17.2, 9.6, 10.1, BRICK, [(9.45, 9.0, 1.3, 12.6)], bevel=0.02))
    p.append(wall("e", -10.05, -4.7, 0.0, 17.2, 10.5, 11.0, BRICK, bevel=0.02))
    p.append(wall("w", -10.05, -4.7, 15.3, 17.2, -8.4, -7.9, BRICK, bevel=0.02))
    p.append(wall("n", 7.9, 11.0, 15.3, 17.2, 4.2, 4.7, BRICK, bevel=0.02))
    p.append(fbox("s", 9.45, 9.72, 9.0, 1.3, 0.03, 12.6, "MAT_GlassWindow", 0.0))
    for i in range(19):
        p.append(fbox("s", 9.45, 9.95, 3.0 + i * 0.667, 1.3, 0.26, 0.10, BOARD, 0.0))
    for u in (8.8, 9.45, 10.1):
        p.append(fbox("s", u, 9.97, 9.0, 0.10, 0.30, 12.6, BOARD, 0.0))
    p.append(fbox("s", 9.45, 9.98, 0.45, 3.3, 0.40, 0.9, STONE, 0.03))
    p.append(fbox("e", -7.4, 10.98, 0.45, 5.6, 0.20, 0.9, STONE, 0.03))
    p.append(box((3.6, 5.9, 0.24), (9.45, -7.4, 17.3), mat_name=STONE, bevel=0.03, segs=1))
    # Coberta: caseta, pal de la bandera i baixants
    p.append(box((4.4, 3.2, 1.9), (-5.6, 4.2, 16.5), mat_name=BRICK, bevel=0.03, segs=1))
    p.append(box((4.9, 3.7, 0.2), (-5.6, 4.2, 17.5), mat_name=BOARD, bevel=0.02, segs=1))
    p.append(cylinder(0.07, 5.8, (-9.2, -8.6, 18.5), mat_name="MAT_Steel", segments=12))
    p.append(cylinder(0.12, 0.12, (-9.2, -8.6, 21.36), mat_name="MAT_ChurchBronze", segments=12, bevel=0.03))
    for u in (-7.05, 7.2):
        downpipe(p, "s", u, oy, 15.0)
    for u in (-0.4, 5.0):
        downpipe(p, "w" if u < 0 else "e", u, ox, 15.0)
    return finish(p, "RB_TownHall")


ASSETS = {"RB_TownHall": town_hall}
