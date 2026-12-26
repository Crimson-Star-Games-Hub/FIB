extends Node3D
## Població del **Casco Viejo**: Rocío (contacte de Terra Lliure a la casa
## segura de les Adoberies), el germà Damián (predicador d'El Purgatorio vora
## El Coso) i Doña Carmen (veïna que volta la plaça del Cardenal).

const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")

const FACTION_TERRA := &"terra_lliure"
const FACTION_HORDA := &"segona_gran_horda"
const FACTION_LOCAL := &"arrabal"

const ROCIO_POS := Vector3(-37.6, 0.05, 22.0)
const DAMIAN_POS := Vector3(22.0, 0.05, -7.6)
const CARMEN_POS := Vector3(-3.4, 0.05, 13.4)

## [id, nom, model_id, diàleg, posició, gir, ruta, velocitat, espera, facció]
const NPCS: Array = [
	["Rocio", "Rocío", "casco_terraliure", "casco_terraliure", ROCIO_POS, -PI * 0.5,
		[ROCIO_POS], 0.0, 999.0, FACTION_TERRA],
	["Damian", "Hermano Damián", "casco_predicador", "casco_predicador",
		DAMIAN_POS, PI * 0.8, [DAMIAN_POS], 0.0, 999.0, FACTION_HORDA],
	["Carmen", "Doña Carmen", "casco_vecina", "casco_vecina", CARMEN_POS, PI * 0.5,
		[CARMEN_POS, Vector3(-3.4, 0.05, 2.4)], 0.55, 2.8, FACTION_LOCAL],
]

var _npcs: Array[NPC] = []


func _ready() -> void:
	var gs := get_node_or_null("/root/GameState")
	var scene_path := NpcPersistenceScript.scene_path_for(self)
	for cfg in NPCS:
		var npc := NPC.new()
		var npc_id := String(cfg[0])
		npc.name = npc_id
		npc.display_name = String(cfg[1])
		npc.model_id = StringName(String(cfg[2]))
		npc.dialogue_id = StringName(String(cfg[3]))
		npc.position = cfg[4] as Vector3
		npc.rotation.y = float(cfg[5])
		npc.patrol_route = (cfg[6] as Array).duplicate()
		npc.patrol_speed = float(cfg[7])
		npc.patrol_wait = float(cfg[8])
		npc.faction = cfg[9] as StringName
		npc.sleeps_at_night = false
		npc.detection_radius = 4.2
		npc.persistent_id = StringName("casco_" + npc_id.to_lower())
		npc.death_flag = StringName("casco_" + npc_id.to_lower() + "_mort")
		if NpcPersistenceScript.apply(npc, gs, scene_path) != "absent":
			add_child(npc)
			_npcs.append(npc)


func spawned_count() -> int:
	return _npcs.size()
