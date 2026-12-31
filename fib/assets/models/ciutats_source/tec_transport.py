"""Tecnat d'Al-Andalus, control i transport: el que uneix els dos nivells i el que els separa.

La càpsula corre pel rail al llarg de X, com els trens del Kit Ciudad: es posa a la cota
`RAIL` del tram. La porta té una cara per a cada nivell.
"""
from tec_parts import *  # noqa: F401,F403

RAIL = 4.62


@asset("TEC_PalVeu", "Pal de veu i càmera", "carrer", "tecnat", prop=True, budget=8000)
def pal_veu():
    """Fust de ceràmica de 5 m amb quatre campanes de veu, un ull d'estel que mira a -Y i un fanal."""
    octo([(0, 0), (0.42, 0), (0.42, 0.10), (0.34, 0.14), (0.34, 0.62), (0.40, 0.68), (0.40, 0.76), (0, 0.76)], MARBLE)
    octo([(0.30, 0.18), (0.352, 0.18), (0.352, 0.58), (0.30, 0.58)], TILE)
    turn([(0, 0.75), (0.24, 0.75), (0.20, 0.82), (0.115, 0.98), (0.105, 1.10), (0.075, 3.70), (0, 3.70)], IVORY, segs=18)
    for z, r in ((1.06, 0.12), (1.85, 0.104), (2.65, 0.094)):
        turn([(0, -0.05), (r, -0.05), (r * 1.25, 0), (r, 0.05), (0, 0.05)], BRASS, (0, 0, z), segs=16)
    turn([(0, 0), (0.106, 0), (0.100, 0.52), (0, 0.52)], TURQ, (0, 0, 1.18), segs=18)
    # Campanes: flors de llautó amb la gola de ceràmica
    for i in range(4):
        a = pi / 4 + pi / 2 * i
        with group((0, 0, 3.12), (0, 0, a)):
            add(tube([(0.05, 0, -0.10), (0.15, 0, 0.05), (0.26, 0, 0.09)], 0.024, BRASS, 3, 7, 0.030))
            with group((0.24, 0, 0.09), (0, radians(104), 0)):
                hoop([(0.032, 0.0), (0.045, 0.13), (0.085, 0.24), (0.165, 0.31), (0.180, 0.315), (0.170, 0.330), (0.150, 0.322), (0.070, 0.25), (0.030, 0.13), (0.022, 0.01)], BRASS, 16)
                turn([(0, 0.10), (0.036, 0.13), (0.076, 0.252), (0.06, 0.24), (0, 0.20)], IVORY, segs=16)
                turn([(0, 0.18), (0.030, 0.19), (0.020, 0.27), (0, 0.29)], BRASS, segs=10)
    # Fanal d'estel i cap amb l'ull
    turn([(0, 0), (0.09, 0), (0.12, 0.08), (0.17, 0.12), (0.17, 0.16), (0, 0.16)], BRASS, (0, 0, 3.64), segs=16)
    star_lamp((0, 0, 3.93), 0.17, light=False)
    turn([(0, 0), (0.17, 0), (0.19, 0.03), (0.17, 0.06), (0, 0.06)], BRASS, (0, 0, 4.10), segs=16)
    z = 4.36
    ball(0.21, (0, 0, z), IVORY, segs=22)
    turn([(0.205, 0.05), (0.212, 0.07), (0.17, 0.15), (0.10, 0.205), (0, 0.225)], TURQ, (0, 0, z), segs=20)
    ring(0.208, 0.010, (0, 0, z + 0.055), BRASS, a=28, b=5)
    for i in range(8):
        a = tau * (i + 0.5) / 8
        add(tube([(q * cos(a), q * sin(a), z + k) for q, k in ((0.214, 0.06), (0.173, 0.153), (0.102, 0.208), (0.01, 0.228))], 0.006, BRASS, 2, 5))
    with group((0, -0.165, z - 0.035), (0.20, 0, 0)):
        turn([(0, -0.03), (0.126, -0.03), (0.130, 0.012), (0.112, 0.036), (0, 0.036)], BRASS, (0, 0, 0), (pi / 2, 0, 0), 24)
        star_plate("s", 0, 0.030, 0, 0.110, 0.012, MARBLE)
        turn([(0, 0.03), (0.074, 0.03), (0.066, 0.054), (0.038, 0.071), (0, 0.077)], "MAT_Charcoal", (0, 0, 0), (pi / 2, 0, 0), 20)
        turn([(0, 0.055), (0.053, 0.055), (0.054, 0.066), (0.030, 0.079), (0, 0.079)], COOL, (0, 0, 0), (pi / 2, 0, 0), 20)
        turn([(0, 0.07), (0.029, 0.07), (0.023, 0.088), (0, 0.094)], "MAT_Charcoal", (0, 0, 0), (pi / 2, 0, 0), 14)
    for i in range(1, 6):
        a = -pi / 2 + tau * i / 6
        with group((0.203 * cos(a), 0.203 * sin(a), z - 0.03), (0, 0, a + pi / 2)):
            star_plate("s", 0, -0.010, 0, 0.055, 0.020, BRASS)
    finial(0, 0, z + 0.21, 0.42)
    octo_solid(0.40, 0, 0.76)
    solid((0.24, 0.24, 3.8), (0, 0, 2.6))
    anchor("light", (0, -0.35, 3.9))


@asset("TEC_PortaNivells", "Porta entre nivells", "edifici", "tecnat", budget=24000)
def porta_nivells():
    """9 × 2 m i 7,9 m d'alt; pas lliure de 1,6 × 2,8 m. Al davant (-Y), el nivell dels mutants; al darrere, calç i fusta."""
    x, y, h = 4.0, 0.80, 5.7
    # Dues meitats: estuc cap a fora, calç cap als humans
    front, back = (0, 2.10, 3.0, 4.20), (0, 1.75, 2.80, 3.50)
    add(wall("s", -x, x, 0, h, 0.0, y, STUCCO, [front], None, 0.0))
    add(wall("n", -x, x, 0, h - 0.7, 0.0, y, LIME, [back], None, 0.0))
    fc = arch_panel("s", 0, 0, 3.0, 4.20, 2.02, "ferradura", 0.10, y - 0.002, LACE, inner=2.30)
    bc = arch_panel("n", 0, 0, 2.80, 3.50, 1.95, "mig", 0.10, y - 0.002, LIME, inner=2.30)
    # Cara dels mutants
    arch_band("s", fc, y, 0.22, 0.07, LACE, 2.0)
    arch_band("s", [(u * 1.10, 2.02 + (z - 2.02) * 1.10) for u, z in fc], y, 0.05, 0.09, BRASS, 1.9)
    for s in (-1, 1):
        a, b = sorted((s * 1.62, s * 2.98))
        dado("s", a, b, y, 1.50)
        f("s", s * 1.78, y + 0.03, 3.05, 0.09, 0.07, 3.0, BRASS, 0.0)
        star_plate("s", s * 2.42, y, 3.35, 0.34, 0.02, WARM)
        star_ring("s", s * 2.42, y, 3.35, 0.43, 0.075, 0.05, BRASS)
        star_plate("s", s * 1.42, y + 0.001, 4.08, 0.20, 0.035, TURQ)
        for z in (2.45, 4.25):
            star_plate("s", s * 2.42, y, z, 0.15, 0.03, TURQ)
        anchor("light", (s * 2.42, -y - 0.4, 3.35))
    f("s", 0, y + 0.03, 4.58, 3.66, 0.07, 0.09, BRASS, 0.0)
    f("s", 0, y + 0.004, 5.02, 5.90, 0.03, 0.74, LACE, 0.0)
    star_screen("s", 0, y + 0.035, 5.02, 5.60, 0.62, 0.62, 0.035, 0.05, BRASS, SOLAR)
    for i in range(9):
        star_plate("s", -2.489 + 0.6222 * i, y + 0.03, 5.02, 0.085, 0.05, WARM if i % 2 == 0 else BRASS)
    cornice(-x, x, -y, y - 0.9, h - 0.14, "sew", ((0.03, 0.0), (0.06, 0.04), (0.06, 0.12), (0.18, 0.20), (0.18, 0.30)), MARBLE)
    f("s", 0, 0.35, h + 0.07, 2 * x + 0.02, 0.88, 0.14, STUCCO, 0.0)
    stepped("s", -2.95, 2.95, y + 0.02, h + 0.13, 0.24, 0.84, 0.62)
    emblem_tec("s", 0, y + 0.02, 4.18, 0.30, BRASS, TURQ, 0.05)
    # Torretes amb cúpula, només a la banda de dalt
    for s in (-1, 1):
        cx, cy = s * 3.55, -0.62
        f("s", cx, -cy, 0.20, 1.24, 1.24, 0.40, MARBLE, 0.02)
        f("s", cx, -cy, 3.10, 1.06, 1.06, 5.60, STUCCO, 0.02)
        for face, u, o in (("s", cx, -cy + 0.53), ("e" if s > 0 else "w", cy, abs(cx) + 0.53)):
            f(face, u, o + 0.010, 1.00, 0.90, 0.022, 1.15, TILE, 0.0)
            f(face, u, o + 0.018, 1.60, 0.94, 0.040, 0.05, BRASS, 0.0)
            niche_ = [(u + a, 3.55 + b) for a, b in arc_curve("ferradura", 0.46, 16)]
            add(flat(face, [(niche_[0][0], 2.05)] + niche_ + [(niche_[-1][0], 2.05)], o - 0.01, o + 0.014, FROST, "Vidre"))
            arch_band(face, niche_, o, 0.07, 0.05, BRASS, 1.50)
            star_plate(face, u, o + 0.012, 3.58, 0.13, 0.016, WARM)
            star_plate(face, u, o + 0.012, 2.90, 0.09, 0.016, COOL)
            star_plate(face, u, o, 4.75, 0.26, 0.03, TURQ)
            star_ring(face, u, o, 4.75, 0.33, 0.05, 0.045, BRASS)
        pts = [(cx + a * 0.53, cy + b * 0.53) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        sweep(pts, 5.72, closed_profile(((0.03, 0.0), (0.05, 0.05), (0.05, 0.14), (0.14, 0.20), (0.14, 0.30), (0.0, 0.34))), MARBLE)
        octo([(0, 5.95), (0.46, 5.95), (0.46, 6.52), (0.54, 6.58), (0.54, 6.68), (0, 6.68)], STUCCO, (cx, cy, 0))
        for i in range(8):
            with group((cx, cy, 0), (0, 0, tau * i / 8)):
                star_plate("s", 0, 0.458, 6.26, 0.13, 0.016, WARM)
        dome(cx, cy, 6.66, 0.48, 0.52, TURQ, 20, 8, BRASS, 0.035, 1.15)
        finial(cx, cy, 7.14, 0.72)
        solid((1.20, 1.20, 7.0), (cx, cy, 3.5))
    # Cara dels humans: llisa, amb rajola, llinda de fusta i un ull rodó al mig
    arch_band("n", bc, y, 0.18, 0.05, GLAZED, 1.95)
    for a, b in ((-x, -1.34), (1.34, x)):
        tile_band("n", a, b, y, 0.95)
    f("n", 0, y - 0.35, h - 0.66, 2 * x + 0.10, 0.86, 0.10, PLAIN, 0.01)
    tiles(P, (x + 0.05, y + 0.18, h - 0.58), (-x - 0.05, y + 0.18, h - 0.58), (x + 0.05, 0.05, h - 0.20), (-x - 0.05, 0.05, h - 0.20), 2, sag=0.0, rafters=False)
    f("n", 0, 0.10, h - 0.32, 2 * x, 0.22, 0.75, LIME, 0.0)
    f("n", 0, y + 0.012, h - 0.90, 2 * x, 0.024, 0.09, LINE, 0.0)
    number_tile("n", 0, y, 3.62, "NIVEL 1", 0.17)
    for s in (-1, 1):
        f("n", s * 2.75, y + 0.24, 0.40, 1.9, 0.44, 0.09, GLAZED, 0.012)
        f("n", s * 2.75, y + 0.20, 0.18, 1.7, 0.34, 0.36, LIME, 0.0)
        solid((1.9, 0.44, 0.45), (s * 2.75, y + 0.22, 0.225))
        plant_pot(s * 1.55, y + 0.30, 0, 0.18, 2)
        lamp_box("n", s * 1.75, y, 2.45)
    turn([(0, 0), (0.16, 0), (0.16, 0.03), (0.11, 0.05), (0, 0.05)], GLAZED, (0, y - 0.005, 4.32), (-pi / 2, 0, 0), 24)
    turn([(0, 0.03), (0.085, 0.03), (0.06, 0.075), (0, 0.09)], "MAT_Charcoal", (0, y, 4.32), (-pi / 2, 0, 0), 18)
    # Pas: llindar que mira qui passa i dues fulles mig recollides
    f("s", 0, 0, 0.02, 2.40, 2 * y + 0.20, 0.05, MARBLE, 0.0)
    for v in (-0.52, 0.52):
        f("s", 0, v, 0.048, 2.28, 0.06, 0.012, WARM if v > 0 else BRASS, 0.0)
    star_top(0, -0.05, 0.045, 0.42, TILE, 0.008, 0.02)
    f("s", 0, 0, 3.62, 2.9, 0.24, 1.55, STUCCO, 0.0)
    for face in "sn":
        f(face, 0, 0.125, 2.88, 2.34, 0.03, 0.06, BRASS, 0.0)
    for s in (-1, 1):
        f("s", s * 1.32, 0, 1.45, 0.34, 0.22, 2.9, STUCCO, 0.0)
        star_screen("s", s * 1.0, 0.0, 1.45, 0.42, 2.72, 0.42, 0.022, 0.03, BRASS, FROST)
        for k in range(3):
            f("e" if s < 0 else "w", 0.42, -1.155, 0.55 + 0.55 * k, 0.10, 0.03, 0.34, BRASS, 0.0)
            star_plate("e" if s < 0 else "w", -0.42, -1.150, 0.55 + 0.55 * k, 0.10, 0.02, COOL)
        solid((x - 1.17, 2 * y, h), (s * (x + 1.17) / 2, 0, h / 2))
        solid((0.40, 0.2, 2.9), (s * 1.0, 0, 1.45))
    solid((2.34, 2 * y, h - 3.2), (0, 0, 3.2 + (h - 3.2) / 2))
    anchor("door", (0, -y, 0.04), 0, 1.6, 2.8)
    anchor("door", (0, y, 0.04), 180, 1.6, 2.8)
    anchor("light", (0, 0, 2.6))
    anchor("npc", (1.9, -y - 0.8, 0), 0)


@asset("TEC_CapsulaTransport", "Càpsula de transport", "vehicle", "tecnat", budget=14000)
def capsula_transport():
    """Closca de vidre i ceràmica de 5 × 2 m i 2,7 m d'alt; corre al llarg de X. La base (z = 0) s'asseu al cap del rail."""
    half, zc = 2.45, 1.12

    def oval(k, p=0.42):
        return egg(k, half, p)
    xs = [half * sin(pi / 2 * t / 11) for t in range(-11, 12)]
    obj = add(loft([[(x, y, zc + z) for x, y, z in row] for row in pod(xs, oval(0.98), oval(0.74, 0.55), -1, 18)], "Closca", IVORY))
    L._shade(obj, 50.0)
    wide, tall = oval(0.965), oval(1.22, 0.5)
    sheet_open([[(x, y, zc + 0.03 + z) for x, y, z in row] for row in pod(xs, wide, tall, 1, 18)], CLEAR)
    rim = [(x, s * oval(1.0)(x), zc) for s, order in ((-1, xs), (1, xs[::-1])) for x in order]
    add(tube(rim + rim[:1], 0.050, BRASS, 1, 8))
    low = [(x, s * oval(0.90)(x), zc - 0.30 * max(0.1, 1 - (abs(x) / half) ** 3.2) ** 0.55) for s, order in ((-1, xs), (1, xs[::-1])) for x in order]
    add(tube(low + low[:1], 0.018, TURQ, 1, 6))
    for x in (-1.75, -0.55, 0.55, 1.75):
        w, d = wide(x) + 0.006, tall(x) + 0.006
        add(tube([(x, w * cos(pi * j / 18), zc + 0.03 + d * abs(sin(pi * j / 18)) ** 0.85) for j in range(19)], 0.030, BRASS, 1, 7))
    for s in (-0.42, 0.42):
        line = []
        for x in xs[2:-2]:
            line.append((x, wide(x) * s, zc + 0.034 + tall(x) * (1 - s * s) ** 0.425))
        add(tube(line, 0.022, BRASS, 1, 6))
    # Sostre de plaques entre els dos nervis, amb el remat
    rows = []
    for x in [t for t in xs if abs(t) < 1.76]:
        rows.append([(x, wide(x) * q, zc + 0.045 + tall(x) * (1 - q * q) ** 0.425) for q in (-0.40, -0.2, 0.0, 0.2, 0.40)])
    sheet_open(rows, SOLAR)
    for s in (-1, 1):
        # Porta: dues fulles entre els nervis centrals, amb estel i tirador
        a = place("s", 0, 0.955, 0)
        for u in (-0.03, 0.03):
            add(tube([(u, s * -a[1], zc + 0.02), (u, s * (0.965 * 0.94), zc + 0.55), (u, s * 0.80, zc + 0.86), (u, s * 0.42, zc + 1.14)], 0.014, BRASS, 4, 6))
        face = "s" if s < 0 else "n"
        for u in (-0.20, 0.20):
            f(face, u, 0.985, zc + 0.10, 0.03, 0.05, 0.22, BRASS, 0.006)
        f(face, 0, 0.93, 0.44, 1.05, 0.24, 0.05, BRASS, 0.008)
        f(face, 0, 0.93, 0.470, 0.95, 0.18, 0.02, PALE, 0.0)
        for u in (-0.38, 0.38):
            add(bar3(place(face, u, 0.94, 0.44), place(face, u, 0.70, 0.62), 0.04, 0.04, BRASS, 0.0))
        for i in range(5):
            u = -1.44 + 0.72 * i
            with group(place(face, u, oval(0.98)(u) * 0.982, zc - 0.17), (0.30, 0, 0 if s < 0 else pi)):
                star_ring("s", 0, 0.0, 0, 0.115, 0.026, 0.030, BRASS)
                star_plate("s", 0, 0.0, 0, 0.092, 0.024, (WARM, TURQ)[i % 2])
    # Interior: terra, dos bancs enfrontats i una tauleta
    add(prism_xy([(x * 0.93, y * 0.80) for x, y, _ in rim[1:-1]], zc - 0.36, zc - 0.31, PALE))
    for s in (-1, 1):
        with group((s * 1.28, 0, zc - 0.32)):
            f("s", 0, 0, 0.17, 0.62, 1.16, 0.34, IVORY, 0.03)
            cushion((0.60, 1.14, 0.12), (0, 0, 0.385), BANNER, 0.2, r=0.045, n=7, piping=BRASS)
            cushion((0.13, 1.06, 0.50), (s * 0.30, 0, 0.62), BANNER, 0.1, (0, s * 0.16, 0), 0.05, n=6)
        anchor("npc", (s * 1.15, 0, zc + 0.12), 90 if s < 0 else -90)
    octo([(0, 0), (0.15, 0), (0.06, 0.06), (0.05, 0.36), (0.24, 0.42), (0.26, 0.46), (0, 0.46)], MARBLE, (0, 0, zc - 0.32))
    star_top(0, 0, zc + 0.142, 0.15, WARM, 0.008, 0.01)
    # Fars als dos caps: tant li fa anar com tornar
    for s in (-1, 1):
        with group((s * 2.36, 0, zc - 0.13), (0, 0, s * pi / 2)):
            turn([(0, -0.08), (0.20, -0.08), (0.21, 0.05), (0.18, 0.085), (0, 0.085)], BRASS, (0, 0, 0), (pi / 2, 0, 0), 24)
            star_plate("s", 0, 0.08, 0, 0.17, 0.02, WARM if s > 0 else COOL)
            star_ring("s", 0, 0.082, 0, 0.175, 0.022, 0.03, IVORY)
    # Sabates sobre el rail
    f("s", 0, 0, 0.42, 3.0, 0.52, 0.16, BRASS, 0.02)
    for x in (-1.15, 1.15):
        f("s", x, 0, 0.27, 0.95, 0.62, 0.22, IVORY, 0.03)
        for s in (-1, 1):
            f("s", x, s * 0.235, 0.10, 0.86, 0.13, 0.20, BRASS, 0.015)
            star_plate("s" if s > 0 else "n", x, 0.305, 0.27, 0.085, 0.02, COOL)
        f("s", x, 0, 0.09, 0.80, 0.30, 0.18, "MAT_Rubber", 0.0)
    solid((4.4, 1.85, 1.9), (0, 0, 1.30))
    solid((3.0, 0.6, 0.4), (0, 0, 0.20))
    anchor("door", (0, -1.05, zc - 0.31), 0, 1.0, 1.4)
    anchor("light", (0, 0, 2.0))
    anchor("light", (2.6, 0, 1.0))


@asset("TEC_TramRail", "Tram de rail", "infra", "tecnat", budget=12000)
def tram_rail():
    """Viaducte de 8 m al llarg de X, amb dos arcs de 3,1 m de llum (s'hi passa per sota), canals d'aigua i rail a z = 4,62."""
    w, zd = 0.70, 4.20
    holes = [rect_hole(u, 0.0, 3.40, 3.95) for u in (-2.0, 2.0)]
    add(wall("s", -4.0, 4.0, 0, zd, -w, w, STUCCO, holes, None, 0.0))
    for u in (-2.0, 2.0):
        curve = arch_panel("s", u, 0, 3.40, 3.95, 1.42, "ferradura", -w + 0.002, w - 0.002, STUCCO, inner=2.78)
        for face in "sn":
            arch_band(face, curve, w, 0.16, 0.05, LACE)
            arch_band(face, [(u + (a - u) * 1.135, 2.12 + (b - 2.12) * 1.135) for a, b in curve[1:-1]], w, 0.045, 0.07, BRASS)
            for q in (-1, 1):
                star_plate(face, u + q * 1.32, w, 3.52, 0.17, 0.03, TURQ)
                star_ring(face, u + q * 1.32, w, 3.52, 0.23, 0.04, 0.04, BRASS)
            for a, b in ((u - 2.0, u - 1.40), (u + 1.40, u + 2.0)):
                f(face, (a + b) / 2, w + 0.012, 0.62, b - a, 0.026, 0.92, TILE, 0.0)
                f(face, (a + b) / 2, w + 0.020, 1.10, b - a, 0.044, 0.05, BRASS, 0.0)
                f(face, (a + b) / 2, w + 0.018, 0.08, b - a, 0.040, 0.16, MARBLE, 0.0)
        for s in (-1, 1):
            f("s", u + s * 1.42, 0, 1.36, 0.10, 2 * w + 0.12, 0.09, BRASS, 0.0)
            solid((0.61, 2 * w, zd), (u + s * 1.695, 0, zd / 2))
        solid((4.0, 2 * w, 0.75), (u, 0, zd - 0.375))
    for face in "sn":
        for u in (-4.0, 0.0, 4.0):
            k = 0.28 if u else 0.56
            c = u - (0.14 if u > 0 else -0.14 if u < 0 else 0)
            f(face, c, w + 0.03, 2.62, k, 0.07, 3.0, STUCCO, 0.0)
            if u == 0:
                star_plate(face, 0, w + 0.06, 3.15, 0.19, 0.03, WARM)
                star_ring(face, 0, w + 0.06, 3.15, 0.25, 0.045, 0.045, BRASS)
                star_plate(face, 0, w + 0.06, 2.45, 0.12, 0.03, TURQ)
        moulding(face, -4.0, 4.0, w, zd - 0.16, ((0.04, 0.0), (0.06, 0.04), (0.06, 0.10), (0.16, 0.16), (0.16, 0.26)), MARBLE)
        f(face, 0, w + 0.015, zd - 0.24, 8.0, 0.034, 0.05, BRASS, 0.0)
        # Ampit baix i canal
        f(face, 0, w + 0.08, zd + 0.17, 8.0, 0.12, 0.18, MARBLE, 0.0)
        f(face, 0, w - 0.35, zd + 0.10, 8.0, 0.08, 0.22, MARBLE, 0.0)
        f(face, 0, w - 0.13, zd + 0.09, 8.0, 0.36, 0.06, WATER, 0.0)
    f("s", 0, 0, zd + 0.03, 8.0, 2 * w + 0.10, 0.08, TURQ, 0.0)
    # Rail: travessers de ceràmica i cap de llautó
    f("s", 0, 0, zd + 0.13, 8.0, 0.26, 0.16, STUCCO, 0.0)
    prof = [(-0.13, 0.20), (0.13, 0.20), (0.13, 0.24), (0.045, 0.28), (0.045, 0.34), (0.11, 0.37), (0.11, 0.42), (-0.11, 0.42), (-0.11, 0.37), (-0.045, 0.34), (-0.045, 0.28), (-0.13, 0.24)]
    obj = add(loft([[(x, a, zd + b) for a, b in prof] for x in (-4.0, 4.0)], "Rail", BRASS))
    L._shade(obj, 25.0)
    for i in range(8):
        x = -3.5 + i
        f("s", x, 0, zd + 0.19, 0.22, 0.44, 0.07, IVORY, 0.008)
        for s in (-1, 1):
            star_top(x, s * 0.175, zd + 0.225, 0.040, WARM, 0.012, 0.01)
    solid((8.0, 2 * w + 0.28, 0.26), (0, 0, zd + 0.13))
    anchor("light", (0, -w - 0.4, 3.15))
    anchor("rail", (-4.0, 0, RAIL), 90)
    anchor("rail", (4.0, 0, RAIL), 90)


@asset("TEC_Bandera", "Bandera i estendard", "carrer", "tecnat", prop=True, budget=9000)
def bandera():
    """Màstil de llautó de 7,5 m amb la bandera al vent i un estendard dret amb l'emblema a cada cara."""
    octo([(0, 0), (0.75, 0), (0.75, 0.12), (0.60, 0.16), (0.60, 0.30), (0, 0.30)], MARBLE)
    octo([(0, 0.29), (0.42, 0.29), (0.42, 0.86), (0.50, 0.92), (0.50, 1.02), (0, 1.02)], STUCCO)
    octo([(0.38, 0.34), (0.435, 0.34), (0.435, 0.81), (0.38, 0.81)], TILE)
    turn([(0, 1.0), (0.26, 1.0), (0.18, 1.10), (0.10, 1.24), (0, 1.24)], IVORY, segs=16)
    pole_flag(0, 0, 1.15, 6.2, 2.1, 1.25, BANNER, BRASS, 0.055, 0.12, 3, False)
    for k in (-1, 1):
        # Franja de lli i estel, a banda i banda de la bandera, seguint-ne l'ona
        ph = Random(3).uniform(0, tau)
        d, n = Vector((cos(0.12), sin(0.12), 0)), Vector((-sin(0.12), cos(0.12), 0))

        def wave(a, b, k=k):
            return Vector((0, 0, 7.35 - 0.12 - 1.25 * b - 0.18 * a * a)) + d * (0.055 + a * 2.1 * 0.96) + n * (0.13 * a * sin(a * 6.5 + b * 1.1 + ph) + k * 0.012)
        for b0 in (0.10, 0.84):
            sheet(lambda a, b, b0=b0: wave(a, b0 + 0.06 * b), 16, 1, 0.006, LINEN)
        cu, cv, r = 0.45, 0.50, 0.30
        for size, lift, mat in ((r, 0.006, LINEN), (r * 0.55, 0.012, BRASS)):
            rows = [[wave(cu + a * q / 2.02, cv + b * q / 1.25) + n * k * o for a, b in star(size)] for q, o in ((1.0, -0.004), (1.0, lift), (0.5, lift), (0.03, lift))]
            add(loft(rows, "EstelTela", mat))
    # Estendard: creuera amb caigudes de llautó
    zt = 5.10
    for y, face in ((-0.17, "s"), (0.17, "n")):
        o = 0.17
        pipe([place(face, -0.55, o, zt), place(face, 0.55, o, zt)], 0.024, BRASS, 0, 8)
        for s in (-1, 1):
            ball(0.045, place(face, s * 0.57, o, zt), IVORY, segs=10)
            pipe([place(face, s * 0.10, 0.0, zt), place(face, s * 0.10, o, zt)], 0.018, BRASS, 0, 6)

        def cloth(a, b, face=face, o=o, dz=0.0):
            drop = 2.75 * b * (1.0 + 0.10 * (1 - abs(2 * a - 1)) * b)
            return place(face, (a - 0.5) * 0.92, o + 0.03 + 0.030 * b * sin(a * 8 + b * 5) + dz, zt - 0.01 - drop)
        sheet(cloth, 10, 12, 0.012, BANNER)
        for a0 in (0.04, 0.90):
            sheet(lambda a, b, a0=a0: cloth(a0 + 0.06 * a, b, dz=0.010), 1, 12, 0.006, LINEN)
        emblem_tec(face, 0, o + 0.055, zt - 0.95, 0.30, BRASS, TURQ, 0.018)
        for k in range(3):
            star_plate(face, 0, o + 0.055, zt - 1.62 - 0.30 * k, 0.11 - 0.02 * k, 0.016, LINEN)
        for i in range(9):
            a = 0.06 + 0.11 * i
            p = Vector(cloth(a, 1.0))
            add(L.cylinder(0.013, 0.11, p - Vector((0, 0, 0.045)), mat_name=BRASS, segments=6))
    turn([(0, -0.10), (0.085, -0.10), (0.11, 0), (0.085, 0.10), (0, 0.10)], BRASS, (0, 0, zt), segs=14)
    finial(0, 0, 7.30, 0.55)
    octo_solid(0.60, 0, 0.30)
    octo_solid(0.46, 0.30, 1.02)
    anchor("light", (0, -0.9, 0.5))
