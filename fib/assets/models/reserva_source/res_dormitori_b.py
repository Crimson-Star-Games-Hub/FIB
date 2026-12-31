"""Mobles de guardar del dormitori: còmodes, armaris, tocador, baguls i galant de nit."""
from math import cos, pi, sin, tau

import mansion_builder_lib as L
from furn_lib import add, ball, bar, bottle, box, cushion, cyl, group, knob, pipe, ring, settle, sheet, turn
from pilot_car import loft
from res_dormitori_lib import arch, cabriole, drape, drawer, folded, garment, heap, lay, nz, oval, panel, petal, scroll, shoe, tube

FAMILY = "mobiliari"
WAL, OAK, PINE, MAH, BURL = "MAT_FnWalnut", "MAT_FnOak", "MAT_FnPine", "MAT_RvMahogany", "MAT_FnBurl"
BRASS, IRON, CHROME, DARK, MIRROR = "MAT_FnBrass", "MAT_FnIron", "MAT_FnChrome", "MAT_FnShadow", "MAT_FnMirror"
LINEN, LEATHER, WOOL = "MAT_FnLinen", "MAT_FnLeather", "MAT_FnBlanket"


def bail(x, y, z, w=0.075, swing=0.0):
    """Tirador de nansa penjant amb dues roses."""
    for s in (-1, 1):
        turn([(0, -0.003), (0.013, -0.002), (0.011, 0.004), (0.005, 0.007), (0.006, 0.014), (0, 0.016)], BRASS, (x + s * w / 2, y, z), (pi / 2, 0, 0), 12)
    tube([(x - w / 2, y - 0.011, z), (x - w * 0.46, y - 0.016 - swing, z - 0.018), (x - w * 0.2, y - 0.018 - swing, z - 0.030), (x + w * 0.2, y - 0.018 - swing, z - 0.030), (x + w * 0.46, y - 0.016 - swing, z - 0.018), (x + w / 2, y - 0.011, z)], 0.003, BRASS, 6, 2)


def keyhole(x, y, z):
    oval_plate = [(0.010 * cos(tau * i / 12), 0.017 * sin(tau * i / 12)) for i in range(12)]
    add(L.prism_xz(oval_plate, 0.004, 0, BRASS, loc=(x, y, z)))
    box((0.003, 0.002, 0.010), (x, y - 0.0025, z), DARK, 0.0)


def shell(w, d, z0, z1, mat, t=0.022, cy=0.0, back=None):
    h = z1 - z0
    for s in (-1, 1):
        box((t, d, h), (s * (w - t) / 2, cy, z0 + h / 2), mat, 0.003)
    for z in (z0 + t / 2, z1 - t / 2):
        box((w - 2 * t + 0.004, d - 0.004, t), (0, cy, z), mat, 0.002)
    box((w - 2 * t + 0.014, 0.010, h - 0.006), (0, cy + d / 2 - 0.008, z0 + h / 2), back or mat, 0.0)


def dresser():
    """Còmoda de potes de cabra i sobre de marbre; un calaix obert amb roba que en surt."""
    w, d = 1.08, 0.50
    for s in (-1, 1):
        for t in (-1, 1):
            cabriole(s * 0.475, t * 0.20, 0.215, WAL, s, t, 1.25)
    shell(w, d, 0.19, 0.845, WAL, 0.028)
    for s in (-1, 1):
        for z0, z1 in ((0.19, 0.845),):
            tube([(s * 0.528, -0.243, z0 + 0.01), (s * 0.528, -0.243, z1)], 0.018, WAL, 10)
    box((w - 0.05, 0.012, 0.60), (0, -0.215, 0.52), DARK, 0.0)
    arch(-0.50, 0.50, lambda x: 0.150 + 0.045 * abs(cos(x * pi / 0.50)) ** 0.7 * (1 if abs(x) > 0.01 else 1), lambda x: 0.222, -0.238, 0.020, WAL, 24)
    for z in (0.425, 0.632):
        box((w - 0.05, 0.030, 0.016), (0, -0.232, z), WAL, 0.003)
    box((0.016, 0.030, 0.20), (0, -0.2315, 0.735), WAL, 0.003)
    box((w + 0.07, d + 0.045, 0.026), (0, -0.004, 0.859), "MAT_FnMarble", 0.010, segs=3)
    for s in (-1, 1):
        drawer(s * 0.255, -0.240, 0.733, 0.485, 0.172, 0.40, WAL)
        bail(s * 0.255 - 0.0, -0.2545, 0.742, 0.085)
    drawer(0, -0.240, 0.322, 0.995, 0.182, 0.40, WAL)
    out = 0.23
    drawer(0, -0.240, 0.528, 0.995, 0.182, 0.40, WAL, out)
    for x in (-0.30, 0.30):
        bail(x, -0.2545, 0.332, 0.085)
        bail(x, -0.2545 - out, 0.538, 0.085, 0.004)
    for z, o in ((0.348, 0), (0.554, out)):
        keyhole(0, -0.255 - o, z)
    heap(-0.22, -0.30, 0.500, 0.22, 0.15, 0.10, LINEN, 3, nu=24, nv=8)
    heap(0.20, -0.30, 0.500, 0.21, 0.14, 0.085, "MAT_RvCanvasBlue", 8, nu=24, nv=8)
    lay([(-0.30, 0.585), (-0.40, 0.632), (-0.476, 0.638), (-0.505, 0.60), (-0.510, 0.48), (-0.512, 0.37)], 0.10, 0.28, "MAT_FnVelvetRed", 0.012, 2, 20, 10, 0.005, "y", 34)
    # Tapet i safata amb pinta
    oval([(0.8735, 0.21, 0.13, 0.13), (0.8765, 0.20, 0.12, 0.12)], "MAT_FnCrochet", 28)
    with group((0.10, -0.01, 0.877)):
        turn([(0, 0), (0.030, 0), (0.038, 0.02), (0.022, 0.06), (0.017, 0.085), (0.026, 0.10), (0.022, 0.10), (0.013, 0.085), (0, 0.08)], "MAT_FnPorcelain", segs=18, smooth=2)
    box((0.020, 0.13, 0.005), (-0.08, 0.02, 0.8792), "MAT_FnBakelite", 0.002, (0, 0, 0.7))
    for i in range(12):
        q = -0.055 + 0.010 * i
        box((0.030, 0.0035, 0.003), (-0.08 - 0.017 * cos(0.7) - q * sin(0.7), 0.02 - 0.017 * sin(0.7) + q * cos(0.7), 0.8790), "MAT_FnBakelite", 0.0, (0, 0, 0.7))
    settle()


def tall_chest():
    """Calaixera alta de roure (sis calaixos), pilastres estriades i peus de ménsula."""
    w, d, top = 0.66, 0.43, 1.33
    shell(w, d, 0.10, top, OAK, 0.024)
    box((w - 0.04, 0.012, top - 0.16), (0, -0.182, 0.71), DARK, 0.0)
    for s in (-1, 1):
        for y in (-0.19, 0.19):
            add(L.prism_xz([(0, 0), (s * 0.055, 0), (s * 0.075, 0.05), (s * 0.13, 0.07), (s * 0.13, 0.112), (0, 0.112)], 0.024, 0, OAK, 0.003, (-s * 0.338, y - 0.014, 0)))
        box((0.050, 0.020, top - 0.13), (s * 0.303, -0.217, 0.715), OAK, 0.004)
        for i in range(3):
            tube([(s * 0.303 - 0.012 + 0.012 * i, -0.2275, 0.17), (s * 0.303 - 0.012 + 0.012 * i, -0.2275, top - 0.10)], 0.004, OAK, 6)
    box((w + 0.036, d + 0.03, 0.030), (0, -0.004, 0.108), OAK, 0.010, segs=3)
    for z, a, h in ((top + 0.006, 0.020, 0.022), (top + 0.026, 0.050, 0.024), (top + 0.047, 0.080, 0.022)):
        box((w + a, d + a * 0.8, h), (0, -a * 0.2, z), OAK, 0.007, segs=2)
    z = 0.128
    for i, h in enumerate((0.245, 0.225, 0.205, 0.190, 0.165, 0.145)):
        o = (0.0, 0.0, 0.015, 0.0, 0.17, 0.0)[i]
        drawer(0, -0.206, z + h / 2, 0.548, h - 0.006, 0.34, OAK, o)
        for s in (-1, 1):
            knob(s * 0.17, -0.2195 - o, z + h / 2, 0.017, WAL)
        keyhole(0, -0.2215 - o, z + h * 0.74)
        if i < 5:
            box((0.55, 0.026, 0.009), (0, -0.200, z + h), OAK, 0.002)
        z += h + 0.001
    folded(-0.10, -0.30, 1.040, 0.27, 0.13, [LINEN, "MAT_RvKnitGrey"], 0.026, 2)
    heap(0.16, -0.285, 1.030, 0.10, 0.08, 0.075, "MAT_FnVelvetGold", 5, nu=20, nv=6)
    # A dalt: retrat en marc de peu, capsa de barret
    with group((-0.17, 0.02, top + 0.0585), (-0.16, 0, 0.25)):
        for s in (-1, 1):
            box((0.018, 0.014, 0.205), (s * 0.073, 0, 0.1025), "MAT_FnGilt", 0.004)
            box((0.140, 0.0135, 0.018), (0, 0, 0.1025 + s * 0.0935), "MAT_FnGilt", 0.004)
        box((0.140, 0.006, 0.185), (0, 0.003, 0.1025), "MAT_FnPaperOld", 0.0)
        oval_ = [(0.036 * cos(tau * i / 18), 0.050 * sin(tau * i / 18)) for i in range(18)]
        add(L.prism_xz(oval_, 0.003, 0, "MAT_FnStain", loc=(0, -0.0008, 0.106)))
    with group((-0.17, 0.02, top + 0.0585), (0, 0, 0.25)):
        box((0.05, 0.004, 0.14), (0, 0.055, 0.066), "MAT_FnCard", 0.0, (0.42, 0, 0))
    turn([(0, 0), (0.118, 0), (0.120, 0.004), (0.120, 0.105), (0.126, 0.106), (0.127, 0.140), (0.122, 0.146), (0, 0.148)], "MAT_RvPaintPink", (0.15, 0.02, top + 0.0585), segs=30)
    ring(0.1275, 0.0035, (0.15, 0.02, top + 0.112 + 0.0585), "MAT_FnVelvetRed", a=30, b=6)


def wardrobe_moon():
    """Armari de lluna déco: cos de cantells rodons, mirall de cercle i plints de laca."""
    w, d, h = 0.72, 0.30, 1.86
    oval([(0.0, w - 0.03, d - 0.03, d - 0.02, 9), (0.085, w - 0.03, d - 0.03, d - 0.02, 9)], "MAT_FnLacquer", 48, angle=40)
    oval([(0.080, w - 0.004, d - 0.004, d - 0.004, 9), (0.088, w, d, d, 9), (h, w, d, d, 9)], BURL, 48, angle=40)
    for z, a, t in ((h - 0.004, 0.012, 0.030), (h + 0.024, 0.032, 0.034), (h + 0.056, 0.002, 0.030)):
        oval([(z, w + a - 0.004, d + a - 0.004, d + 0.002, 9), (z + 0.005, w + a, d + a, d + 0.004, 9), (z + t - 0.005, w + a, d + a, d + 0.004, 9), (z + t, w + a - 0.005, d + a - 0.005, d, 9)], "MAT_FnLacquer" if a > 0.02 else BURL, 48, angle=40)
    # Porta central, més sortida que els costats
    oval([(0.115, 0.405, 0.020, 0.020, 14, -d), (h - 0.03, 0.405, 0.020, 0.020, 14, -d)], MAH, 40, angle=40)
    y = -d - 0.020
    for s in (-1, 1):
        for k in range(3):
            tube([(s * (0.350 + 0.017 * k), y, 0.118), (s * (0.350 + 0.017 * k), y, h - 0.033)], 0.006, "MAT_FnLacquer" if k == 1 else MAH, 8)
        box((0.003, 0.003, h - 0.20), (s * 0.425, -d - 0.001, 0.98), DARK, 0.0)
        for zz in (0.42, 0.98, 1.52):
            cyl(0.006, 0.07, (s * 0.407, -d - 0.018, zz), CHROME, segs=8)
        for zz in (0.55, 0.61, 0.67):
            tube([(s * 0.44, -d - 0.001, zz), (s * 0.50, -d - 0.0005, zz), (s * 0.57, -d + 0.006, zz)], 0.0045, CHROME, 6, 3)
    cyl(0.318, 0.010, (0, y - 0.003, 1.33), MIRROR, (pi / 2, 0, 0), 48)
    ring(0.322, 0.011, (0, y - 0.004, 1.33), CHROME, (pi / 2, 0, 0), 48, 8)
    for i, (r, zz) in enumerate(((0.25, 0.62), (0.18, 0.62), (0.11, 0.62))):
        ring(r, 0.0045, (0, y - 0.001, zz), "MAT_FnLacquer" if i != 1 else CHROME, (pi / 2, 0, 0), 36, 6)
    tube([(0.295, y + 0.003, 0.90), (0.295, y - 0.030, 0.915), (0.295, y - 0.032, 1.00), (0.295, y - 0.030, 1.085), (0.295, y + 0.003, 1.10)], 0.008, CHROME, 8, 3) if False else None
    pipe([(0.318, y + 0.003, 0.80), (0.318, y - 0.032, 0.80), (0.318, y - 0.032, 0.975), (0.318, y + 0.003, 0.975)], 0.0075, CHROME, 0.02, 8, 4)
    with group((-0.38, 0.0, h + 0.086)):  # maleta oblidada a dalt
        cushion((0.50, 0.34, 0.15), (0, 0, 0.0765), LEATHER, 0.03, (0, 0, 0.12), 0.022, 0.002, 8)
        with group((0, 0, 0.0765), (0, 0, 0.12)):
            for s in (-1, 1):
                box((0.028, 0.346, 0.156), (s * 0.15, 0, 0.0), "MAT_FnBookTan", 0.004)
                box((0.034, 0.010, 0.030), (s * 0.15, -0.175, 0.012), BRASS, 0.003)
            pipe([(-0.05, -0.166, 0.01), (-0.05, -0.200, 0.01), (0.05, -0.200, 0.01), (0.05, -0.166, 0.01)], 0.008, LEATHER, 0.018, 8, 3)


def wardrobe_open():
    """Armari d'una casa benestant, obert: barra amb roba, barrets i sabates."""
    w, d, z0, h = 1.18, 0.56, 0.13, 1.96
    shell(w, d, z0, h, WAL, 0.026, back=PINE)
    box((w - 0.05, d - 0.05, 0.020), (0, 0.010, 1.62), WAL, 0.002)
    box((w + 0.03, d + 0.02, 0.075), (0, 0, 0.115), WAL, 0.010, segs=3)
    for s in (-1, 1):
        for t in (-1, 1):
            turn([(0, 0), (0.026, 0), (0.042, 0.02), (0.044, 0.045), (0.028, 0.068), (0.034, 0.085), (0, 0.085)], WAL, (s * 0.52, t * 0.22, 0), segs=14)
    for z, a, t in ((h + 0.006, 0.03, 0.026), (h + 0.032, 0.075, 0.030), (h + 0.060, 0.12, 0.022)):
        box((w + a, d + a * 0.8, t), (0, -a * 0.1, z), WAL, 0.009, segs=3)
    arch(-0.42, 0.42, lambda x: h + 0.062, lambda x: h + 0.075 + 0.115 * cos(x / 0.42 * pi / 2) ** 2, -0.27, 0.026, WAL, 20)
    for m in (-1, 1):
        for i in range(4):
            petal(m * 0.01, h + 0.115, pi / 2 - m * (0.35 + 0.42 * i), 0.075 + 0.022 * i, 0.012, -0.282, WAL)
    # Portes: una quasi del tot oberta, l'altra a mitges
    for s, a in ((-1, 1.95), (1, 1.10)):
        with group((s * (w / 2 - 0.006), -d / 2 - 0.002, 0), (0, 0, s * a)):
            x = -s * 0.292
            panel(0.580, h - z0 - 0.012, 0.026, WAL, (x, -0.013, (h + z0) / 2), 0.075, BURL, (-0.18,))
            for z in (0.35, 1.05, 1.75):
                cyl(0.0065, 0.08, (0.0, -0.013, z), BRASS, segs=8)
            keyhole(-s * 0.548, -0.0275, 1.02)
            if s > 0:
                tube([(-0.10, 0.012, 1.68), (-0.11, 0.022, 1.675), (-0.47, 0.022, 1.675), (-0.48, 0.012, 1.68)], 0.003, BRASS, 6)
                for i, m in enumerate(("MAT_FnVelvetRed", "MAT_RvSilkGold", "MAT_RvDenim")):
                    xx = -0.18 - 0.09 * i
                    lay([(0.013, 1.45), (0.016, 1.60), (0.0175, 1.673), (0.022, 1.681), (0.0265, 1.673), (0.028, 1.55), (0.030, 1.20 - 0.03 * i)], xx - 0.024, xx + 0.024, m, 0.002, i, 11, 2, 0.003, "y", wave=0.006)
    tube([(-0.57, 0.02, 1.535), (0.57, 0.02, 1.535)], 0.012, BRASS, 10)
    clothes = ((-0.450, 0.46, 0.98, "MAT_RvTweedBrown", 1.06, 0.62), (-0.34, 0.42, 1.08, "MAT_FnVelvetRed", 1.45, 0.0), (-0.225, 0.43, 0.80, LINEN, 1.0, 0.60),
               (-0.12, 0.44, 0.94, "MAT_RvLeatherBlack", 1.05, 0.62), (0.08, 0.40, 1.02, "MAT_FnCheck", 1.35, 0.22), (0.21, 0.44, 0.80, "MAT_RvDenim", 1.0, 0.60), (0.43, 0.45, 1.10, "MAT_RvCanvasSand", 1.15, 0.64))
    for i, (x, gw, gh, m, fl, sl) in enumerate(clothes):
        with group((x, -0.022, 1.533), (0, 0, pi / 2 + (0.22 if i in (4, 6) else 0.05) * (-1) ** i)):
            garment(gw * 0.90, gh, m, i * 1.3, min(fl, 1.12), sl)
    # Penjador buit
    with group((0.32, 0.02, 1.533), (0, 0, pi / 2 - 0.35)):
        tube([(-0.19, 0, -0.150), (-0.1, 0, -0.100), (0, 0, -0.080), (0.1, 0, -0.100), (0.19, 0, -0.150)], 0.007, PINE, 8, 2)
        tube([(-0.185, 0, -0.150), (0.185, 0, -0.150)], 0.005, PINE, 6)
        pipe([(0, 0, -0.082), (0, 0, -0.030), (0.020, 0, -0.016), (0.019, 0, 0.010), (0, 0, 0.015), (-0.017, 0, 0.008)], 0.0022, "MAT_FnSteel", 0.014, 6, 2)
    for x, y, a in ((-0.30, -0.06, 0.1), (-0.19, -0.05, -0.05), (0.18, -0.06, 0.30)):
        with group((x, y, 0.158), (0, 0, a)):
            shoe(LEATHER if x < 0 else "MAT_RvLeatherBlack")
    with group((-0.30, 0.0, 1.6315)):  # barret de feltre
        oval([(0.004, 0.155, 0.175, 0.175), (0.010, 0.158, 0.178, 0.178), (0.012, 0.09, 0.11, 0.11), (0.060, 0.083, 0.103, 0.103), (0.105, 0.070, 0.090, 0.090), (0.118, 0.045, 0.065, 0.065), (0.106, 0.018, 0.040, 0.040)], "MAT_RvTweedBrown", 26)
        oval([(0.013, 0.0915, 0.1115, 0.1115), (0.034, 0.0885, 0.1085, 0.1085)], "MAT_RvLeatherBlack", 26)
    folded(0.22, 0.0, 1.630, 0.42, 0.34, [LINEN, "MAT_FnVelvetRed", LINEN], 0.050, 1)




def vanity():
    """Tocador déco: dos cossos de calaixos corbats, mirall de tres ales i tamboret."""
    for s in (-1, 1):
        x = s * 0.42
        oval([(0.05, 0.158, 0.205, 0.205, 6), (0.058, 0.165, 0.212, 0.212, 6), (0.660, 0.165, 0.212, 0.212, 6)], BURL, 36, angle=40).location.x = x
        oval([(0.0, 0.150, 0.195, 0.195, 6), (0.052, 0.150, 0.195, 0.195, 6)], "MAT_FnLacquer", 36, angle=40).location.x = x
        for i in range(3):
            z = 0.165 + 0.195 * i
            o = 0.075 if (i == 2 and s > 0) else 0.0
            oval([(z - 0.090, 0.150, 0.018, 0.018, 8, -0.207 - o), (z + 0.090, 0.150, 0.018, 0.018, 8, -0.207 - o)], MAH, 28, angle=40).location.x = x
            if o:
                box((0.26, 0.10, 0.12), (x, -0.17, z), PINE, 0.003)
            tube([(x - 0.055, -0.222 - o, z + 0.02), (x - 0.045, -0.246 - o, z + 0.02), (x + 0.045, -0.246 - o, z + 0.02), (x + 0.055, -0.222 - o, z + 0.02)], 0.0065, CHROME, 8)
    oval([(0.655, 0.610, 0.232, 0.225, 9), (0.662, 0.618, 0.240, 0.232, 9), (0.680, 0.618, 0.240, 0.232, 9), (0.687, 0.610, 0.232, 0.225, 9)], "MAT_FnLacquer", 48, angle=40)
    box((0.53, 0.018, 0.30), (0, 0.19, 0.42), BURL, 0.003)
    oval([(0.6865, 0.24, 0.13, 0.13, 2.6, -0.04), (0.6895, 0.235, 0.125, 0.125, 2.6, -0.04)], "MAT_FnGlassDirty", 32)

    def leaf(w, h, top, mat_r=CHROME):
        def hi(x):
            return h - top * (1 - (1 - min(1, abs(x) / (w / 2)) ** 2.6) ** 0.5)
        arch(-w / 2, w / 2, lambda x: 0.0, hi, 0.0, 0.020, BURL, 20)
        arch(-w / 2 + 0.016, w / 2 - 0.016, lambda x: 0.016, lambda x: hi(x * w / (w - 0.032)) - 0.016, -0.0095, 0.006, MIRROR, 20, 0.001)
        pts = [(-w / 2 + 0.013, -0.0105, 0.013)] + [(x, -0.0105, hi(x * w / (w - 0.026)) - 0.013) for x in [-(w / 2 - 0.013) + (w - 0.026) * i / 20 for i in range(21)]] + [(w / 2 - 0.013, -0.0105, 0.013), (-w / 2 + 0.013, -0.0105, 0.013)]
        tube(pts, 0.0045, mat_r, 6)
    with group((0, 0.175, 0.685)):
        leaf(0.52, 0.80, 0.26)
    for s in (-1, 1):
        with group((s * 0.268, 0.170, 0.685), (0, 0, -s * 0.62)):
            with group((s * 0.165, 0, 0)):
                leaf(0.32, 0.66, 0.24)
        for z in (0.85, 1.22):
            cyl(0.006, 0.06, (s * 0.264, 0.172, z), CHROME, segs=8)
    # Flascons, capsa de pólvores i raspall
    with group((-0.27, -0.03, 0.6875)):
        turn([(0, 0), (0.034, 0), (0.040, 0.012), (0.036, 0.055), (0.012, 0.066), (0.012, 0.078), (0, 0.078)], "MAT_FnGlassAmber", segs=16)
        ball(0.016, (0, 0, 0.090), BRASS, segs=12)
        tube([(0.010, 0, 0.082), (0.05, -0.02, 0.085), (0.075, -0.04, 0.035), (0.085, -0.045, 0.018)], 0.003, "MAT_FnBookTan", 6, 3)
        ball(0.017, (0.092, -0.050, 0.0165), "MAT_FnVelvetRed", (1, 1, 0.92), 12)
    turn([(0, 0), (0.030, 0), (0.024, 0.045), (0.030, 0.090), (0.009, 0.100), (0.009, 0.112), (0, 0.112)], "MAT_RvGlassBlue", (-0.37, 0.05, 0.6875), segs=6, angle=20)
    turn([(0, 0.110), (0.010, 0.110), (0.018, 0.128), (0.010, 0.150), (0, 0.152)], "MAT_RvGlassBlue", (-0.37, 0.05, 0.6875), segs=6, angle=20)
    turn([(0, 0), (0.052, 0), (0.056, 0.008), (0.054, 0.034), (0.058, 0.036), (0.054, 0.048), (0.012, 0.055), (0.013, 0.066), (0, 0.070)], "MAT_RvIvory", (0.40, 0.02, 0.6875), segs=24)
    with group((0.16, -0.10, 0.6895), (0, 0, 1.0)):
        oval([(0.010, 0.030, 0.052, 0.052), (0.016, 0.034, 0.058, 0.058), (0.024, 0.026, 0.048, 0.048)], "MAT_RvIvory", 20)
        oval([(0.0, 0.026, 0.046, 0.046), (0.0115, 0.028, 0.050, 0.050)], "MAT_FnCoir", 16)
        tube([(0, 0.052, 0.017), (0, 0.09, 0.015), (0, 0.15, 0.012)], [0.010, 0.007, 0.010], "MAT_RvIvory", 8, 3)
    # Tamboret
    with group((0.10, -0.60, 0), (0, 0, 0.35)):
        for s in (-1, 1):
            for t in (-1, 1):
                cabriole(s * 0.165, t * 0.115, 0.40, "MAT_FnLacquer", s, t, 0.85)
        oval([(0.355, 0.215, 0.165, 0.165, 5), (0.405, 0.220, 0.170, 0.170, 5)], "MAT_FnLacquer", 32, angle=40)
        cushion((0.43, 0.33, 0.085), (0, 0, 0.437), "MAT_FnVelvetGold", 0.35, r=0.040, wrinkle=0.003, n=10, piping=BRASS, sag=0.008)
    settle()


def _dome(w, r, h, z, t):
    """Tapa de volta buida, amb la frontissa a y = 0 i la boca cap avall."""
    n = 14
    pts = [(-r + -r * cos(pi * i / n), z + h * sin(pi * i / n) ** 0.8) for i in range(n + 1)]
    k = (r - t) / r
    inner = [(-r - (r * k) * cos(pi * i / n), z + (h - t) * sin(pi * i / n) ** 0.8) for i in range(n + 1)]
    return pts, inner


def trunk():
    """Bagul de viatge de tapa bombada, mig obert, amb llistons, ferramenta i roba a dins."""
    w, d, h, mat = 0.92, 0.50, 0.40, "MAT_RvCanvasOlive"
    t = 0.014
    for s in (-1, 1):
        box((t, d, h), (s * (w - t) / 2, 0, h / 2 + 0.022), mat, 0.002)
        box((w - 2 * t + 0.002, t, h - 0.002), (0, s * (d - t) / 2, h / 2 + 0.022), mat, 0.002)
        for y in (-0.19, 0.19):
            box((0.10, 0.05, 0.022), (s * 0.36, y, 0.0125), OAK, 0.005)
    box((w - 0.02, d - 0.02, 0.012), (0, 0, 0.030), "MAT_FnPaperOld", 0.0)
    for y, f in ((-d / 2 - 0.006, 1), (d / 2 + 0.006, -1)):
        for x in (-0.30, 0.0, 0.30):
            box((0.052, 0.017, h - 0.05), (x, y, h / 2 + 0.022), OAK, 0.005)
        for z in (0.040, h + 0.005):
            box((w + 0.012, 0.010, 0.036), (0, y + f * 0.0025, z), IRON, 0.002)
    for s in (-1, 1):
        for z in (0.040, h + 0.005):
            box((0.010, d + 0.012, 0.036), (s * (w / 2 + 0.002), 0, z), IRON, 0.002)
        for y in (-1, 1):
            for z in (0.05, h - 0.006):
                box((0.075, 0.075, 0.075), (s * (w / 2 - 0.028), y * (d / 2 - 0.028), z), BRASS, 0.014, segs=2)
        pipe([(s * (w / 2 + 0.004), -0.085, 0.25), (s * (w / 2 + 0.032), -0.070, 0.235), (s * (w / 2 + 0.034), 0.070, 0.235), (s * (w / 2 + 0.004), 0.085, 0.25)], 0.011, LEATHER, 0.025, 8, 3)
        for y in (-0.085, 0.085):
            box((0.008, 0.045, 0.040), (s * (w / 2 + 0.003), y, 0.25), BRASS, 0.003)
    box((0.085, 0.010, 0.10), (0, -d / 2 - 0.0175, h - 0.040), BRASS, 0.003)
    cyl(0.012, 0.006, (0, -d / 2 - 0.0235, h - 0.045), IRON, (pi / 2, 0, 0), 14)
    with group((0, d / 2, h + 0.030), (-0.80, 0, 0)):
        pts, inner = _dome(w, d / 2, 0.155, 0.0, 0.014)
        ringpts = pts + list(reversed(inner))
        o = loft([[(x, a, b) for a, b in ringpts] for x in (-w / 2 + 0.004, 0, w / 2 - 0.004)], "Tapa", mat)
        L._shade(o, 40)
        add(o)
        for s in (-1, 1):
            add(loft([[(s * (w / 2 - e), a, b) for a, b in pts] for e in (0.002, 0.014)], "Testera", mat))
            tube([(s * (w / 2 - 0.003), a, b) for a, b in pts], 0.010, IRON, 6)
        for x in (-0.30, 0.0, 0.30):
            strip = [(x, a, b) for a, b in pts]
            nrm = [(-d / 2 + (a + d / 2) * 1.030, b * 1.055 + 0.002) for a, b in pts]
            q = nrm + [(a, b) for a, b in reversed(pts)]
            o = loft([[(x + e, a, b) for a, b in q] for e in (-0.026, 0.026)], "Llisto", OAK)
            L._shade(o, 40)
            add(o)
            _ = strip
        for y in (-d + 0.004, -0.004):
            box((w + 0.008, 0.014, 0.034), (0, y, 0.014), IRON, 0.002)
        box((0.045, 0.008, 0.085), (0, -d - 0.006, -0.012), BRASS, 0.003)
    for x in (-0.28, 0.28):
        cyl(0.008, 0.09, (x, d / 2 + 0.007, h + 0.030), BRASS, (0, pi / 2, 0), 10)
    tube([(w / 2 - 0.03, 0.02, h), (w / 2 - 0.03, 0.075, h + 0.17)], 0.004, BRASS, 6)
    folded(-0.22, 0.0, 0.20, 0.36, 0.36, [WOOL, LINEN, "MAT_RvCanvasRed"], 0.055, 4)
    box((0.86, 0.45, 0.16), (0, 0, 0.115), "MAT_FnPaperOld", 0.004)
    heap(0.20, -0.02, 0.21, 0.22, 0.20, 0.17, "MAT_RvTweedBrown", 6)
    lay([(-0.12, 0.31), (-0.20, 0.435), (-0.256, 0.442), (-0.285, 0.39), (-0.288, 0.30), (-0.290, 0.20)], 0.14, 0.33, LINEN, 0.014, 2, 18, 10, 0.005, "y", 32)


def blanket_chest():
    """Cofre de peus de llit amb tres arcs tallats, seient entapissat i mantes a sobre."""
    w, d = 1.16, 0.44
    box((w, d, 0.335), (0, 0, 0.250), WAL, 0.006)
    for z, a, t in ((0.080, 0.05, 0.040), (0.112, 0.025, 0.024)):
        box((w + a, d + a, t), (0, 0, z), WAL, 0.008, segs=3)
    for s in (-1, 1):
        for t in (-1, 1):
            turn([(0, 0), (0.030, 0), (0.045, 0.018), (0.044, 0.040), (0.030, 0.062), (0, 0.062)], WAL, (s * 0.53, t * 0.17, 0), segs=16, smooth=2)
    y = -d / 2
    for i, x in enumerate((-0.37, 0.0, 0.37)):
        def hi(q, x=x):
            return 0.285 + 0.085 * max(0.0, 1 - ((q - x) / 0.135) ** 2) ** 0.5
        arch(x - 0.135, x + 0.135, lambda q: 0.150, hi, y - 0.001, 0.010, BURL, 16, 0.002)
        tube([(x - 0.137, y - 0.004, 0.1535)] + [(x - 0.137 + 0.274 * k / 16, y - 0.004, hi(x + (-0.137 + 0.274 * k / 16) * 0.985) + 0.002) for k in range(17)] + [(x + 0.137, y - 0.004, 0.1535), (x - 0.137, y - 0.004, 0.1535)], 0.0085, WAL, 8)
        for k in range(8):
            petal(x, 0.255, tau * k / 8 + pi / 8, 0.070 if k % 2 else 0.055, 0.013, y - 0.005, WAL)
        cyl(0.012, 0.012, (x, y - 0.010, 0.255), WAL, (pi / 2, 0, 0), 12, 0.004)
        if i < 2:
            turn([(0.020, 0), (0.022, 0.012), (0.013, 0.03), (0.018, 0.12), (0.013, 0.21), (0.022, 0.228), (0.020, 0.24)], WAL, (x + 0.185, y - 0.002, 0.148), segs=14, smooth=2)
    box((w + 0.045, d + 0.045, 0.028), (0, -0.002, 0.434), WAL, 0.010, segs=3)
    cushion((w - 0.02, d - 0.02, 0.080), (0, 0, 0.484), "MAT_FnVelvetRed", 0.15, r=0.034, wrinkle=0.004, n=12, piping=BRASS, sag=0.010)
    top = folded(-0.28, 0.0, 0.527, 0.44, 0.34, [WOOL, "MAT_RvCanvasSand", LINEN], 0.050, 2)
    cushion((0.36, 0.26, 0.10), (-0.27, 0.0, top + 0.046), LINEN, 0.6, (0, 0, 0.2), 0.048, 0.010, 8)
    lay([(-0.264, 0.17), (-0.266, 0.38), (-0.264, 0.475), (-0.232, 0.538), (-0.12, 0.543), (0.08, 0.541)], 0.18, 0.46, "MAT_RvKnitGrey", 0.012, 3, 28, 14, 0.009, "y", 30, 0.02)


def valet():
    """Galant de nit amb americana, corbata, pantalons a la barra i sabates."""
    for s in (-1, 1):
        pipe([(s * 0.16, 0.02, 0.10), (s * 0.16, 0.06, 0.60), (s * 0.11, 0.06, 1.05)], 0.013, MAH, 0.2, 10, 5)
        pipe([(s * 0.18, -0.21, 0.014), (s * 0.18, -0.12, 0.050), (s * 0.18, 0.05, 0.095), (s * 0.18, 0.21, 0.014)], 0.015, MAH, 0.10, 10, 4)
    for z, y in ((0.15, 0.028), (0.60, 0.061)):
        cyl(0.010, 0.33, (0, y, z), MAH, (0, pi / 2, 0), 12)
    for y in (-0.13, -0.05):
        cyl(0.008, 0.37, (0, y, 0.062 + (y + 0.13) * 0.30), MAH, (0, pi / 2, 0), 10)
    # Penjador ample tallat
    tube([(-0.225, 0.045, 1.045), (-0.16, 0.050, 1.095), (0, 0.058, 1.125), (0.16, 0.050, 1.095), (0.225, 0.045, 1.045)], [0.013, 0.020, 0.022, 0.020, 0.013], MAH, 12, 4)
    turn([(0, 0), (0.012, 0), (0.010, 0.015), (0.017, 0.032), (0.009, 0.048), (0, 0.050)], MAH, (0, 0.058, 1.140), segs=12, smooth=2)
    with group((0, 0.050, 1.192)):
        garment(0.46, 0.66, "MAT_RvTweedBrown", 2.0, 1.02, 0.60, 0.056, False)
        for m in (-1, 1):  # solapes i obertura
            add(L.prism_xz([(m * 0.012, -0.40), (m * 0.085, -0.225), (m * 0.105, -0.190), (m * 0.088, -0.185), (m * 0.070, -0.100), (m * 0.046, -0.094)], 0.007, 0, "MAT_RvTweedBrown", 0.002, (0, -0.0665, 0), (-0.02, 0, 0)))
            box((0.10, 0.007, 0.040), (m * 0.125, -0.0675, -0.535), "MAT_RvTweedBrown", 0.003)
        add(L.prism_xz([(-0.044, -0.094), (0.044, -0.094), (0.004, -0.37), (-0.004, -0.37)], 0.006, 0, LINEN, 0.0, (0, -0.0625, 0), (-0.02, 0, 0)))
        add(L.prism_xz([(-0.014, -0.108), (0.014, -0.108), (0.009, -0.132), (0.017, -0.31), (0.0, -0.345), (-0.017, -0.31), (-0.009, -0.132)], 0.005, 0, "MAT_FnVelvetRed", 0.0015, (0, -0.0675, 0), (-0.02, 0, 0)))
        for z in (-0.43, -0.52):
            cyl(0.010, 0.005, (0.012, -0.068, z), "MAT_FnBakelite", (pi / 2, 0, 0), 12)
    drape(-0.125, 0.125, 0.061, 0.604, 0.42, 0.36, "MAT_RvVelvetBlack", 5, r=0.012, amp=0.010, freq=40)
    for x, a in ((-0.075, 0.06), (0.070, -0.12)):
        with group((x, -0.095, 0.0705), (0.29, 0, a)):
            shoe("MAT_RvLeatherBlack", ln=0.27)


ASSETS = {
    "RV_DresserOpenDrawer": (dresser, "Còmoda de noguera amb sobre de marbre i un calaix obert amb roba", "terra", ["casa", "dormitori", "mansio"]),
    "RV_ChestTallDrawers": (tall_chest, "Calaixera alta de roure amb retrat i capsa de barret", "terra", ["casa", "dormitori"]),
    "RV_WardrobeMoonMirror": (wardrobe_moon, "Armari de lluna déco amb mirall rodó i maleta a sobre", "terra", ["casa", "dormitori", "mansio", "deco"]),
    "RV_WardrobeOpenClothes": (wardrobe_open, "Armari obert amb roba penjada, barret i sabates", "terra", ["casa", "dormitori", "mansio", "poble"]),
    "RV_VanityTriptych": (vanity, "Tocador déco amb mirall tríptic i tamboret", "terra", ["casa", "dormitori", "mansio", "deco", "teatre"]),
    "RV_TravelTrunk": (trunk, "Bagul de viatge de tapa bombada, mig obert", "terra", ["casa", "dormitori", "golfes", "magatzem", "motel"]),
    "RV_BlanketChest": (blanket_chest, "Cofre de peus de llit amb arcs tallats i mantes", "terra", ["casa", "dormitori", "mansio", "esglesia"]),
    "RV_ValetStand": (valet, "Galant de nit amb americana, pantalons i sabates", "terra", ["casa", "dormitori", "mansio", "motel"]),
}
_ = (bar, bottle, scroll, sheet, nz)
