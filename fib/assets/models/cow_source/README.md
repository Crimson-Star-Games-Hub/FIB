# Vaca de la casa ranchera (Blender + PBR)

Modelació procedural, esquelet i animacions de la **vaca** de la casa ranchera de Paco, fets amb **Blender 5.2.3** i Python (bpy). El GLB final és a `../creatures/cow.glb` i el controlen `scripts/ranch_cow_model.gd` (`RanchCowModel`) i `scripts/ranch_cow.gd` (`RanchCow`).

## Origen i llicència

- **Geometria, esquelet i animacions:** 100 % procedurals amb `build_cow.py`; cap model, esquelet ni animació de tercers.
- **Textures PBR:** generades amb `prepare_cow_textures.py` (Pillow + numpy) i incrustades dins el GLB; cap textura externa ni CC-BY.
- Ús dins el projecte FIB (casa ranchera d'El Raso).

## Fitxers

- `build_cow.py` — modela els volums, els uneix amb un **Remesh Voxel**, fa el *smooth* i el *decimate*, afegeix els detalls (cua, floc, braguer, mugrons, orelles, banyes, ulls, parpelles, narius i peülles), munta l'armadura de 22 ossos, assigna pesos explícits i exporta `../creatures/cow.glb` (**28.260 triangles, 5 materials, 2,31 MB**).
- `prepare_cow_textures.py` — genera a `opt_textures/` les textures de difusa, normals i rugositat de la pell (1024×1024, **periòdica/sense costura**, blanca amb 42 taques marrons de mides i vores orgàniques, pèl fi i brutícia), banya, peülla, ubra (256×256) i l'ull (64×64), **13 fitxers** (~0,2 MB).
- `opt_textures/` — textures PBR generades.
- `../creatures/cow.glb` — GLB final amb esquelet, 4 animacions i 13 imatges incrustades (`.import` amb `gltf/embedded_image_handling=2`).

## Construcció

```bash
python prepare_cow_textures.py
blender --background --factory-startup --python build_cow.py
godot --headless --path ../../.. --import
```

Si l'importació extreu imatges soltes a `../creatures/` perquè el `.import` s'ha creat amb el valor per defecte `1`, cal posar `gltf/embedded_image_handling=2`, esborrar els `.jpg`/`.png` extrets i tornar a importar (igual que amb el gos mutant).

## Model i esquelet

- La vaca fa **0,81 m d'ample**, **1,66 m d'alçada** fins a les banyes i **2,72 m de llarg** (morro-cua); en joc s'escala a **0,95** (`RanchCowModel.MODEL_SCALE`).
- El cap mira cap a **+Y de Blender**, que en exportar és **−Z de Godot**: no cal girar el model.
- **Superfície contínua (Remesh Voxel):** el tronc, el coll, el cap, el morro, les potes, les espatlles, les anques, el pit, la papada, la mandíbula i l'arrel de la cua es construeixen com a volums tancats (lofts de secció el·líptica i el·lipsoides de múscul) i es **fusionen amb un Remesh Voxel de 0,018 m**, seguit de `Smooth` (5 iteracions) i `Decimate` fins a ~22.000 triangles a la base. Això elimina costures, taps i pegats rodons/ovalats de primitives: les potes brollen suaument del tronc, el coll s'afina i la cua surt d'una arrel integrada. Després es fa un segon `Smooth` suau i s'assigna el material `MAT_CowHide` a tota la base.
- **Detalls orgànics a part:** la cua és un loft corbat i prim que s'aprima cap avall; el floc és un manyoc central allargat amb **26 brins fins corbats** (no un oval); el braguer és un loft lobulat amb quatre mugrons corbs i arrodonits; les orelles són fulles gruixudes (pell a fora, rosat a dins); les banyes són tubs corbs en set punts; els ulls són ametlles fosques marrons encastades amb parpelles fines de pell; els narius són dues **fenedures corbes i fines** damunt del morro; cada peülla és un parell d'**ungles en falca** (superel·lipse arrodonida, més estretes a dalt i separades per la cleft).
- **UV i textures:** la pell (`MAT_CowHide`) fa servir una textura **periòdica** generada amb soroll FFT i taques amb repetició implícita; a Godot `RanchCowModel` activa `uv1_triplanar` en espai local (`uv1_scale = 0,38`, `uv1_offset = (0,12; 0,10; 0,12)`), de manera que les taques flueixen per tot el cos, la cua, les orelles i les potes sense costures d'UV. Els detalls petits fan servir projecció de caixa.
- **22 ossos:** `Root`, `Spine`, `Chest`, `Neck`, `Head`, `EarL`, `EarR`, `Tail1`–`Tail3` i tres ossos per pota (`*_Upper`, `*_Lower`, `*_Hoof`) per a `FL`, `FR`, `RL` i `RR`.
- Els pesos són explícits per vèrtex: a la base fusionada es reparteixen entre `Spine`→`Chest`→`Neck`→`Head` segons la posició Y i entre els ossos de la pota més propera segons la distància horitzontal i l'alçada (amb transició suau espatlla/anca, genoll i grossa); la cua té tres trams amb transició pròpia, el braguer i els mugrons pengen de `Spine`, i orelles/banyes/ulls/narius/parpelles de `Head` o `EarL`/`EarR`.

## Animacions

| Acció | Durada | Mode | Contingut |
| --- | ---: | --- | --- |
| `Idle` | 4,0 s | bucle | respiració, balanceig del cos, mirades del cap, rams de cua i orelles |
| `Walk` | 1,6 s | bucle | pas lent de vaca en quatre temps (RL, FL, RR, FR) amb rebot del tronc i balanceig de cua |
| `Graze` | 5,0 s | bucle | baixa el cap, pasta i mastega (cap, orelles i cua) i el torna a pujar |
| `Death` | 2,6 s | un sol cop | tambaleig, potes que es dobleguen i caiguda de costat fins a quedar a terra amb el cap i la cua repenjats |

`RanchCowModel` marca `Idle`, `Walk` i `Graze` en bucle (i `Death` sense bucle), comença en `Idle` i exposa `play_idle()`, `play_walk(speed)`, `play_graze()`, `play_death()`, `show_death_pose()` i `is_dead()`. En acabar `Death` la pose final queda pausada a terra.

## Integració a Godot

- `RanchCowModel` (`scripts/ranch_cow_model.gd`) carrega el GLB, activa les ombres i ajusta els materials `StandardMaterial3D` incrustats: filtre anisotròpic, mapa de normals actiu i **triplanar a `MAT_CowHide`** perquè la pell periòdica no tingui costures.
- `RanchCow` (`scripts/ranch_cow.gd`) és un `CharacterBody3D` amb càpsula de col·lisió que pasta, camina i s'atura dins del clos de la casa ranchera (`pen_center` + `pen_half`), amb una màquina d'estats `IDLE`/`WALK`/`GRAZE`/`DEAD` i objectiu de passeig dins del rectangle amb marge `PEN_MARGIN`. `die()` atura la vaca i reprodueix `Death`; no és un enemic ni dona botí.
- La vaca es col·loca al clos de `RasoRanch` (`scripts/raso_ranch.gd`) a `COW_START_POSITION`, amb el rodal de `pen_center`/`pen_half` dins la tanca.
