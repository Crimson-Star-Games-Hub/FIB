"""Bicicletes, tricicle, patinet i carretons: tubs fins, radis, cadenes i cables de veritat."""
from math import cos, pi, radians, sin, tau

from mathutils import Vector

from furn_lib import ball, bar, bottle, box, carton, cyl, group, knob, pipe, ring, sheet, turn
from res_rodes_lib import (ALU, BLACK, CHROME, IRON, LEATHER, RUBBER, RUST, STEEL, about, bike_wheel, blocks, disc_wheel, drive_chain,
                           fender, grip, headlamp, hoop, hull, lever, oval, plank, plate, rods, seat_down, smooth, spring, sprocket, stack_hull,
                           tail_lamp)

FAMILY = "vehicles_lleugers"
WOOD, OLDWOOD, WICKER = "MAT_FnPine", "MAT_RvWoodGrey", "MAT_RvWicker"
BB, REAR_Y = (-0.10, 0.285), -0.54
HEAD, HEAD_LOW = Vector((0, 0.30, 0.87)), Vector((0, 0.355, 0.71))


def saddle(loc, mat=LEATHER, metal=CHROME, tilt=0.0, k=1.0):
    """Selló de cuir amb nas, reblons, rails i dues molles."""
    with group(loc, (tilt, 0, 0), k):
        hull([(0.150, -0.012, 0.004, 0.004, 0.010), (0.142, -0.006, 0.018, 0.010, 0.020), (0.09, 0.0, 0.026, 0.012, 0.030), (0.01, -0.004, 0.040, 0.012, 0.034),
              (-0.06, 0.0, 0.080, 0.014, 0.034), (-0.11, 0.008, 0.102, 0.016, 0.036), (-0.140, 0.008, 0.085, 0.012, 0.034), (-0.150, 0.004, 0.030, 0.004, 0.020)], mat, 3, 18, 0.85)
        for s in (-1, 1):
            pipe([(s * 0.012, 0.125, -0.028), (s * 0.018, 0.02, -0.052), (s * 0.035, -0.06, -0.055), (s * 0.055, -0.115, -0.075)], 0.0035, metal, 0.03, 6, 3)
            spring((s * 0.055, -0.118, -0.078), (s * 0.055, -0.118, -0.024), 0.014, 4, 0.0026, metal, 8)
            ball(0.005, (s * 0.075, -0.125, 0.020), "MAT_FnBrass", segs=8)
        box((0.058, 0.030, 0.022), (0, -0.03, -0.056), metal, 0.005)


def crank_set(paint, metal=CHROME, r=0.092, turn_=0.6, case=False, x=0.040):
    y, z = BB
    cyl(0.021, 0.074, (0, y, z), paint, (0, pi / 2, 0), 16, 0.002)
    cyl(0.008, 0.150, (0, y, z), metal, (0, pi / 2, 0), 10)
    sprocket(y, z, x, r, 22, metal)
    sprocket(REAR_Y, 0.345, x, 0.036, 9, STEEL, arms=0)
    drive_chain((y, z), r, (REAR_Y, 0.345), 0.036, x, RUST if metal == RUST else IRON)
    for s in (-1, 1):
        a = turn_ + (pi if s < 0 else 0)
        e = (s * 0.066, y + 0.165 * cos(a), z + 0.165 * sin(a))
        bar((s * 0.066, y, z), e, 0.012, 0.018, metal, 0.004)
        cyl(0.0045, 0.105, (e[0] + s * 0.050, e[1], e[2]), metal, (0, pi / 2, 0), 8)
        for q in (-1, 1):
            box((0.082, 0.022, 0.020), (e[0] + s * 0.058, e[1] + q * 0.022, e[2]), RUBBER, 0.004)
        for q in (0.014, 0.102):
            box((0.004, 0.072, 0.024), (e[0] + s * q, e[1], e[2]), metal, 0.001)
    if case:
        pts = []
        for i in range(13):
            a = pi * 0.5 - pi * i / 12
            pts.append((y + 0.108 * cos(a), z + 0.108 * sin(a)))
        for i in range(9):
            a = -pi * 0.5 - pi * i / 8
            pts.append((REAR_Y + 0.052 * cos(a), 0.345 + 0.052 * sin(a)))
        plate(pts, x + 0.013, 0.010, paint, 0.003)


def frame(paint, step=False, R=0.345):
    """Quadre de tubs; `step` és el de barra baixa. Pipa, vaina, tirants i punteres."""
    y, z = BB
    pipe([(0, y, z), (0, -0.262, 0.795)], 0.0150, paint, 0, 12)
    cyl(0.0185, 0.022, (0, -0.258, 0.785), CHROME, (0.31, 0, 0), 14, 0.002)
    d = HEAD_LOW - HEAD
    pipe([HEAD, HEAD_LOW], 0.0190, paint, 0, 14)
    for q in (HEAD, HEAD_LOW):
        cyl(0.023, 0.014, q, CHROME, (0.33, 0, 0), 16, 0.003)
    if step:
        pipe([(0, 0.318, 0.815), (0, 0.13, 0.46), (0, -0.165, 0.485)], 0.0135, paint, 0.22, 12, 7)
        pipe([(0, 0.342, 0.745), (0, 0.17, 0.335), (0, y, z)], 0.0155, paint, 0.22, 12, 7)
    else:
        pipe([(0, 0.314, 0.830), (0, -0.240, 0.735)], 0.0135, paint, 0, 12)
        pipe([(0, 0.340, 0.750), (0, y, z)], 0.0155, paint, 0, 12)
    for s in (-1, 1):
        pipe([(s * 0.012, y, z), (s * 0.034, y - 0.10, z + 0.012), (s * 0.056, REAR_Y, R)], 0.0085, paint, 0.05, 8, 3)
        pipe([(s * 0.012, -0.240, 0.728), (s * 0.036, -0.30, 0.655), (s * 0.056, REAR_Y, R)], 0.0070, paint, 0.05, 8, 3)
        box((0.005, 0.034, 0.030), (s * 0.057, REAR_Y, R), paint, 0.004)
    return d


def mudguard(y, z, R, a0, a1, mat, stays=(120,), metal=CHROME, w=0.056):
    fn = fender(y, z, R + 0.022, a0, a1, w, 0.014, mat, nv=16, nu=4)
    paths = []
    for a in stays:
        v = (a - a0) / (a1 - a0)
        for s in (0, 1):
            paths.append([fn(s, v), ((s * 2 - 1) * 0.062, y, z)])
    rods(paths, 0.0022, metal, 5)


def front(paint, R=0.345, wheel=True, metal=CHROME, bars="city", guard=True, lamp=True, tyre=RUBBER, fy=0.54, extra=None, broken=0, brake=True):
    """Forquilla, manillar, roda del davant i llum: tot el que gira amb la direcció."""
    pipe([HEAD_LOW + Vector((0, 0.010, -0.028)), HEAD + Vector((0, -0.026, 0.076))], 0.0110, metal, 0, 10)
    for s in (-1, 1):
        pipe([(0, 0.360, 0.695), (s * 0.046, 0.366, 0.688), (s * 0.050, fy - 0.075, R + 0.16), (s * 0.054, fy, R)], 0.0105, paint, 0.055, 9, 5, 0.0075)
        box((0.005, 0.026, 0.028), (s * 0.055, fy, R), paint, 0.003)
    if wheel:
        bike_wheel(fy, R, R, tyre=tyre, rim=metal, spoke=RUST if metal == RUST else STEEL, broken=broken)
        if guard:
            mudguard(fy, R, R, 25, 175, paint, (165, 60), metal)
    top = HEAD + Vector((0, -0.026, 0.076))
    pipe([top + Vector((0, 0.004, -0.02)), top + Vector((0, 0.002, 0.012)), (0, 0.345, 0.958)], 0.0115, metal, 0.02, 10, 3)
    if bars == "city":
        pts = [(-0.285, 0.10, 0.975), (-0.265, 0.24, 1.005), (-0.13, 0.345, 0.985), (0, 0.345, 0.958), (0.13, 0.345, 0.985), (0.265, 0.24, 1.005), (0.285, 0.10, 0.975)]
        ends = [((s * 0.2825, 0.115, 0.978), (s * 0.268, 0.225, 1.001)) for s in (-1, 1)]
    else:
        pts = [(-0.29, 0.255, 0.985), (-0.16, 0.315, 0.985), (0, 0.345, 0.958), (0.16, 0.315, 0.985), (0.29, 0.255, 0.985)]
        ends = [((s * 0.29, 0.255, 0.985), (s * 0.19, 0.301, 0.985)) for s in (-1, 1)]
    pipe(pts, 0.0110, metal, 0.09, 10, 5)
    for i, (a, b) in enumerate(ends):
        grip(b, a, 0.0145, RUBBER)
        s = i * 2 - 1
        if brake:
            v = Vector(b)
            pipe([v + Vector((0, 0.012, -0.004)), v + Vector((s * 0.004, 0.005, -0.030)), Vector(a) + Vector((0, 0.012, -0.040))], 0.0042, metal, 0.02, 7, 3)
            box((0.018, 0.022, 0.020), v + Vector((0, 0.012, -0.002)), metal, 0.004)
            rods([smooth([v + Vector((0, 0.014, -0.006)), v + Vector((-s * 0.06, 0.13, 0.03)), (s * 0.05, 0.43, 0.88), (s * 0.02, 0.36, 0.70)] if s > 0 else
                         [v + Vector((0, 0.014, -0.006)), v + Vector((-s * 0.06, 0.14, 0.02)), (-0.05, 0.42, 0.90), (-0.022, 0.30, 0.76), (-0.018, 0.12, 0.60)], 5)], 0.0026, BLACK, 5)
    if wheel and brake:
        pipe([(-0.036, fy - 0.10, R + 0.300), (-0.030, fy - 0.12, R + 0.385), (0.030, fy - 0.12, R + 0.385), (0.036, fy - 0.10, R + 0.300)], 0.0042, metal, 0.02, 7, 3)
    if lamp:
        bar((0, 0.372, 0.80), (0, 0.42, 0.80), 0.022, 0.005, metal, 0.001)
        headlamp((0, 0.475, 0.815), 0.046, 0.075, metal, metal)
        cyl(0.017, 0.062, (0.058, fy - 0.07, R + 0.235), metal, (0.2, 0, 0), 12, 0.006)
        cyl(0.010, 0.018, (0.052, fy - 0.075, R + 0.276), IRON, (0.2, 0, 0), 10, 0.002)
        rods([smooth([(0.058, fy - 0.06, R + 0.20), (0.07, fy + 0.0, R + 0.26), (0.03, 0.44, 0.74), (0.0, 0.43, 0.80)], 4)], 0.0018, BLACK, 4)
    if extra:
        extra()


def rack(metal=CHROME, clip=True, R=0.345):
    """Portapaquets del darrere amb ballesta."""
    z = 2 * R + 0.065
    pipe([(-0.055, -0.30, z), (-0.062, -0.70, z), (0.062, -0.70, z), (0.055, -0.30, z)], 0.0050, metal, 0.05, 8, 4)
    rods([[(-0.060, y, z), (0.060, y, z)] for y in (-0.33, -0.42, -0.51, -0.60)] + [[(0, -0.31, z), (0, -0.70, z)]], 0.0032, metal, 6)
    rods([[(s * 0.060, y, z), (s * 0.060, REAR_Y, 0.345)] for s in (-1, 1) for y in (-0.44, -0.64)] + [[(s * 0.05, -0.31, z), (s * 0.014, -0.25, 0.755)] for s in (-1, 1)], 0.0034, metal, 6)
    if clip:
        pipe([(-0.040, -0.67, z + 0.012), (-0.036, -0.40, z + 0.022), (0.036, -0.40, z + 0.022), (0.040, -0.67, z + 0.012)], 0.0036, metal, 0.03, 6, 3)
        spring((-0.045, -0.67, z + 0.012), (0.045, -0.67, z + 0.012), 0.008, 7, 0.0016, IRON, 7)


def steer(ang):
    return about(HEAD, HEAD - HEAD_LOW, ang)


def on_stand(a=0.11, tw=0.036):
    """Inclinada sobre la pota de cabra (cap a l'esquerra, -X)."""
    return about((0, 0, tw / 2), (0, 1, 0), -a)


def side_stand(a=0.11, metal=CHROME, y=-0.13, z=0.27, out=0.17):
    foot = out * a + 0.004
    pipe([(-0.022, y, z), (-0.05, y - 0.02, z - 0.03), (-out, y - 0.05, foot + 0.006), (-out - 0.012, y - 0.10, foot + 0.004)], 0.0065, metal, 0.03, 8, 3)


def city_bike():
    paint = "MAT_RvPaintMint"
    with on_stand():
        frame(paint, True)
        crank_set(paint, case=True)
        bike_wheel(REAR_Y, 0.345, 0.345)
        mudguard(REAR_Y, 0.345, 0.345, 40, 205, paint, (150, 195))
        # Xarxa guarda-faldilles
        rods([[(s * 0.036, REAR_Y + 0.36 * cos(radians(a)), 0.345 + 0.36 * sin(radians(a))), (s * 0.052, REAR_Y + 0.02 * cos(radians(a)), 0.36)] for s in (-1, 1) for a in range(48, 132, 7)], 0.0010, "MAT_FnRush", 3)
        pipe([(0, -0.255, 0.78), (0, -0.288, 0.890)], 0.0115, CHROME, 0, 10)
        saddle((0, -0.262, 0.945))
        rack()
        side_stand()
        tail_lamp((0, -0.925, 0.50), 0.020)
        bar((0, -0.89, 0.505), (0, -0.90, 0.492), 0.02, 0.02, paint)
        with steer(0.35):
            def bell():
                turn([(0, 0), (0.022, 0), (0.024, 0.006), (0.019, 0.017), (0.008, 0.023), (0, 0.024)], CHROME, (0.095, 0.345, 0.992), segs=18, smooth=2)
                box((0.026, 0.010, 0.003), (0.124, 0.335, 0.994), CHROME, 0.001)
            front(paint, extra=bell)
    seat_down()


def wicker(w, d, h, k=0.82, rows=9, n=30):
    """Cistell de vímet trenat: muntants i passades que ondulen."""
    up, across = [], []

    def at(t, z):
        s = k + (1 - k) * z / h
        c, q = cos(t), sin(t)
        return Vector((w / 2 * s * abs(c) ** 0.55 * (1 if c > 0 else -1), d / 2 * s * abs(q) ** 0.55 * (1 if q > 0 else -1), z))
    for i in range(n):
        up.append([at(tau * i / n, z) for z in (0.0, h * 0.5, h)])
    rods(up, 0.0035, WICKER, 5)
    for j in range(rows):
        z = h * (j + 0.5) / rows
        path = []
        for i in range(n * 2):
            q = at(tau * i / (n * 2), z)
            o = Vector((q.x, q.y, 0)).normalized() * (0.0045 * (1 if (i // 2 + j) % 2 else -1) if i % 2 == 0 else 0)
            path.append(q + o)
        across.append(path)
    # Cada passada és una cinta: dues tires juntes tapen el forat.
    rods([[q + Vector((0, 0, dz)) for q in path] for path in across for dz in (-h / rows * 0.24, h / rows * 0.24)], h / rows * 0.27, WICKER, 4, True)
    for z, r in ((h, 0.009), (0.004, 0.007)):
        rods([[at(tau * i / 40, z) for i in range(40)]], r, WICKER, 6, True)
    stack_hull([[at(tau * i / 28, z) * 0.985 for i in range(28)] for z in (0.004, 0.012)], WICKER)


def delivery_bike():
    """Bicicleta de repartidor: roda petita al davant, portacistell fix al quadre i placa."""
    paint = "MAT_FnBlack"
    with on_stand(0.09):
        frame(paint)
        crank_set(paint, turn_=2.2)
        bike_wheel(REAR_Y, 0.345, 0.345, tw=0.042)
        mudguard(REAR_Y, 0.345, 0.345, 40, 205, paint, (150, 195))
        pipe([(0, -0.255, 0.78), (0, -0.288, 0.890)], 0.0115, CHROME, 0, 10)
        saddle((0, -0.262, 0.945))
        side_stand(0.09)
        # Placa del comerç dins del triangle, amb la vora ribetejada
        tri = [(0.245, 0.785), (-0.190, 0.710), (-0.118, 0.420), (-0.080, 0.365)]
        plate(tri, 0, 0.004, "MAT_RvPaintCream", 0.001)
        rods([[(0, a, b) for a, b in tri]], 0.004, paint, 5, True)
        # Portacistell
        z = 0.700
        for s in (-1, 1):
            pipe([(s * 0.012, 0.345, 0.735), (s * 0.20, 0.42, z), (s * 0.20, 0.86, z), (0, 0.86, z)], 0.0085, paint, 0.05, 8, 4)
            pipe([(s * 0.012, 0.325, 0.80), (s * 0.20, 0.44, z + 0.10), (s * 0.20, 0.44, z)], 0.0065, paint, 0.04, 8, 4)
        rods([[(-0.20, y, z), (0.20, y, z)] for y in (0.50, 0.62, 0.74)], 0.0050, paint, 6)
        with group((0, 0.64, z + 0.011)):
            wicker(0.44, 0.42, 0.27)
            for i, (x, y, r) in enumerate(((-0.07, 0.02, 0.25), (0.05, -0.02, -0.3))):
                with group((x, y, 0.075 + 0.04 * i), (0.42 + 0.1 * i, 0.10, r), 0.86):
                    hull([(-0.17, 0.03, 0.012, 0.010, 0.010), (-0.14, 0.03, 0.028, 0.026, 0.022), (0.0, 0.035, 0.036, 0.034, 0.026), (0.14, 0.03, 0.028, 0.026, 0.022), (0.17, 0.03, 0.012, 0.010, 0.010)], "MAT_RvBread", 3, 12)
            box((0.13, 0.09, 0.15), (0.12, 0.10, 0.10), "MAT_FnPaperOld", 0.012, (0.1, 0.05, 0.3))
            bottle(-0.13, -0.12, 0.015, 0.036, 0.29)
        with steer(0.0):
            front(paint, 0.245, bars="flat", lamp=False, fy=0.505)
    seat_down()


def wreck_bike():
    """Quadre rovellat sense roda del davant: descansa sobre la forquilla i s'inclina cap a +X."""
    with about((0, 0, 0), (0, 1, 0), 0.20):
        with about((0, REAR_Y, 0.345), (1, 0, 0), -0.315):
            frame(RUST)
            crank_set(RUST, RUST, turn_=1.2)
            bike_wheel(REAR_Y, 0.345, 0.345, rim=RUST, spoke=RUST, broken=5)
            mudguard(REAR_Y, 0.345, 0.345, 75, 190, "MAT_RvRustLight", (150,), RUST)
            pipe([(0, -0.255, 0.78), (0, -0.282, 0.870)], 0.0115, RUST, 0, 10)
            saddle((0, -0.258, 0.925), "MAT_RvLeatherBlack", RUST, 0.22)
            rack(RUST, False)
            with steer(-0.75):
                front(RUST, 0.345, False, RUST, lamp=False)
                rods([[(-0.075, 0.54, 0.345), (0.075, 0.54, 0.345)]], 0.0045, RUST, 6)
    seat_down()


def cargo_trike():
    """Tricicle de càrrega: calaix de fusta entre les dues rodes del davant."""
    paint = "MAT_RvPaintForest"
    frame(paint)
    crank_set(paint, turn_=2.6)
    bike_wheel(REAR_Y, 0.345, 0.345, tw=0.044)
    mudguard(REAR_Y, 0.345, 0.345, 40, 205, paint, (150, 195))
    pipe([(0, -0.255, 0.78), (0, -0.288, 0.890)], 0.0115, CHROME, 0, 10)
    saddle((0, -0.262, 0.945))
    fy, R, hw = 0.72, 0.30, 0.44
    # Eix, ballestes i bastidor
    pipe([(-hw - 0.05, fy, R), (hw + 0.05, fy, R)], 0.013, IRON, 0, 10)
    pipe([(0, 0.355, 0.70), (0, 0.42, 0.50), (0, 0.44, 0.44)], 0.017, paint, 0.05, 10, 4)
    for s in (-1, 1):
        bike_wheel(fy, R, R, s * hw, tw=0.044, n=28, hub=0.036)
        fender(fy, R, R + 0.025, 15, 170, 0.075, 0.018, paint, s * hw, 14, 4)
        rods([[(s * hw + q, fy + 0.30 * cos(radians(a)), R + 0.30 * sin(radians(a))), (s * hw + q, fy, R)] for q in (-0.040, 0.040) for a in (28, 158)], 0.0028, CHROME, 5)
        pipe([(s * 0.30, 0.42, 0.440), (s * 0.30, 1.13, 0.440)], 0.012, paint, 0, 8)
        for i in range(3):
            l = 0.27 - i * 0.075
            sheet(lambda u, v, l=l, i=i, s=s: Vector((s * 0.30 + (v - 0.5) * 0.034, fy + (2 * u - 1) * l, 0.336 + 0.0062 * -i + 0.070 * (2 * u - 1) ** 2 * (l / 0.27) ** 2)), 10, 1, 0.005, IRON, 40)
        for e in (-1, 1):
            cyl(0.008, 0.055, (s * 0.30, fy + e * 0.265, 0.412), IRON, (0, pi / 2, 0), 8)
            box((0.012, 0.02, 0.05), (s * 0.30, fy + e * 0.265, 0.424), IRON, 0.002)
    for y in (0.44, 1.11):
        pipe([(-0.30, y, 0.440), (0.30, y, 0.440)], 0.012, paint, 0, 8)
    # Calaix de llistons, amb cantoneres de ferro i un costat més gastat
    z0, h = 0.456, 0.40
    for i in range(6):
        plank((-0.310 + i * 0.124, 0.435, z0 + 0.009), (-0.310 + i * 0.124, 1.115, z0 + 0.009), 0.120, 0.018, (0, 0, 1), i, WOOD, 0.004)
    for j in range(3):
        z = z0 + 0.088 + j * 0.128
        for s in (-1, 1):
            plank((s * 0.375, 0.42, z), (s * 0.375, 1.13, z), 0.122, 0.018, (1, 0, 0), 10 + j + 3 * s, WOOD, 0.004)
        for k, y in enumerate((0.412, 1.138)):
            if k and j == 2:
                continue
            plank((-0.384, y, z), (0.384, y, z), 0.122, 0.018, (0, 1, 0), 20 + j * 2 + k, WOOD, 0.004)
    for sx in (-1, 1):
        for y, e in ((0.412, -1), (1.138, 1)):
            box((0.034, 0.003, h - 0.004), (sx * 0.372, y + e * 0.0125, z0 + h / 2), IRON, 0.0)
            box((0.003, 0.034, h - 0.004), (sx * 0.3865, y - e * 0.012, z0 + h / 2), IRON, 0.0)
    # Manillar en U clavat al calaix
    for s in (-1, 1):
        pipe([(s * 0.27, 0.396, 0.62), (s * 0.27, 0.35, 0.92), (s * 0.27, 0.17, 1.00)], 0.0115, CHROME, 0.09, 10, 5)
        grip((s * 0.27, 0.27, 0.957), (s * 0.27, 0.165, 1.003), 0.0145, RUBBER)
        box((0.035, 0.012, 0.05), (s * 0.27, 0.396, 0.64), IRON, 0.003)
    pipe([(-0.27, 0.355, 0.86), (0.27, 0.355, 0.86)], 0.0095, CHROME, 0, 8)
    # Càrrega: una caixa, un sac i una manta
    carton((0.30, 0.26, 0.24), (-0.18, 0.96, z0 + 0.020), 0.15, seed=4)
    with group((0.16, 0.76, z0 + 0.02), (0.10, 0, 0.3)):
        hull([(-0.24, 0.07, 0.05, 0.03, 0.05, 0.8), (-0.20, 0.10, 0.12, 0.08, 0.10, 0.7), (0.0, 0.11, 0.15, 0.11, 0.11, 0.7), (0.17, 0.10, 0.12, 0.08, 0.10, 0.7), (0.21, 0.09, 0.03, 0.03, 0.03, 0.9), (0.27, 0.10, 0.06, 0.02, 0.02, 0.9)], "MAT_RvBurlap", 3, 18)
        ring(0.033, 0.006, (0, 0.212, 0.09), "MAT_RvRope", (pi / 2, 0, 0), 14, 5)
    seat_down()


def kick_scooter():
    """Patinet de nen: plataforma de fusta, forquilla de xapa i rodes de goma massissa."""
    red = "MAT_FnPaintRed"
    with on_stand(0.16, 0.03):
        sheet(lambda u, v: Vector(((u - 0.5) * 0.115 * (1 - 0.35 * max(0, v - 0.8) / 0.2), -0.30 + 0.50 * v, 0.092 + 0.05 * max(0, v - 0.75) ** 2 * 16 * 0.25)), 4, 14, 0.016, "MAT_FnOak", 40)
        rods([[(x, -0.26 + 0.09 * i, 0.1012), (-x, -0.26 + 0.09 * i, 0.1012)] for i in range(5) for x in (0.042,)], 0.0022, RUBBER, 4)
        pipe([(0, -0.34, 0.080), (0, 0.16, 0.080), (0, 0.27, 0.23), (0, 0.262, 0.30)], 0.0135, red, 0.10, 10, 5)
        for s in (-1, 1):
            pipe([(s * 0.010, -0.28, 0.080), (s * 0.028, -0.33, 0.082), (s * 0.028, -0.41, 0.075)], 0.0075, red, 0.03, 8, 3)
        with about((0, 0.27, 0.20), (0, -0.13, 1), 0.30):
            pipe([(0, 0.287, 0.19), (0, 0.225, 0.80)], 0.0115, red, 0, 10)
            cyl(0.019, 0.10, (0, 0.271, 0.265), red, (0.10, 0, 0), 14, 0.003)
            plate([(0.262, 0.205), (0.310, 0.205), (0.352, 0.085), (0.352, 0.065), (0.326, 0.065)], 0.026, 0.004, red)
            plate([(0.262, 0.205), (0.310, 0.205), (0.352, 0.085), (0.352, 0.065), (0.326, 0.065)], -0.026, 0.004, red)
            box((0.056, 0.050, 0.006), (0, 0.287, 0.207), red, 0.002)
            fender(0.34, 0.075, 0.092, 30, 170, 0.048, 0.010, red, nv=10, nu=4)
            pipe([(-0.17, 0.185, 0.815), (-0.07, 0.222, 0.80), (0.07, 0.222, 0.80), (0.17, 0.185, 0.815)], 0.0100, CHROME, 0.05, 10, 4)
            for s in (-1, 1):
                grip((s * 0.095, 0.213, 0.803), (s * 0.175, 0.183, 0.8155), 0.0130, red)
                rods([[(s * 0.172, 0.184, 0.815), (s * (0.185 + 0.012 * i), 0.165 - 0.012 * i, 0.77 - 0.02 * i), (s * (0.18 + 0.02 * i), 0.16, 0.70 + 0.01 * i)] for i in range(4)], 0.0016, "MAT_RvPlasticYellow" if s > 0 else "MAT_RvPlasticWhite", 4)
            _solid_wheel(0.34, 0.075)
        _solid_wheel(-0.405, 0.075)
        fender(-0.405, 0.075, 0.092, 20, 150, 0.048, 0.010, red, nv=10, nu=4)
        rods([[(s * 0.028, -0.405, 0.075), (s * 0.023, -0.405 - 0.045, 0.158)] for s in (-1, 1)], 0.0028, red, 5)
        pipe([(-0.012, -0.05, 0.078), (-0.10, -0.06, 0.022)], 0.0055, CHROME, 0, 8)
    seat_down()


def _solid_wheel(y, z, r=0.075, x=0.0):
    with group((x, y, z), (0, pi / 2, 0)):
        hoop([(r * 0.74, 0.013), (r * 0.90, 0.015), (r, 0.007), (r, -0.007), (r * 0.90, -0.015), (r * 0.74, -0.013)], RUBBER, 26)
        turn([(0, -0.016), (r * 0.25, -0.016), (r * 0.28, -0.007), (r * 0.62, -0.005), (r * 0.76, -0.011), (r * 0.76, 0.011), (r * 0.62, 0.005), (r * 0.28, 0.007), (r * 0.25, 0.016), (0, 0.016)], "MAT_RvPaintCream", segs=22)
        cyl(0.005, 0.066, (0, 0, 0), IRON, segs=8)
        for s in (-1, 1):
            cyl(0.009, 0.007, (0, 0, s * 0.031), IRON, segs=6)


from res_dues_rodes_lib import (donkey_cart, handcart, improvised_wheelchair, shopping_cart, shopping_tipped, wheelbarrow)  # noqa: E402

BIKE = ["carrer", "poble", "casa", "bicicleta"]
ASSETS = {
    "RV_BicycleCity": (city_bike, "Bicicleta de passeig de barra baixa, amb portapaquets i llum", "terra", BIKE + ["platja"]),
    "RV_BicycleDelivery": (delivery_bike, "Bicicleta de repartidor amb cistell de vímet i pa", "terra", BIKE + ["mercat", "forn"]),
    "RV_BicycleWreck": (wreck_bike, "Bicicleta rovellada sense roda del davant, per recolzar en una paret a la banda +X", "terra", BIKE + ["ruïna", "desballestament"]),
    "RV_TricycleCargo": (cargo_trike, "Tricicle de càrrega amb calaix de fusta i paquets", "terra", ["carrer", "mercat", "poble", "càrrega"]),
    "RV_KickScooter": (kick_scooter, "Patinet de nen de fusta i xapa vermella", "terra", ["casa", "carrer", "nens", "joguina"]),
    "RV_HandcartWood": (handcart, "Carretó de mà de fusta amb rodes de raigs i sacs", "terra", ["mercat", "camp", "poble", "càrrega"]),
    "RV_ShoppingCart": (shopping_cart, "Carretó de supermercat de reixa", "terra", ["mercat", "carrer", "aparcament"]),
    "RV_ShoppingCartTipped": (shopping_tipped, "Carretó de supermercat bolcat amb la càrrega escampada", "terra", ["mercat", "carrer", "ruïna"]),
    "RV_Wheelbarrow": (wheelbarrow, "Carretó de paleta amb terra i pala", "terra", ["obra", "camp", "jardí"]),
    "RV_WheelchairImprovised": (improvised_wheelchair, "Cadira de rodes feta amb una cadira de fusta i rodes de bicicleta", "terra", ["hospital", "casa", "campament"]),
    "RV_DonkeyCart": (donkey_cart, "Carro per a un ruc, amb rodes de cotxe i baranes de fusta", "terra", ["camp", "mercat", "poble", "càrrega"]),
}
