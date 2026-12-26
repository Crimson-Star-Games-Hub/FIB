extends Node3D
## NPC del joc principal (hospital en ruïnes).
##
## De moment hi ha el **Doctor Garcia**, que espera al costat del llit on
## desperta el jugador i inicia la conversa de despertar (el diàleg
## `doctor_garcia`). Cada NPC es crea amb la mateixa classe `NPC` que serveix
## a la mansió, així que hereten la detecció de proximitat, el prompt
## "Parlar [E]" i la marxa procedural.
##
## El Doctor Garcia té `persistent_id` i `death_flag`: si el jugador el mata,
## queda el cadàver saquejable i no torna a aparèixer viu.

const NpcPersistenceScript := preload("res://scripts/npc_persistence.gd")
const DOCTOR_PERSISTENT_ID := &"hospital_doctor_garcia"
const DOCTOR_DEATH_FLAG := &"garcia_mort"

# [nom, dialogue_id, posició, ruta, velocitat, espera]
const NPCS: Array = [
	# Doctor Garcia, al costat del llit de la sala de recuperació.
	["Doctor Garcia", "doctor_garcia", Vector3(-18, 0, 4.2),
		[Vector3(-18, 0, 4.2)], 0.0, 999.0],
]

## De nit el Doctor Garcia dorm en una camilla de la mateixa sala de
## recuperació. El llit és a (-29, 0, 4); la posició de casa és al costat,
## al passadís lliure de mobles, perquè hi pugui arribar caminant.
const HOMES := {
	"Doctor Garcia": Vector3(-26.9, 0.0, 4.0),
}


func _ready() -> void:
	var gs := get_node_or_null("/root/GameState")
	var scene_path := NpcPersistenceScript.scene_path_for(self)
	for cfg in NPCS:
		var npc := NPC.new()
		npc.display_name = cfg[0]
		npc.dialogue_id = StringName(cfg[1])
		npc.persistent_id = DOCTOR_PERSISTENT_ID
		npc.death_flag = DOCTOR_DEATH_FLAG
		npc.position = cfg[2]
		npc.patrol_route = cfg[3]
		npc.patrol_speed = cfg[4]
		npc.patrol_wait = cfg[5]
		npc.sleeps_at_night = true
		var home: Variant = HOMES.get(String(cfg[0]))
		if home is Vector3:
			npc.home_position = home
		if NpcPersistenceScript.apply(npc, gs, scene_path) != "absent":
			add_child(npc)
