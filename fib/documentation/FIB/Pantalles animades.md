---
tags: [assets, materials, documentacio]
---

# Pantalles animades

Els monitors, ordinadors, televisors i visors del joc mostren imatge en moviment. Tot surt de `scripts/animated_screens.gd` (`AnimatedScreens`), `scripts/screen_pages.gd` (`ScreenPages`) i `shaders/animated_screen.gdshader`.

## Què s'hi veu

| Tipus (`Kind`) | Imatge | On |
|---|---|---|
| `TERMINAL` | text que s'escriu línia a línia, amb cursor | ordinadors de l'Ajuntament, recepció, consulta i triatge de l'hospital, consoles i guàrdia del búnker, ordinador de l'Inhibidor |
| `VITALS` | tres corbes que es redibuixen, xifres i batec | monitors de constants, anestèsia, desfibril·ladors i post d'infermeria |
| `TV` | neu, franges i una carta d'ajust que va i ve | televisor de la sala d'espera i del Motel |
| `RADAR` | escombrat amb contactes que es mouen | segon monitor de la guàrdia del búnker |
| `SCOPE` | ona sobre quadrícula | pantalla petita de l'Inhibidor, oscil·loscopi de reserva |
| `READOUT` | poques lletres grosses que van canviant | bomba de sèrum, màquina expenedora, ràdio del búnker |
| `SPECIMEN` | cèl·lules que suren | microscopi electrònic de reserva |

L'ordinador de l'Inhibidor canvia de text: demana la clau, mostra l'estat quan s'encén i no troba resposta si la màquina ha rebentat.

## Com funciona

- El vidre dels GLB no porta UV de pantalla. `attach()` en treu la cara del davant, hi posa coordenades de 0 a 1 i la col·loca 5 mm endavant. El vidre original queda darrere, apagat.
- Els carregadors de kits (`MansionAssets`, `BrutalistAssets`, `RasoAssets`, `HeroExtraAssets` i `ReservaAssets`) criden `attach()` sols.
- Hi ha **un sol material** per a totes. El tipus, la llavor i el color van als vèrtexs, de manera que `StaticBatcher` les fusiona en una crida.
- El text és una textura amb una lletra per píxel, i la lletra, una matriu de 5×7 punts escrita al codi: no cal cap imatge.
- Un terminal ple s'esborra i torna a començar a dalt. Si el text pugés, l'antialiàsing temporal hi deixaria les lletres dobles.
- Amb l'opció de **moviment reduït**, la neu va més lenta i la imatge no salta.

## Afegir-ne una

1. **Model nou amb pantalla:** una fila a `AnimatedScreens.SCREENS`, amb el nom del GLB, el material del vidre i què s'hi veu. Sense la fila, `test_animated_screens.gd` falla.
2. **Monitor fet amb peces simples:** `AnimatedScreens.panel(pare, mida, posició, gir, tipus, pàgina)`.
3. **Text nou:** una constant a `ScreenPages.Page` i les seves línies a `TEXT`, en castellà, sense accents i de 32 lletres com a màxim (12 als visors).
4. **Pantalla que canvia durant la partida:** `isolate()` i `show_page()`, com a `inhibitor_terminal.gd`.
5. Reviseu-ho amb `tools/screen_showroom.gd`, que fotografia cada model en dos moments.

No s'animen els vidres de forn, el tub rebentat (`RV_TVBurst`), la ràdio de butxaca ni les radiografies.
