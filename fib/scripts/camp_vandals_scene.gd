extends "res://scripts/location_scene.gd"
## Escena del **Camp dels Vàndalos**.
##
## El món el genera `scripts/camp_vandals_world.gd` (bosc, camí de terra,
## palissada, torre, tugurio, clos i tron del líder). Aquesta escena només
## prepara l'estat de joc i aplica l'arribada declarada a `SceneTransitions`:
## si el jugador ve d'El Raso, apareix al sud del camí mirant cap al camp;
## si l'escena s'obre directament (editor o proves), també.

const TERRAIN_SCRIPT := preload("res://scripts/camp_terrain.gd")
const TERRAIN_MARGIN := 0.25


func _after_arrival(_arrival_id: StringName, _arrived: bool) -> void:
	_snap_player_to_terrain(TERRAIN_SCRIPT, TERRAIN_MARGIN)
