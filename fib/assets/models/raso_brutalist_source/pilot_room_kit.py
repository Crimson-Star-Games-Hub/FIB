"""Peces comunes dels interiors d'edifici públic (ajuntament i motel).

Es treballa amb les cares de `pilot_facade` vistes des de dins: `o` creix cap a
fora i, a 'e' i 'w', `u` és menys la Z de Godot. Els rectangles són els de
Godot (x0, x1, z0, z1).
"""
import bmesh

import mansion_builder_lib as L
from mansion_builder_lib import bar3
from pilot_car import loft, new_object
from pilot_facade import _frame, blind, fbox, place

CORNICE = [(-0.02, -0.13), (0.018, -0.13), (0.022, -0.10), (0.05, -0.085), (0.085, -0.04), (0.09, -0.02), (0.115, -0.015), (0.115, 0.03), (-0.02, 0.03)]
CAP = [(-0.012, -0.045), (0.016, -0.045), (0.022, -0.02), (0.036, -0.012), (0.036, 0.008), (0.018, 0.018), (-0.012, 0.018)]
SKIRT = [(-0.012, 0.0), (0.022, 0.0), (0.022, 0.095), (0.012, 0.12), (-0.012, 0.12)]


def strip(face, u0, u1, o, z, profile, mat, side=-1):
    """Motllura recta; `side` diu cap on surt (−1 cap a dins, +1 cap a fora)."""
    obj = loft([[place(face, u, o + side * d, z + h) for d, h in profile] for u in (u0, u1)], "Motllura", mat)
    L._shade(obj, 32.0)
    return obj


def ring_strip(rect, z, profile, mat):
    """Motllura que volta un rectangle per dins, amb els biaixos fets."""
    x0, x1, z0, z1 = rect
    rings = [[(x + sx * d, -(q + sz * d), z + h) for d, h in profile]
             for x, q, sx, sz in ((x0, z0, 1, 1), (x1, z0, -1, 1), (x1, z1, -1, -1), (x0, z1, 1, -1), (x0, z0, 1, 1))]
    obj = loft(rings, "Cornisa", mat)
    L._shade(obj, 32.0)
    return obj


def ceiling(p, rect, z, mat, beams_x=(), beams_z=(), drop=0.15, width=0.24, beam=None):
    """Cel ras de guix amb jàsseres: `beams_x` talla en X i `beams_z` en Z."""
    x0, x1, z0, z1 = rect
    p.append(L.box((x1 - x0 + 0.04, z1 - z0 + 0.04, 0.05), ((x0 + x1) / 2, -(z0 + z1) / 2, z + 0.025), mat_name=mat, bevel=0.0, segs=1))
    for x in beams_x:
        p.append(L.box((width, z1 - z0 + 0.03, drop + 0.03), (x, -(z0 + z1) / 2, z - drop / 2 + 0.015), mat_name=beam or mat, bevel=0.022, segs=2))
    for q in beams_z:
        p.append(L.box((x1 - x0 + 0.03, width * 0.8, drop * 0.8 + 0.03), ((x0 + x1) / 2, -q, z - drop * 0.4 + 0.015), mat_name=beam or mat, bevel=0.018, segs=2))


def tile_dado(p, face, spans, o, h, mat, trim, side=-1):
    for a, b in spans:
        p.append(fbox(face, (a + b) / 2, o, h / 2, b - a, 0.026, h, mat, 0.0))
        p.append(strip(face, a, b, o, h, CAP, trim, side))
        p.append(strip(face, a, b, o, 0.0, SKIRT, trim, side))


def wood_dado(p, face, spans, o, h, mat, side=-1, pitch=0.78):
    """Arrambador de plafons de fusta: cada tram és una sola malla oberta pel darrere."""
    for a, b in spans:
        w = b - a
        n = max(1, round(w / pitch))
        bm = bmesh.new()

        def slab(u, z, su, sz, lift, cham, base=0.008):
            rows = [[bm.verts.new(place(face, u + x * (su / 2 - e), o + side * q, z + y * (sz / 2 - e))) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
                    for e, q in ((0.0, base), (0.0, lift - cham * 0.6), (cham, lift))]
            for r, s in zip(rows, rows[1:]):
                for i in range(4):
                    bm.faces.new((r[i], r[(i + 1) % 4], s[(i + 1) % 4], s[i]))
            bm.faces.new(rows[-1])
        slab((a + b) / 2, h / 2, w, h, 0.010, 0.0005, -0.01)
        for z in (0.165, h - 0.075):
            slab((a + b) / 2, z, w, 0.09, 0.0196, 0.004)
        for i in range(n + 1):
            slab(min(max(a + w * i / n, a + 0.045), b - 0.045), h / 2 + 0.045, 0.09, h - 0.24, 0.0190, 0.004)
        if w / n > 0.34:
            for i in range(n):
                slab(a + w * (i + 0.5) / n, h / 2 + 0.045, w / n - 0.15, h - 0.32, 0.0165, 0.022)
        bm.normal_update()
        want = place(face, 0, side, 0)
        flip = [f for f in bm.faces if f.normal.dot(want) < -0.05]
        if flip:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
        obj = new_object(bm, "Arrambador", mat)
        L._shade(obj, 20.0)
        p.append(obj)
        p.append(strip(face, a, b, o, h, CAP, mat, side))
        p.append(strip(face, a, b, o, 0.0, SKIRT, mat, side))


def casing(p, face, u, z0, w, h, o0, o1, mat, width=0.15, head=0.0, lining=True):
    """Marc de pas amb folre, brancals, sabates i llinda a les dues cares."""
    if lining:
        t = 0.03
        for s in (-1, 1):
            p.append(fbox(face, u + s * (w / 2 - t / 2 + 0.012), (o0 + o1) / 2, z0 + h / 2, t, o1 - o0 + 0.02, h, mat, 0.004))
        p.append(fbox(face, u, (o0 + o1) / 2, z0 + h - t / 2 + 0.012, w, o1 - o0 + 0.018, t, mat, 0.004))
    for o, side in ((o0, -1), (o1, 1)):
        for s in (-1, 1):
            c = u + s * (w / 2 + width / 2 - 0.02)
            p.append(fbox(face, c, o, z0 + (h + 0.02) / 2, width, 0.05, h + 0.02, mat, 0.010))
            p.append(fbox(face, c - s * width * 0.30, o, z0 + (h + 0.02) / 2, width * 0.24, 0.066, h + 0.02, mat, 0.008))
            p.append(fbox(face, c, o, z0 + 0.09, width + 0.03, 0.082, 0.18, mat, 0.008))
        full = w + 2 * width - 0.04
        p.append(fbox(face, u, o, z0 + h + 0.08, full, 0.054, 0.13, mat, 0.010))
        if head:
            prof = [(-0.01, 0.0), (0.03, 0.0), (0.045, head * 0.4), (0.075, head * 0.7), (0.075, head), (-0.01, head)]
            p.append(strip(face, u - full / 2 - 0.05, u + full / 2 + 0.05, o, z0 + h + 0.14, prof, mat, side))


def tall_window(p, face, u, z, w, h, inner, frame, glass, sill, trim, depth=0.24, down=0.0, transom=0.52, leaves=2):
    """Finestra alta de fulles amb tarja, persiana enrotllable i ampit."""
    o = inner + depth
    p.append(fbox(face, u, o + 0.03, z, w, 0.02, h, glass, 0.0))
    p.append(_frame(face, u, z, w + 0.01, h + 0.01, o - 0.055, o + 0.024, 0.06, frame))
    top, low = z + h / 2 - 0.05, z - h / 2 + 0.05
    split = top - transom if transom else top
    if transom:
        p.append(fbox(face, u, o - 0.022, split, w - 0.10, 0.075, 0.07, frame, 0.008))
    lw = (w - 0.10) / leaves
    for i in range(leaves):
        cu = u - w / 2 + 0.05 + lw * (i + 0.5)
        hh = split - 0.03 - low
        p.append(_frame(face, cu, low + hh / 2, lw - 0.004, hh, o - 0.072, o + 0.008, 0.065, frame))
        for k in range(1, 3):
            p.append(fbox(face, cu, o - 0.028, low + hh * k / 3, lw - 0.11, 0.034, 0.026, frame, 0.0))
        if transom:
            p.append(_frame(face, cu, (split + 0.03 + top) / 2, lw - 0.004, top - split - 0.03, o - 0.066, o + 0.008, 0.05, frame))
    p.append(fbox(face, u + (0.03 if leaves > 1 else w * 0.38), o - 0.083, (low + split) / 2, 0.020, 0.026, 0.13, "MAT_FnBrass", 0.004))
    if down > 0.0:
        p.append(blind(face, u, o + 0.006, top - 0.01, w - 0.12, (top - low) * down, frame, 0.055))
    p.append(fbox(face, u, inner + depth / 2 - 0.05, z - h / 2 - 0.016, w + 0.20, depth + 0.08, 0.045, sill, 0.012))
    for s in (-1, 1):
        p.append(fbox(face, u + s * (w / 2 + 0.057), inner, z, 0.13, 0.036, h + 0.02, trim, 0.008))
    p.append(fbox(face, u, inner, z + h / 2 + 0.061, w + 0.27, 0.040, 0.13, trim, 0.008))


def balustrade(p, a, b, iron, wood, height=1.02, gap=0.13, posts=()):
    """Barana de forja amb passamà de fusta entre dos punts (admet pendent)."""
    d = [b[i] - a[i] for i in range(3)]
    run = (d[0] ** 2 + d[1] ** 2) ** 0.5

    def at(t, z):
        return (a[0] + d[0] * t, a[1] + d[1] * t, a[2] + d[2] * t + z)
    n = max(2, round(run / gap))
    bm = bmesh.new()

    def rod(x, y, z0, z1, r0, r1=None):
        r1 = r1 or r0
        rows = [[bm.verts.new((x + i * r, y + j * r, z)) for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for z, r in ((z0, r0), (z1, r1))]
        for i in range(4):
            bm.faces.new((rows[0][i], rows[0][(i + 1) % 4], rows[1][(i + 1) % 4], rows[1][i]))
        return rows
    for i in range(n + 1):
        x, y, z = at(i / n, 0)
        rod(x, y, z + 0.06, z + height - 0.04, 0.0075)
        if i % 3 == 1:
            for q0, q1, r0, r1 in ((0.34, 0.44, 0.008, 0.021), (0.44, 0.54, 0.021, 0.008)):
                rod(x, y, z + height * q0, z + height * q1, r0, r1)
        elif i % 3 == 2:
            for s in (-1, 1):
                rod(x, y, z + height * (0.84 - 0.05 * s), z + height * 0.84, 0.010, 0.024)
    p.append(new_object(bm, "Barrots", iron))
    for z, th in ((0.07, 0.020), (height * 0.72, 0.014), (height - 0.045, 0.018)):
        p.append(bar3(at(0, z), at(1, z), 0.034, th, iron, 0.003))
    along = abs(d[0]) > abs(d[1])
    prof = [(-0.022, -0.026), (0.022, -0.026), (0.038, -0.006), (0.038, 0.012), (0.022, 0.030), (-0.022, 0.030), (-0.038, 0.012), (-0.038, -0.006)]
    rail = loft([[(q[0] + (0 if along else s), q[1] + (s if along else 0), q[2] + h) for s, h in prof] for q in (at(0, height), at(1, height))], "Passama", wood)
    L._shade(rail, 50.0)
    p.append(rail)
    for t in posts:
        x, y, z = at(t, 0)
        p.append(L.lathe([(0, 0), (0.055, 0), (0.055, 0.03), (0.034, 0.06), (0.026, 0.12), (0.026, height * 0.45), (0.038, height * 0.49), (0.026, height * 0.53), (0.024, height - 0.05), (0.040, height + 0.02),
                          (0.032, height + 0.05), (0.050, height + 0.09), (0.045, height + 0.14), (0, height + 0.165)], mat_name=iron, segments=12, loc=(x, y, z), angle=35))
