---
tags: [il·luminació, qualitat, fase-f]
---

# Il·luminació avançada (Fase F)

Tancament de la **Fase F — il·luminació avançada** del pla de qualitat
d'assets. El sistema viu a `scripts/advanced_lighting.gd` (`AdvancedLighting`),
`scripts/light_projector_library.gd` (`LightProjectorLibrary`),
`scripts/hdr_emissives.gd` (`HdrEmissives`) i `scripts/game_settings.gd`, amb
una eina de cuit `tools/bake_voxel_gi.gd`.

> [!note] Fase 3 gràfica (2026-12-29)
> La llum d'exterior surt de `scripts/outdoor_light.gd` i la dels interiors la
> modela `scripts/interior_light.gd` (caiguda real dels llums de farciment).
> Vegeu el [[Changelog]] i *Cicle de dia i nit* a [[Mecàniques del joc]].

## 1. VoxelGI als mons estàtics

- **Límit de llums:** Godot només en fa servir uns 32 per `VoxelGI`, per ordre
  d'arribada. `LightBudget` en tria 28 (`MAX_GI_LIGHTS`) i `requeue_gi()` els
  posa els primers uns fotogrames després de carregar.

- Cada escena de joc té un node `AdvancedLighting` amb la seva `zone`.
- Per als **16 interiors estàtics** (mansió, hospital, església, ajuntament,
  motel, casa ranchera, catacumbes, clavegueram, búnquer, les tres fàbriques,
  l'Hospital de la Caritat, El Coso, l'Embaixada de la CdE i l'Almacén de la
  Estación) carrega `assets/lighting/voxel_gi/<zone>.res`, un `VoxelGIData`
  cuit amb GPU real (2 rebots, `interior = true`, `energy = 1.0`,
  `dynamic_range = 4.0`).
- Les caixes i subdivisions són a `AdvancedLighting.GI_CONFIG` (índex 0 = 64,
  1 = 128). Les dades es regeneren amb:

  ```powershell
  godot --path fib --script res://tools/bake_voxel_gi.gd
  ```

  (Cal executar-ho **sense `--headless`**; el renderitzador dummy no té baker.)
- Els exteriors (El Raso, platja i camp dels vàndalos) no porten VoxelGI: el
  sol és dinàmic i el volum seria massa gran.
- **LightmapGI:** Godot 4.6 no exposa cap API d'script per coure'l i els mons
  es munten en temps d'execució amb `StaticBatcher` (sense UV2). Per això es va
  triar VoxelGI; `GameSettings` ja amaga/mostra qualsevol `LightmapGI` segons el
  preset per si algun dia s'hi afegeix una escena pre-cuita.
- El VoxelGI s'activa a Alt i Ultra i s'amaga a Baix i Mitjà.

## 2. FogVolume per a feixos de llum

`AdvancedLighting.SHAFTS` defineix, per a cada zona, feixos entre dos punts
(`from` → `to`) amb amplada, densitat, rol de `ZonePalette` i emissió. Es
converteixen en `FogVolume` amb `FogMaterial` (`density`, `albedo`, `emission`,
`edge_fade = 0.55`) mitjançant `AdvancedLighting.make_shaft()`.

Exemples: oculi i vitralls de l'església, claraboies de les fàbriques, sales
quirúrgiques i finestres de l'hospital, reixes i conductes del clavegueram,
làmpades del motel, atri de l'ajuntament, focus del búnquer, fanals d'El Raso,
far i foguera de la platja i foguera/torxes del camp. Amb la boira volumètrica
desactivada (Baix) els `FogVolume` s'amaguen.

## 3. Projectors focals (`light_projector`)

`LightProjectorLibrary` genera 16 màscares procedurals de 96×96 (blanc = llum,
negre = ombra) i les guarda a la memòria cau:

`flashlight`, `window`, `rose`, `skylight`, `stained`, `barn`, `surgical`,
`grate`, `vent`, `industrial`, `street`, `lighthouse`, `torch`,
`emergency`, `deco` i `slit`.

- Els builders apliquen el projector que els pertoca als seus focus: oculi
  (`rose`), claraboia (`skylight`), vitralls (`stained`), altar (`barn`),
  quiròfan (`surgical`), focus Art Deco (`deco`/`window`), clavegueram
  (`grate`/`vent`), catacumbes (`slit`) i llanterna del jugador (`flashlight`).
- `AdvancedLighting` dona projector a qualsevol `SpotLight3D` que encara no en
  tingui (segons la zona o el nom) i afegeix llums focals amb projector a les
  zones que no en tenien: motel, ajuntament, casa ranchera, búnquer, fàbriques,
  El Raso, far de la platja (`lighthouse`, abast 95 m) i camp dels vàndalos.

## 4. SSR al preset Alt

`GameSettings.QUALITY_PRESETS` activa `ssr` a **Alt** (28 passos, `fade_in`
0,12, `fade_out` 1,6, `depth_tolerance` 0,35) i **Ultra** (56 passos). Baix i
Mitjà el mantenen desactivat. Així l'`ssr_enabled = true` de `main.tscn` ja no
queda trepitjat i els terres molls, el marbre, l'aigua del clavegueram i la
sorral humida de la platja tenen reflexos sense el cost d'Ultra.

## 5. Calibratge de bloom i emissius HDR

Cada preset defineix:

| Preset | `glow_intensity` | `glow_bloom` | `glow_hdr_threshold` | `glow_hdr_scale` | `emissive_scale` |
| --- | --- | --- | --- | --- | --- |
| Baix | 0,24 | 0,030 | 1,40 | 1,0 | 0,82 |
| Mitjà | 0,30 | 0,045 | 1,28 | 1,5 | 0,92 |
| Alt | 0,34 | 0,055 | 1,15 | 2,0 | 1,0 |
| Ultra | 0,38 | 0,070 | 1,05 | 2,5 | 1,0 |

`GameSettings._apply_environment_quality()` aplica aquests valors a
l'`Environment` (amb `glow_blend_mode = ADDITIVE`). `HdrEmissives` recorre
l'escena i escala l'energia dels materials emissius (`StandardMaterial3D` i la
uniform `intensity` de la flama del camp) guardant la base al metacamp
`fib_emission_base`, amb un límit HDR de 6,0 i sense acumular escalats entre
canvis de preset. Els scripts que animen l'emissió (llums que parpelleguen,
llums de lent, ulls dels enemics i Inhibidor) miren `HdrEmissives.scale`.

## Fitxers clau

- `fib/scripts/advanced_lighting.gd` — configuració per zona, VoxelGI, feixos
  (`FogVolume`) i llums focals/projectors.
- `fib/scripts/light_projector_library.gd` — màscares procedurals.
- `fib/scripts/hdr_emissives.gd` — calibratge HDR.
- `fib/scripts/game_settings.gd` — presets, SSR, bloom, GI i visibilitat.
- `fib/scripts/flickering_omni.gd`, `fib/scripts/flickering_light.gd`,
  `fib/scripts/bunker_world.gd`, `fib/scripts/enemy.gd` — ús de l'escala HDR.
- `fib/scripts/church_shell.gd`, `catacumbes_world.gd`, `clavegueram_props.gd`,
  `hospital_props.gd`, `art_deco_builder.gd`, `player.gd` — projectors dels
  focus existents.
- `fib/scenes/*.tscn` (les 15 escenes originals i les de Ciudad Caos) — node
  `AdvancedLighting`.
- `fib/assets/lighting/voxel_gi/*.res` i `fib/assets/lighting/README.md` —
  dades cuites i documentació del cuit.
- `fib/tools/bake_voxel_gi.gd` — eina de cuit amb GPU.
- `fib/tests/test_lighting_phase_f.gd`, `fib/tests/test_phase4_performance.gd`
  — proves.
