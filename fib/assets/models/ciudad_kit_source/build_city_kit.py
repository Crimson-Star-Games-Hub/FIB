"""Kit Ciudad: edificis i peces d'exterior per a Ciudad Caos i zones futures.

Ús, des de l'arrel del projecte (sense arguments, tot el kit):
    blender --background --python assets/models/ciudad_kit_source/build_city_kit.py [-- kit_casco | KC_Nom ...]

Exporta els GLB a la carpeta del kit (`kit_lib.KITS`) i les mides, col·lisions i ancoratges al seu `catalog/`.
Els kits de facció i de ciutat tenen els mòduls a `../ciutats_source/` (`<prefix>_*.py`), i els de
l'Hospital Universitari de Terrassa i l'hospital genèric, a `../hospital_universitari_source/` (`hut_*.py`, `hos_*.py`).
"""
import glob
import importlib
import os
import sys
import time
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
CITIES = os.path.normpath(os.path.join(HERE, "..", "ciutats_source"))
HUT = os.path.normpath(os.path.join(HERE, "..", "hospital_universitari_source"))
sys.path[:0] = [HERE, CITIES, HUT]
import kit_lib  # noqa: E402

MODULES = sorted(os.path.basename(f)[:-3] for f in glob.glob(os.path.join(HERE, "kit_*.py")) if not f.endswith("kit_lib.py"))
# `*_parts.py` són ajudants, no mòduls de peces.
MODULES += sorted(os.path.basename(f)[:-3] for f in glob.glob(os.path.join(CITIES, "*_*.py")) if not f.endswith("_parts.py"))
MODULES += sorted(os.path.basename(f)[:-3] for f in glob.glob(os.path.join(HUT, "h[ou][st]_*.py")))
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
only = [a for a in args if a in MODULES]
# Amb noms de peces només cal carregar els mòduls del seu prefix.
prefixes = {a.split("_")[0].lower() for a in args if a not in MODULES}
near = [m for m in MODULES if m in only or m.split("_")[0].replace("kit", "kc") in prefixes]
for module in near if args else MODULES:
    try:
        importlib.import_module(module)
    except Exception:
        print("ERROR en carregar", module)
        traceback.print_exc()
wanted = [n for n, s in kit_lib.CATALOG.items() if not args or n in args or s["module"] in args]
done, failed = {}, []
for name in wanted:
    t = time.time()
    try:
        done.setdefault(kit_lib.CATALOG[name]["module"], {})[name] = kit_lib.build(name)
        print("   %.1f s" % (time.time() - t))
    except Exception:
        failed.append(name)
        print("ERROR", name)
        traceback.print_exc()
for module, entries in done.items():
    kit_lib.save_catalog(module, entries)
print("FET: %d peces; errors: %s" % (len(wanted) - len(failed), failed or "cap"))
