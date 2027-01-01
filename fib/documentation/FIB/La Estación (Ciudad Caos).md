---
tags: [ciudad_caos, estacion, fase_4, documentacio]
---

# La Estación (Ciudad Caos)

Quart districte jugable de [[Pla de Ciudad Caos]] (Fase 4, 2026-12-24). És la cara bruta de la ciutat: el recinte ferroviari de l'antiga estació de Múrcia, amb andanes i marquesina de ferro, vies mortes, vagons rovellats, el Mercado Negro, els Talleres, els Corrales de la Horda i l'Almacén de la Estación.

> **Ciudad Caos 2.0, fase 5 (2026-12-30):** aspecte definitiu, sense moure cap zona, porta ni NPC. Els mòduls són a «Aspecte 2.0», més avall; on contradiguin la resta de la pàgina, mana aquella secció.

## Accés i portals

- **El Ensanche:** passadís cobert al nord (Z −55,4), que es travessa caminant i sense pantalla de càrrega, d'anada i de tornada. Vegeu «Passos i vores» a [[Mecàniques del joc]].
- **Almacén de la Estación:** la porta `PortaAlmacen` de la façana nord de l'Almacén exterior (sud-est) obre `scenes/caos_almacen.tscn` amb `caos_almacen_from_estacion`. La porta interior `PortaSortidaAlmacen` torna a l'estació amb `caos_estacion_from_almacen` a `(28, 0.2, 30.6)` mirant al nord.
- Tots els vincles són a `scripts/scene_transitions.gd` (`caos_estacion`, `caos_almacen`; portals `ensanche_estacion` i `estacion_almacen`). La ubicació provincial continua sent `ciudad_caos` (`ProvincialMapData`).

## Ruïna

Els blocs de ponent i de llevant tenen forats amb els pisos a la vista (`caos_ruina.gd`), i hi ha runa, brossa i herba pel recinte (`caos_desgast.gd`). Vegeu «Ruïna» a [[El Ensanche (Ciudad Caos)]].

## Escena exterior: `scenes/caos_estacion.tscn`

Límit jugable X −44..44, Z −44..44. El jugador arriba a l'accés nord i passa per sota el pòrtic central de l'edifici de l'estació cap a l'andana i les vies.

- **Edifici de l'estació (`World/EdificioEstacion`):** dues ales de maó i formigó amb finestres d'arc, pas central cobert amb bigues de ferro i el rètol `ESTACIÓN`, torre del rellotge amb esfera i agulles, rètols `ANDÉN 1` i `SALIDA` a les façanes, i tanca nord amb columnes, reixa de ferro i el trigger de tornada a l'Ensanche. Tot el formigó i el maó són PBR amb sutge.
- **Andana i marquesina (`World/MarquesinaAnden`):** plataforma de formigó amb línia groga de seguretat, marquesina de ferro amb columnes, encavallades i corretges, coberta parcial de xapa i vidre brut (trams esbotzats), quatre fanals penjats amb `FlickeringOmni` (encesos de nit), bancs, papereres, caixes, barrils i runa.
- **El tren (`TrainCar`):** a la quarta via hi ha un cotxe vermell amb el motor al balconet. Fins que no s'acaba «La quarta via» està aturat; després va a Puerto Hundido ([[Mecàniques del joc]]). Davant seu la via ha de quedar **lliure fins al túnel**: per això la plataforma de ferros és contra el topall de llevant.
- **Vies i vagons (`World/ViasYVagones`):** quatre vies paral·leles sobre balast amb travesses de fusta i rails d'acer, pas de vianants de taulons pel centre (X ≈ 0) per creuar a la banda sud, set vagons de càrrega (furgons, cisterna, plataformes amb caixes i ferro, cotxe de passatgers) i quatre senyals ferroviaris amb llum vermella fixa i llum ambre.
- **Mercado Negro (`World/BarriosEstacion/MercadoNegro`):** zona de ponent, amb parades `market_stall`, prestatgeries, caixes, barrils, runa, el rètol `MERCADO NEGRO` i un fanal de sodi. **La Sombra** hi ven contraban i obre la botiga `estacion`.
- **Talleres (`World/BarriosEstacion/TalleresEstacion`):** nau oberta per ponent amb paret del fons i laterals de maó, pilars i coberta de xapa, rètol `TALLERES`, eines, generador, barrils, palets, carro i el **banc de fabricació funcional `BancFabricacioEstacion`** (orientat cap a l'entrada). **El Chapista** hi dona conversa.
- **Corrales de la Horda (`World/BarriosEstacion/CorralesDeLaHorda`):** dos closes tancats al sud-oest (`CorralA` i `CorralB`) amb murs baixos de maó i reixa de ferro, rètol `CORRALES`, braser amb llum taronja, gàbia penjant, estaques i presoners. **El Corralero** guarda el pas entre els dos closes.
- **Almacén exterior (`World/BarriosEstacion/AlmacenExterior`):** nau de maó amb coberta de xapa, moll de càrrega lateral, porta metàl·lica `PortaAlmacen`, rètol `ALMACÉN`, llums de moll i caixes/palets al davant.
- **Fons i carrer:** fanals de sodi, marquesina d'autobús, bancs, cotxe abandonat, contenidor, papereres i runa. No s'hi han posat GLB ni textures externes noves: tot el mobiliari surt de `RasoAssets`, `CampAssets`, `FactoryAssets` i `BrutalistAssets`; l'arquitectura, les vies, la marquesina i els vagons són geometria procedural amb els materials PBR del builder.

### Població exterior (`EstacionSpawner`, 5 NPCs)

| NPC | Perfil / model | Facció | Diàleg | Notes |
| --- | --- | --- | --- | --- |
| El Corralero | `estacion_corralero` | Segona Gran Horda | `estacion_corrales` | L'únic home de la Horda que queda a la ciutat; tanca narrativament l'origen de l'esclavista |
| La Sombra | `estacion_traficante` | Barons de Jerez | `estacion_mercado` | Botiga `estacion` (mercat negre) |
| El Chapista | `estacion_mecanico` | Arrabal | `estacion_mecanico` | Parla del banc de fabricació |
| Nadia | `estacion_nadia` | Arrabal | `estacion_nadia` | Aiguadera que busca la seva germana; reconeix l'alliberament del pres. Viu a l'altra banda de la via, lluny dels corrals: si la veuen xerrant amb algú, tots dos ho paguen |
| Prisionero | `estacion_prisionero` | Arrabal | `estacion_prisionero` | Presoner tancat al Corral A |

Tots tenen perfil a `CharacterStyleLibrary`, conjunt a `ClothingLibrary`, model modular a `NPC.MODELS` i persistència de mort `estacion_<id>`.

### Botiga `estacion` (La Sombra)

Catàleg de contraban: `banda_medicinal` (×2), `kit_primers_auxilis`, `municio_plom` (×12), `municio_escopeta` (×4), `bateria` (×3), `polvora` (×2), `kit_reparacio` (×2), `cervesa` (×4), `vi_negre` (×2) i `tiza` (×2). Els preus de `kit_primers_auxilis` i `tiza` tenen sobrepreu de mercat negre.

## Escena interior: `scenes/caos_almacen.tscn`

Interior de 24 × 16 m (X −12..12, Z −8..8, altura 6,5 m) amb solera de formigó, parets de maó amb sòcol, finestres altes de vidre brut, encavallades i bigues d'acer i sostre de xapa. El jugador arriba a `(0, 0.2, -6.0)` mirant cap al sud, amb la porta de sortida al mur nord.

- **Botí i existències (`World/ExistenciesAlmacen`):** prestatgeries `BK_StorageRack`, palets `FB_PalletCrates`, caixes de subministrament i municions `BK_SupplyCrate`/`BK_AmmoCrate`, barrils, ferralla, cartró i un generador. Els carregadors de kit els adjunten els seus `LootContainer` persistents.
- **Escriptori i registre:** `EscriptoriAlmacen` a ponent amb el pickup **`RegistreEstacion`** (`registre_estacion`, nota llegible amb `NoteReader`, pes 0,1, persistència `estacion_registre_almacen`). El text esmenta lots numerats, noms ratllats i destinacions cap a El Coso i la Casa de Canvi.
- **Gàbia (`World/JaulaAlmacen`):** gàbia de ferro al sud-est amb barrots, base de formigó i llitera; a dins hi ha el **Preso del Almacén** (`NPCs/PresoDelAlmacen`, perfil `estacion_prisionero`, diàleg `estacion_preso_almacen`, persistència `almacen_preso`). La vigila un **guarda del Almacén** (`NPCs/GuardaDelAlmacen`, perfil `estacion_horda`): un guarda local dels traficants que venen els presos —deutors i gent caiguda del Casco—, no un soldat de la Horda. I és un home, no una sentinella: la Horda no té màquines. Al costat del registre hi ha un **nucli de sentinella** mort sobre l'escriptori (`estacion_nucli_almacen`), peça per a qui la sap muntar (missió *Ulls de sentinella*).
- **Alliberament:** l'opció «T'obre la gàbia.» del diàleg del pres fixa `estacion_preso_alliberat`, dona +5 de relació amb El Arrabal, −5 amb la Segona Gran Horda i +10 XP (una sola vegada). En tornar-hi, el diàleg arrenca directament al node `fora`.

## Tancament de l'origen de l'esclavista

L'objectiu de l'origen de l'esclavista continua sent `troba_nova_font_esclaus`, que es resol amb **El Mayoral** a El Coso (Fase 2). A La Estación, **El Corralero** dona el tancament narratiu: si el jugador ja té el flag, l'opció «Sóc l'enllaç d'El Mayoral.» fixa `estacion_esclavista_tancat`, dona +5 de relació amb la Segona Gran Horda i +5 XP, i explica que els corrals són plens i que l'Almacén guarda els llibres de comptes. Sense el flag, l'opció no apareix. Un cop tancat, la conversa deriva a `enllac_ja`.

## Mapa, zona i ambient

- **Mapa local (`scripts/map_data.gd`):** `caos_estacion` amb Acceso Norte, Estación, Depósito de Agua, Mercado Negro, Andén Principal, Talleres, Boca del Túnel, Vías y Vagones, Corrales de la Horda, Almacén de la Estación; vagons i blocs del perímetre surten ratllats, sense nom; `caos_almacen` amb Muelle de Descarga i Nave del Almacén. El pas sud d'El Ensanche ja no consta com a tallat.
- **Títols (`ZoneRegistry`):** `LA ESTACIÓN` / «Ciudad Caos · La Estación» i `ALMACÉN DE LA ESTACIÓN` / «Ciudad Caos · Almacén de la Estación».
- **Paleta (`ZonePalette`):** `caos_estacion` (sutge i ferro, accent verd de coure, llum freda i glow vermell de senyal) i `caos_almacen` (maó i fusta, accent coure, llum freda). Àlies: `estacion`, `estacion_almacen`, `almacen`.
- **Exterior:** cel `sky_dusk.tres`, ACES, SSAO/SSIL, boira i boira volumètrica, `ProbeEstacion`, `PostProcess`, `DecalPass` (olis, esquerdes, humitats i sang), `HeroDressing` (papers, herbes i lones), `AmbientLife` (pols, insectes, vent, brunzit i grills), `AdvancedLighting` (tres feixos `FogVolume` i tres focus amb projector `street`), `SkyWeather` amb clima compartit `estacion` (bassals) i `AmbientDirector` amb el llit de ciutat (`city`), de dia i de nit.
- **Interior:** cel `sky_night.tres`, `ProbeAlmacen`, quatre fanals amb `FlickeringOmni`, `DecalPass` (oli, humitat, floridura, rovell, sang i una pintada), `HeroDressing`, `AmbientLife` (pols, vapor, gotes, cables, calaixeres i llums fredes), `AdvancedLighting` (tres feixos i dos focus amb projector `industrial`).
- **So (`soundscape` de la fitxa):** sempre, vent a la marquesina, ferros que cruixen, boca del túnel, degoteig del dipòsit, braser i cadenes als Corrales. De dia, enclusa i motor als Talleres. De 10 a 3 h, xiuxiueig al Mercado Negro. De nit, grills a les vies.
- **Consell de càrrega:** `LoadingScreen.MECHANIC_TIPS` inclou una pista de La Estación (Mercado Negro, Talleres i Almacén).

## Aspecte 2.0

| Mòdul (`scripts/`) | Què hi ha |
| --- | --- |
| `caos_estacion_edificio.gd` | Façana ocre de dues plantes, balustrada, frontó amb rellotge aturat a les 8:17 i tanca nord de ferro |
| `caos_estacion_vestibul.gd` | Pas central: rajola, tres taquilles, horari de sortides, cassetons, globus i bancs |
| `caos_estacion_canopy.gd` | Marquesina de fosa i xapa amb trams caiguts, rellotge penjat, rètols de via i equipatge |
| `caos_estacion_tracks.gd` | Balast, travesses, carrils, topalls, semàfors, telègraf i boca del soterrament (X −41) |
| `caos_estacion_wagons.gd` | Tres furgons, cisterna, cotxe de passatgers i dues plataformes |
| `caos_estacion_tank.gd` | Dipòsit d'aigua de 19 m amb mural |
| `caos_estacion_naves.gd` | Talleres amb dents de serra i Almacén exterior amb moll |
| `caos_estacion_barrios.gd` | Mercado Negro (quatre parades i veles), Corrales i mobiliari del pati |
| `caos_estacion_street.gd` | Paviments, vora de l'andana, palmeres, moreres, figueres de moro i fanals |
| `caos_estacion_blocks.gd` i `caos_estacion_looks.gd` | Blocs de les vores amb el seu aspecte, tàpia del pati, plaques i fons |

**Mides que cal respectar:** res del pas de vianants ni dels carrils no puja més de 12 cm; el jugador camina pel pla y = 0. Els vagons queden a més de mig metre del pas de taulons.

## Proves i auditories

- **Suite d'aspecte:** `fib/tests/test_caos_estacion_acabats.gd` (8 proves) comprova el pas obert, el rellotge, les cotes de les vies, els vagons, el soterrament i el dipòsit.
- **Suite:** `fib/tests/test_caos_estacion.gd` (6 proves) valida fitxers i estàndard visual, portals i obertura del pas de l'Ensanche, mapes/paletes/configs, diàlegs/botiga/perfils/registre, efectes d'alliberament i tancament de l'esclavista, i la construcció de les dues escenes amb els nodes i NPCs esperats.
- **Auditories (filtrades a `caos_estacion`):**
  - `audit_overlaps_all`: **0 encavalcaments** a La Estación i a l'Almacén.
  - `audit_light_signs_all`: **0 llums sobre rètols** (63 rètols i 41 llums a l'exterior).
  - `audit_curtains_posters_all`: **0 conflictes**.
  - `audit_zfight`: 171 cares visibles, gairebé totes dins dels GLB reutilitzats (palets, bancs i prestatges).

## Pendents

- Missions secundàries pròpies de La Estación, converses entre NPCs i veus (vegeu la Fase 5 a [[Pla de Ciudad Caos]]).
