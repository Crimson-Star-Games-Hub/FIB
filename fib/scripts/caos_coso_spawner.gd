extends Node3D
## Personatges d'**El Coso**: El Mayoral (contacte de la Gran Horda, font
## d'informació sobre el mercat d'esclaus per a l'origen de l'esclavista) i el
## Cautivo, un presoner que espera el seu torn a l'arena.

const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")

const FACTION_HORDA := &"segona_gran_horda"
const MAYORAL_POS := Vector3(0.0, 0.31, -8.8)
const CAUTIVO_POS := Vector3(-4.2, 0.05, -2.0)

var _npcs: Array[NPC] = []


func _ready() -> void:
	var gs := get_node_or_null("/root/GameState")
	var scene_path := NpcPersistenceScript.scene_path_for(self)
	_add_npc(&"CosoMayoral", "El Mayoral", &"casco_mayoral", &"coso_mayoral",
		MAYORAL_POS, PI, FACTION_HORDA, gs, scene_path)
	_add_npc(&"CosoCautivo", "El Cautivo", &"casco_cautivo", &"coso_cautivo",
		CAUTIVO_POS, 2.4, FACTION_HORDA, gs, scene_path)


func _add_npc(npc_id: StringName, display_name: String, model_id: StringName,
		dialogue_id: StringName, pos: Vector3, yaw: float, faction: StringName,
		gs: Node, scene_path: String) -> void:
	var npc := NPC.new()
	npc.name = String(npc_id)
	npc.display_name = display_name
	npc.model_id = model_id
	npc.dialogue_id = dialogue_id
	npc.position = pos
	npc.rotation.y = yaw
	npc.faction = faction
	npc.sleeps_at_night = false
	npc.patrol_route = [pos]
	npc.patrol_speed = 0.0
	npc.patrol_wait = 999.0
	npc.detection_radius = 4.5
	npc.persistent_id = StringName("coso_" + String(npc_id).to_lower())
	npc.death_flag = StringName("coso_" + String(npc_id).to_lower() + "_mort")
	if NpcPersistenceScript.apply(npc, gs, scene_path) != "absent":
		add_child(npc)
		_npcs.append(npc)


func spawned_count() -> int:
	return _npcs.size()
