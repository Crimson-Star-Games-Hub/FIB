extends McpTestSuite
## Proves dels **volums de Ciudad Caos 2.0** (fase 1): alçades per família, fites
## visibles i, sobretot, que cap edifici nou no tapi res d'abans. Cada districte
## es recorre a peu en una quadrícula des de les arribades fins a cada persona,
## punt de ronda i porta.

const KIT := preload("res://scripts/caos_facade_kit.gd")
const SKYLINE := preload("res://scripts/caos_skyline.gd")
const RIVER := preload("res://scripts/caos_river.gd")
const REGISTRY := preload("res://scripts/locations/location_registry.gd")

const DISTRICTS := {
	"caos_ensanche": "res://scripts/caos_ensanche_blocks.gd",
	"caos_arrabal": "res://scripts/caos_arrabal_blocks.gd",
	"caos_casco": "res://scripts/caos_casco_blocks.gd",
	"caos_estacion": "res://scripts/caos_estacion_blocks.gd",
}
const FAMILY_HEIGHT := {
	&"popular": [14.0, 40.0], &"avinguda": [15.0, 42.0], &"historic": [10.0, 24.0],
	&"deco": [14.0, 26.0], &"modern": [12.0, 22.0],
}
## Quadrícula de pas: el jugador fa 0,8 m d'ample.
const STEP := 0.5
const BODY := Vector3(0.6, 1.3, 0.6)
const BODY_Y := 1.05
## Distància màxima entre un punt i el lloc trepitjable més proper: hi ha gent
## que despatxa des de darrere d'un taulell.
const REACH := 3.0


func suite_name() -> String:
	return "caos_volums"


func setup() -> void:
	GameState.first_mission = false
	GameState.modal_open = false


func teardown() -> void:
	GameState.modal_open = false


func _specs(path: String) -> Array:
	var consts: Dictionary = (load(path) as Script).get_script_constant_map()
	return (consts["BLOCKS"] as Array) + (consts.get("SOUTH_BANK", []) as Array)


func test_buildings_have_real_heights() -> void:
	for id: String in DISTRICTS:
		var seen := {}
		for spec: Dictionary in _specs(DISTRICTS[id]):
			var name_of := "%s/%s" % [id, spec["n"]]
			assert_false(seen.has(spec["n"]), "%s és repetit" % name_of)
			seen[spec["n"]] = true
			assert_true(KIT.FAMILIES.has(spec["fam"]), "%s té una família desconeguda" % name_of)
			var h := KIT.height_of(spec)
			var span: Array = FAMILY_HEIGHT[spec["fam"]]
			assert_true(h >= float(span[0]) and h <= float(span[1]),
				"%s fa %.1f m, fora de %s" % [name_of, h, span])


func test_only_one_unfinished_building() -> void:
	var count := 0
	for id: String in DISTRICTS:
		for spec: Dictionary in _specs(DISTRICTS[id]):
			if spec.get("estat", &"habitat") == &"esquelet":
				count += 1
	assert_eq(count, 1, "Només l'obra aturada de la plaça queda en esquelet")


func test_rich_buildings_are_lower_than_popular_blocks() -> void:
	var specs := _specs(DISTRICTS["caos_ensanche"])
	var deco := 0.0
	var popular := INF
	for spec: Dictionary in specs:
		if spec["fam"] == &"deco":
			deco = maxf(deco, KIT.height_of(spec))
		elif spec["fam"] == &"popular" and String(spec["n"]).begins_with("PopularSud"):
			popular = minf(popular, KIT.height_of(spec))
	assert_true(deco > 0.0 and deco <= popular + 1.0,
		"La Colonia (%.1f m) no pot sobresortir dels blocs populars (%.1f m)" % [deco, popular])


func test_ensanche_is_walkable() -> void:
	_check_district("caos_ensanche")


func test_arrabal_is_walkable() -> void:
	_check_district("caos_arrabal")


func test_casco_is_walkable_across_the_bridge() -> void:
	_check_district("caos_casco")


func test_estacion_is_walkable() -> void:
	_check_district("caos_estacion")


func _check_district(id: String) -> void:
	var def = REGISTRY.by_id(id)
	var scene: Node = (load(SceneTransitions.scene_path(id)) as PackedScene).instantiate()
	scene.set_meta(StaticBatcher.BATCH_META, true)
	var tree := Engine.get_main_loop() as SceneTree
	tree.root.add_child(scene)
	track(scene)
	assert_true(scene.find_child("SkylineCiutat", true, false) != null, "%s no té skyline" % id)
	if id == "caos_casco":
		assert_true(scene.find_child("PuenteDeLosPeligros", true, false) != null, "Falta el pont")
	var starts := {}
	for key in def.arrivals:
		starts["arribada %s" % key] = def.arrivals[key]["position"]
	var goals := starts.duplicate()
	_collect_goals(scene, goals)
	var map: Dictionary = def.map
	var bounds: Dictionary = map["bounds"]
	var area := Rect2(float(bounds["x0"]) - 1.0, float(bounds["z0"]) - 1.0,
		float(bounds["x1"]) - float(bounds["x0"]) + 2.0, float(bounds["z1"]) - float(bounds["z0"]) + 2.0)
	# Els passadissos cap als districtes del costat surten del plànol.
	for pas: Dictionary in load("res://scripts/caos_unions.gd").PASSOS[id]:
		area = area.expand(Vector2(pas["at"].x, pas["at"].z) + Vector2(pas["cap"].x, pas["cap"].z) * 2.0)
	var space := (scene as Node3D).get_world_3d().direct_space_state if scene is Node3D \
			else tree.root.get_world_3d().direct_space_state
	var free := _free_cells(space, area)
	var origin: Vector3 = starts.values()[0]
	var reached := _flood(free, _cell(origin))
	assert_gt(reached.size(), 2000, "%s gairebé no té lloc per caminar" % id)
	for label: String in goals:
		assert_true(_is_reached(reached, goals[label]),
			"%s: no s'arriba a %s %s" % [id, label, goals[label]])


func _collect_goals(node: Node, goals: Dictionary) -> void:
	if node is Node3D and node.is_inside_tree():
		if node.is_in_group("npc") or node is NPC:
			goals["persona %s" % node.name] = (node as Node3D).global_position
			var route: Variant = node.get("patrol_route")
			if route is Array:
				for i in (route as Array).size():
					goals["ronda %s %d" % [node.name, i]] = route[i]
		elif node.get("arrival_id") != null and node.get("scene_path") != null:
			goals["porta %s" % node.name] = (node as Node3D).global_position
	for child in node.get_children():
		_collect_goals(child, goals)


static func _cell(pos: Vector3) -> Vector2i:
	return Vector2i(roundi(pos.x / STEP), roundi(pos.z / STEP))


func _free_cells(space: PhysicsDirectSpaceState3D, area: Rect2) -> Dictionary:
	var shape := BoxShape3D.new()
	shape.size = BODY
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collide_with_areas = false
	var free := {}
	for ix in range(ceili(area.position.x / STEP), floori(area.end.x / STEP) + 1):
		for iz in range(ceili(area.position.y / STEP), floori(area.end.y / STEP) + 1):
			query.transform.origin = Vector3(ix * STEP, BODY_Y, iz * STEP)
			var blocked := false
			for hit: Dictionary in space.intersect_shape(query, 6):
				# La gent es mou: només compten els obstacles fixos.
				if hit["collider"] is StaticBody3D and not hit["collider"] is AnimatableBody3D:
					blocked = true
					break
			if not blocked:
				free[Vector2i(ix, iz)] = true
	return free


func _flood(free: Dictionary, from: Vector2i) -> Dictionary:
	var reached := {}
	var queue: Array[Vector2i] = []
	for dx in range(-3, 4):
		for dz in range(-3, 4):
			var cell := from + Vector2i(dx, dz)
			if queue.is_empty() and free.has(cell):
				queue.append(cell)
				reached[cell] = true
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		for dir: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + dir
			if free.has(next) and not reached.has(next):
				reached[next] = true
				queue.append(next)
	return reached


func _is_reached(reached: Dictionary, pos: Vector3) -> bool:
	var center := _cell(pos)
	var span := ceili(REACH / STEP)
	for dx in range(-span, span + 1):
		for dz in range(-span, span + 1):
			if Vector2(dx, dz).length() * STEP <= REACH and reached.has(center + Vector2i(dx, dz)):
				return true
	return false
