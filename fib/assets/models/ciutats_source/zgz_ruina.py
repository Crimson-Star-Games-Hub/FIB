"""Zaragoza, el que la Confederació encara no ha refet: bloc, casa de ràfec, porxos i una torre del Pilar escapçada amb el capitell a terra."""
from ruina_parts import *  # noqa: F401,F403
from zgz_parts import BLUE, CORNICE, GOLD, SLATE, corinthian, crest, giant, lantern, low_arc, many, octagon_, prism_xy, ribbon, ribs, urn  # noqa: F401

ARAG, ALAB = "MAT_KcBrickAragon", "MAT_KcStoneAlabaster"
LEAD, TIMB = "MAT_KcLeadSheet", "MAT_KcPlanksGrey"


@asset("ZGZ_BlocEnsorrat", "Bloc de totxo esllavissat", "ruina", "zaragoza", budget=25000)
def bloc_ensorrat():
    """14 × 10 m, com `ZGZ_BlocRestaurat`. La meitat dreta és un vessant de runa i l'esquerra encara fa quatre plantes; 17 m."""
    zs = [4.0 + 3.2 * k for k in range(4)]
    us = (-5.4, -2.7, 0.0, 2.7, 5.4)
    s = [(-5.2, 1.75, 1.9, 2.3), (-2.75, 1.75, 1.9, 2.3), (0, 1.45, 1.7, 2.9), (2.75, 1.75, 1.9, 2.3)] + [(u, z + 1.6, 1.15, 1.65) for z in zs for u in us]
    ruin(-7, 7, -5, 5, {"s": [(0, 16.4), (.2, 17.2), (.34, 14.0), (.46, 9.4), (.6, 5.6), (.78, 3.2), (1, 2.2)], "n": [(0, 17), (.3, 15.6), (.6, 10.2), (1, 6.4)],
                         "w": [(0, 16.6), (.5, 17.4), (1, 17)], "e": [(0, 2.2), (.4, 4.2), (1, 6.4)]},
         [(4.0, -6.6, 5.0, 0.0), (7.2, -6.6, 2.6, 0.05), (10.4, -6.6, 0.6, 0.08), (13.6, -6.6, -2.4, 0.04)], ARAG,
         {"s": s, "n": [(u, z + 1.6, 1.15, 1.65) for z in zs for u in us], "w": [(v, z + 1.6, 1.15, 1.65) for z in zs for v in (-2.8, 0, 2.8)]}, 97, dress=ALAB, inner=ARAG, heap=(1.8, 2.8), skirt=1.2)


@asset("ZGZ_CasaAleroRuina", "Casa de ràfec esventrada", "ruina", "zaragoza", budget=24000)
def casa_alero_ruina():
    """12 × 9 m, com `ZGZ_CasaAlero`. Ha perdut la coberta i mitja façana; a l'esquerra encara aguanten la galeria i un tros de ràfec."""
    gal = [-5.2 + 0.945 * i for i in range(12)]
    s = [(0, 1.7, 2.6, 3.4), (-4.0, 2.0, 1.1, 1.5), (4.0, 2.0, 1.1, 1.5)] + [(u, 5.6, 1.15, 2.5) for u in (-4.0, 0.0, 4.0)] + [(u, 9.77, 0.62, 1.5) for u in gal]
    n = [(u, 5.7, 1.0, 1.9) for u in (-4.0, 0.0, 4.0)] + [(2.6, 1.05, 1.0, 2.2), (-2.6, 1.9, 1.6, 1.2)] + [(u, 9.77, 0.62, 1.5) for u in gal]
    side = [(u, 5.7, 1.0, 1.9) for u in (-2.6, 0.0, 2.6)]
    prof = {"s": [(0, 11.5), (.34, 11.5), (.44, 9.2), (.56, 7.4), (.7, 4.4), (1, 3.0)], "n": [(0, 11.4), (.5, 10.8), (.72, 8.0), (1, 6.2)],
            "w": [(0, 11.5), (.5, 12.4), (1, 11.4)], "e": [(0, 3.0), (.45, 5.2), (1, 6.2)]}
    ruin(-6, 6, -4.5, 4.5, prof, [(4.0, -5.6, 4.6, 0.03), (8.5, -5.6, -0.6, 0.06)], ARAG, {"s": s, "n": n, "w": side, "e": side}, 131, t=0.45, dress=ALAB, inner=ARAG,
         heap=(1.4, 2.3), skirt=1.1)
    # Dovelles del portal, sòcol i impostes fins on arriba el mur
    a, b, k = low_arc(2.6, 1.28, 0, 13), low_arc(4.0, 1.98, 0, 13), 0
    for k in range(11):
        add(flat("s", [(p[0], 2.12 + p[1]) for p in (a[k], a[k + 1], b[k + 1], b[k])], 4.45, 4.62 if k % 2 else 4.59, ALAB, "Dovella"))
    many("s", [(-1.655, 4.52, 0.35 + 0.68 * i, 0.72, 0.17, 0.665) for i in range(3)] + [(1.655, 4.52, 0.35 + 0.68 * i, 0.72, 0.17, 0.665) for i in range(3)], ALAB)
    many("s", [(-4.0, 4.54, z, 3.9, 0.18, 0.12) for z in (3.9, 8.45)] + [(0.9, 4.54, 3.9, 5.8, 0.18, 0.12)], ALAB)
    # El tros de ràfec que queda: cans, taulell i teules penjant
    for i in range(6):
        u = -5.85 + 0.72 * i
        add(bar3((u, -4.2, 11.40), (u, -5.75 - 0.10 * (i % 3), 11.32 - 0.05 * (i % 2)), 0.15, 0.22, TIMB, 0.0))
        add(bar3((u + 0.36, -4.2, 11.40), (u + 0.36, -5.25, 11.36), 0.13, 0.20, TIMB, 0.0))
    box((4.1, 1.25, 0.07), (-3.95, -5.0, 11.52), TIMB, 0.0)
    rng = Random(5)
    for i in range(15):
        add(bar3((-5.85 + 0.27 * i, -4.35, 11.70), (-5.85 + 0.27 * i, -5.45 - rng.uniform(0, 0.30), 11.61), 0.22, 0.09, "MAT_RoofTile", 0.0))


@asset("ZGZ_PorxosRuina", "Porxos de passeig ensorrats", "ruina", "zaragoza", budget=24000)
def porxos_ruina():
    """8 m de front i 9 de fons, com `ZGZ_Porxos`: s'enrajola a la mateixa filera. Queden un arc sencer, mitja façana i la paret del fons."""
    PZ, F = 5.4, 3.2
    wins = [(c, PZ + 0.35 + 1.175 + F * k, 1.25, 2.35) for k in range(3) for c in (-2.0, 2.0)]
    prof = {"s": [(0, 14.8), (.16, 15.0), (.34, 12.4), (.5, 8.6), (.62, 6.0), (.85, 4.0), (1, 2.6)], "n": [(0, 15.2), (.4, 14.0), (.7, 10.4), (1, 8.6)],
            "w": [(0, 14.8), (.5, 15.4), (1, 15.2)], "e": [(0, 2.6), (.4, 5.4), (1, 8.6)]}
    ruin(-4, 4, 0, 9, prof, [(PZ, -3.6, 1.8, 0.02), (PZ + F, -3.6, 0.2, 0.05), (PZ + 2 * F, -3.6, -1.4, 0.07)], ARAG,
         {"s": [(c, 2.2, 3.0, 4.5) for c in (-2.0, 2.0)] + wins, "n": wins}, 151, t=0.6, dress=ALAB, inner=ARAG, heap=(1.2, 2.6), skirt=1.0)
    # L'arc que aguanta
    a, b = low_arc(3.0, 1.25, 0, 13), low_arc(4.0, 1.75, 0, 13)
    for c, count in ((-2.0, 13),):
        for i in range(count):
            add(flat("s", [(c + p[0] * 0.996, 3.2 + p[1]) for p in (a[i], a[i + 1], b[i + 1], b[i])], -0.05, 0.14 if i == 6 else 0.07, ALAB, "Dovella"))
    for u, w, top in ((-3.75, 0.5, 3.2), (0, 1.0, 3.2), (3.75, 0.5, 2.1)):
        f("s", u, -0.28, 0.45, w + 0.08, 0.80, 0.90, ALAB, 0.0)
        many("s", [(u, 0.02, 1.22 + 0.55 * k, w, 0.10, 0.50) for k in range(4) if 1.5 + 0.55 * k < top], ALAB)
    # Balustrada i pilastra gegant de la banda dreta
    many("s", [(-2.4, 0.18, PZ + 0.36, 3.1, 0.50, 0.12), (-2.5, 0.40, PZ + 1.18, 2.8, 0.22, 0.10)] + [(-3.8 + 0.27 * i, 0.40, PZ + 0.78, 0.12, 0.12, 0.76) for i in range(10)], ALAB)
    giant("s", -3.82, 0, PZ + 0.42, 14.2, 0.28, 0.10)
    many("s", [(-3.35, 0.12, 14.72, 1.25, 0.34, 0.24), (-3.35, 0.24, 14.95, 1.25, 0.58, 0.22)], ALAB)


@asset("ZGZ_PilarTorreTrencada", "Torre del Pilar escapçada", "ruina", "zaragoza", budget=24000)
def pilar_torre_trencada():
    """La mateixa base que `ZGZ_PilarTorre`, trencada per sobre del segon cos: 23 m al cantó dret i 12 a l'esquerre, cap on va caure."""
    R = 3.85
    w = [(0, z + 0.95, 0.9, 1.9) for z in (7.0, 14.6)]
    prof = {"s": [(0, 12.2), (.22, 13.6), (.42, 17.2), (.6, 19.4), (.8, 23.0), (1, 23.4)], "n": [(0, 13.0), (.3, 15.0), (.55, 20.4), (.8, 22.4), (1, 22.0)],
            "w": [(0, 12.2), (.5, 11.2), (1, 13.0)], "e": [(0, 23.4), (.45, 24.2), (1, 22.0)]}
    ruin(-R, R, -R, R, prof, [(10.2, -3.2, 3.2, 0.03)], ARAG, {"s": [(0, 1.25, 1.2, 2.5)] + w, "n": w, "e": w, "w": w}, 171, t=0.7, dress=ALAB, inner=ARAG, heap=(1.0, 1.7), skirt=1.0, slabs=False)
    for face in "snew":
        lo, hi = -R, R
        fn = (lambda u, face=face: along(prof[face], (u + R) / (2 * R))) if face in "sne" else (lambda u: along(prof["w"], (R - u) / (2 * R)))
        k = 2 * R + 0.34 if face in "sn" else 2 * R - 0.02
        if face == "s":
            many(face, [(s * (0.8 + (k / 2 - 0.8) / 2), R + 0.06, 0.9, k / 2 - 0.8, 0.30, 1.8) for s in (-1, 1)], ALAB)
        else:
            many(face, [(0, R + 0.06, 0.9, k, 0.30, 1.8)], ALAB)
        # Pilastres de cantonada, fins una mica per sota del trencament
        quoin = []
        for s in (-1, 1):
            for i in range(29):
                z = 2.18 + 0.72 * i
                if z + 0.9 < min(fn(s * 3.7), fn(s * 2.9)):
                    quoin.append((s * (R - (0.46 if i % 2 else 0.34) + (0.13 if face in "sn" else 0.0)), R + 0.05, z, (0.92 if i % 2 else 0.68) + (0.26 if face in "sn" else 0), 0.20, 0.68))
        many(face, quoin, ALAB)
        ribbon(face, [(-2.35, 2.4), (2.35, 2.4), (2.35, 9.7), (-2.35, 9.7)], R - 0.02, 0.24, 0.14, ARAG, True)
        moulding(face, -R - 0.12, R + 0.12, R + 0.12, 9.97, tuple((1.6 * p, 1.6 * q) for p, q in ((0.03, 0), (0.09, 0.05), (0.09, 0.15), (0.0, 0.20))), ALAB, True)
        # Impostes i plafó del segon cos, només on hi ha mur
        for z in (10.6, 17.4):
            run = [u for u in [-2.2 + 0.4 * i for i in range(12)] if fn(u) > z + 0.8]
            if run:
                many(face, [(u, R + 0.05, z, 0.40, 0.16, 0.24) for u in run], ARAG)
        rail = [(s * 2.35, R + 0.05, 10.75 + 0.5 * i, 0.24, 0.16, 0.5) for s in (-1, 1) for i in range(13) if fn(s * 2.35) > 11.8 + 0.5 * i]
        if rail:
            many(face, rail, ARAG)
    # Bigues del campanar que han quedat encallades a dalt
    for a, b in (((-1.2, -3.4, 15.6), (2.9, 3.0, 21.2)), ((0.4, 3.3, 19.6), (3.3, -2.6, 22.4))):
        add(bar3(a, b, 0.26, 0.30, TIMB, 0.0))


@asset("ZGZ_CapitellCaigut", "Capitell de la torre del Pilar, a terra", "ruina", "zaragoza", budget=24000)
def capitell_caigut():
    """El bulb de pissarra, la llanterna i les campanes de la torre, tombats sobre la seva runa: 13 × 8 m. Cau cap a -X; la llanterna és a l'esquerra."""
    def heap(x, y):
        q = 1 - ((x - 1.6) / 5.4) ** 2 - (y / 3.7) ** 2
        return 1.7 * q if q > 0 else max(-0.08, 0.5 * q)
    slope(-5.4, 6.6, -3.8, 3.8, heap, 191, DUST, 30, 20, -0.08)
    solid((7.0, 4.6, 1.0), (1.8, 0, 0.5))
    bulb = [(2.45, 0.0), (2.0, 0.45), (1.72, 0.85), (1.95, 1.35), (2.25, 1.95), (2.30, 2.55), (2.05, 3.2), (1.55, 3.85), (1.05, 4.35), (0.80, 4.8), (0.80, 5.05)]
    # Ajagut amb la base girada cap a la torre i un pèl enfonsat
    with group((2.3, 0.2, 2.25), (0.0, -pi / 2 - 0.10, 0.16)):
        add(prism_xy(octagon_(2.70), -0.55, 0.05, ALAB))
        turn(bulb, SLATE, (0, 0, 0), (0, 0, pi / 8), 16, 40)
        ribs(0, 0, 0, bulb, 8, 0.16, LEAD, pi / 8)
        for i in range(4):
            with group((0, 0, 0), (0, 0, tau * i / 4)):
                f("s", 0, 2.12, 2.25, 0.62, 0.55, 0.80, LEAD, 0.0)
                f("s", 0, 2.40, 2.22, 0.36, 0.04, 0.52, DARK, 0.0)
                add(flat("s", [(-0.42, 2.62), (0.42, 2.62), (0, 3.0)], 1.7, 2.46, LEAD))
        # Mur del vuitavat que ha vingut enganxat a la base
        for i in range(8):
            with group((0, 0, 0), (0, 0, tau * i / 8)):
                h = (1.5, 0.7, 2.0, 1.1, 0.5, 1.7, 0.9, 1.3)[i]
                f("s", 0, 2.10, -0.5 - h / 2, 1.70, 0.42, h, ARAG, 0.0)
                many("s", [(0.85, 2.22, -0.5 - h * 0.42, 0.34, 0.50, h * 0.84)], ALAB)
    solid((4.6, 4.2, 4.0), (0.6, 0.1, 2.2))
    # La llanterna, partida més enllà
    with group((-3.85, -0.55, 0.78), (0.10, -pi / 2 + 0.12, -0.38)):
        turn([(1.0, 0.0), (1.0, 0.2), (0.72, 0.3), (0.72, 2.0), (0.95, 2.1), (0.95, 2.3), (0.6, 2.45)], ALAB, (0, 0, -1.2), (0, 0, pi / 8), 8, 25)
        for i in range(8):
            with group((0, 0, 0), (0, 0, tau * i / 8)):
                f("s", 0, 0.72 * cos(pi / 8), -0.05, 0.30, 0.04, 1.3, DARK, 0.0)
        turn([(0.92, 0.0), (0.70, 0.25), (0.60, 0.45), (0.82, 0.95), (0.76, 1.4), (0.45, 1.9), (0.20, 2.4), (0.0, 2.9)], SLATE, (0, 0, 1.15), (0, 0, pi / 8), 16, 40)
    solid((3.0, 1.8, 1.4), (-3.9, -0.6, 0.7))
    # Campanes: una de dreta, mig colgada, i l'altra de costat
    bell = [(0.62, 0), (0.60, 0.10), (0.44, 0.40), (0.36, 0.85), (0.26, 1.05), (0, 1.12)]
    turn(bell, "MAT_KcBrassPolished", (4.9, -2.35, 0.30), (0.42, 0.18, 0), 14, 50)
    turn(bell, "MAT_KcBrassPolished", (-1.7, 2.75, 0.52), (1.45, 0.0, 0.7), 14, 50)
    for a, b in (((3.4, -2.9, 0.35), (6.2, -0.9, 1.05)), ((-2.6, 2.0, 0.35), (1.2, 3.0, 1.0)), ((4.6, 1.2, 0.8), (6.0, 2.7, 1.5))):
        add(bar3(a, b, 0.24, 0.28, TIMB, 0.0))
    # Carreus, totxo i trossos de cornisa
    rng = Random(193)
    for i in range(78):
        a, q = rng.uniform(0, tau), rng.uniform(0.35, 1.02)
        x, y, s = 1.4 + 5.3 * q * cos(a), 3.6 * q * sin(a), rng.uniform(0.18, 0.66) * (1.15 - 0.45 * q)
        add(chunk(rng, (s, s * rng.uniform(.5, .9), s * rng.uniform(.4, .75)), (ARAG, ALAB, ARAG, RUIN, ALAB)[i % 5], (x, y, max(0.0, rugged(heap(x, y), x, y, 191) if heap(x, y) > 0.03 else 0.0) + s * 0.12), rough=0.05))
    for x, y, yaw, w in ((5.7, 0.6, 0.5, 1.7), (-0.8, -3.0, -0.2, 1.4), (3.0, 3.1, 0.15, 1.2)):
        with group((x, y, max(0.1, heap(x, y)) + 0.16), (0.16, 0.10, yaw)):
            box((w, 0.55, 0.34), (0, 0, 0), ALAB, 0.02)
            box((w, 0.75, 0.14), (0, 0, 0.22), ALAB, 0.02)
