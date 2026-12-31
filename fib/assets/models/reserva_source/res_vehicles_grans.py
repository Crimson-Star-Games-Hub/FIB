"""Vehicles grans amb cabina: autobusos, ambulància, camió militar i camió de bombers."""
from math import cos, pi, radians, sin

from mathutils import Vector

from furn_lib import P, add, bar, ball, cushion, cyl, group, pipe, ring, sheet, turn
from res_vehicles_grans_lib import (AMBER, CHROME, DARK, GLASS, IRON, LENS, RUBBER, RUST, STEEL, TAIL, Body, bench, box, bumper, decal, dent,
                                    fender, lamp, mirror, plate, rounded, simplified, smooth, spoked_frame, steering, tube, wheel)

FAMILY = "vehicles"


# --- Autobús -------------------------------------------------------------------

def _bus_warp(x, y, z):
    k = max(0.0, z - 1.25) / 1.6
    y -= smooth(3.6, 4.5, y) * 0.26 * k ** 1.4
    y += smooth(3.8, 4.5, -y) * 0.20 * k ** 1.6
    return x, y, z


def _folded_door(x, y, z0, z1, mat, glass=True):
    """Dues fulles plegades cap endins, al costat de l'obertura."""
    for i, (a, dx) in enumerate(((radians(100), 0.0), (radians(82), 0.045))):
        with group((x - 0.02, y - 0.03 - dx, 0), (0, 0, a - pi / 2)):
            for sx in (-1, 1):
                box((0.05, 0.028, z1 - z0), (-0.17 + sx * 0.14, 0, (z0 + z1) / 2), mat, 0.008)
            for zz, h in ((z0 + 0.17, 0.34), (z1 - 0.05, 0.10)):
                box((0.24, 0.024, h), (-0.17, 0, zz), mat, 0.006)
            if glass:
                box((0.235, 0.006, z1 - z0 - 0.42), (-0.17, 0, (z0 + z1) / 2 + 0.12), GLASS, 0.0)


def bus(lower="MAT_CarPaintGreen", upper="MAT_RvCarCream", wrecked=False):
    glass = None if wrecked else GLASS
    b = Body(lower, wall=0.04, floor=0.32, y0=-4.5, y1=4.5, hw=1.2, zb=0.38, zt=2.86, rt=0.40, rb=0.12, rf=0.46, rr=0.52, tumble=0.07, belt=1.4,
             crown=0.06, warp=_bus_warp, step=0.9 if not wrecked else 0.4, m=4)
    for y in (2.42, -2.45):
        b.arch(y, 0.50, 0.57, lower)
    # Finestres laterals amb la part alta corredissa.
    left = [(2.92 - 1.14 * i - 1.04, 2.92 - 1.14 * i) for i in range(6)]
    right = [(1.88, 2.92), (0.74, 1.78), (-1.68, -0.66), (-2.80, -1.78), (-3.86, -2.90)]
    b.window("L", 3.14, 3.92, 1.36, 2.24, 0.10, glass)
    for side, spans in (("L", left), ("R", right)):
        for i, (a, c) in enumerate(spans):
            broken = wrecked and (i * 7 + len(spans)) % 3 == 0
            b.window(side, a, c, 1.46, 2.24, 0.10, glass, None if broken else RUBBER)
            if not broken:
                b.line(side, [(a + 0.01, 2.0), (c - 0.01, 2.0)], 0.011, STEEL, out=-0.006, step=2)
                b.line(side, [((a + c) / 2, 2.0), ((a + c) / 2, 2.23)], 0.009, STEEL, out=-0.006, step=2)
    # Portes: la del davant oberta, la del mig tancada amb dues fulles.
    b.hole("R", rounded(3.22, 3.98, 0.46, 2.30, 0.07), 0.34)
    b.line("R", rounded(3.22, 3.98, 0.46, 2.30, 0.07), 0.014, RUBBER, True, 0.4)
    _folded_door(1.10, 3.94, 0.50, 2.26, upper, not wrecked)
    b.seam("R", -0.50, 0.58, 0.47, 2.34, 0.05)
    b.line("R", [(0.04, 0.47), (0.04, 2.34)], 0.012, RUBBER, step=0.4)
    for a in (-0.42, 0.12):
        b.window("R", a, a + 0.38, 0.72, 2.22, 0.09, glass)
    # Parabrisa partit, cartell de línia i lluneta.
    for s in (-1, 1):
        u = sorted((s * 0.035, s * 1.0))
        b.window("F", u[0], u[1], 1.38, 2.18, 0.13, glass, gr=0.016, depth=0.3, n=4)
        u = sorted((s * 0.05, s * 0.86))
        b.window("B", u[0], u[1], 1.48, 2.16, 0.13, glass, depth=0.3)
        q = b.hit("F", s * 0.80, 0.98)
        lamp(q, 0.105)
        lamp(b.hit("F", s * 0.52, 0.86), 0.062, AMBER)
        lamp(b.hit("B", s * 0.72, 1.12), 0.062, TAIL, rear=True)
        lamp(b.hit("B", s * 0.72, 0.95), 0.050, AMBER, rear=True)
        lamp(b.hit("F", s * 0.86, 2.48, -0.01), 0.035, AMBER)
    if not wrecked:
        b.window("F", -0.50, 0.50, 2.32, 2.55, 0.05, None, CHROME)
        q = b.hit("F", 0, 2.43, -0.03)
        box((1.10, 0.02, 0.32), (0, q.y - 0.03, 2.43), DARK, 0.0, (radians(20), 0, 0))
        decal("MAT_RvTex_vehgran_linea", 1.0, 0.25, (0, q.y - 0.012, 2.43), "F", radians(-20))
    else:
        b.window("F", -0.50, 0.50, 2.32, 2.55, 0.05, None, CHROME)
    # Motllures: ales al frontal, cintura i goteró.
    for s in (-1, 1):
        d = "R" if s > 0 else "L"
        b.line("F", [(s * 1.02, 1.24), (s * 0.7, 1.22), (s * 0.35, 1.12), (s * 0.05, 0.96)], 0.016, CHROME, step=0.12)
        for i in range(4):
            b.line("F", [(s * 0.60 - s * 0.05 * i, 1.10 - 0.05 * i), (s * 0.30, 1.03 - 0.05 * i), (s * 0.04, 0.90 - 0.05 * i)], 0.009, CHROME, step=0.15)
        spans = [(-4.0, -0.52), (0.60, 3.20)] if s > 0 else [(-4.0, 4.04)]
        for a, c in spans:
            b.line(d, [(a, 1.30), (c, 1.30)], 0.016, CHROME, step=0.6)
            b.line(d, [(a, 1.385), (c, 1.385)], 0.007, CHROME, step=0.6)
        b.line(d, [(-3.95, 2.42), (4.0, 2.42)], 0.014, upper, step=0.6, flat=1.6)
        for a in ((-3.6, -3.10), (0.75, 1.75)) if s > 0 else ((-3.7, -3.10), (-1.4, -0.4), (0.2, 1.4)):
            b.seam(d, a[0], a[1], 0.56, 1.06)
            cyl(0.018, 0.02, b.hit(d, (a[0] + a[1]) / 2, 0.98), CHROME, (0, pi / 2, 0), 10)
    turn([(0, 0.02), (0.09, 0.018), (0.11, 0.006), (0.11, -0.02), (0, -0.02)], CHROME, b.hit("F", 0, 1.10), (-pi / 2, 0, 0), 24)
    # Tapa del motor amb reixes, matrícula i tub d'escapament.
    b.seam("B", -0.60, 0.60, 0.62, 1.32, 0.06)
    for i in range(7):
        b.line("B", [(-0.44, 0.78 + 0.065 * i), (0.44, 0.78 + 0.065 * i)], 0.016, lower, step=0.3, flat=0.6)
    pipe([(-0.75, -3.9, 0.36), (-0.75, -4.40, 0.34), (-0.75, -4.58, 0.30)], 0.035, RUST, 0.1, 10)
    plate(0, b.hit("B", 0, 0.50).y - 0.03, 0.52, False)
    if not wrecked:
        plate(0, b.hit("F", 0, 0.5).y + 0.075, 0.52)
    bumper(1.21, 4.60, 0.50, 0.17, True, CHROME if not wrecked else RUST, 0.62, 0.05, c=0.42)
    if not wrecked:
        bumper(1.21, -4.60, 0.50, 0.17, False, CHROME, 0.62, 0.05, c=0.45)
    # Sostre: trapes de ventilació i nervis.
    for y in (-2.6, 0.2, 2.4):
        z = b.hit("T", 0, y).z
        with group((0, y, z - 0.012), (radians(4 if y != 0.2 else 9), 0, 0)):
            cushion((0.70, 0.62, 0.07), (0, 0, 0.035), upper, puff=0.15, r=0.03, wrinkle=0, n=4)
    for y in (-3.4, -1.7, -0.7, 1.2, 3.2):
        b.line("T", [(-0.85, y), (0.85, y)], 0.012, upper, step=0.35, segs=4)
    # Interior.
    floor = 0.70
    z = floor + 0.002
    skip = {(1, 0), (1, 3)}
    for row in range(8):
        y = 1.75 - 0.78 * row
        for s in (-1, 1):
            if s > 0 and (row in (2, 3) or (wrecked and row == 5)):
                continue
            tip = wrecked and (row, s) in ((3, -1), (6, 1))
            with group((s * 0.70, y, z), (0, 0, 0) if not tip else (radians(-70), 0, 0.3)):
                if tip:
                    with group((0, 0, 0.12)):
                        bench(0, 0, 0, 0.78, "MAT_CarSeat", 0.52)
                else:
                    bench(0, 0, 0, 0.78, "MAT_CarSeat", 0.52)
    bench(-0.62, 2.95, z + 0.05, 0.50, "MAT_FnVinylBlack", 0.6)
    steering(-0.62, 3.52, 1.42, 0.24, 35, foot=(0, 0.16, -0.60))
    box((1.95, 0.34, 0.42), (0, 3.98, 1.02), DARK, 0.07, (radians(-8), 0, 0))
    box((0.06, 0.03, 1.10), (-0.22, 2.55, 1.25), STEEL, 0.01)
    for s in (-1, 1):
        tube([(s * 0.42, 2.5, 2.40), (s * 0.42, -3.6, 2.40)], 0.014, CHROME, 6)
        for y in (2.5, 0.72, -1.55, -3.6):
            tube([(s * 0.42, y, z), (s * 0.42, y, 2.74)], 0.014, CHROME, 6)
    if not wrecked:
        for s in (-1, 1):
            mirror(b.hit("R" if s > 0 else "L", 4.02, 1.85), s * 0.18)
            q = b.hit("F", s * 0.35, 1.40, 0.02)
            tube([q, b.hit("F", s * 0.75, 1.95, 0.016)], 0.007, DARK, 5)
        for x in (-1.0, 1.0):
            for y in (2.42, -2.45):
                wheel(x, y, 0.48, 0.25, STEEL, deep=y < 0, cap=CHROME if y > 0 else None)
    else:
        for x in (-0.98, 0.98):
            for y in (2.42, -2.45):
                s = 1 if x > 0 else -1
                turn([(0, 0.10), (0.07, 0.10), (0.08, 0.03), (0.19, 0.02), (0.21, 0.0), (0.21, -0.14), (0, -0.14)], RUST, (x, y, 0.48), (0, s * pi / 2, 0), 22)
                for i in range(6):
                    t = pi / 3 * i
                    cyl(0.010, 0.07, (x + s * 0.045, y + 0.13 * cos(t), 0.48 + 0.13 * sin(t)), IRON, (0, pi / 2, 0), 6)
    for y in (2.42, -2.45):
        cyl(0.055, 1.8, (0, y, 0.48), IRON, (0, pi / 2, 0), 10)
    b.done("MAT_RvPaintCream", 1.30, upper)


def bus_wreck():
    """Buidat de fa dècades: sense rodes ni vidres, enfonsat d'un costat i amb el sostre abonyegat."""
    with group((0, 0, -0.262), (0, radians(1.6), 0)):
        bus("MAT_CarPaintOchre", "MAT_RvCarCream", True)
        dent(P, 0.022, 2.0, 1.1, [((0.4, 1.0, 2.9), 1.5, (0, 0, -0.20)), ((0.9, 4.5, 1.0), 1.0, (-0.10, -0.24, 0.03)), ((-1.2, -1.8, 1.0), 0.9, (0.13, 0, 0))])
        # Tapa del motor aixecada, amb el bloc rovellat a dins.
        with group((0, -4.56, 1.34), (radians(-62), 0, radians(3))):
            box((1.18, 0.025, 0.66), (0, -0.03, -0.34), "MAT_CarPaintOchre", 0.01)
    from furn_lib import settle
    settle()
    # Totxos i travesses que l'aguanten per la dreta, i la porta del mig a terra.
    for i, (x, y, z, r) in enumerate(((0.92, 1.45, 0.05, 0.1), (0.95, -1.35, 0.05, -0.2))):
        box((0.55, 0.22, 0.10), (x, y, z), "MAT_RvWoodGrey", 0.008, (0, 0, r))
    with group((1.75, -0.2, 0.0), (0, 0, 0.35)):
        for a in (-0.28, 0.28):
            box((0.07, 1.55, 0.03), (a, 0, 0.032), "MAT_RvCarCream", 0.006, (0.012, 0, 0))
        for yy, h in ((-0.62, 0.34), (0.74, 0.10)):
            box((0.52, h, 0.025), (0, yy, 0.032), "MAT_RvCarCream", 0.006, (0.012, 0, 0))
        tube([(-0.12, -0.4, 0.05), (-0.12, 0.1, 0.06)], 0.012, CHROME, 6)


# --- Ambulància ----------------------------------------------------------------

def ambulance():
    paint = "MAT_RvCarWhite"
    red = "MAT_FnPaintRed"

    def top(y):
        return 1.97 - 0.86 * smooth(0.62, 1.32, y) - 0.10 * smooth(1.4, 2.3, y)
    b = Body(paint, y0=-2.45, y1=2.30, hw=lambda y: 0.90 - 0.10 * smooth(1.0, 2.3, y), zb=0.30, zt=top, rt=0.24, rb=0.09, rf=0.24, rr=0.20, tumble=0.10,
             belt=1.0, crown=0.04, step=0.16, m=4, floor=0.16)
    for y in (1.52, -1.42):
        b.arch(y, 0.34, 0.40, paint)
    for s in (-1, 1):
        u = sorted((s * 0.022, s * 0.66))
        b.window("F", u[0], u[1], 1.20, 1.74, 0.09, gr=0.014, depth=0.42, n=4)
        d = "R" if s > 0 else "L"
        # Porta del davant (vidre en falca) i costat amb vidre glaçat.
        b.window(d, pts=[(0.78, 1.16), (0.44, 1.66), (0.38, 1.70), (-0.02, 1.70), (-0.06, 1.66), (-0.06, 1.14), (-0.02, 1.10), (0.72, 1.10)])
        b.window(d, -1.10, -0.32, 1.14, 1.68, 0.07, "MAT_RvGlassMilk")
        b.window(d, -2.12, -1.28, 1.14, 1.68, 0.07, "MAT_RvGlassMilk")
        b.seam(d, -0.14, 0.88, 0.42, 1.80, 0.08)
        b.line(d, [(0.0, 0.98), (0.12, 0.98)], 0.012, CHROME, out=0.018)
        b.line(d, [(-2.34, 0.86), (0.92, 0.86)], 0.010, CHROME)
        b.line(d, [(-2.30, 1.86), (0.35, 1.86)], 0.010, paint, step=0.4)
        for z, r in ((0.93, 0.016), (0.79, 0.016)):
            b.line(d, [(-2.34, z), (0.92, z)], r, red, step=0.3, flat=0.9)
        # Creu vermella en relleu sobre la planxa del costat.
        x = b.hit(d, -1.20, 0.62).x
        box((0.02, 0.09, 0.27), (x, -0.70, 0.62), red, 0.003)
        box((0.02, 0.27, 0.09), (x + s * 0.001, -0.70, 0.62), red, 0.003)
        lamp(b.hit("F", s * 0.60, 0.78, 0.01), 0.088)
        lamp(b.hit("F", s * 0.60, 0.57, 0.004), 0.045, AMBER)
        lamp(b.hit("B", s * 0.70, 0.86), 0.050, TAIL, rear=True)
        lamp(b.hit("B", s * 0.70, 0.73), 0.040, AMBER, rear=True)
        u = sorted((s * 0.04, s * 0.60))
        b.window("B", u[0], u[1], 1.14, 1.68, 0.07, "MAT_RvGlassMilk")
        for z in (0.55, 1.05, 1.62):
            q = b.hit("B", s * 0.735, z)
            cyl(0.012, 0.07, q, CHROME, segs=8)
        mirror(b.hit(d, 0.80, 1.08), s * 0.13, 0.12, 0.12, 0.14)
        q = b.hit("F", s * 0.10, 1.17, 0.012)
        tube([q, b.hit("F", s * 0.46, 1.42, 0.014)], 0.006, DARK, 5)
        # Capó: nervi i junta.
        b.line("T", [(s * 0.60, 1.30), (s * 0.56, 2.05)], 0.0045, DARK, segs=4)
    b.line("T", [(0, 1.32), (0, 2.08)], 0.012, CHROME)
    b.line("F", rounded(-0.44, 0.44, 0.58, 0.92, 0.10), 0.014, CHROME, True)
    b.hole("F", rounded(-0.43, 0.43, 0.59, 0.91, 0.09), 0.12)
    y = b.hit("F", 0, 0.75).y
    box((0.96, 0.02, 0.40), (0, y - 0.10, 0.75), DARK, 0)
    for i in range(6):
        tube([(-0.43, y - 0.035, 0.635 + 0.046 * i), (0.43, y - 0.035, 0.635 + 0.046 * i)], 0.009, CHROME, 6)
    b.seam("B", -0.68, 0.68, 0.42, 1.82, 0.07)
    b.line("B", [(0, 0.42), (0, 1.82)], 0.0045, DARK, segs=4)
    b.line("B", [(0.08, 0.90), (0.08, 1.05)], 0.012, CHROME, out=0.02)
    # Sostre: fars, sirena i rètol lluminós.
    z = b.hit("T", 0, 0.05).z
    turn([(0, 0), (0.10, 0), (0.105, 0.03), (0.085, 0.035), (0.080, 0.12), (0.05, 0.165), (0, 0.175)], "MAT_RvGlassBlue", (0, 0.10, z - 0.004), segs=22)
    turn([(0, 0), (0.115, 0), (0.118, 0.022), (0, 0.024)], CHROME, (0, 0.10, z - 0.006), segs=22)
    for s in (-1, 1):
        q = b.hit("T", s * 0.42, 0.12)
        with group((q.x, q.y, q.z + 0.09)):
            turn([(0, -0.16), (0.03, -0.15), (0.035, -0.05), (0.06, 0.02), (0.095, 0.10), (0.088, 0.10), (0.03, 0.0), (0, 0.0)], CHROME, rot=(-pi / 2, 0, 0), segs=18)
            box((0.03, 0.06, 0.09), (0, -0.05, -0.055), CHROME, 0.005)
    box((0.95, 0.15, 0.17), (0, -0.55, b.hit("T", 0, -0.55).z + 0.075), "MAT_RvGlassMilk", 0.03)
    decal("MAT_RvTex_vehgran_ambulancia", 0.84, 0.12, (0, -0.472, b.hit("T", 0, -0.55).z + 0.078), "F")
    decal("MAT_RvTex_vehgran_ambulancia", 0.84, 0.12, (0, -0.628, b.hit("T", 0, -0.55).z + 0.078), "B")
    bumper(0.90, 2.40, 0.44, 0.13, True, c=0.2)
    bumper(0.94, -2.53, 0.44, 0.13, False, c=0.2)
    plate(0, 2.448, 0.45)
    plate(0, b.hit("B", 0.3, 0.62).y - 0.012, 0.62, False, 0.4)
    # Interior: seients, quadre i llitera amb manta.
    for x in (-0.40, 0.40):
        bench(x, 0.10, 0.36, 0.50, "MAT_CarSeat", 0.52)
    steering(-0.40, 0.62, 1.04, 0.19, 55, foot=(0, 0.2, -0.25))
    box((1.50, 0.20, 0.18), (0, 0.86, 0.98), DARK, 0.05)
    box((1.60, 0.03, 0.62), (0, -0.24, 0.78), paint, 0.01)
    cushion((0.56, 1.80, 0.12), (-0.35, -1.36, 0.78), "MAT_FnVinylBlack", 0.1, n=6)
    cushion((0.58, 1.10, 0.07), (-0.35, -1.62, 0.87), "MAT_FnBlanket", 0.15, n=6, wrinkle=0.012)
    for x in (-0.60, -0.10):
        tube([(x, -2.2, 0.47), (x, -2.2, 0.72), (x, -0.5, 0.72), (x, -0.5, 0.47)], 0.014, CHROME, 6)
    box((0.42, 1.6, 0.36), (0.58, -1.36, 0.65), "MAT_FnEnamel", 0.02)
    for x in (-0.76, 0.76):
        for y in (1.52, -1.42):
            wheel(x, y, 0.34, 0.17, paint, cap=CHROME)
    box((1.2, 3.2, 0.10), (0, 0, 0.27), DARK, 0.02)
    pipe([(0.45, -1.8, 0.24), (0.45, -2.52, 0.24)], 0.022, RUST, segs=8)
    b.done("MAT_RvPaintMint")


# --- Camió militar -------------------------------------------------------------

def military_truck():
    paint, canvas = "MAT_RvCarOlive", "MAT_RvCanvasOlive"
    spoked_frame(0.42, -3.35, 3.05, 0.80, 0.18, paint, 6)
    # Capó amb nas arrodonit i cabina de xapa.
    hood = Body(paint, solid=True, y0=1.50, y1=2.98, hw=lambda y: 0.62 - 0.12 * smooth(1.6, 2.9, y), zb=0.90, zt=lambda y: 1.62 - 0.10 * smooth(1.6, 2.9, y), rt=0.20, rb=0.05,
                rf=0.12, rr=0.02, crown=0.03, step=0.25)
    for s in (-1, 1):
        d = "R" if s > 0 else "L"
        for i in range(7):
            hood.line(d, [(1.95 + 0.10 * i, 1.12), (1.90 + 0.10 * i, 1.36)], 0.013, paint, step=0.3, flat=0.7)
        hood.line(d, [(1.52, 1.43), (2.86, 1.40)], 0.0045, DARK, segs=4, step=0.3)
        for y in (1.75, 2.65):
            cyl(0.02, 0.06, hood.hit(d, y, 1.40), IRON, segs=8)
    hood.line("T", [(0, 1.55), (0, 2.90)], 0.010, paint)
    hood.hole("F", rounded(-0.40, 0.40, 0.98, 1.44, 0.07), 0.10)
    hood.line("F", rounded(-0.40, 0.40, 0.98, 1.44, 0.07), 0.014, paint, True)
    for i in range(9):
        box((0.030, 0.03, 0.47), (-0.34 + 0.085 * i, 2.965, 1.21), paint, 0.006)
    box((0.86, 0.02, 0.50), (0, 2.885, 1.21), DARK, 0.0)
    hood.done()
    cab = Body(paint, y0=0.22, y1=1.62, hw=1.02, zb=0.92, zt=2.36, rt=0.16, rb=0.06, rf=0.09, rr=0.12, tumble=0.05, belt=1.6, crown=0.05, step=0.35, floor=0.10,
               warp=lambda x, y, z: (x, y - smooth(0.9, 1.62, y) * 0.16 * max(0, z - 1.6) / 0.7, z))
    for s in (-1, 1):
        u = sorted((s * 0.03, s * 0.90))
        cab.window("F", u[0], u[1], 1.72, 2.16, 0.06)
        d = "R" if s > 0 else "L"
        cab.window(d, 0.50, 1.32, 1.66, 2.16, 0.07)
        cab.seam(d, 0.40, 1.44, 1.0, 2.24, 0.07)
        cab.line(d, [(0.52, 1.52), (0.64, 1.52)], 0.012, IRON, out=0.02)
        for z in (1.15, 1.95):
            cyl(0.014, 0.10, cab.hit(d, 1.45, z), IRON, segs=8)
        tube([cab.hit("F", s * 0.45, 2.20, 0.012), cab.hit("F", s * 0.30, 1.82, 0.014)], 0.007, DARK, 5)
        mirror(cab.hit(d, 1.40, 1.80), s * 0.16, 0.14, 0.13, 0.24, IRON)
        # Parafang pla amb caiguda, estrep i far amb reixa.
        fender(s * 0.50, s * 1.10, 2.30, 0.56, 0.66, paint, -18, 158, lambda u: 1.0 + 0.05 * sin(pi * u), 0.05)
        box((0.42, 0.95, 0.035), (s * 0.86, 0.92, 0.72), paint, 0.008)
        for y in (0.60, 1.25):
            bar((s * 0.46, y, 0.80), (s * 0.95, y, 0.71), 0.04, 0.03, IRON)
        lamp((s * 0.76, 2.90, 1.24), 0.095, LENS, paint, pod=paint)
        cyl(0.018, 0.20, (s * 0.76, 2.82, 1.10), IRON, segs=8)
        for i in (-1, 0, 1):
            tube([(s * 0.76 + 0.05 * i, 2.91, 1.34), (s * 0.76 + 0.05 * i, 2.955, 1.24), (s * 0.76 + 0.05 * i, 2.91, 1.14)], 0.005, IRON, 4)
    cab.window("B", -0.45, 0.45, 1.75, 2.10, 0.06)
    cab.done()
    for x in (-0.48, 0.48):
        bench(x, 0.72, 1.00, 0.55, "MAT_RvCanvasOlive", 0.5, IRON)
    steering(-0.48, 1.22, 1.66, 0.22, 48, foot=(0, 0.22, -0.30))
    box((1.80, 0.16, 0.20), (0, 1.48, 1.60), DARK, 0.03)
    # Para-xocs de biga amb ganxos i cabrestant.
    box((2.10, 0.11, 0.20), (0, 3.12, 0.80), paint, 0.012)
    for s in (-1, 1):
        pipe([(s * 0.42, 3.16, 0.80), (s * 0.42, 3.29, 0.80), (s * 0.42, 3.29, 0.88), (s * 0.42, 3.20, 0.88)], 0.018, IRON, 0.04, 8, 3)
    cyl(0.085, 0.46, (0, 3.26, 0.80), "MAT_RvRope", (0, pi / 2, 0), 16)
    for s in (-1, 1):
        cyl(0.13, 0.025, (s * 0.24, 3.26, 0.80), IRON, (0, pi / 2, 0), 18)
    plate(-0.72, 3.178, 0.80)
    # Caixa: bigues, plataforma, baranes de llistons i bancs de tropa.
    y0, y1, hw, fz = -3.45, 0.10, 1.12, 1.14
    ym = (y0 + y1) / 2
    for i in range(6):
        box((2 * hw - 0.02, 0.07, 0.10), (0, y0 + 0.15 + i * 0.65, fz - 0.085), paint, 0.006)
    box((2 * hw, y1 - y0, 0.05), (0, ym, fz - 0.012), "MAT_RvWoodGrey", 0.006)
    box((2 * hw + 0.03, 0.05, 1.05), (0, y1, fz + 0.48), paint, 0.01)
    for s in (-1, 1):
        for i, z in enumerate((0.14, 0.33, 0.52)):
            box((0.03, y1 - y0 - 0.06, 0.15), (s * hw, ym, fz + z), "MAT_RvWoodGreen", 0.006)
        for i in range(6):
            box((0.05, 0.06, 0.78), (s * (hw + 0.036), y0 + 0.10 + i * 0.66, fz + 0.27), paint, 0.006)
        for i in range(2):
            box((0.17, y1 - y0 - 0.25, 0.028), (s * (hw - 0.16 - 0.20 * i), ym, fz + 0.44), "MAT_RvWoodGrey", 0.005)
        for i in range(4):
            bar((s * (hw - 0.03), y0 + 0.35 + i * 0.95, fz + 0.12), (s * (hw - 0.44), y0 + 0.35 + i * 0.95, fz + 0.43), 0.03, 0.02, IRON)
    # Porta del darrere abaixada amb cadenes.
    with group((0, y0 - 0.035, fz - 0.02), (radians(-8), 0, 0)):
        box((2 * hw - 0.02, 0.035, 0.52), (0, 0, -0.28), paint, 0.008)
        for i in range(5):
            box((0.05, 0.03, 0.46), (-0.9 + 0.45 * i, -0.024, -0.28), paint, 0.006)
    for s in (-1, 1):
        tube([(s * 1.06, y0 - 0.02, fz + 0.45), (s * 1.09, y0 - 0.16, fz + 0.02), (s * 1.05, y0 - 0.12, fz - 0.42)], 0.008, IRON, 4)
    # Lona: arcs a sota i la tela que s'enfonsa entre arc i arc.
    hoops = [y0 + 0.10 + 0.665 * i for i in range(6)]

    def arc(a, k=1.0):
        """Secció de la lona: costats drets i volta aixafada."""
        if a < 0.24:
            return -1.0, 0.30 + a / 0.24 * 0.72
        if a > 0.76:
            return 1.0, 0.30 + (1 - a) / 0.24 * 0.72
        t = pi - pi * (a - 0.24) / 0.52
        c = cos(t)
        return (abs(c) ** 0.8) * (1 if c > 0 else -1), 1.02 + 0.62 * sin(t) ** 0.75
    for y in hoops:
        tube([(arc(i / 16)[0] * (hw + 0.025), y, fz + arc(i / 16)[1] - 0.03) for i in range(17)], 0.016, IRON, 4)

    def cover(u, v):
        y = y0 - 0.06 + (y1 - y0 + 0.16) * v
        near = min(abs(y - h) for h in hoops) / 0.33
        sag = 0.055 * min(1, near) ** 1.4
        px, pz = arc(u)
        x = px * (hw + 0.075 - sag * 0.6)
        side = max(0.0, 1 - min(u, 1 - u) / 0.16)
        x += (0.018 * sin(y * 13) + 0.012 * sin(y * 29 + 1)) * side * (1 if px > 0 else -1)
        return Vector((x, y, fz + pz - (sag if 0.24 < u < 0.76 else 0) - side * 0.02 * sin(y * 9) - 0.0))
    sheet(cover, 20, 22, 0.012, canvas)
    # Pany de lona que tanca la caixa per davant, amb la finestreta de la cabina.
    front = [(arc(0.05 + 0.90 * i / 18)[0] * (hw + 0.05), fz + arc(0.05 + 0.90 * i / 18)[1] - 0.012) for i in range(19)]
    from mansion_builder_lib import prism_xz
    add(prism_xz(front, 0.012, y1 + 0.045, canvas))
    box((0.62, 0.02, 0.26), (0, y1 + 0.056, fz + 1.05), DARK, 0.004)
    # Tapa del darrere enrotllada i un costat que penja.
    rolled = [(arc(0.27 + 0.46 * i / 14)[0] * (hw - 0.02), y0 - 0.075, fz + arc(0.27 + 0.46 * i / 14)[1] - 0.09) for i in range(15)]
    tube(rolled, 0.055, canvas, 8)
    for i in (3, 7, 11):
        q = Vector(rolled[i])
        ring(0.060, 0.008, q, "MAT_FnLeather", (0, pi / 2, 0), 12, 5)
    sheet(lambda u, v: Vector((-hw + 0.02 + 0.34 * u * (1 - 0.35 * sin(pi * v)), y0 - 0.075 + 0.05 * sin(u * 9 + v * 3) * (1 - v * 0.6), fz + 0.12 + 1.0 * v)), 8, 6, 0.010, canvas)
    for y in hoops:
        for s in (-1, 1):
            tube([(s * (hw + 0.085), y, fz + 0.32), (s * (hw + 0.072), y + 0.02, fz + 0.10)], 0.005, "MAT_RvRope", 4)
    # Càrrega: caixes de munició i petates.
    for x, y, z, r in ((0.35, -0.42, 0.0, 0.05), (-0.25, -0.45, 0.0, -0.08), (0.32, -0.44, 0.30, 0.2)):
        with group((x, y, fz + 0.016 + z), (0, 0, r)):
            box((0.52, 0.36, 0.28), (0, 0, 0.14), "MAT_RvWoodGreen", 0.008)
            for a in (-0.2, 0.2):
                box((0.05, 0.375, 0.29), (a, 0, 0.143), IRON, 0.003)
    # Dipòsit, roda de recanvi, bidó i rodes.
    cyl(0.23, 0.80, (0.74, -0.45, 0.74), paint, (pi / 2, 0, 0), 24, 0.03)
    for y in (-0.65, -0.25):
        ring(0.235, 0.012, (0.74, y, 0.74), IRON, (pi / 2, 0, 0), 24, 5)
    with group((-0.78, -0.42, 0.78), (0, 0, pi)):
        wheel(0.02, 0, 0.44, 0.22, paint, z=0.0, segs=20)
    box((0.30, 0.10, 0.10), (-0.52, -0.42, 0.78), IRON, 0.01)
    for x in (-0.86, 0.86):
        wheel(x, 2.30, 0.50, 0.24, paint)
        for y in (-1.75, -2.85):
            wheel(x, y, 0.50, 0.26, paint, deep=True, segs=18)
        s = 1 if x > 0 else -1
        box((0.30, 0.012, 0.42), (s * 0.90, -3.42, 0.72), RUBBER, 0.004)
        lamp((s * 0.62, -3.38, 0.92), 0.045, TAIL, IRON, rear=True)
    for y in (2.30, -1.75, -2.85):
        cyl(0.05, 1.6, (0, y, 0.50), IRON, (0, pi / 2, 0), 10)
        ball(0.17, (0, y, 0.50), paint, (1, 0.8, 1), 14)
        for s in (-1, 1):
            for k in range(3):
                bar((s * 0.45, y - 0.48 + 0.08 * k, 0.70 - 0.02 * k), (s * 0.45, y + 0.48 - 0.08 * k, 0.70 - 0.02 * k), 0.07, 0.014, IRON) if y > 0 else None
    for s in (-1, 1):
        bar((s * 0.45, -1.80, 0.62), (s * 0.45, -2.80, 0.62), 0.07, 0.07, IRON)
    pipe([(-0.3, 1.2, 0.68), (-0.3, -0.9, 0.62), (-0.95, -1.05, 0.60)], 0.035, RUST, 0.15, 10)


# --- Bombers -------------------------------------------------------------------

def fire_engine():
    paint, gold = "MAT_RvCarRed", "MAT_FnBrass"
    spoked_frame(0.42, -3.2, 2.9, 0.62, 0.16, IRON, 5)

    def top(y):
        return 2.16 - 0.74 * smooth(1.22, 1.62, y) - 0.10 * smooth(1.7, 3.0, y)

    def width(y):
        return 1.05 - 0.45 * smooth(1.30, 1.75, y) - 0.06 * smooth(1.8, 3.0, y)
    b = Body(paint, y0=0.10, y1=3.02, hw=width, zb=0.70, zt=top, rt=0.20, rb=0.07, rf=0.16, rr=0.10, tumble=0.06, belt=1.35, crown=0.05, step=0.17, floor=0.08)
    for s in (-1, 1):
        d = "R" if s > 0 else "L"
        u = sorted((s * 0.022, s * 0.80))
        b.window("F", u[0], u[1], 1.53, 1.98, 0.08, depth=0.35, n=4, gasket=CHROME)
        b.window(d, 0.32, 1.08, 1.48, 1.96, 0.08)
        b.seam(d, 0.24, 1.17, 0.82, 2.04, 0.07)
        b.line(d, [(0.34, 1.33), (0.48, 1.33)], 0.012, CHROME, out=0.02)
        b.line(d, [(0.14, 1.42), (1.26, 1.42)], 0.011, gold)
        for i in range(9):
            b.line(d, [(1.86 + 0.085 * i, 0.98), (1.90 + 0.085 * i, 1.22)], 0.011, paint, step=0.3)
        b.line(d, [(1.70, 1.30), (2.90, 1.27)], 0.010, CHROME, step=0.25)
        # Parafangs bombats, estreps i fars cromats.
        fender(s * 0.48, s * 1.10, 2.22, 0.50, 0.62, paint, -14, 176, lambda u: 1.0 + 0.10 * sin(pi * u) ** 2, 0.14, nu=14)
        box((0.36, 1.30, 0.035), (s * 0.90, 0.86, 0.50), DARK, 0.008)
        box((0.012, 1.32, 0.05), (s * 1.085, 0.86, 0.50), CHROME, 0.004)
        for y in (0.4, 1.3):
            bar((s * 0.45, y, 0.60), (s * 1.0, y, 0.485), 0.04, 0.03, IRON)
        lamp((s * 0.72, 2.86, 1.20), 0.12, pod=CHROME)
        cyl(0.022, 0.26, (s * 0.72, 2.79, 1.02), CHROME, segs=8)
        tube([b.hit("F", s * 0.12, 1.53, 0.014), b.hit("F", s * 0.52, 1.74, 0.014)], 0.007, DARK, 5)
        mirror(b.hit(d, 1.12, 1.55), s * 0.14, 0.14, 0.13, 0.17)
    # Graella en arc art déco amb lames verticals.
    grille = [(-0.36, 0.82)] + [(0.36 * -cos(pi * i / 10), 1.08 + 0.20 * sin(pi * i / 10)) for i in range(11)] + [(0.36, 0.82)]
    b.hole("F", [(a * 0.97, c) for a, c in grille], 0.12)
    b.line("F", grille, 0.022, CHROME, True, 0.2, 6)
    y = b.hit("F", 0, 1.0).y
    box((0.80, 0.02, 0.56), (0, y - 0.10, 1.05), DARK, 0.0)
    for i in range(11):
        x = -0.30 + 0.06 * i
        h = 0.26 + 0.20 * (1 - (x / 0.36) ** 2) ** 0.5
        box((0.016, 0.025, h - 0.02), (x, y - 0.03, 0.83 + h / 2), CHROME, 0.004)
    b.line("T", [(0, 1.66), (0, 2.90)], 0.014, CHROME)
    q = b.hit("T", 0, 2.88)
    turn([(0, 0.10), (0.012, 0.09), (0.018, 0.03), (0.035, 0.0), (0, -0.01)], CHROME, q, segs=12)
    b.window("B", -0.5, 0.5, 1.55, 1.92, 0.07)
    # Llum blau i campana.
    z = b.hit("T", 0, 0.75).z
    turn([(0.10, 0), (0.105, 0.03), (0.082, 0.035), (0.078, 0.12), (0.05, 0.165), (0, 0.175)], "MAT_RvGlassBlue", (0, 0.75, z - 0.01), segs=22)
    turn([(0, 0), (0.12, 0), (0.12, 0.022), (0, 0.024)], CHROME, (0, 0.75, z - 0.008), segs=22)
    b.done("MAT_RvPaintMaroon")
    with group((0.80, 1.78, 1.36)):
        turn([(0, 0.13), (0.03, 0.125), (0.05, 0.10), (0.06, 0.05), (0.075, 0.015), (0.095, 0.0), (0.088, 0.0), (0.05, 0.05), (0, 0.10)], gold, segs=22)
        tube([(0, -0.09, -0.42), (0, -0.10, 0.12), (0, 0, 0.16), (0, 0, 0.12)], 0.010, CHROME, 6)
        tube([(0, 0, 0.10), (0, 0, -0.03)], 0.008, IRON, 5)
    for x in (-0.48, 0.48):
        bench(x, 0.62, 0.78, 0.60, "MAT_RvLeatherBlack", 0.5)
    steering(-0.48, 1.05, 1.48, 0.22, 45, foot=(0, 0.2, -0.3))
    box((1.7, 0.14, 0.18), (0, 1.28, 1.42), DARK, 0.03)
    bumper(1.02, 3.22, 0.62, 0.17, True, CHROME, 0.30)
    plate(0, 3.26, 0.62)
    # Cos de darrere: armaris amb persianes, plataforma i quadre de la bomba.
    c = Body(paint, solid=True, y0=-3.05, y1=0.02, hw=1.08, zb=0.68, zt=1.62, rt=0.08, rb=0.05, rf=0.05, rr=0.12, crown=0.0, belt=1.6, step=0.6, bulge=0.0)
    for s in (-1, 1):
        d = "R" if s > 0 else "L"
        c.arch(-1.85, 0.50, 0.60, paint, 0.40, 0.022, (s,))
        spans = [(-0.62, -0.10)] + [(-1.20, -0.70)] + [(-2.96, -2.52)]
        for i, (a, e) in enumerate(spans):
            pts = rounded(a, e, 0.82, 1.46, 0.03, 2)
            if s > 0 and i == 0:
                continue
            c.line(d, pts, 0.012, CHROME, True, 0.6)
            for k in range(12):
                c.line(d, [(a + 0.012, 0.85 + 0.052 * k), (e - 0.012, 0.85 + 0.052 * k)], 0.024, STEEL, step=2, flat=0.35, segs=5, out=-0.014)
            c.line(d, [((a + e) / 2 - 0.07, 0.87), ((a + e) / 2 + 0.07, 0.87)], 0.010, CHROME, out=0.022, step=1)
        c.line(d, [(-3.0, 1.545), (-0.03, 1.545)], 0.012, gold, step=1)
        decal("MAT_RvTex_vehgran_bomberos", 1.02, 0.17, (s * 1.0835, -1.85, 1.325), d)
        fender(s * 0.70, s * 1.115, -1.85, 0.50, 0.62, paint, 6, 174, None, 0.045)
        # Passamans i tubs d'aspiració.
        tube([(s * 1.0, -2.9, 1.60), (s * 1.0, -2.9, 1.74), (s * 1.0, -0.1, 1.74), (s * 1.0, -0.1, 1.60)], 0.016, CHROME, 7)
        for y in (-2.0, -1.0):
            tube([(s * 1.0, y, 1.60), (s * 1.0, y, 1.74)], 0.012, CHROME, 6)
        tube([(s * 0.80, -2.85, 1.70), (s * 0.80, -0.25, 1.70)], 0.06, "MAT_FnRubber", 12)
        for y in (-2.86, -0.24):
            cyl(0.072, 0.09, (s * 0.80, y, 1.70), gold, (pi / 2, 0, 0), 12)
    c.hole("R", rounded(-0.62, -0.10, 0.82, 1.46, 0.03, 2), 0.16)
    c.line("R", rounded(-0.62, -0.10, 0.82, 1.46, 0.03, 2), 0.012, CHROME, True, 0.6)
    c.done()
    box((0.02, 0.50, 0.62), (0.932, -0.36, 1.14), STEEL, 0.004)
    for y, z, r in ((-0.48, 1.33, 0.055), (-0.24, 1.33, 0.055), (-0.36, 1.16, 0.035)):
        with group((0.945, y, z), (0, pi / 2, 0)):
            turn([(0, 0.022), (r * 0.85, 0.022), (r, 0.03), (r * 1.08, 0.02), (r * 1.08, 0), (0, 0)], gold, segs=18)
            cyl(r * 0.84, 0.004, (0, 0, 0.0235), "MAT_FnPaper", segs=16)
    for y in (-0.48, -0.24):
        turn([(0, 0), (0.05, 0), (0.05, 0.05), (0.062, 0.055), (0.062, 0.09), (0.03, 0.10), (0, 0.10)], gold, (0.945, y, 0.96), (0, pi / 2, 0), 14)
        ring(0.034, 0.006, (1.0, y, 1.10), "MAT_FnPaintRed", (0, pi / 2, 0), 14, 5)
    # Escala de dos trams, amb rodes a l'extrem, sobre cavallets.
    with group((0, -0.55, 2.27), (radians(1.2), 0, 0)):
        for w, z, y0, y1 in ((0.30, 0.0, -3.0, 2.35), (0.235, 0.085, -2.6, 2.6)):
            for s in (-1, 1):
                box((0.035, y1 - y0, 0.075), (s * w, (y0 + y1) / 2, z), "MAT_WoodWarm", 0.008)
            n = int((y1 - y0) / 0.36)
            for i in range(n + 1):
                cyl(0.014, 2 * w, (0, y0 + 0.08 + (y1 - y0 - 0.16) * i / n, z), "MAT_WoodWarm", (0, pi / 2, 0), 6)
        for y in (-2.95, 2.3):
            box((0.68, 0.05, 0.012), (0, y, -0.041), IRON, 0.002)
    for y in (-2.75, -0.25):
        for s in (-1, 1):
            tube([(s * 0.52, y, 1.60), (s * 0.40, y, 2.20)], 0.02, CHROME, 7)
        tube([(-0.46, y, 2.205), (0.46, y, 2.205)], 0.02, CHROME, 7)
    for s in (-1, 1):
        with group((s * 0.42, -3.52, 2.20)):
            ring(0.21, 0.018, (0, 0, 0), IRON, (0, pi / 2, 0), 20, 5)
            cyl(0.04, 0.07, (0, 0, 0), IRON, (0, pi / 2, 0), 10)
            for i in range(4):
                t = pi / 4 * i
                tube([(0, 0.2 * cos(t), 0.2 * sin(t)), (0, -0.2 * cos(t), -0.2 * sin(t))], 0.009, IRON, 4)
    cyl(0.018, 0.90, (0, -3.52, 2.20), IRON, (0, pi / 2, 0), 8)
    # Debanador de mànega sobre el sostre i estrep del darrere.
    with group((0, -1.55, 1.86)):
        for s in (-1, 1):
            turn([(0, 0), (0.235, 0), (0.24, 0.01), (0.235, 0.018), (0, 0.018)], paint, (s * 0.34 - 0.009, 0, 0), (0, pi / 2, 0), 24)
            bar((s * 0.38, -0.20, -0.25), (s * 0.38, 0, 0.0), 0.03, 0.03, IRON)
            bar((s * 0.38, 0.20, -0.25), (s * 0.38, 0, 0.0), 0.03, 0.03, IRON)
        for i in range(8):
            ring(0.165, 0.044, (-0.28 + 0.08 * i, 0, 0), "MAT_RvCanvasSand", (0, pi / 2, 0), 14, 5)
        cyl(0.13, 0.66, (0, 0, 0), IRON, (0, pi / 2, 0), 12)
    box((2.0, 0.36, 0.04), (0, -3.22, 0.553), DARK, 0.008)
    box((2.02, 0.012, 0.055), (0, -3.405, 0.56), CHROME, 0.004)
    tube([(-0.9, -3.06, 1.35), (-0.9, -3.14, 1.35), (0.9, -3.14, 1.35), (0.9, -3.06, 1.35)], 0.016, CHROME, 7)
    for s in (-1, 1):
        lamp((s * 0.94, -3.07, 0.98), 0.055, TAIL, rear=True)
        lamp((s * 0.94, -3.07, 0.83), 0.042, AMBER, rear=True)
        # Extintor i destral al darrere.
    plate(0.55, -3.075, 0.86, False)
    turn([(0, 0), (0.075, 0), (0.08, 0.02), (0.08, 0.40), (0.05, 0.47), (0.02, 0.49), (0.02, 0.53), (0, 0.53)], "MAT_FnPaintRed", (-0.35, -3.18, 0.582), segs=16)
    pipe([(-0.35, -3.18, 1.10), (-0.28, -3.2, 1.12), (-0.25, -3.22, 0.95), (-0.26, -3.24, 0.72)], 0.010, RUBBER, 0.05, 6)
    for x in (-0.86, 0.86):
        wheel(x, 2.22, 0.48, 0.21, paint, cap=CHROME)
        wheel(x, -1.85, 0.48, 0.30, paint, deep=True)
    for y in (2.22, -1.85):
        cyl(0.05, 1.6, (0, y, 0.48), IRON, (0, pi / 2, 0), 10)
        for s in (-1, 1):
            for k in range(3):
                bar((s * 0.45, y - 0.5 + 0.09 * k, 0.56 - 0.02 * k), (s * 0.45, y + 0.5 - 0.09 * k, 0.56 - 0.02 * k), 0.06, 0.014, IRON)


THIN = {RUST: IRON, STEEL: CHROME}
ASSETS = {k: (simplified(f, THIN if k != "RV_BusWreck" else None), d, m, t) for k, (f, d, m, t) in {
    "RV_BusCity": (bus, "Autobús de línia arrodonit dels cinquanta, amb seients i la porta del davant oberta", "terra", ["carrer", "estació", "transport"]),
    "RV_BusWreck": (bus_wreck, "Autobús abandonat, sense rodes ni vidres, enfonsat i amb la porta a terra", "terra", ["carrer", "afores", "runa", "transport"]),
    "RV_AmbulanceOld": (ambulance, "Ambulància antiga amb llitera, llum blau i vidres glaçats", "terra", ["hospital", "carrer"]),
    "RV_TruckMilitary": (military_truck, "Camió militar de tres eixos amb lona i càrrega", "terra", ["búnker", "militar", "carretera"]),
    "RV_FireEngine": (fire_engine, "Camió de bombers antic amb escala, campana i debanador", "terra", ["ajuntament", "carrer", "bombers"]),
}.items()}
