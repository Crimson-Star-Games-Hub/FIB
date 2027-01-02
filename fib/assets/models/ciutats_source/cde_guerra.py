"""Confederació de l'Ebre, defensa de la presa: metralladora muntada i el seu trípode.

Van al mateix origen. L'arma (`CDE_Metralladora`) gira sobre l'eix vertical i el trípode no es mou.
L'arma és una peça de taller, no cap model real: canó de tub amb camisa foradada, caixa de planxa soldada i un
escut fet amb porta de quadre elèctric. El canó mira a -Y i l'espitllera de mira és l'únic forat de l'escut.
"""
from cde_parts import *  # noqa: F401,F403

AXLE, MUZZLE = 1.04, -1.42
# Escut: mitja amplada, cotes de baix i de dalt, pla i gruix
SW, S0, S1, SY, ST = 0.56, 0.70, 1.62, -0.42, 0.014
# Espitllera: mitja amplada i cotes
LW, L0, L1 = 0.10, 1.00, 1.30


def rod(a, b, r, mat, segs=10):
    """Barra rodona entre dos punts."""
    a, b = Vector(a), Vector(b)
    cyl(r, (b - a).length, (a + b) / 2, mat, (b - a).to_track_quat("Z", "Y").to_euler(), segs)


@asset("CDE_Metralladora", "Metralladora de la presa amb escut", "infra", "cde", budget=9000)
def metralladora():
    """Part que gira: eix a z = 1,04, boca del canó a y = -1,42 i escut d'1,12 × 0,92 m amb una espitllera de 20 × 30 cm."""
    # Forquilla i eix de gir
    cyl(0.055, 0.20, (0, 0, AXLE - 0.24), GREEND, AXIS["z"], 16)
    for s in (-1, 1):
        box((0.018, 0.16, 0.26), (s * 0.096, 0, AXLE - 0.05), GREEND, 0.004)
        cyl(0.030, 0.030, (s * 0.118, 0, AXLE), ORANGE, AXIS["x"], 10)
    box((0.21, 0.16, 0.03), (0, 0, AXLE - 0.165), GREEND, 0.004)
    # Caixa de mecanismes: cos, tapa amb frontissa i cargols
    box((0.13, 0.66, 0.15), (0, 0.02, AXLE), DARK, 0.008)
    box((0.142, 0.34, 0.045), (0, -0.04, AXLE + 0.092), GREEND, 0.008)
    cyl(0.011, 0.15, (0, -0.215, AXLE + 0.100), IRON, AXIS["x"], 8)
    for y in (-0.24, -0.08, 0.10, 0.28):
        for s in (-1, 1):
            cyl(0.010, 0.016, (s * 0.069, y, AXLE - 0.045), IRON, AXIS["x"], 6)
    # Canó amb camisa foradada, anelles i boca cònica
    cyl(0.017, 1.10, (0, -0.86, AXLE + 0.01), DARK, AXIS["y"], 12)
    cyl(0.037, 0.84, (0, -0.73, AXLE + 0.01), GREEND, AXIS["y"], 16)
    for y in (-0.33, -0.60, -0.87, -1.14):
        cyl(0.043, 0.026, (0, y, AXLE + 0.01), IRON, AXIS["y"], 16)
    for i in range(7):
        y = -0.42 - i * 0.108
        for k in range(6):
            a = tau * k / 6 + (i % 2) * tau / 12
            box((0.020, 0.052, 0.020), (0.029 * cos(a), y, AXLE + 0.01 + 0.029 * sin(a)), "MAT_Charcoal", 0.0, rot=(0, -a, 0))
    turn([(0.016, 0), (0.026, 0), (0.044, 0.13), (0.039, 0.13), (0.021, 0.02), (0.016, 0)], IRON, (0, MUZZLE + 0.13, AXLE + 0.01), AXIS["y"], 14)
    # Mira: alça amb pala i punt a la camisa
    box((0.010, 0.014, 0.060), (0, -1.12, AXLE + 0.075), IRON, 0.0)
    for s in (-1, 1):
        box((0.008, 0.030, 0.050), (s * 0.018, -1.12, AXLE + 0.070), IRON, 0.0)
    box((0.046, 0.012, 0.080), (0, 0.20, AXLE + 0.115), IRON, 0.0)
    # Empunyadures de pala i gallet
    for s in (-1, 1):
        rod((s * 0.045, 0.345, AXLE - 0.02), (s * 0.095, 0.44, AXLE - 0.02), 0.012, IRON, 8)
        cyl(0.019, 0.15, (s * 0.095, 0.445, AXLE - 0.005), "MAT_KcPlanks", AXIS["z"], 10)
    box((0.07, 0.014, 0.05), (0, 0.362, AXLE - 0.01), ORANGE, 0.003)
    # Calaix de la cinta a l'esquerra i cinta de bales que hi puja
    box((0.19, 0.30, 0.23), (-0.205, -0.03, AXLE - 0.15), GREEN, 0.010)
    box((0.205, 0.315, 0.022), (-0.205, -0.03, AXLE - 0.030), GREEND, 0.004)
    box((0.05, 0.24, 0.03), (-0.085, -0.03, AXLE - 0.16), GREEND, 0.0)
    for i in range(9):
        t = i / 8
        x, z = -0.20 + 0.125 * t, AXLE + 0.012 + 0.052 * sin(pi * t * 0.72)
        cyl(0.0085, 0.085, (x, -0.02, z), BRASS, AXIS["y"], 8)
        cyl(0.0050, 0.030, (x, -0.077, z), DARK, AXIS["y"], 6)
    # Escut: quatre planxes al voltant de l'espitllera, plecs laterals, marc i reblons
    for u0, u1, z0, z1 in ((-SW, -LW, S0, S1), (LW, SW, S0, S1), (-LW, LW, S0, L0), (-LW, LW, L1, S1)):
        box((u1 - u0, ST, z1 - z0), ((u0 + u1) / 2, SY, (z0 + z1) / 2), GREEN, 0.0)
    for s in (-1, 1):
        box((0.020, 0.13, S1 - S0 - 0.02), (s * (SW + 0.004), SY + 0.062, (S0 + S1) / 2), GREEND, 0.004)
        for z in (0.78, 1.00, 1.22, 1.44, 1.56):
            cyl(0.013, 0.020, (s * (SW - 0.06), SY - 0.011, z), IRON, AXIS["y"], 6)
        rod((s * 0.11, -0.16, AXLE - 0.10), (s * 0.34, SY + 0.005, AXLE - 0.16), 0.014, GREEND, 8)
        rod((s * 0.11, -0.10, AXLE + 0.05), (s * 0.34, SY + 0.005, AXLE + 0.26), 0.014, GREEND, 8)
    for z in (L0 - 0.012, L1 + 0.012):
        box((2 * LW + 0.05, 0.026, 0.024), (0, SY - 0.012, z), GREEND, 0.0)
    for s in (-1, 1):
        box((0.024, 0.026, L1 - L0), (s * (LW + 0.012), SY - 0.012, (L0 + L1) / 2), GREEND, 0.0)
    # Encara hi ha el senyal de risc elèctric de la porta d'on ve la planxa
    add(flat("s", [(-0.43, 1.33), (-0.21, 1.33), (-0.32, 1.52)], -SY + ST / 2, -SY + ST / 2 + 0.004, ORANGE, "Triangle"))
    add(flat("s", [(-0.325, 1.46), (-0.295, 1.46), (-0.315, 1.425), (-0.290, 1.425), (-0.335, 1.355), (-0.322, 1.405), (-0.345, 1.405)], -SY + ST / 2 + 0.003, -SY + ST / 2 + 0.007, DARK, "Llamp"))
    inventory_plate("s", 0.33, -SY + ST / 2, 0.84, "CE-0417", 0.05)
    # Dues abonyegadures de bala
    for x, z in ((0.27, 1.37), (0.41, 1.12), (-0.24, 0.90)):
        cyl(0.017, 0.012, (x, SY - 0.008, z), ZN, AXIS["y"], 8)
    solid((SW - LW, 0.05, S1 - S0), (-(SW + LW) / 2, SY, (S0 + S1) / 2))
    solid((SW - LW, 0.05, S1 - S0), ((SW + LW) / 2, SY, (S0 + S1) / 2))
    solid((2 * LW, 0.05, L0 - S0), (0, SY, (S0 + L0) / 2))
    solid((2 * LW, 0.05, S1 - L1), (0, SY, (L1 + S1) / 2))
    solid((0.16, 0.66, 0.24), (0, 0.02, AXLE))
    anchor("muzzle", (0, MUZZLE, AXLE + 0.01))
    anchor("npc", (0, 0.74, 0), 180)


@asset("CDE_MetralladoraPeu", "Trípode de la metralladora i caixes de munició", "infra", "cde", budget=6000)
def metralladora_peu():
    """Trípode de tub de 0,80 m amb sacs a les potes, i dues caixes de cinta obertes a mà dreta del tirador."""
    top = 0.80
    cyl(0.070, 0.14, (0, 0, top - 0.06), GREEN, AXIS["z"], 16)
    cyl(0.085, 0.022, (0, 0, top + 0.004), IRON, AXIS["z"], 16)
    for a in (radians(-90), radians(40), radians(140)):
        foot = (0.72 * cos(a), 0.72 * sin(a), 0.03)
        rod((0.05 * cos(a), 0.05 * sin(a), top - 0.07), foot, 0.024, GREEN, 10)
        rod((0.0, 0.0, 0.36), (0.44 * cos(a), 0.44 * sin(a), 0.315), 0.012, GREEND, 6)
        box((0.16, 0.16, 0.022), (foot[0], foot[1], 0.011), GREEND, 0.004)
        # Dos sacs travessats sobre cada pota
        for i, r in enumerate((0.50, 0.63)):
            cushion((0.46, 0.24, 0.13), (r * cos(a), r * sin(a), 0.19 - 0.115 * i), "MAT_KcSandbag", 0.05, (0, 0, a + pi / 2), seed=i)
    cyl(0.022, 0.42, (0, 0, 0.53), GREEND, AXIS["z"], 10)
    for x, y, turn_, open_ in ((0.60, 0.56, 0.3, True), (0.80, 0.24, -0.15, False)):
        belt_box(x, y, turn_, open_)
    solid((0.30, 0.30, 0.78), (0, 0, 0.40))
    solid((0.45, 0.55, 0.28), (0.70, 0.40, 0.14))


def belt_box(x, y, yaw, opened):
    """Caixa de cinta: cos de planxa, nansa i, si és oberta, la cinta que en surt."""
    n = len(P)
    box((0.17, 0.32, 0.20), (0, 0, 0.10), GREEN, 0.008)
    for z in (0.05, 0.15):
        box((0.178, 0.328, 0.012), (0, 0, z), GREEND, 0.0)
    if opened:
        box((0.012, 0.32, 0.17), (0.095, 0, 0.275), GREEN, 0.003)
        for i in range(8):
            t = i / 7
            cyl(0.0085, 0.085, (0.06 - 0.20 * t, 0.02, 0.212 + 0.035 * sin(pi * t) - 0.10 * max(0, t - 0.6)), BRASS, AXIS["y"], 8)
    else:
        box((0.176, 0.326, 0.018), (0, 0, 0.209), GREEND, 0.004)
        rod((0, -0.07, 0.235), (0, 0.07, 0.235), 0.007, IRON, 6)
        for s in (-1, 1):
            rod((0, s * 0.07, 0.215), (0, s * 0.07, 0.237), 0.006, IRON, 6)
    L_turn(P[n:], x, y, yaw)


def L_turn(objs, x, y, yaw):
    """Gira i desplaça un grup de peces ja fetes."""
    from mathutils import Matrix
    m = Matrix.Translation((x, y, 0)) @ Matrix.Rotation(yaw, 4, "Z")
    for obj in objs:
        obj.data.transform(m @ obj.matrix_world)
        obj.matrix_world = Matrix.Identity(4)
