"""Aparells i estris del bany i del safareig: farmaciola, escalfadors, rentadores, cubells."""
import random
from math import cos, pi, sin, tau

import mansion_builder_lib as L
from furn_lib import add, ball, bar, bottle, box, caster, cushion, cyl, group, knob, pipe, ring, sheet, turn
from pilot_car import loft
from res_bany import cross_tap, pail, soap
from res_dormitori_lib import arch, drape, folded, heap, hoop, lay, nz, oval, petal, scroll, tube

FAMILY = "mobiliari"
PORC, CHROME, BRASS, STEEL = "MAT_FnPorcelain", "MAT_FnChrome", "MAT_FnBrass", "MAT_FnSteel"
COPPER, DARK, LINEN, IRON, ENAMEL = "MAT_FnCopper", "MAT_FnShadow", "MAT_FnLinen", "MAT_FnIron", "MAT_FnEnamel"
FRONT = (pi / 2, 0, 0)


def medicine_cabinet():
    """Armariet de farmaciola amb mirall, porta oberta i flascons als prestatges."""
    w, d, h, m = 0.42, 0.135, 0.56, ENAMEL
    y0 = -d / 2 - 0.001
    for s in (-1, 1):
        box((0.010, d, h), (s * (w - 0.010) / 2, y0, 0), m, 0.003)
        box((w - 0.018, d - 0.002, 0.010), (0, y0, s * (h - 0.010) / 2), m, 0.002)
    box((w - 0.018, 0.006, h - 0.018), (0, -0.0045, 0), m, 0.0)
    arch(-0.16, 0.16, lambda x: h / 2 - 0.004, lambda x: h / 2 + 0.050 * cos(x / 0.16 * pi / 2) ** 0.7 + 0.002, -0.020, 0.030, m, 16, 0.004)
    for z in (-0.095, 0.075):
        box((w - 0.022, 0.105, 0.006), (0, -0.062, z), "MAT_RvGlassPane", 0.0)
        for s in (-1, 1):
            cyl(0.003, 0.014, (s * 0.198, -0.062, z - 0.006), CHROME, (0, pi / 2, 0), 6)
    rows = ((-0.2685, ((-0.15, 0.026, 0.14, "MAT_FnGlassAmber"), (-0.075, 0.030, 0.12, "MAT_FnGlassGreen"), (0.13, 0.024, 0.15, "MAT_RvGlassBlue"))),
            (-0.0915, ((-0.14, 0.022, 0.12, "MAT_RvGlassBlue"), (0.02, 0.024, 0.10, "MAT_FnGlassAmber"))),
            (0.0785, ((0.06, 0.020, 0.11, "MAT_FnGlassAmber"), (0.14, 0.024, 0.13, "MAT_FnGlassAmber"))))
    for z, items in rows:
        for x, r, hh, c in items:
            bottle(x, -0.060, z, r, hh, c)
    turn([(0, 0), (0.032, 0), (0.032, 0.050), (0.034, 0.052), (0.034, 0.064), (0, 0.066)], PORC, (0.03, -0.055, -0.2685), segs=18)
    box((0.085, 0.045, 0.052), (0.115, -0.055, -0.0655), "MAT_FnPaper", 0.002, (0, 0, 0.1))
    box((0.030, 0.002, 0.008), (0.1172, -0.0785, -0.0655), "MAT_RvPlasticGreen", 0.0, (0, 0, 0.1))
    box((0.008, 0.002, 0.030), (0.1172, -0.0792, -0.0655), "MAT_RvPlasticGreen", 0.0, (0, 0, 0.1))
    for i in range(3):  # rotlles de bena
        cyl(0.019, 0.050, (-0.115 + 0.041 * (i % 2) + 0.020 * (i // 2), -0.060, 0.0980 + 0.034 * (i // 2)), LINEN, FRONT, 16, 0.003)
    with group((-w / 2 + 0.002, -d - 0.003, 0), (0, 0, -1.95)):
        for s in (-1, 1):
            box((0.034, 0.018, h - 0.004), (w / 2 + s * (w - 0.034) / 2, -0.009, 0), m, 0.004)
            box((w - 0.062, 0.0175, 0.034), (w / 2, -0.009, s * (h - 0.040) / 2), m, 0.004)
        box((w - 0.064, 0.005, h - 0.066), (w / 2, -0.0125, 0), "MAT_FnMirror", 0.0)
        box((w - 0.064, 0.005, h - 0.066), (w / 2, -0.0045, 0), "MAT_RvPlywood", 0.0)
        knob(w - 0.018, -0.0175, -0.02, 0.010, CHROME)
        for z in (-0.19, 0.19):
            cyl(0.0045, 0.05, (0, -0.005, z), CHROME, segs=8)
        for i, x in enumerate((0.12, 0.17, 0.22)):  # tisores i pinces penjades a dins
            tube([(x, 0.001, 0.05), (x + 0.004, 0.004, -0.05 - 0.01 * i)], [0.004, 0.002], CHROME, 6)
            ring(0.010, 0.002, (x, 0.003, 0.058), CHROME, FRONT, 14, 5)
    pipe([(-0.15, -0.006, -h / 2 - 0.055), (-0.15, -0.07, -h / 2 - 0.055), (0.15, -0.07, -h / 2 - 0.055), (0.15, -0.006, -h / 2 - 0.055)], 0.006, CHROME, 0.02, 8, 3)
    for s in (-1, 1):
        turn([(0, 0), (0.016, 0), (0.014, 0.006), (0, 0.007)], CHROME, (s * 0.15, 0.0, -h / 2 - 0.055), FRONT, 14)
    lay([(-0.085, -0.52), (-0.084, -0.42), (-0.081, -0.342), (-0.070, -0.3245), (-0.059, -0.342), (-0.056, -0.40), (-0.055, -0.46)], -0.09, 0.09, "MAT_FnCheck", 0.007, 3, 22, 9, 0.004, "y", 40, 0.01, 4)


def gas_heater():
    """Escalfador de gas instantani: carcassa corbada, finestreta, comandaments, tub de fums i coures."""
    m = ENAMEL
    oval([(-0.36, 0.170, 0.150, 0.012, 5, -0.012), (-0.352, 0.180, 0.160, 0.012, 5, -0.012), (0.27, 0.180, 0.160, 0.012, 5, -0.012), (0.30, 0.172, 0.150, 0.012, 4.5, -0.012), (0.36, 0.105, 0.110, 0.010, 3, -0.014), (0.37, 0.075, 0.085, 0.008, 2.6, -0.016)], m, 44, angle=40)
    for z in (-0.215, 0.215):
        oval([(z - 0.006, 0.1825, 0.1625, 0.010, 5, -0.012), (z, 0.1850, 0.1650, 0.010, 5, -0.012), (z + 0.006, 0.1825, 0.1625, 0.010, 5, -0.012)], CHROME, 44)
    for i in range(6):  # reixeta d'aire
        box((0.20 - 0.012 * abs(i - 2.5), 0.010, 0.007), (0, -0.1690, 0.115 + 0.015 * i), DARK, 0.002)
    cyl(0.046, 0.012, (0, -0.1720, -0.020), DARK, FRONT, 28)
    ring(0.048, 0.007, (0, -0.1755, -0.020), CHROME, FRONT, 30, 8)
    cyl(0.041, 0.003, (0, -0.1795, -0.020), "MAT_FnGlassAmber", FRONT, 24)
    for x, r in ((-0.085, 0.022), (0.0, 0.032), (0.085, 0.022)):
        turn([(0, -0.004), (r * 1.25, -0.004), (r * 1.2, 0.003), (r, 0.005), (r * 0.94, 0.024), (r * 0.7, 0.028), (0, 0.028)], "MAT_FnBakelite", (x, -0.1715, -0.150), FRONT, 22)
        box((0.0045, 0.006, r * 1.3), (x, -0.2000, -0.150 + r * 0.25), PORC, 0.001, (0, 0.5 * (x > 0) - 0.3 * (x < 0), 0))
    box((0.13, 0.004, 0.030), (0, -0.1725, 0.060), BRASS, 0.002)
    for i in range(7):  # nervis de la part baixa
        tube([(-0.105 + 0.035 * i, -0.1705, -0.335), (-0.105 + 0.035 * i, -0.1715, -0.235)], 0.0045, m, 6)
    # Tub de fums amb colze i embellidor
    pipe([(0, -0.085, 0.355), (0, -0.085, 0.560), (0, -0.004, 0.560)], 0.052, "MAT_RvAluminium", 0.075, 24, 6)
    for z in (0.375, 0.455):
        ring(0.0525, 0.004, (0, -0.085, z), "MAT_RvAluminium", a=28, b=6)
    turn([(0, 0), (0.088, 0), (0.084, 0.007), (0.054, 0.010), (0, 0.010)], "MAT_RvAluminium", (0, 0.0, 0.560), FRONT, 28)
    # Tubs i claus
    for x, mm, z1 in ((-0.10, COPPER, -0.62), (0.0, "MAT_FnYellow", -0.60), (0.10, COPPER, -0.62)):
        pipe([(x, -0.075, -0.355), (x, -0.075, z1), (x, -0.002, z1)], 0.0085, mm, 0.035, 10, 4)
        turn([(0.009, -0.012), (0.017, -0.010), (0.017, 0.010), (0.009, 0.012)], BRASS, (x, -0.075, -0.385), segs=6, angle=20)
        turn([(0, 0), (0.020, 0), (0.018, 0.005), (0, 0.006)], CHROME, (x, 0.0, z1), FRONT, 14)
    turn([(0.010, -0.018), (0.016, -0.012), (0.016, 0.012), (0.010, 0.018)], BRASS, (0, -0.075, -0.48), segs=12)
    tube([(0, -0.086, -0.48), (0, -0.100, -0.48), (0.035, -0.102, -0.468)], [0.005, 0.005, 0.007], "MAT_FnRed", 8, 2)
    tube([(0.06, -0.12, -0.355), (0.06, -0.12, -0.44), (0.02, -0.10, -0.53), (0.0, -0.078, -0.55)], 0.0025, COPPER, 6, 4)


def water_heater():
    """Termo elèctric vertical amb termòmetre, suports, grup de seguretat i coures."""
    r, cy = 0.205, -0.235
    turn([(0, -0.40), (0.07, -0.398), (0.150, -0.385), (0.192, -0.355), (r, -0.320), (r, 0.320), (0.192, 0.355), (0.150, 0.385), (0.07, 0.398), (0, 0.40)], ENAMEL, (0, cy, 0), segs=44, angle=50)
    for z in (-0.318, 0.318):
        ring(r, 0.0045, (0, cy, z), CHROME, a=44, b=6)
    turn([(0, -0.03), (0.085, -0.03), (0.092, -0.022), (0.092, 0.05), (0, 0.05)], "MAT_RvPlasticBlack", (0, cy, -0.408), segs=28)
    for z in (-0.20, 0.20):
        ring(r + 0.001, 0.006, (0, cy, z), STEEL, a=44, b=6)
        for s in (-1, 1):
            box((0.028, 0.105, 0.034), (s * 0.135, -0.0525, z), STEEL, 0.003)
            box((0.050, 0.006, 0.080), (s * 0.135, -0.0035, z), STEEL, 0.002)
            for q in (-1, 1):
                turn([(0, 0), (0.007, 0), (0.006, 0.004), (0, 0.005)], IRON, (s * 0.135, -0.0062, z + q * 0.028), FRONT, 6, 20)
    # Termòmetre, pilot i placa
    turn([(0, -0.012), (0.042, -0.012), (0.044, 0.006), (0.036, 0.010), (0.036, 0.004), (0, 0.004)], CHROME, (0, cy - r, 0.11), FRONT, 28)
    cyl(0.0355, 0.003, (0, cy - r - 0.0045, 0.11), "MAT_FnPaper", FRONT, 24)
    for i in range(9):
        a = -0.7 + (pi + 1.4) * i / 8
        box((0.0022, 0.0015, 0.007), (0.029 * cos(a), cy - r - 0.0065, 0.11 + 0.029 * sin(a)), "MAT_FnInk", 0.0, (0, pi / 2 - a, 0))
    box((0.0025, 0.002, 0.026), (-0.008, cy - r - 0.0068, 0.118), "MAT_FnRed", 0.0, (0, -0.8, 0))
    turn([(0, -0.01), (0.013, -0.01), (0.014, 0.003), (0, 0.004)], CHROME, (0, cy - r, 0.030), FRONT, 16)
    ball(0.0085, (0, cy - r - 0.004, 0.030), "MAT_FnGlassAmber", segs=12)
    sheet(lambda u, v: ((r + 0.0025) * sin((u - 0.5) * 0.62), cy - (r + 0.0025) * cos((u - 0.5) * 0.62), -0.10 + 0.058 * v), 10, 1, 0.002, BRASS, 30)
    for s, m in ((-1, "MAT_FnRed"), (1, "MAT_RvTileBlue")):
        x = s * 0.060
        pipe([(x, cy + 0.05, -0.40), (x, cy + 0.05, -0.60), (x * 1.6, -0.055, -0.62), (x * 1.6, -0.002, -0.62)], 0.009, COPPER, 0.04, 10, 4)
        cyl(0.0125, 0.022, (x, cy + 0.05, -0.452), m, segs=12)
        turn([(0, 0), (0.021, 0), (0.019, 0.005), (0, 0.006)], CHROME, (x * 1.6, 0.0, -0.62), FRONT, 14)
    turn([(0.010, -0.022), (0.018, -0.015), (0.018, 0.015), (0.010, 0.022)], BRASS, (0.060, cy + 0.05, -0.515), segs=12)
    tube([(0.060, cy + 0.035, -0.515), (0.060, cy + 0.005, -0.515), (0.060, cy - 0.005, -0.535), (0.060, cy - 0.005, -0.570)], 0.006, BRASS, 8, 2)
    tube([(0.075, cy + 0.05, -0.515), (0.105, cy + 0.05, -0.508), (0.125, cy + 0.05, -0.495)], [0.004, 0.005, 0.007], "MAT_FnBakelite", 8, 2)
    tube([(-0.05, cy + 0.06, -0.425), (-0.13, cy + 0.09, -0.47), (-0.19, -0.03, -0.40), (-0.20, -0.006, -0.30)], 0.004, "MAT_FnRubber", 6, 5)
    box((0.060, 0.022, 0.085), (-0.200, -0.012, -0.262), "MAT_FnBakelite", 0.006)
    box((0.016, 0.010, 0.026), (-0.200, -0.0265, -0.262), PORC, 0.003, (0.25, 0, 0))


def towel_rail():
    """Tovalloler de tres barres giratòries de llautó amb tovalloles; z = 0 al centre."""
    arch(-0.055, 0.055, lambda x: -0.13 - 0.012 * cos(x / 0.055 * pi / 2), lambda x: 0.13 + 0.030 * cos(x / 0.055 * pi / 2), -0.0095, 0.017, "MAT_FnWalnut", 12, 0.004)
    for z in (-0.115, 0.115):
        turn([(0, 0), (0.007, 0), (0.006, 0.003), (0, 0.004)], BRASS, (0, -0.0178, z), FRONT, 10)
    cyl(0.011, 0.19, (0, -0.048, 0), BRASS, segs=14)
    for z in (-0.085, 0.085):
        tube([(0, -0.012, z), (0, -0.048, z)], 0.008, BRASS, 8)
        turn([(0, -0.012), (0.014, -0.008), (0.017, 0.0), (0.014, 0.008), (0, 0.012)], BRASS, (0, -0.048, z * 1.18), segs=14, smooth=2)
    arms = []
    for i, (z, a) in enumerate(((0.050, -2.55), (0.0, -1.75), (-0.050, -0.72))):
        c, s = cos(a), sin(a)
        ln = 0.42
        tube([(0.012 * c, -0.048 + 0.012 * s, z), (ln * c, -0.048 + ln * s, z)], 0.0075, BRASS, 10)
        turn([(0.010, -0.014), (0.0165, -0.010), (0.0165, 0.010), (0.010, 0.014)], BRASS, (0, -0.048, z), segs=14)
        ball(0.0125, (ln * c, -0.048 + ln * s, z), BRASS, segs=12)
        arms.append((z, a))
    for (z, a), x0, x1, f, b, m, k in ((arms[0], 0.09, 0.39, 0.46, 0.34, LINEN, 2), (arms[2], 0.12, 0.38, 0.36, 0.44, "MAT_RvCanvasBlue", 6)):
        with group((0, -0.048, z), (0, 0, a)):
            drape(x0, x1, 0, 0, f, b, m, k, r=0.0075, nu=26, nv=12, thick=0.007, amp=0.010)


def pedal_bin():
    """Paperera de pedal d'esmalt amb la tapa mig oberta i el cubell interior."""
    m, r = "MAT_RvPaintCream", 0.128
    turn([(0, 0), (r + 0.004, 0), (r + 0.008, 0.006), (r + 0.006, 0.024), (r - 0.002, 0.030), (0, 0.030)], "MAT_RvPlasticBlack", segs=36)
    turn([(r, 0.026), (r, 0.350), (r + 0.004, 0.356), (r - 0.002, 0.362), (r - 0.006, 0.352), (r - 0.006, 0.060), (0, 0.060)], m, segs=36)
    ring(r + 0.0005, 0.0030, (0, 0, 0.300), CHROME, a=36, b=6)
    turn([(r - 0.009, 0.10), (r - 0.009, 0.352), (r - 0.013, 0.352), (r - 0.013, 0.20), (0, 0.20)], "MAT_FnZinc", segs=32)
    with group((0, r + 0.010, 0.364), (-0.98, 0, 0)):
        hoop([(r + 0.006, 0.0), (r + 0.007, 0.010), (r - 0.010, 0.028), (0.06, 0.043), (0, 0.046), (0, 0.040), (0.06, 0.037), (r - 0.014, 0.022), (r + 0.001, 0.006)], m, (0, -r - 0.010, 0), segs=36)
        tube([(-0.035, -r - 0.010, 0.040), (-0.030, -r - 0.010, 0.058), (0.030, -r - 0.010, 0.058), (0.035, -r - 0.010, 0.040)], 0.005, CHROME, 8, 3)
    for s in (-1, 1):
        box((0.018, 0.014, 0.040), (s * 0.028, r + 0.006, 0.350), CHROME, 0.003)
    cyl(0.005, 0.082, (0, r + 0.012, 0.364), CHROME, (0, pi / 2, 0), 8)
    tube([(0.0, r + 0.013, 0.355), (0.0, r + 0.013, 0.020)], 0.004, CHROME, 6)
    # Pedal
    pipe([(-0.022, -0.110, 0.016), (-0.022, -0.175, 0.026), (0.022, -0.175, 0.026), (0.022, -0.110, 0.016)], 0.0055, CHROME, 0.015, 8, 3)
    box((0.066, 0.034, 0.012), (0, -0.172, 0.031), "MAT_FnRubber", 0.004)
    for i in range(3):
        box((0.058, 0.0035, 0.003), (0, -0.181 + 0.009 * i, 0.0378), "MAT_FnRubber", 0.0)
    heap(0, -0.01, 0.235, 0.095, 0.090, 0.085, "MAT_FnPaper", 3, 0.003, 26, 7)
    cushion((0.075, 0.060, 0.050), (0.045, -0.040, 0.315), "MAT_FnPaperOld", 0.3, (0.4, 0.3, 0.5), 0.022, 0.016, 7)


def washstand():
    """Rentamans de ferro forjat amb palangana, gerro, mirallet i tovallola."""
    m = "MAT_FnBlack"
    ring(0.205, 0.0075, (0, 0, 0.760), m, a=36, b=8)
    ring(0.120, 0.006, (0, 0, 0.245), m, a=28, b=7)
    for i in range(3):
        a = pi / 2 + tau * i / 3
        c, s = cos(a), sin(a)
        tube([(0.205 * c, 0.205 * s, 0.762), (0.195 * c, 0.195 * s, 0.66), (0.110 * c, 0.110 * s, 0.50), (0.075 * c, 0.075 * s, 0.38), (0.120 * c, 0.120 * s, 0.245), (0.205 * c, 0.205 * s, 0.090), (0.245 * c, 0.245 * s, 0.012), (0.268 * c, 0.268 * s, 0.020), (0.266 * c, 0.266 * s, 0.042)],
             0.0085, m, 8, 4)
        with group((0, 0, 0), (0, 0, a)):
            scroll((0.150, 0.670), (0.105, 0.590), 0.026, m, 0, "S", 1, 0.0045, 1.0)
    turn([(0, 0.248), (0.118, 0.248), (0.118, 0.253), (0, 0.253)], m, segs=28)
    # Respatller: muntant, mirall i penja-tovalloles
    for s in (-1, 1):
        tube([(s * 0.110, 0.174, 0.760), (s * 0.125, 0.190, 0.92), (s * 0.114, 0.190, 1.03), (s * 0.076, 0.190, 1.064)], 0.0065, m, 8, 4)
        scroll((0.150, 1.02), (0.150, 0.88), 0.030, m, 0.190, "C", s, 0.0045, 1.0)
    ring(0.128, 0.0085, (0, 0.190, 1.165), m, FRONT, 36, 8)
    cyl(0.123, 0.006, (0, 0.188, 1.165), "MAT_FnMirror", FRONT, 36)
    cyl(0.121, 0.004, (0, 0.1945, 1.165), "MAT_FnPine", FRONT, 30)
    for i in range(3):
        petal(0, 1.300, pi / 2 + (i - 1) * 0.75, 0.055 if i == 1 else 0.042, 0.010, 0.190, m)
    pipe([(0.196, 0.06, 0.755), (0.285, 0.05, 0.735), (0.285, -0.13, 0.735), (0.182, -0.095, 0.755)], 0.006, m, 0.03, 8, 3)
    with group((0.285, -0.040, 0.735), (0, 0, pi / 2)):
        drape(-0.075, 0.080, 0, 0, 0.34, 0.27, LINEN, 4, r=0.006, nu=24, nv=9, thick=0.005, amp=0.010, freq=42)
    # Palangana i gerro d'esmalt amb filet blau
    turn([(0, 0.665), (0.085, 0.665), (0.110, 0.672), (0.165, 0.720), (0.195, 0.768), (0.232, 0.780), (0.238, 0.785), (0.232, 0.788), (0.192, 0.776), (0.160, 0.728), (0.105, 0.680), (0, 0.673)], ENAMEL, segs=40, angle=60)
    ring(0.2365, 0.0036, (0, 0, 0.785), "MAT_RvTileBlue", a=40, b=6)
    turn([(0, 0.70), (0.128, 0.70), (0.131, 0.7025), (0, 0.7025)], "MAT_RvWater", segs=32)
    with group((0.0, 0.0, 0.2525), (0, 0, -0.9)):
        turn([(0, 0), (0.066, 0), (0.070, 0.006), (0.092, 0.060), (0.096, 0.110), (0.078, 0.175), (0.052, 0.225), (0.050, 0.250), (0.062, 0.285), (0.058, 0.285), (0.046, 0.250), (0.046, 0.22), (0, 0.20)], ENAMEL, segs=30, smooth=2)
        ring(0.061, 0.0034, (0, 0, 0.285), "MAT_RvTileBlue", a=26, b=6)
        tube([(0.050, 0, 0.268), (0.100, 0, 0.292), (0.138, 0, 0.245), (0.128, 0, 0.160), (0.090, 0, 0.125)], [0.008, 0.009, 0.009, 0.008, 0.007], ENAMEL, 10, 4)
        sheet(lambda u, v: (-0.050 - 0.040 * v * (1 - (2 * u - 1) ** 2), (u - 0.5) * 0.068 * (1 - 0.35 * v), 0.262 + 0.030 * v), 10, 4, 0.004, ENAMEL)
    soap(-0.10, 0.215, 0.7690, 0.4) if False else None


def laundry_sink():
    """Safareig de pedra amb fregador inclinat, aixeta de llautó, sabó i roba en remull."""
    m = "MAT_RvSandstone"
    w, d, z0, h = 1.16, 0.62, 0.42, 0.44
    rng = random.Random(3)
    for s in (-1, 1):  # peus d'obra
        x = s * 0.40
        for k in range(6):
            z = 0.034 + 0.0685 * k
            off = 0.115 if k % 2 else 0.0
            for j in range(3):
                y0, y1 = max(-0.24, -0.24 + 0.232 * j - off), min(0.24, -0.24 + 0.232 * (j + 1) - off)
                if j == 2:
                    y1 = 0.24
                if y1 - y0 > 0.03:
                    box((0.115 + rng.uniform(-0.004, 0.004), y1 - y0 - 0.008, 0.060), (x, (y0 + y1) / 2, z), "MAT_RvBrickPlain", 0.004, segs=1)
        box((0.100, 0.470, 0.415), (x, 0, 0.209), "MAT_RvConcrete", 0.0)
    t = 0.075
    a, b = w / 2, d / 2
    oval([(z, a - e, b - e, b - e, p) for z, e, p in ((z0, 0.012, 16), (z0 + 0.010, 0.002, 16), (z0 + h - 0.018, 0.0, 16), (z0 + h - 0.004, 0.006, 16), (z0 + h, 0.018, 15), (z0 + h, t - 0.016, 13), (z0 + h - 0.006, t - 0.004, 13), (z0 + h - 0.022, t, 13), (z0 + 0.085, t + 0.012, 12), (z0 + 0.075, t + 0.05, 10))], m, 64, angle=40)
    box((0.055, d - 0.10, h - 0.09), (0.085, 0, z0 + h / 2 - 0.045), m, 0.014, segs=3)
    # Fregador ondulat a la dreta

    def board(u, v):
        x = 0.100 + 0.400 * u
        return x, (v - 0.5) * (d - 2 * t + 0.02), z0 + h - 0.050 - 0.130 * u + 0.0075 * sin(u * tau * 13)
    sheet(board, 78, 3, 0.030, m, 50)
    oval([(z0 + 0.10, 0.27, 0.215, 0.215, 8), (z0 + 0.285, 0.29, 0.232, 0.232, 8)], "MAT_RvWater", 32).location.x = -0.225
    heap(-0.27, 0.02, z0 + 0.255, 0.17, 0.15, 0.075, LINEN, 4, nu=26, nv=7)
    lay([(-0.345, 0.56), (-0.340, 0.72), (-0.332, 0.852), (-0.290, 0.882), (-0.240, 0.868), (-0.225, 0.78), (-0.205, 0.70)], -0.46, -0.20, "MAT_RvCanvasBlue", 0.013, 7, 26, 12, 0.007, "y", 30, 0.03, 5)
    lay([(0.105, z0 + h - 0.016), (0.24, z0 + h - 0.050), (0.36, z0 + h - 0.095), (0.45, z0 + h - 0.120)], -0.17, 0.10, "MAT_FnCheck", 0.018, 2, 20, 14, 0.006, "x", 24, 0.07)
    with group((0.28, 0.155, z0 + h - 0.0830), (0, 0.32, 0)):
        cushion((0.095, 0.065, 0.042), (0, 0, 0.018), "MAT_RvCheese", 0.1, (0, 0, 0.3), 0.009, 0.002, 5)
    # Ampit i aixeta
    box((w - 0.05, 0.045, 0.20), (0, d / 2 - 0.0235, z0 + h + 0.085), m, 0.014, segs=3)
    turn([(0, -0.003), (0.026, -0.003), (0.022, 0.008), (0.011, 0.012), (0.011, 0.075), (0, 0.075)], BRASS, (-0.225, d / 2 - 0.046, z0 + h + 0.115), FRONT, 16)
    tube([(-0.225, d / 2 - 0.115, z0 + h + 0.115), (-0.225, d / 2 - 0.170, z0 + h + 0.115), (-0.225, d / 2 - 0.200, z0 + h + 0.090), (-0.225, d / 2 - 0.200, z0 + h + 0.055)], [0.013, 0.013, 0.012, 0.014], BRASS, 12, 4)
    cross_tap(-0.225, d / 2 - 0.140, z0 + h + 0.126, BRASS, 1.1, BRASS)
    pipe([(-0.225, 0.0, z0 + 0.005), (-0.225, 0.0, 0.30), (-0.225, 0.16, 0.22), (-0.225, 0.16, 0.0)], 0.024, "MAT_RvLead", 0.05, 12, 4)
    with group((0.0, -0.10, 0), (0, 0, 1.2)):
        pail("MAT_FnZinc")


def washer_wringer():
    """Rentadora de rodet dels quaranta: cuba d'esmalt, escorredor de corrons i motor a la vista."""
    m = "MAT_RvPaintMint"
    turn([(0, 0.262), (0.10, 0.262), (0.225, 0.300), (0.262, 0.345), (0.275, 0.42), (0.278, 0.80), (0.290, 0.812), (0.290, 0.826), (0.278, 0.832), (0.266, 0.822), (0.262, 0.44), (0, 0.42)], m, segs=44, angle=45)
    for z in (0.40, 0.765):
        ring(0.2785, 0.0045, (0, 0, z), CHROME, a=44, b=6)
    for i in range(16):
        a = tau * i / 16
        tube([(0.2768 * cos(a), 0.2768 * sin(a), 0.435), (0.2785 * cos(a), 0.2785 * sin(a), 0.735)], 0.0055, m, 6)
    turn([(0, 0.0), (0.257, 0.0), (0.257, 0.003), (0, 0.003)], "MAT_RvWater", (0, 0, 0.70), segs=36)
    heap(0.03, -0.04, 0.688, 0.17, 0.15, 0.085, LINEN, 9, nu=28, nv=8)
    for i in range(4):
        a = pi / 4 + pi / 2 * i
        c, s = cos(a), sin(a)
        tube([(0.262 * c, 0.262 * s, 0.50), (0.285 * c, 0.285 * s, 0.36), (0.300 * c, 0.300 * s, 0.20), (0.312 * c, 0.312 * s, 0.095)], [0.024, 0.022, 0.018, 0.016], m, 10, 3)
        caster(0.312 * c, 0.312 * s, 0.034, 0.105, a + 0.5 * i, STEEL)
    ring(0.185, 0.008, (0, 0, 0.175), IRON, a=32, b=6)
    for i in range(2):
        a = pi / 4 + pi / 2 * i
        tube([(0.300 * cos(a), 0.300 * sin(a), 0.175), (-0.300 * cos(a), -0.300 * sin(a), 0.175)], 0.009, IRON, 8)
    # Motor
    turn([(0, -0.10), (0.055, -0.098), (0.072, -0.085), (0.076, -0.05), (0.076, 0.05), (0.072, 0.085), (0.055, 0.098), (0, 0.10)], IRON, (-0.02, 0, 0.258 - 0.0), (0, pi / 2, 0), 24)
    for i in range(6):
        ring(0.0765, 0.0025, (-0.065 + 0.018 * i, 0, 0.258), IRON, (0, pi / 2, 0), 24, 5)
    cyl(0.045, 0.018, (0.108, 0, 0.258), STEEL, (0, pi / 2, 0), 20, 0.003)
    # Columna i capçal de l'escorredor
    tube([(0, 0.305, 0.30), (0, 0.315, 0.60), (0, 0.315, 0.93)], [0.036, 0.030, 0.026], m, 14, 3)
    box((0.09, 0.055, 0.05), (0, 0.285, 0.44), m, 0.014)
    turn([(0, 0), (0.042, 0), (0.046, 0.012), (0.040, 0.030), (0, 0.034)], CHROME, (0, 0.315, 0.920), segs=22)
    with group((0, 0.315, 0.955), (0, 0, 0.30)):
        # corrons al llarg de -Y, per sobre de la cuba
        box((0.105, 0.070, 0.175), (0, 0.0, 0.085), m, 0.018, segs=3)
        box((0.075, 0.032, 0.165), (0, -0.395, 0.080), m, 0.012, segs=3)
        for z in (0.052, 0.112):
            cyl(0.027, 0.330, (0, -0.208, z), "MAT_RvIvory", FRONT, 22, 0.004)
            cyl(0.010, 0.395, (0, -0.205, z), STEEL, FRONT, 10)
        box((0.080, 0.375, 0.016), (0, -0.205, 0.158), m, 0.006)
        box((0.150, 0.350, 0.008), (-0.010, -0.205, 0.010), CHROME, 0.003, (0, 0.10, 0))
        tube([(0, -0.205, 0.164), (0, -0.205, 0.205)], 0.009, CHROME, 8)
        tube([(-0.055, -0.205, 0.210), (0, -0.205, 0.212), (0.055, -0.205, 0.210)], [0.010, 0.007, 0.010], "MAT_FnBakelite", 8, 2)
        tube([(0.052, 0.0, 0.10), (0.080, 0.0, 0.10), (0.110, 0.0, 0.155)], [0.007, 0.006, 0.006], CHROME, 8, 2)
        ball(0.015, (0.113, 0.0, 0.162), "MAT_FnRed", segs=12)
        # Llençol premsat entre els corrons
        lay([(-0.150, -0.235), (-0.145, -0.08), (-0.115, 0.045), (-0.060, 0.080), (0.0, 0.0805), (0.065, 0.082), (0.118, 0.045), (0.140, -0.06), (0.145, -0.16)], -0.320, -0.105, "MAT_FnCheck", 0.009, 5, 36, 12, 0.0035, "x", 34, 0.015, 4)
    pipe([(0.18, -0.16, 0.30), (0.20, -0.20, 0.20), (0.24, -0.26, 0.12), (0.24, -0.34, 0.020), (0.10, -0.42, 0.014), (-0.10, -0.40, 0.014)], 0.013, "MAT_FnRubber", 0.07, 10, 4)
    tube([(-0.10, 0.03, 0.25), (-0.22, 0.16, 0.12), (-0.26, 0.34, 0.012), (-0.10, 0.44, 0.006), (0.08, 0.40, 0.006)], 0.0045, "MAT_FnRubber", 6, 6)


def washer_70():
    """Rentadora dels setanta amb la porta d'ull de bou oberta i roba que en penja."""
    m, w, d, h = "MAT_RvPaintWhite", 0.60, 0.55, 0.84
    y = -d / 2
    for s in (-1, 1):
        box((0.018, d, h - 0.03), (s * (w - 0.018) / 2, 0, 0.03 + (h - 0.03) / 2), m, 0.005)
        for t in (-1, 1):
            turn([(0, 0), (0.020, 0), (0.021, 0.010), (0.009, 0.014), (0.009, 0.035), (0, 0.035)], "MAT_FnRubber", (s * 0.25, t * 0.22, 0), segs=14)
    box((w - 0.02, 0.010, h - 0.10), (0, d / 2 - 0.008, 0.45), "MAT_FnZinc", 0.0)
    box((w + 0.006, d + 0.012, 0.026), (0, -0.002, h + 0.010), m, 0.009, segs=3)
    # Frontal amb forat rodó: corona entre el quadrat i l'ull de bou
    cz, R = 0.385, 0.178
    n = 48
    import bmesh
    from pilot_car import new_object
    bm = bmesh.new()
    outer, mid, inner = [], [], []
    for i in range(n):
        a = tau * i / n
        c, s = cos(a), sin(a)
        k = 1 / max(abs(c) / 0.291, abs(s) / (0.292 if s > 0 else 0.318))
        outer.append(bm.verts.new((k * c, y, cz + k * s)))
        mid.append(bm.verts.new(((R + 0.014) * c, y, cz + (R + 0.014) * s)))
        inner.append(bm.verts.new((R * c, y + 0.022, cz + R * s)))
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new((outer[i], outer[j], mid[j], mid[i]))
        bm.faces.new((mid[i], mid[j], inner[j], inner[i]))
    ob = new_object(bm, "Frontal", m)
    mod = ob.modifiers.new("Gruix", "SOLIDIFY")
    mod.thickness, mod.offset = 0.004, 0.0
    L._apply_mods(ob)
    L._shade(ob, 40)
    add(ob)
    with group((0, y + 0.018, cz), (-pi / 2, 0, 0)):  # goma i tambor (z local cap endins)
        hoop([(R + 0.004, 0.0), (R - 0.014, -0.008), (R - 0.022, 0.010), (R - 0.012, 0.030), (R + 0.004, 0.034)], "MAT_FnRubber", segs=40)
        hoop([(R - 0.008, 0.028), (0.215, 0.050), (0.222, 0.10), (0.222, 0.30), (0.18, 0.345), (0, 0.352), (0, 0.346), (0.177, 0.339), (0.217, 0.298), (0.217, 0.10), (0.210, 0.055), (R - 0.012, 0.034)], "MAT_RvAluminium", segs=40)
        for k in range(3):
            a = 0.5 + tau * k / 3
            box((0.050, 0.030, 0.20), (0.200 * cos(a), 0.200 * sin(a), 0.20), "MAT_RvPlasticGrey", 0.012, (0, 0, a))
    # Tauler de comandaments, calaix i sòcol
    box((w - 0.024, 0.024, 0.140), (0, y + 0.006, 0.752), "MAT_RvPlasticGrey", 0.005)
    box((w - 0.026, 0.010, 0.006), (0, y - 0.004, 0.6795), CHROME, 0.002)
    box((0.175, 0.018, 0.095), (-0.185, y - 0.0045, 0.755), m, 0.006)
    box((0.115, 0.012, 0.022), (-0.185, y - 0.0125, 0.733), "MAT_RvPlasticBlack", 0.005)
    turn([(0, -0.003), (0.050, -0.003), (0.050, 0.002), (0.034, 0.005), (0.033, 0.026), (0.028, 0.030), (0, 0.030)], CHROME, (0.185, y - 0.006, 0.755), FRONT, 30)
    box((0.006, 0.004, 0.030), (0.193, y - 0.0365, 0.768), "MAT_FnRed", 0.001, (0, 0.55, 0))
    for i in range(12):
        a = tau * i / 12
        box((0.0022, 0.0016, 0.007), (0.185 + 0.057 * cos(a), y - 0.0065, 0.755 + 0.057 * sin(a)), PORC, 0.0, (0, pi / 2 - a, 0))
    for i in range(4):
        box((0.024, 0.016, 0.040), (-0.055 + 0.040 * i, y - 0.007, 0.748), ("MAT_FnRed" if i == 3 else PORC), 0.004, (0.12 if i == 1 else 0, 0, 0))
    box((w - 0.030, 0.012, 0.036), (0, y + 0.006, 0.050), "MAT_RvPlasticBlack", 0.003)
    turn([(0, 0), (0.030, 0), (0.028, 0.004), (0, 0.005)], "MAT_RvPlasticGrey", (0.215, y - 0.001, 0.105), FRONT, 18)
    # Porta oberta
    with group((-R - 0.030, y - 0.010, cz), (0, 0, -1.90)):
        with group((R + 0.030, 0, 0), (pi / 2, 0, 0)):
            hoop([(R + 0.022, 0.0), (R + 0.024, 0.012), (R + 0.012, 0.026), (R - 0.022, 0.030), (R - 0.034, 0.022), (R - 0.034, 0.006), (R - 0.022, -0.002)], CHROME, segs=40)
            hoop([(R - 0.030, 0.014), (R - 0.036, -0.030), (R - 0.052, -0.066), (0.060, -0.084), (0, -0.086), (0, -0.079), (0.060, -0.077), (R - 0.057, -0.060), (R - 0.042, -0.028), (R - 0.036, 0.016)], "MAT_RvGlassPane", segs=36)
        box((0.030, 0.026, 0.080), (2 * R + 0.042, -0.018, 0), CHROME, 0.008, segs=3)
    for z in (-0.045, 0.045):
        box((0.030, 0.022, 0.028), (-R - 0.030, y - 0.010, cz + z), CHROME, 0.004)
    # Roba
    heap(0.02, -0.06, cz - 0.200, 0.155, 0.150, 0.130, "MAT_RvCanvasBlue", 5, nu=28, nv=8)
    lay([(-0.345, 0.045), (-0.325, 0.120), (-0.305, 0.185), (-0.280, 0.232), (-0.215, 0.250), (-0.12, 0.265), (-0.05, 0.27)], -0.075, 0.085, LINEN, 0.014, 3, 26, 11, 0.006, "y", 34, 0.04)
    folded(0.13, 0.06, h + 0.0245, 0.26, 0.24, ["MAT_RvCanvasBlue", LINEN], 0.040, 7)
    box((0.16, 0.055, 0.21), (-0.15, 0.10, h + 0.129), "MAT_FnRed", 0.004, (0, 0, 0.2))
    box((0.11, 0.003, 0.085), (-0.1443, 0.0724, h + 0.145), "MAT_FnPaper", 0.0, (0, 0, 0.2))
    for x, mm in ((-0.20, "MAT_RvPlasticGrey"), (0.20, "MAT_FnRubber")):
        pipe([(x, d / 2 - 0.01, 0.70), (x, d / 2 + 0.035, 0.68), (x, d / 2 + 0.040, 0.25), (x * 0.6, d / 2 + 0.030, 0.10)], 0.012, mm, 0.04, 8, 4)


def mop_bucket():
    """Cubell de zinc amb escorredor i pal de fregar de tires recolzat."""
    pail("MAT_RvGalvanized")
    turn([(0, 0.13), (0.1085, 0.13), (0.1125, 0.150), (0, 0.150)], "MAT_RvWater", segs=28)
    # Con escorredor perforat
    with group((0.045, 0, 0)):
        oval([(0.165, 0.026, 0.030, 0.030), (0.170, 0.034, 0.038, 0.038), (0.272, 0.076, 0.098, 0.098), (0.284, 0.080, 0.103, 0.103), (0.290, 0.078, 0.100, 0.100), (0.284, 0.070, 0.092, 0.092), (0.180, 0.030, 0.034, 0.034)], "MAT_FnZinc", 28)
        for k, z in enumerate((0.200, 0.225, 0.250)):
            t = (z - 0.170) / 0.102
            for i in range(12):
                a = tau * (i + 0.5 * (k % 2)) / 12
                cyl(0.0052, 0.004, ((0.034 + 0.042 * t) * cos(a), (0.038 + 0.060 * t) * sin(a), z), DARK, (0, pi / 2 - 0.4, a), 6)
    # Pal recolzat a la vora i serrell mullat per terra
    top, foot = (0.42, 0.10, 1.30), (-0.215, -0.24, 0.115)
    top, foot = (0.30, 0.30, 1.32), (-0.055, -0.255, 0.105)
    tube([foot, [(a + b) / 2 for a, b in zip(foot, top)], top], [0.0125, 0.012, 0.0115], "MAT_FnPine", 12, 2)
    dx, dy, dz = [(b - a) for a, b in zip(foot, top)]
    ln = (dx * dx + dy * dy + dz * dz) ** 0.5
    ux, uy, uz = dx / ln, dy / ln, dz / ln
    tube([(foot[0] - 0.012 * ux, foot[1] - 0.012 * uy, foot[2] - 0.012 * uz), (foot[0] + 0.02 * ux, foot[1] + 0.02 * uy, foot[2] + 0.02 * uz), (foot[0] + 0.075 * ux, foot[1] + 0.075 * uy, foot[2] + 0.075 * uz)], [0.040, 0.034, 0.015], "MAT_FnZinc", 16, 3)
    tube([(top[0], top[1], top[2]), (top[0] + 0.012 * ux, top[1] + 0.012 * uy, top[2] + 0.012 * uz)], [0.013, 0.010], "MAT_FnRed", 10)
    rng = random.Random(6)
    for i in range(34):
        a = tau * i / 34 + rng.uniform(-0.08, 0.08)
        r = rng.uniform(0.10, 0.185)
        r0 = 0.014 + 0.018 * (i % 2)
        x0, y0, z0 = foot[0] - 0.010 * ux, foot[1] - 0.010 * uy, foot[2] - 0.004
        k = rng.uniform(-0.5, 0.5)
        tube([(x0 + r0 * cos(a), y0 + r0 * sin(a), z0), (x0 + (r0 + 0.030) * cos(a), y0 + (r0 + 0.030) * sin(a), 0.070), (x0 + r * 0.55 * cos(a + k * 0.4), y0 + r * 0.55 * sin(a + k * 0.4), 0.018), (x0 + r * cos(a + k), y0 + r * sin(a + k), 0.0085)],
             [0.007, 0.008, 0.0085, 0.006], "MAT_RvRope", 5, 3)
    lay([(-0.158, 0.13), (-0.150, 0.21), (-0.146, 0.268), (-0.137, 0.2865), (-0.124, 0.268), (-0.115, 0.20)], -0.075, 0.065, "MAT_FnBlanket", 0.008, 4, 20, 9, 0.004, "x", 40, 0.02, 4)


def toilet_set():
    """Conjunt d'escombreta amb pot, desembussador i portarotlles de peu."""
    with group((-0.17, 0.03, 0)):
        turn([(0, 0), (0.052, 0), (0.056, 0.006), (0.050, 0.05), (0.058, 0.115), (0.052, 0.150), (0.056, 0.158), (0.052, 0.160), (0.047, 0.150), (0.052, 0.115), (0, 0.04)], PORC, segs=26, smooth=2)
        tube([(0.004, 0, 0.06), (0.012, 0, 0.22), (0.022, 0, 0.42)], [0.007, 0.007, 0.010], "MAT_FnPine", 10, 2)
        ring(0.010, 0.0025, (0.023, 0, 0.432), CHROME, FRONT, 14, 5)
        turn([(0, 0.055), (0.030, 0.060), (0.036, 0.090), (0.030, 0.125), (0, 0.13)], "MAT_FnCoir", segs=14)
    with group((0.0, -0.09, 0), (0, 0, 0.4)):
        turn([(0.060, 0.0), (0.066, 0.004), (0.066, 0.012), (0.056, 0.045), (0.030, 0.072), (0.020, 0.080), (0.019, 0.110), (0, 0.112)], "MAT_FnRed", segs=28, smooth=2)
        tube([(0, 0, 0.10), (0.002, 0, 0.30), (0, 0, 0.52)], [0.0115, 0.0105, 0.0125], "MAT_FnPine", 12, 2)
    with group((0.17, 0.03, 0)):
        turn([(0, 0), (0.078, 0), (0.080, 0.008), (0.062, 0.018), (0.016, 0.026), (0, 0.026)], CHROME, segs=30)
        pipe([(0, 0, 0.02), (0, 0, 0.60), (0, -0.135, 0.60), (0, -0.135, 0.585)], 0.0065, CHROME, 0.02, 10, 4)
        cyl(0.0062, 0.145, (0.0, -0.060, 0.505), CHROME, FRONT, 10)
        hoop([(0.021, -0.052), (0.053, -0.052), (0.054, -0.048), (0.054, 0.048), (0.053, 0.052), (0.021, 0.052), (0.019, 0.048), (0.019, -0.048)], "MAT_FnPaper", (0, -0.068, 0.492), FRONT, 26)
        sheet(lambda u, v: (-0.0545 - 0.004 * sin(v * 5) - 0.003 * v, -0.068 + (u - 0.5) * 0.098, 0.492 - 0.17 * v), 4, 10, 0.0012, "MAT_FnPaper")
        for i in range(2):  # recanvi a la base
            hoop([(0.019, 0), (0.052, 0), (0.053, 0.004), (0.053, 0.094), (0.052, 0.098), (0.019, 0.098), (0.0185, 0.05)], "MAT_FnPaper", (0.002 * i, 0.001 * i, 0.0225 + 0.0995 * i), segs=26)


ASSETS = {
    "RV_MedicineCabinetMirror": (medicine_cabinet, "Armariet de farmaciola amb mirall, obert i amb flascons (z = 0 al centre)", "paret", ["bany", "casa", "motel", "hospital"]),
    "RV_GasWaterHeater": (gas_heater, "Escalfador de gas de paret amb tub de fums (z = 0 al centre)", "paret", ["bany", "cuina", "casa", "gas"]),
    "RV_ElectricWaterHeater": (water_heater, "Termo elèctric de paret amb termòmetre (z = 0 al centre)", "paret", ["bany", "cuina", "casa", "motel"]),
    "RV_TowelRailSwing": (towel_rail, "Tovalloler de tres braços giratoris amb tovalloles (z = 0 al centre)", "paret", ["bany", "cuina", "casa", "motel"]),
    "RV_PedalBin": (pedal_bin, "Paperera de pedal mig oberta", "terra", ["bany", "casa", "hospital", "motel"]),
    "RV_WashstandIron": (washstand, "Rentamans de ferro amb palangana, gerro i mirallet", "terra", ["bany", "dormitori", "casa", "poble", "refugi"]),
    "RV_LaundrySinkStone": (laundry_sink, "Safareig de pedra amb fregador i roba en remull", "terra", ["bugaderia", "pati", "casa", "poble"]),
    "RV_WasherWringer": (washer_wringer, "Rentadora antiga de cuba amb escorredor de corrons", "terra", ["bugaderia", "casa", "poble"]),
    "RV_WasherSeventies": (washer_70, "Rentadora dels setanta amb la porta oberta i roba", "terra", ["bugaderia", "casa", "motel", "cuina"]),
    "RV_MopBucket": (mop_bucket, "Cubell de zinc amb escorredor i pal de fregar", "terra", ["bany", "casa", "hospital", "motel", "neteja"]),
    "RV_ToiletAccessories": (toilet_set, "Escombreta, desembussador i portarotlles de peu", "terra", ["bany", "motel", "casa", "neteja"]),
}
_ = (bar, scroll, nz, loft)
