"""Elements que es repeteixen al kit de Granada: tapial, guixeria, mocàrabs, sòcols, empedrat i jardí.

Mateixes convencions que `ciutats_parts`. Tot el que es repeteix molt (forats d'agulla,
carreus, còdols, llistons) es fa en una sola malla: gasta menys triangles i menys temps.
"""
from math import atan2

from mathutils import noise

from ciutats_parts import *  # noqa: F401,F403
from ciutats_parts import _closed_loft as closed_loft  # noqa: F401
from kit_natura import blades, leaf_blade, pad, trunk  # noqa: F401

TAP, LIME, YES, YESC = "MAT_KcTapial", "MAT_KcLimeClean", "MAT_KcYeseria", "MAT_KcYeseriaClean"
MARBLE, TURQ, WARM = "MAT_KcMarbleWhite", "MAT_KcGlazeTurquoise", "MAT_KcLampTecWarm"
T_STAR, T_LACE, T_WAVE = "MAT_KcNasridStar", "MAT_KcNasridLace", "MAT_KcNasridWave"
BRICK, RUBBLE, ALAB, COBBLE = "MAT_KcBrickAragon", "MAT_KcRubblework", "MAT_KcStoneAlabaster", "MAT_KcCobble"
WOOD, WOODDARK, WHITE_T, BLUE_T = "MAT_KcWoodPale", "MAT_KcPlanks", "MAT_KcGlazeWhite", "MAT_KcCabanyalPlainBlue"
BARK, LEAF, LEAF2, PINK = "MAT_BarkDead", "MAT_KcLeaf", "MAT_KcLeafLight", "MAT_KcCapotePink"
WATER, DOMEGLASS = "MAT_KcGlassWaterTank", "MAT_KcGlassDome"
PEBBLE_W, PEBBLE_B = "MAT_KcStoneAlabaster", "MAT_KcSlate"


# --- Malles agrupades -----------------------------------------------------------

def many(face, items, mat, front=1.0, shade=30.0):
    """Moltes caixes (u, o, z, su, so, sz) en una sola malla, sense la cara de darrere.

    `front` < 1 encongeix la cara de fora i fa un carreu encoixinat."""
    if not items:
        return None
    bm = bmesh.new()
    for u, o, z, su, so, sz in items:
        a, b = su / 2, sz / 2
        g = min(a, b) * (1.0 - front)
        back = [bm.verts.new(place(face, u + x, o - so / 2, z + y)) for x, y in ((-a, -b), (a, -b), (a, b), (-a, b))]
        fr = [bm.verts.new(place(face, u + x, o + so / 2, z + y)) for x, y in ((-a + g, -b + g), (a - g, -b + g), (a - g, b - g), (-a + g, b - g))]
        flip = face in "nw"
        for q in [fr] + [(back[i], back[(i + 1) % 4], fr[(i + 1) % 4], fr[i]) for i in range(4)]:
            bm.faces.new(tuple(reversed(q)) if flip else q)
    mesh = bpy.data.meshes.new("Grup")
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("Grup", mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    L._shade(obj, shade)
    return add(obj)


def rustic(face, u0, u1, o, z0, z1, h, w, depth, mat, holes=(), front=0.72, gap=0.02, bond=True):
    """Carreus encoixinats entre dues cotes, esquivant els forats (u, z, ample, alt)."""
    rows = max(1, round((z1 - z0) / h))
    cols = max(1, round((u1 - u0) / w))
    sh, sw = (z1 - z0) / rows, (u1 - u0) / cols
    items = []
    for r in range(rows):
        za, zb = z0 + sh * r, z0 + sh * (r + 1)
        cuts = [u0 + sw * i for i in range(cols + 1)] if not bond or r % 2 == 0 else [u0] + [u0 + sw * (i + 0.5) for i in range(cols)] + [u1]
        for a, b in zip(cuts, cuts[1:]):
            spans = [(a, b)]
            for hu, hz, hw, hh in holes:
                if zb > hz - hh / 2 + 0.01 and za < hz + hh / 2 - 0.01:
                    new = []
                    for p, q in spans:
                        if q <= hu - hw / 2 or p >= hu + hw / 2:
                            new.append((p, q))
                        else:
                            new += [(p, hu - hw / 2), (hu + hw / 2, q)]
                    spans = [(p, q) for p, q in new if q - p > 0.12]
            items += [((p + q) / 2, o + depth / 2 - 0.01, (za + zb) / 2, q - p - gap, depth + 0.02, sh - gap) for p, q in spans]
    return many(face, items, mat, front)


def quoin_bricks(face, u, o, z0, z1, side, mat=BRICK, h=0.76):
    """Cantonada de maó dentada, com les de les torres de tapial."""
    n = max(2, round((z1 - z0) / h))
    st = (z1 - z0) / n
    many(face, [(u + side * w / 2, o + 0.005, z0 + st * (i + 0.5), w, 0.05, st - 0.01) for i, w in ((i, 0.62 if i % 2 else 0.38) for i in range(n))], mat, 0.97)


# --- Arcs -----------------------------------------------------------------------

def shoe(zs, inner):
    """Centre i radi del cercle d'un arc de ferradura de `arc_curve`."""
    r = inner / 2 * 1.12
    return zs + r * sin(0.46), r


def voussoirs(face, u, zc, r0, r1, o, depth, n=17, a0=-0.46, mats=(ALAB, BRICK), gap=0.006):
    """Dovellatge radial de dos colors al voltant d'un arc de centre (u, zc)."""
    span = pi - 2 * a0
    for k in range(len(mats)):
        bm = bmesh.new()
        for i in range(k, n, len(mats)):
            t0, t1 = a0 + span * i / n + gap, a0 + span * (i + 1) / n - gap
            tm = (t0 + t1) / 2
            pts = [(r0, t0), (r0, tm), (r0, t1), (r1, t1), (r1, tm), (r1, t0)]
            rows = [[bm.verts.new(place(face, u + r * cos(t), oo, zc + r * sin(t))) for r, t in pts] for oo in (o - 0.03, o + depth)]
            bm.faces.new(rows[1])
            for j in range(6):
                bm.faces.new((rows[0][j], rows[0][(j + 1) % 6], rows[1][(j + 1) % 6], rows[1][j]))
        obj = new_object(bm, "Dovelles", mats[k])
        L._shade(obj, 30.0)
        add(obj)


def alfiz(face, u, o, z0, z1, w, bar_=0.09, depth=0.05, mat=YES):
    """Marc rectangular que enquadra un arc."""
    for s in (-1, 1):
        f(face, u + s * (w / 2 + bar_ / 2), o + depth / 2 - 0.01, (z0 + z1) / 2, bar_, depth + 0.02, z1 - z0, mat, 0.0)
    f(face, u, o + depth / 2 - 0.006, z1 + bar_ / 2 - 0.004, w + 2 * bar_, depth + 0.02, bar_, mat, 0.0)


def lace_arch(face, u, z, w, h, zs, kind, o0, o1, mat=YES, inner=None, n=18, band=0.07, bandmat=YESC, backs=True, proud=0.03):
    """Carcanyols calats amb rosca a les dues cares."""
    curve = arch_panel(face, u, z, w, h, zs, kind, o0, o1, mat, inner, n)
    arch_band(face, curve, o1, band, proud, bandmat)
    if backs:
        other = {"s": "n", "n": "s", "e": "w", "w": "e"}[face]
        arch_band(other, curve, -o0, band, proud, bandmat)
    return curve


def sebka(face, u, o, z, w, h, cell=0.30, bar_=0.028, depth=0.03, mat=YES, wave=0.22, tall=1.5):
    """Xarxa de rombes ondulats (sebka) centrada a (u, z). Es veu per les dues bandes si no hi ha paret."""
    ch = cell * tall
    for s in (-1, 1):
        bm = bmesh.new()
        oo = o + (0.006 if s > 0 else 0.0)
        n = int((w + h / tall) / cell) + 2
        for i in range(-n, n + 1):
            c = i * cell
            pts, steps = [], int(h / ch * 6) + 1
            if not wave:
                # Llistó recte: un sol tram retallat al marc
                za, zb = sorted(((-w / 2 - c) * tall * s, (w / 2 - c) * tall * s))
                za, zb = max(za, -h / 2), min(zb, h / 2)
                if zb - za < 0.05:
                    continue
                pts, steps = [(c + s * za / tall, za), (c + s * zb / tall, zb)], -1
            for k in range(steps + 1):
                dz = -h / 2 + h * k / steps
                du = c + s * dz / tall + s * wave * cell * 0.5 * sin(tau * (dz / ch * 1.0))
                pts.append((du, dz))
            for (a0, b0), (a1, b1) in zip(pts, pts[1:]):
                if max(abs(a0), abs(a1)) > w / 2 + 0.001:
                    continue
                d = Vector((a1 - a0, b1 - b0)).normalized() * bar_ / 2
                nx, nz = -d.y, d.x
                q = [(a0 + nx, b0 + nz), (a1 + nx, b1 + nz), (a1 - nx, b1 - nz), (a0 - nx, b0 - nz)]
                r0 = [bm.verts.new(place(face, u + a, oo, z + b)) for a, b in q]
                r1 = [bm.verts.new(place(face, u + a, oo + depth, z + b)) for a, b in q]
                bm.faces.new(r0)
                bm.faces.new(r1)
                bm.faces.new((r0[0], r0[1], r1[1], r1[0]))
                bm.faces.new((r0[2], r0[3], r1[3], r1[2]))
        if not bm.faces:
            bm.free()
            continue
        obj = new_object(bm, "Sebka", mat)
        L._shade(obj, 30.0)
        add(obj)


def small_column(x, y, z0, z1, r=0.06, mat=MARBLE, cap=YES, segs=8, box_=True, lite=False):
    """Columneta lleugera (uns 130 triangles) per als patis amb moltes columnes."""
    h, c = z1 - z0, 0.30
    prof = [(r * 1.7, 0.03), (r, 0.12), (r * 0.95, h - c - 0.05), (r * 1.4, h - c)] if lite else [(r * 1.7, 0), (r * 1.7, 0.05), (r * 1.2, 0.10), (r, 0.16), (r * 0.95, h - c - 0.06), (r * 1.35, h - c - 0.03), (r, h - c)]
    turn(prof, mat, (x, y, z0), segs=segs, angle=45)
    w0, w1 = r * 1.9, r * 3.6
    add(loft([[(x + sx * q / 2, y + sy * q / 2, z1 - c + z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for q, z in ((w0, 0), (w0 * 1.1, c * 0.38), (w1, c * 0.68), (w1, c))], "Capitell", cap))
    if box_:
        solid((max(0.2, r * 2), max(0.2, r * 2), h), (x, y, (z0 + z1) / 2))


# --- Guixeria, mocàrabs i sòcols ------------------------------------------------

def cells(sites, mat, h=0.22, drop=0.16):
    """Prismes de mocàrab en una malla. `sites`: [(punt, tangent, normal cap al buit, ample, fons)]."""
    bm = bmesh.new()
    for p, t, n, w, d in sites:
        p, t, n = Vector(p), Vector(t), Vector(n)
        rows = []
        for z, k in ((h, 1.0), (h * 0.45, 0.92), (0.0, 0.62), (-drop, 0.12)):
            c = d * 0.40
            rows.append([bm.verts.new(p + t * (a * w / 2 * k) + n * (c + (b * d - c) * k) + Vector((0, 0, z))) for a, b in ((-1, 0.42), (0, 1.0), (1, 0.42), (0, -0.05))])
        bm.faces.new(rows[0])
        bm.faces.new(rows[-1])
        for r0, r1 in zip(rows, rows[1:]):
            for i in range(4):
                bm.faces.new((r0[i], r0[(i + 1) % 4], r1[(i + 1) % 4], r1[i]))
    obj = new_object(bm, "Mocarabs", mat)
    L._shade(obj, 20.0)
    return add(obj)


def muqarnas_line(face, u0, u1, o, z, layers=3, w=0.24, d=0.13, h=0.17, mats=(YES, YESC)):
    """Cornisa de mocàrabs: filades que surten i pugen, amb els prismes al portell."""
    e, g = Vector(place(face, 1, 0, 0)), Vector(place(face, 0, 1, 0))
    for k in range(layers):
        n = max(1, round((u1 - u0) / w)) - (k % 2)
        st = (u1 - u0) / max(1, round((u1 - u0) / w))
        a = u0 + st * (0.5 + 0.5 * (k % 2))
        cells([(place(face, a + st * i, o + d * 0.62 * k, z + h * k), e, g, st * 0.98, d * 1.3) for i in range(n)], mats[k % len(mats)], h * 1.02, h * 0.75)
        f(face, (u0 + u1) / 2, o + d * 0.31 * k - 0.01, z + h * (k + 0.55), u1 - u0, d * 0.62 * k + 0.06, h * 0.92, mats[k % len(mats)], 0.0)


def facing(obj):
    """Fixa cap on miren les cares d'una làmina oberta: `join()` recalcula les normals i, sense això, les gira."""
    mesh = obj.data
    layer = mesh.attributes.new(L.FACING, "FLOAT_VECTOR", "FACE")
    for p in mesh.polygons:
        layer.data[p.index].vector = p.normal
    return obj


def muqarnas_dome(cx, cy, z, r, height, layers=8, n=24, mats=(YES, YESC), top=0.18, shell=None):
    """Interior d'una cúpula de mocàrabs: anells de prismes penjants que es tanquen cap amunt."""
    st = height / layers
    prev = r
    for k in range(layers):
        t0, t1 = k / layers, (k + 1) / layers
        r0 = r * cos(pi / 2 * t0 * 0.94) if k else r
        r1 = max(r * top, r * cos(pi / 2 * t1 * 0.94))
        m = n if k < layers * 0.55 else n // 2
        w = tau * r0 / m
        sites = []
        for i in range(m):
            a = tau * (i + 0.5 * (k % 2)) / m
            d = Vector((cos(a), sin(a), 0))
            sites.append((Vector((cx, cy, z + st * k)) + d * r0, (-d.y, d.x, 0), -d, w * 0.98, (r0 - r1) * 1.35 + 0.05))
        cells(sites, mats[k % len(mats)], st * 1.04, st * 0.62)
        # Closca que tapa els buits entre prismes
        ring_ = [(cos(tau * i / m), sin(tau * i / m)) for i in range(m)]
        bm = bmesh.new()
        lo = [bm.verts.new((cx + a * (r0 + 0.02), cy + b * (r0 + 0.02), z + st * k)) for a, b in ring_]
        hi = [bm.verts.new((cx + a * (r1 + 0.02), cy + b * (r1 + 0.02), z + st * (k + 1.0))) for a, b in ring_]
        for i in range(m):
            bm.faces.new((lo[(i + 1) % m], lo[i], hi[i], hi[(i + 1) % m]))
        mesh = bpy.data.meshes.new("Closca")
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new("Closca", mesh)
        bpy.context.scene.collection.objects.link(obj)
        L._assign(obj, shell or mats[(k + 1) % len(mats)])
        L._shade(obj, 40.0)
        add(facing(obj))
        prev = r1
    return prev


def almenillas(face, u0, u1, o, z, h=0.20, w=0.20, depth=0.012, mat=TURQ):
    """Fris de merlets esglaonats del capdamunt dels sòcols."""
    n = max(1, round((u1 - u0) / w))
    st = (u1 - u0) / n
    bm = bmesh.new()
    prof = [(-0.46, 0), (0.46, 0), (0.46, 0.25), (0.28, 0.25), (0.28, 0.55), (0.12, 0.55), (0.12, 0.98), (-0.12, 0.98), (-0.12, 0.55), (-0.28, 0.55), (-0.28, 0.25), (-0.46, 0.25)]
    for i in range(n):
        c = u0 + st * (i + 0.5)
        rows = [[bm.verts.new(place(face, c + a * st, oo, z + b * h)) for a, b in prof] for oo in (o - 0.01, o + depth)]
        bm.faces.new(rows[1])
        for j in range(12):
            bm.faces.new((rows[0][j], rows[0][(j + 1) % 12], rows[1][(j + 1) % 12], rows[1][j]))
    obj = new_object(bm, "Merletets", mat)
    L._shade(obj, 20.0)
    return add(obj)


def tile_dado(face, u0, u1, o, h=1.2, z=0.0, field=T_STAR, crown=True, detail=True, merlet=0.20):
    """Sòcol d'enrajolat: peu de marbre, camp d'estels, cinta de llaços i merletets."""
    c, w = (u0 + u1) / 2, u1 - u0
    f(face, c, o + 0.022, z + 0.07, w, 0.05, 0.14, MARBLE, 0.0)
    f(face, c, o + 0.010, z + h / 2, w, 0.026, h, field, 0.0)
    if detail:
        f(face, c, o + 0.018, z + h - 0.10, w, 0.028, 0.16, T_LACE, 0.0)
        for dz in (0.0, -0.20):
            f(face, c, o + 0.024, z + h + dz, w, 0.036, 0.030, TURQ, 0.0)
    if crown:
        almenillas(face, u0, u1, o, z + h + 0.015, merlet, merlet)


def eave(face, u0, u1, o, z, out=0.55, gap=0.42, mat=WOODDARK):
    """Ràfec de fusta: canets tallats i entaulat. `z` és la cara de dalt de la paret."""
    n = max(2, round((u1 - u0) / gap))
    c, w = (u0 + u1) / 2, u1 - u0
    f(face, c, o + 0.03, z - 0.27, w, 0.10, 0.10, mat, 0.0)
    bm = bmesh.new()
    prof = [(-0.05, -0.18), (out * 0.45, -0.17), (out * 0.62, -0.10), (out * 0.94, -0.10), (out, -0.04), (out, 0.02), (-0.05, 0.02)]
    for i in range(n + 1):
        u = u0 + 0.06 + (w - 0.12) * i / n
        rows = [[bm.verts.new(place(face, u + d, o + a, z + b)) for a, b in prof] for d in (-0.045, 0.045)]
        for r in rows:
            bm.faces.new(r)
        for j in range(len(prof)):
            bm.faces.new((rows[0][j], rows[0][(j + 1) % len(prof)], rows[1][(j + 1) % len(prof)], rows[1][j]))
    obj = new_object(bm, "Canets", mat)
    L._shade(obj, 25.0)
    add(obj)
    f(face, c, o + out / 2, z + 0.035, w, out + 0.10, 0.04, mat, 0.0)


# --- Terra -----------------------------------------------------------------------

def pebbles(color, x0, x1, y0, y1, zfn=0.0, pitch=0.13, h=0.024, seed=0, mats=(PEBBLE_W, PEBBLE_B)):
    """Empedrat granadí amb còdols de veritat. `color(x, y)` dona l'índex de material o None."""
    rng = Random(seed)
    zf = zfn if callable(zfn) else (lambda x, y: zfn)
    out = {}
    ny = max(1, round((y1 - y0) / (pitch * 0.87)))
    for j in range(ny):
        y = y0 + (y1 - y0) * (j + 0.5) / ny
        nx = max(1, round((x1 - x0) / pitch))
        for i in range(nx - (j % 2)):
            x = x0 + (x1 - x0) * (i + 0.5 + 0.5 * (j % 2)) / nx
            c = color(x, y)
            if c is not None:
                out.setdefault(c, []).append((x + rng.uniform(-0.1, 0.1) * pitch, y + rng.uniform(-0.1, 0.1) * pitch, rng.uniform(0.44, 0.56) * pitch, rng.uniform(0.75, 1.0), rng.random() * tau))
    for c, rows in out.items():
        bm = bmesh.new()
        for x, y, r, k, a in rows:
            z = zf(x, y)
            ca, sa = cos(a), sin(a)
            base_ = [bm.verts.new((x + r * cos(tau * q / 6) * ca - r * k * sin(tau * q / 6) * sa, y + r * cos(tau * q / 6) * sa + r * k * sin(tau * q / 6) * ca, z - 0.004)) for q in range(6)]
            tip = bm.verts.new((x, y, z + h * rngk(x, y)))
            for q in range(6):
                bm.faces.new((base_[q], base_[(q + 1) % 6], tip))
        mesh = bpy.data.meshes.new("Codols")
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new("Codols", mesh)
        bpy.context.scene.collection.objects.link(obj)
        L._assign(obj, mats[c])
        L._shade(obj, 89.0)
        add(obj)


def rngk(x, y):
    return 0.8 + 0.2 * sin(x * 37.1 + y * 51.7)


# --- Jardí --------------------------------------------------------------------------

def leaves(points, mat, size=(0.10, 0.18), seed=0, droop=0.02, width=0.55, up=0.0, flat_=False):
    """Fulles a cada (punt, direcció cap enfora), de dues cares i dos triangles.

    Amb `flat_` s'estiren sobre la superfície, com escates, en lloc de sortir-ne.
    `kit_natura.blades()` en gasta quatre i no diu a `join()` cap on mira cada cara, i algunes sortien negres."""
    rng = Random(seed)
    bm = bmesh.new()
    side = bm.faces.layers.float_vector.new(L.FACING)
    for p, d in points:
        hint = Vector((rng.uniform(-0.5, 0.5), rng.uniform(-0.5, 0.5), 1))
        if flat_:
            hint = Vector(d).normalized() + Vector((rng.uniform(-0.3, 0.3), rng.uniform(-0.3, 0.3), rng.uniform(-0.2, 0.4)))
            t = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-1, 0.4)))
            d = (t - hint * t.dot(hint) / hint.length_squared).normalized() + hint * 0.30
        else:
            d = Vector(d) + Vector((rng.uniform(-0.6, 0.6), rng.uniform(-0.6, 0.6), rng.uniform(-0.4, 0.4) + up))
        if d.length < 0.05:
            d = Vector((0, 0, 1))
        s = rng.uniform(*size) * 1.15
        a, b, tip, c = (Vector(q) for q in leaf_blade(Vector(p), d, s, s * width * 1.15, droop, hint))
        b, c = b.lerp(a, 0.45), c.lerp(a, 0.45)
        for k in (0, 1):
            off = Vector((0, 0, -0.002 * k))
            v = [bm.verts.new(q + off) for q in ((b, c, tip) if k else (c, b, tip))]
            face = bm.faces.new(v)
            face.normal_update()
            face[side] = face.normal
    obj = new_object(bm, "Fulles", mat)
    L._shade(obj, 180.0)
    return add(obj)


def core(r, loc, mat=LEAF, tall=1.0, rough=0.0, seed=0):
    """Bola de vint cares per omplir una mata per dins."""
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=1, radius=r)
    for v in bm.verts:
        k = 1 + rough * 2 * noise.noise(v.co * 5.0 + Vector((seed * 1.7, seed, 0)))
        v.co = Vector(loc) + Vector((v.co.x, v.co.y, v.co.z * tall)) * k
    obj = new_object(bm, "Cor", mat)
    L._shade(obj, 80.0)
    return add(obj)


def lump(prof, mat, loc=(0, 0, 0), segs=14, rough=0.08, seed=0, freq=2.4):
    """Massa vegetal o de terra de revolució, amb bonys."""
    obj = turn(prof, mat, loc, segs=segs, angle=80)
    for v in obj.data.vertices:
        k = 1 + rough * 2 * noise.noise(v.co * freq + Vector((seed * 3.7, seed, 0)))
        v.co.x *= k
        v.co.y *= k
    return obj


def cypress(x, y, z=0.0, h=5.0, r=0.42, seed=0, n=420, collide=True):
    """Xiprer: cor fosc i fulles enganxades que pugen."""
    prof = [(0.10, 0.0), (0.11, h * 0.05), (r * 0.72, h * 0.07), (r, h * 0.24), (r * 0.92, h * 0.50), (r * 0.62, h * 0.76), (r * 0.26, h * 0.93), (0, h)]
    trunk([(x, y, z - 0.05), (x, y, z + h * 0.10)], [0.10, 0.08], BARK, 6, 0.1, seed, 1)
    lump([(0, h * 0.06)] + prof[2:], LEAF, (x, y, z), 12, 0.10, seed)
    rng = Random(seed)
    pts = {LEAF: [], LEAF2: []}
    for i in range(n):
        t = rng.random() ** 1.25
        zz = h * (0.07 + 0.91 * t)
        k = next(i for i in range(1, len(prof)) if prof[i][1] >= zz)
        (r0, z0), (r1, z1) = prof[k - 1], prof[k]
        q = (r0 + (r1 - r0) * (zz - z0) / (z1 - z0)) * rng.uniform(0.86, 1.04)
        a = rng.random() * tau
        pts[LEAF if rng.random() < 0.72 else LEAF2].append(((x + q * cos(a), y + q * sin(a), z + zz - 0.10), (cos(a) * 0.35, sin(a) * 0.35, 1.5)))
    for mat, rows in pts.items():
        leaves(rows, mat, (0.20, 0.36), seed, 0.0, 0.34)
    if collide:
        solid((r, r, min(h, 3.0)), (x, y, z + min(h, 3.0) / 2))


def hedge(x0, x1, y0, y1, z0, z1, seed=0, density=60, collide=True):
    """Bardissa de murta retallada: cor amb bonys i fulla curta arran de superfície."""
    rng = Random(seed)
    sx, sy, sz = x1 - x0, y1 - y0, z1 - z0
    long_ = sx >= sy
    a0, a1, w, c = (x0, x1, sy, (y0 + y1) / 2) if long_ else (y0, y1, sx, (x0 + x1) / 2)
    n = max(3, int((a1 - a0) / 0.30))
    prof = [(-0.5, 0.0), (-0.52, 0.45), (-0.5, 0.88), (-0.40, 1.0), (0.0, 1.03), (0.40, 1.0), (0.5, 0.88), (0.52, 0.45), (0.5, 0.0)]
    rows = []
    for i in range(n + 1):
        k = 0.90 if i in (0, n) else 1.0
        row = []
        for q, h in prof:
            q, h = q * w * k + rng.uniform(-0.028, 0.028), h * sz * (1 if k == 1 or h < 0.8 else 0.95) + (rng.uniform(-0.03, 0.02) if h > 0.1 else 0.0)
            t = a0 + (a1 - a0) * i / n
            row.append((t, c + q, z0 + h) if long_ else (c + q, t, z0 + h))
        rows.append(row)
    L._shade(add(loft(rows, "Murta", LEAF)), 70.0)
    pts = {LEAF: [], LEAF2: []}
    for side, area in (("z", sx * sy), ("s", sx * sz), ("n", sx * sz), ("e", sy * sz), ("w", sy * sz)):
        for _ in range(int(area * density)):
            a, b = rng.random(), rng.random()
            t = rng.uniform(-1, 1), rng.uniform(-1, 1)
            p, d = {"z": ((x0 + sx * a, y0 + sy * b, z1), (t[0], t[1], 0.35)), "s": ((x0 + sx * a, y0, z0 + sz * b), (t[0], -0.4, 0.8)), "n": ((x0 + sx * a, y1, z0 + sz * b), (t[0], 0.4, 0.8)),
                    "e": ((x1, y0 + sy * a, z0 + sz * b), (0.4, t[0], 0.8)), "w": ((x0, y0 + sy * a, z0 + sz * b), (-0.4, t[0], 0.8))}[side]
            pts[LEAF if rng.random() < 0.35 else LEAF2].append((p, d))
    for mat, rows in pts.items():
        leaves(rows, mat, (0.09, 0.15), seed, 0.0, 0.7, 0.0, True)
    if collide:
        solid((sx, sy, z1), ((x0 + x1) / 2, (y0 + y1) / 2, z1 / 2))


def bougainvillea(face, u, o, z, w, drop, seed=0, n=420, root=None, out=0.30):
    """Buguenvíl·lea que vessa per sobre d'un mur: `z` és el punt més alt i `root` la u del peu."""
    rng = Random(seed)
    if root is not None:
        trunk([place(face, root, o + 0.10, -0.03), place(face, root + 0.08, o + 0.12, z * 0.35), place(face, u - w * 0.1, o + 0.08, z * 0.72), place(face, u, o + 0.10, z - 0.15)], [0.055, 0.045, 0.035, 0.02], BARK, 6, 0.12, seed, 4)
    blobs = []
    for i in range(max(5, int(w / 0.42))):
        t = (i + 0.5) / max(5, int(w / 0.42))
        x = u - w / 2 + w * t
        d = drop * (0.35 + 0.65 * rng.random()) * (0.55 + 0.45 * sin(pi * t))
        for k in range(max(1, int(d / 0.38)) + 1):
            blobs.append((x + rng.uniform(-0.12, 0.12), z - 0.12 - k * 0.36, rng.uniform(0.24, 0.34) * (1 - 0.09 * k)))
    pts = {LEAF: [], LEAF2: [], PINK: []}
    each = max(4, int(n / len(blobs)))
    for i, (x, zz, r) in enumerate(blobs):
        core(r * 0.62, place(face, x, o + out * 0.18, zz), LEAF, 1.05, 0.3, i)
        for _ in range(each):
            v = Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.gauss(0, 1))).normalized()
            p = place(face, x + v.x * r * 0.85, o + max(0.02, out * 0.22 + v.y * r * 0.75), zz + v.z * r * 0.85)
            mat = PINK if rng.random() < 0.62 else (LEAF if rng.random() < 0.3 else LEAF2)
            pts[mat].append((p, Vector(place(face, v.x, abs(v.y) + 0.2, v.z))))
    for mat, rows in pts.items():
        if rows:
            leaves(rows, mat, (0.15, 0.24), seed, 0.03, 0.95, 0.0, True)


def flowerpot(x, y, z=0.0, r=0.16, seed=0, glaze=None, bloom=PINK, n=34):
    """Test amb gerani; `glaze` el fa de ceràmica vidrada."""
    turn([(0, 0), (r * 0.70, 0), (r * 0.98, r * 1.3), (r * 1.12, r * 1.3), (r * 1.12, r * 1.55), (r * 0.9, r * 1.55), (r * 0.86, r * 1.4), (0, r * 1.4)], glaze or ROOF, (x, y, z), segs=10)
    rng = Random(seed + int(x * 91) + int(y * 37))
    pts = {LEAF2: [], LEAF: [], bloom: []}
    for i in range(n):
        a, e = rng.random() * tau, rng.uniform(0.2, 1.4)
        d = Vector((cos(a) * cos(e), sin(a) * cos(e), sin(e)))
        k = r * rng.uniform(0.6, 1.7)
        pts[LEAF2 if i % 3 == 0 else (bloom if i % 3 == 1 else LEAF)].append((Vector((x, y, z + r * 1.4)) + d * k, d))
    core(r * 0.76, (x, y, z + r * 1.75), LEAF, 0.9)
    for mat, rows in pts.items():
        leaves(rows, mat, (r * 0.55, r * 0.95), seed, 0.01, 0.95, 0.0, mat != LEAF2)


def star_floor(x, y, z, r, mat, h=0.01, points=8, turn_=pi / 8):
    """Estel pla encastat a terra."""
    add(loft([[(x + a, y + b, z + q) for a, b in star(r, 0.765, points, turn_)] for q in (-0.03, h)], "EstelTerra", mat))


def lion_mesh(faces=560):
    """Lleó de la font: cos massís, crinera i broc a la boca; mira a -Y, 0,8 m d'alt. Es fa un cop i es copia."""
    parts = []
    rows = [(0.44, 0.15, 0.17, 0.48), (0.36, 0.20, 0.22, 0.47), (0.10, 0.20, 0.21, 0.46), (-0.16, 0.22, 0.24, 0.48), (-0.34, 0.20, 0.24, 0.52), (-0.42, 0.14, 0.18, 0.54)]
    parts.append(loft([[(a * cos(tau * j / 14), y, zc + b * sin(tau * j / 14)) for j in range(14)] for y, a, b, zc in rows], "Cos", MARBLE))
    parts.append(L.sphere(0.215, (0, -0.38, 0.64), mat_name=MARBLE, scale=(1.0, 0.85, 1.05), segments=14, rings=10))
    parts.append(L.sphere(0.155, (0, -0.50, 0.68), mat_name=MARBLE, scale=(1.0, 0.95, 0.95), segments=12, rings=9))
    parts.append(L.box((0.19, 0.13, 0.15), (0, -0.63, 0.63), mat_name=MARBLE, bevel=0.045))
    # Crinera: collar gruixut amb serrells
    parts.append(L.sphere(0.27, (0, -0.36, 0.63), mat_name=MARBLE, scale=(0.98, 0.42, 1.05), segments=16, rings=10))
    for i in range(9):
        a = -0.6 + (pi + 1.2) * i / 8
        parts.append(L.sphere(0.065, (0.25 * cos(a), -0.42, 0.63 + 0.26 * sin(a)), mat_name=MARBLE, segments=7, rings=5))
    for s in (-1, 1):
        parts.append(L.sphere(0.05, (s * 0.13, -0.42, 0.83), mat_name=MARBLE, scale=(1, 0.6, 1.1), segments=8, rings=6))
        for y in (-0.28, 0.32):
            parts.append(L.box((0.13, 0.15, 0.42), (s * 0.135, y, 0.21), mat_name=MARBLE, bevel=0.03))
            parts.append(L.box((0.15, 0.22, 0.08), (s * 0.135, y - 0.05, 0.04), mat_name=MARBLE, bevel=0.03))
    parts.append(tube([(0.02, 0.44, 0.52), (0.14, 0.47, 0.34), (0.23, 0.30, 0.36), (0.225, 0.12, 0.55)], 0.035, MARBLE, 3, 6))
    return fuse(parts, MARBLE, 0.026, faces, 2)


def lions(n, radius, z=0.0, s=1.0, faces=560, spout=True):
    """Rotllana de `n` lleons mirant cap enfora."""
    base_ = lion_mesh(faces)
    herd = [base_] + [base_.copy() for _ in range(n - 1)]
    for obj in herd[1:]:
        obj.data = base_.data.copy()
        bpy.context.scene.collection.objects.link(obj)
    for i, obj in enumerate(herd):
        a = tau * (i + 0.5) / n
        with group((radius * cos(a), radius * sin(a), z), (0, 0, a + pi / 2), s):
            add(obj)
            if spout:
                pipe([(0, -0.66, 0.64), (0, -0.80, 0.64)], 0.022, BRASS, 0.0, 6)


# --- Finestres i arcs muntats ----------------------------------------------------

def rise_of(kind, inner):
    """Alçada d'un arc de `arc_curve` per sobre de l'arrencada."""
    r = inner / 2
    return {"mig": r, "ferradura": r * 1.617, "lobulat": r * 1.24, "apuntat": r * 1.55, "carpanell": r * 0.62, "escarser": r * 0.34}[kind]


def span_of(kind, inner):
    """Amplada mínima del forat rectangular on cap l'arc."""
    return inner * {"ferradura": 1.14, "lobulat": 1.24}.get(kind, 1.0) + 0.06


def arched_window(face, u, z, inner, zs, o, t, kind="mig", fill="gelosia", mat=YES, frame=True, twin=False, n=12, pane=None, sill=MARBLE, band=0.08):
    """Finestra d'arc dins del forat que torna `arched_hole()`. `fill`: gelosia, vidre, fosc o res."""
    w, h = span_of(kind, inner), zs - z + rise_of(kind, inner) + 0.10
    curve = arch_panel(face, u, z, w, h, zs, kind, o - 0.22, o - 0.01, mat, inner, n)
    arch_band(face, curve, o - 0.01, band, 0.05, YESC)
    if fill == "fosc":
        f(face, u, o - t + 0.06, z + h / 2, w + 0.1, 0.04, h + 0.1, DARK, 0.0)
    elif fill:
        # Res de llum gran aquí darrere: de lluny, SurfaceLift la passaria per davant de la gelosia
        f(face, u, o - 0.40, z + h / 2, w - 0.01, 0.03, h - 0.01, pane or (DARK if fill == "gelosia" else GLASS), 0.0)
        if fill == "gelosia":
            sebka(face, u, o - 0.37, z + h / 2, w, h, 0.27, 0.05, 0.05, WOOD, 0.0, 1.0)
        elif fill == "vidre":
            for s in (-1, 0, 1):
                f(face, u + s * inner / 4, o - 0.37, z + h / 2, 0.03, 0.03, h, BRASS, 0.0)
            f(face, u, o - 0.372, zs, w, 0.03, 0.04, BRASS, 0.0)
    if twin:
        q = place(face, u, o - 0.12, 0)
        small_column(q[0], q[1], z, zs + 0.06, 0.05, box_=False)
        for s in (-1, 1):
            arch_panel(face, u + s * inner / 4, zs - 0.02, inner / 2, inner / 4 + 0.16, zs + 0.02, "mig", o - 0.17, o - 0.07, mat, inner / 2 - 0.10, 8)
    if frame:
        alfiz(face, u, o, zs - 0.05, z + h + 0.06, w + 0.16, 0.07, 0.04, YES)
    if sill:
        f(face, u, o - 0.10, z - 0.05, w + 0.22, 0.44, 0.10, sill, 0.012)
    return curve


def arched_hole(u, z, inner, zs, kind="mig"):
    """Forat (u, z centre, ample, alt) que espera `arched_window()`."""
    return rect_hole(u, z, span_of(kind, inner), zs - z + rise_of(kind, inner) + 0.10)


def portal(face, u, o0, o1, inner, zs, kind="ferradura", z=0.0, mat=YES, n=22, dov=None, dovr=0.42, mats=(ALAB, BRICK), both=True, count=17):
    """Pas d'arc a través d'una paret, amb rosca o dovellatge a les cares. Torna (ample, alt) del forat."""
    _, zz, w, h = portal_hole(u, inner, zs, kind, z)
    del zz
    curve = arch_panel(face, u, z, w, h, zs, kind, o0 + 0.004, o1 - 0.004, mat, inner, n)
    zc, r = shoe(zs, inner) if kind == "ferradura" else (zs, inner / 2)
    other = {"s": "n", "n": "s", "e": "w", "w": "e"}[face]
    for fc, oo in ((face, o1), (other, -o0))[:2 if both else 1]:
        if dov:
            voussoirs(fc, u, zc, r + 0.004, r + dovr, oo, dov, count, -0.46 if kind == "ferradura" else 0.0, mats)
        else:
            arch_band(fc, curve, oo, 0.12, 0.045, YESC)
    return w, h


def portal_hole(u, inner, zs, kind="ferradura", z=0.0):
    """Forat (u, z centre, ample, alt) que espera `portal()`."""
    return rect_hole(u, z, span_of(kind, inner) + 0.04, zs - z + rise_of(kind, inner) + 0.12)


def patches(face, u, o, z, cols, rows, mat="MAT_KcTapialNew", bw=1.30, bh=0.88, seed=0, keep=0.72):
    """Tapial refet: caixes noves d'un altre to, esglaonades com l'encofrat."""
    rng = Random(seed)
    items = []
    for r in range(rows):
        for c in range(cols):
            if rng.random() < keep:
                items.append((u + (c - (cols - 1) / 2 + 0.5 * (r % 2)) * bw, o + 0.004, z + r * bh, bw - 0.02, 0.022, bh - 0.02))
    many(face, items, mat)


def battlement(face, u0, u1, o, z, t=0.5, w=0.85, gap=0.62, h=0.95, cap=0.42, mat=TAP, capmat=BRICK):
    """Com `merlons()` amb caputxa, però gasta la meitat de triangles (torres amb molts merlets)."""
    n = max(1, round((u1 - u0 + gap) / (w + gap)))
    step = (u1 - u0 - w) / max(1, n - 1)
    for i in range(n):
        c = u0 + w / 2 + step * i if n > 1 else (u0 + u1) / 2
        f(face, c, o - t / 2, z + h / 2, w, t, h, mat, 0.0)
        q = [(-w / 2 - 0.05, -t - 0.05), (w / 2 + 0.05, -t - 0.05), (w / 2 + 0.05, 0.05), (-w / 2 - 0.05, 0.05)]
        add(loft([[place(face, c + a * k, o - t / 2 + (b + t / 2) * k, z + h + d) for a, b in q] for k, d in ((1.0, -0.03), (1.0, 0.05), (0.08, cap))], "Caputxa", capmat))


def roof_plane(e0, e1, r0, r1, pitch=0.40, courses=1, mat=ROOF, under=WOODDARK, amp=0.06, lip=True, fine=3):
    """Vessant de teula lleuger per a teulades llargues o llunyanes (ràfec e0-e1, carener r0-r1)."""
    e0, e1, r0, r1 = (Vector(v) for v in (e0, e1, r0, r1))
    n = max(2, round((e1 - e0).length / pitch)) * fine
    bm = bmesh.new()
    wave = (0.0, amp, amp)[:fine]
    for c in range(courses):
        a, b = c / courses, (c + 1) / courses
        rows = []
        for v, lift in ((a - (0.03 if c else 0), 0.05), (b, 0.0)):
            rows.append([bm.verts.new(e0.lerp(e1, i / n).lerp(r0.lerp(r1, i / n), max(v, 0)) + Vector((0, 0, wave[i % fine] + lift))) for i in range(n + 1)])
        edge = [bm.verts.new(v.co - Vector((0, 0, 0.09))) for v in rows[0]] if lip else None
        for i in range(n):
            bm.faces.new((rows[0][i], rows[0][i + 1], rows[1][i + 1], rows[1][i]))
            if lip:
                bm.faces.new((edge[i], edge[i + 1], rows[0][i + 1], rows[0][i]))
    mesh = bpy.data.meshes.new("Teules")
    bm.to_mesh(mesh)
    bm.free()
    if sum(p.normal.z for p in mesh.polygons) < 0:
        mesh.flip_normals()
    obj = bpy.data.objects.new("Teules", mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    L._shade(obj, 50.0)
    add(facing(obj))
    if under:
        add(loft([[tuple(q - Vector((0, 0, d))) for q in (e0, e1, r1, r0)] for d in (0.03, 0.09)], "Entaulat", under))


def pil(face, u, o, z0, z1, w=0.5, d=0.14, mat=STONE, cap=0.30, foot=0.40):
    """Pilastra lleugera: basa, fust i capitell de tres filades, en una sola malla."""
    g = min(0.10, w * 0.2)
    many(face, [(u, o + d / 2, (z0 + z1) / 2, w, d, z1 - z0), (u, o + d / 2 + 0.03, z0 + foot / 2, w + 2 * g, d + 0.06, foot), (u, o + d / 2 + 0.015, z0 + foot + 0.05, w + g, d + 0.03, 0.10),
                (u, o + d / 2 + 0.03, z1 - 0.05, w + 2.4 * g, d + 0.08, 0.10), (u, o + d / 2 + 0.02, z1 - 0.05 - cap * 0.4, w + 1.4 * g, d + 0.05, cap * 0.5), (u, o + d / 2 + 0.015, z1 - cap - 0.02, w + g, d + 0.04, 0.05)], mat, 0.98)


def ped(face, u, o, z, w, h, d=0.22, mat=STONE, curved=False, field=None):
    """Frontó lleuger: timpà, dues vessants i base."""
    n = 7 if curved else 2
    top = [(w / 2 * cos(pi * i / n), h * sin(pi * i / n) if curved else h * (1 - abs(cos(pi * i / n)))) for i in range(n + 1)]
    out = [(a * (1 + 0.16 / w * 2 * 0.6), b * (1 + 0.12 / h) + 0.02) for a, b in top]
    add(flat(face, [(u + a, z + b) for a, b in top], o - 0.03, o + d * 0.35, field or mat, "Timpa"))
    rows = [[place(face, u + a[0], oo, z + a[1]) if k == 0 else place(face, u + b[0], oo, z + b[1]) for k, oo in ((0, o - 0.03), (0, o + d), (1, o + d), (1, o - 0.03))] for a, b in zip(top, out)]
    L._shade(add(loft(rows, "Vessant", mat)), 30.0)
    f(face, u, o + d / 2, z - 0.05, w + 0.20, d + 0.06, 0.12, mat, 0.0)


def oculus(face, u, o, z, r, mat=STONE, pane=GLASS, depth=0.14, n=16, bars=0, lite=False):
    """Ull de bou amb motllura i vidre."""
    prof = ((r, o - 0.02), (r, o + depth), (r * 1.28, o + depth * 0.6)) if lite else ((r, o - 0.02), (r, o + depth * 0.7), (r * 1.10, o + depth), (r * 1.26, o + depth), (r * 1.30, o - 0.02))
    rows = [[place(face, u + q * cos(tau * i / n), oo, z + q * sin(tau * i / n)) for q, oo in prof] for i in range(n)]
    L._shade(add(closed_loft(rows, "Ull", mat)), 35.0)
    if lite:
        many(face, [(u, o, z, r * 1.9, 0.04, r * 1.9)], pane)
    else:
        add(flat(face, [(u + r * 1.02 * cos(tau * i / n), z + r * 1.02 * sin(tau * i / n)) for i in range(n)], o - 0.02, o + 0.02, pane, "Vidre"))
    for i in range(bars):
        a = pi * i / bars
        add(bar3(place(face, u - r * cos(a), o + 0.04, z - r * sin(a)), place(face, u + r * cos(a), o + 0.04, z + r * sin(a)), 0.05, 0.05, mat, 0.0))


DORIC = ((1.35, 0.0), (1.35, 0.03), (1.0, 0.07), (0.96, 0.45), (0.84, 0.90), (1.0, 0.915), (0.86, 0.93), (1.25, 0.965))
PLAIN = ((1.30, 0.012), (1.0, 0.05), (0.96, 0.45), (0.84, 0.91), (1.22, 0.965))


def lite_column(x, y, z0, z1, r, mat, segs=9, box_=False, prof=DORIC):
    """Columna clàssica d'uns 150 triangles: `prof` és el perfil en fraccions de radi i d'alçada."""
    h = z1 - z0
    turn([(r * a, h * b) for a, b in prof], mat, (x, y, z0), segs=segs, angle=40)
    f("s", x, -y, z1 - h * 0.0175, r * 2.7, r * 2.7, h * 0.035, mat, 0.0)
    if box_:
        solid((r * 2, r * 2, h), (x, y, (z0 + z1) / 2))


def one_sided(faces, mat, name, up=0):
    """Malla de cares donades; `up` = 1 les gira amunt i -1 avall."""
    bm = bmesh.new()
    for q in faces:
        bm.faces.new([bm.verts.new(p) for p in q])
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.001)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    if up * sum(p.normal.z * p.area for p in mesh.polygons) < 0:
        mesh.flip_normals()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    L._shade(obj, 35.0)
    return add(facing(obj))


def hip_roof(x0, x1, y0, y1, z, rise, over=0.5, courses=3, pitch=0.30, eaves=True):
    """Teulada de quatre vessants amb carener al costat llarg i ràfec de canets; `z` és el cap de la paret."""
    a, b, c, d = x0 - over, x1 + over, y0 - over, y1 + over
    half, zr, e = min(b - a, d - c) / 2, z + rise, z + 0.05
    if b - a >= d - c:
        r0, r1 = (a + half, (c + d) / 2, zr), (b - half, (c + d) / 2, zr)
        slopes = (((a, c, e), (b, c, e), r0, r1), ((b, d, e), (a, d, e), r1, r0), ((b, c, e), (b, d, e), r1, r1), ((a, d, e), (a, c, e), r0, r0))
    else:
        r0, r1 = ((a + b) / 2, c + half, zr), ((a + b) / 2, d - half, zr)
        slopes = (((b, c, e), (b, d, e), r0, r1), ((a, d, e), (a, c, e), r1, r0), ((a, c, e), (b, c, e), r0, r0), ((b, d, e), (a, d, e), r1, r1))
    for q in slopes:
        roof_plane(*q, pitch, courses, fine=2)
        ridge(P, tuple(q[0][k] + (0.06 if k == 2 else 0) for k in range(3)), tuple(q[2][k] + (0.06 if k == 2 else 0) for k in range(3)), 0.0, 0.10)
    if r0 != r1:
        ridge(P, tuple(r0[k] + (0.06 if k == 2 else 0) for k in range(3)), tuple(r1[k] + (0.06 if k == 2 else 0) for k in range(3)), 0.02, 0.11)
    if eaves:
        for face, u0, u1, o in (("s", x0, x1, -y0), ("n", x0, x1, y1), ("e", y0, y1, x1), ("w", y0, y1, -x0)):
            eave(face, u0, u1, o, z + 0.01, over - 0.12, 0.62)


def reixa(face, u, o, z, w, h):
    """Reixa andalusa que surt de paret, amb base i barrets; `z` és el centre."""
    for s in (-1, 1):
        f(face, u, o + 0.10, z + s * h / 2, w + 0.06, 0.24, 0.03, IRON, 0.0)
    n = max(3, round(w / 0.16))
    many(face, [(u - w / 2 + w * i / n, o + 0.205, z, 0.022, 0.022, h) for i in range(n + 1)], IRON)
    f(face, u, o + 0.205, z + h * 0.12, w, 0.03, 0.03, IRON, 0.0)
    for s in (-1, 1):
        f(face, u + s * w / 2, o + 0.10, z, 0.02, 0.02, h, IRON, 0.0)


def coping(p0, p1, w=0.50, mat=ROOF):
    """Cavalló de teula al cap d'una tàpia, de `p0` a `p1` (pot fer pendent)."""
    a, b = Vector(p0), Vector(p1)
    side = Vector((-(b - a).y, (b - a).x, 0)).normalized() * w / 2
    up = Vector((0, 0, 0.17))
    for s in (1, -1):
        e0, e1 = (a - side, b - side) if s > 0 else (b + side, a + side)
        r0, r1 = (a + up, b + up) if s > 0 else (b + up, a + up)
        roof_plane(e0, e1, r0, r1, 0.24, 1, ROOF, None, 0.05, True, 2)
    add(bar3(a, b, w * 0.94, 0.06, BRICK, 0.0))
    add(tube([a + up, b + up], 0.075, mat, 1, 6))
