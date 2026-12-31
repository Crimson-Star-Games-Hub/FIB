"""Kit Ciudad: edificis i peces d'exterior per a Ciudad Caos i zones futures.

Ús, des de l'arrel del projecte (sense arguments, tot el kit):
    blender --background --python assets/models/ciudad_kit_source/build_city_kit.py [-- kit_casco | KC_Nom ...]

Exporta els GLB a `ciudad_kit/` i les mides, col·lisions i ancoratges a `ciudad_kit/catalog/`.
"""
import glob
import importlib
import os
import sys
import time
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import kit_lib  # noqa: E402

MODULES = sorted(os.path.basename(f)[:-3] for f in glob.glob(os.path.join(HERE, "kit_*.py")) if not f.endswith("kit_lib.py"))
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
only = [a for a in args if a in MODULES]
for module in MODULES if len(only) < len(args) or not args else only:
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
