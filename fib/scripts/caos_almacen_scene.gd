extends Node3D
## Escena de l'**Almacén de la Estación** (La Estación, Ciudad Caos). El món el
## genera `scripts/caos_almacen_world.gd`; el Preso del Almacén és a
## `scripts/caos_almacen_spawner.gd`.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const ENTRANCE_POSITION := Vector3(0.0, 0.2, -6.0)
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
