extends Node3D
## Escena de la **Platja del Naufragi**.
##
## El món el genera `scripts/platja_naufragi_world.gd` (camí entre
## penyasegats, cala, buc encallat i far). Aquesta escena només prepara
## l'estat de joc i aplica l'arribada declarada a `SceneTransitions`: si el
## jugador arriba des d'El Raso, apareix darrere del portal i mira cap a la
## cala; si s'obre directament (editor o proves), també.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const ENTRANCE_POSITION := Vector3(0.0, 3.65, 74.0)
const ENTRANCE_YAW := 0.0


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
