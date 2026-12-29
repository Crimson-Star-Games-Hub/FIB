---
tags: [disseny, fabriques, poligon]
---

# Disseny de les fàbriques bessones

Plànol i decisions dels interiors de les **tres naus del polígon industrial de El Raso**. Les tres comparteixen la mateixa planta i només canvien la producció i la decoració temàtica. Pertanyen al món de [[Mecàniques del joc]] i l'origen exterior és a `fib/scripts/raso_world.gd`.

## Escenes i fitxers

| Fàbrica | Escena | Tema |
| --- | --- | --- |
| Conserves del Mar | `scenes/fabrica_conserves.tscn` | `conserves` |
| Hierros del Mar | `scenes/fabrica_hierros.tscn` | `hierros` |
| Textiles Ruiz | `scenes/fabrica_textiles.tscn` | `textiles` |

- `scripts/location_scene.gd` — director comú: estat de joc i arribada de `SceneTransitions`.
- `scripts/factory_world.gd` — orquestrador prim: portes, llum ambient i parpelleig.
- `scripts/factory_layout.gd` — mides, particions i dades dels tres temes.
- `scripts/factory_builder.gd` — paleta PBR, rètols de placa d'acer (`sign_plate`), franges de perill, runa i tolls.
- `scripts/factory_shell.gd` — arquitectura Brutalista/Racionalista (murs, coberta, finestres altes, sostres tècnics, persiana, detalls i rètols).
- `scripts/factory_wear.gd` — desgast i brutícia (pintura escrostonada, regalims, floridura, esquerdes, oli, gel, sutge, tints i retalls) amb decals PBR sense col·lisió.
- `scripts/factory_assets.gd` i `scripts/factory_material_library.gd` — carregador `FactoryAssets` dels 48 GLB de Blender (`assets/models/factories_brutalist/`, vegeu [[Assets Brutalistes de les Fàbriques Bessones]]) i biblioteca de materials.
- `scripts/factory_common_props.gd` — oficina, vestidor, moll de càrrega i nau comuna amb assets de Blender.
- `scripts/factory_theme_conserves.gd`, `factory_theme_hierros.gd`, `factory_theme_textiles.gd` — producció de cada nau amb assets de Blender.

## Planta compartida

Empremta X −15..+15, Z −10..+10. Alçada interior 10. L'entrada és a la cantonada nord-oest, igual que la porta de la façana exterior.

| Zona | X | Z |
| --- | --- | --- |
| Oficina d'entrada | −14,75..−9,0 | −9,75..−5,0 |
| Vestidor | −9,0..−4,0 | −9,75..−5,0 |
| Moll de càrrega | −4,0..+4,0 | −9,75..−5,0 |
| Sala tècnica (tema) | +4,0..+14,75 | −9,75..−5,0 |
| Nau de producció | −14,75..+14,75 | −5,0..+9,75 |

- **Entrada:** porta doble a `X = −11,5`, obertura de 2×2,8. El jugador apareix a dins de l'oficina i mira cap a la nau.
- **Moll:** obertura de 8×6 a la façana nord, tancada per dins amb una persiana metàl·lica rovellada. Connecta directament amb la nau.
- **Portes interiors:** oficina, vestidor i sala tècnica tenen obertures de 1,8×2,6 amb marc metàl·lic. No hi ha portes que es tanquin perquè el pas no quedi bloquejat.
- **Coberta:** dent de serra de cinc crugies amb claraboies de vidre, muntants, corretges, encavallades i tirants creuats. A Textiles Ruiz la crugia 4 té el forat i les bigues caigudes.

## Accessos

- Porta del carrer: `_build_factory_door()` de `raso_world.gd`, a `X = centre − 11,5`, Z ≈ 79,84.
- Arribada interior: `fabrica_conserves_from_raso`, `fabrica_hierros_from_raso`, `fabrica_textiles_from_raso`.
- Tornada: `raso_from_fabrica_conserves` (X −55,5), `raso_from_fabrica_hierros` (X −11,5) i `raso_from_fabrica_textiles` (X 32,5), a Z 76,3 i mirant cap al poble.
- Totes les arestes viuen a la taula única `scripts/scene_transitions.gd`.

## Producció

### Conserves del Mar

- Línia d'enllaunat de sis mòduls `FB_Conveyor` (el quart aturat `FB_ConveyorStalled`) amb safates de llaunes `FB_CanTray` i dues de bolcades `FB_CanTraySpilled`.
- Taules de neteja de peix `FB_FishTable` amb caixes `FB_FishCrate`, etiquetadora aturada `FB_LabelerStalled`, autoclau-retort `FB_Retort`, palets de caixes `FB_PalletCrates`, caixes obertes `FB_CrateOpenCans` i cartró xafat `FB_CardboardCollapsed`.
- Tres dipòsits de salmorra `FB_BrineTank` a la paret est amb canonades i barrils reutilitzats.
- Sala tècnica: **cambra freda** amb panells blancs i juntes d'acer, dues prestatgeries `FB_ColdShelf`, compressor `FB_Compressor`, porta aïllant `FB_ColdDoor`, caixa oberta, gel fi i humitat, i llum blava.

### Hierros del Mar

- **Forja** de totxo `FB_Forge` amb boca encesa, campana i xemeneia fins a la teulada, sutge i oli a terra.
- Enclusa `FB_Anvil` sobre soc, martell pilot `FB_PowerHammer`, premsa hidràulica aturada `FB_HydraulicPressStalled` i pont grua `FB_OverheadCrane` amb ganxo.
- Dues bancs de treball `FB_Workbench`, tres prestatgeries de barres `FB_BarRack`, feix de barres `FB_BarStack`, munt d'aram `FB_ScrapPile`, caixes obertes `FB_CrateOpenParts` i cartró xafat.
- Sala tècnica: **tall de ferro** amb serra aturada `FB_CutSawStalled`, prestatgeria escalada, mola `FB_Grinder`, caixa oberta i tanc de trempar `FB_QuenchTank`.

### Textiles Ruiz

- Telers de fusta `FB_Loom` amb ordit, pinta, lliç, pedals i rotllo de tela, i un teler aixafat `FB_LoomBroken`.
- Quatre taules de cosir `FB_SewingTable`, tres prestatgeries de bobines `FB_SpoolRack`, una de tombada `FB_SpoolRackTipped`, peces de tela penjades i carro de teles `FB_ClothTrolley`.
- Taula de doblar `FB_FoldingTable`, caixes obertes `FB_CrateOpenParts`, cartró xafat, munt d'aram, cistelles i retalls amb caixes reutilitzades.
- Sala tècnica: **tintoreria** amb cubetes `FB_DyeVatRed` i `FB_DyeVatBlue`, bassals, canonades, caixa oberta i barrils de tint.
- **Enderroc:** bigues caigudes, claraboia trencada, runa, ferralla i un teler aixafat sota el forat.

## Estil visual

- **Arquitectura Brutalista/Racionalista:** formigó vist amb juntes d'encofrat i forats de tirant, totxo, pilastres, finestres altes de fusteria d'acer, sòcol de pintura verda escrostonada, bigues i conductes exposats i rètols de placa d'acer.
- **Assets de Blender:** 38 models GLB (`assets/models/factories_brutalist/`) amb materials PBR de `FactoryMaterialLibrary` (que reutilitza `BrutalistMaterialLibrary` i `HeroMaterialLibrary`), validats amb 0 n-gons, 0 arestes no-manifold, 0 cares degenerades i volum positiu.
- Il·luminació fosca i industrial amb llums lineals de sostre, sis fanals penjats de les corretges (alguns intermitents), llum freda de les claraboies i llum específica per tema (blava, taronja o verda).
- ACES, SSAO/SSIL, boira horitzontal i volumètrica, glow contingut, SDFGI desactivat i vinyeta de `scenes/post_process.tscn`.
- La runa i les taques de líquid són decoratives; la runa grossa no té col·lisió perquè no tanqui el pas.

## Pendent

- **NPCs:** de moment no n'hi ha cap. Quan es dissenyin, caldrà un `factory_spawner.gd` (o un per nau) i afegir-lo al node de l'escena; també caldrà decidir si cada fàbrica té el seu encarregat o si comparteixen un diàleg genèric.
- **Botí:** tampoc no hi ha cofres ni objectes recollibles. Si se n'hi afegeixen, han de sortir de `ItemDB.loot_pool()` i tenir `persistent_id` propi per nau.
- **Mapa:** les tres definicions de `MapScreen` (`fabrica_conserves`, `fabrica_hierros` i `fabrica_textiles`) han de continuar coincidint amb les particions de `factory_layout.gd`.

## Enllaços

- [[Mecàniques del joc]]
- [[Changelog]]
- [[TO DO]]
