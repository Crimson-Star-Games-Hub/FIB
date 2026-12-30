"""Pinta els tres papers de paret i les catifes de la mansió.

Dibuixos propis; els papers són periòdics i duen purpurina (canal de metall).
Ús: blender --background --python assets/models/furniture_source/paint_mansion.py
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np

import paint_motel as PM
import paint_textures as PT

S, X, Y = PM.S, PM.X, PM.Y
soft, wrap, base, put = PM.soft, PM.wrap, PM.base, PM.put
GOLD, DEEP = (.66, .47, .20), (.045, .105, .085)


def fans(rng):
    """Escates en ventall: verd ampolla amb raigs i vores daurades."""
    img, gold = base(DEEP), np.zeros((S, S))
    w, step = .25, .125
    for row in range(0, 9):
        cy = row * step
        shift = .125 if row % 2 else 0.0
        u, v = wrap(X + shift, w), Y - cy
        r = np.sqrt(u ** 2 + v ** 2)
        inside = soft(r - .125) * (v < 0.0 + .001)
        put(img, inside, (.040, .115, .092) if row % 2 else (.052, .135, .108))
        gold = gold * (1 - inside)
        a = np.arctan2(-v, u)
        ray = soft(np.abs(((a / np.pi * 10) % 1) - .5) / 10 * np.pi * r - .0012, .002) * (r > .030) * (r < .096)
        g = np.maximum.reduce([soft(np.abs(r - .1225) - .0020, .002), soft(np.abs(r - .104) - .0010, .002), soft(r - .020, .002), ray]) * inside
        put(img, g, GOLD)
        gold = np.maximum(gold, g)
    return img, gold * .5, gold


def scales(rng):
    """Angles encadenats de crema i bronze, amb rombes."""
    img, gold = base((.40, .335, .245)), np.zeros((S, S))
    u, v = np.abs(wrap(X, .25)), wrap(Y, .25)
    for k, (d, t, col) in enumerate(((0.0, .011, (.235, .150, .085)), (.036, .0022, GOLD), (.060, .0022, GOLD), (-.036, .0022, GOLD), (.092, .006, (.30, .225, .15)))):
        q = (v + u * 1.0 + d + .0625) / .125
        g = soft(np.abs(q - np.round(q)) * .125 - t, .002)
        put(img, g, col)
        gold = np.maximum(gold * (1 - g), g if col is GOLD else 0)
    r = np.abs(wrap(X + .125, .25)) + np.abs(wrap(Y + .03, .25))
    for q, col in ((.026, (.235, .150, .085)), (.017, GOLD), (.008, (.40, .335, .245))):
        g = soft(r - q, .002)
        put(img, g, col)
        gold = gold * (1 - g) + g * (col is GOLD)
    return img, gold * .4, gold


def lilies(rng):
    """Lliris estilitzats de crema i or sobre granat fosc."""
    img, gold = base((.155, .040, .042)), np.zeros((S, S))
    for sx, sy in ((0, 0), (.125, .25)):
        u, v = wrap(X + sx, .25), wrap(Y + sy, .5)
        stem = soft(np.abs(np.abs(u) - .012 - .05 * np.clip(v + .02, 0, 1)) - .0013, .002) * (v > -.02) * (v < .20)
        put(img, stem, GOLD)
        gold = np.maximum(gold, stem)
        for ang, ln, wd, col in ((-.95, .105, .020, (.62, .50, .33)), (.95, .105, .020, (.62, .50, .33)), (-.45, .135, .022, (.52, .37, .23)),
                                 (.45, .135, .022, (.52, .37, .23)), (0.0, .155, .021, (.70, .60, .42))):
            du = u * np.sin(ang) - (v + .02) * np.cos(ang)
            dv = u * np.cos(ang) + (v + .02) * np.sin(ang)
            body = np.abs(dv) - wd * np.sin(np.clip(du / ln, 0, 1) ** .8 * np.pi) ** .9
            m = soft(np.where((du > 0) & (du < ln), body, .1))
            put(img, m, col)
            edge = m * soft(np.abs(body + .003) - .0014, .002)
            put(img, edge, GOLD)
            gold = np.maximum(gold * (1 - m), edge)
        dot = soft(np.hypot(u, v - .215) - .009, .002)
        put(img, dot, GOLD)
        gold = np.maximum(gold, dot)
    return img, gold * .5, gold


def metro(rng):
    """Rajola blanca bisellada a trencajunt, de 20 × 10 cm."""
    row = np.floor(Y * 8)
    fx = (X * 4 + .5 * (row % 2)) % 1
    fy = (Y * 8) % 1
    col = np.floor(X * 4 + .5 * (row % 2)) % 4
    d = np.minimum(np.minimum(fx, 1 - fx) * .25, np.minimum(fy, 1 - fy) * .125)
    tone = np.random.default_rng(3).random((8, 4))[row.astype(int), col.astype(int)]
    img = np.broadcast_to(PT.C(.86, .845, .79), (S, S, 3)) * (.93 + .10 * tone)[..., None]
    img = img * (.97 + .05 * PM.grain(rng, 9))[..., None]
    joint = soft(d - .0022, .0016)
    put(img, joint, (.33, .30, .25))
    h = np.clip(d - .002, 0, .013) / .013 * 7.0
    return img, h


def rug(rng, field, frame, light, accent):
    """Catifa de ventalls: camp llis, sanefa esglaonada i ventalls als racons."""
    A = 4.4 / 2.6
    x, y = (PM.X - .5) * A, PM.Y - .5
    img = base(frame)
    d = np.minimum(A / 2 - np.abs(x), .5 - np.abs(y))
    for q, col in ((.030, light), (.038, frame), (.060, accent), (.066, field)):
        put(img, soft(q - d, .003), col)
    qx, qy = A / 2 - .066 - np.abs(x), .5 - .066 - np.abs(y)
    r, a = np.hypot(qx, qy), np.arctan2(qy, qx)
    for k, q in enumerate((.36, .33, .25, .22, .13)):
        put(img, soft(r - q, .003) * (d > .066), (light, frame, accent, field, light)[k])
    ray = soft(np.abs(((a / (np.pi / 2) * 7) % 1) - .5) / 7 * r - .004, .003) * (r < .33) * (r > .25)
    put(img, ray, light)
    c = np.abs(x) / 1.7 + np.abs(y)
    for q, col in ((.250, light), (.240, frame), (.185, accent), (.175, field), (.090, light), (.080, frame)):
        put(img, soft(c - q, .003), col)
    for s in (-1, 1):
        for k in range(3):
            put(img, soft(np.abs(np.abs(x) - .47 - .035 * k) - .004, .003) * (np.abs(y) < .13 - .03 * k), light)
    pile = rng.random((S, S))
    pile = (pile + np.roll(pile, 1, 0) + np.roll(pile, 1, 1)) / 3
    return img * (.72 + .56 * pile)[..., None] * (.90 + .2 * PT.noise(rng, 5))[..., None]


if __name__ == "__main__":
    PM.paint((("paperfans", fans, .80), ("paperscales", scales, .82), ("paperlilies", lilies, .82)), 110)
    PM.paint((("metrotile", metro, .16),), 130, (metro,))
    PT.save("rug_deco_color", rug(np.random.default_rng(5), (.23, .045, .045), (.040, .036, .034), (.56, .44, .27), (.045, .12, .10)))
