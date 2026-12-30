---
tags: [art, assets, clavegueram, bunker, blender, brutalisme]
---

# Assets Brutalistes del Clavegueram i el Búnker

Kits **Brutalista/Racionalista** de l'interior del clavegueram d'El Raso i del búnker secret de l'Inhibidor, fets a **Blender** per substituir tots els packs PSX/retro i la volta de totxo antiga. El clavegueram és enginyeria civil municipal (formigó vist, bigues, pilastres, sòcols pintats, canonades i maquinària de bombes); el búnker és una instal·lació militar racionalista (formigó nervat, portals amb llinda, sòcols olive, acer pintat, armament, servidors, generadors i l'Inhibidor). No s'ha fet servir **Tripo3D**: tot és geometria paramètrica de Blender i no calia gastar crèdits.

## Fase 4 gràfica (2026-12-30)

Tots els models d'aquesta pàgina s'han refet amb la mateixa planta, mides i col·lisions. Els catàlegs de sota continuen valent per als noms i els usos; les seccions d'arquitectura descriuen el programa, però la construcció ara és aquesta:

- **Sales senceres de Blender:** `CV_GalleryRoom`, `CV_PumpGallery`, `CV_WestGallery`, `CV_MaintenanceRoom`, `CV_CleaningRoom` i `CV_DecantRoom`; `BK_TunnelRoom`, `BK_LobbyRoom`, `BK_CorridorRoom`, `BK_ControlRoom`, `BK_StorageRoom` i `BK_GeneratorRoom`. Formigó encofrat amb marques de tauló, pòrtics, conduccions i desguassos. `ClavegueramShell` i `BunkerShell` només les col·loquen i hi posen col·lisió i llum.
- **Generadors:** `raso_brutalist_source/pilot_sewer_inside.py`, `pilot_bunker_inside.py` i `pilot_concrete_kit.py` (peces comunes de formigó) per a les sales; `furniture_source/furn_sewer.py`, `furn_bunker.py` i `furn_bunker_machine.py` per a l'equipament.
- **Acabats:** `scripts/sewer_finishes.gd` (`SewerFinishes`) i `scripts/bunker_finishes.gd` (`BunkerFinishes`). L'aigua del canal és `shaders/sewer_water.gdshader`.
- **Peces noves:** al clavegueram, rètols de sala, llum de porta, llanterna, ossos, roba i sang; al búnker, marcs i fulles de les portes de seguretat (`BK_DoorFrame*`, `BK_DoorLeaf*`, `BK_DoorButton`), que abans es feien amb caixes per codi.
- **Llum indirecta:** `VoxelGI` recuit a totes dues escenes.
- `clavegueram_brutalist_source/` i `bunker_brutalist_source/` són els generadors vells: **no s'han de tornar a executar** perquè esborrarien els models nous. L'única peça que en queda és `BK_ControlTerminal`.

## Rutes, llicència i organització

- **Llicència:** els 49 models GLB i els scripts que els generen són obra pròpia del projecte; les textures PBR són CC0 d'AmbientCG (`fib/assets/materials/ambientcg/`).
- **Models finals (GLB + `.import`):**
  - `fib/assets/models/clavegueram_brutalist/` — 22 fitxers `CV_*.glb`.
  - `fib/assets/models/bunker_brutalist/` — 27 fitxers `BK_*.glb`.
- **Font Blender i scripts (amb `.gdignore`):**
  - `fib/assets/models/brutalist_source_common/brutalist_asset_lib.py` — llibreria comuna dels dos kits: materials, canonades entre punts, brides, volants, barrils, escales, safates de cables, canonades de paret, runa i rètols. Reutilitza `mansion_builder_lib.py` (bisells dirigits, torns, barres, toros, màscares de vèrtex i exportació GLB).
  - `fib/assets/models/clavegueram_brutalist_source/` — `clavegueram_brutalist_source.blend` i `build_clavegueram_assets.py` (22 constructors).
  - `fib/assets/models/bunker_brutalist_source/` — `bunker_brutalist_source.blend` i `build_bunker_assets.py` (27 constructors).
- **Carregador:** `fib/scripts/brutalist_assets.gd` (`BrutalistAssets.CLAVEGUERAM_MODELS`, `BUNKER_MODELS`, `clavegueram_path_for()`, `bunker_path_for()`, `spawn_clavegueram()`, `spawn_bunker()`, `isolate_named_material()`).
- **Materials:** `fib/scripts/brutalist_material_library.gd` (`BrutalistMaterialLibrary.DEFS` i `SPECIALS`) + `shaders/hero_pbr.gdshader`; els noms compartits amb l'hospital (`MAT_ConcreteRaw`, `MAT_ConcreteDark`, `MAT_Steel`, `MAT_Rust`, `MAT_ScreenGreen`, `MAT_GlassDirty`, etc.) deleguen a `HeroMaterialLibrary` per no duplicar recursos.
- **Arquitectura i props:**
  - Clavegueram: `fib/scripts/clavegueram_shell.gd` (`ClavegueramShell`) i `fib/scripts/clavegueram_props.gd` (`ClavegueramProps`); `fib/scripts/clavegueram_world.gd` els orquestra.
  - Búnker: `fib/scripts/bunker_shell.gd` (`BunkerShell`) i `fib/scripts/bunker_props.gd` (`BunkerProps`); `fib/scripts/bunker_world.gd` els orquestra i `fib/scripts/inhibitor_terminal.gd` carrega el terminal hero.
- **Escenes:** `fib/scenes/clavegueram.tscn` i `fib/scenes/bunker.tscn` ja no porten `PackPropDresser`.

## Convencions i materials

- Escala real en metres; Blender Z amunt i **front a −Y → +Z a Godot**.
- Orígens: **base (`Y=0`)** per a peces de terra; **pla de paret (`z local = 0`, front cap a +Z)** per a caixes, rètols, llums de paret, safates i canonades; **sostre (`Y=0` cap avall)** per a llums penjats, tapa de registre i polispast; el conducte de ventilació té l'origen a la línia central amb els tirants amunt.
- Malla neta: només quads i triangles, 0 n-gons, 0 arestes no-manifold, 0 cares degenerades i volum signat positiu. Color de vèrtex `COLOR_0`: **R** desgast d'arestes, **G** brutícia, **B** variació de to.
- **Materials PBR nous:** `MAT_WetConcrete`, `MAT_SewerGreen`, `MAT_Slime`, `MAT_HazardYellow`, `MAT_BlackPaint`, `MAT_MilitaryGreen`, `MAT_Gunmetal`, `MAT_Rubber`, `MAT_Canvas`.
- **Materials especials (emissors):** `MAT_AmberLight`, `MAT_GreenLight`, `MAT_ScreenAmber`, `MAT_TerminalScreen`, `MAT_TerminalLamp`, `MAT_InhibitorBand`, `MAT_InhibitorPanel`, `MAT_InhibitorCore`. Els que canvien d'estat en joc (`MAT_TerminalScreen`, `MAT_TerminalLamp`, `MAT_InhibitorBand`, `MAT_InhibitorPanel`) s'aïllen per instància amb `isolate_named_material()` per no contaminar la biblioteca compartida.

## Catàleg del clavegueram (`CV_*`, 22 assets)

| Àlies | GLB | Mides aprox. (Godot X × Y × Z, m) | Ús |
| --- | --- | --- | --- |
| `sluice_gate` | `CV_SluiceGate` | 2,50 × 3,56 × 0,68 | Comporta de retenció de formigó i acer amb volant i franges de perill (canal central) |
| `pump` | `CV_PumpUnit` | 2,38 × 1,86 × 1,35 | Motobomba sobre placa de formigó amb carcassa, brides, manòmetre i cables (sala de bombes) |
| `valve_stand` | `CV_ValveStand` | 0,83 × 1,48 × 0,77 | Peu de vàlvula amb colze, volant groc i manòmetre |
| `pipe_manifold` | `CV_PipeManifold` | 2,53 × 1,49 × 0,84 | Col·lector horitzontal amb derivacions, brides i vàlvules |
| `floor_grate` | `CV_FloorGrate` | 1,34 × 0,10 × 1,34 | Graella de desguàs de ferro colat dins marc de formigó |
| `ladder` | `CV_SteelLadder` | 0,58 × 4,40 × 0,41 | Escala de gat d'acer amb brètxes i franges grogues (boca del clavegueram) |
| `hatch_cover` | `CV_HatchCover` | 1,67 × 0,30 × 1,57 | Tapa circular de registre amb nervis, anella i frontissa (origen a sostre) |
| `bulkhead_light` | `CV_BulkheadLight` | 0,34 × 0,49 × 0,23 | Llum de paret càlid amb reixa d'acer i entrada de conducció |
| `hanging_lamp` | `CV_HangingLamp` | 0,76 × 1,06 × 0,76 | Llum penjada industrial amb pantalla verda, tub ambre i gàbia (origen a sostre) |
| `control_cabinet` | `CV_ControlCabinet` | 1,28 × 2,19 × 0,63 | Quadre de control de bombes amb tres manòmetres, selectors, pilots i franges |
| `junction_box` | `CV_JunctionBox` | 0,56 × 1,18 × 0,28 | Caixa de derivació de paret amb triangle de perill, pilot i conductes |
| `tool_cart` | `CV_ToolCart` | 1,39 × 1,23 × 0,68 | Carro de manteniment amb calaixos, capsa d'eines, draps i galleda |
| `barrier` | `CV_Barrier` | 2,03 × 1,06 × 0,58 | Barrera de formigó brutalista amb nanses, pintura i ferro exposat |
| `barrel` | `CV_Barrel` | 0,63 × 0,93 × 0,63 | Barril metàl·lic rovellat amb anells i banda de perill |
| `crate` | `CV_Crate` | 0,93 × 0,72 × 0,75 | Caixa de fusta reforçada amb cantoneres, cintes d'acer i etiqueta |
| `rubble` | `CV_RubblePile` | 1,74 × 1,07 × 1,63 | Munt de runa de formigó amb bigues trencades i ferros retorçats |
| `depth_gauge` | `CV_DepthGauge` | 0,36 × 1,46 × 0,09 | Escala limnimètrica de paret amb regletes, agulla groga i molles |
| `chain_hoist` | `CV_ChainHoist` | 0,57 × 1,79 × 0,40 | Polispast de sostre amb cadena, ganxo i bossa (sala de bombes) |
| `fan` | `CV_FanUnit` | 1,20 × 1,29 × 0,48 | Ventilador axial de paret amb carcassa, cinc pales i reixa (túnel de ventilació) |
| `beacon` | `CV_EmergencyBeacon` | 0,31 × 0,39 × 0,45 | Balisa vermella d'emergència amb cúpula i reixa |
| `cable_tray` | `CV_CableTray` | 2,20 × 0,33 × 0,38 | Safata portacables de paret amb mènsules i feix de cables |
| `pipe_run` | `CV_PipeRun` | 2,36 × 0,90 × 0,62 | Feix de tres canonades de paret amb brides, abraçadores i volant |

## Catàleg del búnker (`BK_*`, 27 assets)

| Àlies | GLB | Mides aprox. (Godot X × Y × Z, m) | Ús |
| --- | --- | --- | --- |
| `security_desk` | `BK_SecurityDesk` | 3,16 × 1,86 × 1,00 | Taulell de seguretat de formigó i acer amb mampara de vidre brut, buidó i CRT |
| `locker` | `BK_Locker` | 0,56 × 2,10 × 0,64 | Armariet metàl·lic olive amb reixes de ventilació, pany i xapa |
| `weapon_rack` | `BK_WeaponRack` | 1,66 × 1,77 × 0,55 | Armer de paret/sòl amb quatre fusells, barra de bloqueig i caixes de munició |
| `console` | `BK_Console` | 2,59 × 1,50 × 1,01 | Consola d'operador amb pantalles ambre, sis manòmetres, botons i palanques |
| `operator_chair` | `BK_OperatorChair` | 0,63 × 1,09 × 0,63 | Cadira giratòria de cinc radis amb seient i respatller encoixinats |
| `server_rack` | `BK_ServerRack` | 0,69 × 2,20 × 0,79 | Rack de servidors amb deu unitats, LEDs, reixetes i cablejat posterior |
| `status_board` | `BK_StatusBoard` | 2,44 × 1,72 × 0,28 | Tauler d'estat de paret amb rails, llums verds/ambre/vermells i mapa |
| `inhibitor` | `BK_InhibitorMachine` | 5,20 × 3,07 × 2,25 | **Inhibidor:** nucli ambre, cinc anells vermells, gàbia de nervis, bateries laterals i panell frontal (sense rètol) |
| `generator` | `BK_GeneratorUnit` | 3,04 × 2,70 × 1,30 | Generador dièsel sobre bancada amb radiador, filtre, bateria, quadre i xemeneia |
| `fuel_tank` | `BK_FuelTank` | 2,66 × 1,58 × 1,57 | Dipòsit horitzontal amb boca d'home, indicador de nivell, vàlvula i volant |
| `fuel_barrel` | `BK_FuelBarrel` | 0,63 × 0,93 × 0,63 | Barril de combustible olive amb banda de perill |
| `storage_rack` | `BK_StorageRack` | 2,03 × 2,22 × 0,65 | Prestatgeria metàl·lica amb caixes, bidó, capses, maletins i material |
| `supply_crate` | `BK_SupplyCrate` | 1,09 × 0,54 × 0,64 | Caixa de subministrament militar amb cantoneres, cintes i nanses |
| `ammo_crate` | `BK_AmmoCrate` | 0,55 × 0,44 × 0,36 | Caixa de municions d'acer amb nansa, frontisses, tancaments i banda groga |
| `bench` | `BK_Bench` | 1,86 × 0,97 × 0,66 | Banc de formigó, acer i llistons olive amb respatller |
| `radio` | `BK_RadioUnit` | 0,73 × 1,05 × 0,43 | Ràdio de comunicacions amb altaveu, dial ambre, micròfon espiral i antena |
| `power_box` | `BK_PowerBox` | 0,90 × 1,76 × 0,37 | Quadre elèctric de paret amb portes, disjuntors, pilots i conductes |
| `ceiling_lamp` | `BK_CeilingLamp` | 1,40 × 0,43 × 0,36 | Fluorescent industrial de sostre amb dos tubs, gàbia i suports (origen a sostre) |
| `emergency_light` | `BK_EmergencyLight` | 0,64 × 0,46 × 0,31 | Llum d'emergència de paret de dues òptiques ambre/vermell amb reixes |
| `vent_fan` | `BK_VentilationFan` | 1,12 × 1,21 × 0,50 | Ventilador de conducte amb sis pales, marc i reixa (túnel) |
| `vent_duct` | `BK_VentDuct` | 2,48 × 0,74 × 0,58 | Tram de conducte rectangular amb brides, nervis i tirants (origen a la línia central) |
| `ladder` | `BK_Ladder` | 0,56 × 3,20 × 0,41 | Escala d'acer de manteniment amb franges grogues |
| `cable_tray` | `BK_CableTray` | 2,20 × 0,33 × 0,38 | Safata portacables de paret (compartida amb el clavegueram) |
| `wall_pipe` | `BK_WallPipe` | 2,36 × 0,90 × 0,62 | Feix de canonades de paret amb vàlvula i volant (compartit amb el clavegueram) |
| `rubble` | `BK_RubblePile` | 1,39 × 0,88 × 1,00 | Munt de runa de formigó amb ferros (escala 0,55–0,65) |
| `terminal` | `BK_ControlTerminal` | 1,66 × 1,61 × 0,95 | **Ordinador de control** amb monitor CRT, teclat, pilot d'estat i cablejat |
| `sign_plate` | `BK_SignPlate` | 1,06 × 0,51 × 0,08 | Placa de senyal de paret amb rivets, vora groga i reserva per a `Label3D` |

## Arquitectura Brutalista/Racionalista

### Clavegueram (`clavegueram.tscn`)

- **Estructura:** mateixa planta de joc (galeria principal X −5..+5, Z −30..+32; galeries est i oest; sala de bombes; túnel de ventilació; cul de sac oest) perquè el mapa, les portes i els punts dels gossos no canvien. Fora la volta de canó de totxo: ara és una galeria de **formigó vist** amb llosa de sostre, bigues transversals cada 4,5 m formant cassetons, bigues longitudinals de vora, encavallades xamfrades als angles, pilastres rítmiques, sòcol de pintura verda industrial, línia groga de seguretat, juntes verticals, forats de tirant, voreres de formigó humit, canal d'aigua amb molsa i canonades vistes amb brides a cada tram de paret.
- **Sala de bombes:** plataforma de formigó amb junta perimetral, dues motobombes `CV_PumpUnit`, col·lector `CV_PipeManifold`, quadre de control `CV_ControlCabinet`, peu de vàlvula `CV_ValveStand`, caixa de derivació, caixes, barril, polispast `CV_ChainHoist` i llum de treball.
- **Túnel de ventilació:** marc metàl·lic amb franges de perill, fons fosc, ventilador axial `CV_FanUnit`, llum verda d'advertència i la porta `PortaBunker` cap a `bunker.tscn`.
- **Galeria oest:** lloses de formigó caigudes, bigues partides, ferros retorçats, tres munts `CV_RubblePile`, balisa vermella, caixa de derivació i escala limnimètrica.
- **Boca i sortida:** escala `CV_SteelLadder` (escala 0,94), tapa `CV_HatchCover`, focus de llum freda del carrer i barana de seguretat. L'escala i la tapa són la sortida interactiva cap a `raso.tscn` (`EscalaSortidaElRaso`, `scripts/ladder_hatch_door.gd`); no hi ha portal de formigó ni porta blindada. Al mig del canal s'ha retirat la comporta `CV_SluiceGate` que semblava una porta a la galeria sud.
- **Il·luminació:** vuit llums penjats `CV_HangingLamp` a la galeria principal (alguns intermitents), quatre a les galeries laterals, llums de paret `CV_BulkheadLight`, balises `CV_EmergencyBeacon`, dues claraboies fredes i un llum càlid vora l'escala de gat i la tapa de sortida.

### Búnker (`bunker.tscn`)

- **Estructura:** mateixa planta (túnel Z 8,2..16,2; vestíbul X −8..8, Z −6..8; passadís X −4..4, Z −12..−6; sala de control X −14..14, Z −28..−12; magatzem i sala de generadors laterals) amb **formigó vist**, lloses de sostre, bigues creuades formant cassetons, pilastres, sòcol de pintura olive, línia groga, juntes de formigonat, forats de tirant, juntes de retracció al terra, franges de perill als llindars i canonades vistes. Les obertures tenen **llinda de formigó** (zones de pas lliures) i rètols de placa d'acer amb `Label3D` en castellà (ZONA DE SEGURIDAD, ALMACÉN, GENERADORES i SALA DE CONTROL).
- **Túnel de ventilació:** conducte `BK_VentDuct` penjat del sostre, dos ventiladors `BK_VentilationFan` a les parets, canonades de paret, quadre elèctric, llum d'emergència, marc metàl·lic de la porta `PortaSortidaClavegueram` (cap a `clavegueram.tscn`) i llums de sostre verdoses.
- **Vestíbul de seguretat:** taulell `BK_SecurityDesk`, cadira del guàrdia, sis armariets `BK_Locker`, armer `BK_WeaponRack`, dos bancs `BK_Bench`, caixa de subministrament amb ràdio `BK_RadioUnit`, quadre elèctric, safata de cables, canonades, llums d'emergència vermelles sobre les obertures (s'apaguen en activar l'Inhibidor) i sis llums de sostre.
- **Passadís de control:** quadre elèctric, llum d'emergència, banda de perill davant la porta i dos fluorescents lineals (un intermitent).
- **Sala de control:** màquina `BK_InhibitorMachine` al fons (sense rètol), quatre consoles `BK_Console`, quatre cadires `BK_OperatorChair`, sis racks `BK_ServerRack` a la paret sud, tauler d'estat `BK_StatusBoard` a la paret nord, quadre elèctric, runa, llum d'alarma vermella i sis fluorescents freds. L'ordinador `BK_ControlTerminal` (`inhibitor_terminal.gd`) demana el `paper_contrasenya`; en activar-se, els anells i panells de l'Inhibidor passen de vermell a verd, els llums de la màquina es tornen verds, les alarmes s'apaguen i arrenca el brunzit continu.
- **Magatzem:** cinc prestatgeries `BK_StorageRack`, tres caixes de subministrament, tres caixes de municions, ràdio de sobretaula, dos barrils, quadre elèctric, llum d'emergència i tres llums càlids.
- **Sala de generadors:** dos generadors `BK_GeneratorUnit`, dipòsit de combustible `BK_FuelTank`, tres barrils, escala `BK_Ladder`, runa, quadre elèctric, llum d'emergència i tres llums càlids.
- **Portes de seguretat procedurals:** `BunkerWorld` afegeix quatre `BunkerSecurityDoor` (script `bunker_security_door.gd`) als passos existents: magatzem (X −8,2), generadors (X 8,2), passadís (Z −6,2) i sala de control (Z −12,2). Fan 3,46 m d'ample les laterals i 7,44 m les dues del passadís (alçades 2,66 i 2,71 m), amb marc i fulles de doble batent d'acer PBR (`material_mat`, `steel_dark_mat`, franja `hazard_yellow_mat`), finestres de vidre fosc (`MaterialFactory.make_glass()`), pilot i botó emissiu a cada brancal, i so metàl·lic d'obertura/tancament compartit amb `AmbienceSoundLibrary`. Es construeixen per codi amb `MeshFactory`, no afegeixen cap GLB nou al kit i no les fusiona `StaticBatcher`.

## Proves i auditoria

- `fib/tests/test_brutalist_sewer_bunker.gd` valida els 22 + 27 GLB, materials, colors de vèrtex, escales i orígens, la presència dels materials a `BrutalistMaterialLibrary` (incloent la reutilització de `HeroMaterialLibrary`), la migració de les escenes, els rètols i les àncores de joc.
- `fib/tests/audit_floating_all.gd`: **0 malles flotants** a les 12 escenes (clavegueram 90 malles després del fusionador, búnker 118).
- Validació Blender: 22/22 i 27/27 assets amb 0 n-gons, 0 arestes no-manifold, 0 cares degenerades i volum positiu.
- Suite completa: **629 proves · 629 correctes · 0 fallades** en acabar la sessió.

## Pendent

- Segona passada de desgast (humitats, esquerdes, xapes i brutícia més marcades) i revisió de rendiment dels GLB multi-superfície.
- Substituir els rètols `Label3D` del búnker per plaques en relleu amb text pròpiament modelat si es vol una fidelitat màxima.
