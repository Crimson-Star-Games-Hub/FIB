"""Elements compartits pels kits de ciutats i de faccions (a sobre de `city_parts` i `casco_parts`).

Convencions, com al Kit Ciudad: metres, base a z = 0, el davant mira a -Y. A les
façanes, `face` és 's' (davant), 'n', 'e' o 'w'; `u` va al llarg de la paret, `o` cap
enfora des de l'origen i `z` és l'alçada.
"""
from casco_parts import *  # noqa: F401,F403
from casco_parts import CORNICE, STRING, L, P  # noqa: F401
from casco_parts import text as _text


def text(string, loc, height, mat, depth=0.02, rot=(pi / 2, 0, 0), align="CENTER", res=2, squeeze=1.0):
    """Com `kit_lib.text`, però els rètols grossos porten corbes més fines: es llegeixen de prop i la O hi sortia hexagonal. `res=0` ho evita on no hi ha marge de triangles."""
    return _text(string, loc, height, mat, depth, rot, align, max(res, 4) if height >= 0.26 and res else res, squeeze)

BRASS, GOLD = "MAT_KcBrassPolished", "MAT_KcGoldDirty"


# --- Arcs --------------------------------------------------------------------

def arc_curve(kind, w, n=24):
    """Contorn d'un arc de llum `w`, del peu dret a l'esquerre: [(u, z)] amb z = 0 a l'arrencada.

    `kind`: 'mig' (mig punt), 'ferradura', 'apuntat', 'lobulat', 'carpanell' o 'escarser'.
    """
    r = w / 2
    if kind == "ferradura":
        # El cercle és més ample que els brancals: arrenca per sota del centre
        k, a0 = r * 1.12, -0.46
        lift = -k * sin(a0)
        return [(k * cos(a0 + (pi - 2 * a0) * i / n), lift + k * sin(a0 + (pi - 2 * a0) * i / n)) for i in range(n + 1)]
    if kind == "apuntat":
        # Dos arcs de radi 1,25·w
        k = w * 0.92
        c = k - r
        top = acos_(c / k)
        right = [(-c + k * cos(top * i / (n // 2)), k * sin(top * i / (n // 2))) for i in range(n // 2 + 1)]
        return right + [(-u, z) for u, z in reversed(right[:-1])]
    if kind == "lobulat":
        lobes, step = 7, 5
        out = []
        for i in range(lobes):
            a0, a1 = pi * i / lobes, pi * (i + 1) / lobes
            p0, p1 = Vector((r * cos(a0), r * 1.08 * sin(a0))), Vector((r * cos(a1), r * 1.08 * sin(a1)))
            mid, half = (p0 + p1) / 2, (p1 - p0) / 2
            nrm = Vector((half.y, -half.x))
            if nrm.dot(mid) < 0:
                nrm = -nrm
            for j in range(step + (i == lobes - 1)):
                t = pi * j / step
                q = mid - half * cos(t) + nrm * sin(t) * 0.62
                out.append((q.x, max(0.0, q.y)))
        return out
    rise = {"mig": r, "carpanell": r * 0.62, "escarser": r * 0.34}[kind]
    return [(r * cos(pi * i / n), rise * sin(pi * i / n)) for i in range(n + 1)]


def acos_(v):
    from math import acos
    return acos(max(-1.0, min(1.0, v)))


def arch_panel(face, u, z, w, h, z_spring, kind, o0, o1, mat, inner=None, n=24):
    """Omple un forat rectangular `w` × `h` (base a `z`) deixant-hi un arc que arrenca a `z_spring`.

    `inner` és la llum de l'arc (per defecte, gairebé tot el forat). Torna la corba en
    coordenades de façana, per resseguir-la amb `arch_band()`. Feu primer el forat a la
    paret amb `rect_hole(u, z, w, h)`.
    """
    curve = [(u + a, z_spring + b) for a, b in arc_curve(kind, inner or w - 0.04, n)]
    top, half = z + h, w / 2
    cu, cz = u, z_spring + 0.02

    def outer(p):
        dx, dz = p[0] - cu, p[1] - cz
        k = min(half / abs(dx) if abs(dx) > 1e-6 else 1e9, (top - cz) / dz if dz > 1e-6 else 1e9)
        return cu + dx * k, max(z_spring, cz + dz * k) if dz > 0 else z_spring
    pts = [(p, outer(p)) for p in curve]
    # Les cantonades de dalt han de ser un punt exacte, si no queda un tall
    ring_ = []
    for (p, q), (p2, q2) in zip(pts, pts[1:]):
        ring_.append((p, q))
        if (abs(q[1] - top) < 1e-6) != (abs(q2[1] - top) < 1e-6):
            side = half if (q[0] - u) + (q2[0] - u) > 0 else -half
            ring_.append((((p[0] + p2[0]) / 2, (p[1] + p2[1]) / 2), (u + side, top)))
    ring_.append(pts[-1])
    rings = [[place(face, a[0], o0, a[1]), place(face, a[0], o1, a[1]), place(face, b[0], o1, b[1]), place(face, b[0], o0, b[1])] for a, b in ring_]
    obj = add(loft(rings, "Carcanyol", mat))
    L._shade(obj, 35.0)
    if z_spring > z + 0.02:
        edge = (w - 2 * abs(curve[0][0] - u)) / 2
        if edge > 0.03:
            for s in (-1, 1):
                f(face, u + s * (half - edge / 2), (o0 + o1) / 2, (z + z_spring) / 2, edge, o1 - o0, z_spring - z, mat, 0.0)
    return curve


def rect_hole(u, z, w, h):
    """Forat per a `wall()`/`body()` a partir de la base, no del centre."""
    return (u, z + h / 2, w, h)


def arch_band(face, curve, o, width=0.16, depth=0.05, mat=STONE, feet=0.0):
    """Motllura que ressegueix una corba de `arch_panel()`; `feet` allarga els peus cap avall."""
    pts = [Vector(p) for p in curve]
    if feet:
        pts = [pts[0] - Vector((0, feet))] + pts + [pts[-1] - Vector((0, feet))]
    rings = []
    for i, p in enumerate(pts):
        a, b = pts[max(i - 1, 0)], pts[min(i + 1, len(pts) - 1)]
        d = (b - a).normalized()
        nrm = Vector((d.y, -d.x))
        q = p + nrm * width
        e = p + nrm * 0.004
        rings.append([place(face, e.x, o - 0.03, e.y), place(face, e.x, o + depth, e.y), place(face, q.x, o + depth, q.y), place(face, q.x, o - 0.03, q.y)])
    obj = add(loft(rings, "Rosca", mat))
    L._shade(obj, 35.0)
    return obj


def slim_column(x, y, z0, z1, r=0.075, mat="MAT_KcMarbleWhite", cap="MAT_KcYeseria", s=1.0):
    """Columneta nassarita: basa amb anells, fust prim i capitell cúbic."""
    h = z1 - z0
    c = 0.42 * s
    turn([(0, 0), (r * 1.8, 0), (r * 1.8, 0.05), (r * 1.25, 0.09), (r * 1.45, 0.12), (r, 0.17), (r * 0.96, h - c - 0.10),
          (r * 1.3, h - c - 0.08), (r * 1.3, h - c - 0.05), (r, h - c - 0.03), (r, h - c + 0.02), (0, h - c + 0.02)], mat, (x, y, z0), segs=14, angle=38)
    w0, w1 = r * 1.9, r * 4.2
    zc = z1 - c
    prof = [(w0, 0.0), (w0 * 1.15, c * 0.30), (w1 * 0.86, c * 0.52), (w1, c * 0.66), (w1, c * 0.86)]
    add(loft([[(x + sx * q / 2, y + sy * q / 2, zc + z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for q, z in prof], "Capitell", cap))
    f("s", x, -y, z1 - c * 0.07, w1 * 1.12, w1 * 1.12, c * 0.14, mat, 0.006)
    solid((max(0.2, r * 2), max(0.2, r * 2), h), (x, y, z0 + h / 2))


# --- Geometria d'estels ------------------------------------------------------

def star(r, inner=0.765, points=8, turn_=pi / 8):
    """Contorn d'un estel (octagrama per defecte)."""
    return [((r if i % 2 == 0 else r * inner) * cos(turn_ + pi * i / points), (r if i % 2 == 0 else r * inner) * sin(turn_ + pi * i / points)) for i in range(points * 2)]


def star_plate(face, u, o, z, r, depth, mat, points=8, turn_=0.0):
    """Estel pla de poc gruix sobre una façana."""
    return add(flat(face, [(u + a, z + b) for a, b in star(r, 0.765, points, turn_)], o, o + depth, mat, "Estel"))


def star_ring(face, u, o, z, r, bar_, depth, mat, turn_=0.0):
    """Marc en forma d'estel de vuit puntes."""
    a, b = star(r, turn_=turn_), star(r - bar_, turn_=turn_)
    rings = [[place(face, u + p[0], o, z + p[1]), place(face, u + p[0], o + depth, z + p[1]), place(face, u + q[0], o + depth, z + q[1]), place(face, u + q[0], o, z + q[1])] for p, q in zip(a, b)]
    bm_obj = _closed_loft(rings, "MarcEstel", mat)
    L._shade(bm_obj, 20.0)
    return add(bm_obj)


def _closed_loft(rings, name, mat):
    """Com `loft`, però l'últim anell es torna a unir amb el primer."""
    import bmesh
    bm = bmesh.new()
    rows = [[bm.verts.new(p) for p in r] for r in rings]
    n = len(rows[0])
    for a, b in zip(rows, rows[1:] + rows[:1]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    return new_object(bm, name, mat)


def star_screen(face, u, o, z, w, h, cell=0.5, bar_=0.035, depth=0.05, mat=BRASS, back=None, frame=True):
    """Gelosia d'estels: marcs que es toquen per les puntes. (u, z) és el centre; `back`, el vidre o la placa."""
    nx, nz = max(1, round(w / cell)), max(1, round(h / cell))
    cw, ch = w / nx, h / nz
    r = min(cw, ch) / 2
    if back:
        f(face, u, o - 0.012, z, w, 0.024, h, back, 0.0)
    for i in range(nx):
        for k in range(nz):
            cu, cz = u - w / 2 + cw * (i + 0.5), z - h / 2 + ch * (k + 0.5)
            star_ring(face, cu, o, cz, r * 1.005, bar_, depth, mat)
            for a in (pi / 4, 3 * pi / 4):
                du, dz = cos(a) * r, sin(a) * r
                for s in (-1, 1):
                    add(bar3(place(face, cu + s * du * 0.80, o + depth * 0.45, cz + s * dz * 0.80), place(face, cu + s * du * 1.41, o + depth * 0.45, cz + s * dz * 1.41), bar_, depth * 0.8, mat, 0.0))
    if frame:
        for s in (-1, 1):
            f(face, u + s * (w / 2 + bar_ * 0.6), o + depth * 0.4, z, bar_ * 1.8, depth * 1.5, h + bar_ * 4, mat, 0.004)
            f(face, u, o + depth * 0.4, z + s * (h / 2 + bar_ * 0.9), w + bar_, depth * 1.5, bar_ * 1.8, mat, 0.004)


def star_lamp(loc, r=0.22, glow="MAT_KcLampTecWarm", mat=BRASS, rod=0.0, light=True):
    """Fanal d'estel de vuit puntes (dos cubs creuats) amb arestes de llautó; penja si `rod` > 0."""
    x, y, z = loc
    for a in (0, pi / 4):
        with group((x, y, z), (0, 0, a)):
            add(L.box((r * 1.28, r * 1.28, r * 1.5), (0, 0, 0), mat_name=glow, bevel=0.0))
            for sx in (-1, 1):
                for sy in (-1, 1):
                    add(L.box((r * 0.10, r * 0.10, r * 1.62), (sx * r * 0.64, sy * r * 0.64, 0), mat_name=mat, bevel=0.0))
            for s in (-1, 1):
                add(L.box((r * 1.40, r * 1.40, r * 0.09), (0, 0, s * r * (0.79 if a else 0.80)), mat_name=mat, bevel=0.0))
    turn([(0, 0), (r * 0.8, 0), (r * 0.35, r * 0.35), (0, r * 0.7)], mat, (x, y, z + r * 0.80), segs=8, angle=20)
    if rod:
        add(L.cylinder(0.010, rod, (x, y, z + r * 1.4 + rod / 2), mat_name=mat, segments=6))
    if light:
        anchor("light", (x, y, z - r))


# --- Coronaments i cúpules -----------------------------------------------------

def merlons(face, u0, u1, o, z, t=0.45, w=0.62, gap=0.55, h=0.75, cap=0.35, mat=STONE, capmat=None):
    """Merlets; amb `cap` porten caputxa piramidal (els d'Al-Andalus)."""
    n = max(1, round((u1 - u0 + gap) / (w + gap)))
    step = (u1 - u0 - w) / max(1, n - 1)
    for i in range(n):
        c = u0 + w / 2 + step * i if n > 1 else (u0 + u1) / 2
        f(face, c, o - t / 2, z + h / 2, w, t, h, mat, 0.02)
        if cap:
            q = [(-w / 2 - 0.03, -t - 0.03), (w / 2 + 0.03, -t - 0.03), (w / 2 + 0.03, 0.03), (-w / 2 - 0.03, 0.03)]
            tip = [(a * 0.08, -t / 2 + (b + t / 2) * 0.08) for a, b in q]
            add(loft([[place(face, c + a, o + b, z + h) for a, b in q], [place(face, c + a, o + b, z + h + 0.06) for a, b in q], [place(face, c + a, o + b, z + h + cap) for a, b in tip]], "Caputxa", capmat or mat))


def dome(x, y, z, r, h, mat, segs=28, ribs=0, ribmat=STONE, rib=0.10, bulge=1.0, lantern=0.0, rings_=9):
    """Cúpula de radi `r` i alçada `h`; `bulge` > 1 la fa bulbosa. Amb `ribs` hi posa nervis."""
    prof = [(r * cos(pi / 2 * i / rings_) ** (1 / bulge if bulge > 1 else 1), h * sin(pi / 2 * i / rings_)) for i in range(rings_ + 1)]
    if bulge > 1:
        prof = [(q * (1 + (bulge - 1) * 0.55 * sin(pi * min(1.0, k / h * 1.25))), k) for q, k in prof]
    prof[-1] = (0, h)
    turn(prof, mat, (x, y, z), segs=segs, angle=60)
    for i in range(ribs):
        a = tau * i / ribs
        add(tube([(x + (q + rib * 0.15) * cos(a), y + (q + rib * 0.15) * sin(a), z + k) for q, k in prof[:-1]] + [(x, y, z + h + rib * 0.2)], rib / 2, ribmat, 1, 6))
    if lantern:
        s = lantern
        turn([(0, 0), (0.50 * s, 0), (0.50 * s, 0.12 * s), (0.36 * s, 0.16 * s), (0.36 * s, 0.9 * s), (0.52 * s, 0.95 * s), (0.52 * s, 1.05 * s), (0.40 * s, 1.15 * s), (0.12 * s, 1.6 * s), (0.05 * s, 1.7 * s), (0, 2.3 * s)], ribmat, (x, y, z + h - 0.08 * s), segs=12)
        for i in range(8):
            a = tau * i / 8
            add(L.box((0.13 * s, 0.03, 0.5 * s), (x + 0.355 * s * cos(a), y + 0.355 * s * sin(a), z + h + 0.45 * s), rot=(0, 0, a + pi / 2), mat_name=DARK, bevel=0.0))


def finial(x, y, z, s=1.0, mat=BRASS, points=8):
    """Yamur: tres boles de més gran a més petita i un estel."""
    turn([(0.03, 0), (0.03, 0.1), (0.15, 0.22), (0.03, 0.36), (0.03, 0.42), (0.11, 0.51), (0.03, 0.62), (0.03, 0.66), (0.075, 0.74), (0.02, 0.82), (0.012, 1.0), (0, 1.0)], mat, (x, y, z), segs=12, angle=60)
    for obj in P[-1:]:
        obj.scale = (s, s, s)
    bpy.context.view_layer.update()


# --- Ferro, foc i teles --------------------------------------------------------

def horn(base_, tip, r=0.10, bow=(0, 0, 0.25), mat="MAT_KcHornBone", n=9):
    """Banya corba de `base_` a `tip`; `bow` és cap on fa la panxa."""
    a, b, c = Vector(base_), Vector(tip), Vector(bow)
    pts = [a.lerp(b, i / n) + c * (4 * (i / n) * (1 - i / n)) for i in range(n + 1)]
    rows = []
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, n)] - pts[max(i - 1, 0)]).normalized()
        side = d.cross(Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((1, 0, 0))).normalized()
        up = side.cross(d)
        k = r * max(0.05, (1 - i / n) ** 0.75)
        rows.append([p + (side * cos(tau * j / 8) + up * sin(tau * j / 8)) * k for j in range(8)])
    obj = add(loft(rows, "Banya", mat))
    L._shade(obj, 50.0)
    return obj


def bull_skull(loc, s=1.0, yaw=0.0, span=1.0, mat="MAT_KcHornBone", horns="MAT_KcHornDark"):
    """Crani de toro amb banyes, mirant a -Y; `loc` és entre els ulls i `s` = 1 fa 0,6 m d'alt."""
    with group(loc, (0, 0, yaw), s):
        prof = [(-0.10, 0.22, 0.17, 0.14), (0.02, 0.24, 0.19, 0.16), (0.14, 0.20, 0.17, 0.13), (0.26, 0.13, 0.13, 0.10), (0.40, 0.10, 0.10, 0.08), (0.46, 0.085, 0.06, 0.05)]
        rows = [[(w * cos(tau * j / 12), -0.02 - d * 0.55 + d * sin(tau * j / 12), -z) for j in range(12)] for z, w, d, _ in prof]
        L._shade(add(loft(rows, "Crani", mat)), 50.0)
        for q in (-1, 1):
            ball(0.062, (q * 0.155, -0.155, -0.045), "MAT_Charcoal", (1, 0.6, 1.1), 10)
            ball(0.030, (q * 0.040, -0.125, -0.41), "MAT_Charcoal", (0.8, 0.8, 1.6), 8)
            horn((q * 0.16, -0.05, 0.07), (q * 0.62 * span, -0.18, 0.42), 0.062, (q * 0.16 * span, 0, -0.10), horns)


def flames(x, y, z, r=0.3, h=0.7, n=9, seed=0, light=True):
    """Foc baix-poli emissiu, amb brases; ancora `light` i `smoke`."""
    rng = Random(seed)
    for i in range(n):
        a, d = tau * i / n + rng.uniform(-0.3, 0.3), r * 0.75 * rng.random() ** 0.5
        k = h * rng.uniform(0.45, 1.0) * (1.1 - d / r * 0.5)
        w = r * rng.uniform(0.16, 0.30)
        cx, cy = x + d * cos(a), y + d * sin(a)
        lean = Vector((rng.uniform(-0.12, 0.12), rng.uniform(-0.12, 0.12), 0)) * h
        rows = []
        for t, q in ((0, 0.6), (0.18, 1.0), (0.45, 0.72), (0.75, 0.30), (1.0, 0.02)):
            c = Vector((cx, cy, z + k * t)) + lean * t * t * (1 if i % 2 else -1)
            rows.append([c + Vector((cos(tau * j / 5 + t * 2), sin(tau * j / 5 + t * 2), 0)) * w * q for j in range(5)])
        L._shade(add(loft(rows, "Flama", "MAT_KcLampFire")), 80.0)
    if light:
        anchor("light", (x, y, z + h * 0.6))
        anchor("smoke", (x, y, z + h))


def banner(face, u, o, z, w, h, mat=CLOTH, tails=0, wave=0.05, seed=0, torn=0.0, rod=BRASS):
    """Estendard penjat d'una barra: `z` és el cap de dalt. `tails` 2 el talla en cua d'oreneta."""
    rng = Random(seed)
    ph, tear = rng.uniform(0, tau), [rng.random() for _ in range(13)]

    def fn(a, b):
        drop = h
        if tails:
            drop -= h * 0.14 * (1 - abs(2 * a - 1))
        if torn:
            drop -= h * torn * tear[int(a * 12)]
        return place(face, u + (a - 0.5) * w, o + 0.05 + wave * b * (0.6 + 0.4 * sin(a * tau * 1.5 + ph)) * (1 + 0.4 * sin(b * 7 + ph)), z - drop * b)
    sheet(fn, 12, max(6, int(h / 0.35)), 0.012, mat)
    if rod:
        a, b = place(face, u - w / 2 - 0.12, o + 0.05, z + 0.01), place(face, u + w / 2 + 0.12, o + 0.05, z + 0.01)
        pipe([a, b], 0.022, rod, 0.0, 8)
        for p in (a, b):
            ball(0.042, p, rod, segs=8)
        for s in (-1, 1):
            f(face, u + s * w * 0.36, o + 0.02, z + 0.01, 0.04, 0.10, 0.05, rod, 0.0)


def pole_flag(x, y, z0, h, w=1.8, fh=1.2, mat=CLOTH, pole=STEEL, r=0.04, yaw=0.0, seed=0, top=True):
    """Pal amb bandera que voleia cap a `yaw`; ancora `rail` al cap de dalt."""
    turn([(0, 0), (r * 1.6, 0), (r * 1.6, 0.12), (r, 0.16), (r * 0.7, h), (0, h)], pole, (x, y, z0), segs=10)
    if top:
        ball(r * 1.7, (x, y, z0 + h + r), pole, segs=10)
    d, n = Vector((cos(yaw), sin(yaw), 0)), Vector((-sin(yaw), cos(yaw), 0))
    ph = Random(seed).uniform(0, tau)

    def fn(a, b):
        amp = 0.13 * a
        p = Vector((x, y, z0 + h - 0.12 - fh * b - 0.18 * a * a)) + d * (r + a * w * 0.96) + n * amp * sin(a * 6.5 + b * 1.1 + ph)
        return p
    sheet(fn, 16, 7, 0.010, mat)
    solid((max(0.12, r * 2), max(0.12, r * 2), h), (x, y, z0 + h / 2))


# --- Emblemes de facció ----------------------------------------------------------

def emblem_cde(face, u, o, z, r=0.3, mat="MAT_KcCdeWhite", depth=0.03):
    """Confederació de l'Ebre: mitja roda dentada sobre tres línies d'aigua."""
    pts = [(-r, 0.0)]
    n = 7
    for i in range(n):
        a0 = pi - pi * i / n
        for k, q in ((0.00, 0.84), (0.22, 0.84), (0.30, 1.0), (0.70, 1.0), (0.78, 0.84)):
            a = a0 - pi / n * k
            pts.append((r * q * cos(a), r * q * sin(a)))
    pts += [(r * 0.84, 0.0), (r * 0.50, 0.0)] + [(r * 0.50 * cos(pi * i / 8), r * 0.50 * sin(pi * i / 8)) for i in range(1, 8)] + [(-r * 0.50, 0.0)]
    pts = pts[1:]
    add(flat(face, [(u + a, z + b + r * 0.10) for a, b in pts], o, o + depth, mat, "Roda"))
    for k in range(3):
        w, zz = r * (1.0 - 0.18 * k), z - r * (0.14 + 0.26 * k)
        line = [(-w + 2 * w * i / 12, r * 0.055 * sin(i * pi / 3 + k)) for i in range(13)]
        add(flat(face, [(u + a, zz + b) for a, b in line] + [(u + a, zz + b - r * 0.11) for a, b in reversed(line)], o, o + depth, mat, "Aigua"))


def emblem_tec(face, u, o, z, r=0.3, mat=BRASS, core="MAT_KcGlazeTurquoise", depth=0.03):
    """Tecnat: estel de vuit puntes amb un altre estel a dins."""
    star_plate(face, u, o, z, r, depth, mat)
    star_plate(face, u, o + depth, z, r * 0.66, depth * 0.6, core, turn_=pi / 8)
    star_plate(face, u, o + depth * 1.6, z, r * 0.30, depth * 0.6, mat)


def emblem_sco(face, u, o, z, r=0.3, mat=BRASS, depth=0.03, field="MAT_KcScoGreen"):
    """Sindicat Comercial: moneda amb balança."""
    disc = [(r * cos(tau * i / 28), r * sin(tau * i / 28)) for i in range(28)]
    add(flat(face, [(u + a, z + b) for a, b in disc], o, o + depth, mat, "Moneda"))
    add(flat(face, [(u + a * 0.86, z + b * 0.86) for a, b in disc], o + depth * 0.5, o + depth * 1.25, field, "Camp"))
    q = o + depth * 1.4
    f(face, u, q, z - r * 0.02, r * 0.09, depth, r * 1.10, mat, 0.0)
    f(face, u, q, z + r * 0.42, r * 1.10, depth, r * 0.08, mat, 0.0)
    f(face, u, q, z - r * 0.56, r * 0.55, depth, r * 0.10, mat, 0.0)
    for s in (-1, 1):
        for t in (-0.16, 0.16):
            add(bar3(place(face, u + s * r * 0.50, q, z + r * 0.40), place(face, u + r * (s * 0.50 + t), q, z - r * 0.02), r * 0.025, r * 0.025, mat, 0.0))
        cup = [(u + s * r * 0.50 + r * 0.22 * cos(pi + pi * i / 8), z - r * 0.02 + r * 0.16 * sin(pi + pi * i / 8)) for i in range(9)]
        add(flat(face, cup, q - depth / 2, q + depth / 2, mat, "Plat"))


def inventory_plate(face, u, o, z, words, h=0.11, board="MAT_KcCdeWhite", ink="MAT_KcCdeSteelDark"):
    """Placa esmaltada amb número d'inventari de la CdE (p. ex. «CE-0417»)."""
    w = h * 0.80 * len(words) + h * 0.7
    f(face, u, o + 0.008, z, w, 0.016, h * 1.7, board, 0.003)
    yaw = {"s": 0, "e": pi / 2, "n": pi, "w": -pi / 2}[face]
    text(words, place(face, u, o + 0.020, z - h / 2), h, ink, 0.008, (pi / 2, 0, yaw), res=1)


# --- Aigua i façanes ----------------------------------------------------------------

def crust(face, u0, u1, o, z0, z1, seed=0, mat="MAT_KcMussels", thick=0.05):
    """Crosta de musclos i algues enganxada a una paret, amb la vora de dalt irregular."""
    rng = Random(seed)
    n = max(4, int((u1 - u0) / 0.28))
    top = [z1 - (z1 - z0) * 0.35 * rng.random() ** 1.5 for _ in range(n + 1)]
    m = max(2, int((z1 - z0) / 0.4))
    bulge = [[thick * rng.uniform(0.35, 1.0) for _ in range(m + 1)] for _ in range(n + 1)]
    import bmesh
    bm = bmesh.new()
    front = [[bm.verts.new(place(face, u0 + (u1 - u0) * i / n, o + bulge[i][k] * (0.15 if k == m or i in (0, n) else 1.0), z0 + (top[i] - z0) * k / m)) for k in range(m + 1)] for i in range(n + 1)]
    back = [[bm.verts.new(place(face, u0 + (u1 - u0) * i / n, o - 0.03, z0 + (top[i] - z0) * k / m)) for k in range(m + 1)] for i in range(n + 1)]
    for i in range(n):
        for k in range(m):
            bm.faces.new((front[i][k], front[i + 1][k], front[i + 1][k + 1], front[i][k + 1]))
            bm.faces.new((back[i][k], back[i][k + 1], back[i + 1][k + 1], back[i + 1][k]))
        bm.faces.new((front[i][m], front[i + 1][m], back[i + 1][m], back[i][m]))
        bm.faces.new((front[i][0], back[i][0], back[i + 1][0], front[i + 1][0]))
    for i in (0, n):
        for k in range(m):
            bm.faces.new((front[i][k], front[i][k + 1], back[i][k + 1], back[i][k]))
    obj = new_object(bm, "Crosta", mat)
    L._shade(obj, 60.0)
    return add(obj)


def bays(x0, x1, n):
    """Centres de `n` trams iguals entre `x0` i `x1`."""
    return [x0 + (x1 - x0) * (i + 0.5) / n for i in range(n)]


def cobbles_step(x0, x1, y0, y1, z, mat="MAT_KcCobble", edge="MAT_KcStoneAlabaster", rise=0.16):
    """Graó ample empedrat amb la vora de pedra (carrers costeruts)."""
    add(L.box((x1 - x0, y1 - y0, rise), ((x0 + x1) / 2, (y0 + y1) / 2, z + rise / 2), mat_name=mat, bevel=0.0))
    add(L.box((x1 - x0 + 0.01, 0.20, rise + 0.02), ((x0 + x1) / 2, y0 + 0.09, z + rise / 2 + 0.012), mat_name=edge, bevel=0.02))


# --- Fullatge -----------------------------------------------------------------------

PLANE_LEAF = ((0.0, 0.0), (0.30, -0.52), (0.46, -0.20), (1.0, 0.0), (0.46, 0.20), (0.30, 0.52))
OVAL_LEAF = ((0.0, 0.0), (0.28, -0.17), (0.68, -0.16), (1.0, 0.0), (0.68, 0.16), (0.28, 0.17))


def leafage(points, seed, size, mats, droop=0.10, flat_=False, shape=PLANE_LEAF):
    """Fulles de dues cares amb silueta pròpia (plàtan i parra, o ovalada), en una malla per material; cada punt és (posició, direcció)."""
    rng = Random(seed)
    meshes = {m: bmesh.new() for m in mats}
    for p, d in points:
        ln = rng.uniform(*size)
        up = Vector((0, 0, 1)) if flat_ else Vector((rng.uniform(-.5, .5), rng.uniform(-.5, .5), 1))
        d = (d + Vector((rng.gauss(0, .35), rng.gauss(0, .35), rng.gauss(0, .25))) * (0 if flat_ else 1)).normalized()
        side = d.cross(up)
        side = side.normalized() if side.length > 0.05 else Vector((1, 0, 0))
        n = side.cross(d).normalized()
        co = [p + d * u * ln + side * v * ln + n * (0.10 * abs(v) - 0.05 * u) * ln - Vector((0, 0, droop * u * u)) for u, v in shape]
        bm = meshes[mats[rng.randrange(len(mats))]]
        for back in (False, True):
            vs = [bm.verts.new(q - n * (0.003 if back else 0.0)) for q in co]
            for t in ((0, 1, 2), (0, 2, 3), (0, 3, 4), (0, 4, 5)):
                bm.faces.new([vs[k] for k in (reversed(t) if back else t)])
    for m, bm in meshes.items():
        L._shade(add(new_object(bm, "Fulles", m)), 60.0)
