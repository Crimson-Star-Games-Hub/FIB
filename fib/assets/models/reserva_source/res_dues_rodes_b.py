"""Motos: clàssica de carretera, sidecar i tot terreny del desert."""
from math import cos, pi, radians, sin, tau

from mathutils import Vector

from furn_lib import ball, bar, box, cushion, cyl, group, merge, pipe, ring, sheet, turn
from res_rodes_lib import (ALU, BLACK, CHROME, IRON, LEATHER, RUBBER, RUST, STEEL, about, bike_wheel, blocks, disc_wheel, drive_chain,
                           fender, grip, headlamp, hoop, hull, lever, lighten, moto_wheel, plate, rods, seat_down, smooth, spring, sprocket,
                           tail_lamp)

FAMILY = "vehicles_lleugers"
CAST, RAG, ROPE = "MAT_RvCastIron", "MAT_RvCanvasOlive", "MAT_RvRope"


def side(x, y, z, prof, mat, s=1, segs=26, smooth_=0):
    """Tapa tornejada que surt cap a un costat (s = 1 dreta, -1 esquerra)."""
    turn(prof, mat, (x, y, z), (0, s * pi / 2, 0), segs, 45, smooth_)


def finned(loc, rot, r, h, n, mat, waist=0.72, core=None, segs=24):
    """Cilindre amb aletes de refrigeració i collar de base."""
    prof = [(0, 0), (r * waist, 0)]
    p = h / n
    for i in range(n):
        z = p * i
        k = r * (0.94 + 0.06 * min(1, i / 2))
        prof += [(r * waist, z + p * 0.12), (k, z + p * 0.34), (k, z + p * 0.60), (r * waist, z + p * 0.82)]
    turn(prof + [(r * waist, h), (0, h)], mat, loc, rot, segs, 30)


def engine(y=0.02, z=0.36, tone=ALU, exhaust=CHROME, high=False):
    """Monocilíndric de quatre temps: càrter, tapes, cilindre aletat, culata, carburador i escapament."""
    hull([(y - 0.235, z + 0.015, 0.060, 0.055, 0.055, 0.6), (y - 0.20, z + 0.015, 0.088, 0.088, 0.085, 0.6), (y - 0.08, z + 0.005, 0.092, 0.100, 0.098, 0.6),
          (y + 0.06, z, 0.090, 0.112, 0.108, 0.7), (y + 0.155, z, 0.080, 0.090, 0.085, 0.8), (y + 0.180, z, 0.050, 0.045, 0.045, 0.9)], tone, 2, 24)
    side(0.080, y + 0.06, z, [(0, 0), (0.112, 0), (0.112, 0.022), (0.104, 0.034), (0.070, 0.042), (0.040, 0.044), (0.036, 0.050), (0, 0.052)], tone)
    side(0.082, y - 0.115, z + 0.010, [(0, 0), (0.090, 0), (0.090, 0.020), (0.078, 0.032), (0.030, 0.036), (0, 0.036)], tone, segs=24)
    side(-0.080, y + 0.03, z, [(0, 0), (0.118, 0), (0.118, 0.026), (0.108, 0.040), (0.050, 0.048), (0, 0.048)], tone, -1)
    side(-0.082, y - 0.125, z + 0.012, [(0, 0), (0.082, 0), (0.082, 0.018), (0.070, 0.030), (0, 0.034)], tone, -1, 24)
    for s in (-1, 1):
        for i in range(7):
            a = tau * i / 7 + 0.2
            cyl(0.0058, 0.010, (s * (0.106 if s > 0 else 0.110), y + (0.06 if s > 0 else 0.03) + 0.101 * cos(a), z + 0.101 * sin(a)), IRON, (0, pi / 2, 0), 6)
    lean = -0.16
    with group((0, y + 0.075, z + 0.090), (lean, 0, 0)):
        cyl(0.066, 0.040, (0, 0, 0.010), tone, segs=22, bevel=0.004)
        finned((0, 0, 0.028), (0, 0, 0), 0.092, 0.135, 7, CAST)
        finned((0, 0, 0.163), (0, 0, 0), 0.098, 0.070, 4, tone)
        hull([(-0.062, 0.245, 0.030, 0.018, 0.025, 0.6), (-0.045, 0.248, 0.058, 0.026, 0.028, 0.6), (0.045, 0.248, 0.058, 0.026, 0.028, 0.6), (0.062, 0.245, 0.030, 0.018, 0.025, 0.6)], tone, 2, 18)
        for s in (-1, 1):
            cyl(0.020, 0.016, (s * 0.058, 0.0, 0.250), tone, (0, pi / 2, 0), 6, 0.002)
            for q in (-0.052, 0.052):
                cyl(0.0068, 0.014, (s * 0.052, q, 0.238), IRON, segs=6)
        pipe([(0.082, -0.030, 0.010), (0.082, -0.030, 0.235)], 0.0105, CHROME, 0, 10)
        cyl(0.011, 0.045, (-0.085, 0.030, 0.205), "MAT_FnPorcelain", (0, -1.0, 0), 10)
        cyl(0.012, 0.026, (-0.112, 0.030, 0.222), BLACK, (0, -1.0, 0), 10, 0.003)
        # Carburador i filtre cap enrere
        pipe([(0, -0.070, 0.190), (0, -0.115, 0.190)], 0.021, tone, 0, 12)
        cyl(0.025, 0.075, (0, -0.135, 0.200), "MAT_FnZinc", segs=14, bevel=0.003)
        cyl(0.028, 0.034, (0, -0.135, 0.148), "MAT_FnZinc", segs=14, bevel=0.005)
        turn([(0, 0), (0.026, 0), (0.026, 0.02), (0.050, 0.035), (0.050, 0.095), (0.044, 0.104), (0, 0.104)], BLACK, (0, -0.155, 0.190), (pi / 2, 0, 0), 20)
        cyl(0.028, 0.020, (0.0, 0.092, 0.190), exhaust, (pi / 2, 0, 0), 16, 0.003)
    rods([smooth([(-0.125, y + 0.135, z + 0.300), (-0.10, y + 0.03, z + 0.43), (-0.02, y - 0.05, z + 0.46)], 5)], 0.0036, BLACK, 6)
    if high:
        pts = [(0, y + 0.19, z + 0.265), (0.02, y + 0.30, z + 0.235), (0.125, y + 0.24, z + 0.16), (0.155, y + 0.02, z + 0.21), (0.165, y - 0.24, z + 0.27)]
        end = Vector((0.165, y - 0.23, z + 0.268))
        mr = (0.10, 0, 0)
        tube, ln = 0.019, 0.46
    else:
        pts = [(0, y + 0.19, z + 0.265), (0.02, y + 0.33, z + 0.235), (0.10, y + 0.325, z + 0.02), (0.135, y + 0.19, z - 0.135), (0.150, y - 0.24, z - 0.120)]
        end = Vector((0.150, y - 0.23, z - 0.120))
        mr = (0.06, 0, 0)
        tube, ln = 0.020, 0.62
    pipe(pts, tube, exhaust, 0.13, 14, 7)
    with group(end, (pi / 2 - mr[0], 0, 0)):
        turn([(0, -0.01), (0.021, -0.01), (0.022, 0.0), (0.040, 0.06), (0.043, 0.10), (0.043, ln - 0.08), (0.038, ln - 0.03), (0.022, ln), (0.018, ln + 0.05), (0.014, ln + 0.05), (0.014, ln - 0.01), (0, ln - 0.01)], exhaust, segs=20)
        for q in (0.12, ln - 0.10):
            ring(0.0435, 0.0022, (0, 0, q), IRON, a=20, b=5)
        if high:
            for i in range(6):
                box((0.008, 0.013, 0.045), (0.047, 0, 0.13 + i * 0.052), STEEL, 0.002)
            box((0.004, 0.040, 0.31), (0.044, 0, 0.255), STEEL, 0.001)
    # Pedal d'arrencada, canvi i estreps
    pipe([(0.128, y - 0.115, z + 0.03), (0.140, y - 0.16, z + 0.12), (0.140, y - 0.19, z + 0.165), (0.190, y - 0.19, z + 0.165)], 0.0075, CHROME, 0.02, 8, 3)
    pipe([(-0.110, y - 0.12, z - 0.02), (-0.128, y - 0.02, z - 0.055), (-0.128, y + 0.045, z - 0.045), (-0.170, y + 0.045, z - 0.045)], 0.0058, CHROME, 0.02, 7, 3)
    for s in (-1, 1):
        pipe([(s * 0.06, y - 0.13, z - 0.118), (s * 0.255, y - 0.13, z - 0.100)], 0.0085, IRON, 0, 8)
        pipe([(s * 0.165, y - 0.13, z - 0.1085), (s * 0.262, y - 0.13, z - 0.0995)], 0.0165, RUBBER, 0, 10)


HEAD, HEAD_LOW = Vector((0, 0.415, 0.870)), Vector((0, 0.480, 0.725))
RY, FY = -0.68, 0.715


def frame(paint, R, fender_=True, rear_up=0.0, bead=None):
    pipe([HEAD, HEAD_LOW], 0.026, paint, 0, 16)
    for q in (HEAD, HEAD_LOW):
        cyl(0.031, 0.016, q, CHROME, (0.42, 0, 0), 18, 0.003)
    pipe([(0, 0.430, 0.835), (0, 0.10, 0.770), (0, -0.14, 0.755)], 0.0185, paint, 0.2, 12, 4)
    pipe([(0, 0.468, 0.745), (0, 0.335, 0.300)], 0.0185, paint, 0, 12)
    for s in (-1, 1):
        pipe([(0, 0.345, 0.335), (s * 0.075, 0.300, 0.236), (s * 0.085, -0.225, 0.236), (s * 0.085, -0.275, 0.50), (s * 0.085, -0.16, 0.755)], 0.0130, paint, 0.09, 10, 4)
        pipe([(s * 0.02, -0.10, 0.757), (s * 0.095, -0.20, 0.757), (s * 0.110, -0.52, 0.752 + rear_up), (s * 0.100, -0.80, 0.760 + rear_up)], 0.0115, paint, 0.08, 10, 4)
        pipe([(s * 0.086, -0.285, 0.43), (s * 0.112, -0.53, 0.745 + rear_up)], 0.0095, paint, 0, 8)
        # Basculant i amortidor amb molla
        pipe([(s * 0.080, -0.245, 0.380), (s * 0.098, -0.42, 0.365), (s * 0.104, RY - 0.03, R)], 0.0155, paint, 0.05, 10, 3)
        box((0.010, 0.085, 0.040), (s * 0.106, RY - 0.01, R), paint, 0.006)
        a, b = Vector((s * 0.128, RY + 0.045, R + 0.030)), Vector((s * 0.126, -0.515, 0.742 + rear_up))
        pipe([a, a.lerp(b, 0.42)], 0.0165, IRON, 0, 12)
        pipe([a.lerp(b, 0.40), b], 0.0070, CHROME, 0, 8)
        pipe([a.lerp(b, 0.74), b.lerp(a, 0.06)], 0.0270, BLACK, 0, 16)
        spring(a.lerp(b, 0.16), a.lerp(b, 0.76), 0.0225, 7, 0.0036, CHROME, 10)
        for q in (a, b):
            cyl(0.014, 0.040, q, IRON, (0, pi / 2, 0), 12, 0.002)
    cyl(0.011, 0.20, (0, -0.245, 0.380), IRON, (0, pi / 2, 0), 10)
    if fender_:
        fn = fender(RY, R, R + 0.045, 12, 190, 0.150, 0.040, paint, nv=20, nu=8, bead=bead)
        rods([[fn(q, 0.80), ((q * 2 - 1) * 0.110, RY, R)] for q in (0, 1)], 0.0048, CHROME, 6)
        return fn


def tank(paint, stripe=None, k=1.0, knees=True):
    st = [(-0.150, 0.810, 0.040, 0.020, 0.035, 0.8), (-0.125, 0.822, 0.068, 0.038, 0.055, 0.8), (-0.02, 0.845, 0.098, 0.072, 0.080, 0.78), (0.12, 0.862, 0.122, 0.094, 0.098, 0.76),
          (0.25, 0.868, 0.128, 0.094, 0.102, 0.76), (0.345, 0.866, 0.108, 0.076, 0.080, 0.8), (0.385, 0.862, 0.062, 0.044, 0.045, 0.85), (0.394, 0.860, 0.020, 0.015, 0.015, 0.9)]
    st = [(y, z, w * k, u * k, d) + tuple(e) for y, z, w, u, d, *e in st]
    hull(st, paint, 4, 26)
    if stripe:
        # Franja que envolta el dipòsit: el mateix volum, només una llenca i 1,5 mm més gruixut
        import bmesh
        o = hull([(y, z, w + 0.0018, u + 0.0018, d + 0.0018) + tuple(e) for y, z, w, u, d, *e in st], stripe, 4, 26)
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if not (-0.030 < f.calc_center_median().z - 0.855 < 0.012 and abs(f.normal.x) > 0.5 and f.calc_center_median().y < 0.36)], context="FACES")
        bm.to_mesh(o.data)
        bm.free()
    turn([(0, 0), (0.026, 0), (0.029, 0.006), (0.028, 0.016), (0.018, 0.021), (0, 0.022)], CHROME, (0, 0.19, 0.866 + 0.094 * k - 0.004), segs=20)
    if knees:
        for s in (-1, 1):
            with group((s * 0.098 * k, -0.005, 0.832), (0, 0, s * -0.20)):
                hull([(-0.085, 0, 0.010, 0.012, 0.012), (-0.070, 0, 0.012, 0.034, 0.034), (0.03, 0.004, 0.012, 0.045, 0.042), (0.085, 0.004, 0.011, 0.030, 0.026), (0.098, 0.004, 0.006, 0.010, 0.010)], RUBBER, 3, 14)


def fork(paint, R, bars, lamp=True, guard="low", gaiters=False, metal=CHROME, shell=CHROME, knob=False, tw=0.085, mirror=True, grid=False):
    """Forquilla telescòpica, roda, guardafang, far, manillar, manetes i cables."""
    ax = (HEAD - HEAD_LOW).normalized()
    foot = Vector((0, FY, R))
    off = foot - ax * ((foot - HEAD_LOW).dot(ax)) - HEAD_LOW
    base = HEAD_LOW + off
    for s in (-1, 1):
        x = Vector((s * 0.090, 0, 0))
        low, mid, top = foot + x - ax * 0.03, foot + x + ax * 0.24, base + x + ax * 0.215
        pipe([low, mid], 0.0235, ALU if not gaiters else paint, 0, 14, taper=0.0265)
        pipe([mid - ax * 0.01, top], 0.0170, CHROME, 0, 12)
        if gaiters:
            l = (base + x + ax * 0.0 - mid).length
            prof = [(0, 0)] + [(0.030 if i % 2 else 0.023, l * i / 16) for i in range(17)] + [(0, l)]
            turn(prof, RUBBER, mid, ax.to_track_quat("Z", "Y").to_euler(), 16)
        cyl(0.0215, 0.014, top, CHROME, ax.to_track_quat("Z", "Y").to_euler(), 14, 0.003)
        for h in (0.0, 0.165):
            c = base + ax * h
            pipe([HEAD_LOW + ax * h, c + x], 0.0165, paint, 0, 10)
            cyl(0.0255, 0.030, c + x, paint, ax.to_track_quat("Z", "Y").to_euler(), 14, 0.004)
    moto_wheel(FY, R, R, 0, tw, 36, metal, ALU, knob, -1)
    if guard == "low":
        fn = fender(FY, R, R + 0.035, 5, 172, 0.130, 0.036, paint, nv=20, nu=8)
        rods([[fn(q, v), ((q * 2 - 1) * 0.082, FY - 0.02, R + 0.05)] for q in (0, 1) for v in (0.10, 0.88)], 0.0045, CHROME, 6)
        rods([[fn(0, 0.55) + Vector((0, 0, 0.004)), (-0.090, FY - 0.10, R + 0.27)], [fn(1, 0.55) + Vector((0, 0, 0.004)), (0.090, FY - 0.10, R + 0.27)]], 0.006, CHROME, 6)
    elif guard == "high":
        sheet(lambda u, v: Vector(((u - 0.5) * 0.150 * (1 - 0.35 * abs(2 * v - 1) ** 3), 0.30 + 0.72 * v - 0.04, 0.700 - 0.060 * (2 * v - 1.1) ** 2 - 0.030 * (2 * u - 1) ** 2)), 8, 18, 0.004, paint, 60)
    yl = base.y + 0.075
    if lamp:
        zl = 0.845
        for s in (-1, 1):
            plate([(base.y - 0.035, zl - 0.03), (base.y - 0.03, zl + 0.028), (yl + 0.015, zl + 0.020), (yl + 0.015, zl - 0.020)], s * 0.0925, 0.005, paint)
        headlamp((0, yl + 0.040, zl), 0.088, 0.125, shell, CHROME, 0.02, grid)
        cyl(0.030, 0.030, (0, yl - 0.03, zl + 0.085), shell, (0.35, 0, 0), 18, 0.004)
        cyl(0.026, 0.004, (0, yl - 0.035, zl + 0.1015), "MAT_FnPaper", (0.35, 0, 0), 18)
        ring(0.028, 0.003, (0, yl - 0.035, zl + 0.102), CHROME, (0.35, 0, 0), 20, 6)
    # Manillar
    w, rise, back = bars
    yb, zb = HEAD.y + 0.010, HEAD.z + 0.055
    for s in (-1, 1):
        bar((s * 0.030, yb, zb - 0.045), (s * 0.030, yb, zb + 0.006), 0.022, 0.026, ALU, 0.004)
    pts = [(-w, yb - back, zb + rise - 0.008), (-w * 0.52, yb - 0.01, zb + rise), (-0.075, yb, zb), (0.075, yb, zb), (w * 0.52, yb - 0.01, zb + rise), (w, yb - back, zb + rise - 0.008)]
    pipe(pts, 0.0110, CHROME, 0.08, 10, 5)
    for s in (-1, 1):
        o, i = Vector(pts[5 if s > 0 else 0]), Vector(pts[4 if s > 0 else 1])
        d = (o - i).normalized()
        grip(o - d * 0.125, o, 0.0165, RUBBER)
        c = o - d * 0.150
        lever(c + Vector((0, 0.012, 0)), o - d * 0.015 + Vector((0, 0.030, -0.008)), CHROME, 0.030)
        rods([smooth([c + Vector((0, 0.02, 0)), c + Vector((-s * 0.10, 0.09, 0.02)), (s * 0.075, yl - 0.02, 0.80), (s * 0.06, 0.44, 0.66)] + ([(s * 0.03, 0.27, 0.52), (s * 0.07, 0.10, 0.45)] if s < 0 else [(0.075, FY - 0.17, R + 0.20), (-0.02 + 0.09, FY - 0.09, R + 0.06)]), 6)], 0.0034, BLACK, 5)
        if mirror and s < 0:
            pipe([c - d * 0.03, c - d * 0.03 + Vector((-0.03, 0.015, 0.09)), c - d * 0.03 + Vector((-0.09, -0.005, 0.15))], 0.0042, CHROME, 0.04, 7, 3)
            with group(c - d * 0.03 + Vector((-0.10, -0.010, 0.158)), (pi / 2, 0, 0.12)):
                turn([(0, -0.018), (0.030, -0.014), (0.047, 0.0), (0.047, 0.006), (0, 0.006)], CHROME, segs=22, angle=60)
                cyl(0.0425, 0.003, (0, 0, 0.0075), "MAT_FnSteel", segs=22)


def drive(R, x=-0.088, mat=IRON):
    sprocket(RY, R, x, 0.082, 26, STEEL, 0.005, 6)
    drive_chain((RY, R), 0.082, (-0.105, 0.372), 0.036, x, mat, 0.026, 0.006, 0.010)
    pts = [(-0.10, 0.440), (RY + 0.02, R + 0.125), (RY - 0.06, R + 0.105), (RY - 0.10, R + 0.07), (RY - 0.02, R + 0.098), (-0.10, 0.412)]
    plate(pts, x - 0.004, 0.026, CHROME, 0.004)


def bench(mat=LEATHER, z=0.795, y0=-0.10, y1=-0.72, w=0.125, hump=0.035, trim=CHROME):
    st = [(y0 + 0.030, z, 0.050, 0.014, 0.020, 0.6), (y0, z, 0.082, 0.032, 0.030, 0.6), (y0 - 0.17, z, w, 0.036, 0.034, 0.55), (y0 - 0.32, z + 0.004, w, 0.040, 0.036, 0.55),
          (y0 - 0.40, z + hump * 0.8, w * 0.98, 0.036, 0.034 + hump * 0.8, 0.55), (y1 + 0.05, z + hump, w * 0.90, 0.034, 0.034 + hump, 0.55), (y1, z + hump * 0.8, w * 0.62, 0.016, 0.028, 0.6)]
    hull(st, mat, 4, 22)
    for k in (0.12, 0.21, 0.30):
        rods([[(-w * 0.86, y0 - k, z + 0.0315), (-w * 0.5, y0 - k, z + 0.0385), (w * 0.5, y0 - k, z + 0.0385), (w * 0.86, y0 - k, z + 0.0315)]], 0.0030, mat, 5)
    rods([[(s * (w + 0.0015) * q, y, zz - 0.014) for q, y, zz in ((0.72, y0 - 0.02, z), (0.99, y0 - 0.17, z), (1.0, y0 - 0.32, z), (0.97, y0 - 0.42, z + 0.004), (0.90, y1 + 0.05, z + 0.006))] for s in (-1, 1)], 0.0042, trim, 6)


def panels(paint, mat=BLACK):
    """Tapes laterals: bateria i filtre."""
    for s in (-1, 1):
        plate([(-0.150, 0.715), (-0.375, 0.705), (-0.345, 0.560), (-0.275, 0.500), (-0.190, 0.530)], s * 0.108, 0.028, paint, 0.008)
        cyl(0.012, 0.010, (s * 0.124, -0.255, 0.63), CHROME, (0, pi / 2, 0), 14, 0.002)
    box((0.165, 0.19, 0.17), (0, -0.255, 0.605), mat, 0.012)


def moto_stand():
    pipe([(-0.085, -0.02, 0.236), (-0.135, -0.05, 0.13), (-0.215, -0.09, 0.034)], 0.0095, CHROME, 0.05, 8, 3)
    box((0.045, 0.055, 0.007), (-0.218, -0.092, 0.030), CHROME, 0.002, (0, 0.13, 0))


def classic(paint="MAT_RvPaintMaroon", stripe="MAT_RvPaintCream"):
    R = 0.320
    fn = frame(paint, R)
    engine()
    tank(paint, stripe)
    bench()
    panels(paint)
    drive(R)
    moto_wheel(RY, R, R, 0, 0.095, 36, CHROME, ALU, False, 1)
    tail_lamp((0, -1.040, 0.545), 0.034)
    bar((0, -1.005, 0.555), (0, -1.032, 0.545), 0.03, 0.035, paint, 0.004)
    box((0.17, 0.004, 0.11), (0, -1.050, 0.440), "MAT_RvPaintWhite", 0.002, (-0.14, 0, 0))
    box((0.03, 0.044, 0.06), (0, -1.022, 0.452), paint, 0.004)
    with about(HEAD, HEAD - HEAD_LOW, 0.30):
        fork(paint, R, (0.355, 0.045, 0.085))


def moto_classic():
    with about((0, 0, 0.04), (0, 1, 0), -0.13):
        classic()
        moto_stand()
    lighten(24000)
    seat_down()


def moto_sidecar():
    paint = "MAT_RvPaintOlive"
    R = 0.320
    frame(paint, R)
    engine(exhaust=RUST)
    tank(paint, None, 1.05)
    # Dos sellons de molles en lloc de la banqueta
    for y, z, k in ((-0.26, 0.905, 1.55), (-0.66, 0.930, 1.35)):
        with group((0, y, z), (0, 0, 0), k):
            hull([(0.125, -0.012, 0.010, 0.006, 0.010), (0.105, -0.004, 0.034, 0.012, 0.022), (0.03, -0.004, 0.066, 0.012, 0.026), (-0.05, 0.0, 0.098, 0.014, 0.028), (-0.10, 0.008, 0.092, 0.014, 0.028), (-0.125, 0.008, 0.050, 0.008, 0.020)], "MAT_RvLeatherBlack", 3, 18, 0.85)
            for s in (-1, 1):
                spring((s * 0.055, -0.080, -0.088), (s * 0.055, -0.080, -0.016), 0.016, 4, 0.0032, IRON, 9)
            pipe([(0, 0.09, -0.020), (0, 0.02, -0.075), (0, -0.09, -0.090)], 0.006, IRON, 0.03, 8, 3)
    plate([(-0.20, 0.752), (-0.80, 0.765), (-0.80, 0.800), (-0.62, 0.812), (-0.36, 0.785), (-0.20, 0.772)], 0, 0.10, paint, 0.006)
    panels(paint)
    drive(R)
    moto_wheel(RY, R, R, 0, 0.105, 36, IRON, ALU, False, 1)
    tail_lamp((0, -1.040, 0.545), 0.034)
    bar((0, -1.005, 0.555), (0, -1.032, 0.545), 0.03, 0.035, paint, 0.004)
    with about(HEAD, HEAD - HEAD_LOW, -0.16):
        fork(paint, R, (0.375, 0.05, 0.10), gaiters=True, shell=paint, tw=0.095, metal=IRON)
    # Barca del sidecar a la dreta: bastidor, casc, roda, parabrisa i equipatge
    X, wy = 0.665, -0.52
    pipe([(0.10, 0.27, 0.275), (0.42, 0.45, 0.285), (0.96, 0.40, 0.285), (0.985, 0.10, 0.285), (0.985, -0.80, 0.285), (0.42, -0.86, 0.285), (0.10, -0.24, 0.285)], 0.0190, IRON, 0.14, 12, 5)
    pipe([(0.42, 0.42, 0.285), (0.42, -0.84, 0.285)], 0.0155, IRON, 0, 10)
    for p in ([(0.03, 0.39, 0.52), (0.40, 0.33, 0.30)], [(0.09, -0.27, 0.62), (0.40, -0.42, 0.30)]):
        pipe(p, 0.0120, IRON, 0, 10)
        for q in p:
            ball(0.022, q, IRON, segs=12)
    shell = [(1.00, 0.545, 0.020, 0.020, 0.020, 0.9), (0.97, 0.54, 0.075, 0.060, 0.055, 0.85), (0.80, 0.53, 0.155, 0.120, 0.120, 0.78), (0.50, 0.545, 0.225, 0.180, 0.185, 0.72), (0.15, 0.56, 0.255, 0.225, 0.215, 0.66),
             (-0.25, 0.565, 0.262, 0.235, 0.220, 0.62), (-0.62, 0.57, 0.250, 0.235, 0.205, 0.62), (-0.90, 0.58, 0.200, 0.200, 0.160, 0.68), (-1.03, 0.585, 0.110, 0.115, 0.085, 0.8), (-1.055, 0.585, 0.03, 0.03, 0.03, 0.9)]
    body = hull(shell, paint, 4, 32, x=X)
    from pilot_car import cut, one_material
    hole = hull([(0.20, 0.86, 0.100, 0.1, 0.26, 0.8), (0.14, 0.86, 0.175, 0.1, 0.40, 0.65), (-0.20, 0.86, 0.205, 0.1, 0.44, 0.6), (-0.50, 0.86, 0.195, 0.1, 0.42, 0.6), (-0.565, 0.86, 0.12, 0.1, 0.30, 0.8)], paint, 3, 28, x=X)
    from furn_lib import P
    P.remove(hole)
    cut(body, [hole])
    one_material(body)
    # Vora encoixinada que segueix la boca
    rim = []
    for i in range(36):
        a = tau * i / 36
        c, s = cos(a), sin(a)
        x, y = 0.196 * abs(c) ** 0.62 * (1 if c > 0 else -1), -0.185 + 0.378 * abs(s) ** 0.75 * (1 if s > 0 else -1)
        # alçada de la barca en aquest punt
        for (y0, z0, w0, u0, _, e0), (y1, z1, w1, u1, _, e1) in zip(shell, shell[1:]):
            if y1 <= y <= y0:
                t = (y0 - y) / (y0 - y1)
                w, u, zc, e = w0 + (w1 - w0) * t, u0 + (u1 - u0) * t, z0 + (z1 - z0) * t, e0 + (e1 - e0) * t
                rim.append((X + x, y, zc + u * max(0.0, 1 - (abs(x) / w) ** (2 / e)) ** (e / 2)))
                break
    rods([rim], 0.0145, "MAT_RvLeatherBlack", 8, True)
    cushion((0.35, 0.36, 0.10), (X, -0.34, 0.515), "MAT_RvLeatherBlack", 0.35, r=0.04, sag=0.02)
    cushion((0.35, 0.36, 0.09), (X, -0.520, 0.685), "MAT_RvLeatherBlack", 0.35, (1.36, 0, 0), r=0.04)
    # Parabrisa corbat amb marc
    def shield(u, v):
        a = (u - 0.5) * 2.0
        return Vector((X + 0.205 * sin(a) / sin(1.0), 0.335 - 0.11 * a * a - 0.075 * v, 0.735 + 0.235 * v - 0.030 * a * a * (1 - v) - 0.02 * a * a * v))
    sheet(shield, 12, 4, 0.004, "MAT_RvGlassPane", 70)
    rods([[shield(i / 12, 1) for i in range(13)], [shield(i / 12, 0) for i in range(13)], [shield(0, j / 4) for j in range(5)], [shield(1, j / 4) for j in range(5)]], 0.0055, CHROME, 6)
    moto_wheel(wy, R, R, X + 0.385, 0.095, 36, IRON, ALU, False, -1)
    fn = fender(wy, R, R + 0.055, -4, 186, 0.160, 0.045, paint, X + 0.385, 20, 8)
    rods([[fn(q, v), (X + 0.385 + (q * 2 - 1) * 0.105, wy, R)] for q in (0, 1) for v in (0.12, 0.86)], 0.0048, IRON, 6)
    pipe([(0.985, wy, 0.285), (1.02, wy, R)], 0.020, IRON, 0, 10)
    headlamp((X + 0.385, wy + 0.23, R + 0.375), 0.032, 0.05, paint, CHROME)
    bar((X + 0.385, wy + 0.20, R + 0.345), (X + 0.385, wy + 0.21, R + 0.372), 0.014, 0.014, paint)
    # Manta enrotllada al darrere, corretges i bidó
    with group((X, -0.86, 0.815)):
        pipe([(-0.21, 0, 0), (-0.05, 0.006, 0.004), (0.10, -0.004, 0), (0.21, 0, 0.002)], 0.066, RAG, 0.1, 16, 4)
        for s in (-1, 1):
            ring(0.0675, 0.0055, (s * 0.115, 0, 0.002), LEATHER, (0, pi / 2, 0), 18, 6)
            ring(0.034, 0.010, (s * 0.206, 0, 0.001), RAG, (0, pi / 2, 0), 16, 6)
    merge({"MAT_FnZinc": ALU, "MAT_FnPaper": "MAT_FnPorcelain", LEATHER: "MAT_RvLeatherBlack"})
    lighten(28500)
    seat_down()


def jerry(loc, rot, mat):
    """Bidó de xapa amb tres nanses i la X embotida."""
    with group(loc, rot):
        hull([(-0.082, 0.21, 0.150, 0.190, 0.190, 0.30), (-0.070, 0.21, 0.168, 0.208, 0.208, 0.28), (0.070, 0.21, 0.168, 0.208, 0.208, 0.28), (0.082, 0.21, 0.150, 0.190, 0.190, 0.30)], mat, 1, 28)
        for s in (-1, 1):
            for q in (-1, 1):
                bar((-0.10, s * 0.0815, 0.21 - q * 0.13), (0.10, s * 0.0815, 0.21 + q * 0.13), 0.020, 0.006, mat, 0.002)
        for q in (-0.05, 0.0, 0.05):
            pipe([(-0.10, q, 0.41), (-0.085, q, 0.448), (0.050, q, 0.448), (0.065, q, 0.41)], 0.0070, mat, 0.02, 7, 3)
        cyl(0.026, 0.045, (0.115, 0, 0.425), mat, (0, 0.35, 0), 14, 0.004)
        cyl(0.030, 0.014, (0.123, 0, 0.449), IRON, (0, 0.35, 0), 14, 0.003)


def moto_waste():
    """Tot terreny de supervivent: tacs, guardafangs alts, bidons, alforges i manta."""
    paint, R = "MAT_RvPaintSand", 0.335
    with about((0, 0, 0.045), (0, 1, 0), -0.12):
        frame(IRON, R, False, 0.025)
        engine(tone=CAST, exhaust=RUST, high=True)
        tank(paint, None, 0.90)
        hull([(-0.06, 0.800, 0.050, 0.020, 0.02, 0.6), (-0.10, 0.80, 0.085, 0.038, 0.03, 0.6), (-0.30, 0.800, 0.112, 0.040, 0.03, 0.55), (-0.52, 0.825, 0.105, 0.042, 0.045, 0.55), (-0.57, 0.830, 0.070, 0.022, 0.03, 0.6)], "MAT_FnVinylTan", 4, 22)
        for y in (-0.16, -0.31):
            sheet(lambda u, v, y=y: Vector((0.118 * sin((u - 0.5) * 2.6) / sin(1.3), y - 0.045 + 0.09 * v + 0.01 * sin(u * 7), 0.7965 + 0.0485 * max(0.0, 1 - abs((u - 0.5) * 2) ** 3.4) - 0.012)), 14, 3, 0.004, "MAT_FnTape")
        panels(paint, IRON)
        drive(R, mat=RUST)
        moto_wheel(RY, R, R, 0, 0.110, 32, IRON, CAST, True, 1)
        # Guardafang curt cap amunt i portaequipatges soldat
        sheet(lambda u, v: Vector(((u - 0.5) * 0.17 * (1 - 0.2 * v), -0.50 - 0.50 * v, 0.752 + 0.035 * v + 0.05 * v * v - 0.03 * (2 * u - 1) ** 2)), 8, 12, 0.004, paint, 60)
        zr = 0.875
        pipe([(-0.17, -0.55, zr), (-0.17, -1.00, zr), (0.17, -1.00, zr), (0.17, -0.55, zr)], 0.0095, RUST, 0.05, 9, 4)
        rods([[(-0.17, y, zr), (0.17, y, zr)] for y in (-0.58, -0.72, -0.86)], 0.0065, RUST, 7)
        for s in (-1, 1):
            pipe([(s * 0.17, -0.60, zr), (s * 0.115, -0.54, 0.775)], 0.0085, RUST, 0, 8)
            pipe([(s * 0.17, -0.93, zr), (s * 0.20, -0.86, 0.52), (s * 0.12, RY - 0.03, R + 0.03)], 0.0085, RUST, 0.1, 8, 4)
        jerry((0.02, -0.815, zr + 0.008), (0, 0, 0), "MAT_FnRed")
        pipe([(-0.174, -0.83, zr - 0.004), (-0.158, -0.81, zr + 0.38), (-0.10, -0.80, zr + 0.418), (0.05, -0.80, zr + 0.418), (0.19, -0.81, zr + 0.36), (0.20, -0.83, zr - 0.004)], 0.0060, ROPE, 0.05, 6, 3)
        # Alforja de lona a l'esquerra, amb solapa i sivella
        with group((-0.215, -0.72, 0.665), (0, 0.10, 0)):
            cushion((0.115, 0.33, 0.29), (0, 0, 0), RAG, 0.08, r=0.045, wrinkle=0.012, seed=5)
            sheet(lambda u, v: Vector((0.060 - 0.128 * min(1, v / 0.45) - 0.006 * sin(pi * u), (u - 0.5) * 0.335, 0.154 - 0.018 * (2 * u - 1) ** 2 - max(0, v - 0.40) * 0.27)), 10, 10, 0.006, RAG)
            for q in (-0.09, 0.09):
                box((0.005, 0.024, 0.22), (-0.073, q, 0.0), LEATHER, 0.001)
                box((0.007, 0.034, 0.026), (-0.0765, q, -0.030), "MAT_FnBrass", 0.002)
        for q in (-0.63, -0.81):
            pipe([(-0.150, q, 0.785), (-0.172, q, 0.900), (-0.186, q, 0.80)], 0.006, LEATHER, 0.02, 6, 3)
        # Manta enrotllada travessada davant del manillar i xapa de protecció del motor
        sheet(lambda u, v: Vector(((u - 0.5) * 0.23, 0.360 - 0.48 * v + 0.10 * max(0, 0.25 - v), 0.205 + 1.9 * max(0, 0.25 - v) ** 1.5)), 6, 12, 0.005, STEEL, 40)
        moto_stand()
        with about(HEAD, HEAD - HEAD_LOW, 0.34):
            fork(paint, R, (0.405, 0.085, 0.055), gaiters=True, guard="high", shell=IRON, metal=IRON, knob=True, tw=0.095, mirror=False, grid=True)
            with group((0, 0.535, 1.005)):
                pipe([(-0.20, 0, 0), (0.0, 0.006, 0.005), (0.20, 0, 0)], 0.056, "MAT_FnBlanket", 0.1, 16, 4)
                for s in (-1, 1):
                    ring(0.0575, 0.005, (s * 0.10, 0.003, 0.0035), LEATHER, (0, pi / 2, 0), 18, 6)
                    ring(0.028, 0.009, (s * 0.196, 0, 0), "MAT_FnBlanket", (0, pi / 2, 0), 16, 6)
                    pipe([(s * 0.10, -0.045, 0.0), (s * 0.10, -0.10, -0.045)], 0.006, LEATHER, 0, 6)
            # Protectors de mà
            for s in (-1, 1):
                sheet(lambda u, v, s=s: Vector((s * (0.28 + 0.15 * u), 0.475 - 0.03 * u - 0.10 * u ** 3, 0.965 + 0.105 * v + 0.012 * u)), 8, 3, 0.004, BLACK, 60)
                pipe([(s * 0.290, 0.408, 1.006), (s * 0.292, 0.473, 1.010)], 0.0065, IRON, 0, 7)
    merge({"MAT_FnZinc": STEEL, ALU: STEEL, "MAT_FnPaper": "MAT_FnPorcelain", "MAT_FnBrass": STEEL, BLACK: RUBBER})
    lighten(27500)
    seat_down()


MOTO = ["carrer", "poble", "garatge", "moto"]
ASSETS = {
    "RV_MotorcycleClassic": (moto_classic, "Moto clàssica de carretera, monocilíndrica", "terra", MOTO + ["benzinera"]),
    "RV_MotorcycleSidecar": (moto_sidecar, "Moto oliva amb sidecar a la dreta", "terra", MOTO + ["militar"]),
    "RV_MotorcycleWasteland": (moto_waste, "Moto tot terreny de supervivent, amb bidó, alforja i manta", "terra", MOTO + ["campament", "vàndals"]),
}
