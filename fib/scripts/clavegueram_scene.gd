extends Node3D
## Escena de l'**interior del clavegueram de El Raso**.
##
## El món el genera `scripts/clavegueram_world.gd` (galeria principal, canal
## d'aigua, galeries laterals, bombes i escala de gat). Aquesta escena només
## prepara l'estat de joc i col·loca el jugador sota la tapa del carrer quan
## arriba des de la porta de la superfície.

## Posició al peu de l'escala de gat, just sota la tapa del Carrer Major.
const ENTRANCE_POSITION := Vector3(2.55, 0.5, 27.5)
## Posició davant de la porta del túnel de ventilació, al fons de la galeria
## de bombes (est). El jugador mira cap a la galeria principal.
const BUNKER_EXIT_POSITION := Vector3(23.0, 0.2, 0.0)


func _enter_tree() -> void:
	GameState.first_mission = false
	GameState.modal_open = false


func _ready() -> void:
	if GameState.clavegueram_entry_from_raso:
		GameState.clavegueram_entry_from_raso = false
		var player := get_tree().get_first_node_in_group("player")
		if player is Node3D:
			var body := player as Node3D
			body.global_position = ENTRANCE_POSITION
			# Mira cap al fons de la galeria (sud del món, −Z).
			body.rotation.y = 0.0
	elif GameState.clavegueram_entry_from_bunker:
		GameState.clavegueram_entry_from_bunker = false
		var player := get_tree().get_first_node_in_group("player")
		if player is Node3D:
			var body := player as Node3D
			body.global_position = BUNKER_EXIT_POSITION
			# Mira cap a la galeria principal (oest, −X).
			body.rotation.y = PI * 0.5
