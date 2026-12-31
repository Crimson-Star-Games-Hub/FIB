"""Objectes que es poden recollir: papers, monedes, aparells, roba i la resta.
Vegeu `furn_pickups.py`.
"""
import random
from math import cos, pi, sin, tau

from mathutils import Vector, noise

import furn_lib as F
import mansion_builder_lib as L
from furn_church import crucifix as church_crucifix
from furn_lib import ball, box, cushion, cyl, group, loft, pipe, ring, sheet, turn
from furn_pickups import printed, STEEL, BRASS, COPPER, PAPER, OLD, BLACK, RUBBER
from furn_plant import X90, Y90


def paper_ball(r, loc, seed, mat=OLD):
    """Bola de paper rebregat, de cares planes."""
    with group(loc):
        o = L.sphere(r, (0, 0, 0), mat_name=mat, scale=(1, 1, 0.9), segments=14, rings=9)
        for v in o.data.vertices:
            v.co *= 1 + 0.24 * noise.noise(v.co * (42 / (r * 34)) + Vector((seed, 0, 0)))
        L._shade(o, 8.0)
        F.add(o)


def old_paper():
    """Fulls de diari vells, un de doblegat, i una bola rebregada."""
    def page(u, v):
        x, y = 0.26 * (u - 0.5), 0.34 * (v - 0.5)
        return (x + 0.004 * sin(v * 9), y + 0.003 * sin(u * 11), 0.0025 + 0.010 * abs(noise.noise(Vector((u * 3, v * 4, 3)))) + 0.040 * max(0.0, u + v - 1.72) ** 1.4 * 3 + 0.004 * abs(sin(v * pi * 2)) ** 8)
    printed("news", page, 22, 26)
    with group((0.105, -0.085, 0.0155), (0, 0, 0.62)):
        printed("news", lambda u, v: (0.17 * (u - 0.5), 0.115 * (v - 0.5), 0.002 * sin(u * 7) + 0.006 * abs(noise.noise(Vector((u * 4, v * 3, 9))))), 14, 10)
    paper_ball(0.034, (-0.115, 0.075, 0.034), 5)


def rag():
    """Drap brut arrugat a terra."""
    def fn(u, v):
        x, y = (u - 0.5) * 0.27, (v - 0.5) * 0.21
        a = 0.55 * (0.5 - ((u - 0.5) ** 2 + (v - 0.5) ** 2))
        n1 = noise.noise(Vector((u * 3.2, v * 3.2, 1.7)))
        n2 = noise.noise(Vector((u * 7.0, v * 6.0, 4.1)))
        r = abs(noise.noise(Vector((u * 4.5 + v * 1.5, v * 2.0, 8.0))))
        return (x * (1 - 0.18 * a) + 0.020 * n1, y * (1 - 0.18 * a) + 0.020 * n2, 0.0035 + max(0.0, 0.050 * (0.55 - r) * (a + 0.35) + 0.018 * n1 + 0.010 * n2))
    sheet(fn, 40, 32, 0.0022, "MAT_FnTicking")
    for x, y, r in ((0.10, 0.08, 0.020), (-0.115, -0.07, 0.016)):
        turn([(0, 0.0004), (r, 0.0004), (r * 0.85, 0.0014), (0, 0.0018)], "MAT_FnStain", (x, y, 0), segs=16)


def broken_cup():
    """Tassa de porcellana trencada, amb la nansa i els trossos."""
    rng = random.Random(2)
    n = 40
    rim = [0.074 - 0.040 * max(0.0, cos(tau * i / n + 0.9)) ** 1.5 * (0.75 + 0.45 * rng.random()) for i in range(n)]
    prof = [(0.024, 0.0), (0.026, 0.004), (0.034, 0.016), (0.039, 0.034)]
    outer = [[(r * cos(tau * i / n), r * sin(tau * i / n), min(z, rim[i])) for i in range(n)] for r, z in prof] + [[(0.0415 * cos(tau * i / n), 0.0415 * sin(tau * i / n), rim[i]) for i in range(n)]]
    inner = [[(0.0385 * cos(tau * i / n), 0.0385 * sin(tau * i / n), rim[i]) for i in range(n)]] + [[((r - 0.003) * cos(tau * i / n), (r - 0.003) * sin(tau * i / n), min(z + 0.002, rim[i])) for i in range(n)] for r, z in reversed(prof[1:])]
    o = loft(outer + inner, "Tassa", "MAT_FnPorcelain")
    L._shade(o, 40.0)
    F.add(o)
    pipe([(-0.036, 0.004, 0.060), (-0.058, 0.004, 0.064), (-0.066, 0.004, 0.044), (-0.052, 0.004, 0.026), (-0.034, 0.004, 0.022)], 0.0042, "MAT_FnPorcelain", 0.018, 9)
    turn([(0, 0.0055), (0.0240, 0.0055), (0.0220, 0.0075), (0, 0.0072)], "MAT_FnStain", segs=20)
    for x, y, a, s in ((0.072, -0.018, 0.3, 1.0), (0.060, -0.058, 1.9, 0.75), (0.098, 0.022, 2.7, 0.55), (0.040, 0.066, 0.9, 0.42)):
        pts = [(-0.018, -0.010), (0.004, -0.017), (0.020, -0.002), (0.009, 0.015), (-0.010, 0.011)]
        with group((x, y, 0.0004), (0, 0, a), s):
            o = loft([[(px, py, z + 0.22 * (px * px + py * py) * 60 * 0.02 + 0.006 * abs(px / 0.02)) for px, py in pts] for z in (0.0, 0.003)], "Tros", "MAT_FnPorcelain")
            F.add(o)


def coins():
    """Monedes de Vaines: encunyades, amb vora cordonada."""
    rng = random.Random(6)
    def coin(x, y, z, a, tilt=(0, 0)):
        with group((x, y, z), (tilt[0], tilt[1], a)):
            turn([(0, 0.0003), (0.0112, 0.0003), (0.0116, 0.0), (0.0130, 0.0), (0.0134, 0.0004), (0.0134, 0.0018), (0.0130, 0.0022), (0.0116, 0.0022), (0.0112, 0.0019), (0, 0.0019)], "MAT_FnCoin", segs=30, angle=25.0)
            pts = [((0.0068 if k % 2 == 0 else 0.0030) * cos(pi * k / 5), (0.0068 if k % 2 == 0 else 0.0030) * sin(pi * k / 5)) for k in range(10)]
            F.add(loft([[(q * px, q * py, zz) for px, py in pts] for q, zz in ((1.0, 0.0017), (0.80, 0.00235))], "Encuny", "MAT_FnCoin"))
    for i in range(7):
        coin(-0.010 + rng.uniform(-0.0016, 0.0016), 0.012 + rng.uniform(-0.0016, 0.0016), 0.0023 * i, rng.uniform(0, 1))
    for i in range(3):
        coin(0.022 + rng.uniform(-0.001, 0.001), 0.024 + rng.uniform(-0.001, 0.001), 0.0023 * i, rng.uniform(0, 1))
    for x, y in ((0.030, -0.010), (0.006, -0.022), (-0.036, -0.008), (-0.030, 0.036), (0.052, 0.012)):
        coin(x, y, 0.0, rng.uniform(0, 1))
    coin(0.018, -0.0175, 0.0022, 0.4, (0.10, 0.13))


# --- Papers -----------------------------------------------------------------------

def _creased(w, d, seed, lift=0.004, fold=True, curl=0.02):
    def fn(u, v):
        z = 0.0022 + lift * abs(noise.noise(Vector((u * 3.4, v * 4.2, seed))))
        if fold:
            z += 0.0045 * (max(0.0, 1 - abs(v - 0.5) * 9) + 0.6 * max(0.0, 1 - abs(u - 0.5) * 9))
        z += curl * max(0.0, u + v - 1.62) ** 1.6 * 2.4 + curl * max(0.0, 0.30 - u - v) ** 1.5 * 2.0
        return ((u - 0.5) * w + 0.0016 * sin(v * 13 + seed), (v - 0.5) * d + 0.0016 * sin(u * 11 + seed), z)
    return fn


def contract():
    """Contracte GA 01502: full plegat amb segell de lacre i fermall."""
    printed("contract", _creased(0.200, 0.282, 2.0), 20, 28)
    with group((0.052, -0.096, 0.0058)):
        n = 26
        rng = random.Random(1)
        blob = [0.0165 * (1 + 0.10 * rng.uniform(-1, 1)) for _ in range(n)]
        o = loft([[(q * r * cos(tau * i / n), q * r * sin(tau * i / n), z) for i, r in enumerate(blob)] for q, z in ((0.96, -0.0048), (1.0, 0.0010), (0.92, 0.0032), (0.74, 0.0036), (0.70, 0.0022), (0.02, 0.0022))], "Lacre", "MAT_FnPaintRed")
        L._shade(o, 40.0)
        F.add(o)
        for k in range(4):
            box((0.0135, 0.0018, 0.0012), (0, 0, 0.0026), "MAT_FnPaintRed", 0.0, (0, 0, pi * k / 4))
    with group((-0.070, 0.133, 0.0072)):
        pipe([(0.004, -0.020, 0.0008), (0.004, 0.008, 0.0008), (-0.004, 0.008, 0.0008), (-0.004, -0.024, 0.0008), (0.0065, -0.024, -0.0012), (0.0065, 0.004, -0.0012)], 0.0006, STEEL, 0.004, 5)


def note():
    """Full de llibreta doblegat, amb la vora arrencada."""
    printed("note", _creased(0.148, 0.105, 5.0, 0.003, True, 0.014), 18, 14)
    for k in range(13):
        x = -0.068 + 0.0113 * k
        box((0.0052, 0.0042, 0.0007), (x, 0.0535, 0.0032), PAPER, 0.0, (0, 0, 0.25 * sin(k * 2.1)))


def ledger():
    """Registre de l'Almacén: llibre obert de tapes de tela."""
    w, d = 0.170, 0.250

    def page(t):
        """Alçada del full segons la distància al llom."""
        return 0.0036 + 0.0155 * (1 - t) ** 0.32 * min(1.0, 0.35 + t * 7) * (1 - 0.45 * t)

    for s in (-1, 1):
        box((w + 0.006, d + 0.012, 0.0032), (s * (w + 0.006) / 2, 0, 0.0018), "MAT_FnBookGreen", 0.001)
        secs = []
        for k in range(13):
            t = k / 12
            secs.append([(s * (0.001 + w * t), y, zz) for y, zz in ((-d / 2, 0.0034), (d / 2, 0.0034), (d / 2, page(t)), (-d / 2, page(t)))])
        o = loft(secs, "Bloc", PAPER)
        L._shade(o, 40.0)
        F.add(o)
    def spread(u, v):
        s = 2 * u - 1
        return (s * (w - 0.002), (v - 0.5) * (d - 0.004), page(abs(s)) + 0.0009)
    printed("ledger", spread, 40, 4)
    pipe([(0.0, 0.124, 0.012), (0.006, 0.0, 0.0125), (0.012, -0.128, 0.010), (0.020, -0.160, 0.002)], 0.0016, "MAT_FnFeltRed", 0.04, 5)
    with group((0.095, -0.060, 0.0185), (0, 0.06, 0.7)):  # llapis
        cyl(0.0036, 0.130, (0, 0, 0), "MAT_FnMustardPlastic", Y90, 6)
        turn([(0, 0), (0.0036, 0), (0.0010, 0.011), (0, 0.012)], "MAT_FnPine", (0.065, 0, 0), Y90, 6)
        cyl(0.0038, 0.010, (-0.068, 0, 0), "MAT_FnRed", Y90, 10)


# --- Aparells i altres ------------------------------------------------------------

def field_radio():
    """Ràdio de banda alta: xassís blindat, dial, tecles i antena plegable."""
    w, d, h = 0.150, 0.062, 0.215
    box((w, d, h), (0, 0, h / 2), "MAT_FnMachineGreen", 0.008, segs=3)
    for s in (-1, 1):
        for z in (0.012, h - 0.012):
            box((w * 0.10, d + 0.006, 0.026), (s * (w / 2 - 0.006), 0, z), RUBBER, 0.004)
        box((0.006, 0.020, 0.050), (s * (w / 2 + 0.002), 0, h * 0.70), STEEL, 0.001)
    y = -d / 2
    box((w - 0.030, 0.004, h - 0.050), (0, y - 0.001, h / 2), "MAT_FnBlack", 0.002)
    box((0.082, 0.005, 0.034), (-0.012, y - 0.0040, h - 0.052), "MAT_Gunmetal", 0.002)
    box((0.072, 0.003, 0.025), (-0.012, y - 0.0062, h - 0.052), "MAT_ScreenAmber", 0.0008)
    for i in range(13):
        box((0.0008, 0.0006, 0.007 if i % 3 else 0.013), (-0.042 + 0.005 * i, y - 0.0080, h - 0.056), "MAT_FnInk", 0.0)
    with group((0.046, y - 0.003, h - 0.052), X90):
        turn([(0, 0), (0.0135, 0), (0.0130, 0.012), (0.0110, 0.014), (0, 0.014)], "MAT_FnBakelite", segs=24, angle=30.0)
        box((0.002, 0.010, 0.002), (0, 0.006, 0.0145), PAPER, 0.0)
    for i in range(4):
        for j in range(3):
            box((0.013, 0.006, 0.009), (-0.040 + 0.018 * i, y - 0.005, 0.110 - 0.014 * j), "MAT_FnGrey" if (i + j) % 5 else "MAT_FnPaintRed", 0.0015)
    for i in range(7):
        box((0.074, 0.0016, 0.0030), (-0.012, y - 0.0034, 0.036 + 0.0055 * i), "MAT_Gunmetal", 0.0)
    ball(0.0036, (0.046, y - 0.004, 0.108), "MAT_FnPilotRed", (1, 0.6, 1), 10)
    ball(0.0036, (0.046, y - 0.004, 0.094), "MAT_GreenLight", (1, 0.6, 1), 10)
    turn([(0, 0), (0.0100, 0), (0.0100, 0.010), (0.0065, 0.014), (0, 0.014)], BRASS, (-0.052, 0.008, h), segs=18)
    pipe([(-0.052, 0.008, h + 0.012), (-0.052, 0.008, h + 0.085), (-0.020, 0.008, h + 0.118), (0.052, 0.008, h + 0.118)], 0.0032, "MAT_FnBlack", 0.012, 8, 4)
    for x in (0.0, 0.030):
        cyl(0.0050, 0.012, (x, 0.008, h + 0.118), BRASS, Y90, 12)
    pipe([(-0.068, 0, h - 0.050), (-0.092, 0.012, h + 0.01), (0.0, 0.030, h + 0.045), (0.092, 0.012, h + 0.01), (0.068, 0, h - 0.050)], 0.0045, "MAT_Canvas", 0.05, 6)


def sentinel_core():
    """Ull de sentinella: òptica encesa dins d'una carcassa amb aletes i cables."""
    with group((0, 0, 0.056), (0.32, 0, 0.3)):
        with group((0, 0, 0), X90):
            turn([(0, -0.045), (0.026, -0.045), (0.034, -0.038), (0.040, -0.020), (0.040, 0.022), (0.047, 0.024), (0.047, 0.036), (0.038, 0.040), (0.034, 0.030), (0, 0.028)], "MAT_Gunmetal", segs=36, angle=30.0)
            for z in (-0.012, 0.0, 0.012):
                ring(0.0410, 0.0032, (0, 0, z), BLACK, a=36, b=6)
            turn([(0, 0.046), (0.012, 0.0445), (0.022, 0.040), (0.028, 0.0325), (0.028, 0.029), (0, 0.029)], "MAT_FnPilotRed", segs=30, angle=80.0)
            ring(0.031, 0.0036, (0, 0, 0.0355), BRASS, a=32, b=8)
            for k in range(6):
                a = tau * k / 6
                cyl(0.0030, 0.004, (0.0428 * cos(a), 0.0428 * sin(a), 0.0375), STEEL, segs=6)
        for k in range(8):
            a = tau * k / 8
            box((0.0040, 0.030, 0.016), (0.0470 * cos(a), 0.018, 0.0470 * sin(a)), "MAT_Gunmetal", 0.001, (0, -a + pi / 2, 0))
        for k, m in enumerate(("MAT_FnPaintRed", BLACK, COPPER, "MAT_FnEnamelBlue")):
            a = 0.6 + 1.3 * k
            pipe([(0.014 * cos(a), 0.042, 0.014 * sin(a)), (0.020 * cos(a), 0.066, 0.016 * sin(a)), (0.034 * cos(a) + 0.01, 0.088, -0.020 + 0.012 * sin(a)), (0.050 * cos(a) + 0.01, 0.108 + 0.01 * k, -0.030)], 0.0024, m, 0.02, 6)
    F.settle(0.0005)


def crucifix():
    """Sant Crist del Raso: talla petita amb cadena, ajaguda d'esquena."""
    with group((0, 0, 0.0085), (-pi / 2, 0, 0), 0.078):
        church_crucifix()
    n = 40
    pts = [(0.050 * sin(tau * k / n) * (1.5 if k % 40 else 1), 0.235 + 0.060 * cos(tau * k / n) + 0.010 * sin(3 * tau * k / n), 0.0022) for k in range(n + 1)]
    for k in range(n):
        a, b = Vector(pts[k]), Vector(pts[k + 1])
        ring(0.0036, 0.0008, (a + b) / 2, "MAT_FnSteel", (0.9 * (k % 2), 0, 0), 8, 4)


def clothes():
    """Roba plegada: dos jerseis i uns pantalons amb el cinturó."""
    for i, (m, w, d, h) in enumerate((("MAT_FnBookBlue", 0.31, 0.24, 0.050), ("MAT_FnBlanket", 0.30, 0.235, 0.046), ("MAT_FnTicking", 0.28, 0.225, 0.036))):
        z = (0.0, 0.049, 0.094)[i]
        with group((0.004 * (i - 1), 0.003 * i, z), (0, 0, 0.05 * (i - 1))):
            cushion((w, d, h * 0.52), (0, 0, h * 0.26), m, 0.10, r=0.012, wrinkle=0.0035, n=12, seed=i + 3)
            cushion((w * 0.985, d * 0.98, h * 0.50), (0, 0.003, h * 0.74), m, 0.12, r=0.012, wrinkle=0.0040, n=12, seed=i + 8)
    with group((0.0, 0.004, 0.1310)):
        for s in (-1, 1):  # coll de la camisa
            sheet(lambda u, v, s=s: (s * (0.006 + 0.052 * u), -0.075 - 0.020 * u + 0.052 * v * (1 - 0.35 * u), 0.0020 + 0.006 * v + 0.003 * u), 6, 4, 0.0022, "MAT_FnTicking")
        for k in range(4):
            cyl(0.0042, 0.0016, (0, -0.030 + 0.030 * k, 0.0030), "MAT_FnPorcelain", segs=12)


def parcel():
    """Farcell de paper d'estrassa lligat amb cordill, per a objectes sense model."""
    cushion((0.200, 0.140, 0.095), (0, 0, 0.0475), OLD, 0.10, r=0.012, wrinkle=0.0045, n=14, seed=4)
    for a, l, ww in ((0.0, 0.140, 0.0), (pi / 2, 0.200, 0.0)):
        with group((0, 0, 0), (0, 0, a)):
            pipe([(0, -l / 2 - 0.0035, 0.002), (0, -l / 2 - 0.0040, 0.090), (0, -l / 2 + 0.012, 0.1035), (0, 0, 0.1050), (0, l / 2 - 0.012, 0.1035), (0, l / 2 + 0.0040, 0.090), (0, l / 2 + 0.0035, 0.002)], 0.0021, "MAT_FnCoir", 0.012, 6)
    for s in (-1, 1):
        pipe([(0, 0, 0.1055), (s * 0.026, 0.014, 0.1175), (s * 0.040, 0.0, 0.1100), (s * 0.022, -0.012, 0.1100), (0, 0, 0.1065)], 0.0019, "MAT_FnCoir", 0.014, 6)
    ball(0.0058, (0, 0, 0.1065), "MAT_FnCoir", (1.2, 1, 0.8), 8)
    with group((0.052, -0.030, 0.1045), (0, 0, 0.3)):
        box((0.052, 0.030, 0.0010), (0, 0, 0.0), PAPER, 0.0)


ASSETS = {
    "PK_WetPaper": old_paper, "PK_DirtyRag": rag, "PK_BrokenCup": broken_cup, "PK_CoinPile": coins, "PK_ContractNote": contract, "PK_PaperNote": note,
    "PK_Ledger": ledger, "PK_FieldRadio": field_radio, "PK_SentinelCore": sentinel_core, "PK_Crucifix": crucifix, "PK_FoldedClothes": clothes,
    "PK_GenericParcel": parcel,
}
