---
tags: [art, assets, hero, blender, fase-c]
---

# Assets hero de la Fase C

Tier **hero** de la Fase C de qualitat d'assets, ampliat amb portes, tapa de
clavegueram i banc de fabricació: **27 GLB hero** (21 assets propis a
`assets/models/hero_extra/` i 6 variants de props repetits dins els kits de
l'església i l'hospital; 27 sobre els 403 GLB actuals del projecte = 6,7 %).
Tots són **obra pròpia** generats amb el guió procedimental de Blender
`assets/models/hero_extra_source/build_hero_extras.py` (`.gdignore` a la
carpeta font); els materials PBR són els CC0 d'AmbientCG que ja carreguen
`HeroMaterialLibrary` / `BrutalistMaterialLibrary` (vegeu
[[Assets hero de la mansió]] i `assets/materials/ambientcg/README.md`). Mida
total dels 21 GLB de `hero_extra/`: **6,66 MB**.

## Convencions

- Blender X = Godot X, Blender Z = Godot Y (amunt) i Blender −Y = Godot +Z
  (front), com la resta de kits.
- Armes: les de foc apunten a **−Z** (Godot) i les cos a mà creixen a **+Y**,
  amb l'empunyadura a l'origen (mateix contracte que `WeaponModelLibrary`).
- Tots els GLB passen per `finish_asset()` → `join()` de
  `mansion_builder_lib.py`: normals ponderades (`_weighted_normals()`,
  modificador Weighted Normal amb `keep_sharp`), màscares de vèrtex `COLOR_0`
  (R aresta, G brutícia baixa, B variació, A AO cuita) i validació de malla.
- Les teles i orgànics es generen amb superfícies paramètriques tancades amb
  gruix (`param_shell`) o fulles corbades amb gruix, no amb plans.

## Catàleg de `hero_extra/`

| GLB | Tris | Mida | Ús i detall |
|---|---|---|---|
| `HE_PistolaPlom.glb` | 3.592 | 141 KB | Pistola de servei: corredora amb serrats, armadura, guarda, punys de fusta amb cuir i cargols de llautó, mires i anella |
| `HE_PistolaCasolana.glb` | 3.604 | 146 KB | Pistola casolana: canonada amb accessoris hexagonals, caixa amb soldadures, puny amb cinta de cuir i filferro lligat |
| `HE_EscopetaRovell.glb` | 4.428 | 184 KB | Escopeta de dos canons rovellats: abraçadora, frontissa, gravats de llautó, corredora ranurada, culata de fusta amb reforç i anella |
| `HE_BarraFerro.glb` | 3.324 | 119 KB | **Crowbar tradicional**: barra hexagonal pintada de vermell desgastat, cisell pla de palanqueta, coll de cigne corbat amb urpa forcada (dues pues amb osca en V) i cantells d'acer i rovell; és el model del viewmodel i també del pickup de la barra de ferro de l'hospital |
| `HE_BatViolencia.glb` | 3.368 | 124 KB | Porra policial tornejada: pom i anells de llautó, mànec estriat, cordó, esquerda longitudinal i punta reforçada |
| `HE_ArcVoltage.glb` | 7.388 | 289 KB | Arc de voltatge: xassís, canó amb 4 bobines de coure i aïllants ceràmics, bateries, pues i elèctrodes emissius `MAT_ColdLight`, pantalla i culata |
| `HE_Quitapenas.glb` | 3.064 | 135 KB | Barra rovellada amb punta doblegada, cargol gruixut travessat, corda i mànec de cuir |
| `HE_ControlTerminal.glb` | 15.052 | ~600 KB | Terminal hero de l'Inhibidor: armari amb reixes, tauler inclinat, monitor CRT amb pantalla `MAT_TerminalScreen`, teclat individual (una tecla falta), panell d'interruptors, pilot `MAT_TerminalLamp`, cables i tassa |
| `HE_Llar.glb` | 7.040 | 324 KB | Llar Art Deco: marbre fosc i crema, llautó, sol radiant, boca de foc amb graella, troncs, brases `MAT_Glow`, rellotge i fotografies a la repisa, atiador |
| `HE_ClothDrape.glb` | 3.344 | 83 KB | Cortina penjada amb plecs tous (origen a dalt, baixa 1,65 m) |
| `HE_TarpFold.glb` | 4.952 | 120 KB | Lona amb arrugues radiants i corda sobre una caixa (1,3 × 1,1 × 0,72 m) |
| `HE_Weeds.glb` | 2.520 | 120 KB | Males herbes seques: 18 fulles corbades amb gruix, espigues i umbel·les |
| `HE_PaperScatter.glb` | 1.736 | 54 KB | Set fulls de paper corbats i arrugats escampats a terra |
| `HE_CableCoil.glb` | 12.048 | 327 KB | Rotlle de cable en espiral amb brida i connector |
| `HE_LeaningPanel.glb` | 2.324 | 91 KB | Planxa ondulada torta repenjada a la paret amb travessers de fusta i cargols |
| `HE_DoorWood.glb` | 12.852 | 416 KB | Porta interior de fusta amb quatre plafons en relleu a cada cara, bastiments, xapa de peu, pany, roseta i palanca, i tres frontisses; panell i ferramenta amb materials overridables per instància (`MAT_DoorPanel` / `MAT_DoorHardware`) |
| `HE_DoorGrand.glb` | 24.660 | 779 KB | Porta doble de fusta noble (2,20 × 2,80 m nominals) amb fulles separades, plafons grans i flautats verticals, motllura de coronació, tiradors verticals, xapes de peu i frontisses grans |
| `HE_DoorMetal.glb` | 28.100 | 804 KB | Porta metàl·lica industrial amb marc, reforços horitzontals, finestreta de vidre brut amb cargols, reblons, rovell, xapa de peu, maneta robusta i frontisses pesades |
| `HE_DoorHeavy.glb` | 32.308 | 934 KB | Porta pesant de vaixell/fàbrica (3,20 × 3,00 m nominals): barrots creuats, ull de bou amb vidre i cargols, tanca horitzontal amb maneta, franges grogues de perill, rovell i frontisses molt pesades |
| `HE_ManholeHatch.glb` | 11.928 | 368 KB | Tapa de clavegueram de ferro colat amb anella exterior, relleu radial, cargols, nansa en U i taques de rovell a totes dues cares |
| `HE_CraftingBench.glb` | 15.768 | 598 KB | Banc de fabricació del mercat: taula de posts, potes i prestatgeria amb caixa d'eines i pot de greix, tauler d'eines amb martell, clau anglesa, serra, tornavís i plànol, taula amb premsa de banc, cargols, peça a mig desmuntar i caixa d'eines, llum penjant amb bombeta `MAT_AmberLight` i caixa elèctrica amb cable |

## Variants de props repetits

Generades pel mateix guió dins els kits existents (es conserva l'àlies i el nom
del node):

| Kit | Àlies | Variants | Detall |
|---|---|---|---|
| Església | `pew` | `CH_Pew`, `CH_PewBook`, `CH_PewWorn`, `CH_PewTorn` | Llibres i fulletó; genollera vençuda, tauló desencaixat i drap amb plecs; taulons trencats, drap de lli, papers i placa de bronze a terra |
| Hospital | `crate` | `BH_Crate`, `BH_CrateOpen`, `BH_CrateTaped`, `BH_CrateStack` | Oberta amb solapes i contingut sanitari; cartró amb cinta i etiquetes; dues caixes de fusta i plàstic desalineades |

`MansionAssets.VARIANTS` i `variant_file_for(kit, asset, pos)` trien la variant
amb un hash determinista de la posició quantitzada a 5 cm: `spawn_church()` i
`spawn_hospital()` retornen sempre la mateixa variant per a un lloc concret.

## Integració

- **`scripts/hero_extra_assets.gd` (`HeroExtraAssets`):** registre àlies → GLB i
  `spawn()` amb materials resolts per `BrutalistMaterialLibrary` (que delega a
  `HeroMaterialLibrary` i té els especials emissors del terminal).
- **Portes interactives (`scripts/door.gd`, `scripts/manhole_door.gd`):**
  `Door` ja no construeix el panell amb `MeshFactory`: tria un model de
  `hero_extra/` segons `metal_door`, amplada i alçada (`wood` → `HE_DoorWood`,
  `grand` → `HE_DoorGrand`, `metal` → `HE_DoorMetal`, `heavy` → `HE_DoorHeavy`)
  o l'estil forçat `door_style` (`manhole` → `HE_ManholeHatch`), l'escala a
  `width × height × thickness` i sobreescriu `MAT_DoorPanel` i
  `MAT_DoorHardware` amb `panel_material` i `handle_material` de la porta; la
  col·lisió, obertura, so i transicions no canvien. `ManholeDoor` només fixa
  `metal_door = true` i `door_style = &"manhole"` abans de `super._ready()`.
- **Banc de fabricació (`scripts/crafting_bench.gd`):** el model visible és
  `HE_CraftingBench`; l'script conserva la llum `OmniLight3D`, el rètol
  `TALLER DE FABRICACIÓN`, la col·lisió, el prompt i l'àrea de detecció.

- Material: `HeroMaterialLibrary` inclou `MAT_DoorPanel` i `MAT_DoorHardware`
  com a valors de reserva PBR; els models de porta els sobreescriuen per
  instància.
- **`scripts/hero_weapon_library.gd` (`HeroWeaponLibrary`):** armes hero per al
  viewmodel; duplica els materials amb `triplanar_world_space = false` perquè el
  shader passi a triplanar en espai objecte i la textura no nedí amb la càmera.
  `weapon_viewmodel.gd` les prova abans del model PSX i dels constructors
  procedurals de reserva.
- **`scripts/hero_dressing.gd` (`HeroDressing`):** node a les 14 escenes 3D que
  escampa papers, cables, herbes, lones, cortines, planxes i la llar amb RNG
  determinista i validació per raig físic contra `StaticBody3D`, prenent les
  sales de `MapScreen` (o rectangles de terra a El Raso i la platja). La llar es
  col·loca al vestíbul de la mansió.
- **Terminal:** `BrutalistAssets.BUNKER_HERO_OVERRIDES` fa que l'àlies
  `terminal` del búnquer apunti a `hero_extra/HE_ControlTerminal.glb`;
  `InhibitorTerminal` en duplica la pantalla i el pilot i hi encara el llum.
- **Normals ponderades:** `_weighted_normals()` de `mansion_builder_lib.py`
  s'aplica a tots els kits en reexportar (366 GLB actualitzats).

## Proves i límits

- Proves: `tests/test_asset_phase_c.gd` (11 proves: registre i materials de les
  7 armes, orientació canònica, preferència del viewmodel, 21 assets amb detall,
  override del terminal, tier 5–10 %, variants deterministes, normals
  ponderades, mode objecte del shader, `HeroDressing` i porta HERO de Blender
  amb materials per instància); `tests/test_door.gd` comprova la tria d'estil
  (`wood`/`grand`/`metal`/`heavy`/`manhole`) i `tests/test_crafting.gd` el banc
  amb `HE_CraftingBench`.
- Els hero porten normals ponderades i AO cuita al vèrtex, no mapes de normals
  cuits d'alta a baixa poligonització; el detall fi el continua aportant la capa
  de detall del shader de la Fase B.
