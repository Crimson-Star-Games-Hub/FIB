"""Receptes de cada armadura, casc, barret i màscara."""
import math

import numpy as np

from gear_kit import smooth, unit

HEAD = {"head": 1.0}
CHEST = {"spine_03": 1.0}
SIDES = ("l", "r")


def mirror(rows):
    return [(h, -b, -a) for h, a, b in rows]


def back(rows):
    return [(h, a + 180, b + 180) for h, a, b in rows]


def outline(rows, count=9, inset=4.0):
    """Punts al llarg de les vores laterals d'una placa, per als reblons."""
    out = []
    rows = np.array(rows, float)
    for t in np.linspace(0.06, 0.94, count):
        h, a, b = (float(np.interp(t, np.linspace(0, 1, len(rows)), rows[:, c])) for c in range(3))
        out += [(a + inset, h), (b - inset, h)]
    return out


def dents(seed, depth=0.0035):
    """Bonys d'una planxa colpejada a mà."""
    rng = np.random.default_rng(seed)
    k = rng.uniform(18, 48, (5, 2)) * rng.choice([-1, 1], (5, 2))
    f = rng.uniform(0, 6.28, 5)
    return lambda x, y: depth * float(np.sin(k[:, 0] * x + k[:, 1] * y + f).mean())


# --- Peces comunes ----------------------------------------------------------
def shoulder_straps(g, mat, x0, x1, off=0.026, thick=0.005, a0=12, a1=168, **kw):
    for s in (-1, 1):
        lo, hi = sorted((s * x0, s * x1))
        # Al marc `over` l'alçada és X i l'angle va de davant a darrere per dalt.
        g.sheet(mat, g.rig.over, [(lo, a0, a1), (hi, a0, a1)], off, thick, nu=22, nv=3, corner=0, bind="skin", **kw)


def side_straps(g, mat, heights, tall=0.030, a0=52, a1=128, off=0.027, thick=0.004, buckle="steel"):
    for h in heights:
        dh = tall / (g.rig.neck - g.rig.hip) / 2
        for s in (-1, 1):
            lo, hi = sorted((s * a0, s * a1))
            g.sheet(mat, g.rig.torso, [(h - dh, lo, hi), (h + dh, lo, hi)], off, thick, nu=10, nv=2, corner=0)
            if buckle:
                g.plate_row(buckle, g.rig.torso, s * (a0 + 9), h, 0.030, tall * 1.35, off + thick, 0.004, nu=3, nv=3, corner=0.004)


def limb_cap(g, mat, limb, rows, bone, off, thick, **kw):
    for s in SIDES:
        bind = {n % s if "%s" in n else n: v for n, v in bone.items()}
        g.sheet(mat, g.rig.limbs["%s_%s" % (limb, s)], rows, off, thick, bind=bind, **kw)


def limb_straps(g, mat, limb, heights, bone, off, thick=0.003, tall=0.022):
    for s in SIDES:
        f = g.rig.limbs["%s_%s" % (limb, s)]
        dh = tall / f.length / 2
        for h in heights:
            g.sheet(mat, f, [(h - dh, -180, 180), (h + dh, -180, 180)], off, thick, nu=16, nv=2, corner=0, bind={bone % s: 1.0})


def belt(g, mat, h=0.13, tall=0.045, off=0.036, buckle="steel"):
    dh = tall / (g.rig.neck - g.rig.hip) / 2
    g.sheet(mat, g.rig.torso, [(h - dh, -180, 180), (h + dh, -180, 180)], off, 0.004, nu=34, nv=3, corner=0)
    if buckle:
        g.plate_row(buckle, g.rig.torso, 0, h, 0.055, tall * 1.25, off + 0.004, 0.005, nu=4, nv=4, corner=0.006)


def pouch(g, mat, a, h, w, tall, deep, off, flap="webbing"):
    g.plate_row(mat, g.rig.torso, a, h, w, tall, off, deep, nu=5, nv=6, corner=0.010, bevel=0.007,
                relief=lambda x, y: 0.0015 * math.sin(y * 160))
    dh = tall / (g.rig.neck - g.rig.hip)
    g.plate_row(flap or mat, g.rig.torso, a, h + dh * 0.33, w * 1.05, tall * 0.40, off + deep, 0.004, nu=5, nv=3, corner=0.006)


# --- Armadures --------------------------------------------------------------
def armor_carrier(g):
    """Armilla antibales amb portacarregadors."""
    t = g.rig.torso
    front = [(0.24, -37, 37), (0.50, -41, 41), (0.68, -36, 36), (0.80, -24, 24), (0.88, -21, 21)]
    rear = [(0.22, 141, 219), (0.55, 138, 222), (0.74, 145, 215), (0.90, 155, 205)]
    pad = lambda x, y: 0.0022 * math.sin(x * 55) * math.sin(y * 42)
    g.sheet("canvas", t, front, 0.027, 0.022, 16, 14, pad, corner=0.025, bevel=0.010)
    g.sheet("canvas", t, rear, 0.027, 0.020, 16, 14, pad, corner=0.025, bevel=0.010)
    for s in (-1, 1):
        lo, hi = sorted((s * 34, s * 146))
        g.sheet("canvas", t, [(0.24, lo, hi), (0.46, lo, hi)], 0.026, 0.012, 14, 6, lambda x, y: 0.002 * math.sin(x * 90), corner=0, bevel=0.006)
        g.sheet("webbing", t, [(0.32, lo, hi), (0.38, lo, hi)], 0.038, 0.003, 14, 2, corner=0)
    shoulder_straps(g, "canvas", 0.050, 0.100, 0.024, 0.014, 14, 166, bevel=0.006)
    for h in (0.52, 0.58, 0.64, 0.70):
        g.sheet("webbing", t, [(h - 0.018, -33, 33), (h + 0.018, -33, 33)], 0.049, 0.0025, 12, 2, corner=0)
        g.sheet("webbing", t, [(h - 0.018, 147, 213), (h + 0.018, 147, 213)], 0.047, 0.0025, 12, 2, corner=0)
    for a in (-24, 0, 24):
        pouch(g, "canvas", a, 0.36, 0.066, 0.125, 0.026, 0.049)
    pouch(g, "canvas", -20, 0.61, 0.060, 0.085, 0.018, 0.050)
    pouch(g, "canvas", 78, 0.34, 0.085, 0.120, 0.034, 0.038)
    pouch(g, "canvas", 180, 0.42, 0.200, 0.140, 0.034, 0.047)
    # Ràdio amb antena.
    g.plate_row("polymer", t, 22, 0.63, 0.048, 0.100, 0.050, 0.026, nu=4, nv=5, corner=0.006)
    c = t.at(27, 0.72, 0.062)
    g.tube("polymer", [c + np.array([0.002 * k, 0.022 * k, 0]) for k in range(8)], 0.0035, 6, CHEST)


def armor_scrap(g):
    """Ferralla: planxes rovellades reblades, una espatllera de pneumàtic."""
    t = g.rig.torso
    chest = [(0.42, -46, 44), (0.62, -50, 52), (0.76, -40, 42), (0.86, -26, 24)]
    belly = [(0.12, -44, 40), (0.30, -48, 46), (0.46, -42, 46)]
    spine = [(0.18, 136, 226), (0.50, 130, 230), (0.74, 138, 222), (0.88, 154, 206)]
    g.sheet("rust", t, belly, 0.028, 0.004, 16, 10, dents(3), corner=0.012)
    g.sheet("steel", t, chest, 0.036, 0.004, 18, 12, dents(4, 0.0045), corner=0.018)
    g.sheet("rust", t, spine, 0.030, 0.004, 18, 16, dents(5, 0.005), corner=0.018)
    patch = [(0.56, 6, 40), (0.72, 10, 36)]
    g.sheet("painted", t, patch, 0.044, 0.003, 8, 6, dents(6, 0.002), corner=0.004, turn=0.5)
    strip = [(0.47, -44, -6), (0.55, -46, -8)]
    g.sheet("rust", t, strip, 0.044, 0.003, 8, 4, dents(8, 0.002), corner=0.003)
    for rows, off in ((chest, 0.040), (belly, 0.032), (spine, 0.034)):
        g.rivets("steel", t, outline(rows, 6), off)
    g.rivets("steel", t, outline(patch, 3, 3), 0.047, 0.004)
    # Cordó de soldadura entre pit i ventre.
    g.tube("steel", [t.at(a, 0.435 + 0.006 * math.sin(a * 0.7), 0.038) for a in range(-40, 41, 4)], lambda q: 0.0035 + 0.0012 * math.sin(q * 70), 6)
    side_straps(g, "leather", (0.28, 0.54), a0=42, a1=134, off=0.026)
    shoulder_straps(g, "leather", 0.058, 0.098, 0.026, 0.005, 16, 164)
    arm = g.rig.limbs["upperarm_l"]
    bind = {"upperarm_l": 0.65, "clavicle_l": 0.35}
    for k in range(4):
        h = -0.20 + 0.19 * k
        g.sheet("rubber", arm, [(h, -78, 78), (h + 0.24, -84 + 4 * k, 84 - 4 * k)], 0.046 - 0.005 * k, 0.010, 14, 5, tread, bind, corner=0.012)
    g.rivets("steel", arm, [(a, -0.08 + 0.19 * k) for k in range(4) for a in (-60, 60)], 0.058, 0.005, bind)
    fore = g.rig.limbs["forearm_r"]
    g.sheet("corrugated", fore, [(0.12, -92, 92), (0.86, -78, 78)], 0.026, 0.003, 26, 5, lambda x, y: 0.0028 * math.sin(x * 420), {"lowerarm_r": 1.0}, corner=0.006)
    for h in (0.25, 0.70):
        g.sheet("leather", fore, [(h, -180, 180), (h + 0.10, -180, 180)], 0.030, 0.003, 16, 2, bind={"lowerarm_r": 1.0}, corner=0)
    knees(g, "rust", "leather")


def knees(g, mat, strap, relief=None):
    for s in SIDES:
        f, bind = g.rig.limbs["calf_" + s], {"calf_" + s: 0.75, "thigh_" + s: 0.25}
        dome = relief or (lambda x, y: 0.010 * float(np.exp(-(x / 0.040) ** 2 - (y / 0.050) ** 2)))
        g.sheet(mat, f, [(-0.11, -42, 42), (-0.02, -62, 62), (0.10, -54, 54), (0.17, -36, 36)], 0.036, 0.006, 12, 10, dome, bind, corner=0.014)
        for h in (-0.05, 0.09):
            g.sheet(strap, f, [(h, -180, 180), (h + 0.05, -180, 180)], 0.030, 0.003, 16, 2, bind=bind, corner=0)


def tread(x, y):
    """Dibuix de pneumàtic: tacs en ziga-zaga separats per solcs."""
    u = (x + 0.35 * abs((y * 9.0) % 2.0 - 1.0) * 0.06) * 34.0
    v = y * 30.0
    return 0.0045 if (u % 1.0) > 0.24 and (v % 1.0) > 0.20 else 0.0


def armor_tyre(g):
    """Bandes de pneumàtic encavalcades i cosides amb filferro."""
    t = g.rig.torso
    for k in range(5):
        h = 0.10 + 0.135 * k
        wide = 84 if k < 4 else 58
        off = 0.030 + 0.0035 * (k % 2) + 0.002 * k
        for turn in (0, 180):
            g.sheet("rubber", t, [(h, turn - wide, turn + wide), (h + 0.165, turn - wide, turn + wide)], off, 0.009, 44, 8, tread, corner=0.010)
    for s in (-1, 1):
        for a in (76, 104):
            path = [t.at(s * a + 3 * math.sin(k * 1.9), 0.12 + 0.0215 * k, 0.043 + 0.004 * math.sin(k * 2.6)) for k in range(26)]
            g.tube("steel", path, 0.0022, 5)
    shoulder_straps(g, "rubber", 0.052, 0.104, 0.028, 0.009, 18, 162)
    for s in SIDES:
        arm, bind = g.rig.limbs["upperarm_" + s], {"upperarm_" + s: 0.65, "clavicle_" + s: 0.35}
        for k in range(3):
            h = -0.18 + 0.22 * k
            g.sheet("rubber", arm, [(h, -80, 80), (h + 0.28, -84, 84)], 0.044 - 0.005 * k, 0.010, 26, 6, tread, bind, corner=0.014)
        shin = g.rig.limbs["calf_" + s]
        g.sheet("rubber", shin, [(0.20, -70, 70), (0.70, -64, 64)], 0.050, 0.009, 22, 18, tread, {"calf_" + s: 1.0}, corner=0.018)
        for h in (0.24, 0.56):
            g.sheet("leather", shin, [(h, -180, 180), (h + 0.06, -180, 180)], 0.050, 0.003, 16, 2, bind={"calf_" + s: 1.0}, corner=0)
    belt(g, "leather", 0.08)


def armor_leather(g):
    """Cuirassa de cuir bullit amb faldellí de tires i braçals."""
    t = g.rig.torso
    muscle = lambda x, y: 0.0035 * math.cos(x * 34) * math.sin((y - g.rig.y(0.3)) * 26)
    front = [(0.14, -80, 80), (0.45, -76, 76), (0.68, -62, 62), (0.80, -38, 38), (0.87, -27, 27)]
    rear = [(0.14, 100, 260), (0.45, 104, 256), (0.70, 118, 242), (0.88, 150, 210)]
    g.sheet("leather", t, front, 0.028, 0.007, 22, 16, muscle, corner=0.030)
    g.sheet("leather", t, rear, 0.028, 0.007, 22, 14, corner=0.030)
    ridge = [(0.20, -3.2, 3.2), (0.80, -2.6, 2.6)]
    g.sheet("leather_dark", t, ridge, 0.035, 0.004, 3, 16, corner=0.006)
    for h in (0.34, 0.60):
        g.sheet("leather_dark", t, [(h - 0.03, -62, 62), (h + 0.03, -62, 62)], 0.034, 0.004, 20, 3, corner=0)
        g.rivets("brass", t, [(a, h) for a in range(-56, 57, 14)], 0.038)
    side_straps(g, "leather_dark", (0.24, 0.42, 0.58), 0.026, 70, 110, 0.036)
    shoulder_straps(g, "leather", 0.046, 0.108, 0.027, 0.007, 14, 166)
    belt(g, "leather_dark", 0.12, 0.055, 0.034, "brass")
    for k in range(16):
        a = -180 + 22.5 * k
        lean = g.rng.uniform(-0.002, 0.004)
        flap = [(-0.20 + 0.02 * float(g.rng.random()), a - 9, a + 9), (0.10, a - 10, a + 10)]
        g.sheet("leather" if k % 2 else "leather_dark", t, flap, 0.030 + lean + 0.003 * (k % 2), 0.004, 3, 6, corner=0.010, bind={"pelvis": 1.0})
        g.rivets("brass", t, [(a, -0.15), (a, -0.08)], 0.036 + lean + 0.003 * (k % 2), 0.004, {"pelvis": 1.0})
    limb_cap(g, "leather", "forearm", [(0.10, -150, 150), (0.88, -140, 140)], {"lowerarm_%s": 1.0}, 0.022, 0.006, nu=20, nv=6, corner=0.012)
    limb_straps(g, "leather_dark", "forearm", (0.22, 0.48, 0.74), "lowerarm_%s", 0.028)
    for s in SIDES:
        bind = {"upperarm_" + s: 0.65, "clavicle_" + s: 0.35}
        for k in range(2):
            g.sheet("leather", g.rig.limbs["upperarm_" + s], [(-0.18 + 0.2 * k, -74, 74), (0.12 + 0.2 * k, -84, 84)], 0.042 - 0.006 * k, 0.006, 14, 6, None, bind, corner=0.020)


def armor_riot(g):
    """Antiavalots: closca de polímer negre de cap a peus."""
    t = g.rig.torso
    rib = lambda x, y: 0.004 * float(smooth(0.35, 0.75, math.cos(x * 48)))
    g.sheet("polymer", t, [(0.52, -56, 56), (0.70, -52, 52), (0.82, -34, 34), (0.90, -22, 22)], 0.036, 0.010, 20, 10, rib, corner=0.028, bevel=0.006)
    g.sheet("polymer", t, [(0.50, 128, 232), (0.74, 134, 226), (0.90, 152, 208)], 0.034, 0.010, 20, 10, rib, corner=0.028, bevel=0.006)
    for k in range(3):
        h = 0.14 + 0.13 * k
        for turn in (0, 180):
            g.sheet("polymer", t, [(h, turn - 50, turn + 50), (h + 0.16, turn - 52, turn + 52)], 0.030 + 0.003 * k, 0.008, 16, 5, corner=0.018, bevel=0.006)
    side_straps(g, "webbing", (0.24, 0.40, 0.60), 0.038, 46, 134, 0.027, buckle="polymer")
    shoulder_straps(g, "polymer", 0.050, 0.106, 0.030, 0.009, 16, 164)
    for s in SIDES:
        arm, bind = g.rig.limbs["upperarm_" + s], {"upperarm_" + s: 0.65, "clavicle_" + s: 0.35}
        dome = lambda x, y: 0.008 * math.cos(min(abs(x) * 14, 1.5))
        g.sheet("polymer", arm, [(-0.20, -66, 66), (0.10, -88, 88), (0.34, -80, 80)], 0.042, 0.007, 14, 8, dome, bind, corner=0.030, bevel=0.006)
        g.sheet("polymer", arm, [(0.36, -74, 74), (0.74, -70, 70)], 0.030, 0.006, 12, 5, rib, {"upperarm_" + s: 1.0}, corner=0.020)
        g.sheet("polymer", g.rig.limbs["forearm_" + s], [(0.02, -70, 70), (0.20, -96, 96), (0.88, -84, 84)], 0.026, 0.007, 14, 9, rib, {"lowerarm_" + s: 1.0}, corner=0.020)
        g.sheet("polymer", g.rig.limbs["thigh_" + s], [(0.30, -58, 72), (0.80, -56, 60)], 0.034, 0.007, 14, 8, rib, {"thigh_" + s: 1.0}, corner=0.030, bevel=0.006)
        g.sheet("polymer", g.rig.limbs["calf_" + s], [(0.20, -74, 74), (0.72, -66, 66)], 0.050, 0.007, 14, 10, rib, {"calf_" + s: 1.0}, corner=0.024, bevel=0.006)
        for f, hs in (("forearm", (0.30, 0.66)), ("thigh", (0.42, 0.66)), ("calf", (0.28, 0.58))):
            bone = {"forearm": "lowerarm_", "thigh": "thigh_", "calf": "calf_"}[f] + s
            for h in hs:
                g.sheet("webbing", g.rig.limbs["%s_%s" % (f, s)], [(h, -180, 180), (h + 0.06, -180, 180)], {"forearm": 0.024, "thigh": 0.032, "calf": 0.045}[f], 0.003, 16, 2, bind={bone: 1.0}, corner=0)
    knees(g, "polymer", "webbing")
    belt(g, "webbing", 0.09, 0.05, 0.036, "polymer")


def armor_deco(g):
    """Cuirassa cerimonial: llautó estriat amb un sol de raigs i cuir negre."""
    t = g.rig.torso
    base = g.rig.y(0.42)

    def sun(x, y):
        ang = math.atan2(x, max(y - base, 1e-3))
        if y < base:
            return 0.0025 * math.sin(x * 210)
        return 0.0050 * float(smooth(-0.2, 0.5, math.cos(ang * 15))) * float(smooth(0.02, 0.08, math.hypot(x, y - base)))
    front = [(0.20, -66, 66), (0.40, -70, 70), (0.66, -58, 58), (0.80, -36, 36), (0.88, -24, 24)]
    rear = [(0.20, 114, 246), (0.46, 112, 248), (0.72, 126, 234), (0.90, 152, 208)]
    flute = lambda x, y: 0.0030 * math.cos(x * 150)
    g.sheet("brass", t, front, 0.030, 0.005, 60, 26, sun, corner=0.030)
    g.sheet("brass", t, rear, 0.030, 0.005, 44, 12, flute, corner=0.030)
    g.lathe("enamel", t.at(0, 0.42, 0.040), t.ray(0, 0), [(0.0, 0.010), (0.014, 0.008), (0.022, 0.002), (0.024, -0.004)], 24, CHEST)
    for k in range(3):
        h = 0.05 + 0.055 * k
        g.sheet("brass" if k % 2 == 0 else "enamel", t, [(h, -180, 180), (h + 0.065, -180, 180)], 0.030 + 0.002 * k, 0.004, 40, 3, corner=0)
    side_straps(g, "leather_dark", (0.34, 0.54), 0.030, 62, 118, 0.028, buckle="brass")
    shoulder_straps(g, "leather_dark", 0.050, 0.100, 0.027, 0.006, 14, 166)
    for s in SIDES:
        bind = {"upperarm_" + s: 0.65, "clavicle_" + s: 0.35}
        for k in range(4):
            g.sheet("brass" if k % 2 == 0 else "enamel", g.rig.limbs["upperarm_" + s], [(-0.20 + 0.15 * k, -70 - 3 * k, 70 + 3 * k), (0.02 + 0.15 * k, -78, 78)],
                    0.046 - 0.004 * k, 0.005, 16, 5, None, bind, corner=0.014)
        g.sheet("brass", g.rig.limbs["forearm_" + s], [(0.14, -110, 110), (0.86, -96, 96)], 0.024, 0.004, 40, 6, lambda x, y: 0.0022 * math.cos(x * 330), {"lowerarm_" + s: 1.0}, corner=0.016)
    n = g.rig.collar
    g.sheet("brass", n, [(-0.045, -180, 180), (0.045, -180, 180)], 0.026, 0.004, 40, 6, lambda x, y: 0.002 * math.cos(x * 200), {"spine_03": 0.7, "neck_01": 0.3}, corner=0)


# --- Caps -------------------------------------------------------------------
def shell(g, mat, rim, off, thick, relief=None, nu=36, nv=12, bevel=0.003, top=89.5):
    """Casquet: `rim(a)` és l'elevació de la vora en graus segons l'angle."""
    f = g.rig.head
    ts = np.concatenate([[0, 0], np.linspace(0.02, 1, nv)])
    lift = np.concatenate([[0, 0.6], np.ones(nv)])

    def point(i, j):
        a = -180 + 360 * i / (nu - 1)
        low = rim(a)
        e = low + (top - low) * ts[j]
        x, y = f.meters(a, e)
        extra = relief(math.radians(a), math.radians(e)) if relief and lift[j] >= 1 else 0.0
        # A dalt tots els angles coincideixen: el radi hi ha de ser el mateix.
        r = float(f.radius(a, e, True)) if e < 80 else float(np.mean(f.hard[-1]))
        w = float(smooth(70, 88, e))
        r = r * (1 - w) + float(np.mean(f.hard[-1])) * w
        return f.center + f.ray(a, e) * (r + off + thick * lift[j] + extra * (1 - w)), (x, y)
    g.grid(mat, point, nu, nv + 2, HEAD)


def level_rim(front, rear, side=None):
    """Vora d'un barret: elevació davant, al clatell i (opcional) sobre l'orella."""
    mid = (front + rear) / 2 if side is None else side

    def rim(a):
        t = abs(a) / 180.0
        return float(np.interp(t, [0, 0.5, 1], [front, mid, rear]))
    return rim


def band(g, mat, rim, tall, off, thick, nu=40, **kw):
    f = g.rig.head
    g.grid(mat, lambda i, j: _band_point(f, rim, tall, off, thick, nu, i, j), nu, 6, HEAD)


def _band_point(f, rim, tall, off, thick, nu, i, j):
    a = -180 + 360 * i / (nu - 1)
    t, lift = [(0, 0), (0, .6), (.12, 1), (.88, 1), (1, .6), (1, 0)][j]
    e = rim(a) + math.degrees(tall / 0.11) * t
    return f.at(a, e, off + thick * lift), f.meters(a, e)


def chin_strap(g, mat, rim, off=0.004):
    f = g.rig.head
    for s in (-1, 1):
        stops = np.array([(80, rim(80) - 3), (70, -20), (58, -44), (34, -62), (0, -70)])
        path = [f.at(s * float(np.interp(q, range(5), stops[:, 0])), float(np.interp(q, range(5), stops[:, 1])), off) for q in np.linspace(0, 4, 17)]
        g.tube(mat, path, 0.009, 6, HEAD, flat=0.25)


def helmet_combat(g):
    rim = level_rim(24, -16, -4)
    shell(g, "painted", rim, 0.014, 0.004, lambda a, e: 0.006 * float(smooth(0.35, -0.2, e)), 44, 14)
    shell(g, "webbing", level_rim(26, -12, 0), 0.008, 0.003, None, 30, 5, top=70)
    band(g, "leather", level_rim(33, -4, 9), 0.022, 0.0185, 0.002)
    chin_strap(g, "webbing", rim)
    g.rivets("steel", g.rig.head, [(90, 14), (-90, 14), (150, 10), (-150, 10)], 0.0215, 0.005, HEAD)


def helmet_scrap(g):
    """Olla retallada amb una visera de planxa soldada."""
    f = g.rig.head
    dent = dents(12, 0.005)
    rim = level_rim(28, -18, -8)
    shell(g, "rust", rim, 0.016, 0.004, lambda a, e: dent(a * 0.1, e * 0.1), 40, 14)
    face = lambda x, y: 0.004 * math.cos(min(abs(x) * 16, 1.5))
    for rows in ([(-52, -46, 46), (-34, -62, 62), (-16, -70, 70)], [(-2, -72, 72), (16, -70, 70), (34, -60, 60)]):
        g.sheet("steel", f, rows, 0.026, 0.004, 18, 8, face, HEAD, corner=0.012)
    for a in (-68, 0, 68):
        g.plate_row("steel", f, a, -9, 0.013, 0.050, 0.029, 0.004, nu=3, nv=4, corner=0.002, bind=HEAD)
    # Respiradors.
    for k in range(5):
        g.plate_row("rust", f, -20 + 10 * k, -38, 0.006, 0.030, 0.031, 0.002, nu=2, nv=3, corner=0.002, bind=HEAD)
    g.rivets("steel", f, [(a, 30) for a in range(-56, 57, 16)] + [(a, -21) for a in range(-60, 61, 20)], 0.031, 0.0045, HEAD)
    g.tube("steel", [f.center + f.ray(180 * (k // 13), 90 - abs(k * 7.0)) * (float(f.radius(180 * (k // 13), 90 - abs(k * 7.0), True)) + 0.023) for k in range(0, 12)], 0.004, 6, HEAD)


def helmet_works(g):
    """Casc d'obra."""
    rim = level_rim(28, 4, 14)
    ridge = lambda a, e: 0.006 * sum(math.exp(-((math.sin(a) * math.cos(e) * 0.11 - x) / 0.006) ** 2) for x in (-0.026, 0.0, 0.026)) * float(smooth(0.5, 0.9, e))
    shell(g, "hard_hat", rim, 0.018, 0.003, ridge, 90, 16)
    f = g.rig.head
    g.brim("hard_hat", lambda q: f.at(math.degrees(q), rim(math.degrees(q)), 0.019),
           lambda q, t: (t * (0.010 + 0.036 * max(math.cos(q), 0) ** 1.5), -t * (0.004 + 0.012 * max(math.cos(q), 0))), 48, 4)
    shell(g, "webbing", level_rim(30, 6, 16), 0.008, 0.002, None, 24, 4, top=60)


def helmet_riot(g):
    rim = level_rim(28, -26, -20)
    shell(g, "polymer", rim, 0.018, 0.006, lambda a, e: 0.004 * float(smooth(0.2, -0.3, e)), 44, 14, bevel=0.006)
    f = g.rig.head
    # Visera aixecada damunt del front.
    g.sheet("glass", f, [(26, -74, 74), (52, -70, 70), (70, -60, 60)], 0.036, 0.003, 24, 8, None, HEAD, corner=0.018)
    g.sheet("polymer", f, [(22, -78, 78), (28, -78, 78)], 0.030, 0.008, 24, 3, None, HEAD, corner=0.004)
    for s in (-1, 1):
        g.lathe("steel", f.at(s * 84, 18, 0.022), f.ray(s * 84, 18), [(0.0, 0.016), (0.012, 0.015), (0.016, 0.010), (0.016, 0.0)], 14)
    chin_strap(g, "webbing", rim)


def hat_cap(g):
    rim = level_rim(27, 6, 16)
    f = g.rig.head
    seam = lambda a, e: -0.0016 * max(math.cos(a * 6), 0) ** 24 + 0.003 * float(smooth(0.6, 1.2, e))
    shell(g, "canvas", rim, 0.009, 0.0022, seam, 73, 12)
    point = lambda t, q: (0.074 * math.sin(math.radians(q)) * (1 - 0.1 * t), t)

    def peak(i, j):
        q = -90 + 180 * i / 22
        t, under = [(0, 0), (.35, 0), (.7, 0), (.95, 0), (1, .5), (.95, 1), (.7, 1), (.35, 1), (0, 1)][j]
        a = q * 0.64
        p = f.at(a, rim(a) + 2, 0.010)
        reach = 0.072 * math.cos(math.radians(q)) ** 0.55 * t
        drop = 0.010 * t + 0.016 * t * (abs(q) / 90) ** 2
        return p + np.array([math.sin(math.radians(a)) * reach * 0.25, -drop - 0.003 * under, reach]), (q * 0.0012, reach)
    g.grid("canvas", peak, 23, 9, HEAD)
    g.rivets("canvas", f, [(0, 88)], 0.014, 0.006, HEAD)
    band(g, "webbing", rim, 0.012, 0.0095, 0.0025)


def hat_beanie(g):
    rim = level_rim(24, -10, 0)
    rib = lambda a, e: 0.0016 * math.cos(a * 46) + 0.004 * float(smooth(0.7, 1.3, e)) + 0.002 * math.sin(a * 3 + e * 5)
    shell(g, "knit", rim, 0.009, 0.004, rib, 185, 10)
    f = g.rig.head
    n = 185

    def cuff(i, j):
        a = -180 + 360 * i / (n - 1)
        t, lift = [(0, 0), (-.04, .5), (.05, 1), (.5, 1.15), (.92, 1), (1, .5), (.98, 0)][j]
        e = rim(a) - 2 + 25 * t
        return f.at(a, e, 0.012 + 0.007 * lift + 0.0014 * math.cos(math.radians(a) * 46)), f.meters(a, e)
    g.grid("knit", cuff, n, 7, HEAD)


def _crown(g, mat, rim, height, taper, pinch, relief=0.0, nu=48, nv=10, off=0.010):
    """Copa de barret: puja recta des de la vora i es tanca amb el plec de dalt."""
    f = g.rig.head
    top = f.center[1] + float(np.mean(f.hard[-1])) + height

    def point(i, j):
        a = -180 + 360 * i / (nu - 1)
        q = math.radians(a)
        base = f.at(a, rim(a), off)
        t = j / (nv - 1)
        rise = min(t / 0.62, 1.0)
        close = max((t - 0.62) / 0.38, 0.0)
        axis = np.array([0.0, 0.0, f.center[2] - 0.006])
        flat = np.array([base[0], 0, base[2]]) - axis
        dent = pinch * math.exp(-(math.sin(q) / 0.55) ** 2) * (1 if math.cos(q) > 0 else 0.35)
        width = (1 - taper * rise ** 1.5) * (1 - 0.06 * (rise > 0.99)) * (1 - close) ** 0.8
        y = base[1] + (top - base[1]) * (rise ** 0.9) - pinch * 1.3 * close * math.exp(-(flat[0] * width / 0.030) ** 2) - dent * 0.35 * rise
        p = axis + flat * width + np.array([0, y, 0]) + np.array([0, relief * math.sin(q * 9 + t * 20), 0])
        return p, (q * 0.1, (y - base[1]))
    g.grid(mat, point, nu, nv, HEAD)


def hat_fedora(g):
    rim = level_rim(28, 2, 15)
    f = g.rig.head
    _crown(g, "felt", rim, 0.022, 0.20, 0.022, off=0.009, nv=16)
    g.brim("felt", lambda q: f.at(math.degrees(q), rim(math.degrees(q)), 0.007),
           lambda q, t: (0.058 * t, 0.012 * t ** 2 * (0.2 + abs(math.sin(q)) ** 2 * 1.8) - 0.012 * t * max(math.cos(q), 0) ** 2), 56, 7)
    band(g, "ribbon", rim, 0.026, 0.0085, 0.0025, 48)


def hat_straw(g):
    rim = level_rim(29, 4, 16)
    f = g.rig.head
    _crown(g, "straw", rim, 0.024, 0.16, 0.006, off=0.010, nv=16)
    g.brim("straw", lambda q: f.at(math.degrees(q), rim(math.degrees(q)), 0.008),
           lambda q, t: (0.105 * t, 0.010 * t * math.sin(q * 3 + 1) * t - 0.014 * t ** 1.5), 72, 9)
    band(g, "leather", rim, 0.016, 0.0095, 0.0025, 48)


def hat_beret(g):
    f = g.rig.head
    rim = level_rim(30, 14, 22)
    band(g, "leather", rim, 0.010, 0.008, 0.003, 48)

    def point(i, j):
        a = math.radians(-180 + 360 * i / 47)
        t = j / 11
        base = f.at(math.degrees(a), rim(math.degrees(a)) + 3, 0.009)
        axis = np.array([0.0, 0, f.center[2]])
        flat = np.array([base[0], 0, base[2]]) - axis
        # Surt enfora, dobla i torna: la bufanda cau cap a un costat.
        lean = 0.022 * max(math.sin(a + 0.5), -0.25)
        r = 1.0 + (0.20 * math.sin(min(t / 0.42, 1) * math.pi / 2)) if t < 0.42 else 1.20 * max(math.cos((t - 0.42) / 0.58 * math.pi / 2), 0.0) ** 0.75
        y = base[1] + (0.020 * t / 0.42 if t < 0.42 else 0.020 + 0.040 * math.sin((t - 0.42) / 0.58 * math.pi / 2)) - lean * min(t * 3, 1) * (1 if t < 0.9 else 0.4)
        wave = 1 + 0.02 * math.sin(a * 7 + t * 6)
        return axis + flat * r * wave + np.array([lean * 0.9 * min(t * 2, 1), y, 0]), (a * 0.1, t * 0.2)
    g.grid("felt", point, 48, 12, HEAD)


def hat_hood(g):
    """Mocador lligat al cap."""
    rim = level_rim(30, -14, 6)
    fold = lambda a, e: 0.0022 * math.sin(a * 11 + e * 9) + 0.0015 * math.sin(a * 23)
    shell(g, "cotton", rim, 0.007, 0.002, fold, 72, 12)
    f = g.rig.head
    knot = f.at(180, -10, 0.016)
    g.lathe("cotton", knot, [0, 0.1, -1], [(0.0, 0.018), (0.012, 0.014), (0.016, 0.004), (0.010, -0.010)], 10)
    for s in (-1, 1):
        g.tube("cotton", [knot + np.array([s * (0.004 + 0.0035 * k), -0.011 * k, -0.006 + 0.002 * math.sin(k)]) for k in range(10)], lambda t: 0.012 + 0.008 * t, 8, HEAD, flat=0.25)


# --- Cara -------------------------------------------------------------------
def _eye(g, side, up=0.0):
    e = g.rig.eyes
    return np.array([side * e[0], e[1] + up, e[2]])


def face_gasmask(g):
    f = g.rig.head
    skin = [(-66, -20, 20), (-56, -44, 44), (-38, -62, 62), (-14, -66, 66), (8, -60, 60), (20, -44, 44)]
    g.sheet("rubber_smooth", f, skin, 0.007, 0.005, 26, 20, None, HEAD, corner=0.012)
    for s in (-1, 1):
        c = _eye(g, s * 1.08) + np.array([0, 0, 0.014])
        n = unit(np.array([s * 0.36, 0.02, 1.0]))
        g.lathe("steel", c, n, [(0.033, -0.022), (0.034, 0.004), (0.031, 0.009), (0.027, 0.009), (0.026, 0.004)], 24)
        g.lathe("glass", c, n, [(0.0, 0.008), (0.014, 0.007), (0.027, 0.004)], 24)
    mouth = f.at(0, -44, 0.0) + np.array([0, 0, 0.002])
    n = unit(np.array([0, -0.30, 1.0]))
    g.lathe("rubber_smooth", mouth, n, [(0.036, -0.012), (0.034, 0.010), (0.029, 0.018)], 20)
    g.lathe("painted", mouth, n, [(0.029, 0.014), (0.040, 0.016), (0.041, 0.020), (0.041, 0.050), (0.038, 0.054), (0.026, 0.055), (0.025, 0.051), (0.0, 0.051)], 26)
    for e in (6, -34):
        g.sheet("webbing", f, [(e - 3, 52, 308), (e + 3, 52, 308)], 0.011, 0.003, 34, 2, None, HEAD, corner=0)


def face_goggles(g):
    f = g.rig.head
    level = math.degrees(math.asin(min((g.rig.eyes[1] - f.center[1]) / 0.105, 1)))
    for s in (-1, 1):
        c = _eye(g, s * 1.04) + np.array([0, 0, 0.012])
        n = unit(np.array([s * 0.24, 0.0, 1.0]))
        g.lathe("leather", c, n, [(0.036, -0.022), (0.033, -0.004), (0.028, 0.006)], 22)
        g.lathe("brass", c, n, [(0.029, 0.000), (0.030, 0.010), (0.027, 0.014), (0.023, 0.013), (0.022, 0.007)], 24)
        g.lathe("glass", c, n, [(0.0, 0.010), (0.012, 0.0095), (0.023, 0.007)], 24)
    bridge = [_eye(g, k / 4) + np.array([0, 0.004, 0.024 - 0.004 * abs(k)]) for k in range(-2, 3)]
    g.tube("leather", bridge, 0.005, 6, HEAD)
    g.sheet("leather", f, [(level - 5, 50, 310), (level + 5, 50, 310)], 0.012, 0.003, 36, 3, None, HEAD, corner=0)


def face_bandana(g):
    f = g.rig.head
    folds = lambda x, y: 0.0022 * math.sin(x * 70 + y * 60) + 0.0016 * math.sin(x * 31 - y * 110)
    rows = [(-78, -24, 24), (-66, -58, 58), (-46, -84, 84), (-26, -92, 92), (-13, -88, 88)]
    g.sheet("cotton", f, rows, 0.012, 0.002, 34, 18, folds, HEAD, corner=0.006, hard=False)
    g.sheet("cotton", f, [(-24, 84, 276), (-13, 84, 276)], 0.011, 0.003, 30, 3, folds, HEAD, corner=0)


def face_scarf(g):
    """Bufanda amb dues voltes i un cap penjant."""
    n = g.rig.collar
    bind = {"neck_01": 0.55, "spine_03": 0.45}
    for k, (h, r, off) in enumerate(((-0.012, 0.026, 0.030), (0.026, 0.024, 0.022))):
        path = []
        for i in range(41):
            a = -180 + 9 * i
            path.append(n.at(a, h + 0.010 * math.cos(math.radians(a + 40 * k)) - 0.010 * math.cos(math.radians(a)), off + 0.004 * math.sin(math.radians(a * 3))))
        g.tube("knit", path, lambda t, r=r: r * (1 + 0.08 * math.sin(t * 40)), 12, bind, flat=0.72)
    t = g.rig.torso
    g.sheet("knit", t, [(0.44, 8, 26), (0.70, 9, 27), (0.93, 6, 24)], 0.036, 0.010, 8, 14, lambda x, y: 0.002 * math.sin(x * 190), corner=0.004, bevel=0.005)


PIECES = {
    "armor_carrier": armor_carrier, "armor_scrap": armor_scrap, "armor_tyre": armor_tyre,
    "armor_leather": armor_leather, "armor_riot": armor_riot, "armor_deco": armor_deco,
    "helmet_combat": helmet_combat, "helmet_scrap": helmet_scrap, "helmet_works": helmet_works, "helmet_riot": helmet_riot,
    "hat_cap": hat_cap, "hat_beanie": hat_beanie, "hat_fedora": hat_fedora, "hat_straw": hat_straw, "hat_beret": hat_beret, "hat_hood": hat_hood,
    "face_gasmask": face_gasmask, "face_goggles": face_goggles, "face_bandana": face_bandana, "face_scarf": face_scarf,
}
