"""Objectes personals, papers i jocs de sobretaula del kit de reserva."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector

from furn_home_small import frame
from furn_lib import ball, bar, book, box, cushion, cyl, group, pipe, ring, sheet, turn
from res_objectes_lib import catalogue, catmull, coil, decal, disc, hands, links, organic, poly, printed, rod, rope, rrect, sack, slab, tube

FAMILY = "objectes"
BRASS, STEEL, CHR, IRON, GOLD = "MAT_FnBrass", "MAT_FnSteel", "MAT_FnChrome", "MAT_FnIron", "MAT_RvGold"
BLK, BAK, LEA, SHEET, INK = "MAT_FnBlack", "MAT_FnBakelite", "MAT_FnLeather", "MAT_FnPaper", "MAT_FnInk"
UP = (pi / 2, 0, 0)


def alarm_clock():
    z = 0.066
    turn([(0, -0.024), (0.040, -0.024), (0.047, -0.019), (0.0495, -0.012), (0.0495, 0.014), (0.0525, 0.017), (0.0525, 0.022), (0.049, 0.025), (0.0455, 0.023), (0.0445, 0.018), (0, 0.018)],
         "MAT_RvPaintMint", (0, 0, z), UP, 36)
    ring(0.0490, 0.0026, (0, -0.0235, z), CHR, UP, 36, 8)
    with group((0, -0.0195, z), UP):
        disc(0.0452, "hores", (0, 0, 0))
        hands(0.043, 5.35, 0.9, 0.0012)
        cyl(0.0026, 0.005, (0, 0, 0.002), BRASS, segs=10)
    for s in (-1, 1):
        organic([(s * 0.026, 0, z - 0.040), (s * 0.034, 0, z - 0.054), (s * 0.039, 0, 0.0035)], [0.005, 0.0038, 0.0035], CHR, 10, 2)
        with group((s * 0.027, 0, z + 0.047), (0, s * 0.42, 0)):
            cyl(0.0028, 0.016, (0, 0, 0.003), CHR, segs=8)
            turn([(0.0215, 0.006), (0.0225, 0.0065), (0.0205, 0.0155), (0.0130, 0.0215), (0.004, 0.0238), (0, 0.024)], CHR, segs=22)
            turn([(0, 0.022), (0.004, 0.022), (0.004, 0.0255), (0.002, 0.0275), (0, 0.0277)], CHR, segs=10)
        rod((s * 0.018, 0.029, z - 0.012), (s * 0.018, 0.020, z - 0.012), 0.0022, BRASS)
        poly([(-0.008, -0.004), (-0.003, -0.002), (0.003, -0.002), (0.008, -0.004), (0.008, 0.004), (0.003, 0.002), (-0.003, 0.002), (-0.008, 0.004)], 0.002, BRASS, (s * 0.018, 0.029, z - 0.012), (pi / 2, 0, 0.5 * s))
    rod((0, 0, z + 0.045), (0, 0, z + 0.066), 0.0018, CHR)
    cyl(0.0055, 0.011, (0.001, 0, z + 0.068), CHR, (0, pi / 2, 0), 12, 0.001)
    tube(catmull([(-0.030, 0.004, z + 0.066), (-0.022, 0.004, z + 0.087), (0, 0.004, z + 0.093), (0.022, 0.004, z + 0.087), (0.030, 0.004, z + 0.066)], 4), 0.0021, CHR, 8)


def pocket_watch():
    turn([(0, 0), (0.020, 0.0005), (0.0245, 0.003), (0.0255, 0.0065), (0.0245, 0.0100), (0.0232, 0.0108), (0.0222, 0.0092), (0, 0.0092)], GOLD, segs=36)
    disc(0.0221, "romans", (0, 0, 0.0104))
    hands(0.021, 2.0, 5.1, 0.0110)
    cyl(0.0035, 0.007, (0, 0.0285, 0.006), GOLD, UP, 12)
    cyl(0.0046, 0.005, (0, 0.0335, 0.006), GOLD, UP, 14, 0.0008)
    ring(0.0068, 0.0011, (0, 0.0385, 0.007), GOLD, (0.25, 0, 0), 18, 6)
    # Tapa oberta, gravada, amb frontissa
    with group((-0.0262, 0, 0.0085), (0, 0.75, 0)):
        turn([(0, 0.0045), (0.012, 0.0040), (0.022, 0.0022), (0.0252, 0), (0.0246, -0.0008), (0.020, 0.0012), (0, 0.0030)], GOLD, (-0.0255, 0, 0), segs=36)
        for a in range(8):
            t = tau * a / 8
            organic([(-0.0255 + 0.004 * cos(t), 0.004 * sin(t), 0.0044), (-0.0255 + 0.010 * cos(t + 0.3), 0.010 * sin(t + 0.3), 0.0043), (-0.0255 + 0.015 * cos(t), 0.015 * sin(t), 0.0036)], [0.0005, 0.0011, 0.0004], GOLD, 5, 2)
    cyl(0.0016, 0.010, (-0.0258, 0, 0.0085), GOLD, UP, 8)
    links([(0.004, 0.045, 0.005), (0.018, 0.058, 0.003), (0.045, 0.050, 0.003), (0.052, 0.022, 0.003), (0.040, -0.005, 0.003), (0.052, -0.030, 0.003), (0.030, -0.045, 0.003)], GOLD, 0.0036, 0.0008, a=8)
    rod((0.022, -0.042, 0.0022), (0.036, -0.050, 0.0022), 0.0014, GOLD, 8)


def glasses():
    """Ulleres rodones obertes sobre un drap doblegat."""
    cushion((0.150, 0.085, 0.006), (0.0, 0.035, 0.0035), "MAT_FnFeltGreen", 0.0, r=0.004, wrinkle=0.0015, n=12, rot=(0, 0, 0.12))
    cushion((0.110, 0.070, 0.005), (0.012, 0.040, 0.0085), "MAT_FnFeltGreen", 0.0, r=0.004, wrinkle=0.0015, n=10, rot=(0, 0, 0.03))
    with group((0, -0.004, 0.0065), (-0.055, 0, -0.06)):
        for s in (-1, 1):
            ring(0.0225, 0.0016, (s * 0.034, 0, 0.0245), BRASS, UP, 30, 7)
            turn([(0, -0.0006), (0.0222, -0.0004), (0.0222, 0.0006), (0, 0.0016)], "MAT_FnGlassClear", (s * 0.034, 0, 0.0245), UP, 24)
            box((0.006, 0.004, 0.005), (s * 0.0585, 0.0005, 0.031), BRASS, 0.001)
            pts = [(s * 0.060, 0.002, 0.031), (s * 0.062, 0.035, 0.029), (s * 0.063, 0.080, 0.026), (s * 0.062, 0.100, 0.022), (s * 0.060, 0.116, 0.012), (s * 0.058, 0.124, 0.003)]
            tube(catmull(pts, 3), 0.0013, BRASS, 7)
            organic(pts[3:], [0.0019, 0.0024, 0.0019], BAK, 8, 3)
            tube(catmull([(s * 0.0125, 0.001, 0.028), (s * 0.010, 0.008, 0.026), (s * 0.0095, 0.007, 0.018)], 3), 0.0007, BRASS, 5)
            ball(0.0034, (s * 0.0095, 0.007, 0.017), "MAT_RvIvory", (0.45, 0.8, 1.2), 10)
        tube(catmull([(-0.0125, 0, 0.029), (-0.006, 0, 0.0335), (0.006, 0, 0.0335), (0.0125, 0, 0.029)], 4), 0.0016, BRASS, 7)


def pipe_ashtray():
    n = 48
    prof = [(0.0, 0.004), (0.052, 0.0), (0.060, 0.004), (0.066, 0.026), (0.062, 0.030), (0.054, 0.027), (0.046, 0.011), (0.0, 0.009)]
    rows = []
    for r, z in prof:
        rows.append([(r * cos(tau * i / n), r * sin(tau * i / n), z - (0.009 if z > 0.025 and (i % 16) in (0, 1, 15) else 0)) for i in range(n)] if r else [(0.002 * cos(tau * i / n), 0.002 * sin(tau * i / n), z) for i in range(n)])
    from furn_lib import L, add, loft
    obj = loft(rows, "Cendrer", "MAT_RvGlassSmoke")
    L._shade(obj, 40)
    add(obj)
    sack([(0.0090, 0.044, 0.044), (0.0125, 0.040, 0.041), (0.0160, 0.020, 0.024), (0.0175, 0.004, 0.004)], "MAT_RvAsh", 18, lump=0.004, freq=90, steps=2)
    rng = random.Random(2)
    for a in (0.4, 1.5, 2.9):
        d = Vector((cos(a), sin(a), 0))
        p = d * 0.022 + Vector((0, 0, 0.0185))
        rod(p, p + d * 0.013 + Vector((0, 0, 0.003 * rng.random())), 0.0037, SHEET, 10)
        rod(p + d * 0.012 + Vector((0, 0, 0.001)), p + d * 0.021 + Vector((0, 0, 0.0035)), 0.0038, "MAT_FnCork", 10)
    # Pipa de bruc recolzada a la vora
    with group((0.020, -0.052, 0.0), (0, 0, -0.45)):
        with group((-0.010, 0.0, 0.028), (0.10, 0.42, 0)):
            turn([(0, -0.024), (0.009, -0.023), (0.0165, -0.014), (0.0185, 0.000), (0.0172, 0.016), (0.0150, 0.0215), (0.0120, 0.0215), (0.0110, 0.012), (0, 0.010)], "MAT_FnBurl", segs=24, smooth=2)
            turn([(0, 0.010), (0.0111, 0.0115), (0, 0.016)], "MAT_FnCoal", segs=14)
            organic([(0.008, 0, -0.014), (0.025, 0, -0.013), (0.050, 0, -0.003)], [0.0085, 0.0062, 0.0058], "MAT_FnBurl", 12, 3, (False, True))
            ring(0.0060, 0.0011, (0.050, 0, -0.003), BRASS, (0, pi / 2 - 0.3, 0), 16, 6)
            organic([(0.049, 0, -0.0033), (0.075, 0, 0.007), (0.105, 0, 0.019), (0.122, 0, 0.022)], [0.0055, 0.0045, (0.0052, 0.003), (0.0062, 0.0021)], BAK, 10, 3)
    for i in range(2):
        with group((-0.075, -0.045 + 0.012 * i, 0.0012), (0, 0, 0.3 + 0.35 * i)):
            box((0.040, 0.0022, 0.0022), (0, 0, 0), "MAT_FnPine", 0.0003)
            ball(0.0021, (0.020, 0, 0), "MAT_FnRed", (1.5, 1, 1), 8)


def lighter():
    with group((0, 0, 0), (0, 0, 0.15)):
        slab(0.036, 0.0125, 0.034, STEEL, r=0.004, e=0.0012)
        slab(0.030, 0.0098, 0.0355, BRASS, (0, 0, 0.003), r=0.003, e=0.0006)
        slab(0.018, 0.0092, 0.014, STEEL, (0.003, 0, 0.037), r=0.0045, e=0.0008)
        for i in range(3):
            for s in (-1, 1):
                cyl(0.0013, 0.0008, (-0.001 + 0.004 * i, s * 0.0047, 0.0452), INK, UP, 8)
        turn([(0, -0.0024), (0.0038, -0.0024), (0.0040, -0.001), (0.0036, 0), (0.0040, 0.001), (0.0038, 0.0024), (0, 0.0024)], IRON, (-0.0085, 0, 0.0445), UP, 18)
        rod((0.003, 0, 0.048), (0.004, 0.0005, 0.0545), 0.0012, "MAT_FnCoal", 7)
        with group((0.0185, 0, 0.0345), (0, 1.95, 0)):
            slab(0.036, 0.0125, 0.021, STEEL, (-0.018, 0, 0.0008), r=0.004, e=0.0012)
            slab(0.031, 0.0095, 0.002, INK, (-0.018, 0, -0.0001), r=0.003, e=0.0003)
        cyl(0.0014, 0.009, (0.0183, 0, 0.0343), STEEL, UP, 8)
        poly([(-0.007, -0.006), (0, -0.010), (0.007, -0.006), (0.004, 0.008), (0, 0.011), (-0.004, 0.008)], 0.0006, BRASS, (0, -0.0060, 0.018), UP)


def tobacco():
    """Paquet de tabac obert amb cigarrets sortits i dos de solts."""
    cushion((0.056, 0.086, 0.021), (0, 0, 0.0112), "MAT_FnPaperOld", 0.06, r=0.005, wrinkle=0.0008, n=8)
    printed(lambda u, v: Vector(((u - 0.5) * 0.050, (v - 0.5) * 0.078, 0.0226 + 0.0012 * (1 - (2 * u - 1) ** 2) * (1 - (2 * v - 1) ** 2))), "tabac", 4, 4)
    box((0.040, 0.012, 0.0165), (0.004, 0.041, 0.0113), "MAT_FnZinc", 0.002)
    for i in range(6):
        x, z = -0.010 + 0.0083 * (i % 4), 0.0075 + 0.0078 * (i // 4)
        ln = (0.054, 0.060, 0.050, 0.052, 0.066, 0.049)[i]
        rod((x, 0.030, z), (x, ln, z), 0.0038, SHEET, 10)
        cyl(0.0033, 0.001, (x, ln + 0.0002, z), "MAT_FnCork", UP, 10)
    for a, x, y in ((0.9, 0.052, -0.012), (1.25, 0.047, 0.018)):
        d = Vector((cos(a), sin(a), 0)) * 0.030
        c = Vector((x, y, 0.0040))
        rod(c - d, c + d, 0.0039, SHEET, 10)
        cyl(0.0034, 0.0012, c + d, "MAT_FnCork", (0, pi / 2, a), 10)


def letters():
    """Carta desplegada, sobre escrit i sobre lacrat."""
    def bent(u, v):
        return Vector(((u - 0.5) * 0.148, (v - 0.5) * 0.210, 0.0035 + 0.010 * abs(sin(1.5 * pi * v)) ** 1.5 + 0.004 * u * v))
    with group((-0.055, 0.02, 0), (0, 0, 0.16)):
        printed(bent, "carta", 4, 14)
        sheet(lambda u, v: bent(u, v) - Vector((0, 0, 0.0016)), 4, 14, 0.0006, SHEET)
    with group((0.075, 0.045, 0), (0, 0, -0.28)):
        slab(0.165, 0.110, 0.0035, "MAT_FnFolder", (0, 0, 0.0004), r=0.002, e=0.001, n=2)
        decal(0.160, 0.105, "sobre", (0, 0, 0.0052))
    with group((0.050, -0.058, 0.0062), (0.0, 0.0, 0.22)):
        slab(0.160, 0.105, 0.0032, "MAT_FnFolder", (0, 0, 0.0), (0, 0.012, 0), r=0.002, e=0.001, n=2)
        poly([(-0.079, 0.051), (-0.079, 0.046), (-0.006, -0.010), (0.006, -0.010), (0.079, 0.046), (0.079, 0.051)], 0.0011, "MAT_FnFolder", (0, 0, 0.0036), (0, 0.012, 0))
        n = 18
        rng = random.Random(4)
        poly([((0.0125 + rng.uniform(-0.0012, 0.0018)) * cos(tau * i / n), (0.0125 + rng.uniform(-0.0012, 0.0018)) * sin(tau * i / n)) for i in range(n)], 0.0057, "MAT_FnRed", (0, -0.006, 0.0015), e=0.0009)
        ring(0.0078, 0.0009, (0, -0.006, 0.0073), "MAT_FnRed", a=20, b=5)
        poly([(0.005 * (1 if i % 2 else 0.42) * cos(tau * i / 10), 0.005 * (1 if i % 2 else 0.42) * sin(tau * i / 10)) for i in range(10)], 0.0012, "MAT_FnRed", (0, -0.006, 0.0070))


def _page(s, w=0.128, h=0.020):
    """Corba d'una pàgina oberta: (distància al llom, alçada)."""
    return lambda t: (s * (0.001 + w * t), 0.006 + h * (1 - (1 - min(1, t * 2.6)) ** 2.4) * (1 - 0.62 * t ** 1.6))


def open_book():
    from furn_lib import L, add, loft
    box((0.292, 0.212, 0.0035), (0, 0, 0.0022), "MAT_FnBookRed", 0.0012)
    for s, cell in ((-1, "pag_e"), (1, "pag_d")):
        f = _page(s)
        top = [f(i / 14) for i in range(15)]
        pts = [(top[0][0], 0.0032)] + top + [(top[-1][0] + s * 0.003, 0.0032)]
        obj = loft([[(x, y, z) for x, z in pts] for y in (-0.100, 0.100)], "Pàgines", SHEET)
        L._shade(obj, 40)
        add(obj)
        printed(lambda u, v, g=f, k=s: Vector((g(u if k > 0 else 1 - u)[0], (v - 0.5) * 0.198, g(u if k > 0 else 1 - u)[1] + 0.0011)), cell, 14, 1)
    # Un full que s'aixeca i el punt de llibre
    sheet(lambda u, v: Vector((0.002 + 0.112 * sin(u * 1.35) * (0.96 + 0.04 * v), (v - 0.5) * 0.196, 0.0235 + 0.055 * u ** 1.7 * (0.75 + 0.25 * v) + 0.002)), 8, 3, 0.0005, SHEET)
    sheet(lambda u, v: Vector((-0.020 + 0.006 * u + 0.007 * sin(v * 5), 0.099 - 0.255 * v, (0.0290 if v < 0.75 else 0.0290 - 0.0265 * min(1, (v - 0.75) / 0.09)))), 1, 24, 0.0009, "MAT_FnVelvetRed")


def book_stack():
    """Pila torta de llibres vells, amb un d'obert de panxa a dalt."""
    z, rng = 0.0006, random.Random(9)
    for t, d, h, m, a in ((0.050, 0.19, 0.265, "MAT_FnBookTan", 0.05), (0.036, 0.17, 0.240, "MAT_FnBookGreen", -0.16), (0.028, 0.18, 0.250, "MAT_FnBookBlue", 0.12),
                          (0.042, 0.155, 0.215, "MAT_FnBookRed", -0.05), (0.022, 0.150, 0.205, "MAT_FnBookCream", 0.30), (0.033, 0.14, 0.200, "MAT_FnBookGreen", -0.22)):
        x, y = rng.uniform(-0.012, 0.012), rng.uniform(-0.012, 0.012)
        with group((x + h / 2 * cos(a), y + h / 2 * sin(a), z + t / 2), (0, -pi / 2, a)):
            book(t, d, h, m)
        z += t + 0.0008
    with group((0.0, -0.004, z), (0, 0, 0.35)):
        for s in (-1, 1):
            with group((0, 0, 0.052), (0, s * 0.62, 0)):
                box((0.105, 0.165, 0.0028), (s * 0.053, 0, 0), "MAT_FnBookTan", 0.0008)
                box((0.097, 0.157, 0.009), (s * 0.051, 0, -0.0062), SHEET, 0.001)
        tube([(0, -0.0826, 0.0515), (0, 0.0826, 0.0515)], 0.0042, "MAT_FnBookTan", 10)


def newspaper():
    """Diari plegat amb els fulls desiguals."""
    w, d = 0.30, 0.215

    def fold(k):
        h0, h1, r = 0.0014 + 0.0016 * k, 0.0205 - 0.0018 * k, 0.0095 - 0.0017 * k
        pts = [(d / 2 - 0.004 * ((k * 7) % 3), h0 + 0.001)] + [(q, h0 + 0.0004 * sin(q * 40 + k)) for q in (0.05, 0.0, -0.05)]
        pts += [(-d / 2 + 0.010 - r * sin(pi * i / 6) - 0.0006, (h0 + h1) / 2 - (h1 - h0) / 2 * cos(pi * i / 6)) for i in range(7)]
        return pts + [(-0.04, h1 + 0.0012), (0.02, h1 + 0.0022), (0.07, h1 + 0.001), (d / 2 - 0.003 * ((k * 5) % 4), h1 - 0.001)]
    for k in range(5):
        pts = fold(k)
        n = len(pts) - 1
        dx = 0.0022 * sin(k * 2.4)

        def fn(u, v, p=pts, m=n, q=dx):
            y, z = p[min(m, int(round(v * m)))]
            return Vector(((u - 0.5) * w + q, y, z + 0.0016 * sin(u * 7) * (z > 0.012)))
        sheet(fn, 6, n, 0.0007, SHEET)
    top = fold(0)[-5:]

    def face(u, v):
        t = v * 4
        i = min(3, int(t))
        (y0, z0), (y1, z1) = top[i], top[i + 1]
        f = t - i
        return Vector(((u - 0.5) * w * 0.99, y0 + (y1 - y0) * f, z0 + (z1 - z0) * f + 0.0014 + 0.0016 * sin(u * 7)))
    printed(face, "diari_dalt", 6, 4)


def folded_map():
    """Mapa mig desplegat, amb els plecs en acordió."""
    def fn(u, v):
        t = u * 4
        z = abs((t + 1) % 2 - 1)
        return Vector(((u - 0.5) * 0.46, (v - 0.5) * 0.33, 0.004 + 0.024 * z * (0.55 + 0.45 * u) + 0.012 * abs(v - 0.5) * (1 - z) + 0.014 * max(0, u + v - 1.6)))
    with group((0, 0, 0), (0, 0, -0.10)):
        printed(lambda u, v: fn(u, v) + Vector((0, 0, 0.0013)), "mapa", 16, 6)
        sheet(fn, 16, 6, 0.0005, SHEET)


def photo_album():
    box((0.415, 0.262, 0.005), (0, 0, 0.0030), "MAT_RvLeatherOxblood", 0.002)
    tube([(0, -0.129, 0.0065), (0, 0.129, 0.0065)], 0.0060, "MAT_RvLeatherOxblood", 12)
    for s in (-1, 1):
        for i in range(3):
            box((0.196 - 0.003 * i, 0.246 - 0.002 * i, 0.0028), (s * (0.1015 - 0.0012 * i), 0, 0.0070 + 0.0030 * i), "MAT_FnBlack" if i == 2 else "MAT_FnFolder", 0.0004, (0, 0, 0.002 * i))
        for y in (-0.08, 0.08):
            tube(catmull([(s * 0.012, y, 0.013), (s * 0.006, y, 0.0165), (0, y, 0.0170)], 3), 0.0013, "MAT_RvSilkGold", 6)
    zt = 0.0150
    for cell, x, y, w, h, a in (("foto_casa", -0.112, 0.058, 0.118, 0.086, 0.05), ("home", -0.150, -0.062, 0.066, 0.089, -0.04), ("dona", -0.066, -0.060, 0.066, 0.089, 0.03),
                                ("foto_grup", 0.105, 0.052, 0.146, 0.095, -0.03), ("foto_platja", 0.080, -0.064, 0.112, 0.081, 0.06)):
        decal(w, h, cell, (x, y, zt + (0.0004 if x > 0 else 0)), (0, 0, a))
        c, s_ = cos(a), sin(a)
        for sx in (-1, 1):
            for sy in (-1, 1):
                px, py = sx * w / 2, sy * h / 2
                poly([(sx * 0.002, sy * 0.002), (-sx * 0.011, sy * 0.002), (sx * 0.002, -sy * 0.011)][::1 if sx * sy < 0 else -1], 0.0009, "MAT_FnPaperOld", (x + px * c - py * s_, y + px * s_ + py * c, zt + 0.0009), (0, 0, a))
    # Una foto despresa
    decal(0.088, 0.064, "foto_casa", (0.172, -0.096, 0.0180), (0.05, 0.06, 0.6))
    box((0.0882, 0.0642, 0.0006), (0.172, -0.096, 0.0166), SHEET, 0, (0.05, 0.06, 0.6))


def photo_frame(cell, w, h, m, mat):
    def build():
        with group((0, 0, 0.003), (-0.24, 0, 0)):
            frame(w, h, m, 0.016, mat, h / 2, 0)
            box((w - 0.010, 0.005, h - 0.010), (0, 0.0015, h / 2), "MAT_FnFeltGreen", 0.001)
            box((w - 2 * m + 0.006, 0.002, h - 2 * m + 0.006), (0, -0.0022, h / 2), "MAT_FnPaperOld", 0)
            decal(w - 2 * m - 0.016, h - 2 * m - 0.016, cell, (0, -0.0052, h / 2), UP)
            for sx in (-1, 1):
                for sz in (0, 1):
                    ball(m * 0.45, (sx * (w / 2 - m * 0.5), -0.0125, m * 0.5 + sz * (h - m)), mat, (1, 0.6, 1), 10)
            with group((0, 0.004, h * 0.62), (0.52, 0, 0)):
                poly([(-0.012, 0), (0.012, 0), (0.022, -h * 0.625), (-0.022, -h * 0.625)], 0.0025, "MAT_FnFeltGreen", (0, 0.0025, 0), UP)
            cyl(0.0022, 0.030, (0, 0.0045, h * 0.62), BRASS, (0, pi / 2, 0), 8)
    return build


def jewel_box():
    w, d, h = 0.190, 0.125, 0.062
    slab(w, d, h * 0.30, "MAT_RvMahogany", (0, 0, 0.006), r=0.010, e=0.002)
    for s in (-1, 1):
        box((w - 0.004, 0.008, h), (0, s * (d / 2 - 0.006), 0.012 + h / 2), "MAT_RvMahogany", 0.002)
        box((0.008, d - 0.014, h - 0.001), (s * (w / 2 - 0.006), 0, 0.012 + h / 2), "MAT_RvMahogany", 0.002)
        for t in (-1, 1):
            turn([(0, 0), (0.006, 0.001), (0.009, 0.005), (0.007, 0.010), (0, 0.010)], BRASS, (s * (w / 2 - 0.014), t * (d / 2 - 0.014), 0), segs=12)
            for z in (0.020, 0.064):
                box((0.0155, 0.0155, 0.010), (s * (w / 2 - 0.0067), t * (d / 2 - 0.0067), z), BRASS, 0.002)
    cushion((w - 0.018, d - 0.018, 0.040), (0, 0, 0.036), "MAT_RvVelvetBlue", 0.25, r=0.012, wrinkle=0.0015, n=9)
    for i in range(5):
        organic([(-0.060, -0.040 + 0.012 * i, 0.0575), (-0.035, -0.040 + 0.012 * i, 0.0605), (-0.010, -0.040 + 0.012 * i, 0.0600)], [0.0045, 0.0055, 0.0045], "MAT_RvVelvetBlue", 8, 2)
    for i, (x, y) in enumerate(((-0.048, -0.034), (-0.030, -0.010), (-0.046, 0.002))):
        with group((x, y, 0.0690), (0, pi / 2, 0)):
            ring(0.0085, 0.0013, (0, 0, 0), GOLD if i != 1 else STEEL, a=18, b=6)
            poly([(0.0042 * cos(tau * k / 6), 0.0042 * sin(tau * k / 6)) for k in range(6)], 0.004, ("MAT_RvGlassRed", "MAT_FnGlassClear", "MAT_FnGlassGreen")[i], (-0.0115, 0, 0), (0, -pi / 2, 0), 0.0012)
    path = catmull([(0.012, 0.030, 0.067), (0.040, 0.036, 0.067), (0.062, 0.015, 0.067), (0.046, -0.010, 0.068), (0.030, -0.030, 0.069), (0.034, -0.0565, 0.0790), (0.036, -0.0690, 0.070), (0.036, -0.0695, 0.045), (0.034, -0.0720, 0.020), (0.040, -0.082, 0.0045), (0.062, -0.090, 0.0045), (0.084, -0.082, 0.0045)], 5)
    tube(path, 0.0007, SHEET, 4)
    acc = 0.0
    last = path[0]
    for q in path:
        acc += (q - last).length
        last = q
        if acc > 0.0066:
            acc = 0.0
            ball(0.0040, q, "MAT_RvIvory", segs=8)
    # Tapa amb mirall
    with group((0, d / 2 - 0.004, h + 0.014), (-1.85, 0, 0)):
        with group((0, -d / 2 + 0.004, 0)):
            slab(w, d, 0.020, "MAT_RvMahogany", (0, 0, 0.001), r=0.006, e=0.004)
            slab(w - 0.020, d - 0.020, 0.0022, "MAT_RvVelvetBlue", (0, 0, -0.0005), r=0.004, e=0.0005)
            slab(w - 0.040, d - 0.040, 0.0022, "MAT_FnMirror", (0, 0, -0.0022), r=0.010, e=0.0004)
            poly([(0.016 * cos(tau * i / 24) * (1 if i % 3 else 0.6), 0.016 * sin(tau * i / 24) * (1 if i % 3 else 0.6)) for i in range(24)], 0.0014, BRASS, (0, 0, 0.0205))
    for x in (-0.05, 0.05):
        cyl(0.0028, 0.022, (x, d / 2 + 0.0005, h + 0.013), BRASS, (0, pi / 2, 0), 10)
    poly(rrect(0.018, 0.022, 0.004), 0.002, BRASS, (0, -d / 2 + 0.0025, 0.056), UP, 0.0005)
    cyl(0.0017, 0.0010, (0, -d / 2 + 0.0002, 0.057), INK, UP, 8)


def _coin(x, y, z, r, mat, tilt=(0, 0, 0)):
    turn([(0, 0), (r * 0.97, 0), (r, 0.0004), (r, 0.0018), (r * 0.96, 0.0022), (r * 0.86, 0.0022), (r * 0.84, 0.0017), (0, 0.0019)], mat, (x, y, z), tilt, 18)


def money():
    """Bitllets lligats, bitllets solts i monedes."""
    rng = random.Random(3)
    with group((-0.035, 0.030, 0), (0, 0, 0.12)):
        for i in range(5):
            slab(0.150, 0.066, 0.0042, "MAT_FnPaperOld", (rng.uniform(-0.0015, 0.0015), rng.uniform(-0.0015, 0.0015), 0.0004 + 0.0044 * i), (0, 0, rng.uniform(-0.025, 0.025)), r=0.001, e=0.0006, n=1, k=1)
        decal(0.150, 0.066, "b100", (0, 0, 0.0238))
        box((0.026, 0.0685, 0.0245), (0.0, 0, 0.0131), "MAT_FnTape", 0.001)
    for i, (x, y, a, cell) in enumerate(((0.050, -0.045, -0.35, "b500"), (0.020, -0.050, 0.05, "b100"), (-0.030, -0.044, 0.35, "b500"))):
        printed(lambda u, v, p=x, q=y, t=a, k=i: Vector((p + (u - 0.5) * 0.146 * cos(t) - (v - 0.5) * 0.064 * sin(t), q + (u - 0.5) * 0.146 * sin(t) + (v - 0.5) * 0.064 * cos(t), 0.002 + 0.0050 * k + 0.005 * abs(u - 0.5) ** 1.5 + 0.0010 * sin(u * 9) ** 2)), cell, 10, 2)
    for x, y, n, r, m in ((0.075, 0.030, 7, 0.0125, BRASS), (0.098, 0.012, 4, 0.0145, STEEL), (0.070, 0.058, 3, 0.0110, "MAT_FnCopper")):
        for i in range(n):
            _coin(x + rng.uniform(-0.0012, 0.0012), y + rng.uniform(-0.0012, 0.0012), 0.0003 + 0.0023 * i, r, m)
    for x, y, r, m in ((0.110, -0.015, 0.0125, BRASS), (0.100, 0.048, 0.0110, "MAT_FnCopper")):
        _coin(x, y, 0.0003, r, m)
    _coin(0.1085, 0.0310, 0.0072, 0.0125, BRASS, (0.10, 0.62, 0))


def playing_cards():
    """Baralla amb un ventall de cartes i un as descobert."""
    rng = random.Random(6)
    with group((-0.075, 0.03, 0), (0, 0, 0.25)):
        for i in range(4):
            slab(0.062, 0.092, 0.0040, SHEET, (rng.uniform(-0.001, 0.001), rng.uniform(-0.001, 0.001), 0.0003 + 0.0041 * i), (0, 0, rng.uniform(-0.03, 0.03)), r=0.004, e=0.0003, n=2, k=1)
        decal(0.0605, 0.0905, "naip7", (0, 0, 0.0179), (0, 0, 0.02))
    for i, c in enumerate((3, 1, 5, 2, 6)):
        a = 0.62 - 0.30 * i
        with group((0.035, -0.045, 0.0012 + 0.0024 * i), (0, 0.004, a)):
            slab(0.0615, 0.0915, 0.0006, SHEET, (0, 0.062, -0.0004), r=0.004, e=0.0002, n=2, k=1)
            decal(0.0600, 0.0900, "naip%d" % c, (0, 0.062, 0.0009))
    for c, x, y, a in ((0, -0.060, -0.055, -0.5), (4, 0.120, 0.055, 1.1)):
        with group((x, y, 0.0004), (0.0, 0.0, a)):
            slab(0.0615, 0.0915, 0.0006, SHEET, r=0.004, e=0.0002, n=2, k=1)
            decal(0.0600, 0.0900, "naip%d" % c, (0, 0, 0.0018))


def chess():
    """Partida d'escacs a mig fer."""
    q = 0.040
    box((8 * q + 0.040, 8 * q + 0.040, 0.020), (0, 0, 0.0115), "MAT_FnWalnut", 0.004)
    for s in (-1, 1):
        for t in (-1, 1):
            cyl(0.008, 0.004, (s * 0.15, t * 0.15, 0.002), "MAT_FnFeltGreen", segs=10)
        box((8 * q + 0.008, 0.003, 0.0022), (0, s * (4 * q + 0.0020), 0.0215), BRASS, 0.0005)
        box((0.003, 8 * q, 0.0018), (s * (4 * q + 0.0020), 0, 0.0215), BRASS, 0.0005)
    decal(8 * q, 8 * q, "escacs", (0, 0, 0.0232))
    base = [(0, 0), (0.0125, 0), (0.0130, 0.003), (0.0095, 0.007), (0.0060, 0.013)]
    heads = {"p": (0.030, [(0.0045, 0.020), (0.0080, 0.022), (0.0045, 0.024), (0.0072, 0.030), (0.0055, 0.035), (0, 0.037)]),
             "r": (0.036, [(0.0060, 0.026), (0.0095, 0.029), (0.0100, 0.038), (0.0070, 0.038), (0.0065, 0.034), (0, 0.034)]),
             "b": (0.042, [(0.0050, 0.029), (0.0085, 0.031), (0.0050, 0.033), (0.0080, 0.040), (0.0045, 0.049), (0.0022, 0.051), (0.0028, 0.054), (0, 0.056)]),
             "q": (0.050, [(0.0052, 0.036), (0.0090, 0.038), (0.0052, 0.040), (0.0075, 0.049), (0.0105, 0.058), (0.0060, 0.057), (0.0030, 0.061), (0, 0.064)]),
             "k": (0.052, [(0.0055, 0.038), (0.0095, 0.040), (0.0055, 0.042), (0.0075, 0.050), (0.0098, 0.060), (0.0050, 0.064), (0, 0.065)])}
    game = {"MAT_RvIvory": "r07 b05 q36 k06 r05 p17 p16 p15 p34 p43 n25", "MAT_RvEbony": "r70 k76 r75 b64 q73 p60 p61 p62 p55 p44 p66 n52"}
    for mat, men in game.items():
        for man in men.split():
            kind, y, x = man[0], int(man[1]), int(man[2])
            loc = ((x - 3.5) * q, (y - 3.5) * q, 0.0236)
            if kind == "n":
                turn(base + [(0.0070, 0.018), (0, 0.018)], mat, loc, segs=10)
                s = 1 if y < 4 else -1
                with group(loc):
                    organic([(0, -s * 0.004, 0.015), (0, -s * 0.005, 0.028), (0, 0, 0.041), (0, s * 0.006, 0.041), (0, s * 0.014, 0.033)], [(0.005, 0.0075), (0.0045, 0.0075), (0.004, 0.0065), (0.0038, 0.0062), (0.003, 0.0035)], mat, 8, 2)
                    for e in (-1, 1):
                        poly([(-0.002, 0), (0.002, 0), (0, 0.007)], 0.002, mat, (e * 0.002, -s * 0.001, 0.044), UP)
            else:
                turn(base + heads[kind][1], mat, loc, segs=10)
                if kind == "k":
                    box((0.0024, 0.0024, 0.012), (loc[0], loc[1], loc[2] + 0.069), mat, 0.0005)
                    box((0.0080, 0.0022, 0.0026), (loc[0], loc[1], loc[2] + 0.071), mat, 0.0005)
    with group((0.215, -0.06, 0.0125), (0, pi / 2, 0.5)):
        turn([(r, z - 0.02) for r, z in base + heads["p"][1]], "MAT_RvEbony", segs=10)


def dominoes():
    """Partida de dòmino, daus i gobelet de cuir."""
    def tile(n, x, y, a, z=0.0):
        with group((x, y, z), (0, 0, a)):
            slab(0.024, 0.048, 0.0045, "MAT_RvEbony", r=0.0025, e=0.0008, n=2, k=1)
            slab(0.0238, 0.0478, 0.0045, "MAT_RvIvory", (0, 0, 0.0040), r=0.0024, e=0.0010, n=2, k=1)
            decal(0.0205, 0.0430, "domino%d" % n, (0, 0, 0.0099))
    for n, x, y, a in ((4, -0.010, 0.012, 0), (0, -0.0465, 0.012, pi / 2), (7, -0.0955, 0.011, pi / 2), (3, 0.0265, 0.013, -pi / 2), (6, 0.0765, 0.012, pi / 2), (2, 0.110, -0.004, 0.02), (1, -0.05, -0.050, 0.6), (5, 0.012, -0.060, -0.4)):
        tile(n, x, y, a)
    for i, (x, a) in enumerate(((0.045, 0.1), (0.0705, 0.06), (0.0965, 0.12))):
        with group((x, -0.072, 0.0245), (1.32, 0, a)):
            slab(0.024, 0.048, 0.0085, "MAT_RvEbony", (0, 0, -0.004), r=0.0025, e=0.0010, n=2, k=1)
    with group((-0.085, 0.075, 0.034), (0.0, pi / 2 - 0.09, 0.45)):
        turn([(0, -0.044), (0.027, -0.044), (0.030, -0.041), (0.032, 0.040), (0.034, 0.042), (0.034, 0.047), (0.030, 0.047), (0.028, -0.036), (0, -0.036)], LEA, segs=24)
        ring(0.0312, 0.0010, (0, 0, -0.030), BRASS, a=24, b=5)
    pips = {1: [(0, 0)], 2: [(-1, -1), (1, 1)], 3: [(-1, -1), (0, 0), (1, 1)], 5: [(-1, -1), (1, 1), (0, 0), (-1, 1), (1, -1)], 6: [(-1, -1), (-1, 0), (-1, 1), (1, -1), (1, 0), (1, 1)], 4: [(-1, -1), (1, 1), (-1, 1), (1, -1)]}
    for x, y, a, f in ((-0.022, 0.080, 0.4, (5, 3, 1)), (0.012, 0.066, 1.1, (6, 2, 4))):
        with group((x, y, 0.0002), (0, 0, a)):
            slab(0.015, 0.015, 0.015, "MAT_RvIvory", r=0.0025, e=0.0022, n=2)
            for face, n in enumerate(f):
                with group((0, 0, 0.0075), ((0, 0, 0), (pi / 2, 0, 0), (0, pi / 2, 0))[face]):
                    for p, r in pips[n]:
                        cyl(0.0014, 0.0008, (p * 0.0040, r * 0.0040, 0.0075), INK, segs=7)


_T = ["casa", "calaix", "boti"]
ASSETS = catalogue({
    "RV_AlarmClock": (alarm_clock, "Rellotge despertador de campanes", "sobretaula", _T + ["dormitori"]),
    "RV_PocketWatch": (pocket_watch, "Rellotge de butxaca obert amb cadena", "sobretaula", _T + ["mansio", "valuos"]),
    "RV_Glasses": (glasses, "Ulleres rodones sobre la gamussa", "sobretaula", _T + ["despatx"]),
    "RV_PipeAshtray": (pipe_ashtray, "Cendrer de vidre fumat amb pipa", "sobretaula", ["casa", "bar", "despatx", "mansio"]),
    "RV_LighterFlip": (lighter, "Encenedor de tapa oberta", "sobretaula", _T + ["bar"]),
    "RV_TobaccoPack": (tobacco, "Paquet de tabac obert", "sobretaula", _T + ["bar"]),
    "RV_LettersSealed": (letters, "Carta desplegada i sobre lacrat", "sobretaula", _T + ["despatx", "pista"]),
    "RV_BookOpen": (open_book, "Llibre obert amb punt de vellut", "sobretaula", ["casa", "despatx", "escola", "mansio"]),
    "RV_BookStackOld": (book_stack, "Pila torta de llibres vells", "sobretaula", ["casa", "despatx", "escola", "mansio"]),
    "RV_NewspaperFolded": (newspaper, "Diari plegat", "sobretaula", ["casa", "bar", "carrer", "pista"]),
    "RV_MapFolded": (folded_map, "Mapa de carreteres mig desplegat", "sobretaula", ["despatx", "cotxe", "campament", "pista"]),
    "RV_PhotoAlbum": (photo_album, "Àlbum de fotos obert", "sobretaula", ["casa", "dormitori", "mansio", "record"]),
    "RV_PhotoFrameWoman": (photo_frame("dona", 0.135, 0.175, 0.018, "MAT_FnBrass"), "Marc de llautó amb un retrat de dona", "sobretaula", ["casa", "dormitori", "mansio", "record"]),
    "RV_PhotoFrameFamily": (photo_frame("foto_grup", 0.215, 0.158, 0.020, "MAT_FnWalnut"), "Marc de noguera amb foto de família", "sobretaula", ["casa", "menjador", "record"]),
    "RV_JewelBox": (jewel_box, "Joier obert amb anells i collaret de perles", "sobretaula", ["mansio", "dormitori", "valuos", "boti"]),
    "RV_MoneyCoins": (money, "Bitllets i monedes antics", "sobretaula", _T + ["valuos", "bar"]),
    "RV_PlayingCards": (playing_cards, "Baralla espanyola amb ventall de cartes", "sobretaula", ["bar", "campament", "casa", "joc"]),
    "RV_ChessGame": (chess, "Tauler d'escacs a mitja partida", "sobretaula", ["mansio", "bar", "despatx", "joc"]),
    "RV_DominoDice": (dominoes, "Dòmino, daus i gobelet de cuir", "sobretaula", ["bar", "campament", "casa", "joc"]),
})
