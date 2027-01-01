---
tags: [art, assets, blender, pickups, item_pickup]
---

# Pickups d'objectes (Blender)

Kit de **44 models GLB** a `assets/models/item_pickups/` per als objectes solts
del món (`ItemPickup`). Des del 2026-12-30 cada objecte de l'inventari té el seu
propi model i cap no es fa amb caixes i cilindres per codi. Obra pròpia del
projecte.

Es generen amb `assets/models/furniture_source/build_furniture.py`, com els
mobles, i tenen l'origen a la base, en la postura de repòs:

```
blender --background --python build_furniture.py -- PK_Cognac PK_Cheese
```

| Font | Models |
| --- | --- |
| `furn_pickups.py` | Begudes (vi negre i blanc, cervesa, champagne, cognac, whisky, vodka, ampolla buida) i menjar (caviar, filets, bombons, formatge, verdures, ous, lletera, ració) |
| `furn_pickups_gear.py` | Medicina (bena, farmaciola, remei), munició i pólvora, bateries, nucli de sentinella, ferralla, cargols, cuir, guix i estris |
| `furn_pickups_papers.py` | Papers, llibre de registre, contracte, monedes, ràdio, crucifix, roba plegada i paquet genèric |
| `furn_pickups_locks.py` | Estoig de ganzúes i claus del Motel (3 i 6) |
| `furn_pickups_motor.py` | Llauna de combustible i corretja de motor |

Van de 900 a 21.000 triangles; els més pesants són el crucifix, els cargols i les
verdures.

## Etiquetes i papers impresos

Les etiquetes, els diaris i els documents surten d'un sol full,
`assets/materials/furniture/item_prints_color.jpg` (2048×1024), que pinta
`tools/paint_item_prints.gd` amb les fonts del sistema:

```
godot --path . --resolution 320x200 --script res://tools/paint_item_prints.gd
```

## Integració

- **Materials:** els mateixos `MAT_Fn*` dels mobles (`FurnitureMaterialLibrary`). Ja no hi ha paletes per objecte.
- **`scripts/item_pickup_assets.gd`:** registre `MODELS` àlies → GLB.
- **`scripts/item_pickup_visuals.gd`:** `ITEM_ASSETS` diu quin model porta cada `item_id`. Qualsevol peça de `ClothingLibrary` surt com a roba plegada i un objecte desconegut, com a `PK_GenericParcel`.
- **Àlies `paper_note`:** ara és el llibre de registre de La Estación (`PK_Ledger`); la nota amb la contrasenya és `password_note` (`PK_PaperNote`).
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

`tests/test_pickup_assets.gd` comprova que cada objecte de l'inventari tingui un
model propi, que els materials siguin de la biblioteca, que cap peça no tingui
cares coplanars, que no passin de 21.000 triangles i que reposin a terra.
`tests/test_weapon_models.gd` valida el crowbar i el seu pickup.
