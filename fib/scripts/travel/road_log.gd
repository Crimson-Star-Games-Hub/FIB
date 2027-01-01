class_name RoadLog
extends RefCounted
## Memòria dels viatges (`GameState.road`): quina sort toca al pròxim i quins esdeveniments ja han sortit.
## Es desa amb la partida, de manera que carregar-la i tornar a sortir no canvia què et toca. També hi ha el
## viatge en curs, que es pot desar mentre s'és a peu en una escena de carretera.

## Principi dels ids persistents del que hi ha en una escena de carretera: enemics, caixes i cadàvers.
const SITE := "carretera_"

## Sort de la partida. Cada viatge en treu la seva, amb el número de viatge.
var _seed := 0
var _journeys := 0
## Esdeveniments que ja han sortit: no es repeteixen fins que han sortit tots els que hi encaixen.
var _seen: Array[String] = []

## Cert des que es paga el viatge fins que s'arriba: entremig no es pot desar, perquè el vehicle ja és
## a la destinació i el jugador encara no.
var travelling := false
## Viatge en curs, o null. L'esborra la primera ubicació de veritat on s'arriba (`location_scene.gd`).
var journey: Journey = null
## Esdeveniment que ha de sortir al pròxim viatge (trampa del menú F1). No es desa.
var forced := ""


func _init() -> void:
	clear()


func clear() -> void:
	_seed = randi()
	_journeys = 0
	_seen.clear()
	travelling = false
	journey = null
	forced = ""


## Sort del pròxim viatge: una per al sorteig i una altra per a les respostes arriscades.
func dice(use := "sorteig") -> RandomNumberGenerator:
	var out := RandomNumberGenerator.new()
	out.seed = hash([_seed, _journeys, use])
	return out


func is_seen(event_id: String) -> bool:
	return event_id in _seen


func forget(event_ids: Array) -> void:
	for id: String in event_ids:
		_seen.erase(id)


## Tanca el sorteig d'un viatge amb els esdeveniments que li han tocat.
func close_draw(event_ids: Array) -> void:
	_journeys += 1
	forced = ""
	for id: String in event_ids:
		if not is_seen(id):
			_seen.append(id)


## Oblida els morts, els ferits, les caixes i el que s'hi va parlar a l'última escena de carretera: la pròxima és nova.
func clear_site() -> void:
	for memory: Dictionary in [GameState.dead_enemies, GameState.actor_states, GameState.looted_items, DialogueManager.flags]:
		for id: String in memory.keys():
			if String(id).begins_with(SITE):
				memory.erase(id)


func to_save_data() -> Dictionary:
	var out := {"seed": _seed, "journeys": _journeys, "seen": _seen.duplicate()}
	if journey != null:
		out["journey"] = journey.to_save_data()
	return out


func restore(data: Dictionary) -> void:
	clear()
	# Una partida d'abans d'aquesta mecànica no en porta: es queda amb la sort nova.
	_seed = int(data.get("seed", _seed))
	_journeys = int(data.get("journeys", 0))
	_seen.assign(data.get("seen", []))
	if data.has("journey"):
		journey = Journey.from_save_data(data["journey"])
