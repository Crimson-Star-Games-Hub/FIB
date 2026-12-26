extends Node3D
## Escena d'**El Arrabal (Ciudad Caos)**. El món el genera
## `scripts/caos_arrabal_world.gd`. Aquesta escena només prepara l'estat de joc
## i aplica l'arribada declarada a `SceneTransitions` (des d'El Raso, des de
## l'epíleg de la Successió o per viatge ràpid). Si l'escena s'obre sola, el
## jugador apareix al Control de la Carretera.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const ENTRANCE_POSITION := Vector3(0.0, 0.2, 40.5)
const ENTRANCE_YAW := 0.0


func _enter_tree() -> void:
	GameState.first_mission = false
	GameState.modal_open = false


func _ready() -> void:
	if SceneTransitionsScript.apply_pending_arrival(self):
		return
	var player := get_tree().get_first_node_in_group("player")
	if player is Node3D:
		var body := player as Node3D
		body.global_position = ENTRANCE_POSITION
		body.rotation.y = ENTRANCE_YAW
