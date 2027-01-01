"""Pinta els rètols de l'Hospital Universitari de Terrassa, amb el text ja compost, i la bandera de Terra Lliure.

    python assets/models/hospital_universitari_source/paint_hut.py [placa totem bandera]     (des de `fib/`; cal Pillow i numpy)

Surten a `assets/materials/hospital_universitari/` com a `<nom>_color.png`, `<nom>_normal.png` i `<nom>_orm.png`.
No és a `tools/make_signs.py` perquè aquell fa els cartells en castellà d'El Raso amb fonts del Windows; aquí
el català va primer i gros, el castellà a sota i petit, i la lletra és la Barlow del joc (llicència OFL).
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ASSETS = os.path.normpath(os.path.join(HERE, "..", ".."))
OUT = os.path.join(ASSETS, "materials", "hospital_universitari")
BLUE, TEAL, WHITE, RED = (24, 54, 82), (52, 112, 116), (222, 221, 210), (156, 38, 32)


def font(weight, size):
    return ImageFont.truetype(os.path.join(ASSETS, "fonts", "Barlow-%s.ttf" % weight), size)


def noise(rng, w, h, *cells):
    """Soroll suau de diverses mides, entre 0 i 1."""
    out = np.zeros((h, w))
    for n in cells:
        small = Image.fromarray((rng.random((max(2, n * h // w + 2), n + 2)) * 255).astype(np.uint8))
        out += np.asarray(small.resize((w, h), Image.BICUBIC), float) / 255
    return (out - out.min()) / (out.max() - out.min())


def cross(d, x, y, s, color):
    """Creu sanitària de braços iguals, centrada a (x, y)."""
    for a, b in ((s, s * 0.34), (s * 0.34, s)):
        d.rectangle((x - a, y - b, x + a, y + b), fill=color)


def arrow(d, x, y, s, way, color):
    """Fletxa cap a la dreta (1), l'esquerra (-1) o endavant (0)."""
    if way == 0:
        pts = [(0, -1), (0.8, -0.1), (0.28, -0.1), (0.28, 1), (-0.28, 1), (-0.28, -0.1), (-0.8, -0.1)]
    else:
        pts = [(way, 0), (way * 0.1, 0.8), (way * 0.1, 0.28), (-way, 0.28), (-way, -0.28), (way * 0.1, -0.28), (way * 0.1, -0.8)]
    d.polygon([(x + a * s, y + b * s) for a, b in pts], fill=color)


def placa():
    """Placa de paret de 4:1."""
    img = Image.new("RGB", (2048, 512), WHITE)
    d = ImageDraw.Draw(img)
    d.rectangle((0, 0, 430, 512), fill=BLUE)
    d.rectangle((430, 0, 446, 512), fill=TEAL)
    cross(d, 215, 256, 128, WHITE)
    d.text((510, 196), "Hospital Universitari", font=font("SemiBold", 150), fill=BLUE, anchor="ls")
    d.text((510, 346), "de Terrassa", font=font("SemiBold", 150), fill=BLUE, anchor="ls")
    d.text((514, 438), "Hospital Universitario de Terrassa", font=font("Medium", 62), fill=TEAL, anchor="ls")
    return img, [(24, 24), (2024, 24), (24, 488), (2024, 488)]


ROWS = ((1, "Urgències", "Urgencias", RED), (0, "Entrada principal", "Entrada principal", None),
        (0, "Consultes externes", "Consultas externas", None), (-1, "Hospitalització", "Hospitalización", None),
        (-1, "Aparcament", "Aparcamiento", None))


def totem():
    """Cara del tòtem de l'entrada del recinte, d'1:2."""
    img = Image.new("RGB", (1024, 2048), BLUE)
    d = ImageDraw.Draw(img)
    cross(d, 168, 190, 92, WHITE)
    for i, line in enumerate(("Hospital", "Universitari", "de Terrassa")):
        d.text((76, 452 + 134 * i), line, font=font("SemiBold", 146), fill=WHITE, anchor="ls")
    d.text((80, 812), "Hospital Universitario de Terrassa", font=font("Medium", 54), fill=(150, 186, 186), anchor="ls")
    d.rectangle((0, 872, 1024, 886), fill=TEAL)
    for i, (way, cat, cas, back) in enumerate(ROWS):
        y = 886 + 210 * i
        if back:
            d.rectangle((0, y, 1024, y + 210), fill=back)
        elif i > 1:
            d.rectangle((76, y, 948, y + 4), fill=(70, 98, 122))
        arrow(d, 138, y + 104, 50, way, WHITE)
        twice = cat != cas
        d.text((250, y + (112 if twice else 132)), cat, font=font("SemiBold", 82), fill=WHITE, anchor="ls")
        if twice:
            d.text((252, y + 172), cas, font=font("Medium", 50), fill=(196, 208, 208), anchor="ls")
    return img, [(30, 30), (994, 30), (30, 2018), (994, 2018)]


def age(img, screws, seed):
    """Un segle i mig a la intempèrie: pintura menjada pel sol, saltada a les vores, regalims i pols. El text es llegeix."""
    rng = np.random.default_rng(seed)
    w, h = img.size
    rgb = np.asarray(img, float) / 255
    y, x = np.mgrid[0:h, 0:w]
    sun = noise(rng, w, h, 3, 7)[..., None]
    rgb = rgb * (1 - 0.20 * sun) + np.array((0.62, 0.60, 0.54)) * 0.20 * sun
    fine = noise(rng, w, h, 60, 140, 300)
    patch = noise(rng, w, h, 9, 24, 60)
    edge = np.minimum(np.minimum(x, w - 1 - x), np.minimum(y, h - 1 - y)) / 90.0
    # Pintura saltada: sobretot a les vores; a dins, només picades petites
    bare = np.clip((patch * 0.55 + fine * 0.45 - 0.66 - np.clip(edge, 0, 1) * 0.13) / 0.025, 0, 1)
    streak = np.zeros((h, w))
    for sx, sy in screws:
        drop = rng.uniform(0.10, 0.24) * 2048
        t = np.clip((y - sy) / drop, 0, 1) * (y > sy)
        streak = np.maximum(streak, (1 - t) * (y > sy) * np.exp(-((x - sx - 3 * np.sin(y / 37)) / (9 + 9 * t)) ** 2))
    runs = np.repeat(noise(rng, w, 8, 90, 240)[:1], h, 0)
    grime = np.clip(runs - 0.52, 0, 1) * 0.9 * (0.35 + 0.65 * noise(rng, w, h, 5, 12)) + np.clip(1 - (h - y) / 170.0, 0, 1) * 0.35 * (0.5 + fine)
    rust = np.array((0.30, 0.155, 0.075)) * (0.7 + 0.6 * fine[..., None])
    rgb = rgb * (0.90 + 0.14 * fine[..., None])
    rgb = rgb * (1 - bare[..., None]) + rust * bare[..., None]
    rgb = rgb * (1 - 0.62 * streak[..., None]) + np.array((0.27, 0.15, 0.08)) * 0.62 * streak[..., None]
    grime = np.clip(grime, 0, 0.6)[..., None]
    rgb = rgb * (1 - grime) + np.array((0.16, 0.14, 0.11)) * grime
    height = fine * 0.25 - bare * 1.5
    for sx, sy in screws:  # cargols de cap rodó
        r = np.hypot(x - sx, y - sy) / 13.0
        cap = np.clip((1 - r) * 8, 0, 1)
        rgb = rgb * (1 - cap[..., None]) + np.array((0.42, 0.40, 0.37)) * cap[..., None]
        height += np.sqrt(np.clip(1 - r * r, 0, 1)) * 5
    soft = (height * 4 + np.roll(height, 1, 0) + np.roll(height, -1, 0) + np.roll(height, 1, 1) + np.roll(height, -1, 1)) / 8
    gy, gx = np.gradient(soft)
    nm = np.dstack([-gx * 1.4, gy * 1.4, np.ones_like(gx)])
    nm = nm / np.linalg.norm(nm, axis=2, keepdims=True) * 0.5 + 0.5
    rough = np.clip(0.42 + 0.22 * sun[..., 0] + 0.38 * bare + 0.25 * grime[..., 0] + 0.1 * fine, 0, 1)
    return rgb, nm, np.dstack([1 - 0.3 * bare, rough, np.zeros_like(rough)])


# Emblema de Terra Lliure sobre una quadrícula de 270 × 216, mesurat de la bandera que va passar l'usuari.
EMBLEM = (
    [(100, 55), (108, 63), (108, 117), (121, 117), (121, 125), (104.7, 125), (100, 120)],                       # pal de la t
    [(92, 73), (118, 73), (129, 84), (129, 132), (137, 132), (140, 129), (140, 84), (148, 76.3), (148, 129), (151, 132),
     (169, 132), (169, 140), (152.7, 140), (148.5, 135.5), (144.4, 140), (125.7, 140), (121, 135.3), (121, 81), (92, 81)],   # barra de la t, u i peu de la l
    [(169, 55), (169, 121), (161, 121), (161, 63)],                                                             # l
)
STROKES = {     # lletres de pal, en una caixa d'1 d'alt: polilínies i amplada
    "T": ([[(0, 1), (0.72, 1)], [(0.36, 1), (0.36, 0)]], 0.72), "E": ([[(0.56, 1), (0, 1), (0, 0), (0.56, 0)], [(0, 0.5), (0.44, 0.5)]], 0.58),
    "R": ([[(0, 0), (0, 1), (0.4, 1), (0.54, 0.95), (0.62, 0.84), (0.62, 0.70), (0.54, 0.59), (0.4, 0.54), (0.16, 0.54), (0.64, 0)]], 0.64),
    "A": ([[(0, 0), (0.44, 1), (0.84, 0)], [(0.18, 0.34), (0.68, 0.34)]], 0.84), "L": ([[(0, 1), (0, 0), (0.52, 0)]], 0.52), "I": ([[(0, 1), (0, 0)]], 0.02),
    "U": ([[(0, 1), (0, 0.3), (0.06, 0.12), (0.18, 0.02), (0.34, 0), (0.5, 0.02), (0.62, 0.12), (0.68, 0.3), (0.68, 1)]], 0.68),
}


def bandera():
    """Bandera groga de Terra Lliure (5:4), tenyida a mà: sol, pols, regalims i la vora del vol esfilagarsada pel vent."""
    w, h = 2700, 2160
    k = w / 270
    mask = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(mask)
    for shape in EMBLEM:
        d.polygon([(x * k, y * k) for x, y in shape], fill=255)
    star = [(134.5 + r * np.sin(np.pi * i / 5), 59.3 - r * np.cos(np.pi * i / 5)) for i in range(10) for r in (12.4 if i % 2 == 0 else 4.8,)]
    d.polygon([(x * k, y * k) for x, y in star], fill=255)
    gap, size = 5.6, 17.0
    text = "TERRA LLIURE"
    wide = sum(13.0 if c == " " else STROKES[c][1] * size + gap for c in text) - gap
    x = 135 - wide / 2
    for c in text:
        if c == " ":
            x += 13.0
            continue
        for line in STROKES[c][0]:
            pts = [((x + a * size + (b - 0.5) * 1.3) * k, (182 - b * size) * k) for a, b in line]
            d.line(pts, fill=255, width=int(2.3 * k), joint="curve")
        x += STROKES[c][1] * size + gap
    mask = np.asarray(mask.resize((1280, 1024), Image.LANCZOS), float)[..., None] / 255
    h, w = 1024, 1280
    rng = np.random.default_rng(77)
    fine, patch, big = noise(rng, w, h, 160, 320), noise(rng, w, h, 9, 24, 60), noise(rng, w, h, 3, 6)
    yellow, red = np.array((0.86, 0.69, 0.075)), np.array((0.60, 0.055, 0.045))
    ink = mask * (1 - 0.55 * np.clip((patch * 0.6 + fine * 0.4 - 0.62) / 0.1, 0, 1)[..., None])      # tinta menjada
    rgb = yellow * (1 - ink) + red * ink
    sun = (0.30 * big)[..., None]
    rgb = rgb * (1 - sun) + np.array((0.80, 0.74, 0.55)) * sun
    weave = 0.5 + 0.5 * np.sin(np.arange(w) * 1.9)[None, :] * np.sin(np.arange(h) * 1.9)[:, None]
    rgb *= (0.88 + 0.09 * fine + 0.06 * weave)[..., None]
    y, x = np.mgrid[0:h, 0:w]
    runs = np.repeat(noise(rng, w, 8, 60, 160)[:1], h, 0)
    dirt = np.clip(runs - 0.55, 0, 1) * 0.9 * (y / h) + np.clip((x / w - 0.86) / 0.14, 0, 1) * 0.35 * patch + np.clip((patch - 0.68) / 0.3, 0, 1) * 0.4
    dirt = np.clip(dirt, 0, 0.55)[..., None]
    rgb = rgb * (1 - dirt) + np.array((0.24, 0.17, 0.09)) * dirt
    for u in (0.018, 0.982):      # costures
        rgb *= (1 - 0.25 * np.exp(-(((x / w) - u) * w / 2.0) ** 2))[..., None]
    return rgb


def main():
    os.makedirs(OUT, exist_ok=True)
    for seed, fn in enumerate((placa, totem)):
        if len(sys.argv) > 1 and fn.__name__ not in sys.argv[1:]:
            continue
        for slot, data in zip(("color", "normal", "orm"), age(*fn(), 41 + seed)):
            path = os.path.join(OUT, "%s_%s.png" % (fn.__name__, slot))
            Image.fromarray((np.clip(data, 0, 1) * 255).astype(np.uint8)).save(path, optimize=True)
        print("PINTAT", fn.__name__)
    if len(sys.argv) < 2 or "bandera" in sys.argv[1:]:
        flat = Image.fromarray((np.clip(bandera(), 0, 1) * 255).astype(np.uint8))
        flat.save(os.path.join(OUT, "bandera_terra_lliure_color.png"), optimize=True)
        print("PINTAT bandera")


if __name__ == "__main__":
    main()
