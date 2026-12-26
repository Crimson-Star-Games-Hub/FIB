"""Postprocessa els GLB de personatges: modes d'alfa, cares dobles i noms.

Blender/glTF exporta totes les textures de MakeHuman amb alphaMode BLEND o
OPAQUE segons el material de Blender. Aquí fixem el mode correcte per a cada
material (pell i roba opacs, celles/pestanyes/cabells amb retall alfa, roba
doble cara perquè els baixos de màniga/faldons no semblin buits).

Ús:
  python postprocess_glb.py <characters_dir>
"""
import json
import os
import struct
import sys

ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), "..", "characters")


def load_glb(path):
    data = open(path, "rb").read()
    magic, version, length = struct.unpack_from("<III", data, 0)
    if magic != 0x46546C67:
        raise RuntimeError("No és un GLB: " + path)
    pos = 12
    json_chunk = None
    bin_chunk = b""
    while pos < length:
        clen, ctype = struct.unpack_from("<II", data, pos)
        chunk = data[pos + 8: pos + 8 + clen]
        if ctype == 0x4E4F534A:
            json_chunk = json.loads(chunk.decode("utf-8"))
        elif ctype == 0x004E4942:
            bin_chunk = chunk
        pos += 8 + clen
    return json_chunk, bin_chunk


def save_glb(path, j, bin_chunk):
    jbytes = json.dumps(j, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    while len(jbytes) % 4:
        jbytes += b" "
    b = bin_chunk
    while len(b) % 4:
        b += b"\x00"
    total = 12 + 8 + len(jbytes) + (8 + len(b) if b else 0)
    with open(path, "wb") as f:
        f.write(struct.pack("<III", 0x46546C67, 2, total))
        f.write(struct.pack("<II", len(jbytes), 0x4E4F534A))
        f.write(jbytes)
        if b:
            f.write(struct.pack("<II", len(b), 0x004E4942))
            f.write(b)


def fix_materials(j):
    for mat in j.get("materials", []):
        name = mat.get("name", "")
        if name in ("CH_Eyebrows", "CH_Eyelashes"):
            mat["alphaMode"] = "MASK"
            mat["alphaCutoff"] = 0.30
            mat["doubleSided"] = True
        elif name.startswith("CH_Hair") or name.startswith("CH_Beard"):
            mat["alphaMode"] = "MASK"
            mat["alphaCutoff"] = 0.25
            mat["doubleSided"] = True
        elif name == "CH_Garment" or name.startswith("CH_Inner"):
            mat["alphaMode"] = "OPAQUE"
            mat.pop("alphaCutoff", None)
            mat["doubleSided"] = True
        else:
            mat["alphaMode"] = "OPAQUE"
            mat.pop("alphaCutoff", None)
            mat["doubleSided"] = False


def process_file(path):
    j, b = load_glb(path)
    fix_materials(j)
    save_glb(path, j, b)
    mats = [m.get("name") for m in j.get("materials", [])]
    imgs = len(j.get("images", []))
    print("POST", os.path.relpath(path, ROOT), "mats", mats, "imgs", imgs, "bytes", os.path.getsize(path))


def main():
    targets = []
    for dp, _dns, fns in os.walk(ROOT):
        for fn in fns:
            if fn.endswith(".glb"):
                targets.append(os.path.join(dp, fn))
    for p in sorted(targets):
        process_file(p)


if __name__ == "__main__":
    main()
