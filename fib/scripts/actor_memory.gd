class_name ActorMemory
extends RefCounted
## Recorda com estan els personatges i enemics persistents que segueixen vius:
## la vida que els quedava i, si convé, on eren. Els morts són a
## `GameState.dead_enemies`. L'estat viu a `GameState.actor_states`.
##
## Qui hi vulgui sortir s'apunta a `track()` a `_ready`: es desa en marxar de
## l'escena i cada cop que es guarda la partida.

## Grup dels actors que s'han de recordar en guardar.
const GROUP := &"remembered_actors"
## Hores del joc que triga una ferida a curar-se del tot, i la memòria a caducar.
const HEAL_HOURS := 24.0


## Restaura l'actor i el deixa apuntat. `actor` ha de tenir `persistent_id`,
## `health` i `memory_place()` (posició que s'ha de recordar o `null`).
static func track(actor: Node3D) -> void:
	if StringName(actor.get("persistent_id")).is_empty() or not actor.is_inside_tree():
		return
	var gs = actor.get_node_or_null("/root/GameState")
	if gs == null:
		return
	_restore(actor, gs)
	actor.add_to_group(GROUP)
	# Si mentrestant es carrega una altra partida o comença un personatge nou,
	# el que passi en aquesta escena ja no és de ningú.
	actor.set_meta(&"memory_epoch", gs.state_epoch)
	actor.tree_exiting.connect(remember.bind(actor))


static func remember(actor: Node3D) -> void:
	var gs = actor.get_node_or_null("/root/GameState")
	if gs == null or int(actor.get_meta(&"memory_epoch", -1)) != gs.state_epoch:
		return
	var id := String(actor.get("persistent_id"))
	var health: Health = actor.get("health")
	if health == null or actor.call("is_dead"):
		gs.actor_states.erase(id)
		return
	var place: Variant = actor.call("memory_place")
	if place == null and health.current_hp() >= health.max_hp():
		gs.actor_states.erase(id)
		return
	var state := {"hp": health.current_hp(), "hour": _now(actor)}
	if place is Vector3:
		state["place"] = [place.x, place.y, place.z, actor.rotation.y]
	gs.actor_states[id] = state


## Apunta tots els actors de l'escena actual (just abans de guardar).
static func remember_all(tree: SceneTree) -> void:
	for actor in tree.get_nodes_in_group(GROUP):
		remember(actor)


static func _restore(actor: Node3D, gs) -> void:
	var state: Dictionary = gs.actor_states.get(String(actor.get("persistent_id")), {})
	if state.is_empty():
		return
	var hours := maxf(0.0, _now(actor) - float(state.get("hour", 0.0)))
	if hours >= HEAL_HOURS:
		return
	var health: Health = actor.get("health")
	var hp := float(state.get("hp", health.max_hp())) + health.max_hp() * hours / HEAL_HOURS
	health.set_current_hp(clampf(hp, 1.0, health.max_hp()))
	var place: Array = state.get("place", [])
	if place.size() == 4:
		actor.position = Vector3(float(place[0]), float(place[1]), float(place[2]))
		actor.rotation.y = float(place[3])


static func _now(actor: Node) -> float:
	var clock := actor.get_node_or_null("/root/DayNight")
	return float(clock.call("total_hours")) if clock != null else 0.0
