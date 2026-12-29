extends "res://scripts/npc_roster_spawner.gd"
## Personatges d'**El Coso**: El Mayoral (contacte de la Gran Horda, font
## d'informació sobre el mercat d'esclaus per a l'origen de l'esclavista) i el
## Cautivo, un presoner que espera el seu torn a l'arena.


func persistent_prefix() -> String:
	return "coso"


func defaults() -> Dictionary:
	return {"faction": &"segona_gran_horda", "sleeps_at_night": false, "detection_radius": 4.5}


func roster() -> Array:
	return [
		{
			"id": "CosoMayoral", "display_name": "El Mayoral",
			"model_id": &"casco_mayoral", "dialogue_id": &"coso_mayoral",
			"position": Vector3(0.0, 0.31, -8.8), "yaw": PI,
		},
		{
			"id": "CosoCautivo", "display_name": "El Cautivo",
			"model_id": &"casco_cautivo", "dialogue_id": &"coso_cautivo",
			"position": Vector3(-4.2, 0.05, -2.0), "yaw": 2.4,
		},
	]
