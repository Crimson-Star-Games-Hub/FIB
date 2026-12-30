---
tags: [armes, combat, balanç]
---

# Armes reals

Quinze armes basades en models reals, afegides el 2026-12-30. **Encara no surten a
cap botiga, botí ni NPC**: s'aconsegueixen amb el menú de trampes i s'aniran
repartint més endavant ([[TO DO]]).

| Arma | Id | Mal | Tipus | Atacs/s | Carregador | Recàrrega | Crític | Pes | Valor | Durabilitat |
|---|---|---|---|---|---|---|---|---|---|---|
| Glock 17 | `glock_17` | 11,0 | Plom | 3,0 | 17 | 1,3 s | 7 % ×2,0 | 0,9 kg | 170 | 620 |
| Colt 1911 | `colt_1911` | 17,0 | Plom | 2,0 | 7 | 1,5 s | 9 % ×2,1 | 1,2 kg | 190 | 560 |
| Colt Python | `colt_python` | 27,0 | Plom | 1,2 | 6 | 2,6 s | 14 % ×2,5 | 1,4 kg | 280 | 520 |
| Uzi | `uzi` | 6,0 | Plom | 9,0 (auto) | 32 | 1,7 s | 3 % ×2,0 | 3,5 kg | 310 | 900 |
| MP5 | `mp5` | 7,5 | Plom | 8,0 (auto) | 30 | 1,9 s | 5 % ×2,0 | 2,9 kg | 380 | 1000 |
| AK-47 | `ak47` | 14,0 | Plom | 6,0 (auto) | 30 | 2,2 s | 5 % ×2,0 | 4,3 kg | 520 | 1500 |
| M4A1 | `m4a1` | 11,5 | Plom | 7,5 (auto) | 30 | 1,9 s | 7 % ×2,0 | 3,4 kg | 560 | 950 |
| CETME C | `cetme_c` | 19,0 | Plom | 4,5 (auto) | 20 | 2,4 s | 7 % ×2,1 | 4,5 kg | 540 | 1100 |
| Mauser M43 | `mauser_m43` | 48,0 | Plom | 0,7 | 5 | 2,5 s | 20 % ×2,5 | 3,9 kg | 360 | 700 |
| Dragunov SVD | `dragunov_svd` | 36,0 | Plom | 1,4 | 10 | 2,3 s | 18 % ×2,4 | 4,3 kg | 640 | 800 |
| Winchester 94 | `winchester_94` | 28,0 | Plom | 1,1 | 7 | 2,6 s | 12 % ×2,2 | 3,1 kg | 300 | 750 |
| Remington 870 | `remington_870` | 32,0 | Rovell | 0,95 | 6 | 2,7 s | 6 % ×2,0 | 3,6 kg | 330 | 800 |
| Matxet | `matxet` | 17,0 | Violència | 1,9 | — | — | 10 % ×2,0 | 0,8 kg | 70 | 480 |
| Katana | `katana` | 23,0 | Violència | 2,0 | — | — | 15 % ×2,2 | 1,2 kg | 260 | 420 |
| Taser X26 | `taser_x26` | 17,0 | Voltage | 1,2 | — | — | 10 % ×1,8 | 0,4 kg | 210 | 380 |

Les armes marcades amb **(auto)** continuen disparant mentre es manté el botó
d'atac. La resta fan un tret o un cop per pulsació.

## Modificacions

| Arma | Modificacions |
|---|---|
| Glock 17 | mira, canó allargat, silenciador, carregador ampliat |
| Colt 1911 | mira, canó allargat, silenciador, carregador ampliat, gallet sensible |
| Colt Python | mira, gallet sensible |
| Uzi | silenciador, carregador ampliat, punt vermell |
| MP5 | silenciador, carregador ampliat, punt vermell |
| AK-47 | carregador ampliat, punt vermell, culata lleugera |
| M4A1 | silenciador, carregador ampliat, punt vermell |
| CETME C | carregador ampliat, mira telescòpica, culata lleugera |
| Mauser M43 | mira telescòpica, gallet sensible, culata lleugera |
| Dragunov SVD | carregador ampliat, gallet sensible, culata lleugera |
| Winchester 94 | tub ampliat, mira telescòpica, gallet sensible |
| Remington 870 | canó retallat, tub ampliat, punt vermell, gallet sensible |
| Matxet | fil esmolat, mànec de cuir |
| Katana | fil esmolat, mànec de cuir |
| Taser X26 | condensador, bateria ràpida |

| Modificació nova | Efecte | Habilitat |
|---|---|---|
| Silenciador | Crític +6 %; multiplicador de crític +0,15; el tret se sent a un 40 % de distància; pes +0,3 kg | Mecànica 30 |
| Carregador ampliat | Bales +50 %; pes +0,3 kg | Mecànica 20 |
| Tub ampliat | Bales +50 %; pes +0,3 kg | Mecànica 20 |
| Punt vermell | Mal +1,0; crític +5 %; dispersió −30 %; pes +0,2 kg | Mecànica 30 |
| Mira telescòpica | Mal +4,0; crític +8 %; dispersió −40 %; pes +0,5 kg | Mecànica 40 |
| Gallet sensible | Cadència +20 % | Mecànica 30 |
| Culata lleugera | Recàrrega −20 %; pes -0,8 kg | Mecànica 20 |
| Fil esmolat | Mal +4,0; crític +4 % | Mecànica 10 |
| Mànec de cuir | Cadència +15 % | Mecànica 20 |
| Condensador | Mal +6,0; multiplicador de crític +0,4; pes +0,2 kg | Electrònica 30 |
| Bateria ràpida | Cadència +30 %; pes +0,2 kg | Electrònica 20 |

Les modificacions canvien les estadístiques, no el model. El silenciador no fa el
tret més discret per als enemics: el joc encara no té cap mecànica de soroll.

## On viu cada cosa

- **Estadístiques i textos:** `scripts/weapon_catalog.gd` (`WeaponCatalog`).
- **Modificacions i desmuntatge:** `scripts/weapon_mod_catalog.gd` (`WeaponModCatalog`).
- **Models i textures:** `build_weapons.py`, amb els constructors a
  `weapons_pistols.py`, `weapons_rifles.py` i `weapons_blades.py` ([[Assets hero de la Fase C]]).
- **Icones:** `assets/Icons/Weapons/`, renderitzades del mateix model amb `build_weapon_icons.py`.
- **Sons:** `assets/Sounds/Guns/Reals/`, muntats amb `tools/make_weapon_sounds.py`
  a partir de les gravacions que ja hi havia. El matxet, la katana i el tàser fan
  servir efectes del pack CC0.
- **Proves:** `tests/test_weapon_catalog.gd`.
