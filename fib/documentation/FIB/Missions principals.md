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
3. **L'última nit** (fet): trenta hores després de marxar, quatre androides de la Guàrdia l'atrapen a la [[Venta del Contador]], al port, a mig camí de Granada. Treu la gent de la casa, els aguanta tota la nit i en tomba tres. El quart se'n va cap a la costa amb la peça, arrossegant un costat. Ell surt pel seu peu, s'asseu a la porta de cara a la carretera i es corda l'americana. Els diners hi són tots: només falta la peça.
4. **La notícia** (fet): quan mor **no comença cap missió**. `rastre_alcalde` s'activa amb `alcalde_noticia`, que arriba per qualsevol d'aquests camins:
   - **El traginer del port**, a la Plaça Major d'El Raso: és la via principal. Hi és des que l'Alcalde mor fins que el jugador se n'assabenta, i crida qui passa a prop (`raso_port_carter.gd`). No depèn de qui mana ni de qui és viu.
   - **El traginer** de qualsevol capital ho diu d'entrada, sense que l'hi preguntin.
   - **Qui guanya la Successió** ho diu en donar la recompensa i, si l'Alcalde mor més tard, el primer cop que s'hi torna a parlar.
   - **En Carlos**, si se li pregunta mentre dura la Successió: esperava un paper des de la venta i el paper no ha baixat.
   - **Passant-hi**: de Ciudad Caos a Granada, amb vehicle o caravana, sempre es veu la casa, les tres màquines i l'home de la porta (`travel_events/venta_del_port.json`). Es pot parar allà mateix.
   - **Arribant-hi** pel teu compte.

   Rebre la notícia sempre posa la venta al mapa. Una conversa del carrer també la descobreix i envia cap al traginer, però no comença la missió.

   La missió té dos objectius: trobar el cos (`trobar_cos`, àrea `venta_alcalde`) i agafar l'**`itinerari_alcalde`**. El cos el crea `venta_contador_spawner`, persistent, amb l'Arc Voltage a la falda, que només surt d'aquí.
5. **A Granada, mai no hi és**: `granada_spawner` ja no crea l'Alcalde viu un cop mort (només la trampa del menú F1 el força). El 4.112 de la cua queda orfe: la registradora pot confirmar que mai es va presentar. La missió `torn_granada` i el diàleg `granada_alcalde.json` queden com a contingut de la trampa; la seva refosa com a investigació és pendent (vegeu el TO DO).
6. **Recuperar la peça** (fet): els robots la treuen cap a la costa per a una recollida marítima o aèria. El rastre és una estela electromagnètica que la Salma pot detectar amb la ràdio. A la Platja del Naufragi, a la vora de l'aigua i a ponent del buc, hi ha l'escorta —un android avançat que reutilitza la classe `Sentinel` (`is_robot`: no es deixa intimidar, sense barks) amb model i constants propis— i la peça és dins del seu xassís de transport. És el primer combat contra un android de la Guàrdia de veritat. Es veu tan bon punt s'arriba a la cala: una **balisa** (`guardia_beacon.gd`) fa pampallugues vermelles i xiula al seu costat fins que l'escorta cau.
7. **Tres sortides, excloents** (fet):
   - **Al Tecnat** (Sacromonte): el Consell activa els orbitals contra ZEM-005. La Guàrdia queda destruïda i el Tecnat entra fort a la guerra de l'Ebre —o es queda al marge si la relació no acompanya.
   - **A la Guàrdia** (final ocult i terminal): contacte només pel Cambista (prova: haver destruït l'Inhibidor o Mercat negre alt), trobada al Dique de Puerto Hundido. Ells creuen que els canons són de precisió; la plataforma, degradada, marca tot senyal irradiat = tothom. **La península crema i el joc s'acaba**: no hi ha batalla de la Presa; en tancar la crònica es torna al menú i aquell moment no es desa.
   - **Destruir-la/amagar-la**: Electrònica alta o la Salma; a la bodega del naufragi. Ni un ni altre dispara mai; el Tecnat et retira la paraula.

Variant de seguretat: si el jugador mata l'Alcalde a El Raso abans que marxi (`alcalde_mort`), no hi ha setge ni cos a la venta. L'itinerari és al seu cadàver (`ajuntament_spawner`) i la trama continua des d'allà. Si no l'agafa, en Carlos, el Rector i el guàrdia de l'Ajuntament comenten que duia papers a sobre.

**El que es pot mirar** a la venta amb [E]: una màquina de l'era (`venta_maquina`), la sala on es va fer fort (`venta_dins`) i la porta (`alcalde_rastre`), que posa `alcalde_vist`. Aleshores es pot explicar a en Carlos, que vol que no se sàpiga, i demanar a la ventera que l'enterri (`alcalde_enterrat`).

**Qui pot apuntar i qui no.** La clau diu *on*; el relé de Morón en corregeix el tret. El Tecnat té totes dues coses i pot triar un blanc. La Guàrdia només té la clau: la plataforma dispara sobre cada senyal irradiat.

**El tret del Tecnat** (`orbital_objectiu`: `zem005`, `horda` o `amenaca`) n'és un de sol i costa tres setmanes sense dessalar a Granada. Si apunta a la Horda, **es crida a mig combat**: defensant la presa, el jugador el dispara des del designador del quadre de la sala (`PresaCommands.call_orbital`, un cop: morts al radi, un quart de la cua esmenat i la terra cremada); atacant-hi, el Tecnat el dispara contra la teva columna quan ja has pres dos llocs. Si la clau és feta trossos o és de la Guàrdia, no hi ha tret: la guerra sense miracles.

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
| Horda | Colla d'en Brama (38) i colles de l'erm (16) | sempre | qui pren el riu beu primer |
| Horda | Vàndalos (10) | `govern_raso` = `vandalo` | en Javier paga protecció |
| Horda | Matadores (8, +5 si dominen) i penitents (8, +5 si dominen) | les audiències | botí, i decidir què es fa amb l'aigua |

   El que tingui l'enemic també es compta: reforça les onades o la guarnició.
   **La riba nord** (missió `riba_nord`, just després de triar bàndol): la Horda arriba per la carretera i pren el Control Norte, que **cau sempre**. Amb la Horda, el jugador l'assalta; amb la CdE, cobreix la gent que fuig pel pont, i els que se salven són a la batalla. Després de parlar amb l'oficial i descansar, el campament ja és dret, i comença l'escaramussa del pont. Guanyat el pont, l'altra riba queda plena d'enemics fins que es dona el senyal.
5. **La batalla de la Presa** (`PresaBattle`, a Zaragoza i en viu):
   - **Tres llocs**: el Puente de Piedra, les comportes i la sala de turbines. Un lloc perd resistència quan hi ha atacants i ningú que el defensi. Si en cau un, la Horda hi aboca més gent, que va cap a la sala; però es pot recuperar.
   - **Amb la CdE**, s'aguanten cinc onades (15, 19, 23, 25 i 30 persones, més dos ferits que tornen a cada una i els aliats de la Horda). A l'última ve el cacic Brama pel pont: creua darrere la seva muralla i **hi mor, al pont**, amb última paraula i dos segons de silenci abans de la retirada; no hi ha tria. Defensa a primera llum (l'hora es fixa a les 06:48 durant la batalla).
   - **Darrere del mur nord** hi ha el campament de la Horda, amb tres objectius opcionals: la pólvora dels morters, el metge i l'aigua. Cadascun fa la batalla més fàcil, però per anar-hi cal deixar els llocs a mans dels altres.
   - **Amb la Horda**, es prenen els tres llocs en un quart d'hora, al capvespre (les 17:48). Hi ha una metralladora al cap del pont, un franctirador a cada torre, morters i relleus que arriben de la ciutat. La metralladora atura la colla als sacs fins que el jugador en mata el tirador. Per cada lloc pres creuen el riu onze persones més, i amb dos llocs presos el Tecnat crema la rereguarda si té el tret a punt. Quan només queda un lloc, hi surt la **Capitana Gascón** amb la seva guàrdia: «No passareu!». Es replega per fases (l'últim lloc → mig passeig → davant de la sala), i a l'última fase crida «Obriu-ho tot!»: si ningú no l'atura en 22 s, les comportes s'obren i l'aigua escombra el pont i la passera, i l'assalt acaba a la sala. Vençuda, no mor: el jugador tria si l'executa, la fa presonera o la deixa anar (`gascon_desti`), i surt a la crònica i a la presa.
   - **El que el jugador mana a mig combat** (punts amb [E] de `PresaCommands`): el **designador orbital** si hi ha tret; **ordres de reforç** a l'oficial («reforça el pont / les comportes / la sala», amb 45 s de refredament, de la reserva o redirigint els més propers); i defensant, amb dos llocs caiguts, **obrir les comportes** com a últim recurs: l'aigua triga 7 s a baixar, escombra els dos passos i només deixa arribar un de cada tres dels que hi venien, però **rebenta les turbines** (`presa_turbines_rebentades`), i sense turbines no hi ha decisió que valgui: la presa es trenca. La **metralladora es pot servir**: amb el tirador caigut, [E] al seient, apuntar amb la càmera i disparar amb l'atac (320 trets de cinta; algú a tocar per darrere et fa baixar).
   - Es pot perdre.
   - **Com passa la Horda**: pel pont i per un empostissat que munta damunt la resclosa (`SiegeGangway`).
   - **D'on vénen**: la Horda, de les tendes del campament; la CdE, dels carrers de la ciutat. Els que guardaven la riba nord van davant de la primera onada.
   - **Abans**: cal fer «La riba nord», guanyar l'escaramussa del pont i portar a l'oficial (Capitana Gascón o Capatàs Rejón) **20 L de combustible** (les comportes resisteixen més) o **4 farmacioles** (els aliats es curen). També es tria on van els reforços.
   - **Sabotatge**: als quadres de la passera, amb 3 de pólvora o Mecànica 40. Es pot desfer fins que comença la batalla. Amb la Horda, només abans de guanyar el pont: després ja no s'hi pot arribar.
6. **Què se'n fa de la presa** — ho decideix qui guanya, al quadre general (`presa_decisio`): `assemblea`, `comuna` (cal la treva), `tribut`, `purga` (cal que el Vicari mani) o `trencada` (i forçada si les turbines han petat obrint les comportes). Cada decisió canvia qui guarda la presa i té crònica pròpia a `scripts/war/war_chronicles.gd`, amb paràgrafs segons el que s'ha fet abans: el tret cridat per algú, l'aigua baixada i el **llibre de baixes per contingent** («la Guarnició de la presa hi va perdre 5 dels seus») surten a la crònica.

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

Totes les fases es poden jugar de punta a punta. Proves: `test_rastre_alcalde`, `test_estela_peca`, `test_decisio_peca`, `test_fase4`, `test_fase4b`, `test_riba_nord` i `test_presa_batalla`. La batalla sencera se simula amb `tools/presa_batalla_check.gd -- cde|horda [heroi=1] [epica=1]` (`epica=1` crida també el tret orbital i obre les comportes defensant, quan toca).

El programa «èpic» de la batalla (2027-01-02, branca `codi/presa-epica`) hi ha afegit: el tret orbital cridat pel jugador (i el seu mirall contra la Horda), la metralladora tripulable, les comportes que s'obren a les dues bandes, els caps amb escenari (Brama mor al pont; Gascón es replega fins davant de la sala), les ordres a l'oficial, l'hora fixa de la batalla (primera llum / capvespre) amb tambor d'onada i silenci de cap caigut, i el llibre de baixes a la crònica. Els textos nous són esborranys de la IA: consten com a `pending` i cal signar-los a mà abans de doblar-los.

Falta (vegeu el [[TO DO]]):

- Jugar-la a mà per calibrar-ne la dificultat i la durada, ara també amb el tret, la metralladora servida i les comportes.
- Revisar tots els textos nous, que són de la IA i consten com a `pending` al registre.

### On és cada cosa

| Peça | Fitxer |
|---|---|
| Qui hi va i onades | `scripts/war/presa_forces.gd` |
| Resistència dels llocs | `scripts/war/presa_front.gd` |
| Coordenades | `scripts/war/presa_ground.gd` |
| Direcció de la batalla i marcador | `scripts/war/presa_battle.gd` (comú), `presa_defence.gd`, `presa_assault.gd`, `presa_status.gd` |
| Sacs, torres, metralladora i avançada de la Horda | `scripts/war/presa_fieldworks.gd` |
| De qui és la riba nord i per on s'entra a la ciutat | `scripts/war/ebre_front.gd`, `ebre_vehicles.gd` |
| Missió «La riba nord» | `scripts/war/riba_nord.gd`, `quests/riba_nord.json` |
| Mur nord, campament i riba ocupada | `scripts/war/north_wall.gd`, `horda_camp.gd`, `war_occupation.gd`, `war_banks.gd` |
| Sabotatges al campament de la Horda | `scripts/war/presa_raids.gd` |
| Armes fixes (la metralladora, també servida pel jugador), morters i caixes | `scripts/war/war_machine_gun.gd`, `war_sniper.gd`, `war_shell.gd`, `war_crate.gd` |
| Tret orbital, ordres i comportes a mig combat | `presa_commands.gd` (`call_orbital`, `order_reinforce`, `open_gates`), `orbital_flash.gd` |
| Sons de guerra (banya, sirena, tambor) | `tools/make_war_sounds.py` → `assets/Sounds/Ambiance/guerra/` |
| Caps finals i la seva barra | `scripts/war/war_champion.gd`, `champion_bar.gd` |
| Com marxen els soldats | `scripts/npc_march.gd` |
| Com queda la presa | `scripts/war/presa_aftermath.gd` |
| Combatents per tipus | `scripts/war/war_fighters.gd` |
| Escaramussa per flags | `scripts/war/war_skirmish.gd` |
| Cosa que s'examina amb [E] | `scripts/war/dialogue_point.gd` |
| Arena i penitència | `scripts/war/arena_trial.gd`, `scripts/m_zero_crater_spawner.gd` |
| Cròniques | `scripts/war/war_chronicles.gd` |
