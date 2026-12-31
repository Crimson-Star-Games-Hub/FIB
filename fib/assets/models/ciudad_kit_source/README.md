# Kit Ciudad: exteriors per a zones futures

Generador dels models `KC_*` de `assets/models/ciudad_kit/`. Tot és obra pròpia del projecte;
les textures PBR dels materials són CC0 d'AmbientCG.

```
blender --background --python build_city_kit.py                       # tot el kit
blender --background --python build_city_kit.py -- kit_casco          # un mòdul
blender --background --python build_city_kit.py -- KC_Quiosco KC_Pozo # peces soltes
```

Cada execució escriu els GLB i la fitxa de les peces a `ciudad_kit/catalog/<mòdul>.json`.

- `kit_lib.py`: el decorador `@asset`, col·lisions (`solid`), ancoratges (`anchor`), lletres i avisos.
- `city_parts.py`: obra i fusteria comunes (forats, balcons, cornises, persianes, botigues, terrats, bastides).
- `kit_*.py`: les peces. El generador agafa sol qualsevol mòdul nou amb aquest nom.

## Afegir una peça

```python
@asset("KC_Nom", "Títol en català", "edifici", "casco")
def nom():
    body(...)                                # modelat; el davant mira cap a -Y (el +Z de Godot)
    solid((8, 0.4, 6), (0, 0, 3))            # caixa de col·lisió: mida i centre
    anchor("door", (0, -4, 0), 0, 1.1, 2.2)  # punt útil: tipus, lloc, gir, amplada i alçada
```

1. L'origen és al terra, al mig de la peça. Les mides són en metres.
2. El generador avisa si una peça passa del pressupost de triangles o si té parts que no toquen res.
3. `tools/city_kit_showroom.gd` en fa captures sense haver d'importar-la.
4. Un mòdul nou s'afegeix a `CityKit.MODULES` (`scripts/city_kit.gd`), i un material nou a les taules de `scripts/city_material_library.gd`.
5. Després: importar, `run_tests.gd -- city_kit` i `tests/audit_city_kit.gd`.
