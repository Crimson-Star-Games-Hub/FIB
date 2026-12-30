"""Afegeix el gest de la cara als GLB base dels personatges.

Injecta morph targets esparsos (com `add_face_shapes.py`, d'on surten els ajudants):

  Blink               parpella de dalt tancada (cos i pestanyes)
  Talk                boca oberta: la mandíbula gira pel seu eix (cos i barbes)
  Hide_UnderwearTop   pell enfonsada sota la samarreta interior
  Hide_UnderwearBottom  i sota la roba interior de baix

Les parpelles giren sobre el globus de l'ull, i no baixen en línia recta: així no
el travessen. Als llavis, el tall entre el de dalt i el de baix és una línia de la
textura (`MOUTH_U`), perquè les dues cares es toquen i la posició no les distingeix.

És idempotent: les shape keys que ja hi són no es tornen a afegir.

Ús (necessita `mathutils`):
  blender -b --factory-startup --python add_face_expressions.py [-- ruta_glb ...]
"""
import os
import sys

import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from add_face_shapes import (DEFAULT_TARGETS, accessor_array, append_sparse_target,  # noqa: E402
                             find_mesh, landmarks, read_glb, smoothstep, write_glb)

# Línia dels llavis, centre i mitja amplada de la boca, a la textura de pell.
MOUTH_U, MOUTH_V, MOUTH_HALF = 0.9091, 0.5168, 0.034
# Racó de la textura amb l'interior de la boca (com `character_skin.gdshader`).
CAVITY_UV = (0.772, 0.855)
JAW_ANGLE = np.radians(6.5)
BLINK_COVER = 1.0
# Fins a quants radis de l'ull la pell segueix la parpella.
LID_REACH = (1.08, 1.42)
# Quant s'encongeix l'interior de la boca, que travessava les galtes.
CAVITY_SHRINK = 0.010
HIDE_INSET = 0.012
HIDE_REACH = 0.030


def smoothstep(x, a, b):
    """Com el d'add_face_shapes.py, però els límits poden canviar a cada punt."""
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def attributes(j, b, name):
    mesh = find_mesh(j, name)
    if mesh is None:
        return None
    prim = mesh["primitives"][0]
    at = prim["attributes"]
    return {"mesh": mesh, "P": accessor_array(j, b, at["POSITION"]),
            "N": accessor_array(j, b, at["NORMAL"]), "U": accessor_array(j, b, at["TEXCOORD_0"]),
            "I": accessor_array(j, b, prim["indices"]).astype(int).reshape(-1, 3)}


def welded(pos):
    """Índex del punt soldat de cada vèrtex: les costures de textura en tenen dos."""
    return np.unique(np.round(pos, 5), axis=0, return_inverse=True)[1].reshape(-1)


def weld_mean(ids, values):
    count = np.bincount(ids).astype(float)
    if values.ndim == 1:
        return (np.bincount(ids, values) / count)[ids]
    return np.stack([(np.bincount(ids, values[:, k]) / count)[ids] for k in range(values.shape[1])], 1)


def shrink_cavity(j, b, body):
    """Encongeix l'interior de la boca sense separar-lo dels llavis, on hi va soldat."""
    extras = body["mesh"].setdefault("extras", {})
    if extras.get("cavity_shrunk"):
        return
    p, u = body["P"], body["U"]
    ids = welded(p)
    inner = (u[:, 0] > CAVITY_UV[0]) & (u[:, 1] > CAVITY_UV[1])
    rim = np.unique(p[inner & np.isin(ids, ids[~inner])], axis=0)
    print("   vora de la boca", len(rim), "de", int(inner.sum()))
    d = np.linalg.norm(p[inner][:, None] - rim[None], axis=2).min(1)
    n = weld_mean(ids, body["N"])[inner]
    p[inner] += n * (CAVITY_SHRINK * smoothstep(d, 0.0, 0.020))[:, None]
    acc = j["accessors"][body["mesh"]["primitives"][0]["attributes"]["POSITION"]]
    view = j["bufferViews"][acc["bufferView"]]
    assert view.get("byteStride", 12) == 12
    start = view.get("byteOffset", 0) + acc.get("byteOffset", 0)
    b[start:start + p.shape[0] * 12] = p.astype("<f4").tobytes()
    extras["cavity_shrunk"] = True


def eye_balls(eyes):
    out = []
    for side in (-1, 1):
        e = eyes[eyes[:, 0] * side > 0]
        lo, hi = e.min(0), e.max(0)
        r = (hi[0] - lo[0]) * 0.5
        out.append((np.array([(lo[0] + hi[0]) * 0.5, (lo[1] + hi[1]) * 0.5, hi[2] - r]), r))
    return out


def polar(pos, center):
    d = pos - center
    return d, np.degrees(np.arctan2(d[:, 1], d[:, 2])), np.hypot(d[:, 1], d[:, 2])


def lid_margins(body, center, r):
    """Angle de la vora de cada parpella al llarg de l'ull: el buit més gran."""
    d, th, _ = polar(body, center)
    near = (np.linalg.norm(d, axis=1) < r * 1.35) & (d[:, 2] > 0)
    xs, up, low = [], [], []
    for x in np.arange(-0.78, 0.79, 0.12) * r:
        t = np.sort(th[near & (np.abs(d[:, 0] - x) < r * 0.13) & (np.abs(th) < 50)])
        k = int(np.argmax(np.diff(t)))
        xs.append(x / r)
        low.append(t[k])
        up.append(t[k + 1])
    return np.polyfit(xs, up, 2), np.polyfit(xs, low, 2)


def blink(pos, balls, margins):
    out = pos.copy()
    for (center, r), (up, low) in zip(balls, margins):
        d, th, rad = polar(pos, center)
        x = d[:, 0] / r
        xc = np.clip(x, -1.0, 1.0)
        tu, tl = np.polyval(up, xc), np.polyval(low, xc)
        gap = np.maximum(tu - tl, 0.0)
        dist = np.linalg.norm(d, axis=1) / r
        near = (d[:, 2] > 0) & (th > (tu + tl) * 0.5)
        w = (1.0 - smoothstep(th, tu + 4.0, tu + 48.0)) * (1.0 - smoothstep(np.abs(x), 0.85, 1.25))
        # La pell de sota la cella sobresurt de l'ull i es queda al seu lloc.
        w = w * (1.0 - smoothstep(dist, LID_REACH[0], LID_REACH[1]))
        # Les cares de dins i la sola de la vora acompanyen la parpella senceres.
        turn = np.radians(-gap * BLINK_COVER * w)
        y = d[:, 1] * np.cos(turn) + d[:, 2] * np.sin(turn)
        z = -d[:, 1] * np.sin(turn) + d[:, 2] * np.cos(turn)
        moved = np.stack([pos[:, 0], center[1] + y, center[2] + z], 1)
        out[near] = moved[near]
    return out - pos


def jaw_weight(body, mouth_y, chin_y, eye_z):
    p, u = body["P"], body["U"]
    du, dv = u[:, 0] - MOUTH_U, np.abs(u[:, 1] - MOUTH_V)
    half = 0.010 + 0.30 * np.maximum(dv - MOUTH_HALF, 0.0)
    soft = smoothstep(du, -half, half)
    w = (du > 0) + (soft - (du > 0)) * smoothstep(dv / MOUTH_HALF, 0.35, 1.0)
    cavity = (u[:, 0] > CAVITY_UV[0]) & (u[:, 1] > CAVITY_UV[1])
    w[cavity] = 1.0 - smoothstep(p[cavity, 1], mouth_y - 0.006, mouth_y + 0.004)
    w = w * smoothstep(p[:, 1], chin_y - 0.040, chin_y - 0.004)
    w = w * smoothstep(p[:, 2], eye_z - 0.085, eye_z - 0.030)
    # La resta del cos comparteix textura amb la cara i no s'ha de moure.
    w[(p[:, 1] < chin_y - 0.045) | (p[:, 1] > mouth_y + 0.06)] = 0.0
    return weld_mean(welded(p), w)


def jaw(pos, w, hinge):
    d = pos - hinge
    a = JAW_ANGLE * w
    y = d[:, 1] * np.cos(a) - d[:, 2] * np.sin(a)
    z = d[:, 1] * np.sin(a) + d[:, 2] * np.cos(a)
    return np.stack([pos[:, 0], hinge[1] + y, hinge[2] + z], 1) - pos


def nearest_weight(points, body_pos, weight, k=4):
    out = np.zeros(len(points))
    sel = weight > -1
    q, qw = body_pos[sel], weight[sel]
    for i in range(0, len(points), 512):
        d = np.linalg.norm(points[i:i + 512, None] - q[None], axis=2)
        idx = np.argpartition(d, k, axis=1)[:, :k]
        inv = 1.0 / (np.take_along_axis(d, idx, 1) + 1e-4)
        out[i:i + 512] = (qw[idx] * inv).sum(1) / inv.sum(1)
    return out


def hidden(body, cloth):
    """Pell tapada per una peça: mirant enfora, la troba a prop. Se'n treu la vora."""
    tree = BVHTree.FromPolygons([Vector(v) for v in cloth["P"]], cloth["I"].tolist())
    ids = welded(body["P"])
    n = weld_mean(ids, body["N"])
    n /= np.maximum(np.linalg.norm(n, axis=1), 1e-9)[:, None]
    low, high = cloth["P"].min(0) - 0.02, cloth["P"].max(0) + 0.02
    inside = np.all((body["P"] > low) & (body["P"] < high), axis=1)
    cov = np.zeros(len(ids))
    for i in np.nonzero(inside)[0]:
        start = Vector(body["P"][i] - n[i] * HIDE_INSET)
        if tree.ray_cast(start, Vector(n[i]), HIDE_REACH + HIDE_INSET)[0] is not None:
            cov[i] = 1.0
    cov = np.floor(weld_mean(ids, cov) + 1e-6)
    keep = np.ones(ids.max() + 1)
    tri = ids[body["I"]]
    bad = cov[body["I"]].min(1) < 1
    keep[tri[bad].reshape(-1)] = 0
    return -n * HIDE_INSET * keep[ids][:, None]


def add(j, b, mesh, name, deltas):
    extras = mesh.setdefault("extras", {})
    names = extras.setdefault("targetNames", [])
    if name in names:
        return
    mesh["primitives"][0].setdefault("targets", []).append(
        {"POSITION": append_sparse_target(j, b, mesh, deltas)})
    names.append(name)
    mesh["weights"] = [0.0] * len(names)
    print("  ", mesh["name"], name, int(np.any(np.abs(deltas) > 1e-7, axis=1).sum()),
          "max %.1f mm" % (np.linalg.norm(deltas, axis=1).max() * 1000))


def inject(path):
    j, b, extra = read_glb(path)
    body = attributes(j, b, "Body")
    eye_y, eye_z, _top, chin_y = landmarks(j, b)
    shrink_cavity(j, b, body)
    p, u = body["P"], body["U"]
    print(path, "mentó", round(chin_y, 3))
    balls = eye_balls(attributes(j, b, "Eyes")["P"])
    margins = [lid_margins(p, c, r) for c, r in balls]
    lash = attributes(j, b, "Eyelashes")
    add(j, b, body["mesh"], "Blink", blink(p, balls, margins))
    add(j, b, lash["mesh"], "Blink", blink(lash["P"], balls, margins))
    line = (np.abs(u[:, 0] - MOUTH_U) < 0.004) & (np.abs(u[:, 1] - MOUTH_V) < 0.004)
    mouth_y = float(p[line, 1].mean())
    hinge = np.array([0.0, eye_y - 0.030, eye_z - 0.075])
    weight = jaw_weight(body, mouth_y, chin_y, eye_z)
    add(j, b, body["mesh"], "Talk", jaw(p, weight, hinge))
    face = (u[:, 0] > 0.6) & (u[:, 1] < CAVITY_UV[1]) & (p[:, 1] > chin_y - 0.08)
    for name in ("BeardScruffy", "BeardFull"):
        beard = attributes(j, b, name)
        if beard is not None:
            w = nearest_weight(beard["P"], p[face], weight[face])
            add(j, b, beard["mesh"], "Talk", jaw(beard["P"], w, hinge))
    for name in ("UnderwearTop", "UnderwearBottom"):
        add(j, b, body["mesh"], "Hide_" + name, hidden(body, attributes(j, b, name)))
    write_glb(path, j, b, extra)


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for target in args or DEFAULT_TARGETS:
        inject(target)
