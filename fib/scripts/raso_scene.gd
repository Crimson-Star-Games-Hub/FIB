extends "res://scripts/location_scene.gd"
## Escena exterior de **El Raso** (el poble en ruïnes que envolta l'hospital).
##
## El món el genera `scripts/raso_world.gd`. Aquesta escena només prepara
## l'estat de joc: surt del mode de primera missió i conserva les missions i
## els flags de diàleg que ja portava la partida (no reinicia res en tornar
## de l'hospital, de l'ajuntament o del clavegueram).
##
## Els interiors dels edificis no es generen aquí: són escenes a part que es
## carregaran des de la porta corresponent.

const TERRAIN_SCRIPT := preload("res://scripts/raso_terrain.gd")
const TERRAIN_MARGIN := 0.2


## El poble té desnivells: el jugador es baixa al terreny, tret de les arribades
## que ja són sobre una llosa (balcó del motel, `keep_height`).
func _after_arrival(arrival_id: StringName, _arrived: bool) -> void:
	if not bool(SceneTransitionsScript.arrival(arrival_id).get("keep_height", false)):
		_snap_player_to_terrain(TERRAIN_SCRIPT, TERRAIN_MARGIN)
