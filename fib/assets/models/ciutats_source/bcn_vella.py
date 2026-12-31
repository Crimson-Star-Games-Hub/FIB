"""Barcelona, Ciutat Vella: carreró i casa gòtics i mercat de ferro."""
from bcn_parts import *  # noqa: F401,F403
from bcn_parts import STRING
from kit_arrabal_mercado import crate
from math import atan2

TILE, STONE_G, METAL_B, OCRE_ = "MAT_RoofTile", "MAT_KcLimestoneDark", "MAT_KcMetalBlue", "MAT_KcTarpOrange"


def coronella(face, u, z0, n, w, h, o, mat=PALE, kind="apuntat", r=0.045, deep=0.34, glass=DARKG):
    """Finestra gòtica de `n` arquets sobre columnetes. Feu abans el forat: `rect_hole(u, z0, n * w, h)`."""
    W, zs = n * w, z0 + h - w * (0.95 if kind == "apuntat" else 0.62)
    f(face, u, o - deep, z0 + h / 2, W, 0.03, h, glass, 0.0)
    f(face, u, o + 0.02, z0 - 0.08, W + 0.36, 0.30, 0.16, mat, 0.0)
    for i in range(n):
        c = u - W / 2 + w * (i + 0.5)
        arch_panel(face, c, zs - 0.02, w, z0 + h - zs + 0.02, zs, kind, o - 0.20, o - 0.02, mat, inner=w - 0.10, n=8)
    for i in range(1, n):
        x, y, _ = place(face, u - W / 2 + w * i, o - 0.11, 0)
        turn([(r * 1.7, 0), (r * 1.7, 0.05), (r, 0.10), (r, zs - z0 - 0.18), (r * 1.9, zs - z0 - 0.02), (r * 1.9, zs - z0 + 0.03)], mat, (x, y, z0), segs=7, angle=40)
    # Guardapols
    boxes(face, [(u, o + 0.03, z0 + h + 0.07, W + 0.40, 0.12, 0.12)] + [(u + s * (W / 2 + 0.14), o + 0.03, z0 + h - 0.16, 0.12, 0.12, 0.40) for s in (-1, 1)], mat)


def dovelles(face, u, o, w, zs, r_out=0.75, n=11, mat=MONT):
    """Portal rodó de dovelles llargues, el de les cases bones de la Barcelona medieval."""
    for i in range(n):
        a0, a1 = pi * (i + 0.02) / n, pi * (i + 0.98) / n
        k = r_out + (0.06 if i % 2 else 0.0)
        pts = [(u + (w / 2 + g) * cos(t), zs + (w / 2 + g) * sin(t)) for t, g in ((a0, 0), (a0, k), ((a0 + a1) / 2, k + 0.01), (a1, k), (a1, 0), ((a0 + a1) / 2, -0.01))]
        add(flat(face, pts, o - 0.05, o + 0.05, mat, "Dovella"))
    for s in (-1, 1):
        boxes(face, [(u + s * (w / 2 + 0.26), o + 0.0, zs * (k + 0.5) / 4, 0.52, 0.09, zs / 4 - 0.02) for k in range(4)], mat)


def spaced(a, b, step=0.42):
    n = round((b - a) / step)
    return [a + (b - a) * (i + 0.5) / n for i in range(n)]


def cobertores(rows, mat=TILE):
    """Filades de teules cobertores, de baix a dalt del vessant."""
    bars([[p, q] for p, q in rows], 0.24, mat, 0.13, caps=True, sides=3)


def tile_roof(x0, x1, y0, y1, z, rise, over=0.35, axis="x", mat=TILE, t=0.12):
    """Teulada de dues aigües; el carener va al llarg de `axis`."""
    if axis == "y":
        m = (x0 + x1) / 2
        prof = [(x0 - over, z - over * rise / (m - x0)), (m, z + rise), (x1 + over, z - over * rise / (m - x0))]
        for (a, za), (b, zb) in zip(prof, prof[1:]):
            add(loft([[(a, y, za), (b, y, zb), (b, y, zb + t), (a, y, za + t)] for y in (y0 - over, y1 + over)], "Teulada", mat))
        bars([[(m, y0 - over, z + rise + t), (m, y1 + over, z + rise + t)]], 0.22, mat, 0.12)
        cobertores([(Vector((a, y, za + t)), Vector((b, y, zb + t))) for (a, za), (b, zb) in zip(prof, prof[1:]) for y in spaced(y0 - over, y1 + over)], mat)
    else:
        m = (y0 + y1) / 2
        prof = [(y0 - over, z - over * rise / (m - y0)), (m, z + rise), (y1 + over, z - over * rise / (m - y0))]
        for (a, za), (b, zb) in zip(prof, prof[1:]):
            add(loft([[(x, a, za), (x, b, zb), (x, b, zb + t), (x, a, za + t)] for x in (x0 - over, x1 + over)], "Teulada", mat))
        bars([[(x0 - over, m, z + rise + t), (x1 + over, m, z + rise + t)]], 0.22, mat, 0.12)
        cobertores([(Vector((x, a, za + t)), Vector((x, b, zb + t))) for (a, za), (b, zb) in zip(prof, prof[1:]) for x in spaced(x0 - over, x1 + over)], mat)


@asset("BCN_CarreroGotic", "Carreró gòtic amb arc", "modul", "barcelona", budget=15000)
def carrero():
    """9 m d'ample × 8 de fons i 10,5 d'alt, repetible en Y: dues cases i un pas de 2,8 m, amb un pont cobert de traceria."""
    g, H = 1.4, 9.6
    for s in (-1, 1):
        inner = "e" if s < 0 else "w"
        h = H + (0.6 if s > 0 else 0.0)
        cx = s * (g + 1.55)
        # Portes i finestres del carreró: (centre al llarg, base, ample, alt)
        ops = [(-2.4 * s, 0, 1.25, 2.5), (1.5 * s, 1.2, 1.0, 1.3), (-2.6 * s, 4.3, 0.95, 1.5), (2.6 * s, 4.3, 0.95, 1.5), (-2.6 * s, 7.2, 0.8, 1.1), (2.6 * s, 7.2, 0.8, 1.1)]
        add(wall(inner, -4, 4, 0, h, -g - 0.4, -g, MONT, [rect_hole(*q) for q in ops], None, 0.0))
        add(L.box((2.7, 7.99, h - 0.02), (s * (g + 0.4 + 1.35), 0, h / 2), mat_name=MONT if s < 0 else "MAT_KcScoCream", bevel=0.0))
        solid((3.1, 8, h), (cx, 0, h / 2))
        for i, (u, z, w, hh) in enumerate(ops):
            if i == 0:
                f(inner, u, -g - 0.32, hh / 2, w, 0.05, hh, JOINERY, 0.0)
                boxes(inner, [(u + q * w / 4, -g - 0.28, hh * k, w / 2 - 0.14, 0.04, hh * 0.38) for q in (-1, 1) for k in (0.27, 0.73)], JOINERY)
                boxes(inner, [(u + q * (w / 2 + 0.16), -g + 0.01, hh * (k + 0.5) / 4, 0.32, 0.08, hh / 4 - 0.02) for q in (-1, 1) for k in range(4)] + [(u, -g + 0.02, hh + 0.20, w + 0.75, 0.10, 0.40)], PALE)
                anchor("door", place(inner, u, -g, 0), 90 if s < 0 else -90, w, hh)
            else:
                hole = rect_hole(u, z, w, hh)
                opening(inner, hole, -g, "reixa" if i == 1 else ("porticons" if (i + s) % 3 else ""), 0.0, 2, 2, sill=None, glass=DARKG)
                boxes(inner, [(u, -g + 0.03, z - 0.07, w + 0.24, 0.16, 0.13), (u, -g + 0.02, z + hh + 0.13, w + 0.40, 0.08, 0.26)], PALE)
        # Cares al carrer: davant i darrere
        for face in "sn":
            u = cx if face == "s" else -cx
            for z, ww, hh in ((4.4, 1.0, 1.6), (7.3, 0.9, 1.1)):
                f(face, u, 4.01, z + hh / 2, ww, 0.05, hh, DARKG, 0.0)
                boxes(face, [(u + q * (ww / 2 + 0.10), 4.03, z + hh / 2, 0.20, 0.12, hh) for q in (-1, 1)] + [(u, 4.05, z + hh + 0.12, ww + 0.5, 0.16, 0.24), (u, 4.06, z - 0.07, ww + 0.4, 0.22, 0.14), (u, 4.03, z + hh / 2, 0.07, 0.07, hh), (u, 4.03, z + hh * 0.55, ww, 0.07, 0.06)], PALE)
            f(face, u, 4.01, 1.45, 1.5, 0.05, 2.2, JOINERY if face == "s" else SHEET, 0.0)
            boxes(face, [(u + q * 0.85, 4.03, 1.3, 0.24, 0.13, 2.6) for q in (-1, 1)] + [(u, 4.05, 2.72, 2.1, 0.17, 0.30)], PALE)
        carreus("s", s * g, 4.0, 0.3, h - 0.3, s, PALE, 0.55, 0.62, 0.36, 0.07)
        # Teulada d'una aigua amb ràfec de fusta
        zz = h + 0.05
        prof = [(s * (g - 0.55), zz), (s * (g + 3.1), zz + 1.0)]
        add(loft([[(prof[0][0], y, prof[0][1]), (prof[1][0], y, prof[1][1]), (prof[1][0], y, prof[1][1] + 0.12), (prof[0][0], y, prof[0][1] + 0.12)] for y in (-4.25, 4.25)], "Teulada", TILE))
        cobertores([(Vector((prof[0][0], y, prof[0][1] + 0.12)), Vector((prof[1][0], y, prof[1][1] + 0.12))) for y in spaced(-4.25, 4.25)])
        bars([[(prof[1][0], -4.25, prof[1][1] + 0.12), (prof[1][0], 4.25, prof[1][1] + 0.12)]], 0.24, TILE, 0.14, caps=True)
        # Mitgera de fora: arrencada de l'antiga casa veïna
        side = "w" if s < 0 else "e"
        boxes(side, [(0, g + 3.11, z, 7.6, 0.12, 0.16) for z in (3.7, 6.7)], PALE)
        patch(side, 1.8 * s, g + 3.1, 2.1, 2.6, 2.4, 3 + s, RUIN)
        patch(side, -1.9 * s, g + 3.1, 5.2, 2.0, 1.7, 6 + s, RUIN)
        f(side, -1.6 * s, g + 3.12, 7.9, 0.9, 0.08, 1.2, DARKG, 0.0)
        boxes(side, [(-1.6 * s + q * 0.55, g + 3.12, 7.9, 0.2, 0.14, 1.2) for q in (-1, 1)] + [(-1.6 * s, g + 3.13, 8.6, 1.5, 0.16, 0.2), (-1.6 * s, g + 3.14, 7.24, 1.5, 0.2, 0.13)], PALE)
        add(loft([[(s * g, y, h - 0.05), (s * (g + 3.05), y, h - 0.05), (s * (g + 3.05), y, zz + 0.98), (s * g, y, zz + 0.12)] for y in (-3.98, 3.98)], "Gablet", MONT))
        bars([[(s * (g + 0.2), y, zz + 0.07), (s * (g - 0.50), y, zz - 0.07)] for y in (-3.6 + 0.8 * k for k in range(10))], 0.12, TIMBER, caps=True)
    # Pont cobert: arc escarser, traceria a les dues cares i pinacles
    yb, zb = 1.05, 3.55
    curve = [(-g - 0.02, zb - 0.55)] + [(-g * cos(pi * i / 12), zb - 0.55 + 0.62 * sin(pi * i / 12)) for i in range(1, 12)] + [(g + 0.02, zb - 0.55)]
    add(loft([[(x, y, z) for x, z in curve + [(g + 0.02, zb + 0.55), (-g - 0.02, zb + 0.55)]] for y in (-yb, yb)], "Volta", PALE))
    add(loft([[(x, y, z) for x, z in [(-g - 0.02, zb + 2.75), (g + 0.02, zb + 2.75), (g + 0.02, zb + 2.95), (0, zb + 3.75), (-g - 0.02, zb + 2.95)]] for y in (-yb - 0.02, yb + 0.02)], "Coberta", PALE))
    f("s", 0, 0, zb + 1.7, 2 * g, 0.05, 2.3, DARK, 0.0)
    for face in "sn":
        for i in range(3):
            c = (i - 1) * 0.90
            arch_panel(face, c, zb + 1.75, 0.90, 1.02, zb + 1.85, "lobulat" if i == 1 else "apuntat", yb - 0.16, yb, PALE, inner=0.74, n=8)

        for u in (-1.35, -0.45, 0.45, 1.35):
            x, y, _ = place(face, u, yb - 0.09, 0)
            turn([(0.085, 0), (0.085, 0.05), (0.05, 0.10), (0.05, 1.05), (0.09, 1.20), (0.09, 1.28)], PALE, (x, y, zb + 0.56), segs=7, angle=40)
        for i in range(6):
            u = -1.15 + 0.46 * i
            f(face, u, yb + 0.01, zb + 0.22, 0.34, 0.06, 0.44, STONE_G, 0.0)
        boxes(face, [(0, yb + 0.05, z, 2 * g, 0.16, 0.10) for z in (zb - 0.04, zb + 0.50, zb + 2.78)], PALE)
        for u in (-1.18, 0.0, 1.18):
            x, y, _ = place(face, u, yb, 0)
            zt = zb + (3.65 if u == 0 else 2.98)
            turn([(0.12, 0), (0.12, 0.25), (0.17, 0.30), (0.03, 0.95), (0.08, 1.0), (0, 1.1)], PALE, (x, y, zt), segs=4, angle=20)
    solid((2 * g, 2 * yb, 3.6), (0, 0, zb + 1.75))
    # Terra de llosa amb regueró
    boxes("s", [(-0.80, 0, 0.0, 1.2, 8, 0.10), (0.80, 0, 0.0, 1.2, 8, 0.10)], "MAT_KcCobble")
    f("s", 0, 0, -0.01, 0.44, 8, 0.06, STONE_G, 0.0)
    solid((2.8, 8, 0.10), (0, 0, 0.0))
    # Vida: taverna, fanals, roba, cables, bidó i fornícula

    bars([[(g - 0.02, -2.9, 3.35), (g - 0.95, -2.9, 3.35)], [(g - 0.02, -2.9, 3.05), (g - 0.55, -2.9, 3.33)]], 0.035, FERRO)
    f("s", g - 0.58, 2.9, 3.02, 0.72, 0.05, 0.50, JOINERY, 0.0)
    boxes("s", [(g - 0.58 + q * 0.28, 2.9, 3.30, 0.02, 0.02, 0.10) for q in (-1, 1)], FERRO)
    text("VI", (g - 0.58, -2.945, 2.92), 0.24, CREAM, 0.04, res=1)
    text("VI", (g - 0.58, -2.855, 2.92), 0.24, CREAM, 0.04, (pi / 2, 0, pi), res=1)
    anchor("sign", (g - 0.58, -3.0, 3.0))
    wall_lamp("e", 0.2, -g, 3.0, FERRO)
    wall_lamp("w", 3.3, -g, 3.0, FERRO)
    for y, z, k in ((-3.2, 6.6, 0), (2.4, 6.9, 1), (3.3, 5.2, 2)):
        bars([[(-g, y, z), (g, y, z + 0.1)]], 0.014, DARK)
        for i in range(3):
            c = -0.85 + 0.82 * i
            m = ("MAT_KcClothWhite", CLOTH, SAND)[(i + k) % 3]
            sheet(lambda a, b: Vector((c + (a - 0.5) * 0.58, y + 0.03 * sin(a * 9 + i) * b, z + 0.05 + 0.03 * i - (0.75 + 0.15 * (i % 2)) * b)), 6, 2, 0.008, m)
    f("e", 3.2, -g + 0.02, 3.15, 0.62, 0.12, 1.05, PALE, 0.0)
    robed((-g + 0.17, 3.2, 2.72), pi / 2, 0.42, PALE, 380, False)
    f("e", 3.2, -g + 0.12, 2.66, 0.55, 0.34, 0.12, PALE, 0.0)
    for x, y, z in ((-g + 0.35, 0.9, 0.05), (-g + 0.38, 1.6, 0.05)):
        turn([(0.20, 0), (0.27, 0.22), (0.29, 0.42), (0.27, 0.62), (0.20, 0.84), (0.17, 0.84), (0.17, 0.80), (0, 0.80)], PLANK, (x, y, z), segs=10, angle=40)
        for q in (0.16, 0.62):
            turn([(0.262, 0), (0.275, 0), (0.275, 0.05), (0.262, 0.05)], RUST, (x, y, z + q), segs=10)
        solid((0.55, 0.55, 0.85), (x, y, 0.45))

    anchor("npc", (0.5, -1.6, 0.05))


@asset("BCN_CasaGotica", "Casa gòtica amb torre", "edifici", "barcelona", budget=15000)
def casa_gotica():
    """10 × 9 m; la casa fa 10,5 m i la torre 16. Portal de dovelles, finestres coronelles i galeria sota teulada. Porta al davant i porta falsa al darrere."""
    W, D, H = 5.0, 4.5, 8.0
    win1 = rect_hole(-2.9, 4.55, 1.65, 1.75), rect_hole(0.6, 4.55, 1.65, 1.75)
    add(wall("s", -W, W, 0, H, D - 0.5, D, MONT, [rect_hole(-0.9, 0, 2.3, 3.5), rect_hole(-3.9, 1.6, 0.7, 1.0), *win1], None, 0.0))
    add(wall("n", -W, W, 0, H, D - 0.5, D, MONT, [rect_hole(2.4, 0, 1.3, 2.4), rect_hole(-1.2, 4.55, 1.1, 1.7), rect_hole(2.4, 4.55, 1.1, 1.7), rect_hole(-1.2, 1.3, 0.9, 1.1)], None, 0.0))
    for face in "ew":
        add(wall(face, -D + 0.5, D - 0.5, 0, H, W - 0.5, W, MONT, [rect_hole(1.6, 4.55, 1.1, 1.7), rect_hole(-1.6, 4.55, 1.1, 1.7), rect_hole(0.0, 1.5, 0.8, 1.1)], None, 0.0))
    add(L.box((2 * W - 0.9, 2 * D - 0.9, 0.2), (0, 0, H - 0.1), mat_name=PLANK, bevel=0.0))
    solid((2 * W, 2 * D, H), (0, 0, H / 2))
    # Portal
    f("s", -0.9, D - 0.40, 1.75, 2.3, 0.05, 3.5, JOINERY, 0.0)
    boxes("s", [(-0.9 + 0.23 * (i - 4.5), D - 0.36, 1.75, 0.20, 0.03, 3.5) for i in range(10)], JOINERY)
    boxes("s", [(-0.9, D - 0.33, z, 2.2, 0.02, 0.09) for z in (0.5, 1.5, 2.4)], FERRO)
    c = arch_panel("s", -0.9, 2.33, 2.3, 1.17, 2.34, "mig", D - 0.45, D - 0.01, MONT, n=12)
    dovelles("s", -0.9, D, 2.24, 2.34, 0.95, 13, PALE)
    anchor("door", (-0.9, -D, 0), 0, 2.2, 2.4)
    # Finestres
    for u in (-2.9, 0.6):
        coronella("s", u, 4.55, 3, 0.55, 1.75, D)
    opening("s", rect_hole(-3.9, 1.6, 0.7, 1.0), D, "reixa", sill=None, glass=DARKG)
    boxes("s", [(-3.9 + q * 0.43, D + 0.02, 2.1, 0.16, 0.14, 1.0) for q in (-1, 1)] + [(-3.9, D + 0.03, z, 1.2, 0.16, 0.16) for z in (1.52, 2.68)], PALE)
    for face, o, spots in (("n", D, ((-1.2, 4.55, 1.1, 1.7), (2.4, 4.55, 1.1, 1.7))), ("e", W, ((1.6, 4.55, 1.1, 1.7), (-1.6, 4.55, 1.1, 1.7))), ("w", W, ((1.6, 4.55, 1.1, 1.7), (-1.6, 4.55, 1.1, 1.7)))):
        for u, z, w, h in spots:
            coronella(face, u, z, 2, 0.55, 1.7, o)
    opening("n", rect_hole(-1.2, 1.3, 0.9, 1.1), D, "reixa", sill=PALE, glass=DARKG)
    doorway("n", 2.4, D, 1.3, 2.4, surround=PALE)
    for face in "ew":
        opening(face, rect_hole(0.0, 1.5, 0.8, 1.1), W, "reixa", sill=PALE, glass=DARKG)
    for s in (-1, 1):
        carreus("s", s * W, D, 0.3, H - 0.1, -s, PALE, 0.52, 0.66, 0.40, 0.08)
        carreus("n", s * W, D, 0.3, H - 0.1, -s, PALE, 0.52, 0.66, 0.40, 0.08)
    for face, a, o in (("s", W, D), ("n", W, D), ("e", D, W), ("w", D, W)):
        moulding(face, -a, a, o, 4.1, STRING, PALE)
        moulding(face, -a - 0.1, a + 0.1, o, H - 0.12, ((0.03, 0.0), (0.14, 0.08), (0.14, 0.20), (0.0, 0.24)), PALE)
    # Galeria oberta sota la teulada (a la dreta hi puja la torre)
    zg, zt = H + 0.12, 10.1
    for face, a, o, n in (("s", W, D, 11), ("n", W, D, 11), ("w", D, W, 9), ("e", D, W, 9)):
        f(face, 0, o - 0.20, zg + 0.36, 2 * a - (0.0 if face in "sn" else 0.8), 0.36, 0.72, MONT, 0.0)
        for i in range(n):
            u = -a + 0.24 + (2 * a - 0.48) * i / (n - 1)
            x, y, _ = place(face, u, o - 0.20, 0)
            if face in "ew" and i in (0, n - 1):
                continue
            turn([(0.13, 0), (0.13, 0.08), (0.08, 0.16), (0.08, 0.98), (0.15, 1.10), (0.15, 1.18)], PALE, (x, y, zg + 0.70), segs=8, angle=40)
        f(face, 0, o - 0.20, zt - 0.10, 2 * a, 0.26, 0.26, TIMBER, 0.0)
    f("s", 0, 0, zg + 1.0, 2 * W - 2.6, 2 * D - 2.6, 1.95, "MAT_KcScoCream", 0.0)
    tile_roof(-W, W, -D, D, zt + 0.05, 1.55, 0.65, "x")
    for s in (-1, 1):
        add(prism_x_tri(s * (W - 0.12), D, zt, 1.6, MONT))
        bars([[(-W + 0.4 + 0.76 * k, s * (D - 0.3), zt + 0.06), (-W + 0.4 + 0.76 * k, s * (D + 0.60), zt - 0.17)] for k in range(13)], 0.12, TIMBER, caps=True)
    solid((2 * W, 2 * D, 2.4), (0, 0, 9.2))
    # Torre quadrada amb merlets i finestra coronella
    tx, ty, r, top = 3.2, 1.3, 1.75, 14.6
    add(L.box((2 * r, 2 * r, top - H), (tx, ty, (top + H) / 2), mat_name=MONT, bevel=0.0))
    with group((tx, ty, 0)):
        for face in "snew":
            for d in (-0.32, 0.32):
                f(face, d, r + 0.005, 13.05, 0.46, 0.05, 1.15, DARK, 0.0)
                arch_panel(face, d, 13.35, 0.62, 0.50, 13.38, "apuntat", r - 0.02, r + 0.08, PALE, inner=0.48, n=8)
            boxes(face, [(d, r + 0.05, 13.0, 0.10, 0.11, 0.85) for d in (-0.62, 0.0, 0.62)] + [(0, r + 0.08, 12.44, 1.6, 0.20, 0.12), (0, r + 0.05, 13.90, 1.6, 0.14, 0.10)], PALE)
            boxes(face, [(u, r + 0.10, top - 0.20, 0.22, 0.26, 0.42) for u in (-1.4, -0.7, 0, 0.7, 1.4)], PALE)
            f(face, 0, r + 0.09, top + 0.22, 2 * r + 0.44, 0.26, 0.44, MONT, 0.0)
            boxes(face, [(u, r + 0.09, top + 0.72, 0.62, 0.26, 0.60) for u in (-1.63, -0.54, 0.54, 1.63)], MONT)
        f("s", 0, 0, top + 0.05, 2 * r, 2 * r, 0.1, STONE_G, 0.0)
        for u, z in ((-0.6, 11.3), (0.5, 12.0)):
            f("s", u, r + 0.005, z, 0.14, 0.05, 0.7, DARK, 0.0)
    solid((2 * r, 2 * r, top - H), (tx, ty, (top + H) / 2))
    island_pole(tx + 1.0, ty + 1.0, top + 0.1, 4.2, "lila", 1.9, 1.2, 0.5, 4)
    # Qui hi viu: tapís a la galeria, fanals, gàrgoles, figuera, roba i un banc
    island_flag("s", -1.15, D + 0.02, 8.75, 1.35, 3.2, "lila", 5)
    for u in (-2.75, 0.95):
        wall_lamp("s", u, D + 0.0, 3.0, FERRO)
    for s in (-1, 1):
        bars([[(s * (W - 0.1), -D + 0.1, H - 0.2), (s * (W + 0.35), -D - 0.35, H - 0.15), (s * (W + 0.62), -D - 0.62, H - 0.02)]], 0.28, PALE, 0.30, caps=True, taper=0.55)
    f("s", 3.2, D + 0.25, 0.42, 2.0, 0.5, 0.12, PALE, 0.0)
    boxes("s", [(3.2 + q * 0.75, D + 0.22, 0.18, 0.24, 0.42, 0.36) for q in (-1, 1)], MONT)
    solid((2.0, 0.5, 0.48), (3.2, -D - 0.25, 0.24))
    creeper("e", -2.6, W + 0.04, 0.0, 7.6, 2.2, 200, 4)
    patch("w", 0.2, W, 3.0, 1.8, 1.2, 3, RUIN)
    anchor("smoke", (-3.0, 1.0, 12.9))
    chimney(P, -3.0, 1.0, 10.9, 12.8, MONT, 0.6)


def prism_x_tri(x, d, z, rise, mat, t=0.24):
    """Capcer triangular que tanca una teulada amb el carener al llarg de X."""
    return loft([[(x + q, -d, z), (x + q, d, z), (x + q, 0, z + rise)] for q in (-t / 2, t / 2)], "Capcer", mat)


@asset("BCN_MercatBorn", "Tram de mercat de ferro", "modul", "barcelona", budget=15000)
def mercat_born():
    """16 m d'ample × 6 de fons i 13,6 d'alt, repetible en Y: nau alta de 9 m i dues naus baixes, amb persianes de lamel·les. S'hi dorm i s'hi ven."""
    y0, y1 = -3.0, 3.0
    f("s", 0, 0, 0.02, 16, 6, 0.08, "MAT_KcPanot", 0.0)
    solid((16, 6, 0.10), (0, 0, 0.01))
    zh, zl, ridge = 9.2, 4.6, 11.8
    beams, thin = [], []
    for y in (y0 + 0.12, y1 - 0.12):
        for s in (-1, 1):
            # Columnes de foneria
            for x, z1, r in ((4.5, zh, 0.17), (7.75, zl, 0.13)):
                turn([(r * 2.0, 0), (r * 2.0, 0.35), (r * 1.4, 0.50), (r, 0.62), (r * 0.95, 1.6), (r * 1.3, 1.66), (r * 1.3, 1.76), (r * 0.9, 1.84), (r * 0.8, z1 - 0.7), (r * 1.4, z1 - 0.58), (r * 0.9, z1 - 0.46), (r * 1.7, z1 - 0.06), (r * 1.7, z1)], FERRO, (s * x, y, 0.05), segs=10, angle=35)
                solid((r * 3, r * 3, z1), (s * x, y, z1 / 2))
            # Mènsules corbes amb anelles
            for x, z, dx, k in ((4.5, zh, -1, 1.7), (4.5, zl + 1.5, 1, 1.2), (7.75, zl, -1, 1.0)):
                beams.append([(s * (x + dx * k * (1 - cos(t))), y, z - k + k * sin(t)) for t in (pi / 2 * j / 6 for j in range(7))])
                ring(k * 0.16, 0.025, (s * (x + dx * k * 0.20), y, z - k * 0.22), FERRO, (pi / 2, 0, 0), 10, 4)
            # Encavallada de la nau alta i de la baixa
            beams += [[(s * 5.1, y, zh - 0.1), (0, y, ridge)], [(s * 8.0, y, zl - 0.05), (s * 4.5, y, zl + 1.5)], [(s * 7.75, y, zl), (s * 4.5, y, zl)]]
            thin += [[(s * 1.5, y, zh), (s * 1.5, y, zh + 1.88)], [(s * 3.0, y, zh), (s * 3.0, y, zh + 1.1)], [(0, y, zh), (s * 1.5, y, zh + 1.88)], [(s * 1.5, y, zh), (s * 3.0, y, zh + 1.1)], [(s * 6.1, y, zl), (s * 6.1, y, zl + 0.80)]]
        beams.append([(-4.5, y, zh), (4.5, y, zh)])
        thin.append([(0, y, zh), (0, y, ridge)])
    for s in (-1, 1):
        beams += [[(s * x, y0, z), (s * x, y1, z)] for x, z in ((4.5, zh), (4.5, zl + 1.5), (7.75, zl), (4.5, zl))]
    bars(beams, 0.13, FERRO, 0.15)
    bars(thin, 0.07, FERRO)
    slats = {FERRO: [], "MAT_KcMetalGreen": []}
    for s in (-1, 1):
        # Persianes fixes de la nau alta, amb panys caiguts
        rng = Random(5 + s)
        for bay in range(4):
            c = y0 + 0.75 + 1.5 * bay
            for k in range(13):
                if rng.random() < (0.55 if bay == (1 if s > 0 else 3) else 0.05):
                    continue
                slats["MAT_KcMetalGreen"].append((s * 4.5, -c, zl + 1.75 + 0.21 * k, 0.16, 1.42, 0.035))
            f("s", s * 4.5, -c, zh - 0.72, 0.03, 1.44, 1.1, "MAT_StainedAmber" if (bay + s) % 2 else "MAT_StainedBlue", 0.0)
        slats[FERRO] += [(s * 4.5, -(y0 + 1.5 * j), (zh + zl + 1.5) / 2, 0.08, 0.08, zh - zl - 1.5) for j in range(5)] + [(s * 4.5, 0, zh - 1.30, 0.09, 6, 0.07)]
        # Cobertes: ceràmica de colors a la nau alta, xapa i vidre a la baixa
        n = 6
        for i in range(n):
            ya, yb = y0 + 6.0 * i / n, y0 + 6.0 * (i + 1) / n
            m = ("MAT_KcScaleGreen", "MAT_KcScaleGreen", "MAT_KcScaleYellow")[i % 3]
            if not (s > 0 and i == 3):
                add(loft([[(s * 5.45, y, zh - 0.13), (0, y, ridge + 0.10), (0, y, ridge + 0.20), (s * 5.45, y, zh - 0.03)] for y in (ya, yb)], "Coberta", m))
        a = atan2(1.55, 3.5)
        for i in range(4):
            c = y0 + 0.75 + 1.5 * i
            m = (("MAT_KcCorrugatedZinc", DARKG, SHEET, "MAT_KcCorrugatedZinc"), (DARKG, "MAT_KcCorrugatedZinc", DARKG, SHEET))[s > 0][i]
            if m == DARKG:
                add(loft([[(s * 8.2, y, zl - 0.02), (s * 4.55, y, zl + 1.62), (s * 4.55, y, zl + 1.64), (s * 8.2, y, zl)] for y in (c - 0.74, c + 0.74)], "Vidre", DARKG))
                bars([[(s * 8.2, c + q, zl + 0.03), (s * 4.55, c + q, zl + 1.67)] for q in (-0.73, 0, 0.73)], 0.05, FERRO)
            else:
                with group((s * 6.375, c, zl + 0.82 + 0.012 * (i % 2)), (0, s * a, 0)):
                    with group((0, 0, 0), (pi / 2, 0, pi / 2)):
                        corrugated(1.52, 4.0, (0, 0, 0), m, pitch=0.22, amp=0.026, rows=1, bend=0.02, seed=i)
        slats["MAT_KcMetalGreen"] += [(s * 8.12, y0 + 0.15 + 0.3 * k, zl - 0.16 - 0.04 * (k % 2), 0.03, 0.26, 0.30 + 0.08 * (k % 2)) for k in range(20)]
    for m, r in slats.items():
        boxes("s", r, m)
    bars([[(0, y0, ridge + 0.17), (0, y1, ridge + 0.17)]], 0.24, FERRO, 0.10, caps=True)
    turn([(0.10, 0), (0.05, 0.3), (0.16, 0.55), (0.03, 0.8), (0.02, 1.5), (0, 1.5)], FERRO, (0, y0 + 0.12, ridge + 0.15), segs=8)
    # Altell de fusta a la nau dreta: s'hi dorm en hamaques
    boxes("s", [(4.62 + 0.36 * k, 0, 2.58, 0.34, 5.6, 0.06) for k in range(9)], PLANK)
    bars([[(x, y, 0.05), (x, y, 3.55 if x > 5 else 2.55)] for x in (4.75, 7.35) for y in (-2.6, 0.0, 2.6)] + [[(4.6, y, 2.48), (7.5, y, 2.48)] for y in (-2.6, 0.0, 2.6)], 0.13, TIMBER)
    bars([[(4.62, y0 + 0.3, 3.5), (4.62, y1 - 0.3, 3.5)], [(4.62, y0 + 0.3, 3.05), (4.62, y1 - 0.3, 3.05)]] + [[(4.62, y, 2.6), (4.62, y, 3.55)] for y in (-2.6, -0.9, 0.9, 2.6)], 0.07, TIMBER)
    solid((3.0, 5.6, 0.12), (6.1, 0, 2.56))
    ladder("w", 1.6, -4.45, 0.05, 3.5, 0.45, TIMBER)
    anchor("climb", (4.0, -1.6, 0.05))
    for i, (ya, m) in enumerate(((-2.5, OCRE_), (0.1, "MAT_KcTarpBlue"))):
        sheet(lambda u, v: Vector((6.6 + (v - 0.5) * 0.85 * sin(pi * u) ** 0.5, ya + 2.4 * u, 3.55 - 0.62 * sin(pi * u) + 0.18 * (2 * v - 1) ** 2 * sin(pi * u))), 10, 5, 0.012, m)
        bars([[(6.6, ya, 3.55), (7.33, ya - 0.05, 3.5)], [(6.6, ya + 2.4, 3.55), (7.33, ya + 2.45, 3.5)]], 0.02, ROPE)
    # Parada sota la nau esquerra i cistelles penjades de la nau alta
    f("s", -6.2, 0.6, 0.46, 0.95, 3.6, 0.84, "MAT_KcMetalGreen", 0.0)
    f("s", -6.2, 0.6, 0.91, 1.15, 3.8, 0.07, "MAT_KcPanot", 0.0)
    solid((1.15, 3.8, 0.95), (-6.2, -0.6, 0.47))
    for k in range(4):
        crate(-6.2, -2.0 + 0.95 * k, 0.945, 0.55, 0.75, 0.20, 0.0, PLANKG)
        for j in range(5):
            ball(0.11, (-6.33 + 0.26 * (j % 2), -2.24 + 0.95 * k + 0.12 * j, 1.05), ("MAT_KcScaleYellow", "MAT_KcMetalRed", "MAT_KcLeafLight")[k % 3], segs=6)
    for x, y, z in ((-2.6, -1.4, 5.4), (2.4, 1.2, 6.3), (-1.0, 1.6, 6.9)):
        bars([[(x, y, z + 0.9), (x, y, zh + 0.05)], [(x - 0.4, y, z + 0.3), (x, y, z + 0.95), (x + 0.4, y, z + 0.3)]], 0.025, STEEL)
        turn([(0, 0), (0.34, 0), (0.46, 0.42), (0.42, 0.42), (0.32, 0.05), (0, 0.05)], PLANK, (x, y, z), segs=10)
        bars([[(x, y0 + 0.12, zh + 0.05), (x, y1 - 0.12, zh + 0.05)]], 0.08, STEEL)
    for y in (-1.5, 1.5):
        bars([[(0, y, zh - 1.9), (0, y, ridge + 0.16)]], 0.022, STEEL)
        turn([(0.05, 0.26), (0.34, 0.02), (0.31, 0.02), (0, 0.18)], "MAT_KcMetalGreen", (0, y, zh - 2.15), segs=12)
        ball(0.10, (0, y, zh - 2.04), "MAT_LampWarm", segs=8)
        anchor("light", (0, y, zh - 2.3))
    f("s", 0, 2.92, zh - 0.02, 5.2, 0.08, 0.62, "MAT_KcMetalGreen", 0.0)
    text("MERCAT", (0, -2.985, zh - 0.23), 0.42, CREAM, 0.05, res=1, squeeze=1.3)
    anchor("sign", (0, -3.1, zh))
    island_flag("s", -4.5, 2.98, zl + 1.2, 1.2, 3.0, "verd", 3)
    island_flag("s", 4.5, 2.98, zl + 1.2, 1.2, 3.0, "verd", 5)
    anchor("npc", (-4.9, -0.6, 0.06), 90)
    anchor("npc", (5.6, 0.0, 2.62))
