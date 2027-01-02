"""Fa els GLB d'armadures, cascos, barrets i màscares.

  blender -b --factory-startup --python gear/build_gear.py -- <genere> [peça,peça...]

Surten a `characters/gear/<genere>/<peça>.glb` amb l'esquelet dels personatges i
sense textures: cada primitiva porta un material `FAB_<nom>` que el joc canvia
pel teixit o metall repetit de `CharacterFabrics`. La UV va en metres.
Colors de vèrtex com els de la roba (`cloth/build_cloth.py`).
"""
import os
import sys
import time

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "cloth"), os.path.dirname(HERE)]

import drape as d  # noqa: E402
import finish as f  # noqa: E402
import glb_edit as ge  # noqa: E402
import pieces  # noqa: E402
from build_cloth import write  # noqa: E402
from gear_kit import Gear, Rig  # noqa: E402

# Materials tous: la vora desfilada hi fa bonic. Als altres seria estrany.
SOFT = ("canvas", "cotton", "knit", "felt", "webbing", "ribbon", "denim", "wool", "oilskin")
TEMPLATE = os.path.join(d.CHARACTERS, "garments", "%s", "top_tshirt.glb")


def empty_glb(gender, name):
    """GLB amb l'esquelet i un sol node de malla, buit."""
    j, b = ge.load_glb(TEMPLATE % gender)
    node = ge.mesh_nodes(j)["Garment"]
    j["meshes"][node["mesh"]].update({"name": name, "primitives": []})
    j["meshes"][node["mesh"]].pop("extras", None)
    j["materials"], j["asset"]["extras"] = [], {}
    return j, b, j["meshes"][node["mesh"]]


def save(j, b, mesh, groups, path):
    chunks = [bytes(b)]
    for mat, k in groups.items():
        j["materials"].append({"name": "FAB_" + mat, "doubleSided": True})
        prim = {"attributes": {}, "material": len(j["materials"]) - 1}
        write(j, chunks, prim, k)
        mesh["primitives"].append(prim)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    ge.save_glb(path, j, ge.compact(j, b"".join(chunks)))


def merge(parts):
    pos, uv, tris, w, base = [], [], [], [], 0
    for p in parts:
        pos.append(p["pos"]); uv.append(p["uv"]); w.append(p["w"]); tris.append(p["tris"] + base)
        base += len(p["pos"])
    return np.concatenate(pos), np.concatenate(uv), np.concatenate(tris), np.concatenate(w)


def normals(parts, pos, tris):
    """Normals suaus, menys a les peces de cantell viu (`flat`), una per cara."""
    out, base = ge.vertex_normals(pos, tris), 0
    for p in parts:
        if p.get("flat"):
            n = np.zeros_like(p["pos"])
            a, b, c = (p["pos"][p["tris"][:, k]] for k in range(3))
            for k in range(3):
                np.add.at(n, p["tris"][:, k], np.cross(b - a, c - a))
            out[base:base + len(n)] = n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)
        base += len(p["pos"])
    return out


def finish(gear, rays=32, body=None, standing=False):
    """Ajunta per material i hi cou ombra, desgast i alçada. Amb `standing`,
    l'ombra es calcula dempeus: en repòs, els genolls de la roba ampla queden
    sota la pell i sortirien negres."""
    every, body = merge(gear.parts), body or gear.rig.body
    stand = (lambda p, w: body.pose(p, *d.top_four(w))) if standing else (lambda p, w: p)
    skin = body.pose(body.pos, body.joints, body.weights) if standing else body.skin
    solids = [d.tree(stand(every[0], every[3]), every[2]), d.tree(skin, body.tris)]
    out = {}
    for mat in dict.fromkeys(p["mat"] for p in gear.parts):
        parts = [p for p in gear.parts if p["mat"] == mat]
        pos, uv, tris, w = merge(parts)
        area = np.linalg.norm(np.cross(pos[tris[:, 1]] - pos[tris[:, 0]], pos[tris[:, 2]] - pos[tris[:, 0]]), axis=1)
        tris = tris[area > 1e-10]
        normal = normals(parts, pos, tris)
        joints, weights = d.top_four(w)
        up = stand(pos, w)
        ao = f.occlusion(up, ge.vertex_normals(up, tris) if standing else normal, solids, rays=rays, offset=0.0015)
        rim = 1.0 - f.rim_distance(pos, tris) / 0.10 if mat in SOFT else np.zeros(len(pos))
        low = 1.0 - d.smooth(0.05, 0.75, pos[:, 1])
        color = np.stack([np.clip(ao, 0, 1), f.convexity(pos, tris), rim, low], axis=1)
        out[mat] = {"pos": pos, "normal": normal, "uv": uv, "tris": tris, "joints": joints, "weights": weights, "color": color,
                    "edge": np.concatenate([p["edge"] if "edge" in p else np.zeros((len(p["pos"]), 2)) for p in parts])}
    return out


def main(gender, only):
    rig = Rig(gender)
    eyes = rig.body.mesh("Eyes")[0]
    rig.eyes = (float(np.abs(eyes[:, 0]).max() - 0.0125), float((eyes[:, 1].min() + eyes[:, 1].max()) / 2), float(eyes[:, 2].max()))
    for name, make in pieces.PIECES.items():
        if only and name not in only:
            continue
        start = time.time()
        gear = Gear(rig)
        make(gear)
        groups = finish(gear)
        j, b, mesh = empty_glb(gender, name)
        save(j, b, mesh, groups, os.path.join(d.CHARACTERS, "gear", gender, name + ".glb"))
        print("EQUIP %s %s: %d triangles, %s, %.1f s" % (gender, name, sum(len(k["tris"]) for k in groups.values()),
                                                       "+".join(groups), time.time() - start), flush=True)


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:]
    main(args[0], args[1].split(",") if len(args) > 1 else [])
