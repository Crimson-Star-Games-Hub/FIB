"""Objectes que es poden recollir (`item_pickups/PK_*`), a mida real i amb la
base a z = 0. Aquí hi ha les eines comunes, les begudes i el menjar; la resta és
a `furn_pickups_gear.py` i `furn_pickups_papers.py`.

Les etiquetes i els papers surten del full `item_prints_color.jpg`
(`tools/paint_item_prints.gd`); `PRINTS` en té els rectangles en píxels.
"""
import random
from math import cos, pi, sin, tau

import bmesh
from mathutils import Vector, noise

import furn_lib as F
import mansion_builder_lib as L
from furn_lib import ball, bar, box, cushion, cyl, group, label, loft, pipe, ring, sheet, turn
from furn_plant import Y90
from pilot_car import new_object

PRINT = "MAT_FnPrints"
SHEET = (2048.0, 1024.0)
PRINTS = {
    "red": (0, 0, 384, 256), "white": (384, 0, 384, 256), "champagne": (768, 0, 384, 256), "cognac": (1152, 0, 256, 256), "whisky": (1408, 0, 256, 256),
    "vodka": (1664, 0, 256, 256), "cross": (1920, 0, 128, 128), "cell": (1920, 128, 128, 128), "beer": (0, 256, 384, 192), "ration": (384, 256, 384, 192),
    "chocolate": (768, 256, 288, 192), "bullets": (1056, 256, 256, 192), "shells": (1312, 256, 256, 192), "powder": (1568, 256, 256, 192), "battery": (1824, 256, 224, 192),
    "contract": (0, 448, 408, 576), "note": (408, 448, 408, 288), "caviar": (408, 736, 288, 288), "news": (816, 448, 440, 576), "ledger": (1256, 448, 792, 576),
}
STEEL, IRON, RUST, ZINC, BRASS, COPPER, CHROME = ("MAT_Fn" + k for k in ("Steel", "Iron", "Rust", "Zinc", "Brass", "Copper", "Chrome"))
PAPER, OLD, CARD, CORK, BLACK, RUBBER = ("MAT_Fn" + k for k in ("Paper", "PaperOld", "Card", "Cork", "Black", "Rubber"))
CLEAR, GREEN, AMBER, LEAF, SHADOW = ("MAT_Fn" + k for k in ("GlassClear", "GlassGreen", "GlassAmber", "Leaf", "Shadow"))


def printed(key, fn, nu=1, nv=1):
    """Làmina impresa (es veu per les dues cares): `fn(u, v)` dona el punt, amb
    v = 0 a baix."""
    x, y, w, h = PRINTS[key]
    inset = 1.5
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    rows = [[bm.verts.new(fn(i / nu, j / nv)) for i in range(nu + 1)] for j in range(nv + 1)]
    for j in range(nv):
        for i in range(nu):
            face = bm.faces.new((rows[j][i], rows[j][i + 1], rows[j + 1][i + 1], rows[j + 1][i]))
            for loop, (a, b) in zip(face.loops, ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))):
                loop[uv].uv = ((x + inset + (w - 2 * inset) * a / nu) / SHEET[0], 1.0 - (y + h - inset - (h - 2 * inset) * b / nv) / SHEET[1])
    obj = new_object(bm, "Impres", PRINT)
    L._shade(obj, 60.0)
    F.add(obj)
    return obj


def wrap(key, r, z0, z1, span, a=0.0, segs=14, gap=0.0005):
    """Etiqueta enganxada a un cilindre dret, centrada a -Y."""
    rr = r + gap
    return printed(key, lambda u, v: (rr * sin(a + span * (u - 0.5)), -rr * cos(a + span * (u - 0.5)), z0 + (z1 - z0) * v), segs, 1)


def panel(key, w, h, loc=(0, 0, 0), rot=(0, 0, 0)):
    """Etiqueta plana mirant a -Y."""
    with group(loc, rot):
        printed(key, lambda u, v: (w * (u - 0.5), 0.0, h * (v - 0.5)))


def flat(key, w, d, loc=(0, 0, 0), rot=0.0):
    """Etiqueta plana mirant amunt."""
    with group(loc, (0, 0, rot)):
        printed(key, lambda u, v: (w * (u - 0.5), d * (v - 0.5), 0.0))


def flask(prof, glass, wall=0.0022, liquid=None, level=0.0, segs=28):
    """Vidre tornejat amb el líquid a dins fins a `level`. `prof` va de la base al
    broc: [(radi, alçada)...]. Si el líquid també és un vidre (`MAT_FnGlass*`), el
    porta la mateixa paret de l'ampolla: dues capes transparents es blanquejarien."""
    low, high = [], []
    for (r0, z0), (r1, z1) in zip(prof, prof[1:]):
        low += [(r0, z0)] if z0 < level else []
        if z0 < level <= z1:
            r = r0 + (r1 - r0) * (level - z0) / max(1e-6, z1 - z0)
            low.append((r, level))
            high.append((r, level))
        high += [(r1, z1)] if z1 > level else []
    base, lip = [(0, 0.004), (prof[0][0] * 0.7, 0.002)], [(prof[-1][0] * 0.72, prof[-1][1])]
    if liquid and "Glass" in liquid:
        turn(base + low + [(0, level)], liquid, segs=segs, angle=50.0)
        turn(high + lip, glass, segs=segs, angle=50.0)
        return
    turn(base + prof + lip, glass, segs=segs, angle=50.0)
    if liquid:
        turn([(0, 0.008)] + [(max(0.001, r - wall), max(z, 0.008)) for r, z in low] + [(0, level)], liquid, segs=segs, angle=50.0)


# --- Begudes ----------------------------------------------------------------------

BORDEAUX = [(0.034, 0.0), (0.0375, 0.005), (0.0375, 0.186), (0.0365, 0.198), (0.031, 0.213), (0.021, 0.226), (0.0155, 0.238), (0.0145, 0.252), (0.0140, 0.288), (0.0160, 0.290), (0.0160, 0.300), (0.0140, 0.302)]
BURGUNDY = [(0.036, 0.0), (0.0405, 0.006), (0.0405, 0.135), (0.0385, 0.160), (0.031, 0.192), (0.022, 0.220), (0.0160, 0.246), (0.0145, 0.262), (0.0140, 0.288), (0.0160, 0.290), (0.0160, 0.300), (0.0140, 0.302)]


def _capsule(z0, z1, mat, r=0.0166):
    turn([(r * 0.93, z0), (r, z0 + 0.002), (r * 0.98, z1 - 0.014), (r * 1.08, z1 - 0.012), (r * 1.08, z1 - 0.001), (r * 0.95, z1 + 0.001), (0, z1 + 0.001)], mat, segs=24, angle=35.0)


def wine_red():
    flask(BORDEAUX, GREEN, liquid="MAT_FnAubergine", level=0.225)
    _capsule(0.246, 0.303, "MAT_FnRed")
    wrap("red", 0.0375, 0.060, 0.128, 2.72)
    wrap("champagne", 0.0375, 0.150, 0.166, 2.0)


def wine_white():
    flask(BURGUNDY, CLEAR, liquid="MAT_FnGlassWine", level=0.226)
    _capsule(0.250, 0.303, "MAT_FnGilt")
    wrap("white", 0.0405, 0.048, 0.118, 2.6)


def beer():
    flask([(0.028, 0.0), (0.0305, 0.004), (0.0305, 0.120), (0.0285, 0.140), (0.019, 0.172), (0.0135, 0.192), (0.0125, 0.218), (0.0140, 0.220), (0.0140, 0.227), (0.0115, 0.229)], AMBER, liquid="MAT_FnSpirit", level=0.176)
    n = 21
    rim = [((0.0160 if k % 2 else 0.0148) * cos(pi * k / n), (0.0160 if k % 2 else 0.0148) * sin(pi * k / n)) for k in range(2 * n)]
    F.add(loft([[(x * s, y * s, z) for x, y in rim] for s, z in ((1.0, 0.2215), (0.96, 0.2275), (0.80, 0.2305))], "Xapa", "MAT_FnGilt"))
    wrap("beer", 0.0305, 0.030, 0.082, 3.4)


def champagne():
    flask([(0.041, 0.0), (0.0465, 0.006), (0.0465, 0.128), (0.0445, 0.156), (0.034, 0.194), (0.022, 0.232), (0.0165, 0.262), (0.0155, 0.284), (0.0180, 0.286), (0.0180, 0.296), (0.0150, 0.298)], GREEN, liquid="MAT_FnFluid", level=0.236)
    turn([(0.0230, 0.226), (0.0236, 0.228), (0.0176, 0.260), (0.0170, 0.283), (0.0198, 0.285), (0.0196, 0.298), (0.0182, 0.316), (0.0175, 0.327), (0.010, 0.332), (0, 0.332)], "MAT_FnGilt", segs=26, angle=40.0)
    for k in range(4):  # morrió de filferro
        a = tau * k / 4 + 0.4
        pipe([(0.0205 * cos(a), 0.0205 * sin(a), 0.288), (0.0200 * cos(a), 0.0200 * sin(a), 0.318), (0.011 * cos(a), 0.011 * sin(a), 0.3335)], 0.0008, STEEL, 0.004, 5, 2)
    ring(0.0206, 0.0009, (0, 0, 0.289), STEEL, a=22, b=5)
    wrap("champagne", 0.0465, 0.044, 0.116, 2.5)


def cognac():
    flask([(0.050, 0.0), (0.058, 0.006), (0.062, 0.030), (0.060, 0.062), (0.050, 0.094), (0.032, 0.118), (0.0185, 0.134), (0.0155, 0.150), (0.0150, 0.178), (0.0178, 0.180), (0.0178, 0.190), (0.0145, 0.192)], CLEAR, liquid="MAT_FnGlassSpirit", level=0.098)
    turn([(0, 0.176), (0.0125, 0.178), (0.0130, 0.192), (0.0195, 0.193), (0.0205, 0.200), (0.0195, 0.214), (0.012, 0.220), (0, 0.221)], CORK, segs=20)
    ring(0.0175, 0.0028, (0, 0, 0.150), "MAT_FnGilt", a=22, b=6)
    wrap("cognac", 0.0612, 0.018, 0.068, 0.95, segs=12, gap=0.0016)
    ball(0.010, (0, -0.0345, 0.116), "MAT_FnRed", (1, 0.35, 1), 12)


def _square(z, w, d, r):
    """Secció rectangular de cantells arrodonits."""
    out = []
    for cx, cy, a0 in ((w - r, d - r, 0), (r - w, d - r, pi / 2), (r - w, r - d, pi), (w - r, r - d, 1.5 * pi)):
        out += [(cx + r * cos(a0 + pi / 2 * k / 4), cy + r * sin(a0 + pi / 2 * k / 4), z) for k in range(5)]
    return out


def whisky():
    secs = [(0.0, 0.040, 0.030, 0.010), (0.004, 0.043, 0.033, 0.011), (0.112, 0.043, 0.033, 0.011), (0.142, 0.043, 0.033, 0.011), (0.156, 0.039, 0.030, 0.012), (0.168, 0.027, 0.022, 0.014), (0.176, 0.0165, 0.0165, 0.0160)]
    for part, mat in ((secs[:3], "MAT_FnGlassSpirit"), (secs[2:], CLEAR)):
        o = loft([_square(*q) for q in part], "Ampolla", mat)
        L._shade(o, 40.0)
        F.add(o)
    turn([(0.0160, 0.174), (0.0150, 0.180), (0.0145, 0.200), (0, 0.200)], CLEAR, segs=20)
    turn([(0, 0.196), (0.0185, 0.196), (0.0190, 0.199), (0.0190, 0.226), (0.0175, 0.229), (0, 0.229)], BLACK, segs=26, angle=30.0)
    for k in range(20):
        a = tau * k / 20
        box((0.0016, 0.0016, 0.022), (0.0190 * cos(a), 0.0190 * sin(a), 0.2115), BLACK, 0.0, (0, 0, a))
    panel("whisky", 0.066, 0.078, (0, -0.0336, 0.076))


def vodka():
    flask([(0.0345, 0.0), (0.0375, 0.004), (0.0375, 0.198), (0.0360, 0.208), (0.0270, 0.220), (0.0165, 0.228), (0.0145, 0.240), (0.0142, 0.262), (0.0135, 0.264)], CLEAR, liquid="MAT_FnGlassWater", level=0.170)
    turn([(0, 0.250), (0.0165, 0.250), (0.0170, 0.253), (0.0170, 0.283), (0.0155, 0.286), (0, 0.286)], CHROME, segs=26, angle=30.0)
    wrap("vodka", 0.0375, 0.052, 0.128, 2.1)


def empty_bottle():
    """Ampolla tombada, sense tap i amb l'etiqueta mig arrencada."""
    with group((-0.15, 0, 0.0375), Y90):
        with group((0, 0, 0), (0, 0, 0.5)):
            turn([(0, 0.010), (0.022, 0.005)] + BORDEAUX + [(0.0115, 0.300), (0.0115, 0.240), (0.028, 0.212), (0.0345, 0.186), (0.0345, 0.012), (0, 0.018)], GREEN, segs=28, angle=50.0)
            wrap("red", 0.0375, 0.060, 0.128, 1.5, -0.9)
            wrap("note", 0.0375, 0.070, 0.118, 0.5, 0.35)
    turn([(0, 0.0004), (0.030, 0.0004), (0.026, 0.0016), (0, 0.0018)], "MAT_FnStain", (0.186, 0.010, 0), segs=16)


def milk():
    """Lletera d'alumini d'un litre amb la tapa i la nansa."""
    turn([(0, 0), (0.050, 0), (0.054, 0.004), (0.054, 0.120), (0.052, 0.134), (0.038, 0.152), (0.036, 0.160), (0.036, 0.178), (0.040, 0.181), (0.040, 0.184), (0, 0.184)], ZINC, segs=32, angle=35.0)
    turn([(0, 0.196), (0.030, 0.195), (0.043, 0.189), (0.044, 0.180), (0.0425, 0.180), (0.042, 0.184), (0, 0.184)], ZINC, segs=30, angle=40.0)
    turn([(0, 0.195), (0.005, 0.195), (0.004, 0.203), (0.008, 0.207), (0.006, 0.214), (0, 0.215)], ZINC, segs=14)
    for z in (0.016, 0.108):
        ring(0.0542, 0.0016, (0, 0, z), ZINC, a=32, b=6)
    for s in (-1, 1):
        cyl(0.007, 0.008, (s * 0.040, 0, 0.166), STEEL, Y90, 10)
    pipe([(-0.044, 0, 0.166), (-0.056, 0, 0.20), (-0.030, 0, 0.262), (0.030, 0, 0.262), (0.056, 0, 0.20), (0.044, 0, 0.166)], 0.0022, STEEL, 0.03, 7)
    cyl(0.0065, 0.056, (0, 0, 0.262), "MAT_FnPine", Y90, 12)
    turn([(0.044, 0.0009), (0.012, 0.0009), (0.012, 0.0020), (0.043, 0.0022)], "MAT_FnPorcelain", (0.050, -0.038, 0), segs=18)


# --- Menjar -----------------------------------------------------------------------

def _plate(r=0.115, mat="MAT_FnPorcelain"):
    turn([(0, 0.004), (r * 0.50, 0.004), (r * 0.54, 0.0), (r * 0.60, 0.0), (r * 0.62, 0.005), (r * 0.97, 0.0185), (r, 0.0205), (r * 0.985, 0.0225), (r * 0.70, 0.0125), (r * 0.60, 0.0085), (0, 0.0080)], mat, segs=44, angle=50.0)


def caviar():
    rng = random.Random(3)
    turn([(0, 0), (0.044, 0), (0.046, 0.002), (0.046, 0.024), (0.0475, 0.025), (0.0475, 0.028), (0.0445, 0.028), (0.0440, 0.018), (0, 0.018)], "MAT_FnBookBlue", segs=36, angle=30.0)
    ring(0.0465, 0.0011, (0, 0, 0.0275), BRASS, a=36, b=6)
    for i in range(150):
        r, a = 0.0425 * rng.random() ** 0.5, rng.uniform(0, tau)
        ball(0.0026, (r * cos(a), r * sin(a), 0.0195 + 0.006 * (1 - (r / 0.043) ** 2) + rng.uniform(-0.0008, 0.0008)), "MAT_FnLacquer", segs=6)
    with group((0.026, 0.050, 0.0235), (0.92, 0, -0.35)):  # tapa recolzada
        turn([(0, -0.0015), (0.049, -0.0015), (0.049, 0.007), (0.0475, 0.007), (0.0475, 0.0), (0, 0.0)], BRASS, segs=36, angle=30.0)
    with group((0.026, 0.050, 0.0235), (0.92, 0, -0.35)):
        printed("caviar", lambda u, v: (0.0475 * (2 * u - 1) * (1 - 0.5 * (2 * v - 1) ** 2) ** 0.5, 0.0475 * (2 * v - 1) * (1 - 0.5 * (2 * u - 1) ** 2) ** 0.5, 0.0009), 10, 10)
    with group((-0.078, -0.020, 0.0035), (0, 0, 1.2)):  # cullereta de nacre
        turn([(0, -0.002), (0.011, 0.0), (0.013, 0.0035), (0.0115, 0.0035), (0, 0.001)], "MAT_FnPorcelain", segs=18)
        pipe([(0.010, 0, 0.0025), (0.045, 0, 0.0045), (0.085, 0, 0.0025)], 0.0021, "MAT_FnPorcelain", 0.02, 7)


def _steak(l, w, h, seed):
    """Filet amb la vora de greix i la superfície fibrada."""
    rng = random.Random(seed)
    n = 26
    out = [(cos(tau * k / n) * l * (1 + 0.10 * sin(tau * k / n * 2 + seed) + rng.uniform(-0.02, 0.02)), sin(tau * k / n) * w * (1 + 0.14 * cos(tau * k / n * 3 + seed))) for k in range(n)]
    rings = [[(x * s, y * s, z + 0.0015 * noise.noise(Vector((x * 60, y * 60, seed)))) for x, y in out] for s, z in ((0.93, 0.0), (1.0, h * 0.3), (0.99, h * 0.75), (0.92, h), (0.55, h * 1.08), (0.10, h * 1.10))]
    o = loft(rings, "Filet", "MAT_FnMeat")
    L._shade(o, 60.0)
    F.add(o)
    a0 = n // 8
    pts = [(out[k % n][0] * 0.99, out[k % n][1] * 0.99, h * 0.52) for k in range(a0, a0 + n // 2)]
    pipe(pts, h * 0.40, "MAT_FnGesso", 0, 8, 1)
    for k in range(3):
        y = w * (-0.4 + 0.4 * k)
        pipe([(-l * 0.5, y, h * 1.04), (0, y + 0.004 * (k - 1), h * 1.10), (l * 0.45, y - 0.003, h * 1.04)], 0.0008, "MAT_FnGesso", 0.02, 4, 2, 0.0003)


def steaks():
    """Filets sobre paper de carnisser, amb romaní i cordill."""
    rng = random.Random(5)
    sheet(lambda u, v: ((u - 0.5) * 0.30 + 0.006 * sin(v * 9), (v - 0.5) * 0.23 + 0.005 * sin(u * 11), 0.0028 + 0.010 * abs(u - 0.5) ** 2 * 4 + 0.004 * abs(sin(u * 8 + v * 5)) * abs(v - 0.5) * 2), 18, 14, 0.0008, OLD)
    for i, (x, y, a) in enumerate(((-0.045, 0.012, 0.3), (0.048, -0.012, -0.25), (0.000, 0.004, 1.3))):
        with group((x, y, 0.0055 + 0.016 * (i == 2)), (0.05 * (i == 2), 0, a)):
            _steak(0.066 - 0.006 * i, 0.042, 0.016, i + 2)
    with group((0.075, 0.066, 0.012), (0, 0, 0.5)):
        pipe([(-0.05, 0, 0), (0, 0.004, 0.004), (0.05, 0, 0)], 0.0013, "MAT_FnBark", 0.02, 5)
        for i in range(22):
            x, s = -0.045 + 0.0043 * i, (-1) ** i
            bar((x, 0, 0.002), (x + 0.006, s * 0.013, 0.004 + rng.uniform(0, 0.004)), 0.0018, 0.0008, LEAF, 0.0)


def chocolates():
    """Capsa de bombons oberta amb les càpsules de paper."""
    w, d, h = 0.20, 0.13, 0.026
    box((w, d, 0.003), (0, 0, 0.0015), "MAT_FnBookRed", 0.0)
    for s in (-1, 1):
        box((0.003, d, h), (s * (w - 0.003) / 2, 0, h / 2 + 0.0004), "MAT_FnBookRed", 0.0008)
        box((w - 0.006, 0.003, h), (0, s * (d - 0.003) / 2, h / 2 + 0.0004), "MAT_FnBookRed", 0.0008)
    box((w - 0.007, d - 0.007, 0.002), (0, 0, 0.006), OLD, 0.0)
    for i in range(5):
        for j in range(3):
            x, y = -0.074 + 0.037 * i, -0.039 + 0.039 * j
            n = 20
            F.add(loft([[(x + r * (1 + 0.06 * (k % 2)) * cos(tau * k / n), y + r * (1 + 0.06 * (k % 2)) * sin(tau * k / n), z) for k in range(n)] for r, z in ((0.0115, 0.0072), (0.0165, 0.020), (0.0157, 0.0198), (0.0108, 0.0082))], "Capsula", "MAT_FnGilt" if (i + j) % 3 == 0 else "MAT_FnWalnut"))
            k = (i * 2 + j) % 4
            if (i, j) == (3, 0):
                continue
            if k == 0:
                ball(0.0125, (x, y, 0.0175), "MAT_FnChoc", (1, 1, 0.82), 14)
                pipe([(x - 0.008, y - 0.004, 0.026), (x - 0.002, y + 0.004, 0.0282), (x + 0.003, y - 0.004, 0.0282), (x + 0.008, y + 0.004, 0.026)], 0.0011, "MAT_FnGesso", 0.004, 5)
            elif k == 1:
                box((0.021, 0.021, 0.016), (x, y, 0.0165), "MAT_FnChoc", 0.003, (0, 0, 0.3), 3)
                ball(0.0042, (x, y, 0.0258), "MAT_FnOak", (1.3, 1, 0.9), 8)
            elif k == 2:
                turn([(0, 0.008), (0.0115, 0.009), (0.0125, 0.018), (0.009, 0.022), (0.006, 0.025), (0, 0.029)], "MAT_FnChoc", (x, y, 0), segs=16)
            else:
                turn([(0, 0.008), (0.0112, 0.009), (0.0125, 0.021), (0.0108, 0.0235), (0, 0.0225)], "MAT_FnWalnut", (x, y, 0), segs=18)
    with group((0, d / 2 + 0.002, 0.024), (1.95, 0, 0)):  # tapa oberta
        box((w + 0.006, d + 0.006, 0.003), (0, d / 2, 0), "MAT_FnBookRed", 0.001)
        for s in (-1, 1):
            box((0.003, d + 0.004, 0.016), (s * (w + 0.003) / 2, d / 2, 0.0092), "MAT_FnBookRed", 0.0006)
        box((w, 0.003, 0.016), (0, d + 0.001, 0.0092), "MAT_FnBookRed", 0.0006)
        with group((0, d / 2, 0.0019)):
            printed("chocolate", lambda u, v: ((w - 0.004) * (u - 0.5), (d - 0.004) * (v - 0.5), 0.0))
    pipe([(-0.09, -0.085, 0.002), (-0.03, -0.098, 0.004), (0.02, -0.082, 0.002), (0.08, -0.096, 0.003), (0.12, -0.075, 0.002)], 0.0022, "MAT_FnFeltRed", 0.04, 5)


def eggs():
    """Mitja dotzena en una ouera de cartró."""
    n = 12
    for i in range(3):
        for j in range(2):
            x, y = -0.050 + 0.050 * i, -0.025 + 0.050 * j
            turn([(0, 0.0), (0.013, 0.0), (0.017, 0.004), (0.0235, 0.026), (0.0215, 0.026), (0.015, 0.006), (0, 0.004)], CARD, (x, y, 0), segs=16, angle=60.0)
            if (i, j) != (2, 0):
                turn([(0.0215 * sin(pi * k / n) * (1 - 0.10 * cos(pi * k / n)), 0.029 - 0.029 * cos(pi * k / n)) for k in range(n + 1)], "MAT_FnEgg" if (i + j) % 3 else "MAT_FnPorcelain", (x, y, 0.0045), (0.06 * (j - 0.5), 0.05 * (i - 1), 0), 20, 80.0)
    for x in (-0.025, 0.025):
        turn([(0, 0.034), (0.004, 0.033), (0.011, 0.024), (0.009, 0.024), (0, 0.030)], CARD, (x, 0, 0), segs=10)
    for s in (-1, 1):
        box((0.158, 0.007, 0.0034), (0, s * 0.0505, 0.0246), CARD, 0.001)
        box((0.007, 0.101, 0.0034), (s * 0.0765, 0, 0.0244), CARD, 0.001)
    with group((0, 0.0545, 0.0262), (1.95, 0, 0)):  # tapa oberta
        o = loft([[(sx * w, 0.052 + sy * d, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for w, d, z in ((0.079, 0.052, 0.0), (0.070, 0.043, 0.030), (0.068, 0.041, 0.028), (0.076, 0.049, 0.001))], "Tapa", CARD)
        F.add(o)
    for k in range(14):  # brins de palla
        a = 0.9 * k
        bar((0.050 + 0.018 * cos(a), -0.025 + 0.018 * sin(a), 0.012), (0.050 - 0.016 * cos(a + 0.6), -0.025 - 0.016 * sin(a + 0.6), 0.020), 0.0012, 0.0008, "MAT_FnRush", 0.0)


def _sector(r, z0, z1, a0, a1, mat, n=28, bulge=0.006):
    prof = [(r - 0.006, z0), (r, z0 + 0.008), (r + bulge, (z0 + z1) / 2), (r, z1 - 0.008), (r - 0.006, z1)]
    secs = [[(0.001 * cos(a), 0.001 * sin(a), z0)] + [(q * cos(a), q * sin(a), z) for q, z in prof] + [(0.001 * cos(a), 0.001 * sin(a), z1)] for a in [a0 + (a1 - a0) * k / n for k in range(n + 1)]]
    o = loft(secs, "Formatge", mat)
    L._shade(o, 40.0)
    F.add(o)


def cheese():
    """Formatge curat d'escorça fosca, amb una falca tallada al davant."""
    a0, a1 = -pi / 2 + 0.36, 1.5 * pi - 0.36
    _sector(0.088, 0.006, 0.074, a0, a1, "MAT_FnRind")
    cuts = [(a0, 1), (a1, -1)]
    for a, s in cuts:  # cares del tall, una mica sortides de l'escorça
        with group((0, 0, 0), (0, 0, a)):
            box((0.079, 0.0016, 0.060), (0.043, -s * 0.0007, 0.040), "MAT_FnCheese", 0.0006)
            for k in range(5):
                ball(0.0028 + 0.0008 * (k % 3), (0.018 + 0.014 * k, -s * 0.0016, 0.026 + 0.011 * ((k * 3) % 4)), "MAT_FnOak", (1.2, 0.18, 0.8), 8)
    with group((0.012, -0.115, 0.0), (0, 0, 0.5)):
        with group((0, 0.040, 0)):
            _sector(0.086, 0.006, 0.072, -pi / 2 - 0.30, -pi / 2 + 0.30, "MAT_FnRind", 8)
            for s in (-1, 1):
                with group((0, 0, 0), (0, 0, -pi / 2 + s * 0.30)):
                    box((0.077, 0.0016, 0.058), (0.042, s * 0.0007, 0.039), "MAT_FnCheese", 0.0006)
    box((0.31, 0.27, 0.006), (0.0, -0.025, 0.003), "MAT_FnPine", 0.003)


def vegetables():
    """Manat de pastanagues, tomàquets, cebes i una col sobre un drap de sac."""
    rng = random.Random(12)
    sheet(lambda u, v: ((u - 0.5) * 0.40 + 0.010 * sin(v * 8), (v - 0.5) * 0.30 + 0.010 * sin(u * 9), 0.003 + 0.005 * abs(sin(u * 9 + v * 6))), 18, 14, 0.0015, "MAT_FnCoir")
    c = Vector((0.095, 0.045, 0.070))  # col: cabdell llis i fulles grans que s'obren
    for i in range(9):
        a, inner = 2.4 * i, i < 4
        def leaf(u, v, a=a, inner=inner):
            w = a + (u - 0.5) * (2.5 if inner else 1.9) * (1 - 0.25 * abs(2 * v - 1))
            ph = -1.15 + (2.55 if inner else 1.55) * v
            r = (0.060 if inner else 0.066) + (0.0 if inner else 0.026 * v ** 3) + (0.0015 + 0.005 * v * (not inner)) * sin(u * 19 + a) * v
            r += 0.0016 * abs(sin((u - 0.5) * 9 * (1.2 - v)))  # nervis
            return (c.x + r * cos(ph) * cos(w), c.y + r * cos(ph) * sin(w), max(0.006, c.z + r * 0.95 * sin(ph)))
        sheet(leaf, 14, 8, 0.0014, "MAT_FnCabbage")
    for k in range(5):  # pastanagues lligades
        y = -0.085 + 0.024 * k
        l = rng.uniform(0.135, 0.165)
        with group((0.015, y, 0.022 + 0.014 * (k % 2)), (0, 0, pi + 0.10 * (k - 2))):
            prof = [(0, 0)] + [(0.0145 * (1 - (q / 8) ** 1.6) + 0.0014 + 0.0006 * (q % 2), l * q / 8) for q in range(9)] + [(0, l + 0.018)]
            turn(prof, "MAT_FnCarrot", (0, 0, 0), Y90, 14, 70.0)
            for j in range(5):
                a = tau * j / 5 + k
                e = (-0.085 - 0.02 * rng.random(), 0.026 * cos(a), 0.010 + 0.018 * sin(a))
                pipe([(0.003, 0, 0), (-0.04, 0.010 * cos(a), 0.008 * sin(a)), e], 0.0016, LEAF, 0.02, 5, 2, 0.0007)
                for m in range(3):
                    q = 0.55 + 0.2 * m
                    ball(0.0085, (e[0] * q, e[1] * q, e[2] * q), LEAF, (1.6, 0.8, 0.25), 6)
    for x, y, r in ((-0.150, 0.060, 0.036), (-0.082, 0.082, 0.033), (-0.108, 0.030, 0.034)):
        z = 0.006 + r * 0.80
        n = 40
        o = loft([[(x + r * s * (1 + 0.045 * cos(5 * tau * k / n)) * cos(tau * k / n), y + r * s * (1 + 0.045 * cos(5 * tau * k / n)) * sin(tau * k / n), z + r * 0.80 * h) for k in range(n)] for s, h in ((0.25, -1.0), (0.72, -0.80), (0.97, -0.30), (0.98, 0.18), (0.78, 0.66), (0.42, 0.90), (0.14, 0.84))], "Tomaquet", "MAT_FnTomato")
        L._shade(o, 80.0)
        F.add(o)
        for j in range(5):
            a = tau * j / 5 + x * 30
            bar((x, y, z + r * 0.70), (x + 0.017 * cos(a), y + 0.017 * sin(a), z + r * 0.80), 0.0045, 0.001, LEAF, 0.0)
        cyl(0.002, 0.014, (x, y, z + r * 0.80), LEAF, (0.2, 0.1, 0), 6)
    for x, y in ((0.012, 0.098), (0.030, 0.040)):
        turn([(0, 0), (0.012, 0.001), (0.030, 0.015), (0.035, 0.030), (0.028, 0.046), (0.012, 0.056), (0.005, 0.066), (0.0035, 0.080), (0, 0.081)], "MAT_FnOnion", (x, y, 0.006), (0.1, 0.12, x * 40), 22, 80.0, 2)


def ration():
    """Ració: llauna gran, paquet de galetes i cullera, lligats amb corda."""
    turn([(0, 0), (0.048, 0), (0.050, 0.003), (0.0485, 0.006), (0.0485, 0.068), (0.050, 0.071), (0.0475, 0.073), (0.046, 0.069), (0, 0.069)], ZINC, segs=36, angle=30.0)
    for r in (0.018, 0.034):
        ring(r, 0.0009, (0, 0, 0.0692), ZINC, a=30, b=5)
    wrap("ration", 0.0485, 0.012, 0.062, 5.6, segs=30)
    with group((0.004, 0.082, 0.0), (0, 0, 0.10)):
        cushion((0.135, 0.058, 0.040), (0, 0, 0.020), OLD, 0.06, r=0.006, wrinkle=0.0022, n=10, seed=6)
        for s in (-1, 1):
            box((0.004, 0.040, 0.024), (s * 0.0675, 0, 0.020), "MAT_FnTape", 0.0008)
        for x in (-0.035, 0.035):
            for z in (0.0005, 0.0415):
                box((0.0035, 0.062, 0.0025), (x, 0, z + 0.0012), "MAT_FnCoir", 0.0)
            for s in (-1, 1):
                box((0.0035, 0.0025, 0.042), (x, s * 0.0305, 0.0215), "MAT_FnCoir", 0.0)
        ball(0.0048, (-0.035, 0, 0.0445), "MAT_FnCoir", (1.4, 1, 0.8), 8)
    with group((0.086, 0.0, 0.004), (0, 0, 1.75)):  # cullera
        sheet(lambda u, v: (0.024 * (2 * u - 1), 0.017 * (2 * v - 1) * (1 - (2 * u - 1) ** 2) ** 0.5, 0.0042 * ((2 * u - 1) ** 2 + (2 * v - 1) ** 2 * (1 - (2 * u - 1) ** 2)) - 0.002), 10, 6, 0.0010, STEEL)
        sheet(lambda u, v: (0.022 + 0.105 * u, (0.0030 + 0.0035 * u) * (2 * v - 1), 0.0022 + 0.006 * sin(u * pi)), 8, 2, 0.0012, STEEL)


def remedy():
    """Remei cassolà: pot de vidre amb herbes, tapat amb drap i cordill."""
    rng = random.Random(9)
    flask([(0.034, 0.0), (0.040, 0.003), (0.042, 0.010), (0.042, 0.078), (0.038, 0.090), (0.032, 0.096), (0.032, 0.108)], CLEAR, liquid="MAT_FnGlassSpirit", level=0.066)
    for i in range(14):
        a, r = rng.uniform(0, tau), rng.uniform(0.012, 0.036)
        bar((r * cos(a), r * sin(a), 0.058), (r * cos(a + 0.7), r * sin(a + 0.7), 0.066 + rng.uniform(0, 0.018)), 0.004, 0.0012, LEAF if i % 3 else "MAT_FnLeafDry", 0.0)
    n = 36
    def skirt(u, v):
        a = tau * u
        if v < 0.45:
            r, z = 0.0335 * v / 0.45, 0.1125 - 0.0015 * (v / 0.45) ** 2
        else:
            t = (v - 0.45) / 0.55
            r, z = 0.0335 + 0.018 * t * (1 + 0.35 * sin(a * 9)) - 0.002 * sin(pi * min(1, t * 2.4)), 0.110 - 0.030 * t + 0.002 * sin(a * 5)
        return (r * cos(a), r * sin(a), z)
    sheet(skirt, n, 9, 0.0010, "MAT_FnCheck")
    for z in (0.099, 0.1015):
        ring(0.0355, 0.0013, (0, 0, z), "MAT_FnCoir", a=26, b=5)
    for s in (-1, 1):
        pipe([(0, -0.0365, 0.100), (s * 0.012, -0.043, 0.104), (s * 0.017, -0.042, 0.094), (s * 0.010, -0.045, 0.078)], 0.0012, "MAT_FnCoir", 0.01, 5)
    printed("note", lambda u, v: (0.0426 * sin(1.1 * (u - 0.5)), -0.0426 * cos(1.1 * (u - 0.5)), 0.026 + 0.030 * v), 8, 1)


ASSETS = {
    "PK_WineBottle": wine_red, "PK_WineWhite": wine_white, "PK_BeerBottle": beer, "PK_ChampagneBottle": champagne, "PK_Cognac": cognac,
    "PK_Whisky": whisky, "PK_Vodka": vodka, "PK_EmptyBottle": empty_bottle, "PK_MilkCan": milk, "PK_CaviarTin": caviar, "PK_MeatPlate": steaks,
    "PK_ChocolateBox": chocolates, "PK_Eggs": eggs, "PK_Cheese": cheese, "PK_Vegetables": vegetables, "PK_Ration": ration, "PK_HomeRemedy": remedy,
}
