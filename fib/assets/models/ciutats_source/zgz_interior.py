"""Zaragoza, interior de l'Assemblea: hemicicle per mòduls de 45° i estrada presidencial Art Déco amb mur d'aigua."""
from math import degrees

from zgz_parts2 import *  # noqa: F401,F403

HALF = pi / 8                                                     # mig mòdul: 22,5°


def pol(r, a, z):
    """Punt a distància `r` del centre de la sala; `a` = 0 és el mig del mòdul (+Y)."""
    return (r * sin(a), r * cos(a), z)


def sector(r0, r1, z0, z1, mat, a0=-HALF, a1=HALF, n=8):
    """Tram d'anell massís."""
    ang = [a0 + (a1 - a0) * i / n for i in range(n + 1)]
    return L._shade(add(loft([[pol(r0, a, z0), pol(r1, a, z0), pol(r1, a, z1), pol(r0, a, z1)] for a in ang], "Sector", mat)), 20.0)


def sector_solid(r0, r1, z0, z1, a0=-HALF, a1=HALF, n=3):
    """Col·lisió d'un tram d'anell, en caixes girades."""
    for i in range(n):
        a = a0 + (a1 - a0) * (i + 0.5) / n
        w = 2 * r1 * sin((a1 - a0) / n / 2)
        solid((w, r1 - r0, z1 - z0), pol((r0 + r1) / 2, a, (z0 + z1) / 2), -degrees(a))


def seat(r, a, z):
    """Butaca d'escó: peu, seient, respatller esglaonat amb fil daurat i braços."""
    with group(pol(r, a, z), (0, 0, -a)):
        box((0.30, 0.30, 0.38), (0, 0.02, 0.19), GREEND, 0)
        cushion((0.52, 0.48, 0.12), (0, 0.0, 0.44), BANNER, 0.25, (0, 0, 0), 0.0, 0.0, 4)
        box((0.54, 0.08, 0.52), (0, 0.27, 0.72), OAK, 0)
        box((0.36, 0.07, 0.10), (0, 0.27, 1.02), OAK, 0)
        box((0.44, 0.06, 0.42), (0, 0.21, 0.72), BANNER, 0)
        many_top([(s * 0.29, 0.03, 0.07, 0.50) for s in (-1, 1)], 0.60, 0.05, OAK)
        many_top([(s * 0.29, 0.22, 0.05, 0.12) for s in (-1, 1)], 0.30, 0.31, OAK)


@asset("ZGZ_Hemicicle", "Hemicicle: mòdul de grada", "interior", "zaragoza", budget=16000)
def hemicicle():
    """Falca de 45° amb quatre files (radis de 4 a 11,2 m) i passadís esglaonat; quatre mòduls girats 45° al voltant de l'origen fan el semicercle."""
    R0, D, U, N = 4.0, 1.7, 0.34, 4
    seat_n = 0
    for k in range(N):
        r0, z = R0 + D * k, U * (k + 1)
        r1 = R0 + D * N + 0.4 if k == N - 1 else r0 + D
        al = -HALF + 1.10 / (r0 + 0.25)                            # el passadís ocupa 1,1 m a l'esquerra
        sector(r0, r1, 0.0, z, OAK, al, HALF, 7)
        sector(r0 - 0.012, r0 + 0.05, z - 0.07, z - 0.02, GOLD, al, HALF, 7)
        sector(r0 + 1.0, r0 + D - 0.02, z - 0.03, z + 0.012, "MAT_KcTarpBlue", al, HALF, 7)
        # Passadís: dos graons de 17 cm per fila amb catifa
        a1 = al + 0.004
        for q in range(2):
            rq, zq = r0 - 0.36 + 0.36 * q, z - U / 2 * (1 - q)
            rr = r0 + 0.02 if q == 0 else r1
            sector(rq, rr, 0.0, zq, ALAB, -HALF, a1, 2)
            sector(rq - 0.012, rr, zq - 0.03, zq + 0.010, "MAT_KcTarpBlue", -HALF + 0.24 / rq, a1 - 0.24 / rq, 2)
            sector_solid(rq, rr, 0.0, zq, -HALF, a1, 1)
        sector_solid(r0, r1, 0.0, z, al, HALF, 3)
        # Pupitre corregut: front amb estries, sobre de fusta i fil daurat
        ad = al + 0.05 / r0
        sector(r0 + 0.10, r0 + 0.17, z - 0.02, z + 0.76, OAK, ad, HALF, 7)
        sector(r0 + 0.02, r0 + 0.52, z + 0.75, z + 0.80, OAK, ad - 0.02 / r0, HALF, 7)
        sector(r0 + 0.07, r0 + 0.12, z + 0.68, z + 0.71, GOLD, ad, HALF, 7)
        sector(r0 + 0.05, r0 + 0.14, z - 0.01, z + 0.10, GREEND, ad, HALF, 7)
        cnt = round((HALF - ad) * r0 / 0.17)
        for i in range(cnt + 1):
            a = ad + 0.012 + (HALF - ad - 0.024) * i / cnt
            with group(pol(r0 + 0.095, a, z + 0.385), (0, 0, -a)):
                many("s", [(0, 0, 0, 0.055, 0.05, 0.56)], OAK)
        with group(pol(r0 + 0.31, ad + 0.02 / r0, z + 0.37), (0, 0, -ad)):
            box((0.05, 0.42, 0.76), (0, 0, 0), OAK, 0)
        sector_solid(r0 + 0.05, r0 + 0.52, z, z + 0.80, ad, HALF, 3)
        m = int((HALF - ad) * (r0 + 0.95) / 0.76)
        for i in range(m):
            seat_n += 1
            a = ad + (HALF - ad) * (i + 0.5) / m
            seat(r0 + 0.98, a, z)
            sector_solid(r0 + 0.74, r0 + 1.28, z, z + 0.5, a - 0.27 / r0, a + 0.27 / r0, 1)
            # Placa numerada al front, llum de lectura i carpeta damunt del pupitre
            with group(pol(r0 + 0.045, a, z + 0.42), (0, 0, -a)):
                many("s", [(0, 0, 0, 0.26, 0.05, 0.20)], ALAB)
                words("s", 0, 0.027, -0.055, "%02d" % seat_n, 0.12, GREEND)
            with group(pol(r0 + 0.26, a, z + 0.80), (0, 0, -a)):
                box((0.05, 0.05, 0.16), (0.24, -0.10, 0.08), GOLD, 0)
                box((0.20, 0.09, 0.05), (0.18, -0.10, 0.18), GREEND, 0)
                box((0.17, 0.06, 0.02), (0.18, -0.10, 0.150), LAMP, 0)
                if (i * 5 + k * 3) % 4 != 1:
                    box((0.23, 0.30, 0.025), (-0.10, 0.06, 0.012), (GREEN, BANNER)[(i + k) % 2], 0, (0, 0, 0.12 * ((i + k) % 3 - 1)))
                else:
                    box((0.21, 0.29, 0.006), (-0.10, 0.06, 0.003), WHITE, 0, (0, 0, 0.2))
        anchor("npc", pol(r0 + 0.98, ad + (HALF - ad) * 0.5 / m, z + 0.5), 0)
    # Mur del darrere: arrimador d'estries, passamà i pilastra amb llum
    zt, rb = U * N, R0 + D * N
    for rr, dr, z0, z1, mt in ((rb + 0.22, 0.20, 0.0, zt + 1.05, OAK), (rb + 0.17, 0.30, zt + 1.05, zt + 1.13, ALAB), (rb + 0.19, 0.26, zt + 0.90, zt + 0.94, GOLD), (rb + 0.18, 0.30, 0.0, 0.16, GREEND)):
        sector(rr, rr + dr, z0, z1, mt, -HALF, HALF, 10)
    sector_solid(rb + 0.2, rb + 0.45, 0.0, zt + 1.13, -HALF, HALF, 3)
    for side, r, z0, h in ((-1, rb + 0.21, zt + 0.02, 0.86), (1, rb + 0.42, 0.18, zt + 0.70)):
        for i in range(24):
            a = -HALF + 2 * HALF * (i + 0.5) / 24
            with group(pol(r, a, z0 + h / 2), (0, 0, -a)):
                many("s" if side < 0 else "n", [(0, 0, 0, 0.16, 0.05, h - 0.04)], OAK)
    for a in (-HALF * 0.5, HALF * 0.5):
        with group(pol(rb + 0.32, a, 0), (0, 0, -a)):
            box((0.42, 0.40, zt + 1.35), (0, 0, (zt + 1.35) / 2), ALAB, 0)
            box((0.30, 0.30, 0.14), (0, 0, zt + 1.42), GOLD, 0)
            box((0.18, 0.18, 0.80), (0, 0, zt + 1.88), LAMP, 0)
            for s in (-1, 1):
                for t in (-1, 1):
                    box((0.035, 0.035, 0.80), (s * 0.10, t * 0.10, zt + 1.88), GREEND, 0)
            box((0.26, 0.26, 0.06), (0, 0, zt + 2.31), GOLD, 0)
            box((0.16, 0.16, 0.08), (0, 0, zt + 2.38), GREEND, 0)
        anchor("light", pol(rb - 0.1, a, zt + 1.9))


@asset("ZGZ_Estrada", "Estrada presidencial", "interior", "zaragoza", budget=16000)
def estrada():
    """Estrada de 9 × 5 m i 6,6 d'alt: taula de cinc places, faristol i mur Art Déco amb dues làmines d'aigua que cauen a una pica."""
    # Plataforma de dos nivells amb graons a banda i banda del faristol
    for w, y0, y1, z, m in ((9.0, -2.5, 2.5, 0.34, ALAB), (8.0, -1.45, 2.5, 0.85, ALAB)):
        box((w, y1 - y0, z), (0, (y0 + y1) / 2, z / 2), m, 0)
        solid((w, y1 - y0, z), (0, (y0 + y1) / 2, z / 2))
        f("s", 0, -y0 + 0.01, z - 0.07, w, 0.05, 0.05, GOLD, 0.0)
        for face in "ew":
            f(face, (y0 + y1) / 2, w / 2 + 0.01, z - 0.07, y1 - y0, 0.05, 0.05, GOLD, 0.0)
    box((9.4, 5.3, 0.17), (0, -0.05, 0.085), GREEND, 0)
    solid((9.4, 5.3, 0.17), (0, -0.05, 0.085))
    for s in (-1, 1):
        for i in range(2):
            z = 0.34 + 0.17 * (i + 1)
            box((1.5, 0.32, z), (s * 2.95, -2.09 + 0.32 * i + 0.17, z / 2), ALAB, 0)
            solid((1.5, 0.32, z), (s * 2.95, -2.09 + 0.32 * i + 0.17, z / 2))
            box((1.0, 0.33, 0.02), (s * 2.95, -2.09 + 0.32 * i + 0.165, z + 0.005), "MAT_KcTarpBlue", 0)
        box((1.0, 0.72, 0.02), (s * 2.95, -2.15 + 0.01, 0.345), "MAT_KcTarpBlue", 0)
    # Taula: cos central avançat i ales, amb estries i sòcol
    T = 0.85
    for x, w, y, h in ((0, 2.4, -0.62, 1.12), (-2.45, 2.6, -0.42, 0.92), (2.45, 2.6, -0.42, 0.92)):
        box((w, 0.16, h), (x, y, T + h / 2), OAK, 0)
        box((w + 0.10, 0.80 if x else 0.94, 0.07), (x, y + 0.24, T + h + 0.03), OAK, 0)
        f("s", x, -y + 0.09, T + h - 0.10, w, 0.04, 0.035, GOLD, 0.0)
        f("s", x, -y + 0.10, T + 0.07, w + 0.02, 0.08, 0.14, GREEND, 0.0)
        n = round(w / 0.16)
        cols = [(x - w / 2 + 0.08 + (w - 0.16) * i / (n - 1), -y + 0.095, T + h / 2 + 0.01, 0.085, 0.05, h - 0.36) for i in range(n)]
        many("s", [c for c in cols if x or abs(c[0]) > 0.62], OAK)
        for s in (-1, 1):
            box((0.10, 0.70, h), (x + s * (w / 2 - 0.05), y + 0.27, T + h / 2), OAK, 0)
        solid((w, 0.85, h), (x, y + 0.24, T + h / 2))
    f("s", 0, 0.73, T + 0.60, 1.16, 0.06, 0.78, GREEN, 0.0)
    emblem_cde("s", 0, 0.765, T + 0.60, 0.33, GOLD, 0.04)
    for x in (-2.95, -1.75, 0.0, 1.75, 2.95):
        c = x == 0.0
        h, zt = (1.12, 1.55) if c else (0.92, 0.80)
        y = 0.62
        # Butaca d'espatller alt, la del centre fins a 2,6 m
        box((0.56, 0.50, 0.42), (x, y, T + 0.21), GREEND, 0)
        cushion((0.58, 0.54, 0.12), (x, y, T + 0.47), BANNER, 0.25, (0, 0, 0), 0.0, 0.0, 5)
        box((0.66, 0.10, zt), (x, y + 0.30, T + 0.45 + zt / 2), OAK, 0)
        box((0.50, 0.07, zt - 0.20), (x, y + 0.235, T + 0.45 + zt / 2), BANNER, 0)
        box((0.44, 0.09, 0.10), (x, y + 0.30, T + 0.50 + zt), OAK, 0)
        box((0.24, 0.08, 0.08), (x, y + 0.30, T + 0.585 + zt), GOLD if c else OAK, 0)
        for s in (-1, 1):
            box((0.08, 0.56, 0.06), (x + s * 0.33, y + 0.02, T + 0.72), OAK, 0)
            box((0.06, 0.08, 0.72), (x + s * 0.33, y - 0.20, T + 0.36), OAK, 0)
        solid((0.7, 0.6, 1.3), (x, y + 0.05, T + 0.65))
        yt = -0.62 if c else -0.42
        for k, r in enumerate((0.0, 0.05)):
            box((0.24, 0.32, 0.012), (x - 0.12, yt + 0.32, T + h + 0.070 + 0.012 * k), WHITE, 0, (0, 0, r))
        box((0.05, 0.05, 0.22), (x + 0.26, yt + 0.12, T + h + 0.17), GOLD, 0)
        box((0.30, 0.12, 0.06), (x + 0.18, yt + 0.12, T + h + 0.30), GREEN, 0)
        box((0.26, 0.08, 0.02), (x + 0.18, yt + 0.12, T + h + 0.264), LAMP, 0)
    anchor("npc", (0, 0.45, T + 0.5), 0)
    anchor("light", (0, -0.4, T + 1.6))
    cyl(0.055, 0.03, (0.62, -0.45, T + 1.20), OAK, segs=10)          # maça i campana de sessió
    cyl(0.04, 0.12, (0.62, -0.45, T + 1.26), OAK, AXIS["x"], 8)
    cyl(0.014, 0.24, (0.62, -0.57, T + 1.26), OAK, AXIS["y"], 6)
    turn([(0.0, 0.0), (0.075, 0.0), (0.06, 0.05), (0.035, 0.09), (0.012, 0.10), (0.012, 0.18), (0, 0.18)], GOLD, (-0.66, -0.45, T + 1.185), segs=12, angle=40)
    # Faristol de l'orador, al replà baix
    for w, d, z0, z1, m in ((0.86, 0.56, 0.34, 0.46, GREEND), (0.70, 0.44, 0.46, 1.38, OAK), (0.84, 0.58, 1.38, 1.44, OAK)):
        box((w, d, z1 - z0), (0, -2.0, (z0 + z1) / 2), m, 0)
    box((0.70, 0.46, 0.04), (0, -1.98, 1.50), ALAB, 0, (0.22, 0, 0))
    many("s", [(s * (0.12 + 0.13 * k), 2.235, 0.92 - 0.09 * (2 - k), 0.07, 0.05, 0.74 - 0.18 * (2 - k)) for s in (-1, 1) for k in range(3)], GOLD)
    for s in (-1, 1):
        pipe([(s * 0.16, -1.88, 1.50), (s * 0.16, -1.88, 1.68), (s * 0.05, -2.00, 1.76)], 0.012, DARK, 0.05, 6, 2)
        ball(0.028, (s * 0.05, -2.01, 1.765), DARK, segs=6)
    solid((0.86, 0.58, 1.15), (0, -2.0, 0.9))
    anchor("npc", (0, -1.55, T - 0.5), 0)
    # Mur del fons: nucli, aletes esglaonades i coronament
    yb = 2.5
    box((8.0, 0.40, 4.3), (0, yb - 0.20, T + 2.15), ALAB, 0)
    solid((8.0, 0.5, 5.6), (0, yb - 0.25, 2.8))
    for w, z0, z1, d in ((5.8, 5.10, 5.55, 0.40), (4.2, 5.50, 6.05, 0.40), (2.7, 6.0, 6.50, 0.40)):
        box((w, d, z1 - z0), (0, yb - 0.20, (z0 + z1) / 2), ALAB, 0)
        for face, y in (("s", -(yb - 0.40)), ("n", yb)):
            f(face, 0, y + 0.01, z1 - 0.08, w, 0.05, 0.05, GOLD, 0.0)
    for s in (-1, 1):
        for k in range(4):
            zt = 6.15 - 0.30 * k
            box((0.22 - 0.03 * k, 0.16, zt - T), (s * 1.30, yb - 0.44 - 0.10 * k, (T + zt) / 2), ALAB, 0)
        f("s", s * 1.30, -(yb - 0.83), 3.0, 0.05, 0.05, 3.9, GOLD, 0.0)
        for k in range(4):
            x, zt = s * (3.98 - 0.26 * k), 4.55 + 0.18 * k
            box((0.16, 0.36 - 0.05 * k, zt - T), (x, yb - 0.50, (T + zt) / 2), ALAB, 0)
        # Làmina d'aigua: vidriada verda, marc daurat, cortina i pica
        xc = s * 2.30
        box((1.44, 0.06, 3.7), (xc, yb - 0.41, T + 2.15), GLAZEG, 0)
        for q in (-1, 1):
            box((0.09, 0.22, 3.95), (xc + q * 0.76, yb - 0.48, T + 2.10), GOLD, 0)
        box((1.61, 0.30, 0.16), (xc, yb - 0.50, T + 4.10), GOLD, 0)
        box((1.50, 0.24, 0.10), (xc, yb - 0.50, T + 3.98), LAMP, 0)
        sheet(lambda a, b, xc=xc: (xc + (a - 0.5) * 1.36, yb - 0.50 - 0.07 * b * b, T + 3.95 - 3.60 * b), 3, 6, 0.008, WATERG)
        rng = Random(31)
        for i in range(34):                                        # regalims blancs a alçades desiguals, mai plecs de cortina
            u, h = xc + rng.uniform(-0.64, 0.64), rng.uniform(0.35, 1.5)
            t = rng.uniform(T + 0.40 + h / 2, T + 3.90 - h / 2)
            b = (T + 3.95 - t) / 3.6
            add(bar3((u, yb - 0.512 - 0.07 * (b - h / 7.2) ** 2, t + h / 2), (u, yb - 0.512 - 0.07 * (b + h / 7.2) ** 2, t - h / 2), rng.uniform(0.012, 0.045), 0.016, "MAT_KcGlassFrost", 0.0))
        box((1.75, 0.10, 0.44), (xc, yb - 0.90, T + 0.22), ALAB, 0)
        f("s", xc, 0.96 - yb, T + 0.38, 1.75, 0.04, 0.04, GOLD, 0.0)
        for q in (-1, 1):
            box((0.12, 0.52, 0.44), (xc + q * 0.82, yb - 0.62, T + 0.22), ALAB, 0)
        water(xc - 0.77, xc + 0.77, yb - 0.86, yb - 0.40, T + 0.02, T + 0.33)
        for i in range(7):                                         # escuma on cau la làmina
            ball(0.085, (xc - 0.60 + 0.20 * i, yb - 0.60 - 0.03 * (i % 2), T + 0.325), "MAT_KcGlassFrost", (1.3, 1.0, 0.35), 6)
        solid((1.75, 0.6, 0.44), (xc, yb - 0.62, T + 0.22))
        anchor("light", (xc, yb - 1.2, T + 3.6))
    # Plafó central amb l'emblema i raigs, i lema
    f("s", 0, -(yb - 0.42), T + 2.55, 2.36, 0.06, 3.4, GREEN, 0.0)
    for i in range(13):
        a = pi * (i + 0.5) / 13
        r0, r1 = 0.95, (1.62, 1.35)[i % 2]
        p = [(r * cos(a), T + 2.72 + r * sin(a)) for r in (r0, r1)]
        if abs(p[1][0]) < 1.12:
            ribbon("s", p, -(yb - 0.46), 0.07, 0.05, GOLD)
    emblem_cde("s", 0, -(yb - 0.46), T + 2.62, 0.78, GOLD, 0.09)
    words("s", 0, -(yb - 0.40), 5.63, "LEY Y AGUA", 0.27, GREEND, 0.04, 4)
    # Estendards laterals i dors amb plafons
    for s in (-1, 1):
        cyl(0.03, 3.6, (s * 4.22, 1.55, 0.34 + 1.8), GOLD, segs=8)
        turn([(0, 0), (0.24, 0), (0.24, 0.08), (0.12, 0.14), (0.04, 0.22), (0, 0.22)], GREEND, (s * 4.22, 1.55, 0.34), segs=12, angle=30)
        ball(0.07, (s * 4.22, 1.55, 3.98), GOLD, segs=8)
        sheet(lambda a, b, s=s: (s * (4.24 - 0.62 * a * (1 - 0.25 * b)), 1.55 - 0.05 * sin(a * 11) * (0.4 + b), 3.80 - 2.2 * b - 0.28 * a), 10, 6, 0.014, BANNER)
    many("n", [(-3.2 + 1.6 * i, yb + 0.02, T + 2.05, 1.30, 0.06, 3.5) for i in range(5)], ALAB)
    many("n", [(-3.2 + 1.6 * i, yb + 0.055, T + 2.05, 0.95, 0.04, 3.1) for i in range(5)], GREEN)
