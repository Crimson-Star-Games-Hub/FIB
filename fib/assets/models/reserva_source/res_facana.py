"""Façana: aparadors, tendals, balcons, finestres, reixes i pavès (obra, escales i teulada a `res_facana_b.py`).

Les peces de paret s'enganxen al pla y = 0 i surten cap a -Y.
"""
from math import cos, pi, radians, sin, tau
from random import Random

from furn_lib import L, box, carton, cushion, cyl, group, pipe, ring, sheet, turn
from pilot_car import loft
from res_obra_lib import (add, blob, circle, frame, leaves, plan, poly, prof, ringed, rod, scroll_s, screw, shard, slab, spear, strap, wavy, wires)

FAMILY = "arquitectura"
IRON, RUST, BRASS, STEEL = "MAT_FnIron", "MAT_FnRust", "MAT_FnBrass", "MAT_FnSteel"
PANE, WHITE, GREY, CONC = "MAT_RvGlassPane", "MAT_RvWoodWhite", "MAT_RvWoodGrey", "MAT_RvConcrete"
TILE, LIME, DARK = "MAT_FnTerracotta", "MAT_RvPlasterWhite", "MAT_FnShadow"


# --- Aparadors --------------------------------------------------------------------

def _shop_body(paint, glass=True):
    """Caixa d'aparador de fusta de 3 m amb sòcol de plafons, pilastres i fris."""
    D, W, z0, z1 = 0.58, 3.0, 0.62, 2.36
    plan([(-1.44, -0.002), (1.44, -0.002), (1.44, -D + 0.03), (-1.44, -D + 0.03)], 0.004, 0.10, "MAT_RvMarbleGreen")
    slab((2.84, D - 0.06, z0 - 0.09), (0, -(D - 0.06) / 2 - 0.004, 0.09 + (z0 - 0.09) / 2), paint, 0.004)
    for k in range(3):
        x = (-0.93, 0.0, 0.93)[k]
        frame(0.86, 0.40, 0.045, -D + 0.015, -D + 0.05, paint, (x, 0.345), 0, 0.006)
        poly([(x - 0.27, 0.23), (x + 0.27, 0.23), (x + 0.27, 0.46), (x - 0.27, 0.46)], -D + 0.030, -D + 0.05, paint, 0.007)
    prof([(-0.003, z0 - 0.01), (-0.003, z0 + 0.035), (-D - 0.01, z0 + 0.035), (-D - 0.045, z0 + 0.015), (-D - 0.045, z0 - 0.01), (-D, z0 - 0.025)], -1.46, 1.46, paint)
    # Fons i laterals tancats per dins
    slab((2.86, 0.02, z1 - z0 + 0.014), (0, -0.016, (z0 + z1) / 2), "MAT_FnVelvetGold", 0.0)
    for s in (-1, 1):
        box((0.13, 0.13, z1 - z0 - 0.02), (s * 1.41, -D + 0.055, (z0 + z1) / 2 + 0.02), paint, 0.008)
        for k in (-1, 0, 1):
            slab((0.018, 0.014, z1 - z0 - 0.42), (s * 1.41 + k * 0.032, -D - 0.010, (z0 + z1) / 2), paint, 0.003)
        slab((0.16, 0.16, 0.10), (s * 1.41, -D + 0.055, z0 + 0.085), paint, 0.008)
        slab((0.16, 0.16, 0.08), (s * 1.41, -D + 0.055, z1 - 0.05), paint, 0.008)
        slab((0.05, 0.06, z1 - z0), (s * 1.44, -0.040, (z0 + z1) / 2), paint, 0.004)
        if glass:
            slab((0.006, D - 0.16, z1 - z0 + 0.010), (s * 1.44, -D / 2 + 0.01, (z0 + z1) / 2), PANE, 0.0)
    for x in (-0.46, 0.46):
        slab((0.045, 0.06, z1 - z0), (x, -D + 0.05, (z0 + z1) / 2), paint, 0.006)
    slab((2.72, 0.055, 0.04), (0, -D + 0.05, 1.93), paint, 0.005)
    # Fris buit i cornisa
    slab((2.94, D - 0.02, 0.42), (0, -(D - 0.02) / 2 - 0.004, z1 + 0.21), paint, 0.004)
    frame(2.70, 0.33, 0.028, -D - 0.012, -D + 0.03, BRASS, (0, z1 + 0.20), 0, 0.005)
    prof([(-0.003, z1 + 0.415), (-D + 0.01, z1 + 0.415), (-D - 0.03, z1 + 0.44), (-D - 0.05, z1 + 0.48), (-D - 0.11, z1 + 0.50), (-D - 0.11, z1 + 0.535), (-0.003, z1 + 0.60)], -1.55, 1.55, paint)
    for s in (-1, 1):
        prof([(-D - 0.10, z1 + 0.40), (-D - 0.095, z1 + 0.30), (-D - 0.04, z1 + 0.20), (-D - 0.025, z1 + 0.06), (-D + 0.02, z1 + 0.02), (-D + 0.02, z1 + 0.42)], s * 1.41 - 0.055, s * 1.41 + 0.055, paint, 0.006)
    return D, z0, z1


def _bust(x, y, z, mat, lean=0.0):
    """Maniquí de cosir amb peu tornejat."""
    with group((x, y, z), (0, lean, 0)):
        turn([(0.11, 0), (0.11, 0.015), (0.03, 0.035), (0.018, 0.06), (0.026, 0.12), (0.016, 0.18), (0.016, 0.30)], "MAT_FnWalnut", segs=16)
        rings = []
        for h, a, b, o in ((0.27, 0.115, 0.080, 0.0), (0.31, 0.150, 0.105, 0.0), (0.37, 0.158, 0.110, 0.0), (0.45, 0.128, 0.088, 0.0), (0.50, 0.112, 0.078, 0.0), (0.58, 0.130, 0.095, -0.010),
                           (0.65, 0.148, 0.115, -0.018), (0.72, 0.158, 0.098, -0.008), (0.78, 0.165, 0.075, 0.0), (0.815, 0.115, 0.060, 0.0), (0.835, 0.055, 0.048, 0.0), (0.89, 0.048, 0.044, -0.004)):
            rings.append([(a * cos(tau * i / 20), o + b * sin(tau * i / 20), h) for i in range(20)])
        obj = loft(rings, "Bust", mat)
        L._shade(obj, 80.0)
        add(obj)
        turn([(0.05, 0), (0.05, 0.012), (0.02, 0.03), (0.024, 0.05), (0, 0.065)], "MAT_FnWalnut", (0, -0.004, 0.888), segs=14)


def _hatstand(x, y, z, h, mat):
    turn([(0.075, 0), (0.07, 0.012), (0.012, 0.03), (0.010, h - 0.02), (0.05, h - 0.004), (0.05, h), (0, h)], BRASS, (x, y, z), segs=14)
    turn([(0.165, 0), (0.172, 0.008), (0.155, 0.013), (0.10, 0.010), (0.098, 0.075), (0.085, 0.115), (0.045, 0.108), (0, 0.112)], mat, (x, y, z + h - 0.004), (0.10, 0.06, 0), segs=24)
    ring(0.0995, 0.008, (x, y, z + h + 0.022), "MAT_RvVelvetBlack", (0.10, 0.06, 0), 24, 6)


def _display(tidy=True):
    z = 0.655
    if tidy:
        for x, w, h in ((-0.92, 0.42, 0.20), (0.92, 0.50, 0.12), (0.62, 0.22, 0.32)):
            box((w, 0.28, h), (x, -0.24, z + h / 2 - 0.004), "MAT_FnLacquer", 0.008)
        _bust(-0.92, -0.25, z + 0.195, "MAT_FnLinen")
        _bust(0.10, -0.27, z - 0.002, "MAT_FnVelvetRed")
        _hatstand(0.62, -0.25, z + 0.314, 0.22, "MAT_FnFeltGreen")
        _hatstand(1.05, -0.25, z + 0.114, 0.36, "MAT_RvTweedBrown")
        _hatstand(-0.34, -0.22, z - 0.002, 0.30, "MAT_FnFeltRed")
    else:
        _bust(0.55, -0.27, z + 0.03, "MAT_FnLinen", 0.22)
        with group((-0.62, -0.30, z + 0.10), (0, 1.52, 0.35)):
            box((0.20, 0.24, 0.40), (0, 0, 0.0), "MAT_FnLacquer", 0.008)


def _panes(D, z0, z1):
    for x0, x1 in ((-1.35, -0.46), (-0.46, 0.46), (0.46, 1.35)):
        slab((x1 - x0, 0.007, z1 - z0 + 0.010), ((x0 + x1) / 2, -D + 0.05, (z0 + z1) / 2), PANE, 0.0)


def shop_window():
    D, z0, z1 = _shop_body("MAT_RvWoodGreen")
    _panes(D, z0, z1)
    _display()


def _jagged(x0, x1, z0, z1, seed):
    """Vidres que queden clavats al marc després del cop."""
    rng = Random(seed)
    out = []
    n = 5
    for i in range(n):
        a, b = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n
        out.append([(a, z0), (b, z0), (a + (b - a) * rng.uniform(0.2, 0.8), z0 + rng.uniform(0.08, 0.34))])
    for x, s in ((x0, 1), (x1, -1)):
        for i in range(3):
            a, b = z0 + (z1 - z0) * i / 3, z0 + (z1 - z0) * (i + 1) / 3
            out.append([(x, a + 0.05), (x + s * rng.uniform(0.06, 0.26), a + (b - a) * rng.uniform(0.3, 0.9)), (x, b)])
    m = (x0 + x1) / 2
    out.append([(x0 + 0.02, z1), (m, z1), (m - 0.10, z1 - 0.28), (x0 + 0.20, z1 - 0.15)])
    return out


def shop_window_broken():
    D, z0, z1 = _shop_body("MAT_RvWoodBlue", False)
    y = -D + 0.05
    for i, (x0, x1) in enumerate(((-1.35, -0.46), (0.46, 1.35))):
        for k, pts in enumerate(_jagged(x0 + 0.01, x1 - 0.01, z0 + 0.03, 1.92, 4 + i)):
            shard(pts, y + 0.0006 * k, PANE)
        slab((x1 - x0, 0.007, 0.43), ((x0 + x1) / 2, y, 2.15), PANE, 0.0)
    slab((0.92, 0.007, 0.43), (0, y, 2.15), PANE, 0.0)
    shard([(-0.44, 0.66), (0.42, 0.66), (0.42, 1.30), (0.16, 0.98), (-0.10, 1.12), (-0.44, 1.75)], y, PANE)
    _display(False)
    rng = Random(3)
    for i in range(34):
        inside = i < 12
        x, yy = rng.uniform(-1.2, 1.2), -rng.uniform(0.12, 0.42) if inside else -D - 0.05 - abs(rng.gauss(0, 0.22))
        s, a = rng.uniform(0.03, 0.12), rng.uniform(0, tau)
        plan([(x + s * cos(a), yy + s * sin(a)), (x + s * 0.7 * cos(a + 2.0), yy + s * 0.7 * sin(a + 2.0)), (x + s * 0.8 * cos(a + 3.9), yy + s * 0.8 * sin(a + 3.9))],
             (0.657 if inside else 0.001) + 0.0004 * i, (0.663 if inside else 0.007) + 0.0004 * i, PANE)
    # Llistó despenjat del fris
    with group((0.95, -D - 0.075, 2.30), (0, 0.55, 0)):
        slab((0.95, 0.03, 0.06), (0, 0, 0), "MAT_RvWoodBlue", 0.005)


def shop_window_boarded():
    D, z0, z1 = _shop_body("MAT_RvWoodRed", False)
    y = -D + 0.05
    for i, (x0, x1) in enumerate(((-1.35, -0.46), (0.46, 1.35))):
        for k, pts in enumerate(_jagged(x0 + 0.01, x1 - 0.01, z0 + 0.03, 1.92, 14 + i)):
            shard(pts, y + 0.0006 * k, PANE)
    rng = Random(12)
    f = -D - 0.062
    slab((1.22, 0.018, 1.24), (-0.80, f, 1.33), "MAT_RvPlywood", 0.003, (0, radians(-1.5), 0))
    for sx in (-1, 0, 1):
        for sz in (-1, 1):
            screw(-0.80 + sx * 0.55, f - 0.008, 1.33 + sz * 0.57, RUST, 0.011)
    wavy(0.92, 1.42, (0.18, f - 0.032, 0.67), "MAT_FnRust", 11, 0.011, (0, radians(2), 0), 0.0025, 0.018, 3)
    for i, (z, w, a) in enumerate(((0.84, 1.50, 2), (1.10, 1.36, -3), (1.41, 1.46, 1.5), (1.68, 1.30, -1), (1.97, 1.55, 4))):
        yy = f - 0.052 - 0.026 * (i % 2)
        ww = rng.uniform(0.13, 0.19)
        poly([(0.85 - w / 2, z - ww / 2), (0.85 + w / 2 - 0.05, z - ww / 2), (0.85 + w / 2, z - ww * 0.1), (0.85 + w / 2 - 0.03, z + ww / 2), (0.85 - w / 2 + 0.03, z + ww / 2)], yy - 0.012, yy + 0.012, GREY if i % 2 else "MAT_FnPine", 0.003)
        for sx in (-1, 1):
            for k in (-1, 1):
                screw(0.85 + sx * w * 0.42, yy - 0.011, z + k * 0.035, RUST, 0.008, 0.005)
    slab((2.55, 0.030, 0.15), (-0.12, f - 0.118, 1.55), GREY, 0.004, (0, radians(-14), 0))


# --- Marquesines i tendals ----------------------------------------------------------

def glass_marquee():
    """Marquesina en ventall; z = 0 és la trobada amb la paret, i la vora queda a -0,30."""
    W, D, drop, n = 2.8, 1.35, 0.26, 7

    def at(t, r):
        a = -pi / 2 + (t - 0.5) * pi
        k = 1.0 - 0.20 * (1 - abs(2 * t - 1)) ** 2 * 0
        return (W / 2 * r * sin((t - 0.5) * pi) * (0.35 + 0.65 * r) if False else W / 2 * sin((t - 0.5) * pi) * (0.55 + 0.45 * r), -0.05 - (D - 0.05) * r * (0.30 + 0.70 * cos((t - 0.5) * pi)), -drop * r)
    prof([(-0.002, -0.05), (-0.06, -0.05), (-0.075, 0.0), (-0.05, 0.05), (-0.002, 0.07)], -W / 2 - 0.06, W / 2 + 0.06, "MAT_RvPaintForest", 0.004)
    for i in range(n):
        a, b = i / n, (i + 1) / n
        sheet(lambda u, v, a=a, b=b: tuple(p - (0.0 if k < 2 else 0.004) for k, p in enumerate(at(a + (b - a) * (0.012 + 0.976 * u), 0.02 + 0.96 * v))), 3, 3, 0.007, "MAT_RvGlassMilk" if i % 2 else PANE)
    for i in range(n + 1):
        t = i / n
        p = [at(t, r / 4) for r in range(5)]
        for q0, q1 in zip(p[:-1], p[1:]):
            rod((q0[0], q0[1], q0[2] - 0.020), (q1[0], q1[1], q1[2] - 0.020), 0.018, "MAT_RvPaintForest", 0.034)
        e = at(t, 1.0)
        turn([(0, -0.09), (0.012, -0.07), (0.022, -0.045), (0.010, -0.022), (0.016, 0), (0, 0.01)], BRASS, (e[0], e[1], e[2] - 0.035), segs=10)
    m = 42
    edge = [at(i / m, 1.0) for i in range(m + 1)]
    mid = [at(i / m, 0.52) for i in range(m + 1)]
    pipe([(q[0], q[1], q[2] - 0.01) for q in edge], 0.018, "MAT_RvPaintForest", 0, 8, 1)
    pipe([(q[0], q[1], q[2] - 0.022) for q in mid], 0.009, "MAT_RvPaintForest", 0, 6, 1)
    # Serrell de vidre lletós amb ondes
    bmz = [0.085 + 0.030 * abs(sin(pi * i / 3)) for i in range(m + 1)]
    sheet(lambda u, v: (edge[round(u * m)][0], edge[round(u * m)][1] - 0.002, edge[round(u * m)][2] - 0.024 - bmz[round(u * m)] * v), m, 1, 0.006, "MAT_RvGlassMilk")
    for s in (-1, 1):
        x = s * W * 0.33
        with group((x, 0, 0), (0, 0, pi / 2)):
            # En aquest grup, -X local mira cap enfora de la paret
            strap([(-0.02 - 0.88 * sin(pi / 2 * i / 12), -0.95 + 0.80 * (1 - cos(pi / 2 * i / 12)) ** 0.8) for i in range(13)], 0.030, 0.016, IRON)
            scroll_s(-0.05, -0.80, -0.05, -0.20, 0.10, IRON, 0.022, 0.009, 0, 1, 16)
            strap(circle(-0.42, -0.36, 0.13, 20), 0.022, 0.009, IRON, 0, True)
            strap(circle(-0.62, -0.25, 0.07, 16), 0.022, 0.009, IRON, 0, True)
            rod((-0.024, 0, -1.02), (-0.024, 0, -0.03), 0.034, IRON, 0.034)
        for z in (-0.95, -0.55):
            slab((0.09, 0.012, 0.09), (x, -0.006, z), IRON, 0.003)
        rod((x, -0.01, 0.50), (x * 0.92, -0.98, -0.18), 0.014, IRON)
        turn([(0.05, 0), (0.045, 0.015), (0.02, 0.03), (0, 0.035)], IRON, (x, -0.001, 0.50), (pi / 2, 0, 0), segs=14)


def _awning(torn=False):
    """Tendal de lona ratllada; z = 0 és el corró de dalt i la vora cau fins a -0,95."""
    W, n, D, drop = 3.0, 15, 1.25, 0.62
    sw = W / n
    rng = Random(5)

    def surf(x, v):
        sag = 0.035 * sin(pi * v) * (0.6 + 0.4 * cos(tau * x / W * 2))
        return (x, -0.10 - (D - 0.10) * v, -0.02 - drop * v - sag)
    gone = {3: 0.45, 4: 0.20, 5: 0.62, 9: 0.80, 11: 0.35, 12: 0.55} if torn else {}
    for i in range(n):
        x0, mat = -W / 2 + sw * i, "MAT_RvCanvasRed" if i % 2 == 0 else "MAT_RvCanvasSand"
        end = gone.get(i, 1.0)
        rag = [rng.uniform(-0.05, 0.05) for _ in range(5)]

        def fn(u, v, x0=x0, end=end, rag=rag, i=i):
            k = v * (end + (rag[round(u * 4)] if end < 1 and v == 1 else 0.0))
            x, y, z = surf(x0 + sw * u, k)
            if end < 1 and v > 0.6:
                z -= 0.28 * (v - 0.6) ** 1.3 * (1 + 0.4 * sin(i * 3 + u * 5))
                y += 0.05 * (v - 0.6) * sin(i * 2 + u * 4)
            return (x, y, z)
        sheet(fn, 4, 7, 0.004, mat)
        if end == 1.0:
            # Faldó ondat de davant
            hang = 1.35 if torn and i in (6, 7) else 1.0
            sheet(lambda u, v, x0=x0, hang=hang: (x0 + sw * u, -D - 0.006 - 0.02 * v * sin(u * pi + i), -0.02 - drop - 0.012 - (0.15 + 0.055 * sin(pi * u)) * v * hang), 6, 2, 0.004, mat)
    if torn:
        # Esquinç que penja de la barra
        for x0, w, h, m in ((-0.62, 0.17, 0.62, "MAT_RvCanvasRed"), (0.82, 0.15, 0.45, "MAT_RvCanvasSand")):
            sheet(lambda u, v, x0=x0, w=w, h=h: (x0 + w * (u - 0.5) * (1 - 0.55 * v) + 0.05 * sin(3 * v), -D + 0.02 + 0.06 * sin(4 * v + 2 * u), -0.02 - drop - h * v * (1 + 0.12 * sin(9 * u))), 4, 7, 0.004, m)
    cyl(0.042, W + 0.06, (0, -0.09, 0.0), GREY, (0, pi / 2, 0), 16)
    pipe([(-W / 2 - 0.02, -D, -0.032 - drop), (W / 2 + 0.02, -D, -0.032 - drop)], 0.016, IRON, 0, 10, 1)
    prof([(-0.002, 0.05), (-0.002, 0.075), (-0.17, 0.045), (-0.17, 0.028)], -W / 2 - 0.08, W / 2 + 0.08, "MAT_RvPaintForest", 0.003)
    for x in (-W / 2 - 0.045, 0.0, W / 2 + 0.045):
        slab((0.05, 0.10, 0.12), (x, -0.052, -0.005), IRON, 0.005)
    for s in (-1, 1):
        x = s * (W / 2 + 0.045)
        a, m, b = (x, -0.03, -0.95), (x, -0.72, -0.86 + (0.02 if s > 0 else 0)), (x, -D, -0.036 - drop)
        rod(a, m, 0.022, IRON, 0.030)
        rod((x - s * 0.02, m[1], m[2]), (x - s * 0.02, b[1], b[2]), 0.018, IRON, 0.030)
        cyl(0.024, 0.06, (x - s * 0.008, m[1], m[2]), BRASS, (0, pi / 2, 0), 12, 0.003)
        slab((0.06, 0.03, 0.20), (x, -0.016, -0.95), IRON, 0.004)
    pipe([(W / 2 + 0.045, -0.10, -0.02), (W / 2 + 0.10, -0.12, -0.10), (W / 2 + 0.10, -0.12, -0.62), (W / 2 + 0.10, -0.16, -0.70)], 0.007, IRON, 0.03, 8, 3)


# --- Balcó i mirador ------------------------------------------------------------------

def _pot(x, y, z, r, seed, flower="MAT_RvFlowerRed", hang=0.0):
    turn([(r * 0.68, 0), (r * 0.95, r * 1.45), (r * 1.08, r * 1.45), (r * 1.08, r * 1.75), (r * 0.95, r * 1.75), (r * 0.90, r * 1.50), (0, r * 1.48)], TILE, (x, y, z), segs=16)
    leaves((x, y, z + r * 2.1), (r * 1.7, r * 1.6, r * 1.8), 46, "MAT_RvLeafGreen", seed, r * 0.95)
    leaves((x, y, z + r * 2.8), (r * 1.6, r * 1.5, r * 1.7), 20, flower, seed + 50, r * 0.55)
    if hang:
        leaves((x, y - r * 1.2, z + r * 1.0 - hang / 2), (r * 1.1, r * 0.7, hang * 0.6), 44, "MAT_RvLeafYoung", seed + 9, r * 0.8, 0.8)


def balcony_plants():
    """Balcó de ferro sobre llosa motllurada; z = 0 és el terra del balcó."""
    W, D = 2.2, 0.80
    prof([(-0.002, -0.003), (-D, -0.003), (-D - 0.015, -0.02), (-D - 0.015, -0.06), (-D + 0.03, -0.085), (-D + 0.05, -0.13), (-D + 0.14, -0.15), (-0.002, -0.15)], -W / 2, W / 2, LIME)
    slab((W - 0.06, D - 0.04, 0.012), (0, -D / 2, 0.001), TILE, 0.0)
    for s in (-1, 1):
        prof([(-0.002, -0.147), (-0.62, -0.147), (-0.63, -0.21), (-0.50, -0.25), (-0.36, -0.26), (-0.25, -0.33), (-0.17, -0.45), (-0.10, -0.50), (-0.002, -0.52)], s * 0.80 - 0.08, s * 0.80 + 0.08, LIME, 0.012)
        for z, k in ((-0.20, 0.03),):
            cyl(0.045, 0.175, (s * 0.80, -0.575, z), LIME, (0, pi / 2, 0), 16)
    x1, y1 = W / 2 - 0.05, -D + 0.04
    sides = (((-x1, -0.02), (-x1, y1), 5), ((-x1, y1), (x1, y1), 15), ((x1, y1), (x1, -0.02), 5))
    for a, b, n in sides:
        for z, t in ((0.08, 0.018), (0.92, 0.014)):
            rod((a[0], a[1], z), (b[0], b[1], z), t, IRON, 0.026)
        rod((a[0], a[1], 1.03), (b[0], b[1], 1.03), 0.040, IRON, 0.018) if a[0] != b[0] else rod((a[0], a[1], 1.03), (b[0], b[1], 1.03), 0.040, IRON, 0.018)
        for i in range(1, n):
            t = i / n
            x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
            rod((x, y, 0.08), (x, y, 1.03), 0.013, IRON)
            if n > 6 and i % 2 == 1:
                turn([(0.006, -0.05), (0.018, -0.02), (0.012, 0), (0.018, 0.02), (0.006, 0.05)], IRON, (x, y, 0.52), segs=8)
            if n > 6:
                strap(circle(x - W / n / 2, 0.975, 0.040, 12), 0.010, 0.006, IRON, y, True)
    for s in (-1, 1):
        rod((s * x1, y1, 0.0), (s * x1, y1, 1.05), 0.030, IRON)
        turn([(0.026, 0), (0.012, 0.015), (0.034, 0.045), (0.030, 0.075), (0, 0.09)], BRASS, (s * x1, y1, 1.045), segs=14)
    for x, seed, fl, hg in ((-0.78, 1, "MAT_RvFlowerRed", 0.34), (-0.42, 2, "MAT_RvFlowerPink", 0.0), (0.35, 3, "MAT_RvFlowerRed", 0.42), (0.74, 4, "MAT_RvFlowerRed", 0.20)):
        z = 0.66
        ring(0.105, 0.006, (x, y1 - 0.125, z + 0.14), IRON, a=16, b=5)
        rod((x, y1, z + 0.14), (x, y1 - 0.03, z + 0.14), 0.010, IRON)
        _pot(x, y1 - 0.125, z, 0.092, seed, fl, hg)
    _pot(-0.86, -0.22, 0.006, 0.145, 11, "MAT_RvFlowerPink")
    turn([(0.10, 0), (0.15, 0.10), (0.155, 0.20), (0.12, 0.27), (0.135, 0.30), (0.12, 0.30), (0.10, 0.26), (0, 0.255)], "MAT_FnGlaze", (0.86, -0.25, 0.006), segs=20)
    pipe([(0.86, -0.25, 0.25), (0.84, -0.26, 0.45), (0.88, -0.24, 0.62)], 0.014, "MAT_FnBark", 0.1, 7, 3)
    leaves((0.87, -0.25, 0.80), (0.24, 0.20, 0.26), 80, "MAT_RvLeafOlive", 21, 0.10)


def _sash(w, h, bar, x, z, y, mat, cols=1, rows=2):
    frame(w, h, bar, y - 0.02, y + 0.02, mat, (x, z), 0, 0.004)
    slab((w - bar * 0.8, 0.005, h - bar * 0.8), (x, y + 0.004, z), PANE, 0.0)
    for i in range(1, cols):
        slab((0.022, 0.028, h - bar), (x - w / 2 + w * i / cols, y, z), mat, 0.0)
    for i in range(1, rows):
        slab((w - bar, 0.026, 0.022), (x, y, z - h / 2 + h * i / rows), mat, 0.0)


def mirador():
    """Mirador de fusta tancat; z = 0 és el terra (la mènsula baixa fins a -0,55)."""
    W, D, H, wood = 2.1, 0.75, 2.62, WHITE
    x1, y1 = W / 2 - 0.05, -D + 0.05
    # Mènsula esglaonada
    for i, (k, z0, z1) in enumerate(((1.0, -0.12, 0.0), (0.93, -0.22, -0.117), (0.78, -0.33, -0.217), (0.58, -0.44, -0.327), (0.34, -0.55, -0.437))):
        w = W / 2 * (0.55 + 0.45 * k)
        plan([(-w, -0.002), (w, -0.002), (w, -D * k), (-w, -D * k)], z0, z1, LIME, 0.012)
    # Muntants de cantonada i travessers
    for s in (-1, 1):
        for y in (y1, -0.045):
            slab((0.09, 0.09, H - 0.02), (s * x1, y, H / 2), wood, 0.008)
    levels = (0.05, 0.86, 2.08, H - 0.05)
    for z in levels:
        slab((W - 0.16, 0.075, 0.085), (0, y1, z), wood, 0.006)
        for s in (-1, 1):
            slab((0.075, D - 0.14, 0.085), (s * x1, -D / 2 + 0.005, z), wood, 0.006)
    fw = (W - 0.19) / 3
    for i in range(3):
        x = -fw + fw * i
        if i:
            slab((0.06, 0.075, H - 0.08), (x - fw / 2, y1 + 0.002, H / 2), wood, 0.005)
        slab((fw - 0.05, 0.022, 0.72), (x, y1 + 0.012, 0.455), wood, 0.0)
        frame(fw - 0.12, 0.62, 0.03, y1 - 0.022, y1 + 0.01, wood, (x, 0.455), 0, 0.004)
        poly([(x - 0.13, 0.455), (x, 0.24), (x + 0.13, 0.455), (x, 0.67)], y1 - 0.014, y1 + 0.01, wood, 0.005)
        if i == 2:
            with group((x + fw / 2 - 0.04, y1, 0), (0, 0, radians(38))):
                _sash(fw - 0.07, 1.12, 0.05, -(fw - 0.07) / 2, 1.47, -0.02, wood, 1, 3)
        else:
            _sash(fw - 0.06, 1.13, 0.05, x, 1.47, y1, wood, 1, 3)
        _sash(fw - 0.06, 0.43, 0.04, x, 2.325, y1, wood, 3, 1)
    for s in (-1, 1):
        with group((s * x1, -D / 2, 0), (0, 0, s * pi / 2)):
            slab((D - 0.18, 0.022, 0.72), (0, 0.0, 0.455), wood, 0.0)
            frame(D - 0.24, 0.62, 0.03, -0.034, -0.008, wood, (0, 0.455), 0, 0.004)
            _sash(D - 0.19, 1.13, 0.05, 0, 1.47, 0, wood, 1, 3)
            _sash(D - 0.19, 0.43, 0.04, 0, 2.325, 0, wood, 2, 1)
    prof([(-0.002, H - 0.01), (-D + 0.01, H - 0.01), (-D - 0.03, H + 0.03), (-D - 0.04, H + 0.07), (-D - 0.11, H + 0.09), (-D - 0.11, H + 0.125), (-0.002, H + 0.27)], -W / 2 - 0.10, W / 2 + 0.10, wood)
    prof([(-0.002, H + 0.273), (-D - 0.13, H + 0.128), (-D - 0.13, H + 0.140), (-0.002, H + 0.285)], -W / 2 - 0.12, W / 2 + 0.12, "MAT_FnZinc")
    for i in range(13):
        slab((0.055, 0.035, 0.05), (-0.96 + 0.16 * i, -D - 0.012, H + 0.035), wood, 0.004)
    slab((W - 0.1, D - 0.08, 0.018), (0, -D / 2 + 0.01, 0.006), "MAT_FnPine", 0.0)
    sheet(lambda u, v: (-0.93 + 0.46 * u, y1 + 0.10 + 0.022 * sin(u * 26), 2.02 - 1.05 * v), 24, 3, 0.004, "MAT_FnCrochet")


# --- Finestres ----------------------------------------------------------------------------

def window_alicantina():
    """Finestra amb persiana alicantina de cordill, mig enrotllada i sobre l'ampit; z = 0 al centre."""
    w, h, wood = 1.10, 1.50, "MAT_RvWoodGreen"
    frame(w + 0.24, h + 0.24, 0.125, -0.050, -0.002, LIME, (0, 0), 0, 0.010)
    slab((w + 0.01, 0.010, h + 0.01), (0, -0.007, 0), DARK, 0.0)
    frame(w, h, 0.05, -0.060, -0.015, WHITE, (0, 0), 0, 0.004)
    for s in (-1, 1):
        _sash(w / 2 - 0.05, h - 0.10, 0.055, s * (w / 4 - 0.025), 0, -0.042, WHITE, 1, 3)
    slab((0.05, 0.02, h - 0.10), (0, -0.068, 0), WHITE, 0.004)
    prof([(-0.003, -h / 2 - 0.115), (-0.003, -h / 2 - 0.19), (-0.18, -h / 2 - 0.19), (-0.19, -h / 2 - 0.15), (-0.17, -h / 2 - 0.125)], -w / 2 - 0.18, w / 2 + 0.18, LIME, 0.006)
    # Lamel·les: baixen de la llinda i s'obren cap enfora sobre una vareta
    top, n, step = h / 2 + 0.06, 20, 0.052
    pts = []
    for i in range(n):
        t = i * step
        out = 0.085 + max(0.0, t - 0.42) * 0.42
        pts.append((out, top - t * (1.0 if t < 0.42 else 0.97)))
    for i, (o, z) in enumerate(pts):
        a = 0.0 if i < 8 else 0.40
        with group((0.0, -o, z), (-a, 0, 0.0)):
            prof([(0.006, -0.024), (-0.004, -0.024), (-0.010, 0.0), (-0.004, 0.024), (0.006, 0.024)], -w / 2 - 0.02, w / 2 + 0.02, wood)
    r0 = pts[-1]
    with group((0, -r0[0] - 0.012, r0[1] - 0.080)):
        prof([((0.026 + 0.0045 * i * 0.6) * cos(i * 0.62), (0.026 + 0.0045 * i * 0.6) * sin(i * 0.62)) for i in range(11)], -w / 2 - 0.02, w / 2 + 0.02, wood)
        cyl(0.052, w + 0.03, (0, 0, 0), wood, (0, pi / 2, 0), 14)
    for x in (-0.36, 0.36):
        wires([[(x, -0.098, top + 0.05)] + [(x, -o - 0.013, z) for o, z in pts] + [(x, -r0[0] - 0.070, r0[1] - 0.07), (x, -r0[0] - 0.02, r0[1] - 0.14)]], 0.004, "MAT_RvRope", 5)
    slab((w + 0.10, 0.075, 0.055), (0, -0.075, top + 0.045), wood, 0.006)
    pipe([(0.36, -r0[0] - 0.07, r0[1] - 0.10), (0.40, -r0[0] - 0.04, r0[1] - 0.25), (0.41, -r0[0] - 0.05, r0[1] - 0.42)], 0.004, "MAT_RvRope", 0.05, 6, 3)
    pipe([(-w / 2 - 0.06, -0.05, -0.16), (-w / 2 - 0.02, -r0[0] + 0.05, -0.16), (w / 2 + 0.02, -r0[0] + 0.05, -0.16), (w / 2 + 0.06, -0.05, -0.16)], 0.007, IRON, 0.05, 8, 3)


def window_round():
    """Ull de bou amb cercol de pedra i fulla basculant; z = 0 al centre."""
    n = 48
    ang = [tau * i / n for i in range(n)]

    def c(r):
        return [(r * cos(a), r * sin(a)) for a in ang]
    ringed([c(0.66), c(0.47)], -0.055, -0.002, "MAT_RvSandstone", (0, 0), 0.010)
    ringed([c(0.58), c(0.465)], -0.085, -0.05, "MAT_RvSandstone", (0, 0), 0.010)
    for i in range(4):
        with group((0, 0, 0), (0, pi / 2 * i, 0)):
            poly([(-0.085, 0.45), (0.085, 0.45), (0.115, 0.73), (-0.115, 0.73)], -0.115, -0.003, "MAT_RvSandstone", 0.012)
    turn([(0, 0), (0.48, 0), (0.48, 0.006), (0, 0.006)], DARK, (0, -0.001, 0), (pi / 2, 0, 0), segs=40)
    ringed([c(0.470), c(0.425)], -0.075, -0.012, "MAT_RvPaintForest", (0, 0), 0.004)
    with group((0, -0.052, 0), (radians(-5), 0, 0)):
        ringed([c(0.418), c(0.375)], -0.018, 0.018, "MAT_RvPaintForest", (0, 0), 0.004)
        turn([(0, 0), (0.385, 0), (0.385, 0.005), (0, 0.005)], PANE, (0, 0.002, 0), (pi / 2, 0, 0), segs=40)
        ringed([[(q[0], q[1]) for q in c(0.125)], c(0.105)], -0.014, 0.014, "MAT_RvPaintForest")
        for i in range(8):
            a = tau * (i + 0.5) / 8
            rod((0.115 * cos(a), 0, 0.115 * sin(a)), (0.385 * cos(a), 0, 0.385 * sin(a)), 0.016, "MAT_RvPaintForest", 0.026)
        slab((0.03, 0.04, 0.07), (0, -0.030, -0.395), BRASS, 0.005)
    for s in (-1, 1):
        cyl(0.018, 0.05, (s * 0.425, -0.050, 0), BRASS, (0, pi / 2, 0), 12, 0.003)


def window_industrial():
    """Finestral d'acer de quadres amb el tram central basculant i vidres trencats; z = 0 al centre."""
    w, h, cols, rows, paint = 2.6, 1.9, 7, 5, "MAT_RvPaintForest"
    frame(w, h, 0.05, -0.085, -0.004, paint, (0, 0), 0, 0.004)
    gw, gh = (w - 0.10) / cols, (h - 0.10) / rows
    vent = {(c, r) for c in (2, 3, 4) for r in (2, 3)}
    rng = Random(7)
    x0, z0 = -w / 2 + 0.05, -h / 2 + 0.05
    for i in range(1, cols):
        x = x0 + gw * i
        spans = [(z0, z0 + 2 * gh), (z0 + 4 * gh, -z0)] if i in (3, 4) else [(z0, -z0)]
        for a, b in spans:
            slab((0.016, 0.040, b - a), (x, -0.045, (a + b) / 2), paint, 0.0)
            slab((0.034, 0.008, b - a), (x, -0.028, (a + b) / 2), paint, 0.0)
    for j in range(1, rows):
        z = z0 + gh * j
        spans = [(x0, x0 + 2 * gw), (x0 + 5 * gw, -x0)] if j == 3 else [(x0, -x0)]
        for a, b in spans:
            slab((b - a, 0.037, 0.016), ((a + b) / 2, -0.045, z), paint, 0.0)
            slab((b - a, 0.006, 0.034), ((a + b) / 2, -0.0275, z), paint, 0.0)
    broken = {(0, 3): 1, (1, 1): 2, (5, 0): 3, (6, 3): 4, (5, 4): 5, (1, 4): 0}
    for c in range(cols):
        for r in range(rows):
            if (c, r) in vent:
                continue
            a, b, cc, d = x0 + gw * c + 0.006, x0 + gw * (c + 1) - 0.006, z0 + gh * r + 0.006, z0 + gh * (r + 1) - 0.006
            mode = broken.get((c, r))
            y = -0.040
            if mode is None:
                poly([(a, cc), (b, cc), (b, d), (a, d)], y - 0.002, y + 0.002, PANE if rng.random() < 0.8 else "MAT_RvGlassMilk")
            elif mode == 0:
                slab((gw - 0.01, 0.006, gh - 0.01), ((a + b) / 2, y, (cc + d) / 2), "MAT_RvPlywood", 0.0)
            else:
                poly([(a, cc), (b, cc), (b, cc + gh * 0.3), (a + gw * 0.62, cc + gh * 0.16), (a + gw * 0.40, cc + gh * 0.42), (a + gw * 0.2, cc + gh * 0.22), (a, d - 0.05 * mode)], y - 0.002, y + 0.002, PANE)
                if mode % 2:
                    poly([(b, d), (a + gw * 0.35, d), (b - gw * 0.18, d - gh * 0.24), (b, d - gh * 0.45)], y - 0.002, y + 0.002, PANE)
    # Tram basculant
    vx0, vz1 = x0 + 2 * gw, z0 + 4 * gh
    vw, vh = 3 * gw - 0.02, 2 * gh - 0.02
    with group((vx0 + 1.5 * gw, -0.050, vz1 - gh), (radians(28), 0, 0)):
        frame(vw, vh, 0.026, -0.018, 0.018, paint, (0, 0), 0, 0.002)
        for i in (1, 2):
            slab((0.016, 0.030, vh - 0.04), (-vw / 2 + vw * i / 3, 0, 0), paint, 0.0)
        slab((vw - 0.04, 0.026, 0.016), (0, 0, 0), paint, 0.0)
        slab((vw - 0.045, 0.004, vh - 0.045), (0, 0.002, 0), PANE, 0.0)
        slab((0.05, 0.03, 0.08), (0, 0.026, -vh / 2 + 0.03), RUST, 0.004)
    pipe([(vx0 + 1.5 * gw, -0.03, vz1 - gh * 1.75), (vx0 + 1.5 * gw, -0.016, z0 + 0.4 * gh)], 0.004, IRON, 0, 6, 1)
    slab((w + 0.12, 0.15, 0.06), (0, -0.077, -h / 2 - 0.028), CONC, 0.008)


def ceramic_lattice():
    """Mòdul de gelosia d'1,0 x 1,0 m; es repeteix en X i en Z. Base a z = 0."""
    n, s, d = 5, 0.20, 0.095
    for i in range(n):
        for j in range(n):
            cx, cz = -0.5 + s * (i + 0.5), s * (j + 0.5)
            frame(s - 0.004, s - 0.004, 0.013, -d / 2, d / 2, TILE, (cx, cz), 0, 0.002)
            for k in range(4):
                a = pi / 2 * k
                qx, qz = cx + cos(a + pi / 4) * (s / 2 - 0.006) * 2 ** 0.5, cz + sin(a + pi / 4) * (s / 2 - 0.006) * 2 ** 0.5
                strap(circle(qx, qz, s / 2 - 0.012, 8, a + pi, a + 1.5 * pi), d - 0.012, 0.013, TILE)
            strap([(cx + 0.028, cz), (cx, cz + 0.028), (cx - 0.028, cz), (cx, cz - 0.028)], d - 0.012, 0.011, TILE, 0, True)
    frame(1.0, 1.0, 0.004, -d / 2 + 0.012, d / 2 - 0.012, TILE, (0, 0.5))


def grille_andaluz():
    """Reixa volada de finestra amb teuladeta i peanya; z = 0 al centre del buit d'1,1 x 1,7 m."""
    from res_obra_lib import rooftile
    w, h, d = 1.30, 1.90, 0.27
    prof([(-0.002, -h / 2 - 0.20), (-0.10, -h / 2 - 0.20), (-0.16, -h / 2 - 0.13), (-0.27, -h / 2 - 0.09), (-0.33, -h / 2 - 0.06), (-0.33, -h / 2), (-0.002, -h / 2)], -w / 2 - 0.10, w / 2 + 0.10, LIME, 0.008)
    prof([(-0.002, h / 2), (-0.30, h / 2), (-0.33, h / 2 + 0.05), (-0.30, h / 2 + 0.08), (-0.002, h / 2 + 0.20)], -w / 2 - 0.08, w / 2 + 0.08, LIME, 0.006)
    for i in range(8):
        rooftile(0.37, 0.088, (-w / 2 - 0.005 + (w + 0.01) * i / 7, -0.185, h / 2 + 0.150), TILE, (0.40, 0, 0))
    x1 = w / 2 - 0.03
    zs = (-h / 2 + 0.10, -0.32, 0.30, h / 2 - 0.12)
    for z in zs:
        rod((-x1, -d, z), (x1, -d, z), 0.010, IRON, 0.030)
        for s in (-1, 1):
            rod((s * x1, -d, z), (s * x1, -0.002, z), 0.010, IRON, 0.030)
    n = 10
    for i in range(n + 1):
        x = -x1 + 2 * x1 * i / n
        rod((x, -d - 0.002, -h / 2 - 0.004), (x, -d - 0.002, h / 2 + 0.004), 0.015, IRON)
        for z in zs:
            slab((0.028, 0.030, 0.042), (x, -d, z), IRON, 0.005)
        if i % 2 == 0 and 0 < i < n:
            turn([(0.008, -0.055), (0.014, -0.045), (0.010, -0.03), (0.024, 0.0), (0.010, 0.03), (0.014, 0.045), (0.008, 0.055)], IRON, (x, -d - 0.002, -0.01), segs=10)
    for s in (-1, 1):
        for y in (-0.09, -0.18):
            rod((s * x1, y, -h / 2), (s * x1, y, h / 2), 0.015, IRON)
    for i in range(n // 2):
        x = -x1 + 2 * x1 * (2 * i + 1) / n
        for sx in (-1, 1):
            scroll_s(x + sx * 0.012, 0.34, x + sx * 0.012, 0.79, 0.047, IRON, 0.012, 0.006, -d - 0.004, -sx, 11)
    slab((w - 0.14, 0.012, h - 0.12), (0, -0.007, 0), DARK, 0.0)
    for s in (-1, 1):
        _sash((w - 0.14) / 2, h - 0.12, 0.07, s * (w - 0.14) / 4, 0, -0.035, "MAT_RvWoodBlue", 1, 3)
    _pot(-0.22, -0.155, -h / 2 + 0.0, 0.075, 6, "MAT_RvFlowerRed")


def glass_blocks():
    """Panell de pavès de 1,0 x 2,0 m entre juntes de morter; es pot repetir. Base a z = 0."""
    n, m, s = 5, 10, 0.20
    for i in range(n + 1):
        slab((0.014 if 0 < i < n else 0.012, 0.066, 2.0), (-0.5 + s * i + (0.006 if i == 0 else -0.006 if i == n else 0), 0, 1.0), CONC, 0.0)
    for j in range(m + 1):
        slab((1.0, 0.063, 0.014 if 0 < j < m else 0.012), (0, 0, s * j + (0.0062 if j == 0 else -0.0062 if j == m else 0)), CONC, 0.0)
    for i in range(n):
        for j in range(m):
            cx, cz = -0.5 + s * (i + 0.5), s * (j + 0.5)
            if (i, j) == (3, 6):
                poly([(cx - 0.093, cz - 0.093), (cx + 0.093, cz - 0.093), (cx + 0.093, cz - 0.01), (cx + 0.03, cz - 0.05), (cx - 0.02, cz + 0.02), (cx - 0.06, cz - 0.02), (cx - 0.093, cz + 0.06)], -0.040, -0.030, "MAT_RvGlassMilk")
                continue
            mat = "MAT_RvGlassMilk" if (i * 3 + j * 5) % 7 else "MAT_FnGlassGreen"
            rings = []
            for y, a in ((-0.044, 0.070), (-0.041, 0.083), (-0.030, 0.0935), (0.030, 0.0935), (0.041, 0.083), (0.044, 0.070)):
                rings.append([(cx + sx * a, y, cz + sz * a) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
            obj = loft(rings, "Paves", mat)
            L._shade(obj, 50.0)
            add(obj)
            for r in (0.046,):
                strap(circle(cx, cz, r, 14), 0.097, 0.012, mat, 0, True)


def blank_sign():
    """Rètol de façana sense text: caixa déco esglaonada amb bombetes; z = 0 al centre."""
    blk, gold = "MAT_FnLacquer", BRASS
    pts = [(-1.30, -0.20), (1.30, -0.20), (1.30, 0.12), (1.12, 0.12), (1.12, 0.22), (0.62, 0.22), (0.62, 0.31), (0.28, 0.31), (0.28, 0.39), (-0.28, 0.39), (-0.28, 0.31), (-0.62, 0.31), (-0.62, 0.22), (-1.12, 0.22), (-1.12, 0.12), (-1.30, 0.12)]
    poly(pts, -0.16, -0.004, blk, 0.006)
    edge = pts + [pts[0]]
    strap([(x * 1.004, z * 1.012) for x, z in pts], 0.022, 0.016, gold, -0.164, True)
    poly([(-1.02, -0.135), (1.02, -0.135), (1.02, 0.135), (-1.02, 0.135)], -0.176, -0.15, "MAT_FnEnamel", 0.006)
    frame(2.12, 0.35, 0.026, -0.186, -0.15, gold, (0, 0), 0, 0.005)
    for i in range(9):
        a = pi * (i + 0.5) / 9
        rod((0.05 * cos(a), -0.166, 0.195 + 0.03 * sin(a)), (0.235 * cos(a), -0.166, 0.20 + 0.165 * sin(a)), 0.012, gold, 0.012)
    for x0, z in [(-1.17 + 0.18 * i, -0.172) for i in range(14)] + [(s * 1.21, zz) for s in (-1, 1) for zz in (-0.03, 0.075)]:
        turn([(0.018, 0), (0.018, 0.010), (0.013, 0.014)], gold, (x0, -0.158, z), (pi / 2, 0, 0), segs=10)
        turn([(0.010, 0), (0.019, 0.016), (0.018, 0.028), (0.010, 0.037), (0, 0.040)], "MAT_RvGlassMilk", (x0, -0.170, z), (pi / 2, 0, 0), segs=10)
    for x in (-0.9, 0.9):
        rod((x, -0.003, 0.72), (x, -0.13, 0.225), 0.014, IRON)
        slab((0.07, 0.010, 0.09), (x, -0.005, 0.72), IRON, 0.003)
    pipe([(1.22, -0.05, 0.11), (1.24, -0.03, 0.30), (1.30, -0.012, 0.42), (1.30, -0.012, 0.70)], 0.007, "MAT_FnRubber", 0.05, 6, 3)


W = "paret"
ASSETS = {
    "RV_ShopWindow": (shop_window, "Aparador de botiga de fusta verda amb maniquins i barrets, 3 m; base a z = 0", W, ["botiga", "carrer", "façana"]),
    "RV_ShopWindowBroken": (shop_window_broken, "Aparador rebentat amb vidres a terra, 3 m; base a z = 0", W, ["botiga", "carrer", "façana", "trencat"]),
    "RV_ShopWindowBoarded": (shop_window_boarded, "Aparador tapiat amb taulons i xapa, 3 m; base a z = 0", W, ["botiga", "carrer", "façana", "trencat"]),
    "RV_GlassMarquee": (glass_marquee, "Marquesina de vidre i ferro en ventall, 2,8 m; z = 0 a la trobada amb la paret, a uns 2,8 m de terra", W, ["hotel", "teatre", "façana", "art déco"]),
    "RV_AwningOpen": (lambda: _awning(False), "Tendal de lona ratllada obert, 3 m; z = 0 al corró, a uns 2,9 m de terra", W, ["botiga", "bar", "mercat", "façana"]),
    "RV_AwningTorn": (lambda: _awning(True), "Tendal de lona ratllada estripat, 3 m; z = 0 al corró, a uns 2,9 m de terra", W, ["botiga", "bar", "mercat", "façana", "trencat"]),
    "RV_BalconyPlants": (balcony_plants, "Balcó de ferro amb geranis i mènsules, 2,2 x 0,8 m; z = 0 al terra del balcó", W, ["casa", "carrer", "façana", "balcó"]),
    "RV_Mirador": (mirador, "Mirador de fusta blanca tancat, 2,1 m; z = 0 al terra, la mènsula baixa 0,55 m", W, ["casa", "carrer", "façana", "balcó"]),
    "RV_WindowAlicantina": (window_alicantina, "Finestra amb persiana alacantina de cordill mig oberta, 1,1 x 1,5 m; z = 0 al centre", W, ["casa", "carrer", "façana", "finestra"]),
    "RV_WindowRound": (window_round, "Ull de bou de pedra amb fulla basculant, 1,3 m; z = 0 al centre", W, ["vaixell", "teatre", "façana", "art déco", "finestra"]),
    "RV_WindowIndustrial": (window_industrial, "Finestral d'acer de quadres amb vidres trencats, 2,6 x 1,9 m; z = 0 al centre", W, ["fàbrica", "magatzem", "façana", "finestra"]),
    "RV_CeramicLattice": (ceramic_lattice, "Gelosia ceràmica; mòdul d'1 x 1 m que es repeteix en X i en alçada", "terra", ["casa", "pati", "platja", "façana"]),
    "RV_GrilleAndaluz": (grille_andaluz, "Reixa volada andalusa amb teuladeta, finestra i gerani, 1,3 x 1,9 m; z = 0 al centre", W, ["casa", "carrer", "façana", "finestra"]),
    "RV_GlassBlocks": (glass_blocks, "Panell de vidre pavès; mòdul d'1 x 2 m que es repeteix en X", "terra", ["bar", "hospital", "lavabo", "art déco"]),
    "RV_BlankSign": (blank_sign, "Rètol déco de façana sense text, amb bombetes, 2,6 m; z = 0 al centre", W, ["botiga", "teatre", "bar", "façana", "art déco"]),
}
