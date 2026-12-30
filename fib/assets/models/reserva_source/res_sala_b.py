"""Mobles de paret, taules, televisor i música de la sala d'estar."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector

from furn_home import carcass, leg, stains
from furn_lib import (ball, bar, book, books, bottle, box, cushion, cyl, group, knob, merge, pipe, ring, sheet, turn)
from res_sala_lib import (bend, blob, cabriole, decal, face, fringe, line, loop, oval, pad, side, skin, smooth2, studs, top, tube)

FAMILY = "mobiliari"
WAL, OAK, TEAK, BRASS, CHROME = "MAT_FnWalnut", "MAT_FnOak", "MAT_FnTeak", "MAT_FnBrass", "MAT_FnChrome"
MAH, BURL, SHADOW, BAK, CROCHET = "MAT_RvMahogany", "MAT_FnBurl", "MAT_FnShadow", "MAT_FnBakelite", "MAT_FnCrochet"
PAPER, GOLD = "MAT_FnPaper", "MAT_RvGold"


def pan(size, loc, mat, r=0.004, rot=(0, 0, 0)):
    """Tauler amb el cantell matat d'un sol pas: a contrallum n'hi ha prou."""
    return box(size, loc, mat, r, rot, 1)


def panel_door(x, z, w, h, y, mat, inner=None, ajar=0.0, hinge=-1, handle=True):
    """Porta de plafó amb motllura de llautó i tirador; `ajar` l'obre per la frontissa."""
    with group((x + hinge * w / 2, y, z), (0, 0, hinge * ajar)):
        o = -hinge * w / 2
        pan((w - 0.004, 0.020, h - 0.004), (o, 0, 0), mat, 0.003)
        pan((w - 0.10, 0.016, h - 0.10), (o, -0.009, 0), inner or mat, 0.007)
        for s in (-1, 1):
            pan((w - 0.084, 0.006, 0.006), (o, -0.012, s * (h / 2 - 0.045)), BRASS, 0.0015)
            pan((0.006, 0.0062, h - 0.084), (o + s * (w / 2 - 0.045), -0.012, 0), BRASS, 0.0015)
        if handle:
            knob(o - hinge * (w / 2 - 0.024), -0.010, 0.04, 0.012, BRASS)


# --- Figuretes i peces petites ------------------------------------------------------

def bull(x, y, z, a=0.0, k=1.0):
    with group((x, y, z), (0, 0, a), k):
        m = "MAT_RvPlasticBlack"
        bend([(-0.078, 0, 0.076, 0.010), (-0.066, 0, 0.082, 0.026), (-0.02, 0, 0.082, 0.029), (0.030, 0, 0.092, 0.036), (0.062, 0, 0.098, 0.025), (0.088, 0, 0.086, 0.017), (0.108, 0, 0.066, 0.010)], 0, m, 3, 10)
        for px, q in ((-0.058, 0.010), (0.045, -0.012)):
            for s in (-1, 1):
                bend([(px, s * 0.014, 0.078, 0.013), (px + q, s * 0.016, 0.038, 0.007), (px, s * 0.016, 0.002, 0.007)], 0, m, 3, 7)
        for s in (-1, 1):
            bend([(0.088, s * 0.010, 0.098, 0.0045), (0.094, s * 0.034, 0.106, 0.0035), (0.108, s * 0.036, 0.124, 0.001)], 0, "MAT_RvBone", 3, 6)
        bend([(-0.080, 0, 0.088, 0.003), (-0.096, 0.004, 0.070, 0.0025), (-0.092, 0.006, 0.035, 0.005)], 0, m, 3, 6)


def flamenca(x, y, z, a=0.0, k=1.0):
    """Nina de flamenca amb vestit de volants, braços enlaire i pinta."""
    with group((x, y, z), (0, 0, a), k):
        red, skin_ = "MAT_RvCanvasRed", "MAT_RvIvory"
        prof = [(0, 0.002), (0.088, 0.0), (0.094, 0.010), (0.074, 0.040), (0.080, 0.046), (0.060, 0.076), (0.066, 0.082), (0.044, 0.110), (0.030, 0.135), (0.018, 0.160), (0.021, 0.180), (0.024, 0.198), (0.014, 0.212), (0, 0.213)]
        turn(prof, red, segs=24)
        for r, zz in ((0.093, 0.008), (0.079, 0.046), (0.065, 0.082)):
            ring(r, 0.0022, (0, 0, zz), "MAT_RvFlowerWhite", a=24, b=5)
        turn([(0, 0.206), (0.007, 0.208), (0.007, 0.222), (0.015, 0.232), (0.016, 0.246), (0.010, 0.258), (0, 0.260)], skin_, segs=12)
        turn([(0, 0.236), (0.0165, 0.236), (0.0175, 0.250), (0.010, 0.264), (0, 0.265)], "MAT_RvVelvetBlack", (0, 0.004, 0), segs=12)
        for s in (-1, 1):
            bend([(s * 0.020, 0, 0.202, 0.0055), (s * 0.052, -0.006, 0.222, 0.0045), (s * 0.034, -0.010, 0.276, 0.003), (s * 0.018, -0.010, 0.292, 0.004)], 0, skin_, 3, 6)
        face([(-0.010, 0.256), (0.010, 0.256), (0.015, 0.284), (0.0, 0.290), (-0.015, 0.284)], 0.003, 0.012, "MAT_RvBone", 0.0)


def tv_antenna(x, y, z, spread=0.6):
    turn([(0, 0), (0.050, 0), (0.046, 0.014), (0.024, 0.030), (0, 0.032)], BAK, (x, y, z), segs=18)
    for s in (-1, 1):
        d = Vector((s * spread, 0.05, 0.75)).normalized()
        o = Vector((x + s * 0.014, y, z + 0.022))
        pipe([o, o + d * 0.24], 0.0032, CHROME, 0, 6, 1)
        pipe([o + d * 0.23, o + d * (0.43 + 0.05 * s)], 0.0019, CHROME, 0, 5, 1)


def tv_set(w, h, d, loc, case, mask, broken=False, tail=0.13):
    """Televisor de vàlvules: caixa arrodonida, màscara, vidre bombat i darrere aprimat."""
    x, y, z = loc
    with group((x, y, z + h / 2)):
        face(oval(w / 2, h / 2, 44, 9.0), d, 0, case, 0.010)
        f = -d / 2
        face(oval(w / 2 - 0.018, h / 2 - 0.018, 44, 9.0), 0.016, f - 0.004, mask, 0.004)
        sw, sh, sx, sz = w * 0.66, h * 0.76, -w * 0.115, h * 0.035
        with group((sx, f - 0.012, sz)):
            loop([(a, 0, b) for a, b in oval(sw / 2, sh / 2, 28, 5.0)], 0.0075, GOLD, 1, 6)
            if broken:
                face(oval(sw / 2, sh / 2, 28, 5.0), 0.004, 0.001, SHADOW, 0.0)
                rng = random.Random(3)
                o = oval(sw / 2 * 0.98, sh / 2 * 0.98, 22, 5.0)
                for i in range(22):
                    a, b = o[i], o[(i + 1) % 22]
                    k = rng.uniform(0.35, 0.85)
                    m = ((a[0] + b[0]) / 2 * k + rng.uniform(-.02, .02), (a[1] + b[1]) / 2 * k)
                    face([a, b, m], 0.004, -0.006 - 0.0012 * (i % 3), "MAT_FnGlassDirty", 0.0)
            else:
                pad(lambda u, v: ((u - 0.5) * sw, 0.004, (v - 0.5) * sh), 14, 12, 0.055, "MAT_FnScreen", 5.0, wrinkle=0.0)
        cx = w * 0.355
        for k in range(2):
            turn([(0, 0), (0.027, 0), (0.027, 0.006), (0.019, 0.010), (0.017, 0.026), (0, 0.027)], GOLD, (cx, f - 0.011, h * (0.29 - 0.17 * k)), (pi / 2, 0, 0), 18)
            pan((0.0035, 0.004, 0.018), (cx, f - 0.0385, h * (0.29 - 0.17 * k) + 0.004), BAK, 0.0)
        for k in range(8):
            pan((w * 0.17, 0.005, 0.005), (cx, f - 0.013, -h * 0.02 - 0.017 * k), BAK, 0.0015)
        for k in range(4):
            cyl(0.006, 0.012, (cx - 0.030 + 0.020 * k, f - 0.014, -h * 0.36), "MAT_RvIvory", (pi / 2, 0, 0), 10)
        # Darrere: tapa que s'aprima, reixeta i coll del tub
        blob(lambda a, v: (_sq(a, 0) * w * (0.44 - 0.17 * v ** 1.5), d / 2 - 0.004 + tail * v, _sq(a, 1) * h * (0.42 - 0.16 * v ** 1.5) - 0.01 * v), 32, 4, BAK, 40.0)
        for k in range(6):
            pan((w * 0.36, 0.006, 0.005), (0, d / 2 + tail - 0.002, -0.055 + 0.022 * k), SHADOW, 0.0)
        bend([(w * 0.2, d / 2 + tail * 0.5, -h * 0.3), (w * 0.27, d / 2 + tail + 0.03, -h * 0.40), (w * 0.30, d / 2 + tail, -h * (0.8 if tail > 0.1 else 0.49))], 0.0035, BAK, 5, 6)


def _sq(a, i, p=7.0):
    c = (cos(a), sin(a))[i]
    return abs(c) ** (2 / p) * (1 if c >= 0 else -1)


def tv_valve(broken=False):
    """Televisor de noguera amb potes, tapet de ganxet, toro i flamenca."""
    for s in (-1, 1):
        for t in (-1, 1):
            leg(s * 0.26, t * 0.12, 0.425, 0.020, 0.011, (s * 0.065, t * 0.055), WAL)
    for y in (-0.12, 0.12):
        pan((0.60, 0.028, 0.045), (0, y, 0.420), WAL, 0.006)
    for s in (-1, 1):
        pan((0.028, 0.236, 0.040), (s * 0.27, 0, 0.420), WAL, 0.006)
    tv_set(0.70, 0.50, 0.36, (0, 0, 0.440), BURL, "MAT_RvPlasticWhite", broken)
    if broken:
        with group((0.30, -0.33, 0.052), (pi / 2 + 0.13, 0, 0.5)):
            tv_antenna(0, 0, 0, 0.7)
        rng = random.Random(9)
        for _ in range(16):
            x, y = rng.uniform(-0.32, 0.22), rng.uniform(-0.50, -0.22)
            with group((x, y, 0.004), (rng.uniform(-0.12, 0.12), rng.uniform(-0.12, 0.12), rng.uniform(0, 6))):
                q = rng.uniform(0.012, 0.045)
                top([(-q, -q * 0.5), (q * 0.9, -q * 0.3), (q * 0.1, q)], 0, 0.003, "MAT_FnGlassDirty", 0.0)
        bull(-0.16, 0.02, 0.941, 0.4, 0.95)
        return

    def doily(u, v):
        x, y = (u - 0.5) * 0.44, 0.13 - 0.42 * v
        over = max(0.0, -0.188 - y)
        return x, y + over * 0.97, 0.9425 - over * 0.95 + 0.0015 * sin(u * 40) * sin(v * 38) - (0.012 * abs(sin(u * 6 * pi)) if v > 0.97 else 0)
    sheet(doily, 24, 20, 0.0024, CROCHET)
    flamenca(-0.17, 0.02, 0.944, 0.25)
    bull(0.03, -0.03, 0.944, pi - 0.35, 0.95)
    tv_antenna(0.285, 0.06, 0.941)


# --- Música --------------------------------------------------------------------------

def turntable(r=0.15, disc="MAT_RvPlasticBlack", mark="MAT_FnBookRed", arm=0.23):
    """Plat amb disc i braç; origen al centre del plat."""
    turn([(0, 0), (r * 0.98, 0), (r, 0.004), (r, 0.016), (r * 0.96, 0.019), (0, 0.019)], CHROME, segs=36)
    prof = [(0, 0.018), (r * 0.97, 0.018), (r * 0.975, 0.0215)]
    for k in range(5):
        q = 0.93 - 0.115 * k
        prof += [(r * q, 0.0225), (r * (q - 0.05), 0.0218)]
    turn(prof + [(r * 0.36, 0.0225), (0, 0.0225)], disc, segs=36)
    turn([(0, 0.021), (r * 0.33, 0.021), (r * 0.33, 0.0238), (0, 0.0238)], mark, segs=24)
    turn([(0, 0.02), (0.0035, 0.02), (0.003, 0.034), (0, 0.036)], CHROME, segs=8)
    turn([(0, 0), (0.026, 0), (0.024, 0.012), (0.012, 0.018), (0.012, 0.042), (0, 0.044)], CHROME, (r + 0.055, 0.085, 0), segs=16)
    bend([(r + 0.062, 0.120, 0.040, 0.010), (r + 0.055, 0.085, 0.040, 0.007), (r + 0.045, -0.02, 0.043, 0.0045), (r * 0.80, 0.085 - arm * 0.62, 0.042, 0.0045), (r * 0.70, 0.085 - arm * 0.72, 0.036, 0.008), (r * 0.62, 0.085 - arm * 0.80, 0.031, 0.007)], 0, "MAT_RvIvory", 3, 8)


def radiogram():
    """Moble-ràdio amb tocadiscos sota la tapa, dial, altaveu i discos."""
    w, d, z0, z1 = 1.24, 0.42, 0.24, 0.76
    for s in (-1, 1):
        for t in (-1, 1):
            leg(s * 0.50, t * 0.13, 0.25, 0.022, 0.012, (s * 0.05, t * 0.045), WAL)
        pan((0.024, d, z1 - z0), (s * (w / 2 - 0.012), 0, (z0 + z1) / 2), BURL, 0.005)
    pan((w - 0.046, d - 0.004, 0.024), (0, 0, z0 + 0.013), BURL)
    pan((w - 0.050, 0.012, z1 - z0 - 0.02), (0, d / 2 - 0.010, (z0 + z1) / 2), WAL, 0.0)
    for x in (-0.20, 0.22):
        pan((0.018, d - 0.03, 0.388 if x < 0 else z1 - z0 - 0.04), (x, -0.004, 0.452 if x < 0 else (z0 + z1) / 2), BURL, 0.0)
    # Fons del pou del tocadiscos i tapa fixa de la dreta
    pan((0.79, d - 0.036, 0.016), (-0.198, -0.002, 0.652), "MAT_RvPlasticWhite", 0.0)
    pan((0.79, 0.016, 0.022), (-0.198, -d / 2 + 0.010, z1 - 0.012), BURL)
    pan((w - 0.835, d - 0.002, 0.022), (0.408, 0, z1 - 0.0115), BURL)
    with group((-0.27, 0.0, 0.660)):
        turntable(0.148, "MAT_RvPlasticBlack", "MAT_FnBookRed", 0.24)
        for k in range(3):
            turn([(0, 0), (0.014, 0), (0.012, 0.014), (0, 0.015)], "MAT_RvIvory", (0.36, -0.13 + 0.05 * k, 0), segs=12)
    # Tapa oberta, amb braç de suport
    with group((-0.198, d / 2 - 0.008, z1 + 0.002), (-1.75, 0, 0)):
        pan((0.79, d - 0.006, 0.020), (0, -d / 2 + 0.004, 0.010), BURL)
        pan((0.70, d - 0.09, 0.006), (0, -d / 2 + 0.004, -0.002), "MAT_FnVelvetRed", 0.002)
    pipe([(0.170, -0.02, 0.735), (0.170, 0.238, 0.970)], 0.003, BRASS, 0, 6, 1)
    # Altaveu: tela i llistons
    y = -d / 2
    pan((0.392, 0.012, 0.460), (-0.405, y + 0.016, 0.496), "MAT_FnDrape", 0.0)
    for k in range(9):
        pan((0.010, 0.014, 0.455), (-0.565 + 0.040 * k, y + 0.006, 0.496), GOLD if k % 4 == 0 else WAL, 0.003)
    # Ràdio: dial de vidre, tecles i dos botons
    pan((0.400, 0.014, 0.378), (0.010, y + 0.012, 0.455), WAL, 0.003)
    pan((0.350, 0.010, 0.130), (0.010, y + 0.003, 0.555), GOLD, 0.004)
    pan((0.332, 0.008, 0.112), (0.010, y - 0.0015, 0.555), "MAT_FnGlassAmber", 0.002)
    for r in range(3):
        for k in range(10):
            pan((0.016 if (k + r) % 3 else 0.022, 0.0016, 0.003), (-0.132 + 0.031 * k, y - 0.0062, 0.588 - 0.028 * r), PAPER, 0.0)
    pan((0.0022, 0.002, 0.092), (0.045, y - 0.0080, 0.555), "MAT_FnRed", 0.0)
    for k in range(6):
        pan((0.036, 0.022, 0.016), (-0.090 + 0.040 * k, y - 0.002 + (0.006 if k == 2 else 0), 0.462), "MAT_RvIvory", 0.004)
    for s in (-1, 1):
        turn([(0, 0), (0.032, 0), (0.032, 0.006), (0.024, 0.010), (0.022, 0.028), (0.008, 0.031), (0, 0.030)], GOLD, (0.010 + s * 0.120, y + 0.004, 0.360), (pi / 2, 0, 0), 20)
    # Discos en el compartiment obert; la porta corredissa és a mig camí
    rng = random.Random(4)
    x = 0.255
    while x < 0.52:
        m = rng.choice(("MAT_FnBookRed", "MAT_FnPaperOld", "MAT_FnBookBlue", "MAT_FnBookGreen", PAPER))
        pan((0.0045, 0.31, 0.31), (x, 0.01 + rng.uniform(-0.012, 0.012), 0.424), m, 0.0, (0, rng.uniform(0.01, 0.06), 0))
        x += rng.uniform(0.009, 0.020)
    pan((0.200, 0.012, 0.460), (0.492, y + 0.012, 0.498), BURL, 0.003)
    turn([(0, 0), (0.022, 0), (0.020, -0.004), (0, -0.005)], BRASS, (0.425, y + 0.0035, 0.50), (-pi / 2, 0, 0), 16)


def record_portable():
    """Tocadiscos de maleta obert, amb un disc petit i dues fundes."""
    red, cream = "MAT_FnVinylRust", "MAT_RvLeatherCream"
    top(oval(0.185, 0.150, 40, 9.0), 0.008, 0.088, red, 0.008)
    top(oval(0.187, 0.152, 40, 9.0), 0.078, 0.086, CHROME, 0.002)
    top(oval(0.172, 0.137, 40, 9.0), 0.080, 0.094, cream, 0.003)
    for s in (-1, 1):
        for t in (-1, 1):
            cyl(0.012, 0.012, (s * 0.14, t * 0.11, 0.005), "MAT_FnRubber", segs=10)
    with group((-0.040, 0.005, 0.094)):
        turntable(0.108, "MAT_RvPlasticBlack", "MAT_FnMustardPlastic", 0.18)
    for k in range(2):
        turn([(0, 0), (0.013, 0), (0.011, 0.012), (0, 0.013)], CHROME, (0.135, -0.105 + 0.036 * k, 0.094), segs=14)
    # Tapa amb altaveu, recolzada enrere
    with group((0, 0.156, 0.092), (1.86, 0, 0)):
        with group((0, 0.150, 0)):
            top(oval(0.185, 0.150, 40, 9.0), -0.040, 0.020, red, 0.008)
            top(oval(0.187, 0.152, 40, 9.0), 0.008, 0.016, CHROME, 0.002)
            top(oval(0.168, 0.133, 40, 9.0), 0.012, 0.0245, cream, 0.002)
            top(oval(0.110, 0.078, 32, 3.0), 0.020, 0.0262, SHADOW, 0.0)
            for k in range(9):
                yy = -0.066 + 0.0165 * k
                ww = 0.108 * (1 - (abs(yy) / 0.082) ** 3) ** (1 / 3)
                pan((2 * ww, 0.005, 0.005), (0, yy, 0.0275), GOLD, 0.001)
    for s in (-1, 1):
        pan((0.030, 0.012, 0.018), (s * 0.12, 0.154, 0.090), CHROME, 0.002)
        pan((0.022, 0.006, 0.026), (s * 0.10, -0.153, 0.066), CHROME, 0.002)
    pipe([(-0.050, -0.148, 0.050), (-0.050, -0.178, 0.050), (0.050, -0.178, 0.050), (0.050, -0.148, 0.050)], 0.0065, red, 0.02, 8, 3)
    bend([(0.185, 0.08, 0.03), (0.25, 0.10, 0.006), (0.27, 0.0, 0.005), (0.235, -0.08, 0.005), (0.29, -0.13, 0.005)], 0.003, BAK, 5, 6)
    for i, (m, a) in enumerate((("MAT_FnBookBlue", 0.35), (PAPER, -0.12))):
        with group((-0.275 - 0.015 * i, -0.055 + 0.02 * i, 0.0025 + 0.004 * i), (0, 0, a)):
            pan((0.178, 0.178, 0.0035), (0, 0, 0), m, 0.0)
            turn([(0, 0), (0.044, 0), (0.044, 0.0015), (0, 0.0015)], "MAT_FnMustardPlastic" if i else "MAT_RvLeatherCream", (0, 0, 0.001), segs=20)


# --- Taules --------------------------------------------------------------------------

def table_camilla():
    """Taula camilla amb faldilles obertes al davant: s'hi veu la tarima amb el braser."""
    fab = "MAT_FnVelvetRed"
    turn([(0, 0.715), (0.470, 0.715), (0.478, 0.722), (0.478, 0.738), (0.470, 0.745), (0, 0.745)], "MAT_FnPine", segs=40)
    for i in range(4):
        a = pi / 4 + pi / 2 * i
        pipe([(0.36 * cos(a), 0.36 * sin(a), 0.0), (0.33 * cos(a), 0.33 * sin(a), 0.718)], 0.020, "MAT_FnPine", 0, 10, 1)
    # Tarima amb forat i braser de coure
    turn([(0.195, 0.095), (0.365, 0.095), (0.372, 0.105), (0.365, 0.118), (0.195, 0.118), (0.195, 0.095)], "MAT_FnPine", segs=36)
    turn([(0, 0.040), (0.110, 0.045), (0.185, 0.085), (0.198, 0.122), (0.262, 0.124), (0.266, 0.130), (0.262, 0.134), (0.190, 0.133), (0.172, 0.092), (0.10, 0.060), (0, 0.055)], "MAT_FnCopper", segs=36)
    blob(lambda a, v: (0.172 * cos(a) * (1 - v ** 3), 0.172 * sin(a) * (1 - v ** 3), 0.088 + 0.045 * v + 0.006 * sin(5 * a) * v * (1 - v) * 4), 26, 5, "MAT_RvAsh")
    rng = random.Random(6)
    for i in range(12):
        a, r = rng.uniform(0, tau), rng.uniform(0.01, 0.09)
        cushion((0.036, 0.028, 0.022), (r * cos(a), r * sin(a), 0.133), "MAT_FnCoal", 0.2, (rng.uniform(-.3, .3), 0, a), 0.009, 0.006, 4, seed=i)
    bend([(0.10, -0.02, 0.150, 0.004), (0.17, -0.14, 0.170, 0.004), (0.22, -0.27, 0.150, 0.006)], 0, BRASS, 4, 7)
    top([(a * 0.9 + 0.09, b) for a, b in oval(0.035, 0.026, 14, 2.4)], 0.139, 0.143, BRASS, 0.0)

    def skirt(u, v):
        a0 = 0.36 + 0.32 * v ** 0.7
        a = a0 + (tau - 2 * a0) * u
        wave = 0.030 * v ** 0.8 * sin(a * 19 + 1.6 * sin(a * 3)) + 0.012 * v * sin(a * 7)
        r = 0.484 + 0.085 * v ** 1.4 + wave
        if u in (0.0, 1.0):
            r += 0.02 * v
        return r * sin(a), -r * cos(a), 0.7475 - 0.735 * v ** 0.97 + (0.004 if v < 0.01 else 0)
    sheet(skirt, 150, 10, 0.005, fab)
    turn([(0, 0.7462), (0.483, 0.7462), (0.488, 0.748), (0.484, 0.7505), (0, 0.7505)], fab, segs=40)
    # Tapet de puntes, amb la vora de petxines
    blob(lambda a, v: ((0.36 + 0.018 * abs(sin(a * 12)) * (1 if v in (0, 1) else 1)) * cos(a), (0.36 + 0.018 * abs(sin(a * 12))) * sin(a), 0.7495 + 0.0035 * v), 96, 1, CROCHET)
    for r in (0.12, 0.22, 0.32):
        ring(r, 0.0022, (0, 0, 0.7535), "MAT_FnLinen", a=36, b=4)
    # Tassa, ampolla d'anís, sucrera i baralla
    turn([(0, 0), (0.030, 0.0), (0.066, 0.010), (0.070, 0.015), (0.045, 0.010), (0, 0.007)], "MAT_FnPorcelain", (-0.15, -0.17, 0.754), segs=24)
    turn([(0, 0.006), (0.022, 0.006), (0.036, 0.030), (0.041, 0.058), (0.038, 0.058), (0.030, 0.030), (0, 0.016)], "MAT_FnPorcelain", (-0.15, -0.17, 0.754), segs=24)
    pipe([(-0.114, -0.17, 0.802), (-0.090, -0.17, 0.802), (-0.094, -0.17, 0.780), (-0.118, -0.17, 0.778)], 0.0035, "MAT_FnPorcelain", 0.012, 7, 3)
    blob(lambda a, v: ((0.038 * (1 - max(0, v - 0.62) * 1.9 if v < 0.92 else 0.32) + 0.0018 * (1 if v < 0.6 and int(a / tau * 24 + 0.5) % 2 else 0)) * cos(a) + 0.12, (0.038 * (1 - max(0, v - 0.62) * 1.9 if v < 0.92 else 0.32) + 0.0018 * (1 if v < 0.6 and int(a / tau * 24 + 0.5) % 2 else 0)) * sin(a) + 0.10, 0.754 + 0.25 * v), 24, 13, "MAT_FnGlassClear", 25)
    cyl(0.014, 0.03, (0.12, 0.10, 1.012), "MAT_FnCork", segs=12)
    for i in range(7):
        with group((0.10 + 0.024 * i, -0.18 + 0.010 * (i % 3), 0.7550 + 0.0009 * i), (0, 0, 0.5 - 0.20 * i)):
            pan((0.058, 0.090, 0.0008), (0, 0, 0), PAPER, 0.0)
    pan((0.060, 0.092, 0.018), (-0.03, -0.27, 0.7640), "MAT_FnBookRed", 0.002, (0, 0, 0.3))


def scroll(points, r, mat, x=0.0):
    bend([(x, a, b) for a, b in points], r, mat, 5, 8)


def coffee_table_tile():
    """Taula de centre de rajoles pintades amb peus de forja en volutes."""
    iron = "MAT_RvCastIron"
    for s in (-1, 1):
        pan((0.86, 0.036, 0.036), (0, s * 0.317, 0.427), OAK, 0.006)
        pan((0.036, 0.600, 0.0355), (s * 0.417, 0, 0.427), OAK, 0.006)
    pan((0.800, 0.600, 0.020), (0, 0, 0.428), "MAT_RvConcreteDark", 0.0)
    decal(0.798, 0.598, (0, 0, 0.4405), "MAT_RvTex_sala_rajola", (-pi / 2, 0, 0), (0, 0, 1, 0.75))
    for s in (-1, 1):
        with group((s * 0.33, 0, 0)):
            scroll([(-0.10, 0.215), (-0.075, 0.185), (-0.045, 0.21), (-0.07, 0.255), (-0.13, 0.250), (-0.165, 0.180), (-0.20, 0.075), (-0.26, 0.014), (-0.31, 0.035), (-0.30, 0.075), (-0.275, 0.070)], 0.0095, iron)
            scroll([(0.10, 0.215), (0.075, 0.185), (0.045, 0.21), (0.07, 0.255), (0.13, 0.250), (0.165, 0.180), (0.20, 0.075), (0.26, 0.014), (0.31, 0.035), (0.30, 0.075), (0.275, 0.070)], 0.0095, iron)
            for t in (-1, 1):
                scroll([(t * 0.13, 0.250), (t * 0.20, 0.300), (t * 0.262, 0.412)], 0.0095, iron)
            pan((0.028, 0.60, 0.007), (0, 0, 0.4095), iron, 0.001)
            ring(0.052, 0.007, (0, 0, 0.335), iron, (0, pi / 2, 0), 20, 6)
            pipe([(0, 0, 0.255), (0, 0, 0.283)], 0.008, iron, 0, 8, 1)
            pipe([(0, -0.07, 0.255), (0, 0.07, 0.255)], 0.008, iron, 0, 8, 1)
    pipe([(-0.33, 0, 0.255), (0.33, 0, 0.255)], 0.008, iron, 0, 8, 1)
    for s in (-1, 1):
        bend([(s * 0.33, 0, 0.250), (s * 0.20, 0, 0.140), (s * 0.05, 0, 0.170), (s * 0.02, 0, 0.225), (s * 0.075, 0, 0.225)], 0.007, iron, 5, 7)
    # Cendrer, revistes i una espelma gastada
    turn([(0, 0.004), (0.045, 0.0), (0.070, 0.004), (0.078, 0.030), (0.070, 0.032), (0.058, 0.012), (0, 0.010)], "MAT_FnGlassAmber", (0.22, 0.12, 0.442), segs=24)
    for i, (m, a) in enumerate((("MAT_FnBookTan", 0.25), (PAPER, 0.05), ("MAT_FnBookRed", -0.2))):
        with group((-0.20 + 0.01 * i, -0.04, 0.4445 + 0.0065 * i), (0, 0, a)):
            cushion((0.21, 0.285, 0.0055), (0, 0, 0), m, 0.0, r=0.002, wrinkle=0.001, n=5, seed=i)


def nest_tables():
    """Tauleta niu: tres taules que surten l'una de l'altra."""
    for i, (w, d, h, x, y, a) in enumerate(((0.62, 0.42, 0.560, 0.0, 0.10, 0.0), (0.49, 0.385, 0.500, 0.02, -0.055, 0.04), (0.365, 0.350, 0.442, -0.05, -0.235, -0.16))):
        with group((x, y, 0), (0, 0, a)):
            top(oval(w / 2, d / 2, 36, 10.0), h - 0.022, h, BURL, 0.006)
            top(oval(w / 2 + 0.002, d / 2 + 0.002, 36, 10.0), h - 0.016, h - 0.008, BRASS, 0.001)
            for s in (-1, 1):
                xx = s * (w / 2 - 0.030)
                for t in (-0.36, 0.36):
                    turn([(0, 0.022), (0.007, 0.022), (0.012, 0.05), (0.008, 0.075), (0.0105, h * 0.45), (0.008, h - 0.085), (0.013, h - 0.065), (0.009, h - 0.045), (0.012, h - 0.02), (0, h - 0.018)], WAL, (xx, t * d, 0), segs=10)
                side(smooth2([(-d / 2 + 0.005, 0.0), (-d / 2 + 0.012, 0.022), (-0.36 * d, 0.032), (0, 0.022), (0.36 * d, 0.032), (d / 2 - 0.012, 0.022), (d / 2 - 0.005, 0.0)], 3), 0.026, xx, WAL, 0.004)
                pan((0.016, d * 0.74, 0.026), (xx, 0, h - 0.034), WAL, 0.003)
            pan((w - 0.07, 0.014, 0.030), (0, 0.36 * d, h - 0.036), WAL, 0.003)
            pipe([(-w / 2 + 0.03, 0.36 * d, 0.075), (w / 2 - 0.03, 0.36 * d, 0.075)], 0.007, WAL, 0, 8, 1)
    # Gerro amb cards secs i una copeta
    turn([(0, 0), (0.034, 0), (0.038, 0.006), (0.060, 0.070), (0.052, 0.125), (0.022, 0.170), (0.020, 0.195), (0.032, 0.212), (0.027, 0.212), (0.016, 0.192), (0, 0.18)], "MAT_FnGlaze", (-0.17, 0.16, 0.560), segs=28, smooth=2)
    rng = random.Random(2)
    for i in range(7):
        a, l, h = tau * i / 7, rng.uniform(0.05, 0.15), rng.uniform(0.20, 0.34)
        e = Vector((-0.17 + l * cos(a), 0.16 + l * sin(a) * 0.7, 0.755 + h))
        bend([(-0.17, 0.16, 0.74, 0.002), (-0.17 + l * 0.3 * cos(a), 0.16 + l * 0.2 * sin(a), 0.755 + h * 0.6, 0.0018), tuple(e) + (0.0015,)], 0, "MAT_RvStraw", 3, 5)
        turn([(0, -0.012), (0.010, -0.006), (0.013, 0.008), (0.008, 0.022), (0.011, 0.034), (0, 0.026)], "MAT_FnLeafDry", tuple(e), (l * 2 * sin(a), l * 3 * cos(a), 0), 8)
    turn([(0, 0), (0.024, 0), (0.022, 0.003), (0.003, 0.008), (0.003, 0.040), (0.016, 0.052), (0.020, 0.080), (0.018, 0.080), (0.013, 0.054), (0, 0.048)], "MAT_FnGlassGreen", (-0.02, -0.24, 0.442), segs=18)


# --- Escriptori, prestatgeries i moble bar ----------------------------------------------

def secretaire():
    """Escriptori de secreter amb la tapa oberta, calaixets, cartes i tinter."""
    w, m = 0.82, MAH
    for s in (-1, 1):
        cabriole(s * 0.365, -0.170, 0.30, s * 0.028, -0.040, m, 0.030)
        cabriole(s * 0.365, 0.170, 0.30, s * 0.028, 0.030, m, 0.028)
        side([(-0.205, 0.285), (-0.205, 0.690), (-0.055, 1.060), (0.205, 1.060), (0.205, 0.285)], 0.024, s * (w / 2 - 0.012), m, 0.004)
    for z in (0.297, 0.480, 0.672):
        pan((w - 0.044, 0.402 if z < 0.6 else 0.396, 0.018), (0, 0, z), m, 0.002)
    pan((w - 0.044, 0.012, 0.760), (0, 0.196, 0.670), m, 0.0)
    top([(-w / 2 - 0.014, -0.068), (w / 2 + 0.014, -0.068), (w / 2 + 0.014, 0.212), (-w / 2 - 0.014, 0.212)], 1.058, 1.082, m, 0.007)
    face(smooth2([(-0.36, 0.292), (-0.24, 0.262), (-0.08, 0.255), (0, 0.272), (0.08, 0.255), (0.24, 0.262), (0.36, 0.292)], 3) + [(0.36, 0.300), (-0.36, 0.300)], 0.018, -0.194, m, 0.003)
    for i, z in enumerate((0.389, 0.576)):
        with group((0, -0.035 if i else 0, 0)):
            pan((w - 0.052, 0.022, 0.168), (0, -0.200, z), BURL, 0.004)
            for s in (-1, 1):
                pan((0.60 / 2, 0.004, 0.004), (s * 0.19, -0.2115, z + 0.066), BRASS, 0.0)
                turn([(0, 0), (0.020, 0), (0.017, 0.004), (0.008, 0.010), (0, 0.011)], BRASS, (s * 0.23, -0.211, z), (pi / 2, 0, 0), 14)
                bend([(s * 0.23 - 0.024, -0.216, z), (s * 0.23 - 0.020, -0.226, z - 0.018), (s * 0.23, -0.228, z - 0.026), (s * 0.23 + 0.020, -0.226, z - 0.018), (s * 0.23 + 0.024, -0.216, z)], 0.003, BRASS, 3, 6)
            if i:
                pan((w - 0.10, 0.16, 0.010), (0, -0.11, z - 0.070), OAK, 0.0)
                for s in (-1, 1):
                    pan((0.012, 0.16, 0.13), (s * (w / 2 - 0.055), -0.112, z - 0.008), OAK, 0.0)
        turn([(0, 0), (0.009, 0), (0.008, 0.002), (0, 0.0025)], BRASS, (0, -0.212 - (0.035 if i else 0), z + 0.035), (pi / 2, 0, 0), 12)
    # Tapa abatuda amb cuir i suports
    pan((w - 0.05, 0.400, 0.020), (0, -0.405, 0.672), m, 0.005)
    pan((w - 0.15, 0.300, 0.004), (0, -0.400, 0.6825), "MAT_FnLeatherGreen", 0.0)
    for s in (-1, 1):
        pan((0.020, 0.30, 0.045), (s * 0.345, -0.330, 0.638), m, 0.003)
        cyl(0.005, 0.045, (s * 0.25, -0.2045, 0.678), BRASS, (0, pi / 2, 0), 8)
    # Interior: casellers i calaixets
    for k in range(7):
        pan((0.009, 0.170, 0.225 if k in (0, 6) else 0.165), (-0.360 + 0.12 * k, 0.105, 0.795 if k in (0, 6) else 0.825), OAK, 0.0)
    for z in (0.742, 0.908):
        pan((0.728, 0.172, 0.009), (0, 0.105, z), OAK, 0.0)
    for k in range(3):
        x = -0.240 + 0.24 * k
        pan((0.232, 0.018, 0.052), (x, 0.020, 0.7105), BURL, 0.002)
        ball(0.0065, (x, 0.006, 0.7105), BRASS, segs=8)
    rng = random.Random(7)
    for k in range(6):
        x = -0.300 + 0.12 * k
        for q in range(rng.randint(1, 5)):
            pan((0.0022, 0.13, rng.uniform(0.07, 0.12)), (x + 0.012 * (q - 2), 0.095, 0.808), rng.choice((PAPER, "MAT_FnPaperOld", "MAT_FnFolder")), 0.0, (0, 0.12 + 0.03 * q, 0))
    # Carta a mig escriure, sobres lligats, ploma i tinter
    pan((0.148, 0.210, 0.0012), (0.04, -0.41, 0.6862), PAPER, 0.0, (0, 0, 0.14))
    for k in range(7):
        pan((0.11 - 0.05 * (k == 6), 0.0022, 0.0006), (0.028 + 0.010 * (k * 0.3), -0.345 - 0.019 * k, 0.6872), "MAT_FnInk", 0.0, (0, 0, 0.14))
    with group((-0.23, -0.38, 0.685), (0, 0, 0.4)):
        for k in range(5):
            pan((0.115, 0.080, 0.0035), (0.002 * (k % 2), 0.002 * (k % 3), 0.002 + 0.0045 * k), "MAT_FnPaperOld" if k % 2 else PAPER, 0.0, (0, 0, 0.03 * (k % 3 - 1)))
        pan((0.006, 0.0845, 0.026), (0.0, 0, 0.0125), "MAT_FnFeltRed", 0.0)
    turn([(0, 0), (0.027, 0), (0.029, 0.006), (0.026, 0.030), (0.012, 0.036), (0.012, 0.046), (0, 0.046)], "MAT_FnGlassWater", (0.25, -0.31, 0.6845), segs=16)
    bend([(0.115, -0.44, 0.690, 0.0014), (0.17, -0.39, 0.700, 0.0026), (0.25, -0.33, 0.716, 0.0022)], 0, BAK, 3, 7)
    # Barana de llautó i un marc petit a dalt
    pipe([(-0.38, -0.045, 1.115), (-0.38, 0.190, 1.115), (0.38, 0.190, 1.115), (0.38, -0.045, 1.115)], 0.0035, BRASS, 0.02, 6, 3)
    for x, y in [(-0.38, -0.045), (-0.38, 0.08), (0.38, -0.045), (0.38, 0.08)] + [(-0.38 + 0.152 * k, 0.190) for k in range(6)]:
        turn([(0, 0), (0.006, 0), (0.003, 0.010), (0.005, 0.018), (0.003, 0.034), (0, 0.036)], BRASS, (x, y, 1.081), segs=8)


def _bookcase_shell(w, h, d, zs, loose=None):
    for s in (-1, 1):
        pan((0.030, d, h - 0.05), (s * (w / 2 - 0.015), 0, (h - 0.05) / 2), WAL, 0.004)
        for k in range(3):
            pan((0.004, 0.006, h - 0.75), (s * (w / 2 - 0.015) + (k - 1) * 0.007, -d / 2 - 0.0005, h / 2 + 0.17), WAL, 0.001)
    pan((w - 0.058, 0.010, h - 0.08), (0, d / 2 - 0.007, h / 2), WAL, 0.0)
    pan((w + 0.030, d + 0.018, 0.020), (0, -0.007, h - 0.045), WAL, 0.006)
    pan((w + 0.060, d + 0.034, 0.030), (0, -0.015, h - 0.018), WAL, 0.010)
    pan((w + 0.014, d + 0.008, 0.075), (0, -0.002, 0.0375), WAL, 0.006)
    for i, z in enumerate(zs):
        if i != loose:
            pan((w - 0.056, d - 0.026, 0.022), (0, -0.002, z), WAL, 0.003)


def bookcase_full():
    """Llibreria alta de noguera, plena, amb portes baixes i records."""
    w, h, d = 1.00, 2.02, 0.30
    zs = (0.60, 0.905, 1.21, 1.515, 1.80)
    _bookcase_shell(w, h, d, zs[:4] + (1.80,))
    for s in (-1, 1):
        panel_door(s * 0.2365, 0.332, 0.466, 0.500, -0.146, WAL, BURL, 0.0, s)
    sh = [z + 0.012 for z in zs]
    books(-0.465, 0.17, 0.0, sh[0], 0.19, 1)
    books(-0.465, 0.02, 0.0, sh[1], 0.19, 2)
    books(-0.20, 0.465, 0.0, sh[2], 0.19, 3)
    books(-0.465, -0.10, 0.0, sh[3], 0.18, 5)
    # Pila ajaguda, bust, globus i caixeta
    for i, (m, t) in enumerate((("MAT_FnBookRed", 0.035), ("MAT_FnBookTan", 0.028), ("MAT_FnBookBlue", 0.024), ("MAT_FnBookGreen", 0.03))):
        with group((0.33, 0.0, sh[0] + 0.0005 + (0, 0.0358, 0.0646, 0.0894)[i] + t / 2), (0, pi / 2, pi / 2 + 0.06 * (i % 3 - 1))):
            with group((0, 0, -0.11)):
                book(t, 0.16, 0.22, m)
    with group((0.27, -0.01, sh[1])):
        turn([(0, 0), (0.048, 0), (0.050, 0.012), (0.024, 0.026), (0.028, 0.044), (0, 0.046)], "MAT_RvMarbleGreen", segs=20)
        # Bust: espatlles, coll, mandíbula, crani i serrell de rínxols
        prof = [(0.040, 0.030, 0.044, 0), (0.074, 0.036, 0.066, 0), (0.070, 0.036, 0.088, 0), (0.034, 0.028, 0.106, 0), (0.021, 0.022, 0.116, 0), (0.021, 0.023, 0.130, -0.003), (0.027, 0.031, 0.140, -0.009),
                (0.033, 0.039, 0.160, -0.007), (0.036, 0.043, 0.182, -0.002), (0.033, 0.040, 0.200, 0.002), (0.020, 0.025, 0.213, 0.003), (0.004, 0.005, 0.217, 0.003)]
        blob(lambda a, v: (prof[round(v * 11)][0] * cos(a), prof[round(v * 11)][3] + prof[round(v * 11)][1] * sin(a) * (1.16 if 5 < v * 11 < 8.5 and abs(a - pi * 1.5) < 0.2 else 1), prof[round(v * 11)][2]), 24, 11, "MAT_FnPlasterCast")
    with group((-0.34, 0, sh[2])):
        turn([(0, 0), (0.052, 0), (0.048, 0.010), (0.010, 0.022), (0.008, 0.050), (0, 0.052)], WAL, segs=18)
        ball(0.075, (0, 0, 0.140), "MAT_FnGlaze", segs=20)
        ring(0.083, 0.0035, (0, 0, 0.140), BRASS, (pi / 2, 0.4, 0), 28, 6)
    with group((0.10, 0, sh[3]), (0, 0, 0.1)):
        pan((0.17, 0.12, 0.075), (0, 0, 0.038), BURL, 0.005)
        pan((0.176, 0.126, 0.020), (0, 0, 0.085), BURL, 0.006)
        pan((0.022, 0.006, 0.026), (0, -0.064, 0.074), BRASS, 0.002)
    turn([(0, 0), (0.040, 0), (0.044, 0.01), (0.060, 0.075), (0.036, 0.135), (0.030, 0.165), (0.044, 0.180), (0.038, 0.180), (0.024, 0.162), (0, 0.15)], "MAT_RvJade", (0.33, 0, sh[3]), segs=24, smooth=2)
    for i in range(6):
        pan((0.21 - 0.01 * (i % 2), 0.17, 0.010), (-0.25, 0, sh[4] + 0.0065 + 0.0115 * i), "MAT_FnPaperOld" if i % 2 else "MAT_FnFolder", 0.001, (0, 0, 0.05 * (i % 3 - 1)))


def open_book(loc, a, mat, seed=0):
    """Llibre obert de bocaterrosa o de cara, amb les pàgines corbades."""
    with group(loc, (0, 0, a)):
        pan((0.31, 0.215, 0.0025), (0, 0, 0.0018), mat, 0.0005)
        for s in (-1, 1):
            sheet(lambda u, v: (s * (0.002 + 0.142 * u), (v - 0.5) * 0.200, 0.0085 + 0.014 * sin(pi * min(1.0, u * 1.25) ** 0.7) * (1 - 0.55 * u)), 8, 2, 0.012, PAPER, 40)


def bookcase_fallen():
    """La mateixa llibreria bolcada de costat, amb els llibres escampats."""
    w, h, d = 0.90, 1.90, 0.28
    zs = (0.42, 0.76, 1.10, 1.44)
    rng = random.Random(11)
    with group((-h / 2, 0.14, w / 2 + 0.010), (0, pi / 2 - 0.013, 0)):
        _bookcase_shell(w, h, d, zs, 2)
    # Prestatge desclavat, creuat dins del buit
    pan((0.022, 0.25, 0.84), (0.22, 0.10, 0.478), WAL, 0.003, (0.10, 0.17, 0))
    mats = ("MAT_FnBookRed", "MAT_FnBookGreen", "MAT_FnBookTan", "MAT_FnBookBlue", "MAT_FnBookCream")
    bays = ((-0.86, -0.56), (-0.51, -0.21), (-0.16, 0.12), (0.52, 0.84))
    for x0, x1 in bays:
        z = 0.040 + 0.013 * (x0 + 0.95)
        for i in range(rng.randint(4, 7)):
            t, hh = rng.uniform(0.022, 0.044), rng.uniform(0.18, 0.225)
            with group(((x0 + x1) / 2 + rng.uniform(-0.02, 0.02), 0.13, z + t / 2), (0, pi / 2, rng.uniform(-0.16, 0.16))):
                with group((0, 0, -hh / 2)):
                    book(t, 0.16, hh, rng.choice(mats), False)
            z += t + 0.001
    # Escampats per davant
    spots = [(-0.70, -0.20, 0.5), (-0.38, -0.34, 1.9), (0.12, -0.14, 2.7), (0.42, -0.20, 0.2), (0.74, -0.16, 1.2), (0.22, -0.54, 0.9)]
    for i, (x, y, a) in enumerate(spots):
        t, hh = rng.uniform(0.024, 0.042), rng.uniform(0.18, 0.225)
        with group((x, y, t / 2 + 0.001), (0, pi / 2, a)):
            with group((0, 0, -hh / 2)):
                book(t, 0.155, hh, mats[i % 5], False)
    with group((-0.62, -0.23, 0.075), (0.22, 0.10, 0.0)):
        with group((0, 0, 0), (0, pi / 2, 2.2)):
            with group((0, 0, -0.1)):
                book(0.03, 0.15, 0.20, mats[3], False)
    open_book((-0.10, -0.42, 0.0), 0.5, "MAT_FnBookRed")
    open_book((0.52, -0.45, 0.0), -0.7, "MAT_FnBookGreen")
    for i in range(9):
        x, y, a = rng.uniform(-0.9, 0.9), rng.uniform(-0.55, -0.12), rng.uniform(0, 3)
        with group((x, y, 0.0030 + 0.0012 * i), (0, 0, a)):
            sheet(lambda u, v: ((u - 0.5) * 0.14, (v - 0.5) * 0.20, 0.006 * sin(pi * u + i) ** 2 + 0.004 * v * (i % 3)), 5, 4, 0.0010, "MAT_FnPaperOld" if i % 3 else PAPER)


def wall_unit():
    """Moble bar de paret: vitrina, nínxol amb televisor, bar obert amb mirall i portes baixes."""
    yb = 0.23
    # Sòcol i cos baix
    pan((2.60, 0.40, 0.075), (0, 0.02, 0.0375), BAK, 0.003)
    pan((2.66, 0.455, 0.030), (0, 0.0, 0.755), MAH, 0.008)
    pan((2.62, 0.415, 0.660), (0, 0.02, 0.408), MAH, 0.003)
    for i in range(5):
        x = -1.04 + 0.52 * i
        panel_door(x, 0.345, 0.505, 0.520, -0.199, MAH, "MAT_FnBurl", 0.0, -1 if i % 2 else 1)
        pan((0.500, 0.020, 0.115), (x, -0.199, 0.672), MAH, 0.004)
        pipe([(x - 0.05, -0.206, 0.672), (x - 0.05, -0.232, 0.672), (x + 0.05, -0.232, 0.672), (x + 0.05, -0.206, 0.672)], 0.0045, BRASS, 0.012, 6, 2)
    # Cos alt: muntants, fons, prestatges i cornisa
    d, cy = 0.31, yb - 0.155
    for x in (-1.285, -0.640, 0.420, 1.285):
        pan((0.034, d, 1.36), (x, cy, 1.448), MAH, 0.003)
        for q in (-1, 1):
            pan((0.004, 0.006, 1.26), (x + q * 0.009, cy - d / 2 - 0.001, 1.448), GOLD, 0.0)
    pan((2.55, 0.010, 1.36), (0, yb - 0.008, 1.448), MAH, 0.0)
    pan((2.60, d + 0.006, 0.026), (0, cy - 0.002, 2.135), MAH, 0.003)
    pan((2.66, d + 0.050, 0.030), (0, cy - 0.022, 2.160), MAH, 0.010)
    pan((2.62, 0.010, 0.012), (0, cy - d / 2 - 0.012, 2.137), GOLD, 0.002)
    pan((1.028, d - 0.02, 0.024), (-0.110, cy + 0.005, 1.500), MAH, 0.003)
    pan((1.028, d - 0.02, 0.022), (-0.110, cy + 0.005, 1.820), MAH, 0.003)
    pan((0.832, d - 0.02, 0.024), (0.8525, cy + 0.005, 1.240), MAH, 0.003)
    pan((0.832, d - 0.02, 0.022), (0.8525, cy + 0.005, 1.700), MAH, 0.003)
    # Televisor al nínxol
    tv_set(0.62, 0.46, 0.22, (-0.13, -0.030, 0.771), "MAT_RvPlasticBlack", "MAT_FnPlastic", tail=0.09)
    # Vitrina esquerra amb copes i plats
    x0 = -0.9625
    for z in (1.130, 1.480, 1.800):
        pan((0.612, d - 0.05, 0.008), (x0, cy + 0.015, z), "MAT_RvGlassPane", 0.0)
    for s in (-1, 1):
        with group((x0 + s * 0.305, cy - d / 2 + 0.010, 1.448), (0, 0, s * (0.0 if s < 0 else 0.42))):
            o = -s * 0.1515
            for q in (-1, 1):
                pan((0.030, 0.018, 1.330), (o + q * 0.136, 0, 0), MAH, 0.003)
                pan((0.245, 0.0175, 0.036), (o, 0, q * 0.646), MAH, 0.003)
            pan((0.246, 0.004, 1.262), (o, 0.002, 0), "MAT_RvGlassPane", 0.0)
            for q in (-1, 1):
                bar((o - 0.115, -0.004, q * 0.60), (o + 0.115, -0.004, q * 0.40), 0.005, 0.004, GOLD, 0.0)
                bar((o + 0.115, -0.0055, q * 0.60), (o - 0.115, -0.0055, q * 0.40), 0.005, 0.004, GOLD, 0.0)
            knob(-s * 0.288, -0.008, 0.0, 0.010, GOLD)
    for i in range(5):
        turn([(0, 0), (0.022, 0), (0.003, 0.005), (0.003, 0.045), (0.022, 0.062), (0.024, 0.100), (0.021, 0.064), (0, 0.050)], "MAT_FnGlassClear", (x0 - 0.23 + 0.11 * i, cy + 0.02 - 0.05 * (i % 2), 1.484), segs=12)
        turn([(0, 0), (0.030, 0), (0.105, 0.010), (0.108, 0.014), (0.07, 0.008), (0, 0.006)], "MAT_FnPorcelain", (x0 - 0.22 + 0.11 * i, cy + 0.10, 0.880 if i % 2 else 1.243), (pi / 2 - 0.18, 0, 0), 20)
    turn([(0, 0), (0.05, 0), (0.09, 0.05), (0.075, 0.12), (0.03, 0.14), (0.012, 0.165), (0, 0.17)], "MAT_FnPorcelain", (x0 + 0.02, cy, 1.804), segs=20, smooth=2)
    # Bar: mirall, ampolles i tapa abatible oberta
    xb = 0.8525
    pan((0.826, 0.006, 0.430), (xb, yb - 0.018, 1.469), "MAT_FnMirror", 0.0)
    pan((0.812, 0.420, 0.020), (xb, cy - d / 2 - 0.200, 1.246), MAH, 0.004)
    pan((0.740, 0.350, 0.004), (xb, cy - d / 2 - 0.200, 1.2565), "MAT_FnFormica", 0.0)
    for s in (-1, 1):
        pipe([(xb + s * 0.398, cy - d / 2 + 0.03, 1.50), (xb + s * 0.398, cy - d / 2 - 0.30, 1.262)], 0.003, BRASS, 0, 6, 1)
    for i, (m, r, h) in enumerate((("MAT_FnGlassGreen", 0.036, 0.29), ("MAT_FnGlassAmber", 0.042, 0.25), ("MAT_FnGlassClear", 0.036, 0.31), ("MAT_FnGlassAmber", 0.034, 0.30), ("MAT_FnGlassGreen", 0.045, 0.23))):
        bottle(xb - 0.31 + 0.115 * i, cy + 0.04 - 0.03 * (i % 2), 1.253, r, h, m)
    turn([(0, 0), (0.040, 0), (0.044, 0.02), (0.046, 0.13), (0.034, 0.155), (0.030, 0.185), (0.012, 0.20), (0, 0.202)], CHROME, (xb + 0.30, cy, 1.253), segs=20)
    for x, y in ((-0.14, -0.27), (-0.04, -0.31)):
        turn([(0, 0), (0.030, 0), (0.034, 0.085), (0.031, 0.085), (0.027, 0.010), (0, 0.010)], "MAT_FnGlassClear", (xb + x, cy + y, 1.2590), segs=14)
    # Enciclopèdia, ràdio-rellotge i toro
    for i in range(12):
        with group((-0.57 + 0.047 * i, cy, 1.513)):
            pan((0.044, 0.19, 0.250), (0, 0, 0.126), "MAT_FnBookRed", 0.008)
            for zz in (0.055, 0.195):
                pan((0.036, 0.003, 0.014), (0, -0.0955, zz), GOLD, 0.0)
    bull(0.22, cy, 1.513, 0.15, 1.2)
    books(0.46, 0.86, cy, 1.712, 0.17, 6)
    turn([(0, 0), (0.05, 0), (0.075, 0.05), (0.06, 0.13), (0.025, 0.18), (0.035, 0.21), (0.028, 0.21), (0, 0.18)], "MAT_FnGlaze", (1.10, cy, 1.712), segs=24, smooth=2)
    for i in range(3):
        pan((0.24, 0.17, 0.018), (-0.40, cy, 1.841 + 0.0195 * i), ("MAT_FnBookTan", "MAT_FnBookBlue", "MAT_FnBookTan")[i], 0.002, (0, 0, 0.08 * (i - 1)))
    box((0.18, 0.012, 0.23), (0.10, cy + 0.02, 1.945), GOLD, 0.004, (-0.16, 0, 0.1))
    box((0.145, 0.006, 0.195), (0.0995, cy + 0.0135, 1.945), "MAT_FnPaperOld", 0.0, (-0.16, 0, 0.1))
    # Menys crides de dibuix: els materials gairebé iguals es fonen
    merge({GOLD: BRASS, "MAT_RvPlasticBlack": BAK, SHADOW: BAK, "MAT_RvVelvetBlack": BAK, "MAT_FnPlastic": "MAT_FnFormica", "MAT_FnPaperOld": PAPER, "MAT_FnBookCream": PAPER, "MAT_FnGlassClear": "MAT_RvGlassPane",
           "MAT_FnBookGreen": "MAT_FnBookBlue", "MAT_RvBone": "MAT_FnPorcelain", "MAT_RvIvory": "MAT_FnPorcelain", "MAT_FnGlaze": "MAT_FnPorcelain", "MAT_FnGlassAmber": "MAT_FnGlassGreen"})


CASA = ["casa", "sala", "saló"]
ASSETS = {
    "RV_WallUnitBar": (wall_unit, "Moble bar de paret amb vitrina, televisor, bar obert i enciclopèdia", "terra", CASA + ["pis"]),
    "RV_TvValve": (tv_valve, "Televisor de vàlvules amb potes, tapet, toro i flamenca", "terra", CASA + ["bar"]),
    "RV_TvValveSmashed": (lambda: tv_valve(True), "Televisor de vàlvules amb el tub rebentat i vidres a terra", "terra", CASA + ["ruïna"]),
    "RV_Radiogram": (radiogram, "Moble-ràdio amb tocadiscos, tapa oberta i discos", "terra", CASA + ["mansió"]),
    "RV_RecordPlayerCase": (record_portable, "Tocadiscos portàtil de maleta amb fundes", "sobretaula", CASA + ["dormitori", "motel"]),
    "RV_TableCamilla": (table_camilla, "Taula camilla amb faldilles, tapet i braser de coure", "terra", CASA),
    "RV_CoffeeTableTile": (coffee_table_tile, "Taula de centre de rajoles amb peus de forja", "terra", CASA + ["pati", "porxo"]),
    "RV_NestTables": (nest_tables, "Tauleta niu de tres peces amb gerro de cards", "terra", CASA + ["mansió"]),
    "RV_Secretaire": (secretaire, "Escriptori de secreter obert amb cartes i tinter", "terra", ["casa", "despatx", "mansió", "ajuntament"]),
    "RV_BookcaseFull": (bookcase_full, "Llibreria alta plena de llibres i records", "terra", CASA + ["despatx", "biblioteca", "mansió"]),
    "RV_BookcaseFallen": (bookcase_fallen, "Llibreria bolcada amb els llibres escampats", "terra", ["casa", "biblioteca", "ruïna", "despatx"]),
}
