extends Node3D
## Escena del **Camp dels Vàndalos**.
##
## El món el genera `scripts/camp_vandals_world.gd` (bosc, camí de terra,
## palissada, torre, tugurio, clos i tron del líder). Aquesta escena només
## prepara l'estat de joc i aplica l'arribada declarada a `SceneTransitions`:
## si el jugador ve d'El Raso, apareix al sud del camí mirant cap al camp;
## si l'escena s'obre directament (editor o proves), també.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const TERRAIN_SCRIPT := preload("res://scripts/camp_terrain.gd")
const ENTRANCE_POSITION := Vector3(-3.1, 0.4, 51.2)
const ENTRANCE_YAW := 0.0


func _enter_tree() -> void:
	GameState.first_mission = false
	GameState.modal_open = false


func _ready() -> void:
	if SceneTransitionsScript.apply_pending_arrival(self):
		_snap_player_to_terrain()
		return
	_place_player(ENTRANCE_POSITION, ENTRANCE_YAW)
	_snap_player_to_terrain()


## Col·loca el jugador a l'entrada si l'escena s'obre directament.
func _place_player(position: Vector3, yaw: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player is Node3D:
		var body := player as Node3D
		body.global_position = position
		body.rotation.y = yaw


## Posa el jugador una mica per sobre del relleu perquè la gravetat l'hi deixi.
func _snap_player_to_terrain() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player is Node3D:
		var p := (player as Node3D).global_position
		p.y = TERRAIN_SCRIPT.height(p.x, p.z) + 0.25
		(player as Node3D).global_position = p
