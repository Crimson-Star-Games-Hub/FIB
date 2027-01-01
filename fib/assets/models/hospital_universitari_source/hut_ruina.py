"""Hospital Universitari de Terrassa: trams esfondrats, marquesina caiguda i runa del peu."""
from hut_parts import *  # noqa: F401,F403
from hut_parts import P  # noqa: F401

SEAMLESS += ["HUT_TramEsfondrat"]


def low_part(face, u0, u1, o, heights, seed, worn, teeth=1.3):
    """Façana que arriba fins a `heights` [(u0, u1, alçada a u0, alçada a u1)], amb les finestres que hi queden."""
    holes = windows(u0, u1, range(N)) + low_windows(u0, u1)
    kept = []
    ragged_wall(face, heights, o - DEEP, o, RENDER, holes, seed, teeth)
    for a, b, h0, h1 in heights:
        kept += [h for h in holes if a <= h[0] <= b and h[1] + h[3] / 2 < min(h0, h1) - teeth - 0.3]
    glazing(face, kept, o, seed, worn)
    sills(face, kept, o, CREAM, 0.07, 0.05, 0.07)
    for h in kept:
        f(face, h[0], o - DEEP + 0.02, h[1], h[2] + 0.1, 0.03, h[3] + 0.1, GLASS, 0.0)
    f(face, (u0 + u1) / 2, o + 0.015, 0.35, u1 - u0, 0.11, 0.70, COND, 0.0)
    unworn(P[-1], face)
    for a, b, h0, h1 in heights:
        ks = [k for k in range(N) if PB + FL * k < min(h0, h1) - 0.3]
        plain(face, [((a + b) / 2, o + 0.012, PB + FL * k + 0.02, b - a, 0.05, 0.07) for k in ks], CREAM)
        solid((b - a, DEEP, min(h0, h1)), place(face, (a + b) / 2, o - DEEP / 2, min(h0, h1) / 2))
    return kept


def innards(u0, u1, edges, k0, seed, cols):
    """Plantes obertes: `edges[k]` dona fins on ha quedat el forjat. A sota de `k0` hi ha un tancament fosc."""
    rng = Random(seed)
    for k in range(k0, N + 1):
        edge = edges.get(k)
        if edge is None:
            continue
        z = PB + FL * k
        torn_slab(u0 + 0.05, u1 - 0.05, edge, z, seed + k)
        for x in (rng.uniform(u0 + 1.2, (u0 + u1) / 2 - 0.4), rng.uniform((u0 + u1) / 2 + 0.4, u1 - 1.2)):
            y = edge(x) + 1.5
            if k < N and y < DEPTH - 3.5 and rng.random() < 0.75:
                room_bits(rng, x, y, z)
    for x, y in cols:
        top = max([k for k in range(k0, N + 1) if edges.get(k) and edges[k](x) < y - 0.3], default=k0)
        column(x, y, PB + FL * k0, PB + FL * top + (1.1 if top < N else 0.0), top < N, int(x * 10 + y))
    for k in range(k0, N):            # envans i paret del passadís
        e, e2 = edges.get(k), edges.get(k + 1)
        if e is None or e2 is None:
            continue
        z = PB + FL * k
        for x in ((u0 + u1) / 2 + rng.uniform(-0.5, 0.5),):
            y0 = max(e(x), e2(x)) + 0.6
            if y0 < 8.4:
                top = FL - 0.27
                add(flat("e", [(y0, z + 0.02), (y0 - 0.25, z + 0.9), (y0 + 0.35, z + 1.5), (y0 + 0.2, z + 2.3), (y0 + 0.6, z + top), (8.9, z + top), (8.9, z + 0.02)], x - 0.06, x + 0.06, TILE if k % 3 == 1 else INNER))
        if max(e(u0 + 1), e(u1 - 1), e2(u0 + 1), e2(u1 - 1)) < 8.0:
            wallp = wall("s", u0 + 0.06, u1 - 0.06, z + 0.02, z + FL - 0.27, -9.05, -8.93, INNER, [(u0 + 2.1, z + 1.07, 1.1, 2.1), (u1 - 1.9, z + 1.07, 1.1, 2.1)], None, 0.0)
            add(wallp)
            f("s", (u0 + u1) / 2, -9.6, z + FL / 2 - 0.1, u1 - u0 - 0.1, 0.04, FL - 0.2, DARK, 0.0)


@asset("HUT_TramEsfondrat", "Hospital de Terrassa · tram amb les plantes de dalt caigudes", "modul", "terrassa", budget=26000)
def tram_esfondrat():
    """Tram de 8 m que encaixa amb els altres: la façana s'ha endut les quatre plantes de dalt i deixa veure forjats, pilars, envans i habitacions. El darrere aguanta més amunt. La runa és a part: HUT_Runa al peu."""
    k0 = 3
    low_part("s", -4, 4, 0, [(-4, 0, 24.6, 19.4), (0, 4, 18.4, 21.6)], 31, 0.45)
    low_part("n", -4, 4, DEPTH, [(-4, 0, 30.4, 27.0), (0, 4, 26.2, 29.0)], 37, 0.4, 1.0)
    edges = {3: lambda x: 0.6, 4: lambda x: 0.9 + 0.35 * (x + 4) if x < 0 else 2.6 - 0.2 * x, 5: lambda x: 1.6 + 0.55 * (x + 4) * (1 if x < 1 else 0.8),
             6: lambda x: 3.4 + 0.45 * (x + 4), 7: lambda x: 5.2 + 0.42 * (x + 4), 8: lambda x: 8.4 + 0.36 * (x + 4)}
    innards(-4, 4, edges, k0, 5, [(x, y) for x in (-3.3, 0.2, 3.3) for y in (4.2, 8.6, 12.6)])
    f("s", 0, -0.45, (PB + FL * k0) / 2, 7.9, 0.04, PB + FL * k0, DARK, 0.0)
    f("s", 0, -DEPTH + 0.45, (PB + FL * k0) / 2, 7.9, 0.04, PB + FL * k0, DARK, 0.0)
    # Trossos que encara pengen dels ferros
    hanging_slab(1.8, edges[5](1.8) - 0.1, PB + FL * 5 - 0.1, 3.0, 2.4, -24, 6)
    hanging_slab(-1.9, edges[7](-1.9) - 0.1, PB + FL * 7 - 0.1, 2.7, 2.7, -12, -8, COND, None)
    hanging_slab(-2.6, 0.05, 23.0, 1.9, 1.7, -170, 4)
    for x, y, z, l in ((-0.6, 4.9, PB + FL * 7 - 0.2, 3.4), (2.6, 6.9, PB + FL * 7 - 0.2, 5.1), (3.4, 3.8, PB + FL * 5 - 0.2, 2.4), (-3.1, 8.2, PB + FL * 8 - 0.2, 4.0)):
        cable((x, y, z), (x + 0.3, y - 0.6, z - l), 0.15, 0.016, DARK, 5)
    solid((7.9, DEPTH - 0.6, PB + FL * k0), (0, DEPTH / 2, (PB + FL * k0) / 2))
    solid((7.9, 5.0, 11.0), (0, 11.0, PB + FL * k0 + 5.5))


@asset("HUT_TesteraEsfondrada", "Hospital de Terrassa · cap del bloc esfondrat", "modul", "terrassa", budget=22000)
def testera_esfondrada():
    """El cap de 4 m (costat -X) amb la cantonada de davant arrencada de dalt a la segona planta, en graons, i els forjats a l'aire. Girada 180° serveix per a l'altre extrem."""
    k0 = 2
    def side_top(y):      # alçada del mur lateral, de davant a darrere
        return 11.6 + (y - 0.3) * 1.32
    holes = [(0.25, PB + FL * k + 1.62, 2.5, 2.35) for k in range(N)]
    for face, o, h0, h1, seed in (("s", 0, 11.4, 16.6, 3), ("n", DEPTH, 29.0, 30.6, 4)):
        mine = [h for h in holes if h[1] + 1.2 < min(h0, h1) - 1.2]
        ragged_wall(face, [(-2, 2, h0, h1)], o - DEEP, o, RENDER, mine, seed, 1.0)
        if mine:
            f(face, 0.25, o - 1.32, (PB + mine[-1][1] + 1.2) / 2, 2.7, 0.05, mine[-1][1] + 1.2 - PB, DARK, 0.0)
        boxes(face, [(0.25, o - 0.13, z - 0.72, 2.5, 0.12, 0.90) for _, z, _, _ in mine if int(z) % 2], RENDER)
        f(face, 0, o + 0.015, 0.35, 4.0, 0.11, 0.70, COND, 0.0)
        unworn(P[-1], face)
        plain(face, [(0, o + 0.012, PB + FL * k + 0.02, 4.0, 0.05, 0.07) for k in range(N) if PB + FL * k < min(h0, h1) - 0.3], CREAM)
        solid((4.0, DEEP, min(h0, h1)), (0, abs(o - 0.15), min(h0, h1) / 2))
    side = [(y, PB + FL * k + 1.78, 0.9, 1.30) for k in range(N) for y in (4.6, 9.4)]
    cuts = [0.31, 3.2, 6.6, 10.2, DEPTH - 0.31]
    for i, (a, b) in enumerate(zip(cuts, cuts[1:])):
        h0, h1 = side_top(a), side_top(b)
        mine = [h for h in side if a < h[0] < b and h[1] + 0.75 < h0 - 1.3]
        ragged_wall("w", [(a, b, h0, h1)], 2.0 - DEEP, 2.0, RENDER, mine, 60 + i, 1.1)
        glazing("w", mine, 2.0, 12 + i, 0.45)
        sills("w", mine, 2.0, CREAM, 0.07, 0.05, 0.07)
        for h in mine:
            f("w", h[0], 2.0 - DEEP + 0.02, h[1], h[2] + 0.1, 0.03, h[3] + 0.1, GLASS, 0.0)
    f("w", DEPTH / 2, 2.015, 0.35, DEPTH + 0.13, 0.11, 0.70, COND, 0.0)
    edges = {k: (lambda x, k=k: (0.6 if k < 3 else 1.3 + 1.75 * (k - 3)) + 0.28 * (2 - x) * (k > 2)) for k in range(k0, N + 1)}
    innards(-2 + 0.25, 2, edges, k0, 9, [(-1.2, 4.4), (1.3, 4.4), (-1.2, 8.8), (1.3, 8.8), (1.3, 12.6)])
    f("s", 0.1, -0.45, (PB + FL * k0) / 2, 3.7, 0.04, PB + FL * k0, DARK, 0.0)
    f("w", DEPTH / 2, 1.58, (PB + FL * k0) / 2, 13.0, 0.04, PB + FL * k0, DARK, 0.0)
    hanging_slab(0.2, edges[5](0.2) - 0.1, PB + FL * 5 - 0.1, 2.4, 2.2, -18, 5)
    hanging_slab(0.4, edges[7](0.4) - 0.1, PB + FL * 7 - 0.1, 2.2, 1.9, -30, -10, COND, None)
    for x, y, z, l in ((1.0, 5.3, PB + FL * 6 - 0.2, 3.0), (-0.8, 9.0, PB + FL * 8 - 0.2, 4.6)):
        cable((x, y, z), (x - 0.3, y - 0.7, z - l), 0.15, 0.016, DARK, 5)
    solid((3.9, DEPTH - 0.6, PB + FL * k0), (0, DEPTH / 2, (PB + FL * k0) / 2))


@asset("HUT_Runa", "Hospital de Terrassa · runa del peu d'un esfondrament", "ruina", "terrassa", budget=12000)
def runa():
    """Munt de 9 × 6 m amb trossos de façana salmó, forjats i ferros; va al peu d'un tram esfondrat, arrambat a y = 0 i cap a -Y."""
    rubble(-1.2, -2.3, 2.9, 1.5, 3, 42)
    rubble(2.6, -1.9, 2.1, 0.9, 8, 22)
    rng = Random(5)
    with group((0.6, -3.0, 1.0), (radians(-64), radians(8), 0.5)):      # pany de façana sencer, amb els forats de finestra
        hole = [(0, 0.1, 1.5, 1.2)]
        add(wall("s", -1.7, 1.7, -1.3, 1.3, -0.14, 0.14, RENDER, hole, None, 0.0))
        boxes("s", [(0, 0, -0.5, 1.5, 0.08, 0.07), (-0.4, 0, 0.1, 0.07, 0.07, 1.2)], SHELL)
    with group((-3.3, -2.0, 0.75), (radians(28), radians(-14), 0.9)):
        box((2.6, 1.9, 0.26), (0, 0, 0), COND, 0.0)
    box((1.9, 0.85, 0.10), (3.6, -3.4, 0.42), SHELL, 0.01, (0.12, 0.2, 0.6))
    for i in range(14):                       # trossos escampats
        s = rng.uniform(0.12, 0.34)
        add(chunk(rng, (s, s * 0.8, s * 0.6), (RENDER, COND, BLOCK)[i % 3], (rng.uniform(-4.3, 4.3), -rng.uniform(3.6, 5.8), s * 0.25), rough=0.05))


@asset("HUT_MarquesinaTrencada", "Hospital de Terrassa · marquesina caiguda", "modul", "terrassa", budget=12000)
def marquesina_trencada():
    """Com HUT_Marquesina (14 × 5 m), amb la meitat de +X partida: la llosa ha caigut sobre els pilars i toca a terra. Deixa pas lliure pel costat de -X."""
    from hut_edifici import post
    pts = [(-7, 0), (-7, -3.9), (-6.68, -4.68), (-5.9, -5), (0.3, -5), (0.9, -3.6), (0.4, -2.4), (1.1, -1.2), (0.7, 0)]
    prism(pts, 3.45, 4.10, CREAM)
    prism([(x + (0.3 if x < -4 else -0.35), y + (0.3 if y < -3 else -0.15)) for x, y in pts], 3.38, 3.47, COND)
    solid((7.4, 5.0, 0.68), (-3.3, -2.5, 3.79))
    for x in (-5.8, -1.9):
        post(x, -4.2)
        post(x, -0.9)
    rng = Random(3)
    rebar_row(rng, [(0.7, -y * 0.5, 3.75) for y in range(1, 10)], (1, 0), drop=0.9)
    # L'altra meitat: recolzada en un pilar sencer i a terra per l'extrem de fora
    with group((1.1, -2.5, 3.55), (0, radians(31), radians(-2))):
        prism([(0, 2.45), (0.3, 0.9), (-0.2, -0.6), (0.25, -2.45), (4.9, -2.45), (5.75, -2.1), (6.05, -1.3), (6.05, 2.45)], -0.32, 0.32, CREAM)
        prism([(0.3, 2.2), (0.5, 0.9), (0.2, -0.6), (0.5, -2.2), (4.8, -2.2), (5.8, -1.2), (5.8, 2.2)], -0.36, -0.30, COND)
    for y in (-4.2, -0.9):
        box((0.5, 0.5, 1.7), (2.3, y, 0.85), SHELL, 0.02)
        box((0.56, 0.56, 1.25), (2.3, y, 0.625), COND, 0.015)
        add(chunk(rng, (0.55, 0.55, 0.4), COND, (2.3, y, 1.72), rough=0.07))
    debris(4.9, -2.6, 1.9, 0.55, 12, 16, (CREAM, COND, COND), collide=False)
    solid((3.2, 5.0, 2.4), (2.6, -2.5, 1.2))
    solid((2.8, 5.0, 1.0), (5.4, -2.5, 0.5))
