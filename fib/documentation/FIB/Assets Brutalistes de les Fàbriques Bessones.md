---
tags: [art, assets, fabriques, poligon, blender, brutalisme]
---

# Assets Brutalistes de les Fàbriques Bessones

Kit **Brutalista/Racionalista** dels interiors de les tres fàbriques del polígon industrial d'El Raso (**Conserves del Mar**, **Hierros del Mar** i **Textiles Ruiz**), fet a **Blender** per substituir tota la maquinària, el mobiliari i les peces procedurals antigues. Les tres naus comparteixen la mateixa planta (`FactoryLayout`) i el mateix llenguatge industrial austere: formigó vist amb juntes d'encofrat i forats de tirant, totxo, coberta en dent de serra amb encavallades d'acer, finestres altes, sòcols de pintura verda escrostonats, serveis exposats i maquinària d'acer pintat. La segona passada (2026-12-18) hi afegeix 10 models de desgast i trencats (48 GLB en total) i el mòdul `FactoryWear`. No s'ha fet servir **Tripo3D**: tot és geometria paramètrica de Blender i no calia gastar crèdits; queda reservat a peces orgàniques complexes només amb autorització explícita de l'usuari.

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

## Catàleg (`FB_*`, 48 assets)

| Àlies | GLB | Mides aprox. (Godot X × Y × Z, m) | Ús |
| --- | --- | --- | --- |
| `conveyor` | `FB_Conveyor` | 4,10 × 0,98 × 1,24 | Mòdul de cinta transportadora de 4 m amb bastidor verd, corretja, corrons, potes, motorreductor i parada d'emergència |
| `conveyor_stalled` | `FB_ConveyorStalled` | 4,26 × 1,04 × 1,88 | **Cinta aturada:** corretja estripada en tres trossos penjant i un a terra, corró desmuntat, tapa de motor caiguda, barana doblegada, cable solt, llaunes i etiquetes escampades |
| `can_tray` | `FB_CanTray` | 1,16 × 0,19 × 0,49 | Safata amb nou llaunes etiquetades per a la cinta |
| `can_tray_spilled` | `FB_CanTraySpilled` | 1,63 × 0,30 × 1,32 | **Safata bolcada:** safata girada, deu llaunes dretes/tombades/aixafades i etiquetes a terra |
| `labeler` | `FB_LabelerMachine` | 2,50 × 2,78 × 1,90 | Etiquetadora-enllaunadora amb panells, finestra, quadre amb pantalla i manòmetres, bobina, tremuja i balisa (finestra, nanses i potes esglaonades sense cares coplanars) |
| `labeler_stalled` | `FB_LabelerStalled` | 3,62 × 2,78 × 2,28 | **Etiquetadora aturada:** panell frontal obert amb cables, pantalla i pilots apagats, panell caigut a terra, bobina desmuntada, etiquetes, tapa de tremuja girada i ferramenta rovellada |
| `retort` | `FB_Retort` | 3,70 × 2,37 × 1,61 | Autoclau horitzontal sobre selles amb porta de brides, volant, canonades de vapor, vàlvules i manòmetres |
| `brine_tank` | `FB_BrineTank` | 2,33 × 2,57 × 2,57 | Dipòsit obert de salmorra amb pont agitador, motor, canonada, vàlvula, escala i plataforma groga |
| `fish_table` | `FB_FishTable` | 2,57 × 1,20 × 1,14 | Taula de neteja d'acer inoxidable amb prestatge, respatller, tallador, safata, ganivets i aixeta |
| `fish_crate` | `FB_FishCrate` | 0,76 × 0,31 × 0,52 | Caixa de peix blanca amb gel i tres peixos |
| `cold_shelf` | `FB_ColdShelf` | 3,35 × 2,41 × 0,67 | Prestatgeria galvanitzada de cambra freda amb caixes congelades i etiquetes |
| `compressor` | `FB_Compressor` | 1,90 × 1,52 × 0,97 | Grup compressor amb aletes, ventilador amb corona, motor, dipòsit, vàlvula i quadre amb pantalla |
| `cold_door` | `FB_ColdDoor` | 2,01 × 2,59 × 0,33 | Porta aïllant blanca amb finestreta rodona, xapa d'acer, frontisses, nansa de palanca i junta de goma |
| `loom` | `FB_Loom` | 2,00 × 2,52 × 1,65 | Teler industrial de fusta amb ordit, pinta, lliç, rotllo de tela, pedals i llançadora |
| `loom_broken` | `FB_LoomBroken` | 2,28 × 2,44 × 1,65 | Teler ensorrat amb biga caiguda i tela vermella a terra |
| `sewing_table` | `FB_SewingTable` | 2,20 × 1,52 × 0,92 | Taula de cosir amb màquina de columna, volant, agulla, bobines, tisores i calaixera |
| `spool_rack` | `FB_SpoolRack` | 2,72 × 2,51 × 0,66 | Prestatgeria amb bobines de roba de tres colors i cistelles de retalls |
| `spool_rack_tipped` | `FB_SpoolRackTipped` | 2,68 × 0,51 × 1,74 | **Prestatgeria de bobines tombada:** marc ajagut, taulells arrencats, muntants deformats, sis bobines escampades, teles tirades i cistella bolcada |
| `dye_vat_red` | `FB_DyeVatRed` | 2,42 × 2,02 × 2,52 | Cubeta de tint vermell amb pont, agitador, canonades, vàlvules, escala i plataforma groga |
| `dye_vat_blue` | `FB_DyeVatBlue` | 2,42 × 2,02 × 2,52 | Cubeta de tint blau (mateixa peça amb líquid blau) |
| `folding_table` | `FB_FoldingTable` | 2,60 × 1,00 × 1,20 | Taula de doblar roba amb piles de peces, tisores i rotllos de tela al prestatge |
| `cloth_trolley` | `FB_ClothTrolley` | 1,74 × 1,83 × 0,73 | Carro de rodes amb barra, penjadors i peces de tela llargues |
| `forge` | `FB_Forge` | 3,39 × 10,16 × 3,64 | Forja de totxo refractari amb boca encesa, graella, campana, xemeneia fins a coberta, portella i eines |
| `anvil` | `FB_Anvil` | 1,42 × 1,45 × 0,81 | Enclusa amb bigornia i martell sobre soc de roure amb cèrcols |
| `power_hammer` | `FB_PowerHammer` | 2,35 × 2,74 × 1,30 | Martell pilot amb bancada, bastidor, volant, motor, bloc de forja i quadre |
| `hydraulic_press` | `FB_HydraulicPress` | 2,90 × 3,31 × 1,90 | Premsa hidràulica de columnes amb cilindre cromat, platja calenta emissiva, mànegues i quadre amb manòmetres |
| `hydraulic_press_stalled` | `FB_HydraulicPressStalled` | 3,02 × 3,31 × 2,53 | **Premsa aturada:** platja apagada, pantalla i pilots foscos, mànegues desencaixades i penjant, brida trencada, oli a la bancada i bassal a terra, cable i ferramentes caigudes |
| `bar_rack` | `FB_BarRack` | 5,22 × 2,58 × 0,87 | Prestatgeria cantilever de barres i planxes (3 mòduls a la nau, 1 escalat al taller) |
| `bar_stack` | `FB_BarStack` | 5,20 × 0,44 × 0,74 | Feix de barres d'acer i rovell sobre dorments de fusta amb cintes |
| `overhead_crane` | `FB_OverheadCrane` | 28,84 × 6,67 × 1,00 | Pont grua amb biga groga, carro, polispast, ganxo, botonera i tirants fins a la coberta |
| `cut_saw` | `FB_CutSaw` | 2,32 × 1,98 × 1,14 | Serra de tall de cinta amb armari, taula, volants, fulla, carro, cargol de banc i quadre |
| `cut_saw_stalled` | `FB_CutSawStalled` | 3,20 × 2,07 × 2,13 | **Serra aturada:** porta oberta amb compartiment fosc, pantalla apagada, fulla partida en dos trossos i un a terra, cables, encenalls, retalls, caixa d'eines tombada |
| `grinder` | `FB_Grinder` | 1,04 × 1,36 × 0,54 | Mola de banc amb pedestal, motor, dues pedres, guàrdies, suports i polsador |
| `quench_tank` | `FB_QuenchTank` | 1,78 × 1,66 × 1,85 | Tanc de trempar rectangular amb oli, vores, vàlvula, ganxos i eines |
| `workbench` | `FB_Workbench` | 2,16 × 1,88 × 1,04 | Banc de treball d'acer amb calaixos, cargol de banc, panell d'eines i drap |
| `locker_row` | `FB_LockerRow` | 3,84 × 2,24 × 0,63 | Fila de quatre armaris metàl·lics amb respiradors, nanses, plaques, frontisses i capçal |
| `changing_bench` | `FB_ChangingBench` | 2,50 × 0,50 × 0,52 | Banc de vestidor de llistons de fusta i potes d'acer |
| `peg_rail` | `FB_PegRail` | 2,20 × 1,18 × 0,24 | Lleixa i penjador de paret amb ganxos, granota blava i drap |
| `wash_basin` | `FB_WashBasin` | 1,02 × 1,28 × 0,50 | Pica penjada amb aixetes, mirall, saboner, desguàs i frontal |
| `office_desk` | `FB_OfficeDesk` | 2,14 × 1,27 × 0,94 | Escriptori d'oficina amb calaixera, monitor CRT, teclat, papers, telèfon i llum articulat |
| `hanging_lamp` | `FB_HangingLamp` | 0,76 × 2,88 × 0,76 | Fanal industrial penjat amb pantalla esmaltada verda, bombeta càlida i gàbia (origen a sostre) |
| `linear_light` | `FB_LinearLight` | 1,60 × 0,17 × 0,21 | Llum lineal de sostre amb carcassa verda, difusor fred, reixa i suports (origen a sostre) |
| `pallet_crates` | `FB_PalletCrates` | 1,12 × 1,04 × 1,06 | Palet de fusta amb quatre caixes reforçades i cintes |
| `hand_truck` | `FB_HandTruck` | 0,69 × 1,50 × 0,70 | Carretó de dues rodes amb xapa, nanses, travessers i rodes de goma |
| `crate_open_cans` | `FB_CrateOpenCans` | 1,41 × 0,55 × 0,87 | Caixa de fusta oberta amb sis llaunes dins, una de tombada, una a terra, paper i etiquetes |
| `crate_open_parts` | `FB_CrateOpenParts` | 1,43 × 0,55 × 0,70 | Caixa oberta de peces: rodes dentades, tubs, planxes, drap i un cargol fora |
| `cardboard_collapsed` | `FB_CardboardCollapsed` | 1,56 × 0,46 × 1,17 | Cartró xafat i estripat amb solapes obertes, làmines, papers i una bola de paper |
| `scrap_pile` | `FB_ScrapPile` | 1,18 × 0,47 × 1,08 | Munt de ferralla amb planxes rovellades, tubs doblegats, rodes dentades, molles i cargols |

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
