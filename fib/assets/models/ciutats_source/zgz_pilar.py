"""Zaragoza, riba monumental: basílica del Pilar, torre del Pilar i tram del Pont de Pedra.

La basílica va a 0,55 de la mida real: cos de 56 × 24 m i una torre a cada cantonada
(centres a x = ±32, y = ±8). Tot junt fa 72 m i cap en un districte de 88.
"""
from zgz_parts import *  # noqa: F401,F403
from zgz_parts import CORNICE, STRING

DIAMONDS = (BLUE, WHITET, GREENT, YELLOW)


def small_dome(x, y, z, r, cap, s=0.62):
    """Cúpula menor sobre tambor vuitavat amb quatre òculs."""
    turn([(r + 0.04, 0), (r + 0.04, 1.25), (r + 0.24, 1.36), (r + 0.24, 1.52), (r, 1.60)], ARAG, (x, y, z), (0, 0, pi / 8), 8, 25)
    for i in range(4):
        with group((x, y, z), (0, 0, tau * i / 4)):
            many("s", [(0, (r + 0.04) * cos(pi / 8) + 0.01, 0.80, 0.62, 0.05, 0.62)], ALAB)
            many("s", [(0, (r + 0.04) * cos(pi / 8) + 0.03, 0.80, 0.42, 0.05, 0.42)], DARK)
    prof = dome_prof(r, r * 0.98, 4)
    lozenge_dome(x, y, z + 1.58, prof, (cap, WHITET), 12)
    lantern(x, y, z + 1.50 + r * 0.98, s, cap=cap, lite=True)


@asset("ZGZ_Pilar", "Basílica del Pilar, cos i cúpules", "edifici", "zaragoza", budget=26000)
def pilar():
    """Cos de 56 × 24 m, cornisa a 13 m i llanterna major a 39 m; les torres `ZGZ_PilarTorre` van a (±32, ±8)."""
    X, Y, H, PX, PY = 28.0, 12.0, 13.0, 7.6, 1.5
    wins = [s * u for s in (-1, 1) for u in (10.3, 14.0, 23.2)]
    gates = (-18.6, 18.6)
    holes = [rect_hole(u, 3.2, 1.7, 3.0) for u in wins] + [rect_hole(g, 0, 2.4, 5.1) for g in gates]
    back = [rect_hole(-24.0 + 6.0 * i, 3.2, 1.7, 3.0) for i in range(9)]
    side = [rect_hole(0, 3.2, 1.7, 3.0)]
    shell(-X, X, -Y, Y, H, {"s": holes, "n": back, "e": side, "w": side}, t=0.7, mat=ARAG)
    box((2 * X - 1, 2 * Y - 1, 0.3), (0, 0, H - 0.2), ZINC, 0)
    for face, o, us in (("s", Y, wins), ("n", Y, [b[0] for b in back]), ("e", X, [0]), ("w", X, [0])):
        half = X if face in "sn" else Y
        for a, b in (((-half, -PX - 0.2), (PX + 0.2, half)) if face == "s" else ((-half, half),)):
            cuts = [a] + [e for g in gates if face == "s" and a < g < b for e in (g - 1.6, g + 1.6)] + [b]
            for c, d in zip(cuts[::2], cuts[1::2]):
                f(face, (c + d) / 2, o + 0.05, 0.60, d - c, 0.34, 1.20, ALAB, 0.0)
            moulding(face, a, b, o, 6.95, STRING, ALAB)
            f(face, (a + b) / 2, o + 0.06, 11.35, b - a, 0.34, 0.70, ALAB, 0.0)
            f(face, (a + b) / 2, o + 0.02, 11.95, b - a, 0.20, 0.55, ALAB, 0.0)
            moulding(face, a, b, o, 12.20, tuple((1.9 * p, 1.7 * q) for p, q in CORNICE), ALAB, face != "s")
        for u in us:
            pane(face, u, 4.7, 1.7, 3.0, o - 0.45)
            many(face, [(u + s * 1.0, o + 0.02, 4.75, 0.30, 0.22, 3.3) for s in (-1, 1)] + [(u, o + 0.05, 6.32, 2.5, 0.30, 0.24), (u, o - 0.12, 3.14, 2.3, 0.66, 0.16)], ALAB)
            add(flat(face, [(u - 1.3, 6.44), (u + 1.3, 6.44), (u, 6.98)], o - 0.02, o + 0.20, ALAB))
            if face == "n":
                continue
            # Òcul motllurat al cos de dalt
            c = [(u + 0.92 * cos(tau * i / 10), 9.15 + 0.92 * sin(tau * i / 10)) for i in range(10)]
            ribbon(face, c, o - 0.02, 0.30, 0.18, ALAB, True)
            disc(face, u, o + 0.03, 9.15, 0.85, GLASS, 10)
            many(face, [(u, o + 0.04, 9.15, 0.06, 0.06, 1.6), (u, o + 0.05, 9.15, 1.6, 0.05, 0.06)], GREEND)
    pil = [s * u for s in (-1, 1) for u in (8.5, 12.15, 15.65, 21.55, 24.9, 27.55)]
    for u in pil:
        giant("s", u, Y, 1.2, 11.0, 0.72)
    for i in range(10):
        giant("n", -27 + 6.0 * i, Y, 1.2, 11.0, 0.72)
    for face in "ew":
        for u in (-11.5, -4.0, 4.0, 11.5):
            giant(face, u, X, 1.2, 11.0, 0.72)
    # Portades laterals: porta d'arc entre columnes, frontó corb i placa
    for g in gates:
        arched("s", g, 3.9, 2.4, Y - 0.7, Y, ARAG)
        archivolt("s", g, 3.9, 2.4, Y, 0.34, 0.14, ALAB, n=10)
        big_door("s", g, Y - 0.45, 2.4, 3.65)
        anchor("door", (g, -Y, 0), 0, 2.4, 3.6)
        disc("s", g, Y - 0.42, 3.6, 1.2, GLASS, 8, 0.3)
        for s in (-1, 1):
            corinthian(g + s * 2.05, -Y - 0.48, 0.0, 6.0, 0.30, segs=8)
            f("s", g + s * 1.42, Y + 0.05, 1.95, 0.36, 0.24, 3.9, ALAB, 0.0)
        f("s", g, Y + 0.42, 6.26, 5.3, 0.90, 0.52, ALAB, 0.0)
        f("s", g, Y + 0.48, 6.58, 5.6, 1.10, 0.14, ALAB, 0.0)
        pediment("s", g, Y + 0.45, 6.70, 5.0, 1.35, ALAB, curved=True)
        f("s", g, Y + 0.10, 6.9, 5.0, 0.8, 0.5, ALAB, 0.0)
        crest("s", g, Y, 9.35, 1.05)
        for s in (-1, 1):
            solid((0.7, 0.8, 6.2), (g + s * 2.05, -Y - 0.45, 3.1))
    # Pavelló central: sis columnes gegants, porta major, àtic i frontó
    o = Y + PY
    add(wall("s", -PX, PX, 0, H, Y - 0.2, o, ARAG, [rect_hole(0, 0, 3.4, 6.6)], None, 0.0))
    arched("s", 0, 4.9, 3.4, Y - 0.2, o, ARAG)
    archivolt("s", 0, 4.9, 3.4, o, 0.42, 0.16, ALAB, n=12)
    big_door("s", 0, o - 0.7, 3.4, 4.5, rows=4)
    anchor("door", (0, -o, 0.32), 0, 3.4, 4.2)
    disc("s", 0, o - 0.70, 4.5, 1.7, GLASS, 10, 0.4)
    many("s", [(0.6 * i, o - 0.67, 5.4, 0.07, 0.06, 2.2 - 0.5 * abs(i)) for i in (-2, -1, 0, 1, 2)], GREEND)
    for s in (-1, 1):
        f("s", s * 4.85, o + 0.05, 0.60, 5.5, 0.34, 1.20, ALAB, 0.0)
        for u in (2.55, 4.55, 6.95):
            corinthian(s * u, -o - 0.62, 0.0, 11.0, 0.50, segs=10)
            solid((1.4, 1.3, 11.0), (s * u, -o - 0.62, 5.5))
        f("s", s * 5.75, o + 0.02, 4.0, 1.30, 0.08, 2.9, COND, 0.0)
        many("s", [(s * 5.75 + q * 0.72, o + 0.08, 4.1, 0.20, 0.30, 3.1) for q in (-1, 1)] + [(s * 5.75, o + 0.10, 5.75, 1.8, 0.34, 0.22), (s * 5.75, o + 0.24, 2.45, 1.7, 0.62, 0.24)], ALAB)
        f("s", s * 5.75, o + 0.04, 8.4, 1.55, 0.10, 2.4, ALAB, 0.0)
        crest("s", s * 5.75, o + 0.08, 8.4, 0.85)
    f("s", 0, o + 0.42, 11.35, 2 * PX + 0.3, 1.35, 0.70, ALAB, 0.0)
    f("s", 0, o + 0.36, 11.95, 2 * PX + 0.1, 1.20, 0.55, ALAB, 0.0)
    moulding("s", -PX - 0.05, PX + 0.05, o + 0.95, 12.20, tuple((1.9 * p, 1.7 * q) for p, q in CORNICE), ALAB, True)
    f("s", 0, o + 0.20, 12.50, 2 * PX + 1.1, 2.2, 0.62, ALAB, 0.0)
    pediment("s", 0, o + 0.72, 12.95, 16.0, 3.0, ALAB)
    add(flat("s", [(-7.7, 12.8), (7.7, 12.8), (0, 15.8)], Y - 5.6, o + 0.62, ALAB))
    for s in (-1, 1):
        add(loft([[(s * a, y, b) for a, b in ((8.3, 12.78), (0.0, 16.08), (0.0, 15.80), (8.3, 12.5))] for y in (-o - 0.95, -Y + 5.6)], "Vessant", ZINC))
    emblem_cde("s", 0, o + 0.76, 13.95, 0.95, GOLD, 0.10)
    # Balustrada amb sants i gerros
    ps = []
    for a, b in ((-X, -8.6), (8.6, X)):
        ps += balusters("s", a, b, Y + 0.1, H + 0.02, step=0.62, posts=3.3)
    for face in "ew":
        many(face, [(0, X - 0.05, H + 0.47, 2 * Y - 0.1, 0.24, 0.92), (0, X - 0.05, H + 0.95, 2 * Y - 0.1, 0.36, 0.13)], ALAB, back=True)
    f("n", 0, Y - 0.02, H + 0.47, 2 * X, 0.24, 0.92, ALAB, 0.0)
    saint = robed((ps[1], -Y, H + 0.94), 0, 1.05, ALAB, 150, False)
    for i, u in enumerate(ps[2:], 2):
        if i % 4 == 3:
            clone(saint, (u, -Y, H + 0.94), 0.15 * (i % 3 - 1), 1.05)
        else:
            urn(u, -Y, H + 0.94, 1.1)
    for s in (-1, 1):
        clone(saint, (s * 5.75, -o - 0.28, 2.56), 0, 1.35)
        clone(saint, (s * 8.35, -o - 0.35, 12.85), -0.2 * s, 1.0)
    clone(saint, (0, -o - 0.4, 16.0), 0, 1.15)
    # Relleu del timpà: dues figures i dos escuts a banda i banda de la roda
    for s in (-1, 1):
        clone(saint, (s * 1.95, -o - 0.70, 13.0), 0.3 * s, 0.88)
        crest("s", s * 4.0, o + 0.60, 13.62, 0.62)
    # Naus: vessants sobre les laterals i nau major amb lluernes
    for s in (-1, 1):
        a, b = (-X + 0.6, X - 0.6) if s < 0 else (X - 0.6, -X + 0.6)
        pan_roof((a, s * 11.2, 13.15), (b, s * 11.2, 13.15), (a, s * 5.9, 14.9), (b, s * 5.9, 14.9), 1.6, 1, 0)
        pan_roof((a, s * 6.35, 17.2), (b, s * 6.35, 17.2), (a, 0, 19.0), (b, 0, 19.0), 1.6, 1, 0)
    shell(-X + 1.0, X - 1.0, -5.9, 5.9, 17.2, t=0.4, z0=12.9, mat=ARAG)
    for face, m in (("s", 5.9), ("n", 5.9)):
        f(face, 0, m + 0.08, 17.05, 2 * X - 1.8, 0.24, 0.30, ALAB, 0.0)
        for i in range(12 if face == "s" else 6):
            u = -23.1 + (4.2 if face == "s" else 9.24) * i
            if abs(u) > 6:
                many(face, [(u, m + 0.03, 16.0, 1.7, 0.10, 1.2)], ALAB)
                many(face, [(u, m + 0.05, 16.0, 1.3, 0.12, 0.8)], GLASS)
    for face in "ew":
        add(flat(face, [(-5.9, 17.1), (5.9, 17.1), (0, 18.85)], X - 1.4, X - 1.0, ARAG))
    # Cúpula major: basament, tambor amb vuit finestrals entre pilastres, closca de rombes i llanterna
    R = 4.9
    add(prism_xy(octagon_(6.2), 14.2, 18.6, ARAG))
    sweep(octagon_(6.2), 18.5, closed_profile(((0.05, 0), (0.22, 0.12), (0.30, 0.30), (0.0, 0.42))), ALAB)
    turn([(R + 0.45, 18.6), (R + 0.45, 19.3), (R + 0.1, 19.4), (R + 0.1, 23.4)], ARAG, segs=32, angle=30)
    turn([(R + 0.12, 23.25), (R + 0.50, 23.38), (R + 0.50, 23.88), (R + 0.80, 24.08), (R + 0.80, 24.36), (R + 0.12, 24.62)], ALAB, segs=32, angle=30)
    for i in range(8):
        with group((0, 0, 0), (0, 0, tau * i / 8)):
            q = R + 0.08
            add(flat("s", [(-0.75, 19.9), (0.75, 19.9), (0.75, 21.7)] + [(0.75 * cos(pi * j / 6), 21.7 + 0.75 * sin(pi * j / 6)) for j in range(1, 6)] + [(-0.75, 21.7)], q - 0.15, q + 0.02, GLASS))
            archivolt("s", 0, 21.7, 1.5, q - 0.02, 0.22, 0.14, ALAB, n=6, imposts=False, key=False)
            many("s", [(k * 0.88, q, 20.8, 0.24, 0.26, 1.9) for k in (-1, 1)] + [(0, q + 0.06, 19.75, 2.2, 0.36, 0.24), (0, q + 0.03, 21.0, 0.07, 0.06, 2.5)], ALAB)
        with group((0, 0, 0), (0, 0, tau * (i + 0.5) / 8)):
            many("s", [(k * 0.42, R + 0.18, 21.3, 0.42, 0.42, 3.9) for k in (-1, 1)] + [(0, R + 0.2, 24.75, 0.9, 0.55, 0.5)], ALAB)
    prof = dome_prof(R + 0.05, 6.6, 9, 0.03, 0.17)
    lozenge_dome(0, 0, 24.58, prof, DIAMONDS, 32)
    ribs(0, 0, 24.58, prof, 8, 0.30, ALAB, pi / 8)
    lantern(0, 0, 31.05, 2.05, cap=BLUE)
    # Dues cúpules mitjanes i vuit de petites
    for s in (-1, 1):
        x, r = s * 15.5, 3.0
        add(prism_xy([(x + a, b) for a, b in octagon_(3.6)], 14.2, 19.0, ARAG))
        turn([(r + 0.3, 18.9), (r + 0.3, 19.3), (r + 0.05, 19.4), (r + 0.05, 21.1)], ARAG, (x, 0, 0), segs=24, angle=30)
        turn([(r + 0.07, 21.0), (r + 0.44, 21.13), (r + 0.44, 21.47), (r, 21.58)], ALAB, (x, 0, 0), segs=24, angle=30)
        for i in range(8):
            with group((x, 0, 0), (0, 0, tau * i / 8)):
                many("s", [(0, r + 0.03, 20.2, 0.95, 0.16, 1.3)], ALAB)
                many("s", [(0, r + 0.05, 20.2, 0.62, 0.18, 0.95)], GLASS)
        prof = dome_prof(r, 3.3, 6, 0.0, 0.16)
        lozenge_dome(x, 0, 21.52, prof, (GREENT, WHITET, BLUE, YELLOW), 24)
        lantern(x, 0, 24.75, 1.25, cap=GREENT, lite=True)
        for k in (-1, 1):
            small_dome(s * 9.6, k * 8.6, 13.7, 1.55, GREENT if k < 0 else BLUE)
            small_dome(s * 22.4, k * 8.6, 13.7, 1.55, BLUE if k < 0 else GREENT)
    # Ús de la CdE: escalinata, estendards, placa i focus al ràfec
    for i, (w, d) in enumerate(((17.0, 3.0), (16.2, 2.55))):
        f("s", 0, o + d / 2 - 0.2, 0.08 + 0.16 * i, w, d + 0.4, 0.16, ALAB, 0.0)
    solid((17.0, 3.2, 0.16), (0, -o - 1.4, 0.08))
    solid((16.2, 2.7, 0.16), (0, -o - 1.2, 0.24))
    for s in (-1, 1):
        sheet(lambda a, b, u=s * 3.55: place("s", u + (a - 0.5) * 1.0, o + 0.16 + 0.05 * b * sin(a * 9 + s), 10.3 - 5.6 * b), 5, 6, 0.02, BANNER)
        f("s", s * 3.55, o + 0.14, 10.32, 1.25, 0.30, 0.09, GREEND, 0.0)
        many("s", [(s * 3.55, o + 0.20, z, 0.84, 0.10, 0.10) for z in (9.6, 9.35, 5.3)], WHITE)
    inventory_plate("s", 10.3, Y + 0.21, 0.75, "CE-0001", 0.12)
    solid((2 * PX, PY, H), (0, -Y - PY / 2, H / 2))
    solid((2 * X - 2, 11.8, 5.0), (0, 0, 15.4))
    solid((10, 10, 7), (0, 0, 21.5))
    for g in gates:
        anchor("light", (g, -Y - 1.4, 5.4))
    anchor("light", (0, -o - 2.2, 6.0))
    anchor("npc", (3.3, -o - 1.6, 0.32), 0)


@asset("ZGZ_PilarTorre", "Torre del Pilar", "edifici", "zaragoza", budget=20000)
def pilar_torre():
    """Torre de 8 × 8 m de base i 52 m: fust de totxo, cos de campanes, vuitavat i capitell bulbós. Quatre fan la basílica."""
    R, H1 = 3.85, 23.0
    door = rect_hole(0, 0, 1.2, 2.5)
    shell(-R, R, -R, R, H1, {"s": [door] + [rect_hole(0, z, 0.9, 1.9) for z in (7.0, 14.6)], **{k: [rect_hole(0, z, 0.9, 1.9) for z in (7.0, 14.6)] for k in "new"}}, t=0.7, mat=ARAG)
    for face in "snew":
        k = 2 * R + 0.34 if face in "sn" else 2 * R - 0.02
        if face == "s":
            for s in (-1, 1):
                f(face, s * (0.8 + (k / 2 - 0.8) / 2), R + 0.06, 0.9, k / 2 - 0.8, 0.30, 1.8, ALAB, 0.0)
        else:
            f(face, 0, R + 0.06, 0.9, k, 0.30, 1.8, ALAB, 0.0)
        # Tres cossos llisos amb plafó enfonsat entre pilastres de cantonada
        many(face, [(s * (R - (0.46 if i % 2 else 0.34) + (0.13 if face in "sn" else 0.0)), R + 0.05, 2.18 + 0.72 * i, (0.92 if i % 2 else 0.68) + (0.26 if face in "sn" else 0), 0.20, 0.68) for s in (-1, 1) for i in range(29)], ALAB)
        for z0, z1 in ((2.4, 9.7), (10.6, 17.4), (18.3, 22.2)):
            ribbon(face, [(-2.35, z0), (2.35, z0), (2.35, z1), (-2.35, z1)], R - 0.02, 0.24, 0.14, ARAG, True)
        for z in (10.15, 17.85):
            moulding(face, -R - 0.12, R + 0.12, R + 0.12, z - 0.18, tuple((1.6 * p, 1.6 * q) for p, q in STRING), ALAB, True)
        for z in (7.0, 14.6):
            window(P, face, 0, z + 0.95, 0.9, 1.9, R - 0.4, GLASS, GREEND, 1, 3, ALAB)
            many(face, [(s * 0.6, R + 0.02, z + 0.95, 0.26, 0.18, 2.1) for s in (-1, 1)] + [(0, R + 0.05, z + 2.1, 1.9, 0.26, 0.26)], ALAB)
        c = [(1.0 * cos(tau * i / 14), 20.2 + 1.0 * sin(tau * i / 14)) for i in range(14)]
        ribbon(face, c, R - 0.02, 0.26, 0.20, ALAB, True)
        add(flat(face, [(a * 0.92, 20.2 + (b - 20.2) * 0.92) for a, b in c], R - 0.02, R + 0.05, WHITE if face in "se" else GLASS))
        if face in "se":
            for i in range(12):
                a = tau * i / 12
                add(bar3(place(face, 0.70 * cos(a), R + 0.055, 20.2 + 0.70 * sin(a)), place(face, 0.86 * cos(a), R + 0.055, 20.2 + 0.86 * sin(a)), 0.06, 0.03, GREEND, 0.0))
            for a, q in ((2.2, 0.48), (0.7, 0.70)):
                add(bar3(place(face, 0, R + 0.07, 20.2), place(face, q * cos(a), R + 0.07, 20.2 + q * sin(a)), 0.07, 0.03, GREEND, 0.0))
    cornice(-R, R, -R, R, 22.4, profile=tuple((2.2 * p, 1.9 * q) for p, q in CORNICE), mat=ALAB)
    box((2 * R + 0.9, 2 * R + 0.9, 0.25), (0, 0, 23.05), ALAB, 0)
    doorway("s", 0, R, 1.2, 2.5, depth=0.4, mat=GREEN, style="xapa", surround=ALAB)
    # Cos de campanes: arc alt a cada cara entre columnes aparellades
    B, z0, z1 = 3.15, 23.15, 32.0
    hole = [rect_hole(0, 24.6, 2.1, 5.35)]
    shell(-B, B, -B, B, z1, {k: hole for k in "snew"}, t=0.6, z0=z0, mat=ARAG, collide=False)
    for face in "snew":
        arched(face, 0, 28.9, 2.1, B - 0.6, B, ARAG)
        archivolt(face, 0, 28.9, 2.1, B, 0.28, 0.14, ALAB, n=10)
        many(face, [(s * 1.22, B + 0.02, 26.7, 0.30, 0.20, 4.4) for s in (-1, 1)], ALAB)
        f(face, 0, B + 0.10, 23.55, 2 * B + (0.5 if face in "sn" else 0.1), 0.4, 0.8, ALAB, 0.0)
        balusters(face, -1.05, 1.05, B - 0.1, 24.55, step=0.3, posts=2.1)
        for s in (-1, 1):
            x, y, _ = place(face, s * 2.35, B + 0.30, 0)
            corinthian(x, y, 23.95, 30.9, 0.27, segs=10)
            f(face, s * 2.35, B + 0.25, 23.6, 0.85, 0.75, 0.75, ALAB, 0.0)
        f(face, 0, B + 0.22, 31.15, 2 * B + (1.1 if face in "sn" else 0.3), 0.7, 0.5, ALAB, 0.0)
    cornice(-B - 0.5, B + 0.5, -B - 0.5, B + 0.5, 31.4, profile=tuple((1.7 * p, 1.7 * q) for p, q in CORNICE), mat=ALAB)
    box((2 * B + 1.9, 2 * B + 1.9, 0.25), (0, 0, 32.0), ALAB, 0)
    # Dues campanes i la biga
    box((0.26, 5.3, 0.30), (0, 0, 29.2), TIMBER, 0)
    for y in (-2.45, 2.45):
        box((5.6, 0.24, 0.30), (0, y, 28.92), TIMBER, 0)
    for y in (-0.95, 0.95):
        turn([(0.62, 0), (0.60, 0.10), (0.44, 0.40), (0.36, 0.85), (0.26, 1.05), (0, 1.12)], "MAT_KcBrassPolished", (0, y, 27.8), segs=14, angle=50)
        cyl(0.05, 0.4, (0, y, 29.0), IRON, segs=6)
    # Terrassa amb balustrada, gerros i megafonia de la CdE
    for face in "snew":
        balusters(face, -B - 0.55, B + 0.55, B + 0.75, 32.1, step=0.45, posts=3.7)
    for x in (-3.8, 3.8):
        for y in (-3.8, 3.8):
            urn(x, y, 33.0, 1.5)
    for i in range(4):
        horn_speaker((3.45 * cos(pi / 2 * i), 3.45 * sin(pi / 2 * i), 33.6), pi / 2 * i + pi / 2, 1.5)
        box((0.10, 0.10, 1.9), (3.45 * cos(pi / 2 * i), 3.45 * sin(pi / 2 * i), 32.9), GREEND, 0)
    # Cos vuitavat amb finestrals i contraforts en voluta
    r = 2.35
    add(prism_xy(octagon_(r + 0.35), 32.0, 33.3, ALAB))
    add(prism_xy(octagon_(r), 33.2, 38.0, ARAG))
    sweep(octagon_(r), 37.5, closed_profile(tuple((1.7 * p, 1.7 * q) for p, q in CORNICE)), ALAB)
    for i in range(8):
        with group((0, 0, 0), (0, 0, tau * i / 8)):
            add(flat("s", [(-0.42, 34.0), (0.42, 34.0), (0.42, 36.2)] + [(0.42 * cos(pi * j / 5), 36.2 + 0.42 * sin(pi * j / 5)) for j in range(1, 5)] + [(-0.42, 36.2)], r - 0.1, r + 0.03, DARK))
            archivolt("s", 0, 36.2, 0.84, r, 0.18, 0.12, ALAB, n=6, imposts=False)
            many("s", [(s * 0.52, r + 0.03, 35.1, 0.18, 0.16, 2.2) for s in (-1, 1)] + [(0, r + 0.05, 33.9, 1.3, 0.24, 0.18)], ALAB)
        with group((0, 0, 0), (0, 0, tau * (i + 0.5) / 8)):
            many("s", [(0, r + 0.22, 35.4, 0.46, 0.42, 4.3)], ALAB)
            urn(0, -r - 0.45, 38.45, 0.75)
    # Capitell: faldó, bulb gros, llanterna, bulb petit i agulla
    add(prism_xy(octagon_(r + 0.35), 37.95, 38.6, SLATE))
    bulb = [(2.45, 0.0), (2.0, 0.45), (1.72, 0.85), (1.95, 1.35), (2.25, 1.95), (2.30, 2.55), (2.05, 3.2), (1.55, 3.85), (1.05, 4.35), (0.80, 4.8), (0.80, 5.05)]
    turn(bulb, SLATE, (0, 0, 38.5), (0, 0, pi / 8), 16, 40)
    ribs(0, 0, 38.5, bulb, 8, 0.16, "MAT_KcLeadSheet", pi / 8)
    for i in range(4):                                             # lucarnes
        with group((0, 0, 0), (0, 0, tau * i / 4)):
            f("s", 0, 2.12, 40.75, 0.62, 0.55, 0.80, "MAT_KcLeadSheet", 0.0)
            f("s", 0, 2.40, 40.72, 0.36, 0.04, 0.52, DARK, 0.0)
            add(flat("s", [(-0.42, 41.12), (0.42, 41.12), (0, 41.5)], 1.7, 2.46, "MAT_KcLeadSheet"))
    turn([(1.0, 43.5), (1.0, 43.7), (0.72, 43.8), (0.72, 45.5), (0.95, 45.6), (0.95, 45.8), (0.6, 45.95)], ALAB, (0, 0, 0), (0, 0, pi / 8), 8, 25)
    for i in range(8):
        with group((0, 0, 0), (0, 0, tau * i / 8)):
            f("s", 0, 0.72 * cos(pi / 8), 44.65, 0.30, 0.04, 1.3, DARK, 0.0)
    turn([(0.92, 45.8), (0.70, 46.05), (0.60, 46.25), (0.82, 46.75), (0.76, 47.2), (0.45, 47.7), (0.20, 48.2), (0.10, 49.4), (0, 49.4)], SLATE, (0, 0, 0), (0, 0, pi / 8), 16, 40)
    turn([(0, 0), (0.08, 0), (0.30, 0.22), (0.30, 0.42), (0.08, 0.64), (0, 0.64)], GOLD, (0, 0, 49.3), segs=12, angle=60)
    box((0.09, 0.09, 1.9), (0, 0, 50.8), IRON, 0)
    box((0.95, 0.08, 0.09), (0, 0, 51.2), IRON, 0)
    # Conducte i número
    pipe([(R + 0.30, 2.1, 0.0), (R + 0.30, 2.1, 22.4)], 0.07, WATER, 0, 8, 1)
    for i in range(7):
        f("e", 2.1, R + 0.22, 2.4 + 3.0 * i, 0.24, 0.20, 0.08, GREEND, 0.0)
    words("s", -2.45, R + 0.21, 0.95, "T1", 0.55, GREEND, 0.03)
    bulkhead("s", 0, R + 0.0, 3.05, 0.5)
    solid((2 * B, 2 * B, 9.0), (0, 0, 27.5))
    solid((4.8, 4.8, 14), (0, 0, 39.0))


@asset("ZGZ_PontPedra", "Pont de Pedra, tram", "infra", "zaragoza", budget=18000)
def pont_pedra():
    """Tram de 16 m amb un arc apuntat d'11 m i mitja pila a cada cap; tauler transitable a z = 5,00. S'enrajola en X."""
    W, D, Z = 8.0, 4.0, 5.0
    span, spring = 11.0, 0.9
    curve = [(u, spring + z) for u, z in low_arc(span, 3.15, 0.35, 18)]
    for s in (-1, 1):
        box((2.5, 2 * D, Z - 0.3), (s * 6.75, 0, (Z - 0.3) / 2), COURSE, 0.0)
        solid((2.5, 2 * D, Z), (s * 6.75, 0, Z / 2))
        solid((2.4, 2 * D, 2.0), (s * 4.35, 0, Z - 1.0))
    solid((6.4, 2 * D, 0.62), (0, 0, Z - 0.31))
    spandrel("s", [(u, z) for u, z in curve], Z - 0.3, -D, D, COURSE)
    # Dovelles a les dues cares i carreus damunt de l'arc
    n = 23
    dense = low_arc(span, 3.15, 0.35, n)
    outer = low_arc(span + 1.3, 3.15 + 0.62, 0.38, n)
    for face in "sn":
        for i in range(n):
            a, b, c, d = dense[i], dense[i + 1], outer[i + 1], outer[i]
            k = 0.06 + 0.025 * (i % 2) + (0.07 if i == n // 2 else 0)
            m = [(a, 0.012), (b, -0.012), (c, -0.012), (d, 0.012)]
            add(flat(face, [(p[0] - q, spring + p[1] + (0.004 if j < 2 else 0)) for j, (p, q) in enumerate(m)], D - 0.05, D + k, ALAB, "Dovella"))

        def free(u, z):
            return abs(u) < 6.25 and z < spring + 3.95 * max(0.0, 1 - (u / 6.25) ** 2) ** 0.62 + 0.42
        ashlar(flat_fn(face, D), -W, W, 0.0, 4.5, STONES, 1.0, 0.45, 5 + (face == "n"), skip=free, out=(0.0, 0.05))
        # Imposta correguda i ampit de lloses
        f(face, 0, D + 0.06, Z - 0.36, 2 * W, 0.44, 0.28, ALAB, 0.0)
        for a, b in ((-5.65, 5.65),):
            f(face, (a + b) / 2, D - 0.02, Z + 0.34, b - a, 0.38, 1.2, COURSE, 0.0)
            f(face, (a + b) / 2, D - 0.02, Z + 0.98, b - a + 0.1, 0.54, 0.16, ALAB, 0.0)
        solid((11.3, 0.40, 1.1), place(face, 0, D - 0.02, Z + 0.55))
        for i in (-1, 0, 1):
            f(face, 3.6 * i, D + 0.20, Z - 0.07, 0.30, 0.34, 0.22, ALAB, 0.0)
            f(face, 3.6 * i, D + 0.28, Z - 0.06, 0.14, 0.26, 0.12, DARK, 0.0)
    # Mitja pila a cada cap: tallamar en punta, caputxó i torreta que fa de mirador
    for s in (-1, 1):
        for face in "sn":
            def half(depth, wide, z, g=0.0):
                return [place(face, s * 8.0, D - 0.1, z), place(face, s * 8.0, D + depth, z), place(face, s * (8.0 - wide * 0.55), D + depth * 0.55, z), place(face, s * (8.0 - wide), D - 0.1, z)]
            add(loft([half(2.9, 2.65, 0.0), half(2.9, 2.65, 0.7), half(2.65, 2.45, 0.78), half(2.65, 2.45, 2.75), half(2.85, 2.6, 2.85), half(2.85, 2.6, 3.05), half(1.35, 2.1, 4.0)], "Tallamar", ALAB))
            path = [Vector((8.0 - 2.45, D - 0.1)), Vector((8.0 - 2.45 * 0.55, D + 2.65 * 0.55)), Vector((8.0, D + 2.65))]
            legs = [(b - a).length for a, b in zip(path, path[1:])]

            def skin(t, z, d, s=s, face=face):
                k = 0 if t < legs[0] else 1
                a, b = path[k], path[k + 1]
                e = (b - a).normalized()
                p = a + e * (t - (legs[0] if k else 0)) + Vector((-e.y, e.x)) * d
                return place(face, s * min(p.x, 8.0), p.y, z)
            for t0, t1 in ((0.12, legs[0]), (legs[0] + 0.001, sum(legs))):
                ashlar(skin, t0, t1, 0.80, 2.73, STONES, 0.95, 0.48, 9, out=(0.02, 0.06), depth=0.02)
            r = 1.75
            ks = [pi * i / 10 for i in range(6)]
            arc = [(s * (8.0 - r * sin(a)), D - 0.1 + r * cos(a)) for a in ks]

            def tower(z, g):
                return [place(face, s * 8.0, D - 0.4, z)] + [place(face, u if i == 0 else u + s * -g * sin(ks[i]), o + g * cos(ks[i]), z) for i, (u, o) in enumerate(arc)] + [place(face, s * (8.0 - r - g), D - 0.4, z)]
            obj = add(loft([tower(3.0, 0.0), tower(4.45, 0.0), tower(4.55, 0.16), tower(4.80, 0.16), tower(4.95, 0.0)], "Mirador", ALAB))
            L._shade(obj, 30.0)
            # Ampit corb del mirador
            for z0, z1, g0, g1, m in ((4.9, 5.92, 0.0, -0.36, COURSE), (5.90, 6.06, 0.08, -0.44, ALAB)):
                rings = [[place(face, s * (8.0 - (r + g) * sin(a)), D - 0.1 + (r + g) * cos(a), z) for g, z in ((g0, z0), (g0, z1), (g1, z1), (g1, z0))] for a in ks]
                rings.append([place(face, s * (8.0 - (r + g)), D - 0.24, z) for g, z in ((g0, z0), (g0, z1), (g1, z1), (g1, z0))])
                L._shade(add(loft(rings, "Ampit", m)), 30.0)
            f(face, s * 5.95, D - 0.02, Z + 0.45, 0.72, 0.46, 1.12, ALAB, 0.0)
            f(face, s * 5.95, D - 0.02, Z + 1.06, 0.86, 0.60, 0.14, ALAB, 0.0)
            solid((1.4, 0.36, 1.05), place(face, s * 7.3, D + 1.47, Z + 0.5))
            solid((0.36, 1.45, 1.05), place(face, s * 6.42, D + 0.75, Z + 0.5))
            solid((1.75, 1.7, 1.4), place(face, s * 7.12, D + 0.80, Z - 0.70))
            solid((2.2, 2.0, 3.2), place(face, s * 6.9, D + 1.0, 1.6))
            f(face, s * 7.42, D + 1.0, Z + 0.22, 1.15, 0.42, 0.44, ALAB, 0.0)
            # Fanal de fosa sobre el dau de l'ampit
            x, y, _ = place(face, s * 5.95, D - 0.02, 0)
            turn([(0, 0), (0.20, 0), (0.20, 0.10), (0.10, 0.18), (0.085, 0.75), (0.13, 0.82), (0.055, 0.92), (0.045, 2.35), (0.10, 2.42), (0, 2.42)], "MAT_KcIronGreen", (x, y, Z + 1.12), segs=10)
            turn([(0, 0), (0.11, 0), (0.19, 0.42), (0, 0.42)], LAMP, (x, y, Z + 3.54), segs=6, angle=20)
            turn([(0.24, 0.42), (0.20, 0.48), (0.07, 0.66), (0.03, 0.80), (0, 0.80)], "MAT_KcIronGreen", (x, y, Z + 3.54), segs=6, angle=20)
            anchor("light", (x, y, Z + 3.7))
    # Tauler: calçada empedrada amb roderes de llosa, canals i voreres
    box((2 * W, 5.0, 0.32), (0, 0, Z - 0.17), "MAT_KcCobble", 0.0)
    many_top([(x, s * 0.85, 1.0 - 0.02, 0.56) for x in [-7.5 + i for i in range(16)] for s in (-1, 1)], Z - 0.03, 0.045, ALAB)
    for s in (-1, 1):
        box((2 * W, 0.22, 0.34), (0, s * 2.58, Z - 0.13), ALAB, 0.0)
        many_top([(-7.2 + 1.6 * i, s * 3.24, 1.57, 1.10) for i in range(10)], Z - 0.05, 0.09, ALAB)
        box((2 * W, 1.6, 0.25), (0, s * 3.24, Z - 0.17), COURSE, 0.0)
    solid((2 * W, 1.45, 0.06), (0, 3.2, Z + 0.02))
    solid((2 * W, 1.45, 0.06), (0, -3.2, Z + 0.02))
    # Reparació de la CdE: plafó de formigó amb data, canonada d'aigua i placa
    f("s", -4.45, D + 0.05, 3.75, 1.35, 0.14, 0.86, PATCH, 0.0)
    words("s", -4.45, D + 0.125, 3.62, "R-118", 0.26, GREEND, 0.012)
    pipe([(-W, D + 0.42, 4.34), (W, D + 0.42, 4.34)], 0.13, WATER, 0, 12, 1)
    for x in (-4.0, 0.0, 4.0):
        f("n", x, D + 0.24, 4.18, 0.10, 0.48, 0.10, GREEND, 0.0)
        flange((x + 0.5, D + 0.42, 4.34), "x", 0.13, 0.06, GREEND, 6, 0.05)
    inventory_plate("s", 0.0, D + 0.15, 4.62, "CE-0050", 0.10)
