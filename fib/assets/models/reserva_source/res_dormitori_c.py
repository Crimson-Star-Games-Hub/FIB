"""Petits del dormitori: orinal, planxa, cistell, estenedor i joguines velles."""
from math import cos, pi, sin, tau

import bpy

import mansion_builder_lib as L
from furn_lib import P, add, ball, bar, box, cushion, cyl, group, merge, pipe, ring, sheet, turn
from pilot_car import loft
from res_dormitori_lib import arch, drape, folded, garment, heap, lay, nz, oval, petal, shoe, tube

FAMILY = "mobiliari"
WAL, OAK, PINE, BIRCH = "MAT_FnWalnut", "MAT_FnOak", "MAT_FnPine", "MAT_RvBirch"
BRASS, IRON, STEEL, LINEN = "MAT_FnBrass", "MAT_FnIron", "MAT_FnSteel", "MAT_FnLinen"


def fuse(i0, mat, voxel=0.010, ratio=0.35, smooth=5):
    """Uneix les peces des de `i0` en una sola malla contínua, com fusta tallada."""
    parts = P[i0:]
    del P[i0:]
    obj = L.join(parts, "Fos")
    for kind, vals in (("REMESH", {"mode": "VOXEL", "voxel_size": voxel}), ("SMOOTH", {"factor": 0.6, "iterations": smooth}), ("DECIMATE", {"ratio": ratio})):
        mod = obj.modifiers.new(kind, kind)
        for k, v in vals.items():
            setattr(mod, k, v)
    L._apply_mods(obj)
    L._assign(obj, mat)
    L._shade(obj, 70)
    bpy.context.view_layer.update()
    return add(obj)


def chamber_pot():
    """Orinal de porcellana amb nansa, filet blau i la tapa recolzada."""
    oval([(0.0, 0.070, 0.070, 0.070), (0.010, 0.074, 0.074, 0.074), (0.016, 0.070, 0.070, 0.070), (0.040, 0.100, 0.100, 0.100), (0.085, 0.118, 0.118, 0.118), (0.125, 0.112, 0.112, 0.112), (0.142, 0.106, 0.106, 0.106), (0.150, 0.122, 0.122, 0.122), (0.155, 0.128, 0.128, 0.128), (0.160, 0.122, 0.122, 0.122), (0.150, 0.100, 0.100, 0.100), (0.120, 0.104, 0.104, 0.104), (0.060, 0.098, 0.098, 0.098), (0.026, 0.055, 0.055, 0.055)], "MAT_FnPorcelain", 36)
    ring(0.1165, 0.0022, (0, 0, 0.100), "MAT_RvTileBlue", a=36, b=6)
    ring(0.1280, 0.0022, (0, 0, 0.155), "MAT_RvTileBlue", a=36, b=6)
    tube([(0.108, 0, 0.136), (0.150, 0, 0.142), (0.176, 0, 0.112), (0.168, 0, 0.072), (0.140, 0, 0.060), (0.112, 0, 0.066)], [0.010, 0.011, 0.012, 0.011, 0.010, 0.009], "MAT_FnPorcelain", 10, 4)
    with group((-0.182, -0.02, 0.124), (0, 1.12, 0.1)):
        oval([(0.0, 0.124, 0.124, 0.124), (0.004, 0.128, 0.128, 0.128), (0.010, 0.124, 0.124, 0.124), (0.026, 0.070, 0.070, 0.070), (0.034, 0.018, 0.018, 0.018), (0.040, 0.011, 0.011, 0.011), (0.052, 0.020, 0.020, 0.020), (0.062, 0.012, 0.012, 0.012), (0.064, 0.003, 0.003, 0.003)], "MAT_FnPorcelain", 32)
        ring(0.0985, 0.0020, (0, 0, 0.018), "MAT_RvTileBlue", a=32, b=6)


def ironing_board():
    """Taula de planxar de fusta amb la camisa a mitges i la planxa dreta."""
    pts = []
    for i in range(36):
        a = tau * i / 36
        c, s = cos(a), sin(a)
        w = 0.165 * (1.0 if c < 0 else (1 - 0.62 * c ** 1.6))
        pts.append((0.66 * (abs(c) ** (0.35 if c < 0 else 0.9)) * (1 if c > 0 else -1), w * (abs(s) ** 0.8) * (1 if s > 0 else -1)))
    for z0, z1, k, m in ((0.835, 0.853, 0.985, PINE), (0.850, 0.868, 1.0, "MAT_RvCanvasSand")):
        o = loft([[(x * k, y * k, z0)for x, y in pts], [(x * k * 1.004, y * k * 1.02, z1 - 0.005) for x, y in pts], [(x * k * 0.985, y * k * 0.95, z1) for x, y in pts]], "Post", m)
        L._shade(o, 60)
        add(o)
    for s in (-1, 1):
        bar((-0.50, s * 0.150, 0.010), (0.30, s * 0.075, 0.826), 0.020, 0.036, OAK, 0.004)
        bar((0.42, s * 0.125, 0.010), (-0.34, s * 0.100, 0.826), 0.020, 0.036, OAK, 0.004)
    for x, z, w in ((-0.50, 0.022, 0.36), (0.42, 0.022, 0.31), (0.30, 0.815, 0.19), (-0.34, 0.815, 0.24), (-0.42, 0.095, 0.30), (0.345, 0.095, 0.26)):
        cyl(0.011, w, (x, 0, z), OAK, (pi / 2, 0, 0), 12)
    cyl(0.006, 0.27, (-0.045, 0, 0.483), STEEL, (pi / 2, 0, 0), 10)
    for x in (-0.36, -0.30, -0.24):
        box((0.018, 0.20, 0.016), (x, 0, 0.828), OAK, 0.002)
    # Camisa estesa que cau per la vora
    lay([(-0.300, 0.52), (-0.215, 0.66), (-0.180, 0.80), (-0.160, 0.872), (-0.05, 0.885), (0.08, 0.885), (0.160, 0.870), (0.178, 0.78), (0.185, 0.70)], -0.06, 0.34, LINEN, 0.016, 4, 30, 16, 0.005, "y", 24, 0.05)
    lay([(-0.10, 0.884), (-0.170, 0.868), (-0.190, 0.80), (-0.196, 0.66), (-0.200, 0.50)], 0.31, 0.42, LINEN, 0.010, 7, 20, 8, 0.012, "y", 34, 0.03)
    with group((-0.44, 0.0, 0.868), (0, 0, 0.25)):
        iron()
    for i in range(3):  # reixeta de repòs
        tube([(-0.60, -0.06 + 0.06 * i, 0.872), (-0.34, -0.06 + 0.06 * i, 0.872)], 0.003, IRON, 6)


def iron():
    """Planxa elèctrica antiga, punta cap a +X, reposada sobre el taló de la reixeta."""
    def sole(k, z):
        out = []
        for i in range(24):
            a = tau * i / 24
            c, s = cos(a), sin(a)
            x = 0.105 * (abs(c) ** (0.5 if c < 0 else 1.0)) * (1 if c > 0 else -1)
            out.append((x * k, 0.052 * k * (abs(s) ** 0.8) * (1 if s > 0 else -1) * (1 if c < 0 else (1 - 0.55 * c ** 2)), z))
        return out
    o = loft([sole(1.0, 0.007), sole(1.0, 0.020)], "Sola", "MAT_FnChrome")
    L._shade(o, 40)
    add(o)
    o = loft([sole(0.94, 0.0185), sole(0.92, 0.034), sole(0.80, 0.050), sole(0.58, 0.060)], "Cos", "MAT_FnChrome")
    L._shade(o, 60)
    add(o)
    for x in (-0.055, 0.045):
        tube([(x, 0, 0.052), (x * 1.05, 0, 0.082), (x * 0.9, 0, 0.104)], 0.006, IRON, 8, 3)
    tube([(-0.078, 0, 0.106), (-0.03, 0, 0.112), (0.03, 0, 0.114), (0.066, 0, 0.108)], [0.012, 0.016, 0.016, 0.011], "MAT_FnBakelite", 12, 4)
    tube([(-0.072, 0, 0.060), (-0.12, 0.0, 0.075), (-0.16, 0.05, 0.02), (-0.17, 0.12, 0.012), (-0.12, 0.145, 0.0)], 0.0045, "MAT_FnBookRed", 7, 4)


def laundry_basket():
    """Cistell de vímet trenat amb nanses i roba bruta que en desborda."""
    rows = 15
    secs = [(0.004, 0.20, 0.155, 0.155, 2.6)]
    for i in range(rows * 2 + 1):
        t = i / (rows * 2)
        k = 1 + 0.18 * t + (0.018 if i % 2 else -0.012)
        secs.append((0.012 + 0.30 * t, 0.215 * k, 0.165 * k, 0.165 * k, 2.6))
    for z, k in ((0.312, 1.13), (0.20, 1.06), (0.10, 1.0)):
        secs.append((z, 0.215 * k, 0.165 * k, 0.165 * k, 2.6))
    oval(secs, "MAT_RvWicker", 40, angle=80)
    for j in range(20):
        a = tau * (j + 0.5) / 20
        c, s = cos(a), sin(a)
        k = [(1 if q > 0 else -1) * abs(q) ** (2 / 2.6) for q in (c, s)]
        tube([(0.219 * k[0], 0.169 * k[1], 0.006), (0.238 * k[0], 0.184 * k[1], 0.16), (0.257 * k[0], 0.198 * k[1], 0.312)], 0.0055, "MAT_RvWicker", 6)
    for z, r in ((0.316, 0.010), (0.010, 0.008)):
        kk = 1.185 if z > 0.1 else 1.0
        for o in (0.0, 0.5):
            tube([((0.215 * kk + 0.004 * cos(i * 1.6 + o * 6.28)) * (1 if cos(tau * i / 48) > 0 else -1) * abs(cos(tau * i / 48)) ** 0.77, (0.165 * kk + 0.004 * cos(i * 1.6 + o * 6.28)) * (1 if sin(tau * i / 48) > 0 else -1) * abs(sin(tau * i / 48)) ** 0.77, z + 0.004 * sin(i * 1.6 + o * 6.28)) for i in range(49)], r * 0.8, "MAT_RvWicker", 6)
    for s in (-1, 1):
        tube([(s * 0.250, -0.075, 0.30), (s * 0.268, -0.055, 0.365), (s * 0.274, 0, 0.392), (s * 0.268, 0.055, 0.365), (s * 0.250, 0.075, 0.30)], 0.010, "MAT_RvWicker", 8, 4)
    oval([(0.02, 0.20, 0.15, 0.15, 2.6), (0.24, 0.222, 0.170, 0.170, 2.6)], LINEN, 28)
    heap(-0.06, 0.015, 0.225, 0.150, 0.130, 0.19, LINEN, 2, nu=30, nv=9)
    heap(0.10, -0.015, 0.225, 0.125, 0.120, 0.115, "MAT_RvCanvasBlue", 7, nu=26, nv=8)
    lay([(-0.02, 0.36), (-0.12, 0.360), (-0.190, 0.345), (-0.222, 0.30), (-0.222, 0.20), (-0.216, 0.09)], -0.13, 0.02, "MAT_FnCheck", 0.014, 3, 20, 10, 0.005, "y", 32, 0.03)
    lay([(0.02, 0.360), (0.14, 0.375), (0.225, 0.362), (0.276, 0.32), (0.282, 0.22), (0.280, 0.13)], -0.05, 0.03, "MAT_FnVelvetRed", 0.008, 5, 20, 6, 0.010, "x", 40, 0.02)


def clothes_horse():
    """Estenedor plegable de fusta en X amb camises, tovallola i mitjons."""
    ends = []
    for s in (-1, 1):
        x = s * 0.40
        bar((x, -0.30, 0.004), (x, 0.24, 1.22), 0.018, 0.030, BIRCH, 0.003)
        bar((x - s * 0.020, 0.30, 0.004), (x - s * 0.020, -0.24, 1.22), 0.018, 0.030, BIRCH, 0.003)
        cyl(0.006, 0.055, (x - s * 0.010, 0, 0.690), STEEL, (0, pi / 2, 0), 10)
    for t in (0.10, 0.42, 0.78, 0.97):
        for s in (-1, 1):
            y, z = s * (-0.30 + 0.54 * t), 1.216 * t + 0.004
            cyl(0.009, 0.84 if s > 0 else 0.80, (0, y, z), BIRCH, (0, pi / 2, 0), 10)
            ends.append((y, z))
    y0, z0 = -(-0.30 + 0.54 * 0.97), 1.216 * 0.97 + 0.004
    drape(-0.34, 0.10, y0, z0, 0.52, 0.34, LINEN, 2, r=0.009, nu=26, nv=16)
    drape(0.16, 0.36, y0, z0, 0.30, 0.38, "MAT_FnCheck", 6, r=0.009, nu=20, nv=9)
    drape(-0.30, 0.02, -y0, z0, 0.30, 0.55, "MAT_RvCanvasBlue", 9, r=0.009, nu=24, nv=12)
    drape(0.10, 0.33, -y0, z0, 0.26, 0.42, "MAT_RvKnitGrey", 4, r=0.009, nu=20, nv=9, thick=0.008)
    y1, z1 = -(-0.30 + 0.54 * 0.10), 1.216 * 0.10
    _ = (y1, z1)
    y2, z2 = -0.30 + 0.54 * 0.42, 1.216 * 0.42 + 0.004
    for i, x in enumerate((-0.24, -0.13, 0.16)):  # mitjons
        with group((x, y2, z2)):
            tube([(0, 0.010, -0.075), (0, 0.016, -0.004), (0, 0.0, 0.020), (0, -0.016, -0.004), (0, -0.020, -0.10), (0, -0.022, -0.175), (0, -0.046, -0.212), (0, -0.095 - 0.01 * i, -0.222)], [0.022, 0.022, 0.012, 0.023, 0.024, 0.026, 0.025, 0.012], "MAT_RvKnitGrey", 10, 2)


def rocking_horse():
    """Cavallet de fusta tallat i repintat, amb sella, crinera i balancins."""
    paint, red = "MAT_RvWoodWhite", "MAT_RvWoodRed"
    i0 = len(P)
    # Cos en Y (cap a -Y); lofts fosos en una sola talla
    rings = []
    for y, r, h, z in ((0.265, 0.03, 0.04, 0.565), (0.250, 0.075, 0.080, 0.560), (0.19, 0.098, 0.108, 0.552), (0.08, 0.096, 0.100, 0.540), (-0.04, 0.090, 0.100, 0.538), (-0.14, 0.092, 0.118, 0.552), (-0.21, 0.075, 0.105, 0.570), (-0.245, 0.03, 0.05, 0.578)):
        rings.append([(r * cos(tau * j / 18), y, z + h * sin(tau * j / 18)) for j in range(18)])
    add(loft(rings, "Cos", paint))
    rings = []
    for y, z, w, h, t in ((-0.13, 0.560, 0.062, 0.115, 0.2), (-0.200, 0.660, 0.052, 0.088, 0.55), (-0.265, 0.765, 0.044, 0.068, 0.8), (-0.305, 0.850, 0.042, 0.058, 1.15), (-0.345, 0.885, 0.045, 0.054, 1.9), (-0.395, 0.862, 0.039, 0.046, 2.25), (-0.440, 0.822, 0.031, 0.036, 2.3), (-0.472, 0.790, 0.027, 0.030, 2.3), (-0.488, 0.774, 0.014, 0.016, 2.3)):
        # t: angle de la secció, perpendicular al coll i després al cap
        rings.append([(w * cos(tau * j / 14), y - h * sin(tau * j / 14) * cos(t - 0.0), z + h * sin(tau * j / 14) * sin(t) * (1 if t > 0 else 1)) for j in range(14)])
    add(loft(rings, "Coll", paint))
    for s in (-1, 1):
        tube([(s * 0.060, -0.17, 0.545), (s * 0.085, -0.245, 0.43), (s * 0.100, -0.300, 0.33), (s * 0.115, -0.350, 0.225)], [0.050, 0.034, 0.022, 0.018], paint, 10, 3)
        tube([(s * 0.060, 0.185, 0.555), (s * 0.090, 0.260, 0.45), (s * 0.100, 0.265, 0.35), (s * 0.115, 0.345, 0.225)], [0.066, 0.045, 0.024, 0.018], paint, 10, 3)
        tube([(s * 0.026, -0.305, 0.905), (s * 0.032, -0.303, 0.935), (s * 0.030, -0.312, 0.962)], [0.013, 0.012, 0.004], paint, 8, 2)
    fuse(i0, paint, 0.0085, 0.22, 4)
    for s in (-1, 1):
        for y in (-0.352, 0.347):  # peülles
            turn([(0, 0), (0.026, 0), (0.021, 0.034), (0, 0.036)], "MAT_FnBlack", (s * 0.116, y, 0.202), segs=14)
        # Balancí corbat
        n = 22
        rings = []
        for i in range(n + 1):
            y = -0.56 + 1.12 * i / n
            z = 0.018 + 0.36 * y * y
            rings.append([(s * 0.135 + a, y, z + b) for a, b in ((-0.014, -0.016), (0.014, -0.016), (0.016, 0.0), (0.014, 0.020), (-0.014, 0.020), (-0.016, 0.0))])
        o = loft(rings, "Balanci", red)
        L._shade(o, 40)
        add(o)
        for y in (-0.352, 0.347):  # tacs entre balancí i peülla
            box((0.040, 0.075, 0.150), (s * 0.128, y, 0.128), red, 0.006)
        ball(0.0075, (s * 0.0405, -0.372, 0.886), "MAT_FnBakelite", (0.5, 1, 1), 10)
        ring(0.010, 0.0018, (s * 0.0420, -0.372, 0.886), "MAT_FnBlack", (0, pi / 2, 0), 14, 5)
    for y in (-0.352, 0.0, 0.347):
        cyl(0.014, 0.262, (0, y, 0.018 + 0.36 * y * y + 0.020), red, (0, pi / 2, 0), 12)
    box((0.235, 0.16, 0.014), (0, 0.0, 0.049), red, 0.004)
    # Sella, manta, brida i agafador
    sheet(lambda u, v: ((0.100 + 0.004) * sin((u - 0.5) * 3.7), -0.075 + 0.20 * v, 0.545 + (0.108 + 0.004 * sin(v * pi)) * cos((u - 0.5) * 3.7)), 18, 6, 0.007, "MAT_FnVelvetRed")
    sheet(lambda u, v: ((0.082 + 0.010 * sin(v * pi)) * sin((u - 0.5) * 2.4), -0.055 + 0.155 * v, 0.556 + 0.108 * cos((u - 0.5) * 2.4) + 0.030 * (2 * v - 1) ** 2), 14, 8, 0.013, "MAT_FnLeather")
    for z, y, w, tilt in ((0.835, -0.428, 0.036, 0.75), (0.880, -0.352, 0.0485, 0.75)):
        ring(w, 0.0035, (0, y, z), "MAT_FnLeather", (pi / 2 - tilt, 0, 0), 20, 6)
    cyl(0.011, 0.24, (0, -0.268, 0.815), red, (0, pi / 2, 0), 12, 0.004)
    # Crinera i cua de crin
    for i in range(9):
        t = i / 8
        y, z = -0.300 + 0.150 * t, 0.945 - 0.235 * t
        s = -1 if i % 2 else 1
        tube([(0, y + 0.004, z - 0.008), (s * 0.022, y + 0.030, z + 0.006), (s * 0.052, y + 0.036, z - 0.040), (s * (0.062 + 0.01 * nz(i, 1, 1)), y + 0.018, z - 0.105)], [0.012, 0.015, 0.012, 0.002], "MAT_RvStraw", 6, 3)
    for i in range(6):
        k = nz(i * 1.3, 2, 2)
        tube([(0.006 * (i - 2.5), 0.258, 0.590), (0.010 * (i - 2.5), 0.315, 0.585 + 0.02 * k), (0.015 * (i - 2.5), 0.355 + 0.02 * k, 0.49), (0.012 * (i - 2.5), 0.345 + 0.04 * k, 0.37)], [0.010, 0.014, 0.012, 0.002], "MAT_RvStraw", 6, 3)


def hair(u, v):
    """Casquet de cabells: curt al front (a -Y) i llarg al darrere."""
    a = (u - 0.5) * tau
    front = max(0.0, -cos(a))
    q = 0.02 + v * (1.85 - 0.92 * front ** 0.7) 
    return 0.0485 * sin(a) * sin(q), 0.049 * cos(a) * sin(q) + 0.004 - 0.006 * front * v, 0.006 + 0.053 * cos(q)


def doll():
    """Nina de porcellana asseguda, amb un ull perdut i el vestit descolorit."""
    skin, dress = "MAT_FnPorcelain", "MAT_RvCanvasBlue"
    rings = []
    for z, r in ((0.000, 0.085), (0.008, 0.098), (0.035, 0.088), (0.080, 0.062), (0.120, 0.042), (0.140, 0.040), (0.165, 0.047), (0.190, 0.040), (0.202, 0.022)):
        rings.append([(r * (1 + (0.10 * sin(j * 5 * tau / 30) if z < 0.1 else 0)) * cos(tau * j / 30), r * 0.86 * (1 + (0.10 * sin(j * 5 * tau / 30) if z < 0.1 else 0)) * sin(tau * j / 30) - (0.02 if z < 0.05 else 0), z) for j in range(30)])
    o = loft(rings, "Vestit", dress)
    L._shade(o, 80)
    add(o)
    turn([(0.036, 0.186), (0.052, 0.190), (0.050, 0.198), (0.018, 0.206), (0, 0.206)], LINEN, segs=20)
    for i in range(3):
        cyl(0.004, 0.003, (0, -0.0385 - 0.001 * i, 0.178 - 0.018 * i), BRASS, (pi / 2, 0, 0), 8)
    cyl(0.014, 0.03, (0, 0, 0.212), skin, segs=12)
    with group((0.0, -0.004, 0.268), (0.16, 0.10, 0.12)):
        i0 = len(P)
        ball(0.046, (0, 0, 0.004), skin, (0.94, 0.96, 1.08), 20)
        ball(0.018, (0.020, -0.028, -0.014), skin, segs=12)
        ball(0.018, (-0.020, -0.028, -0.014), skin, segs=12)
        ball(0.012, (0, -0.032, -0.034), skin, segs=10)
        tube([(0, -0.040, 0.010), (0, -0.0475, -0.006)], [0.004, 0.006], skin, 8)
        fuse(i0, skin, 0.0042, 0.35, 3)
        for s in (-1, 1):
            ball(0.0075, (s * 0.0165, -0.0395, 0.008), "MAT_FnInk" if s > 0 else "MAT_RvGlassBlue", (1.0, 0.55, 0.85), 10)
            tube([(s * 0.008, -0.0460, 0.0185), (s * 0.017, -0.0440, 0.0225), (s * 0.027, -0.0370, 0.0185)], 0.0011, "MAT_FnStain", 5, 2)
        petal(-0.001, -0.0225, 0.25, 0.009, 0.0032, -0.0455, "MAT_FnVelvetRed")
        petal(0.001, -0.0225, pi - 0.25, 0.009, 0.0032, -0.0455, "MAT_FnVelvetRed")
        sheet(lambda u, v: hair(u, v), 28, 9, 0.007, "MAT_FnHairCarved")
        for i in range(14):  # tirabuixons
            a = -0.55 + (pi + 1.10) * i / 13
            x, y = 0.045 * cos(a), 0.045 * sin(a) + 0.003
            tube([(x, y, 0.012), (x * 1.18 + 0.004 * nz(i, 1, 2), y * 1.18, -0.022), (x * 1.10, y * 1.12, -0.060 - 0.008 * nz(i, 5, 2))], [0.010, 0.0115, 0.006], "MAT_FnHairCarved", 7, 3)
        for s in (-1, 1):
            petal(0.030, 0.047, pi / 2 + s * 1.15, 0.034, 0.011, -0.030, "MAT_FnVelvetRed", 0.5)
        ball(0.007, (0.030, -0.032, 0.047), "MAT_FnVelvetRed", segs=8)
    for s in (-1, 1):  # mànigues bufades, braços i mans; cames i sabatetes
        cushion((0.036, 0.036, 0.040), (s * 0.052, -0.004, 0.172), dress, 0.3, (0, -s * 0.5, 0), 0.018, 0.002, 5)
        tube([(s * 0.054, -0.006, 0.162), (s * 0.080, -0.022, 0.118), (s * 0.084, -0.055, 0.080), (s * 0.080, -0.070, 0.066)], [0.009, 0.0085, 0.007, 0.009], skin, 8, 3)
        ball(0.0105, (s * 0.079, -0.076, 0.061), skin, (0.8, 1.2, 0.7), 10)
        tube([(s * 0.035, -0.060, 0.030), (s * 0.052, -0.130, 0.026), (s * 0.060 + 0.006, -0.196, 0.019)], [0.017, 0.013, 0.010], LINEN, 10, 3)
        with group((s * 0.060 + 0.006, -0.210, 0.0235), (-1.40, 0, s * 0.10)):
            with group((0, 0, 0)):
                oval([(0.0, 0.011, 0.028, 0.018), (0.004, 0.013, 0.030, 0.020), (0.012, 0.012, 0.028, 0.019), (0.022, 0.010, 0.010, 0.017)], "MAT_RvLeatherBlack", 14)
    sheet(lambda u, v: (0.098 * cos(pi + pi * u) * (0.90 + 0.14 * v), -0.018 + 0.080 * sin(pi + pi * u) * (0.90 + 0.16 * v), 0.012 - 0.006 * v + 0.0045 * sin(u * 60)), 60, 2, 0.002, LINEN)


def doll_house():
    """Casa de nines de dues plantes i golfes, amb la façana oberta i mobles petits."""
    w, d, h = 0.68, 0.32, 0.50
    wall, trim = "MAT_RvPaintCream", "MAT_RvWoodWhite"
    box((w + 0.10, d + 0.10, 0.030), (0, 0, 0.015), "MAT_RvWoodGreen", 0.006)
    z0 = 0.0285
    for s in (-1, 1):
        box((0.012, d, h), (s * (w / 2 - 0.006), 0, z0 + h / 2), wall, 0.001)
        for z in (0.16, 0.40):  # finestres laterals
            box((0.004, 0.085, 0.120), (s * (w / 2 + 0.0015), 0.0, z), trim, 0.001)
            box((0.004, 0.070, 0.105), (s * (w / 2 + 0.0032), 0.0, z), "MAT_FnGlassDirty", 0.0)
            box((0.005, 0.005, 0.101), (s * (w / 2 + 0.0045), 0.0, z), trim, 0.0)
            box((0.005, 0.066, 0.005), (s * (w / 2 + 0.0048), 0.0, z), trim, 0.0)
    apex = z0 + h + 0.21
    add(L.prism_xz([(-w / 2 + 0.010, z0 + 0.002), (w / 2 - 0.010, z0 + 0.002), (w / 2 - 0.010, z0 + h + 0.004), (0, apex - 0.002), (-w / 2 + 0.010, z0 + h + 0.004)], 0.010, 0, wall, 0.0, (0, d / 2 - 0.0075, 0)))
    for z in (0.255, z0 + h - 0.004):
        box((w - 0.022, d - 0.010, 0.012), (0, -0.002, z), PINE, 0.001)
    box((w - 0.022, d - 0.010, 0.006), (0, -0.002, z0 + 0.0045), PINE, 0.0)
    for z, hh in ((0.141, 0.214), (0.390, 0.254)):
        box((0.010, d - 0.014, hh), (0.02, 0.0, z), wall, 0.001)
    for x0, x1, z, hh, m in ((-0.326, 0.013, 0.141, 0.212, "MAT_RvPaintMint"), (0.027, 0.326, 0.141, 0.212, "MAT_FnBookRed"), (-0.326, 0.013, 0.390, 0.252, "MAT_RvPaintPink"), (0.027, 0.326, 0.390, 0.252, "MAT_FnFormicaGreen")):
        box((x1 - x0, 0.003, hh), ((x0 + x1) / 2, d / 2 - 0.0125, z), m, 0.0)
    # Teulada amb rajoles d'escata, xemeneia
    ln = ((w / 2 + 0.045) ** 2 + (0.21 * (w / 2 + 0.045) / (w / 2)) ** 2) ** 0.5
    a = pi / 2 - (pi / 2 - 0.0) + 0.0
    a = 0.5524
    for s in (-1, 1):
        with group((0, 0, apex + 0.004), (0, s * a, 0)):
            box((ln, d + 0.05, 0.010), (s * ln / 2, 0, 0.005), PINE, 0.001)
            for i in range(8):
                box((ln / 8 + 0.010, d + 0.056 + 0.002 * (i % 2), 0.006), (s * (ln * (i + 0.5) / 8), 0, 0.0135), "MAT_RvWoodRed", 0.001, (0, s * -0.07, 0))
    cyl(0.009, d + 0.06, (0, 0, apex + 0.021), "MAT_RvWoodRed", (pi / 2, 0, 0), 12)
    box((0.060, 0.050, 0.17), (0.19, 0.05, apex - 0.005), "MAT_RvBrickPlain", 0.002)
    box((0.074, 0.064, 0.014), (0.19, 0.05, apex + 0.082), trim, 0.003)
    for x in (-0.014, 0.014):
        cyl(0.009, 0.03, (0.19 + x, 0.05, apex + 0.100), "MAT_FnTerracotta", segs=10)

    def front(sgn):
        """Mitja façana amb finestres; l'eix és a x = 0 i creix cap a sgn·X."""
        q = w / 2 - 0.002
        add(L.prism_xz([(0, z0 + 0.004), (sgn * q, z0 + 0.004), (sgn * q, z0 + h + (0.206 if True else 0)), (0, z0 + h - 0.002)], 0.012, 0, wall, 0.0, (0, -0.007, 0)))
        for z, hh in ((0.155, 0.125), (0.395, 0.145)):
            x = sgn * 0.155
            box((0.128, 0.020, hh + 0.018), (x, -0.007, z), trim, 0.002)
            box((0.108, 0.0225, hh), (x, -0.007, z), "MAT_FnGlassDirty", 0.0)
            box((0.006, 0.0245, hh - 0.004), (x, -0.007, z), trim, 0.0)
            box((0.104, 0.0240, 0.006), (x, -0.007, z + 0.02), trim, 0.0)
            for e in (-1, 1):
                box((0.040, 0.006, hh + 0.012), (x + e * 0.087, -0.0155, z), "MAT_RvWoodGreen", 0.001)
        for z in (0.10, 0.45):
            cyl(0.004, 0.03, (0, -0.007, z), BRASS, segs=8)
    with group((-w / 2 - 0.001, -d / 2, 0), (0, 0, -1.75)):
        front(1)
    with group((w / 2 + 0.001, -d / 2, 0), (0, 0, 0.85)):
        front(-1)
    # Mobles minúsculs
    with group((-0.22, 0.03, 0.262)):  # llit
        box((0.10, 0.19, 0.022), (0, 0, 0.026), WAL, 0.003)
        cushion((0.094, 0.18, 0.022), (0, 0, 0.044), "MAT_FnVelvetRed", 0.2, r=0.009, wrinkle=0.001, n=4)
        cushion((0.066, 0.036, 0.018), (0, 0.066, 0.060), LINEN, 0.5, r=0.008, wrinkle=0.001, n=4)
        arch(-0.053, 0.053, lambda x: 0.0, lambda x: 0.085 + 0.022 * cos(x * 29), 0.099, 0.008, WAL, 8, 0.001)
        arch(-0.053, 0.053, lambda x: 0.0, lambda x: 0.050 + 0.012 * cos(x * 29), -0.099, 0.008, WAL, 8, 0.001)
    with group((-0.05, 0.08, 0.2615)):
        box((0.070, 0.045, 0.110), (0, 0, 0.056), WAL, 0.002)
        for z in (0.03, 0.06, 0.09):
            box((0.060, 0.004, 0.024), (0, -0.0235, z), OAK, 0.001)
    with group((-0.16, 0.0, z0 + 0.0075)):  # taula i cadires
        turn([(0, 0), (0.024, 0), (0.007, 0.010), (0.006, 0.062), (0.050, 0.066), (0.050, 0.071), (0, 0.071)], WAL, segs=18)
        turn([(0, 0.0712), (0.009, 0.0712), (0.015, 0.079), (0.013, 0.079), (0, 0.074)], "MAT_FnPorcelain", segs=12)
        for x, r in ((-0.085, pi / 2), (0.090, -1.2)):
            with group((x, 0, 0), (0, 0, r)):
                box((0.036, 0.036, 0.005), (0, 0, 0.040), OAK, 0.001)
                for p in (-1, 1):
                    box((0.005, 0.005, 0.088), (p * 0.015, 0.016, 0.044), OAK, 0.0)
                    box((0.005, 0.005, 0.040), (p * 0.015, -0.015, 0.020), OAK, 0.0)
                box((0.034, 0.004, 0.018), (0, 0.016, 0.077), OAK, 0.001)
    with group((0.19, 0.07, z0 + 0.0075)):  # llar de foc
        box((0.13, 0.05, 0.10), (0, 0.022, 0.05), "MAT_RvBrickPlain", 0.002)
        box((0.066, 0.004, 0.060), (0, -0.004, 0.032), "MAT_FnShadow", 0.0)
        box((0.15, 0.064, 0.009), (0, 0.018, 0.104), WAL, 0.002)
    with group((0.15, 0.02, 0.2615), (0, 0, 0.5)):  # butaca bolcada
        with group((0, 0, 0.024), (1.45, 0, 0)):
            cushion((0.062, 0.056, 0.026), (0, 0, 0.020), "MAT_FnVelvetGreen", 0.2, r=0.008, wrinkle=0.001, n=4)
            cushion((0.062, 0.016, 0.066), (0, 0.026, 0.045), "MAT_FnVelvetGreen", 0.1, r=0.007, wrinkle=0.001, n=4)
    merge({OAK: WAL, "MAT_FnTerracotta": "MAT_RvBrickPlain", "MAT_FnFormicaGreen": "MAT_RvPaintMint", "MAT_FnPorcelain": LINEN, "MAT_FnVelvetGreen": "MAT_RvWoodGreen"})


ASSETS = {
    "RV_ChamberPot": (chamber_pot, "Orinal de porcellana amb la tapa recolzada", "terra", ["casa", "dormitori", "hospital"]),
    "RV_IroningBoard": (ironing_board, "Taula de planxar de fusta amb camisa i planxa elèctrica", "terra", ["casa", "bugaderia", "motel"]),
    "RV_LaundryBasket": (laundry_basket, "Cistell de vímet ple de roba bruta", "terra", ["casa", "bugaderia", "bany", "motel"]),
    "RV_ClothesHorse": (clothes_horse, "Estenedor plegable de fusta amb roba estesa", "terra", ["casa", "bugaderia", "terrat", "campament"]),
    "RV_RockingHorse": (rocking_horse, "Cavallet balancí de fusta pintada", "terra", ["casa", "infantil", "golfes", "joguina"]),
    "RV_PorcelainDoll": (doll, "Nina de porcellana asseguda, sense un ull", "sobretaula", ["casa", "infantil", "golfes", "joguina"]),
    "RV_DollHouse": (doll_house, "Casa de nines oberta amb mobles petits", "terra", ["casa", "infantil", "golfes", "joguina"]),
}
_ = (folded, garment, shoe, cushion, turn)
