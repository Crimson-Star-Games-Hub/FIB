"""Elements compartits del kit de Barcelona: parets corbes, forja, tribunes, trencadís i banderes d'illa.

**Quadrícula de l'Eixample.** Totes les façanes fan 4 m de fons (mitja casa): una de davant i
`BCN_FacanaDarrere` d'esquena fan una casa de 8 m. Planta baixa de 4,8 m i cinc plantes de 3,2 m:
el terrat és a 20,8 m (`TOP`) i l'ampit arriba a 21,7 m (`CAP`).

**Xamfrà.** És un triangle rectangle de catets de 8 m amb la hipotenusa (11,31 m) al davant: ocupa
el quadrat de 8 × 8 m de la cantonada d'illa, tallat en diagonal. Poseu-lo al centre d'aquell
quadrat girat 45° i cada catet queda enrasat amb la mitgera de la primera casa de cada carrer.
"""
from ciutats_parts import *  # noqa: F401,F403
from ciutats_parts import L
from kit_militar import Line, sack_row
from kit_natura import blades, leaf_blade, trunk  # noqa: F401
import bmesh

MONT, FERRO, TREN = "MAT_KcStoneMontjuic", "MAT_KcBcnIron", "MAT_KcTrencadis"
PALE, BRICK, RUIN = "MAT_KcLimestone", "MAT_KcBrickIndustrial", "MAT_RuinBrick"
CREAM, OCHRE, ROSE = "MAT_KcStuccoCream", "MAT_KcStuccoOchre", "MAT_KcStuccoRose"
PLANK, PLANKG, SHEET, ROPE = "MAT_KcPlanks", "MAT_KcPlanksGrey", "MAT_KcCorrugatedRust", "MAT_MooringRope"
BLIND, DARKG = "MAT_KcMetalGreen", "MAT_GlassDirty"
PB, FL, N, TOP, CAP = 4.8, 3.2, 5, 20.8, 21.7
DEPTH = 4.0                    # fons d'una façana-mòdul
CH = 8 * 2 ** 0.5              # ample del xamfrà
WHITE, RED, BLACK, TEAL, OCRE, GREEN, LILA, BLUE = ("MAT_KcClothWhite", "MAT_KcCapoteRed", "MAT_KcClothBlack", "MAT_KcTecBanner",
                                                    "MAT_KcTarpOrange", "MAT_KcScoStripeGreen", "MAT_KcClothPurple", "MAT_KcTarpBlue")
SAND = "MAT_KcClothSand"
# Banderes d'illa, només colors: trossos (a0, a1, b0, b1, tela) en fraccions d'ample i d'alt.
FLAGS = {
    "forn": [(0, 1, 0, .34, OCRE), (0, 1, .34, .66, WHITE), (0, 1, .66, 1, OCRE)],
    "aigua": [(0, .5, 0, .5, BLUE), (.5, 1, 0, .5, WHITE), (0, .5, .5, 1, WHITE), (.5, 1, .5, 1, BLUE)],
    "hort": [(0, .30, 0, 1, GREEN), (.30, .70, 0, 1, SAND), (.70, 1, 0, 1, GREEN)],
    "metro": [(0, 1, 0, .5, RED), (0, 1, .5, 1, BLACK)],
    "lila": [(0, .38, 0, 1, LILA), (.38, 1, 0, .5, WHITE), (.38, 1, .5, 1, LILA)],
    "verd": [(0, 1, 0, .25, TEAL), (0, 1, .25, .5, SAND), (0, 1, .5, .75, TEAL), (0, 1, .75, 1, SAND)],
}


# --- Geometria base ------------------------------------------------------------

def signboard(face, u, o, z, w, h, words, board="MAT_KcSignGreen", ink="MAT_KcSignWhite", size=None):
    """Rètol de façana: taula, vora i lletres de volum."""
    f(face, u, o + 0.04, z, w, 0.07, h, board, 0.0)
    boxes(face, [(u, o + 0.05, z + t * (h / 2 - 0.02), w + 0.04, 0.10, 0.045) for t in (-1, 1)], board)
    size = size or h * 0.48
    text(words, place(face, u, o + 0.085, z - size / 2), size, ink, 0.03, (pi / 2, 0, {"s": 0, "e": pi / 2, "n": pi, "w": -pi / 2}[face]), res=1)


def bars(items, w, mat, d=None, ref=(0, 0, 1), caps=False, shade=30.0, taper=None, sides=4):
    """Moltes barres en una sola malla. `items`: polilínies, o (polilínia, ref); `d` és el gruix cap a `ref`.

    `sides=3` les fa triangulars, per als barrots prims que es repeteixen molt."""
    bm, d = bmesh.new(), d or w
    sect = ((-1, -1), (1, -1), (1, 1), (-1, 1)) if sides == 4 else ((-0.8, -1), (1, 0), (-0.8, 1))
    for item in items:
        pts, r = item if isinstance(item, tuple) and isinstance(item[0], list) else (item, ref)
        pts, r = [Vector(p) for p in pts], Vector(r)
        prev, last = None, None
        for i, p in enumerate(pts):
            t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
            a = r - t * r.dot(t)
            if a.length < 0.08:
                a = (last - t * last.dot(t)) if last else t.orthogonal()
            a.normalize()
            last = a
            b = t.cross(a)
            k = 1.0 if taper is None else 1.0 + (taper - 1.0) * i / (len(pts) - 1)
            ring_ = [bm.verts.new(p + a * d * k * sa / 2 + b * w * k * sb / 2) for sa, sb in sect]
            if prev:
                for j in range(sides):
                    bm.faces.new((prev[j], prev[(j + 1) % sides], ring_[(j + 1) % sides], ring_[j]))
            elif caps:
                bm.faces.new(ring_)
            prev = ring_
        if caps:
            bm.faces.new(prev)
    obj = new_object(bm, "Barres", mat)
    L._shade(obj, shade)
    return add(obj)


def boxes(face, rows, mat):
    """Moltes caixes [(u, o, z, su, so, sz)] en una sola malla, sense bisell."""
    bm = bmesh.new()
    for u, o, z, su, so, sz in rows:
        v = [bm.verts.new(place(face, u + a * su / 2, o + b * so / 2, z + c * sz / 2)) for c in (-1, 1) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        for q in ((0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
            bm.faces.new([v[k] for k in q])
    obj = new_object(bm, "Caixes", mat)
    L._shade(obj, 30.0)
    return add(obj)


def grid(lo, hi, step, marks=(), near=0.14):
    """Línies de `lo` a `hi` cada `step`, que passen per `marks` i no hi deixen cel·les primes."""
    n = max(1, round((hi - lo) / step))
    keep = sorted({round(m, 4) for m in marks if lo < m < hi} | {round(lo, 4), round(hi, 4)})
    return sorted(keep + [v for v in (round(lo + (hi - lo) * i / n, 4) for i in range(1, n)) if all(abs(v - k) > near for k in keep)])


def skin(fn, us, zs, holes, depth, mat, back=False, closed=False, shade=42.0):
    """Paret corba: `fn(u, z, o)` dona el punt a `o` metres enfora. `holes`: [(u0, u1, z0, z1)] amb brancals de `depth`.

    No la feu dins d'un `group()` girat: el sentit de les cares no hi giraria."""
    bm, seen = bmesh.new(), {}
    n = len(us) - 1

    def at(i, k, o):
        i = i % n if closed else i
        if (i, k, o) not in seen:
            seen[(i, k, o)] = bm.verts.new(fn(us[i], zs[k], o))
        return seen[(i, k, o)]
    solid_cells = {(i, k) for i in range(n) for k in range(len(zs) - 1)
                   if not any(a < (us[i] + us[i + 1]) / 2 < b and c < (zs[k] + zs[k + 1]) / 2 < d for a, b, c, d in holes)}
    for i, k in solid_cells:
        bm.faces.new((at(i, k, 0), at(i + 1, k, 0), at(i + 1, k + 1, 0), at(i, k + 1, 0)))
        if back:
            bm.faces.new((at(i, k, -depth), at(i, k + 1, -depth), at(i + 1, k + 1, -depth), at(i + 1, k, -depth)))
        for near, p, q, rim in (((i - 1, k), (i, k + 1), (i, k), i == 0 and not closed), ((i + 1, k), (i + 1, k), (i + 1, k + 1), i == n - 1 and not closed),
                                ((i, k - 1), (i, k), (i + 1, k), k == 0), ((i, k + 1), (i + 1, k + 1), (i, k + 1), k == len(zs) - 2)):
            wrap = ((near[0] % n) if closed else near[0], near[1])
            if wrap not in solid_cells and (back or not rim):
                bm.faces.new((at(*p, 0), at(*p, -depth), at(*q, -depth), at(*q, 0)))
    # La malla és oberta: sense `FACING`, en unir les peces Blender la podria girar del revés
    side = bm.faces.layers.float_vector.new(L.FACING)
    for q in bm.faces:
        q.normal_update()
        q[side] = q.normal
    mesh = bpy.data.meshes.new("Pell")
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("Pell", mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    L._shade(obj, shade)
    return add(obj)


def pane(fn, hole, o, cols=2, rows=1, frame=JOINERY, glass=GLASS, bar_=0.07, nu=3):
    """Vidre i marc que segueixen una paret corba, a `o` metres de la cara."""
    a, b, c, d = hole
    us = [a + (b - a) * i / nu for i in range(nu + 1)]
    add(loft([[fn(u, c, o), fn(u, c, o - 0.03), fn(u, d, o - 0.03), fn(u, d, o)] for u in us], "Vidre", glass))
    e, g = bar_ / 2, o + 0.03
    items = [([fn(u, z, g) for u in us], fn((a + b) / 2, z, 1) - fn((a + b) / 2, z, 0)) for z in [c + e, d - e] + [c + (d - c) * r / rows for r in range(1, rows)]]
    items += [([fn(u, c, g), fn(u, d, g)], fn(u, c, 1) - fn(u, c, 0)) for u in [a + e, b - e] + [a + (b - a) * i / cols for i in range(1, cols)]]
    bars(items, bar_, frame, 0.06)


def soft_corners(fn, holes, r, depth, mat, low=False, n=3):
    """Arrodoneix les cantonades de dalt (i de baix amb `low`) dels forats d'una paret corba."""
    bm = bmesh.new()
    for a, b, c, d in holes:
        rr = min(r, (b - a) / 2 - 0.01)
        for u, s in ((a, 1), (b, -1)):
            for z, t in ((d, -1), (c, 1)) if low else ((d, -1),):
                arc = [(u, z)] + [(u + s * rr * (1 - sin(pi / 2 * i / n)), z + t * rr * (1 - cos(pi / 2 * i / n))) for i in range(n + 1)]
                rows = [[bm.verts.new(fn(p, q, o)) for p, q in arc] for o in (0.0, -depth)]
                m = len(arc)
                for f_ in rows:
                    bm.faces.new(f_)
                for i in range(1, m - 1):
                    bm.faces.new((rows[0][i], rows[0][i + 1], rows[1][i + 1], rows[1][i]))
    obj = new_object(bm, "Racons", mat)
    L._shade(obj, 40.0)
    return add(obj)


def curl(cx, cz, r, a0, turns, side=1, n=10, shrink=0.80):
    """Punts (u, z) d'una voluta que s'enrotlla cap al centre."""
    return [(cx + r * (1 - shrink * i / n) * cos(a0 + side * tau * turns * i / n), cz + r * (1 - shrink * i / n) * sin(a0 + side * tau * turns * i / n)) for i in range(n + 1)]


def catenary(w, h, n=16, sharp=2.0):
    """Arc parabòlic de peu a peu: [(u, z)] de dreta a esquerra; `sharp` més gran, més quadrat."""
    out = []
    for i in range(n + 1):
        s = cos(pi * i / n)
        out.append((w / 2 * s, h * (1 - abs(s) ** sharp)))
    return out


# --- Forja -------------------------------------------------------------------------

def forja(path, z, h=1.0, gap=0.15, mat=FERRO, belly=0.0, motif="c", every=0.62, posts=True):
    """Barana de forja sobre una polilínia [(x, y)], recorreguda amb l'enfora a la dreta.

    `belly` fa la panxa de barrots; `motif`: 'c' (volutes), 'o' (anelles), 'flor' o None.
    """
    pts = [Vector((*p, 0)) for p in path]
    segs, total = [], 0.0
    for a, b in zip(pts, pts[1:]):
        segs.append((total, (b - a).length, a, b))
        total += (b - a).length

    def at(s, o, dz):
        s = min(max(s, 0.0), total - 1e-6)
        for q, ln, a, b in segs:
            if s <= q + ln:
                d = (b - a) / ln
                p = a + d * (s - q)
                return Vector((p.x + d.y * o, p.y - d.x * o, z + dz)), Vector((d.y, -d.x, 0))
    n = max(2, round(total / gap))
    items = []
    band = h * 0.72 if motif else h
    for i in range(1, n):
        s = total * i / n
        prof = [(0.0, 0.07), (belly, h * 0.24), (0.0, band)] if belly else [(0.0, 0.07), (0.0, band)]
        items.append(([at(s, o, dz)[0] for o, dz in prof], at(s, 0, 0)[1]))
    bars(items, 0.021, mat, sides=3)
    rails = [([Vector((p.x, p.y, z + dz)) for p in pts], (0, 0, 1)) for dz in ([0.07, band] if motif else [0.07])]
    bars(rails, 0.030, mat, 0.022)
    bars([([Vector((p.x, p.y, z + h)) for p in pts], (0, 0, 1))], 0.065, mat, 0.045, caps=True)
    if posts:
        bars([[Vector((p.x, p.y, z - 0.03)), Vector((p.x, p.y, z + h))] for p in pts], 0.045, mat)
    if motif:
        m = max(1, round(total / every))
        mid, half = (band + h) / 2, (h - band) / 2
        items = []
        for i in range(m):
            c = total * (i + 0.5) / m
            nrm = at(c, 0, 0)[1]
            if motif == "o":
                lines = [[(half * 0.92 * cos(tau * j / 8), half * 0.92 * sin(tau * j / 8)) for j in range(9)]]
            else:
                q = total / m / 4
                lines = [curl(s * q * 0.95, 0, half * 0.90, pi / 2, 1.1, -s, 6, 0.70) for s in (-1, 1)]
                lines.append([(-q * 0.95, half * 0.9), (q * 0.95, half * 0.9)])
                if motif == "flor":
                    lines += [[(half * 0.55 * cos(a), half * 0.55 * sin(a)), (-half * 0.55 * cos(a), -half * 0.55 * sin(a))] for a in (0.0, pi / 3, 2 * pi / 3)]
            items += [([at(c + a, 0, mid + b)[0] for a, b in ln], nrm) for ln in lines]
        bars(items, 0.018, mat, 0.026, sides=3)


def ferro_balco(face, u, o, z, w, out=0.75, slab=MONT, belly=0.10, motif="c", h=1.0, gap=0.16, corbels=2, collide=True, mat=FERRO, every=0.62):
    """Balcó de l'Eixample: llosa motllurada sobre mènsules de voluta i barana de forja."""
    f(face, u, o + out / 2 - 0.03, z - 0.06, w, out + 0.06, 0.12, slab, 0.018 if belly else 0.0)
    f(face, u, o + out / 2 - 0.07, z - 0.155, w - 0.14, out - 0.06, 0.08, slab, 0.0)
    for i in range(corbels):
        x = u + (w - 0.55) * (i / max(1, corbels - 1) - 0.5)
        prof = [(-0.03, -0.62), (0.10, -0.60), (0.16, -0.44), (0.30, -0.33), (out * 0.78, -0.26), (out * 0.80, -0.18), (-0.03, -0.18)]
        add(loft([[place(face, x + d, o + a, z + b) for a, b in prof] for d in (-0.075, 0.075)], "Mensula", slab))
    a, e = w / 2 - 0.05, o + out - 0.06
    p = [place(face, u + q, r, 0)[:2] for q, r in ((-a, o), (-a, e), (a, e), (a, o))]
    if face in "nw":
        p.reverse()
    forja(p, z, h, gap, mat, belly, motif, every)
    if collide:
        solid((w, out, 1.2) if face in "sn" else (out, w, 1.2), place(face, u, o + out / 2, z + 0.4))


def balustrada(face, u0, u1, o, z, h=0.92, gap=0.27, mat=PALE, missing=(), t=0.26, piers=True):
    """Balustrada de pedra; `missing` són els números de balustre que falten."""
    f(face, (u0 + u1) / 2, o - t / 2, z + 0.06, u1 - u0, t, 0.12, mat, 0.0)
    f(face, (u0 + u1) / 2, o - t / 2, z + h - 0.05, u1 - u0, t + 0.06, 0.10, mat, 0.012)
    n = max(1, round((u1 - u0 - 0.5) / gap))
    for i in range(n):
        if i not in missing:
            x, y, _ = place(face, u0 + 0.25 + (u1 - u0 - 0.5) * (i + 0.5) / n, o - t / 2, 0)
            k = h - 0.22
            turn([(0.055, 0), (0.090, 0.34 * k), (0.042, 0.80 * k), (0.075, k)], mat, (x, y, z + 0.12), segs=4, angle=60)
    if piers:
        for u in (u0 + 0.14, u1 - 0.14):
            f(face, u, o - t / 2, z + h / 2, 0.28, t + 0.02, h - 0.02, mat, 0.0)


# --- Façanes de l'Eixample -------------------------------------------------------------

def half_house(w, back=BRICK, roof="MAT_RoofTile", front=0.45, badalot=None, seed=0, vents=True, h=TOP):
    """Tot el que hi ha darrere d'una façana de `w` metres: mitgeres, esquena, terrat i badalot. Fons, 4 m."""
    for s in (-1, 1):
        f("s", s * (w / 2 - 0.13), -(front + DEPTH) / 2, h / 2, 0.26, DEPTH - front + 0.02, h, back, 0.0)
        f("s", s * (w / 2 - 0.13), -(front + DEPTH) / 2, h + 0.27, 0.26, DEPTH - front, 0.56, back, 0.0)
        f("s", s * (w / 2 - 0.13), -(front + DEPTH) / 2, h + 0.575, 0.34, DEPTH - front, 0.06, PALE, 0.0)
    f("s", 0, -DEPTH + 0.12, h / 2, w - 0.50, 0.24, h - 0.01, back, 0.0)
    f("s", 0, -(front + DEPTH) / 2, h - 0.03, w - 0.50, DEPTH - front + 0.02, 0.16, roof, 0.0)
    solid((w, DEPTH, h), (0, DEPTH / 2, h / 2))
    if badalot is not None:
        x = badalot
        f("s", x, -2.55, h + 1.25, 2.2, 2.4, 2.5, CREAM, 0.02)
        f("s", x, -2.55, h + 2.55, 2.5, 2.7, 0.14, roof, 0.01)
        f("s", x + 0.3, -1.33, h + 1.05, 0.85, 0.06, 2.0, BLIND, 0.01)
        solid((2.2, 2.4, 2.6), (x, 2.55, h + 1.3))
    rng = Random(seed)
    for i in range(3 if vents else 0):
        x, y = rng.uniform(-w / 2 + 0.8, w / 2 - 0.8), rng.uniform(1.2, 3.4)
        if badalot is None or abs(x - badalot) > 1.6:
            k = rng.uniform(0.9, 1.5)
            f("s", x, -y, h + k / 2, 0.42, 0.42, k, back, 0.0)
            f("s", x, -y, h + k + 0.04, 0.54, 0.54, 0.07, PALE, 0.0)
            turn([(0.11, 0), (0.11, 0.30), (0.17, 0.32), (0, 0.44)], ROOF, (x, y, h + k + 0.06), segs=8)


def patch(face, u, o, z, w, h, seed=0, mat=RUIN, n=11, proud=0.008):
    """Clapa on ha caigut l'arrebossat: contorn irregular a ran de paret."""
    rng = Random(seed)
    pts = []
    for i in range(n):
        a, k = tau * i / n, rng.uniform(0.62, 1.0)
        pts.append((u + w / 2 * k * cos(a), z + h / 2 * k * sin(a)))
    add(flat(face, pts, o - 0.03, o + proud, mat, "Clapa"))


def carreus(face, u, o, z0, z1, side, mat=MONT, h=0.46, w=0.50, narrow=0.32, d=0.09):
    """Carreus de cantonada alternats en una sola malla sense bisell."""
    n = max(2, round((z1 - z0) / h))
    step = (z1 - z0) / n
    f(face, u + side * narrow / 2, o, (z0 + z1) / 2, narrow - 0.02, d - 0.02, z1 - z0, mat, 0.0)
    return boxes(face, [(u + side * w / 2, o + 0.01, z0 + step * (i + 0.5), w, d, step - 0.03) for i in range(0, n, 2)], mat)


def testos(rows, seed=0, live=0.5, clay="MAT_RoofTile"):
    """Testos lleugers [(x, y, z, radi)] amb planta seca o viva."""
    rng = Random(seed)
    dry, green = [], []
    for x, y, z, r in rows:
        turn([(r * 0.70, 0), (r * 1.02, r * 1.4), (r * 0.8, r * 1.4), (0, r * 1.25)], clay, (x, y, z), segs=7, angle=50)
        (green if rng.random() < live else dry).extend([(x + rng.gauss(0, r * 0.5), y + rng.gauss(0, r * 0.5), z + r * rng.uniform(1.4, 3.4)) for _ in range(11)] + [(x, y, z + r * 1.35)])
    if dry:
        foliage(dry, seed, (0.10, 0.20), mats=("MAT_KcDryLeaf",), droop=0.0)
    if green:
        foliage(green, seed + 1, (0.10, 0.20), mats=("MAT_KcLeafLight",), droop=0.05)


def cord_blind(face, u, o, z_top, w, h, out=0.0, rail=1.0, mat=BLIND, z0=0.0):
    """Persiana de cordill: penja de la llinda i, amb `out`, passa per sobre de la barana del balcó."""
    if out:
        prof = [(o + 0.05, z_top), (o + out * 0.55, z0 + rail + 0.55), (o + out + 0.03, z0 + rail + 0.06), (o + out + 0.05, z0 + rail - 0.05), (o + out + 0.05, z0 + rail - h)]
    else:
        prof = [(o + 0.03, z_top), (o + 0.03, z_top - h)]
    pts = []
    for (a, b), (c, d) in zip(prof, prof[1:]):
        m = max(1, round(((a - c) ** 2 + (b - d) ** 2) ** 0.5 / 0.22))
        pts += [(a + (c - a) * i / m, b + (d - b) * i / m) for i in range(m)]
    pts.append(prof[-1])
    ring_ = []
    for i, (a, b) in enumerate(pts):
        ring_.append((a + (0.014 if i % 2 else 0.0), b))
    ring_ += [(a - 0.012, b - 0.004) for a, b in reversed(pts)]
    obj = add(loft([[place(face, x, a, b) for a, b in ring_] for x in (u - w / 2, u + w / 2)], "Persiana", mat))
    L._shade(obj, 20.0)
    f(face, u, pts[-1][0], pts[-1][1], w, 0.08, 0.09, mat, 0.0)


def tribuna(face, plan, o, z, h, floors, mat=MONT, frame=JOINERY, glass=GLASS, top=True, tint="MAT_StainedAmber", panel=0.85, foot=0.9, posts=0.10):
    """Tribuna envidrada de `floors` plantes sobre un plànol poligonal [(u, enfora)], d'esquerra a dreta."""
    pts = [(a, o + b) for a, b in plan]
    mid = (pts[0][0] + pts[-1][0]) / 2

    def ring_(k, zz, g=0.0):
        out = []
        for a, b in pts:
            out.append(place(face, mid + (a - mid) * k + (g if a > mid + 0.01 else -g if a < mid - 0.01 else 0), o - 0.02 + (b - o) * k + (g if b > o + 0.05 else 0), zz))
        return out
    if foot:
        add(loft([ring_(k, z - foot * t) for k, t in ((0.20, 1.0), (0.42, 0.78), (0.62, 0.50), (0.92, 0.22), (1.0, 0.14), (1.0, 0.0))], "Repisa", mat))
    for i in range(floors):
        b = z + h * i
        add(loft([ring_(1, b - 0.02, q) for q in (0.05,)] + [ring_(1, b + 0.16, 0.05), ring_(1, b + 0.17, 0.0), ring_(1, b + panel, 0.0), ring_(1, b + panel + 0.01, 0.045), ring_(1, b + panel + 0.09, 0.045)], "Ampit", mat))
        add(loft([ring_(0.985, b + panel), ring_(0.985, b + h - 0.02)], "Vidre", glass))
        posts_, rails = [], []
        for (a, c), (a2, c2) in zip(pts, pts[1:]):
            ln = ((a2 - a) ** 2 + (c2 - c) ** 2) ** 0.5
            n = max(1, round(ln / 0.62))
            nrm = Vector(place(face, (c - c2) / ln * -1, (a2 - a) / ln, 0))
            for j in range(n + (1 if (a2, c2) == pts[-1] else 0)):
                q = (a + (a2 - a) * j / n, c + (c2 - c) * j / n)
                posts_.append(([Vector(place(face, *q, b + panel + 0.05)), Vector(place(face, *q, b + h - 0.02))], nrm))
            rails.append(([Vector(place(face, a, c, b + h - 0.78)), Vector(place(face, a2, c2, b + h - 0.78))], (0, 0, 1)))
            if tint and ln > 0.7:
                f_ = [(a + (a2 - a) * t, c + (c2 - c) * t) for t in (0.04, 0.96)]
                ox, oy = nrm.x * 0.012, nrm.y * 0.012
                quad = [Vector(place(face, *q, zz)) for zz in (b + h - 0.72, b + h - 0.12) for q in f_]
                add(loft([[quad[0] + Vector((ox, oy, 0)) * k, quad[1] + Vector((ox, oy, 0)) * k, quad[3] + Vector((ox, oy, 0)) * k, quad[2] + Vector((ox, oy, 0)) * k] for k in (0.0, 1.0)], "Vitrall", tint))
        bars(posts_, posts * 0.8, frame, posts)
        bars(rails, 0.09, frame, 0.07)
    t = z + h * floors
    add(loft([ring_(1, t - 0.12, 0.0), ring_(1, t - 0.10, 0.07), ring_(1, t + 0.04, 0.07), ring_(1, t + 0.06, 0.15), ring_(1, t + 0.16, 0.15)], "Cornisa", mat))
    if top:
        add(loft([ring_(1, t + 0.15, 0.10), ring_(0.80, t + 0.42), ring_(0.45, t + 0.62), ring_(0.05, t + 0.68)], "Coberta", ZINC))
    out = max(b for _, b in plan)
    w = pts[-1][0] - pts[0][0]
    solid((w, out, h * floors) if face in "sn" else (out, w, h * floors), place(face, mid, o + out / 2, z + h * floors / 2))


# --- Vida d'illa ------------------------------------------------------------------------

def island_flag(face, u, o, z, w, h, kind="forn", seed=0, wave=0.06, rod=IRON, torn=0.0):
    """Estendard amb els colors de l'illa, penjat d'una barra; `z` és el cap de dalt."""
    ph = Random(seed).uniform(0, tau)

    def fn(a, b):
        ragged = torn * h * (0.5 + 0.5 * sin(a * 31 + seed)) * b
        return place(face, u + (a - 0.5) * w, o + 0.06 + wave * b * (0.7 + 0.5 * sin(a * tau * 1.3 + ph)) * (1 + 0.3 * sin(b * 6 + ph)), z - h * b + ragged)
    patchwork(fn, w, h, kind)
    a, b = place(face, u - w / 2 - 0.12, o + 0.06, z), place(face, u + w / 2 + 0.12, o + 0.06, z)
    pipe([a, b], 0.024, rod, 0.0, 6)
    for s in (-1, 1):
        f(face, u + s * w * 0.36, o + 0.02, z, 0.04, 0.12, 0.05, rod, 0.0)


def patchwork(fn, w, h, kind, thick=0.010):
    for a0, a1, b0, b1, mat in FLAGS[kind]:
        sheet(lambda a, b: fn(a0 + (a1 - a0) * a, b0 + (b1 - b0) * b), max(2, round((a1 - a0) * w / 0.20)), max(2, round((b1 - b0) * h / 0.28)), thick, mat)


def island_pole(x, y, z, h, kind="forn", w=1.7, fh=1.1, yaw=0.0, seed=0, mat=STEEL):
    """Pal amb la bandera de l'illa voleiant."""
    add(L.cylinder(0.035, h, (x, y, z + h / 2), mat_name=mat, segments=8))
    ball(0.06, (x, y, z + h + 0.02), mat, segs=8)
    d, n, ph = Vector((cos(yaw), sin(yaw), 0)), Vector((-sin(yaw), cos(yaw), 0)), Random(seed).uniform(0, tau)
    patchwork(lambda a, b: Vector((x, y, z + h - 0.10 - fh * b - 0.20 * a * a)) + d * (0.03 + a * w * 0.96) + n * 0.14 * a * sin(a * 6.5 + b * 1.1 + ph), w, fh, kind)


def sacks(a, b, rows, z=0.0, seed=0, shrink=0.0):
    """Filades de sacs entre dos punts (x, y)."""
    sack_row(Random(seed), Line(a, b), rows, z, shrink=shrink)


def foliage(points, seed=0, size=(0.16, 0.30), mats=("MAT_KcLeaf", "MAT_KcLeafLight"), droop=0.05, up=0.3, width=0.5, spread=1.0):
    """Fulles soltes a cada punt [(x, y, z)]: enfiladisses, testos i horta."""
    rng = Random(seed)
    rows = {m: [] for m in mats}
    for p in points:
        d = Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.uniform(-0.5, 0.7) + up)) * spread
        if d.length > 0.01:
            ln = rng.uniform(*size)
            rows[mats[rng.randrange(len(mats))]].append(leaf_blade(Vector(p), d, ln, ln * width, droop, Vector((rng.uniform(-.4, .4), rng.uniform(-.4, .4), 1))))
    for m, r in rows.items():
        if r:
            blades(r, m)


def creeper(face, u, o, z0, z1, w, n=160, seed=0, mats=("MAT_KcLeaf", "MAT_KcLeafLight")):
    """Enfiladissa: troncs que pugen per la paret i una mata de fulles que s'hi agafa."""
    rng, pts = Random(seed), []
    for i in range(3):
        a = u + rng.uniform(-0.1, 0.1) * w
        line = [place(face, a + (rng.uniform(-0.5, 0.5) * w if k else 0) * k / 4, o + 0.03, z0 + (z1 - z0) * k / 4) for k in range(5)]
        add(tube(line, 0.035, "MAT_BarkDead", 1, 5, 0.012))
        pts += line
    where = []
    for _ in range(n):
        t = rng.random() ** 0.8
        where.append(place(face, u + rng.gauss(0, 0.30) * w * (0.35 + t), o + rng.uniform(0.03, 0.12), z0 + (z1 - z0) * t))
    foliage(where, seed, (0.14, 0.26), mats, 0.08, -0.1)
