"""Hospital Universitari de Terrassa: equipament modern de les sales.

La llitera antiga (`BH_Stretcher`) i el portasèrums sol (`BH_IVStand`) són de l'Hospital Central i es poden fer servir
al costat d'aquesta. Aquí es reutilitzen els mateixos ajudants (`furn_ward`).
"""
from ciutats_parts import *  # noqa: F401,F403
from furn_ward import drape

SHELL = "MAT_KcHutShell"
CHR, STL, GRY, BLK, RUB = "MAT_FnChrome", "MAT_FnSteel", "MAT_FnEnamelGrey", "MAT_FnVinylBlack", "MAT_FnRubber"


def castor(x, y, yaw):
    """Roda doble de 20 cm amb carcassa i pedal de fre."""
    with group((x, y, 0), (0, 0, yaw)):
        for s in (-1, 1):
            turn([(0, -0.016), (0.074, -0.016), (0.096, -0.013), (0.100, 0), (0.096, 0.013), (0.074, 0.016), (0, 0.016)], RUB, (s * 0.026, 0.035, 0.100), (0, pi / 2, 0), segs=22)
            cyl(0.060, 0.008, (s * 0.044, 0.035, 0.100), SHELL, (0, pi / 2, 0), 16)
        cyl(0.012, 0.10, (0, 0.035, 0.100), STL, (0, pi / 2, 0), 8)
        add(loft([[(q, 0.035 + r * cos(a), 0.100 + r * sin(a)) for r, aa in ((0.112, 1), (0.100, 0)) for a in ([radians(20 + 14 * i) for i in range(11)] if aa else [radians(160 - 14 * i) for i in range(11)])] for q in (-0.050, 0.050)], "Parafang", SHELL))
        cyl(0.020, 0.10, (0, 0, 0.245), STL, segs=12)
        box((0.05, 0.03, 0.05), (0, 0.020, 0.205), STL, 0.004)


def side_rail(s, y0, y1, z):
    """Barana abatible de tub amb tres muntants en paral·lelogram i maneta."""
    x = s * 0.395
    pipe([(x, y0, z + 0.33), (x, y1, z + 0.33)], 0.017, SHELL, 0, 12, 1)
    pipe([(x, y0, z + 0.17), (x, y1, z + 0.17)], 0.011, CHR, 0, 10, 1)
    for i in range(5):
        y = y0 + 0.07 + (y1 - y0 - 0.14) * i / 4
        pipe([(x, y - 0.05, z - 0.03), (x, y, z + 0.33)], 0.010, CHR, 0, 8, 1)
        cyl(0.017, 0.03, (x, y - 0.05, z - 0.03), BLK, (0, pi / 2, 0), 10)
    for y in (y0, y1):
        turn([(0, -0.02), (0.019, -0.016), (0.021, 0), (0.019, 0.016), (0, 0.02)], BLK, (x, y, z + 0.33), (pi / 2, 0, 0), segs=12)
    box((0.022, y1 - y0 - 0.06, 0.045), (s * 0.375, (y0 + y1) / 2 - 0.05, z - 0.03), STL, 0.004)
    box((0.03, 0.10, 0.03), (x + s * 0.012, (y0 + y1) / 2, z - 0.045), "MAT_FnPaintRed", 0.006)


@asset("HUT_Llitera", "Hospital · llitera moderna amb portasèrums", "interior", "terrassa", prop=True, budget=16000)
def llitera():
    """Llitera d'urgències de 2,2 × 0,85 m al llarg de Y, capçal a +Y: base carenada amb dues columnes hidràuliques, rodes amb fre, baranes abatibles, respatller alçat, bombona d'oxigen i pal de sèrum amb bossa i degoteig (2,1 m d'alt)."""
    for sx in (-1, 1):
        for sy in (-1, 1):
            castor(sx * 0.285, sy * 0.72, 0.5 * sx * sy + (0.3 if sy > 0 else 0))
            # Pedals de fre i direcció, vermell i verd
            box((0.05, 0.09, 0.012), (sx * 0.285, sy * 0.865, 0.262), "MAT_FnPaintRed" if sx < 0 else "MAT_FnEnamelGreen", 0.004, (0.25 * sy, 0, 0))
            box((0.022, 0.10, 0.014), (sx * 0.285, sy * 0.80, 0.262), STL, 0.0)
    # Base: bastidor i carenat amb safata per a les coses del malalt
    for s in (-1, 1):
        box((0.06, 1.62, 0.05), (s * 0.285, 0, 0.285), STL, 0.006)
    for y in (-0.72, 0.72):
        box((0.57, 0.06, 0.05), (0, y, 0.285), STL, 0.006)
    add(loft([[(sx * a, sy * b, z) for sx, sy in ((-1, -1), (-0.86, -1.06), (0.86, -1.06), (1, -1), (1, 1), (0.86, 1.06), (-0.86, 1.06), (-1, 1))]
              for z, a, b in ((0.292, 0.315, 0.74), (0.318, 0.325, 0.75), (0.345, 0.325, 0.75), (0.362, 0.30, 0.72))], "Carenat", SHELL))
    for s in (-1, 1):
        box((0.018, 1.10, 0.035), (s * 0.27, 0, 0.375), SHELL, 0.006)
    # Columnes hidràuliques amb manxa
    for y in (-0.42, 0.42):
        prof = [(0, 0.34), (0.095, 0.34)]
        for i in range(7):
            prof += [(0.090, 0.355 + 0.032 * i), (0.072, 0.371 + 0.032 * i)]
        turn(prof + [(0.060, 0.58), (0.060, 0.70), (0, 0.70)], BLK, (0, y, 0), segs=18, angle=30)
        box((0.30, 0.22, 0.03), (0, y, 0.695), STL, 0.005)
    # Bombona d'oxigen al bressol
    with group((0.16, 0.0, 0.452), (pi / 2, 0, 0)):
        turn([(0, -0.27), (0.045, -0.27), (0.055, -0.255), (0.055, 0.19), (0.046, 0.225), (0.022, 0.245), (0.018, 0.285), (0, 0.285)], "MAT_FnEnamelGreen", segs=18)
        cyl(0.0555, 0.05, (0, 0, 0.14), "MAT_FnEnamel", segs=18)
        cyl(0.016, 0.05, (0, 0, 0.30), CHR, segs=10)
        cyl(0.026, 0.018, (0, 0.03, 0.30), CHR, (pi / 2, 0, 0), 12)
    for y in (-0.16, 0.16):
        box((0.15, 0.03, 0.05), (0.16, y, 0.385), STL, 0.004)
    # Llit: bastidor, plafons i para-xocs
    z = 0.745
    for s in (-1, 1):
        box((0.045, 1.98, 0.06), (s * 0.335, 0, z), STL, 0.008)
    for y in (-0.97, 0.0, 0.97):
        box((0.64, 0.045, 0.05), (0, y, z), STL, 0.006)
    box((0.64, 1.22, 0.014), (0, -0.37, z + 0.034), GRY, 0.003)
    for sx in (-1, 1):
        for sy in (-1, 1):
            turn([(0, -0.022), (0.040, -0.022), (0.048, -0.010), (0.048, 0.010), (0.040, 0.022), (0, 0.022)], GRY, (sx * 0.345, sy * 1.015, z), segs=18)
    # Matalàs fosc en dues seccions, amb el respatller alçat i l'èmbol que l'aguanta
    tilt = radians(32)
    hinge = Vector((0, 0.235, z + 0.045))
    cushion((0.66, 1.20, 0.095), (0, -0.375, z + 0.092), BLK, 0.05, r=0.026, wrinkle=0.002, n=8, piping=BLK)
    with group(hinge, (tilt, 0, 0)):
        box((0.62, 0.74, 0.014), (0, 0.375, -0.008), GRY, 0.003)
        cushion((0.66, 0.74, 0.095), (0, 0.385, 0.048), BLK, 0.05, r=0.026, wrinkle=0.002, n=8, piping=BLK)
        cushion((0.48, 0.29, 0.10), (0.015, 0.56, 0.135), "MAT_FnSheet", 0.7, (0.05, 0, 0.07), 0.046, 0.011, 11, seed=6)
        for s in (-1, 1):
            pipe([(s * 0.22, 0.72, -0.01), (s * 0.22, 0.80, -0.03), (s * 0.22, 0.83, -0.09)], 0.013, BLK, 0.03, 8)
    top = hinge + Vector((0, 0.48 * cos(tilt), 0.48 * sin(tilt) - 0.015))
    for s in (-1, 1):
        pipe([(s * 0.20, 0.93, z + 0.01), (s * 0.20, top.y, top.z)], 0.012, CHR, 0, 10, 1)
        pipe([(s * 0.20, 0.93, z + 0.01), (s * 0.20, (0.93 + top.y) / 2, (z + 0.01 + top.z) / 2)], 0.019, BLK, 0, 10, 1)
    # Corretja (la dels peus queda sota el llençol)
    box((0.672, 0.05, 0.004), (0, -0.12, z + 0.1445), "MAT_FnRubber", 0.0)
    for s in (-1, 1):
        box((0.004, 0.05, 0.10), (s * 0.334, -0.12, z + 0.095), "MAT_FnRubber", 0.0)
    box((0.075, 0.062, 0.012), (0.06, -0.12, z + 0.150), "MAT_FnPaintRed", 0.004)
    # Llençol rebregat als peus
    drape(0.352, -0.28, -0.955, z + 0.156, 0.20, "MAT_FnSheet", 14, 9, 5.0)
    for s in (-1, 1):
        side_rail(s, -0.42, 0.52, z + 0.03)
    # Maneta d'empènyer als peus
    pipe([(-0.27, -0.985, z), (-0.27, -1.07, z + 0.10), (-0.27, -1.09, z + 0.20), (0.27, -1.09, z + 0.20), (0.27, -1.07, z + 0.10), (0.27, -0.985, z)], 0.014, CHR, 0.05, 10)
    pipe([(-0.17, -1.09, z + 0.20), (0.17, -1.09, z + 0.20)], 0.019, BLK, 0, 12, 1)
    # Pal de sèrum al cantó esquerre del capçal
    px, py = -0.335, 0.985
    cyl(0.024, 0.13, (px, py, z + 0.035), STL, segs=14, bevel=0.004)
    pipe([(px, py, z), (px, py, 1.48)], 0.0125, CHR, 0, 12, 1)
    pipe([(px, py, 1.44), (px, py, 2.06)], 0.0085, CHR, 0, 10, 1)
    turn([(0.013, 0), (0.022, 0.004), (0.022, 0.045), (0.010, 0.052)], BLK, (px, py, 1.45), segs=14)
    for a in (0.0, pi / 2, pi, 3 * pi / 2):
        c, s = cos(a), sin(a)
        pipe([(px, py, 2.045), (px + 0.11 * c, py + 0.11 * s, 2.035), (px + 0.135 * c, py + 0.135 * s, 2.075)], 0.005, CHR, 0.025, 8)
    bx = px + 0.118
    pipe([(bx, py, 2.040), (bx, py, 1.985)], 0.003, "MAT_FnPlastic", 0, 6, 1)
    cushion((0.115, 0.036, 0.215), (bx, py, 1.885), "MAT_FnGlassClear", 0.0, r=0.016, wrinkle=0.002, n=8)
    cushion((0.104, 0.027, 0.120), (bx, py, 1.842), "MAT_FnFluid", 0.0, r=0.012, wrinkle=0.001, n=6)
    box((0.070, 0.0015, 0.075), (bx, py - 0.0195, 1.91), "MAT_FnPaper", 0.0)
    cyl(0.011, 0.055, (bx, py, 1.752), "MAT_FnGlassClear", segs=12)
    # El tub passa per la bomba i cau sobre el coixí
    box((0.135, 0.10, 0.20), (px + 0.035, py - 0.055, 1.33), SHELL, 0.014, segs=3)
    box((0.095, 0.004, 0.055), (px + 0.035, py - 0.1055, 1.375), "MAT_FnScreen", 0.0)
    keys = [(px + 0.008 + 0.027 * (i % 3), py - 0.1065, 1.315 - 0.024 * (i // 3)) for i in range(6)]
    for q in keys:
        box((0.018, 0.006, 0.013), q, GRY, 0.0)
    pipe([(bx, py, 1.735), (bx, py, 1.55), (bx - 0.03, py - 0.05, 1.47), (px + 0.045, py - 0.055, 1.42)], 0.0032, "MAT_FnGlassClear", 0.06, 6)
    pipe([(px + 0.045, py - 0.055, 1.235), (px + 0.06, py - 0.08, 1.05), (px + 0.03, py - 0.30, 0.98), (px - 0.05, py - 0.46, 1.04), (-0.27, 0.42, 1.02)], 0.0032, "MAT_FnGlassClear", 0.10, 6)
    solid((0.80, 2.16, 1.0), (0, 0, 0.5))
    solid((0.10, 0.10, 1.1), (px, py, 1.5))
