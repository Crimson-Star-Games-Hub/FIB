---
tags: [guia, mecanica, viatges, narrativa]
---

# Escriure esdeveniments de viatge

Un esdeveniment del camí és **un fitxer JSON** a `fib/travel_events/`. El nom del fitxer n'és l'id i no cal registrar-lo enlloc: en desar-lo ja entra al sorteig. Abans d'escriure'n cap, llegeix la [[Guia de diàlegs i lore]].

## Exemple

```json
{
  "title": "Un pi a la carretera",
  "modes": ["vehicle", "caravana"],
  "nodes": {
    "inici": {
      "text": "Un pi travessa la carretera de cuneta a cuneta.",
      "choices": [
        {"label": "Apartar-lo.", "check": {"attr": "violencia", "min": 12}, "next": "apartat", "next_fail": "esquena"},
        {"label": "Fer volta.", "modes": ["vehicle"], "effects": [{"litres": -3}], "next": "volta"},
        {"label": "Tallar-lo.", "effects": [{"hours": 3}], "next": null}
      ]
    },
    "apartat": {"text": "El tronc roda cuneta avall."},
    "esquena": {"text": "L'esquena et fa un cruixit.", "effects": [{"wound": 0.1}]},
    "volta": {"text": "La pista torna a sortir a l'asfalt."}
  }
}
```

## L'esdeveniment

| Camp | Què és |
|---|---|
| `title` | Títol del panell |
| `type` | Opcional. `lluita` o `lloc`; sense, és de text. Diu quant pesa al sorteig (text 60, lluita 25, lloc 15). En un viatge no hi ha mai dues lluites. Els que porten a una carretera amb `OBERT` són `lloc` |
| `modes` | Com es viatja: `peu`, `vehicle`, `caravana`, `tren` |
| `provinces` | Opcional. Províncies on pot passar. La primera meitat del camí és de la de sortida i la segona, de la d'arribada |
| `hours` | Opcional. `[de, fins]`, per exemple `[20, 5]` per a la nit |
| `condition` | Opcional. Qualsevol condició dels diàlegs (flag, relació, objecte...). Per a la nit fes servir `hours`, no `night` |
| `escort` | Opcional. `true`: només surt anant d'escorta amb la caravana, i sempre primer |
| `always` | Opcional. `true`: no va per sort. Mentre es compleixi la condició, surt sempre a mig camí, i sol |
| `between` | Opcional. `[província, província]`: només en viatges entre aquestes dues, en qualsevol sentit |
| `nodes` | Els textos. Sempre es comença per `inici` |

## El node

- `text`, o `texts` amb un text per a cada mitjà.
- `effects`: el que passa en arribar-hi.
- `choices`: les respostes. Sense respostes, surt «Continuar el camí».

## La resposta

| Camp | Què és |
|---|---|
| `label` | El text. **No hi escriguis el preu ni l'atribut**: surten sols de `effects` i `check` |
| `modes`, `condition` | Opcionals. Quan es veu |
| `effects` | El preu, que es paga sempre |
| `check` | Control d'atribut: si se supera va a `next`; si no, a `next_fail` |
| `chance` | De 0 a 1. Com un control, però decideix la sort. El botó hi posa «arriscat» |
| `next` | On porta. `null` és seguir el camí |
| `divert` | Lloc on el viatge s'acaba abans d'hora (ha de tenir `global` a `LOCATIONS`). Amb vehicle, s'hi aparca i torna el combustible que faltava per gastar. Exemple: `venta_del_port` |

## Portar a una escena de carretera

Una resposta amb `scene` deixa el viatge a mitges i obre `scenes/carretera.tscn` amb la taula `scripts/travel/road/carretera_<scene>.gd`. El botó hi afegeix «(a la carretera)».

| Camp | A quin node es continua |
|---|---|
| `next` | La carretera ha quedat lliure |
| `next_pass` | A peu: s'ha arribat a l'altre cap sense deixar-la lliure |
| `next_turn` | S'ha fet mitja volta. **Obligatori**; el que costa són els `effects` d'aquell node, i el panell ja ho diu |
| `next_fail` | S'ha perdut el camió de l'escorta |

Si en falta un, es fa servir `next`. En cotxe i a peu el preu és diferent: escriu dues respostes amb `modes`.

Les taules disponibles són `bandits`, `gossos`, `comboi`, `escorta`, `os`, `supermercat` i `gasolinera`. Del tren no es pot baixar a cap carretera. Per fer-ne una de nova, copia'n una: les posicions són metres a la dreta de l'eix i al llarg de la carretera (`RoadTerrain`), i el que tenen en comú és a `carretera_base.gd`. Per veure-la des de l'editor, obre l'escena, tria-la al camp `place` i prem F6.

A més de les peces, els focs i els enemics, una taula pot portar:

| Constant | Què és |
|---|---|
| `RECTA` | La carretera no fa corba en aquest tram |
| `ESPLANADA` | Rectangle pla i pavimentat, per a un edifici: no hi surten herba, murs ni restes |
| `SOLIDS` | Caixes de col·lisió per a peces que no en porten |
| `RETOLS` | Rètols de comerç (de `caos_signs.gd`, en castellà), amb posició i mida |
| `VAQUES`, `TAQUES` | Vaques mortes i taques de sang |
| `GENT` | Persones que no són enemigues, amb el seu diàleg `carretera_<id>.json` |
| `OBERT` | És un lloc interessant: no barra mai el pas |
| `NET`, `FLAG_NET` | Quins enemics cal matar perquè el lloc quedi net, i el flag que ho diu als diàlegs |
| `PERMIS` | Flag que deixa agafar el que hi ha. Sense, és robar: si algú et veu, s'hi giren tots |

Les peces `RB_*` són les d'El Raso i les `RV_*`, les de reserva. Els flags que comencen per `carretera_` s'obliden en arribar a la carretera següent.

## Efectes

Propis del camí:

| Efecte | Què fa |
|---|---|
| `{"hours": 3}` | Passen hores |
| `{"litres": -3}` | Treu o afegeix combustible al dipòsit |
| `{"wound": 0.1}` | Treu una part de la salut màxima. Mai no mata |
| `{"item": "racio", "count": 2}` | Dona objectes. Si no hi caben, van al maleter |

També serveixen els dels diàlegs: `vaines`, `spend_vaines`, `take_item`, `heal`, `xp` (amb `once`), `flag`, `faction_relation` i `discover_location`. Superar un control ja dona experiència tot sol, un cop per esdeveniment.

## Regles

- **Sempre hi ha d'haver una resposta que no demani res**: ni Vaines, ni objectes, ni litres, ni lluitar. Pot costar hores.
- **Fallar ha de costar alguna cosa** i ha de portar a un text diferent.
- Dos paràgrafs curts com a molt, i res que assenyali si el jugador és home o dona.
- Els controls van de **12 a 20**.

## Provar-lo

1. `run_tests.bat travel_events` comprova que tot porta a algun lloc i que ningú no s'hi queda encallat.
2. `run_tests.bat carretera` comprova les escenes: peces encavalcades, passos tapats i enemics dins d'una paret.
3. Al joc, al menú de trampes [F1], tria'l a **«Pròxim viatge»** i viatja on vulguis.

Codi: `travel_events.gd` (sorteig, respostes i efectes), `journey.gd` (el viatge en curs), `road_log.gd` (el que es desa) i `travel_screen.gd` (la pantalla), a `fib/scripts/travel/`.
