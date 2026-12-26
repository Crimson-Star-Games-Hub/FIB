class_name HouseDoor
extends Door
## Porta d'una **casa d'un veí de El Raso**.
##
## És una `Door` normal que carrega l'interior reutilitzable de les cases
## (`scenes/casa_raso.tscn`), però abans de canviar d'escena:
##   - desa a `GameState.current_house` quina casa s'obre;
##   - mira quins veïns de la facció **El Raso** t'han vist obrir-la i calcula
##     quant trigaran a arribar-hi (el retard és proporcional a la distància);
##   - deixa la llista a `GameState.house_witnesses` perquè l'interior els faci
##     entrar darrere teu.
##
## També pot quedar **barrada** durant un dia de joc si el propietari t'ha
## enxampat dins i has fugit: `GameState.bar_house()`.

## Velocitat (m/s) amb què suposem que el testimoni travessa el poble fins a
## la porta. Serveix per traduir la distància a segons d'espera.
const WITNESS_WALK_SPEED := 2.4
## Retard mínim: encara que et vegi just al costat, no apareix a l'instant.
const WITNESS_MIN_DELAY := 1.5
## Retard màxim: si et veu des de l'altra punta del poble, no t'esperes mitja hora.
const WITNESS_MAX_DELAY := 30.0
## Marge humà (obrir la porta, decidir-se, arrencar a caminar).
const WITNESS_EXTRA_DELAY := 0.4

## Interval de refresc del prompt mentre el jugador és a prop (per si el dia
## canvia i la casa deixa d'estar barrada).
const PROMPT_REFRESH_INTERVAL := 0.5

## Identificador de la casa (`house_registry.gd`). Buit = porta sense propietari.
@export var house_id: StringName = &""
## Nom visible del propietari per als missatges de porta barrada.
@export var owner_name: String = ""

var _prompt_refresh_t := 0.0


func _process(delta: float) -> void:
	if not _player_nearby:
		return
	_prompt_refresh_t -= delta
	if _prompt_refresh_t > 0.0:
		return
	_prompt_refresh_t = PROMPT_REFRESH_INTERVAL
	_refresh_prompt()


## Retard (segons) abans que un testimoni que era a `distance` metres de la
## porta hi arribi caminant. És una funció pura per poder-la provar.
static func witness_delay(distance: float) -> float:
	var travel := maxf(distance, 0.0) / WITNESS_WALK_SPEED
	return clampf(travel + WITNESS_EXTRA_DELAY, WITNESS_MIN_DELAY, WITNESS_MAX_DELAY)


func _entry_blocked() -> bool:
	if house_id == &"":
		return false
	var gs := _game_state()
	if gs == null or not gs.has_method("is_house_barred"):
		return false
	return bool(gs.call("is_house_barred", house_id))


func _entry_blocked_prompt() -> String:
	return "Barrada [E]"


func _entry_blocked_message() -> String:
	var who := owner_name if not owner_name.is_empty() else "El propietari"
	return "%s no et vol veure avui. Torna-hi un altre dia." % who


## Abans de carregar l'interior: fixa la casa activa i recull els testimonis.
func _begin_transition() -> void:
	if _entry_blocked():
		return
	var gs := _game_state()
	if gs != null:
		if gs.has_method("set_current_house"):
			gs.call("set_current_house", house_id)
		elif gs.has_method("set"):
			gs.set("current_house", house_id)
		if gs.has_method("set_house_witnesses"):
			gs.call("set_house_witnesses", _capture_witnesses())
		elif gs.has_method("set"):
			gs.set("house_witnesses", _capture_witnesses())
	super._begin_transition()


## Retorna la llista de veïns de El Raso que tenen el jugador a la vista en
## aquest moment, amb el retard amb què entraran a la casa.
func _capture_witnesses() -> Array:
	if not is_inside_tree():
		return []
	var witnesses: Array = []
	for node in get_tree().get_nodes_in_group("npcs"):
		var npc := node as NPC
		if npc == null or npc.faction != &"raso":
			continue
		if npc.is_dead() or npc.is_sleeping() or npc.is_going_home():
			continue
		if npc.is_hostile():
			continue
		if not npc.has_line_of_sight_to_player():
			continue
		var distance := npc.global_position.distance_to(global_position)
		witnesses.append({
			"name": npc.display_name,
			"model": String(npc.model_id),
			"dialogue": String(npc.dialogue_id),
			"distance": distance,
			"delay": witness_delay(distance),
		})
	# Primer els que arriben abans: així l'interior els fa entrar en ordre.
	witnesses.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.get("delay", 0.0)) < float(b.get("delay", 0.0)))
	return witnesses


func _game_state() -> Node:
	if not is_inside_tree():
		return null
	return get_tree().root.get_node_or_null("GameState")
