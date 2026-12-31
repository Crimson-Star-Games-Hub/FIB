"""Granada, Sala del Consell del Tecnat: mur, cúpula de mocàrabs i estrada, en tres peces amb el mateix origen."""
from grx_parts import *  # noqa: F401,F403

W, T, HW = 5.0, 0.4, 5.3
IN = W - T


def seat(u, o, z, throne=False):
    """Seient del Consell mirant al sud, amb respatller en arc i estel de llautó."""
    h = 1.55 if throne else 1.20
    w = 0.80 if throne else 0.66
    f("s", u, o - 0.02, z + 0.05, w - 0.10, 0.46, 0.12, WOODDARK, 0.0)
    f("s", u, o, z + 0.28, w, 0.56, 0.36, WOODDARK, 0.012)
    f("s", u, o + 0.285, z + 0.28, w - 0.12, 0.02, 0.22, T_LACE, 0.0)
    f("s", u, o + 0.02, z + 0.49, w - 0.08, 0.50, 0.09, "MAT_KcClothRed", 0.02)
    top = arc_curve("mig", w)
    add(flat("s", [(u - w / 2, z + 0.4), (u + w / 2, z + 0.4)] + [(u + a, z + h - w / 2 + b) for a, b in top], o - 0.30, o - 0.23, WOODDARK, "Respatller"))
    arch_band("s", [(u + a * 0.94, z + h - w / 2 + b * 0.94) for a, b in top], o - 0.23, 0.05, 0.02, BRASS, h - w / 2 - 0.55)
    star_plate("s", u, o - 0.225, z + h - w / 2 + 0.02, 0.15 if throne else 0.11, 0.025, TURQ)
    for s in (-1, 1):
        f("s", u + s * (w / 2 - 0.03), o, z + 0.68, 0.07, 0.52, 0.06, WOOD, 0.0)
        f("s", u + s * (w / 2 - 0.03), o + 0.21, z + 0.55, 0.06, 0.06, 0.24, WOOD, 0.0)


@asset("GRX_SalaConsejo", "Sala del Consell: murs", "interior", "granada", budget=26000)
def sala_consell():
    """Murs i terra d'una sala de 10 × 10 m; s'hi entra pel sud. S'hi afegeixen `GRX_SalaConsejoCupula` i `GRX_SalaConsejoEstrado`."""
    inner, zs = 1.9, 2.05
    side = [arched_hole(s * 2.6, 3.62, 0.62, 4.30) for s in (-1, 1)]
    body(-W, W, -W, W, HW, {"s": [portal_hole(0, inner, zs)] + side, "e": side, "w": side}, t=T, mat=TAP, bevel=0.0, collide=False)
    portal("s", 0, IN, W, inner, zs, "ferradura", mat=YES, dov=0.06, dovr=0.42, count=17, n=20)
    alfiz("s", 0, W, 0.0, 3.62, 3.05, 0.14, 0.08, BRICK)
    alfiz("n", 0, -IN, 1.5, 3.55, 2.95, 0.10, 0.05, YESC)
    gap = span_of("ferradura", inner)
    for s in (-1, 1):
        solid((W - gap / 2, T, HW), (s * (W + gap / 2) / 2, -W + T / 2, HW / 2))
        solid((T, 2 * W, HW), (s * (W - T / 2), 0, HW / 2))
    solid((gap, T, HW - 3.3), (0, -W + T / 2, (HW + 3.3) / 2))
    solid((2 * W, T, HW), (0, W - T / 2, HW / 2))
    anchor("door", (0, -W, 0), 0, inner, 3.0)
    # Finestres altes amb gelosia per fora i vidre d'ambre per dins
    faces = (("s", "n"), ("e", "w"), ("w", "e"))
    for fo, fi in faces:
        for s in (-1, 1):
            arched_window(fo, s * 2.6, 3.62, 0.62, 4.30, W, T, "mig", "", BRICK, True, n=8, sill=BRICK)
            sebka(fo, s * 2.6, W - 0.20, 4.18, 0.70, 1.10, 0.22, 0.04, 0.04, WOOD, 0.0, 1.0)
            u, z, w, h = arched_hole(s * 2.6, 3.62, 0.62, 4.30)
            c = arch_panel(fi, u, 3.62, w, h, 4.30, "mig", -IN - 0.12, -IN + 0.01, YES, 0.62, 8)
            arch_band(fi, c, -IN + 0.01, 0.06, 0.03, YESC)
            f(fi, u, -IN - 0.13, z, w, 0.03, h, "MAT_KcGlassAmber", 0.0)
    # Terra: marbre, cinta de llaços i gran estel encastat
    add(L.box((2 * W - 0.1, 2 * W - 0.1, 0.10), (0, 0, 0.0), mat_name=MARBLE, bevel=0.0))
    solid((2 * W, 2 * W, 0.10), (0, 0, 0.0))
    for fc in "snew":
        f(fc, 0, 3.72, 0.053, 7.6 if fc in "sn" else 7.2, 0.20, 0.014, T_WAVE, 0.0)
    star_floor(0, -0.6, 0.05, 2.2, T_LACE, 0.010)
    star_floor(0, -0.6, 0.06, 1.55, ALAB, 0.010, turn_=0)
    star_floor(0, -0.6, 0.07, 1.05, TURQ, 0.010)
    star_floor(0, -0.6, 0.08, 0.45, BRASS, 0.010, turn_=0)
    # Parets: sòcol, arcs cecs amb sebka, fris i cornisa de mocàrabs
    runs = {"s": ((-IN, IN),), "w": ((-IN, IN),), "e": ((-IN, IN),), "n": ((-IN, -gap / 2 - 0.42), (gap / 2 + 0.42, IN))}
    for fc, spans in runs.items():
        for a, b in spans:
            f(fc, (a + b) / 2, -IN + 0.010, 1.75, b - a, 0.02, 3.5, LIME, 0.0)
            tile_dado(fc, a, b, -IN + 0.02, 1.25, 0.05, detail=False, merlet=0.37)
        f(fc, 0, -IN + 0.012, 3.555 if fc != "n" else 3.62, 2 * IN, 0.05, 0.10, BRASS, 0.0)
        f(fc, 0, -IN + 0.02, 4.98, 2 * IN, 0.06, 0.40, YES, 0.0)
        many(fc, [(-4.14 + 0.92 * i, -IN + 0.055, 4.98, 0.24, 0.02, 0.24) for i in range(10)], T_LACE)
        muqarnas_line(fc, -IN, IN, -IN, 5.18, 2, 0.46, 0.17, 0.15, (ALAB, YESC))
    for fc in "ew":
        for u in (-2.6, 0.0, 2.6):
            f(fc, u, -IN + 0.024, 2.42, 1.62, 0.02, 1.80, BLUE_T if u else TURQ, 0.0)
            sebka(fc, u, -IN + 0.030, 2.42, 1.62, 1.80, 0.45, 0.055, 0.03, YES, 0.24, 1.35)
            c = arch_panel(fc, u, 1.55, 1.74, 1.84, 2.36, "lobulat", -IN + 0.02, -IN + 0.10, YES, 1.34)
            arch_band(fc, c, -IN + 0.10, 0.05, 0.03, YESC, 0.7)
            alfiz(fc, u, -IN + 0.02, 1.52, 3.42, 1.72, 0.08, 0.10, YESC)
        # Banc corregut d'audiència
        f(fc, -0.9, -IN + 0.30, 0.27, 5.6, 0.50, 0.44, LIME, 0.012)
        f(fc, -0.9, -IN + 0.31, 0.51, 5.7, 0.54, 0.06, MARBLE, 0.012)
        c = place(fc, -0.9, -IN + 0.30, 0.27)
        solid((0.54, 5.6, 0.54), c)
    # Per fora: sòcol, cornisa, tambor vuitavat i teulada
    for fc in "snew":
        spans = ((-W, -1.66), (1.66, W)) if fc == "s" else ((-W, W),)
        for a, b in spans:
            f(fc, (a + b) / 2, W + 0.03, 0.35, b - a, 0.10, 0.70, BRICK, 0.0)
        f(fc, 0, W + 0.02, 3.42, 2 * W, 0.06, 0.10, TURQ, 0.0)
        eave(fc, -W, W, W, HW + 0.02, 0.5, 0.62)
        for s in (-1, 1):
            quoin_bricks(fc, s * W, W, 0.75, HW - 0.35, -s)


@asset("GRX_SalaConsejoCupula", "Sala del Consell: cúpula", "interior", "granada", budget=24000)
def cupula_consell():
    """Cúpula de mocàrabs de 7,5 m amb la corona de llum; per fora, tambor vuitavat i teulada. Al mateix origen que `GRX_SalaConsejo`."""
    # Pas del quadrat al cercle: plafó, cantons de mocàrabs i cúpula
    r, zp, m = 3.75, 5.62, 32
    dirs = [(cos(tau * i / m + pi / 4), sin(tau * i / m + pi / 4)) for i in range(m + 1)]
    edge = [((IN + 0.02) / max(abs(a), abs(b)) * a, (IN + 0.02) / max(abs(a), abs(b)) * b, zp) for a, b in dirs]
    one_sided([(edge[i], edge[i + 1], ((r - 0.02) * dirs[i + 1][0], (r - 0.02) * dirs[i + 1][1], zp), ((r - 0.02) * dirs[i][0], (r - 0.02) * dirs[i][1], zp)) for i in range(m)], YES, "Plafo", -1)
    for i in range(4):
        a = pi / 4 + pi / 2 * i
        d, g = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        for k in range(4):
            q = 6.0 - 0.62 * k
            cells([(d * q + g * (j - k / 2) * 0.62 + Vector((0, 0, 4.72 + 0.23 * k)), g, -d, 0.66, 0.78) for j in range(k + 1)], (ALAB, YESC)[k % 2], 0.30, 0.20)
            e = 2 * (IN + 0.01) - q * 2 ** 0.5
            sx, sy, c = (1 if d.x > 0 else -1), (1 if d.y > 0 else -1), IN + 0.01
            add(prism_xy([(sx * c, sy * c), (sx * (c - e - 0.06), sy * c), (sx * c, sy * (c - e - 0.06))], 4.72 + 0.23 * k, zp + 0.01, YES))
    muqarnas_dome(0, 0, zp, r, 2.95, 8, 40, (ALAB, YESC), 0.10, BLUE_T)
    turn([(0.45, 0), (0.30, 0.08), (0, 0.10)], YESC, (0, 0, zp + 2.93), segs=16)
    n = 20
    cells(
          [(((r - 0.12) * cos(b), (r - 0.12) * sin(b), zp + 0.16), (-sin(b), cos(b), 0), (-cos(b), -sin(b), 0), 0.20, 0.30) for b in (tau * (i + 0.5) / n for i in range(n))], BRASS, 0.14, 0.16)
    # Llum gran penjada al mig: corona d'estels de llautó
    add(bar3((0, 0, zp + 2.98), (0, 0, 4.72), 0.04, 0.04, BRASS, 0.0))
    ring(0.95, 0.030, (0, 0, 4.55), BRASS, (0, 0, 0), 28, 6)
    for i in range(8):
        a = tau * i / 8
        add(bar3((0, 0, 4.95), (0.95 * cos(a), 0.95 * sin(a), 4.56), 0.02, 0.02, BRASS, 0.0))
    star_lamp((0, 0, 4.40), 0.34)
    for i in range(4):
        a = tau * (i + 0.5) / 4
        star_lamp((0.95 * cos(a), 0.95 * sin(a), 4.30), 0.14, rod=0.12, light=False)
    # Per fora: teulada baixa, tambor vuitavat i teulada alta
    e, z0 = W + 0.6, HW + 0.07
    k = 3.95 / cos(pi / 8)
    octo = [(k * cos(tau * i / 8 + pi / 8), k * sin(tau * i / 8 + pi / 8)) for i in range(8)]
    for a, b, c, d in ((-1, -1, 1, -1), (1, -1, 1, 1), (1, 1, -1, 1), (-1, 1, -1, -1)):
        roof_plane((a * e, b * e, z0), (c * e, d * e, z0), (a * 3.62, b * 3.62, z0 + 1.05), (c * 3.62, d * 3.62, z0 + 1.05), 0.36, 2, fine=2)
        ridge(P, (a * e, b * e, z0 + 0.06), (a * 3.62, b * 3.62, z0 + 1.11), 0.0, 0.11)
    zt = 7.95
    one_sided([((*octo[i], z0 + 0.35), (*octo[(i + 1) % 8], z0 + 0.35), (*octo[(i + 1) % 8], zt + 0.17), (*octo[i], zt + 0.17)) for i in range(8)], LIME, "Tambor")
    apex = (0, 0, zt + 1.55)
    for i in range(8):
        (xa, ya), (xb, yb) = octo[i], octo[(i + 1) % 8]
        roof_plane((xa * 1.13, ya * 1.13, zt), (xb * 1.13, yb * 1.13, zt), apex, apex, 0.34, 2, fine=2)
        ridge(P, (xa * 1.13, ya * 1.13, zt + 0.06), (0, 0, zt + 1.62), 0.0, 0.09)
        a = tau * i / 8 + pi / 4
        with group((0, 0, 0), (0, 0, a + pi / 2)):
            f("s", 0, 3.96, zt - 0.10, 3.26, 0.10, 0.14, BRICK, 0.0)
            f("s", 0, 3.96, z0 + 1.22, 3.26, 0.08, 0.10, TURQ, 0.0)
            for u in (-0.75, 0.75):
                f("s", u, 3.955, 7.16, 0.62, 0.03, 0.80, DARK, 0.0)
                sebka("s", u, 3.97, 7.16, 0.62, 0.80, 0.20, 0.035, 0.03, WOOD, 0.0, 1.0)
                alfiz("s", u, 3.95, 6.72, 7.58, 0.64, 0.09, 0.06, BRICK)
    finial(0, 0, zt + 1.55, 1.1)
    solid((2 * W, 2 * W, 0.3), (0, 0, 8.75))


@asset("GRX_SalaConsejoEstrado", "Sala del Consell: estrada", "interior", "granada", budget=15000)
def estrada_consell():
    """Estrada de tres graons amb set seients, el retaule de guix del darrere i el faristol de l'esfera. Al mateix origen que `GRX_SalaConsejo`."""
    f("s", 0, -IN + 0.030, 2.62, 7.7, 0.05, 4.24, LIME, 0.0)
    tile_dado("s", -3.85, 3.85, -IN + 0.055, 0.90, 0.50, merlet=0.24)
    # Mur de l'estrada: gran arc lobulat amb l'estel del Tecnat i dos estendards
    f("s", 0, -IN + 0.065, 2.85, 3.5, 0.03, 2.2, BLUE_T, 0.0)
    c = arch_panel("s", 0, 1.35, 3.7, 2.86, 2.45, "lobulat", -IN + 0.02, -IN + 0.20, YES, 2.85)
    arch_band("s", c, -IN + 0.20, 0.09, 0.05, YESC, 1.1)
    alfiz("s", 0, -IN + 0.02, 1.35, 4.28, 3.72, 0.13, 0.22, YESC)
    emblem_tec("s", 0, -IN + 0.075, 2.95, 0.62)
    for s in (-1, 1):
        star_plate("s", s * 1.42, -IN + 0.20, 3.86, 0.17, 0.03, TURQ)
        banner("s", s * 3.2, -IN + 0.16, 4.35, 0.95, 2.2, "MAT_KcCapoteRed", 2, 0.05, 3 + s)
        star_plate("s", s * 3.2, -IN + 0.24, 3.55, 0.24, 0.03, BRASS)
        for q in (-0.35, 0.35):
            f("s", s * 3.2 + q, -IN + 0.11, 4.36, 0.04, 0.16, 0.05, BRASS, 0.0)
    # Estrada de tres graons
    for i in range(3):
        z, y = 0.16 * (i + 1) + 0.05, 1.70 + 0.34 * i
        f("s", 0, -(y + IN) / 2, (z + 0.05) / 2, 7.0 - 0.5 * i, IN - y, z - 0.05, MARBLE, 0.0)
        f("s", 0, -y + 0.008, z - 0.075, 6.9 - 0.5 * i, 0.02, 0.09, T_WAVE, 0.0)
        solid((7.0 - 0.5 * i, IN - y, z), (0, (y + IN) / 2, z / 2))
    zd = 0.53
    f("s", 0, -3.50, zd + 0.006, 5.2, 1.5, 0.014, "MAT_KcClothRed", 0.0)
    for i in (-3, -2, -1, 0, 1, 2, 3):
        y = 4.02 - 0.075 * i * i
        seat(i * 0.86, -y, zd, i == 0)
        solid((0.8 if i == 0 else 0.68, 0.6, 1.2), (i * 0.86, y, zd + 0.6))
    anchor("npc", (0, 3.35, zd + 0.02))
    # Faristol amb l'esfera de vidre, al centre de l'estel
    turn([(0.42, -0.07), (0.42, 0.06), (0.16, 0.14), (0.10, 0.70), (0.22, 0.92), (0.30, 0.96), (0, 0.96)], BRASS, (0, -0.6, 0.07), segs=14)
    ball(0.27, (0, -0.6, 1.36), DOMEGLASS, (1, 1, 1), 14)
    for k in range(3):
        ring(0.33 + 0.015 * k, 0.012, (0, -0.6, 1.36), BRASS, (pi / 2 * (k > 0), 0.4 * k, pi / 2 * k), 24, 6)
    ball(0.07, (0, -0.6, 1.36), "MAT_KcLampTurquoise", (1, 1, 1), 8)
    add(bar3((0, -0.6, 1.0), (0, -0.6, 1.72), 0.025, 0.025, BRASS, 0.0))
    solid((0.7, 0.7, 1.65), (0, -0.6, 0.85))
    anchor("light", (0, -0.6, 1.9))
