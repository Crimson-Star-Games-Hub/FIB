extends "res://scripts/npc_roster_spawner.gd"
## Gent de l'**Assemblea de la Confederació**, a Zaragoza: la Delegada Clara, que porta els tractes amb la
## gent de fora (botiga `asamblea` i origen diplomàtic), i dos guàrdies a la portalada.


func persistent_prefix() -> String:
	return "asamblea"


func defaults() -> Dictionary:
	return {"faction": &"confederacio_ebre", "sleeps_at_night": false, "detection_radius": 4.8}


func roster() -> Array:
	var out: Array = [
		{
			"id": "Clara", "display_name": "Delegada Clara",
			"model_id": &"asamblea_clara", "dialogue_id": &"asamblea_clara",
			"position": Vector3(1.4, 0.05, 0.2), "yaw": PI,
		},
		_guard("GuardiaA", -2.9),
		_guard("GuardiaB", 2.9),
	]
	# El President només és a l'Estrado quan la Delegada l'ha convocat per a
	# una audiència guanyada amb una gesta, i desapareix un cop feta: un
	# desconegut no hi parla mai de passada. Vegeu [[Missions principals]].
	if bool(DialogueManager.get_flag("cde_audiencia_convocada", false)) \
			and not bool(DialogueManager.get_flag("cde_audiencia_feta", false)):
		out.append({
			"id": "President", "display_name": "President Carles Soler i Puig",
			"model_id": &"president_cde", "dialogue_id": &"asamblea_president",
			"position": Vector3(0.0, 0.05, -5.0), "yaw": PI,
			"persistent_id": &"asamblea_president",
			"death_flag": &"asamblea_president_mort",
		})
	return out


func _guard(id: String, x: float) -> Dictionary:
	return {
		"id": id, "display_name": "Guàrdia de la CdE",
		"model_id": &"asamblea_guardia", "dialogue_id": &"asamblea_guardia",
		"faction_guard": true, "combat_weapon": &"pistola_plom",
		"position": Vector3(x, 0.05, 14.4), "yaw": 0.0,
	}
