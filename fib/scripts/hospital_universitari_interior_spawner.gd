extends "res://scripts/npc_roster_spawner.gd"
## Gent genèrica de l'**interior de l'Hospital Universitari**: recepció, un metge
## de passadís i un pacient de la sala de llits. Cap personatge únic.

const DIA := &"hospital_universitari"


func persistent_prefix() -> String:
	return "hospital_universitari_interior"


func defaults() -> Dictionary:
	return {"faction": &"terra_lliure", "sleeps_at_night": false, "detection_radius": 4.0}


func roster() -> Array:
	return [
		{
			"id": "InfermeraRecepcio", "display_name": "Infermera de recepció",
			"model_id": RasoCommunity.GENERIC_MODEL,
			"style_profile": _staff_profile(7201),
			"dialogue_id": DIA, "position": Vector3(-2.5, 0.05, 7.5), "yaw": PI,
		},
		{
			"id": "MetgePassadis", "display_name": "Metge",
			"model_id": RasoCommunity.GENERIC_MODEL,
			"style_profile": _staff_profile(7202),
			"dialogue_id": DIA, "position": Vector3(0.0, 0.05, 2.0), "yaw": 0.0,
			"patrol_route": [Vector3(0.0, 0.05, 2.0), Vector3(0.0, 0.05, -9.0)],
			"patrol_speed": 0.7, "patrol_wait": 4.0,
		},
		{
			"id": "PacientSala", "display_name": "Pacient",
			"model_id": RasoCommunity.GENERIC_MODEL,
			"style_profile": CharacterStyleLibrary.habitant_profile(7203),
			"dialogue_id": DIA, "position": Vector3(5.0, 0.05, -6.0), "yaw": -PI * 0.5,
		},
	]


static func _staff_profile(seed_value: int) -> Dictionary:
	var profile := CharacterStyleLibrary.habitant_profile(seed_value)
	profile.merge({"top": &"bata_metge", "bottom": &"pantalons_grisos", "dirt": 0.15}, true)
	return profile
