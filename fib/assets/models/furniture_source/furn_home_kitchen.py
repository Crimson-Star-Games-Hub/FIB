"""Cuina de les cases d'El Raso (CB_Kitchen*, CB_Fridge*)."""
from math import cos, pi, radians, sin, tau

from furn_lib import (add, bar, bottle, box, cyl, group, knob, loft, pipe, pull, ring, sheet, turn)
import mansion_builder_lib as L

GRN, CRM, STL, CHR = "MAT_FnFormicaGreen", "MAT_FnEnamel", "MAT_FnSteel", "MAT_FnChrome"
DARK, WOOD, IRON = "MAT_FnShadow", "MAT_FnPine", "MAT_FnIron"


def cabinet(w, open_=False):
    """Moble baix: sòcol, cos i portes de xapa pintada amb plafó."""
    box((w - 0.04, 0.50, 0.10), (0, 0.03, 0.05), DARK, 0.0)
    for s in (-1, 1):
        box((0.018, 0.56, 0.735), (s * (w / 2 - 0.009), 0.03, 0.4675), WOOD, 0.002)
    box((w - 0.036, 0.55, 0.018), (0, 0.03, 0.109), WOOD, 0.001)
    box((w - 0.036, 0.010, 0.72), (0, 0.300, 0.47), WOOD, 0.0)
    if not open_:
        box((w - 0.04, 0.008, 0.71), (0, -0.236, 0.475), DARK, 0.0)
    else:
        box((w - 0.036, 0.50, 0.016), (0, 0.04, 0.45), WOOD, 0.001)


def door(x, z, w, h, y=-0.262, rot=0.0, handle=1, mat=GRN, ajar=0.0):
    """Porta amb marc i plafó enfonsat; gira per la banda contrària al tirador."""
    hx = x - handle * w / 2
    with group((hx, y, z), (0, rot, -handle * ajar)):
        c = handle * w / 2
        m = 0.050
        for s in (-1, 1):
            box((m, 0.020, h), (c + s * (w - m) / 2, 0, 0), mat, 0.003)
            box((w - 2 * m + 0.002, 0.0195, m), (c, 0, s * (h - m) / 2), mat, 0.003)
        box((w - 2 * m + 0.004, 0.010, h - 2 * m + 0.004), (c, 0.002, 0), mat, 0.0)
        pull(c + handle * (w / 2 - 0.028), -0.010, h * 0.28 if h > 0.3 else 0, 0.11, vertical=True)


def drawer(x, z, w, h=0.135, y=-0.262, rot=0.0, mat=GRN):
    with group((x, y, z), (0, rot, 0)):
        box((w, 0.020, h), (0, 0, 0), mat, 0.004)
        pull(0, -0.010, 0, 0.11)


def worktop(w, mat="MAT_FnMarble", z=0.846, hole=None):
    """Taulell de marbre; `hole` és (x0, x1, y0, y1) per encastar-hi la pica."""
    y0, y1, t = -0.315, 0.325, 0.034
    if hole is None:
        box((w, y1 - y0, t), (0, (y0 + y1) / 2, z + t / 2), mat, 0.006, segs=3)
    else:
        a, b, c, d = hole
        box((a + w / 2, y1 - y0, t), ((a - w / 2) / 2, (y0 + y1) / 2, z + t / 2), mat, 0.004)
        box((w / 2 - b, y1 - y0, t), ((b + w / 2) / 2, (y0 + y1) / 2, z + t / 2), mat, 0.004)
        box((b - a, c - y0, t), ((a + b) / 2, (y0 + c) / 2, z + t / 2), mat, 0.004)
        box((b - a, y1 - d, t), ((a + b) / 2, (y1 + d) / 2, z + t / 2), mat, 0.004)


def kitchen_base():
    w = 1.24
    cabinet(w)
    worktop(w)
    for i in range(3):
        x = -0.405 + 0.405 * i
        drawer(x, 0.755, 0.395)
        door(x, 0.395, 0.395, 0.565, handle=1 if i != 1 else -1)
    pipe([(-0.42, -0.30, 0.812), (-0.42, -0.30, 0.80)], 0.003, CHR, 0, 6, 1)


def kitchen_base_worn():
    w = 1.24
    cabinet(w, open_=True)
    worktop(w)
    drawer(-0.405, 0.755, 0.395)
    drawer(0.0, 0.752, 0.395, rot=0.035)
    door(-0.405, 0.395, 0.395, 0.565)
    door(0.405, 0.385, 0.395, 0.565, rot=-0.045, handle=-1)
    # Buit del calaix i de la porta que falten: se'n veu l'interior
    box((0.012, 0.50, 0.70), (0.2025, 0.03, 0.475), WOOD, 0.001)
    box((0.012, 0.50, 0.70), (-0.2025, 0.03, 0.475), WOOD, 0.001)
    for x, r, h in ((-0.08, 0.06, 0.10), (0.07, 0.045, 0.15)):
        turn([(0, 0), (r, 0), (r, h), (r * 0.94, h), (r * 0.9, 0.01), (0, 0.01)], "MAT_FnCopper" if x < 0 else CRM, (x, 0.02, 0.459), segs=18)
    bottle(-0.07, 0.0, 0.120, 0.038, 0.27, tag=False)
    bottle(0.05, 0.05, 0.120, 0.034, 0.25, "MAT_FnGlassAmber")
    with group((0.62, -0.20, 0.0), (0, 0, 0.0)):
        box((0.012, 0.09, 0.06), (0.010, 0.02, 0.86), "MAT_FnCheck", 0.004)
    sheet(lambda u, v: (0.30 + 0.24 * u + 0.008 * sin(v * 8), -0.19 - 0.134 * min(1, v * 1.7) - 0.004 * sin(u * 14) * v, 0.886 - max(0.0, v - 0.59) * 0.55 + 0.004 * sin(u * 9 + v * 5)),
          12, 14, 0.004, "MAT_FnCheck")


def kitchen_sink():
    """Pica de ceràmica encastada, aixeta de pont i cortineta."""
    w = 1.24
    cabinet(w)
    a, b, c, d = -0.36, 0.22, -0.225, 0.185
    worktop(w, hole=(a, b, c, d))
    mx, my = (a + b) / 2, (c + d) / 2
    hw, hd = (b - a) / 2, (d - c) / 2

    def rr(kx, ky, z, r, n=6):
        pts = []
        for q, (sx, sy) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
            for i in range(n + 1):
                t = pi / 2 * (q + i / n)
                pts.append((mx + sx * (kx - r) + r * cos(t), my + sy * (ky - r) + r * sin(t), z))
        return pts
    P_ = "MAT_FnPorcelain"
    rings = [rr(hw + 0.02, hd + 0.02, 0.8812, 0.05), rr(hw + 0.02, hd + 0.02, 0.890, 0.05), rr(hw + 0.008, hd + 0.008, 0.8955, 0.05),
             rr(hw - 0.012, hd - 0.012, 0.888, 0.05), rr(hw - 0.022, hd - 0.022, 0.80, 0.05), rr(hw - 0.045, hd - 0.045, 0.725, 0.05), rr(0.04, 0.04, 0.715, 0.038)]
    obj = loft(rings, "Pica", P_)
    L._shade(obj, 50.0)
    add(obj)
    turn([(0, 0.002), (0.030, 0.0), (0.030, 0.004), (0, 0.006)], CHR, (mx, my, 0.716), segs=18)
    # Aixeta de pont amb dues manetes de creu
    y = 0.255
    pipe([(mx - 0.085, y, 0.95), (mx + 0.085, y, 0.95)], 0.012, CHR, 0, 12, 1)
    for s in (-1, 1):
        pipe([(mx + s * 0.085, y, 0.878), (mx + s * 0.085, y, 0.975)], 0.013, CHR, 0, 12, 1)
        turn([(0.024, 0), (0.024, 0.006), (0.014, 0.012)], CHR, (mx + s * 0.085, y, 0.880), segs=18)
        for r in (0, pi / 2):
            pipe([(mx + s * 0.085 - 0.030 * cos(r), y - 0.030 * sin(r), 0.987), (mx + s * 0.085 + 0.030 * cos(r), y + 0.030 * sin(r), 0.987)], 0.006, CHR, 0, 8, 1)
        cyl(0.011, 0.024, (mx + s * 0.085, y, 0.984), P_, segs=12, bevel=0.003)
    pipe([(mx, y, 0.95), (mx, y, 1.20), (mx, y - 0.13, 1.215), (mx, y - 0.15, 1.10)], 0.0095, CHR, 0.07, 12, 6)
    # Escorreplats amb plats i got
    for i in range(9):
        pipe([(0.29, -0.18 + 0.045 * i, 0.892), (0.56, -0.18 + 0.045 * i, 0.892)], 0.003, CHR, 0, 6, 1)
    for i in range(4):
        x = 0.33 + 0.05 * i
        with group((x, 0.0, 0.985), (0, radians(80), 0)):
            turn([(0, 0), (0.05, 0), (0.092, 0.014), (0.090, 0.018), (0.05, 0.005), (0, 0.005)], P_, segs=24)
    for s in (-1, 1):
        pipe([(0.29, s * 0.18, 0.892), (0.29, s * 0.18, 0.955), (0.56, s * 0.18, 0.955), (0.56, s * 0.18, 0.892)], 0.004, CHR, 0.02, 6, 2)
    # Portes, i cortina sota la pica
    door(0.405, 0.395, 0.395, 0.565, handle=-1)
    drawer(0.405, 0.755, 0.395)
    box((0.80, 0.020, 0.075), (-0.2025, -0.262, 0.785), GRN, 0.003)
    pipe([(-0.61, -0.268, 0.725), (0.20, -0.268, 0.725)], 0.005, CHR, 0, 8, 1)
    sheet(lambda u, v: (-0.605 + 0.80 * u, -0.272 + (0.010 + 0.010 * v) * sin(u * 62 + sin(v * 3)), 0.733 - 0.60 * v + 0.004 * sin(u * 20)), 84, 5, 0.003, "MAT_FnCheck")


def burner(x, y, z, r):
    turn([(0, 0), (r * 0.62, 0), (r * 0.66, 0.006), (r * 0.5, 0.013), (0, 0.014)], IRON, (x, y, z), segs=20)
    for i in range(4):
        a = tau * i / 4 + pi / 4
        bar((x + cos(a) * r * 0.35, y + sin(a) * r * 0.35, z + 0.026), (x + cos(a) * r * 1.35, y + sin(a) * r * 1.35, z + 0.026), 0.008, 0.008, IRON, 0.002)
        bar((x + cos(a) * r * 1.33, y + sin(a) * r * 1.33, z - 0.001), (x + cos(a) * r * 1.33, y + sin(a) * r * 1.33, z + 0.026), 0.008, 0.008, IRON, 0.0)
    ring(r * 1.33, 0.0045, (x, y, z + 0.022), IRON, a=24, b=6)


def stove(dirty=False):
    """Cuina de gas esmaltada: quatre focs, comandaments i forn amb finestra."""
    w, d = 0.60, 0.60
    for s in (-1, 1):
        for t in (-1, 1):
            cyl(0.018, 0.05, (s * 0.25, t * 0.24, 0.025), "MAT_FnBakelite", segs=12)
    box((w, d - 0.03, 0.83), (0, 0.015, 0.462), CRM, 0.010, segs=3)
    box((w + 0.02, d + 0.02, 0.026), (0, 0, 0.890), CRM, 0.010, segs=3)
    box((w - 0.05, d - 0.09, 0.004), (0, -0.005, 0.9035), "MAT_FnBlack", 0.001)
    for x, y, r in ((-0.14, -0.13, 0.058), (0.14, -0.13, 0.072), (-0.14, 0.12, 0.072), (0.14, 0.12, 0.050)):
        burner(x, y, 0.905, r)
    # Frontal amb comandaments
    box((w - 0.01, 0.026, 0.095), (0, -0.288, 0.822), CRM, 0.006)
    for i in range(5):
        x = -0.22 + 0.11 * i
        turn([(0, 0), (0.023, 0), (0.021, 0.018), (0, 0.020)], "MAT_FnBakelite", (x, -0.300, 0.822), (pi / 2, 0, 0), 18)
        box((0.006, 0.010, 0.040), (x, -0.324, 0.822), "MAT_FnBakelite", 0.002, (0, 0.5 * (i % 3) - 0.3, 0))
    # Porta del forn
    a = radians(24) if dirty else 0.0
    with group((0, -0.288, 0.245), (a, 0, 0)):
        box((w - 0.02, 0.030, 0.51), (0, 0, 0.262), CRM, 0.008, segs=3)
        box((0.36, 0.006, 0.22), (0, -0.0145, 0.29), STL, 0.002)
        box((0.32, 0.006, 0.18), (0, -0.0165, 0.29), "MAT_FnScreen", 0.001)
        for s in (-1, 1):
            cyl(0.008, 0.045, (s * 0.21, -0.034, 0.465), CHR, (pi / 2, 0, 0), 10)
        pipe([(-0.25, -0.055, 0.465), (0.25, -0.055, 0.465)], 0.010, CHR, 0, 12, 1)
    if dirty:
        box((w - 0.08, 0.006, 0.44), (0, -0.2725, 0.51), DARK, 0.0)
        for z in (0.40, 0.55):
            pipe([(-0.24, -0.280, z), (0.24, -0.280, z)], 0.004, CHR, 0, 6, 1)
        for x, y, r in ((-0.05, -0.02, 0.05), (0.20, 0.02, 0.035), (-0.22, 0.0, 0.03)):
            turn([(0, 0.0005), (r, 0.0003), (r * 0.8, 0.0025), (0, 0.003)], "MAT_FnStain", (x, y, 0.9058), segs=14)
    box((w - 0.02, 0.022, 0.165), (0, -0.284, 0.142), CRM, 0.006)
    pull(0, -0.295, 0.17, 0.16)
    # Barana i esquena
    box((w, 0.020, 0.045), (0, 0.288, 0.922), CRM, 0.006)


def wall_cabinet():
    """Armari alt: dues portes i una de vidre amb gots."""
    w, h, d = 1.20, 0.66, 0.34
    for s in (-1, 1):
        box((0.018, d, h), (s * (w / 2 - 0.009), -d / 2, h / 2), GRN, 0.003)
    for z in (0.009, h - 0.009):
        box((w - 0.034, d - 0.002, 0.018), (0, -d / 2, z), GRN, 0.002)
    box((w - 0.034, 0.008, h - 0.03), (0, -0.006, h / 2), WOOD, 0.0)
    box((w - 0.034, d - 0.04, 0.014), (0, -d / 2 + 0.015, 0.33), WOOD, 0.001)
    box((w + 0.012, d + 0.022, 0.016), (0, -d / 2 - 0.007, h + 0.008), GRN, 0.005)
    for x, k in ((-0.40, 1), (0.40, -1)):
        door(x, h / 2, 0.392, h - 0.012, y=-d - 0.011, handle=k)
    m = 0.045
    y = -d - 0.011
    for s in (-1, 1):
        box((m, 0.020, h - 0.012), (s * (0.392 - m) / 2, y, h / 2), GRN, 0.003)
        box((0.392 - 2 * m + 0.002, 0.0195, m), (0, y, h / 2 + s * (h - 0.012 - m) / 2), GRN, 0.003)
    box((0.392 - 2 * m + 0.004, 0.004, h - 2 * m), (0, y, h / 2), "MAT_FnGlassDirty", 0.0)
    pull(0.168, y - 0.010, h * 0.28, 0.11, vertical=True)
    for i, (x, yy, r, hh) in enumerate(((-0.10, -0.20, 0.032, 0.11), (-0.02, -0.17, 0.032, 0.11), (0.07, -0.21, 0.032, 0.11), (0.0, -0.10, 0.05, 0.14))):
        turn([(0, 0), (r * 0.8, 0), (r, hh), (r * 0.94, hh), (r * 0.74, 0.008), (0, 0.008)], "MAT_FnPorcelain" if i % 2 else "MAT_FnGlassAmber", (x, yy, 0.3375), segs=16)
    for i in range(5):
        turn([(0, 0), (0.05, 0), (0.095, 0.014), (0.093, 0.018), (0, 0.006)], "MAT_FnPorcelain", (0.0, -0.19, 0.0185 + i * 0.012), segs=22)


def fridge_shell():
    """Nevera de cantons rodons dels cinquanta."""
    n, W, H = 8, 0.64, 1.62

    def section(k, y, z0=0.12):
        r = 0.095
        w2, h2 = W / 2 * k, H * k
        zc = z0 + H / 2
        pts = []
        for q, (sx, sz) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
            for i in range(n + 1):
                t = pi / 2 * (q + i / n)
                pts.append((sx * (w2 - r) + r * cos(t), y, zc + sz * (h2 / 2 - r) + r * sin(t)))
        return pts
    return section


def fridge(broken=False):
    sec = fridge_shell()
    body = loft([sec(0.97, 0.335), sec(1.0, 0.315), sec(1.0, -0.215), sec(0.985, -0.222)], "Cos", CRM)
    L._shade(body, 40.0)
    add(body)
    for s in (-1, 1):
        for t in (-0.16, 0.26):
            cyl(0.020, 0.126, (s * 0.24, t, 0.063), "MAT_FnBakelite", segs=12)
    box((0.50, 0.40, 0.07), (0, 0.05, 0.095), DARK, 0.004)
    gasket = loft([sec(0.965, -0.221), sec(0.965, -0.236)], "Goma", "MAT_FnRubber")
    add(gasket)

    def leaf():
        door_ = loft([sec(1.0, -0.237), sec(1.0, -0.275), sec(0.985, -0.296), sec(0.95, -0.306), sec(0.80, -0.312)], "Porta", CRM)
        L._shade(door_, 60.0)
        add(door_)
        box((0.020, 0.010, 0.30), (0.262, -0.311, 1.10), STL, 0.004)
        pipe([(0.262, -0.312, 1.22), (0.262, -0.348, 1.20), (0.262, -0.350, 1.02), (0.262, -0.312, 0.99)], 0.011, CHR, 0.03, 12)
        # Franja cromada i placa de la marca
        box((0.50, 0.006, 0.010), (-0.02, -0.313, 1.42), CHR, 0.002)
        box((0.13, 0.007, 0.034), (-0.16, -0.3135, 1.50), CHR, 0.004)
    if not broken:
        leaf()
    else:
        box((0.56, 0.006, 1.50), (0, -0.2375, 0.93), "MAT_FnPlastic", 0.02)
        box((0.50, 0.006, 1.42), (0, -0.2400, 0.93), DARK, 0.02)
        for z in (0.55, 0.85, 1.15):
            for i in range(5):
                pipe([(-0.245, -0.246 - 0.006 * i, z), (0.245, -0.246 - 0.006 * i, z)], 0.0028, CHR, 0, 5, 1)
        with group((-0.32, -0.236, 0), (0, radians(2.5), -radians(27))):
            with group((0.32, 0.236, 0)):
                leaf()
                box((0.52, 0.010, 1.44), (0, -0.234, 0.93), "MAT_FnPlastic", 0.004)
                for z in (0.45, 0.80, 1.15):
                    box((0.46, 0.055, 0.05), (0, -0.203, z), "MAT_FnPlastic", 0.008)
    for z in (0.22, 1.64):
        cyl(0.010, 0.05, (-0.325, -0.24, z), CHR, segs=10)


def pot():
    """Olla d'esmalt amb tapa, nanses i cullerot."""
    turn([(0, 0), (0.115, 0), (0.128, 0.010), (0.130, 0.155), (0.136, 0.160), (0.133, 0.164), (0, 0.164)], CRM, segs=32)
    ring(0.1335, 0.0042, (0, 0, 0.161), "MAT_FnEnamelBlue", a=36, b=6)
    turn([(0.127, 0.166), (0.126, 0.172), (0.10, 0.190), (0.05, 0.200), (0, 0.203)], CRM, segs=32)
    turn([(0, 0.200), (0.012, 0.200), (0.010, 0.214), (0.020, 0.224), (0.017, 0.236), (0, 0.239)], "MAT_FnBakelite", segs=16)
    for s in (-1, 1):
        pipe([(s * 0.126, -0.035, 0.125), (s * 0.170, -0.030, 0.130), (s * 0.170, 0.030, 0.130), (s * 0.126, 0.035, 0.125)], 0.0065, "MAT_FnEnamelBlue", 0.02, 8)


def pan():
    """Paella de ferro amb mànec foradat."""
    turn([(0, 0), (0.105, 0), (0.140, 0.040), (0.144, 0.043), (0.139, 0.044), (0.104, 0.007), (0, 0.006)], IRON, segs=32)
    pipe([(0, 0.130, 0.036), (0, 0.19, 0.052), (0, 0.31, 0.066)], 0.0085, IRON, 0.05, 8)
    ring(0.014, 0.0042, (0, 0.324, 0.068), IRON, (0.12, 0, 0), 16, 6)


ASSETS = {"CB_KitchenBase": kitchen_base, "CB_KitchenBaseWorn": kitchen_base_worn, "CB_KitchenSink": kitchen_sink,
          "CB_KitchenStove": stove, "CB_KitchenStoveDirty": lambda: stove(True), "CB_WallCabinet": wall_cabinet,
          "CB_Fridge": fridge, "CB_FridgeBroken": lambda: fridge(True), "CB_Pot": pot, "CB_Pan": pan}
