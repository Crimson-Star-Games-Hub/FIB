"""Interior del búnker de l'Inhibidor: túnel, vestíbul, passadís i tres sales.

La planta i les col·lisions són a `fib/scripts/bunker_shell.gd`. Tot va en
coordenades de món (Blender y = -Godot z).
"""
import random
from math import pi

import mansion_builder_lib as L
import pilot_concrete_kit as K
from pilot_car import loft
from pilot_deco_kit import rods
from pilot_facade import building, fbox, finish, place
from pilot_factory_inside import bolts

WALL, FRAME, CEIL, SKIRT = "MAT_BunkerWall", "MAT_BunkerFrame", "MAT_BunkerCeiling", "MAT_BunkerSkirt"
PAINT, LINE, BLACK, STEEL = "MAT_BunkerDado", "MAT_BunkerLine", "MAT_BunkerBlack", "MAT_BunkerSteel"
RUST, IRON, ZINC, SHADOW = "MAT_FnRust", "MAT_FnIron", "MAT_FnZinc", "MAT_FnShadow"

H, DADO = 3.4, 1.10
MARK = 0.0065  # cota de les marques pintades: per sobre del paviment


def room(rect, openings=(), frames=(), beams=(), seed=0, boards="z", drop=0.34, haunch=(0.62, 0.44)):
    """Sala encofrada.

    `rect` = (x0, x1, z0, z1) de Godot; `openings` = (cara, u, amplada, alçada,
    portal); `frames` = (eix, posició, costats); `beams` = nervis (x, z0, z1).
    """
    x0, x1, z0, z1 = rect
    p = building()
    walls = {"e": (x1, -z1, -z0), "w": (-x0, -z1, -z0), "s": (z1, x0, x1), "n": (-z0, x0, x1)}
    legs = {k: [] for k in walls}
    for axis, t, sides in frames:
        pair = ("w", "e") if axis == "z" else ("n", "s")
        for face, key in zip(pair, "lr"):
            if key in sides:
                legs[face].append(-t if axis == "z" else t)
    for i, (face, (o, a, b)) in enumerate(walls.items()):
        mine = [q for q in openings if q[0] == face]
        holes = [(u - w / 2, u + w / 2, -1, top) for _, u, w, top, _ in mine]
        K.board_wall(p, face, a - 0.02, b + 0.02, -0.02, H + 0.02, o, WALL, holes, seed + i, 0.30, 1.22, 0.0055)
        gaps = [(c - 0.16, d + 0.16) for c, d, _, _ in holes] + [(u - 0.17, u + 0.17) for u in legs[face]]
        spans = K.cuts(a, b, gaps)
        K.band(p, face, spans, o, -0.02, DADO, PAINT, 0.0085, 0.001)
        K.band(p, face, spans, o, DADO, DADO + 0.05, LINE, 0.0100, 0.001)
        K.band(p, face, spans, o, -0.02, 0.13, SKIRT, 0.026)
        items = []
        for c, d in spans:
            n = max(1, round((d - c) / 1.22))
            items += [(c + (d - c) * (k + 0.5) / n, o - 0.003, z) for k in range(n) for z in (1.52, 2.62)]
        K.plugs(p, face, items, FRAME, 0.020)
        for _, u, w, top, portal in mine:
            if portal:
                jambs(p, face, u, w, top, o)
    K.board_ceiling(p, x0 - 0.02, x1 + 0.02, z0 - 0.02, z1 + 0.02, H, CEIL, (), seed + 7, boards, 0.30, 1.8, 0.005)
    for axis, t, sides in frames:
        if axis == "z":
            K.frame(p, "z", x0, x1, t, 0.0, H, FRAME, 0.34, 0.20, drop, haunch, sides)
        else:
            K.frame(p, "x", z0, z1, t, 0.0, H, FRAME, 0.34, 0.20, drop, haunch, sides)
    for x, a, b in beams:
        K.beam(p, (x, -a, H - 0.17), (x, -b, H - 0.17), 0.20, 0.20, FRAME)
    return p


def jambs(p, face, u, w, top, o, t=0.15, proj=0.05):
    """Portal de formigó que només surt cap a la sala; el mur fa 0,4 m."""
    c, d = o + (0.39 - proj) / 2, 0.39 + proj
    for s in (-1, 1):
        p.append(fbox(face, u + s * (w / 2 + t / 2 - 0.010), c, top / 2 - 0.02, t, d, top + 0.04, FRAME, 0.018))
    p.append(fbox(face, u, c, top + 0.055, w + 2 * t - 0.02, d + 0.012, 0.13, FRAME, 0.018))


def hazard(p, x0, x1, z0, z1, step=0.30):
    """Franja de perill pintada a terra, amb les ratlles al biaix."""
    p.append(L.box((x1 - x0, z1 - z0, 0.012), ((x0 + x1) / 2, -(z0 + z1) / 2, MARK - 0.008), mat_name=BLACK, bevel=0.0, segs=1))
    along = x1 - x0 > z1 - z0
    a0, a1, b0, b1 = (x0, x1, z0, z1) if along else (z0, z1, x0, x1)
    skew, n = (b1 - b0) * 0.9, int((a1 - a0 - (b1 - b0) * 0.9) / step)
    pad = (a1 - a0 - skew - n * step + step / 2) / 2
    for i in range(n):
        q = a0 + pad + step * i
        pts = [(q, b0 + 0.012), (q + step / 2, b0 + 0.012), (q + step / 2 + skew, b1 - 0.012), (q + skew, b1 - 0.012)]
        pts = [(a, -b) if along else (b, -a) for a, b in pts]
        p.append(loft([[(x, y, z) for x, y in pts] for z in (MARK - 0.004, MARK + 0.0005)], "Ratlla", LINE))


def stripe(p, x0, x1, z0, z1):
    p.append(L.box((x1 - x0, z1 - z0, 0.010), ((x0 + x1) / 2, -(z0 + z1) / 2, MARK - 0.0055), mat_name=LINE, bevel=0.0, segs=1))


def drain(p, x0, x1, z0, z1):
    """Canal de desguàs amb reixa d'acer enrasada."""
    w, d = x1 - x0, z1 - z0
    c = ((x0 + x1) / 2, -(z0 + z1) / 2)
    p.append(L.box((w, d, 0.02), (*c, -0.004), mat_name=IRON, bevel=0.0, segs=1))
    p.append(L.box((w - 0.06, d - 0.06, 0.02), (*c, -0.003), mat_name=SHADOW, bevel=0.0, segs=1))
    along = w > d
    n = int(max(w, d) / 0.055)
    items = []
    for i in range(n):
        q = (i + 0.5) / n
        if along:
            x = x0 + 0.03 + (w - 0.06) * q
            items.append(((x, -z0 - 0.02, 0.011), (x, -z1 + 0.02, 0.011), 0.014))
        else:
            y = -z0 - 0.03 - (d - 0.06) * q
            items.append(((x0 + 0.02, y, 0.011), (x1 - 0.02, y, 0.011), 0.014))
    rods(p, items, IRON)


def trench(p, x0, x1, z0, z1, seed=0):
    """Tapes d'acer d'una rasa de cables."""
    rng = random.Random(seed)
    along = x1 - x0 > z1 - z0
    size = x1 - x0 if along else z1 - z0
    n = max(1, round(size / 0.92))
    d = size / n
    for i in range(n):
        q = d * (i + 0.5)
        x, z = (x0 + q, (z0 + z1) / 2) if along else ((x0 + x1) / 2, z0 + q)
        dims = (d - 0.012, z1 - z0) if along else (x1 - x0, d - 0.012)
        top = 0.010 + rng.uniform(0.0, 0.0025)
        p.append(L.box((*dims, 0.02), (x, -z, top - 0.010), mat_name=STEEL, bevel=0.003, segs=1))
        for s in (-1, 1):
            off = (0, s * (z1 - z0) * 0.32) if along else (s * (x1 - x0) * 0.32, 0)
            p.append(L.cylinder(0.022, 0.004, (x + off[0], -z + off[1], top + 0.0005), mat_name=SHADOW, segments=12))


def box_duct(p, x, z0, z1, y0, y1, w, seed=0):
    """Conducte rectangular de planxa: trams amb brida, reixetes i pletines."""
    n = max(1, round((z1 - z0) / 1.25))
    d = (z1 - z0) / n
    for i in range(n):
        a = -(z0 + d * i)
        b = a - d
        c = (a + b) / 2
        p.append(L.box((w, d - 0.004, y1 - y0), (x, c, (y0 + y1) / 2), mat_name=ZINC, bevel=0.006, segs=1))
        for k in (0.30, 0.70):  # nervi en creu de la planxa
            p.append(L.box((w + 0.010, 0.016, y1 - y0 + 0.010), (x, a - d * k, (y0 + y1) / 2), mat_name=ZINC, bevel=0.0, segs=1))
        p.append(L.box((w + 0.07, 0.030, y1 - y0 + 0.07), (x, a - 0.015, (y0 + y1) / 2), mat_name=ZINC, bevel=0.003, segs=1))
        for s in (-1, 1):
            p.append(L.box((0.022, 0.004, H + 0.02 - y0), (x + s * (w / 2 + 0.045), a - 0.045, (H + 0.02 + y0) / 2), mat_name=IRON, bevel=0.0, segs=1))
        p.append(L.box((w + 0.112, 0.030, 0.022), (x, a - 0.045, y0 - 0.016), mat_name=IRON, bevel=0.0, segs=1))
        if i % 2 == 1:
            p.append(L.box((w * 0.62, 0.50, 0.012), (x, c, y0 - 0.003), mat_name=IRON, bevel=0.002, segs=1))
            p.append(L.box((w * 0.62 - 0.05, 0.45, 0.012), (x, c, y0 - 0.0045), mat_name=SHADOW, bevel=0.0, segs=1))
            rods(p, [((x - w * 0.29, c - 0.20 + 0.045 * k, y0 - 0.012), (x + w * 0.29, c - 0.20 + 0.045 * k, y0 - 0.012), 0.010) for k in range(10)], IRON)


def conduits(p, face, u0, u1, o, zs, step=1.5):
    """Tubs elèctrics amb les seves brides."""
    for z, r in zs:
        K.pipe(p, [place(face, u0, o - 0.028 - r * 0.3, z), place(face, u1, o - 0.028 - r * 0.3, z)], r, ZINC, 0.0, 8)
    n = max(2, round((u1 - u0) / step))
    z0, z1 = min(z for z, _ in zs), max(z for z, _ in zs)
    for i in range(n):
        u = u0 + (u1 - u0) * (i + 0.5) / n
        p.append(fbox(face, u, o - 0.022, (z0 + z1) / 2, 0.028, 0.052, z1 - z0 + 0.07, IRON, 0.0))


def tunnel():
    p = room((-2.0, 2.0, 8.4, 16.0), [("n", 0.0, 4.0, 2.85, False), ("s", 0.0, 2.0, 2.6, True)],
             [("z", 10.72, "lr"), ("z", 14.05, "lr")], seed=5, boards="z", drop=0.15, haunch=(0.34, 0.34))
    box_duct(p, -0.86, 8.45, 14.95, 2.82, 3.20, 0.54)
    # Bastiment d'acer de la porta del clavegueram, amb els cantells ratllats
    for s in (-1, 1):
        p.append(fbox("s", s * 0.985, 15.87, 1.32, 0.16, 0.27, 2.66, STEEL, 0.008))
        for i in range(9):
            z = 0.22 + 0.28 * i
            pts = [(s * 0.985 - 0.07, z), (s * 0.985 + 0.07, z + 0.11), (s * 0.985 + 0.07, z + 0.24), (s * 0.985 - 0.07, z + 0.13)]
            p.append(loft([[place("s", u, o, q) for u, q in pts] for o in (15.738, 15.7315)], "Ratlla", LINE))
    p.append(fbox("s", 0.0, 15.87, 2.72, 2.13, 0.275, 0.16, STEEL, 0.008))
    bolts(p, "s", [(-0.96 + 0.24 * i, 15.732, 2.72) for i in range(9)], 0.016, IRON)
    p.append(fbox("s", 0.0, 16.36, 1.3, 2.1, 0.06, 2.7, SHADOW, 0.0))
    hazard(p, -0.94, 0.94, 15.42, 15.68)
    drain(p, 1.28, 1.46, 8.5, 15.2)
    for s, lo in ((-1, 8.5), (1, 8.5)):
        stripe(p, s * 0.80 - 0.04, s * 0.80 + 0.04, lo, 15.30)
    conduits(p, "e", -15.9, -8.5, 2.0, ((3.12, 0.014), (3.06, 0.011)))
    return finish(p, "BK_TunnelRoom")


def lobby():
    p = room((-8.0, 8.0, -6.0, 8.0), [("s", 0.0, 4.0, 2.85, True), ("n", 0.0, 8.0, 2.90, True), ("e", 0.0, 4.0, 2.85, True), ("w", 0.0, 4.0, 2.85, True)],
             [("z", -3.30, "lr"), ("z", 3.30, "lr")],
             [(x, a, b) for x in (-4.2, 0.0, 4.2) for a, b in ((-6.02, -3.45), (-3.15, 3.15), (3.45, 8.02))], seed=15, boards="x")
    hazard(p, -1.9, 1.9, 7.42, 7.68)
    hazard(p, -3.8, 3.8, -5.72, -5.46)
    for s in (-1, 1):
        a, b = sorted((s * 7.42, s * 7.68))
        hazard(p, a, b, -1.9, 1.9)
        stripe(p, s * 0.80 - 0.04, s * 0.80 + 0.04, -5.40, 7.36)
        a, b = sorted((s * 0.88, s * 7.36))
        stripe(p, a, b, -0.04, 0.04)
    for face, spans in (("e", ((-7.9, -2.3), (2.3, 5.9))), ("w", ((-7.9, -2.3), (2.3, 5.9)))):
        for a, b in spans:
            conduits(p, face, a, b, 8.0, ((2.92, 0.014), (2.86, 0.014), (2.81, 0.010)))
    return finish(p, "BK_LobbyRoom")


def corridor():
    p = room((-4.0, 4.0, -12.0, -6.4), [("s", 0.0, 8.0, 2.90, False), ("n", 0.0, 8.0, 2.90, False)],
             [("z", -7.30, ""), ("z", -8.97, ""), ("z", -10.64, "")], seed=25, boards="z")
    for s in (-1, 1):
        for z, r, mat, off in ((2.985, 0.072, RUST, 0.13), (2.80, 0.040, STEEL, 0.10)):
            K.flanged(p, [(s * (4.0 - off), 6.42, z), (s * (4.0 - off), 11.98, z)], r, mat, IRON, every=1.7, start=0.75)
        stripe(p, s * 0.80 - 0.04, s * 0.80 + 0.04, -11.05, -6.45)
    hazard(p, -3.6, 3.6, -11.50, -11.22)
    drain(p, -0.09, 0.09, -10.9, -6.6)
    return finish(p, "BK_CorridorRoom")


def control():
    p = room((-14.0, 14.0, -28.0, -12.4), [("s", 0.0, 8.0, 2.90, True)],
             [("z", -20.20, "lr")] + [("x", x, "lr") for x in (-7.25, -4.5, 4.5, 7.25)] + [("x", -10.36, "r"), ("x", 10.36, "r")], seed=35, boards="x")
    for s in (-1, 1):  # conduccions de les parets laterals
        for z, r, mat, off in ((2.86, 0.085, RUST, 0.34), (2.66, 0.050, STEEL, 0.32)):
            K.flanged(p, [(s * (14.0 - off), 12.45, z), (s * (14.0 - off), 27.95, z)], r, mat, IRON, every=3.0, start=1.2)
        for z in (-14.2, -18.4, -22.4, -26.4):
            K.hanger(p, "e" if s > 0 else "w", -z, 14.0, 2.86, 0.085, IRON, 0.435)
    # Safata de cables sobre els armaris de servidors
    for a, b in ((-13.6, -4.8), (4.8, 13.6)):
        for y in (27.42, 27.86):
            p.append(L.bar3((a, y, 2.52), (b, y, 2.52), 0.022, 0.065, ZINC, 0.0))
        n = int((b - a) / 0.30)
        rods(p, [((a + 0.15 + 0.30 * i, 27.42, 2.505), (a + 0.15 + 0.30 * i, 27.86, 2.505), 0.018) for i in range(n)], ZINC)
        rng = random.Random(int(a * 10))
        for i in range(6):
            r = rng.uniform(0.012, 0.020)
            pts = [(a + 0.05 + (b - a - 0.1) * k / 6, 27.48 + 0.062 * i + rng.uniform(-0.014, 0.014), 2.517 + r) for k in range(7)]
            K.pipe(p, pts, r, "MAT_FnBlack", 0.10, 7)
        for u in (a + 0.6, (a + b) / 2, b - 0.6):
            p.append(fbox("n", u, 27.80, 2.462, 0.045, 0.42, 0.04, IRON, 0.0))
            p.append(L.bar3((u, 27.99, 2.22), (u, 27.60, 2.45), 0.03, 0.03, IRON, 0.0))
    trench(p, -0.32, 0.32, -24.05, -20.05, 1)
    trench(p, -8.15, -0.36, -22.32, -21.68, 2)
    trench(p, 0.36, 8.15, -22.32, -21.68, 3)
    hazard(p, -3.45, 3.45, -23.98 - 0.26, -23.98)
    for s in (-1, 1):
        a, b = sorted((s * 3.20, s * 3.45))
        hazard(p, a, b, -27.5, -24.26)
        stripe(p, s * 0.80 - 0.04, s * 0.80 + 0.04, -18.0, -12.95)
    hazard(p, -3.6, 3.6, -12.88, -12.62)
    return finish(p, "BK_ControlRoom")


def side_room(name, s, seed):
    """Magatzem (s = -1) o sala de generadors (s = 1)."""
    rect = (-18.0, -8.4, -6.0, 6.0) if s < 0 else (8.4, 18.0, -6.0, 6.0)
    door = "e" if s < 0 else "w"
    p = room(rect, [(door, 0.0, 4.0, 2.85, True)], [("z", -2.55, "lr"), ("z", 2.55, "lr")],
             [(s * x, a, b) for x in (10.8, 15.6) for a, b in ((-6.02, -2.70), (-2.40, 2.40), (2.70, 6.02))], seed=seed, boards="x")
    a, b = sorted((s * 8.62, s * 8.88))
    hazard(p, a, b, -1.9, 1.9)
    return p


def storage():
    p = side_room("BK_StorageRoom", -1, 45)
    for x0, x1, z0, z1 in ((-17.0, -16.92, -5.0, 5.0), (-17.0, -12.0, -5.02, -4.94), (-17.0, -9.0, 4.76, 4.84)):
        stripe(p, x0, x1, z0, z1)
    conduits(p, "s", -17.9, -8.5, 6.0, ((2.92, 0.014), (2.86, 0.014)))
    conduits(p, "n", -17.9, -8.5, 6.0, ((2.92, 0.014),))
    drain(p, -13.3, -13.1, -4.0, 4.0)
    return finish(p, "BK_StorageRoom")


def generators():
    p = side_room("BK_GeneratorRoom", 1, 55)
    for z in (-3.1, 0.5):  # escapaments que travessen el sostre
        K.flanged(p, [(13.05, -z, 2.62), (13.05, -z, 3.44)], 0.085, RUST, IRON, every=0.6, start=0.12)
        p.append(L.lathe([(0.10, 3.41), (0.24, 3.41), (0.24, 3.388), (0.14, 3.36), (0.10, 3.36), (0.10, 3.41)], mat_name=STEEL, segments=24, loc=(13.05, -z, 0)))
    # Conducció de gasoil: del dipòsit als dos grups
    K.flanged(p, [(17.83, -5.9, 0.42), (17.83, 5.85, 0.42), (12.6, 5.85, 0.42)], 0.032, RUST, IRON, 0.12, every=2.6, start=0.5)
    conduits(p, "n", 8.5, 17.9, 6.0, ((2.92, 0.014), (2.86, 0.014), (2.81, 0.012)))
    drain(p, 9.55, 9.73, -5.2, 4.0)
    for z0, z1 in ((-4.05, -3.97), (1.37, 1.45)):
        stripe(p, 10.1, 13.95, z0, z1)
    stripe(p, 10.02, 10.10, -4.05, 1.45)
    stripe(p, 13.95, 14.03, -4.05, 1.45)
    return finish(p, "BK_GeneratorRoom")


ASSETS = {"BK_TunnelRoom": tunnel, "BK_LobbyRoom": lobby, "BK_CorridorRoom": corridor, "BK_ControlRoom": control,
          "BK_StorageRoom": storage, "BK_GeneratorRoom": generators}
