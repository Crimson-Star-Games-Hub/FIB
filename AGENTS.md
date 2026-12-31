# Instruccions del projecte Codename Iberia (abans FIB)

Projecte de joc en Godot 4.6 (GDScript) situat a `fib/`. Estètica art decó negre i daurat, post-apocalíptica.

## Documentació obligatòria (Obsidian)

La carpeta de documentació és `fib/documentation/FIB/`. Tots els fitxers són `.md` pensats per obrir-los amb Obsidian.

**Recordatori permanent: cada sessió en què facis canvis al codi o als recursos del joc HA d'acabar actualitzant la documentació.**

1. **Registre de canvis** → la **descripció del pull request** (i el missatge de cada commit)
   - Hi ha de constar què s'ha afegit/canviat/arreglat/esborrat, per què, quines peces s'han reutilitzat, les proves fetes i les mesures de rendiment, si n'hi ha.
   - **No hi ha cap fitxer de changelog, i no se n'ha de crear cap:** com que totes les branques hi escrivien al mateix lloc, cada PR fusionat deixava els altres en conflicte. Per saber què s'ha fet: `git log` i `gh pr list --state merged`. L'històric antic es recupera tal com diu [Inici.md](fib/documentation/FIB/Inici.md).
2. **Mecàniques** → `fib/documentation/FIB/Mecàniques del joc.md`
   - Si toques una mecànica (atributs, XP, salut, controls, HUD, escena...), actualitza també la secció corresponent d'aquest fitxer perquè reflecteixi l'estat real del codi.
3. No inventis canvis no fets.
4. **Índex** → `fib/documentation/FIB/Inici.md`: tota pàgina nova o reanomenada del vault s'hi ha d'afegir o actualitzar a la mateixa sessió.
5. **Pendents (TO DO)** → `fib/documentation/FIB/TO DO.md`: tot el que l'usuari digui que queda **per a més endavant** s'hi ha d'afegir a la mateixa sessió, amb una entrada breu que expliqui què falta i per què. Quan s'implementi, es marca `[x]`.

La pàgina d'inici del vault és `fib/documentation/FIB/Inici.md`.

## Control de versions (git)

- El projecte ha de viure en un **repositori git**. Feu commits petits i sovints, amb el missatge en català i descriptiu (què i per què).
- **Atenció:** aquest projecte fa servir un directori git separat. El `.git` de `F:\FIB` és un fitxer punter i el repositori real viu a **`D:\FIB.git`**. No esborris ni moguis cap dels dos sense fer una còpia.
- **GitHub:** el repositori públic és **`Crimson-Star-Games-Hub/FIB`** (`origin`, branca `main`). La branca local `master` de `D:\FIB.git` es conserva com a arxiu de l'historial antic (pesa ~4,8 GB i conté assets de prova); la branca `main` és una instantània neta amb un sol commit inicial, sense `fib/assets/Testing/`, `fib/demo/`, vídeos/gravacions de prova ni fitxers temporals. Els dos ordinadors treballen sobre `main`: `git pull --rebase` abans de començar i branques + pull request per als canvis grans.
- Si la comanda `git` no es troba al PATH de la sessió, fes servir la ruta completa `C:\Program Files\Git\cmd\git.exe`.
- Abans de qualsevol refactor gran o esborrat, commit de seguretat.
- **Mai** no es commitegen `.godot/`, exports, captures ni fitxers de sortida. Cada commit ha de deixar el projecte executable i els tests en verd.

## Proves (obligatòries)

- `fib/tests/run_tests.gd` descobreix automàticament qualsevol `test_*.gd` de `fib/tests/`; s'executa amb `run_tests.bat` (Godot headless).
- Tota mecànica nova o canvi de balanç ha d'afegir una suite `test_*.gd` o ampliar-ne una d'existent. Sense prova, el canvi no es considera acabat.
- No es tanca la sessió amb tests en vermell. Si una fallada ve d'un canvi anterior no relacionat, s'ha de documentar a la descripció del PR.
- Els fitxers `tmp_*.gd` de `fib/tests/` són d'ús puntual: s'esborren en acabar la feina.

## Escenes i transicions

- Cada ubicació té **una sola fitxa**, `fib/scripts/locations/<id>.gd`, amb escena, títols, so, plànol, arribades, portals, paleta, llum i decoració. No s'afegeixen taules per ubicació en altres scripts: si cal una dada nova, és un camp de `location_def.gd`. Guia: `fib/documentation/FIB/Afegir una ubicació nova.md`.
- Les rutes `res://scenes/*.tscn` **no s'escampen literals** pel codi: es demanen amb `SceneTransitions.scene_path("<id>")`.
- L'arrel de cada escena fa servir `fib/scripts/location_scene.gd`, o en hereta si té lògica pròpia (`_before_arrival()` / `_after_arrival()`).
- Les transicions són **arribades** (`arrivals`) de la fitxa de destinació, i les portes les demanen amb `arrival_id`; no s'afegeix cap booleà a `GameState` per cada aresta del mapa.
- En afegir una escena nova, cal registrar-ne la fitxa a `location_registry.gd` i la pàgina a l'índex de documentació.

## Entrades i estat

- Les accions de joc es defineixen a l'`InputMap` de `project.godot` amb un nom (`move_forward`, `attack`, `interact`...). Les comparacions literals `KEY_*` només valen per a pantalles d'interfície.
- L'estat persistent del jugador (atributs, salut, inventari, equip, missions, morts) viu **només** a `GameState`; cap escena no en guarda una còpia que hagi de sobreviure a un canvi d'escena.
- Les recompenses de missió **no s'apliquen en completar l'objectiu**: es declaren a `rewards`, el pagador a `reward_giver`/`reward_giver_name` i es cobren amb l'efecte `claim_quest_reward` al diàleg d'aquella persona. Així mai no apareixen objectes ni Vaines "teletransportats" a l'inventari.
- Tot estat persistent s'ha de reiniciar correctament a `start_new_character()` / `clear_dead_enemies()`.

## Cartells i retolació

- Som a **Múrcia (El Raso)**: tots els **cartells físics** de les zones d'El Raso (poble, hospital, església, catacumbes, ajuntament, clavegueram, búnker, motel, platja, cases i fàbriques) han de ser en **castellà**: rètols de paret, plaques d'acer, `Label3D` fixos, cartells de fusta, tanques i similars.
- La interfície, el HUD, els prompts d'interacció, els diàlegs i els títols de transició no són cartells físics i segueixen en català.
- **No s'hi posen cartells que descriguin l'estat evident** (derrubiaments, ascensors espatllats, sales tancades, zones sense accés, etc.): un hospital abans del virus no els tindria i després tampoc no tenen sentit perquè el jugador ho pot inferir veient la runa, les portes o els mecanismes. Si una cosa es pot entendre visualment, no se li posa un cartell que ho digui; només s'hi posen rètols de senyalització i serveis propis de l'edifici (noms de sales, plantes, serveis, adreces o normes permanents).

## Diàlegs i lore

- **Llegeix `fib/documentation/FIB/Guia de diàlegs i lore.md` abans d'escriure o modificar un diàleg.**
- L'Apocalipsi va passar fa **un segle i mig (~150 anys)**. Cap NPC viu del joc principal no pot recordar el món anterior; no el facis parlar com si hi hagués viscut. L'única excepció és la missió introductòria del Banquet, que passa abans del col·lapse.
- **Evita el lore dump:** un NPC només explica lore si el jugador li ho pregunta explícitament. Les missions principals poden contenir lore perquè el jugador les tria, però deixa sempre una part del lore extra darrere de preguntes opcionals.
- Canon d'El Raso: abans manaven els **Vàndalos**; hi van arribar l'**Alcalde** i en **Carlos**, es van carregar la major part de la banda i es van apoderar de la ciutat; ningú no sap qui són de veritat; els pocs Vàndalos que van quedar es van amagar a les afores.
- Cada personatge ha de tenir una veu i un punt de vista propis, i no pot saber més del que li toca.

## Mida i modularitat dels scripts

- Cap script de món no hauria de passar de **~400-500 línies** ni de contenir tota la construcció de l'escena: ha d'orquestrar mòduls i *builders* reutilitzables (patró d'`art_deco_builder.gd` / `prop_dresser.gd`).
- Els valors de balanç van a **constants a dalt del fitxer** (com `Combat` o `Health`), mai com a números màgics dins de funcions.
- Si un fitxer existent ja s'ha fet massa gran, els canvis nous s'extreuen a un mòdul nou en lloc d'engrandir-lo més.

## Neteja i assets

- Res de fitxers de treball a l'arrel del projecte: sortides, captures i registres van a una carpeta temporal ignorada pel control de versions.
- Els assets externs nous es documenten amb ruta, llicència i mida, i se'n conserven els `.import` i `.uid`.
- No s'esborren ni es reanomenen recursos de l'usuari sense comprovar abans que cap escena ni script no els fan servir.

## Convencions

- El codi i la documentació s'escriuen en **català** (comentaris, noms visibles i docs).
- Constant de balanç → majúscules amb guions baixos; variables/mètodes → snake_case de Godot.
- Mantén els fitxers `.uid` de Godot quan moguis orenis scripts.

## Reutilització de codi (obligatori)

**Abans d'escriure res de nou, busca si ja existeix.** Sempre s'ha d'intentar reutilitzar el codi, escenes i recursos que ja hi ha al projecte abans de duplicar-ne la funcionalitat.

1. **Cerca primer.** Revisa `fib/scripts/`, `fib/scenes/`, `fib/shaders/` i `fib/addons/` (amb `grep` pel nom o el símbol) per comprovar que no hi ha ja una funció, escena o recurs que faci la feina. Si n'hi ha una de semblant, reutilitza-la o amplia-la.
2. **Generalitza en lloc de copiar.** Si cal una variant, extreu la part comuna (funció, escena, `class_name` o recurs) i fes que tots dos usos en depenguin. El copy-paste que després divergeix no és acceptable.
3. **Amplia, no reinventis.** Afegeix paràmetres o modes a la peça existent quan sigui raonable; només crea'n una de nova si la reutilització faria la peça existent massa complexa o trencaria altres usos. En aquest cas, deixa un comentari breu al codi explicant per què.
4. **Peces de referència** (consulta-les sempre que vingui al cas i amplia aquesta llista quan n'hi hagi de noves):
   - `MaterialFactory` → tots els materials PBR.
  - `ZfightGuard` → detecció de cares coplanars/z-fighting; `SurfaceLift` → separació de profunditat de cada material (tota biblioteca de materials nova hi ha de passar); `RasoStreetDetails` → vores, voreres i passos d'aigua.
  - `RasoPilotZone` → models, parets i terres nous d'El Raso (paviments amb `paving.gdshader`, cotxes, façanes de colors i `paint_yard()` per als contenidors); `RasoYards` → herba dels solars; `RasoHouses` → tipus, colors, col·lisions i portes de les cases; `RasoFacadeDresser` → cables elèctrics.
  - `ReservaAssets` (`spawn()`, `find()`) + `ReservaMaterialLibrary` (`MAT_Rv*`) → kit de peces ja fetes i encara sense lloc (mobles, vehicles, rètols, plantes, runa, objectes...). **Abans de modelar res, mireu el catàleg** (`fib/documentation/FIB/Catàleg dels assets de reserva.md`). Les fonts i els ajudants per família (`res_*_lib.py`) són a `assets/models/reserva_source/`; `tools/reserva_check.gd`, `reserva_showroom.gd` i `reserva_catalog.gd` comproven, fotografien i cataloguen.
  - `FurnitureMaterialLibrary` (`MAT_Fn*`) i `assets/models/furniture_source/` (`furn_lib.py`) → materials i generador dels mobles de les cases i de l'equipament de l'hospital, de l'església, l'ajuntament, el motel, el mercat i les fàbriques.
  - `ChurchFinishes`, `TownHallFinishes`, `MotelFinishes`, `MansionFinishes`, `FactoryFinishes`, `pilot_room_kit.py` i `pilot_deco_kit.py` (art déco) → acabats i peces d'obra (folres, arrambadors, cornises, sostres) dels interiors d'El Raso i de la mansió. `pilot_catacumbes_inside.py` hi afegeix voltes i arcs de dovelles (`vault`, `stones`, `portal`) i `furn_bones.py`, ossos i calaveres. `SewerFinishes`, `BunkerFinishes` i `pilot_concrete_kit.py` → formigó encofrat del clavegueram i del búnker. `PlatjaTerrain` + `GroundMaterial` (`ground_blend.gdshader`: vora mullada, roderes, sorra desaturada) → terrenys naturals; `CoastMaterialLibrary`, `pilot_coast.py` i `pilot_ship.py` → obra de costa i vaixell. `GroundMesh.patch()` → malla i col·lisió de terreny per funció d'alçada; `furn_camp.py` → troncs, xapa, draps, cordes i pneumàtics.
  - `RasoExits` → traçat dels camins d'El Raso passada la sortida (portals i passadís del bosc): cap camí no pot acabar on hi ha el trigger. `MudMarks` → taques i roderes de fang amb la vora esvaïda. `furn_pickups*.py` + `paint_item_prints.gd` → objectes solts i les seves etiquetes: tot objecte nou de l'inventari hi necessita el seu model.
  - `CasaRasoFinishes` → acabats de les cases, material de rajoles (`tiles()` amb `interior_tiles.gdshader`) i vidre de finestra segons l'hora; `HospitalFinishes` → pintura, sòcol, terres, cel ras de plaques i cortines de l'hospital.
   - `MenuStyle` → estils d'interfície 2D i menús, amb etiquetes, separadors i espais. `UiTheme` → tema global (Barlow i Limelight); si es toca, cal regenerar-lo amb `tools/build_ui_theme.gd`. `MenuBackdrop` → fons 3D del menú. `HudLayout`, `HudVisibility` i `HudCrosshair` → blocs del HUD, quan es veuen i punt de mira.
   - `DialogueCamera` → pla de qui parla. `ItemModel` → model 3D i icona de cada objecte; `ItemPreview` → aparador 3D que gira; els models surten de `furn_pickups*.py` (`furniture_source/`). Tot objecte nou hi necessita model i icona (`tools/render_item_icons.gd`).
   - `Combat`, `Health`, `CharacterStats`, `Attribute` → balanç, mal, salut i atributs.
   - `Perception` (estats, con de visió), `NoiseEvents` (sorolls), `Stamina` (resistència), `ShotModel` (dispersió i perdigons) i `PlayerAttack` → sigil i combat del jugador; la percepció dels NPCs és a `npc_awareness.gd`.
   - `combat_director.gd` (torns d'atac), `npc_tactics.gd` (com lluiten NPCs i acompanyants), `dog_pack.gd` (gossos) i `combat_barks.gd` (crits) → combat dels altres; un atac nou anuncia el cop i fa el mal a l'impacte.
   - `MutantBear` + `bear_fight.gd` (decisions, sense física: es prova sola) + `BearModel` → ós; `creature_fur.gdshader` → pelatge per capes de qualsevol criatura; `fuse_union()` de `build_cow.py` → fusió de volums. Fonts a `assets/models/bear_source/`.
   - `CharacterAnimator` + `character_gait.gd`, `character_motion.gd`, `character_*_poses.gd`, `character_grip.gd` i `limb_ik.gd` → moviment dels personatges per capes; una postura nova va al mòdul que li toca i es revisa amb `tools/animation_showroom.gd`. `human_ragdoll.gd` → caigudes amb física; `dog_look.gd` → mirada i inclinació dels gossos.
   - `CharacterLooks` (cara, pell, cabell), `CharacterBuild` (complexió), `CharacterWardrobe` (capes de roba i sabates), `GearLibrary` + `CharacterGear` (armadures, cascos i màscares), `CharacterFabrics` (materials `FAB_*`) i `CharacterVariety` (què porta cada rol; `ghoul` → pell de Ghoul, `wear` → roba sense estrips) → aspecte dels personatges; es revisa amb `tools/character_showroom.gd`. Generadors a `assets/models/characters_source/`: `cloth/` (patrons i simulació de tela), `gear/` (`gear_kit.py`), `hair/`, `face_shapes.py`, `add_face_expressions.py`, `skin_bake.py` i `glb_edit.py`.
   - `Faction`, `FactionRelations` (`GameState.relations`) i `CharacterScreen` → faccions, relacions -100..+100 i pantalla del personatge (C).
   - `CrimeWatch` (testimonis) i `CrimeLog` (`GameState.crimes`) → recerca, multa i perdó de cada facció; `ActorMemory` → ferides i lloc dels vius persistents; `Rest`/`RestBed` → dormir.
   - `Accessibility` (`GameSettings.access`), `AccessibilityOptions` i `SoundCues.notify()` → accessibilitat, dificultat i avisos visuals; tot so important nou ha d'avisar amb `SoundCues`, i cap informació no pot dependre només del color.
   - `XpRewards` → experiència que no ve de lluitar; `SkillLock` → panys amb habilitat (`_locked()` a `LootPropCatalog`); `DoorLock` (`scripts/locks/`, `door.lock`) → portes amb clau o que es forcen amb el minijoc (`LockPickPuzzle` les regles, `LockPickView` el dibuix, `LockPickScreen` la pantalla), i `MotelLocks` → panys del Motel; només tenen clau les portes imprescindibles per a una missió; `Digestion` (`GameState.digestion`) → menjar que cura a poc a poc.
   - `Sentinel`/`sentinel_spawner.gd` → màquines enemigues; `raso_government.gd` → què canvia segons qui governa; encàrrecs secundaris a `fib/quests/` (`start_on_item`, `fail_on_flags`; als diàlegs, `take_item` i `reward_pending`); `StaticBatcher.KEEP_META` → peces que han de canviar de material en joc; `DistrictShadows` → ombres de tot un districte en poques malles, després de fusionar.
   - `Origin` → origens de personatge, avantatges inicials i missió de l'origen.
   - `Inventory`, `ItemDB`, `ItemDef`, `ItemPickup`, `LootContainer` → objectes, inventari i botí.
   - `WeaponCatalog`, `WeaponModCatalog` → armes basades en armes reals: estadístiques, modificacions i desmuntatge en taules.
   - `FirstPersonArms` + `build_weapon_grips.py` → mans del jugador a cada arma; tota arma nova hi necessita la seva postura. `FirstPersonReload` + `weapon_magazines.py` → carregador, munició i tambor de la recàrrega. `WeaponMechanism` → corredora, forrellat i altres peces mòbils. `SpentCasings` → beines.
   - `BuildZone`, `BuildCatalog`, `BuildCosts` i `BuildState` (`scripts/building/`, `GameState.building`) → mode de construcció: tota zona nova es crea amb `BuildZone.create()` i tota peça nova és una fila del catàleg. Guia: `fib/documentation/FIB/Construcció.md`. `BuildPiece.tint_material()` → capa de color per sobre d'un model sense que `SurfaceLift` la tapi.
   - `ImpactEffects` (pols, espurnes, sang, forats, fogonada i fum), `ImpactSurface` (nom de material → superfície; tot material nou hi ha d'encaixar) i `VisibleMeshes` (punt i material visibles més enllà de la col·lisió) → impactes. `CharacterFace` + `add_face_expressions.py` → parpelleig i boca. `npc_presence.gd` → què mira cada NPC i terra sota els peus; `character_motion.gd` hi gira el cap i posa els peus, i `CharacterGaze` mou els ulls; `GroundProbe` → alçada del terra visible; `VoiceMouth` → boca segons la veu gravada.
   - `ComputerTerminal` (`attach()`, `run_action()`) + `terminals/<id>.json` i `TerminalScreen` (`hud.open_terminal()`) → ordinadors amb pantalla retro: tot ordinador nou és un fitxer JSON, i **les entrades de lore les escriu l'usuari, no la IA**. Guia: `fib/documentation/FIB/Escriure als ordinadors.md`.
   - `NPC`, `Enemy`, `Door`, `QuestTrigger` → base per a personatges i interactius nous (hereta'n en lloc de reescriure'ls).
   - `npc_factory.gd` i `npc_roster_spawner.gd` → tots els NPCs es creen amb una fitxa; cap altre script no fa `NPC.new()`. Guia: `fib/documentation/FIB/Afegir un NPC nou.md`. `npc_lod.gd` → freqüència segons la distància.
   - `npc_routine.gd`, `npc_seat.gd`, `npc_hostility.gd`, `npc_tactics.gd`, `npc_presence.gd`, `npc_companion.gd`, `npc_fear.gd`, `npc_body.gd`, `npc_corpse.gd` i `npc_interaction.gd` → comportament dels NPCs per mòduls; `npc.gd` només té l'estat compartit, el bucle principal i l'API pública. No s'hi torna a afegir comportament.
   - Autoloads `GameState`, `GameSettings`, `QuestManager`, `DialogueManager`, `LoadingScreen` → estat global, configuració, missions, diàlegs i càrrega.
   - `LocationRegistry`/`LocationDef` (`fib/scripts/locations/`), `location_scene.gd` i `district_world.gd` → fitxa única de cada lloc, escena base i base dels districtes exteriors.
   - `MapScreen` (`MAPS`, que surt de les fitxes), `SceneTransitions` (`scene_transitions.gd`), `WorldBuilder`/`SacredBuilder` (`world_builder.gd`/`sacred_builder.gd`), `art_deco_builder.gd`, `prop_dresser.gd` i `scenes/post_process.tscn` → mapa, transicions, construcció del món, decoració i post-processat.
   - `HeroMaterialLibrary`/`BrutalistMaterialLibrary`/`RasoMaterialLibrary` + `hero_pbr.gdshader`, `MansionAssets`/`BrutalistAssets`/`RasoAssets`, `HospitalShell`/`HospitalProps`, `ClavegueramShell`/`ClavegueramProps` i `BunkerShell`/`BunkerProps` → kits hero fets a Blender, materials PBR i arquitectura/props dels interiors i exteriors Brutalista/Racionalistes.
   - `CityKit` (`spawn`, `paint`, `vary`, `anchors`) + `CityMaterialLibrary` (`MAT_Kc*`) i `assets/models/ciudad_kit_source/` (`kit_lib.py`, `city_parts.py`) → 177 peces d'exterior `KC_*` per a zones noves, amb col·lisions i ancoratges al catàleg. **Abans de modelar un edifici, un vehicle o mobiliari urbà nou, mira'l a `tools/city_kit_gallery.tscn`.** Els edificis de Ciudad Caos no surten d'aquí, sinó de les taules de `caos_facade_kit.gd`.
   - `CityKit.KITS` + `CityStyleMaterials` i `assets/models/ciutats_source/` (`ciutats_parts.py`, `<prefix>_parts.py`, `paint_ciutats.py`, `README.md`) → 298 peces de les ciutats (`GRX_`, `VLC_`, `MZ_`, `ZGZ_`, `BCN_`) i de les faccions (`CDE_`, `HOR_`, `TEC_`, `SCO_`). **Mireu primer `Catàleg dels kits de ciutats.md`**; en afegir-ne, regenereu-lo amb `tools/city_kit_catalog.gd`. `coplanar.py` separa les cares coplanars de cada peça.
   - `scripts/ciutats/` (`maqueta_world.gd`, `maqueta_check.gd`) + `maqueta_<id>.gd` → una ciutat futura és només una taula de dades. **`maqueta.bat <id>`** en troba els defectes (peces que floten, es claven o tapen portes) i en fa captures. Guia: `Guia per muntar les ciutats.md`. Interiors: `maqueta_interior.tscn`. Una ciutat es fa jugable amb una fitxa que hereta de `ciutat_def.gd` (exemples: `granada.gd` i `zaragoza.gd`; interior: `zaragoza_asamblea.gd`) i els camps `SORTIDES` i `DESCOBREIX`; les cinc ja hi són i ho comprova `test_ciutats_jugables.gd`. Les fites que descobreixen una ciutat des d'un districte són files de `CITY_LANDMARKS`. **Cada ciutat és el centre d'una província del mapa global** (`PROVINCES` a `provincial_map_data.gd`), mai un lloc de la de Ciudad Caos.
   - `caos_facade_kit.gd` (edificis de Ciudad Caos des d'una fitxa de dades), `caos_*_blocks.gd` (fitxes de cada districte), `caos_landmarks.gd`, `caos_skyline.gd` i `caos_river.gd` → tot edifici nou de Ciudad Caos és una fila d'aquestes taules. Els acabats els posa `caos_facade_detail.gd` a partir d'una taula d'aspectes (`caos_ensanche_looks.gd`, `caos_arrabal_looks.gd`, `caos_casco_looks.gd`, `caos_estacion_looks.gd`): estils a `caos_facade_materials.gd`, peces a `caos_relief_*.gd`, `caos_shopfront.gd`, `caos_roofscape.gd` i `caos_facade_life.gd`, malles a `caos_facade_mesh.gd`, rètols a `caos_signs.gd` i arbres i horts a `caos_plants.gd`. Carrers: heretar de `caos_street.gd` (paviments, vores, escocells, cotes i fanals de ferro). Obra de xapa, lones, bombetes i parades: `caos_scrap.gd`. Horta i serra de fons: `caos_horta.gd`. Obra de pedra (carreu, arcs, columnes, cornises, estàtues, teulades, ruïnes, pilastres de maó i peces tornejades sobre qualsevol eix): `caos_stonework.gd`. Ferrocarril: `caos_estacion_tracks.gd` (vies, semàfors i telègraf) i `caos_estacion_wagons.gd` (vagons per taula). Riu i pont: `caos_river.gd` i `caos_river_bridge.gd`. `test_caos_volums.gd` comprova que tot continuï accessible a peu; l'executor no espera les proves amb `await`.
   - `scripts/travel/`: `Caravan` (preu, hores i sortida d'un viatge entre capitals), `TravelInfo` (què en diu el mapa) i `TravelDiscovery` (com es descobreix un lloc: efecte `discover_location`, condició `knows`, `discovers` a converses i a `ItemDef`). La parada de cada capital és el camp `caravan` de la fitxa. `ProvincialMapData.distance_km()` → distàncies. Vehicles: tipus nou = fila de `VehicleCatalog` (amb `found`, on s'aconsegueix, i l'efecte de diàleg `give_vehicle`); `VehicleState` (`GameState.vehicles`) en desa lloc, litres i maleter, `RoadTrip` calcula el viatge i `VehicleYard` els posa a l'escena. **Tota destinació nova d'un vehicle necessita el camp `parking` a la fitxa**, en un punt on s'arribi a peu. `FreeTravel` → viatges de prova del menú de trampes. `Journey` (un viatge en curs: cap script no crida `depart()` pel seu compte), `RoadLog` (`GameState.road`, sort i esdeveniments vistos), `TravelScreen` + `TravelMarker` (animació), `ChoicePanel` (text amb respostes), `RoadsideScreen` (panell de la vora de la carretera) i `TravelEvents` → esdeveniments del camí: **un de nou és només un JSON a `travel_events/`**. Guia: `fib/documentation/FIB/Escriure esdeveniments de viatge.md`. Escenes de carretera (`scripts/travel/road/`): **una de nova és una taula `carretera_<id>.gd`** i una resposta amb `scene`; `RoadTerrain` (coordenades al llarg de la carretera), `road_world.gd` (peces, focs i natura), `RoadEncounter` (enemics i aliats) i `RoadTruck`. Un objecte que els enemics armats han d'atacar va al grup `defended`; els NPCs amb la mateixa `colla` s'avisen; `spawn()` de `mutant_dog_spawner.gd` i `sentinel_spawner.gd` posen un enemic sol; `CiutatDesgast.multi()` → moltes còpies d'un model. Llocs habitats de la carretera: claus `OBERT`, `GENT`, `ESPLANADA`, `PERMIS`... de la taula (`carretera_supermercat.gd` n'és l'exemple); `LootContainer.stealing` → botí amb amo. `StrandedVehicle` (`stranded_vehicle.gd`) → vehicle espatllat que es fa teu amb un diàleg narrat (`found.dialogue` del catàleg). **Un aparcament nou (`parking`, `parking_more`) es comprova amb `tools/parking_check.gd -- <lloc>`.** `TrainLine` + `TrainCar` (camp `train` de la fitxa) → tren; `Caravan.quote()` → preu i hores de qualsevol passatge. Una sortida a peu que costi el mateix que des del mapa és `road_to` a `scene_exit_trigger.gd`. La gent d'una ciutat de taula és un spawner al camp `people` de la fitxa (`granada_spawner.gd` n'és l'exemple). `DialogueScreen.choice_button()` → botó d'una resposta, amb control o sense.
   - `LookTarget` (`look_target.gd`) → base de tot objecte que es mira i es fa servir amb [E] (llits, vehicles, dipòsits, lona): hereta'n i escriu només `interact()`.
   - `ZoneAudio` (`zone_audio.gd`) + camp `soundscape` de la fitxa → so de qualsevol lloc per punts i hores; sons nous sense llicència amb `tools/make_caos_sounds.gd`. `test_caos_mapes.gd` → plànols contra col·lisions reals. `DistrictShadows.limit_light()` → tot llum exterior amb ombra.
   - `AnimatedScreens` (`SCREENS`, `panel()`, `isolate()`) + `ScreenPages` + `animated_screen.gdshader` → imatge en moviment de monitors, ordinadors, televisors i visors: tot model nou amb pantalla és una fila de `SCREENS`. Es revisa amb `tools/screen_showroom.gd`. Guia: `fib/documentation/FIB/Pantalles animades.md`.
   - `FeinaAPart` (`fes()`, `llegeix()`, `comenca()`, `tic()`) → càlcul i lectura de models en un altre fil. **Mai `load_threaded_request()` ni `WorkerThreadPool` directament:** diversos models llegits alhora corrompen la memòria a Godot 4.6 i el joc es tanca més tard, en qualsevol altre lloc. Una feina repartida en fotogrames espera `FeinaAPart.tic()`, no `process_frame`, i plega si `FeinaAPart.tancant`: si no, sortir del joc en aquell moment el fa petar. `WorldSlices` → fusió repartida en fotogrames. `scenes/maquetes/maqueta_lloc.tscn` → escena base d'un districte sense jugador ni HUD.
   - `StaticBatcher` → fusió de peces estàtiques; els nodes que canvien de visibilitat durant la partida s'han de marcar amb `StaticBatcher.DYNAMIC_META`. `ShadowProxy` → ombra simplificada de les peces pesants (la crida `StaticBatcher`).
   - `RasoGasolinera`, `raso_world.gd` i els mòduls del Motel (`motel_world.gd`, `motel_props.gd`, `motel_room_props.gd`) → mercat de la vella gasolinera i interior del Motel.
5. **Documenta la reutilització.** Quan aprofitis una peça existent, indica-ho a la descripció del PR.

## Mapa

El mapa (tecla M) ha de correspondre **sempre a l'escena on és el jugador** (`scenes/main.tscn` = mansió, `scenes/game.tscn` = hospital). Els plànols viuen al camp `map` de la fitxa de cada ubicació (`fib/scripts/locations/<id>.gd`).

- Si un canvi és **estructural** (sales noves, parets que divideixen espais, canvis de planta, escales, límits del món), actualitza també el mapa i la documentació (`Mecàniques del joc.md`).
- Si el canvi és només **decoració o afegir un moble**, no cal tocar el mapa.

## Estàndards visuals (obligatoris)

Sempre que es generi codi, una escena o un material nou, cal complir aquests estàndards per evitar l'aspecte "cartooney" o de baixa qualitat:

1. **Materials PBR, mai colors plans.** Fes servir `MaterialFactory` (`fib/scripts/material_factory.gd`): genera albedo amb soroll, `normal_texture` i `roughness_texture` amb `FastNoiseLite`. Si un material ha de ser específic, afegeix-hi igualment aquestes tres textures. No deixis cap `StandardMaterial3D` amb només `albedo_color` (les interfícies 2D i els emissors purs de llum en són l'única excepció).
2. **Il·luminació atmosfèrica.** Ombres suaus als `DirectionalLight3D` (`shadow_enabled = true`, `shadow_blur` > 1), SSAO/SSIL actius a l'`Environment`, paleta desaturada i tone mapping cinematogràfic: `tonemap_mode = 3` (ACES), `tonemap_exposure` al voltant d'1.0 i `tonemap_white` alt (6.0) per no cremar els blancs. Es pot reforçar amb `adjustment_enabled`, `adjustment_saturation` < 1.0 i un `adjustment_contrast` suau.
3. **Post-processat retro/liminal.** Cada escena 3D ha de tenir el `WorldEnvironment` amb boira horitzontal (`fog_enabled`, i si és possible `volumetric_fog_enabled`), glow suau (`glow_enabled`, `glow_intensity` ≤ 0.5, `glow_bloom` ≤ 0.1, `glow_hdr_threshold` ≥ 1.0) i la instància `fib/scenes/post_process.tscn`, que aporta la vinyeta fosca dels marges. La vinyeta va en una `CanvasLayer` per sota del HUD.

En crear una escena 3D nova, copia aquesta configuració de `scenes/main.tscn` / `scenes/game.tscn` / `scenes/raso.tscn` i afegeix-hi el node `PostProcess`.

4. **Exteriors.** El node `SkyWeather` hi porta `open_air = true`: el sol, l'ambient i la boira surten d'`OutdoorLight` (`fib/scripts/outdoor_light.gd`) segons l'hora. Els valors de l'`Environment` hi queden sense efecte; s'ajusten a les constants d'aquell fitxer, no escena per escena.

## Creació d'animals i criatures (obligatori)

Referència canònica: la vaca de `fib/assets/models/cow_source/` (`build_cow.py`, `prepare_cow_textures.py`, `README.md`), `fib/scripts/ranch_cow_model.gd` i `fib/tests/test_raso_ranch.gd`. La resta d'animals (gossos, aus, altres quadrúpedes...) han de néixer amb aquest mateix nivell de qualitat **a la primera**, no després de diverses passades.

1. **Superfície contínua amb Remesh Voxel, mai primitives visibles.** El tronc, coll, cap, morro, potes, espatlles, anques, pit, papada, mandíbula i arrel de la cua es modelen com a volums tancats (lofts de secció el·líptica variable i el·lipsoides de múscul **només** com a farciment intern) i es fusionen amb un `REMESH` en mode `VOXEL` (grandària de voxel adaptada a l'escala; ~0,018 m per a un animal d'1,5 m), seguit de `SMOOTH` (factor ~0,6, 5 iteracions), `DECIMATE` (`COLLAPSE`, ~20-25k tris de base) i un `SMOOTH` final suau. La malla base resultant porta **un sol material de pell/pèl**; no s'hi fan talls de material per cares (les vores de triangle dentades es veuen).
2. **Prohibit que es notin les formes geomètriques.** Res de boles, ovals ni cilindres enganxats a la vista (cap, musell, ulls, narius, braguer, potes, cua o peülles). Els detalls que no es fusionen han de ser formes orgàniques:
   - **Potes:** loft continu amb genoll, garró i grossa; la primera anella queda dins del tronc fusionat perquè la pota hi brolli sense costura ni múscul sobreposat.
   - **Peülles:** cada peülla són **dues ungles en falca** de superel·lipse arrodonida (power ~0,85-0,95), separades per la cleft, més estretes a dalt i amb la part superior amagada dins la pota. Mai blocs ni ovals negres.
   - **Cua:** loft prim i corbat amb arrel integrada al garró; el floc és un manyoc central allargat amb **15-30 brins fins corbs** que pengen, no un oval amb dits ni pues rígides.
   - **Braguer/ubra:** loft lobulat fusionat o encastat suaument amb mugrons corbs i arrodonits a part; res d'un oval solt.
   - **Orelles:** fulla de dues capes (pell a fora, rosat a dins) enrotllada en un pla creïble; no dues el·lipsoides.
   - **Banyes:** tubs corbs de 5-7 punts amb radi decreixent; no cons rectes.
   - **Ulls:** ametlla petita encastada (marró fosc, no negra brillant) amb parpelles fines de la mateixa pell, gairebé a ran de superfície. Res de boles negres sortints.
   - **Narius i morro:** el morro forma part de la malla fusionada amb el pèl; els narius són **fenedures corbes i fines** projectades sobre la superfície amb `closest_point_on_mesh`, no dos ovals negres. Si cal una zona de pell nua al musell, ha de ser una funda o pegat que segueixi la corba del morro i s'hi encasti suaument, mai una bola, un disc gruixut o un musell de porc enganxat.
3. **Textures PBR i triplanar.** La pell/pèl ha de ser una textura **periòdica i sense costura** (soroll FFT periòdic, taques blobs amb `wrap` i `blur` periòdic; no `ImageFilter.GaussianBlur` sobre la vora) incrustada al GLB (`.import` amb `gltf/embedded_image_handling=2`). A Godot, el material de pell s'ha de projectar en **triplanar d'espai local** des del script del model (`StandardMaterial3D`: `uv1_triplanar = true`, `uv1_triplanar_sharpness = 2.0`, `uv1_scale` i `uv1_offset` ajustats a la mida, com a `RanchCowModel._prepare_materials`). Els detalls petits poden usar projecció de caixa. Cada material té albedo, normal i rugositat PBR; res de colors plans.
4. **Esquelet i pesos explícits.** Mantén una nomenclatura clara (`Root`, `Spine`, `Chest`, `Neck`, `Head`, `EarL/R`, `Tail1-3`, i `*_Upper`/`*_Lower`/`*_Hoof` per pota). Els pesos de la malla fusionada es calculen per posició: cadena `Spine`→`Chest`→`Neck`→`Head` segons l'eix longitudinal, i influència suau de la pota més propera segons distància horitzontal i alçada; els detalls es lliguen a l'os que toca. No depenguis d'*automatic weights*. Accions mínimes: `Idle`, `Walk`, `Graze` (si escau) en bucle i `Death` d'un sol cop amb la pose final mantinguda; ajusta els ossos quan canviïn les proporcions.
5. **Comprovació obligatòria abans de donar-ho per bo.** Genera amb Blender headless, importa a Godot i fes captures amb llum neutra forta **i** a l'escena real (capvespre) de cos sencer, primer pla del cap, potes i darrere. Mira-les: no hi pot haver costures de remesh, bonys, ovals negres, potes-cilindre, cua-oval ni musell-porc. Reprodueix `Walk`, `Graze` i `Death` des del `AnimationPlayer` en moments clau i comprova que el coll, les potes i la cua es deformen sense estrips ni autointerseccions; no n'hi ha prou que l'acció existeixi. Afegeix o amplia el `test_*.gd` per cobrir animacions, textures incrustades i triplanar, i actualitza el `README.md` de la font, la pàgina de documentació de la zona i `Mecàniques del joc.md`.
6. **Pressupost i neteja.** Un animal hero ha de quedar voltant dels 20.000-35.000 triangles (~2-3 MB de GLB) i conservar el generador, les textures font i els `.import`/`.uid`; res de fitxers temporals ni sortides a l'arrel. Reutilitza els ajudants i el patró de `build_cow.py` abans d'escriure'n un de nou.

## Cares coplanars i z-fighting (obligatori)

Cap peça pot compartir un pla visible amb una altra peça (ni amb una altra cara del mateix prop) si tenen materials o UVs diferents: les textures parpellegen i surten artefactes com la «pinya» que feien els casquets dels bolards sobre el formigó.

- **Encasta o separa els volums.** Si un tap, una vora, una reixa, un marc o un paviment s'ha de tocar amb una altra peça, o bé s'encasta uns mil·límetres dins l'altra (com el casquet d'acer del bolard, que tapa 2 cm el cap del cos de formigó) o bé deixa les cares a cotes diferents (mínim ~1 mm). Mai dues cares superiors (o laterals) al mateix pla amb materials diferents.
- **No superposis dues làmines planes al mateix nivell.** Els decals i marques viàries ja tenen el seu propi offset; les llosanes, vores, voreres i canals han de tenir cadascun la seva cota.
- **Eina i test:** `ZfightGuard` (`fib/scripts/zfight_guard.gd`) detecta triangles coplanars que es trepitgen; `fib/tests/test_zfight_guard.gd` l'aplica als bolards, carrers, vores, voreres, passos d'aigua i passeig d'El Raso, i `fib/tests/audit_zfight.gd` fa l'auditoria general: el total `VISIBLES` ha de ser 0. `SurfaceLift` és la xarxa per al que ja està construït, no una excusa per apilar cares. Si surt algun `VISIBLE` entre dos materials de la mateixa família, regenereu la taula de torns amb `tools/build_surface_lift_orders.gd`. Qualsevol prop nou amb volums apilats (taps, reixes, marcs, baranes, voreres) s'ha de comprovar amb `ZfightGuard` o afegir-se al test abans de donar-lo per bo.
- **Vores i transicions urbanes:** les voreres han de quedar elevades respecte de l'asfalt amb una vora de pedra pròpia (vegeu `RasoStreetDetails` i `RasoPromenade`), i els passos d'aigua/reixes han de respectar les mateixes regles de cotes.

## Col·locació d'assets (obligatori)

En col·locar qualsevol asset, decoració, rètol, moble o element de paret cal ser molt curós perquè el món no sembli trencat ni encastat:

- **Mai no se superposen assets dins d'altres assets.** No es col·loquen mobles, runa, caixes, armaris, vehicles, fanals ni decoració dins d'una paret, un pilar, un altre moble o un altre prop, ni se n'instancien dos al mateix lloc. Cal comprovar l'AABB real del model (els GLB tenen orígens i volums desplaçats respecte de la mida nominal) i deixar marge suficient.
- **Les portes i obertures sempre han de ser transitables.** Cap banc, taula, caixa, runa, paret, aparador ni col·lisió no pot quedar dins l'obertura d'una porta, d'un passadís de pas o d'una connexió entre sales. Les portes interactives han de poder obrir-se i, si no són de transició, el jugador ha de poder travessar-les.
- **Res no es penja de les finestres: tot va sobre paret sòlida.** Rellotges, televisors, quadres, rètols, aplics, armaris de paret, panells i qualsevol element de paret s'han de muntar sempre en un tram de paret sòlid, sense envair finestres, marcs, portes, pilastres, cantonades ni rètols existents. Els radiadors i altres elements baixos no poden trepitjar el marc de la finestra.
- **Llums i rètols no es poden tocar.** Cap llum, aplic, làmpada, fanal, lluminària ni el seu suport no pot quedar dins, darrere o encavalcat amb un rètol, placa, cartell, quadre o panell (tampoc a la mateixa franja de paret). Deixa-hi sempre un tram de paret lliure amb marge suficient, i comprova-ho amb `fib/tests/audit_light_signs_all.gd`, que recorre totes les escenes i compara l'AABB de cada rètol amb l'AABB de cada llum o peça d'enllumenat. Cal executar-lo quan es moguin llums o rètols i no deixar cap `LLUM-DINS-RETOL` sense corregir.
- **Les cortines i les teles de paret van per davant del mur, mai dins.** `HeroDressing` penja `HE_ClothDrape` a `CLOTH_BACK_EXTENT * escala + CLOTH_WALL_MARGIN` del pla de paret perquè cap plec del darrere no entri al mur, i el vent de `hero_pbr.gdshader` només les empeny cap a la sala. Les malles dels props decoratius mòbils (`hero_dressed`) van a la capa visual 2 (`DecalDresser.DECOR_SKIP_LAYER`) perquè cap `Decal` no s'hi projecti a sobre, i `DecalPass` esquivà l'AABB de les cortines perquè cap cartell ni pintada no hi quedi darrere ni encavalcat. `fib/tests/audit_curtains_posters_all.gd` ho comprova a totes les escenes (`CORTINA-CARTELL`); cal executar-lo quan es moguin cortines, decals o `HeroDressing`/`DecalPass`.
- **Comprovar-ho abans de donar-ho per bo.** Els carregadors de kits (`MansionAssets`, `RasoAssets`, `BrutalistAssets`, `FactoryAssets`, `CatacumbesAssets`, `HeroExtraAssets`) marquen l'embolcall amb el metacamp `fib_asset`; l'auditoria `fib/tests/audit_overlaps_all.gd` recorre les escenes, detecta props encavalcats, props dins l'estructura i portes bloquejades. Cal executar-la quan es moguin props i no deixar encavalcaments nous sense corregir. `fib/tests/audit_floating_all.gd` troba el que no toca ni paret, ni sostre, ni terra: ha de donar 0. Si un contacte és volgut, s'afegeix a `INTENDED_PAIRS`.

## Pantalla de càrrega i consells de mecàniques

- La pantalla de càrrega (`fib/scripts/loading_screen.gd`, autoload `LoadingScreen`) mostra un fons aleatori de `fib/assets/Backgrounds/` i un **consell de mecàniques del joc** a l'atzar.
- **Regla permanent:** quan s'implementi una **mecànica important** nova (moviment, combat, inventari, portes/transicions, loot, missions, diàleg, mapa, atributs, salut, càrrega d'escenes...), cal afegir un consell nou a la constant `MECHANIC_TIPS` de `fib/scripts/loading_screen.gd`.
- **Només mecàniques importants:** no hi posis decoració, ajustos de balanç menors, canvis interns ni detalls que el jugador no necessiti saber.
- Els textos han de ser curts, en català i amb la tecla o acció entre claudàtors (per exemple, `[E]`, `[I]`, `[M]`).
