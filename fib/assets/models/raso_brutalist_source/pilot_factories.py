"""Les tres naus del polígon d'El Raso. Davant cap a -Y; Godot les gira 180°.

Totes comparteixen planta (30 x 20 m), moll al mig (x = 0), porta d'oficines a
x = +11,5 i faixa de rètol a z = 10,2: `raso_world.gd` hi posa la porta, el moll
i el nom. La silueta, en canvi, és diferent a cada una.
"""
from math import pi, sin
from random import Random

import mansion_builder_lib as L
from mansion_builder_lib import bar3, box, cylinder, lathe
from pilot_car import loft
from pilot_facade import arch, building, fbox, finish, wall, window
from pilot_houses import _debris, _jag, downpipe
from pilot_props import tube

BRICK, RAW, BOARD, DARK = "MAT_CivicBrick", "MAT_TrimConcrete", "MAT_BoardConcrete", "MAT_Charcoal"
STEEL, SHEET, RUST, IRON = "MAT_Iron", "MAT_SheetRusty", "MAT_Rust", "MAT_Iron"
OFFICE_X = 11.5
DOCK = (0.0, 3.4, 7.2, 6.8)
OFFICE = (OFFICE_X, 1.58, 2.3, 3.16)


def _naus():
    """Llista de peces d'una nau: murs molt grans, amb menys oclusió als racons."""
    p = building()
    L.AO_MIN_VALUE = 0.88
    return p


def corrugated(p, a, b, c, d, wave=0.045, pitch=0.42, mat=SHEET):
    """Xapa ondulada: `a`-`b` és la vora de baix i `d`-`c`, la de dalt."""
    length = sum((b[k] - a[k]) ** 2 for k in range(3)) ** 0.5
    n = max(4, int(length / pitch) * 2)

    def ring(p0, p1):
        up = [tuple(p0[k] + (p1[k] - p0[k]) * i / n + (wave * (i % 2) if k == 2 else 0) for k in range(3)) for i in range(n + 1)]
        return up + [(q[0], q[1], q[2] - 0.05 - wave) for q in (p1, p0)]
    p.append(loft([ring(a, b), ring(d, c)], "Xapa", mat))


def sash(p, face, u, z, w, h, o, cols, rows, broken=0, seed=0):
    """Finestral de ferro amb alguna fulla sense vidre o tapada."""
    window(p, face, u, z, w, h, o, frame=IRON, cols=cols, rows=rows, sill=BOARD, bar=0.05)
    rng = Random(seed)
    for _ in range(broken):
        i, k = rng.randrange(cols), rng.randrange(rows)
        cu, cz = u - w / 2 + w * (i + 0.5) / cols, z - h / 2 + h * (k + 0.5) / rows
        p.append(fbox(face, cu, o + 0.016, cz, w / cols - 0.05, 0.014, h / rows - 0.05, rng.choice((DARK, "MAT_ShutterWood", SHEET)), 0.0))


def _dock(p, o):
    """Moll: persiana de planxa mig pujada, llinda i topalls."""
    u, z, w, h = DOCK
    p.append(fbox("s", u, o - 0.40, z, w, 0.04, h, DARK, 0.0))
    front, n = [], 34
    bottom = 2.25
    for i in range(n):
        zz = z + h / 2 - (z + h / 2 - bottom) * i / n
        front += [(o - 0.27, zz), (o - 0.22, zz - 0.06)]
    front.append((o - 0.27, bottom))
    ring = front + [(o - 0.31, bottom), (o - 0.31, z + h / 2)]
    p.append(loft([[(x, -a, b) for a, b in ring] for x in (u - w / 2 + 0.06, u + w / 2 - 0.06)], "Persiana", SHEET))
    p.append(fbox("s", u, o - 0.25, bottom - 0.05, w - 0.14, 0.12, 0.14, RUST, 0.01))
    for s in (-1, 1):
        p.append(fbox("s", s * (w / 2 + 0.02), o - 0.12, z, 0.16, 0.34, h, STEEL, 0.01))
        p.append(fbox("s", s * (w / 2 + 0.55), o + 0.10, 0.75, 0.34, 0.30, 1.5, BOARD, 0.03))
    p.append(fbox("s", u, o + 0.02, z + h / 2 + 0.22, w + 1.3, 0.36, 0.50, BOARD, 0.025))
    # Marquesina de xapa penjada amb tirants
    zc = z + h / 2 + 0.36
    corrugated(p, (-4.3, -o - 2.3, zc - 0.10), (4.3, -o - 2.3, zc - 0.10), (4.3, -o - 0.05, zc + 0.28), (-4.3, -o - 0.05, zc + 0.28))
    p.append(bar3((-4.3, -o - 2.25, zc - 0.22), (4.3, -o - 2.25, zc - 0.22), 0.10, 0.14, STEEL, 0.008))
    for x in (-4.1, 0.0, 4.1):
        p.append(bar3((x, -o - 2.2, zc - 0.2), (x, -o - 0.05, zc + 0.12), 0.08, 0.12, STEEL, 0.008))
        p.append(bar3((x, -o - 2.0, zc), (x, -o - 0.02, zc + 1.35), 0.03, 0.03, STEEL, 0.0))


def _office(p, o, back=9.68):
    """Portal d'oficines: nínxol fosc, brancals i llosa."""
    u = OFFICE_X
    p.append(fbox("s", u, o - 0.05, 1.58, 2.28, 0.10, 3.14, DARK, 0.0))
    for s in (-1, 1):
        p.append(fbox("s", u + s * 1.26, (back + o + 0.56) / 2, 1.62, 0.26, o + 0.56 - back, 3.24, BOARD, 0.02))
    p.append(fbox("s", u, (back + o + 0.60) / 2, 3.32, 2.90, o + 0.60 - back, 0.28, BOARD, 0.02))
    p.append(loft([[(x, -o + 0.05, 3.52), (x, -o - 1.35, 3.60), (x, -o - 1.35, 3.70), (x, -o + 0.05, 3.76)] for x in (u - 1.6, u + 1.6)], "Llosa", RAW))
    p.append(fbox("s", u, o + 0.90, 3.57, 0.40, 0.20, 0.10, "MAT_LampWarm", 0.02))


def _band(p, o, w=16.4):
    p.append(fbox("s", 0, o + 0.22, 10.2, w, 0.56, 1.6, BOARD, 0.025))
    for s in (-1, 1):
        p.append(fbox("s", 0, o + 0.26, 10.2 + s * 0.86, w + 0.3, 0.66, 0.13, RAW, 0.02))


def _base(p, half_x=15.0, half_y=9.8):
    """Sòcol de formigó de tot el volt, obert al moll i a la porta."""
    for u0, u1 in ((-half_x - 0.12, -3.75), (3.75, OFFICE_X - 1.40), (OFFICE_X + 1.40, half_x + 0.12)):
        p.append(fbox("s", (u0 + u1) / 2, half_y + 0.02, 0.55, u1 - u0, 0.30, 1.1, RAW, 0.025))
    p.append(fbox("n", 0, half_y + 0.02, 0.55, half_x * 2 + 0.24, 0.30, 1.1, RAW, 0.025))
    for face in "we":
        p.append(fbox(face, 0, half_x - 0.02, 0.55, half_y * 2, 0.30, 1.1, RAW, 0.025))


def _pilaster(p, face, u, o, z1, w=0.62, mat=BRICK):
    p.append(fbox(face, u, o + 0.10, z1 / 2 + 0.5, w, 0.34, z1 - 1.0, mat, 0.02))
    p.append(fbox(face, u, o + 0.12, z1 + 0.02, w + 0.16, 0.44, 0.18, BOARD, 0.02))


def _sawtooth(p, z, x0, x1, count, rise, skip=()):
    """Dents de serra: vessant de xapa i claraboia vertical."""
    bay = (x1 - x0) / count
    for i in range(count):
        a, b = x0 + bay * i, x0 + bay * (i + 1)
        if i in skip:
            continue
        corrugated(p, (a, -9.7, z + 0.02), (a, 9.7, z + 0.02), (b, 9.7, z + rise), (b, -9.7, z + rise))
        p.append(box((0.03, 18.9, rise - 0.34), (b - 0.12, 0, z + rise / 2 - 0.08), mat_name="MAT_GlassWindow", bevel=0.0))
        for k in range(9):
            p.append(box((0.10, 0.07, rise - 0.16), (b - 0.08, -9.4 + k * 2.35, z + rise / 2 - 0.1), mat_name=IRON, bevel=0.0))
        p.append(bar3((b - 0.06, -9.7, z + rise - 0.10), (b - 0.06, 9.7, z + rise - 0.10), 0.16, 0.20, STEEL, 0.0))


def _teeth(x0, x1, count, rise):
    bay = (x1 - x0) / count

    def top(u):
        t = min(max((u - x0) / bay, 0.0), count)
        k = min(int(t + 1e-6), count - 1)
        f = t - k
        return rise * min(1.0, max(0.0, f / 0.985 if f < 0.985 else (1 - f) / 0.015))
    marks = [x0 + bay * i for i in range(1, count)] + [x0 + bay * (i + 0.985) for i in range(count)]
    return top, marks


def _side_windows(p, face, o, z, h, seed, broken=2):
    us = (-6.6, -2.2, 2.2, 6.6)
    for i, u in enumerate(us):
        sash(p, face, u, z, 2.5, h, o - 0.26, 4, 5, broken, seed + i)
    return [(u, z, 2.5, h) for u in us]


def cannery():
    """Conserves del Mar: dents de serra a la vista i finestrals amb arc."""
    p = _naus()
    o, rise, zt = 9.8, 2.3, 11.55
    top, marks = _teeth(-15.0, 15.0, 5, rise)
    low = [(-11.6, 2.9, 2.6, 2.9), (-7.0, 2.9, 2.6, 2.9), (6.9, 2.9, 2.6, 2.9)]
    high = [(-11.6, 7.0, 2.6, 2.7), (-7.0, 7.0, 2.6, 2.7), (6.9, 7.0, 2.6, 2.7), (11.5, 7.0, 2.6, 2.7)]
    p.append(wall("s", -15.0, 15.0, 0.0, zt, o - 0.45, o, BRICK, [DOCK, OFFICE] + low + high, top, 0.02, marks))
    for i, (u, z, w, h) in enumerate(low + high):
        sash(p, "s", u, z, w, h, o - 0.26, 4, 4, 2, i)
        arch(p, "s", u, z + h / 2 - 0.34, w, 0.33, o - 0.45, o, BRICK, 5)
        p.append(fbox("s", u, o + 0.03, z + h / 2 + 0.12, 0.34, 0.16, 0.50, BOARD, 0.02))
    back_top, back_marks = _teeth(-15.0, 15.0, 5, rise)
    p.append(wall("n", -15.0, 15.0, 0.0, zt, o - 0.45, o, BRICK, (), back_top, 0.02, back_marks))
    for face in "we":
        holes = _side_windows(p, face, 15.0, 6.4, 5.2, 20 if face == "w" else 40)
        p.append(wall(face, -9.75, 9.75, 0.0, zt if face == "w" else zt + rise - 0.1, 14.55, 15.0, BRICK, holes, bevel=0.02))
        for u in (-9.1, -4.4, 0.0, 4.4, 9.1):
            _pilaster(p, face, u, 15.0, 11.2)
    for u in (-14.6, -9.3, -4.75, 4.75, 9.2, 14.6):
        _pilaster(p, "s", u, o, 9.0 if abs(u) < 9.25 else 11.2)
        _pilaster(p, "n", u, o, 11.2)
    for s, y in (("s", o), ("n", o)):
        bay = 6.0
        for i in range(5):
            a = -15.0 + bay * i
            p.append(bar3((a, -y + 0.2 if s == "s" else y - 0.2, zt + 0.12), (a + bay - 0.1, -y + 0.2 if s == "s" else y - 0.2, zt + rise + 0.10), 0.60, 0.15, BOARD, 0.02))
    _sawtooth(p, zt, -14.9, 15.0, 5, rise)
    _band(p, o)
    _base(p)
    _dock(p, o)
    _office(p, o)
    # Conductes de vapor i dipòsit de salmorra a la coberta
    for x, h in ((-8.4, 2.6), (-2.6, 2.1)):
        p.append(cylinder(0.32, h, (x, 3.0, zt + 1.2 + h / 2), mat_name="MAT_DownpipeZinc", segments=14, bevel=0.0))
        p.append(lathe([(0.0, 0.42), (0.58, 0.10), (0.58, 0.04), (0.0, 0.0)], RUST, 14, (x, 3.0, zt + 1.35 + h)))
    p.append(tube([(-14.0, -o - 0.32, 11.0), (-14.0, -o - 0.32, 5.2), (-13.6, -o - 0.32, 4.7), (-9.3, -o - 0.32, 4.7), (-9.3, -o - 0.32, 1.2)], 0.11, RUST, 4, 10))
    for u in (-13.2, 13.9):
        downpipe(p, "s", u, o, 11.0)
    return finish(p, "RB_FactoryCannery")


def foundry():
    """Hierros del Mar: nau central alta amb llanterna i dues naus laterals."""
    p = _naus()
    o, half, eave, rise = 9.8, 8.6, 11.3, 2.6

    def gable(u):
        return rise * (1 - abs(u) / half) - 0.05
    tall_w = [(-6.2, 6.3, 1.7, 5.6), (6.2, 6.3, 1.7, 5.6)]
    p.append(wall("s", -half, half, 0.0, eave, o - 0.45, o, BRICK, [DOCK] + tall_w, gable, 0.02))
    p.append(wall("n", -half, half, 0.0, eave, o - 0.45, o, BRICK, [(x, 6.5, 2.0, 6.0) for x in (-5, 0, 5)], gable, 0.02))
    for i, h in enumerate(tall_w):
        sash(p, "s", *h, o - 0.26, 3, 7, 3, 60 + i)
        arch(p, "s", h[0], h[1] + h[3] / 2 - 0.5, h[2], 0.49, o - 0.45, o, BRICK, 6)
    for i, x in enumerate((-5, 0, 5)):
        sash(p, "n", x, 6.5, 2.0, 6.0, o - 0.26, 3, 6, 2, 70 + i)
    for s in (-1, 1):
        # Vessants, amb la llanterna de ventilació al carener
        zr = eave + rise * (1 - 2.0 / half)
        a = [(s * (half + 0.35), -o - 0.3, eave - 0.10), (s * (half + 0.35), o + 0.3, eave - 0.10), (s * 2.0, o + 0.3, zr), (s * 2.0, -o - 0.3, zr)]
        corrugated(p, *a)
        p.append(box((0.05, 15.6, 1.0), (s * 2.0, 0, zr + 0.52), mat_name="MAT_GlassWindow", bevel=0.0))
        for k in range(8):
            p.append(box((0.12, 0.09, 1.1), (s * 2.02, -7.75 + k * 2.21, zr + 0.52), mat_name=IRON, bevel=0.0))
        corrugated(p, (s * 2.5, -8.2, zr + 1.0), (s * 2.5, 8.2, zr + 1.0), (0.0, 8.2, zr + 1.75), (0.0, -8.2, zr + 1.75))
        for y in (-o + 0.2, o - 0.2):
            p.append(bar3((s * (half + 0.1), y, eave + 0.10), (0, y, eave + rise + 0.12), 0.62, 0.18, BOARD, 0.02))
        # Paret alta de la nau per sobre de les laterals
        face = "e" if s > 0 else "w"
        clear = [(y, 9.75, 2.6, 1.5) for y in (-6.6, -2.2, 2.2, 6.6)]
        p.append(wall(face, -9.75, 9.75, 7.0, eave, half - 0.45, half, BRICK, clear, bevel=0.02))
        for i, h in enumerate(clear):
            sash(p, face, *h, half - 0.26, 4, 2, 1, 80 + i)
        # Naus laterals: parets baixes i un sol vessant
        lo, hi = (half - 0.05, 15.0) if s > 0 else (-15.0, -half + 0.05)
        slope = lambda u, s=s: 2.0 * (15.0 - abs(u)) / (15.0 - half)
        front = [OFFICE, (11.6, 5.3, 2.8, 1.9)] if s > 0 else [(-13.0, 3.3, 1.9, 3.4), (-10.2, 3.3, 1.9, 3.4)]
        p.append(wall("s", lo, hi, 0.0, 6.45, o - 0.85, o - 0.40, BRICK, front, slope, 0.02, ()))
        p.append(wall("n", lo, hi, 0.0, 6.45, o - 0.85, o - 0.40, BRICK, (), slope, 0.02, ()))
        for i, h in enumerate(front[1:] if s > 0 else front):
            sash(p, "s", *h, o - 0.66, 4 if s > 0 else 3, 3 if s > 0 else 5, 1, 90 + i)
        side = [(y, 3.6, 2.5, 3.6) for y in (-6.6, -2.2, 2.2, 6.6)]
        p.append(wall(face, -9.38, 9.38, 0.0, 6.45, 14.55, 15.0, BRICK, side, bevel=0.02))
        for i, h in enumerate(side):
            sash(p, face, *h, 14.74, 4, 5, 2, 100 + i + 10 * s)
        corrugated(p, (s * 15.4, -9.7, 6.42), (s * 15.4, 9.7, 6.42), (s * (half - 0.02), 9.7, 8.62), (s * (half - 0.02), -9.7, 8.62))
        for y in (-9.0, -4.4, 0.0, 4.4, 9.0):
            _pilaster(p, face, y, 15.0, 6.1)
        # Muntants de ferro amb creus a la façana
        p.append(fbox("s", s * 8.35, o + 0.10, 5.7, 0.42, 0.36, 11.4, STEEL, 0.01))
    p.append(fbox("s", 0, o + 0.16, 10.2 + 1.02, 17.4, 0.30, 0.20, RAW, 0.02))
    _band(p, o, 16.0)
    # Ull rodó i biga-grua que surt del frontó
    p.append(cylinder(0.62, 0.20, (0, -o - 0.02, 12.45), (pi / 2, 0, 0), BOARD, 24, 0.03))
    p.append(cylinder(0.46, 0.24, (0, -o - 0.02, 12.45), (pi / 2, 0, 0), DARK, 20))
    for u0, u1 in ((-15.12, -8.6), (8.6, OFFICE_X - 1.40), (OFFICE_X + 1.40, 15.12)):
        p.append(fbox("s", (u0 + u1) / 2, o - 0.38, 0.55, u1 - u0, 0.30, 1.1, RAW, 0.025))
    for s in (-1, 1):
        p.append(fbox("s", s * 6.2, o + 0.02, 0.55, 4.9, 0.30, 1.1, RAW, 0.025))
    p.append(fbox("n", 0, o - 0.38, 0.55, 30.24, 0.36, 1.1, RAW, 0.025))
    for face in "we":
        p.append(fbox(face, 0, 14.98, 0.55, 19.0, 0.30, 1.1, RAW, 0.025))
    _dock(p, o)
    _office(p, o, 9.2)
    for x in (-12.4, 12.6):
        p.append(cylinder(0.42, 3.2, (x, 4.0, 8.6), mat_name=RUST, segments=16, bevel=0.0))
        p.append(lathe([(0.0, 0.5), (0.7, 0.12), (0.7, 0.05), (0.0, 0.0)], RUST, 16, (x, 4.0, 10.25)))
    downpipe(p, "s", -8.95, o - 0.40, 7.8)
    return finish(p, "RB_FactoryFoundry")


def mill():
    """Textiles Ruiz: dues dents ensorrades, parets trencades i runa a dins."""
    p = _naus()
    o, rise, zt = 9.8, 2.3, 11.55
    top, marks = _teeth(-15.0, 15.0, 5, rise)
    jag, jag_marks = _jag(6, 0.0, 1.0, (3.0, 15.0))

    def front_top(u):
        if u <= 3.0:
            return top(u)
        return -3.4 * sin(min(1.0, (u - 3.0) / 5.0) * pi / 2) * (1.0 if u < 10.5 else max(0.45, 1 - (u - 10.5) * 0.16)) + 1.1 * jag(u)
    low = [(-11.6, 2.9, 2.6, 2.9), (-7.0, 2.9, 2.6, 2.9), (6.9, 2.9, 2.6, 2.9)]
    high = [(-11.6, 6.4, 2.6, 1.9), (-7.0, 6.4, 2.6, 1.9), (6.9, 6.4, 2.6, 1.9), (11.5, 6.2, 2.6, 1.6)]
    left = [m for m in marks if m < 3.0]
    p.append(wall("s", -15.0, 15.0, 0.0, zt, o - 0.45, o, BRICK, [DOCK, OFFICE] + low + high, front_top, 0.02, left + jag_marks + [3.0]))
    for i, (u, z, w, h) in enumerate(low + high):
        if u < 0 or z < 4:
            sash(p, "s", u, z, w, h, o - 0.26, 4, 4 if h > 2 else 3, 4, 7 + i)
        else:
            # Sense vidres: només el marc rovellat i un parell de barres
            for s in (-1, 1):
                p.append(fbox("s", u + s * (w / 2 - 0.03), o - 0.24, z, 0.06, 0.06, h, RUST, 0.0))
            p.append(fbox("s", u - 0.3, o - 0.24, z, 0.05, 0.05, h, RUST, 0.0))
            p.append(fbox("s", u, o + 0.02, z - h / 2 - 0.03, w + 0.2, 0.40, 0.10, BOARD, 0.02))
        arch(p, "s", u, z + h / 2 - 0.32, w, 0.31, o - 0.45, o, BRICK, 5)
    p.append(wall("n", -15.0, 15.0, 0.0, zt, o - 0.45, o, BRICK, (), lambda u: top(u) if u <= 3.0 else -2.4 + 1.6 * jag(u), 0.02, left + jag_marks + [3.0]))
    holes = _side_windows(p, "w", 15.0, 6.4, 5.2, 120, 4)
    p.append(wall("w", -9.75, 9.75, 0.0, zt, 14.55, 15.0, BRICK, holes, bevel=0.02))
    jag_e, marks_e = _jag(17, 0.0, 2.2, (-9.75, 9.75))
    bare = [(u, 5.4, 2.5, 3.6) for u in (-6.6, -2.2, 2.2, 6.6)]
    p.append(wall("e", -9.75, 9.75, 0.0, 7.6, 14.55, 15.0, BRICK, bare, jag_e, 0.02, marks_e))
    for i, (u, z, w, h) in enumerate(bare):
        if i % 2:
            sash(p, "e", u, z, w, h, 14.74, 4, 4, 5, 140 + i)
        else:
            p.append(fbox("e", u, 15.02, z - h / 2 - 0.03, w + 0.2, 0.40, 0.10, BOARD, 0.02))
    for u in (-9.1, -4.4, 0.0, 4.4, 9.1):
        _pilaster(p, "w", u, 15.0, 11.2)
        p.append(fbox("e", u, 15.10, 4.3, 0.62, 0.34, 6.6, BRICK, 0.02))
    for u in (-14.6, -9.3, -4.75):
        _pilaster(p, "s", u, o, 11.2 if u < -10 else 9.0)
        _pilaster(p, "n", u, o, 11.2)
    for u, z in ((4.75, 7.6), (9.2, 6.7), (14.6, 8.2)):
        p.append(fbox("s", u, o + 0.10, z / 2 + 0.5, 0.62, 0.34, z - 1.0, BRICK, 0.02))
    # Envà interior on s'acaba la coberta sencera
    p.append(wall("e", -9.3, 9.3, 0.0, zt - 0.1, 2.75, 3.0, "MAT_RuinPlaster", [(-4.0, 1.6, 2.0, 3.2), (3.0, 7.5, 3.0, 2.0)], bevel=0.02))
    p.append(fbox("e", -4.0, 2.80, 1.6, 2.0, 0.04, 3.2, DARK, 0.0))
    p.append(fbox("e", 3.0, 2.80, 7.5, 3.0, 0.04, 2.0, DARK, 0.0))
    _sawtooth(p, zt, -14.9, 15.0, 5, rise, (3, 4))
    for x0, y in ((-15.0, -o + 0.2), (-15.0, o - 0.2)):
        for i in range(3):
            a = x0 + 6.0 * i
            p.append(bar3((a, y, zt + 0.12), (a + 5.9, y, zt + rise + 0.10), 0.60, 0.15, BOARD, 0.02))
    # Encavallades: una aguanta, les altres pengen
    for y, tip, z1 in ((-7.4, 14.3, 10.7), (-4.6, 8.6, 8.4), (-1.6, 12.2, 9.4), (1.6, 7.2, 9.8), (4.8, 13.6, 7.3), (7.6, 9.4, 9.0)):
        p.append(bar3((2.9, y, 11.4), (tip, y + 0.2, z1), 0.16, 0.30, RUST, 0.01))
        p.append(bar3((2.9, y, 12.9), (2.9 + (tip - 2.9) * 0.62, y + 0.1, 11.4 + (z1 - 11.4) * 0.62), 0.12, 0.18, RUST, 0.01))
    p.append(bar3((5.2, -8.6, 11.0), (5.4, 8.4, 9.9), 0.14, 0.22, RUST, 0.01))
    corrugated(p, (4.2, 5.0, 0.6), (4.6, 8.6, 0.8), (8.6, 8.2, 5.4), (8.2, 4.6, 5.0))
    corrugated(p, (10.2, -6.8, 0.5), (10.6, -3.0, 0.4), (13.6, -3.4, 3.6), (13.2, -7.0, 3.9))
    for x, y, r, h, seed in ((7.2, -4.6, 3.6, 2.6, 2), (11.4, 3.2, 3.3, 2.1, 8)):
        _debris(p, x, y, r, h, seed, 9)
    _band(p, o, 16.4)
    _base(p)
    _dock(p, o)
    _office(p, o)
    downpipe(p, "s", -13.2, o, 11.0)
    return finish(p, "RB_FactoryMill")


def stack():
    """Xemeneia de totxo rodona que s'aprima, amb cèrcols i corona."""
    p = _naus()
    p.append(box((3.2, 3.2, 2.2), (0, 0, 1.1), mat_name=BRICK, bevel=0.03, segs=1))
    p.append(box((3.5, 3.5, 0.5), (0, 0, 0.25), mat_name=RAW, bevel=0.03, segs=1))
    p.append(box((3.45, 3.45, 0.22), (0, 0, 2.3), mat_name=BOARD, bevel=0.03, segs=1))
    prof = [(1.42, 2.35), (1.36, 2.6)] + [(1.36 - 0.42 * i / 8, 2.6 + 14.6 * i / 8) for i in range(1, 9)]
    prof += [(1.06, 17.35), (1.06, 17.6), (1.18, 17.75), (1.18, 18.3), (0.98, 18.42), (0.72, 18.42), (0.72, 17.0), (0.0, 17.0)]
    p.append(lathe([(0.0, 2.35)] + prof, BRICK, 28))
    for i in range(6):
        z = 4.4 + i * 2.2
        r = 1.36 - 0.42 * (z - 2.6) / 14.6
        p.append(cylinder(r + 0.025, 0.09, (0, 0, z), mat_name=RUST, segments=28, bevel=0.0))
    for i in range(34):
        z = 2.8 + i * 0.42
        r = 1.36 - 0.42 * (z - 2.6) / 14.6
        p.append(box((0.42, 0.025, 0.025), (0, -r - 0.16, z), mat_name=RUST, bevel=0.0))
        if i % 4 == 0:
            for s in (-1, 1):
                p.append(box((0.025, 0.2, 0.025), (s * 0.2, -r - 0.07, z), mat_name=RUST, bevel=0.0))
    p.append(box((0.9, 0.2, 1.1), (0, -1.55, 0.95), mat_name=RUST, bevel=0.02, segs=1))
    p.append(cylinder(0.02, 1.6, (0.8, 0, 19.1), mat_name=IRON, segments=6))
    return finish(p, "RB_FactoryStack")


ASSETS = {"RB_FactoryCannery": cannery, "RB_FactoryFoundry": foundry, "RB_FactoryMill": mill, "RB_FactoryStack": stack}
