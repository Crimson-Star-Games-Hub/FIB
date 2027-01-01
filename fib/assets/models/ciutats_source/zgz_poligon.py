"""Zaragoza, El Polígono: nau taller, menjador i safareig. Els tributaris hi treballen, hi mengen i hi renten; tot té número."""
from zgz_parts2 import *  # noqa: F401,F403


def vault(x0, x1, w, z, rise, mat, t=0.10, n=14, y=0.0, rib=None, step=2.0):
    """Coberta corba rebaixada al llarg de l'eix X; torna la funció d'alçada segons y."""
    r = (w * w / 4 + rise * rise) / (2 * rise)
    a1 = acos_((r - rise) / r)

    def zy(q):
        return z + (r * r - q * q) ** 0.5 - (r - rise)
    ang = [-a1 + 2 * a1 * i / n for i in range(n + 1)]
    up = [(r * sin(a), z - (r - rise) + r * cos(a)) for a in ang]
    dn = [((r - t) * sin(a), z - (r - rise) + (r - t) * cos(a)) for a in reversed(ang)]
    if mat:
        L._shade(add(loft([[(x, y + p, q) for p, q in up + dn] for x in (x0, x1)], "Volta", mat)), 40.0)
    if rib:
        m = round((x1 - x0) / step)
        for i in range(m + 1):
            x = x0 + 0.05 + (x1 - x0 - 0.10) * i / m
            rows = []
            for a in ang:
                c, s = (r - 0.02) * cos(a), (r - 0.02) * sin(a)
                c2, s2 = (r + 0.07) * cos(a), (r + 0.07) * sin(a)
                rows.append([(x - 0.04, y + s, z - (r - rise) + c), (x + 0.04, y + s, z - (r - rise) + c), (x + 0.04, y + s2, z - (r - rise) + c2), (x - 0.04, y + s2, z - (r - rise) + c2)])
            L._shade(add(loft(rows, "Nervi", rib)), 20.0)
    return zy


def bench_long(x, y, z, w, yaw=0.0):
    """Banc corregut de taulons sobre peus d'acer."""
    with group((x, y, z), (0, 0, yaw)):
        many_top([(0, -0.085, w, 0.15), (0, 0.085, w, 0.15)], 0.42, 0.045, WOOD)
        many_top([(q * (w / 2 - 0.25), 0, 0.06, 0.30) for q in (-1, 1)], 0.0, 0.42, GREEND)


def table_long(x, y, z, w, number, d=0.80, h=0.75):
    """Taula correguda numerada de tauler de zinc."""
    with group((x, y, z)):
        box((w, d, 0.05), (0, 0, h), "MAT_KcCorrugatedZinc", 0)
        many_top([(0, s * (d / 2 - 0.02), w, 0.04) for s in (-1, 1)], h - 0.08, 0.07, GREEN)
        many_top([(q * (w / 2 - 0.35), s * 0.24, 0.07, 0.07) for q in (-1, 1) for s in (-1, 1)], 0.0, h - 0.03, GREEND)
        number_tag("s", 0, d / 2, h - 0.13, number, 0.10)


@asset("ZGZ_NauTaller", "Nau taller de sostre corb", "edifici", "zaragoza", budget=18000)
def nau_taller():
    """Taller de 16 × 12 m amb volta de zinc i front obert: dos torns, banc llarg, polipast i tubs en curs. S'hi entra a peu pla."""
    X, Y0, Y1, H, RISE = 8.0, -6.0, 6.0, 4.6, 2.7
    box((2 * X, 12.0, 0.14), (0, 0, 0.03), COND, 0)
    solid((2 * X, 12.0, 0.10), (0, 0, 0.05))
    ws = [-6.0 + 3.0 * i for i in range(5)]
    shell(-X, X, Y0, Y1, H, {"n": [rect_hole(u, 1.5, 2.2, 1.9) for u in ws], "s": [], "e": [rect_hole(u, 1.5, 2.0, 1.9) for u in (-3.6, 0.0, 3.6)], "w": [rect_hole(u, 1.5, 2.0, 1.9) for u in (-3.6, 0.0, 3.6)]}, t=0.35, faces="new", mat=ARAG, collide="parets")
    zy = vault(-X - 0.45, X + 0.45, 12.9, H - 0.15, RISE, ZN, 0.10, 16, 0.0, GREEND, 1.87)
    solid((2 * X + 0.9, 12.6, 1.2), (0, 0, H + 0.6))
    solid((2 * X + 0.9, 7.0, 1.4), (0, 0, H + 1.8))
    for face, us, o, w, c in (("n", ws, Y1, 2.2, 0), ("e", (-3.6, 0.0, 3.6), X, 2.0, 0), ("w", (-3.6, 0.0, 3.6), X, 2.0, 0)):
        for u in us:
            pane(face, u, 2.45, w, 1.9, o - 0.2, 4, 3, GREEN, back=True)
            f(face, u, o + 0.02, 1.45, w + 0.2, 0.18, 0.09, CON, 0.0)
            f(face, u, o + 0.02, 3.51, w + 0.3, 0.12, 0.20, CON, 0.0)
        ln = 2 * X if face == "n" else 12.0
        ext = 0.08 if face == "n" else 0
        f(face, 0, o + 0.02, 0.35, ln + 2 * ext, 0.12, 0.7, CON, 0.0)
        f(face, 0, o + 0.03, H - 0.16, ln + 2 * ext, 0.14, 0.32, CON, 0.0)
        ps = [-7.8, -4.5, -1.5, 1.5, 4.5, 7.8] if face == "n" else [-5.8, -1.8, 1.8, 5.8]
        many(face, [(u, o + 0.05, (0.7 + H - 0.3) / 2, 0.40, 0.16, H - 1.0) for u in ps], ARAG)
    # Testeres: timpà de totxo amb ull de vidre
    for face in "ew":
        pts = [(-5.98, H - 0.02), (5.98, H - 0.02)] + [(5.98 - 11.96 * i / 14, zy(5.98 - 11.96 * i / 14) - 0.07) for i in range(15)]
        add(flat(face, pts, X - 0.35, X, ARAG))
        disc(face, 0, X + 0.012, H + 1.05, 0.95, GLASS, 16)
        ribbon(face, [(0.98 * cos(tau * i / 16), H + 1.05 + 0.98 * sin(tau * i / 16)) for i in range(16)], X - 0.02, 0.18, 0.14, CON, True)
        slats(face, [(0, X + 0.03, H + 1.05, 1.9, 0.05, 0.06), (0, X + 0.03, H + 1.05, 0.06, 0.05, 1.9)], GREEN)
    # Front obert: encavallada de gelosia, pilars i portes corredisses recollides
    beam((-X + 0.3, Y0 + 0.12, H - 0.02), (X - 0.3, Y0 + 0.12, H - 0.02), 0.30, 0.18, GREEN, 0.03)
    for x in (-X + 0.2, -2.7, 2.7, X - 0.2):
        box((0.30, 0.30, H), (x, Y0 + 0.17, H / 2), GREEN, 0)
        box((0.50, 0.50, 0.5), (x, Y0 + 0.17, 0.3), CON, 0)
        solid((0.4, 0.4, H), (x, Y0 + 0.17, H / 2))
    f("s", 0, 6.53, H + 0.20, 8.6, 0.08, 0.78, GREEN, 0.0)
    f("s", 0, 6.545, H - 0.17, 8.7, 0.09, 0.06, GREEND, 0.0)
    for u in (-X + 0.9, X - 0.9):
        f("s", u, -Y0 - 0.36, 2.2, 1.6, 0.08, 4.1, GREEN, 0.0)
        many("s", [(u, -Y0 - 0.30, z, 1.5, 0.05, 0.12) for z in (0.35, 1.5, 2.7, 4.05)], GREEND)
        pane("s", u, 3.4, 1.1, 1.0, -Y0 - 0.31, 3, 2, GREEND)
        solid((1.6, 0.15, 4.1), (u, Y0 + 0.36, 2.2))
    words("s", 0.45, 6.57, H + 0.02, "TALLER 4 · TUBERÍA", 0.42, WHITE, 0.03, 4)
    emblem_cde("s", -3.65, 6.57, H + 0.20, 0.27, WHITE, 0.03)
    anchor("sign", (0, -6.6, H + 0.2))
    anchor("door", (0, Y0, 0.1), 0, 5.0, 4.2)
    # Costelles interiors amb tirant
    for x in (-5.3, -2.7, 0.0, 2.7, 5.3):
        ribbon("w", [(-5.7 + 11.4 * i / 12, zy(-5.7 + 11.4 * i / 12) - 0.20) for i in range(13)], -x - 0.05, 0.18, 0.10, GREEN)
        cable((x, -5.8, H - 0.1), (x, 5.8, H - 0.1), 0.0, 0.025, GREEND, 2)
        cable((x, 0, H - 0.1), (x, 0, zy(0) - 0.2), 0.0, 0.018, GREEND, 2)
    for x in (-4.0, 4.0):
        for y in (-2.5, 2.5):
            box((0.16, 1.5, 0.10), (x, y, H - 0.35), GREEND, 0)
            box((0.10, 1.36, 0.04), (x, y, H - 0.41), LAMP, 0)
            for q in (-0.5, 0.5):
                cable((x, y + q, H - 0.3), (x, y + q, zy(y + q) - 0.1), 0.0, 0.012, DARK, 2)
            anchor("light", (x, y, H - 0.6))
    # Pont grua amb un tub penjat
    for y in (-3.6, 3.6):
        box((2 * X - 0.8, 0.16, 0.26), (0, y, 4.0), GREEND, 0)
        for x in (-X + 0.42, X - 0.42):
            box((0.24, 0.16, 0.5), (x, y, 3.75), GREEND, 0)
        for x in (-5.3, 0.0, 5.3):
            box((0.05, 0.05, zy(y) - 4.2), (x, y, (4.1 + zy(y) - 0.12) / 2), GREEND, 0)
    box((0.30, 7.5, 0.34), (1.2, 0, 4.28), ORANGE, 0)
    box((0.55, 0.8, 0.40), (1.2, -0.4, 3.98), GREEND, 0.0)
    for d in (-0.75, 0.75):
        add(bar3((1.2, -0.4, 3.8), (1.2 + d, -0.4, 2.85), 0.03, 0.03, STEEL, 0.0))
    cyl(0.32, 2.6, (1.2, -0.4, 2.55), GREEN, AXIS["x"], 16)
    for x in (-0.05, 2.45):
        flange((x, -0.4, 2.55), "x", 0.32, 0.07, GREEND, 8, 0.08, 1 if x > 0 else -1)
    # Dos torns numerats
    for k, x in enumerate((-4.6, -4.6)):
        y = -2.4 + 3.4 * k
        box((2.6, 0.62, 0.62), (x, y, 0.42), GREEN, 0)
        box((2.7, 0.72, 0.10), (x, y, 0.77), GREEND, 0)
        box((0.62, 0.62, 0.72), (x - 1.0, y, 1.16), GREEN, 0.03, segs=1)
        turn([(0, 0), (0.24, 0), (0.24, 0.10), (0.14, 0.14), (0.14, 0.18), (0, 0.18)], STEEL, (x - 0.69, y, 1.18), AXIS["x"], 14)
        cyl(0.085, 1.30, (x + 0.02, y, 1.18), STEEL, AXIS["x"], 10)
        box((0.36, 0.46, 0.50), (x + 0.80, y, 1.06), GREEN, 0.02, segs=1)
        box((0.40, 0.66, 0.22), (x + 0.1, y - 0.06, 0.92), GREEND, 0)
        handwheel((x + 0.1, y - 0.44, 0.92), 0.12, "y")
        cyl(0.02, 0.14, (x + 0.1, y - 0.40, 0.92), STEEL, AXIS["y"], 6)
        words("s", x - 1.0, -y + 0.31, 1.10, "T%d" % (k + 1), 0.22, WHITE)
        solid((2.7, 0.75, 1.4), (x, y, 0.75))
        anchor("npc", (x + 0.1, y - 1.0, 0.1), 180)
    # Banc de treball al fons amb caragols, eines i tubs apilats
    box((6.4, 0.9, 0.08), (2.6, 5.05, 0.92), WOOD, 0)
    many_top([(-0.4 + 1.5 * i, 5.05, 0.10, 0.7) for i in range(5)], 0.05, 0.84, GREEND)
    box((6.0, 0.6, 0.05), (2.6, 5.05, 0.40), WOOD, 0)
    solid((6.4, 0.9, 0.95), (2.6, 5.05, 0.5))
    for x in (0.4, 2.6, 4.8):
        box((0.20, 0.34, 0.16), (x, 4.75, 1.04), GREEND, 0)
        for q in (0.0, 0.16):
            box((0.24, 0.06, 0.12), (x, 4.62 + q, 1.17), STEEL, 0)
        cyl(0.015, 0.36, (x, 4.585, 1.12), STEEL, AXIS["x"], 6)
    f("s", 2.6, -5.62, 1.42, 0.0 + 0.5, 0.06, 0.5, GREEN, 0.0)
    words("s", 2.6, -5.59, 1.30, "4", 0.32, WHITE)
    rng = Random(7)
    for i in range(9):
        x = 0.0 + 0.62 * i
        if abs(x - 2.6) > 0.3:
            h = rng.uniform(0.10, 0.26)
            box((rng.uniform(0.14, 0.34), 0.2, h), (x, 5.25, 0.958 + h / 2), (GREEN, ORANGE, WOOD, STEEL)[i % 4], 0)
    for row, cnt in enumerate((4, 3, 2)):
        for i in range(cnt):
            y, z = 1.9 + 0.46 * i + 0.23 * row, 0.33 + 0.39 * row
            turn([(0.15, -1.6), (0.22, -1.6), (0.22, 1.6), (0.15, 1.6)], (GREEN, WATER, GREEN)[row], (5.6, y, z), AXIS["x"], 12, 30)
            for s in (-1, 1):
                cyl(0.15, 0.05, (5.6 + s * 1.58, y, z), DARK, AXIS["x"], 10)
    for s in (-1, 1):
        many_top([(5.6 + s * 1.1, 2.6, 0.12, 2.1)], 0.08, 0.05, TIMBER)
        for q in (1.60, 3.60):
            box((0.12, 0.08, 0.4), (5.6 + s * 1.1, q, 0.28), TIMBER, 0)
    solid((3.3, 2.0, 1.2), (5.6, 2.6, 0.65))
    # Línies pintades, ventiladors, número i megafonia
    many_top([(0, -4.6, 15.0, 0.10), (-2.7, -1.2, 0.10, 6.9), (3.4, -1.2, 0.10, 6.9)], 0.099, 0.006, ORANGE)
    for x in (-4.0, 0.0, 4.0):
        turn([(0.34, 0), (0.34, 0.6), (0.52, 0.64), (0.52, 0.72), (0.28, 0.98), (0, 1.02)], ZINC, (x, 0, zy(0) - 0.05), segs=12, angle=35)
    horn_speaker((X - 0.7, Y0 - 0.25, H + 0.75), 0.3, 1.2)
    box((0.08, 0.30, 0.40), (X - 0.7, Y0 - 0.08, H + 0.55), GREEN, 0)
    inventory_plate("e", 1.8, X + 0.125, 1.75, "CE-0404", 0.09)


@asset("ZGZ_Menjador", "Menjador col·lectiu", "edifici", "zaragoza", budget=18000)
def menjador():
    """Menjador de torns de 14 × 9 m, amb sis taules numerades, línia de servei i fumera. S'hi entra per dues portes: entrada i sortida."""
    X, Y0, Y1, H = 7.0, -4.5, 4.5, 3.9
    box((2 * X + 0.3, 9.3, 0.16), (0, 0, 0.0), CON, 0)
    solid((2 * X, 9.0, 0.08), (0, 0, 0.04))
    big = [rect_hole(u, 1.05, 2.3, 1.9) for u in (-2.7, 0.0, 2.7)]
    dr = [rect_hole(u, 0.0, 1.35, 2.35) for u in (-5.6, 5.6)]
    shell(-X, X, Y0, Y1, H, {"s": big + dr, "n": [rect_hole(u, 1.9, 1.6, 0.9) for u in (-5.2, -2.6)] + [rect_hole(5.6, 0, 1.05, 2.15)], "e": [rect_hole(-1.6, 1.05, 2.3, 1.9)], "w": [rect_hole(u, 1.05, 2.3, 1.9) for u in (-2.4, 1.4)]}, t=0.3, mat="MAT_KcStuccoWhite", collide="parets")
    for face, w, o in (("s", 2 * X, -Y0), ("n", 2 * X, Y1), ("e", 9.0, X), ("w", 9.0, X)):
        cuts = [(-w / 2 - (0.05 if face in "sn" else 0), w / 2 + (0.05 if face in "sn" else 0))]
        if face == "s":
            cuts = [(-X - 0.05, -6.3), (-4.9, 4.9), (6.3, X + 0.05)]
        if face == "n":
            cuts = [(-X - 0.05, 5.05), (6.15, X + 0.05)]
        for a, b in cuts:
            f(face, (a + b) / 2, o + 0.01, 0.48, b - a, 0.10, 0.96, ARAG, 0.0)
            f(face, (a + b) / 2, o + 0.02, 1.0, b - a, 0.16, 0.07, CON, 0.0)
        f(face, 0, o + 0.01, H - 0.12, w + (0.14 if face in "sn" else 0), 0.12, 0.26, CON, 0.0)
    for face, us, o in (("s", (-2.7, 0.0, 2.7), -Y0), ("e", (-1.6,), X), ("w", (-2.4, 1.4), X)):
        for u in us:
            pane(face, u, 2.0, 2.3, 1.9, o - 0.15, 4, 2, GREEN, "MAT_KcGlassClear")
    for u in (-5.2, -2.6):
        pane("n", u, 2.35, 1.6, 0.9, Y1 - 0.15, 3, 1, GREEN)
    # Coberta plana volada amb llanterna ventilada
    box((2 * X + 1.0, 10.2, 0.22), (0, -0.1, H + 0.10), CON, 0)
    for face, w, o in (("s", 2 * X + 1.0, 5.2), ("n", 2 * X + 1.0, 5.0), ("e", 10.2, X + 0.5), ("w", 10.2, X + 0.5)):
        f(face, 0 if face in "sn" else -0.1, o + 0.01, H + 0.10, w + (0.08 if face in "sn" else 0), 0.06, 0.30, GREEN, 0.0)
    solid((2 * X + 1.0, 10.2, 0.3), (0, -0.1, H + 0.12))
    for face, o in (("s", 1.5), ("n", 1.5)):
        slats(face, [(0, o - 0.02, H + 0.35 + 0.15 * k, 9.0, 0.10, 0.05) for k in range(5)], GREEN, back=True)
        f(face, 0, o - 0.14, H + 0.62, 9.0, 0.02, 0.85, GLASS, 0.0)
    for x in (-4.5, 4.5):
        box((0.10, 3.0, 0.95), (x, 0, H + 0.66), GREEN, 0)
    L._shade(add(loft([[(x, y, z) for y, z in ((-1.85, H + 1.12), (0, H + 1.55), (1.85, H + 1.12), (1.85, H + 1.04), (0, H + 1.47), (-1.85, H + 1.04))] for x in (-4.8, 4.8)], "Llanterna", ZN)), 20)
    solid((9.6, 3.6, 1.2), (0, 0, H + 0.85))
    # Portes: entrada i sortida, amb fulla oberta enganxada a la paret
    for u, t in ((-5.6, "ENTRADA"), (5.6, "SALIDA")):
        for s in (-1, 1):
            f("s", u + s * 0.73, -Y0 + 0.02, 1.2, 0.11, 0.36, 2.4, GREEND, 0.0)
        f("s", u, -Y0 + 0.02, 2.42, 1.57, 0.36, 0.12, GREEND, 0.0)
        f("s", u, -Y0 + 0.05, 2.80, 1.7, 0.08, 0.40, GREEN, 0.0)
        words("s", u, -Y0 + 0.09, 2.69, t, 0.24, WHITE)
        s = 1 if u < 0 else -1
        with group((u - s * 0.66, Y0 + 0.05, 0), (0, 0, s * -1.30)):
            box((1.25, 0.06, 2.25), (s * 0.63, 0, 1.22), GREEN, 0)
            many("s", [(s * 0.63, 0.04, 1.75, 0.7, 0.03, 0.7)], GLASS)
        bulkhead("s", u, -Y0, 3.25, 0.5)
        anchor("door", (u, Y0, 0.08), 0, 1.3, 2.3)
    f("s", 0, -Y0 + 0.62, H + 0.52, 6.2, 0.10, 0.66, GREEN, 0.0)
    words("s", 0.35, -Y0 + 0.67, H + 0.35, "COMEDOR 2", 0.42, WHITE, 0.03, 3)
    emblem_cde("s", -2.2, -Y0 + 0.67, H + 0.52, 0.22, WHITE, 0.03)
    anchor("sign", (0, Y0 - 0.8, H + 0.5))
    # Taules numerades amb plats, i bancs
    for i in range(6):
        x, y = (-3.9, 0.0, 3.9)[i % 3], (-2.7, -0.55)[i // 3]
        table_long(x, y, 0.08, 2.9, str(i + 1))
        for s in (-1, 1):
            bench_long(x, y + s * 0.68, 0.08, 2.8)
        solid((2.9, 0.85, 0.78), (x, y, 0.47))
        for s in (-1, 1):
            solid((2.8, 0.34, 0.46), (x, y + s * 0.68, 0.31))
        for k in range(3):
            turn([(0, 0), (0.09, 0), (0.12, 0.035), (0, 0.02)], WHITE, (x - 0.95 + 0.95 * k, y - 0.2 + 0.4 * (k % 2), 0.858), segs=8, angle=50)
            cyl(0.035, 0.09, (x - 0.75 + 0.95 * k, y - 0.1 + 0.2 * (k % 2), 0.90), GREEN, segs=6)
    # Línia de servei: taulell calent, perols, campana i envà de cuina amb passaplats
    box((9.0, 0.75, 0.86), (-1.3, 1.75, 0.51), GREEN, 0)
    box((9.1, 0.95, 0.06), (-1.3, 1.68, 0.97), "MAT_KcCorrugatedZinc", 0)
    many("s", [(-5.4 + 0.92 * i, -1.36, 0.52, 0.84, 0.03, 0.66) for i in range(9)], GREEND)
    for z in (0.76, 0.83):
        cyl(0.02, 9.0, (-1.3, 1.10, z), STEEL, AXIS["x"], 6)
    for x in (-5.6, -2.7, 0.2, 3.0):
        box((0.04, 0.32, 0.04), (x, 1.25, 0.78), STEEL, 0)
    for i in range(5):
        x = -4.9 + 1.55 * i
        turn([(0, 0), (0.27, 0), (0.29, 0.30), (0.31, 0.32), (0.27, 0.32), (0.26, 0.22), (0, 0.22)], (STEEL, WHITE)[i % 2], (x, 1.80, 1.0), segs=12, angle=40)
        turn([(0, 0), (0.255, 0)], ("MAT_KcSignRed", "MAT_KcDryLeaf", "MAT_KcSandbag")[i % 3], (x, 1.80, 1.245), segs=12)
    solid((9.1, 1.0, 1.0), (-1.3, 1.68, 0.55))
    box((8.6, 1.0, 0.36), (-1.3, 2.0, 2.68), GREEN, 0)
    box((8.6, 0.05, 0.16), (-1.3, 1.52, 2.44), GREEND, 0)
    for x in (-5.0, 2.4):
        for y in (1.6, 2.4):
            cable((x, y, 2.8), (x, y, H), 0.0, 0.015, DARK, 2)
    for i in range(5):
        words("s", -4.9 + 1.55 * i, -1.495, 2.60, "ABCDE"[i], 0.18, WHITE)
    box((9.8, 0.14, H - 0.05), (-1.95, 2.85, H / 2), GLAZEW, 0)
    solid((9.8, 0.2, H), (-1.95, 2.85, H / 2))
    box((0.7, 0.7, 2.6), (-4.4, 3.4, H + 0.9), ARAG, 0)
    box((0.86, 0.86, 0.10), (-4.4, 3.4, H + 2.2), CON, 0)
    turn([(0.2, 0), (0.2, 0.4), (0.3, 0.44), (0.3, 0.5), (0, 0.65)], ZINC, (-4.4, 3.4, H + 2.24), segs=10, angle=35)
    anchor("smoke", (-4.4, 3.4, H + 3.1))
    box((1.0, 0.7, 0.45), (2.2, 3.4, H + 0.42), GREEND, 0)
    anchor("npc", (-1.3, 2.4, 0.08), 0)
    for x in (-3.9, 0.0, 3.9):
        box((1.9, 0.16, 0.08), (x, -1.6, 3.02), GREEND, 0)
        box((1.8, 0.10, 0.04), (x, -1.6, 2.97), LAMP, 0)
        for q in (-0.7, 0.7):
            cable((x + q, -1.6, 3.05), (x + q, -1.6, H), 0.0, 0.012, DARK, 2)
        anchor("light", (x, -1.6, 2.8))
    steel_door("n", 5.6, Y1, 1.05, 2.12, 0.02, "C")
    for i, x in enumerate((-6.2, -4.95)):
        turn([(0, 0), (0.30, 0), (0.33, 0.85), (0.36, 0.88), (0.36, 0.94), (0, 1.0)], GREEN, (x, 5.0, 0), segs=12, angle=40)
        solid((0.65, 0.65, 0.95), (x, 5.0, 0.48))
    inventory_plate("s", 4.3, -Y0, 2.6, "CE-0412", 0.09)


@asset("ZGZ_Safareig", "Safareig col·lectiu", "carrer", "zaragoza", budget=11000)
def safareig():
    """Safareig cobert de 9 × 5 m: dues piques llargues amb vuit places numerades, aigua corrent i bugada estesa."""
    X, H = 4.5, 3.1
    box((2 * X + 0.6, 5.4, 0.16), (0, 0, 0.0), CON, 0)
    solid((2 * X + 0.6, 5.4, 0.08), (0, 0, 0.04))
    # Bassa doble: rentar i esbandir
    for y0, y1 in ((-1.10, -0.95), (-0.08, 0.08), (0.95, 1.10)):
        box((7.4, y1 - y0, 0.78), (0, (y0 + y1) / 2, 0.45), ALAB, 0)
    for s in (-1, 1):
        box((0.16, 2.2, 0.78), (s * 3.70, 0, 0.45), ALAB, 0)
    box((7.3, 2.1, 0.2), (0, 0, 0.17), GLAZEG, 0)
    for s in (-1, 1):
        water(-3.62, 3.62, min(s * 0.08, s * 0.95), max(s * 0.08, s * 0.95), 0.25, 0.70)
    solid((7.6, 2.25, 0.85), (0, 0, 0.45))
    for s, face in ((-1, "s"), (1, "n")):
        for i in range(4):
            u = -2.7 + 1.8 * i
            # Pedra de rentar inclinada amb estries, número i sifó
            with group((u, s * 1.06, 0.84), (s * -0.32, 0, 0)):
                box((0.95, 0.66, 0.07), (0, 0, 0), ALAB, 0)
                many_top([(0, -0.24 + 0.08 * k, 0.78, 0.035) for k in range(7)], 0.034, 0.014, "MAT_KcLimestone")
            f(face, u, 1.10 + 0.02, 0.50, 0.34, 0.05, 0.30, GREEN, 0.0)
            words(face, u, 1.145, 0.41, str(i + 1 + (4 if s > 0 else 0)), 0.18, WHITE)
        f(face, 0, 1.10, 0.13, 7.5, 0.10, 0.10, COND, 0.0)
        many_top([(0, s * 1.75, 7.6, 0.16)], 0.079, 0.010, GREEND)
    # Canonada d'alimentació amb aixetes
    run((-3.6, 0, 1.55), (3.6, 0, 1.55), 0.07, WATER)
    for x in (-3.55, 0.0, 3.55):
        cyl(0.05, 0.86, (x, 0, 1.18), WATER, segs=8)
        flange((x, 0, 0.85), "z", 0.05, 0.03, GREEND, 6, 0.06)
    for i in range(4):
        x = -2.7 + 1.8 * i
        for s in (-1, 1):
            pipe([(x + 0.4, 0, 1.55), (x + 0.4, s * 0.30, 1.55), (x + 0.4, s * 0.30, 1.36)], 0.025, "MAT_KcBrassPolished", 0.08, 6, 2)
            if (i + s) % 3 == 0:
                cyl(0.02, 0.70, (x + 0.4, s * 0.30, 1.02), "MAT_KcGlassFrost", segs=6)
        handwheel((x + 0.4, 0, 1.68), 0.06, "z")
        cyl(0.012, 0.1, (x + 0.4, 0, 1.63), STEEL, segs=6)
    # Pilars, encavallades i coberta de teula de dues aigües
    for x in (-X + 0.15, 0.0, X - 0.15):
        for s in (-1, 1):
            box((0.42, 0.42, 0.95), (x, s * 2.35, 0.50), ARAG, 0)
            box((0.50, 0.50, 0.08), (x, s * 2.35, 1.0), ALAB, 0)
            box((0.20, 0.20, H - 0.9), (x, s * 2.35, (H + 1.0) / 2), TIMBER, 0)
            solid((0.45, 0.45, H), (x, s * 2.35, H / 2))
            for q in (-1, 1):
                if abs(x + q * 0.7) < X:
                    add(bar3((x, s * 2.35, H - 0.75), (x + q * 0.65, s * 2.35, H - 0.05), 0.11, 0.11, TIMBER, 0.0))
        box((0.18, 5.6, 0.22), (x, 0, H + 0.12), TIMBER, 0)
        for s in (-1, 1):
            add(bar3((x, s * 2.75, H + 0.18), (x, 0, H + 1.35), 0.14, 0.18, TIMBER, 0.0))
            add(bar3((x, s * 1.25, H + 0.22), (x, 0, H + 0.62), 0.10, 0.12, TIMBER, 0.0))
        box((0.16, 0.16, 1.2), (x, 0, H + 0.78), TIMBER, 0)
    for s in (-1, 1):
        box((2 * X + 0.5, 0.20, 0.22), (0, s * 2.35, H + 0.02), TIMBER, 0)
        for i in range(12):
            x = -X - 0.15 + (2 * X + 0.3) * i / 11
            add(bar3((x, s * 2.92, H + 0.20), (x, 0, H + 1.45), 0.07, 0.09, TIMBER, 0.0))
    pan_roof((-X - 0.4, -3.15, H + 0.24), (X + 0.4, -3.15, H + 0.24), (-X - 0.4, 0, H + 1.60), (X + 0.4, 0, H + 1.60), 0.40, 3)
    pan_roof((X + 0.4, 3.15, H + 0.24), (-X - 0.4, 3.15, H + 0.24), (X + 0.4, 0, H + 1.60), (-X - 0.4, 0, H + 1.60), 0.40, 3)
    add(bar3((-X - 0.42, 0, H + 1.635), (X + 0.42, 0, H + 1.635), 0.34, 0.16, TILEROOF, 0.0))
    solid((2 * X + 0.8, 6.2, 0.8), (0, 0, H + 0.7))
    # Rètol, llums, bugada estesa i cossis
    f("s", 2.18, 2.50, H - 0.30, 2.9, 0.05, 0.42, GREEN, 0.0)
    for q in (1.0, 3.36):
        f("s", q, 2.46, H - 0.08, 0.05, 0.05, 0.16, GREEND, 0.0)
    words("s", 2.18, 2.525, H - 0.40, "LAVADERO 6", 0.25, WHITE, 0.02)
    for x in (-2.25, 2.25):
        box((1.5, 0.14, 0.08), (x, 0, H - 0.02), GREEND, 0)
        box((1.4, 0.09, 0.04), (x, 0, H - 0.07), LAMP, 0)
        for q in (-0.6, 0.6):
            box((0.03, 0.03, 0.75), (x + q, 0, H + 0.35), DARK, 0)
        box((4.35, 0.10, 0.10), (x * 0.97, 0, H + 0.70), TIMBER, 0)
        anchor("light", (x, 0, H - 0.3))
    cable((-X + 0.15, 2.35, 2.35), (0.0, 2.35, 2.35), 0.10, 0.010, WHITE, 6)
    cable((0.0, 2.35, 2.35), (X - 0.15, 2.35, 2.35), 0.10, 0.010, WHITE, 6)
    items = ((-3.55, 1.0, 1.25, WHITE), (-2.45, 0.8, 0.95, WATER), (-1.35, 1.0, 1.2, "MAT_KcClothWhite"), (0.95, 0.9, 1.1, CANVAS), (2.1, 1.1, 1.25, "MAT_KcClothWhite"), (3.35, 0.8, 0.9, GREEN))
    for k, (u, w, h, m) in enumerate(items):
        top_ = 2.35 - 0.10 * (1 - ((abs(u) - 2.17) / 2.17) ** 2) + 0.015
        sheet(lambda a, b, u=u, w=w, h=h, k=k, t=top_: (u + (a - 0.5) * w, 2.35 + 0.05 * b * sin(a * 8 + k) + 0.05 * b, t - h * b), 7, 4, 0.012, m)
    for x, y, m in ((-3.9, -1.75, GREEN), (1.0, -1.72, "MAT_KcCorrugatedZinc"), (3.0, 1.80, GREEN)):
        turn([(0, 0.02), (0.24, 0.02), (0.32, 0.30), (0.34, 0.31), (0.34, 0.33), (0.30, 0.31), (0.23, 0.06), (0, 0.06)], m, (x, y, 0.08), segs=14, angle=40)
        cushion((0.44, 0.40, 0.16), (x, y, 0.32), "MAT_KcClothWhite", 0.4, (0, 0, x), 0.05, 0.02, 5)
    anchor("npc", (-0.9, -1.75, 0.08), 180)
    anchor("npc", (2.7, 1.75, 0.08), 0)
    inventory_plate("w", 0.0, 3.78, 0.6, "CE-0420", 0.08)
