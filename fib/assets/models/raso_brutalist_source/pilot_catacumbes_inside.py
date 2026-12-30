"""Catacumbes d'El Raso: galeria, dues cambres, sala dels màrtirs i escala.

La planta és la de `fib/scripts/catacumbes_shell.gd` i les col·lisions també
són allà. Aquí hi ha el que es veu: voltes de maó escalfides, arcs i pilastres
de carreus i murs de calç amb els nínxols excavats a dins. Cada sala és una
malla, perquè el motor amagui les que no es veuen.

Les cares són les de `pilot_facade`: `o` creix cap a fora i les cotes són les
del món (y de Blender = −z de Godot).
"""
from math import cos, pi, sin
import random

import bmesh
from mathutils import Vector, noise

import mansion_builder_lib as L
from pilot_car import new_object
from pilot_church_inside import arch_wall, hole, mould
from pilot_facade import building, fbox, finish

WALL, STONE, VAULT = "MAT_CryptWall", "MAT_CryptAshlar", "MAT_CryptVault"
DARK, BRONZE, SLAB = "MAT_CryptPlinth", "MAT_CryptPlaque", "MAT_CryptSlab"
IMPOST = [(-0.03, -0.10), (0.03, -0.10), (0.05, -0.06), (0.10, -0.01), (0.10, 0.05), (0.07, 0.07), (-0.03, 0.07)]
NICHE_W, SPRING = 0.94, 3.08
OPEN, NAVE = (4.0, 8.0), (-7.75, 20.0)
rng = random.Random(41)


def niches(us, ys):
    """Forats dels nínxols: el centre `y` és l'origen del model `CT_Loculus*`."""
    return [hole(u, NICHE_W, y - 0.35, y + 0.14, 0.20) for u in us for y in ys]


def point(axis, a, t, z):
    return (a, -t, z) if axis == "z" else (t, -a, z)


def vault(p, axis, c, half, spring, rise, t0, t1, mat=VAULT, steps=22):
    """Volta rebaixada tancada, amb les ondulacions d'una obra feta a mà."""
    n = max(2, int((t1 - t0) / 0.7))
    bm = bmesh.new()
    grid = []
    for grow in (0.0, 0.14):
        rows = []
        for j in range(n + 1):
            t = t0 + (t1 - t0) * j / n
            row = []
            for i in range(steps + 1):
                a = pi * i / steps
                q = Vector(point(axis, c - (half + grow) * cos(a), t, spring + (rise + grow) * sin(a)))
                if not grow and 0 < i < steps:
                    q.z += 0.045 * noise.noise(q * 0.8)
                row.append(bm.verts.new(q))
            rows.append(row)
        grid.append(rows)
    low, high = grid
    for j in range(n):
        for i in range(steps):
            for g in grid:
                bm.faces.new((g[j][i], g[j][i + 1], g[j + 1][i + 1], g[j + 1][i]))
    for j in (0, n):
        for i in range(steps):
            bm.faces.new((low[j][i], low[j][i + 1], high[j][i + 1], high[j][i]))
    for i in (0, steps):
        for j in range(n):
            bm.faces.new((low[j][i], low[j + 1][i], high[j + 1][i], high[j][i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    obj = new_object(bm, "Volta", mat)
    L._shade(obj, 60.0)
    p.append(obj)


def wedge(p, axis, corners, t0, t1, mat, chamfer=0.014):
    """Dovella: quatre punts (a, z) estirats de t0 a t1, amb els cantells matats."""
    ca, cz = sum(a for a, _ in corners) / 4, sum(z for _, z in corners) / 4

    def ring(t, k):
        out = []
        for a, z in corners:
            d = Vector((ca - a, cz - z))
            d = d * (k / max(d.length, 1e-6))
            out.append((a + d.x, t, z + d.y))
        return out
    bm = bmesh.new()
    rows = [[bm.verts.new(point(axis, *q)) for q in ring(t, k)]
            for t, k in ((t0, chamfer), (t0 + chamfer * 0.7, 0), (t1 - chamfer * 0.7, 0), (t1, chamfer))]
    for a, b in zip(rows, rows[1:]):
        for i in range(4):
            bm.faces.new((a[i], a[(i + 1) % 4], b[(i + 1) % 4], b[i]))
    bm.faces.new(rows[0][::-1])
    bm.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    obj = new_object(bm, "Dovella", mat)
    L._shade(obj, 25.0)
    p.append(obj)


def stones(p, axis, c, half, spring, rise, t, width, inward, outward, n, mat=STONE):
    """Arc de dovelles que segueix l'el·lipse, `inward` cap a la sala."""
    for k in range(n):
        jit = rng.uniform(-0.010, 0.010)
        gap = 0.004 / max(half, rise)
        a0, a1 = pi * k / n + gap, pi * (k + 1) / n - gap

        def at(a, d):
            nx, nz = cos(a) / half, sin(a) / rise
            s = (nx * nx + nz * nz) ** 0.5
            return c - half * cos(a) - nx / s * d, spring + rise * sin(a) + nz / s * d
        quad = [at(a0, -inward + jit), at(a1, -inward + jit), at(a1, outward), at(a0, outward)]
        w = width / 2 + rng.uniform(-0.008, 0.008)
        wedge(p, axis, quad, t - w, t + w, mat)


def pier(p, face, u, o, top, w=0.50, proj=0.15, block=0.42):
    """Pilastra de carreus amb base i imposta; `o` és la cara del mur."""
    fbox_ = lambda z, h, ww, pr, m: p.append(fbox(face, u, o - pr / 2 + 0.03, z + h / 2, ww, pr + 0.06, h - 0.006, m, 0.014))
    fbox_(-0.02, 0.27, w + 0.10, proj + 0.05, DARK)
    n = max(1, round((top - 0.36) / block))
    h = (top - 0.36) / n
    for i in range(n):
        fbox_(0.25 + i * h, h, w + rng.uniform(-0.012, 0.012), proj + rng.uniform(-0.010, 0.010), STONE)
    fbox_(top - 0.11, 0.11, w + 0.09, proj + 0.05, STONE)


def spans(a, b, cuts):
    out, at = [], a
    for c0, c1 in sorted(cuts):
        if c0 > at + 0.05:
            out.append((at, c0))
        at = max(at, c1)
    if b > at + 0.05:
        out.append((at, b))
    return out


def plinth(p, face, u0, u1, o, cuts, spring=SPRING):
    """Sòcol de dues filades de carreus i motllura a l'arrencada de la volta."""
    for a, b in spans(u0, u1, cuts):
        for row, (z, h, pr) in enumerate(((-0.02, 0.36, 0.055), (0.34, 0.30, 0.035))):
            n = max(1, round((b - a) / (0.78 + 0.14 * row)))
            step = (b - a) / n
            for i in range(n):
                p.append(fbox(face, a + step * (i + 0.5), o - pr / 2 + 0.03 + rng.uniform(-0.006, 0.006), z + h / 2, step - 0.006, pr + 0.06, h - 0.006, DARK if row == 0 else STONE, 0.012))
        p.append(mould(face, a, b, o, spring, IMPOST, STONE))


def portal(p, axis, c, half, spring, rise, t0, t1, n, face_u=None):
    """Arc de pas entre dues sales: brancals i dovelles que travessen el mur."""
    t, w = (t0 + t1) / 2, abs(t1 - t0) + 0.09
    stones(p, axis, c, half, spring, rise, t, w, 0.014, 0.34, n)
    rows = max(1, round((spring - 0.02) / 0.42))
    h = (spring - 0.02) / rows
    for s in (-1, 1):
        for i in range(rows):
            deep = 0.44 if i % 2 else 0.32
            a = c + s * (half - 0.014 + deep / 2)
            size = (deep, w, h - 0.006) if axis == "z" else (w, deep, h - 0.006)
            x, y, _ = point(axis, a, t, 0)
            p.append(L.box(size, (x, y, i * h + h / 2), mat_name=STONE if i else DARK, bevel=0.014, segs=1))


def ledger(p, x, z, w, d, seed=0, turn=False):
    """Làpida de terra gastada, amb una creu i dues ratlles picades."""
    p.append(L.box((w, d, 0.05), (x, -z, -0.011), mat_name=SLAB, bevel=0.006, segs=1))
    k = 1 if seed % 2 else -1
    for size, off in (((0.045, 0.42, 0.006), (0, 0.32)), ((0.24, 0.045, 0.0072), (0, 0.42)), ((w * 0.62, 0.022, 0.006), (0, -0.10)), ((w * 0.5, 0.022, 0.006), (0, -0.22)), ((w * 0.56, 0.022, 0.006), (0, -0.34))):
        sx, sy, dx, dy = size[0], size[1], off[0], off[1] * k * d / 1.7
        p.append(L.box((sx, sy, size[2]), (x + dx, -z + dy, 0.0142 + size[2] / 2 - 0.004), mat_name=DARK, bevel=0.0, segs=1))


# --- Galeria ------------------------------------------------------------------
RIBS = (-7.45, -4.25, -0.75, 2.75, 9.25, 13.5, 16.5, 19.68)


def gallery():
    p = building()
    z0, z1 = NAVE
    for face, s in (("w", -1), ("e", 1)):
        rows = niches([-z for z in (-6.0, -2.5, 1.0, 12.0, 15.0, 18.0)], (1.15, 2.55))
        rows.append(hole(-6.0, 4.0, 0.0, 1.92, 1.08))
        p.append(arch_wall(face, -z1, -z0, -0.02, SPRING + 0.14, 3.0, 3.462, WALL, rows, 10))
        plinth(p, face, -z1, -z0, 3.0, [(-8.42, -3.58)] + [(-z - 0.25, -z + 0.25) for z in RIBS])
        for z in RIBS:
            pier(p, face, -z, 3.0, SPRING + 0.06)
        portal(p, "x", 6.0, 2.0, 1.92, 1.08, s * 3.0, s * 3.5, 15)
    vault(p, "z", 0.0, 3.0, SPRING, 1.52, z0 - 0.02, z1 + 0.3)
    for z in RIBS:
        stones(p, "z", 0.0, 3.0, SPRING + 0.05, 1.47, z, 0.44, 0.13, 0.05, 19)
    for x, z, s in ((-1.0, -5.0, 0), (0.95, -2.2, 1), (-0.9, 2.0, 1), (0.6, 9.9, 0), (-0.8, 14.8, 1), (1.0, 17.2, 0)):
        ledger(p, x, z, 0.82, 1.75, s)
    return finish(p, "CT_Gallery")


# --- Cripta i osari -------------------------------------------------------------
def chamber(name, side, north, south, outer, ribs):
    """`north`, `south` i `outer`: [(posició, alçades)] dels nínxols."""
    p = building()
    x_in, x_out = 3.5, 13.0
    lo, hi = (x_in, x_out) if side > 0 else (-x_out, -x_in)

    def holes(items, sign=1):
        return [h for u, ys in items for h in niches([u * sign], ys)]
    cuts = [(x - 0.25, x + 0.25) for x in ribs]
    top = SPRING + 0.14
    p.append(arch_wall("n", lo, hi, -0.02, top, -2.0, -1.55, WALL, holes(north), 10))
    p.append(arch_wall("s", lo, hi, -0.02, top, 12.0, 12.45, WALL, holes(south), 10))
    plinth(p, "n", lo, hi, -2.0, cuts)
    plinth(p, "s", lo, hi, 12.0, cuts)
    far, near = ("e", "w") if side > 0 else ("w", "e")
    p.append(arch_wall(far, -12.02, -1.98, -0.02, 4.75, 13.0, 13.45, WALL, holes(outer, -1), 10))
    plinth(p, far, -12.0, -2.0, 13.0, [])
    p.append(arch_wall(near, -12.02, -1.98, -0.02, 4.75, -3.5, -3.466, WALL, [hole(-6.0, 4.0, 0.0, 1.92, 1.08)]))
    plinth(p, near, -12.0, -2.0, -3.5, [(-8.42, -3.58)])
    vault(p, "x", 7.0, 5.0, SPRING, 1.55, lo - 0.02, hi + 0.02, steps=26)
    for x in ribs:
        stones(p, "x", 7.0, 5.0, SPRING + 0.05, 1.50, x, 0.44, 0.13, 0.05, 27)
        for face, o in (("n", -2.0), ("s", 12.0)):
            pier(p, face, x, o, SPRING + 0.06)
    return p


def crypt():
    both = (1.1, 2.5)
    p = chamber("CT_CryptRoom", -1, [(x, both) for x in (-11.5, -9.0, -5.5, -4.02)], [(x, both) for x in (-11.5, -4.5)],
                [(z, both) for z in (4.0, 7.0, 10.0)], (-10.25, -7.03))
    # Fornícula de l'altar: grada baixa i arc cec darrere del crucifix
    stones(p, "z", -8.72, 0.86, 2.35, 0.62, 12.0, 0.10, 0.0, 0.22, 11)
    for s in (-1, 1):
        for i in range(5):
            p.append(fbox("s", -8.72 + s * 0.97, 11.99, 0.68 + i * 0.334 + 0.167, 0.22, 0.08, 0.328, STONE, 0.012))
    ledger(p, -5.4, 7.6, 0.85, 1.8, 1)
    ledger(p, -11.9, 4.4, 0.8, 1.6, 0)
    return finish(p, "CT_CryptRoom")


def ossuary():
    both = (1.1, 2.5)
    p = chamber("CT_OssuaryRoom", 1, [(x, both) for x in (4.8, 7.2, 10.4)], [(x, (1.9,)) for x in (5.2, 8.2, 11.2)],
                [(4.0, both), (7.0, (1.9,)), (10.0, both)], (6.3, 9.3))
    return finish(p, "CT_OssuaryRoom")


# --- Cambra dels màrtirs ----------------------------------------------------------
def martyrs():
    p = building()
    ribs, spring = (-16.5, -13.5, -10.5), 3.28
    both = (1.1, 2.5)
    for face, s in (("w", -1), ("e", 1)):
        p.append(arch_wall(face, 8.24, 20.02, -0.02, spring + 0.14, 8.0, 8.45, WALL, niches((18.0, 15.0, 12.0), both), 10))
        plinth(p, face, 8.25, 20.0, 8.0, [(-z - 0.27, -z + 0.27) for z in ribs], spring)
        for z in ribs:
            pier(p, face, -z, 8.0, spring + 0.06, 0.54, 0.17)
    p.append(arch_wall("n", -8.02, 8.02, -0.02, 5.75, 20.0, 20.45, WALL, niches((-6.0, -3.0, 3.0, 6.0), both), 10))
    plinth(p, "n", -8.0, 8.0, 20.0, [], spring - 0.18)
    p.append(arch_wall("s", -8.02, 8.02, -0.02, 5.75, -8.25, -7.77, WALL, [hole(0.0, 5.6, 0.0, 1.86, 1.42)]))
    plinth(p, "s", -8.0, 8.0, -8.25, [(-3.24, 3.24)], spring)
    portal(p, "z", 0.0, 2.8, 1.86, 1.42, -8.25, -7.75, 19)
    vault(p, "z", 0.0, 8.0, spring, 2.20, -20.02, -8.23, steps=34)
    for z in ribs:
        stones(p, "z", 0.0, 8.0, spring + 0.05, 2.15, z, 0.50, 0.15, 0.05, 41)
    # Tarima de l'altar amb el graó de pedra gastada
    for i, (w, d, h) in enumerate(((4.40, 2.80, 0.15), (4.02, 2.42, 0.30))):
        n = 5
        for k in range(n):
            for s in (-1, 1):
                sx, sy = w / n, d / 2
                p.append(L.box((sx - 0.005, sy - 0.005, h + 0.05), (-w / 2 + sx * (k + 0.5), 17.0 + s * sy / 2, h / 2 - 0.025), mat_name=STONE, bevel=0.016, segs=2))
    ledger(p, -2.2, -11.0, 0.9, 1.9, 1)
    ledger(p, 2.4, -11.4, 0.9, 1.9, 0)
    ledger(p, 0.1, -12.4, 0.95, 2.0, 1)
    return finish(p, "CT_MartyrsRoom")


# --- Escala ------------------------------------------------------------------------
def stairs():
    p = building()
    z0, z1, spring = 20.0, 28.05, 2.86
    ribs = (24.0, 27.35)
    for face in "we":
        p.append(arch_wall(face, -z1, -z0, -0.02, spring + 0.14, 3.0, 3.45, WALL))
        plinth(p, face, -z1, -z0, 3.0, [(-z - 0.25, -z + 0.25) for z in ribs], spring)
        for z in ribs:
            pier(p, face, -z, 3.0, spring + 0.06)
    # Mur de la porta i l'esglaó que hi ha entre les dues voltes
    p.append(arch_wall("s", -3.02, 3.02, -0.02, 4.42, 28.05, 28.5, WALL, [hole(0.0, 2.2, 0.62, 3.44)]))
    vault(p, "z", 0.0, 3.0, spring, 1.36, z0 + 0.02, z1 + 0.02)
    for z in ribs:
        stones(p, "z", 0.0, 3.0, spring + 0.05, 1.31, z, 0.44, 0.13, 0.05, 19)
    # Graons de pedra amb el davanter gastat pel mig
    land = 27.30
    for i in range(3):
        top, back = 0.16 * (i + 1), land - 0.62 * (2 - i)
        for k in range(3):
            w = 2.8 / 3
            x = -1.4 + w * (k + 0.5)
            p.append(L.box((w - 0.004, 0.66, 0.165), (x, -(back - 0.62 + 0.315), top - 0.0825), mat_name=STONE, bevel=0.018, segs=2))
        p.append(L.box((2.78, 0.62, top + 0.02), (0, -(back - 0.29), top / 2 - 0.05), mat_name=DARK, bevel=0.0, segs=1))
    for k in range(3):
        w = 2.8 / 3
        p.append(L.box((w - 0.004, 0.80, 0.17), (-1.4 + w * (k + 0.5), -(land + 0.375), 0.64 - 0.085), mat_name=STONE, bevel=0.016, segs=2))
    p.append(L.box((2.78, 0.72, 0.60), (0, -(land + 0.375), 0.24), mat_name=DARK, bevel=0.0, segs=1))
    # Murets
    a, b = land - 1.86, z1
    for s in (-1, 1):
        n = 4
        for i in range(n):
            d = (b - a) / n
            p.append(L.box((0.19, d - 0.005, 0.60), (s * 1.5, -(a + d * (i + 0.5)), 0.28), mat_name=DARK, bevel=0.012, segs=1))
        p.append(L.box((0.26, b - a + 0.03, 0.11), (s * 1.5, -(a + b) / 2 + 0.015, 0.63), mat_name=STONE, bevel=0.022, segs=2))
    # Portada: brancals de carreus, llinda de tres peces i cornisa
    for s in (-1, 1):
        for i in range(7):
            w = 0.34 if i % 2 else 0.27
            p.append(fbox("s", s * (1.105 + w / 2), 27.89, 0.64 + 0.4 * (i + 0.5), w, 0.36, 0.394, STONE, 0.014))
    for k, (x, w) in enumerate(((-0.95, 0.98), (0, 0.90), (0.95, 0.98))):
        p.append(fbox("s", x, 27.88 - (0.02 if k == 1 else 0), 3.445 + 0.15, w - 0.005, 0.38, 0.30, STONE, 0.014))
    p.append(mould("s", -1.52, 1.52, 27.72, 3.80, IMPOST, STONE))
    p.append(fbox("s", 0, 27.88, 3.80, 3.02, 0.34, 0.12, STONE, 0.01))
    # Placa de bronze amb creu
    p.append(fbox("s", 0, 28.035, 3.985, 0.62, 0.05, 0.19, BRONZE, 0.008))
    p.append(fbox("s", -0.21, 28.005, 3.985, 0.024, 0.02, 0.13, BRONZE, 0.003))
    p.append(fbox("s", -0.21, 28.0043, 4.01, 0.08, 0.02, 0.024, BRONZE, 0.003))
    for i in range(3):
        p.append(fbox("s", 0.09, 28.006, 4.03 - i * 0.045, 0.36 - 0.06 * i, 0.014, 0.014, BRONZE, 0.0))
    # Bancs de pedra adossats
    for s in (-1, 1):
        p.append(L.box((0.62, 1.8, 0.10), (s * 2.55, -22.4, 0.42), mat_name=STONE, bevel=0.022, segs=2))
        for z in (21.72, 23.08):
            p.append(L.box((0.50, 0.30, 0.40), (s * 2.57, -z, 0.18), mat_name=DARK, bevel=0.018, segs=1))
    return finish(p, "CT_StairRoom")


ASSETS = {"CT_Gallery": gallery, "CT_CryptRoom": crypt, "CT_OssuaryRoom": ossuary, "CT_MartyrsRoom": martyrs, "CT_StairRoom": stairs}
