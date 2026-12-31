"""Segona Gran Horda, els vehicles: el camió que rebenta portes, la moto i el carro de guerra.

Tots tres miren a -Y. Cap és com va sortir de fàbrica: motor a l'aire, cuirassa de xapa i banyes al morro.
"""
from hor_parts import *  # noqa: F401,F403
from hor_parts import A

GLASS = "MAT_GlassDirty"


def hull(stations, mat, seed=0, dent=0.03, angle=32.0, rnd=0.10, name="Buc"):
    """Buc de planxa: `stations` [(y, mitja amplada de baix, mitja amplada de dalt, z0, z1)], amb cops."""
    rows = []
    for y, wb, wt, z0, z1 in stations:
        r = min(rnd, (z1 - z0) * 0.3)
        half = [(wb - r, z0), (wb, z0 + r), (wb + (wt - wb) * 0.5 + 0.012, (z0 + z1) / 2), (wt, z1 - r), (wt - r * 0.3, z1 - r * 0.3), (wt - r, z1), (wt * 0.4, z1 + 0.02)]
        ring_ = [Vector((x, y, z)) for x, z in half] + [Vector((-x, y, z)) for x, z in reversed(half)]
        rows.append([p + noise.noise_vector(p * 1.4 + Vector((seed * 3.7, 0, 1))) * dent for p in ring_])
    obj = add(loft(rows, name, mat))
    L._shade(obj, angle)
    return obj


def exhaust(pts, r, mat=RAIL, smoke=True):
    pipe(pts, r, mat, r * 2.2, 10)
    p, q = Vector(pts[-1]), Vector(pts[-2])
    d = (p - q).normalized()
    pipe([p - d * 0.02, p + d * 0.14], r * 1.05, CAST, 0.0, 10, 1, r * 1.55)
    if smoke:
        anchor("smoke", tuple(p + d * 0.2))


@asset("HOR_CamionAriete", "Camió ariet", "vehicle", "horda", budget=26000)
def camion():
    """Camió de 8,6 m amb una biga d'ariet, crani d'acer i banyes de xapa; la caixa porta parapets i foc."""
    rng = Random(21)
    # Bastidor i rodes
    for q in (-1, 1):
        ibeam((q * 0.46, -3.05, 0.86), (q * 0.46, 3.55, 0.86), 0.26, 0.14, MELT)
    for y in (-2.10, 1.45, 2.60):
        cyl(0.075, 2.1, (0, y, 0.55), RUST, (0, pi / 2, 0), 8)
        ball(0.20, (0, y, 0.55), CAST, segs=10)
        for q in (-1, 1):
            A.beam((q * 0.46, y - 0.45, 0.76), (q * 0.46, y + 0.45, 0.76), 0.10, 0.09, SLEEPER)
            x = q * (1.05 if y < 0 else 1.02)
            big_tyre((x, y, 0.54), 0.56, 0.34, 22)
            rim_wheel(x + q * 0.07, y, 0.54, 0.36, q)
            for i in range(5):
                a = tau * i / 5 + y
                spike((x + q * 0.05, y + 0.17 * cos(a), 0.54 + 0.17 * sin(a)), (q * 1.52, y + 0.10 * cos(a), 0.54 + 0.10 * sin(a)), 0.034, RAIL, 0.15, 5)
            solid((0.38, 1.1, 1.1), (x, y, 0.55))
    # Morro: radiador, capó obert de costats i motor a l'aire
    box((0.92, 1.35, 0.55), (0, -2.35, 1.20), CAST, 0.04)
    for q in (-1, 1):
        for i in range(4):
            y = -2.82 + 0.32 * i
            pipe([(q * 0.42, y, 1.38), (q * 0.66, y, 1.40), (q * 0.74, y + 0.05, 1.28)], 0.042, RUST, 0.07, 7, 2)
            box((0.12, 0.20, 0.16), (q * 0.42, y, 1.42), RAIL, 0.02)
        pipe([(q * 0.74, -2.85, 1.28), (q * 0.75, -1.72, 1.26), (q * 1.02, -1.55, 1.30), (q * 1.06, -1.45, 1.55), (q * 1.06, -1.28, 3.10), (q * 1.12, -1.05, 3.45)], 0.075, RAIL, 0.16, 10)
        pipe([(q * 1.12, -1.07, 3.43), (q * 1.16, -0.92, 3.62)], 0.08, CAST, 0, 10, 1, 0.12)
        anchor("smoke", (q * 1.16, -0.9, 3.7))
        # Parafangs
        rows = []
        for i in range(11):
            t = radians(-8 + 176 * i / 10)
            rows.append([(q * w, -2.10 + 0.70 * cos(t) * k, 0.60 + 0.66 * sin(t) * k) for w, k in ((0.80, 1.0), (1.22, 1.0), (1.27, 0.94), (1.24, 0.94), (1.20, 0.97), (0.80, 0.97))])
        L._shade(add(loft(rows, "Parafang", RED if q < 0 else "MAT_CarRust")), 40.0)
    hull([(-3.02, 0.56, 0.50, 1.42, 1.74), (-2.4, 0.60, 0.55, 1.44, 1.84), (-1.65, 0.68, 0.62, 1.44, 1.94)], RED, 4, 0.05)
    hull([(-3.10, 0.60, 0.55, 0.92, 1.80), (-2.98, 0.60, 0.55, 0.92, 1.80)], RUST, 5, 0.02)
    # Cabina, amb reixes en lloc de vidres
    hull([(-1.70, 1.04, 1.00, 0.98, 1.92), (-1.60, 1.08, 1.04, 0.96, 1.96), (-0.35, 1.08, 1.04, 0.96, 1.96), (-0.28, 1.04, 1.00, 0.98, 1.94)], "MAT_CarRust", 6, 0.05)
    box((1.92, 1.20, 0.05), (0, -0.98, 1.955), DARK, 0.0)
    for x in (-0.95, 0.95):
        A.beam((x, -1.62, 1.90), (x * 0.93, -1.30, 2.74), 0.09, 0.10, RED)
        A.beam((x, -0.36, 1.90), (x * 0.95, -0.36, 2.74), 0.09, 0.10, "MAT_CarRust")
        A.beam((x, -0.95, 1.90), (x * 0.94, -0.90, 2.74), 0.07, 0.07, "MAT_CarRust")
    hull([(-1.46, 0.94, 0.88, 2.70, 2.80), (-1.30, 0.98, 0.90, 2.68, 2.88), (-0.36, 0.98, 0.90, 2.68, 2.88), (-0.28, 0.94, 0.88, 2.70, 2.82)], RED, 7, 0.05)
    for x in (-0.45, 0.42):
        box((0.55, 0.50, 0.16), (x, -0.80, 2.02), "MAT_CarSeat", 0.04)
        box((0.55, 0.12, 0.62), (x, -0.52, 2.30), "MAT_CarSeat", 0.04, (-0.12, 0, 0))
    ring(0.21, 0.018, (-0.45, -1.22, 2.24), DARK, (0.9, 0, 0), 16, 5)
    bar((-0.45, -1.22, 2.24), (-0.45, -1.42, 1.98), 0.035, 0.035, DARK, 0)
    box((1.70, 0.03, 0.48), (0, -0.33, 2.32), SHEET, 0.0)
    for i in range(9):
        x = -0.80 + 0.20 * i
        bar((x, -1.62, 1.95), (x * 0.94, -1.32, 2.70), 0.022, 0.022, RAIL, 0)
    A.beam((-0.92, -1.49, 2.30), (0.92, -1.49, 2.33), 0.05, 0.05, RAIL)
    for q in (-1, 1):
        scrap(1.22, 0.55, (q * 1.06, -0.98, 2.18), SHEET if q < 0 else TIN_RUST, (0, 0, pi / 2), 12 + q, 0.03, 0.14)
        box((0.42, 0.62, 0.06), (q * 1.02, -0.98, 0.70), RUST, 0.0)      # estrep
        A.beam((q * 0.5, -0.98, 0.78), (q * 1.0, -0.98, 0.72), 0.06, 0.08, RUST)
        bull_mark("w" if q < 0 else "e", -0.98, 1.125, 1.46, 0.68, WHITE, 0.008, 0.07)
    solid((2.2, 1.45, 2.0), (0, -0.98, 1.85))
    solid((1.6, 1.5, 1.05), (0, -2.4, 1.35))
    # Ariet: biga doble amb cap de foneria i puntals fins al bastidor
    for q in (-1, 1):
        ibeam((q * 0.20, -1.9, 0.80), (q * 0.16, -4.05, 0.92), 0.34, 0.20, RUST)
        A.beam((q * 0.55, -3.0, 0.90), (q * 0.22, -3.95, 0.92), 0.12, 0.14, MELT)
    for y in (-3.35, -3.75):
        for z in (0.70, 1.10):
            box((0.62, 0.10, 0.06), (0, y, z), RAIL, 0.0)
        for q in (-1, 1):
            box((0.05, 0.10, 0.44), (q * 0.30, y, 0.90), RAIL, 0.0)
    with group((0, -4.05, 0.92), (pi / 2, 0, 0)):
        turn([(0, -0.10), (0.30, -0.10), (0.34, 0.0), (0.34, 0.20), (0.28, 0.24), (0.30, 0.34), (0.22, 0.52), (0.10, 0.62), (0, 0.64)], CAST, segs=12, angle=30)
        for i in range(6):
            a = tau * i / 6 + 0.26
            spike((0.28 * cos(a), 0.28 * sin(a), 0.10), (0.46 * cos(a), 0.46 * sin(a), 0.34), 0.05, RAIL, 0.05, 5)
    solid((0.75, 1.7, 0.75), (0, -3.85, 0.95))
    # Para-xocs en falca, cadenes i crani d'acer amb banyes gegants
    for q in (-1, 1):
        ibeam((q * 0.10, -3.42, 0.62), (q * 1.32, -2.92, 0.62), 0.30, 0.14, RUST)
        for i in range(3):
            x = 0.45 + 0.36 * i
            spike((q * x, -3.32 + 0.20 * i, 0.62), (q * (x + 0.10), -3.80 + 0.20 * i, 0.60), 0.06, RAIL, 0.1, 5)
        big_horn([(q * 0.42, -3.08, 1.78), (q * 1.10, -3.15, 1.86), (q * 1.62, -3.45, 2.25), (q * 1.50, -3.95, 2.92)], 0.21, 0.025, 7, (SHEET, BONE, BONE), 10)
        chain((q * 1.10, -3.02, 0.76), (q * 0.36, -3.55, 1.12), 0.16, 0.13)
        turn([(0, -0.02), (0.13, -0.02), (0.14, 0.03), (0, 0.0)], RAIL, (q * 0.78, -3.02, 1.42), (pi / 2, 0, 0), 12)
        turn([(0, 0.0), (0.12, 0.01), (0, 0.045)], YELLOW if q < 0 else "MAT_CarLens", (q * 0.78, -3.03, 1.42), (pi / 2, 0, 0), 12)
        A.beam((q * 0.55, -3.0, 1.35), (q * 0.80, -2.98, 1.40), 0.05, 0.05, RUST)
    bull_skull((0, -3.18, 1.86), 1.75, 0.0, 0.55, SHEET, RAIL, tilt=0.16)
    # Caixa: terra, parapets de portes i xapa, punxes, pneumàtics
    zb = 1.16
    for x in (-1, 1):
        ibeam((x * 1.05, -0.12, zb - 0.06), (x * 1.05, 3.72, zb - 0.06), 0.14, 0.10, RUST)
    for i in range(16):
        box((2.32 + 0.05 * (i % 3), 0.232, 0.05), (0.012 * (i % 2), 0.0 + 0.243 * i, zb + 0.03 + 0.003 * (i % 2)), GREY if i % 4 else PLANKS, 0.0)
    solid((2.35, 3.9, 0.30), (0, 1.80, zb - 0.09))
    zf = zb + 0.055
    for q in (-1, 1):
        face = "e" if q > 0 else "w"
        for y in (-0.02, 1.25, 2.50, 3.66):
            ibeam((q * 1.14, y, zb - 0.10), (q * 1.17, y, zf + 1.18), 0.09, 0.08, MELT)
        for i, (y, w, h, m_) in enumerate(((0.55, 1.35, 0.98, SHEET), (1.78, 1.22, 0.86, "MAT_CarRust"), (3.02, 1.30, 1.05, OCHRE)) if q > 0 else ((0.58, 1.30, 1.02, OCHRE), (1.85, 1.30, 0.92, TIN_RUST), (3.05, 1.22, 0.85, SHEET))):
            scrap(w, h, (q * 1.215, y, zf + 0.42), m_, (0, 0.03 * (i - 1), pi / 2), 40 + i + 5 * q, 0.035, 0.09)
        A.beam((q * 1.16, -0.05, zf + 0.92), (q * 1.16, 3.70, zf + 0.96), 0.07, 0.10, SLEEPER)
        for i in range(5):
            y = 0.25 + 0.80 * i
            spike((q * 1.12, y, zf + 0.72), (q * (1.72 + 0.08 * (i % 2)), y - 0.12, zf + 1.12), 0.05, SLEEPER if i % 2 else RAIL, 0.35)
        chain((q * 1.30, 0.10, zf + 0.60), (q * 1.30, 3.45, zf + 0.62), 0.30, 0.17)
        A.tyre((q * 1.29, 1.22 + 0.5 * q, zb - 0.02), (0, pi / 2, 0), 0.36, 0.16)
        solid((0.14, 3.8, 1.05), (q * 1.18, 1.82, zf + 0.5))
    for q in (-1, 1):       # darrere obert, amb un graó
        spike((q * 1.12, 3.68, zf + 0.9), (q * 1.22, 3.85, zf + 1.95), 0.06, SLEEPER, 0.35)
        chain((q * 1.0, 3.72, zb), (q * 0.78, 3.95, 0.52), 0.0, 0.10)
    box((1.75, 0.28, 0.06), (0, 3.95, 0.50), RUST, 0.0)
    # Damunt: braser, sacs, bidó, arpó i estendard de capot
    A.drum(-0.62, 0.42, zf, RED, 0.72, 0.28)
    fire_bowl(-0.62, 0.42, zf + 0.72, 0.36, 0.72, 5)
    solid((0.6, 0.6, 1.0), (-0.62, 0.42, zf + 0.5))
    A.pole((0.92, 0.10, zf), (0.98, 0.16, zf + 3.35), 0.045, SLEEPER)
    A.beam((0.90, 0.14, zf + 3.12), (0.98, 1.62, zf + 3.18), 0.04, 0.05, PLANKS)
    hang([(0.97, 0.22, zf + 3.12), (0.98, 0.9, zf + 3.14), (0.98, 1.56, zf + 3.15)], lambda a: 1.35 - 0.45 * a, CAPE, (1, 0, 0), 4, 0.07, 6, 0.28)
    horn((0.98, 0.16, zf + 3.30), (0.70, 0.10, zf + 3.75), 0.045, (-0.13, 0, -0.03), BONE, 6)
    horn((0.98, 0.16, zf + 3.30), (1.30, 0.10, zf + 3.75), 0.045, (0.13, 0, -0.03), BONE, 6)
    for i, (x, y, r) in enumerate(((0.55, 3.25, 0.2), (-0.50, 3.10, 1.2))):
        A.tyre((x, y, zf + 0.12), (0, 0, r), 0.36, 0.23)
    A.tyre((0.56, 3.24, zf + 0.34), (0.05, 0, 0.8), 0.36, 0.23)
    # Trabuc de pneumàtics: ballesta de fulles sobre pal
    A.pole((0, 2.10, zf - 0.02), (0, 2.08, zf + 1.18), 0.075, RUST)
    for q in (-1, 1):
        A.beam((q * 0.55, 2.10, zf + 0.03), (0, 2.09, zf + 0.62), 0.06, 0.07, SLEEPER)
    A.beam((0, 1.05, zf + 1.36), (0, 2.95, zf + 1.18), 0.12, 0.14, SLEEPER)
    for k, w in enumerate((1.0, 0.78, 0.52)):
        pipe([(-w, 1.42 + 0.10 * k, zf + 1.36), (-w * 0.5, 1.18 + 0.06 * k, zf + 1.37), (0, 1.12 + 0.04 * k, zf + 1.38), (w * 0.5, 1.18 + 0.06 * k, zf + 1.37), (w, 1.42 + 0.10 * k, zf + 1.36)], 0.028, RAIL, 0.25, 6)
    for q in (-1, 1):
        cable((q * 0.99, 1.42, zf + 1.36), (0, 2.45, zf + 1.31), 0.01, 0.010, ROPE)
    spike((0, 2.50, zf + 1.33), (0, 0.55, zf + 1.50), 0.035, RAIL, 0.12, 6)
    solid((0.35, 1.9, 1.5), (0, 2.0, zf + 0.75))
    anchor("npc", (0.05, 3.25, zf + 0.1), 180)
    anchor("light", (0, -3.6, 1.6))


@asset("HOR_MotoGuerra", "Moto de guerra", "vehicle", "horda", budget=15000)
def moto():
    """Moto de 2,7 m amb crani al manillar, motor en V i roda de camió al darrere; recolzada al cavallet."""
    yf, yr = -1.12, 0.82
    with group((0, 0, 0), (0, radians(7), 0)):
        big_tyre((0, yf, 0.36), 0.37, 0.15)
        big_tyre((0, yr, 0.40), 0.41, 0.30)
        spoked(0, yf, 0.36, 0.225)
        for q in (-1, 1):
            rim_wheel(q * 0.09, yr, 0.40, 0.26, q)
            for i in range(7):       # tacs i punxes de la roda del darrere
                a = tau * i / 7 + 0.2 * q
                spike((q * 0.11, yr + 0.33 * cos(a), 0.40 + 0.33 * sin(a)), (q * 0.24, yr + 0.37 * cos(a), 0.40 + 0.37 * sin(a)), 0.024, RAIL, 0.1, 4)
        # Quadre de tub i forquilla llarga
        for q in (-1, 1):
            pipe([(0, -0.52, 0.98), (q * 0.13, -0.42, 0.45), (q * 0.15, -0.15, 0.22), (q * 0.15, 0.36, 0.24), (q * 0.17, yr, 0.40)], 0.024, RUST, 0.12, 8)
            pipe([(0, -0.52, 1.02), (q * 0.08, -0.10, 0.92), (q * 0.15, 0.32, 0.72), (q * 0.17, yr, 0.42)], 0.024, RUST, 0.12, 8)
            pipe([(q * 0.10, -0.52, 1.10), (q * 0.105, -0.80, 0.72), (q * 0.105, yf, 0.36)], 0.024, RAIL, 0.05, 8)
            cyl(0.036, 0.30, (q * 0.105, -0.93, 0.575), CAST, (radians(-41), 0, 0), 8)
            # Manillar alt de banyes
            pipe([(q * 0.03, -0.50, 1.10), (q * 0.12, -0.52, 1.18), (q * 0.36, -0.44, 1.36), (q * 0.47, -0.16, 1.32)], 0.017, RAIL, 0.10, 8)
            pipe([(q * 0.425, -0.275, 1.335), (q * 0.475, -0.147, 1.318)], 0.027, HIDE, 0, 8)
            horn((q * 0.473, -0.155, 1.319), (q * 0.62, -0.06, 1.46), 0.024, (q * 0.05, 0.02, -0.03), HORN, 6)
        for z, y in ((1.10, -0.53), (0.95, -0.655)):
            box((0.28, 0.09, 0.05), (0, y, z), CAST, 0.01, (radians(-41), 0, 0))
        cyl(0.045, 0.24, (0, -0.52, 1.00), CAST, (radians(-30), 0, 0), 10)
        # Motor en V amb aletes
        box((0.30, 0.52, 0.28), (0, 0.02, 0.38), CAST, 0.05)
        turn([(0, 0), (0.15, 0), (0.16, 0.03), (0.10, 0.06), (0, 0.065)], GOLD, (0.15, -0.05, 0.40), (0, pi / 2, 0), 14)
        turn([(0, 0), (0.12, 0), (0.13, 0.03), (0.08, 0.06), (0, 0.065)], RAIL, (-0.15, 0.02, 0.40), (0, -pi / 2, 0), 14)
        for y, a in ((-0.14, -0.42), (0.17, 0.42)):
            with group((0, y, 0.48), (-a, 0, 0)):
                cyl(0.075, 0.34, (0, 0, 0.16), CAST, segs=12)
                for i in range(6):
                    box((0.21, 0.20, 0.014), (0, 0, 0.06 + 0.040 * i), RAIL, 0.0)
                box((0.18, 0.17, 0.08), (0, 0, 0.35), GOLD if a < 0 else RUST, 0.02)
        turn([(0, 0), (0.09, 0), (0.095, 0.05), (0, 0.06)], RAIL, (0.07, 0.02, 0.66), (0, pi / 2, 0), 12)
        # Escapaments
        pipe([(0.09, -0.24, 0.72), (0.20, -0.36, 0.62), (0.21, -0.28, 0.34), (0.23, 0.30, 0.30), (0.25, 1.10, 0.52)], 0.036, RAIL, 0.12, 9)
        pipe([(0.25, 1.08, 0.515), (0.25, 1.28, 0.575)], 0.038, CAST, 0, 9, 1, 0.065)
        pipe([(0.09, 0.28, 0.72), (0.21, 0.34, 0.60), (0.24, 0.50, 0.46), (0.26, 1.05, 0.66)], 0.034, RUST, 0.10, 9)
        pipe([(0.26, 1.03, 0.655), (0.26, 1.22, 0.72)], 0.036, CAST, 0, 9, 1, 0.060)
        # Dipòsit pintat, seient de pell i parafang
        core(body_surf([(-0.50, 0.99, .04, .05), (-0.44, 1.00, .11, .09), (-0.22, 0.99, .165, .125), (0.02, 0.93, .14, .10), (0.12, 0.88, .06, .05)], 0.85), 1.0, RED, 12, 16)
        bull_mark("e", -0.20, 0.164, 0.985, 0.14, WHITE, 0.006, 0.05)
        bull_mark("w", -0.20, 0.164, 0.985, 0.14, WHITE, 0.006, 0.05)
        turn([(0, 0), (0.04, 0), (0.045, 0.02), (0, 0.03)], GOLD, (0, -0.24, 1.105), segs=10)
        cushion((0.34, 0.44, 0.13), (0, 0.30, 0.80), HIDE, 0.3, (0.05, 0, 0), r=0.05, wrinkle=0.008, n=7, seed=2)
        cushion((0.28, 0.12, 0.30), (0, 0.54, 0.94), HIDE, 0.25, (-0.25, 0, 0), r=0.04, wrinkle=0.006, n=6, seed=3)
        rows = []
        for i in range(12):
            t = radians(28 + 135 * i / 11)
            rows.append([(x, yr - 0.47 * k * cos(t), 0.40 + 0.47 * k * sin(t)) for x, k in ((-0.20, 0.93), (-0.17, 1.0), (0.17, 1.0), (0.20, 0.93), (0.16, 0.975), (-0.16, 0.975))])
        L._shade(add(loft(rows, "Parafang", "MAT_CarRust")), 40.0)
        # Respatller de banyes, alforges, llança amb capot
        for q in (-1, 1):
            pipe([(q * 0.17, yr, 0.44), (q * 0.20, 0.72, 0.85), (q * 0.13, 0.86, 1.10), (q * 0.09, 0.92, 1.58)], 0.017, RUST, 0.08, 7)
            horn((q * 0.09, 0.92, 1.52), (q * 0.40, 0.95, 1.98), 0.038, (q * 0.13, 0, -0.03), BONE, 7)
            cushion((0.13, 0.44, 0.30), (q * 0.30, 0.82, 0.72), HIDE if q < 0 else HIDE_PALE, 0.25, (0, -0.05 * q, 0), r=0.04, wrinkle=0.01, n=6, seed=5 + q)
            bar((q * 0.17, 0.72, 0.87), (q * 0.30, 0.76, 0.84), 0.03, 0.05, HIDE, 0)
            for y in (0.70, 0.94):
                box((0.012, 0.035, 0.28), (q * 0.375, y, 0.73), DARK, 0.0)
        for z in (1.10, 1.50):
            bar((-0.12, 0.86 + (z - 1.10) * 0.13, z), (0.12, 0.86 + (z - 1.10) * 0.13, z), 0.02, 0.02, RUST, 0)
        A.pole((0.23, 0.55, 0.62), (0.19, 0.98, 2.55), 0.018, PLANKS)
        for t in (0.10, 0.45):
            lash(Vector((0.23, 0.55, 0.62)).lerp(Vector((0.19, 0.98, 2.55)), t), (0, 0.2, 1), 0.024, 0.06, ROPE)
        spike((0.19, 0.975, 2.50), (0.18, 1.04, 2.86), 0.040, RAIL, 0.6, 4)
        hang([(0.196, 0.93, 2.42), (0.19, 1.18, 2.40), (0.19, 1.45, 2.36)], lambda a: 0.75 - 0.35 * a, CAPE, (1, 0, 0), 2, 0.05, 4, 0.30)
        bar((0.195, 0.93, 2.43), (0.19, 1.46, 2.37), 0.016, 0.016, PLANKS, 0)
        # Davant: crani amb far, punxes i cadena
        bull_skull((0, -0.76, 1.04), 0.68, 0.0, 0.85, paint=RED, tilt=0.15)
        A.beam((0, -0.55, 1.08), (0, -0.74, 1.08), 0.06, 0.06, CAST)
        turn([(0, -0.10), (0.07, -0.08), (0.095, 0.0), (0.085, 0.01), (0, 0.0)], CAST, (0, -0.86, 0.74), (pi / 2, 0, 0), 14)
        turn([(0, 0), (0.082, 0.002), (0, 0.03)], "MAT_CarLens", (0, -0.862, 0.74), (pi / 2, 0, 0), 12)
        bar((0, -0.77, 0.74), (0, -0.70, 0.93), 0.03, 0.03, CAST, 0)
        for q in (-1, 1):
            bar((q * 0.02, -0.78, 0.76), (q * 0.10, -0.80, 0.72), 0.02, 0.02, CAST, 0)
            chain((q * 0.13, -0.66, 0.92), (q * 0.16, -0.10, 0.55), 0.12, 0.055)
            pipe([(q * 0.13, -0.05, 0.27), (q * 0.36, -0.08, 0.29)], 0.018, CAST, 0, 6)      # estreps
        chain((-0.13, 0.05, 0.47), (-0.17, yr - 0.05, 0.50), 0.02, 0.05)
        chain((-0.13, 0.05, 0.31), (-0.17, yr - 0.05, 0.30), 0.02, 0.05)
    # El cavallet toca a terra pel costat on s'inclina
    A.beam((0.16, 0.10, 0.25), (0.42, 0.02, 0.0), 0.03, 0.035, RUST)
    box((0.10, 0.10, 0.02), (0.42, 0.02, 0.01), RUST, 0.0)
    solid((0.75, 2.6, 1.25), (0.08, -0.05, 0.62))
    anchor("light", (0.09, -1.15, 0.75))


@asset("HOR_CarroGuerra", "Carro de guerra", "vehicle", "horda", budget=17000)
def carro_guerra():
    """Carro de dues rodes i 5,6 m amb barana de capó, fulles als eixos i timó amb jou; el puntal l'aguanta sol."""
    zd = 0.78
    cyl(0.055, 2.25, (0, 0.35, 0.68), RUST, (0, pi / 2, 0), 8)
    for q in (-1, 1):
        # Roda de radis: llanda de tractor amb pneumàtic prim i fulles que giren
        x = q * 1.02
        big_tyre((x, 0.35, 0.68), 0.70, 0.17, 28)
        ring(0.45, 0.035, (x, 0.35, 0.68), RAIL, (0, pi / 2, 0), 24, 6)
        for i in range(8):
            a = tau * i / 8 + 0.2
            bar((x, 0.35 + 0.06 * cos(a), 0.68 + 0.06 * sin(a)), (x, 0.35 + 0.45 * cos(a), 0.68 + 0.45 * sin(a)), 0.035, 0.05, RUST, 0)
        turn([(0, 0.16), (0.05, 0.15), (0.10, 0.06), (0.12, -0.08), (0, -0.08)], CAST, (x, 0.35, 0.68), (0, q * pi / 2, 0), 12)
        for i in range(3):
            a = tau * i / 3 + 0.5
            spike((x + q * 0.08, 0.35 + 0.05 * cos(a), 0.68 + 0.05 * sin(a)), (q * 1.68, 0.35 + 0.17 * cos(a), 0.68 + 0.17 * sin(a)), 0.036, RAIL, 0.55, 4)
        solid((0.22, 1.35, 1.35), (x, 0.35, 0.68))
        ibeam((q * 0.55, -0.75, zd - 0.08), (q * 0.55, 1.35, zd - 0.08), 0.13, 0.10, MELT)
    for i in range(9):
        box((1.62 + 0.04 * (i % 2), 0.232, 0.05), (0, -0.66 + 0.243 * i, zd), GREY if i % 3 else PLANKS, 0.0)
    solid((1.65, 2.2, 0.22), (0, 0.31, zd - 0.08))
    zf = zd + 0.025
    # Barana corba: planxes de cotxe, més alta al davant, oberta per darrere
    def rail(u, v, off=0.0):
        a = -pi / 2 + (u - 0.5) * pi * 1.0
        ca, sa = cos(a), sin(a)
        x = (0.80 + off + 0.10 * v) * abs(ca) ** 0.6 * (1 if ca > 0 else -1)
        y = 1.30 * (2 * abs(u - 0.5)) ** 2.2 - 0.72 + (-off - 0.16 * v) * max(0.0, -sa) ** 0.6
        h = 0.62 + 0.52 * max(0.0, 1 - 2 * abs(u - 0.5)) ** 0.7
        return Vector((x, y, zf - 0.05 + (h + 0.05) * v))
    mats = (OCHRE, "MAT_CarRust", RED, RED, SHEET, "MAT_CarRust")
    n = len(mats)
    for i in range(n):
        sheet(lambda u, v, i=i: rail((i - 0.04 + 1.08 * u) / n if 0 < i < n - 1 else (i + u) / n, v, 0.012 * (i % 2)) + noise.noise_vector(rail((i + u) / n, v) * 1.8) * 0.035, 6, 4, 0.02, mats[i], 40.0)
    pipe([rail(i / 30, 1.0) for i in range(31)], 0.035, SLEEPER, 0.0, 6)
    for i in range(7):
        u = i / 6
        A.beam(rail(u, 0.0, -0.05), rail(u, 1.0, -0.03), 0.05, 0.05, RUST)
    for q in (-1, 1):
        solid((0.12, 1.4, 0.75), (q * 0.86, 0.55, zf + 0.36))
    solid((1.75, 0.45, 1.15), (0, -0.62, zf + 0.55))
    # Crani, banyes i estendards
    bull_skull((0, -0.98, zf + 1.02), 1.25, 0.0, paint=RED, tilt=0.12)
    A.beam((0, -0.78, zf + 0.70), (0, -0.90, zf + 1.05), 0.08, 0.08, SLEEPER)
    for q in (-1, 1):
        big_horn([rail(0.5 + 0.17 * q, 0.75, 0.03), rail(0.5 + 0.17 * q, 0.9, 0.0) + Vector((q * 0.45, -0.30, 0.05)), rail(0.5 + 0.17 * q, 1.0) + Vector((q * 0.72, -0.62, 0.42)), rail(0.5 + 0.17 * q, 1.0) + Vector((q * 0.55, -0.85, 0.98))], 0.105, 0.015, 6, (BONE,), 8)
        for i in range(3):
            p = rail(0.5 + q * (0.27 + 0.08 * i), 0.55)
            spike(p, p + Vector((q * 0.42, -0.10, 0.18)), 0.036, RAIL if i % 2 else SLEEPER, 0.3, 5)
        # Tiges amb capots al vent
        A.pole((q * 0.72, 1.18, zf - 0.02), (q * 0.80, 1.42, zf + 2.15), 0.028, PLANKS)
        horn((q * 0.80, 1.42, zf + 2.10), (q * 1.02, 1.50, zf + 2.42), 0.03, (q * 0.08, 0, -0.02), BONE, 6)
        horn((q * 0.80, 1.42, zf + 2.10), (q * 0.58, 1.50, zf + 2.42), 0.03, (-q * 0.08, 0, -0.02), BONE, 6)
        A.beam(rail(0.5 + q * 0.5, 0.8), (q * 0.75, 1.24, zf + 0.62), 0.04, 0.04, RUST)
        bar((q * 0.79, 1.38, zf + 2.02), (q * 0.82, 2.18, zf + 1.92), 0.022, 0.022, PLANKS, 0)
        hang([(q * 0.79, 1.40, zf + 2.00), (q * 0.80, 1.78, zf + 1.96), (q * 0.82, 2.16, zf + 1.91)], lambda a: 1.05 - 0.45 * a, CAPE if q < 0 else PINK, (1, 0, 0), 3, 0.06, 4 + q, 0.25)
    # Buirac de llances i espases, escut penjat, cadena
    A.drum(0.55, 0.95, zf, BLUE, 0.55, 0.18, False)
    for i in range(5):
        a = tau * i / 5
        p, d = Vector((0.55 + 0.07 * cos(a), 0.95 + 0.07 * sin(a), zf + 0.40)), Vector((0.10 * cos(a), 0.10 * sin(a), 1.0))
        A.pole(p, p + d * 1.25, 0.014, PLANKS, i)
        spike(p + d * 1.20, p + d * 1.48, 0.030, RAIL, 0.6, 4)
    pelt((0, 0.32, zf + 0.012), (-pi / 2, 0, 0), 0.95, 1.35, HIDE, 5, 0.012, None, 0)
    # Timó, jou i arreus, amb el puntal abaixat
    for q in (-1, 1):
        A.beam((q * 0.50, -0.70, zd - 0.10), (q * 0.05, -2.15, 0.74), 0.10, 0.12, SLEEPER)
    A.beam((0, -1.95, 0.75), (0.02, -3.75, 0.98), 0.11, 0.13, SLEEPER)
    lash((0, -2.12, 0.77), (0, -1, 0.1), 0.10, 0.22, ROPE)
    pts = [(-1.15, -3.55, 1.02), (-0.85, -3.58, 1.16), (-0.50, -3.58, 1.18), (0, -3.58, 1.05), (0.50, -3.58, 1.18), (0.85, -3.58, 1.16), (1.15, -3.55, 1.02)]
    pipe(pts, 0.062, SLEEPER, 0.12, 8)
    lash((0.02, -3.58, 1.02), (1, 0, 0), 0.09, 0.20, ROPE)
    for q in (-1, 1):
        for s_ in (-1, 1):
            x = q * 0.68 + s_ * 0.22
            pipe([(x, -3.58, 1.16), (x + 0.05 * s_, -3.60, 0.92), (x - 0.02 * s_, -3.62, 0.72)], 0.022, HIDE, 0.08, 6)
        ring(0.05, 0.012, (q * 0.68, -3.58, 1.25), GOLD, (0, pi / 2, 0), 10, 5)
        pipe([(q * 0.68, -3.58, 1.24), (q * 0.45, -2.5, 1.05), (q * 0.30, -1.5, 1.30), (q * 0.22, -0.93, zf + 0.98)], 0.012, HIDE, 0.3, 5, 4)
        horn((q * 1.12, -3.55, 1.03), (q * 1.42, -3.70, 1.38), 0.045, (q * 0.12, 0, -0.05), BONE, 6)
    for q in (-1, 1):
        A.beam((0.01, -3.10, 0.90), (q * 0.36, -3.02, 0.0), 0.06, 0.07, RUST)
    solid((2.4, 0.25, 0.45), (0, -3.58, 1.0))
    solid((0.3, 2.6, 0.4), (0, -2.3, 0.8))
    anchor("npc", (0, 0.35, zf))
