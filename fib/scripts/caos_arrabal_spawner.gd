extends Node3D
## Població d'**El Arrabal**: el mercader Mateo, la posadera Encarna, la
## curandera Tomasa i quatre veïns que volten pel mercat, la plaça i el carrer
## del Control. Tots són `NPC` modulars amb perfils fixos de
## `CharacterStyleLibrary`, persistència de mort (`NpcPersistence`) i diàlegs
## curts en català (vegeu `dialogues/arrabal_*.json`).

const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")

const FACTION := &"arrabal"
const POSADA_NPC_POS := Vector3(16.0, 0.05, -15.72)
const MARKET_NPC_POS := Vector3(-14.2, 0.05, -1.4)
const HEALER_NPC_POS := Vector3(-22.8, 0.05, 18.8)

## [id, nom, model_id, diàleg, posició, gir, ruta, velocitat, espera]
const NPCS: Array = [
	["Mateo", "Mateo", "arrabal_mercader", "arrabal_mercader", MARKET_NPC_POS, PI,
		[MARKET_NPC_POS], 0.0, 999.0],
	["LaEncarna", "La Encarna", "arrabal_posadera", "arrabal_posadera", POSADA_NPC_POS, PI,
		[POSADA_NPC_POS], 0.0, 999.0],
	["LaTomasa", "La Tomasa", "arrabal_curandera", "arrabal_curandera", HEALER_NPC_POS, 2.4,
		[HEALER_NPC_POS], 0.0, 999.0],
	["Ciriaco", "Ciriaco", "arrabal_vecino", "arrabal_vecino", Vector3(-25.0, 0.05, 21.8), -PI * 0.5,
		[Vector3(-25.0, 0.05, 21.8), Vector3(-8.6, 0.05, 21.8)], 0.7, 2.2],
	["Consuelo", "Consuelo", "arrabal_vecina", "arrabal_vecino", Vector3(11.6, 0.05, -11.4), PI * 0.5,
		[Vector3(11.6, 0.05, -11.4), Vector3(18.6, 0.05, -11.4)], 0.65, 2.6],
	["Tobias", "Tobías", "arrabal_vecino", "arrabal_vecino", Vector3(17.0, 0.05, 18.8), PI * 0.5,
		[Vector3(17.0, 0.05, 18.8), Vector3(24.5, 0.05, 20.2)], 0.75, 2.0],
	["Rosa", "Rosa", "arrabal_vecina", "arrabal_vecino", Vector3(4.4, 0.05, 30.0), 0.0,
		[Vector3(4.4, 0.05, 30.0), Vector3(4.4, 0.05, 39.0)], 0.8, 1.8],
]

var _npcs: Array[NPC] = []


func _ready() -> void:
	var gs := get_node_or_null("/root/GameState")
	var scene_path := NpcPersistenceScript.scene_path_for(self)
	for cfg in NPCS:
		var npc := NPC.new()
		var npc_id := String(cfg[0])
		var npc_name := String(cfg[1])
		npc.name = npc_id
		npc.display_name = npc_name
		npc.model_id = StringName(String(cfg[2]))
		npc.dialogue_id = StringName(String(cfg[3]))
		npc.faction = FACTION
		npc.position = cfg[4] as Vector3
		npc.rotation.y = float(cfg[5])
		npc.patrol_route = (cfg[6] as Array).duplicate()
		npc.patrol_speed = float(cfg[7])
		npc.patrol_wait = float(cfg[8])
		npc.sleeps_at_night = false
		npc.detection_radius = 4.2
		npc.persistent_id = StringName("arrabal_" + npc_id.to_lower())
		npc.death_flag = StringName("arrabal_" + npc_id.to_lower() + "_mort")
		if NpcPersistenceScript.apply(npc, gs, scene_path) != "absent":
			add_child(npc)
			_npcs.append(npc)


func spawned_count() -> int:
	return _npcs.size()
