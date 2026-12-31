"""Controls, barricades i campaments de les faccions armades."""
from city_parts import *  # noqa: F401,F403

SACK, GREY, OLIVE = "MAT_KcSandbag", "MAT_KcMetalGrey", "MAT_KcTarpGreen"
PLANK, WIRE = "MAT_KcPlanksGrey", "MAT_KcCorrugatedRust"


def sack(rng, loc, yaw=0.0, size=(0.56, 0.32, 0.17), mat=SACK):
    """Sac terrer: panxut, aixafat pel de sobre i amb les orelles cosides. ~70 triangles."""
    sx, sy, sz = (s * rng.uniform(0.93, 1.07) for s in size)
    rings, n = [], 8
    sag = rng.uniform(-0.012, 0.012)
    skew = rng.uniform(-0.025, 0.025)
    for t, k, kz in ((-0.5, 0.80, 0.30), (-0.43, 0.95, 0.80), (0.04, 1.03, 1.04), (0.42, 0.95, 0.82), (0.5, 0.80, 0.30)):
        ring_ = []
        for j in range(n):
            a = tau * (j + 0.5) / n
            # Superel·lipse: pla on reposa i rodó als costats
            c, s = cos(a), sin(a)
            y = abs(c) ** 0.75 * (1 if c > 0 else -1) * sy / 2 * k
            z = abs(s) ** 0.62 * (1 if s > 0 else -1) * sz / 2 * kz
            ring_.append((t * sx, y + skew * t * 2 + rng.uniform(-0.006, 0.006), z + sag * (1 - 4 * t * t) + rng.uniform(-0.004, 0.004)))
        rings.append(ring_)
    obj = add(loft(rings, "Sac", mat))
    L._shade(obj, 62.0)
    obj.location, obj.rotation_euler = loc, (rng.uniform(-0.05, 0.05), rng.uniform(-0.05, 0.05), yaw)
    return obj


def sack_row(rng, path, rows, z0=0.0, step=0.50, lift=0.146, shrink=0.0, size=(0.56, 0.32, 0.17)):
    """Filades a trencajunts que segueixen `path(t)` (t en metres) -> (x, y, gir)."""
    length = path.length
    for r in range(rows):
        a = shrink * r + (step / 2 if r % 2 else 0.0)
        n = int((length - 2 * a) / step + 0.01)
        a = (length - (n - 1) * step) / 2
        for i in range(n):
            x, y, yaw = path(a + i * step)
            sack(rng, (x + rng.uniform(-.012, .012), y + rng.uniform(-.018, .018), z0 + size[2] / 2 + r * lift), yaw + rng.uniform(-0.06, 0.06), size)


class Line:
    def __init__(self, a, b):
        self.a, self.b = Vector((*a, 0)), Vector((*b, 0))
        self.length = (self.b - self.a).length
        d = self.b - self.a
        self.yaw = __import__("math").atan2(d.y, d.x)

    def __call__(self, t):
        q = self.a.lerp(self.b, t / self.length)
        return q.x, q.y, self.yaw


class Arc:
    def __init__(self, c, r, a0, a1):
        self.c, self.r, self.a0, self.a1 = c, r, a0, a1
        self.length = r * abs(a1 - a0)

    def __call__(self, t):
        a = self.a0 + (self.a1 - self.a0) * t / self.length
        return self.c[0] + self.r * cos(a), self.c[1] + self.r * sin(a), a + pi / 2


@asset("KC_MilSacsRecte", "Parapet de sacs recte", "modul", "militar", prop=True, budget=4000)
def sacs_recte():
    rng = Random(1)
    sack_row(rng, Line((-1.5, 0.16), (1.5, 0.16)), 7, shrink=0.04)
    sack_row(rng, Line((-1.5, -0.17), (1.5, -0.17)), 1)
    sack_row(rng, Line((-0.2, -0.17), (1.3, -0.17)), 1, 0.146)
    for i in range(3):
        sack(rng, (-0.9 + i * 0.85, 0.16, 1.115), rng.uniform(-0.5, 0.5))
    sack(rng, (1.05, -0.62, 0.075), 0.7)
    solid((3.0, 0.36, 1.05), (0, 0.16, 0.525))
    solid((2.9, 0.34, 0.17), (0, -0.17, 0.085))
    solid((1.5, 0.34, 0.32), (0.55, -0.17, 0.16))


@asset("KC_MilSacsCorba", "Parapet de sacs en angle", "modul", "militar", prop=True, budget=4500)
def sacs_corba():
    """Quart de volta de radi 2 m: enllaça dos trams rectes (davant i costat de ponent)."""
    rng = Random(2)
    sack_row(rng, Arc((2.0, 2.0), 1.84, pi, pi * 1.5), 7)
    sack_row(rng, Arc((2.0, 2.0), 2.17, pi * 1.04, pi * 1.46), 2)
    for i in range(3):
        x, y, yaw = Arc((2.0, 2.0), 1.84, pi, pi * 1.5)(0.6 + i * 0.8)
        sack(rng, (x, y, 1.115), yaw + 0.3)
    for i in range(6):
        a = pi + pi / 2 * (i + 0.5) / 6
        solid((0.55, 0.40, 1.05), (2 + 1.88 * cos(a), 2 + 1.88 * sin(a), 0.525), (a + pi / 2) * 180 / pi % 180)


@asset("KC_MilNiu", "Niu de metralladora", "infra", "militar", prop=True, budget=10000)
def niu():
    rng = Random(3)
    c, r = (0.0, 0.9), 1.55
    # Paret en ferradura, oberta pel darrere, amb la tronera al davant
    for row in range(7):
        a0, a1 = -pi * 0.5 - pi * 0.76, -pi * 0.5 + pi * 0.76
        arc = Arc(c, r, a0, a1)
        n = int(arc.length / 0.52)
        off = 0.26 if row % 2 else 0.0
        for i in range(n):
            t = 0.28 + off + i * 0.52
            if t > arc.length - 0.1:
                continue
            x, y, yaw = arc(t)
            if row in (4, 5) and abs(x) < 0.62 and y < c[1]:
                continue
            sack(rng, (x, y, 0.085 + row * 0.145), yaw + rng.uniform(-.06, .06))
    for i in range(5):
        x, y, yaw = Arc(c, r + 0.33, -pi * 0.8, -pi * 0.2)(0.3 + i * 0.78)
        sack(rng, (x, y, 0.085), yaw)
    box((1.75, 0.36, 0.045), (0, -0.60, 0.872), PLANK, 0.008)
    # Coberta de taulons i xapa sobre quatre pals
    for x, y, h in ((-1.15, 0.05, 2.02), (1.15, 0.05, 2.05), (-1.2, 1.75, 1.88), (1.2, 1.75, 1.9)):
        box((0.10, 0.10, h), (x, y, h / 2), TIMBER, 0.012, (0, rng.uniform(-.015, .015), 0))
    for x in (-1.17, 1.17):
        add(bar3((x, -0.35, 2.09), (x, 2.05, 1.90), 0.09, 0.11, TIMBER, 0.01))
    for i in range(3):
        corrugated(0.98, 2.55, (-0.93 + i * 0.93, 0.85, 2.082 + 0.012 * (i % 2)), WIRE if i == 1 else "MAT_KcCorrugatedZinc", (-pi / 2 - 0.079, 0, 0.015 * (i - 1)), 0.12, 0.012, seed=i, bend=0.02)
    for x, y in ((-0.7, 0.3), (0.5, 1.4), (0.9, 0.2)):
        sack(rng, (x, y, 2.168 - (y - 0.85) * 0.079), rng.random() * 3)
    # Caixes de munició i seient
    for i, (x, y, z) in enumerate(((0.75, 1.0, 0.13), (0.78, 1.02, 0.39), (-0.75, 1.2, 0.13))):
        box((0.50, 0.30, 0.25), (x, y, z), PAINT, 0.012, (0, 0, 0.1 * i))
        box((0.52, 0.32, 0.03), (x, y, z + 0.105), PAINT, 0.006, (0, 0, 0.1 * i))
    for i in range(12):
        a = -pi * 0.5 + (i - 5.5) * pi * 1.42 / 11
        # Al davant, més baixa: per la tronera s'hi ha de poder veure i disparar
        h = 0.64 if abs(cos(a)) < 0.35 else 1.02
        solid((0.64, 0.34, h), (c[0] + r * cos(a), c[1] + r * sin(a), h / 2), (a + pi / 2) * 180 / pi % 180)
    solid((2.9, 2.5, 0.12), (0, 0.85, 2.06))
    anchor("npc", (0, 0.35, 0))


@asset("KC_MilErico", "Eriçó txec", "infra", "militar", prop=True, budget=1500)
def erico():
    c = Vector((0, 0, 0.60))
    for i in range(3):
        a = i * tau / 3 + 0.2
        d = Vector((cos(a) * 0.816, sin(a) * 0.816, 0.577))
        side = d.cross(Vector((0, 0, 1))).normalized()
        up = d.cross(side)
        p0, p1 = c - d * 1.04, c + d * (1.0 - 0.06 * i)
        # Dos perfils en L acarats per fer una biga en creu
        for u, v, w, t in ((0.0, 0.055, 0.13, 0.014), (0.062, 0.0, 0.014, 0.11), (0.0, -0.055, 0.13, 0.014)):
            q = side * u + up * v + side * 0.045 * (i - 1)
            obj = add(bar3(p0 + q, p1 + q, w, t, RUST, 0.003))
            m = Matrix((side, up, d)).transposed()
            obj.rotation_mode = "QUATERNION"
            obj.rotation_quaternion = m.to_quaternion()
    for s in (-1, 1):
        box((0.30, 0.02, 0.30), (0, s * 0.085, 0.60), "MAT_KcCastIron", 0.006, (0.3 * s, 0.6, 0.2))
    furn_settle()
    solid((1.1, 1.1, 1.0), (0, 0, 0.5))


def furn_settle():
    import furn_lib
    bpy.context.view_layer.update()
    low = min((o.matrix_world @ v.co).z for o in P for v in o.data.vertices)
    for o in P:
        o.matrix_world = Matrix.Translation((0, 0, 0.0 - low - 0.02)) @ o.matrix_world


@asset("KC_MilJersey", "Barrera de formigó", "infra", "militar", prop=True, budget=1500)
def jersey():
    prof = [(-0.30, 0), (0.30, 0), (0.30, 0.09), (0.155, 0.33), (0.085, 0.80), (0.075, 0.84), (-0.075, 0.84), (-0.085, 0.80), (-0.155, 0.33), (-0.30, 0.09)]
    n = 6
    rings = []
    for i in range(n + 1):
        x = -1.24 + 2.48 * i / n
        rings.append([(x + 0.012 * sin(k * 2.1 + i), y, z) for k, (y, z) in enumerate(prof)])
    obj = add(loft(rings, "Barrera", CONCRETE))
    import kit_lib
    kit_lib._fast_bevel(obj, 0.018, 1)
    L._shade(obj, 32)
    for s in (-1, 1):
        for x in (-0.72, 0.72):
            box((0.42, 0.10, 0.085), (x, s * 0.262, 0.045), DARK, 0.0)
    for x in (-0.6, 0.6):
        pipe([(x - 0.09, 0, 0.83), (x - 0.09, 0, 0.90), (x + 0.09, 0, 0.90), (x + 0.09, 0, 0.83)], 0.011, RUST, 0.03, 6, 2)
    for s in (-1, 1):
        for z in (0.25, 0.62):
            pipe([(s * 1.235, -0.05, z), (s * 1.30, -0.05, z), (s * 1.30, 0.05, z), (s * 1.235, 0.05, z)], 0.012, RUST, 0.03, 6, 2)
    # Franges d'avís gastades sobre la cara inclinada
    for s in (-1, 1):
        for i in range(5):
            x = -0.98 + i * 0.49
            quad = [(x - 0.10, 0.42), (x + 0.08, 0.42), (x + 0.16, 0.72), (x - 0.02, 0.72)]
            y = lambda z: (0.155 - (z - 0.33) / 0.47 * 0.070)
            add(loft([[(xx, s * (y(zz) + d), zz) for xx, zz in quad] for d in (-0.01, 0.0035)], "Franja", "MAT_KcSignRed"))
    # Cantell escantellat amb l'armadura a la vista
    rng = Random(4)
    for i in range(4):
        s = rng.uniform(0.07, 0.14)
        add(chunk(rng, (s, s, s * 0.6), CONCRETE, (1.0 + rng.uniform(-.2, .3), -0.42 + rng.uniform(-.1, .1), s * 0.22)))
    pipe([(1.18, -0.07, 0.80), (1.28, -0.10, 0.86), (1.33, -0.12, 0.80)], 0.007, RUST, 0.05, 5, 2)
    solid((2.5, 0.60, 0.30), (0, 0, 0.15))
    solid((2.5, 0.26, 0.86), (0, 0, 0.43))


@asset("KC_MilFilat", "Filat d'arç", "modul", "militar", prop=True, budget=5000)
def filat():
    """Tram de 4 m: dues espirals a terra, una a sobre i piquetes."""
    rng = Random(6)
    for cy, cz, r, turns, ph in ((-0.36, 0.40, 0.40, 12, 0.0), (0.36, 0.40, 0.40, 12, 1.0), (0.0, 0.98, 0.37, 11, 2.0)):
        pts, m = [], turns * 10
        for i in range(m + 1):
            t = i / m
            a = ph + t * turns * tau
            rr = r * (1 + 0.06 * sin(t * 23 + ph))
            pts.append((-1.98 + 3.96 * t + 0.03 * sin(a), cy + rr * cos(a), max(0.012, cz + rr * sin(a))))
        pipe(pts, 0.006, WIRE, 0, 3, 1)
        for i in range(2, m, 7):
            q = Vector(pts[i])
            d = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-1, 1))).normalized() * 0.045
            add(bar3(q - d, q + d, 0.006, 0.006, WIRE, 0.0))
    for x in (-1.5, 0.0, 1.5):
        pipe([(x, 0, 0), (x + rng.uniform(-.05, .05), 0, 1.42)], 0.016, RUST, 0, 6, 1)
        for z in (0.45, 0.9, 1.32):
            ring(0.035, 0.006, (x + 0.04, 0, z), RUST, (pi / 2, 0, 0), 6, 3)
    for z in (0.78, 1.33):
        cable((-1.99, 0, z), (1.99, 0, z), 0.03, 0.005, WIRE, 6)
    solid((4.0, 1.3, 1.3), (0, 0, 0.65))


@asset("KC_MilBarrera", "Barrera de control abatible", "infra", "militar", prop=True, budget=3000)
def barrera():
    # Peu amb frontissa a l'esquerra i forqueta a la dreta; pas de 4 m
    box((0.55, 0.55, 0.14), (-2.35, 0, 0.07), CONCRETE, 0.02)
    for s in (-1, 1):
        box((0.10, 0.05, 1.02), (-2.35, s * 0.11, 0.62), GREY, 0.008)
    cyl(0.03, 0.34, (-2.35, 0, 1.02), STEEL, (pi / 2, 0, 0), 12)
    box((0.42, 0.42, 0.12), (2.25, 0, 0.06), CONCRETE, 0.02)
    box((0.08, 0.08, 0.90), (2.25, 0, 0.55), GREY, 0.008)
    pipe([(2.25, -0.09, 1.16), (2.25, -0.07, 0.985), (2.25, 0.07, 0.985), (2.25, 0.09, 1.16)], 0.014, GREY, 0.05, 6, 3)
    # Perxa: trams blancs i vermells, amb una mica de panxa
    n = 10
    xs = [-3.05 + 5.55 * i / n for i in range(n + 1)]
    z = lambda x: 1.04 - 0.018 * sin(pi * (x + 2.35) / 4.6) if x > -2.35 else 1.04
    for i in range(n):
        r = 0.05 - 0.0016 * i
        obj = add(tube([(xs[i], 0, z(xs[i])), (xs[i + 1], 0, z(xs[i + 1]))], r, "MAT_KcSignRed" if i % 2 else "MAT_KcSignWhite", 1, 12))
    box((0.34, 0.24, 0.40), (-2.98, 0, 0.93), "MAT_KcCastIron", 0.02)
    box((0.16, 0.26, 0.10), (-2.98, 0, 1.18), GREY, 0.01)
    # Disc d'aturada penjat del mig de la perxa
    for x in (-0.12, 0.12):
        pipe([(x, 0, 1.0), (x, 0, 0.86)], 0.006, IRON, 0, 5, 1)
    cyl(0.255, 0.012, (0, 0, 0.65), GREY, (pi / 2, 0, 0), 8, 0.0)
    cyl(0.245, 0.016, (0, -0.004, 0.65), "MAT_KcSignRed", (pi / 2, 0, 0), 8, 0.0)
    text("ALTO", (0, -0.0145, 0.585), 0.13, "MAT_KcSignWhite", 0.006, squeeze=0.9)
    pipe([(2.25, 0.0, 0.99), (2.42, 0.02, 0.8), (2.38, 0.0, 0.55), (2.29, 0, 0.62)], 0.006, IRON, 0.05, 5, 2)
    solid((0.75, 0.5, 1.2), (-2.6, 0, 0.6))
    solid((0.42, 0.42, 1.1), (2.25, 0, 0.55))
    solid((4.3, 0.14, 0.5), (0, 0, 0.85))


@asset("KC_MilGarita", "Garita de control", "edifici", "militar", budget=8000)
def garita():
    x0, x1, y0, y1, h = -1.35, 1.35, -1.25, 1.25, 2.72
    for face, holes in (("s", [(-0.05, 1.62, 1.9, 1.0)]), ("e", [(-0.1, 1.62, 1.5, 1.0)]), ("w", [(0.35, 1.08, 0.86, 2.12)]), ("n", [(0.0, 1.85, 1.0, 0.6)])):
        u0, u1 = (x0, x1) if face in "sn" else (y0 + 0.14, y1 - 0.14)
        o = 1.25 if face in "sn" else 1.35
        add(wall(face, u0, u1, 0.0, h, o - 0.14, o, "MAT_KcConcretePale", holes, bevel=0.012))
        for u, z, w, hh in holes:
            if face == "w":
                continue
            window(P, face, u, z, w, hh, o - 0.09, "MAT_CarGlass", GREY, 2 if w > 1.2 else 1, 1, None, 0.0, bar=0.05)
            f(face, u, o + 0.03, z - hh / 2 - 0.035, w + 0.14, 0.16, 0.07, CONCRETE, 0.01)
    # Franja pintada i sòcol
    for face, runs in (("s", ((x0, x1),)), ("n", ((x0, x1),)), ("e", ((y0, y1),)), ("w", ((y0, -0.09), (0.79, y1)))):
        o = 1.25 if face in "sn" else 1.35
        for a, b in runs:
            f(face, (a + b) / 2, o, 0.90, b - a + (0.012 if face in "sn" else -0.002), 0.024, 0.14, "MAT_KcSignRed", 0.0)
            f(face, (a + b) / 2, o, 0.14, b - a + (0.06 if face in "sn" else -0.004), 0.06, 0.28, "MAT_KcConcreteStained", 0.01)
    box((x1 - x0 - 0.2, y1 - y0 - 0.2, 0.07), (0, 0, 0.035), "MAT_KcConcreteStained", 0.0)
    box((3.25, 3.05, 0.16), (0, -0.05, h + 0.08), CONCRETE, 0.02)
    box((3.31, 3.11, 0.05), (0, -0.05, h + 0.17), ZINC, 0.008)
    for a, b, c, d in ((-1.7, -1.2, 0.35, -0.9),):
        box((0.6, 0.35, 0.05), (a + 2.2, b + 1.9, h + 0.22), RUST, 0.01, (0, 0.05, 0.3))
    # Bastiment de la porta i fulla oberta contra la paret
    for s in (-1, 1):
        f("w", 0.35 + s * 0.415, 1.28, 1.07, 0.05, 0.17, 2.13, GREY, 0.006)
    f("w", 0.35, 1.28, 2.115, 0.80, 0.166, 0.05, GREY, 0.006)
    with group((-1.38, 0.76, 0.05), (0, 0, radians(8))):
        box((0.045, 0.80, 2.04), (-0.045, 0.42, 1.02), PAINT, 0.006)
        for z in (0.5, 1.45):
            box((0.02, 0.60, 0.70), (-0.075, 0.42, z), PAINT, 0.008)
        box((0.07, 0.03, 0.14), (-0.10, 0.74, 1.05), IRON, 0.006)
        for z in (0.35, 1.70):
            box((0.10, 0.09, 0.12), (0.01, 0.03, z), IRON, 0.006)
    # Dins: taulell, tamboret i telèfon de camp
    box((2.3, 0.42, 0.045), (0, -0.88, 0.98), PLANK, 0.008)
    for x in (-1.0, 1.0):
        box((0.06, 0.36, 0.92), (x, -0.90, 0.52), PLANK, 0.006)
    turn([(0, 0.62), (0.17, 0.62), (0.17, 0.66), (0, 0.67)], "MAT_FnVinylBlack", (0.3, -0.25, 0.07), segs=14)
    cyl(0.025, 0.62, (0.3, -0.25, 0.38), STEEL, segs=8)
    turn([(0, 0), (0.19, 0), (0.17, 0.03), (0, 0.04)], STEEL, (0.3, -0.25, 0.07), segs=14)
    box((0.24, 0.18, 0.10), (0.65, -0.86, 1.055), DARK, 0.02)
    pipe([(0.53, -0.90, 1.105), (0.56, -0.90, 1.118), (0.74, -0.90, 1.118), (0.77, -0.90, 1.105)], 0.02, DARK, 0.02, 6, 2)
    signboard("s", 0, 1.25, 2.44, 2.5, 0.36, "CONTROL DE ACCESO", "MAT_KcSignBlue", size=0.155)
    # Focus orientable al sostre, lluny del rètol
    pipe([(1.2, -1.2, h + 0.19), (1.2, -1.2, h + 0.52)], 0.022, STEEL, 0, 8, 1)
    with group((1.2, -1.2, h + 0.62), (0.35, 0, 0.3)):
        turn([(0, 0.16), (0.09, 0.15), (0.15, 0.0), (0.165, -0.02), (0.165, -0.05), (0.14, -0.05), (0.13, 0.0), (0, 0.0)], GREY, (0, 0, 0), (-pi / 2, 0, 0), 16)
        cyl(0.13, 0.012, (0, -0.02, 0), "MAT_KcLampCold", (pi / 2, 0, 0), 16)
    antenna(-1.2, 1.0, h + 0.19, 1.9, 4)
    rng = Random(11)
    sack_row(rng, Line((-1.4, -1.50), (1.4, -1.50)), 4)
    solid((2.7, 0.14, h), (0, -1.18, h / 2))
    solid((2.7, 0.14, h), (0, 1.18, h / 2))
    solid((0.14, 2.3, h), (1.28, 0, h / 2))
    solid((0.14, 1.04, h), (-1.28, -0.61, h / 2))
    solid((0.14, 0.42, h), (-1.28, 0.97, h / 2))
    solid((0.14, 0.86, h - 2.14), (-1.28, 0.35, (h + 2.14) / 2))
    solid((2.3, 0.44, 1.0), (0, -0.88, 0.5))
    solid((2.7, 0.34, 0.62), (0, -1.50, 0.31))
    solid((3.25, 3.05, 0.2), (0, -0.05, h + 0.1))
    anchor("door", (-1.35, 0.35, 0.0), -90, 0.8, 2.1)
    anchor("light", (1.2, -1.45, h + 0.55))
    anchor("npc", (0.0, -0.3, 0.07))
    anchor("sign", (0, -1.33, 2.44))


@asset("KC_MilTorre", "Torre de guaita d'acer", "infra", "militar", budget=8000)
def torre():
    H, wide, top = 6.0, 1.75, 1.25
    legs = {}
    for sx in (-1, 1):
        for sy in (-1, 1):
            a, b = Vector((sx * wide, sy * wide, 0)), Vector((sx * top, sy * top, H))
            legs[sx, sy] = (a, b)
            add(bar3(a, b, 0.12, 0.12, RUST, 0.012))
            box((0.55, 0.55, 0.30), (sx * wide, sy * wide, 0.12), CONCRETE, 0.025)
            box((0.28, 0.28, 0.03), (sx * wide, sy * wide, 0.28), "MAT_KcCastIron", 0.004)
    corners = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
    for i in range(4):
        p, q = legs[corners[i]], legs[corners[(i + 1) % 4]]
        for k in range(3):
            t0, t1 = 0.04 + k * 0.32, 0.04 + (k + 1) * 0.32
            a0, a1, b0, b1 = p[0].lerp(p[1], t0), p[0].lerp(p[1], t1), q[0].lerp(q[1], t0), q[0].lerp(q[1], t1)
            off = (a0 + b0) / 2
            n = Vector((off.x, off.y, 0)).normalized() * 0.04
            add(bar3(a1, b1, 0.07, 0.07, RUST, 0.0))
            add(bar3(a0 + n, b1 + n, 0.055, 0.02, RUST, 0.0))
            if not (i == 2 and k == 0):
                add(bar3(b0 - n * 0.2, a1 - n * 0.2, 0.055, 0.02, RUST, 0.0))
    # Plataforma amb trapa al darrere
    P_ = 1.55
    for y in (-1.25, 0.0, 1.25):
        box((2 * P_, 0.10, 0.14), (0, y, H + 0.03), RUST, 0.006, segs=1)
    rng = Random(9)
    for i in range(14):
        x = -P_ + (i + 0.5) * 2 * P_ / 14
        a, b = -P_, P_
        if 0.35 < x < 1.15:
            b = 0.55
        add(L.box((2 * P_ / 14 - 0.014, b - a, 0.045), (x, (a + b) / 2 + rng.uniform(-0.03, 0.03), H + 0.124), mat_name=PLANK, bevel=0.006, segs=1))
    z = H + 0.147
    # Cabina: xapa fins a mitja alçada, pals i coberta de quatre vessants
    for sx in (-1, 1):
        for sy in (-1, 1):
            add(bar3((sx * 1.45, sy * 1.45, z), (sx * 1.45, sy * 1.45, z + 2.15), 0.07, 0.07, GREY, 0.006))
    for i, (loc, yaw, w) in enumerate((((0, -1.50, z + 0.53), 0, 2.96), ((1.50, 0, z + 0.53), pi / 2, 2.96), ((-1.50, 0, z + 0.53), -pi / 2, 2.96), ((-0.62, 1.50, z + 0.53), pi, 1.70))):
        corrugated(w, 1.02, loc, PAINT, (0, 0, yaw), 0.15, 0.014, seed=i, bend=0.012)
    for a, b in (((-1.5, -1.5), (1.5, -1.5)), ((1.5, -1.5), (1.5, 1.5)), ((-1.5, -1.5), (-1.5, 1.5)), ((-1.5, 1.5), (0.25, 1.5))):
        add(bar3((*a, z + 1.07), (*b, z + 1.07), 0.09, 0.06, GREY, 0.006))
        add(bar3((*a, z + 0.03), (*b, z + 0.03), 0.05, 0.05, GREY, 0.0))
    r = 1.95
    add(loft([[(-r, -r, z + 2.10), (r, -r, z + 2.10), (r, r, z + 2.10), (-r, r, z + 2.10)], [(-r, -r, z + 2.15), (r, -r, z + 2.15), (r, r, z + 2.15), (-r, r, z + 2.15)],
              [(-0.1, -0.1, z + 2.95), (0.1, -0.1, z + 2.95), (0.1, 0.1, z + 2.95), (-0.1, 0.1, z + 2.95)]], "Coberta", WIRE))
    for s in (-1, 1):
        add(bar3((-1.45, s * 1.45, z + 2.10), (1.45, s * 1.45, z + 2.10), 0.07, 0.07, GREY, 0.0))
        add(bar3((s * 1.45, -1.45, z + 2.099), (s * 1.45, 1.45, z + 2.099), 0.066, 0.07, GREY, 0.0))
    for sx in (-1, 1):
        for sy in (-1, 1):
            add(bar3((sx * 1.93, sy * 1.93, z + 2.17), (sx * 0.1, sy * 0.1, z + 2.97), 0.10, 0.03, GREY, 0.0))
    # Escala de mà vertical fins a la trapa, amb suports a la torre
    ladder("n", 0.75, 1.02, 0.0, H + 1.15, 0.44, IRON)
    for zz in (2.0, 4.0, 5.8):
        yy = wide + (top - wide) * zz / H
        for s in (-1, 1):
            add(bar3((0.75 + s * 0.22, 1.18, zz), (0.75 + s * 0.22, yy, zz), 0.03, 0.03, IRON, 0.0))
        add(bar3((-yy, yy, zz), (yy, yy, zz), 0.05, 0.05, RUST, 0.0))
    # Reflector
    pipe([(-1.1, -1.5, z + 1.08), (-1.1, -1.5, z + 1.28)], 0.03, GREY, 0, 8, 1)
    with group((-1.1, -1.52, z + 1.45), (0.25, 0, 0.35)):
        turn([(0, 0.22), (0.12, 0.20), (0.19, 0.0), (0.205, -0.02), (0.205, -0.06), (0.18, -0.06), (0.17, 0.0), (0, 0.0)], GREY, (0, 0, 0), (-pi / 2, 0, 0), 18)
        cyl(0.17, 0.012, (0, -0.02, 0), "MAT_KcLampCold", (pi / 2, 0, 0), 18)
    for i in range(4):
        sack(rng, (0.0 + i * 0.5 - 0.1, -1.32, z + 0.085), 0.0)
    for (sx, sy), (a, b) in legs.items():
        for k in range(3):
            q = a.lerp(b, (k + 0.5) / 3)
            solid((0.30, 0.30, H / 3), (q.x, q.y, q.z))
    solid((3.1, 2.1, 0.2), (0, -0.5, H + 0.05))
    solid((1.85, 1.0, 0.2), (-0.62, 1.05, H + 0.05))
    solid((0.4, 1.0, 0.2), (1.35, 1.05, H + 0.05))
    for size, loc in (((3.0, 0.1, 1.1), (0, -1.5)), ((0.1, 3.0, 1.1), (1.5, 0)), ((0.1, 3.0, 1.1), (-1.5, 0)), ((1.75, 0.1, 1.1), (-0.62, 1.5))):
        solid(size, (*loc, z + 0.55))
    anchor("climb", (0.75, 1.35, 0), 180, 0.5, H + 0.15)
    anchor("npc", (0, -0.4, z))
    anchor("light", (-1.2, -1.75, z + 1.40))


def _ropes(points, mat="MAT_KcSandbag"):
    for a, b in points:
        pipe([a, b], 0.008, mat, 0, 4, 1)
        q = Vector(b)
        d = (Vector((b[0], b[1], 0)) - Vector((a[0], a[1], 0))).normalized() * 0.06
        add(bar3(q + Vector((d.x, d.y, -0.0)), q - Vector((0, 0, 0)) + Vector((-d.x * 0.6, -d.y * 0.6, 0.16)), 0.03, 0.03, TIMBER, 0.0))


@asset("KC_MilTenda", "Tenda militar gran", "edifici", "militar", budget=8000)
def tenda():
    W, D, wall_h, ridge_h = 2.6, 3.6, 1.55, 3.0
    ny = 18

    def roof(u, v):
        """De ràfec a ràfec (u) i de cap a cap (v), amb panxa entre pals."""
        x = (u - 0.5) * 2
        y = -D + 2 * D * v
        sag = 0.09 * sin(pi * ((v * 3) % 1.0))
        xx = x * (W + 0.22)
        z = ridge_h - (ridge_h - wall_h + 0.09) * abs(x) - sag * (0.5 + 0.8 * abs(sin(pi * x))) - 0.05 * sin(pi * abs(x))
        return (xx, y * 1.02, z)
    sheet(roof, 14, ny, 0.012, CLOTH, 40)
    for s in (-1, 1):
        def side(u, v, s=s):
            y = -D + 2 * D * u
            sag = 0.09 * sin(pi * ((u * 3) % 1.0))
            bulge = 0.05 * sin(pi * v) + 0.045 * sin(u * 40) * (0.3 + 0.7 * v)
            return (s * (W + bulge * (1 if v < 0.98 else 0.5)), y, (wall_h + 0.02 - sag * 0.5) * (1 - v) + 0.01)
        sheet(side, 26, 4, 0.010, CLOTH, 60)
        # Serrell del ràfec
        sheet(lambda u, v, s=s: (s * (W + 0.225 + 0.01 * v), (-D + 2 * D * u) * 1.02, wall_h - 0.085 - 0.09 * sin(pi * ((u * 3) % 1.0)) * 0.5 - 0.17 * v * (0.85 + 0.15 * cos(u * tau * 14))), 28, 1, 0.008, CLOTH, 60)
    # Testers: el de darrere tancat, el de davant amb les dues cortines recollides
    def end(u, v, y=D):
        x = (u - 0.5) * 2 * (W + 0.03)
        top = ridge_h - 0.05 - (ridge_h - wall_h) * abs(u - 0.5) * 2
        return (x, y + 0.03 * sin(u * 30) * (1 - v), 0.01 + (top - 0.01) * v)
    sheet(end, 20, 4, 0.010, CLOTH, 60)
    for s in (-1, 1):
        def curtain(u, v, s=s):
            # u: de la paret cap al centre; a baix es recull cap al costat
            open_ = 0.95 * (1 - (1 - v) ** 0.7 * 0.0)
            inner = 0.85 + 0.35 * sin(pi * min(1.0, v * 1.15)) if v < 0.86 else 0.85 * (1 - (v - 0.86) / 0.14)
            x = W + (inner - W) * u
            top = ridge_h - 0.06 - (ridge_h - wall_h) * x / W
            return (s * x, -D + 0.05 * sin(u * 26 + v * 2) * (0.4 + 0.6 * u), 0.01 + (top - 0.01) * v)
        sheet(curtain, 14, 8, 0.010, CLOTH, 60)
    # Pals, carener i terra de taulons
    for y in (-D + 0.10, -D / 3, D / 3, D - 0.10):
        cyl(0.045, ridge_h - 0.10, (0, y, (ridge_h - 0.10) / 2), TIMBER, segs=8) if abs(y) < 2 or y > 0 else None
        for s in (-1, 1):
            cyl(0.03, wall_h - 0.06, (s * (W - 0.07), y, (wall_h - 0.06) / 2), TIMBER, segs=8)
    add(bar3((0, -D, ridge_h - 0.13), (0, D, ridge_h - 0.13), 0.07, 0.07, TIMBER, 0.0))
    for s in (-1, 1):
        add(bar3((s * 0.88, -D + 0.09, 0), (s * 0.88, -D + 0.09, ridge_h - 0.60), 0.06, 0.06, TIMBER, 0.0))
        add(bar3((s * 0.88, -D + 0.09, ridge_h - 0.62), (0, -D + 0.09, ridge_h - 0.14), 0.05, 0.05, TIMBER, 0.0))
    ropes = []
    for s in (-1, 1):
        for y in (-D, -D / 3, D / 3, D):
            ropes.append(((s * (W + 0.2), y, wall_h - 0.12), (s * (W + 1.15), y * 1.05, 0.03)))
    ropes += [((0, D * 1.02, ridge_h - 0.06), (0, D + 1.9, 0.03))]
    _ropes(ropes)
    rng = Random(5)
    # Lliteres i caixes a dins, perquè des de fora no es vegi buida
    for s, y in ((-1, 1.6), (1, 1.6), (1, -0.8)):
        with group((s * 1.75, y, 0)):
            for a in (-0.35, 0.35):
                add(bar3((a, -0.95, 0.40), (a, 0.95, 0.40), 0.04, 0.04, TIMBER, 0.0))
                for b in (-0.7, 0.7):
                    add(bar3((a, b, 0.41), (-a, b + 0.02, 0.0), 0.035, 0.03, TIMBER, 0.0))
            sheet(lambda u, v: ((u - 0.5) * 0.72, (v - 0.5) * 1.9, 0.415 - 0.04 * sin(pi * u)), 6, 4, 0.01, OLIVE)
            cushion((0.5, 0.3, 0.12), (0, 0.72, 0.46), "MAT_KcClothWhite", 0.3, n=4)
    box((0.9, 0.5, 0.42), (-1.75, -0.9, 0.21), PAINT, 0.015)
    for i in range(6):
        sack(rng, (rng.choice((-1, 1)) * (W + 0.16), -3.0 + i * 1.1, 0.085), pi / 2)
    for s in (-1, 1):
        solid((0.2, 2 * D, wall_h), (s * W, 0, wall_h / 2))
        solid((W - 0.95, 0.15, 1.9), (s * (W + 0.95) / 2, -D, 0.95))
    solid((2 * W, 0.15, 2.0), (0, D, 1.0))
    solid((0.1, 0.1, 2.8), (0, -D / 3, 1.4))
    solid((0.1, 0.1, 2.8), (0, D / 3, 1.4))
    for s, y in ((-1, 1.6), (1, 1.6), (1, -0.8)):
        solid((0.74, 1.9, 0.45), (s * 1.75, y, 0.22))
    solid((0.9, 0.5, 0.42), (-1.75, -0.9, 0.21))
    anchor("door", (0, -D, 0), 0, 1.7, 2.1)
    anchor("light", (0, 0, 2.6))
    anchor("npc", (0, 0.2, 0))


@asset("KC_MilPavello", "Tendal de comandament", "edifici", "militar", budget=8000)
def pavello():
    W, D, h, top = 2.0, 1.6, 2.15, 2.75

    def roof(u, v):
        x, y = (u - 0.5) * 2, (v - 0.5) * 2
        k = max(abs(x), abs(y))
        z = top - (top - h) * k - 0.10 * sin(pi * k) - 0.05 * k * k * cos(pi / 2 * min(abs(x), abs(y)))
        return (x * (W + 0.12), y * (D + 0.12), z)
    sheet(roof, 14, 12, 0.012, CLOTH, 50)
    for s in (-1, 1):
        sheet(lambda u, v, s=s: ((u - 0.5) * 2 * (W + 0.12), s * (D + 0.125), h - 0.02 - 0.05 * sin(pi * u) - 0.2 * v * (0.85 + 0.15 * cos(u * tau * 9))), 27, 1, 0.008, CLOTH, 60)
        sheet(lambda u, v, s=s: (s * (W + 0.125), (u - 0.5) * 2 * (D + 0.12), h - 0.02 - 0.05 * sin(pi * u) - 0.2 * v * (0.85 + 0.15 * cos(u * tau * 7))), 21, 1, 0.008, CLOTH, 60)
    # Paret de lona només al darrere, amb plecs
    sheet(lambda u, v: ((u - 0.5) * 2 * W, D + 0.045 * sin(u * 34) * (0.3 + 0.7 * v), h * (1 - v) + 0.02), 26, 3, 0.01, CLOTH, 60)
    ropes = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(0.035, h, (sx * W, sy * D, h / 2), GREY, segs=10)
            turn([(0, 0), (0.09, 0), (0.09, 0.015), (0.04, 0.03), (0, 0.03)], GREY, (sx * W, sy * D, 0), segs=10)
            ropes.append(((sx * (W + 0.1), sy * (D + 0.1), h - 0.02), (sx * (W + 0.95), sy * (D + 0.8), 0.03)))
            solid((0.12, 0.12, h), (sx * W, sy * D, h / 2))
    for s in (-1, 1):
        add(bar3((s * W, -D, h - 0.10), (s * W, D, h - 0.10), 0.035, 0.035, GREY, 0.0))
        add(bar3((-W, s * D, h - 0.101), (W, s * D, h - 0.101), 0.033, 0.035, GREY, 0.0))
    _ropes(ropes)
    # Taula de campanya amb el plànol, ràdio i caixes
    box((1.75, 0.85, 0.035), (0, 0.15, 0.78), PLANK, 0.006)
    for s in (-1, 1):
        for y in (-0.2, 0.5):
            add(bar3((s * 0.75, y, 0.77), (s * 0.45, 0.3 - y, 0.0), 0.04, 0.04, TIMBER, 0.0))
        add(bar3((s * 0.75, -0.24, 0.73), (s * 0.75, 0.54, 0.73), 0.04, 0.05, TIMBER, 0.0))
    sheet(lambda u, v: ((u - 0.62) * 1.0, -0.18 + v * 0.62, 0.802 + 0.012 * (1 - v) ** 6 * 2 + 0.006 * sin(u * 9)), 10, 5, 0.002, "MAT_FnPaper")
    for a, b in (((-0.45, -0.05), (0.05, 0.28)), ((-0.30, 0.34), (0.22, 0.05)), ((-0.5, 0.18), (-0.1, 0.12))):
        add(bar3((*a, 0.812), (*b, 0.812), 0.008, 0.003, "MAT_FnInk", 0.0))
    turn([(0.03, 0), (0.037, 0.005), (0.037, 0.085), (0.03, 0.085)], "MAT_FnEnamel", (-0.68, 0.42, 0.798), segs=12)
    with group((0.62, 0.30, 0.798), (0, 0, -0.15)):
        box((0.36, 0.26, 0.26), (0, 0, 0.13), PAINT, 0.012)
        box((0.32, 0.012, 0.22), (0, -0.132, 0.13), DARK, 0.004)
        for x in (-0.10, 0.0, 0.10):
            cyl(0.020, 0.02, (x, -0.146, 0.07), "MAT_FnBakelite", (pi / 2, 0, 0), 10)
        box((0.18, 0.006, 0.05), (-0.04, -0.140, 0.18), "MAT_KcSignWhite", 0.0)
        pipe([(0.15, 0.08, 0.25), (0.16, 0.08, 0.95)], 0.004, STEEL, 0, 5, 1, 0.002)
    for i, (x, y, z, r) in enumerate(((-1.45, 1.05, 0.0, 0.0), (-1.42, 1.02, 0.36, 0.12), (1.45, 1.1, 0.0, -0.1))):
        with group((x, y, z), (0, 0, r)):
            box((0.75, 0.45, 0.35), (0, 0, 0.176), PAINT, 0.012)
            box((0.77, 0.47, 0.04), (0, 0, 0.33), PAINT, 0.008)
            for s in (-1, 1):
                box((0.06, 0.012, 0.10), (s * 0.22, -0.236, 0.29), IRON, 0.003)
    for x, y, r in ((-0.35, -0.75, 0.2), (0.75, -0.7, -0.4)):
        with group((x, y, 0), (0, 0, r)):
            for s in (-1, 1):
                add(bar3((s * 0.18, -0.16, 0.0), (s * 0.18, 0.16, 0.43), 0.03, 0.03, TIMBER, 0.0))
                add(bar3((s * 0.155, 0.16, 0.0), (s * 0.155, -0.16, 0.43), 0.03, 0.03, TIMBER, 0.0))
            sheet(lambda u, v: ((v - 0.5) * 0.42, (u - 0.5) * 0.34, 0.435 - 0.05 * sin(pi * u)), 6, 1, 0.008, OLIVE)
    # Fanal penjat del mig
    pipe([(0, 0.1, top - 0.04), (0, 0.1, top - 0.45)], 0.004, IRON, 0, 4, 1)
    turn([(0, 0), (0.07, 0), (0.075, 0.03), (0.05, 0.05), (0, 0.05)], IRON, (0, 0.1, top - 0.68), segs=10)
    turn([(0.045, 0.05), (0.06, 0.10), (0.045, 0.17), (0, 0.17)], "MAT_LampWarm", (0, 0.1, top - 0.68), segs=10)
    turn([(0.05, 0.17), (0.06, 0.19), (0.02, 0.235), (0, 0.235)], IRON, (0, 0.1, top - 0.68), segs=10)
    solid((1.8, 0.9, 0.82), (0, 0.15, 0.41))
    solid((2 * W, 0.1, h), (0, D, h / 2))
    solid((0.8, 0.5, 0.75), (-1.45, 1.05, 0.37))
    solid((0.8, 0.5, 0.38), (1.45, 1.1, 0.19))
    anchor("light", (0, 0.1, top - 0.6))
    anchor("npc", (0, 0.95, 0))


@asset("KC_MilCaixes", "Pila de subministraments amb lona", "carrer", "militar", prop=True, budget=4500)
def caixes():
    def crate(x, y, z, sx, sy, sz, yaw, mat=PLANK):
        with group((x, y, z), (0, 0, yaw)):
            box((sx - 0.04, sy - 0.04, sz - 0.03), (0, 0, sz / 2), mat, 0.004)
            n = max(2, round(sz / 0.16))
            for s in (-1, 1):
                for i in range(n):
                    box((sx, 0.022, sz / n - 0.012), (0, s * (sy / 2 - 0.012), sz * (i + 0.5) / n), mat, 0.004, segs=1)
                for e in (-1, 1):
                    box((0.07, 0.022, sz), (e * (sx / 2 - 0.05), s * (sy / 2 + 0.008), sz / 2), mat, 0.004, segs=1)
    # Palet
    for i in range(6):
        box((2.1, 0.17, 0.022), (0, -0.55 + i * 0.22, 0.135), PLANK, 0.003, segs=1)
    for y in (-0.52, 0.0, 0.52):
        box((2.08, 0.10, 0.12), (0, y, 0.062), PLANK, 0.005, segs=1)
    crate(-0.52, 0.02, 0.147, 0.98, 1.05, 0.72, 0.02)
    crate(0.52, 0.0, 0.147, 0.96, 1.0, 0.66, -0.03)
    crate(-0.42, 0.05, 0.868, 0.92, 0.80, 0.48, 0.09)
    with group((0.55, -0.1, 0.81), (0, 0, 0.25)):
        for i in range(2):
            box((0.66, 0.36, 0.24), (0, 0, 0.12 + i * 0.25), PAINT, 0.012)
            box((0.68, 0.38, 0.03), (0, 0, 0.215 + i * 0.25), PAINT, 0.006)
            for s in (-1, 1):
                box((0.05, 0.01, 0.08), (s * 0.18, -0.192, 0.185 + i * 0.25), IRON, 0.002)
    text("RACIONES", (-0.52, -0.528, 0.44), 0.10, "MAT_FnInk", 0.003)
    # Lona tirada per sobre, que cau pel darrere i per ponent

    def tarp(u, v):
        x, y = -1.36 + 1.81 * u, 1.00 - 1.30 * v
        top_ = 1.372
        hx, hy = max(0.0, -0.99 - x), max(0.0, y - 0.56)
        fall = max(hx, hy)
        z = top_ - (0.0 if fall <= 0 else min(top_ - 0.02, fall * 3.1))
        x2 = max(x, -1.08 - 0.12 * min(1, hx * 3)) - (0.10 * hx if hx else 0)
        y2 = min(y, 0.62 + 0.10 * min(1, hy * 3)) + (0.10 * hy if hy else 0)
        ruff = 0.05 * sin(u * 21 + v * 5) * min(1, fall * 4) + 0.012 * sin(u * 13) * cos(v * 11)
        return (x2 - (ruff if hx >= hy else 0), y2 + (ruff if hy > hx else 0), z + 0.012 * sin(u * 9 + v * 7) + 0.014)
    sheet(tarp, 19, 14, 0.008, CLOTH, 60)
    turn([(0, 0), (0.17, 0), (0.18, 0.01), (0.18, 0.44), (0.17, 0.45), (0.05, 0.46), (0, 0.46)], PAINT, (1.28, 0.25, 0), segs=14)
    for z in (0.14, 0.31):
        ring(0.182, 0.008, (1.28, 0.25, z), PAINT, a=14, b=5)
    solid((2.05, 1.2, 0.85), (0, 0, 0.425))
    solid((1.0, 0.95, 0.55), (-0.42, 0.05, 1.11))
    solid((0.7, 0.45, 0.5), (0.55, -0.1, 1.06))


def tyre(x, y, z, r=0.33, w=0.20, rot=(0, 0, 0)):
    turn([(r * 0.60, -w * 0.38), (r * 0.72, -w * 0.5), (r * 0.94, -w * 0.46), (r, -w * 0.30), (r, w * 0.30), (r * 0.94, w * 0.46), (r * 0.72, w * 0.5), (r * 0.60, w * 0.38), (r * 0.66, 0), (r * 0.60, -w * 0.38)],
         "MAT_Rubber", (x, y, z), rot, 14, 40)


@asset("KC_MilBarricada", "Barricada de mobles i pneumàtics", "infra", "militar", prop=True, budget=9000)
def barricada():
    """Tanca un carrer de 9 m i deixa un pas d'1,4 m a la dreta (x = 2,3 a 3,7)."""
    rng = Random(21)
    # Armari tombat
    with group((-3.45, 0.05, 0.02), (0, radians(-4), 0.12)):
        box((1.9, 0.6, 0.98), (0, 0, 0.53), JOINERY, 0.012)
        for s in (-1, 1):
            box((0.90, 0.03, 0.90), (s * 0.465, -0.31, 0.53), JOINERY, 0.008)
            box((0.68, 0.02, 0.68), (s * 0.465, -0.328, 0.53), JOINERY, 0.012)
        box((0.05, 0.68, 1.04), (-0.96, 0, 0.53), JOINERY, 0.012)
        for z in (0.40, 0.66):
            box((0.03, 0.04, 0.10), (0.06 * (1 if z < 0.5 else -1), -0.345, z), IRON, 0.004)
    # Pneumàtics apilats
    for x, y, n in ((-2.1, -0.15, 4), (-1.45, 0.1, 3), (0.55, -0.25, 5), (1.95, 0.05, 4)):
        for i in range(n):
            tyre(x + rng.uniform(-.05, .05), y + rng.uniform(-.05, .05), 0.105 + i * 0.196, 0.33, 0.20, (rng.uniform(-.04, .04), rng.uniform(-.04, .04), 0))
    tyre(1.25, -0.62, 0.31, 0.33, 0.20, (radians(74), 0, 0.5))
    # Taula de cara, com un escut, i cadires atrapades
    with group((-0.55, -0.28, 0.0), (radians(76), 0, -0.05)):
        for i in range(5):
            box((1.55, 0.17, 0.035), (0, 0.10 + i * 0.178, 0.02), PLANK, 0.005, segs=1)
        for sx in (-1, 1):
            for y in (0.12, 0.80):
                box((0.07, 0.07, 0.70), (sx * 0.68, y, -0.35), PLANK, 0.008, segs=1)
            box((0.05, 0.70, 0.09), (sx * 0.68, 0.46, -0.05), PLANK, 0.004, segs=1)

    def chair(loc, rot):
        with group(loc, rot):
            box((0.42, 0.40, 0.035), (0, 0, 0.44), JOINERY, 0.008, segs=1)
            for sx in (-1, 1):
                box((0.035, 0.035, 0.44), (sx * 0.18, -0.17, 0.22), JOINERY, 0.004, segs=1)
                box((0.035, 0.035, 0.90), (sx * 0.18, 0.18, 0.45), JOINERY, 0.004, segs=1)
            for z in (0.62, 0.84):
                box((0.36, 0.022, 0.09), (0, 0.18, z), JOINERY, 0.004, segs=1)
    chair((-2.0, -0.50, 1.00), (radians(-90), 0, 0.25))
    chair((-0.9, 0.42, 0.42), (radians(70), 0.3, 1.0))
    # Porta, xapes i somier travessats
    with group((1.25, 0.15, 0.0), (radians(12), 0, 0.10)):
        box((0.9, 0.045, 2.0), (0, 0, 1.0), JOINERY, 0.006, (0, radians(-9), 0))
        for z in (0.55, 1.45):
            box((0.62, 0.025, 0.62), (0.16 * (1 - z), -0.03, z), JOINERY, 0.010, (0, radians(-9), 0))
    corrugated(1.7, 1.05, (-2.0, -0.58, 0.56), WIRE, (radians(-10), radians(5), 0.05), 0.12, 0.013, seed=3, bend=0.05)
    corrugated(1.2, 0.95, (0.55, 0.22, 0.58), "MAT_KcCorrugatedZinc", (radians(12), radians(-9), -0.08), 0.12, 0.013, seed=4, bend=0.05)
    # Bigues clavades en diagonal, cap enfora
    for x, z in ((-3.0, 1.0), (-1.7, 0.95), (-0.2, 1.1), (1.6, 0.95)):
        a, b = Vector((x, 0.75, 0.0)), Vector((x + rng.uniform(-.2, .2), -1.05, z + 0.35))
        add(bar3(a, b, 0.10, 0.10, TIMBER, 0.01))
    # Ala dreta, passada l'obertura: carretó, sacs i bidó
    for r in range(4):
        for i in range(2 - (r > 2)):
            sack(rng, (4.05 + i * 0.5 + 0.12 * (r % 2) - 0.05, -0.05, 0.085 + r * 0.145), rng.uniform(-.1, .1))
    turn([(0, 0), (0.28, 0), (0.285, 0.02), (0.285, 0.28), (0.297, 0.30), (0.285, 0.32), (0.285, 0.58), (0.297, 0.60), (0.285, 0.62), (0.285, 0.86), (0.27, 0.86), (0.27, 0.83), (0, 0.83)], PAINT, (4.2, 0.55, 0), segs=20)
    for a, b in (((-4.45, -0.3, 1.02), (-2.1, -0.45, 0.80)), ((-2.1, -0.45, 0.80), (0.55, -0.55, 1.0)), ((0.55, -0.55, 1.0), (1.95, -0.3, 0.85))):
        cable(a, b, 0.12, 0.007, WIRE, 6)
    solid((1.95, 0.70, 1.08), (-3.45, 0.03, 0.54), 7)
    for size, loc in (((1.4, 1.1, 0.95), (-1.8, -0.1)), ((1.7, 0.9, 1.1), (-0.3, 0.05)), ((1.75, 1.0, 1.15), (1.4, -0.1)), ((1.1, 1.1, 0.85), (4.28, 0.29))):
        solid(size, (*loc, size[2] / 2))
    anchor("npc", (3.0, 0.9, 0))


@asset("KC_MilAntena", "Remolc amb antena de ràdio", "vehicle", "militar", budget=8000)
def antena():
    # Xassís, rodes, llança i potes
    for y in (-0.55, 0.55):
        box((2.6, 0.08, 0.12), (0, y, 0.62), "MAT_KcCastIron", 0.008, segs=1)
    for x in (-1.2, 0.0, 1.2):
        box((0.08, 1.1, 0.10), (x, 0, 0.62), "MAT_KcCastIron", 0.006, segs=1)
    box((2.65, 1.25, 0.05), (0, 0, 0.705), PLANK, 0.006)
    cyl(0.035, 1.5, (0.15, 0, 0.40), "MAT_KcCastIron", (pi / 2, 0, 0), 10)
    for s in (-1, 1):
        tyre(0.15, s * 0.74, 0.36, 0.36, 0.20, (pi / 2, 0, 0))
        cyl(0.21, 0.10, (0.15, s * 0.74, 0.36), GREY, (pi / 2, 0, 0), 16, 0.01)
        cyl(0.05, 0.16, (0.15, s * 0.76, 0.36), RUST, (pi / 2, 0, 0), 10)
        add(bar3((0.15, s * 0.6, 0.58), (0.15, s * 0.6, 0.38), 0.10, 0.05, "MAT_KcCastIron", 0.004))
        pts = [(0.15 + 0.46 * cos(a), s * 0.75, 0.36 + 0.46 * sin(a)) for a in (radians(k) for k in range(15, 166, 25))]
        add(loft([[(x, y - 0.13, z), (x, y + 0.13, z), (x, y + 0.13, z + 0.012), (x, y - 0.13, z + 0.012)] for x, y, z in pts], "Parafang", PAINT))
        add(bar3((-1.3, s * 0.5, 0.60), (-2.35, 0.0, 0.50), 0.07, 0.09, "MAT_KcCastIron", 0.006))
        for x in (-1.2, 1.2):
            add(bar3((x, s * 0.60, 0.60), (x + 0.12 * (1 if x > 0 else -1), s * 0.92, 0.03), 0.06, 0.06, GREY, 0.004))
            box((0.20, 0.20, 0.03), (x + 0.12 * (1 if x > 0 else -1), s * 0.93, 0.016), GREY, 0.004)
    ring(0.055, 0.016, (-2.42, 0, 0.50), IRON, (0, 0, 0), 14, 6)
    cyl(0.03, 0.52, (-2.1, 0, 0.27), GREY, segs=8)
    box((0.18, 0.18, 0.02), (-2.1, 0, 0.012), GREY, 0.003)
    # Cabina d'equips
    box((1.05, 1.12, 0.95), (0.70, 0, 1.21), PAINT, 0.025)
    box((1.11, 1.18, 0.04), (0.70, 0, 1.70), PAINT, 0.01)
    for s in (-1, 1):
        box((0.46, 0.02, 0.78), (0.70 + s * 0.245, -0.565, 1.20), PAINT, 0.006)
        box((0.03, 0.04, 0.12), (0.70 + s * 0.05, -0.585, 1.20), IRON, 0.004)
    for i in range(6):
        box((0.02, 0.66, 0.035), (1.235, 0, 0.98 + i * 0.075), DARK, 0.0, (0, 0.5, 0))
    # Generador
    box((0.62, 0.52, 0.42), (-0.85, 0.28, 0.95), GREY, 0.03)
    box((0.46, 0.40, 0.09), (-0.85, 0.28, 1.20), "MAT_KcMetalOchre", 0.03)
    cyl(0.09, 0.10, (-0.85, -0.02, 0.93), DARK, (pi / 2, 0, 0), 14)
    pipe([(-1.12, 0.30, 1.05), (-1.24, 0.30, 1.05), (-1.24, 0.30, 1.30)], 0.022, RUST, 0.04, 8, 2)
    # Màstil de gelosia triangular
    H0, H1, r0 = 0.73, 7.4, 0.20
    cx, cy = -0.25, -0.30
    pts = [(cos(a), sin(a)) for a in (pi / 2, pi / 2 + tau / 3, pi / 2 + 2 * tau / 3)]
    rad = lambda z: r0 * (1 - 0.35 * (z - H0) / (H1 - H0))
    at = lambda k, z: Vector((cx + pts[k % 3][0] * rad(z), cy + pts[k % 3][1] * rad(z), z))
    box((0.55, 0.55, 0.05), (cx, cy, H0 + 0.02), "MAT_KcCastIron", 0.006)
    bays = 12
    for k in range(3):
        add(bar3(at(k, H0), at(k, H1), 0.034, 0.034, GREY, 0.0))
        for i in range(bays):
            z0, z1 = H0 + (H1 - H0) * i / bays, H0 + (H1 - H0) * (i + 1) / bays
            add(bar3(at(k + i % 2, z0), at(k + 1 - i % 2, z1), 0.014, 0.014, GREY, 0.0))
            add(bar3(at(k, z1), at(k + 1, z1), 0.014, 0.014, GREY, 0.0))
    cyl(0.022, 2.2, (cx, cy, H1 + 1.0), STEEL, segs=8)
    box((0.34, 0.34, 0.025), (cx, cy, H1), GREY, 0.004)
    for z, k in ((H1 + 0.45, 0.75), (H1 + 1.15, 0.60), (H1 + 1.75, 0.45)):
        add(bar3((cx - k, cy, z), (cx + k, cy, z), 0.018, 0.018, STEEL, 0.0))
        for s in (-1, 1):
            add(bar3((cx + s * k, cy, z - 0.32), (cx + s * k, cy, z + 0.32), 0.014, 0.014, STEEL, 0.0))
    # Parabòlica petita
    with group((cx, cy - 0.22, 5.4), (radians(82), 0, 0.5)):
        turn([(0, 0), (0.16, 0.02), (0.30, 0.075), (0.40, 0.145), (0.39, 0.155), (0.29, 0.088), (0.15, 0.034), (0, 0.014)], "MAT_KcMetalCream", (0, 0, 0.08), segs=22)
        for a in range(3):
            add(bar3((0.36 * cos(a * tau / 3), 0.36 * sin(a * tau / 3), 0.215), (0, 0, 0.46), 0.008, 0.008, STEEL, 0.0))
        cyl(0.03, 0.06, (0, 0, 0.46), DARK, segs=10)
    add(bar3((cx, cy, 5.4), (cx + 0.05, cy - 0.32, 5.41), 0.05, 0.05, GREY, 0.0))
    # Vents, amb l'estaca a terra
    ends = []
    for k in range(3):
        a = pi / 2 + k * tau / 3 + pi
        e = (cx + 2.9 * cos(a), cy + 2.9 * sin(a), 0.03)
        ends.append(e)
        for z in (4.4, 7.2):
            pipe([(cx, cy, z), e], 0.006, IRON, 0, 4, 1)
        add(bar3((e[0], e[1], -0.02), (e[0] + 0.03, e[1], 0.22), 0.035, 0.035, RUST, 0.0))
    cable((cx, cy - 0.1, 5.2), (0.25, -0.35, 1.70), 0.05, 0.012, DARK, 6)
    solid((2.65, 1.3, 1.0), (0, 0, 0.5))
    solid((1.1, 1.2, 0.75), (0.70, 0, 1.36))
    solid((0.45, 0.45, 6.6), (cx, cy, 4.1))
    solid((1.1, 0.4, 0.6), (-1.85, 0, 0.35))
    anchor("npc", (0.7, -1.3, 0))
