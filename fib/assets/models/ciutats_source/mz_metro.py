"""M-Zero, el metro: túnel tancat (recte, corba i amb porta de servei), estació de volta de rajola, testera, vagó i esllavissada.

Mateixa secció que `MZ_TunelMetro`: 7,4 m de llum, vies a y = ±1,75 i terra trepitjable a z = 0,18.
L'estació fa 15,2 m de llum, amb les andanes a 1,1 m entre |y| = 3,7 i 7,6.
"""
from mz_parts import *  # noqa: F401,F403
from mz_parts import L, P

R, ZS, RK = 3.7, 1.5, 0.88            # túnel: mig ample, arrencada i alçada relativa de la volta
SW, SZ, SR = 7.6, 2.3, 2.95           # estació: mig ample, arrencada i alçada de la volta
AND = 1.1
CURVE_R, CURVE_A = 24.0, 15.0
TILE, BLUE, BALLAST = "MAT_KcTileCream", "MAT_KcTileBlue", "MAT_KcBallast"
RAIL, SLEEPER, DUST = "MAT_KcRailSteel", "MAT_KcSleeper", "MAT_Dust"


def straight(length):
    return lambda u, y, z: Vector((-length / 2 + length * u, y, z))


def curve(u, y, z):
    """Corba a l'esquerra (cap a +Y): l'origen és el començament del tram."""
    a = radians(CURVE_A) * u
    return Vector(((CURVE_R - y) * sin(a), CURVE_R - (CURVE_R - y) * cos(a), z))


def ring(a, d=0.0):
    """Punt (y, z) de la volta del túnel, `d` metres enfora. a = 0 al sud."""
    return (-(R + d) * cos(a), ZS + (R * RK + d) * sin(a))


def tracks(at, n, length):
    """Dues vies amb balast, travesses i carrils sobre una traça qualsevol."""
    for y in (-1.75, 1.75):
        add(loft([[at(i / n, y + a, z + (0.02 * sin(i * 5 + a * 5) if z > 0.1 else 0)) for a, z in ((-1.35, 0.08), (-1.05, 0.24), (1.05, 0.24), (1.35, 0.08))]
                  for i in range(n + 1)], "Balast", BALLAST))
        k = int(length / 0.62)
        for i in range(k):
            u = (i + 0.5) / k
            p, q = at(u, y, 0.27), at(min(1, u + 0.01), y, 0.27)
            add(L.box((0.22, 2.2, 0.12), p, (0, 0, atan2(q.y - p.y, q.x - p.x)), mat_name=SLEEPER, bevel=0.0))
        for q in (-0.72, 0.72):
            m = max(1, n // 3)
            for i in range(m):
                ibeam(at(i / m, y + q, 0.41), at((i + 1) / m, y + q, 0.41), 0.17, 0.10, RAIL, 0.03)


def grime(at, rng, side, z0, z1, count, y, mats=(SOOTY, SOOTY, RUST)):
    """Regalims prims sobre una paret."""
    for _ in range(count):
        u, h = rng.uniform(0.04, 0.96), rng.uniform(0.3, z1 - z0)
        w = rng.uniform(0.0015, 0.006)
        a, b = at(u - w, side * y, z1), at(u + w, side * y, z1)
        c, d = at(u + w * 0.6, side * y, z1 - h), at(u - w * 0.6, side * y, z1 - h)
        off = Vector((0, -side * 0.012, 0))
        add(loft([[a, b, b + off, a + off], [d, c, c + off, d + off]], "Regalim", rng.choice(mats)))


def tunnel(at, n, length, seed, door=None):
    """Tram tancat. `door`: posició x de la porta de servei a la paret sud (y = -R), només als rectes."""
    rng = Random(seed)
    arch = 18
    sheet(lambda u, v: at(u, *ring(pi * v, 0.05)), n, arch, 0.10, SOOTY, 50.0)
    sheet(lambda u, v: at(u, *ring(pi * v, 0.32)), max(2, n // 2), 10, 0.42, CEMENT, 50.0)
    for i in range(3):                                      # Dovelles: juntes cada dos metres i mig
        u = (i + 0.5) / 3
        sheet(lambda s, v, u=u: at(u + (s - 0.5) * 0.02, *ring(pi * v, -0.015)), 1, arch, 0.03, CEMENT, 50.0)
    for s in (-1, 1):
        gaps = [(0.0, 1.0)]
        if door is not None and s < 0:
            c, h = door / length + 0.5, 0.65 / length
            gaps = [(0.0, c - h), (c + h, 1.0)]
        for a, b in gaps:
            def part(u, y, z, a=a, b=b):
                return at(a + (b - a) * u, y, z)
            m = max(2, int(n * (b - a)))
            sheet(lambda u, v: part(u, s * (R + 0.26), 1.56 * v), m, 2, 0.50, CEMENT, 30.0)
            sheet(lambda u, v: part(u, s * (R - 0.01), 0.02 + 1.42 * v), m, 2, 0.05, TILE, 30.0)
            sheet(lambda u, v: part(u, s * (R - 0.02), 1.14 + 0.16 * v), m, 1, 0.05, BLUE, 30.0)
            sheet(lambda u, v: part(u, s * (R - 0.03), 1.44 + 0.08 * v), m, 1, 0.09, GRANITE, 30.0)
            grime(part, rng, s, 0.1, 1.40, int(9 * (b - a)), R - 0.05)
        for z, mat in ((1.78, DARK), (1.95, RUST), (2.12, DARK), (2.26, DARK)):
            y = s * (R * (1 - ((z - ZS) / (R * RK)) ** 2) ** 0.5 - 0.07)
            add(tube([at(i / 8, y, z - 0.05 * sin(pi * ((i / 8 * 2) % 1.0))) for i in range(9)], 0.022, mat, 1, 5))
    sheet(lambda u, v: at(u, -R + 2 * R * v, 0.05), n, 4, 0.10, CEMENT, 30.0)
    tracks(at, n, length)
    # Rajoles caigudes, pols i brossa arran de paret
    for _ in range(16):
        u, s = rng.uniform(0.03, 0.97), rng.choice((-1, 1))
        k = rng.uniform(0.06, 0.20)
        add(L.box((k, k * 0.8, 0.03), at(u, s * rng.uniform(3.15, 3.55), 0.115 + rng.uniform(0, 0.03)), (rng.uniform(-0.2, 0.2), rng.uniform(-0.2, 0.2), rng.uniform(0, 3)),
                  mat_name=rng.choice((TILE, CEMENT, RUIN)), bevel=0.0))
    p = at(0.5, -R + 0.24, 2.42)                             # Llum d'emergència, encara encès
    ball(0.09, p, WARM, segs=8)
    add(bar3(p, at(0.5, -R + 0.05, 2.45), 0.03, 0.03, CAST, 0.0))
    anchor("light", at(0.5, -R + 0.45, 2.4))


def tunnel_solids(length, door=None):
    solid((length, 2 * R, 0.2), (0, 0, 0.08))
    for s in (-1, 1):
        parts = [(-length / 2, length / 2)]
        if door is not None and s < 0:
            parts = [(-length / 2, door - 0.65), (door + 0.65, length / 2)]
            solid((1.3, 0.5, 3.0), (door, -(R + 0.25), 3.75))
        for a, b in parts:
            solid((b - a, 0.5, 5.2), ((a + b) / 2, s * (R + 0.25), 2.6))
        solid((length, 0.9, 1.6), (0, s * (R - 0.35), 3.7))
    solid((length, 2 * R, 0.3), (0, 0, 5.1))


@asset("MZ_TunelCerrado", "Túnel de metro tancat, tram recte", "infra", "madrid", budget=15000)
def tunel_cerrado():
    """Tram de 8 m (en X), la mateixa secció que `MZ_TunelMetro`."""
    tunnel(straight(8.0), 8, 8.0, 31)
    tunnel_solids(8.0)


@asset("MZ_TunelPuerta", "Túnel de metro amb porta de servei", "infra", "madrid", budget=15000)
def tunel_puerta():
    """Tram de 8 m amb un pas d'1,3 x 2,25 m a la paret sud, cap a una sala de servei a la mateixa cota."""
    tunnel(straight(8.0), 8, 8.0, 32, door=0.0)
    tunnel_solids(8.0, door=0.0)
    for s in (-1, 1):
        f("s", s * 0.70, R + 0.24, 1.16, 0.12, 0.62, 2.32, CAST, 0.0)
    f("s", 0, R + 0.10, 2.34, 1.52, 0.90, 0.14, CAST, 0.0)
    with group((0.62, -R - 0.42, 0.06), (0, 0, -1.9)):       # Porta de xapa oberta cap a la sala
        f("s", -0.58, 0.0, 1.10, 1.16, 0.05, 2.16, "MAT_SheetRusty", 0.0)
    f("s", 1.55, R - 0.10, 1.72, 1.0, 0.05, 0.34, "MAT_KcSignWhite", 0.0)
    text("SERVICIO", (1.55, -(R - 0.14), 1.64), 0.17, DARK, 0.02, (pi / 2, 0, pi), res=1)


@asset("MZ_TunelCurva", "Túnel de metro tancat, corba de 15 graus", "infra", "madrid", budget=15000)
def tunel_curva():
    """Corba de 15° i 24 m de radi cap a +Y. L'origen és el començament del tram, no el centre."""
    tunnel(curve, 8, 6.28, 33)
    for i in range(2):
        u = (i + 0.5) / 2
        a = CURVE_A * u
        p = curve(u, 0, 0)
        solid((3.35, 2 * R, 0.2), (p.x, p.y, 0.08), a)
        for s in (-1, 1):
            q, k = curve(u, s * (R + 0.25), 0), (CURVE_R - s * (R + 0.25)) * radians(CURVE_A) / 2
            solid((k, 0.5, 5.2), (q.x, q.y, 2.6), a)
            q = curve(u, s * (R - 0.35), 0)
            solid((k, 0.9, 1.6), (q.x, q.y, 3.7), a)


# --- Estació ---------------------------------------------------------------------------

def dome(a, d=0.0):
    return (-(SW + d) * cos(a), SZ + (SR + d) * sin(a))


def station(seed, burnt=False, passage=False):
    """Mòdul de 8 m amb les dues andanes. `burnt`: volta oberta i rajola fosa. `passage`: pas de 3 m a la paret sud."""
    Lx, rng = 8.0, Random(seed)
    at = straight(Lx)
    skin, bandm = (("MAT_KcStoneSmoked", CRATER) if burnt else (TILE, BLUE))

    def reach(u, s):
        return 0.27 + 0.035 * sin(u * 7 + s) + 0.03 * sin(u * 19 + 2 * s)
    sides = (0, 1) if burnt else (2,)
    for side in sides:
        def arc(u, v, d, side=side):
            if side == 2:
                return at(u, *dome(pi * v, d))
            a = pi * reach(u, side * 2) * v
            return at(u, *dome(a if side == 0 else pi - a, d))
        nu, nv = (20, 8) if burnt else (8, 22)
        cut = 0.133 if passage else 0.0                     # el pas talla la volta fins a z = 3,5
        for a0, a1, b0, b1 in [(0, 1, cut, 1)] + ([(0, 0.3125, 0, cut), (0.6875, 1, 0, cut)] if passage else []):
            n0, n1 = max(2, int(nu * (a1 - a0))), max(2, int(nv * (b1 - b0)))
            sheet(lambda u, v: arc(a0 + (a1 - a0) * u, b0 + (b1 - b0) * v, 0.03), n0, n1, 0.06, skin, 45.0)
            sheet(lambda u, v: arc(a0 + (a1 - a0) * u, b0 + (b1 - b0) * v, 0.27), n0, n1, 0.38, CEMENT, 45.0)
        if burnt:
            for i in range(12):                             # Armadures que pengen de la vora
                u = (i + rng.random()) / 12
                p, q = arc(u, 0.99, 0.25), arc(u, 0.90, 0.25)
                d = (p - q).normalized()
                pipe([q, p + d * 0.4, p + d * rng.uniform(0.8, 1.7) + Vector((rng.uniform(-0.3, 0.3), 0, -rng.uniform(0.3, 1.2)))], 0.022, RUST, 0.0, 4)
    if not burnt:
        for u in (0.0, 0.5, 1.0):                           # Arcs de rajola blava, i clapes que han caigut
            sheet(lambda s, v, u=u: at(min(1, max(0, u + (s - 0.5) * 0.06)), *dome(pi * v, -0.012)), 1, 22, 0.03, bandm, 45.0)
        for _ in range(9):
            u, a, w = rng.uniform(0.1, 0.9), rng.uniform(0.25, 2.9), rng.uniform(0.03, 0.09)
            pts = [(u + w * cos(t) * rng.uniform(0.6, 1.1), a + w * 1.2 * sin(t) * rng.uniform(0.6, 1.1)) for t in [tau * i / 9 for i in range(9)]]
            add(loft([[at(x, *dome(b, d)) for x, b in pts] for d in (-0.02, 0.02)], "Clapa", rng.choice((CEMENT, SOOTY))))
    for s in (-1, 1):
        cuts = [(-Lx / 2, Lx / 2)]
        if passage and s < 0:
            cuts = [(-Lx / 2, -1.5), (1.5, Lx / 2)]
        for a, b in cuts:
            m, w = (a + b) / 2, b - a
            f("s", m, -s * (SW + 0.23), 1.16, w, 0.46, 2.32, CEMENT, 0.0)
            f("s", m, -s * (SW + 0.01), 1.70, w, 0.05, 1.20, skin, 0.0)
            f("s", m, -s * (SW - 0.005), 2.24, w, 0.09, 0.14, bandm, 0.0)
            f("s", m, -s * (SW - 0.005), 1.22, w, 0.09, 0.20, bandm, 0.0)
            solid((w, 0.5, 2.6), (m, s * (SW + 0.25), 1.3))
            grime(lambda u, y, z, a=a, w=w: Vector((a + w * u, y, z)), rng, s, 1.3, 2.2, int(w * 1.2), SW - 0.02)
        solid((Lx, 0.9, 1.5), (0, s * (SW - 0.2), 3.45 if not (passage and s < 0) else 4.2))
        # Andana: cos, paviment, vora de pedra i fossat
        o = -s * (R + SW) / 2
        f("s", 0, o, AND / 2 - 0.03, Lx, SW - R, AND - 0.06, CEMENT, 0.0)
        f("s", 0, -s * ((R + 0.42 + SW) / 2), AND - 0.03, Lx, SW - R - 0.42, 0.07, ASH if burnt else "MAT_KcConcretePale", 0.0)
        f("s", 0, -s * (R + 0.19), AND - 0.02, Lx, 0.46, 0.10, GRANITE, 0.0)
        f("s", 0, -s * (R + 0.50), AND + 0.009, Lx, 0.10, 0.012, bandm, 0.0)
        solid((Lx, SW - R, AND), (0, s * (R + SW) / 2, AND / 2))
        for i in range(10):
            k = rng.uniform(0.08, 0.26)
            add(L.box((k, k * 0.8, 0.05), (rng.uniform(-3.8, 3.8), s * rng.uniform(5.6, 7.4), AND + 0.03), (rng.uniform(-0.2, 0.2), rng.uniform(-0.2, 0.2), rng.uniform(0, 3)),
                      mat_name=rng.choice((skin, CEMENT, RUIN, DUST)), bevel=0.0))
    if passage:                                             # Arc de granit del pas i volta tallada
        for s in (-1, 1):
            f("s", s * 1.63, SW - 0.14, 2.33, 0.26, 1.34, 2.50, GRANITE, 0.0)
        f("s", 0, SW - 0.14, 3.66, 3.52, 1.34, 0.30, GRANITE, 0.0)
        f("s", 0, SW + 0.15, AND - 0.05, 3.0, 0.9, 0.09, "MAT_KcConcretePale", 0.0)
        f("s", 0, SW - 0.83, 3.68, 2.3, 0.07, 0.36, "MAT_KcSignBlue", 0.0)
        text("SALIDA", (0, -(SW - 0.875), 3.59), 0.22, "MAT_KcSignWhite", 0.02, (pi / 2, 0, pi), res=1)
        solid((3.0, 0.8, AND), (0, -(SW + 0.2), AND / 2))
    f("s", 0, 0, 0.05, Lx, 2 * R, 0.10, CEMENT, 0.0)
    solid((Lx, 2 * R, 0.2), (0, 0, 0.08))
    tracks(at, 8, Lx)
    if burnt:                                               # Sostre caigut i degotalls de vidre
        for i in range(12):
            k = rng.uniform(0.3, 1.0)
            add(L.box((k, k * rng.uniform(0.5, 0.9), 0.30), (rng.uniform(-3.4, 3.4), rng.uniform(-3.0, 3.0), 0.28), (rng.uniform(-0.4, 0.4), rng.uniform(-0.4, 0.4), rng.uniform(0, 3)),
                      mat_name=rng.choice((CEMENT, skin, RUIN)), bevel=0.02))
        for i in range(14):
            s = rng.choice((-1, 1))
            x, h = rng.uniform(-3.8, 3.8), rng.uniform(0.15, 0.7)
            turn([(0.05, 0), (0.035, -h * 0.5), (0.0, -h)], CRATER, (x, s * (SW - 0.55), SZ + 1.12), segs=6)
    else:
        for x in (-2.0, 2.0):                               # Pantalles de llum: una d'encesa
            f("s", x, R + 1.6 if x < 0 else -(R + 1.6), 4.62, 1.3, 0.20, 0.10, FRAME, 0.0)
            f("s", x, R + 1.6 if x < 0 else -(R + 1.6), 4.56, 1.2, 0.14, 0.05, WARM if x < 0 else "MAT_GlassDirty", 0.0)
            for q in (-0.5, 0.5):
                f("s", x + q, R + 1.6 if x < 0 else -(R + 1.6), 4.80, 0.03, 0.03, 0.34, CAST, 0.0)
        anchor("light", (-2.0, -(R + 1.6), 4.3))


@asset("MZ_AndenBoveda", "Estació de metro de volta de rajola, mòdul", "infra", "madrid", budget=15000)
def anden_boveda():
    """Mòdul de 8 m (en X) amb les dues andanes a 1,1 m."""
    station(41)


@asset("MZ_AndenPaso", "Estació de metro, mòdul amb la sortida", "infra", "madrid", budget=15000)
def anden_paso():
    """Com `MZ_AndenBoveda`, amb un pas de 3 m a la paret sud a la cota de l'andana."""
    station(42, passage=True)


@asset("MZ_AndenQuemado", "Estació de metro cremada i oberta al cel", "ruina", "madrid", budget=15000)
def anden_quemado():
    """Com `MZ_AndenBoveda`, amb la volta esfondrada, la rajola fumada i regalims de vidre."""
    station(43, burnt=True)


@asset("MZ_TesteraAnden", "Testera d'estació amb la boca del túnel", "infra", "madrid", budget=9000)
def testera():
    """Paret de 0,5 m (en X, de -0,25 a 0,25) entre la secció de l'estació i la del túnel."""
    def inner(v):
        return (-R, ZS * v / 0.12) if v < 0.12 else ((R, ZS * (1 - v) / 0.12) if v > 0.88 else ring(pi * (v - 0.12) / 0.76))

    def outer(v):
        k = SW + 0.45
        return (-k, SZ * v / 0.12) if v < 0.12 else ((k, SZ * (1 - v) / 0.12) if v > 0.88 else dome(pi * (v - 0.12) / 0.76, 0.45))
    for x, mat, t in ((0.0, CEMENT, 0.46), (-0.245, TILE, 0.03), (0.245, TILE, 0.03)):
        sheet(lambda u, v, x=x: Vector((x, *[a + (b - a) * u for a, b in zip(inner(v), outer(v))])), 6, 44, t, mat, 30.0)
    for x in (-0.27, 0.27):
        sheet(lambda u, v, x=x: Vector((x, *[a + (b - a) * u for a, b in zip(ring(pi * v, -0.02), ring(pi * v, 0.34))])), 1, 22, 0.06, GRANITE, 40.0)
    for s in (-1, 1):
        solid((0.5, SW - R + 0.3, 5.2), (0, s * (R + SW + 0.3) / 2, 2.6))
    f("s", 0, 0, 0.05, 0.5, 2 * R, 0.10, CEMENT, 0.0)        # el terra i els carrils hi passen per sota
    solid((0.5, 2 * R, 0.2), (0, 0, 0.08))
    tracks(straight(0.5), 1, 0.5)
    for x, a in ((-0.31, -pi / 2), (0.31, pi / 2)):
        with group((x, 0, 0), (0, 0, a)):
            f("s", 0, 0.0, 5.02, 1.3, 0.04, 0.22, "MAT_KcSignWhite", 0.0)
            text("NO PASAR A LA VÍA", (0, -0.03, 4.98), 0.075, DARK, 0.01, res=0)


def nameplate(name):
    """Rètol penjat d'estació, amb el nom a les dues cares: la base és la vora de baix."""
    f("s", 0, 0, 0.24, 2.6, 0.07, 0.48, "MAT_KcSignWhite", 0.0)
    f("s", 0, 0, 0.02, 2.66, 0.10, 0.05, CAST, 0.0)
    f("s", 0, 0, 0.47, 2.66, 0.10, 0.05, CAST, 0.0)
    for s in (-1, 1):
        f("s", s * 1.31, 0, 0.245, 0.05, 0.10, 0.50, CAST, 0.0)
        f("s", s * 1.0, 0, 0.95, 0.03, 0.03, 0.96, CAST, 0.0)
        f("s", s * 0.95, 0.037 * s, 0.14, 0.30, 0.012, 0.12, RUST, 0.0)
    for y, a in ((-0.045, 0), (0.045, pi)):
        text(name, (0, y, 0.15), 0.19, "MAT_KcSignBlue", 0.02, (pi / 2, 0, a), res=1)


@asset("MZ_RotuloAlcala", "Rètol d'estació: Puerta de Alcalá", "infra", "madrid", prop=True, budget=6000)
def rotulo_alcala():
    nameplate("PUERTA DE ALCALÁ")


@asset("MZ_RotuloSol", "Rètol d'estació: Sol", "infra", "madrid", prop=True, budget=6000)
def rotulo_sol():
    nameplate("SOL")


@asset("MZ_RotuloVentas", "Rètol d'estació: Las Ventas", "infra", "madrid", prop=True, budget=6000)
def rotulo_ventas():
    nameplate("LAS VENTAS")


# --- Vagó --------------------------------------------------------------------------------

@asset("MZ_VagonMetro", "Vagó de metro abandonat", "vehicle", "madrid", budget=15000)
def vagon():
    """Vagó de 13,6 m (en X) i 2,5 m d'ample, travessable: portes de testera obertes i dues de costat a cada banda.

    El terra és a 1,08 m sobre z = 0, arran de les andanes, si es posa a la cota de l'estació i a y = ±1,75.
    """
    Lx, W, z0, z1, rng = 6.8, 1.25, 1.08, 3.45, Random(7)
    BODY, BODY2 = "MAT_KcMetalRed", "MAT_KcMetalCream"
    f("s", 0, 0, z0 - 0.09, 2 * Lx, 2 * W, 0.16, DARK, 0.0)
    f("s", 0, 0, z0 + 0.0, 2 * Lx - 0.1, 2 * W - 0.1, 0.03, "MAT_KcPlanksGrey", 0.0)
    solid((2 * Lx, 2 * W, 0.22), (0, 0, z0 - 0.10))
    doors = (-3.4, 3.4)
    for s in (-1, 1):
        x = -Lx
        for d in doors + (None,):
            e = d - 0.7 if d is not None else Lx
            m, w = (x + e) / 2, e - x
            f("s", m, -s * (W - 0.03), z0 + 0.42, w, 0.07, 0.86, BODY, 0.0)
            f("s", m, -s * (W + 0.008), z0 + 0.88, w, 0.05, 0.07, BODY2, 0.0)
            f("s", m, -s * (W - 0.03), z1 - 0.36, w, 0.07, 0.50, BODY2, 0.0)
            k = max(1, round(w / 1.25))
            boxes("s", [(x + w * i / k, -s * (W - 0.03), z0 + 1.35, 0.13, 0.066, 1.0) for i in range(k + 1)], BODY)
            for i in range(k):
                if rng.random() < 0.45:
                    f("s", x + w * (i + 0.5) / k, -s * (W - 0.03), z0 + 1.3, w / k - 0.12, 0.012, 0.86, "MAT_GlassDirty", 0.0)
            f("s", m, -s * (W - 0.33), z0 + 0.46, w - 0.15, 0.46, 0.07, "MAT_KcPlanks", 0.0)        # banc
            f("s", m, -s * (W - 0.13), z0 + 0.80, w - 0.15, 0.05, 0.46, "MAT_KcPlanks", 0.0)
            for q in (-0.38, 0.38):
                f("s", m + q * w, -s * (W - 0.33), z0 + 0.23, 0.05, 0.34, 0.44, CAST, 0.0)
            solid((w, 0.12, 2.4), (m, s * (W - 0.05), z0 + 1.2))
            solid((w - 0.15, 0.40, 0.5), (m, s * (W - 0.33), z0 + 0.25))
            x = d + 0.7 if d is not None else x
        for d in doors:                                     # Fulla corredissa encallada a mig obrir
            f("s", d + 0.92, -s * (W - 0.10), z0 + 1.0, 0.66, 0.04, 1.98, BODY, 0.0)
            f("s", d, -s * (W - 0.03), z0 + 2.09, 1.5, 0.075, 0.10, CAST, 0.0)
            if s < 0:                                       # Passera de taulons fins a l'andana
                for i in range(4):
                    f("s", d - 0.48 + 0.32 * i, W + 0.32, z0 + 0.045 + 0.008 * (i % 2), 0.29, 1.0, 0.05, "MAT_KcPlanksGrey", 0.0)
                solid((1.3, 0.95, 0.12), (d, -(W + 0.30), z0 + 0.0))
    for s in (-1, 1):                                       # Testeres amb porta de pas
        for t in (-1, 1):
            f("s", s * (Lx - 0.04), t * 0.95, z0 + 1.10, 0.08, 0.58, 2.24, BODY, 0.0)
            f("s", s * (Lx + 0.005), t * 0.95, z0 + 1.42, 0.03, 0.40, 0.70, "MAT_GlassDirty", 0.0)
            solid((0.12, 0.58, 2.3), (s * (Lx - 0.04), t * 0.95, z0 + 1.15))
            turn([(0, 0), (0.12, 0), (0.13, 0.05), (0, 0.07)], WARM if t > 0 and s > 0 else "MAT_GlassDirty", (s * (Lx - 0.02), t * 0.85, z0 + 0.45), segs=10)
        f("s", s * (Lx - 0.04), 0, z1 - 0.18, 0.08, 1.4, 0.36, BODY2, 0.0)
        f("s", s * (Lx + 0.10), 0, z0 - 0.12, 0.24, 1.9, 0.16, CAST, 0.0)
        f("s", s * (Lx - 0.35), 0, 0.82, 0.5, 0.9, 0.28, CAST, 0.0)                                 # esglaó de sortida
        solid((0.7, 1.2, 0.2), (s * (Lx + 0.36), 0, 0.62))
        f("s", s * (Lx + 0.36), 0, 0.62, 0.62, 1.1, 0.10, "MAT_KcPlanks", 0.0)                      # caixes d'escaló
        for q in (-0.4, 0.4):
            f("s", s * (Lx + 0.36), q, 0.36, 0.5, 0.12, 0.44, "MAT_KcPlanksGrey", 0.0)
        for q in (-0.4, 0.4):
            f("s", s * (Lx + 0.08), q, 0.74, 0.14, 0.12, 0.20, "MAT_KcPlanksGrey", 0.0)
    sheet(lambda u, v: Vector((-Lx + 2 * Lx * u, -W * cos(pi * v) * 1.02, z1 - 0.10 + 0.34 * sin(pi * v))), 8, 12, 0.06, "MAT_SheetRusty", 40.0)
    solid((2 * Lx, 2 * W, 0.12), (0, 0, z1 + 0.18))
    for y in (-0.55, 0.55):
        add(tube([(-Lx + 0.4 + 1.6 * i, y, z1 - 0.52) for i in range(9)], 0.018, "MAT_BrassAged", 1, 6))
        for i in range(5):
            f("s", -Lx + 0.8 + 3.0 * i, -y, z1 - 0.12, 0.025, 0.025, 0.80, "MAT_BrassAged", 0.0)
    for x in (-3.4, 3.4):
        add(tube([(x, 0, z0), (x, 0, z1 + 0.1)], 0.02, "MAT_BrassAged", 1, 6))
    for x in (-4.4, 4.4):                                   # Bogies
        f("s", x, 0, 0.72, 2.2, 1.9, 0.20, CAST, 0.0)
        for a in (-0.75, 0.75):
            for y in (-0.72, 0.72):
                with group((x + a, y, 0.90 - 0.02), (pi / 2, 0, 0)):
                    turn([(0, -0.06), (0.38, -0.06), (0.42, 0.0), (0.38, 0.06), (0, 0.06)], RUST, (0, 0, 0), segs=16)
    f("s", 0, 0, 0.78, 3.2, 1.7, 0.36, SOOTY, 0.0)
    for s in (-1, 1):
        f("s", 0, -s * (W + 0.016), z0 + 0.42, 1.3, 0.03, 0.34, BODY2, 0.0)
        text("M-1042", (0, s * (W + 0.034), z0 + 0.33), 0.19, DARK, 0.012, (pi / 2, 0, pi if s > 0 else 0), res=1)
        for _ in range(9):
            x, h = rng.uniform(-6.3, 6.3), rng.uniform(0.2, 0.7)
            if min(abs(x - d) for d in doors) > 0.95:
                f("s", x, -s * (W + 0.012), z0 + 0.84 - h / 2, rng.uniform(0.03, 0.10), 0.012, h, RUST, 0.0)
    for _ in range(14):
        k = rng.uniform(0.08, 0.3)
        f("s", rng.uniform(-6, 6), rng.uniform(-0.55, 0.55), z0 + 0.025, k, k * 0.7, 0.02, rng.choice((DUST, ASH, PALE)), 0.0)
    anchor("light", (0, 0, z1 - 0.4))


@asset("MZ_DerrumbeMetro", "Esllavissada que tanca un túnel de metro", "ruina", "madrid", budget=15000)
def derrumbe():
    """Runa de paret a paret i de terra a volta, 7 m de llarg: va a dins d'un tram tancat i no deixa passar."""
    rng = Random(77)

    def hump(u, v):
        x, y = -3.6 + 7.2 * u, -3.55 + 7.1 * v
        k = max(0.0, 1 - (abs(x) / 3.6) ** 2.2)
        top = ZS + R * RK * max(0.0, 1 - (y / 3.7) ** 2) ** 0.5
        z = 0.10 + (top - 0.05) * min(1.0, 1.45 * k)
        return Vector((x, y, max(0.10, z - 0.35 * abs(sin(x * 3.1 + y * 2.3)) * min(1, k * 3) + 0.0)))
    sheet(hump, 26, 20, 0.10, "MAT_KcEarth", 35.0)
    for i in range(110):
        u, v = rng.uniform(0.02, 0.98), rng.uniform(0.06, 0.94)
        p, k = hump(u, v), rng.uniform(0.2, 0.95)
        add(L.box((k, k * rng.uniform(0.5, 0.9), k * rng.uniform(0.25, 0.6)), p + Vector((0.16 if u > 0.5 else -0.16, 0, 0.04)), (rng.uniform(-0.7, 0.7), rng.uniform(-0.7, 0.7), rng.uniform(0, 3)),
                  mat_name=rng.choice((CEMENT, CEMENT, RUIN, TILE, GRANITE, SOOTY)), bevel=0.02))
    for i in range(7):
        x, y = rng.choice((-1, 1)) * rng.uniform(1.6, 2.8), rng.uniform(-2.6, 2.6)
        ibeam((x, y, 0.4), (x + rng.uniform(-1.4, 1.4), y + rng.uniform(-1.2, 1.2), rng.uniform(1.8, 3.0)), 0.20, 0.12, RUST, 0.025)
    solid((4.4, 7.1, 4.4), (0, 0, 2.35))
    for s in (-1, 1):
        solid((1.0, 7.0, 1.4), (s * 2.6, 0, 0.85))
