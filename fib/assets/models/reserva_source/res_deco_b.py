"""Objectes art déco de la reserva: ràdio, gramòfon, telèfon, rellotge, globus, plantes i vestidor."""
import random
from math import cos, pi, sin, tau

from furn_lib import ball, bar, box, cushion, cyl, group, picture, pipe, ring, sheet
from mathutils import Vector
from res_deco_lib import (turn, ALA, BAKE, BURL, CHR, EB, G, GA, GC, GG, INK, IVORY, JADE, LAC, M, MAH, MG, PAPER, VK, W, arc, arc_band, boa, fan, frond, fused, horn,
                          limb, printed_grid, rays, reeded, slab, spirits, stack, tumbler, xz, yz)

FAMILY = "artdeco"
DISC = (pi / 2, 0, 0)
IRON = "MAT_FnBronzeDark"


def gramophone():
    """Gramòfon de trompa de pètals, amb disc, braç i manovella."""
    for w, z0, z1, m in ((0.42, 0.0, 0.030, MAH), (0.375, 0.028, 0.130, BURL), (0.40, 0.128, 0.152, MAH)):
        slab(w, w, z0, z1, m, 0.03, 0.005)
    slab(0.381, 0.381, 0.036, 0.042, GG, 0.032, 0.001)
    slab(0.381, 0.381, 0.116, 0.122, GG, 0.032, 0.001)
    for s in (-1, 1):
        for t in (-1, 1):
            turn([(0, 0), (0.018, 0), (0.020, 0.004), (0.017, 0.105), (0, 0.105)], EB, (s * 0.176, t * 0.176, 0.0262), segs=12)
            ball(0.012, (s * 0.19, t * 0.19, 0.006), G, segs=10)
    fan(0, 0.052, 0.062, -0.187, GG, 9, 0.004)
    turn([(0, 0.150), (0.148, 0.150), (0.150, 0.153), (0.150, 0.165), (0, 0.165)], CHR, (-0.01, -0.02, 0), segs=40)
    turn([(0, 0.164), (0.1455, 0.164), (0.1455, 0.1675), (0, 0.1675)], "MAT_FnFeltRed", (-0.01, -0.02, 0), segs=40)
    prof = [(0, 0.1665), (0.140, 0.1665), (0.1415, 0.168)] + [(0.139 - 0.0155 * i / 2, 0.1698 if i % 2 == 0 else 0.1689) for i in range(11)] + [(0.05, 0.1689), (0, 0.1689)]
    turn(prof, BAKE, (-0.01, -0.02, 0), segs=40, angle=10)
    turn([(0, 0.168), (0.046, 0.168), (0.046, 0.1700), (0, 0.1700)], "MAT_FnFeltRed", (-0.01, -0.02, 0), segs=28)
    cyl(0.0035, 0.013, (-0.01, -0.02, 0.1715), CHR, segs=8)
    # Suport del darrere, braç i trompa
    turn([(0, 0.150), (0.040, 0.150), (0.042, 0.156), (0.026, 0.166), (0.020, 0.185), (0.020, 0.215), (0.026, 0.222), (0, 0.222)], G, (0.12, 0.13, 0), segs=20)
    pipe([(0.12, 0.13, 0.205), (0.15, 0.06, 0.222), (0.135, -0.03, 0.225), (0.085, -0.075, 0.205)], 0.010, G, 0.05, 10, 5, 0.007)
    turn([(0, -0.009), (0.024, -0.009), (0.027, -0.005), (0.027, 0.005), (0.024, 0.009), (0, 0.009)], CHR, (0.078, -0.082, 0.194), (1.25, 0, 0.7), segs=20)
    cyl(0.0014, 0.024, (0.073, -0.084, 0.178), CHR, (0.35, 0, 0), 6)
    horn([(0.12, 0.135, 0.205), (0.12, 0.175, 0.27), (0.105, 0.185, 0.36), (0.075, 0.13, 0.455), (0.02, 0.02, 0.525), (-0.05, -0.12, 0.585)],
         [0.016, 0.020, 0.028, 0.046, 0.095, 0.215], 10, G, rim=GG)
    ring(0.0215, 0.005, (0.12, 0.170, 0.262), GG, (0.5, 0, 0), a=20, b=6)
    # Manovella
    pipe([(0.180, 0.02, 0.085), (0.235, 0.02, 0.085), (0.240, 0.02, 0.030)], 0.0055, CHR, 0.012, 8, 3)
    turn([(0, 0), (0.008, 0), (0.012, 0.012), (0.011, 0.030), (0.006, 0.040), (0, 0.040)], EB, (0.240, 0.02, 0.034), (0, pi / 2, 0), segs=12)
    turn([(0, 0), (0.016, 0), (0.014, 0.006), (0, 0.007)], G, (0.187, 0.02, 0.085), (0, pi / 2, 0), segs=14)


def _ogive(w, spring, top, n=9):
    """Contorn d'arc apuntat des de la base."""
    left = [(-w / 2 + (w / 2) * (1 - cos(pi / 2 * i / n)) ** 1.25, spring + (top - spring) * sin(pi / 2 * i / n)) for i in range(n + 1)]
    return left


def cathedral_radio():
    """Ràdio de capella: arc apuntat d'arrel, tela daurada amb traceria i dial encès."""
    def outline(w, z0, spring, top):
        a = _ogive(w, spring, top)
        return [(-w / 2, z0)] + a + [(-x, z) for x, z in a[-2::-1]] + [(w / 2, z0)]
    slab(0.40, 0.27, 0.0, 0.032, EB, 0.02, 0.004)
    slab(0.375, 0.255, 0.030, 0.050, W, 0.02, 0.004)
    xz(outline(0.355, 0.048, 0.27, 0.520), -0.105, 0.112, W, 0.006)
    xz(outline(0.325, 0.052, 0.27, 0.498), -0.116, -0.100, BURL, 0.004)
    o = outline(0.340, 0.052, 0.27, 0.509)
    pipe([(x, -0.1075, z) for x, z in o], 0.006, EB, 0.0, 8, 1)
    # Finestra de la tela amb traceria
    xz(outline(0.236, 0.235, 0.300, 0.452), -0.1185, -0.112, "MAT_RvSilkGold")
    pipe([(x, -0.118, z) for x, z in outline(0.240, 0.233, 0.300, 0.456)] + [(-0.12, -0.118, 0.233)], 0.0055, EB, 0.0, 8, 1)
    for x, h in ((-0.06, 0.402), (0.0, 0.450), (0.06, 0.402)):
        box((0.011, 0.012, h - 0.239), (x, -0.1195, (h + 0.239) / 2), W, 0.003)
    for x in (-0.09, -0.03, 0.03, 0.09):
        pipe([(x - 0.028, -0.120, 0.300), (x - 0.018, -0.120, 0.335), (x, -0.120, 0.352), (x + 0.018, -0.120, 0.335), (x + 0.028, -0.120, 0.300)], 0.0045, W, 0.02, 6, 3)
    rays(0, 0.2375, -0.1235, 0.020, (0.060, 0.045), 9, 0.010, 0.006, GG, 0.12, pi - 0.12)
    arc_band(0, 0.2375, 0.0, 0.021, 0, pi, -0.130, -0.115, GG, 12)
    # Dial de mitja lluna i comandaments
    arc_band(0, 0.150, 0.0, 0.058, 0, pi, -0.1205, -0.1115, ALA, 18)
    arc_band(0, 0.1475, 0.0585, 0.0695, 0, pi, -0.125, -0.109, GG, 18)
    box((0.134, 0.0125, 0.010), (0, -0.1187, 0.146), GG, 0.002)
    for i in range(9):
        a = 0.25 + (pi - 0.5) * i / 8
        bar((0.043 * cos(a), -0.1212, 0.150 + 0.043 * sin(a)), (0.052 * cos(a), -0.1212, 0.150 + 0.052 * sin(a)), 0.0022, 0.0022, INK, 0.0)
    bar((0, -0.1225, 0.153), (0.026, -0.1225, 0.190), 0.0028, 0.0022, "MAT_RvPlasticRed", 0.0)
    for x, r in ((-0.10, 0.019), (0.0, 0.023), (0.10, 0.019)):
        turn([(0, -0.003), (r * 1.15, -0.003), (r * 1.15, 0.003), (r, 0.005), (r * 0.92, 0.024), (r * 0.75, 0.029), (0, 0.028)], BAKE, (x, -0.1155, 0.096), DISC, segs=18)
        box((0.0025, 0.004, r * 0.7), (x, -0.1445, 0.096 + r * 0.45), IVORY, 0.0)
    # Darrere: tapa de cartró amb ranures i cable
    xz(outline(0.300, 0.075, 0.27, 0.470), 0.110, 0.1165, "MAT_FnCard")
    for i in range(6):
        box((0.17 - 0.012 * i, 0.003, 0.008), (0, 0.1165, 0.23 + 0.028 * i), INK, 0.0)
    pipe([(0.08, 0.114, 0.10), (0.09, 0.145, 0.06), (0.05, 0.165, 0.0045), (-0.08, 0.180, 0.0045), (-0.13, 0.165, 0.0045)], 0.0042, "MAT_FnRubber", 0.03, 6, 4)


def desk_fan():
    """Ventilador de taula amb gàbia de raigs i peu esglaonat."""
    turn([(0, 0), (0.100, 0), (0.104, 0.005), (0.104, 0.018), (0.080, 0.024), (0.078, 0.036), (0.052, 0.042), (0.030, 0.060), (0.018, 0.10), (0.016, 0.16), (0, 0.16)], LAC, segs=32, angle=30)
    for r, z in ((0.102, 0.020), (0.077, 0.038)):
        ring(r, 0.0035, (0, 0, z), GG, a=32, b=6)
    pipe([(0, 0, 0.14), (0, 0.035, 0.20), (0, 0.045, 0.245)], 0.012, GG, 0.04, 10, 4)
    turn([(0, 0), (0.013, 0), (0.013, 0.006), (0.007, 0.010), (0, 0.011)], IVORY, (0, -0.066, 0.040), (0.5, 0, 0), segs=12)
    with group((0, 0, 0.29), (-0.14, 0, 0)):
        turn([(0, -0.115), (0.022, -0.112), (0.046, -0.095), (0.052, -0.06), (0.052, 0.0), (0.040, 0.018), (0.012, 0.022), (0.012, 0.055), (0, 0.055)], LAC, (0, 0, 0), DISC, segs=24, smooth=2)
        for y in (0.030, 0.055, 0.080):
            ring(0.0525 - (0.004 if y > 0.07 else 0), 0.003, (0, y, 0), GG, (pi / 2, 0, 0), a=24, b=6)
        turn([(0, 0.050), (0.030, 0.050), (0.030, 0.062), (0.018, 0.078), (0, 0.082)], GG, (0, 0, 0), DISC, segs=20)
        for i in range(4):
            a0 = tau * i / 4 + 0.3

            def blade(u, v, a0=a0):
                r = 0.026 + 0.122 * v
                wd = 0.34 + 0.62 * sin(pi * min(1, v * 0.80 + 0.12))
                a = a0 + (u - 0.5) * wd + 0.18 * v
                return r * cos(a), -0.056 + (u - 0.5) * 0.034, r * sin(a)
            sheet(blade, 6, 8, 0.0018, G, 60)
        R = 0.170
        ring(R, 0.0050, (0, -0.056, 0), GG, (pi / 2, 0, 0), a=48, b=8)
        n = 32
        for i in range(n):
            a = tau * i / n
            c, s = cos(a), sin(a)
            r0 = 0.030 if i % 2 == 0 else 0.072
            pipe([(r0 * c, -0.103, r0 * s), (0.115 * c, -0.100, 0.115 * s), (R * c, -0.057, R * s)], 0.0013, GG, 0.05, 4, 3)
            if i % 2 == 0:
                pipe([(0.045 * c, -0.010, 0.045 * s), (0.120 * c, -0.012, 0.120 * s), (R * c, -0.055, R * s)], 0.0013, GG, 0.05, 4, 3)
        ring(0.072, 0.0018, (0, -0.1025, 0), GG, (pi / 2, 0, 0), a=32, b=5)
        ring(0.118, 0.0018, (0, -0.0985, 0), GG, (pi / 2, 0, 0), a=36, b=5)
        turn([(0, 0.099), (0.032, 0.099), (0.034, 0.103), (0.026, 0.109), (0, 0.111)], LAC, (0, 0, 0), DISC, segs=24)
        rays(0, 0, -0.1085, 0.006, (0.024, 0.016), 16, 0.0045, 0.0025, GG)


def mantel_clock():
    """Rellotge de sobretaula de gratacel: marbre negre, verd i raigs daurats."""
    slab(0.40, 0.135, 0.0, 0.028, M, 0.01, 0.003)
    slab(0.404, 0.139, 0.009, 0.015, GG, 0.011, 0.001)
    slab(0.355, 0.115, 0.026, 0.045, M, 0.01, 0.003)
    for s in (-1, 1):
        for x, w, h, d, m in ((0.092, 0.036, 0.215, 0.090, M), (0.126, 0.036, 0.155, 0.080, MG), (0.158, 0.032, 0.095, 0.070, M)):
            box((w, d, h), (s * x, 0, 0.043 + h / 2), m, 0.0025)
            box((w - 0.006, d - 0.006, 0.005), (s * x, 0, 0.043 + h + 0.0018), GG, 0.001)
    box((0.152, 0.100, 0.265), (0, 0, 0.1755), M, 0.003)
    for w, d, z0, z1, m in ((0.112, 0.082, 0.306, 0.328, MG), (0.074, 0.064, 0.326, 0.346, M), (0.040, 0.046, 0.344, 0.360, GG)):
        slab(w, d, z0, z1, m, 0.004, 0.002)
    turn([(0, 0.0), (0.011, 0.002), (0.014, 0.014), (0.007, 0.026), (0.003, 0.050), (0, 0.052)], GG, (0, 0, 0.359), segs=14)
    zc = 0.225
    rays(0, zc, -0.0497, 0.055, (0.082, 0.070), 28, 0.010, 0.004, GG)
    turn([(0, 0.045), (0.052, 0.045), (0.058, 0.052), (0.056, 0.060), (0.050, 0.061), (0.048, 0.056), (0, 0.056)], GG, (0, 0, zc), DISC, segs=36, angle=40)
    turn([(0, 0.050), (0.0485, 0.050), (0.0485, 0.0575), (0, 0.0575)], IVORY, (0, 0, zc), DISC, segs=36)
    for i in range(12):
        a = tau * i / 12
        r0 = 0.030 if i % 3 == 0 else 0.036
        bar((r0 * cos(a), -0.0578, zc + r0 * sin(a)), (0.0445 * cos(a), -0.0578, zc + 0.0445 * sin(a)), 0.0038 if i % 3 == 0 else 0.0022, 0.0014, INK, 0.0)
    for a, ln, w in ((2.05, 0.026, 0.0045), (0.62, 0.038, 0.003)):
        bar((-0.006 * cos(a), -0.0600, zc - 0.006 * sin(a)), (ln * cos(a), -0.0600, zc + ln * sin(a)), w, 0.0012, INK, 0.0)
    cyl(0.0035, 0.005, (0, -0.0605, zc), GG, DISC, 10)
    fan(0, 0.062, 0.060, -0.0495, GG, 9, 0.006)
    turn([(0, 0), (0.050, 0), (0.052, 0.004), (0.046, 0.010), (0, 0.012)], G, (0, 0.049, zc), (-pi / 2, 0, 0), segs=28)
    cyl(0.005, 0.014, (0.018, 0.066, zc), GG, DISC, 8)


def telephone():
    """Telèfon de baquelita amb disc, forquilla i cordó enrotllat."""
    stack([(0.205, 0.180, 0.035, 0.0), (0.212, 0.187, 0.038, 0.006), (0.212, 0.187, 0.038, 0.018), (0.190, 0.165, 0.040, 0.030, 0.004), (0.150, 0.125, 0.040, 0.070, 0.016),
           (0.118, 0.092, 0.034, 0.105, 0.024), (0.112, 0.080, 0.030, 0.118, 0.026), (0.104, 0.070, 0.026, 0.122, 0.026)], LAC, 6, 50, 3)
    stack([(0.214, 0.189, 0.0385, 0.0125), (0.2155, 0.1905, 0.039, 0.0145), (0.214, 0.189, 0.0385, 0.0165)], GG, 6)
    for s in (-1, 1):   # forquilla
        stack([(0.026, 0.050, 0.010, 0.115, 0.026), (0.028, 0.056, 0.011, 0.128, 0.026)], LAC, 4)
        with group((s * 0.043, 0.026, 0.118)):
            stack([(0.024, 0.060, 0.010, 0.0), (0.024, 0.066, 0.010, 0.012)], LAC, 4)
            for q in (-1, 1):
                pipe([(0, q * 0.020, 0.008), (0, q * 0.026, 0.022), (0, q * 0.034, 0.036)], 0.0055, GG, 0.01, 8, 3)
    # Disc inclinat
    with group((0, -0.052, 0.0655), (0.93, 0, 0)):
        turn([(0, -0.03), (0.050, -0.03), (0.050, 0.004), (0.047, 0.007), (0, 0.007)], LAC, segs=32)
        turn([(0, 0.006), (0.044, 0.006), (0.044, 0.0085), (0, 0.0085)], IVORY, segs=32)
        turn([(0.0, 0.0120), (0.0195, 0.0120), (0.0205, 0.0150), (0.0165, 0.0170), (0, 0.0170)], GG, segs=24)
        turn([(0.0385, 0.0118), (0.0435, 0.0118), (0.0440, 0.0140), (0.0400, 0.0155), (0.0385, 0.0118)], GG, segs=32)
        for i in range(13):
            a = -0.5 + tau * 0.86 * i / 12
            box((0.022, 0.0040 if 0 < i < 12 else 0.012, 0.0028), (0.0295 * cos(a), 0.0295 * sin(a), 0.0134), GG, 0.0008, (0, 0, a))
        cyl(0.0105, 0.0020, (0, 0, 0.0175), PAPER, segs=18)
        pipe([(0.040, -0.028, 0.012), (0.043, -0.026, 0.021), (0.034, -0.020, 0.019)], 0.0018, CHR, 0.004, 6, 2)
    # Auricular
    z = 0.168
    limb([(-0.098, 0.026, z - 0.012, 0.012, 0.012), (-0.080, 0.026, z + 0.004, 0.013, 0.012), (-0.045, 0.026, z + 0.012, 0.0125, 0.0115), (0, 0.026, z + 0.014, 0.012, 0.011),
          (0.045, 0.026, z + 0.012, 0.0125, 0.0115), (0.080, 0.026, z + 0.004, 0.013, 0.012), (0.098, 0.026, z - 0.012, 0.012, 0.012)], LAC, 12, 4, (0, 1, 0))
    for s in (-1, 1):
        with group((s * 0.097, 0.026, z - 0.010), (0, s * 0.18, 0)):
            turn([(0, -0.030), (0.022, -0.030), (0.029, -0.022), (0.029, -0.012), (0.022, 0.000), (0.012, 0.010), (0, 0.012)], LAC, segs=22, smooth=2)
            ring(0.0288, 0.0022, (0, 0, -0.016), GG, a=24, b=6)
    helix = []
    for i in range(150):
        t = i / 149
        a = tau * 17 * t
        c = Vector((-0.115 - 0.035 * sin(pi * t), 0.026 + 0.075 * t, 0.140 * (1 - t) ** 2.4 + 0.0095 + 0.018 * t))
        helix.append(c + Vector((0.0065 * cos(a), 0.0065 * sin(a) * 0.8, 0.0045 * sin(a))))
    pipe(helix + [(-0.09, 0.090, 0.022), (-0.06, 0.080, 0.022)], 0.0018, "MAT_FnRubber", 0.0, 4, 1)


def typewriter():
    """Màquina d'escriure daurada amb full a mig escriure."""
    stack([(0.315, 0.330, 0.020, 0.012), (0.325, 0.340, 0.022, 0.020), (0.325, 0.340, 0.022, 0.038), (0.312, 0.328, 0.020, 0.046)], LAC, 4)
    for s in (-1, 1):
        for y in (-0.13, 0.13):
            turn([(0, 0), (0.014, 0), (0.016, 0.004), (0.012, 0.014), (0, 0.014)], "MAT_FnRubber", (s * 0.135, y, 0), segs=12)
        side = [(-0.02, 0.042), (0.158, 0.042), (0.158, 0.150), (0.140, 0.165), (0.050, 0.165), (0.010, 0.145), (-0.012, 0.100)]
        yz(side, min(s * 0.130, s * 0.156), max(s * 0.130, s * 0.156), GG, 0.006)
        yz([(0.02, 0.060), (0.14, 0.060), (0.14, 0.140), (0.055, 0.146), (0.025, 0.128)], min(s * 0.1545, s * 0.1585), max(s * 0.1545, s * 0.1585), LAC, 0.001)
    box((0.262, 0.014, 0.115), (0, 0.150, 0.100), GG, 0.004)
    yz([(-0.030, 0.044), (0.020, 0.044), (0.035, 0.128), (0.018, 0.136), (-0.022, 0.082)], -0.131, 0.131, GG, 0.005)
    rays(0, 0.052, -0.0285, 0.010, (0.0, ), 1, 0.001, 0.0, GG) if False else None
    # Cistella de tipus en ventall
    for i in range(23):
        a = pi * (0.06 + 0.88 * i / 22)
        pipe([(0.090 * cos(a), 0.045 - 0.030 * sin(a), 0.132), (0.050 * cos(a), 0.060 - 0.012 * sin(a), 0.140), (0.012 * cos(a), 0.078, 0.152)], 0.0016, CHR, 0.01, 4, 2)
    arc_pts = [(0.095 * cos(pi * i / 14), 0.043 - 0.034 * sin(pi * i / 14), 0.133) for i in range(15)]
    pipe(arc_pts, 0.0055, LAC, 0.0, 6, 1)
    for s in (-1, 1):
        turn([(0, 0), (0.028, 0), (0.028, 0.003), (0.010, 0.004), (0.010, 0.012), (0.028, 0.013), (0.028, 0.016), (0, 0.017)], GG, (s * 0.096, 0.085, 0.1645), segs=20)
        pipe([(s * 0.070, 0.082, 0.173), (s * 0.03, 0.078, 0.166), (0, 0.080, 0.164)], 0.0022, INK, 0.02, 4, 2)
    # Quatre files de tecles
    for row in range(4):
        y, z = -0.142 + 0.031 * row, 0.060 + 0.0135 * row
        n = 11 if row % 2 else 10
        for i in range(n):
            x = (i - (n - 1) / 2) * 0.0245
            turn([(0, 0), (0.0095, 0), (0.0100, 0.0015), (0.0095, 0.0045), (0.0078, 0.0045), (0.0076, 0.0035), (0, 0.0035)], GG, (x, y, z), segs=10)
            cyl(0.0074, 0.002, (x, y, z + 0.0032), IVORY, segs=10)
            bar((x, y, z), (x * 0.95, y + 0.045, 0.044), 0.0025, 0.0035, IRON, 0.0)
    box((0.150, 0.014, 0.007), (0, -0.168, 0.055), LAC, 0.003)
    for s in (-1, 1):
        bar((s * 0.06, -0.168, 0.053), (s * 0.06, -0.140, 0.043), 0.004, 0.004, IRON, 0.0)
    # Carro
    with group((0.022, 0, 0)):
        box((0.330, 0.045, 0.014), (0, 0.118, 0.172), GG, 0.004)
        cyl(0.0205, 0.300, (0, 0.108, 0.198), "MAT_FnRubber", (0, pi / 2, 0), 24)
        for s in (-1, 1):
            yz([(0.075, 0.170), (0.148, 0.170), (0.148, 0.205), (0.130, 0.226), (0.095, 0.226), (0.075, 0.205)], min(s * 0.150, s * 0.165), max(s * 0.150, s * 0.165), LAC, 0.004)
            turn([(0, 0), (0.006, 0), (0.006, 0.010), (0.017, 0.012), (0.018, 0.028), (0.014, 0.032), (0, 0.032)], BAKE, (s * 0.164, 0.108, 0.198), (0, s * pi / 2, 0), segs=16)
        pipe([(-0.160, 0.095, 0.224), (-0.180, 0.06, 0.232), (-0.195, 0.01, 0.222)], 0.0045, CHR, 0.02, 8, 4)
        cyl(0.006, 0.27, (0, 0.090, 0.222), CHR, (0, pi / 2, 0), 10)

        def page(u, v):
            if v < 0.25:
                a = -0.7 + 2.0 * v / 0.25
                return -0.105 + 0.21 * u, 0.108 - 0.0218 * sin(a + 0.3), 0.198 + 0.0218 * cos(a - pi / 2 + 0.6)
            t = (v - 0.25) / 0.75
            return -0.105 + 0.21 * u, 0.092 + 0.105 * t + 0.02 * t * t, 0.215 + 0.165 * t - 0.045 * t ** 3
        sheet(lambda u, v: page(u, 0.25 + 0.75 * v), 4, 9, 0.0006, PAPER)
        for i in range(5):
            t = 0.30 + 0.09 * i
            y, z = 0.092 + 0.105 * t + 0.02 * t * t, 0.215 + 0.165 * t - 0.045 * t ** 3
            box((0.150 - (0.06 if i == 0 else 0.0), 0.0009, 0.0030), (-0.008 - (0.03 if i == 0 else 0.0), y - 0.0010, z), INK, 0.0, (-0.62, 0, 0))


def _globe(r, mat, lat0, lat1, nu=32, nv=10, flip=False):
    """Casquet esfèric amb el mapa imprès entre dues latituds."""
    def at(u, v):
        la, lo = lat0 + (lat1 - lat0) * v, tau * u
        return r * cos(la) * cos(lo), r * cos(la) * sin(lo), r * sin(la)
    return printed_grid(at, lambda u, v: (u, (lat0 + (lat1 - lat0) * v) / pi + 0.5), nu, nv, mat)


MAP = "MAT_RvTex_globo_antiguo"


def globe_bar():
    """Globus bar: mig món obert amb ampolles a dins, sobre trespeus amb prestatge."""
    R, zc = 0.265, 0.62
    for k in range(3):
        a = tau * k / 3 + pi / 2
        c, s = cos(a), sin(a)
        pipe([(0.292 * c, 0.292 * s, zc + 0.005), (0.255 * c, 0.255 * s, 0.42), (0.17 * c, 0.17 * s, 0.26), (0.22 * c, 0.22 * s, 0.10), (0.27 * c, 0.27 * s, 0.03)], 0.021, MAH, 0.14, 12, 6, 0.016)
        turn([(0, 0), (0.018, 0), (0.024, 0.010), (0.024, 0.026), (0.017, 0.040), (0, 0.040)], G, (0.27 * c, 0.27 * s, 0), segs=14)
        turn([(0, -0.02), (0.024, -0.02), (0.028, 0), (0.024, 0.02), (0, 0.02)], G, (0.289 * c, 0.289 * s, zc + 0.002), segs=14)
    turn([(0, 0), (0.185, 0), (0.192, 0.005), (0.192, 0.018), (0.18, 0.022), (0, 0.022)], MAH, (0, 0, 0.215), segs=36, angle=30)
    ring(0.190, 0.004, (0, 0, 0.2265), GG, a=36, b=6)
    turn([(R + 0.006, -0.016), (0.318, -0.016), (0.324, -0.008), (0.324, 0.010), (0.316, 0.016), (R + 0.006, 0.016), (R + 0.006, -0.016)], MAH, (0, 0, zc), segs=48, angle=30)
    turn([(0.278, 0.0155), (0.310, 0.0155), (0.310, 0.0180), (0.278, 0.0180), (0.278, 0.0155)], GG, (0, 0, zc), segs=48)
    with group((0, 0, zc)):
        _globe(R, MAP, -pi / 2 + 0.05, 0.0)
        turn([(R - 0.018, -0.012), (R + 0.003, -0.012), (R + 0.003, 0.0045), (R - 0.018, 0.0045), (R - 0.018, -0.012)], G, segs=40)
        turn([(0, -0.262), (0.05, -0.27), (0.035, -0.285), (0.010, -0.295), (0, -0.31)], G, segs=16)
        # Interior: safata lacada amb forats per a les ampolles
        turn([(0, -0.085), (R - 0.020, -0.085), (R - 0.017, -0.004), (R - 0.023, -0.004), (R - 0.028, -0.075), (0, -0.075)], "MAT_FnVelvetRed", segs=36)
        for i, k in enumerate((1, 2, 4, 3)):
            a = 0.5 + i * tau / 5.2
            spirits(0.085 * cos(a), 0.085 * sin(a), -0.0755, k, 0.92)
        for i in range(5):
            a = 0.1 + i * 0.52 - 2.4
            tumbler(0.172 * cos(a), 0.172 * sin(a), -0.0755, 0.88, None)
        spirits(0.0, -0.012, -0.0755, 5, 0.95)
    # Tapa oberta sobre la frontissa del darrere
    with group((0, R + 0.008, zc + 0.014), (-1.75, 0, 0)):
        with group((0, -R - 0.004, 0)):
            _globe(R, MAP, 0.0, pi / 2 - 0.05)
            turn([(R - 0.010, -0.004), (R + 0.003, -0.004), (R + 0.003, 0.010), (R - 0.010, 0.010), (R - 0.010, -0.004)], G, segs=40)
            turn([(0, 0.262), (0.05, 0.27), (0.03, 0.28), (0.012, 0.30), (0, 0.305)], G, segs=16)
            turn([(0.003, 0.250), (0.12, 0.225), (0.20, 0.158), (0.245, 0.060), (R - 0.0095, 0.004), (R - 0.0060, 0.004), (0.249, 0.062), (0.204, 0.162), (0.123, 0.2285), (0.003, 0.2545)], BURL, segs=32, angle=70)
    for s in (-1, 1):
        cyl(0.007, 0.05, (s * 0.05, R + 0.010, zc + 0.016), G, (0, pi / 2, 0), 10)


def desk_globe():
    """Globus terraqüi de despatx amb meridià daurat i peu esglaonat."""
    turn([(0, 0), (0.090, 0), (0.094, 0.004), (0.094, 0.016), (0.070, 0.022), (0.068, 0.034), (0.040, 0.040), (0.018, 0.060), (0.013, 0.085), (0, 0.085)], LAC, segs=32, angle=30)
    ring(0.092, 0.0035, (0, 0, 0.018), GG, a=32, b=6)
    ring(0.067, 0.0030, (0, 0, 0.036), GG, a=32, b=6)
    turn([(0, -0.010), (0.018, -0.008), (0.021, 0), (0.018, 0.008), (0, 0.010)], GG, (0, 0, 0.088), segs=16)
    with group((0, 0, 0.245), (0, 0.41, 0)):
        _globe(0.130, MAP, -pi / 2 + 0.06, pi / 2 - 0.06, 32, 18)
        for s in (-1, 1):
            turn([(0, 0), (0.016, 0), (0.012, 0.008), (0.005, 0.012), (0.005, 0.026), (0.009, 0.030), (0, 0.036)], G, (0, 0, s * 0.128), (0 if s > 0 else pi, 0, 0), segs=12)
        arc_band(0, 0, 0.140, 0.150, -pi / 2 - 0.06, pi / 2 + 0.06, -0.006, 0.006, GG, 30)
    bar((0.0, 0, 0.094), (0.02, 0, 0.104), 0.012, 0.012, GG, 0.002)


def fern_pedestal():
    """Pedestal esglaonat de marbre verd amb falguera frondosa."""
    slab(0.42, 0.42, 0.0, 0.055, M, 0.02, 0.006)
    slab(0.36, 0.36, 0.053, 0.105, M, 0.02, 0.006)
    slab(0.367, 0.367, 0.058, 0.066, GG, 0.022, 0.001)
    slab(0.27, 0.27, 0.103, 0.86, MG, 0.02, 0.005)
    for k in range(4):
        with group((0, 0, 0), (0, 0, k * pi / 2)):
            for x, h in ((-0.075, 0.46), (-0.05, 0.54), (-0.025, 0.62), (0.025, 0.62), (0.05, 0.54), (0.075, 0.46)):
                box((0.009, 0.010, h), (x, -0.136, 0.104 + h / 2), GG, 0.002)
            fan(0, 0.735, 0.085, -0.1345, GG, 9, 0.008)
    slab(0.32, 0.32, 0.858, 0.892, M, 0.02, 0.005)
    slab(0.327, 0.327, 0.864, 0.872, GG, 0.022, 0.001)
    slab(0.37, 0.37, 0.890, 0.920, M, 0.02, 0.005)
    turn([(0, 0.919), (0.085, 0.919), (0.090, 0.925), (0.075, 0.945), (0.115, 0.985), (0.150, 1.045), (0.158, 1.090), (0.166, 1.098), (0.160, 1.108), (0.146, 1.100), (0.135, 1.070), (0, 1.070)], LAC, segs=36, smooth=2)
    ring(0.161, 0.005, (0, 0, 1.100), GG, a=36, b=6)
    ring(0.080, 0.005, (0, 0, 0.941), GG, a=30, b=6)
    turn([(0, 1.066), (0.135, 1.066), (0.139, 1.078), (0.07, 1.090), (0, 1.093)], "MAT_FnSoil", segs=20)
    rng = random.Random(4)
    for i in range(26):
        a = i * 2.399
        inner = i / 26
        reach = 0.46 * (1.05 - 0.62 * inner) * rng.uniform(0.85, 1.12)
        rise = 0.22 + 0.36 * inner + rng.uniform(-0.03, 0.05)
        frond((0.05 * cos(a), 0.05 * sin(a), 1.08), a, reach, rise, rise * (1.25 - 0.55 * inner) + 0.05, 17, 0.085, "MAT_FnLeafDry" if i in (3, 11) else "MAT_FnLeaf", 0.034, 0.10, 0.10)


def feather_vase():
    """Gerro alt de peu lacat amb ziga-zagues daurades i plomes d'estruç."""
    prof = [(0, 0), (0.115, 0), (0.120, 0.006), (0.120, 0.024), (0.095, 0.034), (0.070, 0.060), (0.078, 0.16), (0.120, 0.38), (0.142, 0.56), (0.128, 0.70), (0.080, 0.79), (0.062, 0.83),
            (0.078, 0.875), (0.098, 0.895), (0.090, 0.897), (0.068, 0.872), (0.050, 0.83), (0, 0.80)]
    turn(prof, LAC, segs=30, smooth=3, angle=60)

    def rad(z):
        for (r0, z0), (r1, z1) in zip(prof[5:12], prof[6:12]):
            if z0 <= z <= z1:
                return r0 + (r1 - r0) * (z - z0) / (z1 - z0)
        return 0.07
    for z in (0.028, 0.075, 0.845):
        ring({0.028: 0.110, 0.075: 0.072, 0.845: 0.066}[z], 0.0055, (0, 0, z), GG, a=36, b=6)
    # Ziga-zagues que ressegueixen la panxa
    for z, amp in ((0.30, 0.050), (0.42, 0.055), (0.54, 0.055)):
        n = 12
        pts = []
        for i in range(n * 4 + 1):
            t = (i % 4) / 4
            zz = z + amp * (1 - abs(2 * t - 1) * 2)
            a = tau * i / (n * 4)
            r = rad(zz) + 0.004
            pts.append((r * cos(a), r * sin(a), zz))
        pipe(pts, 0.0042, GG, 0.0, 4, 1)
    rng = random.Random(9)
    for i in range(9):
        a = tau * i / 9 + rng.uniform(-0.2, 0.2)
        k = rng.uniform(0.85, 1.15)
        inner = 1.0 if i % 3 == 0 else 0.6
        frond((0.02 * cos(a), 0.02 * sin(a), 0.80), a, 0.34 * k * (1.35 - 0.6 * inner), 0.62 * k + 0.16 * inner, 0.30 * k, 54, 0.078, ("MAT_FnLinen", VK, "MAT_RvSilkGold")[i % 3], 0.0145, -0.12, 0.30, 0.0032)


def enamel_vase():
    """Gerro gran esmaltat amb escates de filet daurat."""
    prof = [(0, 0), (0.085, 0), (0.090, 0.006), (0.088, 0.020), (0.105, 0.045), (0.165, 0.14), (0.192, 0.25), (0.178, 0.36), (0.120, 0.445), (0.082, 0.475), (0.078, 0.495),
            (0.098, 0.522), (0.094, 0.526), (0.070, 0.496), (0.074, 0.470), (0, 0.44)]
    turn(prof, "MAT_RvTileBlue", segs=44, smooth=3, angle=60)
    body = [(0.088, 0.020), (0.105, 0.045), (0.165, 0.14), (0.192, 0.25), (0.178, 0.36), (0.120, 0.445), (0.082, 0.475)]
    from pilot_car import catmull
    fine = catmull([Vector((a, b, 0)) for a, b in body], 8)

    def rad(z):
        for p, q in zip(fine, fine[1:]):
            if p.y <= z <= q.y:
                return p.x + (q.x - p.x) * (z - p.y) / max(1e-6, q.y - p.y)
        return fine[0].x if z < fine[0].y else fine[-1].x
    n = 10
    for row in range(5):
        z0, h = 0.045 + 0.075 * row, 0.096
        for i in range(n):
            a0 = tau * (i + 0.5 * (row % 2)) / n
            for q in ((1.0, 0.5) if row % 2 else (1.0,)):
                pts = []
                for k in range(8):
                    t = k / 7 * pi
                    zz = z0 + h * q * sin(t)
                    a = a0 + cos(t) * pi / n * q
                    r = rad(zz) + 0.0008
                    pts.append((r * cos(a), r * sin(a), zz))
                pipe(pts, 0.0023, GG, 0.0, 4, 1)
    for r, z, t in ((0.089, 0.018, 0.005), (0.081, 0.480, 0.005), (0.097, 0.523, 0.004)):
        ring(r, t, (0, 0, z), GG, a=40, b=6)
    for s in (-1, 1):   # nanses en voluta
        pipe([(s * 0.082, 0, 0.500), (s * 0.150, 0, 0.520), (s * 0.215, 0, 0.460), (s * 0.205, 0, 0.375), (s * 0.172, 0, 0.350)], 0.009, GG, 0.05, 10, 5)
        ball(0.015, (s * 0.176, 0, 0.352), GG, segs=10)


def umbrella_stand():
    """Porta-paraigües vuitavat amb ventalls, dos paraigües i un bastó."""
    turn([(0, 0), (0.150, 0), (0.156, 0.006), (0.156, 0.040), (0.145, 0.048), (0.128, 0.050), (0.128, 0.54), (0.136, 0.548), (0.136, 0.566), (0.118, 0.566), (0.116, 0.06), (0, 0.06)], LAC, segs=8, angle=20)
    for r, z in ((0.1525, 0.044), (0.1365, 0.556)):
        turn([(r - 0.012, -0.004), (r + 0.003, -0.004), (r + 0.003, 0.004), (r - 0.012, 0.004), (r - 0.012, -0.004)], GG, (0, 0, z), segs=8, angle=20)
    for k in range(8):
        with group((0, 0, 0), (0, 0, tau * k / 8 + pi / 8)):
            y = -0.128 * cos(pi / 8)
            for i, z in enumerate((0.10, 0.235, 0.37)):
                fan(0, z, 0.044, y + 0.0008, GG, 7, 0.006)
                box((0.090, 0.007, 0.006), (0, y - 0.002, z - 0.006), GG, 0.001)

    def umbrella(x, y, a, tilt, cloth, h=0.86):
        with group((x, y, 0.065), (0, tilt, a)):
            n = 8
            rings = []
            for t, r in ((0.05, 0.006), (0.10, 0.012), (0.35, 0.024), (0.62, 0.033), (0.68, 0.030), (0.705, 0.016)):
                rings.append([(r * (1 + (0.32 if j % 2 else -0.12)) * cos(tau * j / (n * 2) + t * 2.2), r * (1 + (0.32 if j % 2 else -0.12)) * sin(tau * j / (n * 2) + t * 2.2), t) for j in range(n * 2)])
            from pilot_car import loft
            import furn_lib as F
            import mansion_builder_lib as L
            obj = loft(rings, "Paraigua", cloth)
            L._shade(obj, 60)
            F.add(obj)
            cyl(0.0045, 0.80, (0, 0, 0.40), CHR, segs=8)
            ring(0.028, 0.0045, (0, 0, 0.50), cloth, a=16, b=6)
            pipe([(0, 0, 0.74), (0, 0, h - 0.02), (0.035, 0, h + 0.045), (0.075, 0, h + 0.01), (0.075, 0, h - 0.03)], 0.0105, MAH if cloth != VK else IVORY, 0.045, 10, 6)
            cyl(0.0125, 0.022, (0, 0, 0.750), GG, segs=12)
    umbrella(-0.040, 0.020, 0.6, 0.075, VK)
    umbrella(0.045, -0.030, 2.7, 0.085, "MAT_FnVelvetGreen", 0.82)
    with group((0.02, 0.06, 0.065), (-0.06, 0.06, 0)):
        cyl(0.0095, 0.86, (0, 0, 0.43), EB, segs=12)
        turn([(0, 0.84), (0.012, 0.84), (0.014, 0.85), (0.012, 0.862), (0.020, 0.88), (0.026, 0.905), (0.020, 0.930), (0, 0.938)], GG, segs=16)


def gown_mannequin():
    """Maniquí de modista amb vestit de gala al biaix, collaret i estola."""
    turn([(0, 0), (0.165, 0), (0.170, 0.006), (0.170, 0.022), (0.130, 0.030), (0.126, 0.044), (0.060, 0.052), (0.030, 0.075), (0.020, 0.11), (0, 0.11)], LAC, segs=36, angle=30)
    ring(0.1665, 0.0045, (0, 0, 0.026), GG, a=36, b=6)
    cyl(0.014, 0.95, (0, 0, 0.55), GG, segs=14)
    # Tors entelat i coll amb tap
    limb([(0, 0.0, 0.92, 0.150, 0.112), (0, 0.002, 1.00, 0.165, 0.122), (0, 0.0, 1.10, 0.130, 0.098), (0, -0.004, 1.18, 0.116, 0.088), (0, -0.018, 1.29, 0.140, 0.112), (0, -0.018, 1.345, 0.148, 0.112),
          (0, -0.006, 1.42, 0.162, 0.082), (0, 0.004, 1.462, 0.120, 0.062), (0, 0.004, 1.485, 0.058, 0.050), (0, -0.002, 1.55, 0.049, 0.047), (0, -0.004, 1.575, 0.050, 0.048)], "MAT_FnLinen", 24, 3)
    turn([(0, 0), (0.052, 0), (0.054, 0.008), (0.030, 0.016), (0.014, 0.024), (0.020, 0.045), (0.014, 0.062), (0, 0.068)], EB, (0, -0.004, 1.573), segs=18)
    # Vestit: anells amb plecs que creixen cap avall i cua cap enrere
    rows = [(1.375, 0.150, 0.118, -0.020, 0.0), (1.33, 0.156, 0.126, -0.021, 0.0), (1.27, 0.146, 0.118, -0.018, 0.001), (1.18, 0.121, 0.093, -0.004, 0.001), (1.10, 0.136, 0.104, 0.0, 0.002),
            (1.00, 0.171, 0.128, 0.002, 0.003), (0.88, 0.172, 0.128, 0.004, 0.005), (0.72, 0.160, 0.122, 0.006, 0.008), (0.52, 0.166, 0.134, 0.010, 0.014), (0.34, 0.200, 0.175, 0.020, 0.022),
            (0.18, 0.265, 0.255, 0.050, 0.032), (0.07, 0.330, 0.345, 0.095, 0.040), (0.015, 0.365, 0.400, 0.120, 0.044)]
    m, n = 72, 12
    from pilot_car import loft
    import furn_lib as F
    import mansion_builder_lib as L
    rings = []
    for z, rx, ry, cy, k in rows:
        r = []
        for j in range(m):
            a = tau * j / m
            f = k * (cos(a * n) * 0.7 + 0.45 * cos(a * n * 0.5 + 1.0)) 
            r.append(((rx + f) * cos(a), cy + (ry + f) * sin(a), z))
        rings.append(r)
    inner = [[(x * 0.93, 0.12 + (y - 0.12) * 0.93, 0.02) for x, y, z in rings[-1]], [(x * 0.70, y * 0.70, 0.40) for x, y, z in rings[-4]]]
    obj = loft(rings + inner, "Vestit", "MAT_RvSilkGold")
    L._shade(obj, 80)
    F.add(obj)
    for s in (-1, 1):   # tirants
        pipe([(s * 0.075, -0.128, 1.368), (s * 0.085, -0.095, 1.425), (s * 0.088, -0.02, 1.470), (s * 0.080, 0.05, 1.445), (s * 0.06, 0.088, 1.372)], 0.0055, "MAT_RvSilkGold", 0.04, 6, 4)
    # Faixa negra amb sivella de ventall
    belt = [((0.1275 + 0.0) * cos(tau * j / 36), -0.001 + 0.0995 * sin(tau * j / 36), 1.150) for j in range(37)]
    for dz in (-0.017, 0.0, 0.017):
        pipe([(x * (1.0 + abs(dz) * 0.7), y * (1.0 + abs(dz) * 0.7), z + dz) for x, y, z in belt], 0.0105, VK, 0.0, 6, 1)
    fan(0, 1.1245, 0.045, -0.1085, GG, 9, 0.006)
    # Collaret de perles llarg
    rng = random.Random(2)
    for j in range(46):
        a = tau * j / 46 + pi / 2
        f = max(0.0, -sin(a))
        x = 0.070 * cos(a) * (1 + 0.25 * f)
        z = 1.470 - 0.215 * f ** 1.6
        front = 0.066 + (0.098 - 0.066) * min(1.0, (1.470 - z) / 0.05) if z > 1.42 else 0.098 + 0.060 * min(1.0, (1.42 - z) / 0.08)
        y = 0.066 * sin(a) if f == 0.0 else -front * min(1.0, 0.25 + 4.0 * f) * (1 - (x / 0.17) ** 2) ** 0.5
        ball(0.0058, (x, y, z), IVORY, segs=6)
    # Estola de plomes a les espatlles
    path = [(-0.20, -0.105, 0.98), (-0.205, -0.075, 1.18), (-0.195, -0.02, 1.36), (-0.135, 0.075, 1.425), (0, 0.105, 1.405), (0.135, 0.075, 1.425), (0.195, -0.02, 1.36), (0.205, -0.075, 1.16), (0.205, -0.10, 0.90)]
    boa(path, 0.050, VK, rng)


def rolled_rug():
    """Catifa enrotllada i lligada amb dues cordes, amb serrells i un tros solt."""
    ln, turns, r0, r1 = 2.05, 4.2, 0.022, 0.105

    def spiral(t):
        """Punt (y, z) de l'espiral; el tros final cau i s'estira per terra."""
        if t < 0.88:
            k = t / 0.88
            a = -pi / 2 - tau * turns * (1 - k)
            r = r0 + (r1 - r0) * k
            return r * cos(a), 0.111 + r * sin(a)
        k = (t - 0.88) / 0.12
        return 0.27 * k, 0.0065 + 0.010 * sin(pi * k) ** 2 * (1 if k > 0.6 else 0.2)
    segs = ((0.0, 0.05, "MAT_RvSilkGold"), (0.05, 0.13, VK), (0.13, 0.155, "MAT_RvSilkGold"), (0.155, 0.845, "MAT_FnVelvetRed"), (0.845, 0.87, "MAT_RvSilkGold"), (0.87, 0.95, VK), (0.95, 1.0, "MAT_RvSilkGold"))
    for u0, u1, m in segs:
        def f(u, v, u0=u0, u1=u1):
            y, z = spiral(v)
            return -ln / 2 + ln * (u0 + (u1 - u0) * u), y, z
        sheet(f, 1, 84, 0.0125, m, 50)
    rng = random.Random(3)
    for s in (-1, 1):
        for i in range(40):
            y, z = spiral(0.10 + 0.90 * i / 39)
            x = s * ln / 2
            pipe([(x - s * 0.005, y, z), (x + s * 0.030, y + rng.uniform(-0.004, 0.004), max(0.004, z - 0.006)), (x + s * 0.055, y + rng.uniform(-0.008, 0.008), max(0.004, z - 0.022))], 0.0032, "MAT_FnLinen", 0.0, 4, 1)
    for x in (-0.52, 0.55):
        for dx in (-0.008, 0.008):
            pts = [(x + dx + 0.01 * sin(3 * a), 0.119 * cos(a), 0.119 + 0.1165 * sin(a)) for a in [tau * j / 28 for j in range(29)]]
            pipe(pts, 0.0065, "MAT_RvRope", 0.0, 6, 1)
        for s in (-1, 1):
            pipe([(x, -0.02, 0.236), (x + s * 0.045, -0.045, 0.262), (x + s * 0.075, -0.075, 0.232), (x + s * 0.020, -0.045, 0.238), (x, -0.02, 0.238)], 0.005, "MAT_RvRope", 0.02, 6, 3)


_ = (GA, GC, JADE, arc, picture, reeded, cushion, fused)

ASSETS = {
    "RV_DecoGramophone": (gramophone, "Gramòfon de trompa de pètals amb disc i manovella", "sobretaula", ["art déco", "saló", "mansió", "música"]),
    "RV_DecoCathedralRadio": (cathedral_radio, "Ràdio de capella d'arc apuntat amb traceria i dial encès", "sobretaula", ["art déco", "saló", "cuina", "casa", "música"]),
    "RV_DecoDeskFan": (desk_fan, "Ventilador de taula amb gàbia de raigs i peu esglaonat", "sobretaula", ["art déco", "despatx", "hotel", "bar"]),
    "RV_DecoMantelClock": (mantel_clock, "Rellotge de sobretaula esglaonat com un gratacel", "sobretaula", ["art déco", "saló", "despatx", "llar de foc"]),
    "RV_DecoTelephone": (telephone, "Telèfon de disc de baquelita amb cordó enrotllat", "sobretaula", ["art déco", "despatx", "recepció", "hotel"]),
    "RV_DecoTypewriter": (typewriter, "Màquina d'escriure daurada amb un full a mig escriure", "sobretaula", ["art déco", "despatx", "ajuntament", "redacció"]),
    "RV_DecoGlobeBar": (globe_bar, "Globus terraqüi bar obert, amb ampolles i gots", "terra", ["art déco", "despatx", "biblioteca", "mansió"]),
    "RV_DecoDeskGlobe": (desk_globe, "Globus terraqüi de despatx amb meridià daurat", "sobretaula", ["art déco", "despatx", "biblioteca", "escola"]),
    "RV_DecoFernPedestal": (fern_pedestal, "Pedestal esglaonat de marbre verd amb falguera", "terra", ["art déco", "vestíbul", "saló", "hivernacle"]),
    "RV_DecoFeatherVase": (feather_vase, "Gerro alt lacat amb plomes d'estruç", "terra", ["art déco", "vestíbul", "teatre", "dormitori"]),
    "RV_DecoEnamelVase": (enamel_vase, "Gerro gran esmaltat amb escates de filet daurat", "sobretaula", ["art déco", "saló", "vestíbul", "mansió"]),
    "RV_DecoUmbrellaStand": (umbrella_stand, "Porta-paraigües vuitavat amb dos paraigües i un bastó", "terra", ["art déco", "rebedor", "hotel", "despatx"]),
    "RV_DecoGownMannequin": (gown_mannequin, "Maniquí amb vestit de gala de seda, perles i estola", "terra", ["art déco", "vestidor", "teatre", "botiga"]),
    "RV_DecoRolledRug": (rolled_rug, "Catifa enrotllada i lligada amb cordes", "terra", ["art déco", "magatzem", "golfes", "mansió"]),
}
