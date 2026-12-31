"""Construeix l'ós bru mutat de les carreteres (malla orgànica, esquelet i accions).

Fa servir els ajudants de la vaca (`../cow_source/build_cow.py`): volums sols que
es fonen amb un Remesh Voxel en una única superfície, esquelet amb pesos
explícits i exportació. Aquí només hi ha el que és propi de l'ós: proporcions,
mutacions, dades de pèl per vèrtex i poses.

Dades que porta cada vèrtex per a `creature_fur.gdshader`:
  - UV i UV2.x: posició en repòs (x, y, z). El triplanar no llisca quan camina.
  - UV2.y: foscor (nas, interior de la boca, orella).
  - UV3: quadrats de la normal en repòs (pesos del triplanar).
  - UV4: pell nua i llargada del pèl.

El cap mira cap a +Y de Blender (Godot −Z).
Accions: Idle, Walk, Run, Eat (bucle) i Roar, Attack, Hit, Death (un sol cop).

Ús:
  blender -b --factory-startup --python prepare_bear_textures.py
  blender -b --factory-startup --python build_bear.py
"""
import math
import os
import sys

import bpy
from mathutils import Quaternion, Vector, noise

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "cow_source"))
import build_cow as cow  # noqa: E402
from build_cow import (qx, qy, qz, set_loc, set_rot, smooth, smoothstep,  # noqa: E402
                       track, _ellipsoid_geom, _loft_geom, _raw_ellipsoid, _ring_xy,
                       _surface_point, _tube_geom)

OUT_PATH = os.path.normpath(os.path.join(HERE, "..", "creatures", "bear_mutant.glb"))
VOXEL = 0.0155
BASE_TRIS = 25000.0

# ===========================================================================
#  Esquelet
# ===========================================================================
# prefix, x, y, davant, alçada del genoll
LEGS = [
    ("FL", 0.245, 0.50, True, 0.46),
    ("FR", -0.245, 0.50, True, 0.46),
    ("RL", 0.250, -0.60, False, 0.46),
    ("RR", -0.250, -0.60, False, 0.46),
]
ANKLE = 0.13

BONES = [
    ("Root", (0.0, 0.0, 0.0), (0.0, 0.0, 0.20), None, False),
    ("Spine", (0.0, -0.62, 0.90), (0.0, 0.02, 0.90), "Root", False),
    ("Chest", (0.0, 0.02, 0.90), (0.0, 0.66, 0.98), "Spine", True),
    ("Neck", (0.0, 0.66, 0.98), (0.0, 1.06, 1.00), "Chest", True),
    ("Head", (0.0, 1.06, 1.00), (0.0, 1.60, 0.98), "Neck", True),
    ("Jaw", (0.0, 1.25, 0.935), (0.0, 1.56, 0.865), "Head", False),
    ("EarL", (0.150, 1.11, 1.180), (0.195, 1.10, 1.300), "Head", False),
    ("EarR", (-0.150, 1.11, 1.180), (-0.195, 1.10, 1.300), "Head", False),
    ("Tail1", (0.0, -0.93, 0.98), (0.0, -1.05, 0.86), "Spine", False),
]
for _p, _x, _y, _front, _knee in LEGS:
    _back = -0.03 if _front else -0.055
    BONES.append((_p + "_Upper", (_x, _y, 0.86), (_x, _y + (0.0 if _front else 0.035), _knee),
                  "Chest" if _front else "Spine", False))
    BONES.append((_p + "_Lower", (_x, _y + (0.0 if _front else 0.035), _knee),
                  (_x, _y + _back, ANKLE), _p + "_Upper", True))
    BONES.append((_p + "_Paw", (_x, _y + _back, ANKLE), (_x, _y + 0.14, 0.02),
                  _p + "_Lower", True))

# ===========================================================================
#  Cos
# ===========================================================================
BODY = [
    # y, centre z, rx, rz
    (-0.985, 0.90, 0.090, 0.110), (-0.93, 0.885, 0.245, 0.255),
    (-0.79, 0.865, 0.350, 0.345), (-0.58, 0.845, 0.395, 0.375),
    (-0.30, 0.820, 0.405, 0.385), (0.00, 0.815, 0.400, 0.385),
    (0.28, 0.850, 0.395, 0.405), (0.50, 0.900, 0.375, 0.415),
    (0.68, 0.945, 0.345, 0.375), (0.82, 0.965, 0.305, 0.325),
    (0.95, 0.985, 0.270, 0.285), (1.06, 1.015, 0.245, 0.255),
    (1.15, 1.045, 0.232, 0.225), (1.23, 1.055, 0.215, 0.200),
    (1.30, 1.035, 0.175, 0.160), (1.36, 1.005, 0.122, 0.098),
]
UPPER_JAW = [
    # y, centre z, rx, rz
    (1.28, 1.010, 0.122, 0.085), (1.37, 1.008, 0.110, 0.078), (1.45, 1.005, 0.100, 0.070),
    (1.53, 1.001, 0.090, 0.064), (1.59, 0.995, 0.072, 0.053), (1.615, 0.990, 0.042, 0.030),
]
LOWER_JAW = [
    (1.20, 0.905, 0.110, 0.060), (1.30, 0.878, 0.094, 0.043), (1.40, 0.866, 0.080, 0.035),
    (1.48, 0.862, 0.068, 0.031), (1.535, 0.866, 0.052, 0.027), (1.562, 0.870, 0.028, 0.017),
]
FRONT_LEG = [
    # z, dx, dy, rx, ry
    (0.98, -0.02, -0.02, 0.150, 0.205), (0.82, 0.0, -0.01, 0.152, 0.200),
    (0.66, 0.0, 0.00, 0.132, 0.165), (0.52, 0.0, 0.00, 0.113, 0.138),
    (0.42, 0.0, -0.005, 0.105, 0.124), (0.31, 0.0, -0.015, 0.098, 0.108),
    (0.21, 0.0, -0.025, 0.096, 0.102), (0.13, 0.0, -0.02, 0.102, 0.112),
    (0.06, 0.0, 0.0, 0.104, 0.120),
]
REAR_LEG = [
    (0.98, -0.02, 0.03, 0.140, 0.225), (0.82, 0.0, 0.04, 0.160, 0.240),
    (0.66, 0.0, 0.05, 0.142, 0.195), (0.53, 0.0, 0.045, 0.118, 0.152),
    (0.43, 0.0, 0.015, 0.102, 0.124), (0.33, 0.0, -0.025, 0.090, 0.104),
    (0.22, 0.0, -0.055, 0.086, 0.098), (0.13, 0.0, -0.05, 0.094, 0.108),
    (0.06, 0.0, -0.02, 0.100, 0.125),
]
# Centre (x, z) de la petxina de l'orella.
EAR = (0.183, 1.245)
TOES = (-0.078, -0.040, 0.0, 0.040, 0.078)

# Pell nua: centre, radi i força. Amb la vora trencada per soroll.
BARE = [
    ((-0.40, 0.40, 1.08), 0.27), ((-0.42, -0.22, 0.86), 0.24), ((0.34, -0.62, 1.05), 0.16),
    ((0.24, 0.80, 0.90), 0.13), ((0.15, 1.24, 1.15), 0.085), ((-0.30, -0.80, 0.70), 0.13),
]
# Espines d'os que li surten del llom: base, punta i gruix.
SPINES = [
    ((-0.10, 0.62, 1.27), (-0.17, 0.50, 1.47), 0.026), ((0.03, 0.47, 1.36), (0.04, 0.30, 1.60), 0.034),
    ((-0.13, 0.36, 1.31), (-0.24, 0.20, 1.53), 0.031), ((0.06, 0.20, 1.24), (0.10, 0.03, 1.44), 0.027),
    ((-0.05, 0.06, 1.19), (-0.10, -0.10, 1.37), 0.024), ((0.04, -0.12, 1.18), (0.06, -0.26, 1.31), 0.019),
    ((-0.31, 0.44, 1.16), (-0.47, 0.32, 1.32), 0.026), ((-0.36, 0.26, 1.06), (-0.52, 0.12, 1.17), 0.021),
]


def rings_xz(stations, segs=26, belly=1.0):
    return [cow._ring_xz(y, cz, rx, rz, segs, belly) for (y, cz, rx, rz) in stations]


def add_union(name, rings):
    verts, faces = _loft_geom(rings, True, True)
    cow.UNION.append(cow._new_obj(name, verts, faces))


def build_base():
    cow.UNION.clear()
    add_union("Cos", rings_xz(BODY, 30))
    add_union("Musell", rings_xz(UPPER_JAW, 22, 0.85))
    add_union("Mandibula", rings_xz(LOWER_JAW, 20))
    _raw_ellipsoid("Gep", (0.0, 0.42, 1.150), (0.235, 0.330, 0.215))
    _raw_ellipsoid("Nas", (0.0, 1.598, 1.018), (0.040, 0.026, 0.026))
    for s in (-1.0, 1.0):
        _raw_ellipsoid("Espatlla", (s * 0.265, 0.48, 0.87), (0.165, 0.255, 0.330))
        _raw_ellipsoid("Anca", (s * 0.255, -0.60, 0.82), (0.180, 0.300, 0.320))
        _raw_ellipsoid("Galta", (s * 0.150, 1.150, 0.960), (0.110, 0.140, 0.140))
        _raw_ellipsoid("Cella", (s * 0.090, 1.275, 1.125), (0.062, 0.070, 0.042))
        ear = Quaternion((0.0, 1.0, 0.0), s * 0.50) @ Quaternion((1.0, 0.0, 0.0), -0.12)
        _raw_ellipsoid("Orella", (s * 0.178, 1.105, 1.235), (0.072, 0.034, 0.078), rot=ear)
    # Mutació: l'espatlla dreta inflada, amb bonys que es fonen amb el múscul.
    _raw_ellipsoid("Bony1", (-0.345, 0.42, 1.045), (0.150, 0.200, 0.155))
    _raw_ellipsoid("Bony2", (-0.375, 0.24, 0.945), (0.095, 0.115, 0.100))
    _raw_ellipsoid("Bony3", (-0.290, 0.63, 1.110), (0.095, 0.105, 0.095))
    for base, tip, r in SPINES:
        way = (Vector(tip) - Vector(base)).normalized()
        _raw_ellipsoid("ArrelEspina", Vector(base) + way * 0.005, (r * 1.9, r * 2.2, r * 1.8), segs=12, rings=8)
    _raw_ellipsoid("Cua", (0.0, -1.005, 0.935), (0.050, 0.070, 0.080))
    for prefix, x, y, front, _knee in LEGS:
        side = 1.0 if x > 0.0 else -1.0
        add_union(prefix, [_ring_xy(z, x + side * dx, y + dy, rx, ry, 18, power=0.95)
                           for (z, dx, dy, rx, ry) in (FRONT_LEG if front else REAR_LEG)])
        reach = 0.050 if front else 0.035
        _raw_ellipsoid("Palmell", (x, y + reach, 0.066), (0.114, 0.165 if front else 0.195, 0.066))
        for dx in TOES:
            _raw_ellipsoid("Dit", (x + dx, y + reach + 0.150 - abs(dx) * 0.55, 0.043),
                           (0.0245, 0.056, 0.040), segs=12, rings=8)
    base = cow.fuse_union("BearBase", VOXEL, BASE_TRIS)
    cup_ears(base)
    me = base.data
    me.materials.clear()
    me.materials.append(cow.MATS["fur"])
    cow._assign_weights(base, base_weights)
    paint(base, base_paint)
    cow.FINAL_PARTS.append(base)
    return base


def cup_ears(base):
    """Enfonsa la cara del davant de cada orella: és una petxina, no una bola."""
    for v in base.data.vertices:
        d = math.hypot(abs(v.co.x) - EAR[0], v.co.z - EAR[1])
        if v.co.z > 1.17 and d < 0.060 and v.normal.y > 0.25:
            v.co.y -= 0.036 * (1.0 - smoothstep(0.018, 0.060, d))
    base.data.update()


# ===========================================================================
#  Pesos i dades de pèl
# ===========================================================================
CHAIN = [("Spine", -0.45), ("Chest", 0.28), ("Neck", 0.86), ("Head", 1.10)]


def chain_weights(y):
    if y <= CHAIN[0][1]:
        return {"Spine": 1.0}
    for (an, ay), (bn, by) in zip(CHAIN, CHAIN[1:]):
        if y <= by:
            t = smoothstep(ay, by, y)
            return {an: 1.0 - t, bn: t}
    return {"Head": 1.0}


def base_weights(co):
    x, y, z = co
    if y > 1.02 and z > 0.72:
        ear = smoothstep(1.180, 1.225, z) * (1.0 - smoothstep(0.070, 0.105, math.hypot(abs(x) - EAR[0], y - 1.105)))
        if ear > 0.0:
            return {"EarL" if x > 0.0 else "EarR": ear, "Head": 1.0 - ear}
        jaw = smoothstep(1.22, 1.38, y) * (1.0 - smoothstep(0.900, 0.932, z))
        out = {b: w * (1.0 - jaw) for b, w in chain_weights(y).items()}
        out["Jaw"] = jaw
        return out
    if y < -0.93 and abs(x) < 0.09 and z > 0.80:
        t = 1.0 - smoothstep(-1.02, -0.94, y)
        return {"Tail1": t, "Spine": 1.0 - t}
    prefix, lx, ly, front, knee = min(LEGS, key=lambda s: (x - s[1]) ** 2 + (y - s[2]) ** 2)
    r = math.hypot(x - lx, y - ly)
    leg = (1.0 - smoothstep(0.13, 0.31, r)) * (1.0 - smoothstep(0.60, 0.98, z))
    leg = max(leg, 1.0 - smoothstep(0.36, 0.46, z))
    out = {b: w * (1.0 - leg) for b, w in chain_weights(y).items()}
    up = smoothstep(knee - 0.12, knee + 0.12, z)
    paw = 1.0 - smoothstep(ANKLE - 0.05, ANKLE + 0.07, z)
    for bone, w in ((prefix + "_Upper", up), (prefix + "_Lower", max(0.0, 1.0 - up - paw)),
                    (prefix + "_Paw", paw)):
        out[bone] = out.get(bone, 0.0) + leg * w
    return out


def base_paint(co, n):
    """(pell nua, llargada del pèl, foscor) d'un punt del cos."""
    p = Vector(co)
    wobble = noise.noise(p * 7.0) * 0.45 + noise.noise(p * 19.0) * 0.22
    bare = 0.0
    for centre, radius in BARE:
        d = (p - Vector(centre)).length / radius + wobble
        bare = max(bare, 1.0 - smoothstep(0.62, 1.02, d))
    for spine, _tip, r in SPINES:
        d = (p - Vector(spine)).length / (r * 3.4) + wobble * 0.5
        bare = max(bare, 1.0 - smoothstep(0.65, 1.05, d))
    x, y, z = co
    length = 0.85 + 0.25 * noise.noise(p * 4.0)
    length *= 0.42 + 0.58 * smoothstep(0.12, 0.62, z)
    if z > 1.0 and 0.0 < y < 0.8:
        length += 0.18
    length *= 1.0 - 0.86 * smoothstep(1.16, 1.40, y)
    dark = 0.0
    # Nas: segueix la corba del morro i s'hi esvaeix.
    nose = (1.0 - smoothstep(0.036, 0.055, (p - Vector((0.0, 1.616, 1.022))).length))
    # Dins de la boca: les dues cares que es miren, entre les mandíbules.
    if y > 1.30 and abs(x) < 0.085:
        inside = 0.0
        if z > 0.925 and n.z < -0.35:
            inside = smoothstep(0.35, 0.75, -n.z)
        elif z <= 0.925 and n.z > 0.35 and z > 0.86:
            inside = smoothstep(0.35, 0.75, n.z)
        inside *= smoothstep(1.30, 1.36, y)
        bare = max(bare, inside)
        dark = max(dark, 0.45 * inside)
    ear_in = 0.0
    if z > 1.18 and n.y > 0.2:
        ear_in = 1.0 - smoothstep(0.024, 0.052, math.hypot(abs(x) - EAR[0], z - EAR[1]))
    bare = max(bare, nose, 0.75 * ear_in)
    dark = max(dark, nose, 0.62 * ear_in)
    # Orelles rodones: amb el pèl llarg es perdrien.
    if z > 1.18 and math.hypot(abs(x) - EAR[0], y - 1.105) < 0.10:
        length *= 1.0 - 0.72 * smoothstep(1.19, 1.24, z)
    # Al voltant dels ulls i als llavis, pèl molt curt.
    if (Vector((abs(x), y, z)) - Vector((0.128, 1.300, 1.090))).length < 0.062:
        length *= 0.12
        dark = max(dark, 0.35)
    if z < 0.055 and n.z < -0.3:
        bare, dark = 1.0, 0.6
    return bare, max(0.02, min(1.0, length)) * (1.0 - 0.96 * bare), dark


def paint(obj, fn):
    me = obj.data
    col = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
    dark = me.attributes.new("dark", "FLOAT", "POINT")
    for v in me.vertices:
        bare, length, black = fn(v.co, v.normal)
        col.data[v.index].color = (bare, length, 0.0, 1.0)
        dark.data[v.index].value = black


def plain(bare=0.0, dark=0.0):
    return lambda _co, _n: (bare, 0.0, dark)


# ===========================================================================
#  Detalls
# ===========================================================================
def part(name, geom, mat, bone, dark=0.0, bare=0.0, weights=None):
    obj = cow._final_obj(name, geom[0], geom[1], mat, weights or (lambda _co: {bone: 1.0}))
    paint(obj, plain(bare, dark))
    return obj


def curved(base, tip, r, bend, steps=6):
    """Punxa corba: comença amb el gruix `r` i acaba en punta."""
    a, b = Vector(base), Vector(tip)
    pts = [a.lerp(b, i / steps) + Vector(bend) * math.sin(math.pi * i / steps) for i in range(steps + 1)]
    radii = [r * (1.0 - (i / steps) ** 1.7) + 0.0012 for i in range(steps + 1)]
    return _tube_geom(pts, radii, segs=9)


def build_details(base):
    for i, (root, tip, r) in enumerate(SPINES):
        part("Espina%d" % i, curved(root, tip, r, (0.0, 0.035, 0.018)), "bone", "Chest",
             weights=lambda co, y=root[1]: chain_weights(y))
    for prefix, x, y, front, _knee in LEGS:
        reach = 0.050 if front else 0.035
        for dx in TOES:
            y0 = y + reach + 0.180 - abs(dx) * 0.55
            size = 0.100 if front else 0.066
            part("Urpa", curved((x + dx, y0, 0.056), (x + dx * 1.10, y0 + size, 0.008), 0.0105,
                                (0.0, 0.006, 0.020)), "bone", prefix + "_Paw", dark=0.62)
    build_mouth()
    build_eyes(base)


def build_mouth():
    for s in (-1.0, 1.0):
        part("UllalDalt", curved((s * 0.056, 1.545, 0.962), (s * 0.060, 1.556, 0.888), 0.0125,
                                 (0.0, 0.010, 0.0)), "bone", "Head", dark=0.08)
        part("UllalBaix", curved((s * 0.040, 1.522, 0.874), (s * 0.046, 1.534, 0.942), 0.0110,
                                 (0.0, 0.008, 0.0)), "bone", "Jaw", dark=0.08)
        for i in range(5):
            y = 1.492 - i * 0.030
            part("Queixal", curved((s * (0.056 + i * 0.003), y, 0.956), (s * (0.057 + i * 0.003), y, 0.926 - 0.003 * (i % 2)),
                                   0.0098, (0.0, 0.0, 0.0), 4), "bone", "Head", dark=0.22)
            part("QueixalBaix", curved((s * (0.043 + i * 0.004), y - 0.014, 0.884), (s * (0.044 + i * 0.004), y - 0.014, 0.912),
                                       0.0088, (0.0, 0.0, 0.0), 4), "bone", "Jaw", dark=0.22)
    for i in range(6):
        dx = (i - 2.5) * 0.0135
        part("Incisiva", curved((dx, 1.574 - abs(dx) * 0.4, 0.962), (dx, 1.580 - abs(dx) * 0.4, 0.934), 0.0068,
                                (0.0, 0.0, 0.0), 4), "bone", "Head", dark=0.12)
    # Llengua: un full gruixut que segueix la mandíbula.
    rings = []
    for y, z, rx, rz in ((1.30, 0.898, 0.040, 0.012), (1.36, 0.900, 0.041, 0.013), (1.43, 0.903, 0.038, 0.012),
                         (1.49, 0.903, 0.033, 0.010), (1.522, 0.899, 0.022, 0.008), (1.535, 0.896, 0.010, 0.005)):
        ring = cow._ring_xz(y, z, rx, rz, 14, 1.0)
        rings.append([(px, py, pz - 0.006 * max(0.0, 1.0 - abs(px) / 0.012) if pz > z else pz) for px, py, pz in ring])
    part("Llengua", _loft_geom(rings), "skin", "Jaw", dark=0.18, bare=1.0)


def build_eyes(base):
    for s in (-1.0, 1.0):
        loc, n = _surface_point(base, (s * 0.20, 1.335, 1.092))
        q = n.to_track_quat("X", "Z")
        c = loc - n * 0.0050
        part("Ull", _ellipsoid_geom(c, (0.0140, 0.0165, 0.0140), 16, 10, q), "eye" if s > 0 else "blind", "Head")
        up, fwd = q @ Vector((0, 0, 1)), q @ Vector((0, 1, 0))
        part("ParpellaDalt", _ellipsoid_geom(c + up * 0.0115 - n * 0.003, (0.0160, 0.0245, 0.0085), 14, 8, q),
             "skin", "Head", dark=0.90, bare=1.0)
        part("ParpellaBaix", _ellipsoid_geom(c - up * 0.0135 - n * 0.003, (0.0145, 0.0215, 0.0065), 12, 8, q),
             "skin", "Head", dark=0.90, bare=1.0)
        pts = []
        for px, pz in ((0.010, 1.008), (0.022, 1.004), (0.031, 1.012), (0.033, 1.024)):
            at, m = _surface_point(base, (s * px, 2.0, pz))
            pts.append(at + m * 0.0010)
        part("Nariu", _tube_geom(pts, [0.0022, 0.0052, 0.0048, 0.0018], segs=7), "eye", "Head", dark=0.9)


def rest_layers(mesh):
    """Posició i normal en repòs a les UV (vegeu la capçalera)."""
    me = mesh.data
    while len(me.uv_layers):
        me.uv_layers.remove(me.uv_layers[0])
    layers = [me.uv_layers.new(name=n).data for n in ("RestXY", "RestZ", "RestN", "Pel")]
    dark = [d.value for d in me.attributes["dark"].data]
    fur = [tuple(d.color[:2]) for d in me.color_attributes["Col"].data]
    for loop in me.loops:
        v = me.vertices[loop.vertex_index]
        layers[0][loop.index].uv = (v.co.x, v.co.y)
        layers[1][loop.index].uv = (v.co.z, dark[v.index])
        layers[2][loop.index].uv = (v.normal.x ** 2, v.normal.y ** 2)
        layers[3][loop.index].uv = fur[v.index]
    me.attributes.remove(me.attributes["dark"])
    me.color_attributes.remove(me.color_attributes["Col"])


def build_mesh():
    cow.FINAL_PARTS.clear()
    base = build_base()
    build_details(base)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in cow.FINAL_PARTS:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = base
    bpy.ops.object.join()
    mesh = bpy.context.view_layer.objects.active
    mesh.name = mesh.data.name = "BearMesh"
    for p in mesh.data.polygons:
        p.use_smooth = True
    mesh.data.update()
    rest_layers(mesh)
    return mesh


# ===========================================================================
#  Poses (radians, a l'espai de l'esquelet)
# ===========================================================================
JAW_SHUT = 0.20  # en repòs la boca és mig oberta; tancar-la és girar-la amunt
PHASES_WALK = {"RL": 0.0, "FL": 0.25, "RR": 0.50, "FR": 0.75}
PHASES_RUN = {"RL": 0.0, "RR": 0.10, "FL": 0.48, "FR": 0.60}


def leg(rig, prefix, upper, lower, paw, side=0.0):
    set_rot(rig, prefix + "_Upper", qx(upper) @ qy(side))
    set_rot(rig, prefix + "_Lower", qx(lower))
    set_rot(rig, prefix + "_Paw", qx(paw))


def stand(rig, spine=0.0, sink=0.0):
    """Potes quietes a terra encara que el tronc s'inclini `spine` o baixi `sink`."""
    bend = math.sqrt(max(0.0, sink) * 4.4)
    for prefix, _x, _y, front, _knee in LEGS:
        s = 1.0 if front else -1.0
        leg(rig, prefix, -spine - s * bend * 0.5, s * bend, -s * bend * 0.5)


def jaw(rig, open_amount):
    set_rot(rig, "Jaw", qx(JAW_SHUT - open_amount * 0.62))


def pose_idle(rig, t, d):
    w = 2.0 * math.pi * t / d
    cow.reset_pose(rig)
    breathe = math.sin(w * 2.0)
    set_loc(rig, "Root", (0.012 * math.sin(w), 0.0, 0.004 * breathe))
    set_rot(rig, "Chest", qx(-0.012 * breathe))
    set_rot(rig, "Neck", qz(0.10 * math.sin(w)) @ qx(-0.10 + 0.02 * breathe))
    set_rot(rig, "Head", qz(0.12 * math.sin(w - 0.5)) @ qx(0.05 + 0.03 * math.sin(w * 2.0 + 0.6)))
    jaw(rig, 0.16 + 0.06 * breathe)
    flick = max(0.0, math.sin(w * 3.0 + 0.4)) ** 12
    set_rot(rig, "EarL", qz(0.35 * flick))
    set_rot(rig, "EarR", qz(-0.30 * max(0.0, math.sin(w * 2.0 - 1.0)) ** 12))
    set_rot(rig, "Tail1", qz(0.10 * math.sin(w * 2.0)))
    for prefix, _x, _y, _front, _knee in LEGS:
        leg(rig, prefix, 0.0, 0.0, 0.0, -0.013 * math.sin(w))


def gait(rig, ph, phases, reach, lift, roll):
    for prefix, _x, _y, front, _knee in LEGS:
        p = ph + phases[prefix] * 2.0 * math.pi
        up = max(0.0, math.sin(p))
        s = 1.0 if front else -1.0
        leg(rig, prefix, reach * math.cos(p) + (0.0 if front else 0.35 * lift * up),
            -s * lift * up if front else -lift * 0.75 * up,
            (0.75 * lift * up if front else 0.45 * lift * up) - 0.35 * reach * math.cos(p), roll * math.sin(ph))


def pose_walk(rig, t, d):
    ph = 2.0 * math.pi * t / d
    cow.reset_pose(rig)
    # L'ós camina amb tot el pes: les espatlles i les anques ballen de costat.
    set_loc(rig, "Root", (0.030 * math.sin(ph), 0.0, 0.014 * math.sin(2.0 * ph + 0.4)))
    set_rot(rig, "Spine", qy(0.045 * math.sin(ph)) @ qz(0.050 * math.sin(ph + 0.5)))
    set_rot(rig, "Chest", qy(-0.070 * math.sin(ph + 0.5)) @ qz(-0.070 * math.sin(ph + 0.5)))
    set_rot(rig, "Neck", qx(-0.16 + 0.05 * math.sin(2.0 * ph)) @ qz(0.050 * math.sin(ph)))
    set_rot(rig, "Head", qx(0.10 - 0.05 * math.sin(2.0 * ph)) @ qz(0.050 * math.sin(ph + 0.8)))
    jaw(rig, 0.18)
    set_rot(rig, "Tail1", qz(0.14 * math.sin(ph)))
    gait(rig, ph, PHASES_WALK, 0.34, 0.62, -0.02)


def pose_run(rig, t, d):
    ph = 2.0 * math.pi * t / d
    cow.reset_pose(rig)
    pitch = 0.17 * math.sin(ph + 0.6)
    set_loc(rig, "Root", (0.0, 0.0, 0.075 * math.sin(ph - 0.7) + 0.01))
    set_rot(rig, "Root", qx(pitch * 0.55))
    set_rot(rig, "Spine", qx(0.16 * math.sin(ph + 1.4)))
    set_rot(rig, "Chest", qx(-0.22 * math.sin(ph + 1.4)))
    set_rot(rig, "Neck", qx(-0.06 - pitch * 0.5))
    set_rot(rig, "Head", qx(0.10 - pitch * 0.4))
    jaw(rig, 0.45 + 0.18 * math.sin(ph))
    for ear in ("EarL", "EarR"):
        set_rot(rig, ear, qx(0.45))
    gait(rig, ph, PHASES_RUN, 0.66, 0.95, 0.0)


def pose_eat(rig, t, d):
    """Amb el cap a terra: estira la carn amb estrebades i mastega."""
    w = 2.0 * math.pi * t / d
    cow.reset_pose(rig)
    tug = max(0.0, math.sin(w * 2.0)) ** 3
    lean = -0.07 + 0.03 * tug
    set_loc(rig, "Root", (0.0, -0.030 * tug, 0.0))
    set_rot(rig, "Spine", qx(lean * 0.35))
    set_rot(rig, "Chest", qx(lean * 0.65) @ qz(0.04 * math.sin(w)))
    set_rot(rig, "Neck", qx(-0.80 + 0.15 * tug) @ qz(0.12 * math.sin(w) + 0.16 * tug))
    set_rot(rig, "Head", qx(-0.02 + 0.16 * tug) @ qy(0.24 * tug * math.sin(w)) @ qz(0.10 * math.sin(w + 0.8)))
    jaw(rig, 0.28 + 0.30 * math.sin(w * 6.0) * (1.0 - tug))
    set_rot(rig, "EarL", qz(0.18 * math.sin(w * 3.0)))
    for prefix, _x, _y, front, _knee in LEGS:
        fix = lean if front else lean * 0.35
        leg(rig, prefix, -fix + (0.10 if front else 0.05), -0.20 if front else -0.10, 0.08)


def pose_roar(rig, t, d):
    """S'alça dret, rugeix i torna a caure sobre les potes del davant."""
    cow.reset_pose(rig)
    up = track(t, [(0.0, 0.0), (0.20, -0.10), (0.95, 1.0), (2.05, 1.0), (2.60, 0.0), (d, 0.0)])
    roar = track(t, [(0.0, 0.1), (0.75, 0.2), (1.05, 1.0), (1.95, 1.0), (2.30, 0.3), (d, 0.1)])
    shake = roar * math.sin(t * 17.0) * smoothstep(1.0, 1.2, t) * (1.0 - smoothstep(1.8, 2.1, t))
    tall = max(0.0, up)
    set_loc(rig, "Root", (0.0, 0.16 * tall, -0.05 * tall + 0.05 * min(0.0, up)))
    set_rot(rig, "Spine", qx(0.92 * up) @ qz(0.03 * shake))
    set_rot(rig, "Chest", qx(0.26 * up) @ qz(0.04 * shake))
    set_rot(rig, "Neck", qx(-0.42 * tall + 0.10 * roar) @ qz(0.08 * shake))
    set_rot(rig, "Head", qx(-0.62 * tall + 0.16 * roar) @ qz(0.12 * shake))
    jaw(rig, 0.1 + 1.0 * roar)
    for ear in ("EarL", "EarR"):
        set_rot(rig, ear, qx(0.5 * roar))
    for prefix, x, _y, front, _knee in LEGS:
        s = 1.0 if x > 0.0 else -1.0
        if front:
            leg(rig, prefix, -0.55 * tall + 0.10 * shake * s, -0.70 * tall, -0.50 * tall, -s * 0.30 * tall)
        else:
            leg(rig, prefix, -0.80 * up, -0.22 * tall, 0.10 * tall, -s * 0.10 * tall)


def pose_attack(rig, t, d):
    """Es carrega enrere, alça la pota dreta i dona l'urpada en creuat."""
    cow.reset_pose(rig)
    load = track(t, [(0.0, 0.0), (0.34, 1.0), (0.50, 0.4), (0.62, 0.0), (d, 0.0)])
    hit = track(t, [(0.0, 0.0), (0.34, 0.0), (0.54, 1.0), (0.72, 0.85), (d, 0.0)])
    raised = max(load, hit)
    spine = 0.34 * load + 0.05 * hit
    set_loc(rig, "Root", (0.0, -0.12 * load + 0.26 * hit, -0.02 * raised))
    set_rot(rig, "Spine", qx(spine) @ qz(-0.14 * load + 0.20 * hit))
    set_rot(rig, "Chest", qx(0.10 * load - 0.06 * hit) @ qz(-0.20 * load + 0.30 * hit))
    set_rot(rig, "Neck", qx(-0.20 * load - 0.10 * hit) @ qz(0.20 * load - 0.24 * hit))
    set_rot(rig, "Head", qx(-0.12 * load) @ qz(0.14 * load - 0.20 * hit))
    jaw(rig, 0.25 + 0.75 * raised)
    for ear in ("EarL", "EarR"):
        set_rot(rig, ear, qx(0.5 * raised))
    leg(rig, "FR", 0.55 * load + 1.02 * hit, -0.95 * load - 0.18 * hit, -0.35 * load - 0.45 * hit,
        0.55 * load - 0.50 * hit)
    leg(rig, "FL", -spine - 0.10 * load + 0.05 * hit, -0.22 * raised, 0.10 * raised)
    for prefix in ("RL", "RR"):
        leg(rig, prefix, -spine + 0.10 * load - 0.24 * hit, -0.12 * load, 0.02)


def pose_hit(rig, t, d):
    cow.reset_pose(rig)
    a = track(t, [(0.0, 0.0), (0.10, 1.0), (0.24, 0.6), (d, 0.0)])
    set_loc(rig, "Root", (0.05 * a, -0.10 * a, -0.03 * a))
    set_rot(rig, "Spine", qz(0.10 * a))
    set_rot(rig, "Chest", qz(0.18 * a) @ qy(0.10 * a))
    set_rot(rig, "Neck", qz(0.28 * a) @ qx(0.18 * a))
    set_rot(rig, "Head", qz(0.24 * a) @ qy(-0.20 * a))
    jaw(rig, 0.15 + 0.65 * a)
    for prefix, _x, _y, front, _knee in LEGS:
        leg(rig, prefix, 0.14 * a, -0.22 * a if front else -0.14 * a, 0.06 * a)


def pose_death(rig, t, d):
    """Falla de davant, cau sobre el costat i es queda estès."""
    cow.reset_pose(rig)
    kneel = track(t, [(0.0, 0.0), (0.55, 1.0), (d, 1.0)])
    roll = track(t, [(0.0, 0.0), (0.50, 0.04), (1.15, 0.92), (1.35, 1.03), (1.55, 1.0), (d, 1.0)])
    bump = track(t, [(0.0, 0.0), (1.10, 0.0), (1.24, 1.0), (1.42, 0.0), (d, 0.0)])
    last = track(t, [(0.0, 0.0), (1.60, 0.0), (1.90, 1.0), (2.50, 0.0), (d, 0.0)])
    free = 1.0 - roll
    set_loc(rig, "Root", (-0.84 * roll, 0.0, 0.385 * roll - 0.10 * kneel * free + 0.03 * bump))
    set_rot(rig, "Root", qy(1.47 * roll) @ qx(-0.14 * kneel * free))
    set_rot(rig, "Spine", qx(-0.06 * roll))
    set_rot(rig, "Chest", qx(-0.12 * kneel * free - 0.10 * roll + 0.03 * last))
    set_rot(rig, "Neck", qy(0.22 * roll) @ qx(-0.30 * kneel * free - 0.16 * roll) @ qz(0.02 * bump))
    set_rot(rig, "Head", qy(0.16 * roll) @ qx(0.22 * kneel * free - 0.10 * roll))
    jaw(rig, 0.20 + 0.45 * kneel - 0.10 * roll + 0.12 * last)
    set_rot(rig, "EarL", qx(0.25 * kneel))
    set_rot(rig, "EarR", qx(0.25 * kneel))
    for prefix, x, _y, front, _knee in LEGS:
        low = 1.0 if x > 0.0 else 0.0
        if front:
            up = 0.34 * kneel * free + (0.42 - 0.24 * low) * roll
            lo = -0.95 * kneel * free - (0.55 - 0.15 * low) * roll
        else:
            up = 0.22 * kneel * free + (0.30 - 0.36 * low) * roll
            lo = -0.42 * kneel * free - (0.45 - 0.20 * low) * roll
        side = (0.05 if low else 0.20) * roll
        leg(rig, prefix, up, lo, 0.20 * roll + 0.10 * last, side)


ACTIONS = {
    # nom: (segons, fotogrames, postura)
    "Idle": (4.0, 80, pose_idle), "Walk": (1.5, 45, pose_walk), "Run": (0.72, 24, pose_run),
    "Eat": (3.2, 96, pose_eat), "Roar": (2.8, 84, pose_roar), "Attack": (1.1, 33, pose_attack),
    "Hit": (0.5, 15, pose_hit), "Death": (2.8, 84, pose_death),
}


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    cow.TEX_DIR = os.path.join(HERE, "opt_textures")
    cow.bones_def[:] = BONES
    cow.CONTROLLED[:] = [b[0] for b in BONES]
    cow.MATS.clear()
    for key, name, prefix in (("fur", "MAT_BearFur", "bear_fur"), ("skin", "MAT_BearSkin", "bear_skin"),
                              ("bone", "MAT_BearBone", "bear_bone")):
        cow.MATS[key] = cow.make_material(name, prefix)
    for key, name, prefix in (("eye", "MAT_BearEye", "bear_eye"), ("blind", "MAT_BearBlindEye", "bear_blind")):
        cow.MATS[key] = cow.make_material(name, prefix, has_normal=False, has_rough=False, constant_rough=0.12)
    mesh = build_mesh()
    rig = cow.build_rig()
    rig.name = rig.data.name = "BearRig"
    cow.bind(mesh, rig)
    bpy.context.scene.render.fps = cow.FPS
    for name, (seconds, frames, fn) in ACTIONS.items():
        cow.create_action(rig, name, seconds, frames, lambda r, t, f=fn, d=seconds: f(r, t, d))
    rig.animation_data.action = bpy.data.actions["Idle"]
    bpy.context.scene.frame_set(0)
    cow.reset_pose(rig)
    cow.export_glb(rig, mesh, OUT_PATH)


if __name__ == "__main__":
    main()
