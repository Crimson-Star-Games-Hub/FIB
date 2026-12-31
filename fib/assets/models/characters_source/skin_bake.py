"""Colors de vèrtex del cos per al shader de pell (`character_skin.gdshader`).

  blender -b --factory-startup --python skin_bake.py -- <male|female>

R oclusió (conques dels ulls, orelles, coll, dits), G greix de la pell (front,
nas i mentó brillen; les galtes no), B sang a flor de pell (galtes, nas, orelles,
genolls, colzes i artells), A zona on creix la barba. Es pot tornar a executar.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(HERE, "cloth"), HERE]

import numpy as np  # noqa: E402

import drape as d  # noqa: E402
import finish as f  # noqa: E402
import glb_edit as ge  # noqa: E402
from face_shapes import CHARACTERS, LANDMARKS, bell, smooth  # noqa: E402


def regions(pos, normal, eye, gender, joint):
    tip, base, mouth, chin = LANDMARKS[gender]
    x, y, z = pos[:, 0], pos[:, 1] - eye[1], pos[:, 2] - eye[2]
    ax = np.abs(x)
    front = smooth(-0.06, 0.0, z) * (y > chin - 0.03)
    oil = 0.30 + 0.70 * front * np.maximum.reduce([
        bell(ax, 0.0, 0.030) * smooth(0.012, 0.024, y) * smooth(0.075, 0.050, y) * 0.75,
        bell(ax, 0.0, 0.015) * bell(y, tip * 0.7, 0.026) * 1.0,
        bell(ax, 0.0, 0.020) * bell(y, chin + 0.008, 0.014) * 0.7,
        bell(ax, 0.050, 0.014) * bell(y, -0.018, 0.012) * 0.55])
    oil[(front <= 0.0)] = 0.35
    blush = np.maximum.reduce([
        front * bell(ax, 0.042, 0.018) * bell(y, -0.034, 0.018) * 0.85,
        front * bell(ax, 0.0, 0.016) * bell(y, tip, 0.012),
        smooth(0.066, 0.074, ax) * smooth(0.06, 0.045, np.abs(y)) * smooth(-0.13, -0.11, z) * smooth(-0.02, -0.04, z) * 0.9,
        front * bell(ax, 0.030, 0.016) * bell(y, -0.012, 0.006) * 0.6])
    for name, size in (("lowerarm", 0.035), ("calf", 0.050), ("index_02", 0.013), ("middle_02", 0.013),
                       ("ring_02", 0.013), ("pinky_02", 0.012), ("index_01", 0.014), ("middle_01", 0.014),
                       ("ring_01", 0.014), ("pinky_01", 0.013)):
        for side in ("_l", "_r"):
            away = np.linalg.norm(pos - joint[name + side], axis=1)
            blush = np.maximum(blush, np.exp(-(away / size) ** 2) * 0.55)
    # Barba: del bigoti al coll, amb la vora de les galtes en diagonal fins a la patilla.
    edge = mouth + 0.016 + 0.85 * np.clip(ax - 0.030, 0.0, 0.05)
    beard = smooth(edge + 0.006, edge - 0.008, y) * smooth(chin - 0.055, chin - 0.028, y) * smooth(-0.105, -0.075, z)
    beard *= 1.0 - 0.75 * bell(ax, 0.0, 0.026) * bell(y, mouth, 0.008)
    beard *= smooth(0.0, 0.010, ax + np.clip(mouth - y, 0.0, 0.02) + np.clip(y - base + 0.004, 0.0, 0.01) * 0.0 + 0.006)
    beard *= smooth(base + 0.004, base - 0.003, y) + smooth(0.030, 0.045, ax)
    return np.clip(oil, 0, 1), np.clip(blush, 0, 1), np.clip(beard, 0, 1)


def main(gender):
    path = os.path.join(CHARACTERS, "base_%s.glb" % gender)
    j, b = ge.load_glb(path)
    nodes = ge.mesh_nodes(j)
    get = lambda n: ge.read(j, b, j["meshes"][nodes[n]["mesh"]]["primitives"][0]["attributes"]["POSITION"]).astype(float)
    eyes = get("Eyes")
    eye = (eyes.min(axis=0) + eyes.max(axis=0)) * 0.5
    prim = j["meshes"][nodes["Body"]["mesh"]]["primitives"][0]
    pos, tris = get("Body"), ge.read(j, b, prim["indices"]).reshape(-1, 3).astype(int)
    normal = ge.vertex_normals(pos, tris)
    rest = ge.rest_globals(j)
    joint = {n.get("name"): rest[i][:3, 3] for i, n in enumerate(j["nodes"])}
    first, _t, same = d.weld(pos, tris)
    eye_tris = ge.read(j, b, j["meshes"][nodes["Eyes"]["mesh"]]["primitives"][0]["indices"]).reshape(-1, 3).astype(int)
    f.AO_DISTANCE = 0.09
    ao = f.occlusion(pos[first], normal[first], [d.tree(pos, tris), d.tree(eyes, eye_tris)], rays=40, offset=0.0015)[same]
    color = np.stack([ao, *regions(pos, normal, eye, gender, joint)], axis=1)
    chunks = [bytes(b)]
    prim["attributes"]["COLOR_0"] = ge.add(j, chunks, np.round(np.clip(color, 0, 1) * 255).astype("u1"), "VEC4", 5121, ge.ARRAY, True)
    ge.save_glb(path, j, ge.compact(j, b"".join(chunks)))
    print("PELL", gender, "oclusió mitjana %.2f" % ao.mean())


main(sys.argv[sys.argv.index("--") + 1])
