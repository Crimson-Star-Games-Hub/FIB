"""Corregeix les proporcions dels cossos i de tota la roba alhora.

El cos masculí de MakeHuman tenia les espatlles d'un culturista (57 cm d'amplada
per a 1,77 m) i, amb la roba a sobre, semblava inflat. Aquí s'acosten les
articulacions al tronc i s'aprima el deltoide; els braços només es desplacen,
així que les postures de les mans no canvien.

El camp de deformació surt dels pesos de cada vèrtex: cos i roba es mouen igual.
S'aplica una sola vegada per fitxer (queda apuntat a `asset.extras`).

  python refine_body.py            # amb el Python de Blender (cal numpy)
"""
import glob
import os

import numpy as np

import glb_edit as ge

CHARACTERS = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "characters"))
MARK = "fib_refined"
HEAD_MARK = "fib_head"
SKULL_NARROW = 0.055   # Proporció que s'estreny el front masculí.
SKULL_CROWN = 0.070    # I la corona, a més a més.
# Metres que s'acosta cada espatlla, quant baixa i gruix que es treu al deltoide.
SHOULDER_IN = {"male": 0.030, "female": 0.004}
SHOULDER_DOWN = {"male": 0.008, "female": 0.0}
DELTOID = {"male": 0.13, "female": 0.05}
ARM = ("upperarm_", "lowerarm_", "hand_", "thumb_", "index_", "middle_", "ring_", "pinky_")


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def move_points(pos, joints, weights, bone_names, rest, gender):
    out = pos.astype(np.float64).copy()
    for side, sign in (("l", 1.0), ("r", -1.0)):
        arm = np.array([n.startswith(ARM) and n.endswith("_" + side) for n in bone_names])
        w = (weights * arm[joints]).sum(axis=1)
        shoulder, elbow = rest["upperarm_" + side], rest["lowerarm_" + side]
        axis = elbow - shoulder
        rel = out - shoulder
        t = rel @ axis / (axis @ axis)
        radial = rel - np.outer(t, axis)
        slim = DELTOID[gender] * smooth(-0.25, 0.10, t) * (1.0 - smooth(0.35, 0.75, t)) * smooth(0.25, 0.9, w)
        out -= radial * slim[:, None]
        # La clavícula fa de transició entre el coll i el braç.
        near = smooth(0.35, 1.0, np.clip(out[:, 0] * sign / (shoulder[0] * sign), 0.0, 1.0))
        clav = (weights * (np.array(bone_names) == "clavicle_" + side)[joints]).sum(axis=1)
        k = np.clip(w + clav * near, 0.0, 1.0)
        out[:, 0] -= sign * SHOULDER_IN[gender] * k
        out[:, 1] -= SHOULDER_DOWN[gender] * k
    return out


def refine_head(path):
    """El crani masculí era quadrat i pla de dalt: s'estreny a les temples i
    s'arrodoneix. Els cabells es refan després a sobre (`hair/build_hair.py`)."""
    j, b = ge.load_glb(path)
    extras = j["asset"].setdefault("extras", {})
    if extras.get(HEAD_MARK):
        print("cap ja fet", path)
        return
    nodes, chunks = ge.mesh_nodes(j), [bytes(b)]
    eyes = ge.read(j, b, j["meshes"][nodes["Eyes"]["mesh"]]["primitives"][0]["attributes"]["POSITION"])
    eye = (eyes.min(axis=0) + eyes.max(axis=0)) * 0.5
    prim = j["meshes"][nodes["Body"]["mesh"]]["primitives"][0]
    pos = ge.read(j, b, prim["attributes"]["POSITION"]).astype(np.float64)
    tris = ge.read(j, b, prim["indices"]).reshape(-1, 3).astype(int)
    up = pos[:, 1] - eye[1]
    new = pos.copy()
    new[:, 0] *= 1.0 - SKULL_NARROW * smooth(0.012, 0.070, up) - SKULL_CROWN * smooth(0.055, 0.100, up)
    new[:, 1] += 0.006 * np.exp(-(pos[:, 0] / 0.040) ** 2) * smooth(0.070, 0.105, up)
    new[:, 2] -= 0.004 * smooth(0.030, 0.075, up) * smooth(eye[2] - 0.02, eye[2] + 0.02, pos[:, 2])
    turn = ge.vertex_normals(new, tris) - ge.vertex_normals(pos, tris)
    nrm = ge.read(j, b, prim["attributes"]["NORMAL"]).astype(np.float64) + turn
    nrm /= np.maximum(np.linalg.norm(nrm, axis=1, keepdims=True), 1e-9)
    prim["attributes"]["POSITION"] = ge.add(j, chunks, new.astype("<f4"), "VEC3", 5126, ge.ARRAY)
    prim["attributes"]["NORMAL"] = ge.add(j, chunks, nrm.astype("<f4"), "VEC3", 5126, ge.ARRAY)
    extras[HEAD_MARK] = 1
    ge.save_glb(path, j, ge.compact(j, b"".join(chunks)))
    print("CRANI", os.path.relpath(path, CHARACTERS))


def refine(path, gender):
    j, b = ge.load_glb(path)
    extras = j["asset"].setdefault("extras", {})
    if extras.get(MARK):
        print("ja fet", path)
        return
    names = [n.get("name", "") for n in j["nodes"]]
    globals_ = ge.rest_globals(j)
    rest = {n: globals_[i][:3, 3] for i, n in enumerate(names)}
    chunks = [bytes(b)]
    for node in ge.mesh_nodes(j).values():
        bones = [names[k] for k in j["skins"][node["skin"]]["joints"]]
        for prim in j["meshes"][node["mesh"]]["primitives"]:
            pos = ge.read(j, b, prim["attributes"]["POSITION"])
            tris = ge.read(j, b, prim["indices"]).reshape(-1, 3).astype(int)
            joints, weights = ge.weights_of(j, b, prim)
            new = move_points(pos, joints, weights, bones, rest, gender)
            if np.abs(new - pos).max() < 1e-6:
                continue
            prim["attributes"]["POSITION"] = ge.add(j, chunks, new.astype("<f4"), "VEC3", 5126, ge.ARRAY)
            # Només es refan les normals de la part moguda: la resta conserva les seves.
            old = ge.read(j, b, prim["attributes"]["NORMAL"]).astype(np.float64)
            turn = ge.vertex_normals(new, tris) - ge.vertex_normals(pos.astype(np.float64), tris)
            nrm = old + turn
            nrm /= np.maximum(np.linalg.norm(nrm, axis=1, keepdims=True), 1e-9)
            prim["attributes"]["NORMAL"] = ge.add(j, chunks, nrm.astype("<f4"), "VEC3", 5126, ge.ARRAY)
    # Esquelet: es desplaça l'articulació de l'espatlla en l'espai del seu pare.
    parent = {c: i for i, n in enumerate(j["nodes"]) for c in n.get("children", [])}
    shift = {}
    for side, sign in (("l", 1.0), ("r", -1.0)):
        i = names.index("upperarm_" + side)
        world = np.array([-sign * SHOULDER_IN[gender], -SHOULDER_DOWN[gender], 0.0])
        local = np.linalg.inv(globals_[parent[i]][:3, :3]) @ world
        j["nodes"][i]["translation"] = [float(x) for x in np.array(j["nodes"][i]["translation"]) + local]
        shift[i] = local
    fresh = ge.rest_globals(j)
    for s in j["skins"]:
        inv = np.stack([np.linalg.inv(fresh[k]).T for k in s["joints"]]).astype("<f4").reshape(-1, 16)
        s["inverseBindMatrices"] = ge.add(j, chunks, inv, "MAT4", 5126)
    for a in j.get("animations", []):
        for c in a["channels"]:
            if c["target"]["path"] == "translation" and c["target"]["node"] in shift:
                s = a["samplers"][c["sampler"]]
                out = ge.read(j, b, s["output"]) + shift[c["target"]["node"]]
                s["output"] = ge.add(j, chunks, out.astype("<f4"), "VEC3", 5126)
    extras[MARK] = 1
    ge.save_glb(path, j, ge.compact(j, b"".join(chunks)))
    print("PROPORCIONS", os.path.relpath(path, CHARACTERS))


if __name__ == "__main__":
    for g in ("male", "female"):
        refine(os.path.join(CHARACTERS, "base_%s.glb" % g), g)
        for garment in sorted(glob.glob(os.path.join(CHARACTERS, "garments", g, "*.glb"))):
            refine(garment, g)
    refine_head(os.path.join(CHARACTERS, "base_male.glb"))
