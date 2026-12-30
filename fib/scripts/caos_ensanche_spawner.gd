extends "res://scripts/npc_roster_spawner.gd"
## Població d'**El Ensanche**: el Cambista dels Barons a la Casa de Canvi,
## la Ingeniera Salma a la Delegació del Tecnat, el Capatàs de l'obra aturada
## i dos guàrdies de la Confederació de l'Ebre davant l'Embaixada.


func persistent_prefix() -> String:
	return "ensanche"


func defaults() -> Dictionary:
	return {"sleeps_at_night": false, "detection_radius": 4.5}


func roster() -> Array:
	return [
		{
			"id": "ElCambista", "display_name": "El Cambista",
			"model_id": &"ensanche_cambista", "dialogue_id": &"ensanche_cambista",
			"faction": &"barons_de_jerez",
			"position": Vector3(24.5, 0.05, 5.0), "yaw": PI * 0.5,
		},
		{
			"id": "IngenieraSalma", "display_name": "Ingeniera Salma",
			"model_id": &"ensanche_tecnico", "dialogue_id": &"ensanche_tecnico",
			"faction": &"tecnat_al_andalus",
			"position": Vector3(30.0, 0.05, -19.6), "yaw": PI,
		},
		{
			"id": "ElCapataz", "display_name": "El Capataz",
			"model_id": &"ensanche_obrero", "dialogue_id": &"ensanche_obrero",
			"faction": &"arrabal",
			"position": Vector3(-7.2, 0.05, 1.6), "yaw": PI * 0.5,
			"patrol_route": [Vector3(-7.2, 0.05, 1.6), Vector3(-11.7, 0.05, -2.2),
				Vector3(-15.0, 0.05, 2.6)],
			"patrol_speed": 0.55, "patrol_wait": 2.6,
		},
		{
			"id": "GuardiaEmbajadaA", "display_name": "Guàrdia de la CdE",
			"model_id": &"ensanche_guardia", "dialogue_id": &"ensanche_guardia",
			"faction": &"confederacio_ebre",
			"faction_guard": true, "combat_weapon": &"pistola_plom",
			"position": Vector3(-4.6, 0.05, -23.2), "yaw": PI,
		},
		{
			"id": "GuardiaEmbajadaB", "display_name": "Guàrdia de la CdE",
			"model_id": &"ensanche_guardia", "dialogue_id": &"ensanche_guardia",
			"faction": &"confederacio_ebre",
			"faction_guard": true, "combat_weapon": &"pistola_plom",
			"position": Vector3(4.6, 0.05, -23.2), "yaw": PI,
		},
	]
