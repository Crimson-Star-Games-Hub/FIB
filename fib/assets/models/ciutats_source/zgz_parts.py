"""Elements que es repeteixen al kit de Zaragoza: arcs lliures, carreus, cintes de totxo, cúpules de rombes, estàtues i teulades llargues.

Llenguatge: totxo aragonès, pedra clara i formigó de reparació; tot sencer, numerat i net.
La capa de la CdE (números, llum blanca, canonades) surt de `cde_parts.py`.
Cota comuna del riu: el passeig, el tauler del pont, la resclosa i l'assut són a z = 5,00;
l'aigua alta a 4,00 i la baixa a 1,00. L'eix de les canonades grans, a z = 6,25.
"""
from cde_parts import *  # noqa: F401,F403
from cde_parts import CORNICE, STRING, L, P  # noqa: F401

ARAG, MUDEJAR, ALAB = "MAT_KcBrickAragon", "MAT_KcMudejar", "MAT_KcStoneAlabaster"
COURSE, WATERG, TILEROOF = "MAT_KcStoneCourse", "MAT_KcGlassWaterTank", "MAT_RoofTile"
BLUE, YELLOW, GREENT, WHITET, SLATE = ("MAT_KcScale" + k for k in ("Blue", "Yellow", "Green", "White", "Slate"))
GLAZEG, GLAZEW = "MAT_KcCabanyalPlainGreen", "MAT_KcGlazeWhite"
STONES = (ALAB, ALAB, ALAB, "MAT_KcLimestone")
OAK, WOOD = "MAT_KcVarnishedWood", "MAT_KcPlanks"
DECK, HIGH, LOW = 5.0, 4.0, 1.0
YAWD = {"s": 0, "e": 90, "n": 180, "w": -90}


def _raw(bm, name, mat, angle):
    """Malla oberta a la llista de peces, sense tornar a calcular-ne les normals."""
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    L._shade(obj, angle)
    return add(obj)


def many(face, items, mat, front=1.0, back=False):
    """Moltes caixes (u, o, z, su, so, sz) en una sola malla sense la cara de darrere. `front` < 1 encongeix la de fora."""
    bm = bmesh.new()
    for u, o, z, su, so, sz in items:
        a, b = su / 2, sz / 2
        g = min(a, b) * (1.0 - front)
        r0 = [bm.verts.new(place(face, u + x, o - so / 2, z + y)) for x, y in ((-a, -b), (a, -b), (a, b), (-a, b))]
        r1 = [bm.verts.new(place(face, u + x, o + so / 2, z + y)) for x, y in ((-a + g, -b + g), (a - g, -b + g), (a - g, b - g), (-a + g, b - g))]
        for q in [r1] + ([r0[::-1]] if back else []) + [(r0[i], r0[(i + 1) % 4], r1[(i + 1) % 4], r1[i]) for i in range(4)]:
            bm.faces.new(tuple(reversed(q)) if face in "nw" else q)
    return _raw(bm, "Grup", mat, 25.0)


def slats(face, items, mat, back=False):
    """Com `many()`, però sense caps: cada barra té només la cara de davant i els dos costats llargs (i el darrere si cal)."""
    bm = bmesh.new()
    for u, o, z, w, d, h in items:
        if w >= h:
            a = [(u - w / 2, z - h / 2), (u - w / 2, z + h / 2)], (w, 0)
        else:
            a = [(u + w / 2, z - h / 2), (u - w / 2, z - h / 2)], (0, h)
        (p, q), (dx, dz) = a
        r = [[bm.verts.new(place(face, x + dx * k, y, c + dz * k)) for k in (0, 1)] for x, c, y in ((*p, o - d / 2), (*p, o + d / 2), (*q, o + d / 2), (*q, o - d / 2))]
        for i in range(4 if back else 3):
            m, n = r[i], r[(i + 1) % 4]
            bm.faces.new((m[0], m[1], n[1], n[0]))
    bm.normal_update()
    out = Vector(place(face, 0, 1, 0)) - Vector(place(face, 0, 0, 0))
    if bm.faces:
        bm.faces.ensure_lookup_table()
        if bm.faces[1].normal.dot(out) < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    return _raw(bm, "Llistons", mat, 25.0)


def low_arc(w, rise, tip=0.0, n=16):
    """Arc rebaixat de llum `w` i fletxa `rise`, amb la clau aixecada `tip` si és apuntat: [(u, z)] de dreta a esquerra."""
    r = (w * w / 4 + rise * rise) / (2 * rise)
    a0 = acos_((r - rise) / r)
    out = []
    for i in range(n + 1):
        t = -a0 + 2 * a0 * i / n
        u = -r * sin(t)
        out.append((u, r * cos(t) - (r - rise) + tip * (1 - abs(2 * u / w)) ** 1.0))
    return out


def spandrel(face, curve, z_top, o0, o1, mat, angle=30.0):
    """Massís entre una corba [(u, z)] i la cota `z_top`: tapa la volta d'un pas sencer."""
    obj = add(loft([[place(face, u, o0, z), place(face, u, o1, z), place(face, u, o1, z_top), place(face, u, o0, z_top)] for u, z in curve], "Timpa", mat))
    L._shade(obj, angle)
    return obj


def ribbon(face, pts, o, w, depth, mat, closed=False):
    """Cinta de secció rectangular que segueix [(u, z)] pel centre, tallada a biaix a cada angle."""
    v = [Vector(p) for p in pts]
    n, rings = len(v), []
    for i, p in enumerate(v):
        a = v[i - 1] if i or closed else None
        b = v[(i + 1) % n] if i < n - 1 or closed else None
        ds = [d.normalized() for d in ((p - a) if a is not None else None, (b - p) if b is not None else None) if d is not None and d.length > 1e-6]
        ns = [Vector((-d.y, d.x)) for d in ds]
        m = ns[0] if len(ns) == 1 else (ns[0] + ns[1]) / max(0.45, 1.0 + ns[0].dot(ns[1]))
        q, r = p + m * w / 2, p - m * w / 2
        rings.append([place(face, q.x, o, q.y), place(face, q.x, o + depth, q.y), place(face, r.x, o + depth, r.y), place(face, r.x, o, r.y)])
    from ciutats_parts import _closed_loft
    obj = add(_closed_loft(rings, "Cinta", mat) if closed else loft(rings, "Cinta", mat))
    L._shade(obj, 20.0)
    return obj


def ashlar(fn, u0, u1, z0, z1, mats, bw=1.2, bh=0.5, seed=0, top=None, gap=0.02, out=(0.02, 0.07), skip=None, depth=0.10):
    """Carreus de debò sobre qualsevol superfície: `fn(u, z, o)` dona el punt. `top(u)` retalla la filera de dalt.

    `mats` pot ser una llista: cada carreu n'agafa un a l'atzar (repetiu-ne un perquè domini)."""
    mats = (mats,) if isinstance(mats, str) else mats
    rng, dice = Random(seed), Random(seed + 77)
    bms = {m: bmesh.new() for m in dict.fromkeys(mats)}
    rows = max(1, round((z1 - z0) / bh))
    h = (z1 - z0) / rows
    for k in range(rows):
        za, zb = z0 + h * k + gap / 2, z0 + h * (k + 1) - gap / 2
        cuts, u = [u0], u0 + bw * (0.5 if k % 2 else 1.0) * rng.uniform(0.85, 1.1)
        while u < u1 - bw * 0.35:
            cuts.append(u)
            u += bw * rng.uniform(0.75, 1.25)
        cuts.append(u1)
        for a, b in zip(cuts, cuts[1:]):
            m = (a + b) / 2
            if (top and zb > top(m)) or (skip and skip(m, (za + zb) / 2)):
                continue
            a, b, o = a + gap / 2, b - gap / 2, rng.uniform(*out)
            bm = bms[dice.choice(mats)]
            r0 = [bm.verts.new(fn(x, y, -depth)) for x, y in ((a, za), (b, za), (b, zb), (a, zb))]
            r1 = [bm.verts.new(fn(x, y, o)) for x, y in ((a, za), (b, za), (b, zb), (a, zb))]
            # La superfície pot anar en qualsevol sentit: es mira cap on és «enfora»
            side = (r1[1].co - r1[0].co).cross(r1[3].co - r1[0].co)
            flip = side.dot(r1[0].co - r0[0].co) < 0
            for q in [r1] + [(r0[i], r0[(i + 1) % 4], r1[(i + 1) % 4], r1[i]) for i in range(4)]:
                bm.faces.new(tuple(reversed(q)) if flip else q)
    for m, bm in bms.items():
        if bm.faces:
            _raw(bm, "Carreus", m, 25.0)
        else:
            bm.free()


def teeth(face, u0, u1, o, z, t=0.45, w=0.62, gap=0.55, h=0.75, cap=0.30, mat=ALAB):
    """Merlets lleugers amb caputxa, en una sola malla de cossos; mateix ordre d'arguments que `merlons`."""
    n = max(1, round((u1 - u0 + gap) / (w + gap)))
    step = (u1 - u0 - w) / max(1, n - 1)
    cs = [u0 + w / 2 + step * i for i in range(n)]
    many(face, [(c, o - t / 2, z + h / 2, w, t, h) for c in cs], mat, back=True)
    for c in cs:
        a, b, m = w / 2 + 0.03, t / 2 + 0.03, o - t / 2
        add(loft([[place(face, c + x * a * k, m + y * b * k, zz) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for k, zz in ((1, z + h - 0.02), (0.1, z + h + cap))], "Caputxa", mat))


def flat_fn(face, o=0.0):
    return lambda u, z, d: place(face, u, o + d, z)


def round_fn(x, y, r, taper=0.0):
    """Cilindre de radi `r` (menys `taper` per metre); `u` és l'arc en metres i 0 mira a -Y."""
    def fn(u, z, d):
        a, q = u / r, r - taper * z + d
        return (x + q * sin(a), y - q * cos(a), z)
    return fn


# --- Cúpules -------------------------------------------------------------------

def lozenge_dome(x, y, z, prof, mats, segs=24, pick=None):
    """Closca de teula de colors en rombes. `prof` = [(radi, alçada)] de baix a dalt; `segs`, parell.

    Cada vèrtex parell de la graella és el centre d'un rombe; el color surt de `pick(i, k)` o del número de filada.
    """
    n = len(prof)
    bms = {m: bmesh.new() for m in dict.fromkeys(mats)}
    co = [[Vector((x + r * cos(tau * i / segs), y + r * sin(tau * i / segs), z + h)) for i in range(segs)] for r, h in prof]
    pick = pick or (lambda i, k: k)
    for k in range(n - 1):
        for i in range(segs):
            j = (i + 1) % segs
            a, b, c, d = (i, k), (j, k), (j, k + 1), (i, k + 1)
            tri = (((a, b, d), a), ((c, d, b), c)) if (i + k) % 2 == 0 else (((b, c, a), b), ((d, a, c), d))
            for t, home in tri:
                bm = bms[mats[pick(*home) % len(mats)]]
                bm.faces.new([bm.verts.new(co[q[1]][q[0]]) for q in t])
    for m, bm in bms.items():
        bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-5)
        _raw(bm, "Rombes", m, 50.0)


def dome_prof(r, h, n, bulge=0.0, top=0.12):
    """Perfil de cúpula que acaba en un forat de radi `top`·r (a sobre hi va la llanterna)."""
    end = acos_(top)
    out = []
    for i in range(n + 1):
        t = end * i / n
        out.append((r * cos(t) * (1 + bulge * sin(pi * min(1.0, i / n * 1.35))), h * sin(t) / sin(end)))
    return out


def ribs(x, y, z, prof, count, w=0.14, mat=ALAB, turn_=0.0):
    for i in range(count):
        a = tau * i / count + turn_
        add(tube([(x + (r + w * 0.12) * cos(a), y + (r + w * 0.12) * sin(a), z + h) for r, h in prof], w / 2, mat, 1, 4))


def lantern(x, y, z, s=1.0, body_=ALAB, cap=BLUE, cross=True, lite=False):
    """Llanterna vuitavada amb finestres fosques, cupuleta i creu; `s` = 1 fa 3,3 m. `lite`, per a les que només es veuen de lluny."""
    if lite:
        turn([(0.55 * s, 0), (0.42 * s, 0.2 * s), (0.42 * s, 1.20 * s), (0.60 * s, 1.30 * s)], body_, (x, y, z), segs=6, angle=20)
        for i in range(0, 6, 2):
            with group((x, y, z), (0, 0, tau * i / 6)):
                many("s", [(0, 0.42 * s * cos(pi / 6), 0.70 * s, 0.22 * s, 0.03, 0.72 * s)], DARK)
        turn([(0.60 * s, 1.28 * s), (0.48 * s, 1.70 * s), (0.10 * s, 2.1 * s), (0, 2.7 * s)], cap, (x, y, z), segs=6, angle=50)
        return
    turn([(0, 0), (0.62 * s, 0), (0.62 * s, 0.14 * s), (0.45 * s, 0.20 * s), (0.45 * s, 1.20 * s), (0.62 * s, 1.26 * s), (0.62 * s, 1.38 * s), (0, 1.38 * s)], body_, (x, y, z), (0, 0, pi / 8), 8, 20)
    k = 0.45 * s * cos(pi / 8)
    for i in range(8):
        with group((x, y, z), (0, 0, tau * i / 8)):
            f("s", 0, k + 0.004, 0.70 * s, 0.19 * s, 0.016, 0.72 * s, DARK, 0.0)
    turn([(0.56 * s, 0), (0.58 * s, 0.16 * s), (0.46 * s, 0.42 * s), (0.16 * s, 0.66 * s), (0.07 * s, 0.84 * s), (0, 0.84 * s)], cap, (x, y, z + 1.38 * s), segs=8, angle=50)
    turn([(0, 0), (0.05 * s, 0), (0.13 * s, 0.12 * s), (0.05 * s, 0.24 * s), (0.025 * s, 0.30 * s), (0.02 * s, 0.42 * s), (0, 0.42 * s)], GOLD, (x, y, z + 2.20 * s), segs=8, angle=60)
    if cross:
        box((0.05 * s, 0.05 * s, 0.75 * s), (x, y, z + 2.92 * s), IRON, 0)
        box((0.40 * s, 0.05 * s, 0.05 * s), (x, y, z + 3.06 * s), IRON, 0)


# --- Cossos de façana -------------------------------------------------------------

def clone(obj, loc, yaw=0.0, s=1.0):
    """Còpia d'una peça ja feta (estàtues i caps repetits)."""
    new = bpy.data.objects.new(obj.name, obj.data.copy())
    bpy.context.scene.collection.objects.link(new)
    new.location, new.rotation_euler, new.scale = loc, (0, 0, yaw), (s, s, s)
    bpy.context.view_layer.update()
    return add(new)


def crest(face, u, o, z, s=1.0, mat=ALAB):
    """Escut senzill amb corona, per a façanes llunyanes."""
    pts = [(-0.42, 0.5), (0.42, 0.5), (0.46, 0.1), (0.36, -0.3), (0.0, -0.62), (-0.36, -0.3), (-0.46, 0.1)]
    add(flat(face, [(u + a * s * 1.2, z + b * s * 1.16) for a, b in pts], o - 0.03, o + 0.07 * s, mat, "Escut"))
    add(flat(face, [(u + a * s, z + b * s) for a, b in pts], o - 0.03, o + 0.14 * s, mat, "Escut"))
    many(face, [(u, o + 0.16 * s, z - 0.02 * s, 0.06 * s, 0.08 * s, 0.86 * s), (u, o + 0.16 * s, z + 0.06 * s, 0.76 * s, 0.07 * s, 0.06 * s), (u, o + 0.08 * s, z + 0.66 * s, 0.84 * s, 0.26 * s, 0.12 * s)]
         + [(u + 0.17 * i * s, o + 0.08 * s, z + 0.82 * s, 0.09 * s, 0.12 * s, 0.22 * s) for i in (-2, -1, 0, 1, 2)], mat)


def disc(face, u, o, z, r, mat, n=12, arch_=0.0):
    """Cara rodona sense gruix (òculs); amb `arch_` > 0 és mig disc sobre un rectangle d'aquesta alçada."""
    if arch_:
        pts = [(u - r, z), (u + r, z)] + [(u + r * cos(pi * i / n), z + arch_ + r * sin(pi * i / n)) for i in range(n + 1)]
    else:
        pts = [(u + r * cos(tau * i / n), z + r * sin(tau * i / n)) for i in range(n)]
    bm = bmesh.new()
    q = bm.faces.new([bm.verts.new(place(face, a, o, b)) for a, b in pts])
    bm.normal_update()
    if q.normal.dot(Vector(place(face, 0, 1, 0))) < 0:
        q.normal_flip()
    back = [bm.verts.new(v.co - Vector(place(face, 0, 0.03, 0))) for v in q.verts]
    front = list(q.verts)
    for i in range(len(front)):
        k = (i + 1) % len(front)
        bm.faces.new((front[k], front[i], back[i], back[k]))
    return _raw(bm, "Disc", mat, 25.0)


def pane(face, u, z, w, h, o, cols=2, rows=3, frame=GREEND, glass=GLASS, bar_=0.07, back=False):
    """Finestra lleugera dins d'un forat: vidre i travessers, en dues malles. `z` és el centre."""
    slats(face, [(u, o, z, w, 0.02, h)], glass)                           # mai un sol pla: en unir la peça se'n podria girar la cara
    items = [(u + s * (w - bar_) / 2, o + 0.03, z, bar_, 0.07, h) for s in (-1, 1)] + [(u, o + 0.03, z + s * (h - bar_) / 2, w - 2 * bar_, 0.07, bar_) for s in (-1, 1)]
    items += [(u - w / 2 + w * i / cols, o + 0.03, z, bar_ * 0.7, 0.06, h - 2 * bar_) for i in range(1, cols)]
    items += [(u, o + 0.03, z - h / 2 + h * i / rows, w - 2 * bar_, 0.05, bar_ * 0.6) for i in range(1, rows)]
    slats(face, items, frame, back)


def big_door(face, u, o, w, h, mat=OAK, leaves=2, rows=3, trim=IRON):
    """Portalada de plafons en dues malles; `o` és el pla de la fulla. Ancora `door` 1 m enfora queda a càrrec de la peça."""
    many(face, [(u, o, h / 2, w, 0.08, h)], mat)
    pw, ph = w / leaves, h / rows
    many(face, [(u - w / 2 + pw * (i + 0.5), o + 0.06, ph * (k + 0.5), pw - 0.24, 0.07, ph - 0.22) for i in range(leaves) for k in range(rows)], mat, 0.86)
    many(face, [(u + s * 0.12, o + 0.10, 1.1, 0.05, 0.10, 0.30) for s in (-1, 1)], trim)


def urn(x, y, z, s=1.0, mat=ALAB):
    turn([(0, 0), (0.22 * s, 0), (0.22 * s, 0.10 * s), (0.10 * s, 0.18 * s), (0.27 * s, 0.50 * s), (0.22 * s, 0.68 * s), (0.08 * s, 0.86 * s), (0, 1.12 * s)], mat, (x, y, z), segs=7, angle=50)


def balusters(face, u0, u1, o, z, mat=ALAB, h=0.95, step=0.5, posts=4.0, t=0.24):
    """Balustrada lleugera: sòcol, passamà, daus cada `posts` m i balustres quadrats."""
    m, w = (u0 + u1) / 2, u1 - u0
    f(face, m, o - t / 2, z + 0.08, w, t, 0.16, mat, 0.0)
    f(face, m, o - t / 2, z + h - 0.06, w, t + 0.08, 0.13, mat, 0.0)
    n = max(1, round(w / posts))
    ps = [u0 + w * i / n for i in range(n + 1)]
    items = [(p, o - t / 2, z + h / 2, 0.34, t + 0.04, h - 0.14) for p in ps]
    k = int(w / step)
    items += [(u0 + w * (i + 0.5) / k, o - t / 2, z + h / 2, 0.13, 0.13, h - 0.26) for i in range(k) if min(abs(u0 + w * (i + 0.5) / k - p) for p in ps) > 0.25]
    many(face, items, mat, back=True)
    return ps


def giant(face, u, o, z0, z1, w=0.8, d=0.22, mat=ALAB):
    """Pilastra gegant amb basa i capitell corinti simplificat."""
    many(face, [(u, o + d / 2, (z0 + z1) / 2, w, d, z1 - z0), (u, o + d / 2, z0 + 0.22, w + 0.22, d + 0.22, 0.44), (u, o + d / 2, z1 - 0.07, w + 0.34, d + 0.30, 0.14)], mat)
    add(loft([[place(face, u - w / 2 - g, o, z), place(face, u + w / 2 + g, o, z), place(face, u + w / 2 + g, o + d + g, z), place(face, u - w / 2 - g, o + d + g, z)]
              for g, z in ((0.06, z1 - 1.0), (0.02, z1 - 0.94), (0.09, z1 - 0.52), (0.02, z1 - 0.48), (0.16, z1 - 0.13))], "Capitell", mat))


def corinthian(x, y, z0, z1, r=0.42, mat=ALAB, segs=14):
    """Columna gegant exempta amb capitell de dues fileres de fulles."""
    h = z1 - z0
    f("s", x, -y, z0 + r * 0.22, r * 2.9, r * 2.9, r * 0.44, mat, 0.0)
    turn([(r * 1.35, r * 0.44), (r * 1.35, r * 0.75), (r * 1.08, r * 0.95), (r, r * 1.25), (r * 0.99, h * 0.36), (r * 0.86, h - r * 2.55),
          (r * 1.0, h - r * 2.45), (r * 0.88, h - r * 2.3), (r * 1.12, h - r * 1.6), (r * 0.95, h - r * 1.55), (r * 1.45, h - r * 0.28)], mat, (x, y, z0), segs=segs, angle=38)
    f("s", x, -y, z1 - r * 0.15, r * 2.7, r * 2.7, r * 0.30, mat, 0.0)


def pan_roof(e0, e1, r0, r1, pitch=0.62, courses=2, thick=0.12, mat=TILEROOF):
    """Vessant de teula per a coberta grans: ona ampla i poques filades; e0->e1 és el ràfec i r0->r1 el carener."""
    e0, e1, r0, r1 = map(Vector, (e0, e1, r0, r1))
    n = max(2, round((e1 - e0).length / pitch)) * 2
    bm = bmesh.new()
    for c in range(courses):
        rows = []
        for v, lift in ((c / courses, 0.05), ((c + 1) / courses, 0.0)):
            rows.append([bm.verts.new(e0.lerp(e1, i / n).lerp(r0.lerp(r1, i / n), v) + Vector((0, 0, lift + (0.075 if i % 2 else 0.0)))) for i in range(n + 1)])
        lip = [bm.verts.new(v.co - Vector((0, 0, 0.14))) for v in rows[0]]
        for i in range(n):
            bm.faces.new((rows[0][i], rows[0][i + 1], rows[1][i + 1], rows[1][i]))
            bm.faces.new((lip[i], lip[i + 1], rows[0][i + 1], rows[0][i]))
    obj = new_object(bm, "Vessant", mat)
    if sum(q.normal.z for q in obj.data.polygons) < 0:
        obj.data.flip_normals()
    L._shade(obj, 40.0)
    add(obj)
    if thick:
        add(loft([[q + Vector((0, 0, d)) for q in (e0, e1, r1, r0)] for d in (-0.03, -0.03 - thick)], "Solera", mat))


def water(x0, x1, y0, y1, z0, z1, mat=WATERG):
    box((x1 - x0, y1 - y0, z1 - z0), ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), mat, 0.0)


def foam(points, seed=0, r=(0.10, 0.28), mat="MAT_KcGlassFrost", n=5):
    """Escuma: gotes aixafades al voltant dels punts donats."""
    rng = Random(seed)
    for x, y, z in points:
        for _ in range(n):
            k = rng.uniform(*r)
            ball(k, (x + rng.uniform(-0.4, 0.4), y + rng.uniform(-0.3, 0.3), z + k * 0.15), mat, (1.3, 1.1, 0.45), 6)


def many_top(items, z, h, mat):
    """Lloses (x, y, sx, sy) amb la base a `z`, en una sola malla."""
    bm = bmesh.new()
    for x, y, a, b in items:
        lo = [bm.verts.new((x + i * a / 2, y + j * b / 2, z)) for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        hi = [bm.verts.new((v.co.x, v.co.y, z + h)) for v in lo]
        bm.faces.new(hi)
        for i in range(4):
            bm.faces.new((lo[i], lo[(i + 1) % 4], hi[(i + 1) % 4], hi[i]))
    add(new_object(bm, "Lloses", mat))


def octagon_(r, turn_=pi / 8):
    k = r / cos(pi / 8)
    return [(k * cos(turn_ + tau * i / 8), k * sin(turn_ + tau * i / 8)) for i in range(8)]


# --- Obra lleugera: el mateix aspecte amb una quarta part dels triangles --------------------

def plain_wall(face, u0, u1, z0, z1, o0, o1, mat, holes=()):
    """`wall()` sense vèrtexs al mig del pany: el totxo queda del mateix to a tota la façana."""
    obj = add(wall(face, u0, u1, z0, z1, o0, o1, mat, holes, None, 0.0))
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.dissolve_limit(bm, angle_limit=0.02, verts=bm.verts, edges=bm.edges)
    bm.normal_update()
    inner = [v for v in bm.verts if v.link_faces and all(v.link_faces[0].normal.dot(q.normal) > 0.999 for q in v.link_faces)]
    bmesh.ops.dissolve_verts(bm, verts=inner)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])
    absorb(bm)
    bm.to_mesh(obj.data)
    bm.free()
    L._shade(obj, 32.0)
    return obj


def casement(face, hole, o, cols=2, rows=3, frame=JOINERY, surround=None, sill=ALAB, blind=0.0, shut=None, depth=0.24):
    """Finestra lleugera dins d'un forat: vidre, marc, ampit, persiana a mig baixar (`blind`) i porticons de lames (`shut`)."""
    u, z, w, h = hole
    pane(face, u, z, w, h, o - depth, cols, rows, frame)
    if blind:
        many(face, [(u, o - depth + 0.09, z + h / 2 - h * blind / 2, w - 0.04, 0.05, h * blind)], "MAT_KcPlanks")
    if sill:
        f(face, u, o - 0.04, z - h / 2 - 0.045, w + 0.24, 0.32, 0.09, sill, 0.0)
    if surround:
        many(face, [(u + s * (w / 2 + 0.09), o + 0.01, z + 0.09, 0.18, 0.10, h + 0.18) for s in (-1, 1)] + [(u, o + 0.03, z + h / 2 + 0.13, w + 0.46, 0.16, 0.20)], surround)
    if shut:
        off = w / 2 + (0.19 if surround else 0.01) + w / 4
        n, lw = 9, w / 2 - 0.03
        for s in (-1, 1):
            pts = [(o + 0.01, z - h / 2)]
            for i in range(n):
                p = h / n
                pts += [(o + 0.075, z - h / 2 + p * (i + 0.12)), (o + 0.045, z - h / 2 + p * (i + 0.92))]
            pts += [(o + 0.01, z + h / 2)]
            L._shade(add(loft([[place(face, u + s * off + q * (lw / 2 - 0.05), a, b) for a, b in pts] for q in (-1, 1)], "Lames", shut)), 20.0)
            many(face, [(u + s * off + q * (lw / 2 - 0.03), o + 0.045, z, 0.06, 0.10, h) for q in (-1, 1)], shut)


def small_balcony(face, u, o, z, w, out=0.70, slab=ALAB, rail=IRON, gap=0.17):
    """Balcó lleuger: llosa doble, dues mènsules i barana de barrots; `z` és el terra."""
    many(face, [(u, o + out / 2 - 0.02, z - 0.055, w, out + 0.04, 0.11), (u, o + out / 2 - 0.07, z - 0.15, w - 0.16, out - 0.10, 0.09)], slab, back=True)
    for s in (-1, 1):
        add(loft([[place(face, u + s * (w / 2 - 0.25) + d, a, b) for a, b in ((o - 0.02, z - 0.62), (o + 0.14, z - 0.52), (o + out * 0.72, z - 0.18), (o - 0.02, z - 0.18))] for d in (-0.06, 0.06)], "Mensula", slab))
    e, n = o + out - 0.06, round((w - 0.1) / gap)
    items = [(u - w / 2 + 0.05 + (w - 0.1) * i / n, e, z + 0.49, 0.018, 0.018, 0.96) for i in range(n + 1)]
    m = max(2, round(out / gap))
    items += [(u + s * (w / 2 - 0.05), o + (out - 0.06) * i / m, z + 0.49, 0.018, 0.018, 0.96) for s in (-1, 1) for i in range(1, m)]
    items += [(u, e, z + q, w - 0.06, 0.04, 0.035) for q in (0.08, 0.98)] + [(u + s * (w / 2 - 0.05), o + out / 2 - 0.03, z + q, 0.04, out - 0.06, 0.035) for s in (-1, 1) for q in (0.08, 0.98)]
    slats(face, items, rail, back=True)
    solid((w, out, 1.2) if face in "sn" else (out, w, 1.2), place(face, u, o + out / 2, z + 0.4))


def corner_stones(face, u, o, z0, z1, side, mat=ALAB, h=0.42):
    """Cadena de cantonada alternada, en una sola malla."""
    n = round((z1 - z0) / h)
    h = (z1 - z0) / n
    many(face, [(u + side * (0.28 if i % 2 else 0.19), o + 0.02, z0 + h * (i + 0.5), 0.56 if i % 2 else 0.38, 0.10, h - 0.02) for i in range(n)], mat)
