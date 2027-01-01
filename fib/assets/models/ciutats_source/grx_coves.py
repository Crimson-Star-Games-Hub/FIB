"""Granada, coves del Sacromonte i vega: façana i interior de cova, sèquia, xiprer i magraner."""
from grx_parts import *  # noqa: F401,F403
from bcn_parts import bars

EARTH = "MAT_KcEarth"


def rough_grid(fn, nu, nv, mat, name, up=0, angle=70.0):
    """Làmina `fn(s, t)` amb s, t de 0 a 1; serveix per a terrenys i voltes excavades."""
    pts = [[fn(i / nu, j / nv) for i in range(nu + 1)] for j in range(nv + 1)]
    obj = one_sided([(pts[j][i], pts[j][i + 1], pts[j + 1][i + 1], pts[j + 1][i]) for j in range(nv) for i in range(nu)], mat, name, up)
    L._shade(obj, angle)
    return obj


def prickly_pear(x, y, z, seed, n=9, size=0.36):
    """Figuera de moro: pales que broten l'una de l'altra, amb figues."""
    rng = Random(seed)
    tips = [(Vector((x, y, z - 0.05)), Vector((0, 0, 1)), size)]
    for i in range(n):
        p, d, s = tips.pop(0)
        a = rng.random() * tau
        pad(p, d, Vector((cos(a), sin(a), 0)), s, s * 0.74, 0.06, LEAF2 if i % 3 else LEAF, seed + i)
        for k in (-1, 1):
            face = Vector((cos(a), sin(a), 0))
            side = (face - d * face.dot(d)).normalized()
            tips.append((p + d.normalized() * s * 0.74 + side * k * s * 0.14, (d * 0.9 + side * k * rng.uniform(0.4, 0.9) + Vector((0, 0, 0.35))).normalized(), s * rng.uniform(0.74, 0.92)))
    for p, d, s in tips[:6]:
        core(0.045, p + d * 0.02, "MAT_KcClothRed", 1.5)


def agave(x, y, z, r, seed):
    """Atzavara: roseta de fulles gruixudes i punxegudes."""
    rng = Random(seed)
    for i in range(13):
        a, e = i * 2.4, 0.35 + 0.85 * i / 13
        d = Vector((cos(a) * cos(e), sin(a) * cos(e), sin(e)))
        g = Vector((-sin(a), cos(a), 0))
        up, l = g.cross(d) * -1, r * rng.uniform(0.85, 1.1)
        rows = []
        for t, w, h in ((0.0, 0.07, 0.05), (0.35, 0.10, 0.05), (0.75, 0.055, 0.03), (1.0, 0.004, 0.004)):
            c = Vector((x, y, z)) + d * l * t + Vector((0, 0, 0.10 * l * sin(pi * t)))
            rows.append([c + g * w * k * r / 0.6 + up * q * r / 0.6 for k, q in ((-1, 0.03), (0, -h), (1, 0.03), (0, 0.0))])
        L._shade(add(loft(rows, "Atzavara", LEAF2)), 40.0)


@asset("GRX_CuevaFachada", "Façana de cova", "edifici", "granada", budget=15000)
def cova_facana():
    """Casa cova de 9 m de front i 5 m de fons: façana emblanquinada contra el turó, xemeneia que surt de terra i esplanada."""
    W, D = 4.5, 5.0

    def height(x, y):
        """Turó: arrenca just per sobre de la façana i s'arrodoneix als costats i al darrere."""
        k = min(1.0, max(0.0, (y + 0.1) / 2.6))
        side = max(0.0, 1 - (abs(x) / (W + 0.02)) ** 4)
        back = max(0.0, 1 - max(0.0, (y - 2.6) / (D - 2.6)) ** 2.4)
        return (3.05 + 1.35 * sin(k * pi / 2)) * side ** 0.55 * back ** 0.75

    def ground(x, y):
        """Alçada del turó amb els bonys, per assentar-hi les plantes i la xemeneia."""
        h = height(x, y)
        return h + (noise.noise(Vector((x * 0.9, y * 0.9, 3))) * 0.34 + noise.noise(Vector((x * 2.7, y * 2.7, 7))) * 0.11) * min(1.0, h / 0.8)

    def hill(s, t):
        x = -W + 2 * W * s
        y = 0.02 + (D - 0.02) * t
        n = noise.noise(Vector((x * 0.9, y * 0.9, 3))) * 0.34 + noise.noise(Vector((x * 2.7, y * 2.7, 7))) * 0.11
        h = height(x, y)
        edge = min(1.0, h / 0.8) * (0.25 if t == 0 else 1.0)
        return (x + n * 0.4 * edge * (0 if t == 0 else 1), y + (0 if t == 0 else n * 0.3), max(-0.12, h + n * edge) if h > 0.02 else -0.12)
    rough_grid(hill, 30, 18, EARTH, "Turo", 1)
    # Façana: contorn suau que segueix el turó, encalada moltes vegades
    def top(u):
        return 2.55 + 0.62 * cos(u / 4.4 * 1.45) + 0.05 * sin(u * 2.3)
    door, zs = 0.0, 1.62
    holes = [portal_hole(door, 1.0, zs, "mig"), arched_hole(-2.15, 1.0, 0.62, 1.55), arched_hole(2.05, 1.05, 0.55, 1.50)]
    add(wall("s", -4.05, 4.05, 0, 2.6, -0.42, 0.10, LIME, holes, lambda u: top(u) - 2.6, 0.0, [-4.05 + 0.45 * i for i in range(19)]))
    portal("s", door, -0.42, 0.10, 1.0, zs, "mig", mat=LIME, both=False, n=14)
    arch_band("s", [(door + a, zs + b) for a, b in arc_curve("mig", 1.0)], 0.10, 0.13, 0.05, BLUE_T, zs)
    for u, z, i, q in ((-2.15, 1.0, 0.62, 1.55), (2.05, 1.05, 0.55, 1.50)):
        arched_window("s", u, z, i, q, 0.10, 0.42, "mig", "vidre", LIME, False, n=10, sill=BRICK, band=0.10)
        reixa("s", u, 0.10, z + 0.42, i + 0.06, 0.95)
    # Cresta encalada i contraforts rodons
    L._shade(add(loft([[(u, -0.10 - 0.02 + 0.30 * cos(tau * k / 8), top(u) + 0.02 + 0.13 * sin(tau * k / 8)) for k in range(8)] for u in [-4.05 + 0.45 * i for i in range(19)]], "Cresta", LIME)), 60.0)
    for s in (-1, 1):
        L._shade(add(loft([[(s * 4.05 + r * cos(tau * k / 10), 0.05 + r * 0.9 * sin(tau * k / 10), z) for k in range(10)] for r, z in ((0.62, 0.0), (0.55, 0.9), (0.44, 1.8), (0.24, top(4.05) + 0.1))], "Contrafort", LIME)), 60.0)
    # Boca fosca, cortina de tires i llum de dins
    f("s", 0, -0.75, 1.1, 1.3, 0.05, 2.4, DARK, 0.0)
    for s in (-1, 1):
        f("e" if s < 0 else "w", 0.55, -0.60, 1.1, 0.4, 0.05, 2.4, LIME, 0.0)
    rng = Random(2)
    many("s", [(-0.46 + 0.077 * i, -0.24 + 0.02 * (i % 2), 1.12 + 0.02 * rng.random(), 0.062, 0.018, 2.06) for i in range(13) if i not in (5, 6)], "MAT_KcClothRed", 1.0)
    f("s", 0, -0.24, 2.10, 1.0, 0.04, 0.04, IRON, 0.0)
    anchor("door", (0, -0.10, 0), 0, 1.0, 2.1)
    # Xemeneia blanca que surt del turó
    cx, cy = 1.7, 2.1
    zc = ground(cx, cy)
    turn([(0.46, -0.5), (0.42, 0.55), (0.34, 1.15), (0.38, 1.2), (0.38, 1.3), (0.20, 1.32), (0.20, 1.1)], LIME, (cx, cy, zc), segs=14, angle=50)
    for k in range(4):
        a = pi / 4 + pi / 2 * k
        f("s", cx + 0.27 * cos(a), -(cy + 0.27 * sin(a)), zc + 1.38, 0.09, 0.09, 0.22, BRICK, 0.0)
    turn([(0, 0.26), (0.46, 0.0), (0.46, -0.04), (0, -0.02)], ROOF, (cx, cy, zc + 1.50), segs=14, angle=30)
    anchor("smoke", (cx, cy, zc + 1.8))
    turn([(0.16, -0.4), (0.14, 0.45), (0.20, 0.5), (0.20, 0.58), (0, 0.62)], LIME, (-2.3, 2.5, ground(-2.3, 2.5)), segs=10, angle=50)
    # Panell petit de vidre turquesa: l'energia de la cova
    px, py = -0.6, 1.5
    pz = ground(px, py)
    for s in (-1, 1):
        f("s", px + s * 0.5, -py, pz + 0.05, 0.05, 0.05, 1.4, BRASS, 0.0)
    add(loft([[(px + a, py - 0.45 + b, pz + 0.42 + b * 0.55 + d) for a, b in ((-0.75, 0), (0.75, 0), (0.75, 0.9), (-0.75, 0.9))] for d in (0.0, 0.05)], "Panell", BRASS))
    add(loft([[(px + a, py - 0.45 + b, pz + 0.42 + b * 0.55 + d) for a, b in ((-0.70, 0.05), (0.70, 0.05), (0.70, 0.85), (-0.70, 0.85))] for d in (0.04, 0.062)], "Vidre", "MAT_KcGlazeTurquoise"))
    # Esplanada empedrada, banc, testos i ceràmica penjada
    add(L.box((8.4, 2.2, 0.14), (0, -1.15, 0.05), mat_name=ALAB, bevel=0.0))
    pebbles(lambda x, y: 0 if abs(((x + y + 20) % 1.2) - 0.6) < 0.09 or abs(((x - y + 20) % 1.2) - 0.6) < 0.09 else 1, -4.05, 4.05, -2.12, -0.22, 0.122, 0.20, 0.034, 3)
    solid((8.4, 2.2, 0.14), (0, -1.15, 0.05))
    f("s", -2.15, 0.36, 0.42, 1.7, 0.50, 0.10, LIME, 0.03)
    f("s", -2.15, 0.34, 0.20, 1.6, 0.42, 0.40, LIME, 0.03)
    solid((1.7, 0.5, 0.48), (-2.15, -0.36, 0.24))
    for i, (u, z) in enumerate(((-0.95, 1.9), (-1.0, 1.45), (0.98, 1.95), (1.05, 1.5), (3.0, 1.75), (-3.2, 1.7))):
        flowerpot(place("s", u, 0.24, 0)[0], place("s", u, 0.24, 0)[1], z - 0.2, 0.11, i, BLUE_T if i % 2 else None, "MAT_KcClothRed", 26)
        add(bar3(place("s", u - 0.13, 0.24, z - 0.06), place("s", u + 0.13, 0.24, z - 0.06), 0.26, 0.012, IRON, 0.0))
    star_lamp((1.35, -0.36, 2.15), 0.14, rod=0.0)
    add(bar3((1.35, 0.0, 2.42), (1.35, -0.40, 2.42), 0.03, 0.03, IRON, 0.0))
    add(bar3((1.35, -0.36, 2.43), (1.35, -0.36, 2.28), 0.015, 0.015, IRON, 0.0))
    for x, y, s, n in ((-3.3, 1.0, 3, 9), (3.4, 1.0, 6, 10), (0.7, 2.5, 9, 5)):
        prickly_pear(x, y, ground(x, y) - 0.12, s, n, 0.38)
    for x, y, r, s in ((-1.9, 1.0, 0.6, 1), (2.7, 0.9, 0.5, 4), (-3.0, -1.9, 0.42, 5)):
        agave(x, y, (ground(x, y) - 0.10 if y > 0 else 0.10) + 0.03, r, s)
    solid((8.2, 0.55, 2.9), (0, 0.22, 1.45))
    for a, b, h in ((0.4, 2.8, 3.6), (2.8, 4.0, 2.7)):
        solid((7.2, b - a, h), (0, (a + b) / 2, h / 2))
    anchor("npc", (-1.0, -1.3, 0.13))


@asset("GRX_CuevaInterior", "Interior de cova, mòdul", "modul", "granada", budget=9000)
def cova_interior():
    """Volta excavada de 4 × 4 m i 2,7 m d'alt, oberta davant i darrere; es repeteix en Y. Un costat és rebost i l'altre servidors."""
    W, H = 2.0, 2.7
    prof = [(-1.86, 0.0), (-1.93, 0.55), (-1.92, 1.1), (-1.80, 1.62), (-1.48, 2.12), (-0.98, 2.48), (-0.42, 2.66), (0.18, 2.69), (0.76, 2.58), (1.30, 2.28), (1.68, 1.80), (1.88, 1.25), (1.94, 0.6), (1.86, 0.0)]

    def vault(s, t):
        q = s * (len(prof) - 1)
        i = min(int(q), len(prof) - 2)
        (x0, z0), (x1, z1) = prof[i], prof[i + 1]
        x, z = x0 + (x1 - x0) * (q - i), z0 + (z1 - z0) * (q - i)
        y = -2 + 4 * t
        n = noise.noise(Vector((x * 1.8, y * 1.8, z * 1.8))) * 0.16 * sin(pi * t) * min(1, z / 0.4)
        k = 1 - n / 1.6
        return (x * k, y, z * (1 - n / 2.4))
    rough_grid(vault, 26, 14, LIME, "Volta", 0, 80.0).data.flip_normals()
    obj = P[-1]
    for p in obj.data.polygons:
        c = p.center
        want = Vector((-c.x, 0, 1.2 - c.z))
        obj.data.attributes[L.FACING].data[p.index].vector = want
    # Terra i dors de la volta (perquè es vegi bé des de fora)
    f("s", 0, 0, 0.0, 4.0, 4.0, 0.10, "MAT_RoofTile", 0.0)
    out = [(-2.0, 0.0), (-2.0, 2.0), (-1.4, 2.62), (-0.5, 2.92), (0.6, 2.92), (1.4, 2.66), (2.0, 2.1), (2.0, 0.0)]
    ends = []
    for y, s in ((-2.0, 1), (2.0, -1)):
        # Boca: anella entre la volta i el terreny
        inner = [vault(i / 13, 0 if s > 0 else 1) for i in range(14)]
        outer = []
        for x, _, z in inner:
            if z < 1.0:
                outer.append((2.0 if x > 0 else -2.0, y, z))
                continue
            a = atan2(z - 0.9, x)
            d = Vector((cos(a), sin(a)))
            best = 9.0
            for (xa, za), (xb, zb) in zip(out, out[1:]):
                ex, ez = xb - xa, zb - za
                det = d.x * ez - d.y * ex
                if abs(det) > 1e-6:
                    r = (xa * ez - (za - 0.9) * ex) / det
                    v = (xa * d.y - (za - 0.9) * d.x) / det
                    if r > 0 and -0.01 <= v <= 1.01:
                        best = min(best, r)
            outer.append((d.x * best, y, max(0.0, 0.9 + d.y * best)))
        ends.append(outer)
        ring_ = one_sided([(inner[i], inner[i + 1], outer[i + 1], outer[i]) for i in range(13)], EARTH, "Boca", 0)
        for p in ring_.data.polygons:
            ring_.data.attributes[L.FACING].data[p.index].vector = (0, -s, 0)
    a, b = ends
    one_sided([(a[i], a[i + 1], b[i + 1], b[i]) for i in range(13)], EARTH, "Dors", 1)
    # Costat esquerre: fornícules excavades amb pots i ceràmica
    for k, (y, z) in enumerate(((-0.95, 1.0), (0.75, 1.0))):
        c = [(y + a, z + 0.36 + b) for a, b in arc_curve("mig", 0.78)]
        arch_band("e", c, -1.90, 0.09, 0.27, LIME, 0.36)
        back = sorted(((y + a, z + 0.34 + b) for a, b in arc_curve("mig", 0.84)), key=lambda q: -q[0])
        one_sided([[(-1.77, u, w) for u, w in [(y - 0.42, z - 0.02), (y + 0.42, z - 0.02)] + back]], T_LACE, "Fons")
        f("e", y, -1.75, z - 0.03, 1.10, 0.36, 0.07, WOODDARK, 0.0)
        for i in range(4):
            x, yy = -1.665, y - 0.27 + 0.18 * i
            h = (0.26, 0.20, 0.30, 0.18)[(i + k) % 4]
            turn([(0.05, 0), (0.085, h * 0.35), (0.07, h * 0.75), (0.04, h * 0.85), (0.05, h), (0, h)], (BLUE_T, ROOF, "MAT_KcGlassAmber", T_WAVE)[(i + k) % 4], (x, yy, z + 0.005), segs=8)
    # Banc corregut amb estora
    f("e", 0, -1.62, 0.24, 3.3, 0.50, 0.40, LIME, 0.04)
    f("e", 0.2, -1.60, 0.46, 2.2, 0.44, 0.05, "MAT_KcClothRed", 0.015)
    solid((0.55, 3.3, 0.48), (-1.66, 0, 0.24))
    # Costat dret: tres armaris de servidors fets amb la fresca de la cova
    for i, y in enumerate((-1.10, -0.28, 0.54)):
        f("w", y, -1.40, 0.92, 0.74, 0.52, 1.72, WOODDARK, 0.015)
        f("w", y, -1.125, 0.92, 0.62, 0.03, 1.58, DARK, 0.0)
        many("w", [(y, -1.10, 0.30 + 0.20 * k, 0.56, 0.03, 0.13) for k in range(7)], WOOD, 0.96)
        many("w", [(y - 0.20 + 0.10 * ((k * 3 + i) % 4), -1.08, 0.30 + 0.20 * k, 0.035, 0.012, 0.03) for k in range(7)], "MAT_KcLampTurquoise", 1.0)
        star_plate("w", y, -1.13, 1.69, 0.06, 0.02, BRASS)
        pipe([(1.40, y, 1.76), (1.40, y, 2.02), (1.30, y + 0.02, 2.18)], 0.035, BRASS, 0.06, 8)
        solid((0.55, 0.76, 1.8), (1.40, y, 0.9))
    # Conducte de llautó al llarg de la volta i dos fanals
    pipe([(1.24, -2.0, 2.16), (1.24, 2.0, 2.16)], 0.055, BRASS, 0.0, 10)
    for y in (-1.6, 0.0, 1.6):
        add(bar3((1.24, y, 2.14), (1.42, y, 2.24), 0.05, 0.03, IRON, 0.0))
    turn([(0, 0), (0.24, 0), (0.33, 0.30), (0.31, 0.62), (0.16, 0.80), (0.18, 0.88), (0, 0.88)], ROOF, (1.52, 1.45, 0.05), segs=14)
    solid((0.6, 0.6, 0.9), (1.52, 1.45, 0.5))
    star_lamp((0.0, -0.9, 2.05), 0.15, rod=0.55)
    star_lamp((0.0, 1.1, 2.05), 0.15, rod=0.55)
    f("s", 0, 0, 0.056, 1.5, 3.2, 0.015, "MAT_KcClothRed", 0.0)
    f("s", 0, 0, 0.064, 1.1, 2.8, 0.012, "MAT_KcSandbag", 0.0)
    solid((4, 4, 0.10), (0, 0, 0.0))
    for s in (-1, 1):
        solid((0.16, 4, 2.0), (s * 1.92, 0, 1.0))
    solid((4, 4, 0.30), (0, 0, 2.78))


@asset("GRX_AcequiaArqueta", "Arqueta de sèquia", "modul", "granada", budget=5000)
def arqueta():
    """Final de sèquia: bassa de pedra d'1,8 × 1,9 m que recull l'aigua i l'enfonsa per una reixa. La sèquia hi entra per -X, a 0,9 m del centre."""
    for (x, y, w, d) in ((0.78, 0, 0.24, 1.9), (0, 0.83, 1.8, 0.24), (0, -0.83, 1.8, 0.24), (-0.78, 0.63, 0.24, 0.64), (-0.78, -0.63, 0.24, 0.64)):
        add(L.box((w, d, 0.66), (x, y, 0.23), mat_name=RUBBLE, bevel=0.0))
        add(L.box((w + 0.10, d + 0.10 * (w > 1), 0.09), (x, y, 0.60), mat_name=ALAB, bevel=0.015, segs=1))
        solid((w + 0.08, d, 0.68), (x, y, 0.30))
    add(L.box((1.5, 1.5, 0.12), (0, 0, -0.06), mat_name=RUBBLE, bevel=0.0))
    add(L.box((1.4, 1.5, 0.015), (0, 0, 0.13), mat_name="MAT_KcGlassWaterShallow", bevel=0.0))
    solid((1.5, 1.5, 0.14), (0, 0, -0.05))
    # Llengua per on cau l'aigua i reixa de ferro que n'atura les fulles
    add(L.box((0.34, 0.62, 0.06), (-0.76, 0, 0.13), mat_name=ALAB, bevel=0.012, segs=1))
    bars([[(0.50, -0.62 + 0.124 * i, 0.06), (0.24, -0.62 + 0.124 * i, 0.50)] for i in range(11)] + [[(0.24, -0.66, 0.50), (0.24, 0.66, 0.50)], [(0.37, -0.66, 0.28), (0.37, 0.66, 0.28)]], 0.022, "MAT_KcCastIron")
    rng = Random(12)
    pts = [((rng.choice((-1, 1)) * rng.uniform(0.95, 1.1), rng.uniform(-0.9, 0.9), -0.03), (0, 0, 2.2)) for _ in range(40)] + [((rng.uniform(-0.8, 0.8), rng.choice((-1, 1)) * rng.uniform(0.98, 1.1), -0.03), (0, 0, 2.2)) for _ in range(40)]
    leaves(pts, LEAF2, (0.14, 0.30), 3, 0.03, 0.16)


@asset("GRX_Acequia", "Sèquia amb comporta", "modul", "granada", budget=8000)
def sequia():
    """Tram de 4 m de sèquia de la vega (es repeteix en X) amb comporta de volant i un partidor cap al bancal."""
    # Calaix de pedra
    for s in (-1, 1):
        parts = ((-2.0, 2.0),) if s > 0 else ((-2.0, 0.55), (1.15, 2.0))
        for a, b in parts:
            f("s", (a + b) / 2, s * 0.62, 0.20, b - a, 0.24, 0.60, RUBBLE, 0.0)
            n = max(1, round((b - a) / 0.55))
            for i in range(n):
                f("s", a + (b - a) * (i + 0.5) / n, s * 0.62, 0.53 + 0.008 * (i % 2), (b - a) / n - 0.015, 0.34, 0.09, ALAB, 0.015)
            solid((b - a, 0.34, 0.68), ((a + b) / 2, -s * 0.62, 0.24))
    f("s", 0, 0, -0.05, 4.0, 1.05, 0.10, RUBBLE, 0.0)
    f("s", -0.55, 0, 0.36, 2.9, 1.02, 0.015, "MAT_KcGlassWaterShallow", 0.0)
    f("s", 1.46, 0, 0.17, 1.08, 1.02, 0.015, "MAT_KcGlassWaterShallow", 0.0)
    solid((4, 1.1, 0.12), (0, 0, -0.04))
    # Terra a banda i banda, amb herba i joncs
    rng = Random(5)
    for s in (-1, 1):
        def bank(a, b, s=s):
            x, y = -2 + 4 * a, s * (0.74 + 0.86 * b)
            return (x, y, 0.46 * (1 - b ** 1.6) + noise.noise(Vector((x * 1.4, y * 2, 2))) * 0.07 * (0 if b in (0, 1) or a in (0, 1) else 1) - 0.04)
        rough_grid(bank, 16, 5, EARTH, "Marge", 1)
        pts = {LEAF: [], LEAF2: []}
        for i in range(190):
            x, b = rng.uniform(-1.95, 1.95), rng.random() ** 1.3
            if s > 0 and abs(x - 0.85) < 0.45:
                continue
            pts[LEAF if i % 3 == 0 else LEAF2].append(((x, s * (0.80 + 0.74 * b), 0.44 * (1 - b ** 1.6) - 0.05), (0, 0, 2.2)))
        for mat, rows in pts.items():
            leaves(rows, mat, (0.16, 0.36), 7 + s, 0.03, 0.16)
        solid((4, 0.5, 0.4), (0, s * 0.98, 0.18))
    # Comporta: bastidor de pedra, fulla de llautó i volant
    for s in (-1, 1):
        f("s", 0.90, s * 0.58, 0.80, 0.20, 0.20, 1.30, ALAB, 0.02)
        f("s", 0.90, s * 0.46, 0.75, 0.08, 0.06, 1.2, BRASS, 0.0)
    f("s", 0.90, 0, 1.50, 0.26, 1.48, 0.16, ALAB, 0.02)
    f("s", 0.90, 0, 0.62, 0.045, 0.90, 0.80, BRASS, 0.0)
    for z in (0.36, 0.62, 0.88):
        f("s", 0.90, 0, z, 0.07, 0.86, 0.05, BRASS, 0.0)
    star_plate("w", 0, -0.875, 0.74, 0.12, 0.03, TURQ)
    turn([(0.035, 0), (0.035, 1.02)], BRASS, (0.90, 0, 0.98), segs=8)
    turn([(0.10, 0), (0.08, 0.10), (0.05, 0.12)], IRON, (0.90, 0, 1.58), segs=10)
    ring(0.24, 0.022, (0.90, 0, 1.88), BRASS)
    for i in range(4):
        a = pi / 4 * i
        add(bar3((0.90 - 0.24 * cos(a), -0.24 * sin(a), 1.88), (0.90 + 0.24 * cos(a), 0.24 * sin(a), 1.88), 0.022, 0.022, BRASS, 0.0))
    ball(0.04, (0.90 + 0.24, 0, 1.93), TURQ, (1, 1, 1.3), 6)
    solid((0.26, 1.48, 1.6), (0.90, 0, 0.8))
    # Partidor: boca lateral amb tauleta de fusta alçada i canal cap a l'hort
    f("n", 0.85, 1.05, 0.09, 0.62, 1.10, 0.16, RUBBLE, 0.0)
    f("n", 0.85, 1.05, 0.18, 0.40, 1.10, 0.02, "MAT_KcGlassWaterShallow", 0.0)
    for q in (-1, 1):
        f("n", 0.85 + q * 0.27, 1.05, 0.22, 0.10, 1.10, 0.16, ALAB, 0.0)
        f("n", 0.85 + q * 0.27, 0.62, 0.55, 0.07, 0.10, 0.60, WOODDARK, 0.0)
    f("n", 0.85, 0.62, 0.62, 0.50, 0.04, 0.40, WOODDARK, 0.0)
    f("n", 0.85, 0.62, 0.86, 0.66, 0.09, 0.07, WOODDARK, 0.0)
    # Passera
    f("s", -1.25, 0, 0.62, 0.62, 1.70, 0.09, ALAB, 0.02)
    solid((0.62, 1.7, 0.12), (-1.25, 0, 0.61))


@asset("GRX_Cipres", "Xiprer retallat", "natura", "granada", prop=True, budget=4000)
def xiprer():
    """Xiprer de 7 m retallat en columna, dins d'un escocell de pedra vuitavat de 1,5 m."""
    cypress(0, 0, 0.10, 6.9, 0.56, 11, 1150, False)
    for i in range(8):
        a = tau * (i + 0.5) / 8
        with group((0, 0, 0), (0, 0, a + pi / 2)):
            f("s", 0, 0.66, 0.10, 0.62, 0.17, 0.20, ALAB, 0.015)
            f("s", 0, 0.755, 0.09, 0.36, 0.02, 0.08, TURQ, 0.0)
    turn([(0, 0.0), (0.66, 0.0), (0.66, 0.10), (0.30, 0.15), (0, 0.17)], EARTH, (0, 0, 0), segs=8, angle=40)
    solid((0.95, 0.95, 5.2), (0, 0, 2.6))
    solid((1.45, 1.45, 0.20), (0, 0, 0.10))


@asset("GRX_Granado", "Magraner", "natura", "granada", prop=True, budget=20000)
def magraner():
    """Magraner de 3,4 m amb dos troncs torts, fruita vermella i algunes magranes obertes a terra."""
    rng = Random(21)
    GBARK = "MAT_CampBark"
    tips = []
    for base_, bend, top in (((-0.08, 0, 0), (-0.22, 0.05, 0.6), (-0.42, 0.10, 1.35)), ((0.10, 0.05, 0), (0.22, -0.04, 0.55), (0.36, -0.12, 1.25))):
        trunk([Vector(base_) - Vector((0, 0, 0.06)), Vector(bend), Vector(top)], [0.13, 0.095, 0.075], GBARK, 8, 0.16, 3 + len(tips), 4)
        for k in range(4):
            a = tau * k / 4 + rng.uniform(-0.4, 0.4) + len(tips)
            e = Vector(top) + Vector((cos(a) * rng.uniform(0.55, 0.9), sin(a) * rng.uniform(0.55, 0.9), rng.uniform(0.55, 1.1)))
            trunk([Vector(top) - Vector((0, 0, 0.08)), Vector(top).lerp(e, 0.5) + Vector((0, 0, 0.10)), e], [0.06, 0.042, 0.02], GBARK, 6, 0.12, k, 2)
            tips.append(e)
    for t in ((0, 0, 2.55), (-0.15, 0.2, 2.95), (0.5, 0.35, 2.4), (-0.6, -0.35, 2.3)):
        t = Vector(t)
        root = min((Vector((-0.42, 0.10, 1.28)), Vector((0.36, -0.12, 1.18))), key=lambda q: (q - t).length)
        trunk([root, root.lerp(t, 0.5) + Vector((0.04, 0, 0.06)), t], [0.055, 0.036, 0.016], GBARK, 6, 0.12, len(tips), 2)
        tips.append(t)
    # Branquillons fins i, al llarg de cadascun, fulles petites i ovalades
    rows = []
    for t in tips:
        for _ in range(12):
            d = Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.gauss(0.15, 0.75))).normalized()
            e = t + d * rng.uniform(0.36, 0.60) - Vector((0, 0, 0.06))
            add(bar3(t, e, 0.012, 0.012, GBARK, 0.0))
            for k in range(11):
                q = t.lerp(e, 0.18 + 0.84 * k / 10)
                rows.append((q, d * 0.7 + Vector((rng.gauss(0, 0.8), rng.gauss(0, 0.8), rng.gauss(0.1, 0.6)))))
    leafage(rows, 4, (0.15, 0.25), (LEAF, LEAF2, LEAF2), 0.03, shape=OVAL_LEAF)
    red = "MAT_KcSignRed"

    def pome(p, r):
        turn([(0, -r), (r * 0.62, -r * 0.80), (r, -r * 0.15), (r * 0.86, r * 0.48), (r * 0.30, r * 0.92), (r * 0.26, r * 1.12), (r * 0.42, r * 1.42), (0, r * 1.12)], red, p, segs=8, angle=50)
    for i in range(15):
        t = tips[i % len(tips)]
        a = rng.random() * tau
        p, r = t + Vector((cos(a) * 0.34, sin(a) * 0.34, -0.20 - 0.10 * rng.random())), rng.uniform(0.055, 0.072)
        pome(p, r)
        add(bar3(t, p + Vector((0, 0, r * 0.9)), 0.012, 0.012, GBARK, 0.0))
    for x, y in ((0.7, -0.5), (-0.5, -0.75), (0.95, 0.3)):
        pome(Vector((x, y, 0.11)), 0.064)
    turn([(1.15, -0.02), (0.95, 0.05), (0.4, 0.10), (0, 0.12)], EARTH, (0, 0, 0), segs=14, angle=60)
    solid((0.55, 0.4, 1.5), (0, 0, 0.75))
