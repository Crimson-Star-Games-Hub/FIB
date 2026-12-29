extends "res://scripts/npc_roster_spawner.gd"
## Personal de l'**Embaixada de la CdE**: l'Embajadora Clara, única ambaixadora
## de la Confederació de l'Ebre a Ciudad Caos (diàleg `embajada_cde`, botiga
## `embajada` i opcions de relació de facció).


func roster() -> Array:
	return [
		{
			"id": "EmbajadoraClara", "display_name": "Embajadora Clara",
			"model_id": &"embajada_cde", "dialogue_id": &"embajada_cde",
			"faction": &"confederacio_ebre", "position": Vector3(0.0, 0.24, -8.55), "yaw": PI,
			"sleeps_at_night": false, "detection_radius": 4.8,
			"persistent_id": &"embajada_clara", "death_flag": &"embajada_clara_mort",
		},
	]
