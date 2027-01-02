---
tags: [eines, hub]
---

# Hub local

Eina local (només `127.0.0.1:8765`, només biblioteca estàndard de Python) que
centralitza el control del projecte. Abans era només l'editor de diàlegs; ara
és un hub amb pestanyes. S'executa des de l'arrel del repo:

```
python3 fib/tools/dialogue_editor.py            # obre http://127.0.0.1:8765
python3 fib/tools/dialogue_editor.py --self-test
```

## Pestanyes

- **Panell** — resum: diàlegs pendents de revisió, To Do pendents, peticions
  per enviar, feedback nou i estat de git (branca, quants fitxers sense
  commitar). Es refresca sol cada 30 s, com la pestanya activa.
- **Diàlegs** — l'editor de textos de sempre: només camps de text (`text`,
  `speaker`, etiquetes de resposta…), mai l'estructura; desa substituint
  literals al JSON conservant el format, i valida amb `dialogue_review.py`.
- **To Do** — llegeix i marca la llista permanent [[TO DO]]
  (`documentation/FIB/TO DO.md`): marcar una casella aquí la marca allà, i el
  formulari afegeix entrades noves a la secció «Pendents». No hi ha una segona
  llista: el fitxer de l'Obsidian és la font única.
- **Peticions** — prompts perquè l'usuari els copïi i els passi a **Claude**
  (part gràfica: assets/textures, segons el protocol de les dues IA) o a un
  altre agent (OpenCode/DeepSeek). Cada petició té autoria, destí, títol,
  prompt, context opcional i estat (`pendent/en curs/fet/descartat`), i el
  botó «Copia el prompt» genera el text llest amb el recordatori del protocol.
- **Feedback** — les notes escrites dins del joc amb **[F8]/[F9]** i les manuals.
  Cada nota té tipus (bug, poliment, idea, text/lore, altre), context
  automàtic (escena, posició, hora) i estat (`nou/revisat/fet/descartat`).
  «Copia el prompt» genera el text perquè un agent investigui i arregli.

## Peticions i feedback des de la terminal (agents)

Les peticions i el feedback viuen a `tools/hub_store.json`:

```
python3 fib/tools/dialogue_editor.py peticio --autor "OpenCode" --dest Claude --titol "Fanal trencat" --cos "Modela…" --context "mesures, kit…"
python3 fib/tools/dialogue_editor.py feedback --cos "…" --kind bug [--autor NOM]
python3 fib/tools/dialogue_editor.py todo-add --titol "…" --detall "…"
python3 fib/tools/dialogue_editor.py llista     # resum sense servidor
```

## Feedback dins del joc [F8]/[F9]

Acció `toggle_feedback` (`project.godot`) → `scripts/feedback_screen.gd`.
**F9 és la tecla per jugar des de l'editor:** F8 és la drecera «Stop Scene»
de Godot i, jugant des de l'editor, atura el joc abans que el joc la vegi
(semblava un crash en prémer F8). Fora de l'editor (export/standalone) F8
també funciona.
oberta des del HUD com un modal més. En prémer «Envia al hub» fa un POST a
`http://127.0.0.1:8765/api/feedback`. Si el hub no és obert (o no respon), la
nota s'afegeix a `tools/hub_feedback_inbox.jsonl` (una línia JSON per nota,
amb `id` per no duplicar); el hub la fusiona a `hub_store.json` en obrir la
pestanya de feedback o el panell, i buida la safata. El botó «Desa a la
safata» força aquest camí. La pantalla no toca cap estat del joc.

## Proves

- `python3 fib/tools/dialogue_editor.py --self-test` (substitució de literals
  intacta + parseig/marcatge del TO DO + validacions del hub).
- `tests/test_hub_feedback.gd`: acció `toggle_feedback` = F8+F9, `build_entry`
  vàlid per al hub i roundtrip de la safata.
