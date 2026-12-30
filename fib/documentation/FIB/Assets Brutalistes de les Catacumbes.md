---
tags: [art, assets, catacumbes, esglesia, blender]
---

# Assets Brutalistes de les Catacumbes

Models de les catacumbes de l'església d'El Raso. Des del 2026-12-30 són un cementiri subterrani antic, com el que hi hauria sota una església de poble: voltes de maó, arcs i pilastres de carreus, murs de calç que salta i nínxols excavats dins la paret. El kit de formigó vist anterior ja no es fa servir (el nom de la pàgina i de la carpeta es conserva pels enllaços).

## Rutes, llicència i organització

- **Llicència:** models i scripts, obra pròpia; textures PBR CC0 d'AmbientCG (`fib/assets/materials/ambientcg/`).
- **Models:** `fib/assets/models/catacumbes_brutalist/` — 5 sales i 22 objectes `CT_*.glb` (~8 MB).
- **Generadors:**
	- `raso_brutalist_source/pilot_catacumbes_inside.py` — les sales: `CT_Gallery`, `CT_CryptRoom`, `CT_OssuaryRoom`, `CT_MartyrsRoom` i `CT_StairRoom`. Cada sala és una malla.
	- `furniture_source/furn_crypt.py` — nínxols, sarcòfags, altar, reliquiari, cera, llàntia, urnes, reixes i runa.
	- `furniture_source/furn_bones.py` — calavera, ossos llargs, costelles, esquelet i piles d'ossos.
	- `catacumbes_brutalist_source/` guarda el `.blend` i l'script del kit antic; no els executis, sobreescriurien els models.
- **Carregador:** `CatacumbesAssets`. **Materials:** `CatacumbaMaterialLibrary` (`MAT_Crypt*`); els `MAT_Fn*` són de `FurnitureMaterialLibrary`.

## Convencions

- Front a −Y a Blender, +Z a Godot. Base a `Y = 0`; la llàntia penja de `Y = 0`.
- **Nínxols:** l'origen és al pla del mur i la caixa entra 0,42 m cap a dins, pel forat que ja té la sala. Si es mou un nínxol a `CatacumbesProps.build_niches()` cal moure'n també el forat a `pilot_catacumbes_inside.py`.
- La calavera surt d'un camp de distàncies (volta, front, pòmuls, maxil·lar i conques) mostrejat des del centre, i es copia a cada pila.

## Catàleg

| Àlies | Mides (X × Y × Z, m) | Ús |
| --- | --- | --- |
| `loculus` | 1,10 × 0,81 × 0,48 | Nínxol obert amb marc de pedra |
| `loculus_broken` | 1,10 × 0,81 × 0,48 | Làpida trencada, os i runa a dins |
| `loculus_sealed` | 1,10 × 0,81 × 0,10 | Tancat amb la làpida de marbre |
| `bone_stack` | 0,69 × 0,54 × 0,40 | Ossos endreçats i quatre calaveres |
| `ossuary_pile` | 1,61 × 0,84 × 1,25 | Pila d'ossos i calaveres de l'osari |
| `bone_scatter` | 0,78 × 0,24 × 0,71 | Ossos escampats |
| `sarcophagus` | 2,52 × 0,99 × 1,22 | Sarcòfag amb estrígils i medalló |
| `sarcophagus_open` | 2,75 × 1,00 × 1,84 | Tapa correguda i esquelet a dins |
| `sarcophagus_worn` | 2,85 × 1,00 × 1,35 | Tapa partida |
| `altar_reliquary` | 2,96 × 1,25 × 1,46 | Altar amb columnetes i finestra de relíquies |
| `reliquary_box` | 0,56 × 0,37 × 0,38 | Reliquiari daurat amb vidres |
| `candle_cluster`, `candle_stubs` | 0,95 / 0,75 | Espelmes amb regalims i cera fosa |
| `oil_lamp` | 0,30 × 1,57 × 0,26 | Fanal d'oli amb cadena |
| `stone_bench` | 2,24 × 0,56 × 0,64 | Banc de pedra gastada |
| `plaque` | 1,18 × 0,72 × 0,07 | Placa de la Hermandad de Ánimas |
| `urn`, `urn_broken` | 0,42 / 0,93 | Urna gallonada, sencera i trencada |
| `grille`, `grille_bent` | 1,08 × 0,73 | Reixes forjades |
| `rubble`, `floor_chips` | 1,85 / 0,94 | Esfondrament i engrunes |

Tots porten el color de vèrtex `COLOR_0` amb desgast, brutícia i variació. El crucifix, els canelobres, els aplics i la vitrina de ciris són de l'església (`MansionAssets.spawn_church()`).

## Historial

- 2026-12-30: obra i objectes refets, sales noves i desgast amb decals.
- 2026-12-22: calaveres anatòmiques del kit de formigó.
- 2026-12-18: primer desgast (`CatacumbesWear`).
