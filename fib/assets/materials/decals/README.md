# Decals — Brutícia, humitat, cartells i pintades

13 textures RGBA PNG (2,0 MB en total) per a la passada de decals del joc
(`scripts/decal_pass.gd`, catàleg a `scripts/decal_library.gd`).

Són **obra pròpia del projecte** generada proceduralment amb `numpy` i
Pillow pel guió `tools/make_decals.py` (formes, soroll, esquerdes, paper
envellit i pintades; els textos dels cartells i les pintades són en castellà
perquè són cartells físics d'El Raso, d'acord amb la regla de retolació).
No hi ha cap imatge de tercers; les tipografies emprades per rasteritzar els
textos són les del sistema (Bahnschrift, Impact, Georgia, Bookman Old Style,
Ink Free, Times, Arial). Els tres cartells de paret reutilitzen els emblemes i
el dibuix de text de `tools/make_signs.py` (`SignLibrary`): cadascun té la seva
composició, emblema, segells i desgast propi (tinta esvaïda, plegats, anells
d'aigua, fongs, cantonades estripades, forats i cinta adhesiva).

| Fitxer | Ús | Mida |
|---|---|---|
| `damp_stain.png` | Taca d'humitat (es tenyeix amb `modulate`) | 111 KB |
| `damp_streak.png` | Regalim vertical d'humitat | 88 KB |
| `plaster_chip.png` | Guix o pintura escrostada | 190 KB |
| `crack.png` | Esquerda ramificada | 27 KB |
| `moss_patch.png` | Floridura / molsa | 277 KB |
| `oil_stain.png` | Taca d'oli o bassall fosc | 79 KB |
| `rust_streak.png` | Regalim de rovell | 113 KB |
| `blood_stain.png` | Taca de sang | 63 KB |
| `poster_hospital.png` | Cartell «HOSPITAL GENERAL — SERVICIOS MÍNIMOS» amb creu i segell AVISO | 330 KB |
| `poster_voluntarios.png` | Cartell «AVISO A LA POBLACIÓN — SE BUSCAN VOLUNTARIOS» amb escut i segell URGENTE | 337 KB |
| `poster_mercado.png` | Cartell «COMPRA · VENTA — MERCADO DE EL RASO» amb cistella, preus i segell OFERTAS | 366 KB |
| `graffiti_no_futuro.png` | Pintada d'esprai «NO HAY FUTURO» | 23 KB |
| `graffiti_resistid.png` | Pintada d'esprai «RESISTID» | 20 KB |

Els `.import` van amb `compress/mode=2` (VRAM), BPTC d'alta qualitat,
mipmaps i `detect_3d/compress_to=0`.

## Impactes, sang i partícules

Fets per al projecte amb `tools/build_impact_textures.py` (cap font externa).

| Fitxer | Ús | Mida |
|---|---|---|
| `impact_stone.png` i `_n` | forat en pedra, maó i guix | 122 KB |
| `impact_metal.png` i `_n` | forat en metall | 123 KB |
| `impact_wood.png` i `_n` | forat en fusta | 36 KB |
| `impact_glass.png` i `_n` | forat en vidre | 64 KB |
| `blood_splat.png` | taca de sang | 92 KB |
| `../particles/puffs.png` | pols i fum | 353 KB |
| `../particles/muzzle_flash.png` | fogonada | 88 KB |
