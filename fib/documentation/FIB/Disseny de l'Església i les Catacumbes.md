---
tags: [disseny, esglesia, catacumbes, el-raso]
---

# Disseny de l'Església i les Catacumbes

Interior de l'església catòlica de **El Raso** i catacumbes que hi ha darrere de l'altar. Forma part de [[Mecàniques del joc#Interior de l'Església de El Raso]].

## Escenes

| Zona | Escena | Constructor | NPCs |
| --- | --- | --- | --- |
| Església | `scenes/esglesia.tscn` | `scripts/esglesia_world.gd` | `scripts/esglesia_spawner.gd` |
| Catacumbes | `scenes/catacumbes.tscn` | `scripts/catacumbes_world.gd` | — |

L'interior de l'església i les catacumbes s'han refet amb estètica **Brutalista/Racionalista** (2026-12-17): `esglesia_world.gd` delega l'arquitectura a `scripts/church_shell.gd` i el mobiliari a `scripts/church_props.gd`, amb 20 assets de Blender (`assets/models/church_brutalist/`, vegeu [[Assets Brutalistes de l'Església]]). Les catacumbes deleguen l'arquitectura a `scripts/catacumbes_shell.gd`, el mobiliari a `scripts/catacumbes_props.gd` i el desgast a `scripts/catacumbes_wear.gd`, amb 20 assets propis de Blender (`assets/models/catacumbes_brutalist/`) i peces reutilitzades de l'església (vegeu [[Assets Brutalistes de les Catacumbes]]). El 2026-12-22 s'han refet a Blender les calaveres i els ossos llargs amb Remesh Voxel, booleans i cavitats còncaves.

## Plànol de l'església

Coordenades del món: X −12..+12, Z −16..+16. Nord a dalt (Z negativa), est a la dreta.

```text
            Z −16  (paret nord)
   +--------+------------------+--------+
   |Capella |   Presbiteri     |Sagristia|
   |  SS    |  [altar] [creu]  |         |
   +--------+---[porta catacumbes]------+
   | Nau    |                  | Nau    |
   | oest   |   Nau central    | est    |
   |        |   [bancs][bancs] |        |
   +--------+------------------+--------+
            |      Entrada      |
            Z +16  (porta a El Raso)
```

- **Nau central:** X −8..8, Z −10..16. Claristori amb set finestres de vitrall per banda sobre pòrtics de formigó, claraboia lineal central i oculus a la paret sud; graella de terratzo i catifa burdeus fins als graons.
- **Presbiteri:** X −8..8, Z −16..−10. Plataforma de formigó i terratzo a Y=0,60 amb tres graons, altar monolit de formigó i pedra amb frontal de bronze, sagrari sobre sòcol, crucifix de roure i bronze, cadira del celebrant, ambo, canelobres, ciris i tauleta de credència. El rector és a `Vector3(0, 0.60, −14.4)`.
- **Naus laterals:** X −12..−8 i 8..12, Z −10..10. Pòrtics de formigó, finestres estretes de vitrall, plaques del Via Crucis, estàtues de la Verge i el Crist, ciris votius i confessionaris a les capelles laterals sud.
- **Sagristia:** X 8..12, Z −16..−10. Obertura a la nau est; armari de vestiments, taula amb palangana i calze.
- **Capella del Santíssim:** X −12..−8, Z −16..−10. Obertura a la nau oest; altar petit de formigó amb crucifix reduït, ciris i ciri votiu.
- **Entrada:** X −3..3, Z 12..16, amb la porta que torna a El Raso, piques d'aigua beneita i pila baptismal a la nau oest.

### Portes

- **Sud:** `esglesia.tscn` ↔ `raso.tscn` (`esglesia_from_raso` / `raso_from_esglesia`).
- **Nord, darrere de l'altar (X ≈ 4):** `esglesia.tscn` ↔ `catacumbes.tscn` (`catacumbes_from_esglesia` / `esglesia_from_catacumbes`).

Les arribades es declaren a `scripts/scene_transitions.gd` i es desen a `GameState.pending_arrival`; no cal un booleà nou per aresta.

## Plànol de les catacumbes

Coordenades del món: X −13..+13, Z −21..+29. Una sola planta.

```text
        Z −21  (paret nord)
   +---------------------------+
   |   Cambra dels màrtirs     |
   |   [altar-reliquiari]      |
   +------------+--------------+
                |
   +--------+   |   +--------+
   | Cripta |   |   | Osari  |
   | capellans  |   | ossos  |
   +--------+   |   +--------+
                |  Galeria central
                |  (nínxols als murs)
                |
             Escala + porta a l'església
        Z +29
```

- **Escala de l'església:** X −3..3, Z 20..28. Tres graons i replà de formigó a 0,64 m que pugen cap a la porta, murets laterals, marc massís recolzat al replà i placa de bronze; la llosa del terra arriba fins a la paret de la porta (sense buit a la cantonada).
- **Galeria central:** X −3..3, Z −8..20. Formigó vist amb juntes d'encofrat i forats de tirant, lloses de cassetons amb bigues, conductes i canonades, canal de desguàs, nínxols modulars (loculi) amb ossos i reixes a les dues parets.
- **Cripta dels capellans:** X −13..−3, Z 2..12. Tres sarcòfags de formigó (el del mig obert amb esquelet i el tercer desgastat amb tapa partida i molsa), absis amb crucifix de bronze, espelmes, cera consumida, vitrina de ciris, plaques funeràries, urna sencera i urna trencada, ossos escampats i runa.
- **Osari:** X 3..13, Z 2..12. Quatre munts d'ossos i calaveres, altar-reliquiari amb capsa de relíquies, espelmes i cera consumida, nínxol trencat, runa, urna trencada i ossos escampats.
- **Cambra dels màrtirs:** X −8..8, Z −20..−8. Plataforma i altar-reliquiari de formigó amb capsa de relíquies, crucifix de bronze al fons, dos canelobres, conjunts d'espelmes i cera consumida, bancs de pedra, nínxols (amb reixes deformades i cera en alguns), runa, urna trencada i ossos escampats. `CatacumbesWear` hi afegeix regalims de calç i aigua, floridura, esquerdes, humitats als cassetons, molsa, bassals, engrunes i cera fosa.
- **Obertures:** les llindes pengen per damunt de les obertures i el sòcol humit de la galeria s'atura als brancals (Z 4..8), de manera que la cripta (X ≈ −3,3), l'osari (X ≈ 3,3) i la cambra dels màrtirs (X −3..3, Z ≈ −8) són transitables.

## NPCs

### Rector Andrés (capellà catòlic)

- `model_id = capella`, `dialogue_id = capella`.
- Dret darrere de l'altar, sobre la plataforma (`Vector3(0, 0.65, −14.4)`), mirant cap a la congregació.
- És l'únic personatge únic de l'església que hi és sempre. Diàleg `dialogues/capella.json`: es presenta com a capellà catòlic, parla de Déu, de la missa, de la confessió i de les catacumbes. Quan el jugador ja hi ha baixat, canvia de conversa gràcies al flag `catacumbes_visitades`.

### Congregació: Habitants del Raso genèrics i Pilar

- **Nou Habitants del Raso genèrics** (nou dels onze de `RasoCommunity.HABITANTS`) quiets, tots mirant cap a l'altar, amb el nom comú **«Habitant del Raso»** i el diàleg genèric `dialogues/habitant_raso.json`. Els tres darrers (`habitant_mercat_oest`, `habitant_mercat_sud` i `habitant_sud_extra`) es van afegir per omplir millor la nau durant l'acte públic.
- El seu aspecte (gènere, pentinat, to de pell blanc el més comú i roba post-apocalíptica de `ClothingLibrary.POST_APOCALYPTIC_*`) surt de `CharacterStyleLibrary.habitant_profile(seed)`, així que és el mateix que tenen al carrer.
- Normalment només són a l'església durant les **hores de pregària** (`RasoCommunity.PRAYER_PERIODS`: 09:00–11:00 i 18:00–20:00). La resta del dia passegen per El Raso i de nit dormen a cases genèriques (`HouseRegistry.GENERIC_HOMES`); els dos habitants que no hi van mai sempre donen voltes pel poble.
- La **Pilar** (NPC única del Raso, `dialogues/pilar.json`) també va a l'església a les mateixes hores i conserva el seu nom i el seu diàleg.
- No patrullen ni dormen a l'església; quan no és hora de pregària queden absents de l'escena (vegeu `NPC.presence_hours`).
- **Assemblea de Successió:** mentre el Rector Andrés té pendent l'acte públic o la proclamació final (`RasoCommunity.church_assembly_pending()`, també en la variant sense Pilar), tota la congregació és a l'església a qualsevol hora, també de nit, i desapareix d'El Raso (`RasoCommunity.church_absence_hours()`). Si l'estat s'activa amb l'església ja oberta, el senyal `flag_changed` fa seure i mostrar tothom a l'instant amb `NPC.ensure_present_at()`. En acabar el discurs, els congregants es queden fins que el jugador surt de l'escena.
- **Acte públic (`ActePublicDirector`):** les escenes públiques del Rector (`successio_andres_acte`, `_acte_fort`, `_acte_sincer`, `_acte_dubte`, `_sense_pilar`, `_final`, `_final_acte`, `_final_sincer` i `_proclama_sense_pilar`) són converses ambientals amb beats a `dialogues/acte_public_andres.json`; el repartiment fa parlar el Rector, la Pilar, la Dona gran, l'Home del banc, la Veu jove i la Congregació amb subtítols i mirada guiada cap al parlant. La caixa de diàleg només surt per decidir i no hi ha text de narrador.

## Mapa

`MapScreen` té dues definicions noves a `MAPS`:

- `esglesia`: planta única, bounds X −12.5..12.5, Z −16.5..16.5.
- `catacumbes`: planta única, bounds X −13.5..13.5, Z −21..29.

## Proves

La suite `tests/test_esglesia.gd` comprova les escenes, l'estàndard visual, les portes i arribades, la congregació, els diàlegs catòlics, el mapa i les transicions. `tests/test_catacumbes_brutalist.gd` comprova a més l'escala ascendent, la llosa sencera, el pas lliure per les obertures i les calaveres anatòmiques noves. L'auditoria `tests/audit_floating_all.gd` inclou les dues escenes i hi ha **0 malles flotants**.
