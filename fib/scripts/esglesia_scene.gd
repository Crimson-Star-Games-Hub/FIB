extends Node3D
## Escena de l'**interior de l'església catòlica de El Raso**.
##
## El món el genera `scripts/esglesia_world.gd` (nau, altar, vitralls i la
## porta de les catacumbes) i els fidels `scripts/esglesia_spawner.gd` (el
## rector i la congregació). Aquesta escena només prepara l'estat de joc i
## aplica l'arribada declarada a `SceneTransitions`.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const ENTRANCE_POSITION := Vector3(0.0, 0.2, 14.2)


func _enter_tree() -> void:
	GameState.first_mission = false
	GameState.modal_open = false


func _ready() -> void:
	_connect_public_act_director()
	if SceneTransitionsScript.apply_pending_arrival(self):
		return
	_place_player(ENTRANCE_POSITION, 0.0)


## Quan el Rector Andrés ha de pronunciar un discurs davant la congregació,
## el [E] del jugador passa pel director de l'acte públic en lloc d'obrir el
## diàleg modal normal.
func _connect_public_act_director() -> void:
	var director := get_node_or_null("ActePublicDirector")
	var spawner := get_node_or_null("NPCs")
	if director == null or spawner == null:
		return
	var priest: Variant = spawner.get("capella")
	if priest is NPC:
		(priest as NPC).interact_override = Callable(director, "try_start_for_npc")


## Col·loca el jugador a l'entrada si l'escena s'obre directament (editor o
## proves). Les arribades des de portes ja les resol `SceneTransitions`.
func _place_player(position: Vector3, yaw: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player is Node3D:
		var body := player as Node3D
		body.global_position = position
		body.rotation.y = yaw
