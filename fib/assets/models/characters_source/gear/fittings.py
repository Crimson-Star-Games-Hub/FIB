"""Peces que comparteixen les armadures: jupa, corretges, sivelles, butxaques, genolleres."""
import math

import numpy as np

from gear_kit import unit

HEAD = {"head": 1.0}
CHEST = {"spine_03": 1.0}
SIDES = ("l", "r")


def shoulder(s, lame=2):
    """Ossos d'una làmina d'espatllera: la de dalt es queda a l'espatlla i les de
    sota segueixen el braç. Totes al braç, la vora del coll s'aixecava en baixar-lo."""
    arm = (0.30, 0.55, 0.78, 0.90, 0.95)[lame]
    return {"upperarm_" + s: arm, "clavicle_" + s: 1.0 - arm}


def outline(rows, count=9, inset=4.0):
    """Punts al llarg de les vores laterals d'una placa, per als reblons."""
    out = []
    rows = np.array(rows, float)
    for t in np.linspace(0.08, 0.92, count):
        h, a, b = (float(np.interp(t, np.linspace(0, 1, len(rows)), rows[:, c])) for c in range(3))
        out += [(a + inset, h), (b - inset, h)]
    return out


def dents(seed, depth=0.0035):
    """Bonys amples d'una planxa colpejada a mà (els petits són a la textura)."""
    rng = np.random.default_rng(seed)
    k = rng.uniform(18, 48, (5, 2)) * rng.choice([-1, 1], (5, 2))
    f = rng.uniform(0, 6.28, 5)
    return lambda x, y: depth * float(np.sin(k[:, 0] * x + k[:, 1] * y + f).mean())


def jerkin(g, mat, off=0.021, thick=0.0035, low=0.06, straps=(0.044, 0.108)):
    """Jupa sense mànigues sota les plaques: sense res a sota, semblava que surassin."""
    t = g.rig.torso
    crease = lambda x, y: 0.0016 * math.sin(y * 60 + 2.4 * math.sin(x * 22)) * math.cos(x * 15)
    front = [(low, -91, 91), (0.50, -91, 91), (0.63, -76, 76), (0.74, -52, 52), (0.84, -42, 42), (0.90, -37, 37)]
    rear = [(low, 89, 271), (0.50, 89, 271), (0.63, 106, 254), (0.76, 128, 232), (0.88, 140, 220), (0.96, 146, 214)]
    g.sheet(mat, t, front, off, thick, 13, 9, crease, corner=0.006, scoop=0.13)
    g.sheet(mat, t, rear, off, thick, 13, 8, crease, corner=0.006, scoop=0.05)
    shoulder_straps(g, mat, *straps, off, thick, 40, 150)


def shoulder_straps(g, mat, x0, x1, off=0.026, thick=0.005, a0=12, a1=168, **kw):
    for s in (-1, 1):
        lo, hi = sorted((s * x0, s * x1))
        # Al marc `over` l'alçada és X i l'angle va de davant a darrere per dalt.
        g.sheet(mat, g.rig.over, [(lo, a0, a1), (hi, a0, a1)], off, thick, nu=16, nv=1, corner=0, bind="skin", **kw)


def side_straps(g, mat, heights, tall=0.030, a0=52, a1=128, off=0.027, thick=0.0035, buckle="steel", at=10):
    for h in heights:
        dh = tall / (g.rig.neck - g.rig.hip) / 2
        for s in (-1, 1):
            lo, hi = sorted((s * a0, s * a1))
            g.sheet(mat, g.rig.torso, [(h - dh, lo, hi), (h + dh, lo, hi)], off, thick, nu=10, nv=1, corner=0.004, bevel=0.002)
            if buckle:
                g.buckle(buckle, g.rig.torso, s * (a0 + at), h, 0.026, tall * 1.35, off + thick)


def limb_cap(g, mat, limb, rows, bone, off, thick, **kw):
    for s in SIDES:
        bind = {n % s if "%s" in n else n: v for n, v in bone.items()}
        g.sheet(mat, g.rig.limbs["%s_%s" % (limb, s)], rows, off, thick, bind=bind, **kw)


def limb_straps(g, mat, limb, heights, bone, off, thick=0.003, tall=0.022, buckle=None, at=100, sides=SIDES):
    for s in sides:
        f = g.rig.limbs["%s_%s" % (limb, s)]
        dh = tall / f.length / 2
        for h in heights:
            g.sheet(mat, f, [(h - dh, -180, 180), (h + dh, -180, 180)], off, thick, nu=14, nv=1, corner=0, bevel=0.0018, bind={bone % s: 1.0})
            if buckle:
                g.buckle(buckle, f, at, h, 0.018, tall * 1.35, off + thick, {bone % s: 1.0}, 0.0016)


def belt(g, mat, h=0.13, tall=0.045, off=0.036, buckle="steel"):
    dh = tall / (g.rig.neck - g.rig.hip) / 2
    g.sheet(mat, g.rig.torso, [(h - dh, -180, 180), (h + dh, -180, 180)], off, 0.004, nu=28, nv=1, corner=0, bevel=0.002)
    # Punta que sobra, passada per la sivella.
    g.sheet(mat, g.rig.torso, [(h - dh * 0.92, 4, 34), (h + dh * 0.92, 4, 34)], off + 0.004, 0.0035, nu=6, nv=1, corner=0.012, bevel=0.002)
    if buckle:
        g.buckle(buckle, g.rig.torso, 2, h, 0.046, tall * 1.3, off + 0.005, wire=0.0030)


def pouch(g, mat, a, h, w, tall, deep, off, flap=None, tab="webbing"):
    """Butxaca amb solapa, tira per estirar-la i fermall."""
    t, dh = g.rig.torso, tall / (g.rig.neck - g.rig.hip)
    bulge = lambda x, y: 0.0022 * math.sin(y * 130 + a)
    g.plate_row(mat, t, a, h, w, tall, off, deep, nu=5, nv=7, corner=0.008, bevel=0.006, relief=bulge)
    g.plate_row(flap or mat, t, a, h + dh * 0.31, w * 1.06, tall * 0.44, off + deep + 0.0035, 0.0030, nu=5, nv=3, corner=0.007, bevel=0.0018)
    if tab:
        g.plate_row(tab, t, a, h + dh * 0.10, 0.020, tall * 0.34, off + deep + 0.0068, 0.0022, nu=2, nv=3, corner=0.003, bevel=0.0012)
        g.rivets("steel", t, [(a, h + dh * 0.16)], off + deep + 0.0088, 0.0052)


def knees(g, mat, strap, relief=None, buckle="steel"):
    for s in SIDES:
        f, bind = g.rig.limbs["calf_" + s], {"calf_" + s: 0.75, "thigh_" + s: 0.25}
        dome = relief or (lambda x, y: 0.010 * float(np.exp(-(x / 0.040) ** 2 - (y / 0.050) ** 2)))
        rows = [(-0.12, -40, 40), (-0.03, -60, 60), (0.09, -54, 54), (0.17, -36, 36)]
        g.sheet("padding", f, [(-0.15, -58, 58), (0.19, -54, 54)], 0.030, 0.008, 8, 4, None, bind, corner=0.014)
        g.sheet(mat, f, rows, 0.039, 0.004, 10, 8, dome, bind, corner=0.014)
        g.rivets("steel", f, [(x, h) for h in (-0.03, 0.09) for x in (-48, 48)], 0.0435, 0.0045, bind)
        for h in (-0.06, 0.08):
            g.sheet(strap, f, [(h, -180, 180), (h + 0.05, -180, 180)], 0.036, 0.003, 14, 1, bind=bind, corner=0, bevel=0.0018)


def chain(g, mat, path, size=0.0075, wire=0.0017, bind="trunk"):
    """Cadena: anelles alternades, cadascuna girada un quart."""
    path = np.array(path, float)
    run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))])
    count = max(int(run[-1] / (size * 1.75)), 2)
    at = lambda d: np.array([np.interp(d, run, path[:, k]) for k in range(3)])
    for i in range(count):
        d = run[-1] * (i + 0.5) / count
        c, along = at(d), unit(at(d + 0.004) - at(d - 0.004))
        out = unit(np.array([c[0], 0, c[2]]))
        side = unit(np.cross(along, out))
        wide = side if i % 2 else unit(out * 0.5 + side * 0.5)
        ring = [c + along * math.cos(q) * size * 1.25 + wide * math.sin(q) * size * 0.80 for q in np.linspace(0, math.tau, 8, endpoint=False)]
        g.tube(mat, ring, wire, 4, bind, closed=True)


def lacing(g, mat, frame, side_a, side_b, low, high, turns, off, bind="trunk", radius=0.0018, eyelet="brass"):
    """Cordó en creu entre dues vores, amb traus."""
    for k in range(turns):
        h0, h1 = (low + (high - low) * q / turns for q in (k, k + 1))
        for a, b in ((side_a, side_b), (side_b, side_a)):
            g.tube(mat, [frame.at(a + (b - a) * q, h0 + (h1 - h0) * q, off + 0.003 * math.sin(q * math.pi)) for q in (0, 0.25, 0.5, 0.75, 1)], radius, 5, bind)
        if eyelet:
            g.rivets(eyelet, frame, [(side_a, h0), (side_b, h0)], off - 0.0015, 0.0042, bind)
