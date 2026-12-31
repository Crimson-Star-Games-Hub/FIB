---
tags: [guia, arquitectura, ubicacions]
---

# Afegir una ubicació nova

Cada lloc del joc té **una fitxa**: `fib/scripts/locations/<id>.gd`. És l'únic lloc on s'escriuen les seves dades (escena, títols, so, plànol, arribades, portals, paleta, llum i decoració). Les taules que abans estaven repartides per una desena de scripts ara surten de `location_registry.gd`.

## Passos

1. **Escena** `scenes/<id>.tscn`. Copia'n una de semblant. L'script de l'arrel és `scripts/location_scene.gd`; no cal fer-ne un de propi si el lloc no té lògica especial.
2. **Món** `scripts/<id>_world.gd`, com sempre. Si és un districte exterior, hereta de `scripts/district_world.gd`: ja porta els llums de nit i els límits.
3. **Fitxa** `scripts/locations/<id>.gd`. Copia'n una de semblant i omple'n els camps. Què vol dir cada camp és a `location_def.gd`.
4. **Registre:** afegeix la línia `preload` a `LOCATION_SCRIPTS` de `location_registry.gd`.
5. **Porta** des del lloc d'on s'hi va: `scene_path = SceneTransitionsScript.scene_path("<id>")` i `arrival_id = &"<id>_from_<origen>"`.
6. **Tests:** `test_locations.gd` ja comprova que la fitxa sigui completa i que les portes i els portals estiguin ben enllaçats. Afegeix-hi la suite pròpia del lloc.

## So i plànol

- **`ambience`:** llit de fons: `interior`, `exterior`, `city`, `factory` o `bunker`.
- **`soundscape`:** sons situats del lloc (`loops`, `calls`, `chimes` i `quiet`). El format és a `scripts/zone_audio.gd` i un exemple complet a `caos_casco.gd`. Les claus dels sons són a `AmbienceSoundLibrary`.
- **`map.blocks`:** edificis on no s'entra, com a `[x0, x1, z0, z1]`. Surten ratllats i no compten com a zona.
- **`reach`** en una sala: metres des d'on es descobreix un edifici tancat.

## Qui declara què

- **Arribada:** la declara el lloc **on s'arriba**. Per tant, una porta d'anada i tornada són dues arribades, una a cada fitxa.
- **Portal** (la fletxa del mapa i la guia del HUD): el declara el lloc nou, que és el costat `b`.
- **`default_arrival`:** on apareix el jugador si s'obre l'escena directament des de l'editor.
- **`keep_height`:** en una arribada, evita que el jugador es baixi al terreny (per exemple, un balcó).

## Escenes amb lògica pròpia

Hereten de `location_scene.gd` i omplen `_before_arrival()` o `_after_arrival(arrival_id, arrived)` en lloc de reescriure `_ready()`. Exemples: `raso_scene.gd` (ajust al terreny), `motel_scene.gd` (missió) i `game_scene.gd` (despertar).

## Què queda fora de la fitxa

- Els **destins dels mapes provincial i global**, les províncies i les rutes: `provincial_map_data.gd`. La fitxa només hi diu a quin destí pertany (`provincial`).
- Les **cases de veïns** d'El Raso: `house_registry.gd`. Totes comparteixen la fitxa `casa_raso`.
- Els **NPCs**: cada lloc té el seu `*_spawner.gd`, que declara les fitxes de la seva gent. Vegeu [[Afegir un NPC nou]].
