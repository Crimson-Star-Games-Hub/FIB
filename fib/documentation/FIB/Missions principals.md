---
tags: [disseny, narrativa, missions]
---

# Missions principals

El joc s'articula al voltant de **dues trames que es troben**: la peça orbital que l'Alcalde duia cap a Granada, i la guerra entre la Confederació de l'Ebre i la Segona Gran Horda per la presa de l'Ebre. Aquesta pàgina és el disseny tancat (decidit per l'usuari) i l'estat d'implementació, fase a fase.

## El nucli: una sola arma, dues guerres

La peça del naufragi és la **clau de designació orbital**: sense ella, els canons orbitals previs al virus són cecs. El canó SGV-003 que el Tecnat va restaurar a Morón és el **relé terrestre** d'aquell sistema —potent, però inútil sense la clau, i per això funciona com un bluff ([[Lore del Joc]]).

El transport al *CSCL Europa* era l'intent del Tecnat d'aconseguir la peça en secret (comprada als mercenaris sicilians que van saquejar la ZEM-056). L'Alcalde —desertor de la ZEM-005— coneix el carregament perquè el va atacar la mateixa gent que l'ataca a ell pels drons. La primera *delivery* cap al sud va quedar frustrada per la Guàrdia Atlàntica, i el Tecnat el va contractar a ell com a intermediari prescindible per completar-la.

## Trama A — L'Alcalde i la peça

1. **`despertar`** (fet): activar l'Inhibidor al búnker. Protegeix El Raso dels drons, però **no** dels androides moderns, immunes als inhibidors.
2. **La marxa**: complert el termini d'un dia, l'Alcalde deixa El Raso sol cap al sud (`alcalde_marxat`). La Successió comença llavors, sense saber ningú que no arribarà enlloc.
3. **L'emboscada** (fet, fase 1): unes hores després de marxar —6 h de joc, abans que cap viatge no arribi a Granada— els androides de la Guàrdia el maten al camí del sud i s'enduen només la peça. El cos queda **intacte** on ha caigut, a la clara entre les fàbriques (X 24, Z 99, al camí de les fàbriques): sense saquejar, sense ràbia; només el tall net de la bossa. El silenci, les branques cauteritzades i un fragment marcat ZEM-056 són tota la presentació de l'enemic nou: avançat, deshumanitzat i desconegut.
4. **`rastre_alcalde`** (fet, fase 1): en activar-se `alcalde_emboscat`, s'inicia la missió. Dos objectius: trobar el cos (`trobar_cos`, àrea `clara_alcalde` a la fitxa d'El Raso) i agafar l'**`itinerari_alcalde`** del cadàver (objectiu d'ítem; llegir-lo descobreix Granada). El cadàver el crea `raso_npc_spawner` com a `spawn_as_corpse`, persistent, amb l'Arc Voltage com a botí d'arma —que només surt del seu cadàver.
5. **A Granada, mai no hi és**: `granada_spawner` ja no crea l'Alcalde viu un cop emboscat (només la trampa del menú F1 el força). El 4.112 de la cua queda orfe: la registradora pot confirmar que mai es va presentar. La missió `torn_granada` i el diàleg `granada_alcalde.json` queden com a contingut de la trampa; la seva refosa com a investigació és pendent (vegeu el TO DO).
6. **Recuperar la peça** (pendent): els robots la treuen cap a la costa per a una recollida marítima o aèria. El rastre és una estela electromagnètica que la Salma pot detectar amb la ràdio. A la platja o al Dique, de nit, hi ha l'escorta —un android avançat que reutilitza la classe `Sentinel` (`is_robot`: no es deixa intimidar, sense barks) amb model i constants propis— i la peça és dins del seu xassís de transport. És el primer combat contra un android de la Guàrdia de veritat.
7. **Tres sortides, excloents** (pendent):
   - **Al Tecnat** (Sacromonte): el Consell activa els orbitals contra ZEM-005. La Guàrdia queda destruïda i el Tecnat entra fort a la guerra de l'Ebre —o es queda al marge si la relació no acompanya.
   - **A la Guàrdia** (final ocult i terminal): contacte només pel Cambista (prova: haver destruït l'Inhibidor o Mercat negre alt), trobada al Dique de Puerto Hundido. Ells creuen que els canons són de precisió; la plataforma, degradada, marca tot senyal irradiat = tothom. **La península crema i el joc s'acaba**: no hi ha batalla de la Presa.
   - **Destruir-la/amagar-la**: Electrònica alta o la Salma; a la bodega del naufragi. Ni un ni altre dispara mai; el Tecnat et retira la paraula.

Variant de seguretat: si el jugador mata l'Alcalde a El Raso abans que marxi (`alcalde_mort`), no hi ha emboscada ni cadàver al bosc, i el rastre es resol al poble (pendent d'implementar la branca; la successió ja hi funciona).

## Trama B — La guerra per l'Ebre

El fil conductor és logístic, com a *New Vegas* però sense Hoover: la columna és `tres_albarans` (subministraments a Granada/Zaragoza/M-Zero) i les escaramusses de carretera existents.

1. **Contacte**: entrar a les tres capitals (Assemblea de Zaragoza, corrals de M-Zero, Consell de Granada) i esbrinar què demana cadascú. Les missions d'origen ja hi apunten.
2. **Feines i sabotatges paral·lels**: combois d'aigua/energia per a la CdE, nuclis de sentinella per a la Horda, sabotejar les comportes o els pastors de l'altre bàndol. Cada feina mou relació **i** deixa un flag de suport, no només un número.
3. **Escaramusses**: combats a la carretera que, guanyats o perduts, consumeixen tropes d'un bàndol abans de la batalla.
4. **Suports** (es calculen en obrir l'última fase):
   - `govern_raso`: Javier/Vàndalos → homes per a la SGH; Carlos → guàrdia professional per a la CdE; Garcia → metges, només bonus; Andrés → refugiats, cap tropa.
   - **Tecnat**: orbitals actius → bombardeja la rereguarda de la Horda; peça destruïda → neutralitat històrica.
   - **Terra Lliure**: quan Terrassa/Hospital existeixin —si la CdE l'ha exterminat amb la teva ajuda, no ve ningú; si has fet la treva, lluita contra la Horda al costat de la CdE; si has exposat els secrets de la presa, ataca **tots dos** bàndols.
   - Barons (subministrament pagat) i Jesuïtes (evacuació civil).
5. **La batalla de la Presa**: nou escenari a la presa de l'Ebre (la maqueta de Zaragoza ja té la peça `9_presa`). Objectius jugables: assegurar/tallar comportes, deixar sense llum la casa de control i aguantar el pont. Els suports entren com a grups amb els sistemes de combat existents. Resultat: la CdE aguanta, la Horda pren la presa, o —si s'han sabotejat les comportes— **la presa es trenca i els dos exèrcits perden**.

## Decisions tancades

- La mort de l'Alcalde és **inevitable** i sempre a mans dels androides de la Guàrdia: cos intacte, professionals, sense variacions per culpable. L'Inhibidor no hi canvia res —contra androides no serveix— però sí que protegeix El Raso dels drons.
- Hi ha **tercera sortida** per a la peça: destruir-la o amagar-la.
- La batalla final és a **la Presa de l'Ebre**, no a una ciutat.
- Els Ghouls del Tecnat i el món d'abans: pendent de decidir (vegeu el TO DO, «Granada · què recorden els Ghouls»); el Consell pot explicar què són els orbitals sense memòria personal de la Guerra.
- **El jugador és petit**: cap líder de gran facció no parla amb desconeguts. L'accés és una escala (desconegut → conegut → de confiança → audiència per convocatòria després d'una gesta), i els líders només existeixen a l'escena convocada.
- **Les tres gestes de la CdE són alternatives lliures** (Puerto Hundido, Barcelona, Terra Lliure): capturar-ne una n'hi ha prou per a l'audiència, com Tarragona va bastar als Escipions. Dóna llibertat i rejugabilitat.
- **El President actual és Carles Soler i Puig** (l'anterior, Don Juan Francisco García, pertany a l'època de la Honorable Conquista).
- **El Consell del Tecnat no es veu mai**: parla la Subh per ell, darrere la porta.
- **SGH: les dues audiències no són excloents**, però hi ha tensió —cada fracàs és culpa de l'altre—. La ruta fàcil és la **coexistència fràgil**: el Vicari necessita la força bruta dels Matadores i el Gran Matador el control social del Purgatorio. Queda una subruta per dissenyar: que un dels dos pugui manar sobre l'altre.

## Estat d'implementació

- [x] **Fase 1 — L'emboscada i el rastre**: flags `alcalde_emboscat` / `alcalde_emboscada_objectiu_h` resolts per rellotge a `DialogueManager` (`resolve_mayor_ambush()`, 6 h després de la marxa); cadàver persistent intacte a la clara del camí del sud; `granada_spawner` sense Alcalde viu; missió `rastre_alcalde` amb waypoint; suite `test_rastre_alcalde.gd`.
- [x] **Fase 2 — La peça**: ítem `clau_orbital` (model provisional de nucli, icona pendent de renderitzar amb GPU), missió `estela_peca` que s'inicia en portar l'itinerari, diàleg nou de la Salma (`estela`, activa `salma_estela_fet`), escort `GuardiaAndroid` (variant de `Sentinel`: 240 PV, ull vermell, xapa fosca) que només espera a la platja un cop l'estela s'ha sentit, i la clau com a botí segur del cadàver. Suite `test_estela_peca.gd`.
- [x] **Fase 3 — Les tres sortides**: la peça es lliura a la registradora Subh a Granada (`peca_entregada_tecnat` + `orbital_tecnat_actiu`, +60 Tecnat), la destrueix la Salma amb Electrònica 40 (`peca_destruida`), o es porta a la Guàrdia pel Cambista —amb prova (Inhibidor destruït) o Mercat negre 30— i l'oficial del Dique (`puerto_dique_spawner`, diàleg `guardia_enviat`): activa `final_guarda_actiu`, mostra l'epíleg `final_guarda` de `SuccessionRegistry` i bloqueja tot viatge (`Journey.start` i `try_fast_travel`). `torn_granada` refosa com a investigació del 4.112 que mai no es va presentar, resolta amb la Subh. Suite `test_decisio_peca.gd`. Pendent de poliment: bloquejar també els portals a peu després del final.
- [x] **Fase 4 (primera part) — L'escala d'accés i les gestes**: la Delegada Clara ofereix les tres gestes (`gesta_puerto`, `gesta_barcelona`, `gesta_terra`; àrees a Puerto, Montjuïc i l'Hospital) i cobra la feta amb `gesta_cde`; convocatòria a l'Estrado i audiència del **President Carles Soler i Puig** (`asamblea_president`, només amb `cde_audiencia_convocada`), que felicita i assigna `preparacio_cde` (parlar amb la Clara + inspeccionar la presa). A M-Zero: spawner nou amb cacique, general i predicador diaris; `gesta_horda` (arena + 2 nuclis) → el General convoca el **Gran Matador** (`audiencia_gran_matador`, deixa `tensio_vicari_matador`); `penitencia_horda` (Zona Cero) → convocatòria del **Vicari** (`audiencia_vicari`), amb variant freda si el Matador ja t'ha rebut. Les audiències no s'exclouen. Suite `test_fase4.gd`.
- [x] **Fase 4 (segona part) — La guerra de l'Ebre**: cadena `marxa_ebre` (tria de bàndol amb la Clara o amb el General —una sola vegada—, escaramussa del Puente de Piedra amb `AssaultEncounter`, subministrament de combustible de la ruta dels albarans); el torn del Tecnat progressa amb la Subh fins a l'audiència formal (`tecnat_audiencia_feta`, si hi ha la peça o la presentació de la Salma i relació ≥40; el Consell continua sense veure's); la subruta de domini Matador↔Vicari (`matador_domina_vicari` / `vicari_domina_matador`); i les conseqüències físiques de les gestes (guàrdies confederats al Dique i a Montjuïc, vigilància a la porta de l'Hospital si Terra Lliure ha estat exposada). Suite `test_fase4b.gd`.
- [x] **Fase 5 (esquelet jugable) — La batalla de la Presa**: a la sala de la Presa i l'Esclusa de Zaragoza, l'`Oficial de la Presa` (`zaragoza_batalla_spawner`) permet sabotejar les comportes o armar la batalla; la missió `batalla_presa` demana les tres àrees (comportes, casa de control, pont) i guanyar l'encontre, amb suports calculats dels flags (`supports_for`: govern del Raso, orbitals/audiència del Tecnat, Terra Lliure exposada, Barons; o bé Vàndalos, audiències de la SGH i domini). Tres epílegs nous (`presa_cde`, `presa_horda`, `presa_trencada`). **Pendent de partida a mà**: calibrar posicions/alçades i combatents.
