"""Celles i pestanyes pèl a pèl. Les celles són targetes petites de l'atles de
cabell; les pestanyes, fils opacs que s'afinen (sense alfa no fan serra)."""
import math

import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

from groom import Groom, smooth

# (x, alçada sobre l'ull, mig gruix) al llarg de la cella, en metres.
BROW = {
    "male": ([0.0125, 0.024, 0.038, 0.050, 0.058], [0.0135, 0.0165, 0.0185, 0.0165, 0.0120], [0.0028, 0.0034, 0.0028, 0.0017, 0.0006]),
    "female": ([0.0135, 0.024, 0.037, 0.048, 0.055], [0.0130, 0.0160, 0.0190, 0.0175, 0.0140], [0.0018, 0.0021, 0.0017, 0.0011, 0.0005]),
}
BROW_HAIRS = {"male": 190, "female": 150}
# Pestanyes de dalt i de baix: quantes i com són de llargues.
LASHES = {"male": ((34, 0.0058), (20, 0.0028)), "female": ((46, 0.0088), (24, 0.0036))}


def brows(g, eye):
    xs, ys, half = BROW[g.head.gender]
    rng = g.rng
    for side in (-1.0, 1.0):
        for i in range(BROW_HAIRS[g.head.gender]):
            s = (i + float(rng.random())) / BROW_HAIRS[g.head.gender]
            x = xs[0] + (xs[-1] - xs[0]) * s
            mid, wide = float(np.interp(x, xs, ys)), float(np.interp(x, xs, half))
            v = float(rng.uniform(-1, 1))
            hit = g.head.skin.ray_cast(Vector((side * x, eye[1] + mid + v * wide, 0.30)), Vector((0, 0, -1)))
            if hit[0] is None:
                continue
            p, n = hit[0], hit[1]
            # Drets a prop del nas, ajaguts cap a la templa a la resta.
            lay = smooth(0.0, 0.28, s)
            comb = Vector((side * (0.35 + 0.9 * lay), 0.95 * (1 - lay) + 0.15 - 0.55 * v * lay - 0.35 * s, -0.15))
            comb += Vector(rng.normal(0, 0.10, 3))
            long = (0.0085 - 0.0025 * s) * float(rng.uniform(0.75, 1.15))
            pts, outs = g.grow(p, n, long, 3, lambda q, t, c=comb: c, lambda t: 0.0005 + 0.0008 * t, lift=0.15, hug=0.6, shoulders=False)
            g.card(pts, outs, 0.0019, int(rng.choice([4, 5, 5])), 1.0, root_dark=0.95, taper=0.6, v_range=(0.45, 0.98),
                   roll=float(rng.normal(0, 0.2)), soft=0.2, curve=0.15)


def _lid(head, ball, x, eye, up):
    """Punt de la vora de la parpella a l'abscissa `x`."""
    low, high = 0.0, 0.016 * up
    if _covered(head, ball, x, eye[1] + low) or not _covered(head, ball, x, eye[1] + high):
        return None
    for _ in range(18):
        mid = (low + high) * 0.5
        if _covered(head, ball, x, eye[1] + mid):
            high = mid
        else:
            low = mid
    return head.skin.ray_cast(Vector((x, eye[1] + high, 0.30)), Vector((0, 0, -1)))[0]


def _covered(head, ball, x, y):
    o, d = Vector((x, y, 0.30)), Vector((0, 0, -1))
    skin, eye = head.skin.ray_cast(o, d), ball.ray_cast(o, d)
    return eye[0] is None or (skin[0] is not None and skin[3] < eye[3])


def lashes(g, eye, ball):
    rng = g.rng
    for side in (-1.0, 1.0):
        for up, (count, long) in zip((1.0, -1.0), LASHES[g.head.gender]):
            for i in range(count):
                t = (i + float(rng.uniform(0.2, 0.8))) / count
                x = 0.0165 + 0.0265 * t
                root = _lid(g.head, ball, side * x, eye, up)
                if root is None:
                    continue
                fan = (t - 0.42) * 1.5
                size = long * (0.55 + 0.45 * math.sin(math.pi * min(t * 0.85 + 0.12, 1.0))) * float(rng.uniform(0.85, 1.1))
                d = Vector((side * fan, 0.10 * up, 1.0)).normalized()
                rise = Vector((side * fan * 0.4, up * (1.25 if up > 0 else 0.7), 0.25))
                p, base = root + Vector((0, 0, 0.0002)), len(g.pos)
                w = 0.00034 if up > 0 else 0.00024
                across = Vector((1.0, 0.0, -side * fan)).normalized()
                for k in range(4):
                    s = k / 3
                    q = p + (d * s + rise * (s * s * 0.55)) * size
                    for e in ((-1.0, 1.0) if k < 3 else (0.0,)):
                        g.pos.append(tuple(q + across * (e * w * (1.0 - 0.75 * s))))
                        g.org.append(tuple(root))
                        g.nrm.append(tuple((Vector((0, up * 0.6, 0.8)) + across * e * 0.3).normalized()))
                        g.uv.append((0.55, 0.10))
                        g.col.append((1.0, 0.5, s, 1.0))
                for k in range(2):
                    a = base + k * 2
                    g.idx += [a, a + 1, a + 3, a, a + 3, a + 2]
                g.idx += [base + 4, base + 5, base + 6]


def build(head, name, eyes):
    verts, tris = eyes
    eye = (verts.min(axis=0) + verts.max(axis=0)) * 0.5
    groom = Groom(head, 500 + len(name))
    head.cover_ears = False
    if name == "Eyebrows":
        brows(groom, eye)
    else:
        lashes(groom, eye, BVHTree.FromPolygons([Vector(v) for v in verts], [tuple(int(i) for i in t) for t in tris]))
    return groom.arrays()


NAMES = ("Eyebrows", "Eyelashes")
