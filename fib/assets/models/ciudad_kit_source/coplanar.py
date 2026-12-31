"""Separa les cares coplanars de materials diferents abans d'unir una peça.

`pilot_facade.finish` ja avança les peces que comparteixen un extrem de la caixa. Aquí es
mira cara per cara, perquè dos materials també coincideixen a plans interiors (el brancal
d'una finestra i el seu marc, un sòcol dins d'una paret amb ressalts...). És el mateix
criteri que `ZfightGuard`: mateix pla, mateixa orientació i projeccions que es trepitgen.
"""
PLANE = 0.0006
OVERLAP = 0.0012
FLOOR = 0.02


def _triangles(part, index, planes):
    mesh = part.data
    mesh.calc_loop_triangles()
    for tri in mesh.loop_triangles:
        n = tri.normal
        axis = max(range(3), key=lambda k: abs(n[k]))
        if abs(n[axis]) < 0.9995 or tri.area < 1e-6:
            continue
        pts = [mesh.vertices[i].co for i in tri.vertices]
        level = sum(p[axis] for p in pts) / 3
        if axis == 2 and abs(level) < FLOOR:
            continue
        u, v = [k for k in range(3) if k != axis]
        flat = [(p[u], p[v]) for p in pts]
        us, vs = [q[0] for q in flat], [q[1] for q in flat]
        key = (axis, n[axis] > 0, round(level / PLANE))
        planes.setdefault(key, []).append((min(us), max(us), min(vs), max(vs), flat, index, tuple(tri.vertices), level, tri.area))


def _overlap(a, b):
    for tri in (a, b):
        for k in range(3):
            p, q = tri[k], tri[(k + 1) % 3]
            nx, ny = p[1] - q[1], q[0] - p[0]
            size = (nx * nx + ny * ny) ** 0.5
            if size < 1e-6:
                continue
            da = [(x * nx + y * ny) / size for x, y in a]
            db = [(x * nx + y * ny) / size for x, y in b]
            if min(max(da), max(db)) - max(min(da), min(db)) <= OVERLAP:
                return False
    return True


def _clashes(planes, mats):
    """Parelles (pla, peça, peça) que es trepitgen amb materials diferents."""
    out = set()
    for key, tris in planes.items():
        # El pla veí també compta: l'arrodoniment en pot separar dos de gairebé iguals.
        near = sorted(tris + planes.get((key[0], key[1], key[2] + 1), []), key=lambda t: t[0])
        if len({mats[t[5]] for t in near}) < 2:
            continue
        for i, a in enumerate(near):
            for b in near[i + 1:]:
                if b[0] >= a[1] - OVERLAP:
                    break
                if mats[a[5]] == mats[b[5]] or b[2] >= a[3] - OVERLAP or b[3] <= a[2] + OVERLAP:
                    continue
                if (key, a[5], b[5]) not in out and (key, b[5], a[5]) not in out and _overlap(a[4], b[4]):
                    out.add((key, a[5], b[5]))
    return out


def separate(parts, gap):
    """Avança `gap` la cara de la peça petita de cada parella. Torna quantes n'ha quedat per resoldre."""
    parts = [p for p in parts if p.data.materials]
    mats = [p.data.materials[0].name for p in parts]
    clashes = set()
    for turn in range(8):
        planes = {}
        for i, part in enumerate(parts):
            _triangles(part, i, planes)
        clashes = _clashes(planes, mats)
        if not clashes:
            return 0
        moves = {}
        for key, a, b in clashes:
            near = planes[key] + planes.get((key[0], key[1], key[2] + 1), [])
            area = {i: sum(t[8] for t in near if t[5] == i) for i in (a, b)}
            small = min((a, b), key=lambda i: (area[i], i))
            for t in near:
                if t[5] == small:
                    moves.setdefault((small, key[0]), {}).update((v, key[1]) for v in t[6])
        for (i, axis), verts in moves.items():
            # Cada peça i cada volta avancen una mica diferent: si no, dues peces separades
            # de la mateixa base tornarien a coincidir entre elles.
            step = gap * (0.55 + 0.13 * ((i + turn * 3) % 7))
            for v, up in verts.items():
                parts[i].data.vertices[v].co[axis] += step if up or axis == 2 else -step
    return len(clashes)
