"""Constructor del kit de reserva: assets fets per avançat, encara sense lloc al joc.

Ús, des de `fib/`:
    blender --background --python assets/models/reserva_source/build_reserva.py -- [NOM|familia ...]

Cada mòdul `res_<familia>.py` d'aquesta carpeta declara:
    FAMILY = "vehicles"
    ASSETS = {"RV_Nom": (funcio, "descripció en català", "terra|paret|sostre|sobretaula", ["etiqueta", ...])}
Els GLB van a `../reserva/<familia>/` i la fitxa de cada peça a `../reserva/cataleg/<modul>.json`,
que és el que llegeix `scripts/reserva_assets.gd`.
"""
import glob
import importlib
import json
import os
import sys
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
for _dir in ("", "../furniture_source", "../mansion_hero_source", "../raso_brutalist_source"):
    sys.path.insert(0, os.path.normpath(os.path.join(HERE, _dir)))
import mansion_builder_lib as L  # noqa: E402

L.RESOLVE_COPLANAR_DEFAULT = False


class _Fallback(dict):
    """A Blender només cal un color aproximat; el material bo és el de Godot."""

    def __missing__(self, key):
        return ((0.3, 0.3, 0.28, 1), 0.6, 0.0)

    def __contains__(self, key):
        return True

    def get(self, key, default=None):
        return self[key]


L.MATERIALS = _Fallback(L.MATERIALS)
import furn_lib  # noqa: E402

OUT = os.path.normpath(os.path.join(HERE, "..", "reserva"))
MOUNTS = ("terra", "paret", "sostre", "sobretaula")


def modules():
    return sorted(os.path.basename(p)[:-3] for p in glob.glob(os.path.join(HERE, "res_*.py")) if not p.endswith("_lib.py"))


def update_sheet(module, rows):
    path = os.path.join(OUT, "cataleg", module + ".json")
    data = {}
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
    data.update(rows)
    names = list(importlib.import_module(module).ASSETS)
    data = {k: data[k] for k in names if k in data}
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent="\t")
        f.write("\n")


def main():
    wanted = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    failed = []
    for module in modules():
        try:
            mod = importlib.import_module(module)
        except Exception:
            # Un altre mòdul a mig escriure no ha d'aturar el que s'ha demanat.
            if not wanted or module in wanted:
                raise
            continue
        names = [n for n in mod.ASSETS if not wanted or n in wanted or mod.FAMILY in wanted or module in wanted]
        rows = {}
        for name in names:
            fn, desc, mount, tags = mod.ASSETS[name]
            assert name.startswith("RV_") and mount in MOUNTS, name
            L.ROOT = os.path.join(OUT, mod.FAMILY)
            os.makedirs(L.ROOT, exist_ok=True)
            L.new_scene()
            furn_lib.start()
            try:
                fn()
                obj = furn_lib.finish(name)
            except Exception:
                traceback.print_exc()
                failed.append(name)
                continue
            tris = sum(len(q.vertices) - 2 for q in obj.data.polygons)
            zs = [v.co.z for v in obj.data.vertices]
            size = [round(obj.dimensions.x, 3), round(obj.dimensions.z, 3), round(obj.dimensions.y, 3)]
            rows[name] = {"familia": mod.FAMILY, "descripcio": desc, "muntatge": mount, "etiquetes": tags, "mida": size, "triangles": tris}
            print("RESERVA %s tris=%d mats=%d mida(x,alt,z)=%s z=[%.3f, %.3f]" % (name, tris, len(obj.data.materials), size, min(zs), max(zs)))
        if rows:
            update_sheet(module, rows)
    if failed:
        print("RESERVA FALLIDES:", " ".join(failed))
        sys.exit(1)


main()
