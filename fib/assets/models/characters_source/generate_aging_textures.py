"""Genera les textures d'envelliment i les cicatrius facials dels personatges.

Aquest script NO necessita els packs de MakeHuman: parteix de les 12 textures
de pell optimitzades que ja hi ha a `../characters/skins/` i de les malles
`base_male.glb` / `base_female.glb` (per situar les arrugues i les cicatrius
sobre la cara real de cada gènere).

Sortides (a `../characters/skins/{male,female}/`):
  - `{m,f}_{0..4}_old.jpg` i `{m,f}_{0..4}_old_n.jpg`: variants envellides de
    cada to de pell (arrugues al front, als ulls, a la galta i al voltant de la
    boca, més taques d'edat). El to 5 ja és la textura `old_caucasian` original.
  - `scar_cheek.png`, `scar_brow.png`, `scar_chin.png` (+ `_n.png`): capes
    transparents amb la cicatriu pintada en espai UV (una versió per gènere,
    perquè la cara masculina i la femenina ocupen zones UV diferents).

Ús:
  python generate_aging_textures.py
"""
import json
import math
import os
import struct

import numpy as np
from PIL import Image, ImageFilter

SOURCE_DIR = os.path.dirname(os.path.abspath(__file__))
CHARS_DIR = os.path.normpath(os.path.join(SOURCE_DIR, "..", "characters"))
SKINS_DIR = os.path.join(CHARS_DIR, "skins")
GLB = {
    "male": os.path.join(CHARS_DIR, "base_male.glb"),
    "female": os.path.join(CHARS_DIR, "base_female.glb"),
}
MASK_SIZE = 1024
SKIN_SIZE = 2048
GENDERS = (("male", "m"), ("female", "f"))

# Línies d'arrugues en coordenades facials normalitzades:
#   tx = x / 0.088            (0 = centre, ±1 = costat de la cara)
#   t  = (eye_y - y) / (eye_y - chin_y)   (0 = ulls, 1 = mentó)
#   u  = (y - eye_y) / (top_y - eye_y)    (0 = ulls, 1 = dalt del cap)
# Cada arruga és una polilínia amb (tx, t) i un gruix en metres.
FOREHEAD_LINES = [
    ([(-0.52, -0.34), (-0.28, -0.37), (0.0, -0.38), (0.28, -0.37), (0.52, -0.34)], 0.0016, 0.72),
    ([(-0.46, -0.47), (-0.22, -0.50), (0.0, -0.51), (0.22, -0.50), (0.46, -0.47)], 0.0015, 0.62),
    ([(-0.34, -0.60), (-0.14, -0.63), (0.0, -0.64), (0.14, -0.63), (0.34, -0.60)], 0.0013, 0.48),
]
# Les línies del front s'expressen amb t negatiu (per sobre dels ulls), però
# l'escala vertical de sobre els ulls és `eye_y - top_y` (~0,105 m), semblant
# a la de sota (`eye_y - chin_y`); calculem la conversió al generar.
CROW_FEET = [
    ([(-0.57, 0.02), (-0.69, -0.02)], 0.0010, 0.50),
    ([(-0.57, 0.06), (-0.72, 0.07)], 0.0009, 0.45),
    ([(-0.56, 0.10), (-0.68, 0.17)], 0.0009, 0.38),
    ([(0.57, 0.02), (0.69, -0.02)], 0.0010, 0.50),
    ([(0.57, 0.06), (0.72, 0.07)], 0.0009, 0.45),
    ([(0.56, 0.10), (0.68, 0.17)], 0.0009, 0.38),
]
UNDER_EYE = [
    ([(-0.50, 0.16), (-0.38, 0.21), (-0.24, 0.20)], 0.0013, 0.50),
    ([(-0.47, 0.23), (-0.34, 0.27), (-0.22, 0.25)], 0.0012, 0.32),
    ([(0.50, 0.16), (0.38, 0.21), (0.24, 0.20)], 0.0013, 0.50),
    ([(0.47, 0.23), (0.34, 0.27), (0.22, 0.25)], 0.0012, 0.32),
]
# De l'aleta del nas (tx 0,18) fins just a fora de la comissura (tx 0,28): si
# s'allarguen cap a la galta semblen pintades.
NASOLABIAL = [
    ([(-0.18, 0.30), (-0.25, 0.39), (-0.33, 0.49), (-0.37, 0.60)], 0.0019, 0.80),
    ([(0.18, 0.30), (0.25, 0.39), (0.33, 0.49), (0.37, 0.60)], 0.0019, 0.80),
]
MOUTH_LINES = [
    ([(-0.31, 0.62), (-0.35, 0.76)], 0.0014, 0.45),
    ([(0.31, 0.62), (0.35, 0.76)], 0.0014, 0.45),
    ([(-0.17, 0.80), (-0.08, 0.86), (0.0, 0.87), (0.08, 0.86), (0.17, 0.80)], 0.0014, 0.30),
]
# Una arruga és un solc fi dins d'una ombra ampla i suau, que mor als extrems.
FOLD_WIDTH, FOLD_SHARE = 2.6, 0.55
# Quant enfosqueixen la pell les arrugues i les taques, i quant tenyeix la taca.
WRINKLE_DARK, SPOT_DARK, SPOT_TINT = 0.34, 0.05, 0.18
WRINKLE_DEPTH = 0.95
# La cara a la textura, en píxels de la màscara: la resta és cos, dents i llengua.
FACE_UV_LEFT, FACE_UV_BOTTOM = 560, 840
# Cicatrius: (nom, polilínia (tx, t), gruix en metres, força).
SCARS = [
    ("cheek", [(0.30, 0.20), (0.44, 0.33), (0.56, 0.44), (0.62, 0.53)], 0.0017, 0.95),
    ("brow", [(-0.37, -0.32), (-0.33, -0.20), (-0.34, -0.06), (-0.29, 0.04)], 0.0015, 0.90),
    ("chin", [(-0.26, 0.85), (-0.11, 0.89), (0.04, 0.92), (0.15, 0.94)], 0.0015, 0.88),
]


def read_glb(path):
    data = open(path, "rb").read()
    _magic, _ver, length = struct.unpack("<III", data[:12])
    off = 12
    chunks = []
    while off < length:
        clen, ctype = struct.unpack("<II", data[off:off + 8])
        chunks.append((ctype, data[off + 8:off + 8 + clen]))
        off += 8 + clen
    j = json.loads(chunks[0][1])
    binb = chunks[1][1]
    return j, binb


def accessor(j, binb, idx):
    a = j["accessors"][idx]
    bv = j["bufferViews"][a["bufferView"]]
    start = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
    n = a["count"]
    comps = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
    ct = {5126: "f", 5123: "H", 5125: "I", 5121: "B"}[a["componentType"]]
    stride = bv.get("byteStride", struct.calcsize(ct) * comps)
    flat = np.frombuffer(binb, dtype=np.dtype("<" + ct), count=n * comps,
                         offset=start) if stride == struct.calcsize(ct) * comps else np.array(
        [struct.unpack_from("<" + ct * comps, binb, start + k * stride) for k in range(n)],
        dtype=np.float64).reshape(-1)
    if comps == 1:
        return flat.astype(np.float64)
    return flat.reshape(n, comps).astype(np.float64)


def mesh_data(j, binb, name):
    mesh = next(m for m in j["meshes"] if m["name"] == name)
    prim = mesh["primitives"][0]
    pos = accessor(j, binb, prim["attributes"]["POSITION"])
    uv = accessor(j, binb, prim["attributes"]["TEXCOORD_0"])
    idx = accessor(j, binb, prim["indices"]).astype(np.int64) if "indices" in prim else None
    return pos, uv, idx


def rasterize_body_posmap(glb_path):
    """Retorna un mapa HxWx3 amb la posició 3D de la pell per a cada píxel UV."""
    j, binb = read_glb(glb_path)
    body_pos, body_uv, body_idx = mesh_data(j, binb, "Body")
    eyes_pos, _, _ = mesh_data(j, binb, "Eyes")
    eye_y = float((eyes_pos[:, 1].min() + eyes_pos[:, 1].max()) * 0.5)
    eye_z = float((eyes_pos[:, 2].min() + eyes_pos[:, 2].max()) * 0.5)
    # Zona de la cara: vores UV prop de la cara (a la textura, meitat dreta).
    # Els triangles del cos són densos; només rasteritzem els de la part alta.
    posmap = np.full((MASK_SIZE, MASK_SIZE, 3), np.nan, dtype=np.float32)
    if body_idx is None:
        body_idx = np.arange(len(body_pos), dtype=np.int64)
    tris = body_idx.reshape(-1, 3)
    for tri in tris:
        p = body_pos[tri]
        # Només la zona del cap/cara (la resta de la textura no ens interessa).
        if p[:, 1].max() < eye_y - 0.17:
            continue
        if p[:, 2].min() < -0.09:
            continue
        uv = body_uv[tri]
        x = uv[:, 0] * MASK_SIZE
        y = uv[:, 1] * MASK_SIZE
        x0 = max(0, int(math.floor(x.min())))
        x1 = min(MASK_SIZE - 1, int(math.ceil(x.max())))
        y0 = max(0, int(math.floor(y.min())))
        y1 = min(MASK_SIZE - 1, int(math.ceil(y.max())))
        if x1 < x0 or y1 < y0:
            continue
        xs, ys = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        d = (y[1] - y[2]) * (x[0] - x[2]) + (x[2] - x[1]) * (y[0] - y[2])
        if abs(d) < 1e-9:
            continue
        w0 = ((y[1] - y[2]) * (xs - x[2]) + (x[2] - x[1]) * (ys - y[2])) / d
        w1 = ((y[2] - y[0]) * (xs - x[2]) + (x[0] - x[2]) * (ys - y[2])) / d
        w2 = 1.0 - w0 - w1
        inside = (w0 >= -0.002) & (w1 >= -0.002) & (w2 >= -0.002)
        if not np.any(inside):
            continue
        pos_px = (w0[..., None] * p[0] + w1[..., None] * p[1] + w2[..., None] * p[2])
        sub = posmap[y0:y1 + 1, x0:x1 + 1]
        sub[inside] = pos_px[inside].astype(np.float32)
    # Dades facials per normalitzar les coordenades.
    top_y = float(body_pos[:, 1].max())
    # Mentó: busquem el punt més baix del front de la cara (z alt) fent
    # mitjanes per franges de y a la zona central; el coll baixa de z.
    chin_y = eye_y - 0.115
    consumed = 0
    for step in range(1, 36):
        y_hi = eye_y - 0.045 - (step - 1) * 0.004
        y_lo = y_hi - 0.004
        sel = body_pos[(np.abs(body_pos[:, 0]) < 0.045) & (body_pos[:, 1] >= y_lo) & (body_pos[:, 1] < y_hi)]
        if len(sel) == 0:
            continue
        z_front = float(np.percentile(sel[:, 2], 95))
        if z_front < 0.112:
            chin_y = float(y_hi)
            consumed = step
            break
    if consumed == 0:
        chin_y = eye_y - 0.115
    return {
        "posmap": posmap,
        "eye_y": eye_y,
        "eye_z": eye_z,
        "top_y": top_y,
        "chin_y": chin_y,
    }


def face_coords(info):
    """Converteix el mapa de posicions en coordenades facials per píxel."""
    raw = info["posmap"]
    valid = np.isfinite(raw[..., 0])
    p = np.nan_to_num(raw, nan=0.0)
    x = p[..., 0]
    y = p[..., 1]
    z = p[..., 2]
    eye_y = info["eye_y"]
    chin_y = info["chin_y"]
    top_y = info["top_y"]
    tx = x / 0.088
    t_lower = (eye_y - y) / max(eye_y - chin_y, 1e-4)
    t_upper = (eye_y - y) / max(top_y - eye_y, 1e-4)
    valid[:, :FACE_UV_LEFT] = False
    valid[FACE_UV_BOTTOM:] = False
    front = valid & (z > info["eye_z"] - 0.052) & (y > chin_y - 0.012) & (y < top_y - 0.006)
    return tx, y, t_lower, t_upper, front


def polyline_mask(tx, y, info, points, width_m, strength, t_scale, upper=False):
    """Màscara gaussiana de distància (en metres) a una polilínia facial."""
    pts = []
    for txp, tp in points:
        py = info["eye_y"] - tp * t_scale
        pts.append((txp * 0.088, py))
    min_d2 = np.full(tx.shape, 1e9, dtype=np.float32)
    for a, b in zip(pts[:-1], pts[1:]):
        ax, ay = a
        bx, by = b
        vx, vy = bx - ax, by - ay
        l2 = max(vx * vx + vy * vy, 1e-10)
        px = tx * 0.088 - ax
        py = y - ay
        u = np.clip((px * vx + py * vy) / l2, 0.0, 1.0)
        dx = px - u * vx
        dy = py - u * vy
        d2 = dx * dx + dy * dy
        min_d2 = np.minimum(min_d2, d2)
    return strength * np.exp(-min_d2 / (width_m * width_m))


def fold_mask(tx, y, info, points, width_m, strength, t_scale):
    """Arruga suau: solc fi i ombra ampla que s'esvaeixen cap als extrems."""
    pts = [np.array([a * 0.088, info["eye_y"] - b * t_scale]) for a, b in points]
    lengths = [np.linalg.norm(b - a) for a, b in zip(pts[:-1], pts[1:])]
    total, done = sum(lengths), 0.0
    px = tx * 0.088
    best = np.full(tx.shape, 1e9)
    along = np.zeros(tx.shape)
    for a, b, length in zip(pts[:-1], pts[1:], lengths):
        d = (b - a) / length
        u = np.clip((px - a[0]) * d[0] + (y - a[1]) * d[1], 0.0, length)
        d2 = (px - a[0] - u * d[0]) ** 2 + (y - a[1] - u * d[1]) ** 2
        along = np.where(d2 < best, (done + u) / total, along)
        best = np.minimum(best, d2)
        done += length
    fade = np.sin(np.pi * np.clip(along, 0.0, 1.0)) ** 0.8
    wide = np.exp(-best / (width_m * FOLD_WIDTH) ** 2)
    return strength * fade * (FOLD_SHARE * wide + (1.0 - FOLD_SHARE) * np.exp(-best / width_m ** 2))


def build_wrinkles(info, tx, y, t_lower, t_upper, front):
    lower_scale = info["eye_y"] - info["chin_y"]
    upper_scale = info["top_y"] - info["eye_y"]
    w = np.zeros(tx.shape, dtype=np.float32)
    # Arrugues del front (t negatiu respecte la línia dels ulls, en escala superior).
    for pts, width, strength in FOREHEAD_LINES:
        mask = fold_mask(tx, y, info, pts, width, strength, upper_scale)
        w = np.maximum(w, np.where(front & (t_upper > 0.12) & (t_upper < 0.94), mask, 0.0))
    for pts, width, strength in CROW_FEET:
        mask = fold_mask(tx, y, info, pts, width, strength, lower_scale)
        w = np.maximum(w, np.where(front & (np.abs(tx) > 0.50) & (t_lower > -0.25) & (t_lower < 0.30), mask, 0.0))
    for pts, width, strength in UNDER_EYE:
        mask = fold_mask(tx, y, info, pts, width, strength, lower_scale)
        w = np.maximum(w, np.where(front, mask, 0.0))
    for pts, width, strength in NASOLABIAL:
        mask = fold_mask(tx, y, info, pts, width, strength, lower_scale)
        w = np.maximum(w, np.where(front, mask, 0.0))
    for pts, width, strength in MOUTH_LINES:
        mask = fold_mask(tx, y, info, pts, width, strength, lower_scale)
        w = np.maximum(w, np.where(front, mask, 0.0))
    # Petit trencat orgànic perquè les línies no semblin dibuixades amb regle.
    wobble = 0.82 + 0.18 * np.sin(tx * 41.0 + y * 133.0) * np.sin(tx * 17.0 - y * 73.0)
    w = np.clip(w * wobble, 0.0, 1.0)
    return w


def build_age_spots(info, tx, y, t_lower, front):
    rng = np.random.default_rng(1507)
    spots = np.zeros(tx.shape, dtype=np.float32)
    # Taques d'edat a galtes, temples i front.
    centers = [
        (-0.62, 0.30, 0.018), (0.58, 0.36, 0.020), (0.36, 0.16, 0.012),
        (-0.30, 0.52, 0.011), (0.50, -0.30, 0.015), (-0.44, -0.24, 0.013),
        (0.20, -0.44, 0.009), (-0.22, 0.14, 0.008), (0.70, 0.10, 0.014),
        (-0.68, 0.12, 0.012), (0.12, 0.68, 0.009), (-0.52, 0.48, 0.010),
    ]
    for ctx, ct, rad in centers:
        cx = ctx * 0.088
        cy = info["eye_y"] - ct * (info["eye_y"] - info["chin_y"])
        dx = (tx * 0.088 - cx) / rad
        dy = (y - cy) / (rad * 0.85)
        spots = np.maximum(spots, np.exp(-(dx * dx + dy * dy) * 1.8))
    # Petites pigues disperses deterministes.
    for _ in range(26):
        ctx = rng.uniform(-0.78, 0.78)
        ct = rng.uniform(-0.55, 0.88)
        rad = rng.uniform(0.0022, 0.0045)
        cx = ctx * 0.088
        cy = info["eye_y"] - ct * (info["eye_y"] - info["chin_y"])
        dx = (tx * 0.088 - cx) / rad
        dy = (y - cy) / rad
        spots = np.maximum(spots, np.exp(-(dx * dx + dy * dy) * 0.9) * 0.65)
    spots = np.where(front & (np.abs(tx) < 0.85) & (t_lower > -0.45) & (t_lower < 0.95), spots, 0.0)
    return np.clip(spots, 0.0, 1.0)


def normal_from_height(height, strength=5.0):
    """Genera un mapa de normals tangent-space a partir d'un camp d'alçada."""
    gx = np.zeros_like(height)
    gy = np.zeros_like(height)
    gx[:, 1:-1] = (height[:, 2:] - height[:, :-2]) * 0.5
    gy[1:-1, :] = (height[2:, :] - height[:-2, :]) * 0.5
    nx = -gx * strength
    ny = -gy * strength
    nz = np.ones_like(height)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    return np.stack([nx / ln, ny / ln, nz / ln], axis=2)


def save_aged_skin(gender, prefix, tone, wrinkle, spots):
    folder = os.path.join(SKINS_DIR, gender)
    base_path = os.path.join(folder, f"{prefix}_{tone}.jpg")
    base = np.asarray(Image.open(base_path).convert("RGB")).astype(np.float32) / 255.0
    w_img = Image.fromarray(wrinkle.astype(np.float32))
    s_img = Image.fromarray(spots.astype(np.float32))
    w2k = np.asarray(w_img.resize((SKIN_SIZE, SKIN_SIZE), Image.BICUBIC))
    s2k = np.asarray(s_img.resize((SKIN_SIZE, SKIN_SIZE), Image.BICUBIC))
    # Envelliment cromàtic suau: menys saturació i un punt més càlid.
    lum = base.mean(axis=2, keepdims=True)
    aged = lum + (base - lum) * 0.90
    aged *= np.array([0.995, 0.968, 0.935], dtype=np.float32)
    # Arrugues: ombra càlida, mai negra.
    dark = WRINKLE_DARK * w2k + SPOT_DARK * s2k
    aged[..., 0] *= 1.0 - dark * 0.75
    aged[..., 1] *= 1.0 - dark * 1.05
    aged[..., 2] *= 1.0 - dark * 1.25
    # Taques d'edat: taca marró suau.
    spot_col = np.array([0.52, 0.38, 0.27], dtype=np.float32)
    sm = (SPOT_TINT * s2k)[..., None]
    aged = aged * (1.0 - sm) + spot_col * sm
    aged = np.clip(aged, 0.0, 1.0)
    Image.fromarray(np.uint8(aged * 255.0)).save(
        os.path.join(folder, f"{prefix}_{tone}_old.jpg"), quality=92)
    # Mapa de normals: les arrugues són solcs (alçada negativa).
    height = -wrinkle * WRINKLE_DEPTH + spots * 0.04
    nrm = normal_from_height(height, 2.4)
    base_np = np.asarray(Image.open(os.path.join(folder, f"{prefix}_{tone}_n.jpg")).convert("RGB")).astype(np.float32) / 255.0
    if base_np.shape[0] != 1024:
        base_np = np.asarray(Image.fromarray(np.uint8(base_np * 255)).resize((1024, 1024), Image.BICUBIC)).astype(np.float32) / 255.0
    bn = base_np * 2.0 - 1.0
    # Suma el pendent de les arrugues a la normal base i renormalitza.
    comb = bn + np.stack([nrm[..., 0] * 0.9, nrm[..., 1] * 0.9, np.zeros_like(nrm[..., 2])], axis=2)
    comb = comb / np.maximum(np.linalg.norm(comb, axis=2, keepdims=True), 1e-5)
    Image.fromarray(np.uint8(np.clip(comb * 0.5 + 0.5, 0, 1) * 255.0)).save(
        os.path.join(folder, f"{prefix}_{tone}_old_n.jpg"), quality=90)


def save_scar(gender, name, points, width_m, strength, info, tx, y, t_lower, front):
    folder = os.path.join(SKINS_DIR, gender)
    mask = polyline_mask(tx, y, info, points, width_m, strength, info["eye_y"] - info["chin_y"])
    face_mask = front & (t_lower > -0.65) & (t_lower < 1.08) & (np.abs(tx) < 0.85)
    mask = np.clip(np.where(face_mask, mask, 0.0), 0.0, 1.0)
    # Vores irregulars i un nucli més clar (teixit cicatricial).
    core = np.clip(mask, 0.0, 1.0) ** 2.2
    alpha = np.clip(mask * 0.78 + core * 0.20, 0.0, 0.96)
    rgb = np.zeros(tx.shape + (3,), dtype=np.float32)
    base_col = np.array([0.86, 0.64, 0.55], dtype=np.float32)
    core_col = np.array([0.95, 0.81, 0.74], dtype=np.float32)
    rgb[:] = base_col
    rgb = rgb * (1.0 - (core * 0.55)[..., None]) + core_col * (core * 0.55)[..., None]
    rgba = np.concatenate([rgb, alpha[..., None]], axis=2)
    out = Image.fromarray(np.uint8(np.clip(rgba, 0, 1) * 255), mode="RGBA")
    out.save(os.path.join(folder, f"scar_{name}.png"))
    # Normal: cicatriu lleugerament elevada al centre.
    height = core * 0.55 + mask * 0.10
    nrm = normal_from_height(height, 2.6)
    Image.fromarray(np.uint8(np.clip(nrm * 0.5 + 0.5, 0, 1) * 255)).save(
        os.path.join(folder, f"scar_{name}_n.png"))


def main():
    for gender, prefix in GENDERS:
        info = rasterize_body_posmap(GLB[gender])
        tx, y, t_lower, t_upper, front = face_coords(info)
        wrinkles = build_wrinkles(info, tx, y, t_lower, t_upper, front)
        spots = build_age_spots(info, tx, y, t_lower, front)
        print(gender, "eye_y", round(info["eye_y"], 3), "chin_y", round(info["chin_y"], 3),
              "wrinkle mean", round(float(wrinkles.mean()), 4))
        mask_dir = os.environ.get("FIB_AGING_PREVIEW")
        if mask_dir:
            os.makedirs(mask_dir, exist_ok=True)
            Image.fromarray(np.uint8(wrinkles * 255)).save(os.path.join(mask_dir, f"{gender}_wrinkles.png"))
            Image.fromarray(np.uint8(spots * 255)).save(os.path.join(mask_dir, f"{gender}_spots.png"))
        for tone in range(6):
            save_aged_skin(gender, prefix, tone, wrinkles, spots)
        for name, pts, width, strength in SCARS:
            save_scar(gender, name, pts, width, strength, info, tx, y, t_lower, front)
        print("generat", gender)


if __name__ == "__main__":
    main()
