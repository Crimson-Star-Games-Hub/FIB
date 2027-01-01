"""Mides, façana i esfondraments de l'Hospital Universitari de Terrassa (`hut_edifici.py` i `hut_ruina.py`).

El bloc surt de l'hospital de debò: arrebossat salmó, finestres apaïsades amb marc clar, una planta tècnica de lames
fosques a dalt i un tall de vidre fosc que separa les dues ales. Davant hi ha el cos baix de formigó amb aletes.
"""
from hospital_parts import *  # noqa: F401,F403
from hospital_parts import P  # noqa: F401

RENDER, CREAM, LOUVRE = "MAT_KcHutRender", "MAT_KcHutCream", "MAT_KcHutLouvre"
INNER, TILE, BLOCK = "MAT_KcHutInner", "MAT_KcTileCream", "MAT_KcBrickIndustrial"
BAY, DEPTH, PB, FL, N = 8.0, 14.0, 4.5, 3.3, 8
ROOF = PB + N * FL               # 30,9: terra de la planta de lames
LID = ROOF + 2.2                 # 33,1: terrat
CAP = LID + 0.62                 # 33,7: dalt de l'ampit
DEEP = 0.30
WIDE = (7, 6, 5, 2, 1)           # plantes de finestra apaïsada; la resta en tenen de petites


def windows(u0, u1, floors, step=4.0):
    """Forats [(u, z, ample, alt)] de les plantes `floors`."""
    out = []
    for k in floors:
        n = round((u1 - u0) / step)
        for i in range(n):
            u, z = u0 + step * (i + 0.5), PB + FL * k + 1.78
            if k in WIDE:
                out.append((u, z, step - 0.72, 1.42))
            else:
                out += [(u - step / 4, z, 1.12, 1.30), (u + step / 4, z, 1.12, 1.30)]
    return out


def low_windows(u0, u1):
    n = round((u1 - u0) / 2)
    return [(u0 + 2 * i + 1, 2.35, 1.35, 1.95) for i in range(n)]


def glazing(face, holes, o, seed, worn):
    """Marcs, persianes i finestres trencades; el vidre ja hi és."""
    rng = Random(seed)
    whole = ruin_windows(face, holes, o, seed, DEEP, worn, (PLANKG, SHEET, DARK, DARK, DARK)) if worn else holes
    lights(face, [h for h in whole if h[2] > 2], o, DEEP, SHELL, 4, 1, 0.075)
    lights(face, [h for h in whole if h[2] < 2], o, DEEP, SHELL, 2, 1, 0.075)
    for u, z, w, h in whole:
        for i in range(2 if w > 2 else 1):
            if rng.random() < 0.34:      # una persiana per parella de fulles
                x, s = (u + (i - 0.5) * w / 2, w / 2) if w > 2 else (u, w)
                add(blind(face, x, o - DEEP + 0.115, z + h / 2 - 0.005, s - 0.06, h * rng.choice((0.3, 0.5, 0.8)), SHELL, 0.14))


def crowning(face, u0, u1, o, seed=0, lost=0.0):
    """Planta tècnica: una ranura seguida de lames fosques entre dues faixes de paret, amb l'ampit del terrat."""
    c, w, rng = (u0 + u1) / 2, u1 - u0, Random(seed)
    plain(face, [(c, o - 0.20, ROOF + 0.10, w, 0.40, 0.44), (c, o - 0.20, (LID - 0.16 + CAP) / 2, w, 0.40, CAP - LID + 0.16)], RENDER)
    plain(face, [(c, o - 0.20, CAP + 0.035, w, 0.50, 0.07)], ALU)
    plain(face, [(c, o - 0.42, (ROOF + LID) / 2, w, 0.05, LID - ROOF)], DARK)
    z0, z1 = ROOF + 0.32, LID - 0.16
    n = 12
    plain(face, [(c, o - 0.13 - 0.012 * (i % 2), z0 + (z1 - z0) * (i + 0.5) / n, w, 0.11, 0.085) for i in range(n) if rng.random() >= lost], LOUVRE)
    boxes(face, [(u0 + w * (i + 0.5) / round(w / 2), o - 0.22, (z0 + z1) / 2, 0.07, 0.07, z1 - z0) for i in range(round(w / 2))], STEEL)


def facade(face, u0, u1, o, seed, worn=0.1, step=4.0, ground=True, lost=0.04):
    """Façana sencera d'un tram, del terra a l'ampit."""
    holes = windows(u0, u1, range(N), step) + (low_windows(u0, u1) if ground else [])
    pierced(face, u0, u1, 0, ROOF - 0.12, o, RENDER, holes, DEEP, GLASS, None, ())
    unworn(P[-2], face)
    c, w = (u0 + u1) / 2, u1 - u0
    plain(face, [(c, o - 0.40, ROOF / 2, w, 0.04, ROOF)], DARK)
    plain(face, [(c, o + 0.015, 0.35, w, 0.11, 0.70)], COND)
    # Junta de cada forjat i ampits d'obra
    plain(face, [(c, o + 0.012, PB + FL * k + 0.02, w, 0.05, 0.07) for k in range(N)], CREAM)
    sills(face, holes, o, CREAM, 0.07, 0.05, 0.07)
    glazing(face, holes, o, seed, worn)
    crowning(face, u0, u1, o, seed, lost)


def party_wall(x, s, top=LID, y0=0.34, y1=DEPTH - 0.34):
    """Mitgera d'un tram: només es veu si el del costat s'ha esfondrat. Guix de dins, forjats marcats i enrajolat de banys."""
    face = "e" if s > 0 else "w"
    f(face, (y0 + y1) / 2, x - 0.06, top / 2, y1 - y0, 0.10, top, INNER, 0.0)
    unworn(P[-1], face)
    boxes(face, [((y0 + y1) / 2, x - 0.05, PB + FL * k - 0.12, y1 - y0 - 0.02, 0.096, 0.26) for k in range(N + 1)], COND)


def terrace(u0, u1, y0=0.0, y1=DEPTH):
    c, w = (u0 + u1) / 2, u1 - u0
    plain("s", [(c, -(y0 + y1) / 2, LID - 0.14, w, y1 - y0 - 0.8, 0.28)], COND)
    plain("s", [(c, -(y0 + y1) / 2, LID + 0.015, w, y1 - y0 - 0.8, 0.03)], ASPHALT)


def rebar_row(rng, pts, out, mat="MAT_Rust", drop=0.5, every=1):
    """Armadures que surten de la vora trencada d'un forjat, a cada punt de `pts` cap a `out` (x, y)."""
    rows = []
    for p in pts[::every]:
        p, reach = Vector(p), rng.uniform(0.35, 1.25)
        d = Vector((out[0] + rng.uniform(-0.3, 0.3), out[1] + rng.uniform(-0.3, 0.3), 0)).normalized()
        sag = rng.uniform(0.0, drop)
        rows.append([p - d * 0.1, p + d * reach * 0.5 - Vector((0, 0, sag * 0.25)), p + d * reach - Vector((0, 0, sag + 0.05))])
    bars(rows, 0.022, mat, sides=3)


def torn_slab(u0, u1, edge, z, seed, y1=DEPTH - 0.42, thick=0.26, step=0.55, finish="MAT_KcHutFloor"):
    """Forjat trencat: va del fons (`y1`) fins a una vora irregular `edge(u)`, amb el paviment arrencat i els ferros a l'aire."""
    rng = Random(seed)
    n = round((u1 - u0) / step)
    line = [(u0 + (u1 - u0) * i / n, edge(u0 + (u1 - u0) * i / n) + (rng.uniform(-0.32, 0.32) if 0 < i < n else 0)) for i in range(n + 1)]
    line = [(x, min(y, y1 - 0.5)) for x, y in line]
    # Una franja per tram: el contorn és massa còncau per a un sol polígon.
    bm = bmesh.new()

    def strip(pull, za, zb, back):
        for (xa, ya), (xb, yb) in zip(line, line[1:]):
            vs = [bm.verts.new(v) for v in ((xa, ya + pull, za), (xb, yb + pull, za), (xb, back, za), (xa, back, za),
                                            (xa, ya + pull * 1.0, zb), (xb, yb + pull, zb), (xb, back, zb), (xa, back, zb))]
            for q in ((3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4)):
                bm.faces.new([vs[k] for k in q])
    strip(0.0, z - thick, z, y1)
    obj = new_object(bm, "Forjat", COND)
    L._shade(obj, 30.0)
    add(obj)
    bm = bmesh.new()
    strip(0.45, z - 0.004, z + 0.022, y1)
    obj = new_object(bm, "Paviment", finish)
    L._shade(obj, 30.0)
    add(obj)
    rebar_row(rng, [(x, y, z - thick * 0.6) for x, y in line[1:-1]], (0, -1))
    return line


def column(x, y, z0, z1, snapped=False, seed=0, w=0.38):
    """Pilar; trencat, ensenya les barres torçades."""
    box((w, w, z1 - z0), (x, y, (z0 + z1) / 2), COND, 0.0)
    if snapped:
        rng = Random(seed)
        add(chunk(rng, (w * 1.05, w * 1.05, 0.4), COND, (x, y, z1 + 0.02), rough=0.07))
        bars([[(x + a * 0.12, y + b * 0.12, z1), (x + a * 0.16 + rng.uniform(-0.1, 0.1), y + b * 0.16, z1 + 0.45),
               (x + a * 0.3 + rng.uniform(-0.4, 0.4), y + b * 0.3 + rng.uniform(-0.4, 0.2), z1 + rng.uniform(0.6, 1.1))] for a in (-1, 1) for b in (-1, 1)], 0.024, "MAT_Rust", sides=3)


def hanging_slab(x, y, z, w, d, tilt, yaw=0.0, mat=COND, face=RENDER):
    """Tros de forjat o de façana que penja de les armadures: `tilt` graus cap avall pel davant."""
    a = radians(tilt)
    with group((x, y, z), (a, 0, radians(yaw))):
        add(flat("s", [(-w / 2, 0), (-w / 2 + 0.2, -d * 0.55), (-w * 0.30, -d * 0.93), (-w * 0.05, -d * 0.82), (w * 0.22, -d), (w * 0.43, -d * 0.7), (w / 2, -d * 0.28), (w / 2 - 0.15, 0)], -0.12, 0.10, mat))
        if face:
            add(flat("s", [(-w / 2 + 0.15, -0.1), (-w / 2 + 0.3, -d * 0.5), (-w * 0.1, -d * 0.7), (w * 0.3, -d * 0.62), (w / 2 - 0.25, -0.2)], 0.095, 0.13, face))
        rng = Random(int(x * 7 + z * 3))
        bars([[(u, 0, -0.1), (u + rng.uniform(-0.1, 0.1), -0.05, 0.3), (u, 0.25, 0.55)] for u in (-w * 0.35, -w * 0.1, w * 0.15, w * 0.38)], 0.024, "MAT_Rust", sides=3)


def room_bits(rng, x, y, z):
    """El que queda d'una habitació a la vora del buit: somier, armari, tubs o un radiador."""
    kind = rng.randrange(3)
    if kind == 0:
        with group((x, y, z + 0.03), (0, rng.uniform(-0.1, 0.1), rng.uniform(-0.6, 0.6))):
            boxes("s", [(0, 0, 0.5, 1.95, 0.85, 0.10), (-0.95, 0, 0.55, 0.05, 0.85, 0.75), (0.95, 0, 0.45, 0.05, 0.85, 0.55)], SHELL)
            boxes("s", [(a * 0.85, b * 0.36, 0.23, 0.05, 0.05, 0.46) for a in (-1, 1) for b in (-1, 1)], STEEL)
    elif kind == 1:
        box((0.9, 0.5, 1.8), (x, y, z + 0.92), SHELL, 0.01)
        box((0.44, 0.03, 1.66), (x - 0.5, y - 0.45, z + 0.92), SHELL, 0.0, (0, 0, 1.1))
    else:
        for i in range(3):
            pipe([(x + i * 0.14, y, z + FL - 0.3), (x + i * 0.14, y - 0.2, z + 1.6 - i * 0.2), (x + i * 0.2, y - 0.5, z + 0.7)], 0.03, ZINC, 0.1, 6)


def rubble(x, y, r, h, seed, count, collide=True):
    """Runa del mateix edifici: arrebossat salmó, totxo i formigó amb ferros."""
    debris(x, y, r, h, seed, count, (RENDER, COND, BLOCK, CREAM, COND), collide=collide)
    rng = Random(seed + 50)
    for i in range(max(3, count // 9)):
        a, d = rng.random() * tau, r * rng.uniform(0.15, 0.7)
        s = rng.uniform(0.8, 1.7)
        add(chunk(rng, (s, s * 0.7, 0.28), (RENDER, COND)[i % 2], (x + d * cos(a), y + d * sin(a), h * (1 - d / r) * 0.8 + 0.18), rough=0.05))
        P[-1].rotation_euler = (rng.uniform(-0.5, 0.5), rng.uniform(-0.4, 0.4), rng.random() * tau)
    bars([[(x + r * 0.6 * cos(a), y + r * 0.6 * sin(a), 0.1), (x + r * 0.62 * cos(a), y + r * 0.62 * sin(a), h * 0.7), (x + r * 0.9 * cos(a + 0.3), y + r * 0.9 * sin(a + 0.3), h * 0.7 + rng.uniform(0.2, 0.7))]
          for a in [rng.random() * tau for _ in range(count // 4)]], 0.024, "MAT_Rust", sides=3)


def ragged_wall(face, strips, o0, o1, mat, holes, seed, tooth=1.3):
    """Mur esbotzat: com `broken_wall()`, però la vora salta a cops, amb dents de totxo i entrants, en lloc d'ondular.

    `strips`: [(u0, u1, alçada a u0, alçada a u1)] de costat a costat."""
    rng = Random(seed)
    for u0, u1, h0, h1 in strips:
        marks, hs, u = [], [], u0
        while u < u1 - 0.25:
            w = min(rng.choice((0.22, 0.34, 0.5, 0.75, 1.0)), u1 - u)
            base = h0 + (h1 - h0) * (u + w / 2 - u0) / (u1 - u0)
            z = base + rng.uniform(-tooth, tooth) * rng.choice((0.25, 0.6, 1.0))
            marks += [u, u + w - 0.05]
            hs += [z + rng.uniform(-0.06, 0.06), z + rng.uniform(-0.16, 0.16)]
            u += w
        marks.append(u1)
        hs.append(hs[-1])
        low = min(hs) - 0.05
        table = list(zip(marks, hs))

        def top(x, rows=table, base=low):
            a = max([r for r in rows if r[0] <= x + 1e-4], default=rows[0], key=lambda r: r[0])
            b = min([r for r in rows if r[0] >= x - 1e-4], default=rows[-1], key=lambda r: r[0])
            t_ = 0.0 if b[0] - a[0] < 1e-4 else (x - a[0]) / (b[0] - a[0])
            return a[1] + (b[1] - a[1]) * t_ - base
        mine = [h for h in holes if u0 <= h[0] <= u1 and h[1] + h[3] / 2 < low - 0.05]
        add(wall(face, u0, u1, 0.0, low, o0, o1, mat, mine, top, 0.0, marks[1:-1]))
        for x, z in table[1:-1:3]:          # totxos i morter que encara s'hi aguanten
            s = rng.uniform(0.16, 0.34)
            add(chunk(rng, (s, abs(o1 - o0) * 0.9, s * 0.8), rng.choice((BLOCK, COND, CREAM)), place(face, x, (o0 + o1) / 2, z - 0.02), rough=0.03))
