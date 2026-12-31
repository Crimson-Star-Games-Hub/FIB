"""Genera les textures PBR de l'ós mutat (pròpies, sense assets externs).

Crea a `opt_textures/`, totes periòdiques (sense costura):
  - bear_fur_{diff,norm,rough}.jpg (1024): pèl bru amb flocs i brutícia
  - bear_skin_{diff,norm,rough}.jpg (512): pell nua, amb crostes i venes
  - bear_bone_{diff,norm,rough}.jpg (256): urpes, dents i espines d'os
  - bear_eye_diff.jpg (64) i bear_blind_diff.jpg (64)
  - ../../creatures/bear_strands.png (512): alçada de cada pèl, per a les capes de
    pèl de `creature_fur.gdshader`

Reaprofita el soroll periòdic de la vaca. Funciona amb el Python de Blender:
  blender -b --factory-startup --python prepare_bear_textures.py
"""
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "cow_source"))
import prepare_cow_textures as cow  # noqa: E402

OUT = os.path.join(HERE, "opt_textures")
CREATURES = os.path.join(HERE, "..", "creatures")


def save(arr, name, folder=OUT):
    os.makedirs(folder, exist_ok=True)
    if name.endswith("_diff.jpg"):  # els colors d'aquí són lineals
        arr = np.clip(arr, 0.0, 1.0) ** (1.0 / 2.2)
    cow.save_with_blender(arr, os.path.normpath(os.path.join(folder, name)), 92)


def grey(a):
    return np.stack([a, a, a], axis=-1)


def rgb(r, g, b):
    return np.array([r, g, b], dtype=np.float32)


def stretched(size, seed, sigma_u, sigma_v, slant=0.0):
    """Soroll periòdic allargat: brins de pèl en una direcció."""
    rng = np.random.default_rng(seed)
    spec = np.fft.fft2(rng.standard_normal((size, size)))
    fy = np.fft.fftfreq(size)[:, None]
    fx = np.fft.fftfreq(size)[None, :]
    along = fx + fy * slant
    across = fy - fx * slant
    filt = np.exp(-2.0 * np.pi ** 2 * ((along * sigma_u) ** 2 + (across * sigma_v) ** 2))
    out = np.fft.ifft2(spec * filt).real
    out -= out.mean()
    return (out / max(out.std(), 1e-6)).astype(np.float32)


def make_fur(size=1024):
    n01, noise = cow._n01, cow._periodic_noise
    coarse = n01(noise(size, 211, 60.0))
    medium = n01(noise(size, 223, 18.0))
    strands = n01(stretched(size, 227, 16.0, 1.5, 0.35))
    locks = n01(stretched(size, 229, 34.0, 7.0, 0.35))
    dark, brown, tip = rgb(0.040, 0.022, 0.013), rgb(0.150, 0.080, 0.040), rgb(0.36, 0.225, 0.120)
    t = np.clip(0.15 + 0.40 * locks + 0.45 * strands + 0.30 * (coarse - 0.5), 0.0, 1.0)[..., None]
    diff = dark * (1.0 - t) + brown * t
    light = np.clip((strands - 0.58) * 2.6, 0.0, 1.0) * np.clip((coarse - 0.35) * 2.0, 0.0, 1.0)
    diff += (tip - diff) * light[..., None] * 0.55
    mud = np.clip((medium - 0.60) * 3.5, 0.0, 1.0)[..., None] * 0.45
    diff = diff * (1.0 - mud) + rgb(0.15, 0.115, 0.08) * mud
    save(diff, "bear_fur_diff.jpg")
    save(cow._height_to_normal(0.55 * strands + 0.45 * locks, 2.2), "bear_fur_norm.jpg")
    save(grey(0.90 - 0.22 * light + 0.05 * medium), "bear_fur_rough.jpg")


def make_skin(size=512):
    n01, noise = cow._n01, cow._periodic_noise
    coarse, medium = n01(noise(size, 311, 34.0)), n01(noise(size, 313, 9.0))
    fine = n01(noise(size, 317, 1.6))
    cracks = 1.0 - np.clip(np.abs(noise(size, 331, 3.4)) * 2.4, 0.0, 1.0)
    veins = 1.0 - np.clip(np.abs(noise(size, 337, 26.0)) * 4.0, 0.0, 1.0)
    pale, raw = rgb(0.36, 0.225, 0.19), rgb(0.27, 0.085, 0.07)
    t = np.clip((coarse - 0.32) * 2.2, 0.0, 1.0)[..., None]
    diff = pale * (1.0 - t) + raw * t
    diff *= (0.78 + 0.40 * medium)[..., None]
    diff = diff * (1.0 - 0.25 * veins[..., None]) + rgb(0.16, 0.06, 0.10) * 0.25 * veins[..., None]
    scab = np.clip((medium - 0.56) * 5.0, 0.0, 1.0) * np.clip((coarse - 0.40) * 3.0, 0.0, 1.0)
    diff = diff * (1.0 - 0.75 * scab[..., None]) + rgb(0.085, 0.030, 0.022) * 0.75 * scab[..., None]
    diff *= (1.0 - 0.22 * cracks)[..., None]
    save(diff, "bear_skin_diff.jpg")
    height = 0.35 * medium + 0.25 * fine + 0.45 * scab - 0.30 * cracks + 0.20 * veins
    save(cow._height_to_normal(height, 3.0), "bear_skin_norm.jpg")
    save(grey(0.50 + 0.28 * scab + 0.14 * fine), "bear_skin_rough.jpg")


def make_bone(size=256):
    n01, noise = cow._n01, cow._periodic_noise
    coarse, grain = n01(noise(size, 411, 22.0)), n01(stretched(size, 419, 14.0, 1.4))
    diff = rgb(0.52, 0.45, 0.33) * (0.62 + 0.45 * coarse + 0.22 * (grain - 0.5))[..., None]
    save(diff, "bear_bone_diff.jpg")
    save(cow._height_to_normal(grain, 1.6), "bear_bone_norm.jpg")
    save(grey(0.46 + 0.24 * coarse), "bear_bone_rough.jpg")


def make_eyes(size=64):
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32) / size
    shade = 0.8 + 0.3 * np.clip(1.0 - np.hypot(xx - 0.4, yy - 0.35) * 2.0, 0.0, 1.0)
    save(rgb(0.060, 0.030, 0.014) * shade[..., None], "bear_eye_diff.jpg")
    cloud = cow._n01(cow._periodic_noise(size, 511, 5.0))
    save(rgb(0.23, 0.225, 0.19) * (0.75 + 0.4 * cloud)[..., None], "bear_blind_diff.jpg")


def make_strands(size=512):
    """R: fins on arriba cada pèl. G: to de cada floc."""
    hair = cow._periodic_noise(size, 611, 1.35)
    hair = np.argsort(np.argsort(hair.ravel())).reshape(size, size) / float(size * size)
    lock = cow._n01(cow._periodic_noise(size, 613, 11.0), 0.25)
    save(np.stack([np.clip(hair * 0.78 + lock * 0.30 - 0.05, 0, 1), lock, lock], axis=-1).astype(np.float32),
         "bear_strands.png", CREATURES)


if __name__ == "__main__":
    make_fur()
    make_skin()
    make_bone()
    make_eyes()
    make_strands()
