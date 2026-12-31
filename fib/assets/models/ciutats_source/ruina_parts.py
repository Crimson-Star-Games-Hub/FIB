"""Edificis destruïts de les ciutats: parets que es trenquen segons un perfil, forjats esllavissats, armadures i runa.

`ruin()` fa la casa sencera a partir de quatre perfils `[(t, alçada), ...]`, amb t de 0 a 1 al llarg de la cara
(de x0 a x1 a 's' i 'n'; de davant a darrere a 'e' i 'w'). La runa mai no surt més de `skirt` metres de la línia
de façana i allà no té col·lisió: la vorera sempre queda lliure.
"""
from bcn_parts import *  # noqa: F401,F403
from bcn_parts import L
from city_parts import RUST
from mathutils import noise

BURNT, PLASTER, DUST, REBAR = "MAT_KcStoneSmoked", "MAT_RuinPlaster", "MAT_Dust", RUST
SLAB, CHAR = "MAT_KcConcreteStained", "MAT_KcPlanksGrey"
PAPERS = ("MAT_KcStuccoRose", "MAT_KcStuccoBlue", "MAT_KcStuccoGreen", "MAT_KcStuccoCream", "MAT_KcTileCream")


def along(points, t):
    """Alçada del perfil al punt t, en línia recta entre punts."""
    for (a, ha), (b, hb) in zip(points, points[1:]):
        if t <= b:
            return ha + (hb - ha) * (t - a) / max(b - a, 1e-6)
    return points[-1][1]


def broken(face, u0, u1, o0, o1, z0, mat, prof, holes=(), seed=0, step=0.42, drop=0.0):
    """Mur trencat per dalt: només hi ha les cel·les que queden sota `prof(u)`, amb la vora esmossada."""
    rng = Random(seed)
    spans = [(u - w / 2, u + w / 2, z - h / 2, z + h / 2) for u, z, w, h in holes]
    n = max(2, round((u1 - u0) / step))
    us = grid(u0, u1, (u1 - u0) / n, [v for s in spans for v in s[:2]], 0.12)
    tops = [prof((a + b) / 2) - drop + rng.uniform(-0.34, 0.34) for a, b in zip(us, us[1:])]
    lo, hi = max(z0 + 0.3, min(tops) - 0.5), max(max(tops), z0 + 0.6)
    marks = [v for s in spans for v in s[2:] if z0 < v < hi]
    zs = grid(z0, lo, 3.2, marks, 0.10)[:-1] + grid(lo, hi, step * 0.82, [m for m in marks if m > lo], 0.12)
    cells = {(i, k) for i in range(len(us) - 1) for k in range(len(zs) - 1)
             if (zs[k] + zs[k + 1]) / 2 < tops[i] and not any(a < (us[i] + us[i + 1]) / 2 < b and c < (zs[k] + zs[k + 1]) / 2 < d for a, b, c, d in spans)}
    # Res penjat a l'aire: cada cel·la ha d'arribar a terra per veïnes
    keep, todo = set(), [c for c in cells if c[1] == 0]
    while todo:
        c = todo.pop()
        if c in keep or c not in cells:
            continue
        keep.add(c)
        todo += [(c[0] + 1, c[1]), (c[0] - 1, c[1]), (c[0], c[1] + 1), (c[0], c[1] - 1)]
    cells = keep
    if not cells:
        return None
    bm, seen = bmesh.new(), {}

    def at(i, k, o):
        if (i, k, o) not in seen:
            near = [(i - a, k - b) in cells for a in (0, 1) for b in (0, 1)]
            du = dz = 0.0
            if k > 0 and 0 < i < len(us) - 1 and not all(near) and not any(abs(us[i] - s[0]) < .03 or abs(us[i] - s[1]) < .03 for s in spans if s[2] - .1 < zs[k] < s[3] + .1) \
                    and not any(s[0] - .1 < us[i] < s[1] + .1 and (abs(zs[k] - s[2]) < .03 or abs(zs[k] - s[3]) < .03) for s in spans):
                q = Random(i * 977 + k * 13 + seed)
                du, dz = q.uniform(-0.13, 0.13), q.uniform(-0.13, 0.13)
            seen[(i, k, o)] = bm.verts.new(place(face, us[i] + du, o, zs[k] + dz))
        return seen[(i, k, o)]
    for i, k in cells:
        for o in (o0, o1):
            bm.faces.new([at(i, k, o), at(i + 1, k, o), at(i + 1, k + 1, o), at(i, k + 1, o)])
        for near, p, q in (((i - 1, k), (i, k), (i, k + 1)), ((i + 1, k), (i + 1, k), (i + 1, k + 1)),
                           ((i, k - 1), (i, k), (i + 1, k)), ((i, k + 1), (i, k + 1), (i + 1, k + 1))):
            if near not in cells:
                bm.faces.new([at(*p, o0), at(*q, o0), at(*q, o1), at(*p, o1)])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    obj = L._finish_part(new_object_(bm, "MurTrencat", mat), mat, 0.0, 1, 32.0)
    return add(obj)


def new_object_(bm, name, mat):
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    L._assign(obj, mat)
    return obj


def rugged(h, x, y, seed):
    """Alçada d'un vessant amb el soroll de la runa."""
    return max(0.02, h * (1.0 + 0.40 * noise.noise(Vector((x * 1.1, y * 1.1, seed))) + 0.22 * noise.noise(Vector((x * 3.1, y * 3.1, seed + 5)))))


def slope(x0, x1, y0, y1, height, seed=0, mat=RUIN, nx=16, ny=12, edge=0.02):
    """Vessant de runa: `height(x, y)` amb soroll, tancat per sota i amb els costats a terra."""
    bm = bmesh.new()
    top = []
    for i in range(nx + 1):
        row = []
        for j in range(ny + 1):
            x, y = x0 + (x1 - x0) * i / nx, y0 + (y1 - y0) * j / ny
            h = height(x, y)
            h = rugged(h, x, y, seed) if h > 0.03 else max(edge, h)
            row.append(bm.verts.new((x, y, h)))
        top.append(row)
    for i in range(nx):
        for j in range(ny):
            bm.faces.new((top[i][j], top[i + 1][j], top[i + 1][j + 1], top[i][j + 1]))
    rim = [top[i][0] for i in range(nx + 1)] + [top[nx][j] for j in range(1, ny + 1)] + [top[i][ny] for i in range(nx - 1, -1, -1)] + [top[0][j] for j in range(ny - 1, 0, -1)]
    low = [bm.verts.new((v.co.x, v.co.y, -0.04)) for v in rim]
    for k in range(len(rim)):
        q = (k + 1) % len(rim)
        bm.faces.new((rim[k], low[k], low[q], rim[q]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    obj = new_object_(bm, "Vessant", mat)
    L._shade(obj, 26.0)
    return add(obj)


def rods(p, d, n, rng, length=0.9, spread=0.35):
    """Manyoc d'armadura torta que surt d'un forjat trencat."""
    out = []
    for i in range(n):
        a = Vector(p) + Vector((rng.uniform(-spread, spread), rng.uniform(-spread, spread) * abs(d[0]), 0))
        b = a + Vector(d) * length * rng.uniform(0.4, 0.8)
        c = b + Vector((rng.uniform(-.25, .25), rng.uniform(-.15, .15), rng.uniform(-0.65, 0.12))) * length
        out.append([a - Vector(d) * 0.25, b, c])
    bars(out, 0.028, REBAR)


def tilted(center, size, rot, mat=SLAB, seed=0):
    """Llosa caiguda, amb la vora mossegada i armadura."""
    rng = Random(seed)
    w, d, t = size
    pts = []
    for ax, ay, bx, by in ((-1, -1, 1, -1), (1, -1, 1, 1), (1, 1, -1, 1), (-1, 1, -1, -1)):
        for k in range(4):
            q = k / 4
            j = rng.uniform(-0.16, 0.10) if k else -0.05
            pts.append(((ax + (bx - ax) * q) * (w / 2 + j), (ay + (by - ay) * q) * (d / 2 + j)))
    with group(center, rot):
        obj = loft([[(x, y, z) for x, y in pts] for z in (-t / 2, t / 2)], "Llosa", mat)
        L._shade(obj, 30.0)
        add(obj)
        rods((w / 2 - 0.1, 0, 0), (1, 0, 0), 4, rng, 0.55, 0.5)


def ruin(x0, x1, y0, y1, prof, floors, mat, holes, seed=0, t=0.42, skin_=None, inner=RUIN, heap=(1.6, 2.6), skirt=1.1,
         burnt=0.0, dress=PALE, frames=True, base=None, slabs=True):
    """Casa destruïda. `prof` i `holes` per cara; `floors`: [(z, xa, xb, caiguda)] forjats que queden.

    `skin_`: arrebossat per davant del totxo, que ha caigut més avall. `base`: (alçada, material) de la planta baixa.
    `heap`: alçada de la runa a davant i a darrere. `burnt`: part de forats amb sutge a dalt."""
    rng = Random(seed + 77)
    W, D = x1 - x0, y1 - y0
    cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
    at_ = {"s": (x0, x1, -y0), "n": (x0, x1, y1), "e": (y0 + t, y1 - t, x1), "w": (y0 + t, y1 - t, -x0)}

    def tall(face):
        a, b, _ = at_[face]
        return lambda u: along(prof[face], (u - a) / (b - a))
    for k, face in enumerate("snew"):
        if face not in prof:
            continue
        a, b, o = at_[face]
        fn, hs = tall(face), holes.get(face, [])
        z0 = -0.05
        if base and face in "sn":
            zb, mb = base
            low = lambda u, fn=fn: min(fn(u), zb)                      # noqa: E731
            broken(face, a, b, o - t, o, z0, mb, low, [h for h in hs if h[1] - h[3] / 2 < zb], seed + k)
            if max(fn(a + (b - a) * i / 20) for i in range(21)) > zb + 0.8:
                broken(face, a, b, o - t, o - 0.02, zb - 0.45, mat, lambda u, fn=fn: fn(u) if fn(u) > zb + 0.4 else zb - 0.8, [h for h in hs if h[1] - h[3] / 2 > zb - 0.5], seed + k + 9)
                boxes(face, [(a + (b - a) * (i + .5) / 6, o + 0.03, zb - 0.02, (b - a) / 6 - 0.03, 0.22, 0.2) for i in range(6) if fn(a + (b - a) * (i + .5) / 6) > zb + 0.8] or [(a + .3, o - .1, .3, .2, .1, .2)], dress)
        else:
            broken(face, a, b, o - t, o, z0, inner if face in "ew" else mat, fn, hs, seed + k)
        if skin_ and face in "sn":
            zb = base[0] if base else 0.0
            broken(face, a + 0.03, b - 0.03, o - 0.04, o + 0.035, zb + 0.1, skin_,
                   lambda u, fn=fn: fn(u) - 0.5 - 1.8 * abs(noise.noise(Vector((u * 0.7, seed, 2)))), [h for h in hs if h[1] - h[3] / 2 > zb - 0.5], seed + k + 20)
        # Brancals, ampits, restes de finestra, taulons i sutge
        sill, wood, dark = [], [], []
        for i, (u, z, w, h) in enumerate(hs):
            if min(fn(u - w / 2), fn(u + w / 2)) < z + h / 2 + 0.5:
                continue
            if face in "sn":
                sill += [(u, o + 0.05, z - h / 2 - 0.05, w + 0.36, 0.26, 0.12), (u, o + 0.03, z + h / 2 + 0.12, w + 0.40, 0.16, 0.22)]
            r = rng.random()
            if burnt and r < burnt:
                for q in range(2):
                    patch(face, u + rng.uniform(-.1, .1), o + 0.04, z + h / 2 + 0.75 + 0.3 * q, w * (1.5 - .35 * q), 1.5 + .5 * q, i * 3 + q + seed, BURNT, 21, 0.006 + 0.007 * q)
            elif r > 0.80:
                wood += [(u + rng.uniform(-.05, .05), o + 0.03, z - h / 2 + 0.3 + (h - 0.4) * j / 4, w + 0.3, 0.05, 0.2) for j in range(5) if rng.random() < 0.8]
            if frames and r < 0.72:
                dark += [(u - w / 2 + 0.05, o - 0.2, z, 0.08, 0.07, h - .02), (u + w / 2 - 0.05, o - 0.2, z, 0.08, 0.07, h - .02), (u, o - 0.2, z + h / 2 - 0.05, w - .02, 0.07, 0.09)]
                if r < 0.4:
                    dark.append((u, o - 0.2, z + h * 0.16, w - .02, 0.05, 0.05))
        for rows, m in ((sill, dress), (wood, CHAR), (dark, JOINERY)):
            if rows:
                boxes(face, rows, m)
    # Forjats: vora trencada on ja no hi ha façana, bigues que sobresurten i paper a les mitgeres
    south = tall("s")
    for k, (z, xa, xb, sag) in enumerate(floors):
        n = max(6, round((xb - xa) / 0.5))
        front, inside = [], []
        for i in range(n + 1):
            x = xa + (xb - xa) * i / n
            shut = south(x) > z + 0.5
            front.append((x, y0 + (t - 0.08 if shut else t + 0.1 + rng.uniform(0.0, 0.38) * D * 0.55)))
        edge = [*front, (xb, y1 - t + 0.08), (xa, y1 - t + 0.08)]
        with group((cx, y1 - t, z), (sag, 0, 0)):
            add_prism([(x - cx, y - (y1 - t)) for x, y in edge], -0.24, 0.0, SLAB)
            boards = [((x - cx, -0.05, -0.33), (x - cx, y - (y1 - t) - rng.uniform(-0.3, 0.5), -0.33)) for x, y in front[1:-1]]
            for a, b in boards:
                add(bar3(a, b, 0.13, 0.17, CHAR if burnt else PLANK, 0.0))
        for x, y in front[2:-1:3]:
            if south(x) < z:
                rods((x, y + 0.1, z - 0.12 - tan_(sag) * (y1 - y)), (0, -1, 0), 4, rng, 0.75, 0.3)
        up = floors[k + 1][0] if k + 1 < len(floors) else z + 2.7
        for face, x_ in (("w", x0), ("e", x1)):
            if face in prof and abs((xa if face == "w" else xb) - x_) < 0.8:
                fn = tall(face)
                broken(face, y0 + t + 0.12, y1 - t - 0.02, at_[face][2] - t - 0.03, at_[face][2] - t + 0.02, z + 0.02, PAPERS[(k + (face == "e") * 2 + seed) % 5],
                       lambda u, fn=fn: min(fn(u) - 0.35, up - 0.42), (), seed + k * 5)
        fn = tall("n")
        broken("n", xa + 0.05, xb - 0.05, at_["n"][2] - t - 0.03, at_["n"][2] - t + 0.02, z + 0.02, PAPERS[(k * 2 + seed + 1) % 5],
               lambda u: min(fn(u) - 0.35, up - 0.42), [h for h in holes.get("n", []) if z < h[1] < up], seed + k * 7)
    # Runa: vessant de dins cap a fora, faldó baix a la vorera, llosa caiguda i trossos
    hf, hb = heap
    fall = lambda x, y: hf + (hb - hf) * max(0.0, min(1.0, (y - y0) / D))         # noqa: E731
    slope(x0 + t - 0.05, x1 - t + 0.05, y0 + t - 0.06, y1 - t + 0.06, fall, seed, DUST)
    solid((W - 0.6, D, max(1.0, min(hf, hb) * 0.8)), (cx, cy, max(1.0, min(hf, hb) * 0.8) / 2))
    def apron(x, y):
        """Faldó de runa davant la façana: contorn irregular que s'enfonsa a terra."""
        reach = skirt * (0.55 + 0.75 * abs(noise.noise(Vector((x * 0.55, seed * 1.7, 1))))) * min(1.0, 0.25 + 1.6 * min(x - x0, x1 - x) / 1.6)
        q = 1 - (y0 - y) / max(reach, 0.05)
        return 0.55 * q ** 1.4 + 0.02 if q > 0 else max(-0.08, 0.35 * q)
    slope(x0 + 0.02, x1 - 0.02, y0 - skirt, y0 + 0.05, apron, seed + 3, DUST, 26, 8, -0.08)
    mats = (mat, RUIN, PLASTER, SLAB, base[1] if base else RUIN)
    for i in range(84):
        s = rng.uniform(0.2, 0.62)
        if i % 3 == 0:                                        # a la vorera, petits
            s *= 0.62
            x, y = rng.uniform(x0 + 0.3, x1 - 0.3), y0 - skirt * 0.75 * rng.random() ** 1.6
            z = max(0.0, apron(x, y)) + s * 0.12
        else:
            x, y = rng.uniform(x0 + t + .3, x1 - t - .3), rng.uniform(y0 + t + .2, y1 - t - .2)
            z = rugged(fall(x, y), x, y, seed) - s * 0.16
        add(chunk(rng, (s, s * rng.uniform(.5, .9), s * rng.uniform(.35, .7)), mats[i % 5], (x, y, z), rough=0.05))
    if slabs:
        tilted((cx - W * 0.18, cy - D * 0.05, fall(0, cy) + 0.45), (min(3.4, W * .42), min(2.4, D * .5), 0.24), (0.42, -0.30, 0.3), seed=seed)
        tilted((cx + W * 0.22, cy + D * 0.12, fall(0, cy) + 0.5), (min(2.6, W * .36), min(2.0, D * .45), 0.24), (-0.25, 0.55, -0.5), seed=seed + 1)
    for i in range(5):
        x, a = x0 + W * (0.2 + 0.15 * i), rng.uniform(-0.8, 0.8)
        y = cy + rng.uniform(-.2, .2) * D
        add(bar3((x, y, fall(x, y) - 0.2), (min(x1 - .5, max(x0 + .5, x + a * 1.6)), min(y1 - .5, y + rng.uniform(0, 1.0)), fall(x, y) + rng.uniform(1.2, 2.4)), 0.15, 0.18, CHAR, 0.0))
    # Col·lisions de les parets, fins on arriben de veritat
    for face in prof:
        a, b, o = at_[face]
        fn = tall(face)
        for i in range(2):
            ua, ub = a + (b - a) * i / 2, a + (b - a) * (i + 1) / 2
            h = max(0.8, min(fn(ua), fn(ub), fn((ua + ub) / 2)) - 0.4)
            side = 0.0 if face in "sn" else 0.3                  # les mitgeres, una mica endins: al xamfrà no hi ha lloc
            if face in "sn":
                ua, ub = ua + 0.3 * (i == 0), ub - 0.3 * (i == 1)
            p = place(face, (ua + ub) / 2, o - t / 2 - side, h / 2)
            solid((ub - ua, t, h) if face in "sn" else (t, ub - ua, h), p)


def tan_(a):
    return sin(a) / max(cos(a), 1e-6)


def add_prism(pts, z0, z1, mat):
    obj = loft([[(x, y, z) for x, y in pts] for z in (z0, z1)], "Forjat", mat)
    L._shade(obj, 25.0)
    return add(obj)
