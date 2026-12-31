---
tags: [mecanica, construccio]
---

# Construcció

Sistema de construcció a l'estil de Fallout 4: hi ha zones delimitades on el jugador posa, mou i desmunta peces fetes amb els models del joc. La primera zona és l'**habitació 6 del Motel** ([[Disseny del Motel]]). És tancada: l'Elías en lloga la clau per 20 Vaines o la regala després del rescat, i també es pot forçar amb Mecànica 20.

## Com es juga

| Acció | Teclat i ratolí | Comandament |
| --- | --- | --- |
| Entrar i sortir | B, o el carro d'eines amb E | carro d'eines (interactuar) |
| Obrir el catàleg | Q | creueta amunt |
| Agafar o posar una peça | clic esquerre o E | atacar o interactuar |
| Cancel·lar | clic dret o Esc | bloquejar o pausa |
| Girar 15° | roda | creueta esquerra i dreta |
| Quadrícula de 10 cm | X | creueta avall |
| Desar al magatzem | G | llançar |
| Desmuntar | R dos cops | recarregar dos cops |

- El joc no s'atura: es camina i es mira com sempre, però no es pot atacar.
- La peça es veu verda si hi cap i vermella si no, i el rètol diu sempre per què.
- Una peça nova mira cap al jugador fins que es gira a mà.
- Les de terra també van a sobre d'altres peces. Si es mou la de sota, el que té a sobre la segueix; si es desa o es desmunta, el de sobre va al magatzem.
- Els quadres i prestatges s'enganxen a la paret que es mira, també als envans construïts. Els llums de sostre pengen del sostre.
- Les peces d'**Estructura** van a una quadrícula de 25 cm: fan filera i cantonada.
- Cada zona té un màxim de 90 peces i 10 llums.

## Costos

- Es paga amb ferralla, cargols, ferro vell, drap brut, plàstic i paper vell. El cost surt del material i de la mida del model (`BuildCosts`).
- **Desmuntar** torna la meitat. **Desar** no torna res, però la peça queda al magatzem de la zona i es torna a posar de franc.
- Els armaris que construeix el jugador comencen buits i serveixen per desar-hi coses. Els que ja hi eren conserven el seu botí. Amb coses a dins, no es poden desar ni desmuntar.
- Als llits s'hi pot dormir i el banc de fabricació funciona.
- Trampa **Construcció gratuïta** al menú de l'F1.

## Peces del codi (`scripts/building/`)

| Fitxer | Què fa |
| --- | --- |
| `build_state.gd` | Registre de cada zona a `GameState.building`; es desa amb la partida |
| `build_zone.gd` | La zona: construir, moure, desar, desmuntar i límits |
| `build_mode.gd` | El mode: accions, peça a la mà i colors |
| `build_placer.gd` | On va la peça i si hi cap, sense física |
| `build_shape.gd` | Forma real del model (triangles i cel·les de 7 cm) |
| `build_piece.gd` | La peça al món: model, llum, llit, banc o armari |
| `build_costs.gd` | Preus i devolucions |
| `build_catalog*.gd` | Les 387 peces, en 15 categories |
| `build_structures.gd`, `build_joiner.gd` | Envans, tarima, graons, rampa, columna, barana i taulell de fusta |
| `build_screen.gd`, `build_grid.gd`, `build_card.gd`, `build_detail.gd`, `build_thumbnails.gd` | Pantalla del catàleg i miniatures |
| `build_overlay.gd` | Rètols del mode |
| `build_station.gd` | Carro d'eines |

## Afegir una peça

1. Afegeix una fila a la taula del seu kit (`build_catalog_interiors.gd`, `build_catalog_public.gd` o `build_catalog_yard.gd`): `[àlies, nom, categoria, muntatge, material, opcions]`. L'àlies ha d'existir al carregador del kit.
2. Si fa llum, posa-hi `light`; si s'hi dorm o s'hi fabrica, `function`; si és massa gran, `scale`.
3. Passa `run_tests.bat build_catalog`: comprova que carrega, que té mida raonable i que el muntatge és vàlid.

No canviïs l'àlies d'una peça que ja ha sortit: les partides desades la guarden pel seu identificador (`kit/àlies`) i una de desconeguda es descarta.

## Afegir una zona

`BuildZone.create(pare, {...})`, com fa `scripts/motel_build_room.gd`:

- `id` (no es repeteix ni es canvia mai), `title`, `pos` (centre del terra) i `size`. És un volum rectangular amb quatre parets i sostre.
- `defaults`: mobles que ja hi ha el primer cop. Amb `"original": true` conserven el botí.
- `clear_boxes`: volums que han de quedar lliures, com el pas de la porta.
- `add_obstacle(node)`: elements fixos, com una finestra o un radiador.
- `BuildStation.create()`: el carro d'eines. **Cal posar-lo sempre:** és l'única entrada amb comandament.

Si la sala surt al mapa, digues a la descripció de la fitxa que s'hi pot construir.

## Límits coneguts

- La porta d'envà és només el marc, sense fulla.
- No es pot pintar ni canviar el paper de la paret.
- Els NPCs no fan servir el que es construeix.
- La primera vegada que s'obre el catàleg fa una estrebada d'uns 0,25 s mentre es generen els envans.
