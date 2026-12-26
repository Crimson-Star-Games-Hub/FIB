extends Node3D
## Escena de l'**interior de l'Ajuntament de El Raso**.
##
## El món el genera `scripts/ajuntament_world.gd` (quatre plantes, atri, escala
## i mobiliari). Aquesta escena només prepara l'estat de joc i col·loca el
## jugador a l'entrada quan arriba des de la porta de la façana.
##
## Els NPCs (l'Alcalde i el seu guardaespaldes, Carlos) els crea
## `scripts/ajuntament_spawner.gd` a la planta de dalt de tot.

## Posició del vestíbul, just endins de la porta principal.
const ENTRANCE_POSITION := Vector3(0.0, 0.2, 7.2)


func _enter_tree() -> void:
	GameState.first_mission = false
	GameState.modal_open = false


func _ready() -> void:
	if GameState.ajuntament_entry_from_raso:
		GameState.ajuntament_entry_from_raso = false
		var player := get_tree().get_first_node_in_group("player")
		if player is Node3D:
			var body := player as Node3D
			body.global_position = ENTRANCE_POSITION
			body.rotation.y = 0.0
