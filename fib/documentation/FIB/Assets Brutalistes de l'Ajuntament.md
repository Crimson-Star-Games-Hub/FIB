---
tags: [art, assets, ajuntament, blender, brutalisme]
---

# Assets Brutalistes de l'Ajuntament

Kit **Brutalista/Racionalista** de l'Ajuntament de El Raso, fet a Blender per substituir tots els packs PSX/retro i les peces Art Deco de l'antic interior. L'Ajuntament és un edifici civic de poble: formigó vist, geometria funcional, terratzo, acer, roure fosc i senyalització institucional, sense ornament daurat. L'Art Deco queda reservat a la mansió.

## Rutes, llicència i organització

- **Llicència:** els 30 models i l'script que els genera són obra pròpia del projecte; les textures PBR són CC0 d'AmbientCG (`fib/assets/materials/ambientcg/`). No s'ha fet servir Tripo3D perquè tot és geometria paramètrica de Blender i no calia gastar crèdits.
- **Models finals (GLB + `.import`):** `fib/assets/models/ajuntament_brutalist/` — 30 fitxers.
- **Font Blender i script:** `fib/assets/models/ajuntament_brutalist_source/` (amb `.gdignore`):
  - `ajuntament_brutalist_source.blend` — showroom amb els 30 assets.
  - `build_ajuntament_assets.py` — constructor paramètric; reutilitza `mansion_builder_lib.py` (bisells dirigits, torns, barres, màscares de vèrtex i exportació GLB).
- **Carregador:** `fib/scripts/mansion_assets.gd` (`MansionAssets.AJUNTAMENT_MODELS` i `spawn_ajuntament()`).
- **Materials:** `fib/scripts/hero_material_library.gd` + `fib/shaders/hero_pbr.gdshader` (materials `MAT_Civic*` i `MAT_WarmLight`/`MAT_ScreenAmber`) i `fib/scripts/pbr_material_library.gd` (materials PBR per a l'arquitectura procedural).
- **Interior:** `fib/scripts/ajuntament_shell.gd` (`AjuntamentShell`, arquitectura) i `fib/scripts/ajuntament_props.gd` (`AjuntamentProps`, mobiliari); `fib/scripts/ajuntament_world.gd` els orquestra.
- **Exterior:** `RB_TownHall` (`fib/assets/models/raso_brutalist/`), quatre plantes de totxo amb torre del rellotge, refet el 2026-12-30.

## Convencions

- Escala real en metres; Blender Z amunt i **front a −Y → +Z a Godot**.
- Origen a la base (`Y=0`) per a les peces de terra. Les peces de paret (`notice_board`, `map_board`, `portrait`, `clock`, `emblem`) tenen l'origen al **pla del darrere** (z local = 0) i centrades en alçada, per penjar-les directament sobre la cara del mur amb el `yaw` corresponent.
- Malla neta: només quads i triangles, sense n-gons, sense arestes no-manifold, sense cares degenerades, volum signat positiu. Color de vèrtex `COLOR_0`: **R** desgast d'arestes, **G** brutícia, **B** variació de to.
- Materials propis: `MAT_CivicTerrazzo` (terratzo), `MAT_CivicConcreteWarm` (formigó càlid), `MAT_CivicOchre` (pintura ocra institucional), `MAT_CivicOlive` (verd oliva de sòcol i arxivadors), `MAT_CivicCream` (xapa esmaltada crema), `MAT_CivicWood` (roure fosc), `MAT_CivicLeather` (cuir marró), `MAT_CivicFabric` (teixit de catifes i seients), `MAT_CivicRed`/`MAT_CivicYellow` (roig i groc de bandera), `MAT_CivicLeaf` (fulles de planta). Es reutilitzen els materials del kit de l'hospital (`MAT_ConcreteDark`, `MAT_Steel`, `MAT_Iron`, `MAT_Chrome`, `MAT_Rust`, `MAT_Plywood`, `MAT_Paper`, `MAT_Stone`, etc.) i els especials `MAT_GlassDirty`, `MAT_ScreenAmber`, `MAT_WarmLight`.

## Catàleg

| Àlies | GLB | Mides aprox. (Godot X × Y × Z, m) | Ús |
| --- | --- | --- | --- |
| `reception` | `AH_ReceptionCounter.glb` | 3,60 × 1,62 × 0,90 | Taulell d'informació de formigó, llistons de roure, mampara de vidre i CRT |
| `registry` | `AH_RegistryCounter.glb` | 5,20 × 1,66 × 1,00 | Taulell de registre de quatre finestres amb vidre brut i dos llocs de treball (pilastres i filet d'acer separats del cos per evitar z-fighting) |
| `desk` | `AH_OfficeDesk.glb` | 2,30 × 0,81 × 1,00 | Escriptori de funcionari amb potes d'acer, panell ocra i calaixera |
| `mayor_desk` | `AH_MayorDesk.glb` | 2,80 × 0,94 × 1,15 | Escriptori presidencial de formigó i roure amb tapet de cuir i relleu |
| `drafting_table` | `AH_DraftingTable.glb` | 2,40 × 1,24 × 1,35 | Taula de dibuix inclinada amb llum articulat i rotllo de plànols |
| `computer` | `AH_CRTComputer.glb` | 0,81 × 0,47 × 0,68 | Ordinador de sobretaula amb torre, monitor CRT ambre i teclat |
| `chair` | `AH_Chair.glb` | 0,56 × 0,88 × 0,53 | Cadira apilable cantilever d'acer, fusta i coixí de roba |
| `mayor_chair` | `AH_MayorChair.glb` | 0,71 × 1,24 × 0,69 | Butaca presidencial alta de cuir amb botons i base de cinc rodes |
| `plenum_table` | `AH_PlenumTable.glb` | 2,88 × 1,17 × 1,70 | Mòdul de taula de plens/reunions amb micròfons de coll d'oca |
| `library_table` | `AH_LibraryTable.glb` | 2,50 × 1,26 × 1,40 | Taula de lectura amb barra i dues llums de biblioteca |
| `podium` | `AH_Podium.glb` | 1,15 × 1,49 × 0,83 | Faristol de formigó i roure amb escut, micròfon i llum de lectura |
| `bench` | `AH_Bench.glb` | 2,46 × 0,90 × 0,61 | Banc públic de formigó i llistons de roure |
| `bookshelf` | `AH_Bookshelf.glb` | 2,40 × 2,35 × 0,45 | Prestatgeria oberta amb llibres de colors, inclinats i algun buit |
| `file_cabinet` | `AH_FilingCabinet.glb` | 0,66 × 1,41 × 0,89 | Arxivador metàl·lic de quatre calaixos amb un calaix mig obert |
| `display_case` | `AH_DisplayCase.glb` | 2,24 × 1,84 × 0,85 | Vitrina d'exposicions amb gerro, llibre d'actes, maqueta i pedra |
| `notice_board` | `AH_NoticeBoard.glb` | 2,40 × 1,50 × 0,10 | Tauló d'anuncis de paret amb papers i xinxetes (origen al darrere) |
| `map_board` | `AH_MapBoard.glb` | 2,00 × 1,30 × 0,10 | Plànol municipal emmarcat amb trama urbana, riu i districtes |
| `portrait` | `AH_Portrait.glb` | 1,35 × 1,80 × 0,17 | Retrat oficial abstracte amb marc de roure, filet d'acer i placa |
| `clock` | `AH_WallClock.glb` | 0,75 × 0,75 × 0,12 | Rellotge rodó de paret amb esfera crema, agulles i marc d'acer |
| `flag` | `AH_FlagStand.glb` | 0,46 × 3,14 × 0,46 | Banderó amb base de formigó, màstil i bandera d'Espanya en repòs: drap subdividit, foradat i esquinçat (forat, estrip lateral, cantonada i vora inferior esfilagarsades) que cau fins a prop de la base fent una espiral d'1,05 voltes mig envoltant el pal, amb plecs radials, el vol eixamplat i dos cèrcols d'acer a dalt (`town_hall_flag.gd`, només la tela) |
| `planter` | `AH_Planter.glb` | 0,94 × 1,66 × 0,94 | Test brutalista de formigó amb planta de fulles amples en roseta |
| `sofa` | `AH_Sofa.glb` | 2,32 × 0,83 × 0,94 | Sofà institucional de tres places de cuir amb potes d'acer |
| `coffee_table` | `AH_CoffeeTable.glb` | 1,60 × 0,54 × 0,85 | Tauleta de centre de terratzo i acer amb revistes, tassa i carpeta |
| `sideboard` | `AH_Sideboard.glb` | 2,46 × 1,19 × 0,63 | Aparador baix de roure amb sobre de terratzo, carpeta, llibre i gerro |
| `safe` | `AH_Safe.glb` | 1,20 × 1,40 × 1,02 | Caixa forta d'acer amb dial, manovella, frontissa i rovell |
| `floor_lamp` | `AH_FloorLamp.glb` | 0,50 × 1,99 × 0,50 | Llum de peu amb base de formigó, gàbia d'acer i pantalla opal càlida |
| `emblem` | `AH_CivicEmblem.glb` | 2,20 × 2,20 × 0,13 | Escut municipal en relleu brutalista amb corona de merlets i sol |
| `bin` | `AH_Bin.glb` | 0,49 × 0,65 × 0,49 | Paperera cilíndrica d'acer amb anelles i boca fosca |
| `rug` | `AH_Rug.glb` | 8,00 × 0,02 × 4,20 | Catifa teixida amb sanefa ocra, motius romboidals vermells i flecs |
| `desk_lamp` | `AH_DeskLamp.glb` | 0,30 × 0,50 × 0,36 | Llum de taula de banquer amb pantalla verda i llum càlida |

## Interior (`ajuntament.tscn`)

> Refet el 2026-12-30. Ara té parets de guix groguenc amb taques d'humitat, sostres de cassetons, sòcol de rajola a la planta baixa i arrambador de fusta a les altres, terres de mosaic hidràulic i d'escacs, marcs de porta de fusta massissa, finestres de fusta i escala amb barana de ferro. La descripció de sales de sota val per a la distribució; on parla de formigó, terratzo o acer, mana aquesta nota.

- **Estructura:** `RB_TownHallFloorA/B/C` i `RB_TownHallStairs` (`raso_brutalist_source/`). Materials a `scripts/town_hall_finishes.gd` i col·lisions a `ajuntament_shell.gd`.
- **Mobiliari:** `furniture_source/furn_town.py`; plànol, catifa i retrats pintats amb `paint_town.py`.
- El generador antic (`ajuntament_brutalist_source/`) ja no s'ha d'executar per a les peces refetes.

- **Arquitectura (`AjuntamentShell`):** mateixa empremta X −10..+10, Z −9..+9, 4 plantes de 3,8 m, atri central (X −3..+3, Z −4..+4) i escala de l'ala oest. Murs de formigó vist amb línies d'encofrat, forats de tirant, pilars encastats, esquerdes i humitats; terratzo en rajoles de 2 m amb peces faltants, juntes fosques, reixetes i taques d'ús; forjats amb bigues de formigó encreuades, conductes rectangulars d'acer galvanitzat, canonades oxidades, safates de cables, descàrregues verticals i caixes de derivació penjades del forjat; escala de formigó amb 9 graons de terratzo per tram (nas d'acer, faixa ocra i graons tancats verticalment), riser final encastat a la llosa del replà i stringers de formigó sota l'aresta inferior dels graons dins la llosa, barana d'acer amb passamà de roure i barrera invisible; barana de l'atri amb sòcol de formigó, muntants i barrots d'acer i passamà de roure; finestres fondes de formigó amb fusteria d'acer, vidre brut, persianes, taulons i rovell; lluerna de vidre amb graella d'acer i anell de llums penjat a l'atri.
- **Catifes (`AH_Rug` i `AjuntamentProps._rug()`):** totes les catifes de l'Ajuntament es recolzen 4 mm per sobre la cara superior de les rajoles de terratzo (`AjuntamentShell.FLOOR_TILE_TOP + AjuntamentProps.RUG_FLOOR_CLEARANCE` = 0,028 m per sobre la llosa de la planta), perquè la base i els motius no quedin dins les rajoles ni facin z-fighting. El GLB `AH_Rug` no canvia.
- **Parets:** sòcol de pintura verda oliva escrostonada amb remat d'acer i pegats de formigó a les cares interiors, sòcol perimetral de formigó, marcs de porta d'acer amb plaques de base que solapen 1,2 cm l'obertura perquè el mur i el sòcol quedin dins del volum del marc (sense cares coplanars), extintors encastats a la paret (el de la planta primera, a la paret sud accessible del despatx de regidors), boques d'incendi, quadre elèctric, conductes encastats i rètols de placa d'acer (SALON DE PLENOS, OFICINA DE REGISTRO, PLANTA BAJA/PRIMERA/SEGUNDA/TERCERA, DESPACHO DEL ALCALDE i fletxa SALIDA).
- **Planta baixa:** vestíbul (catifa, tauló d'anuncis, dos bancs, dos testos, dos retrats i paperera), hall central sota l'atri (catifa, taulell d'informació amb mampara i CRT, dos bancs mirant-se, dos testos flanquejant la porta de plens, tauló, retrat i rellotge), oficina de registre (taulell de registre orientat a l'oest amb dos llocs de treball, prestatgeria, tres arxivadors, banc, plànol, retrat, rellotge i test) i sala de plens (escut municipal en relleu, faristol, quatre mòduls de taula amb nou cadires, dues banderes d'Espanya amb tela esquinçada que cauen fins a la base mig envoltant el pal amb un lleuger moviment, dos bancs laterals i dos testos).
- **Planta primera:** secretaria (quatre escriptoris amb quatre ordinadors i cadires, dues prestatgeres, tauló, dos arxivadors, rellotge i test), sala de reunions (tres mòduls de taula amb vuit cadires, aparador, tauló, rellotge i dos testos), despatx de regidors (dos escriptoris amb ordinadors i cadires, dues prestatgeres, arxivador, plànol i test) i galeria oest (banc, test).
- **Planta segona:** biblioteca municipal (dues taules de lectura amb sis cadires, catifa, quatre prestatgeries a la paret sud, dues estanteries laterals, rellotge i dos testos), sala d'exposicions (tres vitrines, tres retrats, dos bancs i dos testos), oficina d'urbanisme (dues taules de dibuix amb llum, dues cadires, prestatgeria, arxivador, plànol i test) i galeria oest.
- **Planta tercera:** despatx de l'Alcalde (catifa, escriptori presidencial amb ordinador i llum de taula, dues cadires de visita, dues banderes d'Espanya amb tela esquinçada que cauen fins a la base mig envoltant el pal amb un lleuger moviment, retrat, rellotge, caixa forta, arxivador, dues prestatgeres, sofà, tauleta de centre, llum de peu i test), antesala (escriptori amb ordinador, butaca presidencial, sofà, tauleta de centre, retrat, rellotge i test) i sala de descans (dos sofàs, tauleta de centre, aparador amb llum de taula, rellotge, dos testos i paperera).
- **Il·luminació:** sis fluorescents lineals penjats per planta (un de fons a la primera i un altre a la segona, i un parell d'intermitents), llum càlida i llum de dia que cauen per l'atri des de l'anell i la lluerna, i llum d'emergència vermella intermitent sobre la porta de sortida. Entorn càlid institucional amb ACES, SSAO/SSIL, boira i post-processat amb vinyeta.
- **NPCs, portes i mapa:** sense canvis. L'Alcalde, Carlos i els dos guàrdies mantenen les posicions de `ajuntament_spawner.gd`; la porta de sortida continua a `z = 8,9` cap a `raso.tscn`; el mapa de quatre plantes (`MapScreen`) no canvia perquè l'estructura és la mateixa.

## Pendent

- Segona passada de desgast i variació (humitats, cartells, caixes d'arxiu, més farciment de les sales) i revisió de rendiment amb els 30 GLB multi-superfície.
- La resta de zones populars (El Raso, fàbriques, motel, clavegueram, búnquer, etc.) es migren al mateix llenguatge Brutalista/Auster segons [[TO DO]].
