---
tags: [disseny, ciudad_caos, ensanche, scene, assets, fase3]
---

# El Ensanche (Ciudad Caos)

Tercer districte jugable de [[Pla de Ciudad Caos]] (**Fase 3**, 2026-12-24). És el barri de la reconstrucció fallida: grans avingudes i places de formigó fred, bloques inacabats, una grua morta i l'obra aturada del monument de la plaça. Al nord hi ha l'**antic casino**, cremat i mig ensorrat, amb els pisos a la vista. A llevant, la **Casa de Canvi dels Barons** i la **torre de la Salma**. El Tecnat no hi té cap delegació: és aïllacionista. La Salma hi aixeca la torre pel seu compte per poder-hi parlar; ningú no l'hi ha enviat.

> **Retirada de l'Embaixada (2027-01-01):** la Confederació ja no té seu a Ciudad Caos. L'Embajadora Clara és ara la **Delegada Clara**, a l'Assemblea de Zaragoza, amb la botiga, l'aliança i els dos guàrdies. L'escena `caos_embajada` ja no existeix; una partida desada a dins s'obre a El Ensanche (`RETIRED_SCENES` a `save_game.gd`).

> **Ciudad Caos 2.0, fase 1 (2026-12-30):** volums grisos de `caos_ensanche_blocks.gd`: avinguda, blocs populars, torre de formigó, tramvia i La Colonia, amb entrada lliure des del Paseo del Casino. Només queda una obra sense acabar.
>
> **Fase 2 (2026-12-30):** el districte ja té finestres, colors i materials definitius. Vegeu «Acabats 2.0».

- **Escena:** `scenes/caos_ensanche.tscn` (exterior, sense interior propi).
- **Mapa local:** `caos_ensanche` (X −44..44, Z −44..44; terreny visible X ±60, Z −68..60).
- **Títols emergents:** `EL ENSANCHE` (targeta: «Ciudad Caos · El Ensanche»).
- **Paleta:** `caos_ensanche` (formigó fred, acer i accent daurat) a `ZonePalette` (àlies `ensanche`).
- **Clima:** `SkyWeather` a l'exterior amb `climate_enabled = true`, `auto_weather = true`, `weather_zone = "ensanche"` i bassals propis a `PUDDLE_ZONE_SITES["ensanche"]`; hi passa el `DroneFlyby` ambiental.

## Accés i passos

- **El Casco Viejo i La Estación** es travessen **caminant, sense pantalla de càrrega**, per un passadís cobert a cada banda: a ponent (X −54,8, Z 0) i al sud (Z 53,4). Vegeu «Passos i vores» a [[Mecàniques del joc]].
- Si l'altre districte encara no és a punt en creuar, es fa el canvi de sempre, amb pantalla de càrrega.

## Plànol d'El Ensanche

El jugador apareix al portal de ponent a `(−37,5, 0,2, 0,0)` mirant a l'est.

| Zona del mapa | X | Z | Contingut |
| --- | --- | --- | --- |
| Portal del Ensanche | −44..−38 | −8,8..8,8 | Arc `ENSANCHE`, llums i trigger cap al Casco |
| Avenida de la Reconstrucción | −38..−18 | −8,8..8,8 | Avinguda ampla de formigó amb fanals |
| Plaza de la Reconstrucción | −19..25 | −20,6..20 | Plaça amb el monument inacabat, grua torre, bastida, generador i tanques |
| Paseo del Casino | −11,5..15,2 | −28..−16 | Passeig cap a l'antic casino |
| Antiguo Casino | −14..14 | −42..−28 | Façana Art Déco amb dos forats grossos i la runa al peu; no s'hi entra |
| Casa de Cambio | 22,8..35,7 | −1,7..11,7 | Finestra enreixada, taulell i rebedor dels Barons de Jerez |
| Calle del Taller | 22,8..41 | −35,2..−9,6 | Accés a la torre de la Salma |
| Torre de la Salma | 24,4..35,6 | −33,6..−22,4 | Torre mig construïda, antena, ràdio i generador |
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

- `scripts/caos_ensanche_builder.gd` — hereta de `caos_casco_builder.gd`: hi afegeix formigó fred, acer i els carregadors de props `mansion()` i `brutalist()` (generador, barreres, ràdio...).
- `scripts/caos_ensanche_terrain.gd` — reutilitza `caos_district_terrain.gd`: formigó fred a avingudes, plaça, passeig i esplanada est; terra i grava a la resta.
- `scripts/caos_ensanche_plaza.gd` — Plaza de la Reconstrucción: monument inacabat amb formigó i ferros, bastida de tubs, grua torre aturada amb balisa vermella, generador i focus d'obra, tanques, caixes, runa, contenidor, cotxe sinistrat i fanals.
- **Antic casino:** és l'edifici `CasinoEnRuines` de `caos_ensanche_blocks.gd`; l'aspecte és a `caos_ensanche_looks.gd` i els forats, a `caos_ruina.gd`.
- `scripts/caos_ensanche_barrios.gd` — Casa de Canvi (façana de pedra, finestra amb reixa, taulell de fusta i llautó, caixa forta i prestatgeries a dins) i la torre de la Salma (torre de formigó amb estructura oberta, antena de 10 m amb plats, balisa vermella, porta metàl·lica cegada, generador, taula amb `BK_RadioUnit` i llums fredes; rètol pintat a mà `TALLER`) més fanals, vehicles, marquesina de bus, bancs, brossa, tendes i barreres.
- `scripts/caos_ensanche_blocks.gd` — mides de cada edifici, torre de formigó, La Colonia, carrer, tramvia i skyline.
- `scripts/location_scene.gd`, `caos_ensanche_world.gd` i `caos_ensanche_spawner.gd` — directora, orquestrador (terreny, passos, plaça, barris, blocs, ferides i llums nocturns) i població.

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

## Ruïna

Els edificis tenen **ferides**: forats amb els pisos, els envans i els ferros a la vista, i la runa al peu. Aquí n'hi ha a la Gran Via, a la plaça, als blocs de llevant, als blocs populars i, sobretot, a l'antic casino.

- **On i com de grosses:** taula `FERIDES` de `caos_ruina.gd`. Una fila per forat.
- **Com es fan:** `caos_ferida.gd` posa el que hi ha al darrere i `caos_facade_ferida.gdshader` deixa de dibuixar la façana dins del forat.
- **Runa, brossa, herba i cotxes cremats pel carrer:** `caos_desgast.gd`, amb les quantitats a `ciutat_desgast_dades.gd`.
- **Vidres trencats, sutge i guix caigut a tot arreu:** constant `ESTAT` de `caos_ruina.gd`. La Colonia es manté neta.

## NPCs, diàlegs, botigues i objectius d'origen

| NPC | On | Model | Diàleg | Botiga / funció |
| --- | --- | --- | --- | --- |
| **El Cambista** | Casa de Canvi (`24,5, 5,0`) | `ensanche_cambista` | `ensanche_cambista` | Botiga `barones`; compte amb saldo per trams (100 i 250 Vaines, un cop cadascun → +10 relació amb els Barons, sostre 50). També paga en efectiu el Contracte GA, però és un contracte de la Guàrdia Atlàntica: no dona relació amb els Barons |
| **Ingeniera Salma** | Torre de la Salma (`30,0, −19,6`) | `ensanche_tecnico` | `ensanche_tecnico` | Sense facció. Botiga `salma` (el seu taller); amb dos nuclis de sentinella munta la `radio_alt_rang` i prova de contactar amb el Tecnat |
| **El Capataz** | Plaza de la Reconstrucción | `ensanche_obrero` | `ensanche_obrero` | Obrer de l'obra aturada; conversa ambiental |

- **Origen diplomàtic:** ja no es resol aquí, sinó a l'Assemblea de Zaragoza. El Cambista diu on és.
- **Objectiu d'origen científic (`origen_cientific`):** objecte `radio_alt_rang` («Ràdio d'alt rang», pes 1,2, valor 220, icona de bateria reutilitzada) a `ItemDB`. **No es regala ni es ven:** la Salma la munta quan li portes dos `nucli_sentinella` (missió *Ulls de sentinella*: Hierros del Mar o l'Almacén de l'Estació). La pista per trobar-la és a El Raso (opció de diàleg del veïnat: «Saps de cap ràdio que arribi lluny?»). Amb la ràdio muntada, la Salma pot provar el contacte amb el Tecnat: la veu respon i envia a Granada a preguntar per la registradora del Consell (vegeu *TO DO*). En tenir la ràdio a l'inventari es completa `troba_radio`.
- **Objectiu d'origen mercader:** els Barons de Jerez compten com a facció secundària amb la Casa de Canvi. La relació hi puja amb el compte (dipòsits únics, sostre 50: obrir-lo i fer-lo gros) i amb l'origen mercader; ja no hi ha donatiu diari. El Contracte GA no hi compta: és un contracte de la **Guàrdia Atlàntica** (d'aquí les sigles) que la Casa de Canvi només paga en efectiu anònim; la seva branca de missions és pendent (vegeu *TO DO*).
- **Botigues a `ShopManager`:** `barones` (licors, tabac, pólvora, munició, reparació i cuir) i `tecnat` (ràdio d'alt rang, bateries, reparació, cargols i plàstic).
- **Perfils i models:** `ensanche_cambista`, `ensanche_tecnico` i `ensanche_obrero`, amb persistència de mort `ensanche_*`.

## Entorn, il·luminació i reutilització

- **Estàndard visual:** `caos_ensanche.tscn` té HDRI de capvespre, ACES, SSAO/SSIL, glow contingut, boira horitzontal i volumètrica, `PostProcess`, `ProbeEnsanche` (104×22×104), `DecalPass`, `HeroDressing`, `AmbientLife` (pols d'obra, insectes, vent, brunzit), `AdvancedLighting` (tres feixos i dos focus amb projector, un `street` i un `deco`), `SkyWeather` amb clima `ensanche` i `DroneFlyby`.
- **Cap GLB propi:** l'Ensanche reutilitza `RasoAssets`, `CampAssets`, `BrutalistAssets.spawn_bunker` (`generator`, `barrier`, `radio`) i `MansionAssets.spawn_platja` (`scav_tent`), amb materials PBR de `PbrMaterialLibrary`/`RasoMaterialLibrary` i geometria procedural amb `MeshFactory`.
- **Sistemes reutilitzats:** `SceneTransitions`, `MapScreen`, `ZoneRegistry`, `ZonePalette`, `SkyWeather`, `AmbientLife`, `DecalPass`, `HeroDressing`, `AdvancedLighting`, `AmbientDirector`, `LoadingScreen`, `DialogueManager` (efecte `faction_relation` i `item`), `ShopManager`, `QuestManager`/`QuestTrigger`, `ItemDB`, `NpcPersistence`, `CharacterStyleLibrary`, `ClothingLibrary`, `CampFire` i `StaticBatcher`.

## Proves

- `test_caos_ensanche.gd` — fitxers, mapa, paleta, diàlegs, botigues, objecte `radio_alt_rang` i construcció de l'escena.
- `test_caos_facanes.gd`, `test_caos_volums.gd` i `test_caos_perimetre.gd` — acabats i rètols, recorregut a peu, i que no hi hagi cap mur invisible ni cap forat per sortir.
- El 2027-01-01, `audit_zfight`, `audit_light_signs_all`, `audit_curtains_posters_all` i `audit_floating_all` donen 0. `audit_overlaps_all` avisa de mobles dins de les ferides: són falsos positius, perquè la caixa de la runa els envolta.

## Pendents

- La Casa de Canvi té taulell exterior i rebedor tancat; un interior gran és opcional. Vegeu [[Pla de Ciudad Caos]] i [[TO DO]].
- El terreny és pla, com als altres tres districtes de Ciudad Caos.
