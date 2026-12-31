"""La Estación: via, senyals, dresina i tren de rodament comú.

Ample de via ibèric (1,67 m entre cares interiors). La via i els vehicles corren al
llarg de X i ensenyen el costat a -Y. Al mòdul de via z = 0 és el terra i el cap del
carril és a `RAIL_TOP` = 0,42 m. Els vehicles tenen z = 0 a la banda de rodament:
sobre la via es posen a alçada 0,42, i el mòdul de via ho recorda amb l'ancoratge `rail`.
"""
from city_parts import *  # noqa: F401,F403
from mathutils import noise

RAIL_TOP = 0.42
RAIL_Y = 0.87
WHEEL_R = 0.46
BUFFER_Z, BUFFER_Y = 1.02, 0.975
RAILSTEEL, SLEEPER, BALLAST, CAST = "MAT_KcRailSteel", "MAT_KcSleeper", "MAT_KcBallast", "MAT_KcCastIron"
RAIL = ((-0.065, 0.0), (0.065, 0.0), (0.065, 0.014), (0.012, 0.030), (0.010, 0.105), (0.035, 0.118), (0.035, 0.148),
        (0.025, 0.158), (-0.025, 0.158), (-0.035, 0.148), (-0.035, 0.118), (-0.010, 0.105), (-0.012, 0.030), (-0.065, 0.014))


def bx(size, loc, mat, r=0.008, rot=(0, 0, 0)):
    return box(size, loc, mat, r, rot, 1)


def axis_x(r, length, loc, mat, segs=12):
    return cyl(r, length, loc, mat, (0, pi / 2, 0), segs)


def axis_y(r, length, loc, mat, segs=12):
    return cyl(r, length, loc, mat, (pi / 2, 0, 0), segs)


# --- Tren de rodament ----------------------------------------------------------

def _wheels(x, r=WHEEL_R, segs=20):
    k = r / WHEEL_R
    prof = [(0, -0.05), (0.13 * k, -0.05), (0.38 * k, -0.02), (r + 0.028, -0.058), (r + 0.026, -0.044), (r, -0.036), (r - 0.004, 0.065),
            (0.39 * k, 0.065), (0.37 * k, 0.015), (0.14 * k, 0.03), (0.11 * k, 0.075), (0, 0.075)]
    for s in (-1, 1):
        turn(prof, RAILSTEEL, (x, s * 0.875, r), (-s * pi / 2, 0, 0), segs, 30)
    axis_y(0.07, 1.7, (x, 0, r), CAST, 8)


def _axlebox(x, y, top, r=WHEEL_R):
    """Caixa de greix, ballesta i guardes, penjades del bastidor."""
    s = 1 if y > 0 else -1
    bx((0.26, 0.17, 0.27), (x, y, r), CAST, 0.02)
    axis_y(0.085, 0.05, (x, y + s * 0.10, r), CAST, 10)
    o = abs(y)
    n = 8
    arc = [(x + 0.52 * t, top - 0.05 - 0.16 * (1 - t * t)) for t in [2 * i / n - 1 for i in range(n + 1)]]
    low = [(x + 0.40 * t, top - 0.12 - 0.155 * (1 - t * t)) for t in [1 - 2 * i / n for i in range(n + 1)]]
    face = "n" if s > 0 else "s"
    add(flat(face, arc + low, o - 0.045, o + 0.045, CAST, "Ballesta"))
    bx((0.10, 0.12, 0.10), (x, y, r + 0.17), CAST, 0.0)
    for d in (-1, 1):
        bar((x + d * 0.17, y - s * 0.02, r - 0.12), (x + d * 0.30, y - s * 0.02, top + 0.03), 0.07, 0.022, CAST, 0.0)
        bx((0.05, 0.13, 0.12), (x + d * 0.52, y, top - 0.04), CAST, 0.0)


def _buffer(x, y, s, z=BUFFER_Z):
    prof = [(0, 0), (0.16, 0), (0.16, 0.03), (0.10, 0.04), (0.10, 0.24), (0.07, 0.25), (0.07, 0.40), (0.21, 0.42), (0.225, 0.45), (0.12, 0.475), (0, 0.48)]
    turn(prof, CAST, (x, y, z), (0, s * pi / 2, 0), 16, 35)


def _coupling(x, s, z=BUFFER_Z):
    """Ganxo, tensor i mànega de fre."""
    bx((0.05, 0.26, 0.26), (x + s * 0.02, 0, z), CAST, 0.01)
    pipe([(x, 0, z), (x + s * 0.28, 0, z), (x + s * 0.34, 0, z + 0.08), (x + s * 0.26, 0, z + 0.12)], 0.028, CAST, 0.05, 6)
    for i, a in enumerate((0.0, 0.0)):
        for y in (-0.05, 0.05):
            bar((x + s * (0.22 + a), y, z - 0.02 - i * 0.24), (x + s * (0.24 - a * 0.6), y, z - 0.26 - i * 0.22), 0.025, 0.02, CAST, 0.0)
    axis_y(0.016, 0.15, (x + s * 0.22, 0, z - 0.005), CAST, 6)
    axis_y(0.03, 0.14, (x + s * 0.23, 0, z - 0.26), CAST, 6)
    axis_y(0.016, 0.15, (x + s * 0.24, 0, z - 0.48), CAST, 6)
    pipe([(x, 0.38, z - 0.08), (x + s * 0.14, 0.38, z - 0.10), (x + s * 0.17, 0.36, z - 0.34), (x + s * 0.06, 0.32, z - 0.52)], 0.024, "MAT_Rubber", 0.1, 6)


def _underframe(length, axles, top=1.12, width=2.36, springs=True):
    """Bastidor: longerons en U, testeres, topalls, enganxalls i timoneria de fre."""
    h = 0.26
    for s in (-1, 1):
        y = s * width / 2
        bx((length - 0.24, 0.035, h), (0, y, top - h / 2), CAST, 0.0)
        for z in (top - 0.018, top - h + 0.014):
            bx((length - 0.24, 0.11, 0.030), (0, y - s * 0.04, z), CAST, 0.0)
        bx((length - 0.3, 0.06, 0.16), (0, s * 0.32, top - 0.12), CAST, 0.0)
        bx((0.13, width + 0.28, 0.34), (s * (length / 2 - 0.065), 0, top - 0.14), "MAT_KcMetalRed", 0.015)
        for y in (-BUFFER_Y, BUFFER_Y):
            _buffer(s * length / 2, y, s)
        _coupling(s * length / 2, s)
    if springs:
        for x in axles:
            _wheels(x)
            for s in (-1, 1):
                _axlebox(x, s * (width / 2 - 0.02), top - h + 0.01)
                for d in (-1, 1):
                    bx((0.05, 0.11, 0.30), (x + d * (WHEEL_R + 0.045), s * 0.875, 0.50), CAST, 0.01)
                    bar((x + d * (WHEEL_R + 0.05), s * 0.875, 0.60), (x + d * (WHEEL_R + 0.05), s * 0.875, top - 0.1), 0.03, 0.03, CAST, 0.0)
        axis_x(0.13, 0.75, (0.25, 0.35, top - 0.48), CAST, 14)
        for x in (0.0, 0.5):
            bx((0.04, 0.05, 0.4), (x, 0.35, top - 0.28), CAST, 0.0)
        axis_y(0.03, 0.72, (0.12, 0, top - 0.17), CAST, 8)
        bar((0.12, -0.06, top - 0.17), (0.12, -0.06, 0.53), 0.06, 0.025, CAST, 0.0)
        axis_x(0.022, abs(axles[-1] - axles[0]) - 1.1, (0, -0.06, 0.55), RUST, 6)
        for d in (-1, 1):
            bar((0.12, -0.06, 0.72), (d * (abs(axles[0]) - WHEEL_R - 0.1), 0.0, 0.46), 0.04, 0.02, RUST, 0.0)


def _steps_iron(x, y, z_top, count=2):
    """Estrep de pletina penjat del costat."""
    s = 1 if y > 0 else -1
    for d in (-0.18, 0.18):
        bar((x + d, y, z_top), (x + d, y + s * 0.02, z_top - 0.30 * count - 0.02), 0.035, 0.012, CAST, 0.0)
    for i in range(count):
        bx((0.42, 0.20, 0.022), (x, y + s * 0.09, z_top - 0.30 * (i + 1)), CAST, 0.0)


# --- Via ---------------------------------------------------------------------

def _straight(s):
    return Vector((s, 0, 0)), 0.0


def _bend(radius):
    def at(s):
        a = s / radius
        return Vector((radius * sin(a), radius * (1 - cos(a)), 0)), a
    return at


def _track(path, s0, s1, seed=0, sleepers=None):
    """Balast, travesses, plaques i carrils seguint `path(s)`: (punt, angle)."""
    length = s1 - s0
    n, bm = max(6, round(length / 0.3)), bmesh.new()
    prof = [(-2.0, -0.03), (-1.72, 0.07), (-1.45, 0.20), (-1.1, 0.215), (-0.6, 0.205), (-0.2, 0.215), (0.2, 0.21),
            (0.6, 0.205), (1.1, 0.215), (1.45, 0.20), (1.72, 0.07), (2.0, -0.03)]

    def off(s, y, z=0.0):
        q, a = path(s)
        return q + Vector((-sin(a) * y, cos(a) * y, z))
    rows = []
    for i in range(n + 1):
        s = s0 + length * i / n
        edge = min(i, n - i) > 0
        rows.append([bm.verts.new(off(s, y + (0.05 * noise.noise(Vector((s * 2, y, seed))) if edge else 0),
                                      z + (0.035 * noise.noise(Vector((s * 3.1, y * 2.7, seed))) if edge and z > 0 else 0))) for y, z in prof])
    for a, b in zip(rows, rows[1:]):
        for j in range(len(prof) - 1):
            bm.faces.new((a[j], b[j], b[j + 1], a[j + 1]))
    for row in (rows[0], rows[-1]):
        bm.faces.new(row)
    bm.faces.new([r[0] for r in rows] + [r[-1] for r in reversed(rows)])
    obj = new_object(bm, "Balast", BALLAST)
    L._shade(obj, 50.0)
    add(obj)
    rng = Random(seed + 5)
    count = sleepers or round(length / 0.6)
    for i in range(count):
        s = s0 + length * (i + 0.5) / count
        q, a = path(s)
        skew = rng.uniform(-0.02, 0.02)
        with group((q.x, q.y, 0), (0, 0, a + skew)):
            bx((0.24, 2.6 + rng.uniform(-0.05, 0.05), 0.16), (0, 0, 0.18 + rng.uniform(-0.004, 0.0)), SLEEPER, 0.014)
            for y in (-RAIL_Y, RAIL_Y):
                bx((0.17, 0.30, 0.014), (0, y, 0.257), CAST, 0.0)
                for t in (-1, 1):
                    bx((0.045, 0.045, 0.028), (t * 0.045, y + t * 0.095, 0.274), CAST, 0.0)
    m = 1 if path is _straight else max(4, round(length / 0.5))
    for y in (-RAIL_Y, RAIL_Y):
        rings = []
        for i in range(m + 1):
            s = s0 + length * i / m
            rings.append([off(s, y + a, 0.2625 + b) for a, b in RAIL])
        obj = loft(rings, "Carril", RAILSTEEL)
        L._shade(obj, 30.0)
        add(obj)
    for i in range(round(length * 9)):
        s = rng.uniform(s0 + 0.1, s1 - 0.1)
        y = rng.choice((-1, 1)) * rng.uniform(1.35, 1.95)
        w = rng.uniform(0.05, 0.11)
        add(chunk(rng, (w, w, w * 0.7), BALLAST, off(s, y, max(0.02, 0.22 - max(0.0, abs(y) - 1.4) * 0.38) + 0.01)))


@asset("KC_ViaRecta", "Tram de via recta de 6 m", "infra", "estacion", prop=True, budget=4500)
def via_recta():
    """Mòdul: s'encadena cada 6 m al llarg de X. Origen al centre de la caixa de la via."""
    _track(_straight, -3.0, 3.0, 1)
    solid((6.0, 2.9, 0.2), (0, 0, 0.1))
    anchor("rail", (0, 0, RAIL_TOP))


@asset("KC_ViaCurva", "Tram de via corba (15 graus, radi 24 m)", "infra", "estacion", prop=True, budget=5500)
def via_corba():
    """Mòdul: comença a l'origen cap a +X i acaba a (6,21, 0,82) girat 15 graus cap a +Y."""
    radius, length = 24.0, 24.0 * pi / 12
    path = _bend(radius)
    _track(path, 0.0, length, 2)
    for i in range(3):
        q, a = path(length * (i + 0.5) / 3)
        solid((length / 3 - 0.02, 2.8, 0.2), (q.x, q.y, 0.1), round(a * 180 / pi, 2))
    q, a = path(length)
    anchor("rail", (q.x, q.y, RAIL_TOP), round(a * 180 / pi, 2))


@asset("KC_TopeVia", "Final de via amb topera", "infra", "estacion", prop=True, budget=6000)
def tope_via():
    """El tram fa 3 m (x de -1,5 a 1,5); la via hi arriba per -X."""
    _track(_straight, -1.5, 1.5, 3)
    for y in (-RAIL_Y, RAIL_Y):
        pipe([(-0.55, y, 0.36), (0.25, y, 1.18), (0.62, y, 1.18)], 0.05, RAILSTEEL, 0.25, 8)
        bar((0.50, y, 1.16), (1.35, y, 0.36), 0.09, 0.09, RAILSTEEL, 0.01)
        bar((0.42, y, 0.40), (0.42, y, 1.14), 0.08, 0.08, RAILSTEEL, 0.01)
    bx((0.20, 2.5, 0.34), (0.42, 0, 1.27), "MAT_KcSignRed", 0.02)
    for y in (-0.8, 0.0, 0.8):
        bx((0.205, 0.20, 0.345), (0.42, y, 1.27), "MAT_KcSignWhite", 0.02)
    for y in (-BUFFER_Y, BUFFER_Y):
        _buffer(0.32, y, -1, 1.27)
    bx((0.35, 2.9, 0.42), (1.32, 0, 0.21), CONCRETE, 0.03)
    solid((0.95, 2.6, 1.45), (0.55, 0, 0.72))
    solid((3.0, 2.8, 0.2), (0, 0, 0.1))
    anchor("rail", (-1.5, 0, RAIL_TOP))


@asset("KC_Dresina", "Dresina de palanca", "vehicle", "estacion", prop=True, budget=4500)
def dresina():
    r = 0.26
    for x in (-0.68, 0.68):
        _wheels(x, r, 16)
        for y in (-0.6, 0.6):
            bx((0.18, 0.10, 0.16), (x, y, r + 0.02), CAST, 0.012)
    for y in (-0.6, 0.6):
        bx((2.1, 0.11, 0.14), (0, y, 0.46), TIMBER, 0.012)
    for i in range(13):
        if i == 9:
            continue
        bx((0.152, 1.72 + 0.04 * sin(i * 2.3), 0.04), (-0.98 + i * 0.163, 0.01 * sin(i), 0.552), "MAT_KcPlanksGrey", 0.006)
    for y in (-0.22, 0.22):
        for d in (-1, 1):
            bar((d * 0.38, y, 0.57), (0.0, y, 1.30), 0.06, 0.035, "MAT_KcPaint", 0.004)
        bar((-0.23, y, 0.86), (0.23, y, 0.86), 0.04, 0.03, "MAT_KcPaint", 0.003)
    axis_y(0.035, 0.56, (0, 0, 1.29), CAST, 10)
    a, b_ = Vector((-1.02, 0, 1.08)), Vector((1.02, 0, 1.50))
    bar(a, b_, 0.05, 0.07, "MAT_KcPaint", 0.008)
    for q in (a, b_):
        axis_y(0.022, 1.0, q, TIMBER, 8)
    pipe([(0.42, 0, 1.36), (0.46, 0, 0.8), (0.30, 0, 0.45), (0.12, 0, 0.32)], 0.02, CAST, 0.08, 6)
    ring(0.17, 0.025, (0.12, 0, 0.32), CAST, (pi / 2, 0, 0), 16, 6)
    pipe([(-0.80, -0.5, 0.56), (-0.80, -0.5, 1.05)], 0.018, CAST)
    ring(0.10, 0.012, (-0.80, -0.5, 1.05), CAST, (0, 0, 0), 14, 5)
    axis_x(0.009, 0.2, (-0.80, -0.5, 1.05), CAST, 6)
    axis_y(0.009, 0.2, (-0.80, -0.5, 1.05), CAST, 6)
    bx((0.32, 0.24, 0.22), (0.76, 0.52, 0.68), "MAT_KcPlanks", 0.01)
    solid((2.1, 1.7, 0.36), (0, 0, 0.40))
    solid((0.5, 0.5, 0.75), (0, 0, 0.95))


@asset("KC_SenalLuminosa", "Senyal lluminós de via", "infra", "estacion", prop=True, budget=4500)
def senal_luminosa():
    black = "MAT_KcMetalBlack"
    bx((0.62, 0.62, 0.36), (0, 0, 0.16), CONCRETE, 0.03)
    bx((0.34, 0.34, 0.03), (0, 0, 0.355), CAST, 0.004)
    turn([(0, 0.35), (0.095, 0.35), (0.095, 0.55), (0.075, 0.62), (0.062, 5.0), (0, 5.04)], "MAT_KcMetalGrey", segs=14)
    f("s", 0, 0.13, 4.28, 0.50, 0.12, 1.22, black, 0.03)
    n = 20
    pts = [(0.36 * cos(tau * i / n), 4.28 + 0.36 * sin(tau * i / n) + (0.38 if 0 < i < n / 2 else -0.38 if i > n / 2 else 0)) for i in range(n)]
    add(flat("s", pts, 0.05, 0.075, black, "Pantalla"))
    for z, mat, on in ((4.66, "MAT_KcMetalGrey", False), (4.28, "MAT_CarAmber", False), (3.90, "MAT_KcSignalRed", True)):
        cyl(0.115, 0.03, (0, -0.20, z), "MAT_CarLens" if mat == "MAT_KcMetalGrey" else mat, (pi / 2, 0, 0), 16)
        rows = []
        for y, r in ((-0.185, 0.14), (-0.42, 0.13)):
            rows.append([(r * sin(t), y, z + r * cos(t)) for t in [-2.0 + 4.0 * i / 12 for i in range(13)]])
        ringed = [a + [(p[0] * 0.92, p[1], z + (p[2] - z) * 0.92) for p in reversed(a)] for a in rows]
        add(loft(ringed, "Visera", black))
        if on:
            anchor("light", (0, -0.45, z))
    f("s", 0, 0.09, 2.55, 0.34, 0.03, 0.46, "MAT_KcSignWhite", 0.006)
    text("E 4", (0, -0.107, 2.47), 0.16, black, 0.008, res=1)
    f("s", 0, 0.074, 2.55, 0.10, 0.04, 0.30, RUST, 0.0)
    ladder("n", 0.0, 0.05, 0.4, 4.7, 0.36, "MAT_KcMetalGrey")
    bx((0.42, 0.30, 0.62), (0.62, 0.05, 0.56), "MAT_KcPaint", 0.015)
    bx((0.46, 0.34, 0.04), (0.62, 0.05, 0.89), "MAT_KcPaint", 0.008)
    bx((0.36, 0.24, 0.26), (0.62, 0.05, 0.13), CONCRETE, 0.01)
    pipe([(0.42, 0.05, 0.6), (0.22, 0.05, 0.62), (0.08, 0.05, 0.9), (0.075, 0.03, 1.5)], 0.02, "MAT_Rubber", 0.1, 6)
    solid((0.62, 0.62, 0.34), (0, 0, 0.17))
    solid((0.18, 0.18, 4.6), (0, 0, 2.65))
    solid((0.42, 0.30, 0.9), (0.62, 0.05, 0.45))
