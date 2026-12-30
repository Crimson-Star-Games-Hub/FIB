---
tags: [disseny, ciudad_caos, ensanche, embajada, scene, assets, fase3]
---

# El Ensanche i l'Embaixada (Ciudad Caos)

Tercer districte jugable de [[Pla de Ciudad Caos]] (**Fase 3**, 2026-12-24). És el barri de la reconstrucció fallida: grans avingudes i places de formigó fred, bloques inacabats, una grua morta i l'obra aturada del monument de la plaça. Al bell mig hi ha l'**Embaixada de la Confederació de l'Ebre**, l'única illa Art Deco de la ciutat (marbre negre, llautó daurat i laca), flanquejada per la **Casa de Canvi de los Barons** i la **Delegació del Tecnat d'Al-Andalus**.

> **Ciudad Caos 2.0, fase 1 (2026-12-30):** volums grisos de `caos_ensanche_blocks.gd`: avinguda, blocs populars, torre de formigó, tramvia i La Colonia, amb entrada lliure des del Paseo de la Embajada. Només queda una obra sense acabar.
>
> **Fase 2 (2026-12-30):** el districte ja té finestres, colors i materials definitius. Vegeu «Acabats 2.0».

- **Escenes:** `scenes/caos_ensanche.tscn` (exterior) i `scenes/caos_embajada.tscn` (interior Art Deco).
- **Mapa local:** `caos_ensanche` (X −44..44, Z −44..44; terreny visible X ±60, Z −68..60) i `caos_embajada` (X −12..12, Z −10..10).
- **Títols emergents:** `EL ENSANCHE` i `EMBAJADA DE LA CONFEDERACIÓ DEL EBRO` (targetes: «Ciudad Caos · El Ensanche» i «Ciudad Caos · Embaixada de la CdE»).
- **Paletes:** `caos_ensanche` (formigó fred, acer i accent daurat) i `caos_embajada` (negre, llautó i vellut) a `ZonePalette` (21 zones en total; àlies `ensanche`, `embajada`, `embajada_cde`).
- **Clima:** `SkyWeather` a l'exterior amb `climate_enabled = true`, `auto_weather = true`, `weather_zone = "ensanche"` i bassals propis a `PUDDLE_ZONE_SITES["ensanche"]`; hi passa el `DroneFlyby` ambiental.

## Accés i portals

- **Des del Casco Viejo:** el carreró de ponent del Casco ja no està tallat. `caos_casco_gate.gd` (`PasoAlEnsanche`) ara té un arc obert amb el rètol `ENSANCHE`, llums i el trigger `SortidaEnsanche` (`caos_ensanche_from_casco`). S'entra a El Ensanche pel portal de ponent a `(−37,5, 0,2, 0,0)` mirant a l'est.
- **Tornada al Casco:** el portal de ponent d'El Ensanche (`PortalDelEnsanche/SortidaCascoViejo`) té el trigger `caos_casco_from_ensanche`, que deixa el jugador al Casco a `(−40,0, 0,2, −3,0)`.
- **Embaixada:** la porta `PortaEmbajada` de la façana sud (Z = −28) dona a `caos_embajada.tscn` amb `caos_embajada_from_ensanche`; la porta interior `PortaSortidaEmbajada` torna a l'Ensanche a `(0, 0,2, −23,6)` (`caos_ensanche_from_embajada`).
- **Cap a La Estación:** el pas del sud (X = 0, Z = 41) ja no està tallat: `PasoALaEstacion` ara és un arc obert amb rètol `ESTACIÓN`, llums i el trigger `SortidaEstacion` (tota la boca sud) que porta a `caos_estacion.tscn` amb `caos_estacion_from_ensanche`. La tornada és per `caos_ensanche_from_estacion` a `(0, 0.2, 36.0)`. Vegeu [[La Estación (Ciudad Caos)]].

## Plànol d'El Ensanche

El jugador apareix al portal de ponent a `(−37,5, 0,2, 0,0)` mirant a l'est.

| Zona del mapa | X | Z | Contingut |
| --- | --- | --- | --- |
| Portal del Ensanche | −44..−38 | −8,8..8,8 | Arc `ENSANCHE`, llums i trigger cap al Casco |
| Avenida de la Reconstrucción | −38..−18 | −8,8..8,8 | Avinguda ampla de formigó amb fanals |
| Plaza de la Reconstrucción | −19..25 | −20,6..20 | Plaça amb el monument inacabat, grua torre, bastida, generador i tanques |
| Paseo de la Embajada | −11,5..15,2 | −28..−16 | Passeig amb catifa i fanals daurats fins a l'Embaixada |
| Embajada de la CdE | −14..14 | −42..−28 | Antic Casino de Murcia, Art Deco negre i daurat |
| Casa de Cambio | 22,8..35,7 | −1,7..11,7 | Finestra enreixada, taulell i rebedor dels Barons de Jerez |
| Calle del Tecnat | 22,8..41 | −35,2..−9,6 | Accés a la torre del Tecnat |
| Delegación del Tecnat | 24,4..35,6 | −33,6..−22,4 | Torre mig construïda, antena, ràdio i generador |
| La Colonia | −42..−11,5 | −34..−21 | Enclavament ric, amb reixa, font i jardí |
| Obra Aturada | −30,6..−19 | −20..−9,2 | Edifici a mig fer, tancat |
| Torre de Hormigón | 40..46 | −6,5..8,5 | Torre residencial de formigó, tancada |
| Calle del Ensanche Oeste | −44..−18 | 20..29,2 | Carrer lateral |
| Calle del Ensanche | −18..44 | 20..29,2 | Carrer entre la plaça i els blocs del sud |
| Paso a la Estación | −9..9 | 26..44 | Avinguda sud oberta cap a `ESTACIÓN` (Fase 4) |

Els edificis on no s'entra són `MAP_BLOCKS` de la fitxa: surten ratllats, sense nom.

## So

El declara el camp `soundscape` de `scripts/locations/caos_ensanche.gd`, amb el llit de ciutat (`city`) de fons. Sempre: motors de l'obra i del Tecnat, font de La Colonia i ferros de la grua. De dia: cops a l'obra i ocells a La Colonia. De nit: neó de la Casa de Cambio, ràdio en un balcó i grills. Dins de la reixa de La Colonia, el soroll de la ciutat baixa 11 dB.

## Mòduls de l'exterior (`caos_ensanche`)

- `scripts/caos_ensanche_builder.gd` — extends `caos_casco_builder.gd`: hi afegeix formigó fred, acer, marbre negre i clar, llautó, laca, vellut i maragda PBR, i els carregadors `mansion()` (props Art Deco de `MansionAssets`) i `brutalist()` (generador, barreres, ràdio… de `BrutalistAssets.spawn_bunker`).
- `scripts/caos_ensanche_terrain.gd` — reutilitza `caos_district_terrain.gd`: formigó fred a avingudes, plaça, passeig i esplanada est; terra i grava a la resta.
- `scripts/caos_ensanche_gate.gd` - portal obert de ponent cap al Casco (`SortidaCascoViejo`) i arc obert `PasoALaEstacion` amb rètol `ESTACIÓN`, llums i trigger `SortidaEstacion` cap a La Estación.
- `scripts/caos_ensanche_plaza.gd` — Plaza de la Reconstrucción: monument inacabat amb formigó i ferros, bastida de tubs, grua torre aturada amb balisa vermella, generador i focus d'obra, tanques, caixes, runa, contenidor, cotxe sinistrat i fanals.
- `scripts/caos_ensanche_embajada_ext.gd` — Embaixada Art Deco: cos de marbre negre, torre escalonada, banda de marbre clar, pilastres i cornises daurades, vitralls daurats, portal amb columnes i dosser, sol ixent daurat, rètol `EMBAJADA DE LA CONFEDERACIÓN DEL EBRO`, graons amples, catifa, fanals daurats i porta `PortaEmbajada`.
- `scripts/caos_ensanche_barrios.gd` — Casa de Canvi (façana de pedra, finestra amb reixa, taulell de fusta i llautó, caixa forta i prestatgeries a dins) i Delegació del Tecnat (torre de formigó amb estructura oberta, antena de 10 m amb plats, balisa vermella, porta metàl·lica cegada, generador, taula amb `BK_RadioUnit` i llums fredes) més fanals, vehicles, marquesina de bus, bancs, brossa, tendes i barreres.
- `scripts/caos_ensanche_blocks.gd` — mides de cada edifici, torre de formigó, La Colonia, carrer, tramvia i skyline.
- `scripts/location_scene.gd`, `caos_ensanche_world.gd` i `caos_ensanche_spawner.gd` — directora, orquestrador (terreny, portal, plaça, embaixada, barris, blocs, límits, trigger `AreaEmbaixada` i llums nocturns) i població.

## Acabats 2.0

El contrast entre rics i pobres es llegeix a cada façana: els blocs tenen vidres trencats, guix caigut, roba estesa i galeries tancades amb alumini; La Colonia té pedra neta, llautó, llum càlida i aigua.

- **Finestres, persianes i murs:** `shaders/caos_facade.gdshader` dibuixa tota una façana en un sol pla, amb brancal, persiana, vidre i una habitació simulada al darrere. Els estils són files de `caos_facade_materials.gd`.
- **Aspecte de cada edifici:** `caos_ensanche_looks.gd` (estil, colors, balcons, baranes, tendals i botigues). Per canviar un color o un rètol només cal tocar aquest fitxer.
- **Volum:** `caos_facade_detail.gd` amb `caos_relief_popular.gd` (galeries i torres d'escala), `caos_relief_avenue.gd` (balcons i edifici vell), `caos_relief_deco.gd` (La Colonia), `caos_shopfront.gd` (botigues i portals), `caos_roofscape.gd` (terrats) i `caos_facade_life.gd` (tendals, roba, aires i antenes).
- **Rètols:** `caos_signs.gd`, amb comerços inventats i en castellà.
- **La Colonia:** `caos_colonia.gd`. La reixa daurada és sempre oberta. Hi ha font amb aigua, tarongers, bardisses, bancs i quatre fanals.
- **Torre de formigó:** `caos_concrete_tower.gd`, amb les mides de `caos_landmarks.gd`.
- **Tramvia:** `caos_tram.gd`, línia 1 a Plaza Circular.
- **Carrer:** `caos_ensanche_street.gd`. Asfalt, panot, llosa, llambordins amb vies i passeig polit, cada un a la seva cota, i vuit palmeres i nou tarongers (`caos_plants.gd`).
- **Fons:** `caos_skyline.gd` amb `"acabat": true` posa finestres a la ciutat llunyana. Els altres districtes encara la tenen grisa.

## Embaixada de la Confederació de l'Ebre (`caos_embajada.tscn`)

Antic Casino de Murcia convertit en delegació de la CdE: saló Art Deco de 24 × 20 m (X −12..12, Z −10..10, altura 7,2 m). Terra de marbre negre, catifa de vellut vermell amb vores daurades, parets de marbre negre amb panells de vellut maragda i pilastres de llautó, sostre de cassetonat amb bigues daurades, dues aranyes, columnes Art Deco, taula i cadira de l'Embajadora sobre una tarima amb graons, sol ixent daurat al mur nord, banderes, zona de seients amb sofà, butaques i tauleta, vitrina i consola, plantes i aplics daurats.

- `scripts/caos_embajada_world.gd` — construeix el món amb `caos_ensanche_builder.gd` (PBR) i props `MansionAssets` (aranyes, columnes, escriptori, butaques, sofà, tauleta, vitrina, consola, testos i llibres); porta `PortaSortidaEmbajada` cap a l'Ensanche i trigger `AreaEmbajadaInterior` (`embaixada_cde_ciudad_caos`).
- `scripts/caos_embajada_spawner.gd` — **Embajadora Clara** (`embajada_cde`), facció `confederacio_ebre`, diàleg `embajada_cde`.
- `scripts/location_scene.gd` — directora de l'escena; arribada interior a `(0, 0,2, 8,2)` mirant al nord.

## NPCs, diàlegs, botigues i objectius d'origen

| NPC | On | Model | Diàleg | Botiga / funció |
| --- | --- | --- | --- | --- |
| **El Cambista** | Casa de Canvi (`24,5, 5,0`) | `ensanche_cambista` | `ensanche_cambista` | Botiga `barones`; dipòsit de 25 Vaines → +10 relació amb els Barons de Jerez (repetible) |
| **Ingeniera Salma** | Delegació del Tecnat (`30,0, −19,6`) | `ensanche_tecnico` | `ensanche_tecnico` | Botiga `tecnat`; lliura la `radio_alt_rang` una vegada (+5 relació Tecnat, +4 XP) |
| **El Capataz** | Plaza de la Reconstrucción | `ensanche_obrero` | `ensanche_obrero` | Obrer de l'obra aturada; conversa ambiental |
| **Guàrdia de la CdE** ×2 | Davant l'Embaixada (`±4,6, −23,2`) | `ensanche_guardia` | `ensanche_guardia` | Guàrdies de la Confederació; orientació breu |
| **Embajadora Clara** | Interior de l'Embaixada | `embajada_cde` | `embajada_cde` | Botiga `embajada`; aliança única +15 relació CdE, aportació de 25 Vaines +8 (repetible) |

- **Objectiu d'origen diplomàtic (`origen_diplomatic`):** l'àrea `embaixada_cde_ciudad_caos` s'activa amb `QuestTrigger` a l'exterior de l'Embaixada (`AreaEmbaixada`, radi 5 m) i a l'interior (`AreaEmbajadaInterior`, radi 4,5 m). En entrar-hi es completa `troba_embaixada`.
- **Objectiu d'origen científic (`origen_cientific`):** nou objecte `radio_alt_rang` («Ràdio d'alt rang», pes 1,2, valor 220, icona de bateria reutilitzada) a `ItemDB`; el dona la Ingeniera Salma amb el diàleg o es compra a la botiga `tecnat` per 180 Vaines (amb sobrepreu). En tenir-lo a l'inventari es completa `troba_radio`.
- **Objectiu d'origen mercader:** els Barons de Jerez s'afegeixen a les faccions secundàries explotables amb la Casa de Canvi (`faction_relation` +10 per 25 Vaines), juntament amb Jesuïtes, Terra Lliure i Horda.
- **Botigues noves a `ShopManager`:** `barones` (licors, tabac, pólvora, munició, reparació i cuir), `tecnat` (ràdio d'alt rang, bateries, reparació, cargols i plàstic) i `embajada` (champagne, caviar, vi blanc, formatge, material sanitari).
- **Perfils i models:** `ensanche_cambista`, `ensanche_tecnico`, `ensanche_obrero`, `ensanche_guardia` i `embajada_cde` a `CharacterStyleLibrary`, `ClothingLibrary` i `NPC.MODELS`, amb persistència de mort `ensanche_*` / `embajada_clara`.

## Entorn, il·luminació i reutilització

- **Estàndard visual:** `caos_ensanche.tscn` té HDRI de capvespre, ACES, SSAO/SSIL, glow contingut, boira horitzontal i volumètrica, `PostProcess`, `ProbeEnsanche` (104×22×104), `DecalPass`, `HeroDressing`, `AmbientLife` (pols d'obra, insectes, vent, brunzit), `AdvancedLighting` (tres feixos i dos focus amb projector, un `street` i un `deco`), `SkyWeather` amb clima `ensanche` i `DroneFlyby`. `caos_embajada.tscn` té HDRI de nit, ACES, glow més càlid, boira volumètrica, `PostProcess`, `ProbeEmbajada` (26×8,2×22), decals molt nets, dressing, ambient, `AdvancedLighting` (tres feixos i dos focus amb projector `deco`) i llums daurats estables.
- **Cap GLB ni textura externa nova:** l'Embaixada reutilitza `MansionAssets` (props Art Deco de la mansió) i la resta de l'Ensanche reutilitza `RasoAssets`, `CampAssets`, `BrutalistAssets.spawn_bunker` (`generator`, `barrier`, `radio`) i `MansionAssets.spawn_platja` (`scav_tent`), amb materials PBR de `PbrMaterialLibrary`/`RasoMaterialLibrary` i geometria procedural amb `MeshFactory`.
- **Sistemes reutilitzats:** `SceneTransitions`, `MapScreen`, `ZoneRegistry`, `ZonePalette`, `SkyWeather`, `AmbientLife`, `DecalPass`, `HeroDressing`, `AdvancedLighting`, `AmbientDirector`, `LoadingScreen`, `DialogueManager` (efecte `faction_relation` i `item`), `ShopManager`, `QuestManager`/`QuestTrigger`, `ItemDB`, `NpcPersistence`, `CharacterStyleLibrary`, `ClothingLibrary`, `CampFire` i `StaticBatcher`. També s'ha completat `ProvincialMapData.location_for_map_id`/`location_for_scene_path` perquè tots els mapes i escenes de Ciudad Caos (`caos_arrabal`, `caos_casco`, `caos_caridad`, `caos_coso`, `caos_ensanche`, `caos_embajada`) apuntin a `LOCATION_CAOS`.

## Proves i auditories

- `fib/tests/test_caos_ensanche.gd` — suite nova de 5 proves: fitxers i estàndard visual de les dues escenes, portals i obertura del pas del Casco, mapes/paleta/configs d'ambient i clima, diàlegs/botigues/perfils/objecte `radio_alt_rang` i objectius d'origen diplomàtic i científic, i construcció real de les dues escenes amb les zones, portes, triggers i NPCs esperats.
- Auditories afegides a `audit_overlaps_all`, `audit_light_signs_all`, `audit_curtains_posters_all` i `audit_zfight`:
  - `audit_overlaps_all` (filtre `caos_`): **0** encavalcaments a El Ensanche i a l'Embaixada; es mantenen els falsos positius de les flames d'El Coso.
  - `audit_light_signs_all`: **0** encavalcaments llum-rètol a totes les escenes de Ciudad Caos.
  - `audit_curtains_posters_all`: **0** conflictes a totes les escenes de Ciudad Caos.
  - `audit_zfight`: El Ensanche 658 i l'Embaixada 396 conflictes residuals (interns dels GLB `AD_Desk*`/`AD_DisplayCabinet`/`AD_Sofa`/`AD_Rug` i unions de bigues i lloses); pendent de la passada general de poliment.

## Pendents

- **VoxelGI cuit:** `caos_embajada` (i els interiors de la Fase 2 i 4) ja té les dades cuites a `assets/lighting/voxel_gi/` i és a `AdvancedLighting.GI_CONFIG` (Fet el 2026-12-24 amb `tools/bake_voxel_gi.gd`).
- La Casa de Canvi té taulell exterior i rebedor tancat; un interior gran opcional i el contingut de la Fase 5 (missions secundàries, veus i poliment) són al [[Pla de Ciudad Caos]] i al [[TO DO]]. La Fase 4 ([[La Estación (Ciudad Caos)]]) ja és jugable.
