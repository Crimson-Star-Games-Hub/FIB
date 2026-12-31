"""Granada, muralla de l'Alhambra: tram, torre, llenç refet amb vidre i rampa empedrada.

Els trams tenen l'origen al mig de la base, al pla de fora, i el gruix cap endins (+Y).
El pas de ronda és a 5 m i continua d'un tram a l'altre i per dins de les torres.
"""
from grx_parts import *  # noqa: F401,F403

T, WALK = 2.2, 5.0


def adarve(u0, u1, talus_=True, lamps=()):
    """Coronament d'un tram: pas de ronda enrajolat, ampit amb merlets i vora de darrere."""
    c, w = (u0 + u1) / 2, u1 - u0
    f("s", c, -T / 2, WALK - 0.03, w, T - 0.02, 0.10, BRICK, 0.0)
    f("s", c, -0.22, WALK + 0.24, w, 0.44, 0.52, TAP, 0.0)
    battlement("s", u0 + 0.16, u1 - 0.16, 0.0, WALK + 0.48, 0.44, 0.86, 0.50, 0.92, 0.38)
    f("n", c, T - 0.12, WALK + 0.10, w, 0.24, 0.24, BRICK, 0.0)
    # Conducció de llautó arran de l'ampit: porta la llum dels estels
    f("n", c, 0.47, WALK + 0.30, w, 0.05, 0.05, BRASS, 0.0)
    for u in lamps:
        star_plate("n", u, 0.425, WALK + 0.30, 0.15, 0.05, BRASS)
        star_plate("n", u, 0.47, WALK + 0.30, 0.085, 0.04, WARM)
        anchor("light", (u, 0.8, WALK + 0.4))
    f("s", c, 0.035, WALK - 0.12, w, 0.09, 0.12, BRICK, 0.0)
    f("n", c, T + 0.03, WALK - 0.12, w, 0.08, 0.12, BRICK, 0.0)
    if talus_:
        for face, o in (("s", 0.0), ("n", T)):
            add(loft([[place(face, u, o + a, b) for a, b in ((-0.1, 0), (0.30, 0), (0.05, 0.85), (-0.1, 0.85))] for u in (u0, u1)], "Talus", RUBBLE))


@asset("GRX_MuroTapial", "Tram de muralla de tapial, 8 m", "modul", "granada", budget=6000)
def mur_tapial():
    """Tram de 8 m × 2,2 m; pas de ronda transitable a 5 m, 6,8 m fins a la punta dels merlets."""
    add(wall("s", -4, 4, 0, WALK, -T, 0.0, TAP, [arched_hole(s * 2.0, 2.6, 0.22, 3.4) for s in (-1, 1)], None, 0.0))
    for s in (-1, 1):
        arched_window("s", s * 2.0, 2.6, 0.22, 3.4, 0.0, 0.7, "mig", "fosc", BRICK, False, n=6, sill=BRICK, band=0.06)
    adarve(-4, 4, True, (-2.0, 2.0))
    patches("s", -1.0, 0.0, 1.35, 3, 2, seed=2)
    patches("s", 2.7, 0.0, 3.1, 2, 2, seed=5, keep=0.85)
    patches("n", 0.6, T, 1.4, 3, 3, seed=4)
    # Llaves de maó i desguassos del pas de ronda
    for face, o in (("s", 0.0), ("n", T)):
        many(face, [(-3.2 + 0.32 * i, o + 0.005, 1.0, 0.29, 0.05, 0.13) for i in range(21)], BRICK, 0.95)
    for u in (-3.0, 0.0, 3.0):
        f("s", u, 0.16, WALK - 0.30, 0.16, 0.42, 0.09, ROOF, 0.0)
        f("s", u, 0.18, WALK - 0.245, 0.08, 0.40, 0.03, DARK, 0.0)
    solid((8, T, WALK), (0, T / 2, WALK / 2))
    solid((8, 0.44, 1.5), (0, 0.22, WALK + 0.75))
    solid((8, 0.24, 0.22), (0, T - 0.12, WALK + 0.11))


@asset("GRX_TorreMuralla", "Torre de muralla", "edifici", "granada", budget=14000)
def torre_muralla():
    """Torre de 5,6 m de costat que surt 1,8 m del llenç. El pas de ronda la travessa per una cambra a 5 m."""
    R, H, y0 = 2.8, 9.0, -1.8
    ym, y1 = y0 + R, y0 + 2 * R
    dy, dz = 1.32, WALK
    door = portal_hole(dy, 1.05, WALK + 1.45, z=dz)
    hs = [arched_hole(s * 1.1, 6.1, 0.42, 7.0, "ferradura") for s in (-1, 1)]
    hn = [arched_hole(0, 6.0, 1.0, 7.1, "ferradura")]
    # Cos per plantes: massís fins al pas de ronda
    body(-R, R, y0, y1, WALK, t=0.5, mat=TAP, bevel=0.0)
    body(-R, R, y0, y1, H, {"s": hs, "n": hn, "e": [door], "w": [door]}, t=0.55, z0=WALK, mat=TAP, bevel=0.0, collide=False)
    for u, z, w, h, kind in ((-1.1, 6.1, 0.42, 7.0, "s"), (1.1, 6.1, 0.42, 7.0, "s"), (0, 6.0, 1.0, 7.1, "n")):
        arched_window(kind, u, z, w, h, -y0 if kind == "s" else y1, 0.5, "ferradura", "gelosia", BRICK, True, n=10, sill=BRICK)
    for face in "ew":
        portal(face, dy, R - 0.55, R, 1.05, WALK + 1.45, z=dz, mat=BRICK, dov=0.05, dovr=0.26, both=False, count=13, n=14)
        for a, b in ((y0, dy - 0.62), (dy + 0.62, y1)):
            solid((0.55, b - a, H - WALK), ((R - 0.275) * (1 if face == "e" else -1), (a + b) / 2, (H + WALK) / 2))
        solid((0.55, 1.24, H - WALK - 2.4), ((R - 0.275) * (1 if face == "e" else -1), dy, (H + WALK + 2.4) / 2))
        # Barana de darrere fins a l'amplada del pas de ronda i llosa del llindar
        f(face, dy, R - 0.25, WALK + 0.012, 1.1, 0.62, 0.05, ALAB, 0.0)
        anchor("door", place(face, dy, R, WALK), 90 if face == "e" else -90, 1.05, 2.3)
    for s in (-1, 1):
        solid((2 * R, 0.55, H - WALK), (0, ym + s * (R - 0.275), (H + WALK) / 2))
    # Cambra: terra enrajolat, sòcol, sostre de bigues
    add(L.box((2 * R - 1.0, 2 * R - 1.0, 0.10), (0, ym, WALK - 0.03), mat_name=BRICK, bevel=0.0))
    for face, o, a, b in (("n", y0 + 0.55, -R + 0.55, R - 0.55), ("s", -(y1 - 0.55), -R + 0.55, R - 0.55)):
        f(face, 0, o + 0.012, WALK + 1.9, b - a, 0.03, 1.9, LIME, 0.0)
        tile_dado(face, a, b, o, 0.95, WALK + 0.02, T_WAVE, True, False)
    for i in range(6):
        f("s", -1.95 + 0.78 * i, -ym, H - 1.02, 0.16, 2 * R - 1.0, 0.20, WOODDARK, 0.0)
    add(L.box((2 * R - 0.9, 2 * R - 0.9, 0.18), (0, ym, H - 0.83), mat_name=BRICK, bevel=0.0))
    solid((2 * R - 0.9, 2 * R - 0.9, 0.4), (0, ym, H - 0.93))
    star_lamp((0, ym, H - 1.75), 0.20, rod=0.58)
    with group((0, ym, 0)):
        for k, (z0, z1, m, g0, g1) in enumerate(((0.0, 1.05, RUBBLE, 0.42, 0.10), (1.05, 1.15, BRICK, 0.12, 0.12))):
            add(loft([[(sx * (R + g), sy * (R + g), z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for g, z in ((g0, z0), (g1, z1))], "Talus", m))
        for face in "snew":
            for s in (-1, 1):
                quoin_bricks(face, s * R, R, 1.2, H - 0.3, -s)
            f(face, 0, R + 0.03, H - 0.52, 2 * R + (0.08 if face in "sn" else 0.0), 0.10, 0.15, BRICK, 0.0)
            f(face, 0, R + 0.015, H - 0.36, 2 * R, 0.05, 0.11, TURQ, 0.0)
            g = 0.0 if face in "sn" else 0.72
            battlement(face, -R + g, R - g, R, H - 0.02, 0.44, 0.78, 0.52, 0.90, 0.38)
        patches("s", -0.7, R, 2.0, 2, 3, seed=8)
        patches("e", 0.9, R, 2.4, 2, 2, seed=3)
        patches("n", 0.4, R, 1.7, 2, 3, seed=12)
    anchor("npc", (0.8, ym - 0.9, WALK + 0.05))


@asset("GRX_MuroVidrio", "Llenç trencat i refet amb vidre", "modul", "granada", budget=12000)
def mur_vidre():
    """Tram de 8 m com `GRX_MuroTapial`: el forat del mig s'ha tancat amb vidre i llautó, i un pont manté el pas de ronda."""
    strips = [(-4.0, -3.05, 0.0, 4.98, 4.98, 0.0), (-3.05, -2.1, 0.0, 4.7, 3.7, 0.30), (-2.1, -1.0, 0.0, 3.1, 1.7, 0.35), (-1.0, 0.9, 0.0, 1.2, 0.8, 0.30), (0.9, 2.0, 0.0, 1.3, 2.7, 0.35), (2.0, 3.0, 0.0, 3.3, 4.6, 0.30), (3.0, 4.0, 0.0, 4.98, 4.98, 0.0)]
    broken_wall("s", strips, -T, 0.0, TAP, (), 7, False, 0.24)
    adarve(-4.0, -3.02, False)
    adarve(3.02, 4.0, False)
    for u0, u1 in ((-4.0, -1.0), (0.9, 4.0)):
        for face, o in (("s", 0.0), ("n", T)):
            add(loft([[place(face, u, o + a, b) for a, b in ((-0.1, 0), (0.30, 0), (0.05, 0.85), (-0.1, 0.85))] for u in (u0, u1)], "Talus", RUBBLE))
    # Bastidor de llautó amb vidre turquesa, dins del gruix de la paret
    x0, x1, z0, zt = -3.12, 3.12, 0.55, 6.05
    cols, rows = 6, 5
    for face, o, top in (("s", -0.30, zt), ("n", T - 0.30, WALK + 0.04)):
        f(face, 0, o, (z0 + top) / 2, x1 - x0, 0.03, top - z0, DOMEGLASS, 0.0)
        for i in range(cols + 1):
            f(face, x0 + (x1 - x0) * i / cols, o, (z0 + top) / 2, 0.09, 0.14, top - z0, BRASS, 0.0)
        for k in range(rows + 1):
            f(face, 0, o + 0.004, z0 + (top - z0) * k / rows, x1 - x0, 0.11, 0.07, BRASS, 0.0)
    cw, ch = (x1 - x0) / cols, (zt - z0) / rows
    for i in range(cols):
        for k in range(rows):
            u, z = x0 + cw * (i + 0.5), z0 + ch * (k + 0.5)
            if abs(u) < 0.6 + 0.62 * k:
                star_ring("s", u, -0.32, z, min(cw, ch) * 0.46, 0.045, 0.05, BRASS)
                if (i + k) % 2:
                    star_plate("s", u, -0.32, z, 0.13, 0.05, TURQ, turn_=pi / 8)
    # Pont: bigues de llautó, vidre gruixut i barana
    for y in (0.58, 1.85):
        add(bar3((x0, y, WALK - 0.16), (x1, y, WALK - 0.16), 0.12, 0.26, BRASS, 0.0))
    for i in range(cols + 1):
        add(bar3((x0 + cw * i, 0.42, WALK - 0.08), (x0 + cw * i, 1.92, WALK - 0.08), 0.08, 0.10, BRASS, 0.0))
    f("s", 0, -1.18, WALK - 0.005, x1 - x0, 1.52, 0.05, "MAT_KcGlassFrost", 0.0)
    f("n", 0, T - 0.30, WALK + 0.98, x1 - x0, 0.07, 0.07, BRASS, 0.0)
    for i in range(cols + 1):
        f("n", x0 + cw * i, T - 0.30, WALK + 0.50, 0.05, 0.05, 0.98, BRASS, 0.0)
    f("n", 0, T - 0.30, WALK + 0.50, x1 - x0, 0.02, 0.80, DOMEGLASS, 0.0)
    # El tros que va caure es va quedar a dins, com en una vitrina
    f("s", 0, -1.10, 1.24, 2.0, 1.62, 0.06, BRASS, 0.0)
    rng = Random(4)
    for i in range(9):
        s = rng.uniform(0.28, 0.62)
        add(chunk(rng, (s, s * 0.8, s * 0.6), TAP if i % 3 else BRICK, (rng.uniform(-0.8, 0.7), rng.uniform(0.6, 1.6), 1.27 + s * 0.24), rough=0.04))
    star_lamp((0, 1.15, 3.7), 0.30, rod=1.0)
    anchor("light", (0, -0.6, 3.0))
    solid((8, T, WALK), (0, T / 2, WALK / 2))
    solid((8, 0.44, 1.05), (0, 0.22, WALK + 0.52))
    solid((6.3, 0.10, 1.0), (0, T - 0.30, WALK + 0.5))


@asset("GRX_RampaEmpedrada", "Rampa empedrada", "modul", "granada", budget=15000)
def rampa():
    """Costa de 4 × 12 m que puja 2,08 m cap a +Y en 13 graons amples; per dalt dels murs hi baixa l'aigua."""
    n, run, rise, W = 13, 12.0 / 13, 0.16, 1.55
    for i in range(n):
        y, h = run * i, rise * (i + 1)
        add(L.box((2 * W + 0.1, run + 0.01, h - 0.02), (0, y + run / 2, h / 2 - 0.01), mat_name=COBBLE, bevel=0.0))
        many("s", [(k * 0.62, -y + 0.01, h - 0.10, 0.60, 0.06, 0.21) for k in (-2, -1, 0, 1, 2)], ALAB, 0.95)
        f("s", 0, -(y + 0.08), h - 0.075, 2 * W, 0.20, 0.17, ALAB, 0.0)
        solid((2 * W, run, h), (0, y + run / 2, h / 2))

    def colour(x, y):
        t = (y % run) / run
        if not 0.20 < t < 0.96:
            return None
        # Dibuix granadí: eix de rombes blancs i dues cintes laterals sobre fons negre
        d = abs(x) / 0.72 + abs(t - 0.60) / 0.42
        if abs(abs(x) - 1.22) < 0.09 or 0.70 < d < 1.02 or d < 0.30:
            return 0
        return 1
    pebbles(colour, -W, W, 0, 12.0, lambda x, y: rise * (int(y / run) + 1) - 0.02, 0.175, 0.032, 3)
    top = n * rise
    for s in (-1, 1):
        x = s * (W + 0.225)
        add(loft([[(x + a, y, z) for a, z in ((-0.225, 0.0), (0.225, 0.0), (0.225, zt), (-0.225, zt))] for y, zt in ((0.0, 0.86), (12.0, 0.70 + top))], "Muret", TAP))
        f("s", x, 0.0, 0.52, 0.56, 0.30, 1.16, BRICK, 0.02)
        f("s", x, 0.0, 1.13, 0.66, 0.42, 0.09, ALAB, 0.015)
        turn([(0, 0), (0.13, 0), (0.17, 0.05), (0.10, 0.10), (0.21, 0.26), (0.12, 0.42), (0, 0.44)], ALAB, (x, 0.0, 1.17), segs=12)
        # Canal de teula invertida per on corre l'aigua, com a l'escala del Generalife
        rows = []
        for y, zt in ((0.16, 0.86 + 0.02), (12.0, 0.71 + top)):
            rows.append([(x + 0.16 * cos(pi + pi * k / 6), y, zt + 0.10 + 0.11 * sin(pi + pi * k / 6)) for k in range(7)] + [(x + 0.20 * cos(-pi * k / 6), y, zt + 0.11 + 0.17 * sin(-pi * k / 6)) for k in range(7)])
        add(loft(rows, "Canal", ROOF))
        add(bar3((x, 0.17, 0.955), (x, 11.99, 0.785 + top), 0.25, 0.02, WATER, 0.0))
        for i in range(12):
            y = 0.5 + i
            zz = 0.86 + (top - 0.16) * y / 12
            f("e" if s < 0 else "w", y, -(W + 0.0) + 0.012, zz - 0.30, 0.92, 0.03, 0.20, T_WAVE if i % 2 == 0 else LIME, 0.0)
        for k in range(4):
            h = 0.95 + (top - 0.16) * (k + 1) / 4
            solid((0.45, 3.0, h), (x, 1.5 + 3 * k, h / 2))
    f("n", 0, 12.01, top / 2 - 0.02, 2 * W, 0.05, top - 0.06, TAP, 0.0)
    anchor("light", (0, 6.0, 2.6))
