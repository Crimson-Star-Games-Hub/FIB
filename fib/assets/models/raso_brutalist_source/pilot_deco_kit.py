"""Kit art déco: portals, finestrals, plafons, cassetons, ventalls i baranes.

Es treballa amb les cares de `pilot_facade` vistes des de dins. Una sala és un
rectangle interior de Godot (x0, x1, z0, z1) amb les seves obertures
[costat, centre, ample, ampit, dalt, tipus].
"""
from math import cos, pi, sin

import bmesh

from mathutils import Vector

import mansion_builder_lib as L
from pilot_car import new_object
from pilot_church_inside import arch_wall, hole
from pilot_facade import _frame, fbox, place
from pilot_room_kit import CAP, SKIRT, ring_strip, strip, wood_dado

STONE, BLACK, PLASTER = "MAT_ManStone", "MAT_ManBlack", "MAT_ManPlaster"
WOOD, BURL, BRASS, BRONZE = "MAT_FnWalnut", "MAT_ManBurl", "MAT_FnBrass", "MAT_ManBronze"
PAINT, TILE, GLOW, MIRROR = "MAT_ManPaint", "MAT_ManTile", "MAT_ManCove", "MAT_ManMirror"
FANS, SCALES, LILIES = "MAT_ManPaperFans", "MAT_ManPaperScales", "MAT_ManPaperLilies"
TRIM = 0.20  # el que el marc es menja de cada costat de l'obertura
STEPS = [(-0.02, -0.34), (0.03, -0.34), (0.03, -0.24), (0.09, -0.24), (0.09, -0.14), (0.17, -0.14), (0.17, -0.05), (0.27, -0.05), (0.27, 0.03), (-0.02, 0.03)]
PLINTH = [(-0.012, 0.0), (0.045, 0.0), (0.045, 0.20), (0.030, 0.23), (0.030, 0.30), (0.012, 0.33), (-0.012, 0.33)]


def side_of(rect, side):
    """Cara, pla, i extrems en `u` d'un costat de la sala."""
    x0, x1, z0, z1 = rect
    return {"s": (z1, x0, x1), "n": (-z0, x0, x1), "e": (x1, -z1, -z0), "w": (-x0, -z1, -z0)}[side]


def cells(p, x0, z0, nx, nz, sx, sz, z, mat, line=BRASS, rib=0.17, rise=0.26, border=None):
    """Cassetons esglaonats: una malla de guix i una de filets de llautó."""
    bm, lines = bmesh.new(), bmesh.new()

    def ring(b, cx, cz, hx, hz, h):
        return [b.verts.new((cx + a * hx, -(cz + c * hz), h)) for a, c in ((-1, -1), (1, -1), (1, 1), (-1, 1))]

    def bridge(b, r, s):
        for i in range(4):
            b.faces.new((r[i], r[(i + 1) % 4], s[(i + 1) % 4], s[i]))
    for i in range(nx):
        for j in range(nz):
            cx, cz = x0 + sx * (i + 0.5), z0 + sz * (j + 0.5)
            hx, hz = sx / 2, sz / 2
            rows = [ring(bm, cx, cz, hx - d, hz - d, z + h) for d, h in
                    ((0.0, 0.0), (rib, 0.0), (rib + 0.015, rise * 0.36), (rib + 0.14, rise * 0.36), (rib + 0.155, rise * 0.70),
                     (rib + 0.27, rise * 0.70), (rib + 0.285, rise))]
            for r, s in zip(rows, rows[1:]):
                bridge(bm, r, s)
            bm.faces.new(rows[-1])
            for d in (rib + 0.055, rib + 0.40):
                h = z + rise * (0.36 if d < 0.4 else 1.0) - 0.006
                if d > 0.4 and min(hx, hz) < 0.9:
                    continue
                # Secció triangular tancada: una cinta oberta podria quedar girada
                tri = [ring(lines, cx, cz, hx - d - q, hz - d - q, h + k) for q, k in ((0.0, 0.0), (0.028, 0.0), (0.014, 0.012))]
                for r, s in zip(tri, tri[1:] + tri[:1]):
                    bridge(lines, r, s)
    for b in (bm, lines):
        bmesh.ops.remove_doubles(b, verts=b.verts, dist=0.0005)
    # Tapa del darrere: amb el volum tancat les normals no es poden girar
    rim = [e for e in bm.edges if e.is_boundary]
    up = bmesh.ops.extrude_edge_only(bm, edges=rim)["geom"]
    top = [v for v in up if isinstance(v, bmesh.types.BMVert)]
    for v in top:
        v.co.z = z + rise + 0.05
    bmesh.ops.contextual_create(bm, geom=[e for e in up if isinstance(e, bmesh.types.BMEdge)])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.recalc_face_normals(lines, faces=lines.faces)
    for b, name, m in ((bm, "Cassetons", mat), (lines, "Filets", line)):
        obj = new_object(b, name, m)
        L._shade(obj, 25.0)
        p.append(obj)
    if border:
        a0, a1, b0, b1 = border
        x1, z1 = x0 + sx * nx, z0 + sz * nz
        for q0, q1, r0, r1 in ((a0, x0, b0, b1), (x1, a1, b0, b1), (x0, x1, b0, z0), (x0, x1, z1, b1)):
            if q1 - q0 > 0.01 and r1 - r0 > 0.01:
                p.append(L.box((q1 - q0, r1 - r0, 0.04), ((q0 + q1) / 2, -(r0 + r1) / 2, z + 0.02), mat_name=mat, bevel=0.0, segs=1))


def reeds(p, face, u, o, z0, z1, w, mat, n=5, lift=0.05, brass=True):
    """Pilastra de canyes verticals amb base i capitell esglaonats."""
    bm = bmesh.new()
    pts = [(-w / 2, -0.01), (-w / 2, lift * 0.45)]
    for i in range(n):
        c = -w / 2 + w * (i + 0.5) / n
        r = w / n / 2
        for k in range(5):
            a = pi - pi * k / 4
            pts.append((c + r * 0.96 * cos(a), lift * 0.45 + r * 0.9 * sin(a)))
    pts += [(w / 2, lift * 0.45), (w / 2, -0.01)]
    rows = [[bm.verts.new(place(face, u + x, o - d, z)) for x, d in pts] for z in (z0 + 0.36, z1 - 0.34)]
    for a in range(len(pts) - 1):
        bm.faces.new((rows[0][a], rows[0][a + 1], rows[1][a + 1], rows[1][a]))
    obj = new_object(bm, "Canyes", mat)
    want = place(face, 0, -1, 0)
    if sum(q.normal.dot(want) * q.area for q in obj.data.polygons) < 0:
        obj.data.flip_normals()
    L._shade(obj, 50.0)
    p.append(obj)
    p.append(fbox(face, u, o - lift * 0.55, z0 + 0.18, w + 0.09, lift * 1.5 + 0.02, 0.36, BLACK, 0.008))
    p.append(fbox(face, u, o - lift * 0.55, z0 + 0.375, w + 0.05, lift * 1.4, 0.03, BRASS, 0.004))
    for k, (grow, h) in enumerate(((0.03, 0.05), (0.07, 0.09), (0.12, 0.08))):
        z = z1 - 0.33 + (0.0, 0.05, 0.15)[k]
        p.append(fbox(face, u, o - lift * 0.5, z + h / 2, w + grow, lift * 1.3 + grow * 0.5, h, BRASS if k == 0 and brass else mat, 0.006))


def field(p, face, u, z, w, h, o, mat, inner=None, line=BRASS):
    """Plafó enfonsat amb bocell de fusta o pedra i filet de llautó."""
    p.append(_frame(face, u, z, w, h, o - 0.030, o + 0.01, 0.055, mat))
    p.append(_frame(face, u, z, w - 0.17, h - 0.17, o - 0.012, o + 0.008, 0.016, line))
    if inner:
        p.append(fbox(face, u, o - 0.002, z, w - 0.105, 0.012, h - 0.105, inner, 0.0))


def fan(p, face, u, z, r, o, mat=BRASS, rays=9, depth=0.03):
    """Ventall de raigs, el motiu de la casa."""
    quads = []
    for i in range(rays):
        a0 = pi * (i + 0.10) / rays
        a1 = pi * (i + 0.90) / rays
        for ra, rb in ((0.30, 0.94), ):
            f = [(u + r * q * cos(a), z + r * q * sin(a)) for q, a in ((ra, a0), (rb, a0), (rb, a1), (ra, a1))]
            mid = (u + r * 1.0 * cos((a0 + a1) / 2), z + r * 1.0 * sin((a0 + a1) / 2))
            top = [place(face, a, o - depth, b) for a, b in (f[0], f[1], mid, f[2], f[3])]
            low = [place(face, a, o + 0.005, b) for a, b in (f[0], f[1], mid, f[2], f[3])]
            quads.append((top, low))
    bm = bmesh.new()
    for top, low in quads:
        t = [bm.verts.new(v) for v in top]
        b = [bm.verts.new(v) for v in low]
        bm.faces.new(t)
        bm.faces.new(b)
        for i in range(5):
            bm.faces.new((t[i], t[(i + 1) % 5], b[(i + 1) % 5], b[i]))
    n = 12
    t = [bm.verts.new(place(face, u + r * 0.24 * cos(pi * i / n), o - depth - 0.012, z + r * 0.24 * sin(pi * i / n))) for i in range(n + 1)]
    b = [bm.verts.new(place(face, u + r * 0.24 * cos(pi * i / n), o + 0.005, z + r * 0.24 * sin(pi * i / n))) for i in range(n + 1)]
    bm.faces.new(t)
    bm.faces.new(b)
    for i in range(n + 1):
        j = (i + 1) % (n + 1)
        bm.faces.new((t[i], t[j], b[j], b[i]))
    obj = new_object(bm, "Ventall", mat)
    L._shade(obj, 20.0)
    p.append(obj)


def portal(p, face, u, w, top, o, z0, grand=True, mat=BLACK, half=0.5):
    """Marc de pas: folre fins a mig mur, muntants esglaonats i llinda."""
    a, h = w / 2 - TRIM, top - TRIM
    for s in (-1, 1):
        p.append(fbox(face, u + s * (a + TRIM / 2 + 0.05), o + half / 2 - 0.01, z0 + h / 2, TRIM + 0.10, half + 0.02, h, mat, 0.0))
    p.append(fbox(face, u, o + half / 2 - 0.01, z0 + h + 0.15, w + 0.10, half + 0.02, 0.30, mat, 0.0))
    if not grand:
        for s in (-1, 1):
            p.append(fbox(face, u + s * (a + 0.09), o - 0.012, z0 + h / 2, 0.18, 0.046, h, mat, 0.008))
            p.append(fbox(face, u + s * (a + 0.09), o - 0.020, z0 + 0.11, 0.20, 0.066, 0.22, mat, 0.008))
        p.append(fbox(face, u, o - 0.014, z0 + h + 0.09, 2 * a + 0.36, 0.050, 0.18, mat, 0.008))
        p.append(fbox(face, u, o - 0.030, z0 + h + 0.20, 2 * a + 0.44, 0.085, 0.045, mat, 0.008))
        return
    for s in (-1, 1):
        for k, (d, ww, out) in enumerate(((0.10, 0.20, 0.085), (0.255, 0.11, 0.055), (0.345, 0.07, 0.030))):
            hh = h + (0.32, 0.22, 0.12)[k]
            p.append(fbox(face, u + s * (a + d), o - out / 2 + 0.005, z0 + hh / 2, ww, out + 0.01, hh, mat, 0.006))
        p.append(fbox(face, u + s * (a + 0.012), o - 0.050, z0 + h / 2, 0.016, 0.082, h, BRASS, 0.003))
        p.append(fbox(face, u + s * (a + 0.202), o - 0.060, z0 + h / 2 + 0.05, 0.012, 0.012, h + 0.1, BRASS, 0.0))
        p.append(fbox(face, u + s * (a + 0.19), o - 0.055, z0 + 0.15, 0.40, 0.125, 0.30, mat, 0.010))
    p.append(fbox(face, u, o - 0.045, z0 + h + 0.012, 2 * a, 0.082, 0.016, BRASS, 0.003))
    for k, (grow, z, hh, out) in enumerate(((0.20, 0.16, 0.32, 0.085), (0.05, 0.38, 0.12, 0.070), (-0.12, 0.475, 0.07, 0.055))):
        p.append(fbox(face, u, o - out / 2 + 0.005, z0 + h + z, 2 * (a + grow), out + 0.012, hh, mat, 0.006))
    p.append(fbox(face, u, o - 0.092, z0 + h + 0.235, 2 * (a + 0.14), 0.010, 0.014, BRASS, 0.0))
    if w > 2.5:
        fan(p, face, u, z0 + h + 0.055, 0.42, o - 0.085, BRASS)


def drape(p, face, u, o, z0, z1, w, mat, flip=1):
    """Cortina de vellut recollida a mitja alçada."""
    nu, nv = 26, 9
    rows = []
    bm = bmesh.new()
    for j in range(nv + 1):
        t = j / nv
        z = z0 + (z1 - z0) * t
        pinch = 1.0 - 0.34 * max(0.0, 1 - abs(t - 0.36) / 0.30) ** 1.4
        row = []
        for i in range(nu + 1):
            s = i / nu
            x = (s - 0.5) * w * pinch - flip * w * (1 - pinch) * 0.42
            d = 0.055 + (0.034 + 0.012 * (1 - t)) * sin(s * 2 * pi * 5.5 + 0.6 * sin(3 * t + u)) + 0.012 * sin(s * 31 + t * 4)
            row.append(bm.verts.new(place(face, u + x, o - d, z)))
        rows.append(row)
    for a, b in zip(rows, rows[1:]):
        for i in range(nu):
            bm.faces.new((a[i], a[i + 1], b[i + 1], b[i]))
    obj = new_object(bm, "Cortina", mat)
    m = obj.modifiers.new("Gruix", "SOLIDIFY")
    m.thickness = 0.008
    L._apply_mods(obj)
    L._shade(obj, 80.0)
    p.append(obj)
    zt = z0 + (z1 - z0) * 0.36
    p.append(fbox(face, u - flip * w * 0.14, o - 0.062, zt, w * 0.69, 0.13, 0.07, BRASS, 0.02))


def window(p, face, u, z0, w, sill, top, o, frame, trim, cloth=None, floor=0.0):
    """Finestral: el vidre és a 20 cm del pla de paret i el posa Godot."""
    z, h = z0 + (sill + top) / 2, top - sill
    for s in (-1, 1):
        p.append(fbox(face, u + s * (w / 2 - 0.012), o + 0.13, z, 0.03, 0.28, h - 0.006, trim, 0.0))
    p.append(fbox(face, u, o + 0.13, z + h / 2 - 0.012, w, 0.28, 0.03, trim, 0.0))
    p.append(_frame(face, u, z, w - 0.05, h - 0.05, o + 0.09, o + 0.21, 0.075, frame))
    iw, ih = w - 0.20, h - 0.20
    for q in (-0.5, -0.27, 0.27, 0.5):
        if abs(q) < 0.5:
            p.append(fbox(face, u + iw * q, o + 0.15, z, 0.045, 0.085, ih, frame, 0.0))
    if w > 3.0:
        p.append(fbox(face, u, o + 0.15, z, 0.055, 0.095, ih, frame, 0.0))
    tr = z + ih * 0.27
    p.append(fbox(face, u, o + 0.15, tr, iw, 0.090, 0.055, frame, 0.0))
    p.append(fbox(face, u, o + 0.155, z - ih * 0.36, iw, 0.070, 0.035, frame, 0.0))
    # Ventall de raigs a la tarja
    top_z = z + ih / 2
    for i in range(1, 8):
        a = pi * i / 8
        r = min(iw * 0.26, 1.35)
        q = (top_z - tr) / max(0.001, sin(a))
        r = min(r, q)
        p.append(L.bar3(place(face, u, o + 0.15, tr), place(face, u + r * cos(a), o + 0.15, tr + r * sin(a)), 0.026, 0.05, frame, 0.0))
    p.append(fbox(face, u, o - 0.02, z0 + sill - 0.026, w + 0.34, 0.24, 0.06, BLACK if trim != PAINT else trim, 0.010))
    for s in (-1, 1):
        p.append(fbox(face, u + s * (w / 2 + 0.075), o - 0.015, z, 0.18, 0.05, h + 0.02, trim, 0.008))
    p.append(fbox(face, u, o - 0.018, z + h / 2 + 0.085, w + 0.36, 0.056, 0.19, trim, 0.008))
    if cloth:
        zt = z0 + top + 0.20
        for grow, zz, hh, out in ((0.56, 0.0, 0.17, 0.20), (0.40, 0.14, 0.11, 0.164), (0.10, 0.23, 0.08, 0.134)):
            p.append(fbox(face, u, o - out / 2, zt + zz, w + 2 * grow, out, hh, WOOD, 0.008))
        p.append(fbox(face, u, o - 0.203, zt - 0.055, w + 1.10, 0.010, 0.018, BRASS, 0.0))
        for s in (-1, 1):
            drape(p, face, u + s * (w / 2 + 0.16), o - 0.03, z0 + floor + 0.02, zt - 0.02, 0.62, cloth, -s)


def free_spans(rect, side, openings, pad):
    """Trams de paret sense obertures, en `u`."""
    _, a, b = side_of(rect, side)
    gaps = []
    for s, c, w, *_rest in openings:
        if s == side:
            u = c if side in "ns" else -c
            gaps.append((u - w / 2 - pad, u + w / 2 + pad))
    out, cur = [], a
    for g0, g1 in sorted(gaps):
        if g0 > cur:
            out.append((cur, g0))
        cur = max(cur, g1)
    if b > cur:
        out.append((cur, b))
    return out


def shell(p, rect, z0, h, openings, mat, style):
    """Folre de les quatre parets i les obertures. Torna els trams lliures."""
    grand = style["grand"]
    spans = {}
    for side in "nsew":
        o, a, b = side_of(rect, side)
        holes = []
        for s, c, w, sill, top, kind in openings:
            if s != side:
                continue
            u = c if side in "ns" else -c
            if kind == "door":
                holes.append(hole(u, w - 0.24, z0 - 0.02, z0 + top - 0.10))
                portal(p, side, u, w, top, o, z0, grand, style.get("portal", BLACK))
            else:
                holes.append(hole(u, w - 0.02, z0 + sill, z0 + top))
                window(p, side, u, z0, w, sill, top, o, BRONZE, style.get("casing", WOOD), style.get("cloth") if kind == "drape" else None)
        p.append(arch_wall(side, a, b, z0 - 0.02, z0 + h, o, o + 0.02, mat, holes))
        spans[side] = free_spans(rect, side, openings, 0.27 if grand else 0.02)
    return spans


def solid_spans(rect, side, openings):
    """Trams que no toquen ni marcs ni cortines."""
    return free_spans(rect, side, [q for q in openings], 0.55)


def noble(p, rect, z0, h, openings, style):
    """Sala noble: sòcol, arrambador o plafons, pilastres i cornisa."""
    spans = shell(p, rect, z0, h, openings, style["wall"], style)
    doors = [q for q in openings if q[5] == "door"]
    for side in "nsew":
        o, _, _ = side_of(rect, side)
        for a, b in free_spans(rect, side, doors, 0.20):
            p.append(strip(side, a, b, o, z0, PLINTH if style["dado"] != "wood" else SKIRT, BLACK if style["dado"] != "wood" else WOOD))
        low = [q for q in doors]
        if style["dado"] == "wood":
            for a, b in free_spans(rect, side, low, 0.20):
                wood_dado_at(p, side, a, b, o, z0, style.get("dado_h", 1.05))
        for a, b in solid_spans(rect, side, openings):
            w = b - a
            if w < 0.55 or style["fields"] == "none":
                continue
            top = z0 + h - style["cornice"]
            if style["fields"] == "stone":
                reed = 0.36
                n = max(1, round((w - reed) / 2.6))
                step = (w - reed) / n
                for i in range(n + 1):
                    reeds(p, side, a + reed / 2 + step * i, o, z0, top, reed, style["reed"])
                for i in range(n):
                    c = a + reed / 2 + step * (i + 0.5)
                    fw = step - reed - 0.18
                    if fw > 0.4:
                        field(p, side, c, z0 + 0.42 + (top - z0 - 0.62) / 2, fw, top - z0 - 0.76, o, style["trim"], style["inner"])
            elif style["fields"] == "high":
                # Plafons de fusta fins a la motllura, amb l'arrel al mig
                n = max(1, round(w / 1.25))
                step = w / n
                for i in range(n):
                    c = a + step * (i + 0.5)
                    if step > 0.5:
                        field(p, side, c, z0 + 0.45 + 1.62, step - 0.14, 3.05, o, WOOD, BURL)
        if style["fields"] == "high":
            for a, b in free_spans(rect, side, openings, 0.30):
                p.append(strip(side, a, b, o, z0 + 3.72, CAP, WOOD))
                p.append(fbox(side, (a + b) / 2, o - 0.012, z0 + 3.64, b - a, 0.012, 0.016, BRASS, 0.0))
    return spans


def wood_dado_at(p, face, a, b, o, z0, h):
    """`wood_dado` treballa des de zero; aquí s'aixeca a la cota de la planta."""
    if b - a < 0.25:
        return
    n = len(p)
    wood_dado(p, face, [(a, b)], o, h, WOOD, pitch=0.80)
    for obj in p[n:]:
        obj.location.z += z0
    p.append(fbox(face, (a + b) / 2, o - 0.024, z0 + h - 0.075, b - a, 0.010, 0.012, BRASS, 0.0))


def crown(p, rect, z, mat, profile=STEPS, line=True):
    p.append(ring_strip(rect, z, profile, mat))
    if line:
        x0, x1, z0, z1 = rect
        for d, h in ((0.095, -0.19), (0.175, -0.095)):
            p.append(ring_strip(rect, z, [(d - 0.01, h - 0.009), (d + 0.004, h - 0.009), (d + 0.004, h + 0.009), (d - 0.01, h + 0.009)], BRASS))
        _ = (x0, x1, z0, z1)


def rods(p, items, mat):
    """Barres rectes sense bisell, totes en una malla: (a, b, gruix)."""
    bm = bmesh.new()
    for a, b, w in items:
        a, b = Vector(a), Vector(b)
        d = (b - a).normalized()
        s = d.cross(Vector((0, 0, 1)))
        s = s.normalized() if s.length > 0.05 else Vector((1, 0, 0))
        t = d.cross(s)
        r = [[bm.verts.new(q + (s * i + t * j) * w / 2) for i, j in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for q in (a, b)]
        for i in range(4):
            bm.faces.new((r[0][i], r[0][(i + 1) % 4], r[1][(i + 1) % 4], r[1][i]))
        bm.faces.new(r[0])
        bm.faces.new(r[1])
    p.append(new_object(bm, "Barres", mat))


def rail(p, a, b, z, height=1.0, bay=1.9, slope=0.0):
    """Barana déco: muntants, ventalls de ferro i passamà de noguera."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    run = (dx * dx + dy * dy) ** 0.5
    n = max(1, round(run / bay))

    def at(t, h):
        return (a[0] + dx * t, a[1] + dy * t, z + slope * t + h)
    for i in range(n + 1):
        q = at(i / n, 0)
        p.append(L.box((0.065, 0.065, height + 0.02), (q[0], q[1], q[2] + height / 2 + 0.01), mat_name=BRONZE, bevel=0.0, segs=1))
        p.append(L.box((0.10, 0.10, 0.10), (q[0], q[1], q[2] + 0.05), mat_name=BRONZE, bevel=0.008, segs=1))
        p.append(L.box((0.082, 0.082, 0.035), (q[0], q[1], q[2] + height * 0.80), mat_name=BRASS, bevel=0.004, segs=1))
    for h, th in ((0.09, 0.035), (height * 0.80, 0.022), (height - 0.03, 0.026)):
        p.append(L.bar3(at(0, h), at(1, h), 0.034, th, BRONZE, 0.0))
    p.append(L.bar3(at(0, height + 0.028), at(1, height + 0.028), 0.095, 0.056, WOOD, 0.016))
    half = run / n / 2
    top = height * 0.80 - 0.09
    iron, gold = [], []
    for i in range(n):
        t = (i + 0.5) / n
        # Raigs del ventall, des del peu del vano
        for k in range(1, 8):
            an = pi * k / 8
            r = min(half * 0.94 / max(0.001, abs(cos(an))), top / max(0.001, sin(an)))
            c, s = cos(an) * r, sin(an) * r
            iron.append((at(t, 0.10), at(t + c / run, 0.10 + s), 0.014))
        prev = None
        for k in range(0, 13):
            an = pi * k / 12
            q = at(t + cos(an) * 0.30 / run, 0.10 + sin(an) * 0.30)
            if prev:
                gold.append((prev, q, 0.020))
            prev = q
    rods(p, iron, BRONZE)
    rods(p, gold, BRASS)
