"""Genera els 17 pentinats i les 2 barbes i els posa als GLB dels personatges.

Ús (Blender només hi posa el Python, numpy i mathutils):
  blender -b --factory-startup --python hair/build_hair.py -- [opcions]
    --genere female|male   només un gènere
    --estil HairBob        només un pentinat; admet "Beard*" (la resta de la malla no es toca)
    --atles                refà també les textures

El cos, les cares, la roba i l'esquelet del GLB no es toquen: només se
substitueixen les matrius dels nodes `Hair*` i `Beard*`.
"""
import os
import sys
import time
from fnmatch import fnmatch

import bpy
import numpy as np
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.dirname(HERE)]
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sys.argv = [sys.argv[0]]

import beard_styles  # noqa: E402
import hair_atlas  # noqa: E402
import hair_styles  # noqa: E402
from groom import Head  # noqa: E402
from postprocess_glb import load_glb, save_glb  # noqa: E402

CHARACTERS = os.path.normpath(os.path.join(HERE, "..", "..", "characters"))
TEXTURES = os.path.join(CHARACTERS, "skins", "hair")
WIDTH = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
DTYPE = {5120: "i1", 5121: "u1", 5122: "<i2", 5123: "<u2", 5125: "<u4", 5126: "<f4"}


def option(name):
    return ARGS[ARGS.index(name) + 1] if name in ARGS else None


def read(j, b, i):
    a = j["accessors"][i]
    view = j["bufferViews"][a["bufferView"]]
    n = WIDTH[a["type"]]
    start = view.get("byteOffset", 0) + a.get("byteOffset", 0)
    return np.frombuffer(b, DTYPE[a["componentType"]], a["count"] * n, start).reshape(-1, n)


def add(j, chunks, array, kind, component, target, normalized=False):
    """Afegeix una matriu al final del bloc binari i en retorna l'accessor."""
    raw = array.tobytes()
    raw += b"\0" * (-len(raw) % 4)
    offset = sum(len(c) for c in chunks)
    chunks.append(raw)
    j["bufferViews"].append({"buffer": 0, "byteOffset": offset, "byteLength": len(raw), "target": target})
    acc = {"bufferView": len(j["bufferViews"]) - 1, "componentType": component, "count": len(array), "type": kind}
    if component == 5121 and target == 34962 and kind == "VEC4" and normalized:
        acc["normalized"] = True
    if kind == "VEC3":
        acc["min"] = [float(x) for x in array.min(axis=0)]
        acc["max"] = [float(x) for x in array.max(axis=0)]
    j["accessors"].append(acc)
    return len(j["accessors"]) - 1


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


def face_targets(j, b, head, org):
    """Quant mou cada forma de cara la pell que hi ha a cada punt `org`."""
    mesh = next(m for m in j["meshes"] if m["name"] == "Body")
    names = mesh["extras"]["targetNames"]
    near, weight = [], []
    for p in org:
        q, _n, i, _d = head.skin.find_nearest(Vector(p))
        tri = head.tris[i]
        a, c, d = (Vector(head.verts[k]) for k in tri)
        area = [(c - q).cross(d - q).length, (d - q).cross(a - q).length, (a - q).cross(c - q).length]
        near.append(tri)
        weight.append(np.array(area) / max(sum(area), 1e-12))
    near, weight = np.array(near), np.array(weight)[:, :, None]
    for i, name in enumerate(names):
        if name.startswith("Face"):
            move = read_target(j, b, mesh["primitives"][0]["targets"][i]["POSITION"])
            yield (move[near] * weight).sum(axis=1).astype(np.float32)


def skin(j, pos, top):
    """El cabell va amb el cap; el que passa del coll segueix el tronc."""
    names = [j["nodes"][i]["name"] for i in j["skins"][0]["joints"]]
    head, chest = names.index("head"), names.index("spine_03")
    t = np.clip((pos[:, 1] - (top - 0.36)) / 0.13, 0.0, 1.0)
    w = t * t * (3.0 - 2.0 * t)
    joints = np.zeros((len(pos), 4), np.uint8)
    joints[:, 0], joints[:, 1] = head, chest
    weights = np.zeros((len(pos), 4), np.uint8)
    weights[:, 0] = np.round(w * 255.0)
    weights[:, 1] = 255 - weights[:, 0]
    joints[weights[:, 1] == 0, 1] = 0
    return joints, weights


def weld(pos, nrm, uv, col, idx, org):
    """Ajunta els vèrtexs idèntics i empaqueta els colors en bytes."""
    col = np.round(np.clip(col, 0.0, 1.0) * 255.0).astype(np.uint8)
    rows = np.concatenate([np.round(pos, 5), np.round(nrm, 2), np.round(uv, 4), col.astype(np.float32)], axis=1)
    _u, first, inverse = np.unique(rows, axis=0, return_index=True, return_inverse=True)
    idx = inverse.reshape(-1)[idx]
    small = len(first) < 65536
    return pos[first], nrm[first], uv[first], col[first], idx.astype(np.uint16 if small else np.uint32), org[first]


def compact(j, b):
    """Treu les matrius i les imatges que ja no fa servir ningú."""
    used_mat = {p["material"] for m in j["meshes"] for p in m["primitives"] if "material" in p}
    tex_used, tex_map = set(), {}

    def textures(o):
        if isinstance(o, dict):
            for k, v in o.items():
                if k.endswith("Texture") and isinstance(v, dict) and "index" in v:
                    yield v
                yield from textures(v)
        elif isinstance(o, list):
            for v in o:
                yield from textures(v)
    for i in used_mat:
        tex_used |= {t["index"] for t in textures(j["materials"][i])}
    tex_map = {o: n for n, o in enumerate(sorted(tex_used))}
    for t in textures(j["materials"]):
        t["index"] = tex_map.get(t["index"], 0)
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
    holders = [a for a in j["accessors"] if "bufferView" in a] + [i for i in j["images"] if "bufferView" in i]
    for a in j["accessors"]:
        if "sparse" in a:
            holders += [a["sparse"]["indices"], a["sparse"]["values"]]
    views, out = {}, b""
    parts, offset, new_views = [], 0, []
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


def save_png(name, pixels):
    h, w = pixels.shape[:2]
    img = bpy.data.images.new(name, w, h, alpha=True)
    img.colorspace_settings.name = "Non-Color"
    img.alpha_mode = "CHANNEL_PACKED"
    img.pixels.foreach_set(np.flipud(pixels).astype(np.float32).ravel())
    img.filepath_raw = os.path.join(TEXTURES, name + ".png")
    img.file_format = "PNG"
    img.save()


def build_gender(gender, only):
    path = os.path.join(CHARACTERS, "base_%s.glb" % gender)
    j, b = load_glb(path)
    nodes = {n.get("name"): n for n in j["nodes"] if "mesh" in n}
    prim = j["meshes"][nodes["Body"]["mesh"]]["primitives"][0]
    head = Head(gender, read(j, b, prim["attributes"]["POSITION"]).astype(np.float64),
                read(j, b, prim["indices"]).reshape(-1, 3).astype(int))
    chunks = [bytes(b)]
    beards = beard_styles.BEARDS if gender == "male" else []
    for name, _ in hair_styles.STYLES + beards:
        if only and not fnmatch(name, only):
            continue
        start = time.time()
        kit = beard_styles if name.startswith("Beard") else hair_styles
        pos, nrm, uv, col, idx, org = weld(*kit.build(head, name))
        joints, weights = skin(j, pos, head.top)
        mesh = j["meshes"][nodes[name]["mesh"]]
        p = mesh["primitives"][0]
        mat = j["materials"][p["material"]]
        # La textura és l'atles compartit de `skins/hair`: no cal repetir-la al GLB.
        mat["pbrMetallicRoughness"] = {"metallicFactor": 0.0, "roughnessFactor": 0.6}
        mat["alphaMode"], mat["doubleSided"] = "MASK", True
        mesh["primitives"] = [{
            "attributes": {
                "POSITION": add(j, chunks, pos, "VEC3", 5126, 34962),
                "NORMAL": add(j, chunks, nrm, "VEC3", 5126, 34962),
                "TEXCOORD_0": add(j, chunks, uv, "VEC2", 5126, 34962),
                "COLOR_0": add(j, chunks, col, "VEC4", 5121, 34962, True),
                "JOINTS_0": add(j, chunks, joints, "VEC4", 5121, 34962),
                "WEIGHTS_0": add(j, chunks, weights, "VEC4", 5121, 34962, True)},
            "indices": add(j, chunks, idx, "SCALAR", 5123 if idx.dtype == np.uint16 else 5125, 34963), "material": p["material"]}]
        if kit is beard_styles:
            # Cada pèl es mou amb el punt de pell d'on surt, sense deformar-se.
            mesh["primitives"][0]["targets"] = [
                {"POSITION": add(j, chunks, move, "VEC3", 5126, 34962)} for move in face_targets(j, b, head, org)]
        print("CABELL %s %s: %d triangles, %.1f s" % (gender, name, len(idx) // 3, time.time() - start), flush=True)
    save_glb(path, j, compact(j, b"".join(chunks)))
    print("CABELL desat %s (%.1f MB)" % (path, os.path.getsize(path) / 1e6))


if "--atles" in ARGS:
    color, normal = hair_atlas.build()
    save_png("hair_cards", color)
    save_png("hair_cards_n", normal)
    print("CABELL atles fet")
if "--nomes-atles" not in ARGS:
    for g in ([option("--genere")] if option("--genere") else ["female", "male"]):
        build_gender(g, option("--estil"))
