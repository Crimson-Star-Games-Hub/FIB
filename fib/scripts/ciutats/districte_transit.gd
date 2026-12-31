extends Node
## Canvi de districte sense tall: munta l'escena del costat a trossos mentre s'hi va i l'intercanvia.
##
## El món nou es construeix dins d'un `SubViewport` apagat, amb física pròpia, a pocs mil·lisegons per
## fotograma. En creuar es muda a l'escena nova, i el jugador i el HUD són els mateixos nodes: no es
## perd ni l'arma a la mà ni la postura. El món que es deixa es guarda sencer per si es torna enrere.

const NODE_NAME := "DistricteTransit"
const REGISTRY := preload("res://scripts/locations/location_registry.gd")
const UNIO := preload("res://scripts/ciutats/districte_unio.gd")
## Nodes que passen d'una escena a l'altra.
const CARRIED: Array[String] = ["Player", "HUD"]
const FREE_PER_FRAME := 40
const AUTOSAVE_DELAY := 1.5
## Només es deixa el que s'està muntant si l'altra porta és clarament més a prop o aquesta ja queda lluny.
const SWITCH_MARGIN := 4.0
const SWITCH_FRAMES := 30
## Passat aquest temps lluny de tota porta, el món guardat s'allibera.
const FORGET_FRAMES := 1200

## Mil·lisegons que ha durat l'últim canvi.
var durada_ms := 0.0
var _id := ""
var _near := INF
var _seen := 0
var _scene: Node3D
var _world: Node3D
var _view: SubViewport
var _done := false
var _working := false
## Models que es van carregant en un altre fil: guardats, no es tornen a llegir del disc.
var _held: Array[Resource] = []


static func of(tree: SceneTree) -> Node:
	var node := tree.root.get_node_or_null(NODE_NAME)
	if node == null:
		node = (load("res://scripts/ciutats/districte_transit.gd") as GDScript).new()
		node.name = NODE_NAME
		tree.root.add_child(node)
	return node


func _process(_delta: float) -> void:
	if _id != "" and Engine.get_physics_frames() - _seen > FORGET_FRAMES:
		_oblida()


func a_punt(id: String) -> bool:
	return _done and _id == id and is_instance_valid(_world)


## Comença a muntar `id` si no s'hi és ja. Amb dues portes a prop, guanya la més propera.
func prepara(id: String, distance: float) -> void:
	if _id == id:
		_near = distance
		_seen = Engine.get_physics_frames()
		return
	if _id != "" and distance > _near - SWITCH_MARGIN and Engine.get_physics_frames() - _seen < SWITCH_FRAMES:
		return
	_oblida()
	_id = id
	_near = distance
	_seen = Engine.get_physics_frames()
	_munta(id)


## Un sol muntatge alhora, i sempre fins al final: alliberar un món que encara s'està muntant penja el
## joc, i el desgast dels materials és compartit entre tots els que es munten.
func _munta(id: String) -> void:
	while _working:
		await get_tree().process_frame
		if _id != id:
			return
	_working = true
	await _munta_sencer(id)
	_working = false


func _munta_sencer(id: String) -> void:
	var path: String = REGISTRY.by_id(id).scene
	var paths := [path]
	for asset: String in _pieces(id):
		var file := CityKit.path_for(asset)
		if file != "" and not ResourceLoader.has_cached(file):
			paths.append(file)
	for p: String in paths:
		ResourceLoader.load_threaded_request(p)
	var packed: PackedScene
	var held: Array[Resource] = []
	for p: String in paths:
		while ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await get_tree().process_frame
		var res := ResourceLoader.load_threaded_get(p)
		if res != null:
			held.append(res)
		if p == path:
			packed = res as PackedScene
	if packed == null or _id != id:
		return
	_held.assign(held)
	await _sons(id)
	_scene = _shell(packed)
	_world = _scene.get_node("World")
	_scene.remove_child(_world)
	_world.owner = null
	_view = SubViewport.new()
	_view.own_world_3d = true
	_view.size = Vector2i(2, 2)
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_view)
	_world.set("per_trams", true)
	var building := _world
	_view.add_child(building)
	if not bool(building.get("muntat")):
		await building.acabat
	if _id == id and _world == building:
		_done = true
	else:
		_buida(building)


## Els sons del lloc, llegits abans d'arribar-hi: carregar-los en creuar costava 40 ms.
func _sons(id: String) -> void:
	for spec: Array in (REGISTRY.by_id(id).soundscape as Dictionary).get("loops", []):
		AmbienceSoundLibrary.positional_loop_stream(StringName(spec[0]))
		await get_tree().process_frame


## Escena nova sense el jugador ni el HUD: hi aniran els d'ara.
func _shell(packed: PackedScene) -> Node3D:
	var scene := packed.instantiate() as Node3D
	for item in CARRIED:
		var node := scene.get_node_or_null(item)
		if node != null:
			scene.remove_child(node)
			node.free()
	return scene


func _pieces(id: String) -> Dictionary:
	var names := {}
	var data := UNIO.table(id)
	for key: String in ["PECES", "TIRES", "RODES"]:
		for row: Array in data.get(key, []):
			if not String(row[0]).begins_with("RV_"):
				names[row[0]] = true
	return names


## Travessa la porta. `link` és la unió vista des de l'escena d'ara.
func creua(link: Dictionary, player: Node3D) -> void:
	var start := Time.get_ticks_usec()
	var tree := get_tree()
	var old := tree.current_scene as Node3D
	var old_id: String = REGISTRY.by_scene(old.scene_file_path).id
	var old_path := old.scene_file_path
	var back: Transform3D = (link["transform"] as Transform3D).affine_inverse()
	var target := back * player.global_transform
	var speed: Vector3 = back.basis * (player.get("velocity") as Vector3)
	var carried: Array[Node] = []
	for item in CARRIED:
		var node := old.get_node_or_null(item)
		if node != null:
			node.owner = null
			old.remove_child(node)
			carried.append(node)
	tree.root.remove_child(old)
	var scene := _scene
	if _world.get_parent() != null:
		_world.get_parent().remove_child(_world)
	_world.owner = null
	scene.add_child(_world)
	scene.move_child(_world, mini(2, scene.get_child_count() - 1))
	for node in carried:
		scene.add_child(node)
	GameState.set_pending_arrival(link["arrival"])
	tree.root.add_child(scene)
	tree.current_scene = scene
	player.global_transform = target
	player.set("velocity", speed)
	if player.has_method("reset_physics_interpolation"):
		player.reset_physics_interpolation()
	GameState.modal_open = false
	durada_ms = (Time.get_ticks_usec() - start) / 1000.0
	_guarda(old, old_id, old_path)
	LoadingScreen.scene_loaded.emit()
	var save := get_node_or_null("/root/SaveGame")
	if save != null and save.has_method("request_autosave") and not bool(save.call("is_loading")):
		save.call("request_autosave", AUTOSAVE_DELAY)


## El món que s'ha deixat queda a punt per tornar-hi; la resta de l'escena vella s'allibera.
func _guarda(old: Node3D, id: String, path: String) -> void:
	if _view != null:
		_view.queue_free()
		_view = null
	_id = id
	_near = 0.0
	_seen = Engine.get_physics_frames()
	_done = false
	_world = old.get_node("World") as Node3D
	var world := _world
	await get_tree().process_frame
	await get_tree().process_frame
	if _world != world:
		old.free()
		return
	old.remove_child(world)
	world.owner = null
	old.free()
	_scene = _shell(load(path) as PackedScene)
	var empty := _scene.get_node("World")
	_scene.remove_child(empty)
	empty.free()
	_done = true


func _oblida() -> void:
	_id = ""
	_done = false
	_near = INF
	if is_instance_valid(_scene):
		_scene.free()
	_scene = null
	# Si encara es munta, l'allibera `_munta_sencer` en acabar.
	if is_instance_valid(_world) and bool(_world.get("muntat")):
		_buida(_world)
	_world = null
	if is_instance_valid(_view):
		_view = null
	_held.clear()


## Allibera un món a poc a poc: de cop, es notaria.
func _buida(world: Node3D) -> void:
	var view := world.get_parent()
	var count := 0
	while is_instance_valid(world) and world.get_child_count() > 0:
		world.get_child(world.get_child_count() - 1).free()
		count += 1
		if count % FREE_PER_FRAME == 0:
			await get_tree().process_frame
	if is_instance_valid(world):
		world.free()
	if view is SubViewport and is_instance_valid(view):
		view.queue_free()


func _exit_tree() -> void:
	if is_instance_valid(_scene) and not _scene.is_inside_tree():
		_scene.free()
	if is_instance_valid(_world) and not _world.is_inside_tree():
		_world.free()
