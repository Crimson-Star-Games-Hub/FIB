"""Objectes petits i decoració de les cases d'El Raso (CB_*)."""
import random
from math import cos, pi, radians, sin, tau

from mathutils import Vector

from furn_lib import (add, ball, bar, book, bottle, box, carton, cushion, cyl, group, loft, picture, pipe, ring, sheet, turn)
import mansion_builder_lib as L

WAL, PINE, BRASS, IRON = "MAT_FnWalnut", "MAT_FnPine", "MAT_FnBrass", "MAT_FnIron"
CHR, BAK, BLK = "MAT_FnChrome", "MAT_FnBakelite", "MAT_FnBlack"


def frame(w, h, m, d, mat, z=0.0, y=0.0):
    """Marc motllurat amb els cantells a biaix; la cara davantera mira a -Y."""
    prof = [(0.0, 0.0), (0.0, -d * 0.55), (m * 0.22, -d), (m * 0.55, -d * 0.86), (m * 0.78, -d * 0.52), (m, -d * 0.42), (m, 0.0)]
    corners = ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))
    rings = [[(sx * (w / 2 - a), y + b, z + sz * (h / 2 - a)) for a, b in prof] for sx, sz in corners]
    for p, q in zip(rings, rings[1:]):
        obj = loft([p, q], "Marc", mat)
        L._shade(obj, 30.0)
        add(obj)


def painting(w, h, mat, frame_mat, m=0.055):
    def build():
        frame(w, h, m, 0.045, frame_mat, y=-0.003)
        frame(w - 2 * m + 0.004, h - 2 * m + 0.004, 0.012, 0.0215, BRASS, y=-0.0045)
        picture(w - 2 * m - 0.012, h - 2 * m - 0.012, (0, -0.010, 0), mat)
        box((w - 0.03, 0.006, h - 0.03), (0, -0.004, 0), PINE, 0.0)
    return build


def mirror():
    """Mirall de rebedor amb lleixa i ganxos."""
    frame(0.60, 0.76, 0.050, 0.036, WAL, 0.02, -0.004)
    box((0.57, 0.006, 0.73), (0, -0.005, 0.02), PINE, 0.0)
    box((0.51, 0.005, 0.67), (0, -0.012, 0.02), "MAT_FnMirror", 0.0)
    box((0.64, 0.115, 0.018), (0, -0.0615, -0.375), WAL, 0.005)
    for i in range(4):
        x = -0.225 + 0.15 * i
        pipe([(x, -0.006, -0.395), (x, -0.020, -0.412), (x, -0.045, -0.425), (x, -0.052, -0.400)], 0.0045, BRASS, 0.012, 8, 3)
    # Joc de claus penjat
    ring(0.013, 0.0014, (-0.225, -0.047, -0.428), CHR, (0, pi / 2, 0.3), 14, 5)
    turn([(0, 0), (0.030, 0), (0.044, 0.008), (0.040, 0.010), (0, 0.005)], "MAT_FnPorcelain", (0.17, -0.065, -0.366), segs=20)


def clock():
    """Rellotge de paret amb agulles, minutera i vidre."""
    turn([(0.0, 0.0), (0.195, 0.0), (0.200, 0.018), (0.196, 0.044), (0.182, 0.058), (0.170, 0.056), (0.168, 0.030), (0.0, 0.030)],
         "MAT_FnEnamelGreen", (0, 0, 0), (pi / 2, 0, 0), 48)
    cyl(0.167, 0.004, (0, -0.0325, 0), "MAT_FnPaper", (pi / 2, 0, 0), 48)
    for i in range(60):
        a = tau * i / 60
        big = i % 5 == 0
        l, w = (0.026, 0.0065) if big else (0.009, 0.0022)
        r = 0.156 - l / 2
        box((w, 0.0016, l), (sin(a) * r, -0.0351, cos(a) * r), "MAT_FnInk", 0.0, (0, a, 0))
    for a, l, w in ((radians(305), 0.092, 0.010), (radians(62), 0.132, 0.0065)):
        with group((0, -0.0385 - (0.003 if l > 0.1 else 0), 0), (0, a, 0)):
            box((w, 0.0016, l), (0, 0, l / 2 - 0.02), "MAT_FnInk", 0.0)
    box((0.0018, 0.0012, 0.15), (0, -0.0455, 0), "MAT_FnRed", 0.0, (0, radians(200), 0))
    cyl(0.008, 0.018, (0, -0.040, 0), BRASS, (pi / 2, 0, 0), 14)


def radio():
    """Ràdio de vàlvules: caixa de fusta, tela d'altaveu, dial i botons."""
    n = 6

    def sec(k, y):
        w, h, r = 0.235 * k, 0.155 * k, 0.050
        pts = []
        for q, (sx, sz) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
            rr = r if sz > 0 else 0.012
            for i in range(n + 1):
                t = pi / 2 * (q + i / n)
                pts.append((sx * (w - rr) + rr * cos(t), y, 0.168 + sz * (h - rr) + rr * sin(t)))
        return pts
    body = loft([sec(0.985, 0.090), sec(1, 0.082), sec(1, -0.075), sec(0.985, -0.083), sec(0.93, -0.083), sec(0.925, -0.072)], "Caixa", WAL)
    L._shade(body, 40.0)
    add(body)
    box((0.245, 0.006, 0.215), (-0.085, -0.074, 0.175), "MAT_FnCrochet", 0.0)
    for i in range(4):
        box((0.006, 0.010, 0.225), (-0.170 + 0.056 * i, -0.079, 0.175), BRASS, 0.002)
    box((0.135, 0.008, 0.075), (0.128, -0.0755, 0.235), "MAT_FnPaper", 0.002)
    for i in range(7):
        box((0.0018, 0.002, 0.022 if i % 2 else 0.034), (0.074 + 0.018 * i, -0.0803, 0.238), "MAT_FnInk", 0.0)
    box((0.0028, 0.003, 0.062), (0.110, -0.0812, 0.235), "MAT_FnRed", 0.0)
    for s, r in ((-1, 0.022), (1, 0.022)):
        turn([(0, 0), (r, 0), (r * 0.92, 0.016), (r * 0.6, 0.019), (0, 0.019)], BAK, (0.128 + s * 0.038, -0.074, 0.135), (pi / 2, 0, 0), 20)
        turn([(0, 0.019), (r * 0.5, 0.0193), (0, 0.021)], BRASS, (0.128 + s * 0.038, -0.074, 0.135), (pi / 2, 0, 0), 16)
    for i in range(4):
        box((0.024, 0.010, 0.013), (0.083 + 0.030 * i, -0.076, 0.082), "MAT_FnPlastic", 0.003)
    for s in (-1, 1):
        for t in (-1, 1):
            cyl(0.012, 0.016, (s * 0.18, t * 0.055, 0.008), "MAT_FnRubber", segs=12)
    pipe([(0.17, 0.04, 0.30), (0.185, 0.045, 0.40), (0.225, 0.055, 0.548)], 0.0025, CHR, 0, 6, 1)
    cyl(0.007, 0.03, (0.169, 0.040, 0.325), CHR, segs=10)


def plant():
    """Test de fang amb una sansevièria de fulles corbades."""
    turn([(0, 0), (0.120, 0), (0.128, 0.008), (0.165, 0.245), (0.178, 0.250), (0.180, 0.292), (0.166, 0.294), (0.160, 0.262), (0, 0.255)], "MAT_FnTerracotta", segs=36)
    turn([(0, 0.256), (0.162, 0.257), (0.10, 0.272), (0, 0.276)], "MAT_FnSoil", segs=18)
    turn([(0, 0.0), (0.175, 0.0), (0.198, 0.022), (0.192, 0.022), (0.17, 0.006), (0, 0.006)], "MAT_FnTerracotta", (0, 0, -0.0), segs=36)
    rng = random.Random(5)
    for i in range(16):
        a, r0 = tau * i / 16 * 2.4, 0.02 + 0.075 * (i / 16)
        h, lean, w = rng.uniform(0.55, 1.10) * (1.0 - 0.35 * i / 16), 0.05 + 0.16 * i / 16 * rng.uniform(0.7, 1.2), rng.uniform(0.032, 0.044)
        d, side = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        tw = rng.uniform(-0.8, 0.8)

        def leaf(u, v):
            s = (u - 0.5) * 2
            prof = (0.55 + 0.45 * sin(min(1.0, v * 1.7) * pi / 2)) * (1 - max(0.0, (v - 0.55) / 0.45) ** 2.2)
            q = side * cos(tw * v) + d * sin(tw * v)
            nrm = d * cos(tw * v) - side * sin(tw * v)
            return d * (r0 + lean * v * v) + q * (s * w * prof) + nrm * (0.014 * s * s * prof) + Vector((0, 0, 0.262 + h * v))
        sheet(leaf, 4, 9, 0.004, "MAT_FnLeaf")


def rug():
    """Catifa amb dibuix teixit i serrells."""
    box((2.46, 1.78, 0.020), (0, 0, 0.0110), "MAT_FnCrochet", 0.003)
    picture(2.46, 1.77, (0, 0, 0.0222), "MAT_FnRug", (-pi / 2, 0, 0))
    for s in (-1, 1):
        for i in range(28):
            y = -0.86 + 0.0637 * i
            bar((s * 1.225, y, 0.013), (s * 1.298, y + 0.006 * sin(i * 2.7), 0.008), 0.017, 0.012, "MAT_FnCrochet", 0.0)


def doormat():
    box((1.06, 0.62, 0.026), (0, 0, 0.0135), "MAT_FnRubber", 0.006)
    cushion((0.98, 0.54, 0.026), (0, 0, 0.026), "MAT_FnCoir", 0.0, r=0.012, wrinkle=0.003, n=16)
    for s in (-1, 1):
        box((0.86, 0.018, 0.003), (0, s * 0.215, 0.0395), BLK, 0.0)
        box((0.018, 0.412, 0.003), (s * 0.42, 0, 0.0395), BLK, 0.0)


def crate():
    """Caixa de fruita: llistons separats, claus i nansa de corda."""
    rng = random.Random(3)
    w, d, h = 0.92, 0.52, 0.46
    for s in (-1, 1):
        for t in (-1, 1):
            box((0.045, 0.045, h), (s * (w / 2 - 0.0425), t * (d / 2 - 0.0425), h / 2 + 0.012), PINE, 0.003)
        for i in range(3):
            z = 0.085 + 0.155 * i
            box((w, 0.017, 0.130), (0, s * (d / 2 - 0.0095), z), PINE, 0.003, (rng.uniform(-0.01, 0.01), rng.uniform(-0.006, 0.006), 0))
            box((0.017, d - 0.037, 0.130), (s * (w / 2 - 0.0095), 0, z), PINE, 0.003, (0, 0, rng.uniform(-0.004, 0.004)))
            for q in (-1, 1):
                cyl(0.004, 0.003, (q * (w / 2 - 0.045), s * (d / 2), z + 0.03), IRON, (pi / 2, 0, 0), 8)
                cyl(0.004, 0.003, (q * (w / 2 - 0.045), s * (d / 2), z - 0.03), IRON, (pi / 2, 0, 0), 8)
        pipe([(s * w / 2, -0.09, 0.30), (s * (w / 2 + 0.018), -0.07, 0.24), (s * (w / 2 + 0.018), 0.07, 0.24), (s * w / 2, 0.09, 0.30)], 0.008, "MAT_FnRush", 0.05, 8)
    for i in range(4):
        y = -0.195 + 0.13 * i
        box((w - 0.004, 0.122, 0.018), (rng.uniform(-0.006, 0.006), y, 0.482 + (0.004 if i == 2 else 0)), PINE, 0.003, (0, 0, rng.uniform(-0.012, 0.012)))
    for s in (-1, 1):
        box((0.065, 0.50, 0.016), (s * 0.33, 0, 0.500), PINE, 0.003)
    box((w - 0.04, d - 0.04, 0.014), (0, 0, 0.018), PINE, 0.001)


def toolbox():
    """Caixa d'eines de xapa amb tapa a dues aigües i nansa."""
    box((0.54, 0.24, 0.205), (0, 0, 0.1035), "MAT_FnRed", 0.008, segs=3)
    prof = [(-0.128, 0.0), (0.128, 0.0), (0.128, 0.030), (0.055, 0.075), (-0.055, 0.075), (-0.128, 0.030)]
    add(loft([[(x, y, 0.207 + z) for y, z in prof] for x in (-0.279, 0.279)], "Tapa", "MAT_FnRed"))
    box((0.548, 0.246, 0.006), (0, 0, 0.205), BLK, 0.001)
    for s in (-1, 1):
        box((0.034, 0.010, 0.060), (s * 0.17, -0.1285, 0.205), CHR, 0.002)
        box((0.022, 0.012, 0.020), (s * 0.17, -0.133, 0.222), CHR, 0.003)
        box((0.020, 0.028, 0.026), (s * 0.115, 0, 0.292), CHR, 0.003)
        cyl(0.007, 0.036, (s * 0.115, 0, 0.300), CHR, (pi / 2, 0, 0), 10)
    pipe([(-0.115, 0, 0.298), (-0.110, 0, 0.345), (0.110, 0, 0.345), (0.115, 0, 0.298)], 0.0055, CHR, 0.025, 8)
    pipe([(-0.075, 0, 0.345), (0.075, 0, 0.345)], 0.0125, BLK, 0, 12, 1)
    for s in (-1, 1):
        box((0.52, 0.004, 0.006), (0, s * 0.1205, 0.045), "MAT_FnRed", 0.001)


def hammer():
    pipe([(-0.17, 0, 0.018), (0, 0, 0.018), (0.12, 0, 0.018)], 0.0125, "MAT_FnOak", 0, 10, 1, taper=0.0095)
    turn([(0, 0), (0.014, 0), (0.0155, 0.004), (0.0155, 0.020), (0.011, 0.028), (0.0125, 0.045), (0.0125, 0.070), (0, 0.070)], "MAT_FnSteel", (0.128, -0.062, 0.018), (-pi / 2, 0, 0), 14)
    add(loft([[(0.128 + sx * (0.012 - 0.002 * i), 0.006 + 0.018 * i, 0.018 + sz * (0.011 - 0.0022 * i) - 0.0010 * i * i) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for i in range(5)], "Orelles", "MAT_FnSteel"))


def spanner(l=0.22):
    box((l, 0.017, 0.006), (0, 0, 0.004), "MAT_FnSteel", 0.002)
    for s in (-1, 1):
        for a in (-1, 1):
            bar((s * (l / 2 - 0.004), a * 0.006, 0.0045), (s * (l / 2 + 0.024), a * 0.014, 0.0045), 0.007, 0.010, "MAT_FnSteel", 0.002)


def tools():
    """Eines de mà sobre un drap."""
    sheet(lambda u, v: ((u - 0.5) * 0.50 + 0.012 * sin(v * 9), (v - 0.5) * 0.40 + 0.012 * sin(u * 8), 0.004 + 0.004 * abs(sin(u * 7 + v * 5))), 14, 12, 0.003, "MAT_FnTicking")
    with group((-0.02, 0.10, 0.008), (0, 0, 0.12)):
        hammer()
    with group((0.02, -0.01, 0.010), (0, 0, -0.18)):
        spanner()
    with group((0.0, -0.09, 0.012), (0, 0, 0.10)):
        turn([(0, 0), (0.010, 0.002), (0.014, 0.02), (0.012, 0.05), (0.014, 0.09), (0.006, 0.10), (0, 0.10)], "MAT_FnMustardPlastic", (-0.15, 0, 0.014), (0, pi / 2, 0), 14)
        pipe([(-0.055, 0, 0.014), (0.10, 0, 0.014)], 0.0035, "MAT_FnSteel", 0, 8, 1)
    with group((0.19, -0.05, 0.010), (0, 0, 1.2)):
        for s in (-1, 1):
            pipe([(0, s * 0.004, 0.010), (-0.045, s * 0.022, 0.010), (-0.125, s * 0.020, 0.010)], 0.0065, "MAT_FnRed", 0.03, 8)
            add(loft([[(0.0, 0.0, 0.004), (0.0, s * 0.013, 0.004), (0.0, s * 0.013, 0.016), (0.0, 0.0, 0.016)],
                      [(0.058, 0.0, 0.007), (0.058, s * 0.004, 0.007), (0.058, s * 0.004, 0.013), (0.058, 0.0, 0.013)]], "Boca", "MAT_FnSteel"))
        cyl(0.011, 0.016, (0, 0, 0.010), "MAT_FnSteel", segs=14)


def cardboard_box():
    carton((0.48, 0.40, 0.33), (0, 0, 0.001), open_=True, seed=2)
    with group((-0.06, 0.03, 0.02), (0.15, 0.1, 0.3)):
        bottle(0, 0, 0, 0.036, 0.30, "MAT_FnGlassAmber")
    cushion((0.34, 0.26, 0.12), (0.03, 0.0, 0.22), "MAT_FnBlanket", 0.5, r=0.05, wrinkle=0.02, n=9)


def single_bottle():
    prof = [(0, 0.004), (0.026, 0.0), (0.037, 0.004), (0.039, 0.012), (0.039, 0.165), (0.034, 0.195), (0.018, 0.225), (0.0145, 0.24), (0.0145, 0.278), (0.0175, 0.281), (0.0175, 0.292), (0.0130, 0.294), (0, 0.290)]
    turn(prof, "MAT_FnGlassGreen", segs=28)
    cyl(0.0394, 0.075, (0, 0, 0.100), "MAT_FnPaper", segs=28)
    cyl(0.0397, 0.006, (0, 0, 0.128), "MAT_FnRed", segs=28)
    turn([(0.0185, 0.284), (0.0185, 0.300), (0.0165, 0.305), (0, 0.306)], "MAT_FnSteel", segs=20)


def bottle_broken():
    rng = random.Random(6)
    n = 22
    rows = [[(0.039 * cos(tau * i / n), 0.039 * sin(tau * i / n), z) for i in range(n)] for z in (0.0, 0.045)]
    rows.append([(0.039 * cos(tau * i / n), 0.039 * sin(tau * i / n), 0.075 + 0.055 * rng.random() * (1 + (i % 3 == 0))) for i in range(n)])
    rows += [[(0.0345 * cos(tau * i / n), 0.0345 * sin(tau * i / n), rows[2][i][2]) for i in range(n)], [(0.034 * cos(tau * i / n), 0.034 * sin(tau * i / n), 0.006) for i in range(n)]]
    with group((-0.02, 0.0, 0.0), (0, 0, 0)):
        add(loft(rows, "Cul", "MAT_FnGlassGreen"))
    for i in range(12):
        a, r = rng.uniform(0, tau), rng.uniform(0.07, 0.19)
        s = rng.uniform(0.010, 0.028)
        pts = [(s * cos(tau * k / 3 + rng.uniform(-0.6, 0.6)), s * sin(tau * k / 3 + rng.uniform(-0.6, 0.6))) for k in range(3)]
        with group((cos(a) * r, sin(a) * r * 0.8, 0.003), (rng.uniform(-0.15, 0.15), rng.uniform(-0.15, 0.15), a)):
            add(loft([[(x, y, z) for x, y in pts] for z in (0.0, 0.0035)], "Tros", "MAT_FnGlassGreen"))
    with group((0.12, 0.07, 0.019), (0, pi / 2, 0.8)):
        turn([(0.015, -0.03), (0.0145, 0.038), (0.0175, 0.041), (0.0175, 0.052), (0.012, 0.052), (0.011, -0.022)], "MAT_FnGlassGreen", segs=18)
    turn([(0, 0.0006), (0.10, 0.0004), (0.085, 0.0022), (0, 0.0026)], "MAT_FnStain", (0.02, -0.02, 0), segs=20)


def bucket():
    """Galleda de zinc amb nervis i nansa de filferro."""
    turn([(0, 0.012), (0.105, 0.012), (0.108, 0.0), (0.113, 0.0), (0.118, 0.055), (0.123, 0.060), (0.123, 0.068), (0.121, 0.074), (0.144, 0.250), (0.149, 0.255), (0.149, 0.264), (0.147, 0.270),
          (0.152, 0.300), (0.159, 0.304), (0.159, 0.313), (0.152, 0.315), (0.146, 0.300), (0.114, 0.022), (0, 0.020)], "MAT_FnZinc", segs=36)
    for s in (-1, 1):
        box((0.008, 0.034, 0.044), (s * 0.154, 0, 0.283), "MAT_FnZinc", 0.003)
    pts = [(-0.158, 0, 0.285)] + [(-0.157 * cos(pi * i / 12), 0.055 * sin(pi * i / 12), 0.285 + 0.125 * sin(pi * i / 12)) for i in range(1, 12)] + [(0.158, 0, 0.285)]
    pipe(pts, 0.0035, IRON, 0.02, 7, 1)
    pipe([(-0.05, 0.054, 0.406), (0.05, 0.054, 0.406)], 0.012, "MAT_FnOak", 0, 12, 1)


def basketball():
    r = 0.1235
    ball(r, (0, 0, r), "MAT_FnBall", segs=40)
    for rot in ((0, 0, 0), (pi / 2, 0, 0), (pi / 2, 0, pi / 2)):
        ring(r - 0.0006, 0.0021, (0, 0, r), BLK, rot, 56, 6)
    for s in (-1, 1):
        k = 0.60
        ring(r * (1 - k * k) ** 0.5 - 0.0006, 0.0021, (s * r * k, 0, r), BLK, (0, pi / 2, 0), 48, 6)


def basket_hoop():
    """Cistella casolana: tauler de posts pintats, anella i xarxa de corda."""
    for i in range(4):
        box((0.94, 0.020, 0.139), (0, -0.030, -0.243 + 0.1405 * i + 0.032), "MAT_FnEnamel", 0.004)
    for s in (-1, 1):
        box((0.05, 0.022, 0.54), (s * 0.34, -0.010, 0.0), PINE, 0.003)
    for (w, h, x, z) in ((0.40, 0.022, 0, 0.115), (0.40, 0.022, 0, -0.165), (0.022, 0.26, -0.189, -0.025), (0.022, 0.26, 0.189, -0.025)):
        box((w, 0.003, h), (x, -0.0412, z), "MAT_FnRed", 0.0)
    box((0.16, 0.008, 0.12), (0, -0.0445, -0.215), IRON, 0.002)
    R, cy, z0 = 0.225, -0.500, -0.215
    ring(R, 0.0085, (0, cy, z0), "MAT_FnRed", a=44, b=8)
    for s in (-1, 1):
        pipe([(s * 0.05, -0.048, z0 - 0.045), (s * 0.05, -0.14, z0 - 0.04), (s * 0.10, cy + R * 0.90, z0)], 0.007, "MAT_FnRed", 0.03, 8)
    n = 12
    levels = ((1.0, 0.0), (0.90, -0.10), (0.76, -0.20), (0.64, -0.30), (0.62, -0.38))
    for k in range(len(levels) - 1):
        (r0, a0), (r1, a1) = levels[k], levels[k + 1]
        for i in range(n):
            a = tau * (i + 0.5 * (k % 2)) / n
            for q in (-0.5, 0.5):
                b = a + tau * q / n
                bar((R * r0 * cos(a), cy + R * r0 * sin(a), z0 + a0), (R * r1 * cos(b), cy + R * r1 * sin(b), z0 + a1), 0.004, 0.004, "MAT_FnCrochet", 0.0)


def fish_net():
    """Munt de xarxa amb corda, suros i ploms."""
    rng = random.Random(12)

    def heap(u, v):
        a, r = tau * u, 0.30 * v
        k = 1 - v
        z = 0.17 * k ** 0.7 + 0.022 * sin(a * 3 + 1) * v + 0.016 * sin(a * 7 + v * 9) * min(1, v * 3)
        r *= 1 + 0.07 * sin(a * 5)
        return r * cos(a), r * sin(a), max(0.006, z)
    sheet(heap, 36, 10, 0.004, "MAT_FnNet")
    for j in range(5):
        r0, z0 = 0.27 - 0.045 * j, 0.040 + 0.034 * j
        pts = [((r0 + 0.018 * sin(i * 1.9 + j)) * cos(tau * i / 14), (r0 + 0.018 * sin(i * 1.9 + j)) * sin(tau * i / 14), z0 + 0.010 * sin(i * 2.3 + j * 2)) for i in range(15)]
        pipe(pts, 0.0065, "MAT_FnRush", 0.05, 6, 2)
    for i in range(7):
        a, r = tau * i / 7 + 0.3, rng.uniform(0.17, 0.27)
        turn([(0.008, -0.022), (0.026, -0.022), (0.031, -0.014), (0.031, 0.014), (0.026, 0.022), (0.008, 0.022)], "MAT_FnCork", (r * cos(a), r * sin(a), 0.095 + 0.045 * (1 - r / 0.27)), (rng.uniform(1.0, 1.9), 0, a), 14)


def cup():
    turn([(0, 0.004), (0.026, 0.0), (0.030, 0.003), (0.0385, 0.020), (0.0425, 0.050), (0.0435, 0.086), (0.0425, 0.089), (0.0400, 0.087), (0.0385, 0.050), (0.034, 0.018), (0, 0.010)], "MAT_FnPorcelain", segs=32)
    cyl(0.0393, 0.002, (0, 0, 0.066), "MAT_FnStain", segs=28)
    pipe([(0.040, 0, 0.072), (0.070, 0, 0.076), (0.072, 0, 0.035), (0.0385, 0, 0.024)], 0.0048, "MAT_FnPorcelain", 0.022, 9, 5)
    ring(0.0428, 0.0011, (0, 0, 0.0865), "MAT_FnEnamelBlue", a=32, b=5)


def books_pile():
    z = 0.0005
    for t, d, h, m, a in ((0.044, 0.20, 0.27, "MAT_FnBookRed", 0.08), (0.032, 0.18, 0.25, "MAT_FnBookGreen", -0.10), (0.038, 0.17, 0.23, "MAT_FnBookTan", 0.22), (0.024, 0.15, 0.21, "MAT_FnBookBlue", -0.02)):
        with group((h / 2 * cos(a), h / 2 * sin(a), z + t / 2), (0, -pi / 2, a)):
            book(t, d, h, m)
        z += t + 0.0006


ASSETS = {"CB_Radio": radio, "CB_PaintingA": painting(0.98, 0.78, "MAT_FnPaintingA", WAL), "CB_PaintingB": painting(0.70, 0.96, "MAT_FnPaintingB", "MAT_FnOak"),
          "CB_PaintingC": painting(0.62, 0.80, "MAT_FnPaintingC", BLK), "CB_WallClock": clock, "CB_Mirror": mirror, "CB_Plant": plant,
          "CB_Doormat": doormat, "CB_Crate": crate, "CB_Toolbox": toolbox, "CB_Tools": tools, "CB_CardboardBox": cardboard_box,
          "CB_Bottle": single_bottle, "CB_BottleBroken": bottle_broken, "CB_Bucket": bucket, "CB_Basketball": basketball,
          "CB_BasketHoop": basket_hoop, "CB_FishNet": fish_net, "CB_Cup": cup, "CB_Books": books_pile, "CB_Rug": rug}
