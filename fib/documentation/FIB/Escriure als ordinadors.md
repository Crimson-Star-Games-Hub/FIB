---
tags: [guia, ordinadors, lore]
---

# Escriure als ordinadors

Cada ordinador del joc té un fitxer de text a `fib/terminals/`. El que hi escrius surt a la seva pantalla retro; no cal tocar codi. **Mentre un ordinador no té res escrit, no es pot fer servir** (no surt cap rètol [E]). Les carpetes buides tampoc no es veuen.

## Quin fitxer és cada ordinador

| Fitxer | On és |
| --- | --- |
| `inhibidor.json` | Búnker, ordinador de l'Inhibidor. Ja té les seves accions i una carpeta `Arxius` buida |
| `bunker_consola_1.json` a `bunker_consola_4.json` | Búnker, consoles de la sala de control. Entrant: 1 (esquerra) i 2 (dreta) a la vora de la porta; 3 (esquerra) i 4 (dreta) més endins |
| `ajuntament_secretaria_1.json` a `_4.json` | Ajuntament, primera planta, secretaria (d'esquerra a dreta, mirant cap a les finestres del nord) |
| `ajuntament_regidors_1.json` i `_2.json` | Ajuntament, primera planta, despatx de regidors (1 al nord, 2 al sud) |
| `ajuntament_antesala.json` | Ajuntament, planta de dalt, antesala |
| `ajuntament_alcalde.json` | Ajuntament, planta de dalt, despatx de l'Alcalde |

## Afegir una entrada

Cada opció té un `label` (el que es clica) i **una** d'aquestes tres coses:

- `text`: el que es llegeix. Pot ser una sola frase o una llista de paràgrafs entre `[ ]`.
- `options`: una carpeta amb més opcions a dins (tantes com vulguis, i carpetes dins de carpetes).
- `action`: una acció del joc, com encendre l'Inhibidor. Només funciona als ordinadors que la saben fer.

```json
{
	"title": "SALA DE CONTROL",
	"phosphor": "ambre",
	"options": [
		{"label": "Arxius", "options": [
			{"label": "Títol de l'entrada", "text": [
				"Primer paràgraf.",
				"Segon paràgraf."
			]},
			{"label": "Una altra entrada", "text": "Text curt."}
		]}
	]
}
```

`phosphor` és el color de la pantalla: `ambre` o `verd`. El de l'Inhibidor el decideix el joc (ambre apagat, verd encès).

Compte amb les comes: n'hi ha d'haver entre una opció i la següent, però no després de l'última. Per escriure cometes dins d'un text, posa `\"` o fes servir « ».

## Entrades que depenen d'alguna cosa

Els camps `condition` i `effects` són els mateixos que als diàlegs (`fib/dialogues/`):

- `"condition": {"flag": "nom", "value": true}` — només surt si es compleix. També val amb objectes (`{"item": "paper_contrasenya"}`) i atributs (`{"attr": "electronica", "min": 10}`).
- `"effects": [{"flag": "nom", "value": true}]` — passa en obrir l'entrada. Serveix per avançar missions o desbloquejar una altra entrada. Amb `"once": "nom_unic"`, una recompensa només es dona el primer cop.

Una opció amb `text` i `effects` ja és una acció senzilla (obrir alguna cosa, marcar una missió) sense escriure codi.

## Comprovar-ho

`run_tests.bat terminals` revisa tots els fitxers: que el JSON sigui correcte, que cap camp estigui mal escrit i que la font tingui totes les lletres.

## Per programar

- `scripts/computer_terminal.gd` (`ComputerTerminal`): dades, condicions, rètol i interacció. `ComputerTerminal.attach(pare, id, posició, gir)` fa usable un ordinador que ja és a l'escena.
- Un ordinador amb accions pròpies n'hereta i respon a `run_action(acció)` amb `{"text", "ok"}`, com `scripts/inhibitor_terminal.gd`. L'acció nova s'afegeix a `ACTIONS` de `tests/test_terminals.gd`.
- `scripts/terminal_screen.gd` (`TerminalScreen`) i `shaders/terminal_crt.gdshader`: la pantalla. S'obre amb `hud.open_terminal(ordinador)`.
- `tools/make_terminal_assets.gd`: genera la font de píxels i els xiulets (`assets/ui/terminal/`, propis, 30 KB). Una lletra nova s'afegeix a `GLYPHS` o `COMPOSED`.
