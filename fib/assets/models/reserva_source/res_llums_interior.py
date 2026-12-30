"""Llums de sostre: aranyes, plafons, penjants i garlandes. Tots pengen de z = 0 cap avall."""
import random
from math import cos, pi, sin, tau

from furn_lib import ball, bar, box, cyl, group, pipe, ring, turn
from res_llums_lib import *  # noqa: F401,F403

FAMILY = "llums"


def _drum(r, z1, z0, step, mid=2, segs=8):
    """Tambor facetat de vidre amb nervis, ribet i graó cap al tambor següent."""
    shell([(r, z0), (r, z1)], 0.006, ALA, segs=segs, angle=20)
    hoop(r - step, r + 0.022, z0 - 0.026, z0 - 0.002, LAC, segs, 20)
    hoop(r + 0.004, r + 0.030, z0 - 0.018, z0 - 0.010, G, segs, 20)
    hoop(r - 0.012, r + 0.018, z1 - 0.004, z1 + 0.020, G, segs, 20)
    for i in range(segs):
        a, b = tau * i / segs, tau * (i + 1) / segs
        p, q = Vector((r * cos(a), r * sin(a), 0)), Vector((r * cos(b), r * sin(b), 0))
        with group(p, (0, 0, a)):
            box((0.018, 0.022, z1 - z0 + 0.05), (0.004, 0, (z0 + z1) / 2), G, 0.004)
        for k in range(mid):
            c = p.lerp(q, (k + 1) / (mid + 1))
            with group(c, (0, 0, (a + b) / 2)):
                box((0.007, 0.006, z1 - z0 - 0.004), (0.001, 0, (z0 + z1) / 2), G, 0.0)


def chandelier_large():
    canopy(0.17, G, 0.09)
    turn([(0, -0.02), (0.10, -0.02), (0.10, -0.085), (0, -0.085)], LAC, segs=8, angle=20)
    cyl(0.013, 0.66, (0, 0, -0.42), G, segs=12)
    turn([(0, -0.07), (0.02, -0.06), (0.052, 0), (0.02, 0.06), (0, 0.07)], LAC, (0, 0, -0.36), segs=8, angle=20)
    for i in range(8):
        a = tau * (i + 0.5) / 8
        tube([(0.052 * cos(a), 0.052 * sin(a), -0.075), (0.585 * cos(a), 0.585 * sin(a), -0.760)], 0.005, G, 6)
    turn([(0, -0.70), (0.06, -0.70), (0.09, -0.72), (0.625, -0.752), (0.625, -0.758), (0, -0.758)], BRZ, segs=8, angle=20)
    for r, z1, z0, st, mid in ((0.64, -0.77, -0.99, 0.17, 3), (0.48, -1.035, -1.31, 0.17, 2), (0.32, -1.355, -1.68, 0.17, 1), (0.16, -1.725, -2.04, 0.16, 1)):
        _drum(r, z1, z0, st, mid)
    for i in range(8):
        # Aletes de gratacel que baixen seguint els graons
        with group((0, 0, 0), (0, 0, tau * (i + 0.5) / 8)):
            plate([(0.592, -0.80), (0.655, -0.80), (0.655, -1.10), (0.600, -1.16), (0.505, -1.16), (0.505, -1.42), (0.450, -1.48), (0.355, -1.48), (0.355, -1.76), (0.31, -1.82), (0.297, -1.72), (0.297, -1.36), (0.443, -1.36), (0.443, -1.03), (0.592, -1.03)], -0.004, 0.004, G)
    turn([(0, -2.30), (0.012, -2.28), (0.016, -2.24), (0.05, -2.17), (0.052, -2.15), (0.03, -2.14), (0.10, -2.085), (0.11, -2.06), (0, -2.055)], G, segs=16)


def chandelier_medium():
    """Nucli de lacat amb sis aletes i tubs de vidre a la punta."""
    canopy(0.11, G, 0.07)
    cyl(0.011, 0.42, (0, 0, -0.27), G, segs=12)
    for r0, z1, z0, m in ((0.050, -0.44, -0.50, G), (0.085, -0.485, -0.90, LAC), (0.062, -0.89, -1.00, G), (0.040, -0.98, -1.07, LAC)):
        turn([(0, z0), (r0 - 0.006, z0), (r0, z0 + 0.006), (r0, z1 - 0.006), (r0 - 0.006, z1), (0, z1)], m, segs=12, angle=25)
    for z in (-0.53, -0.55, -0.57, -0.84, -0.86):
        ring(0.0845, 0.004, (0, 0, z), G, a=24, b=6)
    turn([(0, -1.16), (0.006, -1.15), (0.022, -1.10), (0.028, -1.075), (0, -1.06)], G, segs=14)
    for i in range(6):
        with group((0, 0, 0), (0, 0, tau * i / 6)):
            plate([(0.07, -0.60), (0.40, -0.52), (0.44, -0.52), (0.44, -0.55), (0.36, -0.60), (0.36, -0.63), (0.27, -0.66), (0.27, -0.69), (0.18, -0.73), (0.18, -0.76), (0.07, -0.81)], -0.005, 0.005, G)
            plate([(0.08, -0.635), (0.33, -0.572), (0.25, -0.64), (0.16, -0.70), (0.08, -0.77)], -0.008, 0.008, LAC, 0.001)
            with group((0.42, 0, -0.53)):
                turn([(0, -0.022), (0.030, -0.022), (0.052, -0.006), (0.052, 0.010), (0, 0.010)], G, segs=20)
                cyl(0.042, 0.265, (0, 0, 0.140), GLOBE, segs=20)
                for z in (0.075, 0.085, 0.205):
                    ring(0.0425, 0.0028, (0, 0, z), G, a=20, b=5)
                turn([(0, 0.268), (0.047, 0.268), (0.047, 0.280), (0.030, 0.288), (0.030, 0.300), (0.012, 0.306), (0, 0.322)], G, segs=20)
                turn([(0, -0.075), (0.007, -0.066), (0.016, -0.035), (0.020, -0.018), (0, -0.018)], G, segs=12)


def chandelier_crystal():
    """Vuit braços en S amb platerets, garlandes i llàgrimes de vidre tallat; una espelma s'ha perdut."""
    canopy(0.085, G, 0.06)
    chain((0, 0, -0.06), (0, 0, -0.34), G, 0.042, 0.0038)
    ring(0.018, 0.0035, (0, 0, -0.355), G, (pi / 2, 0, 0), 14, 6)
    turn([(0, -1.13), (0.02, -1.12), (0.055, -1.07), (0.062, -1.04), (0.03, -1.00), (0.022, -0.96), (0.05, -0.92), (0.062, -0.88), (0.05, -0.84), (0.02, -0.80), (0.016, -0.72), (0.034, -0.68), (0.040, -0.64), (0.020, -0.59), (0.013, -0.50), (0.026, -0.46), (0.018, -0.42), (0.008, -0.37), (0, -0.37)],
         G, segs=20, smooth=2)
    pts = []
    shell([(0.150, -0.492), (0.120, -0.500), (0.045, -0.478), (0.015, -0.470)], 0.004, G, segs=24)
    for k in range(16):
        a, b = tau * k / 16, tau * (k + 1) / 16
        p, q = (0.150 * cos(a), 0.150 * sin(a), -0.495), (0.150 * cos(b), 0.150 * sin(b), -0.495)
        pts += strand(p, q, 0.045, 5, 0.0065)[:-1]
        pts += [((p[0], p[1], -0.530), 0.013)]
    for i in range(8):
        a = tau * i / 8
        c, s = cos(a), sin(a)
        arm([(q * c, q * s, z) for q, z in ((0.04, -0.93), (0.14, -1.02), (0.27, -1.03), (0.38, -0.95), (0.44, -0.86), (0.43, -0.80))], 0.0085, G, 4, 7, 0.006)
        tube([(q * c, q * s, z) for q, _, z in scroll((0.235, 0, -0.955), 0.055, 1.1, -1.7, -1, 12)], 0.0045, G, 5)
        x, y = 0.43 * c, 0.43 * s
        shell([(0.006, -0.800), (0.020, -0.800), (0.044, -0.790), (0.052, -0.778)], 0.003, CLEAR, (x, y, 0), segs=16)
        turn([(0, -0.802), (0.010, -0.802), (0.017, -0.780), (0.017, -0.768), (0, -0.768)], G, (x, y, 0), segs=12)
        if i != 5:
            candle_bulb(x, y, -0.770, 0.080)
        else:
            cyl(0.006, 0.030, (x, y, -0.757), BAK, segs=8)
        for k in range(6):
            b = tau * k / 6 + a
            pts.append(((x + 0.050 * cos(b), y + 0.050 * sin(b), -0.808), 0.0125))
        a2 = tau * (i + 1) / 8
        if i != 2:
            pts += strand((x, y, -0.79), (0.43 * cos(a2), 0.43 * sin(a2), -0.79), 0.095, 12)
        pts += strand((0.145 * c, 0.145 * s, -0.50), (x, y, -0.785), 0.085, 13)
        pts.append(((0.27 * c, 0.27 * s, -1.075), 0.022))
        pts.append(((0.055 * c, 0.055 * s, -1.10), 0.015))
    gems(pts + [((0, 0, -1.175), 0.034)], "MAT_FnMirror", 1.4)


def chandelier_iron():
    """Corona de ferro forjat amb espelmes de cera, penjada amb cadenes."""
    pipe([(0, 0, 0), (0, 0, -0.035), (0.03, 0, -0.065), (0, 0, -0.095), (-0.028, 0, -0.07)], 0.007, IRON, 0.03, 8, 3)
    turn([(0, 0), (0.05, 0), (0.046, -0.010), (0, -0.012)], IRON, segs=12)
    ring(0.030, 0.006, (0, 0, -0.118), IRON, (pi / 2, 0, 0), 18, 7)
    hoop(0.545, 0.557, -1.115, -1.055, IRON, 40)
    hoop(0.300, 0.310, -0.985, -0.950, IRON, 28)
    for i in range(4):
        a = tau * i / 4 + pi / 4
        c, s = cos(a), sin(a)
        chain((0.012 * c, 0.012 * s, -0.145), (0.305 * c, 0.305 * s, -0.925), IRON, 0.064, 0.0050)
        ring(0.013, 0.004, (0.305 * c, 0.305 * s, -0.938), IRON, (pi / 2, 0, a), 12, 5)
        with group((0, 0, 0), (0, 0, a)):
            tube([(0.302, 0, -0.975), (0.36, 0, -0.99), (0.44, 0, -1.03), (0.50, 0, -1.10), (0.545, 0, -1.10)], 0.008, IRON, 6)
            tube([(0.302, 0, -0.985), (0.20, 0, -1.02), (0.10, 0, -1.04), (0, 0, -1.045)], 0.008, IRON, 6)
            tube(scroll((0.40, 0, -1.085), 0.052, 1.2, 1.2, 1, 14), 0.0055, IRON, 5)
    turn([(0, -1.11), (0.010, -1.10), (0.022, -1.075), (0.014, -1.055), (0.034, -1.045), (0.026, -1.025), (0, -1.02)], IRON, segs=12)
    for i in range(12):
        # Reblons i fulla retallada sota la corona
        with group((0, 0, 0), (0, 0, tau * i / 12)):
            ball(0.009, (0.558, 0, -1.085), IRON, segs=8)
            with group((0.551, 0, 0), (0, 0, pi / 2)):
                plate([(-0.030, -1.110), (0.030, -1.110), (0.016, -1.135), (0, -1.170), (-0.016, -1.135)], -0.003, 0.003, IRON, 0.001)
    hs = (0.13, 0.09, 0.16, 0.05, 0.12, 0.145, 0.07, 0.11)
    for i in range(12):
        if i % 3 == 1:
            continue
        a = tau * i / 12 + tau / 24
        q, z = (0.551, -1.055)
        x, y = q * cos(a), q * sin(a)
        turn([(0, -0.004), (0.020, -0.004), (0.046, 0.010), (0.052, 0.020), (0.048, 0.020), (0.018, 0.004), (0, 0.004)], IRON, (x, y, z), segs=14)
        k = i * 2 // 3
        candle(x, y, z + 0.002, 0.019, hs[k], k not in (3, 6), i, drips=2)


def ceiling_deco():
    """Plafó de tres graons de vidre amb raigs de llautó."""
    turn([(0, 0), (0.36, 0), (0.36, -0.018), (0.345, -0.024), (0, -0.024)], LAC, segs=40)
    for r, z1, z0 in ((0.315, -0.02, -0.075), (0.215, -0.07, -0.125), (0.115, -0.12, -0.175)):
        turn([(0, z0), (r - 0.012, z0), (r, z0 + 0.012), (r, z1), (0, z1)], ALA, segs=40)
        hoop(r - 0.010, r + 0.010, z1 - 0.014, z1 - 0.004, G, 40)
    for i in range(12):
        with group((0, 0, 0), (0, 0, tau * i / 12)):
            plate([(0.06, -0.185), (0.125, -0.185), (0.125, -0.135), (0.225, -0.135), (0.225, -0.085), (0.325, -0.085), (0.335, -0.020), (0.352, -0.020), (0.345, -0.105), (0.245, -0.105), (0.245, -0.155), (0.145, -0.155), (0.140, -0.200), (0.06, -0.200)][::1], -0.004 if i % 2 else -0.007, 0.004 if i % 2 else 0.007, G)
    turn([(0, -0.245), (0.010, -0.238), (0.020, -0.215), (0.055, -0.205), (0.075, -0.190), (0.075, -0.170), (0, -0.170)], G, segs=24)


def ceiling_opal():
    """Plafó d'escola: bol d'opal amb anells, subjecte amb tres cargols de cromat."""
    turn([(0, 0), (0.155, 0), (0.160, -0.010), (0.150, -0.045), (0.128, -0.060), (0, -0.060)], CHR, segs=36)
    prof = [(0.118, -0.040), (0.120, -0.066), (0.150, -0.082), (0.188, -0.105), (0.200, -0.135), (0.192, -0.165), (0.180, -0.172), (0.168, -0.196), (0.154, -0.202), (0.135, -0.222), (0.120, -0.227), (0.085, -0.243), (0.040, -0.251), (0, -0.252)]
    shell(prof, 0.005, GLOBE, segs=40, angle=28)
    for i in range(3):
        a = tau * i / 3 + 0.4
        with aim((0.150 * cos(a), 0.150 * sin(a), -0.050), (cos(a), sin(a), 0)):
            turn([(0, -0.03), (0.004, -0.03), (0.004, 0.006), (0.010, 0.008), (0.010, 0.020), (0, 0.022)], CHR, segs=10)
    ring(0.121, 0.004, (0, 0, -0.063), CHR, a=32, b=6)


def pendant_globes():
    """Raïm de cinc globus d'opal amb cables a alçades diferents."""
    turn([(0, 0), (0.235, 0), (0.235, -0.022), (0.225, -0.028), (0, -0.028)], CHR, segs=40)
    for i, (r, z, m) in enumerate(((0.110, -1.32, GLOBE), (0.085, -0.92, GLOBE), (0.130, -0.70, GLOBE), (0.075, -1.12, "MAT_RvGlassSmoke"), (0.095, -0.50, GLOBE))):
        a = tau * i / 5 + 0.5
        q = (0.05, 0.17, 0.205, 0.19, 0.195)[i]
        x, y = q * cos(a), q * sin(a)
        turn([(0, 0.004), (0.012, 0.004), (0.010, -0.012), (0, -0.012)], CHR, (x, y, -0.030), segs=12)
        tube([(x, y, -0.034), (x, y, z + r + 0.05)], 0.0028, BLK, 6)
        turn([(0, r + 0.058), (0.008, r + 0.056), (0.022, r + 0.040), (0.036, r + 0.030), (0.038, r - 0.008), (0, r - 0.008)], CHR, (x, y, z), segs=20)
        ball(r, (x, y, z), m, segs=24)
        ring(0.0385, 0.0025, (x, y, z + r + 0.012), CHR, a=20, b=5)
        if m != GLOBE:
            ball(0.026, (x, y, z), BULB, segs=10)


def _tulip(mat=GLOBE, s=1.0):
    """Tulipa de vidre ondulat; surt de l'origen cap a +Z."""
    turn([(0, -0.012), (0.016, -0.012), (0.026, 0.002), (0.030, 0.020), (0.024, 0.026), (0, 0.026)], G, segs=16)

    def wavy(a, t, r, z):
        w = max(0.0, t - 0.35) / 0.65
        return r * (1 + 0.10 * w * w * cos(6 * a)), z + 0.010 * w ** 3 * cos(6 * a)
    shell([(0.024 * s, 0.016), (0.034 * s, 0.034 * s), (0.056 * s, 0.062 * s), (0.064 * s, 0.092 * s), (0.062 * s, 0.118 * s), (0.074 * s, 0.140 * s), (0.092 * s, 0.150 * s)], 0.003, mat, segs=36, angle=80, smooth=2, fn=wavy)
    bulb((0, 0, 0.020), (0, 0, 1), 0.022)


def pendant_tulips():
    """Llum de tres tulipes de vidre sobre braços de llautó corbats."""
    canopy(0.065, G, 0.05)
    cyl(0.0085, 0.42, (0, 0, -0.25), G, segs=10)
    turn([(0, -0.62), (0.010, -0.61), (0.020, -0.575), (0.014, -0.555), (0.034, -0.535), (0.042, -0.505), (0.030, -0.475), (0.013, -0.455), (0.020, -0.44), (0.010, -0.42), (0, -0.42)], G, segs=18, smooth=2)
    for i in range(3):
        with group((0, 0, 0), (0, 0, tau * i / 3 + 0.3)):
            arm([(0.03, 0, -0.51), (0.11, 0, -0.545), (0.20, 0, -0.50), (0.275, 0, -0.44), (0.325, 0, -0.47), (0.330, 0, -0.52)], 0.0065, G, 4, 8)
            tube(scroll((0.16, 0, -0.475), 0.045, 1.15, -1.9, 1, 14), 0.0038, G, 5)
            tube([(0.075, 0, -0.44), (0.045, 0, -0.41), (0.010, 0, -0.40)], 0.0036, G, 5)
            with aim((0.331, 0, -0.522), (0.10, 0, -1)):
                _tulip()


def pendant_billiard():
    """Llum de billar: barra de llautó amb tres campanes i vidrets penjant."""
    for s in (-1, 1):
        with group((s * 0.42, 0, 0)):
            canopy(0.045, G, 0.032)
        chain((s * 0.42, 0, -0.035), (s * 0.42, 0, -0.66), G, 0.036, 0.0032)
        ring(0.014, 0.0035, (s * 0.42, 0, -0.672), G, (pi / 2, 0, 0), 14, 6)
        turn([(0, 0), (0.006, 0.004), (0.017, 0.022), (0.010, 0.040), (0.0165, 0.046), (0, 0.046)], G, (s * 0.745, 0, -0.700), (0, -s * pi / 2, 0), segs=14)
    cyl(0.0115, 1.42, (0, 0, -0.700), G, (0, pi / 2, 0), 14)
    for x in (-0.42, 0.42):
        cyl(0.0155, 0.030, (x, 0, -0.700), G, (0, pi / 2, 0), 14, 0.003)
    arm([(-0.42, 0, -0.045), (-0.36, 0.01, -0.30), (-0.30, 0.01, -0.62), (-0.24, 0.006, -0.688)], 0.0032, BLK, 5, 6)
    for x in (-0.50, 0, 0.50):
        turn([(0, -0.80), (0.022, -0.80), (0.022, -0.745), (0.014, -0.735), (0.016, -0.690), (0, -0.690)], G, (x, 0, 0), segs=16)
        prof = [(0.022, -0.755), (0.040, -0.760), (0.052, -0.775), (0.058, -0.800), (0.100, -0.840), (0.150, -0.885), (0.176, -0.925), (0.178, -0.945)]
        shell(prof, 0.003, G, (x, 0, 0), segs=32, angle=50)
        shell([(r - 0.0045, z - 0.0035) for r, z in prof[3:]], 0.002, "MAT_FnEnamel", (x, 0, 0), segs=28, angle=50)
        ring(0.1775, 0.0045, (x, 0, -0.946), G, a=36, b=6)
        for z, r in ((-0.843, 0.1035), (-0.888, 0.1535)):
            ring(r, 0.0028, (x, 0, z), G, a=32, b=5)
        bulb((x, 0, -0.795), (0, 0, -1), 0.030)


def pendant_wicker():
    """Campana de vímet trenat amb la vora desfeta."""
    canopy(0.05, "MAT_FnWalnut", 0.035)
    tube([(0, 0, -0.03), (0.004, 0, -0.30), (0, 0, -0.60)], 0.0035, "MAT_RvRope", 6)
    turn([(0, -0.60), (0.034, -0.60), (0.036, -0.612), (0.030, -0.622), (0, -0.622)], "MAT_FnWalnut", segs=16)
    prof = curve([(0.034, 0, -0.608), (0.115, 0, -0.640), (0.185, 0, -0.710), (0.225, 0, -0.810), (0.235, 0, -0.905)], 3)
    n = len(prof) - 1
    for d in (-1, 1):
        for i in range(20):
            a = tau * i / 20
            tube([((p.x + 0.0012 * d) * cos(a + d * 0.85 * k / n), (p.x + 0.0012 * d) * sin(a + d * 0.85 * k / n), p.z) for k, p in enumerate(prof)], 0.0032, "MAT_RvWicker", 5)
    for k, w in ((0, 0.005), (4, 0.004), (8, 0.004), (n, 0.009)):
        ring(prof[k].x, w, (0, 0, prof[k].z), "MAT_RvWicker", a=36, b=6)
    # Banda atapeïda de sota i brins solts
    shell([(prof[n - 3].x + 0.001, prof[n - 3].z), (prof[n].x + 0.001, prof[n].z)], 0.006, "MAT_RvWicker", segs=72, angle=80, fn=lambda a, t, r, z: (r + 0.0028 * cos(36 * a), z))
    rng = random.Random(4)
    for i in range(7):
        a = 0.5 + 0.28 * i + rng.uniform(-0.1, 0.1)
        r = prof[n].x
        tube(curve([(r * cos(a), r * sin(a), -0.902), ((r + 0.012) * cos(a), (r + 0.012) * sin(a), -0.93), ((r + rng.uniform(-0.01, 0.035)) * cos(a + 0.06), (r + 0.02) * sin(a + 0.06), -0.935 - rng.uniform(0.015, 0.06))], 2), 0.0018, "MAT_RvWicker", 4)
    bulb((0, 0, -0.618), (0, 0, -1), 0.036)


def pendant_counterweight():
    """Llum de menjador que puja i baixa: politges, contrapès i pantalla de tela amb serrell de vidrets."""
    canopy(0.075, G, 0.05)
    for s in (-1, 1):
        pipe([(0, 0, -0.05), (s * 0.035, 0, -0.085), (s * 0.075, 0, -0.085)], 0.006, G, 0.02, 7, 2)
        turn([(0, -0.008), (0.022, -0.008), (0.018, -0.002), (0.018, 0.002), (0.022, 0.008), (0, 0.008)], G, (s * 0.082, 0, -0.092), (pi / 2, 0, 0), segs=18)
        tube([(s * 0.101, 0, -0.092), (s * 0.108, 0, -0.50), (s * 0.115, 0, -1.02)], 0.0028, BLK, 5)
        tube([(s * 0.063, 0, -0.092), (s * 0.020, 0, -0.34), (s * 0.012, 0, -0.50)], 0.0028, BLK, 5)
    turn([(0, -0.700), (0.010, -0.695), (0.016, -0.672), (0.050, -0.645), (0.062, -0.600), (0.050, -0.555), (0.022, -0.530), (0.018, -0.500), (0, -0.495)], "MAT_FnPorcelain", segs=24, smooth=2)
    ring(0.062, 0.004, (0, 0, -0.600), G, a=28, b=6)
    bar((-0.135, 0, -1.02), (0.135, 0, -1.02), 0.012, 0.012, G)
    cyl(0.009, 0.10, (0, 0, -1.055), G, segs=10)
    cyl(0.026, 0.05, (0, 0, -1.105), G, segs=16, bevel=0.005)

    def pleat(a, t, r, z):
        return r * (1 + 0.012 * cos(24 * a)), z
    prof = [(0.062, -1.050), (0.105, -1.062), (0.155, -1.105), (0.205, -1.190), (0.255, -1.262), (0.262, -1.285)]
    shell(prof, 0.003, SHADE, segs=96, angle=80, smooth=0, fn=pleat)
    for k in (0, 5):
        ring(prof[k][0] + 0.001, 0.005, (0, 0, prof[k][1]), "MAT_RvSilkGold", a=36, b=6)
    for i in range(3):
        a = tau * i / 3
        tube([(0.022 * cos(a), 0.022 * sin(a), -1.09), (0.060 * cos(a), 0.060 * sin(a), -1.052)], 0.003, G, 5)
    pts = []
    for i in range(56):
        a = tau * i / 56
        if i in (20, 21, 23):
            continue
        for k in range(5 if i % 2 else 4):
            pts.append(((0.262 * cos(a), 0.262 * sin(a), -1.297 - 0.0125 * k), 0.0062))
    gems(pts, "MAT_FnGlassAmber", 1.0)
    bulb((0, 0, -1.125), (0, 0, -1), 0.032)


def fluorescent_twin():
    """Reflector industrial de dos tubs penjat amb cadenes; un tub encès i l'altre cremat."""
    w = 0.62
    for s in (-1, 1):
        turn([(0, 0), (0.020, 0), (0.018, -0.008), (0, -0.010)], STL, (s * 0.45, 0, 0), segs=12)
        chain((s * 0.45, 0, -0.006), (s * 0.45, 0, -0.49), STL, 0.036, 0.0030)
        pipe([(s * 0.45, -0.045, -0.515), (s * 0.45, -0.030, -0.493), (s * 0.45, 0.030, -0.493), (s * 0.45, 0.045, -0.515)], 0.0032, STL, 0.01, 6, 2)
    box((2 * w, 0.105, 0.050), (0, 0, -0.533), "MAT_FnEnamelGrey", 0.006)
    sec = [(-0.165, -0.632), (-0.160, -0.632), (-0.100, -0.562), (0, -0.5535), (0.100, -0.562), (0.160, -0.632), (0.165, -0.632), (0.104, -0.556), (0, -0.5475), (-0.104, -0.556)]
    add(loft([[(x, y, z) for y, z in sec] for x in (-w - 0.01, w + 0.01)], "Reflector", "MAT_RvPaintWhite"))
    for s in (-1, 1):
        plate([(-0.150, -0.628), (-0.097, -0.566), (0.097, -0.566), (0.150, -0.628), (0.120, -0.634), (-0.120, -0.634)], -0.002, 0.002, "MAT_RvPaintWhite", 0.0005, (s * (w + 0.004), 0, 0), (0, 0, pi / 2))
        for y in (-0.055, 0.055):
            box((0.022, 0.030, 0.062), (s * (w - 0.022), y, -0.590), "MAT_RvPlasticWhite", 0.005)
            cyl(0.0135, 0.022, (s * (w - 0.042), y, -0.600), "MAT_RvAluminium", (0, pi / 2, 0), 14)
    for y, m in ((-0.055, "MAT_RvNeonWhite"), (0.055, "MAT_FnEnamelGrey")):
        cyl(0.0128, 2 * w - 0.10, (0, y, -0.600), m, (0, pi / 2, 0), 14)
    for s in (-1, 1):
        cyl(0.0131, 0.05, (s * (w - 0.079), 0.055, -0.600), "MAT_FnInk", (0, pi / 2, 0), 14)
    cyl(0.011, 0.032, (0.18, 0, -0.572), "MAT_RvAluminium", segs=12)
    arm([(0.20, 0.01, 0), (0.205, 0.015, -0.18), (0.26, 0.02, -0.40), (0.24, 0.0, -0.512)], 0.0045, "MAT_FnEnamelGrey", 5, 7)
    tube([(-0.30, -0.10, -0.56), (-0.30, -0.115, -0.68), (-0.298, -0.114, -0.86)], 0.0012, "MAT_RvRope", 4)
    turn([(0, -0.90), (0.007, -0.895), (0.009, -0.875), (0.003, -0.855), (0, -0.855)], BAK, (-0.298, -0.114, 0), segs=10)


def bare_bulb():
    """Bombeta nua amb cable trenat, un nus i l'interruptor de pera."""
    turn([(0, 0), (0.038, 0), (0.038, -0.008), (0.024, -0.020), (0.010, -0.026), (0, -0.026)], "MAT_FnPorcelain", segs=20)
    for ph in (0, pi):
        tube([(0.0024 * cos(ph + i * 0.75) + 0.006 * sin(i * 0.09), 0.0024 * sin(ph + i * 0.75), -0.022 - 0.0105 * i) for i in range(58)], 0.0021, "MAT_FnBookTan" if ph else "MAT_FnBookRed", 5)
    knot = [(0.017 * sin(t) + 0.018 * sin(2 * t), 0.017 * cos(t) - 0.018 * cos(2 * t), -0.36 - 0.010 * sin(3 * t)) for t in (tau * i / 26 for i in range(27))]
    tube(knot, 0.0036, "MAT_FnBookTan", 6)
    turn([(0, 0.010), (0.007, 0.010), (0.012, -0.004), (0.020, -0.014), (0.021, -0.030), (0.0225, -0.032), (0.0225, -0.040), (0.021, -0.042), (0.021, -0.062), (0, -0.062)], BAK, (0.006, 0, -0.635), segs=18)
    turn([(0, 0), (0.017, 0), (0.018, 0.004), (0.017, 0.008), (0.018, 0.012), (0.017, 0.016), (0, 0.016)], G, (0.006, 0, -0.712), segs=14)
    turn([(0, -0.816), (0.014, -0.813), (0.027, -0.800), (0.0335, -0.780), (0.0335, -0.765), (0.027, -0.744), (0.018, -0.724), (0.0155, -0.708), (0, -0.708)], BULB, (0.006, 0, 0), segs=20, angle=80)
    arm([(0.014, 0, -0.648), (0.045, 0.004, -0.665), (0.058, 0.004, -0.74), (0.060, 0.006, -0.95)], 0.0014, "MAT_RvRope", 5, 4)
    turn([(0, -1.005), (0.008, -1.002), (0.012, -0.985), (0.009, -0.965), (0.003, -0.945), (0, -0.945)], "MAT_FnWalnut", (0.060, 0.006, 0), segs=12)


def bulb_garland():
    """Garlanda de revetlla de tres metres i mig, amb bombetes pintades, banderoles i dues de foses."""
    span, sag, n = 1.75, 0.42, 14
    f = lambda x: -0.03 - sag * (1 - (x / span) ** 2)
    tube([(-span + 2 * span * i / 40, 0, f(-span + 2 * span * i / 40)) for i in range(41)], 0.0045, BLK, 6)
    for s in (-1, 1):
        pipe([(s * span, 0, 0), (s * span, 0, -0.020), (s * (span + 0.014), 0, -0.036), (s * (span - 0.004), 0, -0.046)], 0.0035, STL, 0.012, 6, 2)
        turn([(0, 0), (0.016, 0), (0.014, -0.006), (0, -0.007)], STL, (s * span, 0, 0), segs=10)
    arm([(span, 0, -0.03), (span + 0.03, 0.01, -0.10), (span + 0.015, 0.0, -0.34)], 0.0045, BLK, 5, 6)
    turn([(0, -0.036), (0.012, -0.036), (0.014, -0.004), (0.006, 0.006), (0, 0.006)], BAK, (span + 0.015, 0, -0.345), segs=12)
    mats = [BULB, "MAT_RvNeonRed", "MAT_RvNeonYellow", "MAT_RvNeonGreen", "MAT_RvNeonBlue"]
    for i in range(n):
        x = -span + 2 * span * (i + 0.5) / n
        lit = i not in (4, 10)
        bulb((x, 0, f(x) + 0.004), (0.10 * sin(i * 2.4), 0.12 * cos(i * 1.7), -1), 0.024, mats[i * 3 % 5] if lit else "MAT_RvGlassSmoke")
    cloth = ("MAT_RvCanvasRed", "MAT_FnMustard", "MAT_RvCanvasBlue")
    from furn_lib import sheet
    for i in range(n - 1):
        x = -span + 2 * span * (i + 1) / n
        if i in (3, 8):
            continue
        w = 0.055
        sheet(lambda u, v, x=x, i=i: (x + (u - 0.5) * 2 * w * (1 - v * 0.96), 0.012 * sin(v * 3 + i) * v + 0.006 * sin(u * 5 + i) * v, f(x + (u - 0.5) * 2 * w * (1 - v)) - 0.003 - 0.150 * v), 4, 5, 0.0015, cloth[i % 3])


def paper_lantern():
    """Fanalet de paper amb costelles de bambú, un estrip i borla."""
    tube([(0, 0, 0), (0.003, 0, -0.18), (0, 0, -0.33)], 0.0026, BLK, 6)
    turn([(0, 0), (0.030, 0), (0.026, -0.012), (0, -0.016)], BAK, segs=16)
    n, R, H = 16, 0.21, 0.40
    rows = []
    for i in range(n + 1):
        t = i / n
        r = 0.070 + (R - 0.070) * sin(pi * t) ** 0.62
        rows.append((r, -0.36 - H * t))
        if i < n:
            t2 = (i + 0.5) / n
            rows.append((0.070 + (R - 0.070) * sin(pi * t2) ** 0.62 - 0.0055, -0.36 - H * t2))

    def torn(a, s, r, z):
        k = 2.718 ** -(((a - 5.2) / 0.40) ** 2 + ((z + 0.52) / 0.075) ** 2)
        return r - 0.040 * k + 0.0025 * sin(5 * a + z * 30), z + 0.004 * sin(3 * a)
    shell(rows, 0.0016, SHADE, segs=40, angle=25, fn=torn)
    for z in (-0.358, -0.762):
        hoop(0.060, 0.076, z - 0.007, z + 0.007, LAC, 28)
    pipe([(-0.066, 0, -0.355), (-0.040, 0, -0.325), (0.040, 0, -0.325), (0.066, 0, -0.355)], 0.0028, STL, 0.02, 6, 2)
    bulb((0, 0, -0.325), (0, 0, -1), 0.030)
    tube([(0, 0, -0.80), (0, 0, -0.84)], 0.002, "MAT_FnFeltRed", 5)
    for s in (-1, 1):
        tube([(s * 0.066, 0, -0.765), (0, 0, -0.80)], 0.0016, "MAT_FnFeltRed", 5)
    turn([(0, -0.862), (0.010, -0.860), (0.013, -0.850), (0.008, -0.838), (0, -0.836)], G, segs=12)
    for i in range(14):
        a, q = tau * i / 14, 0.006 if i % 2 else 0.009
        tube([(q * 0.6 * cos(a), q * 0.6 * sin(a), -0.856), (q * 1.2 * cos(a), q * 1.2 * sin(a), -0.90), (q * 1.5 * cos(a), q * 1.5 * sin(a), -0.985 - 0.006 * (i % 3))], 0.0016, "MAT_FnFeltRed", 4)


def pendant_sputnik():
    """Estrella atòmica dels seixanta: barres de llautó amb bombetes a la punta."""
    canopy(0.06, G, 0.045)
    cyl(0.008, 0.52, (0, 0, -0.30), G, segs=10)
    c = Vector((0, 0, -0.64))
    ball(0.072, c, G, segs=24)
    ring(0.0725, 0.0035, c, LAC, a=32, b=6)
    n = 18
    for i in range(n):
        z = 0.88 - 1.80 * (i + 0.5) / n
        a = i * 2.39996
        q = (1 - z * z) ** 0.5
        d = Vector((q * cos(a), q * sin(a), z))
        ln = 0.30 if i % 3 else 0.38
        tube([c + d * 0.06, c + d * ln], 0.0042, G, 7)
        if i % 3:
            with aim(c + d * ln, d):
                turn([(0, -0.004), (0.010, -0.004), (0.013, 0.004), (0.013, 0.030), (0, 0.030)], LAC, segs=12)
                turn([(0, 0.0285), (0.0115, 0.0285), (0.020, 0.044), (0.0215, 0.056), (0.016, 0.070), (0.006, 0.0775), (0, 0.078)], BULB, segs=12, angle=80)
        else:
            ball(0.013, c + d * ln, G, segs=10)


_T = "sostre"
ASSETS = {
    "RV_ChandelierDecoLarge": (chandelier_large, "Aranya déco gran de quatre tambors esglaonats", _T, ["mansió", "vestíbul", "saló", "teatre", "déco", "encès"]),
    "RV_ChandelierDecoMedium": (chandelier_medium, "Aranya déco mitjana amb sis tubs de vidre", _T, ["mansió", "hotel", "menjador", "déco", "encès"]),
    "RV_ChandelierCrystal": (chandelier_crystal, "Aranya de cristall de vuit braços amb garlandes", _T, ["mansió", "saló", "església", "teatre", "encès"]),
    "RV_ChandelierIronCandles": (chandelier_iron, "Corona de ferro forjat amb espelmes", _T, ["taverna", "església", "masia", "catacumbes", "encès"]),
    "RV_CeilingDecoStepped": (ceiling_deco, "Plafó déco esglaonat amb raigs de llautó", _T, ["mansió", "hotel", "passadís", "déco", "encès"]),
    "RV_CeilingOpalBowl": (ceiling_opal, "Plafó de vidre opal amb tres cargols", _T, ["casa", "escola", "hospital", "passadís", "encès"]),
    "RV_PendantGlobeCluster": (pendant_globes, "Raïm de cinc globus d'opal", _T, ["casa", "bar", "hotel", "anys 60", "encès"]),
    "RV_PendantTulips": (pendant_tulips, "Llum de tres tulipes de vidre", _T, ["casa", "dormitori", "menjador", "encès"]),
    "RV_PendantBilliard": (pendant_billiard, "Llum de billar de tres campanes de llautó", _T, ["bar", "casino", "sala de jocs", "encès"]),
    "RV_PendantWicker": (pendant_wicker, "Campana de vímet amb la vora desfeta", _T, ["casa", "platja", "xiringuito", "encès"]),
    "RV_PendantCounterweight": (pendant_counterweight, "Llum de menjador amb politges i contrapès", _T, ["casa", "menjador", "encès"]),
    "RV_FluorescentTwin": (fluorescent_twin, "Fluorescent doble industrial amb un tub cremat", _T, ["fàbrica", "taller", "garatge", "botiga", "encès"]),
    "RV_BareBulb": (bare_bulb, "Bombeta nua amb cable trenat i cordó", _T, ["casa", "soterrani", "celler", "refugi", "encès"]),
    "RV_BulbGarland": (bulb_garland, "Garlanda de revetlla amb bombetes i banderoles", _T, ["carrer", "fira", "mercat", "terrat", "encès"]),
    "RV_PaperLantern": (paper_lantern, "Fanalet de paper amb borla i un estrip", _T, ["fira", "bar", "dormitori", "encès"]),
    "RV_PendantSputnik": (pendant_sputnik, "Llum d'estrella atòmica dels seixanta", _T, ["bar", "cinema", "hotel", "anys 60", "encès"]),
}
