"""Equipament del clavegueram d'El Raso (`clavegueram_brutalist/CV_*`).

Terra: base a z = 0. Paret: l'esquena a y = 0, davant cap a -Y. Sostre: z = 0 a
dalt i la peça baixa. Les mides són les del kit antic: altres escenes en fan ús.
"""
import random
from math import cos, pi, radians, sin, tau

from mathutils import Vector, noise

import furn_lib as F
import mansion_builder_lib as L
from furn_bones import BONE, long_bone
from furn_camp import chain
from furn_home_small import hammer, spanner, toolbox
from furn_lib import add, ball, bar, box, cushion, cyl, group, label, loft, pipe, ring, sheet, turn
from furn_plant import (BLK, BRS, CRM, GRN, GRY, IRON, PAPER, PINE, RED, RST, RUB, STL, X90, Y90, YEL, ZNC, bolts, gauge, handwheel, motor, rods)
from furn_storage import crate_body
from pilot_props import chunk

RAW, DRK, WOOD, INK, SHD = "MAT_ConcreteRaw", "MAT_ConcreteDark", "MAT_FnPine", "MAT_FnInk", "MAT_FnShadow"
SLIME = "MAT_Slime"


def solid(rings, mat, angle=30.0):
    o = loft(rings, "Cos", mat)
    L._shade(o, angle)
    return add(o)


def flange(loc, r, mat=IRON, rot=(0, 0, 0), t=0.020, n=8, two=True):
    """Parella de brides amb els seus cargols; `r` és el radi del tub."""
    with group(loc, rot):
        for s in ((-1, 1) if two else (1,)):
            turn([(r * 0.8, s * 0.002), (r + 0.040, s * 0.002), (r + 0.040, s * t), (r + 0.008, s * t), (r + 0.004, s * (t + 0.012)), (r * 0.8, s * (t + 0.012))], mat, segs=24, angle=30.0)
        for i in range(n):
            a = tau * (i + 0.5) / n
            cyl(0.008, 2 * t + 0.022 if two else t + 0.022, ((r + 0.024) * cos(a), (r + 0.024) * sin(a), 0 if two else t / 2 + 0.004), STL, segs=6)


def gate_valve(loc, r, mat=GRN, rot=(0, 0, 0), wheel_r=0.12, stem=0.20):
    """Vàlvula de comporta sobre un tub d'eix X; el volant surt cap a +Z."""
    with group(loc, rot):
        turn([(0, -r * 1.35), (r * 0.7, -r * 1.35), (r * 1.25, -r * 0.8), (r * 1.35, 0), (r * 1.2, r * 0.9), (r * 0.85, r * 1.5), (r * 1.1, r * 1.55), (r * 1.1, r * 1.85), (r * 0.6, r * 1.95), (r * 0.42, r * 2.6), (0, r * 2.6)], mat, segs=20, angle=40.0)
        for s in (-1, 1):
            flange((s * r * 1.75, 0, 0), r, mat, Y90, 0.016, 6)
            cyl(r * 1.05, r * 0.9, (s * r * 1.2, 0, 0), mat, Y90, 18)
        cyl(0.011, stem + 0.05, (0, 0, r * 2.6 + stem / 2), STL, segs=10)
        handwheel(wheel_r, (0, 0, r * 2.6 + stem), (0, 0, 0))


def cage(r, z0, z1, loc=(0, 0, 0), rot=(0, 0, 0), mat=STL, ribs=6, wire=0.004):
    """Reixeta de protecció d'un llum: eix Z, tancada pel cap `z1`."""
    with group(loc, rot):
        d = z1 - z0
        for i in range(ribs // 2):
            a = pi * i / (ribs // 2)
            pts = [(r * cos(a), r * sin(a), z0), (r * cos(a), r * sin(a), z0 + d * 0.55), (r * 0.62 * cos(a), r * 0.62 * sin(a), z1), (-r * 0.62 * cos(a), -r * 0.62 * sin(a), z1), (-r * cos(a), -r * sin(a), z0 + d * 0.55), (-r * cos(a), -r * sin(a), z0)]
            pipe(pts, wire, mat, r * 0.5, 6)
        for t in (0.12, 0.55):
            ring(r + wire, wire, (0, 0, z0 + d * t), mat, a=24, b=6)


# --- Comportes i bombes --------------------------------------------------------

def sluice_gate():
    """Comporta de regulació: bastiment, taula nervada, fus i volant."""
    for s in (-1, 1):
        x = s * 1.12
        box((0.16, 0.30, 2.62), (x, 0, 1.31), IRON, 0.008)
        box((0.05, 0.10, 2.55), (x - s * 0.095, 0, 1.30), SHD, 0.0)
        for y in (-0.13, 0.13):
            box((0.07, 0.05, 2.60), (x - s * 0.105, y, 1.305), IRON, 0.004)
        box((0.24, 0.46, 0.03), (x, 0, 0.015), IRON, 0.004)
        bolts([(x + q * 0.09, y, 0.034) for q in (-1, 1) for y in (-0.19, 0.19)], 0.014, "z")
        bolts([(x, -0.156, 0.3 + 0.42 * i) for i in range(6)], 0.016)
        bar((x, 0, 2.60), (s * 0.30, 0, 3.02), 0.09, 0.10, IRON, 0.006)
    box((2.44, 0.30, 0.20), (0, 0, 2.70), IRON, 0.008)
    # Taula
    box((2.04, 0.05, 1.30), (0, 0.0, 0.78), RST, 0.006)
    for z in (0.18, 0.55, 0.92, 1.38):
        box((2.02, 0.11, 0.045), (0, -0.075, z), RST, 0.005)
    for i in range(5):
        box((0.04, 0.10, 1.22), (-0.84 + 0.42 * i, -0.07, 0.78), RST, 0.004)
    bolts([(-0.95 + 0.19 * i, -0.030, z) for i in range(11) for z in (0.27, 1.27)], 0.011, mat=RST)
    box((2.0, 0.06, 0.05), (0, 0, 0.115), RUB, 0.008)
    for x in (-0.13, 0.13):
        box((0.05, 0.13, 0.22), (x, -0.075, 1.50), IRON, 0.005)
    cyl(0.030, 0.36, (0, -0.075, 1.52), STL, Y90, 14)
    # Fus amb rosca i reductor
    turn([(0, 1.45), (0.026, 1.45)] + [(0.026 + 0.005 * (i % 2), 1.47 + 0.022 * i) for i in range(80)] + [(0, 3.24)], STL, (0, -0.075, 0), segs=12)
    turn([(0, 2.80), (0.20, 2.80), (0.20, 2.84), (0.15, 2.87), (0.13, 2.98), (0.15, 3.03), (0.09, 3.07), (0.07, 3.16), (0, 3.16)], GRN, (0, -0.075, 0), segs=28, angle=35.0)
    bolts([(0.175 * cos(tau * i / 8), -0.075 + 0.175 * sin(tau * i / 8), 2.848) for i in range(8)], 0.011, "z")
    cyl(0.040, 0.22, (0, -0.21, 2.93), GRN, X90, 16)
    handwheel(0.27, (0, -0.075, 3.30), (0, 0, 0))
    cyl(0.028, 0.10, (0, -0.075, 3.50), STL, segs=12)
    turn([(0, 3.45), (0.034, 3.45), (0.034, 3.54), (0.02, 3.56), (0, 3.56)], BRS, (0, -0.075, 0), segs=14)


def pump_unit():
    """Grup motobomba: bancada, motor, acoblament, voluta i canonades."""
    box((2.28, 1.28, 0.10), (0, 0, 0.05), RAW, 0.02)
    for y in (-0.36, 0.36):
        box((2.02, 0.10, 0.10), (0, y, 0.15), GRN, 0.005)
        box((2.02, 0.14, 0.012), (0, y, 0.204), GRN, 0.002)
        bolts([(x, y + s * 0.045, 0.214) for x in (-0.9, 0.9) for s in (-1, 1)], 0.012, "z")
    for x in (-0.95, -0.2, 0.42, 0.95):
        box((0.10, 0.70, 0.08), (x, 0, 0.16), GRN, 0.004)
    motor((-0.52, 0, 0.21), 0.305, 0.86, GRN)
    with group((-0.52, 0, 0.535), Y90):  # tapa del ventilador
        turn([(0, -0.50), (0.22, -0.50), (0.27, -0.47), (0.28, -0.40), (0.28, -0.36), (0.25, -0.36)], GRN, segs=28)
        for r in (0.07, 0.12, 0.17):
            ring(r, 0.005, (0, 0, -0.503), SHD, a=24, b=5)
    box((0.05, 0.14, 0.06), (-0.36, -0.32, 0.72), BLK, 0.006)
    pipe([(-0.36, -0.40, 0.76), (-0.36, -0.47, 0.70), (-0.30, -0.48, 0.30), (-0.30, -0.44, 0.10)], 0.017, BLK, 0.08, 8)
    label(-0.55, -0.316, 0.55, 0.13, 0.07)
    # Acoblament i la seva protecció
    cyl(0.075, 0.10, (0.03, 0, 0.535), STL, Y90, 18)
    cyl(0.030, 0.36, (0.06, 0, 0.535), STL, Y90, 12)
    solid([[(x, 0.155 * cos(pi * i / 12) * k, 0.52 + 0.155 * sin(pi * i / 12) * k) for i in range(13)] + [(x, 0.140 * cos(pi * i / 12) * k, 0.52 + 0.140 * sin(pi * i / 12) * k) for i in range(12, -1, -1)] for x, k in ((-0.055, 1.0), (0.155, 1.0))], YEL)
    for s in (-1, 1):
        box((0.19, 0.012, 0.33), (0.05, s * 0.148, 0.365), YEL, 0.0)
    # Suport de coixinets i voluta
    turn([(0, 0.16), (0.085, 0.16), (0.10, 0.18), (0.10, 0.28), (0.13, 0.35), (0.19, 0.42), (0.225, 0.46), (0.225, 0.50), (0, 0.50)], GRY, (0, 0, 0.535), Y90, 26, 35.0)
    box((0.13, 0.30, 0.28), (0.23, 0, 0.33), GRY, 0.012)
    n, body = 30, []
    for i in range(n + 1):  # voluta que s'obre cap a la impulsió
        a = -pi / 2 + tau * i / n
        r = 0.085 + 0.060 * i / n
        c = 0.215 + 0.030 * i / n
        body.append([(0.56 + r * 1.0 * cos(b), (c + r * sin(b)) * cos(a), 0.535 + (c + r * sin(b)) * sin(a)) for b in [tau * j / 14 for j in range(14)]])
    solid(body, GRY, 50.0)
    cyl(0.235, 0.17, (0.56, 0, 0.535), GRY, Y90, 30)
    turn([(0.10, 0.09), (0.245, 0.09), (0.25, 0.12), (0.15, 0.14), (0.125, 0.18), (0.125, 0.26), (0, 0.26)], GRY, (0.56, 0, 0.535), Y90, 26, 35.0)
    bolts([(0.690, 0.205 * cos(tau * i / 10), 0.535 + 0.205 * sin(tau * i / 10)) for i in range(10)], 0.013, "x")
    for y in (-0.20, 0.20):
        box((0.16, 0.05, 0.24), (0.56, y, 0.30), GRY, 0.008)
    flange((0.83, 0, 0.535), 0.115, GRY, Y90, 0.018, 8)
    cyl(0.112, 0.30, (0.99, 0, 0.535), RST, Y90, 22)
    flange((1.13, 0, 0.535), 0.112, RST, Y90, 0.018, 8)
    # Impulsió vertical amb retenció, vàlvula i manòmetre
    cyl(0.105, 0.26, (0.56, 0.245, 0.80), GRY, segs=22)
    flange((0.56, 0.245, 0.93), 0.10, GRY, t=0.018)
    turn([(0.100, 0.95), (0.135, 1.00), (0.145, 1.08), (0.135, 1.16), (0.100, 1.21)], GRN, (0.56, 0.245, 0), segs=24, angle=50.0)
    box((0.13, 0.05, 0.11), (0.56, 0.115, 1.08), GRN, 0.012)
    flange((0.56, 0.245, 1.23), 0.10, GRN, t=0.018)
    cyl(0.098, 0.46, (0.56, 0.245, 1.47), RST, segs=22)
    flange((0.56, 0.245, 1.70), 0.098, RST, t=0.018)
    turn([(0.0, 1.715), (0.125, 1.715), (0.125, 1.735), (0.05, 1.745), (0, 1.745)], RST, (0.56, 0.245, 0), segs=24)
    with group((0.56, 0.245, 1.45), (0, 0, 0)):
        turn([(0, 0), (0.055, 0), (0.055, 0.03), (0.020, 0.04), (0.018, 0.16), (0, 0.16)], GRN, (0, -0.09, 0), X90, 16)
        handwheel(0.12, (0, -0.27, 0), X90)
    pipe([(0.56, 0.245, 1.60), (0.70, 0.12, 1.60), (0.70, 0.06, 1.68)], 0.010, BRS, 0.04, 8)
    gauge(0.70, 0.03, 1.74, 0.060)
    # Oli i xopada a la bancada
    with group((0.40, -0.20, 0.1008)):
        turn([(0, 0), (0.20, 0), (0.19, 0.0015), (0, 0.0018)], SHD, segs=20)


def valve_stand():
    """Pedestal de maniobra amb volant gran i indicador d'obertura."""
    box((0.62, 0.62, 0.035), (0, 0.05, 0.0175), IRON, 0.006)
    bolts([(sx * 0.25, 0.05 + sy * 0.25, 0.042) for sx in (-1, 1) for sy in (-1, 1)], 0.017, "z")
    turn([(0, 0.03), (0.22, 0.03), (0.22, 0.06), (0.17, 0.09), (0.125, 0.20), (0.11, 0.50), (0.115, 0.78), (0.15, 0.86), (0.18, 0.88), (0.18, 0.92), (0, 0.92)], GRN, (0, 0.05, 0), segs=28, angle=40.0)
    for i in range(4):
        a = pi / 4 + tau * i / 4
        with group((0, 0.05, 0), (0, 0, a)):
            solid([[(0.10, y, 0.06), (0.235, y, 0.06), (0.105, y, 0.42)] for y in (-0.011, 0.011)], GRN, 20.0)
    bolts([(0.155 * cos(tau * i / 8), 0.05 + 0.155 * sin(tau * i / 8), 0.928) for i in range(8)], 0.012, "z")
    turn([(0, 0.92), (0.135, 0.92), (0.14, 0.99), (0.10, 1.07), (0.062, 1.10), (0.062, 1.17), (0, 1.17)], GRN, (0, 0.05, 0), segs=26)
    # Finestreta de l'indicador
    box((0.075, 0.03, 0.17), (0, -0.092, 1.005), BRS, 0.006)
    box((0.045, 0.004, 0.13), (0, -0.109, 1.005), PAPER, 0.0)
    for i in range(6):
        box((0.022 if i % 5 else 0.04, 0.002, 0.004), (0, -0.112, 0.952 + 0.021 * i), INK, 0.0)
    turn([(0, 1.10), (0.026, 1.10)] + [(0.026 + 0.004 * (i % 2), 1.12 + 0.018 * i) for i in range(18)] + [(0.018, 1.45), (0, 1.47)], STL, (0, 0.05, 0), segs=12)
    with group((0, 0.05, 1.24), (0, 0, 0)):
        r = 0.385
        ring(r, 0.022, (0, 0, 0.03), RED, a=44, b=10)
        turn([(0, -0.05), (0.062, -0.05), (0.062, 0.05), (0, 0.05)], RED, segs=20)
        for i in range(6):
            a = tau * i / 6 + 0.2
            pipe([(0.05 * cos(a), 0.05 * sin(a), 0), (0.22 * cos(a), 0.22 * sin(a), 0.0), (r * cos(a), r * sin(a), 0.03)], 0.013, RED, 0.08, 8)
        cyl(0.012, 0.11, (r * cos(1.1), r * sin(1.1), 0.09), STL, segs=10)


def pipe_manifold():
    """Col·lector amb tres sortides, vàlvules i brides."""
    for x in (-0.95, 0.0, 0.95):
        box((0.10, 0.44, 0.012), (x, 0.12, 0.006), IRON, 0.002)
        for y in (-0.05, 0.29):
            box((0.05, 0.05, 0.27), (x, y, 0.145), IRON, 0.003)
        solid([[(x - 0.03, 0.12 + 0.20 * sin(a) * k, 0.45 - 0.20 * cos(a) * k) for a in [-1.35 + 2.7 * i / 10 for i in range(11)] for k in (1.0,)] + [(x - 0.03, 0.12 + 0.215 * sin(a), 0.45 - 0.215 * cos(a)) for a in [1.35 - 2.7 * i / 10 for i in range(11)]]] + [[(x + 0.03, 0.12 + 0.20 * sin(a), 0.45 - 0.20 * cos(a)) for a in [-1.35 + 2.7 * i / 10 for i in range(11)]] + [(x + 0.03, 0.12 + 0.215 * sin(a), 0.45 - 0.215 * cos(a)) for a in [1.35 - 2.7 * i / 10 for i in range(11)]]], IRON)
    with group((0, 0.12, 0.45), Y90):
        turn([(0, -1.18), (0.12, -1.17), (0.18, -1.12), (0.19, -1.04), (0.19, 1.04), (0.18, 1.12), (0.12, 1.17), (0, 1.18)], RST, segs=32, angle=40.0)
        for z in (-0.52, 0.52):
            turn([(0.188, z - 0.012), (0.196, z - 0.006), (0.196, z + 0.006), (0.188, z + 0.012)], RST, segs=32)
    flange((-1.02, 0.12, 0.45), 0.19, RST, Y90, 0.022, 12)
    flange((1.02, 0.12, 0.45), 0.19, RST, Y90, 0.022, 12)
    for i, x in enumerate((-0.72, 0.0, 0.72)):
        turn([(0.13, 0.0), (0.115, 0.05), (0.082, 0.09), (0.080, 0.16)], RST, (x, 0.12, 0.60), segs=20, angle=60.0)
        flange((x, 0.12, 0.775), 0.080, RST, t=0.015, n=6)
        turn([(0.080, 0.79), (0.105, 0.86), (0.115, 0.94), (0.105, 1.02), (0.080, 1.09)], GRN, (x, 0.12, 0), segs=22, angle=60.0)
        turn([(0, 0), (0.075, 0), (0.075, 0.035), (0.045, 0.05), (0.030, 0.13), (0, 0.13)], GRN, (x, 0.02, 0.94), X90, 18)
        cyl(0.011, 0.16, (x, -0.18, 0.94), STL, X90, 10)
        handwheel(0.115, (x, -0.245, 0.94), X90)
        flange((x, 0.12, 1.105), 0.080, RST, t=0.015, n=6)
        cyl(0.078, 0.22, (x, 0.12, 1.23), RST, segs=20)
        if i == 1:
            turn([(0.085, 1.335), (0.118, 1.335), (0.118, 1.355), (0.05, 1.365), (0, 1.365)], RST, (x, 0.12, 0), segs=20)
        else:
            pipe([(x, 0.12, 1.30), (x, 0.12, 1.40), (x, 0.33, 1.41), (x, 0.40, 1.41)], 0.078, RST, 0.10, 18)
    pipe([(0.36, 0.12, 0.62), (0.36, 0.12, 0.74), (0.36, 0.06, 0.76)], 0.011, BRS, 0.03, 8)
    gauge(0.36, 0.03, 0.80, 0.062)
    pipe([(-0.36, 0.12, 0.62), (-0.36, 0.10, 0.70), (-0.36, -0.02, 0.70), (-0.36, -0.06, 0.62)], 0.013, BRS, 0.03, 8)


# --- Terra, escales i tapes ----------------------------------------------------

def floor_grate(w=1.34):
    """Reixa de passera, amb el marc i les platines dretes."""
    h = w / 2
    for s in (-1, 1):
        box((w, 0.055, 0.10), (0, s * (h - 0.0275), 0.05), IRON, 0.005)
        box((0.055, w - 0.112, 0.10), (s * (h - 0.0275), 0, 0.05), IRON, 0.005)
    n = 30
    rods([((-h + 0.05, -h + 0.055 + (w - 0.11) * (i + 0.5) / n, z), (h - 0.05, -h + 0.055 + (w - 0.11) * (i + 0.5) / n, z), 0.007) for i in range(n) for z in (0.088, 0.078, 0.068)], RST)
    rods([((-h + 0.055 + (w - 0.11) * (i + 0.5) / 9, -h + 0.05, 0.080), (-h + 0.055 + (w - 0.11) * (i + 0.5) / 9, h - 0.05, 0.080), 0.010) for i in range(9)], RST)
    box((w - 0.10, w - 0.10, 0.010), (0, 0, 0.014), SHD, 0.0)
    bolts([(sx * (h - 0.03), sy * (h - 0.03), 0.101) for sx in (-1, 1) for sy in (-1, 1)], 0.011, "z", RST)


def steel_ladder(h=4.40, w=0.58, step=0.30):
    """Escala de gat d'acer, amb graons nervats i ancoratges a la paret."""
    for s in (-1, 1):
        x = s * (w / 2 - 0.012)
        box((0.024, 0.066, h - 0.012), (x, -0.10, h / 2), RST, 0.003)
        box((0.10, 0.10, 0.012), (x - s * 0.036, -0.10, 0.006), IRON, 0.002)
        for z in [0.45 + i * (h - 0.9) / 3 for i in range(4)]:
            bar((x - s * 0.018, -0.08, z), (x - s * 0.018, 0.178, z), 0.012, 0.05, IRON, 0.002)
            box((0.11, 0.012, 0.13), (x - s * 0.030, 0.184, z), IRON, 0.002)
            bolts([(x - s * 0.055, 0.175, z + q * 0.04) for q in (-1, 1)], 0.010)
    n = int((h - 0.25) / step)
    for i in range(n):
        z = 0.28 + step * i
        cyl(0.0135, w - 0.03, (0, -0.10, z), RST, Y90, 10)
        for k in range(12):
            box((0.007, 0.030, 0.030), (-w * 0.40 + w * 0.80 * (k + 0.5) / 12, -0.10, z), RST, 0.0, (pi / 4, 0, 0), 1)
    for s in (-1, 1):
        pipe([(s * (w / 2 - 0.012), -0.10, h - 0.10), (s * (w / 2 - 0.012), -0.10, h - 0.02), (s * (w / 2 - 0.012), 0.02, h - 0.018)], 0.017, RST, 0.05, 10)


def hatch_cover():
    """Reixa abatible del pou: marc, barrots, frontisses i passador."""
    for s in (-1, 1):
        box((1.66, 0.22, 0.05), (0, s * 0.66, -0.025), IRON, 0.006)
        box((0.24, 1.10, 0.05), (s * 0.71, 0, -0.025), IRON, 0.006)
        box((1.10, 0.045, 0.07), (0, s * 0.525, -0.085), RST, 0.004)
        box((0.045, 1.01, 0.07), (s * 0.525, 0, -0.085), RST, 0.004)
        bolts([(-0.70 + 0.35 * i, s * 0.70, -0.056) for i in range(5)] + [(s * 0.76, -0.35 + 0.35 * i, -0.056) for i in range(3)], 0.017, "z")
    rods([((-0.52 + 0.104 * i, -0.51, -0.085), (-0.52 + 0.104 * i, 0.51, -0.085), 0.022) for i in range(1, 10)], RST)
    box((1.02, 0.05, 0.014), (0, 0.18, -0.104), RST, 0.002)
    box((1.02, 0.05, 0.014), (0, -0.18, -0.104), RST, 0.002)
    for x in (-0.32, 0.32):
        cyl(0.026, 0.17, (x, 0.568, -0.085), STL, Y90, 14)
        box((0.10, 0.12, 0.018), (x, 0.61, -0.060), IRON, 0.003)
    cyl(0.014, 0.34, (0.0, -0.578, -0.092), STL, Y90, 12)
    for x in (-0.10, 0.10):
        box((0.035, 0.05, 0.06), (x, -0.575, -0.080), IRON, 0.004)
    # Contrapès i maneta per obrir-la des de l'escala
    pipe([(0.40, -0.50, -0.10), (0.40, -0.50, -0.285), (0.24, -0.50, -0.285), (0.24, -0.50, -0.10)], 0.013, RST, 0.03, 10)


# --- Llums ---------------------------------------------------------------------

def bulkhead_light():
    """Aplic estanc: base de fosa, vidre premsat i reixeta."""
    with group((0, 0, 0), X90):
        def oval(k, z, sx=0.17, sy=0.245):
            return [(sx * k * cos(tau * i / 28) * (1 if abs(cos(tau * i / 28)) > 0 else 1), sy * k * sin(tau * i / 28), z) for i in range(28)]
        solid([oval(1.0, 0.001), oval(1.0, 0.030), oval(0.93, 0.055), oval(0.86, 0.060), oval(0.86, 0.050)], GRY, 35.0)
        solid([oval(0.80, 0.045), oval(0.80, 0.085), oval(0.72, 0.130), oval(0.50, 0.165), oval(0.18, 0.180)], "MAT_FnGlobe", 60.0)
        ringo = [oval(0.90, 0.060), oval(0.92, 0.076), oval(0.82, 0.078), oval(0.81, 0.060)]
        solid(ringo + [ringo[0]], IRON, 40.0)
        for i in range(3):
            y = -0.115 + 0.115 * i
            k = (1 - (y / 0.225) ** 2) ** 0.5
            pipe([(-0.148 * k, y, 0.068), (-0.128 * k, y, 0.165), (-0.05, y, 0.205), (0.05, y, 0.205), (0.128 * k, y, 0.165), (0.148 * k, y, 0.068)], 0.0065, IRON, 0.05, 7)
        pipe([(0, -0.215, 0.068), (0, -0.19, 0.17), (0, -0.09, 0.222), (0, 0.09, 0.222), (0, 0.19, 0.17), (0, 0.215, 0.068)], 0.0065, IRON, 0.05, 7)
        for sx in (-1, 1):
            for sy in (-1, 1):
                cyl(0.010, 0.012, (sx * 0.112, sy * 0.165, 0.062), STL, segs=6)
    cyl(0.017, 0.10, (0, -0.025, 0.24), IRON, segs=12)


def hanging_lamp():
    """Campana industrial amb reixeta, penjada d'un tub."""
    turn([(0, 0), (0.085, 0), (0.085, -0.016), (0.055, -0.040), (0.018, -0.050), (0, -0.050)], IRON, segs=22)
    cyl(0.0135, 0.50, (0, 0, -0.28), IRON, segs=12)
    turn([(0, -0.50), (0.024, -0.51), (0.048, -0.545), (0.060, -0.56), (0.060, -0.67), (0.078, -0.70), (0.078, -0.73), (0, -0.73)], IRON, segs=22, angle=35.0)
    for i in range(4):
        turn([(0.060, -0.585 - 0.022 * i), (0.074, -0.589 - 0.022 * i), (0.060, -0.594 - 0.022 * i)], IRON, segs=22)
    outer = [(0.076, -0.715), (0.115, -0.725), (0.21, -0.765), (0.30, -0.835), (0.352, -0.905), (0.366, -0.935), (0.380, -0.942), (0.379, -0.953)]
    turn(outer + [(0.360, -0.947), (0.342, -0.908), (0.29, -0.845), (0.20, -0.780), (0.10, -0.740), (0, -0.735)], GRN, segs=44, angle=50.0)
    turn([(0.0, -0.737), (0.095, -0.742), (0.195, -0.784), (0.284, -0.848), (0.336, -0.910)], CRM, segs=44, angle=60.0)
    ball(0.060, (0, 0, -0.875), "MAT_FnBulb", (1, 1, 1.25), 18)
    cyl(0.028, 0.08, (0, 0, -0.775), CRM, segs=14)
    for r, z in ((0.235, -1.012), (0.115, -1.046)):
        ring(r, 0.0042, (0, 0, z), IRON, a=28, b=5)
    for i in range(6):
        a = tau * i / 6
        pipe([(0.366 * cos(a), 0.366 * sin(a), -0.945), (0.235 * cos(a), 0.235 * sin(a), -1.012), (0.115 * cos(a), 0.115 * sin(a), -1.046), (0, 0, -1.055)], 0.0042, IRON, 0.06, 5)


def beacon():
    """Balisa giratòria d'emergència sobre un braç de paret."""
    box((0.24, 0.022, 0.34), (0, -0.011, 0.0), IRON, 0.005)
    bolts([(sx * 0.09, -0.027, sz * 0.13) for sx in (-1, 1) for sz in (-1, 1)], 0.011)
    solid([[(x, -0.02, -0.13), (x, -0.30, -0.055), (x, -0.30, -0.030), (x, -0.02, -0.030)] for x in (-0.012, 0.012)], IRON)
    with group((0, -0.28, 0)):
        turn([(0, -0.045), (0.145, -0.045), (0.153, -0.035), (0.153, 0.004), (0.135, 0.016), (0, 0.016)], IRON, segs=30)
        turn([(0.128, 0.016), (0.128, 0.095), (0.112, 0.140), (0.070, 0.170), (0, 0.178)], "MAT_FnPilotRed", segs=30, angle=60.0)
        for i in range(6):
            turn([(0.128, 0.028 + 0.014 * i), (0.1325, 0.033 + 0.014 * i), (0.128, 0.038 + 0.014 * i)], "MAT_FnPilotRed", segs=30)
        cage(0.142, 0.012, 0.196, mat=IRON)
    pipe([(0.07, -0.02, -0.10), (0.07, -0.10, -0.13), (0.05, -0.24, -0.10), (0.05, -0.26, -0.04)], 0.008, BLK, 0.05, 7)


def door_lamp():
    """Llum verda de pas, amb visera, per sobre de la porta estanca."""
    box((0.40, 0.050, 0.16), (0, -0.025, 0), IRON, 0.010)
    box((0.32, 0.034, 0.095), (0, -0.062, -0.008), "MAT_GreenLight", 0.014, segs=3)
    solid([[(x, 0.0, 0.088), (x, -0.135, 0.062), (x, -0.135, 0.054), (x, 0.0, 0.080)] for x in (-0.215, 0.215)], IRON)
    for x in (-0.10, 0.0, 0.10):
        pipe([(x, -0.045, 0.045), (x, -0.090, 0.040), (x, -0.090, -0.055), (x, -0.045, -0.062)], 0.0045, STL, 0.015, 6)


# --- Quadres i senyals ---------------------------------------------------------

def cabinet_body(w, d, h, mat, foot=0.10, y0=0.0):
    box((w - 0.06, d - 0.06, foot), (0, y0, foot / 2), BLK, 0.004)
    box((w, d, h), (0, y0, foot + h / 2), mat, 0.012, segs=3)


def control_cabinet():
    """Quadre de bombes de dues portes, amb instruments i pilots."""
    w, d, h = 1.24, 0.46, 2.06
    cabinet_body(w, d, h, GRN)
    f = -d / 2
    box((w + 0.03, d + 0.05, 0.03), (0, 0, 0.10 + h + 0.012), GRN, 0.006)
    for s in (-1, 1):
        x = s * w / 4
        box((w / 2 - 0.045, 0.024, h - 0.09), (x, f - 0.012, 0.10 + h / 2), GRN, 0.007)
        for z in (0.32, 1.20, 1.98):
            cyl(0.014, 0.09, (s * (w / 2 - 0.014), f - 0.024, z), STL, segs=10)
        for i in range(7):
            with group((x, f - 0.026, 0.30 + 0.030 * i), (0.6, 0, 0)):
                box((0.34, 0.016, 0.004), (0, 0, 0), GRN, 0.0)
            box((0.34, 0.004, 0.010), (x, f - 0.0245, 0.288 + 0.030 * i), SHD, 0.0)
    cyl(0.022, 0.03, (0.035, f - 0.038, 1.12), STL, X90, 14)
    bar((0.035, f - 0.058, 1.17), (0.035, f - 0.058, 1.00), 0.022, 0.014, STL, 0.004)
    # Porta esquerra: tres instruments i selectors
    for i in range(2):
        x = -0.43 + 0.24 * i
        box((0.19, 0.022, 0.19), (x, f - 0.034, 1.90), BLK, 0.010, segs=3)
        box((0.155, 0.004, 0.155), (x, f - 0.0465, 1.90), PAPER, 0.0)
        pipe([(x + 0.070 * cos(q), f - 0.0495, 1.85 + 0.075 * sin(q)) for q in [0.5 + 2.1 * k / 8 for k in range(9)]], 0.002, INK, 0, 4, 1)
        bar((x, f - 0.050, 1.848), (x - 0.03 + 0.055 * i, f - 0.050, 1.925), 0.003, 0.002, INK, 0.0)
    for r in range(2):
        for i in range(4):
            x, z = -0.50 + 0.125 * i, 1.66 - 0.17 * r
            turn([(0, 0), (0.027, 0), (0.027, 0.010), (0.020, 0.014), (0, 0.014)], STL, (x, f - 0.024, z), X90, 16)
            if r == 0:
                ball(0.018, (x, f - 0.038, z), ("MAT_FnPilotRed", "MAT_FnPilotAmber", RED, GRN)[i], (1, 0.7, 1), 12)
            else:
                box((0.012, 0.024, 0.042), (x, f - 0.046, z), BLK, 0.004, (0, 0.6 - 0.5 * i, 0))
            label(x, f - 0.026, z - 0.052, 0.05, 0.012)
    # Porta dreta: seccionador i placa
    box((0.13, 0.03, 0.20), (0.36, f - 0.038, 1.62), YEL, 0.006)
    turn([(0, 0), (0.040, 0), (0.040, 0.022), (0, 0.024)], RED, (0.36, f - 0.053, 1.62), X90, 18)
    box((0.024, 0.030, 0.13), (0.36, f - 0.085, 1.62), RED, 0.006, (0, 0.7, 0))
    label(0.36, f - 0.026, 1.86, 0.20, 0.07)
    for x in (-0.40, -0.25, 0.30):
        turn([(0.038, 0), (0.046, 0), (0.046, 0.022), (0.038, 0.022)], ZNC, (x, 0.04, 0.10 + h + 0.018), segs=14)


def junction_box():
    """Caixa de connexions amb tubs, premsaestopes i maneta."""
    w, h = 0.44, 0.56
    box((w, 0.17, h), (0, -0.095, 0), GRY, 0.012, segs=3)
    box((w + 0.02, 0.020, h + 0.02), (0, -0.192, 0), GRY, 0.008, segs=3)
    box((w - 0.09, 0.005, h - 0.09), (0, -0.2035, 0), GRY, 0.004)
    for sx in (-1, 1):
        for sz in (-1, 1):
            box((0.045, 0.010, 0.05), (sx * 0.18, -0.005, sz * (h / 2 + 0.018)), IRON, 0.002)
            cyl(0.012, 0.012, (sx * (w / 2 - 0.018), -0.205, sz * (h / 2 - 0.018)), STL, X90, 6)
    turn([(0, 0), (0.040, 0), (0.040, 0.014), (0, 0.018)], BLK, (0.10, -0.206, 0.05), X90, 18)
    box((0.022, 0.030, 0.10), (0.10, -0.234, 0.065), BLK, 0.006, (0, 0.5, 0))
    box((0.16, 0.002, 0.16), (-0.08, -0.2065, 0.10), YEL, 0.0)
    solid([[(-0.08 + a, y, 0.10 + b) for a, b in ((0.012, 0.055), (-0.030, -0.006), (-0.002, -0.006), (-0.014, -0.058), (0.032, 0.014), (0.004, 0.014))] for y in (-0.2075, -0.2090)], INK, 10.0)
    for i, x in enumerate((-0.12, 0.0, 0.12)):
        turn([(0.030, h / 2 + 0.012), (0.034, h / 2 + 0.012), (0.034, h / 2 + 0.036), (0.024, h / 2 + 0.05), (0, h / 2 + 0.05)], ZNC, (x, -0.095, 0), segs=12)
        cyl(0.0175, 0.26 - 0.0 * i, (x, -0.095, h / 2 + 0.17), ZNC, segs=12)
        cyl(0.023, 0.03, (x, -0.095, h / 2 + 0.26), ZNC, segs=12)
    box((0.34, 0.014, 0.022), (0, -0.074, h / 2 + 0.20), IRON, 0.002)
    for x in (-0.12, 0.10):
        turn([(0.030, -h / 2 - 0.012), (0.034, -h / 2 - 0.012), (0.034, -h / 2 - 0.036), (0.022, -h / 2 - 0.05), (0, -h / 2 - 0.05)], ZNC, (x, -0.095, 0), segs=12)
    pipe([(-0.12, -0.095, -h / 2 - 0.03), (-0.12, -0.095, -0.45), (-0.07, -0.060, -0.52), (-0.02, -0.020, -0.585)], 0.014, BLK, 0.06, 8)
    pipe([(0.10, -0.095, -h / 2 - 0.03), (0.10, -0.095, -0.42), (0.04, -0.060, -0.50), (0.01, -0.018, -0.580)], 0.011, BLK, 0.06, 8)


def depth_gauge():
    """Escala limnimètrica d'esmalt, menjada pel rovell."""
    box((0.34, 0.010, 1.44), (0, -0.011, 0), IRON, 0.003)
    box((0.25, 0.006, 1.40), (0, -0.0195, 0), CRM, 0.002)
    for s in (-1, 1):
        box((0.030, 0.034, 1.45), (s * 0.160, -0.030, 0), IRON, 0.004)
    for i in range(29):
        z = -0.68 + 0.05 * i * 0.97
        long_ = i % 5 == 0
        box((0.15 if long_ else 0.075, 0.0016, 0.011), (-0.045 if long_ else -0.0825, -0.0232, z), INK if (i // 5) % 2 == 0 else RED, 0.0)
        if long_:
            for k, dz in enumerate((0.022, 0.044, 0.066)):  # xifres esborrades
                box((0.040 - 0.012 * (k == 1), 0.0016, 0.007), (0.080, -0.0232, z + dz), INK, 0.0)
            box((0.007, 0.0016, 0.05), (0.063, -0.0232, z + 0.044), INK, 0.0)
    for z in (-0.62, 0.0, 0.62):
        box((0.35, 0.022, 0.035), (0, -0.040, z), IRON, 0.003)
        bolts([(s * 0.13, -0.054, z) for s in (-1, 1)], 0.010)


def sign_plate(w):
    """Planxa d'acer per a un rètol de sala, amb vora plegada i cargols."""
    def build():
        h = 0.40
        box((w + 0.06, 0.016, h), (0, -0.030, 0), IRON, 0.004)
        for s in (-1, 1):
            box((w + 0.06, 0.030, 0.014), (0, -0.034, s * (h / 2 - 0.007)), IRON, 0.003)
            box((0.014, 0.029, h - 0.03), (s * (w / 2 + 0.023), -0.034, 0), IRON, 0.003)
            for z in (-0.12, 0.12):
                cyl(0.014, 0.030, (s * w * 0.40, -0.014, z), STL, X90, 10)
    return build


# --- Peces de terra ------------------------------------------------------------

def tool_cart():
    """Carretó de manteniment amb safates, eines i calaixos."""
    w, d = 1.10, 0.56
    for z in (0.26, 0.86):
        box((w, d, 0.012), (0, 0, z), GRN, 0.003)
        for s in (-1, 1):
            box((w, 0.012, 0.060), (0, s * (d / 2 - 0.006), z + 0.024), GRN, 0.003)
            box((0.012, d - 0.026, 0.060), (s * (w / 2 - 0.006), 0, z + 0.024), GRN, 0.003)
    for sx in (-1, 1):
        for sy in (-1, 1):
            bar((sx * (w / 2 - 0.02), sy * (d / 2 - 0.02), 0.16), (sx * (w / 2 - 0.02), sy * (d / 2 - 0.02), 0.90), 0.032, 0.032, GRN, 0.003)
            F.caster(sx * (w / 2 - 0.06), sy * (d / 2 - 0.07), 0.062, 0.20, 0.7 * sx * sy)
    pipe([(w / 2 - 0.02, -0.24, 0.86), (w / 2 + 0.13, -0.24, 1.06), (w / 2 + 0.13, 0.24, 1.06), (w / 2 - 0.02, 0.24, 0.86)], 0.016, STL, 0.06, 12)
    pipe([(w / 2 + 0.13, -0.14, 1.06), (w / 2 + 0.13, 0.14, 1.06)], 0.021, RUB, 0, 12, 1)
    box((0.50, 0.50, 0.20), (-0.26, 0, 0.735), GRN, 0.005)
    for z in (0.785, 0.688):
        box((0.47, 0.016, 0.088), (-0.26, -0.256, z), GRN, 0.004)
        F.pull(-0.26, -0.264, z + 0.012, 0.16, STL)
    with group((-0.20, 0.06, 0.867)):
        toolbox()
    with group((0.28, -0.10, 0.868), (0, 0, 0.5)):
        hammer()
    with group((0.30, 0.10, 0.868), (0, 0, -0.3)):
        spanner(0.26)
    with group((0.10, -0.19, 0.868), (0, 0, 0.1)):
        spanner(0.19)
    sheet(lambda u, v: (0.34 + 0.20 * (u - 0.5) + 0.02 * sin(v * 7), 0.17 + 0.17 * (v - 0.5) + 0.02 * sin(u * 6), 0.884 + 0.012 * sin(u * 9 + v * 5) + 0.008 * sin(v * 13)), 10, 8, 0.003, "MAT_FnTicking")
    for k in range(4):  # mànega enrotllada
        ring(0.165 - 0.004 * k, 0.0125, (0.26, 0, 0.283 + 0.0225 * k), RUB, a=36, b=8)
    turn([(0, 0), (0.105, 0), (0.125, 0.25), (0.130, 0.254), (0.120, 0.25), (0.100, 0.012), (0, 0.012)], ZNC, (-0.30, 0.02, 0.268), segs=26)
    pipe([(-0.425, 0.02, 0.50), (-0.41, 0.0, 0.58), (-0.30, -0.02, 0.61), (-0.19, 0.0, 0.58), (-0.175, 0.02, 0.50)], 0.0035, STL, 0.06, 6)
    turn([(0, 0), (0.045, 0), (0.050, 0.01), (0.050, 0.17), (0.02, 0.20), (0.02, 0.23), (0, 0.23)], RED, (0.0, 0.14, 0.268), segs=18)


def barrier():
    """Tanca de formigó amb bandes pintades i ganxos d'hissar."""
    prof = [(-0.29, 0.0), (0.29, 0.0), (0.29, 0.09), (0.185, 0.34), (0.120, 0.98), (0.095, 1.0), (-0.095, 1.0), (-0.120, 0.98), (-0.185, 0.34), (-0.29, 0.09)]
    n = 26
    rng = random.Random(4)
    rings = []
    for i in range(n + 1):
        x = -1.0 + 2.0 * i / n
        ring_ = []
        for y, z in prof:
            q = noise.noise(Vector((x * 2.1, y * 6, z * 3.0)))
            chip = max(0.0, noise.noise(Vector((x * 6.0, y * 9, z * 5 + 4))) - 0.22) * 0.09 if z > 0.05 else 0.0
            ring_.append((x, y * (1 - chip * 1.6) + 0.003 * q, z - (chip if z > 0.5 else 0)))
        rings.append(ring_)
    solid(rings, RAW, 32.0)
    for s in (-1, 1):  # bandes grogues i negres a la cara
        for i in range(8):
            x = -0.80 + 0.228 * i
            pts = [(x - 0.075, 0.42), (x + 0.045, 0.42), (x + 0.125, 0.74), (x + 0.005, 0.74)]
            solid([[(a, s * (0.185 - 0.0985 * (z - 0.34) + e), z) for a, z in pts] for e in (0.0002, 0.0045)], YEL if i % 2 == 0 else BLK, 20.0)
    for x in (-0.55, 0.55):
        pipe([(x - 0.07, 0, 0.98), (x - 0.06, 0, 1.045), (x + 0.06, 0, 1.045), (x + 0.07, 0, 0.98)], 0.011, RST, 0.04, 8)
    for s in (-1, 1):
        pipe([(s * 0.99, -0.03, 0.56), (s * 1.015, -0.025, 0.62), (s * 1.015, 0.025, 0.62), (s * 0.99, 0.03, 0.56)], 0.008, RST, 0.03, 7)


def barrel(paint, h=0.925, grime=True):
    """Bidó de 200 litres amb nervis, taps, abonyecs i regalims."""
    def build():
        r = 0.300
        prof = [(0, 0.016), (r - 0.018, 0.016), (r - 0.014, 0.0), (r + 0.004, 0.0), (r + 0.010, 0.009), (r + 0.004, 0.020), (r, 0.030)]
        for z in (0.305, 0.610):
            prof += [(r, z - 0.05)] + [(r + 0.013 * sin(pi * i / 6), z - 0.018 + 0.036 * i / 6) for i in range(7)] + [(r, z + 0.05)]
        prof += [(r, h - 0.026), (r + 0.004, h - 0.020), (r + 0.010, h - 0.010), (r + 0.004, h), (r - 0.014, h), (r - 0.018, h - 0.018), (0, h - 0.022)]
        o = turn(prof, paint, segs=48, angle=35.0)
        for v in o.data.vertices:
            c = v.co
            q = (c.x ** 2 + c.y ** 2) ** 0.5
            if q > 0.25 and 0.05 < c.z < h - 0.05:
                k = 0.008 * noise.noise(Vector((c.x * 5, c.y * 5, c.z * 4))) - 0.030 * max(0.0, 1 - ((c.z - 0.46) ** 2 * 22 + (c.y + 0.28) ** 2 * 14 + (c.x - 0.12) ** 2 * 20))
                c.x += c.x / q * k
                c.y += c.y / q * k
        for x, y, q in ((0.18, 0.06, 0.036), (-0.19, -0.05, 0.022)):
            turn([(0, 0), (q + 0.010, 0), (q + 0.008, 0.007), (q, 0.009), (q, 0.018), (q * 0.7, 0.018), (q * 0.7, 0.010), (0, 0.010)], STL, (x, y, h - 0.022), segs=18)
            box((q * 1.5, 0.007, 0.010), (x, y, h - 0.008), STL, 0.0)
        # Etiqueta enganxada a la corba
        m = 8
        arc = [-0.36 + 0.72 * i / m for i in range(m + 1)]
        rr = r + 0.0015
        rings = [[(rr * sin(a), -rr * cos(a), z) for a in arc] for z in (0.385, 0.535)] + [[((r - 0.004) * sin(a), -(r - 0.004) * cos(a), z) for a in arc] for z in (0.535, 0.385)]
        add(loft(rings + [rings[0]], "Etiqueta", PAPER))
        for i in range(3):
            a = -0.10 + 0.02 * i
            with group(((rr + 0.0012) * sin(a), -(rr + 0.0012) * cos(a), 0.498 - 0.034 * i), (0, 0, a)):
                box((0.115 - 0.02 * (i % 2), 0.0014, 0.010 if i else 0.018), (0, 0, 0), INK, 0.0)
    return build


def crate():
    crate_body(0.90, 0.735, 0.672, seed=41)


def rubble(sx, sy, h, seed, brick=True):
    """Munt de runa: trossos de formigó, maons, pols i armadura."""
    def build():
        rng = random.Random(seed)
        n, m = 40, 12

        def ground(a, t):
            """Alçada del munt; la vora fa entrants perquè no es vegi cap disc."""
            q = Vector((cos(a) * t * 2.2, sin(a) * t * 2.2, seed))
            body = h * 0.60 * (cos(pi * min(1.0, t)) * 0.5 + 0.5)
            return max(0.0, body * (1 + 0.55 * noise.noise(q)) + 0.10 * (1 - t) * noise.noise(q * 3.3) + 0.035 * (1 - t * t) * noise.noise(q * 8.0))

        rows = []
        for k in range(m):
            t = 1 - k / (m - 1) * 0.985
            rows.append([(sx / 2 * 0.96 * t * cos(a) * (1 + 0.20 * t * noise.noise(Vector((cos(a) * 1.7, sin(a) * 1.7, seed + 9)))),
                          sy / 2 * 0.96 * t * sin(a) * (1 + 0.20 * t * noise.noise(Vector((cos(a) * 1.7, sin(a) * 1.7, seed + 9)))), ground(a, t)) for a in [tau * i / n for i in range(n)]])
        solid(rows, DRK, 70.0)

        def at(x, y):
            return h * 0.60 * (cos(pi * min(1.0, ((2 * x / sx) ** 2 + (2 * y / sy) ** 2) ** 0.5)) * 0.5 + 0.5)
        for i in range(24):
            a, q = rng.uniform(0, tau), abs(rng.gauss(0, 0.42))
            q = min(q, 0.72)
            s = rng.uniform(0.20, 0.52) * (sx / 1.74)
            x, y = q * sx / 2 * cos(a), q * sy / 2 * sin(a)
            add(chunk(rng, (s, s * rng.uniform(0.6, 1.0), s * rng.uniform(0.4, 0.7)), rng.choice((RAW, RAW, DRK)), (x, y, at(x, y) + s * 0.06)))
        if brick:
            for i in range(22):
                a, q = rng.uniform(0, tau), rng.uniform(0.1, 0.84)
                x, y = q * sx / 2 * cos(a), q * sy / 2 * sin(a)
                box((rng.choice((0.23, 0.23, 0.12)), 0.11, 0.055), (x, y, at(x, y) + 0.04), "MAT_FnBrick", 0.005, (rng.uniform(-0.5, 0.5), rng.uniform(-0.5, 0.5), rng.uniform(0, tau)), 1)
        for i in range(80):
            a, q = rng.uniform(0, tau), rng.uniform(0.25, 0.97)
            s = rng.uniform(0.03, 0.10)
            x, y = q * sx / 2 * 0.95 * cos(a), q * sy / 2 * 0.95 * sin(a)
            add(chunk(rng, (s, s, s * 0.7), rng.choice((RAW, DRK)), (x, y, at(x, y) + s * 0.2)))
        k = h / 1.07
        for i in range(5):
            x = (-0.25 + 0.13 * i) * sx / 1.74
            pipe([(x, 0.05, 0.50 * k), (x + 0.02, 0.18, 0.74 * k), (x + rng.uniform(-0.1, 0.1), 0.34 * sy / 1.63, (0.90 + 0.16 * (i % 2)) * k), (x + rng.uniform(-0.2, 0.2), 0.50 * sy / 1.63, 0.70 * k)], 0.008, RST, 0.12, 6)
        F.settle(0.0)
    return build


def fan_unit():
    """Extractor de paret: marc, rodet, reixa i motor."""
    box((1.18, 0.05, 1.18), (0, -0.025, 0), IRON, 0.008)
    with group((0, -0.05, 0), X90):
        turn([(0.50, 0.0), (0.535, 0.0), (0.545, 0.02), (0.545, 0.24), (0.560, 0.26), (0.560, 0.28), (0.515, 0.28), (0.500, 0.26), (0.500, 0.0)], IRON, segs=44, angle=35.0)
        turn([(0, 0.003), (0.50, 0.003), (0.50, 0.0), (0, 0.0)], SHD, segs=36)
        for i in range(6):
            a0 = tau * i / 6
            rows = []
            for k in range(6):
                r = 0.10 + 0.375 * k / 5
                sw = a0 + 0.35 * k / 5
                half = 0.24 + 0.16 * k / 5
                tw = 0.075 - 0.045 * k / 5
                rows.append([(r * cos(sw + s * half), r * sin(sw + s * half), 0.14 + s * tw + e) for s, e in ((-1, 0.0), (0, 0.008), (1, 0.0), (1, 0.007), (0, 0.015), (-1, 0.007))])
            solid(rows, STL, 50.0)
        turn([(0, 0.05), (0.105, 0.05), (0.115, 0.07), (0.115, 0.19), (0.085, 0.215), (0, 0.22)], IRON, segs=26)
        for r in [0.09 + 0.068 * k for k in range(7)]:
            ring(r, 0.0045, (0, 0, 0.285), STL, a=40, b=5)
        for i in range(4):
            a = tau * i / 4 + pi / 4
            bar((0.06 * cos(a), 0.06 * sin(a), 0.285), (0.545 * cos(a), 0.545 * sin(a), 0.285), 0.022, 0.010, STL, 0.0)
        turn([(0, 0.24), (0.085, 0.24), (0.100, 0.26), (0.100, 0.37), (0.080, 0.40), (0, 0.405)], GRN, segs=24, angle=30.0)
    bolts([(sx * 0.53, -0.056, sz * 0.53) for sx in (-1, 1) for sz in (-1, 1)], 0.018)
    pipe([(0.0, -0.40, -0.09), (0.05, -0.38, -0.40), (0.20, -0.20, -0.60), (0.22, -0.03, -0.63)], 0.012, BLK, 0.12, 8)


def chain_hoist():
    """Polispast manual amb carro, dues cadenes i ganxo."""
    box((0.52, 0.11, 0.014), (0, 0, -0.007), IRON, 0.002)
    box((0.52, 0.012, 0.13), (0, 0, -0.075), IRON, 0.002)
    box((0.52, 0.11, 0.014), (0, 0, -0.147), IRON, 0.002)
    for y in (-0.085, 0.085):
        box((0.26, 0.014, 0.20), (0, y, -0.20), GRN, 0.006)
        for x in (-0.075, 0.075):
            cyl(0.038, 0.024, (x, y * 0.55, -0.116), STL, X90, 18)
    cyl(0.017, 0.20, (0, 0, -0.265), STL, X90, 12)
    with group((0, 0, -0.385), X90):
        turn([(0, -0.085), (0.115, -0.085), (0.125, -0.07), (0.125, 0.07), (0.115, 0.085), (0, 0.085)], YEL, segs=30, angle=35.0)
        turn([(0.09, 0.09), (0.165, 0.092), (0.170, 0.10), (0.155, 0.108), (0.170, 0.116), (0.165, 0.124), (0.09, 0.126), (0.09, 0.09)], IRON, segs=32)
        for i in range(6):
            cyl(0.008, 0.010, (0.095 * cos(tau * i / 6), 0.095 * sin(tau * i / 6), 0.088), STL, segs=6)
    chain((-0.050, 0, -0.50), (-0.050, 0, -1.52), 0.0125)
    for s in (-1, 1):
        chain((s * 0.165, -0.108, -0.40), (s * 0.150, -0.108, -1.72), 0.0085)
    chain((-0.150, -0.108, -1.72), (0.0, -0.108, -1.775), 0.0085)
    chain((0.150, -0.108, -1.72), (0.0, -0.108, -1.775), 0.0085)
    turn([(0, -1.51), (0.030, -1.51), (0.042, -1.53), (0.042, -1.59), (0.022, -1.61), (0, -1.61)], YEL, (-0.050, 0, 0), segs=18)
    pipe([(-0.050, 0, -1.60), (-0.050, 0, -1.66), (0.005, 0, -1.70), (-0.010, 0, -1.775), (-0.070, 0, -1.775), (-0.105, 0, -1.715)], 0.0145, STL, 0.05, 10, taper=0.008)


def cable_tray(w=2.20):
    """Safata perforada amb feix de cables sobre dues mènsules."""
    z = -0.02
    box((w, 0.27, 0.004), (0, -0.195, z), ZNC, 0.0)
    for y in (-0.062, -0.328):
        box((w, 0.004, 0.062), (0, y, z + 0.031), ZNC, 0.0)
        box((w, 0.014, 0.004), (0, y + (0.005 if y > -0.2 else -0.005) * -1, z + 0.063), ZNC, 0.0)
    rods([((-w / 2 + 0.10 + 0.16 * i, y - 0.028, z - 0.0032), (-w / 2 + 0.10 + 0.16 * i, y + 0.028, z - 0.0032), 0.009) for i in range(int(w / 0.16)) for y in (-0.13, -0.195, -0.26)], SHD)
    for x in (-w * 0.33, w * 0.33):
        box((0.045, 0.012, 0.26), (x, -0.006, z - 0.05), IRON, 0.002)
        box((0.045, 0.35, 0.030), (x, -0.180, z - 0.020), IRON, 0.003)
        bar((x, -0.012, z - 0.155), (x, -0.26, z - 0.034), 0.020, 0.020, IRON, 0.002)
        bolts([(x, -0.015, z + 0.055), (x, -0.015, z - 0.115)], 0.010)
    rng = random.Random(9)
    mats = (BLK, BLK, RUB, GRY, BLK, RED, BLK)
    for i in range(7):
        y = -0.095 - 0.033 * i
        r = rng.uniform(0.009, 0.0155)
        pts = [(-w / 2 + w * k / 7, y + rng.uniform(-0.010, 0.010), z + 0.004 + r + (0.020 if (i + k) % 5 == 0 else 0.0)) for k in range(8)]
        pipe(pts, r, mats[i], 0.12, 7, 3)
    for x in (-w * 0.22, w * 0.12, w * 0.42):
        box((0.010, 0.245, 0.044), (x, -0.195, z + 0.024), BLK, 0.004)
    pipe([(0.45, -0.31, z + 0.03), (0.47, -0.350, z + 0.05), (0.50, -0.350, z - 0.08), (0.62, -0.345, z - 0.165), (0.74, -0.350, z - 0.05), (0.80, -0.30, z + 0.03)], 0.009, BLK, 0.06, 7)


def pipe_run(w=2.36):
    """Tres canonades de paret amb vàlvula, colze i manòmetre."""
    spec = ((0.30, 0.075, RST), (0.05, 0.055, GRY), (-0.20, 0.038, STL))
    for z, r, m in spec:
        cyl(r, w - 0.02, (0, -0.21, z), m, Y90, 22)
        for x in (-w / 2 + 0.03, w / 2 - 0.03):
            turn([(r * 0.8, -0.016), (r + 0.030, -0.016), (r + 0.030, 0.016), (r * 0.8, 0.016)], m, (x, -0.21, z), Y90, 20)
    for x in (-0.74, 0.74):
        box((0.055, 0.014, 0.78), (x, -0.007, 0.05), IRON, 0.003)
        bolts([(x, -0.018, 0.40), (x, -0.018, -0.29)], 0.012)
        for z, r, m in spec:
            box((0.045, 0.20 - r, 0.022), (x, -0.10 + r / 2, z), IRON, 0.002)
            turn([(r + 0.001, -0.018), (r + 0.010, -0.018), (r + 0.010, 0.018), (r + 0.001, 0.018)], IRON, (x, -0.21, z), Y90, 18)
    flange((0.18, -0.21, 0.30), 0.075, RST, Y90, 0.016, 8)
    gate_valve((-0.22, -0.21, 0.05), 0.052, GRN, X90, 0.105, 0.09)
    pipe([(0.42, -0.21, 0.30), (0.42, -0.30, 0.30), (0.42, -0.34, 0.18), (0.42, -0.34, -0.10), (0.42, -0.30, -0.20), (0.42, -0.21, -0.20)], 0.022, STL, 0.05, 12)
    pipe([(-0.52, -0.21, 0.35), (-0.52, -0.21, 0.42)], 0.011, BRS, 0, 8, 1)
    gauge(-0.52, -0.225, 0.465, 0.052)


# --- Restes --------------------------------------------------------------------

def flashlight():
    """Llanterna de xapa tombada: el raig surt cap a -Y (Godot +Z)."""
    with group((0, 0, 0.054), X90):
        turn([(0, -0.155), (0.020, -0.155), (0.031, -0.148), (0.032, -0.130), (0.028, -0.126), (0.030, -0.120), (0.030, 0.050), (0.034, 0.056), (0.036, 0.075), (0.052, 0.115), (0.053, 0.150), (0.056, 0.152), (0.056, 0.166), (0.048, 0.168), (0.047, 0.160)], ZNC, segs=30, angle=30.0)
        for i in range(9):
            turn([(0.030, -0.105 + 0.016 * i), (0.0325, -0.102 + 0.016 * i), (0.0325, -0.096 + 0.016 * i), (0.030, -0.093 + 0.016 * i)], RUB, segs=30)
        turn([(0, 0.158), (0.047, 0.158), (0.047, 0.161), (0.02, 0.1635), (0, 0.164)], "MAT_FlashlightLens", segs=28)
        ring(0.013, 0.003, (0, 0, -0.166), STL, X90, 16, 6)
    box((0.016, 0.040, 0.010), (0, -0.040, 0.087), BLK, 0.003)


def bone_scatter():
    """Ossos rosegats i estelles al costat dels cossos."""
    long_bone((-0.16, -0.04, 0.018), (0.06, 0.08, 0.016), 0.010, 1)
    long_bone((0.04, -0.01, 0.014), (0.17, -0.11, 0.012), 0.0075, 2)
    rng = random.Random(5)
    for i in range(9):
        x, y, a = rng.uniform(-0.2, 0.2), rng.uniform(-0.16, 0.16), rng.uniform(0, tau)
        l = rng.uniform(0.02, 0.05)
        pipe([(x, y, 0.005), (x + l * cos(a) * 0.5, y + l * sin(a) * 0.5, 0.008), (x + l * cos(a), y + l * sin(a), 0.004)], 0.0035, BONE, 0, 5, 1, taper=0.0012)
    for i in range(3):  # costelles
        with group((0.02 + 0.03 * i, 0.12, 0.008), (0, 0, 0.3 + 0.3 * i)):
            pipe([(0.10 * cos(q) - 0.06, 0.07 * sin(q), 0.002) for q in [0.3 + 2.0 * k / 7 for k in range(8)]], 0.0045, BONE, 0.02, 6, 2, taper=0.003)


def blood_pool(seed):
    """Bassal que s'ha escorregut entre les juntes: contorn irregular i gotes."""
    def build():
        rng = random.Random(seed)

        def pool(cx, cy, r, squash, n=56, h=0.0045):
            ph = rng.uniform(0, 50)
            rad = [r * (1 + 0.30 * noise.noise(Vector((cos(tau * i / n) * 1.4 + ph, sin(tau * i / n) * 1.4, 0))) + 0.16 * noise.noise(Vector((cos(tau * i / n) * 4 + ph, sin(tau * i / n) * 4, 3)))) for i in range(n)]
            rows = []
            for k, z in ((1.0, 0.0), (0.985, h * 0.7), (0.95, h), (0.5, h * 1.04), (0.03, h * 1.05)):
                rows.append([(cx + rad[i] * k * cos(tau * i / n), cy + rad[i] * k * squash * sin(tau * i / n), z) for i in range(n)])
            solid(rows, "MAT_SewerBlood", 80.0)
        pool(0.04, -0.02, 0.50, 0.66)
        pool(-0.42, 0.40, 0.085, 0.9, 24, 0.0030)
        for i in range(16):
            a, d = rng.uniform(0, tau), rng.uniform(0.60, 1.0)
            pool(cos(a) * d, sin(a) * d * 0.72, rng.uniform(0.012, 0.045), rng.uniform(0.5, 1.0), 14, 0.0025)
    return build


def cloth_scraps():
    """Parracs arrencats, rebregats a terra."""
    rng = random.Random(12)
    for i in range(4):
        a, d = tau * i / 4 + rng.uniform(-0.4, 0.4), rng.uniform(0.50, 0.80)
        w, l, ph = rng.uniform(0.20, 0.34), rng.uniform(0.14, 0.24), rng.uniform(0, 30)
        with group((cos(a) * d, sin(a) * d * 0.7, 0.0), (0, 0, rng.uniform(0, tau))):
            def fn(u, v):
                x, y = (u - 0.5) * w, (v - 0.5) * l
                e = 1 + 0.16 * noise.noise(Vector((u * 5 + ph, v * 5, 0)))
                return (x * e, y * e, 0.005 + 0.022 * (0.5 + 0.5 * noise.noise(Vector((u * 4 + ph, v * 3, 7)))) + 0.010 * abs(sin(u * 9 + v * 4 + ph)))
            sheet(fn, 14, 11, 0.003, ("MAT_FnTicking", "MAT_FnBlanketWard")[i % 2])


ASSETS = {
    "CV_SluiceGate": sluice_gate, "CV_PumpUnit": pump_unit, "CV_ValveStand": valve_stand, "CV_PipeManifold": pipe_manifold, "CV_FloorGrate": floor_grate,
    "CV_SteelLadder": steel_ladder, "CV_HatchCover": hatch_cover, "CV_BulkheadLight": bulkhead_light, "CV_HangingLamp": hanging_lamp,
    "CV_ControlCabinet": control_cabinet, "CV_JunctionBox": junction_box, "CV_ToolCart": tool_cart, "CV_Barrier": barrier, "CV_Barrel": barrel(GRN),
    "CV_Crate": crate, "CV_RubblePile": rubble(1.74, 1.63, 1.07, 3), "CV_DepthGauge": depth_gauge, "CV_ChainHoist": chain_hoist, "CV_FanUnit": fan_unit,
    "CV_EmergencyBeacon": beacon, "CV_CableTray": cable_tray, "CV_PipeRun": pipe_run,
    "CV_DoorLamp": door_lamp, "CV_SignMaintenance": sign_plate(1.9), "CV_SignCleaning": sign_plate(1.6), "CV_SignDecant": sign_plate(2.0),
    "CV_Flashlight": flashlight, "CV_BoneScatter": bone_scatter, "CV_BloodPoolA": blood_pool(501), "CV_BloodPoolB": blood_pool(521), "CV_ClothScraps": cloth_scraps,
}
