"""Genera les textures optimitzades per als personatges MakeHuman/MPFB.

Requereix els asset packs de MakeHuman (vegeu README de characters_source):
  - makehuman_system_assets (CC0)
  - shirts01 (CC0), pants01 (CC0)
  - shirts02 (CC-BY), pants02 (CC-BY), bodyparts05 (CC0)

Genera:
  - opt_textures/: difuses neutralitzades i amb brutícia/desgast, textures
    especials (camuflatge militar, cuir blau fosc, bata de metge, abric
    desgastat), mapes de normals, cabells, barbes, ulls, celles, pestanyes i
    sabates;
  - skins/{male,female}/m_N.jpg|f_N.jpg (+ mapes de normals): sis tons de pell
    propis per a cada genere (rostres masculins i femenins de MakeHuman).

Us:
  python prepare_makehuman_textures.py <mh_assets_dir> <out_textures_dir> <repo_skins_dir>
"""
import io, os, sys, glob, struct
import numpy as np
from PIL import Image, ImageFilter

MH = sys.argv[1] if len(sys.argv) > 1 else r'F:\tmp_quality\mh_assets'
OUT = sys.argv[2] if len(sys.argv) > 2 else r'F:\tmp_quality\opt_textures'
SKINS = sys.argv[3] if len(sys.argv) > 3 else r'F:\FIB\fib\assets\models\characters\skins'
os.makedirs(OUT, exist_ok=True)
os.makedirs(SKINS, exist_ok=True)


def _png_without_metadata(data):
    """Copia un PNG conservant només els blocs crítics i de color bàsics.

    Alguns cabells dels packs (Elvaerwyn, etc.) porten blocs iCCP/zTXt que
    Pillow rebutja; els filaments i l'alfa són als IDAT i no calen.
    """
    drop = (b'iCCP', b'zTXt', b'tEXt', b'bKGD', b'pHYs', b'tIME')
    out = bytearray(data[:8])
    pos = 8
    while pos + 8 <= len(data):
        ln = struct.unpack('>I', data[pos:pos + 4])[0]
        typ = data[pos + 4:pos + 8]
        chunk = data[pos:pos + 12 + ln]
        pos += 12 + ln
        if typ not in drop:
            out += chunk
        if typ == b'IEND':
            break
    return bytes(out)


def open_image(path):
    """Obre una imatge amb Pillow i, si el PNG porta metadades dolentes, les treu."""
    try:
        im = Image.open(path)
        im.load()
        return im
    except (Image.UnidentifiedImageError, OSError, SyntaxError):
        with open(path, 'rb') as fh:
            raw = fh.read()
        if raw[:8] == b'\x89PNG\r\n\x1a\n':
            im = Image.open(io.BytesIO(_png_without_metadata(raw)))
            im.load()
            return im
        raise


def load_rgb(path, size=1024):
    im = open_image(path)
    has_alpha = im.mode in ('RGBA', 'LA') or (im.mode == 'P' and 'transparency' in im.info)
    if has_alpha:
        im = im.convert('RGBA')
    else:
        im = im.convert('RGB')
    if max(im.size) > size:
        im.thumbnail((size, size), Image.LANCZOS)
    return im


def has_alpha_pixels(im):
    if im.mode != 'RGBA':
        return False
    a = np.asarray(im.getchannel('A'))
    return bool((a < 250).any())


def normal_from_gray(gray, strength=2.2):
    img = Image.fromarray(np.clip(gray * 255.0, 0, 255).astype(np.uint8), 'L')
    blur = np.asarray(img.filter(ImageFilter.GaussianBlur(1.6)), dtype=np.float32) / 255.0
    h = gray - blur
    h = h * 10.0
    gx = np.gradient(h, axis=1)
    gy = np.gradient(h, axis=0)
    nx = -gx * strength
    ny = gy * strength
    nz = np.ones_like(nx)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    nx /= ln; ny /= ln; nz /= ln
    rgb = np.stack([(nx * 0.5 + 0.5), (ny * 0.5 + 0.5), (nz * 0.5 + 0.5)], axis=-1)
    return Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8), 'RGB')


def normal_from_bump(path, size=1024, strength=2.6):
    im = open_image(path)
    if im.mode == 'RGBA':
        arr = np.asarray(im.convert('RGB'), dtype=np.float32) / 255.0
        blue_dom = float((arr[..., 2].mean() - 0.5))
        if blue_dom > 0.12:
            out = im.convert('RGB')
            if max(out.size) > size:
                out.thumbnail((size, size), Image.LANCZOS)
            return out
    g = im.convert('L')
    if max(g.size) > size:
        g.thumbnail((size, size), Image.LANCZOS)
    arr = np.asarray(g, dtype=np.float32) / 255.0
    return normal_from_gray(arr, strength)


def noise_field(size, grid, seed):
    rng = np.random.default_rng(seed)
    arr = (rng.random((grid, grid)) * 255).astype(np.uint8)
    im = Image.fromarray(arr, 'L').resize((size, size), Image.BICUBIC)
    return np.asarray(im, dtype=np.float32) / 255.0


def fbm(size, seed):
    return (0.55 * noise_field(size, 5, seed) + 0.28 * noise_field(size, 13, seed + 17)
            + 0.17 * noise_field(size, 41, seed + 31))


def grime_mask(size, seed):
    f = fbm(size, seed)
    f = (f - f.min()) / max(f.max() - f.min(), 1e-5)
    streak = np.clip((noise_field(size, 6, seed + 91) - 0.55) * 2.2, 0.0, 1.0)
    splat = np.clip((noise_field(size, 88, seed + 207) - 0.80) * 5.0, 0.0, 1.0)
    return np.clip(0.58 * np.clip((f - 0.46) * 2.1, 0.0, 1.0) + 0.27 * streak + 0.30 * splat, 0.0, 1.0)


def apply_grime(lum, seed, amount):
    if amount <= 0.0:
        return lum
    g = grime_mask(lum.shape[0], seed)
    fine = noise_field(lum.shape[0], 72, seed + 5)
    out = lum * (1.0 - amount * (0.78 * g + 0.22 * np.clip(fine - 0.45, 0.0, 1.0)))
    fade = np.clip((noise_field(lum.shape[0], 7, seed + 201) - 0.64) * 2.4, 0.0, 1.0)
    out = np.clip(out + amount * 0.16 * fade, 0.0, 1.0)
    return out


def luminance_array(im):
    arr = np.asarray(im.convert('RGB'), dtype=np.float32) / 255.0
    return 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]


def neutralize_lum(path, size=1024):
    im = load_rgb(path, size).convert('RGB')
    lum = luminance_array(im)
    lo, hi = np.percentile(lum, 2), np.percentile(lum, 98)
    n = np.clip((lum - lo) / max(hi - lo, 0.05), 0.0, 1.0)
    return 0.46 + 0.54 * (n ** 0.86)


def shaded_lum(path, size=1024):
    """Lluminositat amb contrast suau per pintar textures a tot color."""
    im = load_rgb(path, size).convert('RGB')
    lum = luminance_array(im)
    lo, hi = np.percentile(lum, 2), np.percentile(lum, 98)
    n = np.clip((lum - lo) / max(hi - lo, 0.05), 0.0, 1.0)
    return 0.42 + 0.62 * (n ** 0.86)


def save_jpg(im, path, q=92):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    im.convert('RGB').save(path, 'JPEG', quality=q, optimize=True)


def save_png(im, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    im.save(path, 'PNG', optimize=True)


def save_rgb(arr, path, q=92):
    save_jpg(Image.fromarray((np.clip(arr, 0.0, 1.0) * 255).astype(np.uint8), 'RGB'), path, q)


def save_lum(lum, path):
    save_jpg(Image.fromarray((np.clip(lum, 0.0, 1.0) * 255).astype(np.uint8), 'L').convert('RGB'), path, 92)


def weave_field(size, seed):
    """Trama de teixit fina i determinista (ordit + trama) per a difuses i normals."""
    rng = np.random.default_rng(seed & 0x7fffffff)
    y, x = np.mgrid[0:size, 0:size].astype(np.float32)
    period = 3.0 * (size / 768.0)
    warp = 0.5 + 0.5 * np.sin(x * (2.0 * np.pi / period) + 1.15 * np.sin(y * 0.045 + seed * 0.37))
    weft = 0.5 + 0.5 * np.sin(y * (2.0 * np.pi / period) + 1.15 * np.sin(x * 0.045 + seed * 0.71))
    small = rng.random((max(2, size // 3), max(2, size // 3))).astype(np.float32)
    slub = np.asarray(Image.fromarray((small * 255).astype(np.uint8), 'L').resize((size, size), Image.BICUBIC),
                      dtype=np.float32) / 255.0
    return np.clip(0.55 * (0.5 * warp + 0.5 * weft) + 0.45 * slub, 0.0, 1.0)


def weave_normal_vec(size, seed, strength=0.70):
    w = weave_field(size, seed)
    gx = np.gradient(w, axis=1) * 14.0
    gy = np.gradient(w, axis=0) * 14.0
    nx = -gx * strength
    ny = gy * strength
    nz = np.ones_like(nx)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    return nx / ln, ny / ln, nz / ln


def add_weave_normal(nimg, size, seed, strength=0.30):
    """Combina el mapa de normals de la peça amb la trama de teixit."""
    base = nimg.convert('RGB')
    if base.size != (size, size):
        base = base.resize((size, size), Image.LANCZOS)
    arr = np.asarray(base, dtype=np.float32) / 255.0 * 2.0 - 1.0
    wnx, wny, wnz = weave_normal_vec(size, seed, 0.70)
    nx = arr[..., 0] + wnx * strength
    ny = arr[..., 1] + wny * strength
    nz = np.maximum(arr[..., 2], 0.15)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    out = np.stack([nx / ln, ny / ln, nz / ln], axis=-1) * 0.5 + 0.5
    return Image.fromarray((np.clip(out, 0.0, 1.0) * 255).astype(np.uint8), 'RGB')


def apply_fabric(lum, seed, amount=0.10):
    if amount <= 0.0:
        return lum
    w = weave_field(lum.shape[0], seed)
    return np.clip(lum * (1.0 - amount + 2.0 * amount * w), 0.0, 1.0)


def save_normal(gray, path, strength=1.7):
    save_rgb_arr(normal_from_gray(np.clip(gray, 0.0, 1.0), strength), path, 92)


def save_rgb_arr(im, path, q=92):
    save_jpg(im, path, q)


def seed_for(key):
    return sum(ord(c) * (i + 3) for i, c in enumerate(key)) & 0x7fffffff


# ---------------------------------------------------------------------------
# 1) Peces de roba: diffuse neutralitzada + trama + bruticia + mapa de normals
#    (o textura especial a tot color per a peces concretes)
# ---------------------------------------------------------------------------
GARMENT_TEXTURES = {
    # key: (folder, diffuse, normal, normal_type, dirt, size, kind)
    'top_tshirt': ('clothes/toigo_basic_tucked_t-shirt', 'T-shirt_basic.png', 'T-shirt_basic-bump.png', 'bump', 0.30, 768, 'neutral'),
    'top_shirt': ('clothes/elvs_male_shirt_untucked_bd1', 'shirttietex1.png', None, None, 0.26, 768, 'neutral'),
    'top_jacket': ('clothes/elvs_hooded_sweat_jacket1', 'hoodietex1.png', 'normalshoodie.png', 'normal', 0.40, 768, 'neutral'),
    'top_turtleneck': ('clothes/mindfront_knitted_sweater_01', 'Knitted_Sweater_01.png', 'Knitted_Sweater_01_NRM.png', 'normal', 0.32, 768, 'neutral'),
    'bottom_trousers': ('clothes/elvs_male_trouser', 'trousertex2.png', None, None, 0.32, 768, 'neutral'),
    'bottom_jeans': ('clothes/elvs_jeans_straight_leg', 'jeanstex1.png', None, None, 0.36, 768, 'neutral'),
    'bottom_workpants': ('clothes/cortu_cargo_pants', 'cargo_pants_diff.png', 'cargo_pants_norm.png', 'normal', 0.46, 768, 'neutral'),
    'bottom_shorts': ('clothes/cortu_cargo_pants', 'cargo_pants_diff.png', 'cargo_pants_norm.png', 'normal', 0.40, 768, 'neutral'),
    # Variants post-apocaliptiques (malla trencada + bruticia forta)
    'top_tshirt_torn': ('clothes/elvs_crude_t-shirt_male', 'crude_male_tex.png', None, None, 0.58, 768, 'neutral'),
    'top_shirt_torn': ('clothes/elvs_male_shirt_untucked_bd1', 'shirttietex1.png', None, None, 0.54, 768, 'neutral'),
    'bottom_jeans_torn': ('clothes/elvs_jeans_straight_leg', 'jeanstex1.png', None, None, 0.52, 768, 'neutral'),
    # Peces de rol a tot color
    'top_militar': ('clothes/elvs_hooded_sweat_jacket1', 'hoodietex1.png', 'normalshoodie.png', 'normal', 0.55, 1024, 'camo'),
    'bottom_militar': ('clothes/cortu_cargo_pants', 'cargo_pants_diff.png', 'cargo_pants_norm.png', 'normal', 0.55, 1024, 'camo'),
    'top_leather': ('clothes/elvs_male_shirt_untucked_bd1', 'shirttietex1.png', None, None, 0.0, 1024, 'leather'),
    'top_doctor_coat': ('clothes/mindfront_cardigan_long_open_front', 'F_Cardigan_Long_Open_Front.png', 'F_Cardigan_Long_Open_Front_NRM.png', 'normal', 0.34, 1024, 'doctor'),
    'top_coat_worn': ('clothes/mindfront_cardigan_long_open_front', 'F_Cardigan_Long_Open_Front.png', 'F_Cardigan_Long_Open_Front_NRM.png', 'normal', 0.56, 1024, 'worn_coat'),
    # Peces noves (textures per genere quan el model difereix entre home i dona)
    'top_sweater_male': ('clothes/mindfront_knitted_sweater_02', 'Knitted_Sweater_02.png', 'Knitted_Sweater_02_NRM.png', 'normal', 0.30, 768, 'neutral'),
    'top_sweater_female': ('clothes/janexx_old_female_sweater', 'Worn_out_sweater_diffuse.png', 'Worn_out_sweater_normal.png', 'normal', 0.46, 768, 'neutral'),
    'top_boho_male': ('clothes/elvs_male_boho_top1', 'bohotop1.png', None, None, 0.44, 768, 'neutral'),
    'top_boho_female': ('clothes/punkduck_lace_up_blouse', 'lace_up_blouse.png', 'lace_up_blouse_norm.png', 'normal', 0.38, 768, 'neutral'),
    'top_suit_male': ('clothes/toigo_male_suit_3', 'NewSuit3.png', 'NewSuit3-norm.png', 'normal', 0.24, 768, 'neutral'),
    'top_suit_female': ('clothes/toigo_female_suit', 'MHSuitsFem-diff.png', 'MHSuitsFem-bump.png', 'bump', 0.24, 768, 'neutral'),
    'top_fisherman': ('clothes/toigo_fisherman_sweater', 'shirt-knit.png', 'shirt-knit-NORM.png', 'normal', 0.34, 768, 'neutral'),
    'bottom_trousers_alt_male': ('clothes/mindfront_male_trousers_2', 'M_Trousers_02.png', 'M_Trousers_02_NRM.png', 'normal', 0.42, 768, 'neutral'),
    'bottom_trousers_alt_female': ('clothes/mindfront_female_trousers_1', 'F_Trousers_01.png', 'F_Trousers_01_NRM.png', 'normal', 0.36, 768, 'neutral'),
    'bottom_jeans_alt_male': ('clothes/punkduck_male_classic_jeans', 'male-classic-jeans.png', 'male-classic-jeans-norm.png', 'normal', 0.40, 768, 'neutral'),
    'bottom_jeans_alt_female': ('clothes/punkduck_female_tight_jeans', 'tightjeans.png', 'tightjeans_normals.png', 'normal', 0.36, 768, 'neutral'),
    'bottom_shorts_jeans': ('clothes/cortu_jeans_shorts', 'jean_shorts_diff.png', 'jean_shorts_norm.png', 'normal', 0.38, 768, 'neutral'),
}


def make_neutral_garment(key, folder, diff, nrm, ntype, dirt, size, seed):
    base = os.path.join(MH, folder)
    dpath = os.path.join(base, diff)
    if not os.path.exists(dpath):
        print('MISSING garment diffuse', key, dpath)
        return
    lum = neutralize_lum(dpath, size)
    lum = apply_fabric(lum, seed, 0.07)
    lum = apply_grime(lum, seed, dirt)
    fade = noise_field(size, 9, seed + 33)
    lum = np.clip(lum * (0.95 + 0.10 * fade), 0.0, 1.0)
    save_lum(lum, os.path.join(OUT, key + '_diff.jpg'))
    npth = os.path.join(base, nrm) if nrm else None
    if npth and os.path.exists(npth):
        if ntype == 'bump':
            nimg = normal_from_bump(npth, size, 2.4)
        else:
            nimg = load_rgb(npth, size).convert('RGB')
        nimg = add_weave_normal(nimg, size, seed + 7, 0.30)
    else:
        nimg = normal_from_gray(np.clip(lum * 0.72 + weave_field(size, seed + 7) * 0.28, 0.0, 1.0), 1.8)
    save_jpg(nimg, os.path.join(OUT, key + '_norm.jpg'), 92)
    print('garment tex', key, 'size', size, 'dirt', dirt)


def camo_layers(size, seed):
    """Taques de camuflatge boscós més fines i orgàniques que el fbm antic."""
    f1 = 0.58 * noise_field(size, 23, seed + 1) + 0.29 * noise_field(size, 59, seed + 2) + 0.13 * noise_field(size, 137, seed + 3)
    f2 = 0.62 * noise_field(size, 17, seed + 11) + 0.38 * noise_field(size, 43, seed + 12)
    f3 = 0.66 * noise_field(size, 31, seed + 21) + 0.34 * noise_field(size, 79, seed + 22)
    f4 = 0.55 * noise_field(size, 97, seed + 31) + 0.45 * noise_field(size, 211, seed + 32)
    t1 = np.clip((f1 - np.percentile(f1, 54)) * 15.0, 0.0, 1.0)
    t2 = np.clip((f2 - np.percentile(f2, 59)) * 17.0, 0.0, 1.0)
    t3 = np.clip((f3 - np.percentile(f3, 63)) * 19.0, 0.0, 1.0)
    t4 = np.clip((f4 - np.percentile(f4, 94)) * 14.0, 0.0, 1.0) * 0.88
    return t1, t2, t3, t4


def make_camo(key, folder, diff, nrm, seed, dirt, size=1024):
    base = os.path.join(MH, folder)
    dpath = os.path.join(base, diff)
    if not os.path.exists(dpath):
        print('MISSING camo source', key, dpath)
        return
    shade = shaded_lum(dpath, size)
    w = weave_field(size, seed + 5)
    t1, t2, t3, t4 = camo_layers(size, seed)
    palette = np.array([
        (0.215, 0.245, 0.145),   # oliva
        (0.090, 0.125, 0.080),   # verd fosc
        (0.245, 0.185, 0.115),   # marró
        (0.360, 0.320, 0.215),   # sorra
        (0.038, 0.045, 0.040),   # negre sutge
    ], dtype=np.float32)
    col = np.zeros((size, size, 3), dtype=np.float32) + palette[0]

    def over(mask, color):
        col[:] = col * (1.0 - mask[..., None]) + color * mask[..., None]

    over(t1, palette[1])
    over(t2, palette[2])
    over(t3, palette[3])
    over(t4, palette[4])
    weave_f = 0.90 + 0.20 * w
    shade_factor = np.clip((0.56 + 0.62 * (shade - 0.42)) * weave_f, 0.22, 1.35)
    out = col * shade_factor[..., None]
    g = grime_mask(size, seed + 3)
    out *= (1.0 - dirt * 0.48 * g[..., None])
    dust = np.clip((noise_field(size, 12, seed + 29) - 0.66) * 2.2, 0.0, 1.0) * 0.10
    out = out + palette[3] * dust[..., None]
    out = out * 0.88 + 0.012
    save_rgb(out, os.path.join(OUT, key + '_diff.jpg'))
    npth = os.path.join(base, nrm) if nrm else None
    if npth and os.path.exists(npth):
        nimg = load_rgb(npth, size).convert('RGB')
        nimg = add_weave_normal(nimg, size, seed + 7, 0.28)
        save_jpg(nimg, os.path.join(OUT, key + '_norm.jpg'), 92)
    else:
        height = np.clip(shade * 0.62 + w * 0.38, 0.0, 1.0)
        save_normal(height, os.path.join(OUT, key + '_norm.jpg'), 1.8)
    print('camo tex', key, 'size', size)


def make_leather(key="top_leather", size=1024):
    folder = 'clothes/elvs_male_shirt_untucked_bd1'
    dpath = os.path.join(MH, folder, 'shirttietex1.png')
    if not os.path.exists(dpath):
        print('MISSING leather source', dpath)
        return
    seed = seed_for(key)
    shade = shaded_lum(dpath, size)
    grain = noise_field(size, 150, seed) - 0.5
    fine = noise_field(size, 280, seed + 3) - 0.5
    crease = fbm(size, seed + 11)
    t = np.clip(0.24 + 0.64 * shade + 0.12 * grain + 0.06 * fine + 0.08 * (crease - 0.5), 0.0, 1.0)
    dark = np.array([0.010, 0.020, 0.048], dtype=np.float32)
    light = np.array([0.068, 0.125, 0.255], dtype=np.float32)
    out = dark + (light - dark) * t[..., None]
    # vores i plecs més clars (desgast del cuir) i sutge a les zones fosques
    scuff = np.clip((shade - 0.62) * 2.2, 0.0, 1.0) * 0.20
    out = out + np.array([0.10, 0.16, 0.30], dtype=np.float32) * scuff[..., None]
    g = grime_mask(size, seed + 5)
    out *= (1.0 - 0.20 * g[..., None])
    dust = np.clip((noise_field(size, 9, seed + 29) - 0.70) * 2.5, 0.0, 1.0) * 0.12
    out = out + np.array([0.09, 0.075, 0.06], dtype=np.float32) * dust[..., None]
    save_rgb(out, os.path.join(OUT, key + '_diff.jpg'), 93)
    height = np.clip(0.42 * shade + 0.30 * (0.5 + grain) + 0.16 * (0.5 + fine) + 0.22 * crease, 0.0, 1.0)
    save_normal(height, os.path.join(OUT, key + '_norm.jpg'), 1.6)
    print('leather tex', key, 'size', size)


def make_inner_shirt(key, color, dirt, seed_offset, size=768):
    """Samarreta interior a tot color per sota dels abrics oberts."""
    folder = 'clothes/elvs_crude_t-shirt_male'
    dpath = os.path.join(MH, folder, 'crude_male_tex.png')
    if not os.path.exists(dpath):
        print('MISSING inner source', dpath)
        return
    seed = seed_for(key) + seed_offset
    shade = shaded_lum(dpath, size)
    w = weave_field(size, seed + 9)
    shade_factor = (0.55 + 0.60 * (shade - 0.42)) * (0.90 + 0.20 * w)
    out = np.array(color, dtype=np.float32)[None, None, :] * shade_factor[..., None]
    g = grime_mask(size, seed + 3)
    out *= (1.0 - dirt * g[..., None])
    if key == 'top_doctor_coat':
        spots = np.clip((noise_field(size, 70, seed + 47) - 0.94) * 6.0, 0.0, 0.45)
        out = out * (1.0 - spots[..., None]) + np.array([0.22, 0.07, 0.05]) * spots[..., None]
    save_rgb(out, os.path.join(OUT, key + '_inner_diff.jpg'))
    save_normal(np.clip(shade * 0.7 + w * 0.3, 0.0, 1.0), os.path.join(OUT, key + '_inner_norm.jpg'), 1.6)
    print('inner shirt tex', key, 'size', size)


def make_doctor_coat(key, size=1024):
    folder = 'clothes/mindfront_cardigan_long_open_front'
    base = os.path.join(MH, folder)
    dpath = os.path.join(base, 'F_Cardigan_Long_Open_Front.png')
    npath = os.path.join(base, 'F_Cardigan_Long_Open_Front_NRM.png')
    if not os.path.exists(dpath):
        print('MISSING coat source', dpath)
        return
    seed = seed_for(key)
    shade = shaded_lum(dpath, size)
    w = weave_field(size, seed + 9)
    g = grime_mask(size, seed + 3)
    base_col = np.array([0.79, 0.80, 0.77], dtype=np.float32)
    out = base_col * ((0.52 + 0.58 * shade) * (0.94 + 0.12 * w))[..., None]
    # envelliment groguenc suau, no uniforme
    yellow = np.clip((fbm(size, seed + 7) - 0.56) * 2.2, 0.0, 1.0) * 0.15
    out = out * (1.0 - yellow[..., None] * 0.30) + np.array([0.46, 0.39, 0.25]) * yellow[..., None] * 0.55
    out *= (1.0 - 0.30 * g[..., None])
    # taques irregulars de sang seca i brutícia (no cercles de polka)
    sf = 0.60 * fbm(size, seed + 71) + 0.40 * noise_field(size, 37, seed + 72)
    thr = np.percentile(sf, 90)
    stain = np.clip((sf - thr) * 11.0, 0.0, 1.0)
    stain *= np.clip((noise_field(size, 105, seed + 73) - 0.22) * 1.8, 0.0, 1.0)
    stain = np.clip(stain * 0.85, 0.0, 0.72)
    out = out * (1.0 - stain[..., None]) + np.array([0.25, 0.085, 0.060]) * stain[..., None]
    dirt = np.clip((noise_field(size, 13, seed + 17) - 0.62) * 2.6, 0.0, 1.0) * 0.38
    out = out * (1.0 - dirt[..., None] * 0.55) + np.array([0.31, 0.25, 0.16]) * dirt[..., None] * 0.55
    save_rgb(out, os.path.join(OUT, key + '_diff.jpg'))
    if os.path.exists(npath):
        nimg = add_weave_normal(load_rgb(npath, size).convert('RGB'), size, seed + 7, 0.26)
        save_jpg(nimg, os.path.join(OUT, key + '_norm.jpg'), 92)
    else:
        save_normal(np.clip(shade * 0.72 + w * 0.28, 0.0, 1.0), os.path.join(OUT, key + '_norm.jpg'), 1.8)
    print('doctor coat tex', key, 'size', size)


def make_worn_coat(key, size=1024):
    folder = 'clothes/mindfront_cardigan_long_open_front'
    base = os.path.join(MH, folder)
    dpath = os.path.join(base, 'F_Cardigan_Long_Open_Front.png')
    npath = os.path.join(base, 'F_Cardigan_Long_Open_Front_NRM.png')
    if not os.path.exists(dpath):
        print('MISSING coat source', dpath)
        return
    seed = seed_for(key)
    shade = shaded_lum(dpath, size)
    w = weave_field(size, seed + 9)
    dark = np.array([0.125, 0.115, 0.082], dtype=np.float32)
    faded = np.array([0.33, 0.285, 0.185], dtype=np.float32)
    mix = np.clip((fbm(size, seed + 9) - 0.34) * 1.25, 0.0, 1.0)
    col = dark + (faded - dark) * mix[..., None]
    out = col * ((0.46 + 0.64 * shade) * (0.90 + 0.20 * w))[..., None]
    out *= (1.0 - 0.50 * grime_mask(size, seed + 3)[..., None])
    soot = np.clip((fbm(size, seed + 41) - 0.55) * 1.8, 0.0, 1.0) * 0.30
    out *= (1.0 - soot[..., None])
    # clapes de desgast més clares (teixit pelat)
    wear = np.clip((noise_field(size, 21, seed + 57) - 0.70) * 2.6, 0.0, 1.0) * 0.22
    out = out + np.array([0.36, 0.31, 0.21]) * wear[..., None]
    save_rgb(out, os.path.join(OUT, key + '_diff.jpg'))
    if os.path.exists(npath):
        nimg = add_weave_normal(load_rgb(npath, size).convert('RGB'), size, seed + 7, 0.30)
        save_jpg(nimg, os.path.join(OUT, key + '_norm.jpg'), 92)
    else:
        save_normal(np.clip(shade * 0.7 + w * 0.3, 0.0, 1.0), os.path.join(OUT, key + '_norm.jpg'), 1.8)
    print('worn coat tex', key, 'size', size)


for key, (folder, diff, nrm, ntype, dirt, size, kind) in GARMENT_TEXTURES.items():
    seed = seed_for(key)
    if kind == 'neutral':
        make_neutral_garment(key, folder, diff, nrm, ntype, dirt, size, seed)
    elif kind == 'camo':
        make_camo(key, folder, diff, nrm, seed, dirt, size)
    elif kind == 'leather':
        make_leather(key, size)
    elif kind == 'doctor':
        make_doctor_coat(key, size)
    elif kind == 'worn_coat':
        make_worn_coat(key, size)

make_inner_shirt('top_doctor_coat', (0.50, 0.57, 0.62), 0.34, 11)
make_inner_shirt('top_coat_worn', (0.23, 0.21, 0.16), 0.56, 23)

# ---------------------------------------------------------------------------
# 2) Base: pell de reserva, ulls, celles, pestanyes, sabates, cabells i barbes
# ---------------------------------------------------------------------------
def opt_plain(key, relpath, size, alpha=False):
    p = os.path.join(MH, relpath)
    if not os.path.exists(p):
        print('MISSING', key, p)
        return
    im = load_rgb(p, size)
    if alpha or has_alpha_pixels(im):
        im = im.convert('RGBA')
        save_png(im, os.path.join(OUT, key + '.png'))
    else:
        save_jpg(im.convert('RGB'), os.path.join(OUT, key + '.jpg'), 92)
    print('tex', key, im.size)


def opt_hair_gray(key, relpath, size=512):
    """Textura de cabell en escala de grisos (RGB = lluminositat) amb alfa.

    `character_hair.gdshader` normalitza la lluminositat i hi aplica el to
    triat, de manera que els pentinats nous poden anar en grisos: el patró de
    filaments es conserva i el PNG incrustat pesa força menys (límit <100 MB).
    """
    p = os.path.join(MH, relpath)
    if not os.path.exists(p):
        print('MISSING hair', key, p)
        return
    im = load_rgb(p, size).convert('RGBA')
    arr = np.asarray(im, dtype=np.float32) / 255.0
    lum = np.clip(arr[..., 0] * 0.299 + arr[..., 1] * 0.587 + arr[..., 2] * 0.114, 0.0, 1.0)
    l8 = (lum * 255.0 + 0.5).astype(np.uint8)
    a8 = np.asarray(im.getchannel('A'))
    l_img = Image.fromarray(l8, 'L')
    out = Image.merge('RGBA', (l_img, l_img, l_img, Image.fromarray(a8, 'L')))
    save_png(out, os.path.join(OUT, key + '.png'))
    print('hair gray tex', key, out.size)


def opt_alpha_gray(key, relpath, size=512, target=0.62):
    p = os.path.join(MH, relpath)
    if not os.path.exists(p):
        print('MISSING beard', key, p)
        return
    im = load_rgb(p, size).convert('RGBA')
    arr = np.asarray(im, dtype=np.float32) / 255.0
    lum = 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]
    lo, hi = np.percentile(lum, 2), np.percentile(lum, 98)
    n = np.clip((lum - lo) / max(hi - lo, 0.05), 0.0, 1.0)
    g = np.clip(target * (0.45 + 0.72 * n), 0.0, 1.0)
    out = np.stack([g, g, g, arr[..., 3]], axis=-1)
    save_png(Image.fromarray((np.clip(out, 0.0, 1.0) * 255).astype(np.uint8), 'RGBA'),
             os.path.join(OUT, key + '.png'))
    print('beard tex', key, im.size)


opt_plain('skin_fallback', 'skins/young_caucasian_male/young_lightskinned_male_diffuse.png', 1024)
opt_plain('shoes_diffuse', 'clothes/shoes03/shoes03_diffuse.png', 1024)
opt_plain('shoes_normal', 'clothes/shoes03/shoes03_normal.png', 1024)
opt_plain('eyes_brown', 'eyes/materials/brown_eye.png', 512)
opt_plain('eyebrows', 'eyebrows/eyebrow001/eyebrow001.png', 512, alpha=True)
opt_plain('eyelashes', 'eyelashes/eyelashes01/eyelashes01.png', 512, alpha=True)

HAIRS = [
    ('hair_short', 'hair/short04', 'short04_diffuse.png'),
    ('hair_short_alt', 'hair/short02', 'short02_diffuse.png'),
    ('hair_military', 'hair/short01', 'short01_diffuse.png'),
    ('hair_afro', 'hair/afro01', 'afro_diffuse.png'),
    ('hair_long', 'hair/long01', 'long01_diffuse.png'),
    ('hair_bob', 'hair/bob01', 'bob01_diffuse.png'),
    ('hair_bob_silver', 'hair/bob02', 'bob02_diffuse.png'),
    ('hair_ponytail', 'hair/ponytail01', 'ponytail01_diffuse.png'),
    ('hair_braid', 'hair/braid01', 'braid01_diffuse.png'),
    # Ampliació de pentinats (pack hair02 CC-BY d'Elvaerwyn).
    ('hair_swept', 'hair/elvs_grump_hair', 'elvs_grumphair.png'),
    ('hair_crest', 'hair/elvs_maxwell_hair', 'maxhairtex6.png'),
    ('hair_undercut', 'hair/elvs_keylth_hair', 'keylthtex1.png'),
    ('hair_updo', 'hair/elvs_50s_updo', 'patsytex1.png'),
    ('hair_wavy_bob', 'hair/elvs_wavy_bob', 'black.png'),
    ('hair_bangs_bob', 'hair/elvs_witchy_lil_bob', 'redhair.png'),
    ('hair_braid_bun', 'hair/elvs_braid_bun', 'bunstex12.png'),
    ('hair_hazel', 'hair/elvs_hazel_hair', 'elvs_hazel_hair_diffuse.png'),
]
# Els pentinats ampliats (packs hair02/hair03/system short03) es guarden en
# grisos amb alfa perquè el shader de cabell ja hi aplica el to triat.
HAIR_GRAY = {
    'hair_swept', 'hair_crest', 'hair_undercut', 'hair_updo',
    'hair_wavy_bob', 'hair_bangs_bob', 'hair_braid_bun', 'hair_hazel',
}
for name, folder, fn in HAIRS:
    if name in HAIR_GRAY:
        opt_hair_gray(name, os.path.join(folder, fn), 512)
    else:
        opt_plain(name, os.path.join(folder, fn), 512, alpha=True)

opt_alpha_gray('beard_scruffy', 'clothes/wdg_scruffy_beard/beard2_texture-SMUDGE2.png', 512, 0.62)
opt_alpha_gray('beard_full', 'clothes/grinsegold_beard_sigmund_wip/Material_Diffuse_Color1_d.png', 512, 0.58)

for nf in ['short04_normal.png', 'short04_norm.png']:
    p = os.path.join(MH, 'hair/short04', nf)
    if os.path.exists(p):
        save_jpg(load_rgb(p, 1024).convert('RGB'), os.path.join(OUT, 'hair_short_normal.jpg'), 92)
        break

# ---------------------------------------------------------------------------
# 3) Tons de pell externs: 6 variants masculines i 6 femenines (rostres propis)
# ---------------------------------------------------------------------------
# Neteja les antigues variants compartides (skin_0..5)
for old in glob.glob(os.path.join(SKINS, 'skin_*.jpg')):
    try:
        os.remove(old)
    except OSError:
        pass

SKIN_VARIANTS = {
    'male': [
        ('young_caucasian_male', 'young_lightskinned_male_diffuse.png'),
        ('middleage_caucasian_male', 'middleage_lightskinned_male_diffuse.png'),
        ('young_asian_male', 'young_lightskinned_male_diffuse3.png'),
        ('young_african_male', 'young_darkskinned_male_diffuse.png'),
        ('middleage_african_male', 'middleage_darkskinned_male_diffuse.png'),
        ('old_caucasian_male', 'old_lightskinned_male_diffuse.png'),
    ],
    'female': [
        ('young_caucasian_female', 'young_lightskinned_female_diffuse.png'),
        ('middleage_caucasian_female', 'middleage_lightskinned_female_diffuse.png'),
        ('young_asian_female', 'young_lightskinned_female_diffuse3.png'),
        ('young_african_female', 'young_darkskinned_female_diffuse.png'),
        ('middleage_african_female', 'middleage_darkskinned_female_diffuse.png'),
        ('old_caucasian_female', 'old_lightskinned_female_diffuse.png'),
    ],
}
for gender, variants in SKIN_VARIANTS.items():
    gdir = os.path.join(SKINS, gender)
    os.makedirs(gdir, exist_ok=True)
    prefix = 'm' if gender == 'male' else 'f'
    for i, (folder, fn) in enumerate(variants):
        p = os.path.join(MH, 'skins', folder, fn)
        if not os.path.exists(p):
            print('MISSING skin variant', gender, folder, fn)
            continue
        im = Image.open(p).convert('RGB')
        if max(im.size) > 2048:
            im.thumbnail((2048, 2048), Image.LANCZOS)
        save_jpg(im, os.path.join(gdir, '%s_%d.jpg' % (prefix, i)), 93)
        arr = np.asarray(im.resize((1024, 1024), Image.LANCZOS), dtype=np.float32) / 255.0
        lum = 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]
        nimg = normal_from_gray(lum, 1.1)
        save_jpg(nimg, os.path.join(gdir, '%s_%d_n.jpg' % (prefix, i)), 90)
        print('skin variant', gender, i, folder, im.size)

# skin fallback normal
p = os.path.join(MH, 'skins/young_caucasian_male/young_lightskinned_male_diffuse.png')
if os.path.exists(p):
    im = Image.open(p).convert('RGB')
    arr = np.asarray(im.resize((1024, 1024), Image.LANCZOS), dtype=np.float32) / 255.0
    lum = 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]
    save_jpg(normal_from_gray(lum, 1.1), os.path.join(OUT, 'skin_fallback_normal.jpg'), 90)
print('TEXTURES DONE', OUT, SKINS)
