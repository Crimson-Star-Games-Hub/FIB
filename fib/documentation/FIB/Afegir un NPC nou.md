---
tags: [guia, arquitectura, npc]
---

# Afegir un NPC nou

Cada NPC és **una fitxa**: un diccionari amb les seves dades dins del `roster()` del lloc on viu. `scripts/npc_factory.gd` és l'únic lloc que en crea el node.

## Passos

1. **Diàleg** `dialogues/<id>.json`, si en té. Abans, llegeix [[Guia de diàlegs i lore]].
2. **Aspecte:** un perfil a `CharacterStyleLibrary.ROLE_PROFILES` (gènere, pell, cabell, edat i roba). El cos base surt del gènere; no cal tocar `NPC.MODELS`. També es pot reutilitzar un rol que ja existeixi.
3. **Fitxa** al `roster()` del spawner del lloc:

```gdscript
{
	"id": "Rosa", "display_name": GENERIC_NAME,
	"model_id": &"arrabal_vecina", "dialogue_id": &"arrabal_vecino",
	"position": Vector3(4.4, 0.05, 30.0), "yaw": 0.0,
	"patrol_route": [Vector3(4.4, 0.05, 30.0), Vector3(4.4, 0.05, 39.0)],
	"patrol_speed": 0.8, "patrol_wait": 1.8,
},
```

4. **Tests:** `test_npc_factory.gd` revisa sol totes les fitxes dels spawners que hereten de la base: claus correctes, diàleg existent, aspecte i identificadors sense repetir.

## Què hi pot anar

- Qualsevol **propietat de `NPC`** amb el seu nom exacte: `faction`, `max_hp`, `vendor_id`, `schedule`, `home_position`, `sleeps_at_night`... Una clau mal escrita dona error.
- `id` (nom del node), `position`, `yaw`, `home` (casa de `HouseRegistry` on dorm), `groups` i `metas`.
- Sense `patrol_route`, l'NPC es queda quiet al seu lloc.
- **Nom genèric per als genèrics:** un NPC sense diàleg ni funció propis (diàleg compartit, només ambient) no rep nom personal: es diu com la resta de genèrics del lloc («Habitant del Raso», «Supervivent de Ciudad Caos»), perquè el nom propi del rètol sàpiga de seguida que aquell personatge té alguna cosa especial. L'`id` intern sí que pot ser personal (no canviïs els que ja existeixen, vegeu més avall).

## Un lloc nou

El spawner hereta de `scripts/npc_roster_spawner.gd` i només declara dades:

- `roster()` — les fitxes.
- `defaults()` — el que comparteixen totes (facció, si dormen...). Cada fitxa ho pot canviar.
- Si el lloc surt d'una taula (`maqueta_<id>.gd`), l'spawner no va a l'escena: es posa al camp `people` de la fitxa (exemple: `granada.gd`), i també hi haurà les converses amb `"place": "<id>"`.
- `persistent_prefix()` — si retorna `"arrabal"`, la fitxa `Rosa` rep l'identificador `arrabal_rosa` i el flag de mort `arrabal_rosa_mort`. **No el canviïs en un lloc que ja existeix:** les partides desades recorden els morts per aquest nom.

Exemples: `caos_arrabal_spawner.gd` (el més simple) i `raso_npc_spawner.gd` (horaris, cases i església).

Els llocs on qui apareix depèn de la història (`motel`, `esglesia`, `camp`, `ajuntament` i les cases) conserven la seva lògica i criden `NpcFactory.spawn()` amb la fitxa.

## Cost

Perquè segui en un banc, la franja de `schedule` porta `"pose": &"sit"` i `"bench": true`, amb la `position` i el `yaw` del banc.

El codi de cada comportament és en un mòdul `scripts/npc_*.gd`; `npc.gd` només hi delega. Un comportament nou va al mòdul que toqui o en un de nou, no a `npc.gd`.

Els NPCs llunyans s'actualitzen menys sovint (`scripts/npc_lod.gd`); no cal fer res per aprofitar-ho. Si un NPC ha d'actuar sempre a ple ritme encara que sigui lluny, ho decideix `NPC.needs_full_rate()`. Més detall a [[Rendiment i LODs]].
