"""M-Zero, barri: corrala, casa de totxo, mitgera oberta amb pisos habitats i quiosc de fosa."""
from mz_parts import *  # noqa: F401,F403
from mz_parts import CORNICE, STRING, L, P
from bcn_parts import patch

GOLD_ = "MAT_KcGoldDirty"
OCHRE, ROSE, CREAM, AZUL = "MAT_KcStuccoOchre", "MAT_KcStuccoRose", "MAT_KcTileCream", "MAT_KcStuccoBlue"


def tile_roof(x0, x1, y0, y1, z0, z1, mat=ROOF):
    """Vessant de teula corba, barat: puja de `z0` (ràfec, y0) a `z1` (carener, y1)."""
    n = max(6, round(abs(x1 - x0) / 0.30)) * 2
    sheet(lambda u, v: (x0 + (x1 - x0) * u, y0 + (y1 - y0) * v, z0 + (z1 - z0) * v + 0.045 * cos(u * n * pi)), n, 1, 0.05, mat, 15.0)




def hip_ring(outer, ridge, z0, z1, mat=ROOF, wave=0.34):
    """Quatre vessants de teula en anell entre dos rectangles (x0, y0, x1, y1), amb els careners en biaix."""
    big = outer if outer[2] - outer[0] > ridge[2] - ridge[0] else ridge
    small, zb, zs = (ridge, z0, z1) if big is outer else (outer, z1, z0)
    c = lambda r: [(r[0], r[1]), (r[2], r[1]), (r[2], r[3]), (r[0], r[3])]
    B, S_ = c(big), c(small)
    for i in range(4):
        a, b = Vector(B[i]), Vector(B[(i + 1) % 4])
        d = (b - a).normalized()
        inn = Vector((-d.y, d.x))
        s0, s1 = Vector(S_[i]) - a, Vector(S_[(i + 1) % 4]) - a
        depth, L0, u0, u1 = s0.dot(inn), (b - a).length, s0.dot(d), s1.dot(d)
        n = max(4, round(L0 / wave)) * 2

        def fn(u, v, a=a, d=d, inn=inn, depth=depth, L0=L0, u0=u0, u1=u1, n=n):
            t = u * L0
            k = max(0.0, min(1.0, t / u0, (L0 - t) / (L0 - u1))) * v
            p = a + d * t + inn * depth * k
            return (p.x, p.y, zb + (zs - zb) * k + 0.045 * cos(u * n * pi))
        sheet(fn, n, 1, 0.05, mat, 15.0)


# --- Corrala -------------------------------------------------------------------------------

@asset("MZ_Corrala", "Corrala amb galeries i pati", "edifici", "madrid", budget=22000)
def corrala():
    """14 × 13 m i tres plantes al voltant d'un pati transitable de 7 × 5,6 m, amb galeries de fusta, font, bugada i passadís d'entrada (1,8 m) des del carrer (-Y)."""
    X, Y, fl, n = 7.0, 6.5, 3.0, 3
    H = fl * n
    cx, cy0, cy1 = 3.5, -2.4, 3.2             # pati: x en ±3,5 i y de -2,4 a 3,2
    # Carrer: sòcol de granit, porta de carruatges, balcons
    us = (-5.4, -2.9, 2.9, 5.4)
    low = [rect_hole(u, 0.9, 1.05, 1.55) for u in us] + [arc_hole(0, 1.75, 1.8)]
    up = [rect_hole(u, fl * k + 0.12, 1.0, 2.15) for k in (1, 2) for u in (*us[:2], 0, *us[2:])]
    add(wall("s", -X, X, 0, H + 0.3, Y - 0.4, Y, OCHRE, low + up, None, 0.0))
    arched("s", 0, 1.75, 1.8, Y - 0.39, Y - 0.004, OCHRE)
    archivolt("s", 0, 1.75, 1.8, Y, 0.28, 0.10, GRANITE, n=10)
    boxes("s", [((a + b) / 2, Y + 0.04, 0.38, b - a, 0.16, 0.76) for a, b in ((-X, -0.92), (0.92, X))], GRANITE)
    for i, hole in enumerate(low[:4]):
        opening("s", hole, Y, "reixa" if i in (0, 3) else (""), 0.0, 2, 1, sill=GRANITE, surround=PALE)
    ok = ruin_windows("s", up, Y, 6, 0.3, 0.22, (PLANKG, SHEET, CAPOTE))
    lights("s", ok, Y, 0.30, JOINERY, 2, 2)
    boxes("s", [(u, Y - 0.29, z, w_, 0.04, h_) for u, z, w_, h_ in ok], GLASS)
    boxes("s", [(u + q * 0.60, Y + 0.02, z, 0.18, 0.10, 2.3) for u, z, _, _ in up for q in (-1, 1)] + [(u, Y + 0.04, z + 1.20, 1.6, 0.16, 0.2) for u, z, _, _ in up], PALE)
    for i, (u, z, _, _) in enumerate(up):
        if i != 6:
            balco("s", u, Y, z - 1.13, 1.45, 0.5, 0.30)
    moulding("s", -X, X, Y, H - 0.32, CORNICE, PALE)
    patch("s", -4.2, Y, 3.4, 1.5, 1.2, 3, BRICK)
    patch("s", 4.1, Y, 6.1, 1.9, 1.0, 5, BRICK)
    # Mitgeres i fons
    for face, e in (("w", X), ("e", X)):
        f(face, 0.2, e - 0.15, (H + 0.3) / 2, 2 * Y - 0.4, 0.30, H + 0.3, BRICK, 0.0)
    f("n", 0, Y - 0.15, (H + 0.3) / 2, 2 * X - 0.6, 0.30, H + 0.3, BRICK, 0.0)
    rear = [(u, 1.7 + fl * k) for k in range(3) for u in (-5, -1.8, 1.8, 5)]
    boxes("n", [(u, Y + 0.02, z, 0.86, 0.10, 1.1) for u, z in rear], GRANITE)
    boxes("n", [(u, Y + 0.05, z, 0.66, 0.06, 0.9) for i, (u, z) in enumerate(rear) if i % 3], GLASS)
    boxes("n", [(u, Y + 0.05, z, 0.66, 0.06, 0.9) for i, (u, z) in enumerate(rear) if not i % 3], PLANKG)
    f("n", 3.4, Y + 0.07, H / 2, 0.12, 0.12, H, CAST, 0.0)
    # Parets del pati amb portes i finestretes per planta
    def court(face, a, b, o, holes_, doors_):
        add(wall(face, a, b, 0, H + 0.1, -o - 0.16, -o, "MAT_KcWhitewash", holes_ + doors_, None, 0.0))
        boxes(face, [(u, -o - 0.13, z, w_, 0.04, h_) for u, z, w_, h_ in holes_], GLASS)
        boxes(face, [(u, -o - 0.10, z, 0.06, 0.07, h_) for u, z, w_, h_ in holes_] + [(u + q * (w_ / 2 - 0.03), -o - 0.08, z, 0.06, 0.12, h_) for u, z, w_, h_ in holes_ + doors_ for q in (-1, 1)], JOINERY)
        for i, (u, z, w_, h_) in enumerate(doors_):
            leaf(face, u, -o - 0.12, z - h_ / 2 + 0.01, w_ - 0.12, h_ - 0.03, (JOINERY, PLANK, SHEET, PLANKG)[(i * 3 + ord(face)) % 4], "plafons" if (i * 3 + ord(face)) % 4 == 0 else "llis")
        boxes(face, [((a + b) / 2, -o + 0.005, 0.55 + fl * k, b - a, 0.03, 1.02) for k in (1, 2)], AZUL)
    side_d = lambda us_: [rect_hole(u, fl * k + 0.02, 0.88, 2.05) for k in range(n) for u in us_]
    side_w = lambda us_: [rect_hole(u, fl * k + 1.05, 0.62, 0.95) for k in range(n) for u in us_]
    # Cada paret mira cap a dins: 'n' és la del davant, 's' la del fons, 'e' la de l'oest i 'w' la de l'est
    court("s", -cx, cx, cy1, side_w((-2.9, -0.5, 1.9)), side_d((-1.7, 0.7, 2.9)))
    court("e", cy0, cy1, cx, side_w((-1.6, 1.6)), side_d((0.0,)))
    court("w", cy0, cy1, cx, side_w((-1.6, 1.6)), side_d((0.0,)))
    nd = [d for d in side_d((-2.2, 2.2))]
    add(wall("n", -cx, cx, 0, H + 0.1, cy0 - 0.16, cy0, "MAT_KcWhitewash", nd + [rect_hole(0, 0, 1.8, 2.5)] + [rect_hole(0, fl * k + 1.05, 0.62, 0.95) for k in (1, 2)], None, 0.0))
    boxes("n", [(u, cy0 - 0.11, z, 0.86, 0.06, h_) for u, z, _, h_ in nd], JOINERY)
    boxes("n", [(0, cy0 - 0.11, fl * k + 1.52, 0.6, 0.05, 0.93) for k in (1, 2)], GLASS)
    # Passadís d'entrada
    for s in (-1, 1):
        f("s", s * 0.998, (Y - 0.4 - cy0 + 0.16) / 2, 1.3, 0.18, Y - 0.4 + cy0 - 0.12, 2.6, "MAT_KcWhitewash", 0.0)
        f("s", s * 0.895, (Y - 0.4 - cy0 + 0.16) / 2, 0.6, 0.02, Y - 0.4 + cy0 - 0.12, 1.2, AZUL, 0.0)
    f("s", 0, (Y - 0.4 - cy0 + 0.16) / 2, 2.72, 2.1, Y - 0.4 + cy0 - 0.12, 0.14, PLANKG, 0.0)
    f("s", 0, (Y - cy0) / 2, 0.02, 1.82, Y + cy0 + 0.02, 0.07, "MAT_KcCobble", 0.0)
    with group((-0.86, -Y + 0.42, 0.05), (0, 0, 1.45)):
        leaf("s", 0.44, 0.0, 0, 0.86, 2.3, JOINERY, "plafons")
    # Pati empedrat amb regueró
    f("s", 0, -(cy0 + cy1) / 2, 0.01, 2 * cx, cy1 - cy0, 0.06, "MAT_KcCobble", 0.0)
    f("s", 0, -(cy0 + cy1) / 2, 0.035, 0.34, cy1 - cy0, 0.05, GRANITE, 0.0)
    solid((2 * X, 2 * Y, 0.06), (0, 0, 0.0))
    # Galeries de fusta a tres costats, amb peus drets de cap a peus
    g = 1.05
    for k in (1, 2):
        z = fl * k
        plank_deck(-cx, cx, cy1 - g, cy1, z, 5, PLANKG, k)
        for s in (-1, 1):
            plank_deck(*sorted((s * cx, s * (cx - g))), cy0, cy1 - g, z, 5, PLANKG, 3 * k + s, along="y")
        rim = [(-cx + g, cy0), (-cx + g, cy1 - g), (cx - g, cy1 - g), (cx - g, cy0)]
        bars([[(x, y, z - 0.13) for x, y in rim]], 0.14, PLANK, 0.18, caps=True)
        bars([[(x, y, z + 0.98) for x, y in rim]], 0.09, JOINERY, 0.07, caps=True)
        bars([[(x, y, z + 0.12) for x, y in rim]], 0.05, JOINERY, 0.06, caps=True)
        for a, b in zip(rim, rim[1:]):
            m = round((Vector(b) - Vector(a)).length / 0.17)
            pts = [Vector(a).lerp(Vector(b), (i + 0.5) / m) for i in range(m)]
            rng = Random(k * 5 + m)
            bars([[(q.x, q.y, z + 0.10), (q.x, q.y, z + 0.96)] for q in pts if rng.random() > 0.10], 0.035, JOINERY)
        # Bigues que surten de la paret
        boxes("s", [(-cx + 0.45 + 0.87 * i, -cy1 + g / 2, z - 0.12, 0.10, g, 0.14) for i in range(8)], PLANK)
        for s, yaw in ((-1, 1), (1, 1)):
            solid((0.08, cy1 - g - cy0, 1.0), (s * (cx - g), (cy0 + cy1 - g) / 2, z + 0.5))
        solid((2 * (cx - g), 0.08, 1.0), (0, cy1 - g, z + 0.5))
    posts = [(-cx + g, cy0 + 0.1), (-cx + g, 0.0), (-cx + g, cy1 - g), (0, cy1 - g), (cx - g, cy1 - g), (cx - g, 0.0), (cx - g, cy0 + 0.1)]
    for x, y in posts:
        f("s", x, -y, 0.16, 0.30, 0.30, 0.34, GRANITE, 0.02)
        bars([[(x, y, 0.3), (x, y, H + 0.02)]], 0.16, PLANK)
        bars([[(x, y, fl * k - 0.62), (x + (0 if x else d), y + (d if x else 0), fl * k - 0.2)] for k in (1, 2, 3) for d in (0.42, -0.42)], 0.08, PLANK)
        solid((0.26, 0.26, H), (x, y, H / 2))
    # Teulades: quatre vessants cap enfora i ràfec cap al pati
    zr, zi = H + 1.45, H + 0.12
    ridge = (-cx - 1.6, -Y + 1.9, cx + 1.6, cy1 + 1.6)
    hip_ring((-X - 0.25, -Y - 0.45, X + 0.25, Y + 0.30), ridge, H + 0.22, zr)
    hip_ring((-cx + g - 0.35, cy0 + 0.30, cx - g + 0.35, cy1 - g - 0.35), ridge, zi, zr)
    rc = [(ridge[0], ridge[1]), (ridge[2], ridge[1]), (ridge[2], ridge[3]), (ridge[0], ridge[3])]
    out_ = [(-X - 0.25, -Y - 0.45), (X + 0.25, -Y - 0.45), (X + 0.25, Y + 0.30), (-X - 0.25, Y + 0.30)]
    bars([[(*p, zr + 0.04) for p in rc + rc[:1]]] + [[(*p, zr + 0.04), (*q, H + 0.26)] for p, q in zip(rc, out_)], 0.24, ROOF, 0.14, caps=True)
    f("s", 0, Y - 0.10, H + 0.12, 2 * X, 0.3, 0.24, OCHRE, 0.0)
    f("s", -4.6, 3.2, zr + 0.35, 0.8, 0.55, 1.5, BRICK, 0.0)
    f("s", 4.9, -4.2, zr + 0.35, 0.8, 0.55, 1.5, BRICK, 0.0)
    for x, y in ((-4.6, -3.2), (4.9, 4.2)):
        f("s", x, -y, zr + 1.13, 0.95, 0.7, 0.08, GRANITE, 0.0)
        cyl(0.13, 0.4, (x, y, zr + 1.35), ROOF, segs=8)
    anchor("smoke", (-4.6, -3.2, zr + 1.6))
    # Vida: font, bugada de galeria a galeria, bidó amb foc, matalàs i llum
    turn([(0, 0), (0.50, 0), (0.50, 0.55), (0.56, 0.60), (0.56, 0.66), (0.44, 0.66), (0.42, 0.40), (0, 0.40)], GRANITE, (0.0, 1.35, 0.03), segs=12, angle=40)
    turn([(0, 0.4), (0.15, 0.4), (0.12, 1.25), (0.20, 1.32), (0.05, 1.5), (0, 1.55)], CAST, (0.0, 1.35, 0.03), segs=10)
    pipe([(0, 1.25, 1.15), (0, 1.02, 1.16), (0, 1.0, 1.04)], 0.022, CAST, 0.05, 6)
    solid((1.0, 1.0, 0.7), (0, 1.35, 0.35))
    for y, z, seed in ((-0.9, 4.02, 3), (0.9, 7.02, 5)):
        cable((-cx + g, y, z), (cx - g, y, z), 0.22, 0.012, DARK, 10)
        rng = Random(seed)
        for i in range(6):
            x = -2.0 + 0.78 * i + rng.uniform(-0.1, 0.1)
            zz = z - 0.22 * (1 - (x / 2.45) ** 2)
            w_, h_ = rng.uniform(0.4, 0.62), rng.uniform(0.55, 1.05)
            m = (CAPOTE, "MAT_KcClothWhite", CAPOTE, "MAT_KcTarpBlue", "MAT_KcClothWhite", "MAT_KcClothWhite")[(i + seed) % 6]
            sheet(lambda a, b, x=x, zz=zz, w_=w_, h_=h_: (x + (a - 0.5) * w_, y + 0.05 * sin(a * 7) * b, zz + 0.01 - h_ * b), 5, 3, 0.012, m)
    fire_bowl(-1.35, -1.2, 0.05, 0.34, 0.6, 2, n=6)
    anchor("npc", (0.9, -0.6, 0.05), 40)
    anchor("light", (0, 0, 2.6))
    anchor("door", (0, -Y, 0), 0, 1.7, 2.3)
    # Col·lisions del cos: davant amb pas, costats i fons
    for s in (-1, 1):
        solid((X - 0.9, Y + cy0, H + 0.4), (s * (X + 0.9) / 2, (-Y + cy0) / 2, (H + 0.4) / 2))
        solid((X - cx, 2 * Y - 0.0 - (Y + cy0), H + 0.4), (s * (X + cx) / 2, (cy0 + Y) / 2, (H + 0.4) / 2))
    solid((1.8, Y + cy0, H - 2.4), (0, (-Y + cy0) / 2, (H + 2.65) / 2 + 0.05))
    solid((2 * cx, Y - cy1, H + 0.4), (0, (Y + cy1) / 2, (H + 0.4) / 2))


# --- Casa de totxo i balcons ----------------------------------------------------------------

@asset("MZ_CasaLadrillo", "Casa de totxo i balcons", "modul", "madrid", budget=13000)
def casa_ladrillo():
    """8 m d'ample, 4 m de fons i quatre plantes (14,4 m): totxo aplantillat, balcons de ferro, mirador de fusta i taverna tancada als baixos."""
    w, h, e = 8.0, PB + FL * 3, 4.0
    low = [rect_hole(-2.5, 0, 1.25, 3.0), rect_hole(0.15, 0.7, 2.4, 2.5), rect_hole(2.75, 0.0, 1.2, 3.0)]
    pierced("s", -e, e, 0, PB, 0, GRANITE, low, 0.40, DARK)
    us = (-2.75, 0, 2.75)
    up = [rect_hole(u, PB + FL * k + 0.12, 1.1, 2.4) for k in range(3) for u in us if (k, u) not in ((0, 0), (1, 0))]
    pierced("s", -e, e, PB, h, 0, BRICK, up, 0.36)
    ok = ruin_windows("s", up, 0, 4, 0.36, 0.25)
    lights("s", ok, 0, 0.36, JOINERY, 2, 2)
    # Dibuix del totxo: pilastres, arcs escarsers, dentells i impostes
    boxes("s", [(u + q * 0.72, 0.04, z, 0.26, 0.14, 2.45) for u, z, _, _ in up for q in (-1, 1)], RUIN)
    for u, z, _, _ in up:
        arch_band("s", [(u + a, z + 1.02 + b) for a, b in arc_curve("escarser", 1.35, 8)], 0.0, 0.30, 0.13, RUIN)
        f("s", u, 0.10, z + 1.50, 0.24, 0.20, 0.42, PALE, 0.0)
    for s in (-1, 1):
        boxes("s", [(s * (e - 0.26), 0.05, PB + 0.36 + 0.72 * k, 0.52 - 0.12 * (k % 2), 0.16, 0.60) for k in range(13)], RUIN)
    for k in (1, 2):
        f("s", 0, 0.05, PB + FL * k - 0.10, w, 0.16, 0.14, PALE, 0.0)
        dentils("s", -e, e, 0.0, PB + FL * k - 0.27, RUIN, 0.12, 0.14, 0.14, 0.12)
    for u, z, _, _ in up:
        balco("s", u, 0.0, z - 1.31, 1.75, 0.6, 0.20)
    # Mirador de fusta de dues plantes
    for k in (0, 1):
        z = PB + FL * k
        f("s", 0, 0.42, z + 0.02 + 0.05, 2.1, 0.92, 0.16, PALE, 0.0)
        f("s", 0, 0.42, z + 0.55, 1.90, 0.78, 0.86, JOINERY, 0.0)
        f("s", 0, 0.42, z + 1.95, 1.78, 0.70, 1.95, GLASS, 0.0)
        boxes("s", [(-0.95 + 0.475 * i, 0.80, z + 1.95, 0.07, 0.07, 1.95) for i in range(5)] + [(0, 0.80, z + 2.40, 1.9, 0.06, 0.06), (0, 0.80, z + 2.92, 1.96, 0.10, 0.12), (0, 0.80, z + 1.0, 1.96, 0.10, 0.08)] +
              [(q * 0.92, 0.42, z + zz, 0.08, 0.74, hh) for q in (-1, 1) for zz, hh in ((1.0, 0.08), (2.92, 0.12), (2.40, 0.06))] + [(-0.71 + 0.475 * i, 0.82, z + 0.55, 0.36, 0.04, 0.62) for i in range(4)], JOINERY)
    f("s", 0.24, 0.79, PB + FL + 1.7, 0.43, 0.05, 1.3, PLANKG, 0.0)
    f("s", 0, 0.42, PB + FL * 2 + 0.02, 2.15, 0.95, 0.12, LEAD, 0.0)
    for s in (-1, 1):
        volute("s", s * 0.82, 0.10, PB - 0.18, 0.24, 1, PALE)
    # Baixos: portal, taverna de fusta vermella i porta de carbonera
    rusticated("s", -e, e, 0, 0.5, PB - 0.45, GRANITE, 0.62, 0.08, [rect_hole(-2.5, 0, 1.5, 3.2), (0.15, 1.9, 3.1, 3.8), rect_hole(2.75, 0, 1.45, 3.2)], 6, long=1.1)
    leaf("s", -2.5, -0.28, 0, 1.2, 2.45, JOINERY, "plafons", GOLD_)
    f("s", -2.5, -0.28, 2.52, 1.25, 0.14, 0.12, GRANITE, 0.0)
    boxes("s", [(0.15 + q * 1.36, 0.06, 1.75, 0.34, 0.24, 3.5) for q in (-1, 1)] + [(0.15, 0.08, 3.70, 3.1, 0.30, 0.62), (0.15, 0.14, 4.06, 3.3, 0.40, 0.12), (0.15, 0.04, 0.36, 2.4, 0.18, 0.70)], "MAT_KcMetalRed")
    boxes("s", [(-0.63 + 0.78 * i, 0.15, 0.36, 0.62, 0.03, 0.48) for i in range(3)], GOLD_)
    text("VINOS", place("s", 0.15, 0.245, 3.55), 0.34, GOLD_, 0.04, res=1)
    lights("s", [rect_hole(0.15, 0.7, 2.4, 2.5)], 0, 0.30, "MAT_KcMetalRed", 3, 2)
    f("s", -0.63, -0.22, 1.6, 0.76, 0.05, 1.75, SHEET, 0.0)
    for k in range(5):
        add(L.box((1.5, 0.05, 0.26), place("s", 2.75, 0.03 + 0.02 * (k % 2), 0.45 + 0.55 * k), (0, 0.09 * sin(k * 2.1), 0), mat_name=PLANK if k % 2 else PLANKG, bevel=0.0))
    moulding("s", -e, e, 0.0, PB - 0.30, CORNICE, PALE)
    anchor("door", (-2.5, 0, 0), 0, 1.2, 2.45)
    wall_lamp("s", -1.62, 0.02, 3.0)
    party(w, h, front=0.36, mat=BRICK, parapet=0.5)
    # Cornisa de totxo escalonada, ràfec i golfes
    boxes("s", [(0, 0.00 + 0.06 * k, h + 0.03 + 0.14 * k, w, 0.24 + 0.12 * k, 0.15) for k in range(3)], RUIN)
    dentils("s", -e, e, 0.0, h - 0.12, RUIN, 0.18, 0.20, 0.24, 0.18)
    f("s", 0, 0.12, h + 0.43, w, 0.62, 0.12, PALE, 0.0)
    f("s", -1.6, -1.9, h + 0.85, 2.6, 2.2, 1.7, BRICK, 0.0)
    tile_roof(-3.1, -0.1, 0.5, 3.2, h + 1.62, h + 2.25)
    f("s", -1.6, -0.78, h + 0.9, 0.9, 0.06, 0.95, GLASS, 0.0)
    f("s", 2.6, -2.6, h + 0.9, 0.7, 0.5, 1.8, BRICK, 0.0)
    f("s", 2.6, -2.6, h + 1.84, 0.85, 0.65, 0.08, CEMENT, 0.0)
    antenna(1.2, 1.2, h, 2.4, 2)
    # Bugada i testos als balcons
    hang([(2.05, -0.60, PB + FL + 1.00), (2.75, -0.61, PB + FL + 1.00), (3.4, -0.60, PB + FL + 1.00)], 1.0, CAPOTE, folds=3, seed=2, torn=0.15, nv=3)
    for x, z in ((-3.2, PB + 0.16), (-2.4, PB + 0.16), (0.4, PB + FL * 2 + 0.16)):
        pot(x, -0.42, z, 0.13, True, int(x * 10))


# --- Mitgera oberta ----------------------------------------------------------------------------

@asset("MZ_MedianeraAbierta", "Mitgera oberta amb pisos habitats", "ruina", "madrid", budget=16000)
def medianera_abierta():
    """Mitja casa partida pel mig: 10 m d'ample, 4,6 m de fons i quatre plantes obertes a -Y, cadascuna habitada. Darrere, façana tapiada. 14,2 m d'alt."""
    W, D, fl, n = 5.0, 4.6, 3.2, 4
    H = fl * n
    cols = ((ROSE, OCHRE), (OCHRE, AZUL), (CREAM, ROSE), (AZUL, OCHRE))
    y0, y1 = -D / 2, D / 2
    # Mur del darrere amb finestres i mitgeres esglaonades per l'enderroc
    holes = grid_holes((-3.2, 0, 3.2), 0, n, 1.1, 1.5, fl, 0.95)
    add(wall("n", -W, W, 0, H + 0.6, y1 - 0.30, y1, BRICK, holes, None, 0.0))
    for i, (u, z, w_, h_) in enumerate(holes):
        m = (RUIN, GLASS, PLANKG, GLASS, SHEET)[(i * 3) % 5]
        f("n", u, y1 - 0.10, z, w_ - 0.01, 0.06, h_ - 0.01, m, 0.0)
        if m == GLASS:
            boxes("n", [(u, y1 - 0.06, z, 0.06, 0.05, h_), (u, y1 - 0.06, z + 0.2, w_, 0.05, 0.05)], JOINERY)
    sills("n", holes, y1, GRANITE, 0.10, 0.10, 0.12, 0.10)
    f("n", 0, y1 + 0.03, H + 0.64, 2 * W, 0.46, 0.14, GRANITE, 0.0)
    for k in range(1, n):
        f("n", 0, y1 + 0.03, fl * k, 2 * W, 0.10, 0.14, GRANITE, 0.0)
    for s, face in ((-1, "w"), (1, "e")):
        fn, marks = jag(4 + s, -1.6, 0.4, y0, y1 - 0.3, 0.42)
        add(wall(face, y0 + 0.25, y1 - 0.3, 0, H + 0.4, W - 0.30, W, BRICK, [], fn, 0.0, marks))
        solid((0.3, D, H - 0.6), (s * (W - 0.15), 0, (H - 0.6) / 2))
    solid((2 * W, 0.3, H), (0, y1 - 0.15, H / 2))
    rng = Random(9)
    xm = 0.4                                     # envà del mig
    for k in range(n + 1):
        z = fl * k
        # Forjat amb la vora esmossada, revoltons a la vista i bigues que sobresurten
        if k:
            m = 13
            edge = [(-W + 0.28 + (2 * W - 0.56) * i / m, y0 + 0.10 + rng.uniform(0.0, 0.5) + (0.9 if k == 3 and 8 < i < 12 else 0)) for i in range(m + 1)]
            prism([*edge, (W - 0.28, y1 - 0.28), (-W + 0.28, y1 - 0.28)], z - 0.20, z, CEMENT, 20)
            for i in range(9):
                x = -W + 0.7 + 1.07 * i
                add(bar3((x, y1 - 0.3, z - 0.27), (x + 0.02, y0 - rng.uniform(-0.25, 0.45), z - 0.27 - (0.10 if (i + k) % 5 == 0 else 0)), 0.15, 0.17, PLANK if (i + k) % 3 else PLANKG, 0.0))
            solid((2 * W - 0.5, D - 0.7, 0.3), (0, 0.2, z - 0.15))
        else:
            f("s", 0, 0, 0.03, 2 * W - 0.6, D - 0.5, 0.08, "MAT_KcTileCream", 0.0)
            solid((2 * W, D, 0.08), (0, 0, 0.02))
        if k == n:
            break
        # Cada habitació amb el seu paper
        for j, (a, b) in enumerate(((-W + 0.29, xm - 0.06), (xm + 0.06, W - 0.29))):
            zt = z + fl - 0.36
            mids = [q for q in holes if a < q[0] < b and z < q[1] < z + fl]
            add(wall("s", a, b, z + 0.02, zt, -y1 + 0.30, -y1 + 0.33, cols[k][j], mids, None, 0.0))
            f("s", (a + b) / 2, -y1 + 0.35, z + 0.10, b - a, 0.04, 0.16, JOINERY, 0.0)
            side = "e" if j == 0 else "w"
            f(side, 0.15, -(W - 0.31) , (z + zt) / 2, D - 0.95, 0.03, zt - z, cols[k][j], 0.0)
        fn, marks = jag(20 + k, -0.5, 0.0, y0 + 0.7, y1 - 0.35, 0.4)
        add(wall("e", y0 + 0.7, y1 - 0.32, z, z + fl - 0.2, xm - 0.06, xm + 0.06, cols[k][1], [rect_hole(1.05, z + 0.01, 0.85, 2.05)], None, 0.0))
        solid((0.12, 1.2, fl), (xm, y0 + 1.35, z + fl / 2))
    # PLANTA BAIXA: taller amb forn i banc
    f("s", -3.4, -1.0, 0.45, 1.8, 0.7, 0.10, PLANK, 0.0)
    boxes("s", [(-3.4 + q * 0.8, -1.0, 0.22, 0.10, 0.6, 0.42) for q in (-1, 1)], PLANKG)
    turn([(0, 0), (0.30, 0), (0.30, 0.88), (0, 0.88)], RUST, (-1.2, 0.7, 0.05), segs=12)
    flames(-1.2, 0.7, 0.86, 0.22, 0.45, 5, 1)
    f("s", 3.2, -1.35, 0.95, 1.7, 0.9, 1.75, SHEET, 0.0)
    boxes("s", [(3.2, -0.88, 0.5 + 0.55 * i, 1.6, 0.06, 0.06) for i in range(3)], CAST)
    # PRIMER: menjador amb taula, cadires i armari
    z = fl
    f("s", -2.9, 0.1, z + 0.74, 1.5, 0.85, 0.06, PLANK, 0.0)
    boxes("s", [(-2.9 + a * 0.66, 0.1 + b * 0.34, z + 0.36, 0.07, 0.07, 0.72) for a in (-1, 1) for b in (-1, 1)], PLANK)
    for x, y in ((-3.9, -0.1), (-1.9, -0.2)):
        boxes("s", [(x + a * 0.19, -y + b * 0.19, z + 0.22, 0.045, 0.045, 0.44) for a in (-1, 1) for b in (-1, 1)] + [(x, -y, z + 0.45, 0.44, 0.44, 0.05), (x + (0.2 if x > -3 else -0.2), -y, z + 0.75, 0.05, 0.42, 0.55)], JOINERY)
    f("s", 3.3, -1.55, z + 1.0, 1.7, 0.55, 2.0, JOINERY, 0.015)
    boxes("s", [(3.3 + q * 0.42, -1.26, z + 1.05, 0.76, 0.04, 1.65) for q in (-1, 1)], PLANK)
    # SEGON: dormitori amb llit de ferro i capot
    z = fl * 2
    f("s", -3.2, -0.6, z + 0.45, 1.4, 1.95, 0.22, "MAT_Mattress", 0.04)
    bars([[(-3.2 + q * 0.7, -0.35 + e, z), (-3.2 + q * 0.7, -0.35 + e, z + t)] for q in (-1, 1) for e, t in ((0.0, 0.8), (1.95, 1.1))] + [[(-3.9, 1.6, z + 1.08), (-2.5, 1.6, z + 1.08)], [(-3.9, -0.35, z + 0.78), (-2.5, -0.35, z + 0.78)], [(-3.9, -0.35, z + 0.34), (-3.9, 1.6, z + 0.34)], [(-2.5, -0.35, z + 0.34), (-2.5, 1.6, z + 0.34)]], 0.05, CAST, caps=True)
    sheet(lambda a, b: (-3.93 + 1.46 * a, -0.35 + 1.2 * b, z + 0.575 + 0.02 * sin(a * 13 + b * 5) - (0.28 * (abs(a - 0.5) - 0.47) / 0.03 if abs(a - 0.5) > 0.47 else 0)), 12, 5, 0.02, CAPOTE)
    f("s", 2.6, -1.2, z + 0.25, 1.9, 0.85, 0.50, "MAT_KcClothPurple", 0.05)
    f("s", 2.6, -1.55, z + 0.75, 1.9, 0.30, 0.75, "MAT_KcClothPurple", 0.05)
    bull_mark("s", 2.6, -y1 + 0.345, z + 1.9, 0.9, RED, 0.008, 0.03)
    # TERCER: pis esbotzat amb lona i barana de cable
    z = fl * 3
    sheet(lambda a, b: (-W + 0.2 + 4.8 * a, y1 - 0.25 - 4.3 * b, z + 3.05 - 0.75 * b - 0.35 * sin(pi * a) * sin(pi * b)), 10, 8, 0.02, "MAT_KcTarpBlue")
    bars([[(-W + 0.25, y0 + 0.15, z), (-W + 0.25, y0 + 0.02, z + 2.4)], [(-0.2, y0 + 0.3, z), (-0.2, y0 + 0.02, z + 2.4)]], 0.08, PLANK)
    for k, (a, b) in enumerate(((-4.7, 0.3), (0.5, 4.7), (-4.7, 0.3))):
        zz = fl * (k + 1)
        bars([[(a, y0 + 0.45, zz + 0.95), (b, y0 + 0.45, zz + 0.95)], [(a, y0 + 0.45, zz + 0.5), (b, y0 + 0.45, zz + 0.5)]] + [[(x, y0 + 0.62, zz - 0.1), (x, y0 + 0.45, zz + 1.0)] for x in (a, (a + b) / 2, b)], 0.045, RUST, caps=True)
    # Escala de mà entre plantes, canonades penjades, llums
    for k in range(3):
        x = 1.15
        bars([[(x + q * 0.2, y0 + 0.45, fl * k), (x + q * 0.2, y0 + 1.05, fl * (k + 1) + 0.6)] for q in (-1, 1)] + [[(x - 0.2, y0 + 0.45 + 0.6 * t / 12, fl * k + 3.8 * t / 12), (x + 0.2, y0 + 0.45 + 0.6 * t / 12, fl * k + 3.8 * t / 12)] for t in range(1, 12)], 0.045, PLANK)
    pipe([(-W + 0.42, y0 + 0.6, 0), (-W + 0.42, y0 + 0.6, H - 0.4), (-W + 0.9, y0 + 0.2, H - 0.9)], 0.05, CAST, 0.2, 7)
    pipe([(W - 0.42, y0 + 0.9, 0), (W - 0.42, y0 + 0.9, fl * 2.4), (W - 0.9, y0 + 0.2, fl * 2.3)], 0.04, RUST, 0.2, 7)
    for x, y, zz in ((-2.5, 0.2, fl * 2), (2.4, 0.3, fl * 3), (-2.4, 0.2, fl)):
        add(bar3((x, y, zz - 0.15), (x, y, zz - 0.85), 0.018, 0.018, DARK, 0.0))
        ball(0.09, (x, y, zz - 0.92), WARM, segs=8)
        anchor("light", (x, y, zz - 1.0))
    anchor("npc", (-1.2, -0.3, 0.06))
    anchor("npc", (2.4, 0.2, fl))
    debris(3.4, y0 - 0.55, 1.5, 0.7, 6, 14, (RUIN, CEMENT, PLANKG), collide=False)
    solid((2.0, 1.2, 0.45), (3.4, y0 - 0.5, 0.2))
    hang([(0.7, y0 + 0.43, fl * 2 + 0.95), (1.9, y0 + 0.40, fl * 2 + 0.95), (3.1, y0 + 0.43, fl * 2 + 0.95)], 2.4, CAPOTE, folds=4, seed=1, torn=0.3, nv=4)


# --- Quiosc -----------------------------------------------------------------------------------------

@asset("MZ_QuioscoFundicion", "Quiosc de fosa", "carrer", "madrid", budget=9000)
def quiosco_fundicion():
    """Quiosc vuitavat de ferro colat, 2,9 m d'ample i 4,4 m d'alt, amb cúpula d'escates i taulell obert a -Y: ara hi venen munició i vi."""
    r, zc = 1.22, 0.95
    pts = ngon(0, 0, r / cos(pi / 8), 8, -pi / 2 - pi / 8)
    prism(ngon(0, 0, (r + 0.16) / cos(pi / 8), 8, pi / 8), 0, 0.16, GRANITE)
    prism(ngon(0, 0, r / cos(pi / 8) - 0.05, 8, pi / 8), 0.14, 0.22, PLANKG)
    G = "MAT_KcIronGreen"
    for i, (a, b) in enumerate(edges(pts)):
        with on(a, b) as w:
            e = w.len / 2
            if i == 0:                              # taulell
                f("s", 0, 0.02, 0.60, w.len, 0.08, 0.76, G, 0.0)
                f("s", 0, 0.10, 1.02, w.len + 0.02, 0.44, 0.06, PLANK, 0.0)
                f("s", 0, 0.05, 0.60, w.len - 0.24, 0.06, 0.50, GOLD_, 0.0)
                f("s", 0, 0.075, 0.60, w.len - 0.30, 0.05, 0.44, G, 0.0)
            else:
                f("s", 0, 0, 0.58, w.len, 0.06, 0.74, G, 0.0)
                f("s", 0, 0.03, 0.58, w.len - 0.24, 0.05, 0.50, GOLD_, 0.0)
                f("s", 0, 0.045, 0.58, w.len - 0.30, 0.05, 0.44, G, 0.0)
                f("s", 0, 0.02, 0.97, w.len, 0.12, 0.07, G, 0.0)
                m = {4: SHEET, 6: "MAT_ShelterPoster", 3: "MAT_GlassDirty", 2: "MAT_ShelterPoster"}.get(i, "MAT_GlassDirty")
                f("s", 0, -0.02, 1.62, w.len - 0.1, 0.03, 1.26, m, 0.0)
                if m == "MAT_GlassDirty":
                    bars([[place("s", u, 0.0, 1.0), place("s", u, 0.0, 2.25)] for u in (-0.17, 0.17)] + [[place("s", -e, 0, 1.85), place("s", e, 0, 1.85)]], 0.03, G)
            # Arc calat i fris
            arch_panel("s", 0, 1.80, w.len - 0.12, 0.50, 1.86, "carpanell", -0.02, 0.03, G, n=10)
            f("s", 0, 0.03, 2.40, w.len + 0.02, 0.12, 0.26, G, 0.0)
            f("s", 0, 0.09, 2.40, w.len - 0.18, 0.03, 0.14, GOLD_, 0.0)
            boxes("s", [(-e + 0.10 + (w.len - 0.2) * k / 4, 0.16, 2.56, 0.05, 0.28, 0.08) for k in range(5)], G)
            w.solid((w.len, 0.14, 1.0 if i == 0 else 2.6), (0, 0, 0.5 if i == 0 else 1.3))
        turn([(0, 0), (0.10, 0), (0.10, 0.16), (0.06, 0.22), (0.045, 0.9), (0.075, 0.96), (0.045, 1.02), (0.04, 1.9), (0.09, 2.08), (0.09, 2.18), (0, 2.18)], G, (a[0], a[1], 0.18), segs=8)
    # Coberta d'escates amb crestall i globus
    def octo(q, z):
        return [(*p, z) for p in ngon(0, 0, q / cos(pi / 8), 8, pi / 8)]
    prism(ngon(0, 0, (r + 0.30) / cos(pi / 8), 8, pi / 8), 2.56, 2.64, G)
    L._shade(add(loft([octo(q, z) for q, z in ((1.52, 2.62), (1.42, 2.78), (1.18, 3.05), (0.82, 3.28), (0.46, 3.46), (0.40, 3.58))], "Coberta", SLATE)), 25.0)
    bars([[Vector(p) + Vector((p[0], p[1], 0)).normalized() * 0.015 for p in (octo(q, z)[k] for q, z in ((1.52, 2.62), (1.42, 2.78), (1.18, 3.05), (0.82, 3.28), (0.46, 3.46)))] for k in range(8)], 0.05, GOLD_)
    turn([(0, 0), (0.50, 0), (0.50, 0.06), (0.36, 0.10), (0.36, 0.34), (0.44, 0.38), (0.30, 0.50), (0.08, 0.66), (0.05, 0.80), (0.10, 0.88), (0, 0.98)], G, (0, 0, 3.52), segs=8)
    for k in range(8):                       # palmetes del ràfec
        a = tau * k / 8 + pi / 8 + pi / 8
        with group((1.50 * cos(a), 1.50 * sin(a), 2.64), (0, 0, a + pi / 2)):
            if k != 6:
                add(flat("s", [(-0.17, 0), (0.17, 0), (0.12, 0.12), (0.05, 0.13), (0, 0.27), (-0.05, 0.13), (-0.12, 0.12)], -0.015, 0.015, GOLD_, "Palmeta"))
    # Mercaderia: caixes de munició, garrafes i ganivets penjats; tendal de capot
    with on(*edges(pts)[0]) as w:
        for k, u in enumerate((-0.32, -0.12, 0.30)):
            f("s", u, 0.10, 1.05 + 0.08, 0.16, 0.24, 0.16, ("MAT_KcMetalGreen", RUST, "MAT_KcMetalGreen")[k], 0.008)
        bars([[place("s", u, 0.02, 2.18), place("s", u, 0.02, 1.92 - 0.05 * (k % 2))] for k, u in enumerate((-0.3, -0.15, 0.0, 0.15, 0.3))], 0.02, "MAT_KcRailSteel", 0.05)
    boxes("s", [(-0.5, -0.65, 0.6, 0.6, 0.35, 0.75), (0.45, -0.75, 0.5, 0.5, 0.35, 0.55)], PLANK)
    turn([(0, 0), (0.16, 0), (0.19, 0.12), (0.16, 0.30), (0.05, 0.40), (0.05, 0.48), (0, 0.48)], "MAT_GlassDirty", (0.45, 0.75, 0.78), segs=9)
    sheet(lambda a, b: (-0.98 + 1.96 * a, -r - 0.05 - 1.05 * b, 2.50 - 0.42 * b + 0.03 * sin(a * pi * 5) * b - (0.18 * (b - 0.86) / 0.14 if b > 0.86 else 0)), 12, 7, 0.012, CAPOTE)
    bars([[(q * 0.94, -r - 0.95, 2.13), (q * 0.55, -r - 0.02, 1.55)] for q in (-1, 1)], 0.03, CAST)
    bars([[(-0.98, -r - 0.95, 2.13), (0.98, -r - 0.95, 2.13)]], 0.035, CAST, caps=True)
    add(bar3((0, 0, 2.6), (0, 0, 2.1), 0.02, 0.02, DARK, 0.0))
    ball(0.09, (0, 0, 2.06), WARM, segs=8)
    anchor("light", (0, 0, 1.95))
    anchor("npc", (0, 0.1, 0.22))
