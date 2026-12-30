"""Mobiliari de carrer (3): peces grans i monumentals."""
import random
from math import cos, pi, radians, sin, tau

import bpy
import mansion_builder_lib as L
from furn_deco import fan, reeded, slab
from furn_figures import body, carve, drape
from furn_lib import P, add, ball, box, cushion, cyl, group, picture, pipe, ring, sheet, turn
from mathutils import Vector
from res_carrer_lib import (BRASS, CONC, CREAM, FOREST, GALV, GREYWOOD, IRON, RED, RUST, SHADOW, STEEL, STONE, WHITE, bolts, chain, debris,
                            disc, hoop, plate, rod, scroll, shard, shell, stripes, tube, tuft)

FAMILY = "carrer"
BRONZE, LIME = "MAT_FnBronzeDark", "MAT_FnLimestone"
GREEN = ("MAT_RvLeafOlive", "MAT_RvLeafGreen", "MAT_FnLeafDry")


def bandstand():
    """Templet de música octogonal: basament de pedra, columnes de fosa, barana i cúpula de zinc."""
    n, off = 8, pi / 8

    def poly(r, z0, z1, mat, bev=0.02):
        return add(L.prism_xy([(r * cos(off + tau * i / n), r * sin(off + tau * i / n)) for i in range(n)], z0, z1, mat_name=mat, bevel=bev))
    poly(2.95, 0, 0.14, STONE)
    poly(2.78, 0.13, 0.76, STONE)
    poly(2.90, 0.755, 0.86, STONE)
    poly(2.62, 0.85, 0.875, GREYWOOD, 0.004)
    for i in range(n):
        a = tau * i / n
        with group((0, 0, 0), (0, 0, a)):
            if i != 6:
                box((0.03, 1.70, 0.36), (2.78 * cos(pi / 8), 0, 0.44), LIME, 0.010)
    for i in range(4):
        box((1.70 - 0.0 * i, 0.30, 0.205), (0, -2.76 - 0.28 * (3 - i) + 0.02, 0.105 + 0.205 * i), STONE, 0.014) if i < 3 else None
        if i < 3:
            box((1.694, 0.30 + 0.28 * (2 - i), 0.202), (0, -2.90 - 0.14 * (2 - i), 0.101 + 0.205 * i), STONE, 0.010)
    R = 2.60
    posts = [Vector((R * cos(off + tau * i / n), R * sin(off + tau * i / n), 0)) for i in range(n)]
    for q in posts:
        turn([(0, 0.857), (0.105, 0.857), (0.105, 0.93), (0.080, 0.97), (0.085, 1.00), (0.062, 1.05), (0.060, 1.85), (0.072, 1.88), (0.072, 1.91), (0.052, 1.94), (0.044, 3.30), (0.060, 3.32), (0.060, 3.35), (0.052, 3.37), (0.085, 3.50), (0.095, 3.52), (0, 3.54)], FOREST, q, segs=8)
    for i in range(n):
        p, q = posts[i], posts[(i + 1) % n]
        d = (q - p).normalized()
        yaw = pi + (Vector((d.y, -d.x, 0))).to_2d().angle_signed(Vector((0, -1))) if False else None
        mid = (p + q) / 2
        import math
        rot = math.atan2(d.y, d.x)
        w = (q - p).length - 0.10
        with group((mid.x, mid.y, 0), (0, 0, rot)):
            box((w + 0.06, 0.07, 0.16), (0, 0, 3.545), FOREST, 0.012)
            for s in (-1, 1):
                scroll(s * (w / 2 - 0.20), 3.30, 0.155, 0.03, pi / 2 if s < 0 else pi / 2, 1.3 * s, FOREST, 0.011, n=10, segs=4)
                tube([(s * (w / 2), 0, 2.98), (s * (w / 2 - 0.10), 0, 3.16), (s * (w / 2 - 0.42), 0, 3.40), (s * (w / 2 - 0.70), 0, 3.47)], 0.012, FOREST, 3, 5)
            if i != 5:
                for z, r in ((1.76, 0.022), (1.60, 0.010), (0.98, 0.012)):
                    rod((-w / 2 - 0.01, 0, z), (w / 2 + 0.01, 0, z), r, FOREST, 8)
                m = 12
                for k in range(1, m):
                    x = -w / 2 + w * k / m
                    if (i, k) not in ((1, 4), (1, 5)):
                        rod((x, 0, 0.98), (x, 0, 1.60), 0.008, FOREST, 5)
                for k in range(0, m, 2):
                    ring(w / m / 2 - 0.012, 0.006, (-w / 2 + w * (k + 0.5) / m, 0, 1.68), BRASS, (pi / 2, 0, 0), 9, 4)
    # Cornisa i coberta de vuit aigües corbes
    poly(2.86, 3.615, 3.70, FOREST, 0.015)

    def curve(v):
        r = 2.98 * (1 - v) + 0.30 * v + 0.30 * sin(pi * v) * (1 - v)
        return r, 3.69 + 1.15 * v ** 1.25
    from pilot_car import loft
    rings = []
    for j in range(9):
        r, z = curve(j / 8)
        rings.append([Vector((r * cos(off + tau * i / n), r * sin(off + tau * i / n), z)) for i in range(n)])
    o = loft(rings, "Coberta", "MAT_FnZinc")
    L._shade(o, 25.0)
    add(o)
    for i in range(n):
        a = off + tau * i / n
        tube([(curve(j / 8)[0] * cos(a), curve(j / 8)[0] * sin(a), curve(j / 8)[1] + 0.004) for j in range(9)], 0.022, FOREST, 1, 6)
        with group((2.985 * cos(a), 2.985 * sin(a), 3.70), (0, 0, a)):
            tube([(-0.03, 0, 0), (0.05, 0, 0.02), (0.09, 0, 0.10), (0.04, 0, 0.15)], 0.016, BRASS, 3, 6, 0.007)
    turn([(0, 4.80), (0.34, 4.80), (0.36, 4.85), (0.26, 4.90), (0.24, 5.14), (0.32, 5.17), (0.32, 5.20), (0.18, 5.32), (0.05, 5.40), (0.035, 5.46), (0.075, 5.52), (0.07, 5.60), (0.02, 5.66), (0.010, 5.95), (0, 5.96)], FOREST, segs=16)
    turn([(0, 0), (0.10, 0), (0.17, -0.10), (0.20, -0.20), (0.15, -0.27), (0, -0.30)], "MAT_RvGlassMilk", (0, 0, 3.50), segs=20)
    rod((0, 0, 3.49), (0, 0, 4.4), 0.012, BRASS, 6)


def street_clock():
    """Rellotge de carrer de dues esferes sobre columna de fosa estriada."""
    slab(0.62, 0.62, 0, 0.10, STONE, 0.04, 0.014)
    slab(0.46, 0.46, 0.095, 0.62, IRON, 0.05, 0.012)
    slab(0.53, 0.53, 0.615, 0.66, IRON, 0.05, 0.012)
    for k in range(4):
        with group((0, 0, 0.36), (0, 0, pi / 2 * k)):
            box((0.30, 0.012, 0.38), (0, -0.231, 0), IRON, 0.005)
            fan(0, -0.12, 0.20, -0.240, BRASS, 9, 0.006)
    turn([(0, 0.65), (0.20, 0.65), (0.20, 0.69), (0.15, 0.74), (0.125, 0.78), (0.10, 0.82), (0.10, 0.86)], IRON, segs=24)
    reeded(0.070, 0.85, 2.72, 12, IRON)
    ring(0.088, 0.012, (0, 0, 1.55), BRASS, a=24, b=6)
    turn([(0.07, 2.70), (0.10, 2.72), (0.10, 2.76), (0.075, 2.80), (0.095, 2.90), (0.16, 2.98), (0.16, 3.02), (0, 3.02)], IRON, segs=24)
    for s in (-1, 1):
        scroll(s * 0.20, 2.94, 0.12, 0.02, -pi / 2, 1.4 * s, IRON, 0.013)
        tube([(s * 0.09, 0, 2.56), (s * 0.12, 0, 2.70), (s * 0.20, 0, 2.82)], 0.012, IRON, 3, 6)
    c = 3.36
    turn([(0, -0.14), (0.33, -0.14), (0.36, -0.13), (0.37, -0.11), (0.35, -0.09), (0.35, 0.09), (0.37, 0.11), (0.36, 0.13), (0.33, 0.14), (0, 0.14)], IRON, (0, 0, c), (pi / 2, 0, 0), 40)
    for s in (0, 1):
        with group((0, 0, c), (0, 0, pi * s)):
            disc(0.315, (0, -0.1425, 0), "MAT_RvTex_carrer_esfera")
            hoop([(0.312, 0), (0.340, 0), (0.336, 0.022), (0.320, 0.026), (0.312, 0.010)], BRASS, (0, -0.139, 0), (pi / 2, 0, 0), 40)
            for a, l, w in ((radians(-138), 0.17, 0.020), (radians(-222), 0.25, 0.013)):
                with group((0, -0.150 - (0.004 if l > 0.2 else 0), 0), (0, -a, 0)):
                    plate([(-w * 0.5, -0.05), (w * 0.5, -0.05), (w, l * 0.62), (0, l), (-w, l * 0.62)], 0.0025, 0, "MAT_FnBlack")
            turn([(0, 0), (0.016, 0), (0.012, 0.012), (0, 0.014)], BRASS, (0, -0.146, 0), (pi / 2, 0, 0), 14)
    box((0.26, 0.20, 0.07), (0, 0, c + 0.375), IRON, 0.012)
    fan(0, c + 0.40, 0.21, 0.0, BRASS, 9, 0.030)
    turn([(0, 0), (0.05, 0), (0.03, 0.03), (0.045, 0.06), (0.02, 0.10), (0, 0.16)], IRON, (0, 0, c + 0.60), segs=14)


def bike_rack():
    """Aparcament de bicicletes amb una bici oblidada, sense roda del davant."""
    for s in (-1, 1):
        pipe([(-1.10, s * 0.24, 0.025), (1.10, s * 0.24, 0.025)], 0.020, GALV, 0, 10, 1)
    for i in range(5):
        x = -0.92 + 0.46 * i
        for k in (-0.035, 0.035):
            lean = 0.05 if i == 1 else 0
            pipe([(x + k, -0.24, 0.03), (x + k + lean, -0.22, 0.42), (x + k + lean, 0.10, 0.42), (x + k, 0.24, 0.03)], 0.009, GALV, 0.13, 8, 5)
    for s in (-1, 1):
        for y in (-0.24, 0.24):
            box((0.09, 0.09, 0.008), (s * 1.06, y, 0.005), RUST, 0.002)
    # Bicicleta amb la roda del darrere al suport del mig
    F = "MAT_RvPaintNavy"
    # Sense roda del davant, la forquilla toca a terra
    with group((0.0, 0.06, 0.335), (radians(-17), radians(5), 0)), group((0, 0.02, -0.335)):
        ax, r = Vector((0, -0.02, 0.335)), 0.315
        ring(r, 0.017, ax, "MAT_FnRubber", (0, pi / 2, 0), 36, 7)
        ring(r - 0.020, 0.009, ax, STEEL, (0, pi / 2, 0), 36, 5)
        cyl(0.020, 0.075, ax, STEEL, (0, pi / 2, 0), 12)
        for i in range(14):
            a = tau * i / 14
            rod(ax + Vector((0.018 * (-1) ** i, 0, 0)), ax + Vector((0, (r - 0.02) * cos(a), (r - 0.02) * sin(a))), 0.0014, STEEL, 3)
        bb, seat, head, headb = Vector((0, 0.42, 0.285)), Vector((0, 0.27, 0.76)), Vector((0, 0.90, 0.84)), Vector((0, 0.94, 0.70))
        for a, b, q in ((bb, seat, 0.015), (seat, head, 0.014), (bb, headb, 0.017), (head + Vector((0, -0.012, 0.045)), headb + Vector((0, 0.010, -0.04)), 0.020)):
            rod(a, b, q, F, 10)
        for s in (-1, 1):
            rod(bb + Vector((s * 0.018, -0.02, 0)), ax + Vector((s * 0.045, 0, 0)), 0.009, F, 7)
            rod(seat + Vector((s * 0.014, 0, -0.02)), ax + Vector((s * 0.045, 0, 0)), 0.008, F, 7)
            tube([headb + Vector((s * 0.018, 0.01, -0.04)), headb + Vector((s * 0.050, 0.03, -0.11)), headb + Vector((s * 0.050, 0.09, -0.30)), headb + Vector((s * 0.050, 0.15, -0.36))], 0.010, F, 3, 7, 0.007)
        rod(seat, seat + Vector((0, -0.035, 0.115)), 0.012, STEEL, 8)
        turn([(0, 0), (0.085, 0), (0.088, 0.003), (0.085, 0.006), (0, 0.006)], STEEL, bb + Vector((0.040, 0, 0)), (0, pi / 2, 0), 24)
        for s in (-1, 1):
            rod(bb + Vector((s * 0.052, 0, 0)), bb + Vector((s * 0.060, s * 0.09, -s * 0.13)), 0.008, STEEL, 6)
            box((0.085, 0.060, 0.020), bb + Vector((s * 0.105, s * 0.09, -s * 0.13)), "MAT_FnRubber", 0.006)
        rod(bb + Vector((0, 0, 0)) + Vector((-0.06, 0, 0)), bb + Vector((0.055, 0, 0)), 0.014, STEEL, 8)
        rod(ax + Vector((0.046, 0, 0.028)), bb + Vector((0.046, 0, 0.082)), 0.004, RUST, 4)
        rod(ax + Vector((0.046, 0, -0.028)), bb + Vector((0.046, 0, -0.082)), 0.004, RUST, 4)
        # Selló
        st = seat + Vector((0, -0.045, 0.135))
        sheet(lambda u, v: Vector((st.x + (u - 0.5) * (0.155 * (1 - v) ** 1.6 + 0.045) , st.y - 0.12 + 0.27 * v, st.z - 0.030 * (2 * u - 1) ** 2 * (1.2 - v) + 0.012 * cos(v * 5))), 6, 8, 0.014, "MAT_FnLeather")
        for s in (-1, 1):
            ring(0.016, 0.004, st + Vector((s * 0.040, -0.07, -0.040)), STEEL, a=10, b=5)
        rod(st + Vector((0, 0.05, -0.02)), st + Vector((0, -0.09, -0.028)), 0.012, STEEL, 6)
        h = head + Vector((0, -0.020, 0.075))
        rod(head, h, 0.011, STEEL, 8)
        tube([h + Vector((-0.27, -0.17, 0.02)), h + Vector((-0.23, -0.02, 0.035)), h + Vector((-0.08, 0.03, 0.01)), h, h + Vector((0.08, 0.03, 0.01)), h + Vector((0.23, -0.02, 0.035)), h + Vector((0.27, -0.17, 0.02))], 0.010, STEEL, 4, 8)
        for s in (-1, 1):
            rod(h + Vector((s * 0.262, -0.09, 0.028)), h + Vector((s * 0.272, -0.19, 0.018)), 0.015, "MAT_FnRubber", 10)
        fender = [ax + Vector((0, (r + 0.035) * cos(a), (r + 0.035) * sin(a))) for a in (radians(25 + 15 * i) for i in range(11))]
        sheet(lambda u, v: fender[min(10, int(round(v * 10)))] + Vector(((u - 0.5) * 0.050, 0, -0.012 * (2 * u - 1) ** 2)), 3, 10, 0.002, F)
        rod(fender[6], ax + Vector((0.040, 0, 0)), 0.003, STEEL, 5)
        rod(fender[6], ax + Vector((-0.040, 0, 0)), 0.003, STEEL, 5)


def guard_hut():
    """Garita de vigilant de fusta, amb teulada a quatre aigües, finestra i tamboret."""
    w, d, h = 1.24, 1.24, 2.18
    slab(w + 0.16, d + 0.16, 0, 0.10, CONC, 0.03, 0.012)
    W, T = "MAT_RvWoodGreen", CREAM
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.085, 0.085, h), (sx * (w / 2 - 0.0425), sy * (d / 2 - 0.0425), 0.09 + h / 2), "MAT_RvWoodWhite", 0.006)

    def boards(width, z0, z1):
        n = max(1, int(round(width / 0.118)))
        for i in range(n):
            box((width / n - 0.004, 0.024, z1 - z0), (-width / 2 + width * (i + 0.5) / n, 0, (z0 + z1) / 2), W, 0.004, segs=1)
    side = w - 0.17
    top = 0.09 + h
    for k, a in enumerate((pi / 2, pi, -pi / 2)):
        with group((0, 0, 0), (0, 0, a)):
            with group((0, -(d / 2 - 0.045), 0)):
                boards(side, 0.095, 1.14)
                boards(side, 1.96, top - 0.004)
                for z in (1.155, 1.945):
                    box((side + 0.004, 0.060, 0.050), (0, -0.004, z), "MAT_RvWoodWhite", 0.006)
                box((0.030, 0.034, 0.76), (0, 0, 1.55), "MAT_RvWoodWhite", 0.004)
                if k != 1:
                    box((side, 0.005, 0.77), (0, 0.002, 1.55), "MAT_FnGlassDirty", 0.0)
                else:
                    box((side / 2, 0.005, 0.77), (-side / 4, 0.002, 1.55), "MAT_FnGlassDirty", 0.0)
                    shard([(0.02, 0.002, 1.18), (side / 2, 0.002, 1.18), (side / 2, 0.002, 1.50), (0.30, 0.002, 1.30)])
    with group((0, -(d / 2 - 0.045), 0)):
        boards(side, 2.02, top - 0.004)
        box((side + 0.004, 0.060, 0.050), (0, -0.004, 2.005), "MAT_RvWoodWhite", 0.006)
    # Mitja porta oberta
    with group((-side / 2 + 0.01, -(d / 2 - 0.045), 0), (0, 0, -1.9)):
        with group((side / 2 - 0.01, 0, 0)):
            boards(side - 0.03, 0.13, 1.05)
            for z in (0.26, 0.92):
                box((side - 0.05, 0.022, 0.09), (0, 0.022, z), "MAT_RvWoodWhite", 0.004)
        for z in (0.26, 0.92):
            cyl(0.012, 0.10, (0, 0.010, z), IRON, segs=8)
    # Teulada
    box((w + 0.30, d + 0.30, 0.060), (0, 0, top + 0.026), "MAT_RvWoodWhite", 0.010)
    add(L.frustum(w + 0.38, d + 0.38, 0.10, 0.10, top + 0.052, top + 0.50, "MAT_FnZinc", bevel=0.006))
    turn([(0, 0), (0.07, 0), (0.04, 0.04), (0.055, 0.08), (0.02, 0.13), (0, 0.20)], BRASS, (0, 0, top + 0.49), segs=14)
    # Dins: lleixa, tamboret, llibreta i termo
    box((side + 0.02, 0.30, 0.030), (0, d / 2 - 0.20, 1.04), "MAT_FnPine", 0.005)
    with group((-0.10, d / 2 - 0.20, 1.056), (0, 0, 0.2)):
        box((0.20, 0.15, 0.018), (0, 0, 0.0095), "MAT_FnBookGreen", 0.002)
        box((0.19, 0.14, 0.004), (0, 0, 0.0205), "MAT_FnPaper", 0.0)
    turn([(0, 0), (0.042, 0), (0.044, 0.01), (0.044, 0.19), (0.034, 0.205), (0.034, 0.25), (0, 0.255)], RED, (0.28, d / 2 - 0.19, 1.055), segs=18)
    turn([(0, 0), (0.16, 0), (0.17, 0.015), (0.16, 0.035), (0, 0.04)], "MAT_FnWalnut", (0.18, 0.05, 0.62), segs=24)
    for i in range(3):
        a = tau * i / 3 + 0.4
        rod((0.18 + 0.09 * cos(a), 0.05 + 0.09 * sin(a), 0.63), (0.18 + 0.17 * cos(a), 0.05 + 0.17 * sin(a), 0.10), 0.014, "MAT_FnWalnut", 8)


def boom_gate():
    """Barrera aixecable de control: peu de xapa, contrapès, perxa a franges i forquilla."""
    X = -2.0
    slab(0.60, 0.50, 0, 0.09, CONC, 0.03, 0.012, (X, 0))
    slab(0.36, 0.30, 0.085, 1.02, "MAT_FnGrey", 0.05, 0.02, (X, 0.0))
    box((0.24, 0.010, 0.50), (X, -0.152, 0.50), "MAT_FnGrey", 0.004)
    turn([(0, 0), (0.014, 0), (0.012, 0.012), (0, 0.013)], STEEL, (X + 0.08, -0.156, 0.52), (pi / 2, 0, 0), 12)
    for s in (-1, 1):
        plate([(X - 0.11, 1.00), (X + 0.11, 1.00), (X + 0.06, 1.24), (X - 0.06, 1.24)], 0.016, s * 0.095, "MAT_FnGrey", 0.003)
    cyl(0.022, 0.26, (X, 0, 1.16), STEEL, (pi / 2, 0, 0), 14)
    with group((X, 0, 1.16), (0, radians(-9), 0)):
        tube([(-0.75, 0, 0), (1.0, 0, 0), (4.05, 0, 0)], 0.045, WHITE, 1, 14, 0.032)
        for i in range(6):
            x = 0.45 + 0.60 * i
            q = 0.045 - 0.013 * (x + 0.75) / 4.8 + 0.0025
            cyl(q, 0.30, (x, 0, 0), RED, (0, pi / 2, 0), 16)
        for k, x in enumerate((-0.68, -0.53)):
            box((0.125, 0.22 - 0.02 * k, 0.34 - 0.04 * k), (x, 0, -0.05), IRON, 0.014)
        turn([(0, 0), (0.05, 0), (0.052, 0.01), (0, 0.045)], "MAT_RvGlassRed", (2.35, -0.036, 0.0), (pi / 2, 0, 0), 16)
        for i in range(8):
            rod((0.9 + 0.36 * i, 0, -0.03), (0.9 + 0.36 * i, 0.0, -0.52), 0.006, GALV, 5)
        rod((0.85, 0, -0.52), (3.50, 0, -0.52), 0.009, GALV, 6)
    # Forquilla de repòs
    turn([(0, 0), (0.11, 0), (0.11, 0.015), (0.045, 0.030), (0.036, 0.05), (0.036, 0.94), (0, 0.94)], "MAT_FnGrey", (2.0, 0, 0), segs=16)
    pipe([(2.0, -0.075, 1.10), (2.0, -0.075, 0.95), (2.0, 0.075, 0.95), (2.0, 0.075, 1.10)], 0.014, "MAT_FnGrey", 0.05, 8, 4)


def ticket_booth():
    """Taquilla art déco: cos corbat amb canyes, finestreta de reixa i marquesina."""
    w, d = 1.50, 1.20
    M = "MAT_RvPaintMaroon"
    slab(w + 0.16, d + 0.16, 0, 0.12, "MAT_FnMarbleBlack", 0.36, 0.014)
    slab(w, d, 0.115, 1.02, M, 0.34, 0.006)
    for z in (0.17, 0.90, 0.94, 0.98):
        slab(w + 0.018, d + 0.018, z, z + 0.018, BRASS, 0.349, 0.004)
    for s in (-1, 1):
        for i in range(4):
            cyl(0.020, 0.62, (s * (0.12 + 0.09 * i), -d / 2 - 0.002, 0.53), M, segs=10)
    fan(0, 0.36, 0.09, -d / 2 - 0.012, BRASS, 7, 0.014)
    slab(w + 0.14, d + 0.14, 1.015, 1.055, "MAT_FnMarbleBlack", 0.40, 0.012)
    # Muntants, vidres corbs i paret del darrere
    hw, hd, r = w / 2, d / 2, 0.34
    z0, z1 = 1.05, 2.06
    for s in (-1, 1):
        box((0.050, 0.050, z1 - z0 - 0.008), (s * (hw - r), -hd + 0.035, (z0 + z1) / 2), BRASS, 0.008)
        box((0.050, 0.050, z1 - z0 - 0.008), (s * (hw - 0.035), -hd + r, (z0 + z1) / 2), BRASS, 0.008)
        a0 = -pi / 2 if s > 0 else pi
        shell(r - 0.040, a0 + 0.06, a0 + pi / 2 - 0.06, z0, z1, 0.006, "MAT_FnGlassDirty", 8, (s * (hw - r), -hd + r))
        shell(r - 0.060, 0 if s > 0 else pi / 2, pi / 2 if s > 0 else pi, z0, z1, 0.04, M, 8, (s * (hw - r), hd - r))
        box((0.035, d - 2 * r + 0.004, z1 - z0), (s * (hw - 0.040), 0, (z0 + z1) / 2), M, 0.006)
    box((2 * (hw - r) + 0.004, 0.040, z1 - z0), (0, hd - 0.040, (z0 + z1) / 2), M, 0.006)
    box((2 * (hw - r) + 0.06, 0.012, z1 - z0 - 0.02), (0, hd - 0.066, (z0 + z1) / 2), "MAT_FnVelvetRed", 0.0)
    fw = 2 * (hw - r) - 0.044
    box((fw, 0.006, 0.58), (0, -hd + 0.035, 1.77), "MAT_FnGlassDirty", 0.0)
    box((fw + 0.008, 0.034, 0.028), (0, -hd + 0.035, 1.475), BRASS, 0.005)
    # Reixa de la finestreta amb arc obert a baix
    for i in range(9):
        x = -fw / 2 + fw * (i + 0.5) / 9
        lo = 1.055 if abs(x) > 0.16 else 1.24 + 0.05 * (1 - (x / 0.16) ** 2)
        rod((x, -hd + 0.035, lo), (x, -hd + 0.035, 1.47), 0.007, BRASS, 6)
    tube([(-0.17, -hd + 0.035, 1.055), (-0.165, -hd + 0.035, 1.18), (0, -hd + 0.035, 1.30), (0.165, -hd + 0.035, 1.18), (0.17, -hd + 0.035, 1.055)], 0.010, BRASS, 5, 8)
    turn([(0, 0), (0.12, 0), (0.135, 0.010), (0.128, 0.012), (0.10, 0.005), (0, 0.004)], BRASS, (0, -hd - 0.005, 1.054), segs=24)
    # Marquesina
    slab(w + 0.02, d + 0.02, 2.055, 2.36, M, 0.345, 0.010)
    slab(w + 0.30, d + 0.30, 2.135, 2.175, BRASS, 0.46, 0.006)
    slab(w + 0.26, d + 0.26, 2.170, 2.33, M, 0.45, 0.010)
    slab(w + 0.30, d + 0.30, 2.325, 2.365, BRASS, 0.46, 0.006)
    slab(w - 0.10, d - 0.10, 2.355, 2.45, M, 0.36, 0.030)
    slab(w - 0.44, d - 0.44, 2.445, 2.53, M, 0.30, 0.030)
    box((0.86, 0.035, 0.24), (0, -hd - 0.150, 2.25), BRASS, 0.008)
    picture(0.82, 0.205, (0, -hd - 0.1695, 2.25), "MAT_RvTex_carrer_rotulo_taquilla")
    turn([(0, 0), (0.15, 0), (0.16, -0.02), (0.11, -0.07), (0, -0.09)], "MAT_RvGlassMilk", (0, 0, 2.058), segs=24)
    # Porta del darrere, rotllo d'entrades i cadira
    box((0.62, 0.022, 0.96), (0, hd - 0.012, 1.58), M, 0.006)
    turn([(0, 0), (0.02, 0), (0.014, 0.03), (0.026, 0.045), (0, 0.055)], BRASS, (0.24, hd - 0.004, 1.45), (-pi / 2, 0, 0), 12)
    turn([(0.012, 0), (0.05, 0), (0.05, 0.03), (0.012, 0.03)], "MAT_FnPaperOld", (0.24, -0.33, 1.056), segs=18)
    box((0.12, 0.030, 0.0015), (0.30, -0.375, 1.0575), "MAT_FnPaperOld", 0.0, (0, 0, 0.1))


def _curved_bench(broken=False):
    """Banc de pedra en arc amb respatller, sobre peus motllurats."""
    R, a0, a1 = 2.4, -pi / 2 - 0.42, -pi / 2 + 0.42
    with group((0, 2.55, 0)):
        def slab_arc(ra, rb, b0, b1, z0, z1, mat, n=14):
            from pilot_car import loft
            rows = []
            e = 0.012
            for i in range(n + 1):
                a = b0 + (b1 - b0) * i / n
                prof = [(ra + e, z0), (rb - e, z0), (rb, z0 + e), (rb, z1 - e), (rb - e, z1), (ra + e, z1), (ra, z1 - e), (ra, z0 + e)]
                rows.append([Vector((q * cos(a), q * sin(a), z)) for q, z in prof])
            o = loft(rows, "Arc", mat)
            L._shade(o, 40.0)
            add(o)
        slab_arc(2.22, 2.70, a0, a1, 0.40, 0.49, LIME)
        slab_arc(2.28, 2.62, a0 + 0.02, a1 - 0.02, 0.36, 0.405, LIME)
        slab_arc(2.245, 2.335, a0 + 0.015, a1 - 0.015, 0.485, 0.86, LIME)
        slab_arc(2.225, 2.355, a0, a1, 0.855, 0.92, LIME)
        for i in range(9):
            a = a0 + 0.08 + (a1 - a0 - 0.16) * i / 8
            slab_arc(2.32, 2.350, a - 0.030, a + 0.030, 0.55, 0.80, LIME, 2)
        for a in (a0 + 0.09, -pi / 2, a1 - 0.09):
            with group((2.45 * cos(a), 2.45 * sin(a), 0), (0, 0, a + pi / 2)):
                prof = [(-0.21, 0), (0.21, 0), (0.21, 0.05), (0.165, 0.08), (0.13, 0.15), (0.135, 0.24), (0.19, 0.31), (0.20, 0.365), (-0.20, 0.365), (-0.19, 0.31), (-0.135, 0.24), (-0.13, 0.15), (-0.165, 0.08), (-0.21, 0.05)]
                o = add(L.prism_xz(prof, 0.16, y=0, mat_name=LIME, bevel=0.008))
                o.rotation_euler = (0, 0, pi / 2)
    tuft(3, 8, (-0.75, 0.22, 0), 0.20, GREEN, 0.05, 0.014)
    tuft(4, 6, (0.95, -0.05, 0), 0.16, GREEN, 0.04, 0.012)


def broken_bench():
    """Banc de carrer de ferro i llistons amb un costat enfonsat."""
    def leg(x, tilt=0.0, drop=0.0):
        with group((x, 0, -drop), (0, tilt, 0)):
            tube([(0, -0.27, 0.0), (0, -0.24, 0.16), (0, -0.20, 0.36), (0, -0.23, 0.43), (0, 0.0, 0.405), (0, 0.19, 0.42), (0, 0.27, 0.62), (0, 0.35, 0.90)], 0.021, IRON, 4, 9)
            tube([(0, 0.30, 0.0), (0, 0.25, 0.14), (0, 0.12, 0.27), (0, 0.0, 0.40)], 0.021, IRON, 4, 9)
            scroll(0, 0, 0.07, 0.02, 0, 1.2, IRON, 0.010)
            o = P[-1]
            o.rotation_euler = (0, 0, pi / 2)
            o.location = (0, 0.02, 0.29)
            tube([(0, -0.23, 0.42), (0, -0.27, 0.57), (0, -0.17, 0.655), (0, 0.05, 0.645), (0, 0.27, 0.63)], 0.017, IRON, 4, 8)
    leg(-0.78)
    leg(0.0)
    with group((0.62, -0.30, 0.024), (0, pi / 2, radians(16))):
        leg(0)
    rng = random.Random(8)
    for i, (y, z, t) in enumerate(((-0.20, 0.452, 0), (-0.11, 0.446, 0), (-0.02, 0.440, 0), (0.07, 0.442, 0), (0.262, 0.56, 70), (0.297, 0.68, 72), (0.332, 0.80, 73))):
        if i in (1, 5):
            box((0.98, 0.072, 0.028), (-0.42, y, z), GREYWOOD, 0.005, (radians(t), radians(0.8), 0))
        elif i in (0, 3, 6):
            # Llistó llarg que cau fins a terra
            ln, drop = 1.72, radians(13 + 3 * i)
            box((0.86, 0.072, 0.028), (-0.42, y, z), GREYWOOD, 0.005, (radians(t), 0, 0))
            q = min(1.0, (z - 0.02) / 1.0)
            with group((0.02, y, z)):
                from math import asin
                ln = 0.95
                box((ln, 0.070, 0.027), (ln / 2 * cos(asin(q / 1.0) if q < 1 else 1.2), 0.0, -ln / 2 * q), GREYWOOD, 0.005, (radians(t), asin(q), 0)) if t == 0 else None
        else:
            box((0.90, 0.072, 0.028), (-0.40, y, z), GREYWOOD, 0.005, (radians(t), 0, 0))
    for i in range(5):
        box((rng.uniform(0.25, 0.75), 0.070, 0.026), (0.55 + rng.uniform(-0.2, 0.3), 0.30 + 0.10 * i, 0.016 + 0.0 * i), GREYWOOD, 0.005, (0, 0, rng.uniform(-0.25, 0.25)))
    tuft(4, 9, (-0.78, 0.36, 0), 0.24, GREEN, 0.05, 0.014)


def _joined(meshes):
    objs = list(meshes)
    for o in bpy.context.selected_objects:
        o.select_set(False)
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    return objs[0]


def bust():
    """Bust commemoratiu de bronze sobre pedestal de marbre amb placa."""
    slab(0.86, 0.86, 0, 0.14, LIME, 0.02, 0.012)
    slab(0.70, 0.70, 0.135, 0.24, "MAT_FnMarbleBlack", 0.02, 0.012)
    add(L.chamfered_frustum(0.56, 0.56, 0.48, 0.48, 0.235, 1.28, 0.05, "MAT_FnMarbleBlack", bevel=0.010))
    slab(0.60, 0.60, 1.275, 1.34, "MAT_FnMarbleBlack", 0.02, 0.014)
    slab(0.44, 0.44, 1.335, 1.39, "MAT_FnMarbleBlack", 0.02, 0.010)
    with group((0, -0.263, 0.80), (radians(-2.2), 0, 0)):
        box((0.36, 0.024, 0.28), (0, 0, 0), BRASS, 0.004)
        picture(0.33, 0.2475, (0, -0.0142, 0), "MAT_RvTex_carrer_placa_busto")
    fan(0, 1.08, 0.12, -0.258, BRASS, 9, 0.016)
    meshes, j = body("base_male", [("upperarm_l", (0.25, 0.05, -1)), ("upperarm_r", (-0.25, 0.05, -1))], ("Body", "Eyes", "HairSwept", "BeardFull"), (0.06, 0, 0.20))
    nk = j["neck_01"]
    k = 1.18
    with group((0, 0, 1.62 - (nk.z - 0.10) * k), scale=k):
        head = _joined([meshes["Body"], meshes["Eyes"]])
        carve(head, BRONZE, 5200, cut=lambda c: c.z < nk.z - 0.09 or (c.z < nk.z + 0.01 and abs(c.x) > 0.085), smooth=1)
        carve(meshes["HairSwept"], BRONZE, 1500, 0.009, smooth=2)
        carve(meshes["BeardFull"], BRONZE, 700, 0.007, smooth=1)
        # Pit amb abric: es tanca en punta cap al peu
        drape([(nk.z + 0.025, 0, nk.y + 0.005, 0.070, 0.072), (nk.z - 0.02, 0, nk.y + 0.002, 0.120, 0.090), (nk.z - 0.07, 0, nk.y - 0.005, 0.205, 0.118), (nk.z - 0.15, 0, nk.y - 0.01, 0.232, 0.135),
               (nk.z - 0.22, 0, nk.y - 0.01, 0.185, 0.120), (nk.z - 0.285, 0, nk.y - 0.005, 0.105, 0.085)], BRONZE, 7, 0.012, 2, 48)
        # Coll girat, obert pel davant
        drape([(nk.z + 0.055, 0, nk.y + 0.010, 0.070, 0.076), (nk.z + 0.015, 0, nk.y + 0.004, 0.092, 0.092), (nk.z - 0.035, 0, nk.y - 0.002, 0.150, 0.120)], BRONZE, 5, 0.004, 4, 32, open_=0.55, thick=0.014)
        for i in range(3):
            turn([(0, 0), (0.011, 0), (0.009, 0.006), (0, 0.008)], BRONZE, (0.022, nk.y - 0.128 - 0.010 * i, nk.z - 0.075 - 0.045 * i), (pi / 2, 0, 0), 10)
        turn([(0, 0), (0.115, 0), (0.115, 0.03), (0.080, 0.06), (0.075, 0.12), (0.10, 0.16), (0, 0.17)], BRONZE, (0, nk.y, nk.z - 0.415), segs=24)


def torch_statue():
    """Al·legoria de bronze amb torxa alçada i túnica, sobre pedestal esglaonat."""
    for w, z0, z1 in ((1.40, 0, 0.18), (1.16, 0.175, 0.34), (0.94, 0.335, 0.46)):
        slab(w, w, z0, z1, LIME, 0.03, 0.014)
    add(L.chamfered_frustum(0.80, 0.80, 0.66, 0.66, 0.455, 1.62, 0.10, LIME, bevel=0.012))
    slab(0.80, 0.80, 1.615, 1.72, LIME, 0.06, 0.018)
    for r in range(4):
        with group((0, 0, 0), (0, 0, pi / 2 * r)):
            fan(0, 1.18, 0.20, -0.362, BRASS, 9, 0.024)
    base = 1.70
    meshes, j = body("base_female", [("upperarm_r", (-0.42, -0.10, 1)), ("lowerarm_r", (-0.05, -0.12, 1)), ("hand_r", (0.0, -0.10, 1)),
                                     ("upperarm_l", (0.30, 0.02, -1)), ("lowerarm_l", (0.12, -0.25, -1))], ("Body", "Eyes", "HairUpdo"), (-0.18, 0, -0.25))
    nk, w = j["neck_01"], j["spine_01"].z
    with group((0, 0, base)):
        fig = _joined([meshes["Body"], meshes["Eyes"]])
        carve(fig, BRONZE, 4600, cut=lambda c: c.z < w - 0.25 and abs(c.x) < 0.17, smooth=1)
        carve(meshes["HairUpdo"], BRONZE, 1500, 0.010, smooth=2)
        cy = nk.y + 0.01
        drape([(nk.z - 0.115, 0, cy, 0.135, 0.120), (nk.z - 0.17, 0, cy, 0.165, 0.142), (w + 0.16, 0, cy, 0.158, 0.138), (w + 0.03, 0, cy, 0.142, 0.122), (w - 0.10, 0, cy, 0.195, 0.158), (w - 0.35, 0.01, cy, 0.220, 0.185), (0.02, 0.02, cy, 0.285, 0.245)], BRONZE, 10, 0.028, 5, 48)
        ring(0.140, 0.012, (0, cy, w + 0.03), BRASS, a=32, b=6)
        P[-1].scale = (1.03, 0.90, 1)
        # Mantell que travessa el pit i penja del braç esquerre
        tube([(-0.115, cy + 0.02, nk.z - 0.05), (-0.05, cy - 0.125, nk.z - 0.12), (0.09, cy - 0.150, w + 0.10), (0.175, cy - 0.03, w - 0.02)], 0.030, BRONZE, 5, 10, 0.040)
        hand = j["hand_r"]
        t = hand + Vector((0.0, -0.045, 0.075))
        with group(t, (0.12, -0.05, 0)):
            turn([(0, -0.24), (0.014, -0.24), (0.022, -0.05), (0.026, 0.09), (0.045, 0.11), (0.030, 0.13), (0.075, 0.19), (0.082, 0.21), (0.060, 0.215), (0, 0.20)], BRONZE, segs=18)
            for i in range(7):
                a = tau * i / 7
                tube([(0.035 * cos(a), 0.035 * sin(a), 0.19), (0.062 * cos(a + 0.5), 0.062 * sin(a + 0.5), 0.27), (0.030 * cos(a + 1.1), 0.030 * sin(a + 1.1), 0.34), (0.012 * cos(a + 2), 0.012 * sin(a + 2), 0.41)], 0.026, BRASS, 3, 7, 0.003)


def wayside_cross():
    """Creu de terme de pedra: graons, fust octogonal, nus i creu trilobada."""
    n = 8
    for r, z0, z1 in ((1.10, 0, 0.20), (0.84, 0.195, 0.40), (0.60, 0.395, 0.60)):
        add(L.prism_xy([(r * cos(pi / 8 + tau * i / n), r * sin(pi / 8 + tau * i / n)) for i in range(n)], z0, z1, mat_name=STONE, bevel=0.020))
    turn([(0, 0.59), (0.24, 0.59), (0.24, 0.72), (0.20, 0.78), (0.15, 0.82), (0.135, 0.86), (0.105, 2.70), (0.13, 2.73), (0.13, 2.78), (0.11, 2.81), (0.135, 2.90), (0.215, 3.02), (0.225, 3.12), (0.18, 3.16), (0, 3.16)], STONE, segs=8, angle=30)
    for i in range(8):
        a = tau * i / 8
        with group((0.175 * cos(a), 0.175 * sin(a), 2.98), (0, 0, a)):
            turn([(0, 0), (0.038, 0), (0.030, 0.018), (0, 0.024)], STONE, (0.010, 0, 0), (0, pi / 2 - 0.55, 0), 8)
    c = 3.78
    box((0.13, 0.12, 1.16), (0, 0, 3.70), STONE, 0.018)
    box((0.82, 0.114, 0.125), (0, 0, c), STONE, 0.018)
    for x, z in ((-0.43, c), (0.43, c), (0, 4.30)):
        for dx, dz in ((0, 0.075), (0.065, -0.035), (-0.065, -0.035)) if z > c else (((0.055 if x > 0 else -0.055), 0), (-0.02 if x > 0 else 0.02, 0.070), (-0.02 if x > 0 else 0.02, -0.070)):
            turn([(0, -0.052), (0.056, -0.052), (0.066, -0.040), (0.066, 0.040), (0.056, 0.052), (0, 0.052)], STONE, (x + dx, 0, z + dz), (pi / 2, 0, 0), 16)
    ring(0.215, 0.028, (0, 0, c), STONE, (pi / 2, 0, 0), 28, 7)
    for s in (-1, 1):
        turn([(0, 0), (0.085, 0), (0.088, 0.012), (0.055, 0.024), (0.030, 0.020), (0, 0.030)], STONE, (0, -s * 0.056, c), (s * pi / 2, 0, 0), 16)
    for i, a in enumerate((0.4, 2.2, 3.9, 5.3)):
        tuft(50 + i, 8, (1.12 * cos(a), 1.12 * sin(a), 0), 0.22, GREEN, 0.05, 0.014)
    tuft(60, 6, (0.55, -0.62, 0.20), 0.12, GREEN, 0.03, 0.010)


def speaker_tower():
    """Torre de megafonia: gelosia d'acer amb quatre botzines i caixa de l'amplificador."""
    H, b, t = 6.0, 0.42, 0.16
    slab(1.20, 1.20, 0, 0.16, CONC, 0.04, 0.015)

    def corner(sx, sy, z):
        q = b + (t - b) * (z - 0.15) / (H - 0.15)
        return Vector((sx * q, sy * q, z))
    C = ((-1, -1), (1, -1), (1, 1), (-1, 1))
    for sx, sy in C:
        add(L.bar3(corner(sx, sy, 0.14), corner(sx, sy, H), 0.045, 0.045, GALV, 0.004))
        box((0.15, 0.15, 0.016), (sx * b, sy * b, 0.166), RUST, 0.003)
    lv = [0.35, 1.20, 2.0, 2.75, 3.45, 4.10, 4.70, 5.25, 5.75]
    for i, z in enumerate(lv):
        for k in range(4):
            p, q = C[k], C[(k + 1) % 4]
            rod(corner(*p, z), corner(*q, z), 0.013, GALV, 5)
            if i < len(lv) - 1:
                u, v = (p, q) if (i + k) % 2 else (q, p)
                rod(corner(*u, z), corner(*v, lv[i + 1]), 0.010, RUST if (i, k) in ((1, 0), (4, 2)) else GALV, 5)
    slab(0.50, 0.50, H - 0.02, H + 0.02, GALV, 0.03, 0.005)
    turn([(0, 0), (0.035, 0), (0.030, 1.0), (0.045, 1.02), (0, 1.04)], GALV, (0, 0, H), segs=12)
    rod((0, 0, H + 1.0), (0.0, 0, H + 1.9), 0.007, STEEL, 5)
    for k, (z, tilt) in enumerate(((0.42, 0.10), (0.42, 0.10), (0.78, 0.12), (0.78, 0.55))):
        with group((0, 0, H + z), (0, 0, pi / 2 * k + (0.25 if k == 3 else 0))):
            with group((0, -0.05, 0), (tilt, 0, 0)):
                rot = (pi / 2, 0, 0)
                turn([(0, 0.02), (0.085, 0.02), (0.095, 0.05), (0.095, 0.15), (0.060, 0.18), (0.055, 0.22)], "MAT_FnEnamelGrey", (0, 0, 0), rot, 20)
                turn([(0.052, 0.18), (0.060, 0.30), (0.095, 0.45), (0.17, 0.58), (0.27, 0.66), (0.285, 0.665), (0.275, 0.650), (0.165, 0.565), (0.085, 0.44), (0.048, 0.28), (0, 0.27)], CREAM, (0, 0, 0), rot, 28)
                turn([(0, 0.24), (0.040, 0.26), (0.050, 0.44), (0.030, 0.47), (0, 0.475)], CREAM, (0, 0, 0), rot, 16)
            box((0.09, 0.09, 0.06), (0, -0.045, 0), STEEL, 0.008)
    with group((0, -0.40, 1.60), (0, 0, 0)):
        box((0.46, 0.22, 0.60), (0, 0, 0), "MAT_FnEnamelGrey", 0.014)
        box((0.40, 0.012, 0.54), (0, -0.112, 0), "MAT_FnEnamelGrey", 0.006)
        turn([(0, 0), (0.018, 0), (0.016, 0.014), (0, 0.015)], STEEL, (0.15, -0.118, 0), (pi / 2, 0, 0), 12)
        for i in range(5):
            box((0.24, 0.008, 0.012), (0, -0.120, -0.20 + 0.025 * i), SHADOW, 0.0)
        slab(0.50, 0.27, 0.298, 0.322, "MAT_FnEnamelGrey", 0.01, 0.005)
        for z in (-0.18, 0.18):
            box((0.74, 0.035, 0.040), (0, 0.105, z), RUST, 0.004)
    tube([(0.12, -0.36, 1.92), (0.20, -0.27, 2.6), (0.16, -0.20, 4.4), (0.05, -0.12, 6.0), (0.03, -0.03, 6.38)], 0.012, "MAT_FnRubber", 4, 6)


ASSETS = {
    "RV_Bandstand": (bandstand, "Templet de música octogonal amb cúpula de zinc (6 m de diàmetre)", "terra", ["plaça", "parc", "passeig", "música"]),
    "RV_StreetClock": (street_clock, "Rellotge de carrer de dues esferes sobre columna", "terra", ["carrer", "plaça", "estació", "passeig"]),
    "RV_BikeRack": (bike_rack, "Aparcament de bicicletes amb una bici sense roda", "terra", ["carrer", "plaça", "escola"]),
    "RV_GuardHut": (guard_hut, "Garita de vigilant de fusta amb mitja porta", "terra", ["control", "carrer", "fàbrica", "campament"]),
    "RV_BoomGate": (boom_gate, "Barrera aixecable de control amb contrapès", "terra", ["control", "carrer", "fàbrica", "frontera"]),
    "RV_StreetTicketBooth": (ticket_booth, "Taquilla art déco amb finestreta de reixa", "terra", ["teatre", "cinema", "estació", "fira"]),
    "RV_StoneBenchCurved": (_curved_bench, "Banc de pedra corbat amb respatller", "terra", ["plaça", "parc", "jardí", "mansió"]),
    "RV_BenchCollapsed": (broken_bench, "Banc de ferro i llistons mig enfonsat", "terra", ["carrer", "parc", "ruïna"]),
    "RV_BustBronze": (bust, "Bust commemoratiu de bronze sobre pedestal", "terra", ["plaça", "parc", "ajuntament", "mansió"]),
    "RV_StatueTorch": (torch_statue, "Estàtua de bronze amb torxa sobre pedestal", "terra", ["plaça", "ajuntament", "parc", "mansió"]),
    "RV_WaysideCross": (wayside_cross, "Creu de terme de pedra amb graons", "terra", ["poble", "camí", "església", "cementiri"]),
    "RV_SpeakerTower": (speaker_tower, "Torre de megafonia amb quatre botzines", "terra", ["plaça", "control", "campament", "ajuntament"]),
}
