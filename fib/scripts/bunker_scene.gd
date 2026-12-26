extends Node3D
## Escena del **búnker secret de l'Inhibidor**.
##
## El món el genera `scripts/bunker_world.gd`. Aquesta escena prepara l'estat de
## joc i col·loca el jugador al túnel de ventilació quan arriba des del
## clavegueram.

## Posició del túnel, just endins de la porta de tornada al clavegueram.
const ENTRANCE_POSITION := Vector3(0.0, 0.2, 14.4)


func _enter_tree() -> void:
	GameState.first_mission = false
	GameState.modal_open = false


func _ready() -> void:
	if GameState.bunker_entry_from_clavegueram:
		GameState.bunker_entry_from_clavegueram = false
		var player := get_tree().get_first_node_in_group("player")
		if player is Node3D:
			var body := player as Node3D
			body.global_position = ENTRANCE_POSITION
			# Mira cap al fons del búnker (sud, −Z).
			body.rotation.y = 0.0
