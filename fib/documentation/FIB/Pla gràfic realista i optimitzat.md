---
tags: [pla, grafics, rendiment, qualitat]
---

# Pla gràfic realista i optimitzat

> **Estat:** proposta del 2026-12-29. Res d'aquest document no està implementat. Continua les fases A–F de qualitat d'assets i la Fase 4 del [[Pla de qualitat i polit]].

## 1. Objectiu

Imatge realista i coherent, amb el nivell de detall d'un joc comercial en primera persona, i fluida també en GPU integrada. Amb 23 escenes jugables, no és viable tenir densitat AAA a tot arreu: es fa una zona pilot fins al nivell final i se n'extreu el mètode per a la resta.

| Maquinari | Preset | Objectiu a 1080p |
| --- | --- | --- |
| Integrada (Intel Arc 140T) | Mitjà + FSR2 | 60 FPS (≤ 16 ms de GPU) |
| Mitjana (GTX 1660 Ti) | Alt | 60 FPS |
| Alta | Ultra | 60 FPS amb GI i ombres màximes |

## 2. Què hi ha avui

Mesurat a 1920×1080, preset Alt, D3D12, Intel Arc 140T, càmera fixa:

| Escena | FPS | GPU | Draw calls | Triangles | VRAM |
| --- | ---: | ---: | ---: | ---: | ---: |
| Mansió | 14,6 | 65 ms | 1.578 | 6,03 M | 2,2 GB |
| El Raso, plaça | 21,2 | 44 ms | 1.160 | 1,87 M | 2,9 GB |
| Hospital | 23,3 | 40 ms | 523 | 1,57 M | 2,7 GB |
| El Raso, carrer | 25,6 | 36 ms | 1.008 | 1,88 M | 2,9 GB |
| El Ensanche | 31,7 | 29 ms | 638 | 1,33 M | 1,8 GB |
| Església | 33,0 | 28 ms | 439 | 0,98 M | 2,1 GB |
| Platja | peta | — | — | — | — |

El límit és la GPU. Els temps absoluts varien entre execucions (la mansió ha donat 46 i 65 ms); valen com a ordre de magnitud. La primera càrrega d'El Raso, amb la memòria cau de shaders buida, ha trigat 39 s.

Cost aproximat per efecte:

| Canvi | Mansió (base 46 ms) | El Raso (base 31–36 ms) |
| --- | ---: | ---: |
| Treure SSAO | −7 ms | −6 ms |
| Treure SSR | −2 ms | −1,5 ms |
| FSR2 al 67 % | −13 ms | −6 ms |
| FSR2 al 50 % | −19 ms | −9 ms |
| Materials per il·luminació blanca | no mesurat | −2 a −4 ms |

### Per què es veu mediocre

1. **Escala i relleu dels materials.** El guix sembla paper d'alumini arrugat, l'asfalt sembla lava i el sòl del bosc sembla aigua. Els mapes de normals són massa forts i massa grans.
2. **Geometria massa simple a l'entorn.** La mediana dels 527 GLB és de 2.540 triangles: una casa de dues plantes en té 3.956 i un fanal d'El Raso 396. En canvi, una jaqueta en té 78.000 (el cos, 22.000). Correcció: la xifra inicial de 250.000 per cos sumava tots els pentinats, i només se'n dibuixa un.
3. **Il·luminació plana.** Llum ambiental uniforme (1,45–1,55 als interiors), poques ombres de contacte i boira marró que iguala els plans.
4. **Repetició i errors visibles.** Rajoles gegants, lliteres amb les rodes separades, pedaços d'asfalt com a tires planes, tapa de claveguera sobre una llosa que sura.
5. **Vegetació.** Capçades blanquinoses i de cartró; les 15 textures del bosc no tenen compressió VRAM ni mipmaps.
6. **Personatges.** La pell travessa la roba, no hi ha dispersió subsuperficial i les 80 textures de pell i cabell tampoc no tenen compressió ni mipmaps.
7. **Interfície.** Cap font pròpia (surt la de Godot), menú sobre negre pla, requadres iguals a tot arreu, diàleg centrat que tapa el personatge i text d'ajuda permanent.

### Problemes tècnics trobats

- **Crash de GPU a la platja** (`0x887a0005`, dispositiu perdut) a qualsevol preset en aquest PC. Amb només `BoscPlatja` visible peta; amagant-lo, funciona. La vista del bosc d'El Raso també ha petat amb D3D12, però no amb Vulkan. **Resolt (2026-12-29):** el driver d'Intel penja la GPU amb D3D12 en dibuixar les fulles amb retall alfa. El projecte ara usa Vulkan.
- **`StaticBatcher` perd els LOD:** fusiona amb `SurfaceTool` i no en genera de nous, tot i que els GLB s'importen amb LOD.
- **Cap oclusor** a tot el joc.
- **Presets Baix i Mitjà** escalen amb bilineal, no amb FSR.

## 3. Fases

### Fase 0 — Estabilitat i mesura

- [x] Crash del bosc: 0 de 5 execucions sobrevivien amb D3D12 i 5 de 5 amb Vulkan, amb el mateix bosc. `project.godot` passa a Vulkan.
- [x] Eina de mesura: `tools/benchmark_gpu.gd` (vistes fixes, temps de GPU i captures).
- **Fet quan:** totes les escenes carreguen i es recorren sense errors de GPU. Comprovat amb Vulkan a les vistes del benchmark; falta recórrer-les totes jugant.

### Fase 1 — Rendiment

- [x] FSR2 als presets Baix (50 %), Mitjà (59 %) i Alt (67 %); SSAO de qualitat reduïda. Pendent: selector propi a opcions.
- [x] LOD als lots de `StaticBatcher`; les malles de més de 3.000 triangles no es fusionen i conserven els seus LOD.
- [x] Oclusors automàtics als interiors (`StaticOccluder`). `visibility_range` als props de menys d'1 m i als detalls de la cara.
- [ ] Personatges: amagar-los tots canvia la GPU entre −4 i +7 ms (dins del soroll), així que retallar-ne les malles no és prioritari. Queda el clipping de la pell, a la Fase 5.
- [x] Ombres: mida dels atles, màxim de llums amb ombra i distància d'esvaïment per preset (`LightBudget`).
- [x] Selector d'escalat FSR2 a les opcions de vídeo.
- [x] Compressió VRAM i mipmaps per a bosc, pell i cabell (95 textures).
- [x] Shader baker activat a `export_presets.cfg`. Provat amb un paquet `.pck` real: cal exportar amb finestra, perquè amb `--headless` no precompila res. Pendent: l'`.exe` complet, que necessita les plantilles d'exportació.
- **Fet quan:** la mansió i El Raso baixen de 16 ms de GPU a Mitjà en aquest PC. **No assolit:** 22–29 ms a Mitjà. L'objectiu principal passa a ser un PC de joc de gamma mitjana-baixa amb GPU dedicada, encara sense mesurar.

Mesures finals (1080p, Intel Arc 140T, Vulkan, GPU en ms; varien entre execucions):

| Vista | Alt abans | Mitjà ara | Alt ara |
| --- | --- | --- | --- |
| Mansió | 65 | 28 | 35 |
| Plaça d'El Raso | 44 | 24 | 25 |
| Carrer d'El Raso | 36 | 23 | 25 |
| Hospital | 40 | 22–23 | 26 |
| Església | 28 | 11 | 16 |
| Bosc d'El Raso | — | 22 | 23 |
| Platja | es penjava | 22 | 24 |

### Fase 2 — Materials i shaders

- [x] *(Fet: sala de mostra `tools/material_showroom.gd`, rugositat i relleu de guixos i formigons, asfalt, rajoles, terrenys, fustes, metalls i vidres.)* Calibrar tots els materials en una escena de mostra: mida real en metres, força de normals, rugositat i albedo físicament plausibles.
- [x] *(Fet: només llegeix les projeccions que pesen, −3 a −8 % de GPU, i hi ha una variant lleugera per a Baix, −5 % a la mansió i 0 % a El Raso. La variant per distància es va provar i no guanyava res.)* Dividir `hero_pbr.gdshader` en variants: completa a prop, simple lluny i a Baix. Avui fa unes 12 lectures de textura per píxel.
- [x] *(Fet.)* Barreja de capes per màscara (guix–maó, asfalt–terra), bassals localitzats i vidre decent.
- [x] Pell amb dispersió subsuperficial; fulles amb translucidesa i normals esfèriques.

### Fase 3 — Il·luminació i imatge

- [x] *(Fet amb llums i ambient; el VoxelGI cuit no s'ha refet i les sondes no han canviat.)* Interiors: baixar l'ambient i deixar que la llum surti de finestres i làmpades; revisar VoxelGI i sondes per sala.
- [x] *(Boira per distància; la d'alçada, a zero. Les ombres de contacte són l'SSAO.)* Exteriors: sol i cel coherents, ombres de contacte, i boira per distància i alçada en lloc del vel marró.
- [x] *(Es queda ACES. Sense LUT: l'ajust de contrast i saturació ja fa la feina.)* Comparar AgX i ACES, exposició per zona i etalonatge amb LUT.
- [x] Vinyeta i gra més suaus. El filtre retro es queda com a opció, desactivat.

### Fase 4 — Zona pilot: plaça i carrer major d'El Raso

- [x] *(Als costats de les cases; el davant ja tenia balcó i marcs. L'església, l'hospital, el motel, l'Ajuntament, les fàbriques, les cases, les portes, el mercat i els contenidors s'han refet després, el mateix 2026-12-30.)* Façanes modulars amb gruix real: marcs, ampits, persianes, canalons, cables i balcons.
- [x] Terra: vorades, panots de mida real, asfalt apedaçat i runa que assenti els objectes.
- [x] *(Les herbes són les que ja teníem.)* Props principals refets (cotxe, fanal, banc, parada, tapa) i vegetació nova.
- [ ] *(Pendent: cal permís per descarregar-la. La runa és de Blender.)* Fotogrametria CC0 per a roca, runa i troncs; Blender per a la resta.
- [x] *(2026-12-30)* Ampliació a tot El Raso: models, terres, façanes i herba.
- [x] *(2026-12-30. Es manté la planta. Els mobles i l'equipament també s'han refet el mateix dia.)* Interiors: les sis cases dels veïns i l'hospital, amb parets, terres, sostres, portes i finestres nous.
- [x] *(2026-12-30. Es manté la planta.)* Interiors de l'església, l'Ajuntament i el motel, i mercat de la gasolinera: estructura, acabats, mobles i gènere nous.
- [x] *(2026-12-30. Es manté la planta.)* Mansió de la introducció: obra, acabats, mobles i llums nous.
- [x] *(2026-12-30. Es manté la planta. A Mitjà, 1600×900: 103, 89 i 105 FPS en aquest portàtil.)* Interiors de les tres fàbriques: obra, acabats, llum de dia i maquinària.
- [x] *(2026-12-30. Es manté la planta. A Mitjà, 1600×900: 123 FPS en aquest portàtil.)* Catacumbes: voltes, arcs, nínxols excavats, ossos i sarcòfags.
- [x] *(2026-12-30. Es manté la planta. A Mitjà, 1600×900: 90 FPS en aquest portàtil.)* Platja del Naufragi: terreny continu amb dunes, vora mullada, escuma, vaixell, far, casa de la confraria, embarcador i restes.
- [x] *(2026-12-30. Es manté la planta. A Mitjà, 1600×900: 73 FPS en aquest portàtil.)* Camp dels Vàndalos: terreny continu amb roderes, 23 models, foc nou i col·lisions del tugurio arreglades.
- [x] *(2026-12-30. Es manté la planta.)* Clavegueram i búnker: sales de formigó encofrat, equipament, aigua, restes, Inhibidor i portes blindades.
- [x] *(2026-12-30)* Objectes solts: un model propi per a cada objecte de l'inventari.
- [x] *(2026-12-30)* Camins entre El Raso, la platja, el camp i Ciudad Caos: continuen passada la sortida i es perden en un revolt. A Ciudad Caos només s'ha tocat el tram d'El Raso.
- **Fet quan:** aprovis les captures i la zona compleixi el pressupost.

### Fase 5 — Personatges, armes i efectes

- [x] *(Fase 2 i 2026-12-30: pell, parpelleig, boca amb la veu, mirada i peus al terra.)* Cara, ulls i cabell; roba sense clipping; peus i mirada amb IK.
- [x] Armes en primera persona amb textures pròpies i més detall: les set refetes a Blender el 2026-12-30 ([[Assets hero de la Fase C]]).
- [x] Mans en primera persona agafant l'arma, amb animació de recàrrega: fetes el 2026-12-30 ([[Personatges modulars (Fase E)]]).
- [x] *(2026-12-30.)* Impactes per superfície, fum, espurnes, sang i pols.

### Fase 6 — Interfície

- [x] `Theme` únic amb dues fonts lliures (titular art decó i text llegible) en lloc dels estils repetits per codi.
- [x] Menú principal amb escena 3D en viu; corregir els elements que trepitgen el marc.
- [x] HUD mínim que apareix quan cal; ajuda de tecles només contextual.
- [x] Diàleg a la part inferior amb la càmera enquadrant el personatge.
- [x] Inventari amb model 3D de l'objecte i una sola família d'icones.

### Fase 7 — Resta de zones

Ordre: hospital (primera zona del joc), mansió, església i ajuntament, interiors petits, platja i camp, Ciudad Caos. A cada zona: materials, llum, geometria, vestit, rendiment i captures.

## 4. Pressupostos

| Element | Límit |
| --- | --- |
| Triangles visibles, ombres incloses | 2 M a Mitjà, 4 M a Alt |
| Draw calls | 1.000 |
| VRAM | 2 GB a Mitjà, 4 GB a Alt |
| Llums amb ombra simultànies | 4 a Mitjà, 8 a Alt |
| Prop petit / mitjà / principal | 1–3 k / 5–15 k / 20–40 k triangles |
| Edifici | 20–60 k triangles, amb LOD |

## 5. Decisions pendents

- **Motor.** Recomanació: quedar-se a la 4.6 fins acabar la Fase 1. Godot 4.7 afegeix `AreaLight3D` (útil per a fluorescents i finestres), però canvia comportaments i obliga a actualitzar els dos ordinadors alhora.
- **`AGENTS.md`.** Fixa ACES, vinyeta i «post-processat retro/liminal». Si la Fase 3 els canvia, s'ha d'actualitzar.
- **Assets.** Es parteix de Blender i fonts CC0; comprar packs o generar models amb serveis de pagament només si ho autoritzes.

## 6. Regles

- Cap millora visual entra si trenca el pressupost de la seva zona.
- Cada fase acaba amb captures abans/després, tests en verd i mesures a la descripció del PR.
