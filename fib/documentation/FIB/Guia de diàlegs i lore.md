---
tags: [disseny, narrativa, diàlegs, lore]
---

# Guia de diàlegs i lore

Aquesta pàgina és la referència per escriure i revisar diàlegs a **FIB**. Complementa la secció *Diàleg (NPCs)* de [[Mecàniques del joc]].

## 1. Cronologia: un segle i mig després de l'Apocalipsi

- L'**Apocalipsi** (el brot del virus i la caiguda de les bombes) va passar fa **un segle i mig (uns 150 anys)**. Tot el món del joc n'és el resultat.
- **Cap personatge viu del joc principal no ha viscut abans de l'Apocalipsi.** L'única excepció és la **introducció** (`scenes/main.tscn`, la missió del Banquet), que és una escena del passat i, per tant, està pensada per parlar del món d'abans.
- Els NPCs poden conèixer el món antic per **tradició oral, llibres, ruïnes o objectes**, però no per memòria personal. Un jove no pot dir «la meva mare em parlava de com era el món abans»: la mare tampoc no hi era. Pot dir «els vells en parlen» o «ho he llegit en un llibre».
- Les expressions «abans de la guerra», «quan van caure les bombes» o «l'antic món» són **història**, no records. El to ha de deixar clar que ningú no les ha viscudes.
- Compte amb les institucions: un capellà no es va poder ordenar abans del col·lapse, i un sergent no pot recordar les policies i els jutges d'abans. Sí que poden existir institucions **post-apocalíptiques** (una diòcesi a Ciudad Caos, la guàrdia de El Raso, etc.).

## 2. Regla d'or: gens de lore dump

**Els NPCs no expliquen el món si el jugador no els ho pregunta.** La conversa per defecte ha de ser curta i funcional: salutació, un problema concret, una pista, un comiat.

- El lore només surt en **branques opcionals** que el jugador tria explícitament («Què se sap de...?», «Com va arribar...?», «Qui ets, de veritat?»).
- Les **missions principals** poden contenir lore perquè el jugador les tria conscientment. Fins i tot allà, deixa una part del lore extra darrere d'una pregunta opcional.
- Un NPC **no ho sap tot**. Cada un dona la seva versió, sovint incompleta, interessada o esbiaixada. El misteri també és contingut.
- Respon amb **1–3 paràgrafs curts**. Si cal més, encadena una segona pregunta opcional, no un monòleg.
- No repeteixis el mateix resum a tots els NPCs: dona'ls una **perspectiva pròpia** (el metge, el capellà, el saquejador, el guàrdia, el jove...).
- No posis lore a les línies de proximitat, als subtítols ambientals ni a les salutacions automàtiques.

## 3. Canon d'El Raso

El Raso és un poble costaner de Múrcia, en ruïnes, dins del món post-apocalíptic. La seva història recent és aquesta:

1. **Abans manaven els Vàndalos**, una banda de saquejadors temible que controlava la ciutat. Eren violents, imprevisibles i no es podia sortir de casa sense el seu permís.
2. **Fa uns deu anys van arribar l'Alcalde i en Carlos.** Van entrar junts, es van carregar la major part dels Vàndalos i es van apoderar de la ciutat. No se sap com ho van fer exactament.
3. **Ningú no sap qui són de veritat.** D'on venen, què volen i què hi ha darrere seu és un misteri. En Carlos és l'home de confiança de l'Alcalde i el seu guardaespaldes.
4. **Els pocs Vàndalos que van quedar van fugir a les afores**, al camp del bosc de ponent, i no han tornat a entrar al poble. Des d'aleshores El Raso i el camp viuen una guerra sorda que ja dura una dècada.
5. La caiguda dels Vàndalos és **recent** (fa uns deu anys), no forma part de l'Apocalipsi de fa 150 anys. Per això els adults la recorden i els joves n'han sentit parlar.
6. El líder dels Vàndalos del camp és en **Javier**, l'antic pacient del Doctor Garcia. La resta de vàndalos del camp són el vigilant de la torre, el brètol i el químic.
7. El **Doctor Garcia** va ser el metge dels Vàndalos abans de la caiguda; en **Javier** era un d'ells i va desaparèixer amb els supervivents.
8. L'**Alcalde** mana des de l'Ajuntament. En **Carlos** és el seu home de confiança. Cap dels dos no explica el seu passat.

> [!important] Ortografia
> El nom de la banda s'escriu **Vàndalos** (amb accent català), no «Vándalos».

## 4. Branques de lore implementades

Totes aquestes branques són **opcionals**: cal triar una pregunta per arribar-hi. Cap no surt a la salutació.

| NPC / fitxer | Node | Perspectiva |
|---|---|---|
| Doctor Garcia (`doctor_garcia.json`) | `historia`, `jesuites` | El metge que va servir els Vàndalos explica la caiguda i el destí d'en Javier. |
| Veïnat de El Raso (`raso_vei.json`) | `passat`, `passat_opinio` | Memòria popular; no vol saber com ho van fer. |
| Pescador (`raso_pescador.json`) | `passat` | La por dels peatges i la barca; no pregunta el que no vol saber. |
| Treballador (`raso_treballador.json`) | `passat` | Les fàbriques sota els Vàndalos i el canvi de mans. |
| Jove (`raso_jove.json`) | `passat` | La història com un conte de por; dubta de la versió oficial. |
| Saquejador (`raso_saunquejador.json`) | `passat` | La violència; avisa que queden Vàndalos a les afores. |
| Sargento (`sargento.json`) | `passat` | L'ordre: abans de l'Alcalde manava qui tenia més bales. |
| Guàrdia de l'Alcalde (`guarda_ajuntament.json`) | `passat` | La versió oficial i l'avís de no preguntar massa. |
| Rector Andrés (`capella.json`) | `passat`, `passat_opinio` | La moral: no sap si l'Alcalde és un sant o una cosa pitjor. |
| Feligrès (`feligres.json`) | `passat` | La por heretada dels grans. |
| Habitant del Raso (`habitant_raso.json`) | `passat` | La veu corrent del poble; no sap qui són l'Alcalde i en Carlos. |
| Pilar (`pilar.json`) | `passat` | L'espera de l'autobús i la fe; agraeix l'Alcalde però no s'hi fia. |
| Carlos (`carlos.json`) | `passat`, `passat_lleial` | El secret: «d'un lloc que ja no existeix». |

### Branques de la Successió

Els quatre candidats (`carlos`, `capella`, `doctor_garcia` i `vandal_lider`) tenen, dins la branca de Successió, un petit hub de preguntes opcionals per explorar el seu sistema de govern, la seva relació amb els rivals i la seva visió d'El Raso abans de comprometre's. Cap candidat no sap a qui has donat suport si no és el seu propi camí; per això no existeixen branques `successio_altri`. Quan el camí del Rector fa l'acte públic o el del Doctor obre la negociació amb Javier, el Sargento, Carlos, Javier i el Doctor reaccionen al paper polític del jugador: el Sargento pot jurar defensar la parròquia o valorar la treva, Carlos pot acceptar el capdavant de la guàrdia (sota la parròquia o el consell) o exiliar-se, i Javier pot deixar les armes amb la garantia del Sargento, del Doctor o de la situació. La Pilar, el Sargento, el vigilant del camp i els suports del Doctor Garcia (a Javier i al Rector) també tenen una pregunta o branca de perspectiva pròpia.

Durant la Successió, els veïns únics (`raso_vei`, `raso_jove`, `raso_treballador`, `raso_pescador`, `raso_saunquejador`) tenen la branca opcional `successio_opina` per donar la seva opinió sobre els candidats, i `converses_npc.json` inclou sis converses ambientals `successio_*` amb `condition` (només surten mentre la missió és oberta; les de pressa i últim dia necessiten `successio_alerta_3` / `successio_alerta_1`). Les converses d'El Raso porten `"place": "raso"`.

**Parlar d'una altra capital la descobreix.** Al node on un personatge l'esmenta per primer cop s'hi posa l'efecte `{"discover_location": "granada"}`, i a una conversa de fons, el camp `"discovers": "m_zero"`. Qui en parla no pot saber-ne més del que li toca, i cada capital ha de tenir una font que no depengui de cap persona que pugui morir.

## 5. Discursos públics i narració

**Els discursos públics del Rector Andrés (acte davant la congregació, variant sense Pilar i proclamacions finals) no fan servir narrador:** són **converses ambientals** dirigides per `ActePublicDirector` (`scripts/acte_public_director.gd`). Les rèpliques i el repartiment viuen a `dialogues/acte_public_andres.json` (Rector, Pilar, Dona gran, Home del banc, Veu jove i Congregació): cada beat és un personatge real de l'església que parla amb subtítol, animació i la mirada del jugador enfocada cap a ell o cap als bancs. La caixa de diàleg només s'obre quan el jugador ha de decidir; les opcions, checks i efectes continuen a `capella.json` (`ambient: true`). Els gestos i reaccions (murmuris, cop de mà a la fusta, riure nerviós, silencis) es resolen amb beats visuals i so, no amb text narrat.

Per a la resta de diàlegs que encara ho necessitin, el sistema de `paragraph_speakers` continua disponible:

- El camp `paragraph_speakers` és una llista amb un valor per cada paràgraf (separats per `\n\n`). El valor `narrador` marca narració; un nom com `Rector Andrés` o `Propietari` n'indica el parlant visible.
- La pantalla mostra els paràgrafs narrats com a **NARRACIÓ** (i el doblatge no els llegeix amb la veu de l'NPC). No barregis descripció i frase dins del mateix paràgraf si la descripció no la diu el personatge: separa-les amb `\n\n` i assigna-hi els parlants.
- Mantén la veu del personatge en primera persona només als paràgrafs que li toquen: si diu «em trobes més vell», aquell paràgraf ha de ser seu, no del narrador.
- Exemple antic (no s'ha de fer servir en discursos públics nous):
  ```json
  "text": "La congregació és aquí darrere.\n\n«No volem canviar un Alcalde per un rector», diu una dona gran.\n\nI jo també.",
  "paragraph_speakers": ["Rector Andrés", "narrador", "Rector Andrés"]
  ```

## 6. Checklist abans de publicar un diàleg

- [ ] Cap NPC parla com si hagués viscut abans de l'Apocalipsi.
- [ ] El lore no surt a la salutació: hi ha una opció explícita per preguntar-lo.
- [ ] La branca té 1–3 paràgrafs i una veu pròpia.
- [ ] El personatge no sap més del que hauria de saber.
- [ ] Es respecta el canon d'El Raso (Vàndalos → Alcalde i Carlos → ningú no sap qui són → romanents a les afores).
- [ ] En discursos públics (Rector Andrés), cap narrador: tot el que no és parlat és un beat visual o de so a `acte_public_andres.json`.
- [ ] En diàlegs normals que encara ho requereixin, la narració (el que no diu l'NPC) va en paràgrafs marcats amb `paragraph_speakers: "narrador"`, no dins de la seva veu.
- [ ] S'ha afegit o ampliat una prova a `fib/tests/` (vegeu `test_lore.gd`, `test_dialogue_narration.gd` i `test_acte_public.gd`).
- [ ] Si una opció té `check`, el pas i el fracàs han de deixar estats persistents diferents (mètode, cost o porta tancada); cap opció germana sense check pot arribar al mateix node/estat gratis, i el fracàs no s'ha de poder reintentar tancant i reobrint el diàleg sense un canvi real de condició (vegeu `test_successio_checks.gd`).
- [ ] Si un diàleg esmenta un NPC que pot ser mort, no li ha de demanar al jugador que el convenci ni li ha de fer anar a parlar-hi; cal usar `text_variants` o condicions a les opcions per oferir un discurs viu o mort coherent.
- [ ] Si cal, s'ha actualitzat [[Mecàniques del joc]].

## 7. Fitxers relacionats

- `fib/dialogues/*.json` — tots els diàlegs.
- `fib/dialogues/acte_public_andres.json` — repartiment i beats visuals dels discursos públics del Rector Andrés.
- `fib/scripts/acte_public_director.gd` — director de les converses ambientals i de la mirada guiada.
- `fib/scripts/dialogue_manager.gd` — format de nodes, condicions, efectes i checks.
- `fib/scripts/dialogue_screen.gd` — presentació, paràgrafs i caixa de decisió externa.
- `fib/tests/test_lore.gd`, `fib/tests/test_acte_public.gd` — proves de canon, anacronismes, branques opcionals i acte públic.
- `fib/tools/dialogue_review.py` — eina de revisió de diàlegs (vegeu el §8).
- [[Registre de diàlegs]] — llista generada de tots els diàlegs per zona amb l'estat de revisió.
- [[Mecàniques del joc]] — secció *Diàleg (NPCs)*.

## 8. Flux de treball per reescriure diàlegs

Els textos es reescriuen directament als JSON de `fib/dialogues/` (mai des de l'inspector de Godot). L'estat de cada revisió viu al camp `_review` de l'arrel de cada fitxer —el joc l'ignora— amb `state` (`pending` | `draft` | `reviewed` | `locked`), `zone`, `origin_author`, `origin_since`, `by`, `date` i `notes`. L'origen és només informatiu (autor del primer commit): no prova autoria dels textos, perquè la importació inicial va comprimir l'historial pre-git.

Tot es fa amb una sola eina, des de l'arrel del repo:

```bash
python3 fib/tools/dialogue_review.py seed          # afegeix `_review` als fitxers nous
python3 fib/tools/dialogue_review.py check         # valida estructura (0 errors = bé)
python3 fib/tools/dialogue_review.py status        # recompte per estat i zona
python3 fib/tools/dialogue_review.py mark-reviewed raso_vei --by Martí
python3 fib/tools/dialogue_review.py mark-reviewed --origin-author LibSoc67 --by Martí  # en bloc
python3 fib/tools/dialogue_review.py mark-pending raso_vei
python3 fib/tools/dialogue_review.py register      # regenera [[Registre de diàlegs]]
```

El bucle per NPC: triar el següent pendent al registre → reescriure només textos, etiquetes i variants (no tocar `next`, `condition`, `effects` ni `check` si no és un arranjament anotat) → comprovar-ho al joc (el visor de diàlegs del menú de trampes serveix per llegir tots els nodes) → `mark-reviewed` + `register` → commit petit per NPC o zona. `check --strict` també falla amb els avisos (p. ex. nodes no arribables des de l'inici, que sovint entren per efectes o `start_dialogue_at`).

Amb un diàleg nou cal `seed` + `register` perquè el registre no quedi antiquat; la prova `test_dialogue_review.gd` falla si el registre no conté el seu id, i el `check` falla si el registre escrit no és el que es generaria ara. Si un fitxer nou no cau en cap zona automàtica, afegeix-lo a `ZONE_BY_ID` o `ZONE_PREFIX` de l'eina.

**Revisió per línia.** Quan un diàleg es marca `reviewed`, l'eina guarda a `fib/tools/review_baseline.json` el hash de cada línia tal com s'ha revisat (`baseline` ho fa per a tots els revisats; `mark-reviewed` i el botó ✓ de l'editor ho fan per fitxer). Si després un agent edita o afegeix una línia d'un diàleg revisat, `check` ho avisa per aquella línia (`changed` les llista totes) i l'editor local marca només aquell camp amb «⚠ PER REVISAR» i un botó «✓ Línia revisada»: només cal repassar la línia nova o editada, no tot el diàleg. Desar una edició des de l'editor actualitza la línia base d'aquella línia (l'ha escrita un humà). Els clau de línia són l'id del node (`text`), `node#v0…` per a les variants i `conversa#índex` per a les converses ambientals.

#### Editor local de textos

Per reescriure sense editar JSON cru:

```bash
python3 fib/tools/dialogue_editor.py            # obre http://127.0.0.1:8765
python3 fib/tools/dialogue_editor.py --self-test # prova les substitucions sense servidor
```

L'editor llista els diàlegs per zona amb cerca i filtre d'estat, i per a cada NPC només deixa editar els textos: `text`, `speaker`, l'etiqueta de cada resposta, els `text_variants` i les línies de les converses ambientals (cada conversa és una targeta, amb els dos parlants resolts pel seu nom). L'estructura (`next`, `condition`, `effects`, `check`, `paragraph_speakers`...) es mostra en lectura, amb un candau, i **mai no s'escriu**: el desat substitueix només els literals JSON dels camps editats, de manera que a git només es veu el text canviat. Després de desar valida el fitxer i mostra els avisos; els botons «Revisat» i «Torna a pendent» escriuen el camp `_review` (amb el nom que posis al camp «El teu nom») i regeneren el registre. El visor de diàlegs del menú de trampes (F1) té el mateix filtre d'estat i mostra l'estat a la capçalera de cada NPC.
