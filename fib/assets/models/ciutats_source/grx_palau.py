"""Granada, mòduls nassarites: galeria, arcada, sostres, bassa, font, sòcol i finestra.

Quadrícula de 4 m i plantes de 3,2 m. Els murs i les galeries tenen l'origen al mig de la
base, al pla de fora, i van cap endins (+Y). Els sostres, a la cota on s'han de posar.
"""
from grx_parts import *  # noqa: F401,F403

T = 0.40


@asset("GRX_GaleriaArcos", "Galeria d'arcs de 4 m", "modul", "granada", budget=14000)
def galeria():
    """Dos arcs de 2 m sobre columnetes, 3,2 m de fons i 5 m d'alt; es repeteix cada 4 m en X."""
    zs, za, zf, D = 2.30, 3.52, 3.98, 2.8
    for s in (-1, 1):
        c = arch_panel("s", s, zs, 1.98, za - zs, zs + 0.18, "mig", -0.32, -0.06, YES, 1.82, 20)
        for fc, o in (("s", -0.06), ("n", 0.32)):
            arch_band(fc, c, o, 0.075, 0.035, YESC, 0.14)
        # Fistó de lòbuls petits penjat de l'intradós
        for i in range(11):
            t = pi * (i + 0.5) / 11
            with group((s + 0.875 * cos(t), 0.19, zs + 0.18 + 0.875 * sin(t)), (0, pi / 2 - t, 0)):
                add(L.box((0.20, 0.15, 0.09), (0, 0, 0), mat_name=YESC, bevel=0.035, segs=1))
        sebka("s", s, -0.215, (za + zf) / 2, 1.84, zf - za, 0.23, 0.030, 0.05, YES, 0.22, 1.0)
        star_lamp((s, 1.55, 2.95), 0.17, rod=0.72, light=s > 0)
    for x in (-1.90, -0.09, 0.09, 1.90):
        small_column(x, 0.19, 0.10, zs, 0.068, segs=12, box_=False)
    for x in (-1.90, 0.0, 1.90):
        w = 0.20 if x else 0.36
        solid((w, 0.24, zs), (x, 0.19, zs / 2))
        f("s", x, -0.19, (zs + zf) / 2, 0.16 if x == 0 else 0.20, 0.30, zf - zs, YESC, 0.0)
        for fc, o in (("s", -0.04), ("n", 0.34)):
            star_plate(fc, x, o - 0.01, 3.30, 0.062, 0.02, TURQ)
    for z in (za + 0.01, zf):
        f("s", 0, -0.19, z, 4.0, 0.28, 0.055, YESC, 0.0)
    f("s", 0, -0.19, zf + 0.09, 4.0, 0.34, 0.14, WOODDARK, 0.0)
    eave("s", -2, 2, 0.0, zf + 0.27, 0.62, 0.40)
    roof_plane((-2, -0.66, zf + 0.30), (2, -0.66, zf + 0.30), (-2, D + 0.05, 4.98), (2, D + 0.05, 4.98), 0.31, 4)
    # Paret de fons amb sòcol, fris i fornícula; per darrere, tapial
    add(wall("s", -2, 2, 0, 5.0, -D - T, -D, TAP, (), None, 0.0))
    f("s", 0, -D + 0.012, 2.05, 4.0, 0.03, 3.9, LIME, 0.0)
    tile_dado("s", -2, 2, -D + 0.02, 1.25, 0.10)
    f("s", 0, -D + 0.035, 3.35, 4.0, 0.03, 0.52, YES, 0.0)
    for z in (3.07, 3.63):
        f("s", 0, -D + 0.045, z, 4.0, 0.04, 0.05, YESC, 0.0)
    for x in (-1.0, 1.0):
        arch_band("s", [(x + a, 2.05 + b) for a, b in arc_curve("lobulat", 0.62)], -D + 0.02, 0.05, 0.03, YES, 0.45)
        star_plate("s", x, -D + 0.02, 2.08, 0.17, 0.03, T_LACE)
    f("n", 0, D + T + 0.02, 4.93, 4.0, 0.10, 0.14, BRICK, 0.0)
    f("n", 0, D + T + 0.02, 0.35, 4.0, 0.08, 0.70, BRICK, 0.0)
    # Terra de marbre i sostre de fusta amb casetons
    f("s", 0, -(D - 0.02) / 2, 0.05, 4.0, D + 0.02, 0.10, MARBLE, 0.0)
    f("s", 0, -(D + 0.3) / 2, 3.92, 4.0, D - 0.3, 0.06, WOODDARK, 0.0)
    for i in range(6):
        f("s", -1.667 + 0.667 * i, -(D + 0.3) / 2, 3.83, 0.10, D - 0.3, 0.14, WOOD, 0.0)
    for y in (0.95, 1.6, 2.25):
        f("s", 0, -y, 3.845, 4.0, 0.08, 0.10, WOOD, 0.0)
    solid((4, T, 5.0), (0, D + T / 2, 2.5))
    solid((4, D, 0.10), (0, D / 2, 0.05))
    solid((4, D, 0.5), (0, D / 2, 4.1))


@asset("GRX_ArcadaLobulada", "Arcada polilobulada", "modul", "granada", budget=15000)
def arcada():
    """Pantalla de 4 × 4,4 m, igual per davant i per darrere: pas central lobulat d'1,7 m i dos arcs petits amb calat."""
    zs, y, t = 2.10, 0.20, 0.13
    inner = 1.70
    c = arch_panel("s", 0, zs, 2.16, 1.62, zs + 0.42, "lobulat", -y - t, -y + t, YES, inner)
    for fc, o in (("s", -y + t), ("n", y + t)):
        arch_band(fc, c, o, 0.05, 0.04, YESC, 0.40)
        arch_band(fc, [(a * 1.16, zs + 0.42 + (b - zs - 0.42) * 1.12) for a, b in arch_points("mig", inner * 1.06, zs + 0.42)], o, 0.05, 0.025, YESC)
        for s in (-1, 1):
            star_plate(fc, s * 0.90, o - 0.005, 3.50, 0.12, 0.03, TURQ)
            star_plate(fc, s * 0.90, o + 0.02, 3.50, 0.06, 0.02, BRASS)
    for s in (-1, 1):
        u = s * 1.52
        c2 = arch_panel("s", u, zs, 0.72, 0.68, zs + 0.10, "mig", -y - t + 0.02, -y + t - 0.02, YES, 0.56, 12)
        for fc, o in (("s", -y + t - 0.02), ("n", y + t - 0.02)):
            arch_band(fc, c2, o, 0.05, 0.03, YESC, 0.08)
        # Calat de rombes: es veu el cel a través
        sebka("s", u, -y - 0.03, 3.25, 0.74, 0.92, 0.185, 0.030, 0.06, YES, 0.25, 1.35)
        f("s", u, -y, 2.79, 0.78, 0.24, 0.05, YESC, 0.0)
        for dy in (-0.10, 0.10):
            small_column(s * 1.12, y + dy, 0.10, zs, 0.058, segs=12, box_=False)
        small_column(s * 1.92, y, 0.10, zs, 0.058, segs=12, box_=False)
        f("s", s * 1.12, -y, (zs + 3.72) / 2, 0.13, 0.32, 3.72 - zs, YESC, 0.0)
        f("s", s * 1.94, -y, (zs + 3.72) / 2, 0.12, 0.30, 3.72 - zs, YESC, 0.0)
        solid((0.22, 0.40, zs), (s * 1.12, y, zs / 2))
        solid((0.16, 0.26, zs), (s * 1.92, y, zs / 2))
    f("s", 0, -y, 3.76, 4.0, 0.34, 0.09, YESC, 0.0)
    f("s", 0, -y, 4.08, 4.0, 0.28, 0.56, YES, 0.0)
    for fc, o in (("s", -y + 0.14), ("n", y + 0.14)):
        many(fc, [(-1.8 + 0.4 * i, o + 0.005, 3.93, 0.17, 0.03, 0.17) for i in range(10)], T_LACE)
        muqarnas_line(fc, -2, 2, o, 4.12, 2, 0.20, 0.09, 0.11)
    f("s", 0, -y, 4.38, 4.0, 0.52, 0.07, MARBLE, 0.0)
    f("s", 0, -y, 0.05, 4.0, 0.56, 0.10, MARBLE, 0.0)
    solid((4, 0.4, 0.8), (0, y, 4.0))
    solid((4, 0.56, 0.10), (0, y, 0.05))


def arch_points(kind, w, zs, n=20):
    """Corba d'arc en coordenades de façana, centrada a u = 0."""
    return [(a, zs + b) for a, b in arc_curve(kind, w, n)]


@asset("GRX_TechoMocarabes", "Sostre de mocàrabs", "modul", "granada", budget=15000)
def sostre_mocarabs():
    """Cobreix 4 × 4 m: es posa sobre quatre murs. Per dins, anells de prismes penjants; per fora, llanterna i teulada."""
    H = 2.05
    holes = {fc: [arched_hole(s * 0.62, 0.62, 0.46, 1.12) for s in (-1, 1)] for fc in "snew"}
    body(-2, 2, -2, 2, H, holes, t=0.16, mat=LIME, bevel=0.0, collide=False)
    for fc in "snew":
        for s in (-1, 1):
            u, z, w, h = arched_hole(s * 0.62, 0.62, 0.46, 1.12)
            c = arch_panel(fc, u, 0.62, w, h, 1.12, "mig", 2 - 0.15, 2 - 0.02, YES, 0.46, 8)
            arch_band(fc, c, 1.98, 0.06, 0.05, YESC, 0.5)
            f(fc, u, 1.87, z, w, 0.03, h, "MAT_KcGlassAmber", 0.0)
            sebka(fc, u, 1.90, z, w, h, 0.16, 0.022, 0.025, WOOD, 0.0, 1.0)
        f(fc, 0, 2.02, 0.16, 4.08 if fc in "sn" else 4.0, 0.08, 0.32, BRICK, 0.0)
        f(fc, 0, 2.015, 0.42, 4.0, 0.03, 0.10, TURQ, 0.0)
        eave(fc, -2.0, 2.0, 2.0, H + 0.02, 0.45, 0.40)
    e, z0, zr = 0.62, H + 0.06, H + 1.45
    q = [(-2 - e, -2 - e), (2 + e, -2 - e), (2 + e, 2 + e), (-2 - e, 2 + e)]
    for a, b in zip(q, q[1:] + q[:1]):
        roof_plane((*a, z0), (*b, z0), (0, 0, zr), (0, 0, zr), 0.32, 3)
        ridge(P, (*a, z0 + 0.06), (0, 0, zr + 0.06), 0.0, 0.10)
    finial(0, 0, zr + 0.02, 0.8)
    # Interior: fris, petxines de cantonada i cúpula
    for fc, o in (("s", -1.84), ("n", -1.84), ("e", -1.84), ("w", -1.84)):
        f(fc, 0, o + 0.02, 0.20, 3.68, 0.06, 0.40, YES, 0.0)
        f(fc, 0, o + 0.03, 0.42, 3.68, 0.08, 0.06, BRASS, 0.0)
        f(fc, 0, o + 0.03, 0.03, 3.68, 0.08, 0.06, YESC, 0.0)
    for i in range(4):
        a = pi / 4 + pi / 2 * i
        d = Vector((cos(a), sin(a), 0))
        g = Vector((-d.y, d.x, 0))
        for k, (r, m) in enumerate(((2.50, 1), (2.30, 2), (2.08, 3), (1.88, 4))):
            sites = [(d * r + g * (j - (m - 1) / 2) * 0.36 + Vector((0, 0, 0.30 + 0.13 * k)), g, -d, 0.36, 0.36) for j in range(m)]
            cells(sites, (ALAB, YESC)[k % 2], 0.17, 0.12)
            q, sx, sy = 3.68 - r * 2 ** 0.5, (1 if d.x > 0 else -1), (1 if d.y > 0 else -1)
            add(prism_xy([(sx * 1.85, sy * 1.85), (sx * (1.85 - q - 0.04), sy * 1.85), (sx * 1.85, sy * (1.85 - q - 0.04))], 0.30 + 0.13 * k, 0.62, YES))
    # Platafó pla entre el quadrat dels murs i el cercle de la cúpula
    m = 32
    dirs = [(cos(tau * i / m + pi / 4), sin(tau * i / m + pi / 4)) for i in range(m + 1)]
    edge = [(1.86 / max(abs(c), abs(s)) * c, 1.86 / max(abs(c), abs(s)) * s, 0.61) for c, s in dirs]
    one_sided([(edge[i], edge[i + 1], (1.79 * dirs[i + 1][0], 1.79 * dirs[i + 1][1], 0.61), (1.79 * dirs[i][0], 1.79 * dirs[i][1], 0.61)) for i in range(m)], YES, "Plafo", -1)
    muqarnas_dome(0, 0, 0.62, 1.80, 1.75, 8, 26, (ALAB, YESC), 0.12, BLUE_T)
    for k, (r, z, n) in enumerate(((1.72, 0.80, 14), (1.42, 1.38, 14))):
        cells([((r * cos(tau * (i + 0.5) / n), r * sin(tau * (i + 0.5) / n), z), (-sin(tau * (i + 0.5) / n), cos(tau * (i + 0.5) / n), 0), (-cos(tau * (i + 0.5) / n), -sin(tau * (i + 0.5) / n), 0), 0.13, 0.20) for i in range(n)], (TURQ, BRASS)[k], 0.10, 0.10)
    turn([(0.36, 0), (0.30, 0.06), (0, 0.07)], YES, (0, 0, 2.33), segs=16)
    star_lamp((0, 0, 1.55), 0.20, rod=0.60)
    for fc in "snew":
        solid((4, 0.16, H) if fc in "sn" else (0.16, 4, H), place(fc, 0, 1.92, H / 2))
    solid((4, 4, 0.4), (0, 0, H + 0.35))


@asset("GRX_Alfarje", "Alfarge de fusta", "modul", "granada", budget=12000)
def alfarge():
    """Sostre pla de 4 × 4 m i 0,40 m de gruix: jàsseres, llaceria d'estels i arrocab; a sobre es pot caminar."""
    f("s", 0, 0, 0.33, 4.0, 4.0, 0.14, BRICK, 0.0)
    f("s", 0, 0, 0.235, 3.99, 3.99, 0.05, "MAT_KcVarnishedWood", 0.0)
    for fc in "snew":
        # Arrocab: taula pintada i motllura arran de paret
        f(fc, 0, 1.94, 0.10, 4.0 if fc in "sn" else 3.76, 0.12, 0.24, WOOD, 0.0)
        f(fc, 0, -1.875, 0.10, 3.7, 0.03, 0.13, T_LACE, 0.0)
        f(fc, 0, 1.86, 0.015, 3.76, 0.06, 0.05, BRASS, 0.0)
    n = 5
    st = 3.76 / n
    for i in range(1, n):
        x = -1.88 + st * i
        f("s", x, 0, 0.085, 0.13, 3.78, 0.25, WOOD, 0.008)
        f("s", x, 0, -0.045, 0.05, 3.70, 0.02, BRASS, 0.0)
    for i in range(1, n):
        f("s", 0, 1.88 - st * i, 0.135, 3.76, 0.11, 0.16, WOOD, 0.008)
    def star_under(x, y, r, z, h, mat, turn_=pi / 8):
        pts = star(r, turn_=turn_)
        add(loft([[(x + a, y + b, z + q) for a, b in pts] for q in (0.0, h)], "EstelSostre", mat))
    for i in range(n):
        for k in range(n):
            x, y = -1.88 + st * (i + 0.5), -1.88 + st * (k + 0.5)
            star_under(x, y, 0.29, 0.18, 0.06, WOOD)
            star_under(x, y, 0.20, 0.155, 0.05, TURQ if (i + k) % 2 else "MAT_KcVarnishedWood", 0.0)
            if (i + k) % 2 == 0:
                # Pinya de mocàrab daurada
                turn([(0, -0.10), (0.03, -0.08), (0.05, -0.03), (0.09, 0.0), (0.09, 0.04)], BRASS, (x, y, 0.13), segs=8, angle=25)
            else:
                star_under(x, y, 0.09, 0.135, 0.04, BRASS)
            for a in range(4):
                t = pi / 4 + pi / 2 * a
                add(bar3((x + 0.17 * cos(t), y + 0.17 * sin(t), 0.20), (x + 0.44 * cos(t), y + 0.44 * sin(t), 0.20), 0.035, 0.05, WOOD, 0.0))
    solid((4, 4, 0.40), (0, 0, 0.20))
    anchor("light", (0, 0, -0.3))


@asset("GRX_AlbercaArrayanes", "Bassa llarga amb murta", "modul", "granada", budget=15000)
def bassa():
    """Tarima de marbre de 14 × 7 m i 0,32 m d'alt amb la bassa, dues bardisses de murta i una font rodona a cada cap."""
    X, Y, h = 7.0, 3.5, 0.32
    px, py = 4.6, 1.15
    for s in (-1, 1):
        f("s", 0, s * (Y + py) / 2, h / 2, 2 * X, Y - py, h, MARBLE, 0.0)
        f("s", s * (X + px) / 2, 0, h / 2, X - px, 2 * py + 0.02, h, MARBLE, 0.0)
        solid((2 * X, Y - py, h), (0, s * (Y + py) / 2, h / 2))
        solid((X - px, 2 * py, h), (s * (X + px) / 2, 0, h / 2))
        # Vora de la bassa
        f("s", 0, s * (py + 0.02), h + 0.015, 2 * px + 0.30, 0.26, 0.07, ALAB, 0.012)
        f("e", 0, s * (px + 0.02), h + 0.013, 2 * py - 0.2, 0.26, 0.07, ALAB, 0.012)
        hedge(-px + 0.1, px - 0.1, *sorted((s * 1.62, s * 2.32)), h - 0.02, h + 0.62, 5 + s, 95, False)
        solid((2 * px - 0.2, 0.70, 0.95), (0, s * 1.97, 0.47))
        f("s", 0, s * 1.97, h + 0.03, 2 * px + 0.06, 0.92, 0.09, BRICK, 0.0)
        # Font de tassa arran de terra i canaló fins a la bassa
        x = s * 5.75
        turn([(0.62, 0.0), (0.62, 0.05), (0.54, 0.09), (0.40, 0.02), (0, 0.0)], MARBLE, (x, 0, h), segs=24, angle=30)
        turn([(0, 0.0), (0.46, 0.0), (0.46, 0.012), (0, 0.012)], WATER, (x, 0, h + 0.045), segs=24)
        turn([(0.05, 0), (0.03, 0.10), (0.07, 0.16), (0.02, 0.20), (0, 0.26)], BRASS, (x, 0, h), segs=8)
        f("s", s * 4.98, 0, h + 0.012, 0.52, 0.20, 0.03, TURQ, 0.0)
        f("s", s * 4.98, 0, h + 0.030, 0.52, 0.13, 0.012, WATER, 0.0)
        for q in (-1, 1):
            f("s", s * 4.98, q * 0.13, h + 0.02, 0.50, 0.06, 0.06, ALAB, 0.0)
        # Graó perimetral
        f("s", 0, s * (Y + 0.17), 0.08, 2 * X + 0.68, 0.36, 0.16, ALAB, 0.012)
        f("e", 0, s * (X + 0.17), 0.08, 2 * Y - 0.02, 0.36, 0.16, ALAB, 0.012)
        solid((2 * X + 0.68, 0.36, 0.16), (0, s * (Y + 0.17), 0.08))
        solid((0.36, 2 * Y, 0.16), (s * (X + 0.17), 0, 0.08))
        f("s", 0, s * 2.92, h + 0.006, 2 * X - 0.6, 0.18, 0.012, T_WAVE, 0.0)
        f("e", 0, s * (X - 0.38), h + 0.006, 5.62, 0.18, 0.012, T_WAVE, 0.0)
        for q in (-1, 1):
            star_floor(s * 5.75, q * 1.75, h, 0.46, T_STAR, 0.012)
            flowerpot(s * 6.72, q * 3.18, h, 0.21, 3, WHITE_T, "MAT_KcClothRed", 40)
            # Llum arran de terra a cada cantonada de la bassa
            star_floor(s * (px + 0.02), q * (py + 0.02), h + 0.05, 0.10, WARM, 0.012)
    f("s", 0, 0, 0.03, 2 * px, 2 * py, 0.05, TURQ, 0.0)
    f("s", 0, 0, h - 0.07, 2 * px + 0.02, 2 * py + 0.02, 0.012, WATER, 0.0)
    solid((2 * px, 2 * py, 0.06), (0, 0, 0.03))
    rng = Random(9)
    for i in range(16):
        x, y, r = rng.uniform(-px + 0.5, px - 0.5), rng.uniform(-0.8, 0.8), rng.uniform(0.09, 0.17)
        pts = [(x + r * cos(t), y + r * sin(t)) for t in [0.3 + i + (tau - 0.5) * k / 9 for k in range(10)]] + [(x, y)]
        add(prism_xy(pts, h - 0.066, h - 0.056, LEAF2 if i % 3 else LEAF))
    anchor("light", (0, 0, 0.8))


@asset("GRX_FuenteLeones", "Font de lleons", "modul", "granada", budget=15000)
def font_lleons():
    """Dotze lleons de marbre i una tassa de dotze cares, 4,6 m de base; l'aigua surt per les boques cap a la rasa."""
    dod = [(cos(tau * i / 12), sin(tau * i / 12)) for i in range(12)]
    add(prism_xy([(2.3 * a, 2.3 * b) for a, b in dod], 0.0, 0.12, ALAB, 0.02))
    L._shade(add(closed_loft([[(r * a, r * b, z) for r, z in ((2.05, 0.10), (2.05, 0.20), (1.99, 0.22), (1.90, 0.20), (1.90, 0.10))] for a, b in dod], "Rasa", MARBLE)), 25.0)
    add(prism_xy([(1.95 * a, 1.95 * b) for a, b in dod], 0.10, 0.155, WATER))
    add(prism_xy([(1.52 * a, 1.52 * b) for a, b in dod], 0.10, 0.24, MARBLE, 0.02))
    lions(12, 1.06, 0.23, 0.92, 820)
    # Raigs d'aigua de cada lleó
    for i in range(12):
        a = tau * (i + 0.5) / 12
        pts = [(1.06 + 0.735 + 0.16 * t, 0.23 + 0.59 - 0.62 * t * t) for t in (0.0, 0.35, 0.7, 1.0)]
        add(tube([(r * cos(a), r * sin(a), z) for r, z in pts], 0.011, WATER, 1, 5))
    # Tassa: cares amb faixa tallada i vora de motllura
    prof = ((0.70, 0.86), (1.05, 0.87), (1.30, 1.02), (1.42, 1.12), (1.42, 1.36), (1.47, 1.38), (1.47, 1.44), (1.32, 1.44), (1.25, 1.36), (1.02, 1.14), (0.70, 1.08))
    L._shade(add(closed_loft([[(r * a, r * b, z) for r, z in prof] for a, b in dod], "Tassa", MARBLE)), 25.0)
    for i in range(12):
        a = tau * (i + 0.5) / 12
        with group((0, 0, 0), (0, 0, a + pi / 2)):
            ap = 1.42 * cos(pi / 12)
            f("s", 0, ap + 0.004, 1.24, 0.60, 0.016, 0.17, YESC, 0.0)
            star_plate("s", 0, ap + 0.008, 1.24, 0.065, 0.014, MARBLE)
            for s in (-1, 1):
                star_plate("s", s * 0.20, ap + 0.008, 1.24, 0.045, 0.012, BRASS)
    add(prism_xy([(1.28 * a, 1.28 * b) for a, b in dod], 1.30, 1.35, WATER))
    turn([(0.62, 0.0), (0.46, 0.08), (0.40, 0.30), (0.52, 0.55), (0.72, 0.64)], MARBLE, (0, 0, 0.24), segs=24)
    turn([(0.16, 0), (0.10, 0.12), (0.17, 0.24), (0.08, 0.34), (0.10, 0.46), (0.24, 0.52), (0.26, 0.56), (0, 0.56)], MARBLE, (0, 0, 1.08), segs=16)
    turn([(0.03, 0), (0.05, 0.06), (0.02, 0.12), (0, 0.18)], BRASS, (0, 0, 1.63), segs=8)
    for k in range(4):
        with group((0, 0, 0), (0, 0, pi / 2 * k)):
            f("s", 0, 2.16, 0.125, 0.34, 0.30, 0.03, TURQ, 0.0)
    solid((4.3, 2.4, 0.12), (0, 0, 0.06))
    solid((2.4, 4.3, 0.12), (0, 0, 0.06))
    for i in range(3):
        solid((3.1, 1.7, 1.42), (0, 0, 0.71), 60 * i)
    anchor("light", (0, 0, 2.1))


@asset("GRX_ZocaloAlicatado", "Mur amb sòcol d'enrajolat", "modul", "granada", budget=9000)
def socol():
    """Mur de 4 × 3,2 m: enrajolat d'estels amb merletets, plafó de guix calat i fris. Per darrere, sòcol de llaços."""
    add(wall("s", -2, 2, 0, 3.2, -T, 0, LIME, (), None, 0.0))
    tile_dado("s", -2, 2, 0.0, 1.35)
    # Tres plafons d'arc cec amb sebka sobre fons vidriat
    for u in (-1.30, 0.0, 1.30):
        w = 1.12
        f("s", u, 0.006, 2.22, w - 0.06, 0.016, 0.98, TURQ if u else "MAT_KcRedPlaster", 0.0)
        sebka("s", u, 0.010, 2.22, w - 0.06, 0.98, 0.21, 0.034, 0.028, YES, 0.24, 1.35)
        c = arch_panel("s", u, 1.73, w, 1.0, 2.08, "lobulat", 0.0, 0.055, YES, 0.80)
        arch_band("s", c, 0.055, 0.035, 0.022, YESC, 0.34)
        alfiz("s", u, 0.0, 1.70, 2.74, w - 0.02, 0.05, 0.07, YESC)
    for u in (-0.65, 0.65, -1.93, 1.93):
        f("s", u, 0.02, 2.24, 0.10, 0.05, 1.06, YES, 0.0)
    f("s", 0, 0.018, 2.97, 4.0, 0.045, 0.28, YES, 0.0)
    many("s", [(-1.8 + 0.4 * i, 0.043, 2.97, 0.15, 0.02, 0.15) for i in range(10)], T_LACE)
    for z in (2.82, 3.13):
        f("s", 0, 0.03, z, 4.0, 0.06, 0.035, BRASS, 0.0)
    moulding("s", -2, 2, 0.0, 3.13, ((0.03, 0.0), (0.09, 0.03), (0.09, 0.06), (0.0, 0.07)), YESC)
    tile_dado("n", -2, 2, T, 1.10, 0.0, T_LACE)
    f("n", 0, T + 0.015, 2.92, 4.0, 0.03, 0.40, YES, 0.0)
    for z in (2.70, 3.14):
        f("n", 0, T + 0.02, z, 4.0, 0.04, 0.04, YESC, 0.0)
    solid((4, T, 3.2), (0, T / 2, 1.6))


@asset("GRX_VentanaGeminada", "Finestra geminada", "modul", "granada", budget=14000)
def finestra_geminada():
    """Mur de 4 × 3,2 m amb una finestra de dos arcs sobre columneta, ampit d'enrajolat i gelosia a dalt."""
    w, z0, zs, h = 1.86, 0.62, 1.78, 2.02
    hole = rect_hole(0, z0, w, h)
    add(wall("s", -2, 2, 0, 3.2, -T, 0, LIME, [hole], None, 0.0))
    for s in (-1, 1):
        c = arch_panel("s", s * w / 4, zs, w / 2, 0.86, zs + 0.24, "lobulat", -T / 2 - 0.09, -T / 2 + 0.09, YES, 0.66)
        for fc, o in (("s", -T / 2 + 0.09), ("n", T / 2 + 0.09)):
            arch_band(fc, c, o, 0.040, 0.028, YESC, 0.22)
        small_column(s * (w / 2 - 0.075), T / 2, z0 + 0.05, zs, 0.050, segs=12, box_=False)
        for fc, o in (("s", 0.0), ("n", T)):
            # Brancals enrajolats
            f("e" if s < 0 else "w", T / 2, -(w / 2) + 0.008, z0 + 0.55, T - 0.02, 0.02, 1.0, T_WAVE, 0.0)
            star_plate(fc, s * 1.42, o - 0.005, 1.95, 0.24, 0.035, YES)
            star_plate(fc, s * 1.42, o + 0.025, 1.95, 0.15, 0.025, TURQ, turn_=pi / 8)
            star_plate(fc, s * 1.42, o + 0.045, 1.95, 0.07, 0.02, BRASS)
            break
    small_column(0, T / 2, z0 + 0.05, zs, 0.055, segs=12, box_=False)
    f("s", 0, -T / 2, zs + 0.45, 0.10, 0.22, 0.90, YESC, 0.0)
    f("s", 0, -T / 2, z0 + 0.02, w + 0.02, T + 0.16, 0.07, MARBLE, 0.012)
    for fc, o in (("s", 0.0), ("n", T)):
        tile_dado(fc, -2, -w / 2 - 0.10, o, 1.05, detail=False)
        tile_dado(fc, w / 2 + 0.10, 2, o, 1.05, detail=False)
        tile_dado(fc, -w / 2 - 0.10, w / 2 + 0.10, o, 0.50, crown=False, detail=False)
        # Alfís ample de guix amb tres gelosies petites
        alfiz(fc, 0, o, z0 + 0.62, z0 + h + 0.02, w + 0.04, 0.15, 0.045, YES)
        f(fc, 0, o + 0.012, 2.95, 2.60, 0.03, 0.42, YES, 0.0)
        for u in (-0.85, 0.0, 0.85):
            f(fc, u, o + 0.030, 2.95, 0.56, 0.02, 0.28, DARK, 0.0)
            sebka(fc, u, o + 0.036, 2.95, 0.56, 0.28, 0.115, 0.018, 0.018, YESC, 0.0, 1.0)
            alfiz(fc, u, o + 0.02, 2.80, 3.09, 0.56, 0.03, 0.05, YESC)
        f(fc, 0, o + 0.02, 3.17, 4.0, 0.05, 0.06, BRASS, 0.0)
    solid((4, T, z0), (0, T / 2, z0 / 2))
    for s in (-1, 1):
        solid((2 - w / 2, T, 3.2 - z0), (s * (2 + w / 2) / 2, T / 2, (3.2 + z0) / 2))
    solid((w, T, 0.75), (0, T / 2, 2.82))
    anchor("light", (0, T + 0.4, 2.6))
