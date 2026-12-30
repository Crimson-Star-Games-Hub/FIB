"""Peces fixes de l'Hospital Central que abans es feien amb caixes des del codi."""
from math import cos, pi, sin, tau

from furn_lib import box, caster, cyl, group, label, pipe, ring, turn
from furn_ward import crt, drawers

WHT, GRN, GRY, BLK = "MAT_FnEnamel", "MAT_FnEnamelGreen", "MAT_FnEnamelGrey", "MAT_FnBlack"
CHR, STL, RUB, BAK = "MAT_FnChrome", "MAT_FnSteel", "MAT_FnRubber", "MAT_FnBakelite"


def nurse_station():
    """Post d'infermeria: el públic a -Y, calaixos i monitor cap al personal."""
    for s in (-1, 1):
        box((0.040, 0.86, 0.955), (s * 1.38, 0.0, 0.4775), "MAT_FnOak", 0.004)
    for i in range(3):
        x = -0.905 + 0.905 * i
        box((0.893, 0.024, 0.80), (x, -0.400, 0.535), "MAT_FnOak", 0.004)
    box((2.72, 0.018, 0.82), (0, -0.375, 0.535), "MAT_FnShadow", 0.0)
    box((2.72, 0.040, 0.12), (0, -0.365, 0.062), "MAT_FnShadow", 0.0)
    box((2.84, 0.93, 0.040), (0, 0, 0.977), "MAT_FnFormicaGreen", 0.010, segs=3)
    for s in (-1, 1):
        box((0.50, 0.60, 0.85), (s * 1.09, 0.08, 0.525), GRY, 0.005)
        with group((s * 1.09, 0.38, 0), (0, 0, pi)):
            drawers(0.47, -0.012, 0.115, (0.30, 0.24, 0.24), GRY)
    with group((-0.70, 0.02, 0.9975), (0, 0, pi - 0.12)):
        box((0.26, 0.24, 0.035), (0, 0.04, 0.0185), "MAT_FnPlastic", 0.006)
        crt(0.42, 0.34, 0.34, (0, -0.13, 0.210))
        box((0.44, 0.15, 0.026), (0.0, -0.30, 0.014), "MAT_FnPlastic", 0.006)
        box((0.41, 0.115, 0.010), (0.0, -0.30, 0.0305), GRY, 0.002)
    # Safates de paper, porta-retoladors, telèfon i carpeta clínica
    for i in range(3):
        box((0.34, 0.25, 0.008), (0.98, -0.18, 1.004 + 0.060 * i), GRY, 0.002)
        box((0.29, 0.20, 0.018), (0.98, -0.18, 1.018 + 0.060 * i), "MAT_FnPaper", 0.002, (0, 0, 0.05 * (i - 1)))
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(0.004, 0.158, (0.98 + sx * 0.16, -0.18 + sy * 0.115, 1.075), CHR, segs=6)
    with group((0.42, 0.05, 0.9975), (0, 0, pi + 0.2)):
        box((0.19, 0.20, 0.060), (0, 0, 0.030), BAK, 0.014, segs=3)
        cyl(0.052, 0.010, (0, -0.030, 0.064), "MAT_FnPlastic", segs=24)
        pipe([(-0.10, 0.065, 0.088), (-0.085, 0.065, 0.112), (0.085, 0.065, 0.112), (0.10, 0.065, 0.088)], 0.016, BAK, 0.03, 12)
        for s in (-1, 1):
            cyl(0.026, 0.026, (s * 0.10, 0.065, 0.082), BAK, segs=16, bevel=0.004)
    box((0.23, 0.32, 0.008), (0.03, 0.20, 1.0025), BAK, 0.003, (0, 0, 0.25))
    box((0.20, 0.27, 0.004), (0.03, 0.19, 1.0088), "MAT_FnPaper", 0.0, (0, 0, 0.25))
    turn([(0, 0), (0.036, 0), (0.038, 0.095), (0.034, 0.095), (0, 0.010)], GRN, (0.70, -0.20, 0.9975), segs=18)
    for i in range(4):
        a = tau * i / 4
        pipe([(0.70 + 0.01 * cos(a), -0.20 + 0.01 * sin(a), 1.01), (0.70 + 0.030 * cos(a), -0.20 + 0.030 * sin(a), 1.145)], 0.0038, ("MAT_FnRed", BLK, "MAT_FnEnamelBlue", "MAT_FnYellow")[i], 0, 6, 1)


def wall_tv():
    """Televisor de tub en un suport de paret; origen al pla del mur."""
    box((0.30, 0.020, 0.34), (0, -0.012, 0.0), BLK, 0.003)
    for s in (-1, 1):
        pipe([(s * 0.10, -0.02, -0.10), (s * 0.10, -0.20, -0.36), (s * 0.30, -0.24, -0.395)], 0.014, BLK, 0.05, 10)
    box((0.92, 0.46, 0.020), (0, -0.270, -0.405), BLK, 0.005)
    crt(1.02, 0.78, 0.44, (0, -0.515, 0.0), trace=False)
    for i in range(5):
        box((0.030, 0.008, 0.012), (0.24 + 0.045 * i, -0.517, -0.363), GRY, 0.002)
    cyl(0.005, 0.004, (-0.42, -0.5165, -0.363), "MAT_FnPilotRed", (pi / 2, 0, 0), 8)


def water_dispenser():
    """Font d'aigua amb garrafa, dues aixetes i got de paper."""
    for s in (-1, 1):
        for q in (-1, 1):
            cyl(0.018, 0.03, (s * 0.13, q * 0.13, 0.015), RUB, segs=12)
    box((0.34, 0.34, 0.90), (0, 0, 0.480), WHT, 0.016, segs=3)
    box((0.30, 0.008, 0.26), (0, -0.1705, 0.77), GRY, 0.004)
    box((0.26, 0.010, 0.40), (0, -0.1710, 0.30), WHT, 0.006)
    for i in range(5):
        box((0.18, 0.004, 0.006), (0, -0.1770, 0.18 + 0.022 * i), BLK, 0.0)
    for s, m in ((-1, "MAT_FnRed"), (1, "MAT_FnEnamelBlue")):
        cyl(0.013, 0.05, (s * 0.060, -0.195, 0.80), "MAT_FnPlastic", (pi / 2, 0, 0), 12)
        pipe([(s * 0.060, -0.215, 0.805), (s * 0.060, -0.215, 0.765)], 0.011, "MAT_FnPlastic", 0, 10, 1)
        box((0.026, 0.040, 0.012), (s * 0.060, -0.218, 0.822), m, 0.004)
    box((0.24, 0.085, 0.016), (0, -0.212, 0.655), GRY, 0.005)
    turn([(0, 0), (0.024, 0), (0.033, 0.075), (0.031, 0.075), (0, 0.004)], "MAT_FnPaper", (0.06, -0.212, 0.6635), segs=16)
    turn([(0.075, 0), (0.135, 0), (0.140, 0.012), (0.075, 0.030)], GRY, (0, 0, 0.930), segs=28)
    turn([(0, 0.0), (0.028, 0.0), (0.030, 0.045), (0.110, 0.095), (0.133, 0.125), (0.136, 0.17), (0.131, 0.18), (0.136, 0.19), (0.136, 0.27), (0.131, 0.28), (0.136, 0.29), (0.136, 0.37), (0.120, 0.395), (0, 0.390)],
         "MAT_FnGlassWater", (0, 0, 0.935), segs=30)


def stool():
    """Tamboret de quiròfan amb cargol, reposapeus i rodes."""
    for i in range(5):
        a = tau * i / 5
        pipe([(0, 0, 0.115), (0.15 * cos(a), 0.15 * sin(a), 0.105), (0.255 * cos(a), 0.255 * sin(a), 0.078)], 0.014, CHR, 0.05, 8, 3)
        caster(0.255 * cos(a), 0.255 * sin(a), 0.030, 0.085, a)
        pipe([(0, 0, 0.27), (0.185 * cos(a), 0.185 * sin(a), 0.27)], 0.006, CHR, 0, 6, 1)
    ring(0.185, 0.009, (0, 0, 0.27), CHR, a=36, b=8)
    turn([(0, 0.08), (0.032, 0.08), (0.036, 0.13), (0.024, 0.15), (0.024, 0.30), (0.014, 0.305), (0.014, 0.525), (0.060, 0.535), (0, 0.54)], CHR, segs=18)
    turn([(0, 0.536), (0.165, 0.536), (0.178, 0.546), (0.180, 0.575), (0.170, 0.598), (0.120, 0.610), (0, 0.606)], "MAT_FnVinylGreen", segs=36, angle=60.0)
    ring(0.179, 0.0042, (0, 0, 0.549), CHR, a=40, b=6)


def wall_oxygen():
    """Presa d'oxigen de capçalera amb cabalímetre i humidificador."""
    box((0.46, 0.050, 0.30), (0, -0.026, 0), WHT, 0.010, segs=3)
    box((0.42, 0.006, 0.022), (0, -0.0515, 0.115), GRN, 0.0)
    for x, m in ((-0.13, WHT), (0.13, "MAT_FnYellow")):
        turn([(0, 0), (0.040, 0), (0.040, 0.010), (0.030, 0.014), (0.030, 0.024), (0.016, 0.026), (0, 0.012)], CHR, (x, -0.050, 0.0), (pi / 2, 0, 0), 22)
        ring(0.036, 0.0045, (x, -0.062, 0.0), m, (pi / 2, 0, 0), 22, 6)
        label(x, -0.0505, -0.095, 0.06, 0.018)
    box((0.032, 0.034, 0.034), (-0.13, -0.086, 0.0), CHR, 0.005)
    pipe([(-0.13, -0.092, 0.02), (-0.13, -0.092, 0.17)], 0.014, "MAT_FnGlassClear", 0, 12, 1)
    turn([(0, 0), (0.026, 0), (0.031, 0.012), (0.031, 0.090), (0.026, 0.096), (0, 0.096)], "MAT_FnGlassClear", (-0.13, -0.092, -0.115), segs=18)
    pipe([(-0.13, -0.120, -0.06), (-0.05, -0.135, -0.19), (0.07, -0.110, -0.17), (0.05, -0.085, -0.02), (0.0, -0.070, 0.06)], 0.0045, GRN, 0.07, 8)
    box((0.022, 0.026, 0.030), (0.0, -0.064, 0.075), CHR, 0.004)


def radiator():
    """Radiador de fosa de tres metres; origen al centre, contra la paret."""
    n = 38
    for i in range(n):
        x = -1.41 + 2.82 * i / (n - 1)
        for y in (-0.050, -0.105):
            box((0.046, 0.034, 0.54), (x, y, 0.0), WHT, 0.012, segs=1)
        box((0.050, 0.098, 0.045), (x, -0.0775, 0.255), WHT, 0.014, segs=1)
        box((0.050, 0.098, 0.045), (x, -0.0775, -0.255), WHT, 0.014, segs=1)
    for z in (-0.255, 0.255):
        pipe([(-1.44, -0.0775, z), (1.44, -0.0775, z)], 0.017, WHT, 0, 10, 1)
    for x in (-1.1, 0.0, 1.1):
        box((0.030, 0.050, 0.030), (x + 0.038, -0.024, 0.20), BLK, 0.002)
    pipe([(1.44, -0.0775, -0.255), (1.50, -0.0775, -0.255), (1.50, -0.0775, -0.54)], 0.013, "MAT_FnCopper", 0.03, 10)
    turn([(0, 0), (0.017, 0), (0.022, 0.010), (0.022, 0.034), (0, 0.040)], BAK, (1.44, -0.0775, 0.255), (0, pi / 2, 0), 14)


ASSETS = {"BH_NurseStation": nurse_station, "BH_WallTV": wall_tv, "BH_WaterDispenser": water_dispenser,
          "BH_Stool": stool, "BH_WallOxygen": wall_oxygen, "BH_Radiator": radiator}
