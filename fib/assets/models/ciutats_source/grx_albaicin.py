"""Granada, Albaicín: calç, teula, tàpies amb jardí i carrers de còdol blanc i negre.

Les cases no són transitables per dins; el jardí del carmen, el carrer, el mirador i la placeta, sí.
"""
from grx_parts import *  # noqa: F401,F403

GREEN = "MAT_KcMetalGreen"


def window_h(face, u, o, z, w, h, kind="reixa"):
    """Finestra de casa: fusta verda, i reixa o porticons."""
    opening(face, (u, z, w, h), o, "porticons" if kind == "porticons" else "", 0.0, 2, 2, sill=BRICK, frame=GREEN, shutter=GREEN)
    if kind == "reixa":
        reixa(face, u, o, z, w, h + 0.10)


@asset("GRX_Carmen", "Carmen amb torre mirador", "edifici", "granada", budget=18500)
def carmen():
    """Casa de 13 × 4,5 m amb balcó de fusta i torre mirador; ocupa el fons d'una finca de 14 × 12 m. Davant hi va `GRX_CarmenJardin`."""

    hx0, hx1, hy0, hy1, H = -7.0, 2.6, 1.6, 6.0, 5.9
    tx0, tx1, TH = 2.6, 6.2, 8.7
    f_o = -hy0
    # Casa
    holes = {"s": [rect_hole(-5.4, 0.9, 0.9, 1.4), rect_hole(-2.2, 0.0, 1.2, 2.3), rect_hole(1.0, 0.9, 0.9, 1.4)] + [rect_hole(u, 3.5, 0.9, 1.5) for u in (-5.4, 1.0)] + [rect_hole(-2.2, 3.25, 1.2, 2.1)],
             "n": [rect_hole(u, 3.6, 0.8, 1.2) for u in (-5.0, -1.6)] + [rect_hole(-3.3, 1.3, 0.7, 0.8)], "w": [rect_hole(3.8, 3.6, 0.8, 1.2), rect_hole(3.8, 1.3, 0.7, 0.8)]}
    body(hx0, hx1, hy0, hy1, H, holes, mat=LIME)
    for u in (-5.4, 1.0):
        window_h("s", u, f_o, 1.6, 0.9, 1.4)
        window_h("s", u, f_o, 4.25, 0.9, 1.5, "porticons")
    for face, u, o in (("n", -5.0, hy1), ("n", -1.6, hy1), ("w", 3.8, -hx0)):
        window_h(face, u, o, 4.2, 0.8, 1.2, "")
    window_h("n", -3.3, hy1, 1.7, 0.7, 0.8)
    window_h("w", 3.8, -hx0, 1.7, 0.7, 0.8)
    doorway("s", -2.2, f_o, 1.2, 2.3, mat=WOODDARK, surround=BRICK)
    # Balcó de fusta amb porta i gelosia
    f("s", -2.2, f_o + 0.45, 3.17, 2.6, 0.95, 0.12, WOODDARK, 0.01)
    leaf("s", -2.2, f_o - 0.26, 3.25, 1.18, 2.1, GREEN)
    for s in (-1, 0, 1):
        f("s", -2.2 + s * 1.1, f_o + 0.40, 3.03, 0.12, 0.86, 0.16, WOODDARK, 0.0)
    for face, u, o, w in (("s", -2.2, f_o + 0.86, 2.5), ("e", -(f_o + 0.44), -2.2 + 1.22, 0.84), ("w", -(f_o + 0.44), 2.2 + 1.22, 0.84)):
        n = round(w / 0.13)
        f(face, u, o, 4.19, w, 0.07, 0.07, WOODDARK, 0.0)
        many(face, [(u - w / 2 + w * (i + 0.5) / n, o, 3.70, 0.045, 0.045, 0.96) for i in range(n)], WOODDARK)
    for s in (-1, 1):
        f("s", -2.2 + s * 1.22, f_o + 0.86, 4.30, 0.09, 0.09, 2.2, WOODDARK, 0.0)
    roof_plane((-3.7, -f_o - 1.10, 5.32), (-0.7, -f_o - 1.10, 5.32), (-3.7, -f_o, 5.62), (-0.7, -f_o, 5.62), 0.27, 1)
    solid((2.6, 0.95, 1.2), (-2.2, 1.1, 3.7))
    hip_roof(hx0, hx1, hy0, hy1, H, 1.35, 0.45, 2, 0.32)
    chimney(P, -4.6, 4.6, H + 0.4, H + 2.0, LIME, 0.6)
    anchor("smoke", (-4.6, 4.6, H + 2.2))
    # Torre mirador: dos arcs per costat i teulada pròpia
    dbl = lambda uc: [arched_hole(uc + s * 0.72, 6.35, 0.96, 7.35) for s in (-1, 1)]
    ty = (hy1 + 2.4) / 2
    tc = (tx0 + tx1) / 2
    body(tx0, tx1, 2.4, hy1, 6.2, {"s": [rect_hole(tc, 1.0, 0.9, 1.4), rect_hole(tc, 3.6, 0.8, 1.2)], "n": [rect_hole(tc, 3.6, 0.7, 1.0)], "e": [rect_hole(ty, 3.6, 0.7, 1.0)]}, mat=LIME)
    body(tx0, tx1, 2.4, hy1, TH, {"s": dbl(tc), "n": dbl(tc), "e": dbl(ty)}, z0=6.2, mat=LIME)
    for face, uc, o in (("s", tc, -2.4), ("n", tc, hy1), ("e", ty, tx1)):
        for s in (-1, 1):
            arched_window(face, uc + s * 0.72, 6.35, 0.96, 7.35, o, 0.42, "mig", "vidre", BRICK, False, n=10, sill=None, band=0.07)
        f(face, uc, o + 0.04, 6.28, 3.3, 0.16, 0.12, BRICK, 0.012)
        f(face, uc, o + 0.02, 8.30, 3.6 + (0.06 if face in "sn" else 0.0), 0.06, 0.10, TURQ, 0.0)
        q = place(face, uc, o - 0.12, 0)
        small_column(q[0], q[1], 6.35, 7.40, 0.055, box_=False)
    window_h("s", tc, -2.4, 1.7, 0.9, 1.4)
    window_h("s", tc, -2.4, 4.2, 0.8, 1.2, "porticons")
    window_h("n", tc, hy1, 4.1, 0.7, 1.0)
    window_h("e", ty, tx1, 4.1, 0.7, 1.0)
    hip_roof(tx0, tx1, 2.4, hy1, TH, 1.25, 0.5, 2, 0.32)
    finial(tc, ty, TH + 1.22, 0.9)
    for face, a, b, o in (("s", hx0, hx1, f_o), ("n", hx0, tx1, hy1), ("w", hy0, hy1, -hx0), ("s", tx0, tx1, -2.4), ("e", 2.4, hy1, tx1)):
        w = b - a
        if face == "s" and a == hx0:
            for p, q in ((hx0, -2.94), (-1.46, hx1)):
                f(face, (p + q) / 2, o + 0.015, 0.30, q - p, 0.05, 0.60, BRICK, 0.0)
        else:
            f(face, (a + b) / 2, o + 0.015, 0.30, w, 0.05, 0.60, BRICK, 0.0)
    for x, y, g in ((-3.2, 1.2, BLUE_T), (-1.2, 1.2, None), (0.1, 1.25, BLUE_T), (2.1, 1.25, None), (5.4, 2.0, None)):
        flowerpot(x, y, 0.0, 0.20, 2, g, "MAT_KcClothRed", 34)
    bougainvillea("s", -6.2, f_o, 5.4, 1.3, 3.4, 9, 420, -6.5, 0.30)
    star_lamp((-2.2, 0.95, 2.55), 0.17, rod=0.42)


@asset("GRX_CarmenJardin", "Jardí tapiat del carmen", "natura", "granada", budget=16500)
def carmen_jardi():
    """Jardí de 14 × 7,6 m amb bassa, murta i xiprers; va davant de `GRX_Carmen`, al mateix origen. S'hi entra pel portal."""
    X, Y, hy0, hy1, tx1 = 7.0, 6.0, 1.6, 6.0, 6.2
    # Tàpia amb teula i portal d'arc de ferradura
    pw = span_of("ferradura", 1.30)
    gate, zg = 3.6, 1.45
    ph = zg + rise_of("ferradura", 1.30) + 0.10
    add(wall("s", -X, X, 0, 2.5, Y - 0.36, Y, LIME, [portal_hole(gate, 1.30, zg)], None, 0.02))
    portal("s", gate, Y - 0.36, Y, 1.30, zg, "ferradura", mat=BRICK, dov=0.05, dovr=0.24, count=15, n=14, mats=(ALAB, TAP))
    f("s", gate, Y - 0.18, 2.86, 2.5, 0.42, 0.74, LIME, 0.02)
    alfiz("s", gate, Y, 1.5, 2.72, 2.0, 0.10, 0.06, BRICK)
    star_plate("s", gate, Y, 2.96, 0.17, 0.04, TURQ)
    coping((gate - 1.35, -Y + 0.18, 3.17), (gate + 1.35, -Y + 0.18, 3.17), 0.62)
    coping((-X, -Y + 0.18, 2.46), (gate - 1.27, -Y + 0.18, 2.46), 0.56)
    coping((gate + 1.27, -Y + 0.18, 2.46), (X, -Y + 0.18, 2.46), 0.56)
    for face, o, y1_ in (("e", X, hy1), ("w", X, hy0)):
        add(wall(face, -Y + 0.36, y1_, 0, 2.5, o - 0.36, o, LIME, (), None, 0.02))
        x = (o - 0.18) * (1 if face == "e" else -1)
        coping((x, -Y + 0.2, 2.46), (x, y1_, 2.46), 0.56)
        solid((0.36, y1_ + Y, 2.6), (x, (y1_ - Y) / 2, 1.3))
        f(face, (y1_ - Y) / 2, o + 0.015, 0.28, y1_ + Y, 0.05, 0.56, BRICK, 0.0)
    add(wall("n", tx1, X, 0, 2.5, hy1 - 0.36, hy1, LIME, (), None, 0.0))
    solid((X - tx1, 0.36, 2.5), ((X + tx1) / 2, hy1 - 0.18, 1.25))
    for a, b in ((-X, gate - pw / 2), (gate + pw / 2, X)):
        solid((b - a, 0.36, 2.6), ((a + b) / 2, -Y + 0.18, 1.3))
        f("s", (a + b) / 2 + (0.12 if b == X else -0.12), Y + 0.015, 0.28, b - a - 0.24, 0.05, 0.56, BRICK, 0.0)
    solid((pw, 0.36, 0.8), (gate, -Y + 0.18, 2.85))
    # Portes obertes cap endins
    for s in (-1, 1):
        with group((gate + s * (pw / 2 + 0.02), -Y + 0.40, 0), (0, 0, s * -1.45)):
            f("s", -s * 0.35, 0, 1.14, 0.70, 0.06, 2.24, WOODDARK, 0.0)
            many("s", [(-s * (0.12 + 0.155 * i), 0.035, 0.40 + 0.52 * k, 0.06, 0.03, 0.06) for i in range(4) for k in range(4)], BRASS)
    anchor("door", (gate, -Y, 0), 0, 1.2, 2.2)
    wall_lamp("s", gate + 1.62, Y, 2.35, IRON)
    # Jardí: camí de còdols amb dibuix, bassa, murta, xiprers i buguenvíl·lees
    add(L.box((2 * X - 0.7, 7.3, 0.08), (0, -2.05, 0.02), mat_name="MAT_KcEarth", bevel=0.0))
    solid((2 * X - 0.7, 7.3, 0.06), (0, -2.05, 0.03))

    def path(x, y):
        a = gate - 0.8 < x < gate + 0.8 and y < 1.0
        b = -0.7 < y < 0.9 and x > -3.0
        if not (a or b):
            return None
        d = abs(((x - gate) / 0.8 + 10) % 2 - 1) + abs((y / 0.8 + 10) % 2 - 1)
        return 0 if 0.80 < d < 1.15 else 1
    pebbles(path, -3.0, 4.4, -5.6, 0.9, 0.055, 0.19, 0.034, 6)
    px, py = -2.3, -3.0
    for dx, dy, w, d in ((0, -0.92, 3.6, 0.22), (0, 0.92, 3.6, 0.22), (-1.69, 0, 0.22, 1.62), (1.69, 0, 0.22, 1.62)):
        f("s", px + dx, -(py + dy), 0.26, w, d, 0.44, T_WAVE, 0.0)
        f("s", px + dx, -(py + dy), 0.50, w + 0.05, d + 0.06, 0.06, MARBLE, 0.0)
    f("s", px, -py, 0.40, 3.2, 1.65, 0.02, WATER, 0.0)
    f("s", px, -py, 0.08, 3.2, 1.65, 0.04, TURQ, 0.0)
    solid((3.65, 2.1, 0.52), (px, py, 0.26))
    turn([(0.12, 0), (0.07, 0.3), (0.10, 0.52), (0.34, 0.62), (0.36, 0.66), (0, 0.62)], MARBLE, (px, py, 0.08), segs=14)
    hedge(-6.4, -4.6, -1.0, -0.4, 0.04, 0.72, 2, 60)
    hedge(-6.4, 1.9, -5.35, -4.85, 0.04, 0.72, 3, 50)
    hedge(1.95, 2.45, -4.7, -1.2, 0.04, 0.72, 4, 60)
    cypress(5.9, -4.7, 0.04, 6.6, 0.50, 3, 420)
    cypress(-6.1, -3.0, 0.04, 5.6, 0.45, 8, 360)
    cypress(5.9, 0.6, 0.04, 5.2, 0.42, 5, 340)
    bougainvillea("s", -3.6, Y, 2.95, 3.6, 1.5, 4, 620, None, 0.34)
    f("s", 0.45, 3.4, 0.46, 1.5, 0.42, 0.07, T_STAR, 0.0)
    f("s", 0.45, 3.4, 0.22, 1.4, 0.36, 0.42, LIME, 0.0)
    solid((1.5, 0.42, 0.5), (0.45, -3.4, 0.25))
    anchor("npc", (0.4, -2.4, 0.06))


@asset("GRX_CasaPendiente", "Casa de cantonada en pendent", "edifici", "granada", budget=15000)
def casa_pendent():
    """Casa de 8 × 7 m en una cantonada; a la dreta, carreró de graons de 2,4 m d'ample que puja 1,6 m, amb una segona porta a dalt."""
    x0, x1, y0, y1, H = -5.2, 2.8, -3.5, 3.5, 6.6
    holes = {"s": [rect_hole(-3.6, 0.0, 1.15, 2.25), rect_hole(-1.2, 1.0, 0.95, 1.35), rect_hole(1.2, 1.0, 0.95, 1.35)] + [rect_hole(u, 3.9, 0.95, 1.5) for u in (-3.6, -1.2)],
             "e": [rect_hole(2.5, 1.6, 1.0, 2.15), rect_hole(-1.4, 1.5, 0.7, 0.9), rect_hole(-0.3, 4.2, 0.85, 1.3), rect_hole(2.4, 4.4, 0.7, 1.0)],
             "w": [rect_hole(u, 4.1, 0.8, 1.2) for u in (-1.6, 1.6)], "n": [rect_hole(u, 4.1, 0.8, 1.2) for u in (-3.4, 0.6)]}
    body(x0, x1, y0, y1, H, holes, mat=LIME)
    doorway("s", -3.6, -y0, 1.15, 2.25, mat=WOODDARK, surround=ALAB)
    doorway("e", 2.5, x1, 1.0, 2.15, 1.6, mat=GREEN, style="taulons", surround=BRICK)
    for u in (-1.2, 1.2):
        window_h("s", u, -y0, 1.675, 0.95, 1.35)
    for u in (-3.6, -1.2):
        window_h("s", u, -y0, 4.65, 0.95, 1.5, "")
        balco("s", u, -y0, 3.86, 1.5, 0.5)
    window_h("e", -1.4, x1, 1.95, 0.7, 0.9)
    window_h("e", -0.3, x1, 4.85, 0.85, 1.3, "porticons")
    window_h("e", 2.4, x1, 4.9, 0.7, 1.0)
    for face, us, o in (("w", (-1.6, 1.6), -x0), ("n", (-3.4, 0.6), y1)):
        for u in us:
            window_h(face, u, o, 4.7, 0.8, 1.2, "porticons")
    # Cantonada: tribuna de fusta que vola sobre el carrer
    bx, bw = 1.35, 2.3
    o = -y0
    f("s", bx, o + 0.36, 3.55, bw, 0.82, 0.14, WOODDARK, 0.01)
    f("s", bx, o + 0.36, 6.10, bw + 0.1, 0.84, 0.14, WOODDARK, 0.01)
    for s in (-1, 0, 1):
        add(loft([[place("s", bx + s * 1.0 + d, a, b) for a, b in ((o - 0.02, 2.95), (o + 0.12, 3.02), (o + 0.66, 3.50), (o - 0.02, 3.50))] for d in (-0.06, 0.06)], "Mensula", WOODDARK))
    for face, u, oo, w in (("s", bx, o + 0.70, bw), ("e", -(o + 0.36), bx + bw / 2, 0.70), ("w", -(o + 0.36), -(bx - bw / 2), 0.70)):
        f(face, u, oo - 0.05, 3.98, w - 0.02, 0.06, 0.72, WOODDARK, 0.0)
        f(face, u, oo - 0.06, 5.18, w - 0.02, 0.03, 1.72, DARK, 0.0)
        sebka(face, u, oo - 0.044, 5.18, w - 0.04, 1.70, 0.21, 0.032, 0.03, WOOD, 0.0, 1.0)
        n = 3 if w > 1 else 1
        for i in range(n + 1):
            f(face, u - w / 2 + 0.05 + (w - 0.1) * i / n, oo - 0.03, 4.83, 0.09, 0.09, 2.42, WOODDARK, 0.0)
        f(face, u, oo - 0.03, 4.36, w - 0.02, 0.10, 0.09, WOODDARK, 0.0)
    roof_plane((bx - bw / 2 - 0.2, y0 - 1.05, 6.10), (bx + bw / 2 + 0.2, y0 - 1.05, 6.10), (bx - bw / 2 - 0.2, y0, 6.42), (bx + bw / 2 + 0.2, y0, 6.42), 0.27, 1)
    solid((bw, 0.8, 2.6), (bx, y0 - 0.36, 4.8))
    hip_roof(x0, x1, y0, y1, H, 1.6, 0.5, 2, 0.34)
    chimney(P, -2.8, 1.4, H + 0.5, H + 2.3, LIME, 0.6)
    anchor("smoke", (-2.8, 1.4, H + 2.5))
    # Sòcol i cantonera de pedra gastada pels carros
    for face, a, b, oo in (("s", x0, -4.40, o), ("s", -2.80, x1, o), ("w", y0, y1, -x0), ("n", x0, x1, y1)):
        f(face, (a + b) / 2, oo + 0.015, 0.35, b - a, 0.05, 0.70, RUBBLE, 0.0)
    turn([(0.30, 0), (0.26, 0.5), (0.18, 1.1), (0.06, 1.3), (0, 1.32)], ALAB, (x1 - 0.02, y0 + 0.02, 0), segs=10)
    # Carreró de graons amb desguàs al mig
    n, run, W = 10, 0.70, 2.4
    cx = x1 + W / 2
    for i in range(n):
        y, z = y0 + run * i, 0.16 * i
        add(L.box((W, run + 0.01, z + 0.12), (cx, y + run / 2, (z + 0.12) / 2), mat_name=COBBLE, bevel=0.0))
        f("s", cx, -(y + 0.08), z + 0.085, W, 0.18, 0.15, ALAB, 0.0)
        solid((W, run, z + 0.15), (cx, y + run / 2, (z + 0.15) / 2))
    pebbles(lambda x, y: None if not 0.17 < ((y - y0) % run) < 0.66 else (0 if abs(abs(x - cx) - 0.62) < 0.10 or abs(x - cx) + abs(((y - y0) % run) - 0.44) < 0.20 else 1),
            x1 + 0.05, x1 + W - 0.05, y0, y1, lambda x, y: 0.16 * int((y - y0) / run) + 0.12, 0.23, 0.038, 2)
    # Tàpia de l'altra banda del carreró
    tx = x1 + W + 0.15
    add(loft([[(tx + a, y, z) for a, z in ((-0.15, 0), (0.15, 0), (0.15, zt), (-0.15, zt))] for y, zt in ((y0, 2.0), (y1, 3.6))], "Tapia", LIME))
    add(loft([[(tx + a, y, z) for a, z in ((-0.17, 0), (0.17, 0), (0.17, zt), (-0.17, zt))] for y, zt in ((y0, 0.5), (y1, 2.1))], "Socol", RUBBLE))
    coping((tx, y0 - 0.02, 2.0), (tx, y1, 3.6), 0.46)
    for i in range(5):
        h = 2.1 + 0.32 * i
        solid((0.30, 1.4, h), (tx, y0 + 0.7 + 1.4 * i, h / 2))
    bougainvillea("w", 1.2, -(tx - 0.15), 3.35, 2.4, 1.0, 5, 380, None, 0.26)
    for y, z in ((-0.2, 0.755), (1.35, 1.075)):
        flowerpot(x1 + 0.26, y, z, 0.15, 7, BLUE_T, "MAT_KcClothRed", 30)
    wall_lamp("e", 1.4, x1, 3.6, IRON)
    f("s", -2.38, o + 0.012, 2.72, 0.42, 0.03, 0.42, T_LACE, 0.0)
    alfiz("s", -2.38, o, 2.48, 2.96, 0.46, 0.05, 0.05, BRASS)


@asset("GRX_CalleEscaleras", "Carrer d'escales, tram", "carrer", "granada", budget=15000)
def carrer_escales():
    """Tram de 4,6 × 8 m amb 12 graons que pugen 1,92 m cap a +Y, entre dues tàpies; es posa un darrere l'altre."""
    n, rise, W = 12, 0.16, 1.9
    run = 8.0 / n
    for i in range(n):
        y, h = -4.0 + run * i, rise * (i + 1)
        add(L.box((2 * W + 0.1, run + 0.01, h - 0.03), (0, y + run / 2, (h - 0.03) / 2), mat_name=COBBLE, bevel=0.0))
        f("s", 0, -(y + 0.085), h - 0.075, 2 * W, 0.19, 0.16, ALAB, 0.0)
        solid((2 * W, run, h), (0, y + run / 2, h / 2))

    def colour(x, y):
        t = ((y + 4.0) % run) / run
        k = int((y + 4.0) / run)
        if not 0.30 < t < 0.94:
            return None
        if abs(abs(x) - 1.55) < 0.09:
            return 0
        if abs(x) > 1.6:
            return 1
        d = ((x / 0.62 + k) % 2.0) - 1.0
        return 0 if abs(abs(d) - (t - 0.30) * 1.25) < 0.17 else 1
    pebbles(colour, -W, W, -4.0, 4.0, lambda x, y: rise * (int((y + 4.0) / run) + 1) - 0.03, 0.150, 0.035, 5)
    top = n * rise
    for s in (-1, 1):
        x = s * (W + 0.2)
        for a, mat, h0 in ((0.18, LIME, 2.25), (0.20, BRICK if s > 0 else RUBBLE, 0.55)):
            add(loft([[(x + q, y, z) for q, z in ((-a, 0), (a, 0), (a, zt), (-a, zt))] for y, zt in ((-4.0, h0), (4.0, h0 + top))], "Tapia", mat))
        coping((x, -4.0, 2.20), (x, 4.0, 2.20 + top), 0.52)
        for i in range(4):
            h = 2.35 + top * (i + 1) / 4
            solid((0.4, 2.0, h), (x, -3.0 + 2 * i, h / 2))
    # Porta de jardí a la dreta i fornícula amb fanal a l'esquerra
    zp = rise * 7
    yc = -4.0 + run * 6.75
    f("w", yc, -(W + 0.02) + 0.03, zp + 1.0, 1.05, 0.10, 2.05, GREEN, 0.0)
    for i in range(6):
        f("w", yc - 0.42 + 0.168 * i, -(W + 0.02) + 0.09, zp + 1.0, 0.15, 0.03, 1.98, GREEN, 0.0)
    many("w", [(yc - 0.42 + 0.168 * i, -(W + 0.02) + 0.11, zp + z, 0.05, 0.03, 0.05) for i in range(6) for z in (0.35, 1.05, 1.75)], BRASS)
    for q in (-1, 1):
        f("w", yc + q * 0.63, -(W + 0.02) + 0.07, zp + 1.05, 0.20, 0.18, 2.15, BRICK, 0.0)
    f("w", yc, -(W + 0.02) + 0.08, zp + 2.20, 1.50, 0.20, 0.20, BRICK, 0.0)
    anchor("door", (W, yc, zp), -90, 1.05, 2.05)
    zl = 0.16 * 5
    arch_band("e", [(-0.9 + a * 0.62, zl + 1.42 + b * 0.62) for a, b in arc_curve("mig", 0.62)], -(W + 0.02) + 0.02, 0.08, 0.06, BRICK, 0.36)
    f("e", -0.9, -(W + 0.02) + 0.025, zl + 1.30, 0.38, 0.03, 0.60, TURQ, 0.0)
    f("e", -0.9, -(W + 0.02) + 0.08, zl + 1.03, 0.60, 0.20, 0.07, ALAB, 0.0)
    star_lamp((-W + 0.10, -0.9, zl + 1.24), 0.10)
    for i, y in ((1, -3.05), (3, -1.72), (5, -0.38), (9, 2.28), (11, 3.62)):
        flowerpot(-W + 0.24, y, rise * (i + 1), 0.16, i, BLUE_T if i % 4 == 1 else None, "MAT_KcClothRed" if i % 4 == 1 else PINK, 34)
        solid((0.30, 0.30, 0.4), (-W + 0.24, y, rise * (i + 1) + 0.2))
    bougainvillea("w", -2.0, -(W + 0.02), 2.95, 2.6, 1.2, 6, 460, None, 0.30)
    # Passamà de ferro al costat dret
    pts = [(W - 0.10, y, 0.95 + rise * ((y + 4.0) / run + 0.5)) for y in (-3.7, 0.0)]
    add(bar3(pts[0], pts[1], 0.045, 0.045, IRON, 0.0))
    for y in (-3.6, -1.9, -0.1):
        z = 0.95 + rise * ((y + 4.0) / run + 0.5)
        add(bar3((W - 0.10, y, z), (W + 0.06, y, z - 0.10), 0.03, 0.03, IRON, 0.0))


@asset("GRX_Aljibe", "Aljub amb arc", "edifici", "granada", budget=9000)
def aljub():
    """Aljub de barri de 3,8 × 3,4 m i 3,9 m d'alt: arc de ferradura apuntat, reixa i aigua a dins; pica i brocs a fora."""
    X, y0, y1, H = 1.9, -1.4, 2.0, 3.08
    inner, zs = 1.60, 1.35
    body(-X, X, y0, y1, H, {"s": [portal_hole(0, inner, zs)]}, t=0.40, mat=BRICK, bevel=0.0)
    portal("s", 0, -y0 - 0.40, -y0, inner, zs, "ferradura", mat=BRICK, dov=0.07, dovr=0.30, both=False, count=17, mats=(ALAB, TAP), n=18)
    alfiz("s", 0, -y0, 0.0, 2.86, 2.45, 0.13, 0.07, ALAB)
    for s in (-1, 1):
        star_plate("s", s * 1.04, -y0, 2.68, 0.12, 0.03, TURQ)
        for face in "ew" if s > 0 else "":
            for v in (-0.52, 1.12):
                c = arch_panel(face, v, 0.62, 1.34, 1.94, 1.66, "ferradura", X, X + 0.09, BRICK, 1.02, 16)
                f(face, v, X + 0.012, 1.55, 1.30, 0.03, 1.80, LIME, 0.0)
                arch_band(face, c, X + 0.09, 0.05, 0.03, ALAB)
                star_plate(face, v, X + 0.02, 1.78, 0.22, 0.03, TURQ)
    # Interior: volta fosca i aigua a mitja altura
    f("s", 0, -y0 - 0.95, 1.4, 3.0, 0.03, 2.7, DARK, 0.0)
    f("s", 0, -y0 - 0.62, 0.42, 3.0, 0.62, 0.02, WATER, 0.0)
    f("s", 0, -y0 - 0.36, 0.28, 1.9, 0.30, 0.56, ALAB, 0.0)
    f("s", 0, -y0 - 0.36, 0.59, 1.9, 0.36, 0.07, MARBLE, 0.0)
    r_ = inner / 2
    zc, r = shoe(zs, inner)
    many("s", [(-0.78 + 0.13 * i, -y0 - 0.30, (0.62 + zc + (max(0.0, r * r - (-0.78 + 0.13 * i) ** 2)) ** 0.5) / 2, 0.022, 0.022, zc + (max(0.0, r * r - (-0.78 + 0.13 * i) ** 2)) ** 0.5 - 0.62) for i in range(13)], IRON)
    for z in (1.05, 1.75):
        f("s", 0, -y0 - 0.30, z, 2 * r_ + 0.1, 0.03, 0.035, IRON, 0.0)
    star_plate("s", 0, -y0 - 0.29, 1.05, 0.20, 0.04, BRASS)
    # Coberta: volta de canó de maó amb lluernes d'estel i ràfec
    m = 14
    prof = [(1.72 * cos(pi * i / m), H + 0.10 + 1.02 * sin(pi * i / m)) for i in range(m + 1)]
    L._shade(add(loft([[(a, y, b) for a, b in prof] for y in (y0 + 0.10, y1 - 0.02)], "Volta", BRICK)), 35.0)
    for face, a, b, o in (("s", -X, X, -y0), ("n", -X, X, y1), ("e", y0, y1, X), ("w", y0, y1, X)):
        f(face, (a + b) / 2, o - 0.04, H + 0.06, b - a + (0.24 if face in "sn" else -0.18), 0.34, 0.13, BRICK, 0.0)
        f(face, (a + b) / 2, o + 0.02, 0.18, b - a + (0.10 if face in "sn" else -0.02), 0.10, 0.36, RUBBLE, 0.0)
    for y in (-0.6, 0.3, 1.2):
        star_floor(0, y, H + 1.10, 0.20, TURQ, 0.05)
        star_floor(0, y, H + 1.14, 0.10, WARM, 0.03, turn_=0)
    for face, o in (("s", -y0 - 0.095), ("n", y1 - 0.015)):
        star_plate(face, 0, o, H + 0.55, 0.26, 0.04, T_LACE)
    # Pica amb dos brocs i caneleta
    for s in (-1, 1):
        f("s", s * 1.55, -y0 + 0.46, 0.30, 0.10, 0.84, 0.60, ALAB, 0.012)
    f("s", 0, -y0 + 0.86, 0.30, 3.2, 0.12, 0.60, ALAB, 0.012)
    f("s", 0, -y0 + 0.44, 0.10, 3.02, 0.74, 0.10, ALAB, 0.0)
    f("s", 0, -y0 + 0.44, 0.46, 3.02, 0.74, 0.015, WATER, 0.0)
    solid((3.2, 0.92, 0.60), (0, y0 - 0.46, 0.30))
    for s in (-1, 1):
        pipe([(s * 1.02, y0 + 0.02, 0.95), (s * 1.02, y0 - 0.22, 0.95), (s * 1.02, y0 - 0.26, 0.88)], 0.028, BRASS, 0.05, 8)
        star_plate("s", s * 1.02, -y0 + 0.01, 0.95, 0.10, 0.03, BRASS)
        add(tube([(s * 1.02, y0 - 0.26, 0.88), (s * 1.02, y0 - 0.275, 0.46)], 0.012, WATER, 1, 5))
    star_lamp((0, y0 + 0.14, 1.98), 0.13, rod=0.62)


@asset("GRX_Mirador", "Mirador amb barana", "modul", "granada", budget=15000)
def mirador_():
    """Terrassa de 8 × 6 m i 0,96 m d'alt amb barana de ferro sobre el talús; s'hi puja per sis graons des de darrere."""
    X, Y, h = 4.0, 3.0, 0.96
    add(L.box((2 * X - 0.3, 2 * Y - 0.3, h - 0.04), (0, 0, (h - 0.04) / 2), mat_name=COBBLE, bevel=0.0))
    solid((2 * X, 2 * Y, h), (0, 0, h / 2))
    for face, u, o, w in (("s", 0, Y, 2 * X), ("e", 0, X, 2 * Y - 0.8), ("w", 0, X, 2 * Y - 0.8), ("n", 0, Y, 2 * X)):
        f(face, u, o - 0.2, (h - 0.08) / 2, w, 0.4, h - 0.08, RUBBLE, 0.0)
        f(face, u, o - 0.2, h - 0.04, w + (0.10 if face in "sn" else -0.10), 0.52, 0.10, ALAB, 0.015)

    def rosette(x, y):
        r, a = (x * x + y * y) ** 0.5, atan2(y, x)
        if r < 1.75:
            q = 1.05 + 0.42 * abs(cos(4 * a))
            return 0 if r < 0.22 or abs(r - q) < 0.14 or abs(r - 1.66) < 0.09 else 1
        if abs(abs(x) - 3.30) < 0.09 or abs(abs(y) - 2.30) < 0.09:
            return 0
        return 0 if (abs(x) - 1.0) % 1.2 < 0.16 and abs(x) > 1.9 and abs(y) < 2.2 else 1
    pebbles(rosette, -X + 0.45, X - 0.45, -Y + 0.45, Y - 0.45, h - 0.03, 0.180, 0.036, 4)
    # Barana entre pilars de pedra amb bola
    posts = [(-X + 0.2, -Y + 0.2), (0, -Y + 0.2), (X - 0.2, -Y + 0.2)]
    for x, y in posts + [(-X + 0.2, Y - 0.2), (X - 0.2, Y - 0.2)]:
        f("s", x, -y, h + 0.56, 0.36, 0.36, 1.12, ALAB, 0.02)
        f("s", x, -y, h + 1.14, 0.46, 0.46, 0.08, ALAB, 0.012)
        ball(0.15, (x, y, h + 1.31), ALAB, (1, 1, 1), 8)
    runs = [("s", -X / 2, Y - 0.2, X - 0.55), ("s", X / 2, Y - 0.2, X - 0.55), ("e", 0, X - 0.2, 2 * Y - 0.8), ("w", 0, X - 0.2, 2 * Y - 0.8)]
    for face, u, o, w in runs:
        for z in (0.12, 0.98):
            f(face, u, o, h + z, w, 0.05, 0.04, IRON, 0.0)
        f(face, u, o, h + 1.02, w, 0.08, 0.03, BRASS, 0.0)
        k = round(w / 0.16)
        many(face, [(u - w / 2 + w * (i + 0.5) / k, o, h + 0.55, 0.022, 0.022, 0.84) for i in range(k)], IRON)
        for i in range(max(2, round(w / 1.8))):
            c = u - w / 2 + w * (i + 0.5) / max(2, round(w / 1.8))
            star_ring(face, c, o - 0.02, h + 0.55, 0.22, 0.03, 0.04, BRASS)
        c = place(face, u, o, h + 0.55)
        solid((w + 0.4, 0.2, 1.1) if face == "s" else (0.2, w + 0.4, 1.1), c)
    # Graons de darrere
    for i in range(5):
        z = 0.16 * (5 - i)
        f("n", 0, Y + 0.17 + 0.34 * i, z / 2, 2.6, 0.36, z, ALAB, 0.012)
        solid((2.6, 0.34, z), (0, Y + 0.17 + 0.34 * i, z / 2))
    # Banc enrajolat, fanal, xiprer i ullera
    for s in (-1, 1):
        x = s * 2.0
        f("s", x, 2.10, h + 0.22, 1.9, 0.42, 0.44, LIME, 0.01)
        f("s", x, 2.10, h + 0.465, 2.0, 0.50, 0.06, T_STAR, 0.0)
        f("s", x, 2.10 - 0.02, h + 0.22, 1.7, 0.45, 0.26, T_WAVE, 0.0)
        solid((2.0, 0.5, 0.5), (x, -2.10, h + 0.25))
        f("s", s * 3.25, -2.25, h + 0.22, 0.95, 0.95, 0.46, BRICK, 0.0)
        f("s", s * 3.25, -2.25, h + 0.42, 0.75, 0.75, 0.08, "MAT_KcEarth", 0.0)
        cypress(s * 3.25, 2.25, h + 0.42, 4.6 + 0.4 * s, 0.38, 4 + s, 330, False)
        solid((0.95, 0.95, 2.4), (s * 3.25, 2.25, h + 1.2))
    turn([(0.17, 0), (0.17, 0.10), (0.08, 0.22), (0.055, 0.5), (0.045, 2.5), (0.08, 2.6), (0.03, 2.72)], IRON, (0, -2.36, h), segs=10)
    solid((0.2, 0.2, 2.7), (0, -2.36, h + 1.35))
    for s in (-1, 1):
        pipe([(0, -2.36, h + 2.45), (s * 0.28, -2.36, h + 2.62), (s * 0.50, -2.36, h + 2.55)], 0.018, IRON, 0.1, 6)
        star_lamp((s * 0.50, -2.36, h + 2.22), 0.15, rod=0.12, light=s > 0)
    turn([(0.20, 0), (0.20, 0.04), (0.04, 0.12), (0.035, 1.18), (0.06, 1.20), (0, 1.24)], BRASS, (0.75, -2.10, h), segs=10)
    add(tube([(0.75, -1.80, h + 1.18), (0.75, -2.42, h + 1.36)], 0.065, BRASS, 1, 10, 0.05))
    add(tube([(0.75, -1.70, h + 1.15), (0.75, -1.84, h + 1.19)], 0.035, IRON, 1, 8))
    anchor("npc", (-0.6, -1.4, h + 0.02))


@asset("GRX_PlacetaEmpedrada", "Placeta empedrada, mòdul", "modul", "granada", budget=9000)
def placeta():
    """Paviment de 4 × 4 m de còdol blanc i negre amb una magrana al mig; les vores casen amb els veïns."""
    f("s", 0, 0, -0.02, 4.0, 4.0, 0.12, COBBLE, 0.0)
    for s in (-1, 1):
        f("s", 0, s * 1.95, 0.022, 4.0, 0.10, 0.09, ALAB, 0.0)
        f("e", 0, s * 1.95, 0.021, 3.8, 0.10, 0.09, ALAB, 0.0)

    def fruit(x, y):
        r, a = (x * x + (y + 0.05) ** 2) ** 0.5, atan2(y, x)
        # Magrana: cos rodó esberlat, corona i dues fulles
        if ((x / 0.62) ** 2 + ((y + 0.12) / 0.66) ** 2) < 1:
            if (x / 0.27) ** 2 + ((y + 0.10) / 0.45) ** 2 < 1:
                return 1 if (round(x / 0.13) + round(y / 0.13)) % 2 else 0
            return 0
        if 0.50 < y < 0.86 and abs(x) < 0.12 + (y - 0.50) * 0.55 and not (y > 0.72 and abs(abs(x) - 0.13) < 0.05):
            return 0
        for s in (-1, 1):
            u, v = (x * s - 0.78) * 0.75 + (y + 0.62) * 0.66, -(x * s - 0.78) * 0.66 + (y + 0.62) * 0.75
            if (u / 0.42) ** 2 + (v / 0.13) ** 2 < 1:
                return 0
        r = (x * x + y * y) ** 0.5
        if abs(r - 1.36) < 0.075 or (1.50 < r < 1.62 and int(a / tau * 48 + 48) % 2):
            return 0
        if r > 1.62:
            # Carcanyols: estels de vuit puntes als cantons
            dx, dy = abs(abs(x) - 1.52), abs(abs(y) - 1.52)
            if max(dx, dy) < 0.20 or dx + dy < 0.28:
                return 0
        return 1
    pebbles(fruit, -1.90, 1.90, -1.90, 1.90, 0.038, 0.122, 0.026, 7)
    solid((4, 4, 0.14), (0, 0, -0.01))
