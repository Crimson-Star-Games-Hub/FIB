"""Seients de la sala d'estar i el rebedor: sofàs, butaques, balancí, cadires i banc."""
import random
from math import atan2, cos, pi, radians, sin, tau

from mathutils import Vector, noise

from furn_home import leg, rush_seat
from furn_lib import (ball, bar, box, cushion, cyl, group, knob, pipe, ring, sheet, turn)
from pilot_car import catmull
from res_sala_lib import (along, bend, blob, block, cabriole, cane, coil, face, fringe, granny, line, loop, oval, pad,
                          rolled_arm, side, skin, smooth2, studs, top, tube, wicker)

FAMILY = "mobiliari"
WAL, OAK, TEAK, BRASS, CHROME = "MAT_FnWalnut", "MAT_FnOak", "MAT_FnTeak", "MAT_FnBrass", "MAT_FnChrome"
CROCHET, BURNT, WICKER, FOAM = "MAT_FnCrochet", "MAT_RvWoodBurnt", "MAT_RvWicker", "MAT_FnFoam"


def pillow(loc, rot, size, mat, seed=0, piping=None):
    with group(loc, rot):
        cushion((size, size, 0.13), (0, 0, 0), mat, 0.75, r=0.055, wrinkle=0.006, n=8, seed=seed, piping=piping)


# --- Sofàs ----------------------------------------------------------------------

def sofa_corduroy():
    """Sofà baix dels setanta, tot de pana de canal ampla, sobre sòcol."""
    cord = "MAT_RvCordOrange"
    box((2.02, 0.74, 0.07), (0, 0.02, 0.035), "MAT_FnBakelite", 0.006)
    pad(lambda u, v: (-1.10 + 2.20 * u, -0.45 + 0.92 * v, 0.165), 14, 8, 0.21, cord, 9, seed=1)
    pad(lambda u, v: (-0.98 + 1.96 * u, 0.415 + 0.035 * v, 0.10 + 0.62 * v), 12, 8, 0.15, cord, 8, seed=2)
    for s in (-1, 1):
        pad(lambda u, v: (s * (1.015 + 0.02 * sin(pi * v)), -0.475 + 0.94 * u, 0.12 + 0.48 * v), 0, 9, 0.25, cord, 6, 9, seed=s + 4)
    for i in range(3):
        x0 = -0.90 + 0.60 * i
        dip = (0.018, 0.012, 0.050)[i]
        pad(lambda u, v: (x0 + 0.60 * u, -0.485 + 0.74 * v, 0.345 - dip * sin(pi * u) * sin(pi * min(1, v * 1.15)) + 0.012 * (1 - v)),
            0, 9, 0.19, cord, 7, 8, seed=i + 7)
        lean = (0.0, 0.0, -0.05)[i]
        pad(lambda u, v: (x0 + 0.60 * u + lean * v, 0.215 + 0.13 * v, 0.415 + 0.41 * v), 0, 8, 0.19, cord, 5, 8,
            lambda u, v: 0.80 + 0.45 * sin(pi * min(1, v * 1.3 + 0.05)), seed=i + 11)
    pillow((-0.66, 0.03, 0.60), (1.12, 0.12, 0.30), 0.40, "MAT_FnMustard", 3)
    # Diari doblegat, oblidat al seient
    with group((0.02, -0.18, 0.438), (0.02, 0, 0.35)):
        for k in range(3):
            sheet(lambda u, v: ((u - 0.5) * 0.30, (v - 0.5) * 0.21, 0.004 * k + 0.006 * sin(pi * u) + 0.002), 6, 3, 0.002, "MAT_FnPaperOld")


def sofa_corner():
    """Sofà en L entapissat de tweed, amb botons, peus de trineu i un mocador de ganxet."""
    fab = "MAT_RvTweedBrown"
    cx, cy = 0.0, 0.0
    # Estructura: dos trams que fan racó a la dreta del darrere
    pad(lambda u, v: (-1.25 + 2.49 * u, 0.14 + 0.85 * v, 0.225), 18, 8, 0.15, fab, 10, seed=1)
    pad(lambda u, v: (0.41 + 0.835 * u, -0.995 + 1.16 * v, 0.2245), 8, 12, 0.147, fab, 10, seed=2)
    for x0, x1, y in ((-1.10, 0.30, 0.24), (-1.10, 1.10, 0.88)):
        pipe([(x0, y, 0.17), (x0, y, 0.012), (x1, y, 0.012), (x1, y, 0.17)], 0.011, CHROME, 0.05, 10, 4)
    for x in (0.55, 1.12):
        pipe([(x, -0.90, 0.17), (x, -0.90, 0.012), (x, 0.02, 0.012), (x, 0.02, 0.17)], 0.011, CHROME, 0.05, 10, 4)
    for i, (x0, x1, y0, y1, dip) in enumerate(((-1.085, -0.345, 0.115, 0.80, 0.02), (-0.340, 0.400, 0.115, 0.80, 0.045), (0.405, 1.085, 0.115, 0.80, 0.0), (0.405, 1.085, -1.015, 0.110, 0.03))):
        block(x0, x1, y0, y1, 0.375, 0.165, fab, 10, 0, dip, i + 3)

    def tuft(u, v):
        return 1.0 - 0.55 * max(0.0, 1 - ((u - 0.5) ** 2 * 60 + (v - 0.55) ** 2 * 60)) + 0.10 * sin(pi * v)
    for i, (x0, x1) in enumerate(((-1.085, -0.345), (-0.34, 0.40), (0.405, 1.06))):
        pad(lambda u, v: (x0 + (x1 - x0) * u, 0.815 + 0.10 * v, 0.40 + 0.42 * v), 12, 11, 0.19, fab, 6, 0, tuft, seed=i + 9)
        ball(0.013, ((x0 + x1) / 2, 0.830, 0.632), fab, (1, 0.5, 1), 8)
    for i, (y0, y1) in enumerate(((-0.99, -0.29), (-0.285, 0.70))):
        pad(lambda u, v: (1.09 + 0.085 * v, y1 + (y0 - y1) * u, 0.40 + 0.42 * v), 12, 11, 0.185, fab, 6, 0, tuft, seed=i + 14)
        ball(0.013, (1.105 - 0.028, (y0 + y1) / 2, 0.632), fab, (0.5, 1, 1), 8)
    pad(lambda u, v: (-1.165, 0.13 + 0.85 * u, 0.20 + 0.38 * v), 10, 8, 0.17, fab, 6, seed=20)
    pillow((-0.86, 0.60, 0.60), (1.10, 0.1, 0.35), 0.42, "MAT_RvVelvetBlue", 1, "MAT_RvVelvetBlue")
    pillow((0.92, 0.55, 0.61), (1.05, 0.0, -0.75), 0.42, "MAT_FnMustard", 2)
    # Tapet de ganxet damunt del racó
    path = along([(0.60, 0.70), (0.72, 0.775), (0.83, 0.855), (0.93, 0.915), (1.02, 0.86), (1.035, 0.70)])
    sheet(lambda u, v: (-0.22 + 0.42 * u, path(v)[0] - (0.012 if v < 0.4 else 0), path(v)[1] + 0.006 * sin(u * 17)), 14, 14, 0.004, CROCHET)


def _horseshoe(t, rx, ry, cy, p=2.6, over=0.0):
    """Punt de la planta en ferradura: t 0..1 de davant a l'esquerra a davant a la dreta."""
    a = pi * (1.0 + over) - (pi * (1 + 2 * over)) * t
    c, s = cos(a), sin(a)
    return rx * abs(c) ** (2 / p) * (1 if c >= 0 else -1), cy + ry * abs(s) ** (2 / p) * (1 if s >= 0 else -1)


def sofa_wicker():
    """Sofà de vímet de dues places: respatller en ferradura, vora de corda i coixins de lona."""
    def wall(u, v):
        x, y = _horseshoe(u, 0.70, 0.62, -0.24)
        h = 0.56 + 0.30 * sin(pi * u) ** 1.6
        flare = 0.10 * max(0.0, v - 0.45) ** 1.3
        return x * (1 + flare * 1.1), y + flare * 0.9 * max(0.0, sin(pi * u)), 0.10 + (h - 0.10) * v
    wicker(wall, 72, 16)
    rim = [Vector(wall(i / 40, 1.0)) for i in range(41)]
    tube(rim, 0.026, WICKER, 10)
    for k in range(2):
        tube([q + Vector((0, 0, 0.012)) + Vector((cos(i * 1.1 + k * pi), 0, sin(i * 1.1 + k * pi))) * 0.024 for i, q in enumerate(rim)], 0.007, "MAT_FnRush", 5)
    for v in (0.0, 0.42):
        tube([Vector(wall(i / 40, v)) for i in range(41)], 0.014, WICKER, 8)
    # Faldó del davant amb arcs
    wicker(lambda u, v: (-0.70 + 1.40 * u, -0.245 - 0.075 * sin(pi * u), 0.355 - (0.13 + 0.05 * abs(cos(pi * 2 * u))) * (1 - v)), 40, 6)
    tube([(-0.70 + 1.40 * i / 24, -0.245 - 0.075 * sin(pi * i / 24), 0.360) for i in range(25)], 0.019, WICKER, 10)
    top([(-0.68, -0.24)] + [(-0.68 + 1.36 * i / 12, -0.24 - 0.07 * sin(pi * i / 12)) for i in range(1, 12)] + [(0.68, -0.24)]
        + [(0.985 * x, 0.985 * (y + 0.24) - 0.24) for x, y in (_horseshoe(1 - i / 24, 0.69, 0.61, -0.24) for i in range(1, 24))], 0.315, 0.345, WICKER, 0.0)
    for x, y in ((-0.70, -0.24), (0.70, -0.24), (-0.60, 0.22), (0.60, 0.22), (0.0, 0.375), (0.0, -0.30)):
        pipe([(x, y, 0.0), (x, y, 0.36)], 0.020, "MAT_FnRush", 0, 10, 1)
        for z in (0.03, 0.045, 0.060):
            ring(0.021, 0.006, (x, y, z), WICKER, a=12, b=5)
    for s in (-1, 1):
        block(min(s * 0.005, s * 0.615), max(s * 0.005, s * 0.615), -0.30, 0.24, 0.395, 0.115, "MAT_RvCanvasOlive", 9, 0, 0.018, s + 5, 5.0)
    pillow((-0.36, 0.16, 0.62), (1.18, 0.05, 0.22), 0.42, "MAT_RvCanvasOlive", 4, CROCHET)
    pillow((0.32, 0.14, 0.60), (1.05, -0.12, -0.25), 0.40, "MAT_FnTicking", 6, "MAT_RvCanvasRed")


def armchair_peacock():
    """Butaca de vímet de respatller rodó, amb raigs, anelles i base de rellotge de sorra."""
    def back(r, a):
        x = 0.50 * r * cos(a)
        z = 0.98 + 0.56 * r * sin(a)
        return Vector((x, 0.265 + 0.20 * (z - 0.42) + 0.10 * max(0.0, 1 - r) ** 0.5 - 0.14 * abs(x) ** 1.5, z))
    lo = -pi / 2
    arc = [lo + (pi - 2 * lo) * i / 42 for i in range(43)]
    for i in range(42):
        tube([back(0.30 + 0.70 * k / 5, arc[i]) for k in range(6)], 0.0042, WICKER, 5)
    for r, w in ((0.30, 0.010), (0.55, 0.006), (0.80, 0.008), (1.0, 0.016)):
        tube([back(r, a) for a in arc], w, "MAT_FnRush" if r in (0.55,) else WICKER, 7)
    wicker(lambda u, v: back(0.02 + 0.27 * v, lo + (pi - 2 * lo) * u), 32, 6)
    wicker(lambda u, v: back(0.81 + 0.18 * v, lo + (pi - 2 * lo) * u), 64, 4)
    # Vora d'ones
    tube([back(1.03 + 0.030 * abs(sin(i * pi / 6)), lo + (pi - 2 * lo) * i / 108) for i in range(109)], 0.0075, WICKER, 5)
    # Braços que baixen del respatller fins al davant del seient
    for s in (-1, 1):
        a = back(1.0, 0.05 if s > 0 else pi - 0.05)
        path = [a, (s * 0.53, 0.20, 0.80), (s * 0.475, -0.05, 0.67), (s * 0.37, -0.20, 0.56), (s * 0.275, -0.255, 0.445)]
        bend(path, 0.021, WICKER, 6, 9)
        path = catmull([Vector(q) for q in path], 8)
        for k in range(7):
            b = 0.95 - 1.55 * k / 6
            tube([path[3 + 4 * k], (s * 0.375 * cos(b), -0.02 + 0.335 * sin(b), 0.445)], 0.0045, WICKER, 5)
    # Seient i base
    blob(lambda a, v: (0.385 * cos(a) * (1 - 0.05 * abs(2 * v - 1) ** 4), -0.02 + 0.35 * sin(a) * (1 - 0.05 * abs(2 * v - 1) ** 4), 0.415 + 0.045 * v), 28, 4, WICKER)
    wicker(lambda u, v: ((0.215 + 0.135 * abs(2 * v - 1) ** 1.7) * cos(tau * u), -0.02 + (0.205 + 0.125 * abs(2 * v - 1) ** 1.7) * sin(tau * u), 0.02 + 0.40 * v), 56, 14)
    for z, r in ((0.018, 0.352), (0.215, 0.222), (0.414, 0.355)):
        loop([(r * cos(tau * i / 16), -0.02 + r * 0.945 * sin(tau * i / 16), z) for i in range(16)], 0.015, WICKER, 2, 7)
    with group((0, -0.03, 0.495)):
        blob(lambda a, v: (0.335 * cos(a) * (1 - abs(2 * v - 1) ** 3 * 0.45), 0.30 * sin(a) * (1 - abs(2 * v - 1) ** 3 * 0.45), 0.045 * (2 * v - 1) - 0.012 * v), 24, 8, "MAT_RvCanvasRed")


def sofa_crochet():
    """Sofà clàssic de braços de volta, serrell fins a terra i manta de quadres de ganxet."""
    fab, trim = "MAT_FnVelvetGreen", "MAT_FnDrape"
    pad(lambda u, v: (-0.86 + 1.72 * u, -0.40 + 0.80 * v, 0.235), 18, 8, 0.23, fab, 10, seed=1)
    pad(lambda u, v: (-0.86 + 1.72 * u, 0.27 + 0.14 * v, 0.20 + v * (0.62 + 0.07 * sin(pi * u) ** 1.4)), 22, 12, 0.20, fab, 6,
        mod=lambda u, v: 1 - 0.30 * max(0, 1 - 30 * ((u * 5 % 1 - 0.5) ** 2 + ((v - 0.66) * 3) ** 2)), seed=2)
    for s in (-1, 1):
        rolled_arm(s, s * 0.875, -0.415, 0.36, 0.12, 0.66, 0.10, fab, trim, WAL)
        leg(s * 0.80, -0.36, 0.13, 0.030, 0.018, (0, 0), WAL, None)
        leg(s * 0.80, 0.34, 0.13, 0.028, 0.018, (0, 0), WAL, None)
    for i in range(3):
        x0 = -0.80 + 0.533 * i
        block(x0, x0 + 0.532, -0.435, 0.22, 0.405, 0.16, fab, 9, 0, (0.045, 0.015, 0.01)[i], i + 4, 6.0)
    fringe([(-0.93, -0.405, 0.155), (0.93, -0.405, 0.155)], 0.135, trim, 0.020)
    for s in (-1, 1):
        fringe([(s * 0.948, -0.39, 0.155), (s * 0.948, 0.36, 0.155)], 0.135, trim, 0.024)
        tube([(s * 0.950, -0.41, 0.160), (s * 0.950, 0.36, 0.160)], 0.008, trim, 6)
    tube([(-0.95, -0.412, 0.160), (0.95, -0.412, 0.160)], 0.008, trim, 6)
    path = along([(0.545, 0.42), (0.535, 0.70), (0.500, 0.905), (0.40, 0.965), (0.285, 0.90), (0.205, 0.70), (0.120, 0.515), (-0.05, 0.488), (-0.28, 0.492), (-0.455, 0.465), (-0.485, 0.36), (-0.478, 0.245)])

    def fall(u, v):
        y, z = path(v)
        x = -0.34 + 0.86 * u + 0.05 * (v - 0.5)
        n = noise.noise(Vector((u * 3.3, v * 5, 1.5)))
        return x, y - (0.012 * abs(sin(u * 9 + 1)) if v > 0.85 or v < 0.2 else 0), z + 0.012 * n + (0.020 * (0.5 - u) * v * 2 if v > 0.88 else 0)
    granny(fall, 7, 12, ("MAT_RvCanvasRed", "MAT_FnMustard", "MAT_RvCanvasBlue", "MAT_RvCordOlive", "MAT_RvCanvasOrange"), CROCHET, True)
    fringe([fall(i / 20, 1.0) for i in range(21)], 0.06, CROCHET, 0.028, 0.0035)
    pillow((-0.62, 0.09, 0.63), (1.15, 0.05, 0.35), 0.38, "MAT_FnVelvetRed", 8, trim)


def sofa_burnt():
    """Sofà cremat: bastidor carbonitzat, molles a l'aire i restes d'entapissat."""
    rng = random.Random(12)
    char = "MAT_RvVelvetBlack"
    for s in (-1, 1):
        for y in (-0.36, 0.34):
            box((0.055, 0.055, 0.60 if y < 0 else 0.84), (s * 0.94, y, 0.30 if y < 0 else 0.42), BURNT, 0.008, (0.05 if y > 0 else 0, 0, 0))
        box((0.040, 0.72, 0.075), (s * 0.94, -0.01, 0.30), BURNT, 0.006)
    for y in (-0.36, 0.32):
        box((1.86, 0.040, 0.095), (0, y, 0.265), BURNT, 0.006, (0, 0.006, 0))
    box((0.050, 0.74, 0.035), (-0.94, -0.01, 0.615), BURNT, 0.008)
    # El braç dret ha cedit
    box((0.050, 0.60, 0.035), (0.905, -0.05, 0.475), BURNT, 0.008, (-0.42, 0.1, 0.10))
    box((1.30, 0.036, 0.070), (-0.31, 0.385, 0.835), BURNT, 0.006, (0.05, 0.010, 0))
    box((0.42, 0.034, 0.060), (0.745, 0.375, 0.735), BURNT, 0.006, (0.05, 0.42, 0))
    for x in (-0.62, -0.30, 0.02, 0.34, 0.64):
        box((0.045, 0.026, 0.56 if x < 0.3 else 0.44), (x, 0.355, 0.56 if x < 0.3 else 0.50), BURNT, 0.004, (0.05, rng.uniform(-0.02, 0.02), 0))
    for x in (-0.60, 0.0, 0.60):
        box((0.040, 0.66, 0.055), (x, -0.02, 0.245), BURNT, 0.004)
    for i in range(12):
        box((0.040, 0.66, 0.004), (-0.86 + 0.157 * i, -0.02, 0.288 - 0.012 * (i % 2)), "MAT_FnStain", 0.0, (0, 0, rng.uniform(-0.02, 0.02)))
    # Molles: unes de peu, altres tortes
    for i in range(8):
        for j in range(3):
            x, y = -0.40 + 0.165 * i, -0.26 + 0.235 * j
            if x > 0.83:
                continue
            dx, dy, h = rng.uniform(-0.035, 0.035), rng.uniform(-0.03, 0.03), rng.uniform(0.10, 0.19)
            if rng.random() < 0.2:
                dx, dy = rng.uniform(-0.10, 0.10), rng.uniform(-0.05, 0.05)
            coil((x, y, 0.288), (x + dx, y + dy, 0.288 + h), 0.055, 4, 0.0026, "MAT_FnRust", 0.62, 8, 4)
    for i in range(3):
        for k in range(2):
            coil((-0.10 + 0.26 * i, 0.330, 0.50 + 0.17 * k), (-0.10 + 0.26 * i + rng.uniform(-.03, .03), 0.235, 0.49 + 0.17 * k), 0.050, 3, 0.0024, "MAT_FnRust", 0.7, 9, 4)

    def burn(edge):
        return lambda u, v: max(0.05, min(1.0, (edge - u + 0.16 * noise.noise(Vector((u * 5, v * 6, 3)))) * 5))
    # Extrem esquerre: encara hi queda escuma i tela
    pad(lambda u, v: (-0.915 + 0.62 * u, -0.40 + 0.62 * v + 0.02 * sin(u * 9), 0.405 - 0.09 * u ** 2), 14, 10, 0.17, char, 6, mod=burn(0.78), wrinkle=0.020, seed=3)
    pad(lambda u, v: (-0.90 + 0.40 * u, -0.30 + 0.45 * v, 0.452 - 0.12 * u ** 2), 12, 9, 0.12, FOAM, 4, mod=burn(0.70), wrinkle=0.024, seed=6)
    pad(lambda u, v: (-0.915 + 0.80 * u, 0.275 + 0.09 * v - 0.01 * u, 0.36 + (0.52 - 0.22 * u) * v), 14, 10, 0.15, char, 6, mod=burn(0.84), wrinkle=0.022, seed=8)
    pad(lambda u, v: (-0.955, -0.37 + 0.60 * u, 0.33 + 0.33 * v), 10, 8, 0.10, "MAT_FnVelvetRed", 6, mod=burn(0.80), wrinkle=0.014, seed=9)
    # Parracs que pengen
    for x0, w, z0, h, y in ((0.12, 0.22, 0.82, 0.30, 0.355), (0.50, 0.16, 0.30, 0.20, -0.388), (-0.25, 0.30, 0.31, 0.24, -0.390)):
        sheet(lambda u, v: (x0 + w * u + 0.02 * sin(v * 5), y - 0.012 * sin(u * 11 + v * 3) - 0.010, z0 - h * v * (0.55 + 0.45 * abs(sin(u * 7 + x0 * 9)))), 9, 7, 0.004, char)
    # Cendra a sota
    blob(lambda a, v: ((0.80 * cos(a) + 0.06 * sin(3 * a)) * (1 - v ** 1.5) ** 0.7, (0.38 * sin(a) + 0.04 * cos(5 * a)) * (1 - v ** 1.5) ** 0.7, 0.045 * v + 0.012 * v * (1 - v) * sin(a * 7)), 26, 5, "MAT_RvAsh")
    for i in range(9):
        a = rng.uniform(0, tau)
        box((rng.uniform(0.06, 0.16), 0.030, 0.022), (0.62 * cos(a), 0.30 * sin(a), 0.035), BURNT, 0.004, (rng.uniform(-.2, .2), rng.uniform(-.2, .2), rng.uniform(0, 3)))


# --- Butaques -------------------------------------------------------------------

def armchair_wing():
    """Butaca orellera de cuir amb capitoné, tatxes i potes corbades."""
    lea = "MAT_RvLeatherOxblood"
    for s in (-1, 1):
        cabriole(s * 0.29, -0.30, 0.245, s * 0.045, -0.055, WAL, 0.034)
        bend([(s * 0.27, 0.30, 0.24, 0.026), (s * 0.275, 0.33, 0.12, 0.021), (s * 0.28, 0.375, 0.0, 0.016)], 0, WAL, 3, 8)
    pad(lambda u, v: (-0.335 + 0.67 * u, -0.335 + 0.665 * v, 0.285), 12, 10, 0.165, lea, 9, seed=1)
    block(-0.265, 0.265, -0.355, 0.235, 0.415, 0.145, lea, 12, 0, 0.022, 2, 6.0)
    rows = [(u, v) for k, v in enumerate((0.42, 0.56, 0.70, 0.84)) for u in ((0.25, 0.5, 0.75) if k % 2 == 0 else (0.14, 0.38, 0.62, 0.86))]

    def capitone(u, v):
        d = min((u - a) ** 2 * 1.0 + (v - b) ** 2 * 2.4 for a, b in rows)
        return 1.0 - 0.42 * max(0.0, 1 - d * 160)

    def back(u, v):
        return -0.30 + 0.60 * u, 0.262 + 0.155 * v - 0.015 * sin(pi * v), 0.34 + (0.76 + 0.035 * sin(pi * u)) * v
    pad(back, 22, 22, 0.17, lea, 6, 0, capitone, 0.002, 3)
    studs([Vector(back(u, v)) + Vector((0, -0.052, 0.008)) for u, v in rows], (0, -1, 0.2), 0.012, lea, 0.6)
    for s in (-1, 1):
        # Orella: neix al respatller i s'avança cap al davant amb la vora corbada
        def wing(u, v):
            h = 0.56 + (0.52 + 0.02 * sin(pi * u)) * v
            depth = 0.285 * (0.62 + 0.52 * sin(pi * min(1.0, 0.18 + v * 0.86))) * u
            y0 = 0.365 + 0.12 * (h - 0.56)
            return s * (0.288 + 0.055 * sin(pi * u * 0.7) + 0.02 * v), y0 - depth, h - 0.05 * u * u * v
        pad(wing, 10, 14, 0.105, lea, 4, seed=s + 5)
        rolled_arm(s, s * 0.305, -0.325, 0.30, 0.235, 0.640, 0.066, lea, BRASS)
        studs(line((s * 0.373, -0.30, 0.232), (s * 0.373, 0.31, 0.232), 17), (s, 0, 0), 0.0085, BRASS)
    studs(line((-0.33, -0.337, 0.232), (0.33, -0.337, 0.232), 20), (0, -1, 0), 0.0085, BRASS)
    pillow((0.03, 0.10, 0.60), (1.22, 0.1, 0.12), 0.36, "MAT_FnVelvetGold", 7, "MAT_FnVelvetGold")


def armchair_wood():
    """Butaca dels seixanta: braços de pala de teca, barrots al darrere i coixins de pana."""
    cord = "MAT_RvCordOlive"
    for s in (-1, 1):
        x = s * 0.325
        bend([(x, -0.345, 0.0, 0.013), (x, -0.315, 0.28, 0.020), (x, -0.290, 0.535, 0.017)], 0, TEAK, 4, 10)
        bend([(x * 0.98, 0.42, 0.0, 0.013), (x * 0.98, 0.33, 0.27, 0.021), (x * 0.95, 0.365, 0.56, 0.019), (x * 0.90, 0.475, 0.86, 0.014)], 0, TEAK, 4, 10)
        side(smooth2([(-0.33, 0.245), (0.0, 0.225), (0.33, 0.200), (0.33, 0.245), (0.0, 0.280), (-0.33, 0.310)], 1), 0.024, x, TEAK, 0.005)
        # Pala del braç
        pts = smooth2([(-0.415, 0.0), (-0.385, 0.052), (-0.20, 0.060), (0.05, 0.036), (0.36, 0.020), (0.395, 0.0), (0.36, -0.020), (0.05, -0.026), (-0.20, -0.030), (-0.385, -0.034)], 4, True)
        with group((x, 0, 0.553), (radians(-4), 0, 0)):
            top([(s * b, a) for a, b in pts], -0.013, 0.013, TEAK, 0.008)
    for y, z in ((-0.315, 0.262), (0.330, 0.205)):
        pipe([(-0.325, y, z), (0.325, y, z)], 0.017, TEAK, 0, 10, 1)
    for k in range(7):
        t = k / 6
        pipe([(-0.312, -0.28 + 0.56 * t, 0.262 - 0.05 * t), (0.312, -0.28 + 0.56 * t, 0.262 - 0.05 * t)], 0.0045, "MAT_FnRubber", 0, 6, 1)
    bend([(-0.295, 0.478, 0.845), (-0.15, 0.498, 0.862), (0.15, 0.498, 0.862), (0.295, 0.478, 0.845)], 0.017, TEAK, 4, 10)
    for k in range(8):
        x = -0.245 + 0.07 * k
        pipe([(x, 0.338, 0.225), (x, 0.375, 0.56), (x, 0.488, 0.852)], 0.0065, TEAK, 0.1, 7, 2)
    pad(lambda u, v: (-0.295 + 0.59 * u, -0.355 + 0.62 * v, 0.345 - 0.055 * v - 0.020 * sin(pi * u) * sin(pi * v)), 12, 10, 0.13, cord, 7, seed=1)
    pad(lambda u, v: (-0.290 + 0.58 * u, 0.262 + 0.150 * v + 0.02 * v * v, 0.370 + 0.50 * v), 12, 12, 0.13, cord, 7, mod=lambda u, v: 0.85 + 0.25 * sin(pi * v), seed=2)
    for u in (0.3, 0.7):
        ball(0.011, (-0.29 + 0.58 * u, 0.288, 0.645), cord, (1, 0.5, 1), 8)


def rocking_chair():
    """Balancí de fusta corbada al vapor, amb volutes i reixeta."""
    w = "MAT_RvEbony"
    for s in (-1, 1):
        x = s * 0.255
        # Patí que puja pel davant i es cargola en el braç
        bend([(x, -0.41, 0.310), (x, -0.335, 0.345), (x, -0.36, 0.44), (x, -0.47, 0.455), (x, -0.545, 0.33), (x, -0.50, 0.175), (x, -0.32, 0.062), (x, -0.05, 0.016), (x, 0.25, 0.024), (x, 0.52, 0.090),
              (x, 0.68, 0.185), (x, 0.715, 0.270), (x, 0.655, 0.335), (x, 0.46, 0.355), (x, 0.25, 0.395), (x, 0.02, 0.43), (x, -0.26, 0.425)], 0.0160, w, 5, 10)
        # Muntant del respatller i volta del braç
        bend([(x, -0.20, 0.035), (x, -0.02, 0.20), (x, 0.145, 0.41), (x * 0.96, 0.215, 0.62), (x * 0.93, 0.32, 0.90), (x * 0.90, 0.445, 1.12)], 0.0165, w, 5, 10)
        bend([(x, 0.225, 0.655), (x * 1.09, 0.06, 0.705), (x * 1.16, -0.16, 0.685), (x * 1.14, -0.32, 0.60), (x * 1.05, -0.345, 0.49), (x, -0.24, 0.435)], 0.0145, w, 6, 10)
        loop([(x, 0.02 + 0.085 * cos(tau * i / 10), 0.215 + 0.095 * sin(tau * i / 10)) for i in range(10)], 0.011, w, 3, 8)
    for y, z in ((0.60, 0.137), (-0.36, 0.080), (0.44, 0.338)):
        pipe([(-0.255, y, z), (0.255, y, z)], 0.012, w, 0, 10, 1)
    # Seient: marc arrodonit amb reixeta
    q = oval(0.245, 0.235, 28, 4.0, 0, -0.045)
    loop([(x, y, 0.440 + 0.05 * (-(y + 0.045)) * 0.9) for x, y in q], 0.019, w, 1, 9)
    cane(lambda u, v: (-0.235 + 0.47 * u, -0.27 + 0.45 * v, 0.441 - 0.045 * (v - 0.5) - 0.018 * sin(pi * u) * sin(pi * v)), 15, 14, inside=lambda u, v: abs(2 * u - 1) ** 4 + abs(2 * v - 1) ** 4 < 1.02)

    def back(u, v):
        return (-0.222 + 0.444 * u), 0.190 + 0.255 * v + 0.012 * v * v + 0.03 * sin(pi * u), 0.545 + 0.58 * v
    cane(back, 14, 18)
    for v in (0.0, 1.0):
        bend([Vector(back(u, v)) + (Vector((0, 0, 0.055 * sin(pi * u))) if v else Vector((0, 0, 0))) for u in (0, 0.25, 0.5, 0.75, 1.0)], 0.015, w, 4, 9)
    cane(lambda u, v: Vector(back(u, 1.0)) + Vector((0, 0.003, 0.055 * sin(pi * u) * v)), 14, 2)
    pad(lambda u, v: (-0.19 + 0.38 * u, -0.235 + 0.37 * v, 0.472 - 0.04 * (v - 0.5)), 10, 10, 0.055, "MAT_FnCheck", 4, wrinkle=0.005, seed=4)


# --- Seients petits ----------------------------------------------------------------

def pouf():
    """Puf marroquí de cuir: gallons cosits, estrella daurada i caiguda d'un costat."""
    lea, n = "MAT_FnVinylTan", 12

    def body(a, v):
        z = 0.5 - 0.5 * cos(pi * v)
        r = 0.275 * (sin(pi * (0.10 + 0.885 * v)) ** 0.42)
        r *= 1 - 0.055 * abs(cos(a * n / 2)) ** 9
        sag = 0.022 * cos(a - 0.6) * z * r / 0.275
        return r * cos(a) * (1.0 + 0.05 * (1 - z)), r * sin(a), max(0.0, 0.345 * z - sag * z - 0.035 * z ** 6)
    blob(body, 96, 16, lea)
    for i in range(n):
        a = tau * (i + 0.0) / n
        tube([Vector(body(a, v)) + Vector((cos(a), sin(a), 0.4)) * 0.0015 for v in (0.16, 0.28, 0.4, 0.52, 0.64, 0.76, 0.88, 0.96)], 0.0032, "MAT_RvSilkGold", 5)
    blob(lambda a, v: (0.086 * cos(a) * (1 - 0.25 * v ** 3), 0.086 * sin(a) * (1 - 0.25 * v ** 3), 0.296 + 0.020 * v - 0.007 * cos(a - 0.6)), 24, 4, "MAT_RvLeatherCream")
    cells = []
    for i in range(12):
        a = tau * i / 12
        b = [(0.115, a - 0.17), (0.190, a), (0.115, a + 0.17), (0.090, a)]
        cells.append((lambda u, v, b=b: _star(body, b, u, v), 3, 3))
    skin(cells, "MAT_RvSilkGold")


def _star(body, b, u, v):
    p = [Vector((r * cos(a), r * sin(a), 0)) for r, a in b]
    q = (p[3] * (1 - u) + p[2] * u) * (1 - v) + (p[0] * (1 - u) + p[1] * u) * v
    a = atan2(q.y, q.x)
    lo, hi = 0.5, 1.0
    for _ in range(18):
        m = (lo + hi) / 2
        s = Vector(body(a, m))
        lo, hi = (m, hi) if Vector((s.x, s.y)).length > q.length else (lo, m)
    return Vector((q.x, q.y, Vector(body(a, (lo + hi) / 2)).z + 0.0035))


def _post(x, y, h, mat, r=0.017, knob_=True):
    prof = [(0, 0), (r * 0.75, 0), (r, 0.05), (r * 0.9, h * 0.30), (r * 1.15, h * 0.42), (r, h * 0.55), (r * 0.9, h * 0.9)]
    prof += [(r * 0.55, h * 0.925), (r * 1.15, h * 0.955), (r * 0.8, h * 0.985), (0, h)] if knob_ else [(r * 0.6, h), (0, h)]
    turn(prof, mat, (x, y, 0), segs=12)


def chair_painted(low=False):
    """Cadira de boga pintada amb flors; o la baixa de cosir, de fusta crua."""
    paint = OAK if low else "MAT_RvWoodGreen"
    zs, h = (0.300, 0.83) if low else (0.445, 1.02)
    w = 0.185 if low else 0.180
    for s in (-1, 1):
        with group((s * w, 0.165, 0), (-0.085, 0, 0)):
            _post(0, 0, h, paint)
        _post(s * 0.205, -0.19, zs + 0.012, paint, 0.018, False)
        for z in ((0.12, 0.21) if low else (0.17, 0.30)):
            turn([(0, 0), (0.007, 0), (0.012, 0.17), (0.007, 0.36), (0, 0.36)], paint, (s * 0.206, -0.19, z), (-pi / 2, 0, s * 0.055), segs=8)
    for z in ((0.10, 0.19) if low else (0.14, 0.25, 0.34)):
        turn([(0, 0), (0.007, 0), (0.013, 0.205), (0.007, 0.41), (0, 0.41)], paint, (-0.205, -0.19, z), (0, pi / 2, 0), segs=8)
    pipe([(-w, 0.18, zs * 0.55), (w, 0.18, zs * 0.55)], 0.009, paint, 0, 8, 1)
    rush_seat(zs, 0.425, 0.375, 0.375, -0.010)
    petals = {"MAT_RvFlowerRed": [], "MAT_RvFlowerYellow": [], "MAT_RvFlowerWhite": []}
    for i in range(3 if low else 4):
        z = zs + (0.13 if low else 0.115) + 0.128 * i
        y = 0.165 + 0.085 * z
        hh = 0.050 + (0.018 if i == (2 if low else 3) else 0)
        sheet(lambda u, v: ((u - 0.5) * 2 * w * 0.96, y + 0.022 * sin(pi * u), z + (v - 0.5) * hh * (0.62 + 0.55 * sin(pi * u) ** 0.8) + 0.004 * cos(u * 6 * pi)), 16, 4, 0.010, paint, 40)
        if low:
            continue
        for q, m in ((-0.075, "MAT_RvFlowerWhite"), (0, "MAT_RvFlowerRed"), (0.075, "MAT_RvFlowerWhite")):
            yy = y + 0.022 * cos(q / w * pi / 2) - 0.0055
            for k in range(5):
                a = tau * k / 5 + i
                petals[m].append((q + 0.0095 * cos(a), yy, z + 0.0095 * sin(a)))
            petals["MAT_RvFlowerYellow"].append((q, yy - 0.003, z))
    for m, pts in petals.items():
        if pts:
            studs(pts, (0, -1, 0), 0.0075 if "Yellow" not in m else 0.005, m, 0.35)
    if low:
        # Coixí lligat i mitja a mig fer
        block(-0.165, 0.165, -0.16, 0.14, zs + 0.032, 0.060, "MAT_FnTicking", 9, 0, 0.012, 3, 4.0)
        sheet(lambda u, v: (0.02 + 0.13 * u + 0.012 * sin(v * 6), -0.05 - 0.17 * v, zs + 0.074 - (0.09 * max(0, v - 0.62) / 0.38) + 0.007 * sin(u * 8 + v * 5)), 8, 10, 0.006, "MAT_RvCanvasRed")
        for a in (0.45, -0.30):
            tube([(0.0, -0.08, zs + 0.092), (0.24 * cos(a), -0.08 + 0.24 * sin(a), zs + 0.086)], 0.0022, CHROME, 6)


def chair_folding():
    """Cadira plegable de terrassa: tisores i llistons de fusta."""
    w, m = "MAT_RvWoodBlue", "MAT_FnIron"
    for s in (-1, 1):
        # Muntant llarg (peu davanter a respatller) i curt (peu del darrere a seient)
        bar((s * 0.205, -0.235, 0.012), (s * 0.205, 0.235, 0.845), 0.020, 0.036, w)
        bar((s * 0.178, 0.255, 0.012), (s * 0.178, -0.195, 0.442), 0.020, 0.034, w)
        cyl(0.007, 0.064, (s * 0.192, -0.0633, 0.316), m, (0, pi / 2, 0), 10)
        turn([(0, 0), (0.013, 0), (0.011, 0.005), (0, 0.006)], m, (s * 0.2145, -0.0633, 0.316), (0, s * pi / 2, 0), 12)
        bar((s * 0.1545, -0.215, 0.436), (s * 0.1545, 0.165, 0.420), 0.018, 0.028, w)
        pipe([(s * 0.198, -0.010, 0.395), (s * 0.172, 0.015, 0.395), (s * 0.166, 0.03, 0.418)], 0.0035, m, 0.02, 6, 2)
    for k in range(7):
        if k == 5:
            continue
        t = k / 6
        box((0.385 if k else 0.40, 0.047, 0.013), (0.0, -0.212 + 0.372 * t, 0.4585 - 0.016 * t), w, 0.004, (0.02, 0, 0.004 * (k % 3 - 1)))
    # Un llistó del seient s'ha deixat anar d'una punta
    box((0.385, 0.047, 0.013), (0.02, 0.098, 0.432), w, 0.004, (0.05, 0.13, 0.03))
    for z, h in ((0.655, 0.042), (0.725, 0.042), (0.800, 0.062)):
        y = -0.235 + 0.470 * (z - 0.012) / 0.833
        sheet(lambda u, v: ((u - 0.5) * 0.40, y - 0.022 + 0.016 * sin(pi * u) + (v - 0.5) * h * 0.55, z + (v - 0.5) * h), 10, 2, 0.012, w, 40)
    for y, z in ((-0.150, 0.163), (0.165, 0.098)):
        pipe([(-0.20 if y < 0 else -0.175, y, z), (0.20 if y < 0 else 0.175, y, z)], 0.009, w, 0, 8, 1)


def stool():
    """Tamboret de tres potes amb seient gastat i un dels travessers nou."""
    turn([(0, 0.440), (0.145, 0.440), (0.163, 0.450), (0.165, 0.468), (0.152, 0.482), (0.10, 0.476), (0, 0.470)], OAK, segs=36)
    for i in range(3):
        a = tau * i / 3 + pi / 6
        d = Vector((cos(a), sin(a), 0))
        bend([tuple(d * 0.095 + Vector((0, 0, 0.445))) + (0.015,), tuple(d * 0.130 + Vector((0, 0, 0.30))) + (0.021,), tuple(d * 0.165 + Vector((0, 0, 0.15))) + (0.016,), tuple(d * 0.200) + (0.012,)], 0, OAK, 3, 12)
        b = tau * (i + 1) / 3 + pi / 6
        e = Vector((cos(b), sin(b), 0))
        z = 0.17 + 0.045 * i
        k = 0.200 - 0.070 * z / 0.445 * 1.5
        bend([tuple(d * k + Vector((0, 0, z))) + (0.007,), tuple((d + e) * k / 2 + Vector((0, 0, z))) + (0.0105,), tuple(e * k + Vector((0, 0, z))) + (0.007,)], 0, "MAT_FnPine" if i == 1 else OAK, 3, 8)
    for i in range(3):
        a = tau * i / 3 + pi / 6
        cyl(0.011, 0.003, (0.095 * cos(a), 0.095 * sin(a), 0.4775), WAL, segs=10)


def hall_bench():
    """Banc-arca castellà de rebedor: respatller de balustres, quarterons i tatxes de ferro."""
    w, iron = WAL, "MAT_FnIron"
    for s in (-1, 1):
        x = s * 0.62
        box((0.065, 0.065, 0.74), (x, -0.205, 0.37), w, 0.006)
        box((0.065, 0.065, 1.16), (x, 0.205, 0.58), w, 0.006)
        turn([(0, 0), (0.028, 0), (0.016, 0.012), (0.032, 0.040), (0.018, 0.066), (0, 0.075)], w, (x, 0.205, 1.158), segs=16)
        side(smooth2([(-0.275, 0.752), (-0.265, 0.785), (-0.10, 0.760), (0.10, 0.765), (0.185, 0.80), (0.185, 0.755), (0.05, 0.728), (-0.20, 0.735)], 3, True), 0.070, x, w, 0.006)
        box((0.028, 0.36, 0.30), (x, 0, 0.255), w, 0.004)
        for k in range(3):
            turn([(0, 0), (0.012, 0), (0.017, 0.05), (0.010, 0.10), (0.019, 0.15), (0.010, 0.20), (0.017, 0.26), (0, 0.29)], w, (x, -0.10 + 0.10 * k, 0.455), segs=10)
        box((0.050, 0.36, 0.045), (x, 0, 0.445), w, 0.005)
    # Arca
    box((1.18, 0.026, 0.33), (0, -0.196, 0.255), w, 0.003)
    box((1.18, 0.020, 0.33), (0, 0.196, 0.255), w, 0.003)
    box((1.18, 0.38, 0.018), (0, 0, 0.110), w, 0.002)
    box((1.20, 0.040, 0.040), (0, -0.205, 0.105), w, 0.006)
    for i in range(4):
        x = -0.435 + 0.29 * i
        box((0.225, 0.020, 0.225), (x, -0.212, 0.262), w, 0.008)
        with group((x, -0.224, 0.262), (0, pi / 4, 0)):
            box((0.110, 0.022, 0.110), (0, 0, 0), w, 0.009)
        studs([(x + a * 0.094, -0.2225, 0.262 + b * 0.094) for a in (-1, 1) for b in (-1, 1)], (0, -1, 0), 0.010, iron)
    # Tapa-seient, un dit oberta
    with group((0, 0.205, 0.430), (-0.035, 0, 0)):
        box((1.165, 0.435, 0.026), (0, -0.215, 0.012), w, 0.007, segs=3)
    turn([(0, 0), (0.030, 0), (0.028, 0.004), (0, 0.005)], iron, (0, -0.212, 0.392), (pi / 2, 0, 0), 16)
    ring(0.022, 0.0045, (0, -0.226, 0.372), iron, (pi / 2 - 0.15, 0, 0), 18, 6)
    # Respatller
    box((1.20, 0.040, 0.055), (0, 0.205, 0.570), w, 0.006)
    crest = [(-0.60, 0.985), (-0.60, 1.06), (-0.42, 1.075), (-0.28, 1.13), (-0.12, 1.15), (0.0, 1.205), (0.12, 1.15), (0.28, 1.13), (0.42, 1.075), (0.60, 1.06), (0.60, 0.985)]
    face(crest[:1] + smooth2(crest[1:-1], 4) + crest[-1:], 0.036, 0.205, w, 0.005)
    for k in range(9):
        a = pi * k / 8
        bar((0.022 * cos(a), 0.182, 1.055 + 0.022 * sin(a)), (0.072 * cos(a), 0.182, 1.055 + 0.072 * sin(a)), 0.013, 0.014, w, 0.004)
    for k in range(11):
        turn([(0, 0), (0.011, 0), (0.020, 0.06), (0.010, 0.13), (0.016, 0.155), (0.010, 0.18), (0.021, 0.25), (0.012, 0.33), (0.013, 0.40), (0, 0.41)], w, (-0.50 + 0.10 * k, 0.205, 0.588), segs=10)
    # Boina i guants oblidats
    turn([(0, 0), (0.075, 0.002), (0.118, 0.022), (0.105, 0.042), (0.05, 0.050), (0.004, 0.050), (0.004, 0.062), (0, 0.063)], "MAT_RvVelvetBlack", (0.36, -0.03, 0.463), (0.03, 0.04, 0), 24, smooth=2)
    for i, a in enumerate((0.3, 0.9)):
        with group((0.12 + 0.05 * i, -0.06, 0.466 + 0.014 * i), (0, 0, a)):
            pad(lambda u, v: (-0.04 + 0.08 * u, -0.07 + 0.13 * v, 0.006), 6, 6, 0.018, "MAT_FnLeather", 4, seed=i)
            for f in range(4):
                bend([(-0.030 + 0.020 * f, 0.045, 0.006, 0.0095), (-0.032 + 0.021 * f, 0.085, 0.009, 0.0090), (-0.034 + 0.022 * f, 0.118 - 0.006 * abs(f - 1.5), 0.005, 0.005)], 0, "MAT_FnLeather", 2, 7)


CASA = ["casa", "sala", "saló"]
ASSETS = {
    "RV_SofaCorduroy": (sofa_corduroy, "Sofà baix de tres places de pana ampla dels setanta", "terra", CASA + ["pis"]),
    "RV_SofaCorner": (sofa_corner, "Sofà cantoner entapissat amb coixins i tapet de ganxet", "terra", CASA + ["pis"]),
    "RV_SofaWicker": (sofa_wicker, "Sofà de vímet de dues places amb coixins de lona", "terra", CASA + ["porxo", "pati", "platja"]),
    "RV_SofaCrochet": (sofa_crochet, "Sofà clàssic de vellut amb serrell i manta de quadres de ganxet", "terra", CASA),
    "RV_SofaBurnt": (sofa_burnt, "Sofà cremat amb el bastidor i les molles a la vista", "terra", ["ruïna", "casa", "carrer", "incendi"]),
    "RV_ArmchairWing": (armchair_wing, "Butaca orellera de cuir amb capitoné i tatxes", "terra", CASA + ["despatx"]),
    "RV_ArmchairWood": (armchair_wood, "Butaca de braços de teca i coixins de pana", "terra", CASA + ["despatx", "sala d'espera"]),
    "RV_ArmchairPeacock": (armchair_peacock, "Butaca de vímet de gran respatller rodó", "terra", CASA + ["porxo", "motel"]),
    "RV_RockingChair": (rocking_chair, "Balancí de fusta corbada i reixeta", "terra", CASA + ["porxo", "dormitori"]),
    "RV_PoufLeather": (pouf, "Puf marroquí de cuir cosit amb estrella daurada", "terra", CASA),
    "RV_ChairPainted": (chair_painted, "Cadira de boga pintada amb flors", "terra", ["casa", "cuina", "pati", "taverna"]),
    "RV_ChairSewingLow": (lambda: chair_painted(True), "Cadira baixa de cosir amb coixí i mitja a mig fer", "terra", ["casa", "sala", "dormitori"]),
    "RV_ChairFolding": (chair_folding, "Cadira plegable de llistons blaus", "terra", ["casa", "terrassa", "festa", "platja"]),
    "RV_StoolThreeLeg": (stool, "Tamboret rodó de tres potes", "terra", ["casa", "cuina", "taller", "corral"]),
    "RV_HallBench": (hall_bench, "Banc-arca castellà de rebedor amb boina i guants", "terra", ["casa", "rebedor", "ajuntament", "església"]),
}
