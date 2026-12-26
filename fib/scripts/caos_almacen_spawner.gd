extends Node3D
## Personatge de l'**Almacén de la Estación**: el Preso del Almacén, tancat a la
## gàbia de ferro del sud-est del magatzem. El seu diàleg permet alliberar-lo.

const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")

const FACTION_LOCAL := &"arrabal"
const PRISONER_POS := Vector3(9.0, 0.05, 5.6)
const PRISONER_YAW := PI * 0.5

var _npcs: Array[NPC] = []


func _ready() -> void:
	var gs := get_node_or_null("/root/GameState")
	var scene_path := NpcPersistenceScript.scene_path_for(self)
	var npc := NPC.new()
	npc.name = "PresoDelAlmacen"
	npc.display_name = "Preso del Almacén"
	npc.model_id = &"estacion_prisionero"
	npc.dialogue_id = &"estacion_preso_almacen"
	npc.position = PRISONER_POS
	npc.rotation.y = PRISONER_YAW
	npc.faction = FACTION_LOCAL
	npc.sleeps_at_night = false
	npc.patrol_route = [PRISONER_POS]
	npc.patrol_speed = 0.0
	npc.patrol_wait = 999.0
	npc.detection_radius = 4.8
	npc.persistent_id = &"almacen_preso"
	npc.death_flag = &"almacen_preso_mort"
	if NpcPersistenceScript.apply(npc, gs, scene_path) != "absent":
		add_child(npc)
		_npcs.append(npc)


func spawned_count() -> int:
	return _npcs.size()
