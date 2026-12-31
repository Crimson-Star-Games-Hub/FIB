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
| `modes` | Com es viatja: `peu`, `vehicle`, `caravana` |
| `provinces` | Opcional. Províncies on pot passar. La primera meitat del camí és de la de sortida i la segona, de la d'arribada |
| `hours` | Opcional. `[de, fins]`, per exemple `[20, 5]` per a la nit |
| `condition` | Opcional. Qualsevol condició dels diàlegs (flag, relació, objecte...). Per a la nit fes servir `hours`, no `night` |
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

- **Sempre hi ha d'haver una resposta que no demani res**: ni Vaines, ni objectes, ni litres. Pot costar hores.
- **Fallar ha de costar alguna cosa** i ha de portar a un text diferent.
- Dos paràgrafs curts com a molt, i res que assenyali si el jugador és home o dona.
- Els controls van de **12 a 20**.

## Provar-lo

1. `run_tests.bat travel_events` comprova que tot porta a algun lloc i que ningú no s'hi queda encallat.
2. Al joc, al menú de trampes [F1], tria'l a **«Pròxim viatge»** i viatja on vulguis.

Codi: `travel_events.gd` (sorteig, respostes i efectes), `journey.gd` (el viatge en curs), `road_log.gd` (el que es desa) i `travel_screen.gd` (la pantalla), a `fib/scripts/travel/`.
