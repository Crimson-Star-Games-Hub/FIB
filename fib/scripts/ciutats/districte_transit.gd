extends Node
## Canvi de districte sense tall: munta l'escena del costat a trossos mentre s'hi va i l'intercanvia.
##
## El món nou es construeix dins d'un `SubViewport` apagat, amb física pròpia, a pocs mil·lisegons per
## fotograma. En creuar es posa al lloc del vell sota la mateixa arrel, sense tocar el jugador ni el HUD:
## no es perd ni l'arma a la mà ni la postura. El món que es deixa es guarda sencer per si es torna enrere.

const NODE_NAME := "DistricteTransit"
const REGISTRY := preload("res://scripts/locations/location_registry.gd")
const UNIO := preload("res://scripts/ciutats/districte_unio.gd")
const DESGAST := preload("res://scripts/ciutats/ciutat_desgast_dades.gd")
const FERIDA := preload("res://scripts/caos_ferida.gd")
## Escena base de les ciutats, sense el jugador ni el HUD. No pot ser cap `preload`: `maqueta_world.gd` acaba
## carregant aquest script, i si l'escena es llegeix mentre ell es compila, el món hi queda sense script.
const LLOC := "res://scenes/maquetes/maqueta_lloc.tscn"
## Nodes que passen d'una escena a l'altra.
const CARRIED: Array[String] = ["Player", "HUD"]
## El que es nota si falta un sol fotograma. La resta (gent, decorat solt, decals, llums afegits) hi va entrant
## després, d'un en un: de cop, costava mig segon.
const AT_ONCE: Array[String] = ["WorldEnvironment", "Sunlight", "PostProcess", "SkyWeather"]
const ADD_EVERY := 3
const FREE_PER_FRAME := 40
const MATERIAL_USEC := 1500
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
## Món que s'està muntant: fins que no acaba, només el pot alliberar `_munta_sencer`.
var _building: Node3D
var _working := false
## Models que es van carregant en un altre fil: guardats, no es tornen a llegir del disc.
var _held: Array[Resource] = []
## El que queda de l'escena que s'acaba de deixar: s'esborra a poc a poc.
var _leaving: Array[Node] = []
## El que encara ha d'entrar a l'escena on s'acaba d'arribar.
var _entering: Array[Node] = []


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
		await FeinaAPart.tic(get_tree())
		if FeinaAPart.tancant:
			return
		if _id != id:
			return
	# Si te n'has allunyat i hi has tornat de seguida, el primer muntatge ja l'ha deixat a punt.
	if _done:
		return
	_working = true
	await _munta_sencer(id)
	_working = false


func _munta_sencer(id: String) -> void:
	var path: String = REGISTRY.by_id(id).scene
	var paths := [path]
	for asset: String in _pieces(id):
		var file := ReservaAssets.path_for(asset) if asset.begins_with("RV_") else CityKit.path_for(asset)
		if file != "" and not ResourceLoader.has_cached(file):
			paths.append(file)
	var packed: PackedScene
	var held: Array[Resource] = []
	for p: String in paths:
		var res := await FeinaAPart.llegeix(get_tree(), p)
		if _id != id or FeinaAPart.tancant:
			return
		if res != null:
			held.append(res)
		if p == path:
			packed = res as PackedScene
	if packed == null or _id != id:
		return
	_held.assign(held)
	await _sons(id)
	await _materials(held)
	if FeinaAPart.tancant:
		return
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
	_building = building
	_view.add_child(building)
	while not bool(building.get("muntat")):
		await FeinaAPart.tic(get_tree())
		if FeinaAPart.tancant:
			return
	_building = null
	if _id == id and _world == building:
		_done = true
	else:
		_buida(building)


## Els sons del lloc, llegits abans d'arribar-hi: carregar-los en creuar costava 40 ms.
func _sons(id: String) -> void:
	for spec: Array in (REGISTRY.by_id(id).soundscape as Dictionary).get("loops", []):
		AmbienceSoundLibrary.positional_loop_stream(StringName(spec[0]))
		await FeinaAPart.tic(get_tree())
		if FeinaAPart.tancant:
			return


## Materials dels models, d'un en un: la primera peça que en fes servir uns quants de nous carregaria
## totes les textures al mateix fotograma.
func _materials(models: Array[Resource]) -> void:
	var seen := {}
	for model in models:
		if not model is PackedScene:
			continue
		var state := (model as PackedScene).get_state()
		for n in state.get_node_count():
			for k in state.get_node_property_count(n):
				var mesh := state.get_node_property_value(n, k) as Mesh if state.get_node_property_name(n, k) == &"mesh" else null
				for s in mesh.get_surface_count() if mesh != null else 0:
					var mat := mesh.surface_get_material(s)
					if mat == null or mat.resource_name == "" or seen.has(mat.resource_name):
						continue
					seen[mat.resource_name] = true
					var start := Time.get_ticks_usec()
					if model.resource_path.begins_with(ReservaAssets.ROOT):
						ReservaMaterialLibrary.get_material(mat.resource_name)
					else:
						CityMaterialLibrary.get_material(mat.resource_name)
					if Time.get_ticks_usec() - start > MATERIAL_USEC:
						await FeinaAPart.tic(get_tree())
						if FeinaAPart.tancant:
							return


## Escena del lloc sense el jugador ni el HUD: hi aniran els d'ara, i crear-ne uns de nous només per
## llençar-los costava 80 ms. Surt de `maqueta_lloc.tscn` amb els valors que hi canvia l'escena del lloc.
func _shell(packed: PackedScene) -> Node3D:
	var state := packed.get_state()
	if state.get_node_instance(0) == null:
		return _shell_sencer(state)
	var scene := (load(LLOC) as PackedScene).instantiate() as Node3D
	for n in state.get_node_count():
		var path := state.get_node_path(n)
		var node := scene.get_node_or_null(path)
		if node == null:
			node = ClassDB.instantiate(state.get_node_type(n))
			node.name = state.get_node_name(n)
			scene.get_node(state.get_node_path(n, true)).add_child(node)
		for k in state.get_node_property_count(n):
			node.set(state.get_node_property_name(n, k), state.get_node_property_value(n, k))
	scene.name = state.get_node_name(0)
	return scene


## El mateix per a una escena que no surt de cap altra, com les de Ciudad Caos.
func _shell_sencer(state: SceneState) -> Node3D:
	var scene: Node3D
	for n in state.get_node_count():
		if String(state.get_node_name(n)) in CARRIED:
			continue
		var inner := state.get_node_instance(n)
		var node: Node = inner.instantiate() if inner != null else ClassDB.instantiate(state.get_node_type(n))
		node.name = state.get_node_name(n)
		for k in state.get_node_property_count(n):
			# L'arrel que queda és la d'ara: aquesta només porta els fills.
			if n > 0 or state.get_node_property_name(n, k) != &"script":
				node.set(state.get_node_property_name(n, k), state.get_node_property_value(n, k))
		if scene == null:
			scene = node as Node3D
		else:
			scene.get_node(state.get_node_path(n, true)).add_child(node)
	return scene


func _pieces(id: String) -> Dictionary:
	var names := {}
	var data := UNIO.table(id)
	for key: String in ["PECES", "TIRES", "RODES"]:
		for row: Array in data.get(key, []):
			names[row[0]] = true
	# La runa i la brossa del desgast es reparteixen al final: han d'estar llegides com la resta.
	if DESGAST.CIUTATS.has(id):
		for row: Array in DESGAST.PECES:
			names[row[0]] = true
	if UNIO.CAOS.PASSOS.has(id):
		for nom: String in FERIDA.LEFTOVERS:
			names[nom] = true
	return names


## Travessa la porta. `link` és la unió vista des de l'escena d'ara. L'arrel, el jugador i el HUD no es
## mouen de l'arbre (només el HUD ja costava 70 ms): canvia el que hi penja, el nom i la ruta de l'escena.
func creua(link: Dictionary, player: Node3D) -> void:
	var start := Time.get_ticks_usec()
	var root := get_tree().current_scene as Node3D
	var old_path := root.scene_file_path
	var old_id: String = REGISTRY.by_scene(old_path).id
	var back: Transform3D = (link["transform"] as Transform3D).affine_inverse()
	var target := back * player.global_transform
	var speed: Vector3 = back.basis * (player.get("velocity") as Vector3)
	var leaving: Array[Node] = []
	for node in root.get_children():
		if not String(node.name) in CARRIED:
			node.owner = null
			root.remove_child(node)
			leaving.append(node)
	root.name = _scene.name
	root.scene_file_path = REGISTRY.by_id(_id).scene
	if _world.get_parent() != null:
		_world.get_parent().remove_child(_world)
	root.add_child(_world)
	var later: Array[Node] = []
	for node in _scene.get_children():
		node.owner = null
		_scene.remove_child(node)
		if String(node.name) in AT_ONCE:
			root.add_child(node)
		else:
			later.append(node)
	_scene.free()
	GameState.set_pending_arrival(link["arrival"])
	root.call("arriba_caminant")
	player.global_transform = target
	player.set("velocity", speed)
	if player.has_method("reset_physics_interpolation"):
		player.reset_physics_interpolation()
	DayNight.scene_swapped()
	FactionAlert.reset()
	NpcPanic.reset()
	GameSettings.scene_swapped()
	durada_ms = (Time.get_ticks_usec() - start) / 1000.0
	_afegeix(root, later)
	_guarda(leaving, old_id, old_path)
	LoadingScreen.scene_loaded.emit()
	var hud := root.get_node_or_null("HUD")
	if hud != null and hud.has_method("announce_zone"):
		hud.call("announce_zone")
	var save := get_node_or_null("/root/SaveGame")
	if save != null and save.has_method("request_autosave") and not bool(save.call("is_loading")):
		save.call("request_autosave", AUTOSAVE_DELAY)


func _afegeix(root: Node3D, nodes: Array[Node]) -> void:
	var path := root.scene_file_path
	_entering = nodes
	while not nodes.is_empty():
		for i in ADD_EVERY:
			await FeinaAPart.tic(get_tree())
			if FeinaAPart.tancant: return
		# Ja s'ha tornat enrere, o s'ha canviat d'escena: el que no hi ha entrat ja no cal.
		if not is_instance_valid(root) or root.scene_file_path != path or not root.is_inside_tree():
			for node in nodes:
				node.free()
			nodes.clear()
			return
		var node: Node = nodes.pop_front()
		if node.get("a_poc_a_poc") != null:
			node.set("a_poc_a_poc", true)
		root.add_child(node)


## El món que s'ha deixat queda a punt per tornar-hi; la resta de l'escena vella s'allibera.
func _guarda(leaving: Array[Node], id: String, path: String) -> void:
	if _view != null:
		_view.queue_free()
		_view = null
	_scene = null
	_id = id
	_near = 0.0
	_seen = Engine.get_physics_frames()
	_done = false
	_world = null
	for node in leaving:
		if node.name == &"World":
			_world = node as Node3D
	var world := _world
	_leaving = leaving
	await FeinaAPart.tic(get_tree())
	if FeinaAPart.tancant:
		return
	await FeinaAPart.tic(get_tree())
	if FeinaAPart.tancant:
		return
	for node in leaving:
		if node != world:
			node.free()
			await FeinaAPart.tic(get_tree())
			if FeinaAPart.tancant:
				return
	_leaving = []
	# Un món ja alliberat compta com a igual que `null`: cal mirar primer si encara hi és.
	if not is_instance_valid(world) or _world != world:
		return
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
	if is_instance_valid(_world) and _world != _building:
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
			await FeinaAPart.tic(get_tree())
			if FeinaAPart.tancant:
				return
	if is_instance_valid(world):
		world.free()
	if view is SubViewport and is_instance_valid(view):
		view.queue_free()


func _exit_tree() -> void:
	for node: Variant in _entering:
		if is_instance_valid(node) and not (node as Node).is_inside_tree():
			node.free()
	for node: Variant in _leaving:
		if is_instance_valid(node) and node != _world:
			node.free()
	if is_instance_valid(_scene) and not _scene.is_inside_tree():
		_scene.free()
	# Un món a mig muntar penja de `_view` i s'esborra amb ella, quan la seva feina ja ha plegat.
	if is_instance_valid(_world) and _world.get_parent() == null:
		_world.free()
