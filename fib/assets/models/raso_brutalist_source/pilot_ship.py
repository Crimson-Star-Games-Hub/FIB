"""CSCL Europa: el mercant encallat a la Platja del Naufragi.

La proa mira a -Y (Godot +Z) i l'origen és a la línia de flotació. El buc és una
sola superfície: quadernes cada 30 cm, amb les planxes una mica enfonsades entre
quaderna i quaderna i un graó a cada traca. La bretxa de babord és un forat de debò.
"""
from math import cos, pi, radians, sin, tau
from random import Random

from mathutils import Vector

import mansion_builder_lib as L
from mansion_builder_lib import bar3, box, cylinder, lathe, sphere, torus
from pilot_car import cut, loft, one_material, prism
from pilot_facade import building, finish
from pilot_props import tube

HULL, RED, DECK, WHITE, VOID = "MAT_ShipHull", "MAT_ShipRed", "MAT_ShipDeck", "MAT_ShipWhite", "MAT_ShipVoid"
RUST, STEEL, IRON, GLASS, BUFF = "MAT_ShipRust", "MAT_Steel", "MAT_Iron", "MAT_GlassDirty", "MAT_ShipBuff"

KEEL, WL, DECK_Z, BEAM = -2.0, 0.35, 5.0, 5.0
BOW_Y, STERN_Y, STERN_END = -9.0, 14.0, 23.0
STRAKES = (0.35, 1.28, 2.21, 3.14, 4.07, 5.0)


def _smooth(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def half(s, z):
    """Mitja mànega a la quaderna `s` i alçada `z`; `s` < BOW_Y és la proa."""
    k = max(0.0, min(1.0, (z - KEEL) / (DECK_Z - KEEL)))
    b = BEAM
    if s < BOW_Y:
        f = (BOW_Y - s) / 14.0
        b *= max(0.012, 1 - f ** (1.45 + 1.35 * k)) ** (0.95 - 0.30 * k)
    if s > STERN_Y:
        f = (s - STERN_Y) / (STERN_END - STERN_Y)
        b *= 1 - 0.16 * f * f - 0.55 * f * f * (1 - _smooth((z + 0.6) / 2.6))
    low = floor(s)
    r = 1.35
    if z < low + r:
        t = max(0.0, (z - low) / r)
        flat = 0.72 if s >= BOW_Y else 0.72 * (1 - ((BOW_Y - s) / 14.0) ** 1.2)
        b *= flat + (1 - flat) * (1 - (1 - t) ** 2) ** 0.5
    return b


def floor(s):
    if s > STERN_Y:
        return KEEL + 2.05 * ((s - STERN_Y) / (STERN_END - STERN_Y)) ** 1.6
    return KEEL


def along(s, z):
    """La roda va inclinada: les quadernes de proa s'avancen com més amunt."""
    if s >= BOW_Y:
        return s
    f = (BOW_Y - s) / 14.0
    return BOW_Y - f * (11.6 + 2.5 * _smooth((z - KEEL) / 8.0))


def deck(s):
    if s < -12.0:
        return DECK_Z + 1.25 * _smooth((-12.0 - s) / 7.0)
    if s > 17.0:
        return DECK_Z + 0.35 * _smooth((s - 17.0) / 6.0)
    return DECK_Z


def _dish(s, z):
    """Planxa enfonsada entre quadernes («cavall afamat»)."""
    return 0.022 * abs(sin(pi * s / 0.9)) ** 1.5 * (0.4 + 0.6 * abs(sin(pi * (z - WL) / 0.93)))


def hull(p):
    stations = [BOW_Y - 14.0 * (1 - (1 - i / 34) ** 1.25) for i in range(34, 0, -1)] + [BOW_Y + (STERN_END - BOW_Y) * i / 106 for i in range(107)]
    low, up = [], []
    for s in stations:
        bz = floor(s)
        zs = [bz + (WL - bz) * t for t in (0.0, 0.06, 0.16, 0.30, 0.46, 0.64, 0.82, 1.0)]
        side = [(half(s, z), along(s, z), z) for z in zs]
        low.append([(-x, y, z) for x, y, z in side] + list(reversed(side)))
        d, rows = deck(s), []
        scale = (d - WL) / (DECK_Z - WL)
        for i, (a, b) in enumerate(zip(STRAKES, STRAKES[1:])):
            for t in (0.0, 0.5, 1.0):
                z = WL + (a + (b - a) * t - WL) * scale + (0.006 if t == 0 and i else 0.0)
                rows.append((half(s, min(z, DECK_Z)) + 0.014 * (1 if i % 2 else 0) - _dish(s, z), along(s, z), z))
        rail = d + (1.05 if s < -13.2 else 0.16)
        rows += [(rows[-1][0] + 0.03, along(s, rail), rail), (max(0.004, rows[-1][0] - 0.09), along(s, rail), rail), (max(0.003, rows[-1][0] - 0.11), along(s, d), d - 0.02)]
        up.append([(-x, y, z) for x, y, z in rows] + list(reversed(rows)))
    bottom = loft(low, "ObraViva", RED)
    L._shade(bottom, 35.0)
    top = loft(up, "Folre", HULL)
    L._shade(top, 24.0)
    # Bretxa de babord: contorn esquinçat.
    rng = Random(8)
    edge = []
    for i in range(22):
        a = tau * i / 22
        k = 1.0 + rng.uniform(-0.20, 0.13)
        edge.append((2.0 + 3.05 * cos(a) * k, 2.15 + 1.62 * sin(a) * k))
    cut(top, [prism(edge, "x", -5.7, -3.1)])
    one_material(top)
    p += [bottom, top]
    p.append(box((0.10, 7.4, 4.4), (-3.18, 2.0, 2.2), mat_name=VOID, bevel=0.0))
    for y in (-0.15, 0.95, 2.05, 3.15, 4.25):
        lean = rng.uniform(-0.10, 0.10)
        p.append(bar3((-4.72, y, 0.35), (-4.66 + lean, y + lean, 4.0), 0.10, 0.22, RUST, 0.004))
    for z in (1.35, 2.75):
        p.append(bar3((-4.55, -1.0, z), (-4.55, 5.1, z + 0.06), 0.16, 0.05, RUST, 0.004))
    # Llavis de planxa oberts cap enfora.
    for i in range(22):
        (y0, z0), (y1, z1) = edge[i], edge[(i + 1) % 22]
        if rng.random() < 0.30:
            continue
        ym, zm = (y0 + y1) / 2, (z0 + z1) / 2
        dy, dz = ym - 2.0, zm - 2.15
        n = (dy * dy + dz * dz) ** 0.5
        curl, inward = rng.uniform(0.10, 0.34), rng.uniform(0.12, 0.42)
        rows = []
        for t in (0.0, 0.35, 0.7, 1.0):
            x = -5.0 - curl * sin(t * 1.9)
            q = 1 - t * 0.55
            cy, cz = ym - dy / n * inward * t * 0.9, zm - dz / n * inward * t * 0.9
            a, b = (cy + (y0 - ym) * q, cz + (z0 - zm) * q), (cy + (y1 - ym) * q, cz + (z1 - zm) * q)
            rows.append([(x, *a), (x, *b), (x + 0.02, *b), (x + 0.02, *a)])
        p.append(loft(rows, "Llavi", RUST if i % 3 else HULL))


def anchor(p, s):
    """Àncora estibada a l'escobenc; la de babord té la cadena fins a la sorra."""
    x, y, z = s * (half(-16.5, 4.3) + 0.05), along(-16.5, 4.3), 4.35
    p.append(torus(0.34, 0.11, (x, y, z), (0, pi / 2, 0.35 * s), mat_name=HULL, major_seg=20, minor_seg=8))
    p.append(cylinder(0.31, 0.06, (x, y, z), (0, pi / 2, 0.35 * s), VOID, 18))
    p.append(bar3((x + s * 0.12, y, z + 0.1), (x + s * 0.10, y, z - 1.15), 0.15, 0.13, RUST, 0.02))
    p.append(bar3((x + s * 0.12, y - 0.46, z - 1.16), (x + s * 0.12, y + 0.46, z - 1.16), 0.20, 0.20, RUST, 0.04))
    for k in (-1, 1):
        p.append(loft([[(x + s * 0.05, y + k * 0.36, z - 1.22), (x + s * 0.19, y + k * 0.36, z - 1.22), (x + s * 0.19, y + k * 0.52, z - 1.18), (x + s * 0.05, y + k * 0.52, z - 1.18)],
                       [(x + s * 0.09, y + k * 0.47, z - 0.42), (x + s * 0.13, y + k * 0.47, z - 0.42), (x + s * 0.13, y + k * 0.50, z - 0.42), (x + s * 0.09, y + k * 0.50, z - 0.42)]], "Ungla", RUST))


def chain(p, a, b, sag, n, r=0.075):
    for i in range(n):
        t = i / (n - 1)
        q = Vector(a).lerp(Vector(b), t) - Vector((0, 0, sag * sin(pi * t)))
        d = (Vector(b) - Vector(a))
        yaw = d.to_track_quat("X", "Z").to_euler()
        p.append(torus(r, r * 0.28, q, (yaw.x + (pi / 2 if i % 2 else 0), yaw.y, yaw.z), mat_name=RUST, major_seg=10, minor_seg=5))


def rail(p, pts, h=1.0, gap=1.45, mat=WHITE, broken=()):
    """Barana de tres tubs entre punts (x, y, z)."""
    pts = [Vector(q) for q in pts]
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        if i in broken:
            continue
        for k, r in ((1.0, 0.026), (0.66, 0.015), (0.34, 0.015)):
            p.append(bar3(a + Vector((0, 0, h * k)), b + Vector((0, 0, h * k)), r * 2, r * 2, mat, 0.008 if k == 1.0 else 0.0))
        n = max(1, round((b - a).length / gap))
        for j in range(n + 1):
            q = a.lerp(b, j / n)
            p.append(bar3(q - Vector((0, 0, 0.03)), q + Vector((0, 0, h)), 0.036, 0.036, mat, 0.0))


def porthole(p, x, y, z, axis, s, r=0.17):
    rot = (0, pi / 2, 0) if axis == "x" else (pi / 2, 0, 0)
    off = Vector((s, 0, 0)) if axis == "x" else Vector((0, s, 0))
    c = Vector((x, y, z))
    p.append(torus(r, 0.035, c + off * 0.012, rot, mat_name=WHITE, major_seg=18, minor_seg=6))
    p.append(cylinder(r, 0.03, c + off * 0.002, rot, GLASS, 18))
    p.append(cylinder(0.012, r * 1.3, c + off * 0.03 + Vector((0, 0, r * 1.45)), (0, pi / 2, 0) if axis == "y" else (pi / 2, 0, 0), RUST, 6))


def pane(p, x, y, z, w, h, axis, s):
    """Finestra quadrada amb marc reblat."""
    def put(dw, dh, d, mat, bevel):
        size = (w + dw, 0.05, h + dh) if axis == "y" else (0.05, w + dw, h + dh)
        o = s * d
        p.append(box(size, (x, y + o, z) if axis == "y" else (x + o, y, z), mat_name=mat, bevel=bevel, segs=1))
    put(0.13, 0.13, -0.006, WHITE, 0.012)
    put(0.0, 0.0, 0.004, GLASS, 0.0)


def house(p):
    """Superestructura de popa: tres plantes, pont amb alerons, xemeneia i pal."""
    tiers = ((3.75, 15.55, 22.55, 5.0, 8.0), (3.35, 16.35, 22.25, 8.0, 10.45), (2.95, 16.95, 21.9, 10.45, 12.65))
    for i, (hx, y0, y1, z0, z1) in enumerate(tiers):
        p.append(box((hx * 2, y1 - y0, z1 - z0), (0, (y0 + y1) / 2, (z0 + z1) / 2), mat_name=WHITE, bevel=0.10, segs=3))
        # Coberta que vola i barana.
        nx, ny0, ny1 = (tiers[i + 1][0], tiers[i + 1][1], tiers[i + 1][2]) if i < 2 else (0, 0, 0)
        if i < 2:
            ox, oy0, oy1 = hx + 0.35, y0 - 0.55, y1 + 0.2
            p.append(box((ox * 2, oy1 - oy0, 0.10), (0, (oy0 + oy1) / 2, z1 + 0.02), mat_name=DECK, bevel=0.012, segs=1))
            p.append(box((ox * 2 + 0.03, 0.05, 0.20), (0, oy0 - 0.005, z1 + 0.02), mat_name=WHITE, bevel=0.0))
            for s in (-1, 1):
                p.append(box((0.05, oy1 - oy0, 0.20), (s * (ox + 0.005), (oy0 + oy1) / 2, z1 + 0.02), mat_name=WHITE, bevel=0.0))
            q = z1 + 0.07
            rail(p, [(-ox + 0.06, oy1 - 0.1, q), (-ox + 0.06, oy0 + 0.06, q), (ox - 0.06, oy0 + 0.06, q), (ox - 0.06, oy1 - 0.1, q)])
        zc = z0 + (1.55 if i else 1.70)
        for k in range(5 if i == 0 else 4):
            u = (k - (2 if i == 0 else 1.5)) * (1.42 if i == 0 else 1.45)
            if i == 0 and k == 4:
                continue
            (porthole if i == 0 else pane)(p, u, y0, zc, *(("y", -1) if i == 0 else (0.62, 0.62, "y", -1)))
        for s in (-1, 1):
            for k in range(4):
                porthole(p, s * hx, y0 + 1.1 + k * 1.45, zc, "x", s)
    # Porta estanca i escales.
    p.append(box((0.86, 0.07, 1.82), (2.85, 15.52, 6.10), mat_name=BUFF, bevel=0.03, segs=2))
    p.append(torus(0.15, 0.018, (2.85, 15.45, 6.12), (pi / 2, 0, 0), mat_name=RUST, major_seg=14, minor_seg=5))
    for y0, z0, z1, x in ((15.95, 8.07, 10.45, -3.05), (16.55, 10.5, 12.65, 2.7)):
        for s in (-1, 1):
            p.append(bar3((x + s * 0.22, y0 - 0.02, z0), (x + s * 0.22, y0 + 0.34, z1), 0.05, 0.05, STEEL, 0.0))
        for k in range(8):
            t = (k + 0.5) / 8
            p.append(bar3((x - 0.22, y0 + 0.36 * t, z0 + (z1 - z0) * t), (x + 0.22, y0 + 0.36 * t, z0 + (z1 - z0) * t), 0.03, 0.03, STEEL, 0.0))
    # Pont: parabrisa inclinat, alerons i visera.
    for x0, x1 in ((-4.25, 4.25),):
        p.append(loft([[(x, 16.62, 12.65), (x, 20.0, 12.65), (x, 20.0, 14.75), (x, 16.36, 14.75)] for x in (x0, x1)], "Pont", WHITE))
    p.append(box((9.3, 4.15, 0.14), (0, 18.2, 14.82), mat_name=WHITE, bevel=0.03, segs=2))
    p.append(box((9.0, 0.10, 0.10), (0, 16.14, 14.72), mat_name=RUST, bevel=0.0))
    for k in range(9):
        x = -3.76 + k * 0.94
        a, b = 16.62 - 0.26 * 0.42, 16.62 - 0.26 * 0.90
        for g, d, m in ((0.0, 0.012, GLASS), (0.06, 0.004, WHITE)):
            p.append(loft([[(x + sx * (0.38 + g), y - d, z) for sx in (-1, 1)] + [(x + sx * (0.38 + g), y + 0.06, z) for sx in (1, -1)]
                           for y, z in ((a, 12.65 + 2.1 * 0.42 - g), (b, 12.65 + 2.1 * 0.90 + g))], "Parabrisa", m))
    for s in (-1, 1):
        for k in range(3):
            pane(p, s * 4.25, 17.35 + k * 0.95, 13.95, 0.72, 0.85, "x", s)
        p.append(box((0.30, 0.30, 0.30), (s * 4.3, 16.75, 15.05), mat_name=VOID, bevel=0.03, segs=1))
        p.append(box((0.10, 0.12, 0.16), (s * 4.45, 16.70, 15.05), mat_name="MAT_RedLight" if s < 0 else GLASS, bevel=0.0))
        # Bot absent: els pescants queden buits.
        for y in (17.4, 20.6):
            p.append(tube([(s * 3.55, y, 8.05), (s * 3.62, y, 9.4), (s * 4.15, y, 10.25), (s * 4.85, y, 10.05)], 0.075, WHITE, 5, 8))
            p.append(bar3((s * 4.82, y, 10.0), (s * 4.82, y, 9.1), 0.02, 0.02, RUST, 0.0))
    rail(p, [(-4.5, 20.1, 14.9), (-4.5, 16.3, 14.9), (4.5, 16.3, 14.9), (4.5, 20.1, 14.9)], 0.95)
    # Xemeneia inclinada (els rètols van a x = 1,46 i z = 15,6).
    def oval(cy, cz, rx, ry, n=28):
        return [(rx * cos(tau * i / n), cy + ry * sin(tau * i / n), cz) for i in range(n)]
    rows = [(20.05, 12.6, 1.62, 1.16), (20.75, 15.0, 1.45, 1.08), (21.25, 16.75, 1.42, 1.05), (21.38, 17.2, 1.41, 1.04), (21.62, 18.05, 1.39, 1.03)]
    for a, b, m in ((0, 3, BUFF), (2, 4, RED), (3, 5, IRON)):
        o = loft([oval(*r) for r in rows[a:b]], "Xemeneia", m)
        L._shade(o, 40.0)
        p.append(o)
    p.append(loft([oval(21.62, 18.0, 1.46, 1.10), oval(21.65, 18.12, 1.46, 1.10)], "Cèrcol", IRON))
    for x, y, r, h in ((0.0, 21.6, 0.34, 1.3), (0.75, 21.6, 0.18, 0.95), (-0.78, 21.5, 0.13, 1.15)):
        p.append(cylinder(r, h, (x, y, 18.0 + h / 2), mat_name=IRON, segments=14, bevel=0.0))
        p.append(torus(r, 0.022, (x, y, 18.0 + h), mat_name=RUST, major_seg=14, minor_seg=5))
    # Pal del radar i pal de popa.
    p.append(cylinder(0.13, 4.8, (0, 19.1, 17.2), mat_name=WHITE, segments=12, bevel=0.0))
    p.append(bar3((-1.6, 19.1, 18.1), (1.6, 19.1, 18.1), 0.09, 0.09, WHITE, 0.01))
    p.append(box((2.3, 0.20, 0.17), (0.0, 18.78, 18.9), (0, 0, 0.35), WHITE, 0.05))
    p.append(cylinder(0.16, 0.34, (0, 18.9, 18.66), mat_name=IRON, segments=12, bevel=0.0))
    for x, h in ((1.45, 1.9), (-1.45, 1.6), (0.7, 1.2)):
        p.append(cylinder(0.018, h, (x, 19.1, 18.1 + h / 2), mat_name=STEEL, segments=6))
    for s in (-1, 1):
        p.append(bar3((0, 19.1, 19.4), (s * 3.6, 19.9, 14.9), 0.016, 0.016, IRON, 0.0))
    p.append(cylinder(0.08, 4.6, (0.0, 22.5, 15.15), mat_name=WHITE, segments=10))
    p.append(box((0.24, 0.24, 0.26), (0.0, 22.5, 17.5), mat_name="MAT_RedLight", bevel=0.04))
    p.append(cylinder(0.012, 1.7, (0.0, 19.1, 20.42), mat_name=STEEL, segments=6))
    # Mànegues de ventilació de cassoleta.
    for x, y, z, a in ((-2.6, 14.6, 5.0, 0.4), (2.4, 14.5, 5.0, -0.5), (-2.3, 21.0, 12.65, 0.2)):
        p.append(cylinder(0.24, 1.25, (x, y, z + 0.62), mat_name=BUFF, segments=16, bevel=0.0))
        dirx, diry = sin(a), -cos(a)
        p.append(tube([(x, y, z + 1.15), (x, y, z + 1.45), (x + dirx * 0.16, y + diry * 0.16, z + 1.68), (x + dirx * 0.42, y + diry * 0.42, z + 1.72)], 0.25, BUFF, 5, 14, 0.40))
        p.append(cylinder(0.35, 0.02, (x + dirx * 0.425, y + diry * 0.425, z + 1.72), (pi / 2, 0, a), VOID, 16))


def crane(p, gy, tip_y):
    """Grua de coberta: pedestal, cabina i ploma de gelosia."""
    p.append(lathe([(0, 0), (1.12, 0), (1.12, 0.10), (0.88, 0.16), (0.82, 2.0), (1.0, 2.1), (1.0, 2.26), (0, 2.26)], mat_name=BUFF, segments=24, loc=(0, gy, 5.0)))
    p.append(box((1.85, 1.95, 1.45), (0, gy + 0.10, 8.02), mat_name=BUFF, bevel=0.08, segs=2))
    p.append(box((0.82, 1.0, 1.25), (1.25, gy - 0.55, 8.05), mat_name=WHITE, bevel=0.06, segs=2))
    pane(p, 1.25, gy - 1.05, 8.2, 0.56, 0.7, "y", -1)
    pane(p, 1.66, gy - 0.55, 8.2, 0.62, 0.7, "x", 1)
    for s in (-1, 1):
        p.append(bar3((s * 0.42, gy - 0.5, 8.6), (s * 0.20, gy + 0.65, 10.6), 0.10, 0.10, BUFF, 0.0))
    d = -1 if tip_y < gy else 1
    base, tip = Vector((0, gy + d * 0.95, 8.0)), Vector((0, tip_y, 14.3))
    axis = (tip - base).normalized()
    up = Vector((1, 0, 0)).cross(axis).normalized()
    n = 11

    def corner(i, t):
        w = 0.36 * (1 - 0.55 * abs(2 * t - 0.7)) if t > 0.12 else 0.30 * t / 0.12 + 0.06
        sx, su = ((1, 1), (-1, 1), (-1, -1), (1, -1))[i % 4]
        return base.lerp(tip, t) + Vector((sx * max(w, 0.13), 0, 0)) + up * su * max(w, 0.13)
    for i in range(4):
        for k in range(n):
            p.append(bar3(corner(i, k / n), corner(i, (k + 1) / n), 0.075, 0.075, BUFF, 0.0))
            a, b = (i, i + 1) if k % 2 else (i + 1, i)
            p.append(bar3(corner(a, k / n), corner(b, (k + 1) / n), 0.034, 0.034, RUST if (k + i) % 5 == 0 else BUFF, 0.0))
    p.append(cylinder(0.30, 0.16, tip, (0, pi / 2, 0), RUST, 18, bevel=0.01))
    for s in (-1, 1):
        p.append(bar3((s * 0.16, gy + 0.62, 10.6), tip + Vector((s * 0.10, 0, 0.18)), 0.022, 0.022, IRON, 0.0))
    hook = Vector((0, tip_y + d * 0.30, 10.0))
    for s in (-1, 1):
        p.append(bar3((s * 0.07, tip.y + d * 0.30, tip.z), hook + Vector((s * 0.07, 0, 0.2)), 0.02, 0.02, IRON, 0.0))
    p.append(box((0.30, 0.34, 0.55), hook, mat_name=RUST, bevel=0.06, segs=2))
    p.append(tube([hook + Vector(q) for q in ((0, 0, -0.25), (0, 0, -0.42), (0, 0.15, -0.60), (0, 0.02, -0.76), (0, -0.16, -0.64))], 0.045, RUST, 5, 8, 0.02))


def deck_gear(p):
    for y0, y1 in ((1.2, 9.4), (-7.0, 0.2)):
        c, l = (y0 + y1) / 2, y1 - y0
        for s in (-1, 1):
            p.append(box((0.12, l + 0.24, 0.46), (s * 3.28, c, 5.20), mat_name=DECK, bevel=0.012, segs=1))
        for y in (y0 - 0.06, y1 + 0.06):
            p.append(box((6.68, 0.12, 0.46), (0, y, 5.20), mat_name=DECK, bevel=0.012, segs=1))
        n = 6
        for k in range(n):
            p.append(box((6.36, l / n - 0.03, 0.14), (0, y0 + l * (k + 0.5) / n, 5.325), mat_name=DECK, bevel=0.02, segs=1))
    p.append(box((9.3, 26.0, 0.04), (0, 2.0, 4.995), mat_name=DECK, bevel=0.0))
    # Baranes: segueixen la borda, amb un tram arrencat damunt la bretxa.
    for s in (-1, 1):
        ys = [-12.6, -10.0, -7.0, -4.0, -1.0, 1.4, 4.4, 7.0, 10.0, 12.6, 15.0, 18.0, 22.4]
        rail(p, [(s * (half(y, 5.0) - 0.16), y, deck(y) + 0.14) for y in ys], 1.0, 1.5, broken=(4, 5) if s < 0 else ())
    p.append(tube([(-4.85, -1.0, 6.1), (-5.05, -0.2, 6.0), (-5.5, 0.6, 5.3), (-5.7, 0.9, 4.5)], 0.026, WHITE, 5, 7))
    # Castell de proa: molinet, bites i pal.
    top = deck(-17.0)
    p.append(box((6.0, 8.2, 0.05), (0, -15.6, top - 0.03), mat_name=DECK, bevel=0.0))
    for x in (-0.95, 0.95):
        p.append(cylinder(0.38, 0.50, (x, -16.2, top + 0.52), (0, pi / 2, 0), RUST, 18, bevel=0.03))
        p.append(box((0.12, 0.9, 0.95), (x * 0.55, -16.2, top + 0.45), mat_name=BUFF, bevel=0.03, segs=1))
    p.append(cylinder(0.12, 2.9, (0, -16.2, top + 0.52), (0, pi / 2, 0), IRON, 12))
    for y in (-14.6, -8.6, 13.0):
        for s in (-1, 1):
            for o in (-0.30, 0.30):
                p.append(lathe([(0, 0), (0.15, 0), (0.13, 0.05), (0.12, 0.42), (0.18, 0.46), (0.17, 0.53), (0, 0.55)], mat_name=RUST, segments=12, loc=(s * (half(y, 5) - 0.75), y + o, deck(y) + 0.02)))
    p.append(lathe([(0, 0), (0.20, 0), (0.15, 3.4), (0.09, 7.3), (0, 7.3)], mat_name=BUFF, segments=14, loc=(0, -19.3, deck(-19.3) - 0.1)))
    p.append(bar3((-1.3, -19.3, 11.2), (1.3, -19.3, 11.2), 0.09, 0.09, BUFF, 0.01))
    p.append(box((0.24, 0.24, 0.30), (0, -19.3, 13.5), mat_name=WHITE, bevel=0.04))
    for b in ((0, -22.2, 7.2), (-3.0, -14.4, 6.2), (3.0, -14.4, 6.2)):
        p.append(bar3((0, -19.3, 13.1), b, 0.02, 0.02, IRON, 0.0))
    # Restes a coberta: planxa caiguda, cable i un escalonat.
    p.append(box((2.4, 1.1, 0.03), (2.2, 10.6, 5.10), (0.03, 0.05, 0.4), HULL, 0.0))
    p.append(tube([(1.0, -8.2, 5.05), (2.4, -8.6, 5.05), (3.1, -8.0, 5.06), (2.0, -7.7, 5.05), (1.2, -8.4, 5.08)], 0.04, IRON, 6, 6))


def ship():
    p = building()
    hull(p)
    for s in (-1, 1):
        anchor(p, s)
    # Quilles de balanç, timó i hèlix mig enterrats.
    p.append(loft([[(-0.09, y, z), (0.09, y, z), (0.07, y + 1.5, z), (-0.07, y + 1.5, z)] for y, z in ((21.6, -1.95), (21.9, 0.6))], "Timó", RED))
    # Ulls de bou de popa.
    for s in (-1, 1):
        for k in range(3):
            y = 14.4 + k * 2.0
            porthole(p, s * (half(y, 4.1) + 0.005), y, 4.1, "x", s, 0.15)
        # Escut antifrec: verduc horitzontal reblat.
        for a, b in ((-7.6, 1.0), (1.0, 9.0), (9.0, 14.0)):
            p.append(bar3((s * 5.045, a, 4.70), (s * 5.045, b, 4.70), 0.09, 0.10, RUST if a == 1.0 and s < 0 else HULL, 0.02))
    house(p)
    crane(p, 11.4, 4.2)
    crane(p, -11.0, -17.6)
    deck_gear(p)
    chain(p, (-half(-16.5, 4.3) - 0.2, along(-16.5, 4.3), 3.1), (-5.4, -19.2, -0.75), 0.25, 34)
    _ = radians, sphere
    return finish(p, "PB_CSCLEuropa")


ASSETS = {"PB_CSCLEuropa": ship}
