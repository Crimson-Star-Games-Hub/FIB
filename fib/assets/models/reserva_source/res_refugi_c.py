"""Vida al refugi: higiene, memòria i organització."""
import random
from math import cos, pi, sin, tau

from mathutils import Vector, noise

import furn_camp as camp
import mansion_builder_lib as L
from furn_lib import add, ball, bar, bottle, carton, cushion, cyl, group, picture, pipe, ring, sheet, turn
from pilot_car import loft
from refugi_lib import (BURLAP, GALV, GREY, IRON, PINE, PLY, ROPE, RUBBER, RUST, SHADOW, STEEL, TINROOF, angle_iron, asset, bolt, bucket,
                        bx, candle, crate, drum, heap, jerrycan, pallet, plank, plate, profile, sandbag, sheet_uv, tin_can)

FAMILY = "refugi"
BRASS = "MAT_FnBrass"


# --- Higiene, memòria i organització -------------------------------------------

def field_shower():
    """Dutxa de campanya: bidó elevat, tub amb carxofa i cortina de lona."""
    W, H = 0.50, 2.18
    for sx in (-1, 1):
        for sy in (-1, 1):
            camp.log((sx * (W + 0.05), sy * (W + 0.05), 0), (sx * W, sy * W, H), 0.042, 0.036, sx * 2 + sy + 5, segs=9, n=5, bow=0.004)
    for z in (H - 0.06, 0.36):
        for s in (-1, 1):
            if z > 1 or s > 0:
                camp.log((-W - 0.14, s * (W + 0.055 * (z < 1)), z), (W + 0.14, s * (W + 0.055 * (z < 1)), z), 0.032, 0.029, 20 + s, GREY, segs=8, n=3, bow=0.003)
            camp.log((s * (W + 0.05 * (z < 1)), -W - 0.12, z + 0.06), (s * (W + 0.05 * (z < 1)), W + 0.12, z + 0.06), 0.032, 0.029, 24 + s, GREY, segs=8, n=3, bow=0.003)
    for i in range(5):
        if i != 2:
            plank((-W - 0.06, -0.40 + 0.20 * i, H + 0.045), (W + 0.06, -0.40 + 0.20 * i, H + 0.045), 0.15, 0.026, (0, 0, 1), 30 + i, GREY, 0.012)
    for s in (-1, 1):
        for x in (-0.24, 0.24):
            pts = [(-0.10, 0), (0.10, 0), (0.10, 0.10), (-0.10, 0.012)]
            add(L.prism_xz(pts, 0.05, 0, PINE, 0.003, (x, s * 0.215, H + 0.059), (0, 0, s * pi / 2)))
    drum((0.42, 0, H + 0.355), "MAT_FnEnamelBlue", rot=(0, -pi / 2, 0), seed=5)
    pipe([(0, 0, H + 0.10), (0, 0, H - 0.08), (0, -0.02, H - 0.16)], 0.016, GALV, 0.05, 10, 3)
    cyl(0.026, 0.05, (0, 0, H - 0.02), BRASS, segs=12)
    pipe([(0.02, 0, H - 0.02), (0.09, 0, H - 0.02)], 0.006, BRASS, 0, 7, 1)
    pipe([(0.088, 0, H - 0.02), (0.090, 0.01, H - 0.55)], 0.003, ROPE, 0, 5, 1)
    ring(0.020, 0.004, (0.090, 0.01, H - 0.57), IRON, (pi / 2, 0, 0), 12, 5)
    turn([(0.018, 0), (0.025, -0.02), (0.075, -0.060), (0.078, -0.068), (0, -0.074)][::-1], GALV, (0, -0.02, H - 0.155), segs=22)
    for r, n in ((0.02, 5), (0.045, 10)):
        for i in range(n):
            cyl(0.0032, 0.003, (r * cos(tau * i / n), -0.02 + r * sin(tau * i / n), H - 0.2275 - 0.001 * (r < 0.03)), SHADOW, segs=5)
    # Cortines: laterals i darrere tancats, la del davant recollida.
    def curtain(a, b, out, seed, short=0.0):
        a, b, out = Vector(a), Vector(b), Vector(out)
        def fn(u, v):
            q = a.lerp(b, u)
            f = (0.030 * sin(u * 27 + seed) + 0.012 * sin(u * 55 + seed)) * (0.35 + 0.65 * v)
            z = 1.98 - 0.02 * abs(sin(u * pi * 5)) - (1.72 - short * u) * v
            return Vector((q.x, q.y, 0)) + out * (0.055 + f) + Vector((0, 0, z))
        return fn
    k = W + 0.035
    for a, b, o, s in (((-k, k, 0), (-k, -k, 0), (-1, 0, 0), 1), ((k, k, 0), (k, -k, 0), (1, 0, 0), 2), ((-k, k, 0), (k, k, 0), (0, 1, 0), 3)):
        sheet(curtain(a, b, o, s), 34, 7, 0.004, "MAT_RvCanvasSand" if s != 3 else "MAT_RvTarpBlue")
        a, b, o = Vector(a), Vector(b), Vector(o)
        pipe([a + o * 0.055 + Vector((0, 0, 1.985)), b + o * 0.055 + Vector((0, 0, 1.985))], 0.006, ROPE, 0, 5, 1)
    sheet(curtain((-k, -k, 0), (-0.18, -k, 0), (0, -1, 0), 4), 26, 7, 0.004, "MAT_RvCanvasSand")
    pipe([(-k, -k - 0.055, 1.985), (k, -k - 0.055, 1.985)], 0.006, ROPE, 0, 5, 1)
    for sx in (-1, 1):
        for sy in (-1, 1):
            pipe([(sx * (W + 0.01), sy * (W + 0.01), 1.985), (sx * (W + 0.055), sy * (W + 0.095), 1.985)], 0.008, ROPE, 0, 5, 1)
    pallet((0, 0, 0), (0, 0, 0), 0.86, 0.80, PINE, 0)
    with group((0.27, 0.24, 0.12)):
        crate((0, 0, 0), 0.24, 0.20, 0.30, 0.1, GREY, False, 3)
        cushion((0.085, 0.055, 0.030), (0.02, -0.02, 0.330), "MAT_RvWax", 0.1, r=0.014, wrinkle=0.002, n=6)
    camp.rag((W + 0.10, -0.30, 1.52), (W + 0.10, 0.05, 1.52), 0.55, "MAT_FnLinen", 6, (1, 0, 0), 0.018, 10, 6)
    # Escala per omplir el bidó.
    for s in (-1, 1):
        pipe([(s * 0.18 - 0.10, 1.05, 0), (s * 0.18 - 0.10, W + 0.10, H + 0.16)], 0.018, PINE, 0, 8, 1)
    for i in range(7):
        t = (0.28 + 0.30 * i) / (H + 0.16)
        pipe([(-0.30, 1.05 - (0.95 - W) * t, (H + 0.16) * t), (0.10, 1.05 - (0.95 - W) * t, (H + 0.16) * t)], 0.013, PINE, 0, 7, 1)


def latrine():
    """Latrina de fusta amb porta de lluna mig oberta."""
    W, D, H0, H1 = 1.00, 1.05, 2.15, 1.88
    for sx in (-1, 1):
        for sy in (-1, 1):
            bar((sx * W / 2, sy * D / 2, 0), (sx * W / 2, sy * D / 2, H0 if sy < 0 else H1), 0.065, 0.065, GREY)
        for i in range(7):
            y = -D / 2 + 0.02 + (D - 0.04) * (i + 0.5) / 7
            top = H0 - (H0 - H1) * (y + D / 2) / D - 0.01
            plank((sx * (W / 2 + 0.044), y, 0.05 + 0.02 * (i % 3)), (sx * (W / 2 + 0.044), y, top), 0.143, 0.020, (1, 0, 0), i + 10 * sx, (PINE, GREY, GREY, PINE)[(i + sx) % 4], 0.015)
        bar((sx * (W / 2), -D / 2, 0.55), (sx * (W / 2), D / 2, 0.55), 0.04, 0.06, GREY)
    for i in range(7):
        x = -W / 2 + 0.01 + (W - 0.02) * (i + 0.5) / 7
        plank((x, D / 2 + 0.044, 0.05), (x, D / 2 + 0.044, H1 - 0.02), 0.138, 0.020, (0, 1, 0), 40 + i, (GREY, PINE)[i % 3 == 1], 0.015)
    bx((W + 0.10, 0.10, 0.14), (0, -D / 2 - 0.005, H0 - 0.05), GREY)
    a = (H0 - H1) / D
    for i in range(6):
        y = -D / 2 - 0.16 + (D + 0.34) * (i + 0.5) / 6
        z = H0 + 0.045 - (H0 - H1) * (y + D / 2) / D
        plank((-W / 2 - 0.16, y, z), (W / 2 + 0.16, y, z + 0.004 * (i % 2)), 0.245, 0.018, (0, a - 0.05, 1), 50 + i, GREY, 0.02)
    # Porta amb mitja lluna retallada (un forat fosc encastat) i travessers en Z.
    with group((-W / 2 + 0.035, -D / 2 - 0.042, 0.07), (0, 0, -0.55)):
        for i in range(5):
            x = 0.092 + 0.184 * i
            plank((x, 0, 0.0), (x, 0, 1.93), 0.180, 0.022, (0, 1, 0), 60 + i, "MAT_RvWoodGreen", 0.008)
        for z in (0.30, 1.40):
            bx((0.88, 0.022, 0.10), (0.46, 0.021, z), "MAT_RvWoodGreen")
            bx((0.36, 0.006, 0.032), (0.17, -0.016, z), IRON)
            cyl(0.012, 0.09, (-0.012, -0.012, z), IRON, segs=8)
        bar((0.06, 0.022, 0.36), (0.86, 0.022, 1.34), 0.10, 0.018, "MAT_RvWoodGreen")
        moon = [(0.085 * cos(t), 0.085 * sin(t)) for t in (0.9 + (tau - 1.8) * i / 12 for i in range(13))]
        moon += [(0.030 + 0.070 * cos(t), 0.070 * sin(t)) for t in (tau - 1.15 - (tau - 2.3) * i / 10 for i in range(11))]
        o = loft([[(0.46 + x, y, 1.62 + z) for x, z in moon] for y in (-0.0135, 0.0145)], "Lluna", SHADOW)
        add(o)
        pipe([(0.84, -0.010, 0.92), (0.84, -0.045, 0.92), (0.84, -0.045, 1.04), (0.84, -0.010, 1.04)], 0.007, IRON, 0.015, 7, 2)
        bx((0.10, 0.018, 0.03), (0.86, 0.022, 0.98), IRON)
    for i in range(5):
        plank((-W / 2 + 0.03, -D / 2 + 0.09 + 0.19 * i, 0.055), (W / 2 - 0.03, -D / 2 + 0.09 + 0.19 * i, 0.055), 0.185, 0.026, (0, 0, 1), 70 + i, PINE, 0.008)
    # Banc amb seient de forat, cubell de serradures i paper.
    bx((W - 0.07, 0.024, 0.40), (0, 0.045, 0.27), PLY)
    bx((W - 0.07, 0.50, 0.028), (0, 0.27, 0.484), PLY)
    turn([(0.105, 0), (0.17, 0), (0.18, 0.012), (0.165, 0.026), (0.115, 0.026), (0.105, 0.014)], "MAT_FnWalnut", (-0.04, 0.24, 0.4985), segs=26)
    cyl(0.107, 0.004, (-0.04, 0.24, 0.5015), SHADOW, segs=22)
    with group((-0.04, 0.435, 0.50), (-0.20, 0, 0)):
        turn([(0, 0), (0.175, 0), (0.180, 0.010), (0.170, 0.018), (0, 0.018)], "MAT_FnWalnut", (0, 0, 0.185), (pi / 2, 0, 0), 26)
    bucket((0.36, 0.22, 0.4985), 0.085, 0.16, GALV, "MAT_RvStraw", handle=-0.3)
    with group((0.452, -0.10, 0.80)):
        pipe([(0.03, -0.075, 0.0), (-0.055, -0.075, 0.0), (-0.055, 0.075, 0.0), (0.03, 0.075, 0.0)], 0.004, IRON, 0.01, 6, 2)
        turn([(0.020, -0.055), (0.050, -0.055), (0.050, 0.055), (0.020, 0.055)], "MAT_FnPaper", (-0.055, 0, 0), (pi / 2, 0, 0), 18)
    bx((0.62, 0.36, 0.05), (0.05, -D / 2 - 0.36, 0.025), "MAT_RvSlate", (0, 0, 0.08), 0.012)
    pipe([(0.30, D / 2 + 0.105, 0.10), (0.30, D / 2 + 0.105, 2.35)], 0.032, "MAT_RvPlasticGrey", 0, 12, 1)
    turn([(0.055, 0), (0.060, 0.006), (0.0, 0.04)], GALV, (0.30, D / 2 + 0.105, 2.37), segs=14)
    for z in (0.6, 1.6):
        bx((0.09, 0.012, 0.03), (0.30, D / 2 + 0.068, z), IRON)


def memorial():
    """Memorial del refugi: creu de taulons, plaques, botes, casc, flors i espelmes."""
    for i, (w, d, z) in enumerate(((1.45, 0.86, 0.075), (1.12, 0.60, 0.215))):
        rng = random.Random(i + 2)
        n = 5 - i
        for k in range(n):
            for s in (-1, 1):
                x = -w / 2 + w / n * (k + 0.5)
                cushion((w / n - 0.012, d / 2 - 0.010, 0.148 - 0.006 * i), (x + rng.uniform(-0.006, 0.006), s * d / 4, z), "MAT_RvSandstone" if (k + s + i) % 3 else "MAT_RvRock", 0.02, r=0.016, wrinkle=0.006, n=4, seed=k + 7 * i)
    plank((0.0, 0.12, 0.24), (0.01, 0.13, 1.62), 0.125, 0.042, (0, -1, 0), 3, GREY, 0.02)
    plank((-0.42, 0.090, 1.24), (0.42, 0.090, 1.26), 0.115, 0.036, (0, -1, 0), 4, GREY, 0.02)
    for s in (-1, 1):
        pts = [Vector((-0.080 * s, 0.062, 1.175)), Vector((0.085 * s, 0.062, 1.325)), Vector((0.085 * s, 0.158, 1.325)), Vector((-0.080 * s, 0.158, 1.175)), Vector((-0.080 * s, 0.062, 1.175))]
        for k in range(2):
            pipe([q + Vector((0.014 * k * s, 0, -0.012 * k)) for q in pts], 0.0075, ROPE, 0.02, 6, 2)
    # Plaques d'identificació, mocador i foto.
    for i, x in enumerate((-0.33, -0.26, -0.20, 0.24, 0.31)):
        l = 0.12 + 0.035 * (i % 3)
        pipe([(x - 0.012, 0.068, 1.30), (x, 0.064, 1.18 - l * 0.4), (x + 0.012, 0.068, 1.30)], 0.0015, STEEL, 0.02, 4, 2)
        with group((x, 0.062, 1.155 - l * 0.45), (0, 0.1 * (i - 2), 0)):
            bx((0.026, 0.002, 0.044), (0, 0, 0), STEEL, r=0.0008)
    camp.rag((-0.10, 0.060, 1.19), (0.10, 0.060, 1.19), 0.34, "MAT_RvCanvasRed", 5, fold=0.010, nu=10, nv=7)
    def frame(x, y, z, w, h, rot, m):
        with group((x, y, z), rot):
            bx((w, 0.010, h), (0, 0, h / 2), m)
            bx((w - 0.030, 0.003, h - 0.030), (0, -0.0058, h / 2), "MAT_FnPaperOld", r=0)
            turn([(0, 0), (0.022, 0), (0.020, 0.0016), (0, 0.002)], "MAT_FnStain", (0, -0.0070, h * 0.60), (pi / 2, 0, 0), 14)
            add(L.prism_xz([(-0.035, 0.018), (0.035, 0.018), (0.030, h * 0.34), (0.010, h * 0.42), (-0.010, h * 0.42), (-0.030, h * 0.34)], 0.002, 0, "MAT_FnStain", 0, (0, -0.0078, 0.004)))
            bar((0, 0.004, h * 0.8), (0, 0.055, 0.004), 0.02, 0.004, m)
    T = 0.290
    frame(-0.27, -0.10, T, 0.13, 0.17, (-0.22, 0, 0.18), "MAT_FnGilt")
    frame(0.25, -0.06, T, 0.115, 0.145, (-0.22, 0, -0.2), "MAT_FnWalnut")
    frame(-0.10, -0.02, T, 0.10, 0.13, (-0.22, 0, 0.05), "MAT_FnBrass")
    # Casc vell sobre les botes.
    for x in (-0.055, 0.055):
        with group((x + 0.42, 0.10, T), (0, 0, 0.15 - x)):
            cushion((0.090, 0.25, 0.065), (0, -0.05, 0.034), "MAT_FnLeather", 0.3, r=0.032, wrinkle=0.004, n=6)
            turn([(0.036, 0), (0.041, 0.02), (0.043, 0.13), (0.046, 0.145), (0.040, 0.147), (0.036, 0.13), (0.030, 0.04)], "MAT_FnLeather", (0, 0.028, 0.055), segs=14)
    with group((0.0, 0.12, 1.60), (0.12, 0.10, 0.2)):
        turn([(0.145, -0.02), (0.150, -0.026), (0.136, 0.0), (0.128, 0.05), (0.095, 0.10), (0.045, 0.125), (0, 0.130), (0, 0.126), (0.092, 0.096), (0.124, 0.048), (0.131, 0.0)], "MAT_RvPaintOlive", segs=24)
        cyl(0.012, 0.002, (0.075, -0.075, 0.095), SHADOW, (0.75, 0.55, 0), 8)
    # Espelmes, pots i flors.
    for i, (x, y, z, h, lit) in enumerate(((-0.44, -0.16, T, 0.16, True), (-0.38, -0.21, T, 0.09, True), (0.10, -0.20, T, 0.13, True), (0.03, -0.23, T, 0.07, False), (0.40, -0.21, T, 0.10, True), (0.46, -0.17, T, 0.19, False),
                                               (-0.60, -0.34, 0.148, 0.12, True), (-0.52, -0.37, 0.148, 0.07, True), (0.62, -0.33, 0.148, 0.15, True), (0.20, -0.37, 0.148, 0.09, False), (-0.12, -0.36, 0.148, 0.11, True))):
        candle(x, y, z, 0.022 + 0.005 * (i % 3), h, lit, seed=i)
    for x, y, z, m in ((-0.24, -0.355, 0.149, "MAT_FnGlassGreen"), (0.42, -0.355, 0.149, "MAT_FnGlassAmber"), (0.14, 0.02, T, "MAT_FnGlassDirty")):
        turn([(0, 0), (0.034, 0), (0.036, 0.01), (0.036, 0.10), (0.026, 0.115), (0.023, 0.115), (0.032, 0.10), (0.032, 0.012), (0, 0.010)], m, (x, y, z), segs=16)
        rng = random.Random(int(x * 100))
        for i in range(4):
            a = tau * i / 4 + x
            e = Vector((x + 0.075 * cos(a), y + 0.060 * sin(a), z + 0.20 + 0.03 * (i % 3)))
            pipe([(x, y, z + 0.015), (x + 0.02 * cos(a), y + 0.02 * sin(a), z + 0.12), e], 0.0022, "MAT_RvLeafOlive", 0.05, 4, 2)
            for j in range(6):
                b = tau * j / 6
                def petal(u, v, e=e, b=b):
                    w = 0.010 * sin(pi * min(1, 0.15 + 0.85 * v))
                    d, s = Vector((cos(b), sin(b), 0)), Vector((-sin(b), cos(b), 0))
                    return e + d * 0.026 * v + s * (u - 0.5) * 2 * w + Vector((0, 0, 0.012 * v * v))
                sheet(petal, 1, 2, 0.001, ("MAT_RvFlowerRed", "MAT_RvFlowerWhite", "MAT_RvFlowerYellow")[(i + int(abs(x) * 10)) % 3], 80)
            ball(0.0065, e + Vector((0, 0, 0.002)), "MAT_RvFlowerYellow", (1, 1, 0.7), 6)


def shift_board():
    """Pissarra de torns amb peu de cavallet, guixos i drap."""
    for s in (-1, 1):
        bar((s * 0.60, -0.14, 0), (s * 0.60, 0.0, 1.78), 0.055, 0.032, PINE, 0.004)
        bar((s * 0.56, 0.42, 0), (s * 0.56, 0.024, 1.62), 0.050, 0.030, GREY, 0.004)
        pipe([(s * 0.585, -0.07, 0.55), (s * 0.575, 0.12, 0.50), (s * 0.565, 0.30, 0.55)], 0.004, ROPE, 0.1, 5, 3)
        cyl(0.012, 0.09, (s * 0.58, 0.01, 1.63), IRON, (0, pi / 2, 0), 8)
    bar((-0.62, -0.088, 0.38), (0.62, -0.088, 0.38), 0.028, 0.06, PINE)
    bar((-0.58, 0.345, 0.38), (0.58, 0.345, 0.38), 0.026, 0.05, GREY)
    with group((0, -0.066, 1.22), (-0.078, 0, 0)):
        bx((1.13, 0.016, 0.83), (0, 0, 0), PLY)
        picture(1.06, 0.79, (0, -0.0105, 0), "MAT_RvTex_refugi_turnos")
        for s in (-1, 1):
            bx((0.045, 0.034, 0.90), (s * 0.552, -0.006, 0), "MAT_FnWalnut", r=0.006)
            bx((1.062, 0.032, 0.045), (0, -0.006, s * 0.415), "MAT_FnWalnut", r=0.006)
        bx((0.90, 0.075, 0.014), (0, -0.052, -0.434), "MAT_FnWalnut")
        bx((0.90, 0.010, 0.030), (0, -0.086, -0.424), "MAT_FnWalnut")
        for i, (x, m) in enumerate(((-0.30, "MAT_FnPaper"), (-0.24, "MAT_FnPaper"), (-0.16, "MAT_RvPlasticYellow"))):
            cyl(0.0055, 0.050 - 0.008 * i, (x, -0.055, -0.4215), m, (0, pi / 2, 0.3 * i), 8)
        cushion((0.13, 0.055, 0.032), (0.22, -0.054, -0.411), "MAT_FnFeltGreen", 0.05, r=0.008, wrinkle=0.002, n=6)
        for i, (x, z, w, h, r) in enumerate(((-0.35, 0.205, 0.17, 0.060, 0.04), (0.475, -0.30, 0.09, 0.14, -0.05))):
            bx((w, 0.0014, h), (x, -0.0125 - 0.001 * i, z), "MAT_FnPaperOld", (0, r, 0), 0)
            turn([(0, 0), (0.007, 0), (0.005, 0.006), (0, 0.007)], "MAT_FnPaintRed", (x, -0.013, z + h * 0.38), (pi / 2, 0, 0), 8)
    camp.rag((0.585, -0.050, 1.0), (0.64, -0.048, 1.0), 0.30, "MAT_FnLinen", 4, nu=5, nv=6, fold=0.008)


def crate_seats():
    """Rotllana de seients fets amb caixes i una bobina de cable per taula."""
    turn([(0, 0), (0.42, 0), (0.425, 0.008), (0.42, 0.040), (0.18, 0.040), (0.18, 0.46), (0.42, 0.46), (0.425, 0.468), (0.42, 0.500), (0.06, 0.500), (0.055, 0.44), (0, 0.44)], PINE, segs=34, angle=40)
    for i in range(6):
        a = tau * i / 6
        cyl(0.013, 0.012, (0.25 * cos(a), 0.25 * sin(a), 0.503), IRON, segs=6)
    # Escaquer improvisat amb taps i beines.
    with group((0.04, 0.02, 0.501), (0, 0, 0.3)):
        bx((0.30, 0.30, 0.012), (0, 0, 0.0065), "MAT_FnOak")
        for i in range(6):
            for j in range(6):
                if (i + j) % 2:
                    bx((0.044, 0.044, 0.0024), (-0.11 + 0.044 * i, -0.11 + 0.044 * j, 0.0132), "MAT_FnWalnut", r=0)
        for i, (x, y) in enumerate(((0, 1), (2, 1), (3, 0), (5, 0), (4, 3), (1, 4), (3, 4), (5, 4), (2, 5), (0, 5))):
            q = (-0.11 + 0.044 * x, -0.11 + 0.044 * y, 0.0146)
            if i < 5:
                turn([(0, 0), (0.015, 0), (0.016, 0.007), (0, 0.008)], "MAT_FnPaintRed", q, segs=12)
            else:
                cyl(0.0075, 0.034, (q[0], q[1], q[2] + 0.017), BRASS, segs=8)
    turn([(0, 0), (0.036, 0), (0.040, 0.075), (0.042, 0.078), (0.036, 0.075), (0.032, 0.006), (0, 0.006)], "MAT_FnEnamelBlue", (-0.26, 0.10, 0.5015), segs=16)
    pipe([(-0.297, 0.10, 0.515 + 0.045), (-0.325, 0.10, 0.555), (-0.322, 0.10, 0.52), (-0.295, 0.10, 0.515)], 0.004, "MAT_FnEnamelBlue", 0.012, 6, 2)
    # Caixa amb coixí, caixa amb respatller, llauna de llet i caixa tombada amb manta.
    with group((0.0, -0.86, 0), (0, 0, 0.12)):
        crate((0, 0, 0), 0.50, 0.38, 0.40, 0, PINE, False, 3, 4)
        cushion((0.44, 0.36, 0.085), (0, 0, 0.452), "MAT_FnCheck", 0.5, r=0.035, wrinkle=0.010, n=8, sag=0.028, piping="MAT_FnLinen")
    with group((0.90, 0.10, 0), (0, 0, -pi / 2 - 0.1)):
        crate((0, 0, 0), 0.52, 0.40, 0.42, 0, GREY, False, 6, 4)
        for s in (-1, 1):
            bar((s * 0.20, 0.216, 0.05), (s * 0.20, 0.290, 0.92), 0.045, 0.028, PINE)
        for z in (0.62, 0.78):
            plank((-0.27, 0.238 + (z - 0.6) * 0.085, z), (0.27, 0.238 + (z - 0.6) * 0.085, z), 0.12, 0.020, (0, -1, 0), int(z * 10), PINE, 0.01)
        cushion((0.46, 0.36, 0.06), (0, -0.01, 0.462), "MAT_RvCanvasOlive", 0.4, r=0.026, wrinkle=0.010, n=8, sag=0.02)
    with group((-0.88, -0.18, 0)):
        turn([(0, 0.008), (0.150, 0.008), (0.158, 0), (0.160, 0.012), (0.158, 0.36), (0.12, 0.42), (0.09, 0.45), (0.09, 0.50), (0.108, 0.515), (0.104, 0.525), (0, 0.525)], "MAT_RvAluminium", segs=28)
        for s in (-1, 1):
            pipe([(s * 0.125, -0.04, 0.415), (s * 0.175, -0.04, 0.45), (s * 0.175, 0.04, 0.45), (s * 0.125, 0.04, 0.415)], 0.008, "MAT_RvAluminium", 0.02, 7, 2)
        cushion((0.30, 0.30, 0.07), (0, 0, 0.555), "MAT_RvCordOrange", 0.6, r=0.034, wrinkle=0.008, n=8, sag=0.02)
    with group((-0.12, 0.88, 0), (0, 0, pi + 0.15)):
        crate((-0.26, 0, 0), 0.46, 0.38, 0.38, 0, GREY, False, 8, 3)
        crate((0.26, 0, 0), 0.46, 0.37, 0.375, 0.02, PINE, False, 9, 3)
        plank((-0.56, 0, 0.415), (0.56, 0.0, 0.415), 0.34, 0.030, (0, 0, 1), 12, PINE, 0.012)
        def blanket(u, v):
            y = 0.26 - 0.70 * v
            z = 0.440 + 0.006 * sin(u * 9 + v * 6)
            if y < -0.185:
                z -= (-0.185 - y) * 0.98
                y = -0.200 - 0.016 * sin(u * 16)
            if y > 0.185:
                z -= (y - 0.185) * 0.95
                y = 0.200 + 0.012 * sin(u * 13)
            return Vector((-0.34 + 0.62 * u, y, z))
        sheet(blanket, 18, 20, 0.008, "MAT_RvCanvasRed")


# Materials gairebé iguals que el memorial comparteix, per no passar de disset.
MEMORIAL_SAME = {"MAT_FnGilt": BRASS, "MAT_RvFlowerRed": "MAT_RvCanvasRed", SHADOW: "MAT_FnStain", "MAT_FnGlassDirty": "MAT_FnGlassGreen",
                 "MAT_FnGlassAmber": "MAT_FnGlassGreen", "MAT_RvFlowerWhite": "MAT_RvWax", "MAT_FnLeather": "MAT_FnWalnut"}

ASSETS = {
    "RV_FieldShower": (asset(field_shower), "Dutxa de campanya amb bidó elevat i cortines", "terra", ["refugi", "higiene", "exterior", "campament"]),
    "RV_Latrine": (asset(latrine), "Latrina de fusta amb la porta oberta", "terra", ["refugi", "higiene", "exterior", "campament", "granja"]),
    "RV_Memorial": (asset(memorial, same=MEMORIAL_SAME), "Memorial amb creu, casc, retrats i espelmes", "terra", ["refugi", "memorial", "cementiri", "exterior"]),
    "RV_ShiftBoard": (asset(shift_board), "Pissarra de torns de guàrdia sobre cavallet", "terra", ["refugi", "militar", "oficina"]),
    "RV_CrateSeats": (asset(crate_seats), "Seients de caixes al voltant d'una bobina amb joc", "terra", ["refugi", "campament", "descans", "taller"]),
}
