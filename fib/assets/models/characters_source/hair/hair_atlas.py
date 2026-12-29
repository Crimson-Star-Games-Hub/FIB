"""Atles de brins compartit pels 17 pentinats.

Dibuixa cada cabell com un cilindre prim amb la seva profunditat, de manera que
els encreuaments, l'alfa i el mapa normal surten del mateix dibuix. Repartiment:

* files 0-75 %: 8 columnes de blens, de l'arrel (dalt) a la punta (baix):
  0-2 blens densos, 3 mitjà, 4 clar, 5 pèls solts, 6-7 rínxols.
* files 77-100 %: casquet del crani; U es repeteix i V creix des de la vora del
  cabell (pèls solts) cap endins (opac).
"""
import numpy as np

SIZE = 1024
SUPER = 2
COLUMNS = 8
STRAND_ROWS = 0.75
CAP_START = 0.77
BACKGROUND = 0.60


class Canvas:
    def __init__(self, n):
        self.n = n
        self.lum = np.full((n, n), BACKGROUND, np.float32)
        self.alpha = np.zeros((n, n), np.float32)
        self.depth = np.full((n, n), -1.0, np.float32)
        self.nx = np.zeros((n, n), np.float32)

    def strand(self, ys, xc, hw, lum, depth, wrap=None):
        """Un cabell: centre `xc` i mig gruix `hw` (píxels) a cada fila `ys`."""
        reach = int(np.ceil(hw.max())) + 1
        base = np.floor(xc).astype(int)
        for k in range(-reach, reach + 1):
            x = base + k
            d = (x + 0.5 - xc)
            inside = np.abs(d) <= hw
            if wrap is not None:
                x = np.mod(x, wrap)
            inside &= (x >= 0) & (x < self.n)
            yy, xx, dd, h = ys[inside], x[inside], d[inside], hw[inside]
            side = dd / np.maximum(h, 0.01)
            z = depth + 0.02 * np.sqrt(np.maximum(1.0 - side * side, 0.0))
            front = z > self.depth[yy, xx]
            yy, xx, side, z = yy[front], xx[front], side[front], z[front]
            shade = lum if np.isscalar(lum) else lum[inside][front]
            self.lum[yy, xx] = shade * (1.0 - 0.30 * side * side)
            self.alpha[yy, xx] = 1.0
            self.depth[yy, xx] = z
            self.nx[yy, xx] = side * 0.75


def _clump(cv, rng, col, count, thick, fray, clump):
    """Blens: els brins neixen junts, s'ajunten en flocs i s'afinen a la punta."""
    n = cv.n
    cw = n / COLUMNS
    x0 = col * cw
    rows = int(n * STRAND_ROWS)
    groups = rng.uniform(0.12, 0.88, 7)
    for i in range(count):
        depth = i / count
        # Les arrels no comencen alhora: així cap blens no té el cap recte.
        start = int((0.13 if col < 3 else 0.18) * rng.random() ** 1.4 * rows)
        end = int(rows * (1.0 - fray * rng.random() ** 1.6))
        ys = np.arange(start, max(end, start + 8))
        t = ys / rows
        root = rng.uniform(0.07, 0.93)
        tip = root + (groups[np.argmin(np.abs(groups - root))] - root) * clump
        wave = 0.012 * np.sin(t * rng.uniform(4, 9) + rng.uniform(0, 6.28))
        x = root + (tip - root) * t ** 1.7 + wave
        x = 0.5 + (x - 0.5) * (0.97 - 0.18 * t ** 2)
        hw = thick * rng.uniform(0.75, 1.3) * np.clip((ys[-1] - ys) / (rows * 0.16), 0.22, 1.0)
        lum = (0.52 + 0.34 * depth) * rng.uniform(0.86, 1.14)
        cv.strand(ys, x0 + x * cw, hw, float(np.clip(lum, 0.16, 1.0)), depth)


def _curls(cv, rng, col, count):
    """Rínxols petits: espirals curtes en totes direccions."""
    n = cv.n
    cw = n / COLUMNS
    rows = int(n * STRAND_ROWS)
    for i in range(count):
        depth = i / count
        cy = rows * rng.uniform(0.04, 0.93)
        spread = 0.40 * np.sqrt(np.clip(1.0 - (cy / rows) ** 3, 0.05, 1.0))
        cx = (col + 0.5 + rng.uniform(-spread, spread)) * cw
        r = cw * rng.uniform(0.045, 0.085)
        a = np.linspace(0, rng.uniform(5, 10), 260) + rng.uniform(0, 6.28)
        grow = np.linspace(1.0, 0.45, a.size)
        x = np.clip(cx + np.cos(a) * r * grow, col * cw + 3, (col + 1) * cw - 3)
        y = np.clip(cy + np.sin(a) * r * grow * 1.15 + np.linspace(0, r, a.size), 0, rows - 1)
        lum = (0.38 + 0.52 * depth) * rng.uniform(0.8, 1.2)
        for ox in (-1, 0, 1):
            for oy in (-1, 0, 1):
                xi, yi = (x + ox).astype(int), np.clip(y + oy, 0, rows - 1).astype(int)
                front = depth >= cv.depth[yi, xi]
                cv.lum[yi[front], xi[front]] = lum * (0.72 if ox or oy else 1.0)
                cv.alpha[yi[front], xi[front]] = 1.0
                cv.depth[yi[front], xi[front]] = depth
                cv.nx[yi[front], xi[front]] = ox * 0.5


def _cap(cv, rng, count):
    n = cv.n
    first = int(n * CAP_START)
    span = n - first
    for i in range(count):
        depth = i / count
        # La majoria arriba prop de la vora; els primers pèls són espaiats.
        start = first + int(span * 0.30 * rng.random() ** 0.55)
        ys = np.arange(start, n)
        t = (ys - start) / span
        x = rng.uniform(0, n) + rng.uniform(-26, 26) * t + 3.0 * np.sin(t * 9 + i)
        hw = 1.9 * rng.uniform(0.7, 1.4) * np.clip(t / 0.10, 0.30, 1.0)
        cv.strand(ys, x, hw, (0.40 + 0.45 * depth) * rng.uniform(0.8, 1.2), depth, wrap=n)


def build(seed=7):
    """Retorna (rgba, normal) en float 0..1, amb la fila 0 a dalt."""
    rng = np.random.default_rng(seed)
    cv = Canvas(SIZE * SUPER)
    for col, (count, thick, fray, clump) in enumerate([
            (120, 2.6, 0.16, 0.35), (115, 2.7, 0.24, 0.55), (110, 2.6, 0.34, 0.75),
            (62, 2.3, 0.40, 0.70), (30, 2.0, 0.45, 0.45), (11, 1.7, 0.50, 0.10)]):
        _clump(cv, rng, col, count, thick, fray, clump)
    _curls(cv, rng, 6, 250)
    _curls(cv, rng, 7, 170)
    _cap(cv, rng, 1500)

    def shrink(a):
        return a.reshape(SIZE, SUPER, SIZE, SUPER).mean(axis=(1, 3))
    alpha = shrink(cv.alpha)
    # El color es fa la mitjana només amb els brins, sense el fons.
    lum = shrink(cv.lum * cv.alpha) / np.maximum(alpha, 1e-3)
    lum = np.where(alpha > 0.02, lum, BACKGROUND)
    nx = shrink(cv.nx * cv.alpha) / np.maximum(alpha, 1e-3) * (alpha > 0.02)
    rgba = np.stack([lum, lum, lum, alpha], axis=-1)
    nz = np.sqrt(np.maximum(1.0 - nx * nx, 0.05))
    normal = np.stack([nx * 0.5 + 0.5, np.full_like(nx, 0.5), nz * 0.5 + 0.5, np.ones_like(nx)], axis=-1)
    return rgba, normal
