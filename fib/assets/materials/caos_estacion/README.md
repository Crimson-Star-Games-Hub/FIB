# Atles de La Estación 2.0

Obra pròpia del projecte, generada amb `tools/make_caos_estacion_textures.ps1`
(PowerShell 7 i System.Drawing; comparteix ajudants amb els altres atles de la
ciutat a `tools/caos_texture_helpers.ps1`). No hi ha cap imatge de tercers, i la
companyia, els comerços i les matrícules són inventats.

| Fitxer | Mida | Contingut | Qui en té els rectangles |
| --- | --- | --- | --- |
| `signs.png` | 2048 × 2048 | 16 rètols, 4 banderoles, l'horari de sortides, 4 plaques de carrer, 4 matrícules de vagó i 4 rètols amples | `scripts/caos_signs.gd` |
| `tank.png` | 2048 × 1024 | Mural de la cassola del dipòsit d'aigua; es repeteix dues vegades a la volta | `scripts/caos_estacion_tank.gd` |

Per regenerar-los, des de `fib/`: `pwsh -NoProfile -File tools/make_caos_estacion_textures.ps1`.
