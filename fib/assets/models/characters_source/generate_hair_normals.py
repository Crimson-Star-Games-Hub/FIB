"""Genera mapes de normals per a cabells, barbes i celles a partir de les textures.

Les textures de cabell/barba/celles de `opt_textures/` són mapes 2D amb el
detall dels filaments pintat en lluminositat. Aquest script en deriva un mapa
de normals tangent-space (relleu dels brins) que `shaders/character_hair.gdshader`
fa servir perquè la llum trenqui al llarg dels cabells en lloc d'un color pla.

Sortides a `../characters/skins/hair/<nom>_n.png` (20 fitxers, 512×512).

Ús:
  python generate_hair_normals.py
"""
import os

import numpy as np
from PIL import Image, ImageFilter

SOURCE_DIR = os.path.dirname(os.path.abspath(__file__))
TEX_DIR = os.path.join(SOURCE_DIR, "opt_textures")
OUT_DIR = os.path.normpath(os.path.join(SOURCE_DIR, "..", "characters", "skins", "hair"))
TEXTURES = [
    "hair_short", "hair_short_alt", "hair_military", "hair_afro", "hair_long",
    "hair_bob", "hair_bob_silver", "hair_ponytail", "hair_braid",
    "hair_swept", "hair_crest", "hair_undercut",
    "hair_updo", "hair_wavy_bob", "hair_bangs_bob",
    "hair_braid_bun", "hair_hazel",
    "beard_scruffy", "beard_full", "eyebrows",
]


def normal_map_from_texture(path, strength):
    im = Image.open(path).convert("RGBA")
    arr = np.asarray(im).astype(np.float32) / 255.0
    rgb = arr[..., :3]
    alpha = arr[..., 3]
    lum = rgb[..., 0] * 0.299 + rgb[..., 1] * 0.587 + rgb[..., 2] * 0.114
    # Suavitza molt lleugerament per no amplificar el soroll de compressió.
    lum_img = Image.fromarray(np.uint8(np.clip(lum * 255.0, 0, 255)))
    lum = np.asarray(lum_img.filter(ImageFilter.GaussianBlur(radius=0.6))).astype(np.float32) / 255.0
    # Normalitza el contrast local perquè els brins tinguin relleu en tots els tons.
    mean = float(lum[alpha > 0.2].mean()) if np.any(alpha > 0.2) else float(lum.mean())
    height = (lum - mean) / max(mean, 0.08)
    height = np.clip(height, -1.2, 1.2)
    # Suavitza la zona transparent perquè el relleu no embruti les vores retallades.
    gx = np.zeros_like(height)
    gy = np.zeros_like(height)
    gx[:, 1:-1] = (height[:, 2:] - height[:, :-2]) * 0.5
    gy[1:-1, :] = (height[2:, :] - height[:-2, :]) * 0.5
    mask = alpha > 0.15
    gx *= mask
    gy *= mask
    nx = -gx * strength
    ny = -gy * strength
    nz = np.ones_like(height)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    n = np.stack([nx / ln, ny / ln, nz / ln], axis=2)
    out = np.uint8(np.clip((n * 0.5 + 0.5) * 255.0, 0, 255))
    return Image.fromarray(out)


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    for name in TEXTURES:
        src = os.path.join(TEX_DIR, name + ".png")
        if not os.path.exists(src):
            print("MISSING", src)
            continue
        strength = 2.4 if name.startswith("hair") else 2.8
        img = normal_map_from_texture(src, strength)
        out = os.path.join(OUT_DIR, name + "_n.png")
        img.save(out)
        print("normal", os.path.basename(out), img.size)


if __name__ == "__main__":
    main()
