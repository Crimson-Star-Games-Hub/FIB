# Textures PBR — AmbientCG (CC0)

Catàleg de textures PBR del joc (37 sets) a `assets/materials/ambientcg/`.
Totes provenen d'[AmbientCG](https://ambientcg.com/) i són **CC0 1.0 Universal
(domini públic)**: es poden usar, modificar i distribuir lliurement, sense
atribució obligatòria.

## Formats

Cada set és una carpeta `<id>/` amb tres mapes (el 2026-12-18 s'hi van afegir
30 sets 2K nous i es va empaquetar l'ORM de tots els sets):

- `<id>_color.jpg` — albedo (2K als 30 sets nous; 1K o 2K als originals).
- `<id>_normal.jpg` — normal map **NormalGL** (convenció OpenGL, la de Godot).
- `<id>_orm.jpg` — mapa empaquetat: **R = AO, G = rugositat, B = metall**
  (JPG 2K, qualitat 90; si l'original no tenia AO o metall, el canal és 1 o 0).

Els 7 sets originals conserven a més els fitxers `_roughness.jpg`,
`_metalness.jpg` i `_ao.jpg` per compatibilitat. Tots els `.import` de 3D van
amb `compress/mode=2` (VRAM), BPTC d'alta qualitat als albedos, RGTC als
normals (`compress/normal_map=1`), `mipmaps/generate=true` i
`detect_3d/compress_to=0`.

La càrrega viu a `scripts/pbr_shader_material.gd` (`PbrShaderMaterial`, llegit
per `hero_pbr.gdshader`) i a `scripts/pbr_material_library.gd`
(`StandardMaterial3D` per a peces senzilles). Si falta algun mapa, el material
cau al `MaterialFactory` procedural i l'escena no es trenca.

## Sets originals (2026-11-05, 1K/2K; ORM afegit el 2026-12-18)

| Carpeta | Asset original | Mides | Ús principal |
|---|---|---|---|
| `marble012` | [Marble012](https://ambientcg.com/view?id=Marble012) (2K) | 2K | Marbre clar, ceràmica |
| `plaster001` | [Plaster001](https://ambientcg.com/view?id=Plaster001) | 1K | Farciment/fallback |
| `wood066` | [Wood066](https://ambientcg.com/view?id=Wood066) | 1K | Fusta càlida |
| `brass048a` | [Metal048A](https://ambientcg.com/view?id=Metal048A) | 1K | Llautó i bronze |
| `steel032` | [Metal032](https://ambientcg.com/view?id=Metal032) | 1K | Acer (fallback) |
| `leather037` | [Leather037](https://ambientcg.com/view?id=Leather037) | 1K | Cuir marró |
| `fabric030` | [Fabric030](https://ambientcg.com/view?id=Fabric030) | 1K | Teles grolleres i catifes |

## Sets nous 2K (2026-12-18)

Data de descàrrega: 2026-12-18 (paquets `2K-JPG`). S'han conservat color,
normal NormalGL i els canals roughness/metalness/AO empaquetats a l'ORM; no
s'ha modificat el contingut de les imatges (només s'ha reempaquetat l'ORM).
Mida total del directori sencer: **358,6 MB** (30 sets nous ≈ 333 MB; els 7
originals amb ORM ≈ 26 MB).

| Família | Carpeta = asset original | Ús al joc |
|---|---|---|
| Formigó | `concrete034` (Concrete034) | Formigó clar de parets i sòls |
| Formigó | `concrete042a` (Concrete042A) | Formigó llis humit |
| Formigó fosc | `concrete036` (Concrete036) | Formigó vell fosc, taques |
| Formigó verd | `concrete031` (Concrete031) | Clavegueram i búnker |
| Pintura | `paintedplaster017` (PaintedPlaster017) | Parets pintades netes (hospital, civic) |
| Pintura | `paintedplaster016` (PaintedPlaster016) | Pintura vella descrostada |
| Guix | `plaster003` (Plaster003) | Guix i os |
| Guix | `plaster007` (Plaster007) | Guix brut i floridura |
| Maó | `bricks023` (Bricks023) | Maó vell d'El Raso i fàbriques |
| Terratzo | `terrazzo005` (Terrazzo005) | Terratzo fosc |
| Rajoles | `tiles043` (Tiles043) | Sòl de l'església i piscina |
| Rajoles | `tiles074` (Tiles074) | Rajoles de marbre (reserva) |
| Marbre | `marble016` (Marble016) | Marbre negre |
| Fusta | `wood051` (Wood051) | Fusta fosca enllustrada |
| Fusta | `wood060` (Wood060) | Fusta fosca rústega |
| Fusta | `woodsiding005` (WoodSiding005) | Taulons envellits amb molsa |
| Metall | `metal046a` (Metal046A) | Metall pintat fosc |
| Metall | `metal009` (Metal009) | Acer raspallat |
| Metall | `metal053c` (Metal053C) | Ferro rovellat |
| Rovell | `rust009` (Rust009) | Rovell |
| Metall ondulat | `corrugatedsteel009` (CorrugatedSteel009) | Contenidors i naus |
| Sorra | `ground080` (Ground080) | Sorra seca de clarianes (el camp); la platja ja fa servir la sorra escanejada de Poly Haven `coast_sand_02` |
| Sorra | `ground054` (Ground054) | Molsa, terra i muntanya; la sorra humida de la platja ja fa servir `coast_sand_01` de Poly Haven |
| Grava | `gravel043` (Gravel043) | Grava fina de la cala |
| Asfalt | `asphalt026c` (Asphalt026C) | Asfalt esquerdat d'El Raso |
| Tela | `fabric019` (Fabric019) | Teles fines i lli |
| Cuir | `leather027` (Leather027) | Cuir negre |
| Catifa | `carpet015` (Carpet015) | Catifes del motel i l'església |
| Cartró | `cardboard002` (Cardboard002) | Paper i cartró |
| Goma | `rubber004` (Rubber004) | Goma i pneumàtics |

## Obra pròpia del projecte

`paperovals`, `paperstripes`, `paperflora` i `carpetmotel` (papers pintats i moqueta del motel, 2,1 MB) no són d'AmbientCG: els pinta `assets/models/furniture_source/paint_motel.py`. Són aquí perquè el carregador de materials llegeix aquesta carpeta.

Els 18 conjunts dels kits de ciutats (`nasrid*`, `yeseria`, `tapial`, `tecsolar`, `cabanyal*`, `mussels`, `craterglass`, `mudejar`, `trencadis`, `panot`, `sgraffito`, `scaleroof` i `hydraulic`, 8,5 MB) també són obra pròpia: els pinta `assets/models/ciutats_source/paint_ciutats.py`.
