"""Elements comuns del Tecnat d'Al-Andalus: sòcols, peces vuitavades, plantes, drons i obra de calç.

`dado`, `crown` i `star_top` són els de `tec_obra` (importar-lo registraria les seves peces).
"""
from math import tan

from ciutats_parts import *  # noqa: F401,F403
from kit_calle import hoop
from kit_natura import blades, leaf_blade, trunk  # noqa: F401

STUCCO, LACE, TILE, TURQ = "MAT_KcStuccoWhite", "MAT_KcYeseriaClean", "MAT_KcNasridStar", "MAT_KcGlazeTurquoise"
SOLAR, WARM, MARBLE, COOL = "MAT_KcTecSolar", "MAT_KcLampTecWarm", "MAT_KcMarbleWhite", "MAT_KcLampTurquoise"
IVORY, FROST, CLEAR, WATER = "MAT_KcTecIvory", "MAT_KcGlassFrost", "MAT_KcGlassDome", "MAT_KcGlassWaterTank"
LINEN, BANNER = "MAT_KcTecLinen", "MAT_KcTecBanner"
LEAF, LEAF_LIGHT, SOIL = "MAT_KcLeaf", "MAT_KcLeafLight", "MAT_KcEarth"
# Barri dels humans
LIME, PALE, PLAIN, LINE = "MAT_KcLimeClean", "MAT_KcWoodPale", "MAT_KcTileCream", "MAT_KcCabanyalPlainBlue"
GLAZED = "MAT_KcGlazeWhite"
OCT = 1 / cos(pi / 8)


# --- Obra dels mutants ---------------------------------------------------------

def dado(face, u0, u1, o, h=1.15, mat=TILE, z0=0.0):
    """Sòcol de mosaic amb rivet de llautó."""
    f(face, (u0 + u1) / 2, o + 0.012, z0 + h / 2, u1 - u0, 0.024, h, mat, 0.0)
    f(face, (u0 + u1) / 2, o + 0.022, z0 + h + 0.03, u1 - u0, 0.044, 0.06, BRASS, 0.0)
    f(face, (u0 + u1) / 2, o + 0.020, z0 + 0.06, u1 - u0, 0.040, 0.12, MARBLE, 0.0)


def crown(face, u0, u1, o, z):
    """Fris de guix tallat i cornisa fina."""
    f(face, (u0 + u1) / 2, o + 0.015, z - 0.33, u1 - u0, 0.03, 0.42, LACE, 0.0)
    for dz in (-0.56, -0.10):
        f(face, (u0 + u1) / 2, o + 0.020, z + dz, u1 - u0, 0.04, 0.035, BRASS, 0.0)
    moulding(face, u0, u1, o, z - 0.08, ((0.03, 0.0), (0.05, 0.02), (0.05, 0.05), (0.0, 0.08)), MARBLE)


def star_top(x, y, z, r, mat, h=0.01, deep=0.03, turn_=pi / 8):
    """Estel pla horitzontal, amb la cara de dalt a `z + h`."""
    pts = star(r, turn_=turn_)
    return add(loft([[(x + a, y + b, z + q) for a, b in pts] for q in (-deep, h)], "EstelTerra", mat))


def lying(loc, yaw=0.0):
    """Dins d'aquest bloc, les façanes 's' queden ajagudes mirant amunt: (u, o, z) -> (x, alçada, y)."""
    return group(loc, (-pi / 2, 0, yaw))


def octo(profile, mat, loc=(0, 0, 0), angle=20):
    """Cos vuitavat amb una cara plana a cada eix; el perfil va en apotemes, no en radis."""
    return turn([(r * OCT, z) for r, z in profile], mat, loc, (0, 0, pi / 8), 8, angle)


def octo_points(ap, turn_=0.0):
    return [(ap * OCT * cos(pi / 8 + turn_ + tau * i / 8), ap * OCT * sin(pi / 8 + turn_ + tau * i / 8)) for i in range(8)]


def octo_solid(ap, z0, z1, x=0.0, y=0.0):
    """Col·lisió d'un vuitavat: quatre caixes creuades que en segueixen les cares."""
    for k in (0, 45, 90, 135):
        solid((2 * ap, 2 * ap * tan(pi / 8), z1 - z0), (x, y, (z0 + z1) / 2), k)


def gem(loc, r, h, mat=COOL, edge=0.0):
    """Cristall en estel de vuit puntes amb punta a dalt i a baix; `edge` hi posa arestes de llautó."""
    x, y, z = loc
    pts = star(r, 0.62)
    add(loft([[(x + a * k, y + b * k, z + q) for a, b in pts] for k, q in ((0.02, -h), (1.0, 0.0), (0.02, h))], "Cristall", mat))
    if edge:
        for a, b in pts[::2]:
            for s in (-1, 1):
                add(bar3((x + a * 1.01, y + b * 1.01, z), (x, y, z + s * h * 1.01), edge, edge, BRASS, 0.0))


def pane(face, u, o, z, w, h, mat=CLEAR):
    """Vidre d'una sola làmina: amb caixes se'n sumen dues i no es veu què hi ha darrere."""
    return sheet_open([[place(face, u + a * w / 2, o, z + b * h / 2) for a in (-1, 1)] for b in (-1, 1)], mat)


def sheet_open(rows, mat, closed=False):
    """Superfície sense gruix ni tapes a partir de files de punts; `closed` tanca cada fila en anell."""
    bm = bmesh.new()
    vs = [[bm.verts.new(p) for p in row] for row in rows]
    n = len(vs[0])
    for a, b in zip(vs, vs[1:]):
        for i in range(n if closed else n - 1):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    obj = new_object(bm, "Vidre", mat)
    L._shade(obj, 60.0)
    return add(obj)


def glass_shell(profile, loc=(0, 0, 0), segs=28, mat=CLEAR):
    """Campana de vidre tornejada, sense tapes (el `turn()` les hi posa)."""
    x, y, z = loc
    return sheet_open([[(x + max(q, 0.004) * cos(tau * i / segs), y + max(q, 0.004) * sin(tau * i / segs), z + k) for i in range(segs)] for q, k in profile], mat, True)


def egg(k, half, p=0.42):
    """Funció d'amplada d'una closca de mitja llargada `half`: `k` al mig i zero als caps."""
    return lambda t: k * max(0.02, 1 - (abs(t) / half) ** 3.2) ** p


def pod(xs, wid, low, up=1, n=16):
    """Files d'una closca allargada en X: `wid` és mitja amplada i `low` la fondària (o alçada, amb `up` = 1)."""
    return [[(x, wid(x) * cos(pi * j / n), up * low(x) * abs(sin(pi * j / n)) ** 0.85) for j in range(n + 1)] for x in xs]


def star_floor(x, y, z, r, bar_, depth, mat, turn_=pi / 8):
    """Marc d'estel ajagut."""
    with lying((x, y, z)):
        star_ring("s", 0, 0, 0, r, bar_, depth, mat, turn_)


def limb(a, b, r0, r1, mat=IVORY, belly=1.15, segs=16, bands=BRASS):
    """Segment de braç en forma de gerro allargat entre dos punts, amb virolles de llautó."""
    a, b = Vector(a), Vector(b)
    d = b - a
    h = d.length
    rot = d.to_track_quat("Z", "Y").to_euler()
    turn([(0, 0), (r0 * 0.72, 0), (r0 * 0.80, h * 0.06), (r0 * belly, h * 0.30), (r0 * 0.5 * belly + r1 * 0.5, h * 0.62), (r1 * 0.78, h * 0.94), (r1 * 0.72, h), (0, h)],
         mat, a, rot, segs, 50, 2)
    if bands:
        for t, r in ((0.05, r0 * 0.86), (0.95, r1 * 0.86)):
            turn([(0, -0.012), (r, -0.012), (r * 1.10, 0), (r, 0.012), (0, 0.012)], bands, a + d * t, rot, segs, 40)


def stepped(face, u0, u1, o, z, t=0.22, w=0.62, h=0.60, mat=STUCCO, cap=MARBLE):
    """Merlets esglaonats, com els del mirhab i els alminars."""
    n = max(1, round((u1 - u0) / w))
    k = (u1 - u0) / n
    for i in range(n):
        c = u0 + k * (i + 0.5)
        half = [(0.47, 0.0), (0.47, 0.30), (0.33, 0.30), (0.33, 0.58), (0.19, 0.58), (0.19, 0.84), (0.06, 0.84), (0.06, 1.0)]
        for (a, z0), (_, z1) in zip(half[::2], half[1::2]):
            f(face, c, o - t / 2, z + (z0 + z1) / 2 * h, 2 * a * k, t, (z1 - z0) * h, mat, 0.0)
        if cap:
            f(face, c, o - t / 2, z + 0.30 * h + 0.008, 0.97 * k, t + 0.03, 0.022, cap, 0.0)


def colonnette(x, y, z0, z1, r=0.045, mat=MARBLE, segs=10):
    """Columneta decorativa, sense col·lisió."""
    h = z1 - z0
    turn([(0, 0), (r * 1.8, 0), (r * 1.8, r), (r * 1.2, r * 1.6), (r, r * 2.4), (r, h - r * 4.4), (r * 1.35, h - r * 4), (r, h - r * 3.4), (r * 2.0, h - r), (r * 2.0, h), (0, h)],
         mat, (x, y, z0), segs=segs, angle=40)


# --- Plantes ---------------------------------------------------------------------

def tuft(x, y, z, r, h, n=14, seed=0, mats=(LEAF, LEAF_LIGHT), width=0.42):
    """Mata de fulles que neixen del centre; `r` és fins on arriben les puntes."""
    rng = Random(seed)
    rows = {m: [] for m in mats}
    for i in range(n):
        a = i * 2.39996 + rng.uniform(-0.2, 0.2)
        t = (i + 0.5) / n
        out = r * (0.35 + 0.65 * t)
        rise = h * (1.05 - 0.75 * t)
        d = Vector((cos(a) * out, sin(a) * out, rise))
        base = Vector((x + cos(a) * r * 0.05, y + sin(a) * r * 0.05, z))
        rows[mats[i % len(mats)]].append(leaf_blade(base, d, d.length * rng.uniform(0.9, 1.1), r * width, h * 0.22 * t))
    for m, items in rows.items():
        if items:
            blades(items, m)


def trailing(x, y, z, a, drop, seed=0, n=9, mat=LEAF):
    """Tija que penja cap enfora (direcció `a`) amb fulles a banda i banda."""
    rng = Random(seed)
    e = Vector((cos(a), sin(a), 0))
    pts = [Vector((x, y, z)), Vector((x, y, z + 0.03)) + e * 0.07, Vector((x, y, z - drop * 0.45)) + e * 0.12, Vector((x, y, z - drop)) + e * 0.10]
    add(tube(pts, 0.006, mat, 3, 5))
    side = Vector((-e.y, e.x, 0))
    path, rows = catmull(pts, 5), []
    for i in range(n):
        p = path[2 + int((len(path) - 3) * i / n)]
        s = 1 if i % 2 else -1
        rows.append(leaf_blade(p, side * s + e * 0.5 + Vector((0, 0, rng.uniform(-0.3, 0.2))), rng.uniform(0.07, 0.10), 0.055, 0.02))
    blades(rows, mat)


def shrub(x, y, z, r, trunk_h=0.0, n=160, seed=0, fruit=None, squash=0.85):
    """Arbust o arbret podat en bola: fulles lluents que segueixen la massa, amb fruita si es vol."""
    rng = Random(seed)
    c = Vector((x, y, z + trunk_h + r * squash * 0.8))
    if trunk_h:
        trunk([(x, y, z - 0.05), (x + r * 0.06, y, z + trunk_h * 0.6), (c.x, c.y, c.z)], [r * 0.13, r * 0.09, r * 0.05], "MAT_BarkDead", 8, 0.1, seed, 3)
    heart = ball(r * 0.72, c, LEAF, (1, 1, squash), 10)
    for v in heart.data.vertices:
        v.co *= rng.uniform(0.86, 1.06)
    groups = {LEAF: [], LEAF_LIGHT: []}
    for i in range(n):
        v = Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.gauss(0, 1))).normalized()
        p = c + Vector((v.x, v.y, v.z * squash)) * r * rng.uniform(0.60, 0.86)
        out = v * 0.5 + Vector((rng.uniform(-0.7, 0.7), rng.uniform(-0.7, 0.7), rng.uniform(-0.7, 0.4)))
        groups[LEAF if i % 2 else LEAF_LIGHT].append(leaf_blade(p, out, r * rng.uniform(0.30, 0.46), r * rng.uniform(0.17, 0.24), 0.02, v + Vector((0, 0, 0.3))))
    for m, rows in groups.items():
        blades(rows, m)
    for i in range(9 if fruit else 0):
        a, k = i * 2.39996, rng.uniform(-0.5, 0.6)
        q = (1 - k * k) ** 0.5
        ball(r * 0.085, c + Vector((q * cos(a), q * sin(a), k * squash)) * r * 0.70, fruit, segs=8)


def long_oct(lx, ly, cut):
    """Contorn d'un rectangle amb les cantonades tallades, centrat a l'origen."""
    a, b = lx / 2, ly / 2
    return [(-a + cut, -b), (a - cut, -b), (a, -b + cut), (a, b - cut), (a - cut, b), (-a + cut, b), (-a, b - cut), (-a, -b + cut)]


def open_book(x, y, z, w=0.34, d=0.24, tilt=0.35, cover=BANNER, seed=0):
    """Llibre obert sobre un faristol, amb una làmina de geometria i ratlles sense text."""
    with group((x, y, z), (tilt, 0, 0)):
        add(L.box((w + 0.02, d + 0.02, 0.008), (0, 0, 0.004), mat_name=cover, bevel=0.0))
        for s in (-1, 1):
            rows = []
            for t in (0.0, 0.12, 0.35, 0.7, 1.0):
                h = 0.012 + 0.030 * (1 - t) ** 0.8 * (1.0 if t > 0.05 else 0.55)
                rows.append([(s * t * w / 2, -d / 2, 0.007), (s * t * w / 2, d / 2, 0.007), (s * t * w / 2, d / 2, 0.007 + h), (s * t * w / 2, -d / 2, 0.007 + h)])
            L._shade(add(loft(rows, "Pagines", "MAT_FnPaper")), 60.0)
        with group((-w * 0.27, 0, 0.0335), (0, -0.08, 0)):
            star_top(0, 0, 0, w * 0.15, TURQ, 0.002, 0.006)
            star_top(0, 0, 0, w * 0.08, BRASS, 0.004, 0.004)
        with group((w * 0.27, 0, 0.0335), (0, 0.08, 0)):
            for i in range(6):
                add(L.box((w * (0.36 if i < 5 else 0.2), 0.006, 0.004), (0, d * (0.34 - 0.13 * i), 0.0), mat_name="MAT_Charcoal", bevel=0.0))


# --- Drons -------------------------------------------------------------------------

def rotor(x, y, z, r, duct=IVORY, blades_=5, depth=0.09):
    """Hèlix carenada: anell de ceràmica amb llavi de llautó i pales en fulla."""
    d = depth
    prof = [(r, d * 0.5), (r * 1.10, d * 0.42), (r * 1.17, d * 0.05), (r * 1.10, -d * 0.45), (r * 1.01, -d * 0.5)]
    hoop(prof, duct, 20, lambda p: p + Vector((x, y, z)))
    ring(r * 1.03, r * 0.045, (x, y, z + d * 0.5), BRASS, a=20, b=4)
    turn([(0, -d * 0.45), (r * 0.10, -d * 0.35), (r * 0.17, 0), (r * 0.12, d * 0.40), (0, d * 0.70)], BRASS, (x, y, z), segs=8)
    for i in range(blades_):
        a = tau * i / blades_
        e, g = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        c = Vector((x, y, z))
        rows = []
        for t, w, tw in ((0.12, 0.05, 0.5), (0.45, 0.17, 0.35), (0.75, 0.16, 0.22), (0.97, 0.05, 0.1)):
            p, q = c + e * r * t, (g + Vector((0, 0, tw))).normalized() * r * w
            up = Vector((0, 0, r * 0.012))
            rows.append([p - q - up, p + q - up, p + q + up, p - q + up])
        add(loft(rows, "Pala", BRASS))
    for i in range(3):
        a = tau * i / 3 + 0.4
        add(bar3((x, y, z - d * 0.34), (x + r * 1.03 * cos(a), y + r * 1.03 * sin(a), z - d * 0.34), r * 0.05, r * 0.04, BRASS, 0.0))


def drone_water(loc=(0, 0, 0), yaw=0.0):
    """Dron de reg: àmfora de ceràmica amb dipòsit de vidre, quatre hèlixs i carxofa de llautó. 1,5 m d'ample."""
    with group(loc, (0, 0, yaw)):
        turn([(0, 0.24), (0.07, 0.25), (0.13, 0.31), (0.215, 0.43), (0.235, 0.52), (0.20, 0.61), (0, 0.61)], IVORY, segs=18, smooth=2)
        turn([(0.05, 0.300), (0.135, 0.302), (0.178, 0.365), (0.05, 0.365)], TURQ, segs=20)
        for r, z, t in ((0.182, 0.367, 0.012), (0.238, 0.52, 0.014), (0.200, 0.61, 0.016)):
            ring(r, t, (0, 0, z), BRASS, a=20, b=5)
        for i in range(8):
            a = tau * i / 8
            with group((0.228 * cos(a), 0.228 * sin(a), 0.455), (0, 0, a + pi / 2)):
                star_plate("s", 0, -0.012, 0, 0.034, 0.02, BRASS)
        # Dipòsit de vidre amb l'aigua a la vista
        turn([(0, 0.60), (0.175, 0.60), (0.178, 0.66), (0.150, 0.735), (0, 0.735)], WATER, segs=16)
        glass_shell([(0.190, 0.60), (0.196, 0.66), (0.165, 0.76), (0.09, 0.825), (0.0, 0.850)], segs=16)
        for i in range(4):
            a = pi / 2 * i
            add(tube([(0.200 * cos(a), 0.200 * sin(a), 0.61), (0.200 * cos(a), 0.200 * sin(a), 0.68), (0.10 * cos(a), 0.10 * sin(a), 0.83), (0, 0, 0.855)], 0.007, BRASS, 3, 5))
        turn([(0, 0), (0.045, 0), (0.05, 0.02), (0.015, 0.04), (0.028, 0.065), (0.010, 0.09), (0, 0.13)], BRASS, (0, 0, 0.845), segs=10)
        for i in range(4):
            a = pi / 4 + pi / 2 * i
            e = Vector((cos(a), sin(a), 0))
            for q in (-0.05, 0.05):
                g = Vector((-e.y, e.x, 0)) * q
                add(tube([e * 0.19 + g + Vector((0, 0, 0.50)), e * 0.30 + g * 0.7 + Vector((0, 0, 0.60)), e * 0.335 + g * 0.9 + Vector((0, 0, 0.625))], 0.014, BRASS, 3, 6, 0.011))
            rotor(*(e * 0.60 + Vector((0, 0, 0.63))), 0.235)
            # Potes: baixen de la panxa i acaben en botó
            add(tube([e * 0.18 + Vector((0, 0, 0.42)), e * 0.33 + Vector((0, 0, 0.33)), e * 0.36 + Vector((0, 0, 0.12)), e * 0.38 + Vector((0, 0, 0.015))], 0.012, BRASS, 3, 6, 0.008))
            ball(0.022, tuple(e * 0.38 + Vector((0, 0, 0.018))), IVORY, (1, 1, 0.8), 8)
        # Carxofa
        turn([(0, 0.13), (0.085, 0.14), (0.095, 0.155), (0.05, 0.19), (0.025, 0.215), (0.030, 0.27), (0, 0.27)], BRASS, segs=12)
        for i in range(8):
            a = tau * i / 8
            add(tube([(0.07 * cos(a), 0.07 * sin(a), 0.165), (0.13 * cos(a), 0.13 * sin(a), 0.17), (0.155 * cos(a), 0.155 * sin(a), 0.125)], 0.009, BRASS, 2, 4, 0.006))


def drone_watch(loc=(0, 0, 0), yaw=0.0):
    """Dron de vigilància: esfera de ceràmica amb un ull d'estel, penjada d'una corona de pales. 0,9 m d'ample."""
    with group(loc, (0, 0, yaw)):
        z, zr = 0.44, 0.565
        ball(0.19, (0, 0, z), IVORY, segs=24)
        turn([(0.150, 0.0), (0.152, 0.030), (0.120, 0.085), (0.065, 0.118), (0, 0.125)], TURQ, (0, 0, zr), segs=20)
        for i in range(8):
            a = tau * (i + 0.5) / 8
            add(tube([(q * cos(a), q * sin(a), zr + k) for q, k in ((0.155, 0.02), (0.123, 0.087), (0.067, 0.121), (0.01, 0.128))], 0.005, BRASS, 2, 4))
        turn([(0, 0), (0.04, 0), (0.012, 0.025), (0.024, 0.05), (0.007, 0.075), (0, 0.12)], BRASS, (0, 0, zr + 0.12), segs=10)
        # Ull: iris de llum turquesa dins d'un estel de llautó
        with group((0, -0.152, z - 0.015), (0.16, 0, 0)):
            turn([(0, -0.03), (0.118, -0.03), (0.122, 0.010), (0.106, 0.034), (0, 0.034)], BRASS, (0, 0, 0), (pi / 2, 0, 0), 24)
            star_plate("s", 0, 0.028, 0, 0.104, 0.012, MARBLE)
            turn([(0, 0.03), (0.070, 0.03), (0.062, 0.052), (0.036, 0.068), (0, 0.074)], "MAT_Charcoal", (0, 0, 0), (pi / 2, 0, 0), 20)
            turn([(0.028, 0.060), (0.050, 0.054), (0.051, 0.065), (0.030, 0.076)], COOL, (0, 0, 0), (pi / 2, 0, 0), 20)
            turn([(0, 0.07), (0.027, 0.07), (0.022, 0.084), (0, 0.090)], "MAT_Charcoal", (0, 0, 0), (pi / 2, 0, 0), 14)
        for i in range(1, 6):
            a = -pi / 2 + tau * i / 6
            with group((0.183 * cos(a), 0.183 * sin(a), z - 0.02), (0, 0, a + pi / 2)):
                star_plate("s", 0, -0.010, 0, 0.050, 0.020, BRASS)
        # Corona: el dron vola amb l'anell que gira
        for i in range(16):
            a = tau * i / 16
            e, g = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
            rows = []
            for r, w, tw in ((0.140, 0.012, 0.9), (0.24, 0.034, 0.6), (0.33, 0.030, 0.4), (0.402, 0.012, 0.25)):
                p, q = Vector((0, 0, zr)) + e * r + g * (r - 0.14) * 0.35, (g + Vector((0, 0, tw))).normalized() * w
                t = Vector((0, 0, 0.0025))
                rows.append([p - q - t, p + q - t, p + q + t, p - q + t])
            add(loft(rows, "Pala", BRASS))
        hoop([(0.405, zr + 0.030), (0.428, zr + 0.030), (0.442, zr), (0.428, zr - 0.030), (0.405, zr - 0.030)], IVORY, 32)
        for s in (-1, 1):
            ring(0.417, 0.009, (0, 0, zr + s * 0.031), BRASS, a=32, b=5)
        for i in range(8):
            a = tau * (i + 0.5) / 8
            with group((0.436 * cos(a), 0.436 * sin(a), zr), (0, 0, a + pi / 2)):
                star_plate("s", 0, -0.006, 0, 0.026, 0.014, TURQ if i % 2 else WARM)
        # Contrapès i tres potes fines
        turn([(0, 0.10), (0.012, 0.11), (0.030, 0.15), (0.014, 0.185), (0.075, 0.235), (0.11, 0.285), (0, 0.29)], BRASS, segs=14)
        for i in range(3):
            a = pi / 2 + tau * i / 3
            add(tube([(0.09 * cos(a), 0.09 * sin(a), 0.275), (0.21 * cos(a), 0.21 * sin(a), 0.23), (0.24 * cos(a), 0.24 * sin(a), 0.10), (0.27 * cos(a), 0.27 * sin(a), 0.012)], 0.009, BRASS, 3, 6, 0.006))
            ball(0.016, (0.27 * cos(a), 0.27 * sin(a), 0.014), BRASS, segs=8)


# --- Barri dels humans ----------------------------------------------------------------

def tile_band(face, u0, u1, o, h=0.90, z0=0.0):
    """Sòcol de rajola llisa amb una sola filada de color a dalt: igual a totes les cases."""
    f(face, (u0 + u1) / 2, o + 0.010, z0 + h / 2, u1 - u0, 0.020, h, GLAZED, 0.0)
    f(face, (u0 + u1) / 2, o + 0.014, z0 + h + 0.045, u1 - u0, 0.028, 0.09, LINE, 0.0)
    f(face, (u0 + u1) / 2, o + 0.016, z0 + 0.06, u1 - u0, 0.032, 0.12, PLAIN, 0.0)


def lime_window(face, hole, o, cols=2, rows=2, depth=0.20, grid=False):
    """Finestra de fusta clara sense porticons ni cortina: no se'n pot tancar cap."""
    u, z, w, h = hole
    window(P, face, u, z, w, h, o - depth, GLASS, PALE, cols, rows, None)
    f(face, u, o + 0.02, z - h / 2 - 0.035, w + 0.20, 0.16, 0.07, PLAIN, 0.01)
    f(face, u, o + 0.012, z + h / 2 + 0.07, w + 0.24, 0.05, 0.14, PALE, 0.008)


def lime_door(face, u, o, w=1.05, h=2.15, z0=0.0, depth=0.22):
    """Porta de taulons de fusta clara amb llinda i graó; ancora `door`."""
    f(face, u, o - depth - 0.05, z0 + h / 2, w, 0.03, h, DARK, 0.0)
    leaf(face, u, o - depth, z0, w - 0.02, h - 0.01, PALE, "taulons", BRASS)
    f(face, u, o + 0.012, z0 + h + 0.09, w + 0.34, 0.06, 0.18, PALE, 0.008)
    f(face, u, o + 0.05, z0 + 0.03, w + 0.30, 0.50, 0.06, PLAIN, 0.01)
    anchor("door", place(face, u, o, z0), {"s": 0, "e": 90, "n": 180, "w": -90}[face], w, h)


def lamp_box(face, u, o, z):
    """Fanal de paret de fusta i vidre, igual a tot el barri."""
    f(face, u, o + 0.10, z + 0.24, 0.05, 0.24, 0.05, PALE, 0.0)
    c = place(face, u, o + 0.17, z)
    turn([(0, 0), (0.085, 0), (0.11, 0.20), (0, 0.20)], WARM, c, (0, 0, pi / 4), 4, 20)
    turn([(0, 0.20), (0.15, 0.20), (0.13, 0.235), (0, 0.27)], PALE, c, (0, 0, pi / 4), 4, 20)
    turn([(0, -0.03), (0.10, -0.03), (0.10, 0.0), (0, 0.0)], PALE, c, (0, 0, pi / 4), 4, 20)
    anchor("light", place(face, u, o + 0.35, z))


def post(x, y, z0, z1, w=0.14, collide=True):
    """Peu dret de fusta clara amb sabata i dau de rajola."""
    f("s", x, -y, z0 + 0.10, w + 0.12, w + 0.12, 0.20, PLAIN, 0.01)
    f("s", x, -y, (z0 + z1) / 2, w, w, z1 - z0, PALE, 0.012)
    if collide:
        solid((w + 0.06, w + 0.06, z1 - z0), (x, y, (z0 + z1) / 2))


def drain(face, u, o, z1):
    """Baixant de ceràmica amb abraçadores de fusta (el de `downpipe()` les porta rovellades)."""
    add(L.cylinder(0.045, z1 - 0.05, place(face, u, o + 0.07, (z1 + 0.05) / 2), mat_name=GLAZED, segments=8))
    for k in range(4):
        f(face, u, o + 0.05, 0.5 + (z1 - 0.8) * k / 3, 0.13, 0.13, 0.05, PALE, 0.0)


def basket(x, y, z, r=0.17, h=0.20, fill=None):
    """Cistell de vímet, tots de la mateixa mida."""
    turn([(0, 0), (r * 0.78, 0), (r, h), (r * 1.06, h), (r * 1.06, h * 1.10), (r * 0.94, h * 1.10), (r * 0.90, h * 0.80), (0, h * 0.80)], "MAT_KcThatch", (x, y, z), segs=12)
    if fill:
        for i in range(5):
            a = tau * i / 5
            ball(r * 0.36, (x + r * 0.48 * cos(a), y + r * 0.48 * sin(a), z + h * 0.98), fill, (1, 1, 0.8), 8)
        ball(r * 0.38, (x, y, z + h * 1.14), fill, (1, 1, 0.8), 8)


def number_tile(face, u, o, z, words, h=0.13):
    """Rajola amb el número de la casa o el nom del servei."""
    w = h * 0.80 * len(words) + h * 1.1
    f(face, u, o + 0.012, z, w + 0.05, 0.024, h * 2.0 + 0.05, LINE, 0.003)
    f(face, u, o + 0.020, z, w, 0.028, h * 2.0, "MAT_KcGlazeWhite", 0.003)
    yaw = {"s": 0, "e": pi / 2, "n": pi, "w": -pi / 2}[face]
    text(words, place(face, u, o + 0.038, z - h / 2), h, "MAT_KcSignBlue", 0.010, (pi / 2, 0, yaw), res=1)


def plant_pot(x, y, z=0.0, r=0.16, seed=0, h=0.42):
    """Test de fang viu, regat: tots iguals."""
    pot(x, y, z, r, False)
    tuft(x, y, z + r * 1.3, r * 1.9, h, 16, seed)
