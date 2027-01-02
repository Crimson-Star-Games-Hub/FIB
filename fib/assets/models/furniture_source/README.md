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

## Obra, sales i generadors antics

- **Obra i sales dels kits:** es generen amb `../raso_brutalist_source/pilot_*.py` (cases, teulades, fàbriques, ajuntament, portes, església, catacumbes, clavegueram, búnquer, platja, vaixell, motel, mercat, interiors de la mansió i del motel, etc.). El punt d'entrada d'El Raso és `../raso_brutalist_source/build_raso_pilot.py -- <peça>`.
- **Mansió Art Deco:** `furn_deco.py`, `furn_deco_home.py`, `../raso_brutalist_source/pilot_mansion_inside.py` i `pilot_deco_kit.py`.
- **No s'han de tornar a executar sencers els generadors antics:** `ajuntament_brutalist_source/`, `bunker_brutalist_source/`, `casa_brutalist_source/`, `catacumbes_brutalist_source/`, `church_brutalist_source/`, `clavegueram_brutalist_source/`, `factories_brutalist_source/`, `hospital_brutalist_source/`, `mansion_hero_source/`, `platja_brutalist_source/` i `raso_brutalist_source/build_raso_assets.py`; sobreescriurien els models refets.
- **Excepcions que encara surten de generadors antics:** `CB_WallPeel`, `CB_WallMold`, `CB_WallBrickPatch`, `CB_WallCrack` i `CB_PlasterRubble` (cases); `BH_StripWindow` (hospital); `BK_ControlTerminal` (búnquer; l'àlies `terminal` fa servir `HE_ControlTerminal`); i de `platja_brutalist_source/build_platja_assets.py` els pins, el matoll, la foguera, la runa i les dunes A/B (l'escena no els fa servir).
