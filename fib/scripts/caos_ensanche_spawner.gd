extends Node3D
## Població d'**El Ensanche**: el Cambista dels Barons a la Casa de Canvi,
## la Ingeniera Salma a la Delegació del Tecnat, el Capatàs de l'obra aturada
## i dos guàrdies de la Confederació de l'Ebre davant l'Embaixada.

const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")

const FACTION_BARONS := &"barons_de_jerez"
const FACTION_TECNAT := &"tecnat_al_andalus"
const FACTION_CDE := &"confederacio_ebre"
const FACTION_LOCAL := &"arrabal"

const CAMBISTA_POS := Vector3(24.5, 0.05, 5.0)
const TECNICA_POS := Vector3(30.0, 0.05, -19.6)
const CAPATAZ_POS := Vector3(-7.2, 0.05, 1.6)
const GUARDIA_A_POS := Vector3(-4.6, 0.05, -23.2)
const GUARDIA_B_POS := Vector3(4.6, 0.05, -23.2)

## [id, nom, model_id, diàleg, posició, gir, ruta, velocitat, espera, facció]
const NPCS: Array = [
	["ElCambista", "El Cambista", "ensanche_cambista", "ensanche_cambista",
		CAMBISTA_POS, PI * 0.5, [CAMBISTA_POS], 0.0, 999.0, FACTION_BARONS],
	["IngenieraSalma", "Ingeniera Salma", "ensanche_tecnico", "ensanche_tecnico",
		TECNICA_POS, PI, [TECNICA_POS], 0.0, 999.0, FACTION_TECNAT],
	["ElCapataz", "El Capataz", "ensanche_obrero", "ensanche_obrero",
		CAPATAZ_POS, PI * 0.5,
		[CAPATAZ_POS, Vector3(-11.7, 0.05, -2.2), Vector3(-15.0, 0.05, 2.6)],
		0.55, 2.6, FACTION_LOCAL],
	["GuardiaEmbajadaA", "Guàrdia de la CdE", "ensanche_guardia", "ensanche_guardia",
		GUARDIA_A_POS, PI, [GUARDIA_A_POS], 0.0, 999.0, FACTION_CDE],
	["GuardiaEmbajadaB", "Guàrdia de la CdE", "ensanche_guardia", "ensanche_guardia",
		GUARDIA_B_POS, PI, [GUARDIA_B_POS], 0.0, 999.0, FACTION_CDE],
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
		npc.detection_radius = 4.5
		npc.persistent_id = StringName("ensanche_" + npc_id.to_lower())
		npc.death_flag = StringName("ensanche_" + npc_id.to_lower() + "_mort")
		if NpcPersistenceScript.apply(npc, gs, scene_path) != "absent":
			add_child(npc)
			_npcs.append(npc)


func spawned_count() -> int:
	return _npcs.size()
