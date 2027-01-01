extends "res://scripts/npc_roster_spawner.gd"
## Gent de **la Monumental** a M-Zero: el cacique de l'Explanada, un general
## dels Matadores i un predicador del Purgatorio fan la feina diària. El
## Gran Matador i el Vicari només apareixen quan una gesta els ha convocat —
## parlar-hi és un honor excepcional, mai una conversa de carrer. Vegeu
## [[Missions principals]].


func persistent_prefix() -> String:
	return "mzero"


func defaults() -> Dictionary:
	return {"faction": &"segona_gran_horda", "sleeps_at_night": false}


func roster() -> Array:
	var out: Array = [
		{
			"id": "Cacique", "display_name": "Cacique Brama",
			"model_id": &"cacique_horda", "dialogue_id": &"mzero_cacique",
			"position": Vector3(-8.0, 0.2, 30.0), "yaw": PI,
		},
		{
			"id": "General", "display_name": "General Farruco",
			"model_id": &"general_matador", "dialogue_id": &"mzero_general",
			"position": Vector3(6.0, 0.2, 2.0), "yaw": 0.0,
		},
		{
			"id": "Predicador", "display_name": "Predicador del Purgatorio",
			"model_id": &"penitent_horda", "dialogue_id": &"mzero_predicador",
			"position": Vector3(-8.0, 0.2, -16.0), "yaw": 0.0,
		},
	]
	if bool(DialogueManager.get_flag("sgh_matador_convocada", false)) \
			and not bool(DialogueManager.get_flag("audiencia_gran_matador", false)):
		out.append({
			"id": "GranMatador", "display_name": "El Gran Matador",
			"model_id": &"gran_matador", "dialogue_id": &"gran_matador",
			"position": Vector3(40.0, 0.2, -12.0), "yaw": PI * 0.5,
		})
	if bool(DialogueManager.get_flag("sgh_vicari_convocada", false)) \
			and not bool(DialogueManager.get_flag("audiencia_vicari", false)):
		out.append({
			"id": "Vicari", "display_name": "El Vicari del Purgatorio",
			"model_id": &"vicari_purgatorio", "dialogue_id": &"vicari_purgatorio",
			"position": Vector3(6.0, 0.2, -30.0), "yaw": PI,
		})
	return out
