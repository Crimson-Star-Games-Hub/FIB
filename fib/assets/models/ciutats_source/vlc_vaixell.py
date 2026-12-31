"""Puerto Hundido, El Dique: el portacontenidors encallat, en dues peces que encaixen.

Totes dues surten de la mateixa secció (`half`): mànega de 14 m i coberta a 8,80 m. La
proa va de x = -9 (junta) cap a +X; el tram de buc té la junta a x = +6.
"""
from vlc_parts import *  # noqa: F401,F403

HULL, BOOT, SHIPRUST, SDECK, VOID, SWHITE, BUFF = "MAT_ShipHull", "MAT_ShipRed", "MAT_ShipRust", "MAT_ShipDeck", "MAT_ShipVoid", "MAT_ShipWhite", "MAT_ShipBuff"
MAIN, FORE, BEAM, JOINT = 8.80, 10.70, 7.0, -9.0


def half(z):
    """Mitja mànega de la secció recta, amb el pantoc arrodonit."""
    return BEAM * (1 - 0.07 * max(0.0, 1 - z / 1.6) ** 2)


def stem(z):
    return 4.6 + 4.1 * (max(z, 0) / 12.0) ** 1.15


def bow(x, z):
    """Mitja mànega de la proa a (x, z): vertical a la junta, llançada i oberta cap amunt."""
    s = min(1.0, max(0.0, (x - JOINT) / (stem(z) - JOINT)))
    k = min(1.0, z / 10.0)
    return half(z) * max(0.0, 1 - s ** (1.7 + 2.2 * k)) ** (1.0 - 0.35 * k)


def crown(x):
    """Cota del cairell: amurada baixa a la coberta principal i alta al castell."""
    t = min(1.0, max(0.0, (x + 0.6) / 2.4))
    return 9.80 + 2.1 * t * t * (3 - 2 * t)


def hull_letters(words, x, z, h, side, step):
    """Lletres que segueixen la curva i l'obertura de la proa. `x` és on comença la paraula."""
    d = 1 if side < 0 else -1
    for i, ch in enumerate(words):
        cx = x + d * step * i
        if ch == " ":
            continue
        at = lambda a, b: Vector((a, side * bow(a, b), b))
        p = at(cx, z)
        t = (at(cx + d * 0.1, z) - at(cx - d * 0.1, z)).normalized()
        up = (at(cx, z + h) - p).normalized()
        n = t.cross(up).normalized()
        up = n.cross(t)
        text(ch, (0, 0, 0), h, SWHITE, 0.03, (0, 0, 0), res=1)
        bpy.context.view_layer.update()
        m = Matrix((t, up, n)).transposed().to_4x4()
        m.translation = p + n * 0.022
        P[-1].matrix_world = m @ P[-1].matrix_world


def streak(fn, x, z0, z1, w, side, mat=SHIPRUST):
    """Regalim de rovell enganxat al buc."""
    rows = []
    for i in range(6):
        t = i / 5
        z, q = z1 + (z0 - z1) * t, w * (1 - 0.75 * t) / 2
        rows.append([(x + s * q + 0.03 * sin(i * 2.1 + x), side * (fn(x + s * q, z) + 0.012), z) for s in (-1, 1)])
    grid_mesh(rows, mat, lambda c: (0, side, 0))


@asset("VLC_VaixellProa", "Vaixell portacontenidors, proa", "vehicle", "valencia", budget=24000)
def proa():
    """18 × 14 m i 12 m fins al cairell (17 amb el pal). La junta plana és a x = -9; s'hi puja per l'escala de corda del costat sud."""
    n = 18
    ss = [1 - (1 - i / n) ** 1.55 for i in range(n + 1)]
    levels = [0.0, 0.8, 1.7, 3.0, 4.4, 5.8, 7.2, 8.4]
    X = lambda s, z: JOINT + s * (stem(z) - JOINT)
    for side in (-1, 1):
        def col(s, zs):
            return [(X(s, z), side * bow(X(s, z), z), z) for z in zs]
        out = lambda c, side=side: (0.35, side, 0)
        grid_mesh([col(s, levels[:3]) for s in ss], BOOT, out, 40.0)
        rows, inner, lip = [], [], []
        for s in ss:
            zt = crown(X(s, 10.5))
            rows.append(col(s, levels[2:] + [(8.4 + zt) / 2, zt]))
            zd = (FORE if X(s, 10.5) > 2.0 else MAIN) - 0.05
            inner.append([(X(s, z) - 0.10 * s, side * max(0.0, bow(X(s, z), z) - 0.10), z) for z in (zd, zt)])
            lip.append((X(s, zt), side * max(0.0, bow(X(s, zt), zt) - 0.05), zt))
        grid_mesh(rows, HULL, out, 40.0)
        grid_mesh(inner, SWHITE, lambda c, side=side: (-0.3, -side, 0), 40.0)
        add(tube(lip, 0.085, HULL, 1, 6))
        for z, r in ((MAIN - 0.05, 0.055), (1.72, 0.03), (5.1, 0.025)):
            add(tube([(X(s, z), side * bow(X(s, z), z), z) for s in ss], r, SHIPRUST if z < 8 else HULL, 1, 5))
        for i, s in enumerate(ss[2:-3:2]):          # cartel·les de l'amurada
            x = X(s, 10.5)
            zd = FORE if x > 2.0 else MAIN
            b = bow(x, zd + 0.4) - 0.1
            add(bar3((x, side * (b - 0.02), crown(x) - 0.12), (x, side * (b - 0.45), zd), 0.05, 0.12, SWHITE, 0.0))
    # Bulb
    ball(1.0, (4.9, 0, 0.35), BOOT, (3.0, 0.95, 1.35), 18)
    clip_floor(P[-1])
    # Cobertes i mampara del castell
    for a, b, z in ((JOINT, 2.05, MAIN), (1.95, stem(FORE) - 0.05, FORE)):
        k = 14
        xs = [a + (b - a) * (1 - (1 - i / k) ** (1.6 if z > 9 else 1.0)) for i in range(k + 1)]
        grid_mesh([[(x, t * max(0.0, bow(x, z) - 0.06), z) for t in (-1, 0, 1)] for x in xs], SDECK, lambda c: (0, 0, 1))
        for x0_, x1_ in zip(xs[::2], xs[2::2]):
            w = 2 * bow((x0_ + x1_) / 2, z) - 0.1
            solid((x1_ - x0_, w, 1.0), ((x0_ + x1_) / 2, 0, z - 0.5))
    b = bow(2.0, 9.6)
    grid_mesh([[(2.0, t * (bow(2.0, z) - 0.05), z) for t in (-1, 1)] for z in (MAIN - 0.05, FORE)], SWHITE, lambda c: (-1, 0, 0))
    boxes([(1.97, y, 9.75, 0.10, 0.08, 1.9) for y in (-4.6, -3.2, -1.7, 1.7)], SWHITE)
    box((0.20, 2 * b - 0.3, 0.10), (1.95, 0, FORE - 0.04), SWHITE, 0.0, segs=1)
    f("w", 0.0, -1.94, MAIN + 1.0, 0.85, 0.08, 1.75, SHIPRUST, 0.02)
    ring(0.14, 0.02, (1.89, 0.0, MAIN + 1.05), IRON, (0, pi / 2, 0), 10, 4)
    anchor("door", (1.85, 0, MAIN), -90, 0.85, 1.75)
    solid((0.2, 2 * b - 0.2, 1.9), (2.05, 0, 9.75))
    stair_run(-0.95, 3.4, MAIN, FORE, 11, 0.265, 0.9, SDECK, 0, SWHITE)
    # Junta: mampara reculada amb reforços, on encaixa el tram de buc
    grid_mesh([[(JOINT + 0.25, t * (half(z) - 0.03), z) for t in (-1, 0, 1)] for z in (0, 0.8, 1.6, 5, MAIN - 0.02)], SHIPRUST, lambda c: (-1, 0, 0))
    boxes([(JOINT + 0.17, y, 4.4, 0.16, 0.10, 8.6) for y in (-5.6, -4.2, -2.8, -1.4, 0, 1.4, 2.8, 4.2, 5.6)] + [(JOINT + 0.15, 0, z, 0.20, 13.6, 0.12) for z in (3.0, 6.0)], SHIPRUST)
    # Escobenc, àncores i cadena
    for side in (-1, 1):
        x, z = 4.7, 7.9
        y = bow(x, z)
        t = Vector((0.2, side * (bow(x + 0.1, z) - bow(x - 0.1, z)), 0)).normalized()
        up = Vector((0, side * (bow(x, z + 0.1) - bow(x, z - 0.1)), 0.2)).normalized()
        nrm = (t.cross(up) if side < 0 else up.cross(t)).normalized()
        e = nrm.to_track_quat("Z", "Y").to_euler()
        turn([(0.30, -0.05), (0.52, -0.05), (0.56, 0.05), (0.46, 0.13), (0.30, 0.10)], HULL, (x, side * y, z), e, 14)
        turn([(0, 0.02), (0.34, 0.02), (0, 0.03)], VOID, (x, side * y, z), e, 14)
        if side < 0:
            anchor_iron(Vector((x, side * y, z)) + nrm * 0.10 - up * 0.80, t, up, nrm)
        else:                                        # l'altra es va llançar i ningú no la va recollir
            chain_links(Vector((x, y, z)) + nrm * 0.15, (x + 0.7, y + 1.6, 0.05), 0.25, 0.17)
        streak(bow, x - 0.15, 3.4, 7.4, 0.8, side)
    rng = Random(4)
    for side in (-1, 1):
        for i in range(9):
            x = -8.2 + 1.45 * i + rng.uniform(-0.3, 0.3)
            z = crown(x) - 1.0 if x < 1 else 10.5
            streak(bow, x, z - rng.uniform(2.0, 5.5), z, rng.uniform(0.18, 0.55), side)
        hull_letters("REINA DEL GOLF", -3.4 if side < 0 else 4.0, 8.72, 0.66, side, 0.57)
        for i in range(5):                           # marques de calat
            text(str(8 - i), (0, 0, 0), 0.24, SWHITE, 0.02, (0, 0, 0), res=0)
            zc = 4.0 - 0.55 * i
            xc = stem(zc) - 1.5
            p = Vector((xc, side * bow(xc, zc), zc))
            t = Vector((0.2, side * (bow(xc + 0.1, zc) - bow(xc - 0.1, zc)), 0)).normalized() * (1 if side < 0 else -1)
            up = Vector((0, side * (bow(xc, zc + 0.1) - bow(xc, zc - 0.1)), 0.2)).normalized()
            nn = t.cross(up).normalized()
            m = Matrix((t, nn.cross(t), nn)).transposed().to_4x4()
            m.translation = p + nn * 0.02
            bpy.context.view_layer.update()
            P[-1].matrix_world = m @ P[-1].matrix_world
    path = [(X(s, 0.5), -bow(X(s, 0.5), 0.5)) for s in ss] + [(X(s, 0.5), bow(X(s, 0.5), 0.5)) for s in ss[::-1][1:]]
    waterline(path, 6, 1.05, 0.7, False)
    # Castell: molinet, bites, ventiladors, pal
    cyl(0.32, 2.6, (4.1, 0, FORE + 0.62), SHIPRUST, (pi / 2, 0, 0), 12)
    for y in (-1.35, -0.45, 0.45, 1.35):
        turn([(0, -0.07), (0.58, -0.07), (0.58, 0.07), (0, 0.07)], IRON, (4.1, y, FORE + 0.62), (pi / 2, 0, 0), 14)
    for y in (-0.9, 0.9):
        box((0.9, 0.35, 0.9), (4.1, y, FORE + 0.42), SHIPRUST, 0.03, segs=1)
        chain_links((4.55, y, FORE + 0.95), (5.55, y * 0.95, FORE + 0.10), 0.05, 0.12)
        cyl(0.17, 0.10, (5.6, y * 0.95, FORE + 0.04), IRON, segs=10)
    solid((1.2, 2.9, 1.2), (4.1, 0, FORE + 0.6))
    for side in (-1, 1):
        for x in (2.9, 5.6):
            yy = side * (bow(x, FORE) - 0.75)
            for q in (-0.25, 0.25):
                turn([(0, 0), (0.13, 0), (0.13, 0.50), (0.18, 0.54), (0.18, 0.60), (0, 0.60)], IRON, (x + q, yy, FORE), segs=10)
            box((0.95, 0.34, 0.06), (x, yy, FORE + 0.02), IRON, 0.0, segs=1)
    lash(2.65, -(bow(2.9, FORE) - 0.75), FORE + 0.30, 0.13, 5)
    turn([(0.0, 0), (0.17, 0), (0.17, 0.62), (0.34, 0.66), (0.34, 0.76), (0.12, 0.92), (0, 0.94)], SWHITE, (2.7, 1.2, FORE), segs=12)
    turn([(0, 0), (0.17, 0), (0.14, 3.2), (0.10, 5.9), (0, 5.9)], BUFF, (3.0, 0, FORE), segs=10)
    solid((0.35, 0.35, 5.9), (3.0, 0, FORE + 2.9))
    boxes([(2.82, 0, FORE + 0.5 + 0.33 * i, 0.03, 0.36, 0.03) for i in range(15)] + [(2.86, q * 0.18, FORE + 2.8, 0.03, 0.03, 5.2) for q in (-1, 1)] + [(2.92, q * 0.18, FORE + 0.5 + 1.5 * i, 0.14, 0.03, 0.03) for q in (-1, 1) for i in range(4)], IRON)
    box((0.10, 2.0, 0.10), (3.0, 0, FORE + 4.9), BUFF, 0.0, segs=1)
    turn([(0, 0), (0.12, 0), (0.12, 0.24), (0, 0.28)], "MAT_LampWarm", (3.0, 0, FORE + 5.88), segs=8)
    anchor("light", (3.0, 0, FORE + 6.0))
    line((3.0, 0.95, FORE + 4.9), (6.9, 0.2, 11.95), 0.35, 0.018, ROPE, 8)
    # Els qui hi viuen: dos contenidors, un pis a sobre, roba, xarxa i hort
    cbox((-5.55, 1.75, MAIN), (0, 0, 0.0), "MAT_ContainerGreen", "tancades")
    cbox((-5.45, -1.55, MAIN), (0, 0, 0.03), "MAT_ContainerOrange", "obertes")
    cbox((-5.1, 0.35, MAIN + 2.62), (0, 0, 0.13), "MAT_ContainerWhite", "tancades")
    solid((6.1, 2.44, 2.6), (-5.55, 1.75, MAIN + 1.3))
    solid((6.1, 0.12, 2.6), (-5.45, -2.72, MAIN + 1.3))
    solid((6.1, 0.12, 2.6), (-5.45, -0.42, MAIN + 1.3))
    solid((0.12, 2.4, 2.6), (-8.4, -1.6, MAIN + 1.3))
    solid((6.1, 2.44, 2.6), (-5.1, 0.35, MAIN + 3.95), 7.4)
    yaw = 0.13
    with group((-5.1, 0.35, MAIN + 2.62), (0, 0, yaw)):
        f("s", 1.4, 1.20, 1.12, 0.86, 0.06, 1.98, W_BLUE, 0.005)
        f("s", -0.9, 1.20, 1.45, 1.1, 0.06, 0.8, W_CREAM, 0.005)
        f("s", -0.9, 1.215, 1.45, 0.98, 0.05, 0.68, "MAT_LampWarm", 0.0)
        fboxes("s", [(-0.9, 1.24, 1.45, 0.04, 0.03, 0.7), (-0.9, 1.24, 1.45, 1.0, 0.03, 0.04)], W_CREAM)
    deck(-7.9, -2.4, -2.85, -1.05, MAIN + 2.66, 3, "y", 0.22, mats=(PLANKG, DRIFT, PLANK), skip=())
    rail_run([(-7.85, -2.8), (-3.2, -2.8)], MAIN + 2.66, IRON)
    ladder("s", -2.75, 2.92, MAIN, MAIN + 3.6, 0.42, IRON, False)
    anchor("climb", (-2.75, -3.1, MAIN))
    laundry((-2.30, -1.0, MAIN + 2.4), (1.99, -4.4, MAIN + 1.75), 2, n=4, sag=0.12)
    lantern_oil(-2.45, -1.55, MAIN + 2.64, 0.12)
    for i in range(3):
        box((1.1, 0.45, 0.34), (-1.2 + 0.0 * i, 4.9 - 0.62 * i, MAIN + 0.17), PLANKG, 0.0, segs=1) if i < 1 else None
    for i in range(4):
        plant(-1.6 + 0.27 * i, 4.9, MAIN + 0.33, 0.5, 8, i, "MAT_KcLeafLight")
    # Escala de gat de corda fins a l'aigua
    x = -6.4
    for q in (-0.22, 0.22):
        line((x + q, -7.02, 9.86), (x + q, -7.13, 9.6), 0.0, 0.02, ROPE, 1)
        line((x + q, -7.13, 9.6), (x + q, -7.13, 0.35), 0.0, 0.018, ROPE, 1)
    boxes([(x, -7.13, 0.55 + 0.32 * i, 0.52, 0.08, 0.035) for i in range(28)], PLANK)
    anchor("climb", (x, -7.35, DECK))
    # Col·lisions del buc
    for i in range(9):
        xm = JOINT + 1.0 + 2.0 * i
        for z0, z1 in ((0, 3), (3, 6), (6, 8.8)):
            w = 2 * bow(xm, (z0 + z1) / 2)
            if w > 0.5 and xm + 1 < stem(z0) + 1:
                solid((2.0, w, z1 - z0), (xm, 0, (z0 + z1) / 2))
    for side in (-1, 1):
        pts = [(X(s, 10.8), side * (bow(X(s, 10.8), 10.8) - 0.05)) for s in ss[::3]]
        for (xa, ya), (xb, yb) in zip(pts, pts[1:]):
            zt = crown((xa + xb) / 2)
            d = Vector((xb - xa, yb - ya))
            solid((d.length, 0.14, 1.15), ((xa + xb) / 2, (ya + yb) / 2, zt - 0.55), math_deg(atan2(d.y, d.x)))
    anchor("npc", (-0.6, -2.5, MAIN), 180)
    thrift({"MAT_ContainerWhite": SWHITE, SALT: WEED, ZINC: IRON, "MAT_KcClothRed": "MAT_ContainerOrange", "MAT_KcTarpBlue": W_BLUE, STEEL: IRON, DRIFT: PLANKG, W_CREAM: SWHITE})


def anchor_iron(p, t, up, n):
    """Àncora de patent plegada contra el buc: canya, creu i dues ungles."""
    m = Matrix((t, up, n)).transposed().to_4x4()
    m.translation = p
    k = len(P)
    box((0.26, 1.9, 0.24), (0, 0.1, 0), RUST, 0.03, segs=1)
    box((1.25, 0.42, 0.40), (0, -0.85, 0), RUST, 0.06, segs=1)
    for s in (-1, 1):
        add(loft([[(s * 0.36, -0.95, -0.14), (s * 0.80, -0.95, -0.14), (s * 0.80, -0.95, 0.14), (s * 0.36, -0.95, 0.14)],
                  [(s * 0.40, -0.2, 0.10), (s * 0.92, -0.2, 0.10), (s * 0.92, -0.2, 0.26), (s * 0.40, -0.2, 0.26)],
                  [(s * 0.60, 0.65, 0.30), (s * 0.68, 0.65, 0.30), (s * 0.68, 0.65, 0.36), (s * 0.60, 0.65, 0.36)]], "Ungla", RUST))
    bpy.context.view_layer.update()
    for o in P[k:]:
        o.matrix_world = m @ o.matrix_world


@asset("VLC_VaixellTram", "Vaixell, tram de buc trencat", "vehicle", "valencia", budget=24000)
def tram():
    """12 × 14 m. La junta és a x = +6; a l'oest el buc és obert i s'hi entra a 0,60 m. Dues escales pugen a la coberta, a 8,80 m."""
    rng = Random(7)
    zs = [0.0, 0.6, 1.15, 1.7, 2.3, 3.0, 3.7, 4.4, 5.1, 5.8, 6.5, 7.2, 8.0, 8.8, 9.8]
    rag = {}
    for side in (-1, 1):
        lean = 0.0
        for k, z in enumerate(zs):
            lean = max(-0.35, min(1.9, lean + rng.uniform(-0.75, 0.85)))
            rag[(side, k)] = -5.85 + lean + (0.5 if side < 0 else 0.0) * (z / 9)
        fn = lambda x, z: half(z)
        def rows(ks, off=0.0, shift=0.0, bend=0.0):
            out = []
            for k in ks:
                a = rag[(side, k)] + shift + (0.25 * (k % 2) if shift else 0)
                r = []
                for i in range(7):
                    x = a + (6.0 - a) * i / 6
                    curl = bend * max(0.0, 1 - i / 1.0) * (0.5 + 0.5 * sin(k * 2.4))
                    r.append((x, side * (half(zs[k]) - off + curl), zs[k]))
                out.append(r)
            return out
        grid_mesh(rows(range(0, 4), 0.0, 0.0, 0.18), BOOT, lambda c, side=side: (0, side, 0))
        grid_mesh(rows(range(3, 15), 0.0, 0.0, 0.30), HULL, lambda c, side=side: (0, side, 0))
        grid_mesh(rows(range(0, 14), 0.045, 0.0, 0.30), SHIPRUST, lambda c, side=side: (0, -side, 0))
        grid_mesh(rows(range(13, 15), 0.05), SWHITE, lambda c, side=side: (0, -side, 0))
        grid_mesh(rows(range(1, 14), 0.62, 1.15), BUFF, lambda c, side=side: (0, -side, 0))
        add(tube([(rag[(side, 14)] + 0.05, side * 6.95, 9.8), (6.0, side * 6.95, 9.8)], 0.085, HULL, 1, 6))
        for z, r in ((MAIN - 0.05, 0.055), (1.72, 0.03), (5.1, 0.025)):
            add(tube([(-3.6, side * half(z), z), (6.0, side * half(z), z)], r, SHIPRUST if z < 8 else HULL, 1, 5))
        for i in range(5):                           # quadernes entre folres
            x = -4.7 + 0.8 * i
            boxes([(x, side * 6.66, z, 0.05, 0.60, 1.9) for z in (1.6, 3.5, 5.4, 7.4)], SHIPRUST)
        for z in (2.5, 4.45, 6.4):                   # palmejars que surten més que la xapa
            box((4.2, 0.55, 0.05), (-3.55 - 0.4 * sin(z), side * 6.66, z), SHIPRUST, 0.0, segs=1)
        for i in range(6):
            x = -3.3 + 1.6 * i + rng.uniform(-0.2, 0.2)
            streak(fn, x, 8.75 - rng.uniform(2.0, 5.5), 8.75, rng.uniform(0.2, 0.55), side)
        solid((10.6, 0.7, MAIN), (0.7, side * 6.65, MAIN / 2))
        solid((10.0, 0.14, 1.0), (1.0, side * 6.95, 9.3))
    # Fons, entrepont i coberta
    torn = lambda y, a, seed: a + 0.55 * noise.noise(Vector((y * 0.9, seed, 0))) + 0.35 * noise.noise(Vector((y * 2.7, seed + 5, 0)))
    ys = [-6.4 + 12.8 * i / 16 for i in range(17)]
    plate(ys, lambda y: torn(y, -5.5, 1), 5.8, DECK, 0.12, BUFF)
    solid((11.3, 12.8, 0.6), (0.15, 0, 0.30))
    boxes([(-5.2 + 1.4 * i, 0, 0.30, 0.06, 12.8, 0.50) for i in range(4)], SHIPRUST)
    plate([-6.4, -2.0, 2.0, 6.4], lambda y: 1.75, 5.8, 4.70, 0.10, SDECK)
    solid((4.05, 12.8, 0.2), (3.78, 0, 4.60))
    boxes([(1.80, 0, 4.50, 0.10, 12.8, 0.32), (3.7, 0, 4.50, 0.10, 12.8, 0.30)], SHIPRUST)
    for y in (-4.6, 0, 4.6):
        cyl(0.13, 4.0, (1.85, y, 2.6), SHIPRUST, segs=8)
        solid((0.26, 0.26, 4.0), (1.85, y, 2.6))
    rail_run([(1.80, -3.0), (1.80, 3.05)], 4.70, IRON)
    for s in (-1, 1):
        yy = [s * (4.4 + 2.55 * i / 5) for i in range(6)]
        plate(yy, lambda y: torn(y, -5.0, 9 + s), 6.0, MAIN, 0.10, SDECK)
        solid((10.6, 2.5, 0.2), (0.7, s * 5.68, MAIN - 0.1))
        boxes([(-3.6 + 1.6 * i, s * 5.6, MAIN - 0.24, 0.08, 2.4, 0.30) for i in range(6)], SHIPRUST)
    plate([-4.4, -1.5, 1.5, 4.4], lambda y: 4.0, 6.0, MAIN, 0.10, SDECK)
    solid((2.0, 8.8, 0.2), (5.0, 0, MAIN - 0.1))
    # Braçola de l'escotilla
    boxes([(0.0 + 0.2, -4.42, MAIN + 0.40, 8.4, 0.10, 0.86), (0.75, 4.42, MAIN + 0.40, 6.6, 0.10, 0.86), (4.0, 0, MAIN + 0.40, 0.10, 8.8, 0.86)], SWHITE)
    boxes([(0.2, -4.42, MAIN + 0.85, 8.5, 0.24, 0.07), (0.75, 4.42, MAIN + 0.85, 6.7, 0.24, 0.07), (4.0, 0, MAIN + 0.85, 0.24, 9.0, 0.07)], SWHITE)
    solid((8.4, 0.14, 0.9), (0.2, -4.42, MAIN + 0.42))
    solid((6.6, 0.14, 0.9), (0.75, 4.42, MAIN + 0.42))
    solid((0.14, 8.8, 0.9), (4.0, 0, MAIN + 0.42))
    # Mampara de l'est, amb reforços
    grid_mesh([[(5.80, y, z) for y in (-6.4, 0, 6.4)] for z in (0.5, 4.6, MAIN - 0.05)], BUFF, lambda c: (-1, 0, 0))
    grid_mesh([[(5.84, t * (half(z) - 0.04), z) for t in (-1, 0, 1)] for z in (0, 0.8, 1.6, 5, MAIN - 0.05)], SHIPRUST, lambda c: (1, 0, 0))
    boxes([(5.74, y, 4.6, 0.12, 0.09, 8.1) for y in (-5.4, -3.6, -1.8, 0, 1.8, 3.6, 5.4)], BUFF)
    solid((0.2, 13.4, MAIN), (5.85, 0, MAIN / 2))
    # Escales: bodega → entrepont → coberta
    stair_run(-4.25, -3.65, DECK, 4.70, 24, 0.25, 1.0, SDECK, 1)
    stair_run(1.75, 3.65, 4.70, MAIN, 24, -0.25, 1.0, SDECK, -1)
    box((1.1, 1.75, 0.10), (-4.78, 3.95, MAIN - 0.05), SDECK, 0.0, segs=1)
    solid((1.1, 1.75, 0.2), (-4.78, 3.95, MAIN - 0.1))
    add(bar3((-4.8, 3.2, MAIN - 0.14), (-4.8, 4.9, MAIN - 0.14), 0.10, 0.12, SHIPRUST, 0.0))
    # Càrrega: dos contenidors apilats a la bodega i un que ha relliscat per la borda
    cbox((-1.6, 0.55, DECK), (0, 0, 0.04), "MAT_ContainerGreen", "obertes")
    cbox((-1.3, 0.45, DECK + 2.62), (0, 0, -0.10), "MAT_ContainerWhite", "tancades")
    solid((6.0, 0.14, 2.6), (-1.6, 1.70, DECK + 1.3), 2.3)
    solid((6.0, 0.14, 2.6), (-1.6, -0.60, DECK + 1.3), 2.3)
    solid((0.14, 2.4, 2.6), (-4.6, 0.45, DECK + 1.3))
    solid((6.06, 2.44, 2.6), (-1.3, 0.45, DECK + 3.92), -5.7)
    cbox((0.6, -6.05, MAIN + 0.02), (radians(3.0), 0, 0.10), "MAT_ContainerOrange", "tancades")
    solid((6.06, 2.44, 2.6), (0.6, -6.05, MAIN + 1.3), 5.7)
    line((-2.2, -5.0, MAIN + 2.5), (-2.4, -4.45, MAIN + 0.9), 0.0, 0.03, ROPE, 1)
    line((3.4, -4.7, MAIN + 2.5), (3.4, -4.45, MAIN + 0.9), 0.0, 0.03, ROPE, 1)
    # Poble de la bodega
    laundry((-3.2, 1.8, 3.9), (-3.0, 6.1, 4.3), 4, n=4, sag=0.15)
    for x, y, z in ((-3.6, -0.75, 3.05), (1.85, 0.8, 4.36), (-2.0, 4.6, MAIN - 0.36)):
        lantern_oil(x, y, z, 0.12)
    pipe([(-3.6, -0.55, 3.10), (-3.6, -0.76, 3.06)], 0.015, IRON, 0, 5)
    for i, (x, y, m) in enumerate(((3.0, -5.4, BLUE), (3.7, -5.5, BLUE), (3.3, 5.5, ORANGE))):
        turn([(0, 0), (0.29, 0), (0.29, 0.28), (0.305, 0.30), (0.29, 0.32), (0.29, 0.58), (0.305, 0.60), (0.29, 0.62), (0.29, 0.88), (0, 0.88)], m, (x, y, 4.70), segs=12)
        solid((0.6, 0.6, 0.9), (x, y, 5.15))
    box((1.8, 0.8, 0.07), (3.9, 2.6, 5.45), PLANK, 0.0, segs=1)
    boxes([(3.9 + a * 0.75, 2.6 + b * 0.3, 5.07, 0.07, 0.07, 0.74) for a in (-1, 1) for b in (-1, 1)], PLANK)
    solid((1.8, 0.8, 0.8), (3.9, 2.6, 5.1))
    for i in range(4):
        box((1.9, 0.22, 0.04), (-4.7 + 0.0 * i, -1.9 + 0.24 * i, DECK + 0.025), PLANKG, 0.0, (0, 0, 0.04 * (i - 1.5)), 1)
    waterline([(-4.6, -6.6), (6.0, -6.6)], 3, 1.05, 0.7)
    waterline([(6.0, 6.6), (-4.6, 6.6)], 5, 1.05, 0.7)
    strands([(torn(y, -5.4, 1), y, DECK - 0.02) for y in ys[1:-1]], 4, 4, 0.4)
    debris(-4.6, 5.0, 0.9, 0.35, 3, 7, (SHIPRUST, "MAT_KcMetalGrey"), DECK - 0.02, False)
    anchor("npc", (3.0, -1.0, 4.70), -90)
    anchor("npc", (-4.6, -1.8, DECK), -90)
    thrift({"MAT_ContainerWhite": SWHITE, SALT: WEED, "MAT_KcClothRed": "MAT_ContainerOrange", "MAT_KcTarpBlue": BLUE, STEEL: IRON, "MAT_KcMetalGrey": SHIPRUST, "MAT_Dust": SHIPRUST, ORANGE: "MAT_ContainerOrange", RUST: SHIPRUST, PLANK: PLANKG})


def plate(ys, west, x1, z, t, mat):
    """Planxa de coberta amb la vora oest esquinçada: `west(y)`."""
    grid_mesh([[(west(y), y, z), (x1, y, z)] for y in ys], mat, lambda c: (0, 0, 1))
    grid_mesh([[(west(y), y, z - t), (x1, y, z - t)] for y in ys], SHIPRUST, lambda c: (0, 0, -1))
    grid_mesh([[(west(y), y, z - t), (west(y), y, z)] for y in ys], SHIPRUST, lambda c: (-1, 0, 0))
