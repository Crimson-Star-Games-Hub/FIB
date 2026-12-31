---
tags: [assets, personatges, fase-e, qualitat]
---

# Personatges modulars (Fase E)

Sistema de personatges modulars realistes i roba intercanviable amb **base humana de MakeHuman via MPFB2 dins Blender** (no amb Tripo3D: sense crèdits de generació) i **roba `.mhclo` ajustada amb MPFB2**. Substitueix els primers personatges procedurals de la Fase E (maniquins primitius) i els antics models PSX/Quaternius.

## Passada de qualitat (2026-12-30)

Aquest apartat descriu l'estat actual; on contradigui els de sota, mana aquest.

- **Pell:** `character_skin.gdshader` llegeix quatre capes cuites als vèrtexs (`skin_bake.py`): ombra, greix, sang i barba. El front i el nas brillen, les galtes no; hi ha porus, pigues, barba de dos dies i brutícia per persona. És el que treia l'aspecte de cera.
- **Cares:** 10 formes que canvien tot el rostre i 10 trets que es barregen per persona (`face_shapes.py`, `CharacterLooks`). L'edat també canvia la forma, no només la textura.
- **Cossos:** 5 complexions (`CharacterBuild`) i espatlles masculines més estretes (`refine_body.py`).
- **Cabell:** 34 pentinats (17 per a home, 20 per a dona, tres de compartits), 6 barbes, i celles i pestanyes pèl a pèl.
- **Roba:** 30 malles per gènere i 51 objectes. Els plecs surten d'una simulació de tela feta un sol cop a Blender (`cloth/`). `CharacterWardrobe` posa la camisa per dins i retalla el que queda tapat.
- **Equipament visible:** 24 objectes de `GearLibrary` (armadura, cap i cara), amb icona pròpia, protecció, botiga i botí. `CharacterGear` els posa; `CharacterFabrics` en fa els materials.
- **Varietat dels NPCs:** `CharacterVariety` decideix trets, complexió, brutícia i equipament segons el rol i la persona.
- **Revisió visual:** `tools/character_showroom.gd` (fulls `cares`, `cabells`, `nuques`, `barbes`, `roba`, `armadures`, `barrets` i `gent`).

### Afegir una armadura, un casc o una màscara

1. Fes la funció de la peça a `characters_source/gear/pieces.py` i construeix-la amb `build_gear.py` per als dos gèneres.
2. Posa la fila a `GearLibrary.ITEMS` (nom, ranura, malla, protecció, valor, pes i descripció).
3. Fes la icona amb `tools/equipment_icons.gd -- --ids=<id>` i reimporta.
4. Si l'ha de portar algú, afegeix-la a `CharacterVariety.ROLES`; si s'ha de vendre, a `ShopManager`.

## Pipeline i decisions

- **MakeHuman/MPFB2 + Blender:** la malla base és la de MakeHuman (topologia professional, rostre, mans, peus, UVs reals), rigada amb `game_engine` de MPFB2 (52 ossos + `Root` = 53, incloent-hi dits) i amb assets `.mhclo` reals de roba, cabells, barbes, ulls, celles, pestanyes i sabates.
- **Dimorfisme i trets facials:** abans d'ajustar-hi els accessoris, `build_characters.py` aplica targets de modelatge MakeHuman diferents per gènere. Els homes reben mandíbula quadrada, celles més marcades, espatlles amples, pit i braços més musculats i maluc estret; les dones reben rostre ovalat, mandíbula suau, llavis i ulls més plens, cintura estreta i malucs amples. A més, les pells són **conjunts diferents per gènere** (6 rostres masculins i 6 femenins).
- **Per què no Tripo3D:** els resultats surten d'assets humans CC0/CC-BY reals i del pipeline Blender; no calen crèdits. Tripo3D queda reservat a peces orgàniques concretes només amb autorització explícita.
- **Fonts externes no versionades** (vegeu `assets/models/characters_source/README.md` per URLs, mides i llicències):
  - `makehuman_system_assets` (CC0, 267 MB): pells, ulls, celles, pestanyes, 10 cabells (`short01`–`short04`, `afro01`, `long01`, `bob01`, `bob02`, `ponytail01`, `braid01`) i botes `shoes03`.
  - `shirts01` (CC0, 23 MB): `toigo_basic_tucked_t-shirt`, `elvs_crude_t-shirt_male`, `joepal_crude_t-shirt_female`.
  - `pants01` (CC0, 20 MB): `cortu_cargo_pants` (també retallat per als pantalons curts) i `cortu_jeans_shorts` (texans curts).
  - `shirts02` (CC-BY, 167 MB): `elvs_male_shirt_untucked_bd1`, `elvs_hooded_sweat_jacket1`, `elvs_male_boho_top1` (Elvaerwyn), `mindfront_knitted_sweater_01`, `mindfront_knitted_sweater_02` i `mindfront_cardigan_long_open_front` (Mindfront); també `punkduck_lace_up_blouse` (punkduck, CC-BY 4.0).
  - `pants02` (CC-BY, 126 MB): `elvs_male_trouser`, `elvs_jeans_straight_leg` (Elvaerwyn), `mindfront_female_trousers_1`, `mindfront_male_trousers_2` (Mindfront), `punkduck_female_tight_jeans` (punkduck, CC-BY 3.0) i `punkduck_male_classic_jeans` (punkduck, CC-BY 4.0).
  - `bodyparts05` (CC0, 6 MB): barbes `wdg_scruffy_beard` i `grinsegold_beard_sigmund_wip`.
  - `hair02` (CC-BY, 68 MB, Elvaerwyn): 8 pentinats nous (`elvs_grump_hair`, `elvs_maxwell_hair`, `elvs_keylth_hair`, `elvs_50s_updo`, `elvs_wavy_bob`, `elvs_witchy_lil_bob`, `elvs_braid_bun`, `elvs_hazel_hair`) per als homes i les dones.
  - `suits01` (CC0, 40 MB): vestits sencers `toigo_male_suit_3` i `toigo_female_suit` (MargaretToigo), retallats a la jaqueta per a `top_suit`.
  - Altres assets CC0 dels packs de sistema/shirts01: `namuhekam_male_polo_shirt`, `toigo_fisherman_sweater`, `janexx_old_female_sweater`.
  - MPFB2 2.0.18 (GPL-3.0-or-later, eina de build) instal·lat a Blender 5.2.3.
- **Textures:** `prepare_makehuman_textures.py` (Python + Pillow/numpy) neutralitza i embruta les difuses de la roba, hi afegeix trama de teixit (`weave_field`/`add_weave_normal`), genera els mapes de normals, pinta les textures especials a tot color (camuflatge militar fi amb `camo_layers`, cuir blau fosc amb desgast, bata de metge amb taques irregulars, abric desgastat i samarretes interiors) i crea les 12 variants de pell externes a `assets/models/characters/skins/{male,female}/` (després es recalibren amb `generate_skin_tones.py` i `generate_aging_textures.py`).

## Fitxers

- `assets/models/characters/base_male.glb` (~14,7 MB) i `base_female.glb` (~13,5 MB):
  - cos MakeHuman amb pell (material `CH_Skin`), ulls (`CH_Eyes`), celles (`CH_Eyebrows`), pestanyes (`CH_Eyelashes`), **17 pentinats** (`HairShort`, `HairShortAlt`, `HairMilitary`, `HairAfro`, `HairLong`, `HairBob`, `HairBobSilver`, `HairPonytail`, `HairBraid`, `HairSwept`, `HairCrest`, `HairUndercut`, `HairUpdo`, `HairWavyBob`, `HairBangsBob`, `HairBraidBun`, `HairHazel`), botes (`CH_Shoes`) i roba interior (`UnderwearTop`, `UnderwearBottom`);
  - la base masculina inclou a més **2 barbes** (`BeardScruffy`, `BeardFull`); la femenina no en porta cap;
  - esquelet `game_engine` de 53 ossos (`pelvis`, `spine_01..03`, `neck_01`, `head`, `clavicle_*`, `upperarm_*`, `lowerarm_*`, `hand_*`, dits, `thigh_*`, `calf_*`, `foot_*`, `ball_*`);
  - **23 shape keys `Hide_<peça>`** al `Body` (una per cada malla de roba) per amagar la pell sota la roba;
  - **6 shape keys de forma de cara** (`FaceOval`, `FaceRound`, `FaceSquare`, `FaceSharp`, `FaceLong`, `FaceDiamond`) al `Body` i, al masculí, també a `BeardScruffy`/`BeardFull`, injectades amb `add_face_shapes.py` (morphs esparsos només de posició; actuen sobre la meitat inferior del rostre i no deformen els cabells);
  - clips `Idle` i `Walk` (30 fps, bucles) generats a Blender.
- `assets/models/characters/garments/{male,female}/<peça>.glb` (**46 GLB**, 23 malles per gènere):
  - **Dalt (14):** `top_tshirt`, `top_shirt`, `top_jacket`, `top_turtleneck`, `top_tshirt_torn` (forats petits i màniga esqueixada), `top_shirt_torn` (estrips i vora desfilada), `top_militar` (camuflatge boscós fi), `top_leather` (cuir blau fosc amb desgast), `top_doctor_coat` (bata blanca amb taques irregulars), `top_coat_worn` (abric llarg desgastat), `top_sweater` (jersei de trenes masculí / jersei gastat femení), `top_boho` (túnica rústica masculina / brusa de cordons femenina), `top_suit` (jaqueta de vestit retallada a l'alçada del maluc, amb camisa i corbata a dins) i `top_fisherman` (jersei de pescador unisex).
  - **Baix (9):** `bottom_trousers`, `bottom_jeans`, `bottom_workpants`, `bottom_militar` (camuflatge fi), `bottom_jeans_torn` (estrips horitzontals als genolls i la cuixa), `bottom_shorts` (pantalons de càrrega retallats a l'alçada del genoll), `bottom_trousers_alt` (pantalons de carrer masculins / ajustats femenins), `bottom_jeans_alt` (texans clàssics/ajustats) i `bottom_shorts_jeans` (texans curts).
  - Les peces obertes (`top_doctor_coat`, `top_coat_worn`) inclouen dins el mateix GLB una malla extra `InnerShirt` amb samarreta interior a tot color perquè el pit no quedi descobert; la cobertura `Hide_*` és la unió de les dues malles. Les peces noves poden portar textura pròpia per gènere (`top_sweater_male/female`, `top_boho_male/female`, `top_suit_male/female`, `bottom_trousers_alt_male/female`, `bottom_jeans_alt_male/female`).
- `assets/models/characters/skins/male/m_0..5.jpg` i `skins/female/f_0..5.jpg` (2048×2048) amb `_n.jpg` (1024×1024): 6 tons de pell reals per gènere (molt clara, clara, oliva, morena, fosca i molt fosca; `generate_skin_tones.py`). Les variants envellides `{m,f}_0..5_old.jpg` (+ `_old_n.jpg`) afegeixen arrugues (front, potes de gall, sota els ulls, solc nasogenià i boca) i taques d'edat; les capes `scar_{cheek,brow,chin}.png` (+ `_n.png`) són cicatrius transparents en espai UV de cada gènere; `skins/hair/*_n.png` són els 20 mapes de normals de cabells/barbes/celles. Tot això ho generen `generate_skin_tones.py`, `generate_aging_textures.py` i `generate_hair_normals.py` a partir de les malles base.
- `assets/models/characters_source/`: `build_characters.py`, `face_shapes.py`, `generate_aging_textures.py`, `generate_skin_tones.py`, `generate_hair_normals.py`, `prepare_makehuman_textures.py`, `postprocess_glb.py`, `README.md`, `opt_textures/` (87 fitxers: difuses/normals de roba i base, textures de cabell i barbes) i `.gdignore`.
- Tots els `.glb.import` tenen `gltf/embedded_image_handling=2` (Basis Universal): els GLB són autocontinguts i no deixen textures soltes a `characters/`. Total del directori de personatges: **~118 MB** (48 GLB ~99,6 MB + `skins/` ~21,1 MB amb 12 difuses de pell, 12 normals, 12 difuses envellides, 12 normals envellides, 12 cicatrius i atles de cabell i normals de celles + `.import`).

## Esquelet i animacions

- Rig `game_engine` de MPFB2: 53 ossos, amb mans i dits complets. Les peces de roba tenen el mateix esquelet que el cos, i `ModularCharacter` les hi enganxa directament: segueixen exactament les animacions sense copiar cap pose.
- `Idle` (90 fotogrames a 30 fps = 3 s, clau cada 3 fotogrames i bucle exacte al 91): contrapposto estàtic amb el pes a l'esquerra i el genoll dret relaxat (peus clavats a terra), respiració i balanceig molt subtils de columna, clatell i cap, braços relaxats amb els colzes fluixos i dits plegats suaument (plegat natural, no oberts i rectes). El canell queda separat del cos i de la roba; l'obertura del braç i la flexió del colze són paràmetres per gènere (`IDLE_ARM_POSE`).
- `Walk` (30 fotogrames a 30 fps = 1 s, clau cada 2 fotogrames): cames ±0,50 rad, genolls `0,10 + 0,72·max(0, cos)^1,3`, braços oposats ±0,34 rad amb el colze una mica més plegat quan el braç va endavant, maluc amb oscil·lació lateral i vertical, columna amb contra-rotació. L'obertura lateral dels braços (`WALK_ARM_POSE`, per gènere) i el plegat de dits eviten que les mans passin per dins dels malucs o de la jaqueta/abric en qualsevol fase.
- Marges verificats a Blender amb les 16 peces de roba originals dels dos gèneres: 0 interseccions mà-roba a `Idle` i `Walk`; distància mínima mà-roba ≥ 2,0 cm i mà-cos ≥ 3,3 cm. La superposició de malla queda limitada a la zona de l'aixella (pell del braç contra el tors) per la deformació d'espatlla. Les 7 malles noves mantenen el mateix pipeline d'offset i de poses, però encara no tenen una auditoria geomètrica específica a Blender.
- Els clips es marquen `Animation.LOOP_LINEAR` en carregar-los a `ModularCharacter`; `NPC._animate` accelera `Walk` segons la velocitat.
- **Capa procedural (`CharacterAnimator`, `scripts/character_animator.gd`):** a sobre dels clips `Idle`/`Walk`, `ModularCharacter` aplica cada fotograma (amb `process_priority = 100`, després de l'`AnimationPlayer`) una capa de rotacions globals per os amb `set_bone_global_pose_override`, relativa a la pose de referència `Idle` capturada en fer `bind()`. Les poses es barregen suaument (`slerp`) i la roba modular en copia la pose efectiva. Accions suportades: **parlar** (cap, coll, tors i gest de mà dreta; l'activa `NPC.set_speaking()` des de `DialogueManager.dialogue_started`/`dialogue_ended`, les línies de proximitat i `NPCConversationDirector`, que alterna qui parla a cada línia), **apuntar** amb arma a distància (braç dret estès, esquerre de suport), **guarda de combat** (punys de boxa o arma cos a cos), **cop de puny** alternat esquerre/dret, **brandament** cos a cos, **retrocés de tret**, **reacció en rebre mal** (contundent, tret o elèctrica amb tremolor) i **mort progressiva** (genolls que cedeixen, tors que es plega, braços flàccids i convulsions opcionals; `set_dead_pose()` fixa la pose final dels cadàvers persistents). Les armes d'NPC es munten amb `NpcWeaponLibrary` (`scripts/npc_weapon_library.gd`, models HERO de `HeroWeaponLibrary` més un ganivet propi per a en Jonatan) i es pengen de l'os `hand_r`; `NpcCombat` (`scripts/npc_combat.gd`) gestiona el so de l'arma amb `WeaponAudio`, el flaix de boca de canó i la traça del projectil.

## Roba interior, capes i cobertura del cos (anti-clipping)

- **Roba interior generada:** es duplica el cos MakeHuman, se subdivideix una vegada, es tallen samarreta de tirants (fins `neck_01 - 0,045` escalat) i calçotets (fins `waist_z - 0,028` / `thigh - 0,182` escalat), se suavitza la vora (26 iteracions), es projecta amb BVH sobre la pell amb 2,8–3,2 mm de separació i se solidifica 2,8 mm. Material `PbrShaderMaterial` amb `fabric030` en espai objecte. Quan es porta una peça de dalt/baix, la roba interior corresponent s'amaga; en treure-la torna a aparèixer.
- **Cobertura (`Hide_*`):** durant la construcció de cada peça de roba es llancen rajos des dels vèrtexs del cos cap enfora (fins a 12 cm, només si la normal de la roba apunta cap enfora) per marcar la pell coberta. A la base es crea una shape key `Hide_<peça>` que enfonsa 1,8 cm aquells vèrtexs del cos. Quan `ModularCharacter` porta una peça, activa la shape key corresponent (`set_blend_shape_value(index, 1.0)`). Així la pell no traspassa mai la roba en animar-se, fins i tot a mànigues ajustades, pit i cuixes, i el cos queda sencer en treure la roba.
- **Capes sense traspassos:** cada `.mhclo` se subdivideix una vegada (2 a `top_tshirt_torn`), se li apliquen els retocs de forma (forats, estrips, vores esquinçades o retall de pantalons curts) i s'empenta cap enfora amb BVH. Les peces de dalt tenen separació mínima de 16–22 mm (jaquetes i abrics, 20–22 mm) i les de baix 6–7 mm, però a més la part alta dels pantalons (cintura, botons, plecs i passadors) es **comprimeix a un màxim de 9,5 mm** respecte del cos. Així qualsevol peça de dalt queda sempre per fora de qualsevol de baix (per exemple, jersei verd aigua + pantalons negres) sense que la cintura dels pantalons traspassi el teixit.
- **Vestit en capes (`top_suit`):** els vestits sencers de `suits01` es retallen a l'alçada del maluc (`cut_lower`) perquè la peça de dalt sigui només la jaqueta; `push_mesh_outside_keep_layers` desplaça tota la peça el mateix delta perquè camisa i corbata conservin la separació respecte de la jaqueta, i `decimate_mesh` (ratio 0,55) redueix la malla per mantenir el GLB compacte.
- **Estrips i vores:** `_subdivide_faces` subdivideix només les zones de tall (forats, mànigues, faldons i estrips) abans d'esborrar cares, i `_smooth_boundary_loops` arrodoneix totes les vores obertes. `top_tshirt_torn` porta 7 forats petits, màniga esqueixada i vora esfilagarsada; `top_shirt_torn` 6 forats; `top_coat_worn` 4 forats i faldilla esquinçada; `bottom_jeans_torn` 5 estrips horitzontals allargats als genolls i la cuixa.

## Materials i tints

- **Pell (`CharacterMaterialLibrary.skin(tone, gender, age, scar)`):** `StandardMaterial3D` amb `skins/{male,female}/{m,f}_N.jpg` + `_N_n.jpg` (rugositat 0,56, sense SSS per compatibilitat amb els SubViewport transparents). Sis tons reals per gènere calibrats amb `generate_skin_tones.py` (de molt clara a molt fosca); `ModularCharacter` i `CharacterStyleLibrary` en trien un. Si `age >= 2` (Gran) fa servir `{m,f}_N_old.jpg` + `_old_n.jpg` (arrugues i taques d'edat); si `scar` és 1–3 retorna un `ShaderMaterial` amb `shaders/character_skin.gdshader` que barreja la pell amb `scar_{cheek,brow,chin}.png` i el seu normal.
- **Pentinats i barbes (des del 2026-12-29):** els 17 `Hair*` i les 2 `Beard*` ja no són els de MakeHuman. Els genera `characters_source/hair/build_hair.py` amb l'atles `skins/hair/hair_cards.png` (+ `_n`); el color de vèrtex porta l'ombra de capa (R), el to del ble (G) i la posició arrel-punta (B). Les barbes (`beard_styles.py`) porten les sis shape keys de cara, copiades de la pell on neix cada pèl; `ModularCharacter` les aplica amb `FACE_SHAPE_STRENGTH`. El que segueix val per a les celles, i per al tint de tots.
- **Cabells, barbes i celles:** `ShaderMaterial` amb `shaders/character_hair.gdshader` sobre la textura incrustada del GLB (retall alfa a 0,06 cabells / 0,16 barbes / 0,30 celles, doble cara) i el mapa de normals `skins/hair/*_n.png` (`use_normal`, força 1,25 barba/celles i 1,75 cabells). El shader normalitza la lluminositat de la textura original (`HAIR_SOURCE_LUMA` per rol) i aplica el to triat de `HAIR_TONES` (6 tons: blanc, castany, negre, ros, pèl-roig i gris); la barba té el seu propi to (`beard_tone`, per defecte el del cabell, una mica enfosquit).
- **Ulls:** material del GLB amb rugositat 0,06, `metallic_specular 0,65` i `clearcoat` 0,65.
- **Sabates:** material del GLB amb normal map i rugositat 0,48.
- **Roba de teixit:** cada GLB porta difusa neutral grisa (perquè el tint de l'objecte domini) o difusa a tot color per a les peces de rol, i mapa de normals amb trama de teixit; `ModularCharacter` clona el material, aplica `outfit_tint` (barrejat amb `ZonePalette.outfit_tint` de la zona) i doble cara. Rugositat 0,84, `rim` suau 0,12 (`rim_tint` 0,45) i `normal_scale` 1,06.
- **Cuir:** `ItemDef.outfit_finish = &"leather"` (caçadora de l'Alcalde) rebaixa la rugositat a 0,56, apuja l'especular a 0,42, el `rim` a 0,24, activa `clearcoat` 0,18 (rugositat 0,35) i deixa el `normal_scale` a 1,00; la textura blau fosc amb gra, creases i desgast ja va pintada al GLB (tint blanc).
- **Peces a tot color:** les peces amb `outfit_tint = Color.WHITE` (uniforme militar, cuir blau, bates i abrics) no reben el tint de la zona perquè conserven el camuflatge/blanc/blau pintat.

## Pentinats, barbes i perfils de rol (`CharacterStyleLibrary`)

- **Pentinats (índex 0–16):** 0 `HairShort` (Curt), 1 `HairShortAlt` (Curt ondulat), 2 `HairMilitary` (Militar, arran de crani), 3 `HairAfro` (Afro), 4 `HairLong` (Llarg), 5 `HairBob` (Bob), 6 `HairBobSilver` (Bob clàssic), 7 `HairPonytail` (Coleta), 8 `HairBraid` (Trena), 9 `HairSwept` (Curt escombrat, `elvs_grump_hair`), 10 `HairCrest` (Cresta, `elvs_maxwell_hair`), 11 `HairUndercut` (Undercut, `elvs_keylth_hair`), 12 `HairUpdo` (Recollit, `elvs_50s_updo`), 13 `HairWavyBob` (Bob ondulat, `elvs_wavy_bob`), 14 `HairBangsBob` (Bob amb serrell, `elvs_witchy_lil_bob`), 15 `HairBraidBun` (Monyo trenat, `elvs_braid_bun`) i 16 `HairHazel` (Llarg ondulat, `elvs_hazel_hair`). Els homes només en trien de la llista masculina (`[0, 1, 2, 3, 9, 10, 11]`); les dones, de la femenina (`[3, 4, 5, 6, 7, 8, 12, 13, 14, 15, 16]`). Les dones no porten mai barba. Els perfils de rol únics són fixos i no canvien entre reinicis; els genèrics surten d'un seed determinista.
- **Barbes (índex 0–2):** 0 cap, 1 `BeardScruffy`, 2 `BeardFull`; només existeixen a la base masculina i es trien per rol o per hash estable.
- **Edat, forma de cara i cicatriu (`CharacterStyleLibrary`):** `AGE_YOUNG`/`AGE_ADULT`/`AGE_OLD` (0/1/2), `FACE_SHAPES` (`ovalada`, `rodona`, `quadrada`, `punxaguda`, `allargada`, `diamant`) i `SCAR_NONE`/`SCAR_CHEEK`/`SCAR_BROW`/`SCAR_CHIN`. `sanitize_appearance()` garanteix rangs i coherència de gènere (les dones mai no tenen barba). Els perfils grans fan servir pell envellida i cabell/barba blanc (0) o gris (5); el 20 % dels habitants genèrics són grans, les formes de cara varien i alguns tenen cicatriu.
- **Rols fixos:**
  - `doctor_garcia` (i `metge`): home, pell 1, `HairShort`, to fosc, barba plena, `bata_metge` (`top_doctor_coat` amb samarreta interior blau-gris) i `pantalons_grisos`.
  - `alcalde`: home **gran** (pell envellida), pell 1, `HairMilitary`, cabell **blanc**, afaitat, rostre **punxagut**, `jaqueta_cuir_blava` (`top_leather`, acabat cuir) i `pantalons_negres`.
  - `carlos`: home **gran**, pell 3 envellida, `HairMilitary` **gris**, barba curta **grisa**, rostre **quadrat** i **cicatriu a la galta**; uniforme militar (igual que `guarda_vip`, `guarda_despatx`, `guarda` i qualsevol rol `guarda*`/`sargento`, que mantenen el tall militar i la roba camuflada).
  - `pilar`: dona **gran**, pell 0 envellida, `HairUpdo` **blanc** recollit, rostre **rodó**, sense cicatriu; comparteix el model `raso_veina` amb la Remedios però `NPC` prioritza el perfil del `dialogue_id` (`pilar`) si existeix a `ROLE_PROFILES`.
  - `vip_directora` i `empresari`: `jaqueta_vestir` (`top_suit` blau fosc) amb `pantalons_foscos` / `pantalons_negres`.
  - `vandalo_quimic`: `camisa_rustica` (`top_boho`) i `texans_gastats` (`bottom_jeans_alt`).
  - La resta de rols reben un aspecte estable per hash de rol/zona coherent amb el seu gènere; el jugador fa servir `player_profile(gender, nom|origen)` si no tria aspecte, o el perfil exacte de la pantalla de creació.
- **Peces reservades:** `jaqueta_militar`, `pantalons_militars`, `bata_metge` i `jaqueta_cuir_blava` no surten mai als conjunts aleatoris de vianants (`ClothingLibrary.RESTRICTED_ITEMS`).

## Catàleg de roba (`ClothingLibrary`)

- **Dalt (20 objectes):** `camiseta_blanca`, `camiseta_verda` → `top_tshirt`; `camisa_grisa`, `camisa_blava` → `top_shirt`; `jaqueta_marro` («Jaqueta de caputxa») → `top_jacket`; `americana_negra`, `jaqueta_vestir` → `top_suit`; `jersei_teal`, `jersei_rovell` → `top_turtleneck`; `jersei_llana`, `jersei_brut` → `top_sweater`; `jersei_pescador` → `top_fisherman`; `brusa_cordons`, `camisa_rustica` → `top_boho`; `camiseta_estripada` → `top_tshirt_torn`; `camisa_estripada` → `top_shirt_torn`; `abric_desgastat` → `top_coat_worn`; `jaqueta_militar` → `top_militar`; `jaqueta_cuir_blava` → `top_leather`; `bata_metge` → `top_doctor_coat`.
- **Baix (15 objectes):** `pantalons_grisos`, `pantalons_negres` → `bottom_trousers`; `texans_blaus`, `texans_negres` → `bottom_jeans`; `pantalons_feina`, `pantalons_oliva` → `bottom_workpants`; `pantalons_curts`, `pantalons_curts_blaus` → `bottom_shorts`; `texans_estripats` → `bottom_jeans_torn`; `pantalons_militars` → `bottom_militar`; `pantalons_foscos`, `pantalons_bruts` → `bottom_trousers_alt`; `texans_clàssics`, `texans_gastats` → `bottom_jeans_alt`; `pantalons_curts_texans` → `bottom_shorts_jeans`.
- Qualsevol de les 20 peces de dalt es combina amb qualsevol de les 15 de baix (**300 combinacions d'objectes**; 14 malles de dalt × 9 de baix = 126 combinacions de malles) i amb els dos cossos. `ROLE_OUTFITS` assigna conjunts fixos per rol i `default_outfit(role, zone)` en dona de deterministes per la resta.
- Totes les peces declaren `protection` per als 4 tipus de mal (0–5 % les d'inici, Rovell > Plom) i `insulating` quan escau, d'acord amb el sistema d'armadures (`Armor`).
- Les textures de teixit porten brutícia, sutge, desgast i trama pintats; les peces trencades tenen forats, genolls estripats i vores irregulars fets amb bmesh i suavitzats; el camuflatge és de taques fines i el cuir té gra i desgast.

## NPCs i saqueig del cadàver

- `NPC.MODELS` mapeja els 31 rols a `base_male.glb` o `base_female.glb` segons el gènere; `CharacterStyleLibrary.profile_for(role, zone, female_hint)` hi afegeix gènere, to de pell, pentinat, to de cabell, to de barba, forma de cara, edat, cicatriu i conjunt de roba. La zona (llegida de `DecalPass`/`AmbientLife`) tenyeix la roba de teixit (no les peces a tot color).
- En morir, `_spawn_corpse_loot()` posa la peça de dalt i la de baix al davant del botí del `CorpseLoot`. Els senyals `item_taken`/`item_put` de `LootContainer` fan que el cadàver perdi o recuperi la peça; en treure-les, `ModularCharacter` desactiva la cobertura i torna a mostrar la roba interior (el cadàver queda en roba interior). En reconstruir un cadàver persistent, `_sync_corpse_clothing_to_loot()` ajusta el model al botí desat: la roba presa no torna al cos i la deixada s'hi torna a veure.
- **Combat armat dels NPCs:** `NPC` té `combat_weapon` (buit = punys; cos a cos `bat_violencia`/`barra_ferro`/`ganivet`; a distància `pistola_plom`/`pistola_casolana`/`escopeta_rovell`/`arc_voltage`), `ranged_attack_range` (12 m per defecte) i `ranged_hit_chance` (0,85). En tornar-se hostil (`make_hostile`) equipa l'arma visible i posa l'animador en guarda o apuntant; els punys fan cops alternats amb els braços, les armes cos a cos branden en arribar a `attack_range`, i les armes a distància apunten i disparen si el raig fins al pit del jugador és lliure, amb el tipus de mal de l'arma (Plom/Rovell/Voltage) i possible fallada. `NpcWeaponLibrary.ROLE_WEAPONS` assigna armes per defecte (Alcalde `pistola_casolana`, Carlos `pistola_casolana`, Javier `pistola_casolana`, guàrdies `barra_ferro`/`bat_violencia`, Sargento `pistola_plom`, vándalos segons el rol); en Jonatan comença amb `pistola_plom` i `prepare_knife()` el canvia a `ganivet`.

## Jugador i pantalla de personatge

- `GameState` té quatre ranures (`SLOT_WEAPON`, `SLOT_ARMOR`, `SLOT_TOP`, `SLOT_BOTTOM`); `slot_for_def` fa servir `equip_slot` de la roba (`top`/`bottom`). Equipar, desequipar, inventari, guardat i càrrega funcionen amb totes quatre.
- `CharacterScreen` (C) incorpora `CharacterPreview` (SubViewport 3D) amb el `ModularCharacter` del jugador i la roba equipada; s'actualitza amb `equipment_changed` i llegeix l'aspecte de `GameState.character_appearance_profile()`. El mateix `CharacterPreview` té `set_portrait(true)` i `show_profile()` perquè la pantalla de creació (`CharacterCreationScreen` + `CharacterAppearancePanel`) mostri un retrat en directe amb edat, to de pell, forma de cara, pentinat, barba, colors de cabell/barba i cicatriu.

## Braços en primera persona

- **Models:** `assets/models/characters/fp_arms_{male,female}.glb` (2 MB cadascun) són els braços retallats de les bases, subdividits, amb el mateix esquelet, UV i `Hide_top_*`. Els genera `characters_source/build_fp_arms.py`; cal tornar-lo a passar si canvien les bases.
- **Postures:** `hero_extra_source/build_weapon_grips.py` acosta el palmell a l'empunyadura de cada arma i plega cada dit fins que toca la malla. Desa `hero_extra/weapon_grips.json`. En afegir una arma o canviar-ne l'empunyadura, s'hi posa la fila a `GRIPS` i es torna a passar (un minut totes; `--preview=DIR` en desa imatges). `test_first_person_arms.gd` comprova que cap canell no quedi massa doblegat, tampoc recarregant: si falla amb una arma nova, cal girar-ne la mà al generador o moure l'espatlla a `FirstPersonArms`.
- **Al joc:** `FirstPersonArms` resol colze i espatlla, retalla les mànigues de la peça equipada (la primera vegada que es posa costa entre 50 i 160 ms, amb l'inventari obert) i mou el gallet; `FirstPersonReload` porta la recàrrega. Costa uns 10 µs per fotograma.
- **Captures:** `tools/weapon_showroom.gd` accepta `--roba`, `--pell` i `--genere`, i les vistes `recarrega20`..`recarrega90`.

## Unificació d'armes, fons i paleta

- `WeaponModelLibrary` és una façana de `HeroWeaponLibrary`; totes les armes fan servir models HERO de Blender i el PSX Mega Pack s'ha retirat.
- `assets/Test` renombrat a `assets/Production`; retirats `Characters_psx_1.2`, `NewCharacters` i `PSX Mega Pack`.
- `ZonePalette`: 6 colors per a les 15 zones (amb el Camp dels Vàndalos) aplicats a llums (`AmbientLife`), decals (`DecalPass`) i tints de roba (`outfit_tint`).
- Fons de càrrega: només les 15 captures reals 1920×1080 de `assets/Backgrounds/Captures/`.

## Proves (`tests/test_asset_phase_e.gd`, `test_character_clothing.gd` i `test_armor.gd`)

- Paleta de zones, renombrat i neteja de packs, fons de càrrega, armes HERO, catàleg de roba, equipament del jugador, cadàver d'NPC, previsualització del personatge.
- Sis tons de pell per gènere i overrides de materials (pell, cabells amb retall alfa, celles, ulls, roba amb textura i tint); shape keys `Hide_*` i visibilitat de la roba interior en equipar/treure; 48 GLB autocontinguts amb `embedded_image_handling=2` i <100 MB (~98,0 MB); animacions `Idle`/`Walk` en bucle que mouen esquelet i la roba segueix la pose del cos; els canells queden a ≥ 0,24 m del centre de la pelvis durant tot `Idle` i `Walk` en tots dos gèneres (regressió de mans incrustades al cos).
- Perfils de rol i coherència de gènere (Doctor Garcia home amb bata; Alcalde amb tall militar i cuir blau; tots els guàrdies amb uniforme militar; homes sense pentinats femenins; dones sense barba); peces noves, acabat de cuir, samarretes interiors i peces a tot color sense tint de zona; visibilitat de barbes i pentinat militar.
- `test_character_clothing.gd` (5 proves): 7 malles noves amb esquelet, textura i normals; 11 objectes nous amb protecció coherent; conjunts de rol i pools post-apocalíptiques; cobertura `Hide_*` i canvi de roba amb material rim/sheen; existència de les textures noves i renovades i marques del pipeline.
- `test_armor.gd` comprova que les 35 peces del catàleg declaren protecció dels 4 tipus de mal, el límit de Voltage sense aïllament i la resta de regles d'armadura.
- `test_npc.gd` actualitzat a l'esquelet `game_engine` (ossos `upperarm_l`/`hand_l`) i al marge d'espatlla més ample dels homes.

## Límits coneguts

- Els personatges són humans MakeHuman realistes de joc AA (no escaneig fotogramètric ni AAA cinematogràfic); el rostre és la malla base de MakeHuman amb targets facials, textures de pell reals i barbes/pentinats, sense morph targets facials ni visemes.
- La roba no té simulació de tela (és rígida per ossos); la cobertura del cos s'aconsegueix amb shape keys, no amb deformació de teixit. La trama dels teixits és textura PBR pintada (difusa + normal), no una simulació de fibres.
- Els packs de MakeHuman no es versionen; per reconstruir els GLB cal descarregar-los (vegeu `characters_source/README.md`). Els assets CC-BY (`shirts02`, `pants02` i els de punkduck) requereixen atribució a Elvaerwyn, Mindfront i punkduck, i a MakeHuman Community.
- Només hi ha dos cossos base (masculí i femení) amb una alçada i complexió cadascun; la varietat ve de les pells pròpies de cada gènere, els 17 pentinats, les 2 barbes, les 23 malles de roba, els 35 objectes, els tints i els perfils de rol.
- Les 7 malles noves no tenen encara l'auditoria geomètrica específica mà-roba a Blender (`Idle`/`Walk`) que sí que tenen les 16 originals.
