"""Zaragoza, edificis cívics: mercat de ferro, Assemblea de la Confederació i magatzem de racions."""
from zgz_parts2 import *  # noqa: F401,F403


def barrel(r, y0, y1, z, a0, a1, n, mat, x=0.0, t=0.10, ry=None):
    """Volta de canó al llarg de l'eix Y: del graus `a0` al `a1` (0 = +X, 90 = clau)."""
    ry = ry or r
    pts = [radians(a0 + (a1 - a0) * i / n) for i in range(n + 1)]
    outer = [(x + r * cos(a), z + ry * sin(a)) for a in pts]
    inner = [(x + (r - t) * cos(a), z + (ry - t) * sin(a)) for a in reversed(pts)]
    obj = add(loft([[(p, y, q) for p, q in outer + inner] for y in (y0, y1)], "Volta", mat))
    L._shade(obj, 40.0)
    return obj


def arc_pts(r, n=20, k=1.0):
    return [(r * cos(pi * i / n), r * k * sin(pi * i / n)) for i in range(n + 1)]


def stall(x, y, yaw, number, goods):
    """Parada de 2,6 × 1,1 m amb taulell, tendal de xapa i gènere."""
    with group((x, y, 0), (0, 0, yaw)):
        box((2.6, 1.0, 0.86), (0, 0, 0.43), GREEN, 0)
        box((2.74, 1.14, 0.07), (0, 0, 0.90), ALAB, 0)
        many("s", [(q, 0.51, 0.45, 0.78, 0.03, 0.62) for q in (-0.86, 0, 0.86)], GREEND)
        for q in (-1.24, 1.24):
            box((0.06, 0.06, 1.75), (q, 0.44, 1.78), GREEND, 0)
        box((2.6, 0.05, 0.42), (0, 0.44, 2.46), GREEN, 0)
        words("s", 0, -0.41, 2.33, number, 0.28, WHITE, 0.012, 1)
        for k in range(3):
            cx = -0.84 + 0.84 * k
            box((0.74, 0.62, 0.16), (cx, -0.08, 1.01), WOOD, 0, (0.16, 0, 0))
            rng = Random(int(x * 10) + k + goods)
            for i in range(3):
                for j in range(3):
                    turn([(0, 0), (0.10, 0.05), (0.07, 0.13), (0, 0.15)], ("MAT_KcSignRed", "MAT_KcDryLeaf", "MAT_KcCdeOrange", "MAT_KcTileGreen")[(goods + k) % 4], (cx - 0.22 + 0.22 * i + rng.uniform(-0.02, 0.02), -0.26 + 0.18 * j, 1.05 + 0.03 * j), segs=5, angle=70)


@asset("ZGZ_MercatFerro", "Mercat de ferro", "edifici", "zaragoza", budget=25000)
def mercat_ferro():
    """Mercat de 16 × 24 m: volta de zinc de 5 m de radi amb ulls de vidre, naus laterals i quatre pavellons de pedra. Es travessa a peu en creu."""
    X, Y, R, Z = 8.0, 12.0, 4.9, 6.3
    box((2 * X, 2 * Y, 0.16), (0, 0, 0.04), COND, 0)
    solid((2 * X, 2 * Y, 0.12), (0, 0, 0.06))
    many_top([(-X + 0.8 + 2.4 * i, 0, 0.05, 2 * Y - 0.1) for i in range(7)], 0.115, 0.012, ALAB)
    many_top([(0, -Y + 1.6 + 2.6 * i, 2 * X - 0.1, 0.05) for i in range(9)], 0.112, 0.012, ALAB)
    # Pavellons de cantonada: carreu, finestra alta i coberta de ceràmica
    P2 = 3.1
    for sx in (-1, 1):
        for sy in (-1, 1):
            cx, cy = sx * (X - P2 / 2), sy * (Y - P2 / 2)
            x0, x1, y0, y1 = cx - P2 / 2, cx + P2 / 2, cy - P2 / 2, cy + P2 / 2
            shell(x0, x1, y0, y1, 6.6, t=0.3, mat=ARAG, collide=False)
            solid((P2, P2, 7.0), (cx, cy, 3.5))
            for face, c, o in (("s", cx, -y0), ("n", cx, y1), ("e", cy, x1), ("w", cy, -x0)):
                f(face, c, o + 0.02, 0.6, P2 + (0.12 if face in "sn" else 0), 0.10, 1.2, COURSE, 0.0)
                f(face, c, o + 0.04, 1.24, P2 + (0.18 if face in "sn" else 0.1), 0.14, 0.12, ALAB, 0.0)
                outer = {"s": -sy, "n": sy, "e": sx, "w": -sx}[face] > 0
                for s in (-1, 1):
                    if outer:
                        many(face, [(c + s * (P2 / 2 - (0.28 if k % 2 else 0.18)), o + 0.02, 1.58 + 0.585 * k, 0.56 if k % 2 else 0.36, 0.10, 0.565) for k in range(8)], ALAB)
                    else:
                        f(face, c + s * (P2 / 2 - 0.18), o + 0.02, 3.64, 0.36, 0.10, 4.68, ALAB, 0.0)
                f(face, c, o + 0.02, 6.05, P2, 0.10, 0.16, ALAB, 0.0)
                if outer:
                    f(face, c, o + 0.005, 3.7, 1.1, 0.02, 2.4, DARK, 0.0)
                    pane(face, c, 3.7, 1.1, 2.4, o + 0.02, 2, 4, GREEN)
                    many(face, [(c + q * 0.66, o + 0.03, 3.7, 0.20, 0.12, 2.5) for q in (-1, 1)] + [(c, o + 0.05, 5.02, 1.64, 0.18, 0.24), (c, o + 0.06, 2.44, 1.6, 0.20, 0.12)], ALAB)
            cornice(x0, x1, y0, y1, 6.3, "snew", ((0.05, 0), (0.12, 0.10), (0.34, 0.20), (0.34, 0.36), (0.0, 0.40)), ALAB)
            e = P2 / 2 + 0.2
            L._shade(add(loft([[(cx + a * q, cy + b * q, z) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for q, z in ((e, 6.68), (e * 0.86, 7.0), (e * 0.52, 7.9), (e * 0.24, 8.55), (0.09, 9.3))], "Teulada", GREENT)), 20.0)
            turn([(0, 0), (0.10, 0), (0.16, 0.14), (0.05, 0.30), (0.02, 0.75), (0, 0.75)], GOLD, (cx, cy, 9.25), segs=8, angle=60)
    # Columnes de ferro de la nau, cada 3,6 m, amb cartel·les
    ys = [-Y + 0.6 + (2 * Y - 1.2) * i / 6 for i in range(7)]
    for y in ys:
        for s in (-1, 1):
            turn([(0.24, 0), (0.24, 0.5), (0.15, 0.62), (0.12, 0.8), (0.10, 4.9), (0.17, 5.05), (0.17, 5.2), (0.11, 5.3), (0.11, Z)], GREEN, (s * R, y, 0.1), segs=8, angle=35)
            solid((0.34, 0.34, Z), (s * R, y, Z / 2))
            for q in (-1, 1):
                if abs(y + q * 1.2) < Y:
                    ribbon("e", [(y, 4.2), (y + q * 0.35, 5.1), (y + q * 1.3, Z - 0.1)], s * R + 0.03, 0.07, 0.06, GREEN)
            if abs(y) < Y - 1:
                ribbon("s", [(s * R, 4.2), (s * (R - 0.35), 5.1), (s * (R - 1.2), Z + 0.9)], -y + 0.03, 0.07, 0.06, GREEN)
        # Encavallada de la volta amb rosca calada
        ribbon("s", [(p, q + Z) for p, q in arc_pts(R - 0.16)], -y - 0.05, 0.16, 0.10, GREEN)
        if abs(y) < Y - 1:
            ribbon("s", [(p, q + Z) for p, q in arc_pts(R - 0.9, 12)], -y - 0.03, 0.08, 0.06, GREEN)
            for i in range(1, 12):
                a = pi * i / 12
                bar(((R - 0.9) * cos(a), y, Z + (R - 0.9) * sin(a)), ((R - 0.2) * cos(a), y, Z + (R - 0.2) * sin(a)), 0.05, 0.05, GREEN, 0)
    for s in (-1, 1):
        beam((s * R, -Y + 0.3, Z), (s * R, Y - 0.3, Z), 0.34, 0.20, GREEN, 0.03)
        # Naus laterals: coberta de zinc inclinada, bigues i gelosia de ventilació
        ya, yb = -Y + P2 - 0.1, Y - P2 + 0.1
        add(loft([[(s * (R - 0.15), y, Z + 0.30), (s * (X + 0.5), y, 4.95), (s * (X + 0.5), y, 4.85), (s * (R - 0.15), y, Z + 0.20)] for y in (ya, yb)], "Vessant", ZN))
        n = 20
        for i in range(n + 1):
            y = ya + (yb - ya) * i / n
            add(bar3((s * (R - 0.15), y, Z + 0.33), (s * (X + 0.52), y, 4.98), 0.05, 0.05, GREEND, 0.0))
        for y in ys[1:-1]:
            box((0.14, 0.14, 4.9), (s * (X - 0.1), y, 2.45), GREEN, 0)
            solid((0.2, 0.2, 4.9), (s * (X - 0.1), y, 2.45))
            add(bar3((s * R, y, Z - 0.05), (s * (X - 0.1), y, 4.80), 0.10, 0.14, GREEN, 0.0))
        beam((s * (X - 0.1), ya, 4.75), (s * (X - 0.1), yb, 4.75), 0.24, 0.14, GREEN, 0.03)
        f("e" if s > 0 else "w", 0, X + 0.52, 4.80, yb - ya, 0.05, 0.22, GREEN, 0.0)
        many("e" if s > 0 else "w", [(ya + 0.3 + 0.6 * i, X + 0.54, 4.62, 0.30, 0.03, 0.18) for i in range(int((yb - ya) / 0.6))], GREEN)
        solid((X - R + 0.5, yb - ya, 0.3), (s * (X + R) / 2, 0, 5.7))
        face, o = ("e" if s > 0 else "w"), X - 0.1
        for i in range(1, 5):
            a, b = ys[i], ys[i + 1]
            if i in (1, 4):
                f(face, (a + b) / 2, o, 0.58, b - a - 0.14, 0.22, 0.95, ARAG, 0.0)
                f(face, (a + b) / 2, o, 1.09, b - a - 0.14, 0.32, 0.08, ALAB, 0.0)
                pane(face, (a + b) / 2, 2.0, b - a - 0.14, 1.75, o - 0.02, 4, 2, GREEN, "MAT_KcGlassClear")
                solid((0.3, b - a, 2.9), (s * (X - 0.1), (a + b) / 2, 1.45))
            slats(face, [((a + b) / 2, o + 0.02, 3.05 + 0.20 * k, b - a - 0.14, 0.12, 0.05) for k in range(8)], GREEN, back=True)
    # Volta: zinc amb lluernari de vidre a la clau i nervis
    barrel(R + 0.08, -Y + 0.25, Y - 0.25, Z + 0.18, 2, 62, 9, ZN)
    barrel(R + 0.08, -Y + 0.25, Y - 0.25, Z + 0.18, 118, 178, 9, ZN)
    barrel(R + 0.02, -Y + 0.25, Y - 0.25, Z + 0.18, 62, 118, 6, "MAT_KcGlassClear", t=0.03)
    for y in [-Y + 0.35 + (2 * Y - 0.7) * i / 10 for i in range(11)]:
        ribbon("s", [(p, Z + 0.18 + q) for p, q in arc_pts(R + 0.12, 14)], -y - 0.04, 0.09, 0.08, GREEND)
    for a in (62, 90, 118):
        x, z = (R + 0.10) * cos(radians(a)), Z + 0.18 + (R + 0.10) * sin(radians(a))
        box((0.14, 2 * Y - 0.5, 0.12), (x, 0, z), GREEND, 0)
    solid((2 * R, 2 * Y - 0.6, 3.6), (0, 0, Z + 2.6))
    # Testeres: gran ull de ventall, fris amb rètol i portes de tres trams
    for face in "sn":
        o = Y - 0.35
        z0 = Z + 0.18
        disc_pts = [(p, z0 + q) for p, q in arc_pts(R - 0.204, 24)]
        obj = flat(face, disc_pts, o - 0.03, o, "MAT_KcGlassFrost")
        add(obj)
        ribbon(face, [(p, z0 + q) for p, q in arc_pts(R - 0.02, 24)], o - 0.02, 0.36, 0.28, GREEN)
        ribbon(face, [(p, z0 + q) for p, q in arc_pts(R * 0.62, 18)], o - 0.01, 0.13, 0.12, GREEN)
        ribbon(face, [(p, z0 + q) for p, q in arc_pts(R * 0.25, 10)], o - 0.01, 0.20, 0.16, GREEN)
        for i in range(1, 12):
            a = pi * i / 12
            r0 = R * (0.25 if i % 2 == 0 else 0.62)
            ribbon(face, [(r0 * cos(a), z0 + r0 * sin(a)), ((R - 0.15) * cos(a), z0 + (R - 0.15) * sin(a))], o - 0.012, 0.09, 0.10, GREEN)
        emblem_cde(face, 0, o - 0.004, z0 + 0.42, 0.40, WHITE, 0.05)
        f(face, 0, o + 0.02, Z - 0.30, 2 * R - 0.02, 0.34, 0.92, GREEN, 0.0)
        f(face, 0, o + 0.05, Z + 0.20, 2 * R - 0.02, 0.44, 0.10, GREEND, 0.0)
        f(face, 0, o + 0.05, Z - 0.78, 2 * R - 0.02, 0.44, 0.10, GREEND, 0.0)
        words(face, 0, o + 0.19, Z - 0.54, "MERCADO CENTRAL", 0.52, WHITE, 0.03, 4)
        for u in (-1.63, 1.63):
            f(face, u, o, 2.7, 0.18, 0.18, 5.3, GREEN, 0.0)
            f(face, u, o + 0.02, 0.45, 0.32, 0.30, 0.8, ALAB, 0.0)
            solid((0.3, 0.3, 5.4), place(face, u, o, 2.7))
        for u, w in ((-3.27, 3.10), (0, 3.08), (3.27, 3.10)):
            pane(face, u, 4.45, w, 1.9, o - 0.02, 5, 2, GREEN, "MAT_KcGlassClear")
            f(face, u, o, 3.46, w, 0.16, 0.12, GREEN, 0.0)
        for s in (-1, 1):                                            # fulles corredisses obertes a banda i banda
            f(face, s * 4.10, o - 0.16, 1.75, 1.45, 0.07, 3.2, GREEN, 0.0)
            pane(face, s * 4.10, 2.35, 1.05, 1.5, o - 0.12, 2, 2, GREEND)
            solid((1.45, 0.2, 3.2), place(face, s * 4.10, o - 0.16, 1.75))
        anchor("door", place(face, 0, o, 0.12), YAWD[face], 2.9, 3.3)
        anchor("light", place(face, 0, o + 0.7, 4.9))
        solid((2 * R, 0.4, 2.6), place(face, 0, o, 4.75))
    # Parades numerades i llums de campana
    for i, (y, s) in enumerate([(y, s) for y in (-8.0, -3.4, 3.4, 8.0) for s in (-1, 1)]):
        stall(s * 3.0, y, -s * pi / 2, str(i + 1), i)
        solid((1.15, 2.7, 0.95), (s * 3.0, y, 0.55))
    for y in (-7.6, 0.0, 7.6):
        cable((0, y, Z + R - 0.18), (0, y, 5.6), 0.0, 0.015, DARK, 2)
        turn([(0, 0.5), (0.08, 0.5), (0.12, 0.34), (0.45, 0.06), (0.47, 0), (0.42, 0), (0, 0.10)], GREEN, (0, y, 5.2), segs=14, angle=40)
        turn([(0, 0), (0.30, 0), (0.26, 0.05), (0, 0.05)], LAMP, (0, y, 5.19), segs=12)
        anchor("light", (0, y, 5.0))
    anchor("npc", (0, -2, 0.12), 0)
    inventory_plate("s", -X + P2 / 2, Y, 1.9, "CE-0300", 0.09)


@asset("ZGZ_Assemblea", "Assemblea de la Confederació", "edifici", "zaragoza", budget=24000)
def assemblea():
    """Seu del poder a El Foro: 28 × 19 m i 21 d'alt, Art Déco sobri; escalinata, set finestrals entre aletes i cos central esglaonat."""
    XC, XW, Y0, Y1, B = 8.4, 13.4, -7.0, 8.0, 1.44
    HW, HC = 9.4, 13.6
    # Podi i ales
    box((2 * XW + 0.9, Y1 - Y0 + 0.9, B), (0, 0.5, B / 2), ALAB, 0)
    solid((2 * XW + 0.9, Y1 - Y0 + 0.9, B), (0, 0.5, B / 2))
    for face, o, w, c in (("s", -Y0 + 0.45, 2 * XW + 0.9, 0), ("n", Y1 + 0.45, 2 * XW + 0.9, 0), ("e", XW + 0.45, Y1 - Y0 + 0.9, 0.5), ("w", XW + 0.45, Y1 - Y0 + 0.9, 0.5)):
        for z, h, g in ((0.18, 0.36, 0.10), (B - 0.08, 0.16, 0.06)):
            f(face, c, o + g / 2, z, w + (2 * g if face in "sn" else 0), g, h, ALAB, 0.0)
    wing = [rect_hole(s * (XC + 1.75 + 1.75 * k), 2.6, 0.95, 5.0) for s in (-1, 1) for k in (0, 1)]
    backw = [rect_hole(-10.6 + 2.65 * i, z, 1.1, 2.2) for i in range(9) for z in (2.4, 6.0) if (i, z) != (4, 2.4)]
    sidew = [rect_hole(-4.8 + 2.6 * i, 2.6, 0.95, 5.0) for i in range(5)]
    shell(-XW, XW, Y0 + 1.4, Y1, HW, {"s": wing, "n": backw, "e": [(u + 0.5, z, w, h) for u, z, w, h in sidew], "w": [(u + 0.5, z, w, h) for u, z, w, h in sidew]}, t=0.45, z0=B - 0.02, mat=ALAB)
    for u, z, w, h in wing:
        pane("s", u, z, w, h, -Y0 - 1.4 - 0.28, 2, 5, GREEN)
        f("s", u, -Y0 - 1.4 - 0.10, 5.1, w, 0.12, 0.62, GREEN, 0.0)
    for u, z, w, h in backw:
        pane("n", u, z, w, h, Y1 - 0.24, 2, 2, GREEN)
    for face in "ew":
        for u, z, w, h in sidew:
            pane(face, u + 0.5, z, w, h, XW - 0.28, 2, 5, GREEN)
            f(face, u + 0.5, XW - 0.10, 5.1, w, 0.12, 0.62, GREEN, 0.0)
        many(face, [(-6.1 + 2.6 * i + 0.5, XW + 0.10, (B + HW) / 2 + 0.1, 0.62, 0.24, HW - B - 0.6) for i in range(6)], ALAB)
        many(face, [(-6.1 + 2.6 * i + 0.5, XW + 0.225, (B + HW) / 2 + 0.1, 0.09, 0.04, HW - B - 1.4) for i in range(6)], GOLD)
    many("s", [(s * u, -Y0 - 1.4 + 0.10, (B + HW) / 2 + 0.1, 0.52, 0.24, HW - B - 0.6) for s in (-1, 1) for u in (XC + 0.88, XC + 2.63, XC + 4.38)], ALAB)
    many("n", [(-11.92 + 2.65 * i, Y1 + 0.08, (B + HW) / 2 + 0.1, 0.55, 0.20, HW - B - 0.6) for i in range(10)], ALAB)
    # Coronament esglaonat de les ales
    for x0, x1, y0, y1, z, h in ((-XW - 0.18, XW + 0.18, Y0 + 1.22, Y1 + 0.18, HW, 0.42), (-XW + 0.30, XW - 0.30, Y0 + 1.75, Y1 - 0.35, HW + 0.42, 0.50)):
        box((x1 - x0, y1 - y0, h), ((x0 + x1) / 2, (y0 + y1) / 2, z + h / 2), ALAB, 0)
    for face, o, a, b in (("s", -Y0 - 1.22, -XW, -XC), ("s", -Y0 - 1.22, XC, XW), ("e", XW + 0.18, Y0 + 1.3, Y1), ("w", XW + 0.18, Y0 + 1.3, Y1)):
        f(face, (a + b) / 2, o + 0.01, HW + 0.21, b - a, 0.05, 0.08, GOLD, 0.0)
    # Cos central: set finestrals de 7 m entre aletes esglaonades
    n = 7
    p = (2 * XC - 1.6) / n
    cs = [-XC + 0.8 + p * (i + 0.5) for i in range(n)]
    doors = cs[2:5]
    holes = [rect_hole(c, B if c in doors else 5.35, 1.25, 11.0 - (B if c in doors else 5.35)) for c in cs]
    shell(-XC, XC, Y0, Y1 - 2.5, HC, {"s": holes, "n": [], "e": [], "w": []}, t=0.6, z0=B - 0.02, mat=ALAB)
    for i in range(n + 1):
        x = -XC + 0.8 + p * i
        many("s", [(x, -Y0 + 0.14, (B + 11.6) / 2, 0.98, 0.34, 11.6 - B), (x, -Y0 + 0.36, (B + 12.3) / 2, 0.60, 0.26, 12.3 - B), (x, -Y0 + 0.53, (B + 12.9) / 2, 0.30, 0.20, 12.9 - B)], ALAB)
        many("s", [(x, -Y0 + 0.625, 7.9, 0.07, 0.04, 7.6)], GOLD)
        many("s", [(x, -Y0 + 0.30, B + 0.32, 1.10, 0.76, 0.66)], ALAB)
        add(loft([[place("s", x + a * k, -Y0 + 0.42 + b * k, z) for a, b in ((-0.16, -0.12), (0.16, -0.12), (0.16, 0.20), (-0.16, 0.20))] for z, k in ((12.88, 1.0), (13.35, 0.72), (13.36, 0.42), (13.85, 0.2))], "Punta", ALAB))
    for i, c in enumerate(cs):
        zb = 5.35
        pane("s", c, (zb + 11.0) / 2, 1.25, 11.0 - zb, -Y0 - 0.32, 2, 7, GREEN)
        for k in range(2):                                         # travesser amb onades de llautó
            f("s", c, -Y0 - 0.16, 7.15 + 1.95 * k, 1.25, 0.12, 0.20, GOLD if k else GREEN, 0.0)
        ribbon("s", [(c - 0.60 + 0.10 * j, 10.72 + 0.09 * sin(j * pi / 2)) for j in range(13)], -Y0 - 0.26, 0.05, 0.05, GOLD)
        if c in doors:
            f("s", c, -Y0 - 0.20, 5.05, 1.25, 0.34, 0.62, GREEN, 0.0)
            emblem_cde("s", c, -Y0 - 0.03, 5.03, 0.20, GOLD, 0.03)
            many("s", [(c + q * 0.315, -Y0 - 0.34, B + 1.65, 0.61, 0.08, 3.3) for q in (-1, 1)], GREEN)
            many("s", [(c + q * 0.315, -Y0 - 0.28, B + 0.42 + 0.62 * k, 0.44, 0.06, 0.48) for q in (-1, 1) for k in range(5)], GREEND)
            many("s", [(c + q * 0.09, -Y0 - 0.24, B + 1.25, 0.05, 0.10, 1.3) for q in (-1, 1)], GOLD)
            anchor("door", (c, Y0, B), 0, 1.2, 3.2)
        else:
            f("s", c, -Y0 - 0.02, 5.24, 1.45, 0.24, 0.20, ALAB, 0.0)
            f("s", c, -Y0 + 0.01, 3.3, 0.90, 0.08, 2.7, ALAB, 0.0)
            f("s", c, -Y0 + 0.055, 3.3, 0.66, 0.04, 2.4, GREEND, 0.0)
            emblem_cde("s", c, -Y0 + 0.072, 3.55, 0.24, GOLD, 0.03)
    # Corona: tres graons cap enrere, inscripció i roda dentada
    for w, y0, y1, z, h in ((XC + 0.25, Y0 - 0.25, Y1 - 2.25, HC - 0.6, 0.55), (XC - 0.15, Y0 + 0.35, Y1 - 2.7, HC - 0.1, 1.55), (XC - 1.7, Y0 + 1.0, Y1 - 3.2, HC + 1.4, 1.5), (XC - 3.4, Y0 + 1.7, Y1 - 3.8, HC + 2.85, 1.35)):
        box((2 * w, y1 - y0, h), (0, (y0 + y1) / 2, z + h / 2), ALAB, 0)
        f("s", 0, -y0 + 0.02, z + h - 0.16, 2 * w, 0.08, 0.10, GOLD, 0.0)
        for face in "ew":
            f(face, (y0 + y1) / 2, w + 0.02, z + h - 0.16, y1 - y0, 0.08, 0.10, GOLD, 0.0)
        solid((2 * w, y1 - y0, h), (0, (y0 + y1) / 2, z + h / 2))
    words("s", 0, -Y0 - 0.35, HC + 0.42, "ASAMBLEA DE LA CONFEDERACIÓN", 0.62, GREEND, 0.05, 4)
    many("s", [(s * (4.6 + 0.42 * k), -Y0 - 1.0 + 0.08, HC + 2.1, 0.16, 0.20, 1.1 - 0.17 * k) for s in (-1, 1) for k in range(5)], GOLD)
    zc = HC + 4.15
    many("s", [(0, -Y0 - 2.4, zc + 0.15, 3.4, 0.7, 0.5)], ALAB, back=True)
    for face, o in (("s", -Y0 - 2.4), ("n", Y0 + 2.4)):
        emblem_cde(face, 0, o + 0.075, zc + 1.62, 1.55, GOLD, 0.16)
    box((0.30, 0.16, 3.3), (0, Y0 + 2.4, zc + 1.2), GREEND, 0)
    # Escalinata amb petxines esglaonades i dos pilons de llum
    st = 9
    for i in range(st):
        z = B - 0.16 * i
        d = 0.33
        y = Y0 - 0.45 - d * (i + 0.5)
        if i:
            box((11.0, d + 0.02, z), (0, y, z / 2), ALAB, 0)
            solid((11.0, d, z), (0, y, z / 2))
    box((11.0, 0.35, B - 0.001), (0, Y0 - 0.60, (B - 0.001) / 2), ALAB, 0)
    solid((11.0, 0.35, B), (0, Y0 - 0.62, B / 2))
    for s in (-1, 1):
        for w, d, h in ((1.7, 3.7, 0.95), (1.45, 2.7, 1.62)):
            box((w, d, h), (s * 6.4, Y0 - 0.45 - d / 2, h / 2), ALAB, 0)
            solid((w, d, h), (s * 6.4, Y0 - 0.45 - d / 2, h / 2))
        yp = Y0 - 1.9
        for w, h, z in ((0.95, 0.5, 1.60), (0.72, 0.4, 2.05), (0.52, 3.2, 2.4)):
            box((w, w, h), (s * 6.4, yp, z + h / 2), ALAB if h < 1 else GREEND, 0)
        for face, u, o in (("s", s * 6.4, -yp + 0.26), ("n", s * 6.4, yp + 0.26), ("e", yp, s * 6.4 + 0.26), ("w", yp, -s * 6.4 + 0.26)):
            many(face, [(u, o + 0.01, 4.05, 0.22, 0.05, 2.7)], LAMP)
        box((0.74, 0.74, 0.12), (s * 6.4, yp, 5.64), GOLD, 0)
        box((0.46, 0.46, 0.16), (s * 6.4, yp, 5.76), GREEND, 0)
        solid((0.95, 0.95, 4.2), (s * 6.4, yp, 3.7))
        anchor("light", (s * 6.4, yp - 0.8, 4.2))
        # Estendards entre aletes, a les ales
        with_ = s * (XC + 2.63)
        sheet(lambda a, b, u=with_: place("s", u - 0.55 + 1.1 * a, -Y0 - 1.4 + 0.42 + 0.05 * b * sin(a * 9), 8.7 - 5.2 * b), 6, 8, 0.025, BANNER)
        bar(place("s", with_ - 0.66, -Y0 - 0.98, 8.74), place("s", with_ + 0.66, -Y0 - 0.98, 8.74), 0.08, 0.08, GOLD, 0)
        for q in (-0.4, 0.4):
            bar(place("s", with_ + q, -Y0 - 1.45, 8.74), place("s", with_ + q, -Y0 - 0.98, 8.74), 0.05, 0.05, GREEND, 0)
        emblem_cde("s", with_, -Y0 - 0.95, 7.55, 0.40, WHITE, 0.05)
    # Dors del cos central: aletes i gelosies de ventilació de la sala
    yb = Y1 - 2.5
    many("n", [(-XC + 0.5 + (2 * XC - 1.0) * i / 8, yb + 0.12, (HW + 0.9 + HC - 0.6) / 2, 0.45, 0.28, HC - HW - 1.5) for i in range(9)], ALAB)
    for i in range(8):
        u = -XC + 0.5 + (2 * XC - 1.0) * (i + 0.5) / 8
        f("n", u, yb + 0.01, 11.55, 1.1, 0.06, 1.7, GREEND, 0.0)
        slats("n", [(u, yb + 0.07, 10.85 + 0.20 * k, 1.1, 0.10, 0.07) for k in range(8)], GREEN)
    f("n", 0, yb + 2.5 + 0.20, HW + 0.21, 2 * XW, 0.05, 0.08, GOLD, 0.0)
    # Darrere: porta de servei, desguassos i cos de l'hemicicle a la coberta
    steel_door("n", 0.0, Y1 + 0.1, 1.2, 2.3, B, "1")
    for i in range(8):
        box((1.6, 0.30, B - 0.17 * i), (0.0, Y1 + 0.45 + 0.30 * (i + 0.5), (B - 0.17 * i) / 2), CON, 0)
        solid((1.6, 0.30, B - 0.17 * i), (0.0, Y1 + 0.45 + 0.30 * (i + 0.5), (B - 0.17 * i) / 2))
    bulkhead("n", 0.0, Y1 - 0.01, B + 2.75, 0.6)
    inventory_plate("n", 1.33, Y1 + 0.17, B + 1.7, "CE-0001", 0.10)


@asset("ZGZ_MagatzemRacions", "Magatzem de racions", "edifici", "zaragoza", budget=15000)
def magatzem_racions():
    """Magatzem de 18 × 11 m amb moll de càrrega a 1,1 m, tres portes numerades, finestreta de cartilles i dues sitges."""
    X, Y0, Y1, H, D = 7.0, -3.2, 5.5, 7.2, 1.10
    cs = (-4.6, -0.9, 2.8)
    hi = [rect_hole(-6.0 + 2.0 * i, 5.35, 1.5, 0.9) for i in range(7)]
    shell(-X, X, Y0, Y1, H, {"s": [rect_hole(c, D, 2.6, 3.0) for c in cs] + [rect_hole(5.75, D + 0.95, 1.2, 1.1)] + hi, "n": hi + [rect_hole(3.4, 0, 1.05, 2.15)], "e": [rect_hole(-1.5 + 2.6 * i, 5.35, 1.5, 0.9) for i in range(3)], "w": [rect_hole(-1.5 + 2.6 * i, 5.35, 1.5, 0.9) for i in range(3)]}, t=0.35, mat=ARAG)
    for face, us, o in (("s", [q[0] for q in hi], -Y0), ("n", [q[0] for q in hi], Y1), ("e", [-1.5, 1.1, 3.7], X), ("w", [-1.5, 1.1, 3.7], X)):
        for u in us:
            pane(face, u, 5.8, 1.5, 0.9, o - 0.16, 3, 1, GREEN)
        w, c = (2 * X, 0) if face in "sn" else (Y1 - Y0, (Y0 + Y1) / 2)
        ex = 0.10 if face in "sn" else 0
        for z, h, g in ((5.25, 0.18, 0.07), (6.36, 0.18, 0.07), (H - 0.12, 0.34, 0.10)):
            f(face, c, o + g / 2 - 0.02, z, w + 2 * ex, g + 0.06, h, CON, 0.0)
        if face != "s":
            f(face, c, o + 0.02, 0.55, w + ex, 0.10, 1.1, CON, 0.0)
        m = round(w / 2.33)
        many(face, [(c - w / 2 + 0.17 + (w - 0.34) * i / m, o + 0.05, H / 2, 0.34, 0.16, H - 0.3) for i in range(m + 1) if not (face == "s" and (i != 0 and i != m))], ARAG)
    # Coberta de dues aigües baixes amb lluernari i ventiladors
    ym, zr = (Y0 + Y1) / 2, H + 1.35
    for a, b in ((Y0 - 0.55, ym), (Y1 + 0.35, ym)):
        za = H + 0.05 if a > 0 else H + 0.02
        obj = add(loft([[(x, a, za), (x, b, zr), (x, b, zr - 0.12), (x, a, za - 0.12)] for x in (-X - 0.35, X + 0.35)], "Vessant", ZN))
        obj.name = "Vessant"
        for i in range(19):
            x = -X - 0.2 + (2 * X + 0.4) * i / 18
            add(bar3((x, a, za + 0.03), (x, b, zr + 0.03), 0.05, 0.06, GREEND, 0.0))
    for face in "ew":
        add(flat(face, [(Y0, H - 0.1), (Y1, H - 0.1), (ym, zr - 0.1)], X - 0.35, X, ARAG))
        number_tag(face, ym, X + 0.0, H + 0.45, "3", 0.55, GREEN)
    box((2 * X - 2.0, 1.2, 0.5), (0, ym, zr + 0.12), GREEND, 0)
    box((2 * X - 1.6, 1.6, 0.10), (0, ym, zr + 0.42), ZN, 0)
    for x in (-4.5, 0, 4.5):
        turn([(0.30, 0), (0.30, 0.5), (0.45, 0.55), (0.45, 0.62), (0.25, 0.85), (0, 0.9)], ZINC, (x, ym, zr + 0.45), segs=12, angle=35)
    solid((2 * X, Y1 - Y0, 1.6), (0, ym, H + 0.7))
    # Moll amb topalls, escala i marquesina
    yd = Y0 - 2.3
    box((2 * X, 2.3, D), (0, Y0 - 1.15, D / 2), CON, 0)
    solid((2 * X, 2.3, D), (0, Y0 - 1.15, D / 2))
    f("s", 0, -yd + 0.0, D - 0.08, 2 * X, 0.08, 0.18, GREEND, 0.0)
    many("s", [(-X + 0.35 + 0.7 * i, -yd + 0.045, D - 0.08, 0.35, 0.02, 0.14) for i in range(20)], ORANGE)
    for c in cs:
        for s in (-1, 1):
            f("s", c + s * 1.1, -yd + 0.12, 0.62, 0.26, 0.20, 0.55, DARK, 0.02)
    for i in range(6):
        h = D - 0.183 * (i + 1) + 0.0
        if h > 0.05:
            box((0.30, 2.0, h), (X + 0.15 + 0.30 * i, Y0 - 1.15, h / 2), CON, 0)
            solid((0.30, 2.0, h), (X + 0.15 + 0.30 * i, Y0 - 1.15, h / 2))
    guard([(X - 0.05, yd + 0.05), (4.7, yd + 0.05)], D, GREEN, step=1.2)
    box((2 * X + 0.4, 2.9, 0.14), (0, Y0 - 1.35, D + 3.72), CON, 0)
    f("s", 0, -Y0 + 2.80, D + 3.72, 2 * X + 0.4, 0.06, 0.32, GREEN, 0.0)
    solid((2 * X + 0.4, 2.9, 0.2), (0, Y0 - 1.35, D + 3.72))
    for x in (-X + 0.1, -2.75, 0.95, X - 0.1):
        add(bar3((x, Y0 - 2.5, D + 3.78), (x, Y0 + 0.05, H - 0.35), 0.06, 0.06, GREEND, 0.0))
        box((0.12, 2.8, 0.16), (x, Y0 - 1.35, D + 3.58), GREEN, 0)
    f("s", -0.9, -Y0 + 2.62, D + 4.16, 8.6, 0.10, 0.80, GREEN, 0.0)
    words("s", -0.4, -Y0 + 2.67, D + 4.03, "ALMACÉN DE RACIONES 3", 0.39, WHITE, 0.03)
    emblem_cde("s", -4.45, -Y0 + 2.67, D + 4.20, 0.26, WHITE, 0.03)
    # Portes: una de tancada, una a mitges i una d'oberta que deixa veure sacs
    for i, (c, up) in enumerate(zip(cs, (0.0, 0.42, 0.88))):
        roller("s", c, -Y0 - 0.22, D, 2.6, 3.0, up, GREEN, str(i + 1) if up < 0.5 else None)
        for s in (-1, 1):
            f("s", c + s * 1.36, -Y0 + 0.03, D + 1.5, 0.14, 0.14, 3.0, GREEND, 0.0)
        f("s", c, -Y0 + 0.04, D + 3.10, 2.9, 0.18, 0.24, GREEND, 0.0)
        bulkhead("s", c, -Y0 + 0.12, D + 3.10, 0.5)
        solid((2.6, 0.2, 3.0 * (1 - up)), (c, Y0 + 0.2, D + 3.0 - 1.5 * (1 - up)))
        solid((2.6, 0.3, 3.0), (c, Y0 + 2.4, D + 1.5))
    box((2 * X - 0.8, 2.6, 0.1), (0, Y0 + 1.6, D - 0.03), CON, 0)
    box((2 * X - 0.8, 0.1, 5.0), (0, Y0 + 2.85, 2.6), DARK, 0)
    bags(2.2, Y0 + 1.35, D, 3, 5, 0.0)
    bags(3.5, Y0 + 1.9, D, 3, 4, 0.0)
    for k in range(4):
        ration_box(-0.6 + (0.05 if k % 2 else 0), Y0 + 1.1, D + 0.02 + 0.345 * k, 0.04 * k, "12")
        ration_box(-1.5, Y0 + 1.2, D + 0.02 + 0.345 * k, 0.0, "12")
    # Gènere al moll, bàscula i finestreta de cartilles
    bags(-5.9, Y0 - 0.85, D, 3, 3, 0.0)
    for k, (dx, dz) in enumerate(((0, 0), (0.64, 0), (0.32, 0.34))):
        ration_box(0.62 + dx, Y0 - 0.45, D + dz, 0.03 * k, ("7", "7", "12")[k])
    solid((1.3, 1.2, 0.7), (-5.9, Y0 - 0.85, D + 0.35))
    f("s", 5.75, -Y0 - 0.20, D + 1.5, 1.2, 0.03, 1.1, DARK, 0.0)
    pane("s", 5.75, D + 1.78, 1.2, 0.54, -Y0 - 0.12, 2, 1, GREEN)
    f("s", 5.75, -Y0 + 0.14, D + 0.92, 1.5, 0.55, 0.07, ALAB, 0.0)
    f("s", 5.75, -Y0 + 0.04, D + 2.34, 1.5, 0.08, 0.34, GREEN, 0.0)
    words("s", 5.75, -Y0 + 0.08, D + 2.25, "CARTILLAS", 0.19, WHITE)
    anchor("npc", (5.75, Y0 - 0.9, D), 180)
    anchor("door", (cs[2], Y0, D), 0, 2.6, 2.6)
    steel_door("n", 3.4, Y1, 1.05, 2.15, 0, "S")
    # Sitges de gra amb escala i canonada
    for k, y in enumerate((0.0, 3.2)):
        x = -X - 1.55
        turn([(0, 1.5), (0.35, 1.5), (1.35, 2.7), (1.35, 7.6), (1.42, 7.66), (1.42, 7.78), (0.35, 8.55), (0.35, 8.8), (0, 8.8)], GREEN, (x, y, 0), segs=18, angle=30)
        for z in (3.8, 5.0, 6.2, 7.3):
            turn([(1.34, -0.05), (1.40, 0.0), (1.34, 0.05)], GREEND, (x, y, z), segs=18, angle=30)
        for a in range(4):
            t = pi / 4 + a * pi / 2
            box((0.16, 0.16, 3.0), (x + 1.2 * cos(t), y + 1.2 * sin(t), 1.5), GREEND, 0)
        box((0.5, 0.5, 0.35), (x, y, 1.40), GREEND, 0)
        solid((2.4, 2.4, 8.6), (x, y, 4.3))
        m = len(P)
        words("s", 0, 0, 5.35, "T%d" % (k + 1), 0.62, WHITE, 0.02)
        wrap(P[m:], 1.36, x, y, -0.5 if k == 0 else -pi / 2, 0.2)
        pipe([(x, y, 8.7), (x, y, 9.1), (x + 1.2, y, 9.1), (-X + 0.8, y, H + 0.9)], 0.11, GREEND, 0.25, 10, 3)
    ladder("s", -X - 1.55, 1.33, 0.3, 7.9, 0.42, GREEND)
    many("s", [(-X - 1.55 + q * 0.21, 1.40, z, 0.05, 0.20, 0.05) for q in (-1, 1) for z in (3.8, 5.0, 6.2, 7.3)], GREEND)
    anchor("climb", (-X - 1.55, -1.7, 0), 0, 0.42, 7.6)
    inventory_plate("s", 5.75, -Y0, 4.1, "CE-0310", 0.09)
