"""Afegeix les shape keys de forma de la cara als GLB base dels personatges.

Parteix dels GLB ja generats (`base_male.glb` / `base_female.glb`) i hi injecta
sis morph targets esparsos (POSITION) al cos i a les barbes, sense tocar
textures, materials, esquelet ni animacions:

  0 FaceOval     1 FaceRound    2 FaceSquare
  3 FaceSharp    4 FaceLong     5 FaceDiamond

Els morfismes actuen només sobre la meitat inferior del rostre (mandíbula,
galtes i mentó) amb una caiguda suau cap al coll i cap al crani, de manera que
els cabells (que no es deformen) continuen encaixant a la closca. Les barbes
reben el mateix camp de desplaçament perquè no es desenganxin de la pell.

És idempotent: si les shape keys ja existeixen, no les torna a afegir.

Ús:
  python add_face_shapes.py [ruta_glb ...]
"""
import json
import os
import struct
import sys

import numpy as np

SOURCE_DIR = os.path.dirname(os.path.abspath(__file__))
CHARS_DIR = os.path.normpath(os.path.join(SOURCE_DIR, "..", "characters"))
DEFAULT_TARGETS = [
    os.path.join(CHARS_DIR, "base_male.glb"),
    os.path.join(CHARS_DIR, "base_female.glb"),
]
FACE_SHAPE_NAMES = ["FaceOval", "FaceRound", "FaceSquare", "FaceSharp", "FaceLong", "FaceDiamond"]
MORPH_MESHES = ("Body", "BeardScruffy", "BeardFull")


def smoothstep(x, a, b):
    if abs(b - a) < 1e-9:
        return np.zeros_like(x)
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def read_glb(path):
    data = open(path, "rb").read()
    magic, version, length = struct.unpack("<III", data[:12])
    if magic != 0x46546C67:
        raise RuntimeError("No és un GLB: %s" % path)
    off = 12
    chunks = []
    while off < length:
        clen, ctype = struct.unpack("<II", data[off:off + 8])
        chunks.append([ctype, bytearray(data[off + 8:off + 8 + clen])])
        off += 8 + clen
    j = json.loads(bytes(chunks[0][1]).decode("utf-8"))
    bin_chunk = chunks[1][1]
    extra_chunks = chunks[2:]
    return j, bin_chunk, extra_chunks


def write_glb(path, j, bin_chunk, extra_chunks):
    bin_chunk = bytearray(bin_chunk)
    while len(bin_chunk) % 4:
        bin_chunk.append(0)
    j["buffers"][0]["byteLength"] = len(bin_chunk)
    json_bytes = json.dumps(j, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    while len(json_bytes) % 4:
        json_bytes += b" "
    chunks = [(0x4E4F534A, json_bytes), (0x004E4942, bytes(bin_chunk))]
    for ctype, cdata in extra_chunks:
        chunks.append((ctype, bytes(cdata)))
    total = 12 + sum(8 + len(data) for _, data in chunks)
    out = bytearray(struct.pack("<III", 0x46546C67, 2, total))
    for ctype, cdata in chunks:
        out += struct.pack("<II", len(cdata), ctype)
        out += cdata
    with open(path, "wb") as f:
        f.write(out)


def accessor_array(j, bin_chunk, idx):
    a = j["accessors"][idx]
    bv = j["bufferViews"][a["bufferView"]]
    start = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
    n = a["count"]
    comps = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[a["type"]]
    ct = {5126: "f", 5123: "H", 5125: "I", 5121: "B"}[a["componentType"]]
    dtype = np.dtype("<" + ct)
    stride = bv.get("byteStride", dtype.itemsize * comps)
    if stride == dtype.itemsize * comps:
        arr = np.frombuffer(bin_chunk, dtype=dtype, count=n * comps, offset=start)
        arr = arr.astype(np.float64)
    else:
        arr = np.array([
            struct.unpack_from("<" + ct * comps, bin_chunk, start + k * stride)
            for k in range(n)
        ], dtype=np.float64).reshape(-1)
    return arr.reshape(n, comps) if comps > 1 else arr


def find_mesh(j, name):
    for mesh in j["meshes"]:
        if mesh.get("name") == name:
            return mesh
    return None


def landmarks(j, bin_chunk):
    body = find_mesh(j, "Body")
    eyes = find_mesh(j, "Eyes")
    body_pos = accessor_array(j, bin_chunk, body["primitives"][0]["attributes"]["POSITION"])
    eyes_pos = accessor_array(j, bin_chunk, eyes["primitives"][0]["attributes"]["POSITION"])
    eye_y = float((eyes_pos[:, 1].min() + eyes_pos[:, 1].max()) * 0.5)
    eye_z = float((eyes_pos[:, 2].min() + eyes_pos[:, 2].max()) * 0.5)
    top_y = float(body_pos[:, 1].max())
    chin_y = eye_y - 0.115
    for step in range(1, 36):
        y_hi = eye_y - 0.045 - (step - 1) * 0.004
        y_lo = y_hi - 0.004
        sel = body_pos[(np.abs(body_pos[:, 0]) < 0.045) & (body_pos[:, 1] >= y_lo) & (body_pos[:, 1] < y_hi)]
        if len(sel) and float(np.percentile(sel[:, 2], 95)) < 0.112:
            chin_y = float(y_hi)
            break
    return eye_y, eye_z, top_y, chin_y


def deform(pos, shape, eye_y, eye_z, top_y, chin_y):
    x = pos[:, 0].copy()
    y = pos[:, 1].copy()
    z = pos[:, 2].copy()
    s = max((top_y - eye_y) / 0.105, 0.85)
    yn = (y - eye_y) / s
    zn = z - eye_z
    xn = x / s
    w_below = smoothstep(yn, 0.006, -0.014)
    w_chin_bound = smoothstep(yn, -0.145, -0.118)
    w_front = smoothstep(zn, -0.088, -0.030)
    w_face = w_below * w_chin_bound * w_front
    w_jaw = smoothstep(yn, -0.020, -0.072)
    w_chin = smoothstep(yn, -0.070, -0.112) * (1.0 - smoothstep(np.abs(xn), 0.012, 0.060))
    w_cheekbone = np.exp(-((yn + 0.030) / 0.026) ** 2) * w_front * (1.0 - smoothstep(yn, 0.010, 0.030))
    w_cheek_full = np.exp(-((yn + 0.052) / 0.030) ** 2) * smoothstep(np.abs(xn), 0.015, 0.045) * w_front
    side = np.sign(x)
    dx = np.zeros_like(x)
    dy = np.zeros_like(y)
    dz = np.zeros_like(z)
    if shape == 0:  # FaceOval: rostre una mica més estret i allargat que la base.
        dx += x * (-0.060 * w_jaw * w_face)
        dy -= 0.006 * w_jaw * w_face
    elif shape == 1:  # FaceRound: galtes i mandíbula més amples i plenes, cara més curta.
        dx += x * (0.100 * w_face + 0.030 * w_jaw * w_face)
        dy += 0.016 * w_jaw * w_face
        dz += 0.009 * w_cheek_full * w_face
    elif shape == 2:  # FaceSquare: mandíbula ampla i quadrada, mentó ample.
        dx += x * (0.042 * w_face + 0.115 * w_jaw * w_face)
        dx += side * 0.0050 * smoothstep(yn, -0.075, -0.112) * smoothstep(np.abs(xn), 0.012, 0.040) * w_face
        dz -= 0.0045 * w_chin * w_face
    elif shape == 3:  # FaceSharp: rostre punxagut, galtes buides i mentó prominent.
        dx += x * (-0.032 * w_face - 0.125 * w_jaw * w_face)
        dx += side * 0.0035 * w_cheekbone * w_face
        dx += x * (-0.150 * w_chin * w_face)
        dy -= 0.018 * w_chin * w_face
        dz += 0.010 * w_chin * w_face
    elif shape == 4:  # FaceLong: cara allargada i estreta.
        dy += yn * 0.135 * w_face
        dx += x * (-0.055 * w_face)
        dy -= 0.006 * w_chin * w_face
    elif shape == 5:  # FaceDiamond: pòmuls amples, mandíbula i mentó estrets.
        dx += side * 0.0085 * w_cheekbone * w_face
        dx += x * (-0.140 * w_jaw * w_face)
        dx += x * (-0.110 * w_chin * w_face)
        dy -= 0.005 * w_chin * w_face
    return np.stack([x + dx, y + dy, z + dz], axis=1)


def append_sparse_target(j, bin_chunk, mesh, deltas):
    """Afegeix un bufferView+accessor espars VEC3 i retorna l'índex d'accessor."""
    n = len(deltas)
    nonzero = np.any(np.abs(deltas) > 1e-7, axis=1)
    idx = np.nonzero(nonzero)[0].astype("<u4")
    vals = deltas[nonzero].astype("<f4")
    if len(idx) == 0:
        idx = np.array([0], dtype="<u4")
        vals = np.zeros((1, 3), dtype="<f4")
    # Alineació a 4 bytes.
    while len(bin_chunk) % 4:
        bin_chunk.append(0)
    idx_off = len(bin_chunk)
    bin_chunk.extend(idx.tobytes())
    while len(bin_chunk) % 4:
        bin_chunk.append(0)
    val_off = len(bin_chunk)
    bin_chunk.extend(vals.tobytes())
    bv_idx = len(j["bufferViews"])
    j["bufferViews"].append({
        "buffer": 0, "byteOffset": idx_off, "byteLength": int(idx.nbytes),
    })
    bv_val = len(j["bufferViews"])
    j["bufferViews"].append({
        "buffer": 0, "byteOffset": val_off, "byteLength": int(vals.nbytes),
    })
    dmin = [float(vals[:, k].min()) for k in range(3)]
    dmax = [float(vals[:, k].max()) for k in range(3)]
    acc_idx = len(j["accessors"])
    j["accessors"].append({
        "componentType": 5126,
        "count": int(n),
        "type": "VEC3",
        "min": dmin,
        "max": dmax,
        "sparse": {
            "count": int(len(idx)),
            "indices": {
                "bufferView": bv_idx,
                "byteOffset": 0,
                "componentType": 5125,
            },
            "values": {
                "bufferView": bv_val,
                "byteOffset": 0,
            },
        },
    })
    return acc_idx


def inject(path):
    j, bin_chunk, extra = read_glb(path)
    body = find_mesh(j, "Body")
    if body is None:
        raise RuntimeError("No hi ha Body a %s" % path)
    names = body.setdefault("extras", {}).setdefault("targetNames", [])
    if all(name in names for name in FACE_SHAPE_NAMES):
        print("Ja té les shape keys de cara:", path)
        return
    eye_y, eye_z, top_y, chin_y = landmarks(j, bin_chunk)
    print("landmarks", path, round(eye_y, 3), round(eye_z, 3), round(top_y, 3), round(chin_y, 3))
    for mesh_name in MORPH_MESHES:
        mesh = find_mesh(j, mesh_name)
        if mesh is None:
            continue
        prim = mesh["primitives"][0]
        if "POSITION" not in prim.get("attributes", {}):
            continue
        pos = accessor_array(j, bin_chunk, prim["attributes"]["POSITION"])
        targets = prim.setdefault("targets", [])
        mnames = mesh.setdefault("extras", {}).setdefault("targetNames", [])
        weights = mesh.get("weights")
        for shape_idx, shape_name in enumerate(FACE_SHAPE_NAMES):
            if shape_name in mnames:
                continue
            new_pos = deform(pos, shape_idx, eye_y, eye_z, top_y, chin_y)
            deltas = new_pos - pos
            acc = append_sparse_target(j, bin_chunk, mesh, deltas)
            targets.append({"POSITION": acc})
            mnames.append(shape_name)
            if weights is not None:
                weights.append(0.0)
                mesh["weights"] = weights
            moved = int(np.count_nonzero(np.any(np.abs(deltas) > 1e-7, axis=1)))
            print("  ", mesh_name, shape_name, "moved", moved)
    write_glb(path, j, bin_chunk, extra)


def main():
    targets = sys.argv[1:] if len(sys.argv) > 1 else DEFAULT_TARGETS
    for path in targets:
        inject(path)


if __name__ == "__main__":
    main()
