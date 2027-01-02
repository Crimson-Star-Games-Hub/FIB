# Personatges modulars (MakeHuman / MPFB2 + Blender)

Aquest directori conté el pipeline de construcció dels personatges modulars realistes de FIB. Els GLB finals són a `../characters/`.

## Decisió tècnica

- **MakeHuman + MPFB2 dins Blender 5.2**, no Tripo3D. Els primers personatges modulars (generador procedural de maniquins) es van descartar perquè no arribaven al nivell de realisme del joc. La base és la malla humana professional de MakeHuman (anatomia, rostre, mans, peus), amb esquelet de joc `game_engine` de 52 ossos (+ `Root` = 53), pesos de vèrtex reals i roba `.mhclo` ajustada amb MPFB2. No es gasten crèdits de generació.
- **Blender** fa el fitting, els targets facials/corporals, la subdivisió, els retocs de forma (forats, estrips, retalls de pantalons curts), el desplaçament de seguretat de la roba, el càlcul de cobertura del cos, les shape keys, els materials PBR i les animacions `Idle`/`Walk` (30 fps).
- Els packs de MakeHuman **no es guarden al repositori** (són centenars de MB): cal descarregar-los per reconstruir. Els GLB finals, les textures optimitzades de `opt_textures/` i les 12 variants de pell externes sí que es guarden.

## Requisits

1. **Blender 5.2** amb l'extensió **MPFB2 2.0.18** instal·lada i activada (`bl_ext.user_default.mpfb`). Es va construir i instal·lar amb:
   ```bash
   blender --command extension build --source-dir <mpfb2>/src/mpfb --output-filepath mpfb-2.0.18.zip
   blender --command extension install-file -r user_default -e mpfb-2.0.18.zip
   ```
   MPFB2: https://github.com/makehumancommunity/mpfb2 (codi GPL-3.0-or-later; dades de MakeHuman CC0).
2. **Packs d'assets de MakeHuman Community** descarregats i fusionats dins una carpeta `makehuman_assets/` amb les subcarpetes `clothes/`, `eyes/`, `hair/`, `skins/`, `eyebrows/`, `eyelashes/`, `packs/`, etc.):

   | Pack | Mida ZIP | Llicència | Autor(s) dels assets usats | URL |
   | --- | --- | --- | --- | --- |
   | `makehuman_system_assets` | 267 MB | CC0 | makehuman_system | https://files.makehumancommunity.org/asset_packs/makehuman_system_assets/makehuman_system_assets_cc0.zip |
   | `hair02` | 68 MB | CC-BY | Elvaerwyn (`elvs_grump_hair`, `elvs_maxwell_hair`, `elvs_keylth_hair`, `elvs_50s_updo`, `elvs_wavy_bob`, `elvs_witchy_lil_bob`, `elvs_braid_bun`, `elvs_hazel_hair`) | https://files.makehumancommunity.org/asset_packs/hair02/hair02_ccby.zip |
   | `shirts01` | 23 MB | CC0 | MargaretToigo (`toigo_basic_tucked_t-shirt`), Elvaerwyn (`elvs_crude_t-shirt_male`), joepal (`joepal_crude_t-shirt_female`) | https://files.makehumancommunity.org/asset_packs/shirts01/shirts01_cc0.zip |
   | `pants01` | 20 MB | CC0 | Cortu (`cortu_cargo_pants`, `cortu_jeans_shorts`) | https://files.makehumancommunity.org/asset_packs/pants01/pants01_cc0.zip |
   | `shirts02` | 167 MB | CC-BY | Elvaerwyn (`elvs_male_shirt_untucked_bd1`, `elvs_hooded_sweat_jacket1`, `elvs_male_boho_top1`), Mindfront (`mindfront_knitted_sweater_01`, `mindfront_knitted_sweater_02`, `mindfront_cardigan_long_open_front`), punkduck (`punkduck_lace_up_blouse`, CC-BY 4.0) | https://files.makehumancommunity.org/asset_packs/shirts02/shirts02_ccby.zip |
   | `pants02` | 126 MB | CC-BY | Elvaerwyn (`elvs_male_trouser`, `elvs_jeans_straight_leg`), Mindfront (`mindfront_female_trousers_1`, `mindfront_male_trousers_2`), punkduck (`punkduck_female_tight_jeans` CC-BY 3.0, `punkduck_male_classic_jeans` CC-BY 4.0) | https://files.makehumancommunity.org/asset_packs/pants02/pants02_ccby.zip |
   | `bodyparts05` | 6 MB | CC0 | culturalibre, grinsegold, rehmanpolanski, wdg (`wdg_scruffy_beard`, `grinsegold_beard_sigmund_wip`) | https://files.makehumancommunity.org/asset_packs/bodyparts05/bodyparts05_cc0.zip |
   | `suits01` | 40 MB | CC0 | MargaretToigo (`toigo_male_suit_3`, `toigo_female_suit`, retallats a la jaqueta) | https://files.makehumancommunity.org/asset_packs/suits01/suits01_cc0.zip |

   **Atribució CC-BY:** els GLB i textures derivats de `shirts02`, `pants02` i `hair02` mantenen la llicència CC-BY i han de mantenir el crèdit als autors (Elvaerwyn, Mindfront, punkduck) i a MakeHuman Community. La resta d'assets (sistema, `shirts01`, `pants01`, `suits01`, `bodyparts05`) són CC0.

   Assets concrets usats:
   - **Pell (12 rostres):** homes `young_caucasian_male`, `middleage_caucasian_male`, `young_asian_male`, `young_african_male`, `middleage_african_male`, `old_caucasian_male`; dones `young_caucasian_female`, `middleage_caucasian_female`, `young_asian_female`, `young_african_female`, `middleage_african_female`, `old_caucasian_female`.
   - **Ulls:** `eyes/materials/brown_eye.png`; celles `eyebrows/eyebrow001`; pestanyes `eyelashes/eyelashes01`.
   - **Cabells (17) — substituïts:** `hair/build_hair.py` els reemplaça tots pels blens propis del projecte. `build_characters.py` encara els munta com a base: el sistema CC0 `short04` (`HairShort`), `short02` (`HairShortAlt`), `short01` retallat arran de crani (`HairMilitary`), `afro01` (`HairAfro`), `long01` (`HairLong`), `bob01` (`HairBob`), `bob02` (`HairBobSilver`), `ponytail01` (`HairPonytail`), `braid01` (`HairBraid`); i el pack `hair02` CC-BY d'Elvaerwyn: `elvs_grump_hair` (`HairSwept`), `elvs_maxwell_hair` (`HairCrest`), `elvs_keylth_hair` (`HairUndercut`), `elvs_50s_updo` (`HairUpdo`), `elvs_wavy_bob` (`HairWavyBob`), `elvs_witchy_lil_bob` (`HairBangsBob`), `elvs_braid_bun` (`HairBraidBun`) i `elvs_hazel_hair` (`HairHazel`).
   - **Barbes (només base masculina) — substituïdes** per `hair/beard_styles.py`; la base encara parteix de `wdg_scruffy_beard` (`BeardScruffy`), `grinsegold_beard_sigmund_wip` (`BeardFull`).
   - **Sabates:** `shoes03` (botes de combat).
   - **Roba:** les 23 malles de `GARMENTS` de `build_characters.py` (vegeu Sortides), incloent-hi els jerseis (`mindfront_knitted_sweater_02`, `janexx_old_female_sweater`, `toigo_fisherman_sweater`), les peces rústiques (`elvs_male_boho_top1`, `punkduck_lace_up_blouse`), els vestits retallats (`toigo_male_suit_3`, `toigo_female_suit`), els pantalons alternatius (`mindfront_male_trousers_2`, `mindfront_female_trousers_1`, `punkduck_male_classic_jeans`, `punkduck_female_tight_jeans`) i els texans curts (`cortu_jeans_shorts`).

3. **Python amb Pillow i numpy** per regenerar les textures optimitzades (`prepare_makehuman_textures.py`). Les textures ja optimitzades són a `opt_textures/` (87 fitxers, ~19,5 MB) i no cal regenerar-les si no es canvien els packs. `prepare_makehuman_textures.py` sobreescriu les pells de `skins/` amb les de MakeHuman: després cal executar `generate_skin_tones.py` i `generate_aging_textures.py`. Els 8 pentinats nous es guarden en escala de grisos amb alfa (`opt_hair_gray`, 512 px) perquè `character_hair.gdshader` hi aplica el to triat i el GLB no superi els 100 MB; `open_image()` tolera els PNG amb metadades iCCP/zTXt dels packs.

## Construcció

```bash
# 1) (Opcional) regenerar textures optimitzades + 12 variants de pell externes
python prepare_makehuman_textures.py <makehuman_assets> ./opt_textures ../../models/characters/skins

# 2) Generar tots els personatges (primer la roba per calcular les màscares de
#    cobertura del cos; després les bases amb les 23 shape keys Hide_*)
FIB_MH_ASSETS=<makehuman_assets> blender -b --python build_characters.py

# 3) Corregir les proporcions dels cossos i la roba (una sola vegada per fitxer)
python refine_body.py

# 4) Generar els 6 tons de pell ben diferenciats (molt clara -> molt fosca)
python generate_skin_tones.py

# 5) Generar les pells envellides (_old) i les capes de cicatriu (scar_*.png)
python generate_aging_textures.py

# 6) Generar el mapa de normals de les celles
python generate_hair_normals.py

# 7) Fixar modes d'alfa i doble cara dels materials dels GLB
python postprocess_glb.py ../../models/characters

# 8) Refer els 34 pentinats, les 6 barbes, les celles i les pestanyes (sempre després del pas 7)
#    Opcions: --genere female|male, --estil HairBob (o "Beard*"), --atles, --nomes-atles
blender -b --factory-startup --python hair/build_hair.py -- --atles

# 9) Injectar les 10 formes de cara i els 10 trets (sempre després del pas 8)
python face_shapes.py

# 9b) Aplanar els pentinats sota els barrets (sempre després del pas 8; només cal numpy)
python hair/under_hat.py

# 10) Coure ombra, greix, sang i barba als colors de vèrtex de la pell
blender -b --factory-startup --python skin_bake.py -- male      # i female

# 10b) Afegir Blink, Talk i Hide_Underwear* i encongir l'interior de la boca
#      (després dels passos 8 i 9, que refan pestanyes, barbes i cara)
blender -b --factory-startup --python add_face_expressions.py

# 11) Roba: simular cada patró i passar-ne els plecs a les peces de MakeHuman
blender -b --factory-startup --python cloth/simulate.py -- male top_shirt <carpeta>/male_top_shirt.npz
blender -b --factory-startup --python cloth/build_cloth.py -- male top_shirt <carpeta>

# 12) Les 8 peces noves per gènere (top_leather, top_tank, top_vest, top_hoodie, top_trench,
#     bottom_skirt, bottom_overalls, bottom_tucked) i la seva cobertura al cos
blender -b --factory-startup --python cloth/new_garments.py -- male top_vest <carpeta>
blender -b --factory-startup --python cloth/cover_shapes.py

# 12b) Suavitzar la forma i els pesos de l'entrecuix (sempre després d'11 i 12)
python cloth/join_weights.py
python cloth/skirt_weights.py

# 12c) Relleu fi de cuir, metall, goma i plàstic (numpy, scipy i Pillow; només si es canvia)
python gear/gear_detail.py

# 13) Armadures, cascos, barrets i màscares (20 peces per gènere)
blender -b --factory-startup --python gear/build_gear.py -- male

# 14) Icones de l'inventari, fetes amb els models del joc
godot --path ../../.. --script res://tools/render_item_icons.gd

# 15) Importar a Godot (les textures van incrustades en Basis Universal)
godot --headless --path ../../.. --import
```

**Equipament (`gear/`):** `gear_kit.py` té els marcs del cos i les peces bàsiques
(`sheet` amb cantell, `hem`, `rivets`, `bolts`, `blocks`, `buckle`, `tube`),
`fittings.py` les parts comunes (corretges, cinturó, espatlleres), `armors.py` les
sis armadures i `pieces.py` els cascos, barrets i màscares. Dues coses eviten
l'aspecte de cera: cada làmina desa a la segona UV la distància a les seves vores
(1 a la vora, 0 a 10 cm), d'on `character_gear.gdshader` treu costures, cantells
pelats i rovell, i `gear_detail.py` fa el relleu fi de cada família (RG normal, B
clot, A ratllades; obra pròpia, a `assets/materials/gear/`). La placa del darrere
passa recta per la ronyonada i als malucs deixa lloc al jersei (`_bridge_back`, `SHIRT_TAIL`).

`generate_skin_tones.py` parteix de les sis textures MakeHuman originals
(còpia a `original_skins/{male,female}/`) i els reassigna sis tons en escala
Lab (molt clara, clara, oliva, morena, fosca i molt fosca) mantenint el detall
dels rostres; després `generate_aging_textures.py` en genera les variants `_old`
per als sis tons.

`generate_aging_textures.py` també llegeix les malles `base_male.glb` / `base_female.glb` per situar les arrugues i les cicatrius sobre la cara real de cada gènere (posicions 3D → UV), de manera que no calen els packs de MakeHuman per regenerar-les. Cada arruga és un solc fi dins d'una ombra ampla que mor als extrems (`fold_mask()`); la força és a `WRINKLE_DARK` i `WRINKLE_DEPTH`. El solc nasogenià ha d'acabar just a fora de la comissura: si s'allarga cap a la galta sembla pintat. Amb `FIB_AGING_PREVIEW=<carpeta>` hi desa les màscares d'arrugues i taques per revisar-les.

`FIB_TARGET=base_male,base_female` (o `male_top_tshirt,male_bottom_jeans`) permet construir només alguns objectius. Si es construeix una base sense haver construït abans les peces de roba d'aquell gènere, no tindrà les shape keys de cobertura (cal executar el lot complet). Les màscares de cobertura es desen temporalment a `fib_char_coverage_<gènere>.json` dins del directori temporal del sistema (`FIB_COVERAGE_DIR` per canviar-lo).

## Sortides

- `../characters/base_male.glb` (~18,0 MB) i `base_female.glb` (~17,1 MB): cos MakeHuman amb pell, ulls, celles, pestanyes, els pentinats del seu gènere (**34** en total), botes, **6 barbes** (només masculí), roba interior generada sobre la malla (tank top + calçotets), **23 shape keys `Hide_<peça>`** de cobertura i **6 shape keys de forma de cara** (`FaceOval`, `FaceRound`, `FaceSquare`, `FaceSharp`, `FaceLong`, `FaceDiamond`; al `Body` i, al masculí, també a les dues barbes, perquè segueixin la mandíbula). Esquelet `game_engine` de 53 ossos amb clips `Idle` i `Walk` incrustats.
- `../characters/garments/{male,female}/<peça>.glb` (**30 per gènere = 60 GLB**: les 23 de sota, amb els plecs refets, i les 7 de `cloth/new_garments.py`, 0,49–3,35 MB cadascun):
  - **Dalt (14):** `top_tshirt`, `top_shirt`, `top_jacket`, `top_turtleneck`, `top_tshirt_torn`, `top_shirt_torn`, `top_militar`, `top_leather`, `top_doctor_coat`, `top_coat_worn`, `top_sweater` (jersei de trenes masculí / jersei gastat femení), `top_boho` (túnica rústica / brusa de cordons), `top_suit` (jaqueta de vestit retallada a l'alçada del maluc) i `top_fisherman` (jersei de pescador unisex).
  - **Baix (9):** `bottom_trousers`, `bottom_jeans`, `bottom_workpants`, `bottom_militar`, `bottom_jeans_torn`, `bottom_shorts`, `bottom_trousers_alt`, `bottom_jeans_alt` i `bottom_shorts_jeans`.
  - Textures optimitzades incrustades (difusa + mapa de normals amb trama de teixit). Les peces de teixit porten difusa neutral grisa amb brutícia/sutge i trama pintats (per tintar a Godot); les peces de rol porten difusa a tot color: camuflatge militar de taques fines (`top_militar`, `bottom_militar`), bata blanca amb taques irregulars (`top_doctor_coat`) i abric desgastat (`top_coat_worn`). Els dos abrics inclouen una segona malla `InnerShirt` (samarreta interior a tot color) dins el mateix GLB. `top_leather` ja no porta textura: surt del patró `top_biker` amb el material `FAB_leather_navy` i la cremallera modelada. Les peces amb model diferent per gènere tenen textura pròpia (`top_sweater_male/female`, `top_boho_male/female`, `top_suit_male/female`, `bottom_trousers_alt_male/female`, `bottom_jeans_alt_male/female`).
- `../characters/skins/male/m_0..5.jpg` i `../characters/skins/female/f_0..5.jpg` (2048×2048) + `_0..5_n.jpg` (1024×1024): 6 tons de pell per gènere, de **molt clara** (0) a **molt fosca** (5), generats per `generate_skin_tones.py` a partir dels sis rostres MakeHuman originals guardats a `characters_source/original_skins/`.
- `../characters/skins/{male,female}/{m,f}_{0..5}_old.jpg` i `_old_n.jpg` (12 parells, ~8 MB): variants envellides generades per `generate_aging_textures.py` amb arrugues (front, potes de gall, sota els ulls, solc nasogenià, boca) i taques d'edat per als sis tons. Les variants `_old` s'activen quan `age >= 2`.
- `../characters/skins/{male,female}/scar_{cheek,brow,chin}.png` i `_n.png` (12 fitxers, ~96 KB): capes RGBA transparents amb cicatrius a la galta, la cella i la barbeta, en espai UV de cada gènere, amb el seu mapa de normals per al shader `shaders/character_skin.gdshader`.
- `../characters/skins/hair/eyebrows_n.png`: mapa de normals de les celles, generat per `generate_hair_normals.py`.
- `../characters/skins/hair/hair_cards.png` i `hair_cards_n.png` (1024×1024): atles de blens dels 17 pentinats i les 2 barbes, generat per `hair/hair_atlas.py`. Obra pròpia del projecte, sense llicència externa.
- `../characters/gear/{male,female}/<peça>.glb` (**20 per gènere**, ~8 MB en total): armadures, cascos, barrets i peces de cara, sense textures: els materials `FAB_*` els posa `CharacterFabrics`.
- Total del directori de personatges: **104 GLB (~110 MB sense els braços; límit de les proves: 115 MB) + textures ≈ 134 MB**.

## Detalls d'implementació

- **Targets de modelatge (`MALE_TARGETS` / `FEMALE_TARGETS`):** aplicats amb `TargetService.load_target` abans d'ajustar-hi cabells, ulls, celles i barbes. Homes: `head-square`, `head-rectangular`, `chin-width-incr`, `chin-bones-incr`, `l/r-cheek-bones-incr`, `torso-vshape-incr`, `torso-muscle-pectoral-incr`, `measure-shoulder-dist-incr`, `l/r-upperarm-muscle-incr`, etc. Dones: `head-oval`, `chin-width-decr`, `l/r-cheek-volume-incr`, `mouth-lowerlip-volume-incr`, `torso/measure-waist-circ-decr`, `hips-circ-incr`, `bust-circ-incr`, `shoulder-dist-decr`, etc.
- **Cobertura del cos (`Hide_*`):** per a cada peça es llancen rajos des dels vèrtexs del cos cap enfora (fins a 12 cm, només si la normal de la roba apunta cap enfora) per detectar quina pell queda coberta. A la base es crea una shape key per peça que enfonsa 1,8 cm aquells vèrtexs. `ModularCharacter` activa la shape key de la peça de dalt i la de baix que es porten, i amaga la roba interior corresponent. En treure la roba es recupera el cos sencer. Els abrics amb `InnerShirt` calculen la unió de cobertures de totes dues malles.
- **Roba interior:** es duplica la malla del cos, se subdivideix una vegada, es talla per zones anatòmiques (relatives als ossos `neck_01`, `pelvis`, `thigh_l`), se suavitza la vora (26 iteracions), es projecta amb BVH sobre la pell amb 2,8–3,2 mm de separació i se solidifica 2,8 mm. Material `PbrShaderMaterial` amb `fabric030` en espai objecte.
- **Roba exterior i capes:** cada peça `.mhclo` se subdivideix una vegada (2 a `top_tshirt_torn`), s'apliquen els retocs de forma amb bmesh (`top_tshirt_torn`: 7 forats petits + màniga esqueixada + vora esfilagarsada; `top_shirt_torn`: 6 forats + màniga + vora; `top_coat_worn`: 4 forats + faldilla esquinçada; `bottom_jeans_torn`: 5 estrips horitzontals allargats als genolls i la cuixa; `bottom_shorts`: retall net a l'alçada del genoll amb vora suavitzada), es subdivideixen només les zones de tall (`_subdivide_faces`), s'arrodoneixen les vores obertes (`_smooth_boundary_loops`) i s'empenta cap enfora amb BVH. Separació mínima: dalt 16 mm (camises/camisetes/jerseis), 17–18 mm (camisa de cuir), 20 mm (jaquetes) i 22 mm (abrics); baix 6–7 mm. La part alta dels pantalons (cintura, botons, plecs i passadors) es limita a 9,5 mm respecte del cos (`clamp_garment_to_body`) perquè cap peça de dalt no quedi traspassada. El vestit sencer es retalla a l'alçada del maluc (`cut_lower`), es desplaça en bloc conservant camisa/corbata per dins de la jaqueta (`push_mesh_outside_keep_layers`) i es decima opcionalment (`decimate_mesh`, ratio 0,55).
- **Textures (`prepare_makehuman_textures.py`):** neutralitza les difuses de teixit amb contrast estirat, hi afegeix trama de teixit (`weave_field`/`add_weave_normal`), brutícia/sutge determinista (taques, vetes i esquitxades) i genera els mapes de normals; per a les peces de rol pinta textures a tot color (camuflatge boscós de taques fines amb `camo_layers`, cuir blau fosc amb gra, creases i desgast, bata blanca amb taques irregulars i envelliment, abric desgastat més ric i samarretes interiors amb trama). Les peces neutres es generen a 768 px i les de rol a 1024 px. Cabells i barbes a 512 px amb alfa; pells a 2048 px + normals a 1024 px.
- **Animacions:** `Idle` (3 s, bucle, contrapposto suau, respiració i balanceig) i `Walk` (1 s, bucle, cames ±0,50 rad, genolls, braços oposats ±0,34 rad, maluc i columna); generades per keyframes a Blender sobre els ossos `game_engine` i exportades en mode `ACTIONS`. Les poses dels braços i el plegat de dits són per gènere (`IDLE_ARM_POSE`/`WALK_ARM_POSE`): a les 16 peces de roba originals × 2 gèneres, les mans no intersecten cap peça (distància mínima ≥ 2 cm) i queden separades del cos (≥ 3,3 cm), evitant que s'incrustin als malucs. Les 7 malles noves mantenen el mateix pipeline d'offset i de poses, però encara no tenen una auditoria geomètrica específica a Blender. `ModularCharacter` copia cada fotograma les 53 poses d'ossos a l'esquelet de cada peça de roba.
- **Importació Godot:** els `.glb.import` de personatges tenen `gltf/embedded_image_handling=2` (Basis Universal) per no extreure textures soltes; els GLB són autocontinguts. Cal no deixar cap `.jpg`/`.png` extret dins `garments/` (el test `test_character_glbs_are_self_contained_and_compact` ho comprova).
- **Perfils de rol:** `scripts/character_style_library.gd` assigna gènere, pell, pentinat, to de cabell, to de barba, forma de cara, edat, cicatriu i conjunt de roba; les peces reservades (`jaqueta_militar`, `pantalons_militars`, `bata_metge`, `jaqueta_cuir_blava`) no surten als conjunts aleatoris de vianants. Els perfils vells (Alcalde, Carlos, Pilar, captaire) duen `age = AGE_OLD`, cabell/barba blancs o grisos i la textura de pell envellida; la Pilar duu a més el pentinat `HairUpdo` (Recollit); els habitants genèrics en tenen un 20 % de grans amb formes de cara i cicatrius variades.
- **Formes de cara i trets:** `face_shapes.py` (substitueix `add_face_shapes.py`) injecta deu cares senceres i deu trets, amb les normals recalculades i sense tocar la línia dels cabells. `BASE` és una correcció per gènere que se suma a totes les formes. En tocar-ne valors, penseu en la suma: forma (×0,9) + edat (fins a ×0,85) + trets (±0,6). Els pòmuls i les galtes han de ser campanes amples; estretes, fan una bola i un forat. Reviseu-ho amb `tools/character_showroom.gd` també amb `age` 2, i passeu `test_character_face.gd`. La versió antiga injectava morph targets esparsos (només POSITION, com els `Hide_*`) calculats sobre la meitat inferior del rostre (mandíbula, galtes, mentó) amb caiguda suau cap al coll i el crani; per això els cabells (que no es deformen) continuen encaixant. Les barbes reben els mateixos sis morphs per no desenganxar-se.
- **Tint real de cabell/barba:** `shaders/character_hair.gdshader` normalitza la lluminositat de la textura original (targetes alfa) perquè el color triat (`HAIR_TONES`: blanc, castany, negre, ros, pèl-roig, gris) es vegi igual sobre qualsevol pentinat, fins i tot sobre textures fosques com l'afro o el cabell militar o les textures en grisos dels pentinats nous. Per evitar l'aspecte de plastilina combina un filtre passa-alt de brins a LOD 0, el mapa de normals dels brins (`skins/hair/*_n.png`), rugositat variable i llum de contra. `shaders/character_skin.gdshader` barreja la pell amb la capa de cicatriu i el seu normal.
- **Braços en primera persona:** `build_fp_arms.py` retalla els braços de `base_*.glb` i en desa `fp_arms_{male,female}.glb`. Cal tornar-lo a passar si canvien les bases.
