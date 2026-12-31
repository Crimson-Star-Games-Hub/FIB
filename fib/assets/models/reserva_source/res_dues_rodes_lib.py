"""Carretons i carros del mòdul res_dues_rodes."""
from math import cos, pi, sin, tau

from mathutils import Vector

from furn_lib import bar, bottle, box, carton, cyl, group, pipe, ring, sheet, turn
from res_rodes_lib import (BLACK, CHROME, IRON, RUBBER, RUST, STEEL, about, bike_wheel, disc_wheel, hoop, hull, oval, plank, rods,
                           seat_down, stack_hull)

OAK, GREY, PINE = "MAT_FnOak", "MAT_RvWoodGrey", "MAT_FnPine"


def _bilinear(a, b, c, d, u, v):
    return Vector(a).lerp(Vector(b), u).lerp(Vector(c).lerp(Vector(d), u), v)


def _grid(a, b, c, d, nu, nv, off):
    """Reixa soldada: barres en un sentit i, a sobre, les de l'altre."""
    off = Vector(off)
    out = [[_bilinear(a, b, c, d, i / nu, 0), _bilinear(a, b, c, d, i / nu, 1)] for i in range(nu + 1)]
    return out, [[_bilinear(a, b, c, d, 0, j / nv) + off, _bilinear(a, b, c, d, 1, j / nv) + off] for j in range(nv + 1)]


def _cart(metal=CHROME):
    tr, tf, br, bf = (0.265, -0.42, 0.985), (0.205, 0.43, 0.905), (0.225, -0.375, 0.545), (0.175, 0.385, 0.640)

    def m(q):
        return (-q[0], q[1], q[2])
    fine, cross = [], []
    for s in (1, -1):
        q = [x if s > 0 else m(x) for x in (br, bf, tr, tf)]
        a, b = _grid(*q, 20, 6, (s * 0.0045, 0, 0))
        fine += a
        cross += b
    for q, nu, nv, off in (((m(bf), bf, m(tf), tf), 10, 6, (0, 0.0045, 0)), ((m(br), br, m(bf), bf), 11, 9, (0, 0, -0.0045))):
        a, b = _grid(*q, nu, nv, off)
        fine += a
        cross += b
    # Porta del darrere, penjada de dalt i una mica entrada
    hinge = Vector((0, -0.40, 0.955))
    a, b = _grid(m((br[0] - 0.012, -0.385, 0.57)), (br[0] - 0.012, -0.385, 0.57), (-0.245, -0.398, 0.955), (0.245, -0.398, 0.955), 11, 5, (0, -0.0045, 0))
    with about(hinge, (1, 0, 0), 0.13):
        rods(a + b, 0.0024, metal, 4)
        rods([[(-0.10 + 0.05 * i, -0.385, 0.76), (-0.10 + 0.05 * i, -0.26, 0.74), (-0.10 + 0.05 * i, -0.25, 0.79)] for i in range(5)] + [[(-0.12, -0.255, 0.74), (0.12, -0.255, 0.74)]], 0.0026, metal, 4)
    rods(fine, 0.0021, metal, 4)
    rods(cross, 0.0026, metal, 4)
    rods([[m(tr), m(tf), tf, tr]], 0.0062, metal, 7)
    rods([[m(br), m(bf), bf, br]], 0.0045, metal, 6, True)
    # Bastidor de tub, safata de sota i nansa
    for s in (-1, 1):
        pipe([(s * 0.272, -0.505, 0.995), (s * 0.268, -0.42, 0.99), (s * 0.245, -0.36, 0.60), (s * 0.235, -0.33, 0.170), (s * 0.165, 0.37, 0.150)], 0.0125, metal, 0.05, 10, 4)
        pipe([(s * 0.238, -0.36, 0.545), (s * 0.18, 0.34, 0.632), (s * 0.165, 0.37, 0.60)], 0.0085, metal, 0.03, 8, 3)
        pipe([(s * 0.205, 0.02, 0.590), (s * 0.198, 0.06, 0.40), (s * 0.196, 0.05, 0.166)], 0.0085, metal, 0.05, 8, 3)
        box((0.050, 0.042, 0.050), (s * 0.268, -0.492, 0.993), BLACK, 0.012)
        for y, x, t in ((-0.33, 0.235, 0.4 * s), (0.36, 0.166, -0.5)):
            _caster(s * x, y, t)
    pipe([(-0.165, 0.37, 0.152), (0.165, 0.37, 0.152)], 0.0105, metal, 0, 9)
    pipe([(-0.236, -0.33, 0.174), (0.236, -0.33, 0.174)], 0.0105, metal, 0, 9)
    rods([[(-0.205 + 0.41 * i / 9, -0.33, 0.180), (-0.150 + 0.30 * i / 9, 0.37, 0.158)] for i in range(10)], 0.0026, metal, 4)
    pipe([(-0.262, -0.505, 0.995), (0.262, -0.505, 0.995)], 0.0120, metal, 0, 10)
    pipe([(-0.215, -0.505, 0.995), (0.215, -0.505, 0.995)], 0.0165, "MAT_RvPlasticRed", 0, 14)
    box((0.12, 0.040, 0.026), (0.02, -0.505, 0.995), "MAT_RvPlasticWhite", 0.010)


def _caster(x, y, t, r=0.058):
    with group((x, y, 0), (0, 0, t)):
        turn([(0, -0.013), (r * 0.70, -0.013), (r * 0.94, -0.012), (r, -0.004), (r, 0.004), (r * 0.94, 0.012), (r * 0.70, 0.013), (0, 0.013)], "MAT_RvPlasticGrey", (0, -0.030, r), (0, pi / 2, 0), 20)
        for s in (-1, 1):
            bar((s * 0.020, -0.031, r * 0.80), (s * 0.018, 0.0, r * 2.15), 0.030, 0.003, STEEL, 0.0)
        box((0.042, 0.050, 0.004), (0, -0.002, r * 2.17), STEEL, 0.001)
        cyl(0.0055, 0.050, (0, -0.030, r), IRON, (0, pi / 2, 0), 8)
        cyl(0.011, 0.034, (0, 0, r * 2.17 + 0.014), STEEL, segs=10)


def shopping_cart():
    _cart()
    seat_down()


def _tin(loc, rot, r=0.040, h=0.105, mat="MAT_FnPaper"):
    with group(loc, rot):
        turn([(0, 0), (r, 0), (r, 0.003), (r * 0.965, 0.006), (r * 0.965, h - 0.006), (r, h - 0.003), (r, h), (r * 0.93, h), (r * 0.93, h - 0.004), (0, h - 0.004)], STEEL, segs=20)
        cyl(r * 0.978, h * 0.72, (0, 0, h / 2), mat, segs=20)


def shopping_tipped():
    """Bolcat de costat: el terra talla el pla de la barana i les rodes queden enlaire."""
    with group((0, 0, 0.27), (0, pi / 2 + 0.06, 0)):
        with group((0, 0, -0.55)):
            _cart()
    seat_down()
    with group((0.36, -0.12, 0)):
        _tin((0.10, 0.10, 0.041), (pi / 2, 0, 0.7), mat="MAT_FnBookRed")
        _tin((0.18, 0.28, 0), (0, 0, 0), mat="MAT_FnBookGreen")
        _tin((0.27, 0.0, 0.041), (pi / 2, 0, -0.5))
        carton((0.24, 0.17, 0.16), (0.36, -0.16, 0), 0.5, open_=True, seed=2)
        with group((0.30, 0.34, 0.034), (pi / 2, 0, 1.2)):
            bottle(0, 0, 0, 0.034, 0.27, "MAT_FnGlassAmber")
    seat_down()


def wheelbarrow():
    """Carretó de paleta: safata embotida, bastidor de tub i roda de goma."""
    paint = "MAT_FnSafeGreen"

    def lay(z, k, dz=0.0, slope=0.10):
        """Safata més fonda del darrere, amb el nas inclinat."""
        q = []
        for x, y, _ in oval(0.62 * k, 0.86 * (k * 0.9 + 0.1), 0, 0.42, 36):
            y += 0.05 - (1 - k) * 0.12
            q.append((x * (1 - 0.16 * (y + 0.4)), y, z + slope * y + dz))
        return q
    rings = [lay(0.36, 0.62), lay(0.375, 0.69), lay(0.47, 0.86), lay(0.585, 0.985), lay(0.590, 1.02), lay(0.600, 1.02), lay(0.600, 0.975), lay(0.475, 0.845), lay(0.385, 0.68), lay(0.370, 0.60)]
    stack_hull(rings, paint)
    rods([lay(0.594, 1.02)], 0.0085, paint, 6, True)
    # Runa i terra a dins
    from mathutils import noise

    def heap(u, v):
        a, r = tau * u, 0.985 * v
        x, y = 0.235 * r * abs(cos(a)) ** 0.6 * (1 if cos(a) > 0 else -1), -0.01 + 0.325 * r * abs(sin(a)) ** 0.6 * (1 if sin(a) > 0 else -1)
        return Vector((x, y, 0.482 + 0.08 * y + 0.085 * (1 - v * v) + 0.030 * noise.noise(Vector((x * 9, y * 9, 2))) * (1 - v ** 6)))
    sheet(heap, 28, 9, 0.012, "MAT_FnSoil", 60)
    for i, (x, y, s) in enumerate(((0.10, 0.12, 0.05), (-0.12, 0.05, 0.04), (0.03, 0.21, 0.035), (-0.05, -0.17, 0.045))):
        box((s * 2.0, s * 1.3, s), (x, y, 0.548 + 0.008 * (i % 2)), "MAT_RvBrickPlain" if i % 2 else "MAT_RvConcrete", 0.006, (0.4 + i, 0.3 * i, i * 1.1))
    # Pala clavada
    with group((0.06, -0.10, 0.56), (0.62, 0.18, 0.15)):
        pipe([(0, 0, -0.02), (0, 0, 0.78)], 0.0155, "MAT_FnOak", 0, 10)
        pipe([(-0.06, 0, 0.80), (0.06, 0, 0.80)], 0.0135, "MAT_FnOak", 0, 10)
        cyl(0.019, 0.11, (0, 0, 0.03), IRON, segs=12)
        sheet(lambda u, v: Vector(((u - 0.5) * 0.21 * (1 - 0.55 * max(0, v - 0.55) ** 2 * 4), 0.10 * (u - 0.5) ** 2 - 0.02, 0.0 - 0.26 * v)), 6, 8, 0.004, IRON, 50)
    for s in (-1, 1):
        pipe([(s * 0.285, -0.98, 0.600), (s * 0.275, -0.72, 0.565), (s * 0.245, -0.34, 0.335), (s * 0.20, 0.20, 0.340), (s * 0.058, 0.56, 0.205)], 0.0155, IRON, 0.12, 12, 5)
        pipe([(s * 0.286, -0.99, 0.6015), (s * 0.279, -0.83, 0.580)], 0.0205, RUBBER, 0, 12)
        pipe([(s * 0.245, -0.40, 0.355), (s * 0.255, -0.42, 0.016), (s * 0.255, -0.28, 0.016), (s * 0.232, -0.13, 0.330)], 0.0125, IRON, 0.05, 10, 4)
        box((0.030, 0.10, 0.012), (s * 0.255, -0.35, 0.006), IRON, 0.003)
        rods([[(s * 0.205, 0.22, 0.345), (s * 0.175, 0.44, 0.60)]], 0.0085, IRON, 7)
        box((0.012, 0.036, 0.040), (s * 0.058, 0.56, 0.205), IRON, 0.004)
        for y in (-0.22, 0.12):
            cyl(0.010, 0.030, (s * (0.236 if y < 0 else 0.206), y, 0.357), IRON, segs=6)
    pipe([(-0.255, -0.35, 0.18), (0.255, -0.35, 0.18)], 0.009, IRON, 0, 8)
    disc_wheel(0.56, 0.190, 0.190, 0, 0.075, "MAT_FnYellow", 4, 1, None, 28)
    cyl(0.009, 0.150, (0, 0.56, 0.190), IRON, (0, pi / 2, 0), 10)
    cyl(0.024, 0.090, (0, 0.56, 0.190), "MAT_FnYellow", (0, pi / 2, 0), 14, 0.003)
    seat_down()


def wood_wheel(x, y, R, n=10, side=1, mat=OAK, iron=IRON):
    """Roda de carro: llanda de fusta en gavetes, cèrcol de ferro, raigs tornejats i botó amb anelles."""
    with group((x, y, R), (0, side * pi / 2, 0)):
        hoop([(R - 0.007, 0.024), (R, 0.022), (R, -0.022), (R - 0.007, -0.024)], iron, 40)
        hoop([(R - 0.005, 0.0205), (R - 0.052, 0.020), (R - 0.060, 0.014), (R - 0.060, -0.014), (R - 0.052, -0.020), (R - 0.005, -0.0205)], mat, 40)
        for i in range(n):
            a = tau * i / n
            with group((0, 0, 0), (0, 0, a)):
                turn([(0, 0.050), (0.018, 0.050), (0.015, 0.09), (0.0125, 0.15), (0.016, R - 0.085), (0.013, R - 0.050), (0, R - 0.050)], mat, (0, 0, 0.010), (0, pi / 2, 0), 8)
                if i % 2 == 0:
                    box((0.004, 0.050, 0.034), (R - 0.028, 0.0, 0.0145), iron, 0.0)
        turn([(0, -0.085), (0.045, -0.085), (0.050, -0.070), (0.056, -0.030), (0.064, 0.0), (0.060, 0.045), (0.045, 0.090), (0.040, 0.125), (0, 0.125)], mat, segs=22)
        for z, r in ((-0.066, 0.051), (0.048, 0.0605), (0.108, 0.043)):
            hoop([(r - 0.004, z - 0.009), (r + 0.004, z - 0.009), (r + 0.003, z + 0.009), (r - 0.006, z + 0.009)], iron, 22)
        turn([(0, 0.12), (0.022, 0.12), (0.022, 0.142), (0.015, 0.150), (0, 0.150)], iron, segs=12)


def sack(loc, rot, k=1.0, mat="MAT_RvBurlap"):
    """Sac ple lligat pel coll, estirat al llarg de Y."""
    with group(loc, rot, k):
        hull([(-0.30, 0.10, 0.06, 0.03, 0.06, 0.8), (-0.26, 0.12, 0.15, 0.08, 0.12, 0.7), (-0.05, 0.13, 0.19, 0.13, 0.13, 0.72), (0.16, 0.12, 0.16, 0.10, 0.12, 0.7), (0.24, 0.12, 0.05, 0.05, 0.05, 0.9), (0.27, 0.12, 0.035, 0.035, 0.035, 1.0), (0.34, 0.12, 0.085, 0.03, 0.04, 0.9)], mat, 3, 20)
        ring(0.040, 0.007, (0, 0.262, 0.12), "MAT_RvRope", (pi / 2, 0, 0), 14, 5)


def handcart():
    R, hw = 0.42, 0.44
    for s in (-1, 1):
        wood_wheel(s * hw, 0.0, R, side=s)
        # Vares que fan de braç, arrodonides al cap
        pipe([(s * 0.29, 0.62, 0.52), (s * 0.29, -0.70, 0.52), (s * 0.25, -1.28, 0.60)], 0.026, OAK, 0.25, 10, 5, 0.021)
        plank((s * 0.335, 0.62, 0.70), (s * 0.335, -0.62, 0.70), 0.13, 0.020, (1, 0, 0), 7 + s, GREY)
        for y in (-0.55, 0.0, 0.55):
            bar((s * 0.316, y, 0.50), (s * 0.316, y, 0.79), 0.018, 0.045, OAK, 0.004)
            for z in (0.67, 0.73):
                cyl(0.007, 0.006, (s * 0.348, y, z), IRON, (0, pi / 2, 0), 8)
        pipe([(s * 0.27, -0.56, 0.52), (s * 0.29, -0.60, 0.012)], 0.020, OAK, 0, 8)
    box((0.62, 0.060, 0.065), (0, 0.0, 0.450), OAK, 0.008)
    cyl(0.018, 0.86, (0, 0, R), IRON, (0, pi / 2, 0), 12)
    for y in (-0.55, 0.55):
        box((0.60, 0.045, 0.045), (0, y, 0.522), OAK, 0.006)
    pipe([(-0.272, -0.575, 0.25), (0.272, -0.575, 0.25)], 0.013, OAK, 0, 8)
    pipe([(-0.255, -1.20, 0.590), (0.255, -1.20, 0.590)], 0.018, OAK, 0, 10)
    for i in range(6):
        plank((-0.262 + 0.105 * i, 0.64, 0.558), (-0.262 + 0.105 * i, -0.63, 0.558), 0.100, 0.020, (0, 0, 1), 30 + i, GREY)
    plank((-0.325, 0.640, 0.70), (0.325, 0.640, 0.70), 0.13, 0.020, (0, 1, 0), 44, GREY)
    sack((-0.10, 0.28, 0.555), (0.05, 0, 0.35))
    sack((0.10, -0.24, 0.560), (0.0, 0.08, -1.2), 0.92, "MAT_RvCanvasSand")
    sheet(lambda u, v: Vector(((u - 0.5) * 0.30 - 0.12, -0.46 - 0.12 * v + 0.02 * sin(u * 9), 0.60 + 0.012 * sin(u * 14 + v * 5) + 0.03 * v)), 12, 6, 0.022, "MAT_RvCanvasOlive")
    seat_down()


def donkey_cart():
    """Carro de reaprofitament: eix i rodes de cotxe, caixa de fusta amb baranes i vares per al ruc."""
    R, hw = 0.31, 0.72
    for s in (-1, 1):
        disc_wheel(-0.10, R, R, s * hw, 0.165, "MAT_FnRust" if s > 0 else "MAT_RvPaintCream", 4, s, None)
        cyl(0.055, 0.10, (s * (hw - 0.07), -0.10, R), IRON, (0, pi / 2, 0), 16, 0.004)
        for i in range(4):
            l = 0.40 - i * 0.09
            sheet(lambda u, v, l=l, i=i, s=s: Vector((s * 0.50 + (v - 0.5) * 0.055, -0.10 + (2 * u - 1) * l, 0.372 - 0.0085 * i + 0.075 * (2 * u - 1) ** 2 * (l / 0.40) ** 2)), 12, 1, 0.007, IRON, 40)
        for e in (-1, 1):
            bar((s * 0.50, -0.10 + e * 0.395, 0.435), (s * 0.50, -0.10 + e * 0.395, 0.515), 0.050, 0.016, IRON)
            cyl(0.012, 0.075, (s * 0.50, -0.10 + e * 0.395, 0.447), IRON, (0, pi / 2, 0), 10)
        for e in (-0.05, 0.05):
            pipe([(s * 0.50 - 0.036, -0.10 + e, 0.40), (s * 0.50 - 0.036, -0.10 + e, 0.25), (s * 0.50 + 0.036, -0.10 + e, 0.25), (s * 0.50 + 0.036, -0.10 + e, 0.40)], 0.007, IRON, 0.02, 6, 3)
        # Llarguer i vara llarga, corbada enfora
        box((0.075, 1.94, 0.085), (s * 0.50, -0.10, 0.553), OAK, 0.010)
        pipe([(s * 0.42, 0.30, 0.560), (s * 0.42, 0.95, 0.590), (s * 0.34, 1.70, 0.80), (s * 0.30, 2.62, 0.86)], 0.036, OAK, 0.5, 12, 7, 0.026)
        with group((s * 0.302, 2.50, 0.857)):
            ring(0.034, 0.006, (0, 0, 0), IRON, (pi / 2, 0, 0), 16, 6)
            ring(0.026, 0.005, (0, 0, -0.056), IRON, (0, pi / 2, 0), 14, 6)
        for j, z in enumerate((0.72, 0.87, 1.02)):
            if s > 0 and j == 1:
                plank((s * 0.600, -1.05, z), (s * 0.600, 0.10, z - 0.03), 0.115, 0.022, (1, 0, 0), 71, GREY, 0.09)
                continue
            plank((s * 0.600, -1.07, z), (s * 0.600, 0.87, z), 0.115, 0.022, (1, 0, 0), 50 + j * 2 + s, GREY, 0.03)
        for y in (-1.0, -0.40, 0.22, 0.80):
            bar((s * 0.566, y, 0.515), (s * 0.572, y, 1.10), 0.045, 0.060, OAK, 0.006)
            for z in (0.72, 1.02):
                cyl(0.010, 0.008, (s * 0.614, y, z), IRON, (0, pi / 2, 0), 8)
        # Fanal penjat i corretja
    pipe([(-0.80, -0.10, R), (0.80, -0.10, R)], 0.026, IRON, 0, 12)
    for y in (-0.98, -0.35, 0.28, 0.80):
        box((1.06, 0.06, 0.05), (0, y, 0.620), OAK, 0.006)
    for i in range(9):
        plank((-0.496 + 0.124 * i, -1.08, 0.657), (-0.496 + 0.124 * i, 0.87, 0.657), 0.118, 0.022, (0, 0, 1), 80 + i, GREY, 0.03)
    for j, z in enumerate((0.735, 0.875)):
        plank((-0.585, 0.885, z), (0.585, 0.885, z), 0.115, 0.022, (0, 1, 0), 90 + j, GREY, 0.02)
    # Seient del carreter
    plank((-0.62, 0.66, 1.115), (0.62, 0.66, 1.115), 0.27, 0.028, (0, 0, 1), 97, OAK, 0.02)
    sheet(lambda u, v: Vector(((u - 0.5) * 0.62 - 0.10, 0.66 + (v - 0.5) * 0.31, 1.143 + 0.008 * sin(u * 11) * sin(v * 7) - 0.05 * max(0, abs(2 * v - 1) - 0.84) / 0.16)), 14, 10, 0.016, "MAT_FnBlanket")
    # Barra per lligar-hi l'animal i peu de repòs
    pipe([(-0.42, 1.02, 0.60), (0.42, 1.02, 0.60)], 0.026, OAK, 0, 10)
    pipe([(-0.05, 0.93, 0.56), (-0.05, 1.05, 0.30), (-0.05, 1.10, 0.012)], 0.022, OAK, 0.1, 8, 3)
    box((0.10, 0.06, 0.07), (-0.05, 0.925, 0.565), OAK, 0.006)
    # Càrrega de palla i un bidó
    for i, (x, y, z, r) in enumerate(((-0.24, -0.72, 0.670, 0.05), (0.30, -0.66, 0.670, -0.08), (0.02, -0.70, 0.985, 0.25))):
        with group((x, y, z), (0, 0, r)):
            from furn_lib import cushion
            cushion((0.46, 0.66, 0.31), (0, 0, 0.155), "MAT_RvStraw", 0.03, r=0.028, wrinkle=0.014, n=14, seed=i)
            for q in (-0.17, 0.17):
                rods([[(-0.238, q, 0.03), (-0.238, q, 0.29), (-0.19, q, 0.325), (0.19, q, 0.325), (0.238, q, 0.29), (0.238, q, 0.03)]], 0.004, "MAT_RvRope", 5)
    seat_down()


def improvised_wheelchair():
    """Cadira de menjador muntada sobre un bastidor de tub amb rodes de bicicleta i de carretó."""
    wood, R = "MAT_FnWalnut", 0.31
    # Mira cap a +Y com els vehicles.
    seat = 0.50
    from furn_lib import cushion
    for s in (-1, 1):
        # Potes de darrere que pugen fins al respatller
        pipe([(s * 0.185, -0.235, 0.20), (s * 0.185, -0.215, seat), (s * 0.180, -0.300, 0.98)], 0.018, wood, 0.18, 10, 5, 0.014)
        turn([(0, 0.20), (0.013, 0.20), (0.017, 0.26), (0.014, 0.34), (0.019, 0.42), (0.019, 0.475), (0, 0.475)], wood, (s * 0.185, 0.185, 0), segs=12, smooth=2)
        bar((s * 0.185, -0.215, 0.462), (s * 0.185, 0.185, 0.462), 0.050, 0.022, wood, 0.003)
        # Bastidor soldat
        pipe([(s * 0.225, -0.27, 0.60), (s * 0.225, -0.23, 0.33), (s * 0.225, 0.20, 0.33), (s * 0.225, 0.33, 0.20), (s * 0.225, 0.40, 0.105)], 0.0125, RUST, 0.06, 10, 4)
        pipe([(s * 0.225, -0.10, 0.33), (s * 0.225, -0.10, 0.70), (s * 0.225, 0.17, 0.70), (s * 0.225, 0.19, 0.33)], 0.0105, RUST, 0.06, 10, 4)
        plank((s * 0.225, -0.14, 0.722), (s * 0.225, 0.20, 0.722), 0.052, 0.020, (0, 0, 1), 3 + s, wood, 0.0)
        bike_wheel(-0.10, R, R, s * 0.292, tw=0.034, n=28, hub=0.030)
        with group((s * 0.338, -0.10, R), (0, pi / 2, 0)):
            ring(R - 0.055, 0.0070, (0, 0, 0), CHROME, a=34, b=7)
            rods([[((R - 0.055) * cos(tau * i / 6), (R - 0.055) * sin(tau * i / 6), 0), ((R - 0.036) * cos(tau * i / 6), (R - 0.036) * sin(tau * i / 6), -s * 0.036)] for i in range(6)], 0.003, STEEL, 5)
        for q in (0.15, 0.40):
            ring(0.0215, 0.0035, (s * 0.205, -0.225 + (q - 0.15) * 0.1, q + 0.10), "MAT_FnTape", (0.1, 0, 0), 12, 5)
        # Rodetes del davant i reposapeus
        with group((s * 0.225, 0.29, 0), (0, 0, 0.35)):
            turn([(0, -0.012), (0.045, -0.012), (0.062, -0.009), (0.065, 0), (0.062, 0.009), (0.045, 0.012), (0, 0.012)], RUBBER, (0, -0.035, 0.065), (0, pi / 2, 0), 20)
            for q in (-1, 1):
                bar((q * 0.019, -0.035, 0.055), (q * 0.017, 0, 0.145), 0.026, 0.004, STEEL, 0.0)
            box((0.044, 0.044, 0.005), (0, 0, 0.146), STEEL, 0.001)
            cyl(0.006, 0.05, (0, -0.035, 0.065), IRON, (0, pi / 2, 0), 8)
            cyl(0.010, 0.10, (0, 0, 0.19), STEEL, segs=10)
        plank((s * 0.225 - s * 0.005, 0.42, 0.112), (s * 0.03, 0.42, 0.112), 0.13, 0.016, (0, -0.35, 1), 12 + s, "MAT_FnPine", 0.005)
        # Mànecs per empènyer: manillar serrat
        pipe([(s * 0.183, -0.262, 0.78), (s * 0.183, -0.300, 0.86), (s * 0.183, -0.42, 0.875)], 0.0110, CHROME, 0.04, 10, 4)
        pipe([(s * 0.183, -0.35, 0.8675), (s * 0.183, -0.43, 0.8755)], 0.0150, RUBBER, 0, 12)
        ring(0.021, 0.004, (s * 0.183, -0.262, 0.80), "MAT_FnTape", (0.15, 0, 0), 12, 5)
    pipe([(-0.292, -0.10, R), (0.292, -0.10, R)], 0.0095, IRON, 0, 10)
    pipe([(-0.225, 0.0, 0.33), (0.225, 0.0, 0.33)], 0.0115, RUST, 0, 9)
    for y in (-0.215, 0.185):
        bar((-0.185, y, 0.462), (0.185, y, 0.462), 0.022, 0.050, wood, 0.003)
    # Seient de boga amb coixí i respatller de travessers corbats
    hull([(-0.235, seat - 0.010, 0.195, 0.012, 0.012, 0.4), (0.0, seat - 0.014, 0.205, 0.010, 0.012, 0.4), (0.212, seat - 0.010, 0.210, 0.014, 0.012, 0.4)], "MAT_FnRush", 3, 20)
    cushion((0.38, 0.38, 0.055), (0, -0.01, seat + 0.026), "MAT_FnCheck", 0.45, r=0.026, piping="MAT_FnLinen", sag=0.012)
    for z, h in ((0.68, 0.042), (0.79, 0.042), (0.925, 0.075)):
        y0 = -0.215 - 0.085 * (z - seat) / 0.48
        sheet(lambda u, v, y0=y0, z=z, h=h: Vector(((u - 0.5) * 0.366, y0 - 0.040 * (1 - (2 * u - 1) ** 2), z + (v - 0.5) * h * (1 + 0.35 * (1 - (2 * u - 1) ** 2) * (h > 0.06)))), 12, 3, 0.014, wood, 50)
    sheet(lambda u, v: Vector(((u - 0.5) * 0.30, -0.335 + 0.050 * cos(pi * min(1, max(0, (v - 0.35) / 0.3))) * -1 - 0.012, 0.80 + 0.165 * (1 - abs(2 * v - 1) ** 3) + 0.004 * sin(u * 16))), 12, 14, 0.010, "MAT_FnBlanketWard")
    seat_down()
