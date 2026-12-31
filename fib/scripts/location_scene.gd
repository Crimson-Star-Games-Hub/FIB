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
const NpcFactoryScript := preload("res://scripts/npc_factory.gd")
const ConversationDirector := preload("res://scripts/npc_conversation_director.gd")


func _enter_tree() -> void:
	GameState.first_mission = false
	GameState.modal_open = false
	GameState.road.travelling = false
	GameState.road.journey = null


func _ready() -> void:
	_before_arrival()
	var arrival_id: StringName = GameState.pending_arrival
	var arrived := SceneTransitionsScript.apply_pending_arrival(self)
	if not arrived:
		var def := LocationRegistryScript.by_scene(scene_file_path)
		arrival_id = def.default_arrival if def != null else &""
		SceneTransitionsScript.place_player(self, arrival_id)
	_build_soundscape()
	_build_caravan()
	_build_vehicles()
	_build_train()
	_build_people()
	_after_arrival(arrival_id, arrived)


## S'hi ha entrat caminant des del districte del costat (`districte_transit.gd`): l'arrel és la mateixa,
## però el lloc que hi penja és un altre.
func arriba_caminant() -> void:
	_before_arrival()
	var arrival_id: StringName = GameState.take_pending_arrival()
	_build_soundscape()
	_build_caravan()
	_build_vehicles()
	_build_train()
	_build_people()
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


## Traginer de la caravana, si aquí hi ha parada. No té `persistent_id`: si mor, un altre dia n'hi haurà
## un altre, perquè sense caravana el jugador es quedaria tancat a la ciutat.
func _build_caravan() -> void:
	var def := LocationRegistryScript.by_scene(scene_file_path)
	if def == null or def.caravan.is_empty():
		return
	NpcFactoryScript.spawn(self, {
		"id": "Traginer", "display_name": "Traginer", "model_id": RasoCommunity.GENERIC_MODEL,
		"style_profile": CharacterStyleLibrary.habitant_profile(int(def.caravan["look"])),
		"dialogue_id": &"caravana", "sleeps_at_night": false, "detection_radius": 4.2,
		"position": def.caravan["position"], "yaw": def.caravan["yaw"],
	})


## El tren, si aquí hi ha parada.
func _build_train() -> void:
	var def := LocationRegistryScript.by_scene(scene_file_path)
	if def != null and not def.train.is_empty():
		var car := TrainCar.new()
		car.setup(def.train)
		add_child(car)


## La gent de la ciutat i les seves converses de fons, si la fitxa diu qui n'hi ha.
func _build_people() -> void:
	var def := LocationRegistryScript.by_scene(scene_file_path)
	if def == null or def.people.is_empty():
		return
	var spawner := Node3D.new()
	spawner.name = "Gent"
	spawner.set_script(load(def.people))
	add_child(spawner)
	var chatter := ConversationDirector.new()
	chatter.name = "Converses"
	chatter.place = def.id
	add_child(chatter)


## Vehicles del jugador que són aparcats aquí.
func _build_vehicles() -> void:
	var def := LocationRegistryScript.by_scene(scene_file_path)
	if def == null:
		return
	var yard := VehicleYard.new()
	yard.name = "Vehicles"
	yard.place = def.id
	add_child(yard)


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
