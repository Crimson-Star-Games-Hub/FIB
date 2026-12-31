"""Zaragoza, ciutat: casa de ràfec, bloc restaurat, porxos i mercat de ferro. La riba i El Foro, on viuen els Ciudadanos."""
from zgz_parts2 import *  # noqa: F401,F403


def mini_arch(face, u, z0, w, h, o, t=0.34, mat=ARAG):
    """Arquet de la galeria: carcanyols sobre el forat, buit fosc i ampit; el forat ja és fet a la paret."""
    rise = w / 2 - 0.01
    spandrel(face, [(u + a, z0 + h - rise - 0.06 + b) for a, b in low_arc(w - 0.01, rise, 0.0, 6)], z0 + h + 0.01, o - t + 0.01, o - 0.004, mat)


@asset("ZGZ_CasaAlero", "Casa de totxo amb ràfec aragonès", "edifici", "zaragoza", budget=19000)
def casa_alero():
    """Casa palau de 12 × 9 m i 14 d'alt: portal de dovelles, balcons, galeria d'arquets i ràfec de fusta de metre i mig."""
    X, Y, H = 6.0, 4.5, 11.6
    gal = {"s": [-5.2 + 0.945 * i for i in range(12)], "e": [-3.72 + 0.93 * i for i in range(9)]}
    gal["n"], gal["w"] = gal["s"], gal["e"]
    noble = [rect_hole(u, 4.35, 1.15, 2.55) for u in (-4.0, 0.0, 4.0)]
    ground = [rect_hole(0, 0, 2.6, 3.4), rect_hole(-4.0, 1.25, 1.1, 1.5), rect_hole(4.0, 1.25, 1.1, 1.5)]
    side = [rect_hole(u, 4.75, 1.0, 1.9) for u in (-2.6, 0.0, 2.6)]
    back = [rect_hole(u, 4.75, 1.0, 1.9) for u in (-4.0, 0.0, 4.0)] + [rect_hole(2.6, 0, 1.0, 2.15), rect_hole(-2.6, 1.3, 1.6, 1.2)]
    holes = {"s": ground + noble, "n": back, "e": side + [rect_hole(-2.6, 1.5, 0.9, 1.1), rect_hole(2.6, 1.5, 0.9, 1.1)], "w": side + [rect_hole(0, 1.5, 0.9, 1.1)]}
    for k in holes:
        holes[k] = holes[k] + [rect_hole(u, 9.0, 0.66, 1.55) for u in gal[k]]
    shell(-X, X, -Y, Y, H, holes, t=0.45, mat=ARAG)
    for face in "snew":
        o, wd = (Y, X) if face in "sn" else (X, Y)
        # Sòcol de pedra, impostes de totxo a cantell i galeria
        gaps = {"s": (-1.95, 1.95), "n": (2.05, 3.15)}.get(face)
        ext = 0.07 if face in "sn" else 0.0
        for a, b in (((-wd - ext, gaps[0]), (gaps[1], wd + ext)) if gaps else ((-wd - ext, wd + ext),)):
            f(face, (a + b) / 2, o, 0.55, b - a, 0.14, 1.10, COURSE, 0.0)
            f(face, (a + b) / 2, o + 0.01, 1.13, b - a, 0.18, 0.09, ALAB, 0.0)
        for z, h, g in ((3.85, 0.10, 0.10), (3.98, 0.08, 0.16), (8.42, 0.10, 0.10), (8.55, 0.10, 0.17)):
            f(face, 0, o + g / 2 - 0.02, z, 2 * wd + (2 * g if face in "sn" else 0), g + 0.04, h, ARAG, 0.0)
        if face in "sw":
            many(face, [(-wd + 0.30 * (i + 0.5), o + 0.04, 8.31, 0.15, 0.10, 0.12) for i in range(round(2 * wd / 0.30))], ARAG)
        many(face, [(u, o - 0.36, 9.78, 0.66, 0.04, 1.55) for u in gal[face]], DARK)
        for i, u in enumerate(gal[face]):
            mini_arch(face, u, 9.0, 0.66, 1.55, o)
            if (i * 7 + ord(face)) % 5 < 2:                             # alguns arquets tenen porticó o vidre: s'hi viu
                many(face, [(u, o - 0.27, 9.55, 0.62, 0.04, 1.05)], GREEN if i % 2 else GLASS)
        many(face, [(u, o + 0.03, 8.93, 0.80, 0.18, 0.09) for u in gal[face]], ALAB)
        mids = [(p + q) / 2 for p, q in zip(gal[face], gal[face][1:])]
        many(face, [(u, o + 0.035, 9.62, 0.13, 0.12, 1.26) for u in mids] + [(u, o + 0.04, 10.26, 0.24, 0.14, 0.09) for u in mids], ARAG)
        f(face, 0, o + 0.03, 10.86, 2 * wd + (0.12 if face in "sn" else 0), 0.10, 0.12, ARAG, 0.0)
        # Ràfec: dues filades de cans tallats, taulell i tabica
        L1, n = 2 * wd, round(2 * wd / (0.66 if face in "sw" else 0.92))
        for i in range(n + 1):
            u = -wd + L1 * i / n
            if abs(u) > wd - 0.02 and face in "ew":
                continue
            add(loft([[place(face, u + d, a, b) for a, b in ((o - 0.1, 11.12), (o + 0.30, 11.12), (o + 0.42, 11.20), (o + 0.62, 11.22), (o + 0.72, 11.32), (o + 0.72, 11.40), (o - 0.1, 11.40))] for d in (-0.075, 0.075)], "Can", TIMBER))
            add(loft([[place(face, u + d, a, b) for a, b in ((o - 0.1, 11.48), (o + 0.88, 11.48), (o + 1.02, 11.56), (o + 1.28, 11.58), (o + 1.42, 11.68), (o + 1.42, 11.76), (o - 0.1, 11.76))] for d in (-0.065, 0.065)], "Can", TIMBER))
        for a, z, h in ((0.66, 11.44, 0.09), (1.40, 11.80, 0.08)):
            f(face, 0, o + a / 2 - 0.02, z, 2 * wd + (2 * a if face in "sn" else 0), a + 0.06, h, OAK, 0.0)
        many(face, [(-wd + L1 * (i + 0.5) / n, o + 0.10, 11.27, L1 / n - 0.17, 0.05, 0.24) for i in range(n)], OAK)
        f(face, 0, o + 1.44, 11.80, 2 * wd + (3.0 if face in "sn" else 2.8), 0.07, 0.17, TIMBER, 0.0)
    # Coberta a quatre vessants
    E, R, zr = 1.56, 2.2, 13.75
    ex, ey, ze = X + E, Y + E, 11.92
    pan_roof((-ex, -ey, ze), (ex, -ey, ze), (-R, 0, zr), (R, 0, zr), 0.46, 2)
    pan_roof((ex, ey, ze), (-ex, ey, ze), (R, 0, zr), (-R, 0, zr), 0.46, 2)
    pan_roof((ex, -ey, ze), (ex, ey, ze), (R, 0, zr), (R, 0, zr), 0.46, 2)
    pan_roof((-ex, ey, ze), (-ex, -ey, ze), (-R, 0, zr), (-R, 0, zr), 0.46, 2)
    for a, b in (((-R, 0, zr), (R, 0, zr)), ((R, 0, zr), (ex, ey, ze)), ((R, 0, zr), (ex, -ey, ze)), ((-R, 0, zr), (-ex, ey, ze)), ((-R, 0, zr), (-ex, -ey, ze))):
        add(bar3(Vector(a) + Vector((0, 0, 0.10)), Vector(b) + Vector((0, 0, 0.12)), 0.26, 0.13, TILEROOF, 0.0))
    solid((2 * ex - 1.6, 2 * ey - 1.6, 1.2), (0, 0, 12.3))
    box((1.0, 0.62, 2.0), (3.0, 1.3, 13.5), ARAG, 0)
    box((1.2, 0.82, 0.12), (3.0, 1.3, 14.5), ALAB, 0)
    turn([(0.17, 0), (0.14, 0.42), (0.18, 0.46), (0, 0.46)], ZINC, (3.0, 1.3, 14.55), segs=8)
    anchor("smoke", (3.0, 1.3, 15.1))
    # Portal de mig punt amb dovelles grans
    curve = [(a, 2.05 + b) for a, b in low_arc(2.58, 1.27, 0, 18)]
    spandrel("s", curve, 3.41, Y - 0.44, Y - 0.004, ARAG)
    n = 13
    inner, outer = low_arc(2.6, 1.28, 0, n), low_arc(4.0, 1.98, 0, n)
    for i in range(n):
        q = [inner[i], inner[i + 1], outer[i + 1], outer[i]]
        add(flat("s", [(p[0], 2.05 + p[1]) for p in q], Y - 0.05, Y + (0.13 if i % 2 else 0.10), STONES[i % 4], "Dovella"))
    for s in (-1, 1):
        many("s", [(s * 1.655, Y + 0.02, 0.35 + 0.68 * k, 0.72, 0.16 + 0.03 * (k % 2), 0.665) for k in range(3)], ALAB)
    big_door("s", 0, Y - 0.34, 2.6, 3.4, OAK, 2, 4)
    anchor("door", (0, -Y, 0), 0, 1.2, 2.2)
    emblem_cde("s", 0, Y + 0.01, 7.75, 0.34, GREEND, 0.05)
    for u in (-4.0, 0.0, 4.0):
        casement("s", rect_hole(u, 4.35, 1.15, 2.55), Y, 2, 3, OAK, ALAB, None, 0.0, GREEN)
        small_balcony("s", u, Y, 4.34, 1.9, 0.75)
        casement("n", rect_hole(u, 4.75, 1.0, 1.9), Y, 2, 3, OAK, shut=GREEN if u else None)
    for u in (-4.0, 4.0):
        opening("s", rect_hole(u, 1.25, 1.1, 1.5), Y, "reixa", 0.0, 2, 2, surround=ALAB, frame=OAK)
    for face, us in (("e", (-2.6, 2.6)), ("w", (0.0,))):
        for u in (-2.6, 0.0, 2.6):
            casement(face, rect_hole(u, 4.75, 1.0, 1.9), X, 2, 3, OAK, blind=0.0 if u >= 0 else 0.45, shut=GREEN if u >= 0 else None)
        for u in us:
            opening(face, rect_hole(u, 1.5, 0.9, 1.1), X, "reixa", 0.0, 2, 1, frame=OAK)
    doorway("n", 2.6, Y, 1.0, 2.15, 0, 0.25, GREEN)
    strip_window("n", -2.6, 1.9, 1.6, 1.2, Y, 3, 1)
    # La mà de la CdE: pedaç amb data, comptador d'aigua, número i llum
    for a, b, za, zb in ((1.25, 3.0, 6.95, 8.15), (0.2, 1.6, 7.35, 8.15)):
        f("w", (a + b) / 2, X + 0.0, (za + zb) / 2, b - a, 0.09, zb - za, PATCH if a > 1 else CON, 0.0)
    words("w", 2.1, X + 0.045, 7.4, "R-2101", 0.20, GREEND)
    pipe([place("s", 2.65, Y + 0.12, 0.0), place("s", 2.65, Y + 0.12, 1.55), place("s", 2.65, Y - 0.2, 1.55)], 0.035, WATER, 0.06, 8)
    f("s", 2.65, Y + 0.08, 0.95, 0.34, 0.18, 0.30, GREEN, 0.01)
    gauge("s", 2.65, Y + 0.175, 0.95, 0.10)
    f("s", -2.62, Y + 0.02, 2.42, 0.62, 0.06, 0.40, GREEN, 0.0)
    words("s", -2.62, Y + 0.05, 2.32, "14", 0.24, WHITE)
    bulkhead("s", -2.62, Y, 2.92, 0.45)


@asset("ZGZ_BlocRestaurat", "Bloc restaurat amb pedaços de formigó", "edifici", "zaragoza", budget=19000)
def bloc_restaurat():
    """Bloc de 14 × 10 m i cinc plantes; la cantonada dreta es va ensorrar i es va refer amb plafons de formigó numerats."""
    X, Y, G, F, H = 7.0, 5.0, 4.0, 3.2, 17.4
    us, vs = (-5.4, -2.7, 0.0, 2.7, 5.4), (-3.3, 0.0, 3.3)
    zf = [G + F * k for k in range(4)]
    s = [rect_hole(u, z + (0.05 if (i in (1, 2)) else 0.75), 1.15, 2.35 if i in (1, 2) else 1.65) for z in zf for i, u in enumerate(us)]
    s += [rect_hole(0, 0, 1.7, 2.9)] + [rect_hole(u, 0.6, 1.9, 2.3) for u in (-5.2, -2.75, 2.75, 5.2)]
    e = [rect_hole(v, z + 0.75, 1.15, 1.65) for z in zf for v in vs]
    shell(-X, X, -Y, Y, H, {"s": s, "n": [rect_hole(u, z + 0.75, 1.15, 1.65) for z in zf for u in us] + [rect_hole(0, 0, 1.2, 2.2)], "e": e, "w": e}, t=0.42, mat=ARAG)
    flat_roof(-X, X, -Y, Y, H, 0.75, 0.3, ARAG, ALAB)
    # Línia de la ruïna: fins on arriba el formigó a cada planta (u mínim a 's', v màxim a 'e')
    cut_s, cut_e = (4.05, 4.05, 1.35, 1.35), (-1.65, -1.65, 1.65, 1.65)
    for k, z in enumerate(zf):
        for face, o in (("s", Y), ("e", X), ("n", Y), ("w", X)):
            for u in (us if face in "sn" else vs):
                new = (face == "s" and u > cut_s[k]) or (face == "e" and u < cut_e[k]) or (face == "n" and u > 4.05 and k >= 2)
                tall = face == "s" and u in (-2.7, 0.0)
                hole = rect_hole(u, z + (0.05 if tall else 0.75), 1.15, 2.35 if tall else 1.65)
                if new:
                    strip_window(face, hole[0], hole[1], 1.15, 1.65, o + 0.05, 1, 1, 0.16)
                else:
                    casement(face, hole, o, 2, 3 if face in "se" else 2, JOINERY, ALAB if face == "s" else None, None if tall else ALAB, 0.4 if (k * 3 + round(u)) % 4 == 1 else 0.0, GREEN if (face == "s" and u == -2.7) or (face in "ew" and (k + round(u)) % 3 == 0) else None)
                    if tall:
                        small_balcony("s", u, Y, z + 0.04, 1.75, 0.65)
    # Plafons del refet, un per finestra, amb la junta vista
    for k, z in enumerate(zf):
        zt = z + F if k < 3 else H + 0.70
        for face, o, us_, lim in (("s", Y, us, cut_s[k]), ("e", X, vs, cut_e[k]), ("n", Y, us, 4.05 if k >= 2 else 99)):
            for u in us_:
                if not ((face == "e" and u < lim) or (face != "e" and u > lim)):
                    continue
                half = 1.35 if face in "sn" else 1.65
                a, b = u - half, u + half
                if face in "sn" and u > 5:
                    b = X + 0.05
                if face == "e" and u < -3:
                    a = -Y
                mat = PATCH if (k + round(u)) % 2 else CON
                many(face, [((a + b) / 2, o + 0.01, z + 0.36, b - a - 0.03, 0.09, 0.75), ((a + b) / 2, o + 0.01, (z + 2.42 + zt) / 2, b - a - 0.03, 0.09, zt - z - 2.46)]
                     + [((a + u - 0.575) / 2 + 0.0075, o + 0.01, z + 1.575, u - 0.575 - a - 0.015, 0.09, 1.65), ((b + u + 0.575) / 2 - 0.0075, o + 0.01, z + 1.575, b - u - 0.575 - 0.015, 0.09, 1.65)], mat)
                for q in (-1, 1):
                    tie(face, (a + b) / 2 + q * (half - 0.25), o + 0.05, z + 2.75)
                if (k + round(u)) % 2 == 0:
                    words(face, u, o + 0.05, z + 2.66, "%s%d%d" % (face.upper(), k + 1, round(abs(u)) + 1), 0.17, GREEND, 0.01, 1)
    # Voreta trencada: totxo que asoma i armadura doblegada al costat del pedaç
    rng = Random(6)
    for k, z in enumerate(zf):
        many("s", [(cut_s[k] - rng.uniform(0.02, 0.24), Y + 0.03, z + 0.13 + 0.25 * i, 0.40, 0.10, 0.12) for i in range(12)], ARAG)
    # Façana vella: sòcol, impostes, motllures i cornisa que es talla on comença el formigó
    for face, o, wd in (("s", Y, X), ("n", Y, X), ("e", X, Y), ("w", X, Y)):
        ext = 0.06 if face in "sn" else 0
        for a, b in {"s": ((-X - ext, -1.15), (1.15, X + ext)), "n": ((-X - ext, -0.9), (0.9, X + ext))}.get(face, ((-Y, Y),)):
            f(face, (a + b) / 2, o, 0.28, b - a, 0.12, 0.56, COURSE, 0.0)
        moulding(face, -wd, wd, o, G - 0.42, ((0.05, 0), (0.14, 0.08), (0.14, 0.18), (0.22, 0.24), (0.22, 0.32), (0.0, 0.34)), ALAB, True)
    for k, z in enumerate(zf[1:], 1):
        lim = min(cut_s[k], cut_s[k - 1]) - 0.05
        f("s", (-X + lim) / 2, Y + 0.02, z - 0.12, lim + X, 0.12, 0.16, ALAB, 0.0)
        f("w", 0, X + 0.02, z - 0.12, 2 * Y, 0.12, 0.16, ALAB, 0.0)
    moulding("s", -X, 1.28, Y, H - 0.35, ((0.05, 0), (0.12, 0.10), (0.30, 0.16), (0.34, 0.34), (0.55, 0.42), (0.55, 0.56), (0.0, 0.60)), ALAB)
    moulding("w", -Y, Y, X, H - 0.35, ((0.05, 0), (0.12, 0.10), (0.30, 0.16), (0.34, 0.34), (0.55, 0.42), (0.55, 0.56), (0.0, 0.60)), ALAB)
    many("s", [(-X + 0.35 + 0.47 * i, Y + 0.14, H - 0.42, 0.18, 0.26, 0.24) for i in range(17)], ALAB)
    corner_stones("s", -X, Y, G, H - 0.5, 1)
    # Planta baixa: portal, i quatre locals de servei amb persiana numerada
    doorway("s", 0, Y, 1.7, 2.9, 0, 0.32, OAK, surround=ALAB)
    number_tag("s", 0, Y + 0.13, 3.03, "27", 0.18, GREEN)
    for i, u in enumerate((-5.2, -2.75, 2.75, 5.2)):
        if i == 1:
            pane("s", u, 1.75, 1.9, 2.3, Y - 0.22, 3, 2, GREEN)
            f("s", u, Y - 0.30, 1.75, 1.9, 0.02, 2.3, DARK, 0.0)
        else:
            roller("s", u, Y - 0.26, 0.6, 1.9, 2.3, 0.0, GREEN, "L%d" % (i + 1))
        for q in (-1, 1):
            f("s", u + q * 1.05, Y + 0.02, 1.75, 0.20, 0.10, 2.3, ALAB, 0.0)
        f("s", u, Y + 0.02, 3.02, 2.3, 0.12, 0.24, ALAB, 0.0)
    f("s", -2.75, Y + 0.05, 3.28, 2.3, 0.05, 0.28, GREEN, 0.0)
    words("s", -2.75, Y + 0.075, 3.19, "SASTRERÍA 2", 0.18, WHITE)
    steel_door("n", 0, Y, 1.1, 2.12, 0, "B", link=True)
    # Estintols de la cantonada, baixant, comptadors i coberta
    downpipe("s", -6.6, Y, H - 0.4)
    inventory_plate("s", 1.42, Y, 1.95, "CE-0227", 0.075)
    bulkhead("s", 0, Y - 0.01, 3.42, 0.5)
    water_tank(4.2, 1.8, H, 0.8, 1.5, "MAT_KcCdeSteel", 0.7)
    solid((1.7, 1.7, 2.3), (4.2, 1.8, H + 1.15))
    box((2.4, 2.2, 2.4), (-3.5, 1.6, H + 1.15), ARAG, 0.0)
    box((2.7, 2.5, 0.14), (-3.5, 1.6, H + 2.38), CON, 0.0)
    steel_door("s", -3.5, -0.5, 0.9, 2.0, H, link=False)
    solid((2.4, 2.2, 2.4), (-3.5, 1.6, H + 1.2))
    horn_speaker((X - 0.3, -Y + 0.3, H + 1.45), 0.4, 1.3)
    box((0.08, 0.08, 0.9), (X - 0.3, -Y + 0.36, H + 1.0), GREEN, 0)


@asset("ZGZ_Porxos", "Porxos de passeig", "modul", "zaragoza", budget=15000)
def porxos():
    """Mòdul de 8 m de front i 9 de fons: porxo transitable de 4,2 m amb dos arcs i tres plantes a sobre. S'enrajola en X; el darrere és pla."""
    X, D, PZ, F, H = 4.0, 9.0, 5.4, 3.2, 15.0
    cs = (-2.0, 2.0)
    # Parets: façana amb els arcs, fons del porxo i pisos
    arcs = [rect_hole(c, 0, 3.0, 4.72) for c in cs]
    wins = [rect_hole(c, PZ + 0.35 + F * k, 1.25, 2.35) for k in range(3) for c in cs]
    plain_wall("s", -X, X, 0, H, -0.7, 0, ARAG, arcs + wins)
    for c in cs:
        arch_panel("s", c, 0, 3.0, 4.72, 3.2, "mig", -0.698, -0.002, ARAG, n=18)
        n = 13
        a, b = low_arc(3.0, 1.499, 0, n), low_arc(4.0, 1.999, 0, n)
        for i in range(n):
            q = [a[i], a[i + 1], b[i + 1], b[i]]
            add(flat("s", [(c + p[0] * 0.996, 3.2 + p[1]) for p in q], -0.04, 0.16 if i == n // 2 else 0.08, ALAB, "Dovella"))
    for u, w in ((-3.75, 0.5), (0, 1.0), (3.75, 0.5)):
        f("s", u, -0.33, 0.45, w + (0.14 if u == 0 else 0.07), 0.90, 0.90, ALAB, 0.0)
        many("s", [(u, 0.02, 1.22 + 0.55 * k, w, 0.10, 0.50) for k in range(4)], ALAB)
        f("s", u, -0.33, 3.14, w + (0.16 if u == 0 else 0.08), 0.92, 0.18, ALAB, 0.0)
        solid((w, 0.75, PZ), (u, 0.35, PZ / 2))
    solid((2 * X, 0.7, H - 4.7), (0, 0.35, (H + 4.7) / 2))
    solid((2 * X, D - 4.9, H), (0, (D + 4.9) / 2, H / 2))
    solid((2 * X, D, H - PZ), (0, D / 2, (H + PZ) / 2))
    # Interior del porxo: paviment, sostre de cassetons amb nervis i botigues de servei
    box((2 * X, 5.6, 0.10), (0, 2.2, 0.03), COND, 0.0)
    solid((2 * X, 5.6, 0.08), (0, 2.2, 0.04))
    for i in range(4):
        box((0.10, 5.58, 0.02), (-X + 1.0 + 2.0 * i, 2.2, 0.078), ALAB, 0.0)
    for y in (0.05, 2.45, 4.75):
        box((2 * X, 0.10, 0.022), (0, y, 0.080), ALAB, 0.0)
    box((2 * X, 4.3, 0.12), (0, 2.8, PZ - 0.02), "MAT_KcStuccoWhite", 0.0)
    for x in (-3.9, 0.0, 3.9):
        box((0.42 if x == 0 else 0.20, 4.3, 0.42), (x, 2.8, PZ - 0.28), CON, 0.0)
    for x in cs:
        turn([(0, 0), (0.30, 0), (0.34, 0.10), (0.10, 0.26), (0.03, 0.30), (0.03, 0.95), (0, 0.95)], GREEN, (x, 2.5, PZ - 1.0), segs=14, angle=35)
        turn([(0, -0.02), (0.26, -0.02), (0.26, 0.02), (0, 0.02)], LAMP, (x, 2.5, PZ - 1.0), segs=14)
        anchor("light", (x, 2.5, PZ - 1.15))
    hole = rect_hole(-2.0, 0.55, 2.9, 2.75), rect_hole(1.2, 0.08, 1.05, 2.2), rect_hole(2.95, 1.0, 1.3, 1.35)
    plain_wall("s", -X, X, 0, PZ, -5.3, -4.9, "MAT_KcStuccoWhite", hole)
    f("s", 0, -4.88, 0.35, 2 * X, 0.10, 0.60, ALAB, 0.0)
    pane("s", -2.0, 1.925, 2.9, 2.75, -5.12, 4, 2, GREEN)
    f("s", -2.0, -5.26, 1.925, 2.9, 0.03, 2.75, DARK, 0.0)
    f("s", -2.0, -4.86, 3.62, 3.2, 0.06, 0.46, GREEN, 0.0)
    words("s", -2.0, -4.83, 3.51, "BIBLIOTECA CÍVICA", 0.21, WHITE)
    many("s", [(-3.2 + 0.11 * i + (0.25 if i > 9 else 0), -5.05, 0.95 + 0.02 * (i % 3), 0.08, 0.16, 0.30 + 0.03 * (i % 4)) for i in range(20)], "MAT_KcSignRed")
    steel_door("s", 1.2, -4.9, 1.05, 2.12, 0.08, "4")
    strip_window("s", 2.95, 1.675, 1.3, 1.35, -4.9, 2, 1)
    f("s", 2.95, -4.86, 2.72, 1.3, 0.06, 0.34, GREEN, 0.0)
    words("s", 2.95, -4.83, 2.63, "VENTANILLA", 0.17, WHITE)
    # Pisos: balcons, finestres emmarcades, impostes i cornisa
    for k in range(3):
        z = PZ + F * k
        for c in cs:
            opening("s", rect_hole(c, z + 0.35, 1.25, 2.35), 0, "porticons" if k else "", 0.4 if (k, c) == (1, 2.0) else 0.0, 2, 3, surround=ALAB, frame=JOINERY, shutter=GREEN)
            if k == 0:
                pediment("s", c, 0.05, z + 2.98, 1.8, 0.42, ALAB)
            else:
                balcony("s", c, 0, z + 0.33, 1.9, 0.62, ALAB, IRON, 0.17)
        if k:
            f("s", 0, 0.03, z + 0.05, 2 * X, 0.14, 0.16, ALAB, 0.0)
    moulding("s", -X, X, 0, PZ - 0.28, ((0.05, 0), (0.12, 0.08), (0.12, 0.20), (0.30, 0.28), (0.30, 0.40), (0.0, 0.42)), ALAB)
    f("s", 0, 0.25, PZ + 0.36, 2 * X, 0.60, 0.12, ALAB, 0.0)
    balusters("s", -X + 0.12, X - 0.12, 0.42, PZ + 0.42, ALAB, 0.85, 0.5, 4.0)
    for u in (-3.86, 0, 3.86):
        giant("s", u, 0, PZ + 0.42, H - 0.1, 0.28 if u else 0.5, 0.10)
    moulding("s", -X, X, 0, H - 0.05, ((0.05, 0), (0.12, 0.12), (0.34, 0.22), (0.38, 0.44), (0.70, 0.54), (0.70, 0.72), (0.0, 0.78)), ALAB)
    many("s", [(-X + 0.25 + 0.5 * i, 0.24, H + 0.10, 0.18, 0.34, 0.24) for i in range(16)], ALAB)
    box((2 * X, D - 0.3, 0.2), (0, D / 2 + 0.05, H + 0.02), "MAT_AsphaltRoof", 0.0)
    f("s", 0, -0.18, H + 0.95, 2 * X, 0.36, 0.55, ARAG, 0.0)
    f("s", 0, -0.18, H + 1.26, 2 * X, 0.46, 0.09, ALAB, 0.0)
    f("n", 0, D - 0.15, H / 2 + 0.35, 2 * X, 0.30, H + 0.7, ARAG, 0.0)
    f("n", 0, D - 0.15, H + 0.75, 2 * X, 0.40, 0.09, ALAB, 0.0)
    for s in (-1, 1):
        box((0.3, D - 5.6, H), (s * (X - 0.151), (D + 4.9) / 2 + 0.1, H / 2), ARAG, 0.0)
        box((0.3, 4.4, H - PZ), (s * (X - 0.151), 2.85, (H + PZ) / 2), ARAG, 0.0)
    # Número de tram, bandera i un tram de cornisa refet
    number_tag("s", 0, 0.05, 4.35, "P-12", 0.24, GREEN)
    sheet(lambda a, b: place("s", -0.42 + 0.84 * a, 0.17 + 0.03 * b * sin(a * 9), PZ + 7.4 - 3.0 * b), 6, 6, 0.02, BANNER)
    bar(place("s", -0.52, 0.16, PZ + 7.42), place("s", 0.52, 0.16, PZ + 7.42), 0.06, 0.06, GREEND, 0)
    for q in (-0.4, 0.4):
        bar(place("s", q, 0.0, PZ + 7.42), place("s", q, 0.18, PZ + 7.42), 0.04, 0.04, GREEND, 0)
    emblem_cde("s", 0, 0.20, PZ + 6.6, 0.28, WHITE, 0.04)
    bulkhead("s", 0, 0.05, 4.0 - 0.1, 0.45)
