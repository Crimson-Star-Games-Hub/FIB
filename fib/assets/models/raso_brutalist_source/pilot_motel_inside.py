"""Interior del motel d'El Raso: recepció, passadís, habitacions i escala.

La planta és la de `fib/scripts/motel_layout.gd`. Cada paret és un folre prim
cap a la seva sala, perquè cada habitació pugui dur el seu paper pintat. Cada
GLB és una planta i Godot l'aixeca a la seva cota.
"""
import bmesh

import mansion_builder_lib as L
from pilot_car import new_object
from pilot_church_inside import arch_wall, hole
from pilot_facade import building, fbox, finish, place
from pilot_room_kit import CAP, CORNICE, SKIRT, balustrade, casing, ceiling, ring_strip, strip, wood_dado

WALL, CEIL, TRIM, WOOD, BEAM = "MAT_InnWall", "MAT_InnCeiling", "MAT_InnTrim", "MAT_InnWood", "MAT_InnBeam"
BOARDS, IRON, BRASS, TERRAZZO = "MAT_InnBoards", "MAT_FnIron", "MAT_FnBrass", "MAT_FnTerrazzo"
PAPERS = ("MAT_InnPaperOvals", "MAT_InnPaperStripes", "MAT_InnPaperFlora")
X0, X1, Z, WX = -17.85, 14.85, 13.85, 6.15
CZ, DOORS, DW, DH = 2.85, (-2.5, 4.5, 11.5), 1.2, 2.32
# Forat de la finestra RB_MotelWindow i escala que té a la façana oest
WIN, WEST = (2.22, 1.52), 0.72
WEST_Z = (-10.5, -6.5, -2.5, 2.5, 6.5, 10.5)
HOLE = (-11.9, -11.25)


def lining(p, face, u0, u1, o, h, mat, holes=(), side=-1):
    """Folre de paret: la cara vista és a `o` i mira cap a `side`."""
    a, b = (o, o + 0.02) if side < 0 else (o - 0.02, o)
    p.append(arch_wall(face, u0, u1, -0.02, h, a, b, mat, list(holes)))


def boards(p, face, u0, u1, o, h, gap=None, step=0.24, side=-1):
    """Taulons drets, cadascun una peça solta perquè la veta el segueixi."""
    bm = bmesh.new()
    n = round((u1 - u0) / step)
    w = (u1 - u0) / n

    def board(u, za, zb):
        q = w / 2 - 0.0015
        rows = [[bm.verts.new(place(face, u + x, o + side * d, z)) for z in (za, zb)] for x, d in ((-q, 0.001), (-q + 0.007, 0.012), (q - 0.007, 0.012), (q, 0.001))]
        # Tancat pel darrere: amb làmines obertes el recàlcul de normals les gira
        for r, s in zip(rows, rows[1:] + rows[:1]):
            bm.faces.new((r[0], r[1], s[1], s[0]))
        for k in (0, 1):
            bm.faces.new([r[k] for r in rows])
    for i in range(n):
        u = u0 + w * (i + 0.5)
        if gap and gap[0] < u < gap[1]:
            board(u, 0.0, gap[2])
            board(u, gap[3], h)
        else:
            board(u, 0.0, h)
    obj = new_object(bm, "Taulons", BOARDS)
    L._shade(obj, 20.0)
    p.append(obj)


def room(p, x0, x1, side, h, wz, paper):
    """Habitació: tres parets de paper, la de la finestra de fusta i bigues."""
    a, b, cx = x0 + 0.15, x1 - 0.15, (x0 + x1) / 2
    out, back = ("s", "n") if side > 0 else ("n", "s")
    lining(p, out, a, b, Z, h, BOARDS, [hole(cx, WIN[0], wz - WIN[1] / 2, wz + WIN[1] / 2)])
    boards(p, out, a, b, Z, h, (cx - WIN[0] / 2 - 0.10, cx + WIN[0] / 2 + 0.10, wz - WIN[1] / 2, wz + WIN[1] / 2))
    # `u` és menys la Z a les cares est i oest
    u0, u1 = sorted((-side * 3.15, -side * Z))
    lining(p, "e", u0, u1, b, h, paper)
    lining(p, "e", u0, u1, a, h, paper, side=1)
    inner = "s" if side > 0 else "n"
    lining(p, inner, a, b, 3.15, h, paper, [hole(cx, DW, -0.02, DH)], 1)
    for face, s0, s1, o, sd in ((out, a, b, Z, -1), ("e", u0, u1, b, -1), ("e", u0, u1, a, 1)):
        p.append(strip(face, s0, s1, o, 0.0, SKIRT, WOOD, sd))
    for s0, s1 in ((a, cx - 0.74), (cx + 0.74, b)):
        p.append(strip(inner, s0, s1, 3.15, 0.0, SKIRT, WOOD, 1))
    z0, z1 = (3.15, Z) if side > 0 else (-Z, -3.15)
    c = h - 0.05
    ceiling(p, (a, b, z0, z1), c, CEIL, [], [side * 5.7, side * 11.3], 0.17, 0.22, BEAM)
    p.append(ring_strip((a, b, z0, z1), c, CORNICE, TRIM))
    _ = back


def corridor(p, h, low, portal):
    """Passadís: arrambador de fusta, marcs de porta, cornisa i portalada."""
    a, b = -5.85, X1
    gaps = [(cx - DW / 2 - 0.13, cx + DW / 2 + 0.13) for cx in DOORS]
    spans, cur = [], a
    for g0, g1 in gaps:
        spans.append((cur, g0))
        cur = g1
    spans.append((cur, b))
    for face in "ns":
        lining(p, face, a, b, CZ, h, WALL, [hole(cx, DW, -0.02, DH) for cx in DOORS])
        wood_dado(p, face, spans, CZ, 1.02, WOOD, pitch=0.62)
        for cx in DOORS:
            casing(p, face, cx, 0.0, DW, DH, CZ, 3.15, WOOD, 0.13)
    lining(p, "e", -CZ, CZ, X1, h, WALL)
    wood_dado(p, "e", [(-CZ, CZ)], X1, 1.02, WOOD, pitch=0.62)
    ceiling(p, (a, b, -CZ, CZ), low, CEIL, [-3.6 + 3.5 * i for i in range(6)], [], 0.12, 0.16, BEAM)
    p.append(ring_strip((a, b, -CZ, CZ), low, CORNICE, TRIM))
    # Portalada de fusta entre la recepció i el passadís
    for s in (-1, 1):
        p.append(L.box((0.40, 0.19, portal), (-6.0, s * 2.945, portal / 2), mat_name=WOOD, bevel=0.012, segs=2))
        p.append(L.box((0.44, 0.23, 0.20), (-6.0, s * 2.945, 0.10), mat_name=WOOD, bevel=0.014, segs=2))
    p.append(L.box((0.42, 6.14, 0.17), (-6.0, 0, portal + 0.075), mat_name=WOOD, bevel=0.014, segs=2))
    for face, o, side in (("e", -5.85, 1), ("e", -6.15, -1)):
        lining(p, face, -3.05, 3.05, o, h, WALL, [hole(0.0, 5.9, -0.02, portal + 0.05)], side)


def lobby_walls(p, h, ground):
    """Recepció o replà: parets de guix, arrambador i forats de la façana oest."""
    wins = WEST_Z if ground else WEST_Z[:5]
    door = (0.0, 1.8, 2.62) if ground else (-10.0, 1.2, DH)
    # La finestra del nord cau darrere la paret de l'escala i va a la seva mida
    holes = [hole(-q, WIN[0] * WEST, 1.95 - WIN[1] * WEST / 2, 1.95 + WIN[1] * WEST / 2) for q in wins]
    lining(p, "w", -Z, Z, -X0, h, WALL, holes + [hole(door[0], door[1], -0.02, door[2])])
    casing(p, "w", door[0], 0.0, door[1], door[2], -X0, -X0 + 0.3, WOOD, 0.14)
    g0, g1 = door[0] - door[1] / 2 - 0.14, door[0] + door[1] / 2 + 0.14
    wood_dado(p, "w", [(-Z, g0), (g1, Z)], -X0, 1.02, WOOD, pitch=0.7)
    lining(p, "n", X0, -WX, Z, h, WALL)
    lining(p, "s", X0, -WX, Z, h, WALL)
    wood_dado(p, "s", [(X0, -WX)], Z, 1.02, WOOD, pitch=0.7)
    wood_dado(p, "n", [(HOLE[0] + 0.02, -WX)], Z, 1.02, WOOD, pitch=0.7)
    for s in (-1, 1):
        u0, u1 = sorted((s * 3.05, s * Z))
        lining(p, "e", u0, u1, -WX, h, WALL)
        wood_dado(p, "e", [(u0, u1)], -WX, 1.02, WOOD, pitch=0.7)


def stairs(p):
    """Escala de terratzo entre parets, amb cantoneres de llautó i passamà."""
    n, x0, run, rise = 14, -16.6, 4.7 / 14, 4.4 / 14
    for i in range(n):
        x, top = x0 + run * i, rise * (i + 1)
        y, w = 12.55, 2.60
        p.append(L.box((run + 0.03, w, 0.04), (x + run / 2 - 0.015, y, top - 0.02), mat_name=TERRAZZO, bevel=0.006, segs=1))
        p.append(L.box((0.024, w - 0.03, rise - 0.03), (x + 0.012, y, top - rise / 2 - 0.02), mat_name=WOOD, bevel=0.0, segs=1))
        p.append(L.box((0.035, w - 0.02, 0.006), (x + 0.012, y, top + 0.0005), mat_name=BRASS, bevel=0.0, segs=1))
    # Paret del costat del vestíbul, tancament de l'est i cantell del forjat
    p.append(L.box((4.72, 0.16, 4.41), (-14.24, 11.25, 2.205), mat_name=WALL, bevel=0.0, segs=1))
    p.append(L.box((0.10, 2.62, 4.38), (-11.93, 12.54, 2.17), mat_name=WALL, bevel=0.0, segs=1))
    p.append(L.box((1.30, 0.15, 0.55), (-17.22, 11.25, 4.13), mat_name=CEIL, bevel=0.012, segs=2))
    p.append(L.box((0.10, 0.20, 3.86), (-16.60, 11.25, 1.93), mat_name=WOOD, bevel=0.012, segs=2))
    wood_dado(p, "n", [(-16.53, -11.88)], 11.17, 1.02, WOOD, pitch=0.7)
    wood_dado(p, "e", [(11.17, Z)], -11.88, 1.02, WOOD, 1, 0.7)
    a, b = (-16.5, 11.40, 0.95 + rise), (-12.0, 11.40, 0.95 + rise + 4.5 * rise / run)
    p.append(L.bar3(a, b, 0.045, 0.06, WOOD, 0.012))
    for t in (0.06, 0.35, 0.65, 0.94):
        q = [a[i] + (b[i] - a[i]) * t for i in range(3)]
        p.append(L.bar3((q[0], 11.34, q[2] - 0.05), (q[0], 11.40, q[2] - 0.03), 0.014, 0.014, BRASS, 0.002))


def back_wall(p, h):
    """Paret de fusta darrere el taulell, on pengen les claus i el neó."""
    p.append(L.box((7.2, 0.18, h), (-11.5, 6.8, h / 2 - 0.01), mat_name=BOARDS, bevel=0.0, segs=1))
    for side in (-1, 1):
        boards(p, "n", -15.05, -7.95, 6.8 + side * 0.09, h - 0.01, side=side)
    for s in (-1, 1):
        p.append(L.box((0.10, 0.25, h - 0.02), (-11.5 + s * 3.60, 6.8, h / 2 - 0.01), mat_name=WOOD, bevel=0.012, segs=2))
        p.append(L.box((7.1, 0.032, 0.12), (-11.5, 6.8 + s * 0.10, 0.06), mat_name=WOOD, bevel=0.006, segs=1))


def pillar(p, z, h):
    c = (-15.5, -z)
    p.append(L.box((0.56, 0.56, h), (*c, h / 2 - 0.01), mat_name=WALL, bevel=0.02, segs=2))
    for a, b in ((0.0, 1.06), (h - 0.30, h - 0.05)):
        p.append(L.box((0.62, 0.62, b - a), (*c, (a + b) / 2), mat_name=WOOD, bevel=0.012, segs=2))
    p.append(L.box((0.66, 0.66, 0.05), (*c, 1.075), mat_name=WOOD, bevel=0.014, segs=2))
    p.append(L.box((0.66, 0.66, 0.12), (*c, 0.06), mat_name=WOOD, bevel=0.014, segs=2))


def floor(ground):
    p = building()
    L.AO_MIN_VALUE = 0.86
    h = 4.385 if ground else 3.60
    low = 3.90 if ground else 3.52
    lobby_walls(p, h, ground)
    corridor(p, h, low, 3.2 if ground else 3.0)
    for k, x0 in enumerate((-6.0, 1.0, 8.0)):
        for j, side in enumerate((1, -1)):
            room(p, x0, x0 + 7.0, side, 3.95 if ground else 3.57, 2.2 if ground else 1.95, PAPERS[(k + j + (0 if ground else 1)) % 3])
    if ground:
        main, bay = (X0, -WX, HOLE[1], Z), (HOLE[0], -WX, -Z, HOLE[1])
        ceiling(p, main, low, CEIL, [-15.2, -8.8], [-2.6, 8.6], 0.20, 0.24, BEAM)
        ceiling(p, bay, low, CEIL)
        stairs(p)
        back_wall(p, low + 0.03)
        pillar(p, 8.6, low + 0.02)
        pillar(p, -8.6, low + 0.02)
        for face, a, b, o in (("w", -Z, -HOLE[1] - 0.10, -X0), ("s", X0, -WX, Z), ("e", -Z, Z, -WX)):
            p.append(strip(face, a, b, o, low, CORNICE, TRIM))
        p.append(strip("n", HOLE[0], -WX, Z, low, CORNICE, TRIM))
    else:
        ceiling(p, (X0, -WX, -Z, Z), low, CEIL, [-15.2, -8.8], [-7.5, -2.6, 8.6], 0.16, 0.22, BEAM)
        p.append(ring_strip((X0, -WX, -Z, Z), low, CORNICE, TRIM))
        balustrade(p, (X0 + 0.04, 11.25, 0.02), (HOLE[0] - 0.05, 11.25, 0.02), IRON, WOOD, 1.02, 0.125, (0.0, 0.25, 0.5, 0.75, 1.0))
    return finish(p, "RB_MotelInside" + ("A" if ground else "B"))


ASSETS = {"RB_MotelInsideA": lambda: floor(True), "RB_MotelInsideB": lambda: floor(False)}
_ = (fbox, CAP)
