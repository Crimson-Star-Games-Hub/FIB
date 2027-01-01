---
tags: [disseny, motel, missio]
---

# Disseny del Motel de El Raso

Interior del motel de la façana est de [[Mecàniques del joc#El Raso (poble exterior)|El Raso]], de **dues plantes**. Escena: `scenes/motel.tscn`. Món modular: `scripts/motel_world.gd` (estructura de la planta baixa, forjat amb el buit de l'escala i orquestració), `motel_upper_floor.gd` (estructura de la planta alta, escala interior, baranes i finestres interiors de la façana oest), `motel_layout.gd` (mides, escales, buit i habitacions de les dues plantes), `motel_builder.gd` (materials i primitives), `motel_props.gd` (recepció, replà, passadissos, portes, rètols i llums) i `motel_room_props.gd` (mobiliari de les dotze habitacions). NPCs i director: `scripts/motel_spawner.gd` i `scripts/motel_scene.gd`.

## Plànol

Coordenades del món: **X −18..+15**, **Z −14..+14**. La planta baixa té alçada 4,0 i la planta alta arrenca a **Y = 4,4** amb 3,6 m lliures (sostre a 8,0). L'entrada principal és a l'oest de baix (X = −18, Z = 0); l'accés ràpid exterior entra per la porta del balcó de la planta alta (paret oest, Z = 10). El passadís va cap a l'est a totes dues plantes.

| Zona | Planta | X | Z |
| --- | --- | --- | --- |
| Recepció | 0 | −18..−6 | −14..14 |
| Passadís | 0 | −6..15 | −3..3 |
| Habitació 1 (sud) | 0 | −6..1 | 3..14 |
| Habitació 2 (sud) | 0 | 1..8 | 3..14 |
| Habitació 3 · Jonatan (sud) | 0 | 8..15 | 3..14 |
| Habitació 4 (nord) | 0 | −6..1 | −14..−3 |
| Habitació 5 (nord) | 0 | 1..8 | −14..−3 |
| Habitació 6 (nord) | 0 | 8..15 | −14..−3 |
| Replà de l'escala | 1 | −18..−6 | −14..14 |
| Passadís (planta alta) | 1 | −6..15 | −3..3 |
| Habitacions 7–9 (sud) | 1 | −6..1 · 1..8 · 8..15 | 3..14 |
| Habitacions 10–12 (nord) | 1 | −6..1 · 1..8 · 8..15 | −14..−3 |

- **Recepció (planta baixa):** taulell amb paret de fons, prestatge de claus, rètol **RECEPCIÓN**, sofàs, taula baixa, catifa, planta, carro de maletes i màquina expenedora; sis finestres interiors a la paret oest (coherents amb la façana exterior).
- **Escala interior:** darrere la recepció, al racó nord-oest (buit del forjat X −18..−11,9, Z −14..−11,25): 14 graons massissos de formigó que pugen cap a l'est des d'un petit replà d'entrada; paret sud de separació i barana del buit al replà alt. Comunica la recepció amb el replà de la planta alta.
- **Replà de la planta alta:** sobre l'antiga recepció; catifa, butaca, televisor, planta, tauló d'anuncis, aplics i llums, cinc finestres interiors a la paret oest i la porta única del balcó (Z = 10), que enllaça amb l'escala exterior i el balcó de `raso.tscn`.
- **Passadissos:** catifa fosca amb rivets d'acer, regles, aplics, bigues, serveis exposats i rètols **HABITACIÓN 1..12**; a la planta alta el rètol **PLANTA ALTA** marca l'obertura del replà.
- **Habitació 6:** la primera zona de construcció ([[Construcció]]). Era una de les dues destrossades; ara el llit, el matalàs, la cadira trencada i la resta són peces que el jugador pot moure o desmuntar (`scripts/motel_build_room.gd`).
- **Habitacions:** sis per planta (1–6 a baix, 7–12 a dalt). Llit, tauleta de nit amb llum, finestra amb cortines, quadre, catifa i llum de sostre. Les variants afegeixen escriptori, armari de botí saquejable (`RB_MotelWardrobe`) o restes trencades. L'habitació 3 té ampolles, papers, taula, cadira bolcada, mirall trencat i una taca fosca al terra; la seva porta només s'obre amb la clau de l'Elías.
- **Portes tancades (`scripts/locks/motel_locks.gd`):** totes les habitacions i la porta del balcó tenen pany. Només la 3 i la 6 tenen clau; la resta es forcen amb Mecànica i ganzúes. La 3 no es pot forçar, perquè en Jonatan és a dins.

	| Mecànica | Portes |
	| --- | --- |
	| 5 | 1, 4, 7 i balcó |
	| 10 | 2, 8 i 9 |
	| 15 | 5 i 10 |
	| 20 | 6 (o amb clau) i 11 |
	| 25 | 12 |
	| només clau | 3 |


## Personatges

- **Elías** (`elias`, `dialogues/elias.json`): proxeneta extravagant i amo del motel, darrere del taulell. Preocupat per la María. Inicia la missió i decideix el to de la conversa final segons com s'hagi resolt.
	- **Claus:** dona la de la 3 amb l'encàrrec. Lloga la 6 per 20 Vaines, o la regala un cop cobrada la recompensa. Si mor abans, les claus són al seu cadàver. Les frases noves encara no tenen veu gravada.
- **Jonatan** (`jonatan`, `dialogues/jonatan.json`): client borratxo atrinxerat a l'habitació 3 amb una pistola. El seu diàleg és sempre erràtic, lunàtic i ple de canvis de to.
- **María** (`maria`, `dialogues/maria_motel.json`): la "noia estrella" d'en Elías, retinguda. Després del rescat apareix a la recepció i dona les gràcies.

## Missió: El rescat del Motel

Fitxer: `quests/motel/rescat_motel.json` (`id = rescat_motel`, `auto_start = false`). L'inicia el diàleg de l'Elías amb `start_quest` i el flag `motel_encarrec_acceptat`, i amb la clau de l'habitació 3 (`clau_motel_3`).

- **Objectiu 1:** parlar amb l'Elías (`motel_encarrec_acceptat`).
- **Objectiu 2:** resoldre el segrest (`motel_resolt`).
- **Recompensa:** 30 Vaines + 1 Dosi de Tiza, pagades per l'Elías (`reward_giver = "elias"`) en el diàleg de retorn. La missió pot quedar completada amb la recompensa pendent fins que el jugador torna a la recepció i parla amb ell.

### Solucions (checks amb conseqüència)

Les vies sense check són el combat directe i el pagament a preu ple; les altres són checks del patró de Successió: passar i fallar deixen un estat persistent diferent (`*_fallit` tanca la via sense reintent gratuït).

1. **Matar en Jonatan.** L'opció de combat el torna hostil; en morir, el director marca `motel_jonatan_mort` + `motel_resolt` i allibera la María.
2. **Pagar el rescat.** Check `vaines >= 120` i efecte `spend_vaines` (`motel_pagat_sencer`). El jugador perd els diners, en Jonatan marxa i la María queda lliure. L'Elías ho critica: es podia haver estalviat pagar i és un covard. Amb **[Mercat negre 14]** el rescat baixa a 60 Vaines (`motel_pagat_regatejat`); fallar el regateig marca `motel_regateig_fallit` i el preu es queda a 120.
3. **Desarmar-lo.** Primer cal escoltar-lo i donar-li la raó (**[Astúcia 10]**, `motel_confia`) i després demanar-li la pistola (**[Astúcia 12]**, `motel_desarmat`). Amb la pistola a la mà, en Jonatan va per el ganivet de la bota:
	- Si saps de la bota — pel consell de la **María** (`motel_maria_avis`) o per l'**Elías** (`motel_elias_avis`) — l'agafes del canell, deixa caure el ganivet i se'n va viu (`motel_jonatan_marxa`).
	- Si no en saps res, agafar la pistola activa la **trampa del ganivet** (`motel_traicio_fallida`): treu el ganivet i es torna hostil amb més mal i més velocitat. Si el jugador el mata, la missió es completa; si perd, mor.
	- Opcionalment, el pots executar a sang freda (`motel_executat`); el director el fa caure al cap de 0,45 s, l'Elías ho alaba amb matisos i la María queda espantada (`alliberada_espantada`).
4. **Intimidar-lo.** **[Autoritat 12]** perquè deixi anar la María i marxi (`motel_jonatan_marxa`); fallar marca `motel_intimidar_fallit`.
5. **Negociar amb l'Elías.** **[Mercat negre 10]** per cobrar 20 Vaines per avançat (`motel_regateig_elias`); fallar marca `motel_regateig_elias_fallit`. Preguntar-li com és en Jonatan quan beu dona l'avís del ganivet (`motel_elias_avis`).

## Flags

| Flag | Significat |
| --- | --- |
| `motel_encarrec_acceptat` | El jugador ha acceptat l'encàrrec; obre l'habitació 3. |
| `motel_pagat` | Ha pagat el rescat (sencer o regatejat). |
| `motel_pagat_sencer` | Ha pagat les 120 Vaines senceres. |
| `motel_pagat_regatejat` | Ha rebaixat el rescat a 60 amb Mercat negre 14. |
| `motel_regateig_fallit` | Ha fallat el regateig amb en Jonatan; el preu es queda a 120. |
| `motel_confia` / `motel_confia_fallit` | S'ha guanyat (o ha fallat) l'Astúcia 10 d'escoltar en Jonatan. |
| `motel_desarmat` / `motel_desarm_fallit` | Ha desarmat en Jonatan amb Astúcia 12 (o ha fallat i la via es tanca). |
| `motel_intimidar_fallit` | Ha fallat l'Autoritat 12 d'intimidació. |
| `motel_maria_avis` / `motel_elias_avis` | Sap del ganivet a la bota (per la María o per l'Elías): pot aturar la mà abans que el tregui. |
| `motel_regateig_elias` / `motel_regateig_elias_fallit` | Ha negociat 20 Vaines per avançat amb l'Elías (o ha fallat el Mercat negre 10). |
| `motel_jonatan_marxa` | En Jonatan ha marxat viu (desarmat preparat o intimidat). |
| `motel_traicio_fallida` | Ha caigut a la trampa del ganivet després de desarmar-lo sense avís. |
| `motel_executat` | Ha desarmat en Jonatan i l'ha matat a sang freda. |
| `motel_jonatan_mort` | En Jonatan ha mort en combat (opcions 1 o 3). |
| `motel_maria_alliberada` | La María és lliure; en tornar apareix a la recepció. |
| `motel_resolt` | Objectiu final complert; la missió es tanca i la recompensa queda pendent de cobrar. |
| `motel_recompensa_rebuda` | L'Elías ja ha pagat les 30 Vaines i la Tiza; no torna a donar res. |

## Notes tècniques

- La missió es carrega amb `QuestManager.load_quest_file()` en entrar al motel, sense esborrar les missions que ja portava la partida.
- En completar-se la missió, `QuestManager` deixa la recompensa **pendent**; no dona res automàticament. L'Elías la cobra amb l'efecte `claim_quest_reward` al node final del seu diàleg (`agraiment`, `critica_pagat`, `critica_pagat_regatejat`, `agraiment_sense_sang` o `lloanca_traicio`) i marca `motel_recompensa_rebuda` per no repetir-la.
- En Jonatan no entrega la recompensa en cap branca: el text només indica que els diners els té l'Elías.
- El diàleg suporta la condició `vaines` i l'efecte `spend_vaines`, reutilitzables per a qualsevol altre rescat o suborn.
- `NPC` emet el senyal `died` en morir; el director del motel l'escolta per tancar la missió.
- Si el jugador torna després de resoldre-ho, l'spawner no fa aparèixer en Jonatan (mort, pagat o executat) i col·loca la María a la recepció.
- El mapa del motel viu a `MapScreen.MAPS["motel"]` (dues plantes, `floor_height = 4.4`, escales i buit de l'escala) i s'ha de mantenir sincronitzat amb el món.
- L'exterior `RB_MotelBlock` només té una porta funcional a la planta baixa (portal de recepció, `motel_from_raso`) i una a la planta alta (balcó, `motel_upper_from_raso`); la resta de portes decoratives s'han eliminat del GLB perquè l'exterior coincideixi amb l'interior. La llosa del balcó i tota l'escala exterior (graons massissos fins al terra i replà dins el buit entre el darrer graó i la llosa) tenen col·lisió perquè el jugador hi pugui pujar fins a la porta de dalt; la tornada per `raso_from_motel_upper` apareix sobre el balcó sense ajustar-se al terreny. Les portes funcionals queden avançades respecte del portal i del marc del GLB per no quedar encastades. La piscina és dins una tanca amb col·lisió contínua i porta oberta al costat oest.
