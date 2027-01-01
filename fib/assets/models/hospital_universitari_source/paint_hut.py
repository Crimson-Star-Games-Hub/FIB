"""Pinta els rètols de l'Hospital Universitari de Terrassa, amb el text ja compost.

    python assets/models/hospital_universitari_source/paint_hut.py [placa totem]     (des de `fib/`; cal Pillow i numpy)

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


def main():
    os.makedirs(OUT, exist_ok=True)
    for seed, fn in enumerate((placa, totem)):
        if len(sys.argv) > 1 and fn.__name__ not in sys.argv[1:]:
            continue
        for slot, data in zip(("color", "normal", "orm"), age(*fn(), 41 + seed)):
            path = os.path.join(OUT, "%s_%s.png" % (fn.__name__, slot))
            Image.fromarray((np.clip(data, 0, 1) * 255).astype(np.uint8)).save(path, optimize=True)
        print("PINTAT", fn.__name__)


if __name__ == "__main__":
    main()
