class_name RoadEncounter
extends Node3D
## Qui hi ha en una escena de carretera, a partir de `ENEMICS` i `ALIATS` de la seva taula. Els morts es
## recorden (`RoadLog.SITE`), de manera que es pot desar a mig combat i tornar-hi.
##
##   ENEMICS := [{"tipus": "bandit", "gos" o "sentinella", "ruta": [[x, z], ...], ...}, ...]
##     bandit: "nom", "gir", "arma", "vida", "mal", "aspecte" (llavor) i "batalla": sap des del principi on ets
##     gos: "rabios" i "vista" · sentinella: "vista"
##   ALIATS  := [{"nom", "pos": [x, z], "arma", "vida", "mal", "aspecte"}, ...]

const FACTORY := preload("res://scripts/npc_factory.gd")
const DOGS := preload("res://scripts/mutant_dog_spawner.gd")
const SENTINELS := preload("res://scripts/sentinel_spawner.gd")
## Porten la mateixa ferralla que la gent de la Horda, amb la cara i la roba de cadascú.
const BANDIT_LOOK := &"estacion_horda"
const BAND := &"bandolers"
const RANGED_ACCURACY := 0.6
const FEET := 0.05

## Ja no en queda cap.
signal cleared

var _enemies: Array[Node3D] = []
var _clear := false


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
	_clear = _enemies.is_empty()


func is_clear() -> bool:
	return _clear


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
	var npc := _person(sheet, route[0], {"persistent_id": id, "colla": BAND, "relentless": sheet.get("batalla", false)})
	if npc != null and not npc.is_dead():
		npc.make_hostile(not npc.relentless)
	return npc


func _ally(sheet: Dictionary) -> void:
	var npc := _person(sheet, RoadTerrain.at(sheet["pos"][0], sheet["pos"][1], FEET), {})
	npc.make_companion()


func _person(sheet: Dictionary, at: Vector3, extra: Dictionary) -> NPC:
	var out := {
		"id": "Carretera_%d" % int(sheet["aspecte"]), "display_name": sheet["nom"], "model_id": BANDIT_LOOK,
		"style_profile": CharacterStyleLibrary.habitant_profile(int(sheet["aspecte"])),
		"position": at, "yaw": deg_to_rad(float(sheet.get("gir", 0.0))), "sleeps_at_night": false,
		"combat_weapon": StringName(sheet["arma"]), "max_hp": sheet["vida"], "attack_damage": sheet["mal"],
		"ranged_hit_chance": RANGED_ACCURACY, "panic_immune": true,
	}
	out.merge(extra)
	return FACTORY.spawn(self, out)
