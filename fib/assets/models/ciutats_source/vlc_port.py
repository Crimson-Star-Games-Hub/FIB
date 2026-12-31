"""Puerto Hundido, el port: grua caiguda, tinglado modernista, contenidors inundats i far."""
from kit_arrabal_mercado import crate, fish

from vlc_parts import *  # noqa: F401,F403
from vlc_parts import A
from kit_ensanche_obra import lattice  # noqa: E402  (el de `vlc_parts` és un altre)

CRANE = "MAT_KcMetalYellow"


@asset("VLC_GruaCaiguda", "Grua de port caiguda", "infra", "valencia", budget=16000)
def grua():
    """26 × 8 m. El pòrtic aguanta a l'oest i la ploma ha caigut cap a l'est: s'hi puja a peu, de 0,60 a 6,70 m."""
    px, hp = -9.0, 6.6
    # Bogis i bigues de rodadura
    for y in (-3.2, 3.2):
        box((7.4, 0.55, 0.70), (px, y, 0.95), CRANE, 0.03, segs=1)
        solid((7.4, 0.6, 1.3), (px, y, 0.65))
        box((8.4, 0.16, 0.14), (px, y, 0.07), RUST, 0.0, segs=1)
        for x in (-2.9, -2.0, 2.0, 2.9):
            turn([(0, -0.10), (0.34, -0.10), (0.34, -0.05), (0.28, -0.05), (0.28, 0.06), (0.10, 0.10), (0, 0.10)], RUST, (px + x, y, 0.46), (pi / 2, 0, 0), 14)
            f("s", px + x, 3.2 * (1 if y < 0 else -1) + 0.14, 0.72, 0.30, 0.06, 0.6, IRON, 0.0)
    # Potes, tirants i plataforma
    legs = [(-2.6, -3.2), (2.6, -3.2), (2.6, 3.2), (-2.6, 3.2)]
    for x, y in legs:
        add(bar3((px + x, y, 1.2), (px + x * 0.72, y * 0.78, hp - 0.4), 0.42, 0.42, CRANE, 0.02))
        for z in (1.35, 3.7):
            t = (z - 1.2) / (hp - 1.6)
            box((0.56, 0.56, 0.07), (px + x * (1 - 0.28 * t), y * (1 - 0.22 * t), z), RUST, 0.0, segs=1)
        solid((0.6, 0.6, hp), (px + x * 0.87, y * 0.9, hp / 2))
    P_ = lambda x, y, z: Vector((px + x * (1 - 0.28 * (z - 1.2) / (hp - 1.6)), y * (1 - 0.22 * (z - 1.2) / (hp - 1.6)), z))
    for (xa, ya), (xb, yb) in zip(legs, legs[1:] + legs[:1]):
        add(bar3(P_(xa, ya, 3.7), P_(xb, yb, 3.7), 0.18, 0.20, CRANE, 0.0))
        if xa != xb:
            add(bar3(P_(xa, ya, 1.4), P_(xb, yb, 3.7), 0.11, 0.11, CRANE, 0.0))
        add(bar3(P_(xa, ya, 3.8), P_(xb, yb, hp - 0.5), 0.11, 0.11, CRANE, 0.0))
        add(bar3(P_(xb, yb, 3.8), P_(xa, ya, hp - 0.5), 0.11, 0.11, CRANE, 0.0))
    box((5.0, 6.2, 0.34), (px, 0, hp - 0.22), CRANE, 0.02, segs=1)
    box((5.6, 6.8, 0.05), (px, 0, hp - 0.025), RUST, 0.0, segs=1)
    solid((5.6, 6.8, 0.3), (px, 0, hp - 0.15))
    hx, hy = px + 2.76, 3.36
    rail_run([(hx, -0.95), (hx, -hy), (px - 2.76, -hy), (px - 2.76, hy), (hx, hy), (hx, 0.95)], hp, IRON)
    # Escala de gat del pòrtic
    ladder("w", 0.0, -px + 2.45, 0.1, hp + 1.0, 0.5, IRON, True)
    anchor("climb", (px - 2.7, 0, 0.1))
    # Corona giratòria i caseta, vençudes cap endavant
    turn([(0, 0), (1.45, 0), (1.45, 0.16), (1.30, 0.18), (1.30, 0.34), (1.50, 0.36), (1.50, 0.50), (0, 0.50)], RUST, (px - 0.35, 0, hp), segs=26)
    for i in range(26):
        a = tau * i / 26
        box((0.10, 0.09, 0.14), (px - 0.35 + 1.36 * cos(a), 1.36 * sin(a), hp + 0.27), IRON, 0.0, (0, 0, a), 1)
    k = len(P)
    with group((px - 0.35, 0, hp + 0.48), (0, radians(7), 0)):
        box((4.3, 3.0, 0.24), (-0.5, 0, 0.12), CRANE, 0.0, segs=1)
        hs = {"s": [(-1.4, 1.35, 1.1, 0.9), (0.35, 1.28, 0.9, 1.95)], "n": [(-1.0, 1.35, 1.1, 0.9)], "e": [(0.55, 1.55, 1.5, 1.3)]}
        body(-2.5, 1.2, -1.4, 1.4, 2.6, hs, t=0.10, z0=0.24, mat=CRANE, bevel=0.0, collide=False)
        box((3.9, 3.0, 0.08), (-0.65, 0, 2.64), RUST, 0.0, segs=1)
        box((3.3, 2.4, 0.04), (-0.65, 0, 0.27), PLANKG, 0.0, segs=1)
        for face, o, q in (("s", 1.4, hs["s"][0]), ("n", 1.4, hs["n"][0]), ("e", 1.2, hs["e"][0])):
            u, z, w, hh = q
            fboxes(face, [(u + a * w / 2, o - 0.05, z, 0.06, 0.08, hh) for a in (-1, 0, 1)] + [(u, o - 0.05, z + a * hh / 2, w, 0.08, 0.06) for a in (-1, 1)], IRON)
            f(face, u - w / 4, o - 0.05, z, w / 2, 0.015, hh, GLASS, 0.0)
        box((0.9, 2.6, 1.3), (-3.0, 0, 0.72), "MAT_KcConcretePale", 0.03, segs=1)       # contrapès
        for y in (-1.0, 1.0):                                                          # cavallet
            add(bar3((0.9, y, 2.6), (-0.9, y * 0.35, 5.2), 0.14, 0.14, CRANE, 0.0))
            add(bar3((-2.3, y, 2.6), (-0.9, y * 0.35, 5.2), 0.14, 0.14, CRANE, 0.0))
        cyl(0.16, 0.9, (-0.9, 0, 5.15), RUST, (pi / 2, 0, 0), 10)
        box((0.95, 1.8, 0.26), (-1.6, 0.1, 0.41), "MAT_KcClothRed", 0.03, segs=1)
        lantern_oil(0.4, 0.4, 2.60, 0.25, False)
    anchor("light", (px + 0.3, 0.4, hp + 2.4))
    solid((4.0, 2.9, 2.7), (px - 1.0, 0, hp + 1.75))
    # Ploma: de la vora del pòrtic a terra; a sobre hi han clavat taulons
    a, b = Vector((px + 2.35, 0, hp - 0.72)), Vector((12.4, 0, 0.10))
    wa, wb = 1.25, 0.85
    lattice(a, b, wa, wb, 22, CRANE, 0.12, 0.06)
    d = (b - a).normalized()
    up = Vector((-d.z, 0, d.x))
    n = 86
    rng, rows = Random(6), {PLANK: [], PLANKG: [], DRIFT: []}
    tilt = -atan2(d.z, d.x)
    top = lambda t: a.lerp(b, t) + up * ((wa + (wb - wa) * t) / 2 + 0.085)
    for i in range(n):
        if i in (29, 30, 55):
            continue
        p = top((i + 0.5) / n)
        rows[rng.choice((PLANK, PLANKG, PLANKG, DRIFT))].append((p.x, rng.uniform(-0.05, 0.05), p.z, 0.20, 1.45 + rng.uniform(-0.1, 0.1), 0.035, rng.uniform(-0.03, 0.03), tilt))
    for m, r in rows.items():
        boxes(r, m)
    k = 34
    for i in range(k):
        p, q = top(i / k), top((i + 1) / k)
        solid((abs(q.x - p.x) + 0.02, 1.4, 0.30), ((p.x + q.x) / 2, 0, (p.z + q.z) / 2 - 0.13))
    for s in (-1, 1):
        pts = [top(i / 9) for i in range(10)]
        for p in pts:
            add(bar3((p.x, s * 0.72, p.z - 0.10), (p.x, s * 0.72, p.z + 0.98), 0.045, 0.045, SLEEPER, 0.0))
        for h_ in (0.95, 0.5):
            for p, q in zip(pts, pts[1:]):
                line((p.x, s * 0.72, p.z + h_), (q.x, s * 0.72, q.z + h_), 0.08, 0.013, ROPE, 4)
        for p, q in zip(pts, pts[1:]):
            solid((abs(q.x - p.x), 0.08, 1.0), ((p.x + q.x) / 2, s * 0.72, (p.z + q.z) / 2 + 0.5))
    box((1.3, 1.6, 0.10), (px + 2.55, 0, hp - 0.03), PLANKG, 0.0, segs=1)
    # Cap de la ploma: politges, cable fluix i ganxo a terra
    for y in (-0.22, 0.22):
        turn([(0, -0.05), (0.34, -0.05), (0.34, 0.05), (0, 0.05)], RUST, (12.55, y, 0.40), (pi / 2, 0, 0), 14)
    cyl(0.07, 1.0, (12.55, 0, 0.40), RUST, (pi / 2, 0, 0), 8)
    peak = Vector((px - 0.60, 0, hp + 5.75))
    for y in (-0.25, 0.25):
        line(peak + Vector((0, y, 0)), (top(0.62).x, y * 2.6, top(0.62).z - 0.05), 0.9, 0.022, IRON, 12)
    line((12.5, 0.22, 0.72), (13.2, 1.9, 0.08), 0.12, 0.022, IRON, 5)
    turn([(0, 0), (0.24, 0.05), (0.30, 0.3), (0.24, 0.62), (0, 0.66)], CRANE, (13.0, 2.0, 0.30), (pi / 2 - 0.2, 0, 0.7), 12)
    ball(0.12, (12.95, 2.05, 0.32), RUST, segs=8)
    pipe([(12.75, 2.35, 0.28), (12.45, 2.60, 0.18), (12.15, 2.55, 0.14), (12.10, 2.25, 0.14), (12.35, 2.12, 0.16), (12.95, 2.05, 0.32)], 0.065, RUST, 0.15, 7, 3)
    # Marca de l'aigua, roba i fanals
    for y in (-3.2, 3.2):
        tide_box(px - 3.7, px + 3.7, y - 0.28, y + 0.28, int(y * 3), 0.86, 0.45)
    strands([tuple(a.lerp(b, t) - up * 0.5 + Vector((0, s * 0.45, 0))) for t in (0.86, 0.9, 0.94, 0.98) for s in (-1, 1)], 3, 6, 0.3)
    laundry((px - 2.1, -2.75, 4.9), (px + 2.1, -2.75, 4.9), 2, n=5, sag=0.12)
    lantern_oil(px + 2.76, -1.0, hp + 0.98, 0.0)
    thrift({ZINC: IRON, STEEL: IRON, "MAT_KcTarpBlue": "MAT_KcClothWhite", PLANK: DRIFT})


@asset("VLC_Tinglado", "Tinglado modernista", "edifici", "valencia", budget=24000)
def tinglado():
    """Nau oberta de 12 × 12 m amb el moll a 0,60 m; façanes ceràmiques a sud i a nord. Es poden encadenar per Y."""
    x0, x1, y0, y1, zf = -6.0, 6.0, -6.0, 6.0, DECK
    box((12.0, 12.0, 0.34), (0, 0, 0.17), COURSE, 0.0, segs=1)
    box((11.5, 11.5, 0.26), (0, 0, zf - 0.135), "MAT_KcPanot", 0.0, segs=1)
    for s in (-1, 1):
        box((12.06, 0.32, 0.27), (0, s * 5.87, zf - 0.13), GODELLA, 0.02, segs=1)
        box((0.32, 11.42, 0.27), (s * 5.87, 0, zf - 0.13), GODELLA, 0.02, segs=1)
    solid((12.0, 12.0, 0.6), (0, 0, 0.3))
    tide_box(x0, x1, y0, y1, 5, 0.56, 0.5)
    zc = 4.55
    # Columnes de fosa amb cartel·les de cercles
    ys = (-3.0, 0.0, 3.0)
    for s in (-1, 1):
        for y in ys:
            x = s * 5.45
            turn([(0, 0), (0.26, 0), (0.26, 0.12), (0.17, 0.20), (0.17, 0.75), (0.21, 0.80), (0.21, 0.86), (0.12, 0.95), (0.095, 3.35), (0.15, 3.40), (0.15, 3.46), (0.11, 3.52), (0.20, 3.86), (0.20, 3.95), (0, 3.95)],
                 "MAT_KcIronGreen", (x, y, zf), segs=9, angle=32)
            solid((0.4, 0.4, 4.0), (x, y, zf + 2.0))
            for d in (-1, 1):
                pts = [(x, y + d * 0.12, 3.35), (x, y + d * 0.35, 4.0), (x, y + d * 0.85, 4.40), (x, y + d * 1.35, 4.50)]
                pipe(pts, 0.035, "MAT_KcIronGreen", 0.3, 5, 3)
                ring(0.20, 0.025, (x, y + d * 0.34, 4.27), "MAT_KcIronGreen", (0, pi / 2, 0), 10, 3)
                ring(0.10, 0.02, (x, y + d * 0.68, 4.42), "MAT_KcIronGreen", (0, pi / 2, 0), 8, 3)
            pipe([(x - s * 0.12, y, 3.35), (x - s * 0.5, y, 4.15), (x - s * 1.25, y, 4.62)], 0.035, "MAT_KcIronGreen", 0.3, 5, 3)
        box((0.20, 11.2, 0.26), (s * 5.45, 0, zc + 0.08), "MAT_KcIronGreen", 0.0, segs=1)
        # Ràfec de ceràmica retallada
        items = []
        for i in range(28):
            y = -5.4 + 0.4 * i
            items.append((s * 6.02, y, zc - 0.05 - 0.05 * (i % 2), 0.03, 0.38, 0.34 + 0.10 * (i % 2)))
        boxes(items, W_GREEN)
    # Encavallades de ferro
    zr = 7.25
    for y in ys:
        for a, b, w in (((-5.45, zc + 0.2), (0, zr), 0.12), ((5.45, zc + 0.2), (0, zr), 0.12), ((-5.45, zc + 0.15), (5.45, zc + 0.15), 0.08), ((0, zc + 0.15), (0, zr), 0.06),
                        ((-2.7, zc + 0.15), (-2.7, 5.95), 0.05), ((2.7, zc + 0.15), (2.7, 5.95), 0.05), ((-2.7, 5.9), (0, zc + 0.18), 0.05), ((2.7, 5.9), (0, zc + 0.18), 0.05)):
            add(bar3((a[0], y, a[1]), (b[0], y, b[1]), w, w, "MAT_KcIronGreen", 0.0))
        ring(0.34, 0.03, (0, y, zr - 0.75), "MAT_KcIronGreen", (pi / 2, 0, 0), 14, 4)
    for s in (-1, 1):
        for t in (0.12, 0.38, 0.64, 0.90):
            box((0.10, 11.4, 0.12), (s * 5.45 * (1 - t), 0, zc + 0.28 + (zr - zc - 0.2) * t), SLEEPER, 0.0, segs=1)
    # Teulada; al vessant est hi falta un tram i s'hi ha posat una lona
    lo = zc + 0.12
    tiles(P, (-6.25, 5.62, lo), (-6.25, -5.62, lo), (0, 5.62, zr + 0.15), (0, -5.62, zr + 0.15), 5, rafters=False)
    tiles(P, (6.25, -5.62, lo), (6.25, 1.7, lo), (0, -5.62, zr + 0.15), (0, 1.7, zr + 0.15), 5, rafters=False)
    tiles(P, (6.25, 4.1, lo), (6.25, 5.62, lo), (0, 4.1, zr + 0.15), (0, 5.62, zr + 0.15), 5, rafters=False)
    ridge(P, (0, -5.62, zr + 0.18), (0, 5.62, zr + 0.18))
    sheet(lambda a, b: (6.1 - 6.0 * a, 1.62 + 2.56 * b, lo + 0.16 + (zr - lo) * a - 0.16 * sin(pi * b) * (1 + 0.4 * sin(a * 9))), 9, 5, 0.012, "MAT_KcTarpBlue")
    solid((11.6, 11.2, 0.3), (0, 0, zc + 0.35))
    for face, o in (("s", 6.0), ("n", 6.0)):
        port_front(face, o, face == "s")
    # Vida: llotja de peix, barca penjada, xarxes
    for x, y in ((-3.4, 0.6), (3.2, -1.6)):
        box((2.6, 1.0, 0.07), (x, y, zf + 0.86), "MAT_KcMarbleWhite", 0.01, segs=1)
        boxes([(x + a * 1.1, y + b * 0.38, zf + 0.41, 0.08, 0.08, 0.82) for a in (-1, 1) for b in (-1, 1)] + [(x, y, zf + 0.25, 2.2, 0.8, 0.04)], SLEEPER)
        for i in range(5):
            fish(x - 0.8 + 0.40 * i, y + 0.05 * (i % 2), zf + 0.90, 0.50, 1.4 + 0.12 * (i % 3))
        solid((2.6, 1.0, 0.9), (x, y, zf + 0.45))
    rowboat(0.0, 0.0, 4.95, 0.12, 3.6, 1.2, 0.42, W_CREAM, W_RED, True, 0.0, 3, 4)
    for y in (-1.25, 1.25):
        for s in (-1, 1):
            line((s * 0.70, y, 4.95), (s * 0.95, y * 2.4, 4.72), 0.0, 0.018, ROPE, 1)
        box((1.5, 0.10, 0.08), (0, y, 4.93), SLEEPER, 0.0, segs=1)
    crossed_net(lambda a, b: (-5.44, -2.92 + 2.84 * a, 4.45 - 2.2 * b * (0.75 + 0.25 * sin(a * 5))), 12, 8)
    for i, (x, y) in enumerate(((4.6, 1.3), (4.55, 2.0), (-4.7, 4.3), (-4.6, -4.4))):
        crate(x, y, zf, 0.62, 0.45, 0.32, 0.1 * i, PLANKG)
        solid((0.62, 0.45, 0.32), (x, y, zf + 0.16))
        if i < 2:
            crate(x, y, zf + 0.31, 0.62, 0.45, 0.32, 0.2 - 0.1 * i, PLANKG)
    for x, y in ((-2.7, 0.0), (2.7, -3.0)):
        lantern_oil(x, y, zc + 0.12, 0.35)
    anchor("npc", (-3.4, 1.7, zf), 0)
    anchor("npc", (3.2, -0.5, zf), 0)
    thrift({IRON: RUST, "MAT_KcTarpGreen": "MAT_KcIronGreen", P_WINE: ROOF, PLANK: PLANKG, SALT: WEED, W_CREAM: P_WHITE, STONE: GODELLA, W_RED: W_GREEN, DRIFT: PLANKG, "MAT_PoleWood": SLEEPER, "MAT_RuinPlaster": WHITE})


def port_front(face, o, rich):
    """Testera: dos pilars de rajola, arc rebaixat i frontó ondulat de ceràmica."""
    t, zs, top = 0.55, 3.55, 5.35
    w = 8.6
    out = o - 0.02
    add(wall(face, -6.0, 6.0, DECK - 0.05, top, o - t, out, WHITE, [rect_hole(0, DECK - 0.06, w, 4.62)], None, 0.0))
    curve = arch_panel(face, 0, DECK - 0.06, w, 4.62, zs, "escarser", o - t, out, WHITE, None, 18)
    arch_band(face, curve, out, 0.30, 0.07, P_BLUE, 0.0)
    arch_band(face, curve, out + 0.03, 0.12, 0.07, P_OCHRE, 0.0)
    outline = [(-6.0, 5.3), (6.0, 5.3), (6.0, 6.15), (5.35, 6.2), (4.7, 6.45), (3.9, 7.05), (3.0, 7.55), (2.35, 7.7), (2.1, 8.2), (1.4, 8.75), (0.6, 9.0), (0, 9.05), (-0.6, 9.0), (-1.4, 8.75), (-2.1, 8.2), (-2.35, 7.7), (-3.0, 7.55), (-3.9, 7.05), (-4.7, 6.45), (-5.35, 6.2), (-6.0, 6.15)]
    if not rich:                                 # al nord l'onada s'ha escapçat
        outline = outline[:8] + [(1.7, 7.95), (1.1, 7.6), (0.4, 7.95), (-0.5, 7.5), (-1.3, 7.75)] + outline[15:]
    add(flat(face, outline, o - 0.42, out, WHITE, "Fronto"))
    crest = [q for q in outline[2:]]
    arch_band(face, crest, out - 0.03, 0.18, 0.10, P_GREEN) if rich else [arch_band(face, c, out - 0.03, 0.18, 0.10, P_GREEN) for c in (crest[:5], crest[-7:])]
    # Pilars amb sòcol i sanefes
    for s in (-1, 1):
        u = s * 5.15
        f(face, u, o - t / 2 + 0.05, 2.0, 1.62, t + 0.16, 2.85, T_GREEN if rich else P_WHITE, 0.0)
        f(face, u, o - t / 2 + 0.06, DECK + 0.20, 1.76, t + 0.24, 0.46, GODELLA, 0.02)
        f(face, u, o - t / 2 + 0.06, 3.50, 1.74, t + 0.22, 0.18, P_BLUE, 0.0)
        f(face, u, o - t / 2 + 0.05, 6.35, 0.75, t + 0.14, 1.9, T_BLUE if rich else P_WHITE, 0.0)
        c = place(face, u, o - t / 2 + 0.05, 7.30)
        turn([(0.42, 0), (0.42, 0.10), (0.16, 0.18), (0.30, 0.42), (0.30, 0.60), (0.08, 0.86), (0, 1.0)], P_GREEN, c, segs=12)
        c = place(face, s * 5.15, o - t / 2, 2.6)
        solid((1.65, t + 0.1, 4.0) if face in "sn" else (t, 1.65, 4.0), c)
        # Taulells blaus al carcanyol
        for i in range(3):
            star_plate(face, s * (3.35 + 0.45 * i), out - 0.01, 5.05 - 0.10 * i * 0, 0.15, 0.035, P_BLUE, 8)
    solid((12.0, t, 1.6), place(face, 0, o - t / 2, 5.6))
    tile_line(face, -4.6, 4.6, out, 5.52, P_BLUE, 0.15)
    if rich:
        f(face, 0, out + 0.02, 6.05, 6.2, 0.06, 0.78, P_OCHRE, 0.0)
        letters(face, 0, out + 0.058, 5.86, 0.42, "TINGLADO  4", P_BLUE)
        pts = [(1.02 * cos(tau * i / 28), 7.62 + 1.02 * sin(tau * i / 28)) for i in range(28)]
        add(flat(face, pts, out - 0.02, out + 0.05, P_BLUE, "Medallo"))
        add(flat(face, [(a * 0.86, 7.62 + (b - 7.62) * 0.86) for a, b in pts], out - 0.02, out + 0.075, P_WHITE, "Medallo"))
        e = out + 0.075                          # una barca de vela llatina en rajola
        add(flat(face, [(-0.55, 7.36), (-0.38, 7.12), (0.38, 7.12), (0.62, 7.42)], e - 0.02, e + 0.03, P_WINE, "Buc"))
        add(flat(face, [(-0.45, 7.50), (0.42, 7.50), (0.22, 8.32)], e - 0.02, e + 0.03, P_OCHRE, "Vela"))
        f(face, 0.10, e + 0.01, 7.75, 0.04, 0.04, 0.95, P_GREEN, 0.0)
        for i in range(5):
            f(face, -0.5 + 0.25 * i, e + 0.005, 7.02 + 0.035 * (i % 2), 0.22, 0.03, 0.06, P_BLUE, 0.0)
        for s in (-1, 1):
            orange_branch(face, s * 2.0, out, 7.05, 1.0, 3, 1 if s > 0 else 4, leaf_=P_GREEN)
            orange_branch(face, s * 3.75, out, 6.38, 0.7, 2, 2, leaf_=P_GREEN, flower=False)
        bald(face, [(-4.6, 5.65, 4, 3), (2.7, 5.7, 5, 2), (-5.8, 1.5, 4, 6)], out, seed=5)


@asset("VLC_ContenidorsInundats", "Contenidors apilats i inundats", "ruina", "valencia", budget=11000)
def contenidors():
    """Pila d'uns 13 × 8 m i 7,5 m d'alt; el del mig és un magatzem obert amb el terra a 0,60 m."""
    data = [((-3.3, 1.4, 0.0), (0, 0, 0.05), "MAT_ContainerBlue", "tancades"), ((3.2, 1.7, 0.02), (0.02, 0, -0.04), "MAT_ContainerGreen", "tancades"),
            ((-2.6, -1.75, 0.0), (0, 0, -0.10), "MAT_ContainerOrange", "tancades"), ((-0.2, 1.3, 2.68), (0, 0, 0.12), "MAT_ContainerGreen", "tancades"),
            ((-3.0, -0.2, 5.36), (0, 0, 0.0), "", "")]
    for loc, rot, mat, d in data[:4]:
        cbox(loc, rot, mat, d)
        solid((6.06, 2.44, 2.62), (loc[0], loc[1], loc[2] + 1.31), rot[2] * 57.3)
    # El que ha relliscat: recolzat d'un cap sobre els altres
    cbox((4.0, -2.35, DECK - 0.15), (0, 0, 0.0), "MAT_ContainerWhite", "obertes")
    for y in (-3.5, -1.2):
        solid((6.06, 0.12, 2.6), (4.0, y, DECK + 1.15))
    solid((0.12, 2.4, 2.6), (1.03, -2.35, DECK + 1.15))
    solid((6.0, 2.3, 0.6), (4.0, -2.35, 0.30))
    solid((6.0, 2.3, 0.12), (4.0, -2.35, DECK + 2.4))
    boxes([(4.0 + q * 2.6, -2.35, 0.235, 0.35, 2.4, 0.45) for q in (-1, 0, 1)], SLEEPER)
    # Un cinquè dret, clavat de cap a la pila
    k = len(P)
    with group((-3.55, -0.55, 2.62), (0, radians(-9), radians(17))):
        cbox((0.4, 0.2, 0.52), (0, 0, 0), "MAT_ContainerOrange", "tancades")
    for q in P[k:]:
        if q.data.attributes.get(L.FACING):
            face_now(q)
    solid((6.0, 2.4, 2.9), (-3.2, -0.25, 4.6), 17)
    boxes([(-5.2, -1.0, 2.95, 0.9, 0.9, 0.22, 0.3), (-5.2, -1.0, 3.12, 0.7, 0.7, 0.16, 0.1)], SLEEPER)
    # Terrassa sobre el blau: sostre de lona, bidó i escala
    zt = 2.68 + 2.555
    for x, y in ((0.4, 0.4), (2.4, 0.65), (0.2, 2.2), (2.2, 2.45)):
        pile(x, y, zt + 2.1, 0.045, int(x * 7), 0, z0=zt - 0.06, segs=6)
    sheet(lambda a, b: (-0.05 + 2.6 * a, 0.2 + 0.3 * a + 2.1 * b, zt + 2.12 - 0.20 * sin(pi * a) * sin(pi * b) + 0.03 * sin(b * 9)), 8, 6, 0.008, "MAT_KcTarpOrange")
    solid((2.6, 2.3, 0.2), (1.25, 1.4, zt + 2.05))
    A.drum(1.0, 1.9, zt, BLUE, 0.88, 0.29, False)
    lantern_oil(0.4, 0.4, zt + 2.12, 0.20)
    ladder("s", 0.9, -0.03, 0.0, 2.62 + 2.7 + 0.9, 0.45, RUST, False)
    anchor("climb", (0.9, -0.35, DECK))
    ladder("e", -2.35, 7.02, 0.0, 0.62, 0.45, RUST, False)
    # Terra del magatzem i mercaderia
    deck(1.1, 7.0, -3.45, -1.25, DECK, 3, "x", 0.24, collide=False)
    for i, (x, y, z) in enumerate(((1.6, -1.65, 0), (1.6, -1.65, 0.34), (2.4, -1.6, 0), (1.55, -2.9, 0), (2.35, -3.0, 0))):
        crate(x, y, DECK + z * 0.95, 0.62, 0.45, 0.32, 0.12 * (i - 2), PLANK)
        solid((0.6, 0.45, 0.34), (x, y, DECK + z + 0.17))
    lantern_oil(4.2, -2.35, DECK + 2.36, 0.22)
    # Marca de l'aigua sobre cada contenidor de baix
    for loc, rot, mat, d in data[:3]:
        with group((loc[0], loc[1], 0), (0, 0, rot[2])):
            tide_box(-3.03, 3.03, -1.22, 1.22, int(loc[0] * 10), 0.95, 0.4)
    tide_box(1.0, 6.98, -3.57, -1.13, 4, 0.50, 0.4)
    crossed_net(lambda a, b: (-5.0 + 2.8 * a, -2.74 - 0.28 * a - 0.02 * abs(sin(a * 9)), 2.62 - 1.3 * b * (0.7 + 0.3 * sin(a * 6))), 16, 8)
    letters("s", -3.6, 2.92, 1.75, 0.34, "LLEVANT", "MAT_ContainerWhite")
    anchor("npc", (4.6, -2.3, DECK), 90)
    anchor("sign", (6.95, -2.35, 2.9), 90, 1.8, 0.4)
    thrift({STEEL: RUST, IRON: RUST, BLUE: "MAT_ContainerBlue", ZINC: RUST})


@asset("VLC_FarCurt", "Far curt", "edifici", "valencia", budget=13000)
def far():
    """Far rabassut sobre un escull de blocs de 8 × 8 m; 10,5 m fins al penell. Porta a 1,40 m amb graons des de 0,60."""
    rng = Random(3)
    zf = 1.40
    for i in range(26):                          # escullera de blocs de formigó i roca
        a = tau * i / 26 + rng.uniform(-0.1, 0.1)
        if -2.05 < a - tau < -1.15 or 4.25 < a < 5.12:
            continue
        r = rng.uniform(3.0, 3.7)
        s = rng.uniform(0.9, 1.5)
        add(chunk(rng, (s, s * 0.85, s * 0.75), (STONE_DARK, "MAT_CoastStone")[i % 2], (r * cos(a), r * sin(a), 0.30 + rng.uniform(0, 0.25)), rough=0.07))
    for i in range(9):
        a = tau * i / 9 + 0.5
        if 4.2 < a < 5.2:
            continue
        with group((2.75 * cos(a), 2.75 * sin(a), 0.62), (rng.uniform(-0.4, 0.4), rng.uniform(-0.4, 0.4), rng.random() * 3)):
            box((1.0, 1.0, 1.0), (0, 0, 0), CONCRETE, 0.05, segs=1)
    turn([(0, 0), (2.75, 0), (2.70, zf - 0.12), (2.80, zf - 0.10), (2.80, zf), (0, zf)], COURSE, segs=24, angle=30)
    solid((5.2, 3.6, zf), (0, 0, zf / 2))
    solid((3.6, 5.2, zf), (0, 0, zf / 2))
    for sx in (-1, 1):
        solid((2.4, 6.4, 0.9), (sx * 2.7, 0.3, 0.45))
    solid((4.0, 1.6, 0.9), (0, 3.0, 0.45))
    # Graons i replà
    for i in range(5):
        z = zf - 0.16 * i
        box((1.7, 0.34, z), (0, -2.72 - 0.30 * i, z / 2), GODELLA, 0.015, segs=1)
        solid((1.7, 0.30, z), (0, -2.72 - 0.30 * i, z / 2))
    # Torre: fust atalussat amb faixes de rajola
    R = lambda z: 2.02 - 0.50 * (z - zf) / 5.0
    prof = [(0, zf), (R(zf) + 0.12, zf), (R(zf) + 0.12, zf + 0.35), (R(zf + 0.4), zf + 0.42)] + [(R(zf + 0.42 + 0.46 * i), zf + 0.42 + 0.46 * i) for i in range(1, 11)] + [(0, zf + 5.02)]
    turn(prof, WHITE, segs=28, angle=30)
    for z, m, h_ in ((zf + 0.62, T_BLUE, 0.60), (zf + 2.75, P_BLUE, 0.62), (zf + 4.35, P_BLUE, 0.45)):
        turn([(R(z) - 0.02, z), (R(z) + 0.03, z), (R(z + h_) + 0.03, z + h_), (R(z + h_) - 0.02, z + h_)], m, segs=28, angle=30)
    solid((3.4, 2.4, 5.0), (0, 0, zf + 2.5))
    solid((2.4, 3.4, 5.0), (0, 0, zf + 2.5))
    # Porta en un cos que surt, finestrons i placa
    yb = -2.32
    add(wall("s", -0.85, 0.85, zf, zf + 2.75, -yb - 0.6, -yb, GODELLA, [rect_hole(0, zf - 0.01, 1.05, 2.45)], None, 0.02))
    c = arch_panel("s", 0, zf - 0.01, 1.05, 2.45, zf + 1.92, "mig", -yb - 0.6, -yb, GODELLA, None, 14)
    arch_band("s", c, -yb, 0.14, 0.05, P_BLUE)
    f("s", 0, -yb - 0.36, zf + 1.22, 1.04, 0.05, 2.44, DARK, 0.0)
    leaf("s", 0, -yb - 0.28, zf, 1.0, 2.10, W_BLUE, "taulons")
    pediment("s", 0, -yb - 0.25, zf + 2.75, 1.9, 0.42, GODELLA)
    anchor("door", (0, yb, zf), 0, 1.0, 2.1)
    solid((1.7, 0.5, 2.8), (0, -2.05, zf + 1.4))
    for a, z in ((-pi / 2, zf + 3.80), (0.1, zf + 2.0), (pi * 0.95, zf + 2.0), (pi / 2, zf + 3.80), (pi / 2, zf + 1.6)):
        with group((R(z) * cos(a), R(z) * sin(a), z), (0, 0, a + pi / 2)):
            f("s", 0, 0.0, 0, 0.78, 0.16, 1.02, GODELLA, 0.015)
            f("s", 0, 0.075, 0, 0.52, 0.04, 0.76, GLASS, 0.0)
            fboxes("s", [(0, 0.10, 0, 0.04, 0.03, 0.76), (0, 0.10, 0, 0.52, 0.03, 0.04)], W_BLUE)
            f("s", 0, 0.07, -0.55, 0.9, 0.22, 0.08, GODELLA, 0.01)
    # Balconada, barana i llanterna
    zg = zf + 5.0
    turn([(1.40, zg - 0.40), (1.62, zg - 0.36), (1.70, zg - 0.20), (2.10, zg - 0.12), (2.15, zg), (0, zg)], GODELLA, segs=28, angle=30)
    solid((4.0, 3.0, 0.3), (0, 0, zg - 0.12))
    solid((3.0, 4.0, 0.3), (0, 0, zg - 0.12))
    pts = [(2.05 * cos(tau * i / 14), 2.05 * sin(tau * i / 14)) for i in range(15)]
    boxes([(x, y, zg + 0.49, 0.035, 0.035, 0.98) for x, y in pts[:-1]], RUST)
    for h_ in (0.35, 0.67, 1.0):
        for p, q in zip(pts, pts[1:]):
            add(bar3((*p, zg + h_), (*q, zg + h_), 0.035, 0.035, RUST, 0.0))
    for p, q in zip(pts, pts[1:]):
        solid(((Vector(q) - Vector(p)).length, 0.08, 1.0), ((p[0] + q[0]) / 2, (p[1] + q[1]) / 2, zg + 0.5), math_deg(atan2(q[1] - p[1], q[0] - p[0])))
    turn([(0, 0), (1.12, 0), (1.12, 0.62), (1.20, 0.66), (1.20, 0.74), (0, 0.74)], W_BLUE, (0, 0, zg), segs=8, angle=20)
    oc = [(1.08 * cos(tau * i / 8), 1.08 * sin(tau * i / 8)) for i in range(9)]
    for i, (p, q) in enumerate(zip(oc, oc[1:])):
        add(bar3((*p, zg + 0.72), (*p, zg + 2.15), 0.07, 0.07, W_BLUE, 0.0))
        add(bar3((*p, zg + 1.45), (*q, zg + 1.45), 0.035, 0.035, W_BLUE, 0.0))
        if i not in (2, 6):
            grid_mesh([[(*(Vector(p) * 0.985), z), (*(Vector(q) * 0.985), z)] for z in (zg + 0.74, zg + 2.13)], "MAT_KcGlassDome", lambda c: (c.x, c.y, 0))
        else:                                    # taulons on falta el vidre
            m = (Vector(p) + Vector(q)) / 2
            boxes([(m.x, m.y, zg + 0.95 + 0.24 * k, 0.05, 0.80, 0.17, atan2(m.y, m.x), 0) for k in range(5)], PLANKG)
    turn([(0.45, 0.74), (0.55, 0.95), (0.62, 1.40), (0.55, 1.85), (0.45, 2.05), (0, 2.05)], GLASS, (0, 0, zg), segs=12)
    for z in (1.0, 1.2, 1.4, 1.6, 1.8):
        ring(0.60, 0.022, (0, 0, zg + z), "MAT_BrassAged", a=16, b=4)
    turn([(0, 0.74), (0.24, 0.74), (0.26, 1.30), (0.14, 1.62), (0, 1.66)], "MAT_LampWarm", (0, 0, zg + 0.02), segs=10)
    anchor("light", (0, 0, zg + 1.4))
    turn([(1.02, 2.10), (1.34, 2.12), (1.34, 2.20), (1.10, 2.34), (0.72, 2.74), (0.24, 2.98), (0.20, 3.10), (0.27, 3.20), (0.20, 3.34), (0, 3.38)], "MAT_KcCopperGreen", (0, 0, zg), segs=16, angle=30)
    solid((2.4, 2.4, 3.2), (0, 0, zg + 1.6))
    cyl(0.018, 1.0, (0, 0, zg + 3.8), IRON, segs=6)
    with group((0, 0, zg + 4.0), (0, 0, 0.5)):
        fish_vane(0.6)
    # Marca de l'aigua, graella d'assecar peix i corda
    waterline([(2.74 * cos(tau * i / 20), 2.74 * sin(tau * i / 20)) for i in range(20)], 5, 0.95, 0.8, True, False)
    strands([(3.4 * cos(a), 3.4 * sin(a), 0.62) for a in (0.2, 0.9, 1.7, 2.6, 3.3, 5.6)], 3, 6, 0.4)
    for x in (1.15, 2.35):
        pipe([(x, -1.95 + 0.5 * (x > 2), zf), (x, -1.95 + 0.5 * (x > 2), zf + 1.75)], 0.03, SLEEPER, 0, 6)
    line((1.15, -1.95, zf + 1.68), (2.35, -1.45, zf + 1.68), 0.03, 0.01, ROPE, 4)
    for i in range(4):
        with group((1.35 + 0.25 * i, -1.867 + 0.104 * i, zf + 1.27), (0, pi / 2, 0.4)):
            fish(0, 0, -0.03, 0.40, 0)
        pipe([(1.35 + 0.25 * i, -1.867 + 0.104 * i, zf + 1.30), (1.35 + 0.25 * i, -1.867 + 0.104 * i, zf + 1.67)], 0.008, ROPE, 0, 4)
    lantern_oil(0.62, yb - 0.10, zf + 2.55, 0.10)
    solid((1.4, 0.2, 1.0), (1.75, -1.70, zf + 0.5))
    thrift({"MAT_CoastStone": STONE_DARK, "MAT_BrassAged": RUST, IRON: RUST})


def fish_vane(s, mat="MAT_KcCopperGreen"):
    """Penell en forma de peix (de cares a -Y), centrat a l'origen."""
    top = [(-0.95, 0.02), (-0.80, 0.14), (-0.50, 0.26), (-0.10, 0.30), (0.25, 0.21), (0.55, 0.08)]
    low = [(-0.95, -0.02), (-0.80, -0.12), (-0.50, -0.22), (-0.10, -0.25), (0.25, -0.17), (0.55, -0.05)]
    grid = [[(a[0] * s, y, a[1] * s) for y in (-0.03 * s, 0.03 * s)] + [(b[0] * s, y, b[1] * s) for y in (0.03 * s, -0.03 * s)] for a, b in zip(top, low)]
    add(loft(grid, "Peix", mat))
    for sg in (-1, 1):
        add(flat("s", [(0.48 * s, sg * 0.02 * s), (0.98 * s, sg * 0.34 * s), (0.82 * s, sg * 0.04 * s)][::sg], -0.02 * s, 0.02 * s, mat, "Cua"))
    add(flat("s", [(-0.35 * s, 0.24 * s), (0.02 * s, 0.48 * s), (0.16 * s, 0.22 * s)][::-1], -0.02 * s, 0.02 * s, mat, "Aleta"))
    ball(0.045 * s, (-0.72 * s, 0, 0.05 * s), "MAT_BrassAged", segs=6)
