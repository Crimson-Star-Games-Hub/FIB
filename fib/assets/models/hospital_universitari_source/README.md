# Hospitals: generador dels kits `HUT_` i `HOS_`

Dos kits amb el mateix motor que el Kit Ciudad (`../ciudad_kit_source/`): `CityKit.spawn()`, `CityKit.paint()` i `CityKit.anchors()` hi funcionen igual, i les fitxes surten al `Catàleg dels kits de ciutats.md`.

- **`HUT_`** (`assets/models/hospital_universitari/`): l'**Hospital Universitari de Terrassa**, fet a partir de fotos de l'hospital de debò i envellit un segle i mig: pintura saltada fins al totxo i plantes de dalt esfondrades. El logotip real no hi surt.
- **`HOS_`** (`assets/models/hospital_generic/`): un **hospital genèric sense cap nom**, modern i de formigó clar, per a qualsevol hospital inventat.

Tot és obra pròpia; les textures base són CC0 d'AmbientCG i la lletra dels rètols és la Barlow del joc (OFL). L'emblema de Terra Lliure està redibuixat de la imatge que va passar l'usuari.

| Fitxer | Què fa |
| --- | --- |
| `hospital_parts.py` | Ajudants dels dos kits: junta sense desgast, formigó saltat, fulla de porta, jardinera |
| `hut_parts.py` | Mides de l'hospital de Terrassa, façana, murs esbotzats, forjats trencats i runa |
| `hut_edifici.py` | Trams sencers, escala, cap del bloc, cos d'entrada, marquesina, lletres i terrat |
| `hut_ruina.py` | Tram i cap esfondrats, runa i marquesina caiguda |
| `hut_retols.py` | Placa, tòtem i banderes de Terra Lliure |
| `hut_equipament.py` | Llitera moderna amb portasèrums |
| `hos_edifici.py` | Hospital genèric: façanes, entrada, cantonada i cobertes |
| `paint_hut.py` | Textures dels rètols i de la bandera (`assets/materials/hospital_universitari/`) |

## Ordres (des de `fib/`)

```
blender --background --python assets/models/ciudad_kit_source/build_city_kit.py -- hut_edifici hut_ruina hut_retols hut_equipament hos_edifici
python assets/models/hospital_universitari_source/paint_hut.py
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd -- hospital_universitari city_kit
godot --headless --path . --script res://tests/audit_city_kit.gd -- HUT_
godot --headless --path . --script res://tests/audit_city_kit.gd -- HOS_
godot --headless --path . --script res://tools/city_kit_catalog.gd
```

## Muntar l'hospital de Terrassa (`HUT_`)

Cada tram fa tota la fondària del bloc (14 m), amb façana davant i darrere, i es posen **en fila sobre X** amb l'origen a la línia de façana. Planta baixa de 4,5 m, vuit de 3,3, la de lames fosques i terrat a y = 33,1. La composició sencera és a `scripts/ciutats/maqueta_hospital_universitari.gd`.

| Peça | Amplada | On va |
| --- | --- | --- |
| `HUT_Tram`, `HUT_TramVell`, `HUT_TramEsfondrat` | 8 m | En fila, alternats. Girats 180° i moguts 14 m enrere ensenyen l'altra cara: l'esfondrat hi aguanta més amunt |
| `HUT_Escala` | 4 m | Entre les dues ales. La de +X va 1,6 m més endavant que l'escala; la de -X, 0,4 més enrere |
| `HUT_Testera`, `HUT_TesteraEsfondrada` | 4 m | Cap de -X. Per al de +X, 180° i 14 m enrere |
| `HUT_Podi` | 36 m | Davant del bloc, clavat 2 m dins de l'ala avançada |
| `HUT_Marquesina`, `HUT_MarquesinaTrencada` | 14 m | Arrambades al podi, amb un buit de 8 m davant de les portes |
| `HUT_Lletres` (40 m), `HUT_Terrat` | – | Al terrat, y = 33,13. Cap tram esfondrat a sota de les lletres |
| `HUT_Runa` | 9 m | Al peu de cada esfondrament |
| `HUT_Bandera`, `HUT_BanderaTerrat` | – | On mani Terra Lliure; sobre el podi, y = 13,13 |

- El desgast de la pintura el fa el material `MAT_KcHutRender` (capa d'arrebossat sobre totxo de `CityMaterialLibrary.STUCCO`): per canviar-ne el color o quanta pintura queda, és una sola fila.
- **Bandera:** el drap té UV pròpies i el material `MAT_KcClothTerraLliure` (`CityStyleMaterials.PAINTED_CLOTH`), que és d'`hero_pbr` com la resta de teles; per això `FlagWind` la mou igual que les altres. Una altra bandera pintada és una textura i una fila d'aquesta taula. Pel darrere el dibuix es veu girat, com en una bandera de debò.
- No s'hi entra: l'interior és una altra escena, amb una `SceneDoor` davant de les portes de `HUT_Podi` (ancoratges `door`).

## Muntar un bloc genèric (`HOS_`)

Trams de 8 m; planta baixa de 4,8 m i tres plantes de 3,2 m; terrat a y = 14,4. Coordenades de Godot, bloc centrat a (0, 0) de 5 × 2 trams (40 × 16 m). En general, amb `n` × `m` trams, les façanes són a ±4n en x i a ±4m en z.

| Peça | Posició (x, y, z) | Gir |
| --- | --- | --- |
| Davant: `HOS_Facana` o `HOS_FacanaVella` | (-16, 0, 8), (8, 0, 8), (16, 0, 8) | 0 |
| Davant: `HOS_Entrada` (en val dues) | (-4, 0, 8) | 0 |
| Darrere: façanes | x = -16, -8, 0, 8 i 16; y = 0; z = -8 | 180 |
| Llevant: façanes | (20, 0, -4), (20, 0, 4) | 90 |
| Ponent: façanes | (-20, 0, -4), (-20, 0, 4) | -90 |
| `HOS_Cantonada` | (-20, 0, 8) · (20, 0, 8) · (20, 0, -8) · (-20, 0, -8) | 0 · 90 · 180 · -90 |
| `HOS_Coberta` o `HOS_CobertaTecnica` | x = -16, -8, 0, 8 i 16; y = 14,4; z = 8 i 0 | 0 |

- Alterneu `HOS_Facana` i `HOS_FacanaVella`: amb dues seguides d'iguals es nota la repetició.
- No cal cap terra a dins: per darrere les façanes són una làmina fosca i l'edifici no és transitable. L'interior és una altra escena, i s'hi entra amb una `SceneDoor` a cada ancoratge `door` de `HOS_Entrada`.
- Els llums de la marquesina són apagats. Si hi ha corrent: `CityKit.paint(entrada, {"MAT_KcGlassFrost": "MAT_KcLampWhite"})` i un llum a cada ancoratge `light` (amb `DistrictShadows.limit_light()` si fa ombra). Les franges de les portes, que són del mateix vidre, també s'encenen.
- Color dels plafons: `CityKit.paint(peça, {"MAT_KcHutPanel": "MAT_KcSignBlue"})`.
- **Nom:** `HOS_Entrada` porta la faixa llisa amb la creu. El nom s'hi posa a l'ancoratge `sign` (9,6 × 0,5 m), amb un `Label3D` o una peça de rètol.

## Rètols

El català va primer i gros, i el castellà a sota i petit. El nom ja és al terrat (`HUT_Lletres`) i al cos d'entrada (`HUT_Podi`); `HUT_Placa` és per a una paret llisa (la tanca, l'interior) i `HUT_Totem`, per a l'accés al recinte. Les fletxes del tòtem surten de la taula `ROWS` de `paint_hut.py`: si el plànol final no hi quadra, canvieu-les i torneu a pintar.

## Equipament

Per omplir les sales, abans de demanar res de nou: `BH_HospitalBed`, `BH_Stretcher`, `BH_IVStand`, `BH_FloorMonitor`, `BH_PrivacyScreen`, `BH_Wheelchair` i la resta de l'Hospital Central (`HospitalProps`), i les peces «hospital» del `Catàleg dels assets de reserva.md`.
