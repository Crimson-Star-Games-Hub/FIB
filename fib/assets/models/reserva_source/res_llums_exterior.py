"""Enllumenat d'exterior fix: fanals, faroles, focus, senyals i aplics de façana."""
from math import cos, pi, sin, tau

from furn_lib import ball, bar, box, cyl, group, pipe, ring, turn
from pilot_car import loft
from res_llums_lib import *  # noqa: F401,F403

FAMILY = "llums"
FE, CONC, GALV = "MAT_RvCastIron", "MAT_RvConcrete", "MAT_RvGalvanized"
FOREST, ALU = "MAT_RvPaintForest", "MAT_RvAluminium"


def _anchor(w, mat=GALV, n=4, r=0.016, h=0.05):
    """Placa d'ancoratge amb perns."""
    box((w, w, 0.022), (0, 0, 0.011), mat, 0.004)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(r * 0.55, h, (sx * w * 0.38, sy * w * 0.38, 0.018 + h / 2), STL, segs=8)
            cyl(r, 0.014, (sx * w * 0.38, sy * w * 0.38, 0.0285), STL, segs=6)


def three_globes():
    """Fanal de fosa de rambla: peu bulbós, fust estriat, dos braços de voluta i tres globus."""
    turn([(0, 0), (0.24, 0), (0.24, 0.06), (0.215, 0.085), (0.215, 0.16), (0.19, 0.19), (0, 0.19)], FE, segs=8, angle=25)
    turn([(0, 0.18), (0.165, 0.185), (0.175, 0.23), (0.155, 0.30), (0.118, 0.42), (0.100, 0.56), (0.112, 0.60), (0.112, 0.63), (0.090, 0.66), (0.080, 0.72), (0, 0.72)], FE, segs=28, smooth=2)
    for i in range(8):
        # Fulles d'acant al peu
        a = tau * i / 8 + tau / 16
        c, s = cos(a), sin(a)
        path = [(q * c, q * s, z) for q, z in ((0.172, 0.20), (0.182, 0.28), (0.150, 0.38), (0.130, 0.46), (0.150, 0.50))]
        tube(curve(path, 2), 0.030, FE, 6, 0.007, 1.0)
    add(L.fluted_shaft(0.70, 2.56, 0.066, 0.048, 8, 0.16, FE, steps=3, segs_per_flute=5))
    for z, r in ((1.06, 0.078), (2.12, 0.066), (2.54, 0.070)):
        turn([(0, -0.035), (r - 0.012, -0.032), (r, -0.012), (r + 0.010, 0), (r, 0.012), (r - 0.012, 0.032), (0, 0.035)], FE, (0, 0, z), segs=24)
    turn([(0, 2.55), (0.050, 2.56), (0.082, 2.64), (0.078, 2.70), (0.040, 2.78), (0.034, 2.98), (0.050, 3.01), (0, 3.01)], FE, segs=22, smooth=2)

    def globe(x, z, r):
        turn([(0, -0.055), (0.030, -0.055), (0.060, -0.030), (0.095, -0.012), (0.098, 0.004), (0.080, 0.012), (0, 0.012)], FE, (x, 0, z), segs=24)
        shell([(0.070, 0.006)] + [(r * cos(t), r * 0.96 + r * sin(t)) for t in (-1.05 + 2.40 * k / 9 for k in range(10))], 0.004, GLOBE, (x, 0, z), segs=28, angle=80)
        turn([(0, 2.10 * r), (0.050, 1.965 * r - 0.006), (0.064, 1.915 * r - 0.010), (0.062, 1.93 * r), (0.036, 1.99 * r + 0.006), (0.010, 2.02 * r + 0.018), (0.014, 2.03 * r + 0.034), (0.004, 2.05 * r + 0.060), (0, 2.05 * r + 0.062)][1:], FE, (x, 0, z), segs=20)
    globe(0, 3.06, 0.185)
    for s in (-1, 1):
        arm([(s * 0.05, 0, 2.66), (s * 0.20, 0, 2.60), (s * 0.37, 0, 2.52), (s * 0.50, 0, 2.55), (s * 0.545, 0, 2.66), (s * 0.545, 0, 2.70)], 0.022, FE, 4, 9, 0.017)
        tube(scroll((s * 0.355, 0, 2.625), 0.082, 1.5, -1.45 if s > 0 else pi + 1.45, s, 22), 0.012, FE, 6, 0.007)
        tube(scroll((s * 0.140, 0, 2.505), 0.060, 1.3, 1.3 if s > 0 else pi - 1.3, s, 16), 0.010, FE, 6, 0.006)
        ball(0.017, (s * 0.355, 0, 2.625), FE, segs=8)
        globe(s * 0.545, 2.745, 0.155)
    # Portella de registre
    box((0.085, 0.010, 0.15), (0, -0.108, 0.47), FE, 0.003, (-0.12, 0, 0))
    cyl(0.006, 0.010, (0.028, -0.116, 0.47), G, (pi / 2, 0, 0), 8)


def _hex_lantern(mat, r=0.13, h=0.30, lit=BULB):
    """Llanterna de sis cares més ampla de dalt; penja de z = 0."""
    a0 = pi / 6
    P6 = [(cos(tau * i / 6 + a0), sin(tau * i / 6 + a0)) for i in range(6)]
    top, bot = -0.13, -0.13 - h
    turn([(0, 0.0), (0.010, -0.002), (0.018, -0.018), (0.010, -0.034), (0.026, -0.050), (0.030, -0.066), (0, -0.066)], mat, segs=14)
    with group((0, 0, 0), (0, 0, a0)):
        shell([(0.026, -0.058), (0.050, -0.074), (0.085, -0.086), (r + 0.030, top + 0.004), (r + 0.036, top - 0.010)], 0.004, mat, segs=6, angle=15)
        hoop(r - 0.020, r + 0.012, top - 0.012, top + 0.002, mat, 6, 20)
        turn([(0, bot - 0.085), (0.007, bot - 0.080), (0.015, bot - 0.062), (0.007, bot - 0.045), (0.040, bot - 0.022), (r * 0.62 + 0.014, bot - 0.012), (r * 0.62 + 0.014, bot + 0.004), (0, bot + 0.004)], mat, segs=6, angle=20)
        shell([(r * 0.62, bot + 0.002), (r - 0.004, top - 0.010)], 0.003, "MAT_FnGlassDirty", segs=6, angle=15)
    for x, y in P6:
        bar((x * r * 0.63, y * r * 0.63, bot), (x * r, y * r, top - 0.008), 0.011, 0.011, mat, 0.002)
        tube([(x * (r + 0.030), y * (r + 0.030), top - 0.004), (x * (r + 0.050), y * (r + 0.050), top + 0.004), (x * (r + 0.046), y * (r + 0.046), top + 0.020)], 0.005, mat, 5, 0.002)
    turn([(0, 0), (0.016, 0), (0.016, 0.060), (0, 0.060)], "MAT_FnPorcelain", (0, 0, bot + 0.003), segs=12)
    turn([(0, 0.056), (0.012, 0.056), (0.024, 0.090), (0.026, 0.112), (0.016, 0.142), (0, 0.150)], lit, (0, 0, bot), segs=14, angle=80)


def wall_lantern():
    """Fanal de façana: palomilla de ferro amb voluta i llanterna de sis cares. z = 0 al centre de la platina."""
    plate([(-0.030, -0.34), (0, -0.38), (0.030, -0.34), (0.030, 0.30), (0, 0.35), (-0.030, 0.30)], -0.012, 0, FE, 0.003)
    for z in (-0.29, 0.02, 0.25):
        turn([(0, 0), (0.013, 0), (0.012, 0.006), (0.006, 0.010), (0, 0.010)], FE, (0, -0.011, z), (pi / 2, 0, 0), segs=8)
    with group((0, 0, 0), (0, 0, -pi / 2)):
        # Local X = cap enfora
        arm([(0.008, 0, 0.20), (0.18, 0, 0.225), (0.40, 0, 0.225), (0.56, 0, 0.20), (0.60, 0, 0.135)], 0.0115, FE, 4, 8)
        arm([(0.008, 0, -0.27), (0.10, 0, -0.20), (0.22, 0, -0.06), (0.33, 0, 0.10), (0.40, 0, 0.218)], 0.0105, FE, 4, 8)
        tube(scroll((0.135, 0, 0.095), 0.098, 1.75, 1.3, 1, 26), 0.0075, FE, 6, 0.005)
        tube(scroll((0.290, 0, 0.165), 0.046, 1.4, -1.3, -1, 16), 0.0060, FE, 6, 0.004)
        tube(scroll((0.100, 0, -0.115), 0.050, 1.4, 0.6, 1, 16), 0.0060, FE, 6, 0.004)
        tube(scroll((0.555, 0, 0.262), 0.040, 1.3, -1.9, 1, 16), 0.0060, FE, 6, 0.004)
        chain((0.60, 0, 0.135), (0.60, 0, 0.055), FE, 0.034, 0.0036)
        with group((0.60, 0, 0.056)):
            _hex_lantern(FE)


def deco_column():
    """Columna de llum esglaonada de pedra artificial amb aletes de vidre i raigs de llautó."""
    for k, (w, z0, z1, m) in enumerate(((0.74, 0, 0.14, "MAT_FnMarbleBlack"), (0.62, 0.135, 0.26, CONC), (0.52, 0.255, 2.02, CONC), (0.40, 2.01, 2.46, CONC), (0.28, 2.45, 2.80, CONC), (0.15, 2.79, 3.02, CONC))):
        turn([(0, z0), ((w / 2 - 0.012) * 2 ** 0.5, z0), (w / 2 * 2 ** 0.5, z0 + 0.012), (w / 2 * 2 ** 0.5, z1 - 0.012), ((w / 2 - 0.012) * 2 ** 0.5, z1), (0, z1)], m, (0, 0, 0), (0, 0, pi / 4), segs=4, angle=15)
    for i in range(4):
        with group((0, 0, 0), (0, 0, i * pi / 2)):
            for x, z1 in ((0, 2.30), (-0.085, 1.90), (0.085, 1.90), (-0.165, 1.55), (0.165, 1.55)):
                box((0.040, 0.050, z1 - 0.42), (x, -0.262, (z1 + 0.42) / 2) if abs(x) > 0.01 else (0, -0.262, 1.17), ALA, 0.006) if x else box((0.050, 0.070, 1.60), (0, -0.258, 1.21), ALA, 0.006)
            for x in (-0.125, -0.0425, 0.0425, 0.125):
                box((0.012, 0.050, 1.30 + (0.36 if abs(x) < 0.1 else 0)), (x, -0.270, 0.40 + (1.30 + (0.36 if abs(x) < 0.1 else 0)) / 2), G, 0.002)
            box((0.44, 0.030, 0.035), (0, -0.267, 0.385), G, 0.004)
            plate([(-0.018, 2.06), (0.018, 2.06), (0.018, 2.60), (0.007, 2.86), (-0.007, 2.86), (-0.018, 2.60)], -0.222, -0.12, G, 0.003)
            for s in (-1, 1):
                box((0.022, 0.030, 0.36), (s * 0.075, -0.202, 2.23), ALA, 0.004)
                box((0.018, 0.030, 0.27), (s * 0.055, -0.142, 2.60), ALA, 0.004)
    turn([(0, 3.01), (0.055, 3.012), (0.030, 3.04), (0.012, 3.10), (0.008, 3.30), (0, 3.36)], G, segs=14)


def concrete_60s():
    """Farola de formigó armat dels seixanta: fust en H que es corba i cap de peix d'alumini."""
    path = curve([(0, 0, 0), (0, 0, 2.6), (0, 0, 5.2), (0, -0.10, 6.05), (0, -0.55, 6.62), (0, -1.30, 6.80)], 5)
    n = len(path) - 1
    rings = []
    for i, p in enumerate(path):
        d = (path[min(i + 1, n)] - path[max(i - 1, 0)]).normalized()
        u = Vector((1, 0, 0))
        w = u.cross(d).normalized()
        t = i / n
        hw, hd, g = 0.135 - 0.090 * t, 0.115 - 0.070 * t, 0.030 * (1 - t) if 0.04 < t < 0.98 else 0.0
        sec = [(-hw, -hd), (hw, -hd), (hw, -hd * 0.45), (hw - g, -hd * 0.30), (hw - g, hd * 0.30), (hw, hd * 0.45), (hw, hd), (-hw, hd), (-hw, hd * 0.45), (-hw + g, hd * 0.30), (-hw + g, -hd * 0.30), (-hw, -hd * 0.45)]
        rings.append([p + u * a + w * b for a, b in sec])
    obj = loft(rings, "Fust", CONC)
    L._shade(obj, 25.0)
    add(obj)
    box((0.46, 0.42, 0.10), (0, 0, 0.045), "MAT_RvConcreteDark", 0.02)
    box((0.115, 0.008, 0.26), (0, -0.1135, 0.78), GALV, 0.003)
    cyl(0.007, 0.010, (0.036, -0.119, 0.78), STL, (pi / 2, 0, 0), 8)
    # Armadura vista on ha saltat el formigó
    box((0.050, 0.012, 0.34), (0.095, -0.106, 1.72), "MAT_RvConcreteDark", 0.004, (0.004, 0.10, 0))
    for x in (0.082, 0.108):
        tube([(x, -0.110, 1.57), (x + 0.004, -0.119, 1.72), (x + 0.012, -0.110, 1.88)], 0.006, "MAT_FnRust", 6)
    with group((0, -1.26, 6.795), (0.12, 0, 0)):
        rows = []
        for t in range(11):
            k = t / 10
            hw = 0.052 + 0.098 * sin(pi * min(1, k * 1.10) ** 0.85) ** 0.8 if k < 0.9 else (0.085 if k < 0.95 else 0.030)
            top = 0.055 + 0.055 * sin(pi * k ** 0.8)
            y = 0.03 - 0.62 * k
            rows.append([(hw * cos(a), y, (top if sin(a) > 0 else 0.030) * sin(a)) for a in (tau * j / 16 for j in range(16))])
        obj = loft(rows, "Cap", ALU)
        L._shade(obj, 50.0)
        add(obj)
        turn([(0, -0.075), (0.045, -0.068), (0.082, -0.045), (0.100, -0.012), (0.100, 0.0), (0, 0.0)], GLOBE, (0, -0.350, -0.022), segs=20, angle=70)
        ring(0.101, 0.006, (0, -0.350, -0.026), ALU, a=24, b=6)
        cyl(0.050, 0.10, (0, 0.02, 0.004), ALU, (pi / 2, 0, 0), 16, 0.006)


def bent_lamp():
    """Farola d'acer vinclada per un cop, amb la xapa arrugada i el cap penjant del cable."""
    with group((0, 0, 0), (0, 0, 0)):
        _anchor(0.34, GALV, r=0.020, h=0.06)
    path = curve([(0, 0, 0.01), (0, 0, 0.55), (0.02, 0, 0.98), (0.17, 0.02, 1.36), (0.62, 0.05, 1.86), (1.18, 0.08, 2.34), (1.72, 0.10, 2.66), (2.10, 0.11, 2.70)], 5)
    n = len(path) - 1
    rings = []
    for i, p in enumerate(path):
        d = (path[min(i + 1, n)] - path[max(i - 1, 0)]).normalized()
        s = Vector((0, 1, 0))
        u = d.cross(s).normalized()
        r = 0.066 - 0.028 * i / n
        k = max(0.0, 1 - (abs(p.z - 1.14) / 0.24) ** 2)
        rings.append([p + s * cos(tau * j / 16) * r * (1 + 0.38 * k) + u * sin(tau * j / 16) * r * (1 - 0.50 * k + (0.22 * k * sin(i * 2.6) if sin(tau * j / 16) > 0 else 0)) for j in range(16)])
    obj = loft(rings, "Fust", FOREST)
    L._shade(obj, 50.0)
    add(obj)
    turn([(0.0, 0.02), (0.095, 0.02), (0.095, 0.05), (0.080, 0.10), (0.080, 0.42), (0.068, 0.46), (0, 0.46)], FOREST, segs=20)
    with group((0, -0.080, 0.28)):
        box((0.075, 0.010, 0.20), (0, 0.004, 0), "MAT_FnShadow", 0.0)
        with group((-0.040, -0.003, 0), (0, 0, -0.95)):
            box((0.078, 0.004, 0.20), (0.039, 0, 0), FOREST, 0.001)
        for x, m in ((-0.015, "MAT_FnRed"), (0.012, BLK)):
            tube(curve([(x, 0.0, 0.05), (x, -0.030, 0.02), (x + 0.02, -0.050, -0.05), (x + 0.025, -0.045, -0.10)], 3), 0.0035, m, 5)
    e = path[-1]
    ring(0.040, 0.006, e, FOREST, (0, pi / 2, 0), 18, 6)
    arm([e, e + Vector((0.07, 0, -0.03)), e + Vector((0.10, 0, -0.20)), e + Vector((0.085, 0, -0.42))], 0.0055, BLK, 5, 6)
    arm([e, e + Vector((0.04, 0.01, -0.05)), e + Vector((0.075, 0.03, -0.16)), e + Vector((0.050, 0.05, -0.26))], 0.0040, "MAT_FnRed", 5, 5)
    with aim(e + Vector((0.085, 0, -0.42)), (0.25, -0.12, -1)):
        turn([(0, -0.02), (0.022, -0.02), (0.036, 0), (0.040, 0.10), (0.060, 0.13), (0, 0.13)], FOREST, segs=18)
        shell([(0.055, 0.125), (0.120, 0.150), (0.205, 0.215), (0.232, 0.255)], 0.004, FOREST, segs=32, smooth=2, fn=lambda a, t, r, z: (r * (1 - 0.10 * max(0, cos(a - 1)) ** 6 * t), z + 0.02 * t * max(0, cos(a - 1)) ** 6))
        shell([(0.062, 0.137), (0.118, 0.160), (0.198, 0.222), (0.222, 0.255)], 0.002, "MAT_RvPaintWhite", segs=28)
        bulb((0, 0, 0.12), (0, 0, 1), 0.040, "MAT_RvGlassMilk", "MAT_FnPorcelain")


def _flood(tilt, turn_=0.0, mat=ALU, lit=True):
    """Focus de camp amb lira; l'origen és el pern de la lira."""
    with group((0, 0, 0), (0, 0, turn_)):
        pipe([(-0.150, -0.02, 0.15), (-0.150, 0, 0.0), (0.150, 0, 0.0), (0.150, -0.02, 0.15)], 0.011, GALV, 0.03, 6, 2)
        cyl(0.018, 0.05, (0, 0, 0.005), GALV, segs=10)
        with aim((0, -0.02, 0.15), (0, -cos(tilt), sin(tilt))):
            shell([(0.045, -0.155), (0.095, -0.125), (0.130, -0.060), (0.142, 0.020), (0.146, 0.070)], 0.004, mat, segs=24, angle=60)
            turn([(0, -0.235), (0.035, -0.230), (0.045, -0.215), (0.045, -0.150), (0, -0.150)], mat, segs=16)
            for i in range(3):
                hoop(0.040, 0.054, -0.215 + i * 0.022, -0.207 + i * 0.022, mat, 16)
            turn([(0, 0.052), (0.138, 0.046), (0.138, 0.056), (0, 0.066)], "MAT_RvNeonWhite" if lit else "MAT_FnGlassDirty", segs=24)
            ring(0.146, 0.007, (0, 0, 0.066), mat, a=24, b=6)
            for s in (-1, 1):
                cyl(0.016, 0.022, (s * 0.143, 0, 0), STL, (0, pi / 2, 0), 8)


def flood_tower():
    """Torre de gelosia de cinc metres amb quatre focus de camp, dos de fosos."""
    H = 4.7
    hw = lambda z: 0.42 - 0.24 * z / H
    box((1.10, 1.10, 0.10), (0, 0, 0.045), CONC, 0.02)
    zs = [0.08, 0.95, 1.75, 2.50, 3.20, 3.85, H]
    for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        bar((sx * hw(0.08), sy * hw(0.08), 0.08), (sx * hw(H), sy * hw(H), H), 0.045, 0.045, GALV, 0.003)
        box((0.13, 0.13, 0.016), (sx * hw(0.08), sy * hw(0.08), 0.103), GALV, 0.002)
    for i, (z0, z1) in enumerate(zip(zs, zs[1:])):
        for k in range(4):
            with group((0, 0, 0), (0, 0, k * pi / 2)):
                a, b = hw(z0), hw(z1)
                s = 1 if (i + k) % 2 else -1
                bar((-s * a, -a - 0.004, z0 + 0.03), (s * b, -b - 0.004, z1 - 0.02), 0.026, 0.008, GALV, 0.0)
                bar((-b, -b + 0.006, z1), (b, -b + 0.006, z1), 0.026, 0.008, GALV, 0.0)
    # Escala de gat, plataforma i barana
    for s in (-1, 1):
        bar((s * 0.15, hw(0.1) + 0.06, 0.10), (s * 0.15, hw(H) + 0.06, H + 0.72), 0.022, 0.010, GALV, 0.0)
        for z in (1.2, 2.9, 4.4):
            bar((s * 0.15, hw(z) + 0.06, z), (s * 0.13, hw(z) - 0.01, z), 0.014, 0.008, GALV, 0.0)
    for i in range(16):
        z = 0.36 + i * 0.29
        y = hw(z) + 0.06
        cyl(0.008, 0.30, (0, y, z), GALV, (0, pi / 2, 0), 6)
    box((0.90, 0.64, 0.030), (0, 0, H + 0.012), "MAT_FnRust", 0.003)
    for x in (-0.42, 0.42):
        for y in (-0.29, 0.29):
            cyl(0.011, 0.82, (x, y, H + 0.42), GALV, segs=7)
    for z in (0.42, 0.82):
        tube([(0.18, 0.29, H + z), (0.42, 0.29, H + z), (0.42, -0.29, H + z), (-0.42, -0.29, H + z), (-0.42, 0.29, H + z), (-0.18, 0.29, H + z)], 0.010, GALV, 6)
    for z in (H + 0.42, H + 0.82):
        bar((-0.66, -0.325, z), (0.66, -0.325, z), 0.030, 0.030, GALV, 0.003)
    for i, (x, z, lit) in enumerate(((-0.42, 0.42, True), (0.38, 0.42, False), (-0.36, 0.82, False), (0.42, 0.82, True))):
        with group((x, -0.355, H + z + 0.02)):
            _flood((-0.30, -0.42, -0.75, -0.26)[i], (0.18, -0.15, 0.35, -0.25)[i], lit=lit)
    box((0.26, 0.12, 0.36), (0, -hw(1.25) - 0.07, 1.25), "MAT_FnEnamelGrey", 0.008)
    arm([(0.05, -hw(1.4) - 0.03, 1.43), (0.12, -0.34, 2.4), (0.10, -0.24, 3.8), (0.12, -0.21, H + 0.02)], 0.011, BLK, 4, 6)


def searchlight():
    """Projector antiaeri: tambor sobre forca giratòria i carretó de quatre rodes."""
    OL = "MAT_RvPaintOlive"
    for s in (-1, 1):
        bar((s * 0.34, -0.62, 0.30), (s * 0.34, 0.62, 0.30), 0.070, 0.080, OL, 0.006)
        bar((-0.50, s * 0.46, 0.225), (0.50, s * 0.46, 0.225), 0.050, 0.060, OL, 0.005)
        for q in (-1, 1):
            with group((s * 0.545, q * 0.46, 0.225), (0, s * pi / 2, 0)):
                turn([(0.150, -0.045), (0.205, -0.045), (0.222, -0.028), (0.225, 0), (0.222, 0.028), (0.205, 0.045), (0.150, 0.045)], RUB, segs=28)
                turn([(0, -0.030), (0.050, -0.034), (0.090, -0.012), (0.152, -0.030), (0.158, 0.030), (0.090, 0.006), (0.045, 0.040), (0, 0.044)], OL, segs=24)
                screws(5, 0.066, (0, 0, 0.012), STL, 0.008)
            with group((s * 0.40, q * 0.70, 0)):
                # Estabilitzadors de cargol
                turn([(0, 0), (0.070, 0), (0.066, 0.012), (0.020, 0.020), (0, 0.020)], STL, segs=16)
                cyl(0.014, 0.40, (0, 0, 0.21), STL, segs=8)
                bar((0, 0, 0.32), (-s * 0.05, -q * 0.12, 0.31), 0.045, 0.045, OL, 0.004)
                cyl(0.007, 0.16, (0, 0, 0.405), STL, (0, pi / 2, 0), 6)
    pipe([(-0.20, -0.62, 0.30), (0, -1.12, 0.26), (0.20, -0.62, 0.30)], 0.020, OL, 0.06, 8, 3)
    ring(0.045, 0.011, (0, -1.10, 0.255), STL, a=18, b=6)
    turn([(0, 0.32), (0.36, 0.32), (0.36, 0.345), (0.30, 0.350), (0.30, 0.400), (0.33, 0.405), (0.33, 0.430), (0, 0.430)], OL, segs=36)
    box((0.28, 0.20, 0.16), (0, 0.46, 0.42), OL, 0.012)
    for s in (-1, 1):
        plate([(-0.14, 0.42), (0.14, 0.42), (0.075, 1.02), (0.055, 1.20), (-0.055, 1.20), (-0.075, 1.02)], -0.020, 0.020, OL, 0.006, (s * 0.515, 0, 0), (0, 0, pi / 2))
        turn([(0, 0), (0.060, 0), (0.060, 0.030), (0.040, 0.045), (0, 0.045)], STL, (s * 0.532, 0, 1.12), (0, s * pi / 2, 0), segs=18)
        bar((s * 0.30, 0, 0.425), (s * 0.525, 0, 0.445), 0.28, 0.030, OL, 0.004)
    ring(0.15, 0.012, (0.645, 0, 1.12), BLK, (0, pi / 2, 0), 28, 7)
    for i in range(3):
        a = tau * i / 3
        tube([(0.575, 0, 1.12), (0.645, 0.15 * cos(a), 1.12 + 0.15 * sin(a))], 0.007, STL, 6)
    with aim((0, 0, 1.12), (0, -cos(0.62), sin(0.62))):
        turn([(0, -0.44), (0.16, -0.43), (0.33, -0.37), (0.425, -0.27), (0.445, -0.24), (0.445, 0.24), (0.462, 0.245), (0.462, 0.275), (0.425, 0.275), (0.425, 0.20), (0, 0.18)], OL, segs=40)
        turn([(0, 0.190), (0.20, 0.197), (0.424, 0.215), (0.424, 0.222), (0, 0.205)], "MAT_RvNeonWhite", segs=36, angle=60)
        for k in range(-4, 5):
            x = k * 0.092
            h = (0.430 ** 2 - x * x) ** 0.5
            box((0.006, 2 * h, 0.030), (x, 0, 0.250), OL, 0.0)
        for z in (-0.16, 0.06):
            ring(0.446, 0.009, (0, 0, z), OL, a=40, b=6)
        # Xemeneia de ventilació amb barret i mirilla
        with group((0, 0.44, -0.05), (-pi / 2, 0, 0)):
            turn([(0, 0), (0.075, 0), (0.075, 0.065), (0, 0.065)], OL, segs=18)
            turn([(0, 0.080), (0.095, 0.080), (0.090, 0.092), (0.030, 0.110), (0, 0.112)], OL, segs=18)
            for i in range(3):
                cyl(0.007, 0.03, (0.055 * cos(i * 2.1), 0.055 * sin(i * 2.1), 0.074), OL, segs=6)
        cyl(0.030, 0.05, (0.42, 0.12, -0.06), STL, (0, pi / 2, 0), 14)
        pipe([(-0.12, 0, -0.42), (-0.12, 0, -0.50), (0.12, 0, -0.50), (0.12, 0, -0.42)], 0.012, STL, 0.03, 7, 2)
    arm([(0.10, 0.28, 0.95), (0.20, 0.45, 0.85), (0.16, 0.52, 0.60), (0.06, 0.50, 0.49)], 0.016, RUB, 4, 7)


def rail_signal():
    """Senyal de tren de tres llums amb pantalla negra, viseres i escala."""
    box((0.50, 0.50, 0.12), (0, 0, 0.055), CONC, 0.02)
    with group((0, 0, 0.112)):
        _anchor(0.30, GALV, r=0.018)
    cyl(0.055, 3.55, (0, 0, 1.88), GALV, segs=20)
    turn([(0, 3.64), (0.062, 3.64), (0.060, 3.66), (0.02, 3.685), (0, 3.688)], GALV, segs=16)
    out = [(0.24 * cos(a), 3.32 + 0.24 * sin(a)) for a in (pi * i / 12 for i in range(13))] + [(0.24 * cos(a), 2.62 + 0.24 * sin(a)) for a in (pi + pi * i / 12 for i in range(13))]
    plate(out, -0.150, -0.143, BLK, 0.0015)
    wr = [(0.232 * cos(a), 3.32 + 0.232 * sin(a)) for a in (pi * i / 16 for i in range(17))] + [(0.232 * cos(a), 2.62 + 0.232 * sin(a)) for a in (pi + pi * i / 16 for i in range(17))]
    tube([(x, -0.1515, z) for x, z in wr + wr[:1]], 0.0070, "MAT_RvPaintWhite", 5)
    box((0.22, 0.14, 0.88), (0, -0.090, 2.97), BLK, 0.012)
    for z, m, lit in ((3.28, "MAT_RvNeonGreen", False), (2.97, "MAT_RvNeonYellow", False), (2.66, "MAT_RvNeonRed", True)):
        with group((0, -0.148, z), (pi / 2, 0, 0)):
            turn([(0, 0), (0.092, 0), (0.092, 0.014), (0.080, 0.020), (0, 0.020)], BLK, segs=24)
            turn([(0, 0.016), (0.072, 0.0185), (0.070, 0.026), (0.040, 0.040), (0, 0.045)], m if lit else {"MAT_RvNeonGreen": "MAT_FnGlassGreen", "MAT_RvNeonYellow": "MAT_FnGlassAmber"}[m], segs=24, angle=70)
            shell([(0.090, 0.010), (0.088, 0.20)], 0.003, BLK, segs=20, a0=-0.25, a1=pi + 0.25, fn=lambda a, t, r, zz: (r, zz - 0.075 * t * (1 - max(0, sin(a))) ** 1.5))
    for z in (2.72, 3.24):
        bar((0, -0.011, z), (0, -0.06, z), 0.10, 0.05, GALV, 0.004)
        ring(0.058, 0.010, (0, 0, z), GALV, a=20, b=6)
    # Escala de servei pel darrere
    for s in (-1, 1):
        bar((s * 0.15, 0.62, 0.02), (s * 0.13, 0.13, 3.10), 0.030, 0.010, GALV, 0.0)
    for i in range(9):
        t = (i + 0.9) / 10
        cyl(0.0085, 0.30, (0, 0.62 - 0.49 * t, 0.02 + 3.08 * t), GALV, (0, pi / 2, 0), 6)
    for z, y in ((1.40, 0.40), (2.90, 0.165)):
        for s in (-1, 1):
            bar((s * 0.040, 0.03, z), (s * 0.139, y, z), 0.022, 0.007, GALV, 0.0)
    box((0.22, 0.14, 0.30), (0, -0.125, 1.15), "MAT_FnEnamelGrey", 0.008)
    box((0.17, 0.010, 0.24), (0, -0.196, 1.15), "MAT_FnEnamelGrey", 0.003)
    box((0.20, 0.004, 0.11), (0, -0.064, 1.72), "MAT_RvPaintWhite", 0.001)
    for i, x in enumerate((-0.05, 0, 0.05)):
        box((0.010, 0.003, 0.060), (x, -0.0675, 1.72), BLK, 0.0)
    pipe([(0.06, -0.06, 1.30), (0.075, -0.03, 1.5), (0.072, -0.02, 2.4), (0.05, -0.05, 2.56)], 0.009, BLK, 0.06, 6, 2)


def gas_wall():
    """Llum de gas de paret: braç articulat amb clau, tulipa gravada i camisa encesa. z = 0 a la roseta."""
    from res_llums_interior import _tulip  # noqa: F401
    turn([(0, 0), (0.058, 0), (0.058, 0.005), (0.050, 0.010), (0.042, 0.012), (0.036, 0.022), (0.018, 0.028), (0, 0.030)], G, (0, 0, 0), (pi / 2, 0, 0), segs=28)
    with group((0, 0, 0), (0, 0, -pi / 2)):
        tube([(0.02, 0, 0), (0.075, 0, 0)], 0.0075, G, 9)
        turn([(0, -0.030), (0.006, -0.026), (0.012, -0.016), (0.012, 0.016), (0.006, 0.026), (0, 0.030)], G, (0.082, 0, 0), segs=14)
    with group((0, -0.082, 0), (0, 0, -pi / 2 + 0.42)):
        arm([(0.008, 0, 0), (0.070, 0, -0.034), (0.140, 0, -0.030), (0.182, 0, 0.018), (0.182, 0, 0.068)], 0.0062, G, 5, 8)
        tube(scroll((0.095, 0, 0.012), 0.036, 1.4, -1.5, 1, 18), 0.0036, G, 5)
        with group((0.182, 0, 0.072)):
            turn([(0, -0.010), (0.010, -0.010), (0.011, 0.012), (0, 0.012)], G, segs=12)
            cyl(0.0035, 0.045, (0, 0, 0), G, (pi / 2, 0, 0), 8)
            box((0.004, 0.020, 0.014), (0, -0.030, 0), G, 0.0018)
            turn([(0, 0.010), (0.012, 0.012), (0.034, 0.022), (0.036, 0.030), (0.010, 0.026), (0, 0.026)], G, segs=18)
            turn([(0, 0.024), (0.0065, 0.024), (0.0065, 0.050), (0, 0.050)], "MAT_FnPorcelain", segs=10)
            turn([(0, 0.049), (0.010, 0.051), (0.0135, 0.066), (0.011, 0.088), (0.004, 0.100), (0, 0.101)], "MAT_RvNeonWhite", segs=14, angle=80)

            def frill(a, t, r, z):
                w = max(0, t - 0.6) / 0.4
                return r * (1 + 0.05 * w * cos(10 * a)), z + 0.004 * w * cos(10 * a)
            shell([(0.031, 0.026), (0.044, 0.038), (0.060, 0.062), (0.060, 0.086), (0.054, 0.108), (0.064, 0.130), (0.078, 0.140)], 0.0025, MILK, segs=40, smooth=2, angle=80, fn=frill)


def garden_path():
    """Fanalet de camí: bolet d'acer amb lamel·les i espiga clavada en una pedra."""
    BZ = "MAT_FnBronzeDark"
    revolve([(0, 0.0), (0.105, 0.0), (0.128, 0.022), (0.118, 0.052), (0.080, 0.074), (0, 0.080)], "MAT_RvRock", segs=11, angle=32,
            fn=lambda a, t, r, z: (r * (1 + 0.10 * sin(2 * a + 0.6) + 0.07 * sin(5 * a) + 0.05 * sin(3 * a + z * 60)), max(0.0, z * (1 + 0.12 * sin(2 * a)))))
    turn([(0, 0.066), (0.052, 0.070), (0.050, 0.082), (0.026, 0.092), (0, 0.092)], BZ, segs=20)
    cyl(0.021, 0.34, (0, 0, 0.250), BZ, segs=16)
    turn([(0, 0.405), (0.060, 0.408), (0.078, 0.420), (0.078, 0.428), (0, 0.434)], BZ, segs=28)
    cyl(0.044, 0.135, (0, 0, 0.495), GLOBE, segs=20)
    for i in range(3):
        z = 0.452 + 0.036 * i
        shell([(0.088, z), (0.056, z + 0.012)], 0.003, BZ, segs=28)
        for k in range(4):
            a = tau * k / 4 + 0.4
            tube([(0.043 * cos(a), 0.043 * sin(a), z + 0.0085), (0.066 * cos(a), 0.066 * sin(a), z + 0.0075)], 0.003, BZ, 4)
    shell([(0.148, 0.548), (0.143, 0.560), (0.090, 0.588), (0.040, 0.602), (0, 0.606)], 0.005, BZ, segs=32, smooth=2)
    turn([(0, 0.555), (0.056, 0.556), (0.056, 0.566), (0, 0.590)], BZ, segs=20)
    turn([(0, 0.603), (0.012, 0.605), (0.008, 0.616), (0.012, 0.626), (0, 0.634)], BZ, segs=12)


def ship_passage():
    """Llum estanc de vaixell: colze de llautó, vidre gruixut i gàbia. z = 0 al centre de la brida."""
    with group((0, 0, 0), (pi / 2, 0, 0)):
        turn([(0, 0), (0.072, 0), (0.074, 0.004), (0.072, 0.012), (0.044, 0.016), (0.036, 0.030), (0, 0.030)], G, segs=28)
        screws(6, 0.058, (0, 0, 0.0125), G, 0.0075)
    pipe([(0, -0.025, 0), (0, -0.120, 0.0), (0, -0.120, -0.055)], 0.030, G, 0.06, 16, 7)
    with group((0, -0.120, 0)):
        turn([(0, -0.110), (0.062, -0.110), (0.066, -0.104), (0.066, -0.086), (0.058, -0.074), (0.042, -0.060), (0.040, -0.045), (0, -0.045)], G, segs=28)
        shell([(0.000, -0.268), (0.026, -0.262), (0.044, -0.240), (0.052, -0.205), (0.052, -0.106)], 0.004, "MAT_FnGlassWater", segs=24, angle=60)
        bulb((0, 0, -0.105), (0, 0, -1), 0.026)
        hoop(0.052, 0.074, -0.128, -0.108, G, 28)
        for i in range(8):
            with group((0, 0, 0), (0, 0, tau * i / 8)):
                box((0.012, 0.012, 0.016), (0.076, 0, -0.118), G, 0.002)
        for i in range(6):
            a = tau * i / 6
            tube(curve([(q * cos(a), q * sin(a), z) for q, z in ((0.067, -0.125), (0.066, -0.200), (0.056, -0.255), (0.030, -0.285), (0.006, -0.290))], 2), 0.0038, G, 6)
        for q, z in ((0.0665, -0.175), (0.0595, -0.240)):
            ring(q, 0.0036, (0, 0, z), G, a=24, b=6)
        ball(0.011, (0, 0, -0.290), G, (1, 1, 0.7), 10)
        ring(0.012, 0.0028, (0.081, 0, -0.139), G, (pi / 2, 0, 0), 12, 5)


def emergency_twin():
    """Llum d'emergència: caixa de bateria amb dos focus orientables i pilot."""
    box((0.32, 0.105, 0.17), (0, -0.0525, 0), "MAT_RvPlasticWhite", 0.012, segs=3)
    box((0.285, 0.010, 0.120), (0, -0.1045, -0.010), "MAT_RvPlasticGrey", 0.004)
    for i in range(6):
        box((0.10, 0.004, 0.0045), (-0.070, -0.1100, 0.026 - 0.012 * i), BLK, 0.0)
    box((0.085, 0.004, 0.046), (0.070, -0.1105, 0.012), "MAT_RvPlasticGreen", 0.001)
    # Fletxa de sortida
    plate([(0.045, 0.0085), (0.074, 0.0085), (0.074, 0.001), (0.094, 0.012), (0.074, 0.023), (0.074, 0.0155), (0.045, 0.0155)], -0.1142, -0.1120, "MAT_RvPlasticWhite", 0.0)
    for x, m in ((0.045, "MAT_FnPilotRed"), (0.065, "MAT_FnGlassGreen")):
        cyl(0.005, 0.008, (x, -0.111, -0.042), m, (pi / 2, 0, 0), 10)
    turn([(0, 0), (0.007, 0), (0.007, 0.006), (0, 0.007)], "MAT_FnRed", (0.095, -0.109, -0.042), (pi / 2, 0, 0), segs=12)
    for s in (-1, 1):
        turn([(0, 0.080), (0.026, 0.082), (0.026, 0.094), (0.014, 0.102), (0.012, 0.112), (0, 0.114)], "MAT_RvPlasticGrey", (s * 0.095, -0.052, 0), segs=16)
        ball(0.016, (s * 0.095, -0.052, 0.118), "MAT_RvPlasticGrey", segs=12)
        with aim((s * 0.095, -0.052, 0.150), (s * 0.55, -1, -0.42 if s > 0 else -0.10)):
            turn([(0, -0.048), (0.022, -0.045), (0.036, -0.026), (0.050, 0.010), (0.056, 0.030), (0.056, 0.042), (0.049, 0.042), (0.047, 0.030), (0, 0.022)], "MAT_RvPlasticWhite", segs=24, angle=50)
            turn([(0, 0.026), (0.047, 0.034), (0.046, 0.039), (0, 0.047)], BULB, segs=20, angle=70)
            for k in range(3):
                box((0.092, 0.003, 0.003), (0, 0.022 * (k - 1), 0.0445), STL, 0.0)
    pipe([(0.12, -0.05, 0.080), (0.12, -0.02, 0.135), (0.12, -0.014, 0.30)], 0.007, "MAT_RvPlasticWhite", 0.03, 8, 3)


_T, _P = "terra", "paret"
ASSETS = {
    "RV_LampPostThreeGlobes": (three_globes, "Fanal de ferro fos de tres globus", _T, ["carrer", "passeig", "plaça", "encès"]),
    "RV_WallLanternArm": (wall_lantern, "Fanal de façana amb palomilla de voluta", _P, ["carrer", "poble", "masia", "encès"]),
    "RV_SteppedLightPylon": (deco_column, "Pilona de llum déco esglaonada amb aletes de vidre", _T, ["plaça", "teatre", "ajuntament", "déco", "encès"]),
    "RV_ConcreteLampPost60s": (concrete_60s, "Farola de formigó dels seixanta amb cap d'alumini", _T, ["carretera", "carrer", "polígon", "encès"]),
    "RV_LampPostBent": (bent_lamp, "Farola vinclada amb el cap penjant del cable", _T, ["carrer", "carretera", "ruïna", "apagat"]),
    "RV_FloodlightTower": (flood_tower, "Torre petita de focus d'estadi, dos encesos", _T, ["estadi", "camp", "presó", "port", "encès"]),
    "RV_Searchlight": (searchlight, "Projector antiaeri sobre carretó", _T, ["búnker", "militar", "port", "encès"]),
    "RV_RailSignalLight": (rail_signal, "Senyal de tren de tres llums, en vermell", _T, ["via de tren", "estació", "encès"]),
    "RV_GasWallLamp": (gas_wall, "Llum de gas de paret amb braç articulat", _P, ["casa", "carreró", "taverna", "encès"]),
    "RV_GardenPathLight": (garden_path, "Fanalet de camí de jardí amb lamel·les", _T, ["jardí", "motel", "parc", "encès"]),
    "RV_ShipPassageLight": (ship_passage, "Llum estanc de vaixell de llautó amb gàbia", _P, ["vaixell", "port", "far", "encès"]),
    "RV_EmergencyTwinSpot": (emergency_twin, "Llum d'emergència de bateria amb dos focus", _P, ["hospital", "fàbrica", "metro", "cinema", "encès"]),
}
