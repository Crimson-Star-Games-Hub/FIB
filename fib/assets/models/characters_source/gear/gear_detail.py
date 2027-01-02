"""Textures de detall de l'equipament: el que fa que un cuir sembli cuir.

  python gear/gear_detail.py [leather|metal|rubber|polymer ...]

Les textures d'ambientCG tenen el color bo però de prop són gairebé llises, i les
peces semblaven de cera. Aquí es fan quatre mapes que es repeteixen sense costura:
  R, G  relleu (normal X i Y)      B  fondària (1 a dalt, 0 al fons d'una esquerda)
  A     fregades i ratllades
Surten a `assets/materials/gear/<nom>_detail.png` i els llegeix `character_gear.gdshader`.
Obra pròpia, sense llicència externa. Només cal numpy, scipy i Pillow.
"""
import os
import sys

import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates
from scipy.spatial import cKDTree

OUT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "materials", "gear"))
SIZE = 1024
rng = np.random.default_rng(11)
Y, X = np.mgrid[0:SIZE, 0:SIZE] / SIZE


def noise(freq, slope=1.0, stretch=(1.0, 1.0)):
    """Soroll periòdic de mitjana 0 i desviació 1, amb el gra a `freq` cicles."""
    f = np.fft.fftfreq(SIZE) * SIZE
    r = np.hypot(f[:, None] * stretch[1], f[None, :] * stretch[0])
    band = np.exp(-(np.log(np.maximum(r, 1e-3) / freq) / 0.55) ** 2) + np.where(r > freq, (freq / np.maximum(r, 1)) ** (1 + slope), 0) * 0.6
    band[0, 0] = 0
    out = np.fft.ifft2(np.fft.fft2(rng.standard_normal((SIZE, SIZE))) * band).real
    return out / out.std()


def warp(img, amount, freq):
    dx, dy = noise(freq) * amount, noise(freq) * amount
    return map_coordinates(img, [(Y * SIZE + dy) % SIZE, (X * SIZE + dx) % SIZE], order=1, mode="wrap")


def cells(count, warped=0.0, freq=8):
    """Distància a la primera i a la segona cel·la, en unitats de cel·la."""
    side = int(round(count ** 0.5))
    g = (np.stack(np.meshgrid(np.arange(side), np.arange(side)), -1).reshape(-1, 2) + rng.uniform(0.08, 0.92, (side * side, 2))) / side
    p = np.stack([X, Y], -1)
    if warped:
        p = p + np.stack([noise(freq), noise(freq)], -1) * warped
    dist, _i = cKDTree(g, boxsize=1.0).query((p % 1.0).reshape(-1, 2), k=2)
    return dist[:, 0].reshape(SIZE, SIZE) * side, dist[:, 1].reshape(SIZE, SIZE) * side


def ramp(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def ridges(freq, width, stretch=(1.0, 1.0), bend=10):
    """Línies fines i sinuoses: on un soroll passa per zero."""
    n = warp(noise(freq, 1.6, stretch), bend, 10)
    gy, gx = np.gradient(n)
    return np.exp(-(n / (np.hypot(gx, gy) + 1e-3) / width) ** 2)


def scratches(count, length, seed_bend=0.2):
    """Ratllades rectes, periòdiques, de força desigual."""
    out = np.zeros((SIZE, SIZE))
    for _ in range(count):
        n = int(rng.uniform(0.15, 1.0) * length)
        a = rng.uniform(0, np.pi) if rng.random() < 0.6 else rng.normal(0.5, 0.25)
        t = np.arange(n)
        bend = rng.normal(0, seed_bend) * (t / max(n, 1)) ** 2 * n * 0.3
        x = rng.uniform(0, SIZE) + t * np.cos(a) - bend * np.sin(a)
        y = rng.uniform(0, SIZE) + t * np.sin(a) + bend * np.cos(a)
        v = rng.uniform(0.25, 1.0) * np.sin(np.pi * t / max(n, 1)) ** 0.5
        np.maximum.at(out, (y.astype(int) % SIZE, x.astype(int) % SIZE), v)
    return np.clip(gaussian_filter(out, 0.7, mode="wrap") * 2.0, 0, 1)


def leather():
    """Rajola de 30 cm: gra de còdol, plecs d'ús i clivelles."""
    near, far = cells(150 ** 2, 0.0012, 20)
    pebble = ramp(0.0, 0.42, far - near) * (0.80 + 0.20 * noise(60).clip(-2, 2) / 2)
    worn = ramp(-0.6, 1.3, noise(4))                 # On el gra s'ha allisat.
    place = ramp(-0.5, 1.0, noise(3))
    fold = gaussian_filter(np.maximum(ridges(7, 3.4) * place, ridges(13, 2.0, (1.0, 2.2), 16) * ramp(-0.1, 1.2, noise(4)) * 0.75), 1.0, mode="wrap")
    crack = ridges(26, 1.1, bend=8) * ramp(0.3, 1.5, noise(5))
    height = pebble * (1.0 - 0.55 * worn) * 1.15 - fold * 3.2 - crack * 1.6 + noise(5) * 1.2 + noise(12) * 0.7
    cavity = 1.0 - np.clip(fold * 0.85 + crack * 0.7 + (1 - pebble) * 0.38 * (1 - 0.6 * worn), 0, 1)
    scuff = np.clip(ramp(0.2, 1.7, noise(5)) * ramp(-0.4, 1.0, noise(40)) * 0.75 + gaussian_filter(fold, 5, mode="wrap") * 0.9 * (1 - fold) + scratches(160, 90) * 0.9, 0, 1)
    return height, cavity, scuff, 1.0


def metal():
    """Rajola de 40 cm: cops de martell, picades i ratllades."""
    near, _far = cells(15 ** 2, 0.006, 6)
    hammer = -np.exp(-(near / 0.52) ** 2) * ramp(-0.9, 0.8, noise(4))
    near2, _f = cells(46 ** 2, 0.002, 10)
    pits = np.exp(-(near2 / 0.16) ** 2) * ramp(0.1, 1.2, noise(6))
    lines = scratches(420, 210, 0.1)
    grit = noise(150)
    height = gaussian_filter(hammer, 2, mode="wrap") * 15 + noise(5) * 1.6 - pits * 1.5 - lines * 0.9 + grit * 0.10
    cavity = 1.0 - np.clip(pits * 0.8 + ramp(0.7, 2.4, noise(24)) * 0.5, 0, 1)
    return height, cavity, np.clip(lines + ramp(1.0, 2.4, noise(30)) * 0.4, 0, 1), 0.8


def rubber():
    """Rajola de 20 cm: cautxú ressec, amb clivelles i fregades de carretera."""
    near, far = cells(34 ** 2, 0.008, 12)
    crack = (1.0 - ramp(0.02, 0.10, far - near)) * ramp(-0.2, 1.1, noise(4))
    grit = noise(120)
    scrape = ramp(0.6, 2.2, noise(70, 1.0, (0.10, 1.0))) * ramp(-0.3, 1.0, noise(4))
    height = -crack * 2.4 + grit * 0.28 + noise(18) * 0.9 - scrape * 0.6
    return height, 1.0 - np.clip(crack, 0, 1), np.clip(scrape * 0.8 + ramp(0.8, 2.2, noise(9)) * 0.5, 0, 1), 1.0


def polymer():
    """Rajola de 25 cm: plàstic granulat amb ratllades de cops."""
    near, _far = cells(170 ** 2)
    grain = 1.0 - ramp(0.15, 0.65, near)
    lines = scratches(300, 190, 0.15)
    rubbed = ramp(0.5, 1.8, noise(5)) * ramp(-0.6, 0.9, noise(50))
    height = grain * 0.55 * (1 - rubbed) - lines * 1.1
    return height, 1.0 - np.clip((1 - grain) * 0.15 + lines * 0.25, 0, 1), np.clip(lines * 0.9 + rubbed * 0.45, 0, 1), 1.0


def save(name, height, cavity, scuff, strength):
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * 0.5 * strength
    dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * 0.5 * strength
    n = np.stack([-dx, dy, np.ones_like(dx)], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    out = np.dstack([n[..., 0] * 0.5 + 0.5, n[..., 1] * 0.5 + 0.5, cavity, scuff])
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray(np.round(np.clip(out, 0, 1) * 255).astype("u1"), "RGBA").save(os.path.join(OUT, name + "_detail.png"), optimize=True)
    print("DETALL %s: pendent mitjà %.2f, fons %.2f, fregat %.2f" % (name, np.hypot(dx, dy).mean(), cavity.mean(), scuff.mean()))


KINDS = {"leather": leather, "metal": metal, "rubber": rubber, "polymer": polymer}

if __name__ == "__main__":
    for kind in sys.argv[1:] or KINDS:
        save(kind, *KINDS[kind]())
