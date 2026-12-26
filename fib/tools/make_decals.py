"""Genera textures de decal (RGBA PNG) per a la passada de brutícia del joc."""
import os, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

OUT = r"F:\FIB\fib\assets\materials\decals"
TMP = r"C:\Users\admin\AppData\Local\Temp\opencode"
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(20261218)
R = random.Random(20261218)


def smooth_noise(size, cells, seed):
    r = np.random.default_rng(seed)
    small = r.random((cells, cells)).astype(np.float32)
    im = Image.fromarray((small * 255).astype(np.uint8), "L").resize((size, size), Image.BICUBIC)
    return np.asarray(im, dtype=np.float32) / 255.0


def fbm(size, seed, cells=(4, 8, 16, 32, 64), weights=(0.35, 0.27, 0.18, 0.12, 0.08)):
    out = np.zeros((size, size), dtype=np.float32)
    for c, w in zip(cells, weights):
        out += w * smooth_noise(size, c, seed + c * 17)
    return out


def blur(arr, rad):
    im = Image.fromarray(np.clip(arr * 255, 0, 255).astype(np.uint8), "L")
    if rad > 0:
        im = im.filter(ImageFilter.GaussianBlur(rad))
    return np.asarray(im, dtype=np.float32) / 255.0


def save_rgba(name, rgb, alpha):
    """rgb: HxWx3 float 0..1 o HxW; alpha: HxW float 0..1."""
    if rgb.ndim == 2:
        rgb = np.dstack([rgb, rgb, rgb])
    arr = np.dstack([np.clip(rgb, 0, 1) * 255, np.clip(alpha, 0, 1) * 255]).astype(np.uint8)
    Image.fromarray(arr, "RGBA").save(os.path.join(OUT, name), optimize=True)
    print("  ", name, os.path.getsize(os.path.join(OUT, name)) // 1024, "KB")


SIZE = 512
# ---------------------------------------------------------------- damp_stain
n = fbm(SIZE, 11, cells=(3, 6, 12, 24, 48))
yy, xx = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32)
dx = (xx - SIZE / 2) / (SIZE * 0.44)
dy = (yy - SIZE / 2) / (SIZE * 0.38)
dist = np.sqrt(dx * dx + dy * dy)
blob = np.clip(1.15 - dist + (n - 0.5) * 0.85, 0, 1)
alpha = np.clip((blob - 0.12) * 2.6, 0, 1) ** 1.4
alpha = blur(alpha, 1.2)
edge = np.clip(1.0 - np.abs(blob - 0.22) * 6.0, 0, 1)  # vora més fosca
rgb = np.clip(0.72 + (n - 0.5) * 0.35 - edge * 0.25, 0, 1)
save_rgba("damp_stain.png", rgb, alpha * 0.92)

# ---------------------------------------------------------------- damp_streak
# columnes de regalims verticals: soroll estirat en Y
def stretched_noise(size, sx, sy, seed):
    r = np.random.default_rng(seed)
    small = r.random((sy, sx)).astype(np.float32)
    im = Image.fromarray((small * 255).astype(np.uint8), "L").resize((size, size), Image.BICUBIC)
    return np.asarray(im, dtype=np.float32) / 255.0

sn = stretched_noise(SIZE, 26, 3, 31)
sn2 = stretched_noise(SIZE, 80, 5, 47)
top = np.clip(1.0 - yy / (SIZE * 1.08), 0, 1) ** 0.55
col = np.clip((sn - 0.42) * 3.8, 0, 1) * (0.55 + 0.45 * np.clip((sn2 - 0.35) * 2.0, 0, 1))
alpha = np.clip(col * (0.25 + 0.95 * top) - 0.18, 0, 1)
alpha *= np.clip(1.0 - np.abs(xx - SIZE / 2) / (SIZE * 0.48), 0, 1) ** 0.4
alpha = blur(alpha, 1.0)
rgb = np.clip(0.62 + (sn2 - 0.5) * 0.3, 0, 1)
save_rgba("damp_streak.png", rgb, alpha * 1.4)

# ---------------------------------------------------------------- plaster_chip
n1 = fbm(SIZE, 61, cells=(4, 8, 16, 32, 64))
n2 = fbm(SIZE, 77, cells=(8, 16, 32, 64), weights=(0.3, 0.3, 0.25, 0.15))
c = np.sqrt(((xx - SIZE * 0.5) / (SIZE * 0.36)) ** 2 + ((yy - SIZE * 0.5) / (SIZE * 0.30)) ** 2)
chip = np.clip(1.08 - c + (n1 - 0.5) * 0.9, 0, 1)
alpha = np.clip((chip - 0.28) * 9.0, 0, 1)
holes = np.clip((n2 - 0.62) * 12.0, 0, 1) * np.clip((chip - 0.5) * 2.0, 0, 1)
alpha *= (1.0 - 0.7 * holes)
rim = np.clip(1.0 - np.abs(chip - 0.32) * 14.0, 0, 1)
rgb = np.clip(0.50 + (n2 - 0.5) * 0.30 - rim * 0.22, 0, 1)
rgb = np.dstack([rgb * 1.02, rgb * 0.98, rgb * 0.92])
save_rgba("plaster_chip.png", rgb, alpha)

# ---------------------------------------------------------------- crack
im = Image.new("L", (SIZE, SIZE), 0)
dr = ImageDraw.Draw(im)
def branch(x, y, ang, length, width, depth):
    pts = [(x, y)]
    steps = max(6, int(length / 6))
    for i in range(steps):
        ang += R.uniform(-0.32, 0.32)
        x += math.cos(ang) * 6.5
        y += math.sin(ang) * 6.5
        pts.append((x, y))
        if depth > 0 and R.random() < 0.10:
            branch(x, y, ang + R.choice([-1, 1]) * R.uniform(0.5, 1.1), length * 0.45, max(1, width - 1), depth - 1)
    for i in range(len(pts) - 1):
        w = max(1, int(round(width * (1 - i / len(pts)) + 0.5)))
        dr.line([pts[i], pts[i + 1]], fill=255, width=w)
for k in range(3):
    sx, sy = SIZE * 0.5 + R.uniform(-40, 40), SIZE * 0.5 + R.uniform(-40, 40)
    branch(sx, sy, R.uniform(0, 2 * math.pi), SIZE * 0.42, 4, 2)
ca = np.asarray(im.filter(ImageFilter.GaussianBlur(0.6)), dtype=np.float32) / 255.0
ca = np.clip(ca * 1.8, 0, 1)
# vora clara de la fractura al costat fosc
rgb = np.clip(0.24 + 0.1 * blur(ca, 3), 0, 1)
save_rgba("crack.png", rgb, ca)

# ---------------------------------------------------------------- moss_patch
n = fbm(SIZE, 101, cells=(5, 10, 20, 40, 80))
n2 = fbm(SIZE, 131, cells=(24, 48, 96), weights=(0.4, 0.35, 0.25))
c = np.sqrt(((xx - SIZE * 0.5) / (SIZE * 0.40)) ** 2 + ((yy - SIZE * 0.5) / (SIZE * 0.36)) ** 2)
blob = np.clip(1.05 - c + (n - 0.5) * 1.0, 0, 1)
alpha = np.clip((blob - 0.22) * 7.0, 0, 1) * np.clip(0.35 + (n2 - 0.35) * 2.0, 0, 1)
alpha = blur(alpha, 1.0)
g = np.clip(0.28 + (n - 0.45) * 0.45 + (n2 - 0.5) * 0.4, 0, 1)
rgb = np.dstack([g * 0.55 + 0.05, g * 0.95 + 0.08, g * 0.32 + 0.03])
save_rgba("moss_patch.png", np.clip(rgb, 0, 1), alpha)

# ---------------------------------------------------------------- oil_stain
n = fbm(SIZE, 201, cells=(3, 6, 12, 24, 48))
c = np.sqrt((dx * 0.95) ** 2 + (dy * 1.25) ** 2)
blob = np.clip(1.05 - c + (n - 0.5) * 0.75, 0, 1)
alpha = np.clip((blob - 0.1) * 2.2, 0, 1) ** 1.25
alpha = blur(alpha, 2.0)
sheen = np.clip((n - 0.45) * 2.0, 0, 1)
rgb = np.dstack([0.10 + sheen * 0.08, 0.10 + sheen * 0.07, 0.12 + sheen * 0.08])
save_rgba("oil_stain.png", np.clip(rgb, 0, 1), alpha * 0.94)

# ---------------------------------------------------------------- rust_streak
sn = stretched_noise(SIZE, 20, 3, 301)
sn2 = stretched_noise(SIZE, 64, 5, 311)
top = np.clip(1.05 - yy / (SIZE * 1.05), 0, 1) ** 0.45
col = np.clip((sn - 0.40) * 4.0, 0, 1) * (0.5 + 0.5 * np.clip((sn2 - 0.3) * 2.0, 0, 1))
alpha = np.clip(col * (0.18 + 0.95 * top) - 0.16, 0, 1)
alpha = blur(alpha, 0.8)
rgb = np.dstack([0.48 + (sn2 - 0.5) * 0.2, 0.22 + (sn2 - 0.5) * 0.12, 0.08 + (sn2 - 0.5) * 0.05])
save_rgba("rust_streak.png", np.clip(rgb, 0, 1), alpha * 1.35)

# ---------------------------------------------------------------- blood_stain
n = fbm(SIZE, 401, cells=(4, 8, 16, 32))
c = np.sqrt((dx * 1.1) ** 2 + (dy * 1.2) ** 2)
blob = np.clip(1.0 - c + (n - 0.5) * 0.7, 0, 1)
drops = np.zeros_like(blob)
r = np.random.default_rng(411)
for _ in range(26):
    a = r.uniform(0, 2 * math.pi); rad = r.uniform(0.55, 1.25) * SIZE * 0.34
    cx, cy = SIZE / 2 + math.cos(a) * rad, SIZE / 2 + math.sin(a) * rad * 0.9
    rr = r.uniform(3, 11)
    drops = np.maximum(drops, np.clip(1.3 - np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2) / rr, 0, 1))
alpha = np.clip(np.maximum(np.clip((blob - 0.15) * 3.0, 0, 1), drops), 0, 1)
rgb = np.dstack([0.26 + 0.12 * n, 0.025 + 0.02 * n, 0.02 + 0.015 * n])
save_rgba("blood_stain.png", np.clip(rgb, 0, 1), alpha * 0.9)


# ---------------------------------------------------------------- cartells i pintades
import random as _random
import sys as _sys

_sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_signs as _signs  # reutilitza tipografies, emblemes i text amb caràcter

font = _signs.font


def torn_alpha(w, h, seed, border=9):
    """Vores estripades i escalades (paper vell), amb cantonades i forats."""
    r = np.random.default_rng(seed)
    rr = _random.Random(seed)
    n = smooth_noise(max(w, h), 7, seed)[:h, :w]
    n2 = smooth_noise(max(w, h), 26, seed + 7)[:h, :w]
    yy2, xx2 = np.mgrid[0:h, 0:w].astype(np.float32)
    d = np.minimum.reduce([xx2, yy2, w - 1 - xx2, h - 1 - yy2])
    a = np.clip((d - border + (n - 0.5) * border * 3.0 + (n2 - 0.5) * 5.0) / 3.0, 0, 1)
    # dues cantonades estripades de mides diferents
    for cx, cy, size in ((w - 1, 0, rr.uniform(34, 70)), (0, h - 1, rr.uniform(22, 46))):
        dist = (cx - xx2) * (1 if cx > w / 2 else -1) * 0.0 + np.abs(xx2 - cx) + np.abs(yy2 - cy)
        cut = size - dist + (n2 - 0.5) * 28.0
        a *= 1.0 - np.clip(cut / 7.0, 0, 1)
    # estrips laterals i un forat petit
    bite_x = rr.uniform(w * 0.15, w * 0.85)
    a *= 1.0 - np.clip((18.0 - np.abs(xx2 - bite_x) * 1.0 - np.abs(yy2 - 0) * 0.2 + (n - 0.5) * 22.0) / 5.0, 0, 1) * (yy2 < 30.0)
    hx, hy, hr = rr.uniform(w * 0.18, w * 0.82), rr.uniform(h * 0.2, h * 0.8), rr.uniform(3.0, 7.0)
    hole = np.clip(1.2 - np.sqrt((xx2 - hx) ** 2 + (yy2 - hy) ** 2) / hr, 0, 1)
    a *= 1.0 - hole
    return np.clip(a, 0, 1)


def _poster_layer(w, h):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def _draw_poster_text(layer, text, box, font_name, color, rng, tracking=0.04,
                      jitter=0.01, rot=1.0, stroke=0, stroke_fill=None, tilt=0.0,
                      squeeze=1.0):
    _signs.draw_text_charwise(layer, text, box, font_name, color, rng,
                              tracking=tracking, jitter=jitter, rot_jit=rot,
                              stroke=stroke, stroke_fill=stroke_fill, tilt=tilt,
                              squeeze=squeeze)


def make_poster(name, spec, seed):
    """Cartell de paret (decal 1024×1024) amb paper vell, tinta esvaïda,
    emblema propi i tipografia distinta per a cada cartell."""
    w, h = 512, 660
    rng = _random.Random(seed)
    nrng = np.random.default_rng(seed)
    paper_col = spec["paper"]
    ink = spec["ink"]
    accent = spec["accent"]
    # --- paper: fibra, humitats, rovell de vores i taques ---
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    arr = np.zeros((h, w, 3), dtype=np.float32)
    for c in range(3):
        arr[..., c] = paper_col[c] / 255.0
    n = fbm(max(w, h), seed, cells=(6, 14, 30, 60))[:h, :w]
    stain = fbm(max(w, h), seed + 9, cells=(3, 7, 14))[:h, :w]
    arr *= (0.80 + 0.30 * n[..., None])
    # taques d'humitat grogues/marronoses
    damp = np.clip((stain - 0.42) * 2.4, 0, 1)[..., None]
    arr = arr * (1.0 - 0.42 * damp) + np.array([0.50, 0.38, 0.23]) * 0.36 * damp
    # anell d'aigua
    ring_cx, ring_cy = rng.uniform(0.2, 0.8) * w, rng.uniform(0.25, 0.8) * h
    ring_r = np.sqrt((xx - ring_cx) ** 2 + (yy - ring_cy) ** 2)
    ring = np.clip(1.0 - np.abs(ring_r - 74.0) / 6.0, 0, 1) + np.clip(1.0 - np.abs(ring_r - 58.0) / 3.0, 0, 1) * 0.5
    arr *= (1.0 - 0.20 * ring[..., None] * (0.5 + stain[..., None]))
    # fongs/brutícia a la part baixa
    bottom = np.clip((yy / h - 0.60) * 2.2, 0, 1)
    mold = np.clip((fbm(max(w, h), seed + 17, cells=(10, 22, 44, 88))[:h, :w] - 0.54) * 5.0, 0, 1) * bottom
    arr = arr * (1.0 - 0.4 * mold[..., None]) + np.array([0.18, 0.22, 0.14]) * 0.5 * mold[..., None]
    # --- disseny imprès ---
    layer = _poster_layer(w, h)
    d = ImageDraw.Draw(layer)
    # marc
    frame = spec.get("frame", "double")
    lw = 4
    if frame == "double":
        d.rectangle([16, 16, w - 16, h - 16], outline=accent + (255,), width=lw + 1)
        d.rectangle([25, 25, w - 25, h - 25], outline=ink + (255,), width=2)
    elif frame == "stripes":
        d.rectangle([14, 14, w - 14, h - 14], outline=ink + (255,), width=3)
        for k in range(4):
            off = 14 + k * 7
            d.line([(off, 14), (14, off)], fill=accent + (255,), width=3)
            d.line([(w - off, 14), (w - 14, off)], fill=accent + (255,), width=3)
            d.line([(off, h - 14), (14, h - off)], fill=accent + (255,), width=3)
            d.line([(w - off, h - 14), (w - 14, h - off)], fill=accent + (255,), width=3)
    elif frame == "hand":
        for k in range(2):
            off = 14 + k * 6
            pts = [(off, off), (w - off, off + rng.uniform(-3, 3)), (w - off + rng.uniform(-3, 3), h - off),
                   (off + rng.uniform(-2, 2), h - off), (off, off)]
            d.line(pts, fill=(accent if k == 0 else ink) + (255,), width=4 if k == 0 else 2, joint="curve")
    # capçalera
    header = spec["header"]
    hdr_box = [32, 34, w - 32, 118]
    hdr_fill = spec.get("header_fill", accent)
    if spec.get("header_band", True):
        d.rectangle(hdr_box, fill=hdr_fill + (255,))
    hdr_col = spec.get("header_color", (240, 232, 212))
    _draw_poster_text(layer, header, (hdr_box[0] + 8, hdr_box[1] + 6, hdr_box[2] - 8, hdr_box[3] - 6),
                      spec["font_header"], hdr_col, rng, tracking=0.05, jitter=0.006,
                      rot=0.5, stroke=0)
    # emblema
    icon_name = spec.get("icon")
    icon_col = spec.get("icon_color", ink)
    icon_acc = spec.get("icon_accent", accent)
    top_y = 136
    if icon_name and spec.get("icon_side", "left") == "left":
        ib = (34, top_y + 4, 148, top_y + 118)
        _signs.ICONS[icon_name](d, ib, icon_col + (255,), icon_acc + (255,), rng)
        body_x0 = 162
    elif icon_name:
        ib = (w - 150, top_y + 4, w - 34, top_y + 118)
        _signs.ICONS[icon_name](d, ib, icon_col + (255,), icon_acc + (255,), rng)
        body_x0 = 34
    else:
        body_x0 = 40
    # cos de text: línies amb mides i tipografies pròpies
    y = float(top_y + (6 if icon_name else 34))
    body_right = w - 36
    for item in spec["lines"]:
        text, fname, fh, col = item[:4]
        if text == "":
            y += fh
            continue
        stroke = int(item[4]) if len(item) > 4 else 0
        box = (body_x0 if y < top_y + 128 else 38, y, body_right, y + fh)
        _draw_poster_text(layer, text, box, fname, col + (255,), rng,
                          tracking=float(item[5]) if len(item) > 5 else 0.03,
                          jitter=0.008, rot=0.9, stroke=stroke, stroke_fill=ink + (255,))
        y += fh + 8
    # línies de farciment / subratllat
    if spec.get("rule", True):
        d.line([44, int(y + 4), w - 44, int(y + 4)], fill=ink + (220,), width=3)
    # segell inclinat
    stamp = spec.get("stamp")
    if stamp:
        sl = _poster_layer(w, h)
        sd = ImageDraw.Draw(sl)
        sx0, sy0, sx1, sy1 = 262, 426, w - 48, 512
        sd.rectangle([sx0, sy0, sx1, sy1], outline=accent + (230,), width=5)
        sd.rectangle([sx0 + 6, sy0 + 6, sx1 - 6, sy1 - 6], outline=accent + (200,), width=2)
        _draw_poster_text(sl, stamp, (sx0 + 10, sy0 + 8, sx1 - 10, sy1 - 8),
                          "impact.ttf", accent + (230,), rng, tracking=0.08,
                          jitter=0.006, rot=0.5, tilt=float(spec.get("stamp_tilt", -6.0)))
        layer.alpha_composite(sl)
    # petits segells / preus
    for tag in spec.get("tags", []):
        tx, ty, txt = tag
        d.ellipse([tx - 28, ty - 22, tx + 28, ty + 22], outline=ink + (220,), width=3)
        _draw_poster_text(layer, txt, (tx - 25, ty - 15, tx + 25, ty + 15),
                          "impact.ttf", ink + (240,), rng, tracking=0.0, jitter=0.0, rot=0.0)
    # cinta adhesiva a les cantonades
    tape_col = spec.get("tape", (196, 178, 128))
    for (cx, cy, ang) in ((34, 34, -38), (w - 34, 34, 38), (34, h - 34, 38), (w - 34, h - 34, -38)):
        tw, th = 68, 22
        t = Image.new("RGBA", (tw + 8, th + 8), (0, 0, 0, 0))
        td = ImageDraw.Draw(t)
        td.rectangle([4, 4, tw + 3, th + 3], fill=tape_col + (150,))
        td.line([(4, 4), (tw + 3, th + 3)], fill=(120, 104, 66, 120), width=1)
        td.line([(tw + 3, 4), (4, th + 3)], fill=(120, 104, 66, 120), width=1)
        t = t.rotate(ang, resample=Image.BICUBIC, expand=True)
        layer.alpha_composite(t, (int(cx - t.width / 2), int(cy - t.height / 2)))
    # --- composició: tinta desgastada sobre paper ---
    larr = np.asarray(layer, dtype=np.float32) / 255.0
    lrgb, la = larr[..., :3], larr[..., 3]
    ink_wear = fbm(max(w, h), seed + 23, cells=(12, 24, 48, 96))[:h, :w]
    ink_fade = np.clip(0.45 + 0.85 * ink_wear, 0, 1)
    scr = Image.new("L", (w, h), 0)
    sdw = ImageDraw.Draw(scr)
    for _ in range(12):
        x0, y0 = rng.uniform(0, w), rng.uniform(0, h)
        ln = rng.uniform(15, 90)
        ang = rng.uniform(-0.6, 0.6)
        sdw.line([x0, y0, x0 + np.cos(ang) * ln, y0 + np.sin(ang) * ln], fill=rng.randint(100, 220), width=rng.choice([1, 2]))
    scr_m = np.asarray(scr, dtype=np.float32) / 255.0
    lrgb = lrgb * (0.80 + 0.28 * ink_wear[..., None])
    la = la * np.clip(ink_fade * 1.22 - scr_m * 0.7, 0, 1)
    # plegats: dues línies de plec més fosca
    for fx, fy, vert in ((0.505, 0.0, True), (0.0, 0.49, False)):
        if vert:
            fold = np.exp(-((xx - w * fx) / 3.0) ** 2)
        else:
            fold = np.exp(-((yy - h * fy) / 3.0) ** 2)
        arr *= (1.0 - 0.22 * fold[..., None])
        arr += 0.06 * np.clip(np.roll(fold, 3 if vert else 0, axis=1 if vert else 0), 0, 1)[..., None] if vert else 0.0
    out = arr * (1.0 - 0.92 * la[..., None]) + lrgb * la[..., None] * 0.92
    # vores cremades/fosques
    edge = np.minimum.reduce([xx, yy, w - 1 - xx, h - 1 - yy])
    e = np.clip(1.0 - edge / 44.0, 0, 1)[..., None]
    out = out * (1.0 - 0.42 * e) + np.array([0.24, 0.18, 0.10]) * 0.20 * e
    # brutícia final
    dirt = fbm(max(w, h), seed + 31, cells=(5, 11, 23))[:h, :w]
    out *= (0.86 + 0.22 * dirt[..., None])
    base = Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)).convert("RGBA")
    alpha = torn_alpha(w, h, seed + 3)
    base.putalpha(Image.fromarray((alpha * 255).astype(np.uint8), "L"))
    # lleuger gir sobre el canvas 1024×1024 (decal quadrat)
    ang = rng.uniform(-2.2, 2.2)
    base = base.rotate(ang, resample=Image.BICUBIC, expand=True)
    canvas = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    canvas.alpha_composite(base, ((1024 - base.width) // 2, (1024 - base.height) // 2))
    canvas.save(os.path.join(OUT, name), optimize=True)
    print("  ", name, os.path.getsize(os.path.join(OUT, name)) // 1024, "KB")


make_poster("poster_hospital.png", {
    "paper": (214, 200, 166), "ink": (40, 34, 28), "accent": (142, 34, 28),
    "header": "HOSPITAL GENERAL", "font_header": "bahnschrift.ttf",
    "icon": "cross_badge", "icon_color": (54, 42, 34), "icon_accent": (150, 34, 28),
    "icon_side": "left",
    "lines": [
        ("SERVICIOS MÍNIMOS", "impact.ttf", 42, (142, 34, 28), 0, 0.05),
        ("Se atenderán únicamente", "georgiab.ttf", 27, (44, 36, 28), 0, 0.02),
        ("urgencias graves", "georgiab.ttf", 30, (44, 36, 28), 0, 0.02),
        ("", "arial.ttf", 10, (44, 36, 28)),
        ("Conserve la calma", "bahnschrift.ttf", 30, (36, 48, 62), 0, 0.04),
        ("El Raso · Servicio de Urgencias", "timesi.ttf", 19, (66, 54, 42), 0, 0.02),
    ],
    "stamp": "AVISO", "stamp_tilt": -7.0, "frame": "double",
}, 501)
make_poster("poster_voluntarios.png", {
    "paper": (204, 194, 168), "ink": (34, 38, 44), "accent": (150, 42, 30),
    "header": "AVISO A LA POBLACIÓN", "font_header": "impact.ttf",
    "header_fill": (38, 52, 66), "header_color": (232, 224, 202),
    "icon": "crest", "icon_color": (42, 52, 64), "icon_accent": (150, 42, 30),
    "icon_side": "left",
    "lines": [
        ("SE BUSCAN", "bahnschrift.ttf", 38, (40, 48, 60), 0, 0.08),
        ("VOLUNTARIOS", "impact.ttf", 56, (150, 42, 30), 0, 0.04),
        ("para la defensa de El Raso", "segoescb.ttf", 27, (36, 38, 42), 0, 0.02),
        ("", "arial.ttf", 8, (40, 40, 40)),
        ("Pregunte en el Ayuntamiento", "georgiab.ttf", 23, (40, 44, 52), 0, 0.02),
    ],
    "stamp": "URGENTE", "stamp_tilt": -8.0, "frame": "stripes",
}, 523)
make_poster("poster_mercado.png", {
    "paper": (208, 190, 146), "ink": (58, 46, 30), "accent": (146, 54, 38),
    "header": "COMPRA · VENTA", "font_header": "BOOKOSB.TTF",
    "header_fill": (38, 88, 84), "header_color": (232, 220, 186),
    "icon": "basket", "icon_color": (48, 64, 52), "icon_accent": (158, 58, 40),
    "icon_side": "left",
    "lines": [
        ("MERCADO DE EL RASO", "BOOKOSB.TTF", 33, (146, 54, 38), 0, 0.04),
        ("Abierto de 8 a 14 h", "Inkfree.ttf", 30, (44, 58, 52), 1, 0.02),
        ("", "arial.ttf", 6, (40, 40, 40)),
        ("Se compran chatarra,", "georgiab.ttf", 25, (48, 42, 34), 0, 0.02),
        ("pilas y bidones", "georgiab.ttf", 27, (48, 42, 34), 0, 0.02),
        ("PAGO EN VAINAS", "impact.ttf", 34, (146, 54, 38), 0, 0.06),
    ],
    "stamp": "OFERTAS", "stamp_tilt": 5.0, "frame": "hand",
    "tags": [(80, 566, "5"), (432, 566, "10")],
}, 541)

def make_graffiti(name, text, col, seed):
    s = 1024
    im = Image.new("L", (s, s), 0)
    dr = ImageDraw.Draw(im)
    f = font("impact.ttf", 190 if len(text) <= 8 else 140)
    if " " in text and len(text) > 9:
        parts = text.split(" ")
        half = len(parts) // 2
        l1, l2 = " ".join(parts[:half]), " ".join(parts[half:])
        for i, ln in enumerate((l1, l2)):
            tw = dr.textlength(ln, font=f)
            dr.text(((s - tw) / 2 + R.uniform(-12, 12), 300 + i * 190 + R.uniform(-8, 8)), ln, fill=255, font=f)
    else:
        tw = dr.textlength(text, font=f)
        dr.text(((s - tw) / 2, 420), text, fill=255, font=f)
    # erosió i esquitxos d'esprai
    a = np.asarray(im, dtype=np.float32) / 255.0
    n = fbm(s, seed, cells=(8, 16, 32, 64))
    a = a * np.clip(0.35 + n * 1.5, 0, 1)
    # esquitxos aleatoris
    r = np.random.default_rng(seed + 5)
    splat = np.zeros_like(a)
    yy2, xx2 = np.mgrid[0:s, 0:s].astype(np.float32)
    for _ in range(90):
        cx, cy, rr = r.uniform(80, s - 80), r.uniform(260, 800), r.uniform(1, 5)
        if r.random() < 0.88:
            continue
        splat = np.maximum(splat, np.clip(1.4 - np.sqrt((xx2 - cx) ** 2 + (yy2 - cy) ** 2) / rr, 0, 1))
    a = np.clip(blur(a, 0.7) * 1.25 + splat * 0.85, 0, 1) * np.clip(1 - np.abs(xx2 - s / 2) / (s * 0.49), 0, 1) ** 0.2
    rgb = np.dstack([np.full((s, s), col[0] / 255.0), np.full((s, s), col[1] / 255.0), np.full((s, s), col[2] / 255.0)])
    save_rgba(name, rgb, a * 0.9)

make_graffiti("graffiti_no_futuro.png", "NO HAY FUTURO", (118, 26, 22), 701)
make_graffiti("graffiti_resistid.png", "RESISTID", (28, 28, 30), 733)
print("FI decals")
