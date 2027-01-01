# Hospital Universitari de Terrassa: generador del kit `HUT_`

Fa els models de `assets/models/hospital_universitari/` amb el mateix motor que el Kit Ciudad (`../ciudad_kit_source/`): `CityKit.spawn()`, `CityKit.paint()` i `CityKit.anchors()` hi funcionen igual. Les fitxes surten al `Catàleg dels kits de ciutats.md`. Tot és obra pròpia; les textures base són CC0 d'AmbientCG i la lletra dels rètols és la Barlow del joc (OFL). L'edifici és un disseny propi, no una còpia del real.

| Fitxer | Què fa |
| --- | --- |
| `hut_edifici.py` | Façanes, entrada amb marquesina, cantonada, cobertes, placa i tòtem |
| `hut_equipament.py` | Llitera moderna amb portasèrums |
| `paint_hut.py` | Textures dels rètols, amb el text ja compost (`assets/materials/hospital_universitari/`) |

## Ordres (des de `fib/`)

```
blender --background --python assets/models/ciudad_kit_source/build_city_kit.py -- hut_edifici hut_equipament
python assets/models/hospital_universitari_source/paint_hut.py
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd -- hospital_universitari city_kit
godot --headless --path . --script res://tests/audit_city_kit.gd -- HUT_
godot --headless --path . --script res://tools/city_kit_catalog.gd
```

## Muntar un bloc

Trams de 8 m; planta baixa de 4,8 m i tres plantes de 3,2 m; terrat a y = 14,4. Coordenades de Godot, bloc centrat a (0, 0) de 5 × 2 trams (40 × 16 m). En general, amb `n` × `m` trams, les façanes són a ±4n en x i a ±4m en z.

| Peça | Posició (x, y, z) | Gir |
| --- | --- | --- |
| Davant: `HUT_Facana` o `HUT_FacanaVella` | (-16, 0, 8), (8, 0, 8), (16, 0, 8) | 0 |
| Davant: `HUT_Entrada` (en val dues) | (-4, 0, 8) | 0 |
| Darrere: façanes | x = -16, -8, 0, 8 i 16; y = 0; z = -8 | 180 |
| Llevant: façanes | (20, 0, -4), (20, 0, 4) | 90 |
| Ponent: façanes | (-20, 0, -4), (-20, 0, 4) | -90 |
| `HUT_Cantonada` | (-20, 0, 8) · (20, 0, 8) · (20, 0, -8) · (-20, 0, -8) | 0 · 90 · 180 · -90 |
| `HUT_Coberta` o `HUT_CobertaTecnica` | x = -16, -8, 0, 8 i 16; y = 14,4; z = 8 i 0 | 0 |

- Alterneu `HUT_Facana` i `HUT_FacanaVella`: amb dues seguides d'iguals es nota la repetició.
- No cal cap terra a dins: per darrere les façanes són una làmina fosca i l'edifici no és transitable. L'interior és una altra escena, i s'hi entra amb una `SceneDoor` a cada ancoratge `door` de `HUT_Entrada`.
- Els llums de la marquesina són apagats. Si hi ha corrent: `CityKit.paint(entrada, {"MAT_KcGlassFrost": "MAT_KcLampWhite"})` i un llum a cada ancoratge `light` (amb `DistrictShadows.limit_light()` si fa ombra). Les franges de les portes, que són del mateix vidre, també s'encenen.
- Color dels plafons: `CityKit.paint(peça, {"MAT_KcHutPanel": "MAT_KcSignBlue"})`.

## Rètols

El català va primer i gros, i el castellà a sota i petit. El nom ja és a la marquesina de `HUT_Entrada`; `HUT_Placa` és per a una paret llisa (la tanca, l'interior) i `HUT_Totem`, per a l'accés al recinte. Les fletxes del tòtem surten de la taula `ROWS` de `paint_hut.py`: si el plànol final no hi quadra, canvieu-les i torneu a pintar.

## Equipament

Per omplir les sales, abans de demanar res de nou: `BH_HospitalBed`, `BH_Stretcher`, `BH_IVStand`, `BH_FloorMonitor`, `BH_PrivacyScreen`, `BH_Wheelchair` i la resta de l'Hospital Central (`HospitalProps`), i les peces «hospital» del `Catàleg dels assets de reserva.md`.
