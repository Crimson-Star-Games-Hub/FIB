extends Node3D
## Escena de **La Estación (Ciudad Caos)**. Prepara l'estat de joc i aplica
## l'arribada declarada a `SceneTransitions` (des de l'Ensanche o de l'Almacén).
## Si s'obre sola, el jugador apareix a l'entrada nord.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const ENTRANCE_POSITION := Vector3(0.0, 0.2, -38.2)
const ENTRANCE_YAW := PI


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
