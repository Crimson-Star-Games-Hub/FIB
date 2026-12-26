---
tags: [assets, enemics, clavegueram, búnker, animals, animacions]
---

# Gossos mutants del clavegueram

Substitució del cos procedural de caixes i cilindres dels **gossos mutants** (`MutantDog`, clavegueram i búnquer) per un model realista i animat fet amb **Tripo Studio + Blender**, amb sis animacions de locomoció, atac, rebre mal i mort.

## Model i animacions

- **GLB final:** `assets/models/creatures/dog_mutant.glb` (2,7 MB; 10.879 vèrtexs, 15.848 triangles, esquelet quadrúpede de 38 ossos, 6 animacions i 3 textures PBR incrustades amb `gltf/embedded_image_handling=2`). Escalat 1,55× (~1,55 m de llarg, ~0,94 m d'alçada) per encaixar amb la col·lisió existent (`0,72 × 0,9 × 1,55 m`) i girat 90° perquè el cap mire cap a −Z (la direcció de `Enemy.look_at`).
- **Aspecte:** gos mutant gran i escarpat, amb pèl matat i brut, pell crua exposada a les costelles i l'espatlla, orelles estripades, collar de cuir amb tatxes i cadena trencada, i ulls taronja-vermells (textura + llum tènue `EyeGlow`).
- **Animacions (`MutantDogModel`):**
  - `Idle` (3,0 s, bucle): respiració, balanceig, cua, orella i mandíbula.
  - `Walk` (1,0 s, bucle) i `Run` (0,533 s, bucle): trot quadrúpede en diagonal; `Run` s'accelera segons la velocitat real de l'actor.
  - `Attack` (0,8 s, un sol cop): ajupida, salt endavant i mossegada; coincidix amb el rugit `dog_roar` (`AudioDirector.play_dog_attack`).
  - `Hit` (0,433 s, un sol cop): sotragada lateral en rebre mal (si el cop no és mortal).
  - `Death` (1,2 s, un sol cop): cambaleig, potes que cedeixen i caiguda de costat. El darrer fotograma es queda fix; els cadàvers persistents (`spawn_as_corpse`) es reconstrueixen directament en aquesta pose.
- **Materials PBR:** `CH_DogMutant` amb difusa 1024², mapa de normals generat i mapa de rugositat; `MutantDogModel` activa el normal map i filtre anisotròpic.

## Integració i comportament

- `MutantDog` (hereta `Enemy`) conserva tota la lògica de sempre: hostilitat, persecució amb `ChaseNavigation`, atac a 1,8 m (9 de mal de Violència, cooldown 1,1 s; 12 de mal i 0,85 s els rabiosos), salut, XP, botí d'animal (`cuir`, `ferralla`, `ferro_vell`), mai Vaines, i persistència de cadàvers a `GameState.dead_enemies`.
- **Percepció, furtivitat i persecució:** tots els gossos necessiten línia de visió lliure per detectar el jugador (`aggro_needs_sight = true`, `Enemy.has_line_of_sight_to_player()`): parets, portes i mobles la tallen. Ajupit, el radi de detecció es multiplica per 0,55 (i per 0,4675 amb el talent Pas silenciós). Un cop detectat, el gos **no plega ni torna al seu punt d'origen**: et continua perseguint i atacant encara que reculis cap a la porta del búnker o t'allunyis, fins que el mates o surtis de l'escena. Quan dos perseguidors són a menys de `Enemy.SEPARATION_RADIUS` (1,7 m), `separation_from_others()` els empeny suaument en sentit contrari perquè no s'apilin; la component que retarda el rumb cap al jugador es descarta perquè no impedeixi pujar a un gos quan un altre ja és a dalt.
- **Voreres, plataformes i atac cos a cos:** els gossos superen esglaons de fins a 0,45 m (voreres del clavegueram de 0,22 m i plataforma de la sala de bombes de 0,30 m) amb `Enemy._try_step_up()`: el bigoti de pujada (`MutantDog.step_probe_distance = 1.6`, collider de 1,55 m de llarg) comprova el contacte real amb `test_move()`, mesura la superfície de dalt 0,10 m més enllà de la cara tocada i exigeix un sostre pla; un temporitzador de suport (0,5 s) impedeix que `_settle_on_ground()` el torni a baixar abans que el centre del cos acabi de passar el cantell. Si el jugador és més amunt que el gos (`MELEE_HEIGHT_TOLERANCE`, 0,18 m), el gos no mossega des de sota l'esglaó: continua avançant fins a pujar-hi. Els gossos tampoc no queden frenats per la càpsula del jugador (excepció de col·lisió i exclusió del seu RID en els raigs de pujada i de terra), de manera que poden enfilar-se a la vorera o a la plataforma encara que el jugador hi sigui a sobre.
- **Patrulla i alerta:** cada gos té punts de patrulla dins la seva zona (`MutantDogSpawner.ZONES`, 2-3 punts) i camina entre ells amb l'animació `Walk` (`Enemy._update_patrol()` a 1,3 m/s els normals i 1,5 m/s els rabiosos), s'atura uns segons amb `Idle` a cada punt i torna a marxar. Si el jugador fa soroll dins `hearing_range` (10 m normals, 12 m rabiosos; ajupit 0,32×, caminant 1,0×, corrent 1,25×, quiet 0), el gos queda en **alerta** encara que no el vegi: atura la patrulla, mira cap al soroll, reprodueix l'`Idle` un 32% més viu (`MutantDogModel.set_alerted()`), encén els ulls en ambre i deixa un gruny tènue (`AudioDirector.play_dog_alert()`). L'alerta caduca al cap de 4,5 s sense so; si guanya línia de visió dins del radi de detecció, passa a perseguir-te.
- **Repartiment del búnker (tutorial de combat):** 7 gossos: un sol gos mutant normal al vestíbul (primer contacte), i dos gossos a cadascuna de les altres sales: dos normals al magatzem, dos normals a la sala de generadors (sales laterals opcionals, transitables ajupit) i un normal més el rabiós a la sala de control. El passadís de control queda buit. La percepció curta (9 / 8 / 8 / 11 m) i la línia de visió eviten que tots s'activin alhora en entrar-hi; un cop detectat, cada gos et persegueix fins que el mates o surtis de l'escena (també si recules cap a la porta del búnker). `Enemy.separation_from_others()` manté separats els dos gossos d'una mateixa sala. El clavegueram manté els 4 gossos normals (2 d'exploració i 2 de combat).
- Nou ganxo `Enemy._apply_corpse_pose()`: el comportament per defecte (girar el cos 75°) queda per als enemics sense model animat; `MutantDog` el sobreescriu per reproduir `Death` o fixar-ne la pose final.
- `MutantDog._physics_process()` tria la locomoció; les accions d'un sol cop no es tallen fins que acaben (tret de la mort, que té prioritat).
- **Ús de `Enemy._apply_flash()`:** `MutantDog` el sobreescriu buit perquè el feedback de rebre mal és l'animació `Hit` (i el so de criatura ferida existent).

## Pipeline i fonts

Detalls complets, prompt, identificadors de tasca de Tripo, llicències, construcció i proves a `assets/models/creatures_source/README.md`:

- `assets/models/creatures_source/dog_mutant_raw.glb` — sortida rigada de Tripo (sense animacions), desada per reconstruir sense tornar a gastar crèdits.
- `prepare_dog_textures.py` / `opt_textures/` — textures optimitzades (difusa, normals, rugositat).
- `build_dog.py` — munta el material PBR, crea les sis accions a Blender (30 fps) i exporta el GLB final.

## Proves

- `fib/tests/test_mutant_dog_animations.gd` (4 proves): presència de l'esquelet i de les sis animacions amb bucles correctes i textura PBR incrustada; transicions Idle/Walk/Run/Attack/Hit/Death; `MutantDog` rep mal, ataca i deixa cadàver animat; el cadàver persistent apareix directament en la pose final de `Death`.
- `test_bunker.gd`, `test_notes_and_dogs.gd`, `test_loot_screen.gd` i `test_flashlight.gd` continuen cobrint la IA (inclosa la pujada de voreres i de la plataforma de les bombes, també amb el jugador al cantell o en diagonal), el botí i la persistència dels gossos.
- `fib/tests/test_dog_patrol.gd` (4 proves): punts de patrulla i oïda de tots els gossos del spawner, canvi de velocitat de l'`Idle` en alerta, recorregut entre punts amb `Walk`/`Idle` i alerta per so sense línia de visió (incloent-hi el factor de soroll ajupit i el pas a persecució quan es veu el jugador).
- `fib/tests/test_bunker_security_doors.gd` (3 proves): construcció de les quatre portes amb botons i finestres, obertura amb el botó, col·lisió desactivada en obrir, prompts, mirar i prémer el botó amb `interact` i absència de z-fighting.

## Límits coneguts

- El model i el rig parteixen d'una generació de Tripo Studio (compte personal de l'usuari); les animacions són fetes a Blender i no tenen root motion de joc (la translocació la fa `Enemy` i l'animació només mou l'esquelet).
- No hi ha variació de malla per gos ni LODs propis: tots els gossos comparteixen el mateix GLB i es diferencien pel nom (normal/rabiós), la salut, la velocitat i el to de so.
- L'atac aplica el mal a l'inici de l'animació (mateixa temporització que `Enemy`); no s'ha introduït cap retard de impacte per no canviar el balanç ni les proves existents.
