"""Joc de casino art déco: ruleta, blackjack, daus, escurabutxaques, fitxes i billar."""
import random
from math import cos, pi, sin, tau

from furn_lib import ball, bar, box, cushion, cyl, group, pipe, ring, sheet
from res_deco_lib import (turn, ALA, BAKE, BURL, CHR, EB, FELT, G, GA, GG, IVORY, LAC, M, MAH, VR, arc_band, card, chips, closed, coupe, fan, printed_grid, printed_xy, rays,
                          reeded, slab, stack, textured, xy, xz, yz)

FAMILY = "artdeco"
DISC = (pi / 2, 0, 0)
CHIP = ("MAT_RvPlasticRed", "MAT_RvPlasticGreen", "MAT_RvPlasticBlack", "MAT_RvPlasticBlue")
PADDING = "MAT_RvLeatherOxblood"


def _drum(x, y, h, r=0.15):
    """Pota de tambor de canyes sobre base esglaonada."""
    turn([(0, 0), (r + 0.11, 0), (r + 0.115, 0.006), (r + 0.115, 0.045), (r + 0.07, 0.053), (r + 0.07, 0.085), (0, 0.085)], LAC, (x, y, 0), segs=30, angle=30)
    ring(r + 0.108, 0.006, (x, y, 0.049), GG, a=30, b=5)
    reeded(r, 0.08, h, 16, EB, (x, y))
    for z in (0.10, h - 0.05):
        ring(r + 0.020, 0.009, (x, y, z), GG, a=28, b=5)


def _rail(pts, z, r, mat=PADDING):
    pipe(pts + [pts[0], pts[1]] if False else pts, r, mat, 0.0, 10, 1)
    _ = z


def _oval(w, d, r, n=8):
    """Contorn arrodonit tancat, en planta."""
    out = []
    for sx, sy, a0 in ((1, -1, -pi / 2), (1, 1, 0), (-1, 1, pi / 2), (-1, -1, pi)):
        out += [(sx * (w / 2 - r) + r * cos(a0 + pi / 2 * i / n), sy * (d / 2 - r) + r * sin(a0 + pi / 2 * i / n)) for i in range(n + 1)]
    return out


def _loop(pts, z, r, mat, segs=10):
    """Baquet encoixinat que dona tota la volta."""
    rings = []
    for i, (x, y) in enumerate(pts):
        p, q = pts[i - 1], pts[(i + 1) % len(pts)]
        dx, dy = q[0] - p[0], q[1] - p[1]
        k = (dx * dx + dy * dy) ** 0.5
        rings.append([(x + dy / k * r * cos(tau * j / segs), y - dx / k * r * cos(tau * j / segs), z + r * sin(tau * j / segs)) for j in range(segs)])
    closed(rings, mat, 80)


def roulette():
    """Taula de ruleta amb roda numerada, tapet imprès i fitxes apostades."""
    L_, D, zt = 2.70, 1.36, 0.80
    for x in (-0.86, 0.72):
        _drum(x, 0, 0.62, 0.17)
    box((1.30, 0.10, 0.06), (-0.07, 0, 0.20), EB, 0.01)
    slab(L_ - 0.16, D - 0.16, 0.610, 0.735, BURL, 0.26, 0.006)
    slab(L_ - 0.152, D - 0.152, 0.625, 0.637, GG, 0.263, 0.002)
    slab(L_ - 0.152, D - 0.152, 0.705, 0.717, GG, 0.263, 0.002)
    slab(L_ - 0.04, D - 0.04, 0.733, zt - 0.004, MAH, 0.30, 0.010)
    slab(L_ - 0.15, D - 0.15, zt - 0.020, zt, FELT, 0.25, 0.002)
    _loop(_oval(L_ - 0.09, D - 0.09, 0.29, 6), zt + 0.006, 0.042, PADDING, 10)
    _loop(_oval(L_ - 0.175, D - 0.175, 0.245, 6), zt + 0.004, 0.006, GG, 4)
    x0, x1, y0, y1 = -0.34, 1.20, -0.385, 0.385
    printed_xy([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], zt + 0.0018, "MAT_RvTexCloth_ruleta_tapete", (x0, y0), (x1, y1))
    # Roda: cubeta de caoba, corona de números i torreta
    with group((-0.80, 0, zt - 0.004)):
        turn([(0, 0), (0.395, 0), (0.405, 0.010), (0.405, 0.085), (0.392, 0.100), (0.372, 0.098), (0.345, 0.076), (0.300, 0.052), (0.298, 0.030), (0, 0.030)], MAH, segs=40, angle=30)
        ring(0.392, 0.006, (0, 0, 0.099), GG, a=40, b=5)
        ring(0.300, 0.005, (0, 0, 0.052), GG, a=40, b=5)
        for k in range(8):
            a = tau * k / 8 + 0.2
            box((0.040, 0.010, 0.008), (0.348 * cos(a), 0.348 * sin(a), 0.081), GG, 0.003, (0, -0.55, a if k % 2 else a + 0.0))

        def cone(u, v):
            r = 0.290 - 0.120 * v
            return r * cos(tau * u), r * sin(tau * u), 0.054 - 0.010 * v - 0.012 * sin(pi * min(1.0, max(0.0, (v - 0.35) / 0.65)))
        printed_grid(cone, lambda u, v: (0.5 + (0.490 - 0.203 * v) * cos(tau * u), 0.5 + (0.490 - 0.203 * v) * sin(tau * u)), 48, 4, "MAT_RvTex_ruleta_rueda")
        for k in range(37):
            a = tau * (k + 0.5) / 37 + pi / 2
            bar((0.180 * cos(a), 0.180 * sin(a), 0.0385), (0.232 * cos(a), 0.232 * sin(a), 0.0385), 0.0030, 0.016, GG, 0.0)
        turn([(0, 0.034), (0.172, 0.034), (0.172, 0.047), (0.12, 0.062), (0.055, 0.076), (0, 0.080)], BURL, segs=36, angle=50)
        ring(0.172, 0.0040, (0, 0, 0.046), GG, a=48, b=6)
        turn([(0, 0.07), (0.050, 0.076), (0.046, 0.088), (0.020, 0.096), (0.014, 0.120), (0.022, 0.132), (0.014, 0.146), (0.010, 0.170), (0.020, 0.182), (0.014, 0.198), (0, 0.206)], GG, segs=16, smooth=2)
        for k in range(4):
            a = pi / 2 * k + 0.35
            pipe([(0.012 * cos(a), 0.012 * sin(a), 0.128), (0.080 * cos(a), 0.080 * sin(a), 0.122)], 0.0045, GG, 0, 8, 1)
            ball(0.0095, (0.084 * cos(a), 0.084 * sin(a), 0.1215), GG, segs=10)
        ball(0.0095, (0.205 * cos(1.1), 0.205 * sin(1.1), 0.0440), IVORY, segs=12)
    rng = random.Random(8)
    w, h = x1 - x0, y1 - y0
    for i, cell in enumerate(rng.sample(range(36), 9)):
        cx, cy = cell % 12, cell // 12
        x = x0 + w * (110 + 68 * (cx + 0.5)) / 1024
        y = y1 - h * (60 + 84 * (cy + 0.5)) / 512
        chips(x + rng.uniform(-0.01, 0.01), y + rng.uniform(-0.01, 0.01), zt + 0.0016, rng.randint(1, 6), CHIP[i % 4], 0.0195)
    for i in range(6):
        chips(-0.31 + 0.045 * (i % 3), 0.485 - 0.046 * (i // 3), zt - 0.0002, 6 + (i * 5) % 9, CHIP[i % 4])
    # Rasclet del crupier
    bar((0.10, 0.52, zt + 0.010), (0.95, 0.455, zt + 0.010), 0.013, 0.010, EB, 0.003)
    box((0.020, 0.16, 0.028), (0.96, 0.454, zt + 0.0145), EB, 0.003, (0, 0, -0.08))


def _half_table(R, over=0.10, n=30, back=0.22):
    """Mitja lluna: arc cap a -Y i costat recte del crupier a +Y."""
    pts = [(R * cos(pi + pi * i / n), over + (R * 0.92) * sin(pi + pi * i / n)) for i in range(n + 1)]
    return [(-R, over + back)] + pts + [(R, over + back)]


def blackjack():
    """Taula de blackjack de mitja lluna amb cartes repartides i sabata."""
    zt, oy = 0.86, 0.28
    _drum(0, 0.05, 0.70, 0.16)
    for s in (-1, 1):
        pipe([(s * 0.12, 0.05, 0.60), (s * 0.42, 0.08, 0.66), (s * 0.66, 0.12, 0.735)], 0.024, EB, 0.08, 12, 4)
    xy(_half_table(0.90, oy), 0.700, 0.785, BURL, 0.004)
    xy(_half_table(0.905, oy, back=0.2225), 0.716, 0.727, GG)
    xy(_half_table(0.905, oy, back=0.2225), 0.758, 0.769, GG)
    xy(_half_table(0.985, oy), 0.783, zt - 0.006, MAH, 0.006)
    top = _half_table(0.93, oy - 0.0)
    xy([(x, y - (0.006 if y > oy + 0.1 else 0)) for x, y in top], zt - 0.012, zt - 0.0005, "MAT_FnFeltGreen")
    printed_xy([(x * 0.985, y - 0.012) for x, y in top], zt + 0.0012, "MAT_RvTexCloth_blackjack_tapete", (-0.93, oy + 0.21 - 1.017), (0.93, oy + 0.21))
    pad = [(x, y + (0.003 if y > oy + 0.1 else 0), zt + 0.004) for x, y in _half_table(0.965, oy)]
    pipe(pad, 0.044, PADDING, 0.0, 12, 1)
    for s in (-1, 1):
        turn([(0, 0), (0.046, 0), (0.044, 0.007), (0.018, 0.010), (0, 0.012)], GG, (s * 0.965, oy + 0.2225, zt + 0.004), (-pi / 2, 0, 0), segs=20)
    # Safata de fitxes
    with group((0, oy + 0.145, zt)):
        box((0.56, 0.120, 0.012), (0, 0, 0.006), LAC, 0.003)
        for y in (-0.058, 0.058):
            box((0.56, 0.007, 0.030), (0, y, 0.015), GG, 0.002)
        for i in range(12):
            for k in range(1):
                with group((-0.253 + 0.046 * i, 0.048, 0.029), (pi / 2, 0, 0)):
                    chips(0, 0, 0, (24, 17, 27, 20)[(i + k) % 4] if k == 0 else 1, CHIP[i // 3], 0.0195, False)
    # Sabata de cartes i mà en joc
    with group((0.68, oy + 0.02, zt), (0, 0, 0.5)):
        yz([(-0.15, 0.001), (0.13, 0.001), (0.13, 0.095), (0.02, 0.100), (-0.145, 0.020)], -0.045, 0.045, BAKE, 0.003)
        yz([(-0.02, 0.040), (0.10, 0.015), (0.10, 0.075), (0.0, 0.080)], -0.0475, 0.0475, GG, 0.001)
        card(0, -0.150, 0.022, 0.05, 7, 0.30)
    with group((-0.70, oy + 0.03, zt), (0, 0, -0.5)):
        box((0.078, 0.104, 0.008), (0, 0, 0.004), BAKE, 0.002)
        box((0.063, 0.089, 0.030), (0, 0, 0.022), "MAT_FnPaper", 0.001)
        card(0, 0, 0.0372, 0.08, 7)
    card(-0.055, oy - 0.02, zt + 0.0018, 0.04, 1)
    card(0.035, oy - 0.022, zt + 0.0018, -0.05, 7)
    for i, (a, c0, c1) in enumerate(((-1.13, 0, 3), (-0.40, 5, 6), (0.0, 4, 2), (0.79, 6, 1))):
        r = 0.60
        x, y = r * sin(a), oy + 0.17 - r * cos(a)
        card(x, y, zt + 0.0018, a, c0)
        card(x + 0.020 * cos(a) - 0.016 * sin(a) * -1, y + 0.020 * sin(a) + 0.018 * cos(a), zt + 0.0032, a + 0.07, c1)
        r = 0.765
        chips(r * sin(a), oy + 0.17 - r * cos(a), zt + 0.0010, 3 + 2 * i, CHIP[i % 4])
        chips(r * sin(a) + 0.044, oy + 0.17 - r * cos(a) + 0.006, zt + 0.0010, 2 + i, CHIP[(i + 1) % 4])



def craps():
    """Taula de daus: banyera folrada amb tapet imprès, passamans i daus."""
    L_, D, zt = 2.60, 1.24, 0.72
    for x in (-0.78, 0.78):
        _drum(x, 0, 0.60, 0.16)
    slab(L_ - 0.20, D - 0.20, 0.590, 0.700, BURL, 0.26, 0.006)
    slab(L_ - 0.192, D - 0.192, 0.604, 0.614, GG, 0.263, 0.002)
    slab(L_ - 0.05, D - 0.05, 0.698, zt - 0.002, MAH, 0.30, 0.006)
    n = 10
    out, inn = _oval(L_ - 0.02, D - 0.02, 0.32, n), _oval(L_ - 0.13, D - 0.13, 0.265, n)

    def wall(profile, mat):
        """Paret contínua: cada punt és (barreja 0 fora - 1 dins, z)."""
        closed([[(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, z) for t, z in profile] for a, b in zip(out, inn)], mat, 35)
    wall([(0.0, 0.690), (0.0, 0.985), (0.72, 0.985), (0.72, 0.690)], MAH)
    wall([(0.70, zt - 0.012), (0.70, 0.965), (0.98, 0.965), (0.98, zt - 0.012)], FELT)
    wall([(-0.10, 0.982), (-0.10, 1.004), (0.12, 1.020), (0.86, 1.020), (1.06, 1.004), (1.06, 0.982)], PADDING)
    for z in (0.745, 0.950):
        wall([(-0.055, z), (-0.055, z + 0.010), (0.1, z + 0.010), (0.1, z)], GG)
    xy(inn, zt - 0.010, zt, FELT)
    w, d = L_ - 0.30, D - 0.24
    printed_xy([(-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2)], zt + 0.0016, "MAT_RvTexCloth_dados_tapete", (-w / 2, -d / 2), (w / 2, d / 2))
    # Goma de punxes als dos caps i ventalls a fora
    for s in (-1, 1):
        for i in range(9):
            for j in range(3):
                y = (i - 4) * 0.060
                turn([(0.026, 0), (0.0, 0.016)], "MAT_FnRubber", (s * (L_ / 2 - 0.0665), y, zt + 0.045 + 0.055 * j), (0, -s * pi / 2, 0), segs=4, angle=20)
    for x in (-0.70, 0.0, 0.70):
        for q in (0, pi):
            with group((0, 0, 0), (0, 0, q)):
                fan(x, 0.785, 0.115, -(D / 2 - 0.0105), GG, 9, 0.008)
    dots = {1: [(0, 0)], 3: [(-1, -1), (0, 0), (1, 1)], 5: [(-1, -1), (1, -1), (0, 0), (-1, 1), (1, 1)]}
    for x, y, a, f in ((0.30, -0.05, 0.5, 5), (0.42, 0.04, 1.2, 3)):
        with group((x, y, zt + 0.0125), (0, 0, a), 1.15):
            box((0.020, 0.020, 0.020), (0, 0, -0.0012), "MAT_RvPlasticRed", 0.0025)
            for (rx, ry, q) in ((0, 0, f), (pi / 2, 0, 1), (0, pi / 2, 3), (-pi / 2, 0, 5), (0, -pi / 2, 3)):
                with group((0, 0, -0.0012), (rx, ry, 0)):
                    for u, v in dots[q]:
                        cyl(0.0019, 0.0030, (0.0055 * u, 0.0055 * v, 0.0097), IVORY, segs=6)
    pipe([(-0.55, 0.42, zt + 0.012), (0.10, 0.30, zt + 0.012), (0.22, 0.27, zt + 0.012), (0.235, 0.20, zt + 0.012)], 0.0085, "MAT_RvBirch", 0.05, 8, 4)
    rng = random.Random(5)
    for i, (x, y) in enumerate(((-0.55, -0.36), (-0.48, -0.36), (0.1, -0.37), (0.62, -0.35), (0.15, 0.10), (-0.35, -0.05), (0.55, 0.35))):
        chips(x, y, zt + 0.0014, rng.randint(3, 11), CHIP[i % 4])
    # Portafitxes de la vora
    for s in (-1, 1):
        box((1.50, 0.030, 0.008), (0, s * (D / 2 + 0.006), 0.915), MAH, 0.002)
        for i in range(6):
            with group((-0.62 + 0.045 * i, s * (D / 2 + 0.004), 0.937), (0, pi / 2, 0)):
                if i % 3:
                    chips(0, 0, 0, 9, CHIP[(i + (s > 0)) % 4], 0.017, False)


def slot_machine():
    """Escurabutxaques mecànica de peu, amb palanca, tres rodets i corona de ventall."""
    slab(0.52, 0.46, 0.0, 0.050, LAC, 0.03, 0.005)
    slab(0.46, 0.40, 0.048, 0.70, EB, 0.03, 0.005)
    slab(0.468, 0.408, 0.066, 0.076, GG, 0.032, 0.001)
    for i in range(7):
        x = (i - 3) * 0.045
        h = 0.52 - 0.055 * abs(i - 3)
        box((0.012, 0.012, h), (x, -0.203, 0.09 + h / 2), GG, 0.003)
    slab(0.52, 0.46, 0.698, 0.735, LAC, 0.03, 0.005)
    slab(0.526, 0.466, 0.711, 0.720, GG, 0.032, 0.001)
    # Cos: perfil lateral amb panxa i finestra enrere
    prof = [(0.17, 0.733), (0.17, 1.33), (0.10, 1.40), (-0.06, 1.40), (-0.120, 1.355), (-0.120, 1.13), (-0.155, 1.10), (-0.165, 1.02), (-0.185, 0.97), (-0.185, 0.733)]
    yz(prof, -0.205, 0.205, "MAT_RvPaintMaroon", 0.006)
    for s in (-1, 1):
        yz([(y * 1.05, 0.734 + (z - 0.733) * 1.012) for y, z in prof], min(s * 0.203, s * 0.228), max(s * 0.203, s * 0.228), GG, 0.005)
    # Finestra: marc, rodets i vidre
    for x in (-0.115, 0.0, 0.115):
        def reel(u, v, x=x):
            a = (v - 0.5) * 1.7
            return x + 0.047 * (2 * u - 1), -0.030 - 0.097 * cos(a), 1.245 + 0.085 * sin(a)
        o = {-0.115: 0.02, 0.0: 0.27, 0.115: 0.645}[x]
        printed_grid(reel, lambda u, v, o=o: (u, o + v * 0.30), 1, 8, "MAT_RvTex_tragaperras_rodillo")
    for z, h in ((1.335, 0.018), (1.155, 0.018)):
        box((0.385, 0.022, h), (0, -0.128, z), GG, 0.004)
    for x in (-0.182, -0.0575, 0.0575, 0.182):
        box((0.018, 0.022, 0.19), (x, -0.1275, 1.245), GG, 0.004)
    box((0.35, 0.003, 0.002), (0, -0.1375, 1.245), "MAT_RvPlasticRed", 0.0)
    # Corona esglaonada
    for w, d, z0, z1 in ((0.40, 0.23, 1.395, 1.425), (0.30, 0.19, 1.423, 1.450)):
        slab(w, d, z0, z1, GG, 0.012, 0.003, (0, 0.02))
    arc_band(0, 1.449, 0.0, 0.135, 0, pi, -0.045, 0.045, "MAT_RvPaintMaroon", 24)
    fan(0, 1.450, 0.130, -0.0435, GG, 11, 0.014)
    for i in range(9):
        a = pi * (i + 0.5) / 9
        ball(0.0095, (0.139 * cos(a), -0.030, 1.449 + 0.139 * sin(a)), "MAT_FnBulb", segs=8)
    # Frontal: raigs, ranura, visor de premi i safata
    rays(0, 0.985, -0.176, 0.030, (0.115, 0.080), 11, 0.016, 0.008, GG, pi + 0.25, tau - 0.25)
    box((0.27, 0.014, 0.055), (0, -0.167, 1.062), LAC, 0.003)
    box((0.235, 0.008, 0.030), (0, -0.1735, 1.062), ALA, 0.002)
    turn([(0, 0), (0.024, 0), (0.024, 0.006), (0.016, 0.010), (0, 0.010)], CHR, (0.155, -0.114, 1.372), (1.0, 0, 0), segs=16)
    box((0.003, 0.004, 0.022), (0.155, -0.1235, 1.378), BAKE, 0.0, (-0.57, 0, 0))
    turn([(0.0, 0.010), (0.060, 0.012), (0.105, 0.030), (0.118, 0.052), (0.112, 0.053), (0.098, 0.034), (0.055, 0.020), (0, 0.018)], GG, (0, -0.225, 0.733), segs=28)
    rng = random.Random(3)
    for i in range(9):
        a, r = rng.uniform(0, tau), rng.uniform(0, 0.055)
        cyl(0.0115, 0.0024, (r * cos(a), -0.225 + r * sin(a), 0.7565 + 0.0026 * i * 0.6), G, (rng.uniform(-0.2, 0.2), rng.uniform(-0.2, 0.2), 0), 12)
    box((0.10, 0.030, 0.055), (0, -0.190, 0.815), GG, 0.006)
    box((0.070, 0.006, 0.030), (0, -0.2055, 0.812), BAKE, 0.002)
    # Palanca
    turn([(0, 0), (0.045, 0), (0.047, 0.005), (0.036, 0.016), (0.020, 0.022), (0, 0.024)], CHR, (0.2265, -0.02, 1.02), (0, pi / 2, 0), segs=24)
    pipe([(0.245, -0.02, 1.02), (0.272, -0.02, 1.05), (0.274, -0.055, 1.22), (0.274, -0.075, 1.32)], 0.0095, CHR, 0.05, 10, 4, 0.0075)
    ball(0.026, (0.274, -0.080, 1.342), "MAT_RvPlasticRed", segs=16)
    box((0.30, 0.012, 0.42), (0, 0.173, 1.03), LAC, 0.003)
    cyl(0.012, 0.012, (0.11, 0.180, 1.05), G, DISC, 12)


def chips_cards():
    """Piles de fitxes, mà de cartes, daus i copa sobre un petit tapet."""
    slab(0.44, 0.30, 0.0, 0.004, FELT, 0.02, 0.001)
    for i, (x, y, n) in enumerate(((-0.15, 0.08, 14), (-0.105, 0.085, 9), (-0.128, 0.040, 6), (-0.06, 0.075, 18), (-0.082, 0.032, 4), (-0.165, 0.030, 3))):
        chips(x, y, 0.0038, n, CHIP[i % 4])
    for x, y, a in ((0.02, -0.02, 0.35), (-0.02, 0.02, 0.0)):
        with group((x, y, 0.0042), (0.10, 0.07, a)):
            chips(0, 0, 0.0014, 1, CHIP[1])
    for i, c in enumerate((0, 1, 2, 3, 4)):
        a = 0.52 - 0.26 * i
        card(0.10 - 0.085 * sin(a), -0.115 + 0.085 * cos(a), 0.0045 + 0.0013 * i, a, c)
    with group((0.14, 0.085, 0.0), (0, 0, -0.2)):
        box((0.063, 0.089, 0.016), (0, 0, 0.012), "MAT_FnPaper", 0.001)
        card(0, 0, 0.0202, 0.04, 7)
    card(0.050, 0.095, 0.0045, 0.9, 5)
    for x, y, a in ((-0.14, -0.07, 0.4), (-0.095, -0.095, 1.1)):
        with group((x, y, 0.0135), (0, 0, a)):
            box((0.019, 0.019, 0.019), (0, 0, 0), IVORY, 0.0025)
            for u, v in ((-1, -1), (1, 1), (0, 0)):
                cyl(0.0018, 0.0006, (0.005 * u, 0.005 * v, 0.0096), BAKE, segs=6)
            for u in (-1, 1):
                cyl(0.0018, 0.0006, (0.005 * u, -0.0096, 0.004 * u), BAKE, DISC, 6)
    coupe(-0.19, -0.02, 0.0038, 1.0, GA)


def billiard():
    """Billar de potes esglaonades amb troneres, boles, triangle i tacs."""
    L_, D, zt = 2.64, 1.48, 0.80
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * 1.02, sy * 0.50
            for w, z0, z1, m in ((0.24, 0.0, 0.05, LAC), (0.17, 0.048, 0.40, MAH), (0.21, 0.398, 0.50, MAH), (0.26, 0.498, 0.62, MAH)):
                slab(w, w, z0, z1, m, 0.02, 0.006, (x, y), 2)
            slab(0.178, 0.178, 0.060, 0.070, GG, 0.022, 0.001, (x, y), 2)
            slab(0.218, 0.218, 0.415, 0.425, GG, 0.022, 0.001, (x, y), 2)
            for q in (0, pi):
                with group((x, y, 0), (0, 0, q)):
                    for k in (-1, 0, 1):
                        box((0.010, 0.010, 0.26 - 0.05 * abs(k)), (0.035 * k, -0.0865, 0.22), GG, 0.002)
    slab(L_ - 0.24, D - 0.24, 0.600, 0.740, MAH, 0.05, 0.006)
    slab(L_ - 0.232, D - 0.232, 0.630, 0.640, GG, 0.052, 0.002)
    for q in (0, pi):
        with group((0, 0, 0), (0, 0, q)):
            for x in (-0.55, 0.55):
                fan(x, 0.650, 0.080, -(D - 0.24) / 2, GG, 9, 0.008)
    box((L_ - 0.18, D - 0.18, 0.050), (0, 0, zt - 0.025), FELT, 0.002)
    # Bandes amb goma folrada, tallades a les troneres
    px, py = L_ / 2 - 0.125, D / 2 - 0.125
    for s in (-1, 1):
        for x0, x1 in ((-px + 0.065, -0.062), (0.062, px - 0.065)):
            y = s * (D / 2 - 0.065)
            box((x1 - x0 + 0.03, 0.118, 0.115), ((x0 + x1) / 2, y, zt - 0.012), MAH, 0.012)
            yy = s * (D / 2 - 0.122)
            xy([(x0 - 0.012, yy), (x1 + 0.012, yy), (x1 - 0.022, yy - s * 0.040), (x0 + 0.022, yy - s * 0.040)][::s], zt + 0.006, zt + 0.036, FELT, 0.006)
            for k in range(3):
                xx = x0 + (x1 - x0) * (k + 1) / 4
                xy([(xx - 0.012, y), (xx, y - 0.007), (xx + 0.012, y), (xx, y + 0.007)], zt + 0.0440, zt + 0.0468, IVORY)
        x = s * (L_ / 2 - 0.065)
        box((0.118, 2 * py - 0.10, 0.115), (x, 0, zt - 0.012), MAH, 0.012)
        xx = s * (L_ / 2 - 0.122)
        xy([(xx, -py + 0.052), (xx, py - 0.052), (xx - s * 0.040, py - 0.088), (xx - s * 0.040, -py + 0.088)][::-s], zt + 0.006, zt + 0.036, FELT, 0.006)
        for k in (-1, 0, 1):
            xy([(x - 0.007, k * 0.29), (x, k * 0.29 - 0.012), (x + 0.007, k * 0.29), (x, k * 0.29 + 0.012)], zt + 0.0440, zt + 0.0468, IVORY)
    for sx in (-1, 0, 1):
        for sy in (-1, 1):
            x = sx * (px + 0.015)
            y = sy * (py + (0.050 if sx == 0 else 0.015))
            turn([(0.054, -0.05), (0.074, -0.05), (0.078, 0.034), (0.074, 0.043), (0.058, 0.043), (0.054, 0.030), (0.054, -0.05)], GG, (x, y, zt + 0.005), segs=24)
            cyl(0.056, 0.006, (x, y, zt - 0.0005), "MAT_FnShadow", segs=24)
            turn([(0.050, 0), (0.060, -0.01), (0.056, -0.11), (0.030, -0.15), (0, -0.155)], "MAT_FnLeather", (x, y, zt - 0.04), segs=14)
    # Boles
    cols = ("MAT_RvPlasticYellow", "MAT_RvPlasticBlue", "MAT_RvPlasticRed", "MAT_FnVelvetGreen", "MAT_RvPlasticOrange", "MAT_RvPlasticGreen", "MAT_RvPlasticBlack")
    r, i = 0.0285, 0
    zc = zt + r
    for row in range(5):
        for k in range(row + 1):
            ball(r, (0.55 + row * r * 1.75, (k - row / 2) * r * 2.03, zc), cols[(3 * i + row) % 7] if not (row == 2 and k == 1) else cols[6], segs=12)
            i += 1
    tri = [(0.55 - 0.078, 0.0), (0.55 + 4 * r * 1.75 + 0.044, 0.196), (0.55 + 4 * r * 1.75 + 0.044, -0.196)]
    pipe([((tri[0][0] + tri[1][0]) / 2, 0.098, zt + 0.018)] + [(x, y, zt + 0.018) for x, y in (tri[1], tri[2], tri[0])] + [((tri[0][0] + tri[1][0]) / 2, 0.098, zt + 0.018)], 0.012, MAH, 0.05, 8, 4)
    ball(r, (-0.62, 0.05, zc), IVORY, segs=14)
    _cue((0.10, 0.36, zt + 0.012), (-1.0, 0.27, zt + 0.058))
    _cue((-0.25, -0.40, zt + 0.0125), (0.92, 0.10 - 0.52, zt + 0.0125), 1.17)
    box((0.022, 0.022, 0.020), (-0.90, 0.69, zt + 0.0545), "MAT_RvPlasticBlue", 0.003)


def _cue(tip, butt, ln=None):
    """Tac de billar entre la punta i la culata."""
    from mathutils import Vector
    a, b = Vector(tip), Vector(butt)
    d = (b - a).normalized()
    b = a + d * 1.38 if ln is None else b

    def at(t):
        return a + (b - a) * t
    pipe([at(0.012), at(0.62)], 0.0062, "MAT_RvBirch", 0, 10, 1, 0.0105)
    pipe([at(0.61), at(0.995)], 0.0108, EB, 0, 10, 1, 0.0145)
    pipe([at(0.605), at(0.625)], 0.0118, GG, 0, 10, 1)
    pipe([at(0.70), at(0.715)], 0.0125, IVORY, 0, 10, 1)
    pipe([at(0.985), at(1.0)], 0.0152, "MAT_FnRubber", 0, 10, 1)
    pipe([at(0.0), at(0.014)], 0.0064, IVORY, 0, 10, 1)


def cue_rack():
    """Taquera de paret amb sis tacs, comptador i guixos."""
    for w, h, d in ((0.62, 1.46, 0.022), (0.46, 1.58, 0.030)):
        box((w, d, h), (0, -d / 2 - 0.001, h / 2 - 0.73), MAH, 0.005)
        for s in (-1, 1):
            box((0.008, 0.006, h - 0.08), (s * (w / 2 - 0.018), -d - 0.002, h / 2 - 0.73), GG, 0.002)
    fan(0, 0.852, 0.13, -0.006, GG, 9, 0.024)
    box((0.60, 0.115, 0.035), (0, -0.060, -0.685), MAH, 0.006)
    box((0.606, 0.121, 0.009), (0, -0.060, -0.690), GG, 0.002)
    xs = (-0.235, -0.155, -0.075, 0.075, 0.155, 0.235)
    box((0.58, 0.062, 0.024), (0, -0.050, 0.46), MAH, 0.005)
    for i, x in enumerate(xs):
        ring(0.018, 0.0045, (x, -0.082, 0.46), GG, a=16, b=6)
        cyl(0.021, 0.008, (x, -0.082, -0.6655), FELT, segs=16)
        if i != 4:
            _cue((x, -0.079, 0.700 - 0.012 * i), (x, -0.082, -0.660), 1)
    box((0.115, 0.012, 0.30), (0, -0.036, 0.13), LAC, 0.003)
    for k in range(2):
        z = 0.20 - 0.14 * k
        pipe([(-0.046, -0.054, z), (0.046, -0.054, z)], 0.0025, GG, 0, 6, 1)
        for s in (-1, 1):
            box((0.005, 0.020, 0.012), (s * 0.048, -0.049, z), GG, 0.001)
        for i in range(5):
            x = -0.036 + 0.012 * i + (0.022 if i > 1 + k else 0)
            turn([(0.002, -0.0045), (0.009, -0.003), (0.009, 0.003), (0.002, 0.0045)], IVORY if k else "MAT_RvPlasticRed", (x, -0.054, z), (0, pi / 2, 0), segs=10)
    for x in (-0.03, 0.015):
        box((0.021, 0.021, 0.020), (x, -0.075, -0.658), "MAT_RvPlasticBlue", 0.003, (0, 0, x * 9))


_ = (cushion, sheet, xz, stack, textured, CHR, VR, M)

ASSETS = {
    "RV_CasinoRoulette": (roulette, "Taula de ruleta amb roda numerada, tapet i fitxes", "terra", ["casino", "art déco", "hotel", "vaixell"]),
    "RV_CasinoBlackjack": (blackjack, "Taula de blackjack amb cartes repartides i sabata; el crupier va a +Y", "terra", ["casino", "art déco", "hotel", "vaixell"]),
    "RV_CasinoCraps": (craps, "Taula de daus amb banyera folrada i passamans", "terra", ["casino", "art déco", "hotel"]),
    "RV_CasinoSlotMachine": (slot_machine, "Escurabutxaques mecànica amb palanca i tres rodets", "terra", ["casino", "art déco", "bar", "hotel"]),
    "RV_CasinoChipsCards": (chips_cards, "Fitxes, mà de cartes, daus i copa", "sobretaula", ["casino", "bar", "saló"]),
    "RV_CasinoBilliardTable": (billiard, "Billar de troneres amb boles, triangle i dos tacs", "terra", ["casino", "bar", "mansió", "saló"]),
    "RV_CasinoCueRack": (cue_rack, "Taquera de paret amb tacs i comptador, z = 0 al centre", "paret", ["casino", "bar", "mansió"]),
}
