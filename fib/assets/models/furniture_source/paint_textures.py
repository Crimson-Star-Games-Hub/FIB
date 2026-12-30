"""Pinta les teles i la catifa de les cases (traços de pinzell i teixit fets amb numpy).

Ús: blender --background --python assets/models/furniture_source/paint_textures.py
Surt a `assets/materials/furniture/` (imatges pròpies, sense fonts externes).
"""
import os

import bpy
import numpy as np

OUT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "materials", "furniture"))
S = 512


def noise(rng, n, seed_scale=1):
    g = rng.random((n + 1, n + 1))
    t = np.linspace(0, n, S, endpoint=False)
    i = t.astype(int)
    f = t - i
    f = f * f * (3 - 2 * f)
    a = g[i][:, i] * (1 - f)[None, :] + g[i][:, i + 1] * f[None, :]
    b = g[i + 1][:, i] * (1 - f)[None, :] + g[i + 1][:, i + 1] * f[None, :]
    return a * (1 - f)[:, None] + b * f[:, None]


Y, X = np.mgrid[0:S, 0:S] / S
Y = 1 - Y


def C(*v):
    return np.array(v, float)


def put(img, mask, color, shade=None):
    c = np.broadcast_to(C(*color), img.shape).copy()
    if shade is not None:
        c = np.clip(c * shade[..., None], 0, 1)
    m = np.clip(mask, 0, 1)[..., None]
    img[:] = img * (1 - m) + c * m


def soft(d, w=0.004):
    return np.clip(0.5 - d / w, 0, 1)


def ell(cx, cy, rx, ry):
    return np.sqrt(((X - cx) / rx) ** 2 + ((Y - cy) / ry) ** 2) - 1


def rect(x0, x1, y0, y1):
    return np.maximum(np.maximum(x0 - X, X - x1), np.maximum(y0 - Y, Y - y1))


def sea(rng):
    """Molí de vent i salines al capvespre."""
    n1, n2 = noise(rng, 5), noise(rng, 14)
    t = np.clip((Y - 0.42) / 0.58, 0, 1)[..., None]
    img = C(.80, .55, .33) * (1 - t) ** 1.5 + C(.36, .45, .50) * (1 - (1 - t) ** 1.5)
    cloud = np.clip((n1 * 0.6 + n2 * 0.4 - 0.52) * 5, 0, 1) * np.clip((Y - 0.5) * 4, 0, 1)
    put(img, cloud * 0.8, (.86, .70, .56))
    put(img, soft(ell(.70, .50, .035, .045), .2), (.97, .82, .52))
    put(img, soft(Y - (.455 + .035 * np.sin(X * 7) + .02 * n1), .01), (.32, .32, .36))
    put(img, soft(Y - .42, .006), (.44, .47, .46), .85 + .4 * n2)
    glow = np.exp(-((X - .70) / .08) ** 2) * (Y < .42) * (n2 > .42)
    put(img, glow * .8, (.92, .70, .42))
    put(img, soft(Y - (.17 + .10 * X + .03 * n1), .01), (.42, .33, .20), .6 + .8 * n2)
    for x0 in (.10, .55):
        put(img, soft(np.abs(Y - (.24 + x0 * .1 + .02 * X)) - .006, .006) * (X > x0) * (X < x0 + .35), (.62, .55, .42))
    w = .058 - .05 * (Y - .22)
    put(img, soft(np.maximum(np.abs(X - .27) - w, np.maximum(.21 - Y, Y - .60)), .004), (.76, .71, .61), .62 + .55 * np.clip((X - .20) / .13, 0, 1))
    put(img, soft(np.maximum(np.abs(X - .27) - (.68 - Y) * .62, np.maximum(.60 - Y, Y - .69)), .004), (.24, .17, .13))
    put(img, soft(rect(.255, .285, .21, .30)), (.15, .11, .09))
    for k in range(8):
        a = np.pi * k / 4 + .2
        dx, dy = X - .27, (Y - .60) * .8
        u, v = dx * np.cos(a) + dy * np.sin(a), -dx * np.sin(a) + dy * np.cos(a)
        put(img, soft(np.maximum(np.abs(v) - .0025, np.maximum(-u, u - .21)), .003), (.20, .15, .12))
        put(img, soft(np.maximum(np.abs(v - .10 * (u - .03) - .006) - .10 * (u - .03) - .004, np.maximum(.07 - u, u - .20)), .004), (.83, .76, .63))
    return img


def still(rng):
    """Gerro amb flors sobre una taula."""
    n1, n2 = noise(rng, 4), noise(rng, 12)
    img = np.broadcast_to(C(.26, .20, .15), (S, S, 3)) * (.55 + .9 * n1 * (1.2 - .6 * np.abs(X - .3)))[..., None]
    put(img, soft(Y - .22, .006), (.46, .31, .19), .7 + .5 * n2)
    put(img, soft(ell(.60, .20, .30, .05), .3) * .6, (.10, .07, .05))
    for i in range(38):
        a = rng.uniform(.15, np.pi - .15)
        r = rng.uniform(.10, .32)
        cx, cy = .5 + np.cos(a) * r * 1.0, .52 + np.sin(a) * r * .95
        put(img, soft(ell(cx, cy, rng.uniform(.025, .06), rng.uniform(.015, .03)), .4), (.20, .27, .13), .7 + .7 * n2)
    lit = np.clip(1.15 - (X - .38) * 2.4, .45, 1.25)
    r = .085 + .06 * np.sin(np.clip((Y - .16) / .27, 0, 1) * np.pi) - .02 * (Y > .40)
    put(img, soft(np.maximum(np.abs(X - .5) - r, np.maximum(.15 - Y, Y - .46)), .004), (.40, .52, .56), lit)
    put(img, soft(np.maximum(np.abs(X - .5) - r, np.abs(Y - .33) - .012), .004), (.70, .66, .54), lit)
    pal = ((.80, .30, .20), (.88, .62, .26), (.86, .80, .68), (.62, .18, .20), (.82, .50, .46))
    for i in range(26):
        a, q = rng.uniform(.05, np.pi - .05), rng.uniform(.02, .29)
        cx, cy, k = .5 + np.cos(a) * q * 1.05, .55 + np.sin(a) * q, rng.uniform(.030, .062)
        col = C(*pal[rng.integers(len(pal))])
        th = np.arctan2(Y - cy, X - cx)
        d = np.hypot(X - cx, (Y - cy) * 1.1) / k
        put(img, soft(d - (.82 + .18 * np.cos(th * rng.integers(5, 8) + i)), .15), col, np.clip(.55 + .55 * d + .3 * (cy - .5) + .25 * np.cos(th - 2.2), .3, 1.25))
        put(img, soft(d - .22, .2), (.30, .18, .08))
    for cx, cy, k, c in ((.24, .16, .055, (.72, .40, .14)), (.33, .13, .052, (.76, .46, .16)), (.76, .15, .05, (.45, .13, .10))):
        d = ell(cx, cy, k, k * .85)
        put(img, soft(d, .1), c, np.clip(1.05 - .6 * np.hypot((X - cx) / k + .35, (Y - cy) / k - .4), .35, 1.3))
    return img


def village(rng):
    """Carrer blanc amb campanar i xiprers."""
    n1, n2 = noise(rng, 5), noise(rng, 16)
    t = Y[..., None]
    img = C(.70, .72, .66) * (1 - t) + C(.30, .46, .58) * t
    put(img, np.clip((n1 - .5) * 4, 0, 1) * .6, (.84, .82, .74))
    put(img, soft(Y - (.44 + .10 * np.sin(X * 4 + .6)), .01), (.42, .42, .34), .8 + .4 * n2)
    put(img, soft(rect(.42, .58, .30, .74)), (.76, .62, .42), np.where(X < .52, 1.05, .70))
    put(img, soft(np.maximum(np.abs(X - .5) - (.86 - Y) * .75, np.maximum(.74 - Y, Y - .86)), .004), (.52, .26, .17), np.where(X < .52, 1.05, .7))
    put(img, soft(np.minimum(rect(.475, .525, .60, .67), ell(.5, .67, .025, .025) * .025)), (.13, .11, .10))
    for x0, x1, h, c in ((.0, .24, .50, (.88, .84, .74)), (.20, .40, .42, (.80, .73, .60)), (.62, .82, .46, (.86, .80, .68)), (.78, 1.0, .56, (.90, .86, .78))):
        put(img, soft(rect(x0, x1, .0, h)), c, (.62 if x0 > .5 else 1.0) * (.88 + .24 * n2))
        put(img, soft(rect(x0 - .012, x1 + .012, h, h + .035)), (.58, .29, .18), .8 + .5 * n2)
        for wx in (x0 + .05, x1 - .08):
            put(img, soft(rect(wx, wx + .035, h - .15, h - .07)), (.17, .24, .26))
        put(img, soft(rect((x0 + x1) / 2 - .025, (x0 + x1) / 2 + .025, .16, .29)), (.26, .20, .15))
    road = np.abs(X - .5) - (.09 + (.32 - Y) * .9)
    put(img, soft(np.maximum(road, Y - .32), .01), (.64, .54, .38), .75 + .5 * n2)
    put(img, soft(np.maximum(road, Y - (.05 + .5 * X * .5)), .02) * .6, (.34, .30, .28))
    for cx, h in ((.34, .66), (.66, .72), (.71, .60)):
        put(img, soft(ell(cx, h / 2 + .13, .028, h / 2 - .10), .1), (.12, .19, .11), .7 + .9 * n2)
    return img


def strokes(img, rng):
    """Repinta la imatge amb pinzellades de gros a fi, seguint-ne els contorns."""
    lum = img.mean(2)
    for _ in range(2):
        lum = (lum + np.roll(lum, 2, 0) + np.roll(lum, -2, 0) + np.roll(lum, 2, 1) + np.roll(lum, -2, 1)) / 5
    gy, gx = np.gradient(lum)
    ang = np.arctan2(gx, -gy) + (noise(rng, 6) - .5) * 1.4
    mag = np.hypot(gx, gy)
    out, h = img * .8, np.zeros((S, S))
    for size, count in ((15, 2600), (8, 7000), (4, 9000)):
        r = size * 2
        yy, xx = np.mgrid[-r:r + 1, -r:r + 1]
        done = 0
        while done < count:
            cx, cy = rng.integers(0, S, 2)
            done += 1
            if size == 4 and mag[cy, cx] < .012:
                continue
            a = ang[cy, cx]
            u, v = xx * np.cos(a) + yy * np.sin(a), -xx * np.sin(a) + yy * np.cos(a)
            bristle = .75 + .25 * np.sin(v * 2.4 + rng.uniform(0, 6))
            m = np.clip(1.6 - np.maximum(np.abs(u) / (size * 1.5), np.abs(v) / (size * .42)) * 1.4, 0, 1) * bristle
            y0, y1, x0, x1 = max(0, cy - r), min(S, cy + r + 1), max(0, cx - r), min(S, cx + r + 1)
            m = m[y0 - cy + r:y1 - cy + r, x0 - cx + r:x1 - cx + r]
            col = np.clip(img[cy, cx] * rng.uniform(.88, 1.12) + rng.uniform(-.02, .02, 3), 0, 1)
            out[y0:y1, x0:x1] = out[y0:y1, x0:x1] * (1 - m[..., None]) + col * m[..., None]
            h[y0:y1, x0:x1] = h[y0:y1, x0:x1] * (1 - m) + m * bristle.max() * m
    crack = np.abs(noise(rng, 24) - .5) < .008
    varnish = C(.93, .84, .66) * (.80 + .25 * noise(rng, 4))[..., None]
    return np.clip(out * varnish * np.where(crack, .82, 1)[..., None], 0, 1), h


def rug(rng):
    """Catifa de nusos: sanefes, camp de garlandes i medalló, amb desgast."""
    x, y = np.abs(X - .5) * 2.46, np.abs(Y - .5) * 1.78
    ex, ey = 1.23 - x, .89 - y
    e = np.minimum(ex, ey)
    red, navy, cream, ochre, green = (.38, .09, .07), (.09, .12, .20), (.72, .63, .46), (.62, .40, .16), (.20, .27, .19)
    img = np.broadcast_to(C(*red), (S, S, 3)).copy()
    along = np.where(ex < ey, y, x)
    for a, b, c in ((0, .03, navy), (.03, .06, cream), (.06, .22, navy), (.22, .25, cream), (.25, .28, ochre)):
        put(img, (e >= a) & (e < b), c)
    p = (along % .12) - .06
    q = e - .14
    put(img, soft(np.abs(p) + np.abs(q) - .042, .006), ochre)
    put(img, soft(np.abs(p) + np.abs(q) - .022, .006), red)
    put(img, soft(np.abs(np.abs(p) - .06) + np.abs(q) - .020, .006), cream)
    field = e > .28
    fx, fy = (x % .17) - .085, (y % .17) - .085
    fl = np.hypot(fx, fy) - .030 - .010 * np.cos(np.arctan2(fy, fx) * 6)
    put(img, soft(fl, .006) * field, cream)
    put(img, soft(np.hypot(fx, fy) - .014, .006) * field, navy)
    put(img, soft(np.abs(np.abs(fx) - np.abs(fy)) - .004, .004) * field * (np.hypot(fx, fy) > .055), green)
    for k, c in ((.52, navy), (.48, cream), (.46, ochre), (.36, navy), (.33, red), (.20, cream), (.17, green), (.08, ochre)):
        th = np.arctan2(y, x + 1e-6)
        put(img, soft(np.hypot(x * .72, y) - k * (1 + .06 * np.cos(th * 16)), .006), c)
    put(img, soft((1.02 - .28) * 1.0 - (x + y * .9) + .42, .006) * field, navy)
    knots = .86 + .14 * np.sin(np.arange(S) * np.pi * .9)[:, None] * np.sin(np.arange(S) * np.pi * .9)[None, :]
    wear = np.clip((noise(rng, 7) * .6 + noise(rng, 20) * .4 - .50) * 3, 0, .55)
    img = img * (1 - wear[..., None]) + C(.50, .43, .33) * wear[..., None]
    img = img * (.80 + .35 * noise(rng, 5))[..., None] * knots[..., None] * (.92 + .16 * rng.random((S, S)))[..., None]
    return np.clip(img, 0, 1), knots


def save(name, rgb):
    im = bpy.data.images.new(name, S, S, alpha=False)
    px = np.ones((S, S, 4), np.float32)
    px[..., :3] = rgb[::-1]
    im.pixels.foreach_set(px.ravel())
    im.file_format = "JPEG"
    im.filepath_raw = os.path.join(OUT, name + ".jpg")
    bpy.context.scene.render.image_settings.quality = 90
    im.save()


def normal(h, k):
    gy, gx = np.gradient(h)
    n = np.dstack([-gx * k, gy * k, np.ones_like(h)])
    return n / np.linalg.norm(n, axis=2, keepdims=True) * .5 + .5


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for i, (name, fn) in enumerate((("painting_a", sea), ("painting_b", still), ("painting_c", village))):
        r = np.random.default_rng(40 + i)
        rgb, height = strokes(fn(r), r)
        save(name + "_color", rgb)
        save(name + "_normal", normal(height, 1.6))
    rgb, height = rug(np.random.default_rng(9))
    save("rug_color", rgb)
    print("PINTAT")
