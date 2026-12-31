"""Cementiri, murs de pedra seca, torre de guaita i hivernacle del Kit Ciudad.

`KC_MuroPiedraSeca` (4 m) i `KC_NichosModulo` (3 m) es repeteixen al llarg de X;
l'origen és al centre de la base.
"""
from kit_rural import *  # noqa: F401,F403
from kit_rural import RUBBLE, WHITE, ring_solid, rough_tower, stone


@asset("KC_MuroPiedraSeca", "Mur de pedra seca, tram de 4 m", "modul", "rural", prop=True, budget=6000)
def muro_piedra_seca():
    rng = Random(12)
    box((3.98, 0.34, 0.80), (0, 0, 0.40), "MAT_KcEarth", 0.02)
    z = 0.0
    for k in range(5):
        hh = (0.26, 0.23, 0.21, 0.19, 0.17)[k]
        w = 0.62 - k * 0.045
        for s in (-1, 1):
            x = -2.0 + (0.0 if k % 2 else -0.0)
            while x < 1.99:
                ln = min(rng.uniform(0.26, 0.52), 2.0 - x)
                if 2.0 - x - ln < 0.16:
                    ln = 2.0 - x
                if not (k == 4 and 0.5 < x < 1.3):
                    stone((ln * 1.04, 0.27, hh * 1.10), (x + ln / 2, s * (w / 2 - 0.12), z + hh / 2), int(x * 90) + k * 31 + s, "MAT_KcLimestone" if rng.random() < 0.72 else "MAT_KcLimestoneDark", 0.05, (0, rng.uniform(-0.04, 0.04), 0))
                x += ln
        z += hh * 0.93
    for x, y, s in ((0.8, -0.52, 0.30), (1.15, -0.60, 0.22), (-1.3, 0.50, 0.24)):
        stone((s * 1.3, s, s * 0.75), (x, y, s * 0.30), int(x * 40), "MAT_KcLimestone", 0.09, (0.1, 0.1, x))
    solid((4.0, 0.62, 0.95), (0, 0, 0.475))


@asset("KC_TorreVigia", "Torre de guaita medieval", "ruina", "rural", budget=15000)
def torre_vigia():
    r, h, n = 3.3, 9.2, 30
    rng = Random(21)

    def crown(a):
        # Corona trencada: més baixa cap al sud-est.
        return h - 2.6 * max(0.0, cos(a + 0.9)) ** 2 + 0.55 * noise.noise(Vector((cos(a) * 2, sin(a) * 2, 1.5))) * 2

    def skin(a, z, inner):
        base = r + 0.55 * max(0.0, 1 - z / 2.2) - 0.045 * z
        rad = base - 0.95 if inner else base
        return rad + (0 if inner else 0.06 * noise.noise(Vector((cos(a) * 3, sin(a) * 3, z * 1.2))))

    # Mur gruixut en lloses verticals; el buit de la porta queda a migdia.
    door, dz = (pi * 1.5 - 0.21, pi * 1.5 + 0.21), 2.35
    angles = [door[0] + tau * i / n for i in range(n)]
    angles = sorted(set([round(a, 5) for a in angles if not door[0] + 0.01 < a < door[1] - 0.01] + [round(door[1], 5)]))
    angles.append(angles[0] + tau)

    def slab(a0, a1, z0, top):
        steps_ = 7
        rows = []
        for k in range(steps_ + 1):
            t = k / steps_
            ring_ = []
            for a, inner in ((a0, False), ((a0 + a1) / 2, False), (a1, False), (a1, True), (a0, True)):
                zt = crown(a) if top is None else top
                z = z0 + (zt - z0) * t
                rad = skin(a, z, inner)
                ring_.append((rad * cos(a), rad * sin(a), z))
            rows.append(ring_)
        return rows

    bm = bmesh.new()
    for a0, a1 in zip(angles, angles[1:]):
        z0 = dz if abs(a0 - door[0]) < 0.01 else 0.0
        rows = [[bm.verts.new(p) for p in ring_] for ring_ in slab(a0, a1, z0, None)]
        for ra, rb in zip(rows, rows[1:]):
            for i in range(5):
                bm.faces.new((ra[i], ra[(i + 1) % 5], rb[(i + 1) % 5], rb[i]))
        bm.faces.new(rows[0])
        bm.faces.new(rows[-1])
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.002)
    seen = {}
    for face in bm.faces:
        seen.setdefault(tuple(round(c, 2) for c in face.calc_center_median()), []).append(face)
    double = [fc for group_ in seen.values() if len(group_) > 1 for fc in group_]
    bmesh.ops.delete(bm, geom=double, context="FACES")
    L._shade(add(new_object(bm, "Torre", RUBBLE)), 45.0)
    # Pedres de cantell a la corona, brancals i llinda de la porta.
    for i in range(30):
        a = tau * i / 30 + rng.uniform(-0.05, 0.05)
        rad = skin(a, crown(a), False) - rng.uniform(0.25, 0.7)
        s = rng.uniform(0.34, 0.60)
        stone((s, s * 0.8, s * 0.6), (rad * cos(a), rad * sin(a), crown(a) + 0.02), i, "MAT_KcLimestone", 0.08, (rng.uniform(-0.2, 0.2), rng.uniform(-0.2, 0.2), a))
    for s in (-1, 1):
        for k in range(5):
            box((0.30 if k % 2 else 0.42, 0.62, 0.45), (s * (0.80 + (0.0 if k % 2 else 0.05)), -3.70 + 0.075 * k, 0.225 + 0.46 * k), STONE, 0.035)
    box((2.35, 0.66, 0.42), (0, -3.32, 2.50), STONE, 0.05)
    # Espitlleres i forats de bastida.
    for a, z in ((0.2, 4.2), (2.4, 4.8), (3.6, 3.4), (4.71, 5.6), (1.4, 6.4)):
        rad = skin(a, z, False)
        with group((rad * cos(a), rad * sin(a), z), (0, 0, a + pi / 2)):
            box((0.13, 0.10, 0.85), (0, 0.0, 0), DARK, 0.0)
            for s in (-1, 1):
                box((0.22, 0.22, 0.95), (s * 0.18, 0.02, 0), STONE, 0.03)
            box((0.62, 0.24, 0.20), (0, 0.02, 0.56), STONE, 0.03)
            box((0.62, 0.24, 0.16), (0, 0.02, -0.55), STONE, 0.03)
    # Bigues del forjat caigut i enderroc.
    for y, x0, x1 in ((-0.9, -2.1, 2.1), (0.0, -2.3, 2.3), (0.95, -2.1, 0.4)):
        bar((x0, y, 3.6), (x1, y, 3.6 if x1 > 1 else 2.6), 0.20, 0.24, TIMBER, 0.03)
    for i in range(7):
        box((0.27, 1.7, 0.05), (-1.75 + i * 0.29, -0.25 + 0.05 * (i % 3), 3.75), "MAT_KcPlanksGrey", 0.006, (0, 0, 0.03 * (i % 3 - 1)))
    debris(3.9, -1.9, 1.5, 0.42, 5, 26, (STONE, RUBBLE, STONE))
    debris(0.9, 1.2, 1.1, 0.45, 8, 10, (STONE, RUBBLE, STONE))
    for i in range(12):
        a = tau * (i + 0.5) / 12
        if abs(a - pi * 1.5) < 0.35:
            continue
        solid((0.95, 1.95, crown(a) if crown(a) < h else h), (cos(a) * 2.95, sin(a) * 2.95, min(crown(a), h) / 2), a * 180 / pi)
    for s in (-1, 1):
        solid((0.95, 0.9, 6.0), (s * 1.18, -2.95, 3.0))


@asset("KC_CementerioPortal", "Portal i tàpia de cementiri", "modul", "rural", budget=8000)
def cementerio_portal():
    for s in (-1, 1):
        add(wall("s", s * 4.0 - 2.2, s * 4.0 + 2.2, 0, 2.6, 0.0 - 0.22, 0.22, WHITE, bevel=0.03, top=lambda u: 0.04 * sin(u * 2)))
        f("s", s * 4.0, 0, 2.66, 4.45, 0.62, 0.12, STONE, 0.03)
        solid((4.4, 0.44, 2.7), (s * 4.0, 0, 1.35))
        f("s", s * 1.55, 0, 1.75, 0.70, 0.76, 3.5, WHITE, 0.03)
        f("s", s * 1.55, 0, 0.22, 0.84, 0.90, 0.44, STONE, 0.03)
        solid((0.8, 0.86, 3.6), (s * 1.55, 0, 1.8))
        turn([(0, 0), (0.24, 0), (0.24, 0.10), (0.10, 0.18), (0.12, 0.26), (0.27, 0.42), (0.27, 0.52), (0.10, 0.62), (0.05, 0.86), (0, 0.9)], STONE, (s * 1.55, 0, 3.72), segs=16)
        f("s", s * 1.55, 0, 3.61, 0.95, 1.0, 0.22, STONE, 0.04)
    # Arc rebaixat amb inscripció i creu.
    pts = [(-1.24, 2.72)] + [(1.24 * -cos(pi * i / 12), 2.72 + 0.42 * sin(pi * i / 12)) for i in range(1, 12)] + [(1.24, 2.72)]
    outer = [(1.24, 3.42), (0.9, 3.72), (0.45, 3.92), (0, 4.0), (-0.45, 3.92), (-0.9, 3.72), (-1.24, 3.42)]
    add(flat("s", pts + outer, -0.24, 0.24, WHITE, "Arc"))
    for (a, za), (b, zb) in zip(outer, outer[1:]):
        bar((a, 0, za + 0.03), (b, 0, zb + 0.03), 0.62, 0.09, STONE, 0.02)
    text("CEMENTERIO", (0, -0.25, 3.38), 0.20, IRON, 0.03)
    f("s", 0, 0, 4.50, 0.07, 0.07, 1.0, IRON, 0.008)
    f("s", 0, 0, 4.68, 0.50, 0.065, 0.07, IRON, 0.008)
    # Reixa de ferro de dos batents, un d'obert i l'altre vinclat.
    for s, yaw in ((-1, -1.25), (1, 0.45)):
        with group((s * 1.17, 0.10, 0.06), (0, 0.02, yaw * (1 if s < 0 else 1))):
            d = -s
            for u in (0.03, 1.10):
                box((0.045, 0.045, 2.3), (d * u, 0, 1.15), IRON, 0.004)
            for z in (0.12, 1.0, 2.18):
                box((1.10, 0.03, 0.05), (d * 0.565, 0, z), IRON, 0.004)
            for i in range(1, 8):
                x = d * (0.03 + 0.134 * i)
                cyl(0.009, 2.3, (x, 0, 1.27), IRON, segs=6)
                turn([(0, 0), (0.022, 0.02), (0, 0.10)], IRON, (x, 0, 2.41), segs=6)
            ring(0.17, 0.011, (d * 0.565, 0, 1.60), IRON, (pi / 2, 0, 0), 20, 5)
    anchor("door", (0, 0, 0), 0, 2.4, 2.7)


@asset("KC_NichosModulo", "Mur de nínxols, tram de 3 m", "modul", "rural", budget=6500)
def nichos():
    x, d, z0, cw, ch = 1.5, 1.0, 0.30, 0.94, 0.80
    box((2.99, 2 * d + 0.10, z0), (0, 0, z0 / 2), STONE, 0.02)
    box((2.98, 0.9, 3 * ch + 0.05), (0, 0.5, z0 + 1.5 * ch), WHITE, 0.0)
    for i in range(4):
        box((0.12, 1.2, 3 * ch + 0.1), (-1.44 + 0.96 * i, -0.36, z0 + 1.5 * ch), WHITE, 0.012)
    for k in range(4):
        box((2.96, 1.24, 0.10), (0, -0.36, z0 + k * ch + 0.02), WHITE, 0.012)
    names = [("FAMILIA", "ROS"), ("ANTONIO", "SOLER"), ("JOSEFA", "MARÍN"), None, ("FAMILIA", "PINA"), ("RAMÓN", "CANO"), ("ISABEL", "VERA"), None, ("GINÉS", "CONESA")]
    rng = Random(3)
    for i in range(9):
        c, k = i % 3, i // 3
        cx, cz = -0.96 + 0.96 * c, z0 + k * ch + 0.43
        if names[i] is None:
            box((0.82, 0.02, 0.68), (cx, 0.03, cz), DARK, 0.0)
            if i == 3:
                box((0.74, 0.04, 0.62), (cx + 0.05, -0.78, cz - 0.06), "MAT_KcLimestone", 0.008, (0.16, 0.12, 0))
            continue
        box((0.80, 0.05, 0.67), (cx, -0.80, cz), "MAT_KcLimestone" if i % 2 else "MAT_KcSlate", 0.012)
        ink = DARK if i % 2 else "MAT_KcLimestone"
        text(names[i][0], (cx, -0.826, cz + 0.10), 0.085, ink, 0.008)
        text(names[i][1], (cx, -0.826, cz - 0.03), 0.085, ink, 0.008)
        box((0.022, 0.012, 0.13), (cx, -0.828, cz + 0.26), IRON, 0.0)
        box((0.075, 0.013, 0.02), (cx, -0.829, cz + 0.28), IRON, 0.0)
        if rng.random() < 0.7:
            turn([(0, 0), (0.035, 0), (0.055, 0.09), (0.045, 0.14), (0.035, 0.14), (0, 0.02)], "MAT_ChurchBronze", (cx + 0.27, -0.88, z0 + k * ch + 0.068), segs=10)
    f("s", 0, 0, z0 + 3 * ch + 0.14, 2.99, 2.3, 0.16, STONE, 0.02)
    f("s", 0, 0, z0 + 3 * ch + 0.25, 2.97, 2.05, 0.10, CONCRETE, 0.02)
    solid((3.0, 2.1, 3.0), (0, 0, 1.5))


@asset("KC_TumbasConjunto", "Grup de tombes antigues", "carrer", "rural", budget=6000)
def tumbas():
    def slab(x, y, w, ln, yaw, broken=False):
        with group((x, y, 0), (0, 0, yaw)):
            box((w + 0.2, ln + 0.2, 0.22), (0, 0, 0.10), STONE, 0.03)
            if broken:
                box((w, ln * 0.52, 0.12), (0, ln * 0.22, 0.26), "MAT_KcSlate", 0.015, (0, 0.02, 0.03))
                box((w, ln * 0.42, 0.12), (0.05, -ln * 0.28, 0.20), "MAT_KcSlate", 0.015, (0.12, 0.05, -0.08))
            else:
                box((w, ln, 0.13), (0, 0, 0.27), "MAT_KcSlate" if x > 0 else STONE, 0.02)
        solid((w + 0.2, ln + 0.2, 0.34), (x, y, 0.17), yaw * 180 / pi)
    slab(-1.9, 0, 0.9, 2.0, 0.04)
    slab(0.1, 0.1, 0.9, 2.0, -0.05, True)
    slab(2.0, -0.05, 1.0, 2.1, 0.03)
    # Creu de pedra, làpida arrodonida i creu de ferro, cadascuna amb la seva inclinació.
    with group((-1.9, 1.25, 0), (0.05, 0.04, 0.04)):
        box((0.62, 0.40, 0.36), (0, 0, 0.16), STONE, 0.04)
        add(loft([[(-w, -0.09, z), (w, -0.09, z), (w, 0.09, z), (-w, 0.09, z)] for w, z in ((0.13, 0.30), (0.10, 1.5))], "Creu", STONE))
        L._finish_part(P[-1], STONE, 0.02, 1)
        box((0.72, 0.15, 0.19), (0, 0, 1.13), STONE, 0.025)
    with group((0.1, 1.36, 0), (-0.07, 0.03, -0.05)):
        pts = [(-0.38, -0.05), (0.38, -0.05), (0.38, 0.75)] + [(0.38 * cos(pi * i / 10), 0.75 + 0.30 * sin(pi * i / 10)) for i in range(1, 10)] + [(-0.38, 0.75)]
        add(flat("s", pts, -0.08, 0.08, "MAT_KcLimestone", "Làpida"))
        text("FRANCISCO", (0, -0.09, 0.72), 0.095, DARK, 0.03)
        text("MARTÍNEZ", (0, -0.09, 0.58), 0.095, DARK, 0.03)
        text("1871 - 1934", (0, -0.09, 0.42), 0.075, DARK, 0.03)
    with group((2.0, 1.28, 0), (0.03, -0.05, 0.03)):
        box((0.46, 0.34, 0.30), (0, 0, 0.13), STONE, 0.03)
        for z0, z1, x0, x1 in ((0.25, 1.45, 0, 0), (1.08, 1.08, -0.33, 0.33)):
            bar((x0, 0, z0), (x1, 0, z1), 0.05, 0.03, IRON, 0.006)
        ring(0.17, 0.014, (0, 0, 1.08), IRON, (pi / 2, 0, 0), 20, 6)
        for x, z in ((-0.36, 1.08), (0.36, 1.08), (0, 1.48)):
            ring(0.045, 0.012, (x, 0, z), IRON, (pi / 2, 0, 0), 12, 5)
    solid((0.7, 0.4, 1.4), (-1.9, 1.25, 0.7))
    solid((0.8, 0.2, 1.05), (0.1, 1.36, 0.52))
    solid((0.5, 0.35, 0.5), (2.0, 1.28, 0.25))
    for x, y in ((-1.6, -0.8), (2.35, 0.7)):
        turn([(0, 0), (0.07, 0), (0.11, 0.16), (0.09, 0.24), (0.07, 0.24), (0, 0.04)], ROOF, (x, y, 0.33), segs=12)


@asset("KC_Invernadero", "Hivernacle de l'horta", "edifici", "rural", budget=13500)
def invernadero():
    w, y0, y1, n = 3.4, -7.5, 7.5, 7
    arc = [(-w, 0.0), (-w, 1.0), (-w * 0.985, 1.55), (-w * 0.87, 2.2), (-w * 0.60, 2.85), (-w * 0.28, 3.2), (0, 3.3)]
    arc += [(-a, z) for a, z in reversed(arc[:-1])]
    ys = [y0 + (y1 - y0) * i / (n - 1) for i in range(n)]
    for i, yy in enumerate(ys):
        lean = 0.0 if i != 5 else 0.12
        pipe([(a, yy + lean * z, z - (0.25 * sin(pi * k / 12) if i == 5 else 0)) for k, (a, z) in enumerate(arc)], 0.035, "MAT_KcCorrugatedZinc", 0.2, 7)
        for s in (-1, 1):
            box((0.24, 0.24, 0.22), (s * w, yy, 0.09), CONCRETE, 0.03)
            solid((0.2, 0.2, 1.8), (s * w, yy, 0.9))
        if i % 2 == 0:
            bar((-w * 0.87, yy, 2.2), (w * 0.87, yy, 2.2), 0.035, 0.035, RUST, 0.0)
    for a, z in ((-w, 1.0), (w, 1.0), (-w * 0.60, 2.85), (w * 0.60, 2.85), (0, 3.3)):
        add(tube([(a, y0, z), (a, (y0 + y1) / 2, z), (a, y1 - 2.6, z)], 0.022, "MAT_KcCorrugatedZinc", 1, 6))
    # Plàstic: panys sencers, esquinçats i parracs que pengen.
    prof = catmull([(a * 1.012, 0, z * 1.012 + 0.02) for a, z in arc], 3)
    full = {0: (0.0, 1.0), 1: (0.0, 0.62), 2: (0.52, 1.0), 3: (0.0, 0.30), 4: (0.70, 1.0)}
    for i, (u0, u1) in full.items():
        ya, yb = ys[i], ys[i + 1]

        def skin(u, v, ya=ya, yb=yb, u0=u0, u1=u1, i=i):
            torn = 0.09 * noise.noise(Vector((v * 5, i * 3.7, 0.5))) * 2
            e0 = u0 + (torn + 0.02 if u0 > 0 else 0)
            e1 = u1 + (torn if u1 < 1 else 0)
            t = min(max(e0 + (e1 - e0) * u, 0), 1) * (len(prof) - 1)
            k = min(int(t), len(prof) - 2)
            p = prof[k].lerp(prof[k + 1], t - k)
            sag = 0.10 * sin(pi * v) * (1 if p.z > 1.0 else 0.2) + 0.02 * sin(v * 23 + u * 9)
            hang = 0.25 * (u ** 6 if u1 < 1 else (1 - u) ** 6 if u0 > 0 else 0)
            return Vector((p.x * (1 - 0.012 * sin(v * 17)), ya + (yb - ya) * v, max(p.z - sag - hang, 0.02)))
        sheet(skin, 18, 7, 0.006, "MAT_KcPlasticSheet")
    for x, yy, ln in ((-1.9, ys[2] + 0.02, 1.2), (1.6, ys[3] - 0.02, 1.5), (0.9, ys[4], 1.0)):
        zt = 3.3 * (1 - (abs(x) / w) ** 2.6) ** 0.5 + 0.02
        sheet(lambda u, v: Vector((x + (u - 0.5) * 0.5 * (1 - 0.5 * v) + 0.05 * sin(v * 6), yy + 0.05 * sin(v * 7 + u * 3), zt - 0.02 - ln * v - abs(u - 0.5) * 0.2)), 5, 8, 0.006, "MAT_KcPlasticSheet")
    # Marc de la porta i cavallons amb el reg i plantes seques.
    for yy in (y0,):
        for s in (-1, 1):
            bar((s * 0.75, yy, 0), (s * 0.75, yy, 3.2), 0.05, 0.05, "MAT_KcCorrugatedZinc", 0.0)
        bar((-0.78, yy, 2.25), (0.78, yy, 2.25), 0.05, 0.05, "MAT_KcCorrugatedZinc", 0.0)
        for s in (-1, 1):
            sheet(lambda u, v, s=s: Vector((s * (0.78 + u * 2.50 * (1 - 0.10 * v)), yy + 0.03 * sin(u * 11 + v * 4), 0.02 + v * (2.0 - 0.7 * u ** 3 + (0.5 * (1 - u))))), 10, 9, 0.006, "MAT_KcPlasticSheet")
    rng = Random(5)
    for x in (-2.35, 2.35, -1.05, 1.05):
        rows = []
        for i in range(21):
            yy = y0 + 0.9 + (y1 - y0 - 1.8) * i / 20
            q, hh = 0.42 + rng.uniform(-0.05, 0.05), 0.20 + rng.uniform(-0.04, 0.05)
            if i in (0, 20):
                q, hh = 0.2, 0.05
            rows.append([(x - q, yy, 0), (x - q * 0.55, yy, hh * 0.8), (x, yy, hh), (x + q * 0.55, yy, hh * 0.8), (x + q, yy, 0)])
        L._shade(add(loft(rows, "Cavalló", "MAT_KcEarth")), 60.0)
        add(tube([(x + 0.12 + 0.03 * sin(i), y0 + 0.9 + 13.2 * i / 8, 0.21) for i in range(9)], 0.012, DARK, 1, 5))
    anchor("door", (0, y0, 0), 0, 1.5, 2.2)
