---
tags: [art, assets, fabriques, poligon, blender, brutalisme]
---

# Assets Brutalistes de les Fàbriques Bessones

Kit **Brutalista/Racionalista** dels interiors de les tres fàbriques del polígon industrial d'El Raso (**Conserves del Mar**, **Hierros del Mar** i **Textiles Ruiz**), fet a **Blender** per substituir tota la maquinària, el mobiliari i les peces procedurals antigues. Les tres naus comparteixen la mateixa planta (`FactoryLayout`) i el mateix llenguatge industrial austere: formigó vist amb juntes d'encofrat i forats de tirant, totxo, coberta en dent de serra amb encavallades d'acer, finestres altes, sòcols de pintura verda escrostonats, serveis exposats i maquinària d'acer pintat. La segona passada (2026-12-18) hi afegeix 10 models de desgast i trencats (48 GLB en total) i el mòdul `FactoryWear`. No s'ha fet servir **Tripo3D**: tot és geometria paramètrica de Blender i no calia gastar crèdits; queda reservat a peces orgàniques complexes només amb autorització explícita de l'usuari.

> **2026-12-30: kit refet.** Els 52 mobles i màquines surten d'`assets/models/furniture_source/furn_plant{,_food,_iron,_cloth}.py` amb materials `MAT_Fn*`, i l'obra de les naus (`FB_PlantHall`, `FB_PlantRoof`, `FB_PlantBay`, `FB_PlantBayRuin`, `FB_PlantRooms`) d'`assets/models/raso_brutalist_source/pilot_factory_inside.py`, amb els acabats de `FactoryFinishes`. Tot és obra pròpia; textures CC0 d'AmbientCG. El generador antic (`build_factories_assets.py` i el `.blend`) es conserva com a arxiu i no s'ha de tornar a executar.

## Rutes, llicència i organització

- **Llicència:** els 48 models GLB i els scripts que els generen són obra pròpia del projecte; les textures PBR són CC0 d'AmbientCG (`fib/assets/materials/ambientcg/`).
- **Models finals (GLB + `.import`):** `fib/assets/models/factories_brutalist/` — 48 fitxers `FB_*.glb`.
- **Font Blender i script (amb `.gdignore`):** `fib/assets/models/factories_brutalist_source/` — `factories_brutalist_source.blend` i `build_factories_assets.py` (48 constructors, validació de malla i exportació; els constructors accepten paràmetres de variant aturada/oberta i `finish_grounded()` assegura l'origen a Y=0). Reutilitza `mansion_builder_lib.py` i `brutalist_asset_lib.py` (`cyl_between`, `handwheel`, `rubble_parts`, etc.).
- **Carregador:** `fib/scripts/factory_assets.gd` (`FactoryAssets.MODELS`, `path_for()` i `spawn()`).
- **Materials:** `fib/scripts/factory_material_library.gd` (`FactoryMaterialLibrary`) amb 15 PBR propis (`MAT_FactoryBrick`, `MAT_FactoryBrickDark`, `MAT_FactoryGreenSteel`, `MAT_FactoryRedSteel`, `MAT_FactoryBlueSteel`, `MAT_FactoryCreamSteel`, `MAT_FactoryBelt`, `MAT_FactoryBrass`, `MAT_FactoryDyeRed`, `MAT_FactoryDyeBlue`, `MAT_FactoryBrine`, `MAT_FactoryOil`, `MAT_FactoryClothRed`, `MAT_FactoryClothBlue`, `MAT_FactoryClothCream`) i un especial emissor (`MAT_FactoryGlow`) sobre `hero_pbr.gdshader`; la resta de noms es resolen amb `BrutalistMaterialLibrary` i `HeroMaterialLibrary`. `FactoryBuilder` hi afegeix els materials de desgast (`rust_wash`, `oil_stain`, `mould`, `bare_plaster`, `chipped_green`, `damp_dark`, `burn_mark`, `frost`) i l'helper `floor_stain()` per a tolls ovalats.
- **Arquitectura, props i desgast:**
  - `fib/scripts/factory_builder.gd` (`FactoryBuilder`): paleta PBR de l'arquitectura i del desgast, rètols de placa d'acer (`sign_plate`), franges de perill, runa, tolls ovalats i `floor_stain()`.
  - `fib/scripts/factory_shell.gd` (`FactoryShell`): murs, coberta, finestres, persiana del moll, sostres tècnics, detalls de paret i rètols.
  - `fib/scripts/factory_common_props.gd`: oficina, vestidor, moll de càrrega i detalls de la nau amb assets de Blender (i peces reutilitzades de l'hospital i l'ajuntament), incloent-hi cartró xafat i caixes obertes.
  - `fib/scripts/factory_theme_conserves.gd`, `factory_theme_hierros.gd`, `factory_theme_textiles.gd`: producció de cada nau amb variants aturades, caixes obertes, ferralla, bobines tombades i retalls.
  - `fib/scripts/factory_wear.gd` (`FactoryWear`, nou): pintura verda escrostonada, regalims de rovell, floridura, esquerdes, humitats als sostres tècnics, vidres trencats, engrunes, tolls i desgast específic de cada tema.
  - `fib/scripts/factory_world.gd`: orquestrador prim, porta `PortaSortidaElRaso`, `_build_wear()` amb `FactoryWear`, llum ambient i parpelleig.
- **Escenes:** `fib/scenes/fabrica_conserves.tscn`, `fabrica_hierros.tscn` i `fabrica_textiles.tscn` (ACES, SSAO/SSIL, boira, SDFGI desactivat).

## Convencions

- Escala real en metres; Blender Z amunt i **front a −Y → +Z a Godot**.
- Orígens: **base (`Y=0`)** per a peces de terra i maquinària; **pla de paret (`z local = 0`, front cap a +Z)** per a `FB_PegRail` i `FB_WashBasin`; **sostre (`Y=0` cap avall)** per a `FB_HangingLamp` i `FB_LinearLight`; el pont grua `FB_OverheadCrane` té l'origen a terra i les cintes de suspensió arriben a la coberta (`Y≈10`).
- Malla neta: només quads i triangles, 0 n-gons, 0 arestes no-manifold, 0 cares degenerades i volum signat positiu. Color de vèrtex `COLOR_0`: **R** desgast d'arestes, **G** brutícia, **B** variació de to.
- Validació Blender: **48/48** assets amb 0 n-gons, 0 arestes no-manifold, 0 cares degenerades i volum positiu.

## Catàleg (`FB_*`, 52 assets)

| Àlies | GLB | Mides (Godot X × Y × Z, m) | Què és |
| --- | --- | --- | --- |
| `conveyor` | `FB_Conveyor` | 4,10 × 0,98 × 1,24 | Cinta de 4 m: perfils en U, corrons, banda de goma, motor i botonera |
| `conveyor_stalled` | `FB_ConveyorStalled` | 4,28 × 1,00 × 1,83 | Banda esquinçada, corró a terra i llaunes escampades |
| `can_tray` | `FB_CanTray` | 1,16 × 0,18 × 0,48 | Safata de zinc amb llaunes etiquetades |
| `can_tray_spilled` | `FB_CanTraySpilled` | 1,55 × 0,28 × 1,14 | Safata bolcada i llaunes a terra |
| `labeler` | `FB_LabelerMachine` | 2,90 × 2,75 × 1,44 | Etiquetadora amb plat giratori, bobines, guies i quadre |
| `labeler_stalled` | `FB_LabelerStalled` | 3,52 × 2,75 × 2,10 | La mateixa, amb la porta oberta i una bobina desenrotllada |
| `retort` | `FB_Retort` | 3,34 × 2,38 × 1,49 | Autoclau de vapor amb porta de cargols, llistons i manòmetres |
| `brine_tank` | `FB_BrineTank` | 2,30 × 2,54 × 2,52 | Bóta de dogues amb cèrcols, agitador i aixeta |
| `fish_table` | `FB_FishTable` | 2,51 × 1,20 × 1,11 | Taula d'acer amb aixeta, tallador i ganivets |
| `fish_crate` | `FB_FishCrate` | 0,77 × 0,31 × 0,46 | Caixa de llistons amb sal i bacallà assecat |
| `cold_shelf` | `FB_ColdShelf` | 3,37 × 2,36 × 0,69 | Prestatgeria de graella amb caixes i llaunes |
| `compressor` | `FB_Compressor` | 1,86 × 1,52 × 0,75 | Compressor de dos cilindres amb volant i calderí |
| `cold_door` | `FB_ColdDoor` | 2,00 × 2,57 × 0,28 | Porta aïllant de cambra |
| `loom` | `FB_Loom` | 2,00 × 2,52 × 1,58 | Teler mecànic de fosa amb ordit, lliços, batan i corretja |
| `loom_broken` | `FB_LoomBroken` | 2,13 × 2,43 × 1,62 | Teler ensorrat amb l'arcada caiguda |
| `sewing_table` | `FB_SewingTable` | 2,18 × 1,48 × 0,85 | Taula de dos llocs amb màquines de cosir negres i pedals |
| `spool_rack` | `FB_SpoolRack` | 2,70 × 2,48 × 0,68 | Prestatgeria de fusta plena de bobines |
| `spool_rack_tipped` | `FB_SpoolRackTipped` | 2,64 × 0,50 × 1,72 | Prestatgeria a terra i bobines escampades |
| `dye_vat_red` | `FB_DyeVatRed` | 2,48 × 1,99 × 2,45 | Bóta de tint vermell amb serpentí de coure i roba escorrent |
| `dye_vat_blue` | `FB_DyeVatBlue` | 2,48 × 1,99 × 2,45 | La mateixa, de tint blau |
| `folding_table` | `FB_FoldingTable` | 2,61 × 0,99 × 1,11 | Taula de plegar amb piles de roba i rotlles |
| `cloth_trolley` | `FB_ClothTrolley` | 1,72 × 1,84 × 0,73 | Carro de tub amb peces penjades |
| `forge` | `FB_Forge` | 3,37 × 11,34 × 3,41 | Farga de maó amb brasa, campana de planxa i xemeneia |
| `anvil` | `FB_Anvil` | 1,08 × 0,95 × 0,86 | Enclusa sobre una soca, amb martells i tenalles |
| `power_hammer` | `FB_PowerHammer` | 2,24 × 2,57 × 1,10 | Martell pneumàtic de coll de cigne |
| `hydraulic_press` | `FB_HydraulicPress` | 2,84 × 3,30 × 1,40 | Premsa de quatre columnes amb grup de pressió |
| `hydraulic_press_stalled` | `FB_HydraulicPressStalled` | 2,84 × 3,30 × 2,31 | La mateixa, encallada i amb la mànega a terra |
| `bar_rack` | `FB_BarRack` | 5,11 × 2,56 × 0,85 | Prestatge en voladís amb rodons, tubs i platines |
| `bar_stack` | `FB_BarStack` | 5,16 × 0,41 × 0,74 | Feixos de barres lligats |
| `overhead_crane` | `FB_OverheadCrane` | 28,82 × 6,51 × 0,98 | Bigues carrileres penjades, carro, polispast i ganxo |
| `cut_saw` | `FB_CutSaw` | 1,91 × 2,01 × 1,97 | Serra alternativa d'arc amb mordassa |
| `cut_saw_stalled` | `FB_CutSawStalled` | 3,06 × 2,01 × 1,97 | La mateixa, amb l'armari obert i retalls |
| `grinder` | `FB_Grinder` | 0,96 × 1,29 × 0,52 | Mola doble de peu |
| `quench_tank` | `FB_QuenchTank` | 1,81 × 1,64 × 1,72 | Bassa de trempar de planxa reblada |
| `workbench` | `FB_Workbench` | 2,14 × 1,88 × 1,28 | Banc d'ajustador amb cargol, calaixos i eines |
| `locker_row` | `FB_LockerRow` | 3,84 × 2,24 × 0,62 | Vuit taquilles, capses i botes |
| `changing_bench` | `FB_ChangingBench` | 2,50 × 0,50 × 0,54 | Banc de vestidor |
| `peg_rail` | `FB_PegRail` | 2,20 × 1,16 × 0,24 | Penjador amb dues granotes i un casc |
| `wash_basin` | `FB_WashBasin` | 1,02 × 1,23 × 0,44 | Pica de porcellana amb dues aixetes i mirall |
| `office_desk` | `FB_OfficeDesk` | 2,14 × 1,29 × 0,98 | Escriptori d'acer amb màquina d'escriure, telèfon i flexo |
| `hanging_lamp` | `FB_HangingLamp` | 0,76 × 2,88 × 0,76 | Pantalla esmaltada amb cadena i reixeta |
| `linear_light` | `FB_LinearLight` | 1,60 × 0,17 × 0,21 | Pantalla de dos fluorescents |
| `pallet_crates` | `FB_PalletCrates` | 1,12 × 1,01 × 1,00 | Palet amb tres caixes de fusta |
| `hand_truck` | `FB_HandTruck` | 0,62 × 1,50 × 0,59 | Carretó amb una caixa |
| `crate_open_cans` | `FB_CrateOpenCans` | 1,46 × 0,61 × 0,75 | Caixa oberta de llaunes |
| `crate_open_parts` | `FB_CrateOpenParts` | 1,46 × 0,55 × 0,73 | Caixa oberta de peces de ferro |
| `cardboard_collapsed` | `FB_CardboardCollapsed` | 1,58 × 0,40 × 1,14 | Capsa xafada amb papers |
| `scrap_pile` | `FB_ScrapPile` | 1,31 × 0,45 × 1,22 | Munt de ferralla |
| `fire_extinguisher` | `FB_FireExtinguisher` | 0,21 × 0,68 × 0,22 | Extintor de pols |
| `hose_reel` | `FB_HoseReel` | 0,57 × 0,71 × 0,32 | Mànega d'incendis de paret |
| `traffic_cone` | `FB_TrafficCone` | 0,36 × 0,52 × 0,36 | Con de goma |
| `roof_debris` | `FB_RoofDebris` | 5,51 × 3,41 × 5,34 | Encavallada, taulons, zinc i vidres caiguts |

## Arquitectura Brutalista/Racionalista

- **Planta compartida:** es manté l'empremta X −15..+15, Z −10..+10, l'altura interior de 10 m, la porta d'entrada a X −11,5, el moll de 8×6 amb persiana, les particions de serveis i les portes obertes. El mapa (`MapScreen`) no canvia.
- **Tancaments i coberta:** mur oest de totxo amb pilastres de formigó i tirants; mur est de formigó amb juntes d'encofrat, forats de tirant i pilastres; mur sud amb finestres altes de fusteria d'acer i vidres trencats; mur nord de totxo amb persiana de slats, guies, capçal i finestres altes. La coberta és de **dent de serra** amb cinc crugies, claraboies de vidre amb muntants, corretges, encavallades, bigues mestres, tirants creuats i tancaments esglaonats a les testeres. A Textiles Ruiz la crugia 4 queda esfondrada.
- **Franja de serveis:** sostres tècnics a 3,6 m sobre oficina, vestidor i sala tècnica, amb bigues, conductes rectangulars, canonades i tirants; biga de suport dels llums del moll. Sòcol de pintura verda industrial escrostonada a totes les parets, humitats i taques de formigó.
- **Detalls i rètols:** placa del títol de cada fàbrica a la paret sud, rètols de placa d'acer amb vores grogues i rivets **en castellà** (`MUELLE DE CARGA`, `OFICINA`, `VESTUARIO`, `SALIDA`, `ENLATADO`, `FORJA`, `TELARES`, `CÁMARA FRÍA`, `TALLER DE HIERRO`, `TINTORERÍA`), extintor, mànega, cons, tolls i runa. Com a la resta de zones d'El Raso, els cartells físics són en castellà (som a Múrcia); la interfície i els prompts segueixen en català.
- **Conserves del Mar:** sis mòduls de cinta amb safates de llaunes (el quart és la variant aturada `FB_ConveyorStalled`), etiquetadora aturada (`FB_LabelerStalled`), safates bolcades, caixes obertes de llaunes, cartró xafat, autoclau-retort, tres dipòsits de salmorra amb canonades, quatre taules de peix amb caixes, palets, barrils reutilitzats del clavegueram i la cambra freda amb panells aïllants, juntes d'acer, dues prestatgeries, compressor, porta aïllant amb marc, caixa oberta, gel fi, humitat i llum blava.
- **Hierros del Mar:** forja amb boca encesa i xemeneia fins a la coberta, enclusa, martell pilot, premsa hidràulica aturada (`FB_HydraulicPressStalled`), dos bancs de treball amb panell d'eines, tres prestatgeries de barres, feix de barres, pont grua penjat de la coberta, munt d'aram (`FB_ScrapPile`), caixes de peces obertes i cartró xafat, i taller de tall amb serra aturada (`FB_CutSawStalled`), prestatgeria escalada i mola.
- **Textiles Ruiz:** set telers (un d'ensorrat), quatre taules de cosir, tres prestatgeries de bobines més una de tombada (`FB_SpoolRackTipped`), peces de tela penjades en barres amb suports, taula de doblar, carro de teles, caixes obertes, cartró xafat, munt d'aram, dues cubetes de tint amb bassals i canonades, i l'enderroc amb bigues caigudes, runa i vidres trencats.
- **Desgast (`FactoryWear`, 2026-12-18):** decals i peces primes PBR sense col·lisió: pintura verda escrostonada amb enguixat/maó vist i estelles, regalims de rovell sota finestres altes, tires i forats de tirant, floridura als sòcols, esquerdes, humitats als sostres tècnics, vidres trencats sota les finestres, engrunes de guix/formigó/totxo i tolls ovalats. Per tema: Conserves afegeix gel fi, humitat a la cambra freda, salmorra i papers vells; Hierros afegeix sutge a la forja i la paret est, oli de la premsa fins al desguàs i encenalls; Textiles afegeix bassals de tint vermell/blau, rastre fins a la porta, floridura, retalls de tela i fils. Els tolls es dibuixen amb `floor_stain()` (cilindres aixafats) perquè no semblin taulons.
- **Correccions de col·locació i z-fighting (2026-12-22):** el sòcol verd, les juntes, els forats de tirant i les faixes del mur nord es retallen a les obertures de portes i moll (`FactoryShell.wall_segments()`); `FactoryWear` limita els decals est/oest a la fondària real de la nau (`INNER_Z`); els armaris, penjadors, pica, rellotges, prestatgeries, canonades, caixes de peix i equips de la cambra freda queden encastats a paret/taula; la porta exterior de la nau és `HE_DoorMetal` amb el mateix acer PBR a les dues cares i va per davant de la cimentació amb portal i graó. A `FB_LabelerMachine` i `FB_LabelerStalled`, la finestra, el vidre, les dues nanses i les potes posteriors estan esglaonats perquè `ZfightGuard` doni 0 conflictes.
- **Reutilització:** `MansionAssets.spawn_hospital()` (cadira d'oficina i arxivador), `MansionAssets.spawn_ajuntament()` (caixa forta i rellotges), `BrutalistAssets.spawn_clavegueram()` (barrils, caixes i runa), `MaterialFactory` per als materials de desgast, `WorldBuilder` per a primitives, col·lisions, llums i parpelleig, i `StaticBatcher` (que ara fusiona també malles hero multi-superfície opaques) per reduir draw calls.

## Rendiment revisat

- Kit de **48 GLB multi-superfície:** **175.184 triangles** i **342 superfícies** en total (mitjana 3.650 tris i 7,1 superfícies per asset); màxim per peça 7.020 tris (`FB_BarRack`, seguit de `FB_Retort` 6.948 i `FB_SpoolRack` 6.912) i 15 superfícies (`FB_LabelerMachine`/`FB_HydraulicPress`).
- Optimitzacions: `FB_SpoolRack` baixa de 8.640 a **6.912 tris** (−20 %) reduint segments de bobines i bisells.
- Auditoria i pressupost automatitzats: `fib/tests/audit_kit_performance.gd` imprimeix el desglossament per asset i `fib/tests/test_kit_performance.gd` fixa els límits (≤ 180.000 tris i ≤ 355 superfícies al kit, ≤ 7.500 tris i ≤ 16 superfícies per peça). Valoració de Tripo3D: la maquinària, els estris i les deixalles es modelen amb precisió suficient amb primitives paramètriques de Blender, per tant **no cal** gastar crèdits; queda reservat a peces orgàniques complexes si l'usuari ho autoritza.

## Proves i auditoria

- `fib/tests/test_factories_brutalist.gd` valida els 48 GLB, materials, colors de vèrtex, escales i orígens, la biblioteca de materials, els orígens de construcció, `FactoryWear`, les variants aturades i el muntatge de les tres escenes.
- `fib/tests/test_factories.gd` continua comprovant escenes, estàndard visual, planta compartida, producció de cada tema, mapa, transicions i absència d'NPCs.
- `fib/tests/test_kit_performance.gd` i `fib/tests/audit_kit_performance.gd` (nous) validen i mesuren el pressupost de triangles i superfícies.
- `fib/tests/audit_floating_all.gd`: **0 malles flotants** a les 12 escenes.
- Validació Blender: **48/48** assets amb 0 n-gons, 0 arestes no-manifold, 0 cares degenerades i volum positiu.
- Suite completa: **1032 proves · 1032 correctes · 0 fallades** (es manté el parse error previ de `test_zfight_guard.gd` en carregar-lo).
