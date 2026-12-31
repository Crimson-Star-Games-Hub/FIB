"""Tecnat d'Al-Andalus, màquines: antena, aigua, energia, control, conreu i drons.

Ceràmica, llautó, vidre i aigua; cap cable penjant ni cap soroll. Totes les peces es
poden veure per tots els costats i tenen l'origen al centre de la base.
"""
from tec_parts import *  # noqa: F401,F403


@asset("TEC_MinaretAntena", "Minaret d'antena", "edifici", "tecnat", budget=25000)
def minaret_antena():
    """Torre de 4,2 × 4,2 m i 17 m d'alt: canya amb plaques de sebka, llanterna de vidre i corona d'anells emissors."""
    w, h, z0 = 1.70, 9.6, 0.16
    f("s", 0, 0, 0.08, 4.2, 4.2, 0.16, MARBLE, 0.015)
    solid((4.2, 4.2, 0.16), (0, 0, 0.08))
    door = (0, z0 + 1.35, 1.50, 2.70)
    body(-w, w, -w, w, h, {"s": [door]}, t=0.40, z0=z0, mat=STUCCO, bevel=0.0)
    curve = arch_panel("s", 0, z0, 1.50, 2.70, z0 + 1.46, "ferradura", w - 0.398, w - 0.002, STUCCO, inner=1.12)
    arch_band("s", curve, w, 0.14, 0.05, LACE, 1.45)
    star_screen("s", 0, w - 0.30, z0 + 1.30, 1.46, 2.60, 0.48, 0.024, 0.04, BRASS, FROST, frame=False)
    f("s", 0, w - 0.26, z0 + 1.30, 0.05, 0.07, 2.6, BRASS, 0.0)
    f("s", 0, w - 0.36, z0 + 1.33, 1.48, 0.03, 2.66, DARK, 0.0)
    anchor("door", (0, -w, z0), 0, 1.0, 2.2)
    for face in "snew":
        for a, b in (((-w, -0.75), (0.75, w)) if face == "s" else ((-w, w),)):
            dado(face, a, b, w, 1.05, z0=z0)
        for s in (-1, 1):
            f(face, s * (w - 0.17), w + 0.012, 5.72, 0.34, 0.06, 4.70, STUCCO, 0.0)
            f(face, s * (w - 0.37), w + 0.010, 5.72, 0.03, 0.05, 4.70, BRASS, 0.0)
        moulding(face, -w - 0.03, w + 0.03, w, 3.22, STRING, MARBLE, True)
        moulding(face, -w - 0.03, w + 0.03, w, 8.05, STRING, MARBLE, True)
        if face != "s":
            # Finestra cega de ferradura, amb llum a dins
            niche_ = [(a, 2.10 + b) for a, b in arc_curve("ferradura", 0.80, 18)]
            f(face, 0, w + 0.004, 2.26, 2.30, 0.028, 1.60, LACE, 0.0)
            add(flat(face, [(niche_[0][0], 1.50)] + niche_ + [(niche_[-1][0], 1.50)], w + 0.004, w + 0.030, FROST, "Vidre"))
            arch_band(face, niche_, w + 0.02, 0.09, 0.05, BRASS, 0.60)
            star_plate(face, 0, w + 0.030, 2.26, 0.22, 0.016, WARM)
            for i in (-1, 1):
                star_plate(face, i * 0.80, w + 0.018, 2.62, 0.17, 0.03, TURQ)
        # Sebka: la xarxa d'estels és el camp de plaques
        f(face, 0, w + 0.004, 5.72, 2.55, 0.03, 4.30, LACE, 0.0)
        star_screen(face, 0, w + 0.035, 5.72, 2.10, 3.90, 0.98, 0.05, 0.06, BRASS, SOLAR)
        for k in range(4):
            for i in (-1, 1):
                star_plate(face, i * 0.525, w + 0.03, 5.72 + (k - 1.5) * 0.975, 0.10, 0.05, WARM if (k + i) % 3 == 0 else BRASS)
        for i in (-1, 0, 1):
            star_plate(face, i * 0.78, w + 0.024, 8.78, 0.24, 0.02, WARM)
            star_ring(face, i * 0.78, w + 0.026, 8.78, 0.30, 0.055, 0.04, BRASS)
        f(face, 0, w + 0.006, 8.78, 2.62, 0.028, 0.86, LACE, 0.0)
        stepped(face, -w, w, w + 0.08, h + 0.20, 0.22, 0.85, 0.66, cap=None)
    f("s", 0, 0, h + 0.03, 2 * w + 0.05, 2 * w + 0.05, 0.06, STUCCO, 0.0)
    cornice(-w, w, -w, w, h - 0.12, profile=((0.04, 0.0), (0.08, 0.06), (0.08, 0.14), (0.20, 0.22), (0.20, 0.33)), mat=MARBLE)
    # Llanterna vuitavada
    zb = h + 0.05
    octo([(0, 0), (1.12, 0), (1.12, 0.42), (1.18, 0.47), (1.18, 0.56), (0, 0.56)], MARBLE, (0, 0, zb))
    octo([(1.05, 0.08), (1.135, 0.08), (1.135, 0.34), (1.05, 0.34)], TILE, (0, 0, zb))
    octo([(0, 0.5), (0.72, 0.5), (0.72, 2.75), (0, 2.75)], FROST, (0, 0, zb))
    add(L.cylinder(0.16, 2.2, (0, 0, zb + 1.62), mat_name=WARM, segments=10))
    for x, y in octo_points(0.95):
        colonnette(x, y, zb + 0.55, zb + 2.72, 0.05)
    for i in range(8):
        with group((0, 0, 0), (0, 0, tau * i / 8)):
            star_ring("s", 0, 0.72, zb + 2.02, 0.26, 0.045, 0.03, BRASS)
            star_plate("s", 0, 0.72, zb + 2.02, 0.15, 0.02, WARM)
            f("s", 0, 0.725, zb + 1.10, 0.05, 0.03, 1.1, BRASS, 0.0)
    octo([(0, 2.70), (1.04, 2.70), (1.04, 2.92), (1.12, 2.98), (1.12, 3.06), (1.22, 3.12), (1.22, 3.22), (0, 3.22)], STUCCO, (0, 0, zb))
    dome(0, 0, zb + 3.20, 1.00, 1.05, TURQ, 24, 8, BRASS, 0.07, 1.14)
    # Antena: màstil i anells, cada un amb quatre radis
    zt = zb + 4.18
    turn([(0, 0), (0.20, 0), (0.13, 0.12), (0.055, 0.22), (0.045, 2.4), (0, 2.4)], BRASS, (0, 0, zt), segs=12)
    for i, (r, z) in enumerate(((0.80, 0.62), (0.62, 1.00), (0.46, 1.36), (0.32, 1.70))):
        ring(r, 0.030, (0, 0, zt + z), BRASS, a=28, b=6)
        ring(r * 0.62, 0.014, (0, 0, zt + z), COOL if i % 2 else BRASS, a=24, b=5)
        for k in range(4):
            a = pi / 2 * k + pi / 4 * i
            add(bar3((0, 0, zt + z - 0.10), (r * cos(a), r * sin(a), zt + z), 0.022, 0.022, BRASS, 0.0))
    finial(0, 0, zt + 2.32, 0.95)
    solid((2.3, 2.3, 4.2), (0, 0, h + 2.1))
    anchor("light", (0, 0, zb + 1.6))
    anchor("light", (0, -w - 0.5, 2.9))


@asset("TEC_DipositAigua", "Dipòsit de vidre d'aigua pura", "infra", "tecnat", budget=11000)
def diposit_aigua():
    """Cilindre de 2,6 m de diàmetre sobre basa vuitavada, amb font al davant; 5,6 m amb el remat."""
    octo([(0, 0), (1.80, 0), (1.80, 0.15), (1.62, 0.15), (1.62, 0.78), (1.72, 0.84), (1.72, 0.96), (0, 0.96)], MARBLE)
    octo([(1.55, 0.20), (1.645, 0.20), (1.645, 0.72), (1.55, 0.72)], TILE)
    turn([(1.20, 0), (1.20, 2.15), (0, 2.15)], WATER, (0, 0, 0.97), segs=32)
    glass_shell([(1.29, 0), (1.29, 2.85)], (0, 0, 0.95), 32)
    turn([(0, 0), (0.16, 0), (0.10, 0.12), (0.055, 0.2), (0.055, 2.8), (0, 2.8)], BRASS, (0, 0, 0.95), segs=10)
    for k in range(3):
        gem((0, 0, 1.55 + 0.70 * k), 0.26 - 0.03 * k, 0.24, WARM)
    for i in range(8):
        a = pi / 8 + tau * i / 8
        add(L.box((0.10, 0.07, 2.86), (1.33 * cos(a), 1.33 * sin(a), 2.38), rot=(0, 0, a + pi / 2), mat_name=BRASS, bevel=0.008, segs=1))
    for z, r in ((1.00, 0.055), (1.90, 0.030), (2.85, 0.030), (3.76, 0.055)):
        ring(1.335, r, (0, 0, z), BRASS, a=40, b=6)
    octo([(0, 0), (1.40, 0), (1.44, 0.10), (1.44, 0.34), (1.56, 0.42), (1.56, 0.54), (0, 0.54)], IVORY, (0, 0, 3.78))
    for i in range(8):
        with group((0, 0, 0), (0, 0, tau * i / 8)):
            star_plate("s", 0, 1.435, 4.02, 0.11, 0.025, WARM if i % 2 == 0 else TURQ)
    dome(0, 0, 4.30, 1.26, 0.80, TURQ, 28, 8, BRASS, 0.07, 1.10)
    finial(0, 0, 5.06, 0.7)
    # Font: aixeta de llautó i pica en estel
    octo([(0, 0), (0.52, 0), (0.52, 0.42), (0.58, 0.46), (0.58, 0.52), (0.46, 0.52), (0.44, 0.40), (0, 0.40)], MARBLE, (0, -2.05, 0))
    turn([(0.44, 0.42), (0.44, 0.465), (0, 0.465)], WATER, (0, -2.05, 0), segs=8, rot=(0, 0, pi / 8))
    star_plate("s", 0, 1.64, 0.66, 0.24, 0.05, BRASS)
    pipe([(0, -1.66, 0.66), (0, -1.96, 0.66), (0, -1.96, 0.55)], 0.034, BRASS, 0.09, 10)
    turn([(0.020, 0.44), (0.017, 0.60), (0, 0.60)], CLEAR, (0, -1.96, 0), segs=8)
    # Entrada i sortida per darrere
    for s in (-1, 1):
        pipe([(s * 0.55, 1.64, 0.50), (s * 0.55, 2.02, 0.50), (s * 0.55, 2.02, 0.0)], 0.075, BRASS, 0.18, 12)
        ring(0.095, 0.022, (s * 0.55, 1.68, 0.50), BRASS, (pi / 2, 0, 0), 16, 6)
        ring(0.095, 0.022, (s * 0.55, 2.02, 0.05), BRASS, a=16, b=6)
    octo_solid(1.72, 0, 5.0)
    solid((1.1, 1.1, 0.5), (0, -2.05, 0.25))
    solid((1.35, 0.5, 0.6), (0, 1.85, 0.3))
    anchor("light", (0, -0.7, 2.3))


@asset("TEC_NodeEnergia", "Node d'energia en estel", "infra", "tecnat", prop=True, budget=9000)
def node_energia():
    """Cristall en estel dins d'una gàbia de nervis de llautó, sobre un estel de 3 m; 3 m d'alt."""
    star_top(0, 0, 0.16, 1.55, MARBLE, 0.0, 0.16)
    star_top(0, 0, 0.17, 1.30, TILE, 0.02, 0.06)
    star_floor(0, 0, 0.16, 1.42, 0.05, 0.05, BRASS)
    star_top(0, 0, 0.30, 0.98, MARBLE, 0.02, 0.16)
    # Canal refrigerant vuitavat
    octo([(0.74, 0.28), (0.74, 0.44), (0.82, 0.44), (0.82, 0.28)], MARBLE)
    octo([(0, 0.30), (0.75, 0.30), (0.75, 0.40), (0, 0.40)], WATER)
    octo([(0, 0.30), (0.40, 0.30), (0.40, 0.46), (0.30, 0.56), (0.22, 0.70), (0.30, 0.86), (0.30, 0.92), (0, 0.92)], IVORY)
    turn([(0, 0.88), (0.20, 0.90), (0.10, 1.02), (0.05, 1.10), (0, 1.16)], BRASS, segs=12)
    gem((0, 0, 1.66), 0.52, 0.58, COOL, 0.022)
    turn([(0, 2.16), (0.05, 2.20), (0.05, 2.42), (0, 2.42)], BRASS, segs=8)
    for i in range(8):
        a = pi / 8 + tau * i / 8
        pts = [(q * cos(a), q * sin(a), z) for q, z in ((0.92, 0.26), (0.96, 0.70), (0.90, 1.45), (0.66, 2.02), (0.30, 2.34), (0.06, 2.46))]
        add(tube(pts, 0.032, BRASS, 4, 7, 0.022))
        ball(0.055, (0.92 * cos(a), 0.92 * sin(a), 0.36), IVORY, segs=10)
        b = a + pi / 8
        if i % 2 == 0:
            pipe([(0.80 * cos(b), 0.80 * sin(b), 0.36), (1.12 * cos(b), 1.12 * sin(b), 0.36), (1.12 * cos(b), 1.12 * sin(b), 0.16)], 0.035, BRASS, 0.08, 8)
    ring(0.915, 0.026, (0, 0, 1.40), BRASS, a=40, b=6)
    star_floor(0, 0, 1.385, 0.90, 0.045, 0.03, BRASS)
    ring(0.665, 0.018, (0, 0, 2.02), BRASS, a=32, b=6)
    turn([(0, 0), (0.12, 0), (0.15, 0.05), (0.06, 0.12), (0, 0.12)], IVORY, (0, 0, 2.42), segs=12)
    finial(0, 0, 2.50, 0.5)
    octo_solid(1.30, 0, 0.32)
    octo_solid(0.90, 0.3, 2.6)
    anchor("light", (0, 0, 1.66))


@asset("TEC_ConsolaBaixa", "Consola de taula baixa", "interior", "tecnat", prop=True, budget=12000)
def consola():
    """Taula vuitavada de 1,7 m i 0,46 m d'alt, amb tres miralls de vidre i tecles en estel; s'hi seu a terra."""
    octo([(0, 0), (0.50, 0), (0.50, 0.05), (0.40, 0.09), (0.36, 0.22), (0.46, 0.33), (0.74, 0.38), (0, 0.38)], IVORY)
    octo([(0, 0.37), (0.80, 0.37), (0.84, 0.40), (0.84, 0.445), (0.80, 0.465), (0, 0.465)], MARBLE)
    octo([(0.835, 0.405), (0.852, 0.405), (0.852, 0.440), (0.835, 0.440)], BRASS)
    for i in range(8):
        with group((0, 0, 0), (0, 0, tau * i / 8)):
            f("s", 0, 0.385, 0.155, 0.22, 0.03, 0.11, TILE, 0.0)
    # Carta celeste encastada al tauler
    star_top(0, -0.06, 0.462, 0.46, TILE, 0.008)
    star_floor(0, -0.06, 0.464, 0.50, 0.035, 0.012, BRASS)
    turn([(0, 0.46), (0.27, 0.46), (0.27, 0.480), (0, 0.480)], FROST, (0, -0.06, 0), segs=28)
    ring(0.275, 0.012, (0, -0.06, 0.478), BRASS, a=32, b=6)
    star_floor(0, -0.06, 0.476, 0.20, 0.016, 0.009, COOL)
    star_top(0, -0.06, 0.474, 0.07, WARM, 0.012, 0.01)
    for i in range(12):
        a = tau * i / 12
        turn([(0, 0), (0.022, 0), (0.024, 0.012), (0.012, 0.022), (0, 0.024)], BRASS if i % 3 else TURQ, (0.235 * cos(a), -0.06 + 0.235 * sin(a), 0.476), segs=8)
    # Tecles
    for s in (-1, 1):
        for k in range(3):
            a = -pi / 2 + s * (0.62 + 0.30 * k)
            star_top(0.66 * cos(a), 0.66 * sin(a) - 0.02, 0.464, 0.052, (WARM, TURQ, BRASS)[k], 0.016, 0.01)
    # Tres miralls d'arc: escolten i mostren
    for i in (-1, 0, 1):
        with group((0, 0, 0.455), (0, 0, -i * pi / 4)):
            with group((0, 0.66, 0), (-0.12, 0, 0)):
                w, zs = 0.42, 0.42
                curve = [(a, zs + b) for a, b in arc_curve("apuntat", w, 16)]
                add(flat("s", [(w / 2, 0.0)] + curve + [(-w / 2, 0.0)], -0.012, 0.0, FROST, "Mirall"))
                add(flat("s", [(w / 2, 0.0)] + curve + [(-w / 2, 0.0)], -0.030, -0.014, IVORY, "Dors"))
                arch_band("s", curve, 0.0, 0.028, 0.02, BRASS, zs)
                star_ring("s", 0, 0.002, 0.40, 0.145, 0.016, 0.006, COOL)
                star_plate("s", 0, 0.002, 0.40, 0.06, 0.006, WARM)
                for k in range(3):
                    f("s", 0, 0.003, 0.09 + 0.045 * k, 0.26 - 0.06 * k, 0.006, 0.010, COOL if k == 1 else BRASS, 0.0)
                star_plate("n", 0, 0.030, 0.40, 0.12, 0.012, BRASS)
                f("s", 0, -0.005, 0.0, w + 0.10, 0.08, 0.05, BRASS, 0.006)
    # Coixins i catifa
    f("s", 0, 1.18, 0.009, 2.3, 0.86, 0.018, BANNER, 0.004)
    for t in (-1, 1):
        f("s", 0, 1.18 + t * 0.36, 0.015, 2.2, 0.035, 0.012, LINEN, 0.0)
    for i, (x, y, a) in enumerate(((-0.62, -1.16, 0.18), (0.10, -1.24, -0.06), (0.78, -1.10, -0.25))):
        cushion((0.54, 0.50, 0.15), (x, y, 0.088), (LINEN, BANNER, LINEN)[i], 0.25, (0, 0, a), 0.05, 0.003, 7, BRASS, i)
    octo_solid(0.84, 0, 0.47)
    anchor("light", (0, -0.1, 1.0))
    anchor("npc", (0.10, -1.24, 0.15), 180)


@asset("TEC_BracCultiu", "Braç de cultiu", "infra", "tecnat", prop=True, budget=13000)
def brac_cultiu():
    """Braç de ceràmica articulat que planta en una jardinera de 2,4 m; 2,5 m d'alt."""
    # Jardinera
    x0, y = 1.20, -0.62
    f("s", 0, -y, 0.06, 2.50, 0.86, 0.12, MARBLE, 0.01)
    f("s", 0, -y, 0.32, 2.40, 0.76, 0.44, STUCCO, 0.01)
    for face, u, o, w in (("s", 0, 0.62 + 0.38, 2.40), ("n", 0, -0.62 + 0.38, 2.40), ("e", y, 1.20, 0.76), ("w", y, 1.20, 0.76)):
        f(face, u, o + 0.008, 0.31, w, 0.018, 0.26, TILE, 0.0)
        f(face, u, o + 0.014, 0.455, w, 0.030, 0.025, BRASS, 0.0)
    for s in (-1, 1):
        f("s", 0, -y + s * 0.35, 0.565, 2.48, 0.14, 0.05, MARBLE, 0.008)
        f("s", s * 1.17, -y, 0.565, 0.14, 0.57, 0.05, MARBLE, 0.008)
    f("s", 0, -y, 0.53, 2.22, 0.58, 0.05, SOIL, 0.0)
    rng = Random(4)
    for i in range(7):
        for k in (-1, 1):
            if i == 3 and k == -1:
                continue
            g = 0.55 + 0.45 * i / 6
            tuft(-0.96 + 0.32 * i, y + k * 0.15, 0.55, 0.19 * g, 0.24 * g, 17, rng.randrange(99), width=0.62)
    pipe([(-1.08, y, 0.60), (1.08, y, 0.60)], 0.012, BRASS, 0, 6)
    for x in (-1.06, 1.06):
        f("s", x, -y, 0.575, 0.03, 0.03, 0.06, BRASS, 0.0)
    # Peu giratori
    yb = 0.42
    octo([(0, 0), (0.46, 0), (0.46, 0.10), (0.38, 0.14), (0.38, 0.44), (0.44, 0.50), (0.44, 0.56), (0, 0.56)], MARBLE, (0, yb, 0))
    octo([(0.36, 0.17), (0.392, 0.17), (0.392, 0.41), (0.36, 0.41)], TILE, (0, yb, 0))
    turn([(0, 0.55), (0.34, 0.55), (0.34, 0.60), (0.30, 0.62), (0.22, 0.70), (0.17, 0.86), (0, 0.86)], IVORY, (0, yb, 0), segs=24)
    ring(0.335, 0.018, (0, yb, 0.585), BRASS, a=32, b=6)
    sh, el, wr = Vector((0, yb, 0.98)), Vector((0.10, yb + 0.42, 2.10)), Vector((0.02, y - 0.10, 1.66))
    limb(sh, el, 0.150, 0.110)
    limb(el, wr, 0.115, 0.075)
    for p, r in ((sh, 0.17), (el, 0.135), (wr, 0.09)):
        for q, k, m in ((1.0, 0.80, IVORY), (0.62, 1.08, BRASS), (0.34, 1.20, TURQ)):
            turn([(0, -r * k), (r * q * 0.92, -r * k), (r * q, -r * k * 0.9), (r * q, r * k * 0.9), (r * q * 0.92, r * k), (0, r * k)], m, p, (0, pi / 2, 0), 20)
    # Collarets de rajola: el braç també és un mocàrab
    for p, q, t, r in ((sh, el, 0.34, 0.168), (el, wr, 0.34, 0.128)):
        rot = (q - p).to_track_quat("Z", "Y").to_euler()
        turn([(0, -0.09), (r, -0.09), (r * 1.02, 0), (r, 0.09), (0, 0.09)], TURQ, p + (q - p) * t, rot, 20)
        for s in (-1, 1):
            turn([(0, -0.012), (r * 1.03, -0.012), (r * 1.07, 0), (r * 1.03, 0.012), (0, 0.012)], BRASS, p + (q - p) * t + (q - p).normalized() * 0.095 * s, rot, 20)
    # Mà: tres pètals que aguanten un plançó
    hand = wr + Vector((0, 0, -0.40))
    turn([(0, -0.30), (0.05, -0.30), (0.075, -0.26), (0.035, -0.18), (0.028, 0), (0, 0)], BRASS, wr, segs=14)
    star_floor(hand.x, hand.y, hand.z + 0.115, 0.11, 0.020, 0.02, WARM)
    for i in range(3):
        a = pi / 2 + tau * i / 3
        e = Vector((cos(a), sin(a), 0))
        add(tube([hand + e * 0.05 + Vector((0, 0, 0.13)), hand + e * 0.17 + Vector((0, 0, 0.05)), hand + e * 0.15 + Vector((0, 0, -0.08)), hand + e * 0.055 + Vector((0, 0, -0.17))], 0.020, IVORY, 4, 8, 0.010))
        ball(0.022, tuple(hand + e * 0.17 + Vector((0, 0, 0.05))), BRASS, segs=8)
    turn([(0, -0.24), (0.035, -0.23), (0.055, -0.17), (0.050, -0.13), (0, -0.13)], SOIL, hand, segs=10)
    tuft(hand.x, hand.y, hand.z - 0.14, 0.12, 0.17, 9, 5)
    # Aigua per fora del braç
    add(tube([sh + Vector((0.20, 0.02, -0.38)), sh + Vector((0.24, 0.10, 0.15)), (sh + el) / 2 + Vector((0.20, 0.10, 0)), el + Vector((0.17, 0.06, 0.12)), (el + wr) / 2 + Vector((0.09, 0, 0.17)), wr + Vector((0.06, 0, 0.09)), wr + Vector((0.045, -0.02, -0.12))], 0.014, BRASS, 5, 6))
    solid((2.5, 0.86, 0.6), (0, y, 0.3))
    solid((0.9, 0.9, 0.9), (0, yb, 0.45))
    solid((0.4, 0.7, 1.4), (0.05, yb + 0.2, 1.6))
    solid((0.35, 1.2, 0.6), (0.05, -0.05, 1.9))
    anchor("light", (0.02, y - 0.1, 1.2))


@asset("TEC_MollDrons", "Moll de drons", "infra", "tecnat", budget=26000)
def moll_drons():
    """Tres plataformes en estel al voltant d'un fust, amb un dron de reg i un de vigilància; una queda lliure. 4,3 m."""
    octo([(0, 0), (0.95, 0), (0.95, 0.12), (0.80, 0.16), (0.80, 0.30), (0, 0.30)], MARBLE)
    octo([(0, 0.29), (0.52, 0.29), (0.52, 0.78), (0.60, 0.84), (0.60, 0.92), (0, 0.92)], STUCCO)
    octo([(0.48, 0.34), (0.535, 0.34), (0.535, 0.74), (0.48, 0.74)], TILE)
    turn([(0, 0.9), (0.30, 0.9), (0.24, 1.0), (0.13, 1.15), (0.115, 3.40), (0.17, 3.52), (0.17, 3.60), (0, 3.60)], IVORY, segs=20)
    for z in (1.16, 1.70, 2.30, 3.40):
        ring(0.135, 0.022, (0, 0, z), BRASS, a=20, b=6)
    spots = ((-0.62, 1.12, 0.92, "reg"), (-pi + 0.62, 2.14, 0.62, ""), (pi / 2, 2.84, 0.62, "guaita"))
    for a, z, r, who in spots:
        e = Vector((cos(a), sin(a), 0))
        d = r * 0.92 + 0.16
        c = e * d
        star_top(c.x, c.y, z, r, IVORY, 0.0, 0.05, a)
        star_floor(c.x, c.y, z - 0.055, r * 1.03, 0.06, 0.075, BRASS, a)
        star_floor(c.x, c.y, z - 0.004, r * 0.62, 0.035, 0.012, WARM, a)
        star_top(c.x, c.y, z, r * 0.26, TURQ, 0.010, 0.02, a)
        for s in (-1, 0, 1):
            g = Vector((-e.y, e.x, 0)) * s * r * 0.42
            low = z - (0.62 if s == 0 else 0.44)
            add(tube([e * 0.09 + Vector((0, 0, max(1.02, low))), e * d * 0.45 + g * 0.6 + Vector((0, 0, z - 0.30)), c + g + Vector((0, 0, z - 0.04))], 0.030, BRASS, 5, 7, 0.018))
        if who:
            (drone_water if who == "reg" else drone_watch)((c.x, c.y, z), 0.35 if who == "reg" else 2.6)
        solid((r * 1.5, r * 1.5, 0.12), (c.x, c.y, z - 0.04))
        anchor("npc", (c.x, c.y, z), 0)
    dome(0, 0, 3.58, 0.34, 0.34, TURQ, 20, 8, BRASS, 0.035, 1.15)
    turn([(0, 0), (0.36, 0), (0.40, 0.04), (0.36, 0.09), (0, 0.09)], MARBLE, (0, 0, 3.52), segs=20)
    finial(0, 0, 3.90, 0.42)
    octo_solid(0.80, 0, 0.3)
    octo_solid(0.56, 0.3, 0.95)
    solid((0.34, 0.34, 3.0), (0, 0, 2.4))
    anchor("light", (0, -0.6, 2.2))


@asset("TEC_DronReg", "Dron de reg", "vehicle", "tecnat", prop=True, budget=7000)
def dron_reg():
    """Àmfora voladora de 1,6 m d'ample i 1 m d'alt; a terra s'aguanta sobre quatre potes."""
    drone_water()
    solid((0.55, 0.55, 0.95), (0, 0, 0.475))
    solid((1.35, 1.35, 0.16), (0, 0, 0.62))
    anchor("light", (0, 0, 0.35))


@asset("TEC_DronVigilancia", "Dron de vigilància", "vehicle", "tecnat", prop=True, budget=6000)
def dron_vigilancia():
    """Esfera de 0,9 m d'ample amb un ull d'estel; mira a -Y i a terra s'aguanta sobre tres potes."""
    drone_watch()
    solid((0.86, 0.86, 0.12), (0, 0, 0.565))
    solid((0.40, 0.40, 0.70), (0, 0, 0.36))
    anchor("light", (0, -0.35, 0.42))
