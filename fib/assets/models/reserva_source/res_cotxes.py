"""Cotxes de la reserva: de l'utilitari dels seixanta a la berlina oficial negra.

Cada cotxe és una fitxa de taules per a `res_cotxes_lib.Car` més el seu equipament.
Els estats (cremat, desballestat, tapat, bolcat) són a `res_cotxes_c.py`.
"""
from math import pi, radians

from mathutils import Matrix, Vector

from furn_lib import P, bar, box, cushion, group, pipe
from res_cotxes_fit_lib import (AMBER, CHROME, DARK, GLASS, INK, IRON, LENS, PAINT, RUBBER, SEAT, STEEL, TAIL, WHITE, Car, boolean,
                            engine, grow, made, prism, quarter, rounded, turn, underbody)

FAMILY = "vehicles"


def ellipse(cx, cz, rx, rz, n=2.0, m=5):
    q = quarter(n, m)
    loop = q[:-1] + [(-c, s) for c, s in reversed(q[1:])] + [(-c, -s) for c, s in q[:-1]] + [(c, -s) for c, s in reversed(q[1:])]
    return [(cx + rx * c, cz + rz * s) for c, s in loop]


def quad(u0, u1, v0, v1):
    return [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]


def tail_lamp(c, u, z, w, h, r=0.02, split=None):
    """Pilot amb marc cromat; `split` = part ambre de dalt."""
    for s in (-1, 1):
        poly = quad(s * u - w / 2, s * u + w / 2, z - h / 2, z + h / 2)
        c.patch("B", grow(poly, 0.008), 0.010, 0.03, CHROME, r + 0.006, 4, 4)
        c.patch("B", poly, 0.020, 0.03, TAIL, r, 4, 4)
        if split:
            c.patch("B", quad(s * u - w / 2 + 0.006, s * u + w / 2 - 0.006, z + h * split, z + h / 2 - 0.006), 0.024, 0.02, AMBER, r * 0.5, 3, 2)


def mouth(c, poly, deep=0.09, side="F", back=DARK):
    """Boca de la graella: tall amb fons fosc."""
    p = c.on(side, 0, sum(q[1] for q in poly) / len(poly))[0].y
    s = 1 if side == "F" else -1
    boolean(c.shell, prism(poly, "y", *sorted((p - s * deep, p + s * 0.3))))
    c.patch(side, grow(poly, 0.012), -deep * 0.55, 0.01, back, nu=8, nv=3)


# --- Utilitari dels seixanta --------------------------------------------------

def mini_spec(paint):
    return Car(
        paint, axles=(1.02, -0.98), wheel=0.262, arch=0.312, floor=0.27,
        width=[(-1.62, 0.44), (-1.52, 0.55), (-1.30, 0.645), (-0.9, 0.69), (0.0, 0.70), (0.8, 0.685), (1.2, 0.64), (1.48, 0.55), (1.60, 0.44)],
        deck=[(-1.62, 0.52), (-1.54, 0.66), (-1.36, 0.80), (-1.05, 0.885), (-0.6, 0.90), (0.5, 0.875), (0.85, 0.845), (1.15, 0.775), (1.42, 0.68), (1.55, 0.58), (1.60, 0.50)],
        sill=[(-1.62, 0.36), (-1.4, 0.27), (-0.9, 0.215), (0.9, 0.215), (1.35, 0.26), (1.60, 0.34)],
        waist=[(-1.62, 0.44), (-1.3, 0.55), (0, 0.60), (1.2, 0.54), (1.60, 0.42)],
        upper=[(-1.62, 2.3), (-0.9, 2.9), (0.4, 3.2), (1.0, 2.7), (1.60, 2.2)], lower=[(0, 3.0)], tuck=0.10, tumble=0.03, crease=0.010,
        nose=(0.13, 0.10), tail=(0.10, 0.06),
        cab=dict(rows=[(0.80, 0.80, -1.22, 0.635), (0.92, 0.69, -1.10, 0.615), (1.10, 0.52, -0.94, 0.580), (1.26, 0.31, -0.76, 0.530)],
                 glass=(0.925, 1.235), n=3.6, bow=0.07, dome=0.115, crown=0.045))


def mini_dress(c, doors=True, glass=(), wheels=True, **kw):
    sides = c.side_windows([(-0.20, 0.035)], 0.21, 0.20)
    c.carve(sides, c.screen(0.11), c.screen(0.14, 0.02, 0.02), 0.05)
    door = [(0.62, 0.30), (0.63, 0.87), (0.50, 0.93), (0.165, 1.262), (-0.20, 1.27), (-0.20, 0.30)]
    c.groove("L", door)
    if doors:
        c.groove("R", door)
    hood = [(-0.44, 0.76), (0.44, 0.76), (0.33, 1.44), (-0.33, 1.44)]
    c.groove("T", hood, r=0.12)
    lid = [(-0.40, 0.42), (0.40, 0.42), (0.40, 0.80), (-0.40, 0.80)]
    c.groove("B", lid, r=0.09)
    for i in range(5):  # reixetes del motor
        for x in (-0.2, 0.2):
            c.patch("B", quad(x - 0.13, x + 0.13, 0.655 + i * 0.026, 0.665 + i * 0.026), 0.007, 0.012, c.paint, 0.003, 3, 1)
    c.glaze(glass, RUBBER, 0.018, 0.05)
    c.lips()
    c.bumper(True, 0.36, 0.60, h=0.085, d=0.04, wrap=0.34, riders=(0.27,), power=2.7)
    c.bumper(False, 0.37, 0.60, h=0.085, d=0.04, wrap=0.30, riders=(0.27,), power=2.7)
    for s in (-1, 1):
        c.headlamp(s * 0.415, 0.60, 0.078, 0.05, back=0.20)
        c.headlamp(s * 0.415, 0.455, 0.028, 0.02, AMBER, back=0.06)
        c.headlamp(s * 0.46, 0.60, 0.040, 0.012, TAIL, back=0.09, side="B")
        c.line("L" if s < 0 else "R", [(0.72, 0.60), (-0.62, 0.60)], 0.014, 0.008, CHROME)
    # Bigotis del morro i motllura central: aquest cotxe no té graella.
    c.line("F", [(-0.24, 0.555), (-0.05, 0.545), (0.05, 0.545), (0.24, 0.555)], 0.020, 0.010, CHROME)
    c.line("T", [(0, 0.80), (0, 1.36)], 0.016, 0.009, CHROME)
    p = c.on("F", 0, 0.555)[0]
    turn([(0, 0), (0.038, 0), (0.034, 0.012), (0, 0.016)], CHROME, (0, p.y - 0.004, 0.55), (-pi / 2, 0, 0), 18)
    c.plate(True, 0.415, "MU·27356", y=c.y1 + 0.115)
    c.plate(False, 0.475, "MU·27356", lift=0.035)
    c.handle(-0.10, 0.80, "lever")
    c.mirror(0.52, 0.90, "L", round_=True)
    c.wipers(2, 0.40)
    c.cabin_fit(0.55, seat_y=0.02, rear=-0.62)
    underbody(c)
    if wheels:
        c.wheels("cap", wide=0.066, **kw)
    c.finish()


def mini():
    mini_dress(mini_spec("MAT_RvCarSky"), flat=(1,))


# --- Compacte dels vuitanta ---------------------------------------------------

def hatch_spec(paint):
    return Car(
        paint, axles=(1.17, -1.20), wheel=0.282, arch=0.335, floor=0.29,
        width=[(-1.80, 0.735), (-1.70, 0.77), (-1.2, 0.80), (0.6, 0.80), (1.3, 0.785), (1.72, 0.745), (1.82, 0.71)],
        deck=[(-1.80, 0.86), (-1.6, 0.915), (-0.5, 0.92), (0.7, 0.905), (1.0, 0.875), (1.6, 0.79), (1.76, 0.755), (1.82, 0.71)],
        sill=[(-1.80, 0.36), (-1.55, 0.27), (-0.9, 0.225), (1.0, 0.225), (1.55, 0.25), (1.82, 0.32)],
        waist=[(-1.8, 0.62), (0, 0.63), (1.82, 0.57)],
        upper=[(-1.80, 6.5), (0, 5.5), (1.82, 6.0)], lower=[(0, 5.0)], tuck=0.075, tumble=0.055, crease=0.012,
        nose=(0.07, -0.10), tail=(0.05, 0.10),
        cab=dict(rows=[(0.84, 0.92, -1.72, 0.755), (0.95, 0.76, -1.63, 0.725), (1.15, 0.47, -1.42, 0.665), (1.33, 0.20, -1.22, 0.605)],
                 glass=(0.955, 1.305), n=7.0, bow=0.05, dome=0.055, crown=0.025))


def hatch_dress(c, glass=(), wheels=True, left_door=True, right_door=True, hood_open=0.0, trim=True, seats=("L", "R"), **kw):
    sides = c.side_windows([(-0.28, 0.035)], 0.21, 0.17)
    c.carve(sides, c.screen(0.085), c.screen(0.10, 0.03, 0.02), 0.035)
    door = [(0.70, 0.31), (0.70, 0.93), (0.58, 0.965), (0.05, 1.34), (-0.275, 1.345), (-0.275, 0.31)]
    for side, on in (("L", left_door), ("R", right_door)):
        if on is True:
            c.groove(side, door)
        elif on is False:
            boolean(c.shell, prism(rounded(door, 0.03), "x", *sorted((0.40 * (-1 if side == "L" else 1), 1.4 * (-1 if side == "L" else 1)))))
        else:
            s = -1 if side == "L" else 1
            c.panel(door, side, (s * 0.80, 0.70, 0.6), s * on)
    hood = [(-0.66, 0.90), (0.66, 0.90), (0.63, 1.73), (-0.63, 1.73)]
    if hood_open:
        c.panel(hood, "T", (0, 0.90, 0.90), hood_open, "x")
        engine(1.24, 0.56)
        pipe([(0.45, 1.66, 0.76), (0.42, 1.55, 1.16)], 0.006, STEEL, 0, 6, 1)
    else:
        c.groove("T", hood, r=0.03)
    gate = [(-0.68, 0.52), (0.68, 0.52), (0.66, 0.93), (0.52, 1.345), (-0.52, 1.345), (-0.66, 0.93)]
    c.groove("B", gate, r=0.04)
    mouth(c, rounded(quad(-0.40, 0.40, 0.575, 0.695), 0.012))
    if trim:
        for i in range(5):
            c.line("F", [(-0.398, 0.592 + i * 0.022), (0.398, 0.592 + i * 0.022)], 0.008, 0.012, "MAT_RvPlasticBlack", lift=-0.014)
        c.line("F", rounded(quad(-0.409, 0.409, 0.566, 0.704), 0.018), 0.012, 0.007, CHROME, True)
        for s in (-1, 1):
            c.patch("F", quad(s * 0.52 - 0.105, s * 0.52 + 0.105, 0.572, 0.698), 0.010, 0.05, CHROME, 0.016, 4, 3)
            c.patch("F", quad(s * 0.52 - 0.095, s * 0.52 + 0.095, 0.582, 0.688), 0.018, 0.03, LENS, 0.012, 4, 3)
            c.patch("F", quad(s * 0.666 - 0.030, s * 0.666 + 0.030, 0.580, 0.690), 0.014, 0.04, AMBER, 0.010, 2, 3)
        tail_lamp(c, 0.60, 0.70, 0.155, 0.20, 0.018, 0.16)
        c.plate(False, 0.66, "MU·4387·K", lift=0.012, mount=False)
        c.plate(True, 0.435, "MU·4387·K", y=1.945)
    c.glaze(glass, RUBBER, 0.020, 0.035, gone=[s + "0" for s, d in (("L", left_door), ("R", right_door)) if d is not True])
    c.lips(0.034, 0.016, "MAT_RvPlasticBlack")
    for front in (True, False):
        c.bumper(front, 0.445, 0.785, "MAT_RvPlasticBlack", 0.165, 0.06, 0.50, 0.055, power=6.5)
    for side in "LR":
        whole = (left_door if side == "L" else right_door) is True  # sense porta, el llistó només queda darrere
        c.line(side, [(0.78 if whole else -0.30, 0.545), (-0.80, 0.545)], 0.050, 0.014, "MAT_RvPlasticBlack")
        if (side == "L" and left_door is True) or (side == "R" and right_door is True):
            c.handle(-0.16, 0.80, "flap", "MAT_RvPlasticBlack", side)
            c.mirror(0.60, 0.965, side, "MAT_RvPlasticBlack")
    c.line("T", [(0.52, -1.10), (0.54, 0.10)], 0.014, 0.004, RUBBER)
    c.line("T", [(-0.52, -1.10), (-0.54, 0.10)], 0.014, 0.004, RUBBER)
    if trim:
        c.wipers(2, 0.46)
        a, n = c.on("B", 0.0, 0.985)
        pipe([a - Vector((0, 0.01, 0.04)), a - Vector((0, 0.022, 0)), c.on("B", 0.26, 1.03)[0] - Vector((0, 0.016, 0))], 0.005, IRON, 0.02, 6, 2)
    c.cabin_fit(0.62, seats, seat_y=0.0, rear=-0.80, seat="MAT_RvTweedBrown", rests=True,
                cards=[k for k, d in ((-1, left_door), (1, right_door)) if d is True])
    underbody(c)
    if wheels:
        c.wheels("slots", wide=0.074, **kw)
    c.finish()


def hatch():
    hatch_dress(hatch_spec("MAT_RvCarRed"), flat=(2,), glass=("R1",))


# --- Familiar -----------------------------------------------------------------

def estate():
    """Ranxera carregada: baca amb maletes lligades i portó mig obert."""
    c = Car(
        "MAT_RvCarCream", axles=(1.33, -1.30), wheel=0.300, arch=0.360, floor=0.30,
        width=[(-2.24, 0.735), (-2.12, 0.785), (-1.4, 0.83), (0.4, 0.835), (1.5, 0.81), (2.05, 0.765), (2.20, 0.70)],
        deck=[(-2.24, 0.86), (-2.05, 0.925), (-0.5, 0.925), (0.8, 0.92), (1.15, 0.90), (1.9, 0.835), (2.10, 0.79), (2.20, 0.72)],
        sill=[(-2.24, 0.40), (-1.9, 0.29), (-1.0, 0.235), (1.0, 0.235), (1.8, 0.27), (2.20, 0.36)],
        waist=[(-2.24, 0.66), (0, 0.68), (2.20, 0.60)],
        upper=[(-2.24, 5.0), (0, 4.4), (1.5, 4.6), (2.20, 4.5)], lower=[(0, 3.8)], tuck=0.07, tumble=0.05, crease=0.014,
        nose=(0.08, -0.08), tail=(0.06, 0.05),
        cab=dict(rows=[(0.85, 0.94, -2.17, 0.785), (0.97, 0.80, -2.09, 0.755), (1.18, 0.55, -1.93, 0.700), (1.36, 0.32, -1.79, 0.650)],
                 glass=(0.975, 1.335), n=6.5, bow=0.05, dome=0.065, crown=0.03))
    sides = c.side_windows([(-0.12, 0.030), (-0.98, 0.030)], 0.21, 0.20)
    c.carve(sides, c.screen(0.085), None, 0.035)
    c.groove("L", [(0.74, 0.32), (0.74, 0.94), (0.61, 0.985), (0.15, 1.372), (-0.12, 1.378), (-0.12, 0.32)])
    c.groove("R", [(0.74, 0.32), (0.74, 0.94), (0.61, 0.985), (0.15, 1.372), (-0.12, 1.378), (-0.12, 0.32)])
    for side in "LR":
        c.groove(side, [(-0.12, 0.32), (-0.12, 1.378), (-0.98, 1.378), (-0.98, 0.70), (-0.90, 0.52), (-0.86, 0.32)])
    c.groove("T", [(-0.68, 0.93), (0.68, 0.93), (0.64, 2.05), (-0.64, 2.05)], r=0.03)
    # Portó: el vidre es talla abans perquè la fulla se l'emporti.
    back = c.screen(0.10, 0.03, 0.02)
    boolean(c.shell, prism(rounded(back, 0.04), "y", -2.5, -1.75))
    glass = c.patch("B", grow(back, 0.008), -0.014, 0.004, GLASS, nu=8, nv=5)
    trim = c.line("B", rounded(back, 0.04), 0.016, 0.006, RUBBER, True)
    gate = [(-0.60, 0.62), (0.60, 0.62), (0.61, 0.90), (0.69, 0.97), (0.585, 1.375), (-0.585, 1.375), (-0.69, 0.97), (-0.61, 0.90)]
    hinge, turn_ = (0, -1.80, 1.40), radians(-62)
    c.panel(gate, "B", hinge, turn_, "x", 0.62)
    m = Matrix.Translation(hinge) @ Matrix.Rotation(turn_, 4, "X") @ Matrix.Translation(-Vector(hinge))
    for o in (glass, trim):
        o.matrix_world = m @ o.matrix_world
    for s in (-1, 1):
        pipe([(s * 0.60, -1.90, 1.12), (s * 0.60, -2.42, 1.42)], 0.008, STEEL, 0, 6, 1)
    c.back = None
    c.glaze((), CHROME, 0.016, 0.035)
    mouth(c, rounded(quad(-0.70, 0.70, 0.60, 0.755), 0.03))
    for i in range(4):
        c.line("F", [(-0.44, 0.628 + i * 0.033), (0.44, 0.628 + i * 0.033)], 0.010, 0.014, CHROME, lift=-0.016)
    c.line("F", rounded(quad(-0.708, 0.708, 0.592, 0.763), 0.035), 0.014, 0.009, CHROME, True)
    for s in (-1, 1):
        c.headlamp(s * 0.565, 0.678, 0.074, -0.002, back=0.10)
        c.patch("F", quad(s * 0.56 - 0.07, s * 0.56 + 0.07, 0.515, 0.555), 0.012, 0.03, AMBER, 0.01, 3, 2)
    tail_lamp(c, 0.665, 0.705, 0.075, 0.21, 0.014, 0.18)
    c.lips(0.018, 0.010, CHROME)
    c.bumper(True, 0.455, 0.80, h=0.12, wrap=0.42, riders=(0.36,), power=4.5)
    c.bumper(False, 0.485, 0.80, h=0.12, wrap=0.42, riders=(0.42,), power=4.5)
    c.plate(True, 0.42, "MU·9120·D", y=2.325)
    c.plate(False, 0.555, "MU·9120·D", lift=0.02)
    for side in "LR":
        c.line(side, [(0.90, 0.70), (-0.90, 0.70)], 0.024, 0.010, CHROME)
        c.line(side, [(0.86, 0.30), (-0.86, 0.30)], 0.030, 0.008, CHROME)
        for y in (0.0, -0.86):
            c.handle(y, 0.835, "pull", sides=side)
        c.mirror(0.66, 0.965, side)
    c.wipers(2, 0.48)
    c.cabin_fit(0.66, seat_y=0.10, rear=-0.62)
    cushion((1.30, 0.95, 0.16), (0, -1.52, 0.52), "MAT_RvCarpetGrey", 0, r=0.03, wrinkle=0.003, n=6)
    suitcase(0.62, 0.42, 0.19, (-0.22, -1.72, 0.60), (0, 0, 0.12), "MAT_FnLeather")
    cushion((0.42, 0.34, 0.22), (0.36, -1.60, 0.70), "MAT_RvCanvasOlive", 0.4, (0, 0, 0.4), 0.06, 0.02, 7)
    roof_rack(c)
    underbody(c)
    c.wheels("cap", wide=0.080, flat=(3,))
    c.finish()


def suitcase(w, d, h, loc, rot, mat):
    """Maleta plana amb cantoneres, tanques i nansa cap a -Y."""
    with group(loc, rot):
        cushion((w, d, h), (0, 0, h / 2), mat, 0.05, r=0.03, wrinkle=0.002, n=6)
        for x in (-w * 0.28, w * 0.28):
            box((0.030, d + 0.014, h + 0.016), (x, 0, h / 2), "MAT_FnBookTan", 0.004, segs=1)
            box((0.034, 0.010, 0.040), (x, -d / 2 - 0.009, h * 0.55), "MAT_FnBrass", 0.0)
        pipe([(-0.06, -d / 2 + 0.004, h * 0.6), (-0.055, -d / 2 - 0.035, h * 0.6), (0.055, -d / 2 - 0.035, h * 0.6), (0.06, -d / 2 + 0.004, h * 0.6)], 0.008, "MAT_FnBookTan", 0.02, 6, 3)


def roof_rack(c):
    z = 1.485
    for y in (0.02, -0.60, -1.22):
        for s in (-1, 1):
            foot = c.on("T", s * 0.60, y)[0]
            pipe([foot - Vector((0, 0, 0.012)), (s * 0.615, y, z)], 0.011, STEEL, 0, 8, 1)
        pipe([(-0.615, y, z), (0.615, y, z)], 0.011, STEEL, 0, 8, 1)
    for dz in (0.0, 0.085):
        pipe([(-0.615, 0.0, z + dz), (-0.615, 0.13, z + dz), (0.615, 0.13, z + dz), (0.615, -1.33, z + dz), (-0.615, -1.33, z + dz), (-0.615, 0.0, z + dz)], 0.009, STEEL, 0.05, 8, 3)
    for x in (-0.36, -0.12, 0.12, 0.36):
        pipe([(x, 0.13, z), (x, -1.33, z)], 0.007, STEEL, 0, 6, 1)
    for x, y in ((-0.615, 0.08), (0.615, 0.08), (-0.615, -1.28), (0.615, -1.28), (-0.615, -0.6), (0.615, -0.6)):
        pipe([(x, y, z), (x, y, z + 0.085)], 0.007, STEEL, 0, 6, 1)
    t = z + 0.010
    suitcase(0.74, 0.48, 0.20, (-0.18, -0.24, t), (0, 0, 0.05), "MAT_FnLeather")
    suitcase(0.60, 0.40, 0.17, (0.22, -0.92, t), (0, 0, pi / 2 + 0.04), "MAT_FnBookGreen")
    suitcase(0.56, 0.38, 0.16, (-0.14, -0.27, t + 0.206), (0, 0, -0.14), "MAT_FnLeather")
    cushion((0.62, 0.50, 0.26), (-0.27, -0.92, t + 0.12), "MAT_RvCanvasOlive", 0.35, (0, 0, 0.1), 0.09, 0.02, 9)
    for y, top in ((-0.12, 0.385), (-0.38, 0.385), (-0.80, 0.30), (-1.06, 0.29)):
        pipe([(-0.615, y, z), (-0.56, y + 0.01, t + top * 0.72), (-0.35, y, t + top + 0.01), (0.10, y + 0.01, t + top + 0.005), (0.44, y, t + 0.24), (0.615, y + 0.02, z)], 0.006, "MAT_RvRope", 0.08, 6, 3)


ASSETS = {
    "RV_CarMini60": (made(mini), "Utilitari rodó dels anys seixanta amb el motor al darrere", "terra", ["carrer", "poble", "cotxe", "garatge"]),
    "RV_CarHatch80": (made(hatch), "Compacte de dos volums dels vuitanta amb portó", "terra", ["carrer", "poble", "cotxe", "aparcament"]),
    "RV_CarEstate": (made(estate), "Familiar carregat: baca amb maletes i portó obert", "terra", ["carrer", "carretera", "cotxe", "fugida"]),
}
