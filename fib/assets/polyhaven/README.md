# Rocs escanejats — Poly Haven (CC0)

Models de fotogrametria real per als penya-segats de `scenes/platja_naufragi.tscn`.
Tots provenen de [Poly Haven](https://polyhaven.com/) i són **CC0 1.0 Universal
(domini públic)**: es poden usar, modificar i distribuir lliurement, sense
atribució obligatòria.

Data de descàrrega: 2026-11-15. S'han descarregat en glTF a resolució 2K i s'han
conservat els mapes que usa el joc (albedo `diff`, normal OpenGL `nor_gl` i el
mapa `arm` que empaqueta oclusió R / rugositat G / metall B). No s'ha modificat
el contingut.

| Model | Autor | Polígons | Mides reals (aprox.) | Mida descarregada |
|---|---|---|---|---|
| [rock_face_01](https://polyhaven.com/a/rock_face_01) | Dario Barresi | 20 174 | 5,0 × 3,6 × 3,8 m | ~10,2 MB |
| [boulder_01](https://polyhaven.com/a/boulder_01) | Rico Cilliers | 123 976 | 1,3 × 1,0 × 1,8 m | ~13,5 MB |
| [rock_07](https://polyhaven.com/a/rock_07) | Jenelle van Heerden | 27 830 | 0,2 × 0,1 × 0,3 m | ~6,3 MB |

Els mapes normals són **NormalGL** (convenció OpenGL, la de Godot). Cada carpeta
conté el `.gltf`, el `.bin` de geometria i la subcarpeta `textures/`; els `.import`
generats per Godot es conserven perquè la importació sigui estable.

El mòdul que els carrega és `scripts/rock_model.gd` (segueix el patró de
`scripts/tree_asset.gd`). Si un model no existeix, la construcció recorre als
rocs procedurals de `scripts/rock_asset.gd` i l'escena no es trenca.

## Textures de sorra de platja (2026-12-22)

Textures de **fotogrametria real de platja**, també de [Poly Haven](https://polyhaven.com/)
i **CC0 1.0 Universal (domini públic)**. S'han descarregat en JPG 2K (data
2026-12-22) i es fan servir des de `PbrMaterialLibrary` (`coast_sand` i
`coast_sand_wet`, triplanar) a la Platja del Naufragi. No s'ha modificat el
contingut de les imatges; els `.import` van amb VRAM (`compress/mode=2`), BPTC
d'alta qualitat als albedos, RGTC als normals, mipmaps i `detect_3d/compress_to=0`.

| Carpeta | Asset original | Autor | Material del joc | Mides |
|---|---|---|---|---|
| `coast_sand_02/textures/` | [coast_sand_02](https://polyhaven.com/a/coast_sand_02) | Rob Tuytel | `coast_sand` (sorra seca) | 3 mapes (diff, nor_gl, arm), ~10,0 MB |
| `coast_sand_01/textures/` | [coast_sand_01](https://polyhaven.com/a/coast_sand_01) | Rob Tuytel | `coast_sand_wet` (sorra humida) | 3 mapes (diff, nor_gl, arm), ~10,4 MB |

Cada carpeta conté `*_diff_2k.jpg` (albedo), `*_nor_gl_2k.jpg` (normal OpenGL)
i `*_arm_2k.jpg` (R = AO, G = rugositat, B = metall). Total: **20,4 MB**.
