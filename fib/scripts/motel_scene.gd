extends "res://scripts/location_scene.gd"
## Escena de l'**interior del Motel de El Raso**.
##
## El món el genera `scripts/motel_world.gd` (recepció, passadís i sis
## habitacions) i els NPCs `scripts/motel_spawner.gd` (Elías, Jonatan i María).
##
## Aquesta escena fa de director de la missió **El rescat del Motel**:
##   - Carrega la missió des de `quests/motel/rescat_motel.json` sense esborrar
##     les missions que ja portava la partida.
##   - Escolta els flags del diàleg per fer caure en Jonatan quan el jugador
##     l'executa després de desarmar-lo, fer-lo desaparèixer quan paga el
##     rescat (sencer o regatejat) o quan el convenç/intimida perquè marxi
##     (`motel_jonatan_marxa`), o alliberar la María.
##   - Quan en Jonatan mor en combat (atac directe o trampa del ganivet),
##     marca la missió com a resolta i allibera la María.
##
## L'entrada és a l'oest (X = −18, Z = 0); el jugador apareix a la recepció i
## mira cap al passadís (est).

const QUEST_PATH := "res://quests/motel/rescat_motel.json"
const MARIA_FREED_POSITION := Vector3(-10.5, 0.2, 1.5)
const MARIA_FREED_YAW := PI

var _spawner: Node3D
var _jonatan: NPC
var _maria: NPC
var _dm: Node


func _before_arrival() -> void:
	_load_quest()


func _after_arrival(_arrival_id: StringName, _arrived: bool) -> void:
	MotelLocks.open_what_was_already_used()
	_bind()


func _load_quest() -> void:
	var qm := get_node_or_null("/root/QuestManager")
	if qm == null or not qm.has_method("load_quest_file"):
		return
	if not qm.get_quest(&"rescat_motel").is_empty():
		return
	qm.load_quest_file(QUEST_PATH)


func _bind() -> void:
	_dm = get_node_or_null("/root/DialogueManager")
	if _dm != null and _dm.has_signal("flag_changed"):
		_dm.flag_changed.connect(_on_flag_changed)

	_spawner = get_node_or_null("NPCs")
	if _spawner != null:
		_jonatan = _spawner.get("jonatan") as NPC
		_maria = _spawner.get("maria") as NPC
	if _jonatan != null and is_instance_valid(_jonatan):
		_jonatan.died.connect(_on_jonatan_died)

	# Si la partida ja portava la missió resolta, l'escena ha de reflectir-ho.
	if _dm != null:
		if bool(_dm.get_flag("motel_maria_alliberada", false)):
			_free_maria()
		if bool(_dm.get_flag("motel_pagat", false)) or bool(_dm.get_flag("motel_jonatan_marxa", false)):
			_hide_jonatan()


func _on_flag_changed(flag: String, value: Variant) -> void:
	if not bool(value):
		return
	match flag:
		"motel_pagat", "motel_jonatan_marxa":
			_finish_payment()
		"motel_executat":
			_execute_jonatan()
		"motel_traicio_fallida":
			if _spawner != null and _spawner.has_method("prepare_knife"):
				_spawner.prepare_knife()
		"motel_maria_alliberada", "motel_jonatan_mort":
			_free_maria()


## El jugador paga el rescat (sencer o regatejat) o convenç/intimida/
## desarma en Jonatan perquè marxi. En Jonatan desapareix i la María és lliure.
func _finish_payment() -> void:
	_hide_jonatan()
	_set_flag("motel_resolt", true)
	_set_flag("motel_maria_alliberada", true)


## El jugador desarma en Jonatan amb Astúcia i el dispara. La mort real es
## fa amb una petita pausa perquè el jugador arribi a llegir el diàleg.
func _execute_jonatan() -> void:
	_set_flag("motel_resolt", true)
	_set_flag("motel_maria_alliberada", true)
	if _jonatan != null and is_instance_valid(_jonatan) and not _jonatan.is_dead():
		await get_tree().create_timer(0.45).timeout
		if is_instance_valid(_jonatan) and not _jonatan.is_dead():
			_jonatan.die(false)


## Atac directe o trampa del ganivet: en Jonatan mor en combat, la missió
## es tanca i la María surt.
func _on_jonatan_died(npc: Node) -> void:
	if npc != _jonatan:
		return
	_set_flag("motel_jonatan_mort", true)
	_set_flag("motel_resolt", true)
	_set_flag("motel_maria_alliberada", true)


func _hide_jonatan() -> void:
	if _jonatan == null or not is_instance_valid(_jonatan):
		return
	_jonatan.visible = false
	_jonatan.set_physics_process(false)
	_jonatan.collision_layer = 0
	_jonatan.collision_mask = 0


func _free_maria() -> void:
	if _maria == null or not is_instance_valid(_maria):
		return
	# Si el combat amb en Jonatan ha fet entrar la María a l'amagatall del
	# pànic, en alliberar-la ha de tornar a estar disponible per parlar-hi.
	_maria.calm_from_fear()
	if _spawner != null and _spawner.has_method("mark_maria_freed"):
		_spawner.mark_maria_freed()
	_maria.global_position = MARIA_FREED_POSITION
	_maria.rotation.y = MARIA_FREED_YAW
	_maria.patrol_route = [MARIA_FREED_POSITION]
	_maria.visible = true


func _set_flag(flag: String, value: Variant) -> void:
	if _dm != null and _dm.has_method("set_flag"):
		_dm.set_flag(flag, value)
