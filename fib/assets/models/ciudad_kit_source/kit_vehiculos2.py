"""Vehicles (II): camioneta, tractor, motocicleta, bicicleta i cotxe cremat. Davant a -Y."""
from veh_parts import *  # noqa: F401,F403


@asset("KC_Pickup", "Camioneta oberta", "vehicle", "rural", True, 10000)
def pickup():
    h = Hull(0.98, 0.16)
    paint = "MAT_CarPaintGreen"
    h.shell([(-2.42, 0.70, 0.48, 0.90, 0.08), (-2.38, 0.80, 0.44, 0.98, 0.10), (-2.25, 0.86, 0.40, 1.04, 0.10), (-1.70, 0.90, 0.38, 1.08, 0.10, 0.05, 0, 0.05), (-0.98, 0.91, 0.38, 1.11, 0.10, 0.05, 0, 0.04),
             (-0.50, 0.91, 0.38, 1.66, 0.10, 0.05, 0, 0.02), (-0.38, 0.91, 0.38, 1.75, 0.12, 0.05, 0, 0.04), (0.42, 0.91, 0.38, 1.76, 0.12, 0.05, 0, 0.04), (0.56, 0.91, 0.38, 1.68, 0.11, 0.05, 0, 0.02),
             (0.66, 0.91, 0.38, 1.10, 0.05, 0.05, 0, 0.0), (2.36, 0.90, 0.42, 1.10, 0.05, 0.05, 0, 0.0), (2.42, 0.86, 0.46, 1.07, 0.05, 0.05, 0, 0.0)], paint)
    h.hollow([(-0.95, 0.60), (-0.95, 1.05), (-0.46, 1.61), (0.42, 1.64), (0.50, 1.08), (0.50, 0.60)], 0.76)
    h.tools.append(L.box((1.62, 1.60, 0.70), (0, 1.53, 1.05), mat_name=INSIDE, bevel=0.0))
    for y in (-1.50, 1.45):
        h.arch(y, 0.39, 0.45, 0.91, 0.30)
    yy = lambda z: -0.98 + 0.48 * (z - 1.11) / 0.55 - 0.004
    h.pane([(-0.76, yy(1.18), 1.195), (0.76, yy(1.18), 1.195), (0.68, yy(1.59), 1.605), (-0.68, yy(1.59), 1.605)], (0, -1, 0.7), "trencat")
    h.pane([(-0.60, 0.618, 1.24), (0.60, 0.618, 1.24), (0.56, 0.575, 1.56), (-0.56, 0.575, 1.56)], (0, 1, 0.1), True)
    for s in (-1, 1):
        h.side(s, 0.91, [(-0.66, 1.13), (0.36, 1.13), (0.36, 1.58), (-0.36, 1.58)], s > 0)
        h.seam(s, 0.91, [(-0.72, 0.52), (-0.72, 1.12), (-0.40, 1.65), (0.42, 1.65), (0.42, 0.52), (-0.72, 0.52)])
        h.tools.append(L.box((0.012, 1.15, 0.06), (s * 0.70, -1.62, 1.085), mat_name=INSIDE, bevel=0.0))
        h.tools.append(L.box((0.05, 0.012, 0.6), (s * 0.87, 2.41, 0.85), mat_name=INSIDE, bevel=0.0))
    h.tools.append(L.box((1.18, 0.10, 0.22), (0, -2.41, 0.74), mat_name=INSIDE, bevel=0.0))
    h.finish(None, [((-0.8, -2.3, 0.9), 0.6, (0.06, 0.12, -0.02)), ((0.9, 1.6, 0.9), 0.6, (-0.02, 0, -0.03))])
    for i in range(9):
        box((0.018, 0.025, 0.20), (-0.52 + i * 0.13, -2.385, 0.74), CHROME, 0.003)
    for s in (-1, 1):
        lamp(s * 0.70, -2.405, 0.76, 0.085, None if s < 0 else "MAT_CarLens")
        box((0.12, 0.05, 0.05), (s * 0.68, -2.395, 0.60), "MAT_CarAmber", 0.01)
        box((0.09, 0.05, 0.20), (s * 0.79, 2.415, 0.88), "MAT_CarTail", 0.012)
        for y in (-1.50, 1.45):
            lip(s * 0.905, y, 0.39, 0.45, paint, -2, 182)
            wheel(s * 0.79, y, 0.37, 0.21, (s * y) > 0, mat="MAT_CarRust")
        box((0.03, 0.14, 0.026), (s * 0.918, 0.30, 0.98), CHROME, 0.007)
        # Baranes de fusta afegides a la caixa
        for y in (0.85, 1.55, 2.22):
            box((0.05, 0.07, 0.95), (s * 0.795, y, 1.10), "MAT_KcPlanksGrey", 0.005)
        for z in (1.24, 1.44):
            box((0.024, 1.52, 0.13), (s * 0.83, 1.54, z), "MAT_KcPlanks", 0.004, (radians(0.8 * s), 0, 0))
        seat(s * 0.34, 0.08, 0.80, 0.56)
        box((0.5, 0.4, 0.16), (s * 0.34, 0.08, 0.67), INSIDE, 0)
    box((1.54, 0.024, 0.13), (0, 0.79, 1.44), "MAT_KcPlanks", 0.004)
    # Càrrega: bidó, caixa i lona rebregada
    turn([(0, 0), (0.28, 0), (0.29, 0.02), (0.28, 0.30), (0.295, 0.32), (0.28, 0.34), (0.28, 0.58), (0.295, 0.60), (0.28, 0.62), (0.28, 0.86), (0.29, 0.88), (0.27, 0.88), (0.265, 0.86), (0, 0.86)], "MAT_KcMetalBlue", (-0.38, 1.12, 0.70), segs=18)
    box((0.62, 0.46, 0.36), (0.36, 1.08, 0.885), "MAT_KcPlanks", 0.01, (0, 0, 0.12))
    cushion((0.95, 0.70, 0.34), (0.12, 1.86, 0.70), CLOTH, 0.5, (0, 0, 0.2), r=0.12, wrinkle=0.02, seed=4)
    bumper(-2.47, 0.88, 0.50, CHROME, 0.075, 0.24, 0.05)
    bumper(2.47, 0.868, 0.50, "MAT_KcMetalGrey", 0.07)
    for x in (-0.45, 0.45):
        for y in (-2.38, 2.38):
            box((0.06, 0.18, 0.05), (x, y, 0.50), IRON, 0)
    box((0.95, 4.2, 0.14), (0, 0, 0.36), INSIDE, 0.02)
    for y in (-1.5, 1.45):
        cyl(0.04, 1.5, (0, y, 0.37), IRON, (0, pi / 2, 0), 8)
    box((1.48, 0.26, 0.18), (0, -0.82, 1.00), INSIDE, 0.05, segs=2)
    wheelhouse(0.34, -0.50, 1.10)
    solid((1.82, 4.8, 0.75), (0, 0, 0.72))
    solid((1.70, 1.25, 0.62), (0, -0.05, 1.42))


@asset("KC_Tractor", "Tractor agrícola", "vehicle", "rural", True, 10000)
def tractor():
    paint = "MAT_CarPaintRed"
    h = Hull(1.12, 0.10)
    h.shell([(-1.98, 0.20, 0.82, 1.32, 0.08), (-1.95, 0.25, 0.76, 1.39, 0.10), (-1.82, 0.28, 0.72, 1.43, 0.12, 0.05, 0, 0.02), (-1.2, 0.30, 0.72, 1.46, 0.13, 0.05, 0, 0.03), (-0.42, 0.31, 0.74, 1.48, 0.13, 0.05, 0, 0.03), (-0.36, 0.28, 0.80, 1.45, 0.13, 0.05)], paint, 0.3)
    h.tools.append(L.box((0.34, 0.10, 0.44), (0, -1.98, 1.08), mat_name=INSIDE, bevel=0.0))
    for s in (-1, 1):
        for i in range(6):
            h.tools.append(L.box((0.06, 0.05, 0.22), (s * 0.30, -1.62 + i * 0.12, 1.20), mat_name=INSIDE, bevel=0.0))
        h.tools.append(L.box((0.05, 1.2, 0.012), (s * 0.31, -1.1, 0.98), mat_name=INSIDE, bevel=0.0))
    h.finish(None, [((0.2, -1.6, 1.4), 0.4, (0, 0, -0.04))])
    for i in range(7):
        box((0.33, 0.014, 0.014), (0, -1.955, 0.89 + i * 0.063), CHROME, 0)
    for s in (-1, 1):
        bar((s * 0.24, -1.72, 1.20), (s * 0.40, -1.80, 1.22), 0.03, 0.03, IRON, 0)
        lamp(s * 0.40, -1.86, 1.22, 0.085, "MAT_CarLens" if s < 0 else None, IRON)
    # Motor, transmissió i eix del davant
    box((0.40, 1.35, 0.36), (0, -1.02, 0.66), IRON, 0.04, segs=2)
    box((0.50, 1.20, 0.52), (0, 0.38, 0.72), IRON, 0.07, segs=2)
    for i in range(4):
        cyl(0.055, 0.16, (0.24, -1.42 + i * 0.22, 0.72), RUST, (0, pi / 2, 0), 10)
    pipe([(0.22, -1.5, 0.80), (0.36, -1.5, 0.84), (0.36, -1.0, 0.84), (0.37, -0.92, 1.0), (0.37, -0.92, 1.7)], 0.030, RUST, 0.06, 8)
    turn([(0, 0), (0.05, 0), (0.06, 0.03), (0.06, 0.40), (0.04, 0.44), (0.028, 0.46), (0.028, 0.62), (0.022, 0.62), (0, 0.55)], RUST, (0.37, -0.92, 1.68), segs=12)
    bar((-0.56, -1.60, 0.46), (0.56, -1.60, 0.46), 0.10, 0.09, IRON, 0.012)
    box((0.16, 0.18, 0.24), (0, -1.60, 0.55), IRON, 0.02)
    r, ri = 0.74, 0.42
    for s in (-1, 1):
        cyl(0.035, 0.22, (s * 0.54, -1.60, 0.44), IRON, segs=8)
        wheel(s * 0.66, -1.60, 0.38, 0.17, s > 0, hub=0.56, mat="MAT_KcMetalYellow")
        for yy in (0.62,):
            wheel(s * 0.74, yy, r, 0.36, False, hub=0.56, mat="MAT_KcMetalYellow")
            # Tacs en espiga
            for i in range(18):
                a = tau * i / 18
                for t in (-1, 1):
                    b = a + (0.10 if t > 0 else -0.07)
                    p0 = (s * 0.74 + t * 0.015, yy + (r + 0.008) * cos(b), r + (r + 0.008) * sin(b))
                    p1 = (s * 0.74 + t * 0.178, yy + (r - 0.045) * cos(b + 0.20), r + (r - 0.045) * sin(b + 0.20))
                    if min(p0[2], p1[2]) > 0.03:
                        bar(p0, p1, 0.045, 0.05, TYRE, 0)
        cyl(0.09, 0.62, (s * 0.42, 0.62, 0.74), IRON, (0, pi / 2, 0), 12)

        def fender(u, v, s=s):
            a = radians(20 + 135 * v)
            rr = r + 0.09
            drop = 0.03 * (2 * u - 1) ** 2
            return (s * (0.50 + 0.42 * u), 0.62 + (rr - drop) * cos(a), r + (rr - drop) * sin(a))
        sheet(fender, 4, 12, 0.008, paint)

        def cheek(u, v, s=s):
            a = radians(20 + 135 * v)
            rr = 0.52 + (r + 0.09 - 0.52) * u
            return (s * 0.502, 0.62 + rr * cos(a), r + rr * sin(a))
        sheet(cheek, 2, 12, 0.008, paint)
        bar((s * 0.22, 0.62, 0.90), (s * 0.505, 0.62, 1.34), 0.05, 0.03, IRON, 0.004)
        box((0.30, 0.55, 0.025), (s * 0.40, -0.02, 0.62), "MAT_KcMetalGrey", 0.004)
    # Quadre, volant, palanques i seient de xapa
    box((0.50, 0.12, 0.30), (0, -0.32, 1.36), INSIDE, 0.04, segs=2)
    bar((0, -0.34, 1.40), (0, 0.0, 1.66), 0.035, 0.035, IRON, 0)
    ring(0.21, 0.014, (0, 0.0, 1.66), TYRE, (radians(-38), 0, 0), 18, 5)
    bar((-0.2, 0.0, 1.66), (0.2, 0.0, 1.66), 0.022, 0.012, IRON, 0)
    for x, dy in ((0.14, 0.05), (-0.16, -0.04)):
        pipe([(x, 0.10, 0.92), (x, 0.10 + dy, 1.22)], 0.010, IRON, 0.02, 6)
        ball(0.022, (x, 0.10 + dy, 1.23), DARK, segs=8)
    bar((0, 0.55, 0.92), (0, 0.66, 1.18), 0.09, 0.02, IRON, 0.003)

    def pan(u, v):
        x, y = (u - 0.5) * 0.46, (v - 0.5) * 0.40
        return (x, 0.66 + y, 1.18 + 1.1 * x * x + 0.30 * max(0.0, y) ** 1.2 + (0.18 if v > 0.95 else 0.0))
    sheet(pan, 8, 7, 0.008, RUST)
    # Enganxall de tres punts
    for s in (-1, 1):
        bar((s * 0.20, 0.90, 0.58), (s * 0.36, 1.52, 0.44), 0.05, 0.025, IRON, 0.004)
        bar((s * 0.24, 0.92, 0.94), (s * 0.31, 1.32, 0.50), 0.022, 0.022, RUST, 0)
    bar((-0.40, 1.50, 0.445), (0.40, 1.50, 0.445), 0.035, 0.035, IRON, 0.004)
    solid((0.75, 2.6, 0.95), (0, -0.7, 1.0))
    for s in (-1, 1):
        solid((0.44, 1.5, 1.55), (s * 0.73, 0.62, 0.78))
        solid((0.24, 0.76, 0.76), (s * 0.66, -1.60, 0.38))
    solid((1.1, 0.9, 0.5), (0, 0.5, 1.0))


def thin_wheel(y, r, tw, spokes, mat="MAT_CarRust", hub=0.03, flat=False):
    """Roda prima de radis al pla YZ."""
    def to(p):
        q = Vector((p.z, y + p.x, r + p.y))
        q.z = max(q.z, 0.0)
        return q
    hoop([(r - tw, -tw * 0.45), (r - tw * 0.35, -tw * 0.5), (r, -tw * 0.18), (r, tw * 0.18), (r - tw * 0.35, tw * 0.5), (r - tw, tw * 0.45)], TYRE, 28, to, 50)
    hoop([(r - tw * 1.35, -tw * 0.36), (r - tw * 0.9, -tw * 0.42), (r - tw * 0.9, tw * 0.42), (r - tw * 1.35, tw * 0.36)], mat, 28, to, 50)
    cyl(hub, 0.09, (0, y, r), mat, (0, pi / 2, 0), 10)
    for i in range(spokes):
        a, s = tau * i / spokes, (-1, 1)[i % 2]
        b = a + 0.35 * (-1, 1)[(i // 2) % 2]
        bar((s * 0.035, y + hub * cos(a), r + hub * sin(a)), (0, y + (r - tw * 1.2) * cos(b), r + (r - tw * 1.2) * sin(b)), 0.004, 0.004, mat, 0)


@asset("KC_Bicicleta", "Bicicleta de passeig", "vehicle", "comu", True, 4500)
def bicicleta():
    with group(rot=(0, radians(7), 0)):
        r = 0.335
        thin_wheel(-0.53, r, 0.034, 18)
        thin_wheel(0.53, r, 0.034, 18)
        frame = "MAT_KcPaint"
        bb, seat_top, head_t, head_b = (0, 0.10, 0.29), (0, 0.27, 0.78), (0, -0.33, 0.86), (0, -0.37, 0.70)
        pipe([head_b, (0, -0.12, 0.40), bb], 0.016, frame, 0.1, 8)
        pipe([(0, -0.345, 0.79), (0, -0.05, 0.56), (0, 0.19, 0.55)], 0.013, frame, 0.15, 8)
        pipe([bb, seat_top], 0.015, frame, 0.02, 8)
        pipe([head_b, head_t], 0.020, frame, 0.02, 8)
        for s in (-1, 1):
            pipe([(s * 0.02, 0.10, 0.29), (s * 0.055, 0.30, 0.30), (s * 0.058, 0.53, r)], 0.009, frame, 0.05, 6)
            pipe([(s * 0.015, 0.25, 0.72), (s * 0.055, 0.36, 0.58), (s * 0.058, 0.53, r)], 0.008, frame, 0.05, 6)
            pipe([(s * 0.022, -0.372, 0.69), (s * 0.05, -0.40, 0.60), (s * 0.052, -0.53, r)], 0.010, frame, 0.08, 6)
            cyl(0.012, 0.025, (s * 0.066, -0.53, r), IRON, (0, pi / 2, 0), 6)
            cyl(0.012, 0.025, (s * 0.066, 0.53, r), IRON, (0, pi / 2, 0), 6)
            # Bieles i pedals
            d = s
            bar((s * 0.06, 0.10, 0.29), (s * 0.07, 0.10 - d * 0.12, 0.29 + d * 0.11), 0.020, 0.012, STEEL, 0)
            box((0.09, 0.07, 0.022), (s * 0.12, 0.10 - d * 0.12, 0.29 + d * 0.11), DARK, 0.004)
        box((0.07, 0.03, 0.03), (0, -0.375, 0.69), frame, 0.006)
        cyl(0.012, 0.13, (0, 0.10, 0.29), IRON, (0, pi / 2, 0), 8)
        # Plat, cobrecadena, parafangs i portapaquets
        turn([(0, 0), (0.085, 0), (0.09, 0.003), (0.085, 0.006), (0, 0.006)], STEEL, (0.045, 0.10, 0.29), (0, pi / 2, 0), 20)
        for z0, z1 in ((0.375, r + 0.035), (0.205, r - 0.035)):
            bar((0.048, 0.10, z0), (0.048, 0.53, z1), 0.008, 0.008, RUST, 0)
        for y, a0, a1 in ((-0.53, 20, 165), (0.53, 5, 150)):
            def guard(u, v, y=y, a0=a0, a1=a1):
                a = radians(a0 + (a1 - a0) * v)
                rr = r + 0.022 - 0.012 * (2 * u - 1) ** 2
                return ((u - 0.5) * 0.055, y + rr * cos(a), r + rr * sin(a))
            sheet(guard, 4, 12, 0.0015, frame)
        for x in (-0.055, 0.0, 0.055):
            pipe([(x, 0.31, 0.715), (x, 0.74, 0.715)], 0.005, IRON, 0.01, 5)
        for y in (0.33, 0.52, 0.73):
            bar((-0.06, y, 0.713), (0.06, y, 0.713), 0.010, 0.006, IRON, 0)
        for s in (-1, 1):
            bar((s * 0.055, 0.70, 0.713), (s * 0.058, 0.53, r), 0.007, 0.007, IRON, 0)
        bar((0, 0.33, 0.713), (0, 0.245, 0.71), 0.012, 0.012, IRON, 0)
        # Selló amb molles i manillar corbat
        cyl(0.011, 0.14, (0, 0.285, 0.835), STEEL, (radians(-19), 0, 0), 8)
        saddle = loft([[(w * cos(tau * j / 12), y, z + (0.028 if sin(tau * j / 12) > 0 else 0.018) * sin(tau * j / 12)) for j in range(12)]
                  for y, w, z in ((0.13, 0.012, 0.905), (0.15, 0.024, 0.905), (0.23, 0.036, 0.905), (0.32, 0.085, 0.912), (0.38, 0.10, 0.922), (0.41, 0.075, 0.925), (0.42, 0.03, 0.925))], "Sello", "MAT_CarSeat")
        L._shade(saddle, 50)
        add(saddle)
        for s in (-1, 1):
            cyl(0.014, 0.05, (s * 0.05, 0.37, 0.885), IRON, segs=8)
        bar((-0.05, 0.37, 0.862), (0.05, 0.37, 0.862), 0.02, 0.012, IRON, 0)
        bar((0, 0.30, 0.866), (0, 0.38, 0.862), 0.02, 0.012, IRON, 0)
        cyl(0.012, 0.18, (0, -0.315, 0.93), CHROME, (radians(-14), 0, 0), 8)
        pipe([(-0.29, -0.10, 0.99), (-0.27, -0.22, 1.0), (-0.12, -0.33, 1.01), (0, -0.305, 1.01), (0.12, -0.33, 1.01), (0.27, -0.22, 1.0), (0.29, -0.10, 0.99)], 0.011, CHROME, 0.06, 7)
        for s in (-1, 1):
            pipe([(s * 0.279, -0.18, 0.998), (s * 0.292, -0.085, 0.989)], 0.016, DARK, 0.01, 8)
        lamp(0, -0.40, 0.90, 0.036, "MAT_CarLens")
        bar((0, -0.34, 0.86), (0, -0.37, 0.90), 0.012, 0.012, IRON, 0)
        # Cavallet obert
        pipe([(-0.03, 0.17, 0.29), (-0.10, 0.20, 0.13), (-0.155, 0.22, 0.0)], 0.009, IRON, 0.02, 6)
    solid((0.30, 1.70, 0.95), (0.06, 0, 0.50))


@asset("KC_Motocicleta", "Motocicleta de carenat", "vehicle", "comu", True, 6000)
def moto():
    paint = "MAT_CarPaintBlue"
    with group(rot=(0, radians(8), 0)):
        for y in (-0.62, 0.60):
            wheel(0.001, y, 0.225, 0.095, y > 0, hub=0.50, mat=RIM)

        def egg(y, w, z0, z1, p=0.75):
            out = []
            for j in range(18):
                a = tau * j / 18
                c, s_ = cos(a), sin(a)
                out.append((w * abs(c) ** p * (1 if c >= 0 else -1), y, (z0 + z1) / 2 + (z1 - z0) / 2 * abs(s_) ** p * (1 if s_ >= 0 else -1)))
            return out
        # Carenat del darrere, amb el pas de roda tallat
        tail = loft([egg(*a) for a in ((0.10, 0.09, 0.36, 0.66), (0.14, 0.13, 0.33, 0.70), (0.30, 0.185, 0.29, 0.73), (0.52, 0.205, 0.27, 0.72), (0.72, 0.17, 0.30, 0.66), (0.86, 0.10, 0.38, 0.57), (0.92, 0.04, 0.43, 0.51))], "Cua", paint)
        slots = [L.box((0.05, 0.012, 0.12), (0.20, 0.42 + i * 0.045, 0.50), mat_name=INSIDE, bevel=0) for i in range(5)]
        cut(tail, [L.cylinder(0.265, 0.15, (0, 0.60, 0.225), (0, pi / 2, 0), mat_name=INSIDE, segments=24, bevel=0.0)] + slots)
        L._shade(tail, 40)
        add(tail)

        # Escut de les cames i terra: una sola xapa corbada
        def shield(u, v):
            x = (u - 0.5) * 2
            path = catmull([(0.16, 0.265), (-0.10, 0.25), (-0.27, 0.28), (-0.37, 0.42), (-0.42, 0.62), (-0.44, 0.84)], 6)
            p = path[min(len(path) - 1, int(round(v * (len(path) - 1))))]
            w = 0.17 + 0.05 * sin(pi * min(1, v * 1.1)) - 0.07 * max(0.0, v - 0.8) * 5 * 0.5
            wrap = 0.09 * x * x * min(1.0, v * 1.6)
            return (x * w, p.x + wrap, p.y + 0.012 * x * x * (1 - v))
        sheet(shield, 8, 30, 0.012, paint)
        for x in (-0.09, -0.03, 0.03, 0.09):
            box((0.022, 0.30, 0.012), (x, -0.02, 0.268), TYRE, 0.003)
        # Columna, forquilla i parafang
        pipe([(0, -0.47, 0.42), (0, -0.425, 0.86)], 0.036, paint, 0.02, 10)
        for s in (-1, 1):
            pipe([(s * 0.03, -0.47, 0.46), (s * 0.075, -0.53, 0.40), (s * 0.075, -0.62, 0.225)], 0.017, STEEL, 0.05, 7)
        guard = loft([egg(*a) for a in ((-0.92, 0.025, 0.30, 0.345), (-0.88, 0.06, 0.27, 0.42), (-0.76, 0.088, 0.27, 0.50), (-0.60, 0.095, 0.29, 0.53), (-0.46, 0.085, 0.29, 0.50), (-0.38, 0.05, 0.29, 0.42))], "Parafang", paint)
        cut(guard, [L.cylinder(0.255, 0.135, (0, -0.62, 0.225), (0, pi / 2, 0), mat_name=INSIDE, segments=24, bevel=0.0)])
        L._shade(guard, 40)
        add(guard)
        # Cap de far amb manillar
        head = loft([[(w * cos(tau * j / 14), y, z + hh * sin(tau * j / 14)) for j in range(14)] for y, w, hh, z in ((-0.56, 0.072, 0.07, 0.93), (-0.54, 0.082, 0.08, 0.93), (-0.46, 0.09, 0.075, 0.93), (-0.37, 0.07, 0.05, 0.935), (-0.33, 0.03, 0.02, 0.935))], "Cap", paint)
        L._shade(head, 40)
        add(head)
        lamp(0, -0.565, 0.93, 0.062, "MAT_CarLens")
        pipe([(-0.33, -0.30, 0.95), (-0.20, -0.40, 0.945), (0.20, -0.40, 0.945), (0.33, -0.30, 0.95)], 0.013, CHROME, 0.06, 8)
        for s in (-1, 1):
            pipe([(s * 0.25, -0.361, 0.947), (s * 0.345, -0.288, 0.951)], 0.018, TYRE, 0.01, 8)
            pipe([(s * 0.21, -0.42, 0.945), (s * 0.33, -0.36, 0.94)], 0.006, STEEL, 0.01, 5)
        pipe([(-0.20, -0.40, 0.95), (-0.27, -0.44, 1.06)], 0.006, CHROME, 0.02, 5)
        turn([(0, 0), (0.055, 0), (0.055, 0.012), (0, 0.02)], CHROME, (-0.27, -0.445, 1.10), (pi / 2, 0, 0), 14)
        # Seient estripat, porta-paquets, pilot, escapament i cavallet
        saddle = loft([egg(*a) for a in ((0.10, 0.07, 0.70, 0.755), (0.14, 0.115, 0.69, 0.785), (0.34, 0.14, 0.69, 0.795), (0.44, 0.145, 0.69, 0.785), (0.62, 0.135, 0.68, 0.82), (0.72, 0.09, 0.68, 0.80), (0.75, 0.04, 0.70, 0.76))], "Seient", "MAT_CarSeat")
        L._shade(saddle, 50)
        add(saddle)
        pipe([(-0.09, 0.66, 0.66), (-0.09, 0.98, 0.70), (0.09, 0.98, 0.70), (0.09, 0.66, 0.66)], 0.008, CHROME, 0.04, 6)
        box((0.09, 0.05, 0.05), (0, 0.905, 0.485), "MAT_CarTail", 0.012)
        box((0.16, 0.008, 0.12), (0, 0.925, 0.375), "MAT_SignWhite", 0.002, (radians(8), 0, 0))
        bar((0, 0.86, 0.42), (0, 0.925, 0.41), 0.05, 0.02, IRON, 0)
        pipe([(0.10, 0.30, 0.26), (0.13, 0.50, 0.20), (0.13, 0.86, 0.23)], 0.033, RUST, 0.08, 9)
        box((0.20, 0.42, 0.14), (0.03, 0.36, 0.26), IRON, 0.03, segs=2)
        for s in (-1, 1):
            pipe([(s * 0.08, 0.20, 0.26), (s * 0.14, 0.24, 0.0 - s * 0.018 + 0.012)], 0.012, IRON, 0.02, 6)
    solid((0.46, 1.80, 0.82), (0.05, 0, 0.42))


@asset("KC_CocheQuemado", "Carcassa de cotxe cremat", "vehicle", "comu", True, 10000)
def coche_quemado():
    """Reaprofita la carrosseria de `pilot_car`, sense vidres ni pneumàtics."""
    import pilot_car as C
    shell, cab = C.body_shell(True), C.cabin(True)
    swap = {"MAT_CarPaint": "MAT_CarRust", "MAT_CarSeat": "MAT_Rust", "MAT_CarSteel": "MAT_CarRust"}
    parts = [shell, cab]
    for x in (-0.33, 0.33):      # només queda l'esquelet dels seients
        for dx in (-0.2, 0.2):
            parts.append(L.bar3((x + dx, 0.30, 0.46), (x + dx, -0.10, 0.44), 0.02, 0.02, "MAT_Rust", 0))
            parts.append(L.bar3((x + dx, -0.10, 0.44), (x + dx, -0.24, 0.98), 0.02, 0.02, "MAT_Rust", 0))
        for i in range(5):
            parts.append(L.bar3((x - 0.2, -0.11 - 0.028 * i, 0.50 + 0.11 * i), (x + 0.2, -0.11 - 0.028 * i, 0.50 + 0.11 * i), 0.009, 0.009, "MAT_Rust", 0))
        for i in range(4):
            parts.append(L.bar3((x - 0.2, 0.27 - 0.1 * i, 0.455), (x + 0.2, 0.27 - 0.1 * i, 0.455), 0.009, 0.009, "MAT_Rust", 0))
    parts.append(L.box((1.05, 3.9, 0.16), (0, 0, 0.33), mat_name="MAT_Charcoal", bevel=0.01, segs=1))
    parts.append(L.torus(0.185, 0.011, (-0.33, 0.40, 0.90), (radians(62), 0, 0), "MAT_Rust"))
    parts.append(L.bar3((-0.33, 0.40, 0.90), (-0.33, 0.80, 0.72), 0.03, 0.03, "MAT_Rust", 0.0))
    parts.append(L.bar3((-0.74, 0.80, 0.72), (0.74, 0.80, 0.72), 0.04, 0.04, "MAT_Rust", 0.0))
    # Motor a la vista i capó arrencat
    C.crush(parts, 1.35)
    parts.append(L.box((1.26, 1.02, 0.018), (0.05, 1.26, 1.10), (radians(26), radians(4), radians(3)), "MAT_CarRust", bevel=0.005, segs=1))
    parts.append(L.box((0.05, 0.05, 0.50), (0.42, 1.62, 1.06), (0, radians(8), 0), "MAT_Rust", bevel=0.0))
    bpy.context.view_layer.update()
    for o in parts:
        o.location.z -= 0.13
    for i, (x, y) in enumerate(((-0.7, 1.28), (0.7, 1.28), (-0.7, -1.22), (0.7, -1.22))):
        if i != 2:
            parts += C.wheel(x, y, True, True)
    parts.append(L.cylinder(0.05, 0.30, (-0.55, -1.22, 0.22), (0, pi / 2, 0), mat_name="MAT_Rust", segments=10, bevel=0.0))
    with group(rot=(0, 0, pi)):
        for o in parts:
            for i, m in enumerate(o.data.materials):
                if m.name in swap:
                    o.data.materials[i] = L.mat(swap[m.name])
            L._shade(o, 32.0)
            add(o)
    # Cendra i restes a terra, i fusta carbonitzada a sobre
    rng = Random(8)
    for i in range(6):
        add(chunk(rng, (0.20, 0.15, 0.08), ("MAT_Charcoal", "MAT_CarRust")[i % 2], (rng.uniform(-0.95, 0.95), rng.choice((-2.1, 2.1)) + rng.uniform(-0.1, 0.1), 0.03)))
    solid((1.64, 4.2, 0.72), (0, 0, 0.43))
    solid((1.40, 1.9, 0.5), (0, 0.25, 1.02))
