"""El Arrabal: barraques i edificis de xapa, fusta i ferralla.

Cada barraca es munta com una de debò: pals, llates, planxes encavalcades i pesos a la
teulada. `barraca()` fa el cos i cada peça hi afegeix el que la distingeix.
"""
from city_parts import *  # noqa: F401,F403
from city_parts import DARK, IRON, L, PAINT, CLOTH, RUST, STEEL, TIMBER, WALL, JOINERY, ZINC

PLANKS, GREY = "MAT_KcPlanks", "MAT_KcPlanksGrey"
TIN_RUST, TIN_ZINC, RUBBER, ROPE = "MAT_KcCorrugatedRust", "MAT_KcCorrugatedZinc", "MAT_Rubber", "MAT_SackCloth"
TIN = (TIN_RUST, TIN_ZINC, TIN_RUST, PAINT)
YAW = {"s": 0.0, "e": 90.0, "n": 180.0, "w": -90.0}


# --- Fusteria i xapa -------------------------------------------------------------

def pole(a, b, r=0.055, mat=TIMBER, seed=0):
    """Pal rodó una mica tort."""
    a, b = Vector(a), Vector(b)
    rng = Random(seed + int(a.x * 91) + int(a.y * 57))
    m = (a + b) / 2 + Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), 0)) * 0.012 * (b - a).length
    add(tube([a, m, b], r, mat, 2, 7, r * 0.86))


def beam(a, b, w=0.09, d=0.11, mat=TIMBER, r=0.008):
    add(bar3(a, b, w, d, mat, r))


def tin(face, u0, u1, o, z0, top, mat, seed=0, pitch=0.25, amp=0.013):
    """Planxa ondulada d'una paret, amb el cap tallat seguint `top(u)`."""
    rng = Random(seed)
    n = max(4, int((u1 - u0) / pitch * 4))
    skew, bow = rng.uniform(-0.012, 0.012), rng.uniform(-0.008, 0.012)

    def fn(a, b):
        u = u0 + (u1 - u0) * a
        return place(face, u + skew * b, o + amp * sin(tau * u / pitch) + bow * sin(pi * b) + 0.010 * b * (a - 0.5), z0 + (top(u) - z0) * b)
    return sheet(fn, n, 1, 0.002, mat, 60.0)


def _columns(u0, u1, step, rng, marks):
    us = [u0, u1] + [m for m in marks if u0 < m < u1]
    us = sorted(set(round(u, 3) for u in us))
    out = [us[0]]
    for a, b in zip(us, us[1:]):
        n = max(1, round((b - a) / step))
        cuts = [a + (b - a) * (i + (rng.uniform(-0.12, 0.12) if i < n else 0)) / n for i in range(1, n + 1)]
        out += cuts
    return out


def clad(face, u0, u1, o, z0, top, holes=(), mats=TIN, seed=0, step=0.92):
    """Paret de planxes encavalcades. `holes`: [(u, z, ample, alt)]."""
    rng = Random(seed)
    spans = [(u - w / 2, u + w / 2, z - h / 2, z + h / 2) for u, z, w, h in holes]
    us = _columns(u0, u1, step, rng, [v for s in spans for v in s[:2]])
    for i, (a, b) in enumerate(zip(us, us[1:])):
        mid, lift = (a + b) / 2, 0.014 * (i % 2)
        cut = [s for s in spans if s[0] < mid < s[1]]
        lap = 0.0 if cut else 0.035
        lo = z0 + rng.uniform(0.0, 0.05)
        mat = rng.choice(mats)
        if cut:
            if cut[0][2] > z0 + 0.15:
                tin(face, a, b, o + lift, lo, lambda u, c=cut[0][2]: c, mat, seed + i)
            if min(top(a), top(b)) > cut[0][3] + 0.08:
                tin(face, a, b, o + lift, cut[0][3], top, rng.choice(mats), seed + i + 50)
        else:
            left = 0.0 if any(abs(a - s[1]) < 0.01 for s in spans) else lap
            right = 0.0 if any(abs(b - s[0]) < 0.01 for s in spans) else lap
            tin(face, a - left, b + right, o + lift, lo, top, mat, seed + i)


def boards(face, u0, u1, o, z0, top, holes=(), mat=GREY, seed=0, w=0.215, r=0.004):
    """Paret de taulons drets, desiguals."""
    rng = Random(seed)
    spans = [(u - s / 2, u + s / 2, z - h / 2, z + h / 2) for u, z, s, h in holes]
    us = _columns(u0, u1, w, rng, [v for s in spans for v in s[:2]])
    for i, (a, b) in enumerate(zip(us, us[1:])):
        mid = (a + b) / 2
        t = top(mid) - rng.uniform(0.0, 0.03)
        parts = [(z0 + rng.uniform(0.0, 0.05), t)]
        for s in spans:
            if s[0] < mid < s[1]:
                parts = [(parts[0][0], s[2]), (s[3], t)]
        for lo, hi in parts:
            if hi - lo > 0.06:
                f(face, mid, o + rng.uniform(-0.004, 0.008), (lo + hi) / 2, b - a - rng.uniform(0.006, 0.016), 0.026, hi - lo,
                  mat if rng.random() < 0.8 else PLANKS, r)


def roof(x0, x1, eave, ridge_, seed=0, mats=(TIN_RUST, TIN_ZINC, TIN_RUST), purlins=3, step=0.95, pitch=0.22):
    """Vessant de xapa entre `eave` = (y, z) i `ridge_` = (y, z), amb llates a sota."""
    rng = Random(seed)
    (ya, za), (yb, zb) = eave, ridge_
    length = ((yb - ya) ** 2 + (zb - za) ** 2) ** 0.5
    d = Vector((0, (yb - ya) / length, (zb - za) / length))
    up = Vector((0, -d.z, d.y)) if d.y > 0 else Vector((0, d.z, -d.y))
    n = max(1, round((x1 - x0) / step))
    w = (x1 - x0) / n
    rows = 2 if length > 2.7 else 1
    for i in range(n):
        for k in range(rows):
            t0, t1 = k / rows - (0.03 if k else 0.0), (k + 1) / rows + 0.01
            low = Vector((0, ya, za)) + d * (length * t0 + rng.uniform(-0.07, 0.02))
            high = Vector((0, ya, za)) + d * (length * t1)
            lift = 0.016 + 0.016 * (i % 2) + 0.022 * k
            mat, warp = rng.choice(mats), rng.uniform(-0.012, 0.012)
            ua, ub = x0 + w * i - 0.03, x0 + w * (i + 1) + 0.03

            def fn(a, b):
                u = ua + (ub - ua) * a
                q = low.lerp(high, b) + up * (lift + 0.011 * sin(tau * u / pitch) + warp * (2 * a - 1) * (1 - b))
                return (u, q.y, q.z)
            sheet(fn, max(4, int((ub - ua) / pitch * 4)), 1, 0.002, mat, 60.0)
    for i in range(purlins):
        q = Vector((0, ya, za)) + d * length * (0.06 + 0.88 * i / max(1, purlins - 1)) - up * 0.038
        beam((x0 + 0.02, q.y, q.z), (x1 - 0.02 + rng.uniform(0, 0.10), q.y, q.z), 0.07, 0.07)

    def at(x, t, h=0.05):
        q = Vector((x, ya, za)) + d * length * t + up * h
        return (q.x, q.y, q.z), math_atan(d)
    return at


def math_atan(d):
    from math import atan2
    return atan2(d.z, d.y) if d.y > 0 else -atan2(d.z, -d.y)


def tyre(loc, rot=(0, 0, 0), r=0.32, w=0.20):
    turn([(r * 0.60, -w * 0.36), (r * 0.66, -w / 2), (r * 0.92, -w / 2), (r, -w * 0.30), (r, w * 0.30), (r * 0.92, w / 2),
          (r * 0.66, w / 2), (r * 0.60, w * 0.36), (r * 0.70, 0), (r * 0.60, -w * 0.36)], RUBBER, loc, rot, 14, 35)


def weights(at, spots, seed=0):
    """Pesos perquè el vent no s'endugui la xapa: [(x, t, 'roda' | 'pedra' | 'totxo')]."""
    rng = Random(seed)
    for x, t, kind in spots:
        loc, tilt = at(x, t, 0.0)
        c = Vector(loc)
        if kind == "roda":
            tyre(c + Vector((0, 0, 0.145)), (tilt, 0, 0))
        elif kind == "pedra":
            add(chunk(rng, (0.32, 0.24, 0.17), "MAT_KcLimestoneDark", c + Vector((0, 0, 0.115)), rough=0.05))
        else:
            for k in range(2):
                box((0.25, 0.12, 0.10), c + Vector((k * 0.21 - 0.1, 0, 0.078)), "MAT_RuinBrick", 0.006, (tilt, 0, rng.uniform(-0.5, 0.5)), 1)


def door(face, u, o, w=0.85, h=1.95, z0=0.0, mat=JOINERY, style="taulons"):
    """Porta de barraca: marc de fusta, fulla i llindar."""
    for s in (-1, 1):
        f(face, u + s * (w / 2 + 0.045), o + 0.015, z0 + h / 2 + 0.02, 0.09, 0.13, h + 0.04, GREY, 0.008)
    f(face, u + 0.02, o + 0.03, z0 + h + 0.075, w + 0.32, 0.14, 0.11, GREY, 0.008)
    leaf(face, u, o - 0.025, z0 + 0.03, w - 0.01, h - 0.04, mat, style)
    f(face, u, o + 0.06, z0 + 0.02, w + 0.1, 0.24, 0.045, GREY, 0.008)
    anchor("door", place(face, u, o + 0.05, z0), YAW[face], w, h)


def hatch(face, u, o, z, w=0.75, h=0.6, mode="vidre", mat=JOINERY):
    """Finestreta de fusta. `mode`: 'vidre', 'tapa' (porticó aguantat amb un bastó) o 'tela'."""
    for s in (-1, 1):
        f(face, u + s * (w / 2 + 0.03), o + 0.012, z, 0.07, 0.10, h + 0.13, GREY, 0.006)
        f(face, u, o + 0.016, z + s * (h / 2 + 0.03), w - 0.01, 0.105, 0.07, GREY, 0.006)
    if mode == "vidre":
        f(face, u, o - 0.02, z, w, 0.012, h, "MAT_GlassDirty", 0.0)
        f(face, u, o - 0.005, z, 0.035, 0.035, h, GREY, 0.0)
    elif mode == "tapa":
        a, b = place(face, u, o + 0.07, z + h / 2 + 0.04), place(face, u, o + 0.07 + h * 0.75, z + h * 0.10 + 0.02)
        n = 4
        for i in range(n):
            x = u - w / 2 + w * (i + 0.5) / n
            p, q = place(face, x, o + 0.07, z + h / 2 + 0.04), place(face, x, o + 0.07 + h * 0.78, z + h * 0.12)
            obj = bar3(p, q, 0.024 if face in "sn" else w / n - 0.012, w / n - 0.012 if face in "sn" else 0.024, mat, 0.003)
            if face in "sn":
                obj.rotation_mode = "XYZ"
                k = 1 if face == "s" else -1
                from math import atan2
                obj.rotation_euler = (pi / 2 - k * atan2(0.42 * h, 0.78 * h) if k > 0 else -pi / 2 + atan2(0.42, 0.78), 0, 0)
                obj.scale = ((w / n - 0.012) / 0.024, 0.024 / (w / n - 0.012), 1)
            add(obj)
        pipe([place(face, u + w * 0.28, o + 0.05, z - h / 2 + 0.02), place(face, u + w * 0.28, o + 0.03 + h * 0.70, z + h * 0.13)], 0.011, GREY, segs=5)
        del a, b
    else:
        sheet(lambda a, b: place(face, u + (a - 0.5) * w * 1.04, o + 0.055 + 0.022 * sin(a * 17) * (0.3 + b), z + h / 2 + 0.05 - (h * 0.94) * b), 14, 3, 0.004, CLOTH)


def bulb(loc, drop=0.35):
    """Bombeta penjada d'un cable, amb pantalla de llauna."""
    x, y, z = loc
    pipe([(x, y, z), (x, y, z - drop + 0.01)], 0.006, DARK, segs=5)
    turn([(0, 0.02), (0.035, 0.02), (0.14, -0.075), (0.13, -0.075), (0.03, 0.0), (0, 0.0)], TIN_ZINC, (x, y, z - drop), segs=12)
    ball(0.035, (x, y, z - drop - 0.045), "MAT_LampWarm", segs=8)
    anchor("light", (x, y, z - drop - 0.12))


def drum(x, y, z=0.0, mat=PAINT, h=0.88, r=0.29, lid=True, rot=(0, 0, 0)):
    """Bidó de 200 l amb cèrcols."""
    p = [(0, 0), (r, 0), (r, h * 0.31), (r + 0.012, h * 0.33), (r, h * 0.35), (r, h * 0.64), (r + 0.012, h * 0.66), (r, h * 0.68), (r, h), (r - 0.02, h)]
    p += [(r - 0.02, h - 0.015), (0, h - 0.015)] if lid else [(r - 0.015, h * 0.72), (0, h * 0.72)]
    turn(p, mat, (x, y, z), rot, 16, 30)


def stovepipe(x, y, z0, z1, r=0.07):
    """Tub d'estufa amb barret; ancora `smoke`."""
    cyl(r, z1 - z0, (x, y, (z0 + z1) / 2), RUST, segs=10)
    for z in (z0 + 0.12, (z0 + z1) / 2):
        cyl(r + 0.012, 0.03, (x, y, z), IRON, segs=10)
    for k in range(3):
        a = tau * k / 3
        bar((x + r * cos(a) * 0.9, y + r * sin(a) * 0.9, z1 - 0.03), (x + r * cos(a), y + r * sin(a), z1 + 0.12), 0.015, 0.006, IRON, 0.0)
    turn([(0, 0.0), (r * 1.9, 0.0), (r * 0.4, 0.09), (0, 0.10)], RUST, (x, y, z1 + 0.10), segs=10)
    anchor("smoke", (x, y, z1 + 0.2))


def core(x0, x1, y0, y1, zf, zb, z0=0.0):
    """Fosca de dins, perquè no es vegi a través de les juntes."""
    add(loft([[(x0, y, z0), (x1, y, z0), (x1, y, z), (x0, y, z)] for y, z in ((y0, zf), (y1, zb))], "Fosca", DARK))


def barraca(x0, x1, y0, y1, zf, zb, holes=None, seed=0, z0=0.0, skins=None, over=(0.45, 0.25, 0.22), mats=TIN, base=True, faces="snew"):
    """Cos d'una barraca amb un vessant (davant a `zf`, darrere a `zb`). Torna `at` de la teulada."""
    holes, skins = holes or {}, skins or {}
    core(x0 + 0.07, x1 - 0.07, y0 + 0.07, y1 - 0.07, zf - 0.10, zb - 0.10, z0)
    slope = (zb - zf) / (y1 - y0)

    def along(y):
        return zf + slope * (y - y0) - 0.05
    tops = {"s": lambda u: zf - 0.05, "n": lambda u: zb - 0.05, "e": along, "w": along}
    for i, face in enumerate(faces):
        a, b = (x0, x1) if face in "sn" else (y0, y1)
        o = {"s": -y0, "n": y1, "e": x1, "w": -x0}[face]
        kind, mat = skins.get(face, ("xapa", None))
        if kind == "xapa":
            clad(face, a, b, o, z0, tops[face], holes.get(face, ()), mats if mat is None else mat, seed + i * 11)
        else:
            boards(face, a, b, o, z0, tops[face], holes.get(face, ()), mat or GREY, seed + i * 11)
    for x in (x0, x1):
        for y, z in ((y0, zf), (y1, zb)):
            sx, sy = (1 if x == x1 else -1), (1 if y == y1 else -1)
            pole((x + sx * 0.035, y + sy * 0.035, z0), (x + sx * 0.035, y + sy * 0.035, z - 0.04), 0.06, seed=seed)
    if base:
        for face, a, b, o in (("s", x0, x1, -y0), ("n", x0, x1, y1), ("e", y0, y1, x1), ("w", y0, y1, -x0)):
            gaps = [(h[0] - h[2] / 2 - 0.09, h[0] + h[2] / 2 + 0.09) for h in holes.get(face, ()) if h[1] - h[3] / 2 < z0 + 0.1]
            cuts = [a] + [v for g in sorted(gaps) for v in g] + [b]
            for p, q in zip(cuts[::2], cuts[1::2]):
                f(face, (p + q) / 2, o + 0.045, z0 + 0.075, q - p, 0.05, 0.15, GREY, 0.008)
    solid((x1 - x0 + 0.12, y1 - y0 + 0.12, min(zf, zb) - z0), ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + min(zf, zb)) / 2))
    of, ob, side = over
    return roof(x0 - side, x1 + side, (y0 - of, zf - slope * of), (y1 + ob, zb + slope * ob), seed + 5)


# --- Barraques -------------------------------------------------------------------

@asset("KC_BarracaChapa", "Barraca baixa de xapa", "edifici", "arrabal", budget=12000)
def barraca_chapa():
    at = barraca(-2.1, 2.1, -1.6, 1.6, 2.75, 2.15, {"s": [(-0.75, 1.0, 0.85, 1.98), (0.95, 1.45, 0.8, 0.6)], "e": [(0.2, 1.4, 0.7, 0.55)]}, 3,
                 skins={"w": ("fusta", GREY)})
    door("s", -0.75, 1.6)
    hatch("s", 0.95, 1.6, 1.45, 0.8, 0.6, "tapa")
    hatch("e", 0.2, 2.1, 1.4, 0.7, 0.55)
    weights(at, [(-1.3, 0.30, "roda"), (0.6, 0.62, "pedra"), (1.5, 0.35, "totxo"), (-0.4, 0.8, "pedra")], 4)
    stovepipe(1.35, 0.95, 2.0, 3.15)
    # Pedaç clavat, comptador de llenya i trastos de fora
    f("s", 1.85, 1.635, 0.55, 0.42, 0.03, 0.7, "MAT_SheetRusty", 0.003)
    rng = Random(5)
    for i in range(15):
        k, r = i // 5, 0.074 + rng.random() * 0.01
        cyl(r, 0.5, (2.40 + rng.uniform(-.02, .02), -1.25 + (i % 5) * 0.15 + 0.07 * (k % 2), 0.078 + k * 0.125), "MAT_BarkDead", (0, pi / 2, 0), 7)
    drum(-2.55, -1.15, 0.0, lid=False)
    solid((0.6, 0.6, 0.88), (-2.55, -1.15, 0.44))
    pot(0.4, -1.95, 0.0, 0.15)
    bulb((-0.75, -1.83, 2.76), 0.24)


@asset("KC_BarracaPisos", "Barraca de dos pisos amb escala de mà", "edifici", "arrabal", budget=12000)
def barraca_pisos():
    # Planta baixa ampla; el pis de dalt en voladís, sobre bigues.
    x0, x1, y0, y1 = -2.0, 2.0, -1.7, 1.7
    core(x0 + .07, x1 - .07, y0 + .07, y1 - .07, 2.3, 2.3)
    south = [(0.85, 1.0, 0.85, 1.98), (-0.85, 1.4, 0.8, 0.65)]
    clad("s", x0, x1, 1.7, 0.0, lambda u: 2.38, south, TIN, 21)
    boards("e", y0, y1, 2.0, 0.0, lambda u: 2.38, (), GREY, 22)
    clad("n", x0, x1, 1.7, 0.0, lambda u: 2.38, (), TIN, 23)
    clad("w", y0, y1, 2.0, 0.0, lambda u: 2.38, [(0.3, 1.4, 0.7, 0.55)], TIN, 24)
    for x in (x0 - 0.04, x1 + 0.04):
        for y in (y0 - 0.04, y1 + 0.04):
            pole((x, y, 0), (x, y, 2.36), 0.07)
    solid((4.1, 3.5, 2.4), (0, 0, 1.2))
    door("s", 0.85, 1.7, mat=PAINT, style="xapa")
    hatch("s", -0.85, 1.7, 1.4, 0.8, 0.65)
    hatch("w", 0.3, 2.0, 1.4, 0.7, 0.55, "tela")
    for y in (-2.05, -1.0, 0.1, 1.2, 1.75):
        beam((-2.35, y, 2.42), (2.35, y, 2.42), 0.10, 0.12)
    for x in (-2.1, -0.7, 0.7, 2.1):
        beam((x, -2.36, 2.425), (x, -0.95, 2.425), 0.09, 0.11, GREY)
    for i in range(14):
        box((4.6, 0.27, 0.035), (0.02 * (i % 3), -2.28 + i * 0.30, 2.492), GREY if i % 4 else PLANKS, 0.004, segs=1)
    # Pis de dalt, més petit, amb replà davant
    with group((-0.35, 0.35, 2.505)):
        k = len(_solid_probe())
        at = barraca(-1.75, 1.75, -1.35, 1.3, 2.35, 1.95, {"s": [(-0.95, 0.94, 0.75, 1.80), (0.6, 1.3, 0.85, 0.6)], "w": [(0.0, 1.2, 0.7, 0.5)]}, 31,
                     skins={"s": ("fusta", PLANKS), "w": ("fusta", GREY)}, over=(0.5, 0.2, 0.2), base=False)
        _drop_solids(k)
        hatch("s", 0.6, 1.35, 1.3, 0.85, 0.6, "tapa")
        hatch("w", 0.0, 1.75, 1.2, 0.7, 0.5)
        for s in (-1, 1):
            f("s", -0.95 + s * 0.42, 1.365, 0.92, 0.09, 0.13, 1.84, GREY, 0.008)
        f("s", -0.95, 1.38, 1.86, 1.05, 0.14, 0.11, GREY, 0.008)
        leaf("s", -0.95, 1.325, 0.02, 0.74, 1.78, JOINERY, "taulons")
        weights(at, [(-1.0, 0.4, "roda"), (0.9, 0.3, "roda"), (0.2, 0.75, "totxo")], 2)
        stovepipe(1.2, 0.8, 1.8, 2.95)
    anchor("door", (-1.30, -1.05, 2.52), 0, 0.75, 1.8)
    solid((3.6, 2.75, 2.0), (-0.35, 0.33, 3.55))
    solid((4.6, 4.2, 0.14), (0, -0.25, 2.46))
    # Barana del replà i escala de mà lligada
    for x in (-2.25, -0.9, 0.55, 2.25):
        pole((x, -2.3, 2.45), (x, -2.3, 3.42), 0.035)
    beam((-2.3, -2.3, 3.38), (0.6, -2.3, 3.40), 0.05, 0.05)
    beam((-2.3, -2.3, 2.95), (0.6, -2.3, 2.93), 0.04, 0.04)
    beam((2.25, -2.3, 3.38), (2.25, 1.4, 3.40), 0.05, 0.05)
    pole((2.25, 1.4, 2.45), (2.25, 1.4, 3.44), 0.035)
    for x in (1.16, 1.64):
        pole((x, -3.0, 0.0), (x, -2.36, 3.35), 0.032)
    for i in range(9):
        t = (i + 0.7) / 10
        beam((1.12, -3.03 + 0.64 * t, 3.35 * t), (1.68, -3.03 + 0.64 * t, 3.35 * t), 0.04, 0.03, GREY, 0.004)
    anchor("climb", (1.4, -3.0, 0.0), 180, 0.5, 2.5)
    anchor("npc", (1.4, -1.6, 2.52))
    for x in (-2.2, 2.2):
        beam((x, -2.08, 0.0), (x, -2.08, 2.40), 0.09, 0.09)
        solid((0.12, 0.12, 2.36), (x, -2.08, 1.18))
    bulb((0.0, -2.05, 2.38), 0.15)


def _solid_probe():
    import kit_lib
    return kit_lib._solids


def _drop_solids(k):
    """`group` mou les peces però no les col·lisions: es declaren a part."""
    import kit_lib
    del kit_lib._solids[k:]


@asset("KC_BarracaLona", "Tenda de lona amb pals i pneumàtics", "edifici", "arrabal", budget=12000)
def barraca_lona():
    # Dues forques i una biga; la lona hi fa el sostre i les parets del darrere.
    hy = 2.65
    for x in (-2.3, 2.3):
        for s in (-1, 1):
            pole((x, 1.45 if s > 0 else -1.75, 0.0), (x, -s * 0.10, hy + 0.12), 0.05)
    pole((-2.55, 0, hy), (2.55, 0, hy - 0.03), 0.06)
    pole((-2.35, -2.3, 0), (-2.35, -2.3, 1.95), 0.045)
    pole((2.35, -2.3, 0), (2.35, -2.3, 1.9), 0.045)
    pole((-2.45, -2.3, 1.93), (2.45, -2.3, 1.88), 0.045)
    rng = Random(3)

    def cloth(a, b):
        x = -2.6 + 5.2 * a
        sag = 0.10 * sin(pi * b) * (1 + 0.6 * sin(a * pi * 3)) + 0.05 * sin(a * pi) * b
        return (x + 0.05 * sin(b * 9), -2.55 * b, hy + 0.07 - (hy - 1.90) * b - sag)

    def back(a, b):
        x = -2.6 + 5.2 * a
        sag = 0.12 * sin(pi * b) * (1 + 0.5 * sin(a * pi * 4))
        if b > 0.87:
            return (x, 1.95 + (b - 0.88) * 4.2, 0.025 + 0.012 * sin(a * 31))
        k = b / 0.88
        return (x, 1.95 * k + sag * 0.35, hy + 0.07 - (hy + 0.045) * k - sag * (1 - k))
    sheet(cloth, 16, 7, 0.006, CLOTH)
    sheet(back, 16, 9, 0.006, CLOTH)
    # Serrell de davant i pedaços
    sheet(lambda a, b: (-2.6 + 5.2 * a, -2.55 - 0.02 * sin(a * 40) * b, 1.974 - 0.05 * sin(a * pi) - 0.24 * b * (0.8 + 0.2 * sin(a * 23))), 30, 2, 0.006, CLOTH)
    sheet(lambda a, b: tuple(Vector(cloth(0.62 + 0.16 * a, 0.35 + 0.25 * b)) + Vector((0, -0.004, 0.014))), 5, 4, 0.004, "MAT_KcTarpGrey")
    sheet(lambda a, b: tuple(Vector(back(0.2 + 0.18 * a, 0.3 + 0.2 * b)) + Vector((0, 0.012, 0.012))), 5, 4, 0.004, "MAT_KcTarpGreen")
    # Testers: taulons baixos i tela
    for face, u in (("w", 1), ("e", 1)):
        boards(face, 0.05, 1.5, 2.3, 0.0, lambda y: max(0.25, hy - 0.15 - y * 1.42), (), GREY, 40 + u)
        sheet(lambda a, b, s=(-1 if face == "w" else 1): (s * (2.31 + 0.03 * sin(a * 21)), -1.35 * a + 0.02, (hy - 0.05 - 0.40 * a) - (hy - 0.12 - 0.36 * a) * b), 12, 3, 0.005, "MAT_KcTarpGrey")
    # Vents amb estaques i pneumàtics que aguanten la lona
    for x, y, z, ex, ey in ((-2.55, -2.5, 1.85, -3.15, -3.3), (2.55, -2.5, 1.82, 3.15, -3.25)):
        pipe([(x, y, z), (ex, ey, 0.06)], 0.009, ROPE, segs=5)
        pole((ex - 0.02, ey - 0.03, -0.05), (ex + 0.05, ey + 0.06, 0.24), 0.022)
    for x in (-2.1, -0.7, 0.8, 2.2):
        tyre((x, 2.27 + rng.uniform(-.05, .05), 0.12), (0, 0, x))
    solid((4.9, 1.60, 0.5), (0, 0.85, 0.25))
    solid((4.9, 1.05, 1.3), (0, 0.55, 0.65))
    for x in (-2.35, 2.35):
        solid((0.12, 0.12, 1.9), (x, -2.3, 0.95))
        solid((0.10, 1.5, 2.0), (x, -0.62, 1.0))
    # A dins: palets, matalàs, manta i una caixa
    for i in range(6):
        box((2.0, 0.12, 0.022), (-1.05, 0.0 + i * 0.17, 0.125), PLANKS, 0.003, segs=1)
    for y in (0.0, 0.42, 0.85):
        box((2.0, 0.09, 0.11), (-1.05, y, 0.058), GREY, 0.004, segs=1)
    cushion((1.9, 0.85, 0.16), (-1.05, 0.42, 0.215), "MAT_Mattress", 0.2, wrinkle=0.012, n=7, seed=3)
    cushion((1.0, 0.88, 0.10), (-0.6, 0.42, 0.32), "MAT_KcClothRed", 0.3, wrinkle=0.03, n=7, seed=5)
    for i in range(4):
        box((0.62, 0.02, 0.10), (1.25, 0.18, 0.06 + i * 0.115), GREY, 0.003, segs=1)
        box((0.02, 0.44, 0.10), (0.95, 0.41, 0.06 + i * 0.115), GREY, 0.003, segs=1)
        box((0.02, 0.44, 0.10), (1.55, 0.41, 0.06 + i * 0.115), GREY, 0.003, segs=1)
    box((0.66, 0.50, 0.022), (1.25, 0.41, 0.485), PLANKS, 0.003, segs=1)
    bottle_ = [(0, 0), (0.05, 0), (0.05, 0.16), (0.018, 0.22), (0.018, 0.28), (0, 0.28)]
    turn(bottle_, "MAT_FnGlassGreen", (1.15, 0.4, 0.496), segs=10)
    bulb((0.3, -0.02, hy - 0.06), 0.35)
    anchor("npc", (0.4, -1.2, 0.0))


@asset("KC_BarracaMuro", "Barraca aixecada sobre una casa en ruïnes", "edifici", "arrabal", budget=12000)
def barraca_muro():
    # Paret vella de totxo, trencada, i a sobre fusta i xapa.
    x0, x1, y0, y1 = -2.7, 2.7, -2.1, 2.1
    je, me = jag(9, -0.35, 0.6, y0, y1, 0.36)
    jw, mw = jag(12, -0.2, 0.5, y0, y1, 0.36)
    jn, mn = jag(7, -0.4, 0.35, x0, x1, 0.36)
    body(x0, x1, y0, y1, 1.35, {}, {"e": (je, me), "w": (jw, mw), "n": (jn, mn)}, t=0.34, faces="new", collide=False)
    for a, b, k in ((x0, 0.40, 4), (1.40, x1, 6)):
        js, ms = jag(k, -0.45, 0.45, a, b, 0.36)
        add(wall("s", a, b, 0.0, 1.35, 1.76, 2.1, WALL, (), js, 0.03, ms))
    for a, b in ((x0, 0.425), (1.375, x1)):
        solid((b - a, 0.34, 1.9), ((a + b) / 2, y0 + 0.17, 0.95))
    solid((x1 - x0, y1 - y0 - 0.34, 2.1), (0, 0.17, 1.05))
    slope = lambda y: 2.95 - (y - y0) * 0.19 - 0.05
    core(x0 + .30, x1 - .30, y0 + .36, y1 - .30, 2.72, 2.02)
    # Sobre la paret, la xapa hi arrenca per dins
    clad("s", x0 + 0.05, x1 - 0.05, 1.86, 0.75, lambda u: 2.90, [(0.9, 1.0, 0.95, 2.0), (-1.2, 2.2, 0.8, 0.5)], TIN, 61)
    boards("e", y0 + 0.25, y1 - 0.05, 2.46, 0.8, slope, (), GREY, 62)
    clad("w", y0 + 0.25, y1 - 0.05, 2.46, 0.8, slope, [(0.2, 2.15, 0.7, 0.35)], TIN, 63)
    clad("n", x0 + 0.05, x1 - 0.05, 1.86, 0.8, lambda u: 2.12, (), TIN, 64)
    for x in (x0 + 0.13, x1 - 0.13):
        pole((x, y0 + 0.13, 0.9), (x, y0 + 0.13, 2.93), 0.06)
        pole((x, y1 - 0.13, 0.9), (x, y1 - 0.13, 2.12), 0.06)
    door("s", 0.9, 1.90, 0.9, 1.97)
    hatch("s", -1.2, 1.88, 2.2, 0.8, 0.5)
    hatch("w", 0.2, 2.48, 2.15, 0.7, 0.35)
    k = 0.19
    at = roof(x0 - 0.1, x1 + 0.15, (y0 - 0.35, 2.95 + 0.35 * k), (y1 + 0.2, 2.95 - (y1 - y0 + 0.2) * k), 66, purlins=4)
    weights(at, [(-1.9, 0.25, "totxo"), (-0.6, 0.55, "roda"), (1.2, 0.35, "pedra"), (2.1, 0.7, "roda"), (0.2, 0.85, "totxo")], 8)
    stovepipe(-1.9, 1.0, 2.2, 3.5)
    debris(-2.55, -2.45, 0.75, 0.32, 5, 11, collide=False)
    debris(2.9, 1.3, 0.8, 0.42, 8, 10)
    f("s", 0.9, 2.12, 0.03, 1.2, 0.5, 0.06, "MAT_KcLimestone", 0.012)
    drum(1.95, -2.5, 0.0, "MAT_KcMetalBlue", lid=False)
    solid((0.6, 0.6, 0.88), (1.95, -2.5, 0.44))
    pot(1.62, -2.55, 0.0, 0.14)
    bulb((0.1, -2.18, 2.96), 0.3)


@asset("KC_BarracaPorche", "Barraca de fusta amb porxo", "edifici", "arrabal", budget=12000)
def barraca_porche():
    # Dues aigües, sobre puntals; porxo entaulat amb barana, banc i graons.
    x0, x1, y0, y1, zf, h = -2.4, 2.4, -1.0, 2.2, 0.42, 2.45
    ym = 0.6
    hz = zf + h
    rise = 0.95

    def top(u):
        return hz + rise * (1 - abs(u - ym) / 1.6) - 0.06
    add(loft([[(x, y0 + .07, zf), (x, y1 - .07, zf), (x, y1 - .07, hz - 0.12), (x, ym, hz + rise - 0.16), (x, y0 + .07, hz - 0.12)] for x in (x0 + .07, x1 - .07)], "Fosca", DARK))
    south = [(-0.5, zf + 0.99, 0.85, 1.98), (1.25, zf + 1.4, 0.9, 0.75)]
    boards("s", x0, x1, 1.0, zf - 0.1, lambda u: hz - 0.05, south, PLANKS, 71)
    boards("e", y0, y1, 2.4, zf - 0.1, top, [(0.6, zf + 1.4, 0.8, 0.7)], GREY, 72)
    boards("w", y0, y1, 2.4, zf - 0.1, top, (), GREY, 73)
    clad("n", x0, x1, 2.2, zf - 0.05, lambda u: hz - 0.05, (), TIN, 74)
    door("s", -0.5, 1.0, z0=zf)
    hatch("s", 1.25, 1.0, zf + 1.4, 0.9, 0.75)
    hatch("e", 0.6, 2.4, zf + 1.4, 0.8, 0.7, "tapa")
    for x in (x0, x1):
        for y in (y0, y1):
            pole((x + (0.03 if x > 0 else -0.03), y + (0.03 if y > 0 else -0.03), 0), (x + (0.03 if x > 0 else -0.03), y + (0.03 if y > 0 else -0.03), hz - 0.04), 0.06)
    # Teulada: carener al llarg de X; el vessant de davant cobreix el porxo
    at = roof(x0 - 0.3, x1 + 0.3, (y0 - 1.75, hz - 0.42), (ym, hz + rise), 75, (TIN_RUST, TIN_ZINC, TIN_ZINC), 5)
    roof(x0 - 0.3, x1 + 0.3, (y1 + 0.3, hz - 0.18), (ym, hz + rise), 76, purlins=3)
    add(loft([[(x, ym + a, hz + rise + b) for a, b in ((-0.2, -0.045), (0, 0.095), (0.2, -0.045), (0.2, -0.03), (0, 0.11), (-0.2, -0.03))] for x in (x0 - 0.32, x1 + 0.33)], "Carener", TIN_ZINC))
    weights(at, [(-1.7, 0.3, "pedra"), (0.9, 0.35, "pedra"), (1.9, 0.7, "roda")], 3)
    # Porxo
    for i in range(9):
        box((0.0 + 4.9, 0.185, 0.035), (0.01 * (i % 3), -2.62 + i * 0.195, zf - 0.02), PLANKS if i % 3 else GREY, 0.004, segs=1)
    for y in (-2.55, -1.75, -1.05):
        beam((-2.42, y, zf - 0.09), (2.42, y, zf - 0.09), 0.09, 0.10)
    for x in (-2.35, -1.2, 0.35, 2.35):
        pole((x, -2.6, 0), (x, -2.6, hz - 0.42), 0.055)
        solid((0.12, 0.12, 2.3), (x, -2.6, 1.15 + 0.1))
    beam((-2.6, -2.6, hz - 0.45), (2.6, -2.6, hz - 0.46), 0.10, 0.11)
    for a, b in ((-2.35, -1.2), (0.35, 2.35)):
        beam((a, -2.6, zf + 0.92), (b, -2.6, zf + 0.92), 0.06, 0.05)
        beam((a, -2.6, zf + 0.45), (b, -2.6, zf + 0.47), 0.045, 0.04)
        solid((b - a, 0.08, 1.0), ((a + b) / 2, -2.6, zf + 0.5))
    for x in (-2.38, 2.38):
        beam((x, -2.6, zf + 0.92), (x, -1.05, zf + 0.92), 0.05, 0.05)
        solid((0.08, 1.55, 1.0), (x, -1.8, zf + 0.5))
    for i, (z, y) in enumerate(((0.28, -2.86), (0.14, -3.12))):
        box((1.35, 0.27, 0.04), (-0.42, y, z - 0.02), GREY, 0.006, segs=1)
        for x in (-0.95, 0.12):
            box((0.09, 0.22, z - 0.035), (x, y, (z - 0.035) / 2), GREY, 0.006, segs=1)
        solid((1.35, 0.28, z), (-0.42, y, z / 2))
    solid((4.86, 4.85, zf), (0, -0.22, zf / 2))
    solid((4.9, 3.3, 2.76), (0, 0.6, 1.38))
    # Balancí fet de caixes, banc i herbes penjades
    box((1.5, 0.32, 0.05), (1.45, -1.25, zf + 0.44), GREY, 0.008, segs=1)
    for x in (0.85, 2.05):
        box((0.07, 0.28, 0.42), (x, -1.25, zf + 0.21), GREY, 0.008, segs=1)
    for i in range(5):
        x = 0.55 + i * 0.36
        pipe([(x, -2.565, hz - 0.49), (x, -2.565, hz - 0.62)], 0.005, ROPE, segs=4)
        turn([(0, 0), (0.05, -0.04), (0.035, -0.2), (0.055, -0.3), (0, -0.33)][::-1], "MAT_KcDryLeaf", (x, -2.565, hz - 0.60), segs=7)
    pot(-1.95, -2.3, zf, 0.17)
    pot(-2.05, -1.8, zf, 0.13)
    stovepipe(1.5, 1.6, hz + 0.2, hz + 1.5)
    bulb((0.35, -1.80, hz - 0.07), 0.2)
    anchor("npc", (1.45, -1.7, zf))


# --- Cases fetes amb restes ------------------------------------------------------

def container(cx, cy, z0, along="x", mat=PAINT, holes=None, ends=("portes", "xapa")):
    """Contenidor de 20 peus. `holes`: {cara: [(u, z, w, h)]}, amb z des de terra; `ends`: acabat dels dos caps."""
    holes = holes or {}
    lx, ly, h = (3.03, 1.22, 2.59) if along == "x" else (1.22, 3.03, 2.59)
    x0, x1, y0, y1 = cx - lx, cx + lx, cy - ly, cy + ly
    add(L.box((2 * lx - 0.16, 2 * ly - 0.16, h - 0.10), (cx, cy, z0 + h / 2), mat_name=DARK, bevel=0.0))
    for x in (x0 + 0.07, x1 - 0.07):
        for y in (y0 + 0.07, y1 - 0.07):
            box((0.13, 0.13, h - 0.03), (x, y, z0 + h / 2), mat, 0.012, segs=1)
            for z in (0.06, h - 0.06):
                box((0.17, 0.17, 0.12), (x, y, z0 + z), STEEL, 0.012, segs=1)
    for z in (0.09, h - 0.075):
        for s in (-1, 1):
            box((2 * lx - 0.28, 0.09, 0.13), (cx, cy + s * (ly - 0.05), z0 + z), mat, 0.01, segs=1)
            box((0.09, 2 * ly - 0.28, 0.13), (cx + s * (lx - 0.05), cy, z0 + z), mat, 0.01, segs=1)
    box((2 * lx - 0.2, 2 * ly - 0.2, 0.03), (cx, cy, z0 + h - 0.045), mat, 0.0, segs=1)
    faces = {"s": (x0, x1, -y0), "n": (x0, x1, y1), "e": (y0, y1, x1), "w": (y0, y1, -x0)}
    caps = ("w", "e") if along == "x" else ("s", "n")
    for face, (a, b, o) in faces.items():
        if face in caps and ends[caps.index(face)] == "portes":
            for s in (-1, 1):
                m, w = (a + b) / 2 + s * 0.55, 1.04
                f(face, m, o - 0.055, z0 + h / 2, w, 0.05, h - 0.32, mat, 0.012)
                for q in (-0.27, 0.27):
                    c = place(face, m + q, o - 0.005, z0 + h / 2)
                    cyl(0.017, h - 0.36, c, STEEL, segs=8)
                    f(face, m + q + 0.10, o + 0.012, z0 + 1.05, 0.24, 0.02, 0.035, STEEL, 0.004)
                for z in (0.5, 1.3, 2.1):
                    f(face, m + s * 0.49, o - 0.02, z0 + z, 0.07, 0.05, 0.14, STEEL, 0.006)
            continue
        spans = [(u - w / 2, u + w / 2, z - q / 2, z + q / 2) for u, z, w, q in holes.get(face, ())]
        us = [a + 0.13] + sorted(v for s in spans for v in s[:2]) + [b - 0.13]
        for p, q in zip(us, us[1:]):
            cut = [s for s in spans if s[0] < (p + q) / 2 < s[1]]
            parts = [(z0 + 0.13, z0 + h - 0.12)] if not cut else [(z0 + 0.13, cut[0][2]), (cut[0][3], z0 + h - 0.12)]
            n = max(2, round((q - p) / 0.085))
            for lo, hi in parts:
                if hi - lo > 0.05:
                    sheet(lambda i, j, p=p, q=q, lo=lo, hi=hi, n=n: place(face, p + (q - p) * i, o - 0.022 - (0.036 if round(i * n) % 4 > 1 else 0.0), lo + (hi - lo) * j), n, 1, 0.003, mat, 30.0)
    solid((2 * lx, 2 * ly, h), (cx, cy, z0 + h / 2))


@asset("KC_CasaContenedores", "Casa de dos contenidors amb escala", "edifici", "arrabal", budget=12000)
def casa_contenedores():
    h, bx, by = 2.59, 1.35, -0.75
    container(0, 0, 0.0, "x", PAINT, {"s": [(1.35, 1.0, 0.86, 1.98)], "n": [(-1.0, 1.55, 1.1, 0.7)]})
    container(bx, by, h + 0.10, "y", "MAT_KcMetalOchre", {"w": [(0.45, h + 1.10, 0.86, 1.98)], "s": [(1.35, h + 1.55, 1.3, 0.95)], "e": [(-1.6, h + 1.6, 1.0, 0.7)]}, ("xapa", "portes"))
    for y in (-1.1, 0.0, 1.1):
        beam((bx - 1.25, y, h + 0.045), (bx + 1.25, y, h + 0.045), 0.14, 0.11, GREY)
    # Puntals sota el voladís
    for x in (bx - 1.1, bx + 1.1):
        beam((x, -3.62, 0.0), (x, -3.62, h + 0.02), 0.13, 0.13, GREY)
        box((0.34, 0.34, 0.10), (x, -3.62, 0.05), "MAT_KcConcreteStained", 0.02, segs=1)
        solid((0.2, 0.2, h), (x, -3.62, h / 2))
        beam((x, -3.62, 1.95), (x, -2.95, h + 0.03), 0.08, 0.08, GREY)
    beam((bx - 1.3, -3.62, h + 0.045), (bx + 1.3, -3.62, h + 0.045), 0.14, 0.11, GREY)
    door("s", 1.35, 1.20, 0.86, 1.98)
    door("w", 0.45, 1.20 - bx, 0.86, 1.98, h + 0.11)
    hatch("n", -1.0, 1.20, 1.55, 1.1, 0.7)
    hatch("s", 1.35, 3.76, h + 1.55, 1.3, 0.95)
    hatch("e", -1.6, bx + 1.20, h + 1.6, 1.0, 0.7, "tapa")
    # Terrassa sobre el contenidor de baix
    for i in range(12):
        box((3.12, 0.185, 0.03), (-1.46, -1.10 + i * 0.2, h + 0.012), PLANKS if i % 3 else GREY, 0.004, segs=1)
    solid((3.0, 2.44, 0.05), (-1.5, 0, h + 0.01))
    top = h + 0.03
    for x, y in ((-2.98, -1.17), (-2.98, 0.0), (-2.98, 1.17), (-1.4, 1.17), (0.05, 1.17), (-1.35, -1.17)):
        pole((x, y, h - 0.02), (x, y, top + 1.0), 0.032, STEEL)
    for z in (0.5, 0.97):
        for a, b in (((-2.98, -1.17), (-2.98, 1.17)), ((-2.98, 1.17), (0.05, 1.17)), ((-2.98, -1.17), (-1.35, -1.17))):
            pipe([(*a, top + z), (*b, top + z)], 0.02, STEEL, segs=6)
    solid((0.08, 2.4, 1.0), (-2.98, 0, top + 0.5))
    solid((3.0, 0.08, 1.0), (-1.45, 1.17, top + 0.5))
    solid((1.65, 0.08, 1.0), (-2.17, -1.17, top + 0.5))
    # Escala de fusta, adossada a la façana; arriba al replà del voladís
    n, run, xs = 13, 0.245, -3.75
    rise = top / n
    for i in range(n):
        x = xs + run * (i + 0.5)
        box((run + 0.03, 0.86, 0.04), (x, -1.70, rise * (i + 1) - 0.02), GREY if i % 4 else PLANKS, 0.006, segs=1)
        solid((run, 0.86, rise), (x, -1.70, rise * (i + 0.5)))
    xe = xs + run * n
    for y in (-2.12, -1.28):
        beam((xs + 0.02, y, 0.02), (xe, y, top - 0.12), 0.05, 0.22, GREY)
    for x, z in ((xs + 0.1, 0.0), (xs + 1.6, rise * 6.5), (xe - 0.02, top - 0.1)):
        pole((x, -2.15, max(0.0, z - 0.15)), (x, -2.15, z + 1.0), 0.035)
    pole((xe - 0.02, -2.13, 0), (xe - 0.02, -2.13, top - 0.02), 0.05)
    beam((xs + 0.1, -2.15, 0.98), (xe - 0.02, -2.15, top + 0.88), 0.06, 0.05, GREY)
    box((0.66, 0.92, 0.04), (xe + 0.30, -1.66, top - 0.02), PLANKS, 0.006, segs=1)
    beam((xe + 0.05, -2.08, top - 0.08), (xe + 0.62, -2.08, top - 0.08), 0.07, 0.08, GREY)
    solid((0.66, 0.92, 0.10), (xe + 0.30, -1.66, top - 0.05))
    anchor("climb", (xs, -1.70, 0.0), -90, 0.86, top)
    anchor("npc", (-1.9, 0.2, top))
    water_tank(-2.2, 0.55, top, 0.42, 0.8, "MAT_KcMetalBlue", 0.25)
    awning("s", 1.35, 3.74, h + 2.32, 1.7, 0.7, 0.35, CLOTH)
    bulb((1.35, -2.6, h + 0.17), 0.33)
    stovepipe(bx + 0.7, 1.4, 2 * h, 2 * h + 1.0)
    drum(3.4, -0.75, 0.0, "MAT_KcMetalRed")
    solid((0.6, 0.6, 0.88), (3.4, -0.75, 0.44))
    tyre((2.75, -1.62, 0.10))
    tyre((2.79, -1.58, 0.29))


@asset("KC_CasaAutobus", "Casa dins d'un autobús vell", "edifici", "arrabal", budget=12000)
def casa_autobus():
    """El morro mira a +X i la porta a -Y."""
    def hull(profile, mat, inset=0.0, name="Caixa"):
        xs = ((-4.62, 0.86), (-4.55, 0.95), (-4.35, 1.0), (0, 1.0), (4.30, 1.0), (4.55, 0.94), (4.66, 0.83))
        add(loft([[(x - (0.02 + inset if x > 0 else -inset - 0.02) * (abs(x) > 4), y * k, z) for y, z in profile] for x, k in xs], name, mat))
    hull([(-1.18, 0.42), (-1.25, 0.60), (-1.26, 1.36), (1.26, 1.36), (1.25, 0.60), (1.18, 0.42)], PAINT)
    hull([(-1.17, 1.34), (-1.15, 2.16), (1.15, 2.16), (1.17, 1.34)], DARK, 0.08)
    hull([(-1.255, 2.13), (-1.25, 2.30), (-1.13, 2.48), (-0.80, 2.60), (0, 2.66), (0.80, 2.60), (1.13, 2.48), (1.25, 2.30), (1.255, 2.13)], "MAT_KcMetalCream", 0.0, "Sostre")
    # Franja, muntants i finestres; algunes tapades amb fusta, xapa o tela
    door_x, fills = 3.05, {1: "fusta", 4: "tela", 5: "xapa"}
    for s, face in ((-1, "s"), (1, "n")):
        f(face, 0, 1.262, 1.19, 8.62, 0.022, 0.10, "MAT_KcMetalCream", 0.004)
        for i in range(9):
            x = -4.28 + i * 1.07
            f(face, x, 1.205, 1.745, 0.10, 0.10, 0.82, PAINT, 0.01)
        for i in range(8):
            x = -3.745 + i * 1.07
            if face == "s" and i == 6:
                continue
            kind = fills.get(i if s < 0 else 7 - i)
            if kind == "fusta":
                for k in range(4):
                    f(face, x + 0.01 * (k % 2), 1.245, 1.44 + k * 0.205, 1.10, 0.03, 0.19, GREY, 0.004)
            elif kind == "xapa":
                tin(face, x - 0.53, x + 0.53, 1.268, 1.32, lambda u: 2.16, TIN_RUST, i)
            else:
                f(face, x, 1.195, 1.745, 0.97, 0.012, 0.79, "MAT_GlassDirty", 0.0)
                f(face, x, 1.205, 1.86, 0.97, 0.03, 0.03, "MAT_KcRailSteel", 0.0)
                if kind == "tela":
                    sheet(lambda a, b, x=x: place(face, x + (a - 0.5) * 0.98, 1.243 + 0.014 * sin(a * 22), 2.13 - 0.62 * b), 14, 2, 0.004, CLOTH)
    # Morro: parabrisa partit, fars, graella i para-xocs; darrere, lluneta
    for y in (-0.52, 0.52):
        box((0.03, 0.98, 0.78), (4.50, y, 1.75), "MAT_GlassDirty", 0.0, (0, 0, -0.10 if y < 0 else 0.10), 1)
    box((0.10, 0.09, 0.84), (4.56, 0, 1.745), PAINT, 0.01, segs=1)
    for y in (-1.06, 1.06):
        box((0.12, 0.10, 0.84), (4.46, y, 1.745), PAINT, 0.01, segs=1)
        box((0.12, 0.10, 0.84), (-4.44, y, 1.745), PAINT, 0.01, segs=1)
    box((0.03, 1.5, 0.60), (-4.53, 0, 1.78), "MAT_GlassDirty", 0.0, segs=1)
    box((0.07, 2.05, 0.13), (-4.53, 0, 1.42), PAINT, 0.01, segs=1)
    for y in (-0.80, 0.80):
        turn([(0, 0.0), (0.13, 0.0), (0.145, 0.03), (0.12, 0.05), (0, 0.055)], "MAT_KcRailSteel", (4.60, y, 0.86), (0, pi / 2, 0), 16)
        turn([(0, 0.05), (0.115, 0.05), (0.07, 0.075), (0, 0.082)], "MAT_CarLens", (4.60, y, 0.86), (0, pi / 2, 0), 16)
    for i in range(5):
        box((0.04, 1.05, 0.03), (4.65, 0, 0.72 + i * 0.075), "MAT_KcRailSteel", 0.006, segs=1)
    box((0.12, 2.1, 0.17), (4.72, 0, 0.50), "MAT_KcRailSteel", 0.03, (0.015, 0, 0))
    box((0.10, 2.2, 0.16), (-4.66, 0, 0.52), "MAT_KcRailSteel", 0.03)
    box((0.04, 1.0, 0.20), (4.57, 0, 2.27), DARK, 0.006, segs=1)
    # Passos de roda: una roda punxada i la resta sobre travesses
    for x, wheel in ((-2.75, False), (2.05, True)):
        for s, face in ((-1, "s"), (1, "n")):
            add(loft([[place(face, x + 0.52 * cos(a), o, max(0.415, 0.44 + 0.52 * sin(a))) for a in [pi * k / 12 for k in range(13)]] for o in (1.10, 1.268)], "Pas", DARK))
            sheet(lambda a, b: place(face, x + (0.52 + 0.05 * b) * cos(pi * a), 1.274, 0.43 + (0.52 + 0.05 * b) * sin(pi * a)), 14, 1, 0.012, "MAT_KcMetalCream")
            if wheel:
                tyre(place(face, x, 1.16, 0.40), (pi / 2, 0, 0), 0.42, 0.24)
                cyl(0.25, 0.16, place(face, x, 1.16, 0.40), RUST, (pi / 2, 0, 0), 14)
    for x in (-3.5, -1.6, 0.5, 3.6):
        for s in (-1, 1):
            for k in range(3):
                box((0.42, 0.24, 0.15) if k % 2 else (0.24, 0.46, 0.15), (x, s * 0.88, 0.076 + k * 0.148), "MAT_KcSleeper", 0.012, segs=1)
    beam((-4.2, -0.88, 0.40), (4.2, -0.88, 0.40), 0.10, 0.12, RUST)
    beam((-4.2, 0.88, 0.40), (4.2, 0.88, 0.40), 0.10, 0.12, RUST)
    solid((9.3, 2.52, 2.6), (0, 0, 1.3))
    # Porta de fusta on hi havia la de fuelle, amb plataforma i tendal
    f("s", 2.675, 1.275, 1.29, 0.98, 0.05, 1.70, GREY, 0.01)
    door("s", 2.675, 1.31, 0.78, 1.62, 0.46)
    for i in range(9):
        box((2.9, 0.175, 0.035), (1.95 + 0.012 * (i % 2), -1.42 - i * 0.182, 0.40), PLANKS if i % 3 else GREY, 0.004, segs=1)
    for x in (0.6, 1.95, 3.3):
        beam((x, -1.36, 0.335), (x, -2.95, 0.335), 0.08, 0.10)
        for y in (-1.45, -2.85):
            beam((x, y, 0.0), (x, y, 0.30), 0.09, 0.09)
    solid((2.9, 1.65, 0.42), (1.95, -2.13, 0.21))
    box((0.95, 0.30, 0.045), (2.675, -3.12, 0.20), GREY, 0.008, segs=1)
    for x in (2.3, 3.05):
        box((0.08, 0.26, 0.18), (x, -3.12, 0.09), GREY, 0.008, segs=1)
    solid((0.95, 0.30, 0.22), (2.675, -3.12, 0.11))
    for x in (0.58, 3.34):
        pole((x, -2.88, 0.3), (x, -2.88, 2.32), 0.045)
        solid((0.1, 0.1, 2.0), (x, -2.88, 1.3))
    pole((0.45, -2.88, 2.30), (3.47, -2.88, 2.28), 0.04)
    sheet(lambda a, b: (0.40 + 3.12 * a, -1.17 - 1.88 * b, 2.52 - 0.17 * b - 0.11 * sin(pi * b) * (1 + 0.4 * sin(a * 9))), 16, 7, 0.006, CLOTH)
    sheet(lambda a, b: (0.40 + 3.12 * a, -3.05 - 0.012 * sin(a * 40) * b, 2.35 - 0.2 * b * (0.85 + 0.15 * sin(a * 25))), 26, 1, 0.006, CLOTH)
    # Baca amb trastos, xemeneia i dipòsit
    for x in (-3.4, -2.2, -1.0):
        for y in (-0.9, 0.9):
            box((0.05, 0.05, 0.26), (x, y, 2.66), RUST, 0.004, segs=1)
        beam((x, -0.95, 2.78), (x, 0.95, 2.78), 0.04, 0.04, RUST)
    for y in (-0.9, 0.0, 0.9):
        beam((-3.5, y, 2.80), (-0.9, y, 2.80), 0.04, 0.03, RUST)
    for i in range(7):
        box((2.6, 0.20, 0.025), (-2.2, -0.78 + i * 0.26, 2.822), GREY, 0.0, segs=1)
    drum(-3.0, 0.35, 2.83, "MAT_KcMetalBlue")
    box((0.9, 0.6, 0.42), (-1.65, -0.3, 3.04), PLANKS, 0.012, (0, 0, 0.12))
    cushion((1.0, 0.7, 0.3), (-1.6, 0.45, 2.95), "MAT_SackCloth", 0.4, wrinkle=0.03, n=8, seed=4)
    tyre((-2.45, -0.45, 2.92))
    stovepipe(0.9, 0.55, 2.55, 3.45)
    pot(0.85, -2.55, 0.418, 0.15)
    bulb((1.5, -2.0, 2.36), 0.22)
    anchor("npc", (1.5, -2.2, 0.42))
