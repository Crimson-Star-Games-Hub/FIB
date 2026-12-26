extends Node3D
## Escena de les **catacumbes de l'església de El Raso**.
##
## El món el genera `scripts/catacumbes_world.gd` (galeria, cripta, osari i
## cambra dels màrtirs). Aquesta escena prepara l'estat, marca la visita perquè
## el rector en pugui parlar i aplica l'arribada de `SceneTransitions`.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const ENTRANCE_POSITION := Vector3(0.0, 0.2, 24.6)


func _enter_tree() -> void:
	GameState.first_mission = false
	GameState.modal_open = false
	var dm := get_node_or_null("/root/DialogueManager")
	if dm != null and dm.has_method("set_flag"):
		dm.set_flag("catacumbes_visitades", true)


func _ready() -> void:
	if SceneTransitionsScript.apply_pending_arrival(self):
		return
	_place_player(ENTRANCE_POSITION, 0.0)


func _place_player(position: Vector3, yaw: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player is Node3D:
		var body := player as Node3D
		body.global_position = position
		body.rotation.y = yaw
