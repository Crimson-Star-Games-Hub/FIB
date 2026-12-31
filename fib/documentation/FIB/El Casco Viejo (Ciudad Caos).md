---
tags: [disseny, ciudad_caos, casco, coso, caridad, scene, assets, fase2]
---

# El Casco Viejo (Ciudad Caos)

Segon districte jugable de [[Pla de Ciudad Caos]] (**Fase 2**, 2026-12-24). És el nucli antic de Ciudad Caos (l'antiga Múrcia): arquitectura barroca i neoclàssica en ruïnes, l'Hospital de la Caritat dels Jesuïtes, el recinte d'El Coso de la Gran Horda, el Palau Episcopal i el barri de les Adoberies amb la casa segura de Terra Lliure. S'hi accedeix des del portal nord d'[[El Arrabal (Ciudad Caos)]] i el pas cap a l'Ensanche encara està tallat (Fase 3).

> **Ciudad Caos 2.0, fase 4 (2026-12-30):** aspecte definitiu. El mapa arriba a Z 92 i s'hi entra per la riba sud, a `(0, 0,2, 86)`. La catedral només té una torre, a l'esquerra. Els mòduls són a «Aspecte 2.0», més avall; on contradiguin la resta de la pàgina, mana aquella secció.

- **Escenes:** `scenes/caos_casco.tscn` (exterior), `scenes/caos_caridad.tscn` (interior de l'Hospital de la Caritat) i `scenes/caos_coso.tscn` (interior d'El Coso).
- **Mapa local:** `caos_casco` (X −44..44, Z −42..92; terreny visible X ±60, Z −68..122), `caos_caridad` (X −7..7, Z −6..6) i `caos_coso` (X −16..16, Z −16..16).
- **Títols emergents:** `CASCO VIEJO`, `HOSPITAL DE LA CARIDAD` i `EL COSO` (targetes: «Ciudad Caos · El Casco Viejo», «Ciudad Caos · Hospital de la Caridad» i «Ciudad Caos · El Coso»).
- **Paletes:** `caos_casco`, `caos_caridad` i `caos_coso` a `ZonePalette` (6 colors cadascuna; àlies `casco`, `casco_viejo`, `caridad`, `coso`).
- **Clima:** `SkyWeather` a l'exterior amb `climate_enabled = true`, `auto_weather = true`, `weather_zone = "casco"` i bassals propis a `PUDDLE_ZONE_SITES["casco"]`.

## Accés i portals

- **Des d'El Arrabal:** el carreró nord ja no està tallat. `caos_arrabal_buildings.gd` (`_build_casco_portal`) aixeca el portal `CASCO VIEJO` amb dos pilars, biga, llum nocturna i el trigger automàtic `PortalAlCascoViejo/SortidaCascoViejo` (`caos_casco_from_arrabal`). S'entra a El Casco per la riba sud a `(0, 0,2, 86,0)` mirant al nord. El portal sud del Casco té el trigger `SortidaElArrabal` (`caos_arrabal_from_casco`) que torna a El Arrabal a `(0, 0,2, −30,0)`.
- **Hospital de la Caridad:** porta `PortaCaridad` a la façana oest de l'edifici (X = 20,9, Z = 4) → `caos_caridad.tscn` amb `caos_caridad_from_casco`; la porta interior `PortaSortidaCaridad` torna al Casco a `(19,4, 0,2, 4,0)` (`caos_casco_from_caridad`).
- **El Coso:** porta `PortaCoso` al sud del recinte circular (27, −14,5) → `caos_coso.tscn` amb `caos_coso_from_casco`; la porta interior `PortaSortidaCoso` torna al Casco a `(27,0, 0,2, −13,2)` (`caos_casco_from_coso`).
- **Cap a l'Ensanche:** el carreró de ponent (Z −8..2) queda tallat pel mur `PasoAlEnsanche`, la barrera `BarreraEnsanche`, runa i el rètol `ENSANCHE` (Fase 3). El mapa local ja hi reserva la zona «Paso al Ensanche».

## Plànol d'El Casco Viejo

El jugador apareix a la riba sud a `(0, 0,2, 86,0)` mirant al nord.

| Zona del mapa | X | Z | Contingut |
| --- | --- | --- | --- |
| Riba Sur | −44..44 | 78..92 | Arribada i sortida a El Arrabal |
| Río Segura Oeste | −44..−4,2 | 50..78 | Llit amb un fil d'aigua; no s'hi baixa |
| Puente de los Peligros | −4,2..4,2 | 50..78 | Pont de pedra amb capelleta |
| Río Segura Este | 4,2..44 | 50..78 | L'altra banda del riu |
| Paseo del Río | −44..44 | 41,4..50 | Passeig entre el riu i la muralla |
| Portal del Casco | −5,3..5,3 | 39,6..42 | Arc de pedra `CASCO VIEJO` |
| Calle Mayor | −3,6..3,6 | 17..39,6 | Carrer principal amb fanals, brossa i runa |
| Plaza del Cardenal | −15..20,8 | −10..17 | Plaça amb la font seca, bancs, fites i fanals |
| Atrio de la Catedral | −44..16,4 | −38..−10 | Atri de la catedral amb arbres morts i runa |
| Catedral de Santa María | −12,5..12,5 | −40,5..−26,5 | Façana barroca en ruïnes amb la torre a l'esquerra, rosassa, portal i graons |
| Torre de la Catedral | −20,8..−12,5 | −36,4..−26 | Torre sencera, tancada |
| Palacio Episcopal | −42,3..−25,2 | −31,9..−12,1 | Palau Episcopal / antic seminari (façana est i portal tancat) |
| Paso al Ensanche | −44..−15 | −10..3,6 | Carreró tallat cap a l'Ensanche amb rètol `ENSANCHE` |
| Calle de las Adoberías | −44..−21,5 | 3,6..8 | Carrer de les Adoberies |
| Barrio de las Adoberías | −44..−21,5 | 8..39,6 | Bassals de tenyir, estenedors de pells, runa i casa segura de Terra Lliure |
| Hospital de la Caridad | 20,9..36,3 | −2,7..10,7 | Façana i porta de l'hospital dels Jesuïtes (`HOSPITAL DE LA CARIDAD`) |
| Calle del Coso | 12,5..44 | −38..−4,5 | Accés a El Coso |
| Pasaje del Cardenal | 20..44 | 10,8..28 | Pasaje Art Déco tancat amb reixa; no s'hi entra |
| El Coso | 16,8..37,2 | −35,2..−14,8 | Recinte circular de maó amb portal `PLAZA DE TOROS` |

Els edificis on no s'entra són `MAP_BLOCKS` de la fitxa: surten ratllats, sense nom.

## So

El declara el camp `soundscape` de `scripts/locations/caos_casco.gd`, amb el llit de ciutat (`city`) de fons. Sempre: el riu a banda i banda del pont, gotes sota els arcs i degoteig a les basses. De dia: coloms a la plaça i corbs a la torre. De 17 a 23 h: públic a El Coso. De nit: neó al Pasaje, ràdio i grills. La campana de la catedral toca a les 7 h (3 tocs), a les 12 h (5) i a les 20 h (3). La font de la plaça és seca i no sona.

## Mòduls de l'exterior (`caos_casco`)

- `scripts/caos_casco_builder.gd` — extends `caos_arrabal_builder.gd`: afegeix materials PBR de pedra calcària (`limestone`/`limestone_dark`), estuc (`plaster_cream`/`plaster_ochre`), terracota, ferro forjat i bronze antic, i ajudants d'arquitectura clàssica (columnes amb base/capitell, obertures d'arc de mig punt, rosasses, frontons, cornises i murs en ruïnes esglaonats). Els volums són MeshFactory/PBR; no hi ha colors plans.
- `scripts/caos_district_terrain.gd` — **terreny pla compartit** de Ciudad Caos (malla per cel·les de 2 m amb dues capes PBR barrejades per `ground_blend.gdshader` i col·lisió en caixa). El fan servir `caos_arrabal_terrain.gd` (refactoritzat per delegar-hi), `caos_casco_terrain.gd` (pedra enllosada i terra) i el terra de l'arena de `caos_coso_world.gd`.
- `scripts/caos_casco_terrain.gd` — esplanada del Casco: `stone` (enllosat) als carrers, plaça, atri, davant de l'hospital, accés al Coso i Adoberies; `camp_clearing` a la resta.
- `scripts/caos_casco_gate.gd` — portal sud `CASCO VIEJO`, murs de pedra laterals amb sòcol i cornisa, llum nocturna, trigger de tornada a El Arrabal a la riba sud i el pas tallat `PasoAlEnsanche`.
- `scripts/caos_casco_cathedral.gd` — font seca de la plaça del Cardenal; catedral de Santa María amb cos de nau, façana central amb columnes, portal d'arc, rosassa, finestres, cornises, frontó, creu de ferro, graons i runa; Palau Episcopal amb cos, coberta, façana de dues plantes, portal cec, finestres d'arc, cornises, frontó i runa.
- `scripts/caos_casco_barrios.gd` — Hospital de la Caridad (façana, portal d'arc, columnes, rosassa, creu, llums i porta `PortaCaridad`); recinte exterior d'El Coso (anell de maó amb sòcol/cornisa/pilastres, façana `PLAZA DE TOROS`, banderoles, llums i porta `PortaCoso`); Adoberies (casa segura oberta de Terra Lliure amb taula, llum i penjoll vermell, bassals de tenyir, estenedors de pells amb fusta i cuir PBR, murs en ruïnes, caixes, barril, contenidor, tenda `PB_ScavTent`, arbre mort); casa posterior `RB_HouseBlock1F` a la cantonada sud-est, skyline de fons amb `RB_HouseBlock2F`, `RB_FactoryHallRuined` i xemeneies, i mobiliari urbà (fanals, bancs, arbres morts, papereres, bosses, caixes,runes i fites de pedra).
- `scripts/location_scene.gd`, `caos_casco_world.gd` i `caos_casco_spawner.gd` — directora de l'escena, orquestrador (terreny, portal, catedral, barris, límits i llums nocturns segons `DayNight`) i població (Rocío, el germà Damián i Doña Carmen).

## Aspecte 2.0

| Mòdul | Què fa |
| --- | --- |
| `caos_stonework.gd` | Peces de pedra compartides: murs de carreu, arcs foradats, motllures, columnes, estàtues, teulades i ruïnes |
| `caos_casco_blocks.gd` | Mida de cada casa, plaques de carrer, cables i tendals de la Calle Mayor |
| `caos_casco_looks.gd` | Color, botigues, miradors i torrella de cada casa |
| `caos_relief_casco.gd` | Balcons, persianes, porticons, miradors i l'edifici modern de la plaça |
| `caos_casco_cathedral.gd` | Façana corba de la catedral, amb la banda dreta caiguda |
| `caos_casco_tower.gd` | Torre acabada, amb les mides de `caos_landmarks.gd` |
| `caos_casco_palaces.gd` | Font, Palacio Episcopal i façana de l'Hospital de la Caridad |
| `caos_casco_coso.gd` | Exterior de la plaça de toros |
| `caos_casco_passage.gd` | Pasaje del Cardenal, tancat amb reixa |
| `caos_casco_gate.gd` | Muralla amb merlets i els dos portals |
| `caos_casco_street.gd` | Paviments, tarongers, palmeres i fanals |
| `caos_river.gd`, `caos_river_bridge.gd` | Llit, murs i aigua; pont i capelleta |

Els rètols surten de `assets/materials/caos_casco/signs.png`, que es regenera amb `tools/make_caos_casco_textures.ps1`. Les proves són a `test_caos_facanes.gd`, `test_caos_volums.gd` i `test_district_shadows.gd`.

## Hospital de la Caridad (`caos_caridad.tscn`)

Antiga església/convent reconvertit en hospital de campanya, interior de 14 × 12 m (X −7..7, Z −6..6, altura 6,2 m), decoració barroca pobra: guix i sòcol de pedra, pilastres, finestres altes d'arc a la paret nord, sostre de fusta amb bigues, corredor de pedra, tarima-presbiteri amb altar, creu, canelobres i espelmes, tres llits hospitalaris amb sueros, armari, biombo, prestatgeries de medicines, carro de medicines, cadira de rodes, caixa, bidó i banc d'espera. La porta oest dona al Casco (arribada a `(−5,6, 0,2, 0)` mirant a l'est).

- `scripts/caos_caridad_world.gd` — construeix el món amb `caos_casco_builder.gd` (PBR), `MansionAssets.spawn_hospital` i `MansionAssets.spawn_church`; llums càlides amb `FlickeringOmni` i llum freda suau de les finestres; `World` correctament tancat amb col·lisions de parets, llinda i terra.
- `scripts/caos_caridad_spawner.gd` — **Hermana Ángeles** (`casco_hermana`), facció `jesuites`, diàleg `caos_caridad`.

## El Coso (`caos_coso.tscn`)

Plaça de toros interior de 32 × 32 m: arena de sorra PBR, barrera de fusta amb travessa de pedra, graons de pedra en tres nivells, anell exterior de maó amb sòcol i cornisa, túnel sud amb porta al Casco, palco de fusta amb tron i drap vermell, sis estaques de cranis, gàbia penjant, fustes, barrils, ferralla, bancs i quatre torxes amb flama animada de `CampFire`/`CampFlame` (més una llum focal amb projector). El jugador arriba al túnel a `(0, 0,2, 13,0)` mirant al nord.

- `scripts/caos_coso_world.gd` — construeix el terra amb `caos_district_terrain.gd`, anell exterior, graons, barrera amb col·lisions, túnel i porta `PortaSortidaCoso`, palco, torxes, gàbia i props; tot amb materials PBR i peces de `CampAssets`.
- `scripts/caos_coso_spawner.gd` — **El Mayoral** (`casco_mayoral`, diàleg `coso_mayoral`, dalt la tarimeta) i **El Cautivo** (`casco_cautivo`, diàleg `coso_cautivo`), tots dos de la facció `segona_gran_horda`.

## NPCs, diàlegs i faccions

| NPC | On | Model | Diàleg | Funció |
| --- | --- | --- | --- | --- |
| **Rocío** | Casa segura de les Adoberies (`−37,6, 22,0`) | `casco_terraliure` | `casco_terraliure` | Contacte de Terra Lliure; explicació breu i ajuda única (+5 relació amb Terra Lliure) |
| **Hermano Damián** | Vora El Coso (`22,0, −7,6`) | `casco_predicador` | `casco_predicador` | Predicador d'El Purgatorio; parla del dolor i de l'arena |
| **Doña Carmen** | Volta per la plaça del Cardenal | `casco_vecina` | `casco_vecina` | Veïna del Casc; parla de la catedral i de l'Ensanche |
| **Hermana Ángeles** | Hospital de la Caridad | `casco_hermana` | `caos_caridad` | Botiga `caridad`, cura completa per 20 Vaines i almoina de 10 Vaines (+5 relació amb Jesuïtes) |
| **El Mayoral** | Palco d'El Coso | `casco_mayoral` | `coso_mayoral` | Contacte de la Gran Horda; fixa `troba_nova_font_esclaus` i dona +8 de relació amb la Horda (una vegada) |
| **El Cautivo** | Costat de la gàbia d'El Coso | `casco_cautivo` | `coso_cautivo` | Presoner que espera el seu torn (ambientació, sense lore dump) |

- Tots els perfils són a `CharacterStyleLibrary.ROLE_PROFILES`, els conjunts a `ClothingLibrary.ROLE_OUTFITS` i els models a `NPC.MODELS`; tenen `persistent_id` (`casco_*`, `caridad_hermana`, `coso_*`) i `NpcPersistence`.
- **Efecte de relació de facció nou:** `DialogueManager._apply_effects` accepta `{"faction_relation": {"faction": "jesuites", "delta": 5}}`; aplica `GameState.change_faction_relation(faction, delta)` amb el retall -100..100. S'usa a les almoines de l'Hospital, a l'ajuda de Terra Lliure i al tracte amb El Mayoral.
- **Botiga `caridad`** (`ShopManager`): banda medicinal, remei cassolà, kit de primers auxilis, ració i llet, amb descompte en bandes i remeis.
- Els rètols físics són en castellà (`CASCO VIEJO`, `ENSANCHE`, `HOSPITAL DE LA CARIDAD`, `PLAZA DE TOROS`, `PALACIO EPISCOPAL`); diàlegs i HUD, en català.

## Entorn, il·luminació i reutilització

- **Estàndard visual:** `caos_casco.tscn` té HDRI de capvespre, ACES, SSAO/SSIL, glow contingut, boira horitzontal i volumètrica, `PostProcess`, `ProbeCasco` (100×20×96), `DecalPass`, `HeroDressing`, `AmbientLife` (pols, insectes, foc, vent i brunzit), `AdvancedLighting` (tres feixos i dos focus amb projector `street`) i `SkyWeather`. Els interiors `caos_caridad.tscn` i `caos_coso.tscn` tenen HDRI de nit, `PostProcess`, `ReflectionProbe` propi, decals, dressing, ambient, `AdvancedLighting` (tres feixos + focus amb projector) i llums càlides; l'arena d'El Coso és oberta al cel de nit.
- **Cap GLB ni textura externa nova:** tot surt dels kits existents (`RasoAssets`, `CampAssets`, `MansionAssets.spawn_church`, `MansionAssets.spawn_hospital`, `MansionAssets.spawn_platja`) i de `PbrMaterialLibrary`/`RasoMaterialLibrary`. S'han creat helpers procedurals PBR per a l'arquitectura clàssica i s'ha reutilitzat `caos_arrabal_builder.gd` com a base.
- **Sistemes reutilitzats:** `SceneTransitions`, `MapScreen`, `ZoneRegistry`, `ZonePalette`, `SkyWeather`, `AmbientLife`, `DecalPass`, `HeroDressing`, `AdvancedLighting`, `AmbientDirector`, `LoadingScreen`, `DialogueManager`, `ShopManager`, `NpcPersistence`, `CharacterStyleLibrary`, `ClothingLibrary`, `CampFire`, `StaticBatcher`, `ZfightGuard`.

## Proves i auditories

- `fib/tests/test_caos_casco.gd` — suite nova de 5 proves: fitxers i estàndard visual de les tres escenes, transitions/portals i obertura del portal d'El Arrabal, mapes/paletes/configs d'ambient i clima, diàlegs/venedor/perfils/efecte `faction_relation` (incloent el marcatge de `troba_nova_font_esclaus`), i construcció real de les tres escenes amb les zones, portes, triggers i NPCs esperats.
- Auditories afegides a `audit_overlaps_all`, `audit_light_signs_all`, `audit_curtains_posters_all` i `audit_zfight`:
  - `audit_overlaps_all` (filtre `caos_`): Casco Viejo **0** encavalcaments; Hospital de la Caridad **0**; El Coso només les 20 marques de flama dins la mateixa torxa (fals positiu d'element aeri animat).
  - `audit_light_signs_all`: 0 encavalcaments llum-rètol a les tres escenes.
  - `audit_curtains_posters_all`: 0 conflictes a les tres escenes.
  - `audit_zfight`: la geometria de codi nova s'ha anat polint (arcs, frontons, graons, rosasses i separació de volums); queden conflictes residuals de baixa entitat per unions de trams circulars i interiors de GLB reutilitzats (portes, canelobres, altar, cases `RB_HouseBlock2F` i runa), pendents de la passada general d'auditoria de z-fighting.

## Pendents

- **VoxelGI cuit:** `caos_caridad` i `caos_coso` ja tenen les dades cuites a `assets/lighting/voxel_gi/` i són a `AdvancedLighting.GI_CONFIG` (Fet el 2026-12-24 amb `tools/bake_voxel_gi.gd`).
- El pas a l'Ensanche ja és obert ([[El Ensanche i l'Embaixada (Ciudad Caos)]]); la Casa de Canvi, l'Embaixada de la CdE i La Estación corresponen a les fases 3–5 del [[Pla de Ciudad Caos]] i del [[TO DO]].
- Les missions secundàries pròpies del Casc (encàrrecs de caritat, sabotatges de Terra Lliure, veus doblades) queden a la Fase 5.
