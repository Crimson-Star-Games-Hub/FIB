"""Barcelona, carrer: fanal-banc, vorera de panot, font, quiosc, plàtan i boca de metro."""
from bcn_parts import *  # noqa: F401,F403

from kit_arrabal_mercado import crate

BLUES, YEL, GRS = "MAT_KcScaleBlue", "MAT_KcScaleYellow", "MAT_KcScaleGreen"
CASTG = "MAT_KcIronGreen"


def whip(pts, r0, r1, mat=FERRO, segs=7, smooth=4):
    """Tija de forja que s'aprima, amb corba suau."""
    return add(tube(catmull([Vector(p) for p in pts], smooth), r0, mat, 1, segs, r1))


def lantern(x, y, z, s=1.0, mat=FERRO, light=True):
    """Fanal penjat de sis cares amb corona."""
    turn([(0, 0), (0.05 * s, 0.03 * s), (0.13 * s, 0.10 * s), (0.20 * s, 0.50 * s), (0, 0.52 * s)], "MAT_LampWarm", (x, y, z), segs=6, angle=20)
    bars([[(x + 0.132 * s * cos(a), y + 0.132 * s * sin(a), z + 0.09 * s), (x + 0.205 * s * cos(a), y + 0.205 * s * sin(a), z + 0.52 * s)] for a in (tau * j / 6 for j in range(6))], 0.022 * s, mat)
    turn([(0.24 * s, 0.50 * s), (0.25 * s, 0.55 * s), (0.10 * s, 0.70 * s), (0.12 * s, 0.76 * s), (0.02 * s, 0.86 * s), (0, 0.92 * s)], mat, (x, y, z), segs=6, angle=20)
    if light:
        anchor("light", (x, y, z - 0.1))


@asset("BCN_FanalBanc", "Fanal-banc de forja i trencadís", "carrer", "barcelona", budget=6000, prop=True)
def fanal_banc():
    """3,4 × 1,9 m i 6,4 m d'alt: dos bancs d'esquena amb el respatller en onada, i una tija de forja que en surt i s'arrissa."""
    n = 28
    # Un sol cos de trencadís: seient a banda i banda i llom ondulat
    rows = []
    for i in range(n + 1):
        t = i / n * 2 - 1
        x = 1.62 * t
        k = (1 - abs(t) ** 5) ** 0.5 if abs(t) < 1 else 0.0
        k = max(0.30, k)
        top = 0.92 + 0.10 * cos(t * 6.5) + 0.16 * (1 - abs(t)) ** 2
        sw = 0.10 * sin(t * 3.1)
        half = 0.80 * k
        prof = [(-half + 0.10, 0.0), (-half, 0.30), (-half, 0.40), (-half + 0.07, 0.455), (-0.30 * k, 0.43), (-0.17, 0.56), (-0.10, top - 0.05), (0.0, top), (0.10, top - 0.05), (0.17, 0.56), (0.30 * k, 0.43), (half - 0.07, 0.455), (half, 0.40), (half, 0.30), (half - 0.10, 0.0)]
        rows.append([(x, y + sw, z) for y, z in prof])
    L._shade(add(loft(rows, "Banc", TREN)), 50.0)
    # Faixa de rajola blava al llom i a la vora del seient
    bars([([(1.62 * t, 0.10 * sin(t * 3.1), 0.93 + 0.10 * cos(t * 6.5) + 0.16 * (1 - abs(t)) ** 2) for t in (i / 24 * 2 - 1 for i in range(25))], (0, 0, 1))], 0.17, BLUES, 0.05, caps=True, shade=50)
    solid((3.2, 1.6, 0.46), (0, 0, 0.23))
    solid((3.2, 0.36, 1.0), (0, 0, 0.5))
    for i in range(3):
        a = -1.0 + i
        for s in (-1, 1):
            turn([(0.10, 0), (0.10, 0.02), (0, 0.03)], (YEL, GRS, BLUES)[i], (a * 0.9, s * 0.125 + 0.10 * sin(a * 1.7), 0.74), (-s * pi / 2 * 0.93, 0, 0), segs=8, angle=60)
    # Tija: tres vergues que es trenen i s'obren en dos braços
    for k in range(3):
        a = tau * k / 3
        whip([(0.13 * cos(a), 0.13 * sin(a), 0.75), (0.10 * cos(a + 1.3), 0.10 * sin(a + 1.3), 1.9), (0.075 * cos(a + 2.6), 0.075 * sin(a + 2.6), 3.1), (0.05 * cos(a + 3.8), 0.05 * sin(a + 3.8), 4.3)], 0.065, 0.045)
    for z in (1.45, 2.6, 3.75):
        turn([(0.10, 0), (0.17, 0.03), (0.17, 0.10), (0.10, 0.13)], FERRO, (0, 0, z), segs=10, angle=40)
    whip([(0, 0, 3.7), (0.05, 0, 4.6), (0.42, 0, 5.45), (1.05, 0, 5.85), (1.55, 0, 5.62), (1.62, 0, 5.25), (1.40, 0, 5.08), (1.25, 0, 5.25), (1.36, 0, 5.38)], 0.065, 0.02)
    whip([(0, 0, 3.7), (-0.06, 0, 4.5), (-0.35, 0, 5.15), (-0.85, 0, 5.42), (-1.25, 0, 5.18), (-1.28, 0, 4.88), (-1.10, 0, 4.76), (-0.98, 0, 4.90)], 0.06, 0.02)
    whip([(0.0, 0, 4.4), (0.0, 0, 5.3), (-0.16, 0, 5.9), (0.04, 0, 6.35), (0.20, 0, 6.12), (0.08, 0, 5.98)], 0.045, 0.015)
    whip([(0.16, 0, 4.95), (0.65, 0, 4.95), (0.95, 0, 5.30), (0.80, 0, 5.58), (0.62, 0, 5.42)], 0.03, 0.012)
    whip([(-0.12, 0, 4.7), (-0.52, 0, 4.55), (-0.80, 0, 4.85), (-0.68, 0, 5.08), (-0.54, 0, 4.94)], 0.03, 0.012)
    # Fulles de forja a la tija
    blades([leaf_blade(Vector((0.06 * cos(a), 0.06 * sin(a), z)), Vector((cos(a), sin(a), 0.9)), 0.34, 0.16, 0.10) for a, z in ((0.4, 1.55), (2.5, 1.6), (4.6, 1.52), (1.2, 2.72), (3.4, 2.7), (5.5, 2.75), (0.2, 3.9), (2.2, 3.95), (4.4, 3.88))], FERRO)
    for x, zt, zl in ((1.62, 5.28, 4.12), (-1.28, 4.92, 3.80)):
        bars([[(x, 0, zt), (x, 0, zl + 0.88)]], 0.022, FERRO)
        lantern(x, 0, zl, 1.05)
    # Algú hi viu a prop: ciris i una manta
    for x, y, h in ((-1.1, -0.45, 0.13), (-1.0, -0.40, 0.08), (-1.19, -0.38, 0.06)):
        add(L.cylinder(0.028, h, (x, y, 0.445 + h / 2), mat_name="MAT_KcWaxCandle", segments=7))
    sheet(lambda a, b: Vector((0.55 + 0.75 * a, 0.02 - 0.80 * b + 0.10 * sin(a * 2.6 + 1.0), 1.13 - 0.12 * a - 0.60 * min(1, b * 2.4) + 0.02 * sin(a * 9) - max(0, b - 0.94) * 2.5)), 7, 12, 0.014, "MAT_KcClothRed")
    anchor("npc", (0.6, -1.4, 0))


@asset("BCN_VoreraPanot", "Vorera de panot de flor", "modul", "barcelona", budget=6000)
def vorera():
    """8 × 4 m i 0,16 d'alt, repetible en X: la vorada queda al sud (-Y) i la façana al nord. L'escocell, centrat a (-2, -0,9), és per a `BCN_PlatanMort`."""
    H = 0.16
    tx, ty, r = -2.0, -0.9, 0.62
    # Panot amb el forat de l'escocell i el d'una rajola arrencada
    tiles, base = [], []
    xs, ys = (-4, tx - r, tx + r, 4), (-1.70, ty - r, ty + r, 2)
    for i in range(3):
        for j in range(3):
            if (i, j) != (1, 1):
                tiles.append(((xs[i] + xs[i + 1]) / 2, -(ys[j] + ys[j + 1]) / 2, H / 2 - 0.02, xs[i + 1] - xs[i], ys[j + 1] - ys[j], H + 0.04))
    boxes("s", tiles, "MAT_KcPanot")
    solid((8, 4, H), (0, 0, H / 2))
    # Vorada de granit amb junts i rigola de llambordes
    boxes("s", [(-3.5 + 1.0 * k, 1.85, 0.06, 0.985, 0.30, 0.215) for k in range(8)], MONT)
    boxes("s", [(-3.75 + 0.5 * k, 2.09 + 0.004 * (k % 2), 0.015, 0.48, 0.17, 0.05 + 0.008 * (k % 3)) for k in range(16)], "MAT_KcCobble")
    # Escocell: marc de ferro i terra amb herba
    boxes("s", [(tx + s * r, -ty, H + 0.005, 0.07, 2 * r + 0.07, 0.05) for s in (-1, 1)] + [(tx, -ty + s * r, H + 0.005, 2 * r - 0.07, 0.07, 0.05) for s in (-1, 1)], "MAT_KcCastIron")
    f("s", tx, -ty, 0.05, 2 * r - 0.05, 2 * r - 0.05, 0.10, "MAT_KcEarth", 0.0)
    rng = Random(4)
    foliage([(tx + rng.choice((-1, 1)) * rng.uniform(0.32, 0.55), ty + rng.uniform(-0.5, 0.5), 0.10) for _ in range(70)], 3, (0.10, 0.24), droop=0.05, up=1.2, width=0.25)
    # Rajoles aixecades al voltant de les arrels, i les que falten
    for k in range(13):
        a = tau * k / 13
        x, y = tx + (r + 0.30) * cos(a) * 1.1, ty + (r + 0.28) * sin(a) * 1.1
        if y > -1.55:
            box((0.195, 0.195, 0.04), (x, y, H + 0.016), "MAT_KcPanot", 0.004, (rng.uniform(-0.18, 0.18), rng.uniform(-0.18, 0.18), rng.uniform(-0.3, 0.3)))
    boxes("s", [(2.3 + 0.2 * i, -(0.9 + 0.2 * j), H + 0.0015, 0.2, 0.2, 0.005) for i, j in ((0, 0), (1, 0), (0, 1), (2, 1), (1, 1), (1, 2))], "MAT_KcEarth")
    for x, y, a in ((2.05, 0.62, 0.4), (3.1, 0.85, 1.1), (2.95, 1.35, 0.2), (2.0, 1.5, 0.8)):
        box((0.195, 0.195, 0.04), (x, y, H + 0.018), "MAT_KcPanot", 0.004, (0.03, -0.04, a))
    # Tapes de registre i embornal
    turn([(0.32, 0), (0.32, 0.012), (0, 0.012)], "MAT_KcCastIron", (0.7, 0.9, H - 0.004), segs=20)
    bars([[(0.7 + 0.25 * cos(a), 0.9 + 0.25 * sin(a), H + 0.010), (0.7 - 0.25 * cos(a), 0.9 - 0.25 * sin(a), H + 0.010)] for a in (0, pi / 3, 2 * pi / 3)], 0.025, "MAT_KcCastIron", 0.012, caps=True)
    f("s", -0.4, -1.45, H + 0.004, 0.42, 0.42, 0.016, "MAT_KcCastIron", 0.0)
    f("s", 1.5, 1.93, 0.10, 0.72, 0.16, 0.16, "MAT_KcCastIron", 0.0)
    boxes("s", [(1.5 - 0.28 + 0.14 * k, 2.016, 0.09, 0.05, 0.02, 0.12) for k in range(5)], "MAT_KcMetalBlack")
    # Fullaraca contra la façana
    for i in range(34):
        x, y = rng.uniform(-3.9, 3.9), 1.98 - abs(rng.gauss(0, 0.35))
        box((0.15, 0.10, 0.008), (x, y, H + 0.012 + 0.004 * (i % 4)), "MAT_KcDryLeaf", 0.0, (rng.uniform(-.2, .2), rng.uniform(-.2, .2), rng.uniform(0, 6)))


@asset("BCN_FontFigures", "Font de quatre figures", "carrer", "barcelona", budget=6000, prop=True)
def font_figures():
    """1,5 m de diàmetre i 3,3 d'alt: foneria verda, quatre dones que aguanten una cúpula d'escates i un raig al mig."""
    turn([(0, 0), (0.75, 0), (0.75, 0.16), (0, 0.16)], MONT, segs=8, angle=20)
    turn([(0.58, 0), (0.58, 0.10), (0.46, 0.20), (0.40, 0.34), (0.42, 0.70), (0.52, 0.80), (0.56, 0.86), (0.56, 0.92), (0.46, 0.92), (0.40, 0.86), (0, 0.85)], CASTG, (0, 0, 0.16), segs=16, angle=35)

    for i in range(4):
        a = tau * i / 4 + pi / 4
        with group((0, 0, 0), (0, 0, a + pi / 2)):
            # Petxina i volutes al pedestal
            f("s", 0, 0.42, 0.68, 0.34, 0.06, 0.42, CASTG, 0.0)
            bars([[place("s", 0.0, 0.46, 0.52), place("s", 0.15 * cos(t), 0.47, 0.60 + 0.24 * sin(t))] for t in (pi * j / 6 for j in range(7))], 0.03, CASTG)
        robed((0.40 * cos(a), 0.40 * sin(a), 1.06), a + pi / 2, 0.70, CASTG, 800, False)
        turn([(0.06, 0), (0.11, 0.10), (0.13, 0.16), (0, 0.16)], CASTG, (0.38 * cos(a), 0.38 * sin(a), 2.26), segs=8)
    turn([(0.40, 0), (0.60, 0.02), (0.64, 0.08), (0.64, 0.14), (0.57, 0.17), (0.40, 0.17)], CASTG, (0, 0, 2.40), segs=16, angle=30)
    add(L.cylinder(0.58, 0.05, (0, 0, 2.45), mat_name=CASTG, segments=16))
    turn([(0.57, 0), (0.56, 0.12), (0.47, 0.30), (0.30, 0.44), (0.12, 0.52), (0.10, 0.56)], GRS, (0, 0, 2.56), segs=16, angle=60)
    bars([([(q * cos(a), q * sin(a), 2.56 + z) for q, z in ((0.575, 0), (0.565, 0.12), (0.475, 0.30), (0.305, 0.44), (0.12, 0.525))], (cos(a), sin(a), 0)) for a in (tau * j / 8 for j in range(8))], 0.035, CASTG, 0.03)
    turn([(0.12, 0), (0.15, 0.05), (0.06, 0.12), (0.10, 0.22), (0.02, 0.38), (0, 0.40)], CASTG, (0, 0, 3.08), segs=8, angle=40)
    for i in range(4):
        a = tau * i / 4
        turn([(0.05, 0), (0.07, 0.04), (0.02, 0.14), (0, 0.15)], CASTG, (0.60 * cos(a), 0.60 * sin(a), 2.55), segs=6)
    pipe([(0, 0, 2.42), (0, 0, 2.22)], 0.03, BRASS, 0, 7)
    add(L.cylinder(0.010, 1.2, (0, 0, 1.62), mat_name="MAT_GlassWindow", segments=6))
    # Tasses penjades de cadenes i cubells fent cua
    for i, a in enumerate((0.0, pi)):
        x, y = 0.53 * cos(a), 0.53 * sin(a)
        bars([[(x, y, 1.06), (x * 1.10, y * 1.10, 0.86)]], 0.012, BRASS)
        turn([(0, 0), (0.035, 0), (0.045, 0.08), (0.038, 0.08), (0.03, 0.01), (0, 0.01)], BRASS, (x * 1.12, y * 1.12, 0.79), segs=8)
    for i, (x, y, m) in enumerate(((0.95, -0.55, ZINC), (1.25, -0.72, "MAT_KcMetalBlue"), (1.52, -0.95, ZINC))):
        turn([(0, 0), (0.11, 0), (0.155, 0.27), (0.14, 0.27), (0.10, 0.03), (0, 0.03)], m, (x, y, 0), segs=9)
        bars([[(x + 0.148 * cos(t), y + 0.03 * sin(t), 0.26 + 0.13 * sin(t)) for t in (pi * j / 5 for j in range(6))]], 0.012, STEEL)
    solid((1.4, 1.4, 1.1), (0, 0, 0.55))
    solid((0.9, 0.9, 2.2), (0, 0, 2.1))
    anchor("npc", (0, -1.4, 0), 180)


@asset("BCN_QuioscFlors", "Quiosc de flors", "carrer", "barcelona", budget=12000)
def quiosc():
    """3,4 m de diàmetre (4,6 amb el ràfec) i 4,7 d'alt: quiosc vuitavat de ferro amb cúpula d'escates. Ara hi venen planter i herbes."""
    R = 1.55
    P8 = lambda q, z: [(q / cos(pi / 8) * cos(pi / 8 + tau * i / 8), q / cos(pi / 8) * sin(pi / 8 + tau * i / 8), z) for i in range(8)]
    side = 2 * R * 0.41421
    add(prism_xy([p[:2] for p in P8(1.72, 0)], 0, 0.16, MONT, 0.02))
    for i in range(8):
        a = tau * i / 8 - pi / 2
        with group((0, 0, 0), (0, 0, tau * i / 8)):
            c = place("s", side / 2, R, 0)
            bars([[(c[0], c[1], 0.16), (c[0], c[1], 2.75)]], 0.10, FERRO)
            f("s", 0, R, 2.62, side, 0.08, 0.16, FERRO, 0.0)
            # Gelosia de fuet sota el ràfec
            bars([([Vector(place("s", u, R, z)) for u, z in curl(q * side * 0.24, 2.36, 0.185, pi / 2, 1.2, q, 8)], (0, -1, 0)) for q in (-1, 1)], 0.022, FERRO, sides=3)
            bars([[place("s", -side / 2, R, 2.18), place("s", side / 2, R, 2.18)]], 0.03, FERRO)
            if i in (1, 7, 0):
                continue
            f("s", 0, R - 0.02, 0.62, side - 0.08, 0.05, 0.92, "MAT_KcMetalGreen", 0.0)
            boxes("s", [(0, R + 0.02, 0.62, side - 0.34, 0.03, 0.62), (0, R + 0.01, 1.10, side, 0.12, 0.06)], "MAT_KcMetalGreen")
            f("s", 0, R - 0.02, 1.64, side - 0.08, 0.02, 1.04, DARKG if i in (3, 5) else GLASS, 0.0)
            boxes("s", [(q * side / 6, R - 0.01, 1.64, 0.035, 0.05, 1.06) for q in (-1, 1)], FERRO)
    for i in (2, 3, 4, 5, 6):
        a = tau * i / 8 - pi / 2
        solid((side, 0.16, 2.6), (R * cos(a), R * sin(a), 1.4), a * 180 / pi + 90)
    for a in (0, 45, 90, 135):
        solid((3.44, 1.42, 0.16), (0, 0, 0.08), a)
    # Ràfec de vidre, cúpula i remat
    add(loft([P8(1.50, 2.74), P8(2.10, 2.60), P8(2.10, 2.63), P8(1.45, 2.92)], "Rafec", "MAT_StainedAmber"))
    bars([[P8(1.50, 2.90)[i], P8(2.12, 2.62)[i]] for i in range(8)] + [P8(2.12, 2.60) + P8(2.12, 2.60)[:1]], 0.05, FERRO)

    for i in range(8):
        with group((0, 0, 0), (0, 0, tau * i / 8)):
            boxes("s", [(-0.72 + 0.16 * k, 2.12, 2.50 - 0.03 * (k % 2), 0.12, 0.02, 0.16 + 0.06 * (k % 2)) for k in range(10)], CASTG)
    prof = [(1.52, 0), (1.58, 0.12), (1.36, 0.55), (0.92, 0.95), (0.50, 1.12), (0.36, 1.20)]
    turn(prof, BLUES, (0, 0, 2.86), segs=16, angle=60)
    bars([([(q * cos(a), q * sin(a), 2.86 + z) for q, z in prof], (cos(a), sin(a), 0)) for a in (tau * (j + 0.5) / 8 for j in range(8))], 0.07, YEL, 0.05, sides=3)
    turn([(0.36, 0), (0.42, 0.06), (0.28, 0.14), (0.20, 0.34), (0.28, 0.46), (0.05, 0.70), (0, 0.72)], TREN, (0, 0, 4.04), segs=10, angle=45)
    solid((3.0, 3.0, 0.6), (0, 0, 2.95))
    # Taulell, prestatges i testos de planter
    f("s", 0, -0.35, 0.60, 1.7, 0.55, 0.88, "MAT_KcVarnishedWood", 0.0)
    f("s", 0, -0.35, 1.06, 1.9, 0.68, 0.05, "MAT_KcMarbleWhite", 0.0)
    solid((1.9, 0.68, 1.08), (0, 0.35, 0.56))
    rows = []
    for s in (-1, 1):
        for k, (o, z) in enumerate(((2.35, 0.24), (2.02, 0.52), (1.70, 0.80))):
            f("s", s * 1.05, o - 0.35 + 0.0, z, 1.15, 0.36, 0.04, PLANK, 0.0)
            rows += [(s * 1.05 - 0.42 + 0.28 * j, -(o - 0.35), z + 0.02, 0.085) for j in range(4)]
        for q in (-0.5, 0.5):
            bars([[(s * 1.05 + q, -2.16, 0.0), (s * 1.05 + q, -2.16, 0.24), (s * 1.05 + q, -1.35, 0.80), (s * 1.05 + q, -1.35, 0.0)]], 0.05, PLANK)
        solid((1.15, 0.9, 0.8), (s * 1.05, -1.72, 0.4))
    testos(rows, 7, 0.8)
    rng = Random(9)
    for x, y, z, r in rows[::2]:
        for _ in range(3):
            p = (x + rng.gauss(0, 0.05), y + rng.gauss(0, 0.05), z + 0.20 + rng.random() * 0.10)
            bars([[(x, y, z + 0.08), p]], 0.012, "MAT_KcLeaf", sides=3)
            ball(0.035, p, rng.choice(("MAT_KcClothRed", YEL, "MAT_KcClothPurple")), segs=5)
    # Manats d'herbes penjats i rètol
    for i in range(6):
        x = -0.55 + 0.22 * i
        bars([[(x, -R, 2.20), (x, -R, 1.92)]], 0.03, "MAT_MooringRope", taper=2.0)
        foliage([(x + rng.gauss(0, .02), -R + 0.03, 2.14 - 0.02 * k) for k in range(12)], i, (0.16, 0.28), ("MAT_KcDryLeaf",) if i % 2 else ("MAT_KcLeaf",), 0.2, -1.5, 0.3, 0.5)
    f("s", 0, 2.16, 2.88, 1.5, 0.05, 0.36, "MAT_KcMetalGreen", 0.0)
    bars([[(q * 0.6, -2.12, 2.60), (q * 0.6, -2.15, 3.0)] for q in (-1, 1)], 0.035, FERRO)
    text("FLORS", (0, -2.20, 2.79), 0.20, "MAT_KcScoCream", 0.03, res=1, squeeze=1.2)
    anchor("sign", (0, -2.25, 2.88))
    pipe([(0, 0, 3.9), (0, 0, 2.45)], 0.01, DARK, 0, 5)
    turn([(0.03, 0.18), (0.20, 0.02), (0.18, 0.02), (0, 0.12)], "MAT_KcMetalGreen", (0, 0, 2.30), segs=10)
    ball(0.07, (0, 0, 2.36), "MAT_LampWarm", segs=7)
    anchor("light", (0, 0, 2.2))
    anchor("npc", (0, 0.95, 0.16))
    anchor("door", (0, -R - 0.1, 0.16), 0, 1.2, 2.1)


@asset("BCN_PlatanMort", "Plàtan mig mort", "natura", "barcelona", budget=14000)
def platan():
    """11 m d'alt i 8 de capçada: mitja copa és seca i l'altra encara fa ombra. El tronc cap a l'escocell de `BCN_VoreraPanot`."""
    rng = Random(21)
    bark, pale = "MAT_BarkDead", "MAT_KcStuccoCream"
    add(trunk([(0, 0, -0.05), (0.06, 0.02, 1.2), (-0.05, 0.05, 2.6), (0.05, 0.0, 3.9)], (0.40, 0.31, 0.29, 0.33), bark, 12, seed=3, steps=4))
    for i in range(6):
        a = tau * i / 6 + 0.4
        add(trunk([(0.20 * cos(a), 0.20 * sin(a), 0.45), (0.40 * cos(a), 0.40 * sin(a), 0.12), (0.62 * cos(a + 0.2), 0.62 * sin(a + 0.2), -0.03)], (0.16, 0.07), bark, 6, seed=i, steps=3))
    # Clapes clares de l'escorça que es pela
    for i in range(16):
        z, a = 0.5 + 3.0 * i / 16, rng.uniform(0, tau)
        w, h, r = rng.uniform(0.35, 0.8), rng.uniform(0.16, 0.36), 0.322 - 0.010 * z
        r += 0.02 if z < 0.9 else 0.0
        sheet(lambda u, v: Vector((r * cos(a + (u - .5) * w * (1 - (2 * v - 1) ** 2 * 0.7)) + 0.01, (r) * sin(a + (u - .5) * w * (1 - (2 * v - 1) ** 2 * 0.7)) + 0.02, z + (v - 0.5) * h * 2)), 4, 4, 0.02, "MAT_KcScoCream")
    # Creu de la capçada: cinc branques grosses, nuades per les podes
    live, dead = [], []
    for i in range(6):
        a = tau * i / 6 + rng.uniform(-0.25, 0.25)
        alive = cos(a - 0.5) > -0.1
        ln, up = rng.uniform(2.3, 3.1), rng.uniform(2.9, 3.9)
        p0 = Vector((0.12 * cos(a), 0.12 * sin(a), 3.55))
        p1 = p0 + Vector((ln * 0.38 * cos(a), ln * 0.38 * sin(a), up * 0.42))
        p2 = p0 + Vector((ln * 0.70 * cos(a + 0.15), ln * 0.70 * sin(a + 0.15), up * 0.80))
        p3 = p0 + Vector((ln * cos(a + 0.05), ln * sin(a + 0.05), up * (1.45 if alive else 1.12)))
        broken = i == 3
        add(trunk([p0, p1, p2] + ([] if broken else [p3]), (0.21, 0.15, 0.13, 0.05) if not broken else (0.21, 0.15, 0.12), bark, 8, seed=i + 5, steps=4))
        ball(0.19, p1, bark, (1, 1, 0.9), 8)
        if not broken:
            ball(0.17, p2, bark, (1, 1, 1.1), 8)
        for k in range(5 if not broken else 2):
            b = a + rng.uniform(-1.2, 1.2)
            q = p1.lerp(p2, rng.uniform(0.1, 1.0)) if k < 2 else p2.lerp(p3, rng.uniform(0.0, 0.7)) if not broken else p1
            l2 = rng.uniform(1.0, 1.7)
            e = q + Vector((l2 * cos(b), l2 * sin(b), l2 * rng.uniform(0.35, 1.1)))
            m = q.lerp(e, 0.5) + Vector((rng.uniform(-.15, .15), rng.uniform(-.15, .15), -0.12))
            add(trunk([q, m, e], (0.055, 0.016), bark, 5, seed=k, steps=3))
            for _ in range(2):
                g = m.lerp(e, rng.uniform(0.2, 0.9))
                h = g + Vector((rng.gauss(0, 0.45), rng.gauss(0, 0.45), rng.uniform(0.2, 0.6)))
                bars([[g, h]], 0.022, bark, taper=0.4, sides=3)
                (live if alive else dead).append(h)
            (live if alive else dead).extend((e, m.lerp(e, 0.6)))
    pts = [live[rng.randrange(len(live))] + Vector((rng.gauss(0, .48), rng.gauss(0, .48), rng.gauss(0.02, .36))) for _ in range(1300)]
    foliage(pts, 5, (0.38, 0.60), droop=0.12, width=0.9)
    foliage([d + Vector((rng.gauss(0, .10), rng.gauss(0, .10), rng.uniform(-.22, 0))) for d in dead for _ in range(4)], 8, (0.18, 0.28), ("MAT_KcDryLeaf",), 0.16, -0.5, 0.8)
    solid((0.75, 0.75, 4.0), (0, 0, 2.0))
    # Una caixa niu, un cartell de fusta i la corda d'un gronxador
    f("s", 0.02, 0.36, 2.55, 0.24, 0.20, 0.30, PLANK, 0.0)
    f("s", 0.02, 0.38, 2.72, 0.32, 0.30, 0.03, PLANKG, 0.0)
    f("s", 0.02, 0.462, 2.57, 0.06, 0.012, 0.06, DARK, 0.0)
    for i in range(26):
        a, d = rng.uniform(0, tau), 0.6 + 2.6 * rng.random()
        box((0.20, 0.15, 0.008), (d * cos(a), d * sin(a), 0.010 + 0.004 * (i % 4)), "MAT_KcDryLeaf", 0.0, (0, 0, a))


@asset("BCN_EntradaMetro", "Boca de metro", "infra", "barcelona", budget=12000)
def entrada_metro():
    """3,6 × 6,4 m i 4,6 d'alt. No cal obrir el terreny: l'escala queda sota una closca de planxa i el pas és la porta de vagó del fons, on hi ha l'ancoratge `door`."""
    W, y0, y1 = 1.55, -3.0, 3.0
    # Ampits de pedra amb barana de forja, i closca de planxa reblonada
    for s, face in ((-1, "w"), (1, "e")):
        f(face, 0, W + 0.12, 0.45, 6.0, 0.28, 0.90, MONT, 0.0)
        f(face, 0, W + 0.12, 0.93, 6.1, 0.40, 0.09, PALE, 0.0)
        boxes(face, [(-2.4 + 1.2 * k, W + 0.27, 0.46, 0.9, 0.04, 0.55) for k in range(5)], TREN)
        pts = [(s * (W + 0.12), -2.9), (s * (W + 0.12), -0.4)]
        forja(pts if s > 0 else list(reversed(pts)), 0.97, 0.75, 0.15, FERRO, 0.0, "c", 0.62)
        solid((0.4, 6.1, 1.6), (s * (W + 0.12), 0, 0.8))
    f("n", 0, y1 - 0.14, 0.45, 2 * W, 0.28, 0.90, MONT, 0.0)
    f("n", 0, y1 - 0.14, 0.93, 2 * W + 0.1, 0.40, 0.09, PALE, 0.0)
    f("s", 0, 1.35, 0.04, 2 * W, 3.25, 0.10, "MAT_KcPanot", 0.0)
    solid((3.1, 6, 0.09), (0, 0, 0.045))
    shell = [(-W - 0.02, 0.95), (-W - 0.02, 1.70), (-1.05, 2.62), (1.05, 2.62), (W + 0.02, 1.70), (W + 0.02, 0.95)]
    add(loft([[(x, y, z if not low else min(z, 0.95 + (z - 0.95) * 0.35)) for x, z in shell] for y, low in ((0.10, False), (1.2, False), (y1 - 0.05, True))], "Closca", RUST))
    bars([([(x * 1.012, y, z + 0.015) for x, z in shell], (0, 1, 0)) for y in (0.14, 0.65, 1.18)], 0.10, FERRO, 0.10)
    bars([[(-1.05, 0.1, 2.63), (-1.05, 1.2, 2.63), (-1.05, y1 - 0.05, 1.55)], [(1.05, 0.1, 2.63), (1.05, 1.2, 2.63), (1.05, y1 - 0.05, 1.55)]], 0.09, RUST, 0.05)
    # Costelles, reblons i un pedaç al vessant del darrere
    bars([[(x, 1.25, 2.62), (x, y1 - 0.08, 1.57)] for x in (-0.35, 0.35)], 0.06, FERRO, 0.05)
    bars([([(x * 1.01, y, 0.95 + (z - 0.95) * k + 0.02) for x, z in shell], (0, 1, 0)) for y, k in ((1.8, 0.787), (2.4, 0.576))], 0.08, FERRO, 0.08)
    solid((3.2, 2.9, 2.3), (0, 1.55, 1.15))
    # Mur del fons amb les portes d'un vagó
    add(flat("s", [(-W, 0.05)] + shell[1:5] + [(W, 0.05)], -0.18, -0.06, "MAT_KcMetalCream", "Mur"))
    for s in (-1, 1):
        f("s", s * 0.42, -0.02, 1.13, 0.80, 0.07, 2.08, "MAT_KcMetalRed", 0.0)
        f("s", s * 0.42, 0.02, 1.58, 0.50, 0.03, 0.86, DARKG, 0.0)
        bars([[place("s", s * 0.42 + a * 0.27, 0.035, 1.58 + b * 0.45) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))]], 0.05, "MAT_KcMetalBlack")
        f("s", s * 0.90, 0.0, 1.13, 0.10, 0.10, 2.14, FERRO, 0.0)
    f("s", 0, 0.0, 2.24, 1.9, 0.10, 0.12, FERRO, 0.0)
    f("s", 0, 0.02, 1.13, 0.03, 0.08, 2.08, "MAT_KcMetalBlack", 0.0)
    anchor("door", (0, -0.05, 0.09), 0, 1.7, 2.1)
    # Portalada de ferro: dos troncs que s'obren en tija i un rètol propi
    for s in (-1, 1):
        x = s * (W + 0.12)
        turn([(0.24, 0), (0.24, 0.10), (0.15, 0.24), (0.11, 0.5), (0.13, 0.56), (0.08, 0.7)], FERRO, (x, y0 + 0.10, 0.95), segs=10, angle=40)
        whip([(x, y0 + 0.10, 1.4), (x + 0.02 * s, y0 + 0.08, 2.4), (x - 0.10 * s, y0 + 0.02, 3.3), (x - 0.75 * s, y0 - 0.05, 3.95), (x - 1.30 * s, y0 - 0.08, 3.72), (x - 1.18 * s, y0 - 0.08, 3.45), (x - 0.98 * s, y0 - 0.08, 3.55)], 0.085, 0.022, segs=8)
        whip([(x, y0 + 0.08, 2.2), (x + 0.35 * s, y0 - 0.02, 2.9), (x + 0.42 * s, y0 - 0.25, 3.45), (x + 0.18 * s, y0 - 0.50, 3.62), (x + 0.02 * s, y0 - 0.55, 3.42)], 0.05, 0.018)
        blades([leaf_blade(Vector((x, y0 + 0.08, z)), Vector((s * dx, dy, 0.8)), 0.42, 0.20, 0.08) for z, dx, dy in ((2.0, 0.8, -0.4), (2.1, -0.6, -0.5), (2.9, 0.7, 0.3), (3.0, -0.5, -0.6))], FERRO)
        turn([(0.0, 0), (0.09, 0.03), (0.15, 0.16), (0.12, 0.30), (0.05, 0.36), (0, 0.38)], "MAT_LampWarm", (x + 0.02 * s, y0 - 0.55, 3.06), segs=8, angle=60)
        turn([(0.05, 0), (0.10, 0.03), (0.04, 0.10)], FERRO, (x + 0.02 * s, y0 - 0.55, 3.38), segs=8)
        anchor("light", (x, y0 - 0.55, 2.95))
        whip([(x - 0.08 * s, y0 + 0.02, 3.3), (x - 0.45 * s, y0 - 0.02, 3.15), (x - 0.80 * s, y0 - 0.06, 3.32)], 0.035, 0.015)
    add(flat("s", [(-1.15, 3.10), (-1.0, 2.82), (1.0, 2.82), (1.15, 3.10), (1.0, 3.38), (-1.0, 3.38)], 3.0, 3.05, "MAT_KcMetalGreen", "Retol"))
    bars([([Vector(place("s", a, 3.03, b)) for a, b in ((-1.15, 3.10), (-1.0, 2.82), (1.0, 2.82), (1.15, 3.10), (1.0, 3.38), (-1.0, 3.38), (-1.15, 3.10))], (0, -1, 0))], 0.05, YEL, 0.10)
    text("METRO", (0, y0 - 0.07, 2.97), 0.27, "MAT_KcScoCream", 0.04, res=1, squeeze=1.35)
    for s in (-1, 1):
        bars([[(s * 1.0, y0 - 0.02, 3.30), (s * 1.12, y0 - 0.05, 3.62)], [(s * 1.12, y0 - 0.02, 3.10), (s * 1.62, y0 + 0.05, 3.05)]], 0.05, FERRO)
    anchor("sign", (0, y0 - 0.15, 3.1))
    # Vidriera del sostret, amb vidres trencats
    for i in range(6):
        if i != 4:
            sheet(lambda u, v, i=i: Vector(((-1.6 + 0.533 * (i + u)), -2.75 + 2.8 * v, 3.45 + 0.42 * sin(pi * (i + u) / 6) - 0.62 * v)), 2, 2, 0.015, "MAT_StainedAmber" if i % 2 else "MAT_StainedBlue")
    bars([[(-1.6 + 0.533 * i, -2.78, 3.45 + 0.42 * sin(pi * i / 6)), (-1.6 + 0.533 * i, 0.08, 2.82 + 0.42 * sin(pi * i / 6))] for i in range(7)] + [[(-1.6 + 0.533 * i, y, z + 0.42 * sin(pi * i / 6)) for i in range(7)] for y, z in ((-2.76, 3.45), (0.06, 2.825))], 0.055, FERRO)
    bars([[(s * 1.6, 0.12, 0.95), (s * 1.6, 0.12, 2.84)] for s in (-1, 1)], 0.09, FERRO)
    # Qui guarda la boca: sacs, plafó amb avisos i bandera
    sacks((-3.3, -3.9), (-1.2, -3.55), 3, 0.0, 2, 0.15)
    solid((2.2, 0.5, 0.5), (-2.25, -3.72, 0.25), 9)
    crate(1.15, -2.3, 0.09, 0.6, 0.45, 0.32, 0.3, PLANK)

    island_pole(-1.67, 2.75, 0.95, 3.0, "metro", 1.5, 1.0, 2.8, 3)
    anchor("npc", (-1.0, -1.6, 0.09))
