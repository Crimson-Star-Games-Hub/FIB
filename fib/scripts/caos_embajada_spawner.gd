extends Node3D
## Personal de l'**Embaixada de la CdE**: l'Embajadora Clara, única ambaixadora
## de la Confederació de l'Ebre a Ciudad Caos (diàleg `embajada_cde`, botiga
## `embajada` i opcions de relació de facció).

const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")

const FACTION := &"confederacio_ebre"
const AMBASSADOR_POS := Vector3(0.0, 0.24, -8.55)
const AMBASSADOR_YAW := PI

var _npcs: Array[NPC] = []


func _ready() -> void:
	var gs := get_node_or_null("/root/GameState")
	var scene_path := NpcPersistenceScript.scene_path_for(self)
	var npc := NPC.new()
	npc.name = "EmbajadoraClara"
	npc.display_name = "Embajadora Clara"
	npc.model_id = &"embajada_cde"
	npc.dialogue_id = &"embajada_cde"
	npc.position = AMBASSADOR_POS
	npc.rotation.y = AMBASSADOR_YAW
	npc.faction = FACTION
	npc.sleeps_at_night = false
	npc.patrol_route = [AMBASSADOR_POS]
	npc.patrol_speed = 0.0
	npc.patrol_wait = 999.0
	npc.detection_radius = 4.8
	npc.persistent_id = &"embajada_clara"
	npc.death_flag = &"embajada_clara_mort"
	if NpcPersistenceScript.apply(npc, gs, scene_path) != "absent":
		add_child(npc)
		_npcs.append(npc)


func spawned_count() -> int:
	return _npcs.size()
