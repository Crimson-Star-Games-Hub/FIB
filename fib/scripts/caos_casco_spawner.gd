extends "res://scripts/npc_roster_spawner.gd"
## Població del **Casco Viejo**: Rocío (curtidora de les Adoberies), el germà Damián (un predicador solitari vora
## El Coso: no representa cap exèrcit) i Doña Carmen (veïna que volta la plaça del Cardenal). Si el jugador
## ha alliberat el Preso del Almacén, també hi viu ell.


const CageScript := preload("res://scripts/caos_almacen_cage.gd")
const AlmacenSpawner := preload("res://scripts/caos_almacen_spawner.gd")


func persistent_prefix() -> String:
	return "casco"


func defaults() -> Dictionary:
	return {"sleeps_at_night": false, "detection_radius": 4.2}


func roster() -> Array:
	var people := _residents()
	if DialogueManager.get_flag(CageScript.FREED_FLAG, false):
		var freed: Dictionary = AlmacenSpawner.PRISONER.duplicate()
		freed.merge({"position": Vector3(-35.4, 0.05, 16.4), "yaw": -PI * 0.5}, true)
		people.append(freed)
	return people


func _residents() -> Array:
	return [
		{
			"id": "Rocio", "display_name": "Rocío",
			"model_id": &"casco_curtidora", "dialogue_id": &"casco_curtidora",
			"faction": &"arrabal",
			"position": Vector3(-37.6, 0.05, 22.0), "yaw": -PI * 0.5,
		},
		{
			# Sense facció: un home sol amb un sermó, no una presència de la Horda.
			"id": "Damian", "display_name": "Hermano Damián",
			"model_id": &"casco_predicador", "dialogue_id": &"casco_predicador",
			"position": Vector3(22.0, 0.05, -7.6), "yaw": PI * 0.8,
		},
		{
			"id": "Carmen", "display_name": "Doña Carmen",
			"model_id": &"casco_vecina", "dialogue_id": &"casco_vecina",
			"faction": &"arrabal",
			"position": Vector3(-3.4, 0.05, 13.4), "yaw": PI * 0.5,
			"patrol_route": [Vector3(-3.4, 0.05, 13.4), Vector3(-3.4, 0.05, 2.4)],
			"patrol_speed": 0.55, "patrol_wait": 2.8,
		},
	]
