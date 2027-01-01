"""Lectura i edició directa dels GLB de personatges amb numpy.

Permet canviar matrius concretes (posicions, pesos, shape keys...) sense tornar a
exportar des de Blender: la resta del fitxer queda igual byte a byte.
"""
import numpy as np

from postprocess_glb import load_glb, save_glb  # noqa: F401

WIDTH = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
DTYPE = {5120: "i1", 5121: "u1", 5122: "<i2", 5123: "<u2", 5125: "<u4", 5126: "<f4"}
ARRAY, ELEMENT = 34962, 34963


def read(j, b, i):
    a = j["accessors"][i]
    view = j["bufferViews"][a["bufferView"]]
    n = WIDTH[a["type"]]
    start = view.get("byteOffset", 0) + a.get("byteOffset", 0)
    return np.frombuffer(b, DTYPE[a["componentType"]], a["count"] * n, start).reshape(-1, n)


def read_target(j, b, i):
    """Desplaçaments d'una shape key, que pot ser espars."""
    a = j["accessors"][i]
    if "sparse" not in a:
        return read(j, b, i).astype(np.float64)
    out = np.zeros((a["count"], 3)) if "bufferView" not in a else read(j, b, i).astype(np.float64)
    s = a["sparse"]

    def part(spec, kind, width):
        start = j["bufferViews"][spec["bufferView"]].get("byteOffset", 0) + spec.get("byteOffset", 0)
        return np.frombuffer(b, kind, s["count"] * width, start)
    out[part(s["indices"], DTYPE[s["indices"]["componentType"]], 1)] = part(s["values"], "<f4", 3).reshape(-1, 3)
    return out


def weights_of(j, b, prim):
    """Ossos i pesos normalitzats de cada vèrtex."""
    joints = read(j, b, prim["attributes"]["JOINTS_0"]).astype(int)
    w = prim["attributes"]["WEIGHTS_0"]
    weights = read(j, b, w).astype(np.float64)
    if j["accessors"][w]["componentType"] == 5121:
        weights /= 255.0
    elif j["accessors"][w]["componentType"] == 5123:
        weights /= 65535.0
    return joints, weights / np.maximum(weights.sum(axis=1, keepdims=True), 1e-9)


def _view(j, chunks, raw, target=None):
    raw += b"\0" * (-len(raw) % 4)
    view = {"buffer": 0, "byteOffset": sum(len(c) for c in chunks), "byteLength": len(raw)}
    if target:
        view["target"] = target
    chunks.append(raw)
    j["bufferViews"].append(view)
    return len(j["bufferViews"]) - 1


def add(j, chunks, array, kind, component, target=None, normalized=False):
    """Afegeix una matriu al final del bloc binari i en retorna l'accessor."""
    acc = {"bufferView": _view(j, chunks, array.tobytes(), target), "componentType": component,
           "count": len(array), "type": kind}
    if normalized:
        acc["normalized"] = True
    if kind in ("VEC3", "SCALAR") and component == 5126:
        acc["min"] = [float(x) for x in np.atleast_2d(array.reshape(len(array), -1)).min(axis=0)]
        acc["max"] = [float(x) for x in np.atleast_2d(array.reshape(len(array), -1)).max(axis=0)]
    j["accessors"].append(acc)
    return len(j["accessors"]) - 1


def add_sparse(j, chunks, delta, eps=1e-6):
    """Shape key que només desa els vèrtexs que es mouen."""
    idx = np.nonzero(np.abs(delta).max(axis=1) > eps)[0]
    if len(idx) == 0:
        idx = np.zeros(1, int)
    # Índexs de 16 bits quan hi caben: amb tantes shape keys s'estalvien megues.
    small = len(delta) <= 65535
    idx = idx.astype("<u2" if small else "<u4")
    values = delta[idx].astype("<f4")
    acc = {"componentType": 5126, "count": len(delta), "type": "VEC3",
           "min": [float(min(x, 0.0)) for x in values.min(axis=0)],
           "max": [float(max(x, 0.0)) for x in values.max(axis=0)],
           "sparse": {"count": len(idx),
                      "indices": {"bufferView": _view(j, chunks, idx.tobytes()), "componentType": 5123 if small else 5125},
                      "values": {"bufferView": _view(j, chunks, values.tobytes())}}}
    j["accessors"].append(acc)
    return len(j["accessors"]) - 1


def vertex_normals(pos, tris):
    """Normals suaus, ajuntant els vèrtexs que només se separen per la UV."""
    _u, same = np.unique(np.round(pos, 5), axis=0, return_inverse=True)
    same = same.reshape(-1)
    t = same[tris]
    face = np.cross(pos[tris[:, 1]] - pos[tris[:, 0]], pos[tris[:, 2]] - pos[tris[:, 0]])
    acc = np.zeros((same.max() + 1, 3))
    for k in range(3):
        np.add.at(acc, t[:, k], face)
    n = acc[same]
    return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-12)


def compact(j, b):
    """Treu les matrius i les imatges que ja no fa servir ningú."""
    used_mat = {p["material"] for m in j["meshes"] for p in m["primitives"] if "material" in p}

    def textures(o):
        if isinstance(o, dict):
            for k, v in o.items():
                if k.endswith("Texture") and isinstance(v, dict) and "index" in v:
                    yield v
                yield from textures(v)
        elif isinstance(o, list):
            for v in o:
                yield from textures(v)
    tex_used = set()
    for i in used_mat:
        tex_used |= {t["index"] for t in textures(j["materials"][i])}
    tex_map = {o: n for n, o in enumerate(sorted(tex_used))}
    for t in textures(j["materials"]):
        t["index"] = tex_map.get(t["index"], 0)
    if "textures" in j:
        j["textures"] = [j["textures"][i] for i in sorted(tex_used)]
        img = sorted({t["source"] for t in j["textures"]})
        for t in j["textures"]:
            t["source"] = img.index(t["source"])
        j["images"] = [j["images"][i] for i in img]
    acc = set()
    for m in j["meshes"]:
        for p in m["primitives"]:
            acc |= set(p["attributes"].values()) | {p["indices"]}
            for t in p.get("targets", []):
                acc |= set(t.values())
    for s in j["skins"]:
        acc.add(s["inverseBindMatrices"])
    for a in j.get("animations", []):
        for s in a["samplers"]:
            acc |= {s["input"], s["output"]}
    acc = sorted(acc)
    amap = {o: n for n, o in enumerate(acc)}
    for m in j["meshes"]:
        for p in m["primitives"]:
            p["indices"] = amap[p["indices"]]
            p["attributes"] = {k: amap[v] for k, v in p["attributes"].items()}
            if "targets" in p:
                p["targets"] = [{k: amap[v] for k, v in t.items()} for t in p["targets"]]
    for s in j["skins"]:
        s["inverseBindMatrices"] = amap[s["inverseBindMatrices"]]
    for a in j.get("animations", []):
        for s in a["samplers"]:
            s["input"], s["output"] = amap[s["input"]], amap[s["output"]]
    j["accessors"] = [j["accessors"][i] for i in acc]
    holders = [a for a in j["accessors"] if "bufferView" in a] + [i for i in j.get("images", []) if "bufferView" in i]
    for a in j["accessors"]:
        if "sparse" in a:
            holders += [a["sparse"]["indices"], a["sparse"]["values"]]
    views, parts, offset, new_views = {}, [], 0, []
    for h in holders:
        i = h["bufferView"]
        if i not in views:
            v = dict(j["bufferViews"][i])
            raw = b[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]]
            v["byteOffset"] = offset
            raw += b"\0" * (-len(raw) % 4)
            parts.append(raw)
            offset += len(raw)
            views[i] = len(new_views)
            new_views.append(v)
        h["bufferView"] = views[i]
    j["bufferViews"] = new_views
    out = b"".join(parts)
    j["buffers"] = [{"byteLength": len(out)}]
    return out


def mesh_nodes(j):
    """nom del node -> node, només els que porten malla."""
    return {n.get("name"): n for n in j["nodes"] if "mesh" in n}


def rest_globals(j):
    """Transformació global de cada node en repòs (matrius 4x4)."""
    local = []
    for n in j["nodes"]:
        m = np.eye(4)
        if "matrix" in n:
            m = np.array(n["matrix"], float).reshape(4, 4).T
        else:
            x, y, z, w = n.get("rotation", (0, 0, 0, 1))
            m[:3, :3] = np.array([
                [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]) * np.array(n.get("scale", (1, 1, 1)))
            m[:3, 3] = n.get("translation", (0, 0, 0))
        local.append(m)
    parent = {c: i for i, n in enumerate(j["nodes"]) for c in n.get("children", [])}
    out = {}

    def solve(i):
        if i not in out:
            out[i] = local[i] if i not in parent else solve(parent[i]) @ local[i]
        return out[i]
    return [solve(i) for i in range(len(j["nodes"]))]
