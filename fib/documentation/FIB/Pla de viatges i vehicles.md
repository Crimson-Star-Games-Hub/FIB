---
tags: [pla, mecanica, mapa, vehicles]
---

# Pla de viatges i vehicles

Proposta del 2026-12-31. **Les sis fases són fetes.** L'estat real és a [[Mecàniques del joc]]; el que queda per provar o decidir, a [[TO DO]].

Dins d'una província es va a peu. Per anar a una altra cal un vehicle, combustible i racions. El viatge no és instantani: es veu avançar pel mapa i hi poden passar coses.

## 1. El flux de la partida

1. El jugador comença a **El Raso** i pot anar a peu a Ciudad Caos **quan vulgui**, amb la Successió feta o no.
2. A El Raso hi ha una missió per aconseguir el **primer cotxe**.
3. Parlant, escoltant i llegint, el jugador **sent a parlar** de les altres capitals, que llavors surten al mapa.
4. Amb el cotxe tria: seguir l'Alcalde a Granada, anar a M-Zero, a Puerto Hundido... El límit és el dipòsit, no la història.
5. Els vehicles millors són recompenses de missions.

## 2. Regles

### Com es descobreix una capital

**Decidit per l'usuari:** només es pot viatjar a una capital si algú te n'ha parlat, si ho has sentit en una conversa o si ho has llegit en un paper o un mapa. Tenir cotxe no n'obre cap.

Les fites es queden i s'hi han afegit fonts:

| Capital | A El Raso i voltants | A Ciudad Caos i més enllà |
|---|---|---|
| Granada | L'Alcalde (ja escrit). Si mor abans, un paper al seu cos | Delegació del Tecnat (fita actual) |
| M-Zero | Conversa de fons al carrer d'El Raso | Corrals de la Horda, a La Estación (fita actual) |
| Puerto Hundido | El Pescador | Vies de llevant de La Estación (fita actual) |
| Zaragoza | — | Embaixada de la Confederació (fita actual i l'Embajadora Clara) |
| Barcelona | Quadern de bord a la Platja del Naufragi | El Dique de Puerto Hundido (fita actual) |

- Cada capital té **dues fonts com a mínim**, i cap no depèn d'un sol personatge que pugui morir.
- Granada, M-Zero i Puerto Hundido es poden descobrir sense sortir de la província inicial.
- Un avís diu què has descobert i qui t'ho ha dit.
- Una conversa només compta si el jugador l'ha sentida sencera i de prop.

### A peu, en vehicle, amb caravana

| Mitjà | On va | Què costa |
|---|---|---|
| **A peu** | Només dins de la província | Racions i hores, com ara |
| **Vehicle propi** | A qualsevol capital descoberta que quedi dins de l'abast del dipòsit | Combustible, racions i hores |
| **Caravana** | De capital a capital descoberta | Vaines i moltes hores. El vehicle es queda on era |
| **Tren** | Una sola línia: Ciudad Caos – Puerto Hundido | Un bitllet barat (14 Vaines), després de la missió «La quarta via» |

- **Ningú no es queda atrapat.** Si no pots pagar la caravana, hi vas d'escorta: de franc, però amb un combat segur. L'Alcalde ja parla de caravanes, i el model `SCO_CamionCaravana` ja és fet.
- La marxa forçada actual (perdre salut si falten racions) es queda, però només dins d'una província.
- El vaixell de Barcelona al Dique es manté igual.

### El combustible

- L'objecte és **Combustible (1 L)**: s'apila, pesa 0,8 kg i s'aboca des del panell del vehicle. Havia de ser de 5 L, però per litres no hi ha mai cap llauna mig plena i es compra just el que falta.
- D'on surt: botigues, botí, recompenses i **xuclar el dipòsit** dels cotxes espatllats (un sol cop cadascun, de 0 a 5 L; amb més Mecànica se'n treu més).
- Preu de partida: 2 Vaines el litre. Anar d'El Raso a Granada costaria unes 52 Vaines. Cal provar-ho jugant.
- Cada capital té **un venedor que sempre en té**.

### Els vehicles

La posició, els litres i la càrrega de cada vehicle són persistents. **El cotxe és on l'has deixat**: si te'n vas amb caravana, l'has d'anar a buscar.

| Vehicle | Model (ja fet) | Dipòsit | Consum | Abast | Maleter | Com s'aconsegueix |
|---|---|---|---|---|---|---|
| Utilitari | `RV_CarMini60` | 30 L | 10 L/100 km | 300 km | 60 kg | Missió d'El Raso |
| Moto amb sidecar | `RV_MotorcycleSidecar` | 18 L | 5 | 360 km | 40 kg | La Encarna, a El Arrabal: «Vuit mesos de retard» |
| Berlina oficial | `RV_CarLimoDeco` | 80 L | 20 | 400 km | 120 kg | Qui governi El Raso en acabar la Successió, a la plaça |
| Pick-up | `RV_PickupOld` | 60 L | 15 | 400 km | 250 kg | A Granada, del pare de la Manuela: «Fulles de taronger» |
| Furgoneta | `RV_VanDelivery` | 70 L | 16 | 435 km | 450 kg | El traginer d'El Arrabal: «Tres albarans» |
| Camió militar | `RV_TruckMilitary` | 150 L | 30 | 500 km | 900 kg | Abandonat a M-Zero: «El botó vermell» |

**Tots sis són fets.** La camioneta era del pare de la Manuela, que dona la corretja si se li fa un encàrrec. M-Zero encara no té gent, i el camió no és de ningú.

El jugador carrega uns 100 kg, així que fins i tot l'utilitari es nota. L'abast s'allarga portant combustible al maleter, que ocupa pes: aquesta és la decisió de cada viatge.

La resta de cotxes del món segueixen espatllats i no s'obren com a vehicle.

### Distàncies

Surten del mapa global: 870 km per unitat de mapa. Dins d'una província, 60 km per unitat, que deixa El Raso a uns 31 km de Ciudad Caos.

| km | Granada | Puerto Hundido | M-Zero | Zaragoza | Barcelona |
|---|---|---|---|---|---|
| **Ciudad Caos** | 230 | 174 | 349 | 409 | 464 |
| **Granada** | – | 367 | 362 | 550 | 668 |
| **Puerto Hundido** | | – | 289 | 245 | 302 |
| **M-Zero** | | | – | 275 | 487 |
| **Zaragoza** | | | | – | 235 |

Des d'El Raso cal sumar-hi 31 km. Amb l'utilitari ple s'arriba a Granada (261) i a Puerto Hundido (205). Per a M-Zero (380) calen 10 L més al maleter. Zaragoza i Barcelona demanen fer escala o un vehicle millor.

### Temps i racions

- En vehicle, 50 km/h; en caravana, 25 km/h. A Granada s'hi triga unes 5 hores de joc en cotxe.
- En vehicle es gasta 1 ració per cada 8 hores començades. A peu es manté el cost actual.
- **Les hores compten de debò:** corren per a la sortida de l'Alcalde (1 dia) i per a la Successió (7 dies).

## 3. Obrir El Raso

**Fet a la fase 1**, i la carretera a peu, a la fase 3. El que segueix és el punt de partida.

Avui el pas a Ciudad Caos es tanca en tres llocs, i cal tocar-los tots tres:

1. **La barrera** (`raso_caos_gate.gd`): ha de ser oberta sempre i la sortida no ha de demanar cap flag.
2. **El Vigilante** (`caos_control.json`): ara diu que no passa ningú. Cal reescriure'l; pot ser ell qui avisi que fora de la província, sense vehicle, no s'hi va.
3. **L'epíleg de la Successió** (`hud.gd`): en tancar-lo **teletransporta el jugador a Ciudad Caos**.

El tercer punt és el més delicat. La Successió venç als 7 dies, i el jugador ara podrà ser a Granada quan passi. Sense canviar-ho, l'epíleg s'obriria sol i se l'enduria a l'altra punta del mapa.

- L'epíleg passa a ser només una crònica. Si ets fora d'El Raso, t'arriba com una notícia quan acabes el viatge.
- Els textos dels epílegs que acaben amb «vas marxar cap a Ciudad Caos» s'han de retocar.
- El termini de 7 dies es manté, amb un avís abans de sortir si el viatge el farà vèncer.

També canvia la **carretera a peu cap a Ciudad Caos**: passarà per la pantalla de viatge i tindrà el mateix cost que des del mapa. Si no, travessar la porta seria una manera gratuïta d'evitar-ho tot. La Platja i el Camp, que són a tocar, es queden com ara.

## 4. La missió del primer cotxe

**«Sota la lona».** En **Paco** té un cotxe tapat al costat de la casa ranchera (`RV_CarCovered`). Feta: vegeu [[Mecàniques del joc]].

1. Parla amb en Paco, o aixeca la lona pel teu compte.
2. Aconsegueix tres coses, en l'ordre que vulguis:
   - **tres bateries** (botiga del mercat o taller de La Estación);
   - una **corretja** (Fàbrica Hierros del Mar);
   - **10 litres de combustible** (bidons del búnker, o xuclats dels cotxes del poble).
3. Munta-ho tot. Amb Mecànica 20 pots fabricar la corretja amb cuir i ferralla.
4. En Paco et dona les claus.

- Es pot fer abans, durant o després de la Successió, i sense passar per Ciudad Caos.
- Si en Paco mor, el cotxe i les peces hi segueixen: es pot acabar igualment, sense la recompensa.

## 5. El viatge

### Sortir

En interactuar amb el cotxe s'obre un panell: **Viatjar · Repostar · Maleter**. «Viatjar» obre el mapa global i, per a cada capital descoberta, diu quilòmetres, litres, racions i hores. Si no hi arribes, diu quants litres falten.

Des del mapa (M) i des de les portes de camí de les ciutats es pot consultar tot, però per sortir de la província cal anar al vehicle o a la caravana.

### Durant el camí

- El vehicle avança per la corba del mapa que ja es dibuixa ara, mentre corren el rellotge, els litres i les racions. Dura de 6 a 10 segons i es pot accelerar.
- Amb **moviment reduït** activat no hi ha animació: només el resum.
- El recorregut s'atura quan passa alguna cosa.

### Què hi pot passar

N'hi ha vint-i-sis, i com s'escriuen és a [[Escriure esdeveniments de viatge]]. Primer se'n sorteja la mena, amb els pesos de la taula, i després quin.

El sorteig es fa en sortir i **es desa amb el viatge**: carregar partida no canvia què et toca.

| Tipus | Pes | Què és |
|---|---|---|
| **De text** | 60 | Una situació i de dues a quatre respostes, algunes amb control d'atribut |
| **Combat a la carretera** | 25 | Una escena petita: del punt A al punt B |
| **Lloc interessant** | 15 | «Veus un supermercat.» Parar-hi o seguir |

- Viatge curt (menys de 100 km): com a molt un esdeveniment, amb un 35 % de probabilitat.
- Viatge llarg: un de segur i un segon amb un 40 %.
- Mai dos combats al mateix viatge, i cap esdeveniment no es repeteix fins que han sortit tots els que hi encaixen.
- Cada esdeveniment pot demanar província, hora, mitjà, facció o flags.

### Exemples de text

| Situació | Respostes |
|---|---|
| Un arbre tomba la carretera | Apartar-lo (Violència) · Fer volta (gasta litres) · Buscar un pas (Supervivència) |
| El motor s'escalfa | Arreglar-lo (Mecànica) · Esperar (hores) · Seguir i arriscar-se |
| Control de la Horda | Pagar · Convèncer-los (Autoritat) · Colar-s'hi (Astúcia) · Envestir (combat) |
| Una família fa autoestop | Portar-los · Donar-los racions · Passar de llarg |
| Un cotxe aturat amb el maleter obert | Mirar-hi (botí o emboscada) · Seguir |

### Escenes de carretera

Totes surten **d'una sola escena base i una taula de dades per lloc**, com les ciutats (`maqueta_world.gd`), amb un tram d'uns 150 metres.

- **En vehicle:** el cotxe és aparcat al punt A i alguna cosa talla la carretera. Cal netejar-la i tornar al cotxe. També es pot fer mitja volta, que gasta litres i hores.
- **A peu:** cal arribar al punt B. Lluitar és una opció; passar ajupit, una altra.
- **Caravana:** cal que sobrevisqui el camió.

| Escena | Enemics | Quan |
|---|---|---|
| Carretera tallada | Bandits amb barricada (`RV_CarBarrier`) | Feta |
| Gossos al voral | Bandada de gossos mutants | Feta |
| Comboi caigut | Sentinelles que encara vigilen la càrrega | Feta |
| Escorta | Assaltants contra el camió de la caravana | Feta |
| L'ós | Ós bru mutat menjant-se una vaca enmig de la carretera | Feta |
| Supermercat | Botí, i algú que ja hi viu | Feta |
| Gasolinera | Combustible, i qui la guarda | Feta |

L'**ós** s'ha modelat seguint la norma de criatures d'`AGENTS.md`: vegeu [[Ós mutant]].

## 6. Com es construeix

### Peces noves

| Fitxer | Què fa |
|---|---|
| `scripts/travel/travel_plan.gd` | Quilòmetres, litres, racions i hores. Substitueix el càlcul entre províncies d'avui |
| `scripts/travel/vehicle_catalog.gd` | Taula de vehicles |
| `scripts/travel/vehicle_state.gd` | `GameState.vehicles`: lloc, litres i propietat |
| `scripts/travel/parked_vehicle.gd` | El cotxe al món i el seu panell |
| `scripts/travel/travel_screen.gd` | L'animació i els esdeveniments de text |
| `scripts/travel/travel_events.gd` | Sorteig i condicions |
| `scripts/travel/journey.gd` | El viatge en curs, que es desa amb la partida |
| `travel_events/*.json` | Els textos |
| `scenes/carretera.tscn` + `scripts/travel/road/carretera_<id>.gd` | Escena base i una taula per lloc |

### Peces que s'aprofiten

- **Mapa:** la corba i el dibuix de `ProvincialMap` i `map_backdrop.gd`.
- **Textos:** les condicions, els controls i els efectes de `DialogueManager`. S'hi afegeixen els efectes `discover_location` i `give_vehicle`.
- **Maleter:** `LootContainer` amb `persistent_id` i `LootTransfer`; només cal afegir-hi un límit de pes.
- **Escenes:** `maqueta_world.gd`, `npc_factory.gd`, `AssaultEncounter`, `mutant_dog.gd`, `sentinel_spawner.gd`.
- **Models:** tots els vehicles, el bidó (`RV_JerrycanFuel`), les góndoles de supermercat, les barricades i els senyals.
- **Càrrega:** `LoadingScreen` i `FeinaAPart`, sense cap lectura de models en paral·lel.

### On va cada dada

- El lloc d'aparcament és un camp nou, `parking`, a la fitxa de cada ubicació. Cap taula per lloc fora de les fitxes.
- Els enemics de carretera porten ids `carretera_<n>`, que s'esborren en arribar a cada carretera: així es pot desar a mig combat i un viatge nou els torna a crear.

### Partides ja desades

- Si l'Alcalde ja s'ha acomiadat, Granada queda descoberta.
- Les capitals ja descobertes ho segueixen sent.
- Qui sigui en una altra província sense cotxe té la caravana per tornar.

## 7. Fases

Cada fase és un pull request i deixa el joc jugable.

| Fase | Què inclou | Mida | Feta quan |
|---|---|---|---|
| **1. Obrir El Raso** (feta) | Barrera, Vigilante i epíleg · fonts per descobrir capitals · no caminar entre províncies · caravana bàsica | M | Es pot anar a Ciudad Caos el primer dia, i la Successió pot vèncer amb el jugador fora sense moure'l de lloc |
| **2. El primer cotxe** (feta) | Vehicles, combustible, maleter, aparcament · missió d'en Paco · venedor de combustible a cada capital | L | Es va d'El Raso a Granada i es torna repostant, i el cotxe és sempre on toca |
| **3. El viatge viu** (feta) | Pantalla de viatge animada · 15 esdeveniments de text | M | Cap viatge entre províncies és instantani |
| **4. La carretera** (feta) | Escena base · bandits, gossos i comboi · escorta de caravana | L | Es pot desar, morir i carregar enmig d'una escena sense perdre el viatge |
| **5. Més món** (feta) | Ós · supermercat i gasolinera · tren i la seva missió · la resta de vehicles | L | Hi ha sis vehicles i set escenes, i el tren va i torna de Puerto Hundido |
| **6. Granada amb gent** (feta) | L'Alcalde, alguns veïns i un encàrrec | M | Seguir l'Alcalde porta a algun lloc |

La **fase 1 va primera** perquè desfà el bloqueig i no depèn de res. De les cinc capitals, només Granada té gent: a les altres quatre, de moment, hi ha un traginer.

### Proves

- `test_travel_plan.gd`: quilòmetres, litres i racions; cap viatge a una capital sense descobrir; cap viatge a peu entre províncies.
- `test_travel_discovery.gd`: cada capital té dues fonts, i Granada, M-Zero i Puerto Hundido en tenen una a la província inicial.
- `test_vehicles.gd`: el cotxe, els litres i el maleter sobreviuen a desar, carregar i viatjar amb caravana.
- `test_no_atrapat.gd`: des de qualsevol capital, sense Vaines, combustible ni racions, sempre es pot tornar. De moment ho fa `test_caravan.gd`, que també cobreix preus i hores.
- `test_carretera.gd`: les set escenes són transitables, els morts es recorden, el viatge es desa i es reprèn, i el camió es pot salvar o perdre.
- `test_vehicles_missions.gd` i `test_tren.gd`: com s'aconsegueix cada vehicle, on s'aparquen, la missió del tren, el bitllet i les parades.
- `test_granada_gent.gd`: quan hi arriba l'Alcalde, les vies per fer-lo rebre, els pinyols de la Manuela i en Curro.
- `test_mutant_bear.gd`: el model de l'ós, el seu costat cec i les seves decisions.
- `test_travel_events.gd`: tots els JSON són vàlids, cada resposta porta a algun lloc i el sorteig desat no canvia.
- Ampliar `test_ciudad_caos.gd` i `test_provincial_map.gd`, que avui comproven el bloqueig i els costos antics.
- Les auditories de col·locació, a cada escena nova.

## 8. Riscos

- **Economia.** El maleter permet comprar barat i vendre car entre ciutats. Cal que `ShopManager` limiti quant en pagarà cada botiga; ja abaixa el preu si hi vens molt el mateix dia.
- **Cansament.** Si els esdeveniments surten massa, viatjar es fa pesat. Les probabilitats són constants i s'han de provar jugant.
- **Missions amb termini.** Un viatge llarg en pot fer vèncer més d'una. L'avís abans de sortir les ha de mirar totes.

## 9. Decisions

| Decisió | Estat |
|---|---|
| Una capital només s'obre si te n'han parlat o ho has llegit | **Decidit** per l'usuari |
| Anar a Ciudad Caos sense la Successió | **Decidit** per l'usuari |
| Sense conduir: el cotxe és un punt de viatge | **Decidit** per l'usuari |
| Caravana per no quedar atrapat | Proposat |
| Granada mínima dins del pla, i a la resta només un venedor | Fet: dotze persones i dos encàrrecs |
| Què li ha dit l'Alcalde al Consell i què ve després | **Obert**: és la trama principal i la decideix l'usuari |
| La IA escriu esborranys dels textos i l'usuari els revisa | Proposat |
| En Paco dona el primer cotxe | Fet. El seu diàleg és un esborrany de la IA: l'ha de revisar l'usuari |
| La carretera a peu cap a Ciudad Caos costa racions i hores | Fet: 2 racions i 6 hores |
| Amagar-se durant l'escorta costa un 25 % de salut; perdre el camió, 24 hores i un 25 % | Fet, per provar jugant |
| La Successió manté els 7 dies encara que el jugador sigui fora | Proposat |
