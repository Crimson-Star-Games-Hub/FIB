"""Pinta els tres papers de paret i la moqueta del motel d'El Raso.

Dibuixos propis i periòdics (sense costura). Van a la carpeta de conjunts de
textura perquè `PbrShaderMaterial` els pugui fer servir com qualsevol altre.
Ús: blender --background --python assets/models/furniture_source/paint_motel.py
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import bpy
import numpy as np

import paint_textures as PT

ROOT = os.path.normpath(os.path.join(HERE, "..", "..", "materials", "ambientcg"))
S = 1024
PT.S = S
Y, X = np.mgrid[0:S, 0:S] / S
C, put = PT.C, PT.put


def soft(d, w=0.0025):
    return np.clip(0.5 - d / w, 0, 1)


def wrap(a, period):
    """Distància amb signe al centre de la cel·la, periòdica."""
    return (a / period - np.floor(a / period) - 0.5) * period


def grain(rng, n):
    """Soroll periòdic (es repeteix a la vora)."""
    g = rng.random((n, n))
    t = np.arange(S) / S * n
    i = t.astype(int)
    f = t - i
    f = f * f * (3 - 2 * f)
    j = (i + 1) % n
    a = g[i][:, i] * (1 - f)[None] + g[i][:, j] * f[None]
    b = g[j][:, i] * (1 - f)[None] + g[j][:, j] * f[None]
    return a * (1 - f)[:, None] + b * f[:, None]


def base(color):
    return np.broadcast_to(C(*color), (S, S, 3)).copy()


def ovals(rng):
    """Ovals encadenats de l'any seixanta-i-tants: ocre, marró i crema."""
    img = base((.66, .53, .32))
    h = np.zeros((S, S))
    for sx, sy in ((0, 0), (.125, .25)):
        u, v = wrap(X + sx, .25), wrap(Y + sy, .5)
        r = np.sqrt((u / .108) ** 2 + (v / .215) ** 2)
        for q, col in ((1.0, (.36, .20, .10)), (.86, (.76, .67, .48)), (.66, (.54, .31, .13)), (.42, (.36, .20, .10)), (.24, (.80, .70, .48))):
            put(img, soft((r - q) * .10), col)
            h += soft((r - q) * .10, .006) * .3
    return img, h


def stripes(rng):
    """Ratlles verdes amb un ramet entre banda i banda."""
    img = base((.66, .63, .50))
    h = np.zeros((S, S))
    u = wrap(X, .25)
    put(img, soft(np.abs(u) - .052), (.38, .46, .36))
    for q in (.064, .072):
        put(img, soft(np.abs(np.abs(u) - q) - .0016), (.46, .35, .17))
    put(img, soft(np.abs(u) - .0016), (.58, .60, .46))
    x, y = wrap(X + .125, .25), wrap(Y, .25)
    put(img, soft(np.abs(x - .010 * np.sin((y + .125) * 25.13)) - .0014), (.30, .38, .25))
    for k in range(6):
        cy = -.10 + .04 * k
        s = -1 if k % 2 else 1
        cx = s * .020 + .010 * np.sin((cy + .125) * 25.13)
        a = s * .7
        du, dv = (x - cx) * np.cos(a) + (y - cy) * np.sin(a), -(x - cx) * np.sin(a) + (y - cy) * np.cos(a)
        put(img, soft(np.sqrt((du / .015) ** 2 + (dv / .006) ** 2) * .008 - .008), (.32, .41, .27))
        h += soft(np.sqrt((du / .015) ** 2 + (dv / .006) ** 2) * .008 - .008, .004) * .4
    for k in range(5):
        a = np.pi * 2 * k / 5
        put(img, soft(np.hypot(x - .010 * np.cos(a) - .004, y - .010 * np.sin(a) + .004) - .0072), (.60, .25, .17))
    put(img, soft(np.hypot(x - .004, y + .004) - .0050), (.70, .54, .22))
    return img, h


def flora(rng):
    """Fulles grans estilitzades de color terra sobre blau fosc apagat."""
    img = base((.27, .34, .36))
    h = np.zeros((S, S))
    for sx, sy, m in ((0, 0, 1), (.25, .25, -1)):
        u, v = wrap(X + sx, .5) * m, wrap(Y + sy, .5)
        put(img, soft(np.abs(u - .025 * np.sin(v * 12.566)) - .0030), (.56, .48, .33))
        for k in range(7):
            t = -.150 + .058 * k
            for s in (-1, 1):
                a = s * .85
                ln, wd = .088 - .007 * abs(k - 2.5), .021
                cx, cy = .025 * np.sin(t * 12.566) + s * ln * .62, t - ln * .42
                du, dv = (u - cx) * np.cos(a) - (v - cy) * np.sin(a) * -1, -(u - cx) * np.sin(a) + (v - cy) * np.cos(a)
                du, dv = (u - cx) * np.cos(-a * s * s) + (v - cy) * np.sin(-a), -(u - cx) * np.sin(-a) + (v - cy) * np.cos(-a)
                body = np.abs(dv) - wd * np.clip(1 - (du / (ln * .62)) ** 2, 0, 1)
                col = (.60, .42, .26) if (k + (s > 0)) % 3 else (.66, .60, .45)
                m_ = soft(np.where(np.abs(du) < ln * .62, body, .1))
                put(img, m_, col)
                put(img, m_ * soft(np.abs(dv) - .0012), (.32, .25, .18))
                h += m_ * .4
    return img, h


def carpet(rng):
    """Moqueta d'hotel: hexàgons encadenats granats, ocres i blau nit."""
    img = base((.20, .055, .048))
    h = np.zeros((S, S))
    for sx, sy in ((0, 0), (.125, .25)):
        u, v = np.abs(wrap(X + sx, .25)), np.abs(wrap(Y + sy, .5))
        d = np.maximum(u * 2.0, u + v * 1.02) - .218
        for q, w, col in ((0.0, .010, (.42, .25, .085)), (-.034, .010, (.055, .070, .105))):
            put(img, soft(np.abs(d - q) - w, .004), col)
        put(img, soft(d + .098, .004), (.36, .20, .075))
        put(img, soft(d + .135, .004), (.055, .070, .105))
        put(img, soft(d + .165, .004), (.50, .37, .19))
    pile = rng.random((S, S))
    pile = (pile + np.roll(pile, 1, 0) + np.roll(pile, 1, 1) + np.roll(pile, 2, 0)) / 4
    img *= (.62 + .76 * pile)[..., None]
    return img, h * .1 + pile * 5.0


def put_file(folder, slot, rgb, size=S):
    out = os.path.join(ROOT, folder)
    os.makedirs(out, exist_ok=True)
    im = bpy.data.images.new(slot, size, size, alpha=False)
    px = np.ones((size, size, 4), np.float32)
    px[..., :3] = np.clip(rgb, 0, 1)[::-1]
    im.pixels.foreach_set(px.ravel())
    im.file_format = "JPEG"
    im.filepath_raw = os.path.join(out, folder + "_" + slot + ".jpg")
    bpy.context.scene.render.image_settings.quality = 88
    im.save()


def paint(items, seed, flat=()):
    """Pinta cada conjunt [carpeta, dibuix, rugositat]; `flat` no porta fibra de paper."""
    for n, (folder, fn, rough) in enumerate(items):
        rng = np.random.default_rng(seed + n)
        rgb, height, *gold = fn(rng)
        if fn not in flat:
            # Fibra del paper i envelliment suau, també periòdics
            fibre = rng.random((S, S))
            fibre = (fibre + np.roll(fibre, 1, 1) + np.roll(fibre, 2, 1) + np.roll(fibre, 3, 1)) / 4
            rgb = rgb * (.86 + .13 * grain(rng, 6) + .05 * grain(rng, 24) + .10 * (fibre - .5))[..., None]
            height = height * 2.0 + fibre * 1.2
        gy, gx = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) / 2, (np.roll(height, -1, 1) - np.roll(height, 1, 1)) / 2
        nm = np.dstack([-gx * .5, gy * .5, np.ones_like(height)])
        put_file(folder, "color", rgb)
        put_file(folder, "normal", nm / np.linalg.norm(nm, axis=2, keepdims=True) * .5 + .5)
        if gold:
            # La purpurina: metall i més llisa que el paper
            m = gold[0]
            put_file(folder, "orm", np.dstack([np.ones_like(m), rough + (.38 - rough) * m, m * .85]))
        else:
            put_file(folder, "orm", np.broadcast_to(C(1, rough, 0), (64, 64, 3)), 64)
    print("PINTAT")


if __name__ == "__main__":
    paint((("paperovals", ovals, .84), ("paperstripes", stripes, .86), ("paperflora", flora, .84), ("carpetmotel", carpet, .96)), 70, (carpet,))
