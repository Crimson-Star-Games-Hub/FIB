extends "res://scripts/npc_roster_spawner.gd"
## NPC del joc principal (hospital en ruïnes).
##
## De moment hi ha el **Doctor Garcia**, que espera al costat del llit on
## desperta el jugador i inicia la conversa de despertar (el diàleg
## `doctor_garcia`).
##
## El Doctor Garcia té `persistent_id` i `death_flag`: si el jugador el mata,
## queda el cadàver saquejable i no torna a aparèixer viu.

## De nit el Doctor Garcia dorm en una camilla de la mateixa sala de
## recuperació. El llit és a (-29, 0, 4); la posició de casa és al costat,
## al passadís lliure de mobles, perquè hi pugui arribar caminant.
const DOCTOR_HOME := Vector3(-26.9, 0.0, 4.0)


func roster() -> Array:
	return [
		{
			"display_name": "Doctor Garcia", "dialogue_id": &"doctor_garcia",
			"position": Vector3(-18, 0, 4.2), "yaw": PI, "home_position": DOCTOR_HOME,
			"persistent_id": &"hospital_doctor_garcia", "death_flag": &"garcia_mort",
		},
	]
