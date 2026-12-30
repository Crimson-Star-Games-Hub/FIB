"""Maletes, bosses, caixes petites i roba del kit de reserva."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector

import mansion_builder_lib as L
from furn_lib import add, ball, bar, bottle, box, cushion, cyl, group, pipe, ring, sheet, turn
from pilot_car import loft
from res_objectes_lib import catalogue, catmull, decal, disc, lining, organic, poly, rod, rope, rrect, sack, slab, tube

FAMILY = "objectes"
STEEL, IRON, ANVIL, CHR, BRASS, GOLD = "MAT_FnSteel", "MAT_FnIron", "MAT_FnAnvil", "MAT_FnChrome", "MAT_FnBrass", "MAT_RvGold"
LEA, TAN, BLK, INK, SHEET, PINE = "MAT_FnLeather", "MAT_FnVinylTan", "MAT_FnBlack", "MAT_FnInk", "MAT_FnPaper", "MAT_FnPine"
CANVAS, SAND = "MAT_RvCanvasOlive", "MAT_RvCanvasSand"
UP = (pi / 2, 0, 0)
SIDE = (0, pi / 2, 0)


def ribbon(pts, w, mat, t=0.0024, across=None, steps=4):
    """Corretja plana que segueix una corba; `across` és la direcció de l'amplada."""
    path = catmull([Vector(q) for q in pts], steps)
    k = len(path) - 1
    across = Vector(across) if across else None

    def fn(u, v):
        i = round(u * k)
        d = (path[min(k, i + 1)] - path[max(0, i - 1)]).normalized()
        a = across or d.cross(Vector((0, 0, 1))).normalized()
        return path[i] + a * (v - 0.5) * w
    return sheet(fn, k, 1, t, mat)


def folded(w, d, h, mat, layers=3, seed=0, z=0.0, x=0.0, y=0.0, a=0.0):
    """Peça de roba plegada: capes toves amb el plec davant."""
    rng = random.Random(seed)
    t = h / layers
    with group((x, y, z), (0, 0, a)):
        for i in range(layers):
            cushion((w * rng.uniform(0.96, 1.0), d * rng.uniform(0.95, 1.0), t * 1.12), (rng.uniform(-0.004, 0.004), rng.uniform(-0.004, 0.004), t * (i + 0.5)), mat, 0.12, (0, 0, rng.uniform(-0.02, 0.02)), t * 0.55, 0.0035, 9, None, seed + i)


def handle(x0, x1, y, z, rise, mat, r=0.0085, out=(0, 0, 1)):
    """Nansa de cuir farcida amb les anelles."""
    o = Vector(out)
    a, b = Vector((x0, y, z)), Vector((x1, y, z))
    m = (a + b) / 2
    organic([a + o * 0.004, a.lerp(m, 0.16) + o * rise * 0.72, a.lerp(m, 0.5) + o * rise, m + o * rise * 1.04, b.lerp(m, 0.5) + o * rise, b.lerp(m, 0.16) + o * rise * 0.72, b + o * 0.004],
            [r * 0.55, r * 0.75, r, r * 1.1, r, r * 0.75, r * 0.55], mat, 10, 3)
    for q in (a, b):
        with group(q, (0, 0, 0)):
            if abs(o.z) > 0.5:
                slab(0.030, 0.018, 0.0045, mat, (0, 0, -0.0008), r=0.005, e=0.001)
                cyl(0.0032, 0.0014, (0.010 * (1 if q is b else -1), 0, 0.0040), BRASS, segs=8)
            else:
                slab(0.030, 0.018, 0.0045, mat, (0, 0.0008, 0), UP, r=0.005, e=0.001)


def _case(w, h, d, mat, trim, corners=True, straps=0, r=0.030, seam=0.62):
    """Maleta dreta tancada: caixa, junta, cantoneres, panys i nansa. Davant a -Y."""
    for y0, y1 in ((-d / 2, d / 2 - d * seam - 0.0015), (d / 2 - d * seam + 0.0015, d / 2)):
        # Cada mitja closca es fa de cara i es tomba: així les cantonades rodones són a la silueta
        slab(w, h, y1 - y0, mat, (0, y1, h / 2), UP, r=r, e=0.008, n=5, k=3)
    slab(w - 0.006, h - 0.006, 0.020, INK, (0, d / 2 - d * seam + 0.010, h / 2), UP, r=r, e=0.001, n=5, k=1)
    ys = d / 2 - d * seam
    for y in (ys - 0.0075, ys + 0.0075):
        pts = rrect(w + 0.0010, h + 0.0010, r, 5)
        tube([(a, y, h / 2 + b) for a, b in pts + pts[:1]], 0.0038, trim, 6)
    if corners:
        for sx in (-1, 1):
            for sz in (-1, 1):
                for y in (-d / 2 + 0.018, d / 2 - 0.018):
                    ball(0.030, (sx * (w / 2 - 0.0235), y, h / 2 + sz * (h / 2 - 0.0235)), trim, (0.90, 0.72, 0.90), 10)
    for s in (-1, 1):
        with group((s * w * 0.30, ys, h + 0.0004)):
            slab(0.040, 0.034, 0.0050, BRASS, r=0.004, e=0.0014, n=3)
            box((0.017, 0.040, 0.0045), (0, -0.002, 0.0060), BRASS, 0.0015)
            cyl(0.0038, 0.0022, (0, 0.010, 0.0088), ANVIL, segs=10)
    handle(-0.066, 0.066, ys + 0.004, h + 0.0015, 0.036, trim)
    for i in range(straps):
        x = (-1, 1)[i] * w * 0.185 if straps == 2 else 0
        y0, y1, z1 = -d / 2 - 0.0026, d / 2 + 0.0026, h + 0.0026
        ribbon([(x, y0, 0.004), (x, y0, h * 0.3), (x, y0, h * 0.7), (x, y0, h - 0.010), (x, y0 + 0.010, z1), (x, 0, z1), (x, y1 - 0.010, z1), (x, y1, h - 0.010), (x, y1, h * 0.5), (x, y1, 0.004)], 0.026, trim, 0.0032, (1, 0, 0))
        with group((x, y0 - 0.0030, h * 0.70), UP):
            pts = rrect(0.036, 0.026, 0.004, 3)
            tube([(a, b, 0) for a, b in pts + pts[:1]], 0.0022, BRASS, 6)
            rod((0, -0.012, 0.0015), (0, 0.013, 0.0025), 0.0017, BRASS, 6)


def suitcase_leather():
    """Maleta de cuir dreta amb adhesius d'hotel."""
    _case(0.56, 0.38, 0.165, LEA, TAN, straps=2)
    decal(0.082, 0.082, "hotel", (0.205, -0.0842, 0.150), (pi / 2, 0.18, 0))
    decal(0.076, 0.076, "cartagena", (-0.010, -0.0842, 0.235), (pi / 2, -0.12, 0))
    decal(0.070, 0.070, "fragil", (-0.200, -0.0842, 0.105), (pi / 2, 0.08, 0))


def suitcase_open():
    """Maleta oberta plana amb roba plegada, sabates i una foto."""
    w, d, h = 0.56, 0.37, 0.095

    def tray(z0):
        t = 0.006
        rows = []
        for inset, z in ((0.010, 0.0), (0.002, 0.004), (0, 0.012), (0, h), (t, h), (t, 0.010), (t + 0.006, 0.008)):
            rows.append([(x, y, z) for x, y in rrect(w - 2 * inset, d - 2 * inset, 0.030 - inset * 0.8, 5)])
        obj = loft(rows, "Safata", LEA)
        L._shade(obj, 50)
        add(obj)
        rows = [[(x, y, z) for x, y in rrect(w - 2 * i, d - 2 * i, 0.022, 5)] for i, z in ((t + 0.0010, h - 0.004), (t + 0.0025, h - 0.004), (t + 0.0025, 0.0125), (0.030, 0.0115))]
        lining(rows, "MAT_FnTicking")
        pts = rrect(w + 0.001, d + 0.001, 0.030, 5)
        tube([(a, b, h - 0.005) for a, b in pts + pts[:1]], 0.0038, TAN, 6)
        for sx in (-1, 1):
            for sy in (-1, 1):
                ball(0.030, (sx * (w / 2 - 0.0235), sy * (d / 2 - 0.0235), 0.0245), TAN, (0.90, 0.90, 0.78), 10)
    tray(0)
    # Roba a dins
    folded(0.235, 0.250, 0.075, "MAT_FnLinen", 3, 1, 0.012, -0.135, 0.030, 0.03)
    folded(0.190, 0.200, 0.040, "MAT_FnCheck", 2, 5, 0.088, -0.130, 0.040, -0.10)
    folded(0.215, 0.170, 0.070, "MAT_RvTweedBrown", 2, 9, 0.012, 0.120, 0.075, -0.05)
    folded(0.170, 0.130, 0.028, "MAT_FnFeltRed", 1, 13, 0.082, 0.120, 0.080, 0.16)
    for i, (x, y) in enumerate(((0.065, -0.090), (0.150, -0.105))):
        with group((x, y, 0.045), (0, 0, 0.5 * i)):
            cushion((0.075, 0.080, 0.055), (0, 0, 0), ("MAT_FnBlanket", "MAT_FnMustard")[i], 0.35, r=0.027, wrinkle=0.004, n=8, seed=i)
            ring(0.018, 0.005, (0, 0, 0.026), ("MAT_FnBlanket", "MAT_FnMustard")[i], a=14, b=6)
    # Màniga de camisa que penja per la vora
    ribbon([(-0.150, -0.080, 0.090), (-0.140, -0.150, 0.102), (-0.132, -0.189, 0.103), (-0.126, -0.200, 0.080), (-0.122, -0.206, 0.030), (-0.118, -0.232, 0.005)], 0.074, "MAT_FnLinen", 0.0075, (1, 0.05, 0), 5)
    slab(0.090, 0.066, 0.0008, SHEET, (0.190, -0.018, 0.0920), (0.05, 0.12, 0.7), r=0.001, e=0.0002, n=1, k=1)
    decal(0.088, 0.064, "foto_grup", (0.1902, -0.018, 0.0942), (0.05, 0.12, 0.7))
    # Tapa oberta cap enrere
    with group((0, d / 2 + 0.003, h - 0.003), (1.92, 0, 0)):
        with group((0, d / 2 + 0.003, -h)):
            tray(0)
            for s in (-1, 1):
                ribbon([(s * 0.12, -0.170, 0.030), (s * 0.05, -0.05, 0.036), (s * -0.05, 0.05, 0.036), (s * -0.12, 0.170, 0.030)], 0.020, TAN, 0.0025 if s > 0 else 0.0060)
    for x in (-0.17, 0.17):
        cyl(0.0050, 0.050, (x, d / 2 + 0.004, h - 0.004), BRASS, SIDE, 10)
    for s in (-1, 1):
        box((0.036, 0.0050, 0.030), (s * 0.168, -d / 2 - 0.0020, h - 0.020), BRASS, 0.0015)
    handle(-0.062, 0.062, -d / 2 - 0.0010, h - 0.040, 0.030, TAN, 0.0080, (0, -1, -0.25))


def suitcase_card():
    """Maleta de cartró vella lligada amb corda."""
    w, h, d = 0.50, 0.33, 0.150
    _case(w, h, d, "MAT_FnCard", IRON, corners=False, r=0.018, seam=0.55)
    for sx in (-1, 1):
        for sz in (0, 1):
            for y in (-1, 1):
                for rot, off in ((UP, (0, y * (d / 2 + 0.0002), 0)),):
                    poly([(0, 0), (-sx * 0.044, 0), (-sx * 0.040, 0.012 * (1 if not sz else -1)), (-sx * 0.012, 0.040 * (1 if not sz else -1)), (0, 0.044 * (1 if not sz else -1))][:: (1 if (sx > 0) == bool(sz) else -1)], 0.0018, IRON, (sx * (w / 2 - 0.006), off[1] + (0.0018 if y > 0 else 0.0), 0.006 if not sz else h - 0.006), UP, 0.0004)
    R = "MAT_RvRope"
    e = 0.0045
    for x in (-0.110, 0.125):
        k = 0.008 * (1 if x > 0 else -1)
        pts = [(x, -d / 2 - e, 0.006), (x + k, -d / 2 - e, h / 2), (x, -d / 2 - e, h - 0.008), (x, -d / 2 + 0.010, h + e), (x + k * 0.5, 0, h + e), (x, d / 2 - 0.010, h + e), (x, d / 2 + e, h - 0.008), (x - k, d / 2 + e, h / 2), (x, d / 2 + e, 0.006)]
        tube(catmull(pts, 3), 0.0042, R, 6)
    z = 0.180
    pts = [(-w / 2 - e, 0.0, z), (-w / 2 - e, -d / 2 + 0.010, z), (-w / 2 + 0.012, -d / 2 - e - 0.002, z), (-0.110, -d / 2 - e - 0.007, z + 0.002), (0, -d / 2 - e - 0.001, z - 0.004), (0.125, -d / 2 - e - 0.007, z), (w / 2 - 0.012, -d / 2 - e - 0.002, z), (w / 2 + e, -d / 2 + 0.010, z), (w / 2 + e, d / 2 - 0.010, z), (w / 2 - 0.012, d / 2 + e + 0.002, z), (0, d / 2 + e + 0.004, z), (-w / 2 + 0.012, d / 2 + e + 0.002, z), (-w / 2 - e, d / 2 - 0.010, z), (-w / 2 - e, 0.0, z)]
    tube(catmull(pts, 3), 0.0042, R, 6)
    with group((0.125, -d / 2 - 0.0165, z)):
        ball(0.0095, (0, 0.002, 0), R, (1.2, 0.8, 1), 10)
        for s in (-1, 1):
            tube(catmull([(0, 0, 0), (s * 0.020, -0.004, 0.012), (s * 0.038, -0.001, 0.002), (s * 0.022, 0.000, -0.012), (0, 0, 0)], 4), 0.0034, R, 6)
            tube(catmull([(0, 0, 0), (s * 0.010, -0.001, -0.024), (s * 0.022, 0.003, -0.052)], 4), 0.0034, R, 6)
    decal(0.074, 0.074, "fragil", (-0.182, -d / 2 - 0.0016, 0.080), (pi / 2, -0.10, 0))




def suitcase_stack():
    """Tres maletes apilades amb una capsa de barrets al capdamunt."""
    for w, h, d, m, t, z, a, kw in ((0.62, 0.42, 0.190, LEA, TAN, 0.0, 0.04, {"straps": 2}), (0.54, 0.36, 0.160, "MAT_RvPaintNavy", BRASS, 0.196, -0.10, {}), (0.44, 0.30, 0.130, "MAT_FnVinylGreen", TAN, 0.358, 0.16, {"corners": False})):
        with group((0, 0, z), (0, 0, a)):
            with group((0, h / 2, d / 2), (pi / 2, 0, 0)):
                _case(w, h, d, m, t, **kw)
    with group((0.010, 0.010, 0.4900), (0, 0, 0.3)):
        turn([(0, 0), (0.130, 0), (0.134, 0.003), (0.134, 0.105), (0, 0.105)], "MAT_FnFormica", segs=40)
        turn([(0.1345, 0.098), (0.1385, 0.099), (0.1385, 0.132), (0.134, 0.137), (0, 0.139)], "MAT_FnRetableBlue", segs=40)
        ribbon([(-0.1385, 0, 0.004), (-0.1420, 0, 0.060), (-0.1420, 0, 0.130), (-0.128, 0, 0.1430), (0, 0, 0.1445), (0.128, 0, 0.1430), (0.1420, 0, 0.130), (0.1420, 0, 0.060), (0.1385, 0, 0.004)], 0.018, "MAT_RvSilkGold", 0.0014, (0, 1, 0))
        for s in (-1, 1):
            organic([(0, 0, 0.147), (s * 0.026, 0.010, 0.164), (s * 0.050, 0.006, 0.152), (s * 0.026, -0.006, 0.148), (0, 0, 0.147)], [(0.004, 0.002), (0.010, 0.002), (0.012, 0.002), (0.010, 0.002), (0.004, 0.002)], "MAT_RvSilkGold", 8, 3)


def small_trunk():
    """Bagul petit de tapa corba, amb llistons i ferramenta."""
    w, d, h = 0.60, 0.36, 0.235
    box((w, d, h), (0, 0, 0.012 + h / 2), "MAT_FnVinylGreen", 0.006)
    n = 14

    def arc(r, k=1.0):
        return [(-(d / 2 * k) * cos(pi * i / n), r * sin(pi * i / n)) for i in range(n + 1)]
    z0 = 0.012 + h + 0.004
    for x0, x1, k, m in ((-w / 2, w / 2, 1.0, "MAT_FnVinylGreen"),):
        obj = loft([[(x, y, z0 + z) for y, z in arc(0.110)] for x in (x0, x1)], "Tapa", m)
        L._shade(obj, 40)
        add(obj)
    for x in (-0.292, -0.105, 0.105, 0.292):
        rows = [[(x + s * 0.017, y * 1.022, z0 - 0.0018 + z) for y, z in arc(0.115)] for s in (-1, 1)]
        obj = loft(rows, "Llistó", "MAT_FnOak")
        L._shade(obj, 40)
        add(obj)
        for s in (-1, 1):
            box((0.034, 0.012, h - 0.006), (x, s * (d / 2 + 0.0020), 0.012 + h / 2), "MAT_FnOak", 0.002)
            for z in (0.030, 0.222):
                turn([(0, 0), (0.0055, 0), (0.0045, 0.003), (0, 0.0045)], BRASS, (x, s * (d / 2 + 0.0078), z), (-s * pi / 2 + (0 if s < 0 else 0), 0, 0) if s < 0 else (-pi / 2, 0, 0), 10)
    for s in (-1, 1):
        for z, hh in ((0.020, 0.030), (0.236, 0.022)):
            box((w + 0.010, 0.0060, hh), (0, s * (d / 2 + 0.0008), z + 0.004), IRON, 0.0012)
            box((0.0060, d + 0.004, hh - 0.003), (s * (w / 2 + 0.0012), 0, z + 0.004), IRON, 0.0012)
        box((w + 0.008, 0.0070, 0.018), (0, s * (d / 2 + 0.0005), z0 + 0.0115), IRON, 0.0012)
        with group((s * (w / 2 + 0.004), 0, 0.150)):
            for y in (-0.055, 0.055):
                box((0.007, 0.026, 0.034), (0, y, 0), IRON, 0.002)
            tube(catmull([(0.004 * s, -0.055, 0.004), (0.020 * s, -0.045, -0.014), (0.023 * s, 0, -0.024), (0.020 * s, 0.045, -0.014), (0.004 * s, 0.055, 0.004)], 4), 0.0075, LEA, 8)
        cyl(0.012, 0.014, (s * 0.25, -0.13, 0.006), IRON, segs=12)
        cyl(0.012, 0.014, (s * 0.25, 0.13, 0.006), IRON, segs=12)
    with group((0, -d / 2 - 0.0035, z0 - 0.020)):
        slab(0.070, 0.080, 0.0045, BRASS, (0, 0, -0.018), UP, r=0.010, e=0.0015)
        slab(0.036, 0.062, 0.0045, BRASS, (0, -0.0042, 0.012), UP, r=0.008, e=0.0015)
        cyl(0.0058, 0.0020, (0, -0.0052, -0.036), INK, UP, 12)
        box((0.0040, 0.0020, 0.0130), (0, -0.0052, -0.042), INK, 0)
    for s in (-1, 1):
        with group((s * 0.200, -d / 2 - 0.0060, z0)):
            box((0.026, 0.006, 0.062), (0, 0, 0), BRASS, 0.002)
            box((0.034, 0.007, 0.018), (0, -0.0022, -0.014), BRASS, 0.002)


def _roll(w, r, mat, loc, seed=0):
    """Manta enrotllada amb l'espiral als caps."""
    with group(loc):
        organic([(-w / 2, 0, 0), (-w * 0.2, 0, -0.002), (w * 0.2, 0, -0.002), (w / 2, 0, 0)], [(r, r * 0.95)] * 4, mat, 20, 3, (False, False), lump=0.004, freq=24, seed=seed)
        for s in (-1, 1):
            pts = [(s * (w / 2 + 0.001), (r * 0.12 + r * 0.80 * i / 40) * cos(i * 0.42), (r * 0.12 + r * 0.78 * i / 40) * sin(i * 0.42)) for i in range(41)]
            tube(pts, r * 0.075, mat, 5)


def rucksack_army():
    """Motxilla militar de lona amb butxaques i manta enrotllada."""
    sack([(0.004, 0.130, 0.070), (0.020, 0.160, 0.092), (0.120, 0.172, 0.105), (0.260, 0.165, 0.098), (0.360, 0.150, 0.088), (0.400, 0.110, 0.060), (0.410, 0.030, 0.020)], CANVAS, 36, 3.6, 2, lump=0.007, freq=14)
    # Solapa
    sheet(lambda u, v: Vector(((u - 0.5) * (0.300 + 0.022 * v), 0.080 - 0.186 * min(1, v / 0.52) - 0.013 * sin(pi * min(1, v / 0.52)) - 0.006 * max(0, v - 0.52), 0.404 + 0.016 * sin(pi * min(1, v / 0.52)) - 0.032 * abs(2 * u - 1) ** 3 - 0.245 * max(0, v - 0.50))), 12, 14, 0.0045, CANVAS)
    for s in (-1, 1):
        x = s * 0.075
        sack([(0.050, 0.052, 0.018, x, -0.108), (0.060, 0.060, 0.028, x, -0.112), (0.120, 0.060, 0.032, x, -0.114), (0.175, 0.055, 0.024, x, -0.110), (0.185, 0.030, 0.010, x, -0.106)], CANVAS, 20, 3.4, 2, lump=0.003, freq=26, seed=s)
        sheet(lambda u, v, q=x: Vector((q + (u - 0.5) * 0.122, -0.100 - 0.046 * min(1, v * 2) - 0.002 * v, 0.190 - 0.052 * max(0, v - 0.42) / 0.58 - 0.006 * abs(2 * u - 1) ** 2)), 6, 8, 0.0035, CANVAS)
        ribbon([(x, -0.1420, 0.178), (x, -0.1520, 0.150), (x, -0.1530, 0.115), (x, -0.1500, 0.085)], 0.016, LEA, 0.0028, (1, 0, 0))
        box((0.026, 0.0050, 0.019), (x, -0.1565, 0.120), BRASS, 0.002)
        ribbon([(x, -0.098, 0.395), (x, -0.1210, 0.355), (x, -0.1220, 0.290), (x, -0.1160, 0.235)], 0.020, LEA, 0.0028, (1, 0, 0))
        box((0.030, 0.0050, 0.022), (x, -0.1255, 0.262), BRASS, 0.002)
        # Corretges de l'esquena
        ribbon([(s * 0.045, 0.082, 0.372), (s * 0.070, 0.122, 0.345), (s * 0.098, 0.146, 0.230), (s * 0.120, 0.128, 0.110), (s * 0.130, 0.088, 0.045)], 0.040, CANVAS, 0.0060, (1, 0.1 * s, 0.0), 5)
        ribbon([(s * 0.100, -0.104, 0.372), (s * 0.100, -0.096, 0.408), (s * 0.100, -0.068, 0.500), (s * 0.100, 0.000, 0.532), (s * 0.100, 0.066, 0.500), (s * 0.100, 0.084, 0.408), (s * 0.100, 0.092, 0.360)], 0.020, LEA, 0.0030, (1, 0, 0))
    _roll(0.390, 0.062, "MAT_RvKnitGrey", (0, 0.0, 0.466))
    tube(catmull([(-0.035, 0.084, 0.385), (-0.025, 0.104, 0.402), (0.025, 0.104, 0.402), (0.035, 0.084, 0.385)], 4), 0.0060, LEA, 8)


def rucksack_hike():
    """Motxilla d'excursió alta amb butxaca, cordó i cantimplora de llauna."""
    C = "MAT_RvCanvasOrange"
    sack([(0.004, 0.105, 0.075), (0.022, 0.138, 0.102), (0.140, 0.150, 0.118), (0.300, 0.142, 0.108), (0.420, 0.128, 0.096), (0.470, 0.092, 0.072), (0.500, 0.060, 0.050), (0.525, 0.078, 0.064)], C, 32, 2.8, 2, lump=0.008, freq=13)
    tube([(0.064 * cos(tau * i / 24), 0.054 * sin(tau * i / 24), 0.498) for i in range(25)], 0.0042, "MAT_RvRope", 6)
    sack([(0.432, 0.100, 0.082, 0, -0.004), (0.434, 0.134, 0.108, 0, -0.006), (0.470, 0.142, 0.114, 0, -0.008), (0.505, 0.136, 0.106, 0, -0.006), (0.528, 0.108, 0.080, 0, -0.002), (0.534, 0.010, 0.010)], "MAT_RvCanvasSand", 34, 3.4, 2, lump=0.008, freq=18, seed=3)
    sack([(0.070, 0.082, 0.020, 0, -0.112), (0.084, 0.098, 0.036, 0, -0.118), (0.180, 0.098, 0.040, 0, -0.116), (0.255, 0.086, 0.026, 0, -0.106), (0.265, 0.040, 0.010, 0, -0.100)], C, 22, 3.2, 2, lump=0.004, freq=22, seed=2)
    sheet(lambda u, v: Vector(((u - 0.5) * 0.190, -0.094 - 0.062 * min(1, v * 2.2), 0.272 - 0.085 * max(0, v - 0.35) / 0.65 - 0.010 * abs(2 * u - 1) ** 2)), 8, 9, 0.0035, LEA)
    ribbon([(0, -0.1600, 0.236), (0, -0.1650, 0.200), (0, -0.1640, 0.150)], 0.018, LEA, 0.0060, (1, 0, 0))
    box((0.028, 0.0050, 0.022), (0, -0.1695, 0.185), BRASS, 0.002)
    for s in (-1, 1):
        ribbon([(s * 0.072, -0.106, 0.512), (s * 0.072, -0.126, 0.482), (s * 0.072, -0.129, 0.430), (s * 0.072, -0.120, 0.390), (s * 0.070, -0.118, 0.330)], 0.018, LEA, 0.0030, (1, 0, 0))
        box((0.028, 0.0050, 0.022), (s * 0.072, -0.1250, 0.385), BRASS, 0.002)
        ribbon([(s * 0.040, 0.080, 0.455), (s * 0.066, 0.128, 0.420), (s * 0.092, 0.158, 0.290), (s * 0.108, 0.146, 0.140), (s * 0.115, 0.100, 0.055)], 0.044, LEA, 0.0080, (1, 0.1 * s, 0), 5)
    with group((0.168, -0.010, 0.120)):
        turn([(0, -0.055), (0.034, -0.055), (0.036, -0.050), (0.036, 0.060), (0.026, 0.078), (0.014, 0.084), (0.014, 0.094), (0, 0.094)], "MAT_RvAluminium", segs=24)
        cyl(0.0165, 0.018, (0, 0, 0.098), "MAT_FnBakelite", segs=16, bevel=0.002)
        for z in (-0.020, 0.035):
            tube([(0.0375 * cos(tau * i / 20), 0.0375 * sin(tau * i / 20), z) for i in range(21)], 0.0032, LEA, 5)


def handbag():
    """Bossa de mà de senyora amb tanca de boleta."""
    M = "MAT_RvLeatherOxblood"
    sack([(0.002, 0.108, 0.042), (0.012, 0.124, 0.052), (0.060, 0.130, 0.056), (0.110, 0.114, 0.040), (0.148, 0.098, 0.019), (0.158, 0.092, 0.013)], M, 36, 2.8, 2, folds=0, lump=0.004, freq=22)
    for s in (-1, 1):
        for i in range(5):
            x = -0.056 + 0.028 * i
            organic([(x, s * 0.0150, 0.152), (x * 1.12, s * 0.0400, 0.112), (x * 1.16, s * 0.0525, 0.076)], [0.0014, 0.0032, 0.0006], M, 6, 3)
        pts = [(-0.098, s * 0.006, 0.128), (-0.097, s * 0.007, 0.158), (-0.060, s * 0.008, 0.164), (0.060, s * 0.008, 0.164), (0.097, s * 0.007, 0.158), (0.098, s * 0.006, 0.128)]
        pipe(pts, 0.0048, GOLD, 0.012, 8, 4)
        ball(0.0070, (s * 0.0062, s * -0.001, 0.1745), GOLD, segs=12)
        ring(0.0060, 0.0014, (s * 0.072, 0, 0.1730), GOLD, UP, 14, 5)
    ribbon([(-0.072, 0, 0.176), (-0.066, 0.004, 0.220), (-0.036, 0.010, 0.262), (0.0, 0.012, 0.274), (0.036, 0.010, 0.262), (0.066, 0.004, 0.220), (0.072, 0, 0.176)], 0.013, M, 0.0046, (0, 1, 0), 5)


def duffel():
    """Sac de lona mariner, caigut i mig ple."""
    rows = []
    prof = ((-0.300, 0.090, 0.0), (-0.292, 0.128, 0.0), (-0.200, 0.142, 0.006), (-0.050, 0.132, -0.004), (0.090, 0.138, 0.006), (0.200, 0.118, 0.0), (0.262, 0.070, 0.004), (0.292, 0.040, 0.010), (0.318, 0.052, 0.014), (0.350, 0.064, 0.012))
    a = catmull([Vector(q) for q in prof], 3)
    from mathutils import noise
    for i, q in enumerate(a):
        row = []
        for j in range(30):
            t = tau * j / 30
            f = 1 + (0.10 * sin(9 * t) if q.x > 0.22 else 0.018 * sin(5 * t + q.x * 9))
            v = Vector((q.x, q.y * f * cos(t) * 1.08, q.y * f * sin(t) * 0.92))
            v += noise.noise_vector(v * 11 + Vector((3, 1, 2))) * 0.014
            v.z = max(v.z, -0.108 + 0.006 * abs(cos(t)))
            row.append(v + Vector((0, 0, 0.1100 + q.z)))
        rows.append(row)
    obj = loft(rows, "Sac", "MAT_RvCanvasBlue")
    L._shade(obj, 70)
    add(obj)
    tube([(0.290 + 0.002 * sin(i), 0.047 * cos(tau * i / 24), 0.120 + 0.043 * sin(tau * i / 24)) for i in range(25)], 0.0062, "MAT_RvRope", 7)
    rope([(0.290, -0.047, 0.120), (0.300, -0.080, 0.050), (0.280, -0.130, 0.0070), (0.200, -0.190, 0.0070), (0.120, -0.180, 0.0070), (0.060, -0.220, 0.0070)], 0.0060, "MAT_RvRope", 7, 6)
    ribbon([(-0.262, -0.030, 0.232), (-0.120, -0.075, 0.262), (0.050, -0.070, 0.268), (0.205, -0.020, 0.214)], 0.036, "MAT_FnLinen", 0.0048, (0.15, 1, 0.28), 6)
    for x in (-0.255, 0.198):
        box((0.030, 0.050, 0.006), (x, -0.028, 0.232 if x < 0 else 0.217), LEA, 0.002, (0, 0.08 if x < 0 else 0.28, 0.2))


def wicker_basket():
    """Cistell de vímet amb nansa i tapa de drap de quadres."""
    W = "MAT_RvWicker"
    n, m = 36, 9
    for k in range(m):
        t = k / (m - 1)
        z = 0.012 + 0.128 * t
        rx, ry = 0.135 + 0.040 * t, 0.095 + 0.030 * t
        pts = []
        for i in range(n * 2 + 1):
            a = tau * i / (n * 2)
            f = 1 + 0.026 * (1 if (i // 2 + k) % 2 else -1) * (1 if i % 2 else 0)
            pts.append((rx * f * cos(a), ry * f * sin(a), z))
        tube(pts, 0.0082, W, 5)
    rows = [[((0.130 + 0.040 * t) * s * cos(tau * i / 24), (0.090 + 0.030 * t) * s * sin(tau * i / 24), 0.004 + 0.132 * t) for i in range(24)] for t, s in ((0, 0.98), (1, 0.99), (1, 0.95), (0.04, 0.93))]
    add(loft(rows, "Interior", "MAT_FnRush"))
    for phase in (0, 1):
        tube([((0.178 + 0.0065 * cos(i * 0.9 + phase * pi)) * cos(tau * i / 56), (0.128 + 0.0065 * cos(i * 0.9 + phase * pi)) * sin(tau * i / 56), 0.150 + 0.0065 * sin(i * 0.9 + phase * pi)) for i in range(57)], 0.0068, W, 5)
    for q in range(3):
        tube([(-(0.170 + 0.002 * q) * cos(pi * i / 24), 0.008 * sin(i * 0.8 + tau * q / 3), 0.140 + 0.190 * sin(pi * i / 24) + 0.008 * cos(i * 0.8 + tau * q / 3)) for i in range(25)], 0.0066, W, 5)
    from mathutils import noise

    def cloth(u, v):
        x, y = (u - 0.5) * 0.42, (v - 0.5) * 0.34
        r = ((x / 0.160) ** 2 + (y / 0.112) ** 2) ** 0.5
        z = 0.170 + 0.022 * max(0, 1 - r * r) + 0.010 * abs(noise.noise(Vector((x * 18, y * 18, 1))))
        if r > 1.24:
            z -= (r - 1.24) * 0.19
            k = 1.0 + 0.03 * sin(9 * (x + y) * 6)
            x, y = x / r * (1.26 + 0.12 * (r - 1.24)) * k, y / r * (1.32 + 0.12 * (r - 1.24)) * k
        return Vector((x, y, z))
    sheet(cloth, 20, 18, 0.0028, "MAT_FnCheck")


def small_safe(open_):
    def build():
        w, d, h = 0.36, 0.32, 0.36
        M = "MAT_FnSafeGreen"
        t = 0.034
        for s in (-1, 1):
            cyl(0.020, 0.014, (s * 0.13, -0.11, 0.007), IRON, segs=14)
            cyl(0.020, 0.014, (s * 0.13, 0.11, 0.007), IRON, segs=14)
        with group((0, 0, 0.012)):
            if not open_:
                slab(w, h, d, M, (0, d / 2, h / 2), UP, r=0.016, e=0.006, n=3)
            else:

                slab(w, h, 0.040, M, (0, d / 2, h / 2), UP, r=0.016, e=0.006, n=3)
                rows = []
                for (ww, hh, r), y in (((w - 0.0004, h - 0.0004, 0.016), d / 2 - 0.030), ((w, h, 0.016), d / 2 - 0.045), ((w, h, 0.016), -d / 2 + 0.006), ((w - 0.012, h - 0.012, 0.012), -d / 2), ((w - 2 * t, h - 2 * t, 0.006), -d / 2), ((w - 2 * t, h - 2 * t, 0.006), d / 2 - 0.030)):
                    rows.append([(x, y, h / 2 + z) for x, z in rrect(ww, hh, r, 3)])
                obj = loft(rows, "Cos", M)
                L._shade(obj, 40)
                add(obj)
                iw, ih = w - 2 * t, h - 2 * t
                rows = [[(x, y, h / 2 + z) for x, z in rrect(a, b, 0.005, 3)] for a, b, y in ((iw - 0.003, ih - 0.003, -d / 2 + 0.010), (iw - 0.006, ih - 0.006, -d / 2 + 0.010), (iw - 0.006, ih - 0.006, d / 2 - 0.046))]
                lining(rows, "MAT_FnFeltGreen")
                box((iw - 0.004, 0.225, 0.006), (0, 0.010, h / 2 + 0.020), M, 0.001)
                z = t + 0.004
                rng = random.Random(4)
                for i in range(6):
                    slab(0.112, 0.052, 0.0085, ("MAT_FnFolder", "MAT_RvPaintMint")[i % 2], (-0.075 + 0.004 * rng.random(), -0.050, z + 0.0088 * i), (0, 0, rng.uniform(-0.06, 0.06)), r=0.001, e=0.001, n=1, k=1)
                decal(0.112, 0.049, "b500", (-0.073, -0.050, z + 0.0088 * 6 + 0.0012))
                for i, (x, y, k) in enumerate(((0.055, -0.080, 5), (0.090, -0.060, 3), (0.060, -0.040, 4))):
                    for q in range(k):
                        turn([(0, 0), (0.0150, 0), (0.0150, 0.0026), (0.0125, 0.0028), (0, 0.0024)], GOLD, (x + rng.uniform(-0.001, 0.001), y + rng.uniform(-0.001, 0.001), z + 0.0028 * q), segs=16)
                for i in range(4):
                    box((0.200, 0.150, 0.0060), (rng.uniform(-0.008, 0.008), 0.0, h / 2 + 0.0270 + 0.0066 * i), ("MAT_FnFolder", SHEET)[i % 2], 0.0008, (0, 0, rng.uniform(-0.06, 0.06)))
            hinge = -w / 2 + 0.010
            a = -1.95 if open_ else 0.0
            with group((hinge, -d / 2 - 0.0045, 0), (0, 0, a)):
                with group((-hinge, d / 2 + 0.0045 - 0.0045, 0)):
                    y = -d / 2
                    slab(w - 0.030, h - 0.030, 0.026, M, (0.002, y, h / 2), UP, r=0.012, e=0.005, n=3)
                    slab(w - 0.090, h - 0.090, 0.004, M, (0.002, y - 0.0245, h / 2), UP, r=0.010, e=0.002, n=3)
                    if open_:
                        slab(w - 2 * t - 0.014, h - 2 * t - 0.014, 0.020, STEEL, (0.002, y + 0.0185, h / 2), UP, r=0.004, e=0.002, n=2)
                        for z in (0.110, 0.180, 0.250):
                            cyl(0.0095, 0.030, (w / 2 - t - 0.012, y + 0.0085, z), CHR, SIDE, 14, 0.002)
                    with group((-0.035, y - 0.0280, h / 2 + 0.040), UP):
                        turn([(0, 0), (0.036, 0), (0.036, 0.004), (0.030, 0.006), (0, 0.006)], CHR, segs=36)
                        turn([(0.026, 0.005), (0.027, 0.016), (0.022, 0.019), (0.014, 0.019), (0.012, 0.030), (0, 0.031)], BLK, segs=28)
                        for i in range(24):
                            q = tau * i / 24
                            box((0.0012, 0.0045 if i % 4 else 0.0065, 0.0010), (0.0315 * sin(q), 0.0315 * cos(q), 0.0063), INK, 0, (0, 0, -q))
                        box((0.0018, 0.007, 0.0012), (0, 0.0175, 0.0190), "MAT_FnRed", 0)
                    with group((0.080, y - 0.0280, h / 2 + 0.040), UP):
                        turn([(0, 0), (0.017, 0), (0.017, 0.005), (0.010, 0.008), (0.009, 0.024), (0, 0.025)], CHR, segs=20)
                        organic([(0, 0.006, 0.022), (0.002, -0.022, 0.024), (0.003, -0.062, 0.022)], [(0.0085, 0.0055), (0.0065, 0.0050), (0.0080, 0.0060)], CHR, 12, 3)
                    slab(0.100, 0.026, 0.0030, BRASS, (0.002, y - 0.0278, h / 2 - 0.080), UP, r=0.003, e=0.0008)
                    for i, ww in enumerate((0.070, 0.046)):
                        box((ww, 0.0012, 0.0036), (0.002, y - 0.0310, h / 2 - 0.0760 - 0.0085 * i), INK, 0)
            for z in (0.075, h - 0.075):
                cyl(0.0085, 0.048, (hinge - 0.012, -d / 2 - 0.0075, z), IRON, segs=14, bevel=0.002)
    return build


def ammo_box():
    """Caixa de munició oberta amb la cinta de cartutxos."""
    M = "MAT_RvPaintOlive"
    w, d, h = 0.290, 0.150, 0.170
    rows = [[(x, y, z) for x, y in rrect(w - 2 * i, d - 2 * i, 0.012, 3)] for i, z in ((0.003, 0.0), (0, 0.004), (0, h), (0.004, h), (0.004, 0.006))]
    obj = loft(rows, "Caixa", M)
    L._shade(obj, 40)
    add(obj)
    for z in (0.030, 0.125):
        pts = rrect(w + 0.001, d + 0.001, 0.012, 3)
        tube([(a, b, z) for a, b in pts + pts[:1]], 0.0032, M, 6)
    decal(0.150, 0.075, "municio", (0, -d / 2 - 0.0016, 0.078), UP)
    with group((w / 2 - 0.001, 0, h + 0.004), (0, 1.80, 0)):
        with group((-w / 2 + 0.001, 0, 0)):
            slab(w + 0.012, d + 0.012, 0.018, M, (0, 0, -0.010), r=0.014, e=0.004)
            for x in (-0.055, 0.055):
                box((0.012, 0.022, 0.007), (x, 0, 0.0100), IRON, 0.002)
            pipe([(-0.055, 0, 0.012), (-0.045, 0, 0.026), (0.045, 0, 0.026), (0.055, 0, 0.012)], 0.0040, IRON, 0.010, 8, 3)
    cyl(0.0045, 0.110, (w / 2 + 0.003, 0, h + 0.002), IRON, UP, 10)
    with group((-w / 2 - 0.004, 0, h - 0.040)):
        box((0.006, 0.050, 0.046), (0, 0, 0), IRON, 0.002)
        pipe([(-0.004, -0.020, -0.012), (-0.010, -0.020, 0.044), (-0.010, 0.020, 0.044), (-0.004, 0.020, -0.012)], 0.0030, IRON, 0.008, 7, 3)
    box((w - 0.016, d - 0.016, 0.004), (0, 0, 0.104), INK, 0)

    def round_(p, d_, s=1.0):
        q = Vector(p)
        d_ = Vector(d_).normalized()
        o = turn([(0, 0), (0.0062, 0), (0.0062, 0.0015), (0.0052, 0.0025), (0.0060, 0.0040), (0.0056, 0.044), (0.0042, 0.050), (0.0042, 0.054)], BRASS, segs=8)
        o2 = turn([(0.0040, 0.052), (0.0038, 0.062), (0.0022, 0.074), (0, 0.078)], "MAT_FnCopper", segs=8)
        for ob in (o, o2):
            ob.rotation_euler = d_.to_track_quat("Z", "Y").to_euler()
            ob.location = q
    # Capes de la cinta i un tram que surt per la vora
    for row in range(2):
        for i in range(16):
            x = -0.116 + 0.0148 * i + 0.004 * row
            round_((x, -0.040 + 0.010 * row + 0.002 * sin(i * 1.7), 0.114 + 0.0135 * row + 0.003 * sin(i * 0.9 + row)), (0.03 * sin(i), 1, 0.02))
    path = catmull([(-0.060, 0, 0.142), (-0.080, -0.030, 0.170), (-0.086, -0.074, 0.186), (-0.086, -0.094, 0.160), (-0.084, -0.096, 0.100), (-0.086, -0.100, 0.040), (-0.082, -0.125, 0.012), (-0.078, -0.175, 0.010)], 3)
    acc, last = 0.0, path[0]
    for q, nx in zip(path, path[1:]):
        for f in (0.0, 0.5):
            p = q.lerp(nx, f)
            acc += (p - last).length
            last = p
            if acc > 0.0135:
                acc = 0
                round_(p + Vector((-0.036, 0, 0)), (1, 0, 0.02))
    for off in (-0.018, 0.004):
        ribbon([q + Vector((off, 0, 0)) for q in path[::3]], 0.010, IRON, 0.0135, (1, 0, 0), 3)


def straw_crate():
    """Caixa de fusta amb palla i ampolles embalades."""
    w, d, h = 0.46, 0.30, 0.20
    rng = random.Random(7)
    for s in (-1, 1):
        for i in range(2):
            z = 0.054 + 0.096 * i
            box((w, 0.014, 0.088), (0, s * (d / 2 - 0.008), z), PINE, 0.002, (0, rng.uniform(-0.006, 0.006), 0))
            box((0.014, d - 0.032, 0.0875), (s * (w / 2 - 0.022), 0, z), PINE, 0.002)
        for x in (-1, 1):
            box((0.036, 0.012, h - 0.004), (x * (w / 2 - 0.022), s * (d / 2 + 0.0035), h / 2 + 0.002), PINE, 0.002)
            for z in (0.040, 0.066, 0.136, 0.162):
                cyl(0.0030, 0.0016, (x * (w / 2 - 0.022), s * (d / 2 + 0.0098), z), IRON, UP, 7)
    for i in range(3):
        box((w - 0.040, 0.092, 0.012), (0, -0.095 + 0.095 * i, 0.0075), PINE, 0.002)
    cushion((w - 0.055, d - 0.030, 0.130), (0, 0, 0.100), "MAT_RvStraw", 0.30, r=0.030, wrinkle=0.022, n=14)
    for i in range(130):
        a = rng.uniform(0, tau)
        x, y = rng.uniform(-0.200, 0.200), rng.uniform(-0.120, 0.120)
        z = 0.166 + 0.026 * (1 - (x / 0.20) ** 2) * (1 - (y / 0.13) ** 2) + rng.uniform(-0.004, 0.014)
        ln = rng.uniform(0.030, 0.075)
        dv = Vector((cos(a), sin(a), rng.uniform(-0.25, 0.45)))
        p = Vector((x, y, z))
        add(loft([[p + dv * ln * t + Vector((0.0013 * k * cos(q * tau / 3), 0.0013 * k * sin(q * tau / 3), -0.010 * t * t + 0.0013 * k * sin(q * 2.0))) for q in range(3)] for t, k in ((-0.5, 0.7), (0.05, 1.0), (0.5, 0.5))], "Palla", "MAT_RvStraw"))
    for x, y, a, m in ((-0.045, 0.052, 0.10, "MAT_FnGlassGreen"), (0.030, -0.044, -0.12, "MAT_FnGlassAmber")):
        with group((x, y, 0.186), (pi / 2 - 0.16, 0, a + pi / 2)):
            bottle(0, 0, -0.110, 0.034, 0.250, m, "MAT_FnCork")
    with group((0.150, 0.170, 0.012), (-0.16, 0, 0)):
        for i in range(3):
            box((0.140, 0.012, 0.330), (-0.300 + 0.145 * i, 0.012, 0.165), PINE, 0.002)
        for z in (0.060, 0.265):
            box((0.430, 0.011, 0.034), (-0.155, 0.0235, z), PINE, 0.002)


def medicine_box():
    """Farmaciola de xapa oberta amb flascons, benes i xeringa."""
    w, d, h = 0.300, 0.200, 0.085
    M = "MAT_RvPaintWhite"
    rows = [[(x, y, z) for x, y in rrect(w - 2 * i, d - 2 * i, 0.014, 3)] for i, z in ((0.003, 0.0), (0, 0.004), (0, h), (0.003, h), (0.003, 0.006))]
    obj = loft(rows, "Farmaciola", M)
    L._shade(obj, 40)
    add(obj)
    with group((0, d / 2 + 0.002, h + 0.001), (-1.88, 0, 0)):
        rows = [[(x, y - d / 2 - 0.001, z) for x, y in rrect(w + 0.004 - 2 * i, d + 0.004 - 2 * i, 0.015, 3)] for i, z in ((0, -0.002), (0, 0.026), (0.003, 0.030), (0.0045, 0.0265), (0.003, 0.0250), (0.003, -0.002))]
        obj = loft(rows[:3], "Tapa", M)
        L._shade(obj, 40)
        add(obj)
        decal(0.130, 0.130, "botiqui", (0, -d / 2, -0.0045), (pi, 0, 0))
        decal(0.130, 0.130, "botiqui", (0, -d / 2, 0.0315), (0, 0, pi))
    for x in (-0.09, 0.09):
        cyl(0.0040, 0.040, (x, d / 2 + 0.003, h), STEEL, SIDE, 10)
    for i, (x, y, r, hh, m) in enumerate(((-0.120, 0.055, 0.018, 0.098, "MAT_FnGlassAmber"), (-0.078, 0.060, 0.016, 0.084, "MAT_FnGlassAmber"), (-0.118, 0.014, 0.017, 0.076, "MAT_RvGlassBlue"), (-0.040, 0.066, 0.014, 0.102, "MAT_FnGlassClear"), (-0.078, 0.018, 0.015, 0.090, "MAT_FnGlassGreen"))):
        bottle(x, y, 0.007, r, hh, m, "MAT_FnCork" if i % 2 else "MAT_FnBakelite")
    for x, y, z, a in ((0.045, 0.052, 0.030, 0.2), (0.108, 0.050, 0.030, -0.3), (0.075, 0.046, 0.068, 0.9)):
        with group((x, y, z), (0, pi / 2, a)):
            turn([(0, -0.028), (0.0065, -0.029), (0.0220, -0.030), (0.0230, -0.028), (0.0230, 0.028), (0.0220, 0.030), (0.0065, 0.029), (0, 0.028)], "MAT_FnLinen", segs=20)
            for q in (-1, 1):
                tube([(0.0045 * (1 + i * 0.16) * cos(i * 0.75), 0.0045 * (1 + i * 0.16) * sin(i * 0.75), q * 0.0302) for i in range(24)], 0.0007, "MAT_FnCrochet", 4)
    folded(0.115, 0.080, 0.036, "MAT_FnLinen", 3, 3, 0.006, 0.070, -0.045)
    with group((-0.075, -0.048, 0.022), (0, 0, 0.12)):
        slab(0.110, 0.046, 0.016, STEEL, (0, 0, -0.014), r=0.010, e=0.003)
        turn([(0, -0.030), (0.0080, -0.030), (0.0080, 0.030), (0.0030, 0.033), (0, 0.033)], "MAT_FnGlassClear", (0, 0, 0.0110), SIDE, 14)
        cyl(0.0070, 0.026, (0.008, 0, 0.0110), "MAT_FnFluid", SIDE, 12)
        rod((-0.052, 0, 0.0110), (-0.006, 0, 0.0110), 0.0018, STEEL, 8)
        cyl(0.0085, 0.0025, (-0.052, 0, 0.0110), STEEL, SIDE, 14)
        ring(0.0105, 0.0016, (-0.031, 0, 0.0110), STEEL, SIDE, 16, 6)
        rod((0.032, 0, 0.0110), (0.066, 0, 0.0110), 0.0007, STEEL, 6)


def money_case():
    """Maletí obert ple de feixos de bitllets."""
    w, d, h = 0.42, 0.30, 0.055
    M = "MAT_RvLeatherBlack"
    rng = random.Random(2)

    def half():
        rows = [[(x, y, z) for x, y in rrect(w - 2 * i, d - 2 * i, 0.016, 4)] for i, z in ((0.006, 0.0), (0, 0.006), (0, h), (0.006, h), (0.006, 0.008))]
        obj = loft(rows, "Mitja", M)
        L._shade(obj, 40)
        add(obj)
        rows = [[(x, y, z) for x, y in rrect(w - 2 * i, d - 2 * i, 0.012, 4)] for i, z in ((0.0070, h - 0.003), (0.0085, h - 0.003), (0.0085, 0.0105), (0.020, 0.0100))]
        lining(rows, "MAT_FnFeltGreen")
        pts = rrect(w - 0.004, d - 0.004, 0.015, 4)
        tube([(a, b, h) for a, b in pts + pts[:1]], 0.0030, STEEL, 6)
    half()
    for i in range(3):
        for j in range(4):
            top = 2 if (i, j) != (2, 0) else 1
            for k in range(top):
                x, y, z, a = -0.131 + 0.131 * i, -0.103 + 0.0675 * j, 0.012 + 0.0185 * k, rng.uniform(-0.025, 0.025)
                with group((x, y, z), (0, 0, a)):
                    slab(0.124, 0.060, 0.0175, "MAT_FnFolder", r=0.001, e=0.0012, n=1, k=1)
                    if k == top - 1:
                        decal(0.122, 0.0555, "b500" if (i + j) % 3 == 0 else "b100", (0, 0, 0.0191))
                        box((0.024, 0.0620, 0.0025), (0, 0, 0.0195), SHEET, 0.0005)
                        box((0.0236, 0.0016, 0.0170), (0, -0.0306, 0.0090), SHEET, 0)
    with group((0.100, -0.205, 0.0004), (0, 0, 0.5)):
        slab(0.124, 0.060, 0.0175, "MAT_FnFolder", r=0.001, e=0.0012, n=1, k=1)
        decal(0.122, 0.0555, "b100", (0, 0, 0.0191))
        box((0.024, 0.0620, 0.0025), (0, 0, 0.0195), SHEET, 0.0005)
    with group((0, d / 2 + 0.002, h + 0.001), (1.88, 0, 0)):
        with group((0, d / 2 + 0.002, -h - 0.001)):
            half()
            slab(0.300, 0.150, 0.003, M, (0, 0.030, 0.0105), r=0.010, e=0.001)
    for x in (-0.12, 0.12):
        cyl(0.0042, 0.040, (x, d / 2 + 0.002, h + 0.001), STEEL, SIDE, 10)
        box((0.034, 0.005, 0.024), (x, -d / 2 - 0.0015, h - 0.013), BRASS, 0.0015)
    handle(-0.055, 0.055, -d / 2 - 0.0008, 0.028, 0.030, M, 0.0080, (0, -1, 0))


def canteen():
    """Cantimplora de feltre amb corretja."""
    F = "MAT_FnBlanket"
    sack([(0.004, 0.050, 0.022), (0.016, 0.082, 0.033), (0.070, 0.104, 0.040), (0.125, 0.090, 0.036), (0.165, 0.052, 0.027), (0.184, 0.024, 0.018), (0.190, 0.018, 0.016)], F, 30, 2.3, 3, lump=0.003, freq=26)
    sack([(0.182, 0.019, 0.0165), (0.196, 0.0165, 0.0160), (0.206, 0.0165, 0.0160)], "MAT_RvAluminium", 18, steps=2)
    turn([(0, 0), (0.0195, 0), (0.0205, 0.003), (0.0205, 0.018), (0.0170, 0.022), (0, 0.023)], "MAT_FnBakelite", (0, 0, 0.203), segs=20)
    ribbon([(0, -0.0165, 0.190), (0, -0.0310, 0.165), (0, -0.0425, 0.120), (0, -0.0455, 0.070), (0, -0.0390, 0.020), (0, -0.020, 0.001), (0, 0.020, 0.001), (0, 0.0390, 0.020), (0, 0.0455, 0.070), (0, 0.0425, 0.120), (0, 0.0310, 0.165), (0, 0.0165, 0.190)], 0.022, LEA, 0.0030, (1, 0, 0))
    for z, y in ((0.150, -0.0385), (0.045, -0.0475)):
        turn([(0, 0), (0.0062, 0), (0.0050, 0.003), (0, 0.0042)], BRASS, (0, y - 0.0008, z), UP, 14)
    for s in (-1, 1):
        ring(0.0095, 0.0017, (s * 0.0780, 0, 0.1480), BRASS, (pi / 2, 0, 0), 16, 6)
        box((0.012, 0.026, 0.020), (s * 0.0730, 0, 0.1360), LEA, 0.003, (0, s * 0.5, 0))
    ribbon([(0.0845, 0, 0.151), (0.112, 0.012, 0.110), (0.124, 0.030, 0.030), (0.105, 0.075, 0.0030), (0.020, 0.105, 0.0030), (-0.080, 0.088, 0.0030), (-0.122, 0.040, 0.0200), (-0.112, 0.014, 0.110), (-0.0845, 0, 0.151)], 0.017, LEA, 0.0028, None, 5)


def coin_pouch():
    """Saquet de cuir tombat amb monedes d'or escampades."""
    rng = random.Random(12)
    sack([(0.001, 0.028, 0.026), (0.006, 0.040, 0.037), (0.026, 0.045, 0.042), (0.046, 0.032, 0.030), (0.057, 0.014, 0.014), (0.063, 0.015, 0.015), (0.078, 0.027, 0.024), (0.0785, 0.025, 0.022), (0.069, 0.018, 0.016)], "MAT_FnVinylTan", 30, 2.0, 3, folds=9, amp=0.055, lump=0.003, freq=40)
    tube([(0.0165 * cos(tau * i / 20), 0.0165 * sin(tau * i / 20), 0.0585 + 0.001 * sin(i)) for i in range(21)], 0.0022, "MAT_FnVelvetRed", 6)
    for s in (-1, 1):
        rope([(s * 0.004, -0.0165, 0.0585), (s * 0.014, -0.034, 0.050), (s * 0.022, -0.0460, 0.026), (s * 0.030, -0.052, 0.0025), (s * 0.044, -0.060, 0.0025)], 0.0018, "MAT_FnVelvetRed", 6, 5)
        ball(0.0038, (s * 0.046, -0.061, 0.0038), GOLD, segs=8)
    coin = [(0, 0), (0.0105, 0), (0.0110, 0.0004), (0.0110, 0.0018), (0.0104, 0.0022), (0.0092, 0.0022), (0.0090, 0.0016), (0, 0.0018)]
    for x, y, z, rx, ry in ((0.062, -0.020, 0, 0, 0), (0.076, -0.006, 0.0022, 0.16, 0.05), (0.068, 0.018, 0, 0, 0), (0.088, 0.012, 0, 0, 0), (0.052, -0.044, 0, 0, 0), (0.060, 0.000, 0.0023, 0, 0), (0.094, -0.024, 0, 0, 0), (-0.055, -0.026, 0, 0, 0), (0.056, 0.004, 0.0046, 0.1, -0.1)):
        turn(coin, GOLD, (x, y, z + 0.0002), (rx, ry, 0), 16)
    for x, y in ((0.004, -0.006), (-0.008, 0.004), (0.007, 0.007)):
        turn(coin, GOLD, (x, y, 0.0715), (0.5 + 8 * x, 0.4, 0), 12)


def fedora():
    """Barret de feltre amb cinta."""
    F, n = "MAT_RvKnitGrey", 40
    prof = [(0.150, 0.010), (0.1505, 0.0125), (0.148, 0.0140), (0.118, 0.0090), (0.094, 0.0080), (0.0880, 0.0160), (0.0850, 0.0500), (0.0800, 0.0840), (0.0745, 0.1010), (0.0640, 0.1110), (0.0480, 0.1150), (0.0280, 0.1150), (0.0050, 0.1150)]
    rows = []
    for k, (r, z) in enumerate(prof):
        row = []
        for i in range(n):
            t = tau * i / n
            c, s = cos(t), sin(t)
            f = min(1, max(0, (r - 0.094) / 0.055))
            zz = z + f * (0.020 * c * c - 0.0060) - f * 0.010 * max(0, -s) ** 2 if k < 5 else z
            x, y = r * 0.90 * c, r * 1.08 * s
            if k >= 7:
                g = (0, 0.12, 0.45, 0.75, 0.95, 1.0, 1.0)[k - 6]
                x *= 1 - 0.20 * max(0, -s) ** 2 * (1 if k < 9 else 0.5) * min(1, 2 * g)
                zz -= 0.024 * 2.718 ** (-(x / 0.024) ** 2) * g
            row.append((x, y, max(0.0015, zz)))
        rows.append(row)
    under = [[(x, y, max(0.0002, z - 0.0030)) for x, y, z in rows[k]] for k in (4, 3, 2)]
    inner = [[(x * 0.96, y * 0.96, z + 0.002) for x, y, z in rows[4]]]
    obj = loft(inner + under + rows, "Barret", F)
    L._shade(obj, 60)
    add(obj)
    rib = [[(r * 0.90 * cos(tau * i / n) * 1.0, r * 1.08 * sin(tau * i / n), z) for i in range(n)] for r, z in ((0.0895, 0.0145), (0.0905, 0.0160), (0.0880, 0.0400), (0.0860, 0.0410))]
    lining(rib, "MAT_RvVelvetBlack", False)
    with group((0.0810, 0.004, 0.028), (0, 0, 0)):
        for s in (-1, 1):
            organic([(0.001, 0, 0), (0.0035, s * 0.012, 0.001), (0.0010, s * 0.024, 0)], [(0.0020, 0.005), (0.0030, 0.0105), (0.0022, 0.0110)], "MAT_RvVelvetBlack", 10, 3)
        box((0.006, 0.0075, 0.016), (0.0030, 0, 0), "MAT_RvVelvetBlack", 0.002)


def _shoe(mat, high, seed=0, sole=INK):
    """Sabata o bota: sola, pala, taló, llengüeta i cordons; la punta mira a -Y."""
    n = 28

    def last(k, z, dy=0.0):
        """Planta de la sola: punta ampla, enfranc estret i taló rodó."""
        out = []
        for i in range(n):
            t = tau * i / n
            y = -0.142 * sin(t) * k
            w = 0.041 + 0.0075 * sin((y + 0.03) * -14) - 0.006 * max(0, 1 - ((y - 0.035) / 0.04) ** 2)
            out.append(Vector((w * k * cos(t) * (1 + 0.10 * abs(sin(t)) ** 3) + 0.006 * (y < 0) * (-y / 0.14), y + dy, z)))
        return out
    toe = lambda q: 0.010 * max(0, (-q.y - 0.085) / 0.055) ** 2
    rows = [[q + Vector((0, 0, toe(q))) for q in last(k, z)] for k, z in ((0.985, 0.0140), (1.03, 0.0155), (1.03, 0.0225), (0.985, 0.0240))]
    obj = loft(rows, "Sola", sole)
    L._shade(obj, 40)
    add(obj)
    heel = [[Vector((0.034 * k * cos(tau * i / 18), 0.095 + 0.040 * k * max(-0.85, sin(tau * i / 18)), z)) for i in range(18)] for k, z in ((0.98, 0.0), (1, 0.002), (1.02, 0.0165))]
    obj = loft(heel, "Taló", sole)
    L._shade(obj, 40)
    add(obj)
    top = 0.235 if high else 0.082
    # Seccions de baix a dalt: la pala baixa cap a la punta
    from mathutils import noise
    rows = []
    sect = [(0.022, 0.995, 0.0, 0), (0.034, 1.0, 0.0, 0.0), (0.050, 0.90, 0.004, 0.22), (0.066, 0.80, 0.010, 0.52), (0.082, 0.72, 0.016, 0.86)]
    if high:
        sect += [(0.105, 0.68, 0.020, 1.0), (0.140, 0.68, 0.018, 1.0), (0.185, 0.72, 0.016, 1.0), (0.225, 0.75, 0.016, 1.0), (0.235, 0.75, 0.016, 1.0)]
    for z, k, dy, up in sect:
        row = []
        for i, q in enumerate(last(k, z)):
            y = q.y
            if y < 0.0:
                y = y * (1 - 0.72 * up)
            v = Vector((q.x * (1 + 0.06 * up), y + dy + (0.012 * up if y > 0 else 0) * 0, z + (toe(q) if z < 0.04 else 0)))
            v += noise.noise_vector(v * 24 + Vector((seed * 7, 2, 4))) * (0.0045 if z > 0.03 else 0.001) * (1.6 if high and z > 0.10 else 1)
            row.append(v)
        rows.append(row)
    c = sum(rows[-1], Vector()) / n
    rows.append([c + (q - c) * 0.90 + Vector((0, 0, 0.001)) for q in rows[-1]])
    rows.append([c + (q - c) * 0.86 - Vector((0, 0, top * 0.55)) for q in rows[-2]])
    obj = loft(rows, "Pell", mat)
    L._shade(obj, 60)
    add(obj)
    disc_c = c - Vector((0, 0, top * 0.50))
    poly([((q - c).x * 0.87, (q - c).y * 0.87) for q in rows[-3]], 0.002, INK, disc_c)
    # Cordons sobre l'empenya
    front = [min(r, key=lambda q: q.y) for r in rows[2:len(sect)]]
    pairs = []
    line = catmull(front, 3)
    count = 7 if high else 4
    for i in range(count):
        p = line[int((0.18 + 0.78 * i / (count - 1)) * (len(line) - 1))]
        pairs.append((p + Vector((-0.0135, 0.0015, 0)), p + Vector((0.0135, 0.0015, 0)), p))
    tongue = [p[2] + Vector((0, -0.0005, 0.0006)) for p in pairs] + [pairs[-1][2] + Vector((0.002, -0.006, 0.022))]
    ribbon(tongue, 0.034, mat, 0.0030, (1, 0, 0), 3)
    for i, (a, b, p) in enumerate(pairs):
        o = Vector((0, -0.0040, 0.0030))
        tube([a + o * 0.6, p + o * 1.3, b + o * 0.6], 0.0015, "MAT_RvRope", 5)
        for q in (a, b):
            ring(0.0026, 0.0009, q + o * 0.45, BRASS, (0.9, 0, 0), 8, 4)
        if i:
            tube([pairs[i - 1][0] + o * 0.6, pairs[i - 1][2].lerp(p, 0.5) + o * 1.6, b + o * 0.6], 0.0013, "MAT_RvRope", 5)
    a = pairs[-1][2] + Vector((0, -0.0045, 0.0030))
    for s in (-1, 1):
        rope([a, a + Vector((s * 0.020, -0.012, 0.004)), a + Vector((s * 0.034, -0.012, -0.010)), a + Vector((s * 0.018, -0.010, -0.008)), a], 0.0014, "MAT_RvRope", 5, 4)
        rope([a, a + Vector((s * 0.012, -0.013, -0.012)), a + Vector((s * 0.022, -0.020 - (0.004 if high else 0), -0.034))], 0.0014, "MAT_RvRope", 5, 4)


def old_shoes():
    """Parell de sabates velles, una de tombada."""
    with group((-0.060, 0, 0), (0, 0, 0.10)):
        _shoe("MAT_FnLeather", False, 1)
    with group((0.075, 0.020, 0.046), (0, 1.42, -0.35)):
        with group((0, 0, -0.035)):
            _shoe("MAT_FnLeather", False, 2)


def boots():
    """Botes militars gastades."""
    with group((-0.062, 0.010, 0), (0, 0, 0.12)):
        _shoe("MAT_RvLeatherBlack", True, 3)
    with group((0.066, -0.010, 0), (0, 0, -0.20)):
        _shoe("MAT_RvLeatherBlack", True, 4)


def folded_blankets():
    """Pila de mantes plegades amb ratlles."""
    z = 0.0
    for i, (w, d, h, m, s) in enumerate(((0.46, 0.35, 0.080, "MAT_FnBlanket", "MAT_FnLinen"), (0.44, 0.34, 0.070, "MAT_RvBurlap", "MAT_FnFeltRed"), (0.42, 0.32, 0.064, "MAT_RvKnitGrey", "MAT_RvCanvasBlue"))):
        a = (0.03, -0.06, 0.05)[i]
        with group((0.004 * i, -0.006 * i, z), (0, 0, a)):
            t = h / 2
            # Cada manta és una banda plegada en S, amb el llom rodó al davant
            prof = []
            for k in range(9):
                q = -pi / 2 + pi * k / 8
                prof.append((-d / 2 + t - t * cos(q), t + t * sin(q)))
            outer = [(d / 2, 0.002)] + prof[:1] + prof[1:] + [(d / 2, h - 0.002)]
            nx = 12
            from mathutils import noise
            rows = []
            for j in range(nx + 1):
                x = (j / nx - 0.5) * w
                e = 0.90 if j in (0, nx) else 1.0
                rows.append([Vector((x, y, h / 2 + (zz - h / 2) * e)) + noise.noise_vector(Vector((x * 9, y * 9, zz * 20 + i * 3))) * 0.006 for y, zz in outer])
            obj = loft(rows, "Manta", m)
            L._shade(obj, 60)
            add(obj)
            for x in (-0.150, -0.125, 0.130):
                pts = [Vector((x, y, h / 2 + (zz - h / 2))) + noise.noise_vector(Vector((x * 9, y * 9, zz * 20 + i * 3))) * 0.006 for y, zz in outer]
                c = Vector((x, 0, h / 2))
                ribbon([p + Vector((0, (p.y - 0) * 0.008 - (0.0014 if p.y < -d / 2 + t else 0), 0.0016 * (1 if p.z > h / 2 else -0.4))) for p in pts[1:]], 0.013, s, 0.0012, (1, 0, 0), 2)
            for k in (0.33, 0.66):
                for s_ in (-1, 1):
                    tube([(s_ * (w / 2 + 0.0008), -d / 2 + t, h * k), (s_ * (w / 2 + 0.0008), 0, h * k + 0.002), (s_ * (w / 2 + 0.0004), d / 2 - 0.006, h * k)], 0.0016, "MAT_FnShadow", 4)
        z += h - 0.002


def umbrella():
    """Paraigua negre plegat amb mànec de canya, estirat."""
    with group((0, 0, 0.036), (0, 0.0, 0)):
        n = 32
        rows = []
        for x, r, amp in ((-0.300, 0.010, 0.05), (-0.290, 0.026, 0.20), (-0.180, 0.034, 0.24), (0.000, 0.030, 0.22), (0.200, 0.020, 0.18), (0.340, 0.011, 0.10), (0.385, 0.0065, 0.0)):
            rows.append([(x, r * (1 + amp * sin(8 * tau * j / n + 1.2 * x)) * cos(tau * j / n + 3.0 * x), r * (1 + amp * sin(8 * tau * j / n + 1.2 * x)) * sin(tau * j / n + 3.0 * x)) for j in range(n)])
        full = []
        for a, b in zip(rows, rows[1:]):
            full += [a, [tuple((Vector(p) + Vector(q)) / 2) for p, q in zip(a, b)]]
        obj = loft(full + rows[-1:], "Tela", "MAT_RvVelvetBlack")
        L._shade(obj, 70)
        add(obj)
        tube([(-0.075, 0.0365 * cos(tau * i / 20), 0.0365 * sin(tau * i / 20)) for i in range(21)], 0.0042, "MAT_RvVelvetBlack", 5)
        cyl(0.0050, 0.0040, (-0.075, -0.0400, 0.004), BRASS, UP, 10)
        for i in range(8):
            a = tau * i / 8 + 0.2
            rod((-0.296, 0.022 * cos(a), 0.022 * sin(a)), (-0.312, 0.025 * cos(a), 0.025 * sin(a)), 0.0014, STEEL, 5)
        rod((-0.400, 0, 0), (0.380, 0, 0), 0.0046, STEEL, 10)
        turn([(0.0075, 0.375), (0.0065, 0.390), (0.0045, 0.430), (0, 0.434)], BRASS, rot=SIDE, segs=12)
        turn([(0, -0.405), (0.0085, -0.404), (0.0095, -0.398), (0.0090, -0.385), (0, -0.384)], BRASS, rot=SIDE, segs=14)
        organic([(-0.400, 0, 0), (-0.450, 0, 0), (-0.500, -0.006, 0), (-0.538, -0.034, -0.004), (-0.532, -0.072, -0.008), (-0.498, -0.088, -0.010), (-0.470, -0.078, -0.010)], [0.0082, 0.0090, 0.0092, 0.0094, 0.0092, 0.0090, 0.0086], "MAT_FnBurl", 12, 4)
        for x in (-0.435, -0.480):
            ring(0.0091, 0.0014, (x, -0.001 if x < -0.46 else 0, 0), "MAT_FnBurl", SIDE, 14, 5)


_V = ["estacio", "motel", "dormitori", "viatge"]
_M = ["militar", "campament", "boti"]
ASSETS = catalogue({
    "RV_SuitcaseLeather": (suitcase_leather, "Maleta de cuir dreta amb adhesius d'hotel", "terra", _V),
    "RV_SuitcaseOpen": (suitcase_open, "Maleta de cuir oberta amb roba", "terra", _V + ["boti"]),
    "RV_SuitcaseCardboard": (suitcase_card, "Maleta de cartró lligada amb corda", "terra", _V + ["refugi"]),
    "RV_SuitcaseStack": (suitcase_stack, "Pila de maletes amb capsa de barrets", "terra", _V),
    "RV_TrunkSmall": (small_trunk, "Bagul petit de tapa corba", "terra", ["dormitori", "mansio", "golfes", "boti"]),
    "RV_RucksackArmy": (rucksack_army, "Motxilla militar amb manta enrotllada", "terra", _M),
    "RV_RucksackHiking": (rucksack_hike, "Motxilla d'excursió amb cantimplora", "terra", ["campament", "bosc", "refugi", "boti"]),
    "RV_HandbagLady": (handbag, "Bossa de mà amb tanca de boleta", "sobretaula", ["dormitori", "motel", "mansio", "boti"]),
    "RV_DuffelBag": (duffel, "Sac de lona mariner tombat", "terra", ["vaixell", "platja", "campament", "boti"]),
    "RV_WickerBasketCloth": (wicker_basket, "Cistell de vímet amb drap de quadres", "sobretaula", ["cuina", "mercat", "camp", "casa"]),
    "RV_SafeSmall": (small_safe(False), "Caixa forta petita tancada", "terra", ["despatx", "mansio", "ajuntament", "valuos"]),
    "RV_SafeSmallOpen": (small_safe(True), "Caixa forta petita oberta amb diners", "terra", ["despatx", "mansio", "ajuntament", "valuos"]),
    "RV_AmmoBoxOpen": (ammo_box, "Caixa de munició oberta amb la cinta", "terra", _M + ["bunker"]),
    "RV_CrateStraw": (straw_crate, "Caixa de fusta amb palla i ampolles", "terra", ["magatzem", "mercat", "vaixell", "boti"]),
    "RV_MedicineBox": (medicine_box, "Farmaciola oberta amb flascons i benes", "sobretaula", ["hospital", "bunker", "bany", "boti"]),
    "RV_MoneyBriefcase": (money_case, "Maletí obert ple de bitllets", "sobretaula", ["despatx", "motel", "mansio", "valuos"]),
    "RV_Canteen": (canteen, "Cantimplora de feltre amb corretja", "sobretaula", _M),
    "RV_CoinPouch": (coin_pouch, "Saquet de monedes d'or", "sobretaula", ["boti", "valuos", "mansio"]),
    "RV_HatFedora": (fedora, "Barret de feltre amb cinta", "sobretaula", ["casa", "bar", "mansio", "motel"]),
    "RV_ShoesOld": (old_shoes, "Parell de sabates velles", "terra", ["dormitori", "motel", "casa"]),
    "RV_BootsArmy": (boots, "Botes militars gastades", "terra", _M + ["refugi"]),
    "RV_BlanketsFolded": (folded_blankets, "Pila de mantes plegades", "sobretaula", ["dormitori", "refugi", "hospital", "motel"]),
    "RV_UmbrellaClosed": (umbrella, "Paraigua plegat, estirat", "sobretaula", ["casa", "rebedor", "mansio", "carrer"]),
})
