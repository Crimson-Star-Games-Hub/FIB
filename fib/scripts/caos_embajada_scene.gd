extends Node3D
## Escena de l'**Embaixada de la Confederació de l'Ebre** a El Ensanche. El món
## Art Deco el genera `scripts/caos_embajada_world.gd`; l'Embajadora Clara és a
## `scripts/caos_embajada_spawner.gd`. En entrar-hi es compleix l'àrea
## `embaixada_cde_ciudad_caos` de l'origen diplomàtic.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const ENTRANCE_POSITION := Vector3(0.0, 0.2, 8.2)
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
