extends Node3D
## Escena base de totes les ubicacions.
##
## Prepara l'estat de joc i col·loca el jugador a l'arribada pendent o, si
## l'escena s'obre sola, a la `default_arrival` de la seva fitxa
## (`scripts/locations/<id>.gd`). Un lloc sense lògica pròpia fa servir aquest
## script tal qual; la resta n'hereten i omplen `_before_arrival` i
## `_after_arrival` en lloc de reescriure `_ready`.

const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const LocationRegistryScript := preload("res://scripts/locations/location_registry.gd")


func _enter_tree() -> void:
	GameState.first_mission = false
	GameState.modal_open = false


func _ready() -> void:
	_before_arrival()
	var arrival_id: StringName = GameState.pending_arrival
	var arrived := SceneTransitionsScript.apply_pending_arrival(self)
	if not arrived:
		var def := LocationRegistryScript.by_scene(scene_file_path)
		arrival_id = def.default_arrival if def != null else &""
		SceneTransitionsScript.place_player(self, arrival_id)
	_build_soundscape()
	_after_arrival(arrival_id, arrived)


## S'hi ha entrat caminant des del districte del costat (`districte_transit.gd`): l'arrel és la mateixa,
## però el lloc que hi penja és un altre.
func arriba_caminant() -> void:
	_before_arrival()
	var arrival_id: StringName = GameState.take_pending_arrival()
	_build_soundscape()
	_after_arrival(arrival_id, true)


## So propi del lloc, si la fitxa en porta.
func _build_soundscape() -> void:
	var def := LocationRegistryScript.by_scene(scene_file_path)
	if def == null or def.soundscape.is_empty():
		return
	var audio := ZoneAudio.new()
	audio.name = "SoDeLaZona"
	audio.setup(def.soundscape)
	add_child(audio)


## Feina pròpia de l'escena abans de col·locar el jugador.
func _before_arrival() -> void:
	pass


## Feina pròpia un cop col·locat. `arrived` és fals si l'escena s'ha obert sola.
func _after_arrival(_arrival_id: StringName, _arrived: bool) -> void:
	pass


## Posa el jugador una mica per sobre del relleu perquè la gravetat l'hi deixi.
## `terrain` és un script amb `height(x, z)`.
func _snap_player_to_terrain(terrain: GDScript, margin: float) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var p := player.global_position
	p.y = float(terrain.call("height", p.x, p.z)) + margin
	player.global_position = p
