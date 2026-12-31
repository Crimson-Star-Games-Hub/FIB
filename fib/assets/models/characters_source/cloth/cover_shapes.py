"""Shape keys `Hide_<peça>` del cos per a la roba feta des del patró.

  blender -b --factory-startup --python cloth/cover_shapes.py

Només en necessiten una de pròpia les peces que deixen els braços a l'aire; la
resta aprofita la d'una peça semblant (`CharacterWardrobe.HIDE_LIKE`). Es pot
tornar a passar: substitueix la que hi hagi.
"""
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.dirname(HERE)]

import drape as d  # noqa: E402
import glb_edit as ge  # noqa: E402

OWN = ("top_tank",)
SHRINK = 0.016         # Quant s'enfonsa la pell tapada (m).
REACH = 0.09


def cover(pos, tris, normal, garment):
    j, b = ge.load_glb(garment)
    prim = j["meshes"][0]["primitives"][0]
    cloth = ge.read(j, b, prim["attributes"]["POSITION"]).astype(float)
    bvh = d.tree(cloth, ge.read(j, b, prim["indices"]).reshape(-1, 3).astype(int))
    under = np.zeros(len(pos))
    for i in np.nonzero((pos[:, 1] > cloth[:, 1].min()) & (np.abs(pos[:, 0]) < np.abs(cloth[:, 0]).max() + 0.02))[0]:
        under[i] = bvh.ray_cast(d.Vector(pos[i] - normal[i] * 0.030), d.Vector(normal[i]), REACH)[0] is not None
    first, t, same = d.weld(pos, tris)
    edges, degree = d.neighbours(t, len(first))
    soft = under[first]
    for _ in range(3):      # Un marge de pell sencera sota la vora.
        shrunk = soft.copy()
        np.minimum.at(shrunk, edges[:, 0], soft[edges[:, 1]])
        np.minimum.at(shrunk, edges[:, 1], soft[edges[:, 0]])
        soft = shrunk if _ < 1 else d.laplacian(soft, edges, degree, 0.6)
    return -normal * (SHRINK * soft)[same][:, None]


def sink_flat(body, pos, delta):
    """La pell tapada s'enfonsa ja aplanada: un relleu petit que s'enfonsa seguint
    les seves pròpies normals es gira del revés i torna a sortir per la tela."""
    near = same_point(body.skin, pos)
    move = body.pos - body.skin
    here = np.linalg.norm(move, axis=1)[near] > 2e-4
    deep = np.linalg.norm(delta, axis=1)
    out = delta.copy()
    who = here & (deep > 0.004)
    out[who] = move[near[who]] - body.normal[near[who]] * deep[who][:, None]
    return out


def same_point(points, query):
    """Índex del punt de `points` que cau a cada posició de `query`."""
    table = {tuple(p): i for i, p in enumerate(np.round(points, 5))}
    return np.array([table.get(tuple(q), 0) for q in np.round(query, 5)])


def main(gender):
    path = os.path.join(d.CHARACTERS, "base_%s.glb" % gender)
    j, b = ge.load_glb(path)
    chunks = [bytes(b)]
    mesh = j["meshes"][ge.mesh_nodes(j)["Body"]["mesh"]]
    prim = mesh["primitives"][0]
    pos = ge.read(j, b, prim["attributes"]["POSITION"]).astype(float)
    tris = ge.read(j, b, prim["indices"]).reshape(-1, 3).astype(int)
    normal = ge.vertex_normals(pos, tris)
    names = mesh["extras"]["targetNames"]
    for name in OWN:
        delta = cover(pos, tris, normal, os.path.join(d.CHARACTERS, "garments", gender, name + ".glb"))
        target = {"POSITION": ge.add_sparse(j, chunks, delta), "NORMAL": ge.add_sparse(j, chunks, np.zeros_like(delta))}
        if "Hide_" + name in names:
            prim["targets"][names.index("Hide_" + name)] = target
        else:
            prim["targets"].append(target)
            names.append("Hide_" + name)
        print("COBERTURA", gender, name, int((np.abs(delta).max(axis=1) > 1e-6).sum()), "vèrtexs")
    body = d.Body(gender)
    for i, name in enumerate(names):
        if name.startswith("Hide_top_"):
            delta = ge.read_target(j, b"".join(chunks), prim["targets"][i]["POSITION"]).astype(float)
            prim["targets"][i]["POSITION"] = ge.add_sparse(j, chunks, sink_flat(body, pos, delta))
    mesh["weights"] = [0.0] * len(names)
    ge.save_glb(path, j, ge.compact(j, b"".join(chunks)))


if __name__ == "__main__":
    for g in ("male", "female"):
        main(g)
