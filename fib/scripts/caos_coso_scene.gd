extends Node3D
## Escena de l'**interior d'El Coso** (plaça de toros de Ciudad Caos). El món
## el genera `scripts/caos_coso_world.gd`; l'El Mayoral i el Cautivo són a
## `scripts/caos_coso_spawner.gd`.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const ENTRANCE_POSITION := Vector3(0.0, 0.2, 13.0)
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
