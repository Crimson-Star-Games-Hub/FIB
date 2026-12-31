"""Els edificis públics de l'Ensanche: cinema, mercat, escola, casa de canvi, casino,
telecomunicacions i aparcament. Els ajudants són a `kit_ensanche.py`."""
from city_parts import *  # noqa: F401,F403
from kit_ensanche import BOARD, BRASS, COLD, FRAME, GRANITE, MARBLE, STAINED, celosia, rail, ramp, shaft, slab, wins


@asset("KC_CineColiseo", "Cinema Coliseo", "edifici", "ensanche")
def cine_coliseo():
    """Façana amb torre-rètol, marquesina i vestíbul obert sota la marquesina."""
    x0, x1, y0, y1 = -8.0, 8.0, -8.5, 9.5
    lobby = (-1.2, 1.7, 9.0, 3.4)
    ribbon = [(-3.0, 6.9, 7.6, 1.5)]
    body(x0, x1, y0, -4.5, 10.2, {"s": [lobby] + ribbon}, faces="snew", bevel=0.0, collide=False)
    body(x0 + 0.5, x1 - 0.5, -4.55, y1, 8.6, {"n": [(-4.5, 1.2, 1.6, 2.4)]}, faces="new", bevel=0.0)
    solid((16.0, 2.2, 10.2), (0, -5.6, 5.1))
    solid((2.3, 1.85, 10.2), (-6.85, -7.6, 5.1))
    solid((4.7, 1.85, 10.2), (5.65, -7.6, 5.1))
    solid((9.0, 1.85, 6.8), (-1.2, -7.6, 6.8))
    # Vestíbul: fons amb portes, taquilla i enrajolat.
    f("s", -1.2, 6.62, 1.7, 9.0, 0.10, 3.4, "MAT_KcTileCream", 0.0)
    slab(-5.7, 3.3, -8.6, -6.6, 0.0, 0.07, STAINED, 0.0)
    slab(-5.7, 3.3, -8.08, -6.6, 3.40, 3.48, CONCRETE, 0.0)
    for s in (-1, 1):
        f("s", -1.2 + s * 4.52, 7.4, 1.7, 0.06, 1.5, 3.4, "MAT_KcTileCream", 0.0)
    for i, u in enumerate((-4.4, -3.1, 0.7, 2.0)):
        leaf("s", u, 6.70, 0.07, 1.15, 2.5, PAINT, "plafons", BRASS)
        anchor("door", (u, -6.75, 0.07), 0, 1.15, 2.5)
    turn([(0, 0), (0.95, 0), (0.95, 1.0), (1.02, 1.02), (1.02, 1.10), (0.0, 1.10)], PAINT, (-1.2, -6.75, 0.07), segs=16)
    turn([(0.0, 1.10), (0.86, 1.10), (0.86, 2.15), (0, 2.15)], "MAT_GlassDirty", (-1.2, -6.75, 0.07), segs=16)
    turn([(0, 2.15), (1.05, 2.15), (1.05, 2.45), (0, 2.5)], PAINT, (-1.2, -6.75, 0.07), segs=16)
    solid((1.9, 0.95, 2.5), (-1.2, -7.1, 1.25))
    # Marquesina de cantells rodons amb lletres
    pts = [(-6.3, -8.45), (-6.3, -10.2)] + [(-5.7 - 0.6 * cos(a), -10.4 - 0.6 * sin(a)) for a in (0.3, 0.8, 1.3)] + \
          [(3.3 + 0.6 * sin(a), -10.4 - 0.6 * cos(a)) for a in (0.3, 0.8, 1.3)] + [(3.9, -10.2), (3.9, -8.45)]
    add(prism_xy(pts, 3.62, 4.20, PAINT))
    add(prism_xy([(x * 1.012 + 0.014, y * 1.008 if y < -9 else y) for x, y in pts], 3.56, 3.66, CONCRETE))
    add(prism_xy([(x * 1.012 + 0.014, y * 1.008 if y < -9 else y) for x, y in pts], 4.16, 4.26, CONCRETE))
    for u in (-4.6, -1.2, 2.2):
        cyl(0.22, 0.06, (u, -9.6, 3.54), "MAT_LampWarm", segs=14)
        anchor("light", (u, -9.6, 3.4))
    text("CINE COLISEO", (-1.2, -11.01, 3.72), 0.36, "MAT_KcSignWhite", 0.05, squeeze=1.25)
    for s in (-1, 1):
        pipe([(-1.2 + s * 4.2, -10.4, 4.2), (-1.2 + s * 4.2, -8.5, 5.6)], 0.03, STEEL, segs=6)
    # Finestra correguda, motllures i torre del rètol
    wins("s", ribbon, 8.5, 2, frame=FRAME, cols=6, wreck=0.0, shut=0.0)
    for z in (5.75, 8.05):
        f("s", -3.0, 8.56, z, 9.6, 0.34, 0.16, CONCRETE, 0.02)
    for i in range(3):
        f("s", -3.0, 8.52, 8.75 + i * 0.35, 9.6, 0.10, 0.10, CONCRETE, 0.0)
    slab(3.9, 6.6, -9.35, -5.6, 0.0, 13.6, BOARD, 0.04)
    slab(4.15, 6.35, -9.05, -5.9, 13.6, 14.3, BOARD, 0.04)
    slab(4.45, 6.05, -8.75, -6.2, 14.3, 14.9, BOARD, 0.04)
    solid((2.7, 3.75, 13.6), (5.25, -7.475, 6.8))
    f("s", 5.25, 9.40, 8.7, 1.5, 0.12, 8.6, PAINT, 0.02)
    for s in (-1, 1):
        f("s", 5.25 + s * 0.80, 9.42, 8.7, 0.09, 0.22, 8.8, FRAME, 0.0)
    for i, c in enumerate("COLISEO"):
        text(c, (5.25, -9.47, 11.75 - i * 1.17), 0.82, "MAT_KcSignWhite", 0.06, squeeze=1.1)
    anchor("sign", (5.25, -9.6, 8.7))
    for i in range(3):
        f("s", 7.35, 8.51, 2.4 + i * 2.6, 0.9, 0.06, 2.2, CONCRETE, 0.01)
    # Cartelleres buides a banda i banda
    f("s", -6.85, 8.53, 1.75, 1.5, 0.08, 2.0, FRAME, 0.01)
    f("s", -6.85, 8.575, 1.75, 1.3, 0.02, 1.8, "MAT_ShelterPoster", 0.0)
    # Sala: contraforts, coberta i sortida d'emergència
    for face, s in (("e", 1), ("w", -1)):
        for y in (-2.0, 1.4, 4.8, 8.2):
            f(face, y, 7.62, 4.3, 0.5, 0.36, 8.6, CONCRETE, 0.02)
        downpipe(face, 3.1, 7.5, 8.2)
        solid((0.3, 14.0, 8.6), (s * 7.65, 2.5, 4.3))
    add(loft([[(x, y, z) for x, z in ((-7.75, 8.6), (7.75, 8.6), (7.75, 8.85), (0, 10.1), (-7.75, 8.85))] for y in (-4.5, 9.75)], "Coberta", ASPHALT))
    for y in (-1.5, 2.5, 6.5):
        box((0.9, 1.1, 0.7), (0, y, 10.3), FRAME, 0.02)
        box((1.15, 1.35, 0.10), (0, y, 10.70), ZINC, 0.02)
    doorway("n", -4.5, 9.5, 1.6, 2.4, mat=PAINT, style="xapa", surround=CONCRETE)
    for x in (-8.0, 8.0):
        f("e" if x > 0 else "w", -6.5, 7.98, 9.6, 4.0, 0.10, 0.5, CONCRETE, 0.01)
    flat_roof(x0, x1, y0, -4.5, 10.3, 0.5, cap=CONCRETE)


@asset("KC_MercadoAbastos", "Mercat d'abastos amb voltes de formigó", "edifici", "ensanche")
def mercado_abastos():
    """Nau oberta i transitable: tres voltes, taulells enrajolats i reixes a mig obrir."""
    x0, x1, y0, y1, zs = -9.6, 9.6, -11.0, 11.0, 5.0
    span = 6.4
    for face, u in (("w", 0), ("e", 0)):
        holes = [(y, 3.7, 4.2, 1.6) for y in (-8.25, -2.75, 2.75, 8.25)] + ([(2.75, 1.3, 1.6, 2.6)] if face == "e" else [])
        holes = [q for q in holes if not (face == "e" and q == (2.75, 3.7, 4.2, 1.6))]
        add(wall(face, y0, y1, 0.0, zs, 9.3, 9.6, WALL, holes, None, 0.0))
        for hole in holes:
            if hole[1] > 3:
                celosia(face, hole[0], 9.45, hole[1], hole[2], hole[3], 9, 3, CONCRETE, 0.06, 0.18)
        f(face, 0 if face == "w" else -4.63, 9.62, 0.5, 22.0 if face == "w" else 12.7, 0.10, 1.0, STAINED, 0.01)
    f("e", 7.33, 9.62, 0.5, 7.3, 0.10, 1.0, STAINED, 0.01)
    doorway("e", 2.75, 9.6, 1.6, 2.6, surround=CONCRETE, mat=PAINT, style="xapa")
    solid((0.3, 22, zs), (-9.45, 0, zs / 2))
    solid((0.3, 22, zs), (9.45, 0, zs / 2))
    # Voltes: closca amb nervis a cada pòrtic
    def shell(cx, y_a, y_b, r_in, r_out, mat):
        n = 14
        out = [(cx - (span / 2 + r_out * 0.0) * cos(pi * i / n), zs + 0.30 + (1.75 + r_out) * sin(pi * i / n)) for i in range(n + 1)]
        inn = [(cx - span / 2 * cos(pi * i / n), zs + 0.10 + (1.75 + r_in) * sin(pi * i / n)) for i in range(n + 1)]
        obj = add(loft([[(x, y, z) for x, z in out + inn[::-1]] for y in (y_a, y_b)], "Volta", mat))
        L._shade(obj, 25.0)
    for i in (-1, 0, 1):
        for a, b in ((-12.4, -5.5), (-5.5, 0.0), (0.0, 5.5), (5.5, 11.6)):
            shell(i * span, a, b, 0.0, 0.0, BOARD)
        for y in (-11.0, -5.5, 0.0, 5.5, 11.0):
            shell(i * span, y - 0.2, y + 0.2, -0.22, 0.12, CONCRETE)
    for x in (-9.45, -3.2, 3.2, 9.45):
        slab(x - 0.28, x + 0.28, -12.3, 11.5, zs - 0.42, zs + 0.32, BOARD)
        for y in (-11.0, -5.5, 0.0, 5.5, 11.0):
            if abs(x) < 5 or abs(y) > 10:
                add(loft([[(x + sx * a, y + sy * a, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for a, z in ((0.20, 0.0), (0.27, zs - 0.40))], "Pilar", BOARD))
                solid((0.5, 0.5, zs), (x, y, zs / 2))
    # Fons: mur amb porta i timpans de vidre brut
    add(wall("n", x0 + 0.3, x1 - 0.3, 0.0, zs - 0.1, 10.7, 10.95, WALL, [(0, 1.5, 3.0, 3.0)], None, 0.0))
    solid((7.8, 0.25, zs), (-5.4, 10.83, zs / 2))
    solid((7.8, 0.25, zs), (5.4, 10.83, zs / 2))
    solid((3.0, 0.25, 2.0), (0, 10.83, 4.0))
    anchor("door", (0, 11, 0), 180, 3.0, 3.0)
    for i in (-1, 0, 1):
        pts = [(i * span + 2.92 * cos(pi * k / 10), zs + 0.1 + 1.55 * sin(pi * k / 10)) for k in range(11)]
        add(flat("n", pts, 10.80, 10.83, "MAT_GlassDirty", "Timpa"))
        add(flat("s", pts, 11.00, 11.03, "MAT_GlassDirty", "Timpa"))
        for face, o in (("n", 10.815), ("s", 11.015)):
            for d in (-1.95, -0.98, 0.0, 0.98, 1.95):
                t = zs + 0.1 + 1.55 * (1 - (d / 2.92) ** 2) ** 0.5
                f(face, i * span + d, o, (zs + t) / 2, 0.06, 0.09, t - zs, FRAME, 0.0)
            f(face, i * span, o, zs + 0.78, 4.9, 0.08, 0.06, FRAME, 0.0)
    f("s", 0, 11.0, zs - 0.42, 18.4, 0.34, 0.62, BOARD, 0.02)
    f("n", 0, 10.84, zs - 0.42, 18.4, 0.34, 0.62, BOARD, 0.02)
    f("s", 0, 12.10, zs - 0.12, 5.86, 0.10, 0.62, "MAT_KcSignWhite", 0.012)
    text("MERCADO DE ABASTOS", (0, -12.17, zs - 0.24), 0.28, "MAT_KcSignRed", 0.05, squeeze=1.2)
    anchor("sign", (0, -12.2, zs - 0.12))
    # Reixes: la de l'esquerra tancada, la del mig oberta
    for x, w in ((-7.8, 3.0), (-4.85, 2.8), (8.0, 2.6)):
        for z in (0.12, 1.5, 2.9):
            box((w, 0.05, 0.06), (x, -11.0, z), PAINT, 0.0)
        k = round(w / 0.17)
        for i in range(k + 1):
            box((0.022, 0.022, 2.84), (x - w / 2 + w * i / k, -11.0, 1.5), PAINT, 0.0)
        solid((w, 0.12, 2.9), (x, -11.0, 1.45))
    # Taulells i terra
    slab(-9.3, 9.3, -11.4, 11.3, -0.10, 0.03, "MAT_KcConcreteStained", 0.0)
    for x, y, mat in ((-6.3, -5.4, "MAT_KcTileCream"), (-6.3, 3.4, "MAT_KcTileGreen"), (0.0, -1.0, "MAT_KcTileCream"), (6.3, -5.4, "MAT_KcTileGreen"), (6.3, 6.2, "MAT_KcTileCream")):
        for s in (-1, 1):
            box((0.7, 5.0, 0.92), (x + s * 0.95, y, 0.49), mat, 0.02)
            box((0.86, 5.1, 0.06), (x + s * 0.98, y, 0.98), "MAT_KcLimestone", 0.012)
            solid((0.85, 5.1, 1.0), (x + s * 0.97, y, 0.5))
        for yy in (y - 2.3, y + 2.3):
            cyl(0.03, 2.4, (x, yy, 1.2), STEEL, segs=8)
        box((0.05, 4.7, 0.05), (x, y, 2.38), STEEL, 0.0)
        for i in range(5):
            pipe([(x, y - 1.8 + i * 0.9, 2.38), (x, y - 1.8 + i * 0.9, 2.22), (x + 0.05, y - 1.8 + i * 0.9, 2.18)], 0.008, IRON, 0.02, 4, 1)
    for y in (-6.0, 4.5):
        for i in (-1, 0, 1):
            cyl(0.014, 1.9, (i * span, y, zs + 1.0), IRON, segs=6)
            turn([(0.05, 0.22), (0.30, 0.02), (0.31, 0.0), (0, 0.06)], PAINT, (i * span, y, zs + 0.0), segs=14)
            anchor("light", (i * span, y, zs - 0.1))


@asset("KC_GrupoEscolar", "Grup escolar amb porxo", "edifici", "ensanche")
def grupo_escolar():
    """Dues plantes d'aules, porxo transitable i caixa d'escala amb rellotge."""
    x0, x1, y0, y1, h = -12.0, 8.0, -3.6, 4.4, 7.4
    cls = [(u, z, 2.9, 1.7) for z in (5.6,) for u in (-10.2, -6.8, -3.4, 0.0, 3.4, 6.45)]
    low = [(u, 2.0, 2.9, 1.6) for u in (-10.2, -6.8, 0.0, 3.4)] + [(-3.4, 1.3, 1.8, 2.6), (6.45, 1.25, 1.2, 2.5)]
    rear = [(u, z, 2.2, 1.1) for z in (2.3, 5.8) for u in (-10.2, -6.8, -3.4, 0.0, 3.4)]
    body(x0, x1, y0, y1, h, {"s": cls + low, "n": rear, "w": [(0.4, 5.6, 1.2, 1.4)], "e": [(0.4, 5.6, 1.2, 1.4)]}, bevel=0.0)
    wins("s", cls, 3.6, 4, cols=4, sill=CONCRETE, frame="MAT_FrameWhite")
    wins("s", low[:4], 3.6, 11, cols=4, sill=CONCRETE, frame="MAT_FrameWhite")
    wins("n", rear, 4.4, 6, cols=3, frame="MAT_FrameWhite")
    wins("w", [(0.4, 5.6, 1.2, 1.4)], 12.0, 6)
    wins("e", [(0.4, 5.6, 1.2, 1.4)], 8.0, 7)
    doorway("s", -3.4, 3.6, 1.8, 2.6, surround=CONCRETE)
    doorway("s", 6.45, 3.6, 1.2, 2.5, surround=CONCRETE, mat=PAINT, style="xapa")
    # Porxo de pilars en V
    slab(-12.2, 5.0, -6.6, -3.5, 3.45, 3.66, CONCRETE)
    slab(-12.2, 5.0, -6.68, -6.52, 3.36, 3.78, PAINT)
    slab(-12.2, 5.0, -6.5, -3.6, 0.0, 0.14, STAINED)
    solid((17.2, 2.9, 0.14), (-3.6, -5.05, 0.07))
    for x in (-11.0, -7.4, -3.8, -0.2, 3.4):
        for s in (-1, 1):
            add(bar3((x, -6.1, 0.1), (x + s * 0.75, -6.1, 3.5), 0.16, 0.22, BOARD, 0.015))
        solid((0.5, 0.3, 3.4), (x, -6.1, 1.7))
    text("GRUPO ESCOLAR", (-3.6, -6.70, 3.42), 0.26, "MAT_KcSignWhite", 0.03, squeeze=1.2)
    anchor("sign", (-3.6, -6.8, 3.55))
    # Torre d'escala amb gelosia i rellotge
    shaft(8.0, 11.4, -4.6, 1.2, (0.0, 10.6), {"s": [(9.7, 4.6, 1.7, 7.0)]})
    f("s", 9.7, 4.295, 4.6, 2.1, 0.03, 7.3, DARK, 0.0)
    celosia("s", 9.7, 4.44, 4.6, 1.7, 7.0, 5, 18, CONCRETE, 0.055, 0.14)
    slab(7.8, 11.6, -4.8, 1.4, 10.6, 10.8)
    cyl(0.62, 0.10, (9.7, -4.64, 9.35), CONCRETE, (pi / 2, 0, 0), 28, 0.02)
    cyl(0.52, 0.04, (9.7, -4.70, 9.35), "MAT_KcSignWhite", (pi / 2, 0, 0), 28)
    for a in range(12):
        c, s = cos(tau * a / 12), sin(tau * a / 12)
        add(bar3((9.7 + 0.40 * c, -4.727, 9.35 + 0.40 * s), (9.7 + 0.48 * c, -4.727, 9.35 + 0.48 * s), 0.03, 0.012, DARK, 0.0))
    add(bar3((9.7, -4.735, 9.35), (9.55, -4.735, 9.62), 0.04, 0.012, DARK, 0.0))
    add(bar3((9.7, -4.735, 9.35), (10.02, -4.735, 9.15), 0.03, 0.012, DARK, 0.0))
    cornice(x0, x1, y0, y1, 3.75, "nw", ((0.04, 0), (0.04, 0.2)), CONCRETE)
    flat_roof(x0, x1, y0, y1, h + 0.1, 0.5, cap=CONCRETE)
    # Pal de bandera i font
    slab(-9.9, -9.1, -9.0, -8.2, 0.0, 0.30, CONCRETE, 0.03)
    cyl(0.045, 7.0, (-9.5, -8.6, 3.7), STEEL, segs=10)
    ball(0.09, (-9.5, -8.6, 7.24), BRASS, segs=10)
    solid((0.8, 0.8, 0.3), (-9.5, -8.6, 0.15))
    solid((0.12, 0.12, 7.0), (-9.5, -8.6, 3.5))
    downpipe("s", 7.75, 3.6, h - 0.2)
    downpipe("n", -11.5, 4.4, h - 0.2)
    aircon("n", -5.1, 4.4, 5.7)


@asset("KC_CasaCambio", "Casa de Cambio", "edifici", "ensanche")
def casa_cambio():
    """Banc petit i massís: sòcol de pedra, pilastres i portal enfonsat."""
    x0, x1, y0, y1, h = -5.6, 5.6, -4.8, 4.8, 9.4
    up = [(u, 6.5, 1.25, 2.5) for u in (-3.9, -1.3, 1.3, 3.9)]
    low = [(0, 1.75, 2.2, 3.1), (-3.6, 2.3, 1.7, 1.9), (3.6, 2.3, 1.7, 1.9)]
    side = [(u, z, 1.1, hh) for z, hh in ((2.4, 1.4), (6.5, 2.0)) for u in (-2.4, 2.4)]
    body(x0, x1, y0, y1, h, {"s": up + low, "e": side, "w": side, "n": [(-3, 6.4, 1.0, 1.2), (1.5, 6.4, 1.0, 1.2), (3.6, 1.2, 1.1, 2.3)]}, mat=WALL, bevel=0.0)
    # Sòcol encoixinat
    for face, half, o in (("s", 5.6, 4.8), ("e", 4.8, 5.6), ("w", 4.8, 5.6)):
        gaps = {"s": [(-4.5 - 0.05, -2.7), (-1.15, 1.15), (2.7, 4.5)], "e": [(-3.0, -1.8), (1.8, 3.0)], "w": [(-3.0, -1.8), (1.8, 3.0)]}[face]
        for k in range(8):
            z = 0.24 + k * 0.47
            cuts = [g for g in gaps if (0.2 if face == "s" and g[0] == -1.15 else 1.3 if face == "s" else 1.65) < z + 0.22 and z - 0.22 < (3.3 if face == "s" and g[0] == -1.15 else 3.3 if face == "s" else 3.12)]
            a = -half - 0.06
            for g in cuts + [(half + 0.06, 0)]:
                if g[0] - a > 0.1:
                    f(face, (a + g[0]) / 2, o + 0.01, z, g[0] - a, 0.16, 0.43, STONE_DARK, 0.022)
                a = g[1]
    moulding("s", x0 - 0.08, x1 + 0.08, 4.86, 3.82, STRING, STONE)
    for face in "ew":
        moulding(face, y0 - 0.05, y1, 5.66, 3.82, STRING, STONE)
    for u in (-5.2, -2.6, 0.0, 2.6, 5.2):
        f("s", u, 4.86, 6.45, 0.62, 0.22, 4.9, STONE, 0.02)
        f("s", u, 4.90, 8.98, 0.80, 0.34, 0.22, STONE, 0.02)
        f("s", u, 4.90, 4.08, 0.78, 0.32, 0.20, STONE, 0.02)
    for hole in up:
        opening("s", hole, 4.8, "", 0.0, 2, 1, sill=STONE, frame=FRAME)
    for hole in low[1:]:
        opening("s", hole, 4.8, "reixa", 0.0, 2, 1, sill=None, frame=FRAME)
    for face in "ew":
        for hole in side:
            opening(face, hole, 5.6, "reixa" if hole[1] < 4 else "", 0.0, 1, 1, sill=STONE if hole[1] > 4 else None, frame=FRAME)
    wins("n", [(-3, 6.4, 1.0, 1.2), (1.5, 6.4, 1.0, 1.2)], 4.8, 5, cols=1, wreck=0.0)
    doorway("n", 3.6, 4.8, 1.1, 2.3, 0.05, mat=PAINT, style="xapa", surround=CONCRETE)
    # Portal: porta blindada, graó i finestreta de canvi
    f("s", 0, 4.42, 1.75, 2.2, 0.04, 3.1, DARK, 0.0)
    for s in (-1, 1):
        leaf("s", s * 0.54, 4.48, 0.2, 1.06, 2.5, "MAT_KcMetalBlack", "xapa", BRASS)
        for k in range(4):
            for j in range(3):
                x = s * 0.54 + (j - 1) * 0.34
                ball(0.035, (x, -4.535, 0.55 + k * 0.6), BRASS, segs=6)
        f("s", s * 1.22, 4.92, 1.85, 0.30, 0.30, 3.3, STONE, 0.03)
    f("s", 0, 4.50, 3.0, 2.2, 0.06, 0.5, "MAT_GlassDirty", 0.0)
    f("s", 0, 4.95, 3.62, 3.1, 0.42, 0.34, STONE, 0.03)
    steps("s", 0, 4.8, 3.0, 1, 0.19, 0.55)
    anchor("door", (0, -4.8, 0.19), 0, 2.1, 2.5)
    f("s", 0, 4.94, 9.28, 11.3, 0.24, 0.34, STONE, 0.02)
    cornice(x0, x1, y0, y1, 9.45)
    f("s", 0, 4.70, 10.35, 7.0, 0.30, 1.0, STONE, 0.03)
    f("s", 0, 4.70, 10.95, 4.2, 0.34, 0.45, STONE, 0.03)
    text("CASA DE CAMBIO", (0, -4.875, 10.12), 0.42, BRASS, 0.05, squeeze=1.15)
    anchor("sign", (0, -4.95, 10.3))
    flat_roof(x0, x1, y0, y1, 9.75, 0.4, cap=STONE)
    for s in (-1, 1):
        wall_lamp("s", s * 1.95, 4.80, 3.35)
    downpipe("n", 5.2, 4.8, 9.2)
    aircon("n", 0.0, 4.8, 3.4)


@asset("KC_CasinoDeco", "Casino art déco de marbre negre i llautó", "edifici", "ensanche", budget=22000)
def casino_deco():
    """L'illa de l'elit: volums esglaonats, pilastres estriades, vidriera i marquesina."""
    x0, x1, y0, y1, h = -9.0, 9.0, -6.0, 6.0, 10.0
    tall = [(u, 5.6, 1.5, 6.6) for u in (-7.0, -4.6, 4.6, 7.0)]
    side = [(u, 5.6, 1.3, 6.6) for u in (-3.6, 0.0, 3.6)]
    body(x0, x1, y0, y1, h, {"s": tall, "e": side, "w": side, "n": [(u, z, 1.2, 1.6) for z in (2.6, 7.2) for u in (-6, -3, 3, 6)]}, mat=MARBLE, bevel=0.0)
    for face, holes, o in (("s", tall, 6.0), ("e", side, 9.0), ("w", side, 9.0)):
        for u, z, w, hh in holes:
            window(P, face, u, z, w, hh, o - 0.26, GLASS, BRASS, 3, 5, None, 0.0, bar=0.06)
            f(face, u, o - 0.02, 2.12, w + 0.5, 0.36, 0.22, MARBLE, 0.02)
            for k in (3.6, 5.6, 7.6):  # ventalls de llautó als ampits
                f(face, u, o - 0.16, k, w - 0.14, 0.06, 0.34, BRASS, 0.0)
                f(face, u, o - 0.12, k, w - 0.34, 0.05, 0.18, MARBLE, 0.0)
        for u in ([-8.2, -5.8, -3.4, 3.4, 5.8, 8.2] if face == "s" else [-5.4, -1.8, 1.8, 5.4]):
            for d in (-0.26, 0.0, 0.26):
                f(face, u + d, o + 0.05, 5.7, 0.20, 0.20, 8.6, MARBLE, 0.02)
            for d in (-0.13, 0.13):
                f(face, u + d, o + 0.03, 5.7, 0.035, 0.14, 8.4, BRASS, 0.0)
            f(face, u, o + 0.07, 10.08, 0.92, 0.32, 0.30, BRASS, 0.02)
    wins("n", [(u, z, 1.2, 1.6) for z in (2.6, 7.2) for u in (-6, -3, 3, 6)], 6.0, 1, frame=BRASS, wreck=0.0, shut=0.3)
    for face, half, o in (("s", 9.0, 6.0), ("n", 9.0, 6.0), ("e", 6.0, 9.0), ("w", 6.0, 9.0)):
        for z, hh, d, m in ((0.45, 0.9, 0.14, GRANITE), (0.95, 0.07, 0.16, BRASS), (9.62, 0.07, 0.10, BRASS)):
            if face == "s" and z < 2:
                for s in (-1, 1):
                    f(face, s * 5.95, o + d / 2 - 0.05, z, 6.3, d + 0.1, hh, m, 0.0)
            else:
                f(face, 0, o + d / 2 - 0.05, z, 2 * half + (2 * d if face in "sn" else 0.0), d + 0.1, hh, m, 0.0)
    # Cos central esglaonat
    for w, d0, z, m in ((5.8, 7.0, 11.4, MARBLE), (4.6, 6.75, 12.9, MARBLE), (3.4, 6.5, 14.1, MARBLE)):
        z_low = 4.6 if w == 5.8 else (11.4 if w == 4.6 else 12.9)
        slab(-w / 2, w / 2, -d0, 1.5, z_low, z, m, 0.03)
        slab(-w / 2 - 0.08, w / 2 + 0.08, -d0 - 0.08, 1.58, z, z + 0.12, BRASS, 0.01)
        slab(-w / 2 + 0.06, w / 2 - 0.06, -d0 + 0.06, 1.44, z + 0.05, z + 0.15, GRANITE, 0.0)
    for s in (-1, 1):
        slab(s * 2.55 - 0.35, s * 2.55 + 0.35, -7.0, -5.5, 0.0, 4.62, MARBLE, 0.03)
        solid((0.7, 1.5, 4.6), (s * 2.55, -6.25, 2.3))
        for d in (-0.18, 0.18):
            f("s", s * 2.55 + d, 7.0, 2.6, 0.05, 0.07, 3.8, BRASS, 0.0)
    solid((5.8, 1.0, 6.8), (0, -6.5, 8.0))
    # Vidriera i sol de raigs
    f("s", 0, 7.00, 7.6, 2.7, 0.06, 3.9, "MAT_StainedAmber", 0.0)
    for i in range(6):
        f("s", -1.35 + 0.54 * i, 7.05, 7.6, 0.07, 0.12, 4.0, BRASS, 0.0)
    for z in (5.62, 6.6, 7.6, 8.6, 9.58):
        f("s", 0, 7.045, z, 2.78, 0.10, 0.07, BRASS, 0.0)
    for part in L.sunburst(0, 9.75, -7.05, 0.28, 1.45, 1.0, 13, 0.05, 0.08, BRASS):
        add(part)
    cyl(0.26, 0.14, (0, -7.06, 9.75), BRASS, (pi / 2, 0, 0), 20, 0.02)
    f("s", 0, 6.55, 13.45, 0.5, 0.12, 1.0, BRASS, 0.02)
    # Portal amb portes de llautó, graons i marquesina
    f("s", 0, 6.05, 2.3, 4.4, 0.08, 4.6, DARK, 0.0)
    for i, u in enumerate((-1.45, 0.0, 1.45)):
        f("s", u, 6.13, 1.95, 1.35, 0.07, 2.9, "MAT_GlassDirty", 0.0)
        for s in (-1, 1):
            f("s", u + s * 0.64, 6.18, 1.95, 0.09, 0.09, 2.9, BRASS, 0.0)
        for z in (0.62, 1.55, 3.36):
            f("s", u, 6.175, z, 1.35, 0.08, 0.10, BRASS, 0.0)
        for d in (-0.2, 0.2):
            add(bar3((u, -6.21, 1.2), (u + d, -6.21, 2.3), 0.03, 0.03, BRASS, 0.0))
        anchor("door", (u, -6.2, 0.45), 0, 1.3, 2.9)
    for i in range(3):
        slab(-2.2 - (2 - i) * 0.34 if i < 2 else -2.2, 2.2 + (2 - i) * 0.34 if i < 2 else 2.2, -8.1 + i * 0.36, -7.0 if i < 2 else -6.0, 0.0, 0.15 * (i + 1), GRANITE, 0.012)
        solid((4.4, 2.0 - i * 0.36, 0.15 * (i + 1)), (0, -7.05 + i * 0.18, 0.075 * (i + 1)))
    pts = [(-3.0, -6.8), (-3.0, -8.4), (-2.5, -9.0), (2.5, -9.0), (3.0, -8.4), (3.0, -6.8)]
    add(prism_xy(pts, 3.95, 4.4, MARBLE, 0.02))
    for z in (3.92, 4.38):
        add(prism_xy([(x * 1.02, y - 0.05 if y < -7 else y) for x, y in pts], z, z + 0.07, BRASS))
    add(prism_xy([(x * 0.96, y + 0.12 if y < -7 else y) for x, y in pts], 4.40, 4.48, GRANITE))
    for u in (-1.6, 0.0, 1.6):
        cyl(0.20, 0.05, (u, -8.0, 3.91), "MAT_LampWarm", segs=14)
        anchor("light", (u, -8.0, 3.7))
    text("CASINO", (0, -9.02, 4.03), 0.28, BRASS, 0.05, squeeze=1.6)
    anchor("sign", (0, -9.1, 4.2))
    for s in (-1, 1):  # braç de llum de dos braços a cada pilar
        f("s", s * 3.42, 6.24, 3.0, 0.26, 0.20, 1.2, BRASS, 0.02)
        f("s", s * 3.42, 6.30, 3.0, 0.16, 0.22, 0.9, "MAT_LampWarm", 0.0)
        anchor("light", (s * 3.42, -6.7, 3.0))
    # Coronament i terrat
    for face, half, o in (("s", 9.0, 6.0), ("n", 9.0, 6.0), ("e", 5.65, 9.0), ("w", 5.65, 9.0)):
        f(face, 0, o - 0.18, 10.42, 2 * half, 0.36, 0.9, MARBLE, 0.02)
        f(face, 0, o - 0.18, 10.90, 2 * half + (0.12 if face in "sn" else -0.1), 0.48, 0.08, BRASS, 0.0)
    slab(x0 + 0.2, x1 - 0.2, y0 + 0.2, y1 - 0.2, 9.9, 10.1, ASPHALT, 0.0)
    for u in (-8.2, -4.5, -1.5, 1.5, 4.5, 8.2):
        f("n", u, 6.05, 5.7, 0.62, 0.20, 8.6, MARBLE, 0.02)
        f("n", u, 6.07, 10.08, 0.80, 0.32, 0.30, BRASS, 0.02)
    f("n", 0, 6.03, 1.2, 1.5, 0.08, 2.4, BRASS, 0.01)
    anchor("door", (0, 6.1, 0), 180, 1.5, 2.4)


@asset("KC_TorreTelecom", "Delegació de telecomunicacions amb antena", "edifici", "ensanche")
def torre_telecom():
    """Torre tècnica a mig acabar: nucli cec, cos baix i màstil de gelosia amb parabòliques."""
    b, h = 4.2, 17.6
    slits = [(u, z, 0.55, 2.2) for z in (5.6, 8.9, 12.2, 15.2) for u in (-2.4, -1.2, 1.2, 2.4)]
    shaft(-b, b, -b, b, (0.0, 3.95, 7.2, 10.5, 13.75, h), {"s": slits, "e": slits[4:], "w": slits[4:], "n": slits[4:]}, 0.42)
    for face in "snew":
        for u, z, w, hh in (slits if face == "s" else slits[4:]):
            f(face, u, b - 0.24, z, w - 0.004, 0.04, hh - 0.004, GLASS, 0.0)
            f(face, u, b - 0.19, z, 0.05, 0.05, hh, FRAME, 0.0)
        for z in (3.95, 7.2, 10.5, 13.75):
            f(face, 0, b - 0.02, z, 2 * b + (0.12 if face in "sn" else -0.02), 0.16, 0.30, CONCRETE, 0.0)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.72, 0.72, h - 3.9), (sx * (b - 0.08), sy * (b - 0.08), h / 2 + 1.95), COLD, 0.03, segs=1)
    # Cos baix amb entrada i moll
    body(-7.4, 5.4, -6.6, -4.1, 3.9, {"s": [(0.2, 1.35, 2.2, 2.7), (-4.8, 2.0, 3.4, 1.3)]}, mat=WALL, bevel=0.0)
    body(-7.4, -4.1, -4.15, 4.2, 3.9, {"w": [(0, 1.4, 3.0, 2.8)]}, mat=WALL, faces="wn", bevel=0.0)
    wins("s", [(-4.8, 2.0, 3.4, 1.3)], 6.6, 2, frame=FRAME, cols=4, wreck=0.0, shut=0.0)
    grille(P, "s", -4.8, 6.59, 2.0, 3.4, 1.4)
    f("s", 0.2, 6.2, 1.35, 2.2, 0.03, 2.7, DARK, 0.0)
    for s in (-1, 1):
        leaf("s", 0.2 + s * 0.55, 6.3, 0.0, 1.08, 2.65, PAINT, "xapa")
    anchor("door", (0.2, -6.6, 0), 0, 2.2, 2.7)
    shopfront("w", 0, 7.4, 3.0, 2.8, closed=1.0, mat=PAINT)
    slab(-7.7, 5.7, -7.0, -4.2, 3.9, 4.12, CONCRETE)
    slab(-7.7, -4.2, -4.2, 4.5, 3.9, 4.115, CONCRETE)
    f("s", 0.2, 7.3, 3.05, 3.6, 1.5, 0.16, CONCRETE, 0.02)
    f("s", 0.2, 7.98, 3.34, 3.6, 0.08, 0.44, "MAT_KcSignBlue", 0.012)
    text("TELECOMUNICACIONES", (0.2, -8.03, 3.25), 0.21, "MAT_KcSignWhite", 0.04)
    anchor("sign", (0.2, -8.1, 3.34))
    anchor("light", (0.2, -7.4, 2.8))
    # Terrat, planta tècnica i màstil
    flat_roof(-b, b, -b, b, h + 0.1, 0.9, mat=BOARD, cap=CONCRETE)
    body(-1.9, 1.9, -1.9, 1.9, h + 2.6, z0=h, t=0.25, mat=COLD, bevel=0.0, collide=False)
    slab(-2.15, 2.15, -2.15, 2.15, h + 2.6, h + 2.8)
    z0, top = h + 2.8, h + 13.0
    red, white = "MAT_KcMetalRed", "MAT_KcMetalCream"
    def leg(i, z):
        r = 1.0 - 0.78 * (z - z0) / (top - z0)
        a = pi / 4 + i * pi / 2
        return Vector((r * cos(a) * 1.2, r * sin(a) * 1.2, z))
    n = 8
    for k in range(n):
        za, zb = z0 + (top - z0) * k / n, z0 + (top - z0) * (k + 1) / n
        mat = red if k % 2 == 0 else white
        for i in range(4):
            add(bar3(leg(i, za), leg(i, zb), 0.07, 0.07, mat, 0.0))
            a, c = (i, i + 1) if k % 2 else (i + 1, i)
            add(bar3(leg(a % 4, za), leg(c % 4, zb), 0.035, 0.035, mat, 0.0))
            add(bar3(leg(i, zb), leg((i + 1) % 4, zb), 0.035, 0.035, mat, 0.0))
    box((0.5, 0.5, 0.06), (0, 0, top + 0.02), STEEL, 0.0)
    cyl(0.05, 3.0, (0, 0, top + 1.45), white, segs=8)
    ball(0.11, (0, 0, top + 2.95), "MAT_KcSignalRed", segs=10)
    anchor("light", (0, 0, top + 3.0))
    for x, y, z, r, a in ((0.95, -0.95, z0 + 3.0, 0.85, 0.25), (-0.95, -0.75, z0 + 4.6, 0.6, -0.7), (0.7, 0.8, z0 + 5.6, 0.5, 2.6), (3.2, -2.8, h + 1.7, 1.0, 0.5)):
        q = (x, y, z)
        if z > z0:
            k = min(range(4), key=lambda i: (leg(i, z) - Vector(q)).length)
            for d in (-0.15, 0.15):
                add(bar3((x, y, z + d * 0.3), leg(k, z + d), 0.06, 0.06, STEEL, 0.0))
        with group(q, (0, 0, a)):
            turn([(0, 0.0), (r * 0.5, 0.05), (r * 0.85, 0.17), (r, 0.27), (r * 0.98, 0.29), (r * 0.8, 0.20), (r * 0.4, 0.07), (0, 0.04)], white, (0, -0.18, 0), (pi / 2, 0, 0), 20)
            for t in (0.0, 2.1, 4.2):
                add(bar3((r * 0.85 * sin(t), -0.40, r * 0.85 * cos(t)), (0, -0.18 - r * 0.8, 0), 0.02, 0.02, STEEL, 0.0))
            cyl(0.06, 0.14, (0, -0.18 - r * 0.8, 0), DARK, (pi / 2, 0, 0), 10)
            add(bar3((0, -0.2, 0), (0, 0.45, 0), 0.09, 0.09, STEEL, 0.0))
    cyl(0.06, 1.7, (3.0, -2.4, h + 0.9), STEEL, segs=10)
    ladder("n", 3.0, b, 4.1, h + 1.2, cage=False)
    downpipe("e", -3.0, b, h - 0.3)
    for z in (6.0, 12.6):
        aircon("n", 0.0, b, z)
    cable((0, 0, z0 + 6), (-6.8, 3.6, 4.2), 0.6)


@asset("KC_Aparcamiento", "Aparcament de tres plantes amb rampes", "edifici", "ensanche")
def aparcamiento():
    """Obert i transitable: rampes rectes apilades a la crugia de llevant."""
    x0, x1, xr, y0, y1, fl = -11.0, 11.0, 7.4, -8.0, 8.0, 2.8
    rng = Random(31)
    slab(x0, x1, y0, y1, -0.08, 0.04, STAINED, 0.0)
    cols = (-10.6, -4.7, 1.3, 7.1)
    for x in cols:
        for y in (-7.55, 0.0, 7.55):
            box((0.42, 0.42, 3 * fl), (x, y, 1.5 * fl), BOARD, 0.03, segs=1)
            solid((0.42, 0.42, 3 * fl), (x, y, 1.5 * fl))
    for y in (-7.75, 7.75):
        box((0.36, 0.36, 3 * fl), (10.75, y, 1.5 * fl), BOARD, 0.03, segs=1)
        solid((0.36, 0.36, 3 * fl), (10.75, y, 1.5 * fl))
    for k in range(1, 4):
        z = k * fl
        slab(x0, xr, y0, y1, z - 0.24, z, CONCRETE, 0.02)
        solid((xr - x0, y1 - y0, 0.24), ((x0 + xr) / 2, 0, z - 0.12))
        for a, b in ((y0, -7.0), (7.0, y1)):
            slab(xr - 0.01, x1, a, b, z - 0.235, z - 0.003, CONCRETE, 0.0)
            solid((x1 - xr, 1.0, 0.24), ((xr + x1) / 2, (a + b) / 2, z - 0.12))
        for x in cols[:3] + (6.9,):
            slab(x - 0.17, x + 0.17, y0 + 0.15, y1 - 0.15, z - 0.52, z - 0.22, BOARD, 0.0)
        ramp(xr + 0.05, x1 - 0.12, -7.0, 7.0, z - fl, z, BOARD, 0.22, 20)
        # Ampits prefabricats; on en falta un hi ha una barana de tub
        for face, o, spans in (("s", 8.0, ((-10.95, -4.8), (-4.6, 1.2), (1.4, 7.3))), ("n", 8.0, ((-10.95, -4.8), (-4.6, 1.2), (1.4, 7.3), (7.5, 10.95))), ("w", 11.0, ((-7.8, -2.7), (-2.5, 2.5), (2.7, 7.8)))):
            for a, b in spans:
                if rng.random() < 0.17:
                    rail(place(face, a, o - 0.12, 0)[:2], place(face, b, o - 0.12, 0)[:2], z, 0.95, "MAT_KcMetalYellow")
                else:
                    f(face, (a + b) / 2, o + 0.02, z + 0.34, b - a, 0.14, 1.12, PAINT if k == 3 else CONCRETE, 0.02)
                    f(face, (a + b) / 2, o + 0.10, z + 0.34, b - a - 0.6, 0.06, 0.24, STAINED, 0.0)
                size = (b - a, 0.16, 1.0) if face in "sn" else (0.16, b - a, 1.0)
                q = place(face, (a + b) / 2, o, z + 0.5)
                solid(size, tuple(q))
        if k < 3:
            for i in range(6):
                slab(-9.6 + i * 2.6, -9.5 + i * 2.6, 3.0, 7.2, z - 0.05, z + 0.006, "MAT_KcSignWhite", 0.0)
        # Vora de rampa: murets a banda i banda
        for x in (xr + 0.02, x1 - 0.08):
            add(loft([[(x + d, y, zz) for y, zz in ((-7.0, z - fl - 0.2), (7.0, z - 0.2), (7.0, z + 0.55), (-7.0, z - fl + 0.55))] for d in (-0.07, 0.07)], "Muret", CONCRETE))
    for i in range(6):
        slab(-9.6 + i * 2.6, -9.5 + i * 2.6, 3.0, 7.2, 0.0, 0.047, "MAT_KcSignWhite", 0.0)
    rail((xr - 0.12, -6.9), (xr - 0.12, 6.9), 3 * fl, 0.95, "MAT_KcMetalYellow")
    solid((0.1, 13.8, 0.95), (xr - 0.12, 0, 3 * fl + 0.48))
    # Caixa d'escala i rètol
    body(-14.0, x0 + 0.02, -3.0, 3.0, 11.6, {"s": [(-12.5, 1.2, 1.2, 2.3)], "w": [(0, 6.4, 1.1, 8.2)]}, t=0.25, mat=WALL, bevel=0.0)
    slab(-14.25, x0 + 0.2, -3.25, 3.25, 11.6, 11.8, CONCRETE)
    f("w", 0, 13.73, 6.4, 1.6, 0.03, 8.5, DARK, 0.0)
    celosia("w", 0, 13.88, 6.4, 1.1, 8.2, 3, 20, CONCRETE, 0.06, 0.14)
    f("s", -12.5, 2.90, 1.2, 1.18, 0.08, 2.28, PAINT, 0.01)
    anchor("door", (-12.5, -3, 0), 0, 1.2, 2.3)
    f("s", -12.5, 3.08, 7.2, 1.5, 0.16, 7.0, "MAT_KcSignBlue", 0.02)
    text("P", (-12.5, -3.17, 9.3), 1.05, "MAT_KcSignWhite", 0.05)
    for i, c in enumerate("GARAJE"):
        text(c, (-12.5, -3.17, 8.25 - i * 0.82), 0.56, "MAT_KcSignWhite", 0.05)
    anchor("sign", (-12.5, -3.2, 7.2))
    # Garita i barrera
    box((1.5, 1.7, 1.0), (5.3, -6.4, 0.54), PAINT, 0.03)
    box((1.4, 1.6, 1.0), (5.3, -6.4, 1.5), "MAT_GlassDirty", 0.0)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.08, 0.08, 1.05), (5.3 + sx * 0.70, -6.4 + sy * 0.80, 1.52), FRAME, 0.0)
    box((1.75, 1.95, 0.12), (5.3, -6.4, 2.08), CONCRETE, 0.02)
    solid((1.5, 1.7, 2.1), (5.3, -6.4, 1.05))
    box((0.3, 0.4, 1.0), (4.2, -7.3, 0.53), "MAT_KcMetalYellow", 0.03)
    add(bar3((4.2, -7.55, 0.9), (1.7, -7.55, 3.0 - 0.75), 0.07, 0.05, "MAT_KcMetalRed", 0.0))
    solid((0.3, 0.4, 1.0), (4.2, -7.3, 0.53))
    for x in (-7.6, -1.7):
        box((1.3, 0.12, 0.10), (x, 0.0, 2.52), "MAT_LampWarm", 0.0)
        anchor("light", (x, 0, 2.4))
    water_tank(-8.0, 6.0, 3 * fl, 0.6, 1.0)
