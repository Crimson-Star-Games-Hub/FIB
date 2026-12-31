"""Mobiliari urbà (II): pas subterrani, fonts, bústia, rellotge, tanques i trastos de carrer."""

from math import atan2

from city_parts import *  # noqa: F401,F403
from kit_calle import BLACK, CASTING, box, hoop, post

PLANKS, GREY_WOOD, LEAF = "MAT_KcPlanks", "MAT_KcPlanksGrey", "MAT_KcDryLeaf"



def dry_plant(x, y, z, h, seed, mat=LEAF, count=9):
    """Mata seca: tiges corbes amb fulles estretes que pengen."""
    rng = Random(seed)
    for i in range(count):
        a = tau * i / count + rng.uniform(-0.3, 0.3)
        out, top = rng.uniform(0.35, 0.8) * h, h * rng.uniform(0.55, 1.0)
        w = 0.018 + 0.02 * rng.random()

        def fn(u, v, a=a, out=out, top=top, w=w):
            r = out * v ** 1.5
            zz = top * sin(v * pi * 0.72) / 0.78
            s = (u - 0.5) * 2 * w * sin(pi * min(0.97, v * 0.9 + 0.1))
            return (x + r * cos(a) - s * sin(a), y + r * sin(a) + s * cos(a), z + zz)
        sheet(fn, 2, 6, 0.002, mat)


def soil(sx, sy, x, y, z, seed, mat="MAT_KcEarth"):
    rng = Random(seed)
    bumps = [(rng.uniform(0, tau), rng.uniform(2, 5)) for _ in range(3)]

    def fn(u, v):
        h = sum(0.012 * sin(k * (u * 2 + v) + p) for p, k in bumps)
        return (x + (u - 0.5) * sx, y + (v - 0.5) * sy, z + h)
    sheet(fn, 6, 4, 0.01, mat)


@asset("KC_PasoSubterraneo", "Boca de pas subterrani", "carrer", "ensanche", False, 6000)
def paso():
    """Caixa en falca sobre l'escala: alta al davant i baixa al fons, amb la boca a -Y."""
    w, y0, y1, hf, hb = 3.0, -2.4, 2.4, 2.75, 0.85
    t = 0.22

    def roof_z(y):
        return hf + (hb - hf) * max(0.0, (y - y0 - 1.0) / (y1 - y0 - 1.0))
    # Murs laterals de formigó amb sòcol i finestrals enreixats
    for s in (-1, 1):
        prof = [(y0 + 0.2, 0.0), (y1, 0.0), (y1, roof_z(y1) - 0.06), (y0 + 1.0, hf - 0.06), (y0 + 0.2, hf - 0.06)]
        wall_ = loft([[(s * (w / 2 - e), y, z) for y, z in prof] for e in (0.0, t)], "Mur", "MAT_KcConcreteStained")
        add(wall_)
        for i in range(4):
            y = y0 + 0.95 + i * 0.92
            top = roof_z(y + 0.4) - 0.30
            if top > 0.95:
                box((0.05, 0.74, top - 0.70), (s * (w / 2 + 0.006), y, (top + 0.70) / 2), "MAT_KcTileCream", 0.008)
        box((0.07, y1 - y0 - 0.16, 0.34), (s * (w / 2 + 0.02), 0.09, 0.17), STONE_DARK, 0.02)
    box((w - 2 * t + 0.02, t, hb - 0.08), (0, y1 - t / 2 - 0.004, (hb - 0.08) / 2), "MAT_KcConcreteStained", 0.01)
    # Coberta doblegada amb volada i vora de zinc
    line = [(y0 - 0.25, hf), (y0 + 1.0, hf), (y1 + 0.16, roof_z(y1 + 0.16))]
    add(loft([[(x, y, z - 0.07) for y, z in line] + [(x, y, z + 0.13) for y, z in reversed(line)] for x in (-w / 2 - 0.14, w / 2 + 0.14)], "Coberta", CONCRETE))
    box((w + 0.34, 0.05, 0.26), (0, y0 - 0.262, hf + 0.03), PAINT, 0.01)
    # Rètol
    box((2.5, 0.05, 0.34), (0, y0 - 0.30, hf + 0.04), "MAT_KcSignBlue", 0.01)
    text("PASO SUBTERRÁNEO", (0, y0 - 0.33, hf - 0.04), 0.19, "MAT_KcSignWhite", 0.014, res=1, squeeze=0.95)
    anchor("sign", (0, y0 - 0.33, hf + 0.04))
    # Dos graons que pugen i l'escala que es perd a la fosca
    iw = w - 2 * t
    for i in range(2):
        box((w + 0.1 - i * 0.02, 0.36, 0.15 * (i + 1)), (0, y0 + 0.0 + i * 0.32, 0.075 * (i + 1)), STONE, 0.012)
    box((iw - 0.01, 1.0, 0.296), (0, y0 + 0.96, 0.148), "MAT_KcConcreteCold", 0.006)
    for i, z in enumerate((0.20, 0.10, 0.03)):
        box((iw - 0.01, 0.34, z), (0, y0 + 1.62 + i * 0.32, z / 2), STONE, 0.008)
    box((iw - 0.004, 0.05, 1.9), (0, y0 + 2.55, 0.95), DARK, 0)
    # Passamans central i barana de tub
    for x in (-iw / 2 + 0.07, iw / 2 - 0.07):
        pipe([(x, y0 + 0.3, 1.22), (x, y0 + 1.35, 1.22), (x, y0 + 2.4, 0.72)], 0.024, IRON, 0.1, 8)
        for y, z in ((y0 + 0.5, 1.22), (y0 + 1.3, 1.22), (y0 + 2.2, 0.81)):
            bar((x, y, z), (x * 1.09, y, z - 0.03), 0.02, 0.02, IRON, 0)
    # Reixa plegable recollida a un costat i guia superior
    box((iw, 0.07, 0.07), (0, y0 + 0.34, hf - 0.15), IRON, 0.004)
    for i in range(6):
        x = -iw / 2 + 0.06 + i * 0.075
        yy = y0 + 0.34 + (0.03 if i % 2 else -0.03)
        box((0.022, 0.022, hf - 0.50), (x, yy, 0.31 + (hf - 0.50) / 2), RUST, 0)
        if i < 5:
            for k in range(5):
                za = 0.45 + k * 0.42
                bar((x, y0 + 0.34, za), (x + 0.075, y0 + 0.34, za + 0.2), 0.012, 0.012, RUST, 0)
    # Fluorescent al sostre i runa arrossegada
    box((0.9, 0.14, 0.06), (0, y0 + 0.72, hf - 0.095), "MAT_KcMetalGrey", 0.01)
    cyl(0.02, 0.8, (0, y0 + 0.72, hf - 0.14), "MAT_KcLampCold", (0, pi / 2, 0), 8)
    anchor("light", (0, y0 + 0.72, hf - 0.3))
    anchor("door", (0, y0 + 1.6, 0.30), 0, iw, 2.2)
    rng = Random(3)
    for i in range(5):
        add(chunk(rng, (0.16, 0.14, 0.10), "MAT_ConcreteRaw", (iw / 2 - 0.16 - 0.2 * (i % 2), y0 + 0.75 + 0.17 * i, 0.34 if i < 4 else 0.24)))
    for s in (-1, 1):
        for i in range(6):      # esglaons que segueixen la coberta
            y = y0 + 0.2 + 4.6 / 6 * (i + 0.5)
            solid((t + 0.08, 4.6 / 6, roof_z(y)), (s * (w / 2 - t / 2 + 0.02), y, roof_z(y) / 2))
    solid((w, 2.25, 0.86), (0, 1.29, 0.43))
    solid((iw, 0.1, 2.2), (0, y0 + 2.55, 1.1))
    solid((w + 0.1, 1.45, 0.29), (0, y0 + 0.75, 0.145))
    solid((w + 0.28, 1.4, 0.2), (0, y0 + 0.42, hf + 0.03))


@asset("KC_FuentePublica", "Font pública de fosa", "carrer", "casco", True)
def fuente():
    add(prism_xy(ngon_xy(0.62, 8, pi / 8), 0.0, 0.10, STONE))
    turn([(0, 0.09), (0.21, 0.09), (0.21, 0.16), (0.165, 0.21), (0.15, 0.90), (0.175, 0.96), (0.175, 1.02), (0.15, 1.05), (0.165, 1.14), (0.12, 1.24),
          (0.05, 1.29), (0.045, 1.33), (0.07, 1.38), (0.045, 1.44), (0, 1.47)], PAINT, segs=16, smooth=0)
    for i in range(12):
        a = tau * i / 12
        bar((0.163 * cos(a), 0.163 * sin(a), 0.24), (0.150 * cos(a), 0.150 * sin(a), 0.86), 0.016, 0.016, PAINT, 0)
    # Broc, polsador i pica de pedra
    turn([(0, 0), (0.055, 0), (0.05, 0.02), (0.025, 0.03), (0, 0.03)], STEEL, (0, -0.145, 0.82), (pi / 2, 0, 0), 12)
    pipe([(0, -0.14, 0.82), (0, -0.27, 0.83), (0, -0.30, 0.76)], 0.018, STEEL, 0.05, 8)
    cyl(0.022, 0.06, (0, -0.17, 0.98), STEEL, (pi / 2, 0, 0), 10)
    turn([(0, 0.0), (0.20, 0.0), (0.27, 0.10), (0.29, 0.26), (0.265, 0.28), (0.235, 0.26), (0.20, 0.13), (0, 0.10)], STONE, (0, -0.36, 0.095), segs=16)
    for i in range(5):
        a = i * tau / 5
        box((0.05, 0.008, 0.012), (0.05 * cos(a), -0.36 + 0.05 * sin(a), 0.205), IRON, 0, (0, 0, a))
    box((0.20, 0.012, 0.12), (0, -0.158, 0.62), "MAT_BrassAged", 0.003)
    text("AGUA", (0, -0.166, 0.60), 0.05, BLACK, 0.004)
    dry_plant(0.38, 0.30, 0.09, 0.22, 5, "MAT_KcLeaf", 7)
    solid((1.15, 1.15, 0.10), (0, 0, 0.05))
    solid((0.40, 0.40, 1.4), (0, 0, 0.75))
    solid((0.52, 0.45, 0.30), (0, -0.38, 0.24))


def ngon_xy(r, n, off=0.0):
    return [(r * cos(tau * i / n + off), r * sin(tau * i / n + off)) for i in range(n)]


@asset("KC_BuzonCorreos", "Bústia de correus", "carrer", "comu", True)
def buzon():
    y = "MAT_KcMetalYellow"
    with group(rot=(radians(-2), radians(3), 0)):
        turn([(0, 0), (0.27, 0), (0.27, 0.10), (0.235, 0.14), (0.225, 0.20), (0.225, 1.06), (0.255, 1.09), (0.265, 1.15), (0.25, 1.19), (0.225, 1.21),
              (0.21, 1.30), (0.16, 1.39), (0.08, 1.445), (0, 1.46)], y, segs=28)
        # Porta de recollida corbada
        def door(u, v):
            a = -pi / 2 + (u - 0.5) * 1.5
            return (0.232 * cos(a), 0.232 * sin(a), 0.26 + 0.44 * v)
        sheet(door, 10, 1, 0.012, y)
        cyl(0.017, 0.03, (0.10, -0.222, 0.50), "MAT_BrassAged", (pi / 2, 0, radians(26)), 10)
        for z in (0.33, 0.63):
            cyl(0.013, 0.07, (-0.166, -0.170, z), y, segs=8)
        # Ranura amb visera, que sobresurt del cos
        box((0.32, 0.13, 0.12), (0, -0.20, 0.965), y, 0.018)
        box((0.25, 0.02, 0.03), (0, -0.258, 0.965), DARK, 0)
        with group((0, -0.27, 0.995), (radians(-28), 0, 0)):
            box((0.30, 0.06, 0.008), (0, -0.015, 0), y, 0.002)
        box((0.24, 0.012, 0.055), (0, -0.226, 0.845), "MAT_KcSignBlue", 0.002)
        text("CORREOS", (0, -0.234, 0.830), 0.037, "MAT_KcSignWhite", 0.004)
        box((0.17, 0.006, 0.10), (0, -0.241, 0.58), "MAT_FnPaper", 0.001, (0, radians(3), 0))
    solid((0.46, 0.46, 1.42), (0, 0, 0.71))


@asset("KC_RelojCalle", "Rellotge de carrer", "carrer", "ensanche", True, 3600)
def reloj():
    box((0.52, 0.52, 0.16), (0, 0, 0.08), STONE, 0.02)
    turn([(0, 0.15), (0.19, 0.15), (0.19, 0.22), (0.14, 0.28), (0.125, 0.85), (0.15, 0.90), (0.10, 0.97), (0.06, 1.06), (0.052, 2.75), (0.09, 2.80), (0.09, 2.86), (0.05, 2.92), (0.05, 3.0), (0, 3.0)],
         CASTING, segs=14, angle=32)
    # Caixa de dues esferes: tambor horitzontal amb marc i corona
    c = 3.38
    turn([(0, -0.13), (0.36, -0.13), (0.40, -0.12), (0.42, -0.08), (0.40, -0.05), (0.40, 0.05), (0.42, 0.08), (0.40, 0.12), (0.36, 0.13), (0, 0.13)],
         PAINT, (0, 0, c), (pi / 2, 0, 0), 28)
    for s in (0, pi):
        with group((0, 0, c), (0, 0, s)):
            cyl(0.345, 0.012, (0, -0.133, 0), "MAT_KcSignWhite", (pi / 2, 0, 0), 28)
            for i in range(12):
                a = tau * i / 12
                n = 0.075 if i % 3 == 0 else 0.045
                box((0.018 if i % 3 else 0.028, 0.006, n), (0.29 * sin(a), -0.141, 0.29 * cos(a)), BLACK, 0, (0, a, 0))
            hands = ((0.19, 0.026, radians(142)), (0.27, 0.018, radians(258))) if s == 0 else ((0.19, 0.026, radians(200)),)
            for k, (n, w, a) in enumerate(hands):
                box((w, 0.005, n), (n * 0.42 * sin(a), -0.146 - 0.007 * k, n * 0.42 * cos(a)), BLACK, 0, (0, a, 0))
            cyl(0.022, 0.03, (0, -0.148, 0), "MAT_BrassAged", (pi / 2, 0, 0), 10)
    turn([(0, 0), (0.10, 0), (0.07, 0.05), (0.03, 0.09), (0.05, 0.14), (0.02, 0.19), (0, 0.28)], CASTING, (0, 0, c + 0.405), segs=12)
    for s in (-1, 1):
        pipe([(s * 0.05, 0, 2.72), (s * 0.24, 0, 2.78), (s * 0.30, 0, 2.95), (s * 0.27, 0, 3.10)], 0.017, CASTING, 0.1, 7)
        ring(0.07, 0.010, (s * 0.17, 0, 2.87), CASTING, (pi / 2, 0, 0), 14, 5)
    solid((0.52, 0.52, 0.16), (0, 0, 0.08))
    solid((0.28, 0.28, 3.0), (0, 0, 1.5))
    solid((0.8, 0.26, 0.8), (0, 0, c))


@asset("KC_BancoJardinera", "Banc amb jardinera", "carrer", "ensanche", True, 3400)
def banco():
    # Jardinera de formigó a l'esquerra, seient de llistons que hi neix
    add(loft([[(x * k - 0.75, y * k, z) for x, y in ((-0.45, -0.45), (0.45, -0.45), (0.45, 0.45), (-0.45, 0.45))]
              for k, z in ((0.92, 0.0), (0.92, 0.05), (1.0, 0.07), (1.0, 0.50), (1.04, 0.52), (1.04, 0.60), (0.90, 0.60), (0.88, 0.46))], "Jardinera", "MAT_KcConcreteStained"))
    soil(0.80, 0.80, -0.75, 0, 0.53, 2)
    dry_plant(-0.72, 0.02, 0.52, 0.72, 8, LEAF, 13)
    dry_plant(-0.95, -0.2, 0.52, 0.30, 12, "MAT_KcLeaf", 6)
    pipe([(-0.72, 0.02, 0.5), (-0.68, 0.0, 0.95), (-0.78, 0.05, 1.35)], 0.022, "MAT_BarkDead", 0.2, 6, 3, 0.006)
    pipe([(-0.69, 0.01, 0.9), (-0.5, -0.05, 1.15), (-0.45, -0.02, 1.3)], 0.012, "MAT_BarkDead", 0.1, 5, 3, 0.004)
    add(loft([[(x + 1.05, y * k, z) for x, y in ((-0.13, -0.24), (0.13, -0.24), (0.13, 0.24), (-0.13, 0.24))]
              for k, z in ((0.94, 0.0), (0.94, 0.03), (1.0, 0.05), (1.0, 0.39), (0.96, 0.41))], "Peu", "MAT_KcConcreteStained"))
    for y in (-0.17, 0.17):
        box((1.55, 0.05, 0.04), (0.47, y, 0.425), IRON, 0.003)
    rng = Random(6)
    for i in range(5):
        if i == 3:   # llistó partit: en queda mitja peça
            box((0.62, 0.075, 0.035), (0.02, -0.20 + i * 0.10, 0.463), GREY_WOOD, 0.006, (0, radians(1.0), 0))
            continue
        box((1.58, 0.075, 0.035), (0.49, -0.20 + i * 0.10, 0.4635 + rng.uniform(-0.002, 0.002)), GREY_WOOD, 0.006, (0, 0, radians(rng.uniform(-0.4, 0.4))))
    solid((0.93, 0.93, 0.60), (-0.75, 0, 0.30))
    solid((1.56, 0.50, 0.48), (0.49, 0, 0.24))


@asset("KC_PilonasCadena", "Pilones amb cadena", "carrer", "casco", True)
def pilonas():
    """Tram de 2 m: pilones a x = -1 i x = 1."""
    prof = [(0, 0), (0.115, 0), (0.115, 0.05), (0.085, 0.09), (0.072, 0.60), (0.095, 0.63), (0.095, 0.67), (0.06, 0.70), (0.055, 0.73), (0.085, 0.79), (0.075, 0.85), (0.03, 0.89), (0, 0.895)]
    for x, tilt in ((-1, 0), (1, 7)):
        with group((x, 0, -0.005), (radians(tilt * 0.4), radians(tilt), 0)):
            turn(prof, CASTING, segs=14, angle=34)
            for s in (-1, 1):
                ring(0.024, 0.006, (s * 0.092, 0, 0.60), IRON, (pi / 2, 0, 0), 10, 4)
    a, b = Vector((-0.89, 0, 0.575)), Vector((0.985, 0, 0.575))
    n = 26
    pts = []
    for i in range(n + 1):
        t = i / n
        p = a.lerp(b, t)
        p.z -= 0.30 * (1 - (2 * t - 1) ** 2)
        pts.append(p)
    for i, (p, q) in enumerate(zip(pts, pts[1:])):
        d = q - p
        with group(((p + q) / 2)[:], (0, -atan2(d.z, d.x), 0)):
            link(i % 2)
    for x in (-1, 1):
        solid((0.22, 0.22, 0.88), (x, 0, 0.44))


def link(flat_):
    """Baula ovalada al llarg de l'eix X."""
    pts = [(0.048 * cos(tau * i / 8), 0.024 * sin(tau * i / 8)) for i in range(8)]
    for p, q in zip(pts, pts[1:] + pts[:1]):
        if flat_:
            bar((p[0], p[1], 0), (q[0], q[1], 0), 0.012, 0.012, IRON, 0)
        else:
            bar((p[0], 0, p[1]), (q[0], 0, q[1]), 0.012, 0.012, IRON, 0)


@asset("KC_VallaFundicion", "Tanca de fosa (2 m)", "carrer", "casco", True, 3600)
def valla():
    """Mòdul de 2 m centrat a l'eix X; el muntant és a l'extrem esquerre."""
    box((1.996, 0.26, 0.34), (0, 0, 0.17), STONE, 0.018)
    box((1.996, 0.32, 0.07), (0, 0, 0.365), STONE, 0.014)
    with group((-0.93, 0, 0.395)):
        box((0.10, 0.10, 1.32), (0, 0, 0.66), CASTING, 0.012)
        box((0.14, 0.14, 0.06), (0, 0, 0.05), CASTING, 0.012)
        turn([(0, 0), (0.08, 0), (0.08, 0.03), (0.04, 0.05), (0.035, 0.08), (0.065, 0.13), (0.045, 0.18), (0, 0.24)], CASTING, (0, 0, 1.31), segs=12)
    for z in (0.52, 1.36, 1.52):
        box((1.88, 0.042, 0.03), (0.055, 0, z), CASTING, 0.004)
    rng = Random(2)
    for i in range(14):
        x = -0.79 + i * 0.133
        if i == 9:
            continue
        lean = radians(9) if i == 10 else 0
        with group((x, 0, 0.50), (0, lean, 0)):
            top = 1.10 if i % 2 else 1.20
            cyl(0.011, top + 0.08, (0, 0, top / 2 - 0.04), CASTING, segs=6)
            add(loft([[(w * cos(tau * j / 4), 0.35 * w * sin(tau * j / 4), top + z) for j in range(4)] for w, z in ((0.012, 0), (0.036, 0.035), (0.004, 0.13))], "Llanca", CASTING))
            turn([(0.0, 0), (0.024, 0.0), (0.024, 0.02), (0, 0.02)], CASTING, (0, 0, top - 0.02), segs=6)
        if i < 13 and i not in (8, 9):
            ring(0.052, 0.008, (x + 0.0665, 0, 1.44), CASTING, (pi / 2, 0, 0), 10, 4)
    solid((2.0, 0.30, 0.40), (0, 0, 0.20))
    solid((2.0, 0.08, 1.35), (0, 0, 1.05))


@asset("KC_Papelera", "Paperera de carrer", "carrer", "comu", True)
def papelera():
    post(0.028, 1.12, 0, 0.0, PAINT)
    with group((0, -0.23, 0.36), (radians(9), 0, radians(4))):
        turn([(0, 0), (0.155, 0), (0.17, 0.02), (0.195, 0.52), (0.205, 0.53), (0.205, 0.555), (0.188, 0.555), (0.158, 0.03), (0, 0.025)], PAINT, segs=18)
        for i in range(18):
            a = tau * i / 18
            bar((0.176 * cos(a), 0.176 * sin(a), 0.05), (0.198 * cos(a), 0.198 * sin(a), 0.49), 0.020, 0.012, PAINT, 0)
        rng = Random(4)
        for i in range(6):
            a = rng.uniform(0, tau)
            add(chunk(rng, (0.13, 0.11, 0.09), ("MAT_FnPaper", "MAT_SackCloth")[i % 2], (0.08 * cos(a), 0.08 * sin(a), 0.45 + 0.03 * (i % 3))))
    for z in (0.52, 0.80):
        bar((0, 0.0, z), (0, -0.07, z), 0.05, 0.03, PAINT, 0.003)
    solid((0.42, 0.54, 1.0), (0, -0.18, 0.5))


@asset("KC_BobinaCable", "Bobina de cable", "carrer", "arrabal", True)
def bobina():
    """Bobina tombada de costat, útil com a taula."""
    r = 0.62
    for z in (0.045, 0.78):
        for i in range(8):
            x0 = -r + i * (2 * r / 8)
            xc = x0 + r / 8
            half = (r * r - min(abs(x0), abs(x0 + r / 4)) ** 2) ** 0.5
            half2 = max(0.02, r * r - max(abs(x0), abs(x0 + r / 4)) ** 2) ** 0.5
            pts = [(x0 + 0.003, -(half2 if x0 < 0 else half)), (x0 + r / 4 - 0.003, -(half if x0 < 0 else half2)),
                   (x0 + r / 4 - 0.003, half if x0 < 0 else half2), (x0 + 0.003, half2 if x0 < 0 else half)]
            if z > 0.5 and i == 6:
                pts[1], pts[0] = (pts[1][0], pts[1][1] + 0.16), (pts[0][0], pts[0][1] + 0.22)
            add(prism_xy(pts, z - 0.022, z + 0.022, PLANKS))
        s = 1 if z < 0.4 else -1
        for y in (-0.3, 0.3):
            box((1.02, 0.12, 0.03), (0, y, z + s * 0.036), PLANKS, 0.004)
    for i in range(12):
        a = tau * i / 12
        box((0.125, 0.03, 0.66), (0.27 * cos(a), 0.27 * sin(a), 0.41), PLANKS, 0.004, (0, 0, a + pi / 2))
    for z in (0.812, ):
        turn([(0.05, 0), (0.12, 0), (0.12, 0.012), (0.05, 0.012)], RUST, (0, 0, z - 0.012), segs=14)
        for i in range(4):
            a = tau * i / 4 + 0.4
            cyl(0.016, 0.03, (0.19 * cos(a), 0.19 * sin(a), z), RUST, segs=6)
    # Restes de cable enrotllat
    for k in range(5):
        ring(0.31 + 0.004 * (k % 2), 0.021, (0, 0, 0.13 + k * 0.040), DARK, a=22, b=5)
    pipe([(0.31, 0, 0.29), (0.32, -0.30, 0.22), (0.52, -0.62, 0.10), (0.75, -0.55, 0.022), (0.88, -0.30, 0.022)], 0.02, DARK, 0.25, 6)
    solid((1.05, 1.05, 0.80), (0, 0, 0.40))


def pallet(x, y, z, yaw, seed, broken=False):
    rng = Random(seed)
    with group((x, y, z), (0, 0, yaw)):
        for sx in (-1, 0, 1):
            box((0.10, 0.80, 0.022), (sx * 0.53, 0, 0.011), GREY_WOOD, 0)
            for sy in (-1, 0, 1):
                box((0.098, 0.14, 0.080), (sx * 0.53, sy * 0.32, 0.061), GREY_WOOD, 0)
        for sy in (-1, 0, 1):
            box((1.20, 0.10, 0.022), (0, sy * 0.33, 0.111), GREY_WOOD, 0.002)
        for i in range(7):
            if broken and i in (2, 5):
                continue
            box((0.12, 0.80 + rng.uniform(-0.015, 0.015), 0.022), (-0.53 + i * 0.1767, 0, 0.1325), PLANKS if rng.random() < 0.3 else GREY_WOOD, 0.002,
                (0, 0, radians(rng.uniform(-1, 1))))


@asset("KC_PilaPalets", "Pila de palets", "carrer", "estacion", True, 4500)
def palets():
    rng = Random(11)
    for i in range(5):
        pallet(rng.uniform(-0.04, 0.04), rng.uniform(-0.04, 0.04), i * 0.1445, radians(rng.uniform(-4, 4)), i, i == 4)
    # Un palet recolzat contra la pila
    with group((0.05, -0.80, 0.03), (radians(74), 0, radians(3))):
        pallet(0, 0.40, 0, 0, 20)
    solid((1.25, 0.88, 0.72), (0, 0, 0.36))
    solid((1.25, 0.36, 0.78), (0.03, -0.62, 0.39))


def tyre(loc, rot, s=1.0, squash=1.0):
    prof = [(0.185, 0.075), (0.215, 0.095), (0.262, 0.098), (0.296, 0.078), (0.306, 0.045), (0.300, 0.012), (0.300, -0.012), (0.306, -0.045), (0.296, -0.078), (0.262, -0.098), (0.215, -0.095), (0.185, -0.075), (0.20, -0.05), (0.27, -0.06), (0.27, 0.06), (0.20, 0.05), (0.185, 0.075)]
    with group(loc, rot, s):
        hoop(prof[:-1], "MAT_Rubber", 16)


@asset("KC_PilaNeumaticos", "Pila de pneumàtics", "carrer", "arrabal", True, 6000)
def neumaticos():
    rng = Random(5)
    for x, y, n in ((-0.32, 0.10, 4), (0.36, 0.16, 3)):
        for i in range(n):
            tyre((x + rng.uniform(-0.05, 0.05), y + rng.uniform(-0.05, 0.05), 0.098 + i * 0.196), (0, 0, rng.uniform(0, 3)))
    tyre((0.38, 0.13, 0.70), (radians(9), radians(-6), 0))
    tyre((-0.02, -0.42, 0.10), (0, 0, 1), 1.02)
    tyre((0.62, -0.36, 0.268), (radians(68), 0, radians(20)), 0.95)
    dry_plant(-0.02, -0.42, 0.0, 0.34, 3, LEAF, 7)
    solid((0.66, 0.66, 0.78), (-0.32, 0.10, 0.39))
    solid((0.66, 0.66, 0.80), (0.36, 0.16, 0.40))
    solid((1.25, 0.60, 0.22), (0.28, -0.42, 0.11))


def spoke_wheel(x, y, r, lean=0.0, n=10):
    """Roda de carro: llanda de ferro, corba de fusta i radis tornejats."""
    with group((x, y, r), (0, pi / 2 + lean, 0)):
        hoop([(r - 0.012, -0.03), (r, -0.03), (r, 0.03), (r - 0.012, 0.03)], RUST, 26)
        hoop([(r - 0.075, -0.024), (r - 0.012, -0.027), (r - 0.012, 0.027), (r - 0.075, 0.024)], GREY_WOOD, 26)
        turn([(0, -0.12), (0.045, -0.12), (0.055, -0.08), (0.085, -0.05), (0.09, 0.05), (0.055, 0.08), (0.045, 0.12), (0, 0.12)], GREY_WOOD, segs=12)
        for z in (-0.085, 0.07):
            turn([(0.04, 0), (0.062, 0), (0.062, 0.018), (0.04, 0.018)], RUST, (0, 0, z), segs=12)
        for i in range(n):
            a = tau * (i + 0.5) / n
            bar((0.07 * cos(a), 0.07 * sin(a), 0), ((r - 0.06) * cos(a), (r - 0.06) * sin(a), 0), 0.036, 0.028, GREY_WOOD, 0.004)


@asset("KC_CarroMadera", "Carro de mà de fusta", "carrer", "arrabal", True, 5000)
def carro():
    r = 0.44
    for s in (-1, 1):
        spoke_wheel(s * 0.62, 0.12, r)
    cyl(0.022, 1.34, (0, 0.12, r), RUST, (0, pi / 2, 0), 10)
    box((1.0, 0.09, 0.10), (0, 0.12, r + 0.055), GREY_WOOD, 0.006)
    with group((0, 0.12, r + 0.10), (radians(5), 0, 0)):
        for s in (-1, 1):
            # Travesser que es prolonga en mànec corbat cap al davant
            pipe([(s * 0.42, 0.85, 0.035), (s * 0.42, -0.85, 0.035), (s * 0.40, -1.30, 0.08), (s * 0.36, -1.62, 0.16)], 0.036, GREY_WOOD, 0.3, 8, 4, 0.024)
            for y in (-0.70, 0.0, 0.76):
                box((0.045, 0.05, 0.50), (s * 0.475, y, 0.26), GREY_WOOD, 0.004, (0, radians(s * 6), 0))
            for z in (0.17, 0.33, 0.475):
                box((0.022, 1.62 if z < 0.4 or s < 0 else 1.0, 0.115), (s * (0.437 + z * 0.10), 0.03 if z < 0.4 or s < 0 else 0.33, z), PLANKS, 0.003, (0, radians(s * 6), 0))
        for i in range(8):
            box((0.90, 0.196, 0.024), (0, -0.69 + i * 0.205, 0.083), GREY_WOOD, 0.003)
        for z in (0.17, 0.32):
            box((0.95, 0.022, 0.125), (0, 0.775, z), PLANKS, 0.003)
        # Càrrega: sacs i una manta plegada
        cushion((0.62, 0.42, 0.26), (-0.06, 0.48, 0.095), "MAT_SackCloth", 0.7, r=0.1, seed=3)
        cushion((0.54, 0.38, 0.22), (0.10, 0.08, 0.095), "MAT_SackCloth", 0.7, (0, 0, 0.5), r=0.09, seed=5)
        cushion((0.50, 0.40, 0.14), (-0.12, -0.42, 0.095), CLOTH, 0.4, (0, 0, -0.15), r=0.05, seed=9)
    box((0.05, 0.05, 0.50), (0, -0.66, 0.245), GREY_WOOD, 0.004, (radians(-4), 0, 0))
    solid((1.36, 0.88, 0.60), (0, 0.12, 0.44))
    solid((1.0, 1.75, 0.62), (0, 0.12, 0.80))
