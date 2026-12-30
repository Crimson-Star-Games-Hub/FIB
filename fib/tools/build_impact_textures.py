"""Textures dels impactes i del fum: bales a cada material, sang, fum i fogonada.

Obra pròpia, només amb `numpy` (el desa Blender, perquè no cal Pillow):
  blender -b --factory-startup --python tools/build_impact_textures.py
"""
import os

import bpy
import numpy as np

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "materials"))
HOLE = 256
PUFF = 256


def smooth(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def noise(size, seed, power=1.9, low=1.0):
    """Soroll fractal periòdic (0..1) a partir de l'espectre."""
    rng = np.random.default_rng(seed)
    f = np.fft.fftfreq(size) * size
    r = np.hypot(*np.meshgrid(f, f))
    amp = np.where(r >= low, 1.0 / np.maximum(r, 1) ** power, 0)
    n = np.fft.ifft2(amp * np.exp(2j * np.pi * rng.random((size, size)))).real
    n = (n - n.mean()) / n.std()
    return np.clip(n * 0.22 + 0.5, 0, 1)


def grid(size):
    a = (np.arange(size) + 0.5) / size * 2 - 1
    x, y = np.meshgrid(a, a)
    return x, y, np.hypot(x, y), np.arctan2(y, x)


def ring_noise(angle, seed, terms=9):
    """Vora irregular: un valor per angle, sense costura."""
    rng = np.random.default_rng(seed)
    out = np.zeros_like(angle)
    for k in range(2, 2 + terms):
        out += np.sin(angle * k + rng.random() * 6.28) * rng.uniform(0.4, 1.0) / k ** 0.6
    return out / 2.2


def save(name, rgb, alpha, folder):
    h, w = alpha.shape
    px = np.dstack([rgb, alpha]).astype(np.float32)[::-1]
    img = bpy.data.images.new(name, w, h, alpha=True)
    img.alpha_mode = "CHANNEL_PACKED"
    img.pixels.foreach_set(np.clip(px, 0, 1).ravel())
    img.filepath_raw = os.path.join(ROOT, folder, name + ".png")
    img.file_format = "PNG"
    img.save()
    print(name, w, h)


def normal_map(height, strength):
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * strength
    dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * strength
    n = np.dstack([-dx, dy, np.ones_like(height)])
    return n / np.linalg.norm(n, axis=2, keepdims=True) * 0.5 + 0.5


def grey(v, tint=(1, 1, 1)):
    return np.dstack([v * t for t in tint])


def hole(name, rgb, alpha, height, strength):
    save("impact_" + name, rgb, alpha, "decals")
    save("impact_" + name + "_n", normal_map(height, strength), alpha, "decals")


def build_holes():
    x, y, r, a = grid(HOLE)
    fine, wide = noise(HOLE, 3, 1.2), noise(HOLE, 5, 1.9)
    # Pedra: cràter escantellat, clar per dins, amb el forat fosc al mig.
    edge = 0.60 + 0.16 * ring_noise(a, 11)
    crater = 1 - smooth(r, edge - 0.07, edge + 0.03)
    core = 1 - smooth(r, 0.13, 0.24 + 0.04 * ring_noise(a, 12))
    tone = (0.60 + 0.30 * fine + 0.12 * wide) * (1 - 0.90 * core) * (0.72 + 0.28 * smooth(r, 0.1, 0.55))
    halo = (1 - smooth(r, 0.4, 0.95)) * 0.28
    alpha = np.maximum(crater, halo * wide * 1.6)
    hole("stone", grey(np.where(crater > 0.3, tone, 0.32)), alpha,
         -0.9 * crater * (1 - smooth(r, 0, 0.62)) + 0.10 * fine * crater, 26)
    # Metall: forat rodó amb la vora doblegada i brillant, i pintura saltada.
    edge = 0.30 + 0.02 * ring_noise(a, 21)
    inside = 1 - smooth(r, edge - 0.02, edge + 0.02)
    lip = np.exp(-((r - edge - 0.06) / 0.05) ** 2)
    chipped = 1 - smooth(r, 0.46 + 0.12 * ring_noise(a, 22), 0.52 + 0.12 * ring_noise(a, 22))
    tone = (0.42 + 0.30 * lip + 0.10 * fine) * (1 - 0.95 * inside)
    hole("metal", grey(tone, (1.0, 0.98, 0.95)), chipped, lip * 0.5 - inside * 0.7, 30)
    # Fusta: forat petit amb estelles al llarg de la veta (vertical).
    stretch = np.hypot(x * 1.9, y * 0.72)
    split = 0.36 + 0.24 * np.abs(ring_noise(a * 1.0, 31)) + 0.10 * noise(HOLE, 8, 1.0)
    torn = 1 - smooth(stretch, split - 0.03, split + 0.05)
    core = 1 - smooth(r, 0.13, 0.20)
    fibre = np.tile(noise(HOLE, 9, 0.7)[0], (HOLE, 1))
    tone = (0.62 + 0.35 * (fibre - 0.5) * 2) * (1 - 0.94 * core)
    hole("wood", grey(tone, (1.0, 0.80, 0.56)), torn, torn * 0.3 * fibre - core * 0.8, 24)
    # Vidre: esquerdes radials i anelles al voltant del forat.
    rng = np.random.default_rng(41)
    cracks = np.zeros_like(r)
    for k in range(13):
        at = k / 13 * 2 * np.pi + rng.uniform(-0.2, 0.2)
        bend = at + 0.045 * np.sin(r * rng.uniform(4, 9) + k)
        d = np.abs((a - bend + np.pi) % (2 * np.pi) - np.pi) * r
        cracks = np.maximum(cracks, (1 - smooth(d, 0.003, 0.014)) * (1 - smooth(r, rng.uniform(0.5, 0.8), 0.98)))
    for at in (0.28, 0.46):
        ring = np.abs(r - at - 0.03 * ring_noise(a, int(at * 100)))
        cracks = np.maximum(cracks, (1 - smooth(ring, 0.003, 0.012)) * (wide > 0.42) * 0.8)
    core = 1 - smooth(r, 0.09, 0.13)
    frost = (1 - smooth(r, 0.10, 0.34)) * 0.6 * fine
    hole("glass", grey(np.where(core > 0.5, 0.03, 0.86)), np.clip(np.maximum(cracks, frost) + core, 0, 1),
         cracks * 0.4, 14)


def build_blood():
    """Esquitxada: taca central, raigs i gotes soltes."""
    size = 512
    x, y, r, a = grid(size)
    rng = np.random.default_rng(77)
    field = 0.34 + 0.10 * ring_noise(a, 71) - r
    for _ in range(26):
        at, far = rng.uniform(0, 2 * np.pi), rng.uniform(0.30, 0.86)
        size_drop = rng.uniform(0.012, 0.05) * (1.25 - far)
        dx, dy = x - np.cos(at) * far, y - np.sin(at) * far
        along = dx * np.cos(at) + dy * np.sin(at)
        across = -dx * np.sin(at) + dy * np.cos(at)
        field = np.maximum(field, size_drop - np.hypot(along * 0.42, across))
    alpha = smooth(field, -0.004, 0.012)
    thick = smooth(field, 0.0, 0.10)
    tone = 0.9 - 0.45 * thick + 0.14 * (noise(size, 6, 1.6) - 0.5)
    save("blood_splat", grey(tone, (0.24, 0.012, 0.009)), alpha * (0.80 + 0.2 * thick), "decals")


def build_puffs():
    """Quatre bafarades (2x2): la matèria surt del soroll i la vora es desfà."""
    sheet_c, sheet_a = np.zeros((PUFF * 2, PUFF * 2)), np.zeros((PUFF * 2, PUFF * 2))
    _x, _y, r, a = grid(PUFF)
    for i in range(4):
        n = noise(PUFF, 100 + i, 1.7)
        detail = noise(PUFF, 200 + i, 1.2)
        body = 1 - smooth(r + (n - 0.5) * 0.75 + 0.08 * ring_noise(a, 50 + i), 0.12, 0.80)
        alpha = body * (0.55 + 0.45 * detail) * (1 - smooth(r, 0.78, 0.98))
        tone = 0.72 + 0.28 * smooth(n * 0.6 + detail * 0.4, 0.3, 0.7)
        sy, sx = (i // 2) * PUFF, (i % 2) * PUFF
        sheet_a[sy:sy + PUFF, sx:sx + PUFF] = alpha
        sheet_c[sy:sy + PUFF, sx:sx + PUFF] = tone
    save("puffs", grey(sheet_c), sheet_a, "particles")


def build_flash():
    """Fogonada: nucli blanc i llengües irregulars de foc (2x2)."""
    sheet = np.zeros((PUFF * 2, PUFF * 2))
    _x, _y, r, a = grid(PUFF)
    for i in range(4):
        rng = np.random.default_rng(300 + i)
        reach = np.full_like(r, 0.20)
        for _ in range(6):
            at, wide, far = rng.uniform(-np.pi, np.pi), rng.uniform(0.10, 0.26), rng.uniform(0.45, 0.92)
            d = np.abs((a - at + np.pi) % (2 * np.pi) - np.pi)
            reach = np.maximum(reach, 0.20 + (far - 0.20) * np.exp(-(d / wide) ** 2))
        v = np.clip(1 - r / reach, 0, 1) ** 1.3 * (0.7 + 0.6 * noise(PUFF, 310 + i, 1.4))
        v = np.clip(v + np.exp(-(r / 0.16) ** 2), 0, 1) * (1 - smooth(r, 0.85, 0.98))
        sheet[(i // 2) * PUFF:(i // 2 + 1) * PUFF, (i % 2) * PUFF:(i % 2 + 1) * PUFF] = v
    rgb = np.dstack([np.clip(sheet * 1.6, 0, 1), np.clip(sheet * 1.6, 0, 1) ** 1.5 * 0.86,
                     np.clip(sheet * 1.4, 0, 1) ** 3 * 0.72])
    save("muzzle_flash", rgb, sheet, "particles")


build_holes()
build_blood()
build_puffs()
build_flash()
