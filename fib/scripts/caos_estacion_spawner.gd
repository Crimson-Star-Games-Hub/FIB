extends Node3D
## Població exterior de **La Estación**: El Corralero i un Matón de la Horda,
## La Sombra (venedora del mercado negre), El Chapista dels tallers, Nadia
## (Terra Lliure) i un Prisionero dels corrals.

const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")

const FACTION_HORDA := &"segona_gran_horda"
const FACTION_BARONS := &"barons_de_jerez"
const FACTION_TL := &"terra_lliure"
const FACTION_LOCAL := &"arrabal"

const CORRALERO_POS := Vector3(-23.8, 0.05, 32.2)
const MATON_POS := Vector3(4.2, 0.05, 32.8)
const SOMBRA_POS := Vector3(-33.8, 0.05, -8.0)
const CHAPISTA_POS := Vector3(32.6, 0.05, -10.6)
const NADIA_POS := Vector3(-11.6, 0.05, 32.0)
const PRISIONERO_POS := Vector3(-34.0, 0.05, 35.4)

## [id, nom, model_id, diàleg, posició, gir, facció]
const NPCS: Array = [
	["ElCorralero", "El Corralero", "estacion_corralero", "estacion_corrales",
		CORRALERO_POS, 0.0, FACTION_HORDA],
	["MatonHorda", "Matón de la Horda", "estacion_horda", "estacion_horda",
		MATON_POS, 0.0, FACTION_HORDA],
	["LaSombra", "La Sombra", "estacion_traficante", "estacion_mercado",
		SOMBRA_POS, -PI * 0.5, FACTION_BARONS],
	["ElChapista", "El Chapista", "estacion_mecanico", "estacion_mecanico",
		CHAPISTA_POS, PI * 0.5, FACTION_LOCAL],
	["Nadia", "Nadia", "estacion_terraliure", "estacion_terraliure",
		NADIA_POS, -PI * 0.5, FACTION_TL],
	["Prisionero", "Prisionero", "estacion_prisionero", "estacion_prisionero",
		PRISIONERO_POS, 0.0, FACTION_LOCAL],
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
		npc.faction = cfg[6] as StringName
		npc.sleeps_at_night = false
		npc.patrol_route = [cfg[4] as Vector3]
		npc.patrol_speed = 0.0
		npc.patrol_wait = 999.0
		npc.detection_radius = 4.5
		npc.persistent_id = StringName("estacion_" + npc_id.to_lower())
		npc.death_flag = StringName("estacion_" + npc_id.to_lower() + "_mort")
		if NpcPersistenceScript.apply(npc, gs, scene_path) != "absent":
			add_child(npc)
			_npcs.append(npc)


func spawned_count() -> int:
	return _npcs.size()
