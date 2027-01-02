extends SceneTree
## Comprova les places d'aparcament d'un lloc (`parking` i `parking_more` de la fitxa) amb les col·lisions de
## debò: a totes hi ha de cabre un camió militar, sobre terra pla i sense topar amb res. També mira on són els
## vehicles espatllats (`found` del catàleg). Amb un segon argument en fa una foto des de dalt, amb un camió a
## cada plaça.
##
##   Godot --headless --path . --script res://tools/parking_check.gd -- granada
##   Godot --path . --script res://tools/parking_check.gd -- granada ../temp/granada.png

const TRUCK := "RV_TruckMilitary"
const BOX := Vector3(2.6, 2.4, 7.1)
const FLAT := 0.08
const LIFT := 0.12


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	create_timer(90.0).timeout.connect(quit.bind(1))
	var args := OS.get_cmdline_user_args()
	var state := root.get_node("GameState")
	state.call("start_new_character", "Prova", &"home", {})
	state.set("first_mission", false)
	state.set("woke_up", true)
	root.get_node("DayNight").call("set_time", 12.0)
	var map: GDScript = load("res://scripts/provincial_map_data.gd")
	var trip: GDScript = load("res://scripts/travel/road_trip.gd")
	var trans: GDScript = load("res://scripts/scene_transitions.gd")
	var types: Dictionary = load("res://scripts/travel/vehicle_catalog.gd").get_script_constant_map()["TYPES"]
	# Val el lloc del mapa o directament el d'una fitxa (l'Aljafería no té fila pròpia al mapa).
	var place := String(map.location(StringName(args[0])).get("scene_id", args[0]))
	# La resta d'arguments `flag=...` s'activen abans de muntar l'escena.
	for arg in args.slice(1):
		if arg.begins_with("flag="):
			(root.get_node("DialogueManager").get("flags") as Dictionary)[arg.trim_prefix("flag=")] = true
	var scene: Node3D = load(trans.scene_path(place)).instantiate()
	root.add_child(scene)
	current_scene = scene
	root.get_node("GameSettings").set("pause_on_focus_loss", false)
	for i in 90:
		await physics_frame
	var bad := 0
	var spots: Array = trip.spots(place)
	for i in spots.size():
		bad += _check("%s, plaça %d" % [args[0], i], spots[i], BOX, [])
	for id: StringName in types:
		var found: Dictionary = types[id]["found"]
		if found["place"] == place and found.has("dialogue"):
			var wreck: Node = scene.find_child("Espatllat_%s" % id, true, false)
			var size: Array = load("res://scripts/reserva_assets.gd").catalog()[types[id]["model"]]["mida"]
			bad += _check("%s, %s" % [args[0], id], found, Vector3(size[0], size[1], size[2]), wreck.find_children("*", "CollisionObject3D", true, false))
	print("%s: %d places, %d problemes" % [args[0], spots.size(), bad])
	var photos: Array = Array(args).slice(1).filter(func(arg: String) -> bool: return not arg.begins_with("flag="))
	if not photos.is_empty():
		await _photo(scene, spots, photos[0])
	quit(0 if bad == 0 else 1)


func _check(label: String, spot: Dictionary, size: Vector3, mine: Array) -> int:
	var space := root.world_3d.direct_space_state
	var at: Vector3 = spot["position"]
	var basis := Basis(Vector3.UP, spot["yaw"])
	var skip: Array[RID] = []
	for body: CollisionObject3D in mine:
		skip.append(body.get_rid())
	var heights: Array[float] = []
	for corner: Vector3 in [Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, -1), Vector3.ZERO]:
		var p := at + basis * (corner * size * 0.47)
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.0, p + Vector3.DOWN * 1.5, 1, skip))
		heights.append(at.y - 9.0 if hit.is_empty() else hit["position"].y)
	var bad := 0
	if heights.max() - at.y > FLAT or at.y - heights.min() > FLAT:
		print("  %s: el terra és a %s i la plaça a %.2f" % [label, heights.map(func(h: float) -> String: return "%.2f" % h), at.y])
		bad = 1
	var query := PhysicsShapeQueryParameters3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(size.x, size.y - LIFT, size.z)
	query.shape = box
	query.exclude = skip
	query.transform = Transform3D(basis, Vector3(at.x, heights.max() + LIFT + box.size.y * 0.5, at.z))
	for hit in space.intersect_shape(query, 4):
		print("  %s: topa amb %s" % [label, (hit["collider"] as Node).get_path()])
		bad = 1
	return bad


func _photo(scene: Node3D, spots: Array, file: String) -> void:
	for spot: Dictionary in spots:
		load("res://scripts/reserva_assets.gd").spawn(scene, TRUCK, spot["position"], rad_to_deg(spot["yaw"]), 1.0, false)
	var middle: Vector3 = spots[0]["position"]
	var cam := Camera3D.new()
	cam.fov = 60
	root.add_child(cam)
	cam.look_at_from_position(middle + Vector3(0.0, 34.0, 16.0), middle)
	cam.make_current()
	for i in 40:
		await process_frame
	root.get_texture().get_image().save_png(file)
