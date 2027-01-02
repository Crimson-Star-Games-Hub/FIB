class_name WarSkirmish
extends Node3D
## Un grup enemic que ocupa un lloc concret d'una ciutat i una missió demana
## fer fora: control d'un port, d'una pujada, d'un pont. Surten quan
## s'encén el flag `arma` (també si ja hi ets), guarden el seu lloc sense saber
## on és el jugador —s'hi pot entrar d'amagat— i, quan no en queda cap,
## s'encén `guanyada`. Els morts es recorden, o sigui que es pot marxar i
## tornar a mig combat.
##
##   {"id": "escaramussa_pont", "arma": "escaramussa_armada", "guanyada": "escaramussa_guanyada",
##    "avis": "text al HUD", "enemics": [{"kind": &"horda", "ruta": [Vector3, ...], "gir": 0.0}, ...],
##    "aliats": [{"kind": &"cde", "pos": Vector3, "nom": "..."}, ...]}
##
## És el mateix que fa `RoadEncounter` a la carretera, però per flags i amb
## les posicions d'una escena fixa.

signal cleared

const PATROL_SPEED := 1.3
const PATROL_WAIT := 4.0

var sheet: Dictionary
var terrain: Node
var enemies: Array[NPC] = []
var allies: Array[NPC] = []
var _started := false


static func place(parent: Node3D, p_sheet: Dictionary, p_terrain: Node = null) -> WarSkirmish:
	var out := WarSkirmish.new()
	out.name = "Escaramussa_%s" % p_sheet["id"]
	out.sheet = p_sheet
	out.terrain = p_terrain
	parent.add_child(out)
	return out


func _ready() -> void:
	DialogueManager.flag_changed.connect(_on_flag_changed)
	_try_start()


func is_active() -> bool:
	return _started and not is_won()


func is_won() -> bool:
	return bool(DialogueManager.get_flag(sheet["guanyada"], false))


func enemies_left() -> int:
	return enemies.filter(func(npc: NPC) -> bool: return is_instance_valid(npc) and not npc.is_dead()).size()


func _on_flag_changed(flag: String, _value: Variant) -> void:
	if flag == sheet["arma"]:
		_try_start.call_deferred()


func _try_start() -> void:
	if _started or is_won() or not is_inside_tree() or not bool(DialogueManager.get_flag(sheet["arma"], false)):
		return
	_started = true
	var rows: Array = sheet["enemics"]
	for i in rows.size():
		var row: Dictionary = rows[i]
		var route: Array = (row["ruta"] as Array).map(_ground)
		var npc := WarFighters.spawn(self, row["kind"], "%s_%d" % [sheet["id"], i], i, route[0],
			float(row.get("gir", 0.0)), {"colla": StringName(sheet["id"]), "patrol_route": route,
				"patrol_speed": PATROL_SPEED if route.size() > 1 else 0.0, "patrol_wait": PATROL_WAIT})
		if npc == null or npc.is_dead():
			continue
		enemies.append(npc)
		npc.make_hostile(true)
		npc.died.connect(_on_died)
	var friends: Array = sheet.get("aliats", [])
	for i in friends.size():
		var row: Dictionary = friends[i]
		var npc := WarFighters.spawn(self, row["kind"], "%s_aliat_%d" % [sheet["id"], i], i,
			_ground(row["pos"]), 0.0, {"display_name": row["nom"]} if row.has("nom") else {})
		if npc != null and not npc.is_dead():
			npc.make_companion(StringName(WarFighters.team_of(StringName(row["kind"]))))
			allies.append(npc)
	if sheet.has("avis"):
		_tell(sheet["avis"])
	_check.call_deferred()


func _ground(at: Vector3) -> Vector3:
	return terrain.call("puja", at) if terrain != null and terrain.has_method("puja") else at


func _on_died(_npc: Node) -> void:
	_check.call_deferred()


func _check() -> void:
	if not is_active() or enemies_left() > 0:
		return
	for npc in allies:
		if is_instance_valid(npc) and not npc.is_dead():
			npc.end_companion()
	DialogueManager.set_flag(sheet["guanyada"], true)
	cleared.emit()


func _tell(text: String) -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_feedback"):
		hud.call("show_feedback", text, "quest")
