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
6. **Recuperar la peça** (fet): els robots la treuen cap a la costa per a una recollida marítima o aèria. El rastre és una estela electromagnètica que la Salma pot detectar amb la ràdio. A la platja o al Dique, de nit, hi ha l'escorta —un android avançat que reutilitza la classe `Sentinel` (`is_robot`: no es deixa intimidar, sense barks) amb model i constants propis— i la peça és dins del seu xassís de transport. És el primer combat contra un android de la Guàrdia de veritat.
7. **Tres sortides, excloents** (fet):
   - **Al Tecnat** (Sacromonte): el Consell activa els orbitals contra ZEM-005. La Guàrdia queda destruïda i el Tecnat entra fort a la guerra de l'Ebre —o es queda al marge si la relació no acompanya.
   - **A la Guàrdia** (final ocult i terminal): contacte només pel Cambista (prova: haver destruït l'Inhibidor o Mercat negre alt), trobada al Dique de Puerto Hundido. Ells creuen que els canons són de precisió; la plataforma, degradada, marca tot senyal irradiat = tothom. **La península crema i el joc s'acaba**: no hi ha batalla de la Presa; en tancar la crònica es torna al menú i aquell moment no es desa.
   - **Destruir-la/amagar-la**: Electrònica alta o la Salma; a la bodega del naufragi. Ni un ni altre dispara mai; el Tecnat et retira la paraula.

Variant de seguretat: si el jugador mata l'Alcalde a El Raso abans que marxi (`alcalde_mort`), no hi ha emboscada ni cos al bosc. L'itinerari és al seu cadàver (`ajuntament_spawner`) i la trama continua des d'allà.

**El clar** té un punt que es mira amb [E] (`alcalde_rastre`): branques tallades i cremades, tres marques rodones sense petjades, la bossa amb els diners dins i el buit de la peça. Un cop vist (`alcalde_vist`), es pot explicar a en Carlos, que entén qui ha estat i vol que no se sàpiga.

**Qui pot apuntar i qui no.** La clau diu *on*; el relé de Morón en corregeix el tret. El Tecnat té totes dues coses i pot triar un blanc. La Guàrdia només té la clau: la plataforma dispara sobre cada senyal irradiat.

**El tret del Tecnat** (`orbital_objectiu`: `zem005`, `horda` o `amenaca`) n'és un de sol i costa tres setmanes sense dessalar a Granada. Contra la Horda, treu atacants de cada onada.

## Trama B — La guerra per l'Ebre

El fil conductor és logístic, com a *New Vegas* però sense Hoover: la columna és `tres_albarans` (subministraments a Granada/Zaragoza/M-Zero) i les escaramusses de carretera existents.

1. **Contacte**: entrar a les tres capitals (Assemblea de Zaragoza, corrals de M-Zero, Consell de Granada) i esbrinar què demana cadascú. Les missions d'origen ja hi apunten.
2. **Feines i sabotatges paral·lels**: combois d'aigua/energia per a la CdE, nuclis de sentinella per a la Horda, sabotejar les comportes o els pastors de l'altre bàndol. Cada feina mou relació **i** deixa un flag de suport, no només un número.
3. **Escaramusses**: combats a la carretera que, guanyats o perduts, consumeixen tropes d'un bàndol abans de la batalla.
4. **Suports** — la taula és a `scripts/war/presa_forces.gd`, i cada contingent hi té el perquè:

| Bàndol | Contingent | Hi és si... | Per què hi va |
|---|---|---|---|
| CdE | Guarnició (26; un terç menys si s'ha exposat Terra Lliure) i torn de nit (14) | sempre | hi viuen |
| CdE | El Raso (10) | `govern_raso` = `carlos` | vol cable elèctric |
| CdE | Terra Lliure (8) | `terra_lliure_treva` | l'hospital va amb aquesta llum |
| CdE | Tecnat (4) | audiència feta, i la clau ni destruïda ni donada a la Guàrdia | compra blat de l'Ebre |
| CdE | Ports (6 + 6) | gestes de Barcelona i de Puerto Hundido | els combois tornen a arribar |
| Horda | Colla d'en Brama (38) i colles de l'erm (16); un quart menys amb el tret orbital | sempre | qui pren el riu beu primer |
| Horda | Vàndalos (10) | `govern_raso` = `vandalo` | en Javier paga protecció |
| Horda | Matadores (8, +5 si dominen) i penitents (8, +5 si dominen) | les audiències | botí, i decidir què es fa amb l'aigua |

   El que tingui l'enemic també es compta: reforça les onades o la guarnició.
5. **La batalla de la Presa** (`PresaBattle`, a Zaragoza i en viu):
   - **Tres llocs**: el Puente de Piedra, les comportes i la sala de turbines. Un lloc perd resistència quan hi ha atacants i ningú que el defensi. Si en cau un, la Horda hi aboca més gent, que va cap a la sala; però es pot recuperar.
   - **Amb la CdE**, s'aguanten cinc onades (12, 16, 20, 24 i 28 persones, més els aliats de la Horda). A l'última ve el cacic Brama pel pont; si cau ell, la Horda es retira.
   - **Amb la Horda**, es prenen els tres llocs en un quart d'hora. Hi ha una metralladora al cap del pont, un franctirador a cada torre, morters i relleus que arriben de la ciutat. La metralladora atura la colla als sacs fins que el jugador en mata el tirador. Per cada lloc pres creuen el riu onze persones més. Quan només queda un lloc, hi surt la **Capitana Gascón** amb la seva guàrdia: «No passareu!». Vençuda, no mor: el jugador tria si l'executa, la fa presonera o la deixa anar (`gascon_desti`), i surt a la crònica i a la presa.
   - Es pot perdre.
   - **Com passa la Horda**: pel pont i per un empostissat que munta damunt la resclosa (`SiegeGangway`).
   - **Abans**: cal guanyar l'escaramussa del pont i portar a l'oficial (Capitana Gascón o Capatàs Rejón) **20 L de combustible** (les comportes resisteixen més) o **4 farmacioles** (els aliats es curen). També es tria on van els reforços.
   - **Sabotatge**: als quadres de la passera, amb 3 de pólvora o Mecànica 40. Es pot desfer fins que comença la batalla.
6. **Què se'n fa de la presa** — ho decideix qui guanya, al quadre general (`presa_decisio`): `assemblea`, `comuna` (cal la treva), `tribut`, `purga` (cal que el Vicari mani) o `trencada`. Cada decisió canvia qui guarda la presa i té crònica pròpia a `scripts/war/war_chronicles.gd`, amb paràgrafs segons el que s'ha fet abans.

### Les gestes

Es demanen a la Clara amb relació 10 o més. Caminar fins al lloc no n'hi ha prou:

- **Barcasses buides** (Puerto Hundido): fer fora qui ocupa el Cauce i el Dique. Si s'ha denunciat l'Amparo i en Vicent, n'hi ha un menys a cada lloc.
- **Tres camions de tres** (Barcelona): recuperar el control de Montjuïc i la torre del telefèric.
- **Sota les benes** (Terrassa): dues proves per mirar i tres coses a dir-ne. Exposar-los (`terra_lliure_exposada`), portar la treva que demana la Doctora Vila (`terra_lliure_treva`) o callar (`terra_lliure_callada`, que no obre l'audiència).
- **L'ós de la Monumental** (Horda): tocar la campana, vèncer l'ós i lliurar dos nuclis.
- **Vuit hores de vidre** (Purgatorio): la penitència fa passar vuit hores i treu el 45 % de la salut; amb Astúcia 25 es pot fingir, i el Vicari ho sap.

## Decisions tancades

- La mort de l'Alcalde és **inevitable** i sempre a mans dels androides de la Guàrdia: cos intacte, professionals, sense variacions per culpable. L'Inhibidor no hi canvia res —contra androides no serveix— però sí que protegeix El Raso dels drons.
- Hi ha **tercera sortida** per a la peça: destruir-la o amagar-la.
- La batalla final és a **la Presa de l'Ebre**, no a una ciutat.
- Els Ghouls del Tecnat i el món d'abans: pendent de decidir (vegeu el TO DO, «Granada · què recorden els Ghouls»); el Consell pot explicar què són els orbitals sense memòria personal de la Guerra.
- **El jugador és petit**: cap líder de gran facció no parla amb desconeguts. L'accés és una escala (desconegut → conegut → de confiança → audiència per convocatòria després d'una gesta), i els líders no es deixen veure fins que et convoquen.
- **Les tres gestes de la CdE són alternatives lliures** (Puerto Hundido, Barcelona, Terra Lliure): capturar-ne una n'hi ha prou per a l'audiència, com Tarragona va bastar als Escipions. Dóna llibertat i rejugabilitat.
- **El President actual és Carles Soler i Puig** (l'anterior, Don Juan Francisco García, pertany a l'època de la Honorable Conquista).
- **El Consell del Tecnat no es veu mai**: parla la Subh per ell, darrere la porta.
- **SGH: les dues audiències no són excloents**, però hi ha tensió —cada fracàs és culpa de l'altre—. La ruta fàcil és la **coexistència fràgil**: el Vicari necessita la força bruta dels Matadores i el Gran Matador el control social del Purgatorio. Amb totes dues audiències fetes, es pot empènyer un dels dos a manar sobre l'altre; només un.

## Estat d'implementació

Totes les fases es poden jugar de punta a punta. Proves: `test_rastre_alcalde`, `test_estela_peca`, `test_decisio_peca`, `test_fase4`, `test_fase4b` i `test_presa_batalla`. La batalla sencera se simula amb `tools/presa_batalla_check.gd -- cde` o `-- horda`.

Falta (vegeu el [[TO DO]]):

- Jugar-la a mà per calibrar-ne la dificultat i la durada.
- Revisar tots els textos nous, que són de la IA i consten com a `pending` al registre.

### On és cada cosa

| Peça | Fitxer |
|---|---|
| Qui hi va i onades | `scripts/war/presa_forces.gd` |
| Resistència dels llocs | `scripts/war/presa_front.gd` |
| Coordenades | `scripts/war/presa_ground.gd` |
| Direcció de la batalla i marcador | `scripts/war/presa_battle.gd` (comú), `presa_defence.gd`, `presa_assault.gd`, `presa_status.gd` |
| Sacs, torres, metralladora i campament | `scripts/war/presa_fieldworks.gd` |
| Armes fixes, morters i caixes | `scripts/war/war_machine_gun.gd`, `war_sniper.gd`, `war_shell.gd`, `war_crate.gd` |
| Caps finals i la seva barra | `scripts/war/war_champion.gd`, `champion_bar.gd` |
| Com marxen els soldats | `scripts/npc_march.gd` |
| Com queda la presa | `scripts/war/presa_aftermath.gd` |
| Combatents per tipus | `scripts/war/war_fighters.gd` |
| Escaramussa per flags | `scripts/war/war_skirmish.gd` |
| Cosa que s'examina amb [E] | `scripts/war/dialogue_point.gd` |
| Arena i penitència | `scripts/war/arena_trial.gd`, `scripts/m_zero_crater_spawner.gd` |
| Cròniques | `scripts/war/war_chronicles.gd` |
