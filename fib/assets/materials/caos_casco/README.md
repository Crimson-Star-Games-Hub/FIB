# Atles d'El Casco Viejo 2.0

Obra pròpia del projecte, generada amb `tools/make_caos_casco_textures.ps1`
(PowerShell 7 i System.Drawing; comparteix ajudants amb els altres atles de la
ciutat a `tools/caos_texture_helpers.ps1`). No hi ha cap imatge de tercers i els
comerços són inventats.

| Fitxer | Mida | Contingut | Qui en té els rectangles |
| --- | --- | --- | --- |
| `signs.png` | 2048 × 2048 | 16 rètols de botiga, 4 banderoles, 8 plaques de carrer i el rètol del Pasaje del Cardenal | `scripts/caos_signs.gd` |

Per regenerar-lo, des de `fib/`: `pwsh -NoProfile -File tools/make_caos_casco_textures.ps1`.
