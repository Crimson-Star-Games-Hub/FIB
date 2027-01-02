"""Receptes de cada casc, barret i màscara, i l'índex de totes les peces."""
import math

import numpy as np

import armors
from fittings import HEAD, dents
from gear_kit import smooth, unit

# --- Caps -------------------------------------------------------------------
def shell(g, mat, rim, off, thick, relief=None, nu=36, nv=12, bevel=0.003, top=89.5, crown=False):
    """Casquet: `rim(a)` és l'elevació de la vora en graus segons l'angle.
    `crown`: el relleu continua fins al cim (si no, s'hi esvaeix)."""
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
        return f.center + f.ray(a, e) * (r + off + thick * lift[j] + extra * (1.0 if crown else 1 - w)), (x, y)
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
    band(g, "webbing", level_rim(33, -4, 9), 0.022, 0.0185, 0.002)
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
    # Nervis emmotllats de davant a darrere: són relleu del mateix casquet.
    def ribs(a, e):
        side, up = math.cos(e) * math.sin(a), math.sin(e)
        ridge = max(math.exp(-((side - x) / 0.055) ** 4) for x in (-0.30, 0.0, 0.30))
        return 0.0050 * ridge * float(smooth(0.52, 0.72, up))
    shell(g, "hard_hat", rim, 0.018, 0.003, ribs, 97, 26, crown=True)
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
    g.grid("canvas", peak, 23, 9, HEAD, flip=None)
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
    "armor_carrier": armors.carrier, "armor_scrap": armors.scrap, "armor_tyre": armors.tyre,
    "armor_leather": armors.leather, "armor_riot": armors.riot, "armor_deco": armors.deco,
    "helmet_combat": helmet_combat, "helmet_scrap": helmet_scrap, "helmet_works": helmet_works, "helmet_riot": helmet_riot,
    "hat_cap": hat_cap, "hat_beanie": hat_beanie, "hat_fedora": hat_fedora, "hat_straw": hat_straw, "hat_beret": hat_beret, "hat_hood": hat_hood,
    "face_gasmask": face_gasmask, "face_goggles": face_goggles, "face_bandana": face_bandana, "face_scarf": face_scarf,
}
