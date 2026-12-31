---
tags: [camp, vandals, raso, bosc, escena, assets, blender, npc]
---

# Camp dels Vàndalos

Clariana improvisada al bosc d'El Raso on malviuen els **quatre vàndalos** que van quedar després que l'Alcalde i en Carlos es carreguessin la resta de la banda. S'hi arriba a peu des d'El Raso per un **camí de terra** que surt de la vora de l'esplanada industrial, passa al sud de les cases del barri sud i s'enfila cap a ponent fins a un portal de pals amb calaveres. El jugador apareix al sud del bosc i camina entre els arbres fins a un trencament de la palissada custodiat per una **torre de guaita**.

L'escena és `scenes/camp_vandals.tscn` (`scripts/camp_vandals_scene.gd` + `scripts/camp_vandals_world.gd`), amb el mapa local propi `camp_vandals` a `MapScreen` i la zona de paleta `camp_vandals`. **El campament és amagat:** no hi ha cap cartell, rètol ni text físic que l'anunciï, ni a la porta ni al camí ni al portal de ponent d'El Raso; només pals, filferro, calaveres i un fanal menut de ferro. Des del 2026-12-20 **en Javier (`vandal_lider`) i el vigilant (`vandal_guarda`) tenen diàleg**: el vigilant dona el permís de pas (`camp_permis_pas`), que obre la porta de fusta de doble fulla `camp_gate.gd` de la porta; sense permís (o durant un assalt) la porta queda tancada i no s'hi pot entrar. Quan el jugador s'acosta a la porta tancada, el diàleg del vigilant (`vandal_guarda`) es dispara automàticament. El brètol i el químic continuen sense diàleg.

## Accés i transicions

- **Portal de ponent d'El Raso (`scripts/raso_vandal_gate.gd`):** `raso_world.gd` el munten després del portal de la platja. Un camí de terra de 4,4 m (amb vorals de grava de 6,3 m, cintes superiors amb el sentit de gir correcte, roderes de fang, bassals i pedres, sense torxes) va des de `(−11, 66,7)` fins a la porta de ponent, situada a `X = −80,55`, `Z = 64,5`, amb dos pals grossos de palissada, una biga nua, un fanal de ferro menut, dues estanques amb calavera i espirals de filferro. No hi ha cap tauler ni cap text: el portal és discret i no delata el campament. És dins dels límits del poble (`X > −82`).
- **Continuació del camí:** passada la porta, el camí segueix bosc endins i es perd en un revolt (`RasoExits.WEST`, fins a X −159). `RasoForest._gate_clear()` hi deixa lliure el passadís. Les roderes i els bassals són `MudMarks`, amb la vora esvaïda.
- **Sortida automàtica:** `scene_exit_trigger.gd` amb `arrival_id = camp_vandals_from_raso` i títol «CAMP DELS VÀNDALOS». En tornar, el jugador apareix a `(−76,8, 0,2, 64,5)` mirant a l'est (cap al poble). El portal no té cap porta accionable.
- **Taula única (`scripts/scene_transitions.gd`):** escena `camp_vandals`, enllaç `raso_camp_vandals` a `PORTAL_LINKS` (mapa `raso` a `(−79,4, 64,5)` ↔ mapa `camp_vandals` a `(−3,1, 51,2)`) i arribades `camp_vandals_from_raso` (sud del camí, yaw 0, mirant al nord) i `raso_from_camp_vandals`.
- **Mapa (`scripts/map_screen.gd`):** `MapScreen.map_id_for_scene()` reconeix `camp_vandals.tscn`. El mapa del camp té límits X −44..44, Z −55..56 i les zones «Camp dels Vàndalos», «Camí del bosc», «Torre de guaita», «Tugurio de la droga», «Clos de baralles», «Tron del líder», «Foguera central» i «Tendes». El mapa d'El Raso s'eixampla fins a X −84..84 per mostrar el **Camí del camp** i el portal de ponent.
- **Fita del mapa provincial (`TravelLandmark`):** `camp_vandals_world.gd` col·loca `FitaViatgeCamp` a la porta de la palissada (`location_id = &"camp_vandals"`, radi 5,5 m). En apropar-s'hi el jugador es descobreix el **Campament Vándalo** al mapa provincial i s'obre la ruta amb El Raso per al viatge ràpid; les arribades del viatge fan servir les mateixes entrades `camp_vandals_from_raso` i `raso_from_camp_vandals` de `SceneTransitions`.

## Geografia i terreny

- **Món:** `scripts/camp_terrain.gd` defineix els límits (X ±44, Z −55..56), un relleu amb turons baixos a la corona (fins a ~2,9 m), una clariana oval de 25 m de radi centrada a `(0, −9)` amb vora irregular i un camí de terra sinuós de 16 punts que baixa de `(−2,4, 55,5)` fins a `(0, −20,5)`, davant la tarima del líder. El camí fa 2,35 m de mig ample i s'eixampla fins a 3,25 m dins la clariana.
- **Malla del terreny:** una sola malla (`MallaTerreny`, cel·la de 0,75 m, `GroundMesh.patch`) amb `ground_blend.gdshader`: bosc, clariana i camí es fonen per color de vèrtex, amb vora gradual, i col·lisió trimesh. Una segona malla (`TerrenyMesEnlla`, Z 56..104) porta el camí més enllà de la sortida (`PATH_BEYOND`), entre turons.
- **Camí de terra:** roderes i vorals fets amb el relleu (`CampTerrain.height()`) a partir de la porta cap al sud, pedres a la vora i torxes de fusta amb braser i calavera. Les torxes i les estanques queden fora del pas del camí.
- **Materials PBR propis:** `camp_forest_soil` (ground054), `camp_clearing` (ground080), `camp_path` (gravel043) i `camp_mud` (ground054 amb clearcoat), definits a `PbrMaterialLibrary`.
- **Bosc (`scripts/camp_forest.gd`):** 228 arbres objectiu + 8 accents, 300 matolls i 8 arbres morts. Passada la sortida n'hi ha 210 i 170 més, sense col·lisió, perquè no es vegi la vora del món. Reutilitza els models LOD del bosc d'El Raso (`RasoForest.forest_lod_meshes()`) amb `ChunkedMultiMesh`: LOD0 0–44 m, LOD1 36–82 m, LOD2 des de 74 m i lot `Ombra` només d'ombres fins a 44 m; cada arbre té un cilindre de tronc. Cap arbre no entra a la clariana, al passadís del camí (3,2 m addicionals) ni a l'anell del perímetre (el·lipse 31×30 m).
- **Límits invisibles:** quatre murs a les cotes del terreny, darrere el bosc i la boira.

## Perímetre, porta i torre de guaita

`scripts/camp_perimeter.gd` munta el recinte amb col·lisió explícita, no pas amb l'AABB dels GLB:

- **Palissada:** trams de 4 m de troncs amb escorça irregular (`CV_PalisadeWall`, uns 34 trams col·locats sobre 38 posicions, amb troncs de puntes tallades a cops, caps esqueixats, lligams de corda i xapa ondulada real al darrere) sobre una el·lipse de radis 25×24 m centrada a `(0, −10)`, amb pals alts cada set trams (`CV_PalisadePost`) i dos pals grossos flanquejant la porta. Els trams que caurien a l'obertura sud, dins la torre o darrere la barricada oest se suprimeixen. Cada tram té un mur de col·lisió de 2,4 m d'alçada; l'obertura de la porta queda tancada per la porta de fusta `PortaCamp` (`camp_gate.gd`, grup `camp_gate`) fins que el vigilant dona permís o comença un assalt.
- **Filferro perimetral:** anell exterior de trams de 4,2 m (`CV_BarbedFence`, uns 37 trams col·locats sobre 42 posicions, amb l'obertura de la porta i els trams de les barricades suprimits) a radis 28,8×27,8 m, amb cables tibats, pues i espiral superior; cada tram té col·lisió de 2,05 m. A la banda interior s'hi reparteixen uns 14 rotllos d'espiral (`CV_BarbedCoil`) separats de la tanca, més dues espirals lliures flanquejant l'entrada.
- **Torre de guaita (`CV_Watchtower`):** a `(6,1, 13,0)`, 7,64 m d'alçada, potes de fusta inclinades amb creus de ferro, plataforma de posts a **4,58 m** (`TOWER_PLATFORM_Y`), baranes, blindatge baix, xapa ondulada, escala frontal, coberta de xapa i tela, megàfon, fanal penjat i calavera. Té col·lisió a les quatre potes, al pis i a tres baranes; el vigilant és a `(6,15, 12,95)` sobre la plataforma, mirant al sud.
- **Porta:** biga de fusta nua entre els dos pals a 3,22 m i, a sota, una **porta de fusta de doble fulla** (`PortaCamp`, `camp_gate.gd`): 8 taulons verticals guerxos d'amplades i alçades irregulars amb osques i tres tons de fusta (`MAT_CampBark`/`MAT_CampWoodDark`/`MAT_CampWood`), generats amb `CampGateMesh.plank_mesh()` i color de vèrtex per al desgast PBR; travessers i riostes diagonals a les dues cares amb claus de ferro forjat (`MAT_CampIron`), barnilles de frontissa, tambors de frontissa, passador central i anella, i **pegats de xapa ondulada real** clavats per sobre (`CampGateMesh.corrugated_patch_mesh()`), sense cap rètol ni text. Les dues fulles giren cap a dins del camp (102°) amb un tween de 1,2 s i el so de porta de fusta compartit amb `Door`; la caixa de col·lisió (`ColisioPorta`, 6,15 × 3,0 × 0,42 m) bloqueja el pas mentre és tancada i es desactiva a l'instant en obrir-se. Una àrea esfèrica de 5 m centrada a la banda sud (`ZonaDialegGuarda`) crida el diàleg `vandal_guarda` en apropar-s'hi el jugador mentre la porta és tancada. Les dues barricades de ferralla (`CV_ScrapBarrier`, amb emblema «V» pintat) flanquegen l'entrada sense tapar el pas de 4,4 m i la palissada queda darrere la barricada oest.
- **Torxes i estanques:** torxes `CV_TorchPost` amb braser, brases, flama animada i llum pròpia al camí i a la porta; estanques amb calavera (`CV_SkullPike`) als costats del camí (sempre a més de 4 m de l'eix).

## Interior del camp

`scripts/camp_interior.gd` i `scripts/camp_dresser.gd` munten el contingut:

- **Foguera central** a `(2,2, −4,2)`: `CV_FirePit` (anell de roques irregulars amb volum orgànic, troncs cremats amb brases, trípode amb olla i calavera a un costat), llum amb ombres, fum, brases i **flama animada** (`camp_flame.gd` + `shaders/camp_flame.gdshader`), i tres troncs per seure a la banda est (el camí passa per l'oest). La flama és un node amb script amb cinc llengües de malla teardrop i shader propi (`TIME`, flexió, ondulació de la punta, nucli blanc-groc i vores vermell-taronja) que onegen i lampegen; `camp_fire.gd` hi afegeix partícules «Llagmes», brases i fum. Els GLB de foguera i torxa ja no porten flames estàtiques.
- **Tendes:** dues tendes de retalls pròpies (`CV_Tent`) a l'oest i a l'est, amb parets del darrere i laterals amb col·lisió i el davant obert, més una tercera tenda del kit de la Platja (`PB_ScavTent`) reutilitzada a l'est-sud. Les dues `CV_Tent` s'han redesnyat: coberta de tres franges de lona per banda (tons crus, oliva i fosc), peça de carena, pany del darrere de lona, faldó lateral i rotllo de tela recollit a l'entrada, **sense draps vermells ni peces que sobresurtin del perfil**. La roba de `CV_Tent` oneja amb el vent. Caixes, palets i barrils del kit de la Platja, repartits amb marge.
- **Tugurio de la droga** a `(−14, −15,5)`, girat 62°: cobert obert de xapa (`CV_DrugShack`) amb prestatges, pots, llitera, bombeta verda i biga amb emblema «V»; al davant hi ha el taulell de laboratori (`CV_DrugTable`), l'alambí amb serpentí de coure (`CV_DrugStill`) i dues caixes de droga (`CV_DrugCrate`). Dues llums verdes (inferior i de taulell) i el crepitar del foc donen ambient.
- **Clos de baralles** a `(11,5, −7,0)`: `CV_PitRing` de 7,4 m de diàmetre amb pneumàtics, taulons, xapes, cables i pues, terra interior, sang i ossos; l'obertura per entrar-hi és a l'oest, i cada tram té col·lisió (15 de 16). Un fanal vermell penja d'un pal a l'est.
- **Tron del líder** a `(−0,5, −25,2)`: tarima de fusta de 3,8×2,6 m amb un graó, catifa vermella, el **rellotge de trofeus** (`CV_TrophyRack`, 5,2 m d'ample × 5,2 m d'alt) amb una calavera gegant banyuda (banyes de material `MAT_CampHorn` i brases dins les òrbites), calaveres penjades de ganxos i cadenes d'enllaços, ossos, estendards vermells penjats de corda amb claus, escut «V», dues torxes animades i estanques. El líder és a la tarima mirant al sud.
- **Gàbia penjant** (`CV_HangingCage`) a l'oest del tron: forca de tronc amb braç, abraçadores i rivets; gàbia de **ferro forjat** (`MAT_CampIron`) amb 12 barrots corbats, cinc cèrcols, cúpula, fons de cistella, porta amb frontisses, balda i cadenat, i cadena d'enllaços entrellaçats; a dins hi ha un **esquelet humà encongit** (crani orgànic, columna, sis parells de costelles corbades, estèrnum, pelvis, braços i cames amb ossos llargs i ceps als canells). **Munt de ferralla** (`CV_ScrapPile`) a l'est.
- **Càscares de drogues:** 14 escampalls de `CV_DrugScatter` (ampolles i vials de vidre verd, xeringues, culleres, paperines i vidres trencats amb residu verd) — 6 al voltant del tugurio i 8 dins el camp (clos, foguera, tron, tenda oest, entrada i gàbia). Els escampalls del tugurio estan separats de l'AABB de la taula i de l'alambí.
- **Brutícia:** decals de sang i oli al terra (`DecalPass` exterior propi + decals fixos de `camp_dresser.gd`) i el farciment `HeroDressing` amb comptes baixos (3 mates, ni papers ni teles) perquè no embruti la composició.

## Teles amb vent i focs animats

- **Teles (`CampAssets.material_for`, `hero_pbr.gdshader` `sway_mode = 3`):** els materials de tela del camp (`MAT_CampTarp`, `MAT_CampTarpPatch`, `MAT_CampTarpDark`, `MAT_CampClothRed`, `MAT_CampClothDark`) reben una còpia compartida del shader amb `sway_mode = 3`, `sway_strength` 0,072–0,095 i `sway_speed` segons l'amplitud. El vèrtex fa servir la posició de món (`camp_wp`), de manera que l'oneig continua funcionant després que `StaticBatcher` fusioni les teles de diverses tendes i draps en un mateix lot. Tots els draps del kit (`rag` a `furn_camp.py`) es pengen d'una corda tibada amb claus/clavilles, una màniga de tela i una graella subdividida amb plecs; el generador calcula el pla lliure més avançat de la geometria veïna perquè **cap tela no quedi incrustada dins de troncs, bigues, barrots ni tanques**. Els modes 1 (`Dress_cloth_drape`) i 2 (`Dress_weeds`) existents no canvien; la fusta, la xapa i els ossos no onegen.
- **Flames (`camp_fire.gd`, `camp_flame.gd`, `shaders/camp_flame.gdshader`):** cada foguera, braser o torxa té una flama amb script (fora del batcher) : un sol pla dret que mira la càmera, amb el foc dibuixat per soroll (`blend_premul_alpha`, `fbm`, llavor per instància). Les flames tenen `cast_shadow` desactivat i `custom_aabb` propi. La foguera central, les dues torxes del líder i les torxes del camí les fan servir; a sobre hi ha partícules de «Llagmes», brases i fum, i un `FlickeringOmni` per a la llum.

## Els quatre vàndalos

`scripts/camp_spawner.gd` (node `VandalSpawner`) crea **exactament quatre** `NPC` de la facció `&"vandalo"`, tots guardians de facció, sense patrulla i que no dormen. El vigilant (`dialogue_id = vandal_guarda`, `detection_radius = 8,5` per parlar des de la porta) i en Javier (`dialogue_id = vandal_lider`) tenen diàleg; el brètol i el químic continuen amb `dialogue_id` buit. El vigilant també té diàleg automàtic: quan el jugador entra a prop de la porta tancada, `camp_gate.gd` (`try_start_guard_dialogue()`) inicia `vandal_guarda` si el vigilant és viu, no és hostil i no hi ha cap modal obert; amb la porta ja oberta no es repeteix. Pertanyen al grup `vandals` i porten metadades `camp_role`, `tower_guard` i `leader`. Durant l'assalt del camí de Carlos (`assalt_camp_en_curs`), els quatre es tornen hostils (el vigilant baixa de la torre a defensar la porta) i tres guàrdies del Raso hi entren com a acompanyants; en guanyar (`assalt_camp_guanyat`) el camp queda buit.

| Rol (`model_id`) | Nom | Lloc | Aspecte (`CharacterStyleLibrary`) |
| --- | --- | --- | --- |
| `vandalo_guarda` | Vàndal vigilant | Torre, plataforma a 4,58 m, mirant al sud (a terra durant l'assalt) | Home, pell 3, cabell militar, barba curta, caçadora de cuir blava i texans negres |
| `vandalo_lider` | Javier | Tarima del tron, mirant al sud | Home, pell 1, cabell curt, barba plena, abric desgastat i pantalons negres |
| `vandalo_bruto` | Vàndal brètol | Fora del clos, a l'oest, mirant-lo | Home, pell 4, cabell afro, barba plena, camiseta estripada i texans estripats |
| `vandalo_quimic` | Vàndal químic | Davant la taula del tugurio | Home, pell 2, cabell curt alternatiu, barba curta, camisa estripada i texans estripats |

- Els perfils són a `CharacterStyleLibrary.ROLE_PROFILES`, els conjunts a `ClothingLibrary.ROLE_OUTFITS` i els models a `NPC.MODELS`.
- **Diàlegs i assalt:** vegeu [[Missió Successió]]. Les conseqüències del camp després de cada final queden pendents a [[TO DO]].

## Kit d'assets (`assets/models/camp_vandals/`)

> [!info] Refet el 2026-12-30
> 23 GLB (uns 300.000 triangles) generats amb `furniture_source/furn_camp.py` (perímetre) i `furn_camp_life.py` (vida del camp). Nous: `CV_GateBeam`, `CV_LogSeat`, `CV_Dais` i `CV_PoleLamp`. El text i la taula d'aquesta secció descriuen el kit anterior.

19 GLB propis (**7,4 MB, 169.972 triangles**, 19 `.import`), generats amb `assets/models/camp_vandals_source/build_camp_assets.py` a Blender 5.2.3 amb geometria procedural i els ajudants compartits `mansion_builder_lib` + `brutalist_asset_lib`. Porten color de vèrtex amb AO cuita (`edge_scale = 0,30` perquè l'escorça i els ossos no quedin totes les cares marcades com a aresta), base a Y=0, centre a l'origen i normals ponderades.

- **Calaveres orgàniques (`skull()`):** modelades amb volums tancats fusionats amb **Remesh Voxel** (neurocrani, frontal, occipital, temporals, arcs superciliars, malars, arcs zigomàtics prims, glabel·la, ossos nasals, maxil·lar i arc alveolar), **òrbites i obertura nasal piriforme excavades amb booleans**, conques fosques còncaves a dins, vòmer fi, mandíbula articulada amb el seu propi remesh i 10 dents superiors + 10 inferiors (`MAT_VandalTeeth`) amb peces trencades o absents segons la llavor. Una erosió per soroll trenca la superfície de l'os i `MAT_VandalBone` fa servir el set clivellat `plaster007` amb brutícia a les cavitats. Les banyes del líder són tubs corbs amb crestes de creixement i material fosc `MAT_CampHorn`.
- **Troncs i xapa:** `log_obj()` genera troncs amb escorça ondulada (ones angulars i longitudinals), nodes, panxa corba i puntes tallades a cops o caps esqueixats (`broken`); `_corrugated_mesh()` genera xapes ondulades tancades amb gruix, ones reals i bonys per a cobertes, parets i pegats; `rock_obj()` fa roques angulars per a la foguera i les estaces.
- **Draps amb corda (`add_rag()`):** cada drap (vermell o fosc) va cosit a una màniga sobre una corda tibada amb claus/clavilles de ferro i té quadrícula amb plecs cap enfora i vora esquinçada; es col·loca calculant el marge lliure respecte de la geometria existent per no quedar mai dins d'un objecte.
- **Materials PBR del camp:** `MAT_CampBark` (escorça rugosa i humida, wood051, `uv_scale` 0,86, normal 2,35), `MAT_CampWood` (wood066), `MAT_CampWoodDark` (wood051), `MAT_CampTarp` (fabric030), `MAT_CampTarpPatch` (fabric019), `MAT_CampTarpDark` (fabric030), `MAT_CampClothRed` (fabric030), `MAT_CampClothDark` (fabric019), `MAT_VandalPaint` (paintedplaster016) per als emblemes «V», `MAT_ScrapCorrugated` (corrugatedsteel009, gris-rovellat, `uv_scale` 1,55, normal 2,1), `MAT_CampIron` (ferro forjat fosc i rovellat, metal053c, normal 1,65, rust 0,9), `MAT_CampHorn` (plaster007 fosc i setinat), `MAT_VandalBone` (plaster007, `uv_scale` 2,15) i `MAT_VandalTeeth` (plaster003, ivori més llis). Es conserven les definicions antigues (`MAT_VandalRed`, `MAT_TarpPatch`, `MAT_TarpRed`, etc.) per compatibilitat, però el kit ja no les fa servir.
- **Càrrega:** `CampAssets.material_for()` resol cada `MAT_*` amb `HeroMaterialLibrary` i, per a les teles, en retorna la còpia amb oneig; `CampAssets.spawn()` aplica els overrides i, si escau, `PropCollision`.

| GLB | Ús | Triangles |
| --- | --- | ---: |
| `CV_Watchtower` | Torre de guaita (coberta ondulada real, calavera i draps amb corda) | 16.608 |
| `CV_TrophyRack` | Rellotge de trofeus del líder (8 calaveres orgàniques i banyes) | 34.438 |
| `CV_DrugShack` | Tugurio de la droga (xapa ondulada real) | 16.840 |
| `CV_PitRing` | Clos de baralles (amb calavera orgànica i pals d'escorça) | 12.632 |
| `CV_HangingCage` | Gàbia forjada amb esquelet articulat | 20.062 |
| `CV_FirePit` | Foguera amb roques, trípode i calavera (brases; flama animada al joc) | 6.376 |
| `CV_DrugStill`, `CV_DrugTable`, `CV_DrugCrate` | Alambí, taulell i caixa de droga | 4.160 / 3.812 / 3.124 |
| `CV_DrugScatter` | Escampall de càscares de droga | 3.546 |
| `CV_PalisadeWall`, `CV_PalisadePost` | Palissada d'escorça i pals amb calavera | 7.354 / 7.070 |
| `CV_BarbedFence`, `CV_BarbedCoil` | Filferro punxós i espiral | 4.574 / 1.816 |
| `CV_ScrapBarrier`, `CV_ScrapPile` | Barricada i munt de ferralla | 4.134 / 9.604 |
| `CV_TorchPost`, `CV_SkullPike` | Torxa amb braser i estaca amb calavera | 5.232 / 6.230 |
| `CV_Tent` | Tenda de retalls sense draps vermells | 2.360 |
El món reutilitza també el kit de la Platja (`PB_ScavTent`, caixes, palets i barrils amb `MansionAssets.spawn_platja`), el kit d'El Raso (`RB_DeadTree` amb `RasoAssets.spawn`) i els LODs del bosc perimetral.

## Fitxers principals

- `fib/scenes/camp_vandals.tscn` — escena (Environment HDRI de capvespre, sol amb ombres, sonda `ProbeCamp`, HUD, PostProcess, DecalPass, HeroDressing, AmbientLife, VandalSpawner).
- `fib/scripts/camp_vandals_scene.gd`, `camp_vandals_world.gd` — director i orquestrador.
- `fib/scripts/camp_builder.gd`, `camp_assets.gd`, `camp_terrain.gd`, `camp_forest.gd`, `camp_perimeter.gd`, `camp_gate.gd`, `camp_gate_mesh.gd`, `camp_interior.gd`, `camp_dresser.gd`, `camp_fire.gd`, `camp_flame.gd`, `camp_spawner.gd` — mòduls del món, porta (amb `CampGateMesh` per a taulons i xapes) i flames.
- `fib/shaders/camp_flame.gdshader`, `fib/shaders/hero_pbr.gdshader` — flama animada i `sway_mode = 3` per a les teles.
- `fib/scripts/raso_vandal_gate.gd` — portal i camí de terra de ponent d'El Raso (sense rètols).
- `fib/scripts/raso_world.gd`, `raso_forest.gd`, `scene_transitions.gd`, `map_screen.gd`, `zone_palette.gd`, `decal_pass.gd`, `hero_dressing.gd`, `ambient_life.gd`, `footstep_audio.gd`, `npc.gd`, `character_style_library.gd`, `clothing_library.gd`, `hero_material_library.gd`, `pbr_material_library.gd` — integracions.
- `fib/assets/models/camp_vandals/` (+ `camp_vandals_source/build_camp_assets.py` i `README.md`) — kit de 19 GLB.
- `fib/tests/test_camp_vandals.gd` — 22 proves.
