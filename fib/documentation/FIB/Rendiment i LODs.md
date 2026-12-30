---
tags: [rendiment, lod, raso, bosc, static_batcher, qualitat]
---

# Rendiment i LODs

Pla i resultats de la passada de rendiment del 2026-12-19, motivada pel lag al caminar per l'**Exterior d'El Raso** (`scenes/raso.tscn`). L'objectiu era millorar el rendiment general del joc i, en concret, els LODs del bosc.

## Diagnòstic

- El bosc perimetral tenia **1.556 arbres i 1.900 matolls** en 7 `MultiMeshInstance3D` globals: cada lot cobria tot el bosc amb una AABB gegant, així que el motor el considerava visible sempre i dibuixava **tots els arbres sencers** (2,84 M de triangles MultiMesh) i, a més, el lot proper amb ombres de 820 arbres amb centenars de targetes de fulla alfa cadascun.
- `StaticBatcher` fusionava tota la geometria estàtica d'El Raso en ~96 malles per material amb AABB de fins a **192×240 m** (1,08 M de triangles), sense retall de frustum ni d'ombra possible.
- El preset **Alt** acumulava 4× MSAA + TAA + SSIL + SSAO + ombres 4096; al bosc est costava 16,9 FPS de mitjana en una GTX 1660 Ti a 1600×900 (la vista més dolenta; la plaça i el mercat rondaven 30–32 FPS).

## Pla aplicat

1. **LODs del bosc** amb models reduïts generats a Blender (`build_forest_assets.py`): LOD1 ~36 % dels triangles i LOD2 ~15 % per a pi/alzina/xiprer, i LOD1 ~37 % per als matolls.
2. **Lots espacials de MultiMesh** (`ChunkedMultiMesh`): una cel·la de 40 m (matolls 32 m) per node, centrada a la cel·la, amb `visibility_range` per nivell i transformades locals recentrades.
3. **Ombres lleugeres:** els lots visibles no projecten ombra; cada cel·la té un lot `Ombra` amb `SHADOWS_ONLY` i la malla LOD2 fins als 58 m.
4. **Materials de fulles més barats:** trilinear en lloc d'anisotròpic i sense normal map a les fulles; l'escorça conserva PBR complet.
5. **`StaticBatcher` espacial:** cel·les de 64 m, recentrades al centre; els materials amb menys de 12.000 triangles es consoliden en un sol lot global; no es fusionen nodes amb `visibility_range` propi; cua diferida robusta entre escenes.
6. **Presets i motor:** Alt amb **TAA sol** (sense MSAA 4× redundant) i **sense SSIL** (SSAO sí); Mitjà sense 2× MSAA; Ultra conserva 4× MSAA + SSIL + SSR; ombra direccional a **2048**.

## Mesura

Harness temporal no headless (Godot 4.6, Forward+, D3D12), **GTX 1660 Ti**, finestra **1600×900**, preset **Alt**, vsync desactivat, mateixes 9 vistes fixes amb càmera pròpia:

| Vista | Abans (FPS) | Després (FPS) |
| --- | ---: | ---: |
| Hospital sud | 38,8 | 72,9 |
| Plaça nord | 30,0 | 67,1 |
| Plaça sud | 31,8 | 64,2 |
| Carrer sud | 40,0 | 77,9 |
| Mercat oest | 32,2 | 65,3 |
| Bosc oest | 41,2 | 67,3 |
| Bosc est (pitjor cas, arran del bosc) | 16,9 | 52,3 |
| Bosc sud | 31,0 | 62,8 |
| Bosc nord | 30,0 | 71,9 |

La vista pitjor (bosc est, dens de targetes a 12 m) continua sent la més carregada; la resta de vistes superen els 60 FPS de mitjana. Queda pendent validar 1080p i GPU integrades/altes ([[TO DO]]).

## NPCs (2026-12-29)

Temps de CPU per fotograma, Godot headless, NPCs repartits en 120×120 m amb una càmera al mig (mediana; no inclou el dibuix):

| NPCs | Abans (ms) | Després (ms) |
| ---: | ---: | ---: |
| 50 | 4,2 | 1,5 |
| 100 | 9,2 | 3,2 |
| 200 | 19,2 | 7,6 |

- **La roba comparteix l'esquelet del cos.** Abans cada peça tenia el seu i se li copiaven 53 ossos cada fotograma.
- **`npc_lod.gd`:** els NPCs llunyans actualitzen la postura i el moviment menys sovint; els que lluiten, fugen o acompanyen el jugador, mai.
- **Els NPCs quiets** no repeteixen el càlcul de col·lisions a cada tic, i els amagats no animen el cos.
- **Crear un NPC** continua costant uns 6-10 ms: un lloc amb molta gent ho notarà a la càrrega.

## Fitxers i peces reutilitzables

- `fib/scripts/chunked_multimesh.gd` (`ChunkedMultiMesh`): constructor genèric de lots espacials `MultiMeshInstance3D` amb LODs, `visibility_range` i modes d'ombra; reutilitzable per a qualsevol altra col·lecció densa d'instàncies.
- `fib/scripts/raso_forest.gd` (`RasoForest`): carrega els LODs, crea els nivells `Proper`/`Mig`/`Ombra`/`Llunya` i els matolls.
- `fib/scripts/static_batcher.gd` (`StaticBatcher`): partició per cel·les, consolidació de materials lleugers, `has_visibility_range()`, `bake(root, chunk_size, small_material_tris)` i `bake_deferred(root)` — tots els mons existents s'hi beneficien sense canviar-ne les crides.
- `fib/scripts/game_settings.gd` i `fib/project.godot`: presets de qualitat i mida d'ombra.
- `fib/assets/models/raso_forest_source/build_forest_assets.py` + 7 GLB `*_LOD*.glb` amb els seus `.import`.

- `fib/scripts/static_occluder.gd` (`StaticOccluder`, 2026-12-29): `StaticBatcher.bake()` fa un sol oclusor amb les parets i forjats grans (`BoxMesh` o `MeshFactory.beveled_box`). Treu entre el 22 i el 68 % dels draw calls als interiors; als mons de més de 160 m no se'n crea.
- Des del 2026-12-29 `StaticBatcher` genera LOD per als lots de més de 2.000 triangles i no fusiona les malles de més de 3.000. A la platja: d'11,2 a 1,8 milions de triangles per fotograma a Alt.
- `fib/scripts/light_budget.gd` (`LightBudget`, 2026-12-29): esvaïment per distància i màxim de llums amb ombra (1 / 2 / 4 / 16 segons el preset). `GameSettings.apply_quality_to_scene()` l'aplica i en restaura les ombres originals en canviar de preset.
- `StaticBatcher.apply_small_prop_range()`: un prop de menys d'1 m sense script s'amaga a 80 vegades la seva mida (mínim 12 m).
- **Exportació:** feu-la amb finestra. Amb `--headless` el shader baker no precompila cap shader i no avisa.
- `fib/tools/benchmark_gpu.gd`: mesura de GPU amb vistes fixes. Cal finestra i cap altre Godot obert; repetiu la mesura, perquè varia entre execucions.

## Proves

- `test_chunked_multimesh.gd` (3): partició en cel·les, recentrat, rangs i modes d'ombra, entrades buides.
- `test_performance.gd`: lots per cel·les, consolidació de materials lleugers, respecte a `visibility_range`.
- `test_raso_forest.gd`: existència i reducció de triangles dels LODs, rangs, lots `Ombra`, material de fulles sense normal map, alçades i pressupostos.
- `test_phase4_performance.gd`: presets ordenats, Alt sense MSAA ni SSIL, Mitjà sense MSAA.

## Pendents

- Occlusion culling cuit amb `OccluderInstance3D` als interiors i als grans volums d'El Raso.
- LODs per a rocs escanejats de la platja i props pesants d'altres escenes.
- `visibility_range` per a més decoració llunyana (decals, rètols) on no trenqui la llegibilitat.
- Validació de 60 FPS a 1080p en GPU integrada, mitjana i alta.
