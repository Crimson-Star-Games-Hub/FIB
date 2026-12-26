---
tags: [disseny, npcs, missions, narrativa, el_banquet]
---

# Disseny de NPCs i missió "El Banquet"

Document de disseny (Narrative Design) del sistema de NPCs de la mansió i de la missió introductòria jugable **"El Banquet del Col·lapse"**, que té lloc a la mansió de 2 plantes abans de la destrucció del món. Complementa [[Disseny de la mansió]] i [[Mecàniques del joc]].

## 1. Marc narratiu

- **Ideologia:** Capitalisme tardiu, desigualtat extrema. L'alta burgesia celebra una festa opulent mentre a l'exterior la classe treballadora protesta per feina i escassetat de recursos.
- **Desencadenant:** Enmig de la festa, un virus creat per un grup terrorista misantròpic es deslliga en directe. La gent convulsiona i muta grotescament (estil ghouls de Fallout).
- **To:** Art Déco negre i daurat, opulència vs. misèria, cinisme corporatiu, terror corporal.
- **Final de la missió:** El jugador també mor. La missió és introductòria: serveix de preludi al món post-apocalíptic del joc.

## 2. Categories de NPCs

### 2.1 Convidats VIP (Burgesia / Executius corporatius)

- **Rol:** Elits que celebren mentre el món s'esfondra. Diàlegs d'arrogància i cinisme sobre les protestes exteriors.
- **Ubicació:** Vestíbul central i sales de recepció (planta baixa); despatx privat a la planta primera.
- **Aspecte:** Roba cara, joies daurades, postura altiva.
- **Comportament (pre-brot):** Quiets o deambulant entre taules, copa a la mà, menyspreu pels "de fora".
- **Comportament (post-brot):** Convulsionen i es converteixen en Ghouls agressius (vegeu 2.4).
- **NPCs representatius:**
  - **Magnat Vael** (`dialogues/vip_magnat.json`) — magnat industrial, cínic sobre les protestes.
  - **Directora Cendra** (`dialogues/vip_directora.json`) — directora corporativa, eficiència i selecció natural.

#### Diàlegs d'exemple (pre-caos)

**Magnat Vael**
1. "Mira, mira... un nou rostre entre la xusma. Què et porta a la meva festa? No, no... ets un convidat? Bé, sigui com sigui, no toquis res."
2. "Protestes? Ah, els ploramiques de sempre. Si volguessin feina, en tindrien. El mercat recompensa els competents."
3. "He construït un imperi mentre ells xiulen. La història la escriuen els que paguen, no els que criden."
4. "Tenim guàrdies, murs i reserves per a anys. Ells tenen pancartes i gana. Endevina qui guanya."

**Directora Cendra**
1. "No et conec. Qui t'ha convidat? No importa. Gaudiu de la festa mentre duri. El món de fora pot esperar."
2. "L'escassetat? Una fabulació dels sindicats. Nosaltres tenim reserves per a anys."
3. "El capitalisme no és cruel, és eficient. Els ineficients pateixen, és llei natural."
4. "El despatx és privat. Però... si tens alguna cosa interessant, potser parlem."

### 2.2 Guàrdies Privats (Seguretat)

- **Rol:** Seguretat armada de la mansió. Defensius, paranoics, lleials al magnat.
- **Ubicació:** Portes d'entrada (rebedor), portes d'accés a zones VIP (despatx, planta primera), passadissos.
- **Aspecte:** Armadura fosca, arma visible, postura militar.
- **Comportament (pre-brot):** Estàtics a les portes, revisen convidats, comenten la tensió exterior.
- **Comportament (post-brot):** Disparen per pànic (foc amic inclòs), alguns moren, altres es converteixen.
- **NPCs representatius:**
  - **Guàrdia de Seguretat** (`dialogues/guarda_vip.json`) — a la porta del rebedor.
  - **Guàrdia del Despatx** (`dialogues/guarda_despatx.json`) — planta primera, despatx VIP.

#### Diàlegs d'exemple (pre-caos)

**Guàrdia de Seguretat**
1. "Alto. Zona restringida. Tens invitació? Els VIPs no volen veure cares desconegudes."
2. "D'acord. Però no et desviïs. I si sents sorolls... no és res. Només els de fora fent el seu teatre."
3. "Tinc ordres de mantenir l'ordre. Els guàrdies de fora ja s'encarreguen dels problemes."
4. "Tinc ordres de disparar si cal. No vull problemes, i tu tampoc."

**Guàrdia del Despatx**
1. "Aquesta és la zona privada. El magnat no vol ser molestat."
2. "La caixa forta conté secrets que no t'interessen."
3. "Si el magnat et veu... serà el teu últim error."
4. "Deixa el missatge i vés-te'n. Ràpid. Els de fora poden esperar."

### 2.3 Personal de Servei (Cambrers / Cuiners)

- **Rol:** Treballadors explotats que coneixen la tensió de la festa i els rumors de l'exterior.
- **Ubicació:** Sala de banquets (cambrers), cuina i rebost (cuiners).
- **Aspecte:** Uniforme senzill, esgotats, discrets.
- **Comportament (pre-brot):** Serveixen, murmuren, comparteixen rumors sobre el virus.
- **Comportament (post-brot):** Fugen, s'amaguen, alguns moren o muten (són els primers infectats per estar a la cuina, on arriba la contaminació).
- **NPCs representatius:**
  - **Cambrer** (`dialogues/cambrer.json`) — sala de banquets.
  - **Cuinera** (`dialogues/cuiner.json`) — cuina.

#### Diàlegs d'exemple (pre-caos)

**Cambrer**
1. "Disculpi, senyor/senyora. El banquet començarà aviat. Necessita alguna cosa? Jo només... corro amunt i avall."
2. "Caos, senyor. Els VIPs volen més champagne, més caviar... i nosaltres correm. Sempre correm."
3. "Els cuiners diuen que és pitjor del que sembla. Però aquí dins, tot és daurat i perfecte, oi?"
4. "El que sobra del banquet dels déus... nosaltres mengem les sobres."

**Cuinera**
1. "No tens res a fer aquí, a la cuina. Això és zona de servei."
2. "Filets, caviar, xocolates... Per a ells. Nosaltres mengem les sobres."
3. "Els de fora... diuen que hi ha un virus. Que algú l'ha creat expressament. Un grup terrorista, diuen."
4. "Però qui escolta els cuiners? Només els plats. I els VIPs... els VIPs riuen. No saben el que ve."

### 2.4 Mutants / Primers Infectats

- **Rol:** NPCs amigables que transiten a hostils quan es desencadena el brot.
- **Ubicació:** Vestíbul i sales (dispersos entre els convidats).
- **Aspecte (pre-brot):** Convidat nerviós, pell que pica, mal de cap.
- **Aspecte (post-brot):** Ghoul grotesc — pell desfigurada, moviments convulsos, atac agressiu (reutilitzar/estendre `Enemy` amb variant "ghoul").
- **Transició:** En la Fase 2, quan el VIP col·lapsa, aquests NPCs convulsionen i es converteixen en Ghouls.
- **NPC representatiu:**
  - **Convidat Nerviós** (`dialogues/mutant.json`) — primer infectat visible.

#### Diàlegs d'exemple (pre-caos)

**Convidat Nerviós**
1. "Hola! Quina festa, oi? Tot tan brillant... tan perfecte. Però... alguna cosa no va bé. Tinc mal de cap. I la pell... la pell em pica."
2. "No... no és res. Segurament. Però els meus ulls... veig coses. Ombres. I tinc gana. Una gana... estranya."
3. "La pell... canvia. I els dits... els dits s'allarguen. O això em sembla. No ho sé. Tinc por."
4. "Si em veus... després... no m'acostis. Si us plau."

## 3. Missió "El Banquet del Col·lapse"

### 3.1 Dades generals

- **ID de missió:** `el_banquet` (`quests/el_banquet.json`).
- **Nom:** "El Banquet del Col·lapse".
- **Descripció:** La festa de l'alta burgesia. Explora la mansió, parla amb els convidats i descobreix els rumors abans que el món s'ensorri.
- **Tipus:** Missió introductòria (scripted). Acaba amb el col·lapse del banquet i la mort del jugador.
- **Recompenses:** 0 XP, 0 Vaines (missió narrativa, no de progrés).

### 3.2 Fase 1 — Exploració del banquet (pre-brot)

**Objectiu del jugador:** Explorar el vestíbul i el banquet, interactuar amb convidats, agafar objectes de les taules (llicors, caviar, xocolates), i observar les protestes exteriors des dels finestrals.

**Triggers / esdeveniments:**
- `area` `vestibul_central`: en entrar el jugador al vestíbul central → objectiu `explora_vestibul` completat.
- `area` `monument_central`: en apropar-se al monument → objectiu `arriba_monument` completat.
- `flag` `talked_to_vip`: en parlar amb un VIP → objectiu `parla_vip` completat.
- `flag` `talked_to_servant`: en parlar amb el servei → objectiu `parla_servei` completat.
- `flag` `heard_virus_rumor`: en escoltar els rumors del virus → objectiu `escolta_rumors` completat.
- Interacció amb `ItemPickup` (taules): agafar llicors/caviar/xocolates (ja implementat).
- Finestrals a l'oest de la Sala de banquets: vista a les protestes (lluentor càlida exterior, sorolls). Sense trigger, ambient.

**Comportament dels NPCs:** Tots en estat "pre-brot" (amigables, diàlegs disponibles).

**Condició de pas a Fase 2:** El jugador ha completat almenys els objectius d'exploració i ha parlat amb 1 VIP o 1 de servei, O bé un temporitzador de 5 minuts ha passat. (Disseny: permet explorar lliurement abans del caos.)

### 3.3 Fase 2 — Reacció en cadena (el brot)

**Desencadenant:** Un VIP a la Sala Central col·lapsa i comença la infecció en directe.

**Triggers:**
- `area` `sala_central_brot` (nova zona al centre de la Sala de banquets) o bé un esdeveniment scripted al cap de X temps / en parlar amb el mutant.
- Al desencadenar-se: el VIP (Magnat Vael o un NPC dedicat) convulsiona (animació), cau, i es converteix en el primer Ghoul.
- Emissió d'un senyal global `outbreak_started` que canvia l'estat de tots els NPCs "pre-brot" a "infectat/convulsionant".

**Transicions:**
- **Sonora:** Música/cançó de festa s'atura abruptament; crits, vidres trencats, alarmes de seguretat.
- **Comportament NPCs:**
  - Els VIPs convulsionen i es converteixen en Ghouls (hostils).
  - Els Ghouls ataquen el jugador i altres NPCs.
  - Els guàrdies disparen per pànic (foc amic).
  - El personal de servei fuig o s'amaga; alguns muten.
  - El mutant (Convidat Nerviós) es transforma (ja estava infectat).
- **Il·luminació:** Llums de festa parpellegen/apaguen; emergència (vermell) opcional.

**Implementació suggerida:**
- Nou senyal `outbreak_started` al `GameState` o a un `EventManager`.
- Cada `NPC` té un estat (`normal` / `infected` / `ghoul` / `dead`). En rebre el senyal, els NPCs de categoria "mutant" i "vip" transiten a `ghoul` (substituir el model per un Ghoul o afegir component `Enemy`).
- Els guàrdies passen a estat `panic` (disparen aleatòriament).

### 3.4 Fase 3 — Fugida i Col·lapse

**Objectiu del jugador:** Sobreviure (impossible a llarg termini). Fugir cap a la sortida.

**Esdeveniments:**
- Els Ghouls ataquen en massa.
- Els guàrdies disparen per pànic (mal al jugador i als NPCs).
- Molts NPCs moren; alguns convulsionen i es converteixen en Ghouls.
- Portes bloquejades / col·lapsades.
- El jugador finalment mor (scripted o per dany acumulat).

**Final:**
- Mort del jugador → pantalla de "Game Over" / transició al món post-apocalíptic (o crèdits de la missió introductòria).
- La missió `el_banquet` es marca com a completada (o fallida, segons disseny) amb 0 recompenses.

## 4. Triggers de missió (resum)

| Trigger ID | Tipus | Ubicació | Efecte |
|---|---|---|---|
| `vestibul_central` | area | Vestíbul (0,1,9) r6 | Objectiu `explora_vestibul` |
| `monument_central` | area | Monument (0,1,9) r6 | Objectiu `arriba_monument` |
| `sala_central_brot` | area/scripted | Sala de banquets centre | Desencadena Fase 2 (brot) |
| `talked_to_vip` | flag | VIPs | Objectiu `parla_vip` |
| `talked_to_servant` | flag | Servei | Objectiu `parla_servei` |
| `heard_virus_rumor` | flag | Cuina/Cambrer | Objectiu `escolta_rumors` |
| `outbreak_started` | event global | — | Transició Fase 2 → Fase 3 |

## 5. Taula de diàlegs / comportaments per fase

| Categoria NPC | Fase 1 (pre-brot) | Fase 2 (brot) | Fase 3 (col·lapse) |
|---|---|---|---|
| Convidats VIP | Arrogància, cinisme, diàlegs disponibles | Convulsionen, es converteixen en Ghouls | Ghouls hostils, ataquen |
| Guàrdies Privats | Defensius, a les portes, comenten tensió | Disparen per pànic (foc amic) | Moren o es converteixen |
| Personal de Servei | Explotats, murmuren, rumors del virus | Fugen, s'amaguen | Moren o muten (primers infectats) |
| Mutants / Primers Infectats | Diàleg de malestar (mal de cap, pell) | Es transformen (ja infectats) | Ghouls hostils |

## 6. Implementació (estat actual vs. pendent)

### Ja implementat
- Sistema de diàlegs JSON (`DialogueManager`) i NPC amb detecció de proximitat.
- NPC amb personatges modulars realistes de MakeHuman/MPFB2 + Blender (`assets/models/characters/base_male.glb`/`base_female.glb`, esquelet `game_engine` de 53 ossos amb clips `Idle`/`Walk`) i roba de `ClothingLibrary` intercanviable, amb **rutes de patrulla** en bucle per la seva sala (definides a `npc_spawner.gd`; l'NPC s'atura i mira el jugador quan és a prop). Quan moren, la roba passa al cadàver i el cos es pot deixar en roba interior.
- **Aspecte per rol (`CharacterStyleLibrary`):** el Doctor Garcia és un home amb bata de metge i samarreta interior; l'Alcalde és un home amb tall de cabell militar i caçadora de cuir blau fosc; tots els seus guardaespatlles (Carlos, guàrdies del vestíbul/despatx i sargento) vesteixen uniforme militar camuflat i tall militar. La resta de rols reben conjunts estables i coherents amb el seu gènere; la roba estripada i bruta és per a supervivents i vianants.
- L'antic pack `assets/Characters/` (amb `ghoulguard.fbx` reservat per al futur enemic Ghoul) s'ha esborrat el 2026-12-18 amb la resta de packs no referenciats; si cal un Ghoul, s'haurà de fer amb Blender o Tripo3D.
- Missions JSON amb objectius `flag`/`item`/`enemy`/`area` (`QuestManager`).
- `ItemPickup` / `LootContainer` per agafar objectes de les taules.
- `Enemy` (sentinella) com a base per a Ghouls (codi conservat; **no es fa spawn inicial a la missió introductòria**).
- `QuestTrigger` per objectius d'àrea.
- Finestrals i vista a protestes (ambient).

### Pendent (per a una futura iteració)
- Estat d'NPC (`normal`/`infected`/`ghoul`/`dead`) i transició en rebre `outbreak_started`.
- Component Ghoul (variant d'`Enemy` amb aspecte grotesc i stats propis).
- Comportament de pànic dels guàrdies (disparar aleatòriament).
- Sistema d'esdeveniments scripted (temporitzador / trigger d'àrea per al brot).
- Seqüència de mort del jugador i transició final.
- Efectes sonors/visuals del brot (música, llums, crits).

## 7. Fitxers afectats

- `dialogues/vip_magnat.json` — nou.
- `dialogues/vip_directora.json` — nou.
- `dialogues/guarda_vip.json` — nou.
- `dialogues/guarda_despatx.json` — nou.
- `dialogues/cambrer.json` — nou.
- `dialogues/cuiner.json` — nou.
- `dialogues/mutant.json` — nou.
- `quests/el_banquet.json` — nou.
- `scripts/npc_spawner.gd` — actualitzat amb els nous NPCs.
- `documentation/FIB/Disseny de NPCs i missió El Banquet.md` — aquest document.

## 8. Notes per a implementació directa

1. Els diàlegs segueixen el format de `dialogues/guarda.json` (nodes, choices, conditions, effects). Les condicions usen `attr`/`min`, `item`/`min`, `flag`/`value`. Els efectes usen `xp`, `vaines`, `item`/`count`, `flag`/`value`.
2. Les missions segueixen el format de `quests/primers_passos.json`. Els objectius usen `type`: `flag`, `item`, `enemy`, `area`.
3. Els NPC es registren a `npc_spawner.gd` amb `[nom, dialogue_id, posició, ruta, velocitat, espera]` (la ruta són punts globals de la mateixa planta, en bucle o anada-tornada amb 2 punts).
4. Per afegir un nou tipus d'enemic (Ghoul), estendre `enemy.gd` o crear `ghoul.gd` amb `enemy_id = "ghoul"`.
5. Per a la transició de fase, afegir un `QuestTrigger` a la Sala de banquets i un temporitzador opcional a l'spawner o a un `EventManager`.
6. El jugador mor al final: cridar `GameState.take_damage` fins a 0 o un mètode `kill_player()` dedicat, i mostrar pantalla de final.
