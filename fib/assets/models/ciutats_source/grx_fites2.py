"""Granada, fites amb pati o façana: Pati dels Lleons i catedral.

El pati és una versió a escala, transitable de punta a punta. La catedral, a menys de dos terços,
té els elements de la façana real al seu lloc.
"""
from grx_parts import *  # noqa: F401,F403

@asset("GRX_PatioLeones", "Pati dels Lleons a escala", "edifici", "granada", budget=26000)
def pati_lleons():
    """Clos de 20 × 14 m amb galeria de columnetes, dos templets i la font. S'hi entra pel mig de cada costat."""
    X, Y, H, t = 10.0, 7.0, 4.7, 0.42
    cx, cy, zs, zt = 7.4, 4.7, 2.15, 3.95
    door = [portal_hole(0, 1.5, 1.75)]
    for face in "snew":
        a, o = (X, Y) if face in "sn" else (Y - t, X)
        add(wall(face, -a, a, 0, H, o - t, o, TAP, door, None, 0.02))
        inner = {"s": "n", "n": "s", "e": "w", "w": "e"}[face]
        portal(face, 0, o - t, o, 1.5, 1.75, n=12)
        alfiz(face, 0, o, 1.2, 3.35, 2.3, 0.10, 0.05)
        for s in (-1, 1):
            lo, hi = sorted((s * 0.92, s * (a - (t if face in "sn" else 0.0))))
            tile_dado(inner, lo, hi, -(o - t), 1.15, 0.10, T_STAR if face in "sn" else T_LACE, False)
            solid((a - 0.86, t, H) if face in "sn" else (t, a - 0.86, H), place(face, s * (a + 0.86) / 2, o - t / 2, H / 2))
            f(inner, (lo + hi) / 2, -(o - t) + 0.012, 2.35, hi - lo, 0.03, 2.20, LIME, 0.0)
            if face in "sn":
                f(face, s * a * 0.55, o, 3.1, 0.72, 0.03, 1.1, DARK, 0.0)
                sebka(face, s * a * 0.55, o + 0.012, 3.1, 0.72, 1.1, 0.24, 0.045, 0.04, WOOD, 0.0, 1.0)
                alfiz(face, s * a * 0.55, o, 2.50, 3.66, 0.72, 0.10, 0.07)
                f(face, s * a * 0.55, o + 0.03, 2.50, 0.98, 0.16, 0.09, MARBLE, 0.0)

            quoin_bricks(face, s * (X if face in "sn" else Y), o, 0.7, H - 0.1, -s)
        solid((1.72, t, H - 3.1) if face in "sn" else (t, 1.72, H - 3.1), place(face, 0, o - t / 2, (H + 3.1) / 2))
        for s in (-1, 1):
            w = a + (0.0 if face in "sn" else t)
            f(face, s * (w + 0.95) / 2, o + 0.03, 0.32, w - 0.95 + 0.06, 0.12, 0.64, BRICK, 0.0)
        f(inner, 0, -(o - t) + 0.02, 3.62, 2 * a - (2 * t if face in "sn" else 0), 0.04, 0.42, YES, 0.0)
        anchor("door", place(face, 0, o, 0), {"s": 0, "e": 90, "n": 180, "w": -90}[face], 1.5, 2.9)
    # Terra de marbre en quatre quadrants amb la creu de canals
    for sx in (-1, 1):
        for sy in (-1, 1):
            add(L.box((X - 0.20, Y - 0.20, 0.10), (sx * (X + 0.16) / 2, sy * (Y + 0.16) / 2, 0.05), mat_name=MARBLE, bevel=0.0))
        f("s", sx * (X + 0.7) / 2 - sx * 1.0, 0, 0.035, X - 1.9, 0.34, 0.05, TURQ, 0.0)
        f("e", sx * (Y + 0.7) / 2 - sx * 1.0, 0, 0.036, Y - 1.9, 0.34, 0.05, TURQ, 0.0)
        f("s", sx * (X + 0.7) / 2 - sx * 1.0, 0, 0.074, X - 1.9, 0.33, 0.010, WATER, 0.0)
        f("e", sx * (Y + 0.7) / 2 - sx * 1.0, 0, 0.074, Y - 1.9, 0.33, 0.010, WATER, 0.0)
        for sy in (-1, 1):
            star_floor(sx * 3.6, sy * 2.3, 0.10, 0.62, T_STAR, 0.012)
        f("s", sx * (X - 0.85), 0, 0.055, 1.7, 0.5, 0.11, MARBLE, 0.0)
        f("e", sx * (Y - 0.85), 0, 0.055, 1.7, 0.5, 0.11, MARBLE, 0.0)
    solid((2 * X, 2 * Y, 0.10), (0, 0, 0.05))

    def arcade(face, us, o, small=()):
        """Arcs entre suports consecutius d'una línia."""
        for i, (a, b) in enumerate(zip(us, us[1:])):
            w = b - a
            kind = "lobulat" if len(us) == 4 and i == 1 else "mig"
            inner = (w - 0.06) / (1.24 if kind == "lobulat" else 1.0)
            c = arch_panel(face, (a + b) / 2, zs - 0.02, w - 0.02, zt - zs + 0.02, zs + (0.62 if w < 2 else 0.05) - (0.10 if w < 1 else 0), kind, o - 0.11, o + 0.11, YES, inner, 11 if w > 2 else (8 if w > 1 else 6))
            arch_band(face, c, o + 0.11, 0.055, 0.03, YESC)
        for u in us:
            f(face, u, o, (zs + zt) / 2, 0.17, 0.25, zt - zs, YESC, 0.0)
        f(face, (us[0] + us[-1]) / 2, o, zt + 0.06, us[-1] - us[0] + 0.24, 0.30, 0.14, WOODDARK, 0.0)
    longs = [-cx + 2 * cx * i / 9 for i in range(10)]
    for face in "sn":
        other = "n" if face == "s" else "s"
        arcade(other, longs, -cy)
        for i, u in enumerate(longs):
            pair = i % 3 != 1
            for d in ((-0.10, 0.10) if pair else (0.0,)):
                x, y, _ = place(face, u + d, cy, 0)
                small_column(x, y, 0.09, zs, 0.055, segs=6, box_=False, lite=True)
            solid((0.34, 0.24, zs), place(face, u, cy, zs / 2))
    tx, ty = 4.5, 1.5
    for face, s in (("e", 1), ("w", -1)):
        other = "w" if face == "e" else "e"
        for us in ([-cy, -3.1, -ty], [ty, 3.1, cy]):
            arcade(other, us, -cx)
        arcade(other, [-ty, ty], -cx)
        for u in (-3.1, 3.1):
            small_column(s * cx, u, 0.09, zs, 0.055, segs=6, lite=True)
        # Templet: tres arcs per cara, columnes en grup a les cantonades i cúpula de fusta
        arcade(other, [-ty, -0.72, 0.72, ty], -tx)
        for fc in "sn":
            arcade(fc, sorted((s * tx, s * (tx + 0.72), s * (cx - 0.72), s * cx)), ty)
            v = -ty if fc == "s" else ty
            for x in (tx + 0.72, cx - 0.72):
                small_column(s * x, v, 0.09, zs, 0.055, segs=6, box_=False, lite=True)
                solid((0.18, 0.18, zs), (s * x, v, zs / 2))
            for dx, dy in ((0.0, 0.0), (0.19, 0.0), (0.0, -0.19)):
                small_column(s * (tx + dx), v + dy * (1 if v > 0 else -1), 0.09, zs, 0.055, segs=6, box_=False, lite=True)
            solid((0.36, 0.36, zs), (s * (tx + 0.08), v * 0.95, zs / 2))
            for dx in (0.0, 0.18):
                small_column(s * (cx + dx), v, 0.09, zs, 0.055, segs=6, box_=False, lite=True)
            solid((0.36, 0.20, zs), (s * (cx + 0.09), v, zs / 2))
        for u in (-0.72, 0.72):
            small_column(s * tx, u, 0.09, zs, 0.055, segs=6, lite=True)
        mx, hx = s * (tx + cx) / 2, (cx - tx) / 2
        turn([(1.42, 0), (1.30, 0.35), (0.98, 0.72), (0.5, 0.95), (0, 1.02)], WOOD, (mx, 0, zt - 0.05), segs=14, angle=60)
        f("s", mx, 0, zt + 0.16, 2 * hx + 0.5, 2 * ty + 0.5, 0.10, WOODDARK, 0.0)
        z0, zr, e = zt + 0.22, zt + 1.62, 0.62
        c4 = [(mx - hx - e, -ty - e), (mx + hx + e, -ty - e), (mx + hx + e, ty + e), (mx - hx - e, ty + e)]
        for (a, b), (c, d) in zip(c4, c4[1:] + c4[:1]):
            roof_plane((a, b, z0), (c, d, z0), (mx, 0, zr), (mx, 0, zr), 0.40, 1)
            add(bar3((a, b, z0 + 0.08), (mx, 0, zr + 0.10), 0.16, 0.12, ROOF, 0.0))
        for fc in "sn":
            many(fc, [(mx + (k - 4) * 0.36, ty + 0.34, zt + 0.10, 0.07, 0.46, 0.12) for k in range(9)], WOODDARK)
        many(other, [((k - 4) * 0.36, -tx + 0.34, zt + 0.10, 0.07, 0.46, 0.12) for k in range(9)], WOODDARK)
        turn([(0.03, 0), (0.09, 0.14), (0.03, 0.28), (0.06, 0.38), (0, 0.62)], BRASS, (mx, 0, zr + 0.06), segs=8)
        star_lamp((mx, 0, 3.35), 0.17, rod=1.2)
    # Teulades de les galeries: de la paret cap al pati
    ze, zw, e = zt + 0.16, H + 0.42, 0.55
    q_in = [(-cx + e, -cy + e), (cx - e, -cy + e), (cx - e, cy - e), (-cx + e, cy - e)]
    q_out = [(-X - 0.12, -Y - 0.12), (X + 0.12, -Y - 0.12), (X + 0.12, Y + 0.12), (-X - 0.12, Y + 0.12)]
    for i in range(4):
        a, b, c, d = q_in[i], q_in[(i + 1) % 4], q_out[i], q_out[(i + 1) % 4]
        roof_plane((*a, ze), (*b, ze), (*c, zw), (*d, zw), 0.40, 1)
        add(bar3((*a, ze + 0.10), (*c, zw + 0.10), 0.18, 0.12, ROOF, 0.0))
        face = "nwse"[i]
        k = cx if i % 2 == 0 else cy
        o = -(cy if i % 2 == 0 else cx)
        many(face, [(-k + 0.3 + (2 * k - 0.6) * j / (18 if i % 2 == 0 else 10), o + 0.32, zt + 0.06, 0.07, 0.48, 0.12) for j in range(19 if i % 2 == 0 else 11)], WOODDARK)
    for face in "snew":
        a, o = (X, Y) if face in "sn" else (Y, X)
        f(face, 0, o + 0.02, H + 0.10, 2 * a + 0.3 * (face in "sn"), 0.34, 0.42, BRICK, 0.0)
    # Font: tassa de dotze cares sobre dotze lleons
    dod = [(cos(tau * i / 12), sin(tau * i / 12)) for i in range(12)]
    add(prism_xy([(1.75 * a, 1.75 * b) for a, b in dod], 0.0, 0.16, MARBLE, 0.0))
    lions(12, 0.98, 0.15, 0.88, 76, False)
    L._shade(add(closed_loft([[(r * a, r * b, z) for r, z in ((0.55, 0.78), (0.95, 0.80), (1.18, 1.02), (1.18, 1.16), (1.06, 1.16), (0.90, 0.98), (0.55, 0.96))] for a, b in dod], "Tassa", MARBLE)), 30.0)
    add(prism_xy([(1.03 * a, 1.03 * b) for a, b in dod], 1.02, 1.08, WATER, 0.0))
    turn([(0.55, 0.0), (0.30, 0.10), (0.26, 0.62), (0.10, 0.70), (0.08, 1.02), (0.16, 1.10), (0, 1.12)], MARBLE, (0, 0, 0.16), segs=12)
    solid((2.4, 2.4, 1.2), (0, 0, 0.7))
    for x, y in ((-8.7, -5.8), (8.7, 5.8)):
        anchor("npc", (x, y, 0.1))
    anchor("light", (0, 0, 2.2))


@asset("GRX_FachadaCatedral", "Façana de la catedral", "edifici", "granada", budget=26000)
def facana_catedral():
    """Frontis de 26 m amb l'esquena plana a y = 0: tres grans arcs d'Alonso Cano i la torre a l'esquerra."""
    SAND, DARKS = "MAT_KcLimestone", "MAT_KcLimestoneDark"
    X, H = 9.4, 17.6
    back, front = 0.9, 2.7
    arcs = [(-6.05, 3.5, 11.7), (0.0, 5.0, 12.6), (6.05, 3.5, 11.7)]
    add(wall("s", -X, X, 0, H, 0.0, back, DARKS, (), None, 0.0))
    add(wall("s", -X, X, 0, H, back + 0.02, front, SAND, [rect_hole(u, 0, w + 0.04, zs + w / 2 + 0.16) for u, w, zs in arcs], None, 0.02))
    solid((2 * X, back, H), (0, -back / 2, H / 2))
    piers = [(-X, -7.82), (-4.28, -2.52), (2.52, 4.28), (7.82, X)]
    for a, b in piers:
        solid((b - a, front, H), ((a + b) / 2, -front / 2, H / 2))
    for u, w, zs in arcs:
        c = arch_panel("s", u, zs - 0.1, w + 0.04, w / 2 + 0.26, zs, "mig", back + 0.03, front - 0.01, SAND, w, 20)
        arch_band("s", c, front, 0.30, 0.10, SAND)
        archivolt("s", u, zs, w - 0.9, back, 0.24, 0.30, SAND, n=18, key=False, imposts=False)
        # Intradós amb cassetons
        for i in range(9):
            t = pi * (i + 0.5) / 9
            q = w / 2 - 0.03
            with group((u + q * cos(t), -(back + front) / 2, zs + q * sin(t)), (0, pi / 2 - t, 0)):
                add(L.box((w * 0.105, 1.15, 0.10), (0, 0, 0), mat_name=DARKS, bevel=0.0))
        solid((w + 0.04, front - back, H - zs - w / 2), (u, -(front + back) / 2, (H + zs + w / 2) / 2))
        # Entaulament que parteix cada arc en dos pisos
        f("s", u, back + 0.30, 7.62, w, 0.62, 0.56, SAND, 0.0)
        moulding("s", u - w / 2, u + w / 2, back + 0.55, 7.85, CORNICE, SAND)
        many("s", [(u - w / 2 + w * (i + 0.5) / 10, back + 0.62, 7.62, w / 26, 0.10, 0.42) for i in range(10)], DARKS)
        big = w > 4
        dw, dh = (2.5, 4.7) if big else (1.7, 3.7)
        # Portes
        f("s", u, back + 0.02, dh / 2, dw, 0.06, dh, WOODDARK, 0.0)
        cols, rows_ = (4 if big else 2), 5
        many("s", [(u - dw / 2 + dw * (i + 0.5) / cols, back + 0.07, dh * (k + 0.5) / rows_, dw / cols - 0.12, 0.08, dh / rows_ - 0.12) for i in range(cols) for k in range(rows_)], WOODDARK, 0.80)
        many("s", [(u - dw / 2 + dw * i / cols, back + 0.10, dh * k / rows_, 0.07, 0.08, 0.07) for i in range(1, cols) for k in range(1, rows_)], BRASS, 0.4)
        for s in (-1, 1):
            f("s", u + s * (dw / 2 + 0.17), back + 0.12, dh / 2, 0.34, 0.30, dh, SAND, 0.02)
            pil("s", u + s * (w / 2 - 0.24), back, 0.0, 7.36, 0.42, 0.22, SAND)
            pil("s", u + s * (w / 2 - 0.24), back, 8.2, zs + 0.05, 0.42, 0.20, SAND)
        f("s", u, back + 0.16, dh + 0.20, dw + 0.90, 0.40, 0.40, SAND, 0.02)
        ped("s", u, back + 0.10, dh + 0.46, dw + 0.80, 0.62 if big else 0.46, 0.38, SAND, not big)
        anchor("door", (u, -front, 0), 0, dw, dh)
        # Medalló de baix i finestral de dalt
        zm = dh + (1.62 if big else 1.75)
        if big:
            shield("s", u, back + 0.04, zm + 0.15, 0.66, SAND)
            oculus("s", u, back, 10.75, 1.30, SAND, "MAT_StainedBlue", 0.40, 28)
            star_ring("s", u, back + 0.01, 10.75, 1.34, 0.10, 0.12, SAND)
            star_ring("s", u, back + 0.01, 10.75, 0.70, 0.08, 0.12, SAND, pi / 8)
            star_plate("s", u, back + 0.03, 10.75, 0.30, 0.10, BRASS)
            for s in (-1, 1):
                turn([(0, 0), (0.16, 0), (0.12, 0.3), (0.17, 0.96), (0, 0.96)], SAND, (u + s * 1.65, -back - 0.30, 7.86), segs=10)
                robed((u + s * 1.65, -back - 0.30, 8.8), 0, 0.72, MARBLE, 620, False)
            # Medalló de l'Encarnació sobre l'ull de bou
            oculus("s", u, back, 13.35, 0.60, SAND, MARBLE, 0.24, 18)
            for s, k in ((-1, 0.40), (1, 0.34)):
                turn([(0.13, 0), (0.10, 0.25), (0.11, 0.36), (0.04, 0.42), (0.07, 0.50), (0, 0.58)], MARBLE, (u + s * 0.22, -back - 0.06, 13.02), segs=8)
        else:
            oculus("s", u, back, zm, 0.55, SAND, MARBLE, 0.24, 18)
            star_plate("s", u, back + 0.02, zm, 0.36, 0.08, SAND)
            f("s", u, back + 0.02, 9.75, 1.25, 0.05, 2.5, "MAT_StainedBlue", 0.0)
            cc = arch_panel("s", u, 8.45, 1.75, 3.35, 10.75, "mig", back - 0.02, back + 0.18, SAND, 1.25, 12)
            add(flat("s", [(u + 0.63 * cos(pi * i / 10), 10.74 + 0.63 * sin(pi * i / 10)) for i in range(11)], back, back + 0.04, "MAT_StainedBlue", "Vidre"))
            arch_band("s", cc, back + 0.18, 0.12, 0.06, DARKS)
            many("s", [(u + k * 0.31, back + 0.07, 9.9, 0.05, 0.06, 2.9) for k in (-1, 0, 1)] + [(u, back + 0.07, 8.7 + 0.7 * k, 1.25, 0.06, 0.05) for k in range(4)], DARK)
            oculus("s", u, back, 12.45, 0.34, SAND, DARK, 0.18, 14)
    # Contraforts: pilastra doble per pis, medallons i cornisa que ressalta
    for i, (a, b) in enumerate(piers):
        c, w = (a + b) / 2, min(1.2, (b - a) - 0.42)
        f("s", c, front + 0.18, 0.62, b - a + 0.22, 0.50, 1.24, DARKS, 0.03)
        for z0, z1, d in ((1.24, 7.36, 0.34), (8.25, 14.7, 0.28)):
            pil("s", c, front, z0, z1, w, d, SAND, 0.62, 0.42)
            f("s", c, front + d + 0.01, (z0 + z1) / 2 - 0.1, w * 0.56, 0.05, z1 - z0 - 2.3, DARKS, 0.0)
            for t in (0.30, 0.68):
                oculus("s", c, front + d + 0.02, z0 + (z1 - z0) * t, w * 0.17, SAND, SAND, 0.07, 10)
        for z in (7.36, 14.7):
            f("s", c, front + 0.20, z + 0.24, b - a + 0.16, 0.56, 0.50, SAND, 0.0)
            moulding("s", a - 0.10, b + 0.10, front + 0.42, z + 0.46, CORNICE, SAND)
            for q in (-1, 1):
                f("s", c + q * ((b - a) / 2 + 0.24), front + 0.10, z + 0.63, 0.40, 0.64, 0.30, SAND, 0.0)
    # Entaulament general, àtic i remats
    f("s", 0, front + 0.02, 16.05, 2 * X, 0.20, 0.60, SAND, 0.0)
    many("s", [(-X + 0.4 + (2 * X - 0.8) * i / 30, front + 0.15, 16.05, 0.20, 0.12, 0.46) for i in range(31)], DARKS)
    moulding("s", -X - 0.12, X + 0.12, front + 0.06, 16.30, ((0.05, 0.0), (0.12, 0.10), (0.30, 0.20), (0.34, 0.34), (0.60, 0.44), (0.64, 0.62), (0.56, 0.68)), SAND)
    f("s", 0, front / 2, H + 0.10, 2 * X + 0.2, front + 0.5, 0.22, SAND, 0.02)
    for c in (-8.6, -3.4, 3.4, 8.6):
        f("s", c, front - 0.55, H + 0.65, 1.0, 1.0, 0.95, SAND, 0.03)
        turn([(0.36, 0), (0.36, 0.10), (0.20, 0.22), (0.42, 0.62), (0.46, 0.85), (0.30, 1.12), (0.10, 1.25), (0.16, 1.40), (0.05, 1.62), (0, 1.95)], SAND, (c, -front + 0.55, H + 1.12), segs=12)
    add(flat("s", [(-2.9, H + 0.2), (2.9, H + 0.2), (2.6, H + 0.9), (1.5, H + 1.3), (0.9, H + 2.1), (-0.9, H + 2.1), (-1.5, H + 1.3), (-2.6, H + 0.9)], front - 1.1, front - 0.3, SAND, "Atic"))
    ped("s", 0, front - 0.35, H + 2.15, 2.1, 0.55, 0.25, SAND)
    shield("s", 0, front - 0.32, H + 1.25, 0.58, SAND)
    # Torre de l'esquerra: tres cossos, el de dalt mai no es va acabar
    tx0, tx1, ty, th = -X - 5.6, -X + 0.02, 5.4, 22.5
    c = (tx0 + tx1) / 2
    zz = [(0.0, 7.6), (7.6, 14.95), (14.95, th)]
    with group((c, 0, 0)):
        h2 = (tx1 - tx0) / 2
        for i, (z0, z1) in enumerate(zz):
            g = 0.16 * i
            holes = {fc: [arc_hole(0 if fc in "sn" else -ty / 2, 19.2, 2.2, z0=16.6)] for fc in "snew"} if i == 2 else {}
            body(-h2 + g, h2 - g, -ty + g, -0.02, z1, holes, t=0.8, z0=z0, mat=SAND, bevel=0.02, collide=False)
            for fc, a, o, mid in (("s", h2 - g, ty - g, 0.0), ("w", (ty - g) / 2, h2 - g, -(ty - g) / 2), ("e", (ty - g) / 2, h2 - g, -(ty - g) / 2)):
                if fc == "e" and i < 2:
                    continue
                for s in (-1, 1):
                    pil(fc, mid + s * (a - 0.42), o, z0 + (0.9 if i == 0 else 0.5), z1 - 0.66, 0.62, 0.22, SAND, 0.42, 0.3)
                f(fc, mid, o + 0.10, z0 + (0.42 if i == 0 else 0.22), 2 * a + 0.30, 0.44, 0.92 if i == 0 else 0.5, DARKS, 0.0)
                f(fc, mid, o + 0.06, z1 - 0.42, 2 * a + 0.10, 0.26, 0.44, SAND, 0.0)
                moulding(fc, mid - a, mid + a, o + 0.10, z1 - 0.24, CORNICE, SAND, True)
                if i == 2:
                    arch(P, fc, mid, 19.2, 2.2, 1.1, o - 0.8, o, SAND)
                    archivolt(fc, mid, 19.2, 2.2, o, 0.26, 0.10, DARKS, n=12)
                else:
                    zc = z0 + (z1 - z0) * 0.50
                    f(fc, mid, o + 0.012, zc, 1.0, 0.05, 2.0, DARK, 0.0)
                    many(fc, [(mid + q * 0.62, o + 0.08, zc, 0.24, 0.22, 2.1) for q in (-1, 1)] + [(mid, o + 0.10, zc + 1.16, 1.7, 0.26, 0.24), (mid, o + 0.10, zc - 1.12, 1.7, 0.26, 0.20)], SAND)
                    ped(fc, mid, o, zc + 1.36, 1.7, 0.42, 0.24, SAND, i == 1)
                    many(fc, [(mid + (k - 1) * 0.28, o + 0.05, zc, 0.03, 0.03, 2.0) for k in range(3)], IRON)
        for fc, a, o in (("n", h2 - 0.32, -0.02),):
            arch(P, fc, 0, 19.2, 2.2, 1.1, o - 0.8, o, SAND)
        turn([(0, 1.02), (0.14, 1.02), (0.28, 0.96), (0.36, 0.78), (0.40, 0.42), (0.52, 0.16), (0.66, 0.0), (0.60, -0.02), (0.36, 0.3), (0, 0.8)], "MAT_KcCopperGreen", (0, -ty / 2, 17.95), segs=18, angle=50)
        f("s", 0, ty / 2, 20.62, 0.34, ty - 1.6, 0.36, WOODDARK, 0.0)
        f("s", 0, ty / 2, 19.70, 0.10, 0.30, 1.60, IRON, 0.0)
        f("s", 0, ty / 2, 16.4, 2 * h2 - 0.8, ty - 0.7, 0.2, DARKS, 0.0)
        zt = th + 0.06
        c4 = [(-h2 - 0.1, -ty - 0.1), (h2 + 0.1, -ty - 0.1), (h2 + 0.1, 0.0), (-h2 - 0.1, 0.0)]
        for (a, b), (d, e) in zip(c4, c4[1:] + c4[:1]):
            roof_plane((a, b, zt), (d, e, zt), (0, -ty / 2, zt + 1.5), (0, -ty / 2, zt + 1.5), 0.42, 2)
            add(bar3((a, b, zt + 0.10), (0, -ty / 2, zt + 1.62), 0.18, 0.14, ROOF, 0.0))
        finial(0, -ty / 2, zt + 1.5, 0.9)
    solid((tx1 - tx0, ty, th), (c, -ty / 2, th / 2))
    steps("s", 0, front + 0.40, 2 * X - 0.4, 3, 0.15, 0.42, ALAB)
    for u in (-3.4, 3.4):
        star_lamp((u, -front - 0.78, 4.6), 0.24)
        pipe([(u, -front - 0.3, 5.1), (u, -front - 0.78, 5.25), (u, -front - 0.78, 4.92)], 0.02, BRASS, 0.08, 6)
