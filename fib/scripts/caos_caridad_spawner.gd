extends "res://scripts/npc_roster_spawner.gd"
## Personal del **Hospital de la Caridad**: la germana Ángeles (única, atenció
## espiritual i curadora, venedora de medicines de la botiga `caridad`).


func roster() -> Array:
	return [
		{
			"id": "HermanaAngeles", "display_name": "Hermana Ángeles",
			"model_id": &"casco_hermana", "dialogue_id": &"caos_caridad",
			"faction": &"jesuites", "position": Vector3(3.7, 0.05, 1.7), "yaw": 1.35,
			"sleeps_at_night": false, "detection_radius": 4.5,
			"persistent_id": &"caridad_hermana", "death_flag": &"caridad_hermana_mort",
		},
	]
