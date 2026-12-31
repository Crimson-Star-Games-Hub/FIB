# Atles d'El Arrabal 2.0

Obra pròpia del projecte, generada amb `tools/make_caos_arrabal_textures.ps1`
(PowerShell 7 i System.Drawing; comparteix ajudants amb l'atles d'El Ensanche a
`tools/caos_texture_helpers.ps1`). No hi ha cap imatge de tercers i els comerços
i les marques són inventats.

| Fitxer | Mida | Contingut | Qui en té els rectangles |
| --- | --- | --- | --- |
| `signs.png` | 2048 × 2048 (0,7 MB) | Rètols de botiga, 4 banderoles, 4 plaques de carrer i els dos rètols de l'autobús | `scripts/caos_signs.gd` |
| `murals.png` | 2048 × 2048, amb alfa (1,3 MB) | «HUERTA VIVA» i l'anunci de «Refrescos SEGURA», amb la pintura saltada | `scripts/caos_signs.gd` |

Per regenerar-los, des de `fib/`: `pwsh -NoProfile -File tools/make_caos_arrabal_textures.ps1`.
