"""Genera les textures PBR optimitzades del gos mutant a partir del GLB de Tripo.

Extreu la textura incrustada del GLB original, la redueix a 1024x1024 JPEG i en
deriva un mapa de normals i un mapa de rugositat (pel, brutícia i pell crua).

Ús:
  python prepare_dog_textures.py <dog_mutant_raw.glb> <opt_textures_dir>
"""
import json
import os
import struct
import sys

import numpy as np
from PIL import Image, ImageFilter

RAW = sys.argv[1] if len(sys.argv) > 1 else r'F:\FIB\fib\assets\models\creatures_source\dog_mutant_raw.glb'
OUT = sys.argv[2] if len(sys.argv) > 2 else r'F:\FIB\fib\assets\models\creatures_source\opt_textures'
os.makedirs(OUT, exist_ok=True)


def load_glb(path):
    data = open(path, 'rb').read()
    magic, ver, total = struct.unpack_from('<III', data, 0)
    if magic != 0x46546C67:
        raise RuntimeError('No és un GLB: ' + path)
    pos = 12
    j = None
    binc = b''
    while pos < total:
        clen, ctype = struct.unpack_from('<II', data, pos)
        chunk = data[pos + 8:pos + 8 + clen]
        if ctype == 0x4E4F534A:
            j = json.loads(chunk.decode('utf-8'))
        elif ctype == 0x004E4942:
            binc = chunk
        pos += 8 + clen
    return j, binc


def normal_from_gray(gray, strength=2.4):
    img = Image.fromarray((np.clip(gray, 0, 1) * 255).astype(np.uint8), 'L')
    blur = np.asarray(img.filter(ImageFilter.GaussianBlur(1.8)), dtype=np.float32) / 255.0
    h = (gray - blur) * 11.0
    gx = np.gradient(h, axis=1)
    gy = np.gradient(h, axis=0)
    nx = -gx * strength
    ny = gy * strength
    nz = np.ones_like(nx)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    rgb = np.stack([nx / ln * 0.5 + 0.5, ny / ln * 0.5 + 0.5, nz / ln * 0.5 + 0.5], axis=-1)
    return Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8), 'RGB')


def save_jpg(im, name, q=92):
    p = os.path.join(OUT, name)
    im.convert('RGB').save(p, 'JPEG', quality=q, optimize=True)
    print('DOG TEX', p, im.size, os.path.getsize(p) // 1024, 'KB')


j, binc = load_glb(RAW)
img_def = j['images'][0]
bv = j['bufferViews'][img_def['bufferView']]
off = bv.get('byteOffset', 0)
raw = binc[off:off + bv['byteLength']]
tmp = os.path.join(OUT, '_dog_src.jpg')
open(tmp, 'wb').write(raw)
im = Image.open(tmp).convert('RGB')
print('source image', img_def.get('mimeType'), im.size)
if max(im.size) > 1024:
    im.thumbnail((1024, 1024), Image.LANCZOS)
os.remove(tmp)

arr = np.asarray(im, dtype=np.float32) / 255.0
lum = 0.299 * arr[..., 0] + 0.587 * arr[..., 1] + 0.114 * arr[..., 2]
# Contrast suau per emfatitzar pels, cicatrius i pell crua sense cremar el to fosc.
lo, hi = np.percentile(lum, 2), np.percentile(lum, 98)
n = np.clip((lum - lo) / max(hi - lo, 0.05), 0.0, 1.0)
detail = 0.72 + 0.24 * n
# El joc és fosc: pugem lleugerament el to base perquè el gos es llegisca al clavegueram.
arr = np.clip(arr * (0.95 + 0.30 * detail[..., None]) + 0.012, 0.0, 1.0)
save_jpg(Image.fromarray((arr * 255).astype(np.uint8), 'RGB'), 'dog_mutant_diff.jpg', 92)

# Mapa de normals a partir del detall de lluminositat (pels, arrugues, ossos).
nimg = normal_from_gray(lum, 2.6)
save_jpg(nimg, 'dog_mutant_norm.jpg', 92)

# Rugositat: pell crua/bruta més mat (0,90), zones humides/cuir més brillants (0,62).
rng = np.random.default_rng(741)
size = lum.shape[0]
fine = np.asarray(Image.fromarray((rng.random((size // 4, size // 4)) * 255).astype(np.uint8), 'L')
                  .resize((size, size), Image.BICUBIC), dtype=np.float32) / 255.0
rough = np.clip(0.88 - 0.26 * n + 0.09 * (fine - 0.5), 0.52, 0.96)
save_jpg(Image.fromarray((rough * 255).astype(np.uint8), 'L'), 'dog_mutant_rough.jpg', 88)
print('DOG TEXTURES DONE', OUT)
