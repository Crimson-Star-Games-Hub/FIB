"""Puerto Hundido, fites modernes i interior: estació, Mercat Central, museu de costelles i sala de la Llotja."""
from kit_arrabal_mercado import crate, fish

from vlc_parts import *  # noqa: F401,F403

IRONG, GLASSD, MOSAIC = "MAT_KcIronGreen", "MAT_KcGlassDome", "MAT_KcTrencadis"


def garland(face, u0, u1, o, z, n, sag=0.28, seed=0):
    """Garlanda ceràmica de taronges i fulles entre dos claus."""
    add(tube([place(face, u0 + (u1 - u0) * i / 12, o + 0.01, z - sag * 4 * (i / 12) * (1 - i / 12)) for i in range(13)], 0.045, P_GREEN, 1, 5))
    for i in range(n):
        t = (i + 0.5) / n
        u, zz = u0 + (u1 - u0) * t, z - sag * 4 * t * (1 - t)
        a = -sag * 4 * (1 - 2 * t) / (u1 - u0)
        for s in (-1, 1):
            q = Vector((0.24, s * 0.12 + a * 0.2))
            r = Vector((-q.y, q.x)) * 0.32
            add(flat(face, [(u, zz), (u + q.x * 0.5 + r.x, zz + q.y * 0.5 + r.y), (u + q.x, zz + q.y), (u + q.x * 0.5 - r.x, zz + q.y * 0.5 - r.y)][::-1], o - 0.02, o + 0.03, P_GREEN, "Fulla"))
        if i % 2 == seed % 2:
            ball(0.105, place(face, u, o + 0.04, zz - 0.04), "MAT_FruitOrange", segs=7)


@asset("VLC_EstacioTaronges", "Façana de l'estació amb taronges de ceràmica", "edifici", "valencia", budget=26000)
def estacio():
    """32 × 6 m i 14 m d'alt, de dues cares: tres arcs passants (terra a 0,60 m) i torretes als caps."""
    y0, y1, o = -3.0, 3.0, 3.0
    h = 8.2
    door = [rect_hole(u, 0, 3.0, 5.2) for u in (-4.2, 0.0, 4.2)]
    wl = [rect_hole(u, 1.9, 1.5, 3.1) for u in (-11.2, -8.6, 8.6, 11.2)]
    wu = [rect_hole(u, 6.0, 1.5, 1.3) for u in (-11.2, -8.6, 8.6, 11.2)]
    x1 = 13.0
    for face in "sn":
        add(wall(face, -x1, x1, 0, h, o - 0.5, o, "MAT_KcStuccoCream", door + wl + wu, None, 0.0))
        for u in (-4.2, 0.0, 4.2):
            c = arch_panel(face, u, 0, 3.0, 5.2, 3.65, "mig", o - 0.5, o, "MAT_KcStuccoCream", None, 14)
            arch_band(face, c, o, 0.42, 0.10, P_GREEN if face == "s" else P_WHITE, 3.0)
            arch_band(face, c, o + 0.06, 0.13, 0.09, P_OCHRE, 3.0)
            f(face, u, o + 0.10, 5.42, 0.55, 0.30, 0.85, P_WHITE, 0.02)
            ball(0.17, place(face, u, o + 0.28, 5.45), "MAT_FruitOrange", segs=9)
        for q in wl + wu:
            u, z, w, hh = q
            f(face, u, o - 0.34, z, w, 0.03, hh, "MAT_GlassDirty", 0.0)
            fboxes(face, [(u + k * w / 3 - w / 6 * 0, o - 0.27, z, 0.06, 0.09, hh) for k in (-1, 0, 1)] + [(u, o - 0.27, z + k * hh / 4, w, 0.07, 0.05) for k in (-1, 1)], W_GREEN)
            tile_frame(face, u, o, z, w, hh, P_GREEN, 0.18)
            if face == "s" and (int(u * 10) + int(z)) % 3 == 0:
                fboxes(face, [(u, o - 0.20, z - hh / 2 + 0.2 + 0.3 * k, w - 0.02, 0.04, 0.22) for k in range(4)], PLANKG)
        for a, b in ((-x1, -5.9), (5.9, x1)):
            tiled(face, a, b, o, 0.0, 1.35, P_GREEN)
            tile_line(face, a, b, o + 0.02, 1.36, P_OCHRE, 0.15)
        f(face, 0, o + 0.03, 5.92, 2 * x1, 0.10, 0.12, P_OCHRE, 0.0) if face == "n" else None
        for s in (-1, 1):                        # pilastres del cos central amb espigues
            for u in (5.85, 2.1):
                hp = 8.8 if u > 3 or face == "n" else 6.72
                f(face, s * u, o + 0.10, hp / 2, 0.62, 0.32, hp, "MAT_KcStuccoWhite", 0.02)
                f(face, s * u, o + 0.12, 0.95, 0.76, 0.42, 1.9, GODELLA, 0.02)
                if face == "s":
                    for k in range(4):
                        star_plate(face, s * u, o + 0.25, hp - 1.75 + 0.45 * k, 0.19, 0.04, (P_BLUE, P_OCHRE)[k % 2], 8)
                    f(face, s * u, o + 0.26, hp / 2 - 0.45, 0.26, 0.04, hp - 5.3, T_YELLOW, 0.0)
    # Frontó esglaonat: rètol de rajola, rellotge, tarongers
    crest = [(-6.3, 8.0), (6.3, 8.0), (6.3, 9.0), (5.4, 9.15), (4.6, 9.8), (3.4, 10.2), (2.5, 10.4), (2.2, 11.4), (1.3, 12.3), (0, 12.6), (-1.3, 12.3), (-2.2, 11.4), (-2.5, 10.4), (-3.4, 10.2), (-4.6, 9.8), (-5.4, 9.15), (-6.3, 9.0)]
    add(flat("s", crest, o - 0.55, o + 0.02, "MAT_KcStuccoWhite", "Fronto"))
    arch_band("s", crest[2:], o - 0.02, 0.20, 0.16, P_GREEN)
    f("s", 0, o + 0.03, 7.35, 10.9, 0.12, 1.02, P_BLUE, 0.0)
    f("s", 0, o + 0.05, 7.35, 10.6, 0.08, 0.80, P_WHITE, 0.0)
    letters("s", 0, o + 0.098, 7.10, 0.50, "ESTACIÓ  DEL  TARONGERAR", P_BLUE)
    for r, d, m in ((1.22, 0.08, P_OCHRE), (1.05, 0.12, P_BLUE), (0.88, 0.15, "MAT_KcGlazeWhite")):
        add(flat("s", [(r * cos(tau * i / 28), 10.95 + r * sin(tau * i / 28)) for i in range(28)], o - 0.02, o + d, m, "Rellotge"))
    fboxes("s", [(0.74 * sin(tau * i / 12), o + 0.155, 10.95 + 0.74 * cos(tau * i / 12), 0.07, 0.03, 0.07) for i in range(12)], DARK)
    add(bar3((0, -o - 0.175, 10.95), (0.28, -o - 0.175, 11.42), 0.05, 0.02, DARK, 0.0))
    add(bar3((0, -o - 0.185, 10.95), (-0.55, -o - 0.185, 10.52), 0.04, 0.02, DARK, 0.0))
    for s in (-1, 1):
        orange_branch("s", s * 3.6, o + 0.02, 9.15, 1.7, 5, 1 if s > 0 else 2, leaf_=P_GREEN)
        garland("s", s * 6.35 if s < 0 else 6.35, (s * 12.9), o + 0.0, 5.75, 12, 0.35, 0) if s > 0 else garland("s", -12.9, -6.35, o + 0.0, 5.75, 12, 0.35, 0)
    # Cornises, coberta i cresta de ferro a les ales
    for face in "sn":
        for a, b in ((-x1, -6.3), (6.3, x1)):
            moulding(face, a, b, o, h - 0.35, CORNICE, "MAT_KcStuccoWhite")
            crown_leaf(face, a + 0.3, b - 0.3, o - 0.1, h + 0.02)
        moulding(face, -6.3, 6.3, o, 8.0, STRING, "MAT_KcStuccoWhite")
    box((2 * x1, 6.0, 0.30), (0, 0, h - 0.16), "MAT_KcStuccoWhite", 0.0, segs=1)
    # Tres passos coberts
    for u in (-6.1, -2.1, 2.1, 6.1):
        box((0.9 if abs(u) < 3 else 0.5, 5.2, h - 0.3), (u, 0, (h - 0.3) / 2), "MAT_KcStuccoCream", 0.0, segs=1)
        solid((1.0, 6.4, h), (u, 0, h / 2))
    for u in (-4.2, 0.0, 4.2):
        tiled_z = [P_GREEN, P_WHITE]
        for s in (-1, 1):
            box((0.05, 4.9, 1.5), (u + s * (1.62 if u == 0 else 1.62), 0, 1.4), T_GREEN, 0.0, segs=1)
        box((3.3, 5.0, 0.2), (u, 0, 5.45), "MAT_KcStuccoWhite", 0.0, segs=1)
        deck(u - 1.5, u + 1.5, -3.4, 3.4, DECK, int(u * 3), "y", 0.25)
        for y in (-3.0, 0.0, 3.0):
            box((2.95, 0.14, 0.14), (u, y, 0.49), SLEEPER, 0.0, segs=1)
        lantern_oil(u, 0.4, 5.35, 0.7)
    solid((13.0, 5.6, 3.0), (0, 0, 6.8))
    # Ales: nucli i torretes
    for s in (-1, 1):
        cx = s * 14.5
        box((6.4, 4.7, h - 0.4), (s * 9.7, 0, (h - 0.4) / 2), DARK, 0.0, segs=1)
        solid((6.9, 6.0, h), (s * 9.6, 0, h / 2))
        body(cx - 1.7, cx + 1.7, -3.35, 3.35, 9.8, {"s": [rect_hole(cx, 2.0, 1.1, 2.6), rect_hole(cx, 6.2, 1.1, 1.8)], "n": [rect_hole(cx, 2.0, 1.1, 2.6)]}, t=0.4, mat="MAT_KcStuccoWhite", bevel=0.0)
        box((2.5, 5.8, 9.4), (cx, 0, 4.7), DARK, 0.0, segs=1)
        box((3.0, 6.3, 0.2), (cx, 0, 9.72), GODELLA, 0.0, segs=1)
        for y in (-2.9, 2.9):
            for x in (-1.3, 1.3):
                turn([(0.22, 0), (0.22, 0.2), (0.12, 0.3), (0.2, 0.5), (0.05, 0.9), (0, 0.95)], P_WHITE, (cx + x, y, 9.8), segs=8)
        for face, q in (("s", (2.0, 2.6)), ("s", (6.2, 1.8)), ("n", (2.0, 2.6))):
            z, hh = q
            f(face, cx, 3.35 - 0.3, z + hh / 2, 1.1, 0.03, hh, "MAT_GlassDirty", 0.0)
            fboxes(face, [(cx + k * 0.36, 3.35 - 0.24, z + hh / 2, 0.05, 0.08, hh) for k in (-1, 0, 1)] + [(cx, 3.35 - 0.24, z + hh * 0.65, 1.1, 0.08, 0.05)], W_GREEN)
            tile_frame(face, cx, 3.35, z + hh / 2, 1.1, hh, P_BLUE, 0.16)
        tiled("s", cx - 1.7, cx + 1.7, 3.35, 0, 1.35, P_GREEN)
        tile_line("s", cx - 1.7, cx + 1.7, 3.37, 1.36, P_OCHRE, 0.15)
        orange_branch("s", cx, 3.35, 5.55, 0.9, 3, 1, leaf_=P_GREEN, flower=False)
        f("s", cx, 3.36, 8.75, 3.0, 0.06, 0.8, T_BLUE, 0.0)
        for z, pr in ((8.2, STRING), (9.4, CORNICE)):
            cornice(cx - 1.7, cx + 1.7, -3.35, 3.35, z, "snew", pr, "MAT_KcStuccoWhite")
        # Remat: templet amb cúpula de trencadís i taronja
        prism([(cx + a * 1.35, b * 1.35) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))], 9.8, 10.35, "MAT_KcStuccoWhite")
        prism(octagon(1.05, cx, 0), 10.3, 11.7, "MAT_KcStuccoWhite")
        for i in range(8):
            a = tau * i / 8
            with group((cx + 1.05 * cos(a), 1.05 * sin(a), 0), (0, 0, a + pi / 2)):
                f("s", 0, 0.0, 11.0, 0.42, 0.06, 0.95, P_BLUE, 0.0)
        prism(octagon(1.25, cx, 0), 11.65, 11.85, P_OCHRE)
        if s < 0:
            dome(cx, 0, 11.82, 1.15, 1.25, MOSAIC, 16, 8, P_OCHRE, 0.09)
            turn([(0.20, 0), (0.12, 0.2), (0.12, 0.35), (0, 0.35)], P_WHITE, (cx, 0, 13.0), segs=8)
            ball(0.36, (cx, 0, 13.65), "MAT_FruitOrange", segs=12)
            for i in range(5):
                a = tau * i / 5
                with group((cx, 0, 13.98), (0, 0, a)):
                    add(flat("s", [(0, 0), (0.22, 0.12), (0.50, 0.02), (0.22, -0.04)], -0.03, 0.03, P_GREEN, "Fulla"))
        else:                                    # la de llevant ha perdut la cúpula: només en queda el costellam
            for i in range(8):
                a = tau * i / 8
                k = 7 if i not in (1, 2) else 4
                add(tube([(cx + 1.15 * cos(pi / 2 * j / 7) * cos(a), 1.15 * cos(pi / 2 * j / 7) * sin(a), 11.8 + 1.3 * sin(pi / 2 * j / 7)) for j in range(k + 1)], 0.045, IRON, 1, 5))
            sheet(lambda p, q: (cx - 1.1 + 2.2 * p, -0.95 + 1.6 * q, 12.62 + 0.45 * sin(pi * p) * sin(pi * min(1, q * 1.2)) - 0.5 * (2 * p - 1) ** 2), 7, 5, 0.01, "MAT_KcTarpOrange")
        waterline([(cx - 1.7, 3.36), (cx - 1.7, -3.37), (cx + 1.7, -3.37), (cx + 1.7, 3.36)][:: 1], 3 + s, 1.02, 0.6)
        waterline([(cx + 1.7, 3.36), (cx - 1.7, 3.36)], 5 + s, 1.02, 0.6)
    for a, b in ((-12.8, -6.2), (6.2, 12.8)):
        waterline([(a, -o - 0.02), (b, -o - 0.02)], int(a), 1.02, 0.6)
        waterline([(b, o + 0.02), (a, o + 0.02)], int(b), 1.02, 0.6)
    bald("s", [(-12.6, 1.6, 4, 3), (9.9, 4.9, 5, 4)], o, seed=3)
    # Taquilles convertides en embarcador: tendal, roba i cartell d'horaris
    laundry((-12.4, -3.25, 5.0), (-7.4, -3.25, 5.0), 6, n=4, drop=0.6)
    for u in (-12.4, -7.4):
        pipe([(u, -2.95, 5.1), (u, -3.27, 5.0)], 0.02, IRON, 0, 5)
    f("s", 9.9, o + 0.05, 3.4, 0.85, 0.05, 1.5, W_GREEN, 0.01)
    for i in range(6):
        f("s", 9.9, o + 0.08, 3.98 - 0.20 * i, 0.70, 0.02, 0.10, P_WHITE, 0.0)
    anchor("npc", (0.0, -2.4, DECK), 0)
    anchor("npc", (4.2, 0.0, DECK), 0)
    anchor("sign", (0, -o - 0.1, 7.35), 0, 10.6, 0.8)
    thrift({"MAT_GlassDirty": GLASS, "MAT_KcStuccoWhite": "MAT_KcStuccoCream", RUST: IRON, "MAT_KcGlazeWhite": P_WHITE, "MAT_KcTarpBlue": "MAT_KcTarpOrange", STONE: GODELLA, T_YELLOW: P_OCHRE, PLANK: PLANKG, DRIFT: PLANKG,
            "MAT_KcClothRed": "MAT_KcTarpOrange", "MAT_RuinPlaster": GODELLA, "MAT_KcAlgae": WEED})


def crown_leaf(face, u0, u1, o, z, mat=P_WHITE, step=0.95):
    """Coronament d'ampit amb dauets i boles ceràmiques."""
    n = max(1, round((u1 - u0) / step))
    st = (u1 - u0) / n
    fboxes(face, [((u0 + u1) / 2, o - 0.1, z + 0.12, u1 - u0, 0.28, 0.26), ((u0 + u1) / 2, o - 0.1, z + 0.72, u1 - u0, 0.24, 0.12)] + [(u0 + st * i, o - 0.1, z + 0.44, 0.24, 0.24, 0.5) for i in range(n + 1)], mat)
    for i in range(0, n + 1, 2):
        ball(0.15, place(face, u0 + st * i, o - 0.1, z + 0.90), "MAT_FruitOrange", segs=6)


@asset("VLC_MercatCentral", "Mercat Central, cos i cúpula", "edifici", "valencia", budget=26000)
def mercat():
    """24 × 16 m. Nau central travessada de sud a nord (terra a 0,60 m) sota una cúpula de ferro i vidre de 19 m amb penell de peix."""
    x0, x1, y0, y1 = -12.0, 12.0, -8.0, 8.0
    zf, he = DECK, 7.2
    box((24.0, 16.0, 0.34), (0, 0, 0.17), GODELLA, 0.0, segs=1)
    box((23.0, 15.0, 0.27), (0, 0, zf - 0.135), "MAT_KcHydraulic", 0.0, segs=1)
    solid((24.0, 16.0, zf), (0, 0, zf / 2))
    for s in (-1, 1):
        box((24.04, 0.6, 0.28), (0, s * 7.72, zf - 0.13), GODELLA, 0.02, segs=1)
        box((0.6, 14.9, 0.28), (s * 11.72, 0, zf - 0.13), GODELLA, 0.02, segs=1)
    tide_box(x0, x1, y0, y1, 4, 0.56, 0.9)
    wins = {"s": [-10.4, -8.0, -5.6, 5.6, 8.0, 10.4], "n": [-10.4, -8.0, -5.6, 5.6, 8.0, 10.4], "e": [-6.0, -3.4, 3.4, 6.0], "w": [-6.0, -3.4, 3.4, 6.0]}
    # Murs: sòcol de pedra, maó, pilastres ceràmiques i vidrieres
    for face, o, a, b in (("s", 7.6, -11.6, 11.6), ("n", 7.6, -11.6, 11.6), ("e", 11.6, -7.6, 7.6), ("w", 11.6, -7.6, 7.6)):
        gate = 3.8 if face in "sn" else 1.7
        holes = [rect_hole(u, 1.9, 1.7, 3.9) for u in wins[face]] + [rect_hole(0, zf - 0.05, 2 * gate, he - zf - (0.2 if face in "sn" else 2.2))]
        add(wall(face, a, b, zf - 0.02, he, o - 0.4, o, "MAT_KcBrickAragon", holes, None, 0.0))
        for u0_, u1_ in ((a, -gate), (gate, b)):
            f(face, (u0_ + u1_) / 2, o + 0.02, zf + 0.45, u1_ - u0_, 0.12, 0.92, GODELLA, 0.0)
            f(face, (u0_ + u1_) / 2, o + 0.02, 6.35, u1_ - u0_, 0.08, 0.62, T_BLUE if face in "sn" else P_BLUE, 0.0)
            for z in (5.98, 6.72):
                f(face, (u0_ + u1_) / 2, o + 0.04, z, u1_ - u0_, 0.12, 0.12, P_OCHRE, 0.0)
            c = place(face, (u0_ + u1_) / 2, o - 0.2, he / 2)
            solid((u1_ - u0_, 0.5, he) if face in "sn" else (0.5, u1_ - u0_, he), c)
        for u in wins[face]:
            f(face, u, o - 0.30, 3.85, 1.7, 0.02, 3.9, GLASSD, 0.0)
            fboxes(face, [(u + k * 0.42, o - 0.24, 3.85, 0.05, 0.08, 3.9) for k in (-2, -1, 0, 1, 2)] + [(u, o - 0.24, z, 1.7, 0.08, 0.06) for z in (1.93, 3.2, 4.5, 5.77)], IRONG)
            c = arc_curve("mig", 1.6, 10)
            arch_band(face, [(u + p, 4.93 + q) for p, q in c], o - 0.24, 0.07, 0.05, IRONG)
        ps = sorted({(p + q) / 2 for p, q in zip(wins[face], wins[face][1:]) if abs((p + q) / 2) > gate} | {-abs(a) + 0.35, abs(a) - 0.35, -gate - 0.35, gate + 0.35})
        for u in ps:
            f(face, u, o + 0.12, zf + 3.35, 0.52, 0.30, 6.7, "MAT_KcBrickAragon", 0.0)
            f(face, u, o + 0.275, 3.9, 0.26, 0.03, 2.6, P_GREEN, 0.0)
            f(face, u, o + 0.15, he + 0.18, 0.66, 0.44, 0.24, GODELLA, 0.02)
        for u0_, u1_ in ((a, -gate - 0.5), (gate + 0.5, b)) if face in "sn" else ((a, b),):
            moulding(face, u0_, u1_, o, he - 0.10, CORNICE, GODELLA, True)
    # Fruites ceràmiques sobre les pilastres de la façana
    for u in (-9.2, -6.8, 6.8, 9.2):
        orange_branch("s", u, 7.92, he + 0.85, 0.75, 3, int(abs(u)), leaf_=P_GREEN, flower=False)
        f("s", u, 7.75, he + 0.72, 0.9, 0.32, 0.95, P_WHITE, 0.03)
    # Portada: gran arc de ferro i vidre entre dues torretes
    for face in "sn":
        o = 7.75
        c = arc_curve("mig", 7.2, 18)
        arch_band(face, [(p, 5.0 + q) for p, q in c], o, 0.34, 0.16, IRONG, 0.0)
        arch_band(face, [(p * 1.10, 5.0 + q * 1.10) for p, q in c], o - 0.05, 0.42, 0.16, P_WHITE, 0.0)
        for i in range(1, 9):
            a = pi * i / 9
            add(bar3(place(face, 1.2 * cos(a), o, 5.0 + 1.2 * sin(a)), place(face, 3.6 * cos(a), o, 5.0 + 3.6 * sin(a)), 0.07, 0.07, IRONG, 0.0))
        for r in (1.2, 2.4):
            arch_band(face, [(p * r / 3.6, 5.0 + q * r / 3.6) for p, q in arc_curve("mig", 7.2, 10)], o, 0.09, 0.05, IRONG)
        fan(face, 5.0, 3.6, o - 0.06, skip=(6, 7) if face == "s" else (2,))
        f(face, 0, o, 4.93, 7.6, 0.20, 0.22, IRONG, 0.0)
        for s in (-1, 1):
            cyl(0.10, 4.4, place(face, s * 1.3, o, zf + 2.15), IRONG, segs=8)
            c0 = place(face, s * 1.3, o, zf + 2.15)
            solid((0.24, 0.24, 4.3), c0)
            u = s * 4.55                         # torretes
            f(face, u, o - 0.25, 5.1, 1.25, 1.3, 9.0, "MAT_KcBrickAragon", 0.0)
            f(face, u, o - 0.23, 1.2, 1.45, 1.5, 1.25, GODELLA, 0.02)
            f(face, u, o + 0.42, 5.2, 0.75, 0.05, 4.4, T_GREEN if face == "s" else P_GREEN, 0.0)
            f(face, u, o - 0.25, 9.7, 1.55, 1.6, 0.28, GODELLA, 0.02)
            q = place(face, u, o - 0.25, 9.82)
            turn([(0.80, 0), (0.78, 0.5), (0.62, 1.0), (0.32, 1.42), (0.12, 1.6), (0.12, 1.75), (0, 1.75)], MOSAIC, q, segs=10)
            ball(0.20, Vector(q) + Vector((0, 0, 1.9)), P_OCHRE, segs=6)
            solid((1.25, 1.3, 9.6) if face in "sn" else (1.3, 1.25, 9.6), place(face, u, o - 0.25, 4.8))
    f("s", 0, 7.95, 9.35, 5.6, 0.10, 0.75, P_BLUE, 0.0)
    f("s", 0, 7.97, 9.35, 5.35, 0.10, 0.56, P_WHITE, 0.0)
    letters("s", 0, 8.03, 9.17, 0.36, "MERCAT  CENTRAL", P_GREEN, res=0)
    f("s", 0, 7.80, 9.0, 3.2, 0.24, 0.35, IRONG, 0.0)
    # Cobertes de les naus: escates verdes i llanterna
    for s in (-1, 1):
        xa, xb = (4.3 * s, 11.7 * s)
        m0, m1 = min(xa, xb), max(xa, xb)
        for q in (-1, 1):
            rows = [[(m0, q * y, z), (m1 - (0 if s > 0 else 0), q * y, z)] for y, z in ((7.75, he + 0.12), (3.0, he + 2.1))]
            grid_mesh(rows, "MAT_KcScaleGreen", lambda c, q=q: (0, q * 0.4, 1))
            grid_mesh([[(a, b, z - 0.12) for a, b, z in r] for r in rows], SLEEPER, lambda c, q=q: (0, -q * 0.4, -1))
            f("s" if q < 0 else "n", (m0 + m1) / 2, 2.9, he + 2.5, m1 - m0, 0.02, 0.8, GLASSD, 0.0)
            fboxes("s" if q < 0 else "n", [(m0 + (m1 - m0) * i / 7, 2.94, he + 2.5, 0.07, 0.08, 0.85) for i in range(8)], IRONG)
            grid_mesh([[(m0, q * y, z), (m1, q * y, z)] for y, z in ((3.15, he + 2.88), (0, he + 3.9))], "MAT_KcScaleGreen", lambda c, q=q: (0, q * 0.4, 1))
            grid_mesh([[(m0, q * y, z), (m1, q * y, z)] for y, z in ((3.15, he + 2.82), (0, he + 3.84))], SLEEPER, lambda c, q=q: (0, -q * 0.4, -1))
        add(tube([(m0, 0, he + 3.92), (m1, 0, he + 3.92)], 0.12, IRONG, 1, 6))
        e = s * 11.55
        add(loft([[(e + d, y, z) for y, z in ((-7.7, he), (7.7, he), (3.0, he + 2.05), (3.0, he + 2.85), (0, he + 3.85), (-3.0, he + 2.85), (-3.0, he + 2.05))] for d in (-0.18, 0.18)], "Tester", "MAT_KcBrickAragon"))
        ring(0.85, 0.12, (e + s * 0.20, 0, he + 1.5), P_BLUE, (0, pi / 2, 0), 16, 4)
        cyl(0.80, 0.06, (e + s * 0.19, 0, he + 1.5), GLASSD, (0, pi / 2, 0), 16)
        solid((7.4, 15.4, 0.4), ((xa + xb) / 2, 0, he + 0.4))
        solid((7.4, 6.4, 3.4), ((xa + xb) / 2, 0, he + 2.3))
        for y in (-3.0, 3.0):                    # columnes interiors
            for x in (s * 4.5, s * 8.0):
                turn([(0.22, 0), (0.22, 0.25), (0.11, 0.35), (0.09, he - zf - 0.3), (0.2, he - zf), (0.2, he - zf + 1.95), (0, he - zf + 1.95)], IRONG, (x, y, zf), segs=8)
                solid((0.35, 0.35, he - zf), (x, y, (he + zf) / 2))
            box((7.4, 0.16, 0.30), ((xa + xb) / 2, y, he + 1.95), IRONG, 0.0, segs=1)
    # Creuer: tambor octogonal vidrat i cúpula
    zd, r = 10.4, 4.5
    oc8 = octagon(r)
    for p in oc8:
        add(bar3((*[c * 0.97 for c in p], zf), (*[c * 0.97 for c in p], zd + 0.1), 0.26, 0.26, IRONG, 0.0))
        solid((0.35, 0.35, zd - zf), (p[0] * 0.97, p[1] * 0.97, (zd + zf) / 2))
    def drum(i, ln):
        f("s", 0, 0.0, zd - 1.15, ln, 0.22, 0.35, IRONG, 0.0)
        f("s", 0, 0.05, zd + 0.02, ln + 0.16, 0.36, 0.26, P_WHITE, 0.0)
        fboxes("s", [(-ln / 2 + ln * k / 5, 0, zd + 0.95, 0.07, 0.10, 1.7) for k in range(1, 5)] + [(0, 0, zd + 1.25, ln, 0.08, 0.06)], IRONG)
        if i not in (2, 5):
            f("s", 0, -0.02, zd + 0.95, ln, 0.02, 1.7, GLASSD, 0.0)
        f("s", 0, 0.08, zd + 1.92, ln + 0.22, 0.42, 0.26, P_BLUE, 0.0)
        f("s", 0, 0.02, zd - 0.55, ln, 0.06, 0.92, P_WHITE, 0.0)
        for k in (-1, 0, 1):
            star_plate("s", k * 1.1, 0.04, zd - 0.55, 0.27, 0.04, (P_BLUE, P_OCHRE, P_BLUE)[k + 1], 8)
        arch_band("s", [(a, zd - 2.6 + b * 0.75) for a, b in arc_curve("mig", ln - 0.3, 10)], -0.08, 0.10, 0.10, IRONG)
    edges(oc8, drum)
    zc, hc = zd + 2.05, 4.0
    k = r / cos(pi / 8)
    prof = [(cos(pi / 2 * j / 7) ** 0.92, sin(pi / 2 * j / 7)) for j in range(8)]
    prof[-1] = (0.13, 1.0)
    for i in range(8):
        a0, a1 = pi / 8 + tau * i / 8, pi / 8 + tau * (i + 1) / 8
        add(tube([(k * q * cos(a0), k * q * sin(a0), zc + hc * z) for q, z in prof], 0.13, P_OCHRE, 1, 6))
        am = (a0 + a1) / 2
        rm = k * cos(pi / 8)
        add(tube([(rm * q * cos(am), rm * q * sin(am), zc + hc * z) for q, z in prof], 0.055, IRONG, 1, 5))
        for j in range(7):
            (q0, z0), (q1, z1) = prof[j], prof[j + 1]
            quad = [[(k * q * cos(a), k * q * sin(a), zc + hc * z) for a in (a0, a1)] for q, z in ((q0, z0), (q1, z1))]
            if j in (0, 6):
                m = MOSAIC if j == 0 else "MAT_KcScaleBlue"
            elif (i, j) in ((6, 3), (6, 4), (5, 3), (1, 2)):
                m = None                         # vidres que falten
            elif (i, j) in ((2, 4), (6, 2)):
                m = "MAT_KcCorrugatedZinc"
            else:
                m = GLASSD
            if m:
                grid_mesh(quad, m, lambda c: (c.x, c.y, 2.0))
                if j in (0, 6) or m == "MAT_KcCorrugatedZinc":
                    grid_mesh([[(x * 0.985, y * 0.985, z - 0.04) for x, y, z in row] for row in quad], SLEEPER, lambda c: (-c.x, -c.y, -2.0))
            if 0 < j < 7:
                add(bar3(quad[0][0], quad[0][1], 0.06, 0.06, IRONG, 0.0))
    solid((6.8, 6.8, 5.5), (0, 0, zc + 1.4))
    # Llanterna i penell en forma de peix
    zl = zc + hc
    turn([(0.75, -0.12), (0.85, 0.0), (0.70, 0.12), (0.60, 0.2), (0.60, 1.1), (0.82, 1.18), (0.82, 1.28), (0.50, 1.62), (0.14, 2.0), (0.10, 2.3), (0, 2.3)], P_WHITE, (0, 0, zl), segs=16, angle=30)
    for i in range(8):
        a = tau * i / 8
        with group((0.60 * cos(a), 0.60 * sin(a), zl + 0.66), (0, 0, a + pi / 2)):
            f("s", 0, 0.0, 0, 0.26, 0.05, 0.62, GLASS, 0.0)
    pipe([(0, 0, zl + 2.2), (0, 0, zl + 3.5)], 0.05, IRONG, 0, 6)
    for s in (0, pi / 2):
        with group((0, 0, zl + 2.62), (0, 0, s)):
            box((0.9, 0.05, 0.05), (0, 0, 0), IRONG, 0.0, segs=1)
            for q in (-1, 1):
                ball(0.07, (q * 0.45, 0, 0), IRONG, segs=6)
    with group((0, 0, zl + 3.6), (0, 0, 0.45)):
        fish_vane(1.15)
    # Parades i vida dins la nau
    rng = Random(5)
    for i, (x, y) in enumerate(((-8.0, 0.2), (8.0, -0.4), (-9.6, -5.4), (9.6, 5.2))):
        box((3.0, 1.1, 0.06), (x, y, zf + 0.92), "MAT_KcMarbleWhite", 0.0, segs=1)
        box((2.8, 0.9, 0.9), (x, y, zf + 0.45), (P_WHITE, T_GREEN)[i % 2], 0.0, segs=1)
        solid((3.0, 1.1, 0.95), (x, y, zf + 0.47))
        for u in range(3):
            crate(x - 0.95 + 0.95 * u, y, zf + 0.95, 0.75, 0.65, 0.16, 0, PLANKG)
            box((0.66, 0.56, 0.10), (x - 0.95 + 0.95 * u, y, zf + 1.05), ("MAT_FruitOrange", "MAT_KcLeafLight", MUSSEL)[(u + i) % 3], 0.03, (0.05, 0.04, 0), 1)
        sheet(lambda a, b, x=x, y=y: (x - 1.7 + 3.4 * a, y - 0.9 + 1.8 * b, zf + 2.62 - 0.35 * (2 * b - 1) ** 2 - 0.08 * sin(a * pi)), 6, 4, 0.01, ("MAT_KcTarpOrange", "MAT_KcTarpBlue")[i % 2])
        boxes([(x + a * 1.6, y + b * 0.8, zf + 1.18, 0.06, 0.06, 2.36) for a in (-1, 1) for b in (-1, 1)], SLEEPER)
    for x, y in ((0, 0), (-6.2, 3.0), (6.2, -3.0)):
        z = zd - 1.3 if x == 0 else he + 1.82
        lantern_oil(x, y, z, 1.6 if x == 0 else 1.2)
    for a in (pi / 8, pi / 8 + pi / 2):
        add(bar3((k * 0.95 * cos(a), k * 0.95 * sin(a), zd - 1.25), (-k * 0.95 * cos(a), -k * 0.95 * sin(a), zd - 1.25), 0.08, 0.10, IRONG, 0.0))
    anchor("npc", (-8.0, 1.6, zf), 180)
    anchor("npc", (8.0, 1.2, zf), 180)
    anchor("npc", (0.0, 2.0, zf), 0)
    anchor("sign", (0, -8.0, 9.35), 0, 5.35, 0.56)
    thrift({RUST: IRONG, IRON: IRONG, ROPE: SLEEPER, PLANK: PLANKG, SALT: WEED, "MAT_BrassAged": P_OCHRE, "MAT_KcScaleBlue": "MAT_KcScaleGreen", GLASS: GLASSD, "MAT_KcTarpBlue": "MAT_KcTarpOrange", "MAT_KcCopperGreen": IRONG, STONE: GODELLA})


def fan(face, z, r, o, n=9, skip=()):
    """Vidre d'un ventall de mig punt per sectors; `skip` són els trencats."""
    for i in range(n):
        if i in skip:
            continue
        a0, a1 = pi * i / n, pi * (i + 1) / n
        for flip in (1, -1):
            g = place(face, 0, flip, 0)
            grid_mesh([[place(face, q * cos(a), o + 0.004 * flip, z + q * sin(a)) for a in (a0, a1)] for q in (1.2, r)], GLASSD, lambda c, g=g: g)


def fish_vane(s, mat="MAT_KcCopperGreen"):
    """Penell en forma de peix (de cares a -Y), centrat a l'origen."""
    top = [(-0.95, 0.02), (-0.80, 0.14), (-0.50, 0.26), (-0.10, 0.30), (0.25, 0.21), (0.55, 0.08)]
    low = [(-0.95, -0.02), (-0.80, -0.12), (-0.50, -0.22), (-0.10, -0.25), (0.25, -0.17), (0.55, -0.05)]
    add(loft([[(a[0] * s, y, a[1] * s) for y in (-0.03 * s, 0.03 * s)] + [(b[0] * s, y, b[1] * s) for y in (0.03 * s, -0.03 * s)] for a, b in zip(top, low)], "Peix", mat))
    for sg in (-1, 1):
        add(flat("s", [(0.48 * s, sg * 0.02 * s), (0.98 * s, sg * 0.34 * s), (0.82 * s, sg * 0.04 * s)][::sg], -0.02 * s, 0.02 * s, mat, "Cua"))
    add(flat("s", [(-0.35 * s, 0.24 * s), (0.02 * s, 0.48 * s), (0.16 * s, 0.22 * s)][::-1], -0.02 * s, 0.02 * s, mat, "Aleta"))


SHELL, RIB = "MAT_KcConcreteWhite", "MAT_KcStuccoWhite"


def shell_point(a, t, k=0.0):
    """Punt de la petxina: `a` és l'angle del ventall (-1..1), `t` va de la xarnera (0) a la vora (1), `k` gruix cap enfora."""
    th = a * radians(80)
    ln = 17.0 * (1 - 0.16 * abs(a) ** 2.2)
    rise = 1.2 + 11.6 * max(0.0, cos(a * pi / 2)) ** 0.72
    s = sin(t * pi / 2 * 0.86)
    y = 8.6 - ln * cos(th) * (t ** 1.12) * 0.96
    x = ln * sin(th) * (t ** 0.86) * 0.86
    z = -1.6 + (rise + 1.6) * s
    c = Vector((x * 0.35, y - 2.0, z + 6.0)).normalized()
    return Vector((x, y, z)) + c * k


@asset("VLC_MuseuCostelles", "Museu blanc de costelles", "ruina", "valencia", budget=24000)
def museu():
    """Petxina de formigó blanc oberta cap al sud, de 27 × 18 m i 12 m d'alt, vinclada i mig enfonsada; a dins hi ha un campament sobre passeres a 0,60 m."""
    n, m = 15, 9
    tilt = Matrix.Rotation(radians(5.5), 4, "Y")
    at = lambda a, t, k=0.0: tilt @ shell_point(a, t, k)
    gone = {(9, 6), (9, 7), (9, 8), (10, 7), (10, 8), (10, 6), (10, 5), (3, 5), (3, 6), (4, 8), (12, 8), (9, 5)}
    half_ = {(3, 7), (11, 8), (4, 7), (12, 7), (8, 8)}
    for i in range(n):
        a0, a1 = -1 + 2 * i / n, -1 + 2 * (i + 1) / n
        am = (a0 + a1) / 2
        for j in range(m):
            if (i, j) in gone:
                continue
            t0, t1 = j / m, (j + 1) / m
            if (i, j) in half_:
                t1 = t0 + 0.5 / m
            for k, flip in ((0.10, 1), (-0.10, -1)):
                rows = [[at(a0, t, k), at(am, t, k + 0.34 * (0.25 + t) * 1.0), at(a1, t, k)] for t in (t0, t1)]
                if max(p.z for r in rows for p in r) < 0.0:
                    continue
                grid_mesh(rows, SHELL if flip > 0 else RIB, lambda c, flip=flip: (flip * c.x * 0.4, flip * (c.y - 4.0), flip * (c.z + 3.0)), 25.0)
                if (i, j + 1) in gone or (i, j) in half_ or j == m - 1:
                    if flip > 0:
                        grid_mesh([[at(a0, t1, q), at(am, t1, q + 0.34 * (0.25 + t1)), at(a1, t1, q)] for q in (-0.10, 0.10)], RIB, lambda c: (0, -1, 0.2), 25.0)
        clip_new(0.0)
    # Costelles: surten de la xarnera, engruixeixen i passen la vora com dits
    for i in range(n + 1):
        a = -1 + 2 * i / n
        reach = {3: 0.72, 9: 0.86, 10: 0.62, 11: 0.98, 13: 0.93}.get(i, 1.10 + 0.05 * (i % 2))
        pts = [at(a, reach * q / 11, 0.0) for q in range(12)]
        rings = []
        for q, p in enumerate(pts):
            d = (pts[min(q + 1, 11)] - pts[max(q - 1, 0)]).normalized()
            up = (at(a, max(0.02, reach * q / 11), 1.0) - at(a, max(0.02, reach * q / 11), 0.0)).normalized()
            s = d.cross(up).normalized()
            up = s.cross(d)
            w, h_ = 0.17 + 0.05 * (1 - q / 11), 0.75 - 0.52 * (q / 11) ** 2
            rings.append([tuple(p + s * x + up * z) for x, z in ((-w, -h_ * 0.55), (w, -h_ * 0.55), (w * 0.7, h_ * 0.55), (-w * 0.7, h_ * 0.55))])
        obj = add(loft(rings, "Costella", RIB))
        L._shade(obj, 30.0)
        clip_floor(obj)
        if i in (3, 10):                         # ferros de l'armat a la punta trencada
            e, d = pts[-1], (pts[-1] - pts[-2]).normalized()
            for q in range(4):
                pipe([tuple(e - d * 0.2 + Vector((0.08 * (q % 2 * 2 - 1), 0, 0.10 * (q // 2 * 2 - 1)))), tuple(e + d * (0.5 + 0.15 * q) + Vector((0.1 * q - 0.15, 0, -0.1 * q)))], 0.014, RUST, 0, 4)
    # Xarnera: un gran genoll de formigó i tirants
    turn([(0, -4.6), (0.75, -4.6), (1.10, -4.0), (1.25, 0), (1.10, 4.0), (0.75, 4.6), (0, 4.6)], SHELL, (0, 8.45, 0.35), (0, pi / 2, 0), 16, 40)
    clip_floor(P[-1])
    for x in (-3.4, 0.0, 3.4):
        add(loft([[(x + s, y, z) for y, z in ((7.8, 0.0), (9.9, 0.0), (9.2, 1.9), (8.2, 1.9))] for s in (-0.35, 0.35)], "Peu", RIB))
        solid((0.7, 2.0, 1.9), (x, 8.85, 0.95))
    # Trossos caiguts a l'aigua
    rng = Random(8)
    for x, y, s, r in ((5.6, -7.6, 2.4, 0.5), (3.4, -8.6, 1.5, -0.3), (-8.4, -5.8, 1.7, 0.9)):
        with group((x, y, 0.32), (rng.uniform(-0.35, 0.35), rng.uniform(-0.3, 0.3), r)):
            box((s, s * 0.75, 0.20), (0, 0, 0), SHELL, 0.03, segs=1)
            box((s * 1.1, 0.30, 0.42), (0, 0, 0.10), RIB, 0.03, segs=1)
        solid((s * 0.9, s * 0.7, 0.6), (x, y, 0.3), math_deg(r))
    # Restes de l'atri: graderia i paret de vidre emmarcada
    for i in range(4):
        z = 0.60 + 0.42 * i
        box((11.0 - 1.4 * i, 0.95, z), (0, 3.4 + 0.95 * i, z / 2), SHELL, 0.03, segs=1)
        solid((11.0 - 1.4 * i, 0.95, z), (0, 3.4 + 0.95 * i, z / 2))
    waterline([(-5.5, 2.92), (5.5, 2.92)], 4, 0.55, 0.6)
    # Campament: passeres, dues tendes, foc i fanals
    deck(-6.0, 6.0, -4.0, 0.0, DECK, 7, "y", 0.25)
    deck(-2.0, 2.0, 0.0, 2.95, DECK, 8, "y", 0.25)
    for x in (-5.8, -2.0, 2.0, 5.8):
        for y in (-3.8, -0.2):
            pile(x, y, DECK - 0.05, 0.10, int(x + y * 3), 0.42)
        box((0.14, 3.9, 0.12), (x, -2.0, DECK - 0.10), SLEEPER, 0.0, segs=1)
    for x in (-1.7, 1.7):
        pile(x, 2.6, DECK - 0.05, 0.10, int(x * 5), 0.42)
    for cx, m_, yaw in ((-4.3, "MAT_KcTarpOrange", 0.15), (4.2, "MAT_KcTarpBlue", -0.2)):
        with group((cx, -1.4, DECK), (0, 0, yaw)):
            sheet(lambda a, b: ((a - 0.5) * 2.7, -1.2 + 2.4 * b, 1.95 - abs(2 * a - 1) * 1.93 - 0.10 * sin(pi * b) * (1 - abs(2 * a - 1))), 8, 5, 0.014, m_)
            for y in (-1.15, 1.15):
                pipe([(0, y, 0), (0, y, 2.05)], 0.03, SLEEPER, 0, 6)
            box((0.8, 1.8, 0.12), (0, 0.1, 0.07), "MAT_KcClothWhite", 0.03, segs=1)
        solid((2.4, 2.4, 1.3), (cx, -1.4, DECK + 0.65))
    turn([(0, 0), (0.30, 0), (0.40, 0.42), (0.36, 0.42), (0.28, 0.10), (0, 0.10)], RUST, (0, -1.6, DECK), segs=12)
    flames(0, -1.6, DECK + 0.08, 0.55, 2)
    anchor("light", (0, -1.6, DECK + 0.9))
    solid((0.8, 0.8, 0.45), (0, -1.6, DECK + 0.22))
    for x, y in ((-1.4, -2.2), (1.4, -1.9), (0.3, -0.4)):
        crate(x, y, DECK, 0.5, 0.4, 0.34, x, PLANKG)
        solid((0.5, 0.4, 0.34), (x, y, DECK + 0.17))
    # Corda de roba i xarxa penjades de les costelles
    p, q = at(-1 + 2 * 5 / n, 0.62, -0.42), at(-1 + 2 * 8 / n, 0.62, -0.42)
    crossed_net(lambda a, b: tuple(p.lerp(q, a) + Vector((0, 0.15 * sin(a * 9), -3.4 * b * (0.75 + 0.25 * sin(a * 7))))), 16, 11, 0.018)
    for a, t in ((-1 + 2 * 6 / n, 0.40), (-1 + 2 * 12 / n, 0.45), (-1 + 2 * 4 / n, 0.45)):
        e = at(a, t, -0.30)
        lantern_oil(e.x, e.y, e.z, 2.2)
    # Marca de l'aigua al peu de la closca
    foot = []
    for a in [-1 + 2 * i / 30 for i in range(31)]:
        prev = at(a, 0.0)
        for j in range(1, 60):
            c = at(a, j / 60)
            if c.z >= 0.30:
                foot.append((c.x * 1.012, c.y + 0.12))
                break
    waterline(foot[::-1], 4, 1.0, 0.7)
    for a in (-1, 1):
        side_ = []
        for j in range(1, 13):                   # on el pany de l'extrem talla l'aigua
            for i in range(40):
                q = at(a * (1 - i * 0.005), 0.12 + 0.88 * j / 12)
                if q.z >= 0.25:
                    break
            if q.z < 0.75:
                side_.append((q.x + a * 0.20, q.y))
        if len(side_) > 1:
            waterline(side_ if a < 0 else side_[::-1], 6 + a, 1.0, 0.7)
    # Col·lisions: la closca per llesques; el davant queda obert
    for i in range(n):
        a = -1 + 2 * (i + 0.5) / n
        for t in ((0.08, 0.2, 0.34) if 2 < i < n - 3 else (0.15, 0.35, 0.55, 0.75, 0.92)):
            c = at(a, t)
            if c.z > 3.2 and 2 < i < n - 3:
                solid((1.7, 1.7, 1.2), (c.x, c.y, c.z))
            elif 0.2 < c.z:
                z = min(c.z + 0.6, 6.0)
                solid((1.7, 1.7, z), (c.x, c.y, z / 2))
    anchor("npc", (0.9, -1.2, DECK), 0)
    anchor("npc", (-2.4, -2.9, DECK), 0)
    anchor("climb", (0, 3.0, DECK))
    thrift({PLANK: PLANKG, DRIFT: PLANKG, ROPE: SLEEPER})


def clip_new(z):
    """Treu el que la closca enfonsa per sota de l'aigua en les últimes cares afegides."""
    for o in P[-40:]:
        if o.name.startswith("Pell") and not o.get("fib_clip"):
            o["fib_clip"] = 1
            clip_floor(o)


@asset("VLC_SalaLlotja", "Sala de columnes de la Llotja, mòdul", "interior", "valencia", budget=16000)
def sala():
    """Tram de 6 × 6 m i 10,5 m d'alt amb la columna helicoidal al centre: es repeteix en X i en Y. El terra és a 0, amb un pam d'aigua."""
    w, zc, top = 3.0, 6.3, 10.1
    # Terra d'estels de marbre negre, blanc i de Buixcarró
    box((6.0, 6.0, 0.12), (0, 0, -0.055), GODELLA, 0.0, segs=1)
    for sx in (-1, 1):
        for sy in (-1, 1):
            c = (sx * 1.75, sy * 1.75)
            for r, m, z in ((0.98, "MAT_KcSlate", 0.012), (0.62, P_WINE, 0.020), (0.34, "MAT_KcMarbleWhite", 0.028)):
                pts = star(r, 0.62, 8)
                loft_star(c, pts, z, m)
    boxes([(0, s * 2.93, 0.010, 6.0, 0.14, 0.02) for s in (-1, 1)] + [(s * 2.93, 0, 0.008, 0.14, 5.72, 0.02) for s in (-1, 1)], "MAT_KcSlate")
    solid((6.0, 6.0, 0.1), (0, 0, -0.04))
    # Làmina d'aigua: un pam, amb rebaves als fusts
    grid_mesh([[(x, y, 0.20 + 0.004 * sin(x * 3 + y * 2)) for x in (-3, -1.5, 0, 1.5, 3)] for y in (-3, -1.5, 0, 1.5, 3)], "MAT_KcGlassWaterShallow", lambda c: (0, 0, 1))
    # Columna helicoidal: basa vuitavada, fust de vuit cordons i sense capitell: els nervis en surten
    turn([(0, 0), (0.82, 0), (0.82, 0.32), (0.74, 0.40), (0.74, 0.78), (0.64, 0.86), (0.66, 0.94), (0.56, 1.02), (0, 1.02)], GODELLA, segs=8, angle=20)
    rings, k, steps = [], 32, 56
    for i in range(steps + 1):
        t = i / steps
        z, tw = 0.98 + (zc - 0.98) * t, tau * 1.05 * t
        ring_ = []
        for j in range(k):
            a = tau * j / k
            r = 0.40 + 0.085 * abs(cos(4 * a)) ** 0.7 - 0.02
            ring_.append((r * cos(a + tw), r * sin(a + tw), z))
        rings.append(ring_)
    obj = add(loft(rings, "Fust", GODELLA))
    L._shade(obj, 50.0)
    turn([(0, 0), (0.50, 0), (0.60, 0.10), (0.60, 0.20), (0.50, 0.30), (0, 0.30)], GODELLA, (0, 0, zc - 0.12), segs=16, angle=35)
    solid((1.3, 1.3, 1.0), (0, 0, 0.5))
    solid((0.95, 0.95, zc), (0, 0, zc / 2))
    # Volta de creueria: cada quart és un tram que va de la columna al cim del mòdul
    def arch(d):
        """Arc apuntat de la columna (d = 0) a la clau (d = 1)."""
        return sin(acos_(1 - 0.92 * min(1.0, d))) / sin(acos_(0.08))
    g = 9
    for sx in (-1, 1):
        for sy in (-1, 1):
            rows = []
            for i in range(g + 1):
                row = []
                for j in range(g + 1):
                    x, y = w * i / g, w * j / g
                    dx, dy = max(0.0, (x - 0.28) / (w - 0.28)), max(0.0, (y - 0.28) / (w - 0.28))
                    z = zc + (top - zc) * max(arch(dx), arch(dy)) * (0.90 + 0.10 * arch(min(dx, dy)))
                    row.append((sx * x, sy * y, z))
                rows.append(row)
            grid_mesh(rows, GODELLA, lambda c: (0, 0, -1), 40.0)
            # Diagonal i nervis perimetrals
            diag = []
            for i in range(11):
                d = i / 10
                q = 0.26 + (w - 0.26) * d
                diag.append((sx * q, sy * q, zc + (top - zc) * arch(d) * (0.90 + 0.10 * arch(d)) - 0.06))
            add(tube(diag, 0.125, GODELLA, 1, 8))
    for ax in (0, 1):
        for s in (-1, 1):
            pts, pts2 = [], []
            for i in range(11):
                d = i / 10
                q = s * (0.28 + (w - 0.28) * d)
                z = zc + (top - zc) * arch(d) * 0.90 - 0.08
                pts.append((q, 0, z) if ax == 0 else (0, q, z))
            add(tube(pts, 0.17, GODELLA, 1, 8))
    for sx in (-1, 1):                           # claus de volta, partides per la vora del mòdul
        for sy in (-1, 1):
            turn([(0, 0), (0.30, 0.02), (0.36, 0.12), (0.30, 0.28), (0, 0.28)], P_BLUE, (sx * (w - 0.18), sy * (w - 0.18), top - 0.34), segs=10)
    ridge_z = lambda d: zc + (top - zc) * (0.90 + 0.10 * arch(d)) - 0.03
    for s in (-1, 1):                            # nervis de carener a les vores
        for q in (-1, 1):
            add(tube([(s * (w - 0.07), q * w * i / 6, ridge_z(i / 6)) for i in range(7)], 0.07, GODELLA, 1, 6))
            add(tube([(q * w * i / 6, s * (w - 0.07), ridge_z(i / 6)) for i in range(7)], 0.07, GODELLA, 1, 6))
    solid((6.0, 6.0, 0.3), (0, 0, top + 0.05))
    # Extradós tancat perquè des de fora no es vegi buit
    box((6.0, 6.0, 0.16), (0, 0, top + 0.09), STONE_DARK, 0.0, segs=1)
    # Marca d'aigües passades a la basa, passera de palets i fanals
    waterline([(0.80 * cos(tau * i / 8), 0.80 * sin(tau * i / 8)) for i in range(8)], 3, 0.62, 0.3, True)
    boxes([(-2.9 + 0.29 * i, -2.05, 0.375, 0.24, 1.25, 0.04, 0.02 * (-1) ** i) for i in range(21)], PLANKG)
    boxes([(0, -2.05 + s * 0.48, 0.31, 5.96, 0.10, 0.09) for s in (-1, 1)] + [(-2.6 + 1.3 * i, -2.05 + s * 0.48, 0.13, 0.16, 0.16, 0.27) for i in range(5) for s in (-1, 1)], SLEEPER)
    for i in range(5):
        solid((1.2, 1.25, 0.40), (-2.4 + 1.2 * i, -2.05, 0.20))
    lash(0, 0, 2.55, 0.485, 4)
    pipe([(0.42, -0.25, 2.55), (0.72, -0.42, 2.72), (0.80, -0.47, 2.62)], 0.018, IRON, 0.05, 5, 2)
    lantern_oil(0.80, -0.47, 2.62, 0.10)
    for x, y, s in ((-1.9, 1.7, 0.5), (2.1, 1.3, 0.42)):
        crate(x, y, 0.02, 0.6, 0.45, 0.32, s, PLANKG)
        solid((0.55, 0.45, 0.34), (x, y, 0.18))
    buoy(1.3, 2.2, 0.24, 0.12, ORANGE)
    anchor("npc", (1.6, -2.05, 0.40), 0)
    thrift({RUST: IRON, "MAT_KcAlgae": WEED})


def acos_(v):
    from math import acos
    return acos(max(-1.0, min(1.0, v)))


def loft_star(c, pts, z, mat):
    """Estel pla de marbre encastat a terra."""
    n = len(pts)
    vs = [(c[0], c[1], z)] + [(c[0] + a, c[1] + b, z) for a, b in pts]
    grid = [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)]
    face_now(raw(vs, grid, mat, 20.0, "Estel"))
