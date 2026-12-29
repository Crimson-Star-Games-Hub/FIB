extends "res://scripts/npc_roster_spawner.gd"
## Personatge de l'**Almacén de la Estación**: el Preso del Almacén, tancat a la
## gàbia de ferro del sud-est del magatzem. El seu diàleg permet alliberar-lo.


func roster() -> Array:
	return [
		{
			"id": "PresoDelAlmacen", "display_name": "Preso del Almacén",
			"model_id": &"estacion_prisionero", "dialogue_id": &"estacion_preso_almacen",
			"faction": &"arrabal", "position": Vector3(9.0, 0.05, 5.6), "yaw": PI * 0.5,
			"sleeps_at_night": false, "detection_radius": 4.8,
			"persistent_id": &"almacen_preso", "death_flag": &"almacen_preso_mort",
		},
	]
