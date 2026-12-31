"""Barques de la costa: bots, llagut, pesquer, llanxa, veler, buc a mig fer. Proa cap a +Y."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector, noise

from furn_lib import ball, bar, box, cushion, cyl, group, merge, pipe, ring, sheet
from res_mar_lib import (BRASS, turn, GREY, IRON, PINE, ROPE, RUST, Hull, coil, drop, fish, furled, limb, oar, rope, rowlock, solid, slim, sweep)

FAMILY = "mar"
WHITE, BLUE, RED, GREEN = "MAT_RvWoodWhite", "MAT_RvWoodBlue", "MAT_RvWoodRed", "MAT_RvWoodGreen"
OLD, CHROME, RUBBER = "MAT_DriftWoodDark", "MAT_FnChrome", "MAT_FnRubber"


# --- Bots de rems --------------------------------------------------------------

def _dinghy(low, high, gaps=None, oars=True, bow_bench=True):
    h = Hull(3.5, 1.34, 0.52, stern=0.74, full=0.66)
    h.planks(7, lambda i: high if i == 6 else low, gaps=gaps)
    h.stem(0.050, 0.075, GREY)
    h.transom(high)
    h.gunwale(0.050, 0.036, GREY, 0.006)
    h.frames([0.10, 0.22, 0.34, 0.46, 0.58, 0.70, 0.82], GREY, 0.030, 0.022, 0.028, 0.97)
    h.sole(0.115, 0.08, 0.78, GREY, 0.115)
    for y, d in ((-1.42, 0.34), (-0.15, 0.24)) + (((0.92, 0.22),) if bow_bench else ()):
        h.thwart(y, 0.34, d, PINE)
    for s in (-1, 1):
        for y in (0.12, -0.30):
            pass
        q = h.at(h.t_of(0.18), 1)
        rowlock(s * q.x, q.y, q.z + 0.045, pi / 2)
    ring(0.030, 0.007, (0, 1.80, 0.55), IRON, (0, pi / 2, 0), 14, 6)
    if oars:
        for s in (-1, 1):
            with group((s * 0.36, -1.35, 0.385), (0.028, 0, s * 0.075)):
                oar(2.45)
    return h


def rowboat():
    _dinghy(WHITE, BLUE)
    coil(0.0, 1.22, 0.30, 0.11, 3, 0.011)
    rope([(0.09, 1.25, 0.34), (0.04, 1.50, 0.50), (0, 1.79, 0.545)], 0.010)
    # Galleda d'acer per buidar aigua.
    turn([(0, 0), (0.090, 0), (0.094, 0.006), (0.128, 0.205), (0.134, 0.21), (0.128, 0.214), (0.120, 0.20), (0.086, 0.012), (0, 0.012)], "MAT_FnZinc", (0.22, -0.72, 0.125), segs=22)
    pipe([(0.10, -0.72, 0.33), (0.12, -0.80, 0.27), (0.22, -0.86, 0.24), (0.32, -0.80, 0.27), (0.34, -0.72, 0.33)], 0.004, IRON, 0.05, 6, 3)
    drop()


def rowboat_beached():
    """Escorat sobre la sorra, amb un rem dins i l'altre a terra."""
    with group((0, 0, 0), (0.0, 0.34, 0)):
        _dinghy(GREEN, WHITE, oars=False)
        with group((-0.22, -1.2, 0.385), (0.03, 0, 0.06)):
            oar(2.45, tip=WHITE)
    drop(0.035)
    with group((1.02, -1.35, 0.030), (0, 0, -0.10)):
        oar(2.45, tip=WHITE)
    rope([(0.17, 1.76, 0.55), (0.24, 2.0, 0.22), (0.10, 2.25, 0.014), (-0.30, 2.42, 0.014), (-0.62, 2.20, 0.014), (-0.50, 1.95, 0.014)], 0.011)


def rowboat_overturned():
    """De cap per avall, amb traques arrencades i les quadernes a la vista."""
    gaps = {(1, 3): [(0.36, 0.60)], (1, 2): [(0.30, 0.66)], (1, 1): [(0.40, 0.57)], (-1, 5): [(0.70, 0.84)]}
    with group((0, 0, 0), (0.035, pi + 0.05, 0)):
        _dinghy(BLUE, RED, gaps, oars=False)
    drop(0.0)
    for (x, y, a, l) in ((0.95, 0.25, 0.4, 0.62), (0.86, -0.42, -0.9, 0.40)):
        box((0.10, l, 0.016), (x, y, 0.009), BLUE, 0.003, (0, 0, a))


def boat_wreck():
    """Esquelet d'una barca vella: quilla, quadernes i quatre traques."""
    rng = random.Random(5)
    with group((0, 0, 0), (0.0, 0.20, 0)):
        h = Hull(4.8, 1.7, 0.78, stern=0.72, full=0.70)
        gaps = {(1, 2): [(0.0, 0.16), (0.58, 0.72)], (1, 1): [(0.70, 0.82)], (-1, 2): [(0.30, 0.52)], (-1, 3): [(0.0, 0.42), (0.80, 1.0)], (1, 3): [(0.0, 0.30), (0.52, 1.0)], (1, 4): [(0.12, 1.0)]}
        h.planks(7, lambda i: OLD if i % 3 else GREY, gaps=gaps, only=lambda s, i: i < 4 or (s > 0 and i == 4))
        h.stem(0.075, 0.11, OLD, 0.10)
        for i in range(9):
            h.frames([0.07 + 0.105 * i], OLD, 0.045, 0.038, 0.030, rng.uniform(0.74, 1.0))
        h.transom(OLD)
        h.sole(0.17, 0.15, 0.6, GREY, 0.15, skip=(1, -2))
        s = [h.at(0.40 + 0.6 * i / 12, 0.98, 0.03) for i in range(12)]
        sweep([(q.x, q.y, q.z) for q in s], 0.05, 0.04, OLD, (0, 0, 1))
    drop(0.06)


# --- Llagut ----------------------------------------------------------------------

def llagut():
    h = Hull(6.2, 2.15, 0.92, full=0.62, mid=0.48, rake=0.30, bow_up=0.30, stern_up=0.24, double=True, fore=0.22)
    n = 9
    h.planks(n, lambda i: "MAT_RvPaintMaroon" if i < 4 else (BLUE if i == n - 1 else WHITE), th=0.024, lap=0.007, nt=26)
    h.stem(0.075, 0.12, GREY, 0.20)
    h.gunwale(0.085, 0.045, GREY, 0.01, t0=0.012, t1=0.988)
    h.gunwale(0.03, 0.035, "MAT_RvPaintYellow", 0.0, t0=0.03, t1=0.97, k=0.885, out=0.012)
    h.deck(0.70, 0.985, PINE, 0.03, 0.05)
    h.deck(0.015, 0.22, PINE, 0.03, 0.05)
    h.deck(0.22, 0.70, PINE, 0.03, 0.02, xa=lambda t: 0.78, xb=lambda t: 9.0)
    for t in (0.22, 0.70):
        h.bulkhead(t, GREY, 0.024, 0.03, h.sheer(t) - 0.06)
    h.sole(0.22, 0.23, 0.69, GREY, 0.16)
    for y in (-0.95, 0.35):
        h.thwart(y, 0.62, 0.24, PINE, 0.036)
    # Escotilla de proa, bites i timó amb la canya.
    zf = h.sheer(0.83) - 0.02
    box((0.50, 0.46, 0.075), (0, 2.0, zf + 0.055), GREY, 0.012)
    box((0.42, 0.38, 0.03), (0, 2.0, zf + 0.10), WHITE, 0.008)
    for s in (-1, 1):
        cyl(0.03, 0.20, (s * 0.28, 2.52, 1.17), GREY, segs=10, bevel=0.006)
    y0 = -3.12
    solid([[(sx, y0 - 0.04 - a, z) for a, z in ((0.0, 0.16), (0.30, 0.10), (0.36, 0.45), (0.24, 0.85), (0.16, 1.42), (0.0, 1.42))] for sx in (-0.018, 0.018)], RED, 20.0)
    limb([(0, y0 - 0.16, 1.36), (0, y0 + 0.2, 1.44), (0, y0 + 0.75, 1.42), (0, y0 + 1.15, 1.36)], [0.030, 0.028, 0.022, 0.026], GREY, 10, steps=3)
    for z in (0.40, 0.95):
        box((0.052, 0.14, 0.03), (0, y0 - 0.06, z), IRON, 0.004)
    # Pal inclinat i antena amb la vela llatina aferrada.
    foot, head = Vector((0, 0.42, 0.25)), Vector((0, 0.86, 4.25))
    limb([foot, foot.lerp(head, 0.5), head], [0.062, 0.055, 0.038], PINE, 12, steps=4)
    turn([(0, 0), (0.052, 0), (0.060, 0.02), (0.045, 0.05), (0, 0.06)], RED, tuple(head), segs=14)
    a, b = Vector((0.12, 2.45, 1.75)), Vector((0.12, -2.55, 4.15))
    limb([a, a.lerp(b, 0.5) + Vector((0, 0, -0.04)), b], [0.036, 0.046, 0.020], PINE, 10, steps=5)
    furled(a.lerp(b, 0.05), a.lerp(b, 0.95), 0.115, "MAT_RvCanvasSand", 4, 0.03, 11)
    rope([(0.02, 0.80, 3.75), (0.09, 0.79, 3.62), (0.12, 0.60, 2.72)], 0.010)
    for s in (-1, 1):
        q = h.at(0.50, 1)
        rope([(0, 0.83, 4.02), (s * (q.x - 0.03), q.y, q.z + 0.03)], 0.009, bend=0.0)
        box((0.05, 0.03, 0.10), (s * (q.x - 0.03), q.y, q.z + 0.06), GREY, 0.012)
    rope([(0.12, 2.40, 1.76), (0.06, 2.6, 1.45), (0.03, 2.86, 1.30)], 0.010)
    rope([(0.12, -2.45, 4.08), (0.10, -2.75, 2.6), (0.03, -2.88, 1.18)], 0.010)
    coil(0.45, -0.35, 0.235, 0.17, 4, 0.013)
    limb([(-0.62, -1.2, 0.30), (-0.45, -0.4, 0.34), (-0.52, 0.1, 0.30)], [0.10, 0.17, 0.09], "MAT_FnNet", 12, 0.05, 9)
    for i in range(5):
        ball(0.040, (-0.55 + 0.09 * i, -0.85 + 0.17 * i, 0.47 + 0.02 * (i % 2)), "MAT_FnCork", (1, 1, 0.7), 10)
    with group((0.72, -1.9, 0.67), (0.0, 0, 0.03)):
        oar(3.2, tip=WHITE)
    drop()
    slim()


# --- Pesquer de motor ----------------------------------------------------------------

def _tyre(x, y, z, r=0.24, rot=(0, pi / 2, 0)):
    turn([(r * 0.58, -0.055), (r * 0.86, -0.075), (r * 0.98, -0.055), (r, 0), (r * 0.98, 0.055), (r * 0.86, 0.075), (r * 0.58, 0.055), (r * 0.64, 0.0), (r * 0.58, -0.055)], RUBBER, (x, y, z), rot, 16)


def motor_boat():
    h = Hull(7.6, 2.75, 1.45, stern=0.80, full=0.52, mid=0.44, rake=0.75, bow_up=0.34, stern_up=0.05, fore=0.16, stern_rake=0.16)
    n = 10
    h.planks(n, lambda i: "MAT_RvPaintMaroon" if i < 4 else ("MAT_RvPaintNavy" if i == 4 else (GREEN if i == n - 1 else WHITE)), th=0.035, lap=0.008, nt=18)
    h.stem(0.10, 0.17, GREY, 0.10, 0.03)
    h.transom(WHITE, 0.045, 0.006)
    h.gunwale(0.13, 0.05, GREY, 0.018, t1=0.985)
    h.gunwale(0.05, 0.06, OLD, 0, k=0.80, out=0.02, t1=0.97)
    dz = 0.42
    h.deck(0.004, 0.80, GREY, dz, 0.03, inset=0.03)
    h.deck(0.76, 0.985, PINE, 0.10, 0.05, inset=0.03)
    h.bulkhead(0.765, WHITE, 0.03, 0.03, h.sheer(0.76) - 0.08)
    h.frames([0.08, 0.18, 0.28, 0.38], WHITE, 0.05, 0.035, 0.032, 0.97)
    z = 1.07
    # Cabina oberta per darrere: parets baixes, muntants, vidres i sostre amb volada.
    y0, y1, w = 0.25, 1.75, 0.72
    sill, top = z + 0.98, z + 1.92
    for s in (-1, 1):
        box((0.05, y1 - y0, sill - z + 0.05), (s * w, (y0 + y1) / 2, (z + sill) / 2 - 0.03), WHITE, 0.008)
        for y in (y0 + 0.03, 1.02, y1 - 0.02):
            box((0.060, 0.065, top - sill + 0.04), (s * w, y, (sill + top) / 2), WHITE, 0.008)
        box((0.075, y1 - y0 + 0.05, 0.045), (s * w, (y0 + y1) / 2, sill + 0.01), GREY, 0.008)
        box((0.054, y1 - y0 - 0.01, 0.13), (s * w, (y0 + y1) / 2, top - 0.04), WHITE, 0.006)
        for a, b in ((y0 + 0.05, 1.0), (1.04, y1 - 0.03)):
            if not (s > 0 and a < 0.5):
                box((0.008, b - a, top - sill - 0.09), (s * w, (a + b) / 2, (sill + top) / 2 - 0.03), "MAT_FnGlassDirty", 0.0)
    box((2 * w - 0.03, 0.05, sill - z + 0.05), (0, y1 - 0.004, (z + sill) / 2 - 0.03), WHITE, 0.008)
    box((2 * w + 0.03, 0.07, 0.048), (0, y1 - 0.004, sill + 0.012), GREY, 0.008)
    box((2 * w - 0.03, 0.052, 0.128), (0, y1 - 0.006, top - 0.041), WHITE, 0.006)
    box((2 * w - 0.03, 0.050, 0.127), (0, y0 + 0.03, top - 0.041), WHITE, 0.006)
    for x in (-0.24, 0.24):
        box((0.05, 0.055, top - sill), (x, y1 - 0.004, (sill + top) / 2), WHITE, 0.006)
    for x in (-0.48, 0, 0.48):
        box((0.42, 0.008, top - sill - 0.09), (x, y1 - 0.004, (sill + top) / 2 - 0.03), "MAT_FnGlassDirty", 0.0)
    rows = []
    for i in range(9):
        v = i / 8
        y = y0 - 0.30 + (y1 - y0 + 0.55) * v
        hw = (w + 0.12) * (1 - 0.10 * v ** 6)
        up = [(hw * (j / 5 - 1), y, top + 0.065 + 0.07 * (1 - (j / 5 - 1) ** 2)) for j in range(11)]
        rows.append(up + [(a, b, c - 0.055) for a, b, c in reversed(up)])
    solid(rows, GREEN, 40.0)
    box((0.95, 0.30, 0.05), (-0.05, y1 - 0.18, z + 0.92), PINE, 0.01, (0.12, 0, 0))
    box((0.60, 0.22, 0.86), (-0.10, y1 - 0.17, z + 0.45), GREY, 0.01)
    ring(0.20, 0.014, (-0.10, y1 - 0.42, z + 0.80), PINE, (pi / 2 - 0.25, 0, 0), 26, 7)
    cyl(0.022, 0.16, (-0.10, y1 - 0.35, z + 0.79), BRASS, (pi / 2 - 0.25, 0, 0), 12)
    for i in range(6):
        a = tau * i / 6
        bar((-0.10, y1 - 0.42, z + 0.80), (-0.10 + 0.24 * cos(a), y1 - 0.42 + 0.058 * sin(a), z + 0.80 + 0.233 * sin(a)), 0.016, 0.014, PINE)
    turn([(0, 0), (0.06, 0), (0.065, 0.05), (0.05, 0.07), (0, 0.07)], BRASS, (0.22, y1 - 0.20, z + 0.945), segs=18)
    # Escapament, pal amb llum, pòrtic de popa i halador.
    pipe([(0.52, y0 + 0.35, top + 0.06), (0.52, y0 + 0.35, top + 0.62), (0.52, y0 + 0.16, top + 0.74)], 0.042, RUST, 0.10, 14)
    limb([(0, 0.95, top + 0.08), (0, 0.88, top + 0.9), (0, 0.80, top + 1.75)], [0.040, 0.034, 0.022], WHITE, 10)
    bar((-0.42, 0.87, top + 1.05), (0.42, 0.87, top + 1.05), 0.04, 0.04, WHITE, 0.008)
    turn([(0, 0), (0.05, 0), (0.05, 0.02), (0.042, 0.03), (0.042, 0.11), (0.052, 0.12), (0.02, 0.15), (0, 0.15)], BRASS, (0, 0.79, top + 1.74), segs=14)
    for s in (-1, 1):
        rope([(0, 0.82, top + 1.62), (s * 1.12, -0.6, h.sheer(0.42) + 0.03)], 0.007, "MAT_FnSteel", 0.0, 5)
        q = h.at(0.09, 1)
        pipe([(s * (q.x - 0.03), q.y, 1.05), (s * (q.x - 0.06), q.y, 2.75), (0, q.y, 2.95)], 0.042, "MAT_RvPaintOrange", 0.25, 12, 5)
    turn([(0, -0.10), (0.05, -0.10), (0.05, 0.10), (0, 0.10)], IRON, (0, h.at(0.09, 1).y, 2.80), (0, pi / 2, 0), 14)
    qy = -0.75
    box((0.34, 0.42, 0.46), (0.80, qy, z + 0.22), "MAT_FnMachineGreen", 0.03)
    turn([(0, -0.10), (0.21, -0.10), (0.22, -0.085), (0.11, -0.05), (0.09, 0), (0.11, 0.05), (0.22, 0.085), (0.21, 0.10), (0, 0.10)], IRON, (0.80, qy, z + 0.60), (0, pi / 2, 0), 26)
    for s in (-1, 1):
        bar((0.80 + s * 0.135, qy - 0.10, z + 0.40), (0.80 + s * 0.135, qy, z + 0.62), 0.03, 0.10, "MAT_FnMachineGreen", 0.006)
    cyl(0.025, 0.31, (0.80, qy, z + 0.60), "MAT_FnSteel", (0, pi / 2, 0), 12)
    limb([(-0.55, -3.0, z + 0.10), (-0.35, -2.4, z + 0.17), (-0.55, -1.75, z + 0.12)], [0.22, 0.36, 0.20], "MAT_FnNet", 14, 0.08, 6, 0.55, 2, ref=(0, 0, 1))
    for i in range(6):
        ball(0.055, (-0.72 + 0.11 * i, -2.75 + 0.18 * i, z + 0.31 + 0.02 * (i % 2)), "MAT_RvPlasticOrange", (1, 1, 0.8), 10)
    for i in range(2):
        with group((0.45, -2.25, z + 0.02 + 0.20 * i), (0, 0, 0.06 - 0.10 * i)):
            fish_box(i == 1, count=4)
    for y in (-1.9, -0.2, 1.2):
        for s in (-1, 1):
            q = h.at(h.t_of(y), 0.80)
            _tyre(s * (q.x + 0.13), q.y, q.z - 0.06)
            rope([(s * (q.x + 0.12), q.y, q.z + 0.16), (s * (h.at(h.t_of(y), 1).x + 0.075), q.y, h.sheer(h.t_of(y)) + 0.03), (s * (h.at(h.t_of(y), 1).x - 0.06), q.y, h.sheer(h.t_of(y)) + 0.05)], 0.010, bend=0.02)
    # Hèlix i timó sota la popa.
    solid([[(sx, -3.86 - a, b) for a, b in ((0.03, 0.10), (0.42, 0.06), (0.40, 0.55), (0.24, 0.80), (0.22, 1.62), (0.08, 1.62))] for sx in (-0.02, 0.02)], RUST, 20.0)
    for z in (0.62, 1.30):
        box((0.056, 0.30, 0.05), (0, -3.90, z), IRON, 0.006)
    merge({"MAT_FnSalt": WHITE, "MAT_RvPlasticPink": "MAT_RvLead", "MAT_RvPlasticOrange": "MAT_RvPaintOrange", "MAT_FnBakelite": RUBBER, OLD: GREY, IRON: RUST, "MAT_RvPaintNavy": "MAT_RvPaintMaroon", "MAT_FnSteel": "MAT_RvLead"})
    drop()
    slim()


def fish_box(full=True, mat="MAT_FnPine", seed=1, count=7):
    """Caixa de peix de llistons, amb o sense gènere."""
    w, d, hh = 0.56, 0.36, 0.17
    for s in (-1, 1):
        for i in range(2):
            box((w, 0.012, 0.066), (0, s * (d / 2 - 0.006), 0.052 + 0.080 * i), mat, 0.002, segs=1)
        for i in range(2):
            box((0.014, d - 0.026, 0.066), (s * (w / 2 - 0.012), 0, 0.054 + 0.080 * i), mat, 0.002, segs=1)
        for sy in (-1, 1):
            box((0.030, 0.026, hh - 0.012), (s * (w / 2 - 0.036), sy * (d / 2 - 0.026), hh / 2 + 0.006), mat, 0.002, segs=1)
    for i in range(4):
        box((w - 0.032, 0.075, 0.010), (0, -0.126 + 0.084 * i, 0.012), mat, 0.002, segs=1)
    if full:
        rng = random.Random(seed)
        box((w - 0.06, d - 0.05, 0.05), (0, 0, 0.045), "MAT_FnSalt", 0.015)
        for i in range(count):
            with group((rng.uniform(-0.05, 0.05), -0.115 + 0.038 * i, 0.066 + 0.018 * (i % 2)), (0, rng.uniform(-0.05, 0.05), rng.uniform(-0.15, 0.15) + (pi if i % 2 else 0))):
                fish(rng.uniform(0.30, 0.38), "MAT_RvLead" if i % 3 else "MAT_RvPlasticPink", seed=i)


# --- Llanxa de caoba --------------------------------------------------------------------

def runabout():
    """Llanxa d'esbarjo dels anys 50 sobre un bressol de fusta."""
    lift = 0.38
    with group((0, 0, lift)):
        h = Hull(5.5, 1.85, 0.86, stern=0.86, full=0.50, mid=0.46, rake=0.62, bow_up=0.12, stern_up=-0.06, fore=0.20, stern_rake=-0.10)
        M = "MAT_RvMahogany"
        h.band(0, 0.50, "MAT_RvPaintMaroon", 0.022, 0.0, 28, 4)
        h.band(0.50, 0.545, "MAT_RvPaintWhite", 0.02, 0.005, 28, 1)
        for i in range(4):
            h.band(0.545 + 0.114 * i, 0.545 + 0.114 * (i + 1), M, 0.022, 0.002, 28, 1)
        h.stem(0.03, 0.05, "MAT_RvPaintMaroon", 0.0, 0.004)
        cut = [h.at(1.0, k) for k in (0.45, 0.6, 0.75, 0.9, 1.0)]
        sweep([(0, q.y + 0.012, q.z) for q in cut] + [(0, cut[-1].y - 0.05, cut[-1].z + 0.035), (0, cut[-1].y - 0.45, cut[-1].z + 0.030)], 0.026, 0.020, CHROME, (1, 0, 0), taper=0.5)
        h.transom(M, crown=0.068)
        c0, c1, c2, c3 = 0.30, 0.44, 0.52, 0.66
        wide = lambda t: 0.60
        h.deck(c3, 0.992, M, 0.012, 0.085, 14)
        h.deck(0.004, c0, M, 0.012, 0.075, 8)
        h.deck(c1, c2, M, 0.012, 0.075, 4)
        for a, b in ((c0, c1), (c2, c3)):
            h.deck(a, b, M, 0.012, 0.055, 5, xa=wide, xb=lambda t: 9.0)
        for x in (-0.30, -0.10, 0.10, 0.30):
            pts = []
            for i in range(12):
                t = c3 + (0.95 - c3) * i / 11
                z = h.sheer(t) - 0.012
                w = max(0.05, h.width(t, z, 0.012))
                if abs(x) < w * 0.93:
                    pts.append((x, h.at(t, 1).y, z + 0.085 * (1 - (x / w) ** 2) * min(1, w / 0.4) + 0.0005))
            sweep(pts, 0.007, 0.005, PINE, (1, 0, 0))
        h.gunwale(0.022, 0.030, CHROME, -0.02, k=1.0, out=0.006)
        h.sole(0.20, 0.22, 0.70, "MAT_RvWoodGrey", 0.15)
        for a, b in ((c0, c1), (c2, c3)):
            y0, y1 = h.at(a, 1).y, h.at(b, 1).y
            for t in (a, b):
                box((1.22, 0.02, 0.56), (0, h.at(t, 1).y, 0.55), M, 0.004)
            cushion((1.14, 0.46, 0.15), (0, y0 + 0.28, 0.40), "MAT_RvLeatherCream", 0.3, r=0.05, wrinkle=0.005, piping="MAT_RvLeatherOxblood", seed=2, sag=0.02)
            cushion((1.14, 0.42, 0.13), (0, y0 + 0.10, 0.66), "MAT_RvLeatherCream", 0.3, (pi / 2 - 0.18, 0, 0), 0.05, 0.005, piping="MAT_RvLeatherOxblood", seed=5)
            pts = [(-0.615, y0, 0), (-0.615, y1, 0), (0.615, y1, 0), (0.615, y0, 0), (-0.615, y0, 0), (-0.615, y1, 0)]
            zc = h.sheer((a + b) / 2) + 0.030
            rope([(x, y, zc) for x, y, _ in pts[:5]], 0.017, "MAT_RvLeatherOxblood", 0.10, 8, 4)
        # Quadre, volant i parabrisa partit.
        yb = h.at(c3, 1).y
        turn([(0, 0), (0.045, 0), (0.048, 0.008), (0.040, 0.014), (0, 0.014)], CHROME, (0.05, yb - 0.010, 0.72), (pi / 2, 0, 0), 18)
        turn([(0, 0), (0.045, 0), (0.048, 0.008), (0.040, 0.014), (0, 0.014)], CHROME, (0.20, yb - 0.010, 0.72), (pi / 2, 0, 0), 18)
        ring(0.17, 0.011, (-0.32, yb - 0.24, 0.72), "MAT_RvIvory", (pi / 2 - 0.5, 0, 0), 28, 7)
        cyl(0.018, 0.25, (-0.32, yb - 0.13, 0.66), CHROME, (pi / 2 - 0.5, 0, 0), 12)
        for a in (0.3, pi - 0.3, -pi / 2):
            bar((-0.32, yb - 0.24, 0.72), (-0.32 + 0.165 * cos(a), yb - 0.24 + 0.079 * sin(a), 0.72 + 0.145 * sin(a)), 0.020, 0.006, CHROME)
        for s in (-1, 1):
            a, b = Vector((0.0, yb + 0.30, 0.97)), Vector((s * 0.62, yb + 0.06, 0.905))
            up = Vector((0, -0.13, 0.27))
            pipe([a, a + up, b + up * 0.85, b], 0.011, CHROME, 0.05, 8, 4)
            bar(a, b, 0.022, 0.022, CHROME, 0.004)
            solid([[q + Vector((0, e, 0)) for q in (a + up * 0.04, b + up * 0.04, b + up * 0.82, a + up * 0.96)] for e in (-0.002, 0.002)], "MAT_RvGlassPane", 20.0)
            for y in (-1.0, 1.35):
                q = h.at(h.t_of(y), 1)
                pipe([(s * (q.x - 0.09), y - 0.09, q.z + 0.045), (s * (q.x - 0.09), y + 0.09, q.z + 0.045)], 0.011, CHROME, 0, 8)
                cyl(0.010, 0.07, (s * (q.x - 0.09), y, q.z + 0.012), CHROME, segs=8)
        turn([(0, 0), (0.05, 0.0), (0.058, 0.02), (0.05, 0.05), (0, 0.075)], CHROME, (0, 2.05, h.sheer(0.87) + 0.045), segs=18)
        cyl(0.009, 0.62, (0, -2.55, 1.13), CHROME, (0.18, 0, 0), 8)
    for y in (-1.45, 1.05):
        t = h.t_of(y)
        for s in (-1, 1):
            for k in (0.30,):
                q = h.at(t, k)
                bar((s * (q.x + 0.02), y, 0.10), (s * (q.x + 0.015), y, lift + q.z + 0.03), 0.09, 0.09, GREY, 0.008)
            box((0.22, 0.12, 0.05), (s * (h.at(t, 0.30).x), y, lift + h.at(t, 0.30).z - 0.012), "MAT_FnFeltRed", 0.015, (0, -s * 0.50, 0))
            bar((s * 0.85, y, 0.11), (s * 0.30, y, lift - 0.03), 0.07, 0.05, GREY, 0.006)
        box((1.95, 0.12, 0.12), (0, y, 0.06), GREY, 0.012)
        box((0.16, 0.115, lift + h.keel(t) - 0.09), (0, y, (lift + h.keel(t) - 0.09) / 2 + 0.09), GREY, 0.008)
    for s in (-1, 1):
        box((0.10, 2.9, 0.085), (s * 0.80, -0.2, 0.155), GREY, 0.01)
    slim()


# --- Pneumàtica, canoa, patí --------------------------------------------------------------

def inflatable():
    """Pneumàtica grisa mig desinflada, amb pedaços, corda i motor petit."""
    path = [(-0.62, -1.62, 0.26), (-0.62, -1.38, 0.235), (-0.63, -0.6, 0.235), (-0.64, 0.4, 0.24), (-0.52, 1.12, 0.29), (-0.24, 1.55, 0.37), (0, 1.64, 0.39),
            (0.24, 1.55, 0.37), (0.52, 1.12, 0.29), (0.64, 0.4, 0.23), (0.63, -0.6, 0.21), (0.62, -1.38, 0.20), (0.62, -1.62, 0.22)]
    rad = [0.04, 0.20, 0.215, 0.215, 0.21, 0.205, 0.205, 0.205, 0.205, 0.20, 0.19, 0.165, 0.035]
    limb(path, rad, "MAT_RvPlasticGrey", 18, 0.006, 5, steps=4)
    for x, y0, y1 in ((-0.63, -1.15, -0.85), (0.64, 0.0, 0.3)):
        limb([(x, y0, 0.232), (x, y1, 0.232)], [0.222, 0.222] if x < 0 else [0.205, 0.206], "MAT_RvPlasticBlack", 18, 0.0, steps=2)
    sheet(lambda u, v: Vector(((u - 0.5) * 1.12 * (1 - 0.42 * max(0, v - 0.62) / 0.38), -1.30 + 2.78 * v, 0.055 + 0.05 * abs(2 * u - 1) ** 3 + 0.012 * sin(v * 20) * sin(u * 9) + 0.12 * max(0, v - 0.7))), 10, 16, 0.012, "MAT_RvPlasticBlack")
    for i in range(6):
        box((0.76 - 0.02 * i, 0.30, 0.018), (0, -1.08 + 0.32 * i, 0.092), "MAT_RvPlywood", 0.004)
    box((0.86, 0.045, 0.42), (0, -1.30, 0.30), "MAT_RvPlywood", 0.012, (-0.12, 0, 0))
    for y, sag in ((-0.25, 0.02), (0.55, 0.0)):
        box((1.02, 0.20, 0.028), (0, y, 0.385 - sag), PINE, 0.008, (0, 0.03, 0))
    for s in (-1, 1):
        pts = []
        for i in range(6):
            y = -1.2 + 0.36 * i
            x = 0.63 + (0.20 if s < 0 else 0.185) - 0.14 * max(0, y - 0.45)
            pts += [(s * (x + 0.012), y, 0.285), (s * (x + 0.028), y + 0.18, 0.20)]
            turn([(0, 0), (0.030, 0), (0.026, 0.012), (0, 0.014)], "MAT_RvPlasticBlack", (s * (x - 0.008), y, 0.275), (0, s * pi / 2, 0), 12)
        rope(pts, 0.007, bend=0.10, segs=6)
    with group((0, -1.385, 0.46), (0.0, 0, pi)):
        outboard(0.78)
    drop()


def outboard(k=1.0, cowl="MAT_RvPaintOrange"):
    """Motor forabord. Origen a la brida, sobre el mirall; l'hèlix mira a +Y i la canya a -Y."""
    with group((0, 0, 0), (0, 0, 0), k):
        rows = []
        for z, w, l, c in ((0.10, 0.085, 0.14, 0.10), (0.13, 0.105, 0.185, 0.10), (0.24, 0.115, 0.205, 0.10), (0.34, 0.110, 0.20, 0.095), (0.41, 0.095, 0.17, 0.09), (0.445, 0.06, 0.11, 0.085), (0.452, 0.02, 0.04, 0.085)):
            rows.append([(w * (1 if cos(a) > 0 else -1) * abs(cos(a)) ** 0.6, c + l * (1 if sin(a) > 0 else -1) * abs(sin(a)) ** 0.7, z) for a in (tau * j / 24 for j in range(24))])
        solid(rows, cowl, 40.0)
        rows = [[(1.03 * w * (1 if cos(a) > 0 else -1) * abs(cos(a)) ** 0.6, 0.10 + 1.03 * l * (1 if sin(a) > 0 else -1) * abs(sin(a)) ** 0.7, z) for a in (tau * j / 24 for j in range(24))] for z, w, l in ((0.215, 0.114, 0.202), (0.243, 0.115, 0.204))]
        solid(rows, "MAT_RvPaintWhite", 40.0)
        turn([(0, 0), (0.055, 0), (0.062, 0.012), (0.045, 0.030), (0.020, 0.036), (0, 0.036)], "MAT_FnSteel", (0, 0.085, 0.449), segs=18)
        limb([(0, 0.10, 0.11), (0, 0.11, -0.10), (0, 0.115, -0.38), (0, 0.12, -0.60)], [0.075, 0.060, 0.052, 0.046], "MAT_RvPlasticGrey", 14, flat=0.62, ref=(1, 0, 0))
        limb([(0, -0.02, -0.62), (0, 0.04, -0.62), (0, 0.16, -0.62), (0, 0.27, -0.62)], [0.012, 0.040, 0.043, 0.026], "MAT_RvPlasticGrey", 12)
        solid([[(sx, y, z) for y, z in ((0.03, -0.60), (0.19, -0.60), (0.17, -0.80), (0.12, -0.83))] for sx in (-0.007, 0.007)], "MAT_RvPlasticGrey", 20.0)
        solid([[(x, y, z) for x, y in ((-0.03, 0.02), (0.03, 0.02), (0.075, 0.16), (0.065, 0.31), (-0.065, 0.31), (-0.075, 0.16))] for z in (-0.445, -0.435)], "MAT_RvPlasticGrey", 20.0)
        turn([(0, 0), (0.026, 0), (0.024, 0.05), (0, 0.075)], BRASS, (0, 0.268, -0.62), (-pi / 2, 0, 0), 12)
        for i in range(3):
            a = tau * i / 3 + 0.3
            rows = []
            for j in range(6):
                u = j / 5
                r = 0.018 + 0.092 * u
                w = 0.012 + 0.036 * sin(pi * min(1, u * 0.85 + 0.12))
                tw = 0.9 - 0.45 * u
                c, s = Vector((cos(a), 0, sin(a))), Vector((-sin(a), 0, cos(a)))
                o = Vector((0, 0.292, -0.62)) + c * r
                d = s * cos(tw) + Vector((0, 1, 0)) * sin(tw)
                nn = d.cross(c)
                rows.append([o + d * w * p + nn * q for p, q in ((-1, 0), (0, 0.004), (1, 0), (0, -0.003))])
            solid(rows, BRASS, 60.0)
        # Brida amb dos palomells i canya de govern.
        for s in (-1, 1):
            bar((s * 0.075, 0.030, 0.06), (s * 0.075, 0.030, -0.18), 0.028, 0.030, "MAT_FnSteel", 0.005)
            bar((s * 0.075, 0.03, 0.055), (s * 0.075, -0.075, 0.055), 0.028, 0.030, "MAT_FnSteel", 0.005)
            bar((s * 0.075, -0.075, 0.068), (s * 0.075, -0.075, -0.08), 0.027, 0.028, "MAT_FnSteel", 0.005)
            cyl(0.008, 0.08, (s * 0.075, -0.088, -0.055), "MAT_FnSteel", (pi / 2, 0, 0), 8)
            bar((s * 0.075 - 0.030, -0.126, -0.055), (s * 0.075 + 0.030, -0.126, -0.055), 0.012, 0.007, "MAT_FnSteel")
        cyl(0.014, 0.19, (0, 0.035, 0.01), "MAT_FnSteel", (0, pi / 2, 0), 10)
        box((0.09, 0.09, 0.16), (0, 0.055, -0.04), "MAT_RvPlasticGrey", 0.012)
        pipe([(0.03, -0.05, 0.16), (0.03, -0.26, 0.17), (0.03, -0.47, 0.20)], 0.013, "MAT_FnSteel", 0.1, 10)
        limb([(0.03, -0.42, 0.193), (0.03, -0.46, 0.198), (0.03, -0.56, 0.213)], [0.019, 0.022, 0.018], RUBBER, 12)


def canoe():
    h = Hull(4.7, 0.86, 0.34, full=0.42, mid=0.5, rake=0.16, bow_up=0.75, stern_up=0.75, double=True, fore=0.10)
    h.band(0, 1.0, "MAT_RvCanvasOlive", 0.008, 0.0, 34, 9)
    h.stem(0.022, 0.022, "MAT_FnBrass", 0.0, 0.0)
    h.gunwale(0.034, 0.024, PINE, 0.004, 32, 0.008)
    h.frames([0.10 + 0.0615 * i for i in range(14)], PINE, 0.045, 0.008, 0.010, 0.98)
    h.deck(0.90, 0.992, PINE, 0.004, 0.012, 5, 0.014)
    h.deck(0.008, 0.10, PINE, 0.004, 0.012, 5, 0.014)
    h.sole(0.032, 0.10, 0.90, PINE, 0.085, 0.007)
    for y in (0.0, 0.85):
        w = h.width(h.t_of(y), h.sheer(h.t_of(y)) - 0.02, 0.0)
        box((2 * w, 0.055, 0.020), (0, y, h.sheer(h.t_of(y)) - 0.014), PINE, 0.006)
    for y in (-1.45, 1.35):
        t = h.t_of(y)
        z = 0.235
        w = h.width(t, z, 0.008)
        for dy in (-0.12, 0.12):
            box((2 * w - 0.01, 0.028, 0.020), (0, y + dy, z), PINE, 0.005)
        box((2 * w - 0.10, 0.216, 0.008), (0, y, z + 0.004), "MAT_RvWicker", 0.003)
    # Pala curta a dins.
    with group((0.12, -0.95, 0.262), (0.02, 0.0, 0.10)):
        limb([(0, 0, 0), (0, 0.4, 0), (0, 0.95, 0), (0, 1.02, 0)], [0.014, 0.013, 0.015, 0.012], PINE, 9)
        limb([(-0.05, -0.005, 0), (0, 0, 0), (0.05, -0.005, 0)], [0.012, 0.016, 0.012], PINE, 9, steps=3)
        rows = [[(w * cos(q), 0.90 + 0.56 * u, 0.010 * (1.2 - u) * sin(q)) for q in (tau * j / 12 for j in range(12))] for u, w in ((0, 0.015), (0.12, 0.045), (0.35, 0.078), (0.7, 0.084), (0.9, 0.070), (1.0, 0.030))]
        solid(rows, "MAT_RvWoodRed", 60.0)
    drop()


def pedal_boat():
    """Patí de pedals: dos flotadors, seients, pales i timó."""
    for s in (-1, 1):
        h = Hull(3.0, 0.46, 0.40, stern=0.72, full=0.42, mid=0.45, rake=0.35, bow_up=0.10, stern_up=0.0, fore=0.7, vee=0.8)
        with group((s * 0.58, 0, 0)):
            h.band(0, 0.62, "MAT_FnPaintRed", 0.02, 0.0, 20, 5)
            h.band(0.62, 1.0, "MAT_RvPaintWhite", 0.02, 0.004, 20, 2)
            h.transom("MAT_FnPaintRed", 0.02)
            h.deck(0.004, 0.988, "MAT_RvPaintWhite", -0.004, 0.03, 16, 0.02, 0.004)
    for y in (-1.10, -0.55, 0.15, 0.72):
        box((1.36, 0.085, 0.040), (0, y, 0.435), GREY, 0.006)
    for i in range(7):
        box((0.092, 1.92, 0.020), (-0.60 + 0.2 * i, -0.19, 0.463), "MAT_RvWoodBlue", 0.004) if i not in (3,) else None
    for s in (-1, 1):
        x = s * 0.33
        # Seient d'una sola xapa corbada sobre peus de tub.
        def shell(u, v, x=x):
            t = v
            if t < 0.5:
                y, z = -0.42 - 0.42 * (t / 0.5), 0.70 + 0.03 * (1 - t / 0.5)
            else:
                k = (t - 0.5) / 0.5
                y, z = -0.84 - 0.05 * sin(k * pi / 2) - 0.14 * k, 0.70 + 0.46 * k
            return Vector((x + (u - 0.5) * 0.44 * (1 - 0.18 * max(0, v - 0.8) / 0.2), y, z + 0.045 * abs(2 * u - 1) ** 2.2 * (1 if v < 0.5 else 0.4)))
        sheet(shell, 8, 16, 0.010, "MAT_RvPlasticYellow", 60.0)
        for dx in (-0.14, 0.14):
            pipe([(x + dx, -0.46, 0.47), (x + dx, -0.48, 0.705), (x + dx, -0.82, 0.690), (x + dx, -0.80, 0.47)], 0.012, "MAT_FnSteel", 0.05, 8)
        # Pedals.
        for k in (-1, 1):
            a = 0.7 if k > 0 else 0.7 + pi
            ex, ey, ez = x + k * 0.085, 0.12 + 0.13 * cos(a), 0.70 + 0.13 * sin(a)
            bar((x + k * 0.045, 0.12, 0.70), (x + k * 0.045, ey, ez), 0.022, 0.014, "MAT_FnSteel")
            cyl(0.007, 0.09, (ex, ey, ez), "MAT_FnSteel", (0, pi / 2, 0), 8)
            box((0.075, 0.085, 0.022), (ex + k * 0.012, ey, ez), RUBBER, 0.005, (0.3, 0, 0))
    pipe([(-0.42, 0.12, 0.70), (0.42, 0.12, 0.70)], 0.013, "MAT_FnSteel", 0, 10)
    for x in (-0.47, 0.0, 0.47):
        bar((x, 0.12, 0.45), (x, 0.12, 0.735), 0.045, 0.022, "MAT_RvPaintWhite", 0.004)
    # Roda de pales amb parafang entre flotadors.
    for i in range(6):
        a = tau * i / 6 + 0.2
        c, s_ = cos(a), sin(a)
        bar((0, 0.72 + 0.03 * c, 0.42 + 0.03 * s_), (0, 0.72 + 0.27 * c, 0.42 + 0.27 * s_), 0.42, 0.010, "MAT_RvPaintSky", 0.002) if False else box((0.42, 0.012, 0.25), (0, 0.72 + 0.155 * c, 0.42 + 0.155 * s_), "MAT_RvPaintSky", 0.003, (a - pi / 2, 0, 0))
    cyl(0.022, 1.2, (0, 0.72, 0.42), "MAT_FnSteel", (0, pi / 2, 0), 12)
    arc = [(0.72 + 0.325 * cos(pi * i / 14), 0.44 + 0.325 * sin(pi * i / 14)) for i in range(15)]
    inn = [(0.72 + 0.313 * cos(pi * i / 14), 0.44 + 0.313 * sin(pi * i / 14)) for i in range(14, -1, -1)]
    solid([[(x, a, b) for a, b in arc + inn] for x in (-0.25, 0.25)], "MAT_FnPaintRed", 40.0)
    for s in (-1, 1):
        fan = [(0.72 + 0.319 * cos(pi * i / 14), 0.44 + 0.319 * sin(pi * i / 14)) for i in range(15)]
        solid([[(s * 0.244 + dx, a, b) for a, b in fan] for dx in (-0.005, 0.005)], "MAT_FnPaintRed", 40.0)
    # Canya del timó entre els seients i pala a popa.
    pipe([(0, -0.62, 0.92), (0, -0.70, 0.60), (0, -0.98, 0.52), (0, -1.36, 0.52)], 0.012, "MAT_FnSteel", 0.08, 9)
    ball(0.028, (0, -0.617, 0.935), "MAT_FnBakelite", segs=12)
    cyl(0.016, 0.46, (0, -1.36, 0.33), "MAT_FnSteel", segs=10)
    solid([[(sx, y, z) for y, z in ((-1.35, 0.10), (-1.62, 0.12), (-1.60, 0.36), (-1.35, 0.40))] for sx in (-0.008, 0.008)], "MAT_RvPaintWhite", 20.0)
    box((1.40, 0.05, 0.05), (0, -1.33, 0.448), GREY, 0.006)


# --- Veler encallat --------------------------------------------------------------------------

def sailboat():
    """Veler de quilla fixa ajagut sobre el costat, amb la major esquinçada."""
    with group((0, 0, 0), (0.0, 0.93, 0)):
        h = Hull(6.0, 2.05, 0.92, stern=0.62, full=0.62, mid=0.44, rake=0.85, bow_up=0.20, stern_up=0.0, fore=0.55, stern_rake=0.30)
        h.band(0, 0.56, "MAT_RvPaintNavy", 0.025, 0.0, 26, 5)
        h.band(0.56, 0.61, "MAT_FnPaintRed", 0.025, 0.004, 26, 1)
        h.band(0.61, 1.0, "MAT_RvPaintWhite", 0.025, 0.004, 26, 4)
        h.transom("MAT_RvPaintWhite", 0.03)
        h.gunwale(0.035, 0.045, "MAT_FnTeak", 0.018)
        T = "MAT_FnTeak"
        h.deck(0.60, 0.99, "MAT_RvPaintCream", 0.0, 0.05, 12)
        h.deck(0.004, 0.10, "MAT_RvPaintCream", 0.0, 0.03, 3)
        h.deck(0.10, 0.60, "MAT_RvPaintCream", 0.0, 0.035, 10, xa=lambda t: 0.46, xb=lambda t: 9.0)
        # Banyera.
        zs = 0.88
        for s in (-1, 1):
            box((0.03, 1.50, 0.44), (s * 0.455, -1.62, zs - 0.18), "MAT_RvPaintWhite", 0.004)
            box((0.24, 1.44, 0.03), (s * 0.34, -1.62, zs - 0.16), T, 0.006)
            box((0.028, 1.52, 0.10), (s * 0.470, -1.62, zs + 0.07), T, 0.006)
        box((0.92, 1.48, 0.02), (0, -1.62, zs - 0.40), T, 0.004)
        for y in (-2.37, -0.86):
            box((0.92, 0.03, 0.46), (0, y, zs - 0.18), "MAT_RvPaintWhite", 0.004)
        # Caseta baixa amb ulls de bou.
        rows = []
        for y, w, z in ((-0.88, 0.50, 0.40), (-0.86, 0.52, 0.42), (-0.2, 0.55, 0.42), (0.55, 0.50, 0.38), (0.95, 0.42, 0.30), (1.18, 0.36, 0.10), (1.20, 0.34, 0.02)):
            rows.append([(-w, y, zs - 0.03), (-w * 0.93, y, zs + z * 0.80), (-w * 0.80, y, zs + z * 0.95), (-w * 0.4, y, zs + z), (0, y, zs + z + 0.02), (w * 0.4, y, zs + z), (w * 0.80, y, zs + z * 0.95), (w * 0.93, y, zs + z * 0.80), (w, y, zs - 0.03)])
        solid(rows, "MAT_RvPaintWhite", 40.0)
        for s in (-1, 1):
            for y in (-0.45, 0.10):
                x = 0.525
                ring(0.085, 0.014, (s * (x - 0.004), y, zs + 0.17), BRASS, (0, pi / 2 - s * 0.10, 0), 20, 6)
                cyl(0.082, 0.02, (s * (x - 0.003), y, zs + 0.17), "MAT_RvGlassSmoke", (0, pi / 2 - s * 0.10, 0), 18)
            pipe([(s * 0.40, -0.7, zs + 0.40), (s * 0.40, -0.68, zs + 0.455), (s * 0.38, 0.30, zs + 0.445), (s * 0.38, 0.32, zs + 0.38)], 0.012, T, 0.03, 8)
        box((0.46, 0.52, 0.035), (0, -0.50, zs + 0.455), T, 0.01)
        box((0.40, 0.012, 0.36), (0, -0.895, zs + 0.18), T, 0.004)
        # Quilla de plom i timó.
        fin = []
        for z, y0, y1, th in ((0.12, -0.55, 0.85, 0.060), (-0.35, -0.42, 0.62, 0.050), (-0.72, -0.34, 0.50, 0.050)):
            fin.append([(th * 0.9 * sin(tau * j / 16) * (1 - 0.35 * cos(tau * j / 16)), (y0 + y1) / 2 + (y1 - y0) / 2 * cos(tau * j / 16), z) for j in range(16)])
        solid(fin, "MAT_RvPaintNavy", 50.0)
        limb([(0, 0.78, -0.74), (0, 0.62, -0.74), (0, 0.15, -0.76), (0, -0.40, -0.74), (0, -0.62, -0.73)], [0.01, 0.09, 0.125, 0.07, 0.01], "MAT_RvLead", 14)
        solid([[(sx, y, z) for y, z in ((-2.96, 0.95), (-3.14, 0.95), (-3.30, 0.0), (-3.10, -0.12), (-2.92, 0.05))] for sx in (-0.02, 0.02)], T, 20.0)
        limb([(0, -3.05, 0.98), (0, -2.4, 1.12), (0, -1.85, 1.14)], [0.020, 0.018, 0.022], T, 9)
        # Pal, botavara, obencs i vela.
        zm = zs + 0.38
        limb([(0, 0.62, zm), (0, 0.60, 4.2), (0, 0.55, 7.1)], [0.052, 0.050, 0.034], "MAT_FnOak", 12, flat=1.3)
        limb([(0, 0.52, zm + 0.42), (0, -0.8, zm + 0.36), (0, -2.35, zm + 0.30)], [0.034, 0.038, 0.028], "MAT_FnOak", 10)
        for s in (-1, 1):
            q = h.at(h.t_of(0.50), 1)
            bar((0, 0.58, 4.6), (s * 0.42, 0.58, 4.62), 0.05, 0.022, "MAT_FnOak", 0.006)
            rope([(0, 0.55, 6.75), (s * 0.42, 0.58, 4.62), (s * (q.x - 0.03), q.y, q.z + 0.02)], 0.005, "MAT_FnSteel", 0, 5, 1)
        rope([(0, 0.57, 6.95), (0, 2.96, 1.17)], 0.005, "MAT_FnSteel", 0, 5)
        rope([(0, 0.53, 6.95), (0, -2.82, 0.99)], 0.005, "MAT_FnSteel", 0, 5)
        rag = [0.0, 0.10, 0.02, 0.16, 0.05, 0.22, 0.12, 0.30, 0.10, 0.20, 0.04, 0.12, 0.0]

        def sail(u, v):
            top_ = 4.9 - 1.9 * u
            edge = rag[int(u * 12)] * 2.6 * (0.25 + u)
            z = zm + 0.44 - 0.12 * u + (top_ - edge - zm - 0.44) * v
            belly = 0.55 * sin(pi * u) * sin(pi * min(1, v * 0.9 + 0.05)) + 0.06 * sin(u * 15 + v * 6)
            y = 0.54 - (2.78 * u) * (1 - 0.55 * v * (1 - 0.2 * u))
            return Vector((belly * 0.9 + 0.012 * v, y, z - 0.10 * v * u))
        sheet(sail, 24, 22, 0.008, "MAT_RvCanvasSand")
    drop(0.16)


# --- Buc en construcció ------------------------------------------------------------------------

def boat_building():
    lift = 0.52
    with group((0, 0, lift)):
        h = Hull(5.0, 1.8, 0.85, stern=0.76, full=0.68, mid=0.44, rake=0.45)
        h.stem(0.085, 0.13, "MAT_FnOak", 0.10)
        h.frames([0.05 + 0.075 * i for i in range(12)], PINE, 0.045, 0.040, 0.028, 1.02)
        h.transom(PINE, 0.04, 0.0)
        h.planks(8, lambda i: "MAT_RvBirch" if i % 2 else PINE, 0.022, 0.012, 24, {(1, 5): [(0.0, 0.35)], (-1, 3): [(0.62, 1.0)]}, lambda s, i: i < (6 if s > 0 else 4) or i == 7)
        # Bragues que lliguen les quadernes per dalt.
        for t in (0.20, 0.50, 0.725):
            q = h.at(t, 1)
            box((2 * q.x + 0.16, 0.07, 0.024), (0, q.y + 0.045, q.z + 0.035), GREY, 0.003, (0, 0.015, 0))
        for s, t, k in ((-1, 0.30, 0.52), (-1, 0.55, 0.52), (1, 0.45, 0.77)):
            q = h.at(t, k)
            with group((s * (q.x + 0.02), q.y, q.z), (0, 0, 0)):
                pipe([(-s * 0.07, 0, 0.02), (-s * 0.07, 0, 0.12), (s * 0.05, 0, 0.12), (s * 0.05, 0, 0.0)], 0.010, IRON, 0.02, 8, 2)
                cyl(0.007, 0.11, (s * 0.065, 0, 0.005), "MAT_FnSteel", (0, pi / 2, 0), 8)
                bar((s * 0.115, -0.035, 0.005), (s * 0.115, 0.035, 0.005), 0.008, 0.008, "MAT_FnSteel")
    # Picadors sota la quilla i puntals als costats.
    for y in (-1.9, -0.6, 0.7):
        z = lift - 0.035 + h.keel(h.t_of(y))
        for i in range(3):
            hh = z / 3
            box((0.52 - 0.09 * i, 0.20 - 0.012 * i, hh - 0.003), (0.01 * (-1) ** i, y, hh * (i + 0.5)), GREY if i % 2 else OLD, 0.008, (0, 0, 0.05 * (-1) ** i))
    for s in (-1, 1):
        for y in (-1.6, -0.2, 1.1):
            q = h.at(h.t_of(y), 0.62)
            a, b = (s * (q.x + 0.52), y + 0.05, 0.035), (s * (q.x + 0.035), y, lift + q.z - 0.02)
            bar(a, b, 0.07, 0.05, PINE, 0.006)
            box((0.05, 0.26, 0.10), (s * (q.x + 0.022), y, lift + q.z), GREY, 0.006, (0, s * 0.35, 0))
            box((0.24, 0.16, 0.034), (a[0], a[1], 0.017), OLD, 0.005)
    # Cavallet amb posts, ribot i cubell de quitrà.
    for y in (-1.1, 0.9):
        box((0.80, 0.08, 0.08), (-1.95, y, 0.62), PINE, 0.006)
        for sx in (-1, 1):
            for sy in (-1, 1):
                bar((-1.95 + sx * 0.38, y + sy * 0.22, 0.01), (-1.95 + sx * 0.28, y + sy * 0.03, 0.61), 0.06, 0.035, PINE, 0.004)
    for i in range(3):
        box((0.17, 3.0 - 0.35 * i, 0.024), (-2.18 + 0.21 * i, -0.1 + 0.12 * i, 0.674), "MAT_RvBirch", 0.003, (0, 0, 0.02 * i))
    box((0.17, 2.4, 0.024), (-2.02, 0.05, 0.700), PINE, 0.003, (0, 0, -0.04))
    with group((-1.80, -0.55, 0.687), (0, 0, 0.3)):
        box((0.062, 0.24, 0.055), (0, 0, 0.029), "MAT_FnWalnut", 0.008)
        limb([(0, -0.08, 0.05), (0, -0.085, 0.10), (0, -0.05, 0.135)], [0.017, 0.016, 0.012], "MAT_FnWalnut", 10)
        ball(0.020, (0, 0.085, 0.072), "MAT_FnWalnut", (1, 1, 1.1), 10)
        box((0.045, 0.006, 0.10), (0, 0.005, 0.075), "MAT_FnSteel", 0.001, (0.6, 0, 0))
    turn([(0, 0), (0.12, 0), (0.125, 0.01), (0.14, 0.24), (0.145, 0.25), (0.135, 0.25), (0.12, 0.17), (0, 0.165)], IRON, (1.55, -1.55, 0), segs=20)
    pipe([(1.415, -1.55, 0.235), (1.45, -1.55, 0.36), (1.65, -1.55, 0.36), (1.685, -1.55, 0.235)], 0.005, IRON, 0.08, 6)
    limb([(1.52, -1.58, 0.17), (1.60, -1.48, 0.44)], [0.013, 0.012], PINE, 8, steps=3)
    rng = random.Random(2)
    for i in range(26):
        x, y, a = rng.uniform(-1.7, 1.5), rng.uniform(-2.0, 1.6), rng.uniform(0, 6)
        r = rng.uniform(0.012, 0.022)
        pts = [(x + cos(a) * 0.014 * j, y + sin(a) * 0.014 * j, 0.004 + r + r * sin(j * 1.3)) for j in range(6)]
        sweep(pts, 0.018, 0.0015, "MAT_RvBirch", (sin(a), -cos(a), 0), 80.0)


ASSETS = {
    "RV_Rowboat": (rowboat, "Bot de rems dret, amb rems, galleda i cap (flotació a uns 0,18 m)", "terra", ["platja", "port", "llac", "embarcacions"]),
    "RV_RowboatBeached": (rowboat_beached, "Bot de rems escorat sobre la sorra amb un rem a terra", "terra", ["platja", "port", "embarcacions"]),
    "RV_RowboatOverturned": (rowboat_overturned, "Bot capgirat amb el folre foradat", "terra", ["platja", "port", "embarcacions", "ruïna"]),
    "RV_BoatSkeleton": (boat_wreck, "Esquelet d'una barca vella mig enterrat", "terra", ["platja", "port", "embarcacions", "ruïna"]),
    "RV_Llagut": (llagut, "Llagut de pesca amb pal, antena i vela llatina aferrada", "terra", ["port", "platja", "embarcacions", "pesca"]),
    "RV_FishingBoat": (motor_boat, "Barca de pesca a motor amb cabina, halador i pneumàtics", "terra", ["port", "embarcacions", "pesca"]),
    "RV_RunaboutMahogany": (runabout, "Llanxa de caoba dels anys 50 sobre bressol", "terra", ["port", "hangar", "mansió", "embarcacions"]),
    "RV_InflatableBoat": (inflatable, "Llanxa pneumàtica mig desinflada amb motor", "terra", ["platja", "port", "embarcacions", "militar"]),
    "RV_PedalBoat": (pedal_boat, "Patí de pedals de dos flotadors", "terra", ["platja", "embarcacions", "oci"]),
    "RV_Canoe": (canoe, "Canoa de lona i fusta amb pala", "terra", ["llac", "platja", "campament", "embarcacions"]),
    "RV_SailboatAground": (sailboat, "Veler petit encallat i escorat, amb la major esquinçada", "terra", ["platja", "embarcacions", "ruïna"]),
    "RV_BoatUnderConstruction": (boat_building, "Buc a mig folrar sobre picadors, amb puntals i cavallet", "terra", ["drassana", "port", "taller", "embarcacions"]),
}
