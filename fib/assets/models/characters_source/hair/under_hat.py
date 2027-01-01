"""Com s'aplana cada pentinat sota un barret, com a shape keys dels GLB base.

  python hair/under_hat.py         # amb qualsevol Python (només cal numpy)

El cabell no es talla: s'enganxa al crani allà on el tapa el barret i va
recuperant el volum de la vora cap avall. `HatHigh` és per als barrets que es
queden per sobre de les orelles i `HatLow` per als que arriben al clatell; els tria
`CharacterGear`. Va després de `build_hair.py` i es pot tornar a executar.
"""
import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
import glb_edit as ge  # noqa: E402
from face_shapes import smooth  # noqa: E402

CHARACTERS = os.path.normpath(os.path.join(HERE, "..", "..", "characters"))
# Vora més baixa dels barrets de cada grup: graus d'elevació al front, a l'orella
# i al clatell, vistos des del centre del crani (`level_rim` de `gear/pieces.py`).
RIMS = {"HatHigh": (27.0, 14.0, 2.0), "HatLow": (24.0, -8.0, -18.0)}
# Gruix del cabell sota el barret (metres): la peça més fina hi deixa 7 mm.
PRESSED = 0.003
# Quant volum recupera per cada metre que s'allunya de la vora.
RELEASE = 0.9
# De la primera alçada a la segona sota la vora, el pentinat torna a ser el de sempre.
FREE = (0.060, 0.120)
NA, NE = 96, 72
# Per sota d'això el moviment no es veu i no val la pena desar-lo (metres).
TINY = 0.0010


class Skull:
    """Radi del cap en cada direcció. Mateix centre que el `Dome` de `gear_kit.py`,
    que no es pot aprofitar aquí perquè demana Blender."""

    def __init__(self, pos, tris):
        self.top = float(pos[:, 1].max())
        self.center = np.array([0.0, self.top - 0.095, 0.045])
        tris = tris[pos[tris][:, :, 1].min(axis=1) > self.top - 0.30]
        a, b, c = (pos[tris[:, k]] - self.center for k in range(3))
        e1, e2 = b - a, c - a
        az = np.radians(np.linspace(-180.0, 180.0, NA, endpoint=False))
        el = np.radians(np.linspace(-89.0, 89.0, NE))
        field = np.zeros((NE, NA))
        for i, e in enumerate(el):
            for k, t in enumerate(az):
                ray = np.array([math.sin(t) * math.cos(e), math.sin(e), math.cos(t) * math.cos(e)])
                h = np.cross(ray, e2)
                det = (e1 * h).sum(axis=1)
                safe = np.where(np.abs(det) < 1e-14, 1.0, det)
                u = -(a * h).sum(axis=1) / safe
                q = np.cross(-a, e1)
                v = (q @ ray) / safe
                r = (e2 * q).sum(axis=1) / safe
                hit = (np.abs(det) >= 1e-14) & (u >= -1e-6) & (v >= -1e-6) & (u + v <= 1.000001) & (r > 0.0)
                field[i, k] = r[hit].max() if hit.any() else 0.0
        # Llis i sense entrar mai al cap.
        raw = field.copy()
        for _ in range(4):
            pad = np.vstack([field[:1], field, field[-1:]])
            field = (pad[:-2] + 2.0 * field + pad[2:]) / 4.0
            field = (np.roll(field, 1, 1) + 2.0 * field + np.roll(field, -1, 1)) / 4.0
            field = np.maximum(field, raw)
        self.field = field

    def radius(self, az, el):
        x = ((np.degrees(az) + 180.0) % 360.0) / 360.0 * NA
        y = np.clip((np.degrees(el) + 89.0) / 178.0, 0.0, 1.0) * (NE - 1)
        x0, y0 = np.floor(x).astype(int) % NA, np.minimum(np.floor(y).astype(int), NE - 2)
        fx, fy = x - np.floor(x), y - y0
        x1, f = (x0 + 1) % NA, self.field
        return (f[y0, x0] * (1 - fx) + f[y0, x1] * fx) * (1 - fy) + (f[y0 + 1, x0] * (1 - fx) + f[y0 + 1, x1] * fx) * fy


def press(pos, skull, rim):
    """Desplaçament de cada punt del cabell amb un barret de vora `rim`."""
    v = pos - skull.center
    dist = np.maximum(np.linalg.norm(v, axis=1), 1e-6)
    az, el = np.arctan2(v[:, 0], v[:, 2]), np.arcsin(np.clip(v[:, 1] / dist, -1.0, 1.0))
    bald = skull.radius(az, el)
    edge = np.radians(np.interp(np.abs(az) / math.pi, [0.0, 0.5, 1.0], rim))
    below = np.sin(edge) * skull.radius(az, edge) - v[:, 1]
    room = PRESSED + RELEASE * np.maximum(below, 0.0)
    thick = np.maximum(dist - bald, 0.0)
    flat = room * (1.0 - np.exp(-thick / room))
    amount = (flat - thick) * (1.0 - smooth(FREE[0], FREE[1], below))
    return v / dist[:, None] * amount[:, None]


def inject(gender):
    path = os.path.join(CHARACTERS, "base_%s.glb" % gender)
    j, b = ge.load_glb(path)
    nodes, chunks = ge.mesh_nodes(j), [bytes(b)]
    prim = j["meshes"][nodes["Body"]["mesh"]]["primitives"][0]
    skull = Skull(ge.read(j, b, prim["attributes"]["POSITION"]).astype(float),
                  ge.read(j, b, prim["indices"]).reshape(-1, 3).astype(int))
    done = 0
    for name in nodes:
        if not name.startswith("Hair"):
            continue
        mesh = j["meshes"][nodes[name]["mesh"]]
        prim = mesh["primitives"][0]
        pos = ge.read(j, b, prim["attributes"]["POSITION"]).astype(float)
        # Les normals surten del volum del pentinat: es queden com són.
        prim["targets"] = [{"POSITION": ge.add_sparse(j, chunks, press(pos, skull, rim), TINY),
                            "NORMAL": ge.add_sparse(j, chunks, np.zeros_like(pos))} for rim in RIMS.values()]
        mesh.setdefault("extras", {})["targetNames"] = list(RIMS)
        mesh["weights"] = [0.0] * len(RIMS)
        done += 1
    ge.save_glb(path, j, ge.compact(j, b"".join(chunks)))
    print("BARRETS", gender, "%d pentinats (%.1f MB)" % (done, os.path.getsize(path) / 1e6))


if __name__ == "__main__":
    for g in ("female", "male"):
        inject(g)
