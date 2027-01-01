class_name RoadEncounter
extends Node3D
## Qui hi ha en una escena de carretera, a partir de `ENEMICS` i `ALIATS` de la seva taula. Els morts es
## recorden (`RoadLog.SITE`), de manera que es pot desar a mig combat i tornar-hi.
##
##   ENEMICS := [{"tipus": "bandit", "gos", "sentinella" o "os", "ruta": [[x, z], ...], ...}, ...]
##     bandit: "nom", "gir", "arma", "vida", "mal", "aspecte" (llavor) i "batalla": sap des del principi on ets
##     gos: "rabios" i "vista" · sentinella: "vista" · os: "gir"
##   GENT    := [{"nom", "pos": [x, z], "gir", "arma", "vida", "mal", "dialeg", "model" o "aspecte"}, ...]
##     No són enemics: s'hi parla. Si n'ataques un, o si et veuen robar, ho són tots.
##   OBERT   := true   es pot seguir el viatge encara que quedin enemics
##   ALIATS  := [{"nom", "pos": [x, z], "arma", "vida", "mal", "aspecte"}, ...]

const FACTORY := preload("res://scripts/npc_factory.gd")
const DOGS := preload("res://scripts/mutant_dog_spawner.gd")
const SENTINELS := preload("res://scripts/sentinel_spawner.gd")
## Porten la mateixa ferralla que la gent de la Horda, amb la cara i la roba de cadascú.
const BANDIT_LOOK := &"estacion_horda"
const BAND := &"bandolers"
const FOLK := &"gent_del_cami"
const RANGED_ACCURACY := 0.6
const FEET := 0.05

## Ja no en queda cap.
signal cleared

var _enemies: Array[Node3D] = []
var _folk: Array[NPC] = []
var _clear := false
var _open := false


func setup(world: Node3D) -> void:
	var sheets: Array = world.call("taula", "ENEMICS", [])
	for i in sheets.size():
		var id := StringName("%s%d" % [RoadLog.SITE, i])
		var enemy := _spawn(sheets[i], i, id)
		if enemy == null or enemy.is_dead() or not GameState.get_dead_enemy(id).is_empty():
			continue
		_enemies.append(enemy)
		enemy.died.connect(_on_died)
	for sheet: Dictionary in world.call("taula", "ALIATS", []):
		_ally(sheet)
	var folk: Array = world.call("taula", "GENT", [])
	for i in folk.size():
		var id := StringName("%sgent_%d" % [RoadLog.SITE, i])
		var npc := _person(folk[i], RoadTerrain.at(folk[i]["pos"][0], folk[i]["pos"][1], FEET),
			{"persistent_id": id, "colla": FOLK, "dialogue_id": StringName(folk[i]["dialeg"])})
		if npc != null and not npc.is_dead():
			_folk.append(npc)
	_open = world.call("taula", "OBERT", false)
	_clear = _enemies.is_empty()


## Si ja es pot seguir el viatge.
func is_clear() -> bool:
	return _clear or _open


## Cert si encara hi ha algú viu que sigui l'amo del que hi ha aquí.
func has_owner() -> bool:
	return _folk.any(_is_calm)


## Algú ha agafat el que no és seu. Cert si l'han vist, i aleshores van tots per ell.
func catch_thief() -> bool:
	var seen := _folk.any(func(npc: NPC) -> bool: return _is_calm(npc) and npc.sees_player())
	if seen:
		_anger()
	return seen


func _anger() -> void:
	for npc in _folk:
		if _is_calm(npc):
			npc.make_hostile()


func _is_calm(npc: NPC) -> bool:
	return is_instance_valid(npc) and not npc.is_dead() and not npc.is_hostile()


## Qui n'ataca un, els ataca tots.
func _physics_process(_delta: float) -> void:
	if _folk.any(func(npc: NPC) -> bool: return is_instance_valid(npc) and npc.is_hostile()):
		_anger()
		set_physics_process(false)


func left() -> int:
	return _enemies.filter(func(e: Node3D) -> bool: return is_instance_valid(e) and not e.is_dead()).size()


func _on_died(_who: Node = null) -> void:
	if not _clear and left() == 0:
		_clear = true
		cleared.emit()


func _spawn(sheet: Dictionary, index: int, id: StringName) -> Node3D:
	var route: Array[Vector3] = []
	for p: Array in sheet["ruta"]:
		route.append(RoadTerrain.at(p[0], p[1], FEET))
	match String(sheet["tipus"]):
		"gos":
			return DOGS.spawn(self, {"pos": route[0], "patrol": route, "rabid": sheet.get("rabios", false),
				"aggro_range": sheet["vista"]}, index, id)
		"sentinella":
			return SENTINELS.spawn(self, {"patrol": route, "sight": sheet["vista"]}, index, id)
		"os":
			return MutantBear.spawn(self, route[0], deg_to_rad(float(sheet["gir"]) + RoadTerrain.yaw_at(sheet["ruta"][0][1])), id)
	var npc := _person(sheet, route[0], {"persistent_id": id, "colla": BAND, "relentless": sheet.get("batalla", false)})
	if npc != null and not npc.is_dead():
		npc.make_hostile(not npc.relentless)
	return npc


func _ally(sheet: Dictionary) -> void:
	var npc := _person(sheet, RoadTerrain.at(sheet["pos"][0], sheet["pos"][1], FEET), {})
	npc.make_companion()


func _person(sheet: Dictionary, at: Vector3, extra: Dictionary) -> NPC:
	var out := {
		"id": "Carretera_%s" % sheet.get("aspecte", sheet["nom"]), "display_name": sheet["nom"],
		"model_id": StringName(sheet.get("model", BANDIT_LOOK)),
		"position": at, "yaw": deg_to_rad(float(sheet.get("gir", 0.0))), "sleeps_at_night": false,
		"combat_weapon": StringName(sheet["arma"]), "max_hp": sheet["vida"], "attack_damage": sheet["mal"],
		"ranged_hit_chance": RANGED_ACCURACY, "panic_immune": true,
	}
	if sheet.has("aspecte"):
		out["style_profile"] = CharacterStyleLibrary.habitant_profile(int(sheet["aspecte"]))
	out.merge(extra)
	return FACTORY.spawn(self, out)
