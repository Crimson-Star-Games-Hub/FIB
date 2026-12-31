"""Vida al refugi: energia, ràdio, comerç i tallers."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector, noise

import furn_camp as camp
import mansion_builder_lib as L
from furn_lib import add, ball, bar, bottle, carton, cushion, cyl, group, picture, pipe, ring, sheet, turn
from pilot_car import loft
from refugi_lib import (BURLAP, GALV, GREY, IRON, PINE, PLY, ROPE, RUBBER, RUST, SHADOW, STEEL, TINROOF, angle_iron, asset, bolt, bucket,
                        bx, candle, crate, drum, heap, jerrycan, pallet, plank, plate, profile, sandbag, sheet_uv, table, tin_can)

FAMILY = "refugi"
CHROME, BRASS, BLACK = "MAT_FnChrome", "MAT_FnBrass", "MAT_RvPlasticBlack"


# --- Energia i ràdio -----------------------------------------------------------

def _bike_wheel(r=0.31, tyre=True, spokes=14):
    """Roda de bicicleta al pla XZ, centrada."""
    ring(r, 0.011, (0, 0, 0), CHROME, (pi / 2, 0, 0), 34, 6)
    if tyre:
        ring(r + 0.016, 0.016, (0, 0, 0), RUBBER, (pi / 2, 0, 0), 34, 8)
    cyl(0.018, 0.07, (0, 0, 0), CHROME, (pi / 2, 0, 0), 12)
    for i in range(spokes):
        a, s = tau * i / spokes, 1 if i % 2 else -1
        b = a + 0.5 * s
        pipe([(0.018 * cos(b), s * 0.028, 0.018 * sin(b)), (r * cos(a), 0, r * sin(a))], 0.0013, STEEL, 0, 3, 1)


def bike_generator():
    """Bicicleta sobre bastiment que fa girar una dinamo i carrega bateries."""
    PAINT = "MAT_RvPaintMaroon"
    hub, bb, seat, head = Vector((0.42, 0, 0.40)), Vector((-0.02, 0, 0.34)), Vector((0.10, 0, 0.80)), Vector((-0.47, 0, 0.82))
    for s in (-1, 1):
        for x in (0.42, -0.56):
            bar((x - 0.16, s * 0.30, 0.02), (x + 0.16, s * 0.30, 0.02), 0.05, 0.04, RUST)
        pipe([(0.28, s * 0.30, 0.04), (0.42, s * 0.075, 0.40), (0.56, s * 0.30, 0.04)], 0.014, RUST, 0.02, 8, 2)
    for x in (0.42, -0.56):
        bar((x, -0.32, 0.055), (x, 0.32, 0.055), 0.05, 0.035, RUST)
    bar((-0.56, 0, 0.055), (0.42, 0, 0.055), 0.05, 0.034, RUST)
    pipe([(-0.56, 0, 0.06), (-0.56, 0, 0.42)], 0.020, RUST, 0, 9, 1)
    with group(hub):
        _bike_wheel(0.31)
    for a, b, r in ((bb, seat, 0.016), (seat + Vector((-0.01, 0, -0.05)), head, 0.015), (bb, head + Vector((-0.02, 0, -0.10)), 0.018), (head + Vector((0.02, 0, 0.05)), Vector((-0.56, 0, 0.40)), 0.017), (seat, seat + Vector((0.035, 0, 0.15)), 0.012)):
        pipe([a, b], r, PAINT if r != 0.012 else CHROME, 0, 10, 1)
    for s in (-1, 1):
        pipe([bb + Vector((0, s * 0.03, 0)), hub + Vector((0, s * 0.048, 0))], 0.009, PAINT, 0, 8, 1)
        pipe([seat + Vector((0, s * 0.012, -0.04)), hub + Vector((0, s * 0.048, 0))], 0.008, PAINT, 0, 8, 1)
        # Bieles i pedals.
        d = Vector((0.12 * s, 0, 0.12 * s))
        pipe([bb + Vector((0, s * 0.055, 0)), bb + d + Vector((0, s * 0.065, 0))], 0.009, CHROME, 0, 7, 1)
        bx((0.085, 0.075, 0.022), bb + d + Vector((0, s * 0.112, 0)), BLACK, (0, 0.2, 0))
    cyl(0.022, 0.12, bb, CHROME, (pi / 2, 0, 0), 12)
    cyl(0.090, 0.004, bb + Vector((0, -0.045, 0)), CHROME, (pi / 2, 0, 0), 24)
    # Cadena.
    n, pts = 10, []
    for i in range(n + 1):
        a = pi / 2 + pi * i / n
        pts.append(bb + Vector((0.092 * cos(a), -0.045, 0.092 * sin(a))))
    for i in range(n + 1):
        a = -pi / 2 + pi * i / n
        pts.append(hub + Vector((0.035 * cos(a), -0.045, 0.035 * sin(a))))
    pipe(pts + [pts[0]], 0.0045, IRON, 0, 5, 1)
    # Seient, manillar.
    rings = []
    for x, w, z0, z1 in ((-0.14, 0.018, 0.0, 0.025), (-0.09, 0.024, -0.008, 0.036), (0.0, 0.050, -0.010, 0.042), (0.07, 0.085, -0.008, 0.052), (0.115, 0.078, 0.0, 0.050), (0.125, 0.05, 0.012, 0.040)):
        rings.append([(x, w * cos(tau * i / 12), (z0 + z1) / 2 + (z1 - z0) / 2 * sin(tau * i / 12)) for i in range(12)])
    with group(seat + Vector((0.035, 0, 0.15))):
        o = loft(rings, "Sella", "MAT_FnLeather")
        L._shade(o, 70.0)
        add(o)
    pipe([head + Vector((0.02, 0, 0.04)), head + Vector((0.035, 0, 0.16))], 0.012, CHROME, 0, 9, 1)
    b = head + Vector((0.035, 0, 0.16))
    pipe([b + Vector(q) for q in ((0.16, -0.27, 0.02), (0.02, -0.24, 0.03), (-0.02, 0, 0), (0.02, 0.24, 0.03), (0.16, 0.27, 0.02))], 0.011, CHROME, 0.08, 9, 4)
    for s in (-1, 1):
        pipe([b + Vector((0.07, s * 0.254, 0.026)), b + Vector((0.18, s * 0.272, 0.020))], 0.016, RUBBER, 0, 9, 1)
    # Dinamo amb corretja, bateries i quadre.
    with group((0.95, 0, 0)):
        bx((0.34, 0.30, 0.03), (0, 0, 0.015), GREY)
        bar((-0.55, 0.0, 0.055), (0.0, 0.0, 0.050), 0.05, 0.03, RUST)
        bx((0.14, 0.18, 0.05), (0, 0.02, 0.085), IRON)
        turn([(0, -0.13), (0.05, -0.13), (0.075, -0.115), (0.078, 0.09), (0.060, 0.115), (0.02, 0.12), (0.02, 0.15), (0, 0.15)], "MAT_FnEnamelGreen", (0, 0.02, 0.185), (pi / 2, 0, 0), 22)
        for i in range(6):
            a = tau * i / 6
            bx((0.012, 0.004, 0.030), (0.045 * cos(a), 0.152, 0.185 + 0.045 * sin(a)), SHADOW, (0, -a, 0))
        turn([(0, -0.016), (0.048, -0.016), (0.038, 0), (0.048, 0.016), (0, 0.016)], CHROME, (0, -0.145, 0.185), (pi / 2, 0, 0), 18)
    turn([(0.095, -0.014), (0.105, -0.014), (0.098, 0), (0.105, 0.014), (0.095, 0.014)], IRON, hub + Vector((0, -0.145, 0)), (pi / 2, 0, 0), 24)
    pipe([hub + Vector((0, -0.03, 0)), hub + Vector((0, -0.165, 0))], 0.010, IRON, 0, 8, 1)
    for i in range(3):
        a = tau * i / 3
        pipe([hub + Vector((0, -0.145, 0)), hub + Vector((0.098 * cos(a), -0.145, 0.098 * sin(a)))], 0.005, IRON, 0, 5, 1)
    pipe([hub + Vector((-0.03, -0.145, 0.10)), (0.96, -0.145, 0.228)], 0.0055, RUBBER, 0, 6, 1)
    pipe([hub + Vector((-0.03, -0.145, -0.10)), (0.94, -0.145, 0.142)], 0.0055, RUBBER, 0, 6, 1)
    with group((0.92, 0.46, 0), (0, 0, 0.05)):
        for i in range(2):
            x = -0.15 + 0.30 * i
            bx((0.26, 0.17, 0.19), (x, 0, 0.095), BLACK, r=0.008)
            bx((0.264, 0.174, 0.022), (x, 0, 0.195), "MAT_RvPlasticGrey", r=0.005)
            for s, m in ((-1, "MAT_FnPaintRed"), (1, "MAT_FnBakelite")):
                cyl(0.012, 0.022, (x + s * 0.095, -0.05, 0.216), "MAT_RvLead", segs=10)
                cyl(0.016, 0.014, (x + s * 0.095, -0.05, 0.214), m, segs=8)
            for k in range(4):
                cyl(0.013, 0.010, (x - 0.075 + 0.05 * k, 0.035, 0.210), "MAT_RvPlasticYellow", segs=8)
        pipe([(-0.055, -0.05, 0.226), (0.0, -0.09, 0.27), (0.055, -0.05, 0.226)], 0.005, "MAT_FnPaintRed", 0.05, 6, 3)
    pipe([(0.68, 0.41, 0.225), (0.72, 0.30, 0.28), (0.86, 0.17, 0.12), (0.95, 0.10, 0.09)], 0.005, RUBBER, 0.08, 6, 3)


def solar_panels():
    """Dues plaques solars recuperades sobre un bastiment d'angles, amb cables i bateria."""
    a = 0.60
    def panel(cracked):
        w, h = 0.80, 1.55
        bx((w, 0.012, h), (0, 0.004, 0), "MAT_RvPlasticWhite", r=0.0)
        for s in (-1, 1):
            bx((0.030, 0.040, h + 0.010), (s * (w / 2 - 0.004), 0, 0), "MAT_RvAluminium")
            bx((w - 0.04, 0.038, 0.030), (0, 0, s * (h / 2 - 0.010)), "MAT_RvAluminium")
        for i in range(4):
            for j in range(8):
                c = 0.082
                x, z = -0.288 + 0.192 * i, -0.665 + 0.190 * j
                k = 0.020
                pts = [(-c + k, -c), (c - k, -c), (c, -c + k), (c, c - k), (c - k, c), (-c + k, c), (-c, c - k), (-c, -c + k)]
                add(L.prism_xz([(p, q) for p, q in pts], 0.003, 0, "MAT_RvPaintNavy", 0.0, (x, -0.0045, z)))
        for i in range(4):
            for d in (-0.03, 0.03):
                bx((0.0025, 0.002, 1.48), (-0.288 + 0.192 * i + d, -0.0068, 0), STEEL, r=0)
        if cracked:
            rng = random.Random(4)
            c = Vector((0.16, -0.0095, 0.32))
            for i in range(9):
                q = tau * i / 9 + rng.uniform(-0.2, 0.2)
                l = rng.uniform(0.10, 0.24)
                m = c + Vector((cos(q) * l * 0.5 + 0.015, 0, sin(q) * l * 0.5))
                pipe([c, m, c + Vector((cos(q) * l, 0, sin(q) * l))], 0.0012, "MAT_RvPlasticWhite", 0, 3, 1)
    for i, x in enumerate((-0.42, 0.42)):
        with group((x, -0.02, 0.92), (-(pi / 2 - a), 0, 0.0)):
            panel(i == 1)
    # Bastiment: angles, potes i travessers.
    n = Vector((0, sin(a), cos(a)))
    up = Vector((0, sin(pi / 2 - a), sin(a)))
    for x in (-0.72, 0.0, 0.72):
        lo, hi = Vector((x, -0.02, 0.92)) - up * 0.74, Vector((x, -0.02, 0.92)) + up * 0.74
        off = Vector((0, sin(a), -cos(a))) * 0.050
        profile(lo + off, hi + off, angle_iron(0.040, 0.005), 0, RUST)
        bar(hi + off * 1.2, (x, hi.y + 0.06, 0.03), 0.04, 0.04, GREY)
        bar(lo + off * 1.2, (x, lo.y + 0.02, 0.03), 0.04, 0.04, GREY)
        bar((x + 0.025, lo.y, 0.12), (x + 0.025, hi.y + 0.05, 0.12), 0.022, 0.06, GREY)
        for y in (lo.y + 0.02, hi.y + 0.06):
            bx((0.20, 0.20, 0.09), (x, y, 0.045), "MAT_RvConcrete", r=0.01)
    bar((-0.80, hi.y + 0.085, 0.75), (0.80, hi.y + 0.085, 0.30), 0.022, 0.06, GREY)
    with group((0.20, 0.335, 0.56), (0, 0, 0)):
        bx((0.24, 0.10, 0.30), (0.0, 0.40, 0.0), "MAT_RvPlasticGrey", r=0.012)
        bx((0.15, 0.006, 0.05), (0.0, 0.452, 0.07), "MAT_RvScreenGreen", r=0.002)
        for k in range(3):
            cyl(0.012, 0.018, (-0.06 + 0.06 * k, 0.455, -0.05), ("MAT_FnPaintRed", BLACK, "MAT_RvPlasticYellow")[k], (pi / 2, 0, 0), 10)
    pipe([(0.10, 0.10, 0.88), (0.12, 0.45, 0.55), (0.16, 0.71, 0.50)], 0.006, RUBBER, 0.1, 6, 4)
    pipe([(-0.42, 0.12, 0.86), (-0.15, 0.30, 0.62), (0.12, 0.70, 0.52)], 0.006, RUBBER, 0.1, 6, 4)


def wind_turbine():
    """Aerogenerador casolà: pales tallades d'un tub, alternador de cotxe i cua de xapa."""
    H = 4.35
    pipe([(0, 0, 0.03), (0, 0, 2.4)], 0.038, GALV, 0, 14, 1)
    pipe([(0, 0, 2.2), (0, 0, H)], 0.028, RUST, 0, 12, 1)
    cyl(0.046, 0.08, (0, 0, 2.38), IRON, segs=14)
    bx((0.42, 0.42, 0.10), (0, 0, 0.05), "MAT_RvConcrete", r=0.015)
    for i in range(3):
        a = tau * i / 3 + 0.5
        d = Vector((cos(a), sin(a), 0))
        pipe([Vector((0, 0, 3.3)) + d * 0.03, d * 1.55 + Vector((0, 0, 0.10))], 0.0045, STEEL, 0, 5, 1)
        pipe([d * 1.40 + Vector((0, 0, 0.26)), d * 1.52 + Vector((0, 0, 0.122))], 0.012, IRON, 0, 7, 1)
        camp.log(d * 1.53, d * 1.60 + Vector((0, 0, 0.26)), 0.026, 0.022, i, "MAT_RvBarkBrown", segs=7, n=2)
    cyl(0.036, 0.05, (0, 0, 3.3), IRON, segs=12)
    with group((0, 0, H + 0.02), (0, 0, 0.35)):
        turn([(0, -0.06), (0.040, -0.06), (0.040, 0.0), (0.058, 0.01), (0.058, 0.03), (0, 0.03)], IRON, segs=16)
        bar((0, -0.24, 0.055), (0, 1.05, 0.075), 0.045, 0.045, RUST)
        turn([(0, -0.02), (0.05, -0.02), (0.078, 0.0), (0.082, 0.11), (0.060, 0.14), (0.018, 0.145), (0.018, 0.22), (0, 0.22)], "MAT_RvAluminium", (0, -0.12, 0.165), (pi / 2, 0, 0), 22)
        for i in range(8):
            a = tau * i / 8
            bx((0.012, 0.075, 0.010), (0.082 * cos(a), -0.175, 0.165 + 0.082 * sin(a)), IRON, (0, -a, 0))
        cyl(0.075, 0.012, (0, -0.325, 0.165), IRON, (pi / 2, 0, 0), 20)
        turn([(0, 0.05), (0.045, 0.03), (0.062, 0.0), (0, 0)], "MAT_FnPaintRed", (0, -0.332, 0.165), (pi / 2, 0, 0), 16)
        for k in range(3):
            with group((0, -0.318, 0.165), (0, tau * k / 3 + 0.35, 0)):
                rows = []
                for r, w, tw in ((0.05, 0.050, 0.62), (0.14, 0.075, 0.55), (0.35, 0.082, 0.36), (0.65, 0.064, 0.22), (0.92, 0.046, 0.14), (1.02, 0.026, 0.12)):
                    row = []
                    for u, t in ((-0.35, 0.0), (0.0, 0.008), (0.35, 0.007), (0.65, 0.0), (0.35, -0.001), (0.0, 0.001)):
                        x, y = u * w * 2, -t - 0.10 * w * (1 - (2 * u - 0.3) ** 2)
                        row.append((x * cos(tw) - y * sin(tw), x * sin(tw) + y * cos(tw), r))
                    rows.append(row)
                o = loft(rows, "Pala", "MAT_RvPlasticWhite")
                L._shade(o, 50.0)
                add(o)
                for r in (0.05, 0.10):
                    bolt((0.0, -0.020, r), 0.007, h=0.02)
        tail = [(0.0, -0.05), (0.34, -0.17), (0.40, 0.10), (0.30, 0.30), (0.04, 0.17)]
        with group((0, 0.86, 0.075), (0, 0, pi / 2)):
            add(L.prism_xz(tail, 0.004, 0, "MAT_RvPaintYellow", 0.0))
        for z in (0.0, 0.10):
            for y in (0.92, 1.02):
                bolt((0.024, y, 0.072 + z * 0.1), 0.008, (0, pi / 2, 0))
    pipe([(0.03, 0.0, H - 0.05), (0.047, 0.01, 2.6), (0.050, 0.0, 1.2), (0.055, 0.02, 0.12), (0.30, 0.20, 0.010), (0.45, 0.10, 0.010)], 0.006, RUBBER, 0.05, 6, 3)
    for z in (0.7, 1.7, 3.0, 3.9):
        cyl(0.041 if z > 2.4 else 0.047, 0.014, (0.006, 0, z), "MAT_FnTape", segs=12)


def radio_station():
    """Estació de ràdio casolana sobre taula, amb antena, micròfon i auriculars."""
    table(1.30, 0.62, 0.74, 3, PLY, GREY, 3)
    Z = 0.7395
    # Transmissor obert: bastidor, vàlvules i transformador.
    with group((-0.30, 0.10, Z), (0, 0, 0.06)):
        bx((0.52, 0.30, 0.055), (0, 0, 0.030), GALV)
        bx((0.52, 0.010, 0.27), (0, -0.155, 0.140), "MAT_FnEnamelGrey", r=0.003)
        for i in range(5):
            x = -0.17 + 0.075 * i
            y = 0.03 + 0.05 * (i % 2)
            cyl(0.019, 0.022, (x, y, 0.068), "MAT_FnBakelite", segs=12)
            turn([(0, 0), (0.019, 0), (0.021, 0.015), (0.021, 0.065), (0.012, 0.085), (0.004, 0.095), (0, 0.095)], "MAT_FnGlassClear", (x, y, 0.079), segs=14)
            cyl(0.010, 0.045, (x, y, 0.108), IRON, segs=8)
            cyl(0.004, 0.048, (x, y - 0.011, 0.108), "MAT_RvEmber", segs=5)
        bx((0.085, 0.10, 0.09), (0.205, 0.05, 0.1025), IRON, r=0.006)
        bx((0.060, 0.104, 0.050), (0.205, 0.05, 0.1025), "MAT_FnCopper", r=0.010)
        for x, r in ((-0.17, 0.045), (0.02, 0.055)):
            turn([(0, 0), (r, 0), (r * 1.03, 0.006), (r, 0.012), (r * 0.9, 0.012), (r * 0.88, 0.006), (0, 0.006)], BLACK, (x, -0.159, 0.185), (pi / 2, 0, 0), 22)
            cyl(r * 0.86, 0.002, (x, -0.1655, 0.185), "MAT_FnPaper", (pi / 2, 0, 0), 20)
            pipe([(x, -0.168, 0.165), (x + r * 0.45, -0.168, 0.185 + r * 0.45)], 0.0012, "MAT_FnPaintRed", 0, 4, 1)
        for x, z, r in ((-0.20, 0.075, 0.018), (-0.10, 0.075, 0.018), (0.0, 0.075, 0.018), (0.16, 0.10, 0.034), (0.16, 0.205, 0.024)):
            turn([(0, 0), (r, 0), (r * 0.94, 0.018), (r * 0.8, 0.024), (0, 0.024)], "MAT_FnBakelite", (x, -0.160, z), (pi / 2, 0, 0), 16)
            bx((0.003, 0.003, r * 0.8), (x, -0.185, z + r * 0.45), "MAT_FnPaper", r=0)
        for i in range(3):
            cyl(0.006, 0.010, (0.08, -0.163, 0.07 + 0.035 * i), ("MAT_FnPilotRed", "MAT_FnPilotAmber", "MAT_RvScreenGreen")[i], (pi / 2, 0, 0), 8)
        # Bobina d'antena.
        pts = [(-0.21 + 0.05 * cos(tau * i / 10), -0.09 + 0.05 * sin(tau * i / 10), 0.08 + 0.0016 * i) for i in range(81)]
        pipe(pts, 0.0035, "MAT_FnCopper", 0, 4, 1)
    with group((0.30, 0.12, Z), (0, 0, -0.22)):
        cushion((0.36, 0.22, 0.24), (0, 0, 0.125), "MAT_FnWalnut", 0, r=0.03, wrinkle=0, n=8)
        cyl(0.078, 0.004, (-0.075, -0.1105, 0.135), "MAT_RvBurlap", (pi / 2, 0, 0), 22)
        ring(0.080, 0.005, (-0.075, -0.112, 0.135), BRASS, (pi / 2, 0, 0), 24, 6)
        bx((0.13, 0.005, 0.055), (0.085, -0.1115, 0.17), "MAT_FnBulb", r=0.002)
        for i in range(6):
            bx((0.0012, 0.002, 0.030 if i % 2 else 0.045), (0.035 + 0.02 * i, -0.1145, 0.17), "MAT_FnInk", r=0)
        for x in (0.045, 0.125):
            turn([(0, 0), (0.021, 0), (0.019, 0.020), (0, 0.021)], "MAT_FnBakelite", (x, -0.110, 0.085), (pi / 2, 0, 0), 14)
    # Micròfon de peu, manipulador i auriculars.
    with group((0.02, -0.15, Z)):
        turn([(0, 0), (0.050, 0), (0.052, 0.010), (0.018, 0.020), (0.009, 0.03), (0.009, 0.15), (0, 0.15)], "MAT_FnBakelite", segs=18)
        with group((0, 0, 0.185), (0.18, 0, 0)):
            turn([(0, -0.020), (0.036, -0.018), (0.042, 0), (0.036, 0.018), (0, 0.022)], CHROME, rot=(pi / 2, 0, 0), segs=20)
            for i in range(-2, 3):
                pipe([(-0.034 + abs(i) * 0.005, -0.022, 0.012 * i), (0.034 - abs(i) * 0.005, -0.022, 0.012 * i)], 0.0022, IRON, 0, 4, 1)
    with group((-0.02, -0.235, Z), (0, 0, 0.3)):
        pass
    with group((0.35, -0.18, Z + 0.016), (0, 0, 0.5)):
        for s in (-1, 1):
            turn([(0, 0), (0.032, 0), (0.036, 0.010), (0.030, 0.026), (0, 0.030)], BLACK, (s * 0.075, 0, -0.012), (0, 0.18 * s, 0), 16)
        pipe([(-0.075, 0.0, 0.012), (-0.085, 0.06, 0.014), (-0.04, 0.13, 0.010), (0.04, 0.13, 0.010), (0.085, 0.06, 0.014), (0.075, 0, 0.012)], 0.004, STEEL, 0.05, 6, 3)
    with group((-0.30, -0.20, Z + 0.001), (0, 0, -0.1)):
        bx((0.21, 0.15, 0.006), (0, 0, 0.003), "MAT_FnPaperOld")
        bx((0.20, 0.145, 0.004), (0.004, 0.0, 0.0085), "MAT_FnPaper", (0, 0, 0.05))
        for i in range(6):
            bx((0.15 - 0.02 * (i % 3), 0.004, 0.0012), (-0.005 - 0.01 * (i % 3), 0.05 - 0.018 * i, 0.0108), "MAT_FnInk", (0, 0, 0.05), 0)
        pipe([(0.06, -0.05, 0.016), (0.16, 0.05, 0.010)], 0.0035, "MAT_RvPlasticYellow", 0, 6, 1)
    # Antena: pal amb quadre de fil i dipols; bateria i cables.
    camp.log((0.52, 0.40, 0), (0.50, 0.38, 2.55), 0.026, 0.020, 4, GREY, segs=8, n=5, bow=0.004)
    with group((0.50, 0.355, 2.10), (0, 0.10, 0)):
        for a in (0.785, -0.785):
            bx((0.95, 0.020, 0.026), (0, 0.0 + 0.012 * (a > 0), 0), PINE, (0, a, 0))
        for k in range(5):
            r = 0.45 - 0.035 * k
            pts = [(r * cos(tau * i / 4 + 0.785), -0.016, r * sin(tau * i / 4 + 0.785)) for i in range(5)]
            pipe(pts, 0.0022, "MAT_FnCopper", 0, 4, 1)
    pipe([(0.48, 0.34, 1.78), (0.40, 0.33, 1.30), (0.15, 0.32, 0.95), (-0.18, 0.24, 0.80)], 0.004, RUBBER, 0.15, 6, 4)
    for z in (0.50, 0.70):
        camp.lash((0.515, 0.372, z), 0.050, (0, 0, 0), 2, 0.006)
    with group((-0.36, 0.0, 0), (0, 0, 0.1)):
        bx((0.30, 0.18, 0.20), (0, 0, 0.10), BLACK, r=0.008)
        for s, m in ((-1, "MAT_FnPaintRed"), (1, "MAT_FnBakelite")):
            cyl(0.013, 0.022, (s * 0.10, -0.04, 0.208), "MAT_RvLead", segs=10)
            pipe([(s * 0.10, -0.04, 0.215), (s * 0.12, 0.10, 0.34), (s * 0.05, 0.31, 0.55), (s * 0.03, 0.315, 0.80), (s * 0.02, 0.20, 0.79)], 0.004, m, 0.08, 6, 3)


# --- Plans, comerç i tallers ---------------------------------------------------

def map_table():
    """Taula de comandament amb el plànol de la zona, pedres i fitxes."""
    table(1.60, 1.00, 0.78, 6, GREY, PINE, 5, PLY)
    Z = 0.7795
    def paper(u, v):
        x, y = (u - 0.5) * 1.20, (0.5 - v) * 0.86
        c = max(0.0, (u - 0.82) / 0.18) * max(0.0, (v - 0.70) / 0.30)
        return Vector((x - 0.05 * c, y + 0.04 * c, Z + 0.0045 + 0.075 * c * c + 0.0022 * sin(u * 19) * sin(v * 13)))
    with group((-0.08, 0.0, 0), (0, 0, 0.04)):
        sheet_uv(paper, 20, 14, "MAT_RvTex_refugi_plano")
        for i, (x, y) in enumerate(((-0.52, 0.36), (0.50, 0.35), (-0.53, -0.35))):
            camp.rock(0.10, (x, y, Z + 0.026), 60 + i, 0.62)
        # Fitxes: bales dretes, taps i un cotxet de fusta.
        for i, (x, y) in enumerate(((0.02, 0.06), (0.07, 0.10), (0.05, 0.0), (-0.14, -0.22))):
            cyl(0.008, 0.045, (x, y, Z + 0.030), BRASS, segs=10)
            turn([(0.0075, 0), (0.005, 0.014), (0, 0.022)], "MAT_FnCopper", (x, y, Z + 0.0525), segs=10)
        for i, (x, y, m) in enumerate(((0.24, 0.22, "MAT_FnPaintRed"), (0.30, 0.12, "MAT_FnPaintRed"), (0.33, -0.06, "MAT_FnPaintRed"), (-0.34, 0.08, "MAT_FnEnamelBlue"), (-0.26, 0.03, "MAT_FnEnamelBlue"))):
            turn([(0, 0), (0.016, 0), (0.017, 0.008), (0, 0.009)], m, (x, y, Z + 0.0085), segs=12)
        pipe([(0.02, 0.05, Z + 0.012), (-0.10, -0.08, Z + 0.012), (-0.20, -0.20, Z + 0.012)], 0.002, "MAT_FnPaintRed", 0.05, 4, 3)
    with group((0.64, 0.34, Z)):
        turn([(0, 0), (0.070, 0), (0.076, 0.012), (0.074, 0.045), (0.042, 0.056), (0, 0.056)], "MAT_FnEnamelGreen", segs=18)
        turn([(0.039, 0.050), (0.055, 0.10), (0.050, 0.145), (0.037, 0.186), (0.034, 0.186), (0.047, 0.145), (0.052, 0.10), (0.036, 0.050)], "MAT_FnGlassClear", segs=16)
        turn([(0, 0), (0.007, 0.012), (0.005, 0.028), (0, 0.045)], "MAT_RvFlame", (0, 0, 0.075), segs=8)
        turn([(0.046, 0.18), (0.052, 0.185), (0.030, 0.222), (0.014, 0.235), (0, 0.236)], "MAT_FnEnamelGreen", segs=18)
        pipe([(-0.070, 0, 0.03), (-0.078, 0, 0.14), (-0.04, 0, 0.27), (0.04, 0, 0.27), (0.078, 0, 0.14), (0.070, 0, 0.03)], 0.003, IRON, 0.05, 5, 3)
    with group((0.62, -0.26, Z + 0.001), (0, 0, 0.6)):
        turn([(0, 0), (0.034, 0), (0.036, 0.006), (0.036, 0.016), (0.031, 0.018), (0.030, 0.011), (0, 0.011)], BRASS, segs=22)
        bx((0.046, 0.005, 0.0015), (0, 0, 0.014), "MAT_FnPaintRed", (0, 0, 0.5), 0)
        cyl(0.031, 0.0015, (0, 0, 0.0185), "MAT_FnGlassClear", segs=20)
        turn([(0, 0), (0.036, 0), (0.036, 0.004), (0, 0.005)], BRASS, (0, 0.038, 0.034), (-1.2, 0, 0), 22)
    with group((0.60, -0.02, Z + 0.003), (0, 0, 1.2)):
        for s in (-1, 1):
            pipe([(0, 0, 0.004), (0.13, s * 0.022, 0.003)], 0.0028, STEEL, 0, 6, 1, 0.0008)
        cyl(0.007, 0.008, (0, 0, 0.005), BRASS, segs=10)
    for i, (y, z, r) in enumerate(((-0.24, 0.258, 0.026), (-0.17, 0.254, 0.022), (-0.205, 0.300, 0.024), (0.10, 0.258, 0.026))):
        with group((-0.15 + 0.05 * i, y, z), (0, pi / 2, 0.04 * i)):
            turn([(r * 0.7, -0.38), (r, -0.38), (r, 0.38), (r * 0.7, 0.38), (r * 0.7, 0.30), (0, 0.30)], "MAT_FnPaperOld", segs=14)
            cyl(r + 0.0015, 0.018, (0, 0, 0.05), ROPE, segs=12)
    crate((0.42, 0.05, 0.232), 0.36, 0.44, 0.22, 0.05, PINE, False, 8, 2)


def barter_counter():
    """Taulell d'intercanvi sobre bidons, amb balança, tendal i gènere."""
    for s, m in ((-1, "MAT_FnEnamelBlue"), (1, "MAT_RvPaintOlive")):
        drum((s * 0.72, 0, 0), m, seed=4 + s)
    for i in range(3):
        plank((-1.12, -0.19 + 0.20 * i, 0.892), (1.13, -0.19 + 0.20 * i, 0.892), 0.195, 0.040, (0, 0, 1), 5 + i, (PINE, GREY)[i % 2], 0.015)
    Z = 0.913
    def cloth(u, v):
        x = -0.36 + 0.72 * u
        if v < 0.62:
            return Vector((x, 0.22 - 0.525 * v / 0.62, Z + 0.004 + 0.003 * sin(u * 14) * sin(v * 9)))
        k = (v - 0.62) / 0.38
        return Vector((x + 0.02 * sin(u * 5) * k, -0.306 - 0.022 * abs(sin(u * 12)) * k - 0.006, Z + 0.002 - (0.36 + 0.03 * abs(sin(u * 27)) * (v == 1)) * k))
    sheet(cloth, 24, 13, 0.004, "MAT_RvCanvasRed")
    # Balança de plats.
    with group((-0.02, 0.02, Z + 0.007)):
        turn([(0, 0), (0.09, 0), (0.094, 0.012), (0.030, 0.030), (0.014, 0.05), (0.012, 0.24), (0.020, 0.25), (0.012, 0.27), (0, 0.285)], BRASS, segs=20)
        with group((0, 0, 0.245), (0, 0.10, 0)):
            pipe([(-0.20, 0, 0.0), (0, 0, 0.018), (0.20, 0, 0.0)], 0.006, BRASS, 0.12, 8, 4)
        for s in (-1, 1):
            z0 = 0.245 - s * 0.020
            for i in range(3):
                a = tau * i / 3
                pipe([(s * 0.199, 0, z0), (s * 0.199 + 0.068 * cos(a), 0.068 * sin(a), z0 - 0.155)], 0.0013, IRON, 0, 3, 1)
            turn([(0, 0), (0.045, 0.004), (0.074, 0.020), (0.071, 0.021), (0.043, 0.008), (0, 0.005)], BRASS, (s * 0.199, 0, z0 - 0.175), segs=20)
        for i in range(5):
            cyl(0.0058, 0.05, (0.185 + 0.010 * i - 0.01, 0.01 * (i % 2), 0.0665 + 0.006 * (i % 2)), "MAT_FnBrass", (pi / 2, 0, 0.3 * i), 6)
    # Gènere: llaunes, ampolles, pa, tabac i un sac obert.
    for i in range(6):
        tin_can(-0.92 + 0.085 * (i % 3), 0.12 - 0.09 * (i // 3), Z, 0.038, 0.105, GALV, ("MAT_FnPaintRed", "MAT_RvPaintYellow", "MAT_FnEnamelGreen")[i % 3], lid=True)
    for i in range(3):
        tin_can(-0.88 + 0.085 * i - 0.0, 0.08, Z + 0.106, 0.038, 0.105, GALV, ("MAT_RvPaintYellow", "MAT_FnPaintRed", "MAT_FnEnamelBlue")[i], lid=True) if i < 2 else None
    for i, m in enumerate(("MAT_FnGlassGreen", "MAT_FnGlassAmber", "MAT_FnGlassGreen", "MAT_FnGlassAmber")):
        bottle(-0.50 + 0.082 * i - 0.10, 0.14 - 0.02 * (i % 2), Z, 0.034, 0.27 - 0.03 * (i % 2), m)
    with group((0.70, 0.02, Z), (0, 0, 0.1)):
        crate((0, 0, 0), 0.44, 0.36, 0.13, 0, GREY, True, 6, 1)
        for i in range(8):
            ball(0.043, (-0.14 + 0.092 * (i % 4), -0.075 + 0.14 * (i // 4), 0.075), "MAT_RvFruitOrange" if i % 5 else "MAT_FnLemon", (1, 1, 0.94), 12)
        for i in range(3):
            ball(0.042, (-0.09 + 0.092 * i, 0.0, 0.135), "MAT_RvFruitOrange", (1, 1, 0.94), 12)
    with group((-0.62, -0.20, Z + 0.001), (0, 0, 0.25)):
        pipe([(-0.10, 0, 0.012), (0.03, 0, 0.012)], 0.011, "MAT_FnWalnut", 0, 9, 1)
        add(L.prism_xz([(0.03, -0.010), (0.20, -0.004), (0.225, 0.012), (0.03, 0.012)], 0.003, 0, STEEL, 0, (0, 0, 0.0025), (pi / 2, 0, 0)))
    # Pissarreta, sac de gra i caixes al davant.
    with group((0.26, -0.345, 0.50), (0.0, 0, 0)):
        pass
    with group((-0.02, -0.58, 0), (0, 0, 0.2)):
        rows = []
        for z, r in ((0.0, 0.15), (0.03, 0.19), (0.16, 0.205), (0.30, 0.18), (0.38, 0.165), (0.42, 0.20), (0.40, 0.215), (0.36, 0.195), (0.39, 0.165), (0.33, 0.15)):
            rows.append([(r * cos(tau * i / 18) * (1 + 0.07 * noise.noise(Vector((i * 0.8, z * 6, 1)))), r * sin(tau * i / 18) * (1 + 0.07 * noise.noise(Vector((i * 0.8, z * 6, 5)))), z) for i in range(18)])
        o = loft(rows, "Sac", BURLAP)
        L._shade(o, 70.0)
        add(o)
        heap(0.150, 0.150, 0.05, (0, 0, 0.325), "MAT_RvStraw", 3, 14, 4)
    crate((0.52, -0.56, 0), 0.46, 0.34, 0.30, -0.15, PINE, True, 5)
    for i in range(3):
        with group((0.40 + 0.11 * i, -0.56, 0.03), (0.0, 0.12 * (i - 1), -0.15)):
            bottle(0, 0, 0, 0.042, 0.34, ("MAT_FnGlassGreen", "MAT_FnGlassAmber", "MAT_FnGlassDirty")[i], tag=False)
    # Pals i tendal curt.
    for s in (-1, 1):
        camp.log((s * 1.05, 0.34, 0), (s * 1.04, 0.30, 2.22), 0.034, 0.028, 5 + s, segs=8, n=5, bow=0.005)
        bar((s * 1.04, 0.30, 1.86), (s * 1.04, -0.52, 2.02), 0.035, 0.035, GREY)
    camp.log((-1.14, 0.30, 2.18), (1.14, 0.30, 2.17), 0.026, 0.024, 8, GREY, segs=8, n=4)
    camp.log((-1.14, -0.52, 2.04), (1.14, -0.52, 2.04), 0.022, 0.020, 9, GREY, segs=8, n=4)
    def awning(u, v):
        x = (u - 0.5) * 2.24
        if v < 0.8:
            k = v / 0.8
            return Vector((x, 0.30 - 0.86 * k, 2.215 - 0.145 * k - 0.05 * sin(pi * k) * (0.6 + 0.4 * sin(u * 15) ** 2)))
        k = (v - 0.8) / 0.2
        return Vector((x, -0.565 - 0.012 * sin(u * 44) * k, 2.068 - (0.17 - 0.05 * abs(sin(u * pi * 8))) * k))
    n = 8
    for i in range(n):
        m = ("MAT_RvCanvasSand", "MAT_RvCanvasBlue")[i % 2]
        sheet(lambda u, v, i=i: awning((i + u) / n, v), 4, 10, 0.004, m)


# Materials gairebé iguals que cada peça comparteix, per no passar de disset.
RADIO_SAME = {"MAT_FnBakelite": BLACK, RUBBER: BLACK, "MAT_FnInk": BLACK, "MAT_FnPilotRed": "MAT_RvEmber", "MAT_FnPilotAmber": "MAT_FnBulb", "MAT_RvScreenGreen": "MAT_FnBulb",
              BURLAP: ROPE, CHROME: GALV, STEEL: GALV, "MAT_RvLead": GALV, "MAT_FnPaperOld": "MAT_FnPaper", PINE: GREY, "MAT_RvPlasticYellow": BRASS}
BARTER_SAME = {"MAT_FnEnamelGreen": "MAT_RvPaintOlive", "MAT_FnGlassDirty": "MAT_FnGlassGreen", "MAT_FnLemon": "MAT_RvFruitOrange", STEEL: GALV, "MAT_FnBakelite": IRON,
               "MAT_RvBarkBrown": GREY, "MAT_RvStraw": "MAT_RvCanvasSand", "MAT_RvPaintYellow": BRASS, "MAT_FnWalnut": GREY}


ASSETS = {
    "RV_BikeGenerator": (asset(bike_generator), "Generador de bicicleta amb dinamo i bateries", "terra", ["refugi", "energia", "taller", "gimnàs"]),
    "RV_SolarPanels": (asset(solar_panels), "Dues plaques solars recuperades sobre bastiment", "terra", ["refugi", "energia", "terrat", "exterior"]),
    "RV_WindTurbine": (asset(wind_turbine), "Aerogenerador casolà amb tensors", "terra", ["refugi", "energia", "terrat", "exterior"]),
    "RV_RadioStation": (asset(radio_station, same=RADIO_SAME), "Estació de ràdio casolana amb antena de quadre", "terra", ["refugi", "ràdio", "taller", "militar"]),
    "RV_MapTable": (asset(map_table), "Taula de comandament amb plànol de la zona", "terra", ["refugi", "militar", "oficina", "missió"]),
    "RV_BarterCounter": (asset(barter_counter, same=BARTER_SAME), "Taulell d'intercanvi amb balança i tendal", "terra", ["refugi", "mercat", "botiga"]),
}
