extends Node
## Director de converses ambientals entre NPCs.
##
## De tant en tant tria dos NPC vius que siguin a prop (mateixa planta, camí
## lliure) i els fa trobar-se: tots dos caminen cap a un punt mig, es posen
## l'un davant de l'altre i mantenen una conversa amb subtítols al HUD.
##
## Només hi ha **una conversa d'NPC alhora** (el node és únic a l'escena i el
## flag `_active` bloqueja qualsevol altra). Les converses viuen a
## `res://dialogues/converses_npc.json` i es poden editar sense tocar codi:
##
##   - `a` i `b`: `dialogue_id` dels dos participants. Amb `"*"` a tots dos,
##     la conversa serveix per a qualsevol parella d'NPC.
##   - `lines`: llista de `{ "speaker": "a"|"b", "text": "..." }`.
##   - `weight` (opcional): pes per a la tria aleatòria.
##   - `place` (opcional): on se sent, el mateix valor que `place` del node. Buit, a la mansió.
##   - `discovers` (opcional): lloc del mapa de què parla. Només compta si el jugador la sent
##     sencera i de prop.
##
## Condicions perquè comenci una conversa: el jugador és prou a prop per
## sentir-la (4,5–14 m del punt mig) però no a tocar dels NPC, no hi ha cap
## modal obert (diàleg, inventari, missions, mapa...), no ha començat el brot
## del virus i els dos NPC són a menys de 18 m amb el camí lliure. Si el
## jugador s'allunya més de 20 m o obre un modal, la conversa s'atura.

const CHATTER_PATH := "res://dialogues/converses_npc.json"

# Ritme entre converses (segons).
const FIRST_DELAY := 9.0
const MIN_GAP := 24.0
const MAX_GAP := 45.0
const RETRY_GAP_MIN := 5.0
const RETRY_GAP_MAX := 9.0

# Condicions de trobada.
const MAX_MEET_DISTANCE := 18.0
const MAX_FLOOR_DIFF := 0.75
const MEET_SPACING := 1.5
const GATHER_TIMEOUT := 8.0
const MIN_PLAYER_DISTANCE := 4.5
const MAX_PLAYER_DISTANCE := 14.0
const ABORT_PLAYER_DISTANCE := 20.0

# Temps dels subtítols.
const FIRST_LINE_DELAY := 0.7
const LINE_GAP := 0.3
const CONVERSATION_COOLDOWN := 240.0

## Grup de converses que se senten en aquesta escena.
@export var place := ""

var _conversations: Array = []
var _recent: Dictionary = {}  # id de conversa -> segons de l'últim ús
var _last_pair := ""

var _active := false
var _phase := ""  # "gather" | "talk"
var _phase_t := 0.0
var _timer := FIRST_DELAY

var _conversation: Dictionary = {}
var _lines: Array = []
var _line_i := -1
var _line_t := 0.0
var _npc_a: NPC = null
var _npc_b: NPC = null

# Última línia mostrada (útil per a proves i depuració).
var _last_speaker := ""
var _last_text := ""
## Cert mentre el jugador ha sentit de prop totes les línies de la conversa.
var _heard := false


func _ready() -> void:
	add_to_group("npc_conversation_director")
	_load_conversations()


func _process(delta: float) -> void:
	if _active:
		_tick_active(delta)
		return
	_timer -= delta
	if _timer > 0.0:
		return
	if not _try_start():
		_timer = randf_range(RETRY_GAP_MIN, RETRY_GAP_MAX)


# --- Càrrega de dades --------------------------------------------------------

## Carrega les converses del JSON. És idempotent i es pot cridar des dels tests
## sense afegir el node a l'arbre.
func _load_conversations() -> void:
	_conversations.clear()
	var f := FileAccess.open(CHATTER_PATH, FileAccess.READ)
	if f == null:
		push_warning("NPCConversationDirector: no existeix %s" % CHATTER_PATH)
		return
	var text := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		push_warning("NPCConversationDirector: JSON invàlid a %s" % CHATTER_PATH)
		return
	var list: Variant = (parsed as Dictionary).get("conversations", [])
	if not (list is Array):
		return
	for raw in (list as Array):
		if not (raw is Dictionary):
			continue
		var conv: Dictionary = raw as Dictionary
		var lines: Variant = conv.get("lines", [])
		if not (lines is Array) or (lines as Array).is_empty():
			continue
		_conversations.append(conv)


# --- Tria de parella i inici -------------------------------------------------

## Intenta començar una conversa. Retorna cert si n'ha iniciat una.
func _try_start() -> bool:
	if _active or _conversations.is_empty():
		return false
	if _world_is_locked():
		return false
	var tree := get_tree()
	if tree == null:
		return false
	var npcs := _available_npcs()
	if npcs.size() < 2:
		return false

	# Primer calculem les parelles viables (es fa una sola vegada per parella,
	# no per conversa: hi ha moltes converses i els raigs de física són cars).
	var valid_pairs: Array = []
	for i in range(npcs.size()):
		var na: NPC = npcs[i] as NPC
		for j in range(i + 1, npcs.size()):
			var nb: NPC = npcs[j] as NPC
			if _pair_ok(na, nb):
				valid_pairs.append([na, nb])
	if valid_pairs.is_empty():
		return false

	var candidates: Array = []
	for raw in _conversations:
		var conv: Dictionary = raw as Dictionary
		if String(conv.get("place", "")) != place or not _conversation_condition_met(conv):
			continue
		var a_id := String(conv.get("a", "*"))
		var b_id := String(conv.get("b", "*"))
		if a_id == "*" or b_id == "*":
			# Comodí: qualsevol parella de NPC disponibles.
			for pair in valid_pairs:
				var p: Array = pair as Array
				candidates.append([conv, p[0], p[1]])
		else:
			var na2 := _find_npc(a_id, npcs)
			var nb2 := _find_npc(b_id, npcs)
			if na2 != null and nb2 != null and _pair_in(na2, nb2, valid_pairs):
				candidates.append([conv, na2, nb2])

	if candidates.is_empty():
		return false

	var now := _now()
	var fresh: Array = []
	for c in candidates:
		var cand: Array = c as Array
		var cid := _conv_id(cand[0] as Dictionary)
		if now - float(_recent.get(cid, -99999.0)) < CONVERSATION_COOLDOWN:
			continue
		if _pair_key(cand[1] as NPC, cand[2] as NPC) == _last_pair:
			continue
		fresh.append(cand)
	# Si tot s'ha usat fa poc, relaxem el filtre de parella repetida.
	if fresh.is_empty():
		for c in candidates:
			var cand2: Array = c as Array
			var cid2 := _conv_id(cand2[0] as Dictionary)
			if now - float(_recent.get(cid2, -99999.0)) < CONVERSATION_COOLDOWN:
				continue
			fresh.append(cand2)
	if fresh.is_empty():
		return false

	var pick: Array = _weighted_pick(fresh)
	_start_conversation(pick[0] as Dictionary, pick[1] as NPC, pick[2] as NPC)
	return true


## Una conversa pot declarar `condition` (mateix format que els diàlegs). Així
## les converses ambientals de Successió només surten mentre la missió és viva.
func _conversation_condition_met(conv: Dictionary, dm_override: Node = null) -> bool:
	if not conv.has("condition"):
		return true
	var dm: Node = dm_override if dm_override != null else _dialogue_manager()
	if dm == null or not dm.has_method("check_condition"):
		return false
	return bool(dm.call("check_condition", conv.get("condition", null)))


func _available_npcs() -> Array:
	var out: Array = []
	var tree := get_tree()
	if tree == null:
		return out
	for n in tree.get_nodes_in_group("npcs"):
		var npc := n as NPC
		if npc != null and npc.is_available_for_chatter():
			out.append(npc)
	return out


func _find_npc(id: String, npcs: Array) -> NPC:
	for n in npcs:
		var npc := n as NPC
		if npc != null and String(npc.dialogue_id) == id:
			return npc
	return null


func _pair_in(a: NPC, b: NPC, pairs: Array) -> bool:
	for pair in pairs:
		var p: Array = pair as Array
		if (p[0] == a and p[1] == b) or (p[0] == b and p[1] == a):
			return true
	return false


func _pair_ok(a: NPC, b: NPC) -> bool:
	if a == null or b == null or a == b:
		return false
	if not a.is_available_for_chatter() or not b.is_available_for_chatter():
		return false
	var pa := a.global_position
	var pb := b.global_position
	if absf(pa.y - pb.y) > MAX_FLOOR_DIFF:
		return false
	var dist := Vector2(pa.x - pb.x, pa.z - pb.z).length()
	if dist < 0.4 or dist > MAX_MEET_DISTANCE:
		return false
	var mid := (pa + pb) * 0.5
	var player := _player()
	if player != null:
		var dp := player.global_position.distance_to(mid)
		if dp < MIN_PLAYER_DISTANCE or dp > MAX_PLAYER_DISTANCE:
			return false
	# Els dos han de poder arribar al punt mig sense travessar parets ni mobles.
	if not _clear_path(pa, mid, a, b):
		return false
	if not _clear_path(pb, mid, b, a):
		return false
	return true


## Comprova que hi hagi línia de visió física entre dos punts (a dues alçades:
## maluc i pit, perquè ni un tamboret ni una paret baixa bloquegin el pas).
func _clear_path(from: Vector3, to: Vector3, npc: NPC, other: NPC = null) -> bool:
	if not is_inside_tree():
		return true
	var tree := get_tree()
	if tree == null:
		return true
	var world: World3D = tree.root.get_world_3d()
	if world == null or world.direct_space_state == null:
		return true
	var exclude: Array[RID] = []
	if npc != null:
		exclude.append(npc.get_rid())
	if other != null:
		exclude.append(other.get_rid())
	var p := _player()
	if p != null and p is CollisionObject3D:
		exclude.append((p as CollisionObject3D).get_rid())
	for height in [0.55, 1.35]:
		var h := float(height)
		var query := PhysicsRayQueryParameters3D.create(
			from + Vector3(0, h, 0), to + Vector3(0, h, 0)
		)
		query.collision_mask = 1
		query.exclude = exclude
		var hit := world.direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			return false
	return true


func _weighted_pick(candidates: Array) -> Array:
	var total := 0.0
	for c in candidates:
		var conv: Dictionary = (c as Array)[0] as Dictionary
		total += maxf(0.1, float(conv.get("weight", 1.0)))
	var r := randf() * total
	for c in candidates:
		var cand: Array = c as Array
		var conv2: Dictionary = cand[0] as Dictionary
		r -= maxf(0.1, float(conv2.get("weight", 1.0)))
		if r <= 0.0:
			return cand
	return candidates[candidates.size() - 1] as Array


func _start_conversation(conv: Dictionary, a: NPC, b: NPC) -> void:
	if _active:
		return
	_active = true
	_conversation = conv
	_npc_a = a
	_npc_b = b
	_phase = "gather"
	_phase_t = 0.0

	var mid := (a.global_position + b.global_position) * 0.5
	var dir := b.global_position - a.global_position
	dir.y = 0.0
	if dir.length() < 0.01:
		dir = Vector3(1, 0, 0)
	dir = dir.normalized()
	var target_a := mid - dir * (MEET_SPACING * 0.5)
	var target_b := mid + dir * (MEET_SPACING * 0.5)
	target_a.y = a.global_position.y
	target_b.y = b.global_position.y
	a.walk_to_conversation(target_a, target_b)
	b.walk_to_conversation(target_b, target_a)


# --- Estat de la conversa ----------------------------------------------------

func _tick_active(delta: float) -> void:
	if not _valid_pair():
		_finish(false)
		return
	if _should_abort():
		_finish(false)
		return
	if _phase == "gather":
		_tick_gather(delta)
	elif _phase == "talk":
		_tick_talk(delta)


func _tick_gather(delta: float) -> void:
	_phase_t += delta
	var ready_a := _npc_a.has_reached_conversation_spot()
	var ready_b := _npc_b.has_reached_conversation_spot()
	if not ((ready_a and ready_b) or _phase_t >= GATHER_TIMEOUT):
		return
	# Si no s'han pogut apropar, millor no fer veure que parlen de lluny.
	if _npc_a.global_position.distance_to(_npc_b.global_position) > 3.2:
		_finish(false)
		return
	_begin_talk(_npc_a, _npc_b, _conversation)


func _begin_talk(a: NPC, b: NPC, conv: Dictionary) -> void:
	_active = true
	_phase = "talk"
	_phase_t = 0.0
	_conversation = conv
	_npc_a = a
	_npc_b = b
	_lines = conv.get("lines", []) as Array
	_heard = true
	if _lines.is_empty():
		_finish(false)
		return
	_line_i = -1
	_line_t = FIRST_LINE_DELAY
	a.begin_conversation(b.global_position)
	b.begin_conversation(a.global_position)


func _tick_talk(delta: float) -> void:
	_line_t -= delta
	if _line_t > 0.0:
		return
	_heard = _heard and _player_is_near()
	if _line_i >= 0 and _line_i >= _lines.size() - 1:
		if _heard and _conversation.has("discovers"):
			GameState.discover_provincial_location(StringName(String(_conversation["discovers"])), _last_speaker)
		_finish(true)
		return
	_line_i += 1
	var raw: Variant = _lines[_line_i]
	if not (raw is Dictionary):
		_finish(false)
		return
	var line: Dictionary = raw as Dictionary
	var who := String(line.get("speaker", "a"))
	var speaker := ""
	if who == "a":
		speaker = _npc_a.display_name
	elif who == "b":
		speaker = _npc_b.display_name
	# Qui parla fa el gest de parlar; l'altre escolta quiet.
	_npc_a.set_speaking(who == "a")
	_npc_b.set_speaking(who == "b")
	var text := String(line.get("text", ""))
	_show_line(speaker, text)
	_line_t = _line_duration(text) + LINE_GAP


func _player_is_near() -> bool:
	var player := _player()
	return player != null and player.global_position.distance_to(
		(_npc_a.global_position + _npc_b.global_position) * 0.5) <= MAX_PLAYER_DISTANCE


func _show_line(speaker: String, text: String) -> void:
	_last_speaker = speaker
	_last_text = text
	var hud := _hud()
	if hud != null and hud.has_method("show_subtitle"):
		hud.show_subtitle(speaker, text, _line_duration(text))


func _line_duration(text: String) -> float:
	return clampf(2.4 + float(text.length()) * 0.055, 2.8, 7.5)


func _finish(completed: bool) -> void:
	if not _active:
		return
	var valid_a := _npc_a != null and is_instance_valid(_npc_a)
	var valid_b := _npc_b != null and is_instance_valid(_npc_b)
	if completed and valid_a and valid_b and not _conversation.is_empty():
		_recent[_conv_id(_conversation)] = _now()
		_last_pair = _pair_key(_npc_a, _npc_b)
	if valid_a:
		_npc_a.set_speaking(false)
		_npc_a.end_conversation()
	if valid_b:
		_npc_b.set_speaking(false)
		_npc_b.end_conversation()
	_active = false
	_phase = ""
	_conversation = {}
	_lines = []
	_line_i = -1
	_npc_a = null
	_npc_b = null
	_timer = randf_range(MIN_GAP, MAX_GAP)


func _valid_pair() -> bool:
	if _npc_a == null or _npc_b == null:
		return false
	if not is_instance_valid(_npc_a) or not is_instance_valid(_npc_b):
		return false
	if _npc_a.is_dead() or _npc_b.is_dead():
		return false
	return true


func _should_abort() -> bool:
	if _world_is_locked():
		return true
	# Una agressió fa fugir els participants: la conversa ambiental s'atura.
	if _npc_a.is_fleeing() or _npc_b.is_fleeing():
		return true
	var player := _player()
	if player != null:
		var mid := (_npc_a.global_position + _npc_b.global_position) * 0.5
		if player.global_position.distance_to(mid) > ABORT_PLAYER_DISTANCE:
			return true
	return false


# --- Utilitats ---------------------------------------------------------------

func _world_is_locked() -> bool:
	if not is_inside_tree():
		return true
	var dm := _dialogue_manager()
	if dm != null and bool(dm.get_flag("virus_outbreak", false)):
		return true
	var gs := _game_state()
	if gs != null and bool(gs.get("modal_open")):
		return true
	if gs != null and gs.has_method("is_dead") and bool(gs.is_dead()):
		return true
	return false


func _conv_id(conv: Dictionary) -> String:
	return String(conv.get("id", ""))


func _pair_key(a: NPC, b: NPC) -> String:
	var ia := String(a.dialogue_id)
	var ib := String(b.dialogue_id)
	return (ia + "|" + ib) if ia < ib else (ib + "|" + ia)


func _now() -> float:
	return float(Time.get_ticks_msec()) / 1000.0


func _player() -> Node3D:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.get_first_node_in_group("player") as Node3D


func _hud() -> CanvasLayer:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.get_first_node_in_group("hud") as CanvasLayer


func _dialogue_manager() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("DialogueManager")


func _game_state() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("GameState")
