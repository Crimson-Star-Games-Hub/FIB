# Mobles de les cases i equipament de l'hospital

Generador dels 46 mobles `CB_*` de les cases i de l'equipament `BH_*` de l'hospital.
Tot és obra pròpia del projecte; les textures PBR dels materials són CC0 d'AmbientCG.

```
blender --background --python build_furniture.py -- CB_Bed BH_Stool
```

- `build_furniture.py`: entrada. Escriu el GLB a `casa_brutalist/` o `hospital_brutalist/` segons el prefix.
- `furn_lib.py`: peces comunes (coixins, tubs, torns, tiradors, llibres, ampolles, rodes...).
- `furn_home*.py`: cases. `furn_ward.py`, `furn_theatre.py`, `furn_storage.py` i `furn_fixtures.py`: hospital.
- `paint_textures.py`: pinta els tres quadres i la catifa de `assets/materials/furniture/` (7 JPG, 0,6 MB, obra pròpia).

Els materials `MAT_Fn*` són a `scripts/furniture_material_library.gd`.

Els generadors antics (`casa_brutalist_source/`, `hospital_brutalist_source/`) només són vàlids
per als danys de paret, la runa de guix i `BH_StripWindow`: no s'han de tornar a executar per a la resta.
