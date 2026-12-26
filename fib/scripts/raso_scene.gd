extends Node3D
## Escena exterior de **El Raso** (el poble en ruïnes que envolta l'hospital).
##
## El món el genera `scripts/raso_world.gd`. Aquesta escena només prepara
## l'estat de joc: surt del mode de primera missió i conserva les missions i
## els flags de diàleg que ja portava la partida (no reinicia res en tornar
## de l'hospital, de l'ajuntament o del clavegueram).
##
## Els interiors dels edificis no es generen aquí: són escenes a part que es
## carregaran des de la porta corresponent.

## Posició a la plaça, just davant de la porta de l'Ajuntament, on apareix el
## jugador quan torna de l'interior (façana sud de l'edifici, a z ≈ −32).
const TOWN_HALL_EXIT_POSITION := Vector3(19.0, 0.2, -30.0)

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const TERRAIN_SCRIPT := preload("res://scripts/raso_terrain.gd")

## Posició al Carrer Major, just al costat de la tapa de clavegueram, on
## apareix el jugador quan torna de l'interior del clavegueram.
const SEWER_EXIT_POSITION := Vector3(2.5, 0.2, 60.2)

## Posició davant de la façana oest del motel, on apareix el jugador quan en
## surt. Mira cap al carrer (oest).
const MOTEL_EXIT_POSITION := Vector3(34.3, 0.2, 5.0)


func _enter_tree() -> void:
	GameState.first_mission = false
	GameState.modal_open = false


func _ready() -> void:
	# Arribades declarades a la taula única de `SceneTransitions` (església,
	# catacumbes...). Si n'hi ha cap, mana sobre els booleans antics. La tornada
	# del balcó de la planta alta del motel queda sobre la llosa del balcó i no
	# s'ha de baixar al terreny.
	var pending: StringName = GameState.pending_arrival
	if SceneTransitionsScript.apply_pending_arrival(self):
		if pending != &"raso_from_motel_upper":
			_snap_player_to_terrain()
		return
	if GameState.raso_entry_from_ajuntament:
		GameState.raso_entry_from_ajuntament = false
		_place_player_at_town_hall()
	elif GameState.raso_entry_from_clavegueram:
		GameState.raso_entry_from_clavegueram = false
		_place_player_at_sewer()
	elif GameState.raso_entry_from_motel:
		GameState.raso_entry_from_motel = false
		_place_player(MOTEL_EXIT_POSITION, PI * 0.5)
	_snap_player_to_terrain()


## Quan el jugador surt de l'Ajuntament, apareix davant de la façana mirant
## cap al carrer (sud), no a l'entrada de l'hospital.
func _place_player_at_town_hall() -> void:
	_place_player(TOWN_HALL_EXIT_POSITION, PI)


## Quan el jugador puja del clavegueram, apareix al costat de la tapa mirant
## cap al sud, seguint el Carrer Major.
func _place_player_at_sewer() -> void:
	_place_player(SEWER_EXIT_POSITION, PI)


func _place_player(position: Vector3, yaw: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player is Node3D:
		var body := player as Node3D
		body.global_position = position
		body.rotation.y = yaw


## Posa el jugador una mica per sobre del terreny perquè la gravetat el deixi
## a terra (el poble ara té desnivells i el terra no és pla a tot arreu).
func _snap_player_to_terrain() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player is Node3D:
		var p := (player as Node3D).global_position
		p.y = TERRAIN_SCRIPT.height(p.x, p.z) + 0.2
		(player as Node3D).global_position = p
