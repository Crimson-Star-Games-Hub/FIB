"""Genera les cares de rètol (PNG RGBA) de tots els cartells físics del joc.

Cada cartell té la seva pròpia composició: tipografia (de les fonts del
sistema), paleta, emblema o dibuix, marc i desgast (rovell, pintura escalada,
regalims, ratllades, brutícia). Els textos són en castellà perquè són cartells
físics d'El Raso.

Sortida: `fib/assets/materials/signs/*.png` + `manifest.json`, que llegeix
`scripts/sign_library.gd` per aparellar cada rètol amb la seva textura.
Ús: `python fib/tools/make_signs.py [filtre]`
"""
import json
import math
import os
import random
import sys
import unicodedata

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

# Pillow exigeix amplades enteres: arrodonim qualsevol amplada float.
for _mname in ("line", "polygon", "rectangle", "rounded_rectangle", "ellipse", "arc", "pieslice"):
    _orig = getattr(ImageDraw.ImageDraw, _mname)

    def _wrap(self, *args, __orig=_orig, **kwargs):
        if "width" in kwargs and kwargs["width"] is not None:
            kwargs["width"] = max(1, int(round(kwargs["width"])))
        return __orig(self, *args, **kwargs)

    setattr(ImageDraw.ImageDraw, _mname, _wrap)

OUT = r"F:\FIB\fib\assets\materials\signs"
FONT_DIR = r"C:\Windows\Fonts"
os.makedirs(OUT, exist_ok=True)

ONLY = sys.argv[1].lower() if len(sys.argv) > 1 else ""

_FONT_CACHE = {}


def font(name, size):
    key = (name, max(6, int(round(size))))
    if key in _FONT_CACHE:
        return _FONT_CACHE[key]
    for cand in (name, "arialbd.ttf", "arial.ttf"):
        try:
            f = ImageFont.truetype(os.path.join(FONT_DIR, cand), key[1])
            _FONT_CACHE[key] = f
            return f
        except Exception:
            pass
    f = ImageFont.load_default()
    _FONT_CACHE[key] = f
    return f


def slug(text):
    s = unicodedata.normalize("NFKD", text).encode("ascii", "ignore").decode()
    s = s.upper()
    return "".join(c if c.isalnum() else "_" for c in s).strip("_")


def seed_of(text):
    h = 2166136261
    for ch in text.encode("utf-8"):
        h = ((h ^ ch) * 16777619) & 0xFFFFFFFF
    return h


def smooth_noise(h, w, cells, seed):
    r = np.random.default_rng(seed)
    n = max(2, int(cells))
    small = r.random((n, n)).astype(np.float32)
    im = Image.fromarray((small * 255).astype(np.uint8), "L").resize((w, h), Image.BICUBIC)
    return np.asarray(im, dtype=np.float32) / 255.0


def fbm(h, w, seed, cells=(4, 8, 16, 32), weights=None):
    if weights is None:
        weights = [1.0 / len(cells)] * len(cells)
    out = np.zeros((h, w), dtype=np.float32)
    for i, (c, wt) in enumerate(zip(cells, weights)):
        out += wt * smooth_noise(h, w, c, seed + i * 131)
    return out


def blur_arr(arr, radius):
    if radius <= 0:
        return arr
    im = Image.fromarray(np.clip(arr * 255.0, 0, 255).astype(np.uint8), "L")
    im = im.filter(ImageFilter.GaussianBlur(radius))
    return np.asarray(im, dtype=np.float32) / 255.0


def lerp_color(a, b, t):
    return tuple(float(a[i]) * (1.0 - t) + float(b[i]) * t for i in range(3))


def jitter_color(col, rng, amt):
    return tuple(max(0, min(255, int(c + rng.uniform(-amt, amt)))) for c in col)


# ============================================================================
#  Paletes i estils
# ============================================================================

STYLES = {
    "hospital": dict(
        bg=(206, 204, 188), bg2=(176, 177, 166), fg=(28, 42, 50), accent=(150, 34, 30),
        border=(30, 44, 54), border2=(150, 34, 30), metal=(166, 168, 164), rust=(112, 62, 32),
        frame="enamel", wear=0.50, font="bahnschrift.ttf", dark_plate=(40, 50, 56),
    ),
    "hospital_ext": dict(
        bg=(198, 194, 176), bg2=(162, 161, 149), fg=(26, 38, 46), accent=(148, 32, 28),
        border=(30, 44, 54), border2=(148, 32, 28), metal=(158, 160, 156), rust=(112, 64, 34),
        frame="enamel", wear=0.68, font="bahnschrift.ttf", dark_plate=(42, 50, 54),
    ),
    "hospital_red": dict(
        bg=(186, 52, 42), bg2=(146, 40, 34), fg=(236, 228, 206), accent=(236, 228, 206),
        border=(238, 230, 208), border2=(238, 230, 208), metal=(168, 166, 160), rust=(108, 58, 30),
        frame="enamel", wear=0.58, font="arialbd.ttf", dark_plate=(70, 26, 24),
    ),
    "hospital_way": dict(
        bg=(30, 58, 54), bg2=(20, 44, 42), fg=(232, 226, 204), accent=(224, 178, 52),
        border=(224, 178, 52), border2=(224, 178, 52), metal=(156, 160, 158), rust=(110, 62, 32),
        frame="plain", wear=0.55, font="bahnschrift.ttf", dark_plate=(20, 40, 38),
    ),
    "hospital_ceiling": dict(
        bg=(30, 58, 54), bg2=(20, 44, 42), fg=(232, 226, 204), accent=(224, 178, 52),
        border=(224, 178, 52), border2=(224, 178, 52), metal=(156, 160, 158), rust=(110, 62, 32),
        frame="plain", wear=0.55, font="bahnschrift.ttf", dark_plate=(20, 40, 38),
    ),
    "civic_way": dict(
        bg=(48, 44, 36), bg2=(34, 32, 28), fg=(230, 204, 140), accent=(208, 166, 76),
        border=(208, 166, 76), border2=(208, 166, 76), metal=(150, 146, 138), rust=(104, 62, 34),
        frame="plain", wear=0.62, font="georgiab.ttf", dark_plate=(28, 26, 22),
    ),
    "hospital_dir": dict(
        bg=(38, 46, 52), bg2=(26, 32, 38), fg=(228, 224, 208), accent=(188, 52, 44),
        border=(146, 150, 152), border2=(188, 52, 44), metal=(170, 172, 172), rust=(106, 60, 34),
        frame="service", wear=0.52, font="arialbd.ttf", dark_plate=(24, 30, 34),
    ),
    "civic": dict(
        bg=(74, 66, 50), bg2=(52, 48, 38), fg=(214, 176, 98), accent=(188, 146, 72),
        border=(196, 158, 84), border2=(120, 96, 52), metal=(150, 138, 108), rust=(78, 64, 42),
        frame="deco", wear=0.58, font="georgiab.ttf", dark_plate=(44, 40, 32),
    ),
    "plaza": dict(
        bg=(112, 106, 94), bg2=(84, 82, 74), fg=(196, 164, 96), accent=(188, 150, 78),
        border=(180, 144, 78), border2=(60, 92, 62), metal=(150, 146, 136), rust=(96, 78, 48),
        frame="deco", wear=0.72, font="georgiab.ttf", dark_plate=(70, 68, 62),
    ),
    "church": dict(
        bg=(58, 40, 28), bg2=(40, 28, 20), fg=(214, 172, 86), accent=(186, 140, 62),
        border=(198, 156, 76), border2=(116, 84, 40), metal=(146, 128, 96), rust=(70, 46, 28),
        frame="gothic", wear=0.68, font="ANTQUAB.TTF", dark_plate=(34, 24, 18),
    ),
    "factory": dict(
        bg=(64, 68, 66), bg2=(44, 48, 47), fg=(222, 210, 176), accent=(190, 148, 62),
        border=(190, 148, 62), border2=(190, 148, 62), metal=(156, 158, 156), rust=(116, 64, 34),
        frame="service", wear=0.78, font="impact.ttf", dark_plate=(38, 42, 42),
    ),
    "conserves": dict(
        bg=(56, 104, 98), bg2=(38, 78, 76), fg=(226, 216, 184), accent=(176, 146, 84),
        border=(224, 212, 178), border2=(196, 152, 82), metal=(162, 164, 160), rust=(116, 66, 34),
        frame="enamel", wear=0.66, font="BOOKOSB.TTF", dark_plate=(32, 58, 56),
    ),
    "hierros": dict(
        bg=(46, 44, 42), bg2=(30, 30, 30), fg=(224, 178, 72), accent=(176, 58, 40),
        border=(214, 170, 70), border2=(176, 58, 40), metal=(150, 148, 144), rust=(122, 64, 32),
        frame="hazard", wear=0.82, font="impact.ttf", dark_plate=(28, 28, 28),
    ),
    "textiles": dict(
        bg=(98, 46, 52), bg2=(72, 34, 40), fg=(226, 212, 186), accent=(196, 156, 96),
        border=(222, 208, 182), border2=(196, 156, 96), metal=(162, 156, 148), rust=(104, 62, 38),
        frame="enamel", wear=0.64, font="georgiab.ttf", dark_plate=(54, 28, 32),
    ),
    "bunker": dict(
        bg=(76, 82, 62), bg2=(54, 60, 46), fg=(216, 202, 136), accent=(188, 152, 54),
        border=(196, 178, 108), border2=(72, 78, 56), metal=(128, 130, 120), rust=(104, 64, 36),
        frame="hazard", wear=0.86, font="bahnschrift.ttf", dark_plate=(42, 46, 36),
    ),
    "sewer": dict(
        bg=(124, 128, 118), bg2=(94, 100, 92), fg=(34, 34, 30), accent=(202, 156, 42),
        border=(36, 36, 32), border2=(202, 156, 42), metal=(158, 160, 154), rust=(112, 68, 38),
        frame="hazard", wear=0.90, font="impact.ttf", dark_plate=(58, 62, 56),
    ),
    "motel": dict(
        bg=(222, 206, 168), bg2=(196, 178, 138), fg=(96, 32, 32), accent=(40, 104, 106),
        border=(104, 36, 36), border2=(40, 104, 106), metal=(170, 162, 146), rust=(112, 64, 34),
        frame="retro", wear=0.60, font="GOTHICB.TTF", dark_plate=(84, 34, 34),
    ),
    "motel_ext": dict(
        bg=(212, 192, 150), bg2=(176, 158, 120), fg=(94, 32, 32), accent=(38, 100, 102),
        border=(100, 34, 34), border2=(196, 150, 52), metal=(164, 156, 138), rust=(116, 66, 34),
        frame="retro", wear=0.78, font="GOTHICB.TTF", dark_plate=(78, 32, 32),
    ),
    "motel_room": dict(
        bg=(214, 198, 160), bg2=(180, 164, 126), fg=(92, 32, 32), accent=(38, 100, 102),
        border=(102, 36, 36), border2=(192, 148, 52), metal=(166, 158, 140), rust=(112, 64, 34),
        frame="retro", wear=0.62, font="impact.ttf", dark_plate=(80, 34, 34),
    ),
    "market": dict(
        bg=(170, 160, 132), bg2=(128, 122, 102), fg=(48, 66, 60), accent=(158, 48, 38),
        border=(152, 48, 38), border2=(42, 82, 78), metal=(150, 146, 136), rust=(124, 72, 36),
        frame="rustic", wear=0.84, font="Inkfree.ttf", dark_plate=(74, 66, 54),
    ),
    "gas": dict(
        bg=(196, 176, 136), bg2=(156, 138, 104), fg=(150, 42, 32), accent=(36, 86, 86),
        border=(142, 40, 32), border2=(34, 82, 82), metal=(158, 150, 132), rust=(122, 70, 36),
        frame="retro", wear=0.82, font="segoescb.ttf", dark_plate=(84, 58, 42),
    ),
    "welcome": dict(
        bg=(182, 170, 138), bg2=(140, 132, 108), fg=(52, 62, 44), accent=(142, 58, 36),
        border=(52, 62, 44), border2=(142, 58, 36), metal=(150, 144, 126), rust=(110, 66, 36),
        frame="rustic", wear=0.80, font="georgiab.ttf", dark_plate=(84, 78, 64),
    ),
    "workshop": dict(
        bg=(52, 52, 50), bg2=(34, 34, 34), fg=(224, 194, 112), accent=(190, 70, 44),
        border=(214, 176, 86), border2=(190, 70, 44), metal=(152, 150, 144), rust=(116, 64, 34),
        frame="service", wear=0.72, font="bahnschrift.ttf", dark_plate=(30, 30, 30),
    ),
    "ranch": dict(
        bg=(150, 112, 72), bg2=(114, 82, 50), fg=(232, 220, 190), accent=(164, 54, 42),
        border=(44, 94, 84), border2=(164, 54, 42), metal=(146, 128, 104), rust=(112, 70, 40),
        frame="wood", wear=0.74, font="Inkfree.ttf", dark_plate=(84, 60, 38),
    ),
    "painted": dict(
        bg=(222, 212, 186), bg2=(222, 212, 186), fg=(224, 214, 190), accent=(188, 66, 48),
        border=(220, 210, 186), border2=(188, 66, 48), metal=(150, 150, 146), rust=(132, 74, 38),
        frame="none", wear=0.68, font="impact.ttf", dark_plate=None, overlay=True,
    ),
    "painted_dark": dict(
        bg=(36, 44, 40), bg2=(36, 44, 40), fg=(34, 42, 38), accent=(104, 44, 34),
        border=(34, 42, 38), border2=(104, 44, 34), metal=(150, 150, 146), rust=(132, 74, 38),
        frame="none", wear=0.58, font="impact.ttf", dark_plate=None, overlay=True,
    ),
    "wood_overlay": dict(
        bg=(218, 202, 164), bg2=(218, 202, 164), fg=(224, 212, 180), accent=(52, 108, 104),
        border=(220, 208, 178), border2=(52, 108, 104), metal=(150, 150, 146), rust=(120, 92, 60),
        frame="rustic", wear=0.78, font="BOOKOSB.TTF", dark_plate=None, overlay=True,
    ),
}


# ============================================================================
#  Dibuixos i emblemes
# ============================================================================

def _setup(box):
    x0, y0, x1, y1 = box
    return x0, y0, x1 - x0, y1 - y0


def _lw(box, f=0.055):
    x0, y0, x1, y1 = box
    return max(2, int(round(min(x1 - x0, y1 - y0) * f)))


def icon_cross_badge(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.45
    lw = max(2, int(r * 0.13))
    d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=c1, width=lw)
    arm, th = r * 0.62, r * 0.25
    d.rectangle([cx - th, cy - arm, cx + th, cy + arm], fill=c2)
    d.rectangle([cx - arm, cy - th, cx + arm, cy + th], fill=c2)


def icon_cross_plain(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.44
    arm, th = r, r * 0.34
    d.rectangle([cx - th, cy - arm, cx + th, cy + arm], fill=c2)
    d.rectangle([cx - arm, cy - th, cx + arm, cy + th], fill=c2)


def icon_warning(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.52
    r = min(s, h) * 0.44
    lw = max(2, int(r * 0.12))
    tri = [(cx, cy - r), (cx - r * 0.95, cy + r * 0.78), (cx + r * 0.95, cy + r * 0.78)]
    d.line(tri + [tri[0]], fill=c1, width=lw, joint="curve")
    d.rectangle([cx - lw * 0.55, cy - r * 0.35, cx + lw * 0.55, cy + r * 0.25], fill=c1)
    d.ellipse([cx - lw * 0.7, cy + r * 0.38, cx + lw * 0.7, cy + r * 0.38 + lw * 1.4], fill=c1)


def icon_nosmoking(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.44
    lw = max(2, int(r * 0.13))
    d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=c2, width=lw)
    bw, bh = r * 0.95, r * 0.20
    d.rectangle([cx - bw, cy - bh * 0.4, cx + bw * 0.45, cy + bh * 0.6], fill=c1)
    d.rectangle([cx + bw * 0.50, cy - bh * 0.4, cx + bw * 0.72, cy + bh * 0.6], fill=c2)
    for i, ox in enumerate((-0.5, -0.15, 0.2)):
        px = cx + ox * bw
        d.arc([px - bh, cy - r * 0.62, px + bh * 1.3, cy - bh * 0.5], 180, 360, fill=c1, width=max(2, lw // 2))
    d.line([cx - r * 0.72, cy + r * 0.72, cx + r * 0.72, cy - r * 0.72], fill=c2, width=lw)


def icon_handwash(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.44
    lw = max(2, int(r * 0.12))
    # aixeta
    d.rectangle([cx - r * 0.85, cy - r * 0.62, cx - r * 0.12, cy - r * 0.46], fill=c1)
    d.rectangle([cx - r * 0.26, cy - r * 0.62, cx - r * 0.10, cy - r * 0.18], fill=c1)
    d.rectangle([cx - r * 0.82, cy - r * 0.78, cx - r * 0.66, cy - r * 0.46], fill=c1)
    # gotes
    for i, (ox, oy) in enumerate(((0.05, -0.05), (0.25, 0.12), (-0.02, 0.24))):
        px, py = cx + ox * r, cy + oy * r
        rr = r * 0.08
        d.polygon([(px, py - rr * 2.0), (px - rr, py + rr * 0.3), (px + rr, py + rr * 0.3)], fill=c2)
        d.ellipse([px - rr, py - rr * 0.4, px + rr, py + rr * 1.6], fill=c2)
    # dues mans estilitzades
    for sx in (-1, 1):
        bx = cx + sx * r * 0.42
        d.rounded_rectangle([bx - r * 0.20, cy + r * 0.22, bx + r * 0.20, cy + r * 0.74],
                            radius=r * 0.16, outline=c1, width=lw)
        for k in range(3):
            fx = bx - r * 0.14 + k * r * 0.14
            d.line([fx, cy + r * 0.22, fx, cy + r * 0.04], fill=c1, width=lw)


def icon_parking(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.44
    lw = max(2, int(r * 0.12))
    d.rounded_rectangle([cx - r, cy - r, cx + r, cy + r], radius=r * 0.22, outline=c1, width=lw)
    f = font("arialbd.ttf", int(r * 1.35))
    bb = d.textbbox((0, 0), "P", font=f)
    d.text((cx - (bb[2] - bb[0]) / 2 - bb[0], cy - (bb[3] - bb[1]) / 2 - bb[1]), "P", font=f, fill=c2)


def icon_car(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.58
    w = min(s, h * 1.5) * 0.82
    lw = max(2, int(w * 0.055))
    # carrosseria
    d.rounded_rectangle([cx - w * 0.5, cy - w * 0.05, cx + w * 0.5, cy + w * 0.20], radius=w * 0.08, fill=c1)
    d.polygon([(cx - w * 0.30, cy - w * 0.05), (cx - w * 0.18, cy - w * 0.24),
               (cx + w * 0.16, cy - w * 0.24), (cx + w * 0.30, cy - w * 0.05)], fill=c1)
    d.polygon([(cx - w * 0.19, cy - w * 0.08), (cx - w * 0.13, cy - w * 0.20),
               (cx + w * 0.01, cy - w * 0.20), (cx + w * 0.01, cy - w * 0.08)], fill=c2)
    d.polygon([(cx + w * 0.06, cy - w * 0.08), (cx + w * 0.06, cy - w * 0.20),
               (cx + w * 0.14, cy - w * 0.20), (cx + w * 0.23, cy - w * 0.08)], fill=c2)
    for wx in (-w * 0.28, w * 0.28):
        d.ellipse([cx + wx - w * 0.105, cy + w * 0.06, cx + wx + w * 0.105, cy + w * 0.27], fill=c1)
        d.ellipse([cx + wx - w * 0.05, cy + w * 0.115, cx + wx + w * 0.05, cy + w * 0.215], fill=c2)


def icon_basket(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.56
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.11))
    # fruita
    for ox, oy, col in ((-0.36, -0.35, c2), (0.02, -0.46, c1), (0.38, -0.33, c2)):
        rr = r * 0.23
        d.ellipse([cx + ox * r - rr, cy + oy * r - rr, cx + ox * r + rr, cy + oy * r + rr], fill=col)
        d.line([cx + ox * r, cy + oy * r - rr, cx + ox * r + rr * 0.4, cy + oy * r - rr * 1.5], fill=c1, width=max(2, lw // 2))
    # cistella
    top = cy - r * 0.10
    bot = cy + r * 0.72
    d.polygon([(cx - r * 0.78, top), (cx + r * 0.78, top), (cx + r * 0.58, bot), (cx - r * 0.58, bot)],
              outline=c1, width=lw)
    d.line([cx - r * 0.78, top, cx + r * 0.78, top], fill=c1, width=lw * 1.6)
    for k in range(1, 4):
        yy = top + (bot - top) * k / 4.0
        hw = r * (0.78 - 0.20 * k / 4.0)
        d.line([cx - hw, yy, cx + hw, yy], fill=c1, width=max(2, lw // 2))
    for k in range(-2, 3):
        d.line([cx + k * r * 0.24, top + lw * 0.4, cx + k * r * 0.18, bot - lw * 0.4], fill=c1, width=max(2, lw // 2))
    # nansa
    d.arc([cx - r * 0.45, top - r * 0.75, cx + r * 0.45, top + r * 0.30], 180, 360, fill=c1, width=lw)


def icon_fuel_pump(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.52
    r = min(s, h) * 0.44
    lw = max(2, int(r * 0.12))
    # cos del sortidor retro
    d.rounded_rectangle([cx - r * 0.52, cy - r * 0.85, cx + r * 0.22, cy + r * 0.82],
                        radius=r * 0.16, outline=c1, width=lw)
    d.rectangle([cx - r * 0.32, cy - r * 0.52, cx + r * 0.02, cy - r * 0.18], outline=c2, width=lw)
    d.ellipse([cx - r * 0.32, cy - r * 0.05, cx - r * 0.12, cy + r * 0.15], fill=c2)
    d.ellipse([cx - r * 0.02, cy - r * 0.05, cx + r * 0.18, cy + r * 0.15], fill=c2)
    d.rectangle([cx - r * 0.66, cy + r * 0.82, cx + r * 0.36, cy + r * 0.98], fill=c1)
    # mànega
    d.arc([cx + r * 0.12, cy - r * 0.38, cx + r * 0.86, cy + r * 0.34], 270, 90, fill=c1, width=lw)
    d.line([cx + r * 0.50, cy - r * 0.38, cx + r * 0.78, cy - r * 0.38], fill=c1, width=lw)
    d.line([cx + r * 0.88, cy - r * 0.66, cx + r * 0.88, cy + r * 0.20], fill=c2, width=lw)
    # gota
    px, py = cx + r * 0.88, cy + r * 0.50
    d.polygon([(px, py - r * 0.26), (px - r * 0.15, py + r * 0.04), (px + r * 0.15, py + r * 0.04)], fill=c2)
    d.ellipse([px - r * 0.15, py - r * 0.06, px + r * 0.15, py + r * 0.24], fill=c2)


def icon_fish(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.11))
    d.ellipse([cx - r * 0.85, cy - r * 0.42, cx + r * 0.45, cy + r * 0.42], outline=c1, width=lw)
    d.polygon([(cx + r * 0.38, cy), (cx + r * 0.95, cy - r * 0.48), (cx + r * 0.72, cy),
               (cx + r * 0.95, cy + r * 0.48)], outline=c1, width=lw)
    d.ellipse([cx - r * 0.56, cy - r * 0.13, cx - r * 0.42, cy + r * 0.01], fill=c2)
    d.arc([cx - r * 0.20, cy - r * 0.48, cx + r * 0.30, cy + r * 0.48], 270, 90, fill=c2, width=lw // 2)
    for k in range(3):
        d.arc([cx + r * (0.15 + k * 0.12), cy - r * 0.08, cx + r * (0.30 + k * 0.12), cy + r * 0.08],
              180, 360, fill=c1, width=max(2, lw // 2))


def icon_can(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.11))
    d.rounded_rectangle([cx - r * 0.50, cy - r * 0.72, cx + r * 0.50, cy + r * 0.72],
                        radius=r * 0.12, outline=c1, width=lw)
    for yy in (cy - r * 0.48, cy + r * 0.48):
        d.line([cx - r * 0.48, yy, cx + r * 0.48, yy], fill=c1, width=max(2, lw // 2))
    d.ellipse([cx - r * 0.30, cy - r * 0.24, cx + r * 0.30, cy + r * 0.24], outline=c2, width=lw)
    d.ellipse([cx - r * 0.14, cy - r * 0.10, cx + r * 0.10, cy + r * 0.08], fill=c2)


def icon_gear(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.12))
    teeth = 9
    pts = []
    for i in range(teeth * 4):
        ang = i * 2 * math.pi / (teeth * 4)
        rr = r * (1.0 if (i % 4) in (1, 2) else 0.76)
        pts.append((cx + math.cos(ang) * rr, cy + math.sin(ang) * rr))
    d.polygon(pts, fill=c1)
    d.ellipse([cx - r * 0.36, cy - r * 0.36, cx + r * 0.36, cy + r * 0.36], fill=c2)
    d.ellipse([cx - r * 0.20, cy - r * 0.20, cx + r * 0.20, cy + r * 0.20], fill=c1)


def icon_anvil(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    # enclusa: tauler, banya, coll i base
    d.polygon([(cx - r * 0.92, cy - r * 0.48), (cx + r * 0.44, cy - r * 0.48),
               (cx + r * 0.96, cy - r * 0.34), (cx + r * 0.44, cy - r * 0.12),
               (cx - r * 0.92, cy - r * 0.12)], fill=c1)
    d.polygon([(cx - r * 0.34, cy - r * 0.12), (cx + r * 0.26, cy - r * 0.12),
               (cx + r * 0.18, cy + r * 0.28), (cx - r * 0.24, cy + r * 0.28)], fill=c1)
    d.polygon([(cx - r * 0.70, cy + r * 0.28), (cx + r * 0.62, cy + r * 0.28),
               (cx + r * 0.86, cy + r * 0.74), (cx - r * 0.86, cy + r * 0.74)], fill=c1)
    d.line([cx - r * 0.78, cy - r * 0.38, cx + r * 0.36, cy - r * 0.38], fill=c2, width=max(2, int(r * 0.10)))
    # espurna
    d.polygon([(cx + r * 0.56, cy - r * 0.88), (cx + r * 0.74, cy - r * 0.52),
               (cx + r * 0.44, cy - r * 0.48), (cx + r * 0.40, cy - r * 0.70)], fill=c2)


def icon_spool(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.11))
    d.rectangle([cx - r * 0.55, cy - r * 0.62, cx + r * 0.55, cy + r * 0.62], outline=c1, width=lw)
    for yy in (cy - r * 0.62, cy + r * 0.62):
        d.rounded_rectangle([cx - r * 0.72, yy - r * 0.16, cx + r * 0.72, yy + r * 0.16],
                            radius=r * 0.08, fill=c1)
    for k in range(-3, 4):
        d.line([cx - r * 0.50, cy + k * r * 0.16, cx + r * 0.50, cy + k * r * 0.16 + r * 0.07],
               fill=c2, width=max(2, lw // 2))
    # fil i agulla
    d.arc([cx + r * 0.30, cy - r * 0.36, cx + r * 1.25, cy + r * 0.34], 270, 120, fill=c1, width=lw // 2)
    d.line([cx + r * 0.96, cy + r * 0.10, cx + r * 1.26, cy + r * 0.58], fill=c1, width=lw)


def icon_bell_key(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.11))
    # campana de recepció
    d.pieslice([cx - r * 0.72, cy - r * 0.30, cx + r * 0.28, cy + r * 0.62], 180, 360, fill=c1)
    d.rectangle([cx - r * 0.80, cy + r * 0.10, cx + r * 0.36, cy + r * 0.26], fill=c1)
    d.rectangle([cx - r * 0.42, cy - r * 0.66, cx - r * 0.02, cy - r * 0.50], fill=c1)
    d.ellipse([cx - r * 0.30, cy - r * 0.82, cx - r * 0.14, cy - r * 0.66], fill=c2)
    # clau
    d.ellipse([cx + r * 0.28, cy + r * 0.22, cx + r * 0.68, cy + r * 0.62], outline=c2, width=lw)
    d.line([cx + r * 0.58, cy + r * 0.56, cx + r * 0.98, cy + r * 0.94], fill=c2, width=lw)
    d.line([cx + r * 0.80, cy + r * 0.78, cx + r * 0.92, cy + r * 0.66], fill=c2, width=lw)
    d.line([cx + r * 0.72, cy + r * 0.70, cx + r * 0.84, cy + r * 0.58], fill=c2, width=lw)


def icon_bed(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.56
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.11))
    d.line([cx - r * 0.95, cy - r * 0.55, cx - r * 0.95, cy + r * 0.42], fill=c1, width=lw * 1.3)
    d.rounded_rectangle([cx - r * 0.92, cy - r * 0.12, cx + r * 0.98, cy + r * 0.34],
                        radius=r * 0.14, outline=c1, width=lw)
    d.rounded_rectangle([cx - r * 0.78, cy - r * 0.42, cx - r * 0.22, cy - r * 0.08],
                        radius=r * 0.12, fill=c2)
    d.line([cx + r * 0.10, cy - r * 0.02, cx + r * 0.92, cy - r * 0.02], fill=c1, width=max(2, lw // 2))
    d.line([cx + r * 0.92, cy + r * 0.34, cx + r * 0.92, cy + r * 0.55], fill=c1, width=lw * 1.3)


def icon_arrow_right(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.44
    d.polygon([(cx - r * 0.95, cy - r * 0.28), (cx + r * 0.10, cy - r * 0.28),
               (cx + r * 0.10, cy - r * 0.70), (cx + r * 0.98, cy), (cx + r * 0.10, cy + r * 0.70),
               (cx + r * 0.10, cy + r * 0.28), (cx - r * 0.95, cy + r * 0.28)], fill=c1)


def icon_arrows_double(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    for off in (-0.45, 0.45):
        ox = cx + off * r
        d.polygon([(ox - r * 0.38, cy - r * 0.70), (ox + r * 0.50, cy), (ox - r * 0.38, cy + r * 0.70),
                   (ox - r * 0.38, cy + r * 0.32), (ox - r * 0.02, cy), (ox - r * 0.38, cy - r * 0.32)], fill=c1)


def icon_stairs(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.11))
    pts = [(cx - r * 0.85, cy + r * 0.75), (cx - r * 0.85, cy + r * 0.30),
           (cx - r * 0.35, cy + r * 0.30), (cx - r * 0.35, cy - r * 0.15),
           (cx + r * 0.15, cy - r * 0.15), (cx + r * 0.15, cy - r * 0.60),
           (cx + r * 0.85, cy - r * 0.60), (cx + r * 0.85, cy + r * 0.75)]
    d.line(pts, fill=c1, width=lw, joint="curve")
    d.line([cx + r * 0.42, cy - r * 0.88, cx + r * 0.90, cy - r * 0.88], fill=c2, width=lw)
    d.polygon([(cx + r * 0.90, cy - r * 1.05), (cx + r * 0.90, cy - r * 0.70), (cx + r * 1.12, cy - r * 0.88)], fill=c2)


def icon_elevator(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.11))
    d.rectangle([cx - r * 0.78, cy - r * 0.88, cx + r * 0.78, cy + r * 0.88], outline=c1, width=lw)
    d.line([cx, cy - r * 0.88, cx, cy + r * 0.88], fill=c1, width=max(2, lw // 2))
    for sx in (-1, 1):
        ax = cx + sx * r * 0.39
        d.line([ax, cy - r * 0.42, ax, cy + r * 0.42], fill=c2, width=lw)
        d.polygon([(ax, cy - r * 0.62), (ax - r * 0.20, cy - r * 0.30), (ax + r * 0.20, cy - r * 0.30)], fill=c2)
        d.polygon([(ax, cy + r * 0.62), (ax - r * 0.20, cy + r * 0.30), (ax + r * 0.20, cy + r * 0.30)], fill=c2)


def icon_tools(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(3, int(r * 0.15))
    # martell creuat
    d.line([cx - r * 0.75, cy + r * 0.75, cx + r * 0.45, cy - r * 0.45], fill=c1, width=lw)
    d.polygon([(cx + r * 0.20, cy - r * 0.72), (cx + r * 0.80, cy - r * 0.12),
               (cx + r * 0.58, cy + r * 0.10), (cx - r * 0.02, cy - r * 0.50)], fill=c1)
    # clau anglesa
    d.line([cx + r * 0.75, cy + r * 0.75, cx - r * 0.10, cy - r * 0.10], fill=c2, width=lw)
    d.arc([cx - r * 0.78, cy - r * 0.82, cx - r * 0.16, cy - r * 0.20], 30, 300, fill=c2, width=lw)


def icon_radiation(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.52
    r = min(s, h) * 0.42
    d.ellipse([cx - r * 0.16, cy - r * 0.16, cx + r * 0.16, cy + r * 0.16], fill=c1)
    for k in range(3):
        a0 = -90 + k * 120 + 30
        d.pieslice([cx - r, cy - r, cx + r, cy + r], a0, a0 + 60, fill=c1)
    d.ellipse([cx - r * 0.48, cy - r * 0.48, cx + r * 0.48, cy + r * 0.48], fill=c2)


def icon_drone_no(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.12))
    # cos i braços del dron
    d.rounded_rectangle([cx - r * 0.26, cy - r * 0.16, cx + r * 0.26, cy + r * 0.20],
                        radius=r * 0.10, fill=c1)
    for sx, sy in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        px, py = cx + sx * r * 0.62, cy + sy * r * 0.46
        d.line([cx + sx * r * 0.18, cy + sy * r * 0.12, px, py], fill=c1, width=lw // 2 + 1)
        d.ellipse([px - r * 0.26, py - r * 0.14, px + r * 0.26, py + r * 0.14], outline=c1, width=max(2, lw // 2))
    d.ellipse([cx - r * 0.12, cy + r * 0.20, cx + r * 0.12, cy + r * 0.36], outline=c1, width=lw // 2)
    # cercle vermell de prohibit
    d.ellipse([cx - r * 1.0, cy - r * 1.0, cx + r * 1.0, cy + r * 1.0], outline=c2, width=lw)
    d.line([cx - r * 0.72, cy + r * 0.72, cx + r * 0.72, cy - r * 0.72], fill=c2, width=lw)


def icon_drop_waves(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.46
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.12))
    # gota gran
    d.polygon([(cx, cy - r * 0.86), (cx - r * 0.46, cy + r * 0.10), (cx + r * 0.46, cy + r * 0.10)], fill=c2)
    d.ellipse([cx - r * 0.46, cy - r * 0.24, cx + r * 0.46, cy + r * 0.58], fill=c2)
    d.arc([cx - r * 0.26, cy + r * 0.04, cx + r * 0.06, cy + r * 0.38], 90, 200, fill=c1, width=max(2, lw // 2))
    # onades
    for k, yy in enumerate((cy + r * 0.78, cy + r * 1.02)):
        pts = []
        for i in range(17):
            xx = cx - r * 0.95 + i * r * 1.9 / 16.0
            pts.append((xx, yy + math.sin(i * 0.9 + k) * r * 0.09))
        d.line(pts, fill=c1, width=lw)


def icon_broken_gear(d, box, c1, c2, rng):
    icon_gear(d, box, c1, c2, rng)
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(3, int(r * 0.14))
    d.line([cx + r * 0.10, cy - r * 0.92, cx - r * 0.14, cy - r * 0.20, cx + r * 0.12, cy + r * 0.18,
            cx - r * 0.08, cy + r * 0.92], fill=c2, width=lw)


def icon_crest(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.11))
    # escut
    shield = [(cx, cy - r * 0.95), (cx + r * 0.78, cy - r * 0.62), (cx + r * 0.70, cy + r * 0.28),
              (cx, cy + r * 0.98), (cx - r * 0.70, cy + r * 0.28), (cx - r * 0.78, cy - r * 0.62)]
    d.polygon(shield, outline=c1, width=lw)
    # sol ixent / fonts
    d.pieslice([cx - r * 0.45, cy - r * 0.46, cx + r * 0.45, cy + r * 0.44], 180, 360, fill=c2)
    for k in range(-2, 3):
        a = -math.pi * 0.5 + k * 0.42
        d.line([cx + math.cos(a) * r * 0.52, cy - r * 0.08 + math.sin(a) * r * 0.52,
                cx + math.cos(a) * r * 0.78, cy - r * 0.08 + math.sin(a) * r * 0.78], fill=c2, width=max(2, lw // 2))
    for k, yy in enumerate((cy + r * 0.30, cy + r * 0.50)):
        pts = []
        for i in range(9):
            xx = cx - r * 0.50 + i * r / 8.0
            pts.append((xx, yy + math.sin(i * 1.2) * r * 0.06))
        d.line(pts, fill=c1, width=max(2, lw // 2))


def icon_village(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.58
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.11))
    # sol
    d.ellipse([cx - r * 0.18, cy - r * 0.98, cx + r * 0.18, cy - r * 0.62], fill=c2)
    for k in range(7):
        a = -math.pi + k * math.pi / 6.0
        d.line([cx + math.cos(a) * r * 0.30, cy - r * 0.80 + math.sin(a) * r * 0.30,
                cx + math.cos(a) * r * 0.52, cy - r * 0.80 + math.sin(a) * r * 0.52], fill=c2, width=max(2, lw // 2))
    # turó
    d.line([(cx - r * 1.0, cy + r * 0.55), (cx - r * 0.55, cy + r * 0.05), (cx - r * 0.18, cy + r * 0.38),
            (cx + r * 0.15, cy + r * 0.12), (cx + r * 0.95, cy + r * 0.55)], fill=c2, width=lw // 2 + 1, joint="curve")
    # cases i torre
    d.rectangle([cx - r * 0.14, cy - r * 0.10, cx + r * 0.14, cy + r * 0.40], outline=c1, width=lw)
    d.polygon([(cx - r * 0.20, cy - r * 0.10), (cx, cy - r * 0.36), (cx + r * 0.20, cy - r * 0.10)], fill=c2)
    d.rectangle([cx - r * 0.58, cy + r * 0.12, cx - r * 0.28, cy + r * 0.40], fill=c1)
    d.polygon([(cx - r * 0.64, cy + r * 0.12), (cx - r * 0.43, cy - r * 0.06), (cx - r * 0.22, cy + r * 0.12)], fill=c2)
    d.rectangle([cx + r * 0.30, cy + r * 0.16, cx + r * 0.58, cy + r * 0.40], fill=c1)
    d.polygon([(cx + r * 0.24, cy + r * 0.16), (cx + r * 0.44, cy), (cx + r * 0.64, cy + r * 0.16)], fill=c2)
    d.rectangle([cx - r * 0.055, cy + r * 0.18, cx + r * 0.055, cy + r * 0.40], fill=c2)


def icon_anchor(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(3, int(r * 0.15))
    d.ellipse([cx - r * 0.17, cy - r * 0.92, cx + r * 0.17, cy - r * 0.58], outline=c1, width=lw)
    d.line([cx, cy - r * 0.58, cx, cy + r * 0.78], fill=c1, width=lw)
    d.line([cx - r * 0.40, cy - r * 0.34, cx + r * 0.40, cy - r * 0.34], fill=c1, width=lw)
    d.arc([cx - r * 0.76, cy - r * 0.12, cx + r * 0.76, cy + r * 1.34], 0, 180, fill=c1, width=lw)
    for sx in (-1, 1):
        d.polygon([(cx + sx * r * 0.78, cy + r * 0.34), (cx + sx * r * 0.98, cy + r * 0.56),
                   (cx + sx * r * 0.64, cy + r * 0.58)], fill=c2)


def icon_columns(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.11))
    d.polygon([(cx - r * 0.92, cy - r * 0.58), (cx, cy - r * 0.98), (cx + r * 0.92, cy - r * 0.58)], fill=c2)
    d.rectangle([cx - r * 0.86, cy - r * 0.56, cx + r * 0.86, cy - r * 0.40], fill=c1)
    for k in (-0.58, -0.20, 0.18, 0.56):
        d.rectangle([cx + k * r - r * 0.07, cy - r * 0.40, cx + k * r + r * 0.07, cy + r * 0.58], fill=c1)
    d.rectangle([cx - r * 0.86, cy + r * 0.58, cx + r * 0.86, cy + r * 0.78], fill=c1)
    d.line([cx - r * 0.98, cy + r * 0.82, cx + r * 0.98, cy + r * 0.82], fill=c2, width=lw)


def icon_gavel(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(3, int(r * 0.15))
    d.line([cx - r * 0.45, cy + r * 0.75, cx + r * 0.18, cy - r * 0.12], fill=c1, width=lw)
    # cap del mall esglaonat
    head = [(-0.78, -0.50), (0.30, -0.98), (0.64, -0.36), (-0.44, 0.12)]
    d.polygon([(cx + r * px, cy + r * py) for px, py in head], fill=c1)
    d.line([cx - r * 0.70, cy - r * 0.16, cx + r * 0.38, cy - r * 0.64], fill=c2, width=max(2, lw // 2))
    d.rounded_rectangle([cx - r * 0.85, cy + r * 0.62, cx + r * 0.55, cy + r * 0.82], radius=r * 0.08, fill=c2)
    d.rectangle([cx - r * 0.52, cy + r * 0.46, cx + r * 0.36, cy + r * 0.62], fill=c1)


def icon_clipboard(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.11))
    d.rounded_rectangle([cx - r * 0.64, cy - r * 0.80, cx + r * 0.64, cy + r * 0.88],
                        radius=r * 0.10, outline=c1, width=lw)
    d.rounded_rectangle([cx - r * 0.30, cy - r * 1.00, cx + r * 0.30, cy - r * 0.72],
                        radius=r * 0.08, fill=c2)
    for k in range(4):
        yy = cy - r * 0.34 + k * r * 0.27
        d.line([cx - r * 0.38, yy, cx + r * 0.38, yy], fill=c1, width=max(2, lw // 2))
    d.line([cx - r * 0.38, cy + r * 0.58, cx - r * 0.05, cy + r * 0.78, cx + r * 0.38, cy + r * 0.34],
           fill=c2, width=lw)


def icon_hanger(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.12))
    d.arc([cx - r * 0.22, cy - r * 0.96, cx + r * 0.22, cy - r * 0.52], 160, 20, fill=c1, width=lw)
    d.line([cx + r * 0.20, cy - r * 0.72, cx, cy - r * 0.46], fill=c1, width=lw)
    d.line([(cx, cy - r * 0.46), (cx + r * 0.88, cy + r * 0.52), (cx - r * 0.88, cy + r * 0.52), (cx, cy - r * 0.46)],
           fill=c1, width=lw, joint="curve")


def icon_snowflake(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(3, int(r * 0.15))
    for k in range(6):
        a = k * math.pi / 3.0
        ex, ey = cx + math.cos(a) * r, cy + math.sin(a) * r
        d.line([cx, cy, ex, ey], fill=c1, width=lw)
        for sgn in (-1, 1):
            ba = a + sgn * 0.75
            bx = cx + math.cos(a) * r * 0.62
            by = cy + math.sin(a) * r * 0.62
            d.line([bx, by, bx + math.cos(ba) * r * 0.28, by + math.sin(ba) * r * 0.28], fill=c1, width=max(2, lw // 2))
    d.ellipse([cx - r * 0.14, cy - r * 0.14, cx + r * 0.14, cy + r * 0.14], fill=c2)


def icon_flame(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.52
    r = min(s, h) * 0.42
    outer = [(cx, cy - r * 0.98), (cx + r * 0.34, cy - r * 0.36), (cx + r * 0.64, cy - r * 0.02),
             (cx + r * 0.50, cy + r * 0.58), (cx + r * 0.12, cy + r * 0.86), (cx - r * 0.26, cy + r * 0.82),
             (cx - r * 0.62, cy + r * 0.46), (cx - r * 0.50, cy - r * 0.12), (cx - r * 0.22, cy - r * 0.48)]
    d.polygon(outer, fill=c2)
    inner = [(cx + r * 0.04, cy - r * 0.22), (cx + r * 0.28, cy + r * 0.22), (cx + r * 0.20, cy + r * 0.58),
             (cx - r * 0.06, cy + r * 0.68), (cx - r * 0.28, cy + r * 0.42), (cx - r * 0.16, cy + r * 0.12)]
    d.polygon(inner, fill=c1)


def icon_scalpel(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.12))
    # llum de quiròfan
    d.arc([cx - r * 0.72, cy - r * 0.92, cx + r * 0.72, cy + r * 0.50], 0, 180, fill=c1, width=lw)
    d.line([cx, cy - r * 0.90, cx, cy - r * 0.64], fill=c1, width=lw)
    for ox in (-0.32, 0.0, 0.32):
        d.line([cx + ox * r, cy - r * 0.10, cx + ox * r, cy + r * 0.06], fill=c2, width=lw)
    # bisturí
    d.polygon([(cx - r * 0.74, cy + r * 0.74), (cx - r * 0.18, cy + r * 0.36),
               (cx + r * 0.06, cy + r * 0.48), (cx - r * 0.50, cy + r * 0.86)], fill=c1)
    d.line([cx - r * 0.20, cy + r * 0.36, cx + r * 0.42, cy - r * 0.08], fill=c2, width=lw // 2 + 1)


def icon_pill(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.11))
    # creu verda / farmàcia
    d.rounded_rectangle([cx - r * 0.82, cy - r * 0.82, cx + r * 0.82, cy + r * 0.82],
                        radius=r * 0.22, outline=c1, width=lw)
    arm, th = r * 0.52, r * 0.20
    d.rectangle([cx - th, cy - arm, cx + th, cy + arm], fill=c2)
    d.rectangle([cx - arm, cy - th, cx + arm, cy + th], fill=c2)


def icon_chalice(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.12))
    d.pieslice([cx - r * 0.62, cy - r * 0.80, cx + r * 0.62, cy + r * 0.20], 0, 180, fill=c2)
    d.line([cx - r * 0.62, cy - r * 0.30, cx + r * 0.62, cy - r * 0.30], fill=c1, width=lw)
    d.line([cx, cy + r * 0.20, cx, cy + r * 0.74], fill=c1, width=lw * 1.4)
    d.ellipse([cx - r * 0.36, cy + r * 0.68, cx + r * 0.36, cy + r * 0.90], fill=c1)
    d.ellipse([cx - r * 0.16, cy - r * 0.84, cx + r * 0.16, cy - r * 0.60], outline=c1, width=lw // 2 + 1)


def icon_arch_cross(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    lw = max(2, int(r * 0.12))
    d.arc([cx - r * 0.68, cy - r * 0.98, cx + r * 0.68, cy + r * 0.38], 180, 360, fill=c1, width=lw)
    d.line([cx - r * 0.68, cy - r * 0.30, cx - r * 0.68, cy + r * 0.86], fill=c1, width=lw)
    d.line([cx + r * 0.68, cy - r * 0.30, cx + r * 0.68, cy + r * 0.86], fill=c1, width=lw)
    d.line([cx - r * 0.30, cy - r * 0.08, cx + r * 0.30, cy - r * 0.08], fill=c2, width=lw)
    d.line([cx, cy - r * 0.40, cx, cy + r * 0.62], fill=c2, width=lw)


def icon_gothic_cross(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    cx, cy = x0 + s * 0.5, y0 + h * 0.5
    r = min(s, h) * 0.42
    arm, th = r * 0.95, r * 0.20
    d.rectangle([cx - th, cy - arm, cx + th, cy + arm], fill=c2)
    d.rectangle([cx - arm * 0.72, cy - arm * 0.36, cx + arm * 0.72, cy - arm * 0.10], fill=c2)
    for k in range(4):
        a = k * math.pi / 2 + math.pi / 4
        d.line([cx + math.cos(a) * r * 0.36, cy + math.sin(a) * r * 0.36,
                cx + math.cos(a) * r * 0.58, cy + math.sin(a) * r * 0.58], fill=c1, width=max(2, _lw(box, 0.04)))


def icon_fish_anchor(d, box, c1, c2, rng):
    x0, y0, s, h = _setup(box)
    sub1 = (x0, y0 + h * 0.08, x0 + s * 0.62, y0 + h * 0.92)
    sub2 = (x0 + s * 0.46, y0, x0 + s, y0 + h * 0.76)
    icon_anchor(d, sub2, c1, c2, rng)
    icon_fish(d, sub1, c1, c2, rng)


def icon_snow_drop(d, box, c1, c2, rng):
    icon_drop_waves(d, box, c1, c2, rng)


ICONS = {
    "cross_badge": icon_cross_badge,
    "cross_plain": icon_cross_plain,
    "warning": icon_warning,
    "nosmoking": icon_nosmoking,
    "handwash": icon_handwash,
    "parking": icon_parking,
    "car": icon_car,
    "basket": icon_basket,
    "fuel_pump": icon_fuel_pump,
    "fish": icon_fish,
    "can": icon_can,
    "gear": icon_gear,
    "anvil": icon_anvil,
    "spool": icon_spool,
    "bell_key": icon_bell_key,
    "bed": icon_bed,
    "arrow_right": icon_arrow_right,
    "arrows_double": icon_arrows_double,
    "stairs": icon_stairs,
    "elevator": icon_elevator,
    "tools": icon_tools,
    "radiation": icon_radiation,
    "drone_no": icon_drone_no,
    "drop_waves": icon_drop_waves,
    "broken_gear": icon_broken_gear,
    "crest": icon_crest,
    "village": icon_village,
    "anchor": icon_anchor,
    "columns": icon_columns,
    "gavel": icon_gavel,
    "clipboard": icon_clipboard,
    "hanger": icon_hanger,
    "snowflake": icon_snowflake,
    "flame": icon_flame,
    "scalpel": icon_scalpel,
    "pill": icon_pill,
    "chalice": icon_chalice,
    "arch_cross": icon_arch_cross,
    "gothic_cross": icon_gothic_cross,
    "fish_anchor": icon_fish_anchor,
    "snow_drop": icon_snow_drop,
}


# ============================================================================
#  Text i marcs
# ============================================================================

def _fit_size(text, font_name, max_w, max_h, tracking, squeeze=1.0):
    max_w *= 0.95
    max_h *= 0.93
    lo, hi = 8, max(24, int(max_h * 2.2))
    while lo < hi:
        mid = (lo + hi + 1) // 2
        f = font(font_name, mid)
        w = sum(f.getlength(c) for c in text) * squeeze + tracking * mid * max(0, len(text) - 1)
        asc, desc = f.getmetrics()
        if w <= max_w and (asc + desc) <= max_h * 1.06:
            lo = mid
        else:
            hi = mid - 1
    return lo


def draw_text_charwise(target, text, box, font_name, fill, rng, tracking=0.05,
                       jitter=0.015, rot_jit=1.3, stroke=0, stroke_fill=None,
                       stencil=False, squeeze=1.0, scale=1.0, tilt=0.0):
    if not text:
        return
    x0, y0, x1, y1 = box
    max_w, max_h = x1 - x0, y1 - y0
    size = int(_fit_size(text, font_name, max_w, max_h, tracking, squeeze) * scale)
    size = max(7, size)
    f = font(font_name, size)
    asc, desc = f.getmetrics()
    glyph_h = asc + desc
    advances = [f.getlength(c) * squeeze + tracking * size for c in text]
    total_w = sum(advances) - tracking * size
    while total_w > max_w and size > 7:
        size -= 1
        f = font(font_name, size)
        asc, desc = f.getmetrics()
        glyph_h = asc + desc
        advances = [f.getlength(c) * squeeze + tracking * size for c in text]
        total_w = sum(advances) - tracking * size
    pad = stroke + max(4, size // 8)
    layer = Image.new("RGBA", (target.width, target.height), (0, 0, 0, 0))
    cursor = (x0 + x1) * 0.5 - total_w * 0.5
    base_cy = (y0 + y1) * 0.5
    for ch, adv in zip(text, advances):
        if ch != " ":
            cw = max(1, int(math.ceil(f.getlength(ch))))
            patch = Image.new("RGBA", (cw + pad * 2, glyph_h + pad * 2), (0, 0, 0, 0))
            pd = ImageDraw.Draw(patch)
            pd.text((pad, pad), ch, font=f, fill=fill, stroke_width=stroke, stroke_fill=stroke_fill)
            if stencil and cw >= size * 0.34:
                cut_w = max(1, int(round(size * 0.045)))
                cut_x = pad + cw // 2
                pd.rectangle([cut_x, 0, cut_x + cut_w, patch.height], fill=(0, 0, 0, 0))
            ang = rng.uniform(-rot_jit, rot_jit)
            if abs(ang) > 0.01:
                patch = patch.rotate(ang, resample=Image.BICUBIC, expand=True)
            px = cursor + adv * 0.5 - patch.width * 0.5
            py = base_cy - patch.height * 0.5 + rng.uniform(-jitter, jitter) * size
            layer.alpha_composite(patch, (max(0, int(round(px))), max(0, int(round(py)))))
        cursor += adv
    if abs(tilt) > 0.01:
        layer = layer.rotate(tilt, resample=Image.BICUBIC, center=((x0 + x1) * 0.5, base_cy))
    target.alpha_composite(layer)
    target.alpha_composite(layer)


def draw_border(layer, w, h, style, cfg, rng, accent=None):
    d = ImageDraw.Draw(layer)
    m = max(6, int(min(w, h) * 0.055))
    lw = max(3, int(min(w, h) * 0.022))
    c1 = cfg["border"]
    c2 = accent if accent is not None else cfg["border2"]
    frame = cfg["frame"]
    if frame == "none":
        return
    if frame == "enamel":
        r = max(4, int(min(w, h) * 0.06))
        d.rounded_rectangle([m, m, w - m, h - m], radius=r, outline=c1, width=lw * 2)
        m2 = m + lw * 2 + max(4, int(h * 0.025))
        d.rounded_rectangle([m2, m2, w - m2, h - m2], radius=max(2, r // 2), outline=c2, width=max(2, lw // 2))
        for sx in (m, w - m):
            for sy in (m, h - m):
                d.ellipse([sx - lw * 1.7, sy - lw * 1.7, sx + lw * 1.7, sy + lw * 1.7], fill=c1)
    elif frame == "plain":
        d.rectangle([m, m, w - m, h - m], outline=c1, width=max(2, lw // 2))
    elif frame == "service":
        m2 = m + lw
        d.rectangle([m, m, w - m, h - m], outline=c1, width=lw)
        d.rectangle([m2 + 4, m2 + 4, w - m2 - 4, h - m2 - 4], outline=c2, width=max(2, lw // 3))
        cl = int(min(w, h) * 0.16)
        for cx, sx in ((m, 1), (w - m, -1)):
            for cy, sy in ((m, 1), (h - m, -1)):
                d.line([cx, cy + sy * cl, cx, cy, cx + sx * cl, cy], fill=c2, width=max(2, lw // 2))
    elif frame == "hazard":
        band = max(6, int(h * 0.085))
        # franges grogues i negres a dalt i a baix
        for y0 in (m * 0.45, h - m * 0.45 - band):
            d.rectangle([m * 0.45, y0, w - m * 0.45, y0 + band], fill=c1)
            step = band * 1.1
            xx = m * 0.45 - band
            while xx < w - m * 0.45 + band:
                pts = [(xx, y0 + band), (xx + band * 0.55, y0 + band), (xx + band * 1.1, y0),
                       (xx + band * 0.55, y0)]
                d.polygon(pts, fill=(26, 26, 24))
                xx += step
        d.rectangle([m * 0.45, m * 0.45 + band + max(3, int(h * 0.02)), w - m * 0.45,
                     h - m * 0.45 - band - max(3, int(h * 0.02))], outline=c2, width=max(2, lw // 2))
    elif frame == "deco":
        d.rectangle([m, m, w - m, h - m], outline=c1, width=lw * 2)
        m2 = m + lw * 2 + max(4, int(h * 0.03))
        d.rectangle([m2, m2, w - m2, h - m2], outline=c2, width=max(2, lw // 2))
        # xerons esglaonats a les cantonades
        s = max(10, int(min(w, h) * 0.16))
        for cx, sx in ((m, 1), (w - m, -1)):
            for cy, sy in ((m, 1), (h - m, -1)):
                for k in range(3):
                    off = k * s * 0.28
                    ln = s * (1.0 - k * 0.27)
                    d.line([cx + sx * off, cy + sy * ln, cx + sx * off, cy + sy * off,
                            cx + sx * ln, cy + sy * off], fill=c1 if k % 2 == 0 else c2,
                           width=max(2, lw // (1 if k == 0 else 2)))
        # motius centrals dalt i baix
        for cy in (m, h - m):
            d.line([w * 0.36, cy, w * 0.64, cy], fill=c2, width=max(2, lw // 2))
            for k in (-1, 0, 1):
                d.line([w * 0.5 + k * lw * 4, cy - lw * 1.6, w * 0.5 + k * lw * 4, cy + lw * 1.6],
                       fill=c1, width=max(2, lw // 3))
    elif frame == "gothic":
        m2 = m + lw * 2 + max(4, int(h * 0.03))
        d.rectangle([m, m, w - m, h - m], outline=c1, width=lw)
        d.rectangle([m2, m2, w - m2, h - m2], outline=c2, width=max(2, lw // 2))
        for cx, sx in ((m, 1), (w - m, -1)):
            for cy, sy in ((m, 1), (h - m, -1)):
                r = max(6, int(min(w, h) * 0.045))
                d.arc([cx - r, cy - r, cx + r, cy + r], 0, 360, fill=c2, width=max(2, lw // 2))
                d.line([cx - r * 0.7, cy - r * 0.7, cx + r * 0.7, cy + r * 0.7], fill=c2, width=max(2, lw // 3))
                d.line([cx + r * 0.7, cy - r * 0.7, cx - r * 0.7, cy + r * 0.7], fill=c2, width=max(2, lw // 3))
    elif frame == "retro":
        r = max(8, int(min(w, h) * 0.14))
        d.rounded_rectangle([m, m, w - m, h - m], radius=r, outline=c1, width=lw * 2)
        m2 = m + lw * 2 + max(4, int(h * 0.035))
        d.rounded_rectangle([m2, m2, w - m2, h - m2], radius=max(4, r - m2), outline=c2, width=max(2, lw // 2))
        # estrels/boletes Googie als costats
        rr = max(3, int(h * 0.030))
        n = 9
        for i in range(n):
            t = (i + 0.5) / n
            for (sx, sy) in ((m, m + (h - 2 * m) * t), (w - m, m + (h - 2 * m) * t)):
                if sy < m + r or sy > h - m - r:
                    continue
                d.ellipse([sx - rr, sy - rr, sx + rr, sy + rr], fill=c2 if i % 2 == 0 else c1)
        # raigs de sol a les cantonades
        for cx, sx in ((m + r * 0.7, 1), (w - m - r * 0.7, -1)):
            for cy, sy in ((m + r * 0.7, 1), (h - m - r * 0.7, -1)):
                for k in range(3):
                    a = (0.25 + k * 0.32) * math.pi * 0.5
                    d.line([cx + sx * math.cos(a) * lw, cy + sy * math.sin(a) * lw,
                            cx + sx * math.cos(a) * lw * 3.6, cy + sy * math.sin(a) * lw * 3.6],
                           fill=c2, width=max(2, lw // 3))
    elif frame == "rustic":
        # marc pintat a mà, irregular
        def wobble_line(points, width, fill):
            for i in range(len(points) - 1):
                xa, ya = points[i]
                xb, yb = points[i + 1]
                segs = 8
                prev = (xa, ya)
                for k in range(1, segs + 1):
                    t = k / segs
                    px = xa + (xb - xa) * t + rng.uniform(-lw * 0.35, lw * 0.35)
                    py = ya + (yb - ya) * t + rng.uniform(-lw * 0.35, lw * 0.35)
                    d.line([prev, (px, py)], fill=fill, width=width)
                    prev = (px, py)
        m2 = m + lw
        for k, col in ((0, c1), (lw * 2.4, c2)):
            off = m + k
            if off > min(w, h) * 0.20:
                continue
            wobble_line([(off, off), (w - off, off), (w - off, h - off), (off, h - off), (off, off)],
                        max(2, lw // 2 + 1), col)
        # floretes / estels de cantonada
        for cx, cy in ((m + lw * 1.6, m + lw * 1.6), (w - m - lw * 1.6, m + lw * 1.6),
                       (m + lw * 1.6, h - m - lw * 1.6), (w - m - lw * 1.6, h - m - lw * 1.6)):
            for k in range(4):
                a = k * math.pi / 2 + math.pi / 4
                d.line([cx, cy, cx + math.cos(a) * lw * 2.2, cy + math.sin(a) * lw * 2.2],
                       fill=c2, width=max(2, lw // 3))
    elif frame == "wood":
        pass  # el marc i les posts els dibuixa draw_wood_board


def draw_wood_board(w, h, rng, base=(136, 102, 66), painted=None, plank_count=5, vertical=True):
    """Tauler de posts de fusta amb vetes, nusos i juntes."""
    im = Image.new("RGB", (w, h), base)
    arr = np.asarray(im, dtype=np.float32) / 255.0
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    grain = fbm(h, w, rng.randint(1, 99999), cells=(3, 6, 12, 24))
    lines = np.sin((xx if vertical else yy) * 0.09 + grain * 28.0) * 0.5 + 0.5
    arr *= (0.74 + 0.30 * grain[..., None] + 0.12 * lines[..., None])
    # juntes entre posts
    step = (w if vertical else h) / float(plank_count)
    seam = np.zeros((h, w), dtype=np.float32)
    for i in range(plank_count):
        c = int(i * step)
        if vertical:
            seam[:, max(0, c - 2):min(w, c + 3)] = 1.0
        else:
            seam[max(0, c - 2):min(h, c + 3), :] = 1.0
    arr *= (1.0 - 0.75 * seam[..., None])
    # vores fosques
    edge = np.minimum.reduce([xx, yy, w - 1 - xx, h - 1 - yy])
    arr *= (0.82 + 0.18 * np.clip(edge / (min(w, h) * 0.10), 0, 1))[..., None]
    return Image.fromarray((np.clip(arr, 0, 1) * 255).astype(np.uint8)).convert("RGB")


# ============================================================================
#  Desgast
# ============================================================================

def weathered_plate(w, h, cfg, seed, rng):
    """Fons de xapa pintada / pedra / bronze amb humitat, vetes i brutícia."""
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    bg, bg2 = cfg["bg"], cfg["bg2"]
    t = yy / max(1.0, h - 1.0)
    arr = np.zeros((h, w, 3), dtype=np.float32)
    for c in range(3):
        arr[..., c] = bg[c] / 255.0 * (1.0 - t) + bg2[c] / 255.0 * t
    n1 = fbm(h, w, seed + 1, (4, 8, 16, 32))
    n2 = fbm(h, w, seed + 2, (8, 16, 32, 64))
    n3 = fbm(h, w, seed + 3, (3, 6, 12))
    # mica de textura de pintura i pàtina
    arr *= (0.82 + 0.36 * n1[..., None])
    arr += (n2[..., None] - 0.5) * 0.075
    # espurnes / ratllades fines
    scr = Image.new("L", (w, h), 0)
    sd = ImageDraw.Draw(scr)
    for _ in range(int(18 + w * h / 90000)):
        x0, y0 = rng.uniform(0, w), rng.uniform(0, h)
        ln = rng.uniform(min(w, h) * 0.04, min(w, h) * 0.30)
        ang = rng.uniform(-0.25, 0.25) + (0 if rng.random() < 0.7 else math.pi / 2)
        sd.line([x0, y0, x0 + math.cos(ang) * ln, y0 + math.sin(ang) * ln],
                fill=rng.randint(40, 130), width=rng.choice([1, 1, 2]))
    s = np.asarray(scr, dtype=np.float32) / 255.0
    arr = arr * (1.0 - 0.20 * s[..., None]) + np.array([0.82, 0.78, 0.68]) * 0.12 * s[..., None]
    # taques d'humitat i regalims
    damp = np.clip((n3 - 0.56) * 2.8, 0, 1)
    arr *= (1.0 - 0.24 * damp[..., None])
    arr = arr * (1 - 0.10 * np.clip((n2 - 0.62) * 3, 0, 1)[..., None]) \
        + np.array([0.20, 0.24, 0.16]) * 0.06 * np.clip((n2 - 0.66) * 4, 0, 1)[..., None]
    # vores més brutes i fosques
    edge = np.minimum.reduce([xx, yy, w - 1 - xx, h - 1 - yy]) / max(1.0, min(w, h) * 0.10)
    e = np.clip(1.0 - edge, 0, 1)[..., None]
    arr = arr * (1.0 - 0.34 * e) + np.array([0.15, 0.12, 0.08]) * 0.12 * e
    return np.clip(arr, 0, 1)


def apply_weather(w, h, paint, plate, cfg, seed, rng, rivets=True, extra_rust=1.0):
    """Fusiona la capa pintada amb la xapa i aplica escalats, rovell, regalims i rivets."""
    overlay = bool(cfg.get("overlay", False))
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    parr = np.asarray(paint, dtype=np.float32) / 255.0
    prgb, pa = parr[..., :3], parr[..., 3]
    n_fine = fbm(h, w, seed + 11, (16, 32, 64, 128))
    n_mid = fbm(h, w, seed + 12, (6, 12, 24, 48))
    n_big = fbm(h, w, seed + 13, (3, 6, 12))
    edge = np.minimum.reduce([xx, yy, w - 1 - xx, h - 1 - yy]) / max(1.0, min(w, h))
    edge_bias = np.clip(1.0 - edge * 7.0, 0, 1)  # 1 a la vora
    wear = float(cfg.get("wear", 0.6))
    # pintura escalada: vores primer i taques grans
    threshold = 0.52 + (1.0 - wear) * 0.28
    chip_field = n_mid * 0.62 + n_fine * 0.38 - edge_bias * 0.22 * wear
    chips = np.clip((chip_field - threshold) * 18.0, 0, 1)
    # escrostats petits dins la pintura (perdent color, deixen veure el fons)
    speck = np.clip((fbm(h, w, seed + 14, (32, 64, 128)) - (0.68 - wear * 0.12)) * 14.0, 0, 1)
    pa = pa * (1.0 - 0.55 * chips) * (1.0 - 0.30 * speck)
    # desgast de la pròpia pintura: decoloració i variació de to
    fade = np.clip(0.55 + n_big * 0.55 - wear * 0.15, 0, 1.2)[..., None]
    prgb = np.clip(prgb * (0.80 + 0.28 * fade), 0, 1)
    prgb = prgb * (1.0 - 0.18 * (n_fine[..., None] - 0.5))
    # ratllades que s'emporten pintura
    scr = Image.new("L", (w, h), 0)
    sd = ImageDraw.Draw(scr)
    for _ in range(int(4 + w * h / 140000 * (0.5 + wear))):
        x0 = rng.uniform(0, w)
        y0 = rng.uniform(0, h)
        ln = rng.uniform(min(w, h) * 0.05, min(w, h) * 0.35)
        ang = rng.uniform(-0.35, 0.35) + (0 if rng.random() < 0.6 else math.pi / 2)
        sd.line([x0, y0, x0 + math.cos(ang) * ln, y0 + math.sin(ang) * ln],
                fill=rng.randint(120, 230), width=rng.choice([1, 2, 2, 3]))
    scr_m = np.asarray(scr, dtype=np.float32) / 255.0
    scr_m = blur_arr(scr_m, 0.5)
    pa *= (1.0 - np.clip(scr_m * 1.5, 0, 0.92))
    # regalims de rovell i brutícia vertical
    streak_src = smooth_noise(h, w, max(8, w // 40), seed + 17)
    streak = np.zeros((h, w), dtype=np.float32)
    col_field = np.clip((smooth_noise(h, w, 48, seed + 18) - 0.48) * 3.2, 0, 1)
    streak = col_field * np.clip(1.05 - yy / h * 1.02, 0, 1) ** 0.5
    streak *= np.clip(1.0 - np.abs(xx / w - 0.5) * 1.8, 0, 1) ** 0.25
    rust = np.array(cfg["rust"], dtype=np.float32) / 255.0
    if overlay:
        out_rgb = prgb.copy()
        # pintura escrostada: alfa erosionat i ombres de sota-pintura
        out_a = pa * (0.94 - 0.3 * speck)
        # regalims de pintura que han caigut
        out_rgb = np.clip(out_rgb * (0.92 + 0.2 * n_fine[..., None]), 0, 1)
        # miques de rovell sota la pintura escalada
        rust_edge = np.clip((pa - 0.05) * 3.0, 0, 1) * np.clip((0.72 - pa) * 5.0, 0, 1) * 0.0
        out_a = np.clip(out_a, 0, 1)
        return np.dstack([out_rgb, out_a])
    plate_rgb = plate.copy()
    # rovell sota els escalats (a la xapa)
    chip_rgb = np.clip(rust[None, None, :] * (0.72 + 0.55 * n_big[..., None]) +
                       np.array([0.08, 0.03, 0.01]) * (n_fine[..., None] - 0.5), 0, 1)
    plate_rgb = plate_rgb * (1.0 - 0.0 * chips[..., None])  # es manté
    # aplicar rovell a les zones escalades de la pintura (on alpha ha baixat)
    exposed = np.clip((0.98 - pa) * chips * 2.6, 0, 1)
    out = plate_rgb * (1.0 - 0.55 * exposed[..., None]) + chip_rgb * 0.55 * exposed[..., None]
    # pintura amb una mica de transparència als escalats
    out = out * (1.0 - pa[..., None] * 0.92) + prgb * (pa[..., None] * 0.92)
    # vora rovellada i brutícia
    out = out * (1.0 - 0.25 * edge_bias[..., None] * wear * 2.0 * 0.5)
    # regalims de rovell des de la vora superior
    rust_amt = np.clip(streak * (0.55 + 0.55 * wear), 0, 1) * 0.55 * extra_rust
    out = out * (1.0 - rust_amt[..., None] * 0.55) + rust[None, None, :] * rust_amt[..., None] * 0.70
    # humitat / líquens a la part baixa
    bottom = np.clip((t_grad := (yy / h)) - 0.55, 0, 1) * 2.0
    moss = np.clip((fbm(h, w, seed + 21, (8, 16, 32, 64)) - 0.52) * 3.5, 0, 1) * bottom * wear * 0.5
    out = out * (1.0 - moss[..., None]) + np.array([0.20, 0.25, 0.15]) * moss[..., None] * 0.8
    # brutícia general
    grime = np.clip((n_mid - 0.45) * 1.8, 0, 1)[..., None] * 0.14
    out = out * (1.0 - grime) + np.array([0.12, 0.10, 0.07]) * grime
    # perfilat fosc a les vores de la imatge per fondre amb la placa
    out *= (0.86 + 0.14 * np.clip(edge * 18.0, 0, 1))[..., None]
    im = Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)).convert("RGBA")
    if rivets:
        _draw_rivets(im, w, h, cfg, seed, rng)
    return im


def _draw_rivets(im, w, h, cfg, seed, rng):
    d = ImageDraw.Draw(im)
    r = max(4, int(min(w, h) * 0.050))
    inset = max(r * 1.9, min(w, h) * 0.075)
    xs = [inset, w - inset]
    if w > h * 4.2:
        xs.insert(1, w * 0.5)
    corners = [(x, y) for x in xs for y in (inset, h - inset)]
    # no posar rivets on hi hagi el dibuix principal si és molt baix
    for (x, y) in corners:
        x, y = int(x), int(y)
        # halo de rovell
        for k in range(3, 0, -1):
            rr = r * (1.0 + k * 0.45)
            d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=(74, 36, 18, 28))
        d.ellipse([x - r, y - r + max(1, r // 4), x + r, y + r + max(1, r // 4)], fill=(10, 8, 6, 160))
        d.ellipse([x - r, y - r, x + r, y + r], fill=(96, 88, 76, 255))
        d.ellipse([x - r * 0.72, y - r * 0.72, x + r * 0.65, y + r * 0.65], fill=(146, 136, 118, 255))
        d.ellipse([x - r * 0.42, y - r * 0.52, x + r * 0.12, y - r * 0.06], fill=(206, 198, 180, 220))
        d.ellipse([x - r * 0.78, y - r * 0.78, x + r * 0.78, y + r * 0.78], outline=(44, 32, 22, 180), width=1)
        # regalim de rovell
        streak_h = int(r * rng.uniform(1.4, 3.4))
        for k in range(streak_h):
            a = int(60 * (1.0 - k / max(1, streak_h)))
            d.line([x + rng.randint(-2, 2), y + r, x + rng.randint(-2, 2), y + r + 1],
                   fill=(96, 46, 22, a))
        d.line([x, y + r, x + rng.randint(-2, 2), y + r + streak_h], fill=(96, 46, 22, 70), width=max(1, r // 3))


# ============================================================================
#  Compositions especials
# ============================================================================

def draw_special_film():
    pass


def _finish(name, key, im, aspect):
    if ONLY and ONLY not in key.lower() and ONLY not in name.lower():
        return None
    path = os.path.join(OUT, name + ".png")
    im.save(path, optimize=True)
    print("  %-46s %4d x %-4d  %3d KB" % (name + ".png", im.width, im.height,
                                          os.path.getsize(path) // 1024))
    return {"file": name + ".png", "aspect": round(aspect, 3)}


# ============================================================================
#  Generació d'un rètol estàndard
# ============================================================================

def render_sign(rec):
    style = rec["style"]
    cfg = dict(STYLES[style])
    cfg.update(rec.get("cfg", {}))
    text = rec["text"]
    key = "%s|%s" % (style, slug(text))
    seed = seed_of(key)
    rng = random.Random(seed)
    aspect = float(rec["aspect"])
    hh = int(rec.get("h", 320))
    ww = int(round(hh * aspect))
    if ww > 2400:
        hh = int(hh * 2400 / ww)
        ww = 2400
    if ww < 180:
        ww = 180
    w, h = ww, hh
    overlay = bool(cfg.get("overlay", False))
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)

    # fons de fusta o xapa
    if style in ("ranch", "church"):
        wood = draw_wood_board(w, h, rng, base=cfg["bg"], plank_count=rec.get("planks", 5),
                               vertical=rec.get("planks_vertical", style == "church"))
        arr = np.asarray(wood, dtype=np.float32) / 255.0
        n = fbm(h, w, seed + 5, (4, 8, 16, 32))
        arr *= (0.86 + 0.28 * n[..., None])
        plate = np.clip(arr, 0, 1)
    else:
        plate = weathered_plate(w, h, cfg, seed, rng)

    # marc
    accent = rec.get("accent")
    if rec.get("frame", True):
        draw_border(layer, w, h, cfg["frame"], cfg, rng, accent=accent)

    fg = rec.get("fg", cfg["fg"])
    acc = rec.get("icon_accent", cfg["accent"])
    icon_col = rec.get("icon_color", fg)
    fg2 = rec.get("fg2", acc)

    # zona útil interior
    pad_x = int(w * 0.055)
    pad_y = int(h * 0.14)
    ix0, iy0, ix1, iy1 = pad_x, pad_y, w - pad_x, h - pad_y

    icon_name = rec.get("icon")
    layout = rec.get("layout", "auto")
    font_name = rec.get("font", cfg["font"])
    trans = rec.get("transform", {})
    two_line = rec.get("two_line")

    if two_line:
        small, big = two_line
        f_small = rec.get("font_small", "bahnschrift.ttf")
        f_big = rec.get("font_big", "impact.ttf")
        if icon_name:
            isz = int((iy1 - iy0) * 0.85)
            ibox = (ix0, iy0 + (iy1 - iy0 - isz) // 2, ix0 + isz, iy0 + (iy1 - iy0 - isz) // 2 + isz)
            ICONS[icon_name](d, ibox, icon_col, acc, rng)
            ix0 = ibox[2] + int(w * 0.025)
        draw_text_charwise(layer, small, (ix0, iy0, ix1, iy0 + (iy1 - iy0) * 0.36),
                           f_small, fg2, rng, tracking=rec.get("tracking", 0.08),
                           jitter=0.01, rot_jit=0.8, stroke=0)
        draw_text_charwise(layer, big, (ix0, iy0 + (iy1 - iy0) * 0.30, ix1, iy1),
                           f_big, rec.get("fg_big", fg), rng, tracking=0.03,
                           jitter=0.012, rot_jit=1.0, stroke=rec.get("stroke", 0),
                           stroke_fill=rec.get("stroke_fill"), stencil=rec.get("stencil", False))
    else:
        text_box = [ix0, iy0, ix1, iy1]
        if icon_name:
            side = rec.get("icon_side", "left")
            isz = int((iy1 - iy0) * rec.get("icon_scale", 0.90))
            isz = min(isz, int((ix1 - ix0) * 0.30))
            if side == "left":
                ibox = (ix0, iy0 + (iy1 - iy0 - isz) // 2, ix0 + isz, iy0 + (iy1 - iy0 - isz) // 2 + isz)
                ICONS[icon_name](d, ibox, icon_col, acc, rng)
                text_box[0] = ibox[2] + int(w * rec.get("icon_gap", 0.025))
            elif side == "right":
                ibox = (ix1 - isz, iy0 + (iy1 - iy0 - isz) // 2, ix1, iy0 + (iy1 - iy0 - isz) // 2 + isz)
                ICONS[icon_name](d, ibox, icon_col, acc, rng)
                text_box[2] = ibox[0] - int(w * rec.get("icon_gap", 0.025))
        # subratllat / segona línia opcional
        sub = rec.get("subtitle")
        if sub:
            main_h = iy1 - (iy1 - iy0) * 0.28
            draw_text_charwise(layer, text, (text_box[0], text_box[1], text_box[2], main_h),
                               font_name, fg, rng, tracking=trans.get("tracking", 0.05),
                               jitter=trans.get("jitter", 0.014), rot_jit=trans.get("rot", 1.2),
                               stroke=trans.get("stroke", 0), stroke_fill=trans.get("stroke_fill"),
                               stencil=rec.get("stencil", False), squeeze=trans.get("squeeze", 1.0),
                               scale=trans.get("scale", 1.0), tilt=trans.get("tilt", 0.0))
            draw_text_charwise(layer, sub, (text_box[0], main_h, text_box[2], iy1),
                               rec.get("subtitle_font", "segoescb.ttf"), fg2, rng,
                               tracking=trans.get("tracking", 0.05) * 0.5,
                               jitter=0.008, rot_jit=0.8, stroke=0)
        else:
            draw_text_charwise(layer, text, tuple(text_box), font_name, fg, rng,
                               tracking=trans.get("tracking", 0.05),
                               jitter=trans.get("jitter", 0.014), rot_jit=trans.get("rot", 1.2),
                               stroke=trans.get("stroke", 0), stroke_fill=trans.get("stroke_fill"),
                               stencil=rec.get("stencil", False), squeeze=trans.get("squeeze", 1.0),
                               scale=trans.get("scale", 1.0), tilt=trans.get("tilt", 0.0))
        # dibuix extra (petit)
        if rec.get("extra_icon"):
            en = rec["extra_icon"]
            esz = int(min(w, h) * 0.0)
            _ = en

    # decoració pròpia de l'estil
    deco = rec.get("deco")
    if deco == "waves":
        _draw_waves_deco(d, w, h, acc, rng)
    elif deco == "sunburst":
        _draw_sunburst(d, w, h, acc, rng)
    elif deco == "flourish":
        _draw_flourish(d, w, h, acc, rng)

    if OVERLAY_RENDER.get(style) or overlay:
        # per a superfícies transparents cal que el pintat no ompli tot
        im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    else:
        im = None

    if overlay:
        res = apply_weather(w, h, layer, None, cfg, seed, rng, rivets=False,
                            extra_rust=rec.get("extra_rust", 1.0))
        # subtil ombra sota la pintura per donar gruix
        im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        a = res[..., 3]
        sh = blur_arr(a, max(1.0, h * 0.006))
        shadow = np.zeros((h, w, 4), dtype=np.float32)
        shadow[..., 0:3] = np.array([0.05, 0.04, 0.03])
        shadow[..., 3] = np.clip(sh * 0.55, 0, 1)
        sh_im = Image.fromarray((shadow * 255).astype(np.uint8), "RGBA")
        im.alpha_composite(sh_im, (max(1, h // 160), max(1, h // 120)))
        im.alpha_composite(Image.fromarray((np.clip(res, 0, 1) * 255).astype(np.uint8), "RGBA"))
    else:
        im = apply_weather(w, h, layer, plate, cfg, seed, rng, rivets=rec.get("rivets", True),
                           extra_rust=rec.get("extra_rust", 1.0))
    return key, im


OVERLAY_RENDER = {}


def _draw_waves_deco(d, w, h, col, rng):
    lw = max(2, int(h * 0.018))
    for k, yy in enumerate((h * 0.89, h * 0.94)):
        pts = []
        for i in range(41):
            xx = w * 0.10 + i * w * 0.80 / 40.0
            pts.append((xx, yy + math.sin(i * 0.55 + k) * h * 0.018))
        d.line(pts, fill=col, width=lw)


def _draw_sunburst(d, w, h, col, rng):
    cx, cy = w * 0.5, h * 0.5
    r0 = min(w, h) * 0.30
    for k in range(12):
        a = k * math.pi / 6.0
        d.line([cx + math.cos(a) * r0, cy + math.sin(a) * r0,
                cx + math.cos(a) * r0 * 1.35, cy + math.sin(a) * r0 * 1.35],
               fill=col, width=max(2, int(h * 0.012)))


def _draw_flourish(d, w, h, col, rng):
    lw = max(2, int(h * 0.016))
    for sx in (1, -1):
        x0 = w * 0.5 + sx * w * 0.25
        d.arc([x0 - h * 0.22, h * 0.30, x0 + h * 0.22, h * 0.70], 30 if sx > 0 else 150,
              210 if sx > 0 else 330, fill=col, width=lw)
        d.ellipse([x0 + sx * h * 0.16 - lw, h * 0.5 - lw, x0 + sx * h * 0.16 + lw, h * 0.5 + lw], fill=col)


# ============================================================================
#  Catàleg de tots els rètols del joc
# ============================================================================

MANIFEST = {}


def add_sign(style, text, aspect, **kw):
    rec = dict(style=style, text=text, aspect=aspect, **kw)
    key = "%s|%s" % (style, slug(text))
    if key in MANIFEST:
        return
    res = render_sign(rec)
    if res is None:
        return
    k, im = res
    name = k.replace("|", "__").lower()
    meta = _finish(name, k, im, aspect)
    if meta is not None:
        MANIFEST[k] = meta


def raso_aspect(text, size):
    w = max(1.1, len(text) * size * 0.012 * 0.62 + 0.4)
    h = max(0.45, size * 0.012 * 1.35 + 0.2)
    return w / h


def hospital_aspect(text, size):
    w = max(1.2, len(text) * size * 0.012 * 0.62 + 0.5)
    h = max(0.5, size * 0.012 * 1.35 + 0.25)
    return w / h


def motel_aspect(text, size):
    w = max(1.1, len(text) * size * 0.012 * 0.62 + 0.4)
    h = max(0.42, size * 0.012 * 1.35 + 0.18)
    return w / h


def church_aspect(text, size):
    w = max(1.2, len(text) * size * 0.012 * 0.50 + 0.5)
    h = max(0.45, size * 0.012 * 1.35 + 0.22)
    return w / h


def factory_aspect(text, size):
    w = max(1.2, len(text) * size * 0.012 * 0.62 + 0.5)
    h = max(0.5, size * 0.012 * 1.35 + 0.25)
    return w / h


def painted_aspect(text, size, pixel):
    fh = float(size) * float(pixel)
    w = max(0.25, len(text) * fh * 0.62)
    h = max(0.20, fh * 1.25)
    return w / h


def build_catalog():
    # ---- El Raso (exterior) -------------------------------------------------
    add_sign("plaza", "PLAZA MAYOR", raso_aspect("PLAZA MAYOR", 30), h=340,
             icon="crest", layout="auto", font="georgiab.ttf",
             transform=dict(tracking=0.06, jitter=0.012, rot=1.0))
    add_sign("hospital_ext", "HOSPITAL GENERAL", raso_aspect("HOSPITAL GENERAL", 52), h=440,
             icon="cross_badge", font="bahnschrift.ttf",
             transform=dict(tracking=0.055, jitter=0.018, rot=1.1))
    add_sign("hospital_red", "URGENCIAS", raso_aspect("URGENCIAS", 30), h=320,
             icon="cross_badge", icon_color=(238, 230, 208), icon_accent=(238, 230, 208),
             font="arialbd.ttf", transform=dict(tracking=0.045, jitter=0.015), fg=(238, 230, 208))
    add_sign("hospital_ext", "SERVICIOS GENERALES", raso_aspect("SERVICIOS GENERALES", 26), h=340,
             icon="broken_gear", font="bahnschrift.ttf",
             transform=dict(tracking=0.035, jitter=0.012))
    add_sign("market", "APARCAMIENTO", raso_aspect("APARCAMIENTO", 18), h=300,
             cfg=dict(bg=(64, 92, 108), bg2=(42, 68, 84), fg=(228, 224, 206), accent=(218, 204, 164),
                      border=(226, 220, 198), border2=(226, 220, 198), font="bahnschrift.ttf"),
             icon="parking", icon_accent=(228, 224, 206), font="bahnschrift.ttf",
             transform=dict(tracking=0.045, jitter=0.015))
    add_sign("motel_ext", "RECEPCIÓN", raso_aspect("RECEPCIÓN", 26), h=340,
             icon="bell_key", transform=dict(tracking=0.05, jitter=0.012), deco="sunburst")
    add_sign("factory", "CONSERVAS DEL MAR", raso_aspect("CONSERVAS DEL MAR", 30), h=400,
             cfg=STYLES["conserves"], icon="can", font="BOOKOSB.TTF",
             transform=dict(tracking=0.035, jitter=0.010, rot=0.9))
    add_sign("factory", "HIERROS DEL MAR", raso_aspect("HIERROS DEL MAR", 30), h=400,
             cfg=STYLES["hierros"], icon="anvil", stencil=True, font="impact.ttf",
             transform=dict(tracking=0.03, jitter=0.012, rot=1.0))
    add_sign("factory", "TEXTILES RUIZ", raso_aspect("TEXTILES RUIZ", 30), h=400,
             cfg=STYLES["textiles"], icon="spool", font="georgiab.ttf",
             transform=dict(tracking=0.04, jitter=0.010, rot=0.9))
    add_sign("welcome", "EL RASO", raso_aspect("EL RASO", 54), h=480,
             icon="village", font="georgiab.ttf",
             transform=dict(tracking=0.075, jitter=0.012, rot=1.0))
    add_sign("market", "MERCADO", raso_aspect("MERCADO", 30), h=360,
             icon="basket", font="Inkfree.ttf",
             transform=dict(tracking=0.03, jitter=0.02, rot=1.8, tilt=-1.2,
                            stroke=2, stroke_fill=(150, 46, 36)))
    add_sign("gas", "ANTIGUA GASOLINERA", raso_aspect("ANTIGUA GASOLINERA", 18), h=300,
             icon="fuel_pump", icon_scale=0.82, font="segoescb.ttf",
             transform=dict(tracking=0.02, jitter=0.012, rot=1.5), deco="waves")

    # ---- Hospital Central (interior) ---------------------------------------
    add_sign("hospital", "HOSPITAL CENTRAL", hospital_aspect("HOSPITAL CENTRAL", 60), h=440,
             icon="cross_badge", font="bahnschrift.ttf",
             transform=dict(tracking=0.055, jitter=0.016, rot=1.0))
    add_sign("hospital_red", "URGENCIAS", hospital_aspect("URGENCIAS", 36), h=340,
             icon="cross_badge", icon_color=(238, 230, 208), icon_accent=(238, 230, 208),
             font="arialbd.ttf", fg=(238, 230, 208), transform=dict(tracking=0.045, jitter=0.014))
    add_sign("hospital", "SALA DE RECUPERACIÓN", hospital_aspect("SALA DE RECUPERACIÓN", 50), h=340,
             icon="bed", font="bahnschrift.ttf", transform=dict(tracking=0.035, jitter=0.012))
    add_sign("hospital", "QUIRÓFANO", hospital_aspect("QUIRÓFANO", 54), h=380,
             icon="scalpel", font="bahnschrift.ttf", transform=dict(tracking=0.05, jitter=0.014))
    add_sign("hospital", "RECEPCIÓN", hospital_aspect("RECEPCIÓN", 42), h=340,
             icon="bell_key", font="bahnschrift.ttf", transform=dict(tracking=0.05, jitter=0.013))
    add_sign("hospital", "LÁVESE LAS MANOS", hospital_aspect("LÁVESE LAS MANOS", 30), h=300,
             icon="handwash", icon_accent=(44, 98, 116), font="arialbd.ttf",
             transform=dict(tracking=0.035, jitter=0.012))
    add_sign("hospital", "PROHIBIDO FUMAR", hospital_aspect("PROHIBIDO FUMAR", 28), h=300,
             icon="nosmoking", icon_accent=(158, 36, 32), font="arialbd.ttf",
             transform=dict(tracking=0.035, jitter=0.012))
    add_sign("hospital", "ZONA RESTRINGIDA", hospital_aspect("ZONA RESTRINGIDA", 30), h=320,
             cfg=dict(bg=(190, 180, 160), bg2=(154, 146, 130)),
             icon="warning", icon_accent=(172, 54, 38), font="arialbd.ttf",
             fg=(78, 28, 24), transform=dict(tracking=0.035, jitter=0.014))
    add_sign("hospital", "PLANTA 0", hospital_aspect("PLANTA 0", 34), h=300,
             icon="stairs", font="bahnschrift.ttf", transform=dict(tracking=0.05, jitter=0.012))
    add_sign("hospital", "PLANTA 1", hospital_aspect("PLANTA 1", 26), h=280,
             icon="stairs", font="bahnschrift.ttf", transform=dict(tracking=0.05, jitter=0.012))
    add_sign("hospital", "ESCALERA PLANTA 1", hospital_aspect("ESCALERA PLANTA 1", 16), h=260,
             icon="stairs", font="bahnschrift.ttf", transform=dict(tracking=0.04, jitter=0.012))
    add_sign("hospital", "ASCENSOR 1", hospital_aspect("ASCENSOR 1", 12), h=260,
             icon="elevator", icon_accent=(44, 98, 116), font="bahnschrift.ttf",
             transform=dict(tracking=0.04, jitter=0.012))
    add_sign("hospital", "ASCENSOR 2", hospital_aspect("ASCENSOR 2", 12), h=260,
             icon="elevator", icon_accent=(44, 98, 116), font="bahnschrift.ttf",
             transform=dict(tracking=0.04, jitter=0.012))
    add_sign("hospital", "PLANTA 0", hospital_aspect("PLANTA 0", 12), h=260,
             icon="stairs", font="bahnschrift.ttf", transform=dict(tracking=0.05, jitter=0.012),
             override_key="hospital_small|PLANTA_0")
    add_sign("hospital", "CONSULTA EXTERNA", hospital_aspect("CONSULTA EXTERNA", 30), h=300,
             icon="clipboard", icon_accent=(44, 98, 116), font="bahnschrift.ttf",
             transform=dict(tracking=0.04, jitter=0.012))
    add_sign("hospital", "FARMACIA", hospital_aspect("FARMACIA", 30), h=300,
             icon="pill", icon_accent=(42, 118, 72), font="arialbd.ttf",
             transform=dict(tracking=0.05, jitter=0.013))
    add_sign("hospital", "PLANTA 0", hospital_aspect("PLANTA 0", 34), h=300,
             override_key="hospital|PLANTA_0")

    # ---- Senyalització de direcció (fletxes) --------------------------------
    for style, txt, hh in (("hospital_way", "SALIDA", 280),
                           ("hospital_way", "URGENCIAS", 280),
                           ("hospital_way", "QUIRÓFANO", 280)):
        add_sign(style, txt, 2.32 / 0.40, h=hh, icon="arrow_right", icon_side="right",
                 icon_color=(224, 178, 52), accent=(224, 178, 52),
                 font="bahnschrift.ttf", icon_scale=0.8,
                 transform=dict(tracking=0.05, jitter=0.012))
    add_sign("hospital_ceiling", "URGENCIAS  >>", 2.3 / 0.40, h=280,
             icon="arrows_double", icon_side="right", icon_color=(232, 226, 204),
             font="bahnschrift.ttf", icon_scale=0.78,
             transform=dict(tracking=0.04, jitter=0.012))

    # ---- Ajuntament ----------------------------------------------------------
    civic_items = [
        ("SALÓN DE PLENOS", 26, "columns", "georgiab.ttf"),
        ("OFICINA DE REGISTRO", 24, "clipboard", "georgiab.ttf"),
        ("PLANTA BAJA", 20, "stairs", "georgiab.ttf"),
        ("PLANTA PRIMERA", 20, "stairs", "georgiab.ttf"),
        ("PLANTA SEGUNDA", 20, "stairs", "georgiab.ttf"),
        ("PLANTA TERCERA", 20, "stairs", "georgiab.ttf"),
        ("DESPACHO DEL ALCALDE", 28, "crest", "georgiab.ttf"),
    ]
    for txt, sz, ic, fn in civic_items:
        add_sign("civic", txt, hospital_aspect(txt, sz), h=300, icon=ic, font=fn,
                 transform=dict(tracking=0.045, jitter=0.010, rot=0.9))
    add_sign("civic_way", "SALIDA", 2.32 / 0.40, h=280, icon="arrow_right", icon_side="right",
             icon_color=(230, 204, 140), accent=(230, 204, 140), font="georgiab.ttf",
             icon_scale=0.8, transform=dict(tracking=0.05, jitter=0.012))

    # ---- Església ------------------------------------------------------------
    add_sign("church", "CAPILLA DEL SANTÍSIMO", church_aspect("CAPILLA DEL SANTÍSIMO", 18), h=300,
             icon="gothic_cross", font="ANTQUAB.TTF", transform=dict(tracking=0.04, jitter=0.010, rot=0.8))
    add_sign("church", "SACRISTÍA", church_aspect("SACRISTÍA", 20), h=300,
             icon="chalice", font="ANTQUAB.TTF", transform=dict(tracking=0.05, jitter=0.010, rot=0.9))
    add_sign("church", "CATACUMBAS", church_aspect("CATACUMBAS", 22), h=300,
             icon="arch_cross", font="ANTQUAB.TTF", icon_accent=(196, 148, 62),
             transform=dict(tracking=0.055, jitter=0.010, rot=0.9))

    # ---- Clavegueram ---------------------------------------------------------
    for txt, wd in (("MANTENIMIENTO", 1.9), ("LIMPIEZA", 1.6), ("DECANTACIÓN", 2.0)):
        ic = {"MANTENIMIENTO": "tools", "LIMPIEZA": "drop_waves", "DECANTACIÓN": "drop_waves"}[txt]
        add_sign("sewer", txt, wd / 0.34, h=280, icon=ic, font="impact.ttf", stencil=True,
                 transform=dict(tracking=0.035, jitter=0.014, rot=1.0))

    # ---- Búnker --------------------------------------------------------------
    bunker_items = [
        ("ZONA DE SEGURIDAD", 2.2, 1.0, "radiation"),
        ("ALMACÉN", 1.65, 0.78, "clipboard"),
        ("GENERADORES", 1.85, 0.78, "gear"),
        ("SALA DE CONTROL", 2.2, 0.84, "clipboard"),
    ]
    for txt, wd, hs, ic in bunker_items:
        add_sign("bunker", txt, wd / (0.34 * hs), h=280, icon=ic, stencil=True,
                 font="bahnschrift.ttf", transform=dict(tracking=0.04, jitter=0.013, rot=1.0))
    # El rètol «INHIBIDOR DE DRONES» s'ha retirat: la màquina no porta cartell
    # i el joc no anomena els drons fins que el jugador els descobreix.

    # ---- Motel ---------------------------------------------------------------
    add_sign("motel", "RECEPCIÓN", motel_aspect("RECEPCIÓN", 34), h=340,
             icon="bell_key", transform=dict(tracking=0.05, jitter=0.012), deco="sunburst")
    room_accent = [(38, 100, 102), (102, 36, 36), (196, 150, 52), (64, 92, 112),
                   (104, 52, 86), (48, 104, 76)]
    for num in range(1, 13):
        txt = "HABITACIÓN %d" % num
        acc = room_accent[(num - 1) % len(room_accent)]
        add_sign("motel_room", txt, motel_aspect(txt, 20), h=280,
                 two_line=("HABITACIÓN", str(num)), icon="bell_key" if num % 3 == 1 else "bed",
                 cfg=dict(accent=acc), icon_accent=acc, fg_big=(92, 32, 32),
                 fg2=acc, font_big="impact.ttf", font_small="bahnschrift.ttf",
                 transform=dict(tracking=0.045, jitter=0.012))
    add_sign("motel", "NO MOLESTAR", motel_aspect("NO MOLESTAR", 15), h=260,
             icon="bed", font="GOTHICB.TTF", cfg=dict(bg=(206, 190, 152), bg2=(172, 156, 120)),
             transform=dict(tracking=0.04, jitter=0.012, tilt=1.4))
    add_sign("motel", "PLANTA ALTA", motel_aspect("PLANTA ALTA", 22), h=300,
             icon="stairs", transform=dict(tracking=0.05, jitter=0.012), deco="sunburst")

    # ---- Fàbriques -----------------------------------------------------------
    # títols
    for txt, pal, ic, fn, st in (
        ("CONSERVAS DEL MAR", "conserves", "can", "BOOKOSB.TTF", False),
        ("HIERROS DEL MAR", "hierros", "anvil", "impact.ttf", True),
        ("TEXTILES RUIZ", "textiles", "spool", "georgiab.ttf", False),
    ):
        add_sign("factory", txt, factory_aspect(txt, 42), h=420, cfg=STYLES[pal],
                 icon=ic, font=fn, stencil=st, transform=dict(tracking=0.035, jitter=0.011, rot=0.9))

    factory_items = [
        ("MUELLE DE CARGA", 22, "hanger", None, "cons"),
        ("OFICINA", 20, "clipboard", None, "gen"),
        ("VESTUARIO", 20, "hanger", None, "gen"),
        ("ENLATADO", 26, "can", "conserves", "cons"),
        ("CÁMARA FRÍA", 18, "snowflake", None, "cons"),
        ("FORJA", 26, "flame", "hierros", "hier"),
        ("TALLER DE HIERRO", 18, "tools", "hierros", "hier"),
        ("TELARES", 26, "spool", "textiles", "tex"),
        ("TINTORERÍA", 18, "drop_waves", "textiles", "tex"),
        ("SALIDA", 22, "arrow_right", None, "gen"),
    ]
    for txt, sz, ic, pal, fam in factory_items:
        kw = {}
        if pal:
            kw["cfg"] = STYLES[pal]
        elif fam == "gen":
            kw["cfg"] = STYLES["factory"]
        fn = {"cons": "BOOKOSB.TTF", "hier": "impact.ttf", "tex": "georgiab.ttf"}.get(fam, "bahnschrift.ttf")
        st = fam == "hier"
        if txt == "SALIDA":
            kw["cfg"] = dict(bg=(44, 74, 52), bg2=(30, 54, 38), fg=(226, 218, 188),
                             accent=(180, 200, 150), border=(190, 204, 160), border2=(190, 204, 160))
            fn = "bahnschrift.ttf"
        add_sign("factory", txt, factory_aspect(txt, sz), h=300, icon=ic, font=fn,
                 stencil=st, transform=dict(tracking=0.04, jitter=0.012, rot=1.0), **kw)

    # ---- Taller de fabricació (billboard) -----------------------------------
    add_sign("workshop", "TALLER DE FABRICACIÓN", 2.2 / 0.56, h=300,
             icon="tools", font="bahnschrift.ttf", stencil=True,
             transform=dict(tracking=0.035, jitter=0.012),
             deco="sunburst")

    # ---- Parada de la casa ranchera -----------------------------------------
    render_ranch_sign()

    # ---- Cartell de fusta de la platja --------------------------------------
    render_wood_overlay()

    # ---- Pintat sobre el buc, far, confraria i contenidor -------------------
    painted_items = [
        ("CSCL EUROPA", 5.8, "fish_anchor", "impact.ttf", "painted", True),
        ("TRANS-IBERIANA", 6.6, "anchor", "impact.ttf", "painted", True),
        ("FARO DE EL RASO", 7.0, "village", "georgiab.ttf", "painted_dark", False),
        ("COFRADIA DE PESCADORES", 9.5, "fish_anchor", "BOOKOSB.TTF", "painted", False),
        ("EL RASO", 4.2, "crest", "georgiab.ttf", "painted", False),
    ]
    for txt, asp, ic, fn, st, sten in painted_items:
        add_sign(st, txt, asp, h=260, icon=ic, font=fn, stencil=sten,
                 frame=False, transform=dict(tracking=0.045, jitter=0.014, rot=1.3),
                 extra_rust=1.1)
    # rètol gran del buc, variant de proa
    # (ja cobert per la mateixa clau CSCL EUROPA / TRANS-IBERIANA)

    # ---- Directori de plantes de l'Hospital ---------------------------------
    render_directory()
    # ---- Marcs buits per si cal una textura genèrica -------------------------
    render_fallback()


def render_directory():
    style = "hospital_dir"
    cfg = STYLES[style]
    text = "DIRECTORIO"
    key = "%s|%s" % (style, slug(text))
    aspect = 3.38 / 1.14
    h, w = 340, int(340 * aspect)
    seed = seed_of(key)
    rng = random.Random(seed)
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    draw_border(layer, w, h, "service", cfg, rng)
    # capçalera
    hdr = (max(14, int(w * 0.035)), max(12, int(h * 0.055)), w - max(14, int(w * 0.035)), int(h * 0.23))
    d.rectangle(hdr, fill=cfg["accent"])
    draw_text_charwise(layer, "DIRECTORIO", (hdr[0], hdr[1], hdr[2], hdr[3]),
                       "bahnschrift.ttf", (236, 230, 212), rng, tracking=0.16, jitter=0.005, rot_jit=0.4)
    rows = [
        ("0", "URGENCIAS · QUIRÓFANO · CONSULTAS · FARMACIA", "cross_badge"),
        ("1", "LABORATORIOS · RADIOLOGÍA", "scalpel"),
        ("2", "HOSPITALIZACIÓN", "bed"),
        ("3", "ADMINISTRACIÓN", "clipboard"),
    ]
    y0 = int(h * 0.27)
    rh = (h - y0 - int(h * 0.075)) / float(len(rows))
    for i, (floor, desc, ic) in enumerate(rows):
        yy = y0 + i * rh
        if i % 2 == 1:
            d.rectangle([hdr[0], yy, hdr[2], yy + rh], fill=(255, 255, 255, 16))
        # xip de planta
        bx = hdr[0] + int(h * 0.03)
        by = yy + rh * 0.14
        bs = rh * 0.68
        d.rounded_rectangle([bx, by, bx + bs, by + bs], radius=bs * 0.16, fill=cfg["accent"])
        draw_text_charwise(layer, floor, (bx, by, bx + bs, by + bs), "impact.ttf",
                           (238, 230, 212), rng, tracking=0.0, jitter=0.0, rot_jit=0.0)
        # icona
        ix = bx + bs + h * 0.03
        ic_box = (ix, yy + rh * 0.20, ix + rh * 0.60, yy + rh * 0.80)
        ICONS[ic](d, ic_box, (224, 220, 204), cfg["accent"], rng)
        # text
        tx0 = ic_box[2] + h * 0.03
        draw_text_charwise(layer, desc, (tx0, yy + rh * 0.16, hdr[2] - h * 0.03, yy + rh * 0.84),
                           "arialbd.ttf", (228, 224, 208), rng, tracking=0.025,
                           jitter=0.004, rot_jit=0.3)
    plate = weathered_plate(w, h, cfg, seed, rng)
    im = apply_weather(w, h, layer, plate, cfg, seed, rng, rivets=True, extra_rust=0.9)
    name = key.replace("|", "__").lower()
    meta = _finish(name, key, im, aspect)
    if meta is not None:
        MANIFEST[key] = meta


def render_fallback():
    # Textures genèriques no necessàries: tots els rètols tenen clau pròpia.
    pass


def render_ranch_sign():
    style = "ranch"
    cfg = dict(STYLES[style])
    text = "FRUTAS Y VERDURAS"
    key = "%s|%s" % (style, slug(text))
    aspect = 1.95 / 0.55
    h, w = 320, int(320 * aspect)
    seed = seed_of(key)
    rng = random.Random(seed)
    # tauler de fusta amb forma escalonada / cantonades rosegades
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    # fusta de posts horitzontals
    wood = draw_wood_board(w, h, rng, base=(142, 106, 68), plank_count=3, vertical=False)
    arr = np.asarray(wood, dtype=np.float32) / 255.0
    n = fbm(h, w, seed + 5, (4, 8, 16, 32))
    arr *= (0.84 + 0.32 * n[..., None])
    plate = np.clip(arr, 0, 1)
    # marc pintat i decoració
    d.rounded_rectangle([10, 10, w - 10, h - 10], radius=12, outline=cfg["border"], width=8)
    d.rounded_rectangle([24, 24, w - 24, h - 24], radius=8, outline=cfg["border2"], width=4)
    icon_box = (int(w * 0.055), int(h * 0.22), int(w * 0.19), int(h * 0.78))
    icon_basket(d, icon_box, cfg["accent"], (194, 146, 48), rng)
    tx0 = icon_box[2] + int(w * 0.02)
    draw_text_charwise(layer, text, (tx0, int(h * 0.17), int(w * 0.94), int(h * 0.83)),
                       "Inkfree.ttf", cfg["fg"], rng, tracking=0.02, jitter=0.02,
                       rot_jit=2.0, stroke=2, stroke_fill=cfg["accent"])
    # fruits addicionals a les cantonades
    for (fx, fy, col) in ((w * 0.925, h * 0.20, (176, 58, 44)), (w * 0.89, h * 0.80, (196, 146, 46)),
                          (w * 0.955, h * 0.52, (96, 132, 66))):
        rr = h * 0.065
        d.ellipse([fx - rr, fy - rr, fx + rr, fy + rr], fill=col)
        d.line([fx, fy - rr, fx + rr * 0.5, fy - rr * 1.5], fill=(74, 52, 34), width=4)
    im = apply_weather(w, h, layer, plate, cfg, seed, rng, rivets=False, extra_rust=0.7)
    # forats de corda
    im = im.convert("RGBA")
    dd = ImageDraw.Draw(im)
    for hx in (int(w * 0.06), int(w * 0.94)):
        dd.ellipse([hx - 9, int(h * 0.13) - 9, hx + 9, int(h * 0.13) + 9], fill=(20, 14, 10, 255))
        dd.ellipse([hx - 5, int(h * 0.13) - 5, hx + 5, int(h * 0.13) + 5], fill=(0, 0, 0, 0))
    # cantonades rosegades / alpha erosionat
    arr = np.asarray(im, dtype=np.float32) / 255.0
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    edge = np.minimum.reduce([xx, yy, w - 1 - xx, h - 1 - yy])
    chip = np.clip((fbm(h, w, seed + 31, (8, 16, 32, 64)) - 0.42) * 5.0, 0, 1)
    arr[..., 3] *= np.clip(edge / 8.0, 0, 1) * (1.0 - 0.9 * np.clip(chip - (1.0 - np.clip(edge / 50.0, 0, 1)) * 0.5, 0, 1))
    # cantonada superior dreta trencada (triangle de ~55 px)
    cut = (xx - (w - 58.0)) + (58.0 - yy) + (fbm(h, w, seed + 33, (8, 16)) - 0.5) * 24.0
    arr[..., 3] *= 1.0 - np.clip(cut / 9.0, 0, 1)
    # vora inferior esfilagarsada
    arr[..., 3] *= np.clip((h - yy) / 6.0, 0, 1) * 0.5 + 0.5
    im = Image.fromarray((np.clip(arr, 0, 1) * 255).astype(np.uint8), "RGBA")
    name = key.replace("|", "__").lower()
    meta = _finish(name, key, im, aspect)
    if meta is not None:
        MANIFEST[key] = meta


def render_wood_overlay():
    style = "wood_overlay"
    cfg = dict(STYLES[style])
    text = "PLAYA DEL CAMPO"
    key = "%s|%s" % (style, slug(text))
    aspect = 3.02 / 0.74
    h, w = 300, int(300 * aspect)
    seed = seed_of(key)
    rng = random.Random(seed)
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    # pintura que queda a la fusta: marc irregular, text i peix
    draw_border(layer, w, h, "rustic", cfg, rng)
    icon_box = (int(w * 0.06), int(h * 0.18), int(w * 0.20), int(h * 0.82))
    icon_fish_anchor(d, icon_box, cfg["fg"], cfg["border2"], rng)
    draw_text_charwise(layer, text, (icon_box[2] + int(w * 0.015), int(h * 0.14), int(w * 0.95), int(h * 0.86)),
                       "BOOKOSB.TTF", cfg["fg"], rng, tracking=0.05, jitter=0.015, rot_jit=1.6,
                       stroke=3, stroke_fill=cfg["border2"])
    res = apply_weather(w, h, layer, None, cfg, seed, rng, rivets=False, extra_rust=0.5)
    # pintura que falti per grans zones (fusta vista), sense menjar-se el text
    arr = np.asarray(res, dtype=np.float32)
    missing = np.clip((fbm(h, w, seed + 41, (4, 8, 16, 32)) - 0.56) * 5.0, 0, 1)
    arr[..., 3] *= (1.0 - 0.55 * missing)
    # clivells verticals on la pintura ha saltat
    arr[..., 3] *= np.clip((fbm(h, w, seed + 43, (24, 48)) - 0.15) * 4.0, 0.25, 1)
    res = np.clip(arr, 0, 1)
    im = Image.fromarray((res * 255).astype(np.uint8), "RGBA")
    name = key.replace("|", "__").lower()
    meta = _finish(name, key, im, aspect)
    if meta is not None:
        MANIFEST[key] = meta


# ============================================================================
#  Execució
# ============================================================================

def main():
    print("Generant cartells a %s" % OUT)
    build_catalog()
    if ONLY:
        # en mode filtre es refà el manifest amb el que ja existeix
        mp = os.path.join(OUT, "manifest.json")
        old = {}
        if os.path.exists(mp):
            try:
                old = json.load(open(mp, encoding="utf-8"))
            except Exception:
                old = {}
        old.update(MANIFEST)
        MANIFEST.clear()
        MANIFEST.update(old)
    mp = os.path.join(OUT, "manifest.json")
    json.dump(dict(sorted(MANIFEST.items())), open(mp, "w", encoding="utf-8"), indent=1, ensure_ascii=False)
    print("Manifest: %d cartells" % len(MANIFEST))


if __name__ == "__main__":
    main()
