"""Barcelona, el port: bloc de pescadors i magatzem amb porxos."""
from bcn_parts import *  # noqa: F401,F403
from bcn_parts import CORNICE, STRING
from math import atan2
from bcn_vella import METAL_B, TILE, tile_roof


@asset("BCN_BlocBarceloneta", "Bloc estret de pescadors", "edifici", "barcelona", budget=15000)
def barceloneta():
    """4,6 × 9 m i 19 d'alt: el «quart de casa» de la Barceloneta, amb façana a dos carrers. Es posa en filera, paret amb paret."""
    W, D, H = 2.3, 4.5, 17.2
    zs = [3.6 + 2.72 * k for k in range(5)]
    for face in "sn":
        sg = 1 if face == "s" else -1
        holes = [rect_hole(-0.95, 0, 1.05, 2.45), rect_hole(0.80, 0.55 if sg > 0 else 0.0, 1.7, 1.9 if sg > 0 else 2.6)] + [rect_hole(u, z, 0.92, 2.15) for z in zs for u in (-1.05, 1.05)]
        add(wall(face, -W, W, 0, 3.3, D - 0.4, D, PALE, holes[:2], None, 0.0))
        add(wall(face, -W, W, 3.3, H, D - 0.4, D, ROSE if sg > 0 else OCHRE, holes[2:], None, 0.0))
        doorway(face, -0.95, D, 1.05, 2.45, surround=None, mat="MAT_KcMetalBlue")
        if sg > 0:
            opening(face, holes[1], D, "porticons", sill=MONT, shutter="MAT_KcMetalBlue", cols=2)
        else:
            shopfront(face, 0.80, D, 1.7, 2.6, 0.0, 0.7, METAL_B, 0.25)
        moulding(face, -W, W, D, 3.2, STRING, PALE)
        moulding(face, -W, W, D, H - 0.32, CORNICE, PALE)
        f(face, 0, D - 0.15, H + 0.42, 2 * W, 0.26, 0.86, ROSE if sg > 0 else OCHRE, 0.0)
        f(face, 0, D - 0.15, H + 0.88, 2 * W, 0.38, 0.09, PALE, 0.0)
        rail, fr = [], []
        for k, z in enumerate(zs):
            for i, u in enumerate((-1.05, 1.05)):
                kind = (i + k * 2 + (sg < 0)) % 5
                window(P, face, u, z + 1.075, 0.92, 2.15, D - 0.22, DARKG if kind % 2 else GLASS, JOINERY, 2, 2, None, 0.0)
                fr += [(u + q * 0.54, D + 0.01, z + 1.08, 0.15, 0.06, 2.2) for q in (-1, 1)] + [(u, D + 0.015, z + 2.24, 1.36, 0.08, 0.17)]
                if kind in (1, 4):
                    cord_blind(face, u, D + 0.02, z + 2.16, 0.98, 0.65, 0.50, 0.95, "MAT_ShutterWood", z)
            # Un balcó corregut per planta
            out = 0.55
            f(face, 0, D + out / 2 - 0.02, z - 0.05, 3.7, out + 0.04, 0.10, PALE, 0.0)
            a, e = 1.82, D + out - 0.04
            pts = [place(face, *q, 0)[:2] for q in ((-a, D), (-a, e), (a, e), (a, D))]
            forja(pts, z, 0.95, 0.17, FERRO, 0, "c" if k == 0 else None, 0.7)
            solid((3.7, out, 1.1), place(face, 0, D + out / 2, z + 0.4))
        boxes(face, fr, "MAT_KcScoCream")
    for s in (-1, 1):
        f("e" if s > 0 else "w", 0, W - 0.12, H / 2 - 0.02, 2 * D - 0.8, 0.24, H - 0.04, "MAT_KcScoCream", 0.0)
        f("e" if s > 0 else "w", 0, W - 0.12, H + 0.30, 2 * D - 0.55, 0.24, 0.62, "MAT_KcScoCream", 0.0)
        for k, (u, z, w, h) in enumerate(((-1.8, 11.5, 1.6, 2.6), (2.2, 6.2, 1.9, 1.4), (0.4, 15.4, 1.2, 1.0))):
            patch("e" if s > 0 else "w", u * s, W, z, w, h, k + 3 * s)
    add(L.box((2 * W - 0.3, 2 * D - 0.3, 0.2), (0, 0, H - 0.06), mat_name=TILE, bevel=0.0))
    solid((2 * W, 2 * D, H), (0, 0, H / 2))
    # Roba, tendals ratllats, xarxes i una barca al terrat
    for face, k, m in (("s", 1, SAND), ("s", 3, "MAT_KcClothWhite"), ("n", 2, CLOTH), ("n", 0, "MAT_KcClothWhite")):
        z, o = zs[k] + 0.90, D + 0.56
        for i in range(5):
            c, h = -1.35 + 0.68 * i, 0.55 + 0.22 * ((i * 2 + k) % 3)
            sheet(lambda a, b: place(face, c + (a - .5) * 0.52, o + 0.02 * b + 0.03 * sin(a * 9 + i) * b, z + 0.02 - h * b), 5, 2, 0.008, (m, "MAT_KcClothRed", "MAT_KcClothWhite", CLOTH, SAND)[(i + k) % 5])
    awning("s", 1.05, D, zs[2] + 2.35, 1.15, 0.8, 0.4, CLOTH, FERRO)
    awning("n", -1.05, D, zs[3] + 2.35, 1.15, 0.8, 0.4, CLOTH, FERRO)
    f("s", -0.8, -1.9, H + 1.2, 2.3, 2.4, 2.4, "MAT_KcScoCream", 0.0)
    f("s", -0.8, -1.9, H + 2.45, 2.7, 2.8, 0.12, TILE, 0.0)
    f("s", -0.8, -0.72, H + 1.0, 0.8, 0.06, 1.95, "MAT_KcMetalBlue", 0.0)
    solid((2.3, 2.4, 2.4), (-0.8, 1.9, H + 1.2))
    with group((0.95, -1.7, H + 0.55), (0, 0, pi / 2 + 0.06)):
        rows = []
        for t in range(9):
            q = t / 8 * 2 - 1
            w = 0.62 * (1 - abs(q) ** 2.4) + 0.02
            rows.append([(q * 1.75, w * cos(a), 0.10 * q * q - 0.42 * sin(a) * (1 - 0.35 * q * q) + 0.42) for a in (pi * j / 8 for j in range(9))] + [(q * 1.72, w * 0.86 * cos(a), 0.10 * q * q - 0.34 * sin(a) * (1 - 0.35 * q * q) + 0.42) for a in (pi * j / 8 for j in range(8, -1, -1))])
        add(loft(rows, "Barca", "MAT_KcMetalBlue"))
        boxes("s", [(q, 0, 0.36, 0.22, 0.95, 0.04) for q in (-0.6, 0.3)] + [(q, 0, -0.27, 0.14, 0.9, 0.55) for q in (-0.8, 0.8)], JOINERY)
    solid((1.2, 3.4, 0.9), (0.95, -1.7, H + 0.45))
    antenna(1.7, 3.2, H, 2.4, 3)
    testos([(-1.5, -D - 0.3, zs[0], 0.13), (0.1, -D - 0.3, zs[0], 0.13), (1.5, -D - 0.3, zs[2], 0.13), (0.2, D + 0.3, zs[1], 0.13), (-1.4, D + 0.3, zs[3], 0.13)], 6)
    wall_lamp("s", -0.05, D, 3.0, FERRO)
    signboard("s", 0.8, D + 0.0, 2.92, 1.7, 0.36, "CAL PEIXATER", "MAT_KcMetalBlue", "MAT_KcScoCream", 0.15)
    anchor("sign", (0.8, -D - 0.15, 2.92))


@asset("BCN_MagatzemPort", "Magatzem del port amb porxos", "edifici", "barcelona", budget=15000)
def magatzem():
    """20 × 11 m i 12,5 d'alt: porxo d'arcs de 3 m al llarg del moll, dues plantes de maó i politges. S'entra per tres portes sota el porxo."""
    W, yf, yp, yb, H = 10.0, -5.5, -2.5, 5.5, 9.6
    bays_ = [-8.0 + 4.0 * i for i in range(5)]
    # Porxo: pilars i arcs escarsers de pedra
    holes = [rect_hole(u, 0, 3.0, 4.1) for u in bays_]
    win = [rect_hole(u, 6.0, 1.7, 2.3) for u in bays_]
    add(wall("s", -W, W, 0, 5.1, 4.8, 5.5, PALE, holes, None, 0.0))
    add(wall("s", -W, W, 5.1, H, 5.05, 5.45, BRICK, win, None, 0.0))
    for i, u in enumerate(bays_):
        c = arch_panel("s", u, 3.05, 3.0, 1.05, 3.06, "carpanell", 4.82, 5.48, PALE, n=12)
        archivolt("s", u, 3.06, 2.96, 5.5, 0.34, 0.08, MONT, rise=0.93, n=11, imposts=False)
        c = arch_panel("s", u, 7.65, 1.7, 0.65, 7.66, "escarser", 5.08, 5.43, BRICK, n=8)
        arch_band("s", c, 5.45, 0.26, 0.07, "MAT_KcBrickAragon")
        window(P, "s", u, 7.10, 1.7, 2.2, 5.15, DARKG, "MAT_KcMetalGreen", 3, 3, None, 0.0)
        f("s", u, 5.50, 5.92, 2.1, 0.28, 0.14, PALE, 0.0)
    for i in range(6):
        u = -W + 4.0 * i
        u = max(-W + 0.5, min(W - 0.5, u))
        solid((1.0, 0.7, 4.6), (u, -5.15, 2.3))
        f("s", u, 5.52, 0.3, 1.12, 0.16, 0.6, MONT, 0.0)
        f("s", u, 5.52, 3.0, 1.08, 0.12, 0.16, MONT, 0.0)
        f("s", u, 5.50, (5.3 + H) / 2, 0.62, 0.16, H - 5.3, "MAT_KcBrickAragon", 0.0)
    solid((20, 0.7, 0.9), (0, -5.15, 4.65))
    # Interior del porxo: paret, tres portes i sostre de bigues
    doors = [rect_hole(u, 0, 2.2, 2.9) for u in (-8.0, 0.0, 8.0)]
    add(wall("s", -W + 0.4, W - 0.4, 0, 4.9, 2.1, 2.5, "MAT_KcScoCream", doors, None, 0.0))
    for k, u in enumerate((-8.0, 0.0, 8.0)):
        for q in (-1, 1):
            f("s", u + q * 0.55, 2.26, 1.45, 1.06, 0.07, 2.9, JOINERY if k != 1 else SHEET, 0.0)
            bars([[place("s", u + q * 0.10, 2.31, 0.2), place("s", u + q * 1.0, 2.31, 2.7)]], 0.10, JOINERY if k != 1 else FERRO, 0.04)
        boxes("s", [(u + q * 1.22, 2.52, 1.5, 0.24, 0.12, 3.0) for q in (-1, 1)] + [(u, 2.53, 3.08, 2.9, 0.14, 0.30)], PALE)
        text(str(k + 1), place("s", u, 2.62, 2.98), 0.22, "MAT_KcMetalBlack", 0.05, res=1)
        anchor("door", (u, yp, 0), 0, 2.2, 2.9)
    f("s", 0, 3.95, 4.95, 2 * W - 0.8, 3.0, 0.12, PLANK, 0.0)
    bars([[(-W + 1.1 + 1.48 * k, -5.0, 4.80), (-W + 1.1 + 1.48 * k, -2.4, 4.80)] for k in range(13)], 0.16, TIMBER, 0.2)
    f("s", 0, 3.9, 0.02, 2 * W, 3.2, 0.10, "MAT_KcCobble", 0.0)
    solid((20, 3.2, 0.1), (0, -3.9, 0.02))
    # Costats i darrere
    solid((20, 8.0, H), (0, 1.5, H / 2))
    solid((20, 3.0, H - 5), (0, -4.0, (H + 5) / 2))
    for s, face in ((-1, "w"), (1, "e")):
        side = [rect_hole(u, 6.0, 1.3, 2.1) for u in (-2.6, 0.6, 3.4)] + [rect_hole(u, 1.7, 1.3, 1.7) for u in (0.6, 3.4)] + [rect_hole(-3.95, 0, 2.1, 3.6)]
        add(wall(face, -4.8 - 0.0, 5.5, 0, H, W - 0.4, W, BRICK, side, None, 0.0))
        for j, h in enumerate(side[:5]):
            opening(face, h, W, "tapiada" if (j + s) % 4 == 0 else "", 0.0, 2, 3, glass=DARKG, frame="MAT_KcMetalGreen", sill=None)
            boxes(face, [(h[0], W + 0.02, h[1] - h[3] / 2 - 0.07, h[2] + 0.3, 0.16, 0.14), (h[0], W + 0.01, h[1] + h[3] / 2 + 0.13, h[2] + 0.3, 0.08, 0.24)], PALE)
        moulding(face, -5.45, 5.5, W, 5.0, STRING, PALE)
        moulding(face, -5.5, 5.55, W, H - 0.30, CORNICE, PALE)
        add(loft([[(s * (W - 0.02) + q, -5.45, H), (s * (W - 0.02) + q, 5.5, H), (s * (W - 0.02) + q, 0.0, H + 2.42)] for q in (-0.32 * s, 0.0)], "Frontó", BRICK))
        ring(0.55, 0.12, (s * W, 0.0, H + 0.95), PALE, (0, pi / 2, 0), 16, 6)
        turn([(0.55, 0), (0, 0.0), (0, 0.04), (0.55, 0.04)], DARKG, (s * (W - 0.0), 0, H + 0.95), (0, s * pi / 2, 0), segs=14)
    back = [rect_hole(u, 6.0, 1.5, 2.1) for u in bays_] + [rect_hole(u, 0, 2.4, 3.1) for u in (-4.0, 4.0)]
    add(wall("n", -W + 0.4, W - 0.4, 0, H, 5.1, 5.5, BRICK, back, None, 0.0))
    for j, h in enumerate(back):
        if j < 5:
            opening("n", h, 5.5, "tapiada" if j == 3 else "", 0.0, 2, 3, glass=DARKG, frame="MAT_KcMetalGreen", sill=None)
            boxes("n", [(h[0], 5.52, h[1] - 1.12, 1.8, 0.16, 0.14), (h[0], 5.51, h[1] + 1.18, 1.8, 0.08, 0.24)], PALE)
        else:
            f("n", h[0], 5.25, 1.55, 2.4, 0.06, 3.1, SHEET, 0.0)
            boxes("n", [(h[0] + q * 1.3, 5.52, 1.6, 0.24, 0.12, 3.2) for q in (-1, 1)] + [(h[0], 5.53, 3.28, 3.0, 0.14, 0.32)], PALE)
    moulding("n", -W, W, 5.5, 5.0, STRING, PALE)
    moulding("n", -W, W, 5.5, H - 0.30, CORNICE, PALE)
    moulding("s", -W, W, 5.5, 5.0, STRING, PALE)
    moulding("s", -W, W, 5.45, H - 0.30, CORNICE, PALE)
    # Teulada amb un tros apedaçat, claraboia i remolins de gavina
    tile_roof(-W, W, yf, yb, H + 0.12, 2.45, 0.3, "x")
    sl = 2.45 / 5.5
    with group((3.6, -2.8, H + 0.12 + 2.45 * (1 - 2.8 / 5.5) + 0.205), (atan2(2.45, 5.5) + pi / 2, 0, 0)):
        corrugated(3.4, 2.6, (0, 0, 0), SHEET, pitch=0.24, amp=0.03, rows=1, bend=0.03, seed=3)
        corrugated(1.8, 2.0, (-2.5, 0.02, 0.4), "MAT_KcCorrugatedZinc", (0, 0, 0), 0.24, 0.03, 1, 0.03, seed=6)
    for x in (-5.0, 0.0):
        f("s", x, 0, H + 2.75, 2.6, 1.3, 0.6, DARKG, 0.0)
        tile_roof(x - 1.3, x + 1.3, -0.65, 0.65, H + 3.05, 0.35, 0.15, "x", ZINC, 0.05)
    # Politja de càrrega, rètol, mercaderia i fanals
    bars([[(4.0, -5.3, 9.0), (4.0, -7.0, 9.0)], [(4.0, -5.4, 8.1), (4.0, -6.6, 8.95)]], 0.18, TIMBER, caps=True)
    turn([(0.05, -0.05), (0.18, -0.06), (0.14, 0), (0.18, 0.06), (0.05, 0.05)], FERRO, (4.0, -6.8, 8.72), (0, pi / 2, 0), segs=10)
    bars([[(4.0, -6.8, 8.9), (4.0, -6.8, 2.7)]], 0.022, ROPE)
    bars([[(4.0 + a, -6.8 + b, 2.05), (4.0, -6.8, 2.75)] for a in (-0.45, 0.45) for b in (-0.4, 0.4)], 0.02, ROPE)
    f("s", 4.0, 6.8, 1.68, 0.95, 0.85, 0.75, PLANK, 0.0)
    boxes("s", [(4.0, 6.8 + 0.43 * q, 1.68 + 0.28 * k, 1.0, 0.03, 0.10) for q in (-1, 1) for k in (-1, 1)], PLANKG)

    f("s", 0, 5.56, 5.52, 9.4, 0.10, 0.50, "MAT_KcScoCream", 0.0)
    text("MAGATZEMS DEL MOLL", place("s", 0, 5.62, 5.37), 0.33, "MAT_KcMetalBlack", 0.04, res=1, squeeze=1.15)
    anchor("sign", (0, -5.8, 5.52))
    for x, y, z, w, d, h, m in ((-5.9, -3.2, 0.07, 1.1, 0.9, 0.9, PLANK), (-4.9, -3.3, 0.07, 0.8, 0.8, 0.8, PLANKG), (-5.6, -3.2, 0.97, 0.8, 0.7, 0.65, PLANKG), (5.0, -3.2, 0.07, 1.2, 0.9, 0.95, PLANK)):
        f("s", x, -y, z + h / 2, w, d, h, m, 0.0)
        boxes("s", [(x + q * (w / 2 - 0.05), -y, z + h / 2, 0.09, d + 0.04, h + 0.02) for q in (-1, 1)], TIMBER)
        solid((w, d, h), (x, y, z + h / 2))
    for x, y in ((2.6, -3.1), (3.2, -3.0), (2.9, -3.6)):
        turn([(0.20, 0), (0.28, 0.24), (0.30, 0.44), (0.28, 0.64), (0.20, 0.88), (0.17, 0.88), (0.17, 0.83), (0, 0.83)], PLANK, (x, y, 0.07), segs=9, angle=40)
        solid((0.56, 0.56, 0.9), (x, y, 0.5))
    for u in (-6.0, -2.0, 2.0, 6.0):
        wall_lamp("s", u, 2.5, 3.7, FERRO)
    island_flag("s", -2.0, 5.53, 9.1, 1.4, 3.0, "aigua", 3)
    anchor("npc", (-2.0, -3.8, 0.08))
    for u, z, w, h, s in ((-6.0, 8.6, 1.1, 0.9, 2), (6.0, 6.6, 1.2, 1.1, 4)):
        patch("s", u * 1.0 + 0.9, 5.45, z, w * 0.6, h, s, MONT)
