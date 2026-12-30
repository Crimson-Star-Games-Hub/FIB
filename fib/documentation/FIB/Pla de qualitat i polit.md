---
tags: [plan, qualitat, roadmap]
---

# Pla de qualitat i polit

> **Estat:** proposta de treball. Cap punt d'aquest document no vol dir que ja estigui implementat. L'ordre és una recomanació, no una obligació: es pot canviar segons el temps i les ganes.

## Estat d'execució

- [x] **Fase 0 — Costures de prototip** (2026-11-23). Interfície neta, pila de modals, vídeo/escala d'interfície, busos d'àudio, acció `interact`, confirmacions i pausa en perdre el focus.
- [x] **Fase 1 — Guardat i continuïtat** (2026-11-23). Autoguardat, tres ranures manuals, pantalla de partides, càrrega d'escena i posició, variants d'arma, missions/flags/botiga/rellotge i diàleg de mort.
- [x] **Fase 2 — So i *game feel*** (2026-11-23; extra 2.4 complet el 2026-12-22). `AudioDirector`, passos per superfície, ambient per zona, UI, impactes, enemics, heartbeat, tremolor, vinyeta, direcció del mal, flaix de boca de foc, recàrrega, arma en esprintar i gra de pel·lícula. El títol de zona emergent (`ZoneTitleOverlay` + `ZoneRegistry`), el cel dinàmic amb estrelles, lluna i núvols lents (`SkyWeather`) i la pluja amb llamps i tro a la platja ja estan fets.
- [x] **Fase 3 — QoL d'interfície** (completada el 2026-12-22). Fets el 2026-11-23: filtres/cerca/ordre i descartar a terra a l'inventari, accions ràpides H i 1/2, venda de brossa i bloqueig d'equipats a la botiga, quantitat i reparar-ho tot al banc, cua de notificacions, historial i salt de text al diàleg, con d'orientació/llegenda al mapa i sensibilitat ADS. Fets el 2026-12-18: **remapatge de tecles i botons, suport complet de comandament amb detecció de dispositiu/glyphs, opcions mantenir/alternar, waypoints de missió amb distància i fletxa, marcadors al mapa, recepta fixada al HUD/banc i comparació del resultat amb l'arma equipada**. Fets el 2026-12-22: **marcar brossa manualment, confirmacions específiques per a objectes únics/equipats, resum previ amb total de Vaines i confirmació de VENDRE BROSSA, recordar posició de les llistes, CREAR EL MÀXIM, filtre per habilitat amb següent tram, cost total de REPARAR-HO TOT, notificacions per tipus amb toasts de missió/recompensa, auto-avanç i indicador CONTINUAR/FI DEL DIÀLEG, i pistes contextuals de terminis**.
- [ ] **Fase 4 — Rendiment i assets** (parcial, 2026-12-19). Fets: presets Baix/Mitjà/Alt/Ultra aplicats a viewport, Environment i llums (Alt amb TAA sol i sense SSIL, Mitjà sense MSAA); SDFGI desactivat a hospital i ajuntament; selector d'opcions; `tools/benchmark.gd`; `tools/audit_assets.gd`; preset d'export Windows amb exclusió dels packs no referenciats; LODs del bosc perimetral d'El Raso (`ChunkedMultiMesh`), lots d'ombra `SHADOWS_ONLY`, `StaticBatcher` per cel·les (64 m) amb consolidació de materials lleugers i respecte a `visibility_range`, i ombra direccional 2048 ([[Rendiment i LODs]]). Pendents: occlusion culling cuit amb occluders, LODs de rocs/props pesants d'altres zones, regles d'importació massiva i validació de 60 FPS a 1080p en GPU reals.
- [x] **Fase 5 — Accessibilitat i controls** (2026-12-30). Subtítols, contrast alt, daltonisme, moviment reduït, so mono, avisos visuals de sons, dificultat, assistència d'apuntat i tres perfils de controls. La localització queda per al final ([[TO DO]]).
- [ ] **Fase 6 — Contingut.**

## 1. Objectiu

Portar **FIB** del nivell “prototip molt complet” al nivell “joc que sembla acabat”: que es pugui continuar una partida, que el so i el combat tinguin impacte, que la interfície no faci perdre temps, que vagi fluid en ordinadors normals i que no ensenyi costures de desenvolupament al jugador.

La referència no és un AAA d'estudi gran, sinó un **immersive sim / RPG AA** amb una identitat visual i sonora pròpia. La qualitat es nota més en les coses petites i consistents que en afegir contingut nou.

## 2. Radiografia actual

### El que ja és molt bo

- **Amplitud de sistemes:** atributs, talents, faccions, missions, diàlegs, botiga, fabricació, durabilitat, furtivitat, pànic d'NPCs, cicle de dia i nit, ràdio i doblament.
- **Dades ben separades:** diàlegs i missions en JSON; registres únics per a `MAPS`, `STATIONS`, `VENDORS`, `SceneTransitions`, `HouseRegistry`, `WeaponSoundLibrary`, etc.
- **Rendiment de geometria:** `StaticBatcher`, `MeshFactory`, `MaterialFactory`, política d'ombres i cau de textures. La feina de draw calls ja està feta.
- **Base de proves:** 57 suites i **546 proves en verd**. Això és una xarxa de seguretat enorme per fer canvis grans.
- **Documentació:** changelog i mecàniques al dia; això facilita molt les fases següents.

### Els forats que més es noten

| Forat | Símptoma actual | Impacte |
| --- | --- | --- |
| **No hi ha guardat** | `CONTINUAR`, `GUARDAR` i `CARREGAR` estan inhabilitats; en morir sempre es crea un personatge nou. | És el forat més gran. Un joc sense continuïtat no es pot jugar “de veritat”. |
| **So incomplet** | No hi ha busos d'àudio; tot va a `Master`. No hi ha passos caminant, caiguda, rebre mal, recollir, UI, missions ni mort. | El so és la meitat de la sensació de qualitat. Ara el món sona a mitges. |
| **Costures de prototip** | El HUD ensenya `F1`, `F7`, `F9`, `F10` i `F11`; l'inventari buit diu “Prem F7”; el menú diu “PROPERAMENT”. | Trenca la il·lusió abans de començar. |
| **Interfície sense QoL** | Sense filtres, ordenació, cerca, comparació, ús ràpid, confirmacions ni cua de notificacions. | El jugador perd temps en pantalles que haurien de ser instantànies. |
| **Game feel** | Velocitat instantània, sense *coyote time* ni *jump buffer*, només passos d'esprint, impactes sense flaix de boca de foc, sense tremolor de càmera ni direcció del mal. | El combat i el moviment se senten plans. |
| **Rendiment sense marge** | `SDFGI` actiu a `game.tscn` i `ajuntament.tscn`, post-processat pesat sempre, 4× MSAA, sense presets ni VSync/límit de FPS. | Màquines mitjanes poden anar a 30–45 FPS i no hi ha manera de baixar la qualitat. |
| **Pressupost d'assets enorme** | Després de la neteja del 2026-12-18, `assets/` ocupa uns **1,06 GiB** (abans ~9,30 GiB) i `assets/Production` uns **306 MB**. | Ja no és el coll d'ampolla principal; queden pendents les regles d'importació i la validació del PCK. |
| **Accessibilitat i controls** | Sense remapatge, sense comandament, sense mida de text/subtítols, sense opcions de moviment. | Barrera d'entrada i menys opcions per a jugadors amb necessitats diferents. |
| **Contingut pendent** | Fàbriques buides, platja sense NPCs ni botí, sense viatge ràpid ni respec. | Ja és al [[TO DO]]; no cal duplicar-ho aquí. |

## 3. Prioritats

| Ordre | Bloc | Per què ara | Esforç | Risc |
| --- | --- | --- | --- | --- |
| **Fase 0** | Costures, opcions i modal únic | És barat, es nota molt i no toca el balanç. | 1–2 sessions | Baix |
| **Fase 1** | Guardat i continuïtat | És la funcionalitat que converteix la demo en joc. | 3–4 sessions | Mitjà-alt |
| **Fase 2** | So i *game feel* | Canvia completament la percepció de qualitat. | 2–3 sessions | Mitjà |
| **Fase 3** | QoL d'interfície | Elimina fricció diària i errors d'ús. | 2–3 sessions | Mitjà |
| **Fase 4** | Rendiment i assets | Fa que el joc arribi a més gent i que carregui ràpid. | 2 sessions | Mitjà |
| **Fase 5** | Accessibilitat i controls | Amplia públic i compleix estàndards bàsics. | 1–2 sessions | Baix |
| **Fase 6** | Contingut | Omple els mons i allarga la partida. | Continu | Mitjà |

Regla: **cada fase ha d'acabar amb tests en verd, changelog i `Mecàniques del joc.md` actualitzat** si toca una mecànica. Les fases 0–2 ja estan tancades; la 3 i la 4 estan començades i es poden continuar en sessions posteriors.

---

## Fase 0 — Treure les costures de prototip (FETA)

**Objectiu:** que algú que obri el joc per primera vegada no vegi res de “versió de desenvolupament”. **Data de tancament:** 2026-11-23.

### 0.1. Interfície neta

- **`scripts/hud.gd`:** separar l'ajuda permanent de les tecles de depuració. `F1`, `F7`, `F9`, `F10` i `F11` només s'han de mostrar amb `OS.is_debug_build()` o darrere d'una opció `mode_desenvolupament`. La línia permanent ha de ser curta: `I inventari · J missions · M mapa · C personatge · E interactuar · Esc pausa`.
- **`scripts/inventory_screen.gd`:** treure el text “Prem F7 al joc per obtenir un pack de demostració”. Substituir-lo per una pista real de joc: «No portes res. Els contenidors i els prestatges s'obren amb [E].».
- **`scripts/main_menu.gd`:** afegir la versió (`ProjectSettings.get_setting("application/config/version")`) i una entrada de **CRÈDITS** discreta. Quan hi hagi guardat, llevar «(PROPERAMENT)» del botó CONTINUAR.
- **`scripts/pause_menu.gd`:** quan hi hagi guardat, activar GUARDAR i CARREGAR; mentre no n'hi hagi, mantenir-los desactivats amb un tooltip honest.
- **`scripts/cheat_menu.gd`:** obrir només en builds de desenvolupament o amb una opció explícita. No ha de ser una tecla secreta que el jugador trobi per accident.

### 0.2. Un sol modal i un sol cursor

Ara cada pantalla fa `GameState.modal_open = true/false` pel seu compte. Això permet obrir l'inventari sobre la botiga, tancar-lo i deixar la botiga visible amb el jugador podent-se moure.

- Crear un **`ModalHost`** (petit autoload o mètode del HUD) amb pila: `push_modal(id)`, `pop_modal(id)`, `modal_open` derivat de si la pila és buida.
- Totes les pantalles (`InventoryScreen`, `ShopScreen`, `CraftingScreen`, `QuestScreen`, `MapScreen`, `CharacterScreen`, `PauseMenu`, `CheatMenu`, `DialogueScreen`, `ShopQuantityDialog`) passen per la pila.
- `Esc` i `ui_cancel` tanquen **només** el modal de dalt.
- En canviar d'escena, es buida la pila i es restaura el cursor capturat.
- Tests: obrir botiga → prémer `I` → comprovar que no s'apila; tancar el de dalt → el de sota continua bloquejant el moviment.

### 0.3. Vídeo, resolució i escala d'interfície

`project.godot` no té secció `[display]`: el joc surt a la mida per defecte de Godot i la interfície no s'escala per a 1440p/4K.

- Afegir a `project.godot`:
  - `display/window/size/viewport_width=1920`, `viewport_height=1080`.
  - `display/window/size/window_width_override=1600`, `window_height_override=900` (mida inicial raonable).
  - `display/window/stretch/mode="canvas_items"` i `aspect="expand"`.
  - `application/config/version="0.1.0"`.
- Opcions noves: **mode de finestra** (finestra / sense vores / pantalla completa), **VSync**, **límit de FPS** (30/60/90/120/il·limitat), **escala d'interfície** (80–140 %).
- `GameSettings` ha de desar i aplicar aquests valors; `OptionsMenu` els ha de mostrar en una pestanya de **VÍDEO**.
- Cuidar el canvi de resolució: la UI ha de continuar llegible i el ratolí ha de quedar ben capturat.

### 0.4. Busos d'àudio i volums

No hi ha `default_bus_layout.tres`; la música, la veu, les armes i el món comparteixen `Master`.

- Crear `default_bus_layout.tres` amb: **Master**, **Music**, **SFX**, **Voice**, **Ambience**, **UI**.
- Assignar els reproductors existents:
  - `Radio` → `Music`.
  - `WeaponAudio`, portes, pickups i efectes → `SFX`.
  - `VoiceLines` / `DialogueScreen` → `Voice`.
  - drons, brunzits i ambients → `Ambience`.
  - botons i pantalles → `UI`.
- Opcions: **Volum general**, **Música**, **Efectes**, **Veu** i **Ambient**. Un limitador al bus Master evita saturació.
- Aprofitar per **debounce** del desat d'opcions: ara cada moviment del cursor escriu `user://opcions.cfg`. Desa en deixar anar el cursor o amb un petit retard.

### 0.5. Acció `interact`

`AGENTS.md` diu que les accions de joc han d'anar a l'`InputMap`, però `E` està escrit a mà a `door.gd`, `npc.gd`, `item_pickup.gd`, `loot_container.gd`, `crafting_bench.gd` i `inhibitor_terminal.gd`.

- Afegir `interact` a `project.godot` (tecla E i, més endavant, botó de comandament).
- Substituir les comprovacions `KEY_E` dels interactius del món per `event.is_action_pressed("interact")`.
- Les pantalles de UI poden continuar acceptant `E`/Enter com a àlies, però el joc ha de dependre de l'acció.
- Això és el pas previ imprescindible per al remapatge i el comandament.

### 0.6. Confirmacions i feedback

- Confirmar **descartar objecte** (ara `Q` esborra una unitat sense preguntar).
- Confirmar **sortir al menú** des de la pausa i **sobreescriure** una partida.
- Pausar el joc quan la finestra perd el focus (opció, per defecte activada).
- Mostrar un avís clar si el joc es tanca amb una partida sense guardar.

**Acceptació de la fase:** cap tecla de depuració visible en build de release; opcions d'àudio i vídeo persistents; un sol modal alhora; `interact` funcionant a tots els interactius; tests de `GameSettings`, `Menu`, `PauseMenu` i modal en verd.

---

## Fase 1 — Guardat i continuïtat (FETA)

**Objectiu:** que `CONTINUAR` existeixi de veritat i que morir no obligui a començar de zero. **Data de tancament:** 2026-11-23.

### 1.1. Nucli tècnic

- Nou autoload **`SaveGame`** (`scripts/save_game.gd`).
- Format: JSON versionat a `user://partides/slot_N.json` (o `ConfigFile`), amb escriptura **atòmica** (fitxer temporal + reanomenar) i còpia de seguretat.
- Camps a desar:
  - **Personatge:** nom, gènere, origen, `CharacterStats` (nivell, XP, punts, talents, atributs), `Health.current_hp`, talents apresos, `_last_stand_day`, equipament, carregadors, llanterna, `first_mission`, `woke_up`.
  - **Inventari:** piles per `id`, `count` i `durabilitat`; Vaines; relacions de facció.
  - **Món:** `DialogueManager.flags`, estat i progrés de `QuestManager`, `_deadlines`, `_pending_rewards`, `_claimed_rewards`, estoc i dia de `ShopManager`, `day`/`time_of_day` de `DayNight`, `dead_enemies`, `looted_items`, `barred_houses`, `current_house`.
  - **Posició:** escena actual, posició i gir del jugador, casa activa si escau.
- **No** desar estat transitori: `modal_open`, `blocking`, `aiming`, velocitat, flags de trampes, `pending_arrival`, testimonis d'una porta a mitges.
- **Variants d'arma:** desar `base_item_id + mods + nom personalitzat` i reconstruir-les amb `ItemDB.register()` en carregar; no desar punters a recursos.
- **Missions:** tornar a carregar els JSON de la partida (joc principal o introducció) i aplicar-hi l'estat desat; no desar les definicions senceres.

### 1.2. Carregar sense trencar l'escena

- En carregar, `SaveGame` prepara l'estat i demana a `LoadingScreen` l'escena; l'escena de destinació ha de col·locar el jugador amb una posició pendent (semblant a `SceneTransitions`, però per a càrregues).
- No s'han de disparar els esdeveniments de primera entrada: el Doctor Garcia no ha de repetir el despertar, ni l'Alcalde ha de tornar a aparèixer, ni s'han de reiniciar missions.
- Afegir `GameState.take_pending_load_spawn()` o un equivalent, i provar-ho a hospital, El Raso, cases, motel, fàbriques, clavegueram i búnquer.

### 1.3. Interfície de partides

- **Menú principal:** `CONTINUAR` carrega la partida més recent; `CARREGAR` obre una pantalla de ranures.
- **Pausa:** `GUARDAR` i `CARREGAR` funcionals.
- **Ranures:** 3 manuals + 1 autoguardat. Cada targeta mostra nom, nivell, dia, zona, temps jugat i data real; opcionalment una captura del viewport.
- **Autoguardat:** en canviar d'escena, en pujar de nivell, en completar una missió i en tancar la botiga o el banc. No autoguardar durant la introducció ni amb el personatge a mig crear.
- **Mort:** pantalla amb `CARREGAR ÚLTIMA PARTIDA` i `CREAR PERSONATGE NOU`; si no hi ha cap partida, mantenir el flux actual.

### 1.4. Proves i riscos

- `tests/test_save_game.gd`: roundtrip complet, fitxer corrupte, versió desconeguda, inventari amb variants, durabilitat, missions pendents, restauració d'escena i posició, no mutar l'estat si la càrrega falla.
- Actualitzar `test_menu.gd` i `test_pause_menu.gd`, que ara afirmen que CONTINUAR/GUARDAR/CARREGAR estan desactivats.
- Risc principal: estat repartit entre autoloads. Mitigació: una llista única de camps a `SaveGame` i un test que falli si s'afegeix estat persistent sense serialitzar.

**Acceptació de la fase:** es pot jugar, sortir, tornar a obrir el joc i continuar exactament on eres; morir ofereix carregar; una partida antiga no trenca el joc.

---

## Fase 2 — So i *game feel* (FETA)

**Objectiu:** que el joc soni i respongui com un joc actual, no com una demo tècnica. **Data de tancament:** 2026-11-23.

### 2.1. Direcció d'àudio

- Nou **`AudioDirector`** (`scripts/audio_director.gd`) amb pools de `AudioStreamPlayer` i `AudioStreamPlayer3D`; evita crear un reproductor per cada so.
- Registrar tots els clips en un únic lloc (o ampliar `AmbienceSoundLibrary` / `WeaponSoundLibrary`) perquè no hi hagi rutes escampades.
- **Passos:** caminar, esprintar i ajupit, amb variants per superfície (pedra, fusta, metall, sorra, aigua). Detecció per raig cap avall i metadada `surface` al terra, o grups de nodes.
- **Moviment:** salt, aterratge, relliscada i esforç en pujar escales.
- **Combat:** rebre mal, morir, cor curta a PV baixos, impacte de bala, beina a terra, recàrrega, boca de foc.
- **Interacció:** recollir objecte, monedes, obrir cofre, obrir/tancar porta, copa a la porta, activar terminal, fabricar, reparar.
- **Interfície:** hover, clic, obrir/tancar modal, error, confirmació.
- **Missions i progrés:** pujada de nivell, talent après, objectiu completat, recompensa pendent, missió fallida.
- **Ambient per zona:** llit de fons a interiors i exteriors, amb creuament suau dia/nit; reaprofitar `creepy_ambiance`, `creepy_ambiance_night_in_a_forest` i `distan_gun_fight`.
- **Mescla:** limitador al Master; ducking de música ja existent; veu amb el seu bus; no deixar que el so ambiental tapi el diàleg.

### 2.2. Feedback de combat

- **Flaix de boca de foc** i llum curta a la càmera per a les armes de foc.
- **Impacte:** espurna/decal al punt d'impacte, flaix del material de l'enemic i so sec.
- **Marcador d'impacte:** so suau i forma diferent per crític; no només text.
- **Tremolor de càmera** amb intensitat configurable (0–100 %) i *trauma* que decau.
- **Direcció del mal:** ampliar `Health.damaged`/`GameState.take_damage` amb una posició d'origen opcional i dibuixar un arc al HUD.
- **PV baixos:** vinyeta vermella pulsant, respiració i heartbeat; respectar l'opció de moviment reduït.
- **Mort:** animació i so; pantalla de mort amb opcions (enllaça amb la Fase 1).
- **Hitstop:** opcional i curt (40–60 ms) només en crítics; si es fa servir `Engine.time_scale`, ha d'estar molt provat i tenir opció per desactivar-lo.

### 2.3. Armes a la mà

- Animació de recàrrega amb carregador que surt i entra (ara només hi ha temporitzador i so).
- Animació d'equipar/desequipar (l'arma puja des de baix).
- Baixar l'arma mentre s'esprinta i recuperar-la en aturar-se.
- Balanceig més viu en caminar i més contingut en apuntar.
- Tecla d'inspecció (opcional) per veure l'arma; no cal si no hi ha models per a totes.
- FOV propi del viewmodel, separat del FOV del món, perquè les armes no es deformin.

### 2.4. Petits efectes visuals

- Gra de pel·lícula i aberració cromàtica molt subtils al `PostProcess`, amb opció de desactivar. **Fet.**
- Títol de zona en entrar per primera vegada («EL RASO», «HOSPITAL CENTRAL», «PLATJA DEL NAUFRAGI») amb fosa curta. **Fet (2026-12-22):** `ZoneTitleOverlay` + `ZoneRegistry`.
- Estrelles i lluna al cel nocturn; núvols lents al de dia. **Fet (2026-12-22):** `SkyWeather` + `sky_weather.gdshader`.
- Pluja i llamps a la platja (opcional, però molt rendible visualment). **Fet (2026-12-22):** pluja, llamps amb flash/llum, tro i so de pluja procedural a la Platja del Naufragi.

**Acceptació de la fase:** el joc té so per a les accions habituals, es pot regular per busos, el combat té impacte visual i sonor, i tot el feedback nou es pot desactivar o reduir.

---

## Fase 3 — Quality of life (FETA)

**Objectiu:** que el jugador no hagi de lluitar contra la interfície.

**Estat 2026-12-22 (completa):** implementats els filtres, la cerca i l'ordenació de l'inventari, la comparació amb l'equipat, les accions ràpides `H`/`1`/`2`, descartar a terra i descartar brossa; la venda de brossa amb resum previ i confirmació, els filtres i el bloqueig d'equipats a la botiga, i recordar la posició de les llistes; la quantitat, **CREAR EL MÀXIM**, el filtre per habilitat amb següent tram i **REPARAR-HO TOT** amb cost total i confirmació al banc; la cua de notificacions amb tipus (dany, XP, objecte, missió, recompensa i sistema) i toasts de missió/recompensa; l'historial `L`, el salt de text llegit, la velocitat, l'auto-avanç i l'indicador CONTINUAR/FI DEL DIÀLEG; el con d'orientació i la llegenda del mapa; la sensibilitat ADS; el **remapatge complet de tecles i botons** (`ControlsScreen`), el **suport complet de comandament** amb detecció de dispositiu i glyphs al HUD, les opcions **mantenir/alternar** (`sprint_toggle`, `crouch_toggle`, `aim_toggle`, `block_toggle`), els **waypoints de missió** amb distància i fletxa al HUD, els **marcadors `◆` al mapa** i **SEGUIR MISSIÓ** al diari, la **recepta fixada al HUD/banc** i la **comparació del resultat amb l'arma equipada** al banc, i les **pistes contextuals de terminis** sense hora exacta.

### 3.1. Inventari

- Pestanyes o filtres per categoria (armes, armadures, consumibles, municions, materials, brossa).
- **Cerca** per nom/descripció ignorant accents i majúscules (reaprofitar el filtre del `cheat_menu.gd`).
- **Ordenació** per nom, pes, valor o categoria; recordar l'última tria durant la sessió.
- **Comparació** amb l'objecte equipat: mal, crític, cadència, carregador, durabilitat i pes, amb delta en verd/vermell.
- **Ús ràpid** de consumibles des del HUD (per exemple `H` per curar-se) i **canvi ràpid d'arma** (`1`/`2`).
- **Marcar com a brossa** i botó **Descartar tota la brossa**.
- En descartar, **deixar l'objecte a terra** com a `ItemPickup` en lloc d'esborrar-lo (si el pes ho permet).
- Confirmació per a objectes únics o equipats.

### 3.2. Botiga

- Botó **Vendre tota la brossa** (amb confirmació i total).
- Filtres per categoria i cerca, igual que a l'inventari.
- Mostrar **quant en tens** i si està equipat abans de vendre.
- Bloquejar la venda d'objectes equipats o preferits sense confirmació extra.
- Recordar la posició de la llista en tornar a obrir.

### 3.3. Fabricació

- **Quantitat** a crear (1/5/màxim) i botó **Crear el màxim possible**.
- **Reparar-ho tot** amb el cost total i confirmació.
- **Fixar una recepta** per veure-la al HUD o al banc.
- Comparar el resultat amb l'arma equipada abans de fabricar.
- Filtrar per habilita i mostrar quant falta per al següent tram.

### 3.4. Notificacions

- Substituir el `_feedback` únic per una **cua de missatges** (màxim 3) amb icona, color i durada.
- Separar danys, progrés de missió, XP, objectes i avisos del sistema.
- Afegir un **toast** de missió completada, recompensa pendent i pujada de nivell.
- No tapar el centre de la pantalla amb missatges llargs.

### 3.5. Diàleg

- **Historial** de la conversa (`L` o un botó) per rellegir el que s'ha dit.
- **Saltar línies ja llegides** o opció d'avanç ràpid.
- Velocitat de text configurable i opció d'auto-avanç.
- Indicador clar de «continuar» i de «fi del diàleg».
- Volum de veu propi (ja previst a la Fase 0).

### 3.6. Mapa i missions

- **Con d'orientació** del jugador al mapa, no només el punt.
- Llegenda de símbols i noms de les zones.
- Marcadors de missió i d'objectius descoberts; distància al waypoint.
- El diari ha de permetre **seguir** una missió des de la mateixa fila del HUD.
- No ensenyar terminis exactes (és una decisió de disseny), però sí pistes contextuals si una missió està a punt de caducar.

### 3.7. Controls

- Pantalla de **remapatge** de tecles i botons.
- Opcions **mantenir / alternar** per esprintar, ajupir-se, apuntar i bloquejar.
- Sensibilitat separada per a l'apuntat (ADS).
- Invertir eix X a més de l'Y.
- **Suport de comandament** complet: moviment, càmera, atacar, bloquejar, apuntar, interactuar, recarregar, llançar, llanterna, inventari, mapa, missions, pausa.
- Detecció de dispositiu i canvi de glyphs a la UI (opcional però molt polit).

**Acceptació de la fase:** es pot jugar tota la partida sense obrir l'inventari per curar-se o canviar d'arma; vendre i fabricar en lot; el diari i el mapa guien; el comandament funciona.

---

## Fase 4 — Rendiment i pressupost d'assets (PARCIAL)

**Objectiu:** 60 FPS estables a 1080p en maquinari mitjà i temps de càrrega raonables.

**Estat 2026-12-19:** presets funcionals (Alt amb TAA sol i sense SSIL; Mitjà sense MSAA), SDFGI fora, eines de benchmark/auditoria i preset d'export amb exclusions. **Fet** el pla de LODs del bosc d'El Raso, `ChunkedMultiMesh`, `StaticBatcher` per cel·les respectant `visibility_range` i ombres 2048 ([[Rendiment i LODs]]): mesurat a GTX 1660 Ti 1600×900 Alt, 52–78 FPS a les 9 vistes d'El Raso (abans 17–41). Queden pendents l'oclusió culling cuita (occluders d'interiors), LODs de rocs/props pesants, regles d'importació i validació de 60 FPS a 1080p/integrades.

### 4.1. Presets de qualitat

Afegir a les opcions: **Baix / Mitjà / Alt / Ultra** (i un mode personalitzat).

| Paràmetre | Baix | Mitjà | Alt | Ultra |
| --- | --- | --- | --- | --- |
| Escala de render | 70 % | 85 % | 100 % | 100 % |
| MSAA 3D | Off | Off | Off | 4× |
| FXAA / TAA | FXAA | FXAA | TAA | TAA |
| SSAO | Off | On | On | On |
| SSIL | Off | Off | Off | On |
| SSR | Off | Off | Off | On |
| Boira volumètrica | Off | On (baixa) | On | On |
| Ombres direccionals | 25 m | 35 m | 45 m | 60 m |
| Qualitat d'ombra | Baixa | Mitjana | Alta | Alta |
| SDFGI | Off | Off | Off | Off |

- `game.tscn` i `ajuntament.tscn` tenen `SDFGI` actiu; són mons estàtics i la GI dinàmica no compensa el cost. Desactivar-ho i comparar captures abans/després.
- Coordinar amb `DayNight`: ell desa els valors base de l'`Environment`; si es canvia la qualitat en calent, cal refrescar aquesta caché.
- Actualitzar `test_visual_quality.gd` si es toquen els valors exactes de `main.tscn`.

### 4.2. Geometria i visibilitat

- **Occlusion culling** per als interiors (hospital, ajuntament, motel, església, catacumbes, fàbriques, clavegueram, búnquer). Godot 4.6 permet coure oclusors; cal fer-ho per escena i provar-ho.
- `visibility_range` per a props petits i decoració llunyana; no per a objectes interactius.
- **LOD** per als rocs escanejats de la platja i props d'alt poligonatge; o versions de menor resolució.
- **Fet (2026-12-19):** LODs del bosc perimetral d'El Raso (`ChunkedMultiMesh` + `RF_*_LOD1/2`), lots `Ombra` `SHADOWS_ONLY`, i `StaticBatcher` per cel·les que no fusiona nodes amb `visibility_range`; vegeu [[Rendiment i LODs]]. Queden pendents els rocs/props d'altres zones i l'oclusió culling.

### 4.3. Textures, so i export

- Auditoria d'assets: `tools/audit_assets.gd` que llisti recursos no referenciats i mides; **no esborrar res de l'usuari** sense confirmar.
- Regles d'importació:
  - Textures 3D: VRAM compression, mipmaps, mida màxima 1024–2048 segons ús.
  - UI/icons: sense mipmaps, compressió sense pèrdua.
  - Música: OGG/MP3 en streaming; SFX: WAV/ADPCM comprimit.
- Export preset amb filtres per excloure els packs no usats i documentar què queda fora. **Fet parcialment el 2026-12-18:** els packs externs no referenciats es van esborrar del disc i el preset ja no necessita cap filtre d'exclusió.
- Objectiu orientatiu: **PCK < 2,5 GB** i **VRAM < 4 GB** en Alt.

### 4.4. Mesura

- `tools/benchmark.gd`: carrega cada escena, espera uns fotogrames, llegeix `Performance.get_monitor()` (FPS, frame time, draw calls, VRAM, memòria) i desa un CSV.
- Comparar abans/després de cada canvi; afegir llindars al changelog.
- Provar en tres perfils: GPU integrada, GPU mitjana i GPU alta.

**Acceptació de la fase:** hi ha presets funcionals, el joc manté 60 FPS a 1080p en Alt en una GPU mitjana, les escenes carreguen en menys de 3 s i l'export no arrossega assets morts.

---

## Fase 5 — Accessibilitat i opcions

**Objectiu:** que més gent pugui jugar còmodament.

- **Subtítols:** activar/desactivar, mida (petit/mitjà/gran), fons semitransparent i color del parlant. Els subtítols ambientals ja existeixen; cal que respectin l'opció.
- **Escala de la interfície** (80–140 %) i, si cal, escala de la lletra dels diàlegs.
- **Alt contrast** i mode **daltonisme**: els checks de diàleg no poden dependre només de verd/vermell; afegir ✓/✗ i formes.
- **Moviment reduït:** desactivar head bob, tremolor de càmera, vinyeta pulsant i balanceig de l'arma.
- **Àudio:** busos separats, opció de so mono i indicadors visuals per a sons importants (drons, alertes).
- **Dificultat / assistència:** multiplicadors de mal rebut i fet, assistència d'apuntat i opció d'invulnerabilitat només en mode història.
- **Remapatge complet** i perfils de controls; restablir per defecte. **Fet a la Fase 3 el 2026-12-18** (`ControlsScreen` i `ControlBindings`); queden els perfils múltiples.
- **Localització:** el codi té els textos en català incrustats. No cal traduir ara, però si es vol vendre fora, caldrà extreure les cadenes a un CSV de traducció. És una feina gran; deixar-la per al final.

---

## Fase 6 — Contingut i món

No duplicar aquí el [[TO DO]]. Prioritat:

1. **Omplir les fàbriques** (NPCs, botí, producció) i la **platja** (campament, NPCs, búnquer del buc).
2. **Viatge ràpid** i mapa provincial, amb cost en racions. **Fet el 2026-12-22** (vegeu [[Changelog]]).
3. **Respec de talents**.
4. **Més emissores de ràdio** i música dinàmica per combat.
5. **Doblament** de la resta d'NPCs i converses.
6. **Més missions** i conseqüències de facció.

Per a cada zona nova: passada de llum (color script), so ambiental, mapa, documentació i tests de càrrega.

---

## 4. Calaix de tweaks petits

Aquests es poden fer quan es trobi un moment, sense obrir una fase sencera:

| Tweak | Fitxer | Detall |
| --- | --- | --- |
| Amagar tecles de debug | `hud.gd` | `OS.is_debug_build()` |
| Text d'inventari buit | `inventory_screen.gd` | Treure F7 |
| Versió i crèdits | `main_menu.gd` | `application/config/version` |
| Confirmar descartar | `inventory_screen.gd` | Diàleg de confirmació |
| Confirmar sortir | `pause_menu.gd` | Evita perdre progrés |
| Pausa en perdre focus | `game_settings.gd` / `hud.gd` | `NOTIFICATION_APPLICATION_FOCUS_OUT` |
| Debounce d'opcions | `game_settings.gd` | No escriure a cada píxel |
| Ordenar inventari | `inventory_screen.gd` | Nom/pes/valor |
| Cercar inventari | `inventory_screen.gd` | Reaprofitar filtre del cheat menu |
| Comparar equipat | `inventory_screen.gd` | Delta de mal/durabilitat |
| Ús ràpid de curació | `hud.gd` / `player.gd` | `H` |
| Canvi ràpid d'arma | `player.gd` | `1`/`2` |
| Auto-recàrrega | `player.gd` | En intentar atacar amb el carregador buit, si hi ha munició |
| Vendre brossa | `shop_screen.gd` | Botó amb total |
| Crear el màxim | `crafting_screen.gd` | Respecta materials i pes |
| Reparar-ho tot | `crafting_screen.gd` | Cost total |
| Cua de notificacions | `hud.gd` | Màxim 3, amb icones |
| Historial de diàleg | `dialogue_screen.gd` | `L` |
| Saltar línies llegides | `dialogue_screen.gd` | Opció |
| Con al mapa | `map_screen.gd` | Direcció del jugador |
| Llegenda del mapa | `map_screen.gd` | Símbols |
| Waypoint de missió | `hud.gd` / `quest_manager.gd` | Distància i fletxa |
| Icones de check | `dialogue_screen.gd` | ✓/✗ a més de color |
| Títol de zona | `loading_screen.gd` / escenes | Fosa curta |
| So de botons | `menu_style.gd` | Hover/clic |
| So de passos caminant | `player.gd` | Ara només esprinta |
| Coyote time | `player.gd` | 0,1 s |
| Jump buffer | `player.gd` | 0,12 s |
| Sprint/crouch toggle | `player.gd` | Opcions |
| Head bob off | `player.gd` | Opció |
| Sensibilitat ADS | `player.gd` | Separada |
| FOV del viewmodel | `weapon_viewmodel.gd` | Separada del món |
| Tremolor de càmera | `player.gd` / `hud.gd` | Opció |
| Vinyeta de PV baixos | `hud.gd` | Shader |
| Direcció del mal | `game_state.gd` / `hud.gd` | Origen opcional |
| So de rebre mal | `player.gd` / `hud.gd` | Bus SFX |
| Boca de foc | `weapon_viewmodel.gd` | Llum + quad |
| Impacte a terra | `player.gd` | Decal/espurna |
| Beines | `player.gd` | So reservat |
| Inspecció d'arma | `weapon_viewmodel.gd` | Tecla opcional |
| Títol de mort | `hud.gd` | Carregar o nou personatge |
| Confirmar talent | `character_screen.gd` | Evita gastar punts per accident |
| Desfer punt d'atribut | `character_screen.gd` | Només abans de confirmar |
| Respec | `character_screen.gd` | Enllaça amb [[TO DO]] |
| Munició real | `player.gd` / `game_state.gd` | La recàrrega consumeix inventari |
| Deixar objecte a terra | `inventory_screen.gd` / `item_pickup.gd` | En lloc d'esborrar |
| Guardar captura de ranura | `save_game.gd` | Miniatura |
| Indicador d'autoguardat | `hud.gd` | Petita icona |
| Pausa en morir | `hud.gd` | No forçar creació |
| Fade de HUD | `hud.gd` | Amagar ajuda al cap d'uns segons |

---

## 5. Criteris de qualitat

Abans de dir que una fase està acabada:

- **Cap error ni warning** en carregar les 14 escenes de joc en headless.
- **Tests en verd** i, si és una mecànica nova, suite pròpia (no només ampliar l'existent).
- **Changelog** i **Mecàniques del joc** actualitzats; [[Inici]] i [[TO DO]] si hi ha pàgines o tasques noves.
- **Cap text de desenvolupament** visible en release (F1, F7, “properament”, “Prem F7”, tooltips de prova).
- **Totes les opcions noves** es desen i es poden restaurar per defecte.
- **Cap modal** deixa el joc en un estat on el jugador es pugui moure amb una pantalla oberta.
- **Cap so nou** pot quedar-se sense ruta o sense bus.
- **Cap canvi de rendiment** sense mesura abans/després.

### Mètriques objectiu

| Mètrica | Objectiu |
| --- | --- |
| FPS a 1080p, preset Alt, GPU mitjana | 60 FPS estables (1 % low > 45) |
| Temps de càrrega per escena | < 3 s en SSD |
| Guardar / carregar | < 1 s |
| Mida del PCK | < 2,5 GB |
| VRAM en Alt | < 4 GB |
| Errors en headless | 0 |
| Tests | 0 fallades |
| Temps fins a la primera interacció | < 10 s des del menú |

## 6. Ordre recomanat i què no fer

**Ordre:** Fase 0 → Fase 1 → Fase 2 → Fase 3 → Fase 4 → Fase 5 → Fase 6.

Si només hi ha temps per a una cosa: **Fase 0 + Fase 1**. Un joc que es pot continuar i que no ensenya costures ja puja molt de nivell. Si hi ha temps per a dues: després, **Fase 2** (so i impacte), perquè és el canvi més percebut per hora invertida.

**Què no faria ara:**

- Migrar de motor o reescriure els constructors de món sencers.
- Afegir multijugador o món obert.
- Esborrar assets massivament sense auditòria i sense còpia.
- Posar un hitstop global amb `Engine.time_scale` sense proves i sense opció.
- Traduir tot el joc abans de tancar el contingut.
- Afegir més contingut abans que el guardat i el so estiguin resolts.

## 7. Seguiment

Cada tasca executada s'ha de marcar al [[TO DO]] o al changelog, i les decisions de disseny que es prenguin (per exemple, si la recàrrega consumeix munició o si el hitstop és global) s'han d'anotar a [[Mecàniques del joc]] perquè no es perdin.

La Fase 0, la Fase 1 i la Fase 2 ja estan fetes. El següent pas és la **Fase 3 (QoL d'interfície)**: filtres, cerca, comparació, ús ràpid, vendre brossa i waypoints.
