"""Mobles i llums del motel de carretera d'El Raso (`raso_brutalist/RB_Motel*`)."""
import random
from math import cos, pi, sin, tau

import mansion_builder_lib as L
from furn_home import carcass, leg, table_lamp
from furn_home_small import frame
from furn_lib import (add, ball, bar, box, bottle, caster, cushion, cyl, group, knob, merge, picture, pipe, pull, ring, sheet, turn)
from furn_town import folders, papers, phone
from furn_ward import crt
from mathutils import Vector, noise
from pilot_car import loft

W, T, B, C, I = "MAT_FnWalnut", "MAT_FnTeak", "MAT_FnBrass", "MAT_FnChrome", "MAT_FnIron"
PAPER, INK, BAK, SHADOW = "MAT_FnPaper", "MAT_FnInk", "MAT_FnBakelite", "MAT_FnShadow"
VINYL, FORMICA, SHEET, SPREAD, DRAPE = "MAT_FnVinylRust", "MAT_FnFormica", "MAT_FnSheet", "MAT_FnSpread", "MAT_FnDrape"


def reception():
    """Taulell corbat de teca en llistons, sobre de fòrmica i costat de treball."""
    w = 5.10
    box((w - 0.20, 0.74, 0.10), (0, 0.02, 0.05), SHADOW, 0.004)
    box((w - 0.06, 0.70, 0.92), (0, 0.02, 0.56), W, 0.004)
    n = 62
    for i in range(n):
        x = -(w - 0.10) / 2 + (w - 0.10) * (i + 0.5) / n
        box((0.052, 0.036, 0.90), (x, -0.344, 0.56), T, 0.012, segs=2)
    box((w - 0.04, 0.052, 0.03), (0, -0.348, 0.20), B, 0.004)
    # Sobre: fòrmica amb cantell de llautó, i prestatge de treball al darrere
    box((w + 0.12, 0.66, 0.050), (0, -0.10, 1.045), FORMICA, 0.016, segs=3)
    box((w + 0.132, 0.672, 0.018), (0, -0.10, 1.045), B, 0.006)
    for s in (-1, 1):
        box((0.06, 0.92, 1.02), (s * (w / 2 - 0.02), 0.06, 0.51), W, 0.010)
    box((w - 0.10, 0.34, 0.03), (0, 0.42, 0.76), T, 0.006)
    for x in (-1.75, 1.75):
        box((0.46, 0.30, 0.62), (x, 0.42, 0.435), T, 0.004)
        for k in range(3):
            box((0.43, 0.016, 0.185), (x, 0.576, 0.235 + 0.20 * k), T, 0.004)
            with group((x, 0.582, 0.235 + 0.20 * k), (0, 0, pi)):
                pull(0, 0, 0, 0.11, B)
    # Mampara baixa de vidre amb la finestreta al mig
    for x in (-2.35, -0.72, 0.72, 2.35):
        turn([(0, 0), (0.026, 0), (0.026, 0.008), (0.011, 0.014), (0.011, 0.60), (0.014, 0.61), (0, 0.615)], B, (x, 0.10, 1.07), segs=14)
    for a, b in ((-2.35, -0.72), (0.72, 2.35)):
        box((b - a - 0.05, 0.008, 0.50), ((a + b) / 2, 0.10, 1.36), "MAT_FnGlassDirty", 0.0)
        for z in (1.105, 1.615):
            box((b - a - 0.02, 0.018, 0.014), ((a + b) / 2, 0.10, z), B, 0.003)
    # Timbre, llibre de registre, telèfon, clauer i fullets
    turn([(0, 0), (0.045, 0), (0.047, 0.006), (0.036, 0.013), (0.032, 0.032), (0.010, 0.045), (0.006, 0.058), (0, 0.059)], C, (0.42, -0.26, 1.07), segs=24)
    for s in (-1, 1):
        box((0.23, 0.32, 0.016), (s * 0.116 - 0.10, -0.12, 1.080), PAPER, 0.005, (0, s * 0.05, 0))
    box((0.50, 0.34, 0.006), (-0.10, -0.12, 1.073), "MAT_FnBookRed", 0.002)
    for k in range(9):
        for s in (-1, 1):
            box((0.17, 0.003, 0.0012), (s * 0.116 - 0.10, -0.24 + 0.027 * k, 1.0895 + s * 0.0), INK, 0.0, (0, s * 0.05, 0))
    pipe([(0.12, -0.20, 1.092), (0.22, -0.10, 1.094)], 0.0045, "MAT_FnBookBlue", 0, 8, 1)
    phone(1.35, -0.12, 1.07, 0.25)
    with group((-1.55, -0.18, 1.07), (0, 0, 0.15)):
        box((0.26, 0.10, 0.006), (0, 0, 0.003), T, 0.002)
        for k in range(3):
            for q in range(5):
                box((0.075, 0.0016, 0.15), (-0.085 + 0.085 * k, 0.012 - 0.004 * q, 0.082), ("MAT_FnBookGreen", PAPER, "MAT_FnCard")[k], 0.0, (-0.12, 0, 0))
        box((0.26, 0.004, 0.05), (0, -0.030, 0.028), T, 0.001)
    turn([(0, 0), (0.055, 0), (0.060, 0.012), (0.048, 0.030), (0.040, 0.028), (0.036, 0.012), (0, 0.010)], "MAT_FnGlassAmber", (0.80, -0.22, 1.07), segs=24)
    papers(-0.9, 0.42, 0.776, 7, 3)
    folders(0.35, 0.42, 0.776, 4, 2)
    with group((2.15, -0.10, 1.07), scale=0.86):
        table_lamp()
    merge({"MAT_FnInk": "MAT_FnBakelite", "MAT_FnBookBlue": "MAT_FnBookGreen"})


def key_board():
    """Caseller de claus: vint-i-quatre caselles amb clau, número i correspondència."""
    w, h = 3.70, 1.10
    frame(w, h, 0.07, 0.10, W, y=0.0)
    box((w - 0.08, 0.016, h - 0.08), (0, -0.010, 0), T, 0.0)
    rng = random.Random(5)
    nx, nz = 12, 2
    cw, ch = (w - 0.16) / nx, (h - 0.16) / nz
    for i in range(nx + 1):
        box((0.014, 0.078, h - 0.12), (-w / 2 + 0.08 + cw * i, -0.050, 0), W, 0.002)
    for j in range(nz + 1):
        box((w - 0.13, 0.080, 0.014), (0, -0.052, -h / 2 + 0.08 + ch * j), W, 0.002)
    for i in range(nx):
        for j in range(nz):
            x, z = -w / 2 + 0.08 + cw * (i + 0.5), -h / 2 + 0.08 + ch * (j + 0.5)
            box((0.090, 0.004, 0.042), (x, -0.020, z + 0.175), B, 0.001)
            box((0.030, 0.0015, 0.022), (x, -0.0228, z + 0.175), INK, 0.0)
            pipe([(x, -0.014, z + 0.115), (x, -0.052, z + 0.112), (x, -0.052, z + 0.126)], 0.0028, B, 0.006, 6, 2)
            if rng.random() < 0.62:
                a = rng.uniform(-0.12, 0.12)
                with group((x, -0.050, z + 0.112), (0, a, 0)):
                    ring(0.013, 0.0014, (0, 0, -0.012), C, (pi / 2, 0, 0), 16, 6)
                    box((0.036, 0.006, 0.085), (0, 0, -0.068), ("MAT_FnBookRed", "MAT_FnMustardPlastic")[rng.random() < 0.3], 0.003)
                    box((0.018, 0.0012, 0.016), (0, -0.0038, -0.056), PAPER, 0.0)
                    cyl(0.010, 0.0024, (0.012, 0.010, -0.040), B, (pi / 2, 0, 0), 14)
                    box((0.0045, 0.0022, 0.040), (0.012, 0.010, -0.066), B, 0.0)
            if rng.random() < 0.40:
                for k in range(rng.randint(1, 3)):
                    box((0.15, 0.0016, 0.105), (x + 0.02 * k, -0.036 - 0.008 * k, z - ch / 2 + 0.068), rng.choice((PAPER, "MAT_FnPaperOld", "MAT_FnFolder")), 0.0, (0.12, rng.uniform(-0.05, 0.05), 0))


def lounge(width, places, seed=0):
    """Sofà o butaca de vinil: bastidor de teca, potes de llautó i botons."""
    inner = width - 0.24
    for s in (-1, 1):
        x = s * (width / 2 - 0.045)
        for y in (-0.33, 0.33):
            leg(x, y, 0.60 if y < 0 else 0.62, 0.026, 0.014, (s * 0.02, 0.04 if y > 0 else -0.04), T, B)
        box((0.085, 0.82, 0.034), (x, -0.01, 0.615), T, 0.014, (0.035, 0, 0), 3)
        box((0.030, 0.62, 0.060), (x - s * 0.01, 0, 0.285), T, 0.008)
    box((width - 0.08, 0.034, 0.070), (0, -0.300, 0.290), T, 0.008)
    box((width - 0.08, 0.034, 0.070), (0, 0.300, 0.290), T, 0.008)
    cushion((inner, 0.70, 0.07), (0, 0, 0.335), VINYL, 0.0, r=0.025, wrinkle=0.002, n=8)
    w = inner / places
    for i in range(places):
        x = -inner / 2 + w * (i + 0.5)
        cushion((w - 0.008, 0.70, 0.150), (x, -0.030, 0.430), VINYL, 0.24, (0.035, 0, 0), 0.045, 0.005, 10, piping=VINYL, seed=i + seed, sag=0.018)
        with group((x, 0.262, 0.700), (pi / 2 - 0.24, 0, 0)):
            cushion((w - 0.012, 0.50, 0.135), (0, 0, 0), VINYL, 0.30, r=0.045, wrinkle=0.005, n=10, piping=VINYL, seed=i + 7 + seed)
            for q in (-1, 0, 1):
                ball(0.012, (q * w * 0.26, 0.05, 0.081 - 0.010 * abs(q)), VINYL, (1, 1, 0.5), 10)
    box((width - 0.10, 0.022, 0.40), (0, 0.352, 0.66), T, 0.010, (-0.24, 0, 0))


def sofa():
    lounge(2.42, 3)
    with group((-0.80, -0.02, 0.68), (1.15, 0.1, 0.25)):
        cushion((0.40, 0.40, 0.13), (0, 0, 0), "MAT_FnMustard", 0.7, r=0.06, wrinkle=0.006, n=12, seed=2)


def armchair():
    lounge(0.92, 1, 4)


def coffee_table():
    """Taula de ronyó: sobre de teca, potes obertes, revistes i cendrer."""
    n = 40
    rings = []
    for z, k in ((0.385, 0.94), (0.395, 0.99), (0.410, 1.0), (0.420, 0.985)):
        pts = []
        for i in range(n):
            a = tau * i / n
            r = 1 - 0.16 * max(0.0, -sin(a)) ** 2 + 0.05 * cos(2 * a)
            pts.append((cos(a) * 0.72 * r * k, sin(a) * 0.40 * r * k, z))
        rings.append(pts)
    o = loft(rings, "Sobre", T)
    L._shade(o, 40.0)
    add(o)
    for x, y in ((-0.46, -0.13), (0.46, -0.13), (0.0, 0.23)):
        leg(x, y, 0.390, 0.021, 0.011, (x * 0.18, 0.05 if y > 0 else -0.05), T, B)
    for k, (m, a) in enumerate((("MAT_FnBookGreen", 0.2), ("MAT_FnBookRed", -0.15), (PAPER, 0.4))):
        box((0.21, 0.28, 0.005), (-0.30, 0.02, 0.423 + 0.0055 * k), m, 0.001, (0, 0, a))
    turn([(0, 0), (0.060, 0), (0.078, 0.022), (0.072, 0.024), (0.052, 0.010), (0, 0.008)], "MAT_FnGlassAmber", (0.24, -0.04, 0.4205), segs=24)
    for k in range(4):
        cyl(0.004, 0.032, (0.24 + 0.018 * cos(k * 2), -0.04 + 0.018 * sin(k * 2), 0.436), "MAT_FnBookCream", (pi / 2, 0.2, k * 1.7), 8)


def suitcase(w, h, d, mat, trim="MAT_FnLeather"):
    """Maleta dreta: closca, cantoneres, tanques i nansa; base a z = 0."""
    box((w, d, h), (0, 0, h / 2), mat, 0.025, segs=3)
    for z in (h * 0.5,):
        box((w + 0.006, 0.010, h + 0.006), (0, 0.0, z), B, 0.004)
    for sx in (-1, 1):
        for z in (0.0355, h - 0.0355):
            box((0.075, d + 0.008, 0.075), (sx * (w / 2 - 0.034), 0, z), trim, 0.024, segs=3)
        box((0.030, d + 0.010, h + 0.008), (sx * w * 0.24, 0, h / 2), trim, 0.004)
        box((0.034, 0.014, 0.030), (sx * w * 0.24, -d / 2 - 0.004, h - 0.05), B, 0.004)
    pipe([(-0.075, 0, h), (-0.070, 0, h + 0.035), (0.070, 0, h + 0.035), (0.075, 0, h)], 0.009, trim, 0.025, 10)


def luggage_cart():
    """Carro d'hotel de llautó amb arcs, moqueta i maletes."""
    w, d = 1.10, 0.62
    box((w, d, 0.050), (0, 0, 0.235), "MAT_FnFeltRed", 0.020, segs=3)
    pipe([(-w / 2, -d / 2, 0.232), (w / 2, -d / 2, 0.232), (w / 2, d / 2, 0.232), (-w / 2, d / 2, 0.232), (-w / 2, -d / 2, 0.232)], 0.019, B, 0.09, 10)
    for y in (-d / 2, d / 2):
        pipe([(-w / 2 + 0.03, y, 0.23), (-w / 2 + 0.03, y, 1.55), (-0.30, y * 0.3, 1.86), (0.30, y * 0.3, 1.86), (w / 2 - 0.03, y, 1.55), (w / 2 - 0.03, y, 0.23)], 0.016, B, 0.26, 12, 6)
    pipe([(-0.30, 0, 1.862), (0.30, 0, 1.862)], 0.017, B, 0, 12, 1)
    ball(0.034, (0, 0, 1.892), B)
    for x in (-0.44, 0.44):
        for y in (-0.22, 0.22):
            caster(x, y, 0.075, 0.215, 0.4 * x, C)
    with group((-0.16, 0.06, 0.262), (0, 0, 0.06)):
        suitcase(0.62, 0.46, 0.20, "MAT_FnVinylTan")
    with group((0.20, -0.15, 0.262), (0, 0, -0.10)):
        suitcase(0.48, 0.36, 0.16, "MAT_FnVinylGreen")


def ice_machine():
    """Màquina de gel: moble d'esmalt, porta inclinada, reixa i cubell."""
    w, d, h = 1.10, 0.80, 1.80
    box((w - 0.08, d - 0.08, 0.10), (0, 0.02, 0.05), SHADOW, 0.004)
    box((w, d, h - 0.11), (0, 0, 0.10 + (h - 0.11) / 2), "MAT_FnEnamel", 0.028, segs=3)
    box((w - 0.05, 0.026, 0.30), (0, -d / 2 - 0.008, 1.60), "MAT_FnEnamelBlue", 0.010)
    for k in range(5):
        t = pi * k / 5
        box((0.012, 0.010, 0.17), (-0.36, -d / 2 - 0.024, 1.60), PAPER, 0.002, (0, t, 0))
    for k in range(3):
        box((0.42 - 0.08 * k, 0.008, 0.026), (0.10 - 0.04 * k, -d / 2 - 0.022, 1.66 - 0.055 * k), PAPER, 0.002)
    # Boca amb porta mig oberta i safata de goteig
    box((w - 0.18, 0.02, 0.46), (0, -d / 2 + 0.004, 1.14), SHADOW, 0.0)
    with group((0, -d / 2 - 0.020, 1.375), (-0.16, 0, 0)):
        box((w - 0.16, 0.040, 0.46), (0, 0, -0.23), "MAT_FnSteel", 0.012, segs=3)
        pull(0, -0.018, -0.40, 0.36, C, out=0.045)
    for z in (0.90,):
        box((w - 0.18, 0.14, 0.022), (0, -d / 2 - 0.060, z), "MAT_FnSteel", 0.006)
    for k in range(11):
        box((w - 0.20, 0.012, 0.020), (0, -d / 2 - 0.004, 0.22 + 0.042 * k), "MAT_FnEnamelGrey", 0.002, (0.5, 0, 0))
    box((w - 0.18, 0.004, 0.48), (0, -d / 2 - 0.001, 0.43), SHADOW, 0.0)
    for s in (-1, 1):
        box((0.02, 0.02, 0.50), (s * (w / 2 - 0.085), -d / 2 - 0.006, 0.43), C, 0.003)
        cyl(0.007, 0.004, (s * 0.10, -d / 2 - 0.022, 1.480), "MAT_FnPilotAmber" if s > 0 else "MAT_FnPilotRed", (pi / 2, 0, 0), 12)
    with group((0.28, -0.02, h - 0.01)):
        turn([(0, 0), (0.105, 0), (0.130, 0.21), (0.138, 0.215), (0.132, 0.222), (0.122, 0.21), (0.098, 0.012), (0, 0.012)], "MAT_FnZinc", segs=28)
        pipe([(-0.132, 0, 0.19), (-0.12, 0, 0.30), (0.12, 0, 0.30), (0.132, 0, 0.19)], 0.004, I, 0.10, 6, 6)


def plant():
    """Dracena mig seca en un test de ceràmica dels anys seixanta amb peu de teca."""
    for k in range(4):
        a = pi / 4 + pi / 2 * k
        leg(0.17 * cos(a), 0.17 * sin(a), 0.44, 0.017, 0.010, (0.05 * cos(a), 0.05 * sin(a)), T, None)
    turn([(0, 0.14), (0.150, 0.14), (0.196, 0.17), (0.215, 0.26), (0.215, 0.43), (0.200, 0.46), (0.186, 0.455), (0.188, 0.40), (0, 0.40)], "MAT_FnGlaze", segs=36, smooth=2)
    cyl(0.186, 0.02, (0, 0, 0.405), "MAT_FnSoil", segs=28)
    rng = random.Random(8)
    for k, (lean, h) in enumerate(((0.05, 1.05), (-0.16, 0.74), (0.20, 0.50))):
        a = k * 2.3
        top = Vector((cos(a) * lean * 1.4, sin(a) * abs(lean) * 1.4, 0.41 + h))
        base = Vector((cos(a) * 0.05, sin(a) * 0.05, 0.40))
        pts = [base.lerp(top, t / 5) + Vector((0.012 * sin(t * 2.2 + k), 0.012 * cos(t * 1.7), 0)) for t in range(6)]
        pipe(pts, 0.018, "MAT_FnBark", 0.05, 8, 2, 0.012)
        for i in range(30):
            t = i / 30
            b = tau * i * 0.382 + rng.uniform(-0.2, 0.2)
            d = Vector((cos(b), sin(b), 0))
            side = Vector((-sin(b), cos(b), 0))
            ln = rng.uniform(0.30, 0.44)
            up, droop = 0.30 * (1 - t) + 0.05, 0.20 + 0.42 * t * t
            root = top + Vector((0, 0, 0.03 - 0.10 * t))
            mat = "MAT_FnLeafDry" if t > 0.68 or rng.random() < 0.12 else "MAT_FnLeaf"
            sheet(lambda u, v, d=d, side=side, ln=ln, up=up, droop=droop, root=root:
                  root + d * ln * v + Vector((0, 0, up * v - droop * v * v - 0.006 * abs(u - 0.5) * 2 * -1)) + side * (u - 0.5) * 0.040 * (0.35 + 1.5 * v * (1 - v) + 0.6 * (1 - v)) * (1 - v ** 5),
                  2, 6, 0.0012, mat, 60.0)


def bed():
    """Llit doble: capçal entapissat de teca, matalàs, cobrellit i coixins."""
    y0 = 1.04
    box((1.86, 0.045, 0.62), (0, y0 + 0.012, 0.78), T, 0.012, segs=3)
    for s in (-1, 1):
        with group((s * 0.445, y0 - 0.045, 0.80), (pi / 2, 0, 0)):
            cushion((0.86, 0.48, 0.10), (0, 0, 0), VINYL, 0.35, r=0.04, wrinkle=0.004, n=10, piping=VINYL, seed=s + 3)
            for q in (-1, 1):
                ball(0.013, (q * 0.20, 0, 0.066), VINYL, (1, 1, 0.5), 10)
        for y in (y0 - 0.02, -0.94):
            leg(s * 0.76, y, 0.26, 0.026, 0.016, (s * 0.03, 0.0), T, B)
        box((0.030, 2.04, 0.15), (s * 0.80, 0.0, 0.265), T, 0.008)
    box((1.58, 0.030, 0.15), (0, -1.000, 0.265), T, 0.008)
    cushion((1.62, 1.98, 0.22), (0, 0, 0.440), "MAT_FnTicking", 0.06, r=0.05, wrinkle=0.006, n=14, sag=0.012)
    for s in (-1, 1):
        cushion((0.70, 0.42, 0.15), (s * 0.40, 0.74, 0.625), SHEET, 0.7, (0.16, 0, 0.05 * s), 0.065, 0.013, 14, seed=s + 5)

    def cover(u, v, lift=0.0, y_a=0.50, y_b=-1.085):
        """Cobrellit fins gairebé a terra pels costats i pels peus."""
        s = (u - 0.5) * 2
        edge, foot = 0.76, 0.80
        n = noise.noise(Vector((s * 2.6, v * 5.1, 4.0 + lift)))
        k = max(0.0, (abs(s) - edge) / (1 - edge))
        q = max(0.0, (v - foot) / (1 - foot)) if lift == 0 else 0.0
        x = (s / edge * 0.815) if k == 0 else (1 if s > 0 else -1) * (0.850 + 0.030 * k + sin(v * 40 + n * 3) * 0.013 * k)
        y = y_a + (y_b - y_a) * min(1.0, v / foot if lift == 0 else v)
        z = 0.565 + 0.012 * n + 0.014 * max(0.0, noise.noise(Vector((s * 5 + v * 7, v * 4, 9))))
        if k > 0 or q > 0:
            z = 0.560 - 0.36 * max(k, q) + 0.012 * n
            y -= 0.020 * q + sin(s * 24 + n * 3) * 0.013 * q
        return x, y, z + lift
    sheet(lambda u, v: cover(u, v), 34, 34, 0.012, SPREAD)
    sheet(lambda u, v: cover(u, v, 0.014, 0.60, 0.36), 34, 5, 0.008, SHEET)


def nightstand():
    """Tauleta de teca amb calaix, llum de ceràmica, ràdio i got."""
    carcass(0.60, 0.42, 0.24, 0.56, T, 0.020)
    box((0.62, 0.44, 0.020), (0, 0, 0.568), T, 0.008, segs=3)
    box((0.552, 0.018, 0.135), (0, -0.206, 0.470), T, 0.005)
    box((0.13, 0.014, 0.018), (0, -0.219, 0.505), B, 0.004)
    for s in (-1, 1):
        for t in (-1, 1):
            leg(s * 0.24, t * 0.15, 0.245, 0.019, 0.011, (s * 0.030, t * 0.030), T, B)
    for k, m in enumerate(("MAT_FnBookBlue", PAPER, "MAT_FnBookTan")):
        box((0.20, 0.27, 0.010), (-0.08, 0.0, 0.268 + 0.011 * k), m, 0.002, (0, 0, 0.15 * k))
    with group((-0.13, 0.05, 0.579), scale=1.18):
        table_lamp()
    with group((0.16, 0.04, 0.578), (0, 0, -0.12)):
        box((0.24, 0.12, 0.13), (0, 0, 0.068), "MAT_FnBookCream", 0.020, segs=3)
        box((0.125, 0.006, 0.090), (-0.045, -0.060, 0.070), B, 0.004)
        for k in range(6):
            box((0.110, 0.004, 0.004), (-0.045, -0.0645, 0.040 + 0.012 * k), INK, 0.0)
        cyl(0.028, 0.006, (0.070, -0.061, 0.080), PAPER, (pi / 2, 0, 0), 24)
        cyl(0.012, 0.014, (0.070, -0.066, 0.080), BAK, (pi / 2, 0, 0), 16)


def chair(x, y, a):
    """Cadira d'escriptori de teca amb seient de vinil."""
    with group((x, y, 0), (0, 0, a)):
        for s in (-1, 1):
            leg(s * 0.18, -0.17, 0.43, 0.017, 0.011, (s * 0.025, -0.03), T, None)
            pipe([(s * 0.21, 0.25, 0.0), (s * 0.18, 0.18, 0.43), (s * 0.17, 0.225, 0.80)], 0.016, T, 0.25, 10, 5, 0.012)
            pipe([(s * 0.195, -0.18, 0.25), (s * 0.195, 0.20, 0.25)], 0.009, T, 0, 8, 1)
        cushion((0.43, 0.42, 0.065), (0, 0, 0.455), VINYL, 0.35, r=0.03, wrinkle=0.003, n=8)
        sheet(lambda u, v: ((u - 0.5) * 0.40, 0.195 + 0.055 * sin(pi * u) * 0.8 + 0.03 * v, 0.68 + (v - 0.5) * 0.20 * (0.72 + 0.34 * sin(pi * u))), 12, 4, 0.013, T, 40)


def desk():
    """Escriptori de teca amb calaixos, mirall, llum i cadira."""
    w, d, h = 1.40, 0.52, 0.76
    box((w, d, 0.026), (0, 0.32, h - 0.013), T, 0.010, segs=3)
    for s in (-1, 1):
        for y in (0.13, 0.51):
            leg(s * (w / 2 - 0.08), y, 0.74, 0.024, 0.013, (s * 0.04, -0.03 if y < 0.3 else 0.03), T, B)
    carcass(0.42, 0.46, 0.44, 0.735, T, 0.016, cy=0.33)
    box((w - 0.20, 0.018, 0.09), (0, 0.10, 0.685), T, 0.004)
    for k in range(2):
        box((0.38, 0.018, 0.125), (0, 0.094, 0.517 + 0.135 * k), T, 0.004)
        knob(0, 0.084, 0.517 + 0.135 * k, 0.015, B)
    with group((-0.46, 0.38, h - 0.003), scale=0.92):
        table_lamp()
    phone(0.46, 0.36, h, 0.2)
    papers(0.05, 0.28, h, 3, 6, 0.03)
    box((0.17, 0.25, 0.022), (0.10, 0.44, h + 0.012), "MAT_FnBookRed", 0.002, (0, 0, 0.3))
    chair(-0.05, -0.18, pi + 0.35)


def drape_panel(x0, x1, top, drop, folds, seed):
    """Cortina: plecs que s'obren cap avall, tela que penja de la barra."""
    def fn(u, v):
        q = 1 + 0.10 * v
        c = (x0 + x1) / 2
        x = c + (x0 + (x1 - x0) * u - c) * q
        n = noise.noise(Vector((u * 3, v * 2, seed)))
        a = 0.028 + 0.016 * v
        return x, -0.085 + a * sin(u * folds * tau + 0.8 * n + seed) + 0.010 * n * v, top - drop * v - 0.012 * abs(sin(u * 5 + seed)) * v
    sheet(fn, folds * 6, 8, 0.004, DRAPE, 80.0)


def window():
    """Finestra apaïsada: marc de fusta amb corredissa, ampit, barra i cortines.

    Origen al pla de la paret; el vidre queda enfonsat al gruix del mur."""
    w, h, o = 2.20, 1.50, 0.19
    for s in (-1, 1):
        box((0.030, o + 0.02, h + 0.02), (s * (w / 2 + 0.002), o / 2 + 0.004, 0), T, 0.0)
        box((0.11, 0.034, h + 0.20), (s * (w / 2 + 0.040), -0.006, 0.02), T, 0.009)
    box((w, o + 0.02, 0.030), (0, o / 2 + 0.004, h / 2 + 0.002), T, 0.0)
    box((w + 0.30, 0.040, 0.12), (0, -0.008, h / 2 + 0.050), T, 0.010)
    box((w + 0.10, o + 0.05, 0.040), (0, o / 2 - 0.007, -h / 2 - 0.008), T, 0.010, segs=3)
    box((w - 0.02, 0.012, h - 0.02), (0, o + 0.02, 0), "MAT_InnerWindow", 0.0)
    for x, ww, y in ((-0.545, 1.09, o - 0.012), (0.545, 1.11, o - 0.050)):
        for s in (-1, 1):
            box((0.046, 0.034, h - 0.05), (x + s * (ww / 2 - 0.023), y, 0), "MAT_FnSteel", 0.005)
            box((ww - 0.09, 0.034, 0.046), (x, y, s * (h / 2 - 0.046)), "MAT_FnSteel", 0.005)
    box((0.020, 0.020, 0.10), (0.02, o - 0.072, -0.05), BAK, 0.004)
    pipe([(-w / 2 - 0.30, -0.085, h / 2 + 0.17), (w / 2 + 0.30, -0.085, h / 2 + 0.17)], 0.012, B, 0, 10, 1)
    for s in (-1, 1):
        ball(0.026, (s * (w / 2 + 0.31), -0.085, h / 2 + 0.17), B, segs=12)
        pipe([(s * (w / 2 + 0.18), 0.0, h / 2 + 0.17), (s * (w / 2 + 0.18), -0.085, h / 2 + 0.17)], 0.008, B, 0, 8, 1)
        for k in range(7):
            ring(0.018, 0.0025, (s * (w / 2 - 0.42 + 0.105 * k), -0.085, h / 2 + 0.165), B, (0, pi / 2, 0), 9, 4)
    drape_panel(-w / 2 - 0.26, -w / 2 + 0.44, h / 2 + 0.150, h + 0.42, 6, 1.0)
    drape_panel(w / 2 - 0.30, w / 2 + 0.26, h / 2 + 0.150, h + 0.40, 5, 4.0)


def painting(mat):
    def build():
        frame(1.10, 0.80, 0.045, 0.045, T, y=-0.003)
        box((1.03, 0.006, 0.73), (0, -0.012, 0), "MAT_FnBookCream", 0.0)
        picture(0.86, 0.56, (0, -0.018, 0), mat)
        box((1.07, 0.006, 0.77), (0, -0.004, 0), W, 0.0)
    return build


def opal(r, loc, segs=22):
    ball(r, loc, "MAT_FnGlobe", (1, 1, 0.92), segs)


def ceiling_lamp():
    """Llum de sostre de cinc globus d'opalina sobre braços de llautó; penja de l'origen."""
    turn([(0, 0), (0.085, 0), (0.085, -0.016), (0.060, -0.034), (0.016, -0.040), (0.012, -0.045), (0.012, -0.36), (0.050, -0.37), (0.062, -0.41), (0.040, -0.45), (0.012, -0.47), (0, -0.475)][::-1], B, segs=22)
    turn([(0, -0.355), (0.058, -0.355), (0.074, -0.395), (0.066, -0.40), (0, -0.40)][::-1], T, segs=22)
    for k in range(5):
        a = tau * k / 5
        c, s = cos(a), sin(a)
        pipe([(c * 0.05, s * 0.05, -0.41), (c * 0.24, s * 0.24, -0.43), (c * 0.31, s * 0.31, -0.35)], 0.007, B, 0.10, 8)
        turn([(0, 0), (0.030, 0), (0.044, 0.022), (0.040, 0.026), (0, 0.020)], B, (c * 0.31, s * 0.31, -0.355), segs=16)
        opal(0.078, (c * 0.31, s * 0.31, -0.268), 18)


def sconce():
    """Aplic doble de llautó i opalina; origen al pla de la paret."""
    box((0.11, 0.018, 0.30), (0, -0.009, 0.0), T, 0.008, segs=3)
    box((0.055, 0.012, 0.22), (0, -0.022, 0.0), B, 0.005)
    pipe([(0, -0.02, -0.02), (0, -0.14, -0.05), (0, -0.155, 0.02)], 0.008, B, 0.05, 8)
    turn([(0, 0), (0.030, 0), (0.050, 0.030), (0.046, 0.034), (0, 0.026)], B, (0, -0.155, 0.015), segs=18)
    turn([(0, 0.0), (0.040, 0.0), (0.060, 0.05), (0.066, 0.13), (0.056, 0.19), (0.050, 0.19), (0.058, 0.13), (0, 0.03)], "MAT_FnGlobe", (0, -0.155, 0.040), segs=24)


def floor_lamp():
    """Peu de trípode de teca amb pantalla de tambor."""
    for k in range(3):
        a = tau * k / 3 + 0.5
        leg(0.03 * cos(a), 0.03 * sin(a), 1.20, 0.017, 0.010, (0.25 * cos(a), 0.25 * sin(a)), T, B)
    turn([(0, 1.17), (0.045, 1.17), (0.052, 1.20), (0.030, 1.225), (0.010, 1.24), (0.010, 1.34), (0, 1.34)], B, segs=18)
    ball(0.036, (0, 0, 1.40), "MAT_Glow", (1, 1, 1.25), 14)
    turn([(0.215, 1.27), (0.222, 1.275), (0.196, 1.60), (0.190, 1.60), (0.214, 1.28)], "MAT_FnLampShade", segs=40)
    for r, z in ((0.221, 1.274), (0.195, 1.60)):
        ring(r, 0.004, (0, 0, z), B, a=40, b=6)


def luggage_rack():
    """Banqueta de tisora amb cintes de cuir i una maleta oberta."""
    for y in (-0.17, 0.17):
        for s in (-1, 1):
            bar((s * 0.30, y, 0.02), (-s * 0.27, y, 0.47), 0.034, 0.018, T, 0.005)
        cyl(0.010, 0.026, (0, y - 0.012, 0.253), B, (pi / 2, 0, 0), 12)
    for s in (-1, 1):
        pipe([(s * 0.27, -0.20, 0.475), (s * 0.27, 0.20, 0.475)], 0.014, T, 0, 10, 1)
        pipe([(s * 0.26, -0.18, 0.09), (s * 0.26, 0.18, 0.09)], 0.010, T, 0, 10, 1)
    for y in (-0.12, 0.0, 0.12):
        sheet(lambda u, v, y=y: ((u - 0.5) * 0.56, y + (v - 0.5) * 0.045, 0.492 - 0.028 * sin(pi * u)), 8, 1, 0.004, "MAT_FnLeather")
    with group((0.0, 0.02, 0.494)):
        carcass_open(0.62, 0.40, 0.13, "MAT_FnVinylTan")


def carcass_open(w, d, h, mat):
    """Maleta oberta amb roba plegada a dins."""
    box((w, d, 0.014), (0, 0, 0.007), mat, 0.004)
    for s in (-1, 1):
        box((0.014, d, h), (s * (w / 2 - 0.007), 0, h / 2), mat, 0.005)
        box((w, 0.014, h), (0, s * (d / 2 - 0.007), h / 2), mat, 0.005)
        box((0.034, 0.012, 0.030), (s * w * 0.27, -d / 2 - 0.005, h - 0.02), B, 0.003)
    cushion((0.27, 0.33, 0.08), (-0.14, 0, 0.075), "MAT_FnCheck", 0.3, r=0.03, wrinkle=0.012, n=9, seed=4)
    cushion((0.26, 0.32, 0.09), (0.15, 0, 0.080), "MAT_FnMustard", 0.3, r=0.03, wrinkle=0.014, n=9, seed=9)
    with group((0, d / 2 + 0.004, h), (-0.35, 0, 0)):
        box((w, 0.10, d * 0.95), (0, 0.045, d * 0.475), mat, 0.022, segs=3)
        box((w - 0.05, 0.006, d * 0.86), (0, -0.006, d * 0.475), "MAT_FnTicking", 0.002)


def radiator():
    """Radiador de fosa de tretze elements amb peus, clau i canonada."""
    n = 26
    for i in range(n):
        x = -0.80 + 1.60 * i / (n - 1)
        for y in (-0.045, 0.045):
            box((0.046, 0.040, 0.54), (x, y, 0.40), "MAT_FnEnamel", 0.013, segs=1)
        for z in (0.665, 0.135):
            box((0.052, 0.130, 0.050), (x, 0, z), "MAT_FnEnamel", 0.016, segs=1)
    for z in (0.14, 0.66):
        pipe([(-0.83, 0, z), (0.83, 0, z)], 0.018, "MAT_FnEnamel", 0, 10, 1)
    for x in (-0.68, 0.68):
        for y in (-0.05, 0.05):
            box((0.040, 0.034, 0.12), (x, y, 0.060), "MAT_FnEnamel", 0.010)
    pipe([(0.83, 0, 0.14), (0.89, 0, 0.14), (0.89, 0, 0.0)], 0.012, "MAT_FnCopper", 0.03, 10)
    turn([(0, 0), (0.016, 0), (0.022, 0.010), (0.022, 0.034), (0, 0.040)], BAK, (0.83, 0, 0.66), (0, pi / 2, 0), 14)


def television():
    """Televisor de moble dels anys seixanta amb potes, comandaments i antena."""
    box((0.80, 0.42, 0.50), (0, 0.02, 0.62), T, 0.026, segs=3)
    box((0.745, 0.012, 0.445), (0, -0.194, 0.62), "MAT_FnBookCream", 0.004)
    crt(0.56, 0.42, 0.10, (-0.075, -0.222, 0.62), "MAT_FnPlastic", trace=False)
    for k in range(9):
        box((0.120, 0.006, 0.005), (0.285, -0.2015, 0.45 + 0.016 * k), INK, 0.0)
    for z in (0.785, 0.700):
        turn([(0, 0), (0.030, 0), (0.030, 0.008), (0.020, 0.012), (0.018, 0.026), (0, 0.027)], B, (0.285, -0.199, z), (pi / 2, 0, 0), 20)
        box((0.004, 0.006, 0.018), (0.285, -0.227, z + 0.008), INK, 0.0)
    for s in (-1, 1):
        for t in (-1, 1):
            leg(s * 0.31, 0.02 + t * 0.14, 0.38, 0.021, 0.011, (s * 0.05, t * 0.04), T, B)
        pipe([(s * 0.02, 0.05, 0.895), (s * 0.24, 0.06, 1.28)], 0.0032, C, 0, 8, 1)
        ball(0.007, (s * 0.24, 0.06, 1.28), C, segs=8)
    turn([(0, 0.868), (0.055, 0.868), (0.050, 0.885), (0.028, 0.905), (0, 0.907)], BAK, (0, 0.05, 0), segs=20)
    sheet(lambda u, v: ((u - 0.5) * 0.34 - 0.20, (v - 0.5) * 0.30 + 0.02, 0.874 + 0.0015 * sin(u * 30) * sin(v * 26)), 14, 12, 0.002, "MAT_FnCrochet")


def notice_board():
    """Tauler de suro amb horaris, targetes i fulletons."""
    w, h = 1.20, 0.80
    frame(w, h, 0.055, 0.050, T, y=-0.002)
    box((w - 0.07, 0.016, h - 0.07), (0, -0.014, 0), "MAT_FnCork", 0.0)
    rng = random.Random(11)
    k = 0
    for r in range(2):
        for c in range(5):
            x, z = -0.42 + 0.21 * c + rng.uniform(-0.02, 0.02), 0.155 - 0.32 * r + rng.uniform(-0.03, 0.03)
            pw, ph = rng.choice(((0.15, 0.21), (0.17, 0.24), (0.14, 0.10)))
            m = (PAPER, "MAT_FnPaperOld", "MAT_FnCard", "MAT_FnBookCream", "MAT_FnFolder")[(k * 2 + r) % 5]
            with group((x, -0.0235 - 0.0012 * (k % 4), z), (0, rng.uniform(-0.10, 0.10), 0)):
                sheet(lambda u, v, pw=pw, ph=ph, k=k: ((u - 0.5) * pw, -0.012 * max(0, (0.35 - v)) ** 1.3 * (2 + k % 3) - 0.002, (v - 0.5) * ph), 4, 5, 0.0012, m)
                for q in range(int(ph / 0.03) - 2):
                    zz = ph / 2 - 0.045 - 0.026 * q
                    if zz > -ph * 0.2:
                        box((pw * (0.5 if q == 0 else rng.uniform(0.55, 0.76)), 0.0012, 0.008 if q == 0 else 0.0035), (0, -0.0062, zz), INK, 0.0)
                ball(0.007, (0, -0.008, ph / 2 - 0.014), ("MAT_FnRed", B, BAK)[k % 3], (1, 0.8, 1), 8)
            k += 1


def wardrobe():
    """Armari de portes corredisses de llistons, amb una porta entreoberta."""
    w, d, h = 1.20, 0.60, 1.90
    carcass(w, d, 0.13, h, T, 0.024)
    box((w + 0.03, d + 0.03, 0.026), (0, 0, h + 0.004), T, 0.010, segs=3)
    box((w - 0.10, 0.30, 0.13), (0, 0.06, 0.066), SHADOW, 0.004)
    for s in (-1, 1):
        leg(s * 0.52, -0.24, 0.135, 0.022, 0.015, (0, 0), T, None)
    for z in (0.165, h - 0.032):
        box((w - 0.05, 0.075, 0.016), (0, -0.245, z), T, 0.002)
    pipe([(-0.57, 0.02, 1.70), (0.57, 0.02, 1.70)], 0.012, C, 0, 10, 1)
    for k, (x, m) in enumerate(((0.36, "MAT_FnVinylBlack"), (0.27, "MAT_FnCheck"))):
        pipe([(x, 0.02, 1.715), (x, 0.02, 1.665)], 0.0025, C, 0, 6, 1)
        sheet(lambda u, v, x=x: (x + 0.022 * sin(u * 9 + v * 2), 0.02 + (u - 0.5) * (0.24 + 0.20 * min(1, v * 5)), 1.665 - 0.05 * abs(u - 0.5) * 2 * (1 - v) - 0.86 * v), 10, 12, 0.020, m)
    box((w - 0.05, d - 0.10, 0.018), (0, 0.03, 0.42), T, 0.002)
    for x, y in ((-0.285, -0.262), (0.10, -0.226)):
        box((0.585, 0.022, 1.675), (x, y, 0.998), T, 0.004)
        for i in range(18):
            box((0.020, 0.012, 1.62), (x - 0.272 + 0.032 * i, y - 0.0145, 0.998), T, 0.005, segs=1)
        cyl(0.026, 0.006, (x + (0.262 if x < 0 else -0.262), y - 0.020, 1.02), B, (pi / 2, 0, 0), 20)


def mattress():
    """Matalàs a terra amb taques, llençol rebregat, ampolles i diaris."""
    with group((0, 0, 0), (0, 0, 0.12)):
        cushion((1.38, 1.92, 0.19), (0, 0, 0.100), "MAT_FnTicking", 0.10, r=0.05, wrinkle=0.012, n=14, piping=SHEET, seed=3, sag=0.03)
        cushion((0.62, 0.40, 0.13), (0.25, 0.70, 0.235), SHEET, 0.7, (0.10, 0, 0.5), 0.062, 0.016, 14, seed=3)

        def rag(u, v):
            n = noise.noise(Vector((u * 4, v * 4, 2)))
            m = noise.noise(Vector((u * 9, v * 9, 7)))
            x, y = -0.78 + 1.05 * u + 0.12 * n, -0.85 + 1.15 * v + 0.10 * m
            z = 0.215 + 0.045 * abs(n) + 0.03 * abs(m)
            over = max(0.0, -x - 0.68)
            return x, y, max(0.012, z - over * 1.9)
        sheet(rag, 26, 26, 0.007, "MAT_FnBlanket")
    rng = random.Random(4)
    for i in range(7):
        x, y = rng.uniform(0.90, 1.35) * (1 if i % 3 else -1), rng.uniform(-0.8, 0.8)
        sheet(lambda u, v, i=i, x=x, y=y, a=rng.uniform(0, 3): (x + (u - 0.5) * 0.29 * cos(a) - (v - 0.5) * 0.40 * sin(a), y + (u - 0.5) * 0.29 * sin(a) + (v - 0.5) * 0.40 * cos(a),
                                                                0.004 + 0.0025 * i + 0.010 * abs(sin(u * 3 + i)) * v), 5, 5, 0.001, "MAT_FnPaperOld")
    bottle(1.02, 0.30, 0.0, 0.036, 0.29)


def mess_table():
    """Tauleta baixa bruta: ampolles, plats, cendrer i cartes."""
    box((1.00, 0.72, 0.030), (0, 0, 0.605), T, 0.010, segs=3)
    for s in (-1, 1):
        for t in (-1, 1):
            leg(s * 0.40, t * 0.26, 0.592, 0.024, 0.013, (s * 0.05, t * 0.04), T, B)
        box((0.80, 0.018, 0.06), (0, s * 0.26, 0.560), T, 0.003)
    for k, (x, y, r, h, m) in enumerate(((-0.34, 0.20, 0.036, 0.29, "MAT_FnGlassGreen"), (-0.24, 0.24, 0.033, 0.25, "MAT_FnGlassAmber"), (-0.38, 0.08, 0.040, 0.23, "MAT_FnGlassAmber"), (0.36, 0.23, 0.036, 0.30, "MAT_FnGlassGreen"))):
        bottle(x, y, 0.620, r, h, m)
    for x, y in ((0.10, 0.10), (0.33, -0.10)):
        turn([(0, 0), (0.055, 0), (0.100, 0.016), (0.104, 0.020), (0.060, 0.008), (0, 0.006)], "MAT_FnPorcelain", (x, y, 0.620), segs=28)
        cushion((0.07, 0.05, 0.018), (x, y, 0.636), "MAT_FnStain", 0.4, r=0.008, wrinkle=0.006, n=6)
    turn([(0, 0), (0.055, 0), (0.070, 0.024), (0.064, 0.026), (0.048, 0.010), (0, 0.008)], "MAT_FnGlassAmber", (-0.10, -0.04, 0.620), segs=22)
    rng = random.Random(2)
    for i in range(12):
        box((0.058, 0.088, 0.0008), (-0.18 + rng.uniform(-0.14, 0.14), -0.22 + rng.uniform(-0.08, 0.08), 0.6206 + 0.0010 * i), PAPER, 0.0, (0, 0, rng.uniform(0, 3)))


ASSETS = {"RB_MotelReceptionDesk": reception, "RB_MotelKeyBoard": key_board, "RB_MotelSofa": sofa, "RB_MotelArmchair": armchair, "RB_MotelCoffeeTable": coffee_table,
          "RB_MotelLuggageCart": luggage_cart, "RB_MotelIceMachine": ice_machine, "RB_MotelPlant": plant, "RB_MotelBed": bed, "RB_MotelNightstand": nightstand, "RB_MotelDesk": desk,
          "RB_MotelWindow": window, "RB_MotelPainting": painting("MAT_FnPaintingA"), "RB_MotelPaintingB": painting("MAT_FnPaintingC"), "RB_MotelCeilingLamp": ceiling_lamp,
          "RB_MotelWallSconce": sconce, "RB_MotelFloorLamp": floor_lamp, "RB_MotelLuggageRack": luggage_rack, "RB_MotelRadiator": radiator, "RB_MotelTV": television,
          "RB_MotelNoticeBoard": notice_board, "RB_MotelWardrobe": wardrobe, "RB_MotelMattress": mattress, "RB_MotelMessTable": mess_table}
