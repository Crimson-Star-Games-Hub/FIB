"""Furgonetes dels anys 50-80, sense marques: xapa ondulada, caixa arrodonida
(passatgers, tancada, oberta amb càrrega), camper, gelats, cremada i blindada."""
from math import atan, cos, pi, radians, sin, tau

import bpy
from mathutils import Matrix

import mansion_builder_lib as L
from furn_lib import P, add, bar, bottle, carton, cushion, cyl, group, pipe, ring, sheet, turn
from pilot_car import crush, loft
from res_furgonetes_lib import (CHROME, DARK, GLASS, IRON, RUBBER, STEEL, axle, box, bumper, crate, curtain, dash, drum, handle, headlamp, hinge, lettering, lever, made,
                                mirror, plate, sack, seats, tail, underbody, van_body, wheel, wiper)

FAMILY = "vehicles"
RUST, MESH = "MAT_Rust", "MAT_FnIron"

# --- Furgoneta de caixa arrodonida (anys setanta) -----------------------------
BUS = {
    "sill": 0.37, "roof": 1.93, "roof_r": (0.24, 0.17), "crown": 0.035, "round": (0.22, 0.15), "bow": (0.15, 0.05),
    "half": [(0.37, 0.80), (0.60, 0.855), (0.98, 0.865), (1.10, 0.85), (1.93, 0.725)],
    "front": [(0.37, 2.06), (0.60, 2.16), (0.98, 2.17), (1.10, 2.13), (1.78, 1.74), (1.93, 1.58)],
    "rear": [(0.37, -2.10), (0.70, -2.18), (1.05, -2.17), (1.75, -2.00), (1.93, -1.92)], "levels": [0.99, 1.04, 1.09],
}
AX_F, AX_R, WR = 1.17, -1.23, 0.325
SHIELD = [(-0.71, 1.13), (0.71, 1.13), (0.61, 1.71), (-0.61, 1.71)]
DOOR = [(0.70, 0.44), (0.74, 0.62), (0.84, 0.78), (1.02, 0.88), (1.36, 0.88), (1.60, 0.76), (1.66, 0.90), (1.64, 1.10), (1.27, 1.78), (0.70, 1.78)]
WIN_F = [(0.78, 1.13), (1.52, 1.13), (1.21, 1.69), (0.78, 1.69)]
SLIDE = [(-0.42, 0.45), (0.62, 0.45), (0.62, 1.78), (-0.42, 1.78)]
WIN_S = [(-0.33, 1.13), (0.53, 1.13), (0.53, 1.69), (-0.33, 1.69)]
WIN_1 = [(-1.05, 1.13), (-0.52, 1.13), (-0.52, 1.69), (-1.05, 1.69)]
WIN_2 = [(-1.80, 1.13), (-1.16, 1.13), (-1.16, 1.69), (-1.72, 1.69)]
GATE = [(-0.66, 1.00), (0.66, 1.00), (0.58, 1.76), (-0.58, 1.76)]
WIN_B = [(-0.55, 1.12), (0.55, 1.12), (0.49, 1.64), (-0.49, 1.64)]


def bus(paint, top=None, panes="RL", open_door=False, dead=False, glass=GLASS, front_seats=True, chrome=CHROME, tyres=(0, 0, 0, 0), rear_open=False):
    """`panes`: costats amb finestres de passatgers; `open_door`: corredora oberta."""
    b = van_body(BUS, paint)
    seal = None if dead else RUBBER
    b.window("F", SHIELD, 0.09, glass=glass, seal=seal)
    for f in "RL":
        b.window(f, WIN_F, 0.06, glass=glass, seal=seal)
        b.groove(f, DOOR, 0.05)
        if f in panes:
            for w in (WIN_1, WIN_2):
                b.window(f, w, 0.07, glass=glass, seal=seal)
            if f == "L":
                b.window(f, WIN_S, 0.07, glass=glass, seal=seal)
    if "R" in panes:
        b.hole("R", WIN_S, 0.07)
    b.groove("R", SLIDE, 0.06)
    b.groove("B", GATE, 0.08)
    b.groove("B", [(-0.56, 0.52), (0.56, 0.52), (0.60, 0.92), (-0.60, 0.92)], 0.07)
    b.hole("B", WIN_B, 0.08)
    # Preses d'aire del motor, darrere.
    for f in "RL":
        for i in range(6):
            y = -1.88 + i * 0.055
            b.tools.append(b.prism(f, [(y, 1.78 - 0.055), (y + 0.026, 1.78 - 0.055), (y + 0.026, 1.80), (y, 1.80)], 0.008, 0.70))
    for y in (AX_F, AX_R):
        b.arch(y, WR + 0.02, 0.385, BUS["sill"])
    b.finish((1.045, top) if top else None)
    if top and not dead:
        for f, line in (("R", [(1.66, 1.045), (-1.95, 1.045)]), ("L", [(-1.95, 1.045), (1.66, 1.045)]), ("F", [(-0.74, 1.045), (0.74, 1.045)])):
            b.trim(f, line, 0.009, 0.010, chrome, 0.02)
    shift = (0.075, -0.98, 0) if open_door else (0, 0, 0)
    with group(shift):
        if open_door:
            b.detach("R", SLIDE, 0.06)
        if "R" in panes:
            b.glaze("R", WIN_S, 0.07, glass=glass, seal=seal)
        if not dead:
            handle(b, "R", 0.50, 0.96, chrome)
    if open_door:
        b.trim("R", [(-0.42, 1.0), (-1.92, 1.0)], 0.016, 0.012, CHROME, 0.02)
    if rear_open:
        h = b.on("B", 0, 1.78)
        with group(h, (radians(-78), 0, 0)):
            with group(-h):
                b.detach("B", GATE, 0.08, lo=1.75)
                b.glaze("B", WIN_B, 0.08, glass=glass, seal=seal)
        for s in (-1, 1):
            bar((s * 0.55, -2.05, 1.62), (s * 0.56, -2.40, 1.90), 0.014, 0.014, STEEL)
    else:
        b.glaze("B", WIN_B, 0.08, glass=glass, seal=seal)
        if not dead:
            handle(b, "B", 0, 1.045, chrome, 0.11)
    underbody(-1.95, 1.75, 0.36)
    for y in (AX_F, AX_R):
        axle(y, WR, 0.62, y < 0)
    for i, (s, y) in enumerate(((-1, AX_F), (1, AX_F), (-1, AX_R), (1, AX_R))):
        wheel(s * 0.745, y, WR, 0.17, flat=tyres[i] == 1, bare=tyres[i] == 2)
    if front_seats:
        seats(0.98, 0.74, 0.50, (-0.40, 0.40), RUST if dead else "MAT_CarSeat", 0.58, dead)
        # Coixí de roda sota els seients i tarima del davant.
        box((1.50, 0.62, 0.24), (0, 1.02, 0.55), DARK, 0.03)
    dash(1.72, 0.98, 0.70, -0.40, 0.21, 66, DARK, RUST if dead else RUBBER, 0.24)
    lever(0.0, 1.45, 0.42, 0.34)
    return b


def bus_face(b, dead=False, bump=CHROME, ring_mat=None):
    """Cara del davant: fars, intermitents, graella baixa i para-xocs."""
    ring_mat = ring_mat or (RUST if dead else CHROME)
    for s in (-1, 1):
        p = b.on("F", s * 0.56, 0.80, 0.006)
        if dead:
            turn([(0, -0.05), (0.09, -0.05), (0.105, -0.01), (0.108, 0.008), (0.098, 0.012), (0.09, -0.03), (0, -0.04)], RUST, p, (radians(-90), 0, 0), 24)
        else:
            headlamp(p, 0.095, ring_mat)
            q = b.on("F", s * 0.60, 1.005)
            with group(q, (0, 0, -s * 0.45)):
                box((0.14, 0.03, 0.05), (0, 0.006, 0), "MAT_CarAmber", 0.012)
    b.trim("F", [(-0.36, 0.88), (0.36, 0.88), (0.36, 0.99), (-0.36, 0.99)], 0.008, 0.010, ring_mat, 0.045, True)
    for i in range(4):
        b.trim("F", [(-0.33, 0.904 + i * 0.021), (0.33, 0.904 + i * 0.021)], 0.005, 0.007, DARK, 0.01)
    if bump:
        bumper(2.13, 0.50, 0.845, True, bump, 0.065, 0.34, 0.075)
        bumper(-2.21, 0.50, 0.84, False, bump, 0.06, 0.26, 0.03)
    if not dead:
        plate((0, 2.243, 0.50))
        plate((0, -2.272, 0.50), False)
        for x0 in (-0.42, 0.22):
            wiper(b, x0, 1.095, x0 + 0.30, 1.32)
        for f in "RL":
            handle(b, f, 0.83, 0.96)
            mirror(b, f, 1.55, 1.10, 0.16, 0.13)
            for v in (0.98, 1.10):
                hinge(b, f, 1.675 if v < 1 else 1.655, v)
        for s in (-1, 1):
            tail(b, s * 0.70, 0.79)


def bench(y, w=1.36, mat="MAT_CarSeat", z=0.66):
    cushion((w, 0.46, 0.14), (0, y, z), mat, 0.18, (radians(4), 0, 0), 0.05, 0.004, 8, None, 2, 0.015)
    cushion((w, 0.52, 0.12), (0, y - 0.28, z + 0.28), mat, 0.2, (radians(76), 0, 0), 0.05, 0.004, 8, None, 5)
    for x in (-w * 0.36, w * 0.36):
        box((0.05, 0.36, z - 0.46), (x, y, (z + 0.34) / 2), STEEL, 0.006)


def passenger():
    b = bus("MAT_RvCarSky", "MAT_RvCarWhite", tyres=(1, 0, 0, 1))
    bus_face(b)
    bench(0.05)
    bench(-0.82)
    # Baca baixa.
    for s in (-1, 1):
        pipe([(s * 0.60, 0.75, 2.02), (s * 0.60, -1.70, 2.02)], 0.011, CHROME, 0, 8, 1)
        for y in (0.6, -0.2, -0.95, -1.6):
            pipe([b.on("T", s * 0.62, y, -0.004), (s * 0.60, y, 2.02)], 0.009, CHROME, 0, 7, 1)
    for i in range(6):
        y = 0.68 - 0.47 * i
        bar((-0.60, y, 2.02), (0.60, y, 2.02), 0.022, 0.012, CHROME)


def panel():
    b = bus("MAT_RvCarOlive", None, "", tyres=(0, 1, 0, 0))
    bus_face(b, bump="MAT_RvCarGrey", ring_mat=CHROME)
    # Nervis de reforç on la versió de passatgers té finestres.
    for f in "RL":
        for w in (WIN_1, WIN_2) + ((WIN_S,) if f == "L" else ()):
            b.trim(f, w, 0.011, 0.007, b.paint, 0.07, True)
    # Escala de mà lligada al sostre.
    for s in (-1, 1):
        for y in (0.55, -1.45):
            pipe([b.on("T", s * 0.60, y, -0.004), (s * 0.58, y, 2.03)], 0.011, IRON, 0, 8, 1)
        bar((s * 0.17 + 0.18, 1.05, 2.075), (s * 0.17 + 0.18, -1.95, 2.075), 0.028, 0.055, "MAT_RvWoodGrey", 0.004)
    for y in (0.55, -1.45):
        bar((-0.60, y, 2.035), (0.60, y, 2.035), 0.035, 0.022, IRON)
    for i in range(10):
        cyl(0.014, 0.33, (0.18, 0.88 - i * 0.30, 2.075), "MAT_RvWoodGrey", (0, pi / 2, 0), 8)


def loaded():
    b = bus("MAT_RvCarOrange", None, "", open_door=True, tyres=(0, 0, 1, 0))
    bus_face(b, bump=CHROME)
    floor = 0.412
    box((1.50, 2.30, 0.014), (0, -0.70, floor + 0.004), "MAT_FnPine", 0.0)
    z = floor + 0.012
    crate((0.62, 0.50, 0.44), (0.33, 0.32, z), 0.05, lid=True)
    crate((0.50, 0.42, 0.34), (0.30, 0.31, z + 0.462), -0.08)
    for i in range(6):
        bottle(0.15 + (i % 3) * 0.14, 0.23 + (i // 3) * 0.15, z + 0.485, 0.04, 0.30, tag=False)
    carton((0.52, 0.42, 0.40), (-0.36, 0.30, z), pi / 2 + 0.06, seed=3)
    carton((0.46, 0.38, 0.34), (-0.34, 0.28, z + 0.405), pi / 2 - 0.12, seed=4)
    carton((0.44, 0.40, 0.36), (0.44, -0.20, z), pi / 2 + 0.03, open_=True, seed=6)
    carton((0.54, 0.44, 0.44), (-0.18, -0.24, z), pi / 2 + 0.10, seed=8)
    carton((0.40, 0.34, 0.28), (-0.15, -0.23, z + 0.445), pi / 2 - 0.2, seed=9)
    sack(0.30, -0.66, z, 0.3, seed=2)
    sack(0.26, -0.68, z + 0.19, -0.1, seed=3)


# --- Camper -------------------------------------------------------------------

def camper():
    b = bus("MAT_RvCarMint", "MAT_RvCarCream", tyres=(1, 1, 0, 0))
    bus_face(b)
    for f in "RL":
        for w in (WIN_S, WIN_1, WIN_2):
            if f == "R" and w is WIN_S:
                curtain(b, f, w[0][0] + 0.02, w[0][0] + 0.32, 1.12, 1.68, "MAT_FnCheck", folds=4)
                curtain(b, f, w[1][0] - 0.24, w[1][0] - 0.02, 1.12, 1.68, "MAT_FnCheck", folds=3)
            else:
                curtain(b, f, w[0][0] + 0.05, w[1][0] - 0.02, 1.12, 1.68, "MAT_FnCheck", folds=7)
    # Moble de cuina baix i llit del darrere.
    box((0.42, 0.95, 0.60), (-0.55, 0.12, 0.72), "MAT_FnOak", 0.01)
    box((0.45, 0.98, 0.025), (-0.55, 0.12, 1.035), "MAT_FnFormica", 0.006)
    cushion((1.40, 0.95, 0.14), (0, -1.35, 0.97), "MAT_FnCheck", 0.1, r=0.05, n=8)
    box((1.42, 0.95, 0.46), (0, -1.35, 0.66), "MAT_FnOak", 0.01)
    # Sostre elevable: marc, acordió de lona i tapa bombada, amb la frontissa al davant.
    y0, y1, hw, z0 = -1.55, 0.70, 0.56, 1.955
    box((2 * hw + 0.08, y1 - y0 + 0.08, 0.05), (0, (y0 + y1) / 2, z0 - 0.004), "MAT_RvCarCream", 0.015)
    lift = lambda y: 0.05 + 0.56 * (y1 - y) / (y1 - y0)
    n = 9
    rings = []
    outline = [(-hw, y0), (0, y0), (hw, y0), (hw, y0 * 0.6 + y1 * 0.4), (hw, y0 * 0.2 + y1 * 0.8), (hw, y1), (0, y1), (-hw, y1), (-hw, y0 * 0.2 + y1 * 0.8), (-hw, y0 * 0.6 + y1 * 0.4)]
    for i in range(n + 1):
        t = i / n
        k = 0.955 if i % 2 else 0.99
        rings.append([(x * k, (y - (y0 + y1) / 2) * (0.975 if i % 2 else 0.99) + (y0 + y1) / 2, z0 + 0.015 + lift(y) * t) for x, y in outline])
    canvas = loft(rings, "Lona", "MAT_RvCanvasOrange")
    L._shade(canvas, 25)
    add(canvas)
    slope = -(lift(y0) - lift(y1)) / (y1 - y0)
    a = atan(slope)
    with group((0, y1, z0 + 0.015 + lift(y1)), (a, 0, 0)):
        ln = (y1 - y0) / cos(a)
        rows = []
        for e, z in ((0.0, -0.03), (-0.012, 0.0), (0.0, 0.03), (0.03, 0.062), (0.10, 0.085), (0.24, 0.10), (0.45, 0.106)):
            hx, y_a, y_b = hw + 0.05 - e, 0.05 - e, -ln - 0.05 + e
            r = max(0.02, 0.12 - e * 0.2)
            pts = []
            for cx, cy, a0 in ((hx - r, y_a - r, 0), (-hx + r, y_a - r, 1), (-hx + r, y_b + r, 2), (hx - r, y_b + r, 3)):
                pts += [(cx + r * cos(a0 * pi / 2 + q * pi / 8), cy + r * sin(a0 * pi / 2 + q * pi / 8), z) for q in range(5)]
            rows.append(pts)
        lid = loft(rows, "Tapa", "MAT_RvCarCream")
        L._shade(lid, 40)
        add(lid)
        for x in (-0.3, -0.1, 0.1, 0.3):
            box((0.05, ln * 0.7, 0.012), (x, -ln * 0.52, 0.107), "MAT_RvCarCream", 0.005)
    # Roda de recanvi al davant, amb funda.
    p = b.on("F", 0, 0.86)
    with group((0, p.y + 0.10, 0.80), (radians(-88), 0, 0)):
        turn([(0, 0.075), (0.18, 0.082), (0.27, 0.070), (0.315, 0.035), (0.325, 0), (0.315, -0.05), (0.26, -0.085), (0, -0.085)], "MAT_RvCanvasSand", segs=32)
        ring(0.318, 0.006, (0, 0, 0.022), "MAT_RvCanvasOrange", a=32, b=6)


# --- Xapa ondulada de morro xato ----------------------------------------------
RIB = {
    "sill": 0.34, "roof": 2.24, "roof_r": (0.16, 0.13), "crown": 0.05, "round": (0.13, 0.07), "bow": (0.05, 0.015), "soft": 0.025,
    "half": [(0.34, 0.95), (2.24, 0.93)],
    "front": [(0.34, 2.06), (0.50, 2.12), (1.00, 2.11), (1.16, 2.04), (1.235, 1.72), (2.05, 1.58), (2.24, 1.50)],
    "rear": [(0.34, -2.20), (2.24, -2.18)], "ribs": (0.10, 0.014, 0.47, 2.02), "levels": [1.04, 1.09, 1.13, 1.16, 1.18, 1.20, 1.22, 1.24, 1.27],
}


def corrugated(paint="MAT_RvCarGrey", serving=False):
    spec = dict(RIB)
    if serving:
        spec["ribs"] = (0.10, 0.013, 0.45, 0.96)
    b = van_body(spec, paint)
    for s in (-1, 1):
        w = [(0.05, 1.32), (0.80, 1.32), (0.77, 1.98), (0.05, 1.98)]
        b.window("F", [(s * x, z) for x, z in (w if s > 0 else w[::-1])], 0.05, fat=1.1)
    door = [(0.62, 0.45), (0.80, 0.55), (0.95, 0.82), (1.20, 0.90), (1.50, 0.88), (1.53, 1.24), (1.42, 2.05), (0.62, 2.05)]
    for f in "RL":
        b.window(f, [(0.72, 1.30), (1.42, 1.30), (1.34, 1.96), (0.72, 1.96)], 0.05, fat=1.3)
        b.groove(f, door, 0.05, deep=0.014)
        b.arch(1.30, 0.355, 0.40, spec["sill"], 0.32)
        b.arch(-1.30, 0.355, 0.40, spec["sill"], 0.32)
    # Portes del darrere, de dues fulles altes i una de baixa.
    b.groove("B", [(-0.80, 0.98), (0.80, 0.98), (0.80, 2.06), (-0.80, 2.06)], 0.05)
    b.groove("B", [(-0.80, 0.45), (0.80, 0.45), (0.80, 0.95), (-0.80, 0.95)], 0.04)
    b.groove("B", [(0, 0.99), (0, 2.05)], 0, False)
    for s in (-1, 1):
        w = [(0.12, 1.42), (0.66, 1.42), (0.66, 1.92), (0.12, 1.92)]
        b.window("B", [(s * x, z) for x, z in (w if s > 0 else w[::-1])], 0.05)
    slide = [(-0.72, 0.45), (0.50, 0.45), (0.50, 2.02), (-0.72, 2.02)]
    hatch = [(-1.62, 1.12), (0.42, 1.12), (0.42, 2.00), (-1.62, 2.00)]
    if serving:
        b.hole("R", hatch, 0.05)
        b.glaze("R", hatch, 0.05, glass=None, seal="MAT_CarChrome", fat=1.3)
    else:
        b.groove("R", slide, 0.05, deep=0.016)
    b.finish()
    # Graella ampla de lames i capó amb nervis.
    b.trim("F", [(-0.44, 0.56), (0.44, 0.56), (0.44, 1.02), (-0.44, 1.02)], 0.016, 0.016, CHROME if serving else paint, 0.08, True)
    box((0.84, 0.03, 0.42), (0, b.on("F", 0, 0.8).y - 0.004, 0.79), DARK, 0.0)
    for i in range(7):
        b.trim("F", [(-0.41, 0.61 + i * 0.06), (0.41, 0.61 + i * 0.06)], 0.013, 0.022, CHROME, 0.01)
    for x in (-0.60, -0.40, -0.20, 0.0, 0.20, 0.40, 0.60):
        path = [(x, 1.10), (x, 1.15), (x, 1.185), (x, 1.215), (x, 1.24)]
        b.trim("F", path, 0.010, 0.010, paint, 0.0)
    for s in (-1, 1):
        p = b.on("F", s * 0.68, 0.86)
        turn([(0.05, -0.16), (0.085, -0.10), (0.112, -0.02), (0.116, 0.03), (0, 0.03)], paint, (p.x, p.y + 0.05, p.z), (radians(-90), 0, 0), 24)
        headlamp((p.x, p.y + 0.09, p.z), 0.098)
        box((0.09, 0.03, 0.045), b.on("F", s * 0.70, 0.62, 0.006), "MAT_CarAmber", 0.01)
        tail(b, s * 0.87, 0.80, 0.07, 0.20)
        wiper(b, s * 0.16, 1.275, s * 0.42, 1.52)
        f = "R" if s > 0 else "L"
        handle(b, f, 0.70, 1.13)
        mirror(b, f, 1.50, 1.30, 0.17, 0.16, IRON, True)
        for z in (1.05, 1.98):
            hinge(b, f, 1.46 if z > 1.5 else 1.545, z)
        for z in (1.10, 1.95):
            hinge(b, "B", s * 0.82, z)
        # Marxapeu.
        box((0.10, 0.52, 0.03), (s * 0.90, 0.66, 0.31), DARK, 0.008)
    handle(b, "B", 0.09, 1.22, STEEL, 0.12)
    bumper(2.15, 0.44, 0.93, True, CHROME if serving else paint, 0.06, 0.24, 0.03)
    for s in (-1, 1):
        box((0.42, 0.06, 0.10), (s * 0.70, -2.23, 0.44), CHROME if serving else paint, 0.02)
    plate((0, 2.225, 0.45))
    plate((-0.25, -2.215, 0.70), False)
    underbody(-2.05, 1.7, 0.33, half=0.42)
    for y in (1.30, -1.30):
        axle(y, 0.335, 0.66, y > 0)
        for s in (-1, 1):
            wheel(s * 0.825, y, 0.335, 0.165, flat=(s * y < 0 and not serving) or (serving and s > 0 and y < 0))
    seats(0.95, 0.72, 0.50, (-0.45, 0.45), "MAT_FnLeather", 0.55)
    box((1.60, 0.55, 0.22), (0, 0.98, 0.55), DARK, 0.03)
    dash(1.49, 1.12, 0.80, -0.45, 0.21, 60)
    lever(0, 1.45, 0.40, 0.42)
    if not serving:
        handle(b, "R", 0.40, 1.13, STEEL)
        b.trim("R", [(0.52, 2.06), (-1.95, 2.06)], 0.018, 0.026, CHROME, 0.02)
    return b


def delivery():
    b = corrugated("MAT_RvCarGrey")
    # Tauler de xapa pintada amb el gremi, cargolat a les ondulacions.
    for f, u in (("L", -0.62), ("R", -1.33)):
        w = 1.95 if f == "L" else 1.05
        p = b.on(f, u, 1.62)
        s = 1 if f == "R" else -1
        box((0.016, w, 0.46), (p.x + s * 0.016, u, 1.62), "MAT_RvPaintMaroon", 0.004)
        b.trees = [_plane(p.x + s * 0.0235)]
        lettering(b, "PANADERÍA" if f == "L" else "PAN DE LEÑA", f, u, 1.68 if f == "L" else 1.62, 0.27 if f == "L" else 0.15, "MAT_RvPaintCream", 0.0016)
        if f == "L":
            lettering(b, "Reparto a domicilio", f, u, 1.49, 0.12, "MAT_RvPaintCream", 0.0016)
        for a in (-1, 1):
            for c in (-1, 1):
                cyl(0.010, 0.008, (p.x + s * 0.026, u + a * (w / 2 - 0.04), 1.62 + c * 0.19), IRON, (0, pi / 2, 0), 8)
    # Safates de pa a dins.
    for i in range(4):
        crate((0.80, 0.60, 0.16), (-0.35, -0.35, 0.40 + i * 0.185), 0.02 * (i % 3 - 1), "MAT_FnPine")


def _plane(x):
    from mathutils.bvhtree import BVHTree
    return BVHTree.FromPolygons([(x, -9, -9), (x, 9, -9), (x, 9, 9), (x, -9, 9)], [(0, 1, 2, 3)])


def ice_cream(paint="MAT_RvCarCream", accent="MAT_RvPaintPink", stripe="MAT_RvCanvasRed", word="HELADOS", second="Fríos y horchata", churros=False):
    b = corrugated(paint, True)
    for f in "RL":
        b.trim(f, [(1.47, 1.045), (-2.05, 1.045)] if f == "R" else [(-2.05, 1.045), (1.47, 1.045)], 0.032, 0.012, accent, 0.0)
    lettering(b, word, "L", -0.65, 1.62, 0.44, "MAT_RvPaintMaroon")
    lettering(b, second, "L", -0.65, 1.28, 0.17, "MAT_RvPaintMaroon")
    x = b.on("R", -0.6, 1.1).x
    # Taulell que surt per la finestra, amb mènsules.
    box((0.46, 2.02, 0.03), (x + 0.10, -0.60, 1.108), "MAT_RvAluminium", 0.008)
    for y in (-1.45, -0.6, 0.25):
        pipe([(x - 0.01, y, 0.93), (x + 0.12, y, 0.97), (x + 0.28, y, 1.09)], 0.010, IRON, 0.08, 8, 3)
    # Tendal ratllat amb faldó ondat.
    y0, y1, n = -1.66, 0.46, 12
    for i in range(n):
        a, c = y0 + (y1 - y0) * i / n, y0 + (y1 - y0) * (i + 1) / n
        mat = stripe if i % 2 else "MAT_FnSheet"

        def cloth(u, v, a=a, c=c):
            y = a + (c - a) * u
            if v < 0.75:
                t = v / 0.75
                return (x + 0.015 + 0.88 * t, y, 2.09 - 0.36 * t - 0.05 * sin(pi * t))
            t = (v - 0.75) / 0.25
            return (x + 0.895 + 0.012 * sin(pi * u), y, 1.73 - (0.09 + 0.06 * sin(pi * u)) * t)
        sheet(cloth, 5, 8, 0.004, mat, 50)
    for y in (y0 + 0.02, y1 - 0.02):
        pipe([(x - 0.005, y, 1.60), (x + 0.885, y, 1.712)], 0.009, STEEL, 0, 8, 1)
    pipe([(x + 0.885, y0 + 0.02, 1.712), (x + 0.885, y1 - 0.02, 1.712)], 0.010, STEEL, 0, 8, 1)
    # Obrador: moble interior, dipòsits i prestatge.
    box((0.55, 2.0, 0.66), (-0.58, -0.75, 0.71), "MAT_RvAluminium", 0.01)
    box((0.40, 1.9, 0.68), (0.62, -0.60, 0.72), "MAT_RvAluminium", 0.01)
    box((0.26, 1.7, 0.02), (-0.74, -0.75, 1.62), "MAT_FnOak", 0.004)
    for i in range(6):
        bottle(-0.74, -1.45 + i * 0.27, 1.63, 0.045, 0.27, ("MAT_FnGlassGreen", "MAT_RvGlassRed")[i % 2], tag=False)
    if churros:
        # Fregidora amb campana i xurrera de manovella.
        turn([(0, 0), (0.27, 0), (0.30, 0.03), (0.30, 0.16), (0.31, 0.17), (0.28, 0.165), (0.27, 0.06), (0, 0.05)], STEEL, (-0.58, -1.20, 1.043), segs=28)
        turn([(0, 0), (0.05, 0), (0.05, 0.36), (0.065, 0.37), (0.065, 0.42), (0, 0.42)], CHROME, (-0.50, -0.45, 1.12), segs=18)
        box((0.20, 0.20, 0.07), (-0.55, -0.45, 1.077), IRON, 0.01)
        pipe([(-0.50, -0.45, 1.50), (-0.50, -0.45, 1.58), (-0.36, -0.45, 1.58)], 0.010, IRON, 0.02, 8, 3)
        for i in range(8):
            cyl(0.013, 0.26, (x + 0.06 + 0.03 * (i % 4), -0.9 + 0.012 * i, 1.142 + 0.022 * (i // 4)), "MAT_RvBread", (pi / 2, 0, 0.12 * i), 8)
        # Xemeneia de la fregidora.
        cyl(0.085, 0.50, (-0.55, -1.20, 2.42), "MAT_RvAluminium", segs=20)
        turn([(0.17, 0), (0.18, 0.01), (0.03, 0.11), (0, 0.112)], "MAT_RvAluminium", (-0.55, -1.20, 2.70), segs=20)
        for a in range(3):
            pipe([(-0.55 + 0.083 * cos(a * tau / 3), -1.20 + 0.083 * sin(a * tau / 3), 2.62), (-0.55 + 0.12 * cos(a * tau / 3), -1.20 + 0.12 * sin(a * tau / 3), 2.74)], 0.005, IRON, 0, 6, 1)
    else:
        for i in range(4):
            y = -1.40 + i * 0.42
            turn([(0, 0), (0.135, 0), (0.142, 0.008), (0.140, 0.02), (0.04, 0.06), (0.018, 0.075), (0.024, 0.10), (0, 0.108)], CHROME, (-0.55, y, 1.041), segs=22)
        # Cucurutxo gegant al sostre.
        cone(0.05, 0.55, 2.28, accent)
    # Gerra de cullerots i pot de propines al taulell.
    turn([(0, 0), (0.045, 0), (0.05, 0.02), (0.05, 0.11), (0.044, 0.12), (0.042, 0.02), (0, 0.015)], "MAT_RvGlassPane", (x + 0.12, 0.10, 1.124), segs=18)


def cone(x, y, z, flavor):
    """Reclam de sostre: cucurutxo inclinat amb dues boles foses."""
    from mathutils import Vector, noise
    box((0.34, 0.34, 0.03), (x, y, z + 0.005), IRON, 0.006)
    for a in range(3):
        q = a * tau / 3 + 0.5
        pipe([(x + 0.14 * cos(q), y + 0.14 * sin(q), z), (x + 0.10 * cos(q), y + 0.10 * sin(q), z + 0.22)], 0.009, IRON, 0, 7, 1)
    turn([(0, 0), (0.03, 0.005), (0.175, 0.50), (0.185, 0.505), (0.19, 0.545), (0.17, 0.55), (0, 0.55)], "MAT_FnCard", (x, y, z + 0.02), segs=28)
    # Quadrícula de la neula.
    for s in (-1, 1):
        for k in range(8):
            a0 = tau * k / 8
            pipe([(x + (0.034 + 0.141 * t) * cos(a0 + s * 1.5 * t), y + (0.034 + 0.141 * t) * sin(a0 + s * 1.5 * t), z + 0.04 + 0.47 * t) for t in (0.05, 0.28, 0.52, 0.76, 1.0)], 0.005, "MAT_FnCard", 0.0, 5, 1)
    for k, (r, dz, mat) in enumerate(((0.205, 0.64, flavor), (0.17, 0.86, "MAT_RvPlasticWhite"))):
        prof = [(0, -r * 0.55), (r * 0.9, -r * 0.55), (r * 1.10, -r * 0.42), (r * 1.06, -r * 0.22), (r * 0.99, 0.0), (r * 0.90, r * 0.42), (r * 0.62, r * 0.78), (r * 0.30, r * 0.95), (0, r)]
        o = turn(prof, mat, (x, y, z + dz), segs=32, angle=70)
        for v in o.data.vertices:
            n = noise.noise(v.co * 9 + Vector((k * 5, 0, 0)))
            v.co *= 1 + 0.06 * n
            if v.co.z < -r * 0.3:
                v.co.z -= r * 0.25 * max(0.0, noise.noise(Vector((v.co.x * 8, v.co.y * 8, 3 + k))))


# --- Estats del col·lapse -----------------------------------------------------

def burnt():
    b = bus("MAT_RvCarBurnt", None, "RL", dead=True, glass=None, open_door=True, tyres=(2, 2, 2, 2))
    bus_face(b, True, RUST)
    for y in (0.05, -0.85):
        pipe([(-0.66, y, 0.70), (0.66, y, 0.70), (0.66, y - 0.42, 0.70), (-0.66, y - 0.42, 0.70), (-0.66, y + 0.01, 0.70)], 0.012, RUST, 0.05, 7, 3)
        pipe([(-0.66, y - 0.42, 0.70), (-0.62, y - 0.52, 1.18), (0.60, y - 0.55, 1.12), (0.66, y - 0.42, 0.70)], 0.012, RUST, 0.07, 7, 3)
        for i in range(9):
            pipe([(-0.56 + i * 0.14, y, 0.70), (-0.56 + i * 0.14, y - 0.21, 0.66 + 0.012 * (i % 3)), (-0.56 + i * 0.14, y - 0.42, 0.70)], 0.005, RUST, 0.1, 5, 2)
        for x in (-0.60, 0.60):
            for q in (0, -0.42):
                bar((x, y + q, 0.41), (x, y + q, 0.70), 0.03, 0.012, RUST)
    crush([o for o in P], 0.45)
    # Cendra i restes a terra de la caixa.
    from mathutils import Vector, noise
    sheet(lambda u, v: (-0.72 + 1.44 * u, -1.9 + 2.4 * v, 0.424 + 0.10 * max(0.0, noise.noise(Vector((u * 3, v * 5, 1)))) * (1 - abs(2 * u - 1)) + 0.012), 12, 18, 0.004, "MAT_RvAsh")
    # Sense pneumàtics, reposa sobre les llantes.
    bpy.context.view_layer.update()
    low = min((o.matrix_world @ v.co).z for o in P for v in o.data.vertices)
    for o in P:
        o.matrix_world = Matrix.Translation((0, 0, -low)) @ o.matrix_world


def armored():
    b = bus("MAT_RvCarNavy", None, "", glass=None, tyres=(0, 0, 0, 0), chrome=STEEL)
    PL = "MAT_RvRustLight"
    PL2 = "MAT_RvPaintOlive"

    def bolt(p, n_axis):
        cyl(0.013, 0.014, p, IRON, (0, pi / 2, 0) if n_axis == "x" else (pi / 2, 0, 0), 6)

    def patch(face, u, v, w, h, mat=PL, lean=0.0, off=0.012, slot=None, t=0.010, yaw=0.0):
        """Planxa soldada amb cargols; `slot` hi obre una espitllera."""
        p, n = b.at(face, u, v)
        q1, q0 = b.on(face, u, v + h / 2), b.on(face, u, v - h / 2)
        s = 1 if face in "RF" else -1
        if face in "RL":
            tilt = -s * 0.0 + (q1.x - q0.x) / h
            o = max((abs(b.on(face, u + a * w / 2, v + c * h / 2).x) - abs(p.x) - s * tilt * c * h / 2) for a in (-1, 0, 1) for c in (-1, 0, 1))
            grp = group((p.x + s * (max(0.0, o) + off), u, v), (0, tilt, 0))
        else:
            tilt = (q1.y - q0.y) / h
            grp = group((u, p.y + s * off, v), (-tilt, 0, yaw))
        with grp:
            with group((0, 0, 0), (lean, 0, 0) if face in "RL" else (0, lean, 0)):
                dims = (lambda a, c, k=t: (k, a, c)) if face in "RL" else (lambda a, c, k=t: (a, k, c))
                pos = (lambda a, c, k=0.0: (k, a, c)) if face in "RL" else (lambda a, c, k=0.0: (a, k, c))
                if slot:
                    sw, sh = slot
                    box(dims(w, (h - sh) / 2), pos(0, (h + sh) / 4), mat, 0.003)
                    box(dims(w, (h - sh) / 2), pos(0, -(h + sh) / 4), mat, 0.003)
                    for a in (-1, 1):
                        box(dims((w - sw) / 2, sh + 0.004), pos(a * (w + sw) / 4, 0), mat, 0.0)
                    box(dims(sw + 0.08, 0.022, 0.05), pos(0, sh / 2 + 0.012, s * 0.028), IRON, 0.003)
                else:
                    box(dims(w, h), pos(0, 0), mat, 0.003)
                nb = max(2, int(w / 0.30) + 1)
                for i in range(nb):
                    for c in (-1, 1):
                        bolt(pos(-w / 2 + 0.035 + (w - 0.07) * i / (nb - 1), c * (h / 2 - 0.035), s * t * 0.6), "x" if face in "RL" else "y")
    # Parabrisa: dues planxes amb espitllera i reixa davant.
    for s in (-1, 1):
        patch("F", s * 0.365, 1.43, 0.70, 0.66, PL2 if s > 0 else PL, 0.02 * s, slot=(0.46, 0.13), off=0.040 + 0.012 * (s > 0), t=0.012, yaw=-0.17 * s)
    for f in "RL":
        patch(f, 1.10, 1.41, 0.80, 0.56, PL2, slot=(0.42, 0.11), off=0.018)
        patch(f, 1.13, 0.985, 0.98, 0.20, PL, off=0.016)
        patch(f, -0.80, 1.38, 0.86, 0.58, PL, 0.03, slot=(0.40, 0.09), off=0.022)
        patch(f, -1.55, 1.24, 0.56, 0.50, PL2, -0.05, off=0.014)
        patch(f, -0.28, 0.70, 1.02, 0.44, PL2, 0.0, off=0.018)
        # Davantals que tapen les rodes del darrere fins a mitja alçada.
        patch(f, -1.24, 0.62, 0.96, 0.30, PL, 0.02, off=0.035)
    # Darrere: finestra tapada amb reixa.
    patch("B", 0, 0.76, 1.10, 0.36, PL, off=0.020)
    p = b.on("B", 0, 1.38)
    with group((0, p.y - 0.035, 1.38), (-(b.on("B", 0, 1.64).y - b.on("B", 0, 1.12).y) / 0.52, 0, 0)):
        pipe([(-0.58, 0, -0.29), (0.58, 0, -0.29), (0.52, 0, 0.29), (-0.52, 0, 0.29), (-0.58, 0, -0.28)], 0.012, MESH, 0.03, 8, 3)
        for i in range(9):
            bar((-0.48 + i * 0.12, 0, -0.29), (-0.45 + i * 0.1125, 0, 0.29), 0.012, 0.012, MESH)
        for i in range(4):
            bar((-0.56, -0.008, -0.18 + i * 0.12), (0.56, -0.008, -0.18 + i * 0.12), 0.008, 0.008, MESH)
        for a in (-1, 1):
            for c in (-1, 1):
                bar((a * 0.53, 0, c * 0.27), (a * 0.53, 0.05, c * 0.27), 0.03, 0.02, MESH)
    for s in (-1, 1):
        headlamp(b.on("F", s * 0.56, 0.80, 0.006), 0.095, IRON)
        q = b.on("F", s * 0.56, 0.80, 0.06)
        for k in (-0.05, 0.0, 0.05):
            pipe([(q.x + k, q.y - 0.05, 0.69), (q.x + k, q.y, 0.72), (q.x + k, q.y, 0.88), (q.x + k, q.y - 0.05, 0.91)], 0.005, IRON, 0.02, 6, 2)
        tail(b, s * 0.70, 0.79, 0.09, 0.20)
        mirror(b, "R" if s > 0 else "L", 1.60, 1.06, 0.20, 0.16, IRON, True)
    # Tallabranques: falca de llames d'acer i protecció de tub.
    for s in (-1, 1):
        pts = [[(s * x, y, z) for x, y, z in ring_] for ring_ in (
            [(0.0, 2.62, 0.16), (0.0, 2.52, 0.68), (0.0, 2.50, 0.68), (0.0, 2.60, 0.16)],
            [(0.90, 2.24, 0.18), (0.90, 2.26, 0.60), (0.90, 2.24, 0.60), (0.90, 2.22, 0.18)])]
        blade = loft(pts, "Fulla", PL)
        add(blade)
        for i in range(5):
            t = 0.12 + i * 0.19
            bar((s * 0.90 * t, 2.633 - 0.38 * t, 0.18), (s * 0.90 * t, 2.532 - 0.265 * t, 0.645), 0.035, 0.014, IRON)
        bar((s * 0.42, 2.0, 0.40), (s * 0.42, 2.40, 0.40), 0.06, 0.07, DARK)
        bar((s * 0.80, 1.90, 0.40), (s * 0.80, 2.25, 0.40), 0.05, 0.06, DARK)
        pipe([(s * 0.36, 2.12, 0.42), (s * 0.36, 2.36, 0.62), (s * 0.36, 2.32, 1.02), (s * 0.30, 2.27, 1.07), (0, 2.29, 1.07)], 0.024, IRON, 0.08, 10, 4)
    # Escapament alt i baca carregada.
    pipe([(-0.80, -0.30, 0.42), (-0.93, -0.30, 0.46), (-0.945, -0.30, 1.2), (-0.86, -0.32, 1.95), (-0.86, -0.40, 2.22)], 0.032, RUST, 0.10, 12, 4)
    for z in (0.95, 1.65):
        bar((-0.80, -0.305, z), (-0.95 + max(0, z - 1.2) * 0.12, -0.305, z), 0.03, 0.09, IRON)
    z = 2.05
    pipe([(-0.66, 0.85, z), (0.66, 0.85, z), (0.66, -1.80, z), (-0.66, -1.80, z), (-0.66, 0.83, z)], 0.014, IRON, 0.08, 8, 3)
    pipe([(-0.68, 0.88, z + 0.15), (0.68, 0.88, z + 0.15), (0.68, -1.83, z + 0.15), (-0.68, -1.83, z + 0.15), (-0.68, 0.86, z + 0.15)], 0.014, IRON, 0.08, 8, 3)
    for s in (-1, 1):
        for y in (0.65, -0.18, -1.0, -1.65):
            pipe([b.on("T", s * 0.62, y, -0.006), (s * 0.66, y, z), (s * 0.68, y, z + 0.15)], 0.011, IRON, 0.02, 7, 2)
    for i in range(9):
        y = 0.75 - i * 0.305
        bar((-0.66, y, z + 0.004), (0.66, y, z + 0.004), 0.03, 0.012, IRON)
    with group((0.0, -1.18, z + 0.10), (0, 0, 0)):
        turn([(0.185, 0.075), (0.215, 0.092), (0.292, 0.080), (0.309, 0.030), (0.300, 0.022), (0.309, 0.014), (0.309, -0.014), (0.300, -0.022), (0.309, -0.030),
              (0.292, -0.080), (0.215, -0.092), (0.185, -0.075), (0.185, 0.075)], RUBBER, segs=28)
    for i, (x, mat) in enumerate(((-0.42, PL2), (-0.16, PL), (0.10, PL2))):
        jerrycan(x, 0.52, z + 0.012, mat)
    cushion((0.95, 0.62, 0.26), (0.05, -0.22, z + 0.145), "MAT_RvCanvasOlive", 0.35, r=0.10, wrinkle=0.02, n=10, seed=4)
    for y in (-0.38, -0.06):
        pipe([(0.62, y, z + 0.01), (0.50, y, z + 0.24), (0.05, y, z + 0.338), (-0.40, y, z + 0.24), (-0.56, y, z + 0.01)], 0.008, "MAT_RvRope", 0.16, 6, 4)


def jerrycan(x, y, z, mat):
    """Bidó de gasolina amb les tres nanses."""
    with group((x, y, z), (0, 0, pi / 2)):
        cushion((0.34, 0.155, 0.42), (0, 0, 0.21), mat, 0.0, r=0.04, wrinkle=0.0, n=6)
        for s in (-1, 1):
            bar((-0.10, s * 0.077, 0.10), (0.10, s * 0.077, 0.32), 0.012, 0.022, mat)
            bar((0.10, s * 0.0775, 0.10), (-0.10, s * 0.0775, 0.32), 0.012, 0.022, mat)
        for q in (-0.05, 0, 0.05):
            pipe([(-0.13, q, 0.41), (-0.10, q, 0.465), (0.03, q, 0.465), (0.06, q, 0.41)], 0.008, mat, 0.03, 7, 3)
        cyl(0.026, 0.05, (0.12, 0, 0.435), IRON, (0, 0.5, 0), 12, 0.004)


ASSETS = made({
    "RV_VanDelivery": (delivery, "Furgoneta de repartiment de xapa ondulada, de fleca", "terra", ["carrer", "poble", "mercat", "fleca", "vehicle"]),
    "RV_VanIceCream": (ice_cream, "Furgoneta de gelats amb finestra de venda, tendal i cucurutxo al sostre", "terra", ["platja", "carrer", "fira", "vehicle"]),
    "RV_VanChurros": (lambda: ice_cream("MAT_RvCarYellow", "MAT_RvPaintMaroon", "MAT_RvCanvasBlue", "CHURROS", "Chocolate y buñuelos", True),
                      "Xurreria ambulant amb fregidora, xemeneia i tendal", "terra", ["fira", "mercat", "carrer", "vehicle"]),
    "RV_VanPassenger": (passenger, "Furgoneta de passatgers dels setanta, vidrada, de dos colors i amb baca", "terra", ["carrer", "poble", "platja", "vehicle"]),
    "RV_VanPanel": (panel, "Furgoneta tancada d'ofici amb escala de mà al sostre", "terra", ["carrer", "poble", "fàbrica", "vehicle"]),
    "RV_VanPanelOpen": (loaded, "Furgoneta tancada amb la porta corredora oberta i càrrega a dins", "terra", ["carrer", "mercat", "botí", "vehicle"]),
    "RV_VanCamper": (camper, "Camper amb sostre elevable de lona, cortines i roda de recanvi al davant", "terra", ["platja", "campament", "carretera", "vehicle"]),
    "RV_VanBurnt": (burnt, "Furgoneta cremada, sense vidres i amb els seients en molles", "terra", ["carrer", "ruïnes", "carretera", "vehicle"]),
    "RV_VanArmored": (armored, "Furgoneta blindada amb planxes, espitlleres, tallabranques i baca carregada", "terra", ["vàndals", "camp", "carretera", "vehicle"]),
})
