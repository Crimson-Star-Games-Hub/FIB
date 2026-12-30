"""Cuina: aparells i mobles grans (l'atuell i els estris petits són a res_cuina_b)."""
from math import cos, pi, radians, sin, tau
from random import Random

from furn_lib import ball, bar, bottle, box, cushion, cyl, group, knob, pipe, ring, sheet, turn
from res_cuina_lib import (BAK, BRASS, CHEESE, CHR, DARK, FAT, FRONT, GLASS, IRON, L, MEAT, OAK, PAPER, PINE, PORC, ZINC, band, board, curtain, cut, egg, fewer,
                           hinges, jar, knife, leaf_door, plate, rr, slab, teacup, tin, vessel, worm)

FAMILY = "cuina"
CAST, NICKEL = "MAT_RvCastIron", "MAT_FnSteel"


def _round_plate(x, y, z, r):
    """Fogó de cèrcols concèntrics amb el forat del ganxo."""
    prof = [(0, 0)]
    for k in (0.32, 0.55, 0.78, 1.0):
        prof += [(r * k - 0.004, 0), (r * k - 0.002, -0.0025), (r * k, 0)] if k < 1 else [(r, 0), (r * 1.01, -0.006)]
    turn([(a, b + 0.004) for a, b in prof], CAST, (x, y, z), segs=30, angle=20)
    box((0.026, 0.009, 0.002), (x + r * 0.13, y, z + 0.0046), DARK, 0)


def _kettle_small(x, y, z, mat, k=1.0):
    with group((x, y, z), (0, 0, 0.5), k):
        turn([(0, 0), (0.090, 0), (0.100, 0.008), (0.104, 0.045), (0.088, 0.100), (0.052, 0.128), (0.050, 0.134), (0, 0.134)], mat, segs=28, angle=60, smooth=2)
        turn([(0, 0.133), (0.049, 0.133), (0.040, 0.144), (0.010, 0.150), (0.008, 0.156), (0.013, 0.164), (0.008, 0.170), (0, 0.171)], mat, segs=20, angle=60)
        worm([(0.085, 0, 0.045, 0.021), (0.125, 0, 0.070, 0.016), (0.145, 0, 0.110, 0.011), (0.165, 0, 0.132, 0.010)], mat, 10, 3)
        pipe([(-0.062, 0, 0.116), (-0.075, 0, 0.20), (0.070, 0, 0.215), (0.062, 0, 0.116)], 0.0045, NICKEL, 0.05, 8, 4)
        turn([(0, -0.045), (0.008, -0.045), (0.011, 0), (0.008, 0.045), (0, 0.045)], "MAT_FnWalnut", (0, 0, 0.2075), (0, pi / 2 - 0.105, 0), 12, 60)


def coal_range(enamel=False):
    """Cuina econòmica: fogons de cèrcols, llar, forn, dipòsit d'aigua i tub."""
    face = "MAT_FnEnamel" if enamel else CAST
    w, d, zb, zt = 1.02, 0.58, 0.17, 0.79
    o = slab(w, d, 0.02, [(zb, 0.012), (zb + 0.012, 0), (zt, 0)], CAST, n=3)
    if enamel:
        cut(o, [L.box((0.21, 0.30, 0.165), (-0.335, -0.17, 0.625), mat_name=CAST, bevel=0.0)])
    # Sòcol motllurat i potes corbades de fosa
    slab(w + 0.03, d + 0.03, 0.028, [(zb - 0.022, 0.012), (zb - 0.014, 0), (zb + 0.004, 0), (zb + 0.016, 0.010)], CAST, n=3)
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * (w / 2 - 0.06), sy * (d / 2 - 0.06)
            worm([(x, y, zb - 0.01, 0.040), (x + sx * 0.022, y + sy * 0.020, 0.115, 0.034), (x + sx * 0.012, y + sy * 0.010, 0.055, 0.018), (x + sx * 0.030, y + sy * 0.027, 0.018, 0.022), (x + sx * 0.034, y + sy * 0.03, 0.0, 0.020)], CAST, 12, 4, floor=0.0)
    # Taula de fosa i barana niquelada
    slab(w + 0.07, d + 0.05, 0.035, [(zt - 0.004, 0.012), (zt + 0.004, 0), (zt + 0.024, 0), (zt + 0.030, 0.006)], CAST, n=4)
    top = zt + 0.030
    for x, y, r in ((-0.34, -0.12, 0.112), (-0.34, 0.135, 0.085), (-0.06, -0.10, 0.100)):
        _round_plate(x, y, top, r)
    y = -d / 2 - 0.075
    pipe([(-w / 2 - 0.02, y, zt - 0.005), (w / 2 + 0.02, y, zt - 0.005)], 0.010, BRASS if not enamel else CHR, 0, 12, 1)
    for x in (-w / 2 + 0.03, 0.02, w / 2 - 0.03):
        pipe([(x, -d / 2 + 0.01, zt - 0.03), (x, y + 0.01, zt - 0.03), (x, y, zt - 0.005)], 0.008, CAST, 0.02, 8, 3)
        ball(0.0145, (x, y, zt - 0.005), BRASS if not enamel else CHR, segs=10)
    for s in (-1, 1):
        ball(0.017, (s * (w / 2 + 0.025), y, zt - 0.005), BRASS if not enamel else CHR, segs=12)
    # Dipòsit d'aigua calenta amb tapa de llautó i aixeta
    slab(0.17, 0.42, 0.02, [(top - 0.002, 0), (top + 0.012, 0), (top + 0.018, 0.008), (top + 0.020, 0.03)], BRASS, (0.40, 0.0, 0), n=3)
    pipe([(0.37, 0, top + 0.018), (0.37, 0, top + 0.040), (0.43, 0, top + 0.040), (0.43, 0, top + 0.018)], 0.005, BRASS, 0.014, 8, 3)
    f = -d / 2

    def latch(x, z, s):
        box((0.045, 0.014, 0.016), (x, f - 0.031, z), NICKEL, 0.004)
        knob(x - s * 0.012, f - 0.036, z, 0.013, PORC if enamel else BRASS)

    # Llar, cendrer, forn i portella del dipòsit
    aj = 1.15 if enamel else 0.0
    leaf_door(-0.335, 0.625, 0.235, 0.185, f, face, -1, aj, panel=not enamel)
    if not enamel:
        latch(-0.245, 0.625, 1)
        with group((-0.345, f - 0.018, 0.625), FRONT):
            turn([(0, 0), (0.040, 0), (0.042, 0.003), (0.036, 0.007), (0.010, 0.009), (0.008, 0.016), (0, 0.017)], NICKEL, segs=24)
            for i in range(6):
                a = tau * i / 6
                box((0.018, 0.006, 0.002), (0.023 * cos(a), 0.023 * sin(a), 0.0082), DARK, 0, (0, 0, a))
    else:
        for i, (dx, r) in enumerate(((-0.045, 0.026), (0.02, 0.033), (0.065, 0.022))):
            pipe([(-0.335 + dx, -0.285 + 0.02 * i, 0.575 + r * 0.9 + 0.012 * i), (-0.335 + dx * 0.6, -0.05, 0.575 + r + 0.01)], r, "MAT_RvWoodBurnt" if i != 1 else "MAT_RvBarkBrown", 0, 9, 1)
        for i in range(7):
            pipe([(-0.42 + 0.028 * i, f + 0.01, 0.553), (-0.42 + 0.028 * i, -0.05, 0.553)], 0.006, CAST, 0, 6, 1)
    hinges(-0.335 - 0.122, f - 0.012, (0.575, 0.675), NICKEL, 0.030)
    leaf_door(-0.335, 0.375, 0.235, 0.215, f, face, -1, 0, panel=not enamel)
    latch(-0.245, 0.385, 1)
    hinges(-0.335 - 0.122, f - 0.012, (0.315, 0.435), NICKEL, 0.030)
    for i in range(4):
        box((0.10, 0.004, 0.007), (-0.345, f - 0.0225 if enamel else f - 0.0165, 0.335 + 0.016 * i), DARK, 0)
    leaf_door(0.045, 0.475, 0.44, 0.44, f, face, 1, 0)
    latch(-0.140, 0.475, -1)
    hinges(0.045 + 0.225, f - 0.012, (0.34, 0.61), NICKEL, 0.045)
    with group((0.045, f - 0.019, 0.475), FRONT):
        turn([(0, 0), (0.052, 0), (0.054, 0.004), (0.048, 0.008), (0.046, 0.005), (0, 0.005)], NICKEL, segs=28)
        turn([(0, 0.0065), (0.043, 0.0065), (0.043, 0.004), (0, 0.004)], PAPER, segs=24)
        for i in range(9):
            a = radians(-40 + 32.5 * i)
            box((0.009, 0.0018, 0.001), (0.035 * cos(a), 0.035 * sin(a), 0.0068), "MAT_FnInk", 0, (0, 0, a))
        box((0.034, 0.0028, 0.0012), (0.010, 0.010, 0.0085), "MAT_FnRed", 0, (0, 0, 0.8))
    leaf_door(0.40, 0.475, 0.20, 0.44, f, face, 1, 0)
    pipe([(0.40, f - 0.010, 0.33), (0.40, f - 0.065, 0.33), (0.40, f - 0.070, 0.295)], 0.009, BRASS, 0.02, 10, 3)
    cyl(0.014, 0.022, (0.40, f - 0.045, 0.334), BRASS, FRONT, 12, 0.003)
    box((0.044, 0.007, 0.012), (0.40, f - 0.045, 0.358), BRASS, 0.003)
    pipe([(0.40, f - 0.045, 0.335), (0.40, f - 0.045, 0.356)], 0.005, BRASS, 0, 8, 1)
    # Respatller amb prestatge i tub de fum amb clau
    if enamel:
        slab(w + 0.04, 0.34, 0.03, [(d / 2 + 0.002, 0), (d / 2 - 0.018, 0), (d / 2 - 0.022, 0.004)], face, (0, 0, top + 0.165), axis="y")
        for i in range(2):
            pipe([(-w / 2 + 0.03, d / 2 - 0.02, top + 0.29 - 0.03 * i), (-w / 2 + 0.03, d / 2 - 0.13 + 0.06 * i, top + 0.29 - 0.03 * i), (w / 2 - 0.30, d / 2 - 0.13 + 0.06 * i, top + 0.29 - 0.03 * i), (w / 2 - 0.30, d / 2 - 0.02, top + 0.29 - 0.03 * i)], 0.006, CHR, 0.03, 8, 3)
    px, py = 0.17, 0.145
    turn([(0.0, 0), (0.092, 0), (0.092, 0.010), (0.076, 0.022), (0.0, 0.022)], CAST, (px, py, top - 0.001), segs=28)
    turn([(0, 0.01), (0.066, 0.01), (0.066, 0.56), (0.071, 0.565), (0.071, 0.605), (0.066, 0.61), (0.066, 1.33), (0, 1.33)], "MAT_FnSootSteel", (px, py, top), segs=26)
    pipe([(px - 0.03, py - 0.075, top + 0.33), (px - 0.03, py - 0.10, top + 0.33), (px + 0.03, py - 0.10, top + 0.33), (px + 0.03, py - 0.075, top + 0.33)], 0.004, NICKEL, 0.01, 6, 3)
    pipe([(px, py - 0.06, top + 0.33), (px, py - 0.10, top + 0.33)], 0.004, NICKEL, 0, 6, 1)
    _kettle_small(-0.34, 0.135, top + 0.0062, "MAT_FnCopper" if not enamel else "MAT_RvPaintMaroon", 0.95)
    if not enamel:
        # Ganxo dels cèrcols i pala de la cendra penjats de la barana
        for x, l in ((-0.40, 0.27), (-0.30, 0.31)):
            pipe([(x, y, zt + 0.006), (x, y - 0.013, zt - 0.005), (x, y - 0.004, zt - l)], 0.0045, IRON, 0.012, 6, 3)
        slab(0.075, 0.11, 0.015, [(0, 0), (0.003, 0)], IRON, (-0.30, y - 0.004, zt - l - 0.05), axis="y")


def _star_burner(x, y, z, r):
    turn([(0, 0), (r * 1.55, 0), (r * 1.60, -0.001), (r * 1.62, 0.002), (r * 1.52, 0.004), (r * 0.8, 0.002), (r * 0.72, 0.014), (r * 0.80, 0.016), (r * 0.80, 0.022), (r * 0.6, 0.027), (0, 0.027)], IRON, (x, y, z), segs=24, angle=35)


def _grid(x, y, z, w, d):
    """Graella de vareta amb quatre dits."""
    h = z + 0.036
    a, b = w / 2, d / 2
    pipe([(x - a, y, h), (x - a, y - b, h), (x + a, y - b, h), (x + a, y + b, h), (x - a, y + b, h), (x - a, y - 0.001, h)], 0.0042, IRON, 0.03, 7, 3)
    for i in range(4):
        t = tau * i / 4
        u = (cos(t) * a, sin(t) * b)
        pipe([(x + u[0], y + u[1], h), (x + u[0] * 0.30, y + u[1] * 0.30, h)], 0.0042, IRON, 0, 7, 1)
    for sx in (-1, 1):
        for sy in (-1, 1):
            pipe([(x + sx * (a - 0.009), y + sy * (b - 0.009), h), (x + sx * (a - 0.009), y + sy * (b - 0.009), z - 0.001)], 0.004, IRON, 0, 6, 1)


def gas_sixties(open_=False):
    """Fogons dels seixanta: tapa aixecada, forn amb visor i calaix escalfaplats."""
    col, w, d = ("MAT_RvPaintMint" if not open_ else "MAT_RvPaintCream"), 0.62, 0.56
    for sx in (-1, 1):
        for sy in (-1, 1):
            pipe([(sx * 0.235, sy * 0.20, 0.13), (sx * 0.27, sy * 0.235, 0.0)], 0.019, BAK, 0, 14, 1, 0.011)
    o = slab(w, d, 0.035, [(0.115, 0.01), (0.125, 0), (0.80, 0), (0.806, 0.004)], col, n=5)
    if open_:
        cut(o, [L.box((0.49, 0.42, 0.33), (0, -0.12, 0.505), mat_name=col, bevel=0.0)])
    f = -d / 2
    slab(w + 0.024, d + 0.024, 0.04, [(0.803, 0.008), (0.810, 0), (0.838, 0), (0.846, 0.006), (0.846, 0.022), (0.838, 0.032)], "MAT_FnEnamel", n=5)
    for x, y, r in ((-0.145, -0.115, 0.036), (0.145, -0.115, 0.046), (-0.145, 0.125, 0.046), (0.145, 0.125, 0.030)):
        _star_burner(x, y, 0.839, r)
        _grid(x, y, 0.8385, 0.262, 0.215)
    # Tapa esmaltada, aixecada contra la paret
    with group((0, d / 2 - 0.004, 0.853), (radians(97), 0, 0)):
        slab(w + 0.012, d - 0.03, 0.035, [(-0.004, 0.012), (-0.004, 0.003), (0.0, 0), (0.016, 0), (0.021, 0.006)], col, (0, (d - 0.03) / 2, 0), n=5)
        box((0.10, 0.018, 0.010), (0, d - 0.030, 0.008), CHR, 0.004)
    for s in (-1, 1):
        cyl(0.010, 0.05, (s * 0.22, d / 2 + 0.001, 0.853), CHR, (0, pi / 2, 0), 12, 0.002)
    # Tauler inclinat de comandaments
    with group((0, f - 0.002, 0.752), (radians(-10), 0, 0)):
        slab(w - 0.012, 0.092, 0.012, [(0.012, 0), (-0.014, 0), (-0.018, 0.004)], "MAT_FnEnamel", axis="y", n=3)
        for i in range(5):
            x = -0.235 + 0.095 * i
            with group((x, -0.0175, 0), FRONT):
                turn([(0.0, -0.002), (0.028, -0.002), (0.028, 0.002), (0, 0.002)], CHR, segs=22)
                turn([(0, 0.001), (0.022, 0.001), (0.0225, 0.012), (0.019, 0.019), (0, 0.020)], BAK, segs=18)
                with group((0, 0, 0.022), (0, 0, (0, 0.6, 0, -0.5, 1.2)[i])):
                    box((0.009, 0.040, 0.010), (0, 0, 0), BAK, 0.003)
                    box((0.002, 0.014, 0.001), (0, 0.011, 0.0054), PAPER, 0)
        turn([(0, 0), (0.030, 0), (0.030, 0.006), (0.026, 0.009), (0.025, 0.006), (0, 0.006)], CHR, (0.255, -0.0175, 0), FRONT, 24)
        turn([(0, 0.005), (0.0245, 0.005), (0.0245, 0.0072), (0, 0.0072)], PAPER, (0.255, -0.0175, 0), FRONT, 20)
        box((0.002, 0.001, 0.018), (0.255, -0.0252, 0.005), "MAT_FnInk", 0)

    def oven():
        slab(0.31, 0.165, 0.035, [(-0.020, 0), (-0.028, 0), (-0.030, 0.004), (-0.030, 0.014), (-0.0235, 0.018)], CHR, (0, 0, 0.0), axis="y")
        slab(0.29, 0.145, 0.028, [(-0.018, 0), (-0.0275, 0)], "MAT_RvGlassSmoke", axis="y")
        for s in (-1, 1):
            pipe([(s * 0.215, -0.018, 0.155), (s * 0.215, -0.058, 0.155)], 0.008, CHR, 0, 8, 1)
        pipe([(-0.245, -0.060, 0.155), (0.245, -0.060, 0.155)], 0.0105, CHR, 0, 12, 1)
    y0 = f - 0.001
    if not open_:
        with group((0, y0, 0.50)):
            slab(0.57, 0.38, 0.022, [(0, 0), (-0.021, 0), (-0.026, 0.005)], col, axis="y", n=4)
            oven()
        # Drap de cuina penjat del tirador
        sheet(lambda u, v: (-0.16 + 0.15 * u + 0.004 * sin(v * 9), y0 - 0.060 - 0.0135 * cos(pi * min(1, max(0, (v - 0.36) / 0.10))) + 0.004 * sin(u * 16) * abs(v - 0.41) * 2,
                            0.655 + 0.0135 * sin(pi * min(1, max(0, (v - 0.36) / 0.10))) - (0.20 * (0.36 - v) / 0.36 if v < 0.36 else (0.25 * (v - 0.46) / 0.54 if v > 0.46 else 0))), 12, 22, 0.0025, "MAT_FnCheck")
    else:
        with group((0, y0, 0.31), (radians(84), 0, 0)):
            with group((0, 0, 0.19)):
                slab(0.57, 0.38, 0.022, [(0, 0), (-0.021, 0), (-0.026, 0.005)], col, axis="y", n=4)
                slab(0.46, 0.29, 0.02, [(0.004, 0.004), (-0.004, 0)], NICKEL, axis="y", n=3)
                oven()
        for z in (0.44, 0.555):
            for i in range(11):
                pipe([(-0.215 + 0.043 * i, f + 0.02, z), (-0.215 + 0.043 * i, 0.07, z)], 0.0026, CHR, 0, 5, 1)
            for yy in (f + 0.022, 0.06):
                pipe([(-0.243, yy, z), (0.243, yy, z)], 0.0036, CHR, 0, 6, 1)
        # Font de forn amb un rostit oblidat
        slab(0.30, 0.20, 0.03, [(0.446, 0.02), (0.452, 0.012), (0.492, 0), (0.492, 0.005), (0.456, 0.018)], "MAT_FnEnamelBlue", (0, -0.10, 0))
        ball(0.075, (0.0, -0.10, 0.485), "MAT_FnStain", (1.25, 0.8, 0.5), 14)
    slab(0.57, 0.135, 0.02, [(0, 0), (-0.019, 0), (-0.024, 0.005)], col, (0, y0, 0.215), axis="y", n=4)
    slab(0.20, 0.022, 0.010, [(-0.010, 0), (-0.032, 0), (-0.038, 0.004)], CHR, (0, y0, 0.225), axis="y", n=3)
    # Tub del gas pel darrere
    pipe([(0.2, d / 2 - 0.02, 0.30), (0.2, d / 2 + 0.028, 0.30), (0.24, d / 2 + 0.03, 0.02)], 0.008, "MAT_FnRubber", 0.04, 8, 4)


def _wire_shelf(z, w, y0, y1, x0=0.0):
    pipe([(x0 - w / 2, y0, z), (x0 + w / 2, y0, z)], 0.0042, CHR, 0, 6, 1)
    pipe([(x0 - w / 2, y1, z), (x0 + w / 2, y1, z)], 0.0042, CHR, 0, 6, 1)
    n = 13
    for i in range(n):
        x = x0 - w / 2 + 0.012 + (w - 0.024) * i / (n - 1)
        pipe([(x, y0, z + 0.0015), (x, y1, z + 0.0015)], 0.0024, CHR, 0, 5, 1)


def fridge_fifties(open_=False):
    """Nevera dels cinquanta de dos tons, ventruda, amb palanca de caixa forta."""
    col = "MAT_RvPaintSky" if not open_ else "MAT_FnEnamel"
    W, H, zc, R = 0.70, 1.34, 0.835, 0.13
    lv = [(0.32, 0.05), (0.31, 0.02), (0.285, 0), (-0.20, 0), (-0.21, 0.004)]
    if open_:
        slab(W, H, R, lv + [(-0.21, 0.050), (-0.20, 0.055), (0.24, 0.060)], col, (0, 0, zc), axis="y", n=8)
        slab(W - 0.104, H - 0.104, R - 0.05, [(0.2375, 0.010), (-0.19, 0.008), (-0.19, 0), (-0.2115, 0), (-0.2115, 0.012), (-0.20, 0.012), (0.232, 0.016)], "MAT_RvPlasticWhite", (0, 0, zc), axis="y", n=8)
    else:
        slab(W, H, R, lv, col, (0, 0, zc), axis="y", n=8)
    # Sòcol estret amb reixeta i potes tornejades
    slab(W - 0.08, 0.46, 0.05, [(0.085, 0), (0.20, 0)], "MAT_FnBlack", (0, 0.045, 0))
    for i in range(5):
        box((0.40, 0.006, 0.006), (0, -0.187, 0.105 + 0.013 * i), CHR, 0.002)
    for sx in (-1, 1):
        for sy in (-0.12, 0.21):
            turn([(0, 0), (0.026, 0), (0.028, 0.008), (0.016, 0.030), (0.022, 0.09), (0, 0.09)], CHR, (sx * 0.26, sy, 0), segs=14)
    slab(W - 0.06, H - 0.06, R - 0.03, [(-0.206, 0), (-0.222, 0)], "MAT_FnRubber", (0, 0, zc), axis="y", n=8) if not open_ else None

    def door():
        dome = [(-0.222, 0.006), (-0.226, 0), (-0.262, 0), (-0.280, 0.010), (-0.293, 0.035), (-0.302, 0.085), (-0.307, 0.17)]
        slab(W, H, R, dome, col, (0, 0, zc), axis="y", n=8, angle=60)
        # Quilla cromada central, escut i palanca
        slab(0.030, 0.62, 0.014, [(-0.300, 0), (-0.311, 0), (-0.316, 0.006)], CHR, (-0.02, 0, zc - 0.05), axis="y", n=4)
        board([(a - 0.02, zc + 0.40 + b) for a, b in ((-0.11, 0.036), (0, -0.010), (0.11, 0.036), (0.092, 0.006), (0, -0.040), (-0.092, 0.006))], -0.298, -0.313, CHR)
        slab(0.070, 0.15, 0.022, [(-0.288, 0), (-0.312, 0), (-0.318, 0.006)], CHR, (0.285, 0, zc + 0.12), axis="y", n=5)
        worm([(0.285, -0.312, zc + 0.14, 0.018), (0.280, -0.350, zc + 0.145, 0.017), (0.262, -0.362, zc + 0.08, 0.015), (0.245, -0.358, zc - 0.03, 0.012), (0.240, -0.350, zc - 0.09, 0.013), (0.239, -0.348, zc - 0.105, 0.007)], CHR, 12, 4)
        for z in (zc - 0.48, zc + 0.48):
            cyl(0.013, 0.085, (-W / 2 - 0.006, -0.236, z), CHR, segs=12, bevel=0.003)
        if open_:
            slab(W - 0.09, H - 0.09, R - 0.04, [(-0.224, 0), (-0.206, 0), (-0.200, 0.010), (-0.214, 0.045)], "MAT_RvPlasticWhite", (0, 0, zc), axis="y", n=8)
            slab(W - 0.075, H - 0.075, R - 0.035, [(-0.2245, 0), (-0.212, 0.0), (-0.212, 0.016), (-0.2240, 0.016)], "MAT_FnRubber", (0, 0, zc), axis="y", n=8)
            for z, items in ((0.42, 3), (0.80, 2), (1.12, 1)):
                slab(0.50, 0.085, 0.02, [(0, 0), (0.05, 0), (0.05, 0.004), (0.006, 0.006)], "MAT_RvPlasticWhite", (0, -0.168, z), n=3)
                pipe([(-0.25, -0.206, z + 0.075), (-0.25, -0.127, z + 0.075), (0.25, -0.127, z + 0.075), (0.25, -0.206, z + 0.075)], 0.004, CHR, 0.02, 6, 3)
                if items == 3:
                    for i, m in enumerate((PORC, "MAT_FnGlassGreen", PORC)):
                        turn([(0, 0), (0.036, 0), (0.038, 0.01), (0.038, 0.15), (0.020, 0.20), (0.019, 0.235), (0, 0.235)], m, (-0.15 + 0.11 * i, -0.166, z + 0.007), segs=16, angle=60)
                        cyl(0.021, 0.012, (-0.15 + 0.11 * i, -0.166, z + 0.243), CHR if m == PORC else "MAT_FnRed", segs=14)
                elif items == 2:
                    jar(-0.10, -0.166, z + 0.007, 0.034, 0.10, "MAT_FnOnion")
                    jar(0.0, -0.166, z + 0.007, 0.030, 0.12, "MAT_FnYellow", cloth=None)
                else:
                    for i in range(5):
                        egg((-0.16 + 0.056 * i, -0.166, z + 0.035), "MAT_RvIvory" if i % 2 else FAT)
    if not open_:
        door()
        return
    with group((-W / 2 - 0.006, -0.236, 0), (0, 0, -1.75)):
        with group((W / 2 + 0.006, 0.236, 0)):
            door()
    # Congelador, lleixes, calaix i menjar
    slab(0.40, 0.17, 0.02, [(0.20, 0), (-0.125, 0), (-0.125, 0.006), (0.19, 0.008)], "MAT_RvAluminium", (0, 0, 1.345), axis="y", n=3)
    with group((0, -0.128, 1.262), (radians(38), 0, 0)):
        slab(0.40, 0.16, 0.02, [(0, 0), (-0.007, 0)], "MAT_RvAluminium", (0, 0, 0.082), axis="y", n=3)
        box((0.09, 0.014, 0.012), (0, -0.012, 0.135), CHR, 0.004)
    for z in (0.52, 0.80, 1.06):
        _wire_shelf(z, 0.575, -0.165, 0.215)
    slab(0.52, 0.32, 0.03, [(0.262, 0.02), (0.27, 0.012), (0.42, 0), (0.42, 0.006), (0.274, 0.018)], "MAT_RvGlassMilk", (0, 0.02, 0))
    for i in range(6):
        ball(0.036, (-0.18 + 0.072 * i, -0.04 + 0.03 * (i % 2), 0.395), ("MAT_FnLemon", "MAT_RvFlowerRed", "MAT_RvLeafYoung")[i % 3], (1.1, 1, 0.95), 10)
    s = 0.8035 + 0.001
    vessel([(0.085, 0), (0.092, 0.006), (0.095, 0.10), (0.100, 0.104)], 0.004, "MAT_FnEnamelBlue", (-0.15, 0.0, s), segs=24)
    turn([(0, 0.075), (0.092, 0.075), (0.092, 0.070), (0, 0.070)], "MAT_FnStain", (-0.15, 0, s), segs=22)
    plate(0.08, -0.05, s, 0.10)
    with group((0.08, -0.05, s + 0.007), (0, 0, 0.6)):
        board([(-0.06, 0), (0.05, 0.0), (0.05, 0.045), (-0.055, 0.052)], -0.035, 0.035, CHEESE)
    bottle(0.225, 0.02, s, 0.036, 0.24, "MAT_FnGlassAmber")
    s = 1.0645
    slab(0.20, 0.11, 0.02, [(0, 0.008), (0.05, 0), (0.054, 0.006), (0.058, 0.012), (0.062, 0.05)], "MAT_RvGlassMilk", (-0.15, -0.02, s))
    for i in range(3):
        worm([(0.03 + 0.045 * i, -0.13, s + 0.017, 0.006), (0.032 + 0.045 * i, -0.10, s + 0.017, 0.016), (0.035 + 0.045 * i, 0.0, s + 0.017, 0.0165), (0.03 + 0.045 * i, 0.06, s + 0.017, 0.006)], MEAT, 9, 3)
    s = 0.5245
    slab(0.22, 0.16, 0.03, [(0, 0.03), (0.006, 0.02), (0.045, 0), (0.045, 0.004), (0.010, 0.024)], PORC, (0.12, -0.02, s))
    for i in range(3):
        cushion((0.15, 0.085, 0.022), (0.12, -0.02, s + 0.026 + 0.014 * i), MEAT, 0.3, (0.12, 0.05, 0.4 * i - 0.3), 0.011, 0.004, 7, seed=i)
    vessel([(0.05, 0), (0.075, 0.03), (0.085, 0.065)], 0.004, "MAT_FnGlaze", (-0.15, 0.0, s), segs=22, smooth=3)
    for i in range(5):
        ball(0.024, (-0.15 + 0.034 * cos(i * 1.3), 0.034 * sin(i * 1.3), s + 0.060), "MAT_FnAubergine", segs=8)
    fewer(RvPlasticWhite="FnEnamel", FnPorcelain="FnEnamel", FnInk="FnBlack", FnBakelite="FnBlack", FnRubber="FnBlack", RvAluminium="FnZinc", RvFlowerRed="FnRed", FnYellow="FnLemon",
          FnGlaze="FnEnamelBlue", FnAubergine="FnStain", RvIvory="RvFat", FnOnion="RvCheese", RvGlassMilk="FnGlassClear")


def ice_box():
    """Nevera de gel: moble de roure folrat de zinc, porta del gel mig oberta."""
    w, d, z0, h = 0.88, 0.50, 0.13, 1.12
    zc = z0 + h / 2
    slab(w, d, 0.012, [(z0, 0), (z0 + h, 0)], OAK, n=2)
    o = None
    from furn_lib import P
    o = P[-1]
    cut(o, [L.box((0.345, 0.36, 0.42), (-0.225, -0.12, z0 + h - 0.27), mat_name=OAK, bevel=0.0)])
    # Folre de zinc de la cambra del gel i barra
    slab(0.350, 0.425, 0.006, [(0.056, 0.004), (-0.2485, 0.004), (-0.2485, 0.008), (0.050, 0.008)], ZINC, (-0.225, 0, z0 + h - 0.27), axis="y", n=1)
    zi = z0 + h - 0.46
    cushion((0.24, 0.20, 0.24), (-0.225, -0.10, zi + 0.125), "MAT_FnGlassWater", 0.05, (0.03, 0.02, 0.12), 0.022, 0.008, 9)
    for i in range(4):
        box((0.33, 0.022, 0.010), (-0.225, -0.20 + 0.07 * i, zi - 0.004), OAK, 0.002)
    f = -d / 2
    # Bastidor de travessers davant, cornisa i sòcol motllurat
    slab(w + 0.05, d + 0.045, 0.02, [(z0 + h - 0.010, 0.022), (z0 + h, 0.018), (z0 + h + 0.018, 0.004), (z0 + h + 0.026, 0), (z0 + h + 0.044, 0), (z0 + h + 0.050, 0.006)], OAK, n=3)
    slab(w + 0.035, d + 0.03, 0.02, [(z0 - 0.022, 0), (z0 + 0.030, 0), (z0 + 0.042, 0.012)], OAK, n=3)
    for sx in (-1, 1):
        for sy in (-1, 1):
            turn([(0, 0), (0.018, 0), (0.022, 0.012), (0.034, 0.045), (0.036, 0.070), (0.024, 0.088), (0.034, 0.098), (0.034, 0.112), (0, 0.112)], OAK, (sx * (w / 2 - 0.05), sy * (d / 2 - 0.05), 0), segs=18, angle=50)

    def hw(x, z, s, hh=0.05):
        """Tancador de llautó: placa, palanca i pany."""
        slab(0.036, 0.075, 0.008, [(-0.018, 0), (-0.026, 0), (-0.028, 0.002)], BRASS, (x, 0, z), axis="y", n=3)
        worm([(x, -0.026, z + 0.018, 0.008), (x, -0.045, z + 0.014, 0.008), (x + s * 0.004, -0.050, z - 0.015, 0.0065), (x + s * 0.010, -0.044, z - 0.045, 0.008), (x + s * 0.011, -0.043, z - 0.052, 0.004)], BRASS, 9, 3)

    def strap(x, z, s):
        """Frontissa de pala amb tres cargols."""
        board([(x, z - 0.018), (x + s * 0.06, z - 0.016), (x + s * 0.085, z), (x + s * 0.06, z + 0.016), (x, z + 0.018)], -0.0205, -0.0255, BRASS)
        for i in range(3):
            cyl(0.0038, 0.003, (x + s * (0.018 + 0.022 * i), -0.026, z), "MAT_FnSteel", FRONT, 8)

    top_z, low_z = z0 + h - 0.27, z0 + 0.32
    leaf_door(-0.225, top_z, 0.395, 0.46, f, OAK, -1, 1.0, extra=lambda: (hw(0.165, 0.0, -1), strap(-0.1975, 0.15, 1), strap(-0.1975, -0.15, 1),
              slab(0.34, 0.405, 0.01, [(0.0, 0), (0.014, 0.004), (0.017, 0.012)], ZINC, axis="y", n=2)))
    leaf_door(-0.225, low_z, 0.395, 0.50, f, OAK, -1, 0, extra=lambda: (hw(0.165, 0.04, -1), strap(-0.1975, 0.17, 1), strap(-0.1975, -0.17, 1)))
    leaf_door(0.205, zc + 0.012, 0.425, 1.0, f, OAK, 1, 0, extra=lambda: (hw(-0.180, 0.05, 1), strap(0.2125, 0.36, -1), strap(0.2125, -0.36, -1)))
    for z in (top_z - 0.15, top_z + 0.15, low_z - 0.17, low_z + 0.17):
        cyl(0.007, 0.046, (-0.4245, f - 0.021, z), BRASS, segs=10)
    for z in (zc + 0.372, zc - 0.348):
        cyl(0.007, 0.046, (0.4195, f - 0.021, z), BRASS, segs=10)
    slab(0.17, 0.055, 0.02, [(-0.010, 0), (-0.0235, 0), (-0.025, 0.002)], BRASS, (0.205, f + 0.001, zc + 0.35), axis="y", n=4)
    # Safata d'esmalt que recull l'aigua del desgel
    pipe([(-0.10, 0.0, z0), (-0.10, 0.0, 0.075)], 0.008, ZINC, 0, 8, 1)
    vessel([(0.13, 0), (0.15, 0.006), (0.165, 0.045), (0.172, 0.047)], 0.003, "MAT_FnEnamel", (-0.10, -0.02, 0.0), segs=30)
    turn([(0, 0.020), (0.150, 0.020), (0.150, 0.024), (0, 0.024)], "MAT_FnGlassWater", (-0.10, -0.02, 0), segs=26)


def marble_sink():
    """Pica de marbre sobre dos pilars arrebossats, amb escorredor i cortineta."""
    w, d, zt = 1.20, 0.54, 0.86
    for x in (-0.56, 0.52):
        cushion((0.12, 0.46, 0.68), (x, 0.03, 0.34), "MAT_RvPlasterWhite", 0.0, (0, 0, 0), 0.012, 0.004, 5, seed=int(x * 10))
    # Bloc buidat: cubeta i escorredor estriat
    o = slab(w, d, 0.022, [(zt - 0.185, 0.02), (zt - 0.165, 0), (zt - 0.010, 0), (zt - 0.003, 0.003), (zt, 0.010)], "MAT_RvMarbleWhite", n=3)
    tool = slab(0.60, 0.40, 0.06, [(zt - 0.150, 0.03), (zt - 0.135, 0.008), (zt + 0.05, 0)], "MAT_RvMarbleWhite", (-0.24, -0.01, 0), n=6)
    from furn_lib import P
    P.remove(tool)
    t2 = [L.box((0.36, 0.012, 0.012), (0.30, -0.17 + 0.046 * i, zt - 0.001), (0, -0.012, 0), mat_name="MAT_RvMarbleWhite", bevel=0.0) for i in range(8)]
    cut(o, [tool] + t2)
    L._shade(o, 35)
    turn([(0, 0), (0.034, 0), (0.034, 0.003), (0.024, 0.004), (0.020, 0.001), (0, 0.001)], BRASS, (-0.24, -0.01, zt - 0.1505), segs=20)
    for a in (0, pi / 2):
        box((0.044, 0.004, 0.003), (-0.24, -0.01, zt - 0.1475), BRASS, 0, (0, 0, a))
    # Arrambador de rajoles amb una d'escantonada
    y = d / 2 + 0.020
    box((w, 0.022, 0.462), (0, y, zt + 0.200), "MAT_RvGypsum", 0.002)
    rng = Random(4)
    for r in range(3):
        for c in range(8):
            if (r, c) == (2, 6):
                continue
            box((0.1465, 0.010, 0.1465), (-0.525 + 0.15 * c, y - 0.013 + rng.uniform(-0.001, 0.001), zt + 0.078 + 0.15 * r), "MAT_RvTileWhite" if r < 2 else "MAT_RvTileBlue", 0.0025, segs=1)
    # Aixeta de llautó de paret i canonada vista
    y -= 0.02
    turn([(0, 0), (0.028, 0), (0.026, 0.006), (0.014, 0.010), (0, 0.010)], BRASS, (-0.24, y + 0.002, zt + 0.24), FRONT, 20)
    pipe([(-0.24, y, zt + 0.24), (-0.24, y - 0.15, zt + 0.245), (-0.24, y - 0.165, zt + 0.185)], 0.011, BRASS, 0.035, 12, 4)
    turn([(0, 0), (0.016, 0), (0.017, 0.012), (0.012, 0.030), (0.006, 0.034), (0.006, 0.052), (0, 0.052)], BRASS, (-0.24, y - 0.055, zt + 0.244), segs=14)
    pipe([(-0.272, y - 0.055, zt + 0.294), (-0.24, y - 0.055, zt + 0.298), (-0.208, y - 0.055, zt + 0.294)], 0.0055, BRASS, 0.01, 8, 2)
    # Cortina de quadres en un filferro, mig oberta
    pipe([(-0.50, -0.205, 0.655), (0.46, -0.205, 0.655)], 0.0025, IRON, 0, 6, 1)
    curtain(-0.495, 0.10, -0.205, 0.663, 0.06, "MAT_FnCheck", 11, 0.013)
    curtain(0.30, 0.455, -0.205, 0.663, 0.07, "MAT_FnCheck", 5, 0.017)
    # A sota: galleda i sabó; desguàs
    pipe([(-0.24, 0.0, zt - 0.17), (-0.24, 0.0, 0.42), (-0.24, 0.20, 0.38), (-0.24, 0.27, 0.38)], 0.022, "MAT_RvLead", 0.06, 12, 4)
    with group((0.18, -0.02, 0)):
        vessel([(0.095, 0), (0.100, 0.010), (0.135, 0.23), (0.141, 0.236)], 0.003, ZINC, segs=26)
        pipe([(-0.134, 0, 0.215), (-0.128, -0.08, 0.10 + 0.17), (0, -0.155, 0.215), (0.128, -0.08, 0.27), (0.134, 0, 0.215)], 0.004, IRON, 0.05, 6, 3)
    cushion((0.085, 0.055, 0.032), (0.30, 0.19, zt + 0.0165), "MAT_RvWax", 0.2, (0, 0, 0.3), 0.012, 0.002, 6)


def _scallop(x0, x1, z, h, n):
    """Contorn amb la vora de baix festonejada."""
    pts = [(x1, z + h), (x0, z + h)]
    for i in range(n * 4 + 1):
        t = i / (n * 4)
        pts.append((x0 + (x1 - x0) * t, z + h * 0.42 - abs(sin(pi * n * t)) * h * 0.42))
    return pts


def dresser():
    """Aparador pintat amb plater, ganxos de tasses, calaixos i una porta entreoberta."""
    col, w, d, dt = "MAT_RvWoodBlue", 1.20, 0.46, 0.25
    yb = d / 2
    slab(w, 0.74, 0.006, [(yb, 0), (-yb, 0), (-yb, 0.022), (yb - 0.02, 0.022)], col, (0, 0, 0.47), axis="y", n=1)
    box((w - 0.05, d - 0.04, 0.016), (0, 0, 0.45), PINE, 0.001)
    box((0.03, 0.03, 0.70), (0, -yb + 0.0155, 0.47), col, 0.002)
    box((w - 0.04, 0.030, 0.03), (0, -yb + 0.0165, 0.655), col, 0.002)
    slab(w + 0.02, d + 0.02, 0.01, [(0.075, 0.012), (0.085, 0), (0.108, 0), (0.118, 0.010)], col, n=2)
    for sx in (-1, 1):
        for sy in (-1, 1):
            turn([(0, 0), (0.020, 0), (0.034, 0.020), (0.036, 0.045), (0.024, 0.064), (0.030, 0.082), (0, 0.082)], col, (sx * (w / 2 - 0.05), sy * (d / 2 - 0.05), 0), segs=16)
    slab(w + 0.05, d + 0.035, 0.018, [(0.838, 0.006), (0.844, 0), (0.864, 0), (0.870, 0.006)], OAK, n=3)
    for x in (-0.292, 0.292):
        slab(0.545, 0.135, 0.004, [(-0.001, 0), (-0.018, 0), (-0.021, 0.003)], col, (x, -yb + (0.0 if x < 0 else -0.045), 0.755), axis="y", n=2)
        if x > 0:
            box((0.50, 0.20, 0.10), (x, -yb + 0.055, 0.752), PINE, 0.002)
        for s in (-1, 1):
            knob(x + s * 0.15, -yb + (0.0 if x < 0 else -0.045) - 0.020, 0.755, 0.015, PORC)
    leaf_door(-0.292, 0.372, 0.545, 0.515, -yb, col, -1, 0, extra=lambda: knob(0.235, -0.021, 0.05, 0.015, PORC))
    leaf_door(0.292, 0.372, 0.545, 0.515, -yb, col, 1, 0.75, extra=lambda: knob(-0.235, -0.021, 0.05, 0.015, PORC))
    # Interior visible: olles i pots
    vessel([(0.10, 0), (0.108, 0.01), (0.11, 0.12), (0.115, 0.123)], 0.004, "MAT_FnEnamelBlue", (0.20, 0.0, 0.13), segs=24)
    jar(0.42, -0.06, 0.13, 0.05, 0.15, "MAT_RvFruitOrange")
    for i in range(3):
        plate(0.22, -0.04, 0.4595 + 0.008 * i, 0.10)
    jar(0.42, -0.05, 0.459, 0.045, 0.13, "MAT_FnAubergine", cloth="MAT_FnCheck", k=12)
    # Cos de dalt: costats retallats, fons de taules, lleixes amb topall i coronament
    y1 = yb - dt
    side = [(yb, 0.872), (yb, 1.98), (y1 + 0.02, 1.98), (y1 + 0.005, 1.90), (y1, 1.86), (y1, 1.12), (y1 + 0.03, 1.06), (y1 + 0.085, 1.00), (y1 + 0.095, 0.94), (y1 + 0.06, 0.90), (y1 + 0.045, 0.872)]
    for s in (-1, 1):
        board(side, s * (w / 2 - 0.02), s * (w / 2 - 0.042), col, "x")
    for i in range(8):
        box((0.1435, 0.014, 1.10), (-0.5055 + 0.1444 * i, yb - 0.010, 1.425), "MAT_RvPaintCream", 0.003, segs=1)
    for z in (1.24, 1.58):
        box((w - 0.080, dt - 0.030, 0.020), (0, yb - dt / 2 - 0.002, z), col, 0.003)
        box((w - 0.082, 0.010, 0.012), (0, y1 + 0.055, z + 0.0155), col, 0.002)
        pipe([(-w / 2 + 0.04, y1 + 0.020, z + 0.075), (w / 2 - 0.04, y1 + 0.020, z + 0.075)], 0.006, OAK, 0, 8, 1)
    board(_scallop(-w / 2 + 0.041, w / 2 - 0.041, 1.86, 0.12, 5), y1 + 0.004, y1 + 0.022, col)
    slab(w + 0.06, dt + 0.05, 0.012, [(1.972, 0.032), (1.984, 0.026), (2.002, 0.006), (2.010, 0), (2.026, 0), (2.032, 0.005)], col, (0, yb - dt / 2 - 0.018, 0), n=2)
    # Plats drets, tasses penjades, pots i sopera
    for i in range(4):
        with group((-0.41 + 0.27 * i, y1 + 0.075, 1.250), (radians(78), 0, 0)):
            with group((0, 0.112, 0)):
                turn([(0, 0), (0.066, 0), (0.074, 0.004), (0.108, 0.015), (0.112, 0.019), (0.108, 0.020), (0.074, 0.009), (0, 0.006)], PORC, segs=28, angle=60)
                band([(0.086, 0.0112), (0.100, 0.0160), (0.100, 0.0188), (0.086, 0.0142)], "MAT_RvTileBlue", segs=28)
                turn([(0, 0.005), (0.030, 0.005), (0.026, 0.0072), (0, 0.0075)], "MAT_RvTileBlue", segs=14)
    for x in (-0.275, -0.005, 0.265):
        pipe([(x, y1 + 0.045, 1.572), (x, y1 + 0.045, 1.545), (x, y1 + 0.028, 1.536), (x, y1 + 0.020, 1.548)], 0.0022, BRASS, 0.008, 6, 3)
        with group((x, y1 + 0.034, 1.485), (0, 0, pi / 2), 0.95):
            with group((0, 0, 0), (0, radians(-78), 0)):
                teacup(-0.056, 0, -0.030, mat=PORC)
    for i, m in enumerate(("MAT_FnEnamel", "MAT_FnEnamel", "MAT_FnEnamel")):
        x, h, r = -0.42 + 0.155 * i, 0.19 - 0.025 * i, 0.066 - 0.006 * i
        turn([(0, 0), (r * 0.96, 0), (r, 0.004), (r, h * 0.80), (r * 1.03, h * 0.805), (r * 1.03, h * 0.92), (r * 0.9, h * 0.97), (r * 0.2, h), (r * 0.22, h * 1.08), (0, h * 1.10)], m, (x, y1 + 0.13, 1.5905), segs=24)
        ring(r * 1.003, 0.0022, (x, y1 + 0.13, 1.5905 + h * 0.70), "MAT_RvTileBlue", a=24, b=5)
    with group((0.27, y1 + 0.12, 1.5905)):
        vessel([(0.05, 0), (0.055, 0.010), (0.035, 0.018), (0.085, 0.05), (0.100, 0.09), (0.098, 0.105)], 0.004, PORC, segs=26, smooth=2)
        turn([(0, 0.105), (0.100, 0.105), (0.098, 0.112), (0.06, 0.140), (0.012, 0.150), (0.010, 0.158), (0.016, 0.168), (0, 0.176)], PORC, segs=26, angle=60)
        for s in (-1, 1):
            pipe([(s * 0.092, 0, 0.09), (s * 0.13, 0, 0.095), (s * 0.125, 0, 0.055), (s * 0.085, 0, 0.055)], 0.006, PORC, 0.018, 8, 3)


def _mesh(x, z, w, h, y):
    n, m = round(w / 0.020), round(h / 0.020)
    for i in range(1, n):
        box((0.0013, 0.0013, h), (x - w / 2 + w * i / n, y, z), ZINC, 0)
    for j in range(1, m):
        box((w, 0.0013, 0.0013), (x, y + 0.0014, z - h / 2 + h * j / m), ZINC, 0)


def meat_safe():
    """Alacena fresquera: portes de tela metàl·lica, una d'oberta, i formatge a dins."""
    w, d, h, col = 0.78, 0.42, 1.52, "MAT_RvWoodGreen"
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * (w / 2 - 0.022), sy * (d / 2 - 0.022)
            box((0.044, 0.044, h - 0.12), (x, y, h / 2 + 0.06), col, 0.004)
            pipe([(x, y, 0.13), (x, y, 0.0)], 0.022, col, 0, 10, 1, 0.014)
    for z in (0.18, 0.62, 1.02, h - 0.02):
        box((w - 0.05, d - 0.05, 0.018), (0, 0, z), PINE, 0.002)
    for z in (0.145, h - 0.035):
        for sy in (-1, 1):
            box((w - 0.085, 0.032, 0.075), (0, sy * (d / 2 - 0.022), z), col, 0.004)
        for sx in (-1, 1):
            box((0.032, d - 0.085, 0.075), (sx * (w / 2 - 0.022), 0, z), col, 0.004)
    box((w - 0.08, 0.010, h - 0.25), (0, d / 2 - 0.018, h / 2 + 0.055), col, 0)
    for sx in (-1, 1):
        box((0.028, d - 0.085, 0.05), (sx * (w / 2 - 0.022), 0, 0.84), col, 0.003)
        with group((sx * (w / 2 - 0.022), 0, 0), (0, 0, pi / 2)):
            _mesh(0, 0.500, d - 0.086, 0.63, 0)
            _mesh(0, 1.156, d - 0.086, 0.584, 0)
    slab(w + 0.06, d + 0.05, 0.02, [(h - 0.002, 0.026), (h + 0.010, 0.006), (h + 0.018, 0), (h + 0.034, 0), (h + 0.040, 0.006)], col, n=3)
    fw, fh, m = w / 2 - 0.049, h - 0.268, 0.042
    zc = 0.183 + fh / 2 + 0.002

    def frame(s):
        for k in (-1, 1):
            box((m, 0.022, fh), (k * (fw - m) / 2, 0, 0), col, 0.004)
            box((fw - 2 * m + 0.004, 0.0205, m), (0, 0, k * (fh - m) / 2), col, 0.003)
        box((fw - 2 * m + 0.004, 0.0205, 0.034), (0, 0, -0.10), col, 0.003)
        q = fh / 2 - m
        _mesh(0, (q - 0.083) / 2, fw - 2 * m, q + 0.083, 0.004)
        _mesh(0, (-q - 0.117) / 2, fw - 2 * m, q - 0.117, 0.004)
        knob(-s * (fw / 2 - 0.021), -0.009, 0.03, 0.012, BRASS)
    y = -d / 2 + 0.006
    for s, a in ((-1, 1.25), (1, 0.0)):
        with group((s * (fw + 0.002), y, zc), (0, 0, s * a)):
            with group((-s * fw / 2, 0, 0)):
                frame(s)
        hinges(s * (fw + 0.003), y - 0.013, (zc - 0.45, zc + 0.45), BRASS, 0.05)
    # Formatges, embotit, pots i fruita
    turn([(0, 0), (0.10, 0), (0.112, 0.02), (0.112, 0.065), (0.10, 0.085), (0, 0.086)], "MAT_FnFishDry", (-0.16, 0.0, 0.6305), segs=28)
    turn([(0, 0), (0.075, 0), (0.085, 0.015), (0.085, 0.05), (0.075, 0.065), (0, 0.066)], CHEESE, (-0.15, 0.0, 0.7158), segs=26)
    for i in range(3):
        jar(0.08 + 0.105 * i, 0.05 - 0.03 * (i % 2), 0.6295, 0.045, 0.14, ("MAT_RvFlowerRed", "MAT_FnOnion", "MAT_RvLeafOlive")[i])
    plate(-0.15, 0.0, 1.0295, 0.12, rim="MAT_FnEnamelBlue", mat="MAT_FnEnamel")
    cushion((0.15, 0.09, 0.075), (-0.15, 0, 1.0825), MEAT, 0.2, (0, 0, 0.4), 0.036, 0.006, 8)
    bottle(0.10, 0.03, 1.0295, 0.038, 0.29)
    bottle(0.20, -0.02, 1.0295, 0.035, 0.25, "MAT_FnGlassAmber", "MAT_FnCork")
    for i in range(7):
        ball(0.040, (-0.24 + 0.085 * i, 0.03 * (-1) ** i, 0.226), "MAT_FnOnion" if i % 3 else "MAT_FnTerracotta", (1, 0.95, 0.9), 10)
    fewer(FnInk="FnBakelite", FnTerracotta="FnOnion", FnCork="FnPine")


def pantry():
    """Rebost de pi ple de conserves, llaunes i sacs, amb paper festonejat als prestatges."""
    w, d, h, rng = 1.05, 0.34, 1.86, Random(11)
    for s in (-1, 1):
        for y in (-d / 2 + 0.02, d / 2 - 0.02):
            box((0.036, 0.040, h), (s * (w / 2 - 0.018), y, h / 2), PINE, 0.004, segs=1)
        for z in (0.12, 0.95, h - 0.08):
            box((0.020, d - 0.076, 0.05), (s * (w / 2 - 0.018), 0, z), PINE, 0.003, segs=1)
    for a, b in (((-w / 2 + 0.03, d / 2 + 0.004, 0.20), (w / 2 - 0.03, d / 2 + 0.004, 1.70)),):
        bar(a, b, 0.045, 0.012, PINE)
    zs = (0.16, 0.60, 0.98, 1.34, 1.68)
    for z in zs:
        for k in range(2):
            box((w - 0.004, d / 2 - 0.006, 0.022), (0, (k - 0.5) * (d / 2 - 0.002), z + 0.0005 * k), PINE, 0.003, segs=1)
        if z > 0.3:
            board(_scallop(-w / 2 + 0.038, w / 2 - 0.038, z - 0.043, 0.055, 13), -d / 2 - 0.0005, -d / 2 - 0.002, PAPER)
    T = 0.0125
    fills = ["MAT_RvFlowerRed", "MAT_RvFruitOrange", "MAT_FnOnion", "MAT_RvLeafOlive", "MAT_FnLemon", "MAT_FnAubergine"]
    for z, n, r, hh in ((zs[2], 7, 0.050, 0.165), (zs[3], 8, 0.043, 0.13)):
        for i in range(n):
            if rng.random() < 0.12:
                continue
            k = rng.uniform(0.9, 1.05)
            jar(-0.44 + 0.88 * i / (n - 1), -0.07 + rng.uniform(-0.02, 0.02), z + T, r * k, hh * rng.uniform(0.85, 1.1), fills[(i + (n == 8)) * 5 % 6 if i % 3 else 0], k=11, cloth="MAT_FnCheck" if (i + n) in (10, 13) else None, a=rng.uniform(-0.5, 0.5))
        for i in range(4 if n == 7 else 0):
            jar(-0.38 + 0.76 * i / 3, 0.075, z + T, r, hh * 1.15, fills[i * 7 % 6], tag=False, k=8)
    for i in range(6):
        tin(-0.43 + 0.082 * i, -0.06 + 0.02 * (i % 2), zs[4] + T, label=(PAPER, "MAT_FnRed", None)[i % 3], k=9)
        if i in (1, 2, 4):
            tin(-0.40 + 0.082 * i, -0.05, zs[4] + T + 0.1105, label=(None, PAPER, "MAT_FnRed")[i % 3], k=9)
    bottle(0.20, 0.0, zs[4] + T, 0.040, 0.30)
    bottle(0.30, 0.03, zs[4] + T, 0.040, 0.31, "MAT_FnGlassAmber", "MAT_FnCork")
    with group((0.42, 0.0, zs[4] + T)):
        turn([(0, 0), (0.055, 0), (0.07, 0.05), (0.066, 0.12), (0.045, 0.16), (0.050, 0.175), (0, 0.175)], "MAT_FnGlaze", segs=18, smooth=2)
    # Tall mitjà: olla de fang, balança de llaunes i cistell de patates
    turn([(0, 0), (0.09, 0), (0.125, 0.07), (0.12, 0.15), (0.095, 0.19), (0.105, 0.20), (0.10, 0.205), (0.02, 0.225), (0.02, 0.245), (0, 0.248)], "MAT_FnTerracotta", (-0.34, 0, zs[1] + T), segs=20, smooth=2)
    slab(0.34, 0.24, 0.02, [(0, 0.01), (0.008, 0), (0.15, 0), (0.15, 0.010), (0.02, 0.012)], "MAT_RvWicker", (0.0, 0, zs[1] + T), n=4)
    for i in range(10):
        ball(0.040, (-0.12 + 0.08 * (i % 4) + rng.uniform(-0.01, 0.01), -0.068 + 0.045 * (i // 4), zs[1] + T + 0.128 + rng.uniform(0, 0.025)), "MAT_FnOnion" if i % 5 else "MAT_FnBark", (1.25, 0.95, 0.85), 8)
    for i in range(3):
        slab(0.12, 0.085, 0.006, [(0, 0.002), (0.004, 0), (0.17, 0), (0.185, 0.02), (0.195, 0.024)], PAPER, (0.24 + 0.092 * i if i < 2 else 0.29, 0.0 if i < 2 else 0.095, zs[1] + T), n=2)
    # Sacs a baix
    for x, r, hh in ((-0.30, 0.145, 0.34), (0.02, 0.13, 0.27), (0.31, 0.15, 0.36)):
        worm([(x, 0, zs[0] + T, r * 0.75), (x, 0, zs[0] + 0.05, r * 1.0), (x + 0.005, 0, zs[0] + hh * 0.5, r * 1.02), (x, -0.005, zs[0] + hh * 0.82, r * 0.62), (x, 0, zs[0] + hh * 0.90, r * 0.27), (x + 0.01, 0, zs[0] + hh * 1.02, r * 0.45), (x + 0.012, 0, zs[0] + hh * 1.03, r * 0.35)],
             "MAT_RvBurlap", 15, 3, wob=0.010, seed=int(x * 9), floor=zs[0] + T)
        ring(r * 0.29, 0.007, (x, 0, zs[0] + hh * 0.905), "MAT_RvRope", a=16, b=6)
    fewer(FnInk="FnBakelite", FnCork="FnPine", FnRed="RvFlowerRed", FnTerracotta="FnOnion", FnBark="FnOnion", RvRope="RvBurlap", RvWicker="RvBurlap")


def formica_table():
    """Taula de cuina: fòrmica amb cantell d'alumini, calaix i potes de tub."""
    w, d, z = 1.20, 0.75, 0.75
    slab(w, d, 0.055, [(z - 0.026, 0.003), (z - 0.002, 0.003), (z, 0.005)], "MAT_FnFormica", n=6)
    slab(w, d, 0.055, [(z - 0.031, 0.006), (z - 0.028, 0), (z - 0.021, 0), (z - 0.019, 0.0015), (z - 0.012, 0.0015), (z - 0.010, 0), (z - 0.003, 0), (z - 0.0015, 0.004)], "MAT_RvAluminium", n=6)
    slab(w - 0.16, d - 0.14, 0.03, [(z - 0.115, 0), (z - 0.029, 0)], "MAT_FnFormicaGreen", n=4)
    f = -(d - 0.14) / 2
    slab(0.42, 0.075, 0.008, [(0.004, 0), (-0.022, 0), (-0.025, 0.003)], "MAT_FnFormicaGreen", (0, f, z - 0.072), axis="y", n=3)
    slab(0.13, 0.016, 0.007, [(-0.02, 0), (-0.040, 0), (-0.044, 0.003)], CHR, (0, f, z - 0.055), axis="y", n=3)
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * (w / 2 - 0.105), sy * (d / 2 - 0.095)
            turn([(0, 0), (0.034, 0), (0.030, 0.006), (0, 0.006)], CHR, (x, y, z - 0.0375), segs=18)
            pipe([(x, y, z - 0.03), (x + sx * 0.055, y + sy * 0.045, 0.014)], 0.0165, CHR, 0, 14, 1, 0.0125)
            turn([(0, 0), (0.017, 0), (0.018, 0.006), (0.016, 0.034), (0, 0.034)], "MAT_FnRubber", (x + sx * 0.0555, y + sy * 0.0455, 0), segs=14)
    for sx in (-1, 1):
        for yy in (-0.255, 0.255):
            cyl(0.005, 0.004, (sx * (w / 2 - 0.079), yy, z - 0.07), CHR, (0, pi / 2, 0), 8)


def tube_chair(mat="MAT_FnVinylGreen", worn=False):
    """Cadira de tub cromat i vinil; la gastada té el seient obert i un pedaç."""
    r = 0.0115
    for s in (-1, 1):
        # Tub continu: pota de davant, seient, pota del darrere i respatller
        pipe([(s * 0.195, -0.215, 0.012), (s * 0.180, -0.185, 0.430), (s * 0.178, 0.165, 0.425), (s * 0.190, 0.245, 0.012)], r, CHR, 0.055, 12, 5)
        pipe([(s * 0.178, 0.05, 0.422), (s * 0.176, 0.175, 0.440), (s * 0.165, 0.235, 0.83)], r, CHR, 0.07, 12, 5)
        for x, y in ((0.195, -0.2155), (0.1905, 0.2455)):
            turn([(0, 0), (0.014, 0), (0.0155, 0.006), (0.0145, 0.030), (0, 0.030)], "MAT_FnRubber", (s * x, y, 0), segs=12)
    pipe([(-0.166, 0.232, 0.82), (-0.150, 0.250, 0.865), (0.150, 0.250, 0.865), (0.166, 0.232, 0.82)], r, CHR, 0.03, 12, 4)
    for y, z in ((-0.198, 0.20), (0.212, 0.19)):
        pipe([(-0.186, y, z), (0.186, y, z)], 0.008, CHR, 0, 10, 1)
    slab(0.36, 0.36, 0.05, [(0.432, 0.01), (0.436, 0.004), (0.446, 0.004)], "MAT_RvPlywood", (0, -0.02, 0), n=4)
    cushion((0.395, 0.39, 0.052), (0, -0.02, 0.470), mat, 0.30, r=0.030, wrinkle=0.002, n=12, piping=mat, sag=0.010 if not worn else 0.022)
    # Respatller corbat entapissat
    def back(k, t):
        return lambda u, v: (-0.185 + 0.37 * u, 0.191 + 0.029 * v + 0.030 * sin(pi * u) + t * (sin(pi * u) * sin(pi * v)) ** 0.35, 0.655 + 0.19 * v)
    sheet(back(1, -0.022), 14, 8, 0.006, mat, 80)
    sheet(back(1, 0.016), 14, 8, 0.006, mat, 80)
    for zz in (0.655, 0.845):
        v = (zz - 0.655) / 0.19
        pipe([(-0.185 + 0.37 * i / 10, 0.191 + 0.029 * v + 0.030 * sin(pi * i / 10), zz) for i in range(11)], 0.0065, mat, 0.01, 7, 1)
    for s in (-1, 1):
        pipe([(s * 0.185, 0.191, 0.655), (s * 0.185, 0.220, 0.845)], 0.0065, mat, 0, 7, 1)
    if worn:
        def lay(cx, cy, l, ww, a, up, shape):
            """Retall que segueix la panxa del seient."""
            def fn(u, v):
                s, t = l * (u - 0.5), ww * (v - 0.5) * shape(u)
                x, y = cx + s * cos(a) - t * sin(a), cy + s * sin(a) + t * cos(a)
                return (x, y, 0.496 - 0.0142 * (1 - (x / 0.1975) ** 2) * (1 - ((y + 0.02) / 0.195) ** 2) + up)
            return fn
        # Estrip en fus amb l'escuma a la vista, i dues tires de cinta en creu
        sheet(lay(0.075, -0.07, 0.17, 0.052, 0.6, 0.0012, lambda u: 0.02 + sin(pi * u) ** 1.4 * (1 + 0.25 * sin(u * 21))), 14, 4, 0.006, "MAT_FnFoam")
        for a, up in ((0.35, 0.0022), (-0.75, 0.0040)):
            sheet(lay(-0.095, 0.03, 0.12, 0.045, a, up, lambda u: 1.0), 6, 3, 0.0016, "MAT_FnTape")


def stool():
    """Tamboret de cuina rodó: seient de vinil amb cèrcol i anella reposapeus."""
    for i in range(4):
        a = tau * i / 4 + pi / 4
        pipe([(0.105 * cos(a), 0.105 * sin(a), 0.57), (0.125 * cos(a), 0.125 * sin(a), 0.50), (0.195 * cos(a), 0.195 * sin(a), 0.012)], 0.011, CHR, 0.05, 12, 3)
        turn([(0, 0), (0.0145, 0), (0.0155, 0.006), (0.0145, 0.028), (0, 0.028)], "MAT_FnRubber", (0.195 * cos(a), 0.195 * sin(a), 0), segs=12)
    ring(0.170, 0.0075, (0, 0, 0.21), CHR, a=36, b=8)
    turn([(0, 0.565), (0.14, 0.565), (0.158, 0.572), (0.163, 0.578), (0.163, 0.602), (0.158, 0.606), (0, 0.606)], CHR, segs=36)
    turn([(0, 0.600), (0.157, 0.602), (0.1645, 0.612), (0.160, 0.630), (0.13, 0.642), (0.07, 0.645), (0.008, 0.640), (0, 0.639)], "MAT_FnVinylRust", segs=36, angle=60, smooth=2)
    turn([(0, 0.637), (0.010, 0.638), (0.008, 0.645), (0, 0.647)], "MAT_FnVinylRust", segs=12)


def butcher_block():
    """Piló de carnisser: testes encolades i gastades pel mig, cèrcols de ferro i destral."""
    w, d, z, rng = 0.72, 0.56, 0.80, Random(3)
    slab(w, d, 0.02, [(z - 0.27, 0.008), (z - 0.262, 0), (z - 0.035, 0)], OAK, n=3)
    nx, ny = 9, 7
    for i in range(nx):
        for j in range(ny):
            x, y = -w / 2 + w * (i + 0.5) / nx, -d / 2 + d * (j + 0.5) / ny
            q = max(0.0, 1 - (x / (w * 0.42)) ** 2 - ((y + 0.03) / (d * 0.42)) ** 2)
            t = 0.045 - 0.022 * q + rng.uniform(-0.001, 0.001)
            box((w / nx - 0.0016, d / ny - 0.0016, t), (x, y, z - 0.040 + t / 2), OAK if (i + j) % 2 else "MAT_FnTeak", 0.003, (rng.uniform(-0.01, 0.01), rng.uniform(-0.01, 0.01), 0), 1)
    for zz in (z - 0.225, z - 0.075):
        slab(w + 0.010, d + 0.010, 0.024, [(zz - 0.017, 0.004), (zz - 0.016, 0), (zz + 0.016, 0), (zz + 0.017, 0.004)], IRON, n=3)
        for x in (-0.30, 0.0, 0.30):
            for s in (-1, 1):
                cyl(0.007, 0.006, (x, s * (d / 2 + 0.006), zz), IRON, FRONT, 8, 0.002)
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * (w / 2 - 0.075), sy * (d / 2 - 0.075)
            box((0.105, 0.105, 0.06), (x, y, z - 0.29), OAK, 0.008)
            turn([(0, 0), (0.032, 0), (0.042, 0.02), (0.045, 0.06), (0.030, 0.10), (0.032, 0.12), (0.048, 0.22), (0.050, 0.34), (0.034, 0.40), (0.046, 0.425), (0.046, 0.475), (0, 0.475)], OAK, (x, y, 0), segs=20, smooth=2)
    # Destral clavada i ganiveter lateral
    with group((0.10, -0.05, z + 0.010), (0, radians(20), radians(25))):
        board([(-0.105, 0.0), (0.095, 0.0), (0.100, 0.082), (-0.07, 0.095), (-0.105, 0.080)], -0.0022, 0.0022, "MAT_FnSteel")
        cyl(0.009, 0.0052, (0.078, 0, 0.068), DARK, FRONT, 12)
        worm([(-0.095, 0, 0.078, 0.011), (-0.13, 0, 0.082, 0.015), (-0.19, 0, 0.082, 0.013), (-0.235, 0, 0.076, 0.017), (-0.243, 0, 0.075, 0.010)], "MAT_FnWalnut", 10, 3)
    box((0.026, 0.34, 0.10), (-w / 2 - 0.019, 0.0, z - 0.150), OAK, 0.005)
    for i, (l, ww) in enumerate(((0.22, 0.034), (0.17, 0.026), (0.25, 0.042))):
        with group((-w / 2 - 0.037, -0.10 + 0.10 * i, z - 0.095), (0, pi / 2, 0)):
            with group((0, 0, 0), (0, 0, 0)):
                knife(l, ww)
    box((0.006, 0.34, 0.020), (-w / 2 - 0.0475, 0.0, z - 0.175), IRON, 0.002)
    for r, x, y in ((0.045, 0.0, 0.03), (0.03, -0.10, -0.06)):
        turn([(0, 0), (r, 0), (r * 0.7, 0.0015), (0, 0.002)], "MAT_FnStain", (x, y, z - 0.0165), segs=12)


def plate_rack():
    """Escorreplats de paret de fusta: ranura per a plats, lleixa i ganxos amb tasses."""
    w, d, h, col = 0.86, 0.26, 0.66, PINE
    side = [(0.0, 0.0), (0.0, h), (-0.10, h), (-0.16, h - 0.05), (-0.17, h - 0.13), (-0.21, h - 0.19), (-d, h - 0.23), (-d, 0.12), (-0.22, 0.05), (-0.12, 0.0)]
    for s in (-1, 1):
        board(side, s * w / 2, s * (w / 2 - 0.020), col, "x")
    for y, z in ((-0.045, 0.14), (-0.215, 0.14), (-0.03, 0.40), (-0.235, 0.385)):
        box((w - 0.036, 0.022, 0.022), (0, y, z), col, 0.004)
    n = 15
    for i in range(n):
        x = -w / 2 + 0.05 + (w - 0.10) * i / (n - 1)
        pipe([(x, -0.225, 0.14), (x, -0.235, 0.385)], 0.0052, col, 0, 7, 1)
        pipe([(x, -0.036, 0.14), (x, -0.030, 0.40)], 0.0052, col, 0, 7, 1)
    box((w - 0.036, 0.155, 0.016), (0, -0.078, 0.505), col, 0.003)
    box((w - 0.036, 0.016, 0.060), (0, -0.008, 0.030), col, 0.003)
    box((w - 0.036, 0.016, 0.060), (0, -0.008, h - 0.032), col, 0.003)
    pipe([(-w / 2 + 0.01, -0.158, 0.548), (w / 2 - 0.01, -0.158, 0.548)], 0.005, col, 0, 8, 1)
    for i in range(n - 1):
        if i in (3, 9, 10):
            continue
        x = -w / 2 + 0.05 + (w - 0.10) * (i + 0.42) / (n - 1)
        r = 0.115 if i < 9 else 0.088
        with group((x, -0.130, 0.1505 + (r * r - 0.074 ** 2) ** 0.5 if r > 0.08 else 0.20), (0, radians(83), 0)):
            turn([(0, 0), (r * 0.55, 0), (r * 0.62, 0.004), (r, 0.018), (r * 0.98, 0.021), (r * 0.60, 0.009), (0, 0.005)], PORC if i % 4 else "MAT_FnGlaze", segs=26, angle=60)
    for i in range(5):
        x = -0.34 + 0.12 * i
        if i % 2:
            teacup(x, -0.085, 0.514, rot=i * 1.1)
        else:
            turn([(0, 0), (0.030, 0), (0.036, 0.09), (0.034, 0.09), (0.028, 0.004), (0, 0.004)], GLASS, (x, -0.08, 0.514), segs=16)
    vessel([(0.045, 0), (0.05, 0.006), (0.085, 0.055), (0.092, 0.060)], 0.004, "MAT_FnGlaze", (0.30, -0.082, 0.5135), segs=24, smooth=2)
    for i in range(5):
        x = -0.32 + 0.16 * i
        pipe([(x, -0.016, 0.03), (x, -0.045, 0.03), (x, -0.052, 0.045)], 0.0028, BRASS, 0.008, 6, 3)


ASSETS = {
    "RV_CoalRange": (coal_range, "Cuina econòmica de ferro colat amb tub, dipòsit d'aigua i bullidor", "terra", ["cuina", "casa", "ferro", "carbó", "poble"]),
    "RV_CoalRangeEnamel": (lambda: coal_range(True), "Cuina econòmica esmaltada amb la llar oberta i llenya", "terra", ["cuina", "casa", "llenya"]),
    "RV_GasRange60s": (gas_sixties, "Fogons de gas dels seixanta amb la tapa aixecada i drap penjat", "terra", ["cuina", "casa", "motel", "gas"]),
    "RV_GasRange60sOpen": (lambda: gas_sixties(True), "Fogons de gas amb el forn obert i un rostit oblidat", "terra", ["cuina", "casa", "abandonat"]),
    "RV_FridgeFifties": (fridge_fifties, "Nevera arrodonida dels cinquanta, tancada", "terra", ["cuina", "casa", "motel", "bar"]),
    "RV_FridgeFiftiesOpen": (lambda: fridge_fifties(True), "Nevera arrodonida oberta, amb menjar a les lleixes", "terra", ["cuina", "casa", "menjar"]),
    "RV_IceBox": (ice_box, "Nevera de gel de roure i zinc amb un bloc de gel", "terra", ["cuina", "bar", "mansió", "botiga"]),
    "RV_MarbleSink": (marble_sink, "Pica de marbre amb arrambador de rajoles i cortineta", "terra", ["cuina", "poble", "casa"]),
    "RV_KitchenDresser": (dresser, "Aparador de cuina pintat amb plater i tasses penjades", "terra", ["cuina", "casa", "menjador", "poble"]),
    "RV_MeatSafe": (meat_safe, "Alacena fresquera de tela metàl·lica amb provisions", "terra", ["cuina", "rebost", "poble"]),
    "RV_PantryShelf": (pantry, "Prestatge de rebost ple de conserves, llaunes i sacs", "terra", ["rebost", "cuina", "botiga", "búnker"]),
    "RV_FormicaTable": (formica_table, "Taula de cuina de fòrmica amb cantell d'alumini i calaix", "terra", ["cuina", "bar", "motel", "casa"]),
    "RV_TubeChair": (tube_chair, "Cadira de cuina de tub cromat i vinil verd", "terra", ["cuina", "bar", "motel"]),
    "RV_TubeChairWorn": (lambda: tube_chair("MAT_RvLeatherOxblood", True), "Cadira de tub amb el seient estripat i apedaçat", "terra", ["cuina", "bar", "abandonat"]),
    "RV_KitchenStool": (stool, "Tamboret rodó de cuina amb anella", "terra", ["cuina", "bar", "taller"]),
    "RV_ButcherBlock": (butcher_block, "Piló de carnisser gastat amb destral i ganivets", "terra", ["cuina", "carnisseria", "mercat"]),
    "RV_PlateRack": (plate_rack, "Escorreplats de paret de fusta amb plats i tasses (z = 0 a la base)", "paret", ["cuina", "casa", "poble"]),
}
