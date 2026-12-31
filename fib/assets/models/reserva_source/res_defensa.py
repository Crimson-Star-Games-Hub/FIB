"""Defenses improvisades: sacs terrers, barricades, trampes i obstacles."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector

import furn_camp as camp
import mansion_builder_lib as L
from furn_lib import add, bar, cushion, cyl, group, pipe, ring, sheet, turn
from pilot_car import loft
from refugi_lib import (BURLAP, GALV, GREY, IRON, PINE, PLY, ROPE, RUST, SHADOW, SOIL, STEEL, angle_iron, asset, bolt,
                        bx, h_beam, heap, plank, profile, sandbag, tin_can)

FAMILY = "refugi"
BAG_H = 0.122


# --- Sacs terrers --------------------------------------------------------------

def _bond(place, courses, n_long, seed, skip=None):
    """Aparell de sacs: filades dobles al llarg i filades de través, alternades.
    `place(s, d, z)` torna (punt, gir) a la distància `s` i profunditat `d`."""
    rng = random.Random(seed)
    k = 0
    for c in range(courses):
        z = c * BAG_H
        if c % 2 == 0:
            slots = [((i + 0.5) / n_long, d, 0.0) for i in range(n_long) for d in (-0.145, 0.145)]
        else:
            m = int(n_long * 1.75)
            slots = [((i + 0.5) / m, 0.0, pi / 2) for i in range(m)]
        for s, d, a in slots:
            k += 1
            if skip and skip(s, c, d):
                continue
            q, turn_ = place(s, d + rng.uniform(-0.018, 0.018), z)
            mat = BURLAP if rng.random() < 0.72 else "MAT_RvCanvasSand"
            sandbag(q, turn_ + a + rng.uniform(-0.07, 0.07), k + seed * 50, (0.60, 0.33, 0.150) if a == 0 else (0.64, 0.335, 0.150), mat, (rng.uniform(-0.05, 0.05), rng.uniform(-0.04, 0.04)))


def sandbag_wall():
    _bond(lambda s, d, z: (((s - 0.5) * 2.3, d, z), 0.0), 7, 4, 1, lambda s, c, d: c == 6 and s > 0.8)
    sandbag((1.42, -0.18, 0.0), 0.9, 400)
    sandbag((0.95, -0.02, 6 * BAG_H - 0.01), 0.5, 401, tilt=(0, 0.16))


def sandbag_curve():
    r, span = 1.45, 1.75

    def place(s, d, z):
        a = -pi / 2 + (s - 0.5) * span
        return ((r - d) * cos(a), (r - d) * sin(a), z), a + pi / 2
    _bond(place, 7, 4, 2, lambda s, c, d: c == 6 and s < 0.2)
    sandbag((-1.30, -1.42, 0.0), -0.4, 420)


def sandbag_loophole():
    _bond(lambda s, d, z: (((s - 0.5) * 2.1, d, z), 0.0), 11, 4 - 1, 3, lambda s, c, d: c in (7, 8) and 0.30 < s < 0.70)
    z0, z1 = 7 * BAG_H + 0.012, 9 * BAG_H + 0.012
    # Marc de fusta de l'espitllera, obert cap endins.
    for z, k in ((z0 + 0.006, 0), (z1 + 0.012, 1)):
        plank((-0.52, 0.0, z), (0.52, 0.0, z), 0.60, 0.034, (0, 0, 1), 9 + k, GREY)
    for s in (-1, 1):
        plank((s * 0.20, -0.29, (z0 + z1) / 2), (s * 0.33, 0.29, (z0 + z1) / 2), z1 - z0 - 0.02, 0.030, (1, s * -0.22, 0), 12 + s, GREY)


# --- Barricades ----------------------------------------------------------------

def _wardrobe(w=1.10, d=0.50, h=1.80, mat="MAT_FnWalnut"):
    t = 0.024
    for s in (-1, 1):
        bx((t, d, h), (s * (w - t) / 2, 0, h / 2), mat)
    for z in (0.10, h * 0.78, h - t):
        bx((w - 2 * t + 0.004, d - 0.012, t), (0, 0.002, z), mat)
    bx((w - 0.02, 0.008, h - 0.06), (0, d / 2 - 0.012, h / 2), PLY)
    turn_ = [(-w / 2 - 0.03, 0), (w / 2 + 0.03, 0), (w / 2 + 0.05, 0.05), (-w / 2 - 0.05, 0.05)]
    add(L.prism_xz(turn_, d + 0.07, -0.02, mat, 0.008, (0, 0, h + 0.002)))
    bx((w - 0.05, 0.03, 0.09), (0, -d / 2 + 0.03, 0.045), mat)


def _panel_door(w, h, mat, panels=2, t=0.036):
    """Porta de plafons: bastiment i plafons enfonsats (pla XZ, base a z = 0)."""
    f = 0.105
    for s in (-1, 1):
        bx((f, t, h), (s * (w - f) / 2, 0, h / 2), mat)
    for i in range(panels + 1):
        z = f / 2 + (h - f) * i / panels
        bx((w - 2 * f + 0.004, t - 0.003, f), (0, 0, z), mat)
    ph = (h - f) / panels - f
    for i in range(panels):
        z = f + ph / 2 + (h - f) * i / panels
        bx((w - 2 * f + 0.01, 0.014, ph + 0.01), (0, 0, z), mat)
        bx((w - 2 * f - 0.08, 0.026, ph - 0.08), (0, 0, z), mat, r=0.009)


def _chair(mat="MAT_FnOak"):
    for s in (-1, 1):
        pipe([(s * 0.18, -0.18, 0), (s * 0.185, -0.18, 0.44)], 0.017, mat, 0, 8, 1)
        pipe([(s * 0.18, 0.21, 0), (s * 0.185, 0.18, 0.45), (s * 0.18, 0.24, 0.90)], 0.018, mat, 0.2, 8, 3)
        pipe([(s * 0.18, -0.18, 0.20), (s * 0.18, 0.20, 0.20)], 0.010, mat, 0, 6, 1)
    pipe([(-0.18, 0.0, 0.20), (0.18, 0.0, 0.20)], 0.010, mat, 0, 6, 1)
    cushion((0.42, 0.42, 0.034), (0, 0, 0.455), "MAT_RvWicker", 0.1, r=0.014, wrinkle=0.001, n=6, sag=0.008)
    for z in (0.60, 0.72, 0.85):
        bar((-0.18, 0.20 + (z - 0.45) * 0.10, z), (0.18, 0.20 + (z - 0.45) * 0.10, z), 0.014, 0.055, mat)


def furniture_barricade():
    # Armari tombat, amb una porta penjant i calaix a la vista.
    with group((-0.95, 0.15, 0.56), (0, pi / 2, 0)):
        _wardrobe()
    with group((-0.40, -0.135, 0.02), (0.04, 0, 0)):
        _panel_door(0.98, 0.54, "MAT_FnWalnut", 1, 0.026)
    # Taula tombada de cantell, amb el tauler cap enfora.
    with group((1.20, -0.02, 0.0), (0.10, 0.0, -0.10)):
        cushion((1.30, 0.80, 0.040), (0, 0, 0.42), "MAT_FnOak", 0, (pi / 2, 0, 0), 0.012, 0.0, 6)
        for s in (-1, 1):
            bx((1.10, 0.09, 0.022), (0, 0.062, 0.42 + s * 0.30), "MAT_FnOak")
            for x in (-0.55, 0.55):
                turn([(0.030, 0.0), (0.034, 0.10), (0.022, 0.13), (0.036, 0.20), (0.028, 0.45), (0.018, 0.66), (0.024, 0.70)], "MAT_FnOak",
                     (x, 0.015, 0.42 + s * 0.32), (-pi / 2, 0, 0), 12)
    # Matalàs vençut contra l'armari i cadires encastellades.
    with group((-1.28, -0.30, 0.02), (-0.20, 0.06, 0.05)):
        cushion((0.92, 1.30, 0.17), (0, 0, 0.62), "MAT_FnTicking", 0.35, (pi / 2, 0, 0), 0.05, 0.022, 9, "MAT_FnLinen", 3)
    with group((-0.75, 0.10, 2.05), (pi - 0.12, 0.10, 0.5)):
        _chair()
    with group((0.35, 0.16, 1.14), (0.0, 0.06, 2.6)):
        _chair("MAT_FnTeak")
    with group((0.52, -0.22, 0.073), (0, -0.34, 0.3)):
        for z in (0.0, 0.215, 0.43):
            bx((0.44, 0.38, 0.20), (0, 0.0, z + 0.10), "MAT_FnTeak", r=0.008)
            bx((0.38, 0.016, 0.15), (0, -0.197, z + 0.10), "MAT_FnTeak", r=0.006)
            turn([(0, 0), (0.008, 0), (0.007, 0.012), (0.014, 0.020), (0, 0.027)], "MAT_FnBrass", (0, -0.204, z + 0.10), (pi / 2, 0, 0), 10)
    with group((-1.55, 0.10, 1.137), (0, 0, 0.2)):
        cushion((0.62, 0.40, 0.18), (0, 0, 0.088), "MAT_FnLeather", 0.05, r=0.025, wrinkle=0.004, n=7)
        for x in (-0.2, 0.2):
            bx((0.035, 0.414, 0.198), (x, 0, 0.088), "MAT_FnVinylTan", r=0.012)
        pipe([(-0.06, -0.20, 0.10), (-0.06, -0.235, 0.10), (0.06, -0.235, 0.10), (0.06, -0.20, 0.10)], 0.008, "MAT_FnVinylTan", 0.02, 6, 2)
    # Taulons clavats que ho lliguen tot.
    plank((-1.95, -0.34, 0.50), (0.42, -0.44, 0.98), 0.15, 0.028, (0, -1, 0), 4, GREY, 0.03)
    plank((-0.35, -0.47, 1.12), (1.75, -0.24, 0.74), 0.13, 0.026, (0, -1, 0), 5, PINE, 0.03)
    for x, z in ((-1.85, 0.52), (0.30, 0.955), (-0.20, 1.09), (1.62, 0.765)):
        bolt((x, -0.36 if x < 0 else -0.45 + 0.12 * (x > 1), z), 0.009)
    plank((0.05, 0.42, 1.02), (0.15, 1.05, 0.02), 0.11, 0.05, (0, 1, 1), 6, GREY)
    plank((-1.45, 0.40, 1.00), (-1.55, 1.05, 0.02), 0.11, 0.05, (0, 1, 1), 7, GREY)


def tyre_barricade():
    rng = random.Random(4)
    tops = []
    for i, (x, y, n) in enumerate(((-1.28, 0, 5), (-0.64, 0.06, 4), (0.0, -0.03, 6), (0.64, 0.05, 4), (1.28, 0.0, 5))):
        for j in range(n):
            camp.tyre((x + rng.uniform(-0.035, 0.035), y + rng.uniform(-0.035, 0.035), 0.098 + 0.190 * j), (rng.uniform(-0.03, 0.03), rng.uniform(-0.03, 0.03), rng.uniform(0, 1)), 1.0, 17)
        tops.append((x, y, 0.19 * n))
        if n == 4:
            heap(0.215, 0.215, 0.07, (x, y, 0.19 * n - 0.05), SOIL, i)
    # Estaques i tub clavats pel forat, amb filferro d'una a l'altra.
    pts = []
    for i, k in ((0, 0.62), (2, 0.55), (4, 0.70)):
        x, y, z = tops[i]
        e = Vector((x + rng.uniform(-0.08, 0.08), y - 0.06, z + k))
        camp.log((x, y + 0.02, z - 0.35), e, 0.048, 0.036, 20 + i, tip=0.16, segs=8, n=4)
        pts.append(e - Vector((0, 0.03, 0.24)))
    for h in (0.0, -0.17):
        camp.wire(pts[0] + Vector((0, 0, h)), pts[1] + Vector((0, 0, h)), 5, 0.07)
        camp.wire(pts[1] + Vector((0, 0, h)), pts[2] + Vector((0, 0, h * 0.8)), 6, 0.09)
    camp.tyre((-0.34, -0.50, 0.30), (pi / 2 - 0.42, 0, 0.12), 1.0, 20, True)
    camp.tyre((0.98, -0.62, 0.098), (0, 0, 0), 1.0, 17)
    plank((-1.62, -0.37, 0.62), (0.52, -0.39, 0.48), 0.16, 0.03, (0, -1, 0), 8, GREY, 0.04)


def door_barricade():
    # Quatre portes de cases diferents, dretes i mig encavallades.
    with group((-1.22, 0.0, 0.0), (-0.09, 0.02, 0.03)):
        _panel_door(0.80, 2.02, "MAT_RvWoodGreen", 3)
        turn([(0, 0), (0.026, 0), (0.024, 0.006), (0.010, 0.012), (0.012, 0.030), (0.028, 0.045), (0.022, 0.062), (0, 0.066)], "MAT_FnBrass", (0.33, -0.017, 1.0), (pi / 2, 0, 0), 14)
    with group((-0.40, -0.055, 0.0), (-0.07, -0.05, -0.02)):
        _panel_door(0.84, 1.98, "MAT_FnWalnut", 2)
        bx((0.045, 0.006, 0.20), (-0.355, -0.0195, 1.0), "MAT_FnBrass")
        pipe([(-0.355, -0.018, 1.04), (-0.355, -0.06, 1.04), (-0.25, -0.062, 1.035)], 0.008, "MAT_FnBrass", 0.02, 7, 2)
    with group((0.45, 0.01, 0.06), (-0.10, 0.045, 0.02)):
        bx((0.76, 0.04, 2.00), (0, 0, 1.0), "MAT_FnEnamelGrey", r=0.008)
        ring(0.145, 0.013, (0, -0.021, 1.52), STEEL, (pi / 2, 0, 0), 20, 6)
        cyl(0.142, 0.046, (0, 0, 1.52), "MAT_FnGlassDirty", (pi / 2, 0, 0), 20)
        bx((0.62, 0.008, 0.22), (0, -0.022, 0.16), STEEL)
        bx((0.10, 0.010, 0.30), (0.30, -0.023, 1.02), STEEL)
    with group((1.24, -0.03, 0.0), (-0.08, -0.03, -0.04)):
        for i in range(5):
            plank((-0.34 + 0.165 * i, 0, 0.0), (-0.34 + 0.165 * i, 0, 1.92), 0.160, 0.030, (0, 1, 0), 40 + i, "MAT_RvWoodBlue", 0.01)
        for z in (0.35, 1.55):
            bx((0.76, 0.028, 0.11), (0, 0.028, z), "MAT_RvWoodBlue")
    # Taulons de través i puntals del darrere.
    for i, (z0, z1, x0, x1) in enumerate(((0.62, 0.70, -1.70, 0.55), (0.80, 0.58, -0.30, 1.72), (1.44, 1.36, -1.72, 0.20), (1.28, 1.46, 0.02, 1.70))):
        y0 = -0.075 - 0.030 * (i % 2) + 0.075 * (z0 - 0.6)
        plank((x0, y0 - 0.02, z0), (x1, y0 - 0.02, z1), 0.17, 0.030, (0, -1, 0), 50 + i, (PINE, GREY)[i % 2], 0.04)
        for t in (0.04, 0.5, 0.96):
            for dz in (-0.04, 0.04):
                bolt((x0 + (x1 - x0) * t, y0 - 0.040, z0 + (z1 - z0) * t + dz), 0.008)
    for x in (-0.82, 0.86):
        camp.log((x, 0.16, 1.50), (x + 0.06, 1.02, 0.05), 0.055, 0.050, int(x * 9) + 14, segs=9, n=4)
        camp.log((x + 0.05, 1.12, 0.0), (x + 0.05, 1.02, 0.34), 0.032, 0.030, 3, segs=7, n=2)
    camp.log((-1.62, 0.17, 1.40), (1.62, 0.18, 1.44), 0.045, 0.040, 8, segs=8, n=6)
    sandbag((-0.95, -0.30, 0.0), 0.05, 5)
    sandbag((-0.36, -0.36, 0.0), -0.06, 6)
    sandbag((0.50, -0.30, 0.0), 0.10, 7)
    sandbag((-0.66, -0.31, 0.115), 0.08, 8)


# --- Obstacles -----------------------------------------------------------------

def tank_trap():
    """Eriçó antitanc: tres bigues creuades i soldades amb cartel·les."""
    up = Vector((1, 1, 1)).normalized()
    q = up.rotation_difference(Vector((0, 0, 1)))
    c = Vector((0, 0, 0.60))
    ax = [q @ Vector(v) for v in ((1, 0, 0), (0, 1, 0), (0, 0, 1))]
    ends = []
    for i, a in enumerate(ax):
        off = ax[(i + 1) % 3] * 0.064 + ax[(i + 2) % 3] * -0.064
        half = 1.0 if i else 0.96
        p0, p1 = c + off - a * half, c + off + a * half
        profile(p0, p1, h_beam(0.115, 0.115, 0.011), 0.785 * 0, "MAT_RvRustLight" if i == 1 else RUST)
        ends += [p0, p1]
        # Cartel·la i cordó de soldadura.
        b = ax[(i + 1) % 3]
        for s in (-1, 1):
            tri = [c + a * s * 0.05 + b * 0.05, c + a * s * 0.30 + b * 0.05, c + a * s * 0.05 + b * 0.28]
            n = a.cross(b).normalized() * 0.005
            o = loft([[v + n for v in tri], [v - n for v in tri]], "Cartela", IRON)
            add(o)
    rng = random.Random(3)
    pts = []
    for i in range(34):
        a = tau * i / 11
        pts.append(c + ax[0] * (-0.70 + 1.4 * i / 33) + ax[1] * 0.17 * cos(a) + ax[2] * 0.17 * sin(a) + Vector((0, 0, rng.uniform(-0.02, 0.02))))
    for a, b in zip(pts, pts[1:]):
        camp.wire(a, b, rng.randint(0, 999), 0.0, 0.004, 0.10)
    camp.rag(c + ax[1] * 0.82 + Vector((0, -0.08, 0.02)), c + ax[1] * 0.60 + Vector((0, -0.08, 0.02)), 0.34, "MAT_RvCanvasRed", 3, nu=8, nv=6, fold=0.015)


def jersey_barrier():
    """Bloc de carretera amb la vora esbotzada, armadura a la vista i filferro."""
    prof = [(-0.30, 0.0), (-0.30, 0.075), (-0.165, 0.33), (-0.085, 0.80), (-0.070, 0.815), (0.070, 0.815), (0.085, 0.80), (0.165, 0.33), (0.30, 0.075), (0.30, 0.0)]
    rings = []
    xs = [-1.20, -1.185] + [-1.10 + 0.2 * i for i in range(12)] + [1.185, 1.20]
    for i, x in enumerate(xs):
        k = 0.985 if i in (0, len(xs) - 1) else 1.0
        row = []
        for y, z in prof:
            bite = max(0.0, 1 - abs(x - 0.72) / 0.30) * (0.16 if z > 0.7 else 0.0) * (1 + 0.5 * sin(x * 37))
            row.append((x, y * k, z * k - bite + 0.004 * sin(x * 23 + y * 40) * (1 if z > 0 else 0)))
        rings.append(row)
    o = loft(rings, "Bloc", "MAT_RvConcrete")
    L._shade(o, 28.0)
    add(o)
    # Franja pintada, un pèl per fora de la cara.
    for s in (-1, 1):
        for i in range(6):
            x = -1.08 + 0.36 * i
            v = lambda x, z: Vector((x, s * (0.165 - 0.08 * (z - 0.33) / 0.47 + 0.0065), z))
            f = [v(x, 0.45), v(x + 0.17, 0.45), v(x + 0.25, 0.62), v(x + 0.08, 0.62)]
            n = Vector((0, s * 0.002, 0))
            add(loft([[p + n for p in f], [p - n * 3 for p in f]], "Pintura", "MAT_RvPaintYellow"))
        for x in (-0.65, 0.65):
            bx((0.34, 0.05, 0.05), (x, s * 0.285, 0.026), SHADOW, r=0.003)
    for i, x in enumerate((0.58, 0.70, 0.83)):
        pipe([(x, 0.02 * (i - 1), 0.55), (x + 0.02, 0.03 * (i - 1), 0.78), (x + 0.05 * (i - 1), -0.05 + 0.03 * i, 0.89 + 0.03 * i)], 0.008, RUST, 0.05, 7, 2)
    for x in (-0.55, 0.15):
        pipe([(x - 0.07, 0, 0.79), (x - 0.06, 0, 0.88), (x + 0.06, 0, 0.88), (x + 0.07, 0, 0.79)], 0.010, RUST, 0.04, 7, 3)
    tops = []
    for x in (-1.02, 0.30, 1.06):
        profile((x, 0.0, 0.52), (x + 0.02, -0.02, 1.32), angle_iron(0.035, 0.005), 0.3, RUST)
        tops.append(x + 0.02)
    for z in (1.02, 1.16, 1.29):
        camp.wire((tops[0], -0.03, z), (tops[1], -0.03, z + 0.01), int(z * 50), 0.035)
        camp.wire((tops[1], -0.03, z + 0.01), (tops[2], -0.03, z - 0.01), int(z * 50) + 1, 0.025)


def cheval_de_frise():
    """Cavall de fris: biga amb estaques en creu, filferro i nanses de corda."""
    camp.log((-1.45, 0, 0.62), (1.45, 0.02, 0.60), 0.085, 0.075, 2, segs=11, n=7)
    rng = random.Random(8)
    ups = {0: [], 1: []}
    for i in range(8):
        x = -1.22 + 0.35 * i
        s = 1 if i % 2 else -1
        a = Vector((x + rng.uniform(-0.03, 0.03), s * 0.62, 0.02))
        b = Vector((x + rng.uniform(-0.05, 0.05), -s * 0.60, 1.20 + rng.uniform(-0.05, 0.08)))
        camp.log(a, b, 0.040, 0.030, 30 + i, tip=0.20, segs=8, n=4)
        ups[i % 2].append(a.lerp(b, 0.80))
        if i % 3 == 0:
            camp.lash((x, 0, 0.62), 0.092, (0, pi / 2, 0.3), 3, 0.010)
    for k in (0, 1):
        for a, b in zip(ups[k], ups[k][1:]):
            camp.wire(a + Vector((0, 0.035, 0)), b + Vector((0, 0.035, 0)), rng.randint(0, 99), 0.05, 0.005, 0.13)
    for a, b in zip(ups[0], ups[1]):
        camp.wire(a, b, rng.randint(0, 99), 0.03, 0.005, 0.15)
    for x in (-1.40, 1.40):
        pipe([(x, -0.08, 0.60), (x + 0.03 * x, -0.16, 0.40), (x + 0.03 * x, 0.14, 0.38), (x, 0.08, 0.60)], 0.013, ROPE, 0.12, 6, 4)


# --- Trampes -------------------------------------------------------------------

def nail_trap():
    """Taulons amb claus drets, mig tapats de fulles seques."""
    rng = random.Random(12)
    for i, (a, b) in enumerate((((-0.62, -0.22), (0.60, -0.26)), ((-0.58, 0.02), (0.64, 0.00)), ((-0.64, 0.25), (0.56, 0.27)))):
        plank((a[0], a[1], 0.048), (b[0], b[1], 0.048), 0.17, 0.026, (0, 0, 1), i, (GREY, PINE, GREY)[i], 0.03)
        for j in range(17):
            t = (j + 0.5) / 17
            x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t + (0.045 if j % 2 else -0.045) + rng.uniform(-0.01, 0.01)
            lean = (rng.uniform(-0.012, 0.012), rng.uniform(-0.012, 0.012))
            pipe([(x, y, 0.045), (x + lean[0] * 0.8, y + lean[1] * 0.8, 0.098), (x + lean[0], y + lean[1], 0.120)], 0.0042, (IRON, RUST)[j % 3 == 0], 0, 5, 1, 0.0006)
    for x in (-0.42, 0.40):
        plank((x, -0.36, 0.018), (x + 0.02, 0.37, 0.018), 0.10, 0.030, (0, 0, 1), 9 + int(x * 5), GREY)
    for i in range(24):
        x, y, a, k = rng.uniform(-0.72, 0.72), rng.uniform(-0.40, 0.42), rng.uniform(0, tau), rng.uniform(0.05, 0.09)
        z = 0.068 if any(abs(y - c) < 0.08 for c in (-0.24, 0.01, 0.26)) and abs(x) < 0.55 else 0.006

        def leaf(u, v, x=x, y=y, a=a, k=k, z=z):
            w = (u - 0.5) * k * 0.9 * sin(pi * min(1, v * 0.96 + 0.04)) ** 0.7
            d = (v - 0.5) * k * 1.6
            return Vector((x + d * cos(a) - w * sin(a), y + d * sin(a) + w * cos(a), z + 0.25 * k * (abs(u - 0.5) * 2) + 0.012 * sin(v * 3 + i)))
        sheet(leaf, 2, 3, 0.0015, "MAT_FnLeafDry", 70)


def can_tripwire():
    """Corda estesa amb llaunes i pedretes dins, entre dues estaques."""
    ends = []
    for s in (-1, 1):
        camp.log((s * 1.18, 0, 0.0), (s * 1.24, 0.02, 0.86), 0.034, 0.028, 5 + s, tip=0.10, segs=9, n=4)
        camp.lash((s * 1.215, 0.01, 0.55), 0.034, (0, 0, 0), 3, 0.007)
        camp.log((s * 1.06, 0.14, 0.0), (s * 1.215, 0.02, 0.52), 0.020, 0.017, 9 + s, segs=7, n=2)
        ends.append(Vector((s * 1.20, -0.03, 0.55)))

    def rope(t):
        return ends[0].lerp(ends[1], t) - Vector((0, 0, 0.085 * sin(pi * t)))
    pipe([rope(i / 14) for i in range(15)], 0.0055, ROPE, 0, 6, 1)
    rng = random.Random(5)
    labels = ("MAT_FnPaintRed", None, "MAT_RvPaintYellow", None, "MAT_FnEnamelBlue", None, "MAT_FnEnamelGreen", None, "MAT_FnPaintRed")
    for i in range(11):
        q = rope(0.10 + 0.08 * i)
        l, h = rng.uniform(0.08, 0.17), rng.choice((0.085, 0.105, 0.12))
        r = rng.uniform(0.032, 0.043)
        tilt = (rng.uniform(-0.3, 0.3), rng.uniform(-0.35, 0.35), rng.uniform(0, 3))
        top = q - Vector((0, 0, l))
        pipe([q + Vector((0, 0, 0.006)), q.lerp(top, 0.5) + Vector((0.004, 0, 0)), top], 0.0022, ROPE, 0.02, 4, 1)
        with group(top, tilt):
            tin_can(0, 0, -h, r, h, GALV if i % 3 else RUST, labels[i % 9])
            pipe([(-r + 0.002, 0, -0.012), (0, 0, 0.001), (r - 0.002, 0, -0.012)], 0.0018, IRON, 0.02, 4, 2)
    turn([(0, 0), (0.006, 0.0), (0.012, 0.020), (0.030, 0.050), (0.034, 0.075), (0.030, 0.075), (0.010, 0.030), (0, 0.030)][::-1], "MAT_FnBrass", rope(0.045) - Vector((0, 0, 0.012)), (pi, 0, 0), 14)


ASSETS = {
    "RV_SandbagWall": (asset(sandbag_wall), "Mur recte de sacs terrers, a mitja alçada", "terra", ["refugi", "defensa", "carrer", "militar"]),
    "RV_SandbagCurve": (asset(sandbag_curve), "Mur corbat de sacs terrers", "terra", ["refugi", "defensa", "carrer", "militar"]),
    "RV_SandbagLoophole": (asset(sandbag_loophole), "Parapet alt de sacs amb espitllera de fusta", "terra", ["refugi", "defensa", "militar"]),
    "RV_BarricadeFurniture": (asset(furniture_barricade), "Barricada de mobles amuntegats", "terra", ["defensa", "carrer", "casa", "edifici"]),
    "RV_BarricadeTyres": (asset(tyre_barricade), "Barricada de pneumàtics amb estaques i filferro", "terra", ["defensa", "carrer", "carretera"]),
    "RV_BarricadeDoors": (asset(door_barricade), "Barricada de portes i taulons apuntalats", "terra", ["defensa", "carrer", "edifici"]),
    "RV_TankTrap": (asset(tank_trap), "Eriçó antitanc de bigues soldades", "terra", ["defensa", "carretera", "militar", "platja"]),
    "RV_JerseyBarrier": (asset(jersey_barrier), "Bloc de formigó de carretera amb filferro", "terra", ["defensa", "carretera", "control"]),
    "RV_ChevalDeFrise": (asset(cheval_de_frise), "Cavall de fris amb filferro punxós", "terra", ["defensa", "carretera", "refugi"]),
    "RV_NailTrap": (asset(nail_trap), "Trampa de taulons amb claus i fulles", "terra", ["trampa", "defensa", "bosc", "edifici"]),
    "RV_CanTripwire": (asset(can_tripwire), "Corda d'alarma amb llaunes penjades", "terra", ["trampa", "defensa", "refugi", "bosc"]),
}
