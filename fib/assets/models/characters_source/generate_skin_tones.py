"""Genera sis tons de pell clarament diferenciats per gènere.

Les sis textures MakeHuman originals (`skins/{male,female}/{m,f}_0..5.jpg`) tenien
poques diferències de to (0, 1, 2 i 5 eren gairebé igual de clares i 3 i 4 gairebé
iguals de fosques). Aquest script en conserva els sis rostres originals (copiats a
`original_skins/`) i els reassigna una escala cromàtica de sis tons ben separats,
mantenint el detall i el contrast de cada textura (ulls, llavis, pèl, taques...).

Ordre dels tons (de clar a fosc):
  0 Molt clara, 1 Clara, 2 Oliva, 3 Morena, 4 Fosca, 5 Molt fosca

Sortides: sobreescriu `../characters/skins/{male,female}/{m,f}_0..5.jpg`.
Després cal executar `generate_aging_textures.py` per regenerar les variants `_old`.

Ús:
  python generate_skin_tones.py
"""
import os
import shutil

import numpy as np
from PIL import Image

SOURCE_DIR = os.path.dirname(os.path.abspath(__file__))
CHAR_DIR = os.path.normpath(os.path.join(SOURCE_DIR, "..", "characters"))
SKINS_DIR = os.path.join(CHAR_DIR, "skins")
ORIG_DIR = os.path.join(SOURCE_DIR, "original_skins")
GENDERS = (("male", "m"), ("female", "f"))

# (L*, a*, b*) objectiu per a cada índex de to.
TARGET_TONES = [
    (79.0, 10.5, 16.0),  # 0 Molt clara
    (70.0, 12.5, 20.0),  # 1 Clara
    (62.0, 9.0, 23.0),   # 2 Oliva
    (50.0, 12.5, 21.5),  # 3 Morena
    (36.0, 11.5, 17.5),  # 4 Fosca
    (24.0, 8.0, 12.0),   # 5 Molt fosca
]
# Roste del qual parteix cada to (evitem la textura old_caucasian de l'índex 5
# perquè ja porta arrugues pintades; les arrugues les afegeix l'edat).
SOURCE_INDEX = [0, 1, 2, 3, 4, 2]
# Multiplicador del contrast de lluminositat (manté el relleu facial).
CONTRAST = [0.94, 0.96, 0.98, 1.0, 1.0, 0.95]
M_SRGB = np.array([
    [0.4124564, 0.3575761, 0.1804375],
    [0.2126729, 0.7151522, 0.0721750],
    [0.0193339, 0.1191920, 0.9503041],
], dtype=np.float32)
M_INV = np.linalg.inv(M_SRGB)
WHITE = np.array([0.95047, 1.0, 1.08883], dtype=np.float32)


def rgb_to_lab(rgb):
    c = rgb.astype(np.float32) / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    xyz = (c @ M_SRGB.T) / WHITE
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16.0 / 116.0)
    L = 116.0 * f[..., 1] - 16.0
    a = 500.0 * (f[..., 0] - f[..., 1])
    b = 200.0 * (f[..., 1] - f[..., 2])
    return L, a, b


def lab_to_rgb(L, a, b):
    fy = (L + 16.0) / 116.0
    fx = fy + a / 500.0
    fz = fy - b / 200.0
    fx3 = np.where(fx ** 3 > 0.008856, fx ** 3, (fx - 16.0 / 116.0) / 7.787)
    fy3 = np.where(fy ** 3 > 0.008856, fy ** 3, (fy - 16.0 / 116.0) / 7.787)
    fz3 = np.where(fz ** 3 > 0.008856, fz ** 3, (fz - 16.0 / 116.0) / 7.787)
    xyz = np.stack([fx3, fy3, fz3], axis=-1) * WHITE
    lin = xyz @ M_INV.T
    lin = np.clip(lin, 0.0, 1.0)
    srgb = np.where(lin <= 0.0031308, lin * 12.92, 1.055 * np.power(lin, 1.0 / 2.4) - 0.055)
    return np.uint8(np.clip(srgb * 255.0 + 0.5, 0, 255))


def skin_mask(im):
    """Exclou el fons pla beix de MakeHuman per calcular la mitjana de pell."""
    r = im[..., 0].astype(np.float32)
    g = im[..., 1].astype(np.float32)
    b = im[..., 2].astype(np.float32)
    bg = (np.abs(r - 231.0) < 12.0) & (np.abs(g - 196.0) < 12.0) & (np.abs(b - 167.0) < 12.0)
    return ~bg


def ensure_originals():
    """Desa una còpia de les sis textures MakeHuman originals si encara no hi és."""
    for gender, prefix in GENDERS:
        src_dir = os.path.join(SKINS_DIR, gender)
        dst_dir = os.path.join(ORIG_DIR, gender)
        os.makedirs(dst_dir, exist_ok=True)
        for i in range(6):
            dst = os.path.join(dst_dir, f"{prefix}_{i}.jpg")
            if not os.path.exists(dst):
                shutil.copyfile(os.path.join(src_dir, f"{prefix}_{i}.jpg"), dst)
        for i in range(6):
            dst_n = os.path.join(dst_dir, f"{prefix}_{i}_n.jpg")
            if not os.path.exists(dst_n):
                shutil.copyfile(os.path.join(src_dir, f"{prefix}_{i}_n.jpg"), dst_n)


def main():
    ensure_originals()
    for gender, prefix in GENDERS:
        src_dir = os.path.join(ORIG_DIR, gender)
        out_dir = os.path.join(SKINS_DIR, gender)
        for i in range(6):
            src_i = SOURCE_INDEX[i]
            src_path = os.path.join(src_dir, f"{prefix}_{src_i}.jpg")
            im = np.asarray(Image.open(src_path).convert("RGB"))
            L, a, b = rgb_to_lab(im)
            mask = skin_mask(im)
            mean_l = float(L[mask].mean())
            mean_a = float(a[mask].mean())
            mean_b = float(b[mask].mean())
            tl, ta, tb = TARGET_TONES[i]
            L2 = np.clip(tl + (L - mean_l) * CONTRAST[i], 1.0, 99.0)
            a2 = ta + (a - mean_a) * 0.95
            b2 = tb + (b - mean_b) * 0.95
            out = lab_to_rgb(L2, a2, b2)
            Image.fromarray(out).save(os.path.join(out_dir, f"{prefix}_{i}.jpg"), quality=92)
            print(gender, i, "src", src_i, "L %.1f -> %.1f" % (mean_l, tl))
        # Mapes de normals del mateix rostre d'origen (el relleu facial no canvia).
        for i in range(6):
            src_i = SOURCE_INDEX[i]
            shutil.copyfile(
                os.path.join(src_dir, f"{prefix}_{src_i}_n.jpg"),
                os.path.join(out_dir, f"{prefix}_{i}_n.jpg"),
            )


if __name__ == "__main__":
    main()
