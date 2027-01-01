"""Mobles de les cases i equipament de l'Hospital Central.

Ús, des de l'arrel del projecte:
    blender --background --python assets/models/furniture_source/build_furniture.py [-- NOM ...]

Exporta a `casa_brutalist/` (CB_*) i `hospital_brutalist/` (BH_*). Els materials
`MAT_Fn*` són a `scripts/furniture_material_library.gd`.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True
for _dir in ("", "../mansion_hero_source", "../raso_brutalist_source"):
    sys.path.insert(0, os.path.normpath(os.path.join(HERE, _dir)))
import mansion_builder_lib as L  # noqa: E402

# El separador de cares coplanars del kit antic només serveix per a caixes i
# deforma els torns; aquí les cotes es deixen separades en modelar.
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
import furn_home  # noqa: E402
import furn_home_kitchen  # noqa: E402
import furn_home_small  # noqa: E402
import furn_ward  # noqa: E402
import furn_theatre  # noqa: E402
import furn_storage  # noqa: E402
import furn_fixtures  # noqa: E402
import furn_church  # noqa: E402
import furn_town  # noqa: E402
import furn_motel  # noqa: E402
import furn_market  # noqa: E402
import furn_stalls  # noqa: E402
import furn_deco  # noqa: E402
import furn_deco_home  # noqa: E402
import furn_plant  # noqa: E402
import furn_plant_food  # noqa: E402
import furn_plant_iron  # noqa: E402
import furn_plant_cloth  # noqa: E402
import furn_crypt  # noqa: E402
import furn_beach  # noqa: E402
import furn_camp  # noqa: E402
import furn_camp_life  # noqa: E402
import furn_sewer  # noqa: E402
import furn_bunker  # noqa: E402
import furn_bunker_machine  # noqa: E402
import furn_pickups  # noqa: E402
import furn_pickups_gear  # noqa: E402
import furn_pickups_papers  # noqa: E402
import furn_pickups_locks  # noqa: E402
import furn_pickups_motor  # noqa: E402
import furn_pickups_orbital  # noqa: E402

ASSETS = {}
for _mod in (furn_home, furn_home_kitchen, furn_home_small, furn_ward, furn_theatre, furn_storage, furn_fixtures, furn_church, furn_town, furn_motel, furn_market, furn_stalls, furn_deco, furn_deco_home, furn_plant, furn_plant_food, furn_plant_iron, furn_plant_cloth, furn_crypt, furn_beach, furn_camp, furn_camp_life, furn_sewer, furn_bunker, furn_bunker_machine, furn_pickups, furn_pickups_gear, furn_pickups_papers, furn_pickups_locks, furn_pickups_motor, furn_pickups_orbital):
    ASSETS.update(_mod.ASSETS)

FOLDERS = {"CB_": "casa_brutalist", "BH_": "hospital_brutalist", "CH_": "church_brutalist", "AH_": "ajuntament_brutalist", "RB_": "raso_brutalist", "HE_": "hero_extra", "AD_": "mansion_hero", "FB_": "factories_brutalist", "CT_": "catacumbes_brutalist", "PB_": "platja_brutalist", "CV_": "camp_vandals", "BK_": "bunker_brutalist", "PK_": "item_pickups"}
# El campament i el clavegueram comparteixen el prefix `CV_`.
SEWER = set(furn_sewer.ASSETS)

wanted = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else list(ASSETS)
for asset in wanted:
    L.ROOT = os.path.normpath(os.path.join(HERE, "..", "clavegueram_brutalist" if asset in SEWER else FOLDERS[asset[:3]]))
    L.new_scene()
    furn_lib.start()
    ASSETS[asset]()
    obj = furn_lib.finish(asset)
    print("FURN", asset, sum(len(q.vertices) - 2 for q in obj.data.polygons), [round(v, 2) for v in obj.dimensions])
