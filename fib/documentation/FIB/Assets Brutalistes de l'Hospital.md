---
tags: [art, assets, hospital, blender, brutalisme]
---

# Assets Brutalistes de l'Hospital

> [!important] Equipament refet el 2026-12-30
> Tots els models menys `BH_StripWindow` surten ara de `fib/assets/models/furniture_source/` (vegeu-ne el `README.md`) i fan servir els materials `MAT_Fn*` de `FurnitureMaterialLibrary`. Les descripcions del catàleg són de la versió anterior; àlies i usos es mantenen. El llit fa ara 1,02 × 1,14 × 2,22 m. El kit sencer té 248.106 triangles.
>
> Àlies nous: `nurse_station` (post d'infermeria, 2,84 × 1,38 × 0,93), `wall_tv` (televisor de paret, 1,02 × 0,80 × 0,52), `water_dispenser` (font d'aigua, 0,34 × 1,33 × 0,42), `stool` (tamboret, 0,52 × 0,61 × 0,54), `wall_oxygen` (presa d'oxigen, 0,46 × 0,36 × 0,13) i `radiator` (radiador, 2,95 × 0,82 × 0,13).

Kit **Brutalista/Racionalista** de l'Hospital Central, fet a Blender per substituir tots els packs PSX/retro i l'antic vocabulari Art Deco daurat de l'hospital. Inclou la segona passada de detall i desgast (humitats, formigó escrostonat, sales densificades i façanes nord/est). L'Art Deco queda reservat a les zones on vivien les elits; les zones populars (i la immensa majoria del joc, incloent El Raso) són **Brutalistes, Racionalistes o Austeres**: formigó vist, geometria funcional, construcció ràpida i barata, sense ornament.

## Rutes, llicència i organització

- **Llicència:** els 32 models i els scripts que els generen són obra pròpia del projecte; les textures PBR són CC0 d'AmbientCG (`fib/assets/materials/ambientcg/`). No s'ha fet servir Tripo3D.
- **Models finals (GLB + `.import`):** `fib/assets/models/hospital_brutalist/` — 41 fitxers, ~11 MB.
- **Font Blender i script:** `fib/assets/models/hospital_brutalist_source/` (amb `.gdignore`):
  - `hospital_brutalist_source.blend` — showroom amb els assets.
  - `build_hospital_assets.py` — constructor paramètric; reutilitza `mansion_builder_lib.py` (bisells dirigits, torns, barres, màscares de vèrtex, exportació GLB i validació).
- **Carregador:** `fib/scripts/mansion_assets.gd` (`MansionAssets.HOSPITAL_MODELS` i `spawn_hospital()`).
- **Materials:** `fib/scripts/hero_material_library.gd` + `fib/shaders/hero_pbr.gdshader` (materials `MAT_*` nous) i `fib/scripts/pbr_material_library.gd` (`concrete`, `concrete_dark`, `paint_white`, `paint_green`, `plywood`, `rust` per a l'arquitectura procedural).
- **Interior:** `fib/scripts/hospital_shell.gd` (arquitectura, finestres, senyalització i llums), `fib/scripts/hospital_finishes.gd` (des del 2026-12-30: pintura dels murs, sòcol de rajola, terratzo i vinil, cel ras de plaques i cortines amb plecs) i `fib/scripts/hospital_props.gd` (mobiliari i equipament); `fib/scripts/game_world.gd` els orquestra. Les portes són `RB_DoorClinic`.
- **Exterior:** `_build_hospital_general()` i `_build_hospital_parking_wall()` dins `fib/scripts/raso_world.gd` (El Raso) i el mòdul `fib/scripts/hospital_exterior.gd` (`HospitalExterior.build_north_east()`) per a les façanes nord/est, el moll de càrrega i l'equip de coberta.
- **Fusionat:** `fib/scripts/static_batcher.gd` ara separa les malles multi-superfície (GLB hero) per material quan totes les superfícies són opaques.

## Convencions

- Escala real en metres; Blender Z amunt i **front a −Y → +Z a Godot**.
- Origen a la base (`Y=0`) per a peces de terra; el focus quirúrgic té l'origen al sostre i baixa ~3 m; `BH_StripWindow` té l'origen al centre per encastar-se a la façana.
- Malla neta: només quads i triangles, sense n-gons, sense arestes no-manifold, sense cares degenerades, volum signat positiu. Color de vèrtex `COLOR_0`: **R** desgast d'arestes, **G** brutícia, **B** variació de to.
- Materials hero: `MAT_ConcreteRaw`, `MAT_ConcreteDark`, `MAT_HospitalWhite` (pintura institucional escrostonada), `MAT_HospitalGreen`, `MAT_LaminateTeal` (fibra de vidre/plàstic motllurat), `MAT_EnamelWhite` (xapa esmaltada amb bonys i rovell als cantos), `MAT_Chrome`, `MAT_Rust`, `MAT_Steel`, `MAT_Iron`, `MAT_Plywood`, `MAT_Mattress`, `MAT_Curtain`, `MAT_Paper`, `MAT_Blood`, `MAT_ConcreteWet`, `MAT_ConcreteSpalled`, `MAT_ScreenFabric`, `MAT_YellowPaint`, `MAT_StainedSteel`; especials `MAT_GlassWindow`, `MAT_ScreenGreen`, `MAT_RedLight`, `MAT_ColdLight`.

## Catàleg

| Àlies | GLB | Mides aprox. (Godot X × Y × Z, m) | Ús |
| --- | --- | --- | --- |
| `bed` | `BH_HospitalBed.glb` | 1,54 × 1,17 × 2,14 | Llit articulat d'acer i xapa esmaltada amb baranes, matalàs, manta i manovella |
| `iv` | `BH_IVStand.glb` | 0,56 × 1,98 × 0,61 | Peu de sèrum cromat amb base de cinc rodes, bossa i bomba d'infusió |
| `cabinet` | `BH_BedsideCabinet.glb` | 0,48 × 0,96 × 0,47 | Tauleta de nit d'esmalt blanc amb calaix, porta, rovell i objectes |
| `monitor` | `BH_FloorMonitor.glb` | 0,53 × 1,50 × 0,56 | Monitor de constants sobre pal i base de rodes |
| `stretcher` | `BH_Stretcher.glb` | 0,78 × 0,99 × 2,12 | Llitera amb rodes, baranes, corretges i bombona d'oxigen a sota |
| `wheelchair` | `BH_Wheelchair.glb` | 0,77 × 1,07 × 1,04 | Cadira de rodes cromada amb rodes grans, llantes i seient de lona |
| `med_cart` | `BH_MedCart.glb` | 0,99 × 1,10 × 0,58 | Carro de medicació de quatre calaixos amb medicaments |
| `cleaning_cart` | `BH_CleaningCart.glb` | 0,76 × 1,27 × 0,50 | Carro de neteja amb cubell, fregona i ampolles |
| `reception` | `BH_ReceptionCounter.glb` | 5,80 × 1,66 × 1,05 | Taulell de recepció de formigó i laminat amb mampara de vidre brut i monitors |
| `bench` | `BH_WaitingBench.glb` | 2,34 × 1,06 × 0,59 | Banc de quatre places amb seients de fibra de vidre i estructura d'acer |
| `office_chair` | `BH_OfficeChair.glb` | 0,58 × 0,99 × 0,55 | Cadira giratòria d'oficina amb base de cinc rodes |
| `file_cabinet` | `BH_FilingCabinet.glb` | 0,63 × 1,39 × 0,77 | Arxivador metàl·lic de quatre calaixos amb un calaix mig obert |
| `op_table` | `BH_OperatingTable.glb` | 1,14 × 0,93 × 2,23 | Taula d'operacions amb pedestal, coixinets segmentats i comandaments |
| `surgery_lamp` | `BH_SurgicalLamp.glb` | 0,98 × 2,97 × 0,71 | Focus quirúrgic de sostre amb braç articulat, sis lents i nansa |
| `scrub_sink` | `BH_ScrubSink.glb` | 1,82 × 1,23 × 0,62 | Pica doble de rentar mans d'acer amb aixetes de coll de cigne i pedals |
| `inst_cabinet` | `BH_InstrumentCabinet.glb` | 0,98 × 2,00 × 0,60 | Armari d'instruments amb portes de vidre, prestatges i calaixos |
| `anesthesia` | `BH_AnesthesiaMachine.glb` | 0,91 × 1,41 × 0,62 | Màquina d'anestèsia amb monitors, vaporitzadors, bombones i tubs |
| `shelf` | `BH_ShelfUnit.glb` | 2,00 × 2,24 × 0,54 | Prestatgeria industrial d'acer amb creus de rigidesa i capses |
| `crate` | `BH_Crate.glb` | 1,12 × 0,65 × 0,74 | Caixa de fusta de subministraments amb cantoneres i creu sanitària |
| `oxygen` | `BH_OxygenTank.glb` | 0,31 × 1,21 × 0,32 | Ampolla d'oxigen amb manòmetre i faixa verda |
| `vending` | `BH_VendingMachine.glb` | 1,00 × 2,06 × 0,85 | Màquina expenedora amb vidre brut, productes i panell de control |
| `strip_window` | `BH_StripWindow.glb` | 5,90 × 2,18 × 0,41 | Finestra de cinta de façana amb marc de formigó, perfils d'acer, vidre fosc i algun tauló |
| `instrument_trolley` | `BH_InstrumentTrolley.glb` | 0,81 × 1,04 × 0,65 | Carro d'instrumental quirúrgic (Mayo) d'acer amb safata, instrumental i rodes |
| `defib_cart` | `BH_DefibCart.glb` | 0,72 × 1,21 × 0,59 | Carro de parada amb desfibril·lador, paletes, pantalla i calaixos |
| `privacy_screen` | `BH_PrivacyScreen.glb` | 1,81 × 1,69 × 0,41 | Mampara plegable de tres panells amb estructura d'acer i rodes |
| `locker` | `BH_SteelLocker.glb` | 0,94 × 1,92 × 0,55 | Taquilla metàl·lica de dues portes amb reixetes, nanses i rovell |
| `drum` | `BH_Drum.glb` | 0,63 × 0,96 × 0,63 | Bidó industrial amb anells de rodadura, tapa, taps i etiqueta |
| `pallet` | `BH_PalletLoad.glb` | 1,20 × 1,19 × 1,00 | Palet de fusta amb capses de subministraments lligades amb cintes d'acer |
| `suction` | `BH_SuctionUnit.glb` | 0,42 × 1,01 × 0,44 | Aspirador quirúrgic amb pot de vidre, bomba, manòmetres i tub |
| `gas_panel` | `BH_WallGasPanel.glb` | 1,54 × 0,66 × 0,20 | Panell de gasos medicinals de paret amb cinc preses, cabalímetres i manòmetre |
| `caution_sign` | `BH_CautionSign.glb` | 0,37 × 0,63 × 0,30 | Senyal portàtil de terra mullat en forma de A, groga i desgastada |
| `bin` | `BH_WasteBin.glb` | 0,59 × 0,70 × 0,59 | Paperera metàl·lica sanitària amb costelles, aro d'acer, bossa fosca i etiqueta (saquejable via `LootPropCatalog`) |

## Interior Brutalista (`game.tscn`)

- **Arquitectura:** murs de formigó vist, graella de rajoles de PVC verd-gris i crema (amb peces substituïdes per solera de formigó enrasada), llosa de sostre amb nervis de formigó en creu, conductes rectangulars, canonades oxidades i safates de cables exposades.
- **Pell interior de les parets:** sòcol de pintura verda hospitalària escrostonada (amb pegats de formigó a la vista), passamans i protectors d'acer, nervis de formigó al passadís, línies d'encofrat, esquerdes, humitats, extintors vermells, farmacioles, desfibril·lidor, rellotges industrials i rètols de placa d'acer amb text pintat (en castellà d'hospital: HOSPITAL CENTRAL, URGENCIAS, SALA DE RECUPERACIÓN, QUIRÓFANO, RECEPCIÓN, SALIDA).
- **Sales:** sala de recuperació (llits hero, tauletes, sueros, cortines de privacitat, monitors, carros, cadira de rodes, oxigen, post d'infermeria), recepció i sala d'espera (taulell monolític, bancs, televisor, màquina expenedora, dispensador d'aigua, arxivadors, directori), quiròfan (taula, focus amb spotlight real, màquina d'anestèsia, piques, armaris d'instruments, carros, monitor, visor de raigs X) i magatzems (prestatgeries, caixes, carros de neteja, oxigen i els cinc punts de botí històrics, ara amb `BH_Crate`/`BH_SteelLocker` de Blender). Els armaris, taquilles, prestatgeries, arxivadors, caixes, carros i papereres (`BH_WasteBin`) són saquejables via `LootPropCatalog`.
- **Senyalització i llums:** fluorescents freds lineals amb carcassa metàl·lica i llums d'emergència vermelles que parpellegen; sense cap element daurat Art Deco.

## Exterior Brutalista (`raso_world.gd` + `hospital_exterior.gd`)

- **Hospital General:** volum principal de 60 × 16 × 24 m de formigó vist amb quatre franges de finestres de cinta (`BH_StripWindow`) separades per franges de forjat, brise-soleil verticals de formigó, banda de rètol de formigó amb «HOSPITAL GENERAL» i creu vermella, torre asimètrica de comunicacions de 21 m amb finestres estretes i creu sanitària, porxo massís d'entrada amb dos pòrtics i escales, obertura fosca i porta a `game.tscn`.
- **Façana nord (segona passada):** 30 finestres de cinta addicionals, franges de forjat i brise-soleil, **moll de càrrega** amb plataforma de formigó, escala, persiana metàl·lica enrollable, porxo massís sobre dos pòrtics i rètol «SERVICIOS GENERALES», porta de servei amb marquesina i llum, conducte rectangular penjat amb suports, reixes de ventilació, baixants, taques de formigó despellofat, palets, caixa i bidons.
- **Façana est (segona passada):** finestres de cinta en tres plantes, franges de forjat, brise-soleil, porta de servei amb marquesina i llum, conducte vertical galvanitzat, baixants, reixa alta, escala d'acer exterior a l'angle nord-est, taques de formigó i humitat.
- **Coberta i entorn:** petita sala de màquines, dipòsit d'aigua sobre potes d'acer, xemeneies, antena/parallamps, tres climatitzadors amb ventiladors i conductes, ampit perimetral; cos baix adossat a l'oest (bugaderia/morgue) amb porta de servei; mur del pàrquing i pilars en formigó; rètol «APARCAMIENTO»; places, cotxes i runa.

## Segona passada de detall i desgast (2026-12-18)

- **Humitat i formigó escrostonat:** 19 zones de formigó despellofat en capes (agregat, humitat i rovell) amb ferrícules i regalims, 12 regalims d'aigua bruta de sostre/bigues/finestres, 13 flaques de floridura i pintura verda escrostada als sòcols, 11 taques d'humitat i 4 zones de formigó despellofat al sostre, i 6 bassalls amb aurèola humida i satèl·lits.
- **Sales densificades:** quiròfan amb carro d'instrumental, desfibril·lador, aspirador, panell de gasos, mampara, 5 taquilles, 2 bidons, 2 palets, caixes i senyal de bassal; magatzems nord-oest i sud-est amb prestatgeries, taquilles, palets, bidons, oxigen, mampares, caixes i senyals; sala de recuperació amb panells de gasos, desfibril·lador, taquilles, mampara i oxigen extra.
- **Façanes nord/est i coberta:** moll de càrrega, 30 + 7 finestres de cinta addicionals, brise-soleil, baixants, conductes, reixes, porta de servei, escala d'acer i climatitzadors amb ventiladors.
- **Rendiment (`StaticBatcher` multi-superfície):** el fusionador ara separa les malles importades multi-material per superfície quan totes són opaques i conserva els colors de vèrtex; les malles amb vidre translúcid queden intactes. Mesurat amb Godot 4.6 a 1280×720 (24 fotogrames estables després del bake):
  - `game.tscn`: **338 → 213 draw calls** (−37 %), 187 → 170 `MeshInstance3D`, 577 → 335 superfícies, 27 → 58 lots fusionats.
  - `raso.tscn` (inclou l'Hospital General): **904 → 497 draw calls** (−45 %), 516 → 475 `MeshInstance3D`, 1350 → 491 superfícies, 43 → 90 lots.
- **Proves:** `test_hospital_brutalist.gd` cobreix els 31 àlies, escales i orígens, els materials nous i la segona passada; `test_performance.gd` prova la fusió de malles multi-superfície amb color de vèrtex i l'exclusió de malles amb superfícies translúcides. `audit_floating.gd`: 0 flotants i 0 forats; `audit_overlaps_all.gd`: 0 encavalcaments a l'hospital.

## Correcció de z-fighting (2026-12-18)

- **Marcs de porta:** llinda d'acer de 0.54 × 0.14 × (ample + 0.08), 10 cm per sota del topall del mur i 2 cm més ampla que els brancals; brancals i peus arrenquen 1 cm per sobre del terra; la fulla de sortida a El Raso fa 2.2 m per encaixar entre brancals. Cap cara del marc no comparteix pla amb el mur ni amb una altra peça del marc.
- **Resta de l'escena:** finestres de cinta amb perfils a diferents fondàries, llosa del sostre i solera retallades dins els murs, nervis i tirants encastats a cotes diferents, murs amb fons i alçades esglaonats, sòcols/reglets retallats a cantonades i portes, capes de brutícia amb desplaçaments únics, discs de bassalls a alçades diferents i mobiliari separat del sòcol.
- **Kit:** corregits solapaments interns d'IVStand (esferes i ancoratges duplicats), llitera, banc, carro de medicació, prestatgeria, armari d'instruments, caixa, palet, ampolla d'oxigen, rentamans, llit i taulell de recepció; `loot_container.gd` també sense cares coplanars al mobiliari de botí.
- **Auditoria:** `fib/tests/audit_zfight.gd` (filtrable amb `-- game.tscn`). Resultat actual: **0 conflictes coplanars a `game.tscn`**; eines i comprovacions la resta d'escenes queden pendents a [[TO DO]].

## Pendent

- L'Art Deco queda reservat a les zones d'elit; la resta de zones populars ja són Brutalistes/Austeres (vegeu [[TO DO]]). Properes passes opcionals: LODs o versions reduïdes dels GLB més pesats i més variació procedural de taques per sala.
