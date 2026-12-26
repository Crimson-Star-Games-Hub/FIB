extends Node3D
## Escena d'**El Ensanche (Ciudad Caos)**. Prepara l'estat de joc i aplica
## l'arribada declarada a `SceneTransitions` (des del Casco o de l'Embaixada).
## Si s'obre sola, el jugador apareix al portal de ponent.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const ENTRANCE_POSITION := Vector3(-37.5, 0.2, 0.0)
const ENTRANCE_YAW := -PI * 0.5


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
