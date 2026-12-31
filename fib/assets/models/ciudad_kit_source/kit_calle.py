"""Mobiliari urbà: quiosc, cabina, fanals, senyals i serveis de carrer.

Origen al centre de la petjada, davant a -Y. Els pals tenen el peu a z = 0.
"""
from math import tan

from city_parts import *  # noqa: F401,F403

CASTING, PALE, BLACK = "MAT_KcCastIron", "MAT_KcMetalCream", "MAT_KcMetalBlack"
BRASS, PAPER, POSTER = "MAT_BrassAged", "MAT_FnPaper", "MAT_ShelterPoster"
GALV = "MAT_KcCorrugatedZinc"

_box = box


def box(size, loc, mat, r=0.006, rot=(0, 0, 0), segs=1):
    """Caixa amb un sol xamfrà: al carrer hi ha moltes peces petites i el cantell rodó no es veu."""
    return _box(size, loc, mat, r, rot, segs)



def hoop(profile, mat, segs=24, place_=None, angle=40.0):
    """Anell de secció tancada [(r, z)] al voltant de Z, sense tapes; `place_` recol·loca cada vèrtex."""
    bm = bmesh.new()
    rows = []
    for i in range(segs):
        c, d = cos(tau * i / segs), sin(tau * i / segs)
        ring_ = [Vector((r * c, r * d, z)) for r, z in profile]
        rows.append([bm.verts.new(place_(p) if place_ else p) for p in ring_])
    n = len(profile)
    for i in range(segs):
        a, b = rows[i], rows[(i + 1) % segs]
        for j in range(n):
            bm.faces.new((a[j], b[j], b[(j + 1) % n], a[(j + 1) % n]))
    obj = new_object(bm, "Anella", mat)
    L._shade(obj, angle)
    return add(obj)


def post(r, h, x=0.0, y=0.0, mat=GALV, z=0.0, segs=12):
    """Pal rodó amb tap i placa de base cargolada."""
    cyl(r, h - z, (x, y, (h + z) / 2), mat, segs=segs)
    turn([(0, 0), (r * 1.12, 0), (r * 0.9, r * 0.35), (0, r * 0.5)], mat, (x, y, h), segs=segs)
    if z == 0.0:
        box((r * 6, r * 6, 0.014), (x, y, 0.007), IRON, 0.003)
        for sx in (-1, 1):
            for sy in (-1, 1):
                cyl(0.011, 0.03, (x + sx * r * 2.2, y + sy * r * 2.2, 0.026), RUST, segs=6)


def octo(profile, mat, z=0.0, angle=20.0):
    """Cos de vuit cares amb una cara plana cap al davant."""
    return turn(profile, mat, (0, 0, z), (0, 0, pi / 8), 8, angle)


def curved_paper(r, a0, a1, z0, z1, mat, seed=0, torn=0.12):
    """Cartell encolat a una columna, amb la vora de baix estripada i una punta desenganxada."""
    rng = Random(seed)
    cuts = [rng.uniform(0, torn) for _ in range(9)]

    def fn(u, v):
        low = z0 + (z1 - z0) * cuts[int(round(u * 8))]
        a = a0 + (a1 - a0) * u
        lift = 0.004 + 0.10 * max(0.0, u - 0.75) * max(0.0, 0.35 - v) * 4
        return ((r + lift) * cos(a), (r + lift) * sin(a), low + (z1 - low) * v)
    return sheet(fn, 8, 4, 0.002, mat)


@asset("KC_Quiosco", "Quiosc de premsa", "carrer", "comu", True, 6000)
def quiosco():
    a = 1.30
    r = a / cos(pi / 8)
    side = 2 * a * tan(pi / 8)
    octo([(0, 0), (r + 0.10, 0), (r + 0.10, 0.10), (r + 0.06, 0.14), (0, 0.14)], CONCRETE)
    box((2.0, 2.0, 0.02), (0, 0, 0.15), DARK, 0)
    for k in range(8):
        with group(rot=(0, 0, k * pi / 4)):
            pipe([(side / 2, -a, 0.12), (side / 2, -a, 2.55)], 0.045, PAINT, segs=8)
            ball(0.06, (side / 2, -a, 1.02), PAINT, (1, 1, 0.5), 8)
            # Ampit de fosa amb plafó
            box((side - 0.04, 0.05, 0.86), (0, -a, 0.57), PAINT, 0.008)
            box((side - 0.24, 0.03, 0.60), (0, -a - 0.028, 0.57), PAINT, 0.012)
            box((side - 0.02, 0.10, 0.05), (0, -a, 1.02), PAINT, 0.012)
            box((side - 0.02, 0.07, 0.10), (0, -a, 2.49), PAINT, 0.012)
            if k == 0:
                box((side - 0.02, 0.44, 0.045), (0, -a - 0.10, 1.07), "MAT_ShutterWood", 0.012)
                for s in (-1, 1):
                    bar((s * 0.38, -a - 0.02, 0.82), (s * 0.38, -a - 0.26, 1.045), 0.02, 0.03, IRON)
                add(blind("s", 0, a - 0.02, 2.44, side - 0.10, 0.36, "MAT_KcMetalGrey", 0.12))
            elif k in (1, 7):
                # Expositors: prestatges amb diaris i revistes caigudes
                box((side - 0.1, 0.03, 1.34), (0, -a + 0.05, 1.74), DARK, 0)
                for z in (1.20, 1.62, 2.04):
                    box((side - 0.12, 0.07, 0.02), (0, -a - 0.005, z), IRON, 0.003)
                    rng = Random(k * 10 + int(z * 9))
                    for i in range(3):
                        if rng.random() < 0.72:
                            box((0.22, 0.008, 0.30), (-0.30 + i * 0.30, -a + 0.005, z + 0.165), (PAPER, POSTER)[i % 2], 0,
                                (radians(rng.uniform(-9, -3)), radians(rng.uniform(-5, 5)), 0))
            elif k == 4:
                box((side - 0.10, 0.045, 2.28), (0, -a - 0.012, 1.30), "MAT_KcMetalGrey", 0.006)
                for z in (0.5, 1.3, 2.1):
                    box((side - 0.2, 0.02, 0.05), (0, -a - 0.04, z), "MAT_KcMetalGrey", 0.004)
                cyl(0.018, 0.10, (0.34, -a - 0.07, 1.25), IRON, segs=8)
                anchor("door", (0, a, 0.14), 180, side - 0.1, 2.28)
            else:
                add(blind("s", 0, a - 0.005, 2.44, side - 0.10, 1.38, "MAT_KcMetalGrey", 0.17))
    # Coberta: volada, cúpula de zinc i pinacle
    octo([(0, 2.50), (r + 0.10, 2.52), (r + 0.42, 2.58), (r + 0.44, 2.66), (r + 0.40, 2.70), (r * 0.98, 2.76), (r * 0.94, 2.98),
          (r * 1.02, 3.02), (r * 1.02, 3.06), (0, 3.06)], PAINT)
    octo([(0, 3.04), (r * 0.97, 3.055), (r * 0.90, 3.22), (r * 0.70, 3.42), (r * 0.40, 3.54), (r * 0.16, 3.60), (0, 3.60)], ZINC, 0, 25)
    turn([(0, 3.58), (0.15, 3.58), (0.10, 3.66), (0.05, 3.70), (0.09, 3.78), (0.06, 3.86), (0.015, 3.92), (0.0, 4.10)], PAINT, segs=10, smooth=2)
    for k in (0, 2, 6):
        with group(rot=(0, 0, k * pi / 4)):
            text("PRENSA", (0, -a + 0.012, 2.79), 0.15, "MAT_KcSignWhite", 0.03, res=1)
    anchor("sign", (0, -a - 0.1, 2.86))
    anchor("light", (0, 0, 2.4))
    anchor("npc", (0, 0, 0.16))
    for yaw in (0, 45, 90, -45):
        solid((2.70, 1.15, 2.6), (0, 0, 1.3), yaw)


@asset("KC_CabinaTelefono", "Cabina de telèfon", "carrer", "comu", True, 4500)
def cabina():
    w, h = 0.92, 2.28
    box((w + 0.12, w + 0.12, 0.10), (0, 0, 0.05), CONCRETE, 0.015)
    k = w / 2 - 0.03
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.06, 0.06, h - 0.1), (sx * k, sy * k, 0.1 + (h - 0.1) / 2), PAINT, 0.012)
    for z in (0.16, 0.80, 2.08):
        for s in (-1, 1):
            box((0.04, w - 0.12, 0.05), (s * k, 0, z), PAINT, 0.008)
        box((w - 0.12, 0.04, 0.05), (0, k, z), PAINT, 0.008)
    box((w - 0.12, 0.05, 0.06), (0, -k, 2.08), PAINT, 0.008)
    # Vidres: un de sencer, un de trencat amb les dents al marc i cap al davant
    add(glass([(-k, -k + 0.03, 0.83), (-k, k - 0.03, 0.83), (-k, k - 0.03, 2.05), (-k, -k + 0.03, 2.05)]))
    add(glass([(k, -0.40, 0.83), (k, 0.40, 0.83), (k, 0.40, 1.52), (k, 0.18, 1.16), (k, -0.05, 1.30), (k, -0.26, 0.98)]))
    add(glass([(k, 0.40, 2.05), (k, 0.02, 2.05), (k, 0.22, 1.86), (k, 0.40, 1.70)]))
    for s in (-1, 1):
        box((0.022, w - 0.12, 0.60), (s * k, 0, 0.48), PAINT, 0.004)
    box((w - 0.12, 0.022, 1.94), (0, k, 1.12), "MAT_KcMetalGrey", 0.004)
    # Capçal amb la caixa de llum i coberta bombada
    box((w + 0.04, w + 0.04, 0.24), (0, 0, h + 0.12), PAINT, 0.02)
    with group((0, 0, h + 0.24)):
        cushion((w + 0.10, w + 0.10, 0.12), (0, 0, 0.02), PAINT, 0.35, r=0.05, wrinkle=0.0, n=6)
    for yaw in (0, pi / 2, -pi / 2):
        with group(rot=(0, 0, yaw)):
            box((w - 0.08, 0.02, 0.16), (0, -w / 2 - 0.026, h + 0.12), "MAT_KcSignWhite", 0.004)
            text("TELÉFONO", (0, -w / 2 - 0.0385, h + 0.085), 0.07, "MAT_KcSignBlue", 0.008, res=1)
    # Aparell: caixa, dial, ranura, prestatge i auricular penjant
    box((0.30, 0.13, 0.46), (0, k - 0.075, 1.40), BLACK, 0.02)
    box((0.22, 0.02, 0.16), (0.02, k - 0.147, 1.50), STEEL, 0.004)
    ring(0.055, 0.010, (0.02, k - 0.160, 1.50), IRON, (pi / 2, 0, 0), 14, 5)
    box((0.20, 0.02, 0.07), (0.02, k - 0.147, 1.26), STEEL, 0.004)
    box((0.50, 0.24, 0.025), (0, k - 0.12, 1.10), "MAT_KcMetalGrey", 0.006)
    pipe([(-0.17, k - 0.10, 1.45), (-0.20, k - 0.22, 1.2), (-0.23, k - 0.20, 0.95), (-0.22, k - 0.20, 0.80)], 0.008, STEEL, 0.1, 5)
    pipe([(-0.17, k - 0.20, 0.60), (-0.22, k - 0.20, 0.64), (-0.22, k - 0.20, 0.78), (-0.17, k - 0.20, 0.82)], 0.019, BLACK, 0.03, 8)
    # Porta arrencada, recolzada al lateral
    with group((k + 0.20, 0.02, 0.02), (0, radians(-7), 0)):
        for y in (-0.36, 0.36):
            box((0.035, 0.05, 1.86), (0, y, 0.95), PAINT, 0.006)
        for z in (0.05, 0.62, 1.85):
            box((0.035, 0.70, 0.05), (0, 0, z), PAINT, 0.006)
        box((0.015, 0.68, 0.52), (0, 0, 0.335), PAINT, 0.002)
    solid((0.10, w, h), (-k, 0, h / 2))
    solid((0.24, w, h), (k + 0.06, 0, h / 2))
    solid((w, 0.10, h), (0, k, h / 2))
    anchor("light", (0, 0, h - 0.05))


def glass(points):
    from pilot_car import glass_quad
    return glass_quad(points, "Vidre")


def lantern(x, y, z, s=1.0, hang=False):
    """Fanal de sis cares amb nervis, sostre i pinacle; ancora `light`. `z` és la base."""
    with group((x, y, z), scale=s):
        turn([(0, 0.0), (0.07, 0.0), (0.10, 0.03), (0.13, 0.05), (0, 0.05)], CASTING, segs=6, angle=20)
        turn([(0, 0.05), (0.115, 0.05), (0.185, 0.44), (0, 0.44)], "MAT_LampWarm", segs=6, angle=20)
        for i in range(6):
            c, d = cos(i * pi / 3), sin(i * pi / 3)
            bar((0.122 * c, 0.122 * d, 0.05), (0.194 * c, 0.194 * d, 0.45), 0.018, 0.018, CASTING, 0)
        turn([(0, 0.44), (0.225, 0.44), (0.23, 0.465), (0.15, 0.53), (0.09, 0.60), (0.10, 0.63), (0.05, 0.66), (0.03, 0.70),
              (0.045, 0.73), (0.0, 0.80)], CASTING, segs=6, angle=25)
    anchor("light", (x, y, z + 0.25 * s))


@asset("KC_FarolaFundicion", "Fanal de fosa del casc antic", "carrer", "casco", True)
def farola_fundicion():
    box((0.62, 0.62, 0.22), (0, 0, 0.11), STONE, 0.025)
    turn([(0, 0.21), (0.22, 0.21), (0.22, 0.27), (0.17, 0.32), (0.155, 0.62), (0.185, 0.68), (0.13, 0.76), (0.095, 0.92), (0.115, 0.98), (0.07, 1.04),
          (0.058, 2.10), (0.085, 2.14), (0.085, 2.19), (0.052, 2.24), (0.044, 3.10), (0.075, 3.14), (0.085, 3.20), (0.05, 3.26), (0, 3.26)], CASTING, segs=14, angle=32)
    for i in range(8):
        a = i * pi / 4
        bar((0.176 * cos(a), 0.176 * sin(a), 0.33), (0.160 * cos(a), 0.160 * sin(a), 0.61), 0.022, 0.022, CASTING, 0)
    for s in (-1, 1):
        pipe([(s * 0.05, 0, 2.55), (s * 0.30, 0, 2.62), (s * 0.52, 0, 2.86), (s * 0.55, 0, 3.10)], 0.022, CASTING, 0.18, 7, 4)
        ring(0.10, 0.012, (s * 0.24, 0, 2.77), CASTING, (pi / 2, 0, 0), 14, 5)
        turn([(0, 0), (0.05, 0), (0.09, 0.05), (0, 0.06)], CASTING, (s * 0.55, 0, 3.06), segs=8)
        lantern(s * 0.55, 0, 3.11, 0.8)
    lantern(0, 0, 3.24, 1.0)
    solid((0.62, 0.62, 0.22), (0, 0, 0.11))
    solid((0.32, 0.32, 3.1), (0, 0, 1.55))


@asset("KC_FarolaAvenida", "Fanal d'avinguda de dos braços", "carrer", "ensanche", True)
def farola_avenida():
    box((0.55, 0.55, 0.12), (0, 0, 0.06), CONCRETE, 0.02)
    turn([(0, 0.11), (0.15, 0.11), (0.145, 1.30), (0.12, 1.36), (0.07, 7.9), (0, 7.9)], PAINT, segs=12)
    box((0.13, 0.02, 0.42), (0, -0.142, 0.75), PAINT, 0.008)
    turn([(0, 7.75), (0.10, 7.75), (0.11, 7.92), (0.04, 8.02), (0, 8.05)], PAINT, segs=12)
    for s, sag in ((-1, 0.0), (1, 0.22)):
        pipe([(0, 0, 7.55), (s * 0.45, 0, 7.98), (s * 1.75, 0, 8.18 - sag)], 0.034, PAINT, 0.5, 8, 5, 0.026)
        rings = []
        for t, w, h in ((0.0, 0.03, 0.03), (0.06, 0.10, 0.07), (0.25, 0.155, 0.11), (0.55, 0.15, 0.10), (0.72, 0.09, 0.06), (0.77, 0.03, 0.02)):
            rings.append([(s * (1.66 + t), w * cos(tau * j / 14), 8.18 - sag - 0.03 * t + h * sin(tau * j / 14) * (1.0 if sin(tau * j / 14) > 0 else 0.35)) for j in range(14)])
        add(loft(rings, "Lluminaria", "MAT_KcMetalGrey"))
        bowl = [[(s * (1.66 + t), w * cos(pi * j / 9), 8.155 - sag - h * sin(pi * j / 9)) for j in range(10)]
                for t, w, h in ((0.20, 0.03, 0.01), (0.26, 0.11, 0.06), (0.42, 0.12, 0.085), (0.56, 0.10, 0.06), (0.62, 0.03, 0.01))]
        add(loft(bowl, "Difusor", "MAT_KcLampCold" if s < 0 else "MAT_GlassDirty"))
        if s < 0:
            anchor("light", (s * 2.05, 0, 7.95))
    signlet("AVENIDA DE LA RECONSTRUCCIÓN", 2.7)
    solid((0.34, 0.34, 7.9), (0, 0, 3.95))


def signlet(words, z):
    """Placa de carrer abraçada al pal."""
    w = 0.062 * len(words) * 0.55 + 0.16
    box((w, 0.012, 0.20), (0, -0.115, z), "MAT_KcSignBlue", 0.003)
    for dz in (-0.06, 0.06):
        ring(0.112, 0.008, (0, 0, z + dz), RUST, a=12, b=4)
    text(words, (0, -0.125, z - 0.028), 0.055, "MAT_KcSignWhite", 0.006)


@asset("KC_MastilSodio", "Màstil de focus de sodi", "carrer", "arrabal", True, 3600)
def mastil():
    rng = Random(4)
    turn([(0, 0), (0.42, 0), (0.40, 0.30), (0.30, 0.42), (0, 0.42)], CONCRETE, segs=9, angle=30)
    # Pal de fusta recuperat, amb cèrcols i graons de ferro clavats
    pipe([(0, 0, 0.2), (0.03, 0.02, 2.4), (-0.02, 0.01, 4.6), (0.0, 0, 6.6)], 0.12, TIMBER, 0.4, 10, 3, 0.085)
    for z in (0.55, 2.0, 5.7, 6.3):
        turn([(0.09, 0), (0.127, 0), (0.127, 0.05), (0.09, 0.05)], RUST, (0.005, 0, z), segs=12)
    for i in range(9):
        s = 1 if i % 2 else -1
        pipe([(s * 0.06, 0, 1.4 + i * 0.42), (s * 0.24, 0, 1.4 + i * 0.42), (s * 0.24, 0, 1.45 + i * 0.42)], 0.010, RUST, 0.02, 5, 2)
    box((1.9, 0.09, 0.10), (0, -0.10, 6.02), RUST, 0.006, (0, radians(2.5), 0))
    for s in (-1, 1):
        bar((s * 0.60, -0.10, 6.0), (s * 0.05, -0.08, 5.45), 0.035, 0.035, RUST)
    for x, yaw, tilt in ((-0.72, -0.25, 0.62), (0.0, 0.05, 0.75), (0.74, 0.35, 0.55)):
        with group((x, -0.20, 6.02 - 0.043 * x), (0, 0, yaw)):
            pipe([(-0.19, -0.09, 0.12), (-0.19, 0.115, 0.03), (0.19, 0.115, 0.03), (0.19, -0.09, 0.12)], 0.013, RUST, 0.03, 5, 2)
            with group((0, -0.09, 0.12), (tilt, 0, 0)):
                # Carcassa de tronc de piràmide amb aletes
                add(loft([[(sx * a, y, sz * b) for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
                          for y, a, b in ((-0.10, 0.20, 0.15), (-0.085, 0.205, 0.155), (0.04, 0.14, 0.10), (0.12, 0.10, 0.07))], "Focus", "MAT_KcMetalGrey"))
                box((0.36, 0.012, 0.26), (0, -0.103, 0), "MAT_KcLampSodium" if x < 0.5 else "MAT_GlassDirty", 0.002)
                for i in range(4):
                    box((0.008, 0.13, 0.20), (-0.09 + i * 0.06, 0.06, 0), "MAT_KcMetalGrey", 0)
    anchor("light", (0, -0.45, 5.9))
    # Quadre elèctric i cable grapat al pal
    box((0.34, 0.18, 0.50), (0, -0.21, 1.45), PAINT, 0.012)
    box((0.29, 0.02, 0.44), (0, -0.303, 1.45), PAINT, 0.006)
    cyl(0.016, 0.03, (0.10, -0.322, 1.45), IRON, (pi / 2, 0, 0), 8)
    pipe([(0.05, -0.20, 1.69), (0.05, -0.135, 2.0), (0.04, -0.125, 4.6), (0.02, -0.11, 5.7), (0.0, -0.17, 6.0)], 0.014, DARK, 0.1, 6)
    pipe([(-0.08, -0.20, 1.21), (-0.10, -0.24, 0.6), (-0.30, -0.44, 0.03), (-0.75, -0.62, 0.02)], 0.016, DARK, 0.25, 6)
    for i in range(3):
        a = rng.uniform(0, tau)
        add(chunk(rng, (0.24, 0.20, 0.16), "MAT_ConcreteRaw", (0.42 * cos(a), 0.42 * sin(a), 0.07)))
    solid((0.70, 0.70, 0.40), (0, 0, 0.20))
    solid((0.28, 0.28, 6.5), (0, 0, 3.25))


@asset("KC_ColumnaAnuncios", "Columna d'anuncis", "carrer", "ensanche", True, 4500)
def columna_anuncios():
    turn([(0, 0), (0.80, 0), (0.80, 0.12), (0.72, 0.16), (0.70, 0.42), (0.74, 0.46), (0.74, 0.52), (0.64, 0.56), (0.62, 0.60), (0, 0.60)], CASTING, segs=28)
    cyl(0.60, 2.2, (0, 0, 1.68), "MAT_KcConcreteStained", segs=28)
    turn([(0, 2.76), (0.63, 2.76), (0.70, 2.82), (0.70, 3.02), (0.86, 3.08), (0.88, 3.14), (0.80, 3.18), (0.66, 3.34), (0.40, 3.56), (0.14, 3.66), (0.09, 3.76),
          (0.13, 3.84), (0.08, 3.92), (0.02, 3.97), (0, 4.12)], PAINT, segs=24)
    for i in range(12):
        a = tau * i / 12
        box((0.05, 0.05, 0.05), (0.82 * cos(a), 0.82 * sin(a), 3.045), PAINT, 0.012, (0, 0, a))
    papers = (POSTER, PAPER, "MAT_KcClothRed", POSTER, "MAT_KcSignBlue", PAPER)
    rng = Random(9)
    for i in range(6):
        a = -pi / 2 + (i - 2.5) * 0.98
        z1 = 2.62 - rng.uniform(0, 0.18)
        curved_paper(0.60 + 0.0015 * (i % 2), a - 0.44, a + 0.44, z1 - rng.uniform(1.0, 1.55), z1, papers[i], i)
    for i, a in ((1, -1.35), (4, 2.0)):
        curved_paper(0.609, a - 0.24, a + 0.22, 1.15, 1.80, papers[i + 1], i + 20, 0.3)
    for k in range(3):
        with group(rot=(0, 0, k * tau / 3)):
            text("TEATRO", (0, -0.708, 2.86), 0.12, "MAT_KcSignWhite", 0.025, res=1)
    solid((1.35, 1.35, 3.2), (0, 0, 1.6))
    solid((1.35, 1.35, 3.2), (0, 0, 1.6), 45)


def signal_head(x, y, z, lit=0, lenses=3, s=1.0):
    """Cap de semàfor amb viseres; `lit`: 0 cap, 1 vermell."""
    with group((x, y, z), scale=s):
        h = 0.29 * lenses
        box((0.27, 0.17, h + 0.03), (0, 0, h / 2), BLACK, 0.035, segs=3)
        for i in range(lenses):
            zz = h - 0.145 - i * 0.29
            mat = ("MAT_CarTail", "MAT_CarAmber", "MAT_KcTileGreen")[i if lenses == 3 else i * 2]
            if lit and i == 0:
                mat = "MAT_KcSignalRed"
                anchor("light", (x, y - 0.3 * s, z + zz * s))
            turn([(0, 0), (0.095, 0), (0.08, 0.018), (0.04, 0.03), (0, 0.033)], mat, (0, -0.086, zz), (pi / 2, 0, 0), 14)
            n = 10
            rings = []
            for j in range(n + 1):
                a = radians(-15 + 210 * j / n)
                c, d = cos(a), sin(a)
                out = 0.19 * (0.35 + 0.65 * max(0.0, d))
                rings.append([(0.105 * c, -0.08, zz + 0.105 * d), (0.108 * c, -0.086 - out, zz + 0.108 * d),
                              (0.114 * c, -0.086 - out, zz + 0.114 * d), (0.114 * c, -0.08, zz + 0.114 * d)])
            add(loft(rings, "Visera", BLACK))


@asset("KC_Semaforo", "Semàfor de cantonada", "carrer", "ensanche", True)
def semaforo():
    with group(rot=(radians(1.5), radians(-2.5), 0)):
        box((0.40, 0.40, 0.03), (0, 0, 0.012), RUST, 0.004)
        turn([(0, 0), (0.11, 0), (0.105, 0.55), (0.062, 0.68), (0.055, 3.35), (0, 3.35)], "MAT_KcMetalYellow", segs=12)
        turn([(0, 3.35), (0.065, 3.35), (0.05, 3.41), (0, 3.43)], "MAT_KcMetalYellow", segs=12)
        signal_head(0, -0.20, 2.42)
        for z in (2.55, 3.18):
            box((0.08, 0.16, 0.05), (0, -0.08, z), BLACK, 0.006)
        with group((0.19, 0.03, 0), (0, 0, pi / 2)):
            signal_head(0, 0, 2.0, 0, 2, 0.8)
        box((0.14, 0.07, 0.05), (0.09, 0.03, 2.3), BLACK, 0.006)
        box((0.11, 0.09, 0.19), (0, -0.095, 1.12), "MAT_KcMetalYellow", 0.012)
        cyl(0.028, 0.02, (0, -0.147, 1.14), STEEL, (pi / 2, 0, 0), 12)
        pipe([(0.02, 0.05, 3.2), (0.10, 0.12, 3.0), (0.14, 0.10, 2.6)], 0.010, DARK, 0.1, 5)
        pipe([(-0.05, 0.03, 3.3), (-0.2, 0.05, 3.25), (-0.26, 0.06, 2.85)], 0.008, DARK, 0.1, 5)
    solid((0.24, 0.24, 3.3), (0, 0, 1.65))


def plate(points, z, y=-0.052, mat="MAT_KcSignRed", back="MAT_KcMetalGrey", t=0.012, bend=0.0):
    """Xapa de senyal de contorn lliure [(x, z)], amb plec i revers gris."""
    add(flat("s", [(x, z + q) for x, q in points], -y - t / 2, -y + t / 2, mat))
    add(flat("s", [(x * 0.992, z + q * 0.992) for x, q in points], -y - t / 2 - 0.004, -y - t / 2 + 0.001, back))


def clamps(z, dz, r=0.035):
    for s in (-1, 1):
        box((0.16, 0.022, 0.035), (0, -0.040, z + s * dz), GALV, 0.003)
        ring(r + 0.006, 0.006, (0, 0, z + s * dz), GALV, a=12, b=4)


def ngon(r, n, off=0.0):
    return [(r * cos(tau * i / n + off), r * sin(tau * i / n + off)) for i in range(n)]


@asset("KC_SenalStop", "Senyal de stop", "carrer", "comu", True)
def senal_stop():
    with group(rot=(radians(-3), radians(4), radians(6))):
        post(0.032, 2.75)
        plate(ngon(0.40, 8, pi / 8), 2.38, mat="MAT_KcSignWhite")
        plate(ngon(0.365, 8, pi / 8), 2.38, -0.062, "MAT_KcSignRed", "MAT_KcSignRed", 0.006)
        text("STOP", (0, -0.068, 2.27), 0.22, "MAT_KcSignWhite", 0.005, squeeze=0.9)
        clamps(2.38, 0.20, 0.032)
        for x, z in ((0.22, 2.55), (-0.18, 2.19), (0.10, 2.60)):   # forats de bala
            turn([(0, 0), (0.028, 0), (0.016, 0.010), (0.010, 0.004), (0, 0.003)], RUST, (x, -0.064, z), (pi / 2, 0, 0), 9)
    solid((0.16, 0.16, 2.75), (0, 0, 1.375))


@asset("KC_SenalProhibido", "Senyal de direcció prohibida", "carrer", "comu", True)
def senal_prohibido():
    with group(rot=(radians(2), radians(-5), radians(-9))):
        post(0.032, 2.65)
        plate(ngon(0.33, 28), 2.30, mat="MAT_KcSignWhite")
        plate(ngon(0.305, 28), 2.30, -0.062, "MAT_KcSignRed", "MAT_KcSignRed", 0.006)
        box((0.46, 0.006, 0.105), (0, -0.069, 2.30), "MAT_KcSignWhite", 0.001)
        clamps(2.30, 0.16, 0.032)
        plate([(-0.24, -0.07), (0.24, -0.07), (0.24, 0.07), (-0.24, 0.07)], 1.84, mat="MAT_KcSignWhite")
        text("EXCEPTO CARGA", (0, -0.062, 1.822), 0.042, BLACK, 0.004)
        clamps(1.84, 0.035, 0.032)
    solid((0.16, 0.16, 2.65), (0, 0, 1.325))


@asset("KC_SenalDirecciones", "Pal indicador amb fletxes", "carrer", "comu", True, 6000)
def senal_direcciones():
    with group(rot=(0, radians(1.5), 0)):
        post(0.045, 3.35)
        rows = (("CARTAGENA  52", 3.08, 1, -14, "MAT_KcSignWhite", BLACK), ("LORCA  64", 2.78, -1, 10, "MAT_KcSignWhite", BLACK),
                ("EL RASO  24", 2.48, 1, 6, "MAT_KcSignGreen", "MAT_KcSignWhite"), ("ALCANTARILLA  8", 2.18, -1, -22, "MAT_KcSignWhite", BLACK))
        for i, (words, z, s, yaw, board, ink) in enumerate(rows):
            w = 0.36 + 0.062 * len(words)
            with group((0, 0, 0), (0, 0, radians(yaw))):
                pts = [(-0.14, -0.115), (w - 0.13, -0.115), (w, 0.0), (w - 0.13, 0.115), (-0.14, 0.115)]
                plate([(s * x, q) for x, q in pts][::s], z, -0.066, board, t=0.014)
                edge = [(s * x * 0.985, z + q * 0.86) for x, q in pts]
                for a, b in zip(edge, edge[1:] + edge[:1]):
                    bar((a[0], -0.0745, a[1]), (b[0], -0.0745, b[1]), 0.012, 0.004, ink, 0)
                text(words, (s * (w / 2 - 0.10), -0.0755, z - 0.045), 0.088, ink, 0.005)
                clamps(z, 0.06, 0.045)
    anchor("sign", (0, -0.08, 2.63))
    solid((0.18, 0.18, 3.3), (0, 0, 1.65))
