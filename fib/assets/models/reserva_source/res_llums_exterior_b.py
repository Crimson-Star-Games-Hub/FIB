"""Llums portàtils, de feina i de foc: quinqués, fanals de mà, torxes, brasers i senyals."""
import random
from math import cos, pi, sin, tau

from furn_lib import ball, bar, box, cyl, group, pipe, ring, turn
from res_llums_lib import *  # noqa: F401,F403

FAMILY = "llums"
RED, GLASSR = "MAT_RvPaintMaroon", "MAT_RvGlassRed"


def _bail(r, z, h, mat, lean=0.0, grip=None, w=0.0022):
    """Nansa de filferro que gira sobre dues orelles."""
    with group((0, 0, z), (lean, 0, 0)):
        path = [(-r, 0, 0)] + [(-r * cos(a) * 1.02, 0, h * 0.35 + h * 0.65 * sin(a)) for a in (pi * i / 12 for i in range(13))] + [(r, 0, 0)]
        tube(path, w, mat, 6)
        if grip:
            tube([(-r * 0.30, 0, h * 0.985), (0, 0, h * 1.005), (r * 0.30, 0, h * 0.985)], w * 3.0, grip, 8)
        for s in (-1, 1):
            ring(w * 1.9, w * 0.9, (s * r, 0, 0), mat, (0, pi / 2, 0), 10, 5)


def kerosene():
    """Quinqué de vidre amb dipòsit facetat, cremador de llautó i tub panxut."""
    turn([(0, 0), (0.066, 0), (0.070, 0.005), (0.064, 0.016), (0.036, 0.030), (0.020, 0.050), (0.018, 0.075), (0.030, 0.092), (0, 0.092)], "MAT_FnGlassAmber", segs=12, angle=20)
    turn([(0, 0.088), (0.030, 0.088), (0.060, 0.104), (0.070, 0.128), (0.066, 0.152), (0.040, 0.170), (0.024, 0.174), (0, 0.174)], "MAT_FnGlassAmber", segs=12, angle=20)
    turn([(0, 0.170), (0.027, 0.170), (0.028, 0.176), (0.025, 0.186), (0.030, 0.190), (0.040, 0.202), (0.040, 0.208), (0.026, 0.212), (0.014, 0.228), (0, 0.228)], G, segs=24)
    for i in range(12):
        a = tau * i / 12
        box((0.0025, 0.006, 0.018), (0.0385 * cos(a), 0.0385 * sin(a), 0.214), G, 0.0008, (0, -0.10, a))
    tube([(0.020, 0, 0.198), (0.062, 0, 0.196)], 0.0018, G, 5)
    with group((0.064, 0, 0.196), (0, pi / 2, 0)):
        turn([(0, -0.002), (0.009, -0.002), (0.009, 0.002), (0, 0.002)], G, segs=12)
    box((0.016, 0.003, 0.014), (0, 0, 0.232), "MAT_FnLinen", 0.0)
    flame(0, 0, 0.236, 0.036)
    shell([(0.0325, 0.208), (0.033, 0.222), (0.045, 0.248), (0.046, 0.268), (0.034, 0.300), (0.025, 0.340), (0.023, 0.395)], 0.0016, CLEAR, segs=24, smooth=2, angle=80)
    _drop = [(0.0238, 0.372), (0.0234, 0.394)]
    shell(_drop, 0.0004, "MAT_RvGlassSmoke", segs=24)


def hurricane():
    """Fanal de tempesta: dos tubs laterals, dipòsit de xapa, globus i nansa."""
    M = "MAT_RvPaintNavy"
    turn([(0, 0), (0.062, 0), (0.070, 0.004), (0.076, 0.012), (0.076, 0.040), (0.070, 0.050), (0.040, 0.058), (0.030, 0.068), (0, 0.068)], M, segs=32)
    ring(0.0755, 0.0028, (0, 0, 0.026), M, a=32, b=5)
    turn([(0, 0), (0.012, 0), (0.012, 0.008), (0.008, 0.012), (0, 0.012)], G, (0.050, -0.020, 0.054), (0.2, 0.25, 0), segs=12)
    for s in (-1, 1):
        # Els tubs porten l'aire del capell al cremador
        pipe([(s * 0.056, 0, 0.040), (s * 0.090, 0, 0.060), (s * 0.090, 0, 0.215), (s * 0.052, 0, 0.250), (s * 0.018, 0, 0.250)], 0.0085, M, 0.035, 10, 5)
        tube([(s * 0.084, 0, 0.090), (s * 0.046, 0, 0.090)], 0.0020, STL, 5)
    turn([(0, 0.066), (0.024, 0.068), (0.040, 0.076), (0.042, 0.086), (0.030, 0.092), (0.012, 0.104), (0, 0.104)], G, segs=24)
    shell([(0.036, 0.086), (0.048, 0.104), (0.057, 0.132), (0.054, 0.160), (0.040, 0.186), (0.034, 0.196)], 0.0018, CLEAR, segs=28, smooth=2, angle=80)
    for k in range(2):
        with group((0, 0, 0), (0, 0, pi / 4 + k * pi / 2)):
            tube(curve([(-0.044, 0, 0.090), (-0.062, 0, 0.140), (-0.038, 0, 0.198)], 4), 0.0016, STL, 5)
            tube(curve([(0.044, 0, 0.090), (0.062, 0, 0.140), (0.038, 0, 0.198)], 4), 0.0016, STL, 5)
    ring(0.0605, 0.0016, (0, 0, 0.138), STL, a=28, b=5)
    turn([(0, 0.192), (0.040, 0.194), (0.042, 0.202), (0.026, 0.212), (0.026, 0.236), (0.036, 0.240), (0.034, 0.262), (0.024, 0.272), (0, 0.276)], M, segs=28)
    for i in range(8):
        a = tau * i / 8
        cyl(0.0035, 0.004, (0.0262 * cos(a), 0.0262 * sin(a), 0.224), BLK, (0, pi / 2, a), 6)
    ring(0.010, 0.0018, (0, 0, 0.282), STL, (pi / 2, 0, 0), 14, 5)
    flame(0, 0, 0.103, 0.038)
    tube([(0.030, 0, 0.082), (0.070, -0.014, 0.080)], 0.0016, STL, 5)
    ring(0.007, 0.0016, (0.075, -0.016, 0.080), STL, (pi / 2, 0, 0), 12, 5)
    _bail(0.099, 0.205, 0.165, STL, 0.95, "MAT_FnWalnut")


def road_lamp():
    """Llum d'obra de querosè: xapa vermella, quatre ulls de vidre i nansa, amb cadena."""
    turn([(0, 0), (0.085, 0), (0.088, 0.006), (0.088, 0.070), (0.080, 0.078), (0, 0.082)], RED, segs=28)
    turn([(0, 0), (0.014, 0), (0.014, 0.010), (0, 0.012)], G, (0.055, 0.030, 0.0755), segs=12)
    box((0.120, 0.120, 0.150), (0, 0, 0.154), RED, 0.012, segs=3)
    for i in range(4):
        with group((0, 0, 0.158), (0, 0, i * pi / 2)):
            with group((0, -0.058, 0), (pi / 2, 0, 0)):
                shell([(0.044, 0.000), (0.044, 0.012), (0.040, 0.016)], 0.004, RED, segs=24)
                turn([(0, 0.002), (0.041, 0.004), (0.036, 0.018), (0.020, 0.027), (0, 0.030)], "MAT_RvNeonRed", segs=20, angle=70)
                for r, z in ((0.030, 0.0235), (0.016, 0.0295)):
                    ring(r, 0.0016, (0, 0, z - 0.0012), "MAT_RvNeonRed", a=20, b=4)
    # Teuladet de quatre aigües, xemeneia i barret
    turn([(0, 0.224), (0.098, 0.224), (0.098, 0.230), (0.050, 0.262), (0, 0.262)], RED, (0, 0, 0), (0, 0, pi / 4), segs=4, angle=15)
    turn([(0, 0.258), (0.030, 0.258), (0.030, 0.290), (0, 0.290)], "MAT_RvBurntMetal", segs=18)
    shell([(0.050, 0.288), (0.046, 0.296), (0.020, 0.308), (0, 0.310)], 0.003, RED, segs=20)
    for i in range(3):
        a = tau * i / 3
        box((0.004, 0.010, 0.014), (0.031 * cos(a), 0.031 * sin(a), 0.293), STL, 0.0, (0, 0, a))
    _bail(0.070, 0.232, 0.150, STL, 0.35, w=0.0028)
    shell([(0.0895, 0.026), (0.0895, 0.046)], 0.0012, "MAT_RvPaintYellow", segs=12, a0=-pi / 2 - 0.6, a1=-pi / 2 + 0.6)
    chain((-0.070, 0.012, 0.232), (-0.092, 0.03, 0.10), STL, 0.022, 0.0022)
    chain((-0.092, 0.03, 0.10), (-0.112, 0.03, 0.006), STL, 0.022, 0.0022)
    chain((-0.112, 0.03, 0.007), (-0.165, -0.07, 0.007), STL, 0.022, 0.0022)


def miner():
    """Llum de seguretat de miner: cos de llautó, vidre, gàbia i xemeneia de xapa."""
    turn([(0, 0), (0.036, 0), (0.040, 0.004), (0.040, 0.012), (0.037, 0.016), (0.037, 0.056), (0.041, 0.060), (0.041, 0.070), (0.034, 0.074), (0, 0.074)], G, segs=28)
    for z in (0.024, 0.030, 0.046):
        ring(0.0372, 0.0014, (0, 0, z), G, a=28, b=5)
    turn([(0, 0.070), (0.008, 0.072), (0.006, 0.088), (0, 0.088)], G, segs=12)
    flame(0, 0, 0.086, 0.026)
    shell([(0.030, 0.073), (0.030, 0.134)], 0.004, CLEAR, segs=24)
    turn([(0, 0.133), (0.040, 0.133), (0.042, 0.137), (0.042, 0.146), (0.038, 0.150), (0, 0.152)], G, segs=28)
    for i in range(5):
        a = tau * i / 5 + 0.3
        tube([(0.0375 * cos(a), 0.0375 * sin(a), 0.068), (0.0375 * cos(a), 0.0375 * sin(a), 0.138)], 0.0022, G, 6)
    turn([(0, 0.150), (0.034, 0.150), (0.034, 0.222), (0.030, 0.228), (0, 0.230)], STL, segs=24)
    for i in range(8):
        a = tau * i / 8
        for z, m in ((0.162, BLK), (0.212, BLK)):
            cyl(0.0032, 0.003, (0.0338 * cos(a + z), 0.0338 * sin(a + z), z), m, (0, pi / 2, a + z), 6)
    turn([(0, 0.228), (0.038, 0.228), (0.040, 0.232), (0.036, 0.238), (0.014, 0.246), (0, 0.247)], G, segs=24)
    ring(0.009, 0.0020, (0, 0, 0.253), G, (pi / 2, 0, 0), 14, 6)
    pipe([(0, 0, 0.262), (0, 0, 0.292), (0.022, 0, 0.306), (0.026, 0, 0.334), (0.002, 0, 0.348), (-0.020, 0, 0.332), (-0.021, 0, 0.318)], 0.0024, STL, 0.012, 7, 3)
    turn([(0, -0.012), (0.004, -0.012), (0.007, 0), (0.004, 0.012), (0, 0.012)], STL, (0, 0, 0.271), segs=10)
    box((0.026, 0.0016, 0.014), (0, -0.0378, 0.038), "MAT_RvAluminium", 0.0005)


def carbide():
    """Llum de carbur amb reflector, clau d'aigua i ganxo."""
    turn([(0, 0), (0.038, 0), (0.042, 0.004), (0.042, 0.068), (0.045, 0.071), (0.045, 0.080), (0.041, 0.084), (0, 0.084)], G, segs=28)
    for i in range(14):
        a = tau * i / 14
        box((0.0045, 0.0040, 0.040), (0.0420 * cos(a), 0.0420 * sin(a), 0.036), G, 0.0015, (0, 0, a))
    turn([(0, 0.082), (0.038, 0.082), (0.040, 0.086), (0.040, 0.132), (0.034, 0.146), (0.016, 0.152), (0, 0.153)], G, segs=28)
    turn([(0, 0.150), (0.007, 0.150), (0.007, 0.162), (0.013, 0.164), (0.013, 0.172), (0, 0.174)], G, segs=12)
    bar((-0.016, 0, 0.176), (0.016, 0, 0.176), 0.005, 0.008, G, 0.001)
    turn([(0, 0), (0.010, 0), (0.010, 0.006), (0, 0.007)], G, (0.018, 0.016, 0.149), (0, 0.2, 0), segs=12)
    arm([(0, -0.036, 0.112), (0, -0.060, 0.112), (0, -0.074, 0.114)], 0.0055, G, 3, 8)
    with aim((0, -0.052, 0.114), (0, -1, 0.0)):
        shell([(0.006, 0.000), (0.030, 0.004), (0.056, 0.018), (0.068, 0.036)], 0.0014, CHR, segs=36, smooth=2, angle=60)
        ring(0.068, 0.0022, (0, 0, 0.036), G, a=32, b=5)
        turn([(0, 0.018), (0.0045, 0.018), (0.0035, 0.030), (0, 0.031)], "MAT_FnPorcelain", segs=10)
    # La flama d'acetilè és blanca, plana i oberta
    with aim((0, -0.081, 0.114), (0, -1, 0.25)):
        for s in (-1, 1):
            obj = loft([[(s * 0.010 * t + 0.0035 * (1 - t * t) * cos(tau * j / 7), 0.0030 * (1 - t * t) * sin(tau * j / 7), 0.026 * t) for j in range(7)] for t in (0.0, 0.35, 0.7, 0.96)], "Flama", "MAT_RvNeonWhite")
            L._shade(obj, 80.0)
            add(obj)
    for s in (-1, 1):
        tube([(s * 0.041, 0, 0.100), (s * 0.046, 0.004, 0.160), (s * 0.030, 0.010, 0.215), (0, 0.012, 0.232)], 0.0022, STL, 6)
    pipe([(0, 0.012, 0.226), (0, 0.012, 0.262), (0, 0.030, 0.280), (0, 0.040, 0.262), (0, 0.036, 0.250)], 0.0030, STL, 0.012, 7, 3)
    ball(0.006, (0, 0.012, 0.232), STL, segs=8)


def big_flashlight():
    """Llanterna gran de pila quadrada amb nansa i cap orientable."""
    Y = "MAT_RvPlasticYellow"
    box((0.115, 0.125, 0.115), (0, 0.030, 0.066), Y, 0.014, segs=3)
    box((0.106, 0.116, 0.016), (0, 0.030, 0.0085), "MAT_RvPlasticBlack", 0.005)
    ring_ = [(-0.0585, 0.040), (-0.0585, 0.090)]
    for s in (-1, 1):
        for z0 in ring_:
            box((0.004, 0.090, 0.006), (s * 0.0575, 0.030, z0[1]), Y, 0.0015)
    with group((0, -0.030, 0.070), (pi / 2, 0, 0)):
        turn([(0, -0.004), (0.046, -0.004), (0.050, 0.016), (0.062, 0.036), (0.070, 0.044), (0.074, 0.050), (0.074, 0.070), (0.068, 0.074), (0.062, 0.074), (0.062, 0.064), (0, 0.062)], "MAT_RvPlasticBlack", segs=32)
        for i in range(16):
            a = tau * i / 16
            box((0.005, 0.007, 0.018), (0.0735 * cos(a), 0.0735 * sin(a), 0.060), "MAT_RvPlasticBlack", 0.0015, (0, 0, a))
        turn([(0, 0.0605), (0.0615, 0.0625), (0.0615, 0.067), (0, 0.071)], BULB, segs=28, angle=60)
    pipe([(0, 0.078, 0.118), (0, 0.078, 0.172), (0, -0.030, 0.172), (0, -0.030, 0.128), (0, -0.038, 0.118)], 0.0115, "MAT_RvPlasticBlack", 0.026, 12, 5)
    for y in (0.055, 0.035, 0.015, -0.005):
        ring(0.0117, 0.0016, (0, y, 0.172), "MAT_RvPlasticBlack", (pi / 2, 0, 0), 14, 4)
    box((0.020, 0.030, 0.008), (0, 0.026, 0.126), "MAT_RvPlasticRed", 0.003, (0.10, 0, 0))
    box((0.066, 0.0016, 0.036), (0, 0.0928, 0.070), "MAT_FnPaperOld", 0.0005)
    tube(curve([(0.056, 0.080, 0.105), (0.085, 0.10, 0.06), (0.105, 0.09, 0.010), (0.100, 0.02, 0.011), (0.080, 0.005, 0.045), (0.058, 0.010, 0.100)], 4), 0.0030, "MAT_FnInk", 5)


def beacon():
    """Llum giratori taronja sobre peu magnètic, amb el cable enrotllat."""
    K = "MAT_RvPlasticBlack"
    turn([(0, 0), (0.074, 0), (0.078, 0.005), (0.076, 0.022), (0.068, 0.030), (0.068, 0.040), (0.062, 0.044), (0, 0.044)], K, segs=32)
    screws(3, 0.071, (0, 0, 0.0265), STL, 0.0045)
    for i in range(20):
        a = tau * i / 20
        box((0.004, 0.005, 0.012), (0.0675 * cos(a), 0.0675 * sin(a), 0.035), K, 0.001, (0, 0, a))
    # Cúpula amb estries verticals i el reflector a dins
    shell([(0.0625, 0.042), (0.0600, 0.072), (0.0575, 0.112), (0.050, 0.134), (0.030, 0.146), (0, 0.149)], 0.003, "MAT_FnGlassAmber", segs=48, angle=80, fn=lambda a, t, r, z: (r * (1 + 0.012 * cos(24 * a) * (t < 0.55)), z))
    cyl(0.008, 0.030, (0, 0, 0.056), STL, segs=10)
    turn([(0, 0.068), (0.013, 0.070), (0.017, 0.084), (0.013, 0.100), (0, 0.106)], MILK, segs=14, angle=80)
    with group((0, 0.006, 0.086), (pi / 2, 0, 0.6)):
        shell([(0, -0.030), (0.018, -0.027), (0.030, -0.014), (0.034, 0.0)], 0.0015, CHR, segs=20, angle=70)
    n = 60
    tube([((0.103 + 0.006 * sin(i * 0.9)) * cos(i * 0.30), (0.100 + 0.005 * cos(i * 0.7)) * sin(i * 0.30), 0.0045 + 0.0055 * (i // 21) + 0.002 * abs(sin(i * 0.15))) for i in range(n)], 0.0032, K, 5)
    a = (n - 1) * 0.30
    with group((0.103 * cos(a), 0.100 * sin(a), 0.017), (pi / 2, 0, a)):
        turn([(0, -0.004), (0.011, -0.002), (0.011, 0.036), (0.008, 0.040), (0.005, 0.052), (0, 0.054)], K, segs=14)
    tube([(0.050, 0.030, 0.012), (0.085, 0.050, 0.010), (0.103, 0.0, 0.006)], 0.0032, K, 5)


def film_spot():
    """Projector de cinema amb lent de Fresnel i quatre viseres, sobre trípode."""
    M = "MAT_FnMachineGreen"
    for i in range(3):
        a = tau * i / 3 + pi / 2
        c, s = cos(a), sin(a)
        bar((0.030 * c, 0.030 * s, 0.86), (0.46 * c, 0.46 * s, 0.03), 0.028, 0.012, STL, 0.002)
        bar((0.026 * c, 0.026 * s, 0.36), (0.262 * c, 0.262 * s, 0.415), 0.016, 0.006, STL, 0.0)
        ball(0.022, (0.462 * c, 0.462 * s, 0.022), RUB, (1, 1, 1), 10)
    turn([(0, 0.30), (0.030, 0.30), (0.030, 0.42), (0.019, 0.43), (0.019, 0.82), (0.036, 0.83), (0.036, 0.90), (0.018, 0.91), (0.018, 1.30), (0.024, 1.31), (0.024, 1.36), (0, 1.365)], STL, segs=18)
    with group((0.040, 0, 0.865), (0, pi / 2, 0)):
        turn([(0, 0), (0.007, 0), (0.007, 0.020), (0.020, 0.022), (0.022, 0.034), (0, 0.036)], BAK, segs=8)
    z = 1.60
    pipe([(-0.215, 0, z), (-0.215, 0, z - 0.225), (0.215, 0, z - 0.225), (0.215, 0, z)], 0.013, STL, 0.05, 8, 4)
    for s in (-1, 1):
        turn([(0, 0), (0.030, 0), (0.034, 0.008), (0.030, 0.026), (0, 0.028)], BAK, (s * 0.205, 0, z), (0, s * pi / 2, 0), segs=10)
    with group((0, 0, z), (0.30, 0, 0)):
        with group((0, 0, 0), (pi / 2, 0, 0)):
            turn([(0, -0.200), (0.100, -0.195), (0.150, -0.165), (0.180, -0.110), (0.185, -0.090), (0.185, 0.120), (0.198, 0.124), (0.198, 0.150), (0.165, 0.152), (0.165, 0.110), (0, 0.105)], M, segs=36)
            prof = [(0, 0.150)]
            for k in range(7):
                r0, r1 = 0.022 * k + 0.004, 0.022 * k + 0.0235
                prof += [(r0, 0.146), (r1, 0.134 + 0.002 * k)]
            turn([(0, 0.110)] + [(0.166, 0.112)] + prof[1:][::-1] + [(0, 0.147)], BULB, segs=36, angle=18)
            for zz in (-0.06, -0.02, 0.02, 0.06):
                ring(0.186, 0.0045, (0, 0, zz), M, a=36, b=5)
        # Xemeneia de lamel·les, nansa i viseres
        for i in range(5):
            box((0.13, 0.034, 0.007), (0, 0.10 - 0.042 * i, 0.190 + 0.006 * (i % 2)), M, 0.002, (0.35, 0, 0))
        box((0.15, 0.24, 0.012), (0, 0.012, 0.176), M, 0.003)
        pipe([(0, 0.155, 0.150), (0, 0.185, 0.225), (0, -0.045, 0.245), (0, -0.075, 0.190)], 0.009, BAK, 0.04, 8, 4)
        for k, (w0, w1, ang) in enumerate(((0.15, 0.20, 0.42), (0.10, 0.14, 0.75), (0.15, 0.20, 0.30), (0.10, 0.14, 0.55))):
            with group((0, -0.152, 0), (0, k * pi / 2, 0)):
                bar((-w0 * 0.8, 0, 0.196), (w0 * 0.8, 0, 0.196), 0.010, 0.010, STL, 0.001)
                with group((0, 0, 0.198), (-pi / 2 + ang + pi, 0, 0)):
                    plate([(-w0, 0), (w0, 0), (w1, -0.20), (-w1, -0.20)], -0.0015, 0.0015, BLK, 0.0005)
    arm([(0.02, 0.19, 1.60), (0.05, 0.27, 1.35), (0.045, 0.10, 0.95), (0.055, 0.085, 0.45), (0.07, 0.11, 0.09), (0.13, 0.20, 0.0085), (0.36, 0.40, 0.0085)], 0.0075, RUB, 5, 6)


def wall_torch():
    """Torxa de paret: suport de ferro amb cistell i drap encès. z = 0 al centre de la platina."""
    plate([(-0.028, -0.16), (0, -0.20), (0.028, -0.16), (0.028, 0.10), (0.044, 0.13), (0, 0.17), (-0.044, 0.13), (-0.028, 0.10)], -0.010, 0, IRON, 0.002)
    for z in (-0.13, 0.07):
        turn([(0, 0), (0.012, 0), (0.010, 0.007), (0, 0.010)], IRON, (0, -0.009, z), (pi / 2, 0, 0), segs=8)
    with group((0, 0, 0), (0, 0, -pi / 2)):
        arm([(0.008, 0, -0.10), (0.060, 0, -0.115), (0.110, 0, -0.085), (0.118, 0, -0.045)], 0.0085, IRON, 4, 7)
        tube(scroll((0.052, 0, -0.068), 0.030, 1.3, -1.6, 1, 14), 0.005, IRON, 5)
        tube([(0.008, 0, 0.055), (0.120, 0, 0.055)], 0.0075, IRON, 7)
    lean = 0.16
    with group((0, -0.120, -0.03), (lean, 0, 0)):
        for z in (0.010, 0.088):
            hoop(0.027, 0.034, z - 0.009, z + 0.009, IRON, 18)
        log((0, 0, -0.26), (0, 0, 0.24), 0.025, "MAT_FnBark", 3, 10)
        # Cistell de quatre pletines
        for i in range(6):
            a = tau * i / 6
            tube(curve([(0.024 * cos(a), 0.024 * sin(a), 0.150), (0.052 * cos(a), 0.052 * sin(a), 0.190), (0.060 * cos(a), 0.060 * sin(a), 0.270), (0.070 * cos(a), 0.070 * sin(a), 0.300)], 3), 0.0048, IRON, 5)
        hoop(0.058, 0.066, 0.236, 0.250, IRON, 24)
        revolve([(0, 0.155), (0.030, 0.165), (0.050, 0.200), (0.054, 0.240), (0.048, 0.285), (0.026, 0.310), (0, 0.315)], "MAT_RvWoodBurnt", segs=22, angle=60,
                fn=lambda a, t, r, z: (r * (1 + 0.07 * sin(4 * a + z * 90)), z + 0.006 * sin(3 * a)))
        rocks(0, 0, 0.288, 0.040, 9, EMBER, 0.013, 2, 0.014)
    with group((0, -0.120 - 0.045, 0.245)):
        fire(0, 0, 0, 0.062, 0.30, 9, 5)


def tall_brazier():
    """Braser alt de ferro forjat: tres potes corbades, cistell i brases."""
    for i in range(3):
        a = tau * i / 3 + pi / 2
        c, s = cos(a), sin(a)
        arm([(q * c, q * s, z) for q, z in ((0.265, 1.12), (0.200, 0.93), (0.085, 0.66), (0.075, 0.44), (0.170, 0.17), (0.260, 0.030), (0.310, 0.018), (0.318, 0.053))], 0.0150, IRON, 4, 8)
        with group((0, 0, 0), (0, 0, a)):
            tube(scroll((0.140, 0, 0.58), 0.070, 1.5, 2.6, -1, 18), 0.0075, IRON, 5)
    hoop(0.072, 0.092, 0.535, 0.565, IRON, 24)
    turn([(0, 0.50), (0.008, 0.505), (0.018, 0.530), (0.010, 0.548), (0.070, 0.552), (0.070, 0.558), (0, 0.560)], IRON, segs=14)
    shell([(0, 0.880), (0.090, 0.888), (0.190, 0.935), (0.245, 1.010), (0.262, 1.060)], 0.008, IRON, segs=32, smooth=2)
    hoop(0.252, 0.276, 1.050, 1.082, IRON, 36)
    hoop(0.284, 0.296, 1.196, 1.216, IRON, 36)
    for i in range(18):
        a = tau * i / 18
        c, s = cos(a), sin(a)
        tube([(0.266 * c, 0.266 * s, 1.066), (0.292 * c, 0.292 * s, 1.200), (0.302 * c, 0.302 * s, 1.238 + 0.022 * (i % 2)), (0.312 * c, 0.312 * s, 1.262 + 0.030 * (i % 2))], 0.0062, IRON, 5, 0.003)
    rocks(0, 0, 1.035, 0.200, 26, "MAT_FnCoal", 0.042, 3, 0.045)
    rocks(0, 0, 1.066, 0.175, 22, EMBER, 0.033, 9, 0.055)
    log((-0.17, -0.06, 1.09), (0.16, 0.10, 1.155), 0.028, seed=1)
    log((0.10, -0.16, 1.09), (-0.08, 0.15, 1.17), 0.024, seed=2)
    fire(0, 0, 1.09, 0.155, 0.40, 12, 8)
    with group((0.315, -0.02, 0)):
        # Atiador penjat del cèrcol
        pipe([(0.0, 0, 1.225), (0.004, 0, 1.24), (0.022, 0, 1.24), (0.024, 0, 1.20), (0.026, 0, 0.62), (0.050, 0, 0.60)], 0.0050, STL, 0.008, 6, 2)


def barrel_fire():
    """Bidó foradat amb foc: fusta mig cremada, brases i xapa recremada de dalt."""
    R, H = 0.290, 0.86
    B = "MAT_RvBurntMetal"

    def dent(a, t, r, z):
        k = max(0.0, 1 - ((a - 4.1) / 0.55) ** 2) * max(0.0, 1 - ((z - 0.42) / 0.26) ** 2)
        return r - 0.040 * k, z + (0.012 * sin(5 * a) if z > H - 0.02 else 0)
    prof = [(R, 0.012), (R, 0.27), (R + 0.012, 0.285), (R + 0.012, 0.30), (R, 0.315), (R, 0.42), (R, 0.555), (R + 0.012, 0.570), (R + 0.012, 0.585), (R, 0.60)]
    shell(prof, 0.004, "MAT_FnRust", segs=40, angle=40, fn=dent)
    shell([(R + 0.0005, 0.597), (R + 0.001, 0.72), (R + 0.001, H)], 0.005, B, segs=40, fn=dent)
    tube([((R - 0.001) * cos(a), (R - 0.001) * sin(a), H + 0.012 * sin(5 * a)) for a in (tau * i / 40 for i in range(41))], 0.0085, B, 6)
    hoop(R - 0.012, R + 0.008, 0, 0.022, "MAT_FnRust", 40)
    turn([(0, 0.02), (R - 0.010, 0.02), (R - 0.010, 0.032), (0, 0.032)], "MAT_FnRust", segs=32)
    rng = random.Random(3)
    for row, z in ((0, 0.13), (1, 0.215)):
        for i in range(10):
            # Forats de tir fets a cop de pic, amb la brasa que es veu a dins
            a = tau * (i + 0.5 * row) / 10 + rng.uniform(-0.05, 0.05)
            with aim((R * cos(a), R * sin(a), z), (cos(a), sin(a), 0)):
                turn([(0, 0.0015), (0.017, 0.0015), (0.017, 0.0045), (0, 0.0045)], EMBER, segs=9)
                revolve([(0.0155, 0.001), (0.0215, 0.001), (0.0190, 0.009), (0.0165, 0.007)], B, segs=9, angle=20, closed=True, fn=lambda q, t, r, h, i=i: (r * (1 + 0.14 * sin(3 * q + i)), h))
    turn([(0, 0.62), (R - 0.008, 0.62), (R - 0.008, 0.64), (0, 0.66)], "MAT_RvAsh", segs=28)
    rocks(0, 0, 0.665, 0.225, 22, "MAT_FnCoal", 0.045, 5, 0.03)
    rocks(0, 0, 0.690, 0.205, 26, EMBER, 0.036, 6, 0.05)
    for i, (a, b, r) in enumerate((((-0.15, -0.10, 0.68), (0.20, 0.17, 1.02), 0.032), ((0.16, -0.12, 0.68), (-0.17, 0.10, 0.98), 0.028), ((0.02, 0.18, 0.68), (0.05, -0.24, 1.00), 0.024))):
        log(a, b, r, "MAT_RvWoodBurnt", i + 4)
    with group((-0.05, 0.02, 0.70), (0.42, -0.50, 0.3)):
        box((0.090, 0.018, 0.52), (0, 0, 0.22), "MAT_RvWoodGrey", 0.003)
    fire(0, 0, 0.71, 0.19, 0.48, 14, 12)


def road_flare():
    """Bengales de carretera: una d'encesa a terra i dues de gastar, lligades."""
    R = "MAT_RvPlasticRed"

    def stick(cap=True):
        cyl(0.0105, 0.215, (0, 0, 0.1075), R, segs=14)
        cyl(0.0109, 0.055, (0, 0, 0.115), "MAT_FnPaperOld", segs=14)
        for z in (0.100, 0.110, 0.120):
            cyl(0.0124, 0.0022, (0, 0, z), "MAT_FnInk", segs=14)
        if cap:
            turn([(0, 0.205), (0.0125, 0.205), (0.0125, 0.250), (0.0110, 0.254), (0, 0.254)], "MAT_RvPlasticYellow", segs=14)
    with group((0, 0, 0.0128), (0, -pi / 2, 0)):
        stick(False)
        turn([(0, 0.213), (0.0108, 0.213), (0.0085, 0.219), (0, 0.221)], "MAT_FnCoal", segs=12)
        # Llengua de foc curta i guspires
        obj = loft([[(q * cos(tau * j / 8) + 0.016 * t * t, q * sin(tau * j / 8), 0.216 + 0.052 * t) for j in range(8)] for q, t in ((0.0065, 0), (0.0110, 0.18), (0.0100, 0.42), (0.0055, 0.72), (0.0006, 1.0))], "Flama", "MAT_RvNeonRed")
        L._shade(obj, 80.0)
        add(obj)
        turn([(0, 0.215), (0.0060, 0.216), (0.0068, 0.226), (0.0045, 0.244), (0, 0.258)], "MAT_RvNeonWhite", segs=10, angle=80)
    turn([(0, 0), (0.052, 0), (0.044, 0.0012), (0, 0.0022)], "MAT_RvAsh", (-0.255, 0.0, 0), segs=16)
    with group((0.030, 0.062, 0.0130), (0, -pi / 2, -0.22)):
        for y in (-0.0126, 0.0126):
            with group((0, y, 0)):
                stick()
        for z in (0.055, 0.170):
            tube([(0.0125 * cos(a), 0.0126 * (1 if sin(a) > 0 else -1) * (abs(sin(a)) > 0.01) + 0.0125 * sin(a), z) for a in (tau * i / 20 for i in range(21))], 0.0016, "MAT_FnRubber", 5)
    # Tap de la que crema, amb el rascador
    with group((-0.060, -0.070, 0.0127), (0, pi / 2, 0.7)):
        shell([(0.0125, 0), (0.0125, 0.045), (0, 0.047)], 0.0015, "MAT_RvPlasticYellow", segs=14)


_T, _S, _P = "terra", "sobretaula", "paret"
ASSETS = {
    "RV_KeroseneLamp": (kerosene, "Quinqué de vidre facetat", _S, ["casa", "masia", "refugi", "encès"]),
    "RV_HurricaneLantern": (hurricane, "Fanal de tempesta amb la nansa tombada", _S, ["campament", "granja", "vaixell", "refugi", "encès"]),
    "RV_RoadWorkLamp": (road_lamp, "Llum d'obra de querosè de vidre vermell", _T, ["obra", "carretera", "via de tren", "encès"]),
    "RV_MinerLamp": (miner, "Llum de seguretat de miner", _S, ["mina", "túnel", "clavegueram", "encès"]),
    "RV_CarbideLamp": (carbide, "Llum de carbur amb reflector", _S, ["mina", "cova", "catacumbes", "encès"]),
    "RV_BigFlashlight": (big_flashlight, "Llanterna gran de pila quadrada", _S, ["taller", "refugi", "búnker", "encès"]),
    "RV_RotatingBeacon": (beacon, "Llum giratori taronja amb peu magnètic", _S, ["taller", "obra", "fàbrica", "cotxe", "apagat"]),
    "RV_FilmSpotlight": (film_spot, "Projector de cinema amb viseres i trípode", _T, ["cinema", "teatre", "plató", "encès"]),
    "RV_WallTorch": (wall_torch, "Torxa de paret encesa en suport de ferro", _P, ["catacumbes", "cova", "castell", "encès"]),
    "RV_TallBrazier": (tall_brazier, "Braser alt de ferro forjat encès", _T, ["catacumbes", "campament", "pati", "encès"]),
    "RV_BarrelFire": (barrel_fire, "Bidó amb foc i fusta mig cremada", _T, ["campament", "carrer", "mercat", "vàndals", "encès"]),
    "RV_RoadFlares": (road_flare, "Bengala encesa i dues de recanvi", _T, ["carretera", "túnel", "obra", "encès"]),
}
