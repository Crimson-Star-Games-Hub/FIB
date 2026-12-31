"""Granada, fites de l'Alhambra: Torre de Comares, Porta de la Justícia i torre de la Vela.

A dos terços de la mida real. El Tecnat les ha restaurades sense esborrar-les: tapial
refet per tongades, gelosies amb llum càlida al darrere i algun estel de llautó.
"""
from grx_parts import *  # noqa: F401,F403


def tapial_tower(r, h, holes, t=0.9, bevel=0.03):
    """Cos de torre de tapial amb cantonades de maó dentades."""
    # En dues alçades: si no, la fosca de l'ampit baixa en franges fins a les finestres
    cut = h - 2.4
    body(-r, r, -r, r, cut, holes, t=t, mat=TAP, bevel=bevel)
    body(-r, r, -r, r, h, t=t, z0=cut, mat=TAP, bevel=bevel)
    for face in "snew":
        for s in (-1, 1):
            quoin_bricks(face, s * r, r, 1.3, h - 0.3, -s)


def talus(rx, ry, h, out, mat=RUBBLE):
    """Sòcol atalussat (quatre cares), amb una filada de maó a sobre."""
    for k, (z0, z1, m) in enumerate(((0.0, h, mat), (h, h + 0.10, BRICK))):
        g0, g1 = (out, 0.10) if k == 0 else (0.12, 0.12)
        add(loft([[(sx * (rx + g), sy * (ry + g), z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for g, z in ((g0, z0), (g1, z1))], "Talus", m))


@asset("GRX_TorreComares", "Torre de Comares", "edifici", "granada", budget=26000)
def torre_comares():
    """Massa quadrada d'11 m de costat i 25 m d'alt. Tres balcons d'arc a tres cares i, darrere, el portal del palau."""
    R, H, T = 5.5, 23.6, 0.9
    zb, zu = 5.4, 12.6
    low = [(-3.0, 1.45, 8.0, False), (0.0, 1.9, 7.9, True), (3.0, 1.45, 8.0, False)]
    holes = {}
    for face in "sew":
        holes[face] = [arched_hole(u, zb, w, zs) for u, w, zs, _ in low] + [arched_hole(-2.8 + 1.4 * i, zu, 0.62, zu + 0.95) for i in range(5)] + [arched_hole(s * 1.6, 18.6, 0.5, 19.5) for s in (-1, 1)]
    holes["n"] = [portal_hole(0, 2.0, 2.3)] + [arched_hole(s * 1.5, 7.2, 0.7, 8.3) for s in (-1, 1)] + [arched_hole(s * 1.6, 18.6, 0.5, 19.5) for s in (-1, 1)]
    tapial_tower(R, H, holes, T, 0.0)
    talus(R, R, 1.25, 0.55)
    for face in "sew":
        for u, w, zs, twin in low:
            arched_window(face, u, zb, w, zs, R, T, "mig", "gelosia", twin=twin)
            # Balcó de guix i fusta sobre canets
            f(face, u, R + 0.16, zb - 0.16, w + 0.7, 0.42, 0.14, MARBLE, 0.015)
            many(face, [(u + (k - 1) * (w + 0.3) / 2, R + 0.10, zb - 0.36, 0.14, 0.30, 0.28) for k in range(3)], YES)
        for i in range(5):
            arched_window(face, -2.8 + 1.4 * i, zu, 0.62, zu + 0.95, R, T, "mig", "vidre", frame=False, n=8, sill=None)
        alfiz(face, 0, R, zu - 0.10, zu + 1.60, 6.7, 0.12, 0.05, YES)
        f(face, 0, R + 0.02, zu - 0.16, 6.94, 0.08, 0.12, YES, 0.0)
        star_plate(face, 0, R - 0.005, 10.55, 0.42, 0.05, YES)
        star_plate(face, 0, R + 0.045, 10.55, 0.27, 0.03, BRASS, turn_=pi / 8)
        star_plate(face, 0, R + 0.07, 10.55, 0.13, 0.03, WARM)
    for face in "snew":
        for s in (-1, 1):
            arched_window(face, s * 1.6, 18.6, 0.5, 19.5, R, T, "mig", "fosc", BRICK, False, n=8, sill=None)
        # Coronament: faixa de maó, cinta vidriada i merlets amb caputxa
        f(face, 0, R + 0.03, H - 0.62, 2 * R + (0.08 if face in "sn" else 0.0), 0.10, 0.16, BRICK, 0.0)
        f(face, 0, R + 0.015, H - 0.44, 2 * R, 0.05, 0.14, TURQ, 0.0)
        battlement(face, -R + (0.0 if face in "sn" else 0.95), R - (0.0 if face in "sn" else 0.95), R, H - 0.02)
    # Terrat i caseta de l'escala
    add(L.box((2 * R - 0.4, 2 * R - 0.4, 0.2), (0, 0, H - 0.95), mat_name=BRICK, bevel=0.0))
    f("s", 2.2, -2.2, H + 0.45, 2.6, 2.6, 2.7, TAP, 0.03)
    hipped(0.9, 3.5, 0.9, 3.5, H + 1.70, 0.75, 0.25, 2)
    # Cicatrius: caixes de tapial refetes que no lliguen del tot
    for face, u, z, c, r in (("s", 2.9, 15.6, 2, 3), ("w", -2.6, 2.6, 2, 3), ("n", 2.7, 12.4, 2, 4), ("e", 1.9, 20.4, 3, 2), ("s", -3.2, 2.2, 2, 3)):
        patches(face, u, R, z, c, r, seed=int(z * 10))
    # Portal del palau (darrere)
    portal("n", 0, R - T, R, 2.0, 2.3, both=False)
    alfiz("n", 0, R, 1.55, 4.25, 3.0, 0.13, 0.06)
    f("n", 0, R + 0.010, 4.95, 3.26, 0.04, 1.12, T_LACE, 0.0)
    f("n", 0, R + 0.03, 5.56, 3.4, 0.10, 0.12, YESC, 0.0)
    muqarnas_line("n", -1.7, 1.7, R, 5.75, 3, 0.26, 0.13, 0.16)
    eave("n", -2.2, 2.2, R, 6.75, 0.8, 0.44)
    tiles(P, (2.3, R + 0.95, 6.76), (-2.3, R + 0.95, 6.76), (2.3, R - 0.02, 7.12), (-2.3, R - 0.02, 7.12), 2, rafters=False, soffit=False)
    for s in (-1, 1):
        tile_dado("n", min(s * 1.62, s * 2.9), max(s * 1.62, s * 2.9), R + 0.12, 1.55)
        f("n", s * 2.26, R + 0.06, 0.9, 1.30, 0.13, 1.8, YES, 0.0)
    f("n", 0, R - T + 0.03, 2.1, 2.5, 0.05, 4.2, DARK, 0.0)
    for s in (-1, 1):
        leaf("n", s * 0.62, R - T + 0.10, 0.0, 1.22, 3.9, WOODDARK, "taulons", BRASS)
    anchor("door", (0, R, 0), 180, 2.0, 3.7)
    star_lamp((0, R + 0.75, 5.35), 0.20, rod=1.13)
    for face in "sew":
        anchor("light", place(face, 0, R + 0.5, 7.0), 0)


def hand_relief(face, u, o, z, s, mat=MARBLE):
    """Mà oberta tallada a la clau de l'arc."""
    add(flat(face, [(u + a * s, z + b * s) for a, b in ((-0.15, -0.50), (0.15, -0.50), (0.13, -0.30), (0.25, -0.12), (0.23, 0.10), (-0.21, 0.10), (-0.23, -0.12), (-0.13, -0.30))], o, o + 0.10 * s, mat, "Palmell"))
    for a, b, h, tilt in ((-0.165, 0.27, 0.36, 0.05), (-0.055, 0.32, 0.46, 0.01), (0.055, 0.31, 0.44, -0.01), (0.165, 0.25, 0.32, -0.06)):
        with group(place(face, u + a * s, o + 0.05 * s, z + b * s), (0, -tilt, 0)):
            add(L.box((0.095 * s, 0.10 * s, h * s), (0, 0, 0), mat_name=mat, bevel=0.03 * s, segs=1))
    with group(place(face, u + 0.32 * s, o + 0.05 * s, z + 0.02 * s), (0, 0.55, 0)):
        add(L.box((0.10 * s, 0.10 * s, 0.32 * s), (0, 0, 0), mat_name=mat, bevel=0.03 * s, segs=1))
    f(face, u, o + 0.07 * s, z - 0.55 * s, 0.38 * s, 0.14 * s, 0.14 * s, mat, 0.02 * s)


def key_relief(face, u, o, z, s, mat=MARBLE):
    """Clau tallada a la clau de l'arc interior."""
    ring(0.15 * s, 0.045 * s, place(face, u, o + 0.03 * s, z + 0.30 * s), mat, (pi / 2, 0, 0), 16, 6)
    f(face, u, o + 0.03 * s, z - 0.08 * s, 0.075 * s, 0.08 * s, 0.56 * s, mat, 0.0)
    for dz in (-0.30, -0.16):
        f(face, u + 0.10 * s, o + 0.03 * s, z + dz * s, 0.17 * s, 0.07 * s, 0.075 * s, mat, 0.0)


@asset("GRX_PuertaJusticia", "Porta de la Justícia", "edifici", "granada", budget=26000)
def porta_justicia():
    """Torre porta d'11 × 8 m i 15 m d'alt. S'hi passa de banda a banda: arc gran, pati de defensa i porta interior de 2,2 m."""
    X, Y, H = 5.5, 4.0, 13.6
    big, zs = 4.4, 4.7
    # Paret de davant amb el gran arc, costats, paret interior i paret de darrere
    add(wall("s", -X, X, 0, H, Y - 1.5, Y, TAP, [portal_hole(0, big, zs)], None, 0.05))
    add(wall("n", -X, X, 0, H, Y - 1.0, Y, TAP, [portal_hole(0, 2.4, 2.5)] + [arched_hole(s * 2.6, 8.0, 0.7, 9.0, "ferradura") for s in (-1, 1)], None, 0.05))
    for face in "ew":
        add(wall(face, -Y + 0.03, Y - 0.03, 0, H, X - 1.0, X, TAP, [arched_hole(0.6, 8.2, 0.6, 9.2, "ferradura")], None, 0.05))
        arched_window(face, 0.6, 8.2, 0.6, 9.2, X, 1.0, "ferradura", "vidre", BRICK, True, n=12)
        for s in (-1, 1):
            quoin_bricks(face, s * Y, X, 1.3, H - 0.3, -s)
    zi = 0.4
    add(wall("s", -X + 0.95, X - 0.95, 0, H - 0.9, -zi - 0.8, -zi, TAP, [portal_hole(0, 2.2, 2.35)], None, 0.0))
    w, _ = portal("s", 0, Y - 1.5, Y, big, zs, mat=BRICK, dov=0.07, dovr=0.72, both=False, count=25, n=30, mats=(ALAB, BRICK))
    arch_band("n", [(a, b) for a, b in [(u, z + zs) for u, z in arc_curve("ferradura", big, 24)]], -(Y - 1.5), 0.30, 0.05, BRICK)
    zc, r = shoe(zs, big)
    top = zc + r
    # Clau de marbre amb la mà
    add(flat("s", [(-0.36, top - 0.02), (0.36, top - 0.02), (0.56, top + 1.05), (-0.56, top + 1.05)], Y - 0.02, Y + 0.12, MARBLE, "Clau"))
    hand_relief("s", 0, Y + 0.115, top + 0.52, 0.78, BRASS)
    alfiz("s", 0, Y, 3.9, top + 1.30, 7.1, 0.20, 0.09, BRICK)
    for s in (-1, 1):
        # Impostes i muntants del gran arc
        f("s", s * (big / 2 + 0.34), Y - 0.62, zs - 0.12, 0.80, 1.62, 0.22, ALAB, 0.02)
        for u in (3.05, 4.75):
            star_plate("s", s * 4.62, Y - 0.005, 6.1 + (u - 3.05) * 1.2, 0.34, 0.05, YES if u < 4 else TURQ)
        solid((X - big / 2, 1.5, H), (s * (X + big / 2) / 2, -Y + 0.75, H / 2))
        solid((1.0, 2 * Y, H), (s * (X - 0.5), 0, H / 2))
        solid((X - 1.1, 0.8, H - 1), (s * (X + 1.1) / 2, zi + 0.4, H / 2 - 0.5))
        solid((X - 1.2, 1.0, H), (s * (X + 1.2) / 2, Y - 0.5, H / 2))
    solid((big, 1.5, H - top), (0, -Y + 0.75, (H + top) / 2))
    solid((2.4, 1.0, H - 4.4), (0, Y - 0.5, (H + 4.4) / 2))
    solid((2.2, 0.8, 8.4), (0, zi + 0.4, 8.4))
    # Porta interior: ferradura amb la clau, columnes adossades, faixa de guix i fornícula d'estel
    portal("s", 0, -zi - 0.8, -zi, 2.2, 2.35, dov=0.05, dovr=0.44, count=19)
    zc, r = shoe(2.35, 2.2)
    add(flat("s", [(-0.17, zc + r + 0.01), (0.17, zc + r + 0.01), (0.27, zc + r + 0.62), (-0.27, zc + r + 0.62)], -zi - 0.02, -zi + 0.09, MARBLE, "Clau"))
    key_relief("s", 0, -zi + 0.085, zc + r + 0.32, 0.62, BRASS)
    for s in (-1, 1):
        for k in (1.62, 1.92):
            small_column(s * k, zi - 0.14, 0, 3.45, 0.085, box_=False, segs=10)
        f("s", s * 1.77, -zi + 0.13, 3.52, 0.78, 0.30, 0.14, YES, 0.0)
        tile_dado("s", min(s * 2.2, s * 4.5), max(s * 2.2, s * 4.5), -zi, 1.5, detail=False)
    f("s", 0, -zi + 0.02, 5.05, 4.6, 0.06, 0.34, YES, 0.0)
    f("s", 0, -zi + 0.012, 6.45, 4.4, 0.04, 2.3, T_WAVE, 0.0)
    sebka("s", 0, -zi + 0.035, 6.45, 4.4, 2.3, 0.44, 0.05, 0.035, YESC)
    f("s", 0, -zi + 0.02, 7.68, 4.6, 0.07, 0.16, YES, 0.0)
    f("s", 0, -zi + 0.05, 6.4, 1.15, 0.12, 1.75, MARBLE, 0.02)
    add(flat("s", [(-0.42, 5.7), (0.42, 5.7), (0.42, 6.6)] + [(0.42 * cos(pi * i / 8), 6.6 + 0.42 * sin(pi * i / 8)) for i in range(1, 8)] + [(-0.42, 6.6)], -zi + 0.08, -zi + 0.125, DARK, "Fornicula"))
    star_lamp((0, zi - 0.28, 6.28), 0.24)
    f("s", 0, -zi + 0.22, 5.62, 1.05, 0.40, 0.12, MARBLE, 0.02)
    # Passadís cobert i sortida
    for s in (-1, 1):
        f("w", 2.1, -s * 1.42, 2.1, 1.85, 0.16, 4.2, LIME, 0.0)
        f("w", 2.1, -s * 1.335, 0.6, 1.85, 0.03, 1.2, T_STAR, 0.0)
        solid((0.25, 1.9, 4.2), (s * 1.42, 2.1, 2.1))
    f("s", 0, -2.1, 4.35, 3.0, 1.9, 0.3, WOODDARK, 0.0)
    star_lamp((0, 2.1, 3.55), 0.16, rod=0.42)
    portal("n", 0, Y - 1.0, Y, 2.4, 2.5, mat=BRICK, dov=0.05, dovr=0.42, both=False, count=19)
    alfiz("n", 0, Y, 2.1, 5.2, 3.8, 0.14, 0.07, BRICK)
    for s in (-1, 1):
        arched_window("n", s * 2.6, 8.0, 0.7, 9.0, Y, 1.0, "ferradura", "gelosia", BRICK, True, n=12)
        quoin_bricks("s", s * X, Y, 1.3, H - 0.3, -s)
        quoin_bricks("n", s * X, Y, 1.3, H - 0.3, -s)
        # Fulles folrades de planxa, obertes contra el passadís
        with group((s * 1.16, zi + 0.86, 0), (0, 0, s * -0.10)):
            add(L.box((0.10, 1.25, 3.7), (0, 0.63, 1.87), mat_name=WOODDARK, bevel=0.01))
            for k in range(8):
                add(L.box((0.13, 1.22, 0.10), (0, 0.63, 0.25 + k * 0.45), mat_name=IRON, bevel=0.0))
    add(L.box((2 * X - 0.6, 2 * Y - 0.6, 0.2), (0, 0, H - 0.95), mat_name=BRICK, bevel=0.0))
    for face in "snew":
        a, o = (X, Y) if face in "sn" else (Y, X)
        f(face, 0, o + 0.03, H - 0.55, 2 * a + (0.08 if face in "sn" else 0.0), 0.10, 0.18, BRICK, 0.0)
        g = 0.0 if face in "sn" else 0.9
        battlement(face, -a + g, a - g, o, H - 0.02)
    for s in (-1, 1):
        for y0, y1, x0, x1 in ((-Y - 0.35, -Y + 1.5, big / 2 + 0.02, X + 0.35), (Y - 1.0, Y + 0.35, 1.45, X + 0.35)):
            add(loft([[(s * a, b, z) for a, b in ((x0, y0 + g * (y0 < -Y)), (x1 - g, y0 + g * (y0 < -Y)), (x1 - g, y1 - g * (y1 > Y)), (x0, y1 - g * (y1 > Y)))] for g, z in ((0.0, 0.0), (0.25, 0.95))], "Socol", RUBBLE))
    for s in (-1, 1):
        star_lamp((s * 2.95, -Y - 0.32, 4.1), 0.20, light=s > 0)
        pipe([(s * 2.95, -Y, 4.62), (s * 2.95, -Y - 0.32, 4.72), (s * 2.95, -Y - 0.32, 4.38)], 0.018, BRASS, 0.08, 6)
        anchor("npc", (s * 3.4, -Y - 0.9, 0))


@asset("GRX_TorreVela", "Torre de la Vela", "edifici", "granada", budget=26000)
def torre_vela():
    """Torre mestra de l'Alcazaba: massa llisa de 17 m amb espadanya, sobre un baluard transitable amb escala."""
    R, H, T = 4.6, 17.0, 0.9
    holes = {fc: [arched_hole(s * 1.5, 11.6, 0.75, 12.8, "ferradura") for s in (-1, 1)] + [arched_hole(0, 7.4, 0.55, 8.4)] for fc in "snew"}
    holes["s"] = [arched_hole(s * 1.5, 11.6, 0.75, 12.8, "ferradura") for s in (-1, 1)] + [arched_hole(0, 8.4, 0.55, 9.3), portal_hole(0, 1.5, 6.05, z=4.2)]
    tapial_tower(R, H, holes, T)
    talus(R, R, 1.1, 0.5)
    for face in "snew":
        for s in (-1, 1):
            arched_window(face, s * 1.5, 11.6, 0.75, 12.8, R, T, "ferradura", "gelosia", BRICK, True, n=12, sill=BRICK)
        arched_window(face, 0, 8.4 if face == "s" else 7.4, 0.55, 9.3 if face == "s" else 8.4, R, T, "mig", "fosc", BRICK, False, n=8, sill=None)
        # Ampit llis: a la Vela els merlets es van perdre fa segles
        f(face, 0, R + 0.03, H - 1.10, 2 * R + (0.08 if face in "sn" else 0), 0.10, 0.16, BRICK, 0.0)
        f(face, 0, R - 0.24, H + 0.03, 2 * R + (0.16 if face in "sn" else -0.9), 0.64, 0.12, BRICK, 0.0)
    add(L.box((2 * R - 0.5, 2 * R - 0.5, 0.2), (0, 0, H - 1.05), mat_name=BRICK, bevel=0.0))
    # Espadanya de maó amb la campana gran
    y = -R + 1.0
    zz = H - 0.95
    with group((0, y, 0)):
        add(wall("s", -1.55, 1.55, zz, H + 3.5, -0.42, 0.42, BRICK, [rect_hole(0, H + 0.75, 1.62, 2.2)], None, 0.02))
        arch(P, "s", 0, H + 2.13, 1.62, 0.81, -0.42, 0.42, BRICK)
        for fc in "sn":
            for s in (-1, 1):
                pilaster(fc, s * 1.22, 0.40, H + 0.3, H + 3.2, 0.42, 0.10, ALAB)
            moulding(fc, -1.62, 1.62, 0.42, H + 3.32, CORNICE, ALAB)
            pediment(fc, 0, 0.30, H + 3.72, 3.3, 0.85, ALAB)
        add(flat("s", [(-1.55, H + 3.4), (1.55, H + 3.4), (0, H + 4.50)], -0.34, 0.34, BRICK))
        f("s", 0, 0, H + 0.70, 1.9, 1.0, 0.12, ALAB, 0.02)
        for s in (-1, 1):
            turn([(0, 0), (0.18, 0), (0.12, 0.10), (0.20, 0.30), (0.06, 0.62), (0, 0.72)], ALAB, (s * 1.45, 0, H + 3.58), segs=10)
        # Campana, jou de fusta i batall
        turn([(0, 1.02), (0.12, 1.02), (0.24, 0.96), (0.30, 0.80), (0.33, 0.45), (0.42, 0.18), (0.54, 0.0), (0.50, -0.02), (0.38, 0.18), (0.27, 0.5), (0.24, 0.78), (0, 0.84)], "MAT_KcCopperGreen", (0, 0, H + 1.18), segs=22, angle=50)
        for z_ in (0.12, 0.36, 0.80):
            ring(0.455 - z_ * 0.17, 0.018, (0, 0, H + 1.18 + z_), "MAT_KcCopperGreen", a=22, b=5)
        f("s", 0, 0, H + 2.36, 1.75, 0.24, 0.34, WOODDARK, 0.03)
        pipe([(0, 0, H + 2.0), (0, 0, H + 1.10)], 0.03, IRON, 0.0, 6)
        ball(0.09, (0, 0, H + 1.12), IRON, segs=8)
        f("s", 0, 0, H + 5.05, 0.05, 0.05, 1.3, IRON, 0.0)
        star_plate("s", 0, -0.02, H + 5.45, 0.26, 0.04, BRASS)
    solid((3.1, 0.85, 4.4), (0, y, H + 1.4))
    for s in (-1, 1):
        pole_flag(s * 3.6, -R + 0.45, H, 4.2, 1.7, 1.05, "MAT_KcTecBanner" if s > 0 else "MAT_KcClothWhite", STEEL, 0.045, pi * 0.12 if s > 0 else pi * 0.08, s + 3)
    # Baluard: terrassa a 4,2 m pel davant i per l'est, amb merlets
    A, B, zt = R + 3.0, R + 3.2, 4.2
    for x0, x1, y0, y1 in ((-R - 0.3, A, -B, -R + 0.1), (R - 0.1, A, -R + 0.1, R - 1.2)):
        add(L.box((x1 - x0, y1 - y0, zt - 0.06), ((x0 + x1) / 2, (y0 + y1) / 2, zt / 2 - 0.03), mat_name=TAP, bevel=0.05, segs=1))
        add(L.box((x1 - x0 - 0.6, y1 - y0 - (0.55 if y0 < -R else -0.1), 0.10), ((x0 + x1) / 2, (y0 + y1) / 2 + 0.05, zt - 0.045), mat_name=BRICK, bevel=0.0))
        solid((x1 - x0, y1 - y0, zt), ((x0 + x1) / 2, (y0 + y1) / 2, zt / 2))
    for fc, a, b, o in (("s", -R + 1.5, A, B), ("e", -B + 0.5, R - 1.2, A)):
        f(fc, (a + b) / 2, o - 0.21, zt + 0.22, b - a, 0.42, 0.50, TAP, 0.02)
        battlement(fc, a, b, o, zt + 0.46, 0.42, 0.75, 0.55, 0.75, 0.34)
        solid((b - a, 0.42, 1.5) if fc == "s" else (0.42, b - a, 1.5), place(fc, (a + b) / 2, o - 0.21, zt + 0.7))
    f("w", -(R + B) / 2 + 0.0, R + 0.10, zt + 0.5, B - R + 0.2, 0.36, 1.0, TAP, 0.02)
    solid((0.36, B - R, 1.0), (-R - 0.10, -(R + B) / 2, zt + 0.5))
    f("n", (A + R) / 2, R - 1.4, zt + 0.5, A - R, 0.36, 1.0, TAP, 0.02)
    solid((A - R, 0.36, 1.0), ((A + R) / 2, R - 1.4, zt + 0.5))
    # Escala adossada al davant: puja d'oest... de fora cap al replà obert de l'esquerra
    n, run, wd = 25, 0.27, 1.5
    rise = zt / n
    x_top = -R + 1.4
    for i in range(n):
        h = zt - rise * i
        x = x_top + run * (i + 0.5)
        add(L.box((run + 0.03, wd, h - 0.02 if i == 0 else h), (x, -B - wd / 2 + 0.02, h / 2), mat_name=ALAB if i % 1 == 0 else BRICK, bevel=0.0))
        solid((run, wd, h), (x, -B - wd / 2 + 0.02, h / 2))
    add(L.box((1.75, wd, zt), (x_top - 0.86, -B - wd / 2 + 0.02, zt / 2), mat_name=TAP, bevel=0.03, segs=1))
    solid((1.75, wd, zt), (x_top - 0.86, -B - wd / 2 + 0.02, zt / 2))
    L_ = [(x_top - 1.75, zt + 0.9), (x_top, zt + 0.9), (x_top + n * run, 0.9), (x_top + n * run, 0.0), (x_top - 1.75, 0.0)]
    add(flat("s", L_, B + wd - 0.04, B + wd + 0.24, TAP, "Ampit"))
    add(bar3((x_top - 1.76, -B - wd - 0.10, zt + 0.93), (x_top + 0.05, -B - wd - 0.10, zt + 0.93), 0.36, 0.08, BRICK, 0.0))
    add(bar3((x_top, -B - wd - 0.10, zt + 0.93), (x_top + n * run, -B - wd - 0.10, 0.93), 0.36, 0.08, BRICK, 0.0))
    f("w", -B - wd / 2, -x_top + 1.62, zt + 0.45, wd + 0.2, 0.26, 0.9, TAP, 0.02)
    solid((0.26, wd + 0.2, 0.9), (x_top - 1.62, -B - wd / 2, zt + 0.45))
    for i in range(5):
        h = zt - (zt / 5) * i + 0.45
        solid((n * run / 5, 0.26, h), (x_top + n * run * (i + 0.5) / 5, -B - wd - 0.10, h / 2))
    # Porta de la torre, a la terrassa
    portal("s", 0, R - T, R, 1.5, 6.05, z=4.2, mat=BRICK, dov=0.05, dovr=0.32, both=False, count=15)
    f("s", 0, R - T + 0.04, 5.6, 1.9, 0.05, 3.0, DARK, 0.0)
    leaf("s", 0, R - 0.45, 4.2, 1.6, 3.2, WOODDARK, "taulons", IRON)
    anchor("door", (0, -R, 4.2), 0, 1.5, 2.9)
    for s in (-1, 1):
        star_lamp((s * 1.45, -R - 0.30, 6.6), 0.16, light=s > 0)
        pipe([(s * 1.45, -R, 7.05), (s * 1.45, -R - 0.30, 7.10), (s * 1.45, -R - 0.30, 6.82)], 0.014, BRASS, 0.06, 6)
    anchor("npc", (A - 1.2, -B + 1.2, zt))
