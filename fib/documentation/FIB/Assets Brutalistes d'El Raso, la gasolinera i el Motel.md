---
tags: [art, assets, raso, gasolinera, motel, blender, brutalisme]
---

# Assets Brutalistes d'El Raso, la gasolinera i el Motel

Kit **Brutalista/Racionalista** fet a **Blender** per a l'exterior d'El Raso, la vella gasolinera (convertida en mercat) i el Motel (exterior i interior). Substitueix els antics volums de guix, totxo i teules, els daurats Art Deco del Motel i els packs PSX/retro d'El Raso. L'Art Deco queda reservat a la mansió; els edificis funcionals del poble són de formigó vist, totxo, acer pintat, cobertes planes i serveis exposats.

## Rutes, llicència i organització

- **Llicència:** els 59 models i l'script que els genera són obra pròpia del projecte; les textures PBR són CC0 d'AmbientCG (`fib/assets/materials/ambientcg/`). **No s'ha fet servir Tripo3D** (tot s'ha resolt amb geometria paramètrica a Blender i no calia gastar crèdits).
- **Models finals (GLB + `.import`):** `fib/assets/models/raso_brutalist/` — 59 fitxers amb prefix `RB_` (43 de la primera passada + 11 de la segona + 3 de contenidors i armari del Motel + bandera de l'Ajuntament + rètol Googie del Motel).
- **Font Blender i script:** `fib/assets/models/raso_brutalist_source/` (amb `.gdignore`):
  - `raso_brutalist_source.blend` — showroom amb els assets col·locats en graella.
  - `build_raso_assets.py` — constructor paramètric; reutilitza `mansion_builder_lib.py` (bisells dirigits, torns, barres, màscares de vèrtex i exportació GLB).
- **Carregador:** `fib/scripts/raso_assets.gd` (`RasoAssets.MODELS`, `path_for()` i `spawn()`), amb càrrega en caché, substitució de materials `MAT_*` i col·lisió automàtica opcional amb `PropCollision`.
- **Materials:** `fib/scripts/raso_material_library.gd` (`RasoMaterialLibrary`): 26 materials PBR nous amb `hero_pbr.gdshader` i 3 d'especials (`MAT_NeonRed`, `MAT_NeonCyan`, `MAT_LampWarm`); els compartits amb l'hospital i la mansió (`MAT_ConcreteRaw`, `MAT_ConcreteDark`, `MAT_Steel`, `MAT_Iron`, `MAT_Chrome`, `MAT_Rust`, `MAT_Plywood`, `MAT_Wood`, `MAT_Mattress`, `MAT_Linen`, `MAT_GlassWindow`, `MAT_GlassDirty`, `MAT_Glow`, etc.) es resolen amb `HeroMaterialLibrary`.
- **Exterior d'El Raso:** `fib/scripts/raso_world.gd` (església, ajuntament, cases, fàbriques, plaça, runes i mobiliari urbà), `fib/scripts/raso_wear.gd` (desgast i reparacions per edifici) i `fib/scripts/raso_gasolinera.gd` (gasolinera/mercat).
- **Motel:** `fib/scripts/motel_world.gd` (estructura de formigó), `fib/scripts/motel_builder.gd` (materials PBR), `fib/scripts/motel_props.gd` (recepció, passadís, portes, rètols i llums) i `fib/scripts/motel_room_props.gd` (sis habitacions i detalls d'en Jonatan).

## Convencions

- Escala real en metres; Blender Z amunt i **front a −Y → +Z a Godot**. Les peces de terra tenen l'origen a la base (`Y=0`); les de paret/sostre (`sconce`, `ceiling_lamp`, `key_board`, `painting`, `window`, `damp_patch`, `peel_paint_*`, `repair_*`, `motel_notice_board`) el tenen al punt de muntatge.
- Malla neta validada amb bmesh: 59/59 assets amb **0 n-gons, 0 arestes no-manifold, 0 cares degenerades i volum signat positiu**.
- **Sense z-fighting intern (2026-12-22):** `build_raso_assets.py` activa `L.RESOLVE_COPLANAR_DEFAULT = True`; abans d'exportar, `mansion_builder_lib.resolve_coplanar_faces()` separa les cares axis-aligned coplanars que es trepitgen entre materials diferents i reescala cada eix per conservar l'AABB original. Els 65 GLB de `raso_brutalist/` i les portes/banc/tapa HERO passen `test_raso_zfight.gd` amb 0 conflictes entre materials diferents.
- Color de vèrtex `COLOR_0`: **R** desgast d'arestes, **G** brutícia acumulada a la part baixa, **B** variació de to.
- Materials PBR nous: `MAT_BoardConcrete` (formigó amb encofrat), `MAT_BrickRaw` (totxo vell), `MAT_PaintOchre`, `MAT_PaintTeal`, `MAT_PaintRedFaded` (pintura industrial escrostonada), `MAT_SignWhite`, `MAT_AsphaltRoof`, `MAT_PoolTile`, `MAT_CarBlue`, `MAT_CarRust`, `MAT_Charcoal`, `MAT_CanvasTarp`, `MAT_MotelBlanket`, `MAT_MotelVinyl`, `MAT_MotelCarpet`, `MAT_MotelCurtain`, `MAT_DampStain`, `MAT_FreshConcrete`, `MAT_TownFlagRed`, `MAT_TownFlagYellow` (tela PBR envellida de la bandera), `MAT_MotelSignMaroon`, `MAT_MotelSignYellow`, `MAT_MotelSignCream`, `MAT_TrashBagBlack`, `MAT_TrashBagDusty`, `MAT_TrashBagGreen` (plàstic de bosses d'escombraries). Especials: `MAT_NeonRed`, `MAT_NeonCyan`, `MAT_LampWarm`.

## Catàleg

| Àlies | GLB | Mides aprox. (Godot X × Y × Z, m) | Ús |
| --- | --- | --- | --- |
| `church` | `RB_Church.glb` | 17,4 × 22,8 × 22,3 | Església de postguerra: nau arrebossada a dues aigües, contraforts, gelosia en creu amb vidre de colors, porxo i campanar de totxo amb campana |
| `town_hall` | `RB_TownHall.glb` | 22,5 × 21,4 × 23,2 | Ajuntament de 4 plantes de totxo: arcs de pedra, torre del rellotge, balcó sobre el porxo i torre d'escales amb gelosia de formigó |
| `town_hall_flag` | `RB_TownHallFlag.glb` | 3,9 × 2,3 × 0,02 | Bandera gran de l'Ajuntament (franges vermella-groga-vermella) amb vol esquinçat, forat i esquerda, tela subdividida i materials `MAT_TownFlagRed`/`MAT_TownFlagYellow`; oneja amb `sway_mode = 4` del shader `hero_pbr` |
| `house_2f` | `RB_HouseBlock2F.glb` | 10,2 × 10,0 × 11,7 | Habitatge racionalista de 2 plantes: marc de formigó, totxo, terrassa plana, balcó corregut amb porta practicable i barana d'acer que tanca el davant i les dues testeres, i brise-soleil **(ja no es veu a El Raso; el fan servir Ciudad Caos o el Camp dels Vàndals)** |
| `house_1f` | `RB_HouseBlock1F.glb` | 10,2 × 5,5 × 11,1 | Habitatge racionalista d'1 planta amb coberta plana, muret i dipòsit **(ja no es veu a El Raso; el fan servir Ciudad Caos o el Camp dels Vàndals)** |
| `factory` | `RB_FactoryHall.glb` | 30,4 × 14,4 × 21,8 | Nau industrial de totxo i formigó amb teulada en dent de serra, claraboies, moll de càrrega, oficines i banda de rètol **(ja no es veu a El Raso; el fan servir Ciudad Caos o el Camp dels Vàndals)** |
| `factory_ruined` | `RB_FactoryHallRuined.glb` | 30,4 × 14,4 × 21,8 | Variant amb una dent de serra esfondrada i blocs trencats **(ja no es veu a El Raso; el fan servir Ciudad Caos o el Camp dels Vàndals)** |
| `chimney` | `RB_Chimney.glb` | 3,9 × 18,9 × 3,9 | Xemeneia de totxo amb franges de formigó i balisa vermella **(ja no es veu a El Raso; el fan servir Ciudad Caos o el Camp dels Vàndals)** |
| `gas_canopy` | `RB_GasCanopy.glb` | 20,8 × 5,7 × 16,0 | Marquesina brutalista amb llosa de cassetons, quatre columnes, faixa vermella i lluminàries lineals **(ja no es veu a El Raso; el fan servir altres zones)** |
| `fuel_pump` | `RB_FuelPump.glb` | 1,35 × 2,1 × 0,95 | Sortidor racionalista amb illot, finestreta, comandaments, mànega i broquet **(ja no es veu a El Raso; el fan servir altres zones)** |
| `gas_shop` | `RB_GasShop.glb` | 12,9 × 5,3 × 10,3 | Botiga/taller de totxo i formigó amb aparador, persiana de servei, rètol pintat i climatitzadors **(ja no es veu a El Raso; el fan servir altres zones)** |
| `gas_totem` | `RB_GasTotem.glb` | 2,0 × 6,3 × 1,1 | Tòtem de preus de formigó i acer amb plafons pintats **(ja no es veu a El Raso; el fan servir altres zones)** |
| `motel_block` | `RB_MotelBlock.glb` | 25,0 × 12,4 × 22,9 | Motel de dues plantes arrebossat: arrambador verd, finestres fondes amb persiana, galeria amb ràfec i pilars prims, barana de barrots (obertura a l'escala sud), portal de recepció, coberta amb dipòsit i antena |
| `hospital_tower` | `RB_HospitalTower.glb` | 8,8 × 21,0 × 10,4 | Torre d'escales de l'hospital: gresite verd, pilars de formigó, lluernari i creu |
| `hospital_porch` | `RB_HospitalPorch.glb` | 16,0 × 4,9 × 5,2 | Marquesina arrodonida, quatre pilars i vidriera d'entrada |
| `hospital_sign` | `RB_HospitalSign.glb` | 26,1 × 2,8 × 0,8 | Faixa amb lletres corpòries HOSPITAL GENERAL i creu |
| `hospital_hood` | `RB_HospitalHood.glb` | 6,1 × 2,8 × 0,9 | Visera, galtes i ampit per a una finestra de cinta |
| `motel_sign` | `RB_MotelSign.glb` | 10,3 × 7,9 × 1,6 | Rètol Googie retro del Motel: marquesina marró amb lletres crema MOTEL a les dues cares, doble fletxa groga (boomerang superior i fletxa inferior), marc amb neó vermell, bombetes càlides i torre d'acer de quatre potes amb creus |
| `empty_pool` | `RB_EmptyPool.glb` | 12,6 × 1,3 × 10,4 | Piscina buida de formigó amb rajola blava, escala de gat i trampolí |
| `fountain` | `RB_PlazaFountain.glb` | 9,2 × 4,5 × 9,2 | Font seca brutalista amb brocal, tassa, monòlit, canonades i bancs |
| `welcome_sign` | `RB_WelcomeSign.glb` | 10,1 × 4,7 × 0,9 | Rètol de benvinguda amb dos pals de formigó, tirants d'acer i tauler |
| `street_lamp` | `RB_StreetLamp.glb` | 1,8 × 5,7 × 0,6 | Fanal racionalista de formigó amb braç volat i lluminària |
| `power_pole` | `RB_PowerPole.glb` | 2,7 × 8,2 × 0,5 | Pal de formigó amb creuetes, aïlladors i transformador |
| `bench` | `RB_Bench.glb` | 1,9 × 1,0 × 0,7 | Banc de formigó i fustes de fusta |
| `bus_stop` | `RB_BusStop.glb` | 4,5 × 2,9 × 2,0 | Marquesina d'autobús amb mur de formigó, vidre, banc i panell de parada |
| `dumpster` | `RB_Dumpster.glb` | 2,1 × 1,7 × 1,5 | Contenidor industrial d'acer pintat amb rodes **(ja no es veu a El Raso; el fan servir altres zones)** |
| `car` | `RB_CarSedan.glb` | 2,0 × 1,5 × 4,4 | Berlina abandonada amb passos de roda oberts, arcs pintats i rodes separades de la carrosseria; maleter (zona de botí) |
| `car_wreck` | `RB_CarWreck.glb` | 1,8 × 1,6 × 4,4 | Berlina sinistrada i rovellada amb capó mig obert, mateixos passos de roda i arcs que el sedan |
| `dead_tree` | `RB_DeadTree.glb` | 4,2 × 5,2 × 3,6 | Arbre mort amb branques retorçades |
| `barrel` | `RB_Barrel.glb` | 0,7 × 1,0 × 0,6 | Barril metàl·lic amb nervis i rovell **(ja no es veu a El Raso; el fan servir altres zones)** |
| `crate` | `RB_Crate.glb` | 0,95 × 0,66 × 0,74 | Caixa de subministraments de fusta i acer **(ja no es veu a El Raso; el fan servir altres zones)** |
| `container` | `RB_Container.glb` | 6,0 × 2,6 × 2,5 | Contenidor marítim amb nervis, portes i marques **(ja no es veu a El Raso; el fan servir altres zones)** |
| `rubble` | `RB_RubblePile.glb` | 2,8 × 1,5 × 2,3 | Pila de runa de formigó, totxo i ferralla en tres cursos encaixats, amb la base plana a terra i la ferralla ancorada dins els blocs |
| `market_stall` | `RB_MarketStall.glb` | 2,6 × 2,4 × 2,1 | Parada de mercat amb estructura d'acer, lona, taula i gèneres **(ja no es veu a El Raso; el fan servir altres zones)** |
| `motel_desk` | `RB_MotelReceptionDesk.glb` | 5,3 × 2,0 × 1,3 | Taulell de recepció de formigó, lamel·les de fusta i mampara de vidre amb finestreta |
| `key_board` | `RB_MotelKeyBoard.glb` | 4,7 × 1,5 × 0,2 | Tauler de claus de paret (origen al centre) |
| `sofa` | `RB_MotelSofa.glb` | 2,7 × 1,2 × 1,0 | Sofà racionalista d'acer i vinil |
| `armchair` | `RB_MotelArmchair.glb` | 1,1 × 1,1 × 0,9 | Butaca d'acer i vinil |
| `coffee_table` | `RB_MotelCoffeeTable.glb` | 1,6 × 0,6 × 0,8 | Taula de centre baixa amb prestatge i objectes |
| `luggage_cart` | `RB_MotelLuggageCart.glb` | 1,1 × 2,0 × 0,8 | Carro de maletes amb maleta i estoig |
| `ice_machine` | `RB_MotelIceMachine.glb` | 1,2 × 1,9 × 1,2 | Màquina de gel amb reixetes, panell i pantalla |
| `plant` | `RB_MotelPlant.glb` | 2,1 × 3,1 × 1,9 | Test de formigó amb planta geomètrica (es col·loca a 0,72×) |
| `bed` | `RB_MotelBed.glb` | 1,8 × 1,1 × 2,2 | Llit doble d'acer amb capçal encoixinat, matalàs, llençols, cobertor i coixí |
| `nightstand` | `RB_MotelNightstand.glb` | 0,62 × 1,44 × 0,63 | Tauleta de nit amb calaixos i llum de taula incorporada |
| `desk` | `RB_MotelDesk.glb` | 1,9 × 1,2 × 1,4 | Escriptori d'acer i fusta amb calaixos, llum, papers i cadira de vinil |
| `window` | `RB_MotelWindow.glb` | 2,8 × 2,0 × 0,4 | Finestra de cinta amb marc de formigó, perfils d'acer, vidre fosc i cortines (origen al centre) |
| `painting` | `RB_MotelPainting.glb` | 1,2 × 0,9 × 0,1 | Quadre abstracte amb marc (origen al centre) |
| `ceiling_lamp` | `RB_MotelCeilingLamp.glb` | 0,5 × 0,9 × 0,5 | Llum penjant de sostre (origen a dalt) |
| `sconce` | `RB_MotelWallSconce.glb` | 0,3 × 0,5 × 0,5 | Aplic de paret amb carcassa d'acer i llum càlid (origen al punt de muntatge) |
| `damp_patch` | `RB_DampPatch.glb` | 2,2 × 2,4 × 0,05 | Taca d'humitat irregular amb vores de sal nitrat i regalims d'òxid (origen al centre de paret) |
| `peel_paint_teal` | `RB_PeelPaintTeal.glb` | 2,2 × 1,5 × 0,05 | Pintura teal escrostonada que deixa veure el formigó |
| `peel_paint_ochre` | `RB_PeelPaintOchre.glb` | 2,2 × 1,5 × 0,05 | Pintura ocra escrostonada que deixa veure el formigó |
| `repair_plate` | `RB_RepairPlate.glb` | 1,6 × 1,1 × 0,1 | Placa d'acer clavada amb cargols, soldadura i reforços |
| `repair_mortar` | `RB_RepairMortar.glb` | 2,2 × 1,5 × 0,1 | Pegat de formigó fresc amb ferralla, humitat i tauló d'encofrat |
| `market_shelf` | `RB_MarketShelf.glb` | 2,0 × 2,1 × 0,55 | Prestatgeria de mercat amb llaunes, ampolles, capses i sacs **(ja no es veu a El Raso; el fan servir altres zones)** |
| `produce_crate` | `RB_ProduceCrate.glb` | 0,85 × 0,6 × 0,6 | Caixa de fruita i verdura amb col-i-flors, tomàquets i carbasses **(ja no es veu a El Raso; el fan servir altres zones)** |
| `motel_luggage_rack` | `RB_MotelLuggageRack.glb` | 0,9 × 0,75 × 0,55 | Cavallet de maletes plegable d'acer i corretges amb bossa |
| `motel_radiator` | `RB_MotelRadiator.glb` | 1,8 × 0,8 × 0,25 | Radiador de ferro colat amb vàlvula vermella i canonades |
| `motel_tv` | `RB_MotelTV.glb` | 0,9 × 1,3 × 0,55 | Televisor de tub sobre taula baixa d'acer amb antena i papers |
| `motel_notice_board` | `RB_MotelNoticeBoard.glb` | 1,25 × 0,85 × 0,11 | Tauló d'anuncis de paret amb papers i xinxetes (origen al centre) |
| `motel_wardrobe` | `RB_MotelWardrobe.glb` | 1,20 × 1,92 × 0,67 | Armari d'habitació de motel: estructura d'acer, portes de fusta amb reixeta, mirall brut, nanses cromades i rovell (saquejable via `LootPropCatalog`) |
| `trash_bin` | `RB_TrashBin.glb` | 0,70 × 0,94 × 0,68 | Paperera de carrer metàl·lica teal amb costelles, aro d'acer, bossa fosca, rovell i rètol (saquejable) |
| `trash_bag` | `RB_TrashBag.glb` | 1,05 × 0,76 × 0,66 | Tres bosses d'escombraries lligades i arrugades (negra gran, verda fosca mitjana i grisa ajaguda a terra) amb faldilla, nus, orelles de plàstic, una llauna aixafada i un paper estripat; 14.016 tris (saquejable) |

## Exterior d'El Raso (`raso_world.gd`)

- **Església:** `RB_Church` amb nau arrebossada a dues aigües, teulada de teula, contraforts, vidrieres laterals, gelosia de formigó en creu, porxo en voladís i campanar oest de 19 m amb la cambra de la campana oberta. Es mantenen `PortaEsglesia`, l'arribada `esglesia_from_raso` i el mapa.
- **Ajuntament:** `RB_TownHall`, quatre plantes de totxo amb trencaaigües i arcs de pedra. El rellotge (agulles), la bandera i la porta es munten a Godot.
- **Cases:** sis tipus `RB_Casa*` i la seva versió emmirallada, muntats per `RasoHouses`.
- **Fàbriques:** `RB_FactoryCannery`, `RB_FactoryFoundry` i `RB_FactoryMill` girades 180°, amb la xemeneia `RB_FactoryStack` i el moll de càrrega de formigó.
- **Plaça Major:** esplanada de lloses, rotonda de llambordins, `RB_FountainStone`, bancs `RB_BenchIron`, arbres morts `RB_DeadTreeOak`/`RB_DeadTreeOlive`, rètol de formigó i la brossa/botí de `PlazaLootDresser` (que continua fent servir `_build_car`; les papereres, contenidors i bosses són `RB_TrashBin`, `RB_DumpsterSteel` i `RB_TrashBag` saquejables via `LootPropCatalog`, i els maleters són invisibles dins dels cotxes de Blender).
- **Mobiliari i runes:** fanals, pals elèctrics, cotxes, contenidors, parada d'autobús, barrils, caixes, contenidors marítims, runa i arbres morts surten de `RasoAssets`; el rètol de benvinguda és `RB_WelcomeSign` (es conserven `WELCOME_SIGN_*` i el text `-WELCOME_SIGN_SIZE.z * 0.5 - 0.06`). Els cotxes i les peces de terra s'inclinen amb la normal del terreny o s'hi enfonsen, i la brossa de la plaça no coincideix amb cap cotxe.
- **Fora els packs:** `raso.tscn` ja no porta `PackPropDresser` i `PackPropTables.for_zone(&"raso")` retorna buit.
- **Desgast:** va modelat a cada edifici. `RasoWear` i els seus pegats es van esborrar el 2026-12-30.

## Gasolinera / Mercat (`raso_gasolinera.gd`)

- `RasoGasolinera.build()` construeix l'antic pati de servei: esplanada de formigó amb juntes i drenatges, illots dels sortidors (la cara superior a Y = 0,23 queda 1 cm per sota del pedestal propi d'`RB_PumpSixties` a Y = 0,24 per evitar z-fighting), `RB_ServiceCanopy` (amb col·lisions a les quatre columnes), dos `RB_PumpSixties` encarats al carrer, `RB_PriceTotem` a l'entrada, `RB_ServiceShop` girat cap al nord amb rètols `MERCADO` i `ANTIGUA GASOLINERA`, tres `RB_StallCanvas` (amb `RB_StallFolded` fora d'horari), caixes, barrils, cotxe i runa.
- **Gènere del mercat (2026-12-30):** `furniture_source/furn_stalls.py` fa la parada de verdura `RB_StallCanvas`, la parada de vell `RB_StallGoods`, la prestatgeria `RB_ShelfGoods`, les caixes `RB_CrateProduce` i les garlandes `RB_StringLights`. El banc `HE_CraftingBench` surt de `furn_market.py`.
- **Segona passada — decoració del mercat:** dues `RB_ShelfGoods` contra la façana de la botiga (a banda i banda de la porta, sense tapar-la) i quatre `RB_CrateProduce` repartides entre les parades i l'entrada.
- El banc de fabricació funcional (`CraftingBench`, node `BancFabricacio` a `(48, 0, 33)`) i la botiga de Joaquín es mantenen exactament igual.

## Motel exterior i interior

> L'interior es va refer el 2026-12-30: recepció de terratzo a quadres amb arrambador de fusta i una paret de taulons darrere el taulell, passadissos amb moqueta de dibuix i bigues de fusta, i habitacions amb paper pintat (tres dibuixos: cercles, ratlles i fulles), una paret de taulons i moqueta del to de cada habitació. Les línies de sota valen per a la distribució; on parlen de formigó o acer, mana aquesta nota.

- **Estructura:** `RB_MotelInsideA` (planta baixa i escala) i `RB_MotelInsideB` (planta alta), de `raso_brutalist_source/pilot_motel_inside.py`. Papers pintats i moqueta: obra pròpia, `furniture_source/paint_motel.py`.
- **Mobiliari:** 24 peces de `furniture_source/furn_motel.py`. Noves: `RB_MotelPaintingB`, `RB_MotelFloorLamp`, `RB_MotelMattress` i `RB_MotelMessTable`.

- **Exterior (`_build_motel`):** `RB_MotelBlock` girat −90° perquè la façana amb passadís volat miri a l'oest; portal d'entrada de recepció amb rètol `RECEPCIÓN` i porta funcional (`motel_entry_from_raso`) i **una sola porta més a la planta alta** (costat sud del balcó, `motel_upper_from_raso`), totes dues avançades per davant del portal/marc (no encastades); la resta de portes decoratives s'han eliminat del GLB `RB_MotelBlock` perquè l'exterior coincideixi amb l'interior (a baix només el portal de recepció; a dalt només la porta del balcó, la resta finestres). Escala exterior sud amb **graons massissos fins al terra** (node `EscalaExterior`) i barana d'acer `BaranesEscala` a les dues bandes (travessers paral·lels als graons i pals encastats dins cada segon graó i dins el replà, fora del voladís del balcó) i replà de formigó que enllaça el graó més alt amb la llosa del balcó dins el buit entre tots dos; la llosa, la barana oest, el tester nord i els dos brancals del tester sud (deixant lliure el buit de l'escala) tenen col·lisió. Rètol Googie MOTEL `RB_MotelSign` (hero de Blender a la coberta, desplaçat cap a la façana oest a X = cx − 7 i amb el pla perpendicular a la façana, 10,3 × 7,9 m: marquesina marró amb MOTEL a les dues cares, fletxes grogues, bombetes i torre d'acer amb creus), `RB_EmptyPool` a (45, 22) amb **tanca de formigó i acer amb col·lisió contínua i porta oberta a l'oest** (node `TancaPiscina` + `PortaPiscinaOberta`), cotxe i runa. Es mantenen totes les constants `MOTEL_*` i el mapa.
- **Interior (`motel_world.gd`):** planta baixa (X −18..15, Z −14..14, recepció, passadís central i habitacions 1–6) amb solera de formigó fosc, forjat de formigó amb el buit de l'escala al racó nord-oest, bigues de formigó vist (la de X = −14 partida al voltant del buit), juntes/regles d'acer partides a les portes (es conserva `segments_outside` i `_add_trim_run_x(z, 0.95...`), conducte, safata de cables i canonada exposats al passadís, faixa industrial vermella esbotzada (partida a les portes) i pilars de formigó.
- **Planta alta (`motel_upper_floor.gd`):** segona planta a Y = 4,4 (3,6 m lliures, sostre a 8,0), replà sobre la recepció, passadís alt i habitacions 7–12 amb la mateixa empremta i particions; escala interior de 14 graons massissos `EscalaPlantaAlta` darrere la recepció, paret sud i barana del buit, bigues/serveis exposats, regles d'acer i faixa vermella partides a les portes i cinc finestres interiors `RB_MotelWindow` més la porta del balcó a la paret oest, coherents amb les finestres de la façana exterior. La recepció de baix també rep sis finestres interiors a la paret oest.
- **Recepció, replà i passadissos (`motel_props.gd`):** `motel_desk`, `key_board`, `sofa`, dues `armchair`, `coffee_table`, `plant` (0,72×), `luggage_cart`, `motel_tv`, `ice_machine`, dos `motel_notice_board` al passadís, llums penjants `ceiling_lamp` i aplics `sconce`, neó vermell sobre el taulell; la màquina expenedora i el carro de neteja reutilitzen `BH_VendingMachine` i `BH_CleaningCart` de l'hospital. El replà alt reutilitza `armchair`, `motel_tv`, `plant`, `motel_notice_board`, `sconce` i `ceiling_lamp`. Es conserven les portes (habitacions 1–6 a baix, 7–12 a dalt, i `PortaBalcoPlantaAlta`), `lock_flag = &"motel_encarrec_acceptat"`, els rètols en castellà `RECEPCIÓN`, `HABITACIÓN 1..12`, `PLANTA ALTA` i `NO MOLESTAR`.
- **Habitacions (`motel_room_props.gd`):** `bed`, `nightstand` (amb llum i parpelleig a l'habitació 3), `window` girada segons el costat perquè les cortines mirin endins (a la planta alta centrada a 6,35 m, alineada amb la fila alta de la façana i allunyada del radiador), `motel_radiator` sota la finestra (sense tocar-ne el marc), `painting`, `desk`; segons la variant, `motel_luggage_rack` (habitacions 1, 2, 3, 4 i 5) i `motel_tv` (habitacions 1, 3 i 5); es mantenen els armaris de botí `RB_MotelWardrobe` (saquejables via `LootPropCatalog`), les habitacions trencada/desordenada i tots els detalls narratius de l'habitació d'en Jonatan (`HabitacioJonatanDetalls`). Les funcions accepten `base_y` i `upper` perquè les dotze habitacions comparteixin el mateix constructor.
- **Materials (`motel_builder.gd`):** paleta PBR amb formigó vist, formigó d'encofrat, acer, ferro, fusta, catifes i vinil del kit; fora els daurats Art Deco (`make_gold`).

## Rendiment (revisió dels 54 GLB)

- **Mesures** (54 assets instanciats una vegada): **104.544 triangles**, **353 superfícies** (cada superfície és un draw call d'una mateixa `MeshInstance3D` multi-superfície) i **42 materials únics**.
- **Assets més pesats:** `RB_TownHall` (11.212 tris, 10 superfícies), `RB_MotelBlock` (14.992 tris, 16 superfícies), `RB_FactoryHall` / `RB_FactoryHallRuined` (5.940 tris, 10 superfícies), `RB_Church` (14.328 tris, 15 superfícies), `RB_HospitalTower` (5.148 tris, 8 superfícies) i `RB_MarketShelf` (3.424 tris, 9 superfícies).
- **Batching i ombres:** cada GLB és una `MeshInstance3D` amb diverses superfícies, de manera que `StaticBatcher` no la fusiona (igual que la resta de kits hero); la política d'ombres de `StaticBatcher` s'aplica als hero i les superposicions de `RasoWear` porten `cast_shadow = OFF` explícitament.
- **Pressupost automatitzat:** `test_raso_assets_performance_budget` comprova ≤ 15.000 tris i ≤ 18 superfícies per asset, ≤ 160.000 tris i ≤ 420 superfícies per al conjunt i que cada GLB sigui una sola `MeshInstance3D`.

## Pendent

- Segona passada de detall fi: variants addicionals de decoració per habitació del Motel, marxandatge i cartells propis del mercat, i valorar LODs o versions reduïdes per als edificis més pesats (`RB_TownHall`, `RB_MotelBlock`) si el rendiment en GPU ho demana. Els assets orgànics complexos només es faran amb Tripo3D si l'usuari ho autoritza explícitament.

## Peces noves de la fase 4

Van començar a la zona pilot (plaça i Carrer Major) i des del 2026-12-30 són a tot El Raso.

Peces pròpies, fetes per codi amb `raso_brutalist_source/build_raso_pilot.py` (`blender --background --python build_raso_pilot.py -- NOM`). Sense assets externs.

| Peça | Àlies | Triangles |
|---|---|---|
| `RB_CarSaloon` | `car_saloon` | 14.940 |
| `RB_CarSaloonWreck` | `car_saloon_wreck` | 12.680 |
| `RB_RubbleChunks` | `rubble_chunks` | 7.782 |
| `RB_FountainStone` | `fountain_stone` | 11.394 |
| `RB_RuinWall` | `ruin_wall` | 10.764 |
| `RB_DeadTreeOak` | `dead_tree_oak` | 6.342 |
| `RB_DeadTreeOlive` | `dead_tree_olive` | 5.696 |
| `RB_PowerPoleWood` | `power_pole_wood` | 3.752 |
| `RB_BusShelter` | `bus_shelter` | 5.128 |
| `RB_BenchIron` | `bench_iron` | 5.124 |
| `RB_FacadeAircon` | `facade_aircon` | 3.948 |
| `RB_LampColumn` | `lamp_column` | 1.918 |
| `RB_FacadeDownpipe` | `facade_downpipe` | 1.376 |
| `RB_FacadeShutter` | `facade_shutter` | 724 |
| `RB_ManholeFrame` | `manhole_frame` | 672 |

### Mercat i contenidors

Generats amb `pilot_market.py` i `pilot_yard.py`. Obra pròpia, sense assets externs.

| Peça | Àlies | Triangles | MB |
|---|---|---|---|
| `RB_ServiceCanopy` | `service_canopy` | 5.388 | 0,3 |
| `RB_ServiceShop` | `service_shop` | 4.212 | 0,3 |
| `RB_PriceTotem` | `price_totem` | 5.412 | 0,4 |
| `RB_PumpSixties` | `pump_sixties` | 2.076 | 0,2 |
| `RB_StallCanvas` | `stall_canvas` | 12.180 | 0,6 |
| `RB_StallFolded` | `stall_folded` | 1.244 | 0,1 |
| `RB_ShelfGoods` | `shelf_goods` | 6.004 | 0,3 |
| `RB_CrateProduce` | `crate_produce` | 6.496 | 0,3 |
| `RB_DumpsterSteel` | `dumpster_steel` | 2.432 | 0,2 |
| `RB_DrumSteel` | `drum_steel` | 1.264 | 0,0 |
| `RB_CrateSlats` | `crate_slats` | 1.204 | 0,1 |
| `RB_ContainerBox` | `container_box` | 4.224 | 0,3 |

El color dels contenidors i bidons (`MAT_YardPaint`) el posa `RasoPilotZone.paint_yard()` segons el lloc.

`RasoPilotZone.REPLACEMENTS` diu quin model vell substitueix cada un. Els arbres els tria `dead_tree_for()` segons el lloc i les tàpies les munta `build_ruin_wall()`. El color de cada paret surt de `HOUSE_WALLS` i `FACTORY_WALL`. Els models vells es conserven perquè els fan servir Ciudad Caos i el Camp dels Vàndals.

## Cases, fàbriques i portes: com es generen

Tots són fets per codi amb Blender (obra pròpia, sense models de tercers; textures CC0 ja incloses al projecte). Es generen amb `build_raso_pilot.py` i surten a `fib/assets/models/raso_brutalist/`.

| Model | Triangles | MB | Què és |
|---|---|---|---|
| `RB_CasaBalco` | 10.812 | 0,7 | Dues plantes amb balcó, cos baix amb terrat i pati |
| `RB_CasaParra` | 10.442 | 0,6 | Una planta, teulada desigual, parra i banc |
| `RB_CasaPorxo` | 12.820 | 0,8 | Tester al carrer i porxo d'arcs amb terrassa |
| `RB_CasaPati` | 13.032 | 0,9 | Pati tancat i miranda al darrere |
| `RB_CasaRuinaBaixa` | 9.988 | 0,6 | Una planta amb mitja teulada ensorrada |
| `RB_CasaRuinaAlta` | 11.996 | 0,8 | Dues plantes amb la cantonada caiguda |
| `RB_FactoryCannery` | 13.084 | 0,9 | Conserves: dents de serra |
| `RB_FactoryFoundry` | 12.644 | 0,9 | Hierros: nau amb llanterna |
| `RB_FactoryMill` | 18.966 | 1,2 | Textiles: mig ensorrada |
| `RB_FactoryStack` | 2.448 | 0,1 | Xemeneia rodona |
| `RB_TownHall` | 23.130 | 1,6 | Ajuntament |
| `RB_DoorPanelled` | 2.412 | 0,2 | Porta de casa amb quarterons |
| `RB_DoorPlank` | 3.280 | 0,2 | Porta de taulons de les cases tancades |
| `RB_DoorBoards` | 604 | 0,0 | Taulons clavats al davant |
| `RB_DoorTall` | 4.956 | 0,4 | Ajuntament i motel |
| `RB_DoorChurch` | 5.324 | 0,3 | Església |
| `RB_DoorClinic` | 4.056 | 0,3 | Hospital |
| `RB_DoorSteel` | 4.408 | 0,3 | Fàbriques |

- **Generadors** (`raso_brutalist_source/`): `pilot_houses.py`, `pilot_roof.py` (teules, carener, careners laterals i xemeneies), `pilot_factories.py`, `pilot_town_hall.py` i `pilot_doors.py`.
- **Colors:** el totxo `MAT_BrickRaw` i la fusteria `MAT_HouseJoinery` de cada casa es canvien a Godot; a les portes, `MAT_DoorPaint`.
- **Si es mou un volum o una finestra** d'una casa, cal canviar també `LAYOUTS` a `raso_houses.gd` (ho comprova `test_raso_houses.gd`).
- **Pressupost:** 15.000 triangles per model; l'Ajuntament i la fàbrica ensorrada, fins a 24.000.

## Edificis grans: com es generen

L'església, el motel i les peces de l'hospital surten de `pilot_buildings.py` i `pilot_hospital.py`, amb els ajudants de `pilot_facade.py` (murs amb forats reals, finestres, persianes i baranes). Tot és fet per codi, sense fitxers externs:

```powershell
blender --background --python assets/models/raso_brutalist_source/build_raso_pilot.py -- RB_Church RB_MotelBlock
```
