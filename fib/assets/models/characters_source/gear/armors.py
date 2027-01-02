"""Receptes de les sis armadures. Ordre de capes: jupa, plaques, corretges, ferros."""
import math

import numpy as np

from fittings import CHEST, SIDES, belt, chain, dents, jerkin, knees, lacing, limb_straps, outline, pouch, shoulder, shoulder_straps, side_straps
from gear_kit import smooth


def carrier(g):
    """Armilla antibales amb portacarregadors."""
    t = g.rig.torso
    front = [(0.22, -38, 38), (0.52, -43, 43), (0.66, -41, 41), (0.78, -33, 33), (0.90, -31, 31)]
    rear = [(0.20, 140, 220), (0.55, 137, 223), (0.72, 142, 218), (0.92, 149, 211)]
    # Vores i plecs de la funda; la placa de dins queda plana.
    sag = lambda x, y: 0.0016 * math.sin(y * 75 + 2 * math.sin(x * 40)) * float(smooth(0.045, 0.085, abs(x)))
    g.sheet("cordura", t, front, 0.024, 0.021, 18, 16, sag, corner=0.022, bevel=0.007, scoop=0.07)
    g.sheet("cordura", t, rear, 0.024, 0.019, 18, 14, sag, corner=0.022, bevel=0.007, scoop=0.03)
    for s in (-1, 1):
        lo, hi = sorted((s * 33, s * 147))
        g.sheet("cordura", t, [(0.23, lo, hi), (0.47, lo, hi)], 0.023, 0.011, 18, 8, lambda x, y: 0.0022 * math.sin(x * 70 + 9 * math.sin(y * 30)), corner=0.004, bevel=0.005)
        for h in (0.29, 0.40):
            molle(g, t, h, lo, hi, 0.0345)
    shoulder_straps(g, "cordura", 0.046, 0.102, 0.022, 0.012, 14, 166, bevel=0.005)
    for h in (0.52, 0.59, 0.66):
        molle(g, t, h, -37, 37, 0.0455)
        molle(g, t, h, 143, 217, 0.0435)
    for a in (-25, 0, 25):
        pouch(g, "cordura", a, 0.355, 0.064, 0.130, 0.024, 0.046)
    pouch(g, "cordura", -21, 0.62, 0.060, 0.080, 0.016, 0.048)
    pouch(g, "cordura", 80, 0.34, 0.085, 0.115, 0.032, 0.036)
    pouch(g, "cordura", 180, 0.40, 0.190, 0.140, 0.032, 0.045)
    # Sivelles de polímer als tirants.
    for s in (-1, 1):
        lo, hi = sorted((s * 0.056, s * 0.092))
        g.sheet("webbing", g.rig.over, [(lo, 24, 78), (hi, 24, 78)], 0.0345, 0.003, 10, 1, None, "skin", corner=0.003, bevel=0.0015)
        lo, hi = sorted((s * 0.052, s * 0.096))
        g.sheet("polymer", g.rig.over, [(lo, 38, 50), (hi, 38, 50)], 0.0375, 0.006, 4, 3, None, "skin", corner=0.004)
    # Ràdio amb botons i antena.
    g.plate_row("polymer", t, 22, 0.645, 0.050, 0.098, 0.048, 0.028, nu=4, nv=5, corner=0.006)
    for k in range(4):
        g.plate_row("steel", t, 22, 0.605 + 0.016 * k, 0.026, 0.0028, 0.0755, 0.0012, nu=2, nv=1, corner=0.001)
    c = t.at(27, 0.72, 0.062)
    g.lathe("polymer", t.at(17, 0.725, 0.062), [0, 1, 0], [(0.006, -0.01), (0.006, 0.008), (0.0, 0.009)], 10, CHEST)
    g.tube("polymer", [c + np.array([0.002 * k, 0.022 * k, 0]) for k in range(8)], lambda q: 0.0048 - 0.0015 * q, 7, CHEST)


def molle(g, t, h, lo, hi, off):
    """Cinta cosida cada 38 mm: entre punt i punt fa una baga."""
    tall = 0.5 * 0.025 / (g.rig.neck - g.rig.hip)
    n = max(int(abs(hi - lo) * 0.15 * math.pi / 180 / 0.019), 6)
    g.sheet("webbing", t, [(h - tall, lo, hi), (h + tall, lo, hi)], off, 0.0022, n, 1, lambda x, y: 0.0020 * abs(math.sin(x * math.pi / 0.038)), corner=0, bevel=0.0012)


def scrap(g):
    """Ferralla: capó de cotxe, planxes rovellades i una espatllera de pneumàtic."""
    t = g.rig.torso
    jerkin(g, "leather_dark")
    # Ventre: tres làmines encavalcades de dalt cap avall.
    for k, (mat, a, b) in enumerate((("rust", -50, 46), ("steel", -47, 52), ("rust", -52, 48))):
        h = 0.10 + 0.115 * k
        rows = [(h, a + 3 * k, b - 2), (h + 0.145, a, b)]
        g.sheet(mat, t, rows, 0.029 + 0.0035 * k, 0.0028, 14, 4, dents(20 + k, 0.004), corner=0.007, turn=0.4 * k)
        g.bolts("steel", t, [(a + 7, h + 0.085), (b - 7, h + 0.085)], 0.032 + 0.0035 * k, 0.0052)
    # Pit: mig capó pintat amb el nervi de la carrosseria i mitja planxa a sobre.
    hood = [(0.43, -52, 20), (0.58, -56, 22), (0.72, -50, 22), (0.80, -40, 20), (0.89, -37, 12)]
    fold = lambda x, y: dents(4, 0.003)(x, y) + 0.0055 * float(np.exp(-((x + 0.075 + 0.10 * (y - g.rig.y(0.62))) / 0.007) ** 2))
    g.sheet("car_paint", t, hood, 0.0365, 0.003, 26, 12, fold, corner=0.010)
    plate = [(0.41, 2, 53), (0.60, -3, 57), (0.73, 2, 50), (0.83, 10, 40), (0.87, 14, 37)]
    g.sheet("steel", t, plate, 0.0425, 0.003, 14, 11, dents(6, 0.005), corner=0.006, turn=0.9)
    # Cordó de soldadura que els uneix.
    seam = [t.at(float(np.interp(h, [0.41, 0.60, 0.73, 0.83], [2, -3, 2, 10])), h, 0.0425 + 0.001 * math.sin(h * 500)) for h in np.linspace(0.43, 0.82, 34)]
    g.tube("rust", seam, lambda q: 0.0036 + 0.0013 * math.sin(q * 150), 6)
    g.bolts("steel", t, [(-46, 0.47), (-50, 0.60), (-44, 0.73), (-33, 0.85), (-14, 0.46)], 0.040, 0.0062)
    g.bolts("rust", t, [(46, 0.45), (50, 0.60), (43, 0.73), (33, 0.83)], 0.046, 0.0062)
    patch = [(0.50, 16, 40), (0.64, 20, 42)]
    g.sheet("painted", t, patch, 0.0480, 0.0026, 7, 5, dents(8, 0.003), corner=0.004, turn=0.5)
    g.rivets("steel", t, outline(patch, 3, 3), 0.051, 0.0036)
    spine = [(0.16, 138, 224), (0.50, 130, 230), (0.74, 138, 222), (0.90, 150, 210)]
    g.sheet("rust", t, spine, 0.0300, 0.003, 15, 12, dents(5, 0.006), corner=0.014, scoop=0.03)
    g.sheet("steel", t, [(0.52, 142, 200), (0.66, 140, 204)], 0.0365, 0.0026, 11, 4, dents(9, 0.003), corner=0.005, turn=-0.3)
    g.bolts("steel", t, outline(spine, 5, 5) + [(147, 0.59), (198, 0.59)], 0.0345)
    side_straps(g, "leather", (0.26, 0.38, 0.54), 0.028, a0=40, a1=138, off=0.0255, at=14)
    for s in (-1, 1):
        lo, hi = sorted((s * 0.060, s * 0.094))
        g.sheet("leather", g.rig.over, [(lo, 14, 166), (hi, 14, 166)], 0.0255, 0.004, 24, 1, None, "skin", corner=0, bevel=0.002)
        g.buckle("steel", g.rig.over, 50, s * 0.077, 0.030, 0.044, 0.0300, "skin")
    belt(g, "leather", 0.075, 0.046, 0.0305, "steel")
    chain(g, "steel", [t.at(a, 0.055 - 0.075 * math.sin((a - 12) / 56 * math.pi), 0.040) for a in range(12, 69, 4)])
    # Espatllera esquerra de pneumàtic, i la dreta, un parafang.
    tyre_shoulder(g, "l", 3)
    arm = g.rig.limbs["upperarm_r"]
    for k in range(3):
        h, bind = -0.30 + 0.21 * k, shoulder("r", k)
        g.sheet(("car_paint", "steel", "rust")[k], arm, [(h, -70 - 6 * k, 74), (h + 0.16, -84, 86), (h + 0.27, -80, 80)], 0.033 - 0.0040 * k, 0.003, 13, 6, dents(30 + k, 0.005), bind, corner=0.010, turn=k)
        g.bolts("steel", arm, [(-58, h + 0.10), (60, h + 0.10)], 0.0365 - 0.0040 * k, 0.0050, bind)
    g.sheet("leather", arm, [(0.20, -180, 180), (0.32, -180, 180)], 0.018, 0.003, 14, 1, None, bind, corner=0, bevel=0.002)
    fore, low = g.rig.limbs["forearm_r"], {"lowerarm_r": 1.0}
    wave = lambda x, y: 0.0030 * math.sin(x * 420)
    g.sheet("corrugated", fore, [(0.12, -96, 92), (0.86, -84, 78)], 0.021, 0.0024, 40, 2, wave, low, corner=0.006)
    limb_straps(g, "leather", "forearm", (0.28, 0.72), "lowerarm_%s", 0.0265, 0.003, 0.024, "steel", 20, "r")
    bind = {"lowerarm_l": 1.0}
    g.sheet("leather", g.rig.limbs["forearm_l"], [(0.20, -155, 155), (0.86, -150, 150)], 0.0235, 0.0042, 18, 5, None, bind, corner=0.012, bevel=0.0022)
    limb_straps(g, "leather_dark", "forearm", (0.34, 0.72), "lowerarm_%s", 0.0280, 0.0028, 0.020, "steel", 30, "l")
    knees(g, "rust", "leather")


def tread_cells(frame, rows, lo, hi, pitch, gap=0.0045, slant=0.0):
    """Cel·les de la banda de roda: `rows` (alçada baixa, alta, desfasament, inclinació)."""
    out = []
    for low, high, shift, lean in rows:
        per = abs(frame.meters(1.0, (low + high) / 2)[0])
        step = pitch / per
        air, tilt = gap / per / 2, lean / per
        a = lo + step * (0.5 + shift)
        while a + step / 2 + abs(tilt) < hi:
            l, r = a - step / 2 + air, a + step / 2 - air
            if l - abs(tilt) > lo:
                out.append([(l - tilt, low), (r - tilt, low), (r + tilt, high), (l + tilt, high)])
            a += step
    return out


def tyre_band(g, frame, low, high, lo, hi, off, bind="trunk", pitch=0.034, nu=20, tall=0.0078):
    """Tros de pneumàtic: carcassa, nervi central i tacs a banda i banda."""
    g.sheet("rubber", frame, [(low, lo, hi), (high, lo, hi)], off, 0.0055, nu, 1, None, bind, corner=0.004, bevel=0.002)
    q = lambda f: low + (high - low) * f
    air = 0.0045 / abs(frame.meters(1.0, high)[0]) + 1.2
    rows = [(q(0.07), q(0.34), 0.0, 0.0035), (q(0.40), q(0.60), 0.5, -0.003), (q(0.66), q(0.93), 0.0, 0.0035)]
    g.blocks("rubber", frame, tread_cells(frame, rows, lo + air, hi - air, pitch), off + 0.0053, tall, bind)


def tyre_shoulder(g, s, count):
    arm = g.rig.limbs["upperarm_" + s]
    for k in range(count):
        h, bind = -0.30 + 0.21 * k, shoulder(s, k)
        tyre_band(g, arm, h, h + 0.27, -84, 84, 0.0315 - 0.0045 * k, bind, 0.029, 12)
        g.bolts("steel", arm, [(-72, h + 0.135), (72, h + 0.135)], 0.0430 - 0.0045 * k, 0.0046, bind)
    g.sheet("leather", arm, [(0.22, -180, 180), (0.34, -180, 180)], 0.018, 0.003, 14, 1, None, bind, corner=0, bevel=0.002)


def tyre(g):
    """Bandes de pneumàtic encavalcades i cosides amb filferro."""
    t = g.rig.torso
    jerkin(g, "leather_dark")
    for k in range(5):
        h = 0.085 + 0.142 * k
        wide = (86, 86, 86, 84, 54)[k]
        for turn in (0, 180):
            w = wide if turn == 0 or k < 4 else 50
            tyre_band(g, t, h, h + 0.155, turn - w, turn + w, 0.0285 + 0.0022 * (k % 2) + 0.0012 * k)
    for s in (-1, 1):
        lacing(g, "steel", t, s * 80, s * 100, 0.11, 0.62, 7, 0.0445, radius=0.0014, eyelet="steel")
    for s in (-1, 1):
        lo, hi = sorted((s * 0.052, s * 0.102))
        g.sheet("rubber", g.rig.over, [(lo, 16, 164), (hi, 16, 164)], 0.026, 0.006, 16, 1, None, "skin", corner=0.004, bevel=0.002)
        cells = [[(a, s * 0.057), (a + 8, s * 0.057), (a + 8, s * 0.097), (a, s * 0.097)] for a in range(30, 150, 13)]
        g.blocks("rubber", g.rig.over, cells, 0.0315, 0.0045, "skin")
        g.bolts("steel", g.rig.over, [(20, s * 0.077), (26, s * 0.065), (26, s * 0.089)], 0.0320, 0.0050, "skin")
    for s in SIDES:
        tyre_shoulder(g, s, 3)
        shin, bind = g.rig.limbs["calf_" + s], {"calf_" + s: 1.0}
        for k in range(3):
            h = 0.20 + 0.165 * k
            tyre_band(g, shin, h, h + 0.18, -66, 66, 0.058 - 0.0015 * k, bind, 0.033, 10)
        for h in (0.25, 0.60):
            g.sheet("leather", shin, [(h, -180, 180), (h + 0.055, -180, 180)], 0.054, 0.003, 14, 1, bind=bind, corner=0, bevel=0.0018)
    belt(g, "leather", 0.075, 0.046, 0.0465)


def leather(g):
    """Cuirassa de cuir bullit amb làmines, faldellí de tires i braçals."""
    t = g.rig.torso
    jerkin(g, "padding", 0.019, 0.004)
    # Pitral de dues meitats, cordat al mig.
    pecs = lambda x, y: 0.0060 * float(np.exp(-((abs(x) - 0.085) / 0.050) ** 2 - ((y - g.rig.y(0.66)) / 0.055) ** 2))
    for s in (-1, 1):
        rows = [(h, *sorted((s * a, s * b))) for h, a, b in ((0.47, 4, 78), (0.56, 4, 78), (0.68, 4, 64), (0.78, 5, 47), (0.90, 12, 40))]
        g.sheet("leather", t, rows, 0.0335, 0.0055, 9, 11, pecs, corner=0.016, bevel=0.0025)
        rows = [(h, *sorted((180 + s * a, 180 + s * b))) for h, a, b in ((0.47, 3, 78), (0.58, 3, 76), (0.74, 3, 52), (0.90, 6, 36))]
        g.sheet("leather", t, rows, 0.0320, 0.0055, 8, 8, None, corner=0.016, bevel=0.0025)
    lacing(g, "leather_dark", t, -9, 9, 0.50, 0.79, 6, 0.0415, radius=0.0021)
    lacing(g, "leather_dark", t, 173, 187, 0.50, 0.84, 6, 0.0395, radius=0.0021)
    # Ventre: quatre làmines que s'encavalquen i deixen doblegar-se.
    for k in range(4):
        h = 0.105 + 0.088 * k
        for turn, w in ((0, 84), (180, 84)):
            g.sheet("leather", t, [(h, turn - w, turn + w), (h + 0.118, turn - w, turn + w)], 0.0265 + 0.0022 * k, 0.0045, 17, 2, None, corner=0.012, bevel=0.0022)
            g.rivets("brass", t, [(turn + a, h + 0.076) for a in (-74, -36, 36, 74)], 0.0310 + 0.0022 * k, 0.0040)
    side_straps(g, "leather_dark", (0.20, 0.34, 0.50), 0.024, 66, 114, 0.0395, buckle="brass")
    for s in (-1, 1):
        lo, hi = sorted((s * 0.046, s * 0.106))
        g.sheet("leather", g.rig.over, [(lo, 16, 166), (hi, 16, 166)], 0.0245, 0.006, 17, 2, None, "skin", corner=0.006, bevel=0.0025)
        lo, hi = sorted((s * 0.064, s * 0.088))
        g.sheet("leather_dark", g.rig.over, [(lo, 18, 74), (hi, 18, 74)], 0.0395, 0.0032, 10, 1, None, "skin", corner=0.005, bevel=0.0018)
        g.buckle("brass", g.rig.over, 42, s * 0.076, 0.026, 0.034, 0.0430, "skin")
    belt(g, "leather_dark", 0.095, 0.052, 0.0365, "brass")
    for k in range(18):
        a, lift = -180 + 20 * k, 0.0025 * (k % 2)
        low = -0.20 - 0.022 * float(g.rng.random())
        g.sheet("leather" if k % 2 else "leather_dark", t, [(low, a - 8.5, a + 8.5), (0.085, a - 9.5, a + 9.5)], 0.0275 + lift, 0.0042, 2, 4, lambda x, y: 0.0015 * math.sin(y * 55 + k * 1.7), corner=0.011, bevel=0.0020, bind={"pelvis": 1.0}, flare=0.016)
        for up in (0.035, 0.095):
            g.rivets("brass", t, [(a, low + up)], 0.0320 + lift + 0.016 * (1 - up / (0.085 - low)), 0.0042, {"pelvis": 1.0})
    for s in SIDES:
        arm = g.rig.limbs["upperarm_" + s]
        for k in range(4):
            h, bind = -0.32 + 0.165 * k, shoulder(s, k)
            g.sheet("leather", arm, [(h, -66 - 4 * k, 66 + 4 * k), (h + 0.21, -82, 82)], 0.0320 - 0.0035 * k, 0.0048, 11, 2, None, bind, corner=0.014, bevel=0.0022)
            g.rivets("brass", arm, [(-62, h + 0.125), (0, h + 0.125), (62, h + 0.125)], 0.0367 - 0.0035 * k, 0.0038, bind)
        g.sheet("leather_dark", arm, [(0.26, -180, 180), (0.37, -180, 180)], 0.0165, 0.003, 14, 1, None, bind, corner=0, bevel=0.0018)
        fore, low = g.rig.limbs["forearm_" + s], {"lowerarm_" + s: 1.0}
        g.sheet("leather", fore, [(0.08, -160, 160), (0.90, -152, 152)], 0.0200, 0.0048, 17, 4, None, low, corner=0.012, bevel=0.0022)
        g.sheet("leather_dark", fore, [(0.14, -44, 44), (0.30, -52, 52), (0.82, -40, 40)], 0.0252, 0.0036, 7, 5, None, low, corner=0.016, bevel=0.0018)
        lacing(g, "leather_dark", fore, -168, -192, 0.14, 0.84, 5, 0.0245, low, 0.0016)
    limb_straps(g, "leather_dark", "forearm", (0.20, 0.76), "lowerarm_%s", 0.0292, 0.0026, 0.016, "brass", 70)


def riot(g):
    """Antiavalots: closca de polímer segmentada sobre una armilla encoixinada."""
    t = g.rig.torso
    jerkin(g, "padding", 0.019, 0.007)
    step = lambda d, a, b, v: d * float(smooth(a, b, v))
    shell = ((0.50, -58, 58), (0.64, -56, 56), (0.76, -45, 45), (0.90, -37, 37))
    g.sheet("polymer", t, shell, 0.0345, 0.005, 24, 9, None, corner=0.020, bevel=0.003, scoop=0.08)
    # Nervis: una carena al mig i dos panells per banda, com els de debò.
    g.sheet("polymer", t, [(0.525, -7, 7), (0.66, -10, 10), (0.80, -13, 13)], 0.0385, 0.0055, 6, 8, None, corner=0.008, bevel=0.0035)
    for s in (-1, 1):
        for low, high, a, b in ((0.53, 0.645, 15, 51), (0.665, 0.765, 16, 45)):
            rows = [(low, *sorted((s * a, s * b))), (high, *sorted((s * (a + 1), s * (b - 6))))]
            g.sheet("polymer", t, rows, 0.0385, 0.0045, 9, 4, None, corner=0.012, bevel=0.003)
    g.sheet("polymer", t, [(0.49, 126, 234), (0.74, 134, 226), (0.91, 148, 212)], 0.0325, 0.005, 20, 8, None, corner=0.020, bevel=0.003, scoop=0.03)
    for k in range(3):
        g.sheet("polymer", t, [(0.53 + 0.11 * k, 142 + 3 * k, 218 - 3 * k), (0.62 + 0.11 * k, 144 + 3 * k, 216 - 3 * k)], 0.0365, 0.0045, 12, 3, None, corner=0.010, bevel=0.003)
    for k in range(4):
        h = 0.105 + 0.098 * k
        for turn in (0, 180):
            w = 56 + k
            g.sheet("polymer", t, [(h, turn - w, turn + w), (h + 0.120, turn - w, turn + w)], 0.0300 + 0.0016 * k, 0.0045, 18, 2, None, corner=0.012, bevel=0.0025)
            g.rivets("steel", t, [(turn - w + 7, h + 0.078), (turn + w - 7, h + 0.078)], 0.0346 + 0.0016 * k, 0.0050)
    side_straps(g, "webbing", (0.17, 0.33, 0.56), 0.036, 50, 130, 0.0270, buckle=None)
    for h in (0.17, 0.33, 0.56):
        for s in (-1, 1):
            g.plate_row("polymer", t, s * 76, h, 0.048, 0.042, 0.0300, 0.007, nu=4, nv=3, corner=0.006, bevel=0.0025)
    for s in (-1, 1):
        lo, hi = sorted((s * 0.050, s * 0.106))
        g.sheet("polymer", g.rig.over, [(lo, 44, 140), (hi, 44, 140)], 0.0285, 0.006, 11, 2, None, "skin", corner=0.012, bevel=0.0025)
        g.bolts("polymer", g.rig.over, [(50, s * 0.078), (134, s * 0.078)], 0.0345, 0.0060, "skin", None)
    hull = lambda x, y: step(0.0030, 0.018, 0.012, abs(x))
    for s in SIDES:
        arm = g.rig.limbs["upperarm_" + s]
        full, low = {"upperarm_" + s: 1.0}, {"lowerarm_" + s: 1.0}
        for k in range(2):
            h, bind = -0.33 + 0.23 * k, shoulder(s, 2 * k)
            g.sheet("polymer", arm, [(h, -62, 62), (h + 0.17, -88, 88), (h + 0.33, -84, 84)], 0.0325 - 0.0045 * k, 0.005, 16, 5, hull, bind, corner=0.018, bevel=0.003)
        g.sheet("padding", arm, [(0.20, -130, 130), (0.84, -126, 126)], 0.0185, 0.006, 11, 2, None, full, corner=0.012)
        g.sheet("polymer", arm, [(0.30, -72, 72), (0.80, -66, 66)], 0.0255, 0.005, 16, 2, hull, full, corner=0.016, bevel=0.003)
        fore = g.rig.limbs["forearm_" + s]
        g.sheet("padding", fore, [(-0.02, -140, 140), (0.92, -130, 130)], 0.0190, 0.006, 11, 3, None, low, corner=0.012)
        g.sheet("polymer", fore, [(-0.06, -48, 48), (0.10, -78, 78), (0.30, -92, 92), (0.88, -80, 80)], 0.0255, 0.005, 16, 6, hull, low, corner=0.018, bevel=0.003)
        leg = {"thigh_" + s: 1.0}
        g.sheet("polymer", g.rig.limbs["thigh_" + s], [(0.28, -52, 72), (0.40, -60, 74), (0.82, -56, 60)], 0.0400, 0.005, 16, 6, hull, leg, corner=0.022, bevel=0.003)
        # Les cuixeres pengen del cinturó.
        for a in (-26, 30):
            g.sheet("webbing", g.rig.limbs["thigh_" + s], [(-0.10, a - 6, a + 6), (0.36, a - 6, a + 6)], 0.0365, 0.003, 1, 5, None, leg, corner=0, bevel=0.0015)
        shin = {"calf_" + s: 1.0}
        g.sheet("polymer", g.rig.limbs["calf_" + s], [(0.19, -62, 62), (0.30, -74, 74), (0.74, -62, 62)], 0.0560, 0.005, 16, 6, hull, shin, corner=0.018, bevel=0.003)
    limb_straps(g, "webbing", "forearm", (0.32, 0.70), "lowerarm_%s", 0.0240, 0.003)
    limb_straps(g, "webbing", "calf", (0.30, 0.62), "calf_%s", 0.0540, 0.003)
    knees(g, "polymer", "webbing")
    belt(g, "webbing", 0.075, 0.046, 0.0335, None)
    g.plate_row("polymer", t, 0, 0.075, 0.066, 0.054, 0.0380, 0.008, nu=5, nv=3, corner=0.008, bevel=0.0025)


def sunburst(g, t, base, off, count=22):
    """Raigs de secció triangular, un de llarg i un de curt, amb els cantells vius."""
    def at(x, y, up):
        a, h = math.degrees(x / 0.15), (y - g.rig.hip) / (g.rig.neck - g.rig.hip)
        return t.at(a, h, off + up)
    for k in range(count):
        q = math.tau * k / count
        up = math.cos(q)
        reach = (0.150 if k % 2 == 0 else 0.105) * (1.0 if up > -0.2 else 0.80)
        pos, uv, tris = [], [], []
        r = np.linspace(0.033, reach, 8)
        half = 0.0095 * (1 - (r - r[0]) / (reach - r[0])) ** 0.8 * (r / r[0]) ** 0.55 + 0.0002
        crest = 0.0062 * (1 - ((r - r[0]) / (reach - r[0])) ** 2) + 0.0006
        line = lambda i, side: (math.sin(q) * r[i] + math.cos(q) * half[i] * side, base + math.cos(q) * r[i] - math.sin(q) * half[i] * side)
        for i in range(len(r) - 1):
            for side in (-1, 1):
                n = len(pos)
                spots = [(line(i, side), 0.0), (line(i, 0), crest[i]), (line(i + 1, 0), crest[i + 1]), (line(i + 1, side), 0.0)]
                pos += [at(*p, z) for p, z in spots]
                uv += [p for p, _z in spots]
                # El cantell de la carena és el que brilla.
                quad = [(n, n + 1, n + 2), (n, n + 2, n + 3)]
                tris += quad if side < 0 else [(a, c, b) for a, b, c in quad]
        # Cada vessant, llisa de punta a punta.
        g.add("brass", pos, uv, tris, "trunk", flat=True)


def deco(g):
    """Cuirassa cerimonial: llautó cisellat amb un sol de raigs i cuir negre."""
    t = g.rig.torso
    base = g.rig.y(0.47)
    jerkin(g, "leather_dark", 0.019, 0.0035)

    front = [(0.20, -68, 68), (0.42, -72, 72), (0.64, -62, 62), (0.77, -46, 46), (0.89, -38, 38)]
    rear = [(0.20, 112, 248), (0.46, 110, 250), (0.70, 124, 236), (0.90, 147, 213)]
    place = g.sheet("brass", t, front, 0.0270, 0.0035, 40, 20, None, corner=0.022, scoop=0.10, arch=-0.05)
    g.hem("brass", t, place, 0.0315, 0.0042, step=15)
    flute = lambda x, y: 0.0030 * (1 - abs(2 * ((x / 0.024 + 0.5) % 1.0) - 1))
    place = g.sheet("brass", t, rear, 0.0270, 0.0035, 46, 5, flute, corner=0.022, scoop=0.04)
    g.hem("brass", t, place, 0.0315, 0.0042, step=13)
    sunburst(g, t, base, 0.0312)
    # Medalló d'esmalt amb anell.
    c, n = t.at(0, 0.47, 0.0300), t.ray(0, 0)
    g.lathe("brass", c, n, [(0.031, -0.002), (0.031, 0.006), (0.028, 0.009), (0.024, 0.008), (0.023, 0.005)], 32, CHEST)
    g.lathe("enamel", c, n, [(0.0, 0.0125), (0.010, 0.0115), (0.018, 0.008), (0.0235, 0.005)], 32, CHEST)
    for k in range(4):
        h = 0.015 + 0.050 * k
        g.sheet("enamel" if k % 2 else "brass", t, [(h, -180, 180), (h + 0.062, -180, 180)], 0.0262 + 0.0024 * k, 0.0032, 28, 1, None, "trunk" if k > 1 else {"pelvis": 1.0}, corner=0)
    side_straps(g, "leather_dark", (0.34, 0.52), 0.028, 62, 118, 0.0340, buckle="brass")
    for s in (-1, 1):
        lo, hi = sorted((s * 0.052, s * 0.100))
        g.sheet("leather_dark", g.rig.over, [(lo, 38, 152), (hi, 38, 152)], 0.0240, 0.005, 16, 1, None, "skin", corner=0.004, bevel=0.002)
        g.buckle("brass", g.rig.over, 47, s * 0.076, 0.024, 0.050, 0.0295, "skin")
        for k in range(6):      # Escames que baixen per l'espatlla.
            lo, hi = sorted((s * 0.056, s * 0.096))
            g.sheet("brass", g.rig.over, [(lo, 60 + 12 * k, 74 + 12 * k), (hi, 60 + 12 * k, 74 + 12 * k)], 0.0292 + 0.0016 * (k % 2), 0.0025, 3, 3, None, "skin", corner=0.010)
    fine = lambda x, y: 0.0024 * (1 - abs(2 * ((x / 0.0135 + 0.5) % 1.0) - 1))
    for s in SIDES:
        arm = g.rig.limbs["upperarm_" + s]
        for k in range(5):
            h, bind = -0.32 + 0.135 * k, shoulder(s, k)
            g.sheet("enamel" if k % 2 else "brass", arm, [(h, -62 - 5 * k, 62 + 5 * k), (h + 0.175, -80, 80)], 0.0325 - 0.0030 * k, 0.0032, 11, 2, None, bind, corner=0.014)
            g.rivets("brass", arm, [(-60, h + 0.10), (60, h + 0.10)], 0.0357 - 0.0030 * k, 0.0038, bind)
        g.sheet("leather_dark", arm, [(0.28, -180, 180), (0.38, -180, 180)], 0.0165, 0.003, 14, 1, None, bind, corner=0, bevel=0.0018)
        fore, low = g.rig.limbs["forearm_" + s], {"lowerarm_" + s: 1.0}
        place = g.sheet("brass", fore, [(0.12, -112, 112), (0.86, -100, 100)], 0.0215, 0.003, 48, 1, fine, low, corner=0.012)
        g.hem("brass", fore, place, 0.0255, 0.0030, low, step=10)
    limb_straps(g, "leather_dark", "forearm", (0.30, 0.68), "lowerarm_%s", 0.0195, 0.0026, 0.018)
    # Gorgera baixa, oberta per davant.
    n = g.rig.collar
    bind = {"spine_03": 0.75, "neck_01": 0.25}
    place = g.sheet("brass", n, [(-0.048, 14, 346), (-0.020, 16, 344), (0.022, 24, 336)], 0.0150, 0.003, 46, 3, lambda x, y: 0.0022 * (1 - abs(2 * ((x / 0.016 + 0.5) % 1.0) - 1)), bind, corner=0.014)
    g.hem("brass", n, place, 0.0185, 0.0034, bind, step=14)
