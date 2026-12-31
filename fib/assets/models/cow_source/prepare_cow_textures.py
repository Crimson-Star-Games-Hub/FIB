"""Genera les textures PBR de la vaca (prou pròpies, sense assets externs).

Crea a `opt_textures/`:
  - cow_hide_{diff,norm,rough}.jpg (1024): pèl blanc trencat amb taques marrons
  - cow_horn_{diff,norm,rough}.jpg (256): banya cremosa amb anells
  - cow_hoof_{diff,norm,rough}.jpg (256): peülla fosca
  - cow_udder_{diff,norm,rough}.jpg (256): ubra i mugrons rosats
  - cow_eye_diff.jpg (64): ull fosc brillant

Ús:
  python prepare_cow_textures.py
"""
import os

import numpy as np
try:
    from PIL import Image
except ImportError:  # el Python de Blender no en porta: `save_image()` desa amb bpy
    Image = None

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "opt_textures")


def save_with_blender(arr, path, quality=88):
    """Desa una imatge RGB [0..1] sense Pillow, des del Python de Blender."""
    import bpy
    size_y, size_x = arr.shape[:2]
    img = bpy.data.images.new(os.path.basename(path), size_x, size_y, alpha=False)
    rgba = np.ones((size_y, size_x, 4), dtype=np.float32)
    rgba[..., :3] = np.clip(arr, 0.0, 1.0)[::-1]
    img.pixels.foreach_set(rgba.ravel())
    img.file_format = "JPEG" if path.endswith(".jpg") else "PNG"
    img.save(filepath=path, quality=quality)
    print("TEXTURE", path, size_x, size_y)


def _save(arr, name, quality=88):
    os.makedirs(OUT, exist_ok=True)
    arr = np.clip(arr, 0.0, 1.0)
    img = Image.fromarray((arr * 255.0 + 0.5).astype(np.uint8))
    path = os.path.join(OUT, name)
    if name.endswith(".jpg"):
        img.save(path, "JPEG", quality=quality)
    else:
        img.save(path, "PNG")
    print("TEXTURE", name, img.size)


def _smooth_noise(size, seed, scale, octaves=3):
    rng = np.random.default_rng(seed)
    out = np.zeros((size, size), dtype=np.float32)
    amp = 1.0
    total = 0.0
    for o in range(octaves):
        cells = max(2, int(scale * (2 ** o)))
        grid = rng.random((cells, cells)).astype(np.float32)
        img = Image.fromarray((grid * 255).astype(np.uint8)).resize(
            (size, size), Image.Resampling.BICUBIC)
        out += np.asarray(img, dtype=np.float32) / 255.0 * amp
        total += amp
        amp *= 0.5
    return out / total


def _height_to_normal(height, strength=2.0):
    # height [0,1] -> normal map RGB [0,1] (OpenGL Y+)
    gx = np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)
    gy = np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)
    nx = -gx * strength
    ny = gy * strength
    nz = np.ones_like(height)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    normal = np.stack([nx / ln * 0.5 + 0.5, ny / ln * 0.5 + 0.5, nz / ln * 0.5 + 0.5], axis=-1)
    return normal


def _periodic_noise(size, seed, sigma_px):
    """Soroll gaussià periòdic (FFT): la textura fa volta sense costura."""
    rng = np.random.default_rng(seed)
    white = rng.standard_normal((size, size)).astype(np.float32)
    spec = np.fft.fft2(white)
    fy = np.fft.fftfreq(size).astype(np.float32)[:, None]
    fx = np.fft.fftfreq(size).astype(np.float32)[None, :]
    filt = np.exp(-2.0 * (np.pi * sigma_px) ** 2 * (fx * fx + fy * fy))
    out = np.fft.ifft2(spec * filt).real.astype(np.float32)
    out -= out.mean()
    out /= max(float(out.std()), 1e-6)
    return out


def _periodic_blur(arr, sigma_px):
    spec = np.fft.fft2(arr.astype(np.float32))
    fy = np.fft.fftfreq(arr.shape[0]).astype(np.float32)[:, None]
    fx = np.fft.fftfreq(arr.shape[1]).astype(np.float32)[None, :]
    filt = np.exp(-2.0 * (np.pi * sigma_px) ** 2 * (fx * fx + fy * fy))
    return np.fft.ifft2(spec * filt).real.astype(np.float32)


def _n01(n, gain=0.20):
    return np.clip(0.5 + gain * n, 0.0, 1.0)


def make_hide(size=1024):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    u = xx / size
    v = yy / size
    # Tot el soroll és periòdic: la pell es pot projectar amb triplanar i
    # repetir sense cap línia de costura.
    coarse = _n01(_periodic_noise(size, 11, 46.0))
    medium = _n01(_periodic_noise(size, 23, 15.0))
    fine = _n01(_periodic_noise(size, 37, 3.4))
    micro = _n01(_periodic_noise(size, 53, 1.25))
    # Pèl: variació fina i suau, amb un lleuger biaix direccional.
    fur = np.clip(0.34 * fine + 0.26 * medium + 0.28 * micro
                  + 0.12 * np.abs(np.sin((u * 130.0) + medium * 8.0)), 0.0, 1.0)

    # Base blanca trencada (crema bruta) amb brutícia i ombres suaus.
    base = np.zeros((size, size, 3), dtype=np.float32)
    base[..., 0] = 0.83 + 0.08 * (coarse - 0.5) + 0.05 * (medium - 0.5)
    base[..., 1] = 0.79 + 0.075 * (coarse - 0.5) + 0.045 * (medium - 0.5)
    base[..., 2] = 0.71 + 0.065 * (coarse - 0.5) + 0.04 * (medium - 0.5)
    # Taques de vaca lletera (marró fosc sobre crema) amb vores irregulars:
    # barreja de taques grosses, mitjanes i pigues repartides per la textura.
    rng = np.random.default_rng(7)
    mask = np.zeros((size, size), dtype=np.float32)
    for i in range(42):
        cx = rng.uniform(0.0, 1.0)
        cy = rng.uniform(0.0, 1.0)
        if i < 9:
            rx = rng.uniform(0.075, 0.125)
            ry = rng.uniform(0.085, 0.145)
        elif i < 27:
            rx = rng.uniform(0.040, 0.085)
            ry = rng.uniform(0.050, 0.105)
        else:
            rx = rng.uniform(0.018, 0.042)
            ry = rng.uniform(0.022, 0.055)
        ang = rng.uniform(0.0, np.pi)
        dx = u - cx
        dy = v - cy
        dx = (dx + 0.5) % 1.0 - 0.5
        dy = (dy + 0.5) % 1.0 - 0.5
        qx = dx * np.cos(ang) + dy * np.sin(ang)
        qy = -dx * np.sin(ang) + dy * np.cos(ang)
        wobble = 0.22 * (coarse - 0.5) + 0.13 * (medium - 0.5) \
            + 0.045 * np.sin((qx + qy) * 31.0 + i * 1.7)
        d = np.sqrt((qx / rx) ** 2 + (qy / ry) ** 2) + wobble
        blob = np.clip((1.12 - d) / 0.24, 0.0, 1.0)
        blob *= np.clip((coarse - 0.13) * 4.2, 0.0, 1.0)
        mask = np.maximum(mask, blob)
    # Vores lleugerament suavitzades (pèl) i algunes pigues menudes.
    mask = np.clip(_periodic_blur(mask, max(1.5, size * 0.0045)), 0.0, 1.0)
    spots = np.clip((medium - 0.65) * 5.0, 0.0, 1.0) * np.clip((coarse - 0.20) * 2.2, 0.0, 1.0)
    mask = np.clip(np.maximum(mask, spots * 0.55), 0.0, 1.0)
    patch = np.zeros_like(base)
    patch[..., 0] = 0.145 + 0.075 * (coarse - 0.5) + 0.055 * (medium - 0.5)
    patch[..., 1] = 0.078 + 0.042 * (coarse - 0.5) + 0.035 * (medium - 0.5)
    patch[..., 2] = 0.045 + 0.024 * (coarse - 0.5) + 0.022 * (medium - 0.5)
    diff = base * (1.0 - mask[..., None]) + patch * mask[..., None]
    # Pèl i brutícia baixa.
    diff *= (0.92 + 0.13 * fur)[..., None]
    dirt = np.clip((medium - 0.52) * 2.0, 0.0, 1.0) * (0.55 + 0.45 * coarse)
    diff = diff * (1.0 - dirt[..., None] * 0.28) + np.array([0.26, 0.21, 0.15]) * dirt[..., None] * 0.28
    _save(diff, "cow_hide_diff.jpg", quality=92)

    height = fur * 0.55 + medium * 0.30 + coarse * 0.15
    _save(_height_to_normal(height, strength=1.35), "cow_hide_norm.jpg", quality=92)
    rough = 0.78 + 0.14 * (1.0 - fur) - 0.12 * mask + 0.07 * medium
    _save(np.stack([rough, rough, rough], axis=-1), "cow_hide_rough.jpg", quality=92)


def make_material_textures(prefix, base_rgb, size=256, seed=1, grain=0.08,
                           ring=False, rough_base=0.55):
    n1 = _smooth_noise(size, seed, 4, 3)
    n2 = _smooth_noise(size, seed + 5, 22, 2)
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    v = yy / size
    col = np.zeros((size, size, 3), dtype=np.float32)
    for c in range(3):
        col[..., c] = base_rgb[c] * (0.90 + 0.16 * n1) + (n2 - 0.5) * grain
    if ring:
        bands = 0.5 + 0.5 * np.sin(v * np.pi * 14.0 + n1 * 2.5)
        col *= (0.88 + 0.14 * bands)[..., None]
    _save(col, prefix + "_diff.jpg")
    height = n1 * 0.55 + n2 * 0.45 + (0.25 * np.sin(v * np.pi * 14.0) if ring else 0.0)
    _save(_height_to_normal(height, strength=2.0), prefix + "_norm.jpg")
    rough = np.clip(rough_base + 0.22 * (n1 - 0.5) + 0.10 * (n2 - 0.5), 0.05, 0.98)
    _save(np.stack([rough, rough, rough], axis=-1), prefix + "_rough.jpg")


def make_eye(size=64):
    rng = np.random.default_rng(99)
    col = np.zeros((size, size, 3), dtype=np.float32)
    col[..., 0] = 0.125
    col[..., 1] = 0.070
    col[..., 2] = 0.035
    # Reflex suau càlid.
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    d = np.sqrt((xx - 22) ** 2 + (yy - 20) ** 2) / size
    glint = np.clip(1.0 - d * 8.0, 0.0, 1.0)
    col += glint[..., None] * np.array([0.55, 0.45, 0.32])
    col += rng.normal(0.0, 0.004, col.shape)
    _save(col, "cow_eye_diff.jpg")


def main():
    make_hide(1024)
    make_material_textures("cow_horn", (0.50, 0.44, 0.34), 256, seed=101,
                           grain=0.07, ring=True, rough_base=0.48)
    make_material_textures("cow_hoof", (0.17, 0.135, 0.11), 256, seed=131,
                           grain=0.05, rough_base=0.62)
    make_material_textures("cow_udder", (0.46, 0.29, 0.27), 256, seed=151,
                           grain=0.06, rough_base=0.62)
    make_eye(64)


if __name__ == "__main__":
    main()
