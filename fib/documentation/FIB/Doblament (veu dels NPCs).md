---
tags: [documentacio, dialegs, audio]
---

# Doblament (veu dels NPCs)

Sistema que dona **veu parlada** als NPCs. La pantalla de diàleg mostra el text i, alhora, reprodueix l'àudio del paràgraf. Si un paràgraf no té àudio, el joc funciona exactament igual: només es mostra el text.

> [!warning] Llicència
> Les veus es generen amb **OmniVoice** (`k2-fsa/OmniVoice`) des de VoiceStudio. El model **no té llicència comercial**: aquest projecte és d'ús personal i no es distribueix. Si algun dia es publica, cal regenerar tots els àudios amb un motor amb llicència compatible.

## Peces

| Peça | Fitxer | Funció |
|---|---|---|
| Resolució en joc | `scripts/voice_lines.gd` (`VoiceLines`) | Llegeix el manifest i dona l'`AudioStream` d'un paràgraf. |
| Reproductor | `scripts/dialogue_screen.gd` | Un `AudioStreamPlayer` que sona amb el text i s'atura en saltar-lo o tancar el diàleg. |
| Clau de veu | `scripts/dialogue_manager.gd` | `get_current_node()` afegeix `npc_id`, `node_id` i `paragraph_index`. |
| Generador | `tools/voice_gen.py` | Parteix els diàlegs en paràgrafs, crea el perfil de veu del NPC si cal, crida l'API i escriu els àudios i el manifest. |
| Configuració | `dialogues/voices/voices.json` | Adreça de l'API, format, idioma i el **perfil de veu** de cada NPC. |
| Perfil de veu | VoiceStudio (`FIB <Nom>`) | Mostra de referència fixa d'on es clonen totes les línies del NPC. |
| Manifest | `dialogues/voices/manifest.json` | Mapa `npc/node/paràgraf` → fitxer d'àudio + hash del text + perfil i ritme amb què es va generar. |
| Àudios | `assets/Voice/<npc>/<node>__<paràgraf>.mp3` | Un fitxer per paràgraf (MP3 mono, 24 kHz d'origen). |

La clau és **`npc/node/paràgraf`** i el paràgraf és exactament el tros de text que `DialogueManager._split_paragraphs()` mostra de cop (separació per `\n\n`). Així la veu sempre coincideix amb el text que hi ha a la pantalla.

Els paràgrafs narrats (`paragraph_speakers` amb el valor `narrador`) i els posats en boca d'un altre personatge **no es doblen** amb la veu de l'NPC: el generador els salta i la pantalla de diàleg no els reprodueix.

## Requisits

1. **VoiceStudio** obert amb el motor **OmniVoice** actiu.
2. L'API escolta a `http://127.0.0.1:3900` (port fix de l'aplicació; es pot canviar a `dialogues/voices/voices.json`).
3. Python 3 al PATH.

## Ordre d'execució

```bash
cd F:\FIB

# 1. Sentir candidats de veu (opcional; deixa els fitxers a %TEMP%\fib_voice_audition)
python fib\tools\voice_gen.py --npc doctor_garcia --audition 101,202,303,606

# 2. Generar (només el que falta o ha canviat de text)
python fib\tools\voice_gen.py --npc doctor_garcia

# 3. Regenerar-ho tot encara que estigui al dia
python fib\tools\voice_gen.py --npc doctor_garcia --force

# 4. Comprovar que cap àudio ha quedat vell
python fib\tools\voice_gen.py --check
```

Cada àudio genera el seu `.import` quan l'editor de Godot té el projecte obert; si has generat amb l'editor tancat, obre'l un moment abans de jugar.

## Triar la veu d'un NPC

OmniVoice funciona en mode **automàtic**: sense cap referència, el model tria un parlant **a cada petició**, encara que el `seed` sigui el mateix. Per això cada NPC té un **perfil de veu** a VoiceStudio (`FIB <Nom>`) que fixa la mostra de referència, i tots els paràgrafs es clonen d'aquell perfil. Així el personatge sona igual tota la conversa i entre partides.

A `dialogues/voices/voices.json`:

```json
{
  "doctor_garcia": {
    "profile": "FIB Doctor Garcia",
    "seed": 606,
    "speed": 0.8
  }
}
```

- **`profile`** — nom del perfil a VoiceStudio. Si no existeix, el generador el crea sol: agafa el primer paràgraf del NPC, en fa una mostra amb el `seed` i la desa com a referència (`kind: clone`). A partir d'aquí, tots els àudios surten d'aquella veu.
- **`seed`** — només s'usa per **crear** la mostra inicial del perfil (i per a `--audition`). Un cop el perfil existeix, canviar el seed no canvia la veu.
- **`speed`** — ritme de la parla (`1.0` = normal; més baix = més pausat, **sense canviar el to**, que és el que passa si alenteixes l'àudio al reproductor). El Doctor Garcia va a **0,8** perquè sonés massa ràpid a 0,97.
- **`language`** ha de ser `"catalan"` (OmniVoice en porta 657).

### Ritme de la veu (`speed`)

El paràmetre afecta el **temps**, no el to: la mateixa línia de 221 caràcters dura 11,24 s a `0.97`, 12,29 s a `0.90`, 12,55 s a `0.85` i **13,70 s a `0.80`**. Per sota de ~0,85 la corba s'aplana (gairebé no guanya més lentitud) i a `0.80` ja és un 22 % més lenta que el valor original.

Com que el ritme no el pot aplicar el joc en calent (canviaria el to), cada canvi de `speed` obliga a **regenerar** els àudios del NPC. El generador ho detecta sol: desa el ritme al manifest i `--check` marca com a vells tots els paràgrafs amb un `speed` diferent, de manera que n'hi ha prou d'executar `python fib\tools\voice_gen.py --npc <npc_id>`. Un àudio generat amb `speed: 0.8` sona bé i se li entén el text (verificat amb l'ASR de VoiceStudio).

Per **canviar la veu** d'un NPC que ja té perfil: posa-li un nom nou (`"FIB Doctor Garcia v2"`) i torna a generar amb `--force`. El perfil vell es pot esborrar des de VoiceStudio.

Per triar el `seed` inicial, genera mostres amb `--audition` i escolta-les: el to de veu (F0) de cada seed és molt diferent i es nota de seguida.

## Afegir el doblatge d'un NPC nou

1. Afegeix l'entrada a `dialogues/voices/voices.json` amb un `profile` nou (`"FIB <Nom>"`) i un `seed` lliure.
2. Executa `python fib\tools\voice_gen.py --npc <npc_id>`. El perfil es crea sol la primera vegada.
3. Comprova amb `python fib\tools\voice_gen.py --check` que no queda res pendent.
4. No cal tocar cap script: `VoiceLines` llegeix el manifest i la pantalla de diàleg ja el consulta.

> [!tip] Una sola veu per NPC
> El `seed` **no** fixa el parlant entre peticions diferents (cada paràgraf sortia amb una veu). Per això cada NPC té un perfil de veu a VoiceStudio: la mostra es genera un cop amb el `seed` i totes les línies es clonen d'ella. Si un NPC sona diferent a cada paràgraf, és que el manifest no apunta al perfil: torna a executar el generador.

## Text canviat = àudio vell

El manifest desa un hash del text de cada paràgraf (`sha256` escurçat) **i el ritme** amb què es va generar. Si algú edita un diàleg o canvia el `speed` d'un NPC, `--check` ho detecta (`amb text, veu o ritme canviats`) i la suite `tests/test_voice_lines.gd` falla amb el nom del node afectat. La solució és tornar a executar el generador: només refà els paràgrafs que han canviat.

## Una línia sona un cop per diàleg

Dins d'un mateix diàleg, cada paràgraf sona **una sola vegada**. Si el diàleg torna a passar per un node ja visitat (per exemple, el node d'on parteixen les opcions), el text es torna a mostrar però la veu no es repeteix.

El control viu a `VoiceLines`: `begin_session()` en obrir i en tancar el diàleg, i `claim(clau)` abans de reproduir. Si la clau ja s'ha dit en aquest diàleg, es mostra el text sense veu. Saltar el text compta com a línia dita. En tancar el diàleg del tot i tornar-hi a parlar, totes les línies tornen a sonar.

## Repartiment configurat (2026-12-22)

`dialogues/voices/voices.json` ja té `profile`, `seed` i `speed` per a **31 personatges** (tot el repartiment d'El Raso, el Motel, l'Ajuntament, els Vàndalos, la mansió i el Banquet), a més del Doctor Garcia. Els MP3 encara s'han de generar obrir VoiceStudio i executant `python fib\tools\voice_gen.py --npc <npc_id>` per a cada entrada; fins llavors el joc mostra només el text per a aquells NPCs (el sistema `VoiceLines` ja ho suporta sense errors). Per comprovar-ho tot: `python fib\tools\voice_gen.py --check`.

## Limitacions actuals

- Només estan doblats els **diàlegs de conversa amb el jugador**. Les converses ambientals entre NPCs (`dialogues/converses_npc.json`) i les `proximity_line` que surten com a subtítol al HUD encara no tenen veu (vegeu [[TO DO]]).
- El repartiment d'El Raso ja té perfils i llavors configurats, però els àudios s'han de generar encara amb VoiceStudio (vegeu *Repartiment configurat*).
- Saltar el text amb un clic o una tecla **atura també la veu** (és el comportament esperat en un RPG).
- No hi ha encara control de volum de veu a les opcions: sona pel bus `Master`.

## Proves

`tests/test_voice_lines.gd` comprova que:

- el manifest és vàlid i no apunta a cap fitxer inexistent;
- el Doctor Garcia té veu per a **cada** paràgraf i el hash del text coincideix;
- **tots** els paràgrafs del Doctor Garcia venen del mateix perfil de veu (regressió del dia que cada paràgraf sonava diferent);
- tots els àudios porten el **mateix ritme** que declara `voices.json` (regressió dels àudios que es queden amb el `speed` vell);
- un node o un NPC sense doblatge retorna ruta buida i àudio `null` sense errors;
- `DialogueManager.get_current_node()` publica `npc_id`, `node_id` i `paragraph_index`;
- la pantalla de diàleg demana l'àudio i l'atura en saltar el text;
- una línia repetida dins del mateix diàleg només sona un cop, i torna a sonar en obrir un diàleg nou.
