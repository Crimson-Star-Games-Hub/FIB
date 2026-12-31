"""La Estación: edificis i indústria de maó i ferro.

Totes les peces miren a -Y i, si toquen la via, la via corre al llarg de X amb el cap
del carril a 0,42 m (vegeu `kit_trenes.RAIL_TOP`).
"""
from city_parts import *  # noqa: F401,F403

BRICK, SOOTY = "MAT_KcBrickIndustrial", "MAT_KcBrickSooty"
CAST, SHEET, OXIDE = "MAT_KcCastIron", "MAT_KcMetalGrey", "MAT_KcCorrugatedRust"
CONCRETE = "MAT_KcConcreteStained"
PLATFORM = 1.12


# --- Peces comunes -----------------------------------------------------------------

def _sheet_roof(a, b, c, d, mat=SHEET, pitch=0.30, amp=0.035, thick=0.02):
    """Xapa trapezial: `a`-`b` és el ràfec i `d`-`c` el carener; els nervis baixen de carener a ràfec."""
    a, b, c, d = (Vector(q) for q in (a, b, c, d))
    up = (b - a).cross(d - a).normalized()
    if up.z < 0:
        up = -up
    n = max(1, round((b - a).length / pitch))
    ts = [(i + k) / n for i in range(n) for k in (0.0, 0.5, 0.62, 0.88)] + [1.0]
    hs = [q for _ in range(n) for q in (0.0, 0.0, amp, amp)] + [0.0]
    bm = bmesh.new()
    rows = []
    for lift in (0.0, -thick):
        rows.append([bm.verts.new(a.lerp(b, t) + up * (q + lift)) for t, q in zip(ts, hs)])
        rows.append([bm.verts.new(d.lerp(c, t) + up * (q + lift)) for t, q in zip(ts, hs)])
    m = len(ts)
    for i in range(m - 1):
        bm.faces.new((rows[0][i], rows[0][i + 1], rows[1][i + 1], rows[1][i]))
        bm.faces.new((rows[2][i], rows[3][i], rows[3][i + 1], rows[2][i + 1]))
        for p, q in ((0, 2), (3, 1)):
            bm.faces.new((rows[p][i], rows[q][i], rows[q][i + 1], rows[p][i + 1]))
    for i in (0, m - 1):
        bm.faces.new((rows[0][i], rows[1][i], rows[3][i], rows[2][i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return add(new_object(bm, "Xapa", mat))


def _iron_column(x, y, z0, z1, r=0.085, mat=PAINT):
    """Columna de fosa: basa, fust aflautat i capitell."""
    h = z1 - z0
    turn([(0, 0), (r * 2.1, 0), (r * 2.1, 0.06), (r * 1.7, 0.10), (r * 1.7, 0.42), (r * 1.25, 0.50), (r, 0.56), (r * 0.86, h - 0.42),
          (r * 1.2, h - 0.38), (r * 1.2, h - 0.33), (r * 0.9, h - 0.28), (r * 1.7, h - 0.06), (r * 1.7, h), (0, h)], mat, (x, y, z0), segs=10, angle=38)


def _flight(x0, z0, count, sx, y0, y1, rise=0.2, run=0.28, mat=PAINT, tread="MAT_KcPlanksGrey", rails=(True, True)):
    """Tram d'escala que puja des de (x0, z0) cap a `sx`; graons i baranes amb col·lisió."""
    ym, w = (y0 + y1) / 2, y1 - y0
    x1, z1 = x0 + sx * run * count, z0 + rise * count
    for i in range(count):
        x, z = x0 + sx * run * (i + 0.5), z0 + rise * (i + 1)
        box((run + 0.02, w - 0.02, 0.045), (x, ym, z - 0.0225), tread, 0.006)
        solid((run, w, rise), (x, ym, z - rise / 2))
    for k, y in enumerate((y0, y1)):
        add(bar3((x0, y, z0 + 0.10), (x1, y, z1 - 0.10), 0.26, 0.05, mat, 0.0))
        if not rails[k]:
            continue
        add(bar3((x0 + sx * 0.1, y, z0 + 1.12), (x1, y, z1 + 1.0), 0.05, 0.05, mat, 0.006))
        add(bar3((x0 + sx * 0.1, y, z0 + 0.66), (x1, y, z1 + 0.54), 0.03, 0.03, mat, 0.0))
        n = max(2, round(count / 4))
        for i in range(n + 1):
            t = (i + 0.15) / (n + 0.3)
            x, z = x0 + (x1 - x0) * t, z0 + (z1 - z0) * t
            box((0.045, 0.045, 1.1), (x, y, z + 0.52), mat, 0.0)
        for i in range(n):
            t = (i + 0.5) / n
            solid((run * count / n, 0.06, 1.1), (x0 + (x1 - x0) * t, y, z0 + (z1 - z0) * t + 0.6))
    return x1, z1


def _rail_solid(a, b, z, h=1.05):
    dx, dy = abs(a[0] - b[0]), abs(a[1] - b[1])
    solid((max(dx, 0.06), max(dy, 0.06), h), ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, z + h / 2))


def _lattice(a, b, h, mat=PAINT, bays=8, chord=0.12, web=0.06):
    """Biga de gelosia entre dos punts de la corda inferior."""
    a, b, up = Vector(a), Vector(b), Vector((0, 0, h))
    add(bar3(a, b, chord, chord, mat, 0.0))
    add(bar3(a + up, b + up, chord, chord, mat, 0.0))
    for i in range(bays + 1):
        p = a.lerp(b, i / bays)
        box((web, web, h), p + up / 2, mat, 0.0)
        if i < bays:
            q = a.lerp(b, (i + 1) / bays)
            add(bar3(p, q + up, web, web * 0.5, mat, 0.0) if i % 2 else bar3(p + up, q, web, web * 0.5, mat, 0.0))


def _insulator(x, y, z, h=0.45, r=0.075, n=5):
    prof = [(0, 0), (r * 0.5, 0)]
    for i in range(n):
        q = h * (i + 0.5) / n
        prof += [(r * 0.5, q - h * 0.06), (r, q - h * 0.03), (r * 0.9, q + h * 0.01), (r * 0.5, q + h * 0.04)]
    turn(prof + [(r * 0.4, h), (0, h)], "MAT_Ceramic", (x, y, z), segs=10, angle=30)


def _clock(face, u, o, z, r=0.5):
    c, rot = place(face, u, o, z), {"s": (pi / 2, 0, 0), "n": (-pi / 2, 0, 0)}[face]
    turn([(0, -0.05), (r + 0.07, -0.05), (r + 0.09, 0.04), (r + 0.04, 0.09), (r, 0.06), (0, 0.06)], CAST, c, rot, 28, 32)
    cyl(r - 0.01, 0.02, place(face, u, o + 0.066, z), "MAT_KcSignWhite", (pi / 2, 0, 0), 28)
    for i in range(12):
        a = tau * i / 12
        with group(place(face, u + sin(a) * r * 0.82, o + 0.08, z + cos(a) * r * 0.82), (0, a if face == "s" else -a, 0)):
            box((0.03 if i % 3 else 0.05, 0.012, r * 0.17), (0, 0, 0), CAST, 0.0)
    for a, l, w in ((2.0, 0.55, 0.05), (5.1, 0.76, 0.035)):
        add(bar3(place(face, u - sin(a) * 0.08, o + 0.092, z - cos(a) * 0.08), place(face, u + sin(a) * r * l, o + 0.092, z + cos(a) * r * l), 0.012, w, CAST, 0.0))


def _buttress(face, us, o, h, mat, w=0.62, out=0.14):
    for u in us:
        f(face, u, o + out / 2 - 0.02, h / 2, w, out + 0.04, h, mat, 0.02)
        f(face, u, o + out / 2, h + 0.05, w + 0.08, out + 0.12, 0.12, STONE, 0.015)


# --- Edificis ------------------------------------------------------------------------

@asset("KC_EstacionTren", "Estació de tren amb rellotge i marquesina", "edifici", "estacion", budget=22000)
def estacion_tren():
    """La façana de -Y és la de l'andana."""
    ch, wh = 7.3, 4.3
    door, win = (0, 1.40, 1.7, 2.8), [(u, 1.85, 1.15, 1.9) for u in (-2.35, 2.35)]
    ups = [(u, 5.95, 1.0, 1.5) for u in (-2.4, 2.4)]
    back = [(u, 1.85, 1.15, 1.9) for u in (-2.35, 2.35)] + [(u, 5.95, 1.0, 1.5) for u in (-2.4, 0, 2.4)] + [(0, 1.40, 1.5, 2.8)]
    side = [(u, 5.95, 0.95, 1.4) for u in (-1.8, 1.8)]
    body(-3.6, 3.6, -4.0, 4.0, ch, {"s": [door] + win + ups, "n": back, "e": side, "w": side}, mat=WALL)
    for i, h in enumerate(win + ups):
        opening("s", h, 4.0, closed=0.0, cols=2, rows=2, surround=STONE, glass="MAT_GlassDirty")
    doorway("s", 0, 4.0, 1.7, 2.8, mat=JOINERY)
    for i, h in enumerate(back[:5]):
        opening("n", h, 4.0, cols=2, rows=2, surround=STONE if i < 2 else None, glass="MAT_GlassDirty")
    doorway("n", 0, 4.0, 1.5, 2.8)
    for face in "ew":
        for h in side:
            opening(face, h, 3.6, cols=2, rows=2, glass="MAT_GlassDirty")
    for face, o in (("s", 4.0), ("n", 4.0)):
        for u, sd in ((-3.6, 1), (3.6, -1)):
            for i in range(11):
                ww = 0.34 if i % 2 else 0.52
                f(face, u + sd * ww / 2, o + 0.01, 1.03 + i * 0.58, ww, 0.09, 0.55, STONE, 0.0)
    cornice(-3.6, 3.6, -4.0, 4.0, ch - 0.12)
    hip(P, -3.6, 3.6, -4.0, 4.0, ch + 0.24, 1.9, 0.55)
    chimney(P, 2.0, 1.4, ch + 0.8, ch + 2.7, BRICK)
    # Ales de planta baixa.
    for s in (-1, 1):
        x0, x1 = (-8.4, -3.45) if s < 0 else (3.45, 8.4)
        us = [s * 4.95, s * 7.05]
        top, yr = gable_x(P, x0 + (0.22 if s > 0 else 0), x1 - (0.22 if s < 0 else 0), -3.6, 3.6, wh + 0.1, 1.5, WALL, over=0.45, courses=2, rafters=False)
        out = "w" if s < 0 else "e"
        holes = {"s": [(u, 1.85, 1.1, 1.8) for u in us], "n": [(u, 1.85, 1.1, 1.8) for u in us], out: [(0, 1.85, 1.1, 1.8)]}
        body(x0, x1, -3.6, 3.6, wh, holes, {out: (top(wh), (yr,))}, faces="sn" + out, mat=WALL)
        for face in "sn":
            for i, h in enumerate(holes[face]):
                boarded = (s, face, i) in ((1, "s", 1), (-1, "n", 0))
                opening(face, h, 3.6, "tapiada" if boarded else "", cols=2, rows=2, surround=STONE, glass="MAT_GlassDirty")
            moulding(face, x0, x1, 3.6, wh - 0.35, STRING)
        opening(out, holes[out][0], 8.4, cols=2, rows=2, surround=STONE, glass="MAT_GlassDirty")
        for a, b, o, faces in ((x0, x1, 3.6, "sn"), (-3.6, 3.6, 8.4, out)):
            for face in faces:
                f(face, (a + b) / 2, o + 0.02, 0.34, b - a - (0.0 if face in "sn" else 0.1), 0.12, 0.72, STONE_DARK, 0.02)
        downpipe("s", s * 8.2, 3.6, wh - 0.3)
    for face in "sn":
        w = 1.7 if face == "s" else 1.5
        for t in (-1, 1):
            a, b = w / 2 + 0.24, 3.65
            f(face, t * (a + b) / 2, 4.02, 0.34, b - a, 0.12, 0.72, STONE_DARK, 0.02)
    # Rètol i rellotge per sobre de la marquesina.
    signboard("s", 0, 4.0, 4.72, 4.3, 0.62, "ESTACIÓN", "MAT_KcSignBlue", size=0.38)
    anchor("sign", (0, -4.1, 4.72), 0, 4.3, 0.62)
    _clock("s", 0, 4.0, 5.98, 0.55)
    # Marquesina de ferro i xapa.
    xs = (-7.6, -4.56, -1.52, 1.52, 4.56, 7.6)
    yc, zc, zw = -6.7, 3.42, 3.98
    for x in xs:
        _iron_column(x, yc, 0.0, zc - 0.10)
        wall_y = -4.0 if abs(x) < 3.6 else -3.6
        add(bar3((x, -7.35, zc - 0.16), (x, wall_y + 0.05, zw - 0.08 - (0.09 if wall_y > -3.9 else 0) * 0), 0.12, 0.07, PAINT, 0.0))
        pts = [(x, yc, zc - 0.95), (x, yc + 0.28, zc - 0.42), (x, yc + 0.85, zc - 0.05)]
        pipe(pts, 0.022, PAINT, 0.25, 6)
        ring(0.16, 0.014, (x, yc + 0.22, zc - 0.22), PAINT, (0, pi / 2, 0), 14, 5)
        solid((0.3, 0.3, zc), (x, yc, zc / 2))
    add(bar3((-8.0, yc, zc - 0.06), (8.0, yc, zc - 0.06), 0.14, 0.08, PAINT, 0.0))
    for y, z in ((-7.3, zc - 0.075), (-5.4, zc + 0.255), (-4.1, zw - 0.02)):
        add(bar3((-8.0, y, z), (8.0, y, z), 0.07, 0.06, PAINT, 0.0))
    for a, b, mat in ((-8.1, -2.7, SHEET), (-2.7, 3.0, SHEET), (3.0, 5.4, OXIDE), (5.4, 8.1, SHEET)):
        _sheet_roof((a, -7.5, zc - 0.045), (b, -7.5, zc - 0.045), (b, -4.0, zw + 0.045), (a, -4.0, zw + 0.045), mat)
    # Serrell de fusta retallada, amb dents que falten.
    f("s", 0, 7.47, zc - 0.10, 16.2, 0.03, 0.10, JOINERY, 0.0)
    for i in range(36):
        if i in (6, 21, 29, 30):
            continue
        u = -7.9 + i * 0.4514
        add(flat("s", [(u - 0.19, zc - 0.14), (u - 0.19, zc - 0.31), (u, zc - 0.42), (u + 0.19, zc - 0.31), (u + 0.19, zc - 0.14)], 7.46, 7.48, JOINERY, "Serrell"))
    for x in (-3.04, 3.04):
        cyl(0.012, 0.42, (x, -5.4, zc + 0.02), CAST, segs=6)
        turn([(0, 0), (0.19, 0), (0.19, 0.02), (0.07, 0.13), (0, 0.15)], CAST, (x, -5.4, zc - 0.32), segs=16)
        ball(0.055, (x, -5.4, zc - 0.33), "MAT_LampWarm", segs=10)
        anchor("light", (x, -5.4, zc - 0.45))
    for x in (-5.95, 5.95):
        for d in (-0.7, 0.7):
            box((0.06, 0.42, 0.42), (x + d, -4.05, 0.23), CAST, 0.008)
        for i in range(4):
            box((1.8, 0.09, 0.03), (x, -4.23 + i * 0.105, 0.455), "MAT_KcPlanks", 0.0)
        solid((1.8, 0.45, 0.47), (x, -4.05, 0.235))


@asset("KC_AlmacenMercancias", "Magatzem de mercaderies amb moll de càrrega", "edifici", "estacion", budget=16000)
def almacen():
    x0, x1, y0, y1, h, dk = -9.0, 9.0, -3.2, 5.6, 5.4, 1.1
    doors = [(u, dk + 1.55, 2.6, 3.1) for u in (-5.6, 0.0, 5.6)]
    vents = [(u, 4.6, 1.1, 0.7) for u in (-2.8, 2.8)]
    back = [(u, 3.9, 1.5, 1.1) for u in (-6.6, -3.3, 0.0, 3.3, 6.6)]
    gab = [(1.2, 5.75, 1.0, 1.0)]
    ym, rise = (y0 + y1) / 2, 2.2

    def top(u):
        return rise * (1 - abs(u - ym) / ((y1 - y0) / 2))
    body(x0, x1, y0, y1, h, {"s": doors + vents, "n": back, "e": gab, "w": gab}, {"e": (top, (ym,)), "w": (top, (ym,))}, mat=BRICK)
    for v in vents:
        opening("s", v, -y0, "reixa", cols=3, rows=1, glass="MAT_GlassDirty", frame=CAST)
    for i, v in enumerate(back):
        opening("n", v, y1, "tapiada" if i == 3 else "", cols=4, rows=2, glass="MAT_GlassDirty", frame=CAST)
    for face, o in (("e", x1), ("w", -x0)):
        opening(face, gab[0], o, cols=3, rows=3, glass="MAT_GlassDirty", frame=CAST)
        _buttress(face, (y0 + 0.4, 1.2, y1 - 0.4), o, 4.4, SOOTY)
    _buttress("n", (-8.6, -4.95, -1.65, 1.65, 4.95, 8.6), y1, 4.7, SOOTY)
    _buttress("s", (-8.6, 8.6), -y0, 4.7, SOOTY)
    for face, a, b, o in (("n", x0, x1, y1), ("s", x0, x1, -y0)):
        moulding(face, a, b, o, h - 0.42, STRING, STONE)
    # Portes corredisses: guia comuna, una de mig oberta.
    f("s", 0, -y0 + 0.13, dk + 3.24, 17.0, 0.06, 0.12, CAST, 0.0)
    for i in range(12):
        f("s", -8.0 + i * 1.4545, -y0 + 0.06, dk + 3.24, 0.06, 0.12, 0.18, CAST, 0.0)
    for i, (u, z, w, hh) in enumerate(doors):
        slide = (0.0, 1.35, 0.0)[i]
        f("s", u, -y0 - 0.38, z, w - 0.01, 0.03, hh, DARK, 0.0)
        with group(place("s", u + slide, -y0 + 0.12, dk + 0.02), (0, 0, 0)):
            for k in range(9):
                box((0.305, 0.05, 3.08), (-1.24 + k * 0.31, 0, 1.55), JOINERY, 0.006)
            for zz in (0.25, 1.55, 2.85):
                box((2.78, 0.05, 0.16), (0, -0.045, zz), JOINERY, 0.008)
            add(bar3((-1.3, -0.045, 0.36), (1.3, -0.045, 1.44), 0.14, 0.045, JOINERY, 0.0))
            add(bar3((-1.3, -0.045, 1.66), (1.3, -0.045, 2.74), 0.14, 0.045, JOINERY, 0.0))
            for d in (-0.9, 0.9):
                box((0.08, 0.05, 0.30), (d, -0.055, 3.10), CAST, 0.0)
            box((0.04, 0.07, 0.36), (1.18, -0.06, 1.35), CAST, 0.006)
        f("s", u, -y0 + 0.02, dk + 3.42, w + 0.7, 0.10, 0.22, STONE, 0.015)
        anchor("door", (u, y0, dk), 0, w, hh)
    # Moll amb topalls de goma, rampa i escala.
    yd = y0 - 2.3
    f("s", 0, (-y0 - yd) / 2 - 0.02, dk / 2 - 0.03, 17.8, 2.34, dk - 0.06, SOOTY, 0.02)
    f("s", 0, (-y0 - yd) / 2 + 0.02, dk - 0.07, 18.0, 2.36, 0.14, CONCRETE, 0.03)
    solid((18.0, 2.36, dk), (0, (y0 + yd) / 2, dk / 2))
    for u in (-6.6, -4.6, -1.0, 1.0, 4.6, 6.6):
        f("s", u, -yd + 0.09, 0.72, 0.28, 0.16, 0.42, "MAT_Rubber", 0.03)
    for i in range(7):
        hh = dk * (7 - i) / 7
        box((0.30, 1.4, hh), (9.0 + 0.30 * (i + 0.5), y0 - 1.2, hh / 2), CONCRETE, 0.015)
        solid((0.30, 1.4, hh), (9.0 + 0.30 * (i + 0.5), y0 - 1.2, hh / 2))
    # Coberta: xapa, corretges vistes i ràfec sobre el moll amb mènsules.
    zr = h + rise + 0.10
    k = rise / ((y1 - y0) / 2)
    ye, yb = y0 - 2.0, y1 + 0.5
    zs, zn = zr - k * (ym - ye), zr - k * (yb - ym)
    for a, b, m1, m2 in ((-9.4, -3.0, SHEET, SHEET), (-3.0, 3.6, SHEET, OXIDE), (3.6, 9.4, OXIDE, SHEET)):
        _sheet_roof((a, ye, zs), (b, ye, zs), (b, ym, zr), (a, ym, zr), m1, 0.5, 0.055)
        _sheet_roof((b, yb, zn), (a, yb, zn), (a, ym, zr), (b, ym, zr), m2, 0.5, 0.055)
    add(bar3((-9.4, ym, zr + 0.05), (9.4, ym, zr + 0.05), 0.10, 0.34, ZINC, 0.02))
    for x in (-9.36, 9.36):
        for ya, za in ((ye, zs), (yb, zn)):
            add(bar3((x, ya, za - 0.06), (x, ym, zr - 0.06), 0.18, 0.05, TIMBER, 0.0))
    for x in (-8.6, -2.8, 2.8, 8.6):
        add(bar3((x, ye + 0.08, zs - 0.10 + k * 0.08), (x, y0 + 0.05, zs - 0.10 + k * 2.05), 0.16, 0.10, TIMBER, 0.0))
        add(bar3((x, y0 - 1.75, zs - 0.02), (x, y0 + 0.04, zs - 0.82), 0.10, 0.09, TIMBER, 0.0))
    add(bar3((-9.36, ye + 0.1, zs - 0.02), (9.36, ye + 0.1, zs - 0.02), 0.12, 0.08, TIMBER, 0.0))
    signboard("e", -0.8, x1, 4.2, 2.6, 0.55, "MERCANCÍAS", "MAT_KcSignBlue", size=0.27)
    anchor("sign", (x1, -0.8, 4.2), 90, 2.6, 0.55)
    for x, y, a, n in ((-7.6, -4.4, 0.1, 2), (3.2, -4.0, -0.2, 1)):
        for i in range(n):
            with group((x + i * 0.05, y, dk + i * 0.62), (0, 0, a + i * 0.3)):
                box((0.8, 0.6, 0.6), (0, 0, 0.30), "MAT_KcPlanks", 0.01)
                for d in (-0.34, 0.34):
                    box((0.07, 0.63, 0.61), (d, 0, 0.305), "MAT_KcPlanksGrey", 0.005)
        solid((0.85, 0.7, 0.62 * n), (x, y, dk + 0.31 * n))
    downpipe("n", -9.0 + 0.95, y1, h - 0.1)


@asset("KC_TallerSierra", "Taller ferroviari amb coberta de serra", "edifici", "estacion", budget=16000)
def taller():
    x0, x1, y0, y1, h, bay, rise = -9.0, 9.0, -5.5, 5.5, 5.0, 6.0, 2.1

    def top(u):
        t = min(max(u - x0, 0.0), 17.999) % bay
        return rise * t / 0.7 if t < 0.7 else rise * (1 - (t - 0.7) / (bay - 0.7))
    marks = tuple(x0 + i * bay + d for i in range(3) for d in (0.0, 0.7) if i or d)
    gates = [(-6.0, 2.15, 3.9, 4.3), (6.0, 2.15, 3.9, 4.3)]
    mid = [(-1.55, 2.7, 1.7, 2.4), (1.55, 2.7, 1.7, 2.4)]
    side = [(u, 2.7, 1.9, 2.4) for u in (-3.6, 0, 3.6)]
    back = [(u, 2.7, 1.9, 2.4) for u in (-7.4, -4.6, -1.5, 1.5, 4.6, 7.4)]
    body(x0, x1, y0, y1, h, {"s": gates + mid, "n": back, "e": side, "w": side}, {"s": (top, marks), "n": (top, marks)}, mat=SOOTY)
    for face, hs, o in (("s", mid, -y0), ("n", back, y1), ("e", side, x1), ("w", side, -x0)):
        for i, v in enumerate(hs):
            opening(face, v, o, "tapiada" if (face, i) in (("n", 4), ("w", 0)) else "", cols=4, rows=5, glass="MAT_GlassDirty", frame=CAST)
            f(face, v[0], o + 0.01, v[1] + v[3] / 2 + 0.13, v[2] + 0.4, 0.08, 0.25, BRICK, 0.012)
    _buttress("s", (-8.65, -3.35, 0.0, 3.35, 8.65), -y0, 4.75, BRICK)
    _buttress("n", (-8.65, -6.0, -3.05, 0.0, 3.05, 6.0, 8.65), y1, 4.75, BRICK)
    for face, o in (("e", x1), ("w", -x0)):
        _buttress(face, (-5.1, -1.8, 1.8, 5.1), o, 4.6, BRICK)
        moulding(face, y0, y1, o, h - 0.16, STRING, STONE)
    for i in range(3):
        a = x0 + i * bay
        # Pany vidrat de cara al nord de la serra.
        n = Vector((-rise, 0, 0.7)).normalized()
        p, q = Vector((a, 0, h)) + n * 0.05, Vector((a + 0.7, 0, h + rise)) + n * 0.05
        ln = (q - p).normalized()
        for s0, s1, off, mat in ((0.10, 1.95, 0.0, "MAT_GlassDirty"),):
            g = [p + ln * s0, p + ln * s1, p + ln * s1 - n * 0.02, p + ln * s0 - n * 0.02]
            add(prism_xz([(v.x, v.z) for v in g], y1 - y0 - 0.9, 0.0, mat))
        for j in range(12):
            y = y0 + 0.45 + j * (y1 - y0 - 0.9) / 11
            add(bar3((p.x, y, p.z), (q.x, y, q.z), 0.09, 0.06, CAST, 0.0))
        for t in (0.0, 0.5, 1.0):
            c = p.lerp(q, t)
            add(bar3((c.x, y0 + 0.02, c.z), (c.x, y1 - 0.02, c.z), 0.10, 0.08, CAST, 0.0))
        b = a + bay
        e = 0.10
        for ya, yb, mat in ((y0 - 0.25, 1.4 - i, SHEET), (1.4 - i, y1 + 0.25, OXIDE if i == 1 else SHEET)):
            _sheet_roof((b + (0.25 if i == 2 else 0.05), ya, h + e - (0.1 if i == 2 else 0.02)), (b + (0.25 if i == 2 else 0.05), yb, h + e - (0.1 if i == 2 else 0.02)),
                        (a + 0.62, yb, h + rise + e + 0.03), (a + 0.62, ya, h + rise + e + 0.03), mat)
        add(bar3((a + 0.62, y0 - 0.25, h + rise + 0.10), (a + 0.62, y1 + 0.25, h + rise + 0.10), 0.12, 0.30, ZINC, 0.02))
        turn([(0, -0.6), (0.24, -0.6), (0.24, 0.3), (0.42, 0.32), (0.38, 0.5), (0.12, 0.68), (0, 0.70)], ZINC, (a + 3.2, -2.5 + i * 2.3, h + 1.55), segs=14)
    for i, (u, z, w, hh) in enumerate(gates):
        f("s", u, -y0 - 0.36, z, w, 0.03, hh, DARK, 0.0)
        for s in (-1, 1):
            opened = 1.25 if (i, s) == (1, 1) else 0.0
            with group(place("s", u + s * w / 2, -y0 - 0.10, 0.03), (0, 0, s * opened)):
                m = -s
                for k in range(6):
                    box((0.318, 0.06, hh - 0.06), (m * (0.165 + k * 0.322), 0, hh / 2 - 0.03), JOINERY, 0.006)
                for zz in (0.35, 2.1, 3.85):
                    box((1.9, 0.05, 0.18), (m * 0.975, -0.05, zz), JOINERY, 0.008)
                add(bar3((m * 0.1, -0.05, 0.45), (m * 1.85, -0.05, 2.0), 0.15, 0.045, JOINERY, 0.0))
                for zz in (0.35, 3.85):
                    box((0.8, 0.03, 0.07), (m * 0.40, -0.085, zz), CAST, 0.0)
        f("s", u, -y0 + 0.01, z + hh / 2 + 0.17, w + 0.5, 0.12, 0.33, CAST, 0.012)
        for d in (-0.87, 0.87):
            box((0.075, 2.4, 0.05), (u + d, y0 - 0.9, 0.022), "MAT_KcRailSteel", 0.0)
        anchor("door", (u, y0, 0), 0, w, hh)
    signboard("s", 0, -y0 + 0.13, 4.98, 3.3, 0.60, "TALLERES", "MAT_KcSignBlue", size=0.36)
    anchor("sign", (0, y0 - 0.15, 4.98), 0, 3.3, 0.6)
    for u in (-3.35, 3.35):
        wall_lamp("s", u, -y0 + 0.12, 4.2)


@asset("KC_CabinaSenales", "Cabina d'agulles sobre pilars", "edifici", "estacion", budget=10000)
def cabina_senales():
    x0, x1, y0, y1, z = -2.3, 2.3, -1.6, 1.6, 3.6
    for x in (x0 + 0.2, x1 - 0.2):
        for y in (y0 + 0.2, y1 - 0.2):
            box((0.62, 0.62, 0.34), (x, y, 0.15), CONCRETE, 0.03)
            box((0.05, 0.22, z - 0.4), (x, y, z / 2 + 0.1), CAST, 0.0)
            for d in (-0.10, 0.10):
                box((0.22, 0.03, z - 0.4), (x, y + d, z / 2 + 0.1), CAST, 0.0)
            solid((0.3, 0.3, z), (x, y, z / 2))
    for y in (y0 + 0.2, y1 - 0.2):
        add(bar3((x0 + 0.2, y, 0.6), (x1 - 0.2, y, 3.2), 0.07, 0.03, CAST, 0.0))
        add(bar3((x0 + 0.2, y + 0.04, 3.2), (x1 - 0.2, y + 0.04, 0.6), 0.07, 0.03, CAST, 0.0))
    for x in (x0 + 0.2, x1 - 0.2):
        add(bar3((x, y0 + 0.2, 0.6), (x, y1 - 0.2, 3.2), 0.07, 0.03, CAST, 0.0))
    for y in (y0 + 0.2, y1 - 0.2):
        box((4.7, 0.14, 0.24), (0, y, z - 0.22), CAST, 0.0)
    box((x1 - x0 + 0.1, y1 - y0 + 0.1, 0.12), (0, 0, z - 0.05), "MAT_KcPlanksGrey", 0.01)
    solid((4.6, 3.2, 0.2), (0, 0, z - 0.1))
    zt = z + 2.75
    front = [(-1.45, z + 1.68, 1.2, 1.35), (0, z + 1.68, 1.2, 1.35), (1.45, z + 1.68, 1.2, 1.35)]
    side = [(-0.68, z + 1.68, 1.1, 1.35), (0.68, z + 1.68, 1.1, 1.35)]
    rear = [(-1.3, z + 1.68, 1.2, 1.35), (1.35, z + 1.08, 0.95, 2.1)]
    body(x0, x1, y0, y1, zt, {"s": front, "n": rear, "e": side, "w": side}, t=0.12, z0=z + 0.01, mat=PAINT, bevel=0.0)
    for face, hs, o in (("s", front, -y0), ("e", side, x1), ("w", side, -x0), ("n", rear[:1], y1)):
        for v in hs:
            opening(face, v, o, cols=2, rows=2, glass="MAT_GlassDirty", depth=0.07, sill=None)
        a, b = (x0, x1) if face in "sn" else (y0, y1)
        for zz in (z + 0.94, z + 2.46):
            if face == "n":
                b = 0.80
            f(face, (a + b) / 2, o + 0.01, zz, b - a, 0.05, 0.10, JOINERY, 0.0)
        n = round((b - a) / 0.46)
        for i in range(n + 1):
            f(face, a + 0.04 + (b - a - 0.08) * i / n, o + 0.005, z + 0.46, 0.05, 0.03, 0.86, JOINERY, 0.0)
    doorway("n", 1.35, y1, 0.95, 2.1, z + 0.03, 0.03, surround=None, style="taulons")
    box((x1 - x0 + 0.16, y1 - y0 + 0.16, 0.14), (0, 0, zt + 0.03), TIMBER, 0.01)
    hip(P, x0, x1, y0, y1, zt + 0.05, 1.0, 0.55)
    signboard("s", 0, -y0, z + 0.46, 1.9, 0.40, "ENCLAVAMIENTO", "MAT_FrameWhite", "MAT_KcMetalBlack", 0.15)
    anchor("sign", (0, y0 - 0.1, z + 0.46), 0, 1.9, 0.4)
    # Escala i replà del darrere.
    ya, yb = y1 + 0.10, y1 + 1.05
    xb, zb = _flight(-4.35, 0.0, 18, 1, ya, yb, 0.2, 0.28)
    box((2.4 - xb, yb - y1 + 0.02, 0.07), ((xb + 2.4) / 2, (y1 + yb) / 2, z - 0.035), "MAT_KcPlanksGrey", 0.006)
    solid((2.4 - xb, yb - y1, 0.2), ((xb + 2.4) / 2, (y1 + yb) / 2, z - 0.1))
    for x in (xb + 0.05, 2.32):
        box((0.10, 0.10, z - 0.06), (x, yb - 0.03, z / 2 - 0.03), CAST, 0.0)
        box((0.36, 0.36, 0.16), (x, yb - 0.03, 0.06), CONCRETE, 0.02)
        box((0.09, yb - y1 + 0.3, 0.12), (x, (y1 + yb) / 2 - 0.1, z - 0.13), CAST, 0.0)
    railing(P, (xb, yb), (2.38, yb), z, PAINT, 1.02, 0.24)
    railing(P, (2.38, y1 + 0.03), (2.38, yb), z, PAINT, 1.02, 0.24)
    _rail_solid((xb, yb), (2.38, yb), z)
    _rail_solid((2.38, y1), (2.38, yb), z)
    wall_lamp("n", 0.45, y1, z + 2.35)
