extends "res://scripts/npc_roster_spawner.gd"
## Gent de **Conserves del Mar**: la Nuria i dos obrers que han tornat a engegar
## la salaó d'amagat de l'Ajuntament. Compren i venen menjar, i la Nuria té un
## encàrrec (`quests/cambra_freda.json`).


func persistent_prefix() -> String:
	return "conserves"


func defaults() -> Dictionary:
	return {"faction": &"raso", "sleeps_at_night": false, "detection_radius": 4.2,
		"model_id": RasoCommunity.GENERIC_MODEL}


func roster() -> Array:
	return [
		{
			"id": "Nuria", "display_name": "Nuria", "dialogue_id": &"conserves_nuria",
			"style_profile": CharacterStyleLibrary.habitant_profile(5303),
			"position": Vector3(-5.5, 0.05, -2.2), "yaw": 0.6,
		},
		{
			"id": "ObrerCinta", "display_name": "Obrer de la conservera",
			"dialogue_id": &"conserves_obrer",
			"style_profile": CharacterStyleLibrary.habitant_profile(5302),
			"position": Vector3(-3.4, 0.05, 3.3), "yaw": 0.0, "daily_pose": &"work",
		},
		{
			"id": "ObrerSal", "display_name": "Obrer de la conservera",
			"dialogue_id": &"conserves_obrer",
			"style_profile": CharacterStyleLibrary.habitant_profile(5301),
			"position": Vector3(5.6, 0.05, 6.4), "yaw": PI,
			"patrol_route": [Vector3(5.6, 0.05, 6.4), Vector3(-7.0, 0.05, 6.0)],
			"patrol_speed": 0.8, "patrol_wait": 3.0,
		},
	]
