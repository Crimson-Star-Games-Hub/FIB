extends Node
## Director de l'**acte públic del Rector Andrés** davant la congregació.
##
## El discurs no es presenta com un diàleg modal: els personatges reals de
## l'església parlen amb subtítols, animació de parla i la mirada del jugador
## enfocada al parlant (el Rector, la congregació o un feligrès concret). La
## caixa de diàleg només s'obre en els moments de decisió (les respostes del
## jugador o l'acció final). Els textos i el repartiment viuen a
## `res://dialogues/acte_public_andres.json`; les opcions, condicions, efectes
## i recompenses continuen vivint a `capella.json` i es resolen amb
## `DialogueManager`.
##
## El node és únic a l'escena de l'església i el fa servir el ganxo
## `NPC.interact_override` del Rector quan el node inicial de `capella.json`
## és una escena pública (acte, repte sense Pilar o proclamació final).

signal event_started(node_id: String)
signal event_finished(node_id: String)

const EVENT_PATH := "res://dialogues/acte_public_andres.json"
const PRIEST_DIALOGUE := &"capella"
const PRIEST_NAME := "Rector Andrés"
const MODAL_OWNER := &"public_act"

# Càmera i ritme.
const FOCUS_DURATION := 0.65
const RETURN_DURATION := 0.45
const BEAT_GAP := 0.5
const MIN_TEXT_TIME := 2.8
const MAX_TEXT_TIME := 8.5
const TIME_PER_CHAR := 0.055
const DEFAULT_SILENT_BEAT := 1.4
const DEFAULT_FALL_BACK_BEAT := 0.15

# Alçades de referència per enfocar caps i busts.
const ACTOR_FOCUS_OFFSET := Vector3(0.0, 1.35, 0.0)
const SEATED_FOCUS_OFFSET := Vector3(0.0, 1.15, 0.0)
const PRIEST_FOCUS_OFFSET := Vector3(0.0, 1.55, 0.0)
const GROUP_FOCUS_FALLBACK := Vector3(0.0, 1.25, -4.5)

## Gestor de diàleg injectable per a les proves. Si és null, es resol l'autoload.
var dialogue_manager: Node = null

## Dades carregades del JSON d'esdeveniments (cast i nodes amb beats).
var data: Dictionary = {}
var _cast: Dictionary = {}
var _nodes: Dictionary = {}
var _loaded := false

var _active := false
var _node_id := ""
var _beats: Array = []
var _beat_i := -1
var _beat_t := 0.0
var _waiting_choice := false
var _choice_list: Array = []
var _actors: Dictionary = {}
var _group: Array = []
var _speaking_npcs: Array = []
var _player: Node3D = null
var _saved_yaw := 0.0
var _saved_pitch := 0.0
var _focus_tween: Tween
var _return_tween: Tween

# Última acció mostrada (útil per a proves i diagnòstic).
var last_focus_role := ""
var last_focus_point := Vector3.ZERO
var last_subtitle_speaker := ""
var last_subtitle_text := ""


func _ready() -> void:
	load_events()


## Carrega el JSON d'escenes públiques. És idempotent i es pot cridar des dels
## tests sense afegir el node a l'arbre.
func load_events() -> void:
	if _loaded:
		return
	_loaded = true
	var text := ""
	if FileAccess.file_exists(EVENT_PATH):
		text = FileAccess.get_file_as_string(EVENT_PATH)
	if text.strip_edges().is_empty():
		push_warning("ActePublicDirector: no s'ha pogut llegir %s" % EVENT_PATH)
		return
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		push_warning("ActePublicDirector: JSON invàlid a %s" % EVENT_PATH)
		return
	data = parsed as Dictionary
	_cast = data.get("cast", {}) as Dictionary
	_nodes = data.get("nodes", {}) as Dictionary


func is_active() -> bool:
	return _active


func has_scripted_node(node_id: String) -> bool:
	load_events()
	return _nodes.has(node_id)


func scripted_node_ids() -> Array:
	load_events()
	return _nodes.keys()


## Cert si el node està esperant una decisió del jugador (caixa oberta o
## pendent de resoldre's en una prova sense HUD).
func is_waiting_choice() -> bool:
	return _waiting_choice


## Punt d'entrada des de `NPC.interact_override`: si el Rector és a punt de
## pronunciar una escena pública, la inicia i retorna cert; si no, retorna fals
## perquè s'obri el diàleg normal.
func try_start_for_npc(npc: NPC) -> bool:
	if _active or npc == null:
		return false
	if npc.dialogue_id != PRIEST_DIALOGUE:
		return false
	var dm := _dialogue_manager()
	if dm == null or not dm.has_method("peek_start_node"):
		return false
	var node_id := String(dm.call("peek_start_node", PRIEST_DIALOGUE))
	if not has_scripted_node(node_id):
		return false
	return start_event(node_id)


## Inicia l'escena pública pel node indicat.
func start_event(node_id: String) -> bool:
	load_events()
	if _active or not _nodes.has(node_id):
		return false
	_active = true
	_node_id = node_id
	_player = _get_player()
	if _player != null:
		_saved_yaw = _player.rotation.y
		var head := _get_head()
		if head != null:
			_saved_pitch = head.rotation.x
	var gs := _game_state()
	if gs != null and gs.has_method("push_modal"):
		gs.call("push_modal", MODAL_OWNER)
	_actors = _collect_actors()
	event_started.emit(node_id)
	_enter_node(node_id)
	return true


func _process(delta: float) -> void:
	if not _active or _waiting_choice:
		return
	_beat_t -= delta
	if _beat_t <= 0.0:
		_advance_beat()


func _unhandled_input(event: InputEvent) -> void:
	if not _active or _waiting_choice:
		return
	var advance := false
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		advance = mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventKey:
		var key := event as InputEventKey
		advance = key.pressed and not key.echo \
			and key.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]
	if advance:
		_advance_beat()
		get_viewport().set_input_as_handled()


# --- Flux de l'escena ---------------------------------------------------------

func _enter_node(node_id: String) -> void:
	_node_id = node_id
	var node := _dialogue_node(node_id)
	if node.is_empty():
		_finish_event()
		return
	var dm := _dialogue_manager()
	if dm != null and dm.has_method("apply_effects"):
		dm.call("apply_effects", node.get("effects", []))
	var spec: Dictionary = _nodes.get(node_id, {}) as Dictionary
	_beats = (spec.get("beats", []) as Array).duplicate(true)
	_beat_i = -1
	_beat_t = 0.0
	_choice_list = []
	_waiting_choice = false
	if _beats.is_empty():
		_on_beats_finished()
	else:
		_advance_beat()


func _advance_beat() -> void:
	_stop_speakers()
	var hud := _hud()
	if hud != null and hud.has_method("clear_subtitle"):
		hud.call("clear_subtitle")
	_beat_i += 1
	if _beat_i >= _beats.size():
		_on_beats_finished()
		return
	var raw: Variant = _beats[_beat_i]
	if not (raw is Dictionary):
		_beat_t = DEFAULT_FALL_BACK_BEAT
		return
	var beat: Dictionary = raw as Dictionary
	var role := String(beat.get("speaker", ""))
	var focus_role := String(beat.get("focus", role))
	if focus_role == "" or not _cast.has(focus_role):
		focus_role = role
	_focus_role(focus_role)
	var label := _cast_label(role)
	var text := String(beat.get("text", ""))
	if not text.is_empty():
		last_subtitle_speaker = label
		last_subtitle_text = text
		if hud != null and hud.has_method("show_subtitle"):
			hud.call("show_subtitle", label, text, _line_duration(text) + 0.4)
	else:
		last_subtitle_speaker = ""
		last_subtitle_text = ""
	# Qui parla fa el gest de parlar; la congregació sencera en les rèpliques
	# col·lectives. Les pauses visuals sense text només mouen la càmera.
	if _is_group_role(role):
		_set_group_speaking(true)
	else:
		var npc := _actor_for(role)
		if npc != null:
			npc.set_speaking(true)
			_speaking_npcs.append(npc)
	var sfx := String(beat.get("sfx", ""))
	if sfx == "wood_knock":
		AudioDirector.play_impact(&"wood", _group_focus_point())
	_beat_t = float(beat.get("duration", 0.0))
	if _beat_t <= 0.0:
		if text.is_empty():
			_beat_t = DEFAULT_SILENT_BEAT
		else:
			_beat_t = _line_duration(text) + BEAT_GAP


func _on_beats_finished() -> void:
	_stop_speakers()
	var node := _dialogue_node(_node_id)
	var spec: Dictionary = _nodes.get(_node_id, {}) as Dictionary
	var decision: Dictionary = spec.get("decision", {}) as Dictionary
	var dm := _dialogue_manager()
	if decision.is_empty():
		# Continuació automàtica: la primera resposta vàlida del node (que
		# normalment només és una de «Continuar» o «Què cal fer?»).
		if dm == null or not dm.has_method("available_choices_for"):
			_finish_event()
			return
		var auto_choices: Array = dm.call("available_choices_for", node)
		if auto_choices.is_empty():
			_finish_event()
			return
		var auto_choice: Dictionary = auto_choices[0] as Dictionary
		var result: Dictionary = dm.call("resolve_choice", auto_choice, true)
		_follow_result(result, auto_choice)
		return
	if dm == null or not dm.has_method("available_choices_for"):
		_finish_event()
		return
	_choice_list = dm.call("available_choices_for", node) as Array
	var speaker_role := String(decision.get("speaker", "rector"))
	var speaker_label := _cast_label(speaker_role)
	var prompt := String(decision.get("prompt", node.get("text", "")))
	var hud := _hud()
	if hud != null and hud.has_method("clear_subtitle"):
		hud.call("clear_subtitle")
	_waiting_choice = true
	if hud != null and hud.has_method("show_decision"):
		hud.call("show_decision", speaker_label, prompt, _choice_list,
			Callable(self, "_on_choice_selected"), dm)


## Callback de la caixa de decisió externa del HUD.
func _on_choice_selected(index: int) -> void:
	if not _active or not _waiting_choice:
		return
	if index < 0 or index >= _choice_list.size():
		return
	_waiting_choice = false
	var choice: Dictionary = _choice_list[index] as Dictionary
	_choice_list = []
	var dm := _dialogue_manager()
	if dm == null:
		_finish_event()
		return
	var result: Dictionary = dm.call("resolve_choice", choice, true)
	_follow_result(result, choice)


func _follow_result(result: Dictionary, choice: Dictionary) -> void:
	var action := String(result.get("action", ""))
	if action == "epilogue":
		var epilogue_id := String(choice.get("epilogue", ""))
		_finish_event()
		var dm_ep := _dialogue_manager()
		if dm_ep != null and epilogue_id != "" and dm_ep.has_method("request_epilogue"):
			dm_ep.call("request_epilogue", StringName(epilogue_id))
		return
	if action == "end":
		_finish_event()
		return
	if action != "":
		# Altres accions no s'usen en aquestes escenes, però no les deixem
		# penjades: tanquem l'escena i les deleguem al DialogueManager.
		_finish_event()
		var dm_act := _dialogue_manager()
		if dm_act != null and dm_act.has_method("handle_external_action"):
			dm_act.call("handle_external_action", action, choice)
		return
	var next_raw: Variant = result.get("next", null)
	if next_raw == null or String(next_raw).is_empty():
		_finish_event()
		return
	var next_id := String(next_raw)
	if has_scripted_node(next_id):
		_enter_node(next_id)
		return
	# El discurs encadena amb una conversa normal del mateix Rector.
	var dm_next := _dialogue_manager()
	_finish_event()
	if dm_next != null and dm_next.has_method("start_dialogue_at"):
		dm_next.call("start_dialogue_at", PRIEST_DIALOGUE, PRIEST_NAME, next_id)


func _finish_event() -> void:
	if not _active:
		return
	var ended_node := _node_id
	_stop_speakers()
	var hud := _hud()
	if hud != null:
		if hud.has_method("clear_subtitle"):
			hud.call("clear_subtitle")
		if hud.has_method("hide_decision"):
			hud.call("hide_decision")
	_restore_player_view()
	var gs := _game_state()
	if gs != null and gs.has_method("pop_modal"):
		gs.call("pop_modal", MODAL_OWNER)
	_active = false
	_waiting_choice = false
	_node_id = ""
	_beats = []
	_beat_i = -1
	_beat_t = 0.0
	_choice_list = []
	_actors = {}
	_group = []
	event_finished.emit(ended_node)


# --- Repartiment i focus ------------------------------------------------------

func _collect_actors() -> Dictionary:
	var out: Dictionary = {}
	_group = []
	if not is_inside_tree():
		return out
	var npcs: Array = []
	for n in get_tree().get_nodes_in_group("npcs"):
		var npc := n as NPC
		if npc == null or not is_instance_valid(npc):
			continue
		if npc.is_dead() or npc.is_away() or npc.is_sleeping() or not npc.visible:
			continue
		npcs.append(npc)
	var used: Dictionary = {}
	for n in npcs:
		var npc := n as NPC
		if npc.dialogue_id == PRIEST_DIALOGUE:
			out["rector"] = npc
			used[npc.get_instance_id()] = true
			break
	for n in npcs:
		var npc := n as NPC
		if npc.dialogue_id == &"pilar" or String(npc.name) == "Pilar":
			out["pilar"] = npc
			used[npc.get_instance_id()] = true
			break
	for raw_role in _cast.keys():
		var role := String(raw_role)
		if role in ["rector", "pilar", "congregacio"]:
			continue
		var spec: Dictionary = _cast[raw_role] as Dictionary
		if String(spec.get("source", "")) != "habitant":
			continue
		var wanted_id := String(spec.get("id", ""))
		var found: NPC = null
		for n in npcs:
			var npc := n as NPC
			if used.has(npc.get_instance_id()):
				continue
			if String(npc.name) == wanted_id:
				found = npc
				break
		if found == null:
			for n in npcs:
				var npc2 := n as NPC
				if used.has(npc2.get_instance_id()):
					continue
				if String(npc2.persistent_id).begins_with("raso_habitant_"):
					found = npc2
					break
		if found != null:
			out[role] = found
			used[found.get_instance_id()] = true
	for n in npcs:
		var npc := n as NPC
		if npc.dialogue_id == PRIEST_DIALOGUE:
			continue
		_group.append(npc)
	return out


func _actor_for(role: String) -> NPC:
	if not _actors.has(role):
		return null
	return _actors[role] as NPC


func _is_group_role(role: String) -> bool:
	var spec: Dictionary = _cast.get(role, {}) as Dictionary
	return role == "congregacio" or String(spec.get("source", "")) == "group"


func _cast_label(role: String) -> String:
	var spec: Dictionary = _cast.get(role, {}) as Dictionary
	return String(spec.get("label", role))


func _actor_focus_point(npc: NPC) -> Vector3:
	if npc == null:
		return _group_focus_point()
	if npc.dialogue_id == PRIEST_DIALOGUE:
		return npc.global_position + PRIEST_FOCUS_OFFSET
	if npc.daily_pose == &"sit" or npc.dialogue_id == &"pilar":
		return npc.global_position + SEATED_FOCUS_OFFSET
	return npc.global_position + ACTOR_FOCUS_OFFSET


func _group_focus_point() -> Vector3:
	if _group.is_empty():
		return GROUP_FOCUS_FALLBACK
	var sum := Vector3.ZERO
	var count := 0
	for raw in _group:
		var npc := raw as NPC
		if npc == null or not is_instance_valid(npc) or npc.is_dead():
			continue
		sum += npc.global_position
		count += 1
	if count == 0:
		return GROUP_FOCUS_FALLBACK
	return sum / float(count) + Vector3(0.0, 1.15, 0.0)


func _focus_role(role: String) -> void:
	last_focus_role = role
	var target := Vector3.ZERO
	var npc := _actor_for(role)
	if role == "congregacio" or npc == null or _is_group_role(role):
		target = _group_focus_point()
	else:
		target = _actor_focus_point(npc)
	last_focus_point = target
	_focus_player_on(target)


## Angles de mirada (yaw del cos, pitch del cap) per enfocar `target` des dels
## ulls. Funció pura perquè es pugui provar sense càmera.
static func look_angles(eye: Vector3, target: Vector3, current_yaw: float) -> Vector2:
	var to := target - eye
	var flat := Vector2(to.x, to.z).length()
	if flat < 0.001:
		return Vector2(current_yaw, 0.0)
	var yaw := atan2(-to.x, -to.z)
	var delta := wrapf(yaw - current_yaw, -PI, PI)
	var pitch := clampf(atan2(to.y, flat), deg_to_rad(-50.0), deg_to_rad(40.0))
	return Vector2(current_yaw + delta, pitch)


func _focus_player_on(point: Vector3) -> void:
	if _player == null:
		return
	var head := _get_head()
	var eye := _player.global_position + Vector3(0.0, 1.6, 0.0)
	if head != null:
		eye = head.global_position
	var angles := look_angles(eye, point, _player.rotation.y)
	if _focus_tween != null and _focus_tween.is_valid():
		_focus_tween.kill()
	if not is_inside_tree():
		_player.rotation.y = angles.x
		if head != null:
			head.rotation.x = angles.y
		return
	_focus_tween = create_tween().set_parallel(true)
	_focus_tween.tween_property(_player, "rotation:y", angles.x, FOCUS_DURATION) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if head != null:
		_focus_tween.tween_property(head, "rotation:x", angles.y, FOCUS_DURATION) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _restore_player_view() -> void:
	if _player == null:
		return
	if _focus_tween != null and _focus_tween.is_valid():
		_focus_tween.kill()
	var head := _get_head()
	if not is_inside_tree():
		_player.rotation.y = _saved_yaw
		if head != null:
			head.rotation.x = _saved_pitch
		return
	if _return_tween != null and _return_tween.is_valid():
		_return_tween.kill()
	_return_tween = create_tween().set_parallel(true)
	_return_tween.tween_property(_player, "rotation:y", _saved_yaw, RETURN_DURATION) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if head != null:
		_return_tween.tween_property(head, "rotation:x", _saved_pitch, RETURN_DURATION) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _set_group_speaking(on: bool) -> void:
	for raw in _group:
		var npc := raw as NPC
		if npc != null and is_instance_valid(npc):
			npc.set_speaking(on)


func _stop_speakers() -> void:
	for raw in _speaking_npcs:
		var npc := raw as NPC
		if npc != null and is_instance_valid(npc):
			npc.set_speaking(false)
	_speaking_npcs.clear()
	_set_group_speaking(false)


func _line_duration(text: String) -> float:
	return clampf(MIN_TEXT_TIME + float(text.length()) * TIME_PER_CHAR,
		MIN_TEXT_TIME, MAX_TEXT_TIME)


# --- Utilitats ----------------------------------------------------------------

func _dialogue_node(node_id: String) -> Dictionary:
	var dm := _dialogue_manager()
	if dm == null or not dm.has_method("load_dialogue"):
		return {}
	var dlg: Dictionary = dm.call("load_dialogue", PRIEST_DIALOGUE) as Dictionary
	return (dlg.get("nodes", {}) as Dictionary).get(node_id, {}) as Dictionary


func _dialogue_manager() -> Node:
	if dialogue_manager != null and is_instance_valid(dialogue_manager):
		return dialogue_manager
	if not is_inside_tree():
		return null
	return get_tree().root.get_node_or_null("DialogueManager")


func _game_state() -> Node:
	if not is_inside_tree():
		return null
	return get_tree().root.get_node_or_null("GameState")


func _get_player() -> Node3D:
	if not is_inside_tree():
		return null
	return get_tree().get_first_node_in_group("player") as Node3D


func _get_head() -> Node3D:
	if _player == null or not is_instance_valid(_player):
		return null
	return _player.get_node_or_null("Head") as Node3D


func _hud() -> Node:
	if not is_inside_tree():
		return null
	return get_tree().get_first_node_in_group("hud")
