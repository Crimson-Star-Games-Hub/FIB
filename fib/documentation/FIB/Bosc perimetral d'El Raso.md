---
tags: [raso, bosc, carretera, hospital, assets, polyhaven, blender]
---

# Bosc perimetral d'El Raso

Zona **no transitable** que envolta el poble exterior d'El Raso (`scenes/raso.tscn`) més enllà dels límits invisibles (`X ±82`, `Z -102..104`). Substitueix l'antic cinturó de pins i avets low-poly del `Forest Model Pack` per un bosc dens d'arbres realistes amb targetes de fulla/agulla alfa, i hi afegeix dues carreteres asfaltades contínues: la del nord, que ve de la boira i arriba fins a l'Hospital General, i la del sud, que surt de l'esplanada de les fàbriques i es perd a la boira. Totes les calçades d'El Raso comparteixen el mateix material PBR unificat.

## Fitxers principals

- **Generació del món:** `fib/scripts/raso_forest.gd` (`RasoForest`), cridat des de `fib/scripts/raso_perimeter.gd`. Exposa `forest_lod_meshes()` perquè el bosc del [[Camp dels Vàndalos]] reutilitzi els mateixos models LOD i materials.
- **Xarxa viària unificada:** `fib/scripts/raso_road_builder.gd` (`RasoRoadBuilder`) centralitza el material únic `MAT_RasoRoadAsphalt` (`asphalt026c` amb triplanar de món), les cintes de calçada i les llosanes retallades; `fib/scripts/raso_world.gd` hi construeix els enllaços oest i de les fàbriques.
- **Terreny i materials:** `fib/scripts/raso_terrain.gd` (dues superfícies: sorra dins el poble i terra de bosc a la corona exterior), `fib/scripts/pbr_material_library.gd` (`forest_floor`, `forest_asphalt`, `forest_gravel`).
- **Models:** `fib/assets/models/raso_forest/*.glb` (11 fitxers: 4 complets + 7 LODs reduïts, 2 superfícies cadascun: escorça i fullatge).
- **Textures:** `fib/assets/models/raso_forest/textures/` (15 fitxers, ~6 MB en total, 1024×1024).
- **Font Blender:** `fib/assets/models/raso_forest_source/build_forest_assets.py` (amb `.gdignore`).

## Catàleg de models

| GLB | Ús | Alçada | Triangles | Superfícies |
| --- | --- | --- | --- | --- |
| `RF_Pine.glb` | Pi mediterrani (*Pinus halepensis*) | 9,07 m | 1.674 | `MAT_ForestPineBark` + `MAT_ForestPineNeedles` |
| `RF_Oak.glb` | Alzina / roure mediterrani (*Quercus ilex*) | 7,14 m | 1.788 | `MAT_ForestOakBark` + `MAT_ForestOakLeaves` |
| `RF_Cypress.glb` | Xiprer mediterrani (*Cupressus sempervirens*) | 9,99 m | 611 | `MAT_ForestCypressBark` + `MAT_ForestCypressTwigs` |
| `RF_Bush.glb` | Matoll baix del sotabosc | 1,40 m | 190 | `MAT_ForestOakBark` + `MAT_ForestOakLeaves` |

### LODs (2026-12-19)

Mateixes textures i materials; els nivells reduïts conserven 1 de cada 3 targetes de fulla al LOD1 i 1 de cada 5 al LOD2 (engrandides per mantenir la cobertura de la copa) i simplifiquen els tubs de tronc/branques (menys costats, trams i branques).

| Model | Ús | Triangles | Alçada | Comparació |
| --- | --- | --- | --- | --- |
| `RF_Pine_LOD1.glb` | Pi llunyà (50–118 m) | 626 | 9,14 m | 37 % del complet |
| `RF_Pine_LOD2.glb` | Pi llunyà (≥110 m) i ombra | 240 | 9,84 m | 14 % del complet |
| `RF_Oak_LOD1.glb` | Alzina llunyana | 648 | 7,46 m | 36 % |
| `RF_Oak_LOD2.glb` | Alzina llunyana i ombra | 259 | 8,12 m | 14 % |
| `RF_Cypress_LOD1.glb` | Xiprer llunyà | 209 | 10,35 m | 34 % |
| `RF_Cypress_LOD2.glb` | Xiprer llunyà i ombra | 122 | 10,19 m | 20 % |
| `RF_Bush_LOD1.glb` | Matoll llunyà | 71 | 1,59 m | 37 % |

Els models són de baix polígon: tubs per a troncs i branques i targetes planes amb UV d'una cel·la 2×2 d'un atles de fulles/agulles. Els colors de fullatge es varien per instància amb `MultiMesh.use_colors` i el material `vertex_color_use_as_albedo`; el material de les fulles fa servir filtre trilinear i no porta normal map (els normals esfèrics surten del model) per rendiment, mentre l'escorça conserva albedo, normal i ORM complets.

## Textures i llicència

Totes les textures de fullatge i escorça provenen de models **CC0** de [Poly Haven](https://polyhaven.com/) (2K originals redimensionats a 1024 i empaquetats):

| Atles / material | Origen Poly Haven | Mapes |
| --- | --- | --- |
| `RF_PineNeedles_Albedo.png` / `_Normal.jpg` | `pine_tree_01` (`twig_diff`, `twig_alpha`, `twig_nor_gl`) | 2 branques d'agulles en una cel·la 2×2 |
| `RF_PineBark_Albedo.jpg` / `_Normal.jpg` / `_ORM.jpg` | `pine_tree_01` (`bark_diff`, `bark_nor_gl`, `bark_arm`) | Escorça del pi |
| `RF_OakLeaves_Albedo.png` / `_Normal.jpg` | `jacaranda_tree` (`leaves_diff`, `leaves_alpha`, `leaves_nor_gl`) | 3 branques de fulles en una cel·la 2×2 |
| `RF_OakBark_Albedo.jpg` / `_Normal.jpg` / `_ORM.jpg` | `jacaranda_tree` (`trunk_diff`, `trunk_nor_gl`, `trunk_arm`) | Escorça de l'alzina |
| `RF_CypressTwigs_Albedo.png` / `_Normal.jpg` | `fir_tree_01` (`twig_diff`, `twig_alpha`, `twig_nor_gl`) | 4 branques d'agulles en una cel·la 2×2 |
| `RF_CypressBark_Albedo.jpg` / `_Normal.jpg` / `_ORM.jpg` | `fir_tree_01` (`bark_diff`, `bark_nor_gl`, `bark_arm`) | Escorça del xiprer |

El mask alfa de les textures dels pins i de l'alzina es va netejar per quedar-se només amb el component opac de cada branca; el fons transparent es va omplir amb el color mitjà de la fulla per evitar halos foscos en el mipmapping. Els mapes `ORM` segueixen l'empaquetat de Poly Haven (`ARM`: AO a R, rugositat a G, metall a B) i es llegeixen amb `StandardMaterial3D` (rugositat G, metall B, AO R).

Les textures de terra, asfalt i grava són d'**AmbientCG (CC0)** ja existents al projecte: `ground054` (`forest_floor`), `asphalt026c` (`forest_asphalt`) i `gravel043` (`forest_gravel`).

## Distribució del bosc

- **Límit exterior:** `FOREST_X = 157`, `FOREST_Z0 = −191`, `FOREST_Z1 = 206`, just abans de les pantalles de boira (`X ±160`, `Z −195..210`).
- **Corona propera:** 1.700 arbres objectiu en una franja de 36 m al voltant dels límits del poble, distància mínima 2,05 m; és la franja que projecta ombra direccional (fins a 21 m de profunditat). Fins al 2026-12-30 un error de `_rect_distance()` només la feia sortir a llevant: a ponent, al nord i al sud es veia l'horitzó pelat.
- **Bosc exterior:** 860 arbres objectiu fins a la boira, distància mínima 2,75 m, sense ombra projectada.
- **Sotabosc:** 3.100 matolls (`RF_Bush`) fins a 40 m de profunditat (més enllà no es dibuixen), amb escala i tint variables.
- **Arbres morts:** 22 peus (`RB_DeadTreeOak` i `RB_DeadTreeOlive`) repartits pel bosc.
- **Passadissos lliures:** les carreteres del nord i del sud (8,6 m a cada costat de l'eix per als arbres i 7,0 m per als matolls, al llarg de tot el traçat de les dues carreteres), i els tres camins de sortida (platja, Camp dels Vàndalos i Ciudad Caos) queden lliures d'arbres i matolls. El traçat d'aquests tres surt de `RasoExits` (`scripts/raso_exits.gd`): el fan servir el portal, que hi construeix la cinta, i el bosc, que hi obre el passadís. Tots fan un revolt abans de la boira perquè els arbres en tapin el final. A més, hi ha sis arbres d'accent a banda i banda del camí de la platja. El portal de ponent i el camí de terra els construeix `scripts/raso_vandal_gate.gd` (vegeu [[Camp dels Vàndalos]]).
- **Instanciació (`scripts/chunked_multimesh.gd`, `ChunkedMultiMesh`):** les instàncies es reparteixen en **lots espacials** per cel·la (`TREE_CHUNK_SIZE = 40 m` als arbres, `BUSH_CHUNK_SIZE = 32 m` als matolls), amb el node centrat a la cel·la i les transformades locals recentrades. Cada cel·la té un `MultiMeshInstance3D` per espècie i nivell de LOD amb `visibility_range`: arbres `Proper` (LOD0, 0–58 m), `Mig` (LOD1, 50–118 m), `Llunya` (LOD2, des de 110 m) i `Ombra` (`cast_shadow = SHADOWS_ONLY`, malla LOD2, 0–58 m); matolls `Proper` (0–34 m) i `Llunya` (26–76 m). Així el frustum culling i l'ombra retallen per cel·les (abans un sol MultiMesh amb AABB de tot el bosc es dibuixava sempre sencer). La llavor del generador és fixa (`20261220`) perquè el bosc sigui determinista.
- Uns **2.500 arbres**, **3.100 matolls** i **22 arbres morts** poblen la corona no transitable, repartits amb mostreig aleatori (sense graella) per evitar l'aspecte d'hort. La càrrega de triangles en pantalla baixa molt amb els LODs i el retall per distància (vegeu [[Rendiment i LODs]]).

## Terra de bosc i límit amb el poble

- `raso_terrain.gd` construeix el terreny amb **dues superfícies** a la mateixa malla: la interior (dins `X ±82`, `Z −102..104`, amb una vora ondulada de 2–6 m cap endins) porta la sorra del poble; la corona exterior porta el material PBR `forest_floor`. Així no hi ha cap graó ni una línia recta entre tots dos terrenys.
- `raso_perimeter.gd` divideix el faldó de terra en quatre cintes al voltant de la malla de terreny (`X ±96`, `Z ±120`), gairebé enrasades (`SKIRT_TOP_Y = −0,01`) i amb el mateix material que el terreny (`RasoTerrain.material()`), de manera que no es veu on acaba l'un i on comença l'altre.
- Les pantalles de boira perimetrals es mantenen als quatre costats.

## Carreteres del bosc, enllaços i xarxa viària unificada

- **Material únic d'asfalt (`RasoRoadBuilder`):** tot l'asfalt d'El Raso (carreteres del nord i del sud, Carrer Major sud, pàrquing de l'hospital, esplanada de les fàbriques, accés al pàrquing i els dos enllaços) fa servir `RasoRoadBuilder.asphalt_material()` (`MAT_RasoRoadAsphalt`), una còpia de `forest_asphalt` (`asphalt026c`) amb **triplanar de món**, tint fosc `(0,022; 0,024; 0,027)`, sense lluentor especular i amb `cull_mode` desactivat. Així totes les calçades tenen la mateixa textura, densitat i to sense costures entre trams. El mòdul també construeix les cintes amb `SurfaceTool`, les llosanes retallades amb `Geometry2D` i el nou `path_prefix_z` per retallar els vorals del nord abans del poble. El centre d'El Raso ja no té asfalt: el passeig de l'Hospital, l'ala oest de l'església i el Passeig del Sud són llosanes de formigó de `scripts/raso_promenade.gd`, el camí de la platja és de grava (`camp_path`) i els antics carrers transversals s'han eliminat.
- **Carretera del nord (`AsfaltDelBosc`):** neix dins la boira (`ROAD_START_Z = -196`, `ROAD_LINE_X = -70`), baixa recta per ponent fins a `ROAD_JOIN_Z = -62,5`, on enllaça amb l'enllaç oest (`AsfaltEnllacOest`) i amb l'accés al pàrquing (`AsfaltAccesAparcament`, que entra per l'obertura oest del mur, Z −67,3..−57,7, fins a X −24). El pàrquing connecta per l'obertura sud (Z −56) amb el **Passeig de l'Hospital**. Fa 8 m d'asfalt, vorals de grava d'1,8 m fins a `SHOULDER_END_Z = -104` (abans d'entrar al poble), cintes `SurfaceTool` que segueixen `TERRAIN_SCRIPT.ground_y` (cara superior `terra + 0,06`, fons `terra - 0,015`), marques centrals i de vora gastades, 14 esquerdes/pegats i dos cotxes abandonats (`Z = -142` sinistrat i `Z = -112` sencer).
- **Carretera del sud (`AsfaltDelSud`):** surt de l'esplanada sud de les fàbriques a `(X 24, Z 104)` i travessa el bosc del sud fins a la boira (`Z = 207`) amb una corba suau (`SOUTH_ROAD_CURVE_AMP = 3,2`, `SOUTH_ROAD_CURVE_FREQ = 0,04` a partir de `Z = 116`), 8 m d'asfalt i vorals d'1,8 m (`VoralOestSud`, `VoralEstSud`); marques, 10 esquerdes/pegats i dos cotxes (`Z = 137` sinistrat i `Z = 174` sencer). Els arbres i matolls buiden el passadís de les **dues** carreteres (8,6 m i 7,0 m a cada costat de l'eix).
- **Enllaç oest (`AsfaltEnllacOest`, `raso_world.gd`):** surt del creuament amb la carretera del nord a Z −62,5 (X −70), baixa pel costat oest del barri de cases fins a Z 36, gira a l'est amb radi 10,5 m i entra al Carrer Major per l'oest a Z 46,5, unint la carretera del nord i l'Hospital amb el Carrer Major sud i les fàbriques sense travessar la Plaça Major. Porta voreres i vores d'1,5 m a cada banda a partir de Z −58,5 (`VoreraOestEnllac`/`VoreraEstEnllac` i `VoraOestEnllac`/`VoraEstEnllac`, de `RasoStreetDetails`, elevades 12 cm amb vora de pedra a 14 cm), que omplen el pas entre les cases del barri oest i les del sud (Z 41..52). L'accés al pàrquing (`AsfaltAccesAparcament`) surt de la vora est del tronc a X −66 i arriba a X −24. El Carrer Major sud té passos d'aigua amb reixes de desaigüe a Z 43,4 i Z 74,9.
- **Branca de les fàbriques (`AsfaltEnllacFabricas`, `raso_world.gd`):** surt del Carrer Major per l'est (X 7,5, Z 72), gira al sud amb radi 8 m i travessa el buit entre les fàbriques central i est (X 24) fins a Z 104, on enllaça amb la carretera del sud. El Carrer Major asfaltat va de Z 42,5 a Z 76 (4 m abans de les fàbriques); la vorera est s'obre a Z 68..76 i l'`EsplanadaIndustrial` i la `LlosanaPoligon` es retallen amb `Geometry2D.clip_polygons` perquè l'asfalt hi passi net. Cap carretera no travessa cap edifici ni queda tallada en cul-de-sac.
- **Adaptacions de layout:** el pàrquing de l'hospital queda enrasat amb el passeig i l'accés (cara superior 0,06), amb les places i els quatre cotxes abandonats a la fila est (el quart, abans al mig del carrer, ara a (4,5; −69)); la casa aïllada de l'oest és a (−54, −44) per deixar 7 m de marge a la carretera de l'Hospital; el cotxe del mig del Passeig del Sud passa a (4,0; 66); les piles de runa són a l'aire lliure est (62, −78), (68, −58) i (−61, 18). Al polígon s'han desplaçat el contenidor a (65,5; 78), la paperera a (−12; 76,5), el cotxe a (−28; 66), l'arbre mort a (72; 98), el mur caigut a (62; 66) i la runa de la fàbrica central a (−19; 75), i el pal elèctric de Z 72 passa a Z 65. Els carrers transversals (Z −31 i Z 32) s'han eliminat: l'oest és l'ala peatonal del passeig i el del mercat deixa el pas lliure a la gasolinera i la casa ranchera.
- **Proves visuals i col·lisions:** comprovació dinàmica de col·lisions al llarg dels quatre traçats (0 obstacles al pla de terra) i captures reals de Godot de l'hospital, el bosc, l'enllaç oest, la branca de les fàbriques, la carretera del sud i vistes aèries. Fora dels límits jugables no hi ha col·lisió; el límit invisible de Z -102/Z 104 atura el jugador però les carreteres es veuen contínues fins a la boira.

## Regeneració

```bash
blender --background --python fib/assets/models/raso_forest_source/build_forest_assets.py
godot --headless --path fib --import
```

Les textures s'empaqueten a partir dels mapes 2K de Poly Haven descarregats temporalment; els fitxers finals de `textures/` i els `.import` es conserven al repositori. Els models provenen de geometria procedural pròpia (no Tripo3D).
