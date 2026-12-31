"""La Estación: vagons i locomotora.

Els vehicles corren al llarg de X i ensenyen el costat a -Y. Tenen z = 0 a la banda de
rodament: sobre la via es posen a `RAIL_TOP` = 0,42 m (ancoratge `rail` de la via).
"""
from city_parts import *  # noqa: F401,F403
from kit_via import (BUFFER_Y, CAST, RAILSTEEL, _axlebox, _buffer, _coupling, _steps_iron, _underframe, _wheels, axis_x, axis_y, bx)  # noqa: F401
from mathutils import noise


def _bogie(x, top=0.82):
    for d in (-0.95, 0.95):
        _wheels(x + d, segs=16)
        for s in (-1, 1):
            bx((0.28, 0.17, 0.28), (x + d, s * 1.05, 0.46), CAST, 0.02)
    for s in (-1, 1):
        add(flat("s" if s < 0 else "n", [(x - 1.3, 0.62), (x - 1.3, 0.74), (x - 0.5, 0.80), (x + 0.5, 0.80), (x + 1.3, 0.74), (x + 1.3, 0.62), (x + 0.5, 0.42), (x - 0.5, 0.42)],
                 1.0, 1.08, CAST, "Lateral"))
        for d in (-0.2, 0.0, 0.2):
            cyl(0.075, 0.28, (x + d, s * 1.12, 0.60), CAST, segs=8)
        bx((0.75, 0.24, 0.04), (x, s * 1.12, 0.44), CAST, 0.0)
        bx((0.75, 0.24, 0.04), (x, s * 1.12, 0.76), CAST, 0.0)
    bx((0.42, 2.1, 0.16), (x, 0, top - 0.09), CAST, 0.01)
    cyl(0.3, 0.32, (x, 0, top + 0.08), CAST, segs=12)


def _arched(x0, x1, half, z, rise, mat, t=0.05, n=12, eave=0.05):
    """Sostre bombat al llarg de X."""
    top = [(half + eave) * (2 * i / n - 1) for i in range(n + 1)]

    def ring_(x):
        up = [(x, y, z + rise * (1 - (y / (half + eave)) ** 2) ** 0.75) for y in top]
        return up + [(x, y, q - t) for _, y, q in reversed(up)]
    obj = loft([ring_(x) for x in (x0, x1)], "Sostre", mat)
    L._shade(obj, 32.0)
    return add(obj)


# --- Vagons --------------------------------------------------------------------

@asset("KC_VagonCerrado", "Vagó tancat de mercaderies", "vehicle", "estacion", budget=9500)
def vagon_cerrado():
    length, half, z0, z1 = 8.4, 1.36, 1.17, 3.30
    _underframe(length, (-2.35, 2.35))
    bx((length - 0.1, half * 2, 0.07), (0, 0, z0 - 0.02), "MAT_KcPlanksGrey", 0.0)
    gap = 0.95
    rng = Random(4)
    for s, face in ((-1, "s"), (1, "n")):
        holes = [(0.0, (z0 + z1) / 2 - 0.02, gap * 2, z1 - z0 - 0.16)]
        add(wall(face, -length / 2 + 0.05, length / 2 - 0.05, z0, z1, half - 0.05, half, "MAT_KcPaint", holes, None, 0.0))
        for x in (-4.08, -3.4, -2.72, -2.04, -1.36, 1.36, 2.04, 2.72, 3.4, 4.08):
            f(face, x, half + 0.03, (z0 + z1) / 2, 0.085, 0.07, z1 - z0 - 0.02, "MAT_KcPaint", 0.01)
        for a, b in ((-4.04, -1.40), (1.40, 4.04)):
            add(bar3(place(face, a, half + 0.013, z0 + 0.12), place(face, b, half + 0.013, z1 - 0.62), 0.07, 0.03, "MAT_KcPaint", 0.0))
        # Guies i porta corredissa, encallada a mig camí.
        slide = -1.15 if s < 0 else 0.12
        f(face, 0.55 if s > 0 else -0.55, half + 0.12, z1 - 0.10, 3.9, 0.05, 0.09, CAST, 0.0)
        f(face, 0.55 if s > 0 else -0.55, half + 0.085, z0 + 0.03, 3.9, 0.11, 0.05, CAST, 0.0)
        f(face, slide, half + 0.105, (z0 + z1) / 2 - 0.03, gap * 2 + 0.05, 0.035, z1 - z0 - 0.24, "MAT_KcPaint", 0.0)
        for t in (-2.2, -0.7, 0.8, 2.2):
            f(face, t + (0.55 if s > 0 else -0.55) * 0.5, half + 0.05, z1 - 0.10, 0.07, 0.12, 0.05, CAST, 0.0)
        for t in (-0.7, 0.7):
            f(face, slide + t, half + 0.12, z1 - 0.15, 0.09, 0.075, 0.16, CAST, 0.0)
        for t in (-0.92, -0.31, 0.31, 0.92):
            f(face, slide + t, half + 0.135, (z0 + z1) / 2 - 0.03, 0.07, 0.04, z1 - z0 - 0.28, "MAT_KcPaint", 0.006)
        for z in (z0 + 0.12, z0 + 1.05, z1 - 0.18):
            f(face, slide, half + 0.14, z, gap * 2 + 0.03, 0.03, 0.07, "MAT_KcPaint", 0.0)
        f(face, slide + 0.75, half + 0.175, z0 + 0.95, 0.05, 0.05, 0.42, CAST, 0.006)
        # Respiralls de lamel·les i marques.
        for x in (-3.75, 3.75):
            f(face, x, half + 0.012, z1 - 0.32, 0.5, 0.03, 0.36, DARK, 0.0)
            for i in range(5):
                f(face, x, half + 0.03, z1 - 0.46 + i * 0.07, 0.5, 0.035, 0.022, "MAT_KcPaint", 0.0)
        yaw = 0 if s < 0 else pi
        f(face, -2.72, half + 0.055, z0 + 0.50, 1.44, 0.03, 0.34, "MAT_KcMetalBlack", 0.004)
        text("RN 214 076", place(face, -2.72, half + 0.080, z0 + 0.42), 0.17, "MAT_KcMetalCream", 0.014, (pi / 2, 0, yaw), res=1)
        for x in (-3.9, 3.9):
            _steps_iron(x, s * 1.22, 1.0, 2)
    for face, o in (("e", length / 2), ("w", length / 2)):
        add(wall(face, -half + 0.055, half - 0.055, z0, z1, o - 0.10, o - 0.05, "MAT_KcPaint", (), lambda u: 0.44 * max(0.0, 1 - (u / half) ** 2) ** 0.75, 0.0,
                 tuple(half * t for t in (-0.92, -0.75, -0.5, -0.25, 0, 0.25, 0.5, 0.75, 0.92))))
        for u in (-0.8, 0.0, 0.8):
            f(face, u, o - 0.02, (z0 + z1) / 2, 0.085, 0.07, z1 - z0, "MAT_KcPaint", 0.01)
    ladder("e", 0.42, length / 2 - 0.04, z0 - 0.05, z1 + 0.25, 0.36, CAST)
    _arched(-length / 2 - 0.02, length / 2 + 0.02, half, z1 - 0.02, 0.50, "MAT_KcMetalGrey")
    for x in (-2.8, -1.4, 0.0, 1.4, 2.8):
        pipe([(x, (half + 0.05) * t, z1 - 0.005 + 0.50 * max(0.0, 1 - t * t) ** 0.75) for t in (-0.99, -0.85, -0.55, 0, 0.55, 0.85, 0.99)], 0.018, "MAT_KcMetalGrey", 0.02, 5, 1)
    for i in range(5):
        w = rng.uniform(0.25, 0.6)
        with group((rng.uniform(-3.6, 3.6), rng.uniform(-0.9, 0.9), z0 + 0.03), (0, 0, rng.random() * 3)):
            bx((w, w * 0.6, 0.03), (0, 0, 0.0), "MAT_KcPlanks", 0.004)
    solid((length, 2.7, 0.35), (0, 0, 1.02))
    for s in (-1, 1):
        for d in (-1, 1):
            solid((3.2, 0.12, 2.1), (d * 2.55, s * half, 2.25))
        solid((0.12, 2.6, 2.1), (s * (length / 2 - 0.08), 0, 2.25))
    solid((1.9, 0.12, 2.0), (0.12, half + 0.1, 2.2))
    solid((1.95, 0.12, 2.0), (-1.15, -half - 0.1, 2.2))
    solid((length - 0.2, 2.5, 0.30), (0, 0, 3.55))
    solid((length - 1.6, 1.9, 0.85), (0, 0, 0.42))


@asset("KC_VagonCisterna", "Vagó cisterna", "vehicle", "estacion", budget=9500)
def vagon_cisterna():
    length, r, zc = 8.8, 1.08, 2.36
    _underframe(length, (-2.5, 2.5))
    half = 3.75
    prof = [(0, -half - 0.24), (r * 0.45, -half - 0.20), (r * 0.8, -half - 0.10), (r * 0.96, -half + 0.02), (r, -half + 0.14)]
    prof += [(r, half * t) for t in (-0.5, 0.0, 0.5)]
    prof += [(q, -z) for q, z in reversed(prof[:5])]
    turn(prof, "MAT_KcPaint", (0, 0, zc), (0, pi / 2, 0), 32, 40)
    for x in (-3.4, -1.7, 0.0, 1.7, 3.4):
        turn([(r - 0.01, -0.035), (r + 0.014, -0.035), (r + 0.014, 0.035), (r - 0.01, 0.035)], CAST, (x, 0, zc), (0, pi / 2, 0), 32, 30)
    for x in (-2.55, 2.55):
        add(flat("e", [(-1.1, 1.10), (1.1, 1.10), (1.02, 1.85)] + [((r + 0.005) * sin(a), zc - (r + 0.005) * cos(a)) for a in (0.95, 0.6, 0.3, 0, -0.3, -0.6, -0.95)] + [(-1.02, 1.85)],
                 x - 0.16, x + 0.16, CAST, "Bressol"))
    # Cúpula, passarel·la, barana i escales.
    turn([(0, 0), (0.42, 0), (0.40, 0.50), (0.46, 0.50), (0.46, 0.56), (0.30, 0.64), (0, 0.66)], "MAT_KcPaint", (0, 0, zc + r - 0.10), segs=20)
    for i in range(6):
        a = tau * i / 6
        cyl(0.025, 0.07, (0.43 * cos(a), 0.43 * sin(a), zc + r + 0.47), CAST, segs=6)
    axis_y(0.05, 0.22, (0.0, 0, zc + r + 0.62), CAST, 8)
    for s in (-1, 1):
        z = zc + r + 0.02
        bx((3.4, 0.26, 0.035), (0, s * 0.66, z - 0.02), "MAT_KcPlanksGrey", 0.0)
        for x in (-1.5, 0.0, 1.5):
            bar((x, s * 0.45, z - 0.18), (x, s * 0.80, z - 0.045), 0.035, 0.03, CAST, 0.0)
        for x in (-1.65, -0.55, 0.55, 1.65):
            bar((x, s * 0.79, z - 0.05), (x, s * 0.79, z + 0.62), 0.028, 0.028, CAST, 0.0)
        for h in (0.32, 0.62):
            axis_x(0.014, 3.32, (0, s * 0.79, z + h), CAST, 6)
        for x in (0.9, 1.27):
            pipe([(x, s * 1.18, 0.95), (x, s * 1.22, zc), (x, s * 0.98, zc + 0.75), (x, s * 0.77, z - 0.02)], 0.02, CAST, 0.3, 6)
        for i in range(7):
            q = 1.15 + i * 0.29
            yy = 1.20 if q < zc + 0.2 else 1.20 - (q - zc - 0.2) * 0.42
            axis_x(0.014, 0.37, (1.085, s * yy, q), CAST, 6)
        yaw = 0 if s < 0 else pi
        f("s" if s < 0 else "n", -1.7, r + 0.03, zc, 1.9, 0.05, 0.46, "MAT_KcSignWhite", 0.01)
        text("GASÓLEO", place("s" if s < 0 else "n", -1.7, r + 0.06, zc - 0.11), 0.24, "MAT_KcMetalBlack", 0.008, (pi / 2, 0, yaw), res=1)
        bx((length - 0.3, 0.32, 0.03), (0, s * 1.24, 1.125), "MAT_KcPlanksGrey", 0.0)
    cyl(0.12, 0.35, (0, 0, zc - r - 0.12), CAST, segs=12)
    axis_y(0.07, 2.2, (0, 0, 0.98), CAST, 10)
    for s in (-1, 1):
        ring(0.13, 0.014, (0, s * 1.16, 0.98), "MAT_KcMetalRed", (pi / 2, 0, 0), 14, 5)
    solid((length, 2.6, 0.55), (0, 0, 0.87))
    solid((7.6, 1.9, 2.0), (0, 0, 2.35))
    solid((0.95, 0.95, 0.6), (0, 0, 3.6))
    solid((length - 2.0, 1.9, 0.6), (0, 0, 0.3))


def _heap(loc, rx, ry, h, seed, mat="MAT_Charcoal"):
    """Munt de carbó: terròs a terròs, amb el peu irregular."""
    bm, n, m = bmesh.new(), 30, 9
    rows = []
    for j in range(m + 1):
        d = j / m
        row = []
        for i in range(n):
            a = tau * (i + 0.5 * (j % 2)) / n
            foot = 1 + 0.16 * noise.noise(Vector((cos(a) * 1.7, sin(a) * 1.7, seed)))
            p = Vector((rx * d * foot * cos(a), ry * d * foot * sin(a), 0))
            lump = noise.noise(Vector((p.x * 7, p.y * 7, seed + 3))) * 0.16 + noise.noise(Vector((p.x * 2.3, p.y * 2.3, seed))) * 0.20
            p.z = 0.0 if j == m else max(0.02, h * (1 - d ** 1.4) + lump * min(1.0, 3 * (1 - d)))
            row.append(bm.verts.new(p + Vector(loc)))
        rows.append(row)
    for a, b in zip(rows, rows[1:]):
        for i in range(n):
            bm.faces.new((a[i], b[i], b[(i + 1) % n], a[(i + 1) % n]))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0005)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return add(new_object(bm, "Munt", mat))


@asset("KC_VagonBorde", "Vagó de vores baixes amb carbó", "vehicle", "estacion", budget=10000)
def vagon_borde():
    length, half, z0, h = 8.4, 1.36, 1.17, 1.05
    _underframe(length, (-2.35, 2.35))
    bx((length - 0.1, half * 2, 0.07), (0, 0, z0 - 0.02), "MAT_KcPlanksGrey", 0.0)
    bays = [(-3.05, 1.95), (-1.02, 1.95), (1.02, 1.95), (3.05, 1.95)]
    for s, face in ((-1, "s"), (1, "n")):
        for i, (x, w) in enumerate(bays):
            fallen = s < 0 and i == 2
            hinge = place(face, x, half + 0.02, z0 + 0.02)
            with group(hinge, ((-s * 2.86 if fallen else 0.0), 0, 0)):
                bx((w, 0.045, h - 0.04), (0, 0, h / 2), "MAT_KcPaint", 0.006)
                for d in (-0.62, 0.0, 0.62):
                    bx((0.10, 0.045, h - 0.10), (d, s * 0.04, h / 2), "MAT_KcPaint", 0.006)
                bx((w, 0.07, 0.07), (0, s * 0.01, h - 0.05), "MAT_KcPaint", 0.008)
                for d in (-0.62, 0.62):
                    bx((0.16, 0.05, 0.04), (d, s * 0.03, 0.02), CAST, 0.0)
        for x in (-4.09, -2.04, 0.0, 2.04, 4.09):
            f(face, x, half + 0.03, z0 + h / 2 - 0.05, 0.09, 0.09, h + 0.10, CAST, 0.01)
        yaw = 0 if s < 0 else pi
        f(face, -3.05, half + 0.085, z0 + 0.60, 0.92, 0.03, 0.34, "MAT_KcMetalBlack", 0.004)
        text("LEVANTE", place(face, -3.05, half + 0.110, z0 + 0.53), 0.16, "MAT_KcMetalCream", 0.014, (pi / 2, 0, yaw), res=1, squeeze=0.8)
    for s, face in ((-1, "w"), (1, "e")):
        f(face, 0, length / 2 - 0.07, z0 + h / 2 + 0.05, half * 2 - 0.06, 0.05, h + 0.1, "MAT_KcPaint", 0.006)
        for u in (-1.0, -0.34, 0.34, 1.0):
            f(face, u, length / 2 - 0.02, z0 + h / 2 + 0.05, 0.09, 0.06, h, "MAT_KcPaint", 0.006)
    # Carbó: dos munts, un d'escampat cap a la vora caiguda.
    rng = Random(9)
    for x, y, r, k, seed in ((-2.5, 0.0, 1.55, 0.95, 3), (2.9, 0.25, 1.1, 0.55, 7)):
        _heap((x, y * 0.4, z0 + 0.012), r, min(1.2, r * 0.85), k, seed)
        for _ in range(16):
            a, d = rng.random() * tau, rng.uniform(0.75, 1.12)
            w = rng.uniform(0.10, 0.22)
            add(chunk(rng, (w, w * 0.8, w * 0.7), "MAT_Charcoal", (x + r * d * cos(a), max(-1.2, min(1.2, y * 0.4 + min(1.2, r * 0.85) * d * sin(a))), z0 + 0.015 + w * 0.25)))
    solid((length, 2.7, 0.35), (0, 0, 1.02))
    solid((length, 0.12, h), (0, half, z0 + h / 2))
    for x, w in ((-2.0, 4.1), (3.1, 2.1)):
        solid((w, 0.12, h), (x, -half, z0 + h / 2))
    for s in (-1, 1):
        solid((0.12, 2.6, h), (s * (length / 2 - 0.06), 0, z0 + h / 2))
    solid((2.2, 1.6, 0.6), (-2.5, 0, z0 + 0.3))
    solid((length - 1.6, 1.9, 0.85), (0, 0, 0.42))


@asset("KC_CochePasajeros", "Cotxe de viatgers abandonat", "vehicle", "estacion", budget=14000)
def coche_pasajeros():
    length, half, z0, z1 = 15.4, 1.42, 1.12, 3.32
    x0, x1 = -length / 2, length / 2
    cream = "MAT_KcMetalCream"
    for x in (-5.0, 5.0):
        _bogie(x)
    for s in (-1, 1):
        bx((length - 0.3, 0.10, 0.24), (0, s * 1.2, 1.0), CAST, 0.0)
        bx((0.13, 2.6, 0.34), (s * (length / 2 - 0.065), 0, 0.98), CAST, 0.015)
        for y in (-BUFFER_Y, BUFFER_Y):
            _buffer(s * length / 2, y, s)
        _coupling(s * length / 2, s)
    for x, w, h in ((-1.5, 1.7, 0.52), (1.1, 1.2, 0.42), (2.5, 0.8, 0.5)):
        bx((w, 2.0, h), (x, 0, 1.08 - h / 2), CAST, 0.03)
    bx((length - 0.1, 2.7, 0.08), (0, 0, z0 - 0.02), CAST, 0.0)
    xs = [-5.0 + i * 1.25 for i in range(9)]
    wz, ww, wh = 2.47, 0.92, 0.86
    for s, face in ((-1, "s"), (1, "n")):
        lows = [(d, 1.66, 0.82, 1.06) for d in (-6.75, 6.75)]
        add(wall(face, x0 + 0.02, x1 - 0.02, z0, 1.95, half - 0.06, half, "MAT_KcPaint", lows, None, 0.0))
        ups = [(x, wz, ww, wh) for x in xs] + [(d, 2.56, 0.82, 1.22) for d in (-6.75, 6.75)]
        add(wall(face, x0 + 0.02, x1 - 0.02, 1.95, z1, half - 0.06, half, cream, ups, None, 0.0))
        f(face, 0, half + 0.012, 1.955, length - 0.06, 0.03, 0.06, "MAT_KcPaint", 0.0)
        f(face, 0, half + 0.012, z1 - 0.10, length - 0.06, 0.03, 0.05, "MAT_KcPaint", 0.0)
        for i, x in enumerate(xs):
            k = (i * 5 + (3 if s > 0 else 0)) % 9
            if k == 4:
                f(face, x, half + 0.02, wz, ww + 0.10, 0.03, wh + 0.12, "MAT_KcCorrugatedRust", 0.0)
            else:
                window(P, face, x, wz, ww, wh, half - 0.05, "MAT_Charcoal" if k in (1, 7) else "MAT_GlassDirty", "MAT_KcMetalGrey", 1, 1, None, 0.0, bar=0.045)
                f(face, x, half - 0.02, wz + 0.17, ww - 0.09, 0.05, 0.035, "MAT_KcMetalGrey", 0.0)
                if k in (1, 7):
                    for a, b_, c, d in ((-0.40, -0.38, -0.05, -0.38), (0.18, -0.38, 0.40, 0.05)):
                        add(flat(face, [(x + a, wz + b_), (x + c, wz + b_), (x + (a if a < 0 else c), wz + b_ + 0.32)], half - 0.036, half - 0.030, "MAT_GlassDirty", "Dent"))
        for d in (-6.75, 6.75):
            f(face, d, half - 0.05, 2.14, 0.80, 0.045, 2.02, "MAT_KcPaint", 0.01)
            f(face, d, half - 0.02, 2.62, 0.50, 0.04, 0.72, "MAT_GlassDirty", 0.0)
            f(face, d + 0.30, half + 0.01, 2.05, 0.03, 0.07, 0.16, CAST, 0.004)
            for t in (-0.50, 0.50):
                pipe([place(face, d + t, half, 1.55), place(face, d + t, half + 0.07, 1.6), place(face, d + t, half + 0.07, 2.45), place(face, d + t, half, 2.5)], 0.013, "MAT_KcRailSteel", 0.04, 6, 2)
            _steps_iron(d, s * 1.24, 1.0, 2)
        yaw = 0 if s < 0 else pi
        f(face, 0.0, half + 0.012, 1.58, 1.30, 0.03, 0.32, "MAT_KcMetalBlack", 0.004)
        text("2ª CLASE", place(face, 0.0, half + 0.037, 1.50), 0.18, "MAT_KcMetalCream", 0.014, (pi / 2, 0, yaw), res=1)
    for s, face in ((-1, "w"), (1, "e")):
        marks = tuple(half * t for t in (-0.92, -0.75, -0.5, -0.25, 0, 0.25, 0.5, 0.75, 0.92))
        add(wall(face, -half + 0.065, half - 0.065, z0, z1, x1 - 0.08, x1 - 0.02, "MAT_KcPaint", [(0, 2.14, 0.74, 2.02)], lambda u: 0.44 * max(0.0, 1 - (u / half) ** 2) ** 0.75, 0.0, marks))
        f(face, 0, x1 - 0.12, 2.14, 0.74, 0.03, 2.02, DARK, 0.0)
        # Manxa de pas entre cotxes.
        for i in range(4):
            for a, b_, w, h in ((-0.47, 2.18, 0.12, 2.24), (0.47, 2.18, 0.12, 2.24), (0, 3.30, 0.82, 0.12)):
                f(face, a, x1 + 0.02 + i * 0.05, b_, w + 0.02 * (i % 2), 0.036, h + 0.02 * (i % 2), "MAT_Rubber", 0.0)
        f(face, 0, x1 + 0.09, 1.14, 0.8, 0.26, 0.03, CAST, 0.0)
    _arched(x0 - 0.03, x1 + 0.03, half, z1 - 0.02, 0.52, "MAT_KcMetalGrey", n=14)
    for x in (-5.6, -2.8, 0.0, 2.8, 5.6):
        turn([(0, 0), (0.09, 0), (0.09, 0.14), (0.20, 0.16), (0.20, 0.22), (0, 0.28)], CAST, (x, 0.28 if x else -0.28, z1 + 0.44), segs=12)
    solid((length, 2.84, 2.3), (0, 0, 2.2))
    solid((length - 0.4, 2.3, 0.5), (0, 0, 3.55))
    for x in (-5.0, 5.0):
        solid((3.0, 2.2, 1.05), (x, 0, 0.52))
    solid((4.6, 2.0, 0.55), (0.4, 0, 0.78))


@asset("KC_LocomotoraManiobras", "Locomotora dièsel de maniobres", "vehicle", "estacion", budget=13000)
def locomotora():
    length, z = 8.2, 1.28
    r = 0.52
    black, paint = "MAT_KcMetalBlack", "MAT_KcPaint"
    for x in (-1.75, 0.0, 1.75):
        _wheels(x, r, 24)
        for s in (-1, 1):
            axis_y(0.15, 0.28, (x, s * 1.05, r), CAST, 14)
            axis_y(0.06, 0.38, (x + 0.12, s * 1.07, r - 0.17), RAILSTEEL, 10)
    for s in (-1, 1):
        # Longeró exterior retallat sobre cada eix i biela d'acoblament.
        pts = [(-3.9, 1.22), (-3.9, 0.78), (-2.6, 0.62)]
        for x in (-1.75, 0.0, 1.75):
            pts += [(x - 0.30, 0.62), (x - 0.24, 0.86), (x + 0.24, 0.86), (x + 0.30, 0.62)]
        pts += [(2.6, 0.62), (3.9, 0.78), (3.9, 1.22)]
        add(flat("s" if s < 0 else "n", pts, 1.02, 1.07, black, "Longero"))
        add(bar3((-1.75 + 0.12, s * 1.235, r - 0.17), (1.75 + 0.12, s * 1.235, r - 0.17), 0.10, 0.05, "MAT_KcMetalRed", 0.008))
        for x in (-1.63, 0.12, 1.87):
            axis_y(0.10, 0.075, (x, s * 1.24, r - 0.17), "MAT_KcMetalRed", 12)
        bx((length - 0.1, 0.26, 0.05), (0, s * 1.24, z - 0.025), black, 0.004)
        bx((length - 0.1, 0.03, 0.16), (0, s * 1.375, z - 0.10), black, 0.004)
        bx((0.14, 2.76, 0.56), (s * (length / 2 - 0.07), 0, 1.02), "MAT_KcMetalYellow", 0.02)
        for i in range(5):
            u = -1.1 + i * 0.55
            add(flat("e" if s > 0 else "w", [(u - 0.18, 0.75), (u - 0.02, 0.75), (u + 0.18, 1.29), (u + 0.02, 1.29)], length / 2 - 0.01, length / 2 + 0.004, black, "Franja"))
        for y in (-BUFFER_Y, BUFFER_Y):
            _buffer(s * length / 2, y, s)
        _coupling(s * length / 2, s)
        for x in (-3.55, 3.55):
            _steps_iron(x, s * 1.24, z - 0.05, 3)
    bx((length - 0.2, 2.4, 0.06), (0, 0, z - 0.06), black, 0.0)
    # Capó amb morro arrodonit, portelles i reixes.
    hood = [(-0.86, 0), (-0.86, 1.28), (-0.74, 1.42), (-0.4, 1.50), (0.4, 1.50), (0.74, 1.42), (0.86, 1.28), (0.86, 0)]
    obj = add(loft([[(x, y * k, z + 0.001 + h * m) for y, h in hood] for x, k, m in ((0.9, 1, 1), (-3.35, 1, 1), (-3.56, 0.96, 0.97), (-3.66, 0.88, 0.93))], "Capo", paint))
    L._shade(obj, 28.0)
    f("w", 0, 3.67, z + 0.70, 1.16, 0.05, 0.98, black, 0.012)
    for i in range(11):
        f("w", 0, 3.70, z + 0.27 + i * 0.086, 1.06, 0.04, 0.03, paint, 0.0)
    for s, face in ((-1, "s"), (1, "n")):
        for i, x in enumerate((-2.95, -2.15, -1.35, -0.55, 0.25)):
            f(face, x, 0.872, z + 0.64, 0.72, 0.03, 1.06, paint, 0.008)
            f(face, x + 0.28, 0.90, z + 0.66, 0.03, 0.03, 0.14, CAST, 0.0)
            for d in (0.28, 0.98):
                f(face, x - 0.37, 0.89, z + d, 0.03, 0.03, 0.10, CAST, 0.0)
            if i in (0, 1, 3):
                for k in range(6):
                    f(face, x, 0.897, z + 0.72 + k * 0.065, 0.50, 0.03, 0.022, black, 0.0)
        pipe([place(face, -3.5, 1.30, z), place(face, -3.5, 1.30, z + 0.98), place(face, 0.7, 1.30, z + 0.98)], 0.018, "MAT_KcMetalYellow", 0.08, 6)
        for x in (-2.1, -0.7, 0.7):
            cyl(0.016, 0.98, (x, place(face, 0, 1.30, 0)[1], z + 0.49), "MAT_KcMetalYellow", segs=6)
    turn([(0, 0), (0.13, 0), (0.11, 0.42), (0.14, 0.44), (0.14, 0.48), (0.08, 0.48), (0.08, 0.2), (0, 0.2)], CAST, (-1.5, 0.25, z + 1.48), segs=14)
    bx((0.8, 0.9, 0.10), (-2.6, 0, z + 1.53), paint, 0.02)
    cyl(0.32, 0.05, (-2.6, 0, z + 1.60), black, segs=16)
    # Cabina.
    cx0, cx1, ch = 0.9, 3.35, 2.42
    win = [(1.62, z + 1.60, 0.72, 0.78), (2.66, z + 1.60, 0.72, 0.78)]
    for s, face in ((-1, "s"), (1, "n")):
        add(wall(face, cx0, cx1, z, z + ch, 1.12, 1.18, paint, win, None, 0.0))
        for i, h in enumerate(win):
            window(P, face, *h, 1.12, "MAT_GlassDirty", black, 1, 1, None, bar=0.04)
    for face, o, holes in (("w", -cx0, [(-0.66, z + 1.86, 0.52, 0.52), (0.66, z + 1.86, 0.52, 0.52)]), ("e", cx1, [(-0.66, z + 1.60, 0.62, 0.78), (0.66, z + 1.60, 0.62, 0.78)])):
        add(wall(face, -1.12, 1.12, z, z + ch, o - 0.06, o, paint, holes, None, 0.0))
        for h in holes:
            window(P, face, *h, o - 0.06, "MAT_GlassDirty", black, 1, 1, None, bar=0.04)
    f("e", 0, cx1 + 0.02, z + 0.95, 0.56, 0.04, 1.84, paint, 0.01)
    f("e", 0.2, cx1 + 0.06, z + 0.95, 0.03, 0.05, 0.16, CAST, 0.0)
    _roof = _arched(cx0 - 0.18, cx1 + 0.18, 1.18, z + ch - 0.01, 0.26, black, 0.05, 10, 0.10)
    axis_x(0.045, 0.42, (1.5, -0.5, z + ch + 0.30), "MAT_BrassAged", 10)
    turn([(0.03, 0), (0.05, 0.05), (0.11, 0.16), (0.10, 0.16), (0, 0.10)], "MAT_BrassAged", (1.29, -0.5, z + ch + 0.30), (0, -pi / 2, 0), 12)
    for x, s in ((-3.70, -1), (cx1 + 0.03, 1)):
        for y in ((-0.72, 0.72) if s > 0 else (-0.42, 0.42)):
            zz = z + (0.95 if s > 0 else 1.32)
            axis_x(0.12, 0.10, (x, y, zz), black, 14)
            axis_x(0.095, 0.02, (x + s * 0.055, y, zz), "MAT_CarLens", 14)
            anchor("light", (x + s * 0.15, y, zz), 90 * s)
    for s, face in ((-1, "s"), (1, "n")):
        yaw = 0 if s < 0 else pi
        f(face, 2.14, 1.19, z + 0.62, 1.1, 0.02, 0.30, "MAT_BrassAged", 0.004)
        text("10312", place(face, 2.14, 1.205, z + 0.53), 0.18, black, 0.008, (pi / 2, 0, yaw), res=1)
    solid((length, 2.76, 0.62), (0, 0, 0.98))
    solid((4.55, 1.75, 1.5), (-1.38, 0, z + 0.75))
    solid((2.45, 2.36, 2.5), (2.12, 0, z + 1.25))
    solid((5.0, 1.9, 0.7), (0, 0, 0.35))
