"""Bar: taules, seients, terrassa, jocs i servei."""
import random
from math import cos, pi, sin, tau

from furn_lib import P, ball, bar, box, cushion, cyl, group, knob, pipe, ring, sheet
from mathutils import Matrix, Vector
from res_comerc_lib import (AMBER, B, BAK, C, CLEAR, GREEN, I, INK, MAHO, OAK, PAPER, PORC, RUB, S, SHADOW, W, Z, art, card, coffee, ex, oval, rrect, skin,
                            spirit, sweep, text, turn, tumbler)

FAMILY = "comerc"
CAST, WICKER = "MAT_RvCastIron", "MAT_RvWicker"


def cafe_table():
    """Vetllador de marbre amb peu de ferro colat de tres potes."""
    turn([(0, 0.715), (0.292, 0.715), (0.300, 0.719), (0.303, 0.728), (0.300, 0.737), (0.292, 0.741), (0, 0.741)], "MAT_FnMarble", segs=40)
    turn([(0.288, 0.700), (0.309, 0.700), (0.311, 0.704), (0.311, 0.730), (0.3035, 0.730), (0.300, 0.7135), (0.288, 0.7135)], B, segs=40)
    turn([(0, 0.705), (0.15, 0.705), (0.15, 0.697), (0.055, 0.685), (0.030, 0.655), (0.024, 0.60), (0.036, 0.575), (0.036, 0.56), (0.022, 0.535), (0.019, 0.40), (0.024, 0.30), (0.046, 0.265), (0.050, 0.235),
          (0.044, 0.20), (0.030, 0.185), (0.020, 0.160), (0.012, 0.135), (0, 0.130)], CAST, segs=20, angle=55)
    for k in range(3):
        a = tau * k / 3 + pi / 2
        with group(rot=(0, 0, a)):
            pipe([(0.030, 0, 0.235), (0.10, 0, 0.285), (0.17, 0, 0.215), (0.20, 0, 0.09), (0.285, 0, 0.030)], 0.017, CAST, 0.07, 10, 5, taper=0.012)
            pipe([(0.036, 0, 0.215), (0.075, 0, 0.160), (0.130, 0, 0.170), (0.128, 0, 0.215), (0.100, 0, 0.208)], 0.007, CAST, 0.04, 8, 4)
            turn([(0, 0), (0.024, 0), (0.026, 0.010), (0.018, 0.034), (0, 0.042)], CAST, (0.280, 0, 0), segs=14)
    coffee(0.09, -0.10, 0.741, 0.5)
    turn([(0, 0), (0.048, 0), (0.052, 0.008), (0.050, 0.024), (0.044, 0.024), (0.042, 0.010), (0, 0.008)], AMBER, (-0.11, 0.06, 0.741), segs=24)
    for a, x in ((0.4, -0.125), (2.1, -0.10)):
        cyl(0.004, 0.032, (x, 0.055, 0.7545), "MAT_FnCork", (pi / 2, 0, a), 8)


def terrace_table():
    """Taula plegable de terrassa: tauler de llistons i tisora de passamà."""
    for i in range(9):
        y = -0.312 + 0.078 * i
        box((0.70, 0.069, 0.018), (0, y, 0.722), "MAT_RvWoodGreen", 0.005, segs=1)
        for x in (-0.27, 0.27):
            cyl(0.006, 0.0022, (x, y, 0.7315), S, segs=8)
    for x in (-0.27, 0.27):
        box((0.030, 0.66, 0.012), (x, 0, 0.707), I, 0.002)
        # Tisora: cada costat, dues cames que es creuen
        s = 1 if x > 0 else -1
        bar((x - s * 0.022, -0.30, 0.700), (x - s * 0.022, 0.31, 0.012), 0.028, 0.009, I, 0.002)
        bar((x - s * 0.036, 0.29, 0.700), (x - s * 0.036, -0.31, 0.012), 0.028, 0.009, I, 0.002)
        cyl(0.011, 0.044, (x - s * 0.029, 0.004, 0.357), S, (0, pi / 2, 0), 12)
    for q, y in ((0.248, 0.31), (0.234, -0.31)):
        pipe([(-q, y, 0.016), (q, y, 0.016)], 0.010, I, 0, 10, 1)
        for s in (-1, 1):
            cyl(0.0135, 0.034, (s * (q - 0.02), y, 0.0135), RUB, (0, pi / 2, 0), 12)
    for y in (-0.300, 0.290):
        pipe([(-0.27, y, 0.694), (0.27, y, 0.694)], 0.007, I, 0, 8, 1)


def _weave(p0, du, dv, bow, nu, nv, mat):
    """Teixit de cintes entre l'origen i els dos eixos; `bow(u, v)` és la panxa."""
    n = du.cross(dv).normalized()

    def strip(k, m, a, b, flip):
        c = (k + 0.5) / m
        half = 0.42 / m

        def fn(u, v):
            t, q = v, c + (u - 0.5) * 2 * half
            uu, vv = (q, t) if not flip else (t, q)
            over = 0.0022 * cos(pi * (t * (nv if not flip else nu) - 0.5 + k)) * (1 if not flip else -1)
            return p0 + du * uu + dv * vv + n * (bow(uu, vv) + over)
        sheet(fn, 1, (nv if not flip else nu) * 2, 0.0022, mat, 60)
    for k in range(nu):
        strip(k, nu, du, dv, False)
    for k in range(nv):
        strip(k, nv, dv, du, True)


def terrace_chair():
    """Cadira de terrassa: tub d'alumini i seient i respatller de cinta trenada."""
    m = "MAT_RvAluminium"
    for s in (-1, 1):
        # Pota de davant, braç i respatller: un sol tub; la de darrere, a part
        pipe([(s * 0.262, -0.235, 0.010), (s * 0.262, -0.225, 0.645), (s * 0.262, 0.19, 0.665), (s * 0.248, 0.243, 0.625)], 0.0115, m, 0.07, 10, 5)
        pipe([(s * 0.250, 0.285, 0.010), (s * 0.236, 0.190, 0.42), (s * 0.236, 0.305, 0.86)], 0.0115, m, 0.10, 10, 5)
        cushion((0.040, 0.26, 0.020), (s * 0.262, -0.03, 0.672), "MAT_RvPlasticBlack", 0.3, (-0.05, 0, 0), 0.010, 0.0, 6)
        pipe([(s * 0.246, -0.226, 0.415), (s * 0.236, 0.205, 0.400)], 0.010, m, 0, 10, 1)
        for y, x in ((-0.235, 0.262), (0.285, 0.250)):
            cyl(0.0145, 0.022, (s * x, y, 0.011), RUB, segs=12)
        cyl(0.005, 0.034, (s * 0.242, 0.243, 0.625), S, (0, pi / 2, 0), 8)
    pipe([(-0.246, -0.226, 0.415), (0.246, -0.226, 0.415)], 0.010, m, 0, 10, 1)
    pipe([(-0.236, 0.200, 0.400), (0.236, 0.200, 0.400)], 0.010, m, 0, 10, 1)
    pipe([(-0.236, 0.303, 0.852), (-0.20, 0.318, 0.880), (0.20, 0.318, 0.880), (0.236, 0.303, 0.852)], 0.0115, m, 0.04, 10, 4)
    pipe([(-0.236, 0.207, 0.475), (0.236, 0.207, 0.475)], 0.008, m, 0, 8, 1)
    pipe([(-0.240, 0.265, 0.115), (0.240, 0.265, 0.115)], 0.007, m, 0, 8, 1)
    seat = lambda u, v: -0.028 * (1 - (2 * u - 1) ** 2) * (1 - (2 * v - 1) ** 2) + 0.011
    _weave(Vector((-0.240, -0.228, 0.415)), Vector((0.48, 0, 0)), Vector((0, 0.430, -0.015)), seat, 9, 8, WICKER)
    back = lambda u, v: 0.006 - 0.022 * (1 - (2 * u - 1) ** 2)
    _weave(Vector((-0.236, 0.207, 0.475)), Vector((0.472, 0, 0)), Vector((0, 0.108, 0.395)), back, 9, 7, WICKER)
    for x in (-0.2, -0.1, 0.0, 0.1, 0.2):
        ring(0.0145, 0.003, (x, -0.226, 0.415), WICKER, (0, pi / 2, 0), 10, 5)


def bar_stool():
    """Tamboret de barra: peu cromat, reposapeus i seient de vinil amb cèrcol."""
    turn([(0, 0), (0.205, 0), (0.210, 0.006), (0.206, 0.016), (0.150, 0.030), (0.060, 0.050), (0.036, 0.075), (0.031, 0.11), (0.031, 0.40), (0.024, 0.415), (0.024, 0.665), (0.050, 0.690), (0.052, 0.705), (0, 0.705)], C, segs=32, angle=50)
    ring(0.150, 0.0105, (0, 0, 0.300), C, a=36, b=10)
    for k in range(3):
        a = tau * k / 3 + 0.5
        pipe([(0.026 * cos(a), 0.026 * sin(a), 0.330), (0.095 * cos(a), 0.095 * sin(a), 0.325), (0.146 * cos(a), 0.146 * sin(a), 0.302)], 0.008, C, 0.04, 8, 4)
    cyl(0.037, 0.05, (0, 0, 0.330), C, segs=20, bevel=0.004)
    turn([(0, 0.700), (0.165, 0.700), (0.176, 0.706), (0.178, 0.716), (0.178, 0.744), (0.172, 0.750), (0, 0.750)], C, segs=36)
    for z in (0.720, 0.732):
        ring(0.178, 0.0028, (0, 0, z + 0.002), "MAT_FnRed", a=36, b=6)
    turn([(0, 0.742), (0.168, 0.742), (0.186, 0.756), (0.190, 0.772), (0.180, 0.792), (0.150, 0.803), (0.080, 0.800), (0.012, 0.790), (0, 0.789)], "MAT_FnVinylRust", segs=36, angle=80)
    turn([(0, 0), (0.011, 0), (0.008, 0.006), (0, 0.008)], "MAT_FnVinylRust", (0, 0, 0.788), segs=12)
    for k in range(6):
        a = tau * k / 6
        pipe([(0.012 * cos(a), 0.012 * sin(a), 0.7905), (0.08 * cos(a), 0.08 * sin(a), 0.8005), (0.150 * cos(a), 0.150 * sin(a), 0.8035), (0.184 * cos(a), 0.184 * sin(a), 0.788)], 0.0022, "MAT_FnVinylRust", 0.02, 5, 2)


def _bentwood():
    """Cadira de cafè de fusta corbada: respatller de dues voltes i seient de reixeta."""
    w = "MAT_RvEbony"
    turn([(0.150, 0.448), (0.196, 0.446), (0.206, 0.456), (0.206, 0.468), (0.196, 0.478), (0.162, 0.476), (0.152, 0.466)], w, segs=36, angle=60)
    turn([(0, 0.4600), (0.156, 0.4600), (0.156, 0.4665), (0, 0.4600)], "MAT_FnRush", segs=36)
    # Reixeta en diagonal sobre el seient
    for k in range(-5, 6):
        q = (0.152 ** 2 - (0.027 * k) ** 2) ** 0.5
        pipe([(-q, 0.027 * k, 0.4655), (q, 0.027 * k, 0.4655)], 0.0024, "MAT_FnRush", 0, 5, 1)
        pipe([(0.027 * k, -q, 0.4670), (0.027 * k, q, 0.4670)], 0.0024, "MAT_FnRush", 0, 5, 1)
    ring(0.156, 0.0045, (0, 0, 0.4745), w, a=32, b=6)
    # Potes de darrere i respatller: una sola peça corbada
    pipe([(-0.205, 0.235, 0.004), (-0.158, 0.165, 0.46), (-0.190, 0.235, 0.80), (-0.150, 0.265, 0.925), (0.150, 0.265, 0.925), (0.190, 0.235, 0.80), (0.158, 0.165, 0.46), (0.205, 0.235, 0.004)], 0.0150, w, 0.13, 12, 7)
    pipe([(-0.095, 0.172, 0.455), (-0.112, 0.225, 0.74), (-0.09, 0.246, 0.83), (0.09, 0.246, 0.83), (0.112, 0.225, 0.74), (0.095, 0.172, 0.455)], 0.0105, w, 0.11, 10, 7)
    for s in (-1, 1):
        pipe([(s * 0.135, -0.125, 0.452), (s * 0.165, -0.165, 0.30), (s * 0.190, -0.205, 0.004)], 0.0165, w, 0.10, 12, 4, taper=0.0125)
        cyl(0.017, 0.05, (s * 0.132, -0.122, 0.435), w, segs=12)
    ring(0.162, 0.0085, (0, 0.012, 0.222), w, a=36, b=8)
    for x, y in ((-0.168, -0.172), (0.168, -0.172), (-0.182, 0.202), (0.182, 0.202)):
        q = 0.160 / (x * x + (y - 0.012) ** 2) ** 0.5
        pipe([(x * q, 0.012 + (y - 0.012) * q, 0.222), (x * 1.03, y * 1.02, 0.222)], 0.005, S, 0, 6, 1)


def bentwood_chair():
    _bentwood()


def bentwood_fallen():
    """La mateixa cadira, tombada d'esquena a terra."""
    i = len(P)
    with group((0, -0.46, 0), (-pi / 2 + 0.0324, 0, 0)):
        _bentwood()
    low = min((o.matrix_world @ v.co).z for o in P[i:] for v in o.data.vertices)
    for o in P[i:]:
        o.matrix_world = Matrix.Translation((0, 0, -low)) @ o.matrix_world


def _canopy(mats, r=1.35, top=2.52, drop=0.46, n=8):
    """Vela de vuit falques amb caiguda entre barnilles i faldó ondulat."""
    for k in range(n):
        a0 = tau * k / n

        def fn(u, v, a0=a0):
            a = a0 + tau / n * u
            c = cos(pi / n) / cos((u - 0.5) * tau / n)
            q = 0.035 + (r - 0.035) * v
            belly = 0.055 * sin(pi * u) * v
            return q * c * cos(a), q * c * sin(a), top - drop * v ** 1.25 - belly
        sheet(fn, 8, 8, 0.0035, mats[k % len(mats)], 60)

        def hem(u, v, a0=a0):
            a = a0 + tau / n * u
            c = cos(pi / n) / cos((u - 0.5) * tau / n)
            q = r * c + 0.004 + 0.012 * v
            return q * cos(a), q * sin(a), top - drop - 0.055 * sin(pi * u) + 0.004 - v * (0.115 + 0.035 * abs(sin(pi * u * 3)))
        sheet(hem, 12, 2, 0.0035, mats[k % len(mats)], 60)


def _pole(z1):
    skin([oval(0.29, 0.29, 0.0, 28, 3), oval(0.295, 0.295, 0.012, 28, 3), oval(0.285, 0.285, 0.075, 28, 3), oval(0.05, 0.05, 0.092, 28, 2)], "MAT_RvConcrete")
    cyl(0.027, 0.30, (0, 0, 0.225), Z, segs=16)
    pipe([(0.02, 0, 0.30), (0.055, 0, 0.30)], 0.006, S, 0, 8, 1)
    box((0.006, 0.05, 0.018), (0.058, 0, 0.30), S, 0.002)
    cyl(0.0215, z1 - 0.10, (0, 0, (z1 + 0.10) / 2), OAK, segs=16)


def parasol_open():
    """Ombrel·la de terrassa oberta: vela a gallons, barnilles i base de ciment."""
    _pole(2.50)
    _canopy(("MAT_RvCanvasRed", "MAT_RvCanvasSand"))
    turn([(0, 0), (0.045, 0), (0.046, 0.012), (0.020, 0.030), (0.026, 0.055), (0.012, 0.085), (0, 0.090)], OAK, (0, 0, 2.512), segs=16)
    turn([(0.022, 0), (0.042, 0), (0.042, 0.05), (0.022, 0.05)], OAK, (0, 0, 2.415), segs=16)
    turn([(0.022, 0), (0.042, 0), (0.042, 0.06), (0.022, 0.06)], OAK, (0, 0, 1.86), segs=16)
    for k in range(8):
        a = tau * k / 8
        c, s = cos(a), sin(a)
        pts = [(q * c, q * s, 2.52 - 0.46 * (q / 1.35) ** 1.25 - 0.013) for q in (0.035, 0.35, 0.70, 1.05, 1.335)]
        pipe(pts, 0.006, OAK, 0.1, 6, 2)
        pipe([(0.036 * c, 0.036 * s, 1.89), pts[2]], 0.0055, OAK, 0, 6, 1)
    pipe([(0.022, 0, 1.62), (0.034, 0, 1.62)], 0.004, S, 0, 6, 1)


def parasol_shut():
    """La mateixa ombrel·la plegada i lligada amb una corda."""
    _pole(2.46)
    n = 48
    rows = [(1.02, 0.115), (1.05, 0.120), (1.20, 0.105), (1.42, 0.070), (1.50, 0.062), (1.60, 0.085), (1.90, 0.080), (2.25, 0.055), (2.44, 0.034), (2.50, 0.026)]
    rings = []
    for z, r in rows:
        rings.append([(r * (1 + 0.30 * cos(8 * a) * min(1, (2.5 - z) * 2.5) + 0.06 * sin(3 * a + z * 4)) * cos(a), r * (1 + 0.30 * cos(8 * a) * min(1, (2.5 - z) * 2.5)) * sin(a), z + (0.035 * cos(8 * a + 1) if z < 1.03 else 0))
                      for a in [tau * i / n for i in range(n)]])
    skin(rings, "MAT_RvCanvasSand", 60)
    for z in (1.488, 1.505):
        ring(0.070, 0.0055, (0, 0, z), "MAT_RvRope", a=24, b=6)
    pipe([(0.06, -0.035, 1.49), (0.085, -0.05, 1.40), (0.080, -0.055, 1.30)], 0.0045, "MAT_RvRope", 0.03, 6, 3)
    turn([(0, 0), (0.030, 0), (0.032, 0.012), (0.018, 0.030), (0.024, 0.055), (0.012, 0.085), (0, 0.090)], OAK, (0, 0, 2.49), segs=16)


# --- Jocs --------------------------------------------------------------------------

def _footballer(mat):
    """Jugador de fusta tornejada, de cap per avall fins als peus en falca."""
    skin([oval(0.010, 0.013, -0.082, 8, 3, 0.004), oval(0.012, 0.014, -0.066, 8, 3, 0.002), oval(0.007, 0.012, -0.050, 8, 3), oval(0.010, 0.015, -0.020, 8, 3), oval(0.012, 0.018, 0.012, 8, 3), oval(0.010, 0.020, 0.030, 8, 3), oval(0.005, 0.006, 0.036, 8)], mat, 50)
    ball(0.0105, (0, 0, 0.046), "MAT_FnPine", (1, 1, 1.15), 8)


def foosball():
    """Futbolí de bar: caixa de fusta, vuit barres amb jugadors, porteries i marcador."""
    lx, wy, z0, z1 = 1.40, 0.74, 0.62, 0.90
    for sx in (-1, 1):
        for sy in (-1, 1):
            x, y = sx * (lx / 2 - 0.055), sy * (wy / 2 - 0.055)
            skin([[(x + sx * 0.03 * (1 - t) + a, y + sy * 0.02 * (1 - t) + b, 0.03 + 0.63 * t) for a, b in rrect(0.052 + 0.035 * t, 0.052 + 0.035 * t, 0.008, 2)] for t in (0, 1)], W, 40)
            turn([(0, 0), (0.030, 0), (0.030, 0.015), (0.014, 0.034), (0, 0.034)], RUB, (x + sx * 0.03, y + sy * 0.02, 0), segs=14)
    for s in (-1, 1):
        box((lx, 0.030, z1 - z0), (0, s * (wy / 2 - 0.015), (z0 + z1) / 2), W, 0.004)
        box((0.030, wy - 0.062, z1 - z0 - 0.002), (s * (lx / 2 - 0.0155), 0, (z0 + z1) / 2), W, 0.004)
        box((lx + 0.016, 0.052, 0.020), (0, s * (wy / 2 - 0.020), z1 + 0.008), MAHO, 0.007, segs=3)
        box((0.052, wy - 0.10, 0.0185), (s * (lx / 2 - 0.020), 0, z1 + 0.007), MAHO, 0.006, segs=3)
        for sy in (-1, 1):
            box((0.006, 0.09, 0.05), (s * (lx / 2 + 0.002), sy * (wy / 2 - 0.045), z1 - 0.03), B, 0.002)
        # Porteria
        box((0.012, 0.20, 0.085), (s * (lx / 2 - 0.034), 0, z0 + 0.130), SHADOW, 0.0)
        for a, b in (((-0.108, 0.075), (-0.108, 0.185)), ((-0.108, 0.180), (0.108, 0.180)), ((0.108, 0.185), (0.108, 0.075))):
            bar((s * (lx / 2 - 0.040), a[0], z0 + a[1]), (s * (lx / 2 - 0.040), b[0], z0 + b[1]), 0.012, 0.016, PAPER, 0.002)
    box((lx - 0.052, wy - 0.052, 0.020), (0, 0, z0 + 0.0315), OAK, 0.0)
    box((lx - 0.0615, wy - 0.0615, 0.040), (0, 0, z0 + 0.056), "MAT_FnFeltGreen", 0.0)
    f = z0 + 0.0772
    for x in (0.0, -0.32, 0.32):
        box((0.008, wy - 0.066, 0.0015), (x, 0, f), PAPER, 0.0)
    ring(0.090, 0.004, (0, 0, f - 0.0024), PAPER, a=28, b=4)
    for s in (-1, 1):
        for a, b in (((s * 0.665, -0.18), (s * 0.52, -0.18)), ((s * 0.52, -0.184), (s * 0.52, 0.184)), ((s * 0.52, 0.18), (s * 0.665, 0.18))):
            c = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
            box((max(abs(a[0] - b[0]), 0.008), max(abs(a[1] - b[1]), 0.008), 0.0015), (*c, f), PAPER, 0.0)
    rods = [(1, 1), (2, 1), (3, 0), (5, 1), (5, 0), (3, 1), (2, 0), (1, 0)]
    rng = random.Random(12)
    zr = z1 - 0.052
    for i, (n, team) in enumerate(rods):
        x = -0.595 + 0.17 * i
        side = -1 if team else 1
        off = rng.uniform(-0.055, 0.055)
        pipe([(x, side * -0.46 + off, zr), (x, side * 0.50 + off, zr)], 0.0078, C, 0, 10, 1)
        for sy in (-1, 1):
            cyl(0.021, 0.012, (x, sy * (wy / 2 + 0.003), zr), BAK, (pi / 2, 0, 0), 14, 0.002)
        with group((x, side * 0.48 + off, zr), (-side * pi / 2, 0, 0)):
            turn([(0, 0), (0.012, 0), (0.017, 0.012), (0.015, 0.035), (0.017, 0.085), (0.013, 0.112), (0, 0.118)], BAK, segs=12)
        gap = min(0.19, (wy - 0.24) / max(1, n - 1)) if n > 1 else 0
        tilt = rng.uniform(-0.5, 0.5)
        for k in range(n):
            with group((x, (k - (n - 1) / 2) * gap + off * 0.8, zr), (0, tilt, 0)):
                with group((0, 0, 0), (0, 0, 0 if team else pi)):
                    _footballer("MAT_FnRed" if team else "MAT_FnBookBlue")
    ball(0.017, (0.12, -0.10, f + 0.0165), "MAT_FnCork", segs=12)
    # Marcador de boles i calaix de monedes
    for s in (-1, 1):
        x = s * (lx / 2 - 0.020)
        for sy in (-1, 1):
            cyl(0.006, 0.075, (x, sy * 0.15, z1 + 0.050), B, segs=8)
        pipe([(x, -0.155, z1 + 0.083), (x, 0.155, z1 + 0.083)], 0.003, B, 0, 6, 1)
        for k in range(9):
            y = -0.135 + 0.0215 * k + (0.075 if k > 3 + s else 0)
            ball(0.0115, (x, y, z1 + 0.083), "MAT_FnRed" if s < 0 else "MAT_FnBookBlue", segs=8)
    box((0.15, 0.012, 0.11), (0.20, -wy / 2 - 0.004, 0.735), S, 0.003)
    box((0.036, 0.024, 0.010), (0.17, -wy / 2 - 0.016, 0.765), S, 0.003)
    box((0.003, 0.002, 0.026), (0.23, -wy / 2 - 0.0112, 0.760), SHADOW, 0.0)
    cyl(0.008, 0.006, (0.23, -wy / 2 - 0.0115, 0.715), B, (pi / 2, 0, 0), 12)


def pinball():
    """Màquina del milió: moble inclinat, tauler il·lustrat, para-xocs i cap amb vidre."""
    w, l = 0.56, 1.30
    red = "MAT_RvPaintNavy"
    y0, y1 = -l / 2, l / 2
    # Costats del moble i fons (y, z)
    side = [(y0, 0.60), (y0, 0.86), (y1, 1.02), (y1, 0.62)]
    for s in (-1, 1):
        x = s * (w / 2 - 0.010)
        ex(side, x - 0.010, x + 0.010, red)
        pipe([(s * (w / 2 - 0.009), y0 - 0.004, 0.70), (s * (w / 2 - 0.009), y0 - 0.004, 0.872), (s * (w / 2 - 0.009), y1 - 0.02, 1.027)], 0.0145, C, 0.03, 10, 4)
        # Franja decorativa en ziga-zaga
        for k in range(5):
            bar((s * (w / 2 + 0.0005), y0 + 0.14 + 0.22 * k, 0.70 + 0.012 * k), (s * (w / 2 + 0.0005), y0 + 0.25 + 0.22 * k, 0.80 + 0.012 * k), 0.028, 0.004, "MAT_FnMustardPlastic", 0.0)
            bar((s * (w / 2 + 0.0010), y0 + 0.25 + 0.22 * k, 0.80 + 0.012 * k), (s * (w / 2 + 0.0010), y0 + 0.36 + 0.22 * k, 0.702 + 0.012 * k), 0.028, 0.004, "MAT_FnMustardPlastic", 0.0)
        for y, z in ((y0 + 0.055, 0.80), (y1 - 0.055, 0.86)):
            skin([[(s * (w / 2 + 0.006 + 0.030 * (1 - t)) + a, y + (0.018 if y > 0 else -0.018) * (1 - t) + b, 0.035 + (z - 0.035) * t) for a, b in rrect(0.030 + 0.014 * t, 0.030 + 0.020 * t, 0.006, 2)] for t in (0, 1)], C, 40)
            turn([(0, 0), (0.026, 0), (0.028, 0.008), (0.010, 0.018), (0.009, 0.040), (0, 0.040)], S, (s * (w / 2 + 0.036), y + (0.018 if y > 0 else -0.018), 0), segs=14)
    box((w - 0.044, 0.020, 0.255), (0, y0 + 0.010, 0.728), red, 0.002)
    box((w - 0.044, 0.020, 0.40), (0, y1 - 0.012, 0.82), red, 0.002)
    box((w - 0.044, l - 0.05, 0.014), (0, 0, 0.625), red, 0.0)
    # Frontal: porta de monedes, llançador, botons
    box((w + 0.004, 0.060, 0.022), (0, y0 + 0.010, 0.872), C, 0.008, (0.12, 0, 0), 3)
    box((0.21, 0.012, 0.17), (-0.05, y0 - 0.004, 0.725), S, 0.004)
    for x in (-0.095, -0.005):
        box((0.050, 0.010, 0.060), (x, y0 - 0.013, 0.765), BAK, 0.004)
        box((0.004, 0.002, 0.030), (x, y0 - 0.0185, 0.765), C, 0.0)
        box((0.044, 0.014, 0.036), (x, y0 - 0.012, 0.685), SHADOW, 0.003)
    cyl(0.017, 0.016, (0.195, y0 - 0.006, 0.80), C, (pi / 2, 0, 0), 16, 0.003)
    pipe([(0.195, y0, 0.80), (0.195, y0 - 0.055, 0.80)], 0.006, C, 0, 8, 1)
    turn([(0, 0), (0.010, 0), (0.017, 0.010), (0.017, 0.020), (0, 0.026)], BAK, (0.195, y0 - 0.050, 0.80), (pi / 2, 0, 0), 14)
    cyl(0.013, 0.012, (-0.215, y0 - 0.004, 0.80), "MAT_FnRed", (pi / 2, 0, 0), 14, 0.003)
    for s in (-1, 1):
        cyl(0.013, 0.014, (s * (w / 2 + 0.004), y0 + 0.13, 0.835), "MAT_FnRed", (0, pi / 2, 0), 14, 0.003)
    # Tauler dins un pla inclinat propi: x, distància, alçada
    slope = 0.123
    with group((0, y0 + 0.04, 0.795), (slope, 0, 0)):
        pl = l - 0.10
        art([(-0.258, 0, 0), (0.258, 0, 0), (0.258, pl, 0), (-0.258, pl, 0)], [(0, 0), (1, 0), (1, 1), (0, 1)], "MAT_RvTex_comerc_milio")
        at = lambda u, v: ((u / 512 - 0.5) * 0.516, (1 - v / 1024) * pl)
        for u, v in ((150, 210), (362, 210), (256, 350)):
            x, y = at(u, v)
            turn([(0, 0), (0.030, 0), (0.026, 0.008), (0.025, 0.030), (0.041, 0.034), (0.044, 0.042), (0.038, 0.050), (0, 0.054)], PAPER, (x, y, 0), segs=22)
            ring(0.031, 0.0035, (x, y, 0.014), C, a=20, b=6)
            cyl(0.015, 0.004, (x, y, 0.0545), "MAT_FnRed", segs=14)
        for i in range(4):
            box((0.020, 0.004, 0.026), (at(130 + 83 * i, 0)[0], at(0, 118)[1], 0.014), C, 0.001)
        for s in (-1, 1):
            # Aletes i carrils
            x, y = s * 0.095, 0.115
            skin([[(x + 0.012 * s, y + 0.012, zz), (x - s * 0.072, y - 0.026, zz), (x - s * 0.076, y - 0.036, zz), (x - s * 0.068, y - 0.040, zz), (x + 0.012 * s, y - 0.014, zz)] for zz in (0.004, 0.020)], "MAT_FnMustardPlastic", 40)
            cyl(0.008, 0.026, (x, y, 0.013), C, segs=10)
            pipe([(s * 0.205, 0.33, 0.010), (s * 0.205, 0.20, 0.010), (s * 0.110, 0.135, 0.010)], 0.004, C, 0.03, 6, 3)
            tri = [(s * 0.160, 0.36), (s * 0.160, 0.25), (s * 0.110, 0.215)]
            for a, b in zip(tri, tri[1:] + tri[:1]):
                pipe([(*a, 0.016), (*b, 0.016)], 0.0045, "MAT_FnRed", 0, 6, 1)
            for a in tri:
                cyl(0.006, 0.024, (*a, 0.012), PAPER, segs=8)
            for k in range(3):
                q = at(256 + s * 170, 440 + 40 * k)
                box((0.004, 0.026, 0.024), (s * 0.248, q[1], 0.016), "MAT_FnMustardPlastic", 0.001)
        box((0.004, 0.86, 0.022), (0.222, 0.47, 0.011), OAK, 0.001)
        ball(0.0125, (0.241, 0.06, 0.0135), C, segs=14)
        ball(0.0125, (-0.055, 0.52, 0.0135), C, segs=14)
        pipe([(-0.24, pl - 0.20, 0.012), (-0.24, pl - 0.035, 0.012), (0.24, pl - 0.035, 0.012), (0.24, pl - 0.20, 0.012)], 0.0035, C, 0.13, 6, 6)
        box((0.514, pl - 0.03, 0.004), (0, pl / 2, 0.070), CLEAR, 0.0)
    # Cap amb el vidre il·lustrat
    with group((0, y1 - 0.11, 1.00), (-0.05, 0, 0)):
        box((0.38, 0.16, 0.07), (0, 0.02, 0.02), red, 0.004)
        box((0.68, 0.17, 0.60), (0, 0.02, 0.34), red, 0.010)
        card(0.612, 0.51, (0, -0.0705, 0.345), "MAT_RvTexGlow_comerc_milio_cap")
        for s in (-1, 1):
            box((0.026, 0.020, 0.565), (s * 0.317, -0.069, 0.345), C, 0.006)
            box((0.608, 0.018, 0.026), (0, -0.069, 0.345 + s * 0.270), C, 0.006)
        for k in range(8):
            box((0.004, 0.20, 0.010), (0, 0.108, 0.20 + 0.035 * k), SHADOW, 0.0, (0, 0, pi / 2))


def dartboard():
    """Diana dins d'un armariet amb portes de pissarra, marcador a guix i dards."""
    box((0.52, 0.018, 0.54), (0, -0.010, 0), W, 0.003)
    box((0.488, 0.006, 0.508), (0, -0.0205, 0), "MAT_FnFeltGreen", 0.0)
    for s in (-1, 1):
        box((0.018, 0.075, 0.54), (s * 0.251, -0.0545, 0), W, 0.003)
        box((0.482, 0.074, 0.018), (0, -0.0545, s * 0.261), W, 0.003)
    cyl(0.2275, 0.034, (0, -0.040, 0), SHADOW, (pi / 2, 0, 0), 40, 0.004)
    n, r = 40, 0.226
    art([(r * cos(tau * i / n), -0.0585, r * sin(tau * i / n)) for i in range(n)], [(0.5 + 0.5 * cos(tau * i / n), 0.5 + 0.5 * sin(tau * i / n)) for i in range(n)], "MAT_RvTex_comerc_diana")
    ring(0.2275, 0.003, (0, -0.0575, 0), S, (pi / 2, 0, 0), 40, 6)
    for x, z, a, b in ((0.012, 0.022, 0.10, 0.06), (-0.030, 0.098, -0.08, 0.10), (0.085, -0.055, 0.12, -0.10)):
        with group((x, -0.052, z), (pi / 2 + b, 0, a)):
            turn([(0, 0), (0.0011, 0.0), (0.0014, 0.028), (0.0035, 0.032), (0.0042, 0.050), (0.0035, 0.078), (0.0022, 0.082), (0.0020, 0.118), (0, 0.118)], B, segs=8)
            for q in (0, pi / 2):
                with group((0, 0, 0.100), (0, 0, q)):
                    skin([[(-0.002, d, 0.0), (-0.017, d, 0.016), (-0.017, d, 0.034), (-0.004, d, 0.042), (0.004, d, 0.042), (0.017, d, 0.034), (0.017, d, 0.016), (0.002, d, 0.0)] for d in (-0.0004, 0.0004)], "MAT_FnRed", 30)
    for s, a in ((-1, 1.95), (1, 2.35)):
        with group((s * 0.259, -0.093, 0), (0, 0, s * a)):
            # La porta neix a la frontissa i va cap enfora, oberta
            k = -s
            for z in (-0.17, 0.17):
                cyl(0.005, 0.05, (0, 0, z), B, segs=8)
            box((0.256, 0.016, 0.54), (k * 0.132, 0.010, 0), W, 0.003)
            box((0.205, 0.004, 0.44), (k * 0.132, 0.0195, 0), "MAT_RvSlate", 0.0)
            for i in range(6):
                box((0.040 + 0.008 * (i * 5 % 3), 0.0008, 0.006), (k * 0.132 - 0.045, 0.0219, 0.17 - 0.055 * i), PAPER, 0.0, (0, 0.08 * (-1) ** i, 0))
                box((0.034 + 0.010 * (i * 3 % 2), 0.0008, 0.006), (k * 0.132 + 0.045, 0.0219, 0.165 - 0.052 * i), PAPER, 0.0, (0, 0.10 * (-1) ** (i + 1), 0))
            box((0.003, 0.0008, 0.38), (k * 0.132, 0.0219, 0), PAPER, 0.0)
            knob_x = k * 0.245
            cyl(0.007, 0.012, (knob_x, -0.002, 0), B, (pi / 2, 0, 0), 10, 0.002)


def _domino(x, y, z, a, m, n, up=False, rot=None):
    """Fitxa d'os amb la ratlla i els punts."""
    spots = {0: [], 1: [(0, 0)], 2: [(-1, -1), (1, 1)], 3: [(-1, -1), (0, 0), (1, 1)], 4: [(-1, -1), (1, 1), (-1, 1), (1, -1)], 5: [(-1, -1), (1, 1), (-1, 1), (1, -1), (0, 0)],
             6: [(-1, -1), (1, 1), (-1, 1), (1, -1), (-1, 0), (1, 0)]}
    with group((x, y, z), rot or (0, 0, a)):
        box((0.052, 0.026, 0.004), (0, 0, 0.002), "MAT_RvEbony", 0.001, segs=1)
        box((0.0512, 0.0252, 0.007), (0, 0, 0.0070), "MAT_RvIvory", 0.0018, segs=1)
        if not up:
            box((0.0012, 0.019, 0.0006), (0, 0, 0.0106), INK, 0.0)
            for s, k in ((-1, m), (1, n)):
                for p, q in spots[k]:
                    cyl(0.0021, 0.0008, (s * 0.0128 + p * 0.0065, q * 0.0070, 0.0106), INK, segs=5)


def domino_table():
    """Taula de bar amb una partida de dòmino a mig jugar."""
    box((0.80, 0.80, 0.024), (0, 0, 0.742), "MAT_FnMarble", 0.005, segs=3)
    sweep_pts = [(-0.405, -0.405), (0.405, -0.405), (0.405, 0.405), (-0.405, 0.405)]
    for a, b in zip(sweep_pts, sweep_pts[1:] + sweep_pts[:1]):
        bar((*a, 0.738), (*b, 0.738), 0.014, 0.040, W, 0.004)
    for s in (-1, 1):
        box((0.66, 0.022, 0.085), (0, s * 0.325, 0.686), W, 0.004)
        box((0.022, 0.628, 0.083), (s * 0.325, 0, 0.686), W, 0.004)
        for q in (-1, 1):
            skin([[(s * (0.335 + 0.030 * (1 - t)) + a, q * (0.335 + 0.030 * (1 - t)) + b, 0.728 * t) for a, b in rrect(0.030 + 0.022 * t, 0.030 + 0.022 * t, 0.007, 2)] for t in (0, 1)], W, 40)
            box((0.10, 0.012, 0.05), (s * 0.27, q * 0.27, 0.700), S, 0.002, (0, 0, -s * q * pi / 4))
    z = 0.754
    chain = [(6, 6), (6, 4), (4, 4), (4, 1), (1, 3), (3, 3), (3, 5), (5, 0)]
    x = -0.235
    for m, n in chain:
        d = m == n
        x += (0.014 if d else 0.027)
        _domino(x, 0.03, z, pi / 2 if d else 0.0, m, n)
        x += (0.014 if d else 0.027)
    for k, (m, n) in enumerate(((0, 2), (2, 5))):
        _domino(x + 0.0145, 0.045 + 0.0535 * k, z, pi / 2, m, n)
    # Mans dretes de dos jugadors i munt de robar
    for k in range(5):
        _domino(-0.09 + 0.029 * k, -0.27 + 0.003 * (k % 2), z + 0.026, 0, 0, 0, True, (pi / 2 + 0.05, pi / 2, 0.02 * k))
        _domino(-0.03 + 0.029 * k, 0.29, z + 0.026, 0, 0, 0, True, (pi / 2 - 0.05, pi / 2, pi + 0.02 * k))
    rng = random.Random(4)
    for k in range(6):
        _domino(0.24 + 0.058 * (k % 2) + rng.uniform(-0.003, 0.003), -0.20 + 0.042 * (k // 2), z, rng.uniform(-0.15, 0.15), 0, 0, True)
    tumbler(-0.28, -0.24, z, 0.028, 0.075)
    cyl(0.0225, 0.030, (-0.28, -0.24, z + 0.0275), "MAT_RvWine", segs=12)
    tumbler(0.29, 0.24, z, 0.028, 0.075)
    spirit(-0.27, 0.26, z, 0, GREEN)


def cigarette_machine():
    """Màquina de tabac dels setanta: moble de fusta, aparador de paquets i tiradors."""
    w, d, h = 0.78, 0.42, 1.52
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl(0.020, 0.09, (sx * (w / 2 - 0.06), sy * (d / 2 - 0.06), 0.045), S, segs=14)
    box((w - 0.004, d - 0.03, h - 0.085), (0, 0.012, 0.085 + (h - 0.085) / 2), W, 0.008)
    for s in (-1, 1):
        box((0.020, d + 0.004, h - 0.07), (s * (w / 2 - 0.004), 0, 0.075 + (h - 0.07) / 2), C, 0.008, segs=3)
    box((w - 0.03, 0.020, 0.16), (0, -d / 2 + 0.016, h - 0.10), "MAT_FnRed", 0.004)
    text("TABACO", 0.125, (0, -d / 2 + 0.0055, h - 0.10), PAPER, deep=0.003)
    box((w - 0.03, 0.020, 0.40), (0, -d / 2 + 0.014, 0.32), "MAT_RvPaintCream", 0.004)
    # Aparador: dues fileres de paquets darrere del vidre
    box((w - 0.05, 0.006, 0.40), (0, -d / 2 + 0.026, 1.10), PAPER, 0.0)
    cols = ("MAT_FnRed", "MAT_FnBookBlue", "MAT_FnMustardPlastic", "MAT_FnBookGreen")
    for r_ in range(2):
        z = 1.20 - 0.19 * r_
        box((w - 0.054, 0.030, 0.010), (0, -d / 2 + 0.012, z - 0.052), C, 0.002)
        for k in range(8):
            x = -0.312 + 0.0892 * k
            if (k, r_) in ((5, 0), (2, 1)):
                continue
            m = cols[(k + r_ * 3) % 4]
            box((0.056, 0.020, 0.088), (x, -d / 2 + 0.014, z - 0.0025), m, 0.002, segs=1)
            box((0.0575, 0.0215, 0.026), (x, -d / 2 + 0.0138, z + (0.0305 if k % 2 else -0.004)), PAPER, 0.0)
            if k % 3 == 0:
                cyl(0.013, 0.002, (x, -d / 2 + 0.0030, z + (0.002 if k % 2 else -0.030) - 0.0), C, (pi / 2, 0, 0), 12)
    box((w - 0.05, 0.004, 0.40), (0, -d / 2 - 0.004, 1.10), CLEAR, 0.0)
    for z in (0.895, 1.310):
        box((w - 0.03, 0.026, 0.020), (0, -d / 2 + 0.002, z), C, 0.005)
    # Tiradors, moneder i safata
    box((w - 0.03, 0.022, 0.35), (0, -d / 2 + 0.014, 0.705), BAK, 0.004)
    for r_ in range(2):
        for k in range(8):
            x, z = -0.312 + 0.0892 * k, 0.82 - 0.095 * r_
            out = 0.045 if (k, r_) == (5, 0) else 0.0
            pipe([(x, -d / 2 + 0.004, z), (x, -d / 2 - 0.018 - out, z)], 0.006, C, 0, 8, 1)
            turn([(0, 0), (0.014, 0), (0.021, 0.007), (0.020, 0.018), (0, 0.022)], C, (x, -d / 2 - 0.016 - out, z), (pi / 2, 0, 0), 12)
            box((0.044, 0.003, 0.014), (x, -d / 2 + 0.0022, z + 0.036), PAPER, 0.0)
    box((0.11, 0.014, 0.075), (0.27, -d / 2 - 0.001, 0.590), C, 0.004)
    box((0.004, 0.002, 0.034), (0.25, -d / 2 - 0.0085, 0.592), SHADOW, 0.0)
    cyl(0.011, 0.014, (0.295, -d / 2 - 0.012, 0.592), "MAT_FnRed", (pi / 2, 0, 0), 12, 0.002)
    box((0.44, 0.012, 0.105), (-0.05, -d / 2 + 0.0015, 0.42), SHADOW, 0.0)
    ex([(-d / 2 + 0.006, 0.352), (-d / 2 - 0.060, 0.372), (-d / 2 - 0.066, 0.412), (-d / 2 - 0.060, 0.412), (-d / 2 - 0.054, 0.378), (-d / 2 + 0.006, 0.360)], -0.28, 0.18, C)
    for x in (-0.279, 0.179):
        ex([(-d / 2 + 0.006, 0.353), (-d / 2 - 0.060, 0.373), (-d / 2 - 0.065, 0.411), (-d / 2 + 0.006, 0.470)], x - 0.003, x + 0.003, C)
    with group((-0.12, -d / 2 - 0.024, 0.384), (0.25, 0, 0.3)):
        box((0.056, 0.088, 0.020), (0, 0, 0), "MAT_FnRed", 0.002, segs=1)
    cyl(0.010, 0.006, (0.30, -d / 2 + 0.002, 0.25), C, (pi / 2, 0, 0), 12)
    for k in range(4):
        box((0.50, 0.010, 0.008), (0, d / 2 - 0.004, 0.30 + 0.03 * k), SHADOW, 0.0)


def menu_board():
    """Cavallet de carrer de dues cares amb el menú escrit a guix."""
    a = 0.20
    for s in (-1, 1):
        with group((0, s * 0.012, 1.116), (0, 0, 0 if s < 0 else pi)):
            with group((0, 0, 0), (-a, 0, 0)):
                for x in (-0.295, 0.295):
                    box((0.046, 0.024, 1.145), (x, 0, -0.565), OAK, 0.004)
                for z, h in ((-0.024, 0.046), (-0.905, 0.050)):
                    box((0.548, 0.022, h), (0, 0, z), OAK, 0.004)
                box((0.550, 0.010, 0.84), (0, 0.002, -0.463), "MAT_FnPine", 0.0)
                card(0.546, 0.834, (0, -0.0050, -0.464), "MAT_RvTex_comerc_menu")
                for x in (-0.295, 0.295):
                    for z in (-0.024, -0.905):
                        cyl(0.004, 0.003, (x, -0.0125, z), B, (pi / 2, 0, 0), 8)
                box((0.30, 0.040, 0.010), (0, -0.026, -0.878), OAK, 0.002)
                for k, m in enumerate((PAPER, "MAT_FnMustardPlastic")):
                    cyl(0.005, 0.055, (-0.05 + 0.09 * k, -0.034, -0.868), m, (0, pi / 2, 0.2 * k), 8)
    for x in (-0.20, 0.20):
        box((0.07, 0.045, 0.004), (x, 0, 1.1200), B, 0.001)
        cyl(0.006, 0.07, (x, 0, 1.125), B, (0, pi / 2, 0), 10)
    for x in (-0.295, 0.295):
        pipe([(x, -0.112, 0.52), (x, 0.0, 0.445), (x, 0.112, 0.52)], 0.0028, I, 0.08, 6, 5)


def pedestal_fan():
    """Ventilador de peu: gàbia de filferro, tres aspes amples i base pesant."""
    turn([(0, 0), (0.185, 0), (0.192, 0.010), (0.185, 0.028), (0.10, 0.045), (0.040, 0.060), (0.028, 0.090), (0, 0.095)], "MAT_FnEnamelGreen", segs=36, angle=50)
    cyl(0.0165, 0.62, (0, 0, 0.38), C, segs=16)
    turn([(0.012, 0), (0.026, 0), (0.028, 0.02), (0.026, 0.075), (0.012, 0.075)], BAK, (0, 0, 0.66), segs=16)
    cyl(0.0110, 0.42, (0, 0, 0.92), C, segs=14)
    knob(0.0, -0.022, 0.70, 0.014)
    with group((0, 0, 1.17), (-0.10, 0, 0.18)):
        box((0.036, 0.050, 0.075), (0, 0.055, -0.055), "MAT_FnEnamelGreen", 0.010, segs=3)
        turn([(0, -0.02), (0.050, -0.02), (0.060, 0.0), (0.066, 0.045), (0.062, 0.11), (0.040, 0.150), (0.012, 0.165), (0, 0.166)], "MAT_FnEnamelGreen", (0, 0, 0), (-pi / 2, 0, 0), 28, 60)
        for k in range(8):
            q = tau * k / 8
            box((0.006, 0.05, 0.004), (0.0655 * cos(q), 0.075, 0.0655 * sin(q)), SHADOW, 0.0, (0, -q + pi / 2, 0))
        cyl(0.004, 0.05, (0, 0.10, 0.075), C, segs=8)
        ball(0.011, (0, 0.10, 0.104), BAK, segs=10)
        # Aspes: fulles amples i torçades
        turn([(0, 0), (0.034, 0), (0.034, 0.030), (0.022, 0.048), (0, 0.052)], C, (0, -0.030, 0), (pi / 2, 0, 0), 20)
        for k in range(3):
            q = tau * k / 3 + 0.3

            def blade(u, v, q=q):
                r = 0.030 + 0.155 * v
                half = 0.030 + 0.075 * sin(pi * min(1, v * 0.62 + 0.10)) - 0.045 * max(0, v - 0.75) ** 1.2 * 3
                t = (u - 0.5) * 2 * half * (1 + 0.15 * v)
                x, z = r * cos(q) - t * sin(q), r * sin(q) + t * cos(q)
                return x, -0.048 + t * (0.42 - 0.16 * v), z
            sheet(blade, 8, 8, 0.0025, "MAT_RvPaintCream", 60)
        # Gàbia
        for y, r_ in ((-0.050, 0.2265),):
            ring(r_, 0.0060, (0, y, 0), C, (pi / 2, 0, 0), 44, 8)
        n = 36
        for k in range(n):
            q = tau * k / n
            c, s = cos(q), sin(q)
            pipe([(0.036 * c, -0.122, 0.036 * s), (0.150 * c, -0.115, 0.150 * s), (0.222 * c, -0.080, 0.222 * s), (0.226 * c, -0.050, 0.226 * s), (0.215 * c, -0.012, 0.215 * s), (0.055 * c, 0.006, 0.055 * s)], 0.0014, C, 0.05, 4, 2)
        for y, r_ in ((-0.116, 0.115), (-0.009, 0.150)):
            ring(r_, 0.0018, (0, y, 0), C, (pi / 2, 0, 0), 36, 5)
        cyl(0.040, 0.008, (0, -0.123, 0), "MAT_FnEnamelGreen", (pi / 2, 0, 0), 24, 0.003)
        cyl(0.026, 0.004, (0, -0.1275, 0), B, (pi / 2, 0, 0), 20, 0.001)
    pipe([(0, 0.15, 1.17), (0.02, 0.20, 1.05), (0.03, 0.10, 0.60), (0.05, 0.10, 0.25), (0.10, 0.22, 0.006), (0.26, 0.26, 0.006), (0.36, 0.16, 0.006)], 0.0040, RUB, 0.10, 6, 6)


def table_service():
    """Servei de taula: setrilleres, saler, tovalloner, escuradents i cendrer."""
    # Setrilleres en suport de filferro
    skin([oval(0.090, 0.050, 0.0, 28, 2.4, -0.10), oval(0.092, 0.052, 0.006, 28, 2.4, -0.10), oval(0.088, 0.048, 0.010, 28, 2.4, -0.10)], S)
    pipe([(-0.10, 0, 0.008), (-0.10, 0, 0.195), (-0.082, 0, 0.215), (-0.10, 0, 0.235), (-0.118, 0, 0.215), (-0.10, 0, 0.196)], 0.0032, S, 0.014, 8, 4)
    for s, m in ((-1, "MAT_RvWine"), (1, "MAT_FnFluid")):
        x = -0.10 + s * 0.046
        ring(0.034, 0.0022, (x, 0, 0.055), S, a=22, b=6)
        turn([(0, 0), (0.028, 0), (0.031, 0.006), (0.031, 0.050), (0.012, 0.095), (0.010, 0.118), (0.014, 0.128), (0.010, 0.128), (0.008, 0.116), (0.009, 0.095), (0.0285, 0.050), (0.0285, 0.008), (0, 0.006)], CLEAR, (x, 0, 0.0095), segs=18)
        turn([(0, 0), (0.0275, 0), (0.0275, 0.042), (0.020, 0.058), (0, 0.058)], m, (x, 0, 0.0170), segs=18)
        turn([(0, 0), (0.0075, 0), (0.009, 0.014), (0.012, 0.020), (0.010, 0.032), (0, 0.036)], CLEAR, (x, 0, 0.130), segs=12)
        pipe([(x + s * 0.010, 0, 0.128), (x + s * 0.030, 0, 0.118), (x + s * 0.030, 0, 0.070)], 0.003, CLEAR, 0.012, 6, 3)
    # Tovalloner de molla
    with group((0.055, 0.015, 0), (0, 0, -0.25)):
        box((0.120, 0.070, 0.006), (0, 0, 0.003), C, 0.002)
        for s in (-1, 1):
            skin([[(a, s * 0.026 + d, 0.060 + b) for a, b in rrect(0.112, 0.118, 0.022, 4)] for d in (-0.002, 0.002)], C, 40)
        for k in range(9):
            card(0.094, 0.100 + 0.006 * (k % 3), (0.001 * (k % 2), -0.019 + 0.0046 * k, 0.066), PAPER, rot=(0.02 * (k - 4), 0, 0))
        box((0.096, 0.038, 0.090), (0, 0, 0.052), PAPER, 0.0)
        text("GRACIAS", 0.018, (0, -0.0285, 0.065), "MAT_FnRed", deep=0.0004)
    # Saler i pebrer
    for x, y, m in ((0.150, -0.045, "MAT_FnSalt"), (0.150, 0.010, "MAT_FnStain")):
        turn([(0, 0), (0.017, 0), (0.019, 0.004), (0.016, 0.050), (0, 0.050)], CLEAR, (x, y, 0), segs=12)
        cyl(0.0155, 0.028, (x, y, 0.0185), m, segs=12)
        turn([(0, 0.049), (0.0175, 0.049), (0.0175, 0.058), (0.010, 0.068), (0, 0.070)], C, (x, y, 0), segs=14)
    # Escuradents i cendrer
    turn([(0, 0), (0.020, 0), (0.021, 0.004), (0.017, 0.030), (0.020, 0.048), (0.017, 0.048), (0.014, 0.030), (0, 0.008)], PORC, (-0.005, -0.075, 0), segs=16)
    rng = random.Random(1)
    for k in range(14):
        a, q = k * 2.4, 0.011 * (k / 14) ** 0.5
        pipe([(-0.005 + q * cos(a) * 0.5, -0.075 + q * sin(a) * 0.5, 0.010), (-0.005 + q * cos(a) * 1.3, -0.075 + q * sin(a) * 1.3, 0.062 + rng.uniform(0, 0.006))], 0.0009, "MAT_FnPine", 0, 4, 1)
    turn([(0, 0), (0.046, 0), (0.052, 0.006), (0.053, 0.024), (0.047, 0.024), (0.043, 0.009), (0, 0.007)], AMBER, (0.085, -0.105, 0), segs=24)
    for a, r_ in ((0.5, 0.008), (1.9, -0.012), (2.7, 0.015)):
        cyl(0.004, 0.022, (0.085 + r_, -0.105 + r_ * 0.6, 0.0125), "MAT_FnCork", (pi / 2, 0, a), 7)


ASSETS = {
    "RV_CafeTableMarble": (cafe_table, "Vetllador de marbre i ferro colat amb cafè servit", "terra", ["bar", "cafeteria", "hotel", "terrassa"]),
    "RV_TerraceTableFolding": (terrace_table, "Taula de terrassa plegable de llistons", "terra", ["bar", "terrassa", "pati", "platja"]),
    "RV_TerraceChairWoven": (terrace_chair, "Cadira de terrassa d'alumini i cinta trenada", "terra", ["bar", "terrassa", "platja"]),
    "RV_BarStoolChrome": (bar_stool, "Tamboret de barra cromat amb seient de vinil", "terra", ["bar", "cafeteria", "casino"]),
    "RV_BentwoodChair": (bentwood_chair, "Cadira de cafè de fusta corbada amb reixeta", "terra", ["bar", "cafeteria", "teatre"]),
    "RV_BentwoodChairFallen": (bentwood_fallen, "Cadira de cafè de fusta corbada, tombada", "terra", ["bar", "cafeteria", "teatre"]),
    "RV_TerraceParasolOpen": (parasol_open, "Ombrel·la de terrassa oberta amb base de ciment", "terra", ["terrassa", "platja", "pati", "carrer"]),
    "RV_TerraceParasolShut": (parasol_shut, "Ombrel·la de terrassa plegada i lligada", "terra", ["terrassa", "platja", "pati", "magatzem"]),
    "RV_Foosball": (foosball, "Futbolí de bar amb vuit barres", "terra", ["bar", "recreatius", "refugi"]),
    "RV_Pinball": (pinball, "Màquina del milió «Viaje Lunar» amb el cap il·luminat", "terra", ["bar", "recreatius", "fira"]),
    "RV_DartboardCabinet": (dartboard, "Diana en armariet amb portes de pissarra i dards (centre a z = 0)", "paret", ["bar", "recreatius", "refugi"]),
    "RV_DominoTable": (domino_table, "Taula de bar amb una partida de dòmino", "terra", ["bar", "casino", "refugi"]),
    "RV_CigaretteMachine": (cigarette_machine, "Màquina de tabac de tiradors", "terra", ["bar", "motel", "estació"]),
    "RV_MenuBoard": (menu_board, "Cavallet de carrer amb el menú a guix", "terra", ["bar", "carrer", "terrassa"]),
    "RV_PedestalFan": (pedestal_fan, "Ventilador de peu dels anys cinquanta", "terra", ["bar", "oficina", "hotel", "casa"]),
    "RV_TableServiceSet": (table_service, "Servei de taula: setrilleres, tovalloner, saler i cendrer", "sobretaula", ["bar", "cafeteria", "cuina"]),
}
