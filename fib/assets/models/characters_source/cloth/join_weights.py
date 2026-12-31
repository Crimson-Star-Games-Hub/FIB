"""Suavitza la tela i els pesos de l'entrecuix perquè no s'esparraqui en caminar.

  python cloth/join_weights.py            # amb el Python de Blender (cal numpy)

La tela simulada deixava parracs a cavall de les dues cames, amb una punta de cada
aresta lligada a una cuixa diferent: en separar-les, s'estripaven. Aquí s'allisen la
forma i els pesos, i els vèrtexs repetits a les costures queden iguals. Ho vigila
`tests/test_garment_legs.gd`. Es passa després de
`build_cloth.py` i `new_garments.py`, i es pot repetir sense efectes nous.
"""
import glob
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.dirname(HERE)]
import glb_edit as ge  # noqa: E402

GARMENTS = os.path.normpath(os.path.join(HERE, "..", "..", "characters", "garments"))
HALF, BELOW, ABOVE = 0.060, 0.30, 0.02     # Zona de l'entrecuix al voltant de la cuixa (m).
ROUNDS = 60
MARK = "fib_joined"


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def joined(pos, tris, dense, hip):
    """Pesos i posicions nous."""
    first, same, count = np.unique(np.round(pos, 4), axis=0, return_inverse=True, return_counts=True)
    same = same.reshape(-1)
    w = np.zeros((len(first), dense.shape[1]))
    np.add.at(w, same, dense)
    w /= count[:, None]
    place = first.copy()
    if hip is not None:
        t = same[tris]
        e, sides = np.unique(np.sort(np.concatenate([t[:, [0, 1]], t[:, [1, 2]], t[:, [2, 0]]]), axis=1), axis=0, return_counts=True)
        held = np.ones(len(first))
        held[e[sides == 1].ravel()] = 0.0       # Una costura oberta no es mou: s'eixamplaria.
        e = e[e[:, 0] != e[:, 1]]
        near = np.maximum(np.bincount(e.ravel(), minlength=len(first)), 1)[:, None]
        y = first[:, 1] - hip
        mask = (1.0 - smooth(HALF * 0.5, HALF, np.abs(first[:, 0]))) * smooth(-BELOW, -BELOW * 0.8, y) * smooth(ABOVE, -0.06, y)
        for _ in range(ROUNDS):
            mean = np.zeros_like(w)
            np.add.at(mean, e[:, 0], w[e[:, 1]])
            np.add.at(mean, e[:, 1], w[e[:, 0]])
            w += (mean / near - w) * (0.7 * mask)[:, None]
            mean = np.zeros_like(place)
            np.add.at(mean, e[:, 0], place[e[:, 1]])
            np.add.at(mean, e[:, 1], place[e[:, 0]])
            place += (mean / near - place) * (0.6 * mask * held)[:, None]
    return w[same], pos + (place - first)[same]


def run(path):
    j, b = ge.load_glb(path)
    extras = j["asset"].setdefault("extras", {})
    if extras.get(MARK):
        return
    chunks, worst = [bytes(b)], 0.0
    names = [j["nodes"][n]["name"] for n in j["skins"][0]["joints"]]
    rest = ge.rest_globals(j)
    hip = rest[j["skins"][0]["joints"][names.index("thigh_l")]][1, 3] if "bottom_" in path and "skirt" not in path else None
    for mesh in j["meshes"]:
        for prim in mesh["primitives"]:
            pos = ge.read(j, b, prim["attributes"]["POSITION"]).astype(float)
            tris = ge.read(j, b, prim["indices"]).reshape(-1, 3).astype(int)
            joints, weights = ge.weights_of(j, b, prim)
            dense = np.zeros((len(pos), len(names)))
            np.add.at(dense, (np.arange(len(pos))[:, None], joints), weights)
            new, moved = joined(pos, tris, dense, hip)
            worst = max(worst, float(np.abs(new - dense).max()))
            order = np.argsort(-new, axis=1)[:, :4]
            w = np.take_along_axis(new, order, axis=1)
            w = np.round(w / np.maximum(w.sum(axis=1, keepdims=True), 1e-9) * 65535)
            w[:, 0] += 65535 - w.sum(axis=1)
            a = prim["attributes"]
            far = np.abs(moved - pos).max(axis=1) > 1e-4
            if far.any():
                normal = ge.read(j, b, a["NORMAL"]).astype(float)
                normal[far] = ge.vertex_normals(moved, tris)[far]
                a["POSITION"] = ge.add(j, chunks, moved.astype("<f4"), "VEC3", 5126, ge.ARRAY)
                a["NORMAL"] = ge.add(j, chunks, normal.astype("<f4"), "VEC3", 5126, ge.ARRAY)
            a["JOINTS_0"] = ge.add(j, chunks, order.astype("u1"), "VEC4", 5121, ge.ARRAY)
            a["WEIGHTS_0"] = ge.add(j, chunks, w.astype("<u2"), "VEC4", 5123, ge.ARRAY, True)
    extras[MARK] = True
    ge.save_glb(path, j, ge.compact(j, b"".join(chunks)))
    print("PESOS", os.path.relpath(path, GARMENTS), "canvi màxim %.2f" % worst)


if __name__ == "__main__":
    for found in sorted(glob.glob(os.path.join(GARMENTS, "*", "*.glb"))):
        run(found.replace("\\", "/"))
