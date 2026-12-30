"""Interior de les tres fàbriques bessones: nau de dents de serra i serveis.

La planta és la de `fib/scripts/factory_layout.gd`. Aquí només hi ha el que es
veu; les col·lisions les posa `factory_shell.gd`.
"""
from math import cos, pi, sin

import bmesh

import mansion_builder_lib as L
from mansion_builder_lib import bar3
from pilot_car import loft, new_object
from pilot_church_inside import arch_wall, hole
from pilot_deco_kit import free_spans, rods, side_of
from pilot_facade import _frame, building, fbox, finish, flat, place
from pilot_room_kit import casing, ceiling, strip

WALL, DADO, LINE, CONC = "MAT_PlantWall", "MAT_PlantDado", "MAT_PlantLine", "MAT_PlantConcrete"
DECK, STEEL, FRAME, GLASS = "MAT_PlantDeck", "MAT_PlantSteel", "MAT_PlantFrame", "MAT_PlantGlass"
PLASTER, TILE, SHUTTER, ZINC, SHEET = "MAT_PlantPlaster", "MAT_PlantTile", "MAT_PlantShutter", "MAT_FnZinc", "MAT_FnGrey"

H, BAY, RISE = 10.0, 6.0, 1.95
HALL, DOCK = (-14.75, 14.75, -4.75, 9.75), (-3.75, 3.75, -9.75, -5.25)
OFFICE, CHANGE, TECH = (-14.75, -9.25, -9.75, -5.25), (-8.75, -4.25, -9.75, -5.25), (4.25, 14.75, -9.75, -5.25)
DOORS = (-11.5, -6.5, 9.5)
TIES = (-4.0, 0.0, 4.0, 8.0)
DADO_H = 1.5


def bolts(p, face, items, r=0.028, mat=STEEL):
    """Caps de rebló en una sola malla: (u, o, z)."""
    bm = bmesh.new()
    for u, o, z in items:
        rows = [[bm.verts.new(place(face, u + k * cos(pi * i / 3), o - d, z + k * sin(pi * i / 3))) for i in range(6)] for k, d in ((r, -0.004), (r * 0.9, 0.012), (r * 0.45, 0.020))]
        for a, b in zip(rows, rows[1:]):
            for i in range(6):
                bm.faces.new((a[i], a[(i + 1) % 6], b[(i + 1) % 6], b[i]))
        bm.faces.new(rows[-1])
        bm.faces.new(rows[0][::-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    p.append(new_object(bm, "Reblons", mat))


def beam_i(p, a, b, h, w, mat=STEEL, t=0.018):
    """Biga doble T entre dos punts; `h` va cap amunt."""
    for z in (-h / 2 + t / 2, h / 2 - t / 2):
        p.append(bar3((a[0], a[1], a[2] + z), (b[0], b[1], b[2] + z), w, t, mat, 0.0))
    p.append(bar3(a, b, t, h - 2 * t + 0.004, mat, 0.0))


def steel_window(p, face, u, z, w, h, o, seed=0):
    """Finestral d'acer de quarterons, amb llinda i ampit de formigó."""
    g = o + 0.24
    for s in (-1, 1):
        p.append(fbox(face, u + s * (w / 2 - 0.006), o + 0.13, z, 0.02, 0.30, h, PLASTER, 0.0))
    p.append(fbox(face, u, o + 0.12, z + h / 2 + 0.10, w + 0.50, 0.32, 0.22, CONC, 0.010))
    p.append(fbox(face, u, o + 0.10, z - h / 2 - 0.045, w + 0.26, 0.38, 0.11, CONC, 0.014))
    p.append(fbox(face, u, g + 0.022, z, w, 0.012, h, GLASS, 0.0))
    p.append(_frame(face, u, z, w - 0.02, h - 0.01, g - 0.030, g + 0.024, 0.055, FRAME))
    nx, nz = max(2, round(w / 0.50)), max(2, round(h / 0.46))
    sx, sz = (w - 0.12) / nx, (h - 0.12) / nz
    items = []
    for i in range(1, nx):
        uu = u - w / 2 + 0.06 + sx * i
        items.append((place(face, uu, g, z - h / 2 + 0.03), place(face, uu, g, z + h / 2 - 0.03), 0.026))
    for k in range(1, nz):
        zz = z - h / 2 + 0.06 + sz * k
        items.append((place(face, u - w / 2 + 0.03, g - 0.002, zz), place(face, u + w / 2 - 0.03, g - 0.002, zz), 0.024))
    rods(p, items, FRAME)
    # Batent basculant del mig, i algun vidre substituït per planxa
    c0, c1 = nx // 2 - 1, nx // 2 + 1
    ow, oh = sx * (c1 - c0), sz * 2
    ou, oz = u - w / 2 + 0.06 + sx * (c0 + c1) / 2, z - h / 2 + 0.06 + sz * (nz // 2 + (0 if nz < 5 else 1))
    p.append(_frame(face, ou, oz, ow + 0.03, oh + 0.03, g - 0.052, g + 0.004, 0.042, FRAME))
    p.append(fbox(face, ou, g - 0.075, oz - oh / 2 + 0.05, 0.03, 0.05, 0.12, FRAME, 0.006))
    for i, k in ((seed * 5 % nx, seed * 3 % nz), ((seed * 7 + 2) % nx, (seed + 1) % nz)):
        if seed % 3 != 1:
            p.append(fbox(face, u - w / 2 + 0.06 + sx * (i + 0.5), g + 0.007, z - h / 2 + 0.06 + sz * (k + 0.5), sx - 0.028, 0.010, sz - 0.028, SHEET, 0.0))


def pier(p, face, u, o, top, w=0.50):
    """Pilastra de maó amb base de formigó, pintura i mènsula."""
    p.append(fbox(face, u, o - 0.10, top / 2, w, 0.24, top, WALL, 0.012))
    p.append(fbox(face, u, o - 0.105, DADO_H / 2 + 0.11, w + 0.022, 0.255, DADO_H - 0.22, DADO, 0.012))
    p.append(fbox(face, u, o - 0.108, DADO_H + 0.022, w + 0.026, 0.262, 0.045, LINE, 0.0))
    p.append(fbox(face, u, o - 0.120, 0.115, w + 0.07, 0.30, 0.23, CONC, 0.018))
    p.append(fbox(face, u, o - 0.150, top - 0.09, w + 0.10, 0.40, 0.18, CONC, 0.014))
    p.append(fbox(face, u, o - 0.115, top - 0.25, w + 0.04, 0.31, 0.15, CONC, 0.012))


def dado(p, face, spans, o, mat=DADO, h=DADO_H, line=LINE, skirt=True):
    for a, b in spans:
        if b - a < 0.05:
            continue
        p.append(fbox(face, (a + b) / 2, o - 0.004, h / 2, b - a, 0.020, h, mat, 0.0))
        if line:
            p.append(fbox(face, (a + b) / 2, o - 0.006, h + 0.022, b - a, 0.022, 0.045, line, 0.0))
        if skirt:
            p.append(fbox(face, (a + b) / 2, o - 0.012, 0.075, b - a, 0.040, 0.15, CONC, 0.010))


def hall():
    p = building()
    # Est i oest: tres finestrals entre pilastres
    for face, o in (("e", 14.75), ("w", 14.75)):
        holes = []
        for k, z in enumerate((-2.0, 2.0, 6.0)):
            holes.append(hole(-z, 2.98, 6.30, 9.10))
            steel_window(p, face, -z, 7.70, 3.0, 2.80, o, k + (3 if face == "e" else 0))
        p.append(arch_wall(face, -9.75, 4.75, -0.02, H, o, o + 0.03, WALL, holes))
        for z in TIES:
            pier(p, face, -z, o, 9.64)
        edges = [-9.75] + [v for z in reversed(TIES) for v in (-z - 0.25, -z + 0.25)] + [4.75]
        dado(p, face, list(zip(edges[::2], edges[1::2])), o)
    # Sud
    holes = []
    for k, (x, w) in enumerate(((-12.35, 3.0), (-7.5, 3.8), (0.0, 5.2), (7.5, 3.8), (12.35, 3.0))):
        holes.append(hole(x, w - 0.02, 6.80, 9.10))
        steel_window(p, "s", x, 7.95, w, 2.30, 9.75, k + 1)
    p.append(arch_wall("s", -14.75, 14.75, -0.02, H, 9.75, 9.78, WALL, holes))
    for x in (-10, -5, 5, 10):
        pier(p, "s", x, 9.75, H, 0.44)
    edges = [-14.75] + [v for x in (-10, -5, 5, 10) for v in (x - 0.22, x + 0.22)] + [14.75]
    dado(p, "s", list(zip(edges[::2], edges[1::2])), 9.75)
    # Paret de serveis amb portes i pòrtic del moll
    holes = [hole(x, 1.80, -0.03, 2.60) for x in DOORS] + [hole(0.0, 8.0, -0.03, 6.0)]
    p.append(arch_wall("n", -14.75, 14.75, -0.02, H, 4.75, 4.78, WALL, holes))
    openings = [["n", x, 1.80 + 0.24, 0, 2.6, "door"] for x in DOORS] + [["n", 0.0, 8.0 + 0.42, 0, 6.0, "door"]]
    dado(p, "n", free_spans(HALL, "n", openings, 0.0), 4.75)
    for x in DOORS:
        casing(p, "n", x, 0.0, 1.86, 2.63, 4.75, 5.25, FRAME, width=0.14)
    for s in (-1, 1):
        for o in (4.70, 5.30):
            p.append(fbox("n", s * 4.09, o, 3.12, 0.24, 0.022, 6.24, STEEL, 0.004))
        p.append(fbox("n", s * 4.012, 5.0, 3.0, 0.020, 0.60, 6.0, STEEL, 0.0))
        p.append(fbox("n", s * 4.04, 4.97, 0.10, 0.32, 0.74, 0.20, CONC, 0.02))
    for o in (4.70, 5.30):
        p.append(fbox("n", 0, o, 6.17, 8.0, 0.022, 0.34, STEEL, 0.004))
    p.append(fbox("n", 0, 5.0, 6.012, 8.02, 0.58, 0.020, STEEL, 0.0))
    bolts(p, "n", [(s * (4.09 + q), 4.689, 0.35 + 0.42 * i) for s in (-1, 1) for q in (-0.07, 0.07) for i in range(14)] + [(-3.85 + 0.35 * i, 4.689, 6.17 + q) for i in range(23) for q in (-0.11, 0.11)])
    p.append(fbox("n", 0, 4.735, 6.62, 29.4, 0.06, 0.16, CONC, 0.012))
    # Conducte i canonades sobre la paret de serveis
    duct(p, (-12.6, 4.38, 7.55), (12.6, 4.38, 7.55), 0.21)
    for x in range(-12, 13, 3):
        p.append(L.box((0.05, 0.60, 0.05), (x, 4.52, 7.80), mat_name=STEEL, bevel=0.0, segs=1))
        p.append(L.torus(0.222, 0.012, (x, 4.38, 7.55), (0, pi / 2, 0), mat_name=STEEL, major_seg=20, minor_seg=4))
    for x in (-9.0, -1.0, 7.0):
        p.append(L.box((0.62, 0.05, 0.24), (x, 4.17, 7.50), mat_name=ZINC, bevel=0.0, segs=1))
        p.append(L.box((0.54, 0.02, 0.16), (x, 4.142, 7.50), mat_name="MAT_FnShadow", bevel=0.0, segs=1))
        rods(p, [((x - 0.27, 4.130, 7.44 + 0.04 * i), (x + 0.27, 4.130, 7.44 + 0.04 * i), 0.014) for i in range(4)], ZINC)
    for z, r, mat, a, b in ((6.98, 0.055, "MAT_FnRust", -14.7, 14.7), (6.83, 0.035, "MAT_FnCopper", -14.7, 9.5)):
        p.append(L.cylinder(r, b - a, ((a + b) / 2, 4.62, z), (0, pi / 2, 0), mat_name=mat, segments=12))
    for x in range(-14, 15, 2):
        p.append(L.box((0.03, 0.20, 0.30), (x, 4.655, 6.90), mat_name=STEEL, bevel=0.0, segs=1))
    # Tubs elèctrics i interruptors al costat de les portes
    for x in (-10.25, -5.25, 10.75):
        rods(p, [((x, 4.735, 1.50), (x, 4.735, 6.80), 0.022)], ZINC)
        p.append(L.box((0.13, 0.06, 0.18), (x, 4.72, 1.42), mat_name="MAT_FnGrey", bevel=0.010, segs=2))
        p.append(L.box((0.03, 0.04, 0.05), (x, 4.68, 1.42), mat_name="MAT_FnBakelite", bevel=0.004, segs=1))
    floor_marks(p)
    return finish(p, "FB_PlantHall")


def floor_marks(p):
    """Reixa del desguàs i línies de circulació, amb gruix de pintura."""
    p.append(L.box((18.0, 0.30, 0.006), (0, -3.42, 0.0045), mat_name="MAT_FnShadow", bevel=0.0, segs=1))
    for s in (-1, 1):
        p.append(L.box((18.06, 0.04, 0.014), (0, -3.42 + s * 0.15, 0.005), mat_name=STEEL, bevel=0.0, segs=1))
    rods(p, [((-8.95 + 0.075 * i, -3.56, 0.0095), (-8.95 + 0.075 * i, -3.28, 0.0095), 0.012) for i in range(240)], STEEL)
    for x, y, w, d in ((13.55, -2.2, 0.10, 13.0), (-13.55, -2.2, 0.10, 13.0), (-3.55, 7.6, 0.10, 4.2), (3.55, 7.6, 0.10, 4.2)):
        p.append(L.box((w, d, 0.008), (x, y, 0.0035), mat_name=LINE, bevel=0.0, segs=1))


def duct(p, a, b, r):
    """Conducte de planxa engrapada."""
    n = max(2, round((b[0] - a[0]) / 0.9))
    rings = []
    for i in range(n + 1):
        x = a[0] + (b[0] - a[0]) * i / n
        for dx, k in ((-0.016, r), (-0.012, r + 0.012), (0.012, r + 0.012), (0.016, r)):
            rings.append([(x + dx, a[1] + k * cos(2 * pi * j / 20), a[2] + k * sin(2 * pi * j / 20)) for j in range(20)])
    obj = loft(rings, "Conducte", ZINC)
    L._shade(obj, 40.0)
    p.append(obj)


def bay_frame(p, x0, broken=False):
    """Encavallada, corretges i vidriera d'una dent de serra."""
    x1 = x0 + BAY

    def at(t, z, dy=0.0):
        return (x0 + 0.04 + (BAY - 0.08) * t, -z, H + RISE * t - 0.13 + dy)
    for z in (-8.0,) + TIES:
        if broken and z in (0.0, 4.0):
            continue
        p.append(bar3(at(0, z), at(1, z), 0.09, 0.17, STEEL, 0.0))
        for t0, t1 in ((0.30, 0.30), (0.60, 0.60), (0.30, 0.0), (0.60, 0.30), (0.985, 0.60)):
            p.append(bar3((x0 + BAY * t1, -z, H - 0.06), at(t0, z, -0.06), 0.055, 0.05, STEEL, 0.0))
        p.append(bar3((x1 - 0.10, -z, H - 0.05), (x1 - 0.10, -z, H + RISE - 0.12), 0.09, 0.09, STEEL, 0.0))
    for t in (0.14, 0.36, 0.58, 0.80):
        spans = ((-9.85, -4.4), (6.2, 9.85)) if broken else ((-9.85, 9.85),)
        for a, b in spans:
            p.append(bar3(at(t, a, 0.125), at(t, b, 0.125), 0.07, 0.10, STEEL, 0.0))
    # Canal i vidriera
    gx = x1 - 0.05
    p.append(L.box((0.34, 19.7, 0.05), (min(x1 - 0.02, 14.7), 0, H + 0.02), mat_name=ZINC, bevel=0.0, segs=1))
    p.append(L.box((0.10, 19.7, 0.20), (gx, 0, H + 0.145), mat_name=CONC, bevel=0.0, segs=1))
    for z, h in ((H + 0.27, 0.05), (H + 1.03, 0.035), (H + RISE - 0.10, 0.06)):
        p.append(L.box((0.075, 19.7, h), (gx - 0.004, 0, z), mat_name=FRAME, bevel=0.0, segs=1))
    if not broken:
        p.append(L.box((0.012, 19.7, RISE - 0.36), (gx + 0.02, 0, H + 1.06), mat_name="MAT_PlantSkylight", bevel=0.0, segs=1))
    rods(p, [((gx - 0.01, -9.8 + 0.7 * i, H + 0.26), (gx - 0.01, -9.8 + 0.7 * i, H + RISE - 0.10), 0.030) for i in range(29)], FRAME)
    # Tancament de les testeres
    for face, o in (("s", 9.75), ("n", 9.75)):
        p.append(flat(face, [(x0, H - 0.01), (x1, H - 0.01), (x1, H + RISE + 0.02), (x0, H + 0.04)], o, o + 0.05, WALL, "Testera"))


def deck(p, x0, z0, z1, t0=0.0, t1=1.0):
    """Empostissat de taulons emblanquinats: cada tauló, un ressalt."""
    n = max(1, round((t1 - t0) * BAY / 0.24))
    pts = []
    for i in range(n):
        for q, d in ((0.0, 0.004), (0.03, 0.0), (0.97, 0.0), (1.0, 0.004)):
            t = t0 + (t1 - t0) * (i + q) / n
            pts.append((x0 + BAY * t, H + RISE * t + 0.055 + d))
    ring = pts + [(pts[-1][0], pts[-1][1] + 0.05), (pts[0][0], pts[0][1] + 0.05)]
    obj = loft([[(x, -z, y) for x, y in ring] for z in (z0, z1)], "Empostissat", DECK)
    L._shade(obj, 20.0)
    p.append(obj)


def ties(p):
    """Bigues de gelosia de paret a paret."""
    for z in TIES + (-8.0,):
        a, b = (-14.72, 14.72) if z > -5 else (-3.74, 3.74)
        for y, t in ((9.70, 0.12), (9.945, 0.09)):
            p.append(bar3((a, -z, y), (b, -z, y), 0.14, t, STEEL, 0.0))
        n = round((b - a) / 0.42)
        s = (b - a) / n
        rods(p, [((a + s * i, -z, 9.74 if i % 2 else 9.92), (a + s * (i + 1), -z, 9.92 if i % 2 else 9.74), 0.030) for i in range(n)], STEEL)


def roof():
    """Coberta sencera menys la quarta dent, que té variant esfondrada."""
    p = building()
    for i in (0, 1, 2, 4):
        bay_frame(p, -15.0 + BAY * i)
        deck(p, -15.0 + BAY * i, -9.95, 9.95)
    ties(p)
    return finish(p, "FB_PlantRoof")


def bay():
    p = building()
    bay_frame(p, 3.0)
    deck(p, 3.0, -9.95, 9.95)
    return finish(p, "FB_PlantBay")


def bay_ruin():
    """Dent esfondrada: el tauler obert, corretges penjant i cel."""
    p = building()
    bay_frame(p, 3.0, True)
    deck(p, 3.0, -9.95, -4.2)
    deck(p, 3.0, 6.6, 9.95)
    deck(p, 3.0, -4.2, -3.1, 0.0, 0.55)
    deck(p, 3.0, 5.7, 6.6, 0.35, 1.0)
    deck(p, 3.0, -4.2, 6.6, 0.0, 0.08)
    for a, b, w, t, m in (((4.1, -1.5, 10.2), (4.7, -0.6, 7.9), 0.24, 0.03, DECK), ((5.6, 3.9, 10.75), (6.3, 3.3, 8.7), 0.24, 0.03, DECK),
                          ((7.4, -6.3, 11.3), (7.1, -4.3, 9.0), 0.07, 0.10, STEEL), ((3.9, 4.3, 10.2), (4.2, 1.7, 9.9), 0.07, 0.10, STEEL),
                          ((6.6, 4.3, 11.05), (6.9, 2.2, 10.2), 0.07, 0.10, STEEL)):
        p.append(bar3(a, b, w, t, m, 0.0))
    return finish(p, "FB_PlantBayRuin")


def rooms():
    """Oficina, vestidor, sala tècnica i moll."""
    p = building()
    for rect, door, mat, h, line in ((OFFICE, -11.5, DADO, 1.20, LINE), (CHANGE, -6.5, TILE, 1.80, None), (TECH, 9.5, DADO, DADO_H, LINE)):
        for side in "nsew":
            o, a, b = side_of(rect, side)
            holes, cuts = [], []
            if side == "s":
                holes, cuts = [hole(door, 1.80, -0.03, 2.60)], [["s", door, 1.80 + 0.24, 0, 2.6, "door"]]
            elif side == "n" and rect is OFFICE:
                holes, cuts = [hole(-11.5, 2.0, -0.03, 2.8)], [["n", -11.5, 2.0 + 0.34, 0, 2.8, "door"]]
            p.append(arch_wall(side, a, b, -0.02, 3.62, o, o + 0.03, PLASTER, holes))
            dado(p, side, free_spans(rect, side, cuts, 0.0), o, mat, h, line)
        x0, x1, z0, z1 = rect
        ceiling(p, rect, 3.6, PLASTER, (), (z0 + 1.1, z1 - 1.0), 0.17, 0.28)
    casing(p, "n", -11.5, 0.0, 2.06, 2.83, 9.75, 9.95, FRAME, width=0.15, lining=False)
    # Moll: murs de maó, persiana de lames, caixa i finestral
    for side in "ew":
        o, a, b = side_of(DOCK, side)
        p.append(arch_wall(side, a, b, -0.02, H, o, o + 0.03, WALL))
        dado(p, side, [(a, b)], o)
    p.append(arch_wall("n", -3.75, 3.75, 6.0, H, 9.75, 9.78, WALL, [hole(0.0, 4.98, 7.55, 9.15)]))
    steel_window(p, "n", 0.0, 8.35, 5.0, 1.60, 9.75, 4)
    n = 48
    prof = []
    for i in range(n):
        z = 6.05 - 5.93 * i / n
        s = 5.93 / n
        prof += [(9.735, z), (9.712, z - s * 0.25), (9.706, z - s * 0.5), (9.712, z - s * 0.75)]
    prof += [(9.735, 0.12), (9.76, 0.12), (9.76, 6.05)]
    obj = loft([[(u, a, b) for a, b in prof] for u in (-3.70, 3.70)], "Persiana", SHUTTER)
    L._shade(obj, 28.0)
    p.append(obj)
    p.append(fbox("n", 0, 9.72, 0.065, 7.42, 0.07, 0.13, STEEL, 0.008))
    for s in (-1, 1):
        for o, d in ((9.655, 0.016), (9.735, 0.016)):
            p.append(fbox("n", s * 3.665, o, 3.03, 0.13, d, 6.06, STEEL, 0.0))
        p.append(fbox("n", s * 3.735, 9.70, 3.03, 0.016, 0.11, 6.06, STEEL, 0.0))
        p.append(fbox("n", s * 3.58, 9.50, 6.28, 0.06, 0.52, 0.60, STEEL, 0.006))
    p.append(fbox("n", 0, 9.50, 6.28, 7.10, 0.48, 0.52, SHUTTER, 0.05))
    p.append(fbox("n", 1.2, 9.665, 0.55, 0.30, 0.03, 0.05, STEEL, 0.006))
    beam_i(p, (-3.74, 6.5, 6.42), (3.74, 6.5, 6.42), 0.28, 0.16)
    # Topalls i cantoneres
    for s in (-1, 1):
        p.append(fbox("n", s * 2.55, 9.60, 0.42, 0.22, 0.14, 0.40, "MAT_FnRubber", 0.02))
    return finish(p, "FB_PlantRooms")


ASSETS = {"FB_PlantHall": hall, "FB_PlantRoof": roof, "FB_PlantBay": bay, "FB_PlantBayRuin": bay_ruin, "FB_PlantRooms": rooms}
