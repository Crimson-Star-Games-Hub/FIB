"""Porta els plecs de la simulació a una peça de roba ja feta i la deixa a punt.

  blender -b --factory-startup --python cloth/build_cloth.py -- <genere> <peça> <carpeta_npz>

Cada vèrtex de la peça busca el seu punt al patró simulat (`simulate.py`) i en
pren la caiguda; les butxaques, colls i costures s'hi mantenen com a relleu. Les
peces pobres es refinen, les pesants es redueixen i les parets que no es veuen
mai es treuen. Els colors de vèrtex porten: R oclusió, G desgast (0,5 neutre),
B proximitat a una vora, A alçada (brutícia de baix).

S'aplica una sola vegada per fitxer (`asset.extras.fib_cloth`).
"""
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.dirname(HERE)]

import numpy as np  # noqa: E402

import drape as d  # noqa: E402
import finish as f  # noqa: E402
import glb_edit as ge  # noqa: E402

MARK = "fib_cloth"
# Patró que segueix cada peça.
SIM = {
    "top_light": ("top_shirt", "top_shirt_torn", "top_tshirt", "top_tshirt_torn", "top_boho"),
    "top_knit": ("top_turtleneck", "top_sweater", "top_fisherman"),
    "top_heavy": ("top_jacket", "top_militar", "top_leather", "top_suit"),
    "top_coat": ("top_coat_worn", "top_doctor_coat"),
    "bottom_jeans": ("bottom_jeans", "bottom_jeans_torn", "bottom_jeans_alt", "bottom_shorts_jeans"),
    "bottom_loose": ("bottom_workpants", "bottom_militar", "bottom_trousers", "bottom_trousers_alt", "bottom_shorts"),
}
# Triangles màxims de cada mena de peça.
BUDGET = {"top_light": 18000, "top_knit": 15000, "top_heavy": 24000, "top_coat": 26000,
          "bottom_jeans": 16000, "bottom_loose": 15000}
POOR = 7000            # Per sota d'aquests triangles, la malla es refina.
SOFT = 0.055           # Mida (m) del relleu que es considera de la peça i no del cos.
RELIEF = 0.022         # Relleu màxim que es conserva.
SKIN_GAP = 0.0035
OVER_TROUSERS = 0.013  # Aire extra on la part de dalt tapa la cintura dels pantalons.


class Sim:
    def __init__(self, body, path):
        k = np.load(path)
        self.body, self.rest, self.sim, self.tris = body, k["rest"], k["sim"], k["tris"]
        self.joints, self.weights = k["joints"], k["weights"]
        self.rest_n = ge.vertex_normals(self.rest, self.tris)
        self.sim_n = ge.vertex_normals(self.sim, self.tris)
        self.move = self.sim - body.pose(self.rest, self.joints, self.weights)
        self.bvh = d.tree(self.rest, self.tris)
        self.dense = np.zeros((len(self.rest), len(body.bones)))
        np.add.at(self.dense, (np.arange(len(self.rest))[:, None], self.joints), self.weights)

    def locate(self, pos):
        tri, bary = np.empty(len(pos), int), np.empty((len(pos), 3))
        for i, p in enumerate(pos):
            q, _n, t, _d = self.bvh.find_nearest(d.Vector(p))
            tri[i], bary[i] = t, d.barycentric(np.array(q), self.rest[self.tris[t]])
        self.at = (self.tris[tri], bary)

    def take(self, values):
        idx, bary = self.at
        return np.einsum("vk,vk...->v...", bary, values[idx])


def unit(v):
    return v / np.maximum(np.linalg.norm(v, axis=1, keepdims=True), 1e-9)


def inner_walls(pos, tris, normal):
    """Per a cada vèrtex, la cara de la mateixa peça que el tapa per fora (o -1)."""
    bvh = d.tree(pos, tris)
    over, bary = np.full(len(pos), -1), np.zeros((len(pos), 3))
    for i, (p, n) in enumerate(zip(pos, normal)):
        hit = bvh.ray_cast(d.Vector(p + n * 0.0015), d.Vector(n), 0.035)
        if hit[0] is not None:
            over[i], bary[i] = hit[2], d.barycentric(np.array(hit[0]), pos[tris[hit[2]]])
    return over, bary


def fall(body, sim, pos, tris, dense, lift):
    """Posició dreta (postura del joc) i pesos nous de cada vèrtex soldat."""
    sim.locate(pos)
    q, n_rest, n_sim = sim.take(sim.rest), unit(sim.take(sim.rest_n)), unit(sim.take(sim.sim_n))
    away = pos - q
    height = (away * n_rest).sum(axis=1)
    side = away - n_rest * height[:, None]
    lateral = np.linalg.norm(side, axis=1)
    # Relleu propi: alçada menys la seva mitjana de l'entorn, a la capa de fora.
    over, bary = inner_walls(pos, tris, n_rest)
    outer = over < 0
    edges, degree = d.neighbours(tris, len(pos))
    keep = outer[edges].all(axis=1)
    edges_out = edges[keep]
    degree_out = np.bincount(edges_out.ravel(), minlength=len(pos))
    span = np.median(np.linalg.norm(pos[edges[:, 0]] - pos[edges[:, 1]], axis=1))
    ground = np.clip(height, -0.02, 0.05)
    lonely = np.nonzero(degree_out == 0)[0]
    for _ in range(int(np.clip((SOFT / span) ** 2, 8, 260))):
        ground = d.laplacian(ground, edges_out, degree_out, 0.7, lonely)
    ground[~outer] = (ground[tris[over[~outer]]] * bary[~outer]).sum(axis=1)
    relief = np.clip(height - ground, -RELIEF, RELIEF)
    joints, weights = d.top_four(dense)
    own_pose = body.pose(pos, joints, weights)
    turn = body.blend(*d.top_four(sim.take(sim.dense)))[:, :3, :3]
    cloth = sim.take(sim.sim) + n_sim * (relief + lift)[:, None] + np.einsum("vij,vj->vi", turn, side)
    # Colls, caputxes i tot el que surt del patró conserven la forma de la peça.
    loose = np.maximum(d.smooth(0.008, 0.035, lateral), d.smooth(0.035, 0.065, height))
    for _ in range(4):
        loose = d.laplacian(loose, edges, degree, 0.5)
    carried = own_pose + sim.take(sim.move) * (1.0 - 0.6 * d.smooth(0.03, 0.12, lateral))[:, None]
    out = cloth * (1.0 - loose[:, None]) + carried * loose[:, None]
    mix = sim.take(sim.dense) * (1.0 - loose[:, None]) + dense * loose[:, None]
    return out, mix


def dress(body, sim, pos, uv, tris, joints, weights, *, budget, top, inner=False, solids=()):
    """Refà una malla sencera. Retorna els atributs finals."""
    dense0 = np.zeros((len(pos), len(body.bones)))
    np.add.at(dense0, (np.arange(len(pos))[:, None], joints), weights)
    coarse, coarse_tris = pos, tris
    if len(tris) < POOR:
        pos, uv, tris = f.refine(pos, uv, tris, 2 if len(tris) < 2500 else 1)
        jo, we = d.nearest_weights(pos, coarse, coarse_tris, joints, weights, len(body.bones))
        dense0 = np.zeros((len(pos), len(body.bones)))
        np.add.at(dense0, (np.arange(len(pos))[:, None], jo), we)
    first, t, same = d.weld(pos, tris)
    p, dense = pos[first], dense0[first]
    hip = body.joint["thigh_l"][1]
    lift = np.full(len(p), -0.004 if inner else 0.0)
    gap = np.full(len(p), SKIN_GAP)
    if top:
        waist = (1.0 - d.smooth(hip + 0.08, hip + 0.20, p[:, 1])) * (np.abs(p[:, 0]) < 0.24)
        gap = gap + OVER_TROUSERS * waist * (0.2 if inner else 1.0)
    new, mix = fall(body, sim, p, t, dense, lift)
    skin = d.tree(body.posed, body.tris)
    edges, degree = d.neighbours(t, len(new))
    for _ in range(2):
        move = d.push_out(new, skin, gap) - new
        far = np.linalg.norm(new - p, axis=1) > 0.4     # Salts absurds: es deixen com estan.
        move[far] = 0.0
        soft = d.laplacian(d.laplacian(move, edges, degree, 0.5), edges, degree, 0.5)
        bigger = np.linalg.norm(move, axis=1) > np.linalg.norm(soft, axis=1)
        new = new + np.where(bigger[:, None], move, soft)
    normal = ge.vertex_normals(new, t)
    full = d.tree(new, t)
    # Parets que no es veuen mai (folres entre dues capes, dins de la roba).
    seen = f.occlusion(new, normal, [full, skin], rays=14)
    dead = seen < 0.03
    for _ in range(2):      # Es deixa un marge visible.
        alive = ~dead
        near = np.zeros(len(new), bool)
        near[edges[alive[edges[:, 0]], 1]] = True
        near[edges[alive[edges[:, 1]], 0]] = True
        dead &= ~near
    keep = ~dead[same][tris].all(axis=1)
    source_tris, source_pos = t, new
    posed, fuv, ftris = f.decimate(new[same], uv, tris[keep], budget)
    order, ftris = f.cache_order(ftris)
    posed, fuv = posed[order], fuv[order]
    jo, we = d.top_four(mix)
    jo, we = d.nearest_weights(posed, source_pos, source_tris, jo, we, len(body.bones))
    normal = ge.vertex_normals(posed, ftris)
    fw, _ft, fs = d.weld(posed, ftris)
    ao = f.occlusion(posed[fw], normal[fw], [d.tree(posed, ftris), skin] + list(solids), rays=36)[fs]
    m = body.blend(jo, we)[:, :3, :3]
    rest = body.unpose(posed, jo, we)
    rest_n = unit(np.einsum("vji,vj->vi", m, normal))
    wear = f.convexity(posed, ftris)
    rim = 1.0 - f.rim_distance(posed, ftris) / 0.10
    low = 1.0 - d.smooth(0.05, 0.75, rest[:, 1])
    color = np.stack([np.clip(ao, 0, 1), wear, rim, low], axis=1)
    return {"pos": rest, "normal": rest_n, "uv": fuv, "tris": ftris, "joints": jo, "weights": we, "color": color}


def write(j, chunks, prim, k):
    """Substitueix les matrius d'una primitiva."""
    a = prim["attributes"]
    a.clear()
    a["POSITION"] = ge.add(j, chunks, k["pos"].astype("<f4"), "VEC3", 5126, ge.ARRAY)
    a["NORMAL"] = ge.add(j, chunks, k["normal"].astype("<f4"), "VEC3", 5126, ge.ARRAY)
    a["TEXCOORD_0"] = ge.add(j, chunks, k["uv"].astype("<f4"), "VEC2", 5126, ge.ARRAY)
    if "edge" in k:        # Distància a la vora (`gear_kit.Gear.sheet`).
        a["TEXCOORD_1"] = ge.add(j, chunks, k["edge"].astype("<f4"), "VEC2", 5126, ge.ARRAY)
    a["COLOR_0"] = ge.add(j, chunks, np.round(k["color"] * 255).astype("u1"), "VEC4", 5121, ge.ARRAY, True)
    a["JOINTS_0"] = ge.add(j, chunks, k["joints"].astype("u1"), "VEC4", 5121, ge.ARRAY)
    w = np.round(k["weights"] * 65535)
    w[:, 0] += 65535 - w.sum(axis=1)
    a["WEIGHTS_0"] = ge.add(j, chunks, w.astype("<u2"), "VEC4", 5123, ge.ARRAY, True)
    small = len(k["pos"]) < 65536
    prim["indices"] = ge.add(j, chunks, k["tris"].reshape(-1, 1).astype("<u2" if small else "<u4"), "SCALAR",
                             5123 if small else 5125, ge.ELEMENT)


def build(gender, name, folder):
    start = time.time()
    path = os.path.join(d.CHARACTERS, "garments", gender, name + ".glb")
    j, b = ge.load_glb(path)
    extras = j["asset"].setdefault("extras", {})
    if extras.get(MARK):
        print("ja fet", gender, name)
        return
    body = d.Body(gender)
    body.posed = body.pose(body.pos, body.joints, body.weights)
    kind = next(k for k, v in SIM.items() if name in v)
    names = [n.get("name", "") for n in j["nodes"]]
    chunks, report = [bytes(b)], []
    for node_name, node in sorted(ge.mesh_nodes(j).items(), key=lambda kv: kv[0] != "Garment"):
        inner = node_name != "Garment"
        sim = Sim(body, os.path.join(folder, "%s_%s.npz" % (gender, "top_light" if inner else kind)))
        bones = [names[k] for k in j["skins"][node["skin"]]["joints"]]
        assert bones == body.bones
        prim = j["meshes"][node["mesh"]]["primitives"][0]
        joints, weights = ge.weights_of(j, b, prim)
        tris = ge.read(j, b, prim["indices"]).reshape(-1, 3).astype(int)
        out = dress(body, sim, ge.read(j, b, prim["attributes"]["POSITION"]).astype(float),
                    ge.read(j, b, prim["attributes"]["TEXCOORD_0"]).astype(float), tris, joints, weights,
                    budget=6000 if inner else BUDGET[kind], top=name.startswith("top"), inner=inner)
        write(j, chunks, prim, out)
        report.append("%s %d -> %d" % (node_name, len(tris), len(out["tris"])))
    extras[MARK] = 1
    ge.save_glb(path, j, ge.compact(j, b"".join(chunks)))
    print("ROBA %s %s: %s, %.0f s" % (gender, name, "; ".join(report), time.time() - start), flush=True)


if __name__ == "__main__":
    build(*sys.argv[sys.argv.index("--") + 1:][:3])
