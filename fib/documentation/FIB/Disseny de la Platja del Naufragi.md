---
tags: [disseny, platja, naufragi, costa]
---

# Disseny de la Platja del Naufragi

Plànol i decisions de la **cala on va encallar el CSCL Europa**, el vaixell mercant de la Companyia Trans-Iberiana on viatjava el protagonista. És el primer destí exterior d'El Raso que s'explora **a peu**, sense passar pel mapa provincial. Pertany al món de [[Mecàniques del joc]] i l'origen a El Raso és `fib/scripts/raso_beach_gate.gd`.

## Escenes i fitxers

| Peça | Fitxer |
| --- | --- |
| Escena | `scenes/platja_naufragi.tscn` |
| Director | `scripts/location_scene.gd` |
| Món (orquestrador) | `scripts/platja_naufragi_world.gd` |
| Obra civil Brutalista | `scripts/platja_shell.gd` (`PlatjaShell`) |
| Paleta PBR, mar i rocs | `scripts/platja_builder.gd` |
| Rocs angulars (reserva) | `scripts/rock_asset.gd` |
| Rocs escanejats (Poly Haven) | `scripts/rock_model.gd` |
| Penya-segats | `scripts/platja_cliffs.gd` |
| Bosc de la platja (arbres d'El Raso) | `scripts/platja_forest.gd` (`PlatjaForest`) |
| Buc encallat i contenidors | `scripts/naufragi_builder.gd` |
| Decoració, campament i natura | `scripts/platja_dresser.gd` |
| Kit d'assets de Blender | `assets/models/platja_brutalist/` (34 GLB, vegeu [[Assets Brutalistes de la Platja del Naufragi]]) |
| Shader del mar | `shaders/sea_water.gdshader` |
| Camí de sortida (El Raso) | `scripts/raso_beach_gate.gd` |
| Sortida automàtica | `scripts/scene_exit_trigger.gd` |

`platja_builder.gd` hereta de `factory_builder.gd` (i aquest de `world_builder.gd`): reutilitza les caixes, cilindres, col·lisions, llums i el parpelleig. La resta d'assets es carreguen amb `MansionAssets.spawn_platja` i reutilitzen `HeroMaterialLibrary`, `PbrMaterialLibrary` i `MaterialFactory`.

## Estructura del món

L'escena és **una sola peça contínua** perquè el viatge a peu formi part de l'experiència: no hi ha una escena de «camí» a part. La càrrega d'escena és automàtica en trepitjar el final del camí de grava d'El Raso, que continua bosc endins fins a la boira.

- **Camí de la costa:** baixa de `Z 78` (al fons del congost) fins a `Z 10` (la sorra), amb una corba suau, un tram final recte de 12 m fins a l'obertura de la cala i un desnivell de 3,5 m. Fa 7 m de grava amb espatlles/terraplè de sorra de 9 m en **cintes contínues** (`SurfaceTool`) i col·lisió per tram (caixes inclinades invisibles). Està flanquejat per **penya-segats** de `platja_cliffs.gd`, tots amb **rocs escanejats** de `rock_model.gd` (fotogrametria CC0 de Poly Haven: `rock_face_01` en tres filades d'estrats, `rock_07` i `boulder_01` al peu, promontori i fons del portal), sense bancs plans ni cilindres primitius. Deu **baranes racionalistes** (`PB_GuardRail`) de vorada de formigó i tub d'acer marquen la sortida, els revolts i la baixada. No es veu la cala fins a l'últim revolt.
- **Cala:** s'obre de `Z −24` a `Z 12`, entre penya-segats de rocs a `X ±45,5`. La sorra seca (PBR `coast_sand`, textura fotogramètrica `coast_sand_02` de Poly Haven) arriba a `Z −14`; una rampa de sorra humida (`coast_sand_wet`, `coast_sand_01` de Poly Haven) baixa fins a l'aigua. Hi ha dunes baixes de Blender (`PB_DuneA/B`), troncs d'arrossegament, mates d'algues i sis rocs escanejats `rock_07` a la sorra.
- **Mar:** superfície a `Y −0,32`, des de `Z −14` cap al nord, amb el **shader** `shaders/sea_water.gdshader` (onades analítiques al vèrtex i a la normal, fresnel de posta de sol, ripples, escuma animada a la línia de la marea, refracció real per `hint_screen_texture`/`hint_depth_texture`, absorció submarina i càustiques) sobre un `PlaneMesh` subdividit de 600 × 320 m. El mar i el fons marí s'estenen molt més enllà de la boira: no hi ha cap paret invisible al davant.
- **Límits naturals:** penya-segats a est i oest, el mar al nord i un **tancament de rocs al sud** amb l'obertura del camí. No hi ha `_build_bounds` ni barreres invisibles: el món s'acaba on s'acaba la geologia.
- **Bosc i natura:** `PlatjaForest` (`scripts/platja_forest.gd`) reutilitza els arbres LOD realistes del bosc d'El Raso (`RasoForest.forest_lod_meshes()` + `ChunkedMultiMesh`: pi mediterrani, alzina, xiprer i matoll): arbres a les vores de la cala (amb col·lisió cilíndrica de tronc), arbres de fons darrere dels penya-segats del camí i 18 matolls de sotabosc. `platja_dresser.gd` conserva l'herba de duna (`PB_DuneGrass`) de Blender. Fora els packs retro (`retro_nature_pack`, `Forest Model Pack`, `tree_asset.gd`) i els antics pins low-poly (`PB_PineA/B`, `PB_Shrub`) d'aquesta escena.
- **CSCL Europa:** encallat a `(16, 0, −14)`, girat 0,15 rad i escorat 0,09. El model de Blender `PB_CSCLEuropa` fa 47,5 m d'eslora, 10,2 de mànega i 22,2 d'alçada màxima (coberta a `Y=5`); la proa queda a la sorra i la popa dins de l'aigua.
- **Far Brutalista:** al promontori oest (`X −38, Z −28`, sobre una plataforma rocosa a `Y=0,10`), `PB_Lighthouse`: sòcol octogonal de formigó, torre amb llindes d'encofrat i espitlleres, portal amb tendal, cos annex, galeria volat amb permòdols i barana, llanterna de vidre amb lent emissiva, cúpula de coure oxidat i antena amb llum vermella. És paisatge, fora dels límits transitables.
- **Caseta de la Confraria de Pescadors:** `PB_CoastStation` a `(−27, 0, 2)`, mirant al mar: volum racionalista de formigó amb finestra de cinta, porta d'acer, toldilla, coberta plana amb volada, rètol «COFRADIA DE PESCADORES», fanal i banc. És el teló de fons del campament.
- **Mur de contenció:** cinc trams de `PB_SeaWallSegment` a `Z 11,55` entre `X −39` i `X −15`, amb contraforts, junts, desguassos i anella d'amarratge.
- **Escullera:** nou blocs de `PB_BreakwaterBlock` a la vorera i als voltants del promontori, alguns mig submergits.
- **Embarcador de formigó:** tres trams de `PB_JettySlab` i un de trencat `PB_JettyBroken` a `X −22`, de `Z −16,5` fins a `Z −34,4`, sobre piles dins l'aigua, amb baranes d'acer, bitàcula i una corda d'amarratge.
- **Campament dels saquejadors:** toldilla inclinada de tubs i lona (`PB_ScavTent`), **foguera animada reutilitzada del Camp dels Vàndalos** (`CV_FirePit` amb trípode i calderó, llum amb pampalluga, brases/fum i flama amb shader `camp_flame.gdshader` via `camp_fire.gd`), caixes, caixa oberta, barrils, palet i corda a prop de la proa. Insinua que algú ja ha estat aquí abans que el jugador. La planxa «CSCL EUROPA» (`PB_HullPlate`) és a la sorra de la cala (`(-8,5, 2,5)`), recolzada de costat.
- **Fita:** `FitaDeLaPlatja`, monòlit de formigó amb placa d'acer (`PB_FitaMarker`) a la sortida del camí. Porta el `TravelLandmark` `FitaViatgeNaufragi`, que en apropar-s'hi descobreix el Naufragi al mapa provincial i obre la ruta amb El Raso per al viatge ràpid.

## El buc

El **CSCL Europa** (`PB_CSCLEuropa`, 39.484 triangles, 13 materials) té:

- **Casc:** dues tonalitats (obra viva vermella i francbord fosc), bulb de proa, timó, junts de planxes, quadernes, marques de calat i ancores a proa.
- **Coberta:** planxes amb costures, regala i barana d'acer, dues escotilles amb cobertes nervades i grapes, pal de proa i dues **grues enreixades** amb politges, cable i ganxo.
- **Superestructura:** tres blocs esglaonats amb finestres i balcons, pont amb ales i baranes, llums de navegació, bots salva-vides, escala, xemeneia inclinada vermella amb banda blanca i corona negra, màstil de radar, antena i cúpula de satèl·lit.
- **Càrrega:** quatre contenidors de Blender a coberta (blau, taronja, blanc i un verd apilat) i tres més escampats per la sorra, amb corrugacions, portes, barres de tancament i el gravat «TRANS-IBERIANA» al blau.
- **Danys:** forat a la coberta, bretxa fosca a babord amb planxes estripades i quadernes trencades, planxes doblades i caigudes.
- **Interior:** **no és visitable** encara. La bretxa és una porta placeholder que diu que el casc és massa inestable. Un interior de dos o tres compartiments queda per a una sessió futura.

## Camí de sortida d'El Raso

És un **camí de grava continu** al final del carrer de l'Hospital (`X ≈ 80, Z −31`): una cinta de 7 m amb vorals de 9,4 m i vores ondulades que surt de la plaça (X 34) i s'endinsa al bosc fins a la boira (X 159), amb un revolt a partir de X 96 perquè no se'n vegi el final, sense cap marc de porta, túnel, cresta de terra ni placa de sorra. Així el camí sembla que segueixi cap a la costa i la càrrega de l'escena següent és automàtica.

- **Sense porta ni marc:** `scene_exit_trigger.gd` és un `Area3D` (X 81, 12 m d'ample) que detecta el pas del jugador i carrega la platja automàticament. No cal mirar res ni prémer [E].
- **Cartell de fusta «PLAYA DEL CAMPO»** a la vora del camí, per indicar on porta.
- Arribada `platja_naufragi_from_raso` (al fons del congost de la platja, mirant a la cala).
- Tornada `raso_from_platja_naufragi` (sobre el camí de grava, mirant cap al poble).
- Les dues arestes viuen a la taula única `scripts/scene_transitions.gd`.
- El capdamunt del camí de la platja també té un trigger automàtic, sense porta ni paret: en arribar-hi es torna a El Raso. El camí hi continua (`PlatjaTerrain.PATH_BEYOND`): el congost gira cap a ponent i les parets de roca (`PlatjaCliffs._build_beyond`) en tapen el final.
- **Col·lisió de les roques:** la caixa de cada roca fa la mida del model (`rock_model.gd`). Fins al 2026-12-30 s'escalava dos cops i una paret invisible tancava el camí entre Z 24 i Z 62.

## Mapa

`MAPS` té la definició `platja_naufragi` amb set zones: **Mar**, **Cala del Naufragi**, **Naufragi**, **Far**, **Embarcador**, **Caseta de la costa** i **Camí de la costa**. Els límits són `X −56..56`, `Z −38..80`; el mar i el promontori del far surten al plànol encara que no siguin transitables.

El mapa de El Raso s'ha eixamplat fins a `X 84` i té una zona nova, **Camí de la platja**, que connecta la plaça amb la sortida cap a la platja.

## Lore que explica l'escenari

Sense cap diàleg, la platja respon a tres preguntes que els NPC d'El Raso ja havien plantejat:

- **El naufragi:** el vaixell és real, és de la Trans-Iberiana i va encallar a la costa. Les caixes, el bot salvavides, la boia i la planxa amb el nom ho confirmen.
- **Els saquejadors:** el campament i les caixes obertes demostren que algú ha vingut a saquejar el buc abans que el jugador.
- **El poble:** el far, la caseta de la Confraria, el mur de contenció i l'embarcador de formigó recorden que El Raso havia estat un poble de pescadors abans del col·lapse.

El que **no** es resol aquí: qui va provocar el naufragi, què portava el vaixell i què se'n va fer de la càrrega. Això queda per a l'Alcalde, el Tecnat i el camp dels Vàndalos.

## Pendents (vegeu [[TO DO]])

- **Interior del naufragi:** dos o tres compartiments visitables (pont, bodega i sala de màquines).
- **NPCs i botí:** el campament dels saquejadors i les caixes de càrrega han de tenir habitants i objectes amb `persistent_id`.
- **Encontres:** gossos mutants o saquejadors hostils al camí i a la cala, perquè el viatge no sigui un passeig buit.
- **Mar i sorra:** el shader d'aigua i la sorra PBR ja hi són; queden la refracció real i una textura de sorra escanejada.
