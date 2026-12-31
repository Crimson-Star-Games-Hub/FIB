"""Interior del clavegueram d'El Raso: galeria, ramals i sales de servei.

La planta és la de `fib/scripts/clavegueram_shell.gd` i `clavegueram_chambers.gd`
i les col·lisions també són allà. La galeria i les sales van en coordenades de
món; els dos ramals, en les locals del seu node (boca a z = 0).
"""
import random
from math import cos, pi, sin

import mansion_builder_lib as L
import pilot_concrete_kit as K
from pilot_car import loft
from pilot_church_inside import arch_band, arch_wall, hole
from pilot_deco_kit import rods
from pilot_facade import building, fbox, finish, place

WALL, FRAME, CEIL, RENDER = "MAT_SewerWall", "MAT_SewerFrame", "MAT_SewerCeiling", "MAT_SewerRender"
KERB, SLIME, PAINT, LINE = "MAT_SewerKerb", "MAT_SewerSlime", "MAT_SewerDado", "MAT_SewerLine"
STEEL, RUST, IRON, BRICK, SOIL = "MAT_SewerSteel", "MAT_FnRust", "MAT_FnIron", "MAT_SewerBrick", "MAT_SewerSoil"
DARK = "MAT_FnShadow"

X, CEILING, WALK = 4.75, 4.42, 0.28
Z0, Z1 = -30.0, 32.0
# Pòrtics de la galeria: (z, costats amb pilar). Els que falten cauen a una boca.
FRAMES = ((-27.6, "lr"), (-23.1, "lr"), (-18.0, "r"), (-13.0, "lr"), (-9.2, "lr"), (-4.9, "lr"), (0.0, "l"), (4.9, "lr"),
          (7.75, "lr"), (12.9, "lr"), (16.2, "lr"), (21.0, "lr"), (25.4, "lr"), (30.2, "lr"))
HATCH, VENTS = (3.40, 27.5), ((-3.45, 14.0), (3.45, -12.0))
BRANCH_X, BRANCH_CEIL, BRANCH_WALK, BRANCH_LEN = 3.75, 4.26, 0.22, 21.2


def kerb(p, x, z0, z1, top, seed=0):
    """Vorada de peces de formigó, alguna amb el cantell menjat."""
    rng = random.Random(seed)
    n = round((z1 - z0) / 1.0)
    d = (z1 - z0) / n
    for i in range(n):
        w = 0.26 + rng.uniform(-0.006, 0.006)
        p.append(L.box((w, d - 0.008, top + 0.10), (x + (0.13 if x > 0 else -0.13), -(z0 + d * (i + 0.5)), (top + 0.012 - 0.10 + rng.uniform(-0.004, 0.004)) / 2 + 0.0),
                       (0, rng.uniform(-0.008, 0.008), 0), mat_name=KERB, bevel=rng.choice((0.022, 0.028, 0.045)), segs=2))


def side_pipes(p, face, u0, u1, o, ceil, frames):
    """Conducció principal, retorn i tub elèctric a dalt de la paret."""
    a, b = u0 + 0.05, u1 - 0.05
    for r, out, z, mat, every in ((0.095, 0.42, ceil - 0.64, RUST, 2.9), (0.045, 0.17, ceil - 0.52, STEEL, 4.4)):
        K.flanged(p, [place(face, a, o - out, z), place(face, b, o - out, z)], r, mat, IRON if r > 0.06 else mat, every=every, start=0.9)
    p.append(L.bar3(place(face, a, o - 0.045, ceil - 0.90), place(face, b, o - 0.045, ceil - 0.90), 0.034, 0.034, STEEL, 0.010))
    for u in frames:
        for s in (-1, 1):  # maniguets on el pòrtic abraça els tubs
            c = place(face, u + s * 0.185, o - 0.42, ceil - 0.64)
            p.append(L.cylinder(0.135, 0.03, c, K.X90 if face in "ew" else K.Y90, mat_name=IRON, segments=20))
    marks = sorted(frames)
    for q, w in zip(marks, marks[1:]):
        if w - q > 2.0:
            K.hanger(p, face, (q + w) / 2, o, ceil - 0.64, 0.095, IRON, 0.535)


def gallery():
    p = building()
    west = [(-(-14.0) - 0.0, -(-22.0), -1, 3.72), (-11.5, -8.5, -1, 2.8)]
    east = [(-4.0, 4.0, -1, 3.72), (-20.0, -17.0, -1, 2.8)]
    west = [(min(a, b), max(a, b), c, d) for a, b, c, d in west]
    for face, holes, side, seed in (("w", west, "l", 3), ("e", east, "r", 11)):
        K.board_wall(p, face, -Z1, -Z0, 0.0, CEILING + 0.02, X, WALL, holes, seed)
        legs = [-z for z, s in FRAMES if side in s]
        gaps = [(a - 0.24, b + 0.24) for a, b, _, _ in holes] + [(u - 0.17, u + 0.17) for u in legs]
        spans = K.cuts(-Z1, -Z0, gaps)
        K.band(p, face, spans, X, WALK - 0.02, WALK + 0.86, RENDER, 0.018)
        K.band(p, face, spans, X, WALK + 0.96, WALK + 1.03, LINE, 0.0095, 0.001)
        K.slime_edge(p, face, -Z1 + 0.1, -Z0 - 0.1, 2.075, 0.05, SLIME, 0.12, seed)
        items = []
        for a, b in spans:
            n = max(1, round((b - a) / 1.5))
            items += [(a + (b - a) * (i + 0.5) / n, X - 0.004, z) for i in range(n) for z in (1.72, 2.92)]
        K.plugs(p, face, items, FRAME)
        side_pipes(p, face, -Z1, -Z0, X, CEILING, [-z for z, _ in FRAMES])
        kerb(p, 2.075 if face == "e" else -2.075, Z0, Z1, WALK, seed)
        # Boques dels ramals i portes de les sales
        big = holes[0]
        K.frame(p, "x", -big[1], -big[0], 5.0 if face == "e" else -5.0, 0.0, CEILING, FRAME, 0.60, 0.26, 0.60, (0.55, 0.45))
        a, b, _, top = holes[1]
        K.door_case(p, face, (a + b) / 2, b - a, top, X, 5.25, WALK - 0.05, FRAME)
    for z, sides in FRAMES:
        K.frame(p, "z", -X, X, z, 0.05, CEILING, FRAME, sides=sides)
    # Sostre amb el pou de l'escala i els dos respiralls
    hx, hz = HATCH
    holes = [(hx - 0.48, hx + 0.48, hz - 0.48, hz + 0.48)] + [(x - 0.40, x + 0.40, z - 0.40, z + 0.40) for x, z in VENTS]
    K.board_ceiling(p, -X - 0.02, X + 0.02, Z0 - 0.02, Z1 + 0.02, CEILING, CEIL, holes, 5)
    shaft(p, hx, hz)
    for x, z in VENTS:
        vent(p, x, z)
    # Bigues longitudinals de vora
    for s in (-1, 1):
        for (z, _), (w, _) in zip(FRAMES, FRAMES[1:]):
            K.beam(p, (s * 1.62, -z - 0.17, CEILING - 0.17), (s * 1.62, -w + 0.17, CEILING - 0.17), 0.22, 0.20, FRAME)
    south_culvert(p)
    # Tancament nord amb la porta de decantació
    K.board_wall(p, "n", -X, X, -0.02, CEILING + 0.02, 29.95, WALL, [(-1.5, 1.5, -1, 2.8)], 21)
    K.door_case(p, "n", 0.0, 3.0, 2.8, 29.95, 30.45, -0.05, FRAME)
    for u, z, r, face, cover, seed in ((10.9, 1.25, 0.30, "w", "flap", 1), (-14.6, 1.05, 0.24, "e", "bars", 2), (-23.2, 1.20, 0.30, "e", "bars", 3),
                                       (-18.6, 1.15, 0.27, "w", "flap", 4), (7.0, 1.20, 0.27, "e", "flap", 5), (25.4, 1.05, 0.24, "e", "bars", 6)):
        K.outfall(p, face, u, z, r, X, FRAME, RUST, SLIME, WALK, cover, seed)
    p.append(L.box((2 * 2.09, 0.16, 0.24), (0, 29.86, -0.02), mat_name=KERB, bevel=0.022, segs=2))
    railing(p)
    return finish(p, "CV_GalleryRoom")


def shaft(p, x, z):
    """Pou de registre de maó amb els graons de ferro que continuen l'escala."""
    r, top = 0.46, CEILING + 1.30
    p.append(L.lathe([(r + 0.10, CEILING - 0.05), (r + 0.03, CEILING - 0.06), (r, CEILING - 0.02), (r, CEILING + 0.10), (r + 0.10, CEILING + 0.10), (r + 0.10, CEILING - 0.05)], mat_name=FRAME, segments=36, loc=(x, -z, 0)))
    n = 14
    rings = [(r + 0.012 * (k % 2), CEILING + 0.08 + (top - CEILING - 0.08) * k / n) for k in range(n + 1)]
    p.append(L.lathe(rings + [(r + 0.12, top), (r + 0.12, CEILING + 0.08), rings[0]], mat_name=BRICK, segments=28, loc=(x, -z, 0), angle=30.0))
    for i in range(4):
        zz = CEILING + 0.14 + 0.29 * i
        K.pipe(p, [(x - 0.17, -z + 0.44, zz), (x - 0.17, -z + 0.30, zz), (x + 0.17, -z + 0.30, zz), (x + 0.17, -z + 0.44, zz)], 0.012, RUST, 0.03, 8)


def vent(p, x, z):
    """Respirall amb marc d'acer, barrots i conducte cap amunt."""
    p.append(L.box((0.96, 0.96, 0.05), (x, -z, CEILING - 0.018), mat_name=IRON, bevel=0.008, segs=1))
    p.append(L.box((0.74, 0.74, 0.06), (x, -z, CEILING - 0.016), mat_name=DARK, bevel=0.0, segs=1))
    rods(p, [((x - 0.36, -z - 0.33 + 0.082 * i, CEILING - 0.055), (x + 0.36, -z - 0.33 + 0.082 * i, CEILING - 0.055), 0.018) for i in range(9)], RUST)
    for s in (-1, 1):
        p.append(L.box((0.05, 0.74, 0.02), (x + s * 0.18, -z, CEILING - 0.069), mat_name=RUST, bevel=0.0, segs=1))
        for t in (-1, 1):
            p.append(L.cylinder(0.020, 0.016, (x + s * 0.43, -z + t * 0.43, CEILING - 0.050), mat_name=STEEL, segments=6))


def south_culvert(p):
    """Paret de la boca: volta per on continua el canal, tancada amb reixa."""
    o = 31.95
    h = hole(0.0, 3.2, -0.02, 0.95, 1.45)
    p.append(arch_wall("s", -X - 0.02, X + 0.02, -0.02, CEILING + 0.02, o, o + 0.5, WALL, [h], 18))
    p.append(arch_band("s", h, o, 0.30, 0.09, FRAME, legs=True))
    # Canonada de la volta, amb anells de formigó cada metre
    n, r = 18, 1.62
    for k in range(5):
        a, b = o + 0.45 + 1.1 * k, o + 0.45 + 1.1 * (k + 1)
        prof = [(-r * cos(pi * i / n), 0.92 + 1.47 * sin(pi * i / n)) for i in range(n + 1)]
        prof = [(-r, -0.02)] + prof + [(r, -0.02)]
        out = [(x * 1.10, z * 1.08 + 0.02) for x, z in prof]
        for (z0, z1, g) in ((a, a + 0.12, 0.965), (a + 0.12, b, 1.0)):
            ring = [(x * g, (z - 0.92) * g + 0.92 if z > 0 else z) for x, z in prof] + out[::-1]
            obj = loft([[(x, -t, z) for x, z in ring] for t in (z0, z1)], "Volta", KERB)
            L._shade(obj, 40.0)
            p.append(obj)
    p.append(L.box((3.8, 0.05, 2.9), (0, -(o + 5.98), 1.3), mat_name=DARK, bevel=0.0, segs=1))
    # Reixa
    bars = []
    for i in range(1, 15):
        x = -1.6 + 3.2 * i / 15
        top = 0.95 + 1.45 * max(0.0, 1 - (x / 1.6) ** 2) ** 0.5
        bars.append(((x, -(o + 0.10), -0.02), (x, -(o + 0.10), top + 0.01), 0.026))
    rods(p, bars, RUST)
    for z, w in ((0.42, 1.6), (1.25, 1.56), (1.95, 1.16)):
        p.append(L.box((2 * w, 0.014, 0.06), (0, -(o + 0.083), z), mat_name=RUST, bevel=0.0, segs=1))
    for s in (-1, 1):
        K.slime_edge(p, "s", s * 1.66 - 0.14, s * 1.66 + 0.14, o - 0.088, 0.05, SLIME, 0.16, 7 + s)
        K.outfall(p, "s", s * 3.45, 1.35, 0.26, o, FRAME, RUST, SLIME, WALK, "bars" if s > 0 else "flap", 12 + s)


def railing(p):
    """Barana de tub al costat de l'escala de gat."""
    x, z0, z1 = HATCH[0] - 0.55, HATCH[1] - 0.6, HATCH[1] + 0.6
    y = WALK + 0.85
    K.pipe(p, [(x, -z0, WALK), (x, -z0, y), (x, -z1, y), (x, -z1, WALK)], 0.021, RUST, 0.09, 12)
    K.pipe(p, [(x, -z0, WALK + 0.45), (x, -z1, WALK + 0.45)], 0.014, RUST, 0.0, 10)
    for z in (z0, z1):
        p.append(L.lathe([(0, 0.0), (0.055, 0.0), (0.055, 0.012), (0.026, 0.020), (0, 0.020)], mat_name=IRON, segments=18, loc=(x, -z, WALK + 0.004)))


def branch(p, frames, seed, end=True):
    """Ramal de 21 m en coordenades locals: la boca és a z = 0."""
    z1 = BRANCH_LEN - 0.25 if end else BRANCH_LEN
    for face, sd in (("w", 0), ("e", 5)):
        K.board_wall(p, face, -z1, -0.20, 0.0, BRANCH_CEIL + 0.02, BRANCH_X, WALL, (), seed + sd)
        spans = K.cuts(-z1, -0.56, [(-z - 0.17, -z + 0.17) for z in frames])
        K.band(p, face, spans, BRANCH_X, BRANCH_WALK - 0.02, BRANCH_WALK + 0.86, RENDER, 0.018)
        K.band(p, face, spans, BRANCH_X, BRANCH_WALK + 0.96, BRANCH_WALK + 1.03, LINE, 0.0095, 0.001)
        items = []
        for a, b in spans:
            n = max(1, round((b - a) / 1.5))
            items += [(a + (b - a) * (i + 0.5) / n, BRANCH_X - 0.004, z) for i in range(n) for z in (1.66, 2.86)]
        K.plugs(p, face, items, FRAME)
    K.board_ceiling(p, -BRANCH_X - 0.02, BRANCH_X + 0.02, -0.02, BRANCH_LEN, BRANCH_CEIL, CEIL, (), seed + 9)
    # Vorada de la boca, on el ramal desguassa per sota de la vorera
    for i in range(6):
        w = 2 * BRANCH_X / 6
        p.append(L.box((w - 0.008, 0.30, 0.36), (-BRANCH_X + w * (i + 0.5), -0.165, 0.108), mat_name=KERB, bevel=0.024, segs=2))
    for z in frames:
        K.frame(p, "z", -BRANCH_X, BRANCH_X, z, 0.05, BRANCH_CEIL, FRAME, haunch=(0.62, 0.46))


def branch_edges(p, z1, seed):
    for s, face in ((-1, "w"), (1, "e")):
        kerb(p, s * 1.53, 0.35, z1, BRANCH_WALK, seed + s)
        K.slime_edge(p, face, -z1, -0.4, 1.53, 0.045, SLIME, 0.10, seed + s)


def pump_room():
    """Galeria de bombes: plataforma, coronament i porta del túnel de ventilació."""
    p = building()
    frames = (4.5, 7.8, 13.75, 17.75)
    branch(p, frames, 30)
    branch_edges(p, 14.35, 31)
    for face in "we":
        side_pipes(p, face, -20.9, -0.30, BRANCH_X, BRANCH_CEIL, [-z for z in frames])
    # Vora de la plataforma: peces de formigó amb cantonera d'acer i graó
    for i in range(6):
        w = 7.44 / 6
        p.append(L.box((w - 0.008, 0.30, 0.40), (-3.72 + w * (i + 0.5), -14.55, 0.112), mat_name=KERB, bevel=0.02, segs=2))
    p.append(L.box((7.44, 0.045, 0.045), (0, -14.418, 0.297), mat_name=STEEL, bevel=0.006, segs=1))
    drain(p, 0.0, 19.55, 0.303, 0.62)
    # Bancades de les bombes
    for x in (-2.05, 2.05):
        for s in (-1, 1):
            p.append(L.box((0.05, 1.7, 0.010), (x + s * 1.30, -16.4, 0.3085), mat_name=LINE, bevel=0.0, segs=1))
    # Mur del fons amb la porta estanca del búnker
    o = BRANCH_LEN - 0.25
    K.board_wall(p, "s", -BRANCH_X, BRANCH_X, 0.0, BRANCH_CEIL + 0.02, o, WALL, [(-0.95, 0.95, -1, 2.45)], 37)
    p.append(fbox("s", 0, o + 0.16, 1.2, 1.90, 0.04, 2.6, DARK, 0.0))
    for s in (-1, 1):
        p.append(fbox("s", s * 1.02, o - 0.13, 1.28, 0.20, 0.34, 2.56, STEEL, 0.010))
        p.append(fbox("s", s * 1.19, o - 0.012, 1.40, 0.18, 0.030, 2.80, STEEL, 0.005))
        p.append(fbox("s", s * 0.935, o - 0.285, 1.26, 0.045, 0.05, 2.44, "MAT_FnRubber", 0.008))
        K.band(p, "s", [(s * 2.5 - 1.22, s * 2.5 + 1.22)], o, 0.28, 1.14, RENDER, 0.018)
    p.append(fbox("s", 0, o - 0.13, 2.555, 2.28, 0.36, 0.23, STEEL, 0.012))
    p.append(fbox("s", 0, o - 0.012, 2.74, 2.56, 0.030, 0.20, STEEL, 0.005))
    p.append(fbox("s", 0, o - 0.13, 0.32, 2.04, 0.36, 0.05, STEEL, 0.008))
    from pilot_factory_inside import bolts
    bolts(p, "s", [(s * 1.225, o - 0.030, 0.45 + 0.30 * i) for s in (-1, 1) for i in range(8)] + [(-1.05 + 0.30 * i, o - 0.030, 2.775) for i in range(8)], 0.019, STEEL)
    # Franges de perill pintades als muntants
    for s in (-1, 1):
        for i in range(6):
            z = 0.42 + 0.20 * i
            pts = [(s * 1.02 - 0.095, z), (s * 1.02 + 0.095, z + 0.09), (s * 1.02 + 0.095, z + 0.18), (s * 1.02 - 0.095, z + 0.09)]
            p.append(loft([[place("s", u, q, zz) for u, zz in pts] for q in (o - 0.3025, o - 0.298)], "Franja", LINE))
    # Quadre del ventilador
    p.append(L.lathe([(0.58, -0.01), (0.70, -0.01), (0.70, 0.05), (0.66, 0.07), (0.58, 0.06), (0.58, -0.01)], mat_name=STEEL, segments=40, loc=(0, -o, 3.38), rot=(pi / 2, 0, 0)))
    return finish(p, "CV_PumpGallery")


def drain(p, x, z, y, w):
    p.append(L.box((w, w, 0.012), (x, -z, y), mat_name=IRON, bevel=0.003, segs=1))
    p.append(L.box((w - 0.10, w - 0.10, 0.014), (x, -z, y + 0.0005), mat_name=DARK, bevel=0.0, segs=1))
    n = 9
    rods(p, [((x - w / 2 + 0.05, -z - w / 2 + 0.05 + (w - 0.10) * (i + 0.5) / n, y + 0.008), (x + w / 2 - 0.05, -z - w / 2 + 0.05 + (w - 0.10) * (i + 0.5) / n, y + 0.008), 0.016) for i in range(n)], IRON)


def west_room():
    """Ramal oest: el sostre va cedir i la terra omple el fons."""
    p = building()
    rng = random.Random(77)
    frames = (4.5, 7.8, 13.6)
    branch(p, frames, 50, False)
    branch_edges(p, 17.3, 52)
    side_pipes(p, "w", -15.9, -0.30, BRANCH_X, BRANCH_CEIL, [-z for z in frames])
    side_pipes(p, "e", -20.0, -0.30, BRANCH_X, BRANCH_CEIL, [-z for z in frames])
    # Talús de terra fins al sostre
    K.spoil(p, (15.9, 21.2), BRANCH_X + 0.05, lambda x, t: -0.25 + 4.9 * min(1.0, max(0.0, (t - 16.2) / 3.4)) ** 1.25 * (1 - 0.05 * x * 0.6), SOIL, 3)
    for size, loc, rot, mat in (
            ((3.0, 2.0, 0.34), (-1.55, -18.35, 1.72), (0.55, 0.20, 0.35), FRAME), ((2.6, 1.9, 0.32), (1.65, -18.10, 1.28), (0.42, -0.34, -0.5), CEIL),
            ((2.3, 1.6, 0.30), (0.25, -19.25, 2.95), (0.80, 0.16, 0.1), CEIL), ((1.7, 1.3, 0.30), (-0.35, -16.95, 0.55), (0.24, 0.30, 1.1), FRAME),
            ((1.5, 1.2, 0.28), (2.75, -17.05, 0.62), (-0.2, -0.45, 2.0), FRAME), ((1.9, 1.5, 0.30), (-2.65, -19.4, 3.15), (0.95, -0.1, -0.2), FRAME),
            ((2.0, 1.4, 0.30), (2.35, -19.6, 3.25), (0.85, 0.2, 0.4), FRAME)):
        K.slab_chunk(p, rng, size, loc, rot, mat, RUST, 5)
    # Jàssera partida: una meitat encara penja del costat est
    p.append(L.bar3((3.7, -16.6, 3.95), (0.5, -16.9, 2.35), 0.34, 0.36, FRAME, 0.03))
    p.append(L.bar3((-3.7, -16.4, 0.45), (-0.9, -16.9, 0.75), 0.34, 0.34, FRAME, 0.03))
    for i in range(6):
        y, z = -16.9 + 0.06 * (i % 3 - 1), 2.28 + 0.05 * (i // 3)
        K.pipe(p, [(0.8, y, z), (0.25, y - 0.05, z - 0.18), (rng.uniform(-0.35, 0.1), y + rng.uniform(-0.25, 0.25), z - rng.uniform(0.3, 0.75))], 0.010, RUST, 0.15, 6)
    items = []
    for i in range(70):
        t = rng.uniform(14.6, 18.8)
        x = rng.uniform(-3.5, 3.5)
        base = -0.25 + 4.9 * min(1.0, max(0.0, (t - 16.2) / 3.4)) ** 1.25 if t > 16.2 else (BRANCH_WALK if abs(x) > 1.8 else 0.0)
        items.append((x, t, max(base, 0.0) + 0.05, rng.uniform(0.08, 0.42) if t > 16.0 else rng.uniform(0.05, 0.16)))
    K.stones(p, rng, items, (FRAME, CEIL, BRICK))
    return finish(p, "CV_WestGallery")


def service(name, rect, floor, door, beams, seed):
    """Sala lateral amb sòcol pintat; `door` = (cara, u, amplada)."""
    x0, x1, z0, z1 = rect
    h = 3.6
    p = building()
    walls = {"e": (x1, -z1, -z0), "w": (-x0, -z1, -z0), "s": (z1, x0, x1), "n": (-z0, x0, x1)}
    for i, (face, (o, a, b)) in enumerate(walls.items()):
        holes, gaps = [], []
        if face == door[0]:
            holes = [(door[1] - door[2] / 2, door[1] + door[2] / 2, -1, 2.8)]
            gaps = [(holes[0][0] - 0.22, holes[0][1] + 0.22)]
        K.board_wall(p, face, a, b, floor - 0.02, h + 0.02, o, WALL, holes, seed + i)
        spans = K.cuts(a, b, gaps)
        K.band(p, face, spans, o, floor - 0.02, floor + 1.16, PAINT, 0.0095, 0.001)
        K.band(p, face, spans, o, floor + 1.16, floor + 1.215, LINE, 0.0110, 0.001)
        K.band(p, face, spans, o, floor - 0.02, floor + 0.12, KERB, 0.026)
        items = [(a + (b - a) * (k + 0.5) / 5, o - 0.004, z) for k in range(5) for z in (floor + 1.55, h - 0.75) if not any(g[0] < a + (b - a) * (k + 0.5) / 5 < g[1] for g in gaps)]
        K.plugs(p, face, items, FRAME)
    K.board_ceiling(p, x0 - 0.02, x1 + 0.02, z0 - 0.02, z1 + 0.02, h, CEIL, (), seed + 7, "x" if beams == "z" else "z")
    if beams == "x":
        for t in (0.30, 0.70):
            y = -(z0 + (z1 - z0) * t)
            K.beam(p, (x0 - 0.02, y, h - 0.26), (x1 + 0.02, y, h - 0.26), 0.30, 0.28, FRAME)
    else:
        for t in (0.26, 0.74):
            x = x0 + (x1 - x0) * t
            K.beam(p, (x, -z0 + 0.02, h - 0.26), (x, -z1 - 0.02, h - 0.26), 0.30, 0.28, FRAME)
    return p


def maintenance():
    p = service("m", (5.25, 12.75, 15.25, 22.75), WALK, ("w", -18.5, 3.0), "x", 60)
    for z, r, m in ((3.02, 0.055, RUST), (2.86, 0.035, STEEL)):
        K.flanged(p, [(12.62, -15.5, z), (12.62, -22.5, z)], r, m, IRON, every=2.4)
        K.flanged(p, [(12.62 - 7.2, -22.60, z), (12.5, -22.60, z)], r, m, IRON, every=2.4)
    drain(p, 9.0, 19.0, WALK + 0.003, 0.5)
    return finish(p, "CV_MaintenanceRoom")


def cleaning():
    p = service("n", (-12.75, -5.25, 6.25, 13.75), WALK, ("e", -10.0, 3.0), "x", 70)
    K.flanged(p, [(-12.62, -6.5, 3.0), (-12.62, -13.5, 3.0)], 0.055, RUST, IRON, every=2.4)
    # Pica de rentar eines, adossada al fons
    p.append(L.box((0.62, 1.7, 0.10), (-12.44, -10.0, WALK + 0.80), mat_name=KERB, bevel=0.02, segs=2))
    for y in (-9.30, -10.70):
        p.append(L.box((0.50, 0.14, 0.80), (-12.48, y, WALK + 0.38), mat_name=KERB, bevel=0.015, segs=1))
    for x, y, sx, sy in ((-12.16, -10.0, 0.05, 1.7), (-12.72, -10.0, 0.05, 1.7), (-12.44, -9.17, 0.60, 0.05), (-12.44, -10.83, 0.60, 0.05)):
        p.append(L.box((sx, sy, 0.24), (x, y, WALK + 0.94), mat_name=KERB, bevel=0.012, segs=2))
    for y in (-9.6, -10.4):
        K.pipe(p, [(-12.74, y, WALK + 1.36), (-12.55, y, WALK + 1.36), (-12.50, y, WALK + 1.26)], 0.014, "MAT_FnBrass", 0.05, 8)
        p.append(L.box((0.012, 0.07, 0.014), (-12.60, y, WALK + 1.41), mat_name="MAT_FnBrass", bevel=0.003, segs=1))
        p.append(L.cylinder(0.009, 0.05, (-12.60, y, WALK + 1.385), mat_name="MAT_FnBrass", segments=8))
    drain(p, -9.0, 10.0, WALK + 0.003, 0.5)
    return finish(p, "CV_CleaningRoom")


def decant():
    """Decantació: tres boques grans al fons i la reguera que les recull."""
    p = service("d", (-4.75, 4.75, -35.75, -30.45), 0.0, ("s", 0.0, 3.0), "z", 80)
    for x, r, cover in ((-1.55, 0.44, "flap"), (0.25, 0.44, "bars"), (4.02, 0.24, "bars")):
        K.outfall(p, "n", x, 1.72, r, 35.75, FRAME, RUST, SLIME, 0.0, cover, int(x * 10))
    K.slime_edge(p, "n", -4.7, 4.7, 35.745, 0.0, SLIME, 0.09, 4)
    drain(p, 0.0, -33.0, 0.003, 0.7)
    return finish(p, "CV_DecantRoom")


ASSETS = {"CV_GalleryRoom": gallery, "CV_PumpGallery": pump_room, "CV_WestGallery": west_room, "CV_MaintenanceRoom": maintenance, "CV_CleaningRoom": cleaning, "CV_DecantRoom": decant}
