"""Interior de les cases dels veïns d'El Raso.

La planta és la de `fib/scripts/casa_raso_layout.gd`: X ±7,2, Z ±6,2 i 3,4 m
d'alçada. Les cares són les de `pilot_facade`, vistes des de dins: `o` creix cap
a fora i, a les parets 'e' i 'w', `u` és menys la Z de Godot.
"""
from math import cos, pi, sin

import mansion_builder_lib as L
from mansion_builder_lib import bar3
from pilot_car import loft
from pilot_facade import _frame, building, fbox, finish, flat, place, wall

X, Z, H, T = 7.08, 6.08, 3.4, 0.24
JOIST = 0.6875
WALL, DADO, TRIM, TILE = "MAT_InnerWall", "MAT_InnerDado", "MAT_InnerTrim", "MAT_InnerKitchenTile"
BEAM, VAULT, FRAME, GLASS = "MAT_InnerBeam", "MAT_InnerVault", "MAT_InnerFrame", "MAT_InnerWindow"


def _window(p, face, u, z, w, h, inner, boards=0):
    """Finestra al fons del gruix de la paret, amb llinda de fusta i ampit de rajola."""
    o = inner + 0.15
    p.append(fbox(face, u, o + 0.02, z, w, 0.02, h, GLASS, 0.0))
    p.append(_frame(face, u, z, w + 0.02, h + 0.02, o - 0.05, o + 0.02, 0.06, FRAME))
    leaves = 2
    for i in range(leaves):
        lw = (w - 0.10) / leaves
        cu = u - w / 2 + 0.05 + lw * (i + 0.5)
        p.append(_frame(face, cu, z, lw - 0.004, h - 0.10, o - 0.066, o + 0.006, 0.055, FRAME))
        if h > 0.8:
            p.append(fbox(face, cu, o - 0.03, z + 0.12, lw - 0.10, 0.03, 0.028, FRAME, 0.0))
    p.append(fbox(face, u + 0.03, o - 0.076, z - 0.02, 0.018, 0.024, 0.11, "MAT_Iron", 0.003))
    p.append(fbox(face, u, inner + 0.03, z + h / 2 + 0.075, w + 0.34, 0.10, 0.17, BEAM, 0.014))
    p.append(fbox(face, u, inner + 0.03, z - h / 2 - 0.013, w + 0.14, 0.16, 0.045, TRIM, 0.01))
    for k in range(boards):
        a, b = ((0.24, 0.12), (-0.30, -0.22), (0.02, 0.09))[k]
        s = w / 2 + 0.16
        p.append(bar3(place(face, u - s, inner - 0.016, z + a), place(face, u + s, inner - 0.016, z + b),
                      0.17 if face in "sn" else 0.028, 0.028 if face in "sn" else 0.17, "MAT_PoleWood", 0.005))


def _dado(p, face, spans, inner, h=1.10, mat=DADO):
    """Sòcol de la paret, amb la motllura de dalt i el rodapeu."""
    for a, b in spans:
        c, w = (a + b) / 2, b - a
        p.append(fbox(face, c, inner - 0.004, h / 2, w, 0.036, h, mat, 0.0))
        p.append(fbox(face, c, inner - 0.012, h + 0.018, w, 0.060, 0.046, TRIM, 0.012))
        p.append(fbox(face, c, inner - 0.016, 0.055, w, 0.050, 0.11, TRIM, 0.010))


def _ceiling(p):
    """Bigues i revoltons: el sostre de sempre de les cases de poble."""
    xs = [-1.0 + JOIST * k for k in range(-8, 12)]
    for i, x in enumerate(xs):
        p.append(L.box((0.115, 2 * Z + 0.1, 0.17), (x, 0, H - 0.055 + 0.006 * sin(i * 2.3)), mat_name=BEAM, bevel=0.014, segs=1))
    edges = [-X - 0.06] + xs + [X + 0.06]
    for a, b in zip(edges, edges[1:]):
        a, b, n = a + 0.03, b - 0.03, 6
        rise = 0.11 * min(1.0, (b - a) / 0.6)
        low = [(a + (b - a) * i / n, H - 0.01 + rise * sin(pi * i / n)) for i in range(n + 1)]
        ring = low + [(b, H + 0.16), (a, H + 0.16)]
        vault = loft([[(px, y, pz) for px, pz in ring] for y in (-Z - 0.05, Z + 0.05)], "Revolto", VAULT)
        L._shade(vault, 40.0)
        p.append(vault)
    # La jàssera que parteix la sala, amb els seus pilars i mènsules
    p.append(L.box((2 * X + 0.1, 0.27, 0.30), (0, -0.1, H - 0.27), mat_name=BEAM, bevel=0.022, segs=2))
    for s, face in ((1, "e"), (-1, "w")):
        p.append(fbox(face, -0.1, X - 0.06, (H - 0.42) / 2, 0.36, 0.20, H - 0.42, WALL, 0.03))
        p.append(loft([[place(face, -0.1 + du, o, z) for o, z in
                        ((X, H - 0.40), (X - 0.52, H - 0.40), (X - 0.50, H - 0.47), (X - 0.24, H - 0.60), (X, H - 0.62))]
                       for du in (-0.10, 0.10)], "Mensula", BEAM))


def _hearth(p, u=-1.2):
    """Llar de foc d'obra: cos amb arc, lleixa de fusta i campana que s'estreny."""
    face, back, front, half = "e", X, X - 0.56, 0.86
    for s in (-1, 1):
        p.append(fbox(face, u + s * 0.66, (back + front) / 2, 0.60, 0.40, 0.56, 1.20, WALL, 0.025))
    n, w, spring, rise = 8, 0.93, 0.62, 0.30
    lo = [(u - w / 2 * cos(pi * i / n), spring + rise * sin(pi * i / n)) for i in range(n + 1)]
    p.append(flat(face, lo + [(u + w / 2, 1.20), (u - w / 2, 1.20)], back, front + 0.006, WALL, "Arc"))
    # Rosca de maó de l'arc
    for i in range(11):
        t = pi * (i + 0.5) / 11
        c, r = (u - cos(t) * (w / 2 + 0.055), spring + sin(t) * (rise + 0.055)), 0.055
        dx, dz = -cos(t), sin(t) * 0.75
        k = (dx * dx + dz * dz) ** 0.5
        a = place(face, c[0] - dx / k * r, front - 0.006, c[1] - dz / k * r)
        b = place(face, c[0] + dx / k * r, front - 0.006, c[1] + dz / k * r)
        p.append(bar3(a, b, 0.05, 0.088, "MAT_BrickRaw", 0.006))
    p.append(fbox(face, u, back - 0.03, 0.55, w + 0.02, 0.05, 1.1, "MAT_InnerSoot", 0.0))
    p.append(fbox(face, u, (back + front) / 2 - 0.10, 0.045, w + 0.9, 0.86, 0.09, "MAT_InnerHearthBrick", 0.012))
    p.append(fbox(face, u, front + 0.22, 1.255, 2 * half + 0.24, 0.72, 0.11, BEAM, 0.02))
    rows = []
    for t in (0.0, 0.25, 0.6, 1.0):
        k = (1 - t) ** 1.5
        hw, d = 0.40 + 0.40 * k, 0.30 + 0.21 * k
        z = 1.31 + (H + 0.02 - 1.31) * t
        rows.append([place(face, u + a, o, z) for a, o in ((-hw, back), (-hw, back - d), (hw, back - d), (hw, back))])
    p.append(loft(rows, "Campana", WALL))
    for i, (du, o, z, tilt) in enumerate(((-0.10, 0.30, 0.17, 0.25), (0.13, 0.34, 0.165, -0.2), (0.02, 0.28, 0.25, 0.05))):
        a = place(face, u + du - 0.26, back - o - tilt * 0.3, z)
        b = place(face, u + du + 0.26, back - o + tilt * 0.3, z + 0.03 * (i - 1))
        p.append(L.cylinder_between(a, b, 0.05, "MAT_InnerSoot") if hasattr(L, "cylinder_between") else bar3(a, b, 0.09, 0.085, "MAT_InnerSoot", 0.02))


def house():
    p = building()
    L.AO_MIN_VALUE = 0.88
    # Parets, amb els forats de porta i finestres
    p.append(wall("n", -X - T, X + T, 0, H + 0.1, Z, Z + T, WALL, [(5.35, 2.42, 1.70, 0.55)], bevel=0.02))
    p.append(wall("w", -Z - 0.02, Z + 0.02, 0, H + 0.1, X, X + T, WALL, [(-1.7, 1.78, 1.55, 1.2)], bevel=0.02))
    p.append(wall("e", -Z - 0.02, Z + 0.02, 0, H + 0.1, X, X + T, WALL, [(2.6, 1.78, 1.55, 1.2)], bevel=0.02))
    p.append(wall("s", -X - T, X + T, 0, H + 0.1, Z, Z + T, WALL, [(0, 1.2, 1.6, 2.4)], bevel=0.02))
    _window(p, "n", 5.35, 2.42, 1.70, 0.55, Z)
    _window(p, "w", -1.7, 1.78, 1.55, 1.2, X)
    _window(p, "e", 2.6, 1.78, 1.55, 1.2, X, boards=2)
    # Sòcol; a la cuina, rajola blanca fins als armaris
    _dado(p, "n", [(-X, X)], Z)
    _dado(p, "s", [(-X, -0.96), (0.96, X)], Z)
    _dado(p, "e", [(-Z, -2.08), (0.09, Z)], X)
    _dado(p, "w", [(-Z, -0.29), (0.09, 0.62)], X)
    _dado(p, "w", [(0.62, Z)], X, 1.62, TILE)
    _ceiling(p)
    _hearth(p)
    # Marc de la porta
    for s in (-1, 1):
        p.append(fbox("s", s * 0.86, Z - 0.02, 1.24, 0.16, 0.18, 2.48, FRAME, 0.016))
    p.append(fbox("s", 0, Z - 0.026, 2.50, 2.0, 0.20, 0.19, FRAME, 0.016))
    p.append(fbox("s", 0, Z - 0.03, 0.02, 1.9, 0.22, 0.05, TRIM, 0.008))
    p.append(fbox("s", 0, Z + 0.22, 1.25, 1.9, 0.02, 2.6, "MAT_Charcoal", 0.0))
    return finish(p, "RB_HouseInterior")


ASSETS = {"RB_HouseInterior": house}
