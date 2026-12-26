# Kit de la casa ranchera i peces de casa reutilitzables (`ranch_austere/`)

28 models GLB (7,76 MB, 178.786 triangles) de geometria procedural pròpia fets amb **Blender 5.2.3** i els ajudants compartits del projecte (`mansion_builder_lib.py`, `brutalist_asset_lib.py` i `ranch_build_lib.py`). No fan servir cap model extern; els materials `MAT_*` es resolen a Godot amb `RanchMaterialLibrary` (PBR + `hero_pbr.gdshader`) i, per als materials compartits (fustes, rovell, acer, formigons...), amb `HeroMaterialLibrary` (textures CC0 d'AmbientCG ja presents al projecte).

## Generació

```bash
blender --background --factory-startup --python-expr "import sys; sys.path.insert(0, r'F:\FIB\fib\assets\models\ranch_austere_source'); import build_ranch_assets as B; B.run(True)"
godot --headless --path fib --import
```

Per regenerar només una peça, `B.run(True, only=['RA_RanchShack'])`.

Cada peça surt de `finish_ground()`: uneix les parts, recolza la base a Z=0, centra X/Y (excepte la casa rural, la xavola, el cobert, la parada, la porta del clos i el molí, que conserven l'origen de construcció per encaixar-los fàcilment), calcula les màscares de vèrtex (AO cuita inclosa) i exporta amb `export_yup=True`. El rodet `RA_PumpRotor` surt de `finish_at_origin()` perquè giri al voltant del cub central. Els fronts dels assets miren cap a −Y de Blender (que en Godot és +Z). La porta del clos té la fulla oberta cap a +Y de Blender (Godot −Z) perquè quedi girada cap al pati amb `yaw = 0`.

## Mòduls font i reutilització

- **`ranch_build_lib.py`** — primitives i exportació: fulles corbades (`curved_leaf`), fulles embolcallades esfèriques (`wrapped_leaf`), torns lobulats (`lathe_lobed`) i amb franges multipmaterial (`lathe_striped`), tubs corbs (`curved_tube`), malles de tela/xapa amb gruix (`cloth_grid`), projecció UV cilíndrica i `finish_ground`/`finish_at_origin`/`finish_centered`.
- **`ranch_house_parts.py`** — peces de casa reutilitzables: `add_house_door`, `add_house_window`, `add_house_chimney`, `add_house_roof`, `add_house_wall` (amb bandera `weathered` a porta, finestra i xemeneia per a cases velles). Munta `RA_RanchHouse` (la casa rural bonica, ara **reutilitzable** al kit) i exporta els cinc mòduls solts `RA_HouseWall`, `RA_HouseWindowShutter`, `RA_HouseDoor`, `RA_HouseRoof` i `RA_HouseChimney` per compondre altres cases.
- **`ranch_shack_builder.py`** — munta la **xavola post-apocalíptica** de Paco (`RA_RanchShack`) amb aquests mateixos constructors de porta, finestra i xemeneia en versió desgastada, xapa ondulada amb ones reals (`_corrugated_sheet`), taulons, maó, guix vell, una teulada de teules reaprofitada, lona, pneumàtic, antena, porxo i cobert lateral.
- **`build_ranch_assets.py`** — orquestra tots els constructors (cobert, parada, tanques, bassa, palla, molí, rodet, espantaocells, cultius i fruites) i el registre `BUILDERS`.

## Catàleg

| GLB | Triangles | Mida Godot (X × Y × Z, m) | Ús |
| --- | ---: | --- | --- |
| `RA_RanchShack` | 35.924 | 10,92 × 5,12 × 7,81 | **Xavola post-apocalíptica de Paco** (en joc): xapa ondulada, taulons, maó i guix vell, teules reaprofitades, lona, pneumàtic, xemeneia trencada, antena, porxo amb fanal, cobert lateral amb llenya/barril/caixa i eines |
| `RA_RanchHouse` | 25.464 | 11,95 × 5,57 × 10,47 | Casa rural bonica **reutilitzable** (no es munta a la xavola de Paco): porxo, teulada de teula real, xemeneia, porticons, reixes, fanal, banc i gerros |
| `RA_HouseWall` | 1.404 | 3,04 × 3,00 × 0,33 | Mòdul de paret de 3 m amb sòcol de pedra, guix i faixa de maó vist |
| `RA_HouseWindowShutter` | 2.496 | 2,42 × 1,62 × 0,37 | Finestra reutilitzable de 1,44 × 1,40 m amb marc, vidre, mainell, reixa i porticons amb lamel·les (amb pedaç de paret darrere) |
| `RA_HouseDoor` | 1.132 | 1,58 × 2,62 × 0,46 | Porta reutilitzable de fusta amb marc, plafons, frontisses, tirador d'anella i llinda |
| `RA_HouseRoof` | 3.520 | 4,20 × 1,08 × 4,86 | Mòdul de teulada a dues aigües de 4,2 m amb teules corbes, carener, canaló i frontons |
| `RA_HouseChimney` | 624 | 0,88 × 2,04 × 0,88 | Xemeneia de maó de 2,04 m amb sòcol, collarí, corona i dos pots de fang |
| `RA_RanchBarn` | 9.880 | 6,52 × 3,02 × 4,76 | Cobert obert amb taulons verticals, encavallada, coberta de xapa amb nervis, banc de treball, eines penjades, prestatges, pots, sacs, barril i llanterna |
| `RA_FarmStand` | 12.440 | 4,61 × 2,98 × 1,85 | Parada de Paco amb taulell de posts, potes tornejades, tendal de lona amb plecs i faldó ondulat, tres caixes obertes, formatges, gerres, cistella, llauna i cartell |
| `RA_FenceSegment` | 848 | 2,96 × 1,20 × 0,20 | Tram de tanca de fusta amb pals tornejats, tres rails, claus, corda i travesser |
| `RA_FenceGate` | 2.148 | 3,14 × 1,60 × 2,20 | Porta del clos amb pals tornejats, sòcols, fulla oberta de rails i taulons, frontisses amb cargols, passador i pany |
| `RA_Trough` | 2.628 | 2,24 × 0,58 × 0,84 | Bassa d'aigua de taulons, cèrcols amb reblons i superfície d'aigua amb ones |
| `RA_HayBale` | 1.196 | 1,32 × 0,83 × 0,99 | Bala de palla amb cordes nuades i brins solts |
| `RA_WaterPump` | 4.260 | 2,92 × 5,88 × 2,92 | Torre de gelosia amb sabates, creus, reblons, plataforma de taulons, coixinet, timó retallat, canona amb abraçadores i escaleta |
| `RA_PumpRotor` | 3.044 | 2,40 × 2,46 × 0,37 | Rodet de 18 pales en dues seccions, anelles, radis, cub i cargols (gira amb `RanchWindpump`) |
| `RA_Scarecrow` | 10.678 | 2,18 × 2,62 × 0,89 | Espantaocells refet: abric de tors amb mànigues corbades, faldilla esparracada, pedaços i punts, cinturó i mocador, cap de sac amb ulls de botó i creus de fil, nas, boca cosida, barret de palla amb ala ondulada, mans de palla, corb detallat i llauna |
| `RA_CropTomato` | 16.146 | 2,20 × 1,48 × 3,00 | Parcel·la de tomàquets amb tutors, lligalls, fulles corbades i tomàquets amb calze |
| `RA_CropCabbage` | 14.328 | 2,20 × 0,38 × 3,00 | Parcel·la de cols amb fulles exteriors i interiors embolcallades |
| `RA_CropCorn` | 10.062 | 2,75 × 2,12 × 3,47 | Parcel·la de blat de moro amb tiges, fulles amples, panotxes amb beina i plomalls |
| `RA_CropWheat` | 12.072 | 2,28 × 1,46 × 3,22 | Parcel·la de blat amb tiges corbades, espigues, aristes i fulles |
| `RA_ProduceTomato` | 572 | 0,13 × 0,15 × 0,14 | Tomàquet amb cinc lòbuls, calze de cinc fulles i tija |
| `RA_ProduceApple` | 444 | 0,13 × 0,15 × 0,13 | Poma amb lòbuls, tija i fulla |
| `RA_ProduceMelon` | 1.012 | 0,34 × 0,31 × 0,31 | **Meló** de Totana: ovalat amb 12 costelles, 6 franges verdes ondulades, tija gruixuda, dues fulles i circell |
| `RA_ProducePepper` | 532 | 0,12 × 0,23 × 0,12 | Pebrot allargat de tres lòbuls amb tija i calze |
| `RA_ProduceCabbage` | 1.552 | 0,23 × 0,23 × 0,23 | Cap de col amb vuit fulles exteriors i quatre d'interiors |
| `RA_ProduceLettuce` | 1.848 | 0,21 × 0,20 × 0,21 | Enciam amb nou fulles arrissades i cor |
| `RA_ProduceCorn` | 1.532 | 0,29 × 0,15 × 0,18 | Panotxa amb grans en relleu, beines i seda |
| `RA_ProduceCarrot` | 1.000 | 0,31 × 0,10 × 0,15 | Pastanaga amb anells, corona de fulles i punta |

## Materials

Definits a `scripts/ranch_material_library.gd` (25 definicions) amb `PbrShaderMaterial`:

- `MAT_RanchPlaster` (`paintedplaster017`): guix emblanquinat envellit de la casa i la xavola.
- `MAT_RanchRoofTile` (`tiles043`): teula ceràmica rogenca.
- `MAT_RanchSoil` (`ground054`): terra llaurata i cavallons.
- `MAT_RanchHay` (`fabric030`): palla de bales, barrets, cistelles i rams.
- `MAT_RanchCropLeaf` / `MAT_RanchCropLeafLight` (`fabric030` / `fabric019`): fulles fosques i tendres, amb detall i micro-normal.
- `MAT_RanchCropFruit` (`leather027`): tomàquets vermells amb clearcoat.
- `MAT_RanchCropCorn` (`fabric030`): panís i formatges.
- `MAT_RanchCropWheat` (`fabric030`): blat i espigues.
- `MAT_RanchWater` (`concrete042a`): aigua de la bassa amb clearcoat.
- `MAT_RanchAwning` (`fabric030`): lona del tendal.
- `MAT_RanchPump` (`metal053c`): xapa galvanitzada rovellada del molí.
- `MAT_RanchSheetFaded` (`metal053c`): xapa galvanitzada descolorida de la xavola.
- `MAT_RanchTarp` (`fabric019`): lona verda descolorida de la xavola.
- **Fruites i verdures:** `MAT_ProduceTomato`, `MAT_ProduceApple`, `MAT_ProducePepper` (`leather027`), `MAT_ProduceMelon` (`fabric019`) i `MAT_ProduceMelonStripe` (`fabric030`), `MAT_ProduceCarrot` (`leather037`), `MAT_ProduceCabbage` (`fabric019`), `MAT_ProduceLettuce`, `MAT_ProduceCorn`, `MAT_ProduceCornHusk`, `MAT_ProduceCheese` (`fabric030`).
- Compartits amb `HeroMaterialLibrary`: `MAT_WoodWarm`, `MAT_CampWood`, `MAT_CampWoodDark`, `MAT_ScrapCorrugated`, `MAT_Rust`, `MAT_Steel`, `MAT_Iron`, `MAT_ConcreteRaw`, `MAT_ConcreteDark`, `MAT_BrickRaw`, `MAT_GlassWindow`, `MAT_GlassDirty`, `MAT_PaintedCream`, `MAT_MooringRope`, `MAT_Linen`, `MAT_CampClothDark`, `MAT_CampDark` i `MAT_GlassFrosted` (vidres de fanals i llanternes).

## Càrrega

`RanchAssets` (`scripts/ranch_assets.gd`) instancia els GLB, aplica `RanchMaterialLibrary.get_material()` a cada superfície `MAT_*`, marca els embolcalls amb `fib_asset` per a l'auditoria i, si es demana, afegeix `PropCollision` a partir de l'AABB. El conjunt el munta `scripts/raso_ranch.gd` (`RasoRanch`): fa servir `ranch_shack` per a la casa de Paco, deixa `ranch_house` i els `house_*` al kit per a futures cases i col·loca les vuit fruites i verdures (`RA_Produce*`) amb `STAND_PRODUCE` (28 peces, coordenades locals de la parada).

## Llicència

Geometria pròpia generada per al projecte FIB. Les textures les posa el projecte en temps d'execució (sets CC0 d'AmbientCG, vegeu `fib/assets/materials/ambientcg/README.md`). Aquesta carpeta font porta `.gdignore` perquè Godot no la importi.
