"""Llums d'interior: aplics (enganxats a y = 0, z = 0 al centre de la placa), de peu, de sobretaula i espelmes."""
import random
from math import cos, pi, sin, tau

from furn_lib import ball, bar, bottle, box, cushion, cyl, group, pipe, ring, sheet, turn
from res_llums_interior import _tulip
from res_llums_lib import *  # noqa: F401,F403

FAMILY = "llums"
MARB, WAL = "MAT_FnMarbleBlack", "MAT_FnWalnut"


def _cable(x, y, ln=0.5, seed=0):
    """Cable d'endoll que s'escola pel darrere."""
    rng = random.Random(seed)
    w = rng.uniform(-0.12, 0.12)
    arm([(x, y, 0.008), (x + w * 0.4, y + ln * 0.3, 0.0035), (x + w, y + ln * 0.62, 0.0035), (x + w * 0.5, y + ln, 0.0035)], 0.0030, BLK, 4, 5)
    box((0.030, 0.026, 0.020), (x + w * 0.5, y + ln + 0.010, 0.0105), BAK, 0.005)


# --- Aplics ---------------------------------------------------------------------

def sconce_fan():
    """Petxina de vidre plegada amb varetes de llautó sobre un peu esglaonat."""
    plate([(-0.075, -0.17), (0.075, -0.17), (0.075, 0.03), (0.045, 0.07), (-0.045, 0.07), (-0.075, 0.03)], -0.022, 0.0, LAC, 0.004)
    plate([(-0.050, -0.215), (0.050, -0.215), (0.050, 0.02), (-0.050, 0.02)], -0.036, -0.002, G, 0.004)
    plate([(-0.026, -0.245), (0.026, -0.245), (0.026, 0.012), (-0.026, 0.012)], -0.050, -0.004, LAC, 0.004)
    n, A = 9, 1.22

    def fan(u, v):
        a = -A + 2 * A * u
        rib = abs(sin(pi * n * u))
        r = 0.045 + (0.275 + 0.022 * rib - 0.035 * (2 * u - 1) ** 2) * v
        return (r * sin(a), -0.052 - 0.055 * v ** 1.6 - 0.014 * rib * v + 0.030 * (2 * u - 1) ** 2 * v, -0.075 + r * cos(a))
    sheet(fan, n * 6, 8, 0.005, ALA, 50)
    for i in range(n + 1):
        pts = [fan(i / n, v / 5) for v in range(6)]
        tube([(p[0], p[1] - 0.0030, p[2]) for p in pts], 0.0032, G, 6, 0.0045)
        ball(0.0075, (pts[-1][0], pts[-1][1] - 0.003, pts[-1][2]), G, segs=8)
    turn([(0, 0), (0.060, 0), (0.060, 0.014), (0.048, 0.020), (0.048, 0.030), (0.028, 0.038), (0.012, 0.050), (0, 0.052)], G, (0, -0.036, -0.075), (pi / 2, 0, 0), segs=28)
    for i in range(3):
        box((0.030 - 0.007 * i, 0.010, 0.006), (0, -0.052, -0.170 - 0.018 * i), G, 0.002)


def sconce_double():
    """Aplic de dos braços en S amb pantalletes plisades."""
    turn([(0, 0), (0.050, 0), (0.050, 0.006), (0.040, 0.012), (0.024, 0.020), (0, 0.024)], G, (0, 0, 0), (pi / 2, 0, 0), segs=28)
    plate([(0, -0.17), (0.020, -0.12), (0.034, -0.05), (0.028, 0.0), (0.036, 0.06), (0.016, 0.11), (0, 0.15), (-0.016, 0.11), (-0.036, 0.06), (-0.028, 0.0), (-0.034, -0.05), (-0.020, -0.12)], -0.009, 0.0, G, 0.003)
    ball(0.014, (0, -0.030, 0), G, segs=12)
    turn([(0, -0.215), (0.006, -0.208), (0.012, -0.190), (0.006, -0.172), (0, -0.165)], G, (0, -0.008, 0), segs=12)
    for s in (-1, 1):
        arm([(0, -0.024, -0.010), (s * 0.050, -0.060, -0.060), (s * 0.115, -0.095, -0.050), (s * 0.142, -0.110, 0.010), (s * 0.140, -0.110, 0.045)], 0.0065, G, 5, 8)
        tube([(x, -0.075 - 0.15 * abs(x - s * 0.07), z) for x, _, z in scroll((s * 0.072, 0, -0.018), 0.030, 1.1, -1.4 if s > 0 else pi + 1.4, s, 12)], 0.0035, G, 5)
        x, y = s * 0.140, -0.110
        shell([(0.008, 0.042), (0.024, 0.044), (0.036, 0.056)], 0.0025, G, (x, y, 0), segs=18)
        candle_bulb(x, y, 0.044, 0.060)
        # La de la dreta penja una mica tombada
        with group((x, y, 0.122), (0, 0.10 if s > 0 else 0, 0)):
            prof = [(0.071, -0.030), (0.034, 0.062)]
            shell(prof, 0.0016, SHADE, segs=80, angle=80, fn=lambda a, t, r, z: (r * (1 + 0.028 * cos(40 * a)), z))
            for r, z in ((0.071, -0.030), (0.034, 0.062)):
                ring(r, 0.0026, (0, 0, z), "MAT_RvSilkGold", a=28, b=5)
            for i in range(3):
                a = tau * i / 3
                tube([(0.034 * cos(a), 0.034 * sin(a), 0.060), (0.006 * cos(a), 0.006 * sin(a), 0.034)], 0.0013, G, 4)


def sconce_glass():
    """Quart d'esfera de vidre glaçat premsat dins d'un cèrcol de bronze."""
    plate([(-0.150, 0.045), (0.150, 0.045), (0.150, 0.068), (0.060, 0.068), (0.040, 0.095), (-0.040, 0.095), (-0.060, 0.068), (-0.150, 0.068)], -0.014, 0, BRZ, 0.003)

    def ribs(a, t, r, z):
        return r * (1 + 0.016 * abs(cos(9 * a)) * min(1, 3 * (1 - t))), z
    prof = [(0.138, 0.050), (0.136, 0.010), (0.122, -0.040), (0.096, -0.082), (0.060, -0.112), (0.026, -0.126)]
    shell(prof, 0.005, GLOBE, segs=54, angle=30, fn=ribs, a0=pi + 0.03, a1=tau - 0.03)
    revolve([(0.136, 0.046), (0.148, 0.046), (0.148, 0.060), (0.136, 0.060)], BRZ, segs=28, closed=True, a0=pi, a1=tau)
    revolve([(0.0, -0.155), (0.007, -0.150), (0.013, -0.136), (0.034, -0.128), (0.036, -0.118), (0.0, -0.112)], BRZ, segs=16, a0=pi, a1=tau)
    for a in (1.25 * pi, 1.5 * pi, 1.75 * pi):
        tube([((r + 0.004) * cos(a), (r + 0.004) * sin(a), z) for r, z in prof], 0.0036, BRZ, 6)
    box((0.10, 0.012, 0.13), (0, -0.007, -0.03), BRZ, 0.003)
    bulb((0, -0.045, -0.035), (0, 0, 1), 0.024)


def sconce_corridor():
    """Aplic de passadís d'hotel: tub de vidre dret entre dues copes estriades."""
    plate([(-0.045, -0.21), (0.045, -0.21), (0.045, 0.21), (-0.045, 0.21)], -0.012, 0, LAC, 0.004)
    plate([(-0.022, -0.235), (0.022, -0.235), (0.022, 0.235), (-0.022, 0.235)], -0.018, -0.002, G, 0.003)
    y = -0.075
    cyl(0.038, 0.250, (0, y, 0), GLOBE, segs=24)
    for s in (-1, 1):
        with group((0, y, s * 0.115), (0 if s > 0 else pi, 0, 0)):
            turn([(0, -0.006), (0.044, -0.006), (0.050, 0.000), (0.050, 0.012), (0.044, 0.016), (0.044, 0.030), (0.036, 0.034), (0.036, 0.046), (0.026, 0.050), (0.012, 0.062), (0, 0.066)], G, segs=28)
            ring(0.0505, 0.0025, (0, 0, 0.006), LAC, a=28, b=5)
        box((0.020, 0.075, 0.012), (0, -0.040, s * 0.135), G, 0.003)
    for i in range(3):
        # Tres varetes davant del vidre
        a = -pi / 2 + (i - 1) * 0.55
        tube([(0.046 * cos(a), y + 0.046 * sin(a), z) for z in (-0.115, 0.115)], 0.0028, G, 6)
    for z in (-0.035, 0.035):
        revolve([(0.0395, z - 0.004), (0.0475, z - 0.004), (0.0475, z + 0.004), (0.0395, z + 0.004)], G, (0, y, 0), segs=16, closed=True, a0=-pi / 2 - 0.75, a1=-pi / 2 + 0.75)


# --- De peu ---------------------------------------------------------------------

def floor_deco():
    """Torxera de dues torres estriades amb copa de llum cap al sostre."""
    for r, z0, z1, m in ((0.165, 0, 0.026, LAC), (0.140, 0.023, 0.048, G), (0.118, 0.045, 0.080, LAC)):
        turn([(0, z0), (r, z0), (r, z1 - 0.005), (r - 0.005, z1), (0, z1)], m, segs=36)
    add(L.fluted_shaft(0.078, 1.42, 0.034, 0.026, 10, 0.20, LAC, steps=2, segs_per_flute=4))
    for i in range(3):
        a = tau * i / 3 + pi / 2
        with group((0, 0, 0), (0, 0, a)):
            plate([(0.030, 0.075), (0.098, 0.075), (0.098, 0.10), (0.078, 0.16), (0.078, 0.24), (0.058, 0.32), (0.058, 0.42), (0.030, 0.52)], -0.005, 0.005, G)
            plate([(0.022, 1.20), (0.036, 1.20), (0.062, 1.30), (0.070, 1.40), (0.115, 1.455), (0.022, 1.455)], -0.004, 0.004, G)
    for z in (0.62, 0.65, 0.68, 1.16):
        ring(0.034, 0.0042, (0, 0, z), G, a=24, b=6)
    prof = [(0.030, 1.420), (0.060, 1.432), (0.115, 1.458), (0.120, 1.478), (0.165, 1.500), (0.170, 1.520), (0.215, 1.548), (0.222, 1.575)]
    shell(prof, 0.005, G, segs=40, angle=25)
    turn([(0, 1.470), (0.108, 1.470), (0.165, 1.515), (0.214, 1.560), (0.200, 1.575), (0.10, 1.590), (0, 1.595)], ALA, segs=36, angle=60)
    ring(0.2215, 0.005, (0, 0, 1.576), G, a=40, b=6)
    _cable(0.03, 0.155, 0.45, 3)


def floor_arc():
    """Llum d'arc: bloc de marbre, arc de cromat i cúpula."""
    slab_x = -0.62
    box((0.26, 0.20, 0.36), (slab_x, 0, 0.180), "MAT_FnMarble", 0.012, segs=3)
    turn([(0, 0), (0.034, 0), (0.034, 0.006), (0.022, 0.014), (0.020, 0.050), (0, 0.050)], CHR, (slab_x, 0, 0.356), segs=20)
    p = curve([(slab_x, 0, 0.38), (slab_x - 0.02, 0, 0.90), (slab_x + 0.08, 0, 1.45), (slab_x + 0.38, 0, 1.88), (slab_x + 0.80, 0, 2.02), (slab_x + 1.16, 0, 1.90), (slab_x + 1.30, 0, 1.76)], 6)
    k = len(p) * 5 // 9
    tube(p[:k + 1], 0.0145, CHR, 12)
    tube(p[k - 1:], 0.0105, CHR, 10)
    turn([(0, -0.02), (0.0185, -0.02), (0.0185, 0.02), (0, 0.02)], CHR, p[k], Vector(p[k + 1] - p[k - 1]).to_track_quat("Z", "Y").to_euler(), segs=14)
    with aim(p[-1], (0.42, 0, -0.9)):
        turn([(0, -0.014), (0.014, -0.014), (0.020, -0.004), (0.036, 0.010), (0.036, 0.016), (0, 0.016)], CHR, segs=20)
        shell([(0.020, 0.012), (0.085, 0.026), (0.140, 0.066), (0.168, 0.125), (0.172, 0.172)], 0.0035, CHR, segs=36, smooth=2, angle=60)
        shell([(0.030, 0.0185), (0.082, 0.0315), (0.1345, 0.070), (0.1615, 0.127), (0.1655, 0.169)], 0.002, "MAT_RvPaintWhite", segs=32, angle=60)
        for i in range(10):
            a = tau * i / 10
            cyl(0.006, 0.004, (0.060 * cos(a), 0.060 * sin(a), 0.0165), BLK, (0, 0.25, a), 8)
        bulb((0, 0, 0.018), (0, 0, 1), 0.036, base="MAT_FnPorcelain")
    _cable(slab_x, 0.095, 0.40, 1)


def floor_fringe():
    """Peu de noguera tornejada amb pantalla de campana i serrell llarg."""
    for i in range(3):
        with group((0, 0, 0), (0, 0, tau * i / 3 - pi / 2)):
            arm([(0.030, 0, 0.21), (0.085, 0, 0.205), (0.135, 0, 0.12), (0.175, 0, 0.040), (0.215, 0, 0.018)], 0.019, WAL, 4, 10, 0.013)
            cushion((0.055, 0.032, 0.026), (0.222, 0, 0.0130), WAL, puff=0.2, r=0.012, wrinkle=0, n=5)
    turn([(0, 0.13), (0.012, 0.135), (0.020, 0.155), (0.036, 0.175), (0.040, 0.215), (0.030, 0.245), (0.020, 0.27), (0.030, 0.30), (0.036, 0.34), (0.026, 0.40), (0.017, 0.47), (0.0145, 0.62), (0.024, 0.655), (0.026, 0.68), (0.015, 0.71), (0.019, 0.85), (0.021, 0.98), (0.014, 1.12), (0.026, 1.15), (0.028, 1.18), (0.016, 1.21), (0.020, 1.24), (0, 1.245)],
         WAL, segs=18, smooth=2)
    cyl(0.008, 0.36, (0, 0, 1.41), G, segs=10)
    turn([(0, 1.24), (0.030, 1.243), (0.024, 1.256), (0, 1.262)], G, segs=16)
    prof = [(0.095, 1.600), (0.110, 1.570), (0.135, 1.510), (0.185, 1.430), (0.250, 1.370), (0.275, 1.345)]
    shell([(r, z) for r, z in prof], 0.0025, SHADE, segs=64, angle=80, smooth=2,
          fn=lambda a, t, r, z: (r * (1 - 0.055 * abs(cos(4 * a)) ** 6), z - 0.022 * abs(cos(4 * a)) ** 0.5 * t ** 3 + 0.012 * t ** 3))
    ring(0.095, 0.0050, (0, 0, 1.600), "MAT_RvSilkGold", a=32, b=6)
    for i in range(8):
        a = tau * (i + 0.5) / 8 - tau / 16
        tube([(r * 0.945 * cos(a), r * 0.945 * sin(a), z - (0.010 if k == 5 else 0)) for k, (r, z) in enumerate(prof)], 0.0032, "MAT_RvSilkGold", 5)
    n = 100
    for i in range(n):
        a = tau * i / n
        q = abs(cos(4 * a))
        r = 0.275 * (1 - 0.055 * q ** 6)
        z = 1.357 - 0.022 * q ** 0.5
        d = 0.004 * sin(i * 1.9)
        ln = 0.115 - (0.05 if i in (31, 32, 60) else 0) + 0.006 * sin(i * 2.7)
        tube([(r * cos(a), r * sin(a), z), ((r + d) * cos(a), (r + d) * sin(a), z - ln)], 0.0036, "MAT_RvSilkGold", 4, 0.0024)
    pts = [(0.2755 * (1 - 0.055 * abs(cos(4 * a)) ** 6) * 1.004, a, 1.350 - 0.022 * abs(cos(4 * a)) ** 0.5) for a in (tau * i / 64 for i in range(65))]
    tube([(r * cos(a), r * sin(a), z) for r, a, z in pts], 0.0065, "MAT_RvSilkGold", 5)
    for i in range(3):
        a = tau * i / 3
        tube([(0.008 * cos(a), 0.008 * sin(a), 1.575), (0.095 * cos(a), 0.095 * sin(a), 1.600)], 0.0025, G, 5)
    turn([(0, 1.575), (0.012, 1.580), (0.006, 1.600), (0.013, 1.620), (0, 1.640)], G, segs=12)
    bulb((0, 0, 1.40), (0, 0, 1), 0.030)
    chain((0.045, -0.03, 1.42), (0.050, -0.035, 1.17), G, 0.012, 0.0013)
    ball(0.008, (0.050, -0.035, 1.162), G, segs=8)
    tube([(0, 0, 1.42), (0.045, -0.03, 1.42)], 0.003, G, 5)
    tube([(0, 0.012, 0.16), (0.004, 0.030, 0.10), (0.0, 0.050, 0.012), (0.0, 0.07, 0.006)], 0.0030, BLK, 5)
    _cable(0.0, 0.068, 0.50, 5)


def floor_reading():
    """Llum de lectura amb braç basculant, contrapès, pantalla cònica i tauleta per al llibre."""
    turn([(0, 0), (0.150, 0), (0.152, 0.008), (0.140, 0.020), (0.050, 0.030), (0.022, 0.045), (0, 0.045)], BRZ, segs=36)
    cyl(0.0105, 1.22, (0, 0, 0.645), G, segs=12)
    turn([(0, 1.235), (0.017, 1.240), (0.019, 1.265), (0.012, 1.280), (0, 1.285)], G, segs=14)
    turn([(0, -0.016), (0.150, -0.016), (0.150, 0.002), (0.143, 0.002), (0.140, -0.008), (0, -0.008)], WAL, (0, 0, 0.62), segs=36)
    turn([(0.010, 0), (0.026, 0), (0.020, -0.030), (0.010, -0.034)], G, (0, 0, 0.604), segs=16)
    with group((0.055, -0.045, 0.6125), (0, 0, 0.5)):
        box((0.110, 0.150, 0.020), (0, 0, 0.0115), "MAT_FnPaper", 0.0)
        for z in (0.0008, 0.0222):
            box((0.118, 0.158, 0.0025), (0, 0, z), "MAT_FnBookRed", 0.0)
        box((0.003, 0.158, 0.021), (-0.0575, 0, 0.0115), "MAT_FnBookRed", 0.0)
    with group((0, -0.022, 1.18)):
        cyl(0.013, 0.050, (0, 0.010, 0), G, (pi / 2, 0, 0), 14, 0.002)
        turn([(0, 0), (0.017, 0), (0.017, 0.006), (0.008, 0.010), (0, 0.010)], BAK, (0, -0.014, 0), (pi / 2, 0, 0), segs=12)
        a, b = Vector((-0.17, 0, -0.085)), Vector((0.40, 0, 0.20))
        tube([a, b], 0.0065, G, 8)
        with aim(a, a - b):
            turn([(0, -0.03), (0.022, -0.03), (0.026, -0.024), (0.026, 0.030), (0.020, 0.036), (0, 0.036)], BRZ, segs=18)
        ball(0.014, b, G, segs=12)
        with aim(b, (0.12, -0.10, -1)):
            turn([(0, 0), (0.008, 0), (0.008, 0.02), (0.022, 0.028), (0.022, 0.075), (0, 0.075)], G, segs=16)
            shell([(0.023, 0.045), (0.032, 0.052), (0.078, 0.150), (0.082, 0.160)], 0.0022, GREEN, segs=32)
            ring(0.082, 0.0032, (0, 0, 0.160), G, a=32, b=6)
            bulb((0, 0, 0.060), (0, 0, 1), 0.024)
    arm([(0.02, -0.02, 1.17), (0.05, 0.02, 1.02), (0.018, 0.012, 0.80), (0.012, 0.012, 0.66)], 0.0028, BLK, 5, 5)
    _cable(0.0, 0.14, 0.42, 7)


# --- De sobretaula ---------------------------------------------------------------

def banker():
    """Llum de banquer: canal de vidre verd basculant sobre peu de llautó amb tinter."""
    sec = [(0.125 * cos(a) if abs(cos(a)) > 0.01 else 0, 0.085 * sin(a)) for a in (tau * i / 40 for i in range(40))]
    for k, z0, z1, m in ((1.0, 0, 0.014, G), (0.86, 0.012, 0.026, G), (0.66, 0.0245, 0.036, G)):
        add(loft([[(x * q, y * q, z) for x, y in sec] for q, z in ((k, z0), (k, z1 - 0.004), (k - 0.03, z1))], "Peu", m))
    turn([(0, 0.034), (0.026, 0.034), (0.018, 0.050), (0.010, 0.075), (0.014, 0.110), (0.011, 0.150), (0.017, 0.175), (0.010, 0.190), (0.010, 0.215), (0, 0.215)], G, segs=18, smooth=2)
    pipe([(-0.085, 0, 0.330), (-0.085, 0, 0.215), (0.085, 0, 0.215), (0.085, 0, 0.330)], 0.0055, G, 0.05, 8, 5)
    ball(0.013, (0, 0, 0.215), G, segs=12)
    with group((0, 0, 0.330), (-0.22, 0, 0)):
        # Canal de mitja canya amb els testers rodons
        rows = []
        for i in range(17):
            x = -0.135 + 0.27 * i / 16
            e = max(0.0, abs(x) - 0.085) / 0.05
            k = (1 - min(1, e) ** 2.4 * 0.62)
            rows.append((x, k))
        sheet(lambda u, v: (lambda x, k, a: (x, -0.066 * k * cos(a) - 0.004, 0.058 * k * sin(a) * 1.0 - 0.012))(rows[round(u * 16)][0], rows[round(u * 16)][1], -0.12 + (pi + 0.10) * v), 16, 14, 0.0035, GREEN, 60)
        cyl(0.009, 0.150, (0, 0, 0.004), GLOBE, (0, pi / 2, 0), 12)
        for s in (-1, 1):
            cyl(0.012, 0.030, (s * 0.080, 0, 0.004), G, (0, pi / 2, 0), 14)
            turn([(0, 0), (0.007, 0.002), (0.012, 0.010), (0.006, 0.018), (0.008, 0.024), (0, 0.028)], G, (s * 0.094, 0, 0.004), (0, s * pi / 2, 0), segs=12)
        bar((-0.080, 0, 0.0195), (0.080, 0, 0.0195), 0.006, 0.004, G)
        for x in (-0.05, 0.05):
            tube([(x, 0, 0.019), (x, -0.004, 0.0445)], 0.0025, G, 6)
    chain((0.050, -0.012, 0.318), (0.052, -0.016, 0.185), G, 0.010, 0.0012)
    turn([(0, -0.012), (0.005, -0.010), (0.004, 0.004), (0, 0.006)], G, (0.052, -0.016, 0.180), segs=8)


def stained_glass():
    """Llum de vidrets emplomats amb vora ondulada i peu de bronze d'arrels."""
    for i in range(8):
        a = tau * i / 8
        arm([(0.016 * cos(a), 0.016 * sin(a), 0.115), (0.024 * cos(a), 0.024 * sin(a), 0.055), (0.060 * cos(a + 0.12), 0.060 * sin(a + 0.12), 0.022), (0.092 * cos(a + 0.2), 0.092 * sin(a + 0.2), 0.010)], 0.013, BRZ, 3, 7, 0.009)
    turn([(0, 0), (0.100, 0), (0.104, 0.008), (0.090, 0.015), (0.030, 0.026), (0, 0.030)], BRZ, segs=32)
    turn([(0, 0.05), (0.022, 0.06), (0.019, 0.12), (0.014, 0.20), (0.012, 0.29), (0.020, 0.315), (0.012, 0.335), (0, 0.335)], BRZ, segs=16, smooth=2)
    cyl(0.005, 0.18, (0, 0, 0.415), G, segs=8)
    prof = [(0.036, 0.492), (0.080, 0.476), (0.125, 0.443), (0.160, 0.396), (0.180, 0.345), (0.185, 0.300)]
    n = 16

    def pt(i, k):
        r, z = prof[k]
        if k == 5:
            z += 0.012 * cos(2 * pi * (i % 2)) - 0.006
        a = tau * i / n
        return Vector((r * cos(a), r * sin(a), z))
    groups = {}
    for i in range(n):
        for k in range(5):
            m = {0: ALA, 1: GREEN if i % 2 else ALA, 2: ALA, 3: (EMBER, ALA, "MAT_FnGlassAmber", ALA)[i % 4], 4: GREEN if i % 2 else (EMBER if i % 4 == 0 else ALA)}[k]
            groups.setdefault(m, []).append((i, k))
    for m, cells in groups.items():
        bm = bmesh.new()
        for i, k in cells:
            q = [pt(i, k), pt(i + 1, k), pt(i + 1, k + 1), pt(i, k + 1)]
            nrm = (q[1] - q[0]).cross(q[3] - q[0]).normalized()
            if nrm.dot(Vector((q[0].x, q[0].y, 0.05))) < 0:
                nrm = -nrm
            o = [bm.verts.new(p + nrm * 0.0012) for p in q]
            u = [bm.verts.new(p - nrm * 0.0012) for p in q]
            bm.faces.new(o)
            bm.faces.new(u[::-1])
        obj = new_object(bm, "Vidrets", m)
        L._shade(obj, 20.0)
        add(obj)
    for i in range(n):
        tube([pt(i, k) for k in range(6)], 0.0022, BRZ, 5)
    for k in range(6):
        tube([pt(i, k) for i in range(n + 1)], 0.0021 if 0 < k < 5 else 0.0034, BRZ, 5)
    turn([(0, 0.488), (0.042, 0.488), (0.038, 0.498), (0.014, 0.506), (0.007, 0.516), (0.012, 0.526), (0, 0.540)], BRZ, segs=20)
    for s in (-1, 1):
        tube([(0, 0, 0.375), (s * 0.03, 0, 0.375)], 0.005, G, 6)
        bulb((s * 0.026, 0, 0.375), (s, 0, 0.25), 0.022)
    chain((0.02, -0.03, 0.375), (0.022, -0.032, 0.265), G, 0.010, 0.0012)
    ball(0.005, (0.022, -0.032, 0.262), G, segs=8)
    tube([(0, 0, 0.375), (0.02, -0.03, 0.375)], 0.0024, G, 5)


def mushroom():
    """Bolet de plàstic taronja dels setanta."""
    O = "MAT_RvPlasticOrange"
    turn([(0, 0), (0.098, 0), (0.104, 0.006), (0.100, 0.022), (0.070, 0.052), (0.047, 0.100), (0.043, 0.150), (0.050, 0.195), (0.060, 0.210), (0, 0.210)], O, segs=32, smooth=2, angle=50)
    turn([(0, 0.208), (0.054, 0.208), (0.054, 0.222), (0, 0.222)], CHR, segs=28)
    turn([(0, 0.218), (0.050, 0.218), (0.085, 0.225), (0.108, 0.245), (0.108, 0.268), (0, 0.300)], GLOBE, segs=28, angle=60)
    shell([(0.158, 0.232), (0.163, 0.240), (0.160, 0.270), (0.138, 0.312), (0.098, 0.344), (0.050, 0.360), (0, 0.364)], 0.004, O, segs=40, smooth=2, angle=60)
    turn([(0, 0.362), (0.012, 0.364), (0.012, 0.372), (0.008, 0.376), (0, 0.377)], CHR, segs=16)
    turn([(0, 0), (0.007, 0), (0.007, 0.006), (0.004, 0.012), (0, 0.012)], "MAT_RvPlasticWhite", (0, -0.077, 0.042), (0.85, 0, 0), segs=12)
    _cable(0.0, 0.098, 0.28, 2)


def articulated():
    """Flexo de braços dobles amb molles i cassoleta."""
    M = "MAT_FnEnamelGreen"
    turn([(0, 0), (0.092, 0), (0.094, 0.006), (0.088, 0.018), (0.040, 0.028), (0, 0.030)], IRON, segs=32)
    turn([(0, 0.026), (0.017, 0.026), (0.017, 0.060), (0.012, 0.066), (0, 0.066)], CHR, segs=16)
    a, b, c = Vector((0, 0, 0.075)), Vector((0.125, 0, 0.335)), Vector((-0.110, 0, 0.540))
    for p, q in ((a, b), (b, c)):
        for y in (-0.012, 0.012):
            bar(p + Vector((0, y, 0)), q + Vector((0, y, 0)), 0.0075, 0.0055, M, 0.001)
    e = (b - a).normalized()
    f = (c - b).normalized()
    for p in (a, b, c):
        cyl(0.0145, 0.036, p, CHR, (pi / 2, 0, 0), 16, 0.002)
        turn([(0, 0), (0.009, 0), (0.009, 0.006), (0, 0.009)], BAK, (p.x, -0.018, p.z), (pi / 2, 0, 0), segs=10)
    for y in (-0.022, 0.022):
        s0, s1 = a + e * 0.03 + Vector((-0.012, y, 0.004)), a + e * 0.155 + Vector((-0.012, y, 0.004))
        d = (s1 - s0)
        u = Vector((0, 1, 0))
        w = d.normalized().cross(u)
        tube([s0 + d * (i / 84) + (u * cos(tau * i / 7) + w * sin(tau * i / 7)) * 0.0052 for i in range(85)], 0.0011, STL, 4)
        for q in (s0, s1):
            tube([Vector((q.x, 0.010 * (1 if y > 0 else -1), q.z)), q], 0.0022, STL, 5)
    with aim(c + Vector((-0.004, 0, 0.0)), (-0.42, 0, -0.9)):
        turn([(0, -0.030), (0.016, -0.030), (0.024, -0.020), (0.026, 0.020), (0, 0.020)], M, segs=20)
        shell([(0.024, 0.010), (0.040, 0.018), (0.062, 0.045), (0.074, 0.085), (0.080, 0.092)], 0.002, M, segs=32, smooth=2)
        shell([(0.030, 0.0165), (0.0385, 0.0215), (0.0590, 0.047), (0.0705, 0.086)], 0.001, "MAT_RvPaintWhite", segs=28)
        bulb((0, 0, 0.012), (0, 0, 1), 0.026)
        for i in range(5):
            box((0.003, 0.016, 0.004), (0.0258 * cos(i - 2), 0.0258 * sin(i - 2), -0.004), BLK, 0.0, (0, 0, i - 2))
    arm([(-0.10, 0.012, 0.555), (0.02, 0.028, 0.49), (0.140, 0.026, 0.355), (0.080, 0.028, 0.20), (0.012, 0.024, 0.07), (0.0, 0.086, 0.014)], 0.0026, BLK, 5, 5)
    _cable(0.0, 0.088, 0.26, 4)


def lava():
    """Llum de lava amb la cera a mig pujar."""
    A = "MAT_RvAluminium"
    turn([(0, 0), (0.056, 0), (0.058, 0.004), (0.034, 0.085), (0.032, 0.095), (0.052, 0.150), (0, 0.150)], A, segs=32, angle=30)
    for i in range(8):
        a = tau * i / 8
        cyl(0.003, 0.004, (0.0455 * cos(a), 0.0455 * sin(a), 0.040), BLK, (0, pi / 2, a), 6)
    turn([(0, 0.146), (0.0505, 0.146), (0.053, 0.165), (0.049, 0.220), (0.036, 0.320), (0.028, 0.365), (0, 0.365)], "MAT_FnGlassAmber", segs=32, angle=60)
    turn([(0, 0.358), (0.030, 0.358), (0.021, 0.420), (0.018, 0.424), (0, 0.424)], A, segs=28, angle=30)
    m = "MAT_RvNeonRed"
    turn([(0, 0.150), (0.046, 0.150), (0.048, 0.166), (0.040, 0.182), (0.018, 0.196), (0.012, 0.212), (0.017, 0.232), (0.015, 0.248), (0, 0.258)], m, segs=18, smooth=2, angle=80)
    for x, y, z, r, k in ((0.010, -0.010, 0.283, 0.015, 1.35), (-0.014, 0.006, 0.312, 0.009, 1.1), (0.004, 0.004, 0.340, 0.017, 0.7), (-0.024, -0.012, 0.225, 0.007, 1.2)):
        ball(r, (x, y, z), m, (1, 1, k), 12)
    _cable(0.0, 0.052, 0.25, 6)


def night_lamp():
    """Llum de nit: lluna de vidre sobre un núvol de baquelita."""
    turn([(0, 0), (0.062, 0), (0.064, 0.005), (0.058, 0.014), (0.036, 0.020), (0, 0.022)], BAK, segs=28)
    cloud = [(-0.052, 0.018)]
    for x, z, r, b0, b1 in ((-0.036, 0.030, 0.017, 3.6, 1.5), (-0.012, 0.040, 0.021, 2.9, 0.75), (0.019, 0.034, 0.018, 2.0, 0.25), (0.041, 0.026, 0.012, 1.7, -0.7)):
        cloud += [(x + r * cos(b0 + (b1 - b0) * k / 7), z + r * sin(b0 + (b1 - b0) * k / 7)) for k in range(8)]
    plate(cloud + [(0.050, 0.018)], -0.034, -0.020, "MAT_RvIvory", 0.003)
    plate([(x * 0.72 - 0.004, 0.018 + (z - 0.018) * 0.66) for x, z in cloud + [(0.050, 0.018)]], -0.046, -0.033, G, 0.002)
    pts = []
    for i in range(21):
        a = 0.95 + (tau - 1.9) * i / 20
        pts.append((0.062 * cos(a), 0.062 * sin(a), a))
    rings = []
    for i, (x, z, a) in enumerate(pts):
        k = sin(pi * i / 20) ** 0.75
        w, d = 0.0015 + 0.021 * k, 0.0015 + 0.017 * k
        c = Vector((cos(a), 0, sin(a)))
        o = Vector((x, 0, z)) - c * w
        rings.append([o + c * w * cos(tau * j / 14) + Vector((0, d * sin(tau * j / 14), 0)) for j in range(14)])
    with group((0.008, 0.006, 0.105), (0, -0.35, 0)):
        obj = loft(rings, "Lluna", GLOBE)
        L._shade(obj, 80.0)
        add(obj)
    cyl(0.010, 0.030, (-0.002, 0.006, 0.030), G, segs=12)
    turn([(0, 0), (0.0065, 0), (0.0065, 0.004), (0.003, 0.009), (0, 0.009)], "MAT_RvIvory", (0.046, 0.02, 0.014), segs=10)
    _cable(0.0, 0.060, 0.22, 8)


# --- Espelmes ---------------------------------------------------------------------

def _drip_pan(x, y, z, r, m, cup=0.013):
    turn([(0, 0), (cup * 0.8, 0), (r * 0.7, 0.006), (r, 0.014), (r * 0.96, 0.017), (r * 0.66, 0.010), (cup * 1.15, 0.008), (cup * 1.15, 0.030), (cup * 0.95, 0.030), (0, 0.022)], m, (x, y, z), segs=20)


def candelabra5():
    """Canelobre de cinc braços de plata vella, amb espelmes desiguals."""
    M = CHR
    turn([(0, 0), (0.088, 0), (0.092, 0.006), (0.088, 0.013), (0.070, 0.018), (0.066, 0.030), (0.040, 0.044), (0.018, 0.062), (0.013, 0.085), (0.024, 0.105), (0.026, 0.118), (0.013, 0.135), (0.011, 0.185), (0.020, 0.205), (0.015, 0.225), (0.028, 0.243), (0.022, 0.262), (0.010, 0.275), (0.010, 0.335), (0, 0.335)], M, segs=24, smooth=2)
    hs = (0.20, 0.13, 0.17, 0.09, 0.155)
    _drip_pan(0, 0, 0.330, 0.034, M)
    candle(0, 0, 0.353, 0.0115, hs[0], True, 1)
    for i in range(4):
        a = tau * i / 4 + pi / 4
        with group((0, 0, 0), (0, 0, a)):
            arm([(0.012, 0, 0.245), (0.050, 0, 0.215), (0.095, 0, 0.215), (0.130, 0, 0.245), (0.135, 0, 0.292)], 0.0055, M, 5, 7)
            tube(scroll((0.062, 0, 0.243), 0.022, 1.2, 1.2, -1, 12), 0.0030, M, 5)
            shell([(0.004, 0.270), (0.010, 0.268), (0.016, 0.278)], 0.002, M, (0.135, 0, 0), segs=12)
        x, y = 0.135 * cos(a), 0.135 * sin(a)
        _drip_pan(x, y, 0.288, 0.032, M)
        candle(x, y, 0.311, 0.0110, hs[i + 1], i != 2, i + 5, lean=(0.05 if i == 1 else 0, 0.04 if i == 3 else 0))


def chamberstick():
    """Palmatòria esmaltada amb ansa, regalim i apagador."""
    M = "MAT_FnEnamelBlue"
    turn([(0, 0), (0.058, 0), (0.064, 0.004), (0.080, 0.018), (0.084, 0.020), (0.083, 0.023), (0.076, 0.020), (0.060, 0.0075), (0.020, 0.0065), (0, 0.0065)], M, segs=36)
    ring(0.0835, 0.0024, (0, 0, 0.0212), BLK, a=36, b=5)
    turn([(0, 0.005), (0.024, 0.005), (0.016, 0.014), (0.0145, 0.045), (0.022, 0.050), (0.021, 0.053), (0, 0.050)], M, segs=20)
    pipe([(0.078, 0, 0.019), (0.112, 0, 0.034), (0.122, 0, 0.012), (0.090, 0, 0.004), (0.060, 0, 0.0035)], 0.0048, M, 0.02, 8, 4)
    candle(0, 0, 0.046, 0.0125, 0.085, True, 11, drips=5)
    revolve([(0, 0.0062), (0.017, 0.0065), (0.015, 0.0092), (0, 0.0105)], WAX, (-0.034, -0.030, 0), segs=20, angle=80, fn=lambda a, t, r, z: (r * (1 + 0.16 * sin(2 * a) + 0.10 * sin(3 * a + 1)), z))
    with group((0.018, 0.045, 0.0105), (0, 0, 0.4)):
        turn([(0, 0.030), (0.004, 0.029), (0.011, 0.008), (0.0125, 0), (0.0105, 0), (0.003, 0.024), (0, 0.025)], G, segs=16)
        tube([(0, 0, 0.028), (0, 0, 0.034), (0.012, 0, 0.040), (0.055, 0, 0.036), (0.075, 0, 0.042)], 0.0018, G, 5)
    for i, r in enumerate((0.3, 1.1, 0.7)):
        box((0.040, 0.0022, 0.0022), (-0.035 + 0.006 * i, 0.028 + 0.008 * i, 0.0088), "MAT_FnPine", 0.0, (0, 0, r))
        ball(0.0021, (-0.035 + 0.006 * i + 0.0205 * cos(r), 0.028 + 0.008 * i + 0.0205 * sin(r), 0.0088), "MAT_FnCoal", segs=6)


def bottle_candle():
    """Espelma clavada en una ampolla panxuda coberta de capes de cera."""
    m = "MAT_FnGlassGreen"
    turn([(0, 0.006), (0.030, 0.002), (0.045, 0), (0.050, 0.008), (0.052, 0.050), (0.049, 0.095), (0.036, 0.125), (0.018, 0.145), (0.0145, 0.165), (0.0145, 0.198), (0.0175, 0.200), (0.0175, 0.208), (0, 0.208)], m, segs=28, angle=60)
    shell([(0.0528, 0.030), (0.0530, 0.050), (0.0522, 0.072)], 0.0012, "MAT_FnPaperOld", segs=10, a0=-pi / 2 - 0.55, a1=-pi / 2 + 0.55)
    rng = random.Random(5)
    glass = [(0.0, 0.053), (0.050, 0.0525), (0.095, 0.0495), (0.125, 0.0365), (0.145, 0.0185), (0.165, 0.0150), (0.30, 0.0150)]

    def coat(a, t, r, z):
        z -= (1 - t) ** 2 * (0.034 * abs(sin(2.5 * a)) + 0.020 * abs(sin(4.5 * a + 0.7)))
        for (z0, r0), (z1, r1) in zip(glass, glass[1:]):
            if z0 <= z <= z1:
                base = r0 + (r1 - r0) * (z - z0) / (z1 - z0)
        return base + r - 0.01 + 0.0010 * sin(9 * a) + 0.0008 * sin(5 * a), z
    revolve([(0.0065, 0.106)] + [(0.0130, 0.108 + 0.009 * k) for k in range(12)] + [(0.0065, 0.215)], WAX, segs=54, angle=80, fn=coat)
    for i in range(9):
        a = tau * i / 9 + rng.uniform(-0.25, 0.25)
        end = rng.uniform(0.012, 0.075)
        c, s, w = cos(a), sin(a), rng.uniform(0.0030, 0.0048)
        tube(curve([(0.019 * c, 0.019 * s, 0.205), (0.021 * c, 0.021 * s, 0.160), (0.040 * c, 0.040 * s, 0.130), (0.0535 * c, 0.0535 * s, 0.092), (0.0555 * c, 0.0555 * s, end)], 3), w, WAX, 6, w * 1.2)
        ball(w * 1.45, (0.0555 * c, 0.0555 * s, end), WAX, (1, 1, 1.4), 7)
    candle(0, 0, 0.204, 0.0105, 0.075, True, 9, drips=5)


def candle_group():
    """Grup d'espelmes consumides sobre un plat de peltre i una llauna, amb la cera vessada."""
    turn([(0, 0), (0.085, 0), (0.092, 0.003), (0.125, 0.012), (0.127, 0.015), (0.122, 0.015), (0.090, 0.007), (0, 0.007)], "MAT_RvLead", segs=36)
    revolve([(0, 0.0125), (0.050, 0.0125), (0.078, 0.0110), (0.092, 0.0065), (0, 0.0062)][::-1], WAX, segs=40, angle=80, closed=False,
            fn=lambda a, t, r, z: (r * (1 + 0.12 * sin(3 * a + 1) + 0.07 * sin(5 * a)), z))
    for i, (x, y, r, h, lit) in enumerate(((0.0, 0.022, 0.024, 0.130, True), (-0.045, -0.018, 0.021, 0.072, True), (0.040, -0.026, 0.026, 0.045, False), (0.050, 0.035, 0.014, 0.090, True), (-0.040, 0.044, 0.018, 0.028, False), (-0.004, -0.050, 0.016, 0.022, True))):
        revolve([(0, 0.006), (r * 1.75, 0.0095), (r * 1.35, 0.0165), (r * 1.02, 0.030), (0, 0.031)], WAX, (x, y, 0), segs=16, angle=80,
                fn=lambda a, t, q, z, i=i: (q * (1 + 0.10 * sin(4 * a + i)), z))
        candle(x, y, 0.009, r, h, lit, 20 + i, drips=5)
    with group((0.165, -0.045, 0)):
        turn([(0, 0.004), (0.031, 0), (0.0325, 0.002), (0.0325, 0.052), (0.0335, 0.054), (0.0315, 0.054), (0.0310, 0.036), (0, 0.036)], "MAT_FnRust", segs=24)
        turn([(0, 0.034), (0.0305, 0.036), (0.026, 0.041), (0, 0.042)], WAX, segs=20)
        candle(0.004, 0, 0.038, 0.012, 0.030, True, 31, drips=3)
    # Un cap d'espelma caigut
    with group((-0.150, -0.055, 0.0095), (0, pi / 2, 0.5)):
        candle(0, 0, -0.03, 0.009, 0.062, False, 40, drips=0)


_P, _T, _S = "paret", "terra", "sobretaula"
ASSETS = {
    "RV_SconceDecoFan": (sconce_fan, "Aplic déco de ventall de vidre", _P, ["mansió", "teatre", "hotel", "déco", "encès"]),
    "RV_SconceDoubleArm": (sconce_double, "Aplic de dos braços amb pantalletes plisades", _P, ["casa", "hotel", "dormitori", "encès"]),
    "RV_SconceGlassBowl": (sconce_glass, "Aplic de quart d'esfera de vidre glaçat", _P, ["cinema", "ajuntament", "escala", "encès"]),
    "RV_SconceCorridor": (sconce_corridor, "Aplic de passadís amb tub de vidre dret", _P, ["hotel", "passadís", "vaixell", "déco", "encès"]),
    "RV_FloorLampDeco": (floor_deco, "Torxera déco amb copa de llum cap al sostre", _T, ["mansió", "vestíbul", "saló", "déco", "encès"]),
    "RV_FloorLampArc": (floor_arc, "Llum d'arc de cromat amb base de marbre", _T, ["casa", "saló", "anys 60", "encès"]),
    "RV_FloorLampFringe": (floor_fringe, "Llum de peu de noguera amb serrell", _T, ["casa", "saló", "hotel", "encès"]),
    "RV_FloorLampReading": (floor_reading, "Llum de lectura amb contrapès i tauleta", _T, ["casa", "biblioteca", "despatx", "encès"]),
    "RV_BankerLamp": (banker, "Llum de banquer de vidre verd", _S, ["despatx", "biblioteca", "banc", "encès"]),
    "RV_StainedGlassLamp": (stained_glass, "Llum de vidrets de colors emplomats", _S, ["casa", "mansió", "saló", "encès"]),
    "RV_MushroomLamp": (mushroom, "Llum de bolet taronja dels setanta", _S, ["casa", "dormitori", "anys 70", "encès"]),
    "RV_ArticulatedLamp": (articulated, "Flexo de braços amb molles", _S, ["despatx", "taller", "escola", "encès"]),
    "RV_LavaLamp": (lava, "Llum de lava", _S, ["dormitori", "bar", "anys 70", "encès"]),
    "RV_NightMoonLamp": (night_lamp, "Llum de nit amb una lluna de vidre", _S, ["dormitori", "habitació infantil", "encès"]),
    "RV_Candelabra5": (candelabra5, "Canelobre de cinc braços amb espelmes", _S, ["mansió", "menjador", "església", "encès"]),
    "RV_Chamberstick": (chamberstick, "Palmatòria esmaltada amb apagador", _S, ["casa", "masia", "dormitori", "encès"]),
    "RV_BottleCandle": (bottle_candle, "Espelma en una ampolla coberta de cera", _S, ["taverna", "refugi", "campament", "encès"]),
    "RV_CandleGroupMelted": (candle_group, "Grup d'espelmes consumides en un plat", _S, ["refugi", "catacumbes", "església", "altar", "encès"]),
}
