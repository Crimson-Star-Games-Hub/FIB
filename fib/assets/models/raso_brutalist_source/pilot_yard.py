"""Contenidors, bidons i caixes d'El Raso. Davant cap a -Y, origen a terra.

La planxa pintada es diu `MAT_YardPaint`: Godot la canvia de color segons el lloc.
"""
from math import cos, pi, radians, sin
from random import Random

from mathutils import Vector, noise

from mansion_builder_lib import bar3, box, cylinder, lathe
from pilot_car import loft
from pilot_facade import building, finish
from pilot_props import tube

PAINT, IRON, RUST, DARK = "MAT_YardPaint", "MAT_Iron", "MAT_Rust", "MAT_Charcoal"
PLATE = "MAT_FrameWhite"
WOOD, OLD_WOOD = "MAT_ShutterWood", "MAT_PoleWood"


def rrect(hx, hy, r, z, steps=4, cx=0.0, cy=0.0):
    """Contorn rectangular de cantons rodons a l'alçada `z`."""
    out = []
    for k, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        for i in range(steps + 1):
            a = pi / 2 * (k + i / steps)
            out.append((cx + sx * (hx - r) + r * cos(a), cy + sy * (hy - r) + r * sin(a), z))
    return out


def dent(obj, amount, scale=3.0, seed=0.0):
    """Abonyega una peça sense moure'n la base."""
    for v in obj.data.vertices:
        if v.co.z > 0.05:
            v.co += noise.noise_vector(v.co * scale + Vector((seed, seed, seed))) * amount
    return obj


def dumpster():
    """Contenidor de rodes de planxa, amb la tapa corba mig oberta."""
    p = building()
    p.append(dent(loft([rrect(0.80, 0.44, 0.10, 0.24), rrect(0.83, 0.47, 0.10, 0.30), rrect(0.95, 0.59, 0.09, 1.04),
                        rrect(1.01, 0.65, 0.09, 1.05), rrect(1.01, 0.65, 0.09, 1.10), rrect(0.93, 0.57, 0.08, 1.10),
                        rrect(0.92, 0.56, 0.08, 0.98)], "Cos", PAINT), 0.012, 2.2))
    for x in (-0.62, -0.21, 0.21, 0.62):
        for s in (-1, 1):
            p.append(bar3((x, s * 0.472, 0.32), (x * 1.12, s * 0.592, 1.02), 0.075, 0.035, PAINT, 0.012))
    # Tapa: arc de planxa que balla sobre les frontisses del darrere.
    arc = [(-0.64 + 1.28 * i / 9, 1.125 + 0.15 * sin(pi * i / 9)) for i in range(10)]
    for x0, x1, tilt in ((-1.0, -0.01, 0.0), (0.01, 1.0, 0.09)):
        def lift(y, z, t=tilt):
            return z + (0.64 - y) * t
        ring = [(y, lift(y, z)) for y, z in arc] + [(y, lift(y, z) - 0.025) for y, z in reversed(arc)]
        p.append(loft([[(x, y, z) for y, z in ring] for x in (x0, x1)], "Tapa", PAINT))
        p.append(bar3(((x0 + x1) / 2 - 0.16, -0.665, lift(-0.64, 1.13)), ((x0 + x1) / 2 + 0.16, -0.665, lift(-0.64, 1.13)), 0.03, 0.03, IRON, 0.004))
    p.append(cylinder(0.022, 1.96, (0, 0.655, 1.12), (0, radians(90), 0), RUST, 10))
    for s in (-1, 1):
        p.append(cylinder(0.035, 0.10, (s * 1.03, 0, 0.93), (0, radians(90), 0), IRON, 12, bevel=0.004))
        p.append(box((0.03, 0.26, 0.20), (s * 0.975, 0, 0.90), mat_name=RUST, bevel=0.006, segs=1))
        for y in (-0.32, 0.32):
            p.append(box((0.13, 0.13, 0.03), (s * 0.62, y, 0.228), mat_name=IRON, bevel=0.004, segs=1))
            for k in (-1, 1):
                p.append(box((0.012, 0.07, 0.13), (s * 0.62 + k * 0.038, y + 0.02, 0.155), mat_name=IRON, bevel=0.0))
            p.append(cylinder(0.092, 0.05, (s * 0.62, y + 0.03, 0.092), (0, radians(90), 0), "MAT_Rubber", 18, bevel=0.008))
    p.append(box((0.46, 0.012, 0.20), (0.0, -0.555, 0.74), (radians(-9.5), 0, 0), "MAT_FrameWhite", 0.0))
    return finish(p, "RB_DumpsterSteel")


def drum():
    """Bidó de 200 litres, abonyegat, amb la tapa enfonsada."""
    p = building()
    prof = [(0.0, 0.015), (0.268, 0.015), (0.285, 0.0), (0.293, 0.012), (0.285, 0.03)]
    for z in (0.30, 0.59):
        prof += [(0.285, z - 0.035), (0.300, z - 0.012), (0.300, z + 0.012), (0.285, z + 0.035)]
    prof += [(0.285, 0.855), (0.293, 0.872), (0.293, 0.888), (0.280, 0.890), (0.274, 0.862), (0.0, 0.858)]
    p.append(dent(lathe(prof, PAINT, 28), 0.012, 4.0, 3.0))
    p.append(cylinder(0.034, 0.022, (0.17, 0.06, 0.868), mat_name=IRON, segments=10, bevel=0.003))
    p.append(cylinder(0.018, 0.018, (-0.19, -0.03, 0.867), mat_name=IRON, segments=8))
    return finish(p, "RB_DrumSteel")


def slats(p, cx, cy, z0, w, d, h, rows, rng, wood=WOOD, gap=0.018, missing=()):
    """Quatre costats de llistons desiguals amb muntants a dins dels cantons."""
    pitch = h / rows
    for side in range(4):
        along, off = (w, d / 2) if side < 2 else (d - 0.03, w / 2)
        s = 1 if side % 2 else -1
        for i in range(rows):
            if (side, i) in missing:
                continue
            z = z0 + pitch * (i + 0.5) + rng.uniform(-0.003, 0.003)
            size = (along + rng.uniform(-0.012, 0.008), 0.016, pitch - gap)
            rot = rng.uniform(-0.012, 0.012)
            if side < 2:
                p.append(box(size, (cx, cy + s * off, z), (0, rot, 0), wood, 0.003, segs=1))
            else:
                p.append(box((0.016, size[0], size[2]), (cx + s * off, cy, z), (rot, 0, 0), wood, 0.003, segs=1))
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.045, 0.045, h - 0.01), (cx + sx * (w / 2 - 0.034), cy + sy * (d / 2 - 0.034), z0 + h / 2), mat_name=OLD_WOOD, bevel=0.0))


def crate():
    """Caixa de fusta clavada, amb un llistó arrencat i tirants en diagonal."""
    p = building()
    rng = Random(5)
    p.append(box((0.80, 0.60, 0.50), (0, 0, 0.33), mat_name=DARK, bevel=0.0))
    for y in (-0.24, 0.24):
        p.append(box((0.84, 0.08, 0.05), (0, y, 0.025), mat_name=OLD_WOOD, bevel=0.004, segs=1))
    slats(p, 0, 0, 0.06, 0.86, 0.66, 0.54, 4, rng, missing=((0, 2),))
    for i in range(5):
        p.append(box((0.89, 0.124, 0.02), (rng.uniform(-0.008, 0.008), -0.276 + i * 0.138, 0.615), (0, 0, rng.uniform(-0.01, 0.01)), WOOD, 0.003, segs=1))
    for s in (-1, 1):
        p.append(bar3((s * 0.40, -0.348, 0.09), (-s * 0.40 if s > 0 else 0.40, -0.348, 0.57), 0.07, 0.016, OLD_WOOD, 0.003) if s > 0 else
                 bar3((-0.38, 0.348, 0.09), (0.38, 0.348, 0.57), 0.07, 0.016, OLD_WOOD, 0.003))
        p.append(box((0.07, 0.69, 0.018), (s * 0.36, 0, 0.633), mat_name=OLD_WOOD, bevel=0.003, segs=1))
    return finish(p, "RB_CrateSlats")


def _wave(length, pitch=0.27, depth=0.07):
    """Perfil trapezoidal d'una paret de contenidor: [(u, sortida)]."""
    n = round(length / pitch)
    step, out = length / n, []
    for i in range(n):
        a = -length / 2 + step * i
        out += [(a + step * 0.08, 0.0), (a + step * 0.40, 0.0), (a + step * 0.58, depth), (a + step * 0.90, depth)]
    return [(-length / 2, 0.0)] + out + [(length / 2, 0.0)]


def container():
    """Contenidor de 6 m: parets ondulades, cantoneres i portes a l'oest."""
    p = building()
    hx, hy, z0, z1 = 2.93, 1.13, 0.16, 2.46
    side = _wave(5.72)
    for s in (-1, 1):
        pts = [(u, s * (hy + o - 0.045)) for u, o in side] + [(2.86, s * (hy - 0.09)), (-2.86, s * (hy - 0.09))]
        p.append(loft([[(x, y, z) for x, y in pts] for z in (z0, 1.31, z1)], "Paret", PAINT))
        for z, h in ((0.10, 0.15), (2.50, 0.12)):
            p.append(box((5.76, 0.13, h), (0, s * hy, z), mat_name=PAINT, bevel=0.008, segs=1))
        for x in (-hx, hx):
            p.append(box((0.15, 0.15, 2.34), (x, s * hy, 1.30), mat_name=PAINT, bevel=0.01, segs=1))
            for z in (0.085, 2.535):
                p.append(box((0.19, 0.19, 0.15), (x, s * hy, z), mat_name=IRON, bevel=0.012, segs=1))
    end = _wave(2.10, 0.26, 0.05)
    pts = [(hx + o - 0.02, u) for u, o in end] + [(hx - 0.06, 1.05), (hx - 0.06, -1.05)]
    p.append(loft([[(x, y, z) for x, y in pts] for z in (z0, 1.31, z1)], "Fons", PAINT))
    for x in (-hx, hx):
        for z, h in ((0.10, 0.15), (2.50, 0.12)):
            p.append(box((0.13, 2.12, h), (x, 0, z), mat_name=PAINT, bevel=0.008, segs=1))
    roof = _wave(5.72, 0.42, 0.02)
    ring = [(u, 2.505 + o) for u, o in roof] + [(2.86, 2.46), (-2.86, 2.46)]
    p.append(loft([[(x, y, z) for x, z in ring] for y in (-1.07, 0.0, 1.07)], "Sostre", PAINT))
    # Portes amb plafons, junta de goma i quatre barres de tanca.
    p.append(box((0.04, 2.12, 2.28), (-hx + 0.03, 0, 1.31), mat_name=DARK, bevel=0.0))
    for s in (-1, 1):
        y = s * 0.515
        p.append(box((0.05, 0.99, 2.22), (-hx - 0.005, y, 1.31), mat_name=PAINT, bevel=0.008, segs=1))
        for z in (0.56, 1.06, 1.56, 2.06):
            p.append(box((0.03, 0.86, 0.30), (-hx - 0.028, y, z), mat_name=PAINT, bevel=0.012, segs=1))
        for dy in (-0.26, 0.26):
            p.append(cylinder(0.018, 2.30, (-hx - 0.075, y + dy, 1.31), mat_name=IRON, segments=8))
            for z in (0.24, 0.86, 1.80, 2.38):
                p.append(box((0.06, 0.09, 0.06), (-hx - 0.055, y + dy, z), mat_name=RUST, bevel=0.004, segs=1))
            p.append(bar3((-hx - 0.10, y + dy, 1.16), (-hx - 0.10, y + dy + 0.30 * (1 if dy < 0 else -1), 1.13), 0.022, 0.03, IRON, 0.003))
        for z in (0.40, 1.0, 1.62, 2.22):
            p.append(cylinder(0.026, 0.13, (-hx - 0.03, s * 1.04, z), mat_name=RUST, segments=8))
    p.append(box((0.012, 0.42, 0.26), (-hx - 0.048, 0.52, 1.80), mat_name=PLATE, bevel=0.0))
    return finish(p, "RB_ContainerBox")


ASSETS = {"RB_DumpsterSteel": dumpster, "RB_DrumSteel": drum, "RB_CrateSlats": crate, "RB_ContainerBox": container}
