extends Node3D
## Personal del **Hospital de la Caridad**: la germana Ángeles (única, atenció
## espiritual i curadora, venedora de medicines de la botiga `caridad`).

const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")

const FACTION := &"jesuites"
const SISTER_POS := Vector3(3.7, 0.05, 1.7)
const SISTER_YAW := 1.35

var _npcs: Array[NPC] = []


func _ready() -> void:
	var gs := get_node_or_null("/root/GameState")
	var scene_path := NpcPersistenceScript.scene_path_for(self)
	var npc := NPC.new()
	npc.name = "HermanaAngeles"
	npc.display_name = "Hermana Ángeles"
	npc.model_id = &"casco_hermana"
	npc.dialogue_id = &"caos_caridad"
	npc.position = SISTER_POS
	npc.rotation.y = SISTER_YAW
	npc.faction = FACTION
	npc.sleeps_at_night = false
	npc.patrol_route = [SISTER_POS]
	npc.patrol_speed = 0.0
	npc.patrol_wait = 999.0
	npc.detection_radius = 4.5
	npc.persistent_id = &"caridad_hermana"
	npc.death_flag = &"caridad_hermana_mort"
	if NpcPersistenceScript.apply(npc, gs, scene_path) != "absent":
		add_child(npc)
		_npcs.append(npc)


func spawned_count() -> int:
	return _npcs.size()
