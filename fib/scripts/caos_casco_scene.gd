extends Node3D
## Escena d'**El Casco Viejo (Ciudad Caos)**. Prepara l'estat de joc i aplica
## l'arribada declarada a `SceneTransitions` (des d'El Arrabal, de l'Hospital
## de la Caridad o d'El Coso). Si s'obre sola, el jugador apareix al portal sud.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const ENTRANCE_POSITION := Vector3(0.0, 0.2, 38.0)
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
