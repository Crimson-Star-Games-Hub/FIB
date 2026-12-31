"""La Estación: indústria, andanes i pas elevat.

Mòduls d'andana i marquesina: 6 m al llarg de X. L'eix de la via va a 1,75 m de la vora
de l'andana i el cap del carril, a 0,42 m del terra.
"""
from city_parts import *  # noqa: F401,F403
from kit_estacion import (BRICK, CAST, CONCRETE, OXIDE, PLATFORM, SHEET, SOOTY, _flight, _insulator, _iron_column, _lattice, _rail_solid, _sheet_roof)

RIVET = "MAT_KcMetalRed"


def _round(profile, mat, loc, segs=28, angle=28, rot=(0, 0, 0)):
    return turn(profile, mat, loc, rot, segs, angle)


def _bands(x, y, zs, r, mat=CAST, h=0.08, out=0.025, segs=28):
    for z in zs:
        _round([(r - 0.03, -h / 2), (r + out, -h / 2), (r + out, h / 2), (r - 0.03, h / 2)], mat, (x, y, z), segs)


@asset("KC_TorreAgua", "Torre d'aigua per a locomotores", "infra", "estacion", budget=9000)
def torre_agua():
    r = 1.75
    _round([(0, 0), (r + 0.22, 0), (r + 0.22, 0.62), (r + 0.12, 0.74), (r, 0.76), (r - 0.10, 5.0), (r + 0.06, 5.08), (r + 0.06, 5.24), (r + 0.20, 5.32), (r + 0.20, 5.50), (0, 5.50)],
           SOOTY, (0, 0, 0), 24, 24)
    for i in range(8):
        a = tau * (i + 0.5) / 8
        with group((0, 0, 0), (0, 0, a)):
            box((0.36, 0.34, 4.3), (r + 0.02, 0, 2.85), BRICK, 0.02)
            box((0.40, 0.44, 0.14), (r + 0.03, 0, 5.02), STONE, 0.015)
    # Porta i ull de bou.
    f("s", 0, r - 0.08, 1.18, 1.30, 0.70, 2.36, BRICK, 0.02)
    f("s", 0, r - 0.06, 2.42, 1.50, 0.86, 0.18, STONE, 0.02)
    f("s", 0, r + 0.42, 0.05, 1.2, 0.36, 0.10, STONE, 0.015)
    f("s", 0, r + 0.26, 1.10, 0.90, 0.04, 2.12, DARK, 0.0)
    leaf("s", 0, r + 0.27, 0.05, 0.88, 2.08, JOINERY, "taulons")
    anchor("door", (0, -r - 0.32, 0), 0, 0.9, 2.1)
    # Dipòsit reblat.
    t, z0, z1 = 2.35, 5.72, 8.35
    for i in range(6):
        y = -1.9 + i * 0.76
        ln = 2 * (t * t - y * y) ** 0.5 - 0.1
        box((ln, 0.12, 0.22), (0, y, 5.60), CAST, 0.0)
    _round([(0, 0), (t, 0), (t, z1 - z0), (t + 0.07, z1 - z0), (t + 0.07, z1 - z0 + 0.09), (t - 0.03, z1 - z0 + 0.09), (0, z1 - z0 + 0.09)], PAINT, (0, 0, z0), 32)
    _bands(0, 0, (z0 + 0.06, z0 + 0.9, z0 + 1.76), t, PAINT, 0.12, 0.03, 32)
    for i in range(12):
        a = tau * i / 12
        with group((0, 0, 0), (0, 0, a)):
            box((0.03, 0.12, z1 - z0 - 0.1), (t + 0.012, 0, (z0 + z1) / 2), PAINT, 0.0)
    _round([(t + 0.24, 0), (t + 0.24, 0.05), (0.5, 0.98), (0.42, 1.0), (0.42, 1.28), (0.56, 1.30), (0.10, 1.62), (0.05, 1.95), (0, 1.97), (0, 0.9), (t - 0.1, 0.0)], OXIDE, (0, 0, z1 + 0.07), 16, 20)
    # Nivell: regleta, corredor i flotador.
    f("s", 0.9, 2.23, 7.05, 0.26, 0.15, 2.3, "MAT_KcSignWhite", 0.008)
    for i in range(9):
        f("s", 0.86 if i % 2 else 0.88, 2.31, 6.05 + i * 0.25, 0.09 if i % 2 else 0.15, 0.02, 0.03, "MAT_KcMetalBlack", 0.0)
    f("s", 0.9, 2.32, 6.62, 0.30, 0.05, 0.08, RIVET, 0.008)
    # Braç de càrrega amb mànega cap a la via.
    pipe([(-0.7, 0, 5.62), (-0.7, -2.15, 5.62), (-0.7, -2.15, 4.55), (-0.7, -4.0, 4.55), (-0.7, -4.15, 4.35)], 0.11, CAST, 0.25, 10)
    turn([(0, 0), (0.17, 0), (0.17, 0.10), (0, 0.10)], CAST, (-0.7, -2.2, 4.55), (pi / 2, 0, 0), 14)
    add(tube([(-0.7, -4.13, 4.40), (-0.7, -4.17, 3.8), (-0.62, -4.13, 3.1), (-0.5, -4.1, 2.75)], 0.12, "MAT_KcTarpGrey", 3, 10))
    ring(0.125, 0.02, (-0.7, -4.15, 4.28), CAST, (0, 0, 0), 14, 5)
    add(bar3((-0.7, -1.9, 5.3), (-0.7, -3.85, 4.66), 0.04, 0.04, CAST, 0.0))
    pipe([(-0.42, -2.1, 5.35), (-0.42, -2.1, 3.0)], 0.012, CAST)
    ring(0.07, 0.012, (-0.42, -2.1, 2.92), CAST, (pi / 2, 0, 0), 12, 5)
    add(bar3((-0.72, -2.1, 5.36), (-0.36, -2.1, 5.36), 0.04, 0.04, CAST, 0.0))
    ladder("e", 0.0, r + 0.20, 0.4, 5.4, 0.42, CAST)
    ladder("e", 0.0, t + 0.0, 5.5, z1 + 0.35, 0.42, CAST)
    f("e", 0, 2.15, 5.44, 0.7, 0.9, 0.04, CAST, 0.0)
    solid((2.9, 2.9, 5.5), (0, 0, 2.75))
    solid((2.0, 3.7, 5.5), (0, 0, 2.75))
    solid((3.7, 2.0, 5.5), (0, 0, 2.75))
    solid((4.0, 4.0, 2.8), (0, 0, 7.0))


@asset("KC_ChimeneaLadrillo", "Xemeneia industrial de maó de 23 m", "infra", "estacion", budget=9000)
def chimenea():
    b = 3.4
    box((b + 0.5, b + 0.5, 0.5), (0, 0, 0.24), STONE_DARK, 0.04)
    box((b, b, 3.3), (0, 0, 2.05), BRICK, 0.03)
    for z, w, h, m in ((3.62, b + 0.18, 0.16, BRICK), (3.80, b + 0.36, 0.20, STONE), (3.98, b - 0.1, 0.2, BRICK)):
        box((w, w, h), (0, 0, z), m, 0.025)
    for face in "snew":
        for s in (-1, 1):
            f(face, s * (b / 2 - 0.26), b / 2 + 0.02, 2.0, 0.5, 0.12, 3.1, SOOTY, 0.02)
        if face != "s":
            f(face, 0, b / 2 + 0.005, 2.0, 1.5, 0.06, 2.2, SOOTY, 0.02)
    # Porta de fogaina amb arc.
    arch(P, "s", 0, 1.55, 1.3, 0.55, b / 2 - 0.02, b / 2 + 0.10, STONE)
    f("s", 0, b / 2 + 0.01, 1.05, 1.28, 0.05, 1.05, CAST, 0.01)
    add(flat("s", [(-0.64, 1.55)] + [(0.64 * cos(pi - pi * i / 10), 1.55 + 0.52 * sin(pi * i / 10)) for i in range(11)] + [(0.64, 1.55)][:0], b / 2 - 0.01, b / 2 + 0.03, CAST, "Timpa"))
    for z in (0.8, 1.3):
        f("s", -0.45, b / 2 + 0.045, z, 0.42, 0.03, 0.06, RUST, 0.0)
    f("s", 0.45, b / 2 + 0.05, 1.1, 0.05, 0.06, 0.2, RUST, 0.0)
    # Fust troncocònic, foscor de sutge a dalt i boca desdentada.
    r0, r1, z0, z1 = 1.42, 0.92, 4.0, 22.0

    def rad(z):
        return r0 + (r1 - r0) * (z - z0) / (z1 - z0)
    _round([(0, z0), (r0 + 0.14, z0), (r0 + 0.14, z0 + 0.35), (r0, z0 + 0.45), (rad(16.5), 16.5), (rad(16.5) - 0.4, 16.5), (0, 16.5)], SOOTY, (0, 0, 0), 28, 24)
    n = 28
    rng = Random(12)
    lip = [22.9 + rng.choice((0, 0, 0, -0.12, -0.3)) - (0.9 if 5 <= i <= 9 else 0.0) - (0.45 if i in (4, 10) else 0.0) for i in range(n)]
    levels = [(rad(16.5) - 0.002, 16.45), (rad(21.0), 21.0), (rad(21.0) + 0.08, 21.1), (rad(21.0) + 0.08, 21.35), (rad(21.0) + 0.20, 21.5), (rad(21.0) + 0.20, 21.9)]
    bm = bmesh.new()
    rows = [[bm.verts.new((r * cos(tau * i / n), r * sin(tau * i / n), z)) for i in range(n)] for r, z in levels]
    ro = rad(21.0) + 0.12
    rows.append([bm.verts.new((ro * cos(tau * i / n), ro * sin(tau * i / n), 22.0)) for i in range(n)])
    rows.append([bm.verts.new((ro * cos(tau * i / n), ro * sin(tau * i / n), max(22.02, lip[i]))) for i in range(n)])
    rows.append([bm.verts.new(((ro - 0.34) * cos(tau * i / n), (ro - 0.34) * sin(tau * i / n), max(22.0, lip[i] - 0.05))) for i in range(n)])
    rows.append([bm.verts.new(((ro - 0.34) * cos(tau * i / n), (ro - 0.34) * sin(tau * i / n), 19.5)) for i in range(n)])
    for a, c in zip(rows, rows[1:]):
        for i in range(n):
            bm.faces.new((a[i], a[(i + 1) % n], c[(i + 1) % n], c[i]))
    bm.faces.new(rows[-1])
    obj = new_object(bm, "Corona", SOOTY)
    L._shade(obj, 28.0)
    add(obj)
    _bands(0, 0, (6.5,), rad(6.5), CAST, 0.10, 0.02)
    for z in (9.0, 11.5, 14.0, 16.5, 19.0):
        _bands(0, 0, (z,), rad(z), CAST, 0.10, 0.022)
        f("s", 0.25, rad(z) + 0.03, z, 0.16, 0.10, 0.16, CAST, 0.0)
    # Graons de ferro clavats, seguint la conicitat.
    for i in range(52):
        z = 4.7 + i * 0.32
        if i in (17, 18, 33):
            continue
        o = rad(z)
        for s in (-1, 1):
            f("n", s * 0.19, o + 0.05, z, 0.022, 0.24, 0.022, CAST, 0.0)
        f("n", 0, o + 0.16, z, 0.40, 0.022, 0.022, CAST, 0.0)
    pipe([(rad(22) + 0.22, 0, 23.6), (rad(22) + 0.2, 0, 21.2), (r0 + 0.03, 0, 4.4), (b / 2 + 0.03, 0, 3.4), (b / 2 + 0.06, 0, 0.1)], 0.014, "MAT_CopperPatina", 0.05, 5)
    solid((b + 0.4, b + 0.4, 4.0), (0, 0, 2.0))
    solid((2.1, 2.1, 18.8), (0, 0, 13.4))


@asset("KC_SilosCinta", "Parella de sitges amb cinta transportadora", "infra", "estacion", budget=14000)
def silos():
    r, z0, z1 = 2.1, 3.0, 10.6
    for k, x in enumerate((-0.4, 4.6)):
        n = 28
        prof = [(0, z0 - 1.55), (0.22, z0 - 1.55), (0.22, z0 - 1.35), (r - 0.04, z0 - 0.05)]
        zz = z0
        while zz < z1 - 0.01:
            prof += [(r, zz + 0.02), (r + 0.055, zz + 0.27)]
            zz += 0.5
        prof += [(r + 0.10, z1 + 0.02), (r + 0.10, z1 + 0.08), (0.55, z1 + 1.0), (0.55, z1 + 1.2), (0.62, z1 + 1.22), (0.62, z1 + 1.28), (0, z1 + 1.34)]
        _round(prof, "MAT_KcMetalGrey" if k == 0 else PAINT, (x, 0, 0), n, 22)
        for i in range(8):
            a = tau * (i + 0.5) / 8
            with group((x, 0, 0), (0, 0, a)):
                box((0.12, 0.18, z0 + 0.7), (r + 0.09, 0, (z0 + 0.7) / 2), CAST, 0.0)
                box((0.36, 0.40, 0.18), (r + 0.09, 0, 0.07), CONCRETE, 0.02)
        for i in range(8):
            a, c = tau * (i + 0.5) / 8, tau * (i + 1.5) / 8
            if i in (5,):
                continue
            q = r + 0.09
            add(bar3((x + q * cos(a), q * sin(a), 0.5 if i % 2 else 2.4), (x + q * cos(c), q * sin(c), 2.4 if i % 2 else 0.5), 0.06, 0.03, CAST, 0.0))
        _bands(x, 0, (z0 - 0.02,), r + 0.03, CAST, 0.22, 0.05, 28)
        cyl(0.16, 0.5, (x, 0, z0 - 1.75), CAST, segs=12)
        solid((4.0, 4.0, z1 - z0 + 1.2), (x, 0, (z0 + z1) / 2 + 0.3))
        for sx in (-1, 1):
            for sy in (-1, 1):
                solid((0.6, 0.6, z0), (x + sx * 1.55, sy * 1.55, z0 / 2))
    # Passarel·la de dalt entre les dues sitges i escala amb gàbia.
    zt = z1 + 1.36
    for y in (-0.36, 0.36):
        add(bar3((-1.6, y, zt - 0.06), (5.4, y, zt - 0.06), 0.14, 0.06, CAST, 0.0))
        railing(P, (-1.6, y * 1.2), (5.4, y * 1.2), zt, "MAT_KcMetalYellow", 1.0, 0.9)
    box((7.0, 0.84, 0.04), (1.9, 0, zt + 0.02), CAST, 0.0)
    ladder("s", 4.6, r - 0.05, 0.5, z1 + 0.5, 0.42, CAST, True)
    for z in (4.0, 6.5, 9.0):
        f("s", 4.6, r + 0.05, z, 0.46, 0.18, 0.04, CAST, 0.0)
    # Cinta inclinada des de la tremuja.
    a, c = Vector((-10.2, 0, 1.0)), Vector((-0.4, 0, zt + 1.0))
    d = (c - a).normalized()
    up = Vector((-d.z, 0, d.x))
    for y in (-0.42, 0.42):
        for h in (0.0, 0.62):
            add(bar3(a + up * h + Vector((0, y, 0)), c + up * h + Vector((0, y, 0)), 0.09, 0.07, PAINT, 0.0))
        m = 14
        for i in range(m + 1):
            p = a.lerp(c, i / m) + Vector((0, y, 0))
            add(bar3(p, p + up * 0.62, 0.05, 0.05, PAINT, 0.0))
            if i < m:
                q = a.lerp(c, (i + 1) / m) + Vector((0, y, 0))
                add(bar3(p + up * (0.62 * (i % 2)), q + up * (0.62 * (1 - i % 2)), 0.045, 0.03, PAINT, 0.0))
    add(bar3(a + up * 0.66 - d * 0.1, c + up * 0.66 + d * 0.1, 0.03, 0.66, "MAT_Rubber", 0.0))
    add(bar3(a + up * 0.10 - d * 0.1, c + up * 0.10 + d * 0.1, 0.03, 0.66, "MAT_Rubber", 0.0))
    for q in (a - d * 0.05 + up * 0.38, c + d * 0.05 + up * 0.38):
        cyl(0.27, 0.78, q, CAST, (pi / 2, 0, 0), 16)
    for s0, s1 in ((0.36, 0.60), (0.60, 0.985)):
        p, q = a.lerp(c, s0) + up * 0.98, a.lerp(c, s1) + up * 0.98
        rings = []
        for v in (p, q):
            arcs = [(0.52 * cos(t), 0.30 * sin(t)) for t in [pi * i / 8 for i in range(9)]]
            rings.append([v + Vector((0, y, 0)) + up * h for y, h in arcs] + [v + Vector((0, y * 0.95, 0)) + up * (h * 0.92) for y, h in reversed(arcs)])
        o = loft(rings, "Coberta", OXIDE if s0 < 0.5 else SHEET)
        L._shade(o, 40.0)
        add(o)
        for t in (0.05, 0.5, 0.95):
            v = p.lerp(q, t)
            for y in (-0.47, 0.47):
                add(bar3(v + Vector((0, y, 0)) - up * 0.40, v + Vector((0, y, 0)) + up * 0.04, 0.04, 0.03, CAST, 0.0))
    for t, w in ((0.30, 0.55), (0.62, 0.75)):
        p = a.lerp(c, t)
        for y in (-1, 1):
            add(bar3((p.x, y * (0.42 + w), 0.1), (p.x, y * 0.42, p.z), 0.12, 0.12, CAST, 0.0))
            box((0.5, 0.5, 0.2), (p.x, y * (0.42 + w), 0.09), CONCRETE, 0.02)
            solid((0.35, 0.35, 2.6), (p.x, y * (0.42 + w * 0.8), 1.3))
        for h in (0.33, 0.66):
            y = 0.42 + w * (1 - h)
            box((0.08, 2 * y, 0.08), (p.x, 0, 0.1 + (p.z - 0.1) * h), CAST, 0.0)
    # Tremuja de càrrega.
    hop = [[(x0 * k - 10.2, y0 * k, z) for x0, y0 in ((-1, -1), (1, -1), (1, 1), (-1, 1))] for k, z in ((0.36, 1.45), (1.15, 2.5), (1.15, 2.85), (1.09, 2.85), (1.09, 2.52), (0.30, 1.47))]
    add(loft(hop, "Tremuja", PAINT))
    for sx in (-1, 1):
        for sy in (-1, 1):
            box((0.11, 0.11, 2.6), (-10.2 + sx * 1.12, sy * 1.12, 1.3), CAST, 0.0)
            box((0.32, 0.32, 0.14), (-10.2 + sx * 1.12, sy * 1.12, 0.05), CONCRETE, 0.02)
    for sy in (-1, 1):
        box((2.24, 0.06, 0.10), (-10.2, sy * 1.12, 0.9), CAST, 0.0)
        box((0.10, 1.0, 0.10), (-10.2, sy * 0.72, 0.9), CAST, 0.0)
    solid((2.4, 2.4, 2.85), (-10.2, 0, 1.43))
    # Caiguda de la cinta a la sitja de la dreta.
    add(bar3((0.05, 0, zt + 0.85), (4.0, 0, z1 + 1.05 + 0.35), 0.30, 0.40, CAST, 0.0))
    box((1.0, 0.9, 1.1), (0.0, 0, zt + 0.72), SHEET, 0.02)


@asset("KC_GruaPortico", "Grua pòrtic de l'estació de càrrega", "infra", "estacion", budget=11000)
def grua_portico():
    """La llum (8 m) és en X; la via i els camions hi passen per sota al llarg de Y."""
    half, zb = 4.5, 6.2
    for s in (-1, 1):
        for y in (-1.5, 1.5):
            add(bar3((s * half, y, 0.55), (s * half, y * 0.42, zb), 0.24, 0.20, PAINT, 0.012))
            turn([(0, -0.09), (0.30, -0.09), (0.30, -0.055), (0.24, -0.05), (0.24, 0.05), (0.30, 0.055), (0.30, 0.09), (0, 0.09)], CAST, (s * half, y, 0.34), (0, pi / 2, 0), 18, 30)
            for d in (-0.13, 0.13):
                box((0.03, 0.34, 0.44), (s * half + d, y, 0.45), PAINT, 0.0)
            solid((0.35, 0.7, 2.6), (s * half, y * 0.93, 1.3))
        box((0.24, 3.4, 0.24), (s * half, 0, 0.72), PAINT, 0.012)
        for z in (2.3, 4.1):
            yy = 1.5 + (0.63 - 1.5) * (z - 0.55) / (zb - 0.55)
            box((0.10, 2 * yy, 0.12), (s * half, 0, z), PAINT, 0.0)
        for a, b_ in ((0.9, 2.3), (2.3, 4.1)):
            ya, yb = [1.5 + (0.63 - 1.5) * (z - 0.55) / (zb - 0.55) for z in (a, b_)]
            add(bar3((s * half, -ya, a), (s * half, yb, b_), 0.07, 0.05, PAINT, 0.0))
        solid((0.3, 3.4, 0.9), (s * half, 0, 0.45))
        box((0.12, 5.2, 0.05), (s * half, 0, 0.03), "MAT_KcRailSteel", 0.0)
        box((0.40, 5.4, 0.02), (s * half, 0, 0.008), CONCRETE, 0.0)
        for y in (-0.63, 0.63):
            add(bar3((s * half, y, zb - 1.3), (s * (half - 1.25), y, zb + 0.02), 0.12, 0.10, PAINT, 0.0))
    for y in (-0.63, 0.63):
        _lattice((-5.6, y, zb + 0.06), (5.6, y, zb + 0.06), 0.85, PAINT, 14, 0.13, 0.055)
    for x in (-5.6, -2.8, 0, 2.8, 5.6):
        box((0.10, 1.26, 0.10), (x, 0, zb + 0.91), PAINT, 0.0)
    for x in (-5.6, 5.6):
        box((0.10, 1.26, 0.10), (x, 0, zb + 0.06), PAINT, 0.0)
        for y in (-0.63, 0.63):
            box((0.1, 0.16, 0.3), (x * 0.985, y, zb + 1.08), "MAT_KcMetalYellow", 0.01)
    # Carro, cabrestant, cable i ganxo.
    xc, zt = 1.3, zb + 1.02
    for y in (-0.63, 0.63):
        for d in (-0.45, 0.45):
            cyl(0.13, 0.08, (xc + d, y, zt + 0.07), CAST, (pi / 2, 0, 0), 14)
        box((1.3, 0.10, 0.16), (xc, y * 0.86, zt + 0.16), "MAT_KcMetalYellow", 0.01)
    box((1.2, 1.2, 0.05), (xc, 0, zt + 0.26), CAST, 0.0)
    cyl(0.22, 0.75, (xc, 0, zt + 0.50), CAST, (pi / 2, 0, 0), 18)
    for i in range(9):
        ring(0.225, 0.016, (xc, -0.28 + i * 0.07, zt + 0.50), RUST, (pi / 2, 0, 0), 16, 4)
    for y in (-0.42, 0.42):
        box((0.42, 0.06, 0.62), (xc, y, zt + 0.52), "MAT_KcMetalYellow", 0.01)
    box((0.42, 0.34, 0.36), (xc + 0.38, 0.62, zt + 0.46), PAINT, 0.03)
    for y in (-0.1, 0.1):
        cyl(0.014, zt + 0.45 - 3.0, (xc - 0.2, y, (zt + 0.45 + 3.0) / 2), RUST, segs=6)
    box((0.34, 0.34, 0.46), (xc - 0.2, 0, 2.85), "MAT_KcMetalYellow", 0.03)
    cyl(0.05, 0.3, (xc - 0.2, 0, 2.55), CAST, segs=10)
    c = Vector((xc - 0.2, 0, 2.22))
    add(tube([c + Vector((0, 0, 0.22)), c + Vector((0.02, 0, 0.12)), c + Vector((0.13, 0, 0.02)), c + Vector((0.10, 0, -0.12)), c + Vector((-0.04, 0, -0.16)), c + Vector((-0.14, 0, -0.06)), c + Vector((-0.14, 0, 0.03))], 0.036, CAST, 3, 8))
    ladder("w", 0.0, half + 0.13, 0.8, zb + 0.9, 0.40, CAST)
    for z in (0.80, 2.3, 4.1):
        f("w", 0, half + 0.15, z + 0.03, 0.44, 0.32, 0.05, CAST, 0.0)
    f("s", 0, 0.70, zb + 0.49, 1.5, 0.03, 0.44, "MAT_KcSignWhite", 0.006)
    for d in (-0.4, 0.4):
        f("s", d, 0.67, zb + 0.49, 0.05, 0.07, 0.80, CAST, 0.0)
    text("6 TM", (0, -0.717, zb + 0.36), 0.26, "MAT_KcMetalBlack", 0.01, res=1)
    solid((11.2, 1.4, 1.0), (0, 0, zb + 0.5))


@asset("KC_MarquesinaAnden", "Mòdul de marquesina d'andana de 6 m", "modul", "estacion", budget=8000)
def marquesina():
    """Mòdul de 6 m en X. z = 0 és el paviment de l'andana; una columna al centre de cada tram."""
    zc = 3.55
    _iron_column(0, 0, 0.0, zc, 0.10)
    box((0.42, 0.42, 0.06), (0, 0, 0.02), CAST, 0.01)
    for s in (-1, 1):
        add(bar3((0, 0, zc - 0.12), (0, s * 2.25, zc + 0.36), 0.16, 0.08, PAINT, 0.0))
        pipe([(0, s * 0.05, zc - 1.15), (0, s * 0.42, zc - 0.62), (0, s * 1.25, zc + 0.06)], 0.024, PAINT, 0.3, 7)
        ring(0.17, 0.015, (0, s * 0.40, zc - 0.28), PAINT, (0, pi / 2, 0), 16, 5)
        pipe([(s * 0.05, 0, zc - 0.9), (s * 0.30, 0, zc - 0.45), (s * 0.95, 0, zc - 0.10)], 0.022, PAINT, 0.25, 7)
        for y, z in ((0.75, zc + 0.125), (1.5, zc + 0.285), (2.2, zc + 0.43)):
            add(bar3((-3.0, s * y, z), (3.0, s * y, z), 0.09, 0.06, PAINT, 0.0))
        for a, b, mat in ((-3.0, 0.0, SHEET), (0.0, 3.0, OXIDE if s > 0 else SHEET)):
            _sheet_roof((a, s * 0.10, zc + 0.045), (b, s * 0.10, zc + 0.045), (b, s * 2.45, zc + 0.545), (a, s * 2.45, zc + 0.545), mat)
        f("n" if s > 0 else "s", 0, 2.47, zc + 0.455, 6.0, 0.06, 0.17, JOINERY, 0.0)
        for i in range(20):
            if (i, s) in ((3, 1), (4, 1), (13, -1)):
                continue
            u = -2.85 + i * 0.30
            add(flat("n" if s > 0 else "s", [(u - 0.12, zc + 0.39), (u - 0.12, zc + 0.24), (u, zc + 0.15), (u + 0.12, zc + 0.24), (u + 0.12, zc + 0.39)], 2.46, 2.48, JOINERY, "Serrell"))
    add(bar3((-3.0, 0, zc - 0.05), (3.0, 0, zc - 0.05), 0.14, 0.09, PAINT, 0.0))
    # Canal central que desguassa per la columna.
    add(loft([[(x, y, zc + z) for y, z in ((-0.16, 0.10), (-0.10, 0.02), (0.10, 0.02), (0.16, 0.10), (0.145, 0.10), (0.09, 0.035), (-0.09, 0.035), (-0.145, 0.10))] for x in (-3.0, 3.0)], "Canal", ZINC))
    for x in (-1.6, 1.6):
        cyl(0.012, 0.42, (x, 0, zc - 0.30), CAST, segs=6)
        turn([(0, 0), (0.20, 0), (0.20, 0.02), (0.07, 0.14), (0, 0.16)], CAST, (x, 0, zc - 0.62), segs=16)
        ball(0.055, (x, 0, zc - 0.63), "MAT_LampWarm", segs=10)
        anchor("light", (x, 0, zc - 0.75))
    solid((0.36, 0.36, zc), (0, 0, zc / 2))


@asset("KC_AndenModulo", "Mòdul d'andana de 6 m", "modul", "estacion", prop=True, budget=4000)
def anden():
    """Mòdul de 6 x 4 m, 1,12 m d'alt. La vora de via és a y = -2; l'eix de la via, a y = -3,75."""
    h = PLATFORM
    box((6.0, 3.72, h - 0.18), (0, 0.12, (h - 0.18) / 2), SOOTY, 0.0)
    for i in range(3):
        f("s", -2.0 + i * 2.0, 1.76, 0.42, 0.42, 0.05, h - 0.40, BRICK, 0.012)
        f("n", -2.0 + i * 2.0, 1.99, 0.42, 0.42, 0.05, h - 0.40, BRICK, 0.012)
    rng = Random(21)
    for i in range(6):
        dz = rng.uniform(-0.010, 0.004)
        box((0.985, 0.74, 0.18), (-2.5 + i, -1.63 + rng.uniform(-0.012, 0.012), h - 0.09 + dz), STONE, 0.022)
        box((0.985, 0.42, 0.18), (-2.5 + i, 1.79, h - 0.09 + rng.uniform(-0.010, 0.0)), STONE, 0.022)
    box((6.0, 2.88, 0.15), (0, 0.15, h - 0.095), CONCRETE, 0.0)
    for i in range(6):
        if i in (2,):
            continue
        box((0.94, 0.14, 0.008), (-2.5 + i, -1.47, h + 0.004), "MAT_FrameWhite", 0.0)
    for i in range(4):
        w = rng.uniform(0.07, 0.13)
        add(chunk(rng, (w, w, w * 0.6), STONE, (rng.uniform(-2.7, 2.7), -2.1 - rng.uniform(0, 0.25), w * 0.2)))
    solid((6.0, 4.0, h), (0, 0, h / 2))


@asset("KC_PasarelaVias", "Pas elevat de ferro sobre les vies", "infra", "estacion", budget=20000)
def pasarela():
    """El tauler creua les vies al llarg de Y (llum lliure 9 m, gàlib 5,2 m); les escales baixen en X."""
    z, w = 5.6, 1.0
    ys = 5.6
    y0, y1 = -ys, ys
    run, rise = 0.28, 0.2
    for s in (-1, 1):
        # Pilar de quatre muntants amb creus.
        for x in (-0.95, 0.95):
            for d in (-0.95, 0.95):
                box((0.17, 0.17, z - 0.1), (x, s * ys + d, (z - 0.1) / 2), PAINT, 0.012)
                box((0.46, 0.46, 0.30), (x, s * ys + d, 0.12), CONCRETE, 0.025)
                solid((0.22, 0.22, z), (x, s * ys + d, z / 2))
            for a, b_ in ((0.4, 2.7), (2.7, 5.1)):
                add(bar3((x, s * ys - 0.95, a), (x, s * ys + 0.95, b_), 0.07, 0.035, PAINT, 0.0))
                add(bar3((x + 0.04, s * ys + 0.95, a), (x + 0.04, s * ys - 0.95, b_), 0.07, 0.035, PAINT, 0.0))
            box((0.09, 1.9, 0.10), (x, s * ys, 2.7), PAINT, 0.0)
        for d in (-0.95, 0.95):
            box((1.9, 0.10, 0.20), (0, s * ys + d, z - 0.18), PAINT, 0.0)
        # Replà i dos trams d'escala amb descans.
        box((2.06, 2.06, 0.06), (0, s * ys, z - 0.03), "MAT_KcPlanksGrey", 0.006)
        solid((2.06, 2.06, 0.2), (0, s * ys, z - 0.1))
        ya, yb = s * ys - 0.80, s * ys + 0.80
        x_low = -(1.03 + 14 * run * 2 + 1.3)
        xm, zm = _flight(x_low, 0.0, 14, 1, ya, yb, rise, run, tread=CAST)
        box((1.34, 1.66, 0.06), (xm + 0.65, s * ys, zm - 0.03), CAST, 0.006)
        solid((1.3, 1.6, 0.2), (xm + 0.65, s * ys, zm - 0.1))
        for y in (ya, yb):
            for x in (xm + 0.1, xm + 1.2):
                box((0.11, 0.11, zm - 0.05), (x, y, (zm - 0.05) / 2), PAINT, 0.0)
                box((0.34, 0.34, 0.2), (x, y, 0.08), CONCRETE, 0.02)
            railing(P, (xm + 0.02, y), (xm + 1.28, y), zm, PAINT, 1.05, 0.3)
            _rail_solid((xm, y), (xm + 1.3, y), zm)
        _flight(xm + 1.3, zm, 14, 1, ya, yb, rise, run, tread=CAST)
        railing(P, (0.99, s * ys - 0.99), (0.99, s * ys + 0.99), z, PAINT, 1.10, 0.18)
        _rail_solid((1.0, s * ys - 1.0), (1.0, s * ys + 1.0), z)
        railing(P, (-0.99, s * (ys + 0.99)), (0.99, s * (ys + 0.99)), z, PAINT, 1.10, 0.18)
        _rail_solid((-1.0, s * (ys + 1.0)), (1.0, s * (ys + 1.0)), z)
        for a in (-1, 1):
            box((0.05, 0.16, 1.1), (-0.99, s * ys + a * 0.91, z + 0.53), PAINT, 0.0)
    # Tauler amb bigues de gelosia, que fan de barana.
    span = ys - 1.0
    for x in (-0.95, 0.95):
        _lattice((x, -span, z - 0.16), (x, span, z - 0.16), 1.36, PAINT, 10, 0.12, 0.06)
        for h in (0.42, 0.72):
            add(bar3((x * 0.965, -span, z + h), (x * 0.965, span, z + h), 0.03, 0.03, PAINT, 0.0))
        _rail_solid((x, -span), (x, span), z, 1.2)
    for i in range(7):
        box((1.9, 0.09, 0.14), (0, -span + i * span / 3, z - 0.17), PAINT, 0.0)
    m = 30
    for i in range(m):
        if i == 19:
            continue
        box((1.80 + 0.03 * sin(i * 1.9), 2 * span / m - 0.012, 0.05), (0.01 * sin(i), -span + (i + 0.5) * 2 * span / m, z - 0.03 + 0.004 * sin(i * 2.7)), "MAT_KcPlanksGrey", 0.005)
    solid((1.9, 2 * span, 0.2), (0, 0, z - 0.1))
    f("e", 0, 1.00, z + 0.30, 2.2, 0.09, 0.46, "MAT_KcSignBlue", 0.006)
    text("PASO A VÍAS 2 Y 3", (1.052, 0, z + 0.22), 0.17, "MAT_KcSignWhite", 0.01, (pi / 2, 0, pi / 2), res=1)
    anchor("sign", (1.05, 0, z + 0.3), 90, 2.2, 0.46)


@asset("KC_SubestacionElectrica", "Subestació elèctrica tancada", "infra", "estacion", budget=16000)
def subestacion():
    hx, hy = 5.0, 4.0
    box((hx * 2 + 0.5, hy * 2 + 0.5, 0.16), (0, 0, 0.06), CONCRETE, 0.02)
    solid((hx * 2 + 0.5, hy * 2 + 0.5, 0.14), (0, 0, 0.07))
    z = 0.14
    # Tanca: muntants, barrots i filat; porta de dues fulles al davant.
    sides = [((-hx, -hy), (-1.4, -hy)), ((1.4, -hy), (hx, -hy)), ((hx, -hy), (hx, hy)), ((hx, hy), (-hx, hy)), ((-hx, hy), (-hx, -hy))]
    for k, (a, b) in enumerate(sides):
        va, vb = Vector((*a, z)), Vector((*b, z))
        ln = (vb - va).length
        for h in (0.18, 1.1, 2.02):
            add(bar3(va + Vector((0, 0, h)), vb + Vector((0, 0, h)), 0.045, 0.035, "MAT_KcMetalGrey", 0.0))
        n = round(ln / 0.19)
        for i in range(1, n):
            p = va.lerp(vb, i / n)
            lean = 0.12 * sin(i * 7.0) if k == 4 and 18 <= i <= 23 else 0.0
            add(bar3(p + Vector((0, 0, 0.08)), p + Vector((lean, lean, 2.18)), 0.02, 0.02, "MAT_KcMetalGrey", 0.0))
        m = max(1, round(ln / 2.4))
        for i in range(m + 1):
            p = va.lerp(vb, i / m)
            box((0.08, 0.08, 2.4), p + Vector((0, 0, 1.16)), CAST, 0.0)
            out = Vector((p.x / hx if abs(abs(p.x) - hx) < 0.01 else 0, p.y / hy if abs(abs(p.y) - hy) < 0.01 else 0, 0)) * 0.28
            add(bar3(p + Vector((0, 0, 2.32)), p + out + Vector((0, 0, 2.62)), 0.05, 0.04, CAST, 0.0))
        for t in (0.35, 0.95):
            o = Vector((0, -1, 0)) if k < 2 else [Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((-1, 0, 0))][k - 2]
            pipe([va + o * 0.28 * t + Vector((0, 0, 2.32 + 0.30 * t)), vb + o * 0.28 * t + Vector((0, 0, 2.32 + 0.30 * t))], 0.008, RUST, 0, 4, 1)
        _rail_solid(a, b, z, 2.3)
    for s, ang in ((-1, 0.0), (1, -0.95)):
        with group((s * 1.36, -hy, z), (0, 0, ang)):
            for u in (0.03, 1.29):
                box((0.05, 0.05, 2.0), (-s * u, 0, 1.08), CAST, 0.0)
            for h in (0.10, 1.05, 2.05):
                box((1.30, 0.045, 0.05), (-s * 0.66, 0, h), CAST, 0.0)
            for i in range(1, 7):
                box((0.02, 0.02, 1.95), (-s * i * 0.186, 0, 1.08), "MAT_KcMetalGrey", 0.0)
            if s < 0:
                box((0.62, 0.025, 0.72), (0.66, -0.04, 1.32), "MAT_KcMetalYellow", 0.006)
                pts = [(0.10, 0.30), (-0.13, -0.02), (-0.01, -0.02), (-0.09, -0.27), (0.14, 0.07), (0.02, 0.07)]
                add(flat("s", [(0.66 + x, 1.40 + y * 0.8) for x, y in pts], 0.045, 0.060, "MAT_KcMetalBlack", "Llamp"))
                text("PELIGRO", (0.66, -0.053, 1.02), 0.11, "MAT_KcMetalBlack", 0.006, res=1)
    solid((1.3, 0.08, 2.1), (-0.70, -hy, z + 1.05))
    anchor("door", (0.7, -hy, z), 0, 1.3, 2.1)
    # Dos transformadors.
    for k, x in enumerate((-2.6, 1.9)):
        y = 0.9
        box((2.3, 1.7, 0.22), (x, y, z + 0.09), CONCRETE, 0.02)
        for d in (-0.5, 0.5):
            box((1.9, 0.12, 0.14), (x, y + d, z + 0.26), CAST, 0.0)
        box((1.6, 1.0, 1.55), (x, y, z + 1.08), PAINT, 0.04)
        box((1.74, 1.14, 0.09), (x, y, z + 1.88), PAINT, 0.015)
        for i in range(9):
            for s in (-1, 1):
                box((0.035, 0.42, 1.18), (x - 0.64 + i * 0.16, y + s * 0.70, z + 1.06), PAINT, 0.0)
        for s in (-1, 1):
            for h in (0.55, 1.57):
                cyl(0.045, 1.5, (x, y + s * 0.70, z + h), PAINT, (0, pi / 2, 0), 8)
        cyl(0.21, 1.15, (x + 0.45, y + 0.1, z + 2.42), PAINT, (pi / 2, 0, 0), 16)
        for d in (-0.35, 0.35):
            box((0.10, 0.06, 0.45), (x + 0.45, y + 0.1 + d, z + 2.10), CAST, 0.0)
        for i in range(3):
            _insulator(x - 0.62 + i * 0.32, y - 0.26, z + 1.90, 0.62, 0.095)
            cyl(0.02, 0.14, (x - 0.62 + i * 0.32, y - 0.26, z + 2.58), "MAT_CopperPatina", segs=6)
        box((0.42, 0.16, 0.62), (x + 0.45, y - 0.56, z + 1.05), CAST, 0.012)
        solid((2.0, 1.9, 2.2), (x, y, z + 1.1))
    # Pòrtic amb barres, aïlladors i baixants.
    zg = 5.0
    for x in (-4.2, 0.0, 4.2):
        for d in (-0.16, 0.16):
            for e in (-0.16, 0.16):
                box((0.06, 0.06, zg), (x + d, 2.7 + e, z + zg / 2), CAST, 0.0)
        for i in range(8):
            q = z + 0.15 + i * 0.6
            sg = 1 if i % 2 else -1
            add(bar3((x - 0.16 * sg, 2.54, q), (x + 0.16 * sg, 2.54, q + 0.6), 0.035, 0.02, CAST, 0.0))
            add(bar3((x - 0.16 * sg, 2.86, q), (x + 0.16 * sg, 2.86, q + 0.6), 0.035, 0.02, CAST, 0.0))
        box((0.6, 0.6, 0.25), (x, 2.7, z + 0.1), CONCRETE, 0.025)
        solid((0.42, 0.42, zg), (x, 2.7, z + zg / 2))
    for e in (-0.16, 0.16):
        box((8.8, 0.07, 0.16), (0, 2.7 + e, z + zg + 0.02), CAST, 0.0)
    wires = []
    for k, x in enumerate((-2.6, 1.9)):
        for i in range(3):
            xx = x - 0.95 + i * 0.95
            box((0.12, 0.42, 0.05), (xx, 2.7, z + zg + 0.12), CAST, 0.0)
            _insulator(xx, 2.7, z + zg + 0.14, 0.55, 0.10)
            top = (xx, 2.7, z + zg + 0.70)
            if (k, i) != (1, 2):
                cable(top, (x - 0.62 + i * 0.32, 0.64, z + 2.62), 0.25, 0.012, CAST)
            wires.append(top)
    for i in range(3):
        cable(wires[i], wires[i + 3], 0.18, 0.012, CAST)
    # Armaris de maniobra.
    for i, x in enumerate((-4.2, -3.35)):
        box((0.80, 0.50, 0.12), (x, -2.4, z + 0.05), CONCRETE, 0.012)
        box((0.78, 0.46, 1.72), (x, -2.4, z + 0.96), "MAT_KcMetalGrey", 0.015)
        box((0.84, 0.54, 0.05), (x, -2.4, z + 1.84), "MAT_KcMetalGrey", 0.01)
        f("s", x, 2.64, z + 0.98, 0.66, 0.03, 1.50, "MAT_KcMetalGrey", 0.008)
        f("s", x + 0.24, 2.665, z + 1.0, 0.03, 0.04, 0.16, CAST, 0.0)
        for j in range(4):
            f("s", x - 0.05, 2.66, z + 1.46 + j * 0.05, 0.34, 0.02, 0.018, CAST, 0.0)
    solid((1.7, 0.55, 1.9), (-3.78, -2.4, z + 0.95))
