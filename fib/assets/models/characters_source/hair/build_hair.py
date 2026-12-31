"""Genera els pentinats, les barbes, les celles i les pestanyes dels GLB base.

Ús (Blender només hi posa el Python, numpy i mathutils):
  blender -b --factory-startup --python hair/build_hair.py -- [opcions]
    --genere female|male   només un gènere
    --estil HairBob        només un pentinat; admet "Beard*" i llistes amb comes
    --atles                refà també les textures

El cos, les cares, la roba i l'esquelet del GLB no es toquen: només se
substitueixen les matrius dels nodes `Hair*`, `Beard*`, `Eyebrows` i `Eyelashes`.
Després cal executar `face_shapes.py`, que hi posa les formes de cara.
"""
import os
import sys
import time
from fnmatch import fnmatch

import bpy
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.dirname(HERE)]
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
sys.argv = [sys.argv[0]]

import beard_styles  # noqa: E402
import brow_styles  # noqa: E402
import hair_atlas  # noqa: E402
import hair_styles  # noqa: E402
import hair_styles_extra  # noqa: E402
from glb_edit import ARRAY, ELEMENT, add, compact, load_glb, read, save_glb  # noqa: E402
from groom import Groom, Head  # noqa: E402

CHARACTERS = os.path.normpath(os.path.join(HERE, "..", "..", "characters"))
TEXTURES = os.path.join(CHARACTERS, "skins", "hair")
ALL_STYLES = hair_styles.STYLES + hair_styles_extra.STYLES
# Pentinats que només porta un gènere (els mateixos de `CharacterStyleLibrary`):
# el GLB de l'altre no els carrega.
ONLY_MALE = ("HairShort", "HairShortAlt", "HairMilitary", "HairSwept", "HairCrest", "HairUndercut", "HairShaved",
             "HairBalding", "HairMullet", "HairCurtains", "HairSlickPart", "HairCurlyTop", "HairManBun", "HairRoughLong")
BOTH = ("HairAfro", "HairDreads", "HairCornrows")
# Vora dels barrets: alçada sota el cim al front i al clatell (metres).
RIM_FRONT, RIM_BACK = 0.062, 0.104


def option(name):
    return ARGS[ARGS.index(name) + 1] if name in ARGS else None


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


def save_png(name, pixels):
    h, w = pixels.shape[:2]
    img = bpy.data.images.new(name, w, h, alpha=True)
    img.colorspace_settings.name = "Non-Color"
    img.alpha_mode = "CHANNEL_PACKED"
    img.pixels.foreach_set(np.flipud(pixels).astype(np.float32).ravel())
    img.filepath_raw = os.path.join(TEXTURES, name + ".png")
    img.file_format = "PNG"
    img.save()


def under_hat(pos, top):
    """0,5 a la vora d'un barret i menys cap amunt: el shader hi retalla el cabell."""
    back = np.clip((0.12 - pos[:, 2]) / 0.20, 0.0, 1.0)
    rim = top - (RIM_FRONT + (RIM_BACK - RIM_FRONT) * back)
    return np.clip(0.5 - (pos[:, 1] - rim) / 0.12, 0.0, 1.0)


def allowed(name, gender):
    return name in BOTH or (name in ONLY_MALE) == (gender == "male")


def node_for(j, nodes, name):
    """Node de la malla; si el pentinat és nou, en crea un germà de `HairAfro`."""
    if name not in nodes:
        j["materials"].append({"name": "CH_" + name})
        j["meshes"].append({"name": name, "primitives": [{"material": len(j["materials"]) - 1}]})
        twin = nodes["HairAfro"]
        node = {**{k: v for k, v in twin.items() if k != "children"}, "name": name, "mesh": len(j["meshes"]) - 1}
        j["nodes"].append(node)
        parent = next(n for n in j["nodes"] if j["nodes"].index(twin) in n.get("children", []))
        parent["children"].append(len(j["nodes"]) - 1)
        nodes[name] = node
    return nodes[name]


def drop(j, nodes, names):
    """Buida els nodes dels pentinats que aquest gènere no fa servir."""
    gone = {j["nodes"].index(nodes[n]) for n in names}
    if not gone:
        return
    keep = [i for i in range(len(j["nodes"])) if i not in gone]
    to = {o: n for n, o in enumerate(keep)}
    for n in j["nodes"]:
        if "children" in n:
            n["children"] = [to[c] for c in n["children"] if c in to]
    for sc in j["scenes"]:
        sc["nodes"] = [to[c] for c in sc["nodes"] if c in to]
    for s in j["skins"]:
        s["joints"] = [to[c] for c in s["joints"]]
        if "skeleton" in s:
            s["skeleton"] = to[s["skeleton"]]
    for a in j.get("animations", []):
        for c in a["channels"]:
            c["target"]["node"] = to[c["target"]["node"]]
    j["nodes"] = [j["nodes"][i] for i in keep]
    meshes = sorted({n["mesh"] for n in j["nodes"] if "mesh" in n})
    at = {o: n for n, o in enumerate(meshes)}
    j["meshes"] = [j["meshes"][i] for i in meshes]
    for n in j["nodes"]:
        if "mesh" in n:
            n["mesh"] = at[n["mesh"]]
    for n in names:
        del nodes[n]


def make(head, name, eyes):
    if name in brow_styles.NAMES:
        return brow_styles.build(head, name, eyes)
    if name.startswith("Beard"):
        return beard_styles.build(head, name)
    index = [n for n, _ in ALL_STYLES].index(name)
    groom = Groom(head, 100 + index)
    head.cover_ears = False
    ALL_STYLES[index][1](groom)
    return groom.arrays()


def build_gender(gender, only):
    path = os.path.join(CHARACTERS, "base_%s.glb" % gender)
    j, b = load_glb(path)
    nodes = {n.get("name"): n for n in j["nodes"] if "mesh" in n}

    def mesh_of(name):
        prim = j["meshes"][nodes[name]["mesh"]]["primitives"][0]
        return (read(j, b, prim["attributes"]["POSITION"]).astype(np.float64),
                read(j, b, prim["indices"]).reshape(-1, 3).astype(int))
    head, eyes = Head(gender, *mesh_of("Body")), mesh_of("Eyes")
    chunks = [bytes(b)]
    drop(j, nodes, [n for n, _ in ALL_STYLES if n in nodes and not allowed(n, gender)])
    names = [n for n, _ in ALL_STYLES if allowed(n, gender)] + list(brow_styles.NAMES)
    if gender == "male":
        names += [n for n, _ in beard_styles.BEARDS]
    for name in names:
        if only and not any(fnmatch(name, o) for o in only.split(",")):
            continue
        start = time.time()
        pos, nrm, uv, col, idx, _org = weld(*make(head, name, eyes))
        col[:, 3] = np.round(under_hat(pos, head.top) * 255.0)
        joints, weights = skin(j, pos, head.top)
        mesh = j["meshes"][node_for(j, nodes, name)["mesh"]]
        material = mesh["primitives"][0]["material"]
        mat = j["materials"][material]
        # La textura és l'atles compartit de `skins/hair`: no cal repetir-la al GLB.
        mat["pbrMetallicRoughness"] = {"metallicFactor": 0.0, "roughnessFactor": 0.6}
        mat["alphaMode"], mat["doubleSided"] = "MASK", True
        mesh["primitives"] = [{
            "attributes": {
                "POSITION": add(j, chunks, pos, "VEC3", 5126, ARRAY),
                "NORMAL": add(j, chunks, nrm, "VEC3", 5126, ARRAY),
                "TEXCOORD_0": add(j, chunks, uv, "VEC2", 5126, ARRAY),
                "COLOR_0": add(j, chunks, col, "VEC4", 5121, ARRAY, True),
                "JOINTS_0": add(j, chunks, joints, "VEC4", 5121, ARRAY),
                "WEIGHTS_0": add(j, chunks, weights, "VEC4", 5121, ARRAY, True)},
            "indices": add(j, chunks, idx.reshape(-1, 1), "SCALAR", 5123 if idx.dtype == np.uint16 else 5125, ELEMENT),
            "material": material}]
        # Les formes de cara les hi torna a posar `face_shapes.py`.
        mesh.pop("weights", None)
        mesh.pop("extras", None)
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
