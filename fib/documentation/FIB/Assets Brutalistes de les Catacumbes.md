---
tags: [art, assets, catacumbes, esglesia, blender, brutalisme]
---

# Assets Brutalistes de les Catacumbes

Kit **Brutalista/Racionalista** de les catacumbes de l'Església de El Raso, fet a **Blender** per substituir la pedra, la volta de canó i els ossos procedurals antics. Les catacumbes són un cementiri subterrani funcional i austere: formigó vist amb juntes d'encofrat i forats de tirant, sostres de cassetons amb bigues, galeries de nínxols modulars (loculi), sarcòfags i altars de formigó amb bronze d'església, ossos i espelmes. La segona passada (2026-12-18) hi afegeix desgast, humitats, cera consumida, ossos escampats i variants trencades. El **2026-12-22** s'han refet a Blender les **calaveres i els ossos llargs** (2026-12-22): `skull_parts()` construeix el neurocrani, l'os frontal, els arcs zigomàtics, el maxil·lar i la mandíbula en U amb branques i condils fusionats amb **Remesh Voxel** + Smooth, excava les conques oculars i l'obertura nasal piriforme amb booleans, fa una segona passada de Remesh Voxel i decima; les cavitats són **copes fosques còncaves tancades** (`MAT_CryptCavity`, no boles negres) i hi ha dues fileres de dents. `bone_parts()` fa servir un *loft* corbat amb diàfisi estreta i epífisis eixamplades i lobulades. No s'ha fet servir **Tripo3D**: tot és geometria procedural de Blender i no calia gastar crèdits; queda reservat a peces orgàniques més complexes només amb autorització explícita de l'usuari.

## Rutes, llicència i organització

- **Llicència:** els 20 models GLB i els scripts que els generen són obra pròpia del projecte; les textures PBR són CC0 d'AmbientCG (`fib/assets/materials/ambientcg/`).
- **Models finals (GLB + `.import`):** `fib/assets/models/catacumbes_brutalist/` — 20 fitxers `CT_*.glb`.
- **Font Blender i script (amb `.gdignore`):** `fib/assets/models/catacumbes_brutalist_source/` — `catacumbes_brutalist_source.blend` i `build_catacumbes_assets.py` (20 constructors, validació de malla i exportació). Reutilitza `mansion_builder_lib.py` (bisells dirigits, torns, barres, toros, màscares de vèrtex i exportació GLB) i `brutalist_asset_lib.py` (`cyl_between`, `rubble_parts`, etc.). Els constructors de variants comparteixen els auxiliars de calavera anatòmica (`skull_parts`, `_ct_remesh_decimate`, `_ct_cavity_cup`), os llarg (`bone_parts`) i espelma per no duplicar peces.
- **Carregador:** `fib/scripts/catacumbes_assets.gd` (`CatacumbesAssets.MODELS`, `path_for()` i `spawn()`).
- **Materials:** `fib/scripts/catacumbes_material_library.gd` (`CatacumbaMaterialLibrary`) amb quatre PBR propis (`MAT_CryptBone`, `MAT_CryptCavity`, `MAT_CryptWetConcrete`, `MAT_CryptMoss`) sobre `hero_pbr.gdshader` i les textures CC0; la resta de noms (`MAT_ConcreteRaw`, `MAT_ConcreteDark`, `MAT_ChurchStone`, `MAT_ChurchBronze`, `MAT_ChurchOak`, `MAT_ChurchWax`, `MAT_ChurchFlame`, `MAT_ChurchLampWarm`, `MAT_BlackPaint`, `MAT_Iron`, `MAT_Rust`, `MAT_GlassDirty`, `MAT_ColdLight`...) es resolen amb `BrutalistMaterialLibrary` i `HeroMaterialLibrary` sense duplicar recursos.
- **Arquitectura, props i desgast:** `fib/scripts/catacumbes_shell.gd` (`CatacumbesShell`), `fib/scripts/catacumbes_props.gd` (`CatacumbesProps`) i `fib/scripts/catacumbes_wear.gd` (`CatacumbesWear`, nou; materials de calç, floridura, rovell i cera a `CatacumbesShell`); `fib/scripts/catacumbes_world.gd` queda com a orquestrador prim amb la porta `PortaSortidaEsglesia`, el feix de llum de l'església i el parpelleig de llums.
- **Escena:** `fib/scenes/catacumbes.tscn` (entorn Brutalista amb ACES, SSAO/SSIL, boira i SDFGI desactivat).

## Convencions

- Escala real en metres; Blender Z amunt i **front a −Y → +Z a Godot**.
- Orígens: **base (`Y=0`)** per a peces de terra (sarcòfags, altar, ossos, urnes, runa, bancs); **pla de paret (`z local = 0`, front cap a +Z)** per als loculi, reixes i plaques; **sostre (`Y=0` cap avall)** per al llum d'oli penjat.
- Malla neta: només quads i triangles, 0 n-gons, 0 arestes no-manifold, 0 cares degenerades i volum signat positiu. Color de vèrtex `COLOR_0`: **R** desgast d'arestes, **G** brutícia, **B** variació de to.
- Validació Blender: **20/20** assets amb 0 n-gons, 0 arestes no-manifold, 0 cares degenerades i volum positiu.

## Catàleg (`CT_*`, 20 assets)

| Àlies | GLB | Mides aprox. (Godot X × Y × Z, m) | Ús |
| --- | --- | --- | --- |
| `loculus` | `CT_LoculusNiche` | 1,06 × 0,82 × 0,32 | Nínxol modular de formigó vist amb fons humit, lleixa de pedra, juntes i placa de bronze numerada |
| `loculus_broken` | `CT_LoculusBroken` | 1,14 × 0,84 × 0,31 | Variant trencada amb llinda desplomada, runa dins i os partit |
| `bone_stack` | `CT_BoneStack` | 0,70 × 0,54 × 0,53 | Pila d'ossos llargs, costelles i dues calaveres anatòmiques per posar dins els nínxols |
| `ossuary_pile` | `CT_OssuaryPile` | 1,87 × 0,95 × 1,32 | Munt d'osari amb capes de cranis anatòmics, feix d'ossos i calavera al capdamunt |
| `sarcophagus` | `CT_Sarcophagus` | 2,52 × 0,99 × 1,22 | Sarcòfag de formigó amb tapa esglaonada de pedra, creu i placa de bronze |
| `sarcophagus_open` | `CT_SarcophagusOpen` | 2,87 × 1,05 × 1,49 | Sarcòfag obert amb tapa desplacada, esquelet parcial i fragment trencat a terra |
| `sarcophagus_worn` | `CT_SarcophagusWorn` | 3,00 × 0,99 × 1,28 | **Variant desgastada:** tapa partida amb cantonada desplomada, placa de bronze caiguda, esquerdes, humitats i molsa |
| `altar_reliquary` | `CT_AltarReliquary` | 2,96 × 1,26 × 1,46 | Altar-reliquiari monolític amb reixa de bronze, reliquiari fosc, plaques i ciris frustrats |
| `reliquary_box` | `CT_ReliquaryBox` | 0,56 × 0,36 × 0,38 | Capsa de relíquies amb vidre brut, bronze, tapa a dues aigues i ossos diminuts |
| `candle_cluster` | `CT_CandleCluster` | 0,86 × 0,68 × 0,62 | Conjunt d'espelmes enceses i apagades amb prunes de cera i flames emissores |
| `candle_stubs` | `CT_CandleStubs` | 0,74 × 0,25 × 0,67 | **Cera consumida:** espelmes apagades de diverses alçades amb metxes, bases de cera fosa i dues espelmes caigudes |
| `bone_scatter` | `CT_BoneScatter` | 0,78 × 0,23 × 0,70 | **Ossos escampats:** dues calaveres anatòmiques girades, nou ossos llargs, costelles, escllets i estelles planes a terra |
| `oil_lamp` | `CT_OilLamp` | 0,40 × 1,57 × 0,40 | Llum d'oli penjat amb cadena, barret cònic, cos ambre i gàbia de sis barrots (origen a sostre) |
| `stone_bench` | `CT_StoneBench` | 2,24 × 0,56 × 0,64 | Banc de pedra i formigó amb travesser i peus massissos |
| `plaque` | `CT_FuneraryPlaque` | 1,18 × 0,72 × 0,10 | Placa funerària de pedra amb marc, creu i inscripció de bronze |
| `urn` | `CT_Urn` | 0,42 × 0,64 × 0,42 | Urna funerària de pedra amb cèrcols i tapa de bronze |
| `urn_broken` | `CT_UrnBroken` | 0,95 × 0,36 × 0,79 | **Urna trencada:** cos escapçat amb interior fosc, tapa tombada amb pom, fragments de pedra i de bronze i molsa |
| `grille` | `CT_IronGrille` | 1,08 × 0,75 × 0,10 | Reixa de ferro per als nínxols amb barrots, frontisses i pany |
| `grille_bent` | `CT_IronGrilleBent` | 1,07 × 0,76 × 0,11 | **Reixa deformada:** marc doblegat, barrots girades/mancants, barrot trencat dins el marc, frontissa i pany penjant |
| `rubble` | `CT_RubblePile` | 2,03 × 1,23 × 1,82 | Munt de runa de formigó amb llosa, bloc de pedra i ferrers |

## Arquitectura Brutalista/Racionalista

- **Galeria central i escala d'entrada:** murs de **formigó vist** amb juntes d'encofrat horitzontals, forats de tirant alterns, sòcol humit, pilastres encastades i obertures amb llinda. Sostres de **cassetons** amb bigues creuades, conductes galvanitzats, safates, canonades oxidades i reixes de ventilació. Graons de formigó, murets laterals, marc massís de la porta i placa de bronze a la llinda. El terra és una solera de formigó amb juntes de dilatació, canal de desguàs amb reixa metàl·lica, pegats humits, molsa i bassals.
- **Nínxols (loculi):** graella de nínxols modulars a les parets de la galeria, la cripta, l'osari i la cambra dels màrtirs, amb variants trencades, piles d'ossos a dins i reixes de ferro en alguns. Les obertures cap a les cambres laterals (Z 4..8) i cap als màrtirs (X −3..3) es mantenen.
- **Cripta dels capellans:** tres sarcòfags (el del mig obert i el tercer en la variant desgastada `CT_SarcophagusWorn` amb tapa partida i molsa), absis amb crucifix de bronze reutilitzat de l'església, dos conjunts d'espelmes, cera consumida (`CT_CandleStubs`), vitrina de ciris votius, plaques funeràries, urna sencera i urna trencada (`CT_UrnBroken`), dos ossos escampats (`CT_BoneScatter`) i runa. Il·luminació càlida d'espelmes amb parpelleig suau.
- **Osari:** quatre munts d'ossos als racons, altar-reliquiari amb capsa de relíquies, espelmes i cera consumida, nínxol trencat amb runa, urna trencada i dos ossos escampats.
- **Cambra dels màrtirs:** plataforma de formigó i altar-reliquiari central amb capsa de relíquies, crucifix presidint el fons, dos canelobres, quatre conjunts d'espelmes, dos conjunts de cera consumida, bancs de pedra, runa, urna trencada i dos ossos escampats; llum vermellosa sobre el reliquiari i llums de sala.
- **Nínxols:** a més de les variants senceres, trencades i amb ossos, alguns nínxols porten una reixa deformada (`CT_IronGrilleBent`) o un petit memorial de cera consumida (`CT_CandleStubs` a escala 0,52).
- **Desgast (`CatacumbesWear`, 2026-12-18):** decals i peces primes PBR sense col·lisió col·locats de manera determinista: regalims de calç i aigua que pengen de les lloses i bigues (també sobre els nínxols), floridura i humitat als sòcols, esquerdes fines a les parets, humitats als cassetons de la galeria, les cambres, els màrtirs i l'entrada, molsa i bassals a les vores del terra, engrunes de pedra, ferro i os, i cera fosa amb gotes sota tots els focus d'espelmes. Materials nous a `CatacumbesShell`: `_lime_mat`, `_mould_mat`, `_rust_wash_mat` i `_wax_mat` (via `MaterialFactory`).
- **Reutilització:** `MansionAssets.spawn_church()` per al crucifix, els canelobres, els aplics de paret i la vitrina de ciris de l'església; `WorldBuilder` per a primitives, col·lisions, llums i parpelleig; `MaterialFactory` per als materials de desgast; `StaticBatcher` per fusionar l'arquitectura i les malles hero opaques.
- **Mapa:** `MapScreen` conserva la definició `catacumbes` (X −13.5..13.5, Z −21..29) i les cinc zones (Escala de l'església, Galeria central, Cripta dels capellans, Osari, Cambra dels màrtirs).

## Rendiment revisat

- Kit de **20 GLB multi-superfície:** **50.414 triangles** i **85 superfícies** en total (mitjana 2.521 tris i 4,25 superfícies per asset); màxim per peça 10.300 tris (`CT_OssuaryPile`) i 7 superfícies (`CT_SarcophagusOpen`/`CT_SarcophagusWorn`).
- Calaveres i ossos refets (2026-12-22) dins el mateix pressupost: `CT_BoneStack` 3.356 tris (límit 3.600), `CT_OssuaryPile` 10.300 (límit 10.300), `CT_BoneScatter` 3.092, `CT_SarcophagusOpen` 3.052, `CT_ReliquaryBox` 2.074 i `CT_LoculusBroken` 1.164.
- Auditoria i pressupost automatitzats: `fib/tests/audit_kit_performance.gd` imprimeix el desglossament per asset i `fib/tests/test_kit_performance.gd` fixa els límits (≤ 56.000 tris i ≤ 90 superfícies al kit, ≤ 10.500 tris i ≤ 10 superfícies per peça). Valoració de Tripo3D: les peces orgàniques d'aquest kit (ossos, calaveres, cera) es resolen amb geometria procedural de Blender (Remesh Voxel + booleans + loft), per tant **no cal** gastar crèdits; queda reservat a peces orgàniques més complexes si l'usuari ho autoritza.

## Proves i auditoria

- `fib/tests/test_catacumbes_brutalist.gd` valida els 20 GLB, materials (inclòs `MAT_CryptCavity`), colors de vèrtex, escales i orígens de les variants, la reutilització de l'església, l'orquestrador Brutalista, `CatacumbesWear`, el muntatge de l'escena, l'escala que puja cap a la porta, la llosa sencera fins a la porta i el pas lliure per obertures a cripta, osari i cambra dels màrtirs.
- `fib/tests/test_esglesia.gd` comprova la porta, el prompt i l'arribada de les catacumbes amb l'arquitectura nova.
- `fib/tests/test_kit_performance.gd` i `fib/tests/audit_kit_performance.gd` (nous) validen i mesuren el pressupost de triangles i superfícies.
- `fib/tests/audit_floating_all.gd`: **0 malles flotants** a les 12 escenes.
- Validació Blender: **20/20** assets amb 0 n-gons, 0 arestes no-manifold, 0 cares degenerades i volum positiu.
- Suite completa: **654 proves · 654 correctes · 0 fallades** en acabar la sessió.
