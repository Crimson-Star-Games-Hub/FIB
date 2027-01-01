"""La clau de designació orbital: la peça que tothom persegueix.

Un bloc quadrat d'alumini fresat, d'aviònica militar: nansa plegable, tapa
collada amb vuit cargols, finestra de quars amb el ressonador a dins, dos
connectors i una pinta de contactes daurats a la vora que va a l'antena. Cap llum: sense el
relé, és morta. Vegeu `furn_pickups.py`.
"""
from math import cos, pi, sin, tau

import furn_lib as F
from furn_lib import box, cyl, group, pipe, ring, turn
from furn_pickups import BLACK, BRASS, COPPER, STEEL
from furn_plant import X90

CASE = "MAT_Gunmetal"
SIDE = 0.150
BASE_H = 0.040
LID_H = 0.012


def orbital_key():
    half = SIDE / 2
    box((SIDE, SIDE, BASE_H), (0, 0, BASE_H / 2), CASE, 0.006)
    # Aletes de refrigeració als dos costats, encastades al cos.
    for s in (-1, 1):
        for k in range(5):
            box((0.007, SIDE - 0.034, 0.0032), (s * (half + 0.0020), 0, 0.0085 + 0.0058 * k), CASE, 0.0008)
    # Junta i tapa, cada una a la seva cota.
    box((SIDE - 0.010, SIDE - 0.010, 0.006), (0, 0, BASE_H + 0.0015), BLACK, 0.002)
    lid = BASE_H + 0.004
    box((SIDE - 0.004, SIDE - 0.004, LID_H), (0, 0, lid + LID_H / 2), STEEL, 0.004)
    top = lid + LID_H
    for x in (-1, 0, 1):
        for y in (-1, 0, 1):
            if x or y:
                at = (x * (half - 0.0125), y * (half - 0.0125))
                cyl(0.0048, 0.0036, (*at, top + 0.0006), BLACK, segs=18)
                cyl(0.0024, 0.0036, (*at, top + 0.0012), STEEL, segs=6)
    # Finestra de quars amb el ressonador: bobina de coure i pont de llautó.
    with group((0, 0.012, top)):
        turn([(0.0300, -0.002), (0.0395, -0.002), (0.0395, 0.0045), (0.0370, 0.0068), (0.0325, 0.0068), (0.0300, 0.0045)], BRASS, segs=48, angle=30.0)
        cyl(0.0304, 0.0030, (0, 0, -0.0002), BLACK, segs=48)
        for r in (0.0085, 0.0135, 0.0185, 0.0235):
            ring(r, 0.0016, (0, 0, 0.0021), COPPER, a=40, b=8)
        box((0.050, 0.0052, 0.0022), (0, 0, 0.0042), BRASS, 0.0006)
        cyl(0.0052, 0.0050, (0, 0, 0.0036), STEEL, segs=6)
        for k in range(12):
            a = tau * k / 12 + 0.13
            cyl(0.0013, 0.0020, (0.0348 * cos(a), 0.0348 * sin(a), 0.0072), BLACK, segs=10)
    # Pinta de contactes a la vora del davant, sobre la seva placa.
    with group((0, -half, 0.020)):
        box((0.104, 0.014, 0.0050), (0, -0.0050, 0), "MAT_FnBakelite", 0.0008)
        for k in range(17):
            box((0.0034, 0.0110, 0.0012), (-0.048 + 0.006 * k, -0.0062, 0.0028), BRASS, 0.0003)
    # Dos connectors roscats al darrere, un amb el tap encadenat.
    for x, plug in ((-0.034, False), (0.034, True)):
        with group((x, half, 0.020), X90):
            turn([(0, 0.002), (0.0135, 0.002), (0.0135, -0.006), (0.0105, -0.0066), (0.0105, -0.0150), (0.0082, -0.0158), (0.0082, -0.0060), (0, -0.0060)], BRASS, segs=28, angle=30.0)
            for k in range(6):
                a = tau * k / 6
                cyl(0.0011, 0.0070, (0.0045 * cos(a), 0.0045 * sin(a), -0.0090), COPPER, segs=8)
            if plug:
                turn([(0, -0.0192), (0.0112, -0.0192), (0.0124, -0.0180), (0.0124, -0.0088), (0.0100, -0.0088), (0, -0.0120)], BLACK, segs=28, angle=30.0)
    pipe([(0.046, half + 0.012, 0.022), (0.060, half + 0.015, 0.012), (0.062, half + 0.004, 0.010), (0.062, half - 0.004, 0.012)], 0.0012, STEEL, 0.008, 6)
    # Nansa abatuda sobre la tapa, amb les dues orelles.
    y = -half + 0.0270
    for s in (-1, 1):
        box((0.0070, 0.0130, 0.0100), (s * 0.0440, y, top + 0.0040), CASE, 0.0012)
        cyl(0.0030, 0.0100, (s * 0.0440, y, top + 0.0052), STEEL, (0, pi / 2, 0), 12)
    pipe([(-0.0395, y, top + 0.0052), (-0.0395, y - 0.0190, top + 0.0062), (0.0395, y - 0.0190, top + 0.0062), (0.0395, y, top + 0.0052)], 0.0028, BLACK, 0.006, 10)
    F.settle(0.0005)


ASSETS = {"PK_OrbitalKey": orbital_key}
