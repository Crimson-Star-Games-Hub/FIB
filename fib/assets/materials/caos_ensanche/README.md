# Atles d'El Ensanche 2.0

Obra pròpia del projecte, generada amb `tools/make_caos_textures.ps1`
i `tools/caos_texture_helpers.ps1` (PowerShell 7 i System.Drawing). No hi ha cap imatge de tercers: les fotos de
Múrcia només han estat referència. Els comerços són inventats.

| Fitxer | Mida | Contingut | Qui en té els rectangles |
| --- | --- | --- | --- |
| `signs.png` | 2048 × 2048 | 16 rètols de botiga, 8 banderoles, 8 plaques de carrer, tramvia, La Colonia i Edificio Azahar | `scripts/caos_signs.gd` |
| `plants.png` | 1024 × 1024, amb alfa | Palma, taronger i buguenvíl·lea | `scripts/caos_plants.gd` |

Per regenerar-los, des de `fib/`: `pwsh -NoProfile -File tools/make_caos_textures.ps1`.
Les vuit plaques de carrer encara no es fan servir.
