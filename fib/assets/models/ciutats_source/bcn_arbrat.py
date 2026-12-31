"""Barcelona, carrer: plàtan, font de quatre figures i boca de metro amb escala."""
from bcn_carrer import *  # noqa: F401,F403
from bcn_carrer import whip
from casco_parts import fuse


def knot(p, r, mat, seed=0):
    """Nus de poda: bony irregular fos amb la branca."""
    return trunk([p + Vector((0, 0, -r * 1.1)), p + Vector((0.02, 0, -r * 0.5)), p + Vector((0, 0.02, r * 0.4)), p + Vector((0, 0, r * 1.15))], (r * 0.35, r, r * 1.02, r * 0.30), mat, 9, 0.22, seed, 2)


_figures = {}


def caryatid(loc, yaw, s, mat, pose=0):
    """Dona de 2 m a escala 1 amb túnica cenyida i un cistell al cap: `pose` tria la cama que avança i el braç alçat."""
    if pose not in _figures or _figures[pose].users == 0:
        k = 1 if pose else -1
        out = []
        # Túnica: plecs verticals que s'obren a baix, cintura marcada i cama avançada a sota
        rings = []
        for z, rx, ry, amp, cy in ((0.03, .250, .215, .030, .02), (0.10, .240, .205, .030, .02), (0.35, .205, .175, .026, .01), (0.62, .190, .165, .020, .0), (0.86, .192, .168, .012, .0),
                                   (0.96, .185, .160, .008, .0), (1.08, .150, .125, .004, -.01), (1.14, .135, .112, .0, -.01)):
            rings.append([(rx * (1 + amp / rx * cos(13 * tau * i / 78)) * cos(tau * i / 78) + 0.025 * k * sin(z * 2.2), ry * (1 + amp / ry * cos(13 * tau * i / 78)) * sin(tau * i / 78) + cy, z) for i in range(78)])
        out.append(loft(rings, "Tunica", mat))
        out.append(tube([(k * 0.085, -0.02, 0.95), (k * 0.10, -0.165, 0.56), (k * 0.10, -0.10, 0.10)], 0.105, mat, 5, 12, 0.055))
        for q, y in ((k, -0.20), (-k, -0.16)):
            out.append(tube([(q * 0.09, y + 0.14, 0.05), (q * 0.11, y - 0.02, 0.035)], 0.055, mat, 3, 8, 0.035))
        # Sobrefalda curta, cinturó i tors
        rings = []
        for z, rx, ry, amp in ((0.80, .222, .192, .016), (0.90, .212, .182, .012), (1.02, .176, .150, .006), (1.10, .150, .126, .0)):
            rings.append([((rx + amp * cos(17 * tau * i / 68)) * cos(tau * i / 68), (ry + amp * cos(17 * tau * i / 68)) * sin(tau * i / 68), z - 0.05 * abs(cos(tau * i / 68)) * (z < 0.95)) for i in range(68)])
        out.append(loft(rings, "Sobrefalda", mat))
        out.append(L.torus(0.132, 0.018, (0, -0.01, 1.13), (0, 0, 0), mat_name=mat, major_seg=20, minor_seg=6))
        prof = ((1.10, .138, .112, -.01), (1.20, .150, .118, -.012), (1.31, .172, .122, -.01), (1.42, .186, .112, .0), (1.49, .165, .090, .005), (1.54, .085, .068, .005), (1.60, .052, .052, .0), (1.70, .050, .052, -.005))
        out.append(loft([[(rx * cos(tau * i / 22), ry * sin(tau * i / 22) + cy, z) for i in range(22)] for z, rx, ry, cy in prof], "Tors", mat))
        for q in (-1, 1):
            out.append(L.sphere(0.072, (q * 0.074, -0.088, 1.315), mat_name=mat, scale=(1.0, 0.85, 1.0), segments=12, rings=8))
            out.append(tube([(q * 0.15, -0.02, 1.47), (q * 0.07, -0.13, 1.34), (0.0, -0.125, 1.16)], 0.016, mat, 4, 6))
        # Cap: rostre, nas, barbeta i cabell recollit
        out.append(L.sphere(0.098, (0, -0.012, 1.775), mat_name=mat, scale=(0.80, 0.95, 1.18), segments=16, rings=12))
        out.append(tube([(0, -0.098, 1.80), (0, -0.122, 1.765), (0, -0.100, 1.752)], 0.012, mat, 2, 6))
        out.append(L.sphere(0.028, (0, -0.082, 1.690), mat_name=mat, segments=8, rings=6))
        out.append(L.sphere(0.108, (0, 0.022, 1.800), mat_name=mat, scale=(0.90, 0.95, 1.02), segments=16, rings=10))
        out.append(L.sphere(0.060, (0, 0.118, 1.770), mat_name=mat, segments=10, rings=8))
        for q in (-1, 1):
            out.append(tube([(q * 0.075, 0.03, 1.72), (q * 0.085, 0.04, 1.60), (q * 0.105, -0.02, 1.48)], 0.022, mat, 3, 7, 0.012))
        # Cistell que aguanta la cúpula, un braç amunt i l'altre recollint la roba
        out.append(L.lathe([(0, 1.86), (0.085, 1.86), (0.095, 1.90), (0.125, 2.00), (0.150, 2.04), (0, 2.04)], mat_name=mat, segments=18))
        out.append(tube([(-k * 0.165, 0.0, 1.46), (-k * 0.315, -0.045, 1.57), (-k * 0.300, -0.06, 1.70), (-k * 0.135, -0.05, 1.96)], 0.050, mat, 5, 9, 0.030))
        out.append(L.sphere(0.036, (-k * 0.128, -0.055, 1.965), mat_name=mat, scale=(1, 0.7, 1.3), segments=8, rings=6))
        out.append(tube([(k * 0.165, 0.0, 1.46), (k * 0.265, 0.02, 1.27), (k * 0.255, -0.05, 1.10), (k * 0.180, -0.16, 0.98)], 0.050, mat, 5, 9, 0.030))
        out.append(L.sphere(0.036, (k * 0.172, -0.175, 0.965), mat_name=mat, scale=(1, 1, 1.2), segments=8, rings=6))
        # Mantell que cau per l'esquena
        out.append(loft([[(w * (i / 8 - 1) + 0.0, y + 0.018 * cos(i * 2.1) - (0.05 if i in (0, 16) else 0), z) for i in range(17)] + [(w * (1 - i / 8), y + 0.05 + 0.018 * cos((16 - i) * 2.1), z) for i in range(17)] for z, w, y in ((1.46, .16, .05), (1.20, .17, .10), (0.85, .19, .15), (0.45, .20, .17), (0.14, .20, .19))], "Mantell", mat))
        obj = fuse(out, mat, 0.0125, 3000, 2)
        L._shade(obj, 50.0)
        _figures[pose] = obj.data.copy()
        bpy.data.objects.remove(obj, do_unlink=True)
    obj = bpy.data.objects.new("Figura", _figures[pose].copy())
    bpy.context.scene.collection.objects.link(obj)
    obj.location, obj.rotation_euler, obj.scale = loc, (0, 0, yaw), (s, s, s)
    return add(obj)


@asset("BCN_FontFigures", "Font de quatre figures", "carrer", "barcelona", budget=18000, prop=True)
def font_figures():
    """1,5 m de diàmetre i 3,3 d'alt: foneria verda, quatre dones que aguanten una cúpula d'escates i un raig al mig."""
    turn([(0, 0), (0.75, 0), (0.75, 0.16), (0, 0.16)], MONT, segs=8, angle=20)
    turn([(0.58, 0), (0.58, 0.10), (0.46, 0.20), (0.40, 0.34), (0.42, 0.70), (0.52, 0.80), (0.56, 0.86), (0.56, 0.92), (0.46, 0.92), (0.40, 0.86), (0, 0.85)], CASTG, (0, 0, 0.16), segs=28, angle=35)

    for i in range(4):
        a = tau * i / 4 + pi / 4
        with group((0, 0, 0), (0, 0, a + pi / 2)):
            # Petxina i volutes al pedestal
            f("s", 0, 0.42, 0.68, 0.34, 0.06, 0.42, CASTG, 0.0)
            bars([[place("s", 0.0, 0.46, 0.52), place("s", 0.15 * cos(t), 0.47, 0.60 + 0.24 * sin(t))] for t in (pi * j / 6 for j in range(7))], 0.03, CASTG)
        caryatid((0.40 * cos(a), 0.40 * sin(a), 1.07), a + pi / 2, 0.655, CASTG, i % 2)
        f("s", 0.40 * cos(a), -0.40 * sin(a), 1.075, 0.30, 0.30, 0.05, CASTG, 0.0)
    turn([(0.40, 0), (0.60, 0.02), (0.64, 0.08), (0.64, 0.14), (0.57, 0.17), (0.40, 0.17)], CASTG, (0, 0, 2.40), segs=32, angle=30)
    add(L.cylinder(0.58, 0.05, (0, 0, 2.45), mat_name=CASTG, segments=32))
    turn([(0.57, 0), (0.56, 0.12), (0.47, 0.30), (0.30, 0.44), (0.12, 0.52), (0.10, 0.56)], GRS, (0, 0, 2.56), segs=32, angle=60)
    bars([([(q * cos(a), q * sin(a), 2.56 + z) for q, z in ((0.575, 0), (0.565, 0.12), (0.475, 0.30), (0.305, 0.44), (0.12, 0.525))], (cos(a), sin(a), 0)) for a in (tau * j / 8 for j in range(8))], 0.035, CASTG, 0.03)
    turn([(0.12, 0), (0.15, 0.05), (0.06, 0.12), (0.10, 0.22), (0.02, 0.38), (0, 0.40)], CASTG, (0, 0, 3.08), segs=8, angle=40)
    for i in range(4):
        a = tau * i / 4
        turn([(0.05, 0), (0.07, 0.04), (0.02, 0.14), (0, 0.15)], CASTG, (0.60 * cos(a), 0.60 * sin(a), 2.55), segs=6)
    pipe([(0, 0, 2.42), (0, 0, 2.22)], 0.03, BRASS, 0, 7)
    add(L.cylinder(0.010, 1.2, (0, 0, 1.62), mat_name="MAT_GlassWindow", segments=6))
    # Tasses penjades de cadenes i cubells fent cua
    for i, a in enumerate((0.0, pi)):
        x, y = 0.53 * cos(a), 0.53 * sin(a)
        bars([[(x, y, 1.06), (x * 1.10, y * 1.10, 0.86)]], 0.012, BRASS)
        turn([(0, 0), (0.035, 0), (0.045, 0.08), (0.038, 0.08), (0.03, 0.01), (0, 0.01)], BRASS, (x * 1.12, y * 1.12, 0.79), segs=8)
    for i, (x, y, m) in enumerate(((0.95, -0.55, ZINC), (1.25, -0.72, "MAT_KcMetalBlue"), (1.52, -0.95, ZINC))):
        turn([(0, 0), (0.11, 0), (0.155, 0.27), (0.14, 0.27), (0.10, 0.03), (0, 0.03)], m, (x, y, 0), segs=9)
        bars([[(x + 0.148 * cos(t), y + 0.03 * sin(t), 0.26 + 0.13 * sin(t)) for t in (pi * j / 5 for j in range(6))]], 0.012, STEEL)
    solid((1.4, 1.4, 1.1), (0, 0, 0.55))
    solid((0.9, 0.9, 2.2), (0, 0, 2.1))
    anchor("npc", (0, -1.4, 0), 180)



@asset("BCN_PlatanMort", "Plàtan mig mort", "natura", "barcelona", budget=25000)
def platan():
    """11 m d'alt i 8 de capçada: mitja copa és seca i l'altra encara fa ombra. El tronc cap a l'escocell de `BCN_VoreraPanot`."""
    rng = Random(21)
    bark = "MAT_KcPlaneBark"
    add(trunk([(0, 0, -0.05), (0.06, 0.02, 1.2), (-0.05, 0.05, 2.6), (0.05, 0.0, 3.9)], (0.44, 0.33, 0.30, 0.36), bark, 16, 0.14, seed=3, steps=6))
    for i in range(6):
        a = tau * i / 6 + 0.4
        add(trunk([(0.20 * cos(a), 0.20 * sin(a), 0.45), (0.40 * cos(a), 0.40 * sin(a), 0.12), (0.62 * cos(a + 0.2), 0.62 * sin(a + 0.2), -0.03)], (0.16, 0.07), bark, 6, seed=i, steps=3))
    # Creu de la capçada: cinc branques grosses, nuades per les podes
    live, dead = [], []
    for i in range(6):
        a = tau * i / 6 + rng.uniform(-0.25, 0.25)
        alive = cos(a - 0.5) > -0.45
        ln, up = rng.uniform(2.3, 3.1), rng.uniform(2.9, 3.9)
        p0 = Vector((0.12 * cos(a), 0.12 * sin(a), 3.55))
        p1 = p0 + Vector((ln * 0.38 * cos(a), ln * 0.38 * sin(a), up * 0.42))
        p2 = p0 + Vector((ln * 0.70 * cos(a + 0.15), ln * 0.70 * sin(a + 0.15), up * 0.80))
        p3 = p0 + Vector((ln * cos(a + 0.05), ln * sin(a + 0.05), up * (1.45 if alive else 1.12)))
        broken = i == 3
        add(trunk([p0, p1, p2] + ([] if broken else [p3]), (0.21, 0.15, 0.13, 0.05) if not broken else (0.21, 0.15, 0.12), bark, 10, 0.16, seed=i + 5, steps=6))
        for q, k in ((p1, 0.185),) + (() if broken else ((p2, 0.155),)):       # nusos de la poda
            add(knot(q, k, bark, i))
        for k in range(5 if not broken else 2):
            b = a + rng.uniform(-1.2, 1.2)
            q = p1.lerp(p2, rng.uniform(0.1, 1.0)) if k < 2 else p2.lerp(p3, rng.uniform(0.0, 0.7)) if not broken else p1
            l2 = rng.uniform(1.0, 1.7)
            e = q + Vector((l2 * cos(b), l2 * sin(b), l2 * rng.uniform(0.35, 1.1)))
            m = q.lerp(e, 0.5) + Vector((rng.uniform(-.15, .15), rng.uniform(-.15, .15), -0.12))
            add(trunk([q, m, e], (0.060, 0.016), bark, 6, seed=k, steps=3))
            for _ in range(3):
                g = m.lerp(e, rng.uniform(0.2, 0.9))
                h = g + Vector((rng.gauss(0, 0.45), rng.gauss(0, 0.45), rng.uniform(0.2, 0.6)))
                bars([[g, h]], 0.022, bark, taper=0.4, sides=3)
                (live if alive else dead).append(h)
            (live if alive else dead).extend((e, m.lerp(e, 0.6)))
    pts = []
    for h in live:                                       # una mata de fulles a cada punta, més espessa per fora
        for _ in range(round(1500 / len(live)) + 1):
            d = Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.gauss(0.15, 0.8))).normalized()
            pts.append((h + d * 0.74 * rng.random() ** 0.45, d))
    leafage(pts, 5, (0.34, 0.54), ("MAT_KcLeaf", "MAT_KcLeaf", "MAT_KcLeafLight"))
    leafage([(d + Vector((rng.gauss(0, .12), rng.gauss(0, .12), rng.uniform(-.24, 0))), Vector((rng.gauss(0, .5), rng.gauss(0, .5), -1))) for d in dead for _ in range(3)], 8, (0.20, 0.32), ("MAT_KcDryLeaf",), 0.12)
    solid((0.75, 0.75, 4.0), (0, 0, 2.0))
    # Una caixa niu, un cartell de fusta i la corda d'un gronxador
    f("s", 0.02, 0.36, 2.55, 0.24, 0.20, 0.30, PLANK, 0.0)
    f("s", 0.02, 0.38, 2.72, 0.32, 0.30, 0.03, PLANKG, 0.0)
    f("s", 0.02, 0.462, 2.57, 0.06, 0.012, 0.06, DARK, 0.0)
    ground = []
    for i in range(46):
        a, d = rng.uniform(0, tau), 0.6 + 2.9 * rng.random()
        ground.append((Vector((d * cos(a), d * sin(a), 0.012 + 0.004 * (i % 4))), Vector((rng.gauss(0, 1), rng.gauss(0, 1), 0.02))))
    leafage(ground, 11, (0.18, 0.28), ("MAT_KcDryLeaf",), 0.0, flat_=True)
@asset("BCN_EntradaMetro", "Boca de metro", "infra", "barcelona", budget=16000)
def entrada_metro():
    """3,6 × 6,4 m i 4,6 d'alt. Setze graons baixen fins al replà (z = -2,56), on les portes d'un vagó tanquen l'andana i hi ha l'ancoratge `door`. El terreny hi necessita un forat de 3,1 × 6 m."""
    W, y0, y1 = 1.55, -3.0, 3.0
    n, rise, run, top = 16, 0.16, 0.275, -2.85
    low, yb = -n * rise, 2.86
    # Escala de granit fins al replà, amb cantells clars i passamà al mig
    steps_, noses = [], []
    for i in range(n):
        y, z = top + run * (i + 0.5), -rise * (i + 1)
        steps_.append((0, -y, z - 0.21, 2 * W, run + 0.004, 0.42))
        if i < n - 1:
            noses.append((0, -(y - run / 2 + 0.03), z + 0.003, 2 * W - 0.1, 0.055, 0.016))
            noses.append((0, -(y - run / 2 - 0.003), z - 0.045, 2 * W - 0.1, 0.02, 0.07))
        solid((2 * W, run, 0.42), (0, y, z - 0.21))
    boxes("s", steps_, "MAT_KcStoneGranite")
    boxes("s", noses, "MAT_KcMetalBlack")
    y2 = top + run * n
    f("s", 0, -(y2 + yb) / 2, low - 0.10, 2 * W, yb - y2 + 0.1, 0.199, "MAT_KcPanot", 0.0)
    solid((2 * W, yb - y2, 0.2), (0, (y2 + yb) / 2, low - 0.1))
    f("s", 0, 2.93, 0.0, 2 * W + 0.2, 0.32, 0.14, "MAT_KcStoneGranite", 0.0)
    bars([[(0, top + 0.15, 0.80), (0, y2, low + 0.95), (0, y2 + 0.35, low + 0.95)]], 0.055, BRASS)
    bars([[(0, top + 0.15 + t * (run * n - 0.15), 0.80 + t * (low + 0.15)), (0, top + 0.15 + t * (run * n - 0.15), -1.02 + t * (low + 1.0) + (0.86 if t == 0 else 0))] for t in (0.0, 0.34, 0.67, 1.0)], 0.045, FERRO)
    # Caixa de l'escala: rajola blanca amb faixa blava, i ampits de pedra amb barana de forja
    for s, face in ((-1, "w"), (1, "e")):
        f(face, 0, W + 0.12, (low - 0.2) / 2, 6.0, 0.24, -low + 0.2, "MAT_KcStoneGranite", 0.0)
        f(face, 0, W - 0.01, low / 2 - 0.02, 5.9, 0.05, -low - 0.02, "MAT_KcTileCream", 0.0)
        bars([[(s * (W - 0.045), y2, low + 1.35), (s * (W - 0.045), yb - 0.02, low + 1.35)], [(s * (W - 0.045), top + 0.62, -0.06), (s * (W - 0.045), y2, low + 1.35)]], 0.15, BLUES, 0.03)
        f(face, 0, W + 0.12, 0.45, 6.0, 0.28, 0.90, MONT, 0.0)
        f(face, 0, W + 0.12, 0.93, 6.1, 0.40, 0.09, PALE, 0.0)
        boxes(face, [(-2.4 + 1.2 * k, W + 0.27, 0.46, 0.9, 0.04, 0.55) for k in range(5)], TREN)
        pts = [(s * (W + 0.12), -2.9), (s * (W + 0.12), -0.4)]
        forja(pts if s > 0 else list(reversed(pts)), 0.97, 0.75, 0.15, FERRO, 0.0, "c", 0.62)
        solid((0.4, 6.1, 1.6), (s * (W + 0.12), 0, 0.8))
        solid((0.24, 6.0, 2.7), (s * (W + 0.12), 0, -1.35))
    f("n", 0, y1 - 0.02, (low - 0.2) / 2, 2 * W + 0.4, 0.24, -low + 0.2, "MAT_KcStoneGranite", 0.0)
    f("n", 0, y1 - 0.02, 0.45, 2 * W, 0.28, 0.90, MONT, 0.0)
    f("n", 0, y1 - 0.02, 0.93, 2 * W + 0.1, 0.40, 0.09, PALE, 0.0)
    # Sostret de planxa reblonada que tapa el fons, afegit pels veïns
    shell = [(-W - 0.02, 0.95), (-W - 0.02, 1.70), (-1.05, 2.62), (1.05, 2.62), (W + 0.02, 1.70), (W + 0.02, 0.95)]

    def closca(u, v):
        k = min(4, int(u * 5 + 1e-6))
        t = u * 5 - k
        x, z = (shell[k][q] + (shell[k + 1][q] - shell[k][q]) * t for q in (0, 1))
        y = 0.10 + 2.90 * v
        fall = max(0.0, (y - 1.2) / (y1 - 1.2))
        return Vector((x, y, 0.95 + (z - 0.95) * (1 - 0.62 * fall)))
    sheet(closca, 5, 8, 0.035, RUST, 25.0)
    bars([([closca(q / 5, v) + Vector((0, 0, 0.02)) for q in range(6)], (0, 1, 0)) for v in (0.012, 0.19, 0.38, 0.60, 0.80)], 0.09, FERRO, 0.10)
    bars([[closca(q, v) + Vector((0, 0, 0.03)) for v in (0.0, 0.375, 0.69, 0.99)] for q in (0.4, 0.5, 0.6)], 0.07, FERRO, 0.05)
    solid((2 * W, 1.5, 0.2), (0, 0.85, 2.55))
    solid((2 * W, 1.6, 0.2), (0, 2.25, 1.95))
    f("n", 0, y1 - 0.03, 1.28, 2 * W, 0.04, 0.66, RUST, 0.0)
    # Fons: les portes d'un vagó tanquen l'andana on viu la gent
    f("s", 0, -yb - 0.02, low / 2 + 0.4, 2 * W, 0.10, -low + 0.8, "MAT_KcTileCream", 0.0)
    f("s", 0, -yb + 0.04, low + 2.62, 2 * W - 0.02, 0.05, 0.34, PALE, 0.0)
    text("ANDANA", (0, yb - 0.072, low + 2.53), 0.18, "MAT_KcMetalRed", 0.02, squeeze=1.2)
    with group((0, yb - 0.10, low)):
        for s in (-1, 1):
            f("s", s * 0.42, -0.02, 1.13, 0.80, 0.07, 2.08, "MAT_KcMetalRed", 0.0)
            f("s", s * 0.42, 0.02, 1.58, 0.50, 0.03, 0.86, DARKG, 0.0)
            bars([[place("s", s * 0.42 + a * 0.27, 0.035, 1.58 + b * 0.45) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1), (-1, -1))]], 0.05, "MAT_KcMetalBlack")
            f("s", s * 0.90, 0.0, 1.13, 0.10, 0.12, 2.14, FERRO, 0.0)
            f("s", s * 0.10, 0.03, 1.05, 0.04, 0.05, 0.42, BRASS, 0.0)
        f("s", 0, 0.0, 2.24, 1.9, 0.12, 0.12, FERRO, 0.0)
        f("s", 0, 0.02, 1.13, 0.03, 0.08, 2.08, "MAT_KcMetalBlack", 0.0)
    anchor("door", (0, yb - 0.12, low), 0, 1.7, 2.1)
    for s in (-1, 1):
        turn([(0.03, 0), (0.09, 0.02), (0.10, 0.12), (0.06, 0.20), (0, 0.21)], "MAT_LampWarm", (s * (W - 0.16), yb - 0.20, low + 1.75), segs=8)
        f("s", s * (W - 0.16), -yb + 0.12, low + 1.72, 0.12, 0.24, 0.05, FERRO, 0.0)
    anchor("light", (0, yb - 0.6, low + 2.2))
    # Portalada de ferro: dos troncs que s'obren en tija i un rètol propi
    for s in (-1, 1):
        x = s * (W + 0.12)
        turn([(0.24, 0), (0.24, 0.10), (0.15, 0.24), (0.11, 0.5), (0.13, 0.56), (0.08, 0.7)], FERRO, (x, y0 + 0.10, 0.95), segs=10, angle=40)
        whip([(x, y0 + 0.10, 1.4), (x + 0.02 * s, y0 + 0.08, 2.4), (x - 0.10 * s, y0 + 0.02, 3.3), (x - 0.75 * s, y0 - 0.05, 3.95), (x - 1.30 * s, y0 - 0.08, 3.72), (x - 1.18 * s, y0 - 0.08, 3.45), (x - 0.98 * s, y0 - 0.08, 3.55)], 0.085, 0.022, segs=8)
        whip([(x, y0 + 0.08, 2.2), (x + 0.35 * s, y0 - 0.02, 2.9), (x + 0.42 * s, y0 - 0.25, 3.45), (x + 0.18 * s, y0 - 0.50, 3.62), (x + 0.02 * s, y0 - 0.55, 3.42)], 0.05, 0.018)
        blades([leaf_blade(Vector((x, y0 + 0.08, z)), Vector((s * dx, dy, 0.8)), 0.42, 0.20, 0.08) for z, dx, dy in ((2.0, 0.8, -0.4), (2.1, -0.6, -0.5), (2.9, 0.7, 0.3), (3.0, -0.5, -0.6))], FERRO)
        turn([(0.0, 0), (0.09, 0.03), (0.15, 0.16), (0.12, 0.30), (0.05, 0.36), (0, 0.38)], "MAT_LampWarm", (x + 0.02 * s, y0 - 0.55, 3.06), segs=8, angle=60)
        turn([(0.05, 0), (0.10, 0.03), (0.04, 0.10)], FERRO, (x + 0.02 * s, y0 - 0.55, 3.38), segs=8)
        anchor("light", (x, y0 - 0.55, 2.95))
        whip([(x - 0.08 * s, y0 + 0.02, 3.3), (x - 0.45 * s, y0 - 0.02, 3.15), (x - 0.80 * s, y0 - 0.06, 3.32)], 0.035, 0.015)
    add(flat("s", [(-1.15, 3.10), (-1.0, 2.82), (1.0, 2.82), (1.15, 3.10), (1.0, 3.38), (-1.0, 3.38)], 3.0, 3.05, "MAT_KcMetalGreen", "Retol"))
    bars([([Vector(place("s", a, 3.03, b)) for a, b in ((-1.15, 3.10), (-1.0, 2.82), (1.0, 2.82), (1.15, 3.10), (1.0, 3.38), (-1.0, 3.38), (-1.15, 3.10))], (0, -1, 0))], 0.05, YEL, 0.10)
    text("METRO", (0, y0 - 0.07, 2.97), 0.27, "MAT_KcScoCream", 0.04, squeeze=1.35)
    for s in (-1, 1):
        bars([[(s * 1.0, y0 - 0.02, 3.30), (s * 1.12, y0 - 0.05, 3.62)], [(s * 1.12, y0 - 0.02, 3.10), (s * 1.62, y0 + 0.05, 3.05)]], 0.05, FERRO)
    anchor("sign", (0, y0 - 0.15, 3.1))
    # Vidriera del sostret, amb vidres trencats
    for i in range(6):
        if i != 4:
            sheet(lambda u, v, i=i: Vector(((-1.6 + 0.533 * (i + u)), -2.75 + 2.8 * v, 3.45 + 0.42 * sin(pi * (i + u) / 6) - 0.62 * v)), 2, 2, 0.015, "MAT_StainedAmber" if i % 2 else "MAT_StainedBlue")
    bars([[(-1.6 + 0.533 * i, -2.78, 3.45 + 0.42 * sin(pi * i / 6)), (-1.6 + 0.533 * i, 0.08, 2.82 + 0.42 * sin(pi * i / 6))] for i in range(7)] + [[(-1.6 + 0.533 * i, y, z + 0.42 * sin(pi * i / 6)) for i in range(7)] for y, z in ((-2.76, 3.45), (0.06, 2.825))], 0.055, FERRO)
    bars([[(s * 1.6, 0.12, 0.95), (s * 1.6, 0.12, 2.84)] for s in (-1, 1)], 0.09, FERRO)
    # Qui guarda la boca: sacs, plafó amb avisos i bandera
    sacks((-3.3, -3.9), (-1.2, -3.55), 3, 0.0, 2, 0.15)
    solid((2.2, 0.5, 0.5), (-2.25, -3.72, 0.25), 9)
    crate(-3.0, -3.0, 0.0, 0.6, 0.45, 0.32, 0.3, PLANK)
    island_pole(-1.67, 2.75, 0.95, 3.0, "metro", 1.5, 1.0, 2.8, 3)
    anchor("npc", (0.7, -4.1, 0))
