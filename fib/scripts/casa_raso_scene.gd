extends Node3D
## Director de l'**interior reutilitzable de les cases de El Raso**.
##
## La mateixa escena serveix per a les sis cases dels veïns
## (`house_registry.gd`). Segons `GameState.current_house`:
##   - col·loca el jugador a l'entrada;
##   - si és de nit, fa aparèixer el propietari dins de casa (torna del carrer
##     a dormir) i, si et veu, inicia el diàleg d'intrusió;
##   - fa entrar els testimonis que `HouseDoor` ha desat a
##     `GameState.house_witnesses`, amb el retard proporcional a la distància a
##     què eren de la porta;
##   - quan el primer testimoni arriba, obre el diàleg d'intrusió.
##
## Les respostes del diàleg poden:
##   - sortir de la casa (`action: leave_house`): el director barra la porta
##     aquell dia de joc i torna al carrer;
##   - començar un combat (`action: combat`): el director torna hostils tots els
##     veïns que han entrat;
##   - subornar el propietari (només en cases que ho accepten): el director
##     recorda que ja has pagat i no et barrarà la porta.
##
## La casa no té parets interiors; el mobiliari gran bloqueja el pas
## (`PropCollision`) i les peces petites queden travessables.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const CommunityScript := preload("res://scripts/raso_community.gd")
const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")

## Temps que el propietari triga a reaccionar quan et veu entrar de nit.
const OWNER_REACT_DELAY := 1.1
## Distància a què el testimoni ja et té a mà i comença a parlar.
const ACQUIRE_DISTANCE := 2.3
## Cada quant temps es recalcula el camí del testimoni cap al jugador (segons).
const REPATH_INTERVAL := 0.35
## Temps abans de mostrar el missatge de "t'han vist entrar" (perquè no quedi
## tapat per la fosa de la pantalla de càrrega).
const WITNESS_ANNOUNCE_DELAY := 0.9

var _house_id: StringName = &""
var _house: Dictionary = {}
var _dm: Node
var _player: Node3D

var _confronted := false
var _confronting: NPC
var _leaving := false
var _bribed := false

var _spawned: Array = []
var _witness_queue: Array = []
var _owner_npc: NPC
var _owner_react_t := 0.0
var _owner_confronts := false
var _announce_t := 0.0
var _announce_names: Array = []
var _repath_t := 0.0


func _enter_tree() -> void:
	GameState.first_mission = false
	GameState.modal_open = false


func _ready() -> void:
	_house_id = _active_house_id()
	_house = HouseRegistry.get_house(_house_id)
	# L'escena pot rebre una arribada de `SceneTransitions`; tot seguit la
	# sobreescrivim amb l'entrada exacta de la casa.
	SceneTransitionsScript.apply_pending_arrival(self)
	_place_player_at_entrance()
	_dm = get_node_or_null("/root/DialogueManager")
	_connect_dialogue()
	_spawn_owner_if_home()
	_prepare_witnesses()
	_announce_witnesses()


func _process(delta: float) -> void:
	_announce_t -= delta
	if _announce_t <= 0.0 and not _announce_names.is_empty():
		_show_witness_announcement()
		_announce_names = []
	if _leaving or _confronted:
		return
	# El propietari que ja era a casa reacciona de seguida.
	if _owner_confronts and _owner_npc != null and is_instance_valid(_owner_npc):
		_owner_react_t -= delta
		if _owner_react_t <= 0.0:
			_start_confrontation(_owner_npc)
			return
	# Els testimonis entren amb el retard calculat per `HouseDoor`.
	for entry in _witness_queue:
		if entry.get("npc") != null or bool(entry.get("done", false)):
			continue
		entry["t"] = float(entry.get("t", 0.0)) - delta
		if float(entry["t"]) <= 0.0:
			var spawned := _spawn_witness(entry.get("data", {}))
			entry["npc"] = spawned
			if spawned == null or spawned.is_dead():
				entry["done"] = true
	# Tots els testimonis que ja són a dins persegueixen el jugador.
	_repath_t -= delta
	var repath := _repath_t <= 0.0
	if repath:
		_repath_t = REPATH_INTERVAL
	var player_pos := _player_position()
	for entry in _witness_queue:
		var npc := entry.get("npc") as NPC
		if npc == null or not is_instance_valid(npc) or npc.is_dead():
			continue
		var dist := npc.global_position.distance_to(player_pos)
		if dist <= ACQUIRE_DISTANCE:
			_start_confrontation(npc)
			return
		if repath:
			npc.walk_to_conversation(player_pos, player_pos)


# --- Configuració de l'escena -------------------------------------------------

func _active_house_id() -> StringName:
	var id: StringName = GameState.current_house
	if HouseRegistry.has_house(id):
		return id
	return HouseRegistry.default_id()


func _place_player_at_entrance() -> void:
	_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player == null:
		return
	_player.global_position = CasaRasoLayout.ENTRANCE_POSITION
	_player.rotation.y = CasaRasoLayout.ENTRANCE_YAW


func _connect_dialogue() -> void:
	if _dm == null:
		return
	if _dm.has_signal("house_exit_requested") and not _dm.house_exit_requested.is_connected(_on_leave_house):
		_dm.house_exit_requested.connect(_on_leave_house)
	if _dm.has_signal("combat_requested") and not _dm.combat_requested.is_connected(_on_combat_requested):
		_dm.combat_requested.connect(_on_combat_requested)
	if _dm.has_signal("flag_changed") and not _dm.flag_changed.is_connected(_on_flag_changed):
		_dm.flag_changed.connect(_on_flag_changed)
	if _dm.has_signal("dialogue_ended") and not _dm.dialogue_ended.is_connected(_on_dialogue_ended):
		_dm.dialogue_ended.connect(_on_dialogue_ended)


## De nit, el propietari és a casa. El fem aparèixer a l'interior; si no t'ha
## perdonat, et demanarà explicacions de seguida.
func _spawn_owner_if_home() -> void:
	var clock := get_node_or_null("/root/DayNight")
	if clock == null or not clock.is_night():
		return
	var owner := HouseRegistry.owner_name(_house_id)
	if owner.is_empty():
		return
	var owner_spot: Vector3 = _house.get("owner_spot", Vector3.ZERO)
	_owner_npc = _spawn_npc(owner, String(_house.get("owner_model", "")),
		String(_house.get("owner_dialogue", "")),
		owner_spot,
		float(_house.get("owner_yaw", 0.0)))
	if _owner_npc == null or _owner_npc.is_dead():
		return
	if _already_bribed():
		# Ja has pagat: et deixa fer, però no et treu els ulls de sobre.
		_announce_names.append(owner)
		_announce_t = WITNESS_ANNOUNCE_DELAY
		return
	_owner_confronts = true
	_owner_react_t = OWNER_REACT_DELAY


func _prepare_witnesses() -> void:
	for raw in GameState.take_house_witnesses():
		if not (raw is Dictionary):
			continue
		_witness_queue.append({
			"data": raw,
			"t": maxf(0.2, float(raw.get("delay", 1.5))),
			"npc": null,
		})


func _announce_witnesses() -> void:
	if _witness_queue.is_empty():
		return
	for entry in _witness_queue:
		var data: Dictionary = entry.get("data", {})
		var name := String(data.get("name", ""))
		if not name.is_empty() and not _announce_names.has(name):
			_announce_names.append(name)
	_announce_t = WITNESS_ANNOUNCE_DELAY


func _show_witness_announcement() -> void:
	if _announce_names.is_empty():
		return
	var text := ""
	if _announce_names.size() == 1:
		text = "%s t'ha vist entrar a la casa." % String(_announce_names[0])
	elif _announce_names.size() == 2:
		text = "%s i %s t'han vist entrar a la casa." % [
			String(_announce_names[0]), String(_announce_names[1])]
	else:
		var parts: Array = []
		for i in range(_announce_names.size() - 1):
			parts.append(String(_announce_names[i]))
		text = "%s i %s t'han vist entrar a la casa." % [
			", ".join(PackedStringArray(parts)),
			String(_announce_names[_announce_names.size() - 1])]
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_subtitle"):
		hud.show_subtitle("", text, 3.0)


# --- NPCs ---------------------------------------------------------------------

func _spawn_witness(data: Dictionary) -> NPC:
	var display := String(data.get("name", "Veí"))
	var model := String(data.get("model", ""))
	var dialogue := String(data.get("dialogue", ""))
	return _spawn_npc(display, model, dialogue, CasaRasoLayout.WITNESS_SPAWN, 0.0)


## Crea un NPC controlat per l'escena. Li buidem el `dialogue_id` perquè no
## aparegui el prompt "Parlar [E]": la conversa la gestiona aquest director.
func _spawn_npc(display: String, model: String, dialogue: String, spot: Vector3,
		yaw: float) -> NPC:
	var npc := NPC.new()
	npc.display_name = display
	npc.model_id = StringName(model) if not model.is_empty() else StringName(dialogue)
	npc.dialogue_id = &""
	npc.faction = &"raso"
	npc.sleeps_at_night = false
	npc.home_position = null
	npc.day_position = spot
	npc.position = spot
	npc.rotation.y = yaw
	npc.persistent_id = CommunityScript.unique_persistent_id(display)
	npc.death_flag = CommunityScript.unique_death_flag(display)
	var gs := get_node_or_null("/root/GameState")
	var scene_path := NpcPersistenceScript.scene_path_for(self)
	var state := NpcPersistenceScript.apply(npc, gs, scene_path)
	if state == "absent":
		npc.free()
		return null
	add_child(npc)
	_spawned.append(npc)
	return npc


func _start_confrontation(npc: NPC) -> void:
	if _confronted or _leaving or _dm == null or npc == null:
		return
	if not is_instance_valid(npc):
		return
	_confronted = true
	_confronting = npc
	npc.begin_conversation(_player_position())
	# El flag és comú a totes les cases: es reinicia abans de cada diàleg i el
	# mateix diàleg el posa a cert si el jugador paga.
	_dm.set_flag("casa_suborn_acceptat", false)
	_bribed = false
	var dialogue := HouseRegistry.intrusion_dialogue(_house_id, _already_caught())
	if not _dm.start_dialogue(dialogue, npc.display_name):
		# Si falta el fitxer de diàleg, no deixem el jugador bloquejat.
		_confronted = false
		_confronting = null
		npc.end_conversation()


func _player_position() -> Vector3:
	if _player == null or not is_instance_valid(_player):
		var found := get_tree().get_first_node_in_group("player") as Node3D
		if found != null:
			_player = found
	if _player == null:
		return CasaRasoLayout.ENTRANCE_POSITION
	return _player.global_position


# --- Resolució del diàleg -----------------------------------------------------

func _on_flag_changed(flag: String, value: Variant) -> void:
	if flag == "casa_suborn_acceptat" and bool(value):
		_bribed = true


func _on_dialogue_ended() -> void:
	if _confronting != null and is_instance_valid(_confronting):
		_confronting.end_conversation()
	if _bribed and _dm != null:
		_dm.set_flag("casa_suborn_" + String(_house_id), true)
		_dm.set_flag("casa_suborn_acceptat", false)


## El jugador ha triat sortir. Si no ha pagat, el propietari ho recordarà i
## barrarà la porta fins demà.
func _on_leave_house() -> void:
	if _leaving:
		return
	_leaving = true
	if not _bribed and _dm != null:
		_dm.set_flag("casa_intrusio_" + String(_house_id), true)
		GameState.bar_house(_house_id)
	_leave_to_raso()


## El jugador ha triat enfrontar-s'hi. Tots els veïns que han entrat el
## persegueixen i es recorda la intrusió (sense barrar la porta: està oberta).
func _on_combat_requested(npc_id: StringName) -> void:
	var id := String(npc_id)
	if not id.begins_with("casa_intrusio"):
		return
	if _leaving:
		return
	if _dm != null:
		_dm.set_flag("casa_intrusio_" + String(_house_id), true)
	for node in _spawned:
		if node is NPC and is_instance_valid(node) and not (node as NPC).is_dead():
			(node as NPC).make_hostile()


func _leave_to_raso() -> void:
	GameState.set_pending_arrival(
		StringName("raso_from_casa_" + String(_house_id)))
	LoadingScreen.change_scene_to(SceneTransitionsScript.scene_path("raso"), "EL RASO")


# --- Consultes de flags -------------------------------------------------------

func _already_caught() -> bool:
	if _dm == null:
		return false
	return bool(_dm.get_flag("casa_intrusio_" + String(_house_id), false))


func _already_bribed() -> bool:
	if _dm == null:
		return false
	return bool(_dm.get_flag("casa_suborn_" + String(_house_id), false))
