---
tags: [art, assets, platja, naufragi, blender, brutalisme]
---

# Assets Brutalistes de la Platja del Naufragi

> [!info] Refets el 2026-12-30
> 27 dels 34 models són nous. El nom de la pàgina i del kit es conserva perquè les rutes no canviïn, però ja no són brutalistes: far i casa de la confraria emblanquinats amb carreus, embarcador de fusta i mur de paredat.
> - **Generadors:** `raso_brutalist_source/pilot_ship.py` (CSCL Europa), `raso_brutalist_source/pilot_coast.py` (far, casa, embarcador, mur, escullera, baranes, fita, planxa i contenidors) i `furniture_source/furn_beach.py` (caixes, bidons, toldilla, bot, boia, troncs, posidònia i herba).
> - **Materials nous:** `scripts/coast_material_library.gd`; vaixell i contenidors són pintura que salta sobre rovell.
> - **Encara de `build_platja_assets.py`:** pins, matoll, foguera, runa i dunes A/B. L'escena no els fa servir.
> - **Les descripcions i mides del catàleg de sota** que parlen de formigó són de la versió anterior; les mides generals es mantenen (el far fa ara 7,1 m de fons).

Kit **Brutalista/Racionalista** de la Platja del Naufragi, fet a Blender per substituir els blocs procedurals i els packs retro de natura de la cala on va encallar el **CSCL Europa**. El far, la caseta de la Confraria, el mur de contenció, l'embarcador de formigó, les baranes del camí, les defenses marítimes i el campament dels saquejadors segueixen el mateix llenguatge austar que la resta de zones populars: formigó vist castigat per la sal, acer rovellat, geometria funcional i sense ornament. L'Art Deco continua reservat a les zones d'elit.

## Rutes, llicència i organització

- **Llicència:** els 34 models GLB i els scripts que els generen són obra pròpia del projecte; les textures PBR són CC0 d'AmbientCG (`fib/assets/materials/ambientcg/`) i els rocs escanejats són CC0 de Poly Haven (`fib/assets/polyhaven/`). **No s'ha fet servir Tripo3D** perquè gasta crèdits: queda reservat a peces orgàniques complexes si l'usuari ho autoritza explícitament.
- **Models finals (GLB + `.import`):** `fib/assets/models/platja_brutalist/` — 34 fitxers, ~6,4 MB.
- **Font Blender i script:** `fib/assets/models/platja_brutalist_source/` (amb `.gdignore`):
  - `platja_brutalist_source.blend` — showroom amb els 34 assets.
  - `build_platja_assets.py` — constructor paramètric; reutilitza `mansion_builder_lib.py` (bisells dirigits, torns, barres, toros, màscares de vèrtex i exportació GLB) i `brutalist_asset_lib.py` (`cyl_between`, `ring_in_plane`, `barrel_parts` i `rubble_parts`).
- **Carregador:** `fib/scripts/mansion_assets.gd` (`MansionAssets.PLATJA_ROOT`, `PLATJA_MODELS`, `platja_path_for()` i `spawn_platja()`).
- **Materials:** `fib/scripts/hero_material_library.gd` + `fib/shaders/hero_pbr.gdshader` (22 PBR nous `MAT_*` i 4 d'especials/emissors) i `fib/scripts/pbr_material_library.gd` (`coast_sand`, `coast_sand_wet`, `coast_gravel`). El mar fa servir `fib/shaders/sea_water.gdshader`.
- **Estructura i decoració:** `fib/scripts/platja_shell.gd` (far, caseta, mur, escullera, embarcador, baranes i fita), `fib/scripts/naufragi_builder.gd` (buc CSCL Europa, contenidors, col·lisions i porta placeholder), `fib/scripts/platja_dresser.gd` (restes, campament, natura costanera, troncs, dunes i algues) i `fib/scripts/platja_naufragi_world.gd` (orquestrador prim, terra, camí, penya-segats, mar i llums).

## Convencions

- Escala real en metres; Blender Z amunt i **front a −Y → +Z a Godot**.
- Origen a la base (`Y=0`) per a peces de terra; excepcions: **`PB_CSCLEuropa`** té l'origen a la línia de flotació (quilla a `Y=-2`, coberta a `Y=5`, proa a `+Z`), **`PB_JettySlab`** i **`PB_JettyBroken`** tenen l'origen a la cara superior de la coberta del moll (les piles baixen fins a `Y≈-2,3`), i el **far** s'assenta sobre el promontori rocós a `Y=0,10`.
- Malla neta: només quads i triangles, sense n-gons, sense arestes no-manifold, sense cares degenerades i volum signat positiu. Color de vèrtex `COLOR_0`: **R** desgast d'arestes, **G** brutícia, **B** variació de to.
- Validació Blender: **34/34** amb 0 n-gons, 0 arestes no-manifold, 0 cares degenerades i volum positiu.

## Materials

- **PBR de costa:** `MAT_CoastConcrete` (formigó vist salat), `MAT_CoastConcreteDark` (formigó humit i sòcols), `MAT_CoastSand` (dunes), `MAT_Seaweed` (algues).
- **Vaixell i contenidors:** `MAT_ShipHull` (casc fosc amb rovell a les arestes), `MAT_ShipRed` (obra viva i xemeneia), `MAT_ShipDeck` (coberta verda gastada), `MAT_ShipWhite` (superestructura amb pintura escrostonada i regalims de rovell), `MAT_ShipVoid` (interiors i forats), `MAT_ContainerFrame`, `MAT_ContainerBlue`, `MAT_ContainerOrange`, `MAT_ContainerGreen`, `MAT_ContainerWhite`, `MAT_BoatOrange`.
- **Campament i natura:** `MAT_MooringRope`, `MAT_Tarp`, `MAT_DriftWood`, `MAT_DriftWoodDark`, `MAT_PineBark`, `MAT_PineNeedles`, `MAT_DuneGrass`.
- **Especials/emissors (StandardMaterial3D):** `MAT_BeaconLamp` (llum del far), `MAT_PorchLamp` (fanal de la caseta i del far), `MAT_CampfireFlame` i `MAT_Ember`.
- **PBR procedural (PbrMaterialLibrary):** `coast_sand` i `coast_sand_wet` són **sorra fotogramètrica escanejada de platja** de Poly Haven (CC0: `coast_sand_02` seca i `coast_sand_01` humida, 2K, 20,4 MB, mapes diff/nor_gl/arm a `assets/polyhaven/coast_sand_*/textures/`); `coast_gravel` continua sent `gravel043` d'AmbientCG. Tots tres amb triplanar. El mar usa `sea_water.gdshader` amb onades analítiques, fresnel de posta de sol, escuma a la línia de la marea, refracció per pantalla, absorció submarina i càustiques.

## Catàleg

| Àlies | GLB | Mides aprox. (Godot X × Y × Z, m) | Ús |
| --- | --- | --- | --- |
| `ship` | `PB_CSCLEuropa` | 10,2 × 22,2 × 47,5 | Buc encallat de la Trans-Iberiana: casc amb bulb i timó, coberta, dues escotilles, dues grues enreixades, superestructura de tres pisos amb pont i xemeneia, pals, radar, baranes, bretxa de babord i forat a coberta (39.484 tris, 13 materials) |
| `container_blue` | `PB_ContainerBlue` | 6,22 × 2,53 × 2,48 | Contenidor marítim blau amb corrugacions, marc, cantoneres, portes, barres de tancament i manovelles |
| `container_orange` | `PB_ContainerOrange` | 6,22 × 2,53 × 2,48 | Contenidor taronja |
| `container_green` | `PB_ContainerGreen` | 6,22 × 2,53 × 2,48 | Contenidor verd |
| `container_white` | `PB_ContainerWhite` | 6,22 × 2,53 × 2,48 | Contenidor blanc |
| `lighthouse` | `PB_Lighthouse` | 9,83 × 22,28 × 7,96 | Far Brutalista: sòcol octogonal escalonat, torre troncopiramidal amb llindes d'encofrat i espitlleres, portal amb tendal, cos annex, galeria cantileverada amb permòdols i barana, llanterna de vidre amb lent emissiva, cúpula de coure oxidat, antena i escala posterior |
| `coast_station` | `PB_CoastStation` | 8,00 × 5,90 × 5,51 | Caseta de la Confraria de Pescadors: caixa de formigó amb finestra de cinta, porta d'acer, toldilla, coberta plana amb volada, rètol de formigó, quadre elèctric, conductes, fanal i banc |
| `jetty_slab` | `PB_JettySlab` | 3,22 × 3,39 × 6,00 | Tram de moll de formigó de 6 m (origen a la coberta): llosa, bigues, piles, vorada, barana d'acer, bitàcula i desguàs |
| `jetty_broken` | `PB_JettyBroken` | 4,41 × 3,39 × 4,49 | Tram trencat del moll amb vora esqueixada, ferrers doblegats, barana caiguda i blocs enfonsats |
| `breakwater` | `PB_BreakwaterBlock` | 2,30 × 1,90 × 2,30 | Bloc d'escullera de formigó amb xamfrà, capses d'izada, anella de ferro i algues |
| `seawall` | `PB_SeaWallSegment` | 6,04 × 2,36 × 1,44 | Tram de mur de contenció de 6 m amb remat, sabata, contraforts, junts, desguassos amb regalims de rovell i anella de amarratge |
| `guardrail` | `PB_GuardRail` | 3,00 × 1,31 × 0,30 | Barana del camí: vorada de formigó, posts i passamans d'acer oxidat |
| `fita` | `PB_FitaMarker` | 1,05 × 1,88 × 0,75 | Fita de la platja: fita troncopiramidal de formigó amb placa d'acer, rivets i franja blanca |
| `lifeboat` | `PB_Lifeboat` | 2,10 × 1,08 × 5,43 | Bot salvavides obert amb casc taronja, regala blanca, banyera fosca, bancs, rems, forques, corda i número |
| `crate` | `PB_CargoCrate` | 0,95 × 0,92 × 0,79 | Caixa de càrrega de fusta amb cantoneres, llistons, cintes de ferro i estampat |
| `crate_open` | `PB_CargoCrateOpen` | 1,39 × 0,94 × 1,02 | Caixa oberta amb tapa a mitges, aïlla recolzada, pots i paper |
| `barrel_blue` | `PB_OilBarrelBlue` | 0,63 × 0,93 × 0,63 | Barril de petroli blau amb anells, taps i etiqueta |
| `barrel_rust` | `PB_OilBarrelRust` | 0,63 × 0,93 × 0,63 | Barril rovellat |
| `pallet` | `PB_Pallet` | 1,21 × 0,17 × 1,03 | Palet de fusta amb tres taulers, blocs i taules superiors |
| `rope_coil` | `PB_RopeCoil` | 1,14 × 0,29 × 0,77 | Rotllo de corda d'amarratge amb cap solt |
| `campfire` | `PB_Campfire` | 1,63 × 1,56 × 1,50 | Foguera amb anell de blocs, troncs cremats, brases, flames i trípode amb calderó |
| `scav_tent` | `PB_ScavTent` | 5,36 × 2,66 × 5,20 | Toldilla inclinada dels saquejadors: tubs rovellats, travessers, lona en panells solapats amb esquerdes, faldó posterior, cordes i estaques |
| `drift_log_a` | `PB_DriftLogA` | ~4,6 × 0,7 × 0,8 | Tronc d'arrossegament llarg amb branques trencades |
| `drift_log_b` | `PB_DriftLogB` | ~3,1 × 0,8 × 0,9 | Tronc d'arrossegament curt i gruixut |
| `hull_plate` | `PB_HullPlate` | ~6,0 × 0,45 × 2,7 | Planxa del casc amb vora esqueixada, franja vermella, rovells i aleta doblegada |
| `buoy` | `PB_WreckBuoy` | ~1,9 × 2,4 × 1,6 | Boia de navegació encallada amb flotador vermell, faixa blanca, gàbia, llum vermella i cadena |
| `pine_a` | `PB_PineA` | ~5,8 × 8,6 × 5,6 | Pi mediterrani alt amb tronc corbat, branques i coixinets de fulles |
| `pine_b` | `PB_PineB` | ~5,2 × 6,2 × 5,0 | Pi baix i escarrit amb copa asimètrica |
| `shrub` | `PB_Shrub` | ~1,5 × 1,1 × 1,5 | Arbust costaner de tiges llenyoses i fulles |
| `dune_grass` | `PB_DuneGrass` | ~0,9 × 1,0 × 0,9 | Mata d'herba de duna amb fulles fines i espigues |
| `dune_a` | `PB_DuneA` | ~7,2 × 0,78 × 4,8 | Duna de sorra llarga i baixa amb material PBR |
| `dune_b` | `PB_DuneB` | ~4,6 × 0,55 × 3,6 | Duna petita |
| `rubble` | `PB_RubblePile` | ~1,8 × 0,7 × 1,6 | Munt de runa de formigó amb ferrers retorçats |
| `kelp` | `PB_KelpDebris` | ~1,6 × 0,08 × 1,4 | Mata d'algues xafades de la línia de marea |

## Estructura Brutalista de la cala

- **Far (`PB_Lighthouse`):** substitueix l'antic far de franges blanques i vermelles per una torre de formigó vist amb sòcol octogonal, juntes d'encofrat, espitlleres, portal amb tendal de formigó i cos annex de servei. La galeria volat amb permòdols, la barana d'acer, la llanterna de vidre brut amb lent emissiva i la cúpula de coure oxidat donen el punt de referència de la cala. És paisatge, no transitable.
- **Caseta de la Confraria (`PB_CoastStation`):** volum racionalista de formigó amb finestra de cinta, porta d'acer, toldilla amb tirants, coberta plana amb volada i ampit, rètol pintat «COFRADIA DE PESCADORES», quadre elèctric, conductes, fanal i banc. És el teló de fons del campament dels saquejadors i de l'accés a l'embarcador.
- **Mur de contenció (`PB_SeaWallSegment`):** cinc trams de 6 m tanquen el límit sud-oest de la cala amb contraforts, junts, desguassos i una anella de amarratge.
- **Escullera (`PB_BreakwaterBlock`):** nou blocs de formigó amb xamfrà i anella d'izada dispersos per la vorera i el promontori del far, amb alguns mig submergits.
- **Embarcador de formigó (`PB_JettySlab` + `PB_JettyBroken`):** tres trams de moll de formigó sobre piles de 6 m i un tram trencat amb ferrers exposats substituint l'antic embarcador de pals podrits; hi queda una corda d'amarratge.
- **Camí de la costa (`PB_GuardRail`):** nou baranes de vorada de formigó i tub d'acer a les vores del corriol (sortida, revolts i baixada) com a infraestructura racionalista de camí costaner.
- **Fita (`PB_FitaMarker`):** monòlit de formigó amb placa d'acer i la inscripció «EL RASO», a la sortida del camí (`FitaDeLaPlatja`). És la fita física que descobreix el Naufragi al mapa provincial (`FitaViatgeNaufragi`, `TravelLandmark`) i obre el viatge ràpid amb El Raso.
- **Penya-segats:** es mantenen els rocs escanejats de Poly Haven, però el banc de roca de darrere s'ha baixat i les cares escanejades s'han fet més altes (`SCANNED_BANK_H`), de manera que desapareixen les grans parets planes que abans es veien per sobre dels rocs; el congost continua fent servir rocs angulars de reserva. El promontori del far és ara una plataforma rocosa baixa amb blocs escanejats al voltant, amb el sector d'entrada lliure.

## Vaixell i campament

- **CSCL Europa (`PB_CSCLEuropa`):** model de 39.484 triangles amb casc de dues tonalitats (obra viva vermella i francbord fosc), bulb de proa, timó, coberta amb costures, dues escotilles amb tapes nervades, dues grues enreixades amb politges, cable i ganxo, superestructura de tres plantes amb finestres, balcons, pont amb ales i baranes, xemeneia inclinada amb banda blanca i corona negra, pals, radar i antena. Els noms «CSCL EUROPA» i «TRANS-IBERIANA» es pinten amb `Label3D` des de `naufragi_builder.gd`; hi ha bretxa fosca i planxes estripades a babord, forat a la coberta i planxes doblades. La bretxa continua sent una porta placeholder.
- **Contenidors:** quatre a coberta (blau, taronja, blanc i un verd apilat) i tres més escampats per la sorra, tots amb el model corrugat de Blender; el blau porta el gravat «TRANS-IBERIANA».
- **Campament dels saquejadors:** toldilla de lona (`PB_ScavTent`), foguera amb trípode i calderó (`PB_Campfire`) amb llum intermitent, caixes, caixa oberta, barrils, palet i corda. Insinua que algú ja ha estat saquejant el buc.
- **Restes i natura:** planxa del casc amb el nom, bot salvavides, boia encallada, troncs d'arrossegament, dunes PBR, mates d'algues, arbustos, herba de duna i pins de Blender a les vores de la cala i darrere dels penya-segats (amb col·lisió de tronc dins la cala). Fora `retro_nature_pack`, `Forest Model Pack` i `tree_asset.gd` de la platja.

## Mar i sorra

- **Mar:** `shaders/sea_water.gdshader` sobre un `PlaneMesh` subdividit de 600 × 320 m; onades analítiques al vèrtex i a la normal, fresnel de posta de sol, ripples de detall i escuma animada a la línia de la marea. La **refracció real** llegeix `hint_screen_texture` i `hint_depth_texture`: desplça la mostra segons la normal de l'onada (amb retorn a la mostra directa si topa amb un objecte per sobre l'aigua), atenua el fons amb absorció cromàtica segons el gruix d'aigua i hi afegeix càustiques subtils; el canal PBR queda per als reflexos d'entorn/SSR (`ROUGHNESS` baixa).
- **Sorra:** `PBR_LIBRARY` amb `coast_sand` (`coast_sand_02` de Poly Haven, CC0), `coast_sand_wet` (`coast_sand_01` de Poly Haven, CC0) i `coast_gravel` (`gravel043` d'AmbientCG), dunes de Blender `PB_DuneA`/`PB_DuneB` i la rampa de sorra humida existent. Fora l'antic estuc tintat `ground080` de la sorra de la platja.

## Mapa

`MAPS.platja_naufragi` manté les cinc zones originals i n'afegeix dues per reflectir l'obra civil nova: **Embarcador** (moll de formigó) i **Caseta de la costa** (Confraria). Els límits del mapa no canvien (X −56..56, Z −38..80).

## Pendent

- Totes les zones populars ja estan migrades a Brutalista/Racionalista (vegeu [[Inici]] i [[TO DO]]). L'Art Deco només s'ha de fer servir en zones d'elit.
- El mar ja té refracció real i absorció submarina, i la sorra una textura fotogramètrica de platja (Poly Haven CC0).
- Continuen pendents l'interior visitable del buc, els NPCs i el botí del campament i els encontres al camí (el viatge ràpid des de `FitaDeLaPlatja` ja està connectat al mapa provincial).
