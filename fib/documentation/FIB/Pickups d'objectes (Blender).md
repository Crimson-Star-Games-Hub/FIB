---
tags: [art, assets, blender, pickups, item_pickup]
---

# Pickups d'objectes (Blender)

Kit de **17 models GLB** a `assets/models/item_pickups/` per als objectes solts
del món (`ItemPickup`): ampolles, licors, menjar de luxe, brossa de la ciutat,
papers, monedes, drap, pila, tassa trencada i el paquet genèric de reserva.
Substitueixen els constructors procedurals amb `BoxMesh`/`CylinderMesh`/
`SphereMesh` que hi havia a `scripts/item_pickup.gd`.

Els models es generen amb Blender amb el guió procedimental
`assets/models/item_pickups_source/build_pickup_assets.py` (carpeta font
ignorada per Godot); reutilitza `mansion_builder_lib.py` (bisells, torsions,
màscares de vèrtex, AO cuita, normals ponderades i exportació GLB). Convenció:
Blender Z amunt, X a la dreta i front a −Y (= Godot +Z); cada asset té l'origen
a la base en la seva postura de repòs al món.

## Catàleg

| GLB | Tris | Mida | Ús i detall |
| --- | --- | --- | --- |
| `PK_WineBottle.glb` | 2.540 | 97 KB | Vi blanc i negre: ampolla de 750 ml amb etiqueta, medalló, foil i suro |
| `PK_BeerBottle.glb` | 1.460 | 57 KB | Cervesa: ampolla amb etiqueta, xapa corona i coll |
| `PK_ChampagneBottle.glb` | 2.948 | 120 KB | Champagne: ampolla ampla amb foil llarg, muselet, suro i etiqueta |
| `PK_LiquorBottle.glb` | 1.756 | 73 KB | Cognac, whiskey i vodka: ampolla quadrada amb líquid interior, etiquetes i tap |
| `PK_CaviarTin.glb` | 4.576 | 162 KB | Caviar: llauna oberta amb anella daurada, perles de caviar i tapa recolzada |
| `PK_MeatPlate.glb` | 2.404 | 92 KB | Filets: plat amb dos filets a la graella, marques, fulles i tomàquet cherry |
| `PK_ChocolateBox.glb` | 2.856 | 122 KB | Xocolates: caixa oberta amb safata, dotze bombons, tapa recolzada i llaç |
| `PK_EmptyBottle.glb` | 960 | 39 KB | Ampolla buida tombada, etiqueta humida i coll brut |
| `PK_CrushedCan.glb` | 1.584 | 64 KB | Llauna esclafada, amb plecs, anells i rovell |
| `PK_WetPaper.glb` | 2.272 | 87 KB | Diaris xops i pamflet: tres fulls arrugats amb titulars i taca d'humitat |
| `PK_ContractNote.glb` | 2.724 | 105 KB | Contracte GA 01502: full arrugat amb cantonada estripada, tinta, taques i segell de cera |
| `PK_PaperNote.glb` | 1.980 | 77 KB | Paper amb contrasenya: full ordenat, text mecanografiat i segell |
| `PK_CoinPile.glb` | 3.472 | 149 KB | Vaines: pila de monedes amb relleu i tres monedes escampades |
| `PK_DirtyRag.glb` | 1.236 | 45 KB | Drap greixós amb plecs i taques doblegat a terra |
| `PK_DeadBattery.glb` | 1.928 | 71 KB | Pila esgotada amb terminal, anell, etiqueta i rovell |
| `PK_BrokenCup.glb` | 1.124 | 51 KB | Tassa de ceràmica trencada, tombada amb nansa, esquerda i fragment a part |
| `PK_GenericParcel.glb` | 1.008 | 47 KB | Paquet genèric embolicat amb corda i etiqueta (reserva per a objectes nous) |

## Materials per rol i paletes

Els GLB porten materials de rol (`MAT_PickupGlass`, `MAT_PickupLiquid`,
`MAT_PickupLabel`, `MAT_PickupFoil`, `MAT_PickupCork`, `MAT_PickupBody`,
`MAT_PickupAccent`, `MAT_PickupDark`, `MAT_PickupFood`, `MAT_PickupPaper`,
`MAT_PickupInk`, `MAT_PickupStain`, `MAT_PickupSeal`, `MAT_PickupGold`,
`MAT_PickupRust`). `scripts/item_pickup_visuals.gd` (`ItemPickupVisuals`) tria
l'asset segons l'`item_id`, aplica la paleta PBR de cada objecte amb
`MaterialFactory` (color, metall, rugositat, transparència i refracció per
al vidre) i engega els materials per superfície; els materials es comparteixen
entre pickups del mateix tipus. Així la mateixa ampolla de vi serveix per al
blanc i el negre, i la de licor per a cognac, whiskey i vodka.

## Integració

- **`scripts/item_pickup_assets.gd`:** registre `MODELS` àlies → GLB i
  `make()` / `path_for()` / `has_asset()`; instancia el GLB a l'origen.
- **`scripts/item_pickup_visuals.gd`:** mapa `ITEM_ASSETS` d'`item_id` a asset,
  paletes `palette_for()` (rols per defecte + colors propis), `build()` i
  `apply_palette()`. Els objectes desconeguts cauen a `PK_GenericParcel`.
- **`scripts/item_pickup.gd`:** ja no té cap constructor de malles; delega els
  objectes a `ItemPickupVisuals.build()` i només conserva les branques d'armes:
  porra i pistola de plom amb `WeaponModelLibrary`, Quitapenas amb
  `Quitapenas.build_model()` (des del 2026-12-30, el model `HE_Quitapenas`) i **barra de ferro** amb el crowbar HERO
  `HE_BarraFerro` (`HeroExtraAssets.make("iron_bar")`, model `BarraFerroModel`).
- **Barra de ferro (`HE_BarraFerro.glb`):** és el mateix model HERO que el
  viewmodel, regenerat com a crowbar tradicional (barra hexagonal vermella
  desgastada, cisell pla, coll de cigne i urpa forcada). L'antic tub del PSX
  (`pipe_1_short.glb`) només queda com a reserva del viewmodel; el pickup de
  l'hospital ja no el fa servir.

## Proves

`tests/test_pickup_assets.gd` comprova el registre dels 17 GLB, que tots els
materials siguin `MAT_Pickup*`, que les paletes cobreixin tots els rols de cada
objecte, que els pickups construeixin el `PickupModel` de Blender sense cap
constructor procedural, la transparència del vidre del vi negre i que la barra
de ferro faci servir el crowbar HERO. `tests/test_weapon_models.gd` valida la
forma del crowbar i el pickup; `test_notes_and_dogs.gd`,
`test_clavegueram_exploracio.gd`, `test_raso.gd` i `test_vaines_drops.gd` s'han
adaptat als models de Blender.
