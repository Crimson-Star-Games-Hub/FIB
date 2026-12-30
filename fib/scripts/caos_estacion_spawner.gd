extends "res://scripts/npc_roster_spawner.gd"
## Població exterior de **La Estación**: El Corralero i un Matón de la Horda,
## La Sombra (venedora del mercado negre), El Chapista dels tallers, Nadia
## (Terra Lliure) i un Prisionero dels corrals.


func persistent_prefix() -> String:
	return "estacion"


func defaults() -> Dictionary:
	return {"sleeps_at_night": false, "detection_radius": 4.5}


func roster() -> Array:
	return [
		{
			"id": "ElCorralero", "display_name": "El Corralero",
			"model_id": &"estacion_corralero", "dialogue_id": &"estacion_corrales",
			"faction": &"segona_gran_horda", "position": Vector3(-23.8, 0.05, 32.2), "yaw": 0.0,
		},
		{
			"id": "MatonHorda", "display_name": "Matón de la Horda",
			"model_id": &"estacion_horda", "dialogue_id": &"estacion_horda",
			"faction": &"segona_gran_horda", "position": Vector3(4.2, 0.05, 32.8), "yaw": 0.0,
		},
		{
			"id": "LaSombra", "display_name": "La Sombra",
			"model_id": &"estacion_traficante", "dialogue_id": &"estacion_mercado",
			"faction": &"barons_de_jerez", "position": Vector3(-33.8, 0.05, -8.0), "yaw": -PI * 0.5,
		},
		{
			"id": "ElChapista", "display_name": "El Chapista",
			"model_id": &"estacion_mecanico", "dialogue_id": &"estacion_mecanico",
			"faction": &"arrabal", "position": Vector3(32.6, 0.05, -10.6), "yaw": PI * 0.5,
		},
		{
			"id": "Nadia", "display_name": "Nadia",
			"model_id": &"estacion_terraliure", "dialogue_id": &"estacion_terraliure",
			"faction": &"terra_lliure", "position": Vector3(-11.6, 0.05, 32.0), "yaw": -PI * 0.5,
		},
		{
			"id": "Prisionero", "display_name": "Prisionero",
			"model_id": &"estacion_prisionero", "dialogue_id": &"estacion_prisionero",
			"faction": &"arrabal", "position": Vector3(-34.0, 0.05, 35.4), "yaw": 0.0,
		},
	]
