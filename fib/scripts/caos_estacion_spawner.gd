extends "res://scripts/npc_roster_spawner.gd"
## Població exterior de **La Estación**: El Corralero —l'únic home de la
## Horda que queda a la ciutat—, La Sombra (venedora del mercado negre),
## El Chapista dels tallers, Nadia (aiguadera, a l'altra banda de la via)
## i un Prisionero dels corrals. La Horda no governa res aquí: té un
## home als corrals i prou.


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
			# A l'altra banda de la via, lluny dels corrals: si els de la
			# Horda la veuen xerrant amb algú, tots dos ho paguen.
			"id": "Nadia", "display_name": "Nadia",
			"model_id": &"estacion_nadia", "dialogue_id": &"estacion_nadia",
			"faction": &"arrabal", "position": Vector3(-24.0, 0.05, -15.0), "yaw": PI * 0.5,
		},
		{
			"id": "Prisionero", "display_name": "Prisionero",
			"model_id": &"estacion_prisionero", "dialogue_id": &"estacion_prisionero",
			"faction": &"arrabal", "position": Vector3(-34.0, 0.05, 35.4), "yaw": 0.0,
		},
	]
