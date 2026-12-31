"""Runa: munts, forjats, bigues, columnes i parets enderrocades."""
import random
from math import cos, pi, sin, tau

import bmesh
from mathutils import Vector

import mansion_builder_lib as L
from furn_lib import add, bar, box, cyl, group, pipe, ring, turn
from pilot_car import loft, new_object
from res_runa_lib import (BRICK, CONC, DARK, DUST, GYPSUM, MIX, PINE, PLASTER, RUST, blob, brick, brick_wall, chunk, dome, ground, jag, n3, plank,
                          plate, rebar, rebars, shaft, skin, strew, terrain, timber)

FAMILY = "runa"
ZONE = ["ruïna", "carrer", "interior", "enderroc"]


def _slab(w, d, t, loc, rot, seed, mat=CONC, broken=(True, True, True, True), top=None, bars=0, amp=0.05):
    """Tros de llosa amb els costats trencats, acabat a sobre i ferros a la fractura."""
    pts = [(-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2)]
    with group(loc, rot):
        plate(jag(pts, broken, 0.10, amp, seed), t, mat, seed, 0.03, 0.012)
        if top:
            k = 0.80
            with group((0, 0, t - 0.004)):
                plate(jag([(x * k + 0.03, y * k) for x, y in pts], None, 0.09, amp * 1.3, seed + 3), 0.022, top, seed + 3, 0.006, 0.012)
        if bars:
            rebars((-w / 2 + 0.06, d / 2 - 0.05, t * 0.45), (w / 2 - 0.06, d / 2 - 0.05, t * 0.45), bars, (0, 0.34, 0.02), 0.007, seed)


def pile_small():
    fn = dome(0.52, 0.42, 0.20, 3)
    terrain(fn, -0.62, 0.62, -0.52, 0.52, 20, 16, DUST)
    strew(fn, 0.50, 0.40, 52, 3, kmax=0.24)
    chunk((0.30, 0.22, 0.15), (-0.06, 0.02, 0.20), CONC, 9, (0.4, 0.2, 0.5), 5, fine=1)
    strew(lambda x, y: 0.0, 0.72, 0.60, 16, 4, kmin=0.02, kmax=0.06)
    ground()


def pile_medium():
    fn = dome(1.05, 0.80, 0.52, 5, 0.32)
    terrain(fn, -1.25, 1.25, -1.0, 1.0, 28, 22, DUST)
    _slab(0.95, 0.62, 0.13, (0.18, -0.10, 0.36), (0.42, -0.24, 0.5), 2, CONC, bars=4)
    chunk((0.46, 0.34, 0.24), (-0.42, 0.06, 0.42), DARK, 4, (0.3, 0.5, 0.2), 5, fine=1)
    chunk((0.40, 0.30, 0.22), (-0.12, -0.52, 0.26), CONC, 5, (0.5, -0.2, 1.1), 5, fine=1)
    strew(fn, 1.0, 0.76, 78, 5, kmax=0.30)
    timber((-0.95, -0.42, 0.06), (0.10, 0.50, 0.78), 0.09, 0.07, PINE, 3)
    strew(lambda x, y: 0.0, 1.35, 1.05, 22, 6, kmin=0.02, kmax=0.07)
    ground()


def pile_large():
    fn = dome(1.85, 1.40, 1.05, 8, 0.36)
    terrain(fn, -2.2, 2.2, -1.7, 1.7, 34, 28, DUST)
    _slab(1.55, 1.05, 0.17, (0.55, -0.42, 0.66), (0.52, -0.30, 0.35), 12, CONC, top="MAT_FnTerrazzo", bars=6, amp=0.07)
    _slab(1.10, 0.85, 0.16, (-0.75, 0.10, 0.84), (-0.30, 0.42, 1.2), 14, DARK, bars=4, amp=0.06)
    for i, (x, y, z, k) in enumerate(((-1.05, -0.62, 0.42, 0.58), (0.15, 0.62, 0.86, 0.55), (1.25, 0.35, 0.40, 0.48), (-0.20, -0.95, 0.38, 0.44))):
        chunk((k, k * 0.75, k * 0.6), (x, y, z), (CONC, PLASTER, DARK, CONC)[i], 20 + i, None, 5, fine=1)
    strew(fn, 1.78, 1.34, 120, 9, kmax=0.36, kmin=0.045, fine_over=0.32)
    timber((-1.55, -0.95, 0.10), (0.55, 0.55, 1.75), 0.14, 0.11, PINE, 5)
    timber((0.2, -1.35, 0.12), (1.55, 0.35, 0.92), 0.11, 0.08, "MAT_RvWoodGrey", 6)
    rebar([(-0.6, 0.3, 0.9), (-0.7, 0.35, 1.25), (-0.4, 0.5, 1.45), (-0.1, 0.45, 1.30)], 0.009)
    rebar([(0.9, 0.3, 0.6), (1.2, 0.5, 1.05), (1.55, 0.45, 0.95), (1.7, 0.4, 0.62)], 0.009)
    strew(lambda x, y: 0.0, 2.2, 1.7, 26, 7, kmin=0.03, kmax=0.09)
    ground()


def pile_corner():
    """Cantonada al fons a l'esquerra: les parets són x = -0.8 i y = 0.8."""
    s = 0.8

    def fn(x, y):
        a, b = x + s, s - y
        q = (a * a + b * b) ** 0.5 / (1.50 + 0.30 * n3(a * 1.6, b * 1.6, 4))
        return 1.05 * max(0, 1 - q) ** 1.25 + 0.05 * n3(x * 6, y * 6, 2) * min(1, max(0, 1 - q) * 4) - 0.25 * max(0, q - 1)
    terrain(fn, -s + 0.004, s + 0.1, -s - 0.1, s - 0.004, 24, 24, DUST)
    ok = lambda x, y: x > -s + 0.03 and y < s - 0.03 and fn(x, y) > 0.01
    strew(fn, 1.6, 1.6, 95, 14, kmax=0.30, cx=-s + 0.1, cy=s - 0.1, region=ok)
    chunk((0.42, 0.34, 0.26), (-0.42, 0.40, 0.62), CONC, 3, (0.5, 0.3, 0.3), 5, fine=1)
    timber((-0.68, -0.40, 0.10), (-0.28, 0.66, 1.30), 0.10, 0.07, PINE, 9)
    plank((0.45, 0.30, 0.10), (-0.62, 0.62, 1.02), 0.12, 0.025, "MAT_RvWoodGrey", 4)
    ground(walls=[((-s, 0, 0), (-1, 0, 0)), ((0, s, 0), (0, 1, 0))])


def pile_wall():
    """Munt recolzat: el darrere és pla, a y = 0."""
    def fn(x, y):
        q = ((x / 1.25) ** 2 + (y / 0.95) ** 2) ** 0.5 * (1 + 0.28 * n3(x * 1.5, y * 1.5, 7))
        return 0.88 * max(0, 1 - q) ** 1.15 + 0.05 * n3(x * 6, y * 6, 3) * min(1, max(0, 1 - q) * 4) - 0.25 * max(0, q - 1)
    terrain(fn, -1.45, 1.45, -1.15, -0.004, 30, 18, DUST)
    ok = lambda x, y: y < -0.03 and fn(x, y) > 0.0
    strew(fn, 1.25, 0.95, 88, 21, kmax=0.30, region=ok)
    _slab(0.80, 0.90, 0.12, (0.42, -0.36, 0.34), (0.95, 0.10, 0.15), 31, PLASTER, amp=0.06)
    chunk((0.40, 0.30, 0.25), (-0.35, -0.32, 0.55), CONC, 13, (0.2, 0.5, 0.6), 5, fine=1)
    timber((-0.95, -0.62, 0.05), (-0.42, -0.10, 1.32), 0.09, 0.07, PINE, 11)
    ground(walls=[((0, 0, 0), (0, 1, 0))])


def ramp():
    """Rampa per pujar caminant: comença a y = -1.8 i arriba a 1,1 m d'alçada al fons."""
    def fn(x, y):
        t = (y + 1.75) / 3.0
        side = max(0.0, 1 - max(0.0, abs(x) + 0.12 * n3(y * 2, 3 if x > 0 else 8) - 0.72) / 0.55)
        end = max(0.0, min(1.0, (1.80 - y) / 0.42))
        k = side ** 1.2 * min(1.0, end)
        return 1.10 * max(0.0, min(1.0, t)) * k + 0.035 * n3(x * 5, y * 5, 1) * min(1, max(0, t) * 4) * k - 0.25 * max(0, -t) - (0.03 if k <= 0 else 0)
    terrain(fn, -1.45, 1.45, -1.80, 1.85, 28, 36, DUST)
    slope = 0.35
    _slab(0.95, 0.80, 0.09, (-0.10, -0.75, 0.28), (slope, 0.03, 0.2), 41, CONC, amp=0.06)
    _slab(0.85, 0.70, 0.09, (0.18, 0.15, 0.60), (slope, -0.05, -0.3), 43, DARK, amp=0.06)
    _slab(0.90, 0.62, 0.09, (-0.12, 0.98, 0.93), (slope * 0.7, 0.04, 0.1), 45, CONC, amp=0.05)
    strew(fn, 1.25, 1.75, 90, 33, kmax=0.17, kmin=0.03, flat=0.5, region=lambda x, y: fn(x, y) > 0.02)
    strew(fn, 1.35, 1.80, 34, 35, kmax=0.34, kmin=0.12, region=lambda x, y: abs(x) > 0.80 and fn(x, y) > 0.0, power=1.0)
    strew(fn, 1.2, 0.35, 34, 36, kmax=0.26, kmin=0.05, cy=1.55, region=lambda x, y: y > 1.42 and fn(x, y) > 0.0)
    rebar([(0.9, 1.0, 0.5), (1.05, 1.2, 0.85), (1.2, 1.15, 0.80)], 0.009)
    ground()


def slab_fallen():
    """Forjat caigut: llosa inclinada amb biguetes, mosaic i armadura al cantell alt."""
    fn = dome(1.12, 0.66, 0.78, 4, 0.25, cy=0.62)
    terrain(fn, -1.3, 1.3, -0.15, 1.25, 26, 16, DUST)
    with group((0, -1.05, 0.02), (0.46, 0.03, 0.04)):
        pts = [(-1.15, 0), (1.10, 0.05), (1.18, 1.95), (0.55, 2.30), (-0.20, 2.02), (-1.05, 2.25)]
        plate(jag(pts, None, 0.12, 0.06, 7), 0.13, CONC, 7, 0.04, 0.02)
        with group((0, 0, 0.127)):
            plate(jag([(-1.02, 0.10), (0.98, 0.14), (0.92, 1.25), (0.10, 1.60), (-0.85, 1.20)], None, 0.10, 0.07, 8), 0.028, "MAT_FnTerrazzo", 8, 0.008, 0.02)
        for i, x in enumerate((-0.85, -0.28, 0.30, 0.86)):
            top = (2.35, 2.10, 2.42, 1.90)[i]
            timber((x, 0.06, -0.055), (x, top, -0.055), 0.12, 0.13, DARK, 60 + i, 0.05)
            rebars((x - 0.04, top, -0.09), (x + 0.04, top, -0.02), 2, (0, 0.36, -0.03), 0.008, 70 + i)
        rebars((-1.0, 2.05, 0.07), (1.1, 2.0, 0.07), 9, (0, 0.42, 0.05), 0.006, 80, 0.14)
    strew(fn, 1.0, 0.55, 46, 17, kmax=0.28, cy=0.55)
    strew(lambda x, y: 0.0, 1.45, 1.35, 30, 18, kmin=0.03, kmax=0.10, region=lambda x, y: y < -1.0 or abs(x) > 1.12)
    ground()


def beams_crossed():
    """Bigues caigudes l'una sobre l'altra, amb un pilaret de formigó armat."""
    timber((-1.55, -0.55, 0.11), (1.45, 0.30, 0.13), 0.20, 0.20, PINE, 1, 0.16)
    timber((-0.75, 0.95, 0.09), (0.62, -1.10, 0.62), 0.17, 0.19, "MAT_RvWoodGrey", 2, 0.16)
    timber((1.25, -0.85, 0.08), (-0.55, 0.62, 0.86), 0.16, 0.16, "MAT_FnBark", 3, 0.18)
    a, b = Vector((-1.35, 0.55, 0.12)), Vector((0.95, 0.72, 0.42))
    timber(a, b, 0.22, 0.24, CONC, 4, 0.07)
    rebars(b + Vector((0, -0.07, -0.06)), b + Vector((0, 0.07, 0.08)), 4, (0.42, 0.04, 0.06), 0.008, 5)
    fn = dome(0.9, 0.55, 0.13, 9, 0.35, cx=0.1, cy=0.2)
    terrain(fn, -1.0, 1.25, -0.5, 0.9, 20, 14, DUST)
    strew(fn, 1.1, 0.8, 44, 19, kmax=0.22, cx=0.1, cy=0.2)
    # Cartel·la de ferro encara clavada a la primera biga
    for y in (-0.22, 0.02):
        box((0.10, 0.006, 0.16), (0.02 + y * 1.4, -0.115 + y * 0.28 + (0.018 if y > 0 else 0), 0.13), RUST, 0.001, (0, 0, 0.276))
    ground()


def steel_beam():
    """Perfil en I vinclat i retorçat, amb la platina arrencada i un tros de formigó al cap."""
    w, h, t = 0.075, 0.11, 0.008
    prof = [(-w, -h), (w, -h), (w, -h + 2 * t), (t, -h + 2 * t + 0.01), (t, h - 2 * t - 0.01), (w, h - 2 * t), (w, h), (-w, h), (-w, h - 2 * t), (-t, h - 2 * t - 0.01), (-t, -h + 2 * t + 0.01), (-w, -h + 2 * t)]
    rows = []
    n = 30
    for i in range(n + 1):
        s = i / n
        x = -1.45 + 2.75 * s
        z = 0.12 + 0.95 * max(0, s - 0.42) ** 1.35 * 1.6
        y = 0.22 * sin(s * 3.0) - 0.15
        slope = 0.0 if s < 0.42 else 0.95 * 1.6 * 1.35 * (s - 0.42) ** 0.35 / 2.75
        roll = 0.15 + 0.75 * s ** 2
        pinch = 1 - 0.35 * max(0, 1 - abs(s - 0.44) / 0.10)
        ring_ = []
        for k, (a, b) in enumerate(prof):
            b = b * pinch
            a += 0.02 * sin(s * 14 + b * 9) * (1 if abs(b) > 0.08 else 0) * (1 if a > 0 else 0.4)
            aa, bb = a * cos(roll) - b * sin(roll), a * sin(roll) + b * cos(roll)
            jag_ = 0.05 * n3(k * 1.3, 2.0) if i == n else 0
            ring_.append((x - bb * slope * 0.8 + jag_, y + aa, z + bb))
        rows.append(ring_)
    o = loft(rows, "PerfilI", RUST)
    L._shade(o, 35.0)
    add(o)
    with group((-1.42, -0.15, 0.12), (0.15, 0, 0.08)):
        box((0.014, 0.24, 0.30), (0, 0, 0.005), "MAT_FnSootSteel", 0.002)
        for y in (-0.09, 0.09):
            for z in (-0.10, 0.11):
                cyl(0.013, 0.05, (-0.018, y, z), RUST, (0, pi / 2, 0), 6)
        chunk((0.26, 0.40, 0.34), (-0.14, 0.03, 0.02), CONC, 6, (0.1, 0.1, 0.2), 5, fine=1)
    strew(lambda x, y: 0.0, 1.5, 0.45, 18, 23, kmax=0.13, cy=-0.1)
    ground()


def column():
    """Pilar déco trencat: soca amb basa, ferros a l'aire i el fust a terra en dos trossos."""
    X, Y = -0.62, 0.15
    with group((X, Y, 0)):
        for k, (w, z0, h) in enumerate(((0.66, 0.0, 0.12), (0.56, 0.119, 0.07), (0.48, 0.184, 0.06))):
            box((w, w, h), (0, 0, z0 + h / 2), CONC, 0.012)
        shaft(0.185, 0.235, 1.12, PLASTER, 3, 28, flutes=1, amp=0.20)
        ring(0.196, 0.016, (0, 0, 0.262), "MAT_FnGilt", a=28, b=6)
        for i in range(6):
            q = tau * i / 6 + 0.3
            x, y = cos(q) * 0.11, sin(q) * 0.11
            k = 0.22 + 0.22 * (0.5 + 0.5 * sin(i * 2.4))
            rebar([(x, y, 0.95), (x, y, 1.15), (x * 1.5 + 0.06, y * 1.5, 1.15 + k), (x * 2.2 + 0.20, y * 2.0, 1.15 + k * 0.8)], 0.009)
        ring(0.115, 0.005, (0.0, 0, 1.20), RUST, (0.12, 0.05, 0), 16, 5)
    with group((0.05, -0.42, 0.185), (0, pi / 2, -0.38)):
        shaft(0.185, 0.0, 0.92, PLASTER, 8, 28, top=True, bottom=True, flutes=1, amp=0.15)
    with group((1.05, 0.42, 0.17), (0.2, pi / 2 + 0.05, 1.0)):
        shaft(0.18, -0.25, 0.22, PLASTER, 11, 28, top=True, bottom=True, flutes=1, amp=0.18)
    rebars((0.86, -0.78, 0.12), (0.90, -0.74, 0.26), 3, (0.24, -0.10, 0.05), 0.008, 6)
    fn = dome(0.85, 0.42, 0.10, 6, 0.4, cx=0.25, cy=0.0)
    terrain(fn, -0.8, 1.3, -0.5, 0.5, 20, 12, DUST)
    strew(fn, 1.05, 0.65, 50, 27, (PLASTER, CONC, PLASTER, GYPSUM), 0.025, 0.20, cx=0.2, cy=0.0, region=lambda x, y: abs(x - X) > 0.34 or abs(y - Y) > 0.34)
    ground()


def lath_ceiling():
    """Sostre d'escaiola a terra: llates sobre cabirons, plaques mossegades i mig rosetó."""
    fn = dome(1.15, 0.85, 0.14, 12, 0.4)
    terrain(fn, -1.3, 1.3, -1.0, 1.0, 26, 20, GYPSUM)
    rng = random.Random(5)
    with group((0.02, 0.05, 0.20), (0.16, -0.10, 0.12)):
        for i, y in enumerate((-0.62, 0.0, 0.60)):
            timber((-1.25 + 0.2 * rng.random(), y, 0.03), (1.10 + 0.25 * rng.random(), y + rng.uniform(-0.05, 0.05), 0.03), 0.055, 0.075, PINE, 90 + i, 0.08)
        for i in range(17):
            x = -1.08 + i * 0.132 + rng.uniform(-0.02, 0.02)
            y0, y1 = -0.80 + rng.uniform(0, 0.35) * (i % 3 == 0), 0.80 - rng.uniform(0, 0.55) * (i % 4 == 1)
            plank((x, y0, -0.020 + rng.uniform(-0.003, 0.003)), (x + rng.uniform(-0.05, 0.05), y1, -0.022), 0.032, 0.010, "MAT_RvWoodGrey", 100 + i)
        for i, (x, y, rx, ry) in enumerate(((-0.72, -0.35, 0.42, 0.36), (0.10, 0.34, 0.45, 0.32), (0.80, -0.30, 0.30, 0.38))):
            with group((x, y, -0.062)):
                plate(jag(blob(rx, ry, i + 3, 10), None, 0.07, 0.03, i + 40), 0.030, PLASTER, i + 40, 0.012)
    for i, (x, y, rx, a, tx) in enumerate(((-0.55, -0.85, 0.36, 0.3, 0.20), (0.45, -0.72, 0.30, 1.4, -0.12), (1.12, 0.35, 0.28, 2.2, 0.25), (-1.10, 0.45, 0.30, 0.8, -0.2))):
        with group((x, y, 0.07), (tx, 0.10, a)):
            plate(jag(blob(rx, rx * 0.75, i + 13, 9), None, 0.07, 0.03, i + 50), 0.030, PLASTER, i + 50, 0.012)
    # Mig rosetó d'escaiola, cara amunt
    with group((0.28, -0.78, 0.115), (0.10, -0.12, 0.5)):
        for r0, r1, z in ((0.0, 0.10, 0.045), (0.09, 0.19, 0.030), (0.18, 0.27, 0.018)):
            pts = [(cos(pi * i / 14) * r1, sin(pi * i / 14) * r1) for i in range(15)] + [(cos(pi * (14 - i) / 14) * r0 * 0.9, sin(pi * (14 - i) / 14) * r0 * 0.9 - 0.012 * (i % 2)) for i in range(15)]
            o = loft([[(x, y, zz) for x, y in pts] for zz in (-0.012, z)], "Roseto", PLASTER)
            L._shade(o, 30.0)
            add(o)
        for i in range(7):
            q = pi * (i + 0.5) / 7
            with group((cos(q) * 0.225, sin(q) * 0.225, 0.018), (0, 0, q)):
                turn([(0, 0), (0.034, 0), (0.026, 0.012), (0, 0.018)], PLASTER, segs=8)
    strew(fn, 1.25, 0.95, 60, 29, (PLASTER, GYPSUM), 0.02, 0.13, 0.4, spread=1.05)
    ground()


def ceiling_tiles():
    """Cel ras de plaques vençut: perfils en T doblegats, plaques penjant i forats."""
    def low(x, y):
        k = max(0.0, 1 - (((x - 0.45) / 1.3) ** 2 + ((y + 0.25) / 1.1) ** 2) ** 0.5)
        return -0.14 - 0.46 * k ** 1.3

    def rail(a, b, gap=None):
        rows = []
        n = 10
        d = (Vector(b) - Vector(a)).normalized()
        s = Vector((-d.y, d.x, 0))
        for i in range(n + 1):
            q = Vector(a).lerp(Vector(b), i / n)
            q.z = low(q.x, q.y)
            rows.append([q + s * u + Vector((0, 0, w)) for u, w in ((-0.012, 0), (0.012, 0), (0.012, 0.002), (0.0015, 0.003), (0.0015, 0.032), (-0.0015, 0.032), (-0.0015, 0.003), (-0.012, 0.002))])
        add(loft(rows, "PerfilT", "MAT_RvPaintWhite"))
    xs, ys = (-1.2, -0.6, 0.0, 0.6, 1.2), (-0.9, -0.3, 0.3, 0.9)
    for x in xs:
        rail((x, -0.9, 0), (x, 0.9 if x != 0.6 else 0.42, 0))
    for y in ys:
        rail((-1.2, y, 0), (1.2 if y != -0.3 else 0.72, y, 0))
    T = "MAT_RvGypsum"
    rng = random.Random(3)
    state = {(0, 0): 1, (0, 1): 1, (0, 2): 1, (1, 0): 1, (1, 1): 2, (1, 2): 1, (2, 0): 3, (2, 1): 0, (2, 2): 1, (3, 0): 0, (3, 1): 3, (3, 2): 2}
    for (i, j), kind in state.items():
        cx, cy = xs[i] + 0.3, ys[j] + 0.3
        z = low(cx, cy)
        gx, gy = (low(cx + 0.2, cy) - low(cx - 0.2, cy)) / 0.4, (low(cx, cy + 0.2) - low(cx, cy - 0.2)) / 0.4
        sq = [(-0.285, -0.285), (0.285, -0.285), (0.285, 0.285), (-0.285, 0.285)]
        if kind == 1:
            with group((cx, cy, z + 0.006), (gy * 0.8, -gx * 0.8, 0)):
                plate(sq, 0.014, T, i * 5 + j, 0.002, 0.010)
        elif kind == 2:
            with group((cx, cy, z + 0.008), (gy * 0.8, -gx * 0.8, 0)):
                plate(jag([(-0.285, -0.285), (0.285, -0.285), (0.285, 0.02), (0.06, 0.12), (-0.05, 0.285), (-0.285, 0.285)], (False, False, True, True, False, False), 0.05, 0.03, i + 7), 0.014, T, i * 5 + j, 0.006, 0.010)
        elif kind == 3:
            # Penja d'un costat, despresa
            with group((cx, cy + 0.27, z - 0.015), (1.05 + 0.25 * i / 3, rng.uniform(-0.12, 0.12), rng.uniform(-0.1, 0.1))):
                with group((0, -0.285, 0)):
                    plate(jag(sq, (True, False, False, False), 0.05, 0.035, i + 17), 0.014, T, i + 17, 0.006, 0.02)
    for x in (-1.2, 0.0, 1.2):
        for y in (-0.9, 0.3):
            pipe([(x, y, low(x, y) + 0.03), (x + 0.004, y, (low(x, y)) / 2), (x, y, -0.001)], 0.0022, "MAT_FnSteel", 0, 5, 1)
    # Filferros amollats i llana mineral que cau pel forat
    pipe([(0.6, -0.3, -0.001), (0.62, -0.28, -0.25), (0.52, -0.22, -0.62), (0.60, -0.10, -0.80), (0.66, -0.16, -0.92)], 0.0045, "MAT_FnRubber", 0.08, 6, 4)
    pipe([(0.9, 0.0, -0.001), (0.86, -0.05, -0.30), (0.98, -0.15, -0.52), (0.92, -0.2, -0.78)], 0.0035, "MAT_RvPlasticGrey", 0.08, 6, 4)
    from res_runa_lib import rag
    rag(lambda u, v: (0.30 + 0.34 * u + 0.05 * sin(v * 6), 0.02 - 0.12 * v + 0.05 * sin(u * 5), -0.20 - 0.55 * v - 0.06 * sin(u * 7)), 8, 9, "MAT_FnFoam", 0.030, 4, 0.10, 0.030)


def _rough_top(points, seed, amp=0.10):
    """Perfil d'alçada d'una paret trencada: interpolació lineal més dents."""
    def h(x):
        for (x0, z0), (x1, z1) in zip(points, points[1:]):
            if x0 <= x <= x1:
                return z0 + (z1 - z0) * (x - x0) / (x1 - x0) + amp * (n3(x * 3.1, seed) + 0.6 * n3(x * 8, seed + 3))
        return -1
    return h


def wall_straight():
    """Tram de mur trencat en diagonal: maó vist, arrebossat a mitges i runa al peu."""
    h = _rough_top([(-1.3, 2.35), (-0.75, 2.05), (-0.15, 1.35), (0.45, 1.05), (0.9, 0.45), (1.3, 0.30)], 3)
    brick_wall(-1.3, 1.3, 2.6, lambda x, z: z < h(x), 0.24, 4)
    skin([(-1.27, 0.03), (0.72, 0.03), (0.42, 0.50), (0.12, 0.72), (-0.30, 1.05), (-0.62, 1.55), (-1.27, 1.95)], -0.119, "MAT_RvPlasterOchre", (False, True, True, True, True, True, False), seed=3)
    skin([(-1.27, 0.03), (0.95, 0.03), (0.40, 0.72), (-0.35, 0.95), (-0.55, 1.42), (-1.27, 1.70)], 0.119, PLASTER, (False, True, True, True, True, False), True, seed=8)
    _foot(3, lambda x, y: abs(y) > 0.15)


def _foot(seed, region, a=1.45, b=0.55, cx=0.15, cy=0.0, n=56):
    fn = lambda x, y: 0.15 * max(0, 1 - max(0, abs(y - cy) - 0.10) / 0.36) * max(0, 1 - (abs(x - cx) / 1.35) ** 3) * (0.75 + 0.8 * n3(x * 2, y * 2, seed)) - 0.014
    terrain(fn, cx - 1.4, cx + 1.4, cy - 0.62, cy + 0.62, 28, 14, DUST)
    strew(fn, a, b, n, seed, (BRICK, BRICK, GYPSUM, BRICK, PLASTER), 0.03, 0.15, cx=cx, cy=cy, region=region)
    ground()


def _hole(cx, cz, rx, rz, seed):
    def out(x, z):
        q = ((x - cx) / rx) ** 2 + (max(0.0, z - cz) / rz) ** 2
        return q ** 0.5 > 1 + 0.35 * n3(x * 2.2, z * 2.2, seed)
    return out


def wall_hole():
    """Mur amb un forat per on es pot passar (uns 1,1 m d'ample per 1,9 d'alt)."""
    out = _hole(0.1, 1.05, 0.66, 0.88, 5)
    h = _rough_top([(-1.5, 2.62), (-0.4, 2.55), (0.5, 2.60), (1.05, 2.35), (1.5, 2.05)], 6, 0.07)
    brick_wall(-1.5, 1.5, 2.7, lambda x, z: z < h(x) and out(x, z), 0.24, 7)
    skin([(-1.47, 0.03), (-0.78, 0.03), (-0.84, 0.9), (-0.78, 1.55), (-0.40, 2.10), (0.10, 2.22), (0.10, 2.42), (-1.47, 2.46)], -0.119, "MAT_RvPaintMint", (False, True, True, True, True, False, True, False), seed=5)
    skin([(0.98, 0.03), (1.47, 0.03), (1.47, 1.75), (1.08, 1.85), (0.92, 1.30)], -0.119, "MAT_RvPaintMint", (False, False, True, True, True), seed=6)
    skin([(-1.47, 0.03), (-0.82, 0.03), (-0.92, 1.5), (-0.55, 2.2), (-1.47, 2.40)], 0.119, PLASTER, (False, True, True, True, False), True, seed=9)
    skin([(0.95, 0.03), (1.47, 0.03), (1.47, 1.20), (1.12, 1.55)], 0.119, PLASTER, (False, False, True, True), True, seed=10)
    _foot(12, lambda x, y: (abs(y) > 0.17 or abs(x - 0.1) < 0.45), n=44)


def wall_corner():
    """Cantonada enderrocada: dos murs trencats que es troben."""
    t = 0.24
    h1 = _rough_top([(-1.0, 2.25), (-0.3, 1.75), (0.3, 1.0), (0.8, 0.55), (1.0, 0.4)], 11)
    h2 = _rough_top([(-1.0, 2.30), (-0.5, 1.85), (0.2, 1.55), (0.6, 0.75), (1.0, 0.35)], 13)
    with group((0, 0.88, 0)):
        brick_wall(-1.0, 1.0, 2.5, lambda x, z: z < h1(x), t, 14)
        skin([(-0.73, 0.03), (0.62, 0.03), (0.30, 0.62), (-0.15, 0.85), (-0.40, 1.42), (-0.73, 1.75)], -0.119, "MAT_RvPlasterOchre", (False, True, True, True, True, False), seed=13)
    # El segon mur comença on acaba el gruix del primer
    with group((-0.88, -0.241, 0), (0, 0, -pi / 2)):
        brick_wall(-1.0, 1.0, 2.5, lambda x, z: z < h2(x), t, 15)
        with group((0, 0, 0), (0, 0, 0)):
            skin([(-0.97, 0.03), (0.60, 0.03), (0.25, 0.80), (-0.40, 1.15), (-0.62, 1.62), (-0.97, 1.80)], 0.119, "MAT_RvPlasterOchre", (False, True, True, True, True, False), True, seed=14)
    fn = lambda x, y: 0.42 * max(0, 1 - ((x + 0.75) ** 2 + (0.75 - y) ** 2) ** 0.5 / 1.45) * (1 + 0.6 * n3(x * 2.3, y * 2.3, 5)) - 0.014
    terrain(fn, -0.74, 0.95, -0.95, 0.74, 22, 22, DUST)
    strew(fn, 1.35, 1.35, 72, 41, (BRICK, BRICK, GYPSUM, CONC, BRICK), 0.03, 0.20, cx=-0.6, cy=0.6, region=lambda x, y: -0.68 < x < 1.05 and -1.1 < y < 0.68)
    ground()


def _corona(inner, outer, y_out, y_in, mat, back=0.0):
    """Anell pla contra la paret, obert pel mig."""
    bm = bmesh.new()
    rows = [[bm.verts.new(q) for q in ring_] for ring_ in ([(a, back, b) for a, b in outer], [(a * 0.985, y_out, b * 0.985) for a, b in outer], [(a, y_in, b) for a, b in inner], [(a * 0.985, back, b * 0.985) for a, b in inner])]
    n = len(inner)
    for a, b in zip(rows, rows[1:] + rows[:1]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    o = new_object(bm, "Corona", mat)
    L._shade(o, 35.0)
    add(o)


def wall_hole_edge():
    """Vora d'un forat de paret: maons trencats i arrebossat que en ressegueixen el contorn; el centre és buit."""
    rng = random.Random(8)
    n = 46
    for i in range(n):
        q = tau * i / n + rng.uniform(-0.04, 0.04)
        rx, rz = 0.62 + 0.10 * n3(cos(q) * 2, sin(q) * 2, 3), 0.80 + 0.12 * n3(cos(q) * 2, sin(q) * 2, 6)
        z = round((sin(q) * rz) / 0.070) * 0.070
        for k in range(2):
            x = cos(q) * (rx + 0.16 * k) + (0.05 if cos(q) > 0 else -0.05)
            zz = round(sin(q) * (rz + 0.15 * k) / 0.070) * 0.070
            chunk((rng.uniform(0.15, 0.24), 0.046, 0.058), (x, -0.009 + 0.012 * k + rng.uniform(-0.004, 0.003) * (1 - k), zz), BRICK, i + 100 * k, (0, rng.uniform(-0.05, 0.05), 0), 1, True, 0, 0.10)
    # Corona d'arrebossat: vora interior mossegada, vora exterior trencada
    m = 60
    inner, outer = [], []
    for i in range(m):
        q = tau * i / m
        w = n3(cos(q) * 3, sin(q) * 3, 9)
        inner.append((cos(q) * (0.80 + 0.12 * w + rng.uniform(-0.03, 0.03)), sin(q) * (0.99 + 0.12 * w + rng.uniform(-0.03, 0.03))))
        outer.append((cos(q) * (1.0 + 0.16 * n3(cos(q) * 2, sin(q) * 2, 14) + rng.uniform(-0.03, 0.03)), sin(q) * (1.18 + 0.16 * n3(cos(q) * 2, sin(q) * 2, 14) + rng.uniform(-0.03, 0.03))))
    _corona(inner, outer, -0.027, -0.038, PLASTER)
    _corona([(a * 0.86, b * 0.86) for a, b in inner], [(a * 0.97, b * 0.97) for a, b in outer], -0.018, -0.022, GYPSUM, -0.004)
    rebar([(0.60, -0.02, 0.45), (0.40, -0.05, 0.40), (0.28, -0.12, 0.30)], 0.006)
    pipe([(-0.66, -0.03, 0.30), (-0.42, -0.05, 0.26), (-0.36, -0.10, 0.05), (-0.40, -0.12, -0.12)], 0.008, "MAT_RvPlasticGrey", 0.06, 7, 4)


def _tile(loc, rot, seed, mat="MAT_RvBrickPlain", part=1.0):
    """Teula àrab: canal cònic; `part` < 1 n'és un tros."""
    rng = random.Random(seed)
    n = 8
    with group(loc, rot):
        rows = []
        for i in range(5 if part == 1 else 4):
            t = i / (4 if part == 1 else 3)
            y = (t - 0.5) * 0.40 * part
            r = 0.085 - 0.018 * t
            q0, q1 = 0.12, pi - 0.12
            if part < 1:
                q1 = 0.12 + (pi - 0.24) * (0.55 + 0.35 * rng.random())
            pts = []
            e = (rng.uniform(-0.03, 0.03) if part < 1 and i in (0, 3) else 0)
            for rr in (r, r - 0.012):
                a = [q0 + (q1 - q0) * k / n for k in range(n + 1)]
                if rr != r:
                    a = a[::-1]
                pts += [(cos(q) * rr, y + e * sin(q * 5 + seed), sin(q) * rr * 0.80) for q in a]
            rows.append(pts)
        o = loft(rows, "Teula", mat)
        L._shade(o, 40.0)
        add(o)


def tile_heap():
    fn = dome(0.80, 0.58, 0.30, 15, 0.3)
    terrain(fn, -0.95, 0.95, -0.72, 0.72, 22, 18, DUST)
    rng = random.Random(6)
    mats = (BRICK, "MAT_FnTerracotta", BRICK)
    for i in range(44):
        q, r = rng.uniform(0, tau), rng.random() ** 0.6 * 0.92
        x, y = cos(q) * 0.76 * r, sin(q) * 0.54 * r
        whole = i % 5 < 3
        _tile((x, y, max(0.005, fn(x, y)) + (0.0 if i < 26 else 0.055) - 0.012), (rng.uniform(-0.35, 0.35) + (pi if i % 4 == 0 else 0), rng.uniform(-0.35, 0.35), rng.uniform(0, tau)), i, mats[i % 3], 1.0 if whole else rng.uniform(0.35, 0.7))
    # Unes quantes encara apilades
    for i in range(6):
        _tile((0.66, -0.52, 0.004 + i * 0.022), (0.02 * i, 0.015 * i, 0.25 + 0.05 * i), 60 + i, mats[i % 3])
    strew(fn, 0.95, 0.72, 40, 44, (BRICK, "MAT_FnTerracotta", GYPSUM), 0.02, 0.09, 0.35, bricks=False)
    plank((-0.85, 0.40, 0.06), (0.45, 0.10, 0.52), 0.09, 0.03, PINE, 3)
    ground()


def brick_heap():
    fn = dome(0.72, 0.55, 0.40, 18, 0.25)
    terrain(fn, -0.85, 0.85, -0.7, 0.7, 20, 16, GYPSUM)
    rng = random.Random(10)
    for i in range(120):
        q, r = rng.uniform(0, tau), (i / 120) ** 0.62
        x, y = cos(q) * 0.72 * r, sin(q) * 0.55 * r
        t = rng.uniform(-0.45, 0.45)
        brick((x, y, max(0.0, fn(x, y)) + 0.022 + 0.018 * (i % 3)), (t, rng.uniform(-0.45, 0.45), rng.uniform(0, tau)), i, BRICK if i % 6 else "MAT_RvPlasterOchre", 0.72)
    # Tres maons encara units pel morter
    with group((-0.62, -0.42, 0.10), (0.25, 0.5, 0.6)):
        for i in range(3):
            brick((0.02 * (i % 2), 0, i * 0.068), (0, 0, 0.03 * i), 200 + i, BRICK, 1.0)
            if i < 2:
                chunk((0.20, 0.095, 0.022), (0.01, 0, i * 0.068 + 0.034), GYPSUM, 210 + i, (0, 0, 0), 1)
    strew(lambda x, y: 0.0, 0.95, 0.78, 26, 45, (BRICK, GYPSUM, BRICK), 0.02, 0.07, bricks=False)
    ground()


ASSETS = {
    "RV_RubbleSmall": (pile_small, "Munt de runa petit", "terra", ZONE),
    "RV_RubbleMedium": (pile_medium, "Munt de runa mitjà amb llosa armada i biga", "terra", ZONE),
    "RV_RubbleLarge": (pile_large, "Munt de runa gran amb forjat, bigues i ferros", "terra", ZONE),
    "RV_RubbleCorner": (pile_corner, "Munt de runa de cantonada (parets a x = -0,8 i al fons, z = -0,8 a Godot)", "terra", ZONE),
    "RV_RubbleWall": (pile_wall, "Munt de runa recolzat a paret (darrere pla a l'origen, base a terra)", "terra", ZONE),
    "RV_RubbleRamp": (ramp, "Rampa de runa transitable fins a 1,1 m", "terra", ZONE + ["accés"]),
    "RV_SlabFallen": (slab_fallen, "Llosa de forjat caiguda amb biguetes i armadura", "terra", ZONE),
    "RV_BeamsCrossed": (beams_crossed, "Bigues de fusta i formigó caigudes i creuades", "terra", ZONE),
    "RV_SteelBeamBent": (steel_beam, "Biga d'acer en I vinclada i torta", "terra", ZONE + ["fàbrica"]),
    "RV_ColumnBroken": (column, "Pilar déco trencat amb els ferros a l'aire i el fust a terra", "terra", ZONE + ["mansió", "ajuntament"]),
    "RV_LathCeilingFallen": (lath_ceiling, "Sostre d'escaiola ensorrat, amb llates i mig rosetó", "terra", ["ruïna", "mansió", "casa", "motel"]),
    "RV_CeilingTilesHanging": (ceiling_tiles, "Cel ras de plaques vençut, penjant dels perfils", "sostre", ["ruïna", "hospital", "ajuntament", "oficina"]),
    "RV_WallBrokenStraight": (wall_straight, "Tram de mur de maó enderrocat en diagonal", "terra", ZONE),
    "RV_WallBrokenHole": (wall_hole, "Mur de maó amb un forat per on es pot passar", "terra", ZONE + ["accés"]),
    "RV_WallBrokenCorner": (wall_corner, "Cantonada de murs enderrocada amb runa al racó", "terra", ZONE),
    "RV_WallHoleEdge": (wall_hole_edge, "Vora de maons per posar al voltant d'un forat de paret (centre buit; z = 0 al centre)", "paret", ZONE),
    "RV_BrickHeap": (brick_heap, "Munt de maons", "terra", ZONE + ["obra"]),
    "RV_RoofTileHeap": (tile_heap, "Munt de teules àrabs trencades", "terra", ZONE + ["poble"]),
}
_ = (bar, MIX)
