# Mobles d'El Raso i equipament de l'hospital

Generador dels mobles de les cases (`CB_*`), l'hospital (`BH_*`), l'església (`CH_*`), l'ajuntament (`AH_*`), el motel i el mercat (`RB_*`) i del banc de fabricació (`HE_CraftingBench`).
Tot és obra pròpia del projecte; les textures PBR dels materials són CC0 d'AmbientCG.

```
blender --background --python build_furniture.py -- CB_Bed BH_Stool
```

- `build_furniture.py`: entrada. Escriu el GLB a la carpeta del kit segons el prefix.
- `furn_lib.py`: peces comunes (coixins, tubs, torns, tiradors, llibres, ampolles, rodes...).
- `furn_home*.py`: cases. `furn_ward.py`, `furn_theatre.py`, `furn_storage.py` i `furn_fixtures.py`: hospital.
- `furn_church.py` i `furn_figures.py`: església i imatgeria. `furn_town.py`: ajuntament. `furn_motel.py`: motel. `furn_market.py` i `furn_stalls.py`: mercat.
- `furn_plant.py` (mecànica comuna, oficina i moll), `furn_plant_food.py`, `furn_plant_iron.py` i `furn_plant_cloth.py`: les tres fàbriques (`FB_*`).
- `furn_crypt.py` i `furn_bones.py`: catacumbes (`CT_*`); els ossos es poden reutilitzar en qualsevol escena.
- `furn_beach.py`: restes i natura de la Platja del Naufragi (`PB_*`).
- `furn_sewer.py`: equipament, rètols i restes del clavegueram (`CV_*`). `furn_bunker.py` i `furn_bunker_machine.py`: búnker i Inhibidor (`BK_*`).
- `furn_pickups.py`, `furn_pickups_gear.py`, `furn_pickups_papers.py`, `furn_pickups_locks.py` (ganzúes i claus), `furn_pickups_motor.py` (combustible i corretja) i `furn_pickups_orbital.py` (la clau orbital): objectes solts (`PK_*`). Les etiquetes són a `item_prints_color.jpg`, que pinta `tools/paint_item_prints.gd`.
- `furn_camp.py` i `furn_camp_life.py`: perímetre i vida del Camp dels Vàndalos (`CV_*`).
- Les figures es fan amb els cossos de `assets/models/characters/` (MakeHuman, CC0).
- `paint_town.py`: plànol, catifa i retrats de l'ajuntament. `paint_motel.py`: papers pintats i moqueta del motel (`assets/materials/ambientcg/paper*` i `carpetmotel`). Tot obra pròpia.
- `paint_textures.py`: pinta els tres quadres i la catifa de `assets/materials/furniture/` (7 JPG, 0,6 MB, obra pròpia).

Els materials `MAT_Fn*` són a `scripts/furniture_material_library.gd`.

Els generadors antics (`casa_brutalist_source/`, `hospital_brutalist_source/`) només són vàlids
per als danys de paret, la runa de guix i `BH_StripWindow`: no s'han de tornar a executar per a la resta.
