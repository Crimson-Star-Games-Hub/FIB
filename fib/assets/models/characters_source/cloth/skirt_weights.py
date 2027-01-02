"""Fa que el faldó dels abrics llargs i la faldilla segueixin les cames.

  python cloth/skirt_weights.py           # amb el Python de Blender (cal numpy)

El faldó simulat quedava lligat sobretot a la pelvis (a mitja cuixa, només un 37 % a
la cama): a cada pas la cuixa sortia sencera per davant de la tela. Aquí, per sota del
maluc, cada costat va amb la seva cama com el pantaló, i al mig es reparteix entre
totes dues perquè la tela s'hi estiri sense esparracar-se. Els abrics i les
camises, a més, se separen de tots els pantalons. Ho vigila `tests/test_garment_legs.gd`. Es passa després de `join_weights.py`, i es pot repetir
sense efectes nous.
"""
import glob
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.dirname(HERE), HERE]
import glb_edit as ge  # noqa: E402
from join_weights import GARMENTS, smooth  # noqa: E402

COATS = ("top_doctor_coat", "top_coat_worn", "top_trench")
SKIRT = "bottom_skirt"
SHIRTS = ("top_shirt", "top_shirt_torn")      # Només se separen dels pantalons: són curtes.
ABOVE, BELOW = 0.08, 0.10       # Del maluc amunt i avall, on la tela passa de la pelvis a la cama (m).
HALF = 0.120                    # Mitja amplada de la franja compartida per les dues cames (m).
KNEE = 0.09                     # Alçada, a banda i banda del genoll, on es doblega (m).
GAP = 0.016                     # Aire entre l'abric i qualsevol pantaló (m).
REACH = 0.09                    # Més lluny, un punt de l'abric no té cap pantaló a sota (m).
ROUNDS = 4
ARMS = ("upperarm", "lowerarm", "hand", "index", "middle", "ring", "pinky", "thumb", "clavicle")
MARK = "fib_skirt"


def trousers(kind):
    """Punts i normals de tots els pantalons d'un gènere."""
    pos, normal = [], []
    for path in sorted(glob.glob(os.path.join(GARMENTS, kind, "bottom_*.glb"))):
        if SKIRT in path:
            continue
        j, b = ge.load_glb(path)
        for mesh in j["meshes"]:
            for prim in mesh["primitives"]:
                pos.append(ge.read(j, b, prim["attributes"]["POSITION"]))
                normal.append(ge.read(j, b, prim["attributes"]["NORMAL"]))
    return np.concatenate(pos).astype("f4"), np.concatenate(normal).astype("f4")


def clear(pos, tris, mask, legs):
    """Posicions amb `GAP` d'aire sobre els pantalons, sense fer-hi bonys."""
    first, same = np.unique(np.round(pos, 4), axis=0, return_inverse=True)
    same = same.reshape(-1)
    held = np.zeros(len(first))
    held[same] = mask
    t = same[tris]
    e = np.unique(np.sort(np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]), axis=1), axis=0)
    near = np.maximum(np.bincount(e.ravel(), minlength=len(first)), 1)[:, None]
    place = first.astype("f4")
    order = np.flatnonzero(held > 0.0)
    order = order[np.argsort(place[order, 1])]
    for _ in range(ROUNDS):
        push = np.zeros_like(place)
        for i in np.array_split(order, 200):
            if not len(i):
                continue
            level = (legs[0][:, 1] > place[i, 1].min() - REACH) & (legs[0][:, 1] < place[i, 1].max() + REACH)
            close, out = legs[0][level], legs[1][level]
            if not len(close):
                continue
            d = place[i][:, None] - close[None]
            far = (d ** 2).sum(axis=2)
            n = far.argmin(axis=1)
            row = np.arange(len(i))
            lack = np.clip(GAP - (d[row, n] * out[n]).sum(axis=1), 0.0, 2.0 * GAP) * (far[row, n] < REACH ** 2)
            push[i] = out[n] * (lack * held[i])[:, None]
        for _ in range(3):
            mean = np.zeros_like(push)
            np.add.at(mean, e[:, 0], push[e[:, 1]])
            np.add.at(mean, e[:, 1], push[e[:, 0]])
            push += (mean / near - push) * 0.5
        place += push
    return pos + (place - first)[same]


def follow_legs(pos, dense, names, hip, knee):
    """Pesos nous: fora del faldó queden com eren."""
    share = smooth(hip + ABOVE, hip - BELOW, pos[:, 1])
    arms = dense[:, [i for i, n in enumerate(names) if n.startswith(ARMS)]].sum(axis=1)
    share = share * (arms < 0.05)
    left = smooth(-HALF, HALF, pos[:, 0])
    calf = smooth(knee + KNEE, knee - KNEE, pos[:, 1])
    legs = np.zeros_like(dense)
    for side, part in (("_l", left), ("_r", 1.0 - left)):
        legs[:, names.index("thigh" + side)] = part * (1.0 - calf)
        legs[:, names.index("calf" + side)] = part * calf
    return dense + (legs - dense) * share[:, None], share


def run(path, legs=None, follow=True):
    j, b = ge.load_glb(path)
    extras = j["asset"].setdefault("extras", {})
    if extras.get(MARK):
        return
    chunks = [bytes(b)]
    bones = j["skins"][0]["joints"]
    names = [j["nodes"][n]["name"] for n in bones]
    rest = ge.rest_globals(j)
    hip, knee = (rest[bones[names.index(n)]][1, 3] for n in ("thigh_l", "calf_l"))
    for mesh in j["meshes"]:
        for prim in mesh["primitives"]:
            pos = ge.read(j, b, prim["attributes"]["POSITION"]).astype(float)
            joints, weights = ge.weights_of(j, b, prim)
            dense = np.zeros((len(pos), len(names)))
            np.add.at(dense, (np.arange(len(pos))[:, None], joints), weights)
            new, share = follow_legs(pos, dense, names, hip, knee)
            if not follow:
                new = dense
            order = np.argsort(-new, axis=1, kind="stable")[:, :4]
            w = np.take_along_axis(new, order, axis=1)
            w = np.round(w / np.maximum(w.sum(axis=1, keepdims=True), 1e-9) * 65535)
            w[:, 0] += 65535 - w.sum(axis=1)
            a = prim["attributes"]
            if legs is not None:
                tris = ge.read(j, b, prim["indices"]).reshape(-1, 3).astype(int)
                pos = clear(pos, tris, share, legs)
                a["POSITION"] = ge.add(j, chunks, pos.astype("<f4"), "VEC3", 5126, ge.ARRAY)
            a["JOINTS_0"] = ge.add(j, chunks, order.astype("u1"), "VEC4", 5121, ge.ARRAY)
            a["WEIGHTS_0"] = ge.add(j, chunks, w.astype("<u2"), "VEC4", 5123, ge.ARRAY, True)
    extras[MARK] = True
    ge.save_glb(path, j, ge.compact(j, b"".join(chunks)))
    print("FALDÓ" if follow else "CAMISA", os.path.relpath(path, GARMENTS))


if __name__ == "__main__":
    for kind in ("male", "female"):
        under = trousers(kind)
        for piece in SHIRTS:
            run(os.path.join(GARMENTS, kind, piece + ".glb").replace("\\", "/"), under, False)
        for piece in COATS + (SKIRT,):
            run(os.path.join(GARMENTS, kind, piece + ".glb").replace("\\", "/"), under if piece in COATS else None)
