extends Node
## Gestor global de partides (autoload `SaveGame`).
##
## Desa i carrega l'estat persistent del joc en fitxers JSON a
## `user://partides/`: tres ranures manuals i l'autoguardat dels tres últims
## personatges (`autosave` és sempre el del més recent). El guardat és
## atòmic (temporal + còpia de seguretat) i versionat per poder migrar-lo.
##
## També reconstrueix les variants d'arma modificades abans de restaurar
## l'inventari i col·loca el jugador a l'escena i posició desades després que
## `LoadingScreen` acabi de carregar.

signal saved(slot_id: StringName)
signal loaded(slot_id: StringName)
signal save_failed(message: String)

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const SAVE_VERSION := 1
const SAVE_DIR := "user://partides"
const BACKUP_SUFFIX := ".bak"
const AUTO_SLOT := &"autosave"
const MANUAL_SLOTS: Array[StringName] = [&"slot_1", &"slot_2", &"slot_3"]
## Autoguardats, del personatge jugat més recentment al més antic.
const AUTO_SLOTS: Array[StringName] = [&"autosave", &"autosave_2", &"autosave_3"]
const ALL_SLOTS: Array[StringName] = [
	&"autosave", &"autosave_2", &"autosave_3", &"slot_1", &"slot_2", &"slot_3",
]
## Escenes que ja no existeixen: on s'obre una partida que hi era desada.
const RETIRED_SCENES := {"caos_embajada.tscn": "caos_ensanche"}
const AUTOSAVE_DELAY := 1.0
const AUTOSAVE_MIN_INTERVAL_MSEC := 3000

const ZoneRegistryScript := preload("res://scripts/zone_registry.gd")

## Títols visibles de les escenes per a la pantalla de partides (font única a
## `zone_registry.gd`). Es conserva la constant com a àlies per compatibilitat.
static var SCENE_TITLES: Dictionary = ZoneRegistryScript.CARD_TITLES

## Directori de partides. Els tests el canvien per un directori temporal.
var save_dir := SAVE_DIR

## Cert si l'última càrrega ha sortit de la còpia de seguretat perquè la
## partida estava malmesa. El HUD n'avisa el jugador i ho torna a posar a fals.
var recovered_from_backup := false

var _pending_spawn: Dictionary = {}
var _loading := false
var _autosave_pending := false
var _autosave_timer := 0.0
var _last_autosave_msec := -100000


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(true)
	var loading := get_node_or_null("/root/LoadingScreen")
	if loading != null and loading.has_signal("scene_loaded") \
			and not loading.is_connected("scene_loaded", Callable(self, "_on_scene_loaded")):
		loading.connect("scene_loaded", Callable(self, "_on_scene_loaded"))
	var quests := get_node_or_null("/root/QuestManager")
	if quests != null and quests.has_signal("quest_completed") \
			and not quests.is_connected("quest_completed", Callable(self, "_on_quest_completed")):
		quests.connect("quest_completed", Callable(self, "_on_quest_completed"))


func _process(delta: float) -> void:
	if not _autosave_pending:
		return
	_autosave_timer -= delta
	if _autosave_timer > 0.0:
		return
	if not can_save():
		_autosave_pending = false
		return
	if _loading:
		_autosave_timer = 1.0
		return
	if GameState.modal_open:
		_autosave_timer = 0.5
		return
	_autosave_pending = false
	autosave_now()


# --- Consultes -----------------------------------------------------------------

## Cert si es pot guardar ara mateix: hi ha personatge, no és la introducció i
## no està mort ni a mig viatge. El final de la Guàrdia tampoc no es desa: es
## pot tornar a la partida d'abans de lliurar la clau. Un esdeveniment de prova (F1), tampoc.
func can_save() -> bool:
	return not GameState.character_name.is_empty() \
		and not GameState.first_mission \
		and GameState.woke_up \
		and GameState.cheat_event == &"" \
		and not GameState.road.travelling \
		and not bool(DialogueManager.get_flag("final_guarda_actiu", false)) \
		and not GameState.is_dead()


func is_loading() -> bool:
	return _loading


func slot_path(slot_id: StringName) -> String:
	return save_dir.path_join(String(slot_id) + ".json")


func slot_exists(slot_id: StringName) -> bool:
	var path := slot_path(slot_id)
	return FileAccess.file_exists(path) or FileAccess.file_exists(path + BACKUP_SUFFIX)


func has_any_save() -> bool:
	for slot_id in ALL_SLOTS:
		if not read_slot(slot_id).is_empty():
			return true
	return false


## Metadades d'una ranura per a la pantalla de partides (sense carregar-la).
func slot_info(slot_id: StringName) -> Dictionary:
	var data := read_slot(slot_id)
	if data.is_empty():
		return {"slot": slot_id, "exists": false}
	var game: Dictionary = data.get("game", {})
	var character: Dictionary = game.get("character", {})
	var stats: Dictionary = game.get("stats", {})
	var clock: Dictionary = data.get("clock", {})
	var location: Dictionary = data.get("location", {})
	return {
		"slot": slot_id,
		"exists": true,
		"recovered": is_slot_damaged(slot_id),
		"uid": GameState.saved_character_uid(character),
		"name": String(character.get("name", "Sense nom")),
		"level": int(stats.get("level", 1)),
		"day": int(clock.get("day", 1)),
		"zone": zone_title(String(location.get("scene", ""))),
		"scene": String(location.get("scene", "")),
		"saved_at": int(data.get("saved_at", 0)),
	}


## Ranura desada més recentment (buit si no n'hi ha cap). Amb `character_uid`
## només mira les partides d'aquell personatge.
func latest_slot(character_uid := "") -> StringName:
	var best: StringName = &""
	var best_time := -1
	for slot_id in ALL_SLOTS:
		var info := slot_info(slot_id)
		if not bool(info.get("exists", false)):
			continue
		if not character_uid.is_empty() and String(info.get("uid", "")) != character_uid:
			continue
		var t := int(info.get("saved_at", 0))
		if t >= best_time:
			best_time = t
			best = slot_id
	return best


func zone_title(scene_path: String) -> String:
	return ZoneRegistryScript.card_title(scene_path)


# --- Guardar -------------------------------------------------------------------

## Guarda la partida actual a la ranura indicada. Retorna cert si s'ha desat.
func save_to_slot(slot_id: StringName, show_message := true) -> bool:
	if not can_save():
		if show_message:
			save_failed.emit("No es pot guardar en aquest moment.")
		return false
	if _loading:
		if show_message:
			save_failed.emit("S'està carregant una partida.")
		return false
	var data := build_save_data()
	if data.is_empty():
		if show_message:
			save_failed.emit("No hi ha cap estat per guardar.")
		return false
	if not ensure_save_dir():
		if show_message:
			save_failed.emit("No s'ha pogut crear la carpeta de partides.")
		return false
	var path := slot_path(slot_id)
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		if show_message:
			save_failed.emit("No s'ha pogut escriure la partida.")
		return false
	file.store_string(JSON.stringify(_sanitize_for_json(data), "\t"))
	file.close()
	if slot_id == AUTO_SLOT:
		_bring_autosave_to_front()
	# Còpia de seguretat de l'anterior i substitució atòmica. Si l'anterior està
	# malmesa no es copia: es perdria l'última còpia bona.
	if FileAccess.file_exists(path):
		if not _parse_save_file(path).is_empty():
			if FileAccess.file_exists(path + BACKUP_SUFFIX):
				DirAccess.remove_absolute(path + BACKUP_SUFFIX)
			DirAccess.copy_absolute(path, path + BACKUP_SUFFIX)
		DirAccess.remove_absolute(path)
	var err := DirAccess.rename_absolute(tmp, path)
	if err != OK:
		if show_message:
			save_failed.emit("No s'ha pogut finalitzar el guardat.")
		return false
	_last_autosave_msec = Time.get_ticks_msec() if slot_id == AUTO_SLOT else _last_autosave_msec
	saved.emit(slot_id)
	return true


## Prepara `autosave` per al personatge actual: si hi ha el d'un altre, el corre
## cap a les ranures següents en lloc de trepitjar-lo. Amb totes plenes es perd
## el del personatge que fa més temps que no es juga.
func _bring_autosave_to_front() -> void:
	# El seu propi autoguardat, si no la primera ranura lliure, si no l'última.
	var from := AUTO_SLOTS.size() - 1
	for i in range(AUTO_SLOTS.size() - 1, -1, -1):
		if not slot_exists(AUTO_SLOTS[i]):
			from = i
	for i in range(AUTO_SLOTS.size()):
		if String(slot_info(AUTO_SLOTS[i]).get("uid", "")) == GameState.character_uid:
			from = i
			break
	if from == 0:
		return
	var parked := slot_path(AUTO_SLOT) + ".rotacio"
	for suffix in ["", BACKUP_SUFFIX]:
		_move_file(slot_path(AUTO_SLOTS[from]) + suffix, parked + suffix)
		for i in range(from, 0, -1):
			_move_file(slot_path(AUTO_SLOTS[i - 1]) + suffix, slot_path(AUTO_SLOTS[i]) + suffix)
		_move_file(parked + suffix, slot_path(AUTO_SLOT) + suffix)
	# Si el que ha tornat al davant és d'un altre personatge, era el més antic.
	if String(slot_info(AUTO_SLOT).get("uid", GameState.character_uid)) != GameState.character_uid:
		delete_slot(AUTO_SLOT)


func _move_file(from: String, to: String) -> void:
	if FileAccess.file_exists(from):
		DirAccess.rename_absolute(from, to)


## Conveniència per a l'autoguardat. `force` ignora l'interval mínim (en sortir
## del joc, per exemple).
func autosave_now(force := false) -> bool:
	if not can_save():
		return false
	if not force and Time.get_ticks_msec() - _last_autosave_msec < AUTOSAVE_MIN_INTERVAL_MSEC:
		return false
	return save_to_slot(AUTO_SLOT, false)


## Demana un autoguardat amb retard perquè el món i el jugador s'hagin assentat
## (per exemple, just després de canviar d'escena o de completar una missió).
func request_autosave(delay := AUTOSAVE_DELAY) -> void:
	if not can_save():
		return
	_autosave_timer = maxf(0.05, delay)
	_autosave_pending = true


func ensure_save_dir() -> bool:
	var absolute := ProjectSettings.globalize_path(save_dir)
	return DirAccess.make_dir_recursive_absolute(absolute) == OK


## Converteix tipus de Godot que JSON no entén (StringName, vectors) a tipus
## bàsics. Així l'estat de botí o de missions no pot fer fallar l'escriptura.
func _sanitize_for_json(value: Variant) -> Variant:
	match typeof(value):
		TYPE_STRING_NAME:
			return String(value)
		TYPE_VECTOR2:
			var v2: Vector2 = value
			return [v2.x, v2.y]
		TYPE_VECTOR3:
			var v3: Vector3 = value
			return [v3.x, v3.y, v3.z]
		TYPE_COLOR:
			var c: Color = value
			return [c.r, c.g, c.b, c.a]
		TYPE_DICTIONARY:
			var out := {}
			for key in (value as Dictionary).keys():
				out[String(key)] = _sanitize_for_json((value as Dictionary)[key])
			return out
		TYPE_ARRAY:
			var list := []
			for item in (value as Array):
				list.append(_sanitize_for_json(item))
			return list
		TYPE_PACKED_STRING_ARRAY:
			var strings: Array = []
			for item in (value as PackedStringArray):
				strings.append(String(item))
			return strings
	return value


func delete_slot(slot_id: StringName) -> void:
	var path := slot_path(slot_id)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	if FileAccess.file_exists(path + BACKUP_SUFFIX):
		DirAccess.remove_absolute(path + BACKUP_SUFFIX)


## Construeix el diccionari complet que es desa.
func build_save_data() -> Dictionary:
	ActorMemory.remember_all(get_tree())
	var data := {
		"version": SAVE_VERSION,
		"saved_at": int(Time.get_unix_time_from_system()),
		"game": GameState.to_save_data(),
		"flags": DialogueManager.flags.duplicate(true),
		"quests": QuestManager.to_save_data(),
		"shop": {
			"stock": ShopManager.stock.duplicate(true),
			"worn_stock": ShopManager.worn_stock.duplicate(true),
			"sold_today": ShopManager.sold_today.duplicate(true),
			"last_reset_day": ShopManager.last_reset_day,
		},
		"clock": {
			"day": DayNight.day,
			"time_of_day": DayNight.time_of_day,
		},
		"location": _capture_location(),
	}
	return data


func _capture_location() -> Dictionary:
	var tree := get_tree()
	var scene_path := ""
	var position := [0.0, 0.2, 0.0]
	var yaw := 0.0
	var pitch := 0.0
	if tree != null:
		if tree.current_scene != null:
			scene_path = tree.current_scene.scene_file_path
		var player := tree.get_first_node_in_group("player")
		if player is Node3D:
			var body := player as Node3D
			position = [body.global_position.x, body.global_position.y, body.global_position.z]
			yaw = body.rotation.y
			var head := body.get_node_or_null("Head")
			if head is Node3D:
				pitch = (head as Node3D).rotation.x
	return {
		"scene": scene_path,
		"position": position,
		"yaw": yaw,
		"pitch": pitch,
	}


# --- Carregar ------------------------------------------------------------------

## Dades d'una ranura. Si el fitxer falta o està malmès, prova la còpia de
## seguretat. Una partida d'una versió més nova del joc no es dona per malmesa:
## es rebutja sense recórrer a la còpia.
func read_slot(slot_id: StringName) -> Dictionary:
	var path := slot_path(slot_id)
	var data := _parse_save_file(path)
	if data.is_empty():
		data = _parse_save_file(path + BACKUP_SUFFIX)
	if int(data.get("version", 0)) > SAVE_VERSION:
		return {}
	return data


## Cert si la partida només es pot recuperar des de la còpia de seguretat.
func is_slot_damaged(slot_id: StringName) -> bool:
	var path := slot_path(slot_id)
	return _parse_save_file(path).is_empty() \
		and not _parse_save_file(path + BACKUP_SUFFIX).is_empty()


## Llegeix un fitxer de partida ({} si falta o no té el format esperat).
func _parse_save_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	# `JSON.parse` no escriu cap error al registre: aquí un fitxer malmès és un
	# cas previst.
	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Dictionary):
		return {}
	var data: Dictionary = json.data
	return data if data.has("game") else {}


func load_slot(slot_id: StringName) -> bool:
	if _loading:
		return false
	var data := read_slot(slot_id)
	if data.is_empty():
		save_failed.emit("La partida no existeix o està malmesa.")
		return false
	var damaged := is_slot_damaged(slot_id)
	if not _restore_data(data):
		save_failed.emit("No s'ha pogut restaurar la partida.")
		return false
	recovered_from_backup = damaged
	var location: Dictionary = data.get("location", {})
	var scene_path := String(location.get("scene", SceneTransitionsScript.scene_path("hospital")))
	if RETIRED_SCENES.has(scene_path.get_file()):
		# El punt desat era d'un altre edifici: s'hi entra per l'arribada normal.
		scene_path = SceneTransitionsScript.scene_path(RETIRED_SCENES[scene_path.get_file()])
		location = {}
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		scene_path = SceneTransitionsScript.scene_path("hospital")
	_pending_spawn = location
	_loading = true
	get_tree().paused = false
	GameState.clear_modals()
	var loading := get_node_or_null("/root/LoadingScreen")
	if loading != null and loading.has_method("change_scene_to"):
		loading.call("change_scene_to", scene_path, zone_title(scene_path))
	else:
		get_tree().change_scene_to_file(scene_path)
	loaded.emit(slot_id)
	return true


func load_latest_game() -> bool:
	# Primer, la del personatge que es jugava: carregar la d'un altre després de
	# morir seria una sorpresa.
	var slot_id := latest_slot(GameState.character_uid)
	if slot_id == &"":
		slot_id = latest_slot()
	if slot_id == &"":
		return false
	return load_slot(slot_id)


func _restore_data(data: Dictionary) -> bool:
	var game: Dictionary = data.get("game", {})
	if game.is_empty():
		return false
	_reconstruct_item_variants(game.get("variants", {}))

	var clock: Dictionary = data.get("clock", {})
	DayNight.day = maxi(1, int(clock.get("day", 1)))
	DayNight.set_time(float(clock.get("time_of_day", 8.0)))

	if not GameState.restore_from_save_data(game):
		return false

	DialogueManager.flags = data.get("flags", {}).duplicate(true)
	# El compte enrere de sortida de l'Alcalde viu als flags i el rellotge a
	# DayNight: en restaurar-los comprovem si ja ha vençut.
	if DialogueManager.has_method("resolve_mayor_departure"):
		DialogueManager.resolve_mayor_departure()
	TravelDiscovery.migrate(DialogueManager.flags)

	var quests: Dictionary = data.get("quests", {})
	QuestManager.restore_from_save_data(quests)

	var shop: Dictionary = data.get("shop", {})
	ShopManager.stock = shop.get("stock", {}).duplicate(true)
	ShopManager.worn_stock = shop.get("worn_stock", {}).duplicate(true)
	ShopManager.sold_today = shop.get("sold_today", {}).duplicate(true)
	ShopManager.last_reset_day = int(shop.get("last_reset_day", -1))

	var alert := get_node_or_null("/root/FactionAlert")
	if alert != null and alert.has_method("reset"):
		alert.call("reset")
	var panic := get_node_or_null("/root/NpcPanic")
	if panic != null and panic.has_method("reset"):
		panic.call("reset")
	return true


## Recrea a `ItemDB` les variants d'arma (modificades o reanomenades) abans de
## restaurar l'inventari. Sense això les piles quedarien òrfenes.
func _reconstruct_item_variants(variants: Dictionary) -> void:
	ItemDB.clear_dynamic_defs()
	for key in variants.keys():
		var spec: Dictionary = variants[key]
		var base_id := StringName(String(spec.get("base_item_id", "")))
		var base := ItemDB.by_id(base_id)
		if base == null:
			continue
		var mods: Array[StringName] = []
		for raw in spec.get("mods", []):
			mods.append(StringName(String(raw)))
		var built := Crafting.make_modified_def(base, mods)
		if built == null:
			built = base
		var def := built.clone_with_id(StringName(String(key)))
		def.display_name = String(spec.get("display_name", base.display_name))
		def.base_item_id = base_id
		def.mods.assign(mods)
		def.custom_name = String(spec.get("custom_name", ""))
		ItemDB.register(def)


func _on_scene_loaded() -> void:
	if not _pending_spawn.is_empty():
		_apply_pending_spawn()
	_pending_spawn = {}
	_loading = false


func _apply_pending_spawn(target: Node3D = null) -> void:
	var tree := get_tree()
	if tree == null:
		return
	var body := target
	if body == null:
		var player := tree.get_first_node_in_group("player")
		if not (player is Node3D):
			return
		body = player as Node3D
	var raw_pos: Array = _pending_spawn.get("position", [0.0, 0.2, 0.0])
	body.global_position = Vector3(
		float(raw_pos[0]) if raw_pos.size() > 0 else 0.0,
		float(raw_pos[1]) if raw_pos.size() > 1 else 0.2,
		float(raw_pos[2]) if raw_pos.size() > 2 else 0.0
	)
	body.rotation.y = float(_pending_spawn.get("yaw", 0.0))
	if body is CharacterBody3D:
		(body as CharacterBody3D).velocity = Vector3.ZERO
	var head := body.get_node_or_null("Head")
	if head is Node3D:
		(head as Node3D).rotation.x = clampf(
			float(_pending_spawn.get("pitch", 0.0)),
			deg_to_rad(-89.0),
			deg_to_rad(89.0)
		)


func _on_quest_completed(_quest_id: StringName) -> void:
	request_autosave(0.5)
