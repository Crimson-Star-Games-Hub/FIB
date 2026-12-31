"""Objectes dels panys: ganzúes i claus del Motel. Vegeu `furn_pickups.py`."""
from math import cos, pi, sin, tau

import furn_lib as F
import mansion_builder_lib as L
from furn_lib import box, cushion, cyl, group, loft, pipe, ring, sheet
from furn_pickups import STEEL, IRON, BRASS, BLACK
from furn_plant import Y90

LEATHER = "MAT_FnLeather"


def _plate(outline, z0, z1, mat, bevel=0.0006):
    """Planxa amb el contorn donat i els cantells matats."""
    cx = sum(p[0] for p in outline) / len(outline)
    cy = sum(p[1] for p in outline) / len(outline)

    def inset(d):
        out = []
        for x, y in outline:
            r = max(1e-6, ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5)
            out.append((cx + (x - cx) * (1 - d / r), cy + (y - cy) * (1 - d / r)))
        return out
    rings = [[(x, y, z) for x, y in inset(d)] for z, d in
             ((z0, bevel), (z0 + bevel, 0), (z1 - bevel, 0), (z1, bevel))]
    obj = loft(rings, "Planxa", mat)
    L._shade(obj, 35.0)
    return F.add(obj)


def lock_picks():
    """Tres ganzúes i un tensor sobre una funda de cuir desplegada."""
    cushion((0.150, 0.086, 0.0050), (0, 0, 0.0028), LEATHER, 0.05, r=0.003, wrinkle=0.0012, n=14, seed=4)
    cushion((0.150, 0.030, 0.0040), (0, -0.026, 0.0070), LEATHER, 0.10, r=0.003, wrinkle=0.0010, n=14, seed=9)
    for k in range(5):  # costures de la butxaca
        for j in range(6):
            box((0.0008, 0.0030, 0.0008), (-0.060 + 0.030 * k, -0.038 + 0.0047 * j, 0.0094), "MAT_FnLinen", 0.0002)
    tips = (
        [(0, 0.052, 0), (0.0045, 0.058, 0)],
        [(0, 0.050, 0), (0.0030, 0.054, 0), (0, 0.058, 0), (0.0030, 0.062, 0)],
        [(0, 0.050, 0), (0.0055, 0.056, 0), (0.0010, 0.061, 0)],
    )
    for k, tip in enumerate(tips):
        with group((-0.045 + 0.030 * k, 0.0, 0.0100), (0, 0, (0.05, -0.04, 0.09)[k])):
            pipe([(0, -0.012, 0), (0, 0.030, 0)] + tip, 0.0011, STEEL, 0.002, 8)
            box((0.0078, 0.046, 0.0026), (0, -0.030, 0), (IRON, BLACK, STEEL)[k], 0.0011)
            for s in (-0.018, 0.012):
                cyl(0.0012, 0.0034, (0, -0.030 + s, 0), BRASS, segs=10)
    with group((0.047, 0.0, 0.0100), (0, 0, -0.06)):  # tensor
        pipe([(0, -0.050, 0), (0, 0.046, 0), (0.016, 0.050, 0)], 0.0016, STEEL, 0.006, 8)
    # Cordill per lligar la funda.
    pipe([(0.074, 0.010, 0.004), (0.090, 0.018, 0.0014), (0.098, 0.002, 0.0014), (0.088, -0.022, 0.0014), (0.104, -0.036, 0.0014)], 0.0011, LEATHER, 0.012, 7)


def _digit(num, w, z):
    """Xifra d'esmalt negre en relleu, centrada a l'origen."""
    r = w / 2

    def arc(cx, cy, a0, a1, n=12):
        return [(cx + r * cos(a0 + (a1 - a0) * i / n), cy + r * sin(a0 + (a1 - a0) * i / n), z) for i in range(n + 1)]
    if num == 3:
        path = arc(0, r, pi * 0.85, -pi / 2) + arc(0, -r, pi / 2, -pi * 0.85)[1:]
    else:
        path = [(r * 0.75, 2.05 * r, z), (-r * 0.35, 1.35 * r, z), (-r * 0.92, 0.35 * r, z)] + arc(0, -r, pi * 0.92, pi * 0.92 + tau, 20)
    pipe(path, 0.0011, BLACK, 0.001, 6, 2)


def _motel_key(num):
    # Clau de pany de cop: anella foradada, canó i paletó amb dents.
    with group((0.0, 0.0, 0.0032), (0, 0, 0.10)):
        ring(0.0110, 0.0026, (0, 0.0, 0), STEEL, a=30, b=10)
        cyl(0.0042, 0.0050, (0.0135, 0, 0), STEEL, Y90, 16, 0.0008)
        cyl(0.0025, 0.0440, (0.0350, 0, 0), STEEL, Y90, 16, 0.0006)
        for x, d in ((0.0445, 0.0100), (0.0480, 0.0070), (0.0515, 0.0115), (0.0550, 0.0085)):
            box((0.0032, d, 0.0024), (x, -0.0015 - d / 2, 0), STEEL, 0.0004)
        box((0.0140, 0.0050, 0.0024), (0.0498, -0.0040, 0), STEEL, 0.0004)
    # Dues anelles i la placa del Motel: rombe allargat de llautó.
    ring(0.0062, 0.0008, (-0.0150, 0.0010, 0.0032), STEEL, (0.35, 0, 0), 20, 6)
    ring(0.0056, 0.0008, (-0.0235, 0.0020, 0.0030), STEEL, (-0.30, 0, 0), 20, 6)
    with group((-0.0520, 0.0055, 0.0), (0, 0, -0.13)):
        half, wide = 0.0260, 0.0150
        rombe = [(half, 0.0025), (0.0100, wide), (-0.0100, wide), (-half, 0.0025), (-half, -0.0025), (-0.0100, -wide), (0.0100, -wide), (half, -0.0025)]
        _plate(rombe, 0.0, 0.0030, BRASS)
        _plate([(x * 0.84, y * 0.80) for x, y in rombe], 0.0028, 0.0036, "MAT_FnPaintRed", 0.0003)
        _plate([(x * 0.76, y * 0.70) for x, y in rombe], 0.0034, 0.0041, BRASS, 0.0003)
        ring(0.0024, 0.0007, (half - 0.0045, 0, 0.0040), STEEL, a=16, b=6)
        with group((0, 0, 0), (0, 0, 0)):
            _digit(num, 0.0074, 0.0044)


ASSETS = {
    "PK_LockPicks": lock_picks,
    "PK_MotelKey3": lambda: _motel_key(3),
    "PK_MotelKey6": lambda: _motel_key(6),
}
