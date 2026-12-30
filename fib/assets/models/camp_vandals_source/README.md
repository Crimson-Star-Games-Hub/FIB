# Kit del Camp dels Vàndalos (`camp_vandals/`)

> **Substituït el 2026-12-30.** Els GLB actuals surten de `../furniture_source/furn_camp.py` i `furn_camp_life.py`. Aquest generador es conserva com a arxiu: si s'executa, sobreescriu els models nous.

19 models GLB (**7,4 MB, 169.972 triangles**) de geometria procedural pròpia fets amb **Blender 5.2.3** i els ajudants compartits del projecte (`mansion_builder_lib.py` i `brutalist_asset_lib.py`). No fan servir cap model extern; els materials `MAT_*` es resolen a Godot amb `HeroMaterialLibrary` (textures CC0 d'AmbientCG ja presents al projecte). El kit combina **troncs amb escorça irregular**, **calaveres orgàniques amb Remesh Voxel**, **xapa ondulada geomètrica real**, **ferro forjat** i **draps esquinçats penjats de corda**, amb una estètica *gritty realism*.

## Generació

```bash
blender --background --factory-startup --python-expr "import sys; sys.path.insert(0, r'F:\FIB\fib\assets\models\camp_vandals_source'); import build_camp_assets as B; B.run(True)"
godot --headless --path fib --import
```

Per regenerar només una peça, `B.run(True, only=['CV_TorchPost'])`.

Cada peça surt de `finish_ground()`: uneix les parts, recolza la base a Z=0, centra X/Y, calcula les màscares de vèrtex (AO cuita inclosa, amb `edge_scale=0.30` perquè les superfícies orgàniques no quedin totes marcades com a aresta) i exporta amb `export_yup=True`. Els fronts dels assets (porta, escala de la torre, tugurio, tenda, rellotge) miren cap a −Y de Blender, que en Godot és +Z (sud).

## Catàleg

| GLB | Triangles | Mida (m) | Ús |
| --- | ---: | --- | --- |
| `CV_Watchtower` | 16.608 | 5,26 × 4,43 × 7,64 | Torre de guaita (plataforma a 4,58 m) |
| `CV_TrophyRack` | 34.438 | 5,16 × 1,50 × 5,24 | Rellotge de trofeus del líder (8 calaveres noves) |
| `CV_PitRing` | 12.632 | 7,42 × 7,66 × 1,76 | Clos de baralles amb obertura oest |
| `CV_HangingCage` | 20.062 | 2,40 × 1,08 × 3,80 | Gàbia forjada penjant amb esquelet articulat |
| `CV_ScrapPile` | 9.604 | 2,45 × 1,75 × 1,46 | Munt de ferralla, pneumàtics i ossos |
| `CV_FirePit` | 6.376 | 2,44 × 2,20 × 2,03 | Foguera amb roques, trípode i olla (brases; flama animada al joc) |
| `CV_DrugShack` | 16.840 | 6,60 × 4,29 × 3,62 | Tugurio obert de la droga |
| `CV_PalisadePost` | 7.070 | 1,30 × 1,07 × 3,68 | Pal de palissada amb calavera |
| `CV_TorchPost` | 5.232 | 0,92 × 0,77 × 3,05 | Torxa amb braser, calavera i tela (brases; flama animada al joc) |
| `CV_SkullPike` | 6.230 | 0,75 × 0,68 × 2,37 | Estaca amb calavera i ossos |
| `CV_DrugStill` | 4.160 | 1,76 × 1,25 × 2,31 | Alambí amb serpentí de coure |
| `CV_DrugTable` | 3.812 | 2,05 × 0,97 × 1,34 | Taulell de laboratori |
| `CV_BarbedFence` | 4.574 | 4,18 × 0,78 × 2,76 | Tanca de filferro punxós modular |
| `CV_DrugScatter` | 3.546 | 2,00 × 1,32 × 0,17 | Escampall de càscares de droga |
| `CV_DrugCrate` | 3.124 | 1,02 × 0,85 × 0,88 | Caixa oberta amb vials i ampolles |
| `CV_ScrapBarrier` | 4.134 | 3,57 × 1,18 × 2,46 | Barricada de ferralla amb emblema V |
| `CV_Tent` | 2.360 | 6,32 × 5,16 × 2,95 | Tenda de retalls (sense draps vermells ni res sortint) |
| `CV_PalisadeWall` | 7.354 | 4,65 × 1,14 × 3,07 | Tram de palissada de 4 m |
| `CV_BarbedCoil` | 1.816 | 2,73 × 0,99 × 1,06 | Rotllo d'espiral de filferro |

Fora del kit, la fulla de la porta del camp (`fib/scripts/camp_gate.gd`) munta els seus taulons deformats i xapes ondulades amb `fib/scripts/camp_gate_mesh.gd` (`CampGateMesh`), que genera color de vèrtex perquè els materials PBR mostrin desgast i humitat.

## Calaveres i ossos

`skull()` construeix un crani anatòmic continu amb **Remesh Voxel**: neurocrani, frontal, occipital, temporals, arcs superciliars, malars, arcs zigomàtics prims, glabel·la, ossos nasals, maxil·lar, arc alveolar i mandíbula amb branques, angles, condils i apòfisi coronoid. Les **òrbites i l'obertura nasal piriforme** es tallen amb booleans i es remesclen; al dins hi ha **conques fosques còncaves** (`cavity_cup`) i un vòmer fi, i la mandíbula va articulada entreoberta amb el seu propi remesh. Les **dents** són peces individuals (`tooth_obj`, 10 superiors i 10 inferiors) amb material `MAT_VandalTeeth`, algunes trencades o absents segons la llavor. Una petita **erosió per soroll** trenca la superfície de l'os, i el material `MAT_VandalBone` fa servir el set clivellat `plaster007` amb brutícia a les cavitats. Les banyes del líder són tubs corbs amb crestes de creixement i material `MAT_CampHorn` (no os blanc). `bone()` i `long_bone()` generen ossos llargs amb diàfisi corbada i epífisis eixamplades per a l'esquelet de la gàbia.

## Troncs, xapes i draps

- **Troncs (`log_obj`):** anells amb radi modulat per escorça (ones angulars i longitudinals), nodes, panxa corbada, puntes tallades a cops amb arestes irregulars o caps esqueixats i rebaixats (`broken=True`). Substituïxen els cilindres amb con llisos de palissada, pals, estaca, torxa, forca i clos.
- **Xapa ondulada (`_corrugated_mesh` / `sheet()`):** planxa tancada amb gruix, ones reals, abonyegament suau i colors de vèrtex; s'usa a les cobertes de la torre i del tugurio, als pegats de la palissada i a les barricades.
- **Roques (`rock_obj`):** icoesferes amb soroll radial per a l'anell de pedres de la foguera i la base de l'estaca.
- **Draps (`add_rag`):** cada drap es penja d'una **corda tibada amb claus/clavilles de ferro**, una **màniga de tela** i una quadrícula subdividida amb plecs cap enfora i vora esquinçada. Abans de col·locar-lo es calcula el pla lliure més avançat de la geometria existent dins la seva finestra (`clearance` 3,8 cm) perquè ni el drap ni la màniga no quedin **mai dins de cap tronc, biga o barrot**. S'usa a palissada, pals, torxa, estaca, torre, tugurio, rellotge de trofeus, gàbia i munt de ferralla.

## Gàbia penjant (`CV_HangingCage`)

Forca de tronc amb braç de fusta, contrapunt, abraçadores i rivets; **gàbia de ferro forjat** amb 12 barrots corbats i engruixits, cinc cèrcols amb rivets, cúpula de barrots, fons de cistella, graella, porta corbada amb frontisses, balda i cadenat, i cadena d'enllaços entrellaçats. A dins hi ha un **esquelet humà encongit** amb crani orgànic, columna amb apòfisis, sis parells de costelles corbades, estèrnum, clavícules, escàpules, pelvis, braços i cames amb ossos llargs, mans i peus, i ceps de ferro als canells.

## Materials

- **Fustes:** `MAT_CampBark` (escorça rugosa i humida, `wood051`, `uv_scale` 0,86, normal 2,35), `MAT_CampWood` (`wood066`) i `MAT_CampWoodDark` (`wood051`), amb normals, detall, escorrenties i humitat baixa més marcades.
- **Metalls:** `MAT_CampIron` (ferro forjat fosc i rovellat, `metal053c`, normal 1,65, rust 0,9) per a la gàbia, cadenes, claus i ferramenta; `MAT_ScrapCorrugated` (xapa ondulada grisa-rovellada, `corrugatedsteel009`, `uv_scale` 1,55, normal 2,1); i els compartits `MAT_Rust`, `MAT_Steel`.
- **Teles:** `MAT_CampTarp` (fabric030), `MAT_CampTarpPatch` (fabric019), `MAT_CampTarpDark` (fabric030), `MAT_CampClothRed` (fabric030, vermell fosc brut) i `MAT_CampClothDark` (fabric019), amb `uv_scale` 2,5–3,0 perquè es vegi el teixit de prop.
- **Os i dents:** `MAT_VandalBone` (`plaster007` clivellat i brut, `uv_scale` 2,15, detall 0,55) i `MAT_VandalTeeth` (`plaster003`, ivori més llis i lluent).
- **Banyes:** `MAT_CampHorn` (`plaster007` fosc i setinat, `uv_scale` 1,9).
- **Pintura, droga i compartits:** `MAT_VandalPaint` (paintedplaster016) per als emblemes «V»; `MAT_DrugGlass` i `MAT_DrugResidue` (vidre translúcid i residu tòxic emissiu suau); `MAT_ConcreteRaw`, `MAT_ConcreteDark`, `MAT_Mattress`, `MAT_Paper`, `MAT_MooringRope`, `MAT_Ember`, `MAT_CopperPatina`, `MAT_BrassAged`, `MAT_GlassDirty`, `MAT_RubberTire`, `MAT_VandalPlastic`, `MAT_FuelBlue`, `MAT_CampDark` i `MAT_Blood`.
- **Vent i foc:** les teles reben `sway_mode = 3` a `CampAssets.material_for()`; les flames viuen fora dels GLB a `camp_flame.gd` + `shaders/camp_flame.gdshader`.

## Llicència

Geometria pròpia generada per al projecte FIB. Les textures les posa el projecte en temps d'execució (sets CC0 d'AmbientCG, vegeu `fib/assets/materials/ambientcg/README.md`). Aquesta carpeta font porta `.gdignore` perquè Godot no la importi.
