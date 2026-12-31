"""Barcelona, el metro: túnel de via doble, corba, estació modernista, escala i cotxe abandonat.

Tot comparteix la mateixa secció i s'encadena en X, amb la solera a z = 0,2 i el carril a z = 0,4:
túnel de 7,4 m de llum (`R`), estació de 14,4 m (`SW`) amb andanes a z = 1,1. L'escala té
l'origen a la cota de l'andana. El cotxe té l'origen al carril: poseu-lo a y = 0,4 i a 1,75 m de l'eix.
"""
from bcn_parts import *  # noqa: F401,F403
from bcn_parts import L, P

R, ZS, RISE = 3.7, 1.9, 3.1           # túnel: mig ample, arrencada i fletxa de la volta
SW, SZ, SRISE = 7.2, 3.1, 2.5         # estació
EDGE, PLAT = 3.15, 1.1                # vora i cota de l'andana
FLOOR, RAILTOP = 0.2, 0.4
CONC, PALEC, TILE, TILEB, TILEG = "MAT_KcConcreteStained", "MAT_KcConcretePale", "MAT_KcTileCream", "MAT_KcTileBlue", "MAT_KcTileGreen"
GRAN, SOOT, RUST_, WHITE_ = "MAT_KcStoneGranite", "MAT_KcBrickSooty", "MAT_Rust", "MAT_KcSignWhite"
CURVE = 24.0                          # radi de la corba, a l'eix


def B(rows, mat):
    """Caixes per extrems: [(x0, x1, y0, y1, z0, z1)]."""
    return boxes("s", [((a + b) / 2, -(c + d) / 2, (e + g) / 2, b - a, d - c, g - e) for a, b, c, d, e, g in rows], mat)


def S(x0, x1, y0, y1, z0, z1):
    solid((x1 - x0, y1 - y0, z1 - z0), ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2))


def strip(prof, h, nx, mat, shade=30.0):
    """Perfil tancat [(y, z)] estirat en X, amb prou talls per poder-lo corbar."""
    obj = add(loft([[(-h + 2 * h * i / nx, y, z) for y, z in prof] for i in range(nx + 1)], "Tira", mat))
    L._shade(obj, shade)
    return obj


def rect(y0, y1, z0, z1):
    return [(y0, z0), (y1, z0), (y1, z1), (y0, z1)]


def vault(h, r, zs, rise, mat, t=0.30, nx=8, nv=18, amp=0.03, seed=0, shade=50.0):
    """Volta el·líptica amb la cara de dins irregular; a les juntes no es mou, perquè encadeni."""
    rng = Random(seed)
    ph = [rng.uniform(0, tau) for _ in range(3)]

    def fn(u, v):
        a = pi * v
        e = sin(pi * u) ** 0.5 if 0 < u < 1 else 0.0
        d = t / 2 + amp * e * (sin(u * 11 + v * 7 + ph[0]) + 0.7 * sin(u * 5 - v * 17 + ph[1]) + 0.5 * sin(v * 29 + ph[2])) / 2
        return Vector((-h + 2 * h * u, -(r + d) * cos(a), zs + (rise + d) * sin(a)))
    return sheet(fn, nx, nv, t, mat, shade)


def on_vault(a, r, zs, rise, d=0.0):
    """Punt de la volta a l'angle `a` (0 = banda -Y), a `d` metres cap endins."""
    return -(r - d) * cos(a), zs + (rise - d) * sin(a)


def rib(x, w, d, r, zs, rise, mat, n=18):
    """Arc que ressegueix la volta."""
    rows = []
    for i in range(n + 1):
        a = pi * i / n
        (y0, z0), (y1, z1) = on_vault(a, r, zs, rise, -0.03), on_vault(a, r, zs, rise, d)
        rows.append([(x - w / 2, y0, z0), (x + w / 2, y0, z0), (x + w / 2, y1, z1), (x - w / 2, y1, z1)])
    L._shade(add(loft(rows, "Arc", mat)), 40.0)


def scab(rng, h, r, zs, rise, mat, size=0.6, d=0.012, lo=0.12, hi=0.88):
    """Clapa irregular on ha saltat l'acabat de la volta."""
    x, a, n = rng.uniform(-h + size + 0.1, h - size - 0.1), pi * rng.uniform(lo, hi), 11
    pts = []
    for i in range(n):
        q, k = tau * i / n, size * rng.uniform(0.55, 1.0)
        pts.append((x + k * cos(q), a + k * 0.8 * sin(q) / (r * 0.9)))
    rows = []
    for dd in (-0.05, d):
        rows.append([(px, *on_vault(pa, r, zs, rise, dd)) for px, pa in pts])
    add(loft(rows, "Clapa", mat))


def track(h, nx, seed, clean=()):
    """Solera, canal central, travesses i dues vies; `clean`: trams [(x0, x1)] sense carril a la via nord."""
    rng = Random(seed)
    strip([(-R - 0.1, -0.12), (R + 0.1, -0.12), (R + 0.1, FLOOR), (0.42, FLOOR), (0.30, FLOOR - 0.13), (-0.30, FLOOR - 0.13), (-0.42, FLOOR), (-R - 0.1, FLOOR)], h, nx, CONC)
    n = int(round(2 * h / 0.66))
    for y in (-1.75, 1.75):
        rows = []
        for i in range(n):
            if rng.random() < 0.08:
                continue
            x, q = -h + (i + 0.5) * 2 * h / n, rng.uniform(-0.05, 0.05)
            rows.append((x - 0.11, x + 0.11, y - 1.08 + q, y + 1.08 + q, FLOOR - 0.03, FLOOR + 0.07))
        B(rows, "MAT_KcSleeper")
        for q in (-0.72, 0.72):
            c = y + q
            strip([(c - 0.065, 0.262), (c + 0.065, 0.262), (c + 0.065, 0.28), (c + 0.018, 0.295), (c + 0.018, 0.35), (c + 0.034, 0.36), (c + 0.034, RAILTOP), (c - 0.034, RAILTOP), (c - 0.034, 0.36), (c - 0.018, 0.35), (c - 0.018, 0.295), (c - 0.065, 0.28)], h, nx, "MAT_KcRailSteel", 25.0)
    solid((2 * h, 2 * R, 0.32), (0, 0, FLOOR - 0.13))


def litter(rng, h, y0, y1, z, n, mats=(CONC, "MAT_RuinPlaster", SOOT, "MAT_FnPaper")):
    for i in range(n):
        s = rng.uniform(0.07, 0.24)
        add(chunk(rng, (s, s * rng.uniform(0.5, 1), s * 0.5), mats[i % len(mats)], (rng.uniform(-h + 0.2, h - 0.2), rng.uniform(y0, y1), z + s * 0.12)))


def cables(h, side, nx, seed):
    """Tres cables amb penjadors, un tub i una làmpada trencada."""
    rng = Random(seed)
    y = side * (R - 0.10)
    n = max(2, int(h))
    xs = [-h + 2 * h * (i + 0.5) / n for i in range(n)]
    B([(x - 0.03, x + 0.03, min(y - side * 0.08, side * (R + 0.02)), max(y - side * 0.08, side * (R + 0.02)), 1.45, 2.02) for x in xs], "MAT_KcCastIron")
    for k, (z, m) in enumerate((("1.52", "MAT_KcMetalBlack"), ("1.70", RUST_), ("1.88", "MAT_KcMetalBlack"))):
        z = float(z)
        pts = []
        for i in range(nx * 2 + 1):
            u = i / (nx * 2)
            sag = 0.05 * sin(u * 2 * n * pi / 2) ** 2 * sin(pi * u)
            pts.append((-h + 2 * h * u, y - side * 0.05, z - sag))
        add(tube(pts, 0.022, m, 1, 5))
    x = xs[0] + 0.5
    B([(x - 0.14, x + 0.14, min(side * (R + 0.02), y - side * 0.10), max(side * (R + 0.02), y - side * 0.10), 2.22, 2.40)], "MAT_KcCastIron")
    ball(0.09, (x, y - side * 0.15, 2.31), "MAT_GlassDirty", segs=8)
    if rng.random() < 2:
        strip([(y - side * 0.02 + a, 2.12 + b) for a, b in ((-0.05, -0.05), (0.05, -0.05), (0.05, 0.05), (-0.05, 0.05))], h, nx, RUST_)


def side_wall(h, side, nx, holes=(), collide=True):
    """Paret del túnel amb sòcol fosc; `holes`: [(x, ample, alt)] arran de terra."""
    y0, y1 = sorted((side * R, side * (R + 0.35)))
    s0, s1 = sorted((side * (R - 0.025), side * (R + 0.05)))
    cuts = [-h]
    for x, w, _ in holes:
        cuts += [x - w / 2, x + w / 2]
    cuts.append(h)
    if not holes:
        strip(rect(y0, y1, -0.12, ZS + 0.02), h, nx, CONC)
        strip(rect(s0, s1, 0.1, 1.05), h, nx, SOOT)
        strip(rect(*sorted((side * (R - 0.05), side * (R + 0.05))), 1.05, 1.13), h, nx, GRAN)
    for a, b in zip(cuts[::2], cuts[1::2]):
        if holes:
            B([(a, b, y0, y1, -0.12, ZS + 0.02)], CONC)
            B([(a, b, s0, s1, 0.1, 1.05)], SOOT)
            B([(a, b, *sorted((side * (R - 0.05), side * (R + 0.05))), 1.05, 1.13)], GRAN)
        if collide:
            S(a, b, y0, y1, -0.1, 3.6)
    for x, w, k in holes:
        B([(x - w / 2, x + w / 2, y0, y1, k, ZS + 0.6)], CONC)
        B([(x + s * w / 2 - 0.07, x + s * w / 2 + 0.07, *sorted((side * (R - 0.04), side * (R + 0.38))), 0.1, k + 0.1) for s in (-1, 1)] + [(x - w / 2 - 0.07, x + w / 2 + 0.07, *sorted((side * (R - 0.04), side * (R + 0.38))), k, k + 0.16)], GRAN)
        S(x - w / 2, x + w / 2, y0, y1, k, 3.6)


def bend(radius):
    """Corba tot el que hi ha modelat: l'eix X passa a ser un arc amb el centre a +Y."""
    bpy.context.view_layer.update()
    for obj in P:
        if obj.data.users > 1:
            obj.data = obj.data.copy()
        m = obj.matrix_world.copy()
        for v in obj.data.vertices:
            p = m @ v.co
            q, k = p.x / radius, radius - p.y
            v.co = Vector((k * sin(q), radius - k * cos(q), p.z))
        obj.matrix_world = Matrix.Identity(4)


def tunnel(h, seed, nx=8, holes_s=(), holes_n=(), scabs=5, junk=10):
    rng = Random(seed)
    track(h, nx, seed)
    side_wall(h, -1, nx, holes_s)
    side_wall(h, 1, nx, holes_n)
    vault(h, R, ZS, RISE, CONC, nx=nx * 2, seed=seed, amp=0.05)
    solid((2 * h, 2 * R, 0.3), (0, 0, ZS + RISE + 0.15))
    for x in ((-h + 0.2, h * 0.02) if h > 3.5 else (-h + 0.2,)):
        rib(x, 0.36, 0.07, R, ZS, RISE, SOOT)
    for _ in range(scabs):
        scab(rng, h, R, ZS, RISE, rng.choice((SOOT, "MAT_RuinBrick", SOOT)), rng.uniform(0.35, 0.8), 0.035)
    for side, holes in ((-1, holes_s), (1, holes_n)):
        if not holes:
            cables(h, side, nx, seed + side)
    litter(rng, h, -R + 0.2, R - 0.2, FLOOR, junk)
    # Regalims de calç que pengen de la volta
    for i in range(5):
        x, a = rng.uniform(-h + 0.4, h - 0.4), pi * rng.uniform(0.3, 0.7)
        y, z = on_vault(a, R, ZS, RISE)
        k = rng.uniform(0.12, 0.45)
        add(loft([[(x + q * cos(tau * j / 5), y + q * sin(tau * j / 5), z + 0.04 - k * t) for j in range(5)] for q, t in ((0.05, 0), (0.022, 0.4), (0.005, 1.0))], "Estalactita", "MAT_KcSaltCrust"))


@asset("BCN_VagoMetro", "Cotxe de metro abandonat", "vehicle", "barcelona", budget=22000)
def vago():
    """12 × 2,5 m, del 1924: s'hi pot entrar per la porta del mig de cada banda (arran d'una andana de 1,1 m) o pel testero trencat de -X, pujant per la runa. Origen al carril."""
    X, W, Z0, ZW, ZR = 6.0, 1.25, 0.75, 2.45, 2.95
    rng = Random(24)
    # Bastidor, baixos i rodes
    B([(-X, X, -W, W, Z0 - 0.14, Z0 - 0.02)], "MAT_KcMetalBlack")
    B([(-X, X, -W + 0.03, W - 0.03, Z0 - 0.03, Z0)], "MAT_KcPlanksGrey")
    B([(-X, X, s * 0.85 - 0.06, s * 0.85 + 0.06, Z0 - 0.36, Z0 - 0.13) for s in (-1, 1)] + [(-1.7, -0.3, -0.9, -0.2, 0.22, Z0 - 0.13), (0.4, 1.5, 0.1, 0.95, 0.25, Z0 - 0.13)], RUST_)
    for bx_ in (-4.1, 4.1):
        for wx in (bx_ - 0.85, bx_ + 0.85):
            for s in (-1, 1):
                with group((wx, s * 0.72, 0.36), (pi / 2, 0, 0)):
                    turn([(0, -0.05), (0.36, -0.05), (0.40, -0.02), (0.40, 0.0), (0.36, 0.02), (0.36, 0.05), (0, 0.05)] if s > 0 else [(0, -0.05), (0.36, -0.05), (0.36, -0.02), (0.40, 0.0), (0.40, 0.02), (0.36, 0.05), (0, 0.05)], "MAT_KcRailSteel", (0, 0, 0), segs=18, angle=30)
            B([(wx - 0.05, wx + 0.05, -0.72, 0.72, 0.31, 0.41)], RUST_)
        B([(bx_ - 1.25, bx_ + 1.25, s * 0.92 - 0.05, s * 0.92 + 0.05, 0.28, 0.50) for s in (-1, 1)], "MAT_KcCastIron")
    # Costats: tres portes i finestres; la porta del mig és oberta
    doors, wins = (-4.0, 0.0, 4.0), (-5.35, -2.65, -1.35, 1.35, 2.65, 5.35)
    for face, s in (("s", -1), ("n", 1)):
        k = 1 if face == "s" else 1
        holes = [rect_hole(d, Z0, 1.24, 1.98) for d in doors] + [rect_hole(w, 1.58, 1.0, 0.80) for w in wins]
        lower = add(wall(face, -X, X, Z0 - 0.10, 1.46, W - 0.07, W, "MAT_KcMetalRed", [rect_hole(d, Z0, 1.24, 0.71) for d in doors], None, 0.0))
        add(wall(face, -X, X, 1.46, ZW + 0.35, W - 0.07, W, "MAT_KcMetalCream", [rect_hole(d, 1.46, 1.24, 1.27) for d in doors] + [rect_hole(w, 1.58, 1.0, 0.80) for w in wins], None, 0.0))
        B([(a, b, s * W - 0.02, s * W + 0.02, 1.44, 1.50) for a, b in ((-X, -4.62), (-3.38, -0.62), (0.62, 3.38), (4.62, X))], BRASS)
        for i, w in enumerate(wins):
            B([(w - 0.50, w - 0.45, s * W - 0.05, s * W + 0.015, 1.58, 2.38), (w + 0.45, w + 0.50, s * W - 0.05, s * W + 0.015, 1.58, 2.38), (w - 0.5, w + 0.5, s * W - 0.05, s * W + 0.015, 2.33, 2.38), (w - 0.5, w + 0.5, s * W - 0.05, s * W + 0.015, 1.58, 1.63)], "MAT_KcVarnishedWood")
            if (i + (s > 0)) % 3 == 0:
                B([(w - 0.46, w + 0.46, s * (W - 0.03) - 0.006, s * (W - 0.03) + 0.006, 1.62, 2.34)], "MAT_GlassDirty")
            elif (i + (s > 0)) % 3 == 1:
                add(flat(face, [(w - 0.46, 1.62), (w + 0.46, 1.62), (w + 0.46, 1.84), (w + 0.18, 1.72), (w - 0.05, 1.95), (w - 0.24, 1.76), (w - 0.46, 2.1)], W - 0.036, W - 0.026, "MAT_GlassDirty", "Vidre"))
            else:
                B([(w - 0.6, w + 0.58, s * (W + 0.02) - 0.02, s * (W + 0.02) + 0.02, 1.66 + 0.24 * j, 1.86 + 0.24 * j) for j in range(3)], "MAT_KcPlanksGrey")
        for j, d in enumerate(doors):
            wide = 0.0 if d else 0.60
            for q in (-1, 1):
                c = d + q * (0.31 + wide)
                yy = s * (W - 0.035 if d else W - 0.10)
                B([(c - 0.30, c + 0.30, yy - 0.02, yy + 0.02, Z0, 1.55), (c - 0.30, c + 0.30, yy - 0.02, yy + 0.02, 2.45, 2.72), (c - 0.30, c - 0.22, yy - 0.02, yy + 0.02, 1.55, 2.45), (c + 0.22, c + 0.30, yy - 0.02, yy + 0.02, 1.55, 2.45)], "MAT_KcMetalRed")
                if d:
                    B([(c - 0.23, c + 0.23, yy - 0.006, yy + 0.006, 1.54, 2.46)], "MAT_GlassDirty")
        for a, b in ((-X, -0.62), (0.62, X)):
            S(a, b, *sorted((s * (W - 0.08), s * W)), Z0 - 0.1, ZW + 0.35)
    # Sostre corbat, amb llanternó i ventiladors
    def roof(u, v):
        a = pi * v
        return Vector((-X - 0.1 + (2 * X + 0.2) * u, -(W + 0.06) * cos(a), 2.74 + 0.38 * sin(a) + 0.02 * sin(u * 31) * sin(a)))
    sheet(roof, 14, 12, 0.04, RUST_, 40.0)
    B([(-X + 0.1, X - 0.1, -W + 0.05, W - 0.05, 2.70, 2.73)], "MAT_KcMetalCream")
    B([(-4.6 + 2.3 * i - 0.25, -4.6 + 2.3 * i + 0.25, -0.2, 0.2, 3.08, 3.24) for i in range(5)], "MAT_KcMetalGrey")
    solid((2 * X, 2 * W, 0.4), (0, 0, 2.93))
    solid((2 * X, 2 * W, 0.6), (0, 0, Z0 - 0.3))
    # Testero de +X: cabina amb tres finestres, far i número
    B([(X - 0.07, X, -W, W, Z0 - 0.1, 1.55)], "MAT_KcMetalRed")
    B([(X - 0.07, X, a, b, 1.55, 2.8) for a, b in ((-W, -1.10), (-0.44, -0.34), (0.34, 0.44), (1.10, W))] + [(X - 0.07, X, -W, W, 2.38, 2.8)], "MAT_KcMetalCream")
    B([(X - 0.05, X - 0.035, -1.1, -0.44, 1.55, 2.38), (X - 0.05, X - 0.035, 0.44, 1.1, 1.55, 2.38)], "MAT_GlassDirty")
    with group((X + 0.01, 0, 1.15), (0, pi / 2, 0)):
        turn([(0, 0), (0.17, 0), (0.17, 0.10), (0.14, 0.12), (0, 0.10)], "MAT_KcCastIron", (0, 0, 0), segs=14)
    text("GRAN METRO", (X + 0.012, 0, 2.50), 0.17, "MAT_KcSignRed", 0.02, (pi / 2, 0, pi / 2), res=1)
    text("24", (X + 0.012, 0.85, 1.10), 0.20, WHITE_, 0.02, (pi / 2, 0, pi / 2), res=1)
    B([(X, X + 0.28, s * 0.8 - 0.06, s * 0.8 + 0.06, 0.60, 0.72) for s in (-1, 1)] + [(X + 0.24, X + 0.30, s * 0.8 - 0.18, s * 0.8 + 0.18, 0.50, 0.82) for s in (-1, 1)], "MAT_KcCastIron")
    S(X - 0.1, X + 0.3, -W, W, 0.4, 2.8)
    B([(3.55 + 1.2, 3.55 + 1.25, 0.35, W - 0.05, Z0, 2.7)], "MAT_KcVarnishedWood")
    # Testero de -X arrencat, amb la runa que fa de graons
    B([(-X, -X + 0.07, s * 1.0 - 0.25 if s > 0 else -W, W if s > 0 else -0.75, Z0 - 0.1, 2.75) for s in (-1, 1)], "MAT_KcMetalRed")
    for s in (-1, 1):
        S(-X, -X + 0.08, *sorted((s * 0.75, s * W)), Z0 - 0.1, 2.75)
    with group((-X - 0.95, 1.05, 0.62), (1.35, 0.1, 1.2)):
        add(L.box((0.75, 0.06, 1.9), (0, 0, 0), mat_name="MAT_KcMetalRed", bevel=0.0))
    for i in range(4):
        z1 = Z0 - 0.18 * (i + 1) + 0.02
        x1, x0 = -X - 0.36 * i, -X - 0.36 * (i + 1)
        B([(x0, x1, -0.72 + 0.05 * (i % 2), 0.70 - 0.04 * i, -0.18, z1)], ("MAT_KcPlanksGrey", CONC, "MAT_KcPlanks", CONC)[i])
        S(x0, x1, -0.72, 0.70, -0.18, z1)
    # Interior: bancs de llistons, barres, corretges i trossos
    for s in (-1, 1):
        for a, b in ((-3.25, -0.95), (0.95, 3.25)):
            y0, y1 = sorted((s * 0.72, s * (W - 0.09)))
            B([(a, b, y0 + 0.02 + 0.105 * j, y0 + 0.10 + 0.105 * j, Z0 + 0.42, Z0 + 0.45) for j in range(4)], "MAT_KcVarnishedWood")
            B([(a, b, *sorted((s * (W - 0.12), s * (W - 0.085))), Z0 + 0.52 + 0.11 * j, Z0 + 0.60 + 0.11 * j) for j in range(2)], "MAT_KcVarnishedWood")
            B([(x - 0.03, x + 0.03, y0 + 0.03, y1, Z0, Z0 + 0.42) for x in (a + 0.12, (a + b) / 2, b - 0.12)], "MAT_KcCastIron")
            S(a, b, y0, y1, Z0, Z0 + 0.45)
        pipe([(-5.2, s * 0.55, 2.42), (3.4, s * 0.55, 2.42)], 0.018, BRASS, 0.0, 6)
        for x in (-4.6, -3.3, -0.75, 0.75, 3.3):
            pipe([(x, s * 0.62, Z0), (x, s * 0.62, 2.71)], 0.018, BRASS, 0.0, 6)
        B([(x - 0.012, x + 0.012, s * 0.55 - 0.012, s * 0.55 + 0.012, 2.40, 2.72) for x in (-5.1, -1.0, 3.3)], BRASS)
        for i in range(9):
            if rng.random() < 0.65:
                x = -4.9 + 0.95 * i
                B([(x - 0.012, x + 0.012, s * 0.55 - 0.012, s * 0.55 + 0.012, 2.20, 2.42), (x - 0.07, x + 0.07, s * 0.55 - 0.014, s * 0.55 + 0.014, 2.15, 2.20)], "MAT_KcCastIron")
    for x in (-4.4, -1.5, 1.5):
        turn([(0, 0), (0.12, 0.02), (0.15, 0.09), (0.06, 0.12), (0, 0.12)], "MAT_GlassDirty", (x, 0, 2.60), segs=10)
    for i in range(26):
        s_ = rng.uniform(0.06, 0.2)
        add(chunk(rng, (s_, s_ * 0.8, s_ * 0.4), ("MAT_FnPaper", "MAT_KcDryLeaf", "MAT_KcPlanksGrey")[i % 3], (rng.uniform(-5.6, 4.5), rng.uniform(-0.62, 0.62), Z0 + 0.02)))
    anchor("npc", (0, 0, Z0))


@asset("BCN_TunelMetro", "Túnel de metro de via doble", "infra", "barcelona", budget=15000)
def tunel():
    """8 m de llarg i 7,4 de llum: s'encadena en X. Girat 180° no es veu repetit."""
    tunnel(4.0, 7)
    B([(1.6, 2.5, -R - 0.02, -R + 0.05, 1.18, 1.42)], WHITE_)
    text("VIA 2", (2.05, -R + 0.055, 1.22), 0.15, "MAT_KcMetalBlack", 0.012, (pi / 2, 0, pi), res=1)


@asset("BCN_TunelCorba", "Túnel de metro, tram de corba", "infra", "barcelona", budget=15000)
def tunel_corba():
    """15° d'una corba de 24 m de radi a l'eix, amb el centre a l'esquena: amb `RODES`, 24 peces fan el cercle i la primera junta va a ±7,5°."""
    h = CURVE * radians(15) / 2
    tunnel(h, 19, nx=8, scabs=4, junk=8)
    bend(CURVE)


@asset("BCN_TunelNinxol", "Túnel de metro amb cambra de manteniment", "infra", "barcelona", budget=17000)
def tunel_ninxol():
    """8 m de túnel amb una cambra de 5 × 3,2 m darrere la paret del davant, amb porta d'1,3 m."""
    tunnel(4.0, 31, holes_s=[(-1.2, 1.3, 2.25)])
    room(-2.6, 2.6, 3.2)
    B([(1.6, 2.5, -R - 0.34, -R - 0.30, 1.0, 1.9)], "MAT_KcMetalGrey")
    # Quadre elèctric, prestatge i porta caiguda
    y = -R - 0.35 - 3.2
    B([(0.3, 1.5, y, y + 0.28, 0.9, 2.2)], "MAT_KcMetalGreen")
    B([(0.4 + 0.27 * i, 0.6 + 0.27 * i, y + 0.27, y + 0.32, 1.7, 2.0) for i in range(4)], "MAT_KcMetalBlack")
    B([(-2.55, -1.2, y, y + 0.45, 0.7 + 0.6 * k, 0.74 + 0.6 * k) for k in range(3)], "MAT_KcPlanksGrey")
    B([(x - 0.03, x + 0.03, y + 0.02 + q, y + 0.08 + q, FLOOR, 2.0) for x in (-2.5, -1.25) for q in (0, 0.35)], RUST_)
    S(-2.6, -1.2, y, y + 0.45, FLOOR, 2.0)
    text("PERILL · PELIGRO", (0.9, y + 0.29, 1.28), 0.10, "MAT_KcSignRed", 0.012, (pi / 2, 0, pi), res=1)


def room(x0, x1, depth, seed=3):
    """Cambra darrere la paret de -Y: terra, tres parets i sostre."""
    y1, y0, z1 = -R - 0.35, -R - 0.35 - depth, 2.75
    B([(x0 - 0.3, x1 + 0.3, y0 - 0.3, y1 + 0.36, -0.12, FLOOR - 0.004)], PALEC)
    B([(x0 - 0.3, x1 + 0.3, y0 - 0.3, y0, -0.1, z1), (x0 - 0.3, x0, y0, y1 + 0.02, -0.1, z1), (x1, x1 + 0.3, y0, y1 + 0.02, -0.1, z1)], "MAT_KcBrickIndustrial")
    B([(x0 - 0.3, x1 + 0.3, y0 - 0.3, y1 + 0.02, z1 - 0.01, z1 + 0.25)], CONC)
    B([(x0, x1, y1 - 0.03, y1 + 0.03, 1.95, z1)], CONC)
    S(x0 - 0.3, x1 + 0.3, y0 - 0.3, y1 + 0.35, -0.1, FLOOR)
    S(x0 - 0.3, x1 + 0.3, y0 - 0.3, y0, FLOOR, z1)
    S(x0 - 0.3, x0, y0, y1, FLOOR, z1)
    S(x1, x1 + 0.3, y0, y1, FLOOR, z1)
    S(x0 - 0.3, x1 + 0.3, y0 - 0.3, y1, z1, z1 + 0.25)
    rng = Random(seed)
    for _ in range(12):
        s = rng.uniform(0.08, 0.25)
        add(chunk(rng, (s, s, s * 0.5), CONC, (rng.uniform(x0 + 0.2, x1 - 0.2), rng.uniform(y0 + 0.2, y1 - 0.2), FLOOR + 0.02)))


def plug(x0, x1, height, seed, n):
    """Esllavissada que omple el túnel d'ample: `height(x, y)` va de 0 a 1 (tocant la volta). Terra, blocs, dovelles i ferros."""
    rng = Random(seed)
    ph = [rng.uniform(0, tau) for _ in range(4)]

    def top(x, y):
        roof = ZS + RISE * max(0.0, 1 - (y / R) ** 2) ** 0.5 + 0.12
        w = x + 0.38 * sin(y * 1.7 + ph[0]) + 0.22 * sin(y * 4.1 + ph[1])
        k = max(0.0, min(1.0, height(w, y)))
        bump = 0.20 * sin(x * 3.1 + ph[2]) * sin(y * 2.7 + ph[3]) + 0.10 * sin(x * 7.3 + y * 5.9)
        return min(roof, FLOOR - 0.06 + (roof - FLOOR) * k + bump * min(1.0, k * 4) * (1 if k < 0.97 else 0))
    nx, ny = int((x1 - x0) / 0.22), 30
    sheet(lambda u, v: Vector((x0 + (x1 - x0) * u, -R + 2 * R * v, top(x0 + (x1 - x0) * u, -R + 2 * R * v))), nx, ny, 0.05, "MAT_KcEarth", 35.0)
    done = 0
    while done < n:
        x, y = rng.uniform(x0, x1), rng.uniform(-R + 0.25, R - 0.25)
        z = top(x, y)
        if z < FLOOR + 0.02 and rng.random() < 0.7:
            continue
        s_ = rng.choice((0.25, 0.35, 0.5, 0.7, 0.95, 1.35)) * rng.uniform(0.8, 1.2)
        add(chunk(rng, (s_, s_ * rng.uniform(0.55, 1.0), s_ * rng.uniform(0.35, 0.7)), (CONC, SOOT, "MAT_RuinBrick", CONC, PALEC)[done % 5], (x, y, max(z, FLOOR) - s_ * 0.04)))
        done += 1
    for i in range(8):
        x, y = rng.uniform(x0 + 0.3, x1 - 0.3), rng.uniform(-R + 0.6, R - 0.6)
        p_ = Vector((x, y, top(x, y) - 0.2))
        pipe([p_, p_ + Vector((rng.uniform(-0.3, 0.3), rng.uniform(-0.3, 0.3), 0.5)), p_ + Vector((rng.uniform(-0.9, 0.9), rng.uniform(-0.8, 0.8), 0.75))], 0.014, RUST_, 0.0, 4)


@asset("BCN_TunelGaleria", "Túnel de metro esfondrat amb galeria de servei", "infra", "barcelona", budget=20000)
def tunel_galeria():
    """8 m de túnel tapats per la runa; s'hi passa per la galeria de 2 m de darrere la paret del davant, amb una porta a cada banda."""
    tunnel(4.0, 43, holes_s=[(-3.0, 1.3, 2.25), (3.0, 1.3, 2.25)], junk=6)
    room(-3.75, 3.75, 2.1, 9)
    plug(-3.7, 3.7, lambda x, y: 1.0 - (abs(x) - 0.55) / (1.25 + 0.30 * (y + R)), 5, 150)
    S(-1.5, 1.5, -R, R, FLOOR, 5.0)
    S(-1.95, 1.95, -R, R, FLOOR, 1.5)
    y = -R - 0.35
    pipe([(-3.76, y - 2.04, 2.45), (3.76, y - 2.04, 2.45)], 0.07, RUST_, 0.0, 8)
    pipe([(-3.76, y - 2.08, 2.25), (3.76, y - 2.08, 2.25)], 0.035, "MAT_KcMetalBlack", 0.0, 6)


@asset("BCN_TunelEnsorrat", "Final de túnel de metro ensorrat", "infra", "barcelona", budget=20000)
def tunel_ensorrat():
    """8 m de túnel que s'acaben en una esllavissada: obert per -X i tapat per +X."""
    tunnel(4.0, 57, junk=16)
    plug(-1.0, 3.95, lambda x, y: (x + 0.5) / 3.0, 12, 130)
    S(1.6, 4.0, -R, R, FLOOR, 5.0)
    S(0.6, 1.6, -R, R, FLOOR, 1.6)
    S(-0.1, 0.6, -R, R, FLOOR, 0.6)
    B([(3.9, 4.0, -R, R, 0.0, 5.0)], "MAT_KcEarth")


def platform(x0, x1, side, y1=SW):
    """Andana: massís, paviment hidràulic i vora de granit gastada."""
    a, b = sorted((side * EDGE, side * (y1 + 0.02)))
    B([(x0, x1, a, b, -0.1, PLAT - 0.05)], CONC)
    B([(x0, x1, *sorted((side * (EDGE + 0.36), side * (y1 + 0.02))), PLAT - 0.06, PLAT)], "MAT_KcPanot")
    B([(x0, x1, *sorted((side * (EDGE - 0.04), side * (EDGE + 0.36))), PLAT - 0.14, PLAT + 0.012)], GRAN)
    B([(x0, x1, *sorted((side * (EDGE + 0.40), side * (EDGE + 0.50))), PLAT - 0.02, PLAT + 0.008)], "MAT_KcMetalYellow")
    S(x0, x1, a, b, -0.1, PLAT)


def station_wall(h, side, hole=None):
    """Paret de l'estació: rajola crema, cornisa verda, fris de trencadís i marcs d'anunci. `hole`: mig ample del pas."""
    def yy(a, b):
        return sorted((side * a, side * b))
    spans = [(-h, h)] if not hole else [(-h, -hole), (hole, h)]
    top = PLAT + 2.55
    for a, b in spans:
        B([(a, b, *yy(SW, SW + 0.35), -0.1, SZ + 0.02)], CONC)
        B([(a, b, *yy(SW - 0.03, SW + 0.02), PLAT, 2.62)], TILE)
        B([(a, b, *yy(SW - 0.05, SW + 0.02), PLAT, PLAT + 0.22)], TILEG)
        B([(a, b, *yy(SW - 0.06, SW + 0.02), 2.62, 2.70), (a, b, *yy(SW - 0.10, SW + 0.02), 3.02, 3.14)], TILEG)
        S(a, b, *yy(SW, SW + 0.35), -0.1, SZ + 0.6)
    B([(-h, h, *yy(SW - 0.045, SW + 0.02), 2.70, 3.02)] if not hole else [(-h, -hole, *yy(SW - 0.045, SW + 0.02), 2.70, 3.02), (hole, h, *yy(SW - 0.045, SW + 0.02), 2.70, 3.02)], TREN)
    if hole:
        # Llinda i brancals del pas, de trencadís
        B([(-hole, hole, *yy(SW, SW + 0.35), top, SZ + 0.6)], CONC)
        B([(s * (hole + 0.09) - 0.11, s * (hole + 0.09) + 0.11, *yy(SW - 0.10, SW + 0.36), PLAT, top + 0.16) for s in (-1, 1)] + [(-hole - 0.2, hole + 0.2, *yy(SW - 0.10, SW + 0.36), top, top + 0.2)], TREN)
        S(-hole, hole, *yy(SW, SW + 0.35), top, SZ + 0.6)


def station(h, seed, access=False):
    rng = Random(seed)
    track(h, 4, seed)
    # El tros de solera sota les andanes no es veu; la volta sí
    vault(h, SW, SZ, SRISE, TILE, t=0.3, nx=8, nv=26, amp=0.012, seed=seed)
    solid((2 * h, 2 * SW, 0.4), (0, 0, SZ + SRISE + 0.15))
    for s in (-1, 1):
        platform(-h, h, s)
        station_wall(h, s, 1.5 if access and s > 0 else None)
    for x in (-h + 0.25,):
        rib(x, 0.5, 0.10, SW, SZ, SRISE, TILEG, 26)
        rib(x, 0.16, 0.13, SW, SZ, SRISE, TREN, 26)
        for s in (-1, 1):
            B([(x - 0.25, x + 0.25, *sorted((s * (SW - 0.10), s * (SW + 0.02))), PLAT, SZ + 0.02)], TILEG)
            B([(x - 0.08, x + 0.08, *sorted((s * (SW - 0.13), s * (SW + 0.02))), PLAT + 0.22, 2.62)], TREN)
    for _ in range(9):
        scab(rng, h, SW, SZ, SRISE, rng.choice((CONC, SOOT, CONC, "MAT_KcSaltCrust")), rng.uniform(0.35, 1.0), 0.03, 0.06, 0.94)
    # Bancs de rajola, anuncis i fanals de ferro
    for s in (-1, 1):
        if access and s > 0:
            continue
        face = "n" if s > 0 else "s"
        q = 1.7
        B([(q - 0.9, q + 0.9, *sorted((s * (SW - 0.52), s * (SW - 0.02))), PLAT, PLAT + 0.40)], TILEB)
        B([(q - 0.95, q + 0.95, *sorted((s * (SW - 0.56), s * (SW - 0.02))), PLAT + 0.40, PLAT + 0.46)], GRAN)
        S(q - 0.95, q + 0.95, *sorted((s * (SW - 0.56), s * SW)), PLAT, PLAT + 0.46)
        for c in (-1.5,):
            B([(c - 0.75, c + 0.75, *sorted((s * (SW - 0.07), s * (SW + 0.0))), 1.45, 2.52)], TILEG)
            B([(c - 0.66, c + 0.66, *sorted((s * (SW - 0.08), s * (SW + 0.0))), 1.54, 2.43)], "MAT_ShelterPoster")
        for i in range(7):
            sz = rng.uniform(0.06, 0.16)
            add(chunk(rng, (sz, sz, 0.03), TILE, (rng.uniform(-h + 0.4, h - 0.4), s * rng.uniform(SW - 0.7, SW - 0.12), PLAT + 0.012)))
    for s in (-1, 1):
        a = pi * (0.5 - s * 0.24)
        y, z = on_vault(a, SW, SZ, SRISE)
        pipe([(0, y, z + 0.05), (0, y, z - 0.75)], 0.018, FERRO, 0.0, 6)
        pipe([(0, y, z - 0.72), (0.16, y, z - 0.62), (0.24, y, z - 0.80)], 0.012, FERRO, 0.05, 5)
        pipe([(0, y, z - 0.72), (-0.16, y, z - 0.62), (-0.24, y, z - 0.80)], 0.012, FERRO, 0.05, 5)
        turn([(0.05, 0.22), (0.13, 0.18), (0.17, 0.05), (0.13, -0.08), (0, -0.13)], "MAT_GlassDirty", (0, y, z - 0.98), segs=12)
        turn([(0, 0.05), (0.09, 0.02), (0.14, -0.02), (0, -0.03)], FERRO, (0, y, z - 0.76), segs=12)
    litter(rng, h, -EDGE + 0.15, EDGE - 0.15, FLOOR, 8)
    litter(rng, h, EDGE + 0.6, SW - 0.7, PLAT, 5)
    litter(rng, h, -SW + 0.7, -EDGE - 0.6, PLAT, 5)


@asset("BCN_AndanaMetro", "Estació de metro modernista, mòdul", "infra", "barcelona", budget=20000)
def andana():
    """8 m d'estació amb dues vies i dues andanes a 1,1 m; s'encadena en X i es tanca amb `BCN_TestaAndana`."""
    station(4.0, 71)


@asset("BCN_AndanaAcces", "Estació de metro modernista, mòdul amb sortida", "infra", "barcelona", budget=20000)
def andana_acces():
    """Com `BCN_AndanaMetro`, amb un pas de 3 m a la paret del darrere (+Y): hi encaixa `BCN_EscalaMetro` a 7,55 m de l'eix i a la cota de l'andana."""
    station(4.0, 83, True)
    y, z = SW - 0.10, PLAT + 2.95
    B([(-1.35, 1.35, y - 0.34, y - 0.24, z, z + 0.42)], "MAT_KcSignRed")
    B([(x - 0.02, x + 0.02, y - 0.30, y + 0.15, z + 0.40, z + 0.44) for x in (-1.1, 1.1)], FERRO)
    text("SORTIDA · SALIDA", (0, y - 0.345, z + 0.12), 0.18, WHITE_, 0.015, res=1)


@asset("BCN_TestaAndana", "Testera d'estació de metro", "infra", "barcelona", budget=18000)
def testa():
    """3 m: tanca l'estació per -X amb la boca del túnel, i baixa de les dues andanes a la via amb graons."""
    h = 1.5
    track(h, 2, 5)
    vault(h, SW, SZ, SRISE, TILE, nx=3, nv=26, amp=0.0)
    solid((2 * h, 2 * SW, 0.4), (0, 0, SZ + SRISE + 0.15))
    # Mur de la testera: cinta entre la boca del túnel i la secció de l'estació
    n = 22

    def inner(t):
        if t < 0.12:
            return -R, 0.1 + (ZS - 0.1) * t / 0.12
        if t > 0.88:
            return R, 0.1 + (ZS - 0.1) * (1 - t) / 0.12
        return on_vault(pi * (t - 0.12) / 0.76, R, ZS, RISE)

    def outer(t, d=0.12):
        if t < 0.12:
            return -SW - d, 0.1 + (SZ - 0.1) * t / 0.12
        if t > 0.88:
            return SW + d, 0.1 + (SZ - 0.1) * (1 - t) / 0.12
        return on_vault(pi * (t - 0.12) / 0.76, SW, SZ, SRISE, -d)
    ts = sorted([i / n for i in range(n + 1)] + [0.12, 0.88])
    for x0, x1, m, q in ((-1.5, -1.12, CONC, 0.0), (-1.2, -1.09, TILE, 0.30)):
        rows = []
        for t in ts:
            (a, b), (c, d) = inner(t), outer(t)
            a, b = a + (c - a) * q * 0.28, b + (d - b) * q
            rows.append([(x0, a, b), (x1, a, b), (x1, c, d), (x0, c, d)])
        L._shade(add(loft(rows, "Testera", m)), 30.0)
    rows = []
    for t in ts:
        a, b = inner(t)
        k = 0.30
        l = max(0.01, ((a) ** 2 + (b - ZS) ** 2) ** 0.5)
        na, nb = (a / l, (b - ZS) / l) if 0.12 < t < 0.88 else ((-1 if t < 0.5 else 1), 0)
        rows.append([(-1.3, a, b), (-1.03, a, b), (-1.03, a + na * k, b + nb * k), (-1.3, a + na * k, b + nb * k)])
    L._shade(add(loft(rows, "Boca", TREN)), 40.0)
    for s in (-1, 1):
        S(-1.5, -1.05, *sorted((s * R, s * (SW + 0.3))), 0.0, 5.6)
        # Paret lateral, terra baix, graons i racó d'andana
        B([(-h, h, *sorted((s * SW, s * (SW + 0.35))), -0.1, SZ + 0.02)], CONC)
        B([(-1.1, h, *sorted((s * (SW - 0.03), s * (SW + 0.02))), PLAT, 2.62)], TILE)
        B([(-1.1, h, *sorted((s * (SW - 0.06), s * (SW + 0.02))), 2.62, 3.12)], TILEG)
        S(-h, h, *sorted((s * SW, s * (SW + 0.35))), -0.1, SZ + 0.6)
        B([(-1.12, 0.12, *sorted((s * R, s * 5.05)), -0.1, FLOOR - 0.004)], PALEC)
        S(-1.12, 0.12, *sorted((s * EDGE, s * 5.0)), -0.1, FLOOR)
        for i in range(5):
            x0 = 0.1 + 0.28 * i
            z = FLOOR + 0.18 * (i + 1)
            B([(x0, 1.5, *sorted((s * EDGE, s * 5.02)), z - 0.2, z)], GRAN)
            B([(x0 - 0.012, x0 + 0.05, *sorted((s * (EDGE + 0.05), s * 4.98)), z - 0.03, z + 0.006)], "MAT_KcMetalBlack")
            S(x0, 1.5, *sorted((s * EDGE, s * 5.0)), z - 0.2, z)
        B([(-1.12, h, *sorted((s * 5.0, s * (SW + 0.02))), -0.1, PLAT - 0.004)], TILE)
        B([(-1.12, h, *sorted((s * 5.03, s * (SW + 0.02))), PLAT - 0.06, PLAT)], "MAT_KcPanot")
        S(-1.12, h, *sorted((s * 5.0, s * SW)), -0.1, PLAT)
        bars([[(-1.0, s * 5.08, PLAT + 0.95), (1.45, s * 5.08, PLAT + 0.95)], [(-1.0, s * 5.08, PLAT + 0.5), (1.45, s * 5.08, PLAT + 0.5)]] + [[(x, s * 5.08, PLAT - 0.02), (x, s * 5.08, PLAT + 0.97)] for x in (-0.98, 0.2, 1.43)], 0.045, FERRO)
        S(-1.12, h, *sorted((s * 5.05, s * 5.11)), PLAT, PLAT + 0.95)
        # Porta de servei condemnada
        B([(-1.10, -1.02, *sorted((s * 5.6, s * 6.5)), PLAT, PLAT + 2.05)], "MAT_KcMetalGreen")
        B([(-1.03, -0.99, *sorted((s * 5.5, s * 6.6)), PLAT + 0.5 + 0.5 * k, PLAT + 0.68 + 0.5 * k) for k in range(3)], "MAT_KcPlanksGrey")


@asset("BCN_EscalaMetro", "Escala de sortida del metro", "infra", "barcelona", budget=16000)
def escala():
    """3 m d'ample i 10,2 de llarg cap enrere (+Y): setze graons pugen 2,56 m fins al replà de les portes de vagó de `BCN_EntradaMetro`. Origen a la cota de l'andana, a la cara de fora de la paret."""
    W, Y1, n, rise, run, y0 = 1.5, 10.2, 16, 0.16, 0.28, 1.3
    top, yt = n * rise, y0 + n * run
    B([(-W, W, -0.36, y0 + 0.02, -0.30, -0.002)], "MAT_KcPanot")
    S(-W, W, -0.36, y0, -0.3, 0.0)
    rows, nose = [], []
    for i in range(n):
        y, z = y0 + run * i, rise * (i + 1)
        rows.append((-W, W, y, y + run + 0.02, z - 0.42, z))
        nose.append((-W + 0.05, W - 0.05, y - 0.012, y + 0.05, z - 0.03, z + 0.005))
        S(-W, W, y, y + run, z - 0.42, z)
    B(rows, GRAN)
    B(nose, "MAT_KcMetalBlack")
    B([(-W, W, yt, Y1, top - 0.3, top - 0.002)], "MAT_KcPanot")
    S(-W, W, yt, Y1, top - 0.3, top)
    # Parets i sostre que segueixen el pendent
    prof = [(-0.36, -0.30, 2.62), (y0, -0.30, 2.62), (yt, top - 0.45, top + 2.62), (Y1, top - 0.45, top + 2.62)]
    for s in (-1, 1):
        for d0, d1, z0, z1, m in ((0.0, 0.3, 0.0, 0.0, CONC), (-0.03, 0.05, 0.25, -0.25, TILE), (-0.045, 0.04, 1.42, None, TILEB)):
            rows = []
            for y, lo, hi in prof:
                base_ = lo + 0.30
                a = lo if m == CONC else base_ - 0.06 if m == TILE else base_ + 1.42
                b = hi + 0.05 if m == CONC else hi if m == TILE else base_ + 1.62
                rows.append([(s * (W + d0), y, a), (s * (W + d1), y, a), (s * (W + d1), y, b), (s * (W + d0), y, b)])
            L._shade(add(loft(rows, "Paret", m)), 20.0)
        bars([[(s * (W - 0.07), 0.2, 0.92), (s * (W - 0.07), y0, 0.95), (s * (W - 0.07), yt, top + 0.95), (s * (W - 0.07), Y1 - 0.4, top + 0.95)]], 0.05, BRASS)
        S(*sorted((s * W, s * (W + 0.3))), -0.36, Y1, -0.3, top + 2.7)
    add(loft([[(-W - 0.3, y, hi), (W + 0.3, y, hi), (W + 0.3, y, hi + 0.25), (-W - 0.3, y, hi + 0.25)] for y, lo, hi in prof], "Sostre", CONC))
    S(-W, W, -0.36, y0, 2.62, 2.9)
    S(-W, W, yt, Y1, top + 2.62, top + 2.9)
    # Portes de vagó, com les de dalt, amb un rètol
    B([(-W, W, Y1, Y1 + 0.3, top - 0.3, top + 2.8)], CONC)
    S(-W, W, Y1, Y1 + 0.3, top - 0.3, top + 2.8)
    B([(-W, W, Y1 - 0.03, Y1 + 0.02, top, top + 2.62)], TILE)
    y = Y1 - 0.09
    for s in (-1, 1):
        a, b = sorted((s * 0.02, s * 0.82))
        B([(a, b, y - 0.03, y + 0.04, top + 0.02, top + 2.08)], "MAT_KcMetalRed")
        B([(a + 0.15, b - 0.15, y - 0.045, y, top + 1.12, top + 1.92)], "MAT_KcGlassFrost")
        B([(s * 0.90 - 0.05, s * 0.90 + 0.05, y - 0.06, y + 0.06, top, top + 2.2)], FERRO)
        B([(s * 0.10 - 0.02, s * 0.10 + 0.02, y - 0.09, y - 0.02, top + 0.8, top + 1.2)], BRASS)
    B([(-0.95, 0.95, y - 0.06, y + 0.06, top + 2.1, top + 2.22)], FERRO)
    B([(-0.7, 0.7, y - 0.03, y + 0.06, top + 2.28, top + 2.54)], "MAT_KcSignRed")
    text("CARRER · CALLE", (0, y - 0.035, top + 2.34), 0.13, WHITE_, 0.012, res=1)
    rng = Random(4)
    for i in range(26):
        s = rng.uniform(0.05, 0.16)
        yy = rng.uniform(0.1, Y1 - 0.5)
        k = 0 if yy < y0 else min(n, int((yy - y0) / run) + 1)
        add(chunk(rng, (s, s, s * 0.4), ("MAT_KcDryLeaf", TILE, "MAT_FnPaper")[i % 3], (rng.choice((-1, 1)) * rng.uniform(0.7, 1.35), yy, k * rise + 0.012)))
    turn([(0, 0), (0.10, 0.02), (0.13, 0.09), (0.05, 0.12), (0, 0.12)], "MAT_LampWarm", (0, Y1 - 1.6, top + 2.51), segs=10)
    anchor("light", (0, Y1 - 1.6, top + 2.3))


def nameplate(words):
    """Rètol d'estació: rajola blanca amb vora de trencadís, contra la paret (el davant mira a -Y)."""
    B([(-1.7, 1.7, -0.05, 0.0, 0.0, 0.78)], TREN)
    B([(-1.58, 1.58, -0.062, -0.01, 0.12, 0.66)], "MAT_KcGlazeWhite")
    text(words, (0, -0.066, 0.25), 0.27, "MAT_KcSignBlue", 0.015, res=2)


@asset("BCN_RetolArc", "Rètol d'estació: Arc", "carrer", "barcelona", True, 5000)
def retol_arc():
    """Placa de l'estació de l'Eixample; es penja a la paret de l'andana."""
    nameplate("ARC DE TRIOMF")


@asset("BCN_RetolSantaMaria", "Rètol d'estació: Santa Maria", "carrer", "barcelona", True, 5000)
def retol_santa_maria():
    """Placa de l'estació de la Ciutat Vella."""
    nameplate("SANTA MARIA")


@asset("BCN_RetolColom", "Rètol d'estació: Colom", "carrer", "barcelona", True, 5000)
def retol_colom():
    """Placa de l'estació del port."""
    nameplate("COLOM · PORT")
