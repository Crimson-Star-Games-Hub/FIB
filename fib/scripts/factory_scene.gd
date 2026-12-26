extends Node3D
## Escena comuna de l'**interior de les tres fàbriques bessones** de El Raso.
##
## El món el genera `scripts/factory_world.gd` segons el `theme` del node
## `World`, i la decoració específica viu als mòduls `factory_theme_*.gd`.
## Aquesta escena només prepara l'estat de joc i aplica l'arribada declarada a
## `SceneTransitions` (entrada des de la porta del polígon o càrrega directa).

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const ENTRANCE_POSITION := Vector3(FactoryLayout.ENTRANCE_X, 0.2, -8.1)
const ENTRANCE_YAW := PI


func _enter_tree() -> void:
	GameState.first_mission = false
	GameState.modal_open = false


func _ready() -> void:
	if SceneTransitionsScript.apply_pending_arrival(self):
		return
	_place_player(ENTRANCE_POSITION, ENTRANCE_YAW)


## Col·loca el jugador a l'entrada si l'escena s'obre directament (editor o
## proves). Les arribades des de portes ja les resol `SceneTransitions`.
func _place_player(position: Vector3, yaw: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player is Node3D:
		var body := player as Node3D
		body.global_position = position
		body.rotation.y = yaw
