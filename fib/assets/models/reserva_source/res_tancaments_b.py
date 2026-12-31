"""Portes i portalades del kit de reserva (tanques i baranes a `res_tancaments.py`)."""
from math import cos, pi, radians, sin, tau
from random import Random

from furn_lib import L, ball, box, cyl, group, pipe, ring, turn
from pilot_car import loft
from res_obra_lib import (add, circle, frame, plan, poly, prof, ringed, rod, rough, round_hole, screw, slab, stone, strap, wall, wavy, wires)

FAMILY = "arquitectura"
IRON, RUST, CAST, STEEL, BRASS = "MAT_FnIron", "MAT_FnRust", "MAT_RvCastIron", "MAT_FnSteel", "MAT_FnBrass"
SAND, CONC, GREY, GALV = "MAT_RvSandstone", "MAT_RvConcrete", "MAT_RvWoodGrey", "MAT_RvGalvanized"
PANE, DARK = "MAT_RvGlassPane", "MAT_FnShadow"


# --- Persiana de garatge ----------------------------------------------------------

def _curtain(w, z_low, z_top, mat, tilt=0.0, bulge=0.02, seed=1):
    """Cortina de lamel·les corbes en una sola làmina amb gruix."""
    n = max(3, round((z_top - z_low) / 0.085))
    front = []
    for i in range(n):
        for t, o in ((0.0, 0.0), (0.12, -0.010), (0.5, -0.017), (0.88, -0.010)):
            front.append((o, z_low + (z_top - z_low) * (i + t) / n))
    front.append((0.0, z_top))
    contour = front + [(0.006, z_top), (0.006, z_low)]
    rings, m = [], 14
    for k in range(m + 1):
        u = k / m
        x = -w / 2 + w * u
        rings.append([(x, y - bulge * sin(pi * u) * sin(pi * (z - z_low) / (z_top - z_low)) * (1 + 0.5 * sin(7 * u + seed)), z + tilt * (u - 0.5) * (z_top - z) / (z_top - z_low)) for y, z in contour])
    obj = loft(rings, "Persiana", mat)
    L._shade(obj, 28.0)
    add(obj)


def garage_shutter(z_low=0.05, tilt=0.0):
    """Persiana metàl·lica amb guies, caixó, pany i nanses."""
    w, h, mat = 2.6, 2.4, "MAT_RvPaintSky"
    for s in (-1, 1):
        x = s * (w / 2 + 0.045)
        plan([(x - 0.045, -0.01), (x + 0.045, -0.01), (x + 0.045, -0.11), (x - 0.045, -0.11)] if s < 0 else [(x - 0.045, -0.01), (x + 0.045, -0.01), (x + 0.045, -0.11), (x - 0.045, -0.11)], 0, h, "MAT_RvPaintNavy", 0.006)
        for z in (0.25, 1.0, 1.75):
            slab((0.14, 0.008, 0.10), (x + s * 0.02, -0.006, z), RUST, 0.002)
            screw(x + s * 0.068, -0.010, z, IRON, 0.012)
    # Caixó amb tapes laterals i xapa abonyegada
    c = [(0.0, h - 0.02), (-0.20, h - 0.02), (-0.32, h + 0.08), (-0.32, h + 0.26), (-0.22, h + 0.36), (0.0, h + 0.36)]
    prof(c, -w / 2 - 0.08, w / 2 + 0.08, "MAT_RvPaintNavy", 0.008)
    for s in (-1, 1):
        prof([(y * 1.05 - 0.002, h + 0.17 + (z - h - 0.17) * 1.06) for y, z in c[1:5]] + [(-0.004, h + 0.371), (-0.004, h - 0.031)], s * (w / 2 + 0.08) - 0.012, s * (w / 2 + 0.08) + 0.012, IRON)
    _curtain(w + 0.03, z_low, h + 0.02, mat, tilt)
    for x0 in (0,):
        with group((0, 0, z_low), (0, -math_tilt(tilt, w), 0)):
            slab((w - 0.01, 0.045, 0.075), (0, -0.004, 0.012), RUST, 0.006)
            for x in (-0.75, 0.75):
                pipe([(x - 0.08, -0.024, 0.02), (x - 0.08, -0.065, 0.02), (x + 0.08, -0.065, 0.02), (x + 0.08, -0.024, 0.02)], 0.008, IRON, 0.02, 8, 3)
            slab((0.13, 0.012, 0.10), (0, -0.032, 0.075), STEEL, 0.004)
            turn([(0.026, 0), (0.024, 0.008), (0.010, 0.010), (0, 0.009)], BRASS, (0, -0.036, 0.08), (pi / 2, 0, 0), segs=14)
    if z_low < 0.3:
        pipe([(-0.16, -0.03, 0.055), (-0.16, -0.09, 0.06), (-0.22, -0.09, 0.06), (-0.22, -0.03, 0.055)], 0.007, STEEL, 0.03, 8, 4)


def math_tilt(t, w):
    from math import atan2
    return atan2(t, w)


# --- Fusta -------------------------------------------------------------------------

def _strap_hinge(x, y, z, w, s, mat=IRON):
    """Frontissa de forja que acaba en punta."""
    poly([(x, z - 0.030), (x + s * w * 0.8, z - 0.018), (x + s * w * 0.9, z - 0.032), (x + s * w, z), (x + s * w * 0.9, z + 0.032), (x + s * w * 0.8, z + 0.018), (x, z + 0.030)], y - 0.010, y, mat, 0.002)
    for t in (0.08, 0.30, 0.52, 0.74):
        screw(x + s * w * t, y - 0.009, z, mat, 0.014, 0.012)
    cyl(0.018, 0.10, (x - s * 0.012, y - 0.004, z), mat, segs=12, bevel=0.003)


def _planks(x0, x1, z0, z1, n, mat, seed=0, t=0.045, y=0.0, wear=0.05):
    rng, bw = Random(seed), (x1 - x0) / n
    for i in range(n):
        low = rng.choice((0.0, 0.0, 0.4, 1.0)) * wear
        slab((bw - 0.006, t, z1 - z0 - low), (x0 + bw * (i + 0.5), y + rng.uniform(-0.003, 0.003), (z0 + low + z1) / 2), mat, 0.006)


def coach_doors():
    """Portalada de cotxeres amb brancals de carreu, llinda de fusta i portella oberta."""
    W, H, wood = 2.7, 2.9, "MAT_RvWoodGreen"
    z, k = 0.0, 0
    while z < H - 0.05:
        h = 0.415
        for s in (-1, 1):
            ww = 0.46 if k % 2 else 0.32
            stone((ww, 0.36, h - 0.006), (s * (W / 2 + ww / 2), 0.0, z + h / 2), SAND, k * 3 + s, (0, 0, 0), 2, 0.10, 0.02)
        z += h
        k += 1
    box((W + 0.86, 0.34, 0.30), (0, 0.01, z + 0.150), "MAT_RvWoodBurnt", 0.03)
    top = z - 0.004
    for s in (-1, 1):
        slab((W / 2 - 0.02, 0.02, top - 0.06), (s * W / 4, 0.062, top / 2 + 0.02), GREY, 0.0) if s < 0 else None
    # Fulla fixa de l'esquerra
    _planks(-W / 2 + 0.01, -0.004, 0.03, top, 7, wood, 2)
    for zz in (0.32, 1.45, 2.55):
        slab((W / 2 - 0.05, 0.045, 0.16), (-W / 4, 0.040, zz), wood, 0.008)
        _strap_hinge(-W / 2 + 0.02, -0.022, zz, 1.0, 1)
    # Fulla de la dreta amb el buit de la portella
    px0, px1, pz = 0.17, 1.19, 2.14
    _planks(0.004, px0, 0.03, top, 1, wood, 3)
    _planks(px1, W / 2 - 0.01, 0.03, top, 1, wood, 4)
    _planks(px0, px1, pz, top, 5, wood, 5, wear=0.0)
    slab((W / 2 - 0.05, 0.045, 0.14), (W / 4, 0.042, 2.62), wood, 0.008)
    slab((px1 - px0 + 0.16, 0.045, 0.10), ((px0 + px1) / 2, 0.042, pz + 0.055), wood, 0.008)
    for x in (px0 - 0.045, px1 + 0.045):
        slab((0.075, 0.043, pz - 0.03), (x, 0.042, pz / 2 + 0.03), wood, 0.008)
    _strap_hinge(W / 2 - 0.02, -0.022, 2.55, 1.0, -1)
    slab((0.09, 0.03, top - 0.04), (0.0, -0.030, top / 2 + 0.02), wood, 0.008)
    with group((px1 - 0.004, 0.0, 0), (0, 0, radians(-68))):
        w = px1 - px0 - 0.012
        _planks(-w, 0, 0.05, pz - 0.012, 5, wood, 6)
        for zz in (0.35, 1.10, 1.85):
            slab((w - 0.06, 0.04, 0.12), (-w / 2, 0.038, zz), wood, 0.008)
        rod((-w + 0.10, 0.038, 0.42), (-0.10, 0.038, 1.03), 0.11, wood, 0.032)
        for zz in (0.35, 1.85):
            _strap_hinge(-0.012, -0.022, zz, 0.62, -1)
        ring(0.052, 0.008, (-w + 0.11, -0.040, 1.06), IRON, (pi / 2, 0, 0), 18, 6)
        turn([(0.035, 0), (0.030, 0.012), (0.014, 0.018), (0, 0.022)], IRON, (-w + 0.11, -0.021, 1.115), (pi / 2, 0, 0), segs=12)
        slab((0.09, 0.008, 0.16), (-w + 0.09, -0.025, 0.90), IRON, 0.003)
    for i in range(8):
        for zz in (0.72, 2.15):
            screw(-W / 2 + 0.12 + i * 0.155, -0.021, zz, IRON, 0.018, 0.016)


def stable_door():
    """Porta holandesa: mitja fulla de baix tancada i la de dalt oberta."""
    w, h, wood = 1.10, 2.20, "MAT_RvWoodRed"
    for s in (-1, 1):
        box((0.12, 0.16, h + 0.02), (s * (w / 2 + 0.06), 0, h / 2 + 0.01), GREY, 0.012)
    box((w + 0.46, 0.18, 0.16), (0, 0, h + 0.10), GREY, 0.018)
    slab((w + 0.27, 0.22, 0.04), (0, 0, 0.0185), SAND, 0.01)

    def leaf(z0, z1, seed):
        _planks(0.006, w - 0.006, z0, z1, 7, wood, seed, 0.028, wear=0.03 if z0 < 0.5 else 0)
        for z in (z0 + 0.12, z1 - 0.10):
            slab((w - 0.03, 0.028, 0.12), (w / 2, -0.027, z), wood, 0.006)
            _strap_hinge(0.0, -0.040, z, 0.55, 1)
        rod((0.09, -0.027, z0 + 0.20), (w - 0.10, -0.027, z1 - 0.18), 0.105, wood, 0.024)
    with group((-w / 2, 0, 0)):
        leaf(0.05, 1.17, 3)
        slab((w - 0.01, 0.075, 0.035), (w / 2, -0.014, 1.186), GREY, 0.006)
        for zz in (0.95,):
            pipe([(w - 0.30, -0.055, zz), (w + 0.05, -0.055, zz)], 0.010, IRON, 0, 8, 1)
            for x in (w - 0.24, w - 0.08):
                slab((0.03, 0.04, 0.05), (x, -0.045, zz), IRON, 0.004)
            pipe([(w - 0.17, -0.055, zz), (w - 0.17, -0.10, zz - 0.02), (w - 0.17, -0.10, zz - 0.06)], 0.008, IRON, 0.02, 8, 3)
    with group((-w / 2, -0.03, 0), (0, 0, radians(-118))):
        leaf(1.225, h - 0.01, 5)
        ring(0.045, 0.007, (w - 0.10, -0.030, 1.62), IRON, (pi / 2, 0, 0), 16, 6)
    # Vora rosegada i ferradura penjada a la llinda
    strap([(0.075 * cos(radians(a)), h + 0.115 + 0.085 * sin(radians(a))) for a in range(-55, 236, 18)], 0.010, 0.022, RUST, -0.096)


def warehouse_door():
    """Porta corredissa penjada d'un carril; va davant d'un buit de fins a 2 m."""
    y = -0.16
    prof([(y - 0.030, 2.72), (y + 0.030, 2.72), (y + 0.030, 2.80), (y - 0.030, 2.80)], -2.25, 2.25, IRON, 0.006)
    prof([(0.0, 2.93), (0.0, 2.96), (-0.27, 2.90), (-0.27, 2.82), (-0.264, 2.82), (-0.264, 2.894)], -2.28, 2.28, GALV)
    for x in (-2.0, -1.0, 0.0, 1.0, 2.0):
        slab((0.06, 0.012, 0.26), (x, -0.006, 2.80), IRON, 0.003)
        rod((x, -0.004, 2.80), (x, y + 0.02, 2.78), 0.05, IRON, 0.012)
        for z in (2.70, 2.90):
            screw(x, -0.011, z, RUST, 0.013)
    for x in (-2.21, 2.21):
        slab((0.05, 0.10, 0.13), (x, y, 2.76), RUST, 0.006)
    with group((-1.02, y, 0)):
        w, h, paint = 2.2, 2.55, "MAT_RvPaintOlive"
        wavy(w - 0.06, h - 0.06, (0, 0.006, 0.08), paint, 24, 0.013, (0, 0, 0), 0.003, 0.016, 4, 0, 6)
        for x in (-w / 2 + 0.04, 0.0, w / 2 - 0.04):
            slab((0.08, 0.050, h), (x, -0.024, 0.05 + h / 2), RUST if x == 0 else paint, 0.005)
        for z in (0.10, 1.30, 0.01 + h):
            slab((w - 0.02, 0.044, 0.09), (0, -0.023, z), paint, 0.005)
        for s in (-1, 1):
            rod((s * (w / 2 - 0.09), -0.022, 0.16), (s * 0.05, -0.022, 1.24), 0.055, paint, 0.020)
        for x in (-0.80, 0.80):
            for yy in (-0.055, 0.055):
                slab((0.10, 0.010, 0.36), (x, yy, 2.66), IRON, 0.003)
            slab((0.16, 0.13, 0.012), (x, 0, 2.590), IRON, 0.003)
            turn([(0, -0.020), (0.060, -0.020), (0.060, -0.012), (0.046, -0.008), (0.046, 0.008), (0.060, 0.012), (0.060, 0.020), (0, 0.020)], STEEL, (x, 0, 2.845), (pi / 2, 0, 0), segs=20)
            cyl(0.014, 0.15, (x, 0, 2.822), RUST, (pi / 2, 0, 0), 10)
            slab((0.10, 0.010, 0.10), (x, -0.0565, 2.83), IRON, 0.003)
            slab((0.10, 0.010, 0.10), (x, 0.0565, 2.83), IRON, 0.003)
        pipe([(w / 2 - 0.15, -0.045, 0.95), (w / 2 - 0.15, -0.11, 0.98), (w / 2 - 0.15, -0.11, 1.32), (w / 2 - 0.15, -0.045, 1.35)], 0.013, STEEL, 0.03, 10, 4)
    slab((0.10, 0.14, 0.09), (0.18, -0.15, 0.045), CONC, 0.01)
    slab((0.10, 0.14, 0.09), (-2.18, -0.15, 0.045), CONC, 0.01)


def cellar_hatch():
    """Trapa inclinada de soterrani contra una paret; una fulla oberta."""
    def cheek(x0, x1):
        prof([(0, 0), (-1.30, 0), (-1.30, 0.17), (0, 0.62)], x0, x1, CONC, 0.012)
    cheek(-0.80, -0.62)
    cheek(0.62, 0.80)
    slab((1.26, 0.14, 0.165), (0, -1.23, 0.0825), CONC, 0.01)
    slab((1.26, 0.10, 0.60), (0, -0.052, 0.30), CONC, 0.01)
    slab((1.25, 1.10, 0.012), (0, -0.62, 0.008), DARK, 0.0)
    slab((1.24, 0.26, 0.09), (0, -1.03, 0.055), SAND, 0.012)
    a = math_tilt(0.45, 1.30)
    with group((0, -1.30, 0.17), (a, 0, 0)):
        ln = 1.375
        for s in (-1, 1):
            slab((0.10, ln, 0.045), (s * 0.70, ln / 2, 0.020), GREY, 0.006)

        def leaf(s, wood):
            for i in range(4):
                slab((0.152, ln - 0.03 - 0.02 * (i % 2), 0.032), (-s * (0.080 + 0.157 * i), ln / 2, 0.020), wood, 0.005)
            for yy in (0.22, 1.12):
                slab((0.60, 0.10, 0.028), (-s * 0.32, yy, -0.008), wood, 0.005)
                slab((0.44, 0.045, 0.007), (-s * 0.20, yy, 0.040), IRON, 0.002)
                for k in range(3):
                    turn([(0.012, 0), (0.007, 0.007), (0, 0.008)], IRON, (-s * (0.08 + 0.15 * k), yy, 0.043), segs=8)
                cyl(0.015, 0.10, (0, yy, 0.040), IRON, (pi / 2, 0, 0), 10)
        with group((-0.645, 0, 0.02)):
            leaf(-1, "MAT_RvWoodGreen")
            ring(0.05, 0.007, (0.52, 0.55, 0.045), IRON, a=18, b=6)
            slab((0.05, 0.03, 0.02), (0.52, 0.605, 0.043), IRON, 0.004)
        with group((0.645, 0, 0.02), (0, radians(112), 0)):
            leaf(1, "MAT_RvWoodGreen")
            ring(0.05, 0.007, (-0.52, 0.55, 0.045), IRON, a=18, b=6)
            slab((0.05, 0.03, 0.02), (-0.52, 0.605, 0.043), IRON, 0.004)


# --- Ferro i vidre -----------------------------------------------------------------

def iron_door():
    """Porta de ferro de portal: reixa amb raigs, vidre al darrere i planxa a sota."""
    w, h, paint = 1.04, 2.18, "MAT_RvPaintForest"
    frame(w + 0.14, h + 0.56, 0.062, -0.05, 0.05, paint, (0, (h + 0.56) / 2), 0, 0.006)
    slab((w + 0.02, 0.09, 0.055), (0, 0, h + 0.032), paint, 0.006)
    # Montant superior amb sol de raigs
    c = (0, h + 0.06)
    slab((w, 0.006, 0.42), (0, 0.022, h + 0.265), PANE, 0.0)
    for i in range(9):
        a = pi * (i + 0.5) / 9
        k = min(0.50 / max(abs(cos(a)), 1e-3), 0.43 / max(sin(a), 1e-3))
        rod((0.13 * cos(a), -0.012, c[1] + 0.13 * sin(a)), (k * cos(a), -0.012, c[1] + k * sin(a)), 0.014, paint)
    for r in (0.13, 0.075):
        strap(circle(0, c[1], r, 14, 0, pi), 0.026, 0.012, BRASS if r < 0.1 else paint, -0.010)
    slab((w + 0.10, 0.16, 0.022), (0, 0, 0.009), SAND, 0.004)
    with group((-w / 2 + 0.012, 0, 0.026), (0, 0, radians(24))):
        lw, lh = w - 0.024, h - 0.032
        with group((lw / 2, 0, 0)):
            frame(lw, lh, 0.075, -0.024, 0.024, paint, (0, lh / 2), 0, 0.005)
            iw = lw - 0.15
            slab((iw + 0.01, 0.044, 0.07), (0, 0, 0.86), paint, 0.004)
            slab((iw + 0.01, 0.008, 0.76), (0, 0.004, 0.45), paint, 0.0)
            for k in range(3):
                frame(iw - 0.08 - 0.16 * k, 0.70 - 0.16 * k, 0.018, -0.010 - 0.005 * k, 0.002, paint, (0, 0.45))
            slab((0.10, 0.018, 0.14), (0, -0.008, 0.45), BRASS, 0.006)
            slab((iw + 0.01, 0.006, lh - 0.96), (0, 0.016, 0.895 + (lh - 0.96) / 2), PANE, 0.0)
            z0, z1 = 0.885, lh - 0.07
            for i in range(1, 8):
                x = -iw / 2 + iw * i / 8
                rod((x, -0.006, z0), (x, -0.006, z1), 0.013, paint)
            for j, z in enumerate((1.12, 1.90)):
                rod((-iw / 2, -0.006, z), (iw / 2, -0.006, z), 0.010, paint, 0.020)
            for i in range(5):
                r = 0.05 + 0.055 * i
                strap([(r, 1.51), (0, 1.51 + r * 1.25), (-r, 1.51), (0, 1.51 - r * 1.25)], 0.012, 0.012, BRASS if i == 1 else paint, -0.014, True)
            x = lw / 2 - 0.036
            slab((0.050, 0.010, 0.30), (x, -0.026, 1.02), BRASS, 0.004)
            pipe([(x, -0.03, 0.92), (x, -0.075, 0.94), (x, -0.075, 1.10), (x, -0.03, 1.12)], 0.010, BRASS, 0.02, 10, 4)
            pipe([(x, 0.02, 1.03), (x, 0.07, 1.03), (x - 0.11, 0.07, 1.03)], 0.009, BRASS, 0.02, 10, 3)
        for z in (0.25, 1.05, 1.90):
            cyl(0.017, 0.12, (-0.004, -0.030, z), IRON, segs=12, bevel=0.003)


def shop_door():
    """Porta de botiga de fusta i vidre, tirador en diagonal i montant abatible."""
    w, h, wood = 1.02, 2.16, "MAT_FnWalnut"
    frame(w + 0.16, h + 0.55, 0.07, -0.055, 0.055, wood, (0, (h + 0.55) / 2), 0, 0.007)
    slab((w + 0.04, 0.10, 0.06), (0, 0, h + 0.035), wood, 0.008)
    slab((w + 0.04, 0.15, 0.024), (0, 0, 0.0145), BRASS, 0.004)
    with group((0, 0, h + 0.075), (radians(-20), 0, 0)):
        frame(w - 0.02, 0.385, 0.045, -0.018, 0.018, wood, (0, 0.195), 0, 0.004)
        slab((w - 0.09, 0.006, 0.31), (0, 0, 0.195), PANE, 0.0)
        ring(0.022, 0.004, (0, -0.030, 0.36), BRASS, (pi / 2, 0, 0), 14, 6)
    with group((w / 2 - 0.010, 0, 0.028), (0, 0, radians(-35))):
        lw, lh = w - 0.02, h - 0.03
        with group((-lw / 2, 0, 0)):
            frame(lw, lh, 0.105, -0.022, 0.022, wood, (0, lh / 2), 0, 0.007)
            iw = lw - 0.21
            slab((iw + 0.01, 0.042, 0.26), (0, 0, 0.225), wood, 0.006)
            slab((iw + 0.12, 0.006, 0.20), (0, -0.0235, 0.20), BRASS, 0.002)
            slab((iw + 0.012, 0.007, lh - 0.45), (0, 0, 0.352 + (lh - 0.45) / 2), PANE, 0.0)
            pipe([(-iw / 2 - 0.05, -0.018, 0.82), (-iw / 2 - 0.05, -0.075, 0.82), (iw / 2 + 0.05, -0.075, 1.20), (iw / 2 + 0.05, -0.018, 1.20)], 0.015, BRASS, 0.03, 12, 4)
            for x, z in ((-iw / 2 - 0.05, 0.82), (iw / 2 + 0.05, 1.20)):
                turn([(0.036, 0), (0.034, 0.006), (0.020, 0.012), (0, 0.013)], BRASS, (x, -0.021, z), (pi / 2, 0, 0), segs=16)
            for k in range(3):
                strap(circle(-iw / 2, 1.97, 0.10 + 0.05 * k, 10, -pi / 2, 0), 0.016, 0.008, BRASS, 0.0)
            slab((0.17, 0.004, 0.09), (0.05, 0.010, 1.55), "MAT_FnPaper", 0.0)
            wires([[(-0.03, 0.010, 1.59), (0.05, 0.007, 1.70), (0.13, 0.010, 1.59)]], 0.0015, IRON)
        for z in (0.25, 1.05, 1.88):
            cyl(0.014, 0.11, (0.006, -0.026, z), BRASS, segs=12, bevel=0.003)
    pipe([(w / 2 - 0.08, 0.04, h - 0.03), (w / 2 - 0.10, 0.17, h - 0.03), (w / 2 - 0.36, 0.24, h - 0.04)], 0.009, IRON, 0.02, 8, 3)
    slab((0.20, 0.05, 0.06), (w / 2 - 0.12, 0.065, h + 0.03), IRON, 0.008)


def _arc_wall(r0, r1, a0, a1, z0, z1, mat, n=10):
    pts = [(r1 * cos(a0 + (a1 - a0) * i / n), r1 * sin(a0 + (a1 - a0) * i / n)) for i in range(n + 1)]
    pts += [(r0 * cos(a1 + (a0 - a1) * i / n), r0 * sin(a1 + (a0 - a1) * i / n)) for i in range(n + 1)]
    return plan(pts, z0, z1, mat)


def revolving_door():
    """Porta giratòria déco amb les quatre ales plegades al mig: 1,1 m de pas per banda."""
    R, H, blk = 1.40, 2.30, "MAT_FnLacquer"
    turn([(0, 0), (R + 0.06, 0), (R + 0.06, 0.012), (R + 0.03, 0.020), (0, 0.020)], "MAT_FnTerrazzo", segs=48)
    ring(R - 0.16, 0.012, (0, 0, 0.016), BRASS, a=48, b=6)
    ring(0.45, 0.010, (0, 0, 0.016), BRASS, a=36, b=6)
    half = radians(55)
    for s in (0, pi):
        a0, a1 = s - (pi / 2 - half), s + (pi / 2 - half)
        _arc_wall(R - 0.03, R + 0.03, a0, a1, 0.018, 0.30, blk)
        _arc_wall(R - 0.036, R + 0.036, a0 + 0.02, a1 - 0.02, 0.13, 0.155, BRASS)
        _arc_wall(R - 0.006, R + 0.006, a0, a1, 0.29, H + 0.01, PANE, 12)
        _arc_wall(R - 0.022, R + 0.022, a0, a1, 1.10, 1.135, BRASS)
        for i in range(4):
            a = a0 + (a1 - a0) * i / 3
            q = (R * cos(a), R * sin(a))
            if i in (0, 3):
                cyl(0.052, H - 0.01, (q[0], q[1], H / 2 + 0.012), blk, segs=16)
                for z in (0.10, 0.16, 2.12, 2.18):
                    ring(0.052, 0.007, (q[0], q[1], z), BRASS, a=16, b=6)
            else:
                cyl(0.016, H - 0.30, (q[0], q[1], 0.284 + (H - 0.30) / 2), BRASS, segs=10)
    # Tambor esglaonat amb fris de llautó
    turn([(0, H), (R + 0.07, H), (R + 0.07, H + 0.10), (R + 0.12, H + 0.10), (R + 0.12, H + 0.34), (R + 0.04, H + 0.34), (R + 0.04, H + 0.42), (R - 0.10, H + 0.42), (R - 0.10, H + 0.49), (0, H + 0.51)], blk, segs=48, angle=30)
    for z in (H + 0.135, H + 0.305):
        ring(R + 0.12, 0.009, (0, 0, z), BRASS, a=48, b=6)
    for k in range(40):
        a = tau * k / 40
        with group((0, 0, 0), (0, 0, a)):
            slab((0.018, 0.045, 0.125), (R + 0.122, 0, H + 0.22), BRASS, 0.004)
    turn([(0, -0.03), (0.09, -0.028), (0.20, -0.015), (0.22, 0.004), (0, 0.004)], BRASS, (0, 0, H - 0.001), segs=28)
    cyl(0.040, H - 0.02, (0, 0, H / 2 + 0.012), BRASS, segs=20)
    for a in (pi / 2 - 0.085, pi / 2 + 0.085, -pi / 2 - 0.085, -pi / 2 + 0.085):
        with group((0, 0, 0.045), (0, 0, a)):
            lw = R - 0.10
            with group((lw / 2 + 0.03, 0, 0)):
                frame(lw - 0.03, H - 0.09, 0.075, -0.018, 0.018, "MAT_RvMahogany", (0, (H - 0.09) / 2), 0, 0.005)
                slab((lw - 0.17, 0.034, 0.22), (0, 0, 0.18), "MAT_RvMahogany", 0.004)
                slab((lw - 0.165, 0.006, H - 0.52), (0, 0, 0.285 + (H - 0.52) / 2), PANE, 0.0)
                sd = -1 if (a % pi) < pi / 2 else 1
                pipe([(-lw * 0.34, sd * 0.012, 1.02), (-lw * 0.34, sd * 0.055, 1.02), (lw * 0.36, sd * 0.055, 1.02), (lw * 0.36, sd * 0.012, 1.02)], 0.011, BRASS, 0.02, 8, 3)
                slab((0.014, 0.012, H - 0.12), (lw / 2 - 0.013, 0, (H - 0.09) / 2), "MAT_FnRubber", 0.0)


# --- Cambra cuirassada i vaixell -----------------------------------------------------

def vault_door():
    """Porta rodona oberta: marc d'acer, tap esglaonat, passadors, volant i frontissa."""
    R, cz = 1.25, 1.36
    round_hole(-1.72, 1.72, 0.0, 2.86, 0, cz, R + 0.10, 0.0, 0.34, "MAT_FnSafeGreen", 56, 0.012)
    ang = [tau * i / 56 for i in range(56)]
    for r0, r1, y0, y1, m in ((R + 0.02, R + 0.098, -0.07, 0.004, STEEL), (R + 0.03, R + 0.104, -0.045, 0.12, "MAT_FnChrome"), (R, R + 0.104, 0.115, 0.36, STEEL)):
        ringed([[(r1 * cos(a), r1 * sin(a)) for a in ang], [(r0 * cos(a), r0 * sin(a)) for a in ang]], y0, y1, m, (0, cz), 0.006)
    for i in range(24):
        a = tau * (i + 0.5) / 24
        if cz + (R + 0.17) * sin(a) > 0.07:
            turn([(0.030, 0), (0.030, 0.012), (0.020, 0.022), (0, 0.024)], BRASS, ((R + 0.17) * cos(a), 0.001, cz + (R + 0.17) * sin(a)), (pi / 2, 0, 0), segs=10)
    # Passera plana per entrar-hi
    slab((1.10, 0.72, 0.035), (0, 0.06, 0.262), "MAT_FnSafeGreen", 0.006)
    for x in (-0.45, 0, 0.45):
        slab((0.06, 0.66, 0.24), (x, 0.06, 0.125), IRON, 0.004)
    for i in range(6):
        slab((1.00, 0.035, 0.012), (0, -0.20 + 0.105 * i, 0.282), BRASS, 0.003)
    # Frontissa
    hx, hy = -1.56, -0.20
    for z in (cz - 0.62, cz + 0.62):
        box((0.20, 0.26, 0.24), (hx, -0.10, z), STEEL, 0.02)
        cyl(0.095, 0.30, (hx, hy, z), CAST, segs=20, bevel=0.012)
    cyl(0.050, 1.74, (hx, hy, cz), "MAT_FnChrome", segs=16)
    with group((hx, hy, cz), (0, 0, radians(-104))):
        # Tancada, el centre de la porta queda a (-hx, -hy) de la frontissa
        cx, cy = -hx, 0.10
        def disc(profile, mat, y, segs=56):
            turn(profile, mat, (cx, y, 0), (pi / 2, 0, 0), segs=segs, angle=30)
        disc([(0, 0), (R + 0.06, 0), (R + 0.09, 0.03), (R + 0.09, 0.10), (R + 0.05, 0.14), (0, 0.14)], STEEL, cy)
        disc([(0, 0), (R - 0.12, 0), (R - 0.12, 0.10), (R - 0.02, 0.10), (R - 0.02, 0.24), (0, 0.24)], STEEL, cy + 0.235)
        disc([(0, 0), (0.90, 0), (0.90, 0.025), (0, 0.025)], "MAT_FnSafeGreen", cy + 0.255)
        disc([(0.96, 0), (1.04, 0), (1.04, 0.018), (0.96, 0.018)], BRASS, cy + 0.248)
        disc([(0, 0), (0.98, 0), (0.96, 0.035), (0, 0.045)], "MAT_FnSafeGreen", cy - 0.138)
        disc([(1.10, 0), (1.17, 0), (1.17, 0.014), (1.10, 0.014)], BRASS, cy - 0.137)
        for i in range(16):
            a = tau * (i + 0.5) / 16
            with group((cx, cy + 0.175, 0), (0, -a, 0)):
                cyl(0.048, 0.26, (R - 0.06, 0, 0), "MAT_FnChrome", (0, pi / 2, 0), 14, 0.008)
                rod((0.28, 0.092, 0), (R - 0.18, 0.092, 0), 0.040, BRASS, 0.022)
        disc([(0, 0), (0.30, 0), (0.30, 0.05), (0.22, 0.07), (0, 0.07)], STEEL, cy + 0.31, 32)
        # Volant de cinc braços i pany de combinació
        y = cy - 0.20
        disc([(0, 0), (0.10, 0), (0.085, 0.09), (0.05, 0.14), (0, 0.15)], BRASS, y + 0.03, 20)
        ring(0.30, 0.020, (cx, y - 0.075, 0), "MAT_FnChrome", (pi / 2, 0, 0), 36, 10)
        for i in range(5):
            a = tau * i / 5 + 0.3
            pipe([(cx + 0.05 * cos(a), y - 0.07, 0.05 * sin(a)), (cx + 0.40 * cos(a), y - 0.075, 0.40 * sin(a))], 0.014, "MAT_FnChrome", 0, 10, 1)
            ball(0.026, (cx + 0.40 * cos(a), y - 0.075, 0.40 * sin(a)), BRASS, segs=10)
        for x, z, r in ((cx - 0.52, 0.30, 0.075), (cx + 0.52, 0.30, 0.075)):
            turn([(0, 0), (r, 0), (r, 0.02), (r * 0.8, 0.03), (r * 0.45, 0.032), (r * 0.42, 0.075), (0, 0.08)], BRASS, (x, cy - 0.178, z), (pi / 2, 0, 0), segs=24)
        for z in (-0.62, 0.62):
            prof([(-0.055, z - 0.09), (0.055, z - 0.07), (0.055, z + 0.07), (-0.055, z + 0.09)], 0.0, cx - 0.55, STEEL, 0.012)
            cyl(0.075, 0.055, (cx - 0.62, -0.058, z), CAST, (pi / 2, 0, 0), 18, 0.008)


def ship_door():
    """Porta estanca de cantons rodons amb volant i vuit trinquets; mig oberta."""
    w, h, paint = 1.06, 2.16, "MAT_RvPaintWhite"
    ringed([[(x, z + 0.105) for x, z in _rr(w / 2 + 0.30, h / 2 + 0.205, 0.30, 6)], _rr(w / 2 + 0.008, h / 2 + 0.018, 0.26, 6)], -0.004, 0.05, "MAT_RvPaintCream", (0, h / 2 + 0.10))
    frame(w + 0.05, h + 0.05, 0.022, -0.09, 0.10, paint, (0, h / 2 + 0.10), 0.27, 0.003, 6)
    slab((w + 0.60, 0.05, 0.12), (0, 0.027, 0.062), "MAT_RvPaintCream", 0.004)
    for i in range(12):
        for s in (-1, 1):
            turn([(0.014, 0), (0.011, 0.007), (0, 0.010)], "MAT_RvPaintCream", (s * (w / 2 + 0.235), 0.001, 0.28 + i * 0.175), (pi / 2, 0, 0), segs=8)
    with group((-w / 2 - 0.075, -0.115, 0.10), (0, 0, radians(-58))):
        c = (w / 2 + 0.075, h / 2)
        lw, lh = w + 0.10, h + 0.10
        frame(lw, lh, 0.05, -0.055, 0.015, paint, c, 0.29, 0.004, 6)
        frame(lw - 0.104, lh - 0.104, 0.030, -0.012, 0.022, "MAT_FnRubber", c, 0.24, 0, 6)
        pts = [(c[0] + x, c[1] + z) for x, z in _rr(lw / 2 - 0.02, lh / 2 - 0.02, 0.27, 6)]
        poly(pts, -0.045, -0.030, paint)
        for z in (0.60, 1.64):
            slab((lw - 0.13, 0.040, 0.05), (c[0], -0.052, z), paint, 0.005)
        turn([(0.13, 0), (0.17, 0), (0.17, 0.035), (0.15, 0.045), (0.13, 0.035)], BRASS, (c[0], -0.043, 1.88), (pi / 2, 0, 0), segs=28)
        turn([(0, 0), (0.135, 0), (0.135, 0.018), (0, 0.022)], "MAT_RvGlassSmoke", (c[0], -0.043, 1.88), (pi / 2, 0, 0), segs=28)
        for i in range(6):
            a = tau * i / 6
            screw(c[0] + 0.15 * cos(a), -0.084, 1.88 + 0.15 * sin(a), IRON, 0.011)
        # Volant central i bieles fins als trinquets
        turn([(0.075, 0), (0.07, 0.03), (0.03, 0.05), (0.022, 0.11), (0, 0.115)], IRON, (c[0], -0.044, c[1]), (pi / 2, 0, 0), segs=16)
        ring(0.17, 0.013, (c[0], -0.150, c[1]), "MAT_RvPaintMaroon", (pi / 2, 0, 0), 28, 8)
        for i in range(4):
            a = tau * i / 4 + 0.4
            rod((c[0], -0.145, c[1]), (c[0] + 0.165 * cos(a), -0.150, c[1] + 0.165 * sin(a)), 0.022, "MAT_RvPaintMaroon", 0.012)
        for s in (-1, 1):
            for z in (0.36, 0.86, 1.32, 1.80):
                x = c[0] + s * (lw / 2 - 0.045)
                turn([(0.030, 0), (0.030, 0.025), (0.016, 0.035), (0.016, 0.05), (0, 0.052)], IRON, (x, -0.053, z), (pi / 2, 0, 0), segs=12)
                rod((x, -0.095, z), (x - s * 0.02, -0.095, z + 0.16), 0.028, IRON, 0.014)
                rod((x, 0.024, z - 0.01), (x + s * 0.075, 0.024, z), 0.030, IRON, 0.014)
        for z in (0.45, 1.72):
            slab((0.16, 0.020, 0.10), (0.07, -0.062, z), paint, 0.005)
            cyl(0.024, 0.16, (0, -0.012, z), IRON, segs=14, bevel=0.004)
    for z in (0.55, 1.82):
        for dz in (-0.105, 0.105):
            slab((0.07, 0.13, 0.036), (-w / 2 - 0.075, -0.065, z + dz), paint, 0.005)
    pipe([(w / 2 + 0.16, -0.005, 1.0), (w / 2 + 0.16, -0.07, 1.03), (w / 2 + 0.16, -0.07, 1.42), (w / 2 + 0.16, -0.005, 1.45)], 0.014, paint, 0.03, 10, 4)


def _rr(a, b, r, steps):
    out = []
    for k, (sx, sz) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        for i in range(steps + 1):
            t = pi / 2 * (k + i / steps)
            out.append((sx * (a - r) + r * cos(t), sz * (b - r) + r * sin(t)))
    return out


T, W = "terra", "paret"
ASSETS = {
    "RV_GarageShutter": (garage_shutter, "Persiana metàl·lica de garatge tancada, 2,6 x 2,4 m de buit; va contra la paret, base a z = 0", W, ["garatge", "botiga", "carrer", "porta"]),
    "RV_GarageShutterHalf": (lambda: garage_shutter(1.32, 0.16), "Persiana metàl·lica de garatge encallada a mitja alçada, 2,6 m; base a z = 0", W, ["garatge", "botiga", "carrer", "porta"]),
    "RV_CoachDoors": (coach_doors, "Portalada de cotxeres amb carreus i portella oberta (1,0 x 2,1 m de pas); fa 3,6 m d'ample", T, ["camp", "ranxo", "casa", "cotxeres", "porta"]),
    "RV_StableDoor": (stable_door, "Porta d'estable partida, amb mitja fulla de dalt oberta; buit d'1,1 x 2,2 m", T, ["ranxo", "estable", "camp", "porta"]),
    "RV_IronGrilleDoor": (iron_door, "Porta de ferro de portal amb reixa, vidre i montant de raigs, entreoberta 24°; marc d'1,04 x 2,2 m amb travesser de 7 cm a baix", T, ["portal", "carrer", "art déco", "porta"]),
    "RV_ShopGlassDoor": (shop_door, "Porta de botiga de fusta i vidre, oberta 35°; marc d'1,0 x 2,16 m amb travesser de 7 cm a baix", T, ["botiga", "carrer", "bar", "porta"]),
    "RV_RevolvingDoor": (revolving_door, "Porta giratòria déco amb les ales plegades: 1,1 m de pas per banda en direcció Y", T, ["hotel", "teatre", "banc", "art déco", "porta"]),
    "RV_VaultDoor": (vault_door, "Porta blindada rodona de cambra cuirassada, oberta; passera d'1,1 m i 2,2 m d'alçada lliure", T, ["banc", "búnker", "art déco", "porta"]),
    "RV_ShipDoor": (ship_door, "Porta estanca de vaixell amb volant, oberta; buit d'1,06 x 2,16 m amb graó de 10 cm", T, ["vaixell", "búnker", "submarí", "porta"]),
    "RV_WarehouseSlidingDoor": (warehouse_door, "Porta corredissa de magatzem penjada del carril (4,5 m), oberta cap a -X; base a z = 0", W, ["fàbrica", "magatzem", "port", "porta"]),
    "RV_CellarHatch": (cellar_hatch, "Trapa inclinada de soterrani amb una fulla oberta; el darrere (y = 0) va contra la paret", T, ["casa", "ranxo", "soterrani", "porta"]),
}
