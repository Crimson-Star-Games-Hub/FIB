---
tags: [plan, consolidacio, roadmap]
---

# Projecte GOTY

> **Estat (2026-12-30):** la **fase 1 té els 15 punts corregits** i la **fase 2 els 10 punts fets**, cadascun amb el seu test. Totes dues s'han de jugar a mà: la 1, una partida sencera; la 2, per ajustar el balanç. De la fase 0 falten el 0.1 i veure el 0.4 a GitHub. La resta de fases són una proposta. El document surt d'una revisió del codi, dels diàlegs, de les missions i dels tests feta sobre el commit `251645f`.

## 1. La idea

**Consolidar abans de créixer.** Fins que no s'acabi la fase 4 no s'afegeixen zones, faccions ni sistemes nous. Primer s'arregla el que falla, després es fa que el món respongui amb sentit, i després s'aprofundeixen les mecàniques que ja hi ha.

FIB ja té molta amplitud: 11 atributs, faccions, missions, botigues, fabricació, sigil, rutines i cinc zones a Ciudad Caos. El que li falta és que aquestes peces **es toquin entre elles**. Avui el jugador pot invertir punts en habilitats que gairebé no serveixen, matar un veí sense conseqüències o recarregar una pistola sense bales.

### Què cobreix cada pla

| Document | De què s'ocupa |
|---|---|
| **Projecte GOTY** (aquest) | Errors, coherència i profunditat del que ja existeix |
| [[Pla de qualitat i polit]] | Interfície, so, accessibilitat i assets (fases 4 a 6 obertes) |
| *Pla gràfic realista i optimitzat* (branca gràfica) | Visual, rendiment, oclusió i llums |
| [[Pla de Ciudad Caos]] | Contingut nou de la ciutat. S'atura fins a la fase 5 d'aquí |
| [[TO DO]] | Encàrrecs solts de l'usuari |

### Com llegir les marques

- **[P] Provat:** reproduït executant el joc.
- **[C] Codi:** vist al codi, sense reproduir-ho jugant. Cal començar per un test que falli.
- **Mida:** S (una sessió curta), M (una sessió), L (diverses sessions).

## 2. Diagnòstic

| Què | Xifra |
|---|---|
| Tests | 1.264. Tots passen, però `test_far_walker_covers_same_distance` ha fallat una vegada de dues: és inestable |
| Integració contínua | No n'hi ha |
| Enemics a tot el joc | 11, tots gossos: 4 al clavegueram i 7 al búnker |
| Enemics a Ciudad Caos | 0, amb 8 llocs i 26 personatges |
| Missions | 9, amb 49 objectius. Passada la Successió, Ciudad Caos només té les d'origen |
| Experiència total | Uns 900 punts fent-ho tot: el personatge acaba cap al **nivell 4** |
| Scripts de més de 500 línies | 46. El més gran, `raso_world.gd`, en té unes 2.100 |
| Conflictes de z-fighting | Uns 51.500 triangles coplanars. La mansió (20.800) i l'ajuntament (10.600) en concentren més de la meitat |

**El que ja està bé i no cal tocar:** les fitxes d'ubicació, la fàbrica i els mòduls d'NPCs, les dades en JSON, el guardat en si, l'efecte dels cops i dels trets, i els portals. Les auditories de cortines, llums i rètols, i objectes flotants donen zero.

## 3. Fases

L'ordre importa: cada fase deixa el joc jugable i no depèn de la següent.

### Fase 0 — Terreny ferm

Perquè la resta es pugui fer sense por de trencar res. Els punts amb ✅ ja estan fets.

| # | Feina | Mida |
|---|---|---|
| 0.1 | (pendent: hi ha feina sense commit en aquella branca) **Fusionar la branca gràfica** (`claude/game-graphics-upgrade-447728`) abans de tocar res més. Encara hi ha 13 fitxers sense commit i, amb el que hi ha desat, ja surten 4 conflictes (`material_factory.gd`, `raso_community.gd`, `sky_weather.gd` i `test_zfight_guard.gd`). Com més s'esperi, més n'hi haurà | M |
| ✅ 0.2 | Estabilitzar `test_far_walker_covers_same_distance` i `test_flee_moves_away_and_hides`: no poden dependre de la velocitat de l'ordinador | S |
| ✅ 0.3 | `run_tests.bat` i `run_godot.bat` apunten a `F:\` i només funcionen en un dels dos ordinadors. Que llegeixin una variable d'entorn o busquin Godot | S |
| 0.4 | (escrit, falta veure'l passar a GitHub) Executar els tests a cada pull request amb GitHub Actions. En cinc blocs paral·lels triguen uns 30 s | M |
| ✅ 0.5 | Netejar els avisos que surten passant els tests (126 `!is_inside_tree()`, 74 `Lambda capture freed`, 41 `Parameter material is null`): amaguen errors reals. Mirar també el tancament amb *segfault* que ha sortit en un dels blocs | M |

**Fet quan:** els tests passen deu vegades seguides, als dos ordinadors i a GitHub.

### Fase 1 — Res no pot trencar una partida

La més urgent. Són errors que fan perdre progrés o deixen la partida inservible. Els punts amb ✅ ja estan corregits.

#### Mort i guardat

| # | Problema | Solució | Mida |
|---|---|---|---|
| ✅ 1.1 | **[P]** Quan mors en combat encara pots caminar durant 2,2 s. Si en aquell moment canvies de zona, no surt la pantalla de mort: quedes mort, invulnerable i **sense poder guardar mai més** | Congelar el jugador amb qualsevol mort. Portes i sortides comproven `is_dead`. Si una escena s'obre amb el jugador mort, mostra la pantalla | S |
| ✅ 1.2 | **[P]** Es desa una còpia `.bak` de cada partida, però no es llegeix mai. Una partida corrupta es perd tot i tenir la còpia bona al costat | `read_slot` prova la còpia i avisa el jugador | S |
| ✅ 1.3 | **[C]** A la pantalla de mort, Esc porta a «Personatge nou» sense poder tornar enrere | Esc no fa res o torna al menú. Crear personatge es pot cancel·lar | S |
| ✅ 1.4 | **[C]** Hi ha un sol autoguardat per a tots els personatges: començar-ne un de nou esborra el de l'anterior | Un autoguardat per personatge, amb els dos o tres últims | M |

#### Missions

| # | Problema | Solució | Mida |
|---|---|---|---|
| ✅ 1.5 | **[C]** Seguir una missió atura les altres. L'exemple greu: la recompensa d'Elías al Motel es perd si en aquell moment en segueixes una altra | Separar «seguida» (només el marcador) de «en curs» (compta progrés). És la base de 1.6 i 1.9 | M |
| ✅ 1.6 | **[C]** `start_quest` torna a obrir missions fallades o completades | Només arrenca les que no han començat | S |
| ✅ 1.7 | **[C]** Pegar a qualsevol veí d'El Raso fa fallar `despertar`, i esborra el termini i la nota del contracte sense avisar | Només falla si l'agredit és una persona clau, i amb un avís clar | S |
| ✅ 1.8 | **[C]** Els objectes que et donen en un diàleg desapareixen si vas massa carregat | Deixar-los a terra amb `_drop_reward_near_player`, que ja existeix | S |
| ✅ 1.9 | **[C]** Carregar partida pot canviar la missió seguida | Desar-la i restaurar-la | S |
| ✅ 1.10 | **[C]** La Successió pot quedar impossible de guanyar si han mort o marxat els candidats, i no ho diu. En Carlos pot prendre el poder tot i estar exiliat | Tancar-la amb el final d'anarquia i un epíleg. Comprovar que el candidat és viu i present | M |

#### Trampes involuntàries

| # | Problema | Solució | Mida |
|---|---|---|---|
| ✅ 1.11 | **[P]** Obrir l'inventari mentre caus anul·la el dany: una caiguda de 20 m que matava no treu res | La caiguda es calcula igual amb un menú obert | S |
| ✅ 1.12 | **[P]** Un gos no et pot mossegar si puges a qualsevol cosa de 0,8 m: 0 PV perduts en 15 s, contra 97 a terra | El gos salta o t'espera fora de l'abast. Tolerància vertical més realista | M |
| ✅ 1.13 | **[C]** La confessió dona 5 d'experiència cada vegada, sense límit | Una sola vegada per pecat o per dia | S |
| ✅ 1.14 | **[P]** Una arma gairebé trencada es ven pel mateix preu que una de nova, i si la recompres te la tornen com nova | El preu depèn de la durabilitat i l'estoc la conserva | M |
| ✅ 1.15 | **[P]** Amb 1 punt o més de Mercat negre, la munició de Plom es ven per **0** vaines: millorar l'habilitat empitjora el preu | Permetre un mínim d'1 per als objectes amb valor | S |

**Fet quan:** cada fila té un test que fallava abans i passa ara, i es pot jugar de la introducció a la Successió, amb una mort i un canvi de missió enmig, sense perdre res.

### Fase 2 — Combat i sigil amb decisions

Avui es guanya caminant enrere: cap enemic no t'atrapa, bloquejar és gratis i les bales són infinites.

| # | Problema | Proposta | Mida |
|---|---|---|---|
| ✅ 2.1 | **[C]** Tothom és més lent que tu. Camines a 5,0 m/s i corres a 8,5; els gossos van a 3,2-3,8 i les persones a 2,4-3,6 | Gossos a 6-7, més ràpids que tu caminant però no corrent. Persones cap a 4,5-5. Primer això: canvia tot el balanç | S |
| ✅ 2.2 | **[P]** La munició és decorativa: amb 0 bales a la motxilla es recarrega igual | Munició real, amb prou bales al món i a les botigues, i un avís «sense munició» | M |
| ✅ 2.3 | **[C]** Bloquejar cos a cos atura el 100% del mal, sense límit ni direcció, i es pot córrer sempre | Una barra de **resistència** compartida per córrer, bloquejar i cops forts. Es bloqueja només de cara. *(Mecànica nova: vegeu decisions)* | L |
| ✅ 2.4 | **[C]** Les armes disparen un raig perfecte a 80 m | Dispersió segons si corres, camines o apuntes; retrocés; mal que baixa amb la distància. L'escopeta tira perdigons | M |
| ✅ 2.5 | **[C]** Els trets no fan soroll per als enemics | Cada arma té un radi de soroll. La `Guàrdia` i els gossos hi acudeixen | M |
| ✅ 2.6 | **[C]** Els enemics hi veuen en 360°, però quan senten alguna cosa només miren 4,5 s i no hi van mai. Un cop et veuen, et persegueixen per sempre | Quatre estats: tranquil, sospita, cerca i combat. Con de visió, investigar l'últim lloc conegut i rendir-se. Compartit per gossos i NPCs | L |
| ✅ 2.7 | **[C]** L'indicador de sigil no mira els enemics: diu «OCULT» amb gossos perseguint-te | Que llegeixi els estats de 2.6 | S |
| ✅ 2.8 | **[C]** Ajupir-se no fa el cos més petit, i atacar per sorpresa no dona cap avantatge | Càpsula més baixa i bonus d'atac sigil·lós lligat a Astúcia | M |
| ✅ 2.9 | **[C]** La cura ràpida agafa el primer objecte que serveix, encara que sigui un kit de 80 PV per a una ferida petita | Triar el que s'ajusti més | S |
| ✅ 2.10 | **[C]** El carregador es desa per tipus d'arma, no per exemplar, i la recàrrega continua amb l'inventari obert | Desar-lo a cada arma i aturar la recàrrega amb els menús | S |

**Fet quan:** un combat contra dos gossos no es guanya només caminant enrere, i es pot travessar el búnker sense lluitar si es juga amb sigil.

**Comprovat (2026-12-30), amb simulacions i no jugant:** caminant enrere, dos gossos t'acaben mossegant (`test_combat_pace.gd`). Travessant el búnker fins a l'Inhibidor, ajupit i esperant el moment, 5 passades de 5 sense que et descobreixin; sense esperar, un gos et troba al final; dret i corrent, hi arribes amb 34 de 100 PV. Pendent: `hud.gd` encara no s'ha partit; la barra nova és un mòdul a part.

### Fase 3 — Un món que se n'adona

#### Conseqüències

| # | Problema | Proposta | Mida |
|---|---|---|---|
| ✅ 3.1 | **[C]** Matar un veí no té conseqüències i un crim s'oblida després de 10 s fora de vista | Testimonis que ho recorden, i recerca per zona que baixa amb el temps, una multa o un favor | L |
| ✅ 3.2 | **[C]** La violència no canvia les relacions de facció, i gairebé res no les llegeix. El Raso, els Vàndalos i El Arrabal ni tan sols hi són | Afegir-los a `Faction.ALL`. Atacar un membre baixa la relació. La relació canvia preus, salutacions i accés | M |
| ✅ 3.3 | **[C]** La reputació es compra sense límit: 10 vaines per +5 amb els Jesuïtes, 25 per +10 amb els Barons | Un donatiu per dia i un sostre. Més amunt, només amb fets | S |
| ✅ 3.4 | **[C]** Els guàrdies de l'Ambaixada (ara a l'Assemblea de Zaragoza) i el Vigilante fugen quan hi ha perill: no tenen ni paper de guàrdia ni arma | Donar-los `faction_guard` i arma a la fitxa | S |
| ✅ 3.5 | **[C]** El Sargento torna a ser amable després de barallar-t'hi; l'Ajuntament, en canvi, queda hostil per sempre | Una sola regla d'hostilitat i de perdó per a tothom (3.1) | M |

#### Persones i lloc

| # | Problema | Proposta | Mida |
|---|---|---|---|
| ✅ 3.6 | **[C]** Després de fugir o de calmar-se, un NPC no torna al seu lloc | Tornar a la rutina de l'hora que sigui | S |
| ✅ 3.7 | **[C]** Les rutines van en línia recta i no esquiven res | Fer servir `ChaseNavigation`, que ja existeix | M |
| ✅ 3.8 | **[C]** El presoner alliberat continua dins la gàbia | Que en surti i tingui un lloc on anar | S |
| ✅ 3.9 | **[C]** Els companys morts a l'assalt del camp ressusciten quan hi tornes, i els gossos vius recuperen vida i posició | Desar qui ha mort i la vida dels vius | M |
| ✅ 3.10 | **[C]** «Esperar fins que es faci fosc» pot fer anar el rellotge enrere, i no avança el dia | Avançar sempre endavant amb `advance_hours` | S |
| ✅ 3.11 | **[C]** No es pot dormir ni esperar, tot i que un consell de càrrega diu que es pot descansar a la posada | Dormir a la posada d'El Arrabal i al Motel: passa el temps, cura i guarda | M |
| ✅ 3.12 | **[C]** La franja de 12 a 14 h del Sargento no s'executa mai, i un NPC hostil absent queda invisible però sòlid | Corregir-ho | S |

#### Diàlegs que es contradiuen

Els textos els ha d'escriure o revisar una persona, com diu el [[TO DO]]. La IA pot arreglar condicions i variables, no la prosa.

- El Sargento parla de la Successió com si encara fos oberta quan ja s'ha resolt.
- Matar l'Alcalde es tracta com si hagués marxat. El guarda de la carretera ja ho diu el primer dia (`caos_control.json:20`).
- Contradiccions a `raso_vei.json` (línies 22 i 68), `doctor_garcia.json:486` i `vandal_guarda.json:36`.
- Els candidats de la Successió perden les converses normals.
- `npc_panic.gd` diu «Aquest home» encara que el personatge sigui una dona.
- Errata del HUD: «DEIXA LES ARMIES». (La de «S'HA TREN CAT» ja està corregida.)

**Fet el 2026-12-30.** Els textos tocats i els nous són al [[TO DO]] perquè els revisi una persona.

**Fet quan:** si mates algú a la plaça, el poble ho recorda l'endemà; i cap personatge no parla d'un fet que no ha passat o que ja s'ha acabat.

### Fase 4 — Que cada punt valgui la pena

El problema de fons és que **la progressió s'acaba al nivell 4**. Això deixa contingut fora de l'abast: les receptes que demanen 50 o 75 no es poden fer mai de manera normal, perquè un atribut arriba com a molt a una trentena.

**Feta el 2026-12-30.** La taula d'atributs és la d'abans de la fase; el que fan ara és a [[Mecàniques del joc]]. Va quedar fora un enemic que faci mal de Voltage.

| Atribut | Què fa avui, a part del talent | Què li falta |
|---|---|---|
| Plom, Violència, Rovell | Mal i resistència | Poca cosa: ja funcionen |
| **Voltage** | Mal i resistència, però **no he trobat manera d'aconseguir l'Arc Voltage** ni cap enemic que faci aquest mal | Una font per a l'arma i un enemic |
| Mecànica | Gairebé tot el banc | Portes i reparacions al món |
| **Electrònica** | 1 recepta, 1 millora i 2 opcions de diàleg | Panys i ordinadors, que és el que promet la descripció |
| Medicina | Amplifica la cura i 4 opcions de diàleg | Les receptes mèdiques, que ara demanen Mecànica |
| **Supervivència** | Vida màxima i racions | El Remei cassolà i menjar millor |
| Autoritat | 17 opcions de diàleg i intimidar | Res: és el model a seguir |
| **Astúcia** | Experiència, 2 opcions de diàleg. La descripció promet «robar», que no existeix | Sigil (2.8), més diàlegs i robar, o treure-ho de la descripció |
| Mercat negre | Preus | Accés a mercaderia especial |

| # | Problema | Proposta | Mida |
|---|---|---|---|
| 4.1 ✅ | **[C]** L'experiència s'acaba al voltant del nivell 4 | Donar-ne pels objectius de missió: 8 de les 9 missions no en donen gens. També per descobrir llocs i resoldre coses sense lluitar. Apuntar al nivell 8-10 | M |
| 4.2 ✅ | **[C]** Hi ha receptes i millores que demanen 50 o 75 d'habilitat, impossibles d'assolir | Reajustar els trams un cop fet 4.1 | S |
| 4.3 ✅ | **[P]** **El menjar no es pot menjar.** Els filets diuen que curen 12 PV, però no es poden fer servir: només serveixen per vendre o per fer racions | Poder menjar-ne: cura lenta fora de combat, perquè no substitueixi les benes. Amb els alcohols passa el mateix, i el seu efecte ja està programat | S |
| 4.4 ✅ | **[C]** La Banda medicinal i el Remei cassolà demanen Mecànica | Passar-los a Medicina i Supervivència | S |
| 4.5 ✅ | Atributs amb poc ús (taula de dalt) | Afegir **mínim tres usos** als marcats en negreta, en llocs que ja existeixen | L |
| 4.6 ✅ | **[C]** Amb Mercat negre alt surten petits beneficis que es poden repetir cada dia (calculat amb les taules de preus): bateries del Tecnat a la gasolinera (+3) i fabricar Quitapenas per vendre (de 4 a 11 per unitat) | No és greu, perquè l'estoc diari ho limita. Fer que el preu baixi a mesura que en vens | S |
| 4.7 ✅ | Un sol talent per habilitat, i no es poden redistribuir | Ja és al [[TO DO]]. Fer-ho **després** de 4.1: sense nivells no hi ha punts per gastar | L |
| 4.8 ✅ | **[C]** El cuir diu que serveix per a roba i armadures, però no hi ha cap recepta que el demani | Una o dues receptes de reparació d'armadura | S |

**Fet quan:** un personatge que ho fa tot arriba al nivell 8 o més, i cada atribut té almenys tres usos que es noten jugant.

### Fase 5 — Omplir el que ja està construït

Contingut, però **només en llocs que ja existeixen**.

| # | Lloc | Proposta | Mida |
|---|---|---|---|
| 5.1 ✅ | Enemics | Recuperar la Sentinella: unes 300 línies d'`Enemy` ja escrites i sense fer servir. Amb el gos ja són dos comportaments diferents, i pot portar el mal de Voltage | M |
| 5.2 ✅ | Tres fàbriques buides | Una amb enemics, una amb gent, una amb un secret. Ja és al [[TO DO]] | L |
| 5.3 ✅ | Platja i catacumbes | Un motiu per anar-hi: una missió curta o un objecte únic a cadascuna | M |
| 5.4 ✅ | Ciudad Caos | Una missió pròpia per districte i almenys un lloc perillós | L |
| 5.5 ✅ | Quatre orígens | Tancament i recompensa per a cada missió d'origen: ara s'acaben sense res | M |
| 5.6 ✅ | Contracte GA 01502 | La nota promet 500 vaines i ningú no les paga. Ja és al [[TO DO]] | M |
| 5.7 ✅ | Successió | Que es noti qui governa. Ja és al [[TO DO]] | L |

**Fet quan:** no queda cap zona accessible on no hi hagi res a fer.

### Fase 6 — Poliment final

- **Z-fighting:** per ordre d'impacte, mansió, ajuntament, catacumbes, El Raso i búnker. L'hospital consta com a net al [[TO DO]], però ara en té 686, sobretot de la caixa `BH_CrateOpen` amb ella mateixa.
- **Encavalcaments:** la platja (127) i les catacumbes (44) primer. Els 505 d'El Raso són en bona part falsos positius del terreny i les portes: cal afinar l'auditoria abans de tocar res.
- **Auditoria de flotants:** ampliar-la a la platja, les cases i Ciudad Caos, que ara no mira.
- **Accessibilitat:** fase 5 del [[Pla de qualitat i polit]].
- **Documentació:** la [[Mecàniques del joc]] parla de cinc sentinelles que no existeixen (línies 351-361).
- **Scripts massa grans:** partir-los quan s'hi hagi de tocar, no com a feina a part. `quest_manager.gd` a la fase 1 i `hud.gd` a la fase 2.

## 4. Com s'ha de treballar

1. **Primer el test que falla, després l'arreglament.** Sobretot per a tot el que porta la marca [C].
2. Un commit per fila de la taula, i un pull request per fase o per bloc.
3. Les fases 2 i 4 canvien el balanç: cal **jugar-les**. Els tests diuen si funciona, no si és divertit.
4. Tornar a passar les auditories al final de cada fase, i que les xifres no pugin.

### Tests que falten

- **Partida completa:** introducció, Successió i arribada a Ciudad Caos, guardant i carregant a cada pas.
- **Missions:** totes en curs alhora, canviant la seguida a cada objectiu.
- **Economia:** cap objecte amb valor no es ven a 0, i comprar per revendre no dona mai benefici.
- **Abast:** cada recepta, arma i node de diàleg es pot assolir en una partida real.
- **Atributs:** cadascun té com a mínim tres usos.

## 5. Què no fer ara

- Zones, faccions o districtes nous.
- Més talents abans d'arreglar l'experiència.
- Gana, set o fred: el menjar ha de ser útil, no una obligació.
- Multijugador. (La construcció ja és feta i els vehicles tenen pla propi: [[Pla de viatges i vehicles]].)
- Més diàlegs escrits per IA.
- Refer gràfics aquí: tenen el seu pla.

## 6. Decisions pendents de l'usuari

| Decisió | Recomanació |
|---|---|
| Munició real (2.2)? | **Sí.** Dona sentit a botigues, fabricació i sigil, que ja existeixen |
| Barra de resistència (2.3)? | **Sí, però senzilla**, i després de provar 2.1. És l'única mecànica nova del pla |
| Els crims prescriuen (3.1)? | **Sí**, amb temps o pagant, perquè un error no arruïni la partida |
| Fins a quin nivell s'ha d'arribar (4.1)? | **8-10** amb el contingut actual |
| Qui escriu els diàlegs de les fases 3 i 5? | Una persona. És el que pot frenar més el pla |

## 7. Seguiment

- [x] Fase 0 — Terreny ferm
- [x] Fase 1 — Res no pot trencar una partida
- [x] Fase 2 — Combat i sigil amb decisions
- [x] Fase 3 — Un món que se n'adona
- [x] Fase 4 — Que cada punt valgui la pena
- [x] Fase 5 — Omplir el que ja està construït
- [x] Fase 6 — Poliment final
