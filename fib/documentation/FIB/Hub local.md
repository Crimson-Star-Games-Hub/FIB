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
  per enviar, feedback nou, estat de git (branca, fitxers sense commitar,
  ahead/behind respecte `main`, PRs obertes i branques sense PR) i salut de la
  documentació. També mostra **accions pendents** (conflictes, branca
  endarrerida, fitxers sense commitar, enllaços trencats…), els últims
  commits i l'activitat recent. Es refresca sol cada 30 s, com la pestanya
  activa; també té un botó de refresc manual.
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
- **Documentació** — llegidor del vault `fib/documentation/FIB/`:
  llistat, cercador full-text, renderitzat Markdown amb taules, blocs de codi,
  caselles i **wikilinks clicables** (`[[...]]`), enllaços entrants
  (backlinks), botó «Obre a Obsidian» (`obsidian://open?vault=FIB&file=…`) i
  indicador de pàgines modificades respecte git. Inclou una auditoria
  desplegable d'enllaços trencats, pàgines que no surten d'[[Inici]] i
  pàgines òrfenes. És només lectura (no edita el `.md`); la lògica viu a
  `fib/tools/hub_docs.py`.
- **Git i PRs** — estat de la branca actual (ahead/behind respecte
  `origin/main`, fitxers amb canvis i conflictes), llista de branques amb
  commits fora de `main` i si tenen PR oberta, llista de PRs obertes amb estat
  de CI, i botó **«Prepara PR»**: genera títol i descripció a partir dels
  commits i, en prémer «Publica i crea PR», fa `git push -u origin <branca>` i
  obre (o crea) la PR. També té «Fetch origin». Cada branca es pot **marcar
  com a integrada** perquè deixi de sortir com a «sense PR» (i «Desmarca-la»
  per recuperar-la); el marcatge es desa localment a
  `~/.config/fib-hub/integrated_branches.json`, fora del repo, i les
  integrades s'amaguen de la llista tret que es premi «Mostra integrades».
  També pot **actualitzar el codi local** amb els PRs fusionats:
  - **«Actualitza main»** fa `git fetch --prune origin` i avança la branca
    local `main` fins a `origin/main` amb `--ff-only`. Si `main` està
    checkoutejada en un worktree net, també n'actualitza els fitxers; si no
    està checkoutejada, mou només la referència local.
  - **«Actualitza aquesta branca»** (quan el hub corre des d'una branca
    diferent de `main`) fa el mateix fast-forward sobre el checkout actual.
  - En tots dos casos, si hi ha fitxers sense commitar, la branca té commits
    propis o la història ha divergit, **no toca res** i explica el motiu. Mai
    no fa merge amb conflictes, rebase, reset ni canvia de branca. Els botons
    són segurs de prémer diverses vegades: si ja està al dia, ho diuen.
  La lògica viu a `fib/tools/hub_git.py`. Els endpoints que fan push, creen
  PRs o actualitzen branques exigeixen la capçalera `X-Hub-Action: 1` i
  comproven `Origin` per evitar POST encreuats des d'una web.

## Crear PRs des del hub

Per defecte el hub **no necessita cap token**: fa el push de la branca i obre
la pàgina de *compare* de GitHub amb títol i descripció preomplerts perquè
l'usuari confirmi la PR. Si es vol crear la PR directament des del hub, cal un
token de GitHub (permís `repo` o `public_repo`) en una d'aquestes variables
d'entorn o fitxer local **fora del repo**:

```
export GITHUB_TOKEN=...          # o GH_TOKEN / HUB_GITHUB_TOKEN
~/.config/fib-hub/github_token   # text pla, només lectura del teu usuari
```

La llista de PRs obertes i l'estat de CI es consulten a l'API pública de
GitHub amb una memòria cau de 5 minuts (els errors es guarden 1 minut) per no
esgotar el límit de peticions. El botó «Refresca» força la consulta.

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

## API local (resum)

- `GET /api/summary`, `/api/dialogues`, `/api/dialogue?id=…`, `/api/todo`,
  `/api/requests`, `/api/feedback`.
- `GET /api/docs`, `/api/doc?name=…`, `/api/docs/search?q=…`,
  `/api/doc-asset?name=…`.
- `GET /api/git`, `/api/git/pr-draft?branch=…`;
  `POST /api/git/fetch`, `/api/git/update-main`, `/api/git/update-checkout`,
  `/api/git/integrated`, `/api/git/pr` (aquests amb la capçalera
  `X-Hub-Action: 1`).

## Proves

- `python3 fib/tools/dialogue_editor.py --self-test` (substitució de literals
  intacta + parseig/marcatge del TO DO + validacions del hub + renderitzat i
  rutes segures de la documentació + parseig de GitHub i format de PR +
  actualització fast-forward de `main`/checkout amb un repo temporal).
- `tests/test_hub_feedback.gd`: acció `toggle_feedback` = F8+F9, `build_entry`
  vàlid per al hub i roundtrip de la safata.
