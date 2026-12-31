---
tags: [disseny, ciudad_caos, arrabal, scene, assets, fase1]
---

# El Arrabal (Ciudad Caos)

Primer districte de [[Pla de Ciudad Caos]] i única zona jugable de la **Fase 1** (2026-12-24). És l'entrada a Ciudad Caos (l'antiga Múrcia) i fa de hub neutral: mercat, taller i posada abans d'endinsar-se a la resta de districtes.

> **Ciudad Caos 2.0, fase 1 (2026-12-30):** els edificis del voltant són volums grisos de `caos_arrabal_blocks.gd`, de 5 a 12 plantes, amb El Cobertizo i la Posada als baixos. Substitueixen les cases i l'skyline antics.
>
> **Fase 3 (2026-12-30):** acabats definitius, pendents d'aprovar. Vegeu «Acabats 2.0» més avall.

- **Escena:** `scenes/caos_arrabal.tscn` (`scripts/location_scene.gd` + `scripts/caos_arrabal_world.gd`).
- **Mapa local:** `caos_arrabal` a `MapScreen` (X −44..44, Z −38..46; el terreny visible arriba a X ±56 i Z −68..60 per encabir-hi l'skyline).
- **Títol emergent:** `CIUDAD CAOS` (targeta de partida: «Ciudad Caos · El Arrabal»).
- **Paleta:** `caos_arrabal` a `ZonePalette` (6 colors; àlies `ciudad_caos`).
- **Clima:** `SkyWeather` amb `climate_enabled = true`, `auto_weather = true`, `weather_zone = "ciudad_caos"` i bassals a la plaça i al carrer.

## Accés i desbloqueig

- El camí s'obre en mostrar qualsevol **epíleg de la Successió** (`carlos`, `carlos_auto`, `andres`, `garcia`, `vandalo` o `anarquia`): `DialogueManager.request_epilogue()` i l'acció `epilogue` activen el flag **`caos_desbloquejat`**. Un personatge nou o la introducció el reinicien (`DialogueManager.reset_caos_unlock()`, cridat des de `GameState.start_new_character()` / `start_intro_character()`).
- **En tancar l'epíleg**, el HUD (`scripts/hud.gd`, `_travel_to_ciudad_caos()`) carrega `caos_arrabal.tscn` amb l'arribada `caos_arrabal_from_epilogue`; el lector de notes mostra la pista «Tanca per marxar cap a Ciudad Caos».
- **Portal d'El Raso (`scripts/raso_caos_gate.gd`):** brancal asfaltat a llevant de l'esplanada industrial (Z 76, de X 70,05 a 80,4) amb pòrtic de formigó `CIUDAD CAOS`, garita `CONTROL DE ACCESO`, barrera llevadissa i llum de sòdi. Fins que `caos_desbloquejat` no és cert, la barrera és baixada, té col·lisió i el trigger `SortidaCiutatCaos` (`scene_exit_trigger.gd` amb `required_flag = &"caos_desbloquejat"`) no deixa passar; en desbloquejar-se la barrera s'aixeca amb un tween de 0,9 s. El camí està controlat pel **Vigilant de Carreteres** (`caos_control`), afegit al spawner d'El Raso a `(75,0, 80,3)`.
- **Mapa provincial:** `ProvincialMapData` afegeix `LOCATION_CAOS := &"ciudad_caos"` (node al nord d'El Raso) i la ruta `raso_ciudad_caos` de **2 racions**. La fita `FitaViatgeCiutat` (`TravelLandmark`, `location_id = &"ciudad_caos"`) és a l'entrada d'El Arrabal i descobreix la ubicació al mapa. El viatge ràpid arriba a `fast_travel_caos`; la tornada a El Raso (a peu o per mapa) és `raso_from_ciudad_caos`, que col·loca el jugador a l'oest del control (X 76,4, Z 76).

## Acabats 2.0

- **Blocs:** l'aspecte de cada un és a `scripts/caos_arrabal_looks.gd`. A ponent i a llevant mana el formigó vist; al nord, els blocs baixos crema i rosa.
- **Murals:** «HUERTA VIVA» a la mitgera sud de `BlocPati`, que es veu en entrar, i «Refrescos SEGURA» a la de `TorrePati`.
- **Mercat:** tres naus de planxa a alçades diferents (`MarquesinaMercado`), garlandes de bombetes amb llum de nit, cinc parades de fruita i lones fins a `TorrePati`.
- **Carrers:** Avenida de la Fama, Plaza del Arrabal, Calle del Barranco i Calle de la Posada, amb plaques.
- **Pista:** futbet amb dues porteries, cistella i grada, al solar nord-oest (X −27..−12, Z −33..−13).
- **Autobús 26:** abandonat a l'avinguda, a `(-3,1, 0, 29,4)`.
- **Pati de les Barracas:** horts, tomaqueres, estenedors, figueres de pala i dipòsits d'aigua.
- **Fora del barri:** tarongers mig secs i serra, sense col·lisió.

## Plànol d'El Arrabal

El jugador apareix a `(0, 0,2, 40,5)` mirant al nord, davant del Control de la Carretera.

| Zona del mapa | X | Z | Contingut |
| --- | --- | --- | --- |
| Control de la Carretera | −11,5..14,5 | 32..43,2 | Pòrtic `CIUDAD CAOS`, tanca sud, fita de viatge, sortida a El Raso |
| Carrer de la Carretera | −11,5..17,4 | −9..32 | Carrer d'accés amb fanals, cotxe sinistrat i brossa |
| Carrer dels Baixos | −44..−11,5 | −15..30,2 | Pas sota els blocs de ponent |
| Pista del Solar | −34..−9,2 | −36..−13 | Pista de futbol del solar |
| Mercado de la Chapa | −32,6..−4,6 | −9..21 | Marquesina, parades, foguera, mercader i curandera |
| Cobertizo | −44..−32,8 | −1,4..10,4 | Taller amb banc de fabricació i contenidor |
| Plaza del Arrabal | 4,6..24 | −16,8..13,4 | Plaça oberta entre el mercat, les barraques i la posada |
| Barracas del Barranco | 17,4..43,5 | −12,8..27,5 | Tendes de retalls, barraques de xapa, cotxe i ferralla |
| Posada | 10..22,2 | −34,4..−17,1 | Posada amb taulell exterior, toldilla i la posada Encarna |
| Paso al Casco Viejo | −9,2..30 | −38..−9 | Portal `CASCO VIEJO` obert cap a la Fase 2 amb arc, llum i trigger |

Els edificis on no s'entra són `MAP_BLOCKS` de la fitxa: surten ratllats, sense nom.

## So

El declara el camp `soundscape` de `scripts/locations/caos_arrabal.gd`, amb el llit de ciutat (`city`) de fons. Sempre: foguera del mercat, motor de la torre del pati i vent als terrats. De dia: xerrameca del mercat, cops al Cobertizo i cigales als horts. De nit: ràdio en una finestra, grills i un gos lluny.

## Mòduls

- `scripts/caos_arrabal_builder.gd` — materials PBR (formigó, totxo, xapa, pintures del kit d'El Raso), primitives, col·lisions, rètols en castellà i fanals amb llums nocturns.
- `scripts/caos_arrabal_terrain.gd` — esplanada plana amb dues superfícies PBR (`forest_asphalt` al carrer i la plaça, `camp_clearing` als solars) pintades per cel·les de 2 m i col·lisió en caixa.
- `scripts/caos_arrabal_gate.gd` — pòrtic de formigó, tanca lateral de 2,7 m, sortida automàtica a El Raso i fita `FitaViatgeCiutat`.
- `scripts/caos_arrabal_blocks.gd`, `caos_arrabal_looks.gd` — mides i aspecte dels blocs, plaques, cables i lones.
- `scripts/caos_arrabal_street.gd` — paviments, arbres, pista i autobús (`caos_bus.gd`), sobre la base comuna `caos_street.gd`.
- `scripts/caos_arrabal_yard.gd` — horts i barraques del pati.
- `scripts/caos_scrap.gd` — planxes, encavallades, lones, bombetes i parades.
- `scripts/caos_arrabal_market.gd` — Mercado de la Chapa: cobert de planxes, cinc parades de fruita, quatre `RB_MarketStall`, prestatgeries, caixes de fruita, barrils, tres bancs i una foguera amb flama animada de `CampFire`/`CampFlame`.
- `scripts/caos_arrabal_buildings.gd` — Cobertizo (baixos `CobertizoModel` + `CraftingBench` funcional `BancFabricacio` a `(-31,3, 0, 4,5)`), Posada (baixos `PosadaModel` + taulell `RB_MotelReceptionDesk` + toldilla de xapa), Barracas (tendes `PB_ScavTent` i `CV_Tent`, dues barraques de xapa, cotxe, contenidor, runa) i portal obert cap al Casco Viejo (`PortalAlCascoViejo`, amb arc, llum i trigger).
- `scripts/caos_arrabal_spawner.gd` — node `ArrabalSpawner` amb els 7 NPCs.
- `scripts/raso_caos_gate.gd` — carretera, pòrtic, garita, barrera i trigger a El Raso (muntat des de `raso_world.gd`).

## NPCs, botigues i serveis

| NPC | Model | Diàleg | Ubicació / funció |
| --- | --- | --- | --- |
| **Mateo** | `arrabal_mercader` | `arrabal_mercader` | Parada del mercat; botiga `arrabal` (racions, menjar, munició, bateries, ferralla, reparació) |
| **La Encarna** | `arrabal_posadera` | `arrabal_posadera` | Taulell de la Posada; botiga `posada` (cervesa, filets, formatge, ous, vi negre) |
| **La Tomasa** | `arrabal_curandera` | `arrabal_curandera` | Curandera al mercat; cura 25 PV amb una opció del diàleg |
| **Ciriaco, Consuelo, Tobías i Rosa** | `arrabal_vecino` / `arrabal_vecina` | `arrabal_vecino` | Quatre veïns que volten pel mercat, la posada i el carrer |

- Els perfils són a `CharacterStyleLibrary.ROLE_PROFILES`, els conjunts a `ClothingLibrary.ROLE_OUTFITS` i les entrades a `NPC.MODELS`. Tots tenen `persistent_id` (`arrabal_<id>`) i `NpcPersistence`; moren de forma persistent com la resta d'NPCs.
- Els textos dels diàlegs són en català, curts i sense lore dump; els rètols físics (`CIUDAD CAOS`, `ARRABAL`, `CONTROL DE ACCESO`, `MERCADO DE LA CHAPA`, `COBERTIZO`, `POSADA`, `CASCO VIEJO`) són en castellà.

## Reutilització d'assets i sistemes

No hi ha cap GLB propi; els rètols i murals són a `assets/materials/caos_arrabal/`. Els props surten dels kits existents: `RasoAssets` (`market_stall`, `market_shelf`, `produce_crate`, `crate`, `barrel`, `container`, `rubble`, `car_wreck`, `dumpster`, `trash_bin`, `trash_bag`, `bench`, `lamp_column`, `power_pole`, `dead_tree`, `motel_desk`), `CampAssets` (`tent`, `fire_pit`, `scrap_barrier`) i `MansionAssets.spawn_platja` (`scav_tent`), amb els materials PBR de `PbrMaterialLibrary`, `RasoMaterialLibrary` i `HeroMaterialLibrary`. Els sistemes reutilitzats són `SceneTransitions`, `ProvincialMapData`, `TravelLandmark`, `scene_exit_trigger.gd` (ara amb `required_flag` opcional), `MapScreen`, `ZoneRegistry`, `ZonePalette`, `SkyWeather`, `AmbientLife`, `DecalPass`, `HeroDressing`, `AdvancedLighting`, `CampFire`/`CampFlame`, `CraftingBench`, `ShopManager`, `DialogueManager`, `NpcPersistence` i `StaticBatcher`.

## Entorn i il·luminació

- `caos_arrabal.tscn` compleix l'estàndard visual: cel HDRI de capvespre, ACES, SSAO/SSIL, glow contingut, boira horitzontal i volumètrica, sol amb una sola cascada d'ombres (50 m), `post_process.tscn`, `ProbeArrabal` (100×18×96), `DecalPass`, `HeroDressing`, `AmbientLife` (pols, insectes, foc, vent i brunzit), `AdvancedLighting` (dos feixos `FogVolume`, dos focus amb projector `street`) i `SkyWeather`.
- Els fanals i el pòrtic s'encenen de nit segons `DayNight.night_factor()`; la foguera i les flames fan servir `FlickeringOmni`.
- `AmbientDirector` usa el llit exterior de dia i el nocturn de nit també a `caos_arrabal.tscn`.

## Proves i auditories

- `fib/tests/test_caos_facanes.gd` i `test_caos_volums.gd` — aspecte, rètols, murals, baixos, paviments i recorregut a peu.
- `fib/tests/test_ciudad_caos.gd` — 8 proves: desbloqueig i reinici de `caos_desbloquejat`, HUD de viatge, carretera i transicions, ubicació provincial i viatge de 2 racions, mapa/paleta/configs d'ambient, diàlegs/botigues/perfils, construcció de l'escena amb les zones i els 7 NPCs, i 0 conflictes coplanars de la geometria de codi (excloent GLBs i flames).
- Auditories executades amb filtre `caos_arrabal`: `audit_light_signs_all` 0 encavalcaments llum-rètol; `audit_curtains_posters_all` 0 conflictes; `audit_overlaps_all` 0 encavalcaments; `audit_zfight` conserva 8 cares visibles d'un barril i d'una barraca (anteriors a la fase 3) però la geometria de codi pròpia té 0 conflictes entre materials diferents.

## Pendents

La resta de districtes (La Estación), els interiors de la Posada i el Cobertizo i el contingut de la Fase 5 són a [[Pla de Ciudad Caos]] i al [[TO DO]]. La Fase 2 ([[El Casco Viejo (Ciudad Caos)]]) i la Fase 3 ([[El Ensanche i l'Embaixada (Ciudad Caos)]]) ja són jugables des del portal nord.
