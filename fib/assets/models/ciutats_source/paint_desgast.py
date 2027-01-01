"""Pinta la textura de desgast que comparteixen tots els materials de ciutat (`decay`).

Abans el desgast sortia d'un soroll calculat al shader sobre una quadrícula: de prop es
veien els quadrats, com si fossin ombres pixelades. Aquí és una sola textura periòdica:

  R  taques grans, amb la vora trencada fins al píxel (núvol 1/f)
  G  taques mitjanes i gra fi
  B  esquerdes: 1 = esquerda, amb branques i gruix desigual
  A  regalims: columnes verticals que es desfan cap avall

Cada canal (menys B) té mitjana 0,5 i desviació 0,17, que és el que esperen els llindars
de `hero_pbr_body.gdshaderinc`. Dibuix propi, sense fonts externes.

Ús: <python de Blender> -I assets/models/ciutats_source/paint_desgast.py
"""
import os
import struct
import zlib

import numpy as np

N = 1024
OUT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "materials", "desgast", "desgast_mask.png"))
MEAN, SPREAD = .5, .17


def cloud(rng, slope, low, high=N, stretch=(1.0, 1.0)):
    """Soroll periòdic amb espectre 1/f^slope entre `low` i `high` cicles per rajola."""
    fx = np.fft.fftfreq(N, 1 / N)[None, :] * stretch[0]
    fy = np.fft.fftfreq(N, 1 / N)[:, None] * stretch[1]
    f = np.hypot(fx, fy)
    amp = np.where(f > 0, np.maximum(f, 1e-3) ** -slope, 0.0)
    amp *= (1 - np.exp(-(f / low) ** 4)) * np.exp(-(f / high) ** 2)
    out = np.fft.ifft2(np.fft.fft2(rng.standard_normal((N, N))) * amp).real
    return (out - out.mean()) / out.std()


def level(a):
    return np.clip(MEAN + SPREAD * (a - a.mean()) / a.std(), 0, 1)


def cracks(rng, points, width, warp):
    """Vores de Voronoi deformades: la distància entre els dos centres més propers."""
    y, x = np.mgrid[0:N, 0:N] / N
    x = x + warp * cloud(rng, 1.6, 3) * .02 + warp * cloud(rng, 1.0, 30) * .0016
    y = y + warp * cloud(rng, 1.6, 3) * .02 + warp * cloud(rng, 1.0, 30) * .0016
    first = np.full((N, N), 9.0)
    second = np.full((N, N), 9.0)
    for px, py in rng.random((points, 2)):
        dx, dy = (x - px + .5) % 1 - .5, (y - py + .5) % 1 - .5
        d = np.hypot(dx, dy)
        second = np.where(d < first, first, np.minimum(second, d))
        first = np.minimum(first, d)
    thick = width * (.35 + 1.3 * level(cloud(rng, 1.0, 8)))
    return np.clip(1 - (second - first) / thick, 0, 1)


def drips(rng):
    """Regalims: columnes de gruix desigual que neixen a alçades diferents."""
    lanes = cloud(rng, .55, 10, 330, (1.0, 26.0))
    wide = cloud(rng, .9, 3, 60, (1.0, 9.0))
    return level(lanes * .62 + wide * .55 + cloud(rng, .8, 20) * .16)


def png(path, rgba):
    raw = b"".join(b"\0" + row.tobytes() for row in rgba)
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", N, N, 8, 6, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def main():
    rng = np.random.default_rng(1913)
    big = level(cloud(rng, 1.45, 2.5))
    mid = level(cloud(rng, 1.05, 7) * .8 + cloud(rng, .35, 60) * .45)
    # Les esquerdes es tallen: cap paret no s'esquerda tota igual.
    main_lines = cracks(rng, 15, .0052, 1.6) * np.clip((level(cloud(rng, 1.3, 3)) - .47) * 7, 0, 1)
    fine_lines = cracks(rng, 90, .0042, 1.1) * np.clip((level(cloud(rng, 1.3, 3)) - .60) * 7, 0, 1)
    img = np.stack([big, mid, np.maximum(main_lines, fine_lines * .75), drips(rng)], -1)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    png(OUT, (img * 255 + .5).astype(np.uint8))
    print("desgast", OUT, os.path.getsize(OUT) // 1024, "kB")


main()
