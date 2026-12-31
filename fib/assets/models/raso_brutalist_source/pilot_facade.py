"""Ajudants de façana per als edificis grans d'El Raso.

Cada façana té un nom ('s' = davant, -Y; 'n', 'e', 'w') i coordenades pròpies:
`u` al llarg de la paret, `o` cap enfora des de l'eix de l'edifici i `z` alçada.
"""
from math import cos, pi, sin

import bmesh
import bpy
from mathutils import Matrix

import mansion_builder_lib as L
from mansion_builder_lib import bar3, box
from pilot_car import loft, new_object

MAX_CELL = 3.6


def building():
    """Llista de peces d'un edifici gran, amb els ajustos d'exportació que li calen.

    - Les peces llargues tenen els dos caps encastats: sense un mínim, l'oclusió
      d'aquells vèrtexs s'escamparia per tota la peça i sortiria negra.
    - La separació automàtica de cares coplanars pren les cel·les bisellades d'un
      mateix mur per cares encavalcades i l'empeny fins a 6 cm enfora. Aquí ho
      fa `finish`, peça a peça.
    """
    L.AO_MIN_VALUE = 0.68
    L.RESOLVE_COPLANAR_DEFAULT = False
    return []


def finish(parts, name, gap=0.004, last=None):
    """Uneix les peces; abans separa les que comparteixen pla amb un altre material.

    La peça petita s'avança `gap`; si és la cara de sota, s'enretira cap amunt.
    `last(parts, gap)` és un pas extra just abans d'unir-les (vegeu `coplanar.separate`).
    """
    bpy.context.view_layer.update()
    data = []
    for part in parts:
        part.data.transform(part.matrix_world)
        part.matrix_world.identity()
        co = [v.co for v in part.data.vertices]
        data.append([part, part.data.materials[0].name, [min(c[k] for c in co) for k in range(3)],
                     [max(c[k] for c in co) for k in range(3)]])
    for _ in range(6):
        moved = 0
        for axis in range(3):
            for side in (2, 3):
                planes = {}
                for d in data:
                    planes.setdefault(round(d[side][axis] / 0.0015), []).append(d)
                u, v = [k for k in range(3) if k != axis]
                for key in list(planes):
                    group = sorted(planes[key] + planes.get(key + 1, []), key=lambda d: -(d[3][u] - d[2][u]) * (d[3][v] - d[2][v]))
                    for i, small in enumerate(group):
                        if any(big[1] != small[1] and abs(big[side][axis] - small[side][axis]) < 0.0015
                               and all(min(big[3][k], small[3][k]) - max(big[2][k], small[2][k]) > 0.001 for k in (u, v))
                               for big in group[:i]):
                            step = gap if side == 3 or axis == 2 else -gap
                            old = small[side][axis]
                            for vert in small[0].data.vertices:
                                if abs(vert.co[axis] - old) < 0.0004:
                                    vert.co[axis] += step
                            small[side][axis] += step
                            moved += 1
        if not moved:
            break
    if last:
        last(parts, gap)
    return L.finish_asset(parts, name)


def place(face, u, o, z):
    return {"s": (u, -o, z), "n": (u, o, z), "e": (o, u, z), "w": (-o, u, z)}[face]


def fbox(face, u, o, z, su, so, sz, mat, bevel=0.012):
    """Caixa centrada a (u, o, z) amb les mides en els eixos de la façana."""
    size = (su, so, sz) if face in "sn" else (so, su, sz)
    return box(size, place(face, u, o, z), mat_name=mat, bevel=bevel, segs=1)


def _lines(lo, hi, marks):
    vals = sorted({round(v, 4) for v in [lo, hi] + [m for m in marks if lo < m < hi]})
    out = [vals[0]]
    for a, b in zip(vals, vals[1:]):
        n = max(1, int((b - a) / MAX_CELL + 0.999))
        out += [a + (b - a) * i / n for i in range(1, n + 1)]
    return out


def wall(face, u0, u1, z0, z1, o0, o1, mat, holes=(), top=None, bevel=0.014, marks=(0.0,)):
    """Mur massís entre `o0` (dins) i `o1` (fora) amb forats [u, z, ample, alt].

    `top(u)` aixeca la filera de dalt (frontons); `marks` hi posa els trencalls. La graella segueix els forats i
    així l'oclusió i el desgast del vèrtex queden arran de cada obertura.
    """
    spans = [(u - w / 2, u + w / 2, z - h / 2, z + h / 2) for u, z, w, h in holes]
    us = _lines(u0, u1, [v for s in spans for v in s[:2]] + (list(marks) if top else []))
    zs = _lines(z0, z1, [v for s in spans for v in s[2:]])
    bm, verts = bmesh.new(), {}

    def at(i, k, o):
        if (i, k, o) not in verts:
            z = zs[k] + (top(us[i]) if top and k == len(zs) - 1 else 0.0)
            verts[(i, k, o)] = bm.verts.new(place(face, us[i], o, z))
        return verts[(i, k, o)]

    cells = set()
    for i in range(len(us) - 1):
        for k in range(len(zs) - 1):
            cu, cz = (us[i] + us[i + 1]) / 2, (zs[k] + zs[k + 1]) / 2
            if not any(a < cu < b and c < cz < d for a, b, c, d in spans):
                cells.add((i, k))
    for i, k in cells:
        for o in (o0, o1):
            bm.faces.new([at(i, k, o), at(i + 1, k, o), at(i + 1, k + 1, o), at(i, k + 1, o)])
        for near, p, q in (((i - 1, k), (i, k), (i, k + 1)), ((i + 1, k), (i + 1, k), (i + 1, k + 1)),
                           ((i, k - 1), (i, k), (i + 1, k)), ((i, k + 1), (i, k + 1), (i + 1, k + 1))):
            if near not in cells:
                bm.faces.new([at(*p, o0), at(*q, o0), at(*q, o1), at(*p, o1)])
    return L._finish_part(new_object(bm, "Mur", mat), mat, bevel, 1, 32.0)


def blind(face, u, o, z_top, w, h, mat="MAT_ShutterWood", slat=0.135):
    """Persiana enrotllable: una sola làmina de lamel·les."""
    n = max(2, int(h / slat))
    front = []
    for i in range(n):
        z = z_top - h * i / n
        front += [(o + 0.004, z), (o + 0.018, z - h / n * 0.5)]
    front.append((o + 0.004, z_top - h))
    ring = front + [(o - 0.01, z_top - h), (o - 0.01, z_top)]
    return loft([[place(face, uu, a, b) for a, b in ring] for uu in (u - w / 2, u + w / 2)], "Persiana", mat)


def _frame(face, u, z, w, h, o0, o1, bar, mat):
    """Marc rectangular d'una sola peça."""
    bm, rows = bmesh.new(), []
    for grow, o in ((0.0, o0), (0.0, o1), (bar, o1), (bar, o0)):
        a, b = w / 2 - grow, h / 2 - grow
        rows.append([bm.verts.new(place(face, u + x, o, z + y)) for x, y in ((-a, -b), (a, -b), (a, b), (-a, b))])
    for i in range(4):
        r, q = rows[i], rows[(i + 1) % 4]
        for k in range(4):
            bm.faces.new((r[k], r[(k + 1) % 4], q[(k + 1) % 4], q[k]))
    obj = new_object(bm, "Marc", mat)
    L._shade(obj, 20.0)
    return obj


def window(p, face, u, z, w, h, o, glass="MAT_GlassWindow", frame="MAT_FrameWhite", cols=2, rows=1,
           sill="MAT_BoardConcrete", closed=0.0, tilt=0.0, bar=0.055):
    """Finestra dins del forat (u, z, w, h); `o` és el pla del vidre."""
    p.append(fbox(face, u, o, z, w - 0.02, 0.02, h - 0.02, glass, 0.0))
    f = o + 0.028
    p.append(_frame(face, u, z, w, h, f - 0.033, f + 0.035, bar, frame))
    for i in range(1, cols):
        p.append(fbox(face, u - w / 2 + w * i / cols, f, z, bar * 0.9, 0.06, h - 2 * bar, frame, 0.0))
    for i in range(1, rows):
        p.append(fbox(face, u, f, z - h / 2 + h * i / rows, w - 2 * bar, 0.052, bar * 0.7, frame, 0.0))
    if closed > 0.0:
        p.append(fbox(face, u, o + 0.10, z + h / 2 - 0.09, w - 0.01, 0.13, 0.17, frame, 0.0))
        p.append(blind(face, u, o + 0.085, z + h / 2 - 0.16, w - 0.05, (h - 0.2) * closed))
    if sill:
        lip = 0.30
        p.append(fbox(face, u, o + lip / 2 + 0.06, z - h / 2 - 0.02, w + 0.16, lip + 0.10, 0.09, sill, 0.0))


def railing(p, a, b, z, mat="MAT_Steel", height=0.98, gap=0.2, post=2.0):
    """Barana de barrots entre dos punts (x, y)."""
    length = ((b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2) ** 0.5

    def at(t, h):
        return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, z + h)

    p.append(bar3(at(0, height), at(1, height), 0.055, 0.045, mat, 0.008))
    p.append(bar3(at(0, 0.10), at(1, 0.10), 0.03, 0.03, mat, 0.0))
    posts = max(1, round(length / post))
    for i in range(posts + 1):
        p.append(bar3(at(i / posts, -0.04), at(i / posts, height), 0.045, 0.045, mat, 0.006))
    n = max(1, int(length / gap))
    for i in range(1, n):
        if abs((i / n * posts) % 1.0) > 0.03:
            p.append(bar3(at(i / n, 0.10), at(i / n, height), 0.016, 0.016, mat, 0.0))


def flat(face, points, o0, o1, mat, name="Plafo"):
    """Peça plana de contorn lliure [(u, z)] entre els plans `o0` i `o1`."""
    return loft([[place(face, u, o, z) for u, z in points] for o in (o0, o1)], name, mat)


def arch(p, face, u, z_spring, w, rise, o0, o1, mat, steps=7):
    """Tanca els carcanyols d'un forat perquè acabi en arc."""
    for s in (-1, 1):
        pts = [(u + s * w / 2 * cos(pi / 2 * i / steps), z_spring + rise * sin(pi / 2 * i / steps)) for i in range(steps + 1)]
        p.append(flat(face, pts + [(u + s * w / 2, z_spring + rise)], o0, o1, mat, "Arc"))


def grille(p, face, u, o, z, w, h, mat="MAT_Iron", gap=0.13):
    """Reixa de forja encastada davant d'una finestra."""
    n = max(2, round(w / gap))
    for i in range(n + 1):
        p.append(fbox(face, u - w / 2 + w * i / n, o, z, 0.018, 0.018, h, mat, 0.0))
    for t in (-0.42, 0.0, 0.42):
        p.append(fbox(face, u, o + 0.004, z + h * t, w + 0.06, 0.012, 0.03, mat, 0.0))


def shutters(p, face, u, o, z, w, h, mat, open_l=True, open_r=True):
    """Porticons de llibret oberts contra la paret (els que falten, falten)."""
    for s, here in ((-1, open_l), (1, open_r)):
        if not here:
            continue
        half = w / 2
        cu = u + s * (w / 2 + half / 2 + 0.05)
        p.append(fbox(face, cu, o + 0.03, z, half, 0.035, h, mat, 0.006))
        p.append(blind(face, cu, o + 0.046, z + h / 2 - 0.09, half - 0.14, h - 0.18, mat, 0.11))


def mirror(parts):
    """Reflecteix l'edifici d'esquerra a dreta."""
    bpy.context.view_layer.update()
    for part in parts:
        part.data.transform(Matrix.Scale(-1.0, 4, (1, 0, 0)) @ part.matrix_world)
        part.matrix_world.identity()
        part.data.flip_normals()
    return parts
