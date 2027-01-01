"""Elements d'arquitectura que es repeteixen al Kit Ciudad.

Totes les funcions modelen sobre `P`. Les façanes van amb els noms de
`pilot_facade`: 's' = davant (-Y), 'n', 'e', 'w'; `u` al llarg de la paret, `o` cap
enfora des de l'origen i `z` alçada.
"""
from kit_lib import *  # noqa: F401,F403
from kit_lib import L, P

WALL, JOINERY, PAINT, CLOTH = "MAT_KcWall", "MAT_KcJoinery", "MAT_KcPaint", "MAT_KcCloth"
STONE, STONE_DARK = "MAT_KcLimestone", "MAT_KcLimestoneDark"
CONCRETE, TRIM = "MAT_KcConcretePale", "MAT_TrimConcrete"
IRON, ZINC, STEEL, RUST, DARK = "MAT_Iron", "MAT_DownpipeZinc", "MAT_Steel", "MAT_Rust", "MAT_Charcoal"
GLASS, ROOF, TIMBER, ASPHALT = "MAT_GlassWindow", "MAT_RoofTile", "MAT_PoleWood", "MAT_AsphaltRoof"


def f(face, u, o, z, su, so, sz, mat, r=0.012):
    """`fbox` que ja s'afegeix a la peça."""
    return add(fbox(face, u, o, z, su, so, sz, mat, r))


def wall_solids(face, u0, u1, z0, h, o, t, holes, door=0.6):
    """Col·lisió d'una paret sola, amb el pas lliure als forats que arriben a terra (els altres són finestres)."""
    def block(a, b, lo, hi):
        if b - a > 0.02 and hi - lo > 0.02:
            u, d, z = (a + b) / 2, o - t / 2, (lo + hi) / 2
            at = {"s": (u, -d, z), "n": (u, d, z), "e": (d, u, z), "w": (-d, u, z)}[face]
            solid((b - a, t, hi - lo) if face in "sn" else (t, b - a, hi - lo), at)
    at = u0
    for u, z, w, tall in sorted(k for k in holes if k[1] - k[3] / 2 < z0 + door):
        block(at, u - w / 2, z0, h)
        block(u - w / 2, u + w / 2, z + tall / 2, h)
        at = u + w / 2
    block(at, u1, z0, h)


def body(x0, x1, y0, y1, h, holes=None, tops=None, t=0.42, faces="snew", z0=0.0, mat=WALL, bevel=0.03, collide=True):
    """Quatre parets amb gruix. `holes`: {cara: [(u, z, ample, alt)]}; `tops`: {cara: (funció, trencalls)}.

    `collide`: True omple tot el volum (un edifici on no s'entra); "parets" només els murs, amb les portes obertes.
    """
    holes, tops = holes or {}, tops or {}
    for face in faces:
        u0, u1 = (x0, x1) if face in "sn" else (y0 + 0.025, y1 - 0.025)
        o = {"s": -y0, "n": y1, "e": x1, "w": -x0}[face]
        top, marks = tops.get(face, (None, ()))
        add(wall(face, u0, u1, z0, h, o - t, o, mat, holes.get(face, ()), top, bevel, marks))
    if collide == "parets":
        for face in faces:
            wall_solids(face, *((x0, x1) if face in "sn" else (y0, y1)), z0, h, {"s": -y0, "n": y1, "e": x1, "w": -x0}[face], t, holes.get(face, ()))
    elif collide:
        solid((x1 - x0, y1 - y0, h - z0), ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + h) / 2))


def opening(face, hole, o, kind="", closed=0.0, cols=2, rows=2, keep=(True, True), glass=GLASS, frame=JOINERY,
            sill=STONE, surround=None, depth=0.24, shutter=None):
    """Finestra completa. `kind`: '', 'reixa', 'porticons' o 'tapiada'; `surround`: material del marc de pedra."""
    u, z, w, h = hole
    if kind == "tapiada":
        f(face, u, o - depth, z, w - 0.01, 0.10, h - 0.01, "MAT_RuinBrick", 0.0)
    else:
        window(P, face, u, z, w, h, o - depth, glass, frame, cols, rows, sill, closed)
    if surround:
        for s in (-1, 1):
            f(face, u + s * (w / 2 + 0.094), o, z, 0.17, 0.10, h + 0.01, surround, 0.012)
        f(face, u, o + 0.012, z + h / 2 + 0.114, w + 0.46, 0.15, 0.22, surround, 0.015)
    if kind == "reixa":
        grille(P, face, u, o + 0.07, z, w + 0.06, h + 0.10)
    elif kind == "porticons":
        shutters(P, face, u, o + (0.05 if surround else 0.0), z, w, h, shutter or frame, *keep)


def balcony(face, u, o, z, w, out=0.75, slab=STONE, rail=IRON, gap=0.125, height=0.98, solid_=True):
    """Balcó: llosa motllurada, mènsules i barana de barrots. `z` és el terra."""
    f(face, u, o + out / 2 - 0.03, z - 0.055, w, out + 0.06, 0.11, slab, 0.02)
    f(face, u, o + out / 2 - 0.08, z - 0.14, w - 0.16, out - 0.08, 0.08, slab, 0.02)
    for s in (-1, 1):
        x = u + s * (w / 2 - 0.25)
        add(loft([[place(face, x + d, a, b) for a, b in ((o - 0.02, z - 0.58), (o + 0.12, z - 0.52), (o + out * 0.72, z - 0.16), (o - 0.02, z - 0.16))]
                  for d in (-0.06, 0.06)], "Mensula", slab))
    edge = o + out - 0.06
    a, b = u - w / 2 + 0.05, u + w / 2 - 0.05
    for p0, p1 in (((a, edge), (b, edge)), ((a, edge), (a, o + 0.02)), ((b, edge), (b, o + 0.02))):
        railing(P, place(face, *p0, 0)[:2], place(face, *p1, 0)[:2], z, rail, height, gap, 3.0)
    if solid_:
        c = place(face, u, o + out / 2, z + 0.4)
        solid((w, out, 1.2) if face in "sn" else (out, w, 1.2), c)


def moulding(face, u0, u1, o, z, profile, mat=STONE, miter=False):
    """Motllura correguda. `profile`: [(enfora, amunt)] de baix a dalt, des del pla de paret.

    Amb `miter` els caps es tallen a biaix, per tombar una cantonada."""
    ring_ = [(-0.05, profile[0][1])] + list(profile) + [(-0.05, profile[-1][1])]
    k = 1.0 if miter else 0.0
    obj = loft([[place(face, u + s * a * k, o + a, z + b) for a, b in ring_] for u, s in ((u0, -1), (u1, 1))], "Motllura", mat)
    L._shade(obj, 30.0)
    return add(obj)


CORNICE = ((0.05, 0.0), (0.07, 0.06), (0.16, 0.10), (0.20, 0.18), (0.32, 0.22), (0.34, 0.30), (0.30, 0.33))
STRING = ((0.05, 0.0), (0.09, 0.04), (0.09, 0.12), (0.04, 0.16))


def cornice(x0, x1, y0, y1, z, faces="snew", profile=CORNICE, mat=STONE):
    """Cornisa que tomba les cantonades del volum."""
    for face in faces:
        u0, u1 = (x0, x1) if face in "sn" else (y0, y1)
        moulding(face, u0, u1, {"s": -y0, "n": y1, "e": x1, "w": -x0}[face], z, profile, mat, len(faces) > 1)


def quoins(face, u, o, z0, z1, side, mat=STONE, h=0.38, w=0.52, narrow=0.34):
    """Carreus de cantonada alternats. `side`: +1 si la paret segueix cap a u creixent."""
    n = max(2, round((z1 - z0) / h))
    step = (z1 - z0) / n
    for i in range(n):
        ww = w if i % 2 == 0 else narrow
        f(face, u + side * ww / 2, o + 0.01, z0 + step * (i + 0.5), ww, 0.09, step - 0.025, mat, 0.014)


def flat_roof(x0, x1, y0, y1, z, parapet=0.85, t=0.24, mat=WALL, cap=STONE, floor=ASPHALT, faces="snew"):
    """Terrat amb ampit i cavallet. `z` és el nivell del terrat."""
    add(L.box((x1 - x0 - 0.1, y1 - y0 - 0.1, 0.18), ((x0 + x1) / 2, (y0 + y1) / 2, z - 0.09), mat_name=floor, bevel=0.0))
    for face in faces:
        o = {"s": -y0, "n": y1, "e": x1, "w": -x0}[face]
        a, b = (x0, x1) if face in "sn" else (y0 + t, y1 - t)
        f(face, (a + b) / 2, o - t / 2, z + parapet / 2 - 0.05, b - a, t, parapet + 0.1, mat, 0.015)
        f(face, (a + b) / 2, o - t / 2, z + parapet + 0.035, b - a + (0.12 if face in "sn" else -0.12), t + 0.12, 0.08, cap, 0.015)


def leaf(face, u, o, z0, w, h, mat=JOINERY, style="plafons", knob=IRON):
    """Fulla de porta tancada (decorativa) dins d'un forat; `o` és el pla de la fulla."""
    f(face, u, o, z0 + h / 2, w, 0.05, h, mat, 0.006)
    if style == "plafons":
        n = 2 if w > 1.1 else 1
        for i in range(n):
            x = u + (i - (n - 1) / 2) * w / n
            for a, b in ((0.06, 0.40), (0.45, 0.94)):
                f(face, x, o + 0.03, z0 + h * (a + b) / 2, w / n - 0.20, 0.03, h * (b - a) - 0.10, mat, 0.012)
        if n == 2:
            f(face, u, o + 0.035, z0 + h / 2, 0.05, 0.04, h - 0.02, mat, 0.006)
    elif style == "taulons":
        n = max(3, round(w / 0.16))
        for i in range(n):
            f(face, u - w / 2 + w * (i + 0.5) / n, o + 0.028, z0 + h / 2, w / n - 0.012, 0.022, h - 0.01, mat, 0.005)
        for t in (0.18, 0.80):
            f(face, u, o + 0.045, z0 + h * t, w - 0.04, 0.012, 0.06, knob, 0.0)
    elif style == "xapa":
        for t in (0.03, 0.5, 0.97):
            f(face, u, o + 0.03, z0 + h * t, w - 0.02, 0.03, 0.06, mat, 0.004)
    f(face, u + w * 0.36, o + 0.07, z0 + 1.02, 0.03, 0.07, 0.14, knob, 0.004)


def doorway(face, u, o, w=1.1, h=2.3, z0=0.0, depth=0.30, mat=JOINERY, style="plafons", surround=STONE, door=True):
    """Porta tancada dins del forat (deixa el forat fet a `body`) amb brancals i llinda; ancora `door`."""
    f(face, u, o - depth - 0.05, z0 + h / 2, w, 0.03, h, DARK, 0.0)
    if door:
        leaf(face, u, o - depth, z0, w - 0.02, h - 0.01, mat, style)
    if surround:
        for s in (-1, 1):
            f(face, u + s * (w / 2 + 0.104), o, z0 + h / 2 + 0.004, 0.20, 0.16, h, surround, 0.02)
        f(face, u, o + 0.02, z0 + h + 0.134, w + 0.62, 0.22, 0.26, surround, 0.025)
        f(face, u, o + 0.04, z0 + 0.02, w + 0.5, 0.60, 0.05, surround, 0.012)
    yaw = {"s": 0, "e": 90, "n": 180, "w": -90}[face]
    anchor("door", place(face, u, o, z0), yaw, w, h)


def column(x, y, z0, z1, r=0.22, mat=STONE, segs=20, base=True):
    """Columna toscana d'una peça: basa, fust amb èntasi i capitell."""
    h = z1 - z0
    prof = [(0, 0), (r * 1.32, 0), (r * 1.32, r * 0.22), (r * 1.22, r * 0.42), (r * 1.04, r * 0.55), (r, r * 0.75),
            (r * 0.99, h * 0.35), (r * 0.86, h - r * 1.2), (r * 0.95, h - r * 1.1), (r * 0.95, h - r), (r * 0.86, h - r * 0.9),
            (r * 0.88, h - r * 0.62), (r * 1.18, h - r * 0.34), (0, h - r * 0.34)]
    turn(prof, mat, (x, y, z0), segs=segs, angle=38)
    f("s", x, -y, z1 - r * 0.17, r * 2.55, r * 2.55, r * 0.34, mat, 0.012)
    if base:
        f("s", x, -y, z0 + r * 0.10, r * 2.8, r * 2.8, r * 0.20, mat, 0.012)
    solid((r * 2, r * 2, h), (x, y, z0 + h / 2))


def shopfront(face, u, o, w, h, z0=0.0, closed=1.0, mat="MAT_KcMetalGrey", depth=0.25):
    """Botiga amb persiana metàl·lica enrotllada; amb `closed` < 1 es veu l'aparador fosc."""
    f(face, u, o - depth - 0.10, z0 + h / 2, w, 0.03, h, DARK, 0.0)
    if closed < 1.0:
        window(P, face, u, z0 + h / 2, w, h, o - depth - 0.06, "MAT_GlassDirty", "MAT_KcMetalGrey", max(2, round(w / 1.2)), 1, None)
    f(face, u, o - 0.11, z0 + h - 0.13, w, 0.24, 0.26, mat, 0.02)
    if closed > 0.0:
        add(blind(face, u, o - depth + 0.06, z0 + h - 0.24, w - 0.08, (h - 0.26) * closed, mat, 0.10))
    for s in (-1, 1):
        f(face, u + s * (w / 2 - 0.03), o - depth + 0.07, z0 + h / 2, 0.06, 0.08, h, mat, 0.0)


def signboard(face, u, o, z, w, h, words, board="MAT_KcSignGreen", ink="MAT_KcSignWhite", size=None):
    """Rètol de façana amb lletres de volum (en castellà, sense descriure l'estat de res)."""
    f(face, u, o + 0.04, z, w, 0.07, h, board, 0.01)
    for t in (-1, 1):
        f(face, u, o + 0.05, z + t * (h / 2 - 0.02), w + 0.04, 0.10, 0.045, board, 0.006)
    size = size or h * 0.48
    yaw = {"s": 0, "e": pi / 2, "n": pi, "w": -pi / 2}[face]
    text(words, place(face, u, o + 0.083, z - size / 2), size, ink, 0.02, (pi / 2, 0, yaw))


def awning(face, u, o, z, w, out=1.1, drop=0.45, mat=CLOTH, arms=IRON, valance=0.22):
    """Tendal inclinat amb serrell i braços."""
    n = max(4, int(w / 0.5))

    def fn(a, b):
        sag = 0.05 * sin(pi * b) * (1 + 0.5 * sin(a * n * pi))
        return place(face, u + (a - 0.5) * w, o + 0.03 + out * b, z - drop * b - sag)
    sheet(fn, n * 2, 5, 0.008, mat)
    sheet(lambda a, b: place(face, u + (a - 0.5) * w, o + 0.03 + out + 0.02 * sin(a * n * tau) * b, z - drop - valance * b * (0.8 + 0.2 * cos(a * n * tau))), n * 4, 2, 0.006, mat)
    for s in (-1, 1):
        x = u + s * (w / 2 - 0.05)
        pipe([place(face, x, o, z - drop - 0.25), place(face, x, o + out, z - drop - 0.02)], 0.014, arms, segs=6)
        pipe([place(face, x, o, z - 0.02), place(face, x, o + out, z - drop - 0.02)], 0.012, arms, segs=6)


def downpipe(face, u, o, z1, z0=0.15, mat=ZINC, r=0.05):
    add(tube([place(face, u, o + 0.08, z1), place(face, u, o + 0.08, z0)], r, mat, 1, 8))
    z = z0 + 0.5
    while z < z1:
        f(face, u, o + 0.05, z, 0.14, 0.13, 0.04, RUST, 0.0)
        z += 1.9


def aircon(face, u, o, z):
    f(face, u, o + 0.20, z, 0.82, 0.32, 0.56, "MAT_KcMetalCream", 0.02)
    f(face, u - 0.10, o + 0.365, z, 0.46, 0.02, 0.44, DARK, 0.0)
    for i in range(4):
        f(face, u - 0.10, o + 0.378, z - 0.15 + i * 0.10, 0.44, 0.012, 0.02, "MAT_KcMetalCream", 0.0)
    f(face, u, o + 0.16, z - 0.31, 0.68, 0.34, 0.05, RUST, 0.0)


def pot(x, y, z=0.0, r=0.17, plant=True, seed=0):
    """Test de fang amb una planta seca."""
    turn([(0, 0), (r * 0.72, 0), (r * 0.95, r * 1.25), (r * 1.08, r * 1.25), (r * 1.08, r * 1.5), (r * 0.9, r * 1.5), (r * 0.86, r * 1.3), (0, r * 1.3)],
         ROOF, (x, y, z), segs=12)
    rng = Random(seed + int(x * 97) + int(y * 31))
    for i in range(6 if plant else 0):
        a, d = rng.random() * tau, rng.uniform(0.5, 1.2)
        pipe([(x, y, z + r * 1.2), (x + r * 0.5 * cos(a), y + r * 0.5 * sin(a), z + r * (1.6 + d)),
              (x + r * 1.5 * d * cos(a), y + r * 1.5 * d * sin(a), z + r * (1.9 + d * rng.uniform(0.4, 1.3)))], 0.009, "MAT_KcDryLeaf", 0.05, 4, 2, 0.003)


def steps(face, u, o, w, count, rise=0.16, run=0.30, mat=STONE):
    """Graons que baixen des de `o` cap enfora; el de dalt és a count·rise."""
    for i in range(count):
        h = rise * (count - i)
        f(face, u, o + run * (i + 0.5), h / 2, w + i * 0.02, run + 0.02, h, mat, 0.018)
        c = place(face, u, o + run * (i + 0.5), h / 2)
        solid((w, run, h) if face in "sn" else (run, w, h), c)


def ladder(face, u, o, z0, z1, w=0.42, mat=IRON, cage=False):
    for s in (-1, 1):
        add(L.cylinder(0.02, z1 - z0, place(face, u + s * w / 2, o + 0.16, (z0 + z1) / 2), mat_name=mat, segments=8))
        for z in (z0 + 0.3, z1 - 0.3):
            f(face, u + s * w / 2, o + 0.08, z, 0.03, 0.16, 0.03, mat, 0.0)
    n = int((z1 - z0) / 0.30)
    for i in range(n):
        f(face, u, o + 0.16, z0 + 0.2 + i * 0.30, w, 0.022, 0.022, mat, 0.0)
    if cage:
        for i in range(int((z1 - z0 - 2.2) / 0.9) + 1):
            z = z0 + 2.2 + i * 0.9
            pipe([place(face, u + 0.36 * cos(a), o + 0.16 + 0.55 * sin(a), z) for a in (0, pi * 0.25, pi * 0.5, pi * 0.75, pi)], 0.012, mat, 0.1, 5, 2)
        for a in (pi * 0.2, pi * 0.5, pi * 0.8):
            add(L.cylinder(0.01, z1 - z0 - 2.2, place(face, u + 0.36 * cos(a), o + 0.16 + 0.53 * sin(a), (z0 + 2.2 + z1) / 2), mat_name=mat, segments=6))


def jag(seed, low, high, u0, u1, step=0.27):
    """Coronament trencat per a `body(tops=...)`: (funció d'alçada afegida, trencalls)."""
    rng = Random(seed)
    n = max(3, round((u1 - u0) / step))
    us = [u0 + (u1 - u0) * i / n for i in range(n + 1)]
    hs, h = [], rng.random()
    for _ in us:
        if rng.random() < 0.62:
            h = min(1.0, max(0.0, h + rng.uniform(-0.34, 0.34)))
        hs.append(low + (high - low) * h + rng.uniform(-0.02, 0.02))
    table = dict(zip([round(u, 4) for u in us], hs))
    return (lambda u: table[min(table, key=lambda k: abs(k - u))]), us[1:-1]


def debris(x, y, r, h, seed, count=18, mats=("MAT_RuinBrick", "MAT_RuinPlaster", "MAT_RoofTile"), z=0.0, collide=True):
    """Munt de runa assentat: pols, blocs trencats i totxos."""
    heap = add(mound(r, h, "MAT_Dust", seed))
    heap.location = (x, y, z)
    rng = Random(seed)
    for i in range(count):
        d, a = r * 0.9 * rng.random() ** 0.6, rng.random() * tau
        top = h * (cos(pi * min(d / r, 1.0)) * 0.5 + 0.5)
        s = rng.uniform(0.18, 0.46)
        add(chunk(rng, (s, s * rng.uniform(0.5, 0.9), s * rng.uniform(0.35, 0.6)), mats[i % len(mats)],
                  (x + d * cos(a), y + d * sin(a), z + top + s * 0.08), rough=0.04))
    if collide and h > 0.35:
        solid((r * 1.1, r * 1.1, h * 0.75), (x, y, z + h * 0.375))


def water_tank(x, y, z, r=0.62, h=1.2, mat="MAT_KcConcretePale", legs=0.5):
    for sx in (-1, 1):
        for sy in (-1, 1):
            add(L.box((0.10, 0.10, legs), (x + sx * r * 0.6, y + sy * r * 0.6, z + legs / 2), mat_name=IRON, bevel=0.0))
    turn([(0, 0), (r * 0.94, 0), (r, 0.05), (r, h * 0.94), (r * 1.04, h * 0.95), (r * 1.04, h), (r * 0.3, h * 1.10), (0, h * 1.10)], mat, (x, y, z + legs), segs=20)
    pipe([(x + r * 0.8, y, z + legs), (x + r * 0.8, y, z + 0.1), (x + r * 1.6, y, z + 0.1)], 0.022, ZINC, 0.06, 6)


def antenna(x, y, z, h=2.6, seed=0):
    add(L.cylinder(0.02, h, (x, y, z + h / 2), mat_name=STEEL, segments=6))
    rng = Random(seed)
    a = rng.random() * pi
    boom = Vector((cos(a), sin(a), 0))
    c = Vector((x, y, z + h - 0.15))
    add(bar3(c - boom * 0.6, c + boom * 0.6, 0.018, 0.018, STEEL, 0.0))
    side = Vector((-boom.y, boom.x, 0))
    for i in range(7):
        q, k = c + boom * (-0.55 + i * 0.18), 0.34 - i * 0.03
        add(bar3(q - side * k, q + side * k, 0.010, 0.010, STEEL, 0.0))


def cable(a, b, sag=0.4, r=0.012, mat=DARK, n=10):
    a, b = Vector(a), Vector(b)
    add(tube([a.lerp(b, i / n) - Vector((0, 0, sag * 4 * (i / n) * (1 - i / n))) for i in range(n + 1)], r, mat, 1, 5))


def wall_lamp(face, u, o, z, mat=IRON, glow="MAT_LampWarm"):
    """Fanal de paret; ancora `light`."""
    pipe([place(face, u, o, z - 0.25), place(face, u, o + 0.18, z - 0.10), place(face, u, o + 0.38, z + 0.12), place(face, u, o + 0.42, z)], 0.014, mat, 0.12, 6)
    c = place(face, u, o + 0.42, z - 0.32)
    turn([(0, 0), (0.07, 0), (0.10, 0.24), (0, 0.24)], glow, c, segs=6, angle=20)
    turn([(0, 0.24), (0.13, 0.24), (0.05, 0.33), (0, 0.35)], mat, c, segs=6, angle=20)
    anchor("light", place(face, u, o + 0.42, z - 0.45))


def scaffold(x0, x1, y, z1, depth=1.0, lift=2.0, mat=RUST, planks="MAT_KcPlanks"):
    """Bastida de tub davant d'una façana (el costat de fora és y - depth)."""
    n = max(1, round((x1 - x0) / 2.2))
    for i in range(n + 1):
        x = x0 + (x1 - x0) * i / n
        for yy in (y, y - depth):
            add(L.cylinder(0.026, z1 + 0.6, (x, yy, (z1 + 0.6) / 2), mat_name=mat, segments=8))
    level = 0
    z = lift
    while z <= z1 + 0.01:
        for yy in (y, y - depth):
            for dz in ((0.0, 1.0) if yy < y else (0.0,)):
                add(bar3((x0 - 0.1, yy, z + dz), (x1 + 0.1, yy, z + dz), 0.045, 0.045, mat, 0.0))
        for i in range(n + 1):
            x = x0 + (x1 - x0) * i / n
            add(bar3((x, y + 0.1, z - 0.05), (x, y - depth - 0.1, z - 0.05), 0.045, 0.045, mat, 0.0))
        for k in range(4):
            add(L.box((x1 - x0 - 0.05 * k, depth / 4 - 0.03, 0.035), ((x0 + x1) / 2, y - depth * (k + 0.5) / 4, z + 0.045), mat_name=planks, bevel=0.0))
        a, b = (x0, x1) if level % 2 == 0 else (x1, x0)
        add(bar3((a, y - depth - 0.03, z - lift), (a + (b - a) / n, y - depth - 0.03, z), 0.04, 0.04, mat, 0.0))
        z += lift
        level += 1
