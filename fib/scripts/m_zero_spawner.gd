extends "res://scripts/npc_roster_spawner.gd"
## Gent de **la Monumental** a M-Zero: el cacique de l'Explanada, un general
## dels Matadores i un predicador del Purgatorio fan la feina diària. El
## Gran Matador i el Vicari són a la Sala del Trono des que una gesta els ha
## convocat: abans, la sala és buida i ningú no s'hi deixa veure. Vegeu
## [[Missions principals]].


func _ready() -> void:
	super()
	add_child(ArenaTrial.new())


func persistent_prefix() -> String:
	return "mzero"


func defaults() -> Dictionary:
	return {"faction": &"segona_gran_horda", "sleeps_at_night": false}


func roster() -> Array:
	var out: Array = [
		{
			"id": "Cacique", "display_name": "Cacic Brama",
			"model_id": &"cacique_horda", "dialogue_id": &"mzero_cacique",
			"position": Vector3(-8.0, 0.2, 30.0), "yaw": PI,
		},
		{
			"id": "General", "display_name": "General Farruco",
			"model_id": &"general_matador", "dialogue_id": &"mzero_general",
			"position": Vector3(2.2, 0.2, 7.4), "yaw": 0.0,
		},
		{
			"id": "Predicador", "display_name": "Predicador del Purgatorio",
			"model_id": &"penitent_horda", "dialogue_id": &"mzero_predicador",
			"position": Vector3(-6.0, 0.2, -4.0), "yaw": 0.0,
		},
	]
	if bool(DialogueManager.get_flag("sgh_matador_convocada", false)):
		out.append({
			"id": "GranMatador", "display_name": "El Gran Matador",
			"model_id": &"gran_matador", "dialogue_id": &"gran_matador",
			"position": Vector3(41.4, 0.2, -17.0), "yaw": PI,
		})
	if bool(DialogueManager.get_flag("sgh_vicari_convocada", false)):
		out.append({
			"id": "Vicari", "display_name": "El Vicari del Purgatorio",
			"model_id": &"vicari_purgatorio", "dialogue_id": &"vicari_purgatorio",
			"position": Vector3(41.6, 0.2, -11.5), "yaw": PI,
		})
	return out
