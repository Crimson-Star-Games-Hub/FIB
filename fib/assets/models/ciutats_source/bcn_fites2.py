"""Barcelona, fites industrials: les tres xemeneies de la central i la torre del telefèric."""
from bcn_parts import *  # noqa: F401,F403
from bcn_parts import CORNICE
from bcn_modernisme import lattice_box
from bcn_fites import CAST, STONE_


# --- Tres xemeneies ------------------------------------------------------------------------------

@asset("BCN_TresXemeneies", "Tres xemeneies de la central", "edifici", "barcelona", budget=22000)
def xemeneies():
    """22 × 9 m de base i 42 m d'alt. La central és una foneria: una xemeneia tira, una fa de talaia i l'altra s'ha escapçat."""
    base = 6.2
    holes = [(u, 2.55, 2.3, 3.5) for u in (-8.4, -4.2, 4.2, 8.4)] + [(0, 2.1, 3.2, 4.2)]
    for face, o in (("s", 4.5), ("n", 4.5)):
        add(wall(face, -11, 11, 0, base, o - 0.5, o, BRICK, holes, None, 0.0))
        for u, z, w, h in holes:
            top = z + h / 2
            c = arch_panel(face, u, top - 0.9, w, 0.9, top - 0.7, "escarser", o - 0.48, o - 0.02, BRICK)
            arch_band(face, c, o, 0.26, 0.07, "MAT_KcBrickAragon")
            if w < 3:
                window(P, face, u, z - 0.05, w, h - 0.12, o - 0.36, DARKG, "MAT_KcMetalBlack", 4, 5, None, 0.0)
                f(face, u, o + 0.03, 0.74, w + 0.3, 0.24, 0.14, STONE_, 0.0)
                f(face, u, o - 0.22, 0.40, w, 0.4, 0.8, BRICK, 0.0)
        for u in (-10.7, -6.3, -2.1, 2.1, 6.3, 10.7):
            f(face, u, o + 0.10, base / 2, 0.62, 0.30, base, BRICK, 0.0)
            f(face, u, o + 0.12, base - 0.9, 0.80, 0.40, 0.3, STONE_, 0.02)
        if face == "n":
            f(face, 0, o + 0.05, 0.25, 22.2, 0.30, 0.5, MONT, 0.0)
        moulding(face, -11.1, 11.1, o, base - 0.4, CORNICE, STONE_)
        boxes(face, [(-10.6 + 0.5 * i, o + 0.08, base - 0.56, 0.24, 0.22, 0.26) for i in range(43)], BRICK)
    for face in "ew":
        f(face, 0, 10.75, base / 2, 8.0, 0.5, base, BRICK, 0.0)
        moulding(face, -4.6, 4.6, 11, base - 0.4, CORNICE, STONE_)
        for u in (-2.2, 2.2):
            f(face, u, 11.02, 3.0, 1.5, 0.10, 3.0, "MAT_KcBrickSooty", 0.0)
            archivolt(face, u, 3.9, 1.5, 11.0, 0.2, 0.09, "MAT_KcBrickAragon", rise=0.6, n=8, key=False, imposts=False)
    # Portes de xapa mig obertes, i forn a dins
    f("s", -2.55, 4.72, 1.95, 2.0, 0.08, 3.8, SHEET, 0.01)
    f("s", 0.0, 4.72, 4.05, 7.4, 0.10, 0.12, STEEL, 0.0)
    f("s", 2.75, 4.72, 1.95, 2.0, 0.08, 3.8, SHEET, 0.01)
    f("n", 0, 4.3, 2.0, 3.3, 0.10, 4.1, SHEET, 0.0)
    f("s", 0, -0.05, 0.03, 21.0, 8.0, 0.06, "MAT_KcConcreteStained", 0.0)
    f("s", 0, 1.0, 1.1, 3.4, 1.6, 2.2, "MAT_KcBrickSooty", 0.03)
    f("s", 0, 1.83, 0.95, 1.3, 0.05, 0.9, "MAT_KcLampFire", 0.0)
    for u in (-0.85, 0.85):
        f("s", u, 1.86, 1.05, 0.25, 0.16, 1.5, MONT, 0.02)
    f("s", 0, 1.86, 1.66, 1.95, 0.18, 0.25, MONT, 0.02)
    solid((3.4, 1.6, 2.2), (0, -1.0, 1.1))
    anchor("light", (0, -2.3, 1.2))
    add(L.box((21.9, 8.9, 0.3), (0, 0, base + 0.02), mat_name=ASPHALT, bevel=0.0))
    for face in "snew":
        half, o = (11.1, 4.6) if face in "sn" else (4.6, 11.1)
        f(face, 0, o - 0.14, base + 0.42, 2 * half - (0.0 if face in "sn" else 0.56), 0.28, 0.62, BRICK, 0.0)
        f(face, 0, o - 0.14, base + 0.76, 2 * half + (0.12 if face in "sn" else -0.7), 0.42, 0.09, STONE_, 0.0)
    solid((22, 9, 0.8), (0, 0, base + 0.1))
    for s in (-1, 1):
        solid((9.4, 0.8, base), (s * 6.3, -4.3, base / 2))
        solid((0.8, 9.0, base), (s * 10.6, 0, base / 2))
    solid((22, 0.8, base), (0, 4.3, base / 2))
    solid((3.2, 0.7, 2.0), (0, -4.2, 5.2))
    tops = (41.5, 42.0, 31.5)
    for i, x in enumerate((-7.0, 0.0, 7.0)):
        r0, r1, h = 1.75, 1.05, 42.0
        y, rad = 0.9, lambda z: r0 + (r1 - r0) * (z - base) / (h - base)
        for k, (rr, z) in enumerate(((2.35, base + 0.1), (2.15, base + 1.6))):
            add(prism_xy([(x + rr * cos(pi / 8 + tau * j / 8), y + rr * sin(pi / 8 + tau * j / 8)) for j in range(8)], z, z + 1.55, BRICK if k else MONT))
        turn([(2.12, 0), (2.3, 0.10), (2.3, 0.26), (1.8, 0.5)], STONE_, (x, y, base + 3.1), segs=20, angle=30)
        t = tops[i]
        cut_ = t - 1.4
        n = 24
        if i < 2:
            turn([(rad(base + 3), base + 3.2), (rad(16), 16), (rad(28), 28), (rad(cut_), cut_)], BRICK, (x, y, 0), segs=n, angle=40)

            q = rad(cut_)
            turn([(q - 0.02, 0), (q + 0.16, 0.12), (q + 0.16, 0.34), (q + 0.05, 0.42), (q + 0.05, 0.9), (q + 0.28, 1.12), (q + 0.28, 1.4), (q - 0.22, 1.4), (q - 0.22, 0.4), (0, 0.4)], "MAT_KcBrickSooty", (x, y, cut_), segs=n, angle=30)
        else:
            rng = Random(3)
            hs = [t + 1.6 * sin(j * 0.55) + rng.uniform(-0.7, 0.7) for j in range(n)]
            fn = lambda u, z, o: Vector((x + (rad(z) + o) * cos(u), y + (rad(z) + o) * sin(u), z if z < 28.9 else hs[round(u / tau * n) % n]))
            skin(fn, [tau * j / n for j in range(n + 1)], [base + 3.2, 16, 24, 29], [], 0.38, BRICK, back=True, closed=True)
        z = base + 6.0
        while z < cut_ - (1.0 if i < 2 else 5):
            turn([(rad(z) - 0.02, 0), (rad(z) + 0.035, 0.01), (rad(z) + 0.035, 0.13), (rad(z) - 0.02, 0.14)], IRON, (x, y, z), segs=n, angle=30)
            z += 3.4
        solid((4.2, 4.2, 3.4), (x, y, base + 1.7))
        solid((2.7, 2.7, cut_ - base - 3.2), (x, y, (cut_ + base + 3.2) / 2))
        # Escala d'esglaons
        rows = [[(x + q, y - rad(z) - 0.16, z) for z in (base + 3.6, 16, min(28, cut_ - 0.5), cut_ - 0.2)] for q in (-0.2, 0.2)]
        bars(rows, 0.045, RUST)
        boxes("s", [(x, -(y - rad(z) - 0.16), z, 0.40, 0.03, 0.03) for z in (base + 3.9 + 0.5 * k for k in range(int((cut_ - base - 4.2) / 0.5)))], RUST)
        boxes("s", [(x + q, -(y - rad(z) - 0.08), z, 0.03, 0.20, 0.03) for z in (base + 4.5 + 3.4 * k for k in range(int((cut_ - base - 5) / 3.4))) for q in (-0.2, 0.2)], RUST)
    anchor("smoke", (-7.0, 0.9, 41.6))
    # Talaia a la del mig: corona de taulons amb tornapuntes
    x, y, z = 0.0, 0.9, 39.2
    turn([(1.0, 0), (2.35, 0), (2.35, 0.10), (1.0, 0.10)], PLANK, (x, y, z), segs=12, angle=30)
    bars([[(x + 1.12 * cos(a), y + 1.12 * sin(a), z - 1.7), (x + 2.2 * cos(a), y + 2.2 * sin(a), z)] for a in (tau * j / 8 for j in range(8))], 0.11, TIMBER)
    bars([[(x + 2.25 * cos(a), y + 2.25 * sin(a), z), (x + 2.25 * cos(a), y + 2.25 * sin(a), z + 1.1)] for a in (tau * j / 12 for j in range(12))], 0.08, TIMBER)
    bars([[(x + 2.27 * cos(tau * j / 12), y + 2.27 * sin(tau * j / 12), z + q) for j in range(13)] for q in (0.45, 0.78, 1.06)], 0.16, PLANKG, 0.04)
    solid((4.4, 4.4, 0.3), (x, y, z - 0.05))
    anchor("npc", (x, y - 1.7, z + 0.1))
    anchor("light", (x, y - 2.1, z + 1.2))
    island_pole(x + 2.1, y + 0.6, z, 4.6, "metro", 2.4, 1.5, 0.2, 2)
    island_flag("s", 7.0, 0.78, 14.0, 2.0, 5.2, "metro", 3)
    # Pati: lingots, motlles i carbó
    rng = Random(5)
    boxes("s", [(-5.4 + 0.42 * (i % 5), 5.4 + 0.20 * (i // 10), 0.08 + 0.13 * ((i // 5) % 2), 0.36, 0.16, 0.12) for i in range(20)], CAST)
    for i, u in enumerate((6.0, 7.1, 8.3)):
        turn([(0.32, 0), (0.42, 0.5), (0.46, 0.55), (0.40, 0.55), (0.30, 0.10), (0, 0.10)], CAST, (u, -5.4 - 0.15 * i, 0.0), segs=12)
    heap = add(mound(1.3, 0.7, "MAT_Charcoal", 4))
    heap.location = (9.6, -5.9, 0)
    solid((1.4, 1.2, 0.5), (9.6, -5.9, 0.25))
    solid((2.2, 0.5, 0.35), (-4.6, -5.5, 0.17))
    anchor("door", (0, -4.6, 0), 0, 3.0, 3.6)
    anchor("npc", (0.4, -3.0, 0.06))


# --- Torre del telefèric --------------------------------------------------------------------------

@asset("BCN_TorreTeleferic", "Torre de telefèric trencat", "infra", "barcelona", budget=26000)
def teleferic():
    """Peu de 9 × 9 m i 48 m d'alt. Gelosia de ferro que s'aprima, estació vuitavada a dalt i els cables trencats. L'escala del nucli no té col·lisió: l'ancoratge `climb` diu on comença."""
    top = 38.0
    half = lambda z: 1.75 + 2.55 * (1 - z / top) ** 1.5
    zs = [0.9, 5.4, 9.8, 14.0, 18.0, 21.8, 25.4, 28.8, 32.0, 35.1, top]
    c = lambda sx, sy, z: Vector((sx * half(z), sy * half(z), z))
    corners = ((-1, -1), (1, -1), (1, 1), (-1, 1))
    bars([([c(*q, z) for z in zs], (q[0], q[1], 0)) for q in corners], 0.34, FERRO, 0.34)
    for sx, sy in corners:
        p = c(sx, sy, 0.0)
        add(loft([[(p.x + a * q, p.y + b * q, z) for a, b in corners] for q, z in ((0.95, 0), (0.95, 0.5), (0.45, 1.05))], "Dau", "MAT_KcConcreteStained"))
        solid((1.9, 1.9, 0.6), (p.x, p.y, 0.3))
        solid((0.6, 0.6, 4.5), (p.x - sx * 0.1, p.y - sy * 0.1, 2.8))
    diag, thin = [], []
    for i in range(4):
        q0, q1 = corners[i], corners[(i + 1) % 4]
        for k, (a, b) in enumerate(zip(zs, zs[1:])):
            A0, A1, B0, B1 = c(*q0, a), c(*q1, a), c(*q0, b), c(*q1, b)
            diag.append([B0, B1])
            if k == 0:
                # Arc de base entre potes
                m, nrm = (A0 + A1) / 2, None
                pts = [A0.lerp(A1, t) + Vector((0, 0, 3.5 * (1 - (2 * t - 1) ** 4))) for t in (j / 10 for j in range(11))]
                diag.append(pts)
                thin += [[pts[j], B0.lerp(B1, j / 10)] for j in range(1, 10)]
                continue
            diag += [[A0, B1], [A1, B0]]
            M = (A0 + A1 + B0 + B1) / 4
            thin += [[(A0 + B0) / 2, M], [(A1 + B1) / 2, M]]
            if b - a > 3.5:
                thin += [[A0.lerp(B1, 0.25), A0.lerp(B0, 0.5)], [A1.lerp(B0, 0.25), A1.lerp(B1, 0.5)]]
    bars(diag, 0.20, FERRO, 0.14)
    bars(thin, 0.10, FERRO)
    # Nucli de l'ascensor amb l'escala de cargol al voltant
    lattice_box((0, 0, 0.0), (0, 0, top + 0.5), 1.5, 2.1, FERRO, 0.13)
    add(L.box((1.38, 1.38, 2.3), (0.02, 0, 7.3), (0, 0.06, 0), mat_name=SHEET, bevel=0.03, segs=1))
    steps_ = []
    for i in range(24):
        a = pi / 2 * i
        za, zb = 0.1 + i * 1.62, 0.1 + (i + 1) * 1.62
        if zb > top:
            break
        d, e = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        p0, p1 = d * 1.25 - e * 1.0, d * 1.25 + e * 1.0
        for g in (-0.36, 0.36):
            steps_ += [[p0 + d * g + Vector((0, 0, za)), p1 + d * g + Vector((0, 0, zb))]]
        steps_.append([p0 + d * 0.36 + Vector((0, 0, za + 1.0)), p1 + d * 0.36 + Vector((0, 0, zb + 1.0))])
        with group((0, 0, 0), (0, 0, a)):
            boxes("e", [(-0.9 + 0.2 * j, 1.25, za + 0.16 * (j + 1) , 0.24, 0.70, 0.04) for j in range(10)] + [(1.3, 1.25, zb - 0.02, 0.62, 0.78, 0.05)], RUST)

    bars(steps_, 0.05, RUST, 0.09)
    # Replans de servei
    for z in (zs[3], zs[6]):
        h = half(z)
        for face in "snew":
            f(face, 0, h - 0.35, z + 0.10, 2 * h + (0.4 if face in "sn" else -1.4), 0.9, 0.08, RUST, 0.0)
        bars([[(sx * (h + 0.05), sy * (h + 0.05), z + 1.1) for sx, sy in corners + corners[:1]]], 0.06, RUST)
        bars([[(sx * (h + 0.05), sy * (h + 0.05), z + 0.1), (sx * (h + 0.05), sy * (h + 0.05), z + 1.1)] for sx, sy in ((-1, -1), (0, -1), (1, -1), (1, 0), (1, 1), (0, 1), (-1, 1), (-1, 0))], 0.05, RUST)
    # Estació: plataforma vuitavada, mirador de vidres i corona de politges
    oc = lambda q: [(q / cos(pi / 8) * cos(pi / 8 + tau * i / 8), q / cos(pi / 8) * sin(pi / 8 + tau * i / 8)) for i in range(8)]
    add(loft([[(x, y, z) for x, y in oc(q)] for q, z in ((1.9, top - 1.3), (3.3, top - 0.1), (3.75, top), (3.75, top + 0.32))], "Plataforma", "MAT_KcConcreteStained"))
    sweep(oc(3.75), top + 0.02, closed_profile(((0.02, 0.0), (0.10, 0.04), (0.10, 0.24), (0.0, 0.28))), FERRO)
    pts = oc(3.55)
    bars([[Vector((x, y, top + 0.3)), Vector((x, y, top + 1.35))] for x, y in pts] + [[Vector((*p, top + q)) for p in pts + pts[:1]] for q in (0.8, 1.35)], 0.06, FERRO)
    add(loft([[(x, y, z) for x, y in oc(q)] for q, z in ((2.55, top + 0.3), (2.55, top + 1.2))], "Ampit", "MAT_KcMetalCream"))
    add(loft([[(x, y, z) for x, y in oc(2.48)] for z in (top + 1.2, top + 2.9)], "Vidres", DARKG))
    posts = []
    for (ax, ay), (bx, by) in zip(oc(2.52), oc(2.52)[1:] + oc(2.52)[:1]):
        posts += [[Vector((ax + (bx - ax) * t, ay + (by - ay) * t, top + 1.1)), Vector((ax + (bx - ax) * t, ay + (by - ay) * t, top + 2.95))] for t in (0, 1 / 3, 2 / 3)]
    bars(posts, 0.09, FERRO)
    add(loft([[(x, y, z) for x, y in oc(q)] for q, z in ((2.6, top + 2.85), (3.2, top + 2.95), (3.2, top + 3.15), (1.2, top + 3.9))], "Coberta", ZINC))
    lattice_box((0, 0, top + 3.6), (0, 0, top + 7.4), 1.7, 1.4, FERRO, 0.14)
    f("s", 0, 0, top + 7.5, 2.5, 2.3, 0.2, FERRO, 0.0)
    for s in (-1, 1):
        for y in (-0.75, 0.75):
            turn([(0.12, -0.10), (0.55, -0.10), (0.48, 0.0), (0.55, 0.10), (0.12, 0.10)], CAST, (s * 0.8, y, top + 8.0), (pi / 2, 0, 0), segs=14, angle=30)
            bars([[(s * 0.8, y, top + 7.5), (s * 0.8, y, top + 8.05)]], 0.16, FERRO)
    add(L.cylinder(0.05, 3.0, (0, 0, top + 9.0), mat_name=STEEL, segments=6))
    # Cables trencats: una banda cau arran de torre i l'altra encara aguanta la cabina
    pipe([(0.8, -0.75, top + 8.5), (2.6, -0.8, top + 7.4), (3.9, -0.9, top + 2.0), (4.2, -1.1, 26.0), (4.9, -1.4, 12.0), (5.2, -1.8, 0.35), (6.4, -2.6, 0.06), (7.4, -1.9, 0.05)], 0.045, DARK, 0.6, 6)
    pipe([(-0.8, 0.75, top + 8.5), (-2.8, 0.75, top + 7.6), (-4.5, 0.75, top + 5.2), (-4.84, 0.75, top + 2.0)], 0.045, DARK, 0.6, 6)
    pipe([(-0.8, -0.75, top + 8.5), (-2.6, -0.75, top + 7.7), (-3.9, -0.7, top + 4.0), (-4.0, -0.6, 30.0), (-4.1, -0.4, 21.0)], 0.045, DARK, 0.5, 6)
    with group((-5.4, 0.75, top - 1.25), (0.05, 0.16, 0.3)):
        bars([[(0, 0, 3.35), (0, 0, 1.75)], [(-0.7, 0, 1.45), (0, 0, 1.95), (0.7, 0, 1.45)]], 0.11, STEEL)
        body_ = [(-1.15, -0.75), (1.15, -0.75), (1.15, 0.75), (-1.15, 0.75)]
        add(loft([[(x * k, y * k, z) for x, y in body_] for k, z in ((0.80, -1.0), (0.98, -0.75), (1.0, 0.05))], "Cabina", "MAT_KcMetalRed"))
        add(loft([[(x * k, y * k, z) for x, y in body_] for k, z in ((0.95, 0.0), (0.93, 0.95))], "Vidre", DARKG))
        bars([[(x, y, 0.0), (x * 0.96, y * 0.96, 1.0)] for x, y in body_ + [(-0.38, -0.75), (0.38, -0.75), (-0.38, 0.75), (0.38, 0.75)]], 0.10, "MAT_KcMetalRed")
        add(loft([[(x * k, y * k, z) for x, y in body_] for k, z in ((1.0, 0.94), (1.04, 1.05), (0.98, 1.32), (0.6, 1.5))], "Sostre", "MAT_KcMetalCream"))
    # Contrabandistes: corda amb politja, xarxa i bandera sense illa
    pipe([(3.4, 1.2, top + 0.4), (3.75, 1.2, top + 0.3), (3.8, 1.2, 2.2)], 0.02, ROPE, 0.1, 5)
    f("s", 3.8, -1.2, 1.75, 0.9, 0.9, 0.75, PLANK, 0.02)
    bars([[(3.8 + a, 1.2 + b, 2.1), (3.8, 1.2, 2.75)] for a in (-0.4, 0.4) for b in (-0.4, 0.4)], 0.025, ROPE)
    solid((0.9, 0.9, 0.8), (3.8, 1.2, 1.75))
    sheet(lambda a, b: Vector((-2.4 + 4.8 * a, -3.62 - 0.10 * sin(a * 9 + b), top + 1.3 - 0.95 * b)), 10, 3, 0.012, "MAT_KcTarpBlue")
    island_pole(0, 0, top + 9.0, 2.6, "aigua", 2.2, 1.3, 0.9, 6)
    solid((1.6, 1.6, top), (0, 0, top / 2))
    solid((6.6, 6.6, 0.6), (0, 0, top))
    solid((4.6, 4.6, 3.2), (0, 0, top + 2.0))
    anchor("npc", (3.0, -1.0, top + 0.34))
    anchor("light", (0, -3.0, top + 2.4))
    anchor("rail", (-5.4, 0.75, top + 2.0))
    anchor("climb", (1.25, -1.2, 0.1))
