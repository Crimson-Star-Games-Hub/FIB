"""Zaragoza, El Polígono a l'aire lliure: pati de formació i hort en testos numerats."""
from zgz_parts import _raw
from zgz_parts2 import *  # noqa: F401,F403


@asset("ZGZ_PatiFormacio", "Pati de formació", "carrer", "zaragoza", budget=14000)
def pati_formacio():
    """Esplanada de 14 × 14 m pintada: 48 llocs numerats, tarima amb megafonia, bandera i tauler. La tarima és al fons."""
    S = 7.0
    box((2 * S, 2 * S, 0.10), (0, 0, 0.03), CON, 0)
    solid((2 * S, 2 * S, 0.08), (0, 0, 0.04))
    many_top([(-S + 3.5 * i, 0, 0.03, 2 * S) for i in range(1, 4)] + [(0, -S + 3.5 * i, 2 * S, 0.03) for i in range(1, 4)], 0.078, 0.004, COND)
    many_top([(0, s * (S - 0.1), 2 * S, 0.2) for s in (-1, 1)] + [(s * (S - 0.1), 0, 0.2, 2 * S - 0.4) for s in (-1, 1)], 0.079, 0.012, ALAB)
    # Quadrícula: marc blanc de cada lloc i número a terra, llegible des de la tarima
    xs, ys = [-5.25 + 1.5 * i for i in range(8)], [-5.4 + 1.35 * j for j in range(6)]
    marks = []
    for x in xs:
        for y in ys:
            for s in (-1, 1):
                marks.append((x + s * 0.44, y - 0.08, 0.05, 0.62))
    many_top([(x, 0.0 - 2.03, 1.06, 8.0) for x in xs], 0.076, 0.010, GREEN)      # carrils pintats, un per columna
    many_top(marks, 0.080, 0.012, WHITE)
    for j, y in enumerate(ys):
        for i, x in enumerate(xs):
            if (i + j) % 2 == 0:
                text("%s%d" % ("ABCDEF"[j], i + 1), (x, y - 0.14, 0.090), 0.34, WHITE, 0.010, (0, 0, 0), "CENTER", 2)
    many_top([(0, 2.35, 12.6, 0.14)], 0.079, 0.008, ORANGE)
    # Tarima de formigó amb graons, barana i faristol
    box((5.2, 2.4, 0.72), (0, 5.2, 0.42), CON, 0)
    box((5.36, 2.56, 0.10), (0, 5.2, 0.80), ALAB, 0)
    solid((5.36, 2.56, 0.80), (0, 5.2, 0.45))
    f("s", 0, -3.99, 0.45, 5.0, 0.04, 0.34, GREEN, 0.0)
    words("s", 0, -3.97, 0.36, "LEY Y AGUA", 0.21, WHITE)
    for s in (-1, 1):
        for i in range(4):
            h = 0.85 - 0.17 * (i + 1)
            box((0.30, 1.4, h), (s * (2.83 + 0.30 * i), 5.2, 0.05 + h / 2), CON, 0)
            solid((0.30, 1.4, h), (s * (2.83 + 0.30 * i), 5.2, 0.05 + h / 2))
        guard([(s * 2.6, 4.45), (s * 2.6, 4.02), (s * 0.7, 4.02)], 0.85, GREEN, step=1.2)
    guard([(-2.6, 5.95), (-2.6, 6.40), (2.6, 6.40), (2.6, 5.95)], 0.85, GREEN, step=1.3)
    add(loft([[(x * k, 4.42 + y, 0.85 + z) for x, y in ((-0.36, -0.22), (0.36, -0.22), (0.30, 0.22), (-0.30, 0.22))] for z, k in ((0, 1.0), (0.98, 0.84), (1.10, 0.92))], "Faristol", GREEN))
    box((0.74, 0.50, 0.05), (0, 4.45, 1.99), ALAB, 0, (0.25, 0, 0))
    emblem_cde("s", 0, -4.195, 1.42, 0.22, WHITE, 0.03)
    pipe([(0.12, 4.52, 2.0), (0.12, 4.52, 2.18), (0.06, 4.40, 2.30)], 0.012, DARK, 0.05, 6)
    box((0.05, 0.09, 0.05), (0.06, 4.38, 2.31), DARK, 0)
    solid((0.75, 0.5, 1.2), (0, 4.42, 1.4))
    anchor("npc", (0, 5.1, 0.85), 0)
    # Asta amb bandera, torre de megafonia i focus
    x = -4.9
    box((0.9, 0.9, 0.35), (x, 5.5, 0.25), CON, 0)
    turn([(0, 0), (0.09, 0), (0.05, 8.2), (0, 8.2)], WHITE, (x, 5.5, 0.4), segs=10)
    ball(0.10, (x, 5.5, 8.66), GOLD, segs=8)
    solid((0.9, 0.9, 1.2), (x, 5.5, 0.6))
    cloth_with_emblem(lambda a, b: (x + 0.05 + 2.5 * a, 5.5 + 0.20 * a * sin(a * 7.0 + b * 1.2), 8.4 - 1.55 * b - 0.14 * a), 2.5, 1.55, 0.46, 0.5, 0.5, BANNER, 12, 5)
    x = 4.9
    box((0.8, 0.8, 0.35), (x, 5.5, 0.25), CON, 0)
    for s in (-1, 1):
        box((0.10, 0.10, 5.4), (x + s * 0.22, 5.5, 3.0), GREEN, 0)
    many("s", [(x, -5.5 + 0.02, 0.8 + 0.6 * i, 0.44, 0.05, 0.06) for i in range(8)], GREEN, back=True)
    for k, yaw in enumerate((-0.9, 0.0, -1.8)):
        horn_speaker((x + (0.0, 0.30, -0.35)[k], 5.42, 5.15 + (0.42, 0, 0)[k]), (-0.35, 0.25, -0.95)[k], 1.35)
    box((1.0, 0.12, 0.12), (x, 5.5, 4.95), GREEND, 0)
    box((0.10, 0.12, 0.60), (x, 5.5, 5.25), GREEND, 0)
    flood((x - 0.35, 5.5, 5.70), -0.4, 0.5, 1.5)
    box((0.9, 0.16, 0.10), (x, 5.5, 5.68), GREEND, 0)
    solid((0.8, 0.8, 5.4), (x, 5.5, 2.7))
    anchor("light", (x - 0.4, 5.1, 5.8))
    # Banc de pràctiques: circuit de canonada amb vàlvules numerades
    for y in (0.4, 2.0, 3.6):
        box((0.10, 0.10, 1.75), (6.31, y, 0.95), GREEN, 0)
        box((0.60, 0.16, 0.08), (6.31, y, 0.12), GREEND, 0)
    for z in (0.75, 1.45):
        cyl(0.06, 3.5, (6.22, 2.0, z), WATER, AXIS["y"], 10)
    for i, y in enumerate((0.42, 1.21, 2.0, 2.79, 3.58)):
        cyl(0.05, 0.70, (6.22, y, 1.10), WATER, segs=8)
        cyl(0.03, 0.14, (6.12, y, 1.10), DARK, AXIS["x"], 6)
        handwheel((6.05, y, 1.10), 0.13, "x")
        f("w", y, -6.17, 1.66, 0.24, 0.03, 0.20, GREEN, 0.0)
        words("w", y, -6.155, 1.59, str(i + 1), 0.14, WHITE)
    f("w", 2.0, -6.23, 1.66, 3.5, 0.12, 0.05, GREEND, 0.0)
    solid((0.35, 3.6, 1.8), (6.28, 2.0, 0.9))
    anchor("npc", (5.3, 1.2, 0.08), 90)
    # Tauler de torns i filera de fites amb cadena a l'entrada
    for s in (-1, 1):
        box((0.08, 0.08, 2.1), (-6.2, 2.6 + s * 0.85, 1.1), GREEN, 0)
    box((0.07, 1.9, 1.15), (-6.2, 2.6, 1.55), GREEN, 0)
    box((0.09, 1.7, 0.80), (-6.2, 2.6, 1.42), WHITE, 0)
    words("e", 2.6, -6.2 + 0.035, 1.92, "TURNOS", 0.15, WHITE)
    many("e", [(1.95 + 0.33 * i, -6.2 + 0.05, 1.70 - 0.17 * j, 0.24, 0.012, 0.09) for i in range(5) for j in range(4) if (i * j + i) % 4 != 2], GREEND)
    solid((0.15, 1.9, 1.2), (-6.2, 2.6, 1.55))
    for i in range(5):
        for s in (-1, 1):
            x = s * (2.0 + 1.15 * i)
            turn([(0, 0), (0.10, 0), (0.10, 0.75), (0.07, 0.82), (0, 0.84)], GREEN, (x, -6.7, 0.05), segs=8, angle=40)
            turn([(0.102, 0.52), (0.112, 0.52), (0.112, 0.64), (0.102, 0.64)], WHITE, (x, -6.7, 0.05), segs=8)
            if i < 4:
                cable((x, -6.7, 0.78), (x + s * 1.15, -6.7, 0.78), 0.14, 0.014, DARK, 5)
        solid((4.8, 0.2, 0.9), ((-1 if i % 2 else 1) * 4.3, -6.7, 0.45)) if i < 2 else None


@asset("ZGZ_HortTestos", "Hort en testos numerats", "carrer", "zaragoza", prop=True, budget=14000)
def hort_testos():
    """Hort de 6,4 × 4,2 m: dotze testos de formigó numerats, tutors, reg gota a gota des d'un dipòsit i taula de rec."""
    LEAF, SOIL = "MAT_KcLeafLight", "MAT_KcEarth"
    n = 0
    for j, y in enumerate((-1.30, 0.0, 1.30)):
        for i, x in enumerate((-2.55, -1.25, 0.05, 1.35)):
            n += 1
            add(loft([[(x + a * k, y + b * k, z) for a, b in ((-0.5, -0.36), (0.5, -0.36), (0.5, 0.36), (-0.5, 0.36))] for z, k in ((0.0, 0.86), (0.08, 0.86), (0.081, 0.92), (0.50, 1.0), (0.56, 1.06), (0.62, 1.06))], "Test", CON if (i + j) % 3 else PATCH))
            box((0.92, 0.62, 0.05), (x, y, 0.605), SOIL, 0)
            number_tag("s", x, -y + 0.345, 0.33, "%02d" % n, 0.15)
            solid((1.05, 0.76, 0.62), (x, y, 0.31))
            crop(x, y, 0.62, (i + 2 * j) % 4, LEAF)
            for q in (-0.22, 0.22):
                cyl(0.010, 0.07, (x + q, y + 0.27, 0.655), DARK, segs=5)
        # Reg: canonada per filera, amb pujada i clau
        cyl(0.022, 5.3, (-0.40, y + 0.27, 0.69), DARK, AXIS["x"], 6)
        pipe([(2.22, y + 0.27, 0.69), (2.42, y + 0.27, 0.69), (2.42, y + 0.27, 0.12)], 0.022, DARK, 0.05, 6, 2)
        handwheel((2.42, y + 0.21, 0.45), 0.05, "y")
        cyl(0.03, 0.10, (2.42, y + 0.24, 0.45), "MAT_KcBrassPolished", AXIS["y"], 6)
    cyl(0.035, 3.0, (2.42, 0.27, 0.12), WATER, AXIS["y"], 8)
    # Dipòsit de reg elevat, amb nivell i comptador
    for a in (-1, 1):
        for b in (-1, 1):
            box((0.08, 0.08, 1.2), (2.85 + a * 0.30, 1.45 + b * 0.30, 0.60), GREEN, 0)
    many_top([(2.85, 1.45 + b * 0.30, 0.68, 0.05) for b in (-1, 1)] + [(2.85 + a * 0.30, 1.45, 0.05, 0.6) for a in (-1, 1)], 0.35, 0.05, GREEN)
    box((0.80, 0.80, 0.07), (2.85, 1.45, 1.22), GREEND, 0)
    turn([(0, 0), (0.38, 0), (0.38, 0.80), (0.40, 0.81), (0.40, 0.86), (0.12, 0.98), (0, 0.98)], GREEN, (2.85, 1.45, 1.25), segs=18, angle=35)
    turn([(0.381, 0.30), (0.386, 0.30), (0.386, 0.46), (0.381, 0.46)], WATER, (2.85, 1.45, 1.25), segs=18)
    pipe([(2.85, 1.45, 1.22), (2.85, 1.45, 0.90), (2.42, 1.45, 0.90), (2.42, 1.45, 0.12)], 0.03, WATER, 0.08, 8, 2)
    meter("s", 2.42, -1.42, 0.75, "00318", 0.7)
    solid((0.8, 0.8, 2.2), (2.85, 1.45, 1.1))
    # Taula de torns de rec, eines i cistell
    for s in (-1, 1):
        box((0.06, 0.06, 1.55), (2.85 + s * 0.34, -1.30, 0.775), GREEN, 0)
    with group((2.85, -1.34, 1.35), (-0.18, 0, 0)):
        box((0.86, 0.04, 0.62), (0, 0, 0), GREEN, 0)
        words("s", 0, 0.02, 0.15, "HUERTO 12", 0.098, WHITE)
        many("s", [(-0.30 + 0.12 * i, 0.024, 0.04 - 0.10 * k, 0.09, 0.012, 0.05) for i in range(6) for k in range(3) if (i + 2 * k) % 5], WHITE)
    solid((0.86, 0.2, 1.7), (2.85, -1.32, 0.85))
    ration_box(2.80, -0.45, 0.0, 0.2, "12", WOOD, 0.62, 0.44, 0.30)
    for k in range(7):
        turn([(0, 0), (0.075, 0.04), (0.055, 0.10), (0, 0.115)], ("MAT_KcSignRed", "MAT_KcCdeOrange")[k % 2], (2.62 + 0.13 * (k % 4), -0.55 + 0.16 * (k // 4), 0.27), segs=6, angle=70)
    add(bar3((3.14, -0.95, 0.02), (3.06, -1.26, 1.30), 0.03, 0.03, TIMBER, 0.0))
    box((0.17, 0.03, 0.24), (3.145, -0.93, 0.13), STEEL, 0, (0.24, 0, 0))
    anchor("npc", (-0.6, -2.0, 0.0), 180)


def crop(x, y, z, kind, leaf):
    """Planta de cada test: 0 tomaquera amb tutors, 1 enciams, 2 porros, 3 mongetera en tipi."""
    bm = bmesh.new()

    def blade(px, py, pz, a, ln, w, up):
        """Fulla plegada pel nervi: vuit triangles, tancada perquè es vegi per les dues bandes."""
        d, s, c, zz = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0)), Vector((px, py, pz)), Vector((0, 0, 1))
        m = c + d * ln * 0.5 + zz * up
        v = [bm.verts.new(q) for q in (c, m - s * w / 2, c + d * ln + zz * up * 0.4, m + s * w / 2, m - zz * w * 0.16, m - zz * (w * 0.16 + 0.008))]
        for i in range(4):
            j = (i + 1) % 4
            bm.faces.new((v[i], v[j], v[4]))
            bm.faces.new((v[j], v[i], v[5]))

    if kind == 0:
        for q in (-0.28, 0.0, 0.28):
            cyl(0.011, 1.05, (x + q, y, z + 0.50), TIMBER, segs=5)
            for k in range(16):
                blade(x + q, y, z + 0.10 + 0.056 * k, k * 2.4 + q * 9, 0.26 - 0.007 * k, 0.15, 0.05)
            for k in range(3):
                turn([(0, 0), (0.045, 0.03), (0.035, 0.07), (0, 0.08)], "MAT_KcSignRed", (x + q + 0.045 * cos(k * 2.1), y + 0.045 * sin(k * 2.1), z + 0.24 + 0.22 * k), segs=5, angle=70)
        cyl(0.010, 0.75, (x, y, z + 0.82), TIMBER, AXIS["x"], 5)
    elif kind == 1:
        for i in range(3):
            for j in (-0.15, 0.15):
                cx = x - 0.30 + 0.30 * i
                for k in range(12):
                    blade(cx, y + j, z, k * 2.4 + i, 0.18 - 0.008 * k, 0.15, 0.06 + 0.011 * k)
                turn([(0, 0), (0.06, 0.03), (0.05, 0.11), (0, 0.13)], leaf, (cx, y + j, z), segs=5, angle=60)
    elif kind == 2:
        for i in range(5):
            for j in (-0.14, 0.12):
                cx = x - 0.36 + 0.18 * i
                cyl(0.018, 0.20, (cx, y + j, z + 0.09), WHITE, segs=5)
                for k in range(5):
                    blade(cx, y + j, z + 0.17, k * tau / 5 + i + j * 5, 0.18, 0.05, 0.22 + 0.05 * (k % 2))
    else:
        for i in range(4):
            a = pi / 4 + i * pi / 2
            b = (x + 0.33 * cos(a), y + 0.24 * sin(a), z - 0.02)
            add(bar3(b, (x - 0.03 * cos(a), y - 0.03 * sin(a), z + 1.25), 0.018, 0.018, TIMBER, 0.0))
            for k in range(17):
                t = 0.08 + 0.053 * k
                blade(b[0] + (x - b[0]) * t, b[1] + (y - b[1]) * t, z + 1.25 * t, a + k * 2.2, 0.20, 0.15, 0.04)
    _raw(bm, "Fulles", leaf, 10.0)
