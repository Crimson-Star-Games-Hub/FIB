---
tags: [art, assets, cases, blender, brutalisme]
---

# Assets Brutalistes de les cases

> [!important] Mobles refets el 2026-12-30
> 46 dels 51 models surten ara de `fib/assets/models/furniture_source/` (vegeu-ne el `README.md`) i fan servir els materials `MAT_Fn*` de `FurnitureMaterialLibrary`. Només `CB_WallPeel`, `CB_WallMold`, `CB_WallBrickPatch`, `CB_WallCrack` i `CB_PlasterRubble` són encara del generador antic. Les descripcions del catàleg de més avall són de la versió anterior; àlies, usos i mides generals es mantenen. El kit sencer té 171.128 triangles.

Kit **Brutalista/Racionalista** de les **sis cases dels veïns d'El Raso** (Remedios, Gabriel, Roque, Pilar, Toño i Joaquín), fet a Blender per substituir el pack PSX `PSX modular house interior pack` i l'antic interior de fusta i guix daurat. L'Art Deco queda reservat a les zones d'elit; els habitatges populars són de formigó vist, geometria funcional i materials barats.

## Rutes, llicència i organització

- **Llicència:** els 51 models i els scripts que els generen són obra pròpia del projecte; les textures PBR són CC0 d'AmbientCG (`fib/assets/materials/ambientcg/`). **No s'ha fet servir Tripo3D** en aquesta sessió: totes les peces són geometria paramètrica feta amb Blender.
- **Models finals (GLB + `.import`):** `fib/assets/models/casa_brutalist/` — 51 fitxers, 7,3 MB.
- **Font Blender i script:** `fib/assets/models/casa_brutalist_source/` (amb `.gdignore`):
  - `casa_brutalist_source.blend` — showroom amb els 51 assets en graella.
  - `build_casa_assets.py` — constructor paramètric; reutilitza `mansion_builder_lib.py` (bisells dirigits, torns, barres, màscares de vèrtex i exportació GLB).
- **Carregador:** `fib/scripts/mansion_assets.gd` (`MansionAssets.CASA_ROOT`, `CASA_MODELS`, `casa_path_for()` i `spawn_casa()`).
- **Materials:** `fib/scripts/hero_material_library.gd` + `fib/shaders/hero_pbr.gdshader` (materials `MAT_*` compartits amb l'hospital i set de nous: `MAT_FormicaCream`, `MAT_FormicaOchre`, `MAT_LeafGreen`, `MAT_BallOrange`, `MAT_Cardboard`, `MAT_Mold`, `MAT_BrickRaw`) i `fib/scripts/pbr_material_library.gd` per a l'arquitectura procedural.
- **Interior:** des del 2026-12-30 és una casa de poble i no de formigó. La closca és `fib/assets/models/raso_brutalist/RB_HouseInterior.glb` (obra pròpia, 0,44 MB, 5.308 triangles), que genera `fib/assets/models/raso_brutalist_source/pilot_interiors.py`. `casa_raso_finishes.gd` dona a cada veí la calç, el sòcol, les bigues i el mosaic del terra (`fib/shaders/interior_tiles.gdshader`); `casa_raso_shell.gd` hi posa col·lisions, runa, detalls i llums; `casa_raso_builder.gd`, `casa_raso_world.gd`, `casa_raso_props.gd` i `casa_raso_wear.gd` fan els materials menuts, l'orquestració, el mobiliari i el desgast. Els danys de paret `wall_peel`, `wall_mold`, `wall_brick` i `wall_crack` ja no s'hi col·loquen: el desgast és al material.
- **Exterior:** des del 2026-12-30 les cases d'El Raso són els sis tipus `RB_Casa*` que munta `RasoHouses` (vegeu [[Assets Brutalistes d'El Raso, la gasolinera i el Motel]]). El que es diu més avall de `RB_HouseBlock*` descriu els blocs anteriors, que segueixen a Ciudad Caos.

## Convencions

- Escala real en metres; Blender Z amunt i **front a −Y → +Z a Godot**.
- Origen a la base (`Y=0`) per a peces de terra. Les peces de paret (`painting`, `clock`, `mirror`, `wall_cabinet`, `wall_shelf`, `basket_hoop`, `wall_peel`, `wall_mold`, `wall_brick`, `wall_crack`) tenen l'origen al pla de la paret i el cos en surt cap endavant (`+Z` local a Godot).
- Malla neta: només quads i triangles, sense n-gons, sense arestes no-manifold, sense cares degenerades i volum signat positiu. Color de vèrtex `COLOR_0`: **R** desgast d'arestes, **G** brutícia, **B** variació de to.
- `CB_Wardrobe` i `CB_Crate` són les malles visibles del botí: `LootContainer.hide_visual = true` n'amaga la malla Art Deco i conserva la interacció, la detecció i el `persistent_id` de cada casa.

## Materials nous

| Material | Ús |
| --- | --- |
| `MAT_FormicaCream` | Sobres de taula, portes de cuina i taulells de formica crema |
| `MAT_FormicaOchre` | Portes, detalls i peces de color mostassa envellit |
| `MAT_LeafGreen` | Fulles de la planta de test |
| `MAT_BallOrange` | Pilota de bàsquet |
| `MAT_Cardboard` | Caixes de cartró |
| `MAT_Mold` | Floridures de la nevera trencada i de les taques d'humitat de paret |
| `MAT_BrickRaw` | Maons de la paret escrostonada on s'ha perdut l'arrebossat |

La resta de materials són els compartits de l'hospital i la mansió: `MAT_ConcreteRaw`, `MAT_ConcreteDark`, `MAT_HospitalWhite`, `MAT_HospitalGreen`, `MAT_LaminateTeal`, `MAT_EnamelWhite`, `MAT_Chrome`, `MAT_Rust`, `MAT_Plywood`, `MAT_Wood`, `MAT_Steel`, `MAT_Iron`, `MAT_Mattress`, `MAT_Curtain`, `MAT_Linen`, `MAT_Ceramic`, `MAT_Mirror`, `MAT_Paper`; especials `MAT_GlassDirty`, `MAT_ColdLight` i `MAT_Glow`.

## Catàleg

Mides aproximades a Godot (X × Y × Z, metres).

| Àlies | GLB | Mides aprox. | Ús |
| --- | --- | --- | --- |
| `table` | `CB_DiningTable.glb` | 1,50 × 1,00 × 0,85 | Taula de menjador de formica i potes d'acer (gerra i revista incloses) |
| `table_worn` | `CB_DiningTableWorn.glb` | 1,60 × 0,76 × 0,87 | Variant gastada: cantell partit, formica escantonada, anelles de got, ratllades i pota fèrula |
| `chair` | `CB_Chair.glb` | 0,44 × 0,81 × 0,51 | Cadira de tub d'acer i contraxapat motllurat |
| `chair_broken` | `CB_ChairBroken.glb` | 0,70 × 0,43 × 0,71 | Cadira espatllada a terra amb seient partit, pota trencada i cargols solts |
| `sideboard` | `CB_Sideboard.glb` | 1,72 × 0,77 × 0,48 | Aparador de tres portes amb potes inclinades |
| `radio` | `CB_Radio.glb` | 0,47 × 0,55 × 0,19 | Ràdio de sobretaula amb dial, reixeta i antena |
| `kitchen_base` | `CB_KitchenBase.glb` | 1,24 × 0,88 × 0,65 | Mòdul baix de cuina amb dues portes i tiradors |
| `kitchen_base_worn` | `CB_KitchenBaseWorn.glb` | 1,30 × 0,91 × 0,72 | Variant bruta: porta caiguda, cavitat fosca amb llaunes, cantell escantonat i rovell |
| `kitchen_sink` | `CB_KitchenSink.glb` | 1,24 × 1,22 × 0,65 | Mòdul de pica d'acer amb aixeta de coll de cigne |
| `kitchen_stove` | `CB_KitchenStove.glb` | 0,64 × 0,96 × 0,67 | Cuina econòmica de quatre fogons amb forn |
| `stove_dirty` | `CB_KitchenStoveDirty.glb` | 0,67 × 0,97 × 0,82 | Variant bruta: forn entreobert, graella cremada, un comandament menys i drap penjat |
| `wall_cabinet` | `CB_WallCabinet.glb` | 1,20 × 0,68 × 0,38 | Armari alt de paret amb llum sota |
| `fridge` | `CB_Fridge.glb` | 0,66 × 1,75 × 0,71 | Nevera d'esmalt blanc amb nanses cromades |
| `fridge_broken` | `CB_FridgeBroken.glb` | 0,69 × 1,75 × 0,97 | Variant vella: porta de baix entreoberta, prestatges bruts, floridures, bonys i tirador a terra |
| `bed` | `CB_Bed.glb` | 0,99 × 0,95 × 1,96 | Llit individual d'acer i contraxapat amb manta |
| `nightstand` | `CB_Nightstand.glb` | 0,46 × 0,55 × 0,42 | Tauleta de nit amb calaix |
| `table_lamp` | `CB_TableLamp.glb` | 0,32 × 0,64 × 0,32 | Llum de taula de ceràmica amb pantalla de tela |
| `wardrobe` | `CB_Wardrobe.glb` | 1,33 × 2,00 × 0,63 | Armari de dues portes (una entreoberta) amb roba |
| `shelf` | `CB_Shelf.glb` | 1,21 × 2,10 × 0,32 | Prestatgeria d'acer amb llibres, capses i gerra (optimitzada a 4.064 tris) |
| `wall_shelf` | `CB_WallShelf.glb` | 0,90 × 0,49 × 0,25 | Prestatge de paret amb mènsules i llibres |
| `sofa` | `CB_Sofa.glb` | 2,04 × 0,87 × 0,84 | Sofà de tres places amb coixins |
| `sofa_worn` | `CB_SofaWorn.glb` | 2,04 × 0,87 × 0,90 | Variant gastada: braç i seient esquinçats amb escuma i cinta, seient enfonsat, manta apedaçada i pota de fusta |
| `armchair` | `CB_Armchair.glb` | 0,92 × 0,86 × 0,76 | Butaca a joc amb el sofà |
| `coffee_table` | `CB_CoffeeTable.glb` | 1,02 × 0,47 × 0,55 | Taula de centre amb prestatge inferior |
| `rug` | `CB_Rug.glb` | 2,60 × 0,02 × 1,80 | Catifa geomètrica amb serrats (optimitzada a 512 tris) |
| `painting_a` | `CB_PaintingA.glb` | 0,98 × 0,78 × 0,07 | Quadre abstracte horitzontal |
| `painting_b` | `CB_PaintingB.glb` | 0,70 × 0,96 × 0,06 | Quadre abstracte vertical |
| `painting_c` | `CB_PaintingC.glb` | 0,62 × 0,80 × 0,06 | Quadre abstracte de marc metàl·lic |
| `clock` | `CB_WallClock.glb` | 0,40 × 0,40 × 0,08 | Rellotge de paret industrial |
| `mirror` | `CB_Mirror.glb` | 0,64 × 0,84 × 0,13 | Mirall de paret amb prestatge |
| `plant` | `CB_Plant.glb` | 0,44 × 1,38 × 0,53 | Test de formigó amb sansevieria |
| `doormat` | `CB_Doormat.glb` | 1,10 × 0,04 × 0,65 | Estora de rebedor |
| `crate` | `CB_Crate.glb` | 0,96 × 0,51 × 0,56 | Caixa de fusta amb nanses de corda |
| `toolbox` | `CB_Toolbox.glb` | 0,57 × 0,36 × 0,32 | Caixa d'eines verda amb clau, tornavís i martell |
| `tools` | `CB_Tools.glb` | 0,56 × 0,05 × 0,44 | Martell, clau anglesa, tornavís i cinta mètrica |
| `cardboard_box` | `CB_CardboardBox.glb` | 0,50 × 0,47 × 0,56 | Caixa de cartró oberta amb cinta i etiqueta |
| `bottle` | `CB_Bottle.glb` | 0,08 × 0,31 × 0,08 | Ampolla de vidre brut amb etiqueta |
| `bottle_broken` | `CB_BottleBroken.glb` | 0,43 × 0,15 × 0,32 | Ampolla trencada, tap, coll solt i esquerdills a terra |
| `bucket` | `CB_Bucket.glb` | 0,33 × 0,43 × 0,33 | Cubell metàl·lic amb nansa |
| `basketball` | `CB_Basketball.glb` | 0,25 × 0,25 × 0,25 | Pilota de bàsquet amb costures |
| `basket_hoop` | `CB_BasketHoop.glb` | 0,96 × 0,94 × 0,75 | Cistella de paret amb tauler, aro i xarxa |
| `fish_net` | `CB_FishNet.glb` | 0,61 × 0,23 × 0,61 | Xarxa de pescador enrotllada amb flotadors |
| `cup` | `CB_Cup.glb` | 0,13 × 0,09 × 0,09 | Tassa de ceràmica |
| `pot` | `CB_Pot.glb` | 0,37 × 0,28 × 0,29 | Olla d'acer amb tapa i nanses |
| `pan` | `CB_Pan.glb` | 0,61 × 0,12 × 0,30 | Paella de ferro amb mànec |
| `books` | `CB_Books.glb` | 0,34 × 0,15 × 0,22 | Pila de llibres |
| `wall_peel` | `CB_WallPeel.glb` | 1,40 × 0,89 × 0,04 | Crostes de guix i formigó nu amb làmines de pintura que es desprèn |
| `wall_mold` | `CB_WallMold.glb` | 0,97 × 0,65 × 0,02 | Taca d'humitat i floridura amb regalims |
| `wall_brick` | `CB_WallBrickPatch.glb` | 1,40 × 1,03 × 0,06 | Arrebossat caigut amb maons, morter, ferros doblegats i esquerdes |
| `wall_crack` | `CB_WallCrack.glb` | 1,07 × 1,56 × 0,03 | Esquerda ramificada amb formigó despellofat a la vora |
| `plaster_rubble` | `CB_PlasterRubble.glb` | 0,75 × 0,17 × 0,65 | Pila de runa de guix i formigó amb pols a terra |

### Decisió sobre les peces de façana

Les quatre peces de façana que s'havien creat com a reserva (`CB_FacadeWindow`, `CB_FacadeWindowTall`, `CB_Balcony`, `CB_DoorPortal`) **s'han retirat** del kit. Els blocs `RB_HouseBlock2F` i `RB_HouseBlock1F` ja incorporen porta, finestres d'acer, balcó corregut, cornisa, brise-soleil i baixant d'aigua en una sola malla; superposar-hi aquestes peces duplicava obertures i feia coincidir plans (z-fighting) amb la cornisa i el balcó. Els seus GLB, `.import`, entrades de `MansionAssets.CASA_MODELS` i constructors de Blender s'han eliminat.

## Interior Brutalista (`casa_raso.tscn`)

- **Arquitectura (`casa_raso_shell.gd`):** mateixa planta oberta X −7,2..+7,2, Z −6,2..+6,2, alçada 3,4, **sense parets interiors** perquè el testimoni pugui caminar recte fins al jugador. Parets de formigó vist amb línies d'encofrat, forats de tirants, esquerdes, humitats i formigó despellofat; sòcol de pintura d'un sol to escrostonat amb remat d'acer (el to surt de `HouseRegistry.PALETTES`); pilastres a les cantonades i dos nervis a mig mur; terrazzo de formigó en rajoles d'1 m amb peces faltants que deixen veure la solera, juntes, taques i papers; llosa amb bigues encreuades, conducte rectangular d'acer galvanitzat amb juntes i tirants, canonada oxidada, safata de cables amb cables, reixes de ventilació, humitats i guix caigut; tres finestres de marc profund de formigó amb perfils d'acer (la de l'est sempre taulada i la de l'oest també a les cases més gastades) i una finestra de cinta sobre el llit; caixa de fusibles, conducte encastat, radiador de ferro, penja-robes i interruptor.
- **Llums (`casa_raso_shell.gd`):** penjant d'opus al menjador, fluorescent lineal intermitent a la cuina, plafó rodó a l'habitació i tres llums fredes de finestra.
- **Materials (`casa_raso_builder.gd`):** PBR de `PbrMaterialLibrary` (`concrete`, `concrete_dark`, `paint_white`, `steel`, `rust`, `plywood`) tints segons la paleta de cada casa, metall/acer de `MaterialFactory`, vidre i emissors.
- **Desgast per casa (`casa_raso_wear.gd`):** cada casa té un perfil amb nivell de desgast (0,32–0,90), humitat, variants de mobles i nombre de danys de paret. El sòcol té més escrostonades, i hi ha més taques i papers segons el nivell; `build_damage()` col·loca a llocs segurs (allunyats de portes, finestres, quadres, rellotge, cistella i mobles alts) les peces de Blender `wall_peel`, `wall_crack`, `wall_brick`, `wall_mold`, `plaster_rubble` i `bottle_broken`.

| Casa | Nivell | Humitat | Taula | Cuina | Sofà | Mòdul | Nevera | Cadira trencada | Ampolla trencada | Danys de paret (peels/cracks/bricks/molds/rubble) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Remedios | 0,72 | no | gastada | sencera | gastat | sencer | — | no | no | 2 / 2 / 0 / 0 / 1 |
| Gabriel | 0,42 | no | sencera | bruta | sencer | sencer | — | sí | sí | 1 / 1 / 0 / 0 / 0 |
| Roque | 0,90 | sí | gastada | bruta | gastat | gastat | — | sí | sí | 2 / 2 / 1 / 1 / 2 |
| Pilar | 0,32 | no | sencera | sencera | sencer | sencer | — | no | no | 1 / 1 / 0 / 0 / 0 |
| Toño | 0,86 | sí | gastada | bruta | gastat | gastat | trencada | sí | no | 2 / 2 / 1 / 1 / 2 |
| Joaquín | 0,78 | sí | gastada | bruta | gastat | sencer | — | no | sí | 2 / 1 / 0 / 2 / 1 |

- **Mobiliari (`casa_raso_props.gd`):** `Node3D` que carrega el kit amb `MansionAssets.spawn_casa()` (els mobles grans tenen col·lisió). Base comuna: rebedor (estora i mirall), menjador (taula o variant gastada, quatre cadires, catifa, dues peces de taula, sofà o variant gastada, taula de centre, aparador amb ràdio i llum, quadre, prestatge de paret), cuina (cuina econòmica o bruta, pica, dos mòduls baixos —el primer pot ser gastat—, dos armaris alts, olla, paella i tassa; la nevera només surt amb el token `fridge`, sencera o trencada), habitació (llit, tauleta de nit amb llum i catifa petita) i el botí.
- **Detalls per propietari:** `couch` (butaca) la Remedios; `plant` (dues plantes) la Remedios, la Pilar i en Joaquín; `paintings` (tres quadres) la Remedios, en Gabriel i la Pilar; `clock` la Remedios, en Roque i la Pilar; `books` (prestatgeria i pila de llibres) en Gabriel i la Pilar; `basketball` (pilota i cistella) en Gabriel; `tools` (caixa d'eines i eines) en Roque i en Toño; `boxes` (dues caixes de cartró) en Roque, en Toño i en Joaquín; `bottle` (dues ampolles) en Roque i en Joaquín; `net` (dos cubells i xarxa) en Joaquín; `fridge` en Toño.
- **Botí:** armari (`CB_Wardrobe`) i caixa (`CB_Crate`) de Blender amb `LootContainer.hide_visual = true` i ids persistents `casa_<id>_armari` / `casa_<id>_caixa`.

## Exterior Brutalista

Els blocs de cases d'El Raso (`_build_house` de `raso_world.gd`) fan servir els models de Blender **`RB_HouseBlock2F` / `RB_HouseBlock1F`**: formigó vist, tancaments de totxo, franges de forjat, coberta plana amb murets de terrassa, finestres d'acer, balcó corregut amb barana d'acer, brise-soleil, baixant d'aigua i instal·lacions de coberta. Les portes funcionals dels sis veïns (`HouseDoor`) i les portes de decorat es mantenen a la mateixa façana.

## Rendiment (revisió de la segona passada)

- **Kit sencer:** 51 GLB, **74.168 triangles** i **259 superfícies** en total; cap peça supera els 4.064 tris ni els 10 materials/superfícies.
- **Optimitzacions fetes:** `CB_Shelf` passa de 10.944 a **4.064 tris** (llibres amb bisell d'un segment i llom sense bisell) i `CB_Rug` de 4.320 a **512 tris** (faixes i serrats sense bisell). El total del kit baixa de 84.856 a 74.168 tris (-12,6 %).
- **Per casa (després de `StaticBatcher`):** 66–72 `MeshInstance3D`, 210–223 superfícies, ~69.000–78.000 triangles i 8 llums `OmniLight3D`; 0 malles flotants a les sis cases. Els GLB multi-superfície dels mobles hero es mantenen (no és rendible fusionar-los perquè comparteixen materials amb el món estàtic i tenen poques instàncies per casa).

## Proves

- `fib/tests/test_casa_brutalist.gd`: comprova el catàleg complet (51 GLB, materials `MAT_*`, vèrtexs de desgast), escales i orígens reals, presència dels materials nous, ús de la closca Brutalista, perfils de desgast de les sis cases, detalls de cada propietari, botí amb `hide_visual`, retirada de les peces de façana i **pressupost de rendiment** del kit (≤ 90.000 tris, ≤ 300 superfícies, ≤ 12.000 tris i ≤ 10 superfícies per peça, amb regressions per a `CB_Shelf` i `CB_Rug`).
- `fib/tests/test_casa_raso.gd`: es manté en verd (registre, portes, botí persistent, mapa i intrusió).
- Validació Blender: 51/51 assets amb 0 n-gons, 0 arestes no-manifold, 0 cares degenerades i volum positiu.
- Auditoria pròpia de flotants a `casa_raso.tscn`: 0 malles flotants a les sis cases.

## Pendent

- Afegir variants encara més trencades (taules i llits esfondrats, armaris sense portes) i decoració específica de deu o objectes personals per propietari.
- Substituir la resta de zones populars segons [[TO DO]] ja està fet; queda pendent la neteja de packs PSX i assets no referenciats. Qualsevol peça orgànica complexa amb Tripo3D queda pendent de permís explícit de l'usuari.
