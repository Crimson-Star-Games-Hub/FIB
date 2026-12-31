"""M-Zero, reconstrucció salvatge: tot allò amb què la Horda apedaça la ciutat (xapa, vagons, ponts, bastides i forges)."""
from mz_parts import *  # noqa: F401,F403
from mz_parts import L, P

GOLD_ = "MAT_KcGoldDirty"


# --- Forat tapat ---------------------------------------------------------------------------

@asset("MZ_HuecoChapa", "Forat de façana tapat amb xapa", "modul", "madrid", budget=6000)
def hueco_chapa():
    """Pany de 4 × 3,2 m i 0,4 m de gruix que s'encaixa en una planta (`FL`): forat d'obús amb la vora de totxo, tapat amb xapes, una porta de cotxe i un parabrisa que fa de finestra."""
    w, h, t = 4.0, 3.2, 0.40
    rng = Random(5)
    n = 28
    outer, inner = [], []
    for i in range(n):
        a = tau * i / n
        c, s = cos(a), sin(a)
        k = min(w / 2 / max(1e-6, abs(c)), h / 2 / max(1e-6, abs(s)))
        outer.append((c * k, h / 2 + s * k))
        r = rng.uniform(0.86, 1.10)
        inner.append((c * 1.42 * r, h / 2 + 0.02 + s * 1.12 * r))
    for i, q in enumerate(((w / 2, h), (-w / 2, h), (-w / 2, 0), (w / 2, 0))):      # cantonades exactes
        j = min(range(n), key=lambda m: (outer[m][0] - q[0]) ** 2 + (outer[m][1] - q[1]) ** 2)
        outer[j] = q

    def slab(ring_in, o0, o1, mat, name):
        bm = bmesh.new()
        rings = [[bm.verts.new(place("s", u, o, z)) for u, z in pts] for pts, o in ((outer, o1), (ring_in, o1), (ring_in, o0), (outer, o0))]
        for a, b in zip(rings, rings[1:] + rings[:1]):
            for i in range(n):
                j = (i + 1) % n
                bm.faces.new((a[i], b[i], b[j], a[j]))
        obj = new_object(bm, name, mat)
        L._shade(obj, 20.0)
        return add(obj)
    slab(inner, -t, -0.05, BRICK, "Mur")
    slab([(u * 1.12 + 0.05 * sin(i * 2.7), h / 2 + (z - h / 2) * 1.10 + 0.04 * cos(i * 3.1)) for i, (u, z) in enumerate(inner)], -0.06, 0.0, "MAT_KcLimestoneDark", "Arrebossat")
    # Col·lisió
    solid((w, t, h), (0, t / 2, h / 2))
    # Totxos solts de la vora
    for i in range(0, n, 2):
        u, z = inner[i]
        add(L.box((0.24, 0.12, 0.07), place("s", u * 0.97, -0.10 - rng.uniform(0, 0.15), h / 2 + (z - h / 2) * 0.97), (0, rng.uniform(-0.5, 0.5), rng.uniform(-0.4, 0.4)), mat_name=RUIN, bevel=0.0))
    # Bastiment: dos muntants i dos travessers de biga de tren
    for u in (-1.18, 1.05):
        ibeam(place("s", u, 0.02, 0.04), place("s", u + 0.05, 0.02, h - 0.03), 0.16, 0.12, RUST, 0.02, (0, 1, 0))
    for z in (0.75, 2.45):
        ibeam(place("s", -1.78, 0.03, z), place("s", 1.78, 0.03, z + 0.05), 0.14, 0.10, RUST, 0.018, (0, 1, 0))
    # Xapes de procedències diverses, unes sobre les altres
    corrugated(1.55, 1.75, place("s", -0.78, -0.06, 0.98), TIN, (0, 0.04, 0), 0.13, 0.018)
    scrap(1.75, 1.25, place("s", -0.72, -0.02, 2.32), SHEET, (0, -0.05, 0), 3)
    scrap(1.45, 1.10, place("s", 0.88, -0.035, 0.72), "MAT_KcMetalBlue", (0, 0.06, 0), 4)
    corrugated(0.95, 1.2, place("s", 1.18, -0.055, 2.52), ZTIN, (0, 0.10, 0), 0.13, 0.018)
    # Porta de cotxe: planxa corbada amb finestreta i maneta
    with group(place("s", 0.62, 0.085, 1.52), (0, 0.12, 0)):
        pts = [(-0.56, -0.40), (0.50, -0.40), (0.60, -0.10), (0.58, 0.14), (-0.56, 0.14)]
        add(flat("s", pts, -0.02, 0.05, "MAT_KcMetalRed", "Porta"))
        bars([[place("s", u, 0.02, z) for u, z in ((-0.54, 0.12), (-0.50, 0.50), (0.12, 0.54), (0.56, 0.14))]], 0.05, "MAT_KcMetalRed")
        add(flat("s", [(-0.48, 0.14), (0.48, 0.14), (0.10, 0.50), (-0.46, 0.46)], 0.0, 0.015, "MAT_GlassDirty", "Vidre"))
        f("s", -0.38, 0.06, -0.02, 0.16, 0.03, 0.035, "MAT_KcRailSteel", 0.0)
        f("s", 0.0, 0.055, -0.22, 1.0, 0.015, 0.03, DARK, 0.0)
    # Parabrisa que fa de finestra amb llum de dins
    f("s", -0.75, 0.03, 2.42, 1.05, 0.03, 0.55, WARM, 0.0)
    boxes("s", [(-0.75, 0.06, 2.42 + q * 0.30, 1.22, 0.08, 0.08) for q in (-1, 1)] + [(-0.75 + q * 0.57, 0.06, 2.42, 0.08, 0.08, 0.66) for q in (-1, 1)] + [(-0.75 + q * 0.18, 0.065, 2.42, 0.03, 0.04, 0.56) for q in (-1, 1)], CAST)
    anchor("light", place("s", -0.75, 0.4, 2.4))
    # Senyal de trànsit, taulons, tub de fum i brotxada
    cyl(0.33, 0.02, place("s", -1.22, 0.115, 1.28), "MAT_KcSignRed", (pi / 2, 0, 0), 18)
    cyl(0.25, 0.026, place("s", -1.22, 0.115, 1.28), "MAT_KcSignWhite", (pi / 2, 0, 0), 18)
    for u, z, l, r in ((0.15, 0.28, 3.2, 0.05), (0.1, 2.02, 2.3, -0.07)):
        add(L.box((l, 0.05, 0.20), place("s", u, 0.105, z), (0, r, 0), mat_name=PLANK, bevel=0.0))
    pipe([place("s", 1.32, -0.1, 2.25), place("s", 1.32, 0.38, 2.25), place("s", 1.32, 0.38, 3.12)], 0.085, CAST, 0.10, 9)
    turn([(0, 0.12), (0.16, 0.04), (0.17, 0), (0, 0.04)], CAST, place("s", 1.32, 0.38, 3.12), segs=9)
    anchor("smoke", place("s", 1.32, 0.38, 3.2))
    for u, z in [(-1.5 + 0.38 * i, 0.10 + 0.02 * (i % 3)) for i in range(9)] + [(-1.52, 1.75), (1.52, 1.18), (1.5, 2.05), (0.8, 3.02), (-1.5, 2.85), (0.08, 2.85)]:
        cyl(0.028, 0.03, place("s", u, 0.02, z), RUST, (pi / 2, 0, 0), 6)
    # Esquena: apuntalament de fusta i xapa vista per dins
    f("n", 0, t - 0.10, h / 2, 3.0, 0.03, 2.3, SHEET, 0.0)
    for u in (-1.3, 0, 1.3):
        f("n", u, t - 0.02, h / 2, 0.14, 0.12, h - 0.1, PLANK, 0.0)
    f("n", 0, t + 0.03, 1.2, 3.4, 0.08, 0.16, PLANKG, 0.0)


# --- Vagons -------------------------------------------------------------------------------------

def coach(l, w=2.45, h=2.55, seed=0, lit=0.4, doors=(0.0,), body="MAT_KcMetalCream", band="MAT_KcMetalRed", cut=0.0):
    """Caixa d'un vagó de metro sense rodes, centrada a l'origen i amb el terra a z = 0. `cut` escapça l'extrem +X."""
    rng = Random(seed)
    prof = [(-w / 2 + 0.05, 0.0), (-w / 2, 0.12), (-w / 2, 1.95), (-w / 2 + 0.10, 2.22), (-w / 2 + 0.45, 2.44), (0, h), (w / 2 - 0.45, 2.44), (w / 2 - 0.10, 2.22), (w / 2, 1.95), (w / 2, 0.12), (w / 2 - 0.05, 0.0)]
    x0, x1 = -l / 2, l / 2 - cut

    def ring_(x, k=1.0):
        return [(x, y * k, z if z < 2 else 2 + (z - 2) * k) for y, z in prof]
    L._shade(add(loft([ring_(x0, 0.95), ring_(x0 + 0.10), ring_(x1 - 0.10), ring_(x1, 0.95 if not cut else 1.0)], "Vago", body)), 32.0)
    for face, s in (("s", -1), ("n", 1)):
        spans, at = [], x0 + 0.25
        dd = sorted(doors)
        for d in dd + [None]:
            end = (d - 0.72) if d is not None else x1 - 0.25
            m = max(0, int((end - at) / 1.15))
            for i in range(m):
                spans.append((at + (end - at) * (i + 0.5) / m, (end - at) / m - 0.22))
            at = (d + 0.72) if d is not None else at
        q = lambda x: x if face == "s" else x
        f(face, (x0 + x1) / 2, w / 2 + 0.006, 0.52, x1 - x0 - 0.22, 0.03, 0.62, band, 0.0)
        f(face, (x0 + x1) / 2, w / 2 + 0.012, 0.86, x1 - x0 - 0.22, 0.03, 0.05, GOLD_, 0.0)
        mats = {}
        for x, ww in spans:
            r = rng.random()
            mats.setdefault(WARM if r < lit else ("MAT_GlassDirty" if r < 0.70 else (SHEET if r < 0.86 else PLANKG)), []).append((q(x), w / 2 + 0.008, 1.42, ww, 0.03, 0.72))
        for m, rows in mats.items():
            boxes(face, rows, m)
        boxes(face, [(q(x) + a * ww / 2, w / 2 + 0.02, 1.42, 0.05, 0.05, 0.80) for x, ww in spans for a in (-1, 1)] + [(q(x), w / 2 + 0.02, 1.42 + b * 0.38, ww, 0.05, 0.05) for x, ww in spans for b in (-1, 1)], FRAME)
        for d in dd:
            for a in (-1, 1):
                f(face, d + a * 0.31, w / 2 + 0.014, 1.04, 0.58, 0.04, 1.96, band, 0.0)
                f(face, d + a * 0.31, w / 2 + 0.030, 1.42, 0.36, 0.03, 0.75, "MAT_GlassDirty" if a < 0 else SHEET, 0.0)
            f(face, d, w / 2 + 0.03, 2.05, 1.36, 0.07, 0.07, FRAME, 0.0)
    f("w", 0, -x0 - 0.0, 1.45, 1.5, 0.05, 0.75, "MAT_GlassDirty", 0.0)
    boxes("w", [(a * 0.8, -x0 + 0.02, 1.45, 0.06, 0.05, 0.85) for a in (-1, 0, 1)] + [(0, -x0 + 0.02, 1.45 + b * 0.41, 1.66, 0.05, 0.06) for b in (-1, 1)], FRAME)
    f("w", 0, -x0 + 0.01, 0.55, 2.1, 0.05, 0.60, band, 0.0)
    for a in (-1, 1):
        cyl(0.11, 0.08, (x0 - 0.03, a * 0.85, 0.55), GOLD_, (0, pi / 2, 0), 10)
    boxes("s", [(x0 + (x1 - x0) * t, 0, h + 0.04, 0.55, 0.7, 0.14) for t in (0.22, 0.5, 0.78)], FRAME)
    return x0, x1


@asset("MZ_PlantaVagones", "Planta afegida de vagons", "edifici", "madrid", budget=15000)
def planta_vagones():
    """Dues plantes fetes amb vagons de metro que s'assenten sobre un terrat de 12 × 8 m com a mínim: a baix un vagó sencer i mig de travesser, a dalt un altre amb terrassa. Passera transitable a -Y; 7,4 m d'alt."""
    # Bancada: piles de totxo i bigues de ferro
    for x in (-5.2, -1.8, 1.8, 5.2):
        for y in (-1.6, 1.3):
            f("s", x, -y, 0.20, 0.7, 0.6, 0.40, BRICK if (x + y) % 2 > 1 else CEMENT, 0.0)
        ibeam((x, -2.9, 0.55), (x, 2.9, 0.55), 0.30, 0.20, RUST, 0.03)
    for y in (-1.6, 1.3):
        ibeam((-6.0, y, 0.55), (6.0, y, 0.55), 0.22, 0.18, RUST, 0.025)
    z1 = 0.70
    with group((0, -0.15, z1)):
        coach(11.6, seed=3, lit=0.45, doors=(-2.9, 2.9))
    solid((11.6, 2.45, 2.6), (0, -0.15, z1 + 1.3))
    # Mig vagó de travesser al darrere, tapat amb xapa on el van tallar
    with group((3.2, 2.75, z1), (0, 0, pi)):
        coach(5.2, seed=8, lit=0.2, doors=(0.4,), body="MAT_KcMetalBlue", band="MAT_KcMetalCream", cut=0.0)
    solid((5.2, 2.45, 2.6), (3.2, 2.75, z1 + 1.3))
    ibeam((0.9, 3.4, 0.55), (5.8, 3.4, 0.55), 0.22, 0.18, RUST, 0.025)
    for x in (1.2, 5.4):
        f("s", x, -3.4, 0.22, 0.6, 0.6, 0.46, CEMENT, 0.0)
    # Passera davantera amb barana i escala d'accés (tres graons)
    for x in (-5.2, -1.8, 1.8, 5.2):
        add(bar3((x, -1.5, 0.62), (x, -2.85, 0.62), 0.14, 0.10, RUST, 0.0))
        add(bar3((x, -2.75, 0.55), (x, -2.75, 0.0), 0.12, 0.12, RUST, 0.0))
    plank_deck(-6.0, 4.6, -2.9, -1.42, z1 + 0.05, 6, PLANK, 4)
    tube_rail((-6.0, -2.86), (4.6, -2.86), z1 + 0.05, 1.0, RUST, 1.75)
    tube_rail((-6.0, -2.86), (-6.0, -1.45), z1 + 0.05, 1.0, RUST, 1.4)
    for i in range(4):
        zz = z1 + 0.05 - 0.17 * (i + 1)
        add(L.box((0.32, 1.3, 0.06), (4.78 + 0.30 * i, -2.16, zz), mat_name=PLANKG, bevel=0.0))
        solid((0.32, 1.3, 0.14), (4.78 + 0.30 * i, -2.16, zz - 0.04))
    bars([[(4.6, y, z1 - 0.05), (6.0, y, -0.02)] for y in (-2.78, -1.54)], 0.06, RUST, 0.18)
    anchor("door", (-2.9, -1.40, z1 + 0.05), 0, 1.2, 2.0)
    anchor("door", (2.9, -1.40, z1 + 0.05), 0, 1.2, 2.0)
    # Segon pis: bigues, vagó girat lleugerament i terrassa sobre la coberta de baix
    z2 = z1 + 2.95
    for x in (-4.6, -1.6, 1.4):
        ibeam((x, -1.6, z2 - 0.14), (x, 3.6, z2 - 0.14), 0.24, 0.18, RUST, 0.025)
        for y in (-1.45, 1.15):
            add(bar3((x, y, z1 - 0.1), (x, y, z2 - 0.2), 0.12, 0.12, RUST, 0.0))
    for x in (-4.6, -1.6):
        add(bar3((x, 3.45, 0.0), (x, 3.45, z2 - 0.2), 0.14, 0.14, RUST, 0.0))
        solid((0.2, 0.2, z2), (x, 3.45, z2 / 2))
    bars([[(-4.6, 3.45, 0.3), (-1.6, 3.45, z2 - 0.4)], [(-1.6, 3.45, 0.3), (-4.6, 3.45, z2 - 0.4)]], 0.05, RUST)
    with group((-1.9, 1.55, z2), (0, 0, 0.09)):
        coach(8.4, seed=12, lit=0.5, doors=(1.6,), body="MAT_KcMetalCream", band="MAT_KcMetalRed")
    solid((8.4, 2.5, 2.6), (-1.9, 1.55, z2 + 1.3), degrees(0.09))
    plank_deck(-4.9, 5.4, -1.45, 0.12, z2 + 0.04, 6, PLANKG, 9)
    plank_deck(2.75, 5.4, 0.12, 2.9, z2 + 0.04, 11, PLANK, 2)
    for x in (3.0, 5.2):
        ibeam((x, -1.4, z2 - 0.10), (x, 2.9, z2 - 0.10), 0.18, 0.14, RUST, 0.02)
        add(bar3((x, 2.7, z1 + 2.45), (x, 2.7, z2 - 0.1), 0.14, 0.14, RUST, 0.0))
        add(bar3((x, -0.6, z1 + 2.45), (x, -0.6, z2 - 0.1), 0.14, 0.14, RUST, 0.0))
    tube_rail((-4.9, -1.42), (3.9, -1.42), z2 + 0.04, 1.0, RUST, 1.75)
    tube_rail((5.36, -1.42), (5.36, 2.86), z2 + 0.04, 1.0, RUST, 1.45)
    tube_rail((2.8, 2.86), (5.36, 2.86), z2 + 0.04, 1.0, RUST, 1.3)
    # Escala de mà fins a la terrassa
    bars([[(4.35 + q * 0.22, -1.95, z1 + 0.05), (4.35 + q * 0.22, -1.45, z2 + 1.05)] for q in (-1, 1)] + [[(4.13, -1.95 + 0.5 * k / 13, z1 + 0.05 + 4.0 * k / 13), (4.57, -1.95 + 0.5 * k / 13, z1 + 0.05 + 4.0 * k / 13)] for k in range(1, 13)], 0.05, RUST)
    anchor("npc", (4.2, 1.2, z2 + 0.05), 200)
    # Vida: xemeneies, dipòsit, tendal, bugada, brasa, banderola i la marca
    for x, y, zz, l in ((4.7, 3.35, z1 + 2.40, 1.2), (0.6, 1.9, z2 + 2.45, 1.3)):
        cyl(0.10, l, (x, y, zz + l / 2), CAST, segs=9)
        turn([(0, 0.16), (0.19, 0.03), (0.20, 0), (0, 0.05)], CAST, (x, y, zz + l - 0.05), segs=9)
        anchor("smoke", (x, y, zz + l + 0.2))
    water_tank(-4.2, 1.35, z2 + 2.42, 0.62, 1.0, "MAT_KcMetalBlue", 0.35)
    fire_bowl(4.55, 0.4, z2 + 0.04, 0.32, 0.5, 5, n=6)
    sheet(lambda a, b: (2.55 + 2.9 * a, 2.95 - 2.5 * b, z2 + 2.45 - 0.35 * b - 0.22 * sin(pi * a) * sin(pi * b) + 0.03 * sin(a * 19)), 14, 6, 0.014, "MAT_KcTarpGrey")
    bars([[(5.36, 2.9, z2 + 0.04), (5.40, 2.95, z2 + 2.47)], [(5.36, 0.45, z2 + 0.04), (5.40, 0.45, z2 + 2.12)], [(2.62, 2.9, z2 + 0.04), (2.58, 2.95, z2 + 2.47)]], 0.06, PLANK)
    hang([(-4.6, -1.47, z2 + 1.04), (-3.4, -1.48, z2 + 1.04), (-2.2, -1.47, z2 + 1.04)], 1.7, CAPOTE, folds=4, seed=7, torn=0.3, nv=4)
    for i, m in enumerate(("MAT_KcClothWhite", "MAT_KcClothPurple", "MAT_KcClothWhite")):
        sheet(lambda a, b, i=i: (0.1 + 0.75 * i + 0.55 * a, -1.42 + 0.04 * sin(a * 7) * b, z2 + 1.05 - 0.72 * b), 5, 3, 0.012, m)
    bull_mark("s", 0.0, 1.42, z1 + 1.32, 1.15, RED, 0.01, 0.05)


# --- Pont entre terrats ---------------------------------------------------------------------------

@asset("MZ_PuenteAzoteas", "Pont entre terrats", "infra", "madrid", budget=8000)
def puente_azoteas():
    """Passera transitable de 8 m de llum (en X) feta amb la ploma d'una grua: el forat va de x = -4 a x = +4 i els caps s'assenten 1,2 m a cada terrat (z = 0). El tauler és a z = 0,62, amb graons als dos extrems."""
    x0, x1, zt, wy = -5.2, 5.2, 0.58, 0.72
    # Ploma: dos cordons de baix, un de dalt per banda i gelosia
    n = 13
    chords = [[(x0, s * wy, 0.08), (x1, s * wy, 0.08)] for s in (-1, 1)] + [[(x0, s * wy, zt - 0.08), (x1, s * wy, zt - 0.08)] for s in (-1, 1)]
    bars(chords, 0.10, "MAT_KcMetalYellow")
    web = []
    for s in (-1, 1):
        for i in range(n):
            a, b = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n
            web.append([(a, s * wy, 0.08), (b, s * wy, zt - 0.08)] if i % 2 else [(a, s * wy, zt - 0.08), (b, s * wy, 0.08)])
    for i in range(n + 1):
        x = x0 + (x1 - x0) * i / n
        web += [[(x, -wy, 0.08), (x, wy, 0.08)], [(x, -wy, zt - 0.08), (x, wy, zt - 0.08)]]
        if i < n:
            web.append([(x, -wy if i % 2 else wy, 0.08), (x + (x1 - x0) / n, wy if i % 2 else -wy, 0.08)])
    bars(web, 0.05, "MAT_KcMetalYellow")
    # Tauler: taulons, una porta i una xapa; en falta un tros petit que s'ha de saltar amb la vista
    rng = Random(3)
    x = x0 + 0.02
    while x < x1 - 0.1:
        w_ = rng.choice((0.20, 0.22, 0.25))
        if -1.9 < x < -0.75:
            x = -0.72
            continue
        add(L.box((w_ - 0.02, 1.62 + rng.uniform(-0.12, 0.16), 0.05), (x + w_ / 2, rng.uniform(-0.05, 0.05), zt - 0.016 + rng.uniform(0, 0.010)), (0, 0, rng.uniform(-0.035, 0.035)), mat_name=rng.choice((PLANK, PLANK, PLANKG)), bevel=0.0))
        x += w_ + (0.07 if rng.random() < 0.2 else 0)
    scrap(1.35, 1.6, (-1.30, 0, zt + 0.02), SHEET, (pi / 2, 0, 0), 6, 0.02, 0.06)
    with group((2.2, 0.05, zt + 0.055), (0, 0, 0.12)):
        add(L.box((1.95, 0.82, 0.045), (0, 0, 0), mat_name=JOINERY, bevel=0.0))
        for a in (-0.45, 0.45):
            add(L.box((0.62, 0.52, 0.02), (a, 0, 0.025), mat_name=PLANKG, bevel=0.0))
    solid((x1 - x0, 1.6, 0.5), (0, 0, 0.37))
    # Graons als caps
    for s in (-1, 1):
        for i in range(3):
            zz = 0.46 - 0.16 * i
            add(L.box((0.34, 1.35, zz), (s * (5.2 + 0.17 + 0.32 * i), 0, zz / 2), mat_name=(PLANKG, CEMENT, PLANK)[i], bevel=0.0))
            solid((0.34, 1.35, zz), (s * (5.2 + 0.17 + 0.32 * i), 0, zz / 2))
        for y in (-0.98, 0.98):
            for k, r in enumerate((0.10, 0.27)):
                add(L.box((0.62 - 0.1 * k, 0.40, 0.19), (s * 4.75, y * (1.05 if k else 1.0), r), (0, 0, 0.1 * k * s), mat_name="MAT_KcSandbag", bevel=0.05))
        # Pals dels extrems, amb tensors a terra
        for y in (-0.86, 0.86):
            add(bar3((s * 4.55, y, 0.0), (s * 4.62, y * 1.04, 1.95), 0.10, 0.10, PLANK, 0.0))
            add(bar3((s * 4.62, y * 1.04, 1.90), (s * 5.95, y * 1.15, 0.02), 0.025, 0.025, CAST, 0.0))
            f("s", s * 5.95, -y * 1.15, 0.06, 0.30, 0.30, 0.12, CEMENT, 0.0)
    # Baranes de cable amb tibants i xarxa
    for y in (-1, 1):
        for z, sag in ((1.86, 0.34), (1.22, 0.10)):
            cable((-4.6, y * 0.89, z), (4.6, y * 0.89, z), sag, 0.020, CAST, 14)
        def top(xx, y=y):
            return 1.86 - 0.34 * (1 - (xx / 4.6) ** 2)
        bars([[(xx, y * 0.75, zt - 0.02), (xx, y * 0.89, top(xx) + 0.01)] for xx in [-4.0 + 0.8 * i for i in range(11)]], 0.035, RUST)
        solid((9.2, 0.06, 1.0), (0, y * 0.86, zt + 0.5))
    # Lona, llums de guirnalda i un drap de capot
    sheet(lambda a, b: (-3.9 + 2.9 * a, -0.945 - 0.03 * sin(a * 11), top(-3.9 + 2.9 * a) - (0.95 + 0.1 * sin(a * 9)) * b), 10, 3, 0.012, "MAT_KcTarpGrey")
    hang([(0.9, 0.94, top(0.9)), (1.7, 0.94, top(1.7)), (2.5, 0.94, top(2.5))], 1.9, CAPOTE, out=(0, 1, 0), folds=4, seed=3, torn=0.35, nv=4)
    for i in range(6):
        xx = -3.2 + 1.28 * i
        ball(0.05, (xx, -0.89, top(xx) - 0.07), WARM if i != 3 else DARK, segs=6)
    anchor("light", (0, -0.8, 1.4))


# --- Escala de bastida ------------------------------------------------------------------------------

@asset("MZ_EscaleraAndamio", "Escala de bastida", "infra", "madrid", budget=12000)
def escalera_andamio():
    """Torre d'escala de 4,7 × 2,1 m que puja 6,4 m (dues plantes de `FL`): quatre trams de 10 graons de 16 cm, tots transitables. S'arramba a una façana per +Y; surt a z = 3,2 i 6,4 per l'esquena."""
    run, rise, m = 0.27, 0.16, 10
    half, wy = run * m / 2, 0.92
    X, Y = half + 0.95, 1.0
    H = 6.4
    # Muntants, travessers i diagonals de tub
    xs = (-X, -half - 0.02, half + 0.02, X)
    tubes = [[(x, y, 0.0), (x, y, H + 1.15)] for x in xs for y in (-Y, Y)]
    for k in range(5):
        z = 1.6 * k + 0.0
        if k:
            # Sense tubs a l'alçada del cap: ni a l'entrada, ni a la sortida de z = 3,2, ni damunt dels replans
            tubes += [[(-half if (k, y) in ((1, -Y), (3, Y)) else -X - 0.1, y, z - 0.12), (X + 0.1, y, z - 0.12)] for y in (-Y, Y)]
            tubes += [[(x, -Y - 0.1, z - 0.12), (x, Y + 0.1, z - 0.12)] for x in (-X, X, half + 0.02 if k % 2 else -half - 0.02)]
    tubes += [[(-half, Y, 0.2), (half, Y, 3.0)], [(half, Y, 3.4), (-half, Y, 6.2)], [(-X, -Y, 0.2), (-X, Y, 3.0)], [(X, Y, 3.3), (X, -Y, 6.2)]]
    bars(tubes, 0.055, RUST, caps=True)
    boxes("s", [(x, -y, 0.03, 0.18, 0.18, 0.06) for x in xs for y in (-Y, Y)], CAST)
    boxes("s", [(x, -y, 1.6 * k - 0.12, 0.10, 0.10, 0.12) for x in xs for y in (-Y, Y) for k in range(1, 5)], "MAT_KcRailSteel")
    # Trams: els senars pugen cap a +X per davant; els parells tornen per darrere
    rng = Random(9)
    for k in range(4):
        s = 1 if k % 2 == 0 else -1
        y = -wy / 2 - 0.02 if k % 2 == 0 else wy / 2 + 0.02
        z = 1.6 * k
        for i in range(m):
            x = s * (-half + run * (i + 0.5))
            zz = z + rise * (i + 1)
            if i < m - 1:
                add(L.box((run + 0.03, wy - 0.06, 0.045), (x, y, zz - 0.022), (0, 0, rng.uniform(-0.02, 0.02)), mat_name=PLANK if rng.random() < 0.75 else SHEET, bevel=0.0))
            solid((run, wy, 0.16), (x, y, zz - 0.08))
        for q in (-1, 1):
            bars([[(-s * half, y + q * (wy / 2 - 0.02), z + 0.03), (s * half, y + q * (wy / 2 - 0.02), z + 1.6 - 0.12)]], 0.05, RUST, 0.18)
            bars([[(-s * half, y + q * (wy / 2 + 0.0), z + 1.05), (s * half, y + q * (wy / 2), z + 2.60)]], 0.045, RUST, caps=True)
            bars([[(s * half * t, y + q * (wy / 2 - 0.01), z + 0.8 + 0.8 * t - 0.05), (s * half * t, y + q * (wy / 2 - 0.01), z + 1.83 + 0.78 * t)] for t in (-0.92, 0.0, 0.92)], 0.04, RUST)
        solid((2 * half, 0.06, 1.0), (0, -Y if k % 2 == 0 else Y, z + 1.6))
        # Replà: a tota l'amplada
        zl = z + 1.6
        a, b = sorted((s * (half - run), s * X))
        plank_deck(a, b, -Y + 0.02, Y - 0.02, zl, 7, PLANK if k % 2 else PLANKG, k)
        ring_ = [(s * half, -Y), (s * X, -Y), (s * X, Y), (s * half, Y)]
        for p, q in list(zip(ring_, ring_[1:]))[:2 if k % 2 else 3]:
            bars([[(*p, zl + 1.0), (*q, zl + 1.0)], [(*p, zl + 0.5), (*q, zl + 0.5)]], 0.045, RUST)
        solid((0.08, 2 * Y, 1.0), (s * X, 0, zl + 0.5))
        if k % 2:
            anchor("door", (s * (half + 0.45), Y, zl), 180, 0.85, 2.0)
    # Pedaços: lones, xapa, capot, fanal, corriola amb cubell
    sheet(lambda a, b: (-X + 2.3 * a, -Y - 0.10 - 0.05 * b * sin(a * 8 + b * 3), 6.30 - (2.6 + 0.25 * sin(a * 6)) * b), 10, 6, 0.014, "MAT_KcTarpGrey")
    hang([(0.2, -Y - 0.09, 4.70), (1.1, -Y - 0.09, 4.70), (X, -Y - 0.09, 4.70)], 2.3, CAPOTE, folds=4, seed=4, torn=0.3, nv=5)
    corrugated(1.7, 1.25, (-X - 0.036, 0.0, 3.85), TIN, (0, 0, pi / 2), 0.13, 0.018)
    corrugated(4.9, 2.4, (0, 0, H + 2.28), ZTIN, (pi / 2 - 0.10, 0, 0), 0.16, 0.02)
    bars([[(x, y, H + 1.1), (x, y, H + 2.28 - 0.10 * y)] for x in (-X, X) for y in (-Y, Y)] + [[(-X - 0.1, y, H + 2.23 - 0.10 * y), (X + 0.1, y, H + 2.23 - 0.10 * y)] for y in (-Y, Y)], 0.055, RUST, caps=True)
    bars([[(X, -Y, H + 0.9), (X + 0.95, -Y, H + 1.1)]], 0.06, RUST, caps=True)
    cyl(0.12, 0.05, (X + 0.85, -Y, H + 0.98), CAST, (pi / 2, 0, 0), 12)
    add(bar3((X + 0.85, -Y, H + 0.95), (X + 0.85, -Y, 2.45), 0.018, 0.018, DARK, 0.0))
    turn([(0, 0), (0.14, 0), (0.18, 0.34), (0.16, 0.34), (0.13, 0.03), (0, 0.03)], "MAT_KcMetalBlue", (X + 0.85, -Y, 2.0), segs=10)
    bars([[(X + 0.68, -Y, 2.33), (X + 0.85, -Y, 2.5), (X + 1.02, -Y, 2.33)]], 0.015, CAST)
    for z in (2.52, 5.72):
        add(bar3((X - 0.3, -Y, z + 0.08), (X - 0.3, -Y - 0.35, z + 0.08), 0.03, 0.03, CAST, 0.0))
        ball(0.09, (X - 0.3, -Y - 0.32, z), WARM, segs=8)
        anchor("light", (X - 0.3, -Y - 0.32, z - 0.1))


# --- Xemeneia de forja ---------------------------------------------------------------------------------

@asset("MZ_ChimeneaForja", "Xemeneia de forja sobre edifici", "infra", "madrid", budget=12000)
def chimenea_forja():
    """Forja de terrat de 6 × 5 m: forn de totxo encès, manxa, enclusa i una xemeneia de 11 m apedaçada amb xapa i lligada amb tensors. S'assenta sobre qualsevol terrat (z = 0)."""
    # Llosa de planxa que reparteix el pes
    f("s", 0, 0, 0.05, 5.6, 4.6, 0.10, SHEET, 0.0)
    boxes("s", [(x, 0, 0.115, 0.08, 4.6, 0.03) for x in (-1.9, 0, 1.9)], RUST)
    solid((5.6, 4.6, 0.12), (0, 0, 0.06))
    # Forn: cos de totxo amb boca d'arc i brases
    w, d, h = 2.5, 2.1, 2.2
    cy = 0.75
    with group((0, cy, 0.08)):
        hole = [arc_hole(0, 1.15, 1.1, None, 0.55)]
        add(wall("s", -w / 2, w / 2, 0, h, d / 2 - 0.35, d / 2, SOOTY, hole, None, 0.0))
        arched("s", 0, 1.15, 1.1, d / 2 - 0.345, d / 2 - 0.004, SOOTY)
        archivolt("s", 0, 1.15, 1.1, d / 2, 0.24, 0.08, BRICK, n=9, imposts=False)
        f("s", 0, -0.18, h / 2, w - 0.02, d - 0.36, h - 0.01, SOOTY, 0.0)
        f("s", 0, d / 2 - 0.34, 1.05, 1.08, 0.04, 1.2, DARK, 0.0)
        f("s", 0, d / 2 + 0.10, 0.52, 1.5, 0.75, 0.10, GRANITE, 0.02)
        for i in range(9):
            add(L.sphere(0.10, (-0.42 + 0.105 * i, -d / 2 + 0.16 + 0.08 * (i % 2), 0.62), mat_name="MAT_Ember" if i % 3 else ASH, segments=6, rings=4, scale=(1.1, 1, 0.7)))
        flames(0, -d / 2 + 0.22, 0.62, 0.34, 0.62, 8, 3)
        boxes("s", [(0, 0, z, w + 0.08, d + 0.08, 0.09) for z in (0.38, 1.98)] , CAST)
        for s in (-1, 1):
            boxes("s", [(s * (w / 2 + 0.03), o, h / 2, 0.06, 0.10, h) for o in (-d / 2 + 0.1, d / 2 - 0.1)], CAST)
    solid((w, d, h), (0, cy, h / 2 + 0.08))
    # Campana i xemeneia: piràmide, tub de trams desiguals i barret
    z = h + 0.08
    L._shade(add(loft([[(q * a, cy + q2 * b, zz) for q, q2 in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for a, b, zz in ((w / 2, d / 2, z - 0.02), (w / 2, d / 2, z + 0.15), (0.62, 0.62, z + 1.35), (0.60, 0.60, z + 1.55))], "Campana", MELT)), 20.0)
    boxes("s", [(0, -cy, z + 0.08, w + 0.12, d + 0.12, 0.12)], CAST)
    zz, x, y = z + 1.45, 0.0, cy
    rng = Random(4)
    parts = ((0.56, 2.1, MELT), (0.50, 1.7, SHEET), (0.47, 1.9, "MAT_KcMetalGrey"), (0.42, 1.5, MELT))
    for i, (r, l, m) in enumerate(parts):
        a = rng.uniform(-0.03, 0.03)
        turn([(r * 1.02, 0), (r, l + 0.12)], m, (x, y, zz), (0, a, 0), 14)
        turn([(r + 0.05, -0.05), (r + 0.10, -0.05), (r + 0.10, 0.08), (r + 0.05, 0.08)], CAST, (x, y, zz), (0, a, 0), 14)
        for k in range(10):
            t = tau * k / 10
            cyl(0.025, 0.05, (x + (r + 0.10) * cos(t), y + (r + 0.10) * sin(t), zz + 0.015), CAST, (0, pi / 2, t), 5)
        x += sin(a) * l
        zz += l
    turn([(0.40, 0.0), (0.56, 0.10), (0.58, 0.22), (0.44, 0.22), (0.40, 0.06)], CAST, (x, y, zz + 0.05), segs=14)
    for k in range(4):
        t = tau * k / 4 + 0.4
        add(bar3((x + 0.48 * cos(t), y + 0.48 * sin(t), zz + 0.15), (x + 0.42 * cos(t), y + 0.42 * sin(t), zz + 0.86), 0.05, 0.05, CAST, 0.0))
    turn([(0, 0.42), (0.35, 0.22), (0.78, 0.0), (0.76, -0.03), (0.33, 0.17), (0, 0.36)], SHEET, (x, y, zz + 0.66), (0.05, 0.04, 0), 14)
    flames(x, y, zz + 0.10, 0.22, 0.45, 4, 9, light=False)
    anchor("smoke", (x, y, zz + 1.1))
    solid((1.1, 1.1, zz - z), (0, cy, (zz + z) / 2))
    # Pedaços de xapa reblada i tensors
    for a, zc, m in ((-1.9, z + 2.4, TIN), (-0.9, z + 4.2, "MAT_KcMetalRed"), (-2.3, z + 6.2, TIN)):
        r = 0.56 if zc < z + 3 else (0.50 if zc < z + 5 else 0.47)
        sheet(lambda u, v, a=a, zc=zc, r=r: ((r + 0.012) * cos(a + (u - 0.5) * 1.3), cy + (r + 0.012) * sin(a + (u - 0.5) * 1.3), zc + (v - 0.5) * 0.9 + 0.05 * (u - 0.5)), 6, 1, 0.02, m)
    zr = z + 5.4
    for px, py in ((-2.65, -2.15), (2.65, -2.15), (2.65, 2.15), (-2.65, 2.15)):
        cable((0.42 * (1 if px > 0 else -1), cy + 0.3 * (1 if py > 0 else -1), zr), (px, py, 0.18), 0.12, 0.018, CAST, 6)
        f("s", px, -py, 0.16, 0.26, 0.26, 0.16, CAST, 0.0)
    turn([(0.50, 0), (0.62, 0), (0.62, 0.12), (0.50, 0.12)], CAST, (0, cy, zr - 0.06), segs=12)
    # Escala de mà, manxa, enclusa, bidó d'aigua, carbó i eines
    bars([[(w / 2 + 0.14, cy + q * 0.2, 0.1), (w / 2 + 0.12, cy + q * 0.2, z + 0.4)] for q in (-1, 1)] + [[(w / 2 + 0.13, cy - 0.2, 0.4 + 0.3 * k), (w / 2 + 0.13, cy + 0.2, 0.4 + 0.3 * k)] for k in range(8)], 0.045, RUST)
    with group((-1.95, 0.3, 0.95), (0, 0, 0.15)):
        for s in (-1, 1):
            add(loft([[(px, py, zz_ + s * (0.10 + 0.16 * t)) for px, py, t in ((0.70, -0.06, 0), (0.1, -0.36, 1), (-0.55, -0.30, 1), (-0.55, 0.30, 1), (0.1, 0.36, 1), (0.70, 0.06, 0))] for zz_ in (0.0, 0.05)], "Manxa", PLANK))
        add(loft([[(px * 0.96, py * 0.94, s * (0.09 + 0.15 * t)) for px, py, t in ((0.70, -0.06, 0), (0.1, -0.36, 1), (-0.55, -0.30, 1), (-0.55, 0.30, 1), (0.1, 0.36, 1), (0.70, 0.06, 0))] for s in (-1, 1)], "Fol", "MAT_Leather"))
        pipe([(0.62, 0, 0.02), (0.85, 0, 0.0), (1.0, 0.12, -0.06)], 0.05, CAST, 0.05, 7)
        add(bar3((-0.50, 0, 0.27), (-0.95, 0, 0.48), 0.05, 0.05, PLANK, 0.0))
    boxes("s", [(-1.95 + a * 0.35, -0.3 + b * 0.25, 0.42, 0.08, 0.08, 0.70) for a in (-1, 1) for b in (-1, 1)], PLANK)
    solid((1.2, 0.8, 1.2), (-1.95, 0.3, 0.6))
    turn([(0, 0), (0.30, 0), (0.27, 0.55), (0, 0.55)], PLANKG, (0.35, -1.45, 0.08), segs=9)
    add(loft([[(0.35 + a * sx, -1.45 + b * sy, zz_) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for sx, sy, zz_ in ((0.17, 0.12, 0.62), (0.10, 0.08, 0.72), (0.10, 0.08, 0.80), (0.25, 0.10, 0.86), (0.25, 0.10, 0.96))], "Enclusa", CAST))
    add(loft([[(0.60, -1.45 + b * 0.09, 0.91 + c * 0.05) for b, c in ((-1, -1), (1, -1), (1, 1), (-1, 1))], [(0.86, -1.45 + b * 0.015, 0.94 + c * 0.012) for b, c in ((-1, -1), (1, -1), (1, 1), (-1, 1))]], "Banya", CAST))
    add(bar3((0.10, -1.50, 0.985), (0.48, -1.38, 0.985), 0.05, 0.03, "MAT_Ember", 0.0))
    solid((0.6, 0.6, 0.95), (0.35, -1.45, 0.5))
    turn([(0, 0), (0.29, 0), (0.30, 0.86), (0.27, 0.86), (0.26, 0.74), (0, 0.74)], "MAT_KcMetalBlue", (1.75, -1.1, 0.08), segs=12)
    solid((0.6, 0.6, 0.9), (1.75, -1.1, 0.5))
    add(mound(0.75, 0.42, DARK, 5)).location = (2.05, 0.1, 0.10)
    bars([[(1.55 + 0.12 * k, 0.0 - 0.95 + 0.02, 0.10), (1.50 + 0.14 * k, -0.90, 1.35 + 0.1 * (k % 2))] for k in range(4)], 0.03, "MAT_KcRailSteel", 0.05, caps=True)
    # Cobert de xapa amb bull i trossos de blindatge que s'hi fan
    bars([[(sx * 2.5, -2.05, 0.1), (sx * 2.5, -2.05, 2.55)] for sx in (-1, 1)], 0.09, RUST)
    bars([[(-2.6, -2.05, 2.55), (2.6, -2.05, 2.55)], [(-1.25, -0.30, 2.25), (-2.5, -2.05, 2.55)], [(1.25, -0.30, 2.25), (2.5, -2.05, 2.55)]], 0.08, RUST, caps=True)
    corrugated(5.4, 2.05, (0, -1.25, 2.52), TIN, (pi / 2 - 0.13, 0, 0), 0.18, 0.022)
    scrap(0.8, 0.9, (-2.3, -1.98, 0.55), "MAT_KcMetalRed", (0.18, 0, 0.1), 5)
    chain((-1.0, -2.05, 2.5), (-1.0, -2.05, 1.7), 0.0, 0.12, CAST)
    anchor("npc", (0.35, -0.75, 0.12))
    anchor("light", (0, -0.6, 1.3))
