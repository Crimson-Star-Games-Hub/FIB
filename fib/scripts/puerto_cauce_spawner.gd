extends "res://scripts/npc_roster_spawner.gd"
## Gent de **Puerto Hundido · El Cauce**: en Vicent, que talla canyís i compta barcasses per a l'Amparo
## (`puerto_hundido_spawner.gd`) sense preguntar-se gaire per a qui.

const CABANYAL := preload("res://scripts/puerto_hundido_spawner.gd")

## Qui ocupa la passera del mig mentre dura la gesta de la Confederació.
const RAIDERS := [
	{"kind": &"horda", "ruta": [Vector3(0.0, 0.7, 13.5), Vector3(0.0, 0.7, 6.0)]},
	{"kind": &"portuari", "ruta": [Vector3(-1.6, 0.7, 1.5)], "gir": PI},
	{"kind": &"horda", "ruta": [Vector3(11.5, 0.7, 14.0)], "gir": PI * 0.5},
	{"kind": &"portuari", "ruta": [Vector3(2.0, 0.7, 0.8)], "gir": PI},
]


func _ready() -> void:
	super()
	WarSkirmish.place(self, {"id": "cauce", "arma": "gesta_puerto_iniciada", "guanyada": "cauce_puerto_net",
		"enemics": RAIDERS.slice(0, RAIDERS.size() if CABANYAL.agents_hi_son() else RAIDERS.size() - 1)}, get("terreny"))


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
