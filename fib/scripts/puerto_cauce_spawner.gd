extends "res://scripts/npc_roster_spawner.gd"
## Gent de **Puerto Hundido · El Cauce**: en Vicent, que talla canyís i compta barcasses per a l'Amparo
## (`puerto_hundido_spawner.gd`) sense preguntar-se gaire per a qui.

const CABANYAL := preload("res://scripts/puerto_hundido_spawner.gd")


func persistent_prefix() -> String:
	return "puerto_cauce"


func defaults() -> Dictionary:
	return {"faction": &"", "sleeps_at_night": false, "detection_radius": 4.0}


func roster() -> Array:
	if not CABANYAL.agents_hi_son():
		return []
	return [{
		"id": "Vicent", "display_name": "Vicent",
		"model_id": &"puerto_canyisser", "dialogue_id": &"puerto_canyisser",
		"position": Vector3(-21.0, 0.6, 3.4), "yaw": -PI * 0.5,
	}]
