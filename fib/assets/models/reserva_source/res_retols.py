"""Rètols lluminosos i en bandera: neons (encesos i apagats), creu de farmàcia, cinema, teatre, casino, banc."""
from math import cos, pi, sin, tau

import mansion_builder_lib as L
from furn_lib import add, ball, bar, box, cyl, group, pipe, ring, turn
from pilot_car import loft
from res_retols_lib import (BLACK, BRASS, BRONZE, BULB, COND, DECO, FACE, FAT, GILL, GILLX, GILT, GOLD, IRON, MILK, ROMAN, RUST, SHADOW, SIGN,
                            SLAB, STEEL, TITLE, TWCEN, ZINC, arc, blade, both, bracket, bulb, chain, channel, grow, letters, neon, neon_line, oval,
                            rim, rrect, screws, slab, spread, tube)

FAMILY = "retols"
RED, NAVY, CREAM, MINT = "MAT_RvPaintMaroon", "MAT_RvPaintNavy", "MAT_RvPaintCream", "MAT_RvPaintMint"


def lit(on, color):
    return "MAT_RvNeon" + color if on else MILK


def _feed(x, z, mat=BLACK, s=1):
    """Transformador i cable que van a la paret."""
    box((0.16, 0.07, 0.10), (x, -0.036, z), "MAT_FnEnamelGrey", 0.008)
    screws([(x - 0.06, z + 0.035), (x + 0.06, z - 0.035)], -0.071, 0.005)
    pipe([(x + s * 0.075, -0.035, z), (x + s * 0.13, -0.03, z), (x + s * 0.16, -0.012, z - 0.12), (x + s * 0.16, 0.002, z - 0.20)], 0.006, mat, 0.05, 6, 3)


def _arms(y0, y1, z, dz=0.05, mat=IRON):
    """Dos braços i placa que aguanten un rètol en bandera."""
    box((0.09, 0.014, 0.17), (0, -0.007, z), mat, 0.004)
    screws([(-0.028, z + 0.06), (0.028, z + 0.06), (-0.028, z - 0.06), (0.028, z - 0.06)], -0.014, 0.008)
    pipe([(0, -0.01, z), (0, -y1, z)], 0.016, mat, 0, 8, 1)
    if dz:
        pipe([(0, -0.012, z + dz), (0, -y0 - 0.02, z + 0.005)], 0.007, mat, 0, 6, 1)


# --- Creu de farmàcia ----------------------------------------------------------
def _cross(a, b):
    return [(b, a), (-b, a), (-b, b), (-a, b), (-a, -b), (-b, -b), (-b, -a), (b, -a), (b, -b), (a, -b), (a, b), (b, b)]


def pharmacy(on):
    green = lit(on, "Green")
    _arms(0.11, 0.30, 0.20, 0.10)
    _arms(0.11, 0.30, -0.20, 0)
    with blade(-0.46, 0):
        slab(_cross(0.36, 0.125), -0.055, 0.11, "MAT_RvPaintForest", 0.010)

        def face():
            rim(_cross(0.36, 0.125), [(0.004, -0.050), (0.004, -0.076), (-0.014, -0.076), (-0.014, -0.050)], "MAT_RvAluminium", 30)
            slab(_cross(0.325, 0.090), -0.0585, 0.006, "MAT_RvPaintWhite")
            tube(_cross(0.300, 0.066), -0.086, 0.0085, green, bend=0.03)
            tube(_cross(0.245, 0.028), -0.086, 0.007, lit(on, "White"), bend=0.02)
            for s in (-1, 1):
                for x, z in ((s * 0.066, 0.18), (s * 0.18, 0.066), (s * 0.18, -0.066), (s * 0.066, -0.18)):
                    cyl(0.004, 0.034, (x, -0.071, z), STEEL, FACE, 6)
        both(face)


# --- Bandera de bar ------------------------------------------------------------
def bar_blade():
    """BAR en bandera: caixa ovalada esmaltada amb lletres i gerra de cervesa."""
    _arms(0.10, 0.4, 0.30, 0.08)
    _arms(0.10, 0.4, -0.20, 0)
    pts = arc(0, 0.33, 0.27, 0.15, 0, 180, 12) + arc(0, -0.33, 0.27, 0.15, 180, 360, 12)
    with blade(-0.42, 0):
        slab(pts, -0.06, 0.12, RED, 0.008)

        def face():
            rim(pts, [(0.003, -0.05), (0.003, -0.074), (-0.012, -0.078), (-0.022, -0.072), (-0.022, -0.05)], BRASS)
            letters("BAR", (0, -0.058, 0.12), CREAM, 0.20, 0.44, 0.018, FAT, 3, 1.02)
            for s in (-1, 1):
                letters("★", (s * 0.10, -0.058, 0.345), SIGN, 0.05, None, 0.010, "seguisym.ttf")
            with group((-0.02, -0.058, -0.32)):
                turn([(0, 0), (0.075, 0), (0.078, 0.012), (0.068, 0.03), (0.068, 0.20), (0.074, 0.215), (0, 0.215)], "MAT_FnGlassAmber", segs=16).scale = (1, 0.28, 1)
                for x, z, r in ((-0.05, 0.225, 0.036), (0.0, 0.238, 0.042), (0.05, 0.228, 0.036), (-0.066, 0.195, 0.022)):
                    ball(r, (x, 0, z), CREAM, (1, 0.5, 0.8), 10)
                pipe([(0.064, 0, 0.18), (0.135, 0, 0.175), (0.130, 0, 0.05), (0.066, 0, 0.045)], 0.010, CREAM, 0.05, 8, 4)
        both(face)


# --- Neons ---------------------------------------------------------------------
def neon_bar(on):
    """BAR de neó sobre planxa negra ovalada amb doble voltant."""
    pts = rrect(1.05, 0.56, 0.20, 8)
    slab(pts, -0.055, 0.055, BLACK, 0.008)
    rim(pts, [(0.004, -0.02), (0.004, -0.070), (-0.012, -0.070), (-0.012, -0.045)], "MAT_FnChrome")
    neon("BAR", 0.0, -0.13, 0.27, -0.055, lit(on, "Red"), 0.010, 0.10)
    tube(grow(pts, -0.055), -0.088, 0.007, lit(on, "Blue"))
    for a, b in spread(grow(pts, -0.055), 0.42):
        cyl(0.004, 0.036, (a, -0.071, b), STEEL, FACE, 6)
    neon_line([(-0.26, -0.175), (0.26, -0.175)], -0.055, lit(on, "Blue"), 0.007)
    _feed(0.30, -0.36, s=1)


def neon_hotel(on):
    """HOTEL vertical en bandera, amb corona esglaonada i peu punxegut."""
    for z in (1.25, 0.35, -0.75):
        _arms(0.10, 0.40, z, 0.12 if z > 1 else 0)
    half = [(0.0, 1.62), (0.05, 1.62), (0.05, 1.50), (0.12, 1.50), (0.12, 1.38), (0.20, 1.38), (0.20, 1.26), (0.27, 1.26), (0.27, -1.02),
            (0.20, -1.12), (0.10, -1.34), (0.0, -1.42)]
    pts = half[1:-1][::-1] + [(-x, z) for x, z in half[1:-1]]
    pts.insert(len(half) - 2, None)
    pts = [q for q in pts if q] + [(0.0, -1.42)]
    with blade(-0.42, 0):
        slab(pts, -0.07, 0.14, NAVY, 0.006)

        def face():
            rim(pts, [(0.004, -0.06), (0.004, -0.086), (-0.010, -0.086), (-0.010, -0.06)], GOLD, 30)
            for i, c in enumerate("HOTEL"):
                neon(c, 0, 0.83 - i * 0.42, 0.31, -0.07, lit(on, "Red"), 0.0095)
            for s in (-1, 1):
                neon_line([(s * 0.225, 1.18), (s * 0.225, -0.98), (s * 0.165, -1.09), (s * 0.08, -1.27)], -0.07, lit(on, "Yellow"), 0.0065)
            for x, z in ((0.0, 1.56), (0.075, 1.44), (-0.075, 1.44), (0.0, 1.44), (0.15, 1.32), (-0.15, 1.32), (0.05, 1.32), (-0.05, 1.32)):
                letters("★", (x, -0.069, z), SIGN, 0.045, None, 0.008, "seguisym.ttf", 1)
        both(face)


def neon_club(on):
    """CLUB déco: ventall esglaonat de laca negra amb rajos daurats i neó rosa."""
    steps = [(0.80, -0.36), (0.80, 0.02), (0.64, 0.02), (0.64, 0.16), (0.46, 0.16), (0.46, 0.30), (0.26, 0.30), (0.26, 0.42), (0.10, 0.42), (0.10, 0.52)]
    pts = steps + [(-x, z) for x, z in steps[::-1]]
    slab(pts, -0.06, 0.06, "MAT_FnLacquer", 0.004)
    rim(pts, [(0.004, -0.02), (0.004, -0.076), (-0.014, -0.076), (-0.014, -0.05)], GOLD, 30)
    for i in range(9):
        a = pi * (0.14 + 0.72 * i / 8)
        r = min(0.60, (0.44 if abs(i - 4) < 1 else 0.40) + 0.05 * (i % 2)) if 2 < i < 6 else 0.36
        p, q = (cos(a) * 0.20, sin(a) * 0.20 - 0.02), (cos(a) * r * 1.22, sin(a) * r - 0.02)
        n = (sin(a) * 0.012, -cos(a) * 0.012)
        slab([p, (q[0] - n[0], q[1] - n[1]), (q[0] + n[0], q[1] + n[1])], -0.066, 0.010, GOLD)
    ring(0.16, 0.007, (0, -0.0645, -0.02), GOLD, FACE, 28, 6)
    box((1.50, 0.012, 0.012), (0, -0.062, -0.030), GOLD, 0.002)
    neon("CLUB", 0, -0.275, 0.21, -0.06, lit(on, "Pink"), 0.0095, 0.17, 0.04)
    for z in (-0.305, -0.33):
        neon_line([(-0.72, z), (0.72, z)], -0.06, lit(on, "Blue"), 0.0055, 0.03)
    neon_line([(x * 0.72, z - 0.02) for x, z in arc(0, 0.0, 0.30, 0.30, 10, 170, 14)], -0.06, lit(on, "Yellow"), 0.006, 0.045)


def neon_cocktail(on):
    """Copa de còctel amb oliva, bombolles i marc de passamà a la vista."""
    for z in (0.32, -0.05, -0.42):
        box((0.50 if z > 0 else 0.34, 0.012, 0.035), (0.0, -0.020, z), IRON, 0.003)
    for x in (-0.13, 0.13):
        box((0.030, 0.012, 1.02), (x, -0.009, 0.0), IRON, 0.003)
    screws([(-0.13, 0.48), (0.13, 0.48), (-0.13, -0.48), (0.13, -0.48)], -0.015, 0.008)
    w = -0.026
    neon_line([(-0.32, 0.36), (0.32, 0.36), (0.015, 0.0), (0.015, -0.42), (0.17, -0.46), (-0.17, -0.46), (-0.015, -0.42), (-0.015, 0.0), (-0.32, 0.355)], w, lit(on, "Blue"), 0.008, 0.045)
    neon_line([(-0.215, 0.27), (-0.13, 0.285), (-0.05, 0.262), (0.05, 0.282), (0.13, 0.262), (0.215, 0.275)], w, lit(on, "Pink"), 0.007, 0.040)
    neon_line(oval(0.05, 0.062, 14, 0.055, 0.17) + [(0.105, 0.172)], w, lit(on, "Green"), 0.007, 0.055)
    neon_line([(-0.02, 0.10), (0.24, 0.52)], w, lit(on, "Yellow"), 0.0055, 0.078)
    for x, z, r in ((-0.10, 0.46, 0.028), (-0.02, 0.56, 0.036), (-0.19, 0.55, 0.020)):
        ring(r, 0.0055, (x, -0.055, z), lit(on, "Pink"), FACE, 14, 6)
        pipe([(x, -0.055, z - r), (x, -0.022, z - r - 0.012), (-0.13, -0.017, 0.49)], 0.0045, IRON, 0.01, 6, 2)
    _feed(0.0, -0.28)


def neon_arrow(on):
    """Fletxa de fira: caixa vermella corbada, perfil de neó i bombetes."""
    n = 14
    top = arc(-0.55, -0.42, 0.98, 0.98, 95, 32, n)
    low = arc(-0.55, -0.42, 0.72, 0.72, 32, 95, n)
    head = [(0.417, 0.184), (0.375, -0.30), (-0.076, -0.123)]
    pts = (top[:-1] + head + low[1:])[::-1]
    slab(pts, -0.08, 0.08, RED, 0.006)
    rim(pts, [(0.003, -0.05), (0.003, -0.105), (-0.010, -0.105), (-0.010, -0.075)], "MAT_RvPaintYellow", 30)
    tube(grow(pts, -0.040), -0.112, 0.0075, lit(on, "Yellow"), bend=0.03)
    for a, b in spread(arc(-0.55, -0.42, 0.85, 0.85, 90, 30, 14), 0.095, False)[:-1]:
        bulb(a, -0.08, b, 0.019, BULB if on else MILK)
    for a, b in ((0.215, -0.045), (0.285, -0.16), (0.318, 0.045), (0.075, -0.085)):
        bulb(a, -0.08, b, 0.019, BULB if on else MILK)


# --- Espectacles ---------------------------------------------------------------
def cinema():
    """CINE amb marquesina: voladís de tres cares amb bombetes, cartellera de lletres mòbils i rètol a sobre."""
    w, d = 1.75, 1.05
    plan = [(-w, 0.0), (-w * 0.82, -d), (w * 0.82, -d), (w, 0.0)]
    add(L.prism_xy(plan, 0.0, 0.50, mat_name=RED, bevel=0.006))
    for z, h, o in ((-0.028, 0.045, 0.045), (0.484, 0.055, 0.055)):
        big = [(x + (o if x > 0 else -o), y - (o if y else 0.004)) for x, y in plan]
        add(L.prism_xy(big, z, z + h, mat_name=GOLD, bevel=0.004))
    add(L.prism_xy([(x * 0.93, y * 0.92 - 0.02) for x, y in plan], -0.034, -0.024, mat_name="MAT_RvPaintWhite"))
    for i in range(7):
        for j in range(3):
            with group((-1.2 + i * 0.4, -0.22 - j * 0.32, -0.034), (-pi / 2, 0, 0)):
                bulb(0, 0, 0, 0.022)
    for a, b in zip(plan, plan[1:]):
        ln = ((b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2) ** 0.5
        front = abs(b[1] - a[1]) < 1e-6
        rot = 0.0 if front else (1 if a[0] > 0 else -1) * (pi / 2 - 0.293)
        with group(((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 0.255), (0, 0, rot)):
            pw = ln - 0.26
            box((pw, 0.02, 0.29), (0, -0.004, 0), "MAT_RvPaintWhite", 0.003)
            for z in (-0.052, 0.052):
                box((pw, 0.008, 0.008), (0, -0.016, z), STEEL, 0.0)
            for k in range(round((ln - 0.1) / 0.13)):
                x = -ln / 2 + 0.09 + (ln - 0.18) * k / (round((ln - 0.1) / 0.13) - 1)
                for z in (-0.185, 0.187):
                    bulb(x, 0.0, z, 0.018)
            if front:
                letters("LA SOMBRA DEL PUERTO", (-0.02, -0.013, 0.099), BLACK, 0.072, 2.2, 0.006, COND, 1, 1.25)
                letters("HOY · 3 SESIONES", (-0.35, -0.013, 0.0), "MAT_FnPaintRed", 0.072, 1.6, 0.006, COND, 1, 1.25)
                letters("BUTACA 2 PTAS", (0.25, -0.013, -0.099), BLACK, 0.072, 1.6, 0.006, COND, 1, 1.25)
            else:
                letters("CINE GLORIA", (0, -0.013, 0.03), "MAT_FnPaintRed", 0.09, pw * 0.85, 0.006, COND, 1, 1.15)
    # Rètol dret a sobre del voladís.
    prof = [(1.0, 0.53), (1.0, 0.98), (0.84, 0.98), (0.84, 1.10), (0.62, 1.10), (0.62, 1.20), (0.36, 1.20), (0.36, 1.29)]
    pts = prof + [(-x, z) for x, z in prof[::-1]]
    slab(pts, -0.42, 0.14, NAVY, 0.005)
    rim(pts, [(0.004, -0.36), (0.004, -0.442), (-0.018, -0.442), (-0.018, -0.40)], GOLD, 30)
    channel("CINE", (0, -0.418, 0.82), SIGN, CREAM, 0.40, 1.5, 0.07, DECO, 3, 1.12)
    for i in range(5):
        box((0.34 - 0.06 * i, 0.02, 0.012), (0, -0.424, 1.115 + 0.032 * i), GOLD, 0.002)
    for s in (-1, 1):
        for x in (0.45, 0.85):
            bar((s * x, -0.29, 0.92), (s * x, 0.0, 0.92), 0.03, 0.03, IRON)
        pipe([(s * 1.2, -0.95, 0.52), (s * 1.2, -0.004, 1.45)], 0.011, IRON, 0, 8, 1)
        cyl(0.045, 0.012, (s * 1.2, -0.006, 1.45), IRON, FACE, 12)


def _mask(x, z, s, happy, tilt):
    """Màscara de teatre: closca bombada amb ulls i boca retallats."""
    def dome(u, v):
        r2 = (u / 0.125) ** 2 + (v / 0.165) ** 2
        return -0.07 * max(0.0, 1 - r2) ** 0.5
    with group((x, -0.07, z), (0, tilt, 0), s):
        rows = []
        for i in range(8):
            t = i / 8
            k = cos(t * pi / 2)
            rows.append([(0.125 * k * a * (1 - 0.18 * max(0, -b)), -0.07 * sin(t * pi / 2) + 0.004, 0.165 * k * b) for a, b in arc(0, 0, 1, 1, 0, 345, 23)])
        o = loft(rows, "Mascara", GOLD if happy else "MAT_RvAluminium")
        L._shade(o, 60)
        add(o)
        def cut(top, low):
            pts = [(q, top) for q in top] + [(q, low) for q in low[::-1]]
            slab([p for p, _ in pts], 0, 0.004, SHADOW)
            obj = add_last()
            for vert in obj.data.vertices:
                deep = vert.co.y > 0.002
                vert.co.y = dome(vert.co.x, vert.co.z) + (0.008 if deep else -0.0035)
        k = 1 if happy else -1
        for e in (-1, 1):
            c = e * 0.048
            cut(arc(c, 0.035, 0.028, 0.026 if happy else 0.017, 0, 180, 8), arc(c, 0.035, 0.028, 0.008 if happy else -0.010, 0, 180, 8))
            pipe([(c + e * -0.030, dome(c - e * 0.03, 0.07) - 0.003, 0.070 - (0 if happy else -0.016)), (c, dome(c, 0.085) - 0.004, 0.088), (c + e * 0.032, dome(c + e * 0.032, 0.07) - 0.003, 0.070 - (0 if happy else 0.012))], 0.0045, BRASS, 0.03, 6, 3)
        if happy:
            cut(arc(0, -0.045, 0.062, 0.018, 180, 360, 10)[::-1], arc(0, -0.045, 0.062, 0.058, 180, 360, 10)[::-1])
        else:
            cut(arc(0, -0.105, 0.052, 0.050, 0, 180, 10), arc(0, -0.105, 0.052, 0.016, 0, 180, 10))
        pipe([(0, dome(0, 0.05) + 0.004, 0.06), (0, dome(0, 0) - 0.022, -0.004), (0, dome(0, -0.02) + 0.004, -0.022)], 0.010, GOLD if happy else "MAT_RvAluminium", 0.02, 8, 3)


def add_last():
    from furn_lib import P
    return P[-1]


def theatre():
    """TEATRO: arc de fusta fosca amb motllura daurada, màscares i cintes."""
    pts = [(-1.25, -0.30), (1.25, -0.30), (1.25, 0.08)] + arc(0, 0.08, 1.12, 0.50, 0, 180, 24) + [(-1.25, 0.08)]
    slab(pts, -0.07, 0.07, RED, 0.004)
    rim(pts, [(0.03, -0.004), (0.03, -0.07), (0.012, -0.095), (-0.012, -0.090), (-0.030, -0.076), (-0.030, -0.06)], GILT, 45)
    rim(grow(pts, -0.065), [(0.004, -0.066), (0.004, -0.076), (-0.004, -0.076), (-0.004, -0.066)], GILT, 30)
    channel("TEATRO", (0, -0.068, -0.08), BRONZE, SIGN, 0.24, 1.9, 0.035, ROMAN, 3, 1.12)
    _mask(-0.12, 0.33, 0.95, True, -0.16)
    _mask(0.14, 0.29, 0.95, False, 0.20)
    for s in (-1, 1):
        pipe([(s * 0.20, -0.075, 0.42), (s * 0.40, -0.085, 0.36), (s * 0.52, -0.075, 0.26), (s * 0.70, -0.085, 0.26), (s * 0.84, -0.075, 0.16)], 0.011, GILT, 0.08, 6, 4, 0.004)
        pipe([(s * 0.22, -0.075, 0.30), (s * 0.38, -0.082, 0.24), (s * 0.50, -0.075, 0.18), (s * 0.60, -0.082, 0.17)], 0.009, GILT, 0.06, 6, 4, 0.003)


def bank():
    """BANCO déco: faixa de marbre negre amb estries de bronze, lletres i medalló de l'abella."""
    box((3.0, 0.06, 0.56), (0, -0.030, 0), "MAT_RvMarbleGreen", 0.004)
    for z, h, d in ((0.300, 0.050, 0.10), (-0.300, 0.050, 0.10), (0.336, 0.030, 0.075), (-0.336, 0.030, 0.075)):
        box((3.06 if d > 0.09 else 2.96, d, h), (0, -d / 2, z), BRONZE, 0.006)
    for s in (-1, 1):
        for i in range(6):
            h = 0.50 - 0.055 * abs(i - 2.5) * 1.2
            box((0.030, 0.045 - 0.004 * abs(i - 2.5), h), (s * (1.12 + i * 0.056), -0.075, 0), BRASS, 0.005)
    channel("BANCO", (0.13, -0.058, 0), BRONZE, SIGN, 0.30, 1.55, 0.040, DECO, 3, 1.15)
    with group((-0.90, -0.058, 0)):
        turn([(0, 0), (0.155, 0), (0.155, 0.018), (0.140, 0.026), (0.132, 0.018), (0, 0.018)], BRASS, (0, 0.003, 0), FACE, 32)
        for i, (r, z) in enumerate(((0.020, 0.062), (0.030, 0.030), (0.030, 0.002), (0.025, -0.026), (0.016, -0.050))):
            ball(r, (0, -0.020, z), BRONZE, (1, 0.6, 0.72), 12)
        for s in (-1, 1):
            for a, ln in ((0.5, 0.10), (-0.25, 0.075)):
                slab([(s * (0.018 + ln * t * cos(a) - sin(a) * w), 0.030 + ln * t * sin(a) + cos(a) * w) for t, w in ((0, 0), (0.4, 0.017), (0.8, 0.020), (1, 0.004), (0.8, -0.012), (0.35, -0.010))], -0.023, 0.007, BRONZE)
            pipe([(s * 0.008, -0.022, 0.074), (s * 0.018, -0.024, 0.092), (s * 0.034, -0.02, 0.100)], 0.0022, BRONZE, 0.01, 5, 2)


def casino():
    """CASINO: sol daurat amb rajos esglaonats, bombetes i pals de la baralla."""
    fan = arc(0, -0.16, 1.02, 0.86, 0, 180, 30)
    slab(fan, -0.05, 0.05, "MAT_FnLacquer", 0.004)
    rim(fan, [(0.012, -0.004), (0.012, -0.078), (-0.020, -0.078), (-0.020, -0.045)], GOLD, 40)
    for i in range(13):
        a = pi * (i + 0.5) / 13
        r = 0.90 if i % 2 == 0 else 0.72
        pts = [(cos(a + da) * k * 1.0, -0.16 + sin(a + da) * k * 0.86) for da, k in ((-0.05, 0.40), (-0.075, r - 0.05), (0, r), (0.075, r - 0.05), (0.05, 0.40))]
        slab(pts, -0.062 - 0.006 * (i % 2), 0.020, GOLD, 0.003)
    disc = arc(0, -0.150, 0.36, 0.33, 0, 180, 20)
    slab(disc, -0.0770, 0.04, RED, 0.004)
    rim(disc, [(0.010, -0.05), (0.010, -0.092), (-0.010, -0.092), (-0.010, -0.07)], GOLD)
    for ch, x, z, m in (("♠", -0.20, -0.055, BLACK), ("♥", -0.075, 0.045, "MAT_RvPlasticRed"), ("♣", 0.075, 0.045, BLACK), ("♦", 0.20, -0.055, "MAT_RvPlasticRed")):
        cyl(0.052, 0.012, (x, -0.081, z), CREAM, FACE, 20, 0.002)
        letters(ch, (x, -0.0855, z), m, 0.040, None, 0.008, "seguisym.ttf", 3)
    box((2.30, 0.118, 0.34), (0, -0.061, -0.33), "MAT_FnLacquer", 0.006)
    for z in (-0.155, -0.505):
        box((2.36, 0.141, 0.028), (0, -0.0745, z), GOLD, 0.006)
    channel("CASINO", (0, -0.118, -0.33), SIGN, CREAM, 0.21, 1.75, 0.045, DECO, 3, 1.18)
    for s in (-1, 1):
        for k in range(3):
            box((0.022, 0.03, 0.26 - k * 0.05), (s * (1.09 - k * 0.045), -0.125, -0.33), GOLD, 0.004)
    for a, b in spread(arc(0, -0.16, 0.96, 0.80, 6, 174, 30), 0.135, False):
        bulb(a, -0.052, b, 0.017)
    for i in range(16):
        bulb(-1.10 + i * 2.2 / 15, -0.145, -0.155, 0.013)


W, T = "paret", ["carrer", "façana", "botiga"]
NIGHT = ["carrer", "façana", "neó", "nit"]
ASSETS = {}
for _on, _suf, _txt in ((True, "", "encès"), (False, "Off", "apagat")):
    ASSETS.update({
        "RV_SignPharmacyCross" + _suf: (lambda o=_on: pharmacy(o), "Creu de farmàcia en bandera, neó " + _txt, W, NIGHT + ["farmàcia"]),
        "RV_NeonBar" + _suf: (lambda o=_on: neon_bar(o), "Rètol BAR de neó, " + _txt, W, NIGHT + ["bar"]),
        "RV_NeonHotel" + _suf: (lambda o=_on: neon_hotel(o), "HOTEL vertical en bandera de 3 m, neó " + _txt, W, NIGHT + ["hotel", "motel"]),
        "RV_NeonClub" + _suf: (lambda o=_on: neon_club(o), "CLUB déco amb ventall daurat, neó " + _txt, W, NIGHT + ["club", "déco"]),
        "RV_NeonCocktail" + _suf: (lambda o=_on: neon_cocktail(o), "Copa de còctel de neó, " + _txt, W, NIGHT + ["bar", "club"]),
        "RV_NeonArrow" + _suf: (lambda o=_on: neon_arrow(o), "Fletxa corbada amb neó i bombetes, " + _txt, W, NIGHT + ["fira", "motel"]),
    })
ASSETS.update({
    "RV_SignBarBlade": (bar_blade, "Bandera de BAR esmaltada amb gerra de cervesa", W, T + ["bar"]),
    "RV_SignCineMarquee": (cinema, "CINE amb marquesina, bombetes i cartellera (z = 0 a la base del voladís)", W, ["carrer", "façana", "cinema", "déco", "nit"]),
    "RV_SignTeatro": (theatre, "TEATRO en arc amb màscares daurades", W, ["carrer", "façana", "teatre", "déco"]),
    "RV_SignBanco": (bank, "BANCO déco de marbre verd i bronze amb medalló de l'abella", W, ["carrer", "façana", "banc", "déco"]),
    "RV_SignCasino": (casino, "CASINO amb sol daurat, bombetes i pals de la baralla", W, ["carrer", "façana", "casino", "déco", "nit"]),
})
