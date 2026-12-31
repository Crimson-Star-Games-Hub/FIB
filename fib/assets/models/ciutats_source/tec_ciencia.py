"""Tecnat d'Al-Andalus, conreu i ciència: hivernacle, cultiu vertical, medicina i saber.

Tot és vidre net, llautó i ceràmica. Les plantes creixen en ordre i les màquines de
curar semblen banys.
"""
from tec_parts import *  # noqa: F401,F403
from math import degrees


@asset("TEC_Hivernacle", "Hivernacle octogonal", "edifici", "tecnat", budget=25000)
def hivernacle():
    """Vuit cares de 2,5 m (6 m entre cares) i 6,8 m d'alt; s'hi entra per l'arc del davant (1,2 × 2,4 m)."""
    ap, side, z1 = 3.0, 2.485, 3.20
    octo([(0, 0), (3.10, 0), (3.10, 0.10), (0, 0.10)], MARBLE)
    octo([(0, 0.09), (2.72, 0.09), (2.72, 0.115), (0, 0.115)], PLAIN)
    star_top(0, 0, 0.115, 1.95, TILE, 0.008)
    star_floor(0, 0, 0.118, 2.02, 0.06, 0.012, BRASS)
    octo_solid(3.05, 0, 0.11)
    for i in range(8):
        a = tau * i / 8
        with group((0, 0, 0), (0, 0, a)):
            if i == 0:
                curve = arch_panel("s", 0, 0.10, side, z1 - 0.10, 1.70, "ferradura", ap - 0.22, ap, STUCCO, inner=1.24)
                for o in (ap, ):
                    arch_band("s", curve, o, 0.13, 0.05, LACE, 1.45)
                    for s in (-1, 1):
                        dado("s", min(s * 0.80, s * 1.22), max(s * 0.80, s * 1.22), o, 0.95, z0=0.10)
                star_plate("s", 0, ap, 2.94, 0.15, 0.05, WARM)
                for s in (-1, 1):
                    star_plate("s", s * 0.80, ap, 2.72, 0.17, 0.03, TURQ)
                continue
            f("s", 0, ap - 0.11, 0.46, side, 0.22, 0.72, STUCCO, 0.0)
            f("s", 0, ap + 0.010, 0.46, side - 0.10, 0.022, 0.52, TILE, 0.0)
            f("s", 0, ap - 0.10, 0.85, side + 0.06, 0.32, 0.07, MARBLE, 0.008)
            curve = arch_panel("s", 0, 0.88, side - 0.10, z1 - 0.88, 1.50, "ferradura" if i == 4 else "apuntat", ap - 0.14, ap - 0.06, LACE, inner=2.0)
            arch_band("s", curve, ap - 0.06, 0.045, 0.03, BRASS, 0.62)
            pane("s", 0, ap - 0.12, 2.00, side - 0.12, 2.24)
            for u in (-0.50, 0.0, 0.50):
                top = 3.10 - abs(u) * 0.70
                f("s", u, ap - 0.10, (0.88 + top) / 2, 0.028, 0.04, top - 0.88, BRASS, 0.0)
            f("s", 0, ap - 0.10, 1.90, 1.98, 0.035, 0.028, BRASS, 0.0)
            star_ring("s", 0, ap - 0.09, 1.90, 0.23, 0.028, 0.035, BRASS)
        solid((side, 0.30, 3.1 if i % 4 else 3.1), (sin(a) * (ap - 0.12), -cos(a) * (ap - 0.12), 1.65), degrees(a)) if i else None
    for s in (-1, 1):
        solid((0.60, 0.26, 3.1), (s * 0.93, -ap + 0.12, 1.65))
    for x, y in octo_points(ap - 0.06):
        colonnette(x, y, 0.10, z1, 0.085, MARBLE, 10)
    pts = octo_points(ap - 0.02)
    sweep(pts, z1 - 0.05, closed_profile(((0.05, 0.0), (0.05, 0.10), (0.14, 0.18), (0.14, 0.30), (0.02, 0.36)), -0.30), STUCCO)
    sweep(pts, z1 + 0.02, closed_profile(((0.065, 0.0), (0.065, 0.035)), 0.02), BRASS)
    r, h, zd = 2.86, 2.30, z1 + 0.28
    prof = [(r * cos(pi / 2 * i / 9), h * sin(pi / 2 * i / 9)) for i in range(10)]
    glass_shell(prof, (0, 0, zd), 32)
    for i in range(16):
        a = tau * i / 16
        add(tube([((q + 0.008) * cos(a), (q + 0.008) * sin(a), zd + k) for q, k in prof[:-1]], 0.027, BRASS, 1, 6))
    for t in (0.0, 0.30, 0.56, 0.78):
        ring(r * cos(pi / 2 * t) + 0.012, 0.030, (0, 0, zd + h * sin(pi / 2 * t) + 0.02), BRASS, a=40, b=5)
    octo([(0, -0.06), (0.52, -0.06), (0.52, 0.06), (0.42, 0.10), (0.42, 0.50), (0.54, 0.56), (0.54, 0.64), (0, 0.64)], IVORY, (0, 0, zd + h))
    for i in range(8):
        with group((0, 0, 0), (0, 0, tau * i / 8)):
            star_plate("s", 0, 0.418, zd + h + 0.30, 0.12, 0.02, WARM)
    dome(0, 0, zd + h + 0.62, 0.45, 0.38, TURQ, 20, 8, BRASS, 0.03, 1.12)
    finial(0, 0, zd + h + 0.98, 0.5)
    # A dins: bancals sota els vidres i un arbre al mig d'una pica
    for i in range(1, 8):
        a = tau * i / 8
        with group((0, 0, 0), (0, 0, a)):
            f("s", 0, 2.44, 0.36, 1.72, 0.52, 0.50, STUCCO, 0.0)
            f("s", 0, 2.20 - 0.01, 0.36, 1.60, 0.03, 0.30, TURQ, 0.0)
            f("s", 0, 2.44, 0.625, 1.78, 0.58, 0.04, MARBLE, 0.0)
            f("s", 0, 2.44, 0.650, 1.60, 0.42, 0.02, SOIL, 0.0)
            for k in range(5):
                tuft(-0.64 + 0.32 * k, -2.44 + 0.06 * (-1) ** k, 0.655, 0.24 + 0.05 * (i % 3), (0.34, 0.58, 0.28)[i % 3], 14, i * 9 + k, width=(0.45, 0.28, 0.62)[i % 3])
        solid((1.75, 0.55, 0.62), (sin(a) * 2.44, -cos(a) * 2.44, 0.32), degrees(a))
    octo([(0, 0.1), (0.72, 0.1), (0.72, 0.42), (0.80, 0.46), (0.80, 0.53), (0.62, 0.53), (0.62, 0.45), (0, 0.45)], MARBLE)
    octo([(0.66, 0.16), (0.735, 0.16), (0.735, 0.38), (0.66, 0.38)], TILE)
    octo([(0, 0.44), (0.63, 0.44), (0.63, 0.50), (0, 0.50)], SOIL)
    shrub(0, 0, 0.48, 0.92, 1.15, 420, 3, "MAT_FruitOrange")
    octo_solid(0.78, 0, 0.55)
    solid((0.3, 0.3, 1.5), (0, 0, 1.2))
    anchor("door", (0, -ap, 0.1), 0, 1.2, 2.4)
    anchor("light", (0, 0, 4.0))
    anchor("light", (0, -3.3, 2.9))
    anchor("npc", (0, -1.5, 0.12), 180)


@asset("TEC_CultiuVertical", "Columna de cultiu vertical", "infra", "tecnat", prop=True, budget=15000)
def cultiu_vertical():
    """Cinc safates en estel al voltant d'un fust que rega; 1,8 m de diàmetre a la pica i 3,7 m d'alt."""
    octo([(0, 0), (0.90, 0), (0.90, 0.10), (0.80, 0.14), (0.80, 0.42), (0.90, 0.47), (0.90, 0.54), (0.76, 0.54), (0.74, 0.40), (0, 0.40)], MARBLE)
    octo([(0.76, 0.17), (0.815, 0.17), (0.815, 0.39), (0.76, 0.39)], TILE)
    octo([(0, 0.40), (0.75, 0.40), (0.75, 0.47), (0, 0.47)], WATER)
    turn([(0, 0.40), (0.24, 0.40), (0.15, 0.55), (0.10, 0.70), (0.10, 3.20), (0, 3.20)], IVORY, segs=16)
    for k in range(5):
        z, r = 0.88 + 0.50 * k, 0.70 - 0.075 * k
        pts, turn_ = star(1.0, 0.80), pi / 8 * (k % 2)
        rows = []
        for q, dz in ((0.16, -0.16), (0.55, -0.10), (0.93, 0.02), (1.0, 0.10), (0.95, 0.10), (0.88, 0.03)):
            rows.append([(r * q * (a * cos(turn_) - b * sin(turn_)), r * q * (a * sin(turn_) + b * cos(turn_)), z + dz) for a, b in pts])
        L._shade(add(loft(rows, "Safata", IVORY)), 40.0)
        add(loft([[(x * 0.97, y * 0.97, z + d) for x, y, _ in rows[5]] for d in (0.02, 0.06)], "Terra", SOIL))
        star_floor(0, 0, z + 0.086, r * 1.012, 0.022, 0.028, BRASS, pi / 8 + turn_)
        ring(0.115, 0.022, (0, 0, z - 0.15), BRASS, a=18, b=6)
        star_floor(0, 0, z - 0.142, r * 0.42, 0.030, 0.014, WARM, pi / 8 + turn_)
        for i in range(8):
            a = turn_ + pi / 8 + tau * i / 8
            d = r * 0.62
            if (i + k) % 3 == 0:
                trailing(r * 0.84 * cos(a), r * 0.84 * sin(a), z + 0.09, a, 0.30, i + k * 8, 8)
            tuft(d * cos(a), d * sin(a), z + 0.055, r * 0.36, 0.16 + 0.07 * ((i + k) % 3), 16, i + k * 8, width=0.62 if (i + k) % 3 else 0.40)
        for i in range(4):
            a = turn_ + pi / 4 + pi / 2 * i
            add(tube([(0.09 * cos(a), 0.09 * sin(a), z + 0.22), (0.20 * cos(a), 0.20 * sin(a), z + 0.26), (0.26 * cos(a), 0.26 * sin(a), z + 0.18)], 0.009, BRASS, 2, 5, 0.006))
    turn([(0, 0), (0.17, 0), (0.17, 0.04), (0.13, 0.07), (0, 0.07)], BRASS, (0, 0, 3.17), segs=16)
    turn([(0, 0), (0.12, 0), (0.17, 0.10), (0.15, 0.18), (0, 0.18)], WATER, (0, 0, 3.24), segs=16)
    glass_shell([(0.125, 0), (0.185, 0.10), (0.165, 0.21), (0.09, 0.30), (0, 0.33)], (0, 0, 3.24), 16)
    finial(0, 0, 3.55, 0.24)
    octo_solid(0.88, 0, 0.54)
    solid((0.95, 0.95, 2.6), (0, 0, 1.9))
    anchor("light", (0, -0.5, 1.8))


@asset("TEC_CapsulaMedica", "Càpsula mèdica", "interior", "tecnat", prop=True, budget=10000)
def capsula_medica():
    """Llit tancat amb coberta de vidre; 2,6 × 1,3 m i 1,7 m d'alt. El cap és a -X."""
    f("s", 0, 0, 0.05, 2.10, 1.00, 0.10, MARBLE, 0.02)
    add(prism_xy(long_oct(1.80, 0.70, 0.18), 0.09, 0.50, STUCCO))
    add(prism_xy(long_oct(1.83, 0.73, 0.19), 0.15, 0.40, TILE))
    ring_ = long_oct(1.86, 0.76, 0.19)
    sweep(ring_, 0.40, closed_profile(((0.0, 0.0), (0.0, 0.03)), -0.06), BRASS)

    def oval(k, p=0.42):
        return egg(k, 1.22, p)
    xs = [1.22 * sin(pi / 2 * t / 9) for t in range(-9, 10)]
    zc = 0.86
    hull = pod(xs, oval(0.58), oval(0.44, 0.55), -1)
    obj = add(loft([[(x, y, zc + z) for x, y, z in row] for row in hull], "Closca", IVORY))
    L._shade(obj, 50.0)
    rim = [(x, s * oval(0.60)(x), zc) for s, order in ((-1, xs), (1, xs[::-1])) for x in order]
    add(tube(rim + rim[:1], 0.035, BRASS, 1, 8))
    cushion((1.95, 0.80, 0.14), (0.02, 0, zc + 0.03), LINEN, 0.12, r=0.06, n=8, piping=BRASS)
    cushion((0.34, 0.52, 0.12), (-0.76, 0, zc + 0.15), LINEN, 0.35, r=0.05, n=6, seed=2)
    cushion((0.95, 0.76, 0.05), (0.50, 0, zc + 0.115), BANNER, 0.1, r=0.02, n=7, seed=5)
    # Coberta de vidre amb quatre nervis
    lid = pod(xs, oval(0.565), oval(0.56, 0.5), 1)
    sheet_open([[(x, y, zc + 0.02 + z) for x, y, z in row] for row in lid], CLEAR)
    for x in (-0.86, -0.30, 0.30, 0.86):
        w, d = oval(0.572)(x), oval(0.568, 0.5)(x)
        add(tube([(x, w * cos(pi * j / 14), zc + 0.02 + d * abs(sin(pi * j / 14)) ** 0.85) for j in range(15)], 0.016, BRASS, 1, 6))
    add(tube([(x, 0, zc + 0.024 + oval(0.568, 0.5)(x)) for x in xs[1:-1]], 0.016, BRASS, 1, 6))
    # Mirall de capçalera, en arc
    with group((-1.20, 0, 0), (0, 0, -pi / 2)):
        zs = 1.36
        curve = [(a, zs + b) for a, b in arc_curve("ferradura", 0.62, 20)]
        add(flat("s", [(0.31, 0.10)] + curve + [(-0.31, 0.10)], 0.02, 0.13, IVORY, "Capcal"))
        arch_band("s", curve, 0.13, 0.045, 0.02, BRASS, 1.26)
        arch_band("n", curve, -0.02, 0.045, 0.02, BRASS, 1.26)
        star_plate("s", 0, 0.12, 1.46, 0.20, 0.022, BRASS)
        star_plate("s", 0, 0.13, 1.46, 0.13, 0.022, COOL, turn_=pi / 8)
        star_plate("n", 0, -0.03, 1.50, 0.16, 0.022, COOL)
        star_ring("n", 0, -0.03, 1.50, 0.22, 0.03, 0.026, BRASS)
        f("s", 0, 0.135, 0.62, 0.40, 0.02, 0.60, TILE, 0.0)
        for k in range(3):
            star_plate("s", (k - 1) * 0.13, 0.13, 1.08, 0.045, 0.02, (WARM, TURQ, WARM)[k])
    for face in "sn":
        for i in range(5):
            u = -0.72 + 0.36 * i
            with group(place(face, u, oval(0.58)(u) * 0.965, 0.735), (0.42, 0, 0 if face == "s" else pi)):
                star_ring("s", 0, 0.0, 0, 0.075, 0.018, 0.026, BRASS)
                star_plate("s", 0, 0.0, 0, 0.060, 0.022, WARM if i % 2 == 0 else TURQ)
    # Tubs d'aigua per darrere
    for x in (-0.45, 0.45):
        pipe([(x, 0.34, 0.30), (x, 0.60, 0.30), (x, 0.60, 0.0)], 0.030, BRASS, 0.10, 8)
    solid((2.4, 1.1, 1.0), (0, 0, 0.5))
    solid((2.0, 0.95, 0.4), (0, 0, 1.2))
    solid((0.15, 0.62, 1.68), (-1.27, 0, 0.84))
    anchor("light", (0, -0.2, 1.25))
    anchor("npc", (0.2, -1.0, 0), 180)


@asset("TEC_Astrolabi", "Astrolabi projector", "interior", "tecnat", prop=True, budget=12000)
def astrolabi():
    """Astrolabi de debò (limbe, aranya, alidada i tron) d'1,6 m de diàmetre que projecta el cel; 3 m d'alt."""
    octo([(0, 0), (0.70, 0), (0.70, 0.09), (0.60, 0.13), (0.60, 0.22), (0, 0.22)], MARBLE)
    octo([(0, 0.21), (0.40, 0.21), (0.40, 0.62), (0.47, 0.68), (0.47, 0.75), (0, 0.75)], STUCCO)
    octo([(0.36, 0.26), (0.412, 0.26), (0.412, 0.58), (0.36, 0.58)], TILE)
    turn([(0, 0.74), (0.20, 0.74), (0.20, 0.78), (0.10, 0.86), (0.07, 0.96), (0.12, 1.02), (0, 1.02)], BRASS, segs=16)
    zc, r = 1.95, 0.80
    for s in (-1, 1):
        add(tube([(0, 0, 0.96), (s * 0.42, 0, 1.00), (s * 0.80, 0, 1.36), (s * 0.905, 0, 1.80), (s * 0.90, 0, zc + 0.03)], 0.045, BRASS, 5, 8, 0.032))
        ball(0.065, (s * 0.90, 0, zc), IVORY, segs=12)
        add(L.cylinder(0.030, 0.16, (s * 0.86, 0, zc), (0, pi / 2, 0), mat_name=BRASS, segments=10))
    with group((0, 0, zc), (-0.28, 0, 0)):
        # Mare: disc amb el limbe aixecat i graduat
        turn([(0, -0.05), (r, -0.05), (r + 0.02, -0.03), (r + 0.02, 0.035), (r - 0.01, 0.045), (r - 0.10, 0.045), (r - 0.10, 0.004), (0, 0.004)], BRASS, (0, 0, 0), (pi / 2, 0, 0), 48, 30)
        turn([(0, 0.0), (r - 0.105, 0.0), (r - 0.105, 0.010), (0, 0.010)], IVORY, (0, 0, 0), (pi / 2, 0, 0), 40)
        for i in range(48):
            a = tau * i / 48
            k = 0.030 if i % 4 else 0.055
            with group((0, 0, 0), (0, -a, 0)):
                f("s", r - 0.018 - k / 2, 0.047, 0, k, 0.006, 0.008, "MAT_Charcoal", 0.0)
        # Timpà: almucantarats
        for q, dz in ((0.52, -0.10), (0.38, 0.02), (0.26, 0.12), (0.15, 0.20)):
            ring(q, 0.006, (0, -0.012, dz), TURQ, (pi / 2, 0, 0), 40, 4)
        # Aranya: eclíptica descentrada, equador i punters d'estrella
        for q, dz, w in ((0.665, 0.0, 0.020), (0.40, 0.235, 0.022), (0.245, 0.0, 0.012)):
            hoop([(q, 0.030), (q, 0.044), (q - w * 1.6, 0.044), (q - w * 1.6, 0.030)], BRASS, 40, lambda p, d=dz: Vector((p.x, -p.z, p.y + d)))
        f("s", 0, 0.036, 0, 1.32, 0.012, 0.030, BRASS, 0.0)
        f("s", 0, 0.034, -0.44, 0.030, 0.012, 0.44, BRASS, 0.0)
        rng = Random(11)
        for i in range(16):
            a = tau * i / 16 + 0.12
            r0, ln = (0.645, -0.17) if i % 2 else (0.25, 0.16)
            bow = 0.22 if i % 4 < 2 else -0.22
            pts, back = [], []
            for t in (0.0, 0.3, 0.6, 1.0):
                w, aa, rr = 0.026 * (1 - t) ** 0.7 + 0.001, a + bow * t * t, r0 + ln * t
                g = (-sin(aa) * w, cos(aa) * w)
                pts.append((rr * cos(aa) + g[0], rr * sin(aa) + g[1]))
                back.append((rr * cos(aa) - g[0], rr * sin(aa) - g[1]))
            add(flat("s", pts + back[::-1], 0.032, 0.043, BRASS, "Punter"))
            tip = back[-1]
            star_plate("s", tip[0], 0.034, tip[1], rng.uniform(0.022, 0.034), 0.014, WARM)
        # Alidada, clau i pínnules
        with group((0, 0, 0), (0, 0.62, 0)):
            pts = [(-0.76, 0), (-0.60, -0.030), (-0.10, -0.022), (0, -0.07), (0.10, -0.022), (0.60, -0.030), (0.76, 0), (0.60, 0.030), (0.10, 0.022), (0, 0.07), (-0.10, 0.022), (-0.60, 0.030)]
            add(flat("s", pts, 0.050, 0.064, BRASS, "Alidada"))
            for s in (-1, 1):
                f("s", s * 0.52, 0.085, 0, 0.018, 0.05, 0.07, BRASS, 0.0)
        turn([(0, 0.0), (0.075, 0.0), (0.075, 0.075), (0.055, 0.095), (0, 0.095)], BRASS, (0, 0, 0), (pi / 2, 0, 0), 20)
        turn([(0, 0.09), (0.05, 0.09), (0.035, 0.115), (0, 0.125)], COOL, (0, 0, 0), (pi / 2, 0, 0), 16)
        # Tron calat i anella
        kursi = [(0.24, 0.0), (0.20, 0.08), (0.12, 0.10), (0.11, 0.17), (0.04, 0.20), (0, 0.26), (-0.04, 0.20), (-0.11, 0.17), (-0.12, 0.10), (-0.20, 0.08), (-0.24, 0.0)]
        add(flat("s", [(a, r - 0.03 + b) for a, b in kursi], -0.03, 0.035, BRASS, "Tron"))
        star_plate("s", 0, 0.03, r + 0.085, 0.055, 0.016, TURQ)
        ring(0.075, 0.014, (0, 0, r + 0.29), BRASS, (pi / 2, 0, 0), 20, 6)
        # Dors: projector amb lent i quatre ulls petits
        star_plate("n", 0, 0.045, 0, 0.62, 0.02, TURQ)
        star_ring("n", 0, 0.045, 0, 0.66, 0.05, 0.03, BRASS)
        turn([(0, 0.04), (0.24, 0.04), (0.24, 0.10), (0.17, 0.14), (0.17, 0.32), (0.21, 0.36), (0.21, 0.42), (0.17, 0.42), (0, 0.38)], IVORY, (0, 0, 0), (-pi / 2, 0, 0), 24)
        ring(0.195, 0.022, (0, 0.42, 0), BRASS, (pi / 2, 0, 0), 28, 6)
        turn([(0, 0.37), (0.165, 0.37), (0.13, 0.42), (0.06, 0.45), (0, 0.46)], WARM, (0, 0, 0), (-pi / 2, 0, 0), 20)
        for i in range(4):
            a = pi / 4 + pi / 2 * i
            turn([(0, 0.04), (0.055, 0.04), (0.055, 0.13), (0.04, 0.13), (0.036, 0.12), (0, 0.13)], BRASS, (0.44 * cos(a), 0, 0.44 * sin(a)), (-pi / 2, 0, 0), 12)
            turn([(0, 0.11), (0.036, 0.11), (0.02, 0.145), (0, 0.15)], COOL, (0.44 * cos(a), 0, 0.44 * sin(a)), (-pi / 2, 0, 0), 10)
    octo_solid(0.62, 0, 0.22)
    solid((0.85, 0.85, 0.8), (0, 0, 0.6))
    solid((1.75, 0.45, 1.75), (0, 0.05, 1.95))
    anchor("light", (0, 0.7, 2.2))
    anchor("light", (0, -0.5, 1.9))


@asset("TEC_VitrinaTractats", "Vitrina de tractats", "interior", "tecnat", prop=True, budget=11000)
def vitrina():
    """Moble de 2,4 × 0,72 m i 2,5 m d'alt amb tres arcs: llibres oberts, rotlles i instruments darrere del vidre."""
    w, d = 2.40, 0.36
    f("s", 0, 0, 0.05, w + 0.08, 2 * d + 0.08, 0.10, MARBLE, 0.01)
    f("s", 0, 0, 0.44, w, 2 * d, 0.70, STUCCO, 0.0)
    for i in range(3):
        u = -0.76 + 0.76 * i
        for face in "sn":
            f(face, u, d + 0.004, 0.44, 0.64, 0.024, 0.50, TILE, 0.0)
            for s in (-1, 1):
                f(face, u, d + 0.010, 0.44 + s * 0.265, 0.70, 0.035, 0.03, BRASS, 0.0)
                f(face, u + s * 0.335, d + 0.010, 0.44, 0.03, 0.033, 0.50, BRASS, 0.0)
    f("s", 0, 0, 0.82, w + 0.10, 2 * d + 0.10, 0.07, MARBLE, 0.012)
    f("s", 0, 0, 0.862, w - 0.10, 2 * d - 0.10, 0.02, BANNER, 0.0)
    # Fons calat i arcs del davant
    f("n", 0, d - 0.05, 1.50, w - 0.04, 0.06, 1.30, LACE, 0.0)
    for i in range(3):
        u = -0.76 + 0.76 * i
        star_plate("n", u, d - 0.02, 1.52, 0.26, 0.03, WARM)
        star_ring("n", u, d - 0.02, 1.52, 0.33, 0.05, 0.045, BRASS)
        star_plate("s", u, -d + 0.105, 1.74, 0.13, 0.02, WARM)
        curve = arch_panel("s", u, 1.55, 0.74, 0.60, 1.62, "lobulat", d - 0.07, d - 0.01, LACE, inner=0.60)
        arch_band("s", curve, d - 0.01, 0.028, 0.018, BRASS)
    for x in (-1.14, -0.38, 0.38, 1.14):
        colonnette(x, -d + 0.045, 0.855, 1.70 if abs(x) < 1 else 2.14, 0.026, BRASS, 8)
    pane("s", 0, d - 0.055, 1.50, w - 0.08, 1.30)
    for face in "ew":
        pane(face, 0, w / 2 - 0.05, 1.50, 2 * d - 0.10, 1.30)
        for v in (-d + 0.05, d - 0.05):
            f(face, v, w / 2 - 0.05, 1.50, 0.05, 0.05, 1.30, BRASS, 0.0)
        f(face, 0, w / 2 - 0.05, 1.50, 2 * d - 0.12, 0.03, 0.025, BRASS, 0.0)
    f("s", 0, 0, 2.17, w + 0.02, 2 * d + 0.02, 0.08, STUCCO, 0.0)
    cornice(-w / 2, w / 2, -d, d, 2.20, profile=((0.02, 0.0), (0.03, 0.05), (0.09, 0.10), (0.09, 0.17), (0.0, 0.17)), mat=MARBLE)
    f("s", 0, 0, 2.29, w, 2 * d, 0.14, STUCCO, 0.0)
    f("s", 0, d + 0.012, 2.17, w + 0.04, 0.02, 0.025, BRASS, 0.0)
    stepped("s", -w / 2, w / 2, d - 0.02, 2.35, 0.10, 0.40, 0.20, MARBLE, None)
    f("n", 0, d - 0.095, 1.50, w - 0.12, 0.02, 1.28, BANNER, 0.0)
    # Tractats: dos llibres oberts sobre faristol, un astrolabi petit i rotlles
    for x, m in ((-0.76, BANNER), (0.76, "MAT_KcClothRed")):
        with group((x, -0.08, 0.87)):
            for s in (-1, 1):
                add(bar3((s * 0.13, -0.13, 0.0), (s * 0.13, 0.17, 0.24), 0.03, 0.02, PALE, 0.0))
                add(bar3((s * 0.13, 0.15, 0.0), (s * 0.13, 0.05, 0.16), 0.03, 0.02, PALE, 0.0))
            f("s", 0, 0.12, 0.030, 0.34, 0.04, 0.03, PALE, 0.0)
        open_book(x, -0.075, 0.87 + 0.125, 0.44, 0.30, 0.68, m)
    with group((0, -0.02, 1.22), (-0.15, 0, 0)):
        turn([(0, -0.02), (0.17, -0.02), (0.17, 0.02), (0.14, 0.02), (0.14, 0.004), (0, 0.004)], BRASS, (0, 0, 0), (pi / 2, 0, 0), 28)
        star_ring("s", 0, 0.004, 0, 0.13, 0.018, 0.012, BRASS)
        star_plate("s", 0, 0.004, 0, 0.055, 0.014, TURQ)
        ring(0.03, 0.007, (0, 0, 0.195), BRASS, (pi / 2, 0, 0), 14, 5)
    turn([(0, 0), (0.12, 0), (0.12, 0.02), (0.03, 0.05), (0.02, 0.16), (0.04, 0.20), (0, 0.20)], BRASS, (0, 0, 0.868), segs=14)
    for i, (x, y, a) in enumerate(((-0.30, 0.05, 0.1), (-0.27, 0.13, 0.05), (0.33, 0.08, -0.1), (0.30, -0.02, 0.15))):
        with group((x, y, 0.895 + (0.0 if i % 2 == 0 else 0.0)), (0, 0, a)):
            add(L.cylinder(0.026, 0.24, (0, 0, 0), (0, pi / 2, 0), mat_name="MAT_FnPaper", segments=10))
            for s in (-1, 1):
                add(L.cylinder(0.017, 0.03, (s * 0.13, 0, 0), (0, pi / 2, 0), mat_name=PALE, segments=8))
            add(L.cylinder(0.0275, 0.025, (0, 0, 0), (0, pi / 2, 0), mat_name="MAT_KcClothRed", segments=10))
    solid((w + 0.08, 2 * d + 0.08, 2.35), (0, 0, 1.175))
    anchor("light", (0, -0.25, 1.95))


@asset("TEC_LlitRegeneracio", "Llit de regeneració", "interior", "tecnat", prop=True, budget=11000)
def llit_regeneracio():
    """Banyera de marbre de 2,8 × 1,5 m amb una llitera dins l'aigua i tres arcs de llum; 2,2 m d'alt."""
    add(prism_xy(long_oct(3.0, 1.66, 0.42), 0.0, 0.10, MARBLE))
    pts = long_oct(2.70, 1.36, 0.36)
    add(prism_xy(long_oct(2.60, 1.26, 0.33), 0.08, 0.30, TURQ))
    sweep(pts, 0.09, [(-0.14, 0.0), (0.0, 0.0), (0.0, 0.50), (0.05, 0.54), (0.05, 0.60), (-0.16, 0.60), (-0.16, 0.54), (-0.14, 0.50)], MARBLE)
    sweep(pts, 0.17, closed_profile(((0.014, 0.0), (0.014, 0.34)), -0.02), TILE)
    for z in (0.155, 0.51):
        sweep(pts, z, closed_profile(((0.022, 0.0), (0.022, 0.022)), -0.02), BRASS)
    add(prism_xy(long_oct(2.44, 1.10, 0.29), 0.29, 0.52, WATER))
    # Llitera ondulada de ceràmica amb coixí de lli
    prof = [(-1.02, 0.86), (-0.86, 0.78), (-0.62, 0.63), (-0.36, 0.545), (0.0, 0.55), (0.30, 0.60), (0.52, 0.60), (0.80, 0.55), (1.02, 0.545)]
    path = catmull([Vector((x, 0, z)) for x, z in prof], 3)
    for w, t, dz, mat in ((0.33, 0.045, 0.0, IVORY), (0.28, 0.045, 0.040, LINEN)):
        obj = add(loft([[(p.x, -w, p.z + dz), (p.x, -w * 0.9, p.z + dz + t * 0.8), (p.x, 0, p.z + dz + t * 0.6), (p.x, w * 0.9, p.z + dz + t * 0.8), (p.x, w, p.z + dz), (p.x, 0, p.z + dz - t * 0.5)] for p in path], "Llitera", mat))
        L._shade(obj, 50.0)
    cushion((0.24, 0.44, 0.10), (-0.88, 0, 0.90), LINEN, 0.35, (0, 0.52, 0), 0.045, n=6)
    for x in (-0.62, 0.62):
        for s in (-1, 1):
            add(tube([(x, s * 0.20, 0.28), (x, s * 0.24, 0.45), (x, s * 0.20, 0.585)], 0.022, BRASS, 3, 7))
    # Tres arcs de ferradura: llum càlida i broquets d'aigua
    for i, x in enumerate((-0.80, 0.0, 0.80)):
        with group((x, 0, 0), (0, 0, pi / 2)):
            zs = 1.44 - 0.12 * i
            curve = [(a, zs + b) for a, b in arc_curve("mig", 1.16, 24)]
            arch_band("s", curve, -0.02, 0.070, 0.07, IVORY, zs - 0.70)
            line = [(p[0], p[1]) for p in curve]
            line = [(line[0][0], 0.68)] + line + [(line[-1][0], 0.68)]
            for o, k in ((0.055, 1.0), (-0.055, 1.0)):
                add(tube([place("s", a * k, o, b) for a, b in line], 0.016, BRASS, 1, 6))
            add(tube([place("s", a * 0.985, 0.0, b - 0.012) for a, b in line], 0.024, WARM if i % 2 == 0 else COOL, 1, 6))
            for a, b in line[1:-1:5]:
                turn([(0, 0), (0.022, 0), (0.012, -0.05), (0, -0.05)][::-1], BRASS, place("s", a * 0.95, 0.0, b - 0.05 * (b - zs)), segs=8)
            star_plate("s", 0, 0.045, zs + 0.625, 0.10, 0.03, BRASS)
            star_plate("n", 0, 0.045, zs + 0.625, 0.10, 0.03, BRASS)
            for s in (-1, 1):
                f("s", s * abs(line[0][0]), 0, 0.70, 0.13, 0.17, 0.06, BRASS, 0.008)
    # Graó
    f("s", 0.55, 0.94, 0.10, 0.90, 0.34, 0.20, MARBLE, 0.015)
    f("s", 0.55, 0.94, 0.205, 0.78, 0.24, 0.02, PALE, 0.004)
    solid((2.7, 1.36, 0.69), (0, 0, 0.345))
    solid((0.9, 0.34, 0.2), (0.55, -0.94, 0.10))
    for i, x in enumerate((-0.80, 0.0, 0.80)):
        for s in (-1, 1):
            solid((0.14, 0.14, 1.2), (x, s * 0.60, 1.25))
    anchor("light", (0, 0, 1.5))
    anchor("npc", (0.55, -1.3, 0), 180)
