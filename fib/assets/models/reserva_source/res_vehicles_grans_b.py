"""Vehicles especials: tractor, remolcs, caravana, cisterna, vagoneta, tramvia i carretó elevador."""
import random
from math import cos, pi, radians, sin, tau

from mathutils import Vector, noise

import mansion_builder_lib as L
from furn_lib import P, add, bar, ball, cushion, cyl, group, pipe, ring, sheet, turn
from pilot_car import loft
from res_vehicles_grans_lib import (AMBER, CHROME, DARK, IRON, LENS, RUBBER, RUST, STEEL, TAIL, Body, bench, box, decal, dent, fender, lamp,
                                    plate, rounded, simplified, smooth, spoked_frame, steering, sweep, tube, wheel)

FAMILY = "vehicles"


def lugs(x, y, z, r, w, n, h=0.035):
    """Tacs en espiga d'un pneumàtic agrícola."""
    for i in range(n):
        for s in (-1, 1):
            a0 = tau * (i + (0.25 if s > 0 else -0.25)) / n
            rows = []
            for t in (0.0, 0.55, 1.0):
                a = a0 + 0.26 * t
                px, base = x + s * (0.01 + (w * 0.50 - 0.01) * t), r - 0.02 - (0.05 * w if t == 1.0 else 0)
                da = 0.026 / r
                rows.append([(px, y + k * cos(q), z + k * sin(q)) for q, k in ((a - da * 1.3, base), (a - da, base + h), (a + da, base + h), (a + da * 1.3, base))])
            obj = loft(rows, "Tac", "MAT_Rubber")
            L._shade(obj, 30.0)
            add(obj)


def drawbar(hw, y0, y1, z, mat=IRON, leg=True, z1=None):
    """Llança en A amb anella i pota de repòs."""
    z1 = z1 if z1 is not None else z
    for s in (-1, 1):
        bar((s * hw, y0, z), (s * 0.05, y1 - 0.12, z1), 0.07, 0.09, mat, 0.006)
    box((0.13, 0.26, 0.10), (0, y1 - 0.10, z1), mat, 0.01)
    ring(0.055, 0.017, (0, y1 + 0.075, z1), mat, a=18, b=8)
    if leg:
        y = y1 - 0.42
        cyl(0.032, z1 + 0.28 - 0.02, (0, y, (z1 + 0.28) / 2 + 0.01), IRON, segs=12)
        cyl(0.024, 0.16, (0, y, z1 + 0.32), CHROME, segs=10)
        turn([(0, 0), (0.09, 0), (0.09, 0.012), (0.04, 0.03), (0, 0.03)], IRON, (0, y, 0), segs=16)
        tube([(0, y, z1 + 0.38), (0.10, y, z1 + 0.39), (0.10, y, z1 + 0.46)], 0.008, IRON, 6)
        box((0.12, 0.12, 0.10), (0, y, z1), mat, 0.01)


def tractor():
    paint, rim = "MAT_RvCarSky", "MAT_RvPaintOrange"
    hood = Body(paint, solid=True, y0=0.16, y1=1.62, hw=lambda y: 0.29 - 0.04 * smooth(0.3, 1.6, y), zb=0.98, zt=lambda y: 1.50 - 0.07 * smooth(0.3, 1.6, y), rt=0.17, rb=0.04,
                rf=0.14, rr=0.03, crown=0.02, step=0.24, bulge=0.025)
    for s in (-1, 1):
        d = "R" if s > 0 else "L"
        hood.line(d, [(0.22, 1.24), (1.50, 1.22)], 0.012, CHROME, step=0.3)
        for i in range(6):
            hood.line(d, [(0.95 + 0.075 * i, 1.04), (0.95 + 0.075 * i, 1.17)], 0.011, DARK)
        lamp((s * 0.36, 1.30, 1.18), 0.075, pod=paint)
        bar((s * 0.24, 1.24, 1.12), (s * 0.36, 1.24, 1.12), 0.03, 0.02, IRON)
    hood.hole("F", rounded(-0.17, 0.17, 1.02, 1.38, 0.08), 0.08)
    hood.line("F", rounded(-0.17, 0.17, 1.02, 1.38, 0.08), 0.012, CHROME, True)
    hood.done()
    box((0.36, 0.02, 0.38), (0, 1.555, 1.20), DARK, 0.0)
    for i in range(7):
        box((0.34, 0.02, 0.014), (0, 1.60, 1.05 + 0.05 * i), CHROME, 0.003)
    cyl(0.035, 0.03, (0, 0.55, 1.53), CHROME, segs=14, bevel=0.004)
    # Motor a la vista: bloc, culata, col·lector, bomba i corretja.
    box((0.30, 0.86, 0.36), (0, 0.80, 0.74), IRON, 0.03)
    box((0.24, 0.80, 0.12), (0, 0.80, 0.955), "MAT_FnSootSteel", 0.015)
    box((0.36, 0.09, 0.62), (0, 1.33, 0.76), paint, 0.02)
    for i in range(4):
        y = 0.52 + 0.18 * i
        pipe([(0.13, y, 0.93), (0.21, y, 0.93), (0.21, y + 0.04, 0.88)], 0.022, RUST, 0.03, 7, 2)
        cyl(0.016, 0.05, (-0.165, y, 0.86), CHROME, (0, pi / 2, 0), 8)
        tube([(-0.18, y, 0.86), (-0.21, y + 0.03, 0.78), (-0.19, 0.95, 0.70)], 0.005, IRON, 4)
    cyl(0.032, 0.68, (0.215, 0.80, 0.87), RUST, (pi / 2, 0, 0), 10)
    pipe([(0.215, 0.92, 0.87), (0.30, 0.92, 0.90), (0.30, 0.92, 1.95)], 0.024, RUST, 0.05, 10)
    cyl(0.050, 0.42, (0.30, 0.92, 1.42), IRON, segs=16, bevel=0.012)
    box((0.055, 0.075, 0.006), (0.30, 0.905, 1.965), IRON, 0.0, (radians(35), 0, 0))
    cyl(0.055, 0.17, (-0.20, 0.62, 0.68), "MAT_RvPaintCream", segs=14, bevel=0.01)
    turn([(0, 0), (0.07, 0), (0.07, 0.22), (0.05, 0.24), (0.03, 0.25), (0.03, 0.33), (0.06, 0.34), (0.055, 0.38), (0, 0.39)], IRON, (-0.27, 0.35, 0.965), segs=16)
    # Caixa de canvis, cos de l'eix i enganxall de tres punts.
    rows = []
    for y, w, a, b in ((-1.02, 0.15, 0.55, 0.88), (-0.96, 0.20, 0.50, 0.94), (-0.55, 0.21, 0.48, 0.97), (-0.40, 0.17, 0.50, 0.92), (0.20, 0.15, 0.53, 0.88), (0.42, 0.19, 0.55, 0.93)):
        rows.append([(px, y, pz) for px, pz in rounded(-w, w, a, b, 0.07)])
    o = loft(rows, "Caixa", IRON)
    L._shade(o, 40)
    add(o)
    cyl(0.10, 1.10, (0, -0.72, 0.72), IRON, (0, pi / 2, 0), 18)
    for s in (-1, 1):
        cyl(0.16, 0.10, (s * 0.44, -0.72, 0.72), IRON, (0, pi / 2, 0), 18, 0.015)
        bar((s * 0.20, -0.90, 0.58), (s * 0.32, -1.62, 0.46), 0.03, 0.06, IRON)
        ring(0.035, 0.012, (s * 0.32, -1.66, 0.455), IRON, (0, pi / 2, 0), 12, 6)
        tube([(s * 0.19, -0.98, 0.98), (s * 0.27, -1.18, 0.98), (s * 0.28, -1.30, 0.52)], 0.014, CHROME, 6)
        fender(s * 0.50, s * 0.95, -0.72, 0.72, 0.82, paint, 12, 176, None, 0.05, nu=16)
        plate_pts = [(-0.72 + 0.81 * cos(radians(12 + 164 * i / 12)), 0.72 + 0.81 * sin(radians(12 + 164 * i / 12))) for i in range(13)]
        add(L.prism_xz([(a, b) for a, b in plate_pts], 0.012, 0, paint, loc=(s * 0.505, 0, 0), rot=(0, 0, pi / 2)))
        lamp((s * 0.72, -1.50, 1.02), 0.045, TAIL, IRON, rear=True)
        box((0.30, 0.42, 0.025), (s * 0.34, 0.05, 0.56), IRON, 0.006)
        bar((s * 0.12, 0.05, 0.62), (s * 0.40, 0.05, 0.55), 0.04, 0.03, IRON)
        box((0.05, 0.11, 0.012), (s * 0.28, 0.22, 0.70), IRON, 0.003, (radians(50), 0, 0))
        tube([(s * 0.17, 0.30, 0.74), (s * 0.28, 0.24, 0.70)], 0.010, IRON, 5)
    bar((0, -1.02, 0.84), (0, -1.50, 0.80), 0.035, 0.035, CHROME)
    box((0.06, 0.55, 0.025), (0, -1.20, 0.42), IRON, 0.006)
    cyl(0.03, 0.12, (0, -1.06, 0.66), CHROME, (pi / 2, 0, 0), 10)
    # Seient de xapa foradada sobre ballesta.
    with group((0, -0.62, 1.22)):
        def pan(u, v):
            a, k = tau * u, v
            px, py = 0.235 * k * cos(a), 0.20 * k * sin(a)
            lift = 0.11 * k ** 3 * (0.45 + 0.75 * max(0, -sin(a))) + 0.025 * k * k * cos(a) ** 2 - 0.035 * max(0, sin(a)) * k * k
            return Vector((px, py * (1.0 + 0.12 * max(0, -sin(a))), lift))
        sheet(pan, 20, 5, 0.008, rim)
        for i in (-1, 0, 1):
            for j in (-1, 0, 1):
                cyl(0.013, 0.014, (0.07 * i, 0.06 * j, 0.004 + 0.012 * abs(i)), DARK, segs=8)
    pipe([(0, -0.62, 1.215), (0, -0.92, 1.19), (0, -0.95, 1.02), (0, -0.60, 0.95)], 0.022, IRON, 0.09, 8)
    steering(0, -0.12, 1.55, 0.20, 40, foot=(0, 0.35, -0.22))
    box((0.36, 0.05, 0.22), (0, 0.145, 1.36), DARK, 0.02)
    for x in (-0.09, 0.09):
        cyl(0.045, 0.012, (x, 0.118, 1.38), CHROME, (pi / 2, 0, 0), 16)
    for x, h in ((0.05, 0.34), (-0.07, 0.28)):
        tube([(x, -0.25, 0.92), (x * 1.6, -0.30, 0.92 + h)], 0.009, IRON, 6)
        ball(0.022, (x * 1.6, -0.30, 0.93 + h), "MAT_FnBakelite", segs=10)
    # Eix del davant i rodes.
    box((1.02, 0.10, 0.10), (0, 1.33, 0.44), IRON, 0.015)
    for s in (-1, 1):
        cyl(0.035, 0.26, (s * 0.50, 1.33, 0.44), IRON, segs=10)
        tube([(s * 0.46, 1.20, 0.52), (s * 0.12, 0.45, 0.58)], 0.013, IRON, 6)
        wheel(s * 0.64, 1.33, 0.36, 0.17, rim, segs=22)
        wheel(s * 0.76, -0.72, 0.70, 0.36, rim, z=0.735, segs=28, deep=True)
        lugs(s * 0.76, -0.72, 0.735, 0.70, 0.38, 16)


def _bale(loc, rot, seed):
    with group(loc, rot):
        cushion((0.92, 0.46, 0.36), (0, 0, 0.18), "MAT_RvStraw", 0.06, r=0.04, wrinkle=0.022, n=9, seed=seed)
        for x in (-0.22, 0.22):
            tube([(x, 0.235, 0.004), (x, 0.240, 0.18), (x, 0.235, 0.372), (x, 0, 0.387), (x, -0.235, 0.372), (x, -0.240, 0.18), (x, -0.235, 0.004)], 0.006, "MAT_RvRope", 4)


def farm_trailer():
    paint, wood = "MAT_RvCarRed", "MAT_RvWoodGrey"
    spoked_frame(0.50, -1.65, 1.55, 0.68, 0.13, paint, 4)
    drawbar(0.46, 1.50, 2.75, 0.68, paint)
    fz, hw = 0.80, 0.95
    for i in range(8):
        w = 2 * hw / 8
        box((w - 0.008, 3.30, 0.035), (-hw + w * (i + 0.5), -0.05, fz + 0.001 * (i % 3)), wood, 0.004)
    for y in (-1.5, -0.55, 0.4, 1.4):
        box((2 * hw + 0.02, 0.07, 0.05), (0, y, fz - 0.040), paint, 0.005)
    rng = random.Random(4)
    # Laterals de tres taulons amb ferros; el de la dreta, amb un taulo trencat.
    for s in (-1, 1):
        for i in range(3):
            short = s > 0 and i == 2
            y0, y1 = (-0.35 if short else -1.69), 1.59
            box((0.028, y1 - y0, 0.155), (s * (hw + 0.012), (y0 + y1) / 2, fz + 0.115 + 0.165 * i), wood, 0.005, (rng.uniform(-0.004, 0.004), 0, 0))
        for y in (-1.60, -0.55, 0.50, 1.50):
            box((0.018, 0.055, 0.60), (s * (hw + 0.034), y, fz + 0.23), IRON, 0.003)
            for z in (0.10, 0.27, 0.43):
                cyl(0.012, 0.012, (s * (hw + 0.047), y, fz + z), IRON, (0, pi / 2, 0), 6)
    for y, t in ((1.61, 0.0), (-1.71, 0.0)):
        for i in range(3 if y > 0 else 2):
            box((2 * hw - 0.02, 0.028, 0.155), (0, y, fz + 0.115 + 0.165 * i), wood, 0.005)
        for x in (-0.6, 0.6):
            box((0.055, 0.018, 0.50 if y > 0 else 0.36), (x, y + (0.022 if y > 0 else -0.022), fz + (0.22 if y > 0 else 0.15)), IRON, 0.003)
    for s in (-1, 1):
        pipe([(s * 0.90, -1.735, fz + 0.30), (s * 0.90, -1.79, fz + 0.30), (s * 0.90, -1.79, fz + 0.20)], 0.010, IRON, 0.02, 6)
        wheel(s * 0.94, -0.25, 0.38, 0.20, "MAT_RvPaintCream", flat=0.03 if s > 0 else 0.0)
        for k in range(3):
            bar((s * 0.52, -0.62 + 0.08 * k, 0.60 - 0.025 * k), (s * 0.52, 0.12 - 0.08 * k, 0.60 - 0.025 * k), 0.06, 0.016, IRON)
        lamp((s * 0.72, -1.70, 0.68), 0.045, TAIL, IRON, rear=True)
    box((1.70, 0.07, 0.07), (0, -0.25, 0.38), IRON, 0.008)
    for s in (-1, 1):
        box((0.06, 0.09, 0.18), (s * 0.52, -0.25, 0.47), IRON, 0.006)
    # Bales de palla, palla solta i una forca clavada.
    z = fz + 0.02
    for i, (x, y, k, r) in enumerate(((-0.46, 1.28, 0, 0.02), (0.46, 1.27, 0, -0.03), (-0.44, 0.78, 0, -0.04), (0.47, 0.76, 0, 0.05), (0.02, 1.10, 1, 0.10), (-0.45, 0.28, 0, 0.0))):
        _bale((x, y, z + 0.37 * k), (0, 0, r), i)
    _bale((0.42, -0.75, z + 0.03), (0.10, 0.0, 0.5), 9)

    def loose(u, v):
        px, py = -0.92 + 1.84 * u, -1.67 + 2.1 * v
        edge = min(1, min(u, 1 - u) * 6, v * 5)
        n = noise.noise(Vector((px * 3, py * 3, 1))) * 0.07 + noise.noise(Vector((px * 11, py * 11, 4))) * 0.03
        return Vector((px, py, z + 0.004 + max(0.004, (0.10 + n) * edge)))
    sheet(loose, 18, 20, 0.004, "MAT_RvStraw")
    for i in range(70):
        x, y, a = rng.uniform(-0.85, 0.85), rng.uniform(-1.6, 0.2), rng.uniform(0, tau)
        q = Vector((x, y, z + 0.08 + rng.uniform(0, 0.05)))
        tube([q, q + Vector((0.10 * cos(a), 0.10 * sin(a), 0.02)), q + Vector((0.18 * cos(a + 0.4), 0.18 * sin(a + 0.4), rng.uniform(-0.02, 0.07)))], 0.003, "MAT_RvStraw", 3)
    with group((-0.38, 0.40, z + 0.30), (radians(24), radians(-8), 0)):
        cyl(0.016, 1.25, (0, 0, 0.88), "MAT_WoodWarm", segs=10)
        cyl(0.022, 0.12, (0, 0, 0.27), IRON, segs=10)
        for x in (-0.09, -0.03, 0.03, 0.09):
            pipe([(0, 0, 0.24), (x, 0, 0.21), (x, 0.02, -0.08)], 0.006, IRON, 0.04, 6, 3)


def caravan():
    low, up = "MAT_RvCarMint", "MAT_RvCarCream"

    def top(y):
        return 2.24 - 0.40 * abs((y + 0.1) / 1.75) ** 2.6

    def bot(y):
        return 0.46 + 0.20 * smooth(0.8, 1.7, abs(y))
    b = Body(low, wall=0.035, floor=0.10, y0=-1.75, y1=1.75, hw=0.99, zb=bot, zt=top, rt=0.36, rb=0.10, rf=0.42, rr=0.42, tumble=0.05, belt=1.1, crown=0.04, step=0.2)
    b.arch(-0.40, 0.36, 0.40, low, 0.36, 0.016)
    drape = "MAT_FnDrape"
    b.window("F", -0.62, 0.62, 1.22, 1.74, 0.14, gasket=CHROME, depth=0.4, n=4)
    b.window("B", -0.56, 0.56, 1.24, 1.72, 0.14, gasket=CHROME, depth=0.4, n=4)
    spans = [("L", 0.25, 1.05), ("L", -1.15, -0.30), ("R", -1.10, -0.30)]
    for d, a, c in spans:
        b.window(d, a, c, 1.24, 1.78, 0.10, gasket=CHROME, n=4)
        s = 1 if d == "R" else -1
        for e, f in ((a - 0.03, a + 0.24), (c - 0.30, c + 0.03)):
            sheet(lambda u, v: Vector((s * (0.885 - 0.05 * v + 0.014 * sin(u * 26)), e + (f - e) * u * (1 - 0.25 * sin(pi * v) * 0.6), 1.18 + 0.64 * v)), 14, 3, 0.004, drape)
        tube([(s * 0.84, a - 0.08, 1.83), (s * 0.84, c + 0.08, 1.83)], 0.007, CHROME, 5)
    # Porta arrodonida amb espiell, mànec i esglaó plegable.
    b.seam("R", 0.30, 0.90, 0.62, 1.98, 0.14)
    b.window("R", 0.42, 0.78, 1.30, 1.76, 0.12, gasket=CHROME, n=4)
    b.line("R", [(0.36, 1.10), (0.36, 1.22)], 0.011, CHROME, out=0.022)
    for z in (0.85, 1.70):
        cyl(0.012, 0.08, b.hit("R", 0.905, z), CHROME, segs=8)
    box((0.26, 0.52, 0.03), (1.10, 0.60, 0.30), STEEL, 0.008)
    for y in (0.40, 0.80):
        bar((0.88, y, 0.50), (1.16, y, 0.29), 0.03, 0.012, IRON)
    # Motllures, tendal enrotllat i claraboia.
    for d in "LR":
        b.line(d, [(-1.42, 1.10), (1.42, 1.10)], 0.012, CHROME, step=0.3)
        b.line(d, [(-1.40, 0.72), (-0.86, 0.72)], 0.008, CHROME, step=0.3)
    b.line("F", [(-0.75, 1.10), (0.75, 1.10)], 0.012, CHROME)
    b.line("B", [(-0.75, 1.10), (0.75, 1.10)], 0.012, CHROME)
    rail = [b.hit("R", -1.0 + 0.2 * i, 1.94, 0.045) for i in range(11)]
    tube(rail, 0.045, "MAT_RvCanvasRed", 10)
    for i in (1, 5, 9):
        ring(0.049, 0.007, rail[i], "MAT_FnLeather", (pi / 2, 0, 0), 12, 5)
    z = b.hit("T", 0, 0.1).z
    with group((0, 0.1, z), (radians(-9), 0, 0)):
        cushion((0.52, 0.46, 0.09), (0, 0, 0.035), up, 0.2, r=0.04, wrinkle=0, n=5)
    cyl(0.03, 0.18, (0.55, -0.8, b.hit("T", 0.55, -0.8).z + 0.06), STEEL, segs=10)
    turn([(0, 0.05), (0.06, 0.02), (0.065, 0.0), (0, 0)], STEEL, (0.55, -0.8, b.hit("T", 0.55, -0.8).z + 0.15), segs=14)
    # Interior: banc, taula i armariet.
    cushion((1.55, 0.55, 0.14), (0, -1.28, 0.93), "MAT_RvCanvasOrange", 0.15, n=8)
    box((1.5, 0.5, 0.30), (0, -1.28, 0.71), "MAT_FnPine", 0.01)
    box((0.62, 0.55, 0.03), (0, -0.62, 1.05), "MAT_FnPine", 0.01)
    cyl(0.03, 0.5, (0, -0.62, 0.80), CHROME, segs=10)
    box((0.45, 0.80, 0.55), (-0.68, 0.95, 0.83), "MAT_FnPine", 0.01)
    b.done("MAT_FnPine", 1.10, up)
    # Xassís, llança amb bombona i roda de maniobra.
    box((1.3, 2.7, 0.08), (0, 0, 0.45), DARK, 0.01)
    drawbar(0.50, 1.30, 2.62, 0.44, IRON, False)
    turn([(0, 0), (0.13, 0), (0.15, 0.03), (0.15, 0.30), (0.12, 0.37), (0.05, 0.40), (0.05, 0.45), (0, 0.45)], "MAT_RvPaintOrange", (0, 1.98, 0.49), segs=20)
    box((0.36, 0.34, 0.02), (0, 1.98, 0.485), IRON, 0.004)
    cyl(0.022, 0.62, (0.17, 2.28, 0.46), IRON, segs=10)
    turn([(0, -0.03), (0.09, -0.03), (0.105, -0.015), (0.105, 0.015), (0.09, 0.03), (0, 0.03)], RUBBER, (0.17, 2.28, 0.105), (0, pi / 2, 0), 18)
    tube([(0.17, 2.28, 0.77), (0.17, 2.18, 0.78), (0.17, 2.18, 0.84)], 0.008, IRON, 5)
    for s in (-1, 1):
        wheel(s * 0.86, -0.40, 0.31, 0.16, up, cap=CHROME)
        lamp(b.hit("B", s * 0.52, 0.86, 0.004), 0.055, TAIL, rear=True)
        lamp(b.hit("B", s * 0.52, 0.72, 0.004), 0.04, AMBER, rear=True)
        cyl(0.018, 0.44, (s * 0.6, -1.25, 0.23), IRON, segs=8)
        box((0.10, 0.10, 0.012), (s * 0.6, -1.25, 0.006), IRON, 0.003)
    plate(0, b.hit("B", 0, 0.80).y - 0.010, 0.80, False, 0.4)


def water_trailer():
    paint, blue = "MAT_RvCarWhite", "MAT_RvPaintSky"
    spoked_frame(0.48, -1.60, 1.40, 0.70, 0.13, IRON, 4)
    drawbar(0.44, 1.35, 2.60, 0.70, IRON)
    A, B, cz = 0.74, 0.55, 1.36

    def oval(y, k):
        return [(A * k * cos(tau * i / 36), y, cz + B * k * sin(tau * i / 36)) for i in range(36)]
    prof = [(-1.60, 0.05), (-1.58, 0.42), (-1.53, 0.74), (-1.46, 0.93), (-1.39, 1.0)]
    rows = [oval(y, k) for y, k in prof] + [oval(-1.39 + 2.78 * i / 4, 1.0) for i in range(1, 4)] + [oval(-y, k) for y, k in reversed(prof)]
    o = loft(rows, "Cisterna", paint)
    L._shade(o, 40)
    add(o)
    for y in (-1.39, 1.39):
        tube([(p[0], y, p[2]) for p in oval(y, 1.004)], 0.014, paint, 6, True)
    for y in (-0.85, 0.0, 0.85):
        tube([(p[0], y, p[2]) for p in oval(y, 1.004)], 0.020, blue, 5, True, 1.0)
        # Bressol amb la forma de la cisterna.
        pts = [(A * 1.01 * cos(a), cz + B * 1.01 * sin(a)) for a in [radians(215 + 110 * i / 10) for i in range(11)]]
        add(L.prism_xz(pts + [(0.46, 0.755), (-0.46, 0.755)], 0.07, y, IRON))
    for s in (-1, 1):
        decal("MAT_RvTex_vehgran_agua", 1.02, 0.17, (s * (A + 0.006), 0.425 * 0 - 0.425, cz), "R" if s > 0 else "L").scale = (0.72, 1, 1)
        fender(s * 0.74, s * 1.08, -0.10, 0.40, 0.50, blue, 8, 172, None, 0.05)
        bar((s * 0.45, -0.10, 0.76), (s * 0.90, -0.10, 0.885), 0.04, 0.02, IRON)
        wheel(s * 0.91, -0.10, 0.40, 0.21, blue)
        lamp((s * 0.80, -1.60, 0.70), 0.05, TAIL, IRON, rear=True)
        bar((s * 0.45, -1.56, 0.70), (s * 0.88, -1.56, 0.70), 0.05, 0.05, IRON)
        for k in range(3):
            bar((s * 0.50, -0.50 + 0.08 * k, 0.60 - 0.024 * k), (s * 0.50, 0.30 - 0.08 * k, 0.60 - 0.024 * k), 0.06, 0.016, IRON)
    cyl(0.04, 1.7, (0, -0.10, 0.40), IRON, (0, pi / 2, 0), 12)
    for s in (-1, 1):
        box((0.06, 0.09, 0.16), (s * 0.50, -0.10, 0.48), IRON, 0.006)
    # Boca d'home amb papallones, passarel·la i escala.
    z = cz + B
    turn([(0.24, -0.06), (0.24, 0.07), (0.275, 0.075), (0.275, 0.092), (0, 0.092)], paint, (0, 0.45, z), segs=28)
    turn([(0, 0.02), (0.18, 0.012), (0.265, 0.0), (0.275, -0.004), (0.275, -0.018), (0, -0.018)], blue, (0, 0.45, z + 0.113), segs=28)
    for i in range(6):
        a = tau * i / 6
        cyl(0.010, 0.07, (0.262 * cos(a), 0.45 + 0.262 * sin(a), z + 0.11), CHROME, segs=8)
        box((0.05, 0.010, 0.02), (0.262 * cos(a), 0.45 + 0.262 * sin(a), z + 0.145), CHROME, 0.003, (0, 0, a))
    pipe([(-0.09, 0.45, z + 0.12), (-0.09, 0.45, z + 0.18), (0.09, 0.45, z + 0.18), (0.09, 0.45, z + 0.12)], 0.009, IRON, 0.03, 7)
    for x in (-0.15, 0.0, 0.15):
        box((0.10, 1.25, 0.022), (x, -0.72, z + 0.045 - abs(x) * 0.02), "MAT_RvWoodGrey", 0.004)
    for y in (-1.2, -0.72, -0.24):
        box((0.44, 0.05, 0.05), (0, y, z + 0.012), IRON, 0.005)
    for x in (-0.20, 0.20):
        pipe([(x, -1.68, 0.66), (x, -1.70, 1.45), (x, -1.62, 2.02), (x, -1.30, 2.20), (x, -1.10, z + 0.02)], 0.015, IRON, 0.15, 8)
    for i in range(5):
        cyl(0.012, 0.40, (0, -1.685 - 0.01 * (i < 4), 0.80 + 0.22 * i), IRON, (0, pi / 2, 0), 7)
    # Col·lector amb aixetes, vàlvula de volant i mànega enrotllada.
    cyl(0.045, 0.24, (0.46, -1.58, 1.02), "MAT_FnBrass", (pi / 2, 0, 0), 14)
    ring(0.075, 0.009, (0.46, -1.72, 1.02), "MAT_FnPaintRed", (pi / 2, 0, 0), 20, 6)
    for i in range(2):
        cyl(0.007, 0.15, (0.46, -1.72, 1.02), "MAT_FnPaintRed", (0, pi / 2 + pi / 2 * i, 0), 6)
    pipe([(0.46, -1.64, 1.02), (0.46, -1.64, 0.88), (0.86, -1.64, 0.88)], 0.026, STEEL, 0.05, 10)
    for x in (0.58, 0.72, 0.86):
        pipe([(x, -1.64, 0.88), (x, -1.72, 0.88), (x, -1.74, 0.80)], 0.013, "MAT_FnBrass", 0.03, 8, 3)
        box((0.055, 0.012, 0.012), (x, -1.70, 0.915), "MAT_FnBrass", 0.003)
    for i in range(4):
        ring(0.17 - 0.004 * i, 0.017, (-0.52, -1.62 - 0.034 * i, 1.12), RUBBER, (pi / 2, 0, 0.0), 24, 6)
    pipe([(-0.52, -1.50, 1.33), (-0.52, -1.80, 1.31), (-0.52, -1.80, 1.36)], 0.012, IRON, 0.02, 6)
    pipe([(-0.36, -1.72, 1.08), (-0.34, -1.73, 0.80), (-0.40, -1.74, 0.62)], 0.017, RUBBER, 0.08, 8)
    cyl(0.026, 0.06, (-0.402, -1.742, 0.60), "MAT_FnBrass", segs=10)


def flanged(x, y, r, mat=IRON, z=0.0):
    """Roda de ferrocarril amb pestanya cap endins i raigs plens."""
    s = 1 if x > 0 else -1
    turn([(0, 0.05), (0.05, 0.05), (0.06, 0.02), (r * 0.72, 0.005), (r * 0.80, 0.04), (r * 0.97, 0.045), (r, -0.03), (r + 0.028, -0.036), (r + 0.026, -0.052), (r * 0.82, -0.055), (0, -0.05)],
         mat, (x, y, r + z), (0, s * pi / 2, 0), 26, 35)
    for i in range(5):
        a = tau * i / 5
        cyl(r * 0.11, 0.03, (x + s * 0.002, y + r * 0.42 * cos(a), z + r + r * 0.42 * sin(a)), DARK, (0, pi / 2, 0), 10)


def _track(y0, y1, gauge, sleepers=True):
    """Tram de via amb travesses de fusta: el carril queda a z = 0.17."""
    n = int((y1 - y0) / 0.55)
    for i in range(n + 1):
        y = y0 + 0.12 + (y1 - y0 - 0.24) * i / n
        box((gauge * 1.75, 0.20, 0.10), (0.01 * sin(i * 5), y, 0.05), "MAT_RvWoodGrey", 0.012, (0, 0, 0.02 * sin(i * 3)))
        for s in (-1, 1):
            for t in (-1, 1):
                cyl(0.012, 0.03, (s * gauge / 2 + t * 0.055, y, 0.108), IRON, segs=6)
    for s in (-1, 1):
        sect = [(-0.045, 0), (0.045, 0), (0.045, 0.008), (0.008, 0.016), (0.008, 0.048), (0.026, 0.055), (0.026, 0.068), (-0.026, 0.068), (-0.026, 0.055), (-0.008, 0.048), (-0.008, 0.016), (-0.045, 0.008)]
        add(loft([[(s * gauge / 2 + a, y, 0.102 + b) for a, b in sect] for y in (y0, y1)], "Carril", RUST))


def mine_cart():
    paint = "MAT_FnRust"
    _track(-1.25, 1.25, 0.62)
    with group((0, 0, 0.170)):
        for y in (-0.36, 0.36):
            cyl(0.026, 0.62, (0, y, 0.17), IRON, (0, pi / 2, 0), 10)
            for s in (-1, 1):
                flanged(s * 0.31, y, 0.17)
                box((0.07, 0.15, 0.13), (s * 0.20, y, 0.20), IRON, 0.012)
        for s in (-1, 1):
            box((0.07, 1.36, 0.09), (s * 0.20, 0, 0.30), IRON, 0.01)
        for y in (-0.62, 0.62):
            box((0.50, 0.08, 0.12), (0, y, 0.30), IRON, 0.012)
            s = 1 if y > 0 else -1
            turn([(0, 0), (0.05, 0), (0.05, 0.08), (0.085, 0.09), (0.085, 0.105), (0, 0.115)], IRON, (0, y + s * 0.04, 0.30), (-s * pi / 2, 0, 0), 16)
            for i in range(3):
                ring(0.035, 0.009, (0.14, y + s * (0.06 + 0.012 * i), 0.27 - 0.055 * i), IRON, (0, pi / 2 if i % 2 else 0.2, 0) if i % 2 else (pi / 2, 0, 0.3), 12, 6)
        # Caixa basculant en V amb la vora reforçada i reblons.
        prof = [(-0.50, 1.06), (-0.49, 0.80), (-0.40, 0.62), (-0.20, 0.45), (0.0, 0.40), (0.20, 0.45), (0.40, 0.62), (0.49, 0.80), (0.50, 1.06)]
        from pilot_car import catmull
        curve = [(q.x, q.y) for q in catmull([Vector((a, b, 0)) for a, b in prof], 2)]

        def tub(u, v):
            i = min(len(curve) - 1, int(u * (len(curve) - 1) + 0.5))
            q = Vector((curve[i][0], -0.62 + 1.24 * v, curve[i][1]))
            q.x += 0.022 * noise.noise(q * 4) + (-0.05 if q.x > 0.4 and abs(q.y - 0.2) < 0.25 else 0)
            return q
        sheet(tub, len(curve) - 1, 8, 0.014, paint, 45)
        for s in (-1, 1):
            add(L.prism_xz([(a * 0.992, b) for a, b in curve], 0.014, s * 0.615, paint))
            tube([(a * 1.012, s * 0.60, b - 0.008) for a, b in curve], 0.016, IRON, 5)
            for i in range(2, len(curve) - 2, 2):
                a, b = curve[i]
                ball(0.012, (a * 0.93, s * 0.624, b + 0.045), IRON, segs=8)
        rim = [(-0.505, -0.625, 1.055), (0.505, -0.625, 1.055), (0.505, -0.1, 1.055), (0.46, 0.2, 1.048), (0.505, 0.45, 1.055), (0.505, 0.625, 1.055), (-0.505, 0.625, 1.055)]
        tube(rim, 0.022, IRON, 7, True)
        for s in (-1, 1):
            bar((s * 0.20, 0, 0.34), (s * 0.30, 0, 0.52), 0.12, 0.05, IRON)
            pipe([(-0.20, s * 0.63, 0.86), (-0.20, s * 0.70, 0.86), (0.20, s * 0.70, 0.86), (0.20, s * 0.63, 0.86)], 0.013, IRON, 0.03, 7)
        # Mineral: munt continu amb pedres soltes al damunt.

        def heap(u, v):
            x, y = -0.475 + 0.95 * u, -0.60 + 1.2 * v
            d = max(0, 1 - (abs(x) / 0.52) ** 2) * max(0, 1 - (abs(y) / 0.66) ** 2)
            return Vector((x, y, 0.93 + 0.26 * d + 0.06 * noise.noise(Vector((x, y, 2)) * 7)))
        sheet(heap, 14, 16, 0.02, "MAT_RvRock", 25)
        rng = random.Random(3)
        n0 = len(P)
        for i in range(26):
            x, y, r = rng.uniform(-0.38, 0.38), rng.uniform(-0.5, 0.5), rng.uniform(0.04, 0.10)
            z = heap((x + 0.475) / 0.95, (y + 0.6) / 1.2).z
            o = ball(r, (x, y, z + r * 0.35), "MAT_RvRock" if i % 4 else "MAT_FnCoal", (1, rng.uniform(0.7, 1.1), rng.uniform(0.6, 0.9)), 8)
            dent([o], r * 0.55, i * 3.7, 1.1 / r)
            L._shade(o, 20)


def tram():
    low, up, wood = "MAT_RvCarNavy", "MAT_RvCarCream", "MAT_FnOak"
    b = Body(low, wall=0.05, floor=0.10, y0=-2.05, y1=2.05, hw=1.06, zb=0.66, zt=2.62, rt=0.05, rb=0.05, rf=0.05, rr=0.05, belt=1.3, step=0.9, bulge=0.0, n=3)
    for d in "LR":
        for i in range(5):
            c = -1.60 + 0.80 * i
            pts = [(c + 0.31, 1.40), (c + 0.31, 2.20)] + [(c + 0.31 * cos(pi * k / 8), 2.20 + 0.14 * sin(pi * k / 8)) for k in range(1, 8)] + [(c - 0.31, 2.20), (c - 0.31, 1.40)]
            b.window(d, pts=pts, gasket=wood, gr=0.017, back=0.02)
            b.line(d, [(c - 0.30, 2.02), (c + 0.30, 2.02)], 0.012, wood, out=-0.012, step=2)
            b.seam(d, c - 0.34, c + 0.34, 0.80, 1.18, 0.03)
        b.line(d, [(-2.03, 1.28), (2.03, 1.28)], 0.020, "MAT_FnBrass", step=1)
        b.line(d, [(-2.03, 0.72), (2.03, 0.72)], 0.014, "MAT_FnBrass", step=1)
    for d in "FB":
        b.hole(d, rounded(-0.36, 0.36, 0.78, 2.32, 0.06), 0.3)
        b.line(d, rounded(-0.36, 0.36, 0.78, 2.32, 0.06), 0.018, wood, True, 0.5)
        for s in (-1, 1):
            u = sorted((s * 0.48, s * 0.90))
            b.window(d, u[0], u[1], 1.40, 2.24, 0.08, gasket=wood, gr=0.015)
    b.done("MAT_FnPine", 1.28, up)
    # Sostre bombat sobre les plataformes i llanternó.
    Body(up, solid=True, y0=-3.55, y1=3.55, hw=1.17, zb=2.585, zt=2.74, rt=0.07, rb=0.03, rf=0.60, rr=0.60, crown=0.10, step=0.8, top=0.10, bot=0.0, bulge=0.0, belt=9)
    k = Body(up, solid=True, y0=-2.2, y1=2.2, hw=0.50, zb=2.76, zt=3.06, rt=0.06, rb=0.03, rf=0.28, rr=0.28, crown=0.05, step=0.8, top=0.2, bot=0.0, bulge=0.0, belt=9)
    for d in "LR":
        for i in range(6):
            c = -1.5 + 0.6 * i
            k.line(d, rounded(c - 0.23, c + 0.23, 2.87, 2.99, 0.03, 2), 0.009, wood, True, 1)
            box((0.012, 0.44, 0.11), ((0.4965 if d == "R" else -0.4965), c, 2.93), DARK, 0.0)
    # Tròlei amb molla i politja.
    turn([(0, 0), (0.16, 0), (0.16, 0.03), (0.07, 0.06), (0.05, 0.14), (0, 0.15)], IRON, (0, 0.2, 3.10), segs=18)
    tube([(0, 0.2, 3.22), (0, -1.4, 3.42), (0, -2.9, 3.66)], 0.020, IRON, 7)
    ring(0.045, 0.014, (0, -2.95, 3.69), "MAT_FnBrass", (0, pi / 2, 0), 14, 6)
    tube([(0, -2.75, 3.64), (0.02, -3.62, 2.95), (0.04, -3.62, 2.72), (0.05, -3.45, 1.50)], 0.005, "MAT_RvRope", 4)
    for s in (-1, 1):
        e = "F" if s > 0 else "B"
        # Plataforma, davantal corbat, muntants i esglaons.
        plan = [(1.04 * cos(t), s * (2.35 + 0.95 * sin(t))) for t in [pi * i / 14 for i in range(15)]]
        add(L.prism_xy([(1.04, s * 2.03)] + plan + [(-1.04, s * 2.03)], 0.66, 0.735, wood))

        def dash(u, v, s=s):
            t = radians(18 + 144 * u)
            return Vector((1.06 * cos(t), s * (2.36 + 0.97 * sin(t)), 0.56 + 0.92 * v))
        sheet(dash, 18, 1, 0.03, low)
        for z, r, m in ((1.485, 0.022, "MAT_FnBrass"), (0.62, 0.014, "MAT_FnBrass")):
            tube([dash(i / 16, 0) * 1.0 + Vector((0, 0, z - 0.56)) + (Vector((0, s * 0.018, 0)) if r < 0.02 else Vector()) for i in range(17)], r, m, 6)
        for t in (18, 60, 120, 162):
            q = dash((t - 18) / 144, 1)
            cyl(0.024, 1.12, (q.x, q.y, 2.04), wood if t in (60, 120) else "MAT_FnBrass", segs=10)
        for t0, t1 in ((63, 117),):
            pts = [Vector((1.04 * cos(radians(a)), s * (2.36 + 0.95 * sin(radians(a))), 0)) for a in range(t0, t1 + 1, 9)]
            for z in (1.56, 2.34):
                tube([p + Vector((0, 0, z)) for p in pts], 0.02, wood, 6)
            from res_vehicles_grans_lib import GLASS
            sheet(lambda u, v: Vector((1.04 * cos(radians(t0 + (t1 - t0) * u)), s * (2.36 + 0.95 * sin(radians(t0 + (t1 - t0) * u))), 1.56 + 0.78 * v)), 8, 1, 0.006, GLASS)
        lamp((0, s * 3.345, 1.18), 0.13, rear=s < 0, rim="MAT_FnBrass")
        for x in (-1, 1):
            box((0.26, 0.52, 0.035), (x * 1.10, s * 2.34, 0.40), wood, 0.008)
            for y in (2.12, 2.56):
                bar((x * 1.0, s * y, 0.68), (x * 1.12, s * y, 0.40), 0.03, 0.014, IRON)
            tube([(x * 1.075, s * 2.10, 0.95), (x * 1.11, s * 2.10, 1.0), (x * 1.11, s * 2.10, 1.75), (x * 1.075, s * 2.10, 1.80)], 0.013, "MAT_FnBrass", 6)
        # Combinador i volant del fre.
        turn([(0, 0), (0.15, 0), (0.15, 0.03), (0.125, 0.05), (0.125, 0.78), (0.14, 0.80), (0.13, 0.86), (0, 0.89)], DARK, (-0.35, s * 2.98, 0.735), segs=18)
        tube([(-0.35, s * 2.98, 1.62), (-0.35, s * 2.98, 1.66), (-0.22, s * 2.94, 1.67), (-0.22, s * 2.94, 1.74)], 0.012, "MAT_FnBrass", 6)
        cyl(0.018, 0.90, (0.38, s * 2.98, 1.18), IRON, segs=8)
        ring(0.17, 0.012, (0.38, s * 2.98, 1.62), "MAT_FnBrass", a=22, b=6)
        for i in range(3):
            a = tau * i / 3
            tube([(0.38, s * 2.98, 1.62), (0.38 + 0.17 * cos(a), s * 2.98 + 0.17 * sin(a), 1.62)], 0.007, "MAT_FnBrass", 5)
        with group((0, s * 3.36, 2.46)):
            box((1.0, 0.09, 0.26), (0, 0, 0), wood, 0.012)
            decal("MAT_RvTex_vehgran_tranvia", 0.88, 0.20, (0, s * 0.0475, 0), e)
        # Topall, enganxall i salvavides de llistons.
        box((0.90, 0.10, 0.13), (0, s * 3.30, 0.50), IRON, 0.02)
        turn([(0, 0), (0.05, 0), (0.05, 0.09), (0.13, 0.10), (0.13, 0.12), (0, 0.135)], IRON, (0, s * 3.33, 0.50), (-s * pi / 2, 0, 0), 18)
        for i in range(9):
            x = -0.72 + 0.18 * i
            tube([(x, s * 3.02, 0.46), (x, s * 3.14, 0.16), (x, s * 3.22, 0.10)], 0.012, IRON, 5)
        tube([(-0.78, s * 3.22, 0.10), (0.78, s * 3.22, 0.10)], 0.018, IRON, 6)
        tube([(-0.78, s * 3.05, 0.42), (0.78, s * 3.05, 0.42)], 0.018, IRON, 6)
    # Truc de dos eixos amb ballestes.
    for s in (-1, 1):
        box((0.06, 3.9, 0.13), (s * 0.70, 0, 0.44), IRON, 0.01)
        for y in (-1.0, 1.0):
            flanged(s * 0.55, y, 0.36, z=0.03)
            box((0.13, 0.24, 0.24), (s * 0.74, y, 0.37), IRON, 0.025)
            for j in range(3):
                bar((s * 0.74, y - 0.40 + 0.09 * j, 0.60 - 0.024 * j), (s * 0.74, y + 0.40 - 0.09 * j, 0.60 - 0.024 * j), 0.06, 0.016, IRON)
        for y in (-3.0, 3.0):
            bar((s * 0.35, y, 0.60), (s * 0.35, y * 0.6, 0.60), 0.08, 0.10, IRON)
    for y in (-1.0, 1.0):
        cyl(0.045, 1.2, (0, y, 0.39), IRON, (0, pi / 2, 0), 12)
    box((0.7, 1.0, 0.30), (0, 0, 0.48), DARK, 0.03)
    # Bancs correguts de llistons i agafadors.
    for s in (-1, 1):
        for i in range(5):
            box((0.075, 3.7, 0.022), (s * (0.90 - 0.09 * i), 0, 1.17 - 0.004 * i), wood, 0.004)
        for i in range(3):
            box((0.018, 3.7, 0.06), (s * 0.965, 0, 1.25 + 0.0 + 0.0 * i), wood, 0.004) if i == 0 else None
        for y in (-1.7, -0.6, 0.6, 1.7):
            box((0.40, 0.05, 0.38), (s * 0.74, y, 0.96), IRON, 0.008)
        tube([(s * 0.45, -1.98, 2.36), (s * 0.45, 1.98, 2.36)], 0.014, "MAT_FnBrass", 6)
        for i in range(7):
            y = -1.5 + 0.5 * i
            tube([(s * 0.45, y, 2.36), (s * 0.45, y + 0.03, 2.20)], 0.007, "MAT_FnLeather", 4)
            ring(0.045, 0.008, (s * 0.45, y + 0.03, 2.155), wood, (pi / 2, 0, 0.3), 12, 5)


def forklift():
    paint = "MAT_RvCarYellow"
    c = Body(paint, solid=True, y0=-1.25, y1=-0.12, hw=0.54, zb=0.17, zt=lambda y: 0.98 - 0.10 * smooth(0.7, 1.25, -y), rt=0.10, rb=0.05, rf=0.04, rr=0.34, step=0.25, top=0.35, bot=0.15, crown=0.01, bulge=0.03)
    c.arch(-0.80, 0.25, 0.31, paint, 0.26, 0.014)
    for i in range(6):
        c.line("B", [(-0.24, 0.52 + 0.05 * i), (0.24, 0.52 + 0.05 * i)], 0.014, DARK, step=0.12, flat=0.7)
    c.line("B", rounded(-0.40, 0.40, 0.44, 0.84, 0.06), 0.005, DARK, True, segs=4)
    for s in (-1, 1):
        d = "R" if s > 0 else "L"
        c.seam(d, -0.42, -0.16, 0.42, 0.88, 0.04)
        lamp(c.hit("B", s * 0.34, 0.90, 0.0), 0.035, TAIL, rear=True)
    c.done()
    # Plataforma, tauler inclinat, seient i palanques.
    box((1.06, 0.62, 0.05), (0, 0.17, 0.42), DARK, 0.008)
    box((1.02, 0.60, 0.22), (0, 0.18, 0.30), paint, 0.015)
    cowl = [(0.42, 0.40), (0.56, 0.40), (0.56, 0.86), (0.48, 1.04), (0.42, 1.02)]
    o = loft([[(x, a, b) for a, b in cowl] for x in (-0.50, 0.50)], "Tauler", paint)
    L._shade(o, 30)
    add(o)
    cushion((0.48, 0.46, 0.12), (0, -0.46, 1.03), "MAT_FnVinylBlack", 0.15, r=0.05, n=8, wrinkle=0.003, sag=0.015)
    cushion((0.46, 0.40, 0.10), (0, -0.70, 1.28), "MAT_FnVinylBlack", 0.15, rot=(radians(80), 0, 0), r=0.045, n=8, wrinkle=0.003)
    steering(0, 0.20, 1.17, 0.17, 25, foot=(0, 0.26, -0.22))
    ball(0.020, (0.12, 0.10, 1.17), "MAT_FnBakelite", segs=10)
    for i in range(3):
        tube([(0.26 + 0.06 * i, 0.46, 1.02), (0.26 + 0.06 * i, 0.40, 1.20 - 0.02 * i)], 0.007, CHROME, 5)
        ball(0.018, (0.26 + 0.06 * i, 0.397, 1.21 - 0.02 * i), "MAT_FnPaintRed" if i == 0 else "MAT_FnBakelite", segs=10)
    for x in (-0.14, 0.14):
        box((0.08, 0.12, 0.014), (x, 0.36, 0.49), RUBBER, 0.004, (radians(35), 0, 0))
    # Sostre de protecció.
    for s in (-1, 1):
        pipe([(s * 0.48, 0.50, 0.95), (s * 0.45, 0.34, 2.06), (s * 0.45, -0.82, 2.10), (s * 0.48, -0.98, 0.93)], 0.024, paint, 0.12, 9, 4)
        lamp((s * 0.44, 0.44, 1.92), 0.062, pod=DARK)
    for i in range(8):
        y = 0.24 - 0.15 * i
        box((0.90, 0.035, 0.028), (0, y, 2.072 + 0.0034 * i), paint, 0.005)
    turn([(0, 0), (0.045, 0), (0.045, 0.02), (0.036, 0.024), (0.034, 0.09), (0.018, 0.115), (0, 0.118)], AMBER, (0.30, -0.70, 2.10), segs=16)
    # Bombona de gas ajaguda sobre el contrapès.
    with group((0, -1.02, 1.045), (0, pi / 2, 0)):
        turn([(0, -0.34), (0.06, -0.335), (0.115, -0.29), (0.13, -0.24), (0.13, 0.22), (0.115, 0.27), (0.06, 0.31), (0.03, 0.315), (0.03, 0.36), (0, 0.36)], STEEL, segs=22)
        for z in (-0.16, 0.14):
            ring(0.133, 0.008, (0, 0, z), IRON, a=22, b=5)
    # Màstil: guies en U, tram interior, cadenes, cilindre i travessers.
    for s in (-1, 1):
        for x, z0, z1, w, y in ((0.40, 0.10, 2.05, 0.055, 0.70), (0.34, 0.16, 2.18, 0.045, 0.70)):
            sect = [(0, -0.06), (w, -0.06), (w, -0.045), (0.014, -0.045), (0.014, 0.045), (w, 0.045), (w, 0.06), (0, 0.06)]
            k = 1.0 if x > 0.38 else 0.82
            add(loft([[(s * (x - a), y + e * k, z) for a, e in sect] for z in (z0, z1)], "Guia", DARK))
        tube([(s * 0.13, 0.73, 0.52), (s * 0.13, 0.73, 2.10), (s * 0.13, 0.69, 2.14), (s * 0.13, 0.65, 2.10), (s * 0.13, 0.65, 1.0)], 0.013, IRON, 5)
        ring(0.035, 0.015, (s * 0.13, 0.69, 2.11), IRON, (0, pi / 2, 0), 14, 6)
        tube([(s * 0.42, 0.52, 0.62), (s * 0.42, 0.68, 0.98)], 0.022, CHROME, 8)
    for z, w in ((0.16, 0.86), (1.30, 0.86), (2.00, 0.86)):
        box((w, 0.035, 0.09), (0, 0.625, z), DARK, 0.006)
    box((0.66, 0.05, 0.07), (0, 0.70, 2.155), DARK, 0.006)
    cyl(0.045, 1.10, (0, 0.69, 0.72), DARK, segs=16)
    cyl(0.028, 0.90, (0, 0.69, 1.70), CHROME, segs=12)
    # Carro amb respatller i forques en L.
    for z in (0.24, 0.52):
        box((0.92, 0.045, 0.09), (0, 0.80, z), DARK, 0.008)
    for x in (-0.42, -0.21, 0.0, 0.21, 0.42):
        box((0.028, 0.022, 0.72), (x, 0.80, 0.88), DARK, 0.005)
    box((0.90, 0.030, 0.045), (0, 0.80, 1.25), DARK, 0.006)
    for s in (-1, 1):
        prof = [(0.823, 0.60), (0.862, 0.60), (0.864, 0.165), (0.885, 0.140), (1.90, 0.118), (1.92, 0.108), (1.90, 0.100), (0.86, 0.095), (0.823, 0.13)]
        o = loft([[(s * 0.27 + x, a, b) for a, b in prof] for x in (-0.055, 0.055)], "Forca", STEEL)
        L._shade(o, 30)
        add(o)
        wheel(s * 0.44, 0.38, 0.29, 0.19, paint, solid=True, segs=22)
        wheel(s * 0.42, -0.80, 0.23, 0.15, paint, solid=True, segs=22)
        fender(s * 0.34, s * 0.56, 0.38, 0.29, 0.33, paint, 20, 178, None, 0.03)
    cyl(0.05, 0.85, (0, 0.38, 0.29), IRON, (0, pi / 2, 0), 12)
    # Palet amb sacs damunt les forques.
    with group((0, 1.42, 0.10)):
        for x in (-0.44, 0.0, 0.44):
            box((0.09, 1.0, 0.075), (x, 0, 0.040), "MAT_RvPlywood", 0.005)
            box((0.085, 1.0, 0.016), (x, 0, -0.012), "MAT_RvPlywood", 0.002)
        for i in range(7):
            box((1.08, 0.10, 0.020), (0, -0.45 + 0.15 * i, 0.0855), "MAT_RvPlywood", 0.003, (0, 0, 0.01 * sin(i * 4)))
        for i, (x, y, z, r) in enumerate(((-0.27, -0.25, 0, 0.05), (0.27, -0.24, 0, -0.06), (-0.26, 0.24, 0, 0.0), (0.26, 0.25, 0, 0.09), (-0.05, 0.02, 1, 1.5))):
            cushion((0.50, 0.44, 0.15), (x, y, 0.172 + 0.145 * z), "MAT_RvBurlap", 0.18, (0, 0, r), 0.07, 0.014, 8, seed=i)


ASSETS = {k: (simplified(f, {STEEL: "MAT_RvGalvanized"}), d, m, t) for k, (f, d, m, t) in {
    "RV_TractorOld": (tractor, "Tractor agrícola antic amb motor a la vista i seient de xapa", "terra", ["granja", "camp", "ranxo"]),
    "RV_FarmTrailer": (farm_trailer, "Remolc agrícola de fusta amb bales de palla i una forca", "terra", ["granja", "camp", "ranxo"]),
    "RV_CaravanRound": (caravan, "Caravana petita arrodonida amb cortines i tendal enrotllat", "terra", ["càmping", "platja", "motel", "campament"]),
    "RV_WaterTrailer": (water_trailer, "Remolc cisterna d'aigua potable amb aixetes i mànega", "terra", ["carrer", "camp", "militar", "aigua"]),
    "RV_MineCart": (mine_cart, "Vagoneta de mina carregada sobre un tram de via", "terra", ["mina", "estació", "túnel"]),
    "RV_TramOld": (tram, "Tramvia antic de dos eixos amb plataformes, llanternó i tròlei", "terra", ["estació", "cotxeres", "carrer"]),
    "RV_Forklift": (forklift, "Carretó elevador amb un palet de sacs", "terra", ["fàbrica", "magatzem", "port"]),
}.items()}
