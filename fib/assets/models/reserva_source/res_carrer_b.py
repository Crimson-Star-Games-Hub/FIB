"""Mobiliari de carrer (2): obres, electricitat, aigua, jardineres i control d'accés."""
import random
from math import cos, pi, radians, sin, tau

import mansion_builder_lib as L
from furn_deco import fan, reeded, slab
from furn_lib import P, add, ball, box, cushion, cyl, group, picture, pipe, ring, sheet, turn
from mathutils import Vector
from res_carrer_lib import (BRASS, CONC, CREAM, FOREST, GALV, GREYWOOD, IRON, RED, RUST, SHADOW, STEEL, STONE, WHITE, arc, bolts, chain,
                            debris, disc, hoop, leaf, paper, plate, rod, scroll, shard, shell, stripes, tube, tuft)

FAMILY = "carrer"
DARKC, SOIL, ORANGE = "MAT_RvConcreteDark", "MAT_FnSoil", "MAT_RvPlasticOrange"
GREEN = ("MAT_RvLeafOlive", "MAT_RvLeafGreen", "MAT_FnLeafDry")


# --- Obres ---------------------------------------------------------------------

def roadworks_barrier():
    """Cavallets de fusta amb taulons a franges i un fanal d'oli penjat."""
    for s in (-1, 1):
        for t in (-1, 1):
            L_ = L.bar3((s * 0.82, t * 0.30, 0.0), (s * 0.82, t * 0.045, 1.06), 0.075, 0.035, GREYWOOD, 0.004)
            add(L_)
        box((0.034, 0.36, 0.060), (s * 0.82 + 0.034, 0, 0.36), GREYWOOD, 0.004)
        cyl(0.010, 0.16, (s * 0.82, 0, 0.99), RUST, (pi / 2, 0, 0), 8)
    with group((0, -0.128, 0.90), (radians(-13), 0, 0)):
        box((2.00, 0.026, 0.20), (0, 0, 0), WHITE, 0.003)
        stripes(2.00, 0.20, 0.026, 13, (0, 0, 0), RED)
        for s in (-1, 1):
            cyl(0.012, 0.012, (s * 0.82, -0.017, 0), RUST, (pi / 2, 0, 0), 6)
    with group((0, -0.225, 0.50), (radians(-13), radians(2.2), 0)):
        box((1.94, 0.024, 0.16), (0.02, 0, 0), WHITE, 0.003)
        stripes(1.94, 0.16, 0.024, 13, (0.02, 0, 0), RED)
    # Fanal d'obra
    with group((-0.40, -0.20, 0.71), (0.05, 0.08, 0.3)):
        turn([(0, 0), (0.060, 0), (0.064, 0.012), (0.060, 0.055), (0.040, 0.066), (0, 0.066)], RED, segs=18)
        turn([(0.038, 0.064), (0.050, 0.085), (0.052, 0.115), (0.040, 0.145), (0.032, 0.150)], "MAT_RvGlassRed", segs=18)
        turn([(0, 0.146), (0.046, 0.146), (0.050, 0.156), (0.030, 0.180), (0.020, 0.205), (0, 0.208)], RED, segs=18)
        for k in range(4):
            a = tau * k / 4
            tube([(0.050 * cos(a), 0.050 * sin(a), 0.06), (0.060 * cos(a), 0.060 * sin(a), 0.105), (0.046 * cos(a), 0.046 * sin(a), 0.150)], 0.0028, STEEL, 3, 5)
        tube([(-0.050, 0, 0.158), (-0.045, 0, 0.225), (0, 0.02, 0.262), (0.045, 0, 0.225), (0.050, 0, 0.158)], 0.003, STEEL, 4, 6)


def _cone(rot=(0, 0, 0), loc=(0, 0, 0)):
    with group(loc, rot):
        slab(0.36, 0.36, 0, 0.032, "MAT_FnRubber", 0.05, 0.008)
        turn([(0.150, 0.025), (0.145, 0.040), (0.128, 0.055), (0.036, 0.66), (0.030, 0.70), (0.022, 0.70), (0.020, 0.60), (0, 0.58)], ORANGE, segs=28)
        for z0, z1 in ((0.24, 0.35), (0.46, 0.53)):
            r = lambda z: 0.128 - 0.092 * (z - 0.055) / 0.605 + 0.0022
            turn([(r(z0) - 0.004, z0), (r(z0), z0 + 0.001), (r(z1), z1 - 0.001), (r(z1) - 0.004, z1)], "MAT_RvPlasticWhite", segs=28)


def cones():
    """Tres cons (dos d'encaixats, un de tombat) i una balisa."""
    _cone((0, 0, 0.2), (-0.35, 0.10, 0))
    _cone((0, 0, 0.55), (-0.35, 0.10, 0.052))
    tilt = pi / 2 - math_atan(0.108, 0.70)
    with group((0.18, -0.30, 0.182), (0, tilt + 0.135, 0.5)):
        _cone()
    with group((0.45, 0.22, 0), (0.0, 0.05, -0.2)):
        slab(0.40, 0.26, 0, 0.07, "MAT_FnRubber", 0.04, 0.015)
        slab(0.145, 0.040, 0.06, 1.0, ORANGE, 0.018, 0.012)
        for z in (0.30, 0.54, 0.78):
            for s in (-1, 1):
                pts = [(-0.062, z - 0.06), (0.062, z + 0.0), (0.062, z + 0.10), (-0.062, z + 0.04)]
                plate(pts, 0.003, s * 0.0205, "MAT_RvPlasticWhite")
        turn([(0, 0), (0.030, 0), (0.032, 0.03), (0.026, 0.045), (0, 0.045)], "MAT_FnBlack", (0, 0, 0.995), segs=16)
        turn([(0, 0), (0.050, 0), (0.056, 0.03), (0.050, 0.075), (0.028, 0.100), (0, 0.105)], "MAT_FnGlassAmber", (0, 0, 1.038), segs=20)


def math_atan(a, b):
    from math import atan2
    return atan2(a, b)


def trench():
    """Plataforma d'obra: rasa oberta a l'asfalt amb canonada, munt de terra i pala."""
    w, d = 3.0, 2.2
    rw, rd = 2.1, 0.80     # la rasa es dibuixa amb parets enlairades: la peça fa 0.42 d'alt
    top = 0.42
    A, G = "MAT_RvAsphalt", SOIL
    for sy in (-1, 1):
        y0, y1 = rd / 2, d / 2
        slab(w, y1 - y0, top - 0.09, top, A, 0.05, 0.010, (0, sy * (y0 + y1) / 2))
        slab(w - 0.06, y1 - y0 - 0.05, 0.0, top - 0.085, G, 0.06, 0.02, (0, sy * (y0 + y1 - 0.02) / 2))
    for sx in (-1, 1):
        slab((w - rw) / 2, rd + 0.02, top - 0.0885, top - 0.0025, A, 0.01, 0.004, (sx * (rw + w) / 4, 0))
        slab((w - rw) / 2 - 0.03, rd + 0.04, 0.004, top - 0.088, G, 0.02, 0.02, (sx * (rw + w - 0.05) / 4, 0))
    box((rw + 0.02, rd + 0.04, 0.05), (0, 0, 0.026), G, 0.0)
    # Vora trencada d'asfalt
    rng = random.Random(12)
    for i in range(16):
        x = -rw / 2 + rw * (i + 0.5) / 16
        for sy in (-1, 1):
            if rng.random() < 0.75:
                s = rng.uniform(0.07, 0.15)
                box((s, s * 0.8, 0.07), (x, sy * (rd / 2 - s * 0.18), top - 0.045 - rng.uniform(0.0, 0.02)), A, 0.012, (rng.uniform(-0.2, 0.2), rng.uniform(-0.1, 0.1), rng.uniform(0, 1.5)), 1)
    # Canonada amb brida i una derivació trencada
    cyl(0.105, 2.5, (0, 0.06, 0.165), IRON, (0, pi / 2, 0), 24)
    for x in (-0.42, -0.36, 0.62):
        cyl(0.150, 0.030, (x, 0.06, 0.165), IRON, (0, pi / 2, 0), 24, 0.004)
    for k in range(8):
        a = tau * k / 8
        cyl(0.012, 0.13, (-0.39, 0.06 + 0.128 * cos(a), 0.165 + 0.128 * sin(a)), RUST, (0, pi / 2, 0), 6)
    hoop([(0.05, 0), (0.055, 0.0), (0.055, 0.16), (0.075, 0.165), (0.075, 0.19), (0.045, 0.19), (0.045, 0.02)], RUST, (0.20, 0.06, 0.245), (0.25, 0, 0), 18)
    # Munt de terra al costat
    def heap(u, v):
        a = tau * u
        k = 1 + 0.16 * sin(3 * a + 1) + 0.10 * sin(7 * a)
        r = 1 - v
        return Vector((0.10 + 1.05 * r * k * cos(a), 0.74 + 0.33 * r * k * sin(a), top - 0.03 + 0.36 * (0.5 + 0.5 * cos(pi * r)) * (1 + 0.10 * sin(9 * a) * r) + 0.02 * sin(23 * a + 9 * r)))
    sheet(heap, 40, 9, 0.004, G)
    debris(4, 22, 0.72, 0.10, (G, DARKC, A), (0.05, 0.62, top), 0.10)
    # Pala clavada
    with group((-0.52, 0.80, 0.66), (radians(14), radians(-12), 0.5)):
        def blade(u, v):
            x = (u - 0.5) * 0.24 * (1 if v > 0.45 else (max(0.02, v / 0.45)) ** 0.55)
            return Vector((x, 0.028 * (1 - (2 * u - 1) ** 2), -0.17 + 0.30 * v))
        sheet(blade, 6, 8, 0.004, RUST)
        tube([(0, 0.022, 0.05), (0, 0.030, 0.18), (0, 0.0, 0.34), (0, 0.0, 1.08)], 0.016, "MAT_FnPine", 4, 10)
        cyl(0.022, 0.13, (0, 0.022, 0.17), RUST, segs=12)
        pipe([(0, 0, 1.06), (-0.055, 0, 1.12), (-0.055, 0, 1.19), (0.055, 0, 1.19), (0.055, 0, 1.12), (0, 0, 1.06)], 0.010, RUST, 0.02, 7, 2)
    # Passera de taulons
    for i, y in enumerate((-0.13, 0.0, 0.13)):
        box((0.205, 1.30, 0.034), (0.82 + (i - 1) * 0.215, 0.02 * (i - 1), top + 0.019), GREYWOOD, 0.004, (0, 0, 0.03 * (i - 1)))


# --- Electricitat --------------------------------------------------------------

def electric_cabinet():
    """Armari elèctric de dues portes amb una d'entreoberta i el quadre a la vista."""
    G = "MAT_FnEnamelGrey"
    slab(1.16, 0.46, 0, 0.16, CONC, 0.02, 0.012)
    w, d, h = 1.06, 0.36, 1.30
    z0 = 0.155
    box((w, 0.020, h), (0, d / 2 - 0.010, z0 + h / 2), G, 0.004)
    for s in (-1, 1):
        box((0.020, d - 0.004, h - 0.003), (s * (w / 2 - 0.011), 0, z0 + h / 2 - 0.001), G, 0.004)
        for i in range(6):
            box((0.012, 0.20, 0.012), (s * (w / 2 + 0.001), 0.0, z0 + h - 0.16 - 0.034 * i), G, 0.003, (0, s * 0.6, 0))
    box((w - 0.01, d - 0.01, 0.030), (0, 0, z0 + 0.018), G, 0.004)
    # Teuladet inclinat
    with group((0, -0.02, z0 + h - 0.010), (radians(3), 0, 0)):
        slab(w + 0.10, d + 0.12, 0, 0.032, G, 0.02, 0.008)
    box((0.030, 0.030, h - 0.03), (0.0, -d / 2 + 0.030, z0 + h / 2), G, 0.004)
    # Interior
    box((w - 0.06, 0.012, h - 0.10), (0, d / 2 - 0.032, z0 + h / 2), "MAT_FnBakelite", 0.002)
    for i in range(3):
        x = -0.42 + 0.16 * i
        box((0.095, 0.080, 0.16), (x, d / 2 - 0.078, 1.16), "MAT_FnPorcelain", 0.010)
        box((0.032, 0.030, 0.07), (x, d / 2 - 0.130, 1.16), "MAT_FnBakelite", 0.006)
        cyl(0.022, 0.12, (x, d / 2 - 0.075, 0.84), "MAT_FnPorcelain", segs=14, bevel=0.005)
        for z in (0.772, 0.908):
            cyl(0.023, 0.022, (x, d / 2 - 0.075, z), BRASS, segs=14)
        tube([(x, d / 2 - 0.075, 1.07), (x + 0.012, d / 2 - 0.09, 0.99), (x, d / 2 - 0.075, 0.915)], 0.006, (RED, "MAT_FnEnamelBlue", "MAT_FnBlack")[i], 3, 6)
        tube([(x, d / 2 - 0.075, 0.765), (x + 0.03, d / 2 - 0.12, 0.55), (x + 0.05 * (1 - i), d / 2 - 0.09, 0.30), (x + 0.05, d / 2 - 0.09, 0.19)], 0.008, (RED, "MAT_FnEnamelBlue", "MAT_FnBlack")[i], 4, 6)
    # Portes: esquerra oberta, dreta tancada
    def door(sign):
        dw = w / 2 - 0.012
        box((dw, 0.022, h - 0.05), (sign * dw / 2, 0, 0), G, 0.006)
        box((dw - 0.12, 0.010, h - 0.20), (sign * dw / 2, -0.012, 0), G, 0.005)
        picture(0.19, 0.19, (sign * dw / 2, -0.0185, 0.24), "MAT_RvTex_carrer_placa_tension")
        turn([(0, 0), (0.024, 0), (0.022, 0.010), (0, 0.012)], STEEL, (sign * (dw - 0.055), -0.010, -0.02), (pi / 2, 0, 0), 14)
        box((0.016, 0.018, 0.105), (sign * (dw - 0.055), -0.030, -0.05), STEEL, 0.005)
        for z in (-0.45, 0.45):
            cyl(0.010, 0.09, (0, -0.006, z), STEEL, segs=8)
    with group((w / 2 - 0.006, -d / 2 - 0.004, z0 + h / 2)):
        door(-1)
    with group((-w / 2 + 0.006, -d / 2 - 0.004, z0 + h / 2), (0, 0, -1.15)):
        door(1)


def pole_transformer():
    """Transformador de pal: bidó amb aletes, aïlladors i pal de formigó amb travessers."""
    h = 7.2
    add(L.chamfered_frustum(0.34, 0.26, 0.20, 0.16, -0.0, h, 0.03, CONC, bevel=0.01))
    for z in (6.70, 5.95):
        for s in (-1, 1):
            box((1.80 if z > 6 else 1.50, 0.050, 0.080), (0, s * 0.125, z), RUST, 0.004)
        cyl(0.010, 0.34, (0, 0, z), STEEL, (pi / 2, 0, 0), 6)
    def insulator(x, y, z, k=1.0):
        turn([(0, 0), (0.016, 0), (0.016, 0.05), (0.045, 0.055), (0.050, 0.070), (0.030, 0.080), (0.042, 0.095), (0.042, 0.105), (0.026, 0.115), (0.034, 0.135), (0.030, 0.155), (0, 0.160)], "MAT_FnGlaze", (x, y, z), segs=16)
    for x in (-0.80, -0.42, 0.42, 0.80):
        insulator(x, 0, 6.735)
        box((0.05, 0.30, 0.012), (x, 0, 6.745), STEEL, 0.002)
    # Plataforma i bidó
    for s in (-1, 1):
        box((0.060, 0.95, 0.080), (s * 0.24, -0.42, 4.55), RUST, 0.004)
        rod((s * 0.24, -0.84, 4.52), (s * 0.10, -0.08, 3.85), 0.018, RUST, 8)
    box((0.66, 0.045, 0.045), (0, -0.83, 4.612), RUST, 0.003)
    box((0.66, 0.045, 0.045), (0, -0.30, 4.612), RUST, 0.003)
    c = (0, -0.56)
    turn([(0, 4.63), (0.27, 4.63), (0.285, 4.65), (0.285, 5.40), (0.310, 5.405), (0.310, 5.44), (0.26, 5.47), (0.12, 5.50), (0, 5.505)], "MAT_FnEnamelGrey", (c[0], c[1], 0), segs=32)
    for i in range(20):
        a = tau * i / 20
        if abs(cos(a - pi / 2)) < 0.25 and sin(a) > 0:
            continue
        box((0.085, 0.010, 0.58), (c[0] + 0.32 * cos(a), c[1] + 0.32 * sin(a), 5.02), "MAT_FnEnamelGrey", 0.003, (0, 0, a), 1)
    for x in (-0.14, 0.0, 0.14):
        insulator(x, c[1] - 0.02, 5.475)
        tube([(x, c[1] - 0.02, 5.63), (x * 1.6, c[1] + 0.10, 5.85), (x * 3.0, -0.10, 6.05), (x * 3.0 + 0.02, 0.0, 6.735)], 0.006, "MAT_FnCopper", 4, 5)
    for s in (-1, 1):
        pipe([(s * 0.12, -0.28, 4.80 if s > 0 else 5.20), (s * 0.05, -0.08, 4.80 if s > 0 else 5.20)], 0.020, RUST, 0, 8, 1)
    picture(0.17, 0.17, (0, -0.1475, 2.30), "MAT_RvTex_carrer_placa_tension")
    P[-1].rotation_euler = (-0.007, 0, 0)
    tube([(0.115, -0.07, 4.60), (0.135, -0.08, 3.5), (0.150, -0.085, 1.6), (0.155, -0.09, 0.012)], 0.022, GALV, 3, 8)
    for z in (0.5, 1.8, 3.1):
        ring(0.026, 0.005, (0.158 - 0.012 * z / 1.8, -0.088, z), STEEL, a=12, b=5)


# --- Desguassos ----------------------------------------------------------------

def manhole():
    """Boca de claveguera amb la tapa de fosa aixecada i recolzada a la vora."""
    turn([(0.33, 0.0), (0.52, 0.0), (0.52, 0.045), (0.50, 0.055), (0.43, 0.058), (0.425, 0.030), (0.345, 0.030), (0.335, 0.004)], IRON, segs=40)
    turn([(0, 0.003), (0.335, 0.003), (0.336, 0.008), (0, 0.008)], SHADOW, segs=32)
    for i in range(3):
        box((0.20, 0.022, 0.022), (0, 0.24 - 0.0 * i, 0.016), RUST, 0.004)
        break
    # Tapa desplaçada: es recolza al marc i a terra
    r, yaw = 0.415, -0.55
    with group((0.42 * cos(yaw), 0.42 * sin(yaw), 0.095), (0, radians(10), yaw)):
        turn([(0, -0.016), (0.39, -0.016), (r, -0.010), (r, 0.018), (r - 0.012, 0.022), (r - 0.03, 0.022), (r - 0.035, 0.016), (0, 0.016)], IRON, segs=40)
        rng = random.Random(1)
        for q, n in ((0.09, 6), (0.17, 11), (0.25, 16), (0.33, 22)):
            for i in range(n):
                a = tau * i / n + q * 3
                box((0.050, 0.022, 0.010), (q * cos(a), q * sin(a), 0.018), IRON, 0.003, (0, 0, a + (pi / 2 if i % 2 else 0)), 1)
        ring(0.045, 0.006, (0, 0, 0.019), IRON, a=20, b=6)
    with group((-0.30, -0.36, 0.068), (0, 0, -0.5)):
        tube([(-0.36, 0, 0.0), (0.20, 0, 0.0), (0.30, 0, 0.012), (0.36, 0, 0.040)], 0.012, STEEL, 3, 8)
    tuft(3, 7, (0.0, 0.525, 0.0), 0.13, GREEN, 0.03, 0.012)


def storm_drain():
    """Embornal: vorada de pedra amb boca i reixa de fosa encastada."""
    for s in (-1, 1):
        box((0.42, 0.30, 0.24), (s * 0.565, 0.13, 0.12), STONE, 0.018)
    box((0.72, 0.29, 0.085), (0, 0.13, 0.1955), STONE, 0.014)
    box((0.714, 0.10, 0.150), (0, 0.19, 0.081), SHADOW, 0.0)
    box((0.72, 0.045, 0.158), (0, 0.250, 0.079), STONE, 0.006)
    box((0.94, 0.56, 0.020), (0, -0.295, 0.010), CONC, 0.004)
    # Marc i barrots
    for s in (-1, 1):
        box((0.045, 0.46, 0.034), (s * 0.355, -0.27, 0.022), IRON, 0.005)
        box((0.67, 0.045, 0.032), (0, -0.27 + s * 0.2075, 0.0215), IRON, 0.005)
    box((0.66, 0.37, 0.006), (0, -0.27, 0.0215), SHADOW, 0.0)
    for i in range(11):
        box((0.022, 0.39, 0.024), (-0.29 + 0.058 * i, -0.27, 0.028), IRON, 0.004, (0, 0.08 if i == 7 else 0, 0), 1)
    box((0.64, 0.020, 0.018), (0, -0.27, 0.0265), IRON, 0.003)
    for i, x in enumerate((-0.24, -0.08, 0.08, 0.24)):
        box((0.022, 0.022, 0.155), (x, 0.015, 0.078), IRON, 0.004)
    rng = random.Random(6)
    for i in range(22):
        leaf((rng.uniform(-0.42, 0.42), rng.uniform(-0.50, -0.06), rng.uniform(0.042, 0.050)), (rng.uniform(-1, 1), rng.uniform(-1, 1), 0.10), rng.uniform(0.05, 0.10), 0.030, "MAT_FnLeafDry", 0.05, 3)
    tuft(5, 8, (0.35, -0.02, 0.02), 0.14, GREEN, 0.03, 0.012)


# --- Jardineres i aigua --------------------------------------------------------

def _shrub(seed, loc, r, h, n, mats):
    """Mata llenyosa: branques corbes amb fulles."""
    rng = random.Random(seed)
    for i in range(n):
        a, q = tau * i / n + rng.uniform(-0.3, 0.3), rng.uniform(0.35, 1.0)
        tip = Vector((loc[0] + cos(a) * r * q, loc[1] + sin(a) * r * q, loc[2] + h * rng.uniform(0.6, 1.0)))
        b = Vector((loc[0] + cos(a) * r * 0.15, loc[1] + sin(a) * r * 0.15, loc[2] - 0.02))
        mid = b.lerp(tip, 0.5) + Vector((0, 0, h * 0.12))
        tube([b, mid, tip], 0.007, "MAT_FnBark", 3, 5, 0.003)
        for k in range(7):
            t = 0.3 + 0.7 * k / 6
            c = (b * (1 - t) + mid * t) * (1 - t) + (mid * (1 - t) + tip * t) * t
            e = rng.uniform(0, tau)
            leaf(c, (cos(e), sin(e), rng.uniform(0.1, 0.9)), rng.uniform(0.07, 0.13), 0.045, rng.choice(mats), 0.4, 3)


def planter_concrete():
    """Jardinera de formigó amb motllures, un cantó escantellat i mates seques."""
    L_ = L.chamfered_frustum(1.02, 0.50, 1.18, 0.58, 0.05, 0.46, 0.07, CONC, bevel=0.012)
    add(L_)
    for s in (-1, 1):
        box((0.12, 0.46, 0.06), (s * 0.38, 0, 0.028), DARKC, 0.010)
    from pilot_car import cut, one_material
    rim = L.chamfered_frustum(1.26, 0.66, 1.26, 0.66, 0.45, 0.545, 0.09, CONC, bevel=0.014)
    cut(rim, [L.box((1.06, 0.46, 0.2), (0, 0, 0.50), (0, 0, 0), mat_name=CONC, bevel=0.0), L.box((0.22, 0.22, 0.16), (0.66, -0.36, 0.56), (0.5, 0.4, 0.6), mat_name=CONC, bevel=0.0)])
    one_material(rim)
    add(rim)
    for i in range(9):
        box((0.035, 0.022, 0.24), (-0.36 + 0.09 * i, -0.268, 0.25), CONC, 0.008, (radians(5.6), 0, 0))
        box((0.035, 0.022, 0.24), (-0.36 + 0.09 * i, 0.268, 0.25), CONC, 0.008, (radians(-5.6), 0, 0))

    def earth(u, v):
        return Vector(((u - 0.5) * 1.07, (v - 0.5) * 0.47, 0.495 + 0.025 * sin(u * 9) * sin(v * 7) + 0.02 * sin(u * pi)))
    sheet(earth, 12, 6, 0.004, SOIL)
    _shrub(2, (-0.30, 0.0, 0.50), 0.26, 0.48, 9, GREEN)
    _shrub(5, (0.22, 0.03, 0.50), 0.20, 0.30, 6, ("MAT_FnLeafDry", "MAT_RvLeafOlive"))
    tuft(8, 12, (0.02, -0.10, 0.51), 0.26, GREEN, 0.08, 0.016)
    tuft(9, 8, (0.42, 0.10, 0.50), 0.22, GREEN, 0.05, 0.014)
    tuft(10, 6, (-0.52, -0.30, 0.0), 0.15, GREEN, 0.03, 0.012)


def planter_iron():
    """Jardinera de ferro: copa amb nanses i peu sobre sòcol, amb geranis."""
    slab(0.46, 0.46, 0, 0.10, IRON, 0.02, 0.010)
    slab(0.38, 0.38, 0.095, 0.30, IRON, 0.02, 0.008)
    for r in range(4):
        with group((0, 0, 0.20), (0, 0, pi / 2 * r)):
            box((0.24, 0.010, 0.12), (0, -0.192, 0), IRON, 0.004)
            fan(0, -0.045, 0.085, -0.199, BRASS, 7, 0.006)
    slab(0.44, 0.44, 0.295, 0.335, IRON, 0.03, 0.010)
    turn([(0, 0.33), (0.150, 0.33), (0.140, 0.37), (0.075, 0.41), (0.060, 0.46), (0.085, 0.49), (0.062, 0.515), (0.10, 0.54), (0.24, 0.58), (0.315, 0.66), (0.330, 0.74), (0.305, 0.83), (0.300, 0.87), (0.355, 0.905), (0.375, 0.915), (0.370, 0.935), (0.325, 0.935), (0.285, 0.90), (0.28, 0.87), (0, 0.87)], IRON, segs=40)
    for i in range(20):
        a = tau * i / 20
        tube([(q * cos(a), q * sin(a), z) for q, z in ((0.10, 0.545), (0.245, 0.585), (0.318, 0.665), (0.326, 0.72))], 0.013, IRON, 2, 5, 0.018)
    for s in (-1, 1):
        tube([(s * 0.30, 0, 0.86), (s * 0.40, 0, 0.89), (s * 0.455, 0, 0.82), (s * 0.42, 0, 0.72), (s * 0.35, 0, 0.665), (s * 0.31, 0, 0.67)], 0.015, IRON, 4, 8)
    ring(0.345, 0.009, (0, 0, 0.905), BRASS, a=40, b=6)
    sheet(lambda u, v: Vector((0.29 * v * cos(tau * u), 0.29 * v * sin(tau * u), 0.905 - 0.02 * v + 0.008 * sin(u * 31))), 20, 4, 0.003, SOIL)
    _shrub(21, (0, 0, 0.90), 0.34, 0.36, 12, ("MAT_RvLeafGreen", "MAT_RvLeafOlive"))
    rng = random.Random(4)
    for i in range(9):
        a, q = tau * i / 9, rng.uniform(0.10, 0.30)
        z = 0.90 + rng.uniform(0.26, 0.42)
        c = Vector((q * cos(a), q * sin(a), z))
        tube([(c.x * 0.4, c.y * 0.4, 0.90), (c.x * 0.8, c.y * 0.8, 0.90 + (z - 0.90) * 0.6), c], 0.004, "MAT_RvLeafOlive", 2, 5)
        for k in range(10):
            e = tau * k / 10
            leaf(c, (cos(e), sin(e), 0.4 + 0.7 * (k % 3)), 0.038, 0.030, "MAT_RvFlowerRed", 0.2, 2)


def drinking_fountain():
    """Font pública de ferro: columna amb canyes, dues aixetes i pica amb reixa."""
    slab(0.92, 0.92, 0, 0.09, STONE, 0.05, 0.012)
    turn([(0, 0.085), (0.23, 0.085), (0.23, 0.13), (0.205, 0.155), (0.19, 0.17), (0.19, 0.25), (0.16, 0.28), (0, 0.28)], FOREST, segs=32)
    reeded(0.128, 0.27, 1.02, 16, FOREST)
    turn([(0.12, 1.00), (0.165, 1.02), (0.170, 1.05), (0.150, 1.07), (0.150, 1.22), (0.175, 1.245), (0.200, 1.26), (0.200, 1.29), (0.165, 1.33), (0.135, 1.42), (0.075, 1.48), (0.040, 1.50), (0.035, 1.53), (0.060, 1.56), (0.055, 1.60), (0.02, 1.64), (0, 1.645)], FOREST, segs=32)
    ring(0.168, 0.008, (0, 0, 1.034), BRASS, a=32, b=6)
    ring(0.202, 0.008, (0, 0, 1.276), BRASS, a=32, b=6)
    for s in (0, 1):
        with group((0, 0, 0), (0, 0, pi * s)):
            turn([(0, 0), (0.058, 0), (0.062, 0.010), (0.045, 0.024), (0.022, 0.030), (0, 0.030)], BRASS, (0, -0.145, 1.145), (pi / 2, 0, 0), 20)
            tube([(0, -0.16, 1.145), (0, -0.225, 1.15), (0, -0.268, 1.13), (0, -0.275, 1.085)], 0.014, BRASS, 4, 10, 0.017)
            cyl(0.010, 0.045, (0, -0.215, 1.178), BRASS, segs=10)
            tube([(-0.036, -0.215, 1.204), (0, -0.215, 1.198), (0.036, -0.215, 1.204)], 0.007, BRASS, 2, 7)
    # Pica davantera sobre permòdol
    with group((0, -0.30, 0)):
        turn([(0, 0.44), (0.05, 0.44), (0.12, 0.47), (0.185, 0.54), (0.210, 0.60), (0.222, 0.61), (0.222, 0.63), (0.200, 0.632), (0.185, 0.60), (0.12, 0.545), (0, 0.535)], FOREST, segs=32)
        tube([(0, 0.0, 0.45), (0, 0.04, 0.36), (0, 0.12, 0.30)], 0.030, FOREST, 3, 10, 0.022)
        for i in range(7):
            x = -0.135 + 0.045 * i
            q = (0.175 ** 2 - x * x) ** 0.5
            box((0.010, 2 * q, 0.008), (x, 0, 0.592), IRON, 0.002)
        box((0.34, 0.010, 0.010), (0, 0, 0.590), IRON, 0.002)
    for i in range(5):
        box((0.018, 0.30, 0.012), (-0.10 + 0.05 * i, -0.30, 0.092), IRON, 0.003)


def stone_trough():
    """Abeurador de pedra amb frontó, broc de bronze i aigua verdosa."""
    from pilot_car import cut, one_material
    t = L.box((2.20, 0.78, 0.52), (0, -0.10, 0.26), (0, 0, 0), mat_name=STONE, bevel=0.030, segs=2)
    cut(t, [L.box((1.88, 0.48, 0.44), (0, -0.10, 0.36), (0, 0, 0), mat_name=STONE, bevel=0.04)])
    one_material(t)
    L._shade(t, 35.0)
    add(t)
    slab(2.36, 0.94, 0.0, 0.07, STONE, 0.03, 0.012, (0, -0.10))
    box((1.90, 0.50, 0.005), (0, -0.10, 0.415), "MAT_RvWater", 0.0)
    box((1.86, 0.46, 0.012), (0, -0.10, 0.152), "MAT_RvMoss", 0.0)
    # Frontó de carreus
    for j, (z, n) in enumerate(((0.66, 3), (0.90, 2), (1.14, 3))):
        wd = 1.30
        cuts = {3: (0.42, 0.46, 0.42), 2: (0.66, 0.64)}[n]
        x = -wd / 2
        for i, c in enumerate(cuts):
            box((c - 0.007, 0.26 - 0.004 * ((i + j) % 2), 0.235), (x + c / 2, 0.40, z), STONE, 0.014)
            x += c
    box((1.25, 0.235, 0.75), (0, 0.40, 0.89), CONC, 0.0)
    box((1.27, 0.24, 0.56), (0, 0.40, 0.28), STONE, 0.010)
    box((1.44, 0.34, 0.07), (0, 0.40, 1.292), STONE, 0.016)
    arch = [(0.52 * cos(a), 1.32 + 0.30 * sin(a)) for a in (pi * i / 14 for i in range(15))]
    plate(arch, 0.24, 0.40, STONE, 0.014)
    turn([(0, 0), (0.10, 0), (0.105, 0.014), (0.080, 0.026), (0.050, 0.030), (0, 0.030)], STONE, (0, 0.285, 1.46), (pi / 2, 0, 0), 24)
    # Mascaró i broc
    turn([(0, 0), (0.115, 0), (0.12, 0.016), (0.09, 0.040), (0.045, 0.052), (0, 0.054)], "MAT_FnBronzeDark", (0, 0.272, 0.88), (pi / 2, 0, 0), 28)
    for i in range(12):
        a = tau * i / 12
        box((0.070, 0.022, 0.026), (0.125 * cos(a), 0.266, 0.88 + 0.125 * sin(a)), "MAT_FnBronzeDark", 0.008, (0, -a, 0), 1)
    tube([(0, 0.25, 0.86), (0, 0.17, 0.865), (0, 0.08, 0.845), (0, 0.045, 0.80)], 0.018, "MAT_FnCopper", 4, 12, 0.021)
    # Molsa i herba
    for i, (x, y) in enumerate(((-0.85, -0.52), (0.6, -0.55), (1.02, 0.30), (-0.95, 0.36))):
        tuft(30 + i, 8, (x, y, 0.0), 0.20, GREEN, 0.05, 0.014)


ASSETS = {
    "RV_RoadworksBarrier": (roadworks_barrier, "Tanca d'obres a franges amb fanal", "terra", ["carrer", "obres", "control"]),
    "RV_TrafficCones": (cones, "Cons de carretera i balisa amb llum", "terra", ["carrer", "obres", "control"]),
    "RV_RoadTrench": (trench, "Plataforma d'obra amb rasa, canonada, munt de terra i pala (0,42 m d'alt)", "terra", ["carrer", "obres", "clavegueram"]),
    "RV_ElectricCabinet": (electric_cabinet, "Armari elèctric amb una porta oberta", "terra", ["carrer", "fàbrica", "electricitat"]),
    "RV_PoleTransformer": (pole_transformer, "Transformador de pal amb aïlladors, de 7,2 m", "terra", ["carrer", "camp", "electricitat"]),
    "RV_ManholeOpen": (manhole, "Boca de claveguera amb la tapa aixecada", "terra", ["carrer", "clavegueram"]),
    "RV_StormDrain": (storm_drain, "Embornal de vorada amb reixa i fulles", "terra", ["carrer", "clavegueram", "aigua"]),
    "RV_PlanterConcrete": (planter_concrete, "Jardinera de formigó escantellada amb mates", "terra", ["carrer", "plaça", "parc", "jardí"]),
    "RV_PlanterIronUrn": (planter_iron, "Jardinera de ferro en copa amb geranis", "terra", ["carrer", "plaça", "parc", "jardí", "mansió"]),
    "RV_DrinkingFountain": (drinking_fountain, "Font pública de ferro amb dues aixetes", "terra", ["carrer", "plaça", "parc", "aigua"]),
    "RV_StoneTrough": (stone_trough, "Abeurador de pedra amb frontó i broc", "terra", ["carrer", "poble", "camp", "aigua"]),
}
