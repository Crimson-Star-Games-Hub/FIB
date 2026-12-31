extends McpTestSuite
## Els plànols de Ciudad Caos contra el món de debò: els blocs i edificis del
## mapa han de coincidir amb les col·lisions, i cap carrer no pot quedar tapat.

const REGISTRY := preload("res://scripts/locations/location_registry.gd")
const MapData := preload("res://scripts/map_data.gd")
const Decor := preload("res://scripts/map_decor.gd")
const STEP := 1.0
const EYE := 1.2
## Marge entre el dibuix i la paret: pilastres, vores i cossos sortints.
const SLACK := 1.6
## Metres quadrats de paret que poden quedar fora del dibuix: mobles, cotxes,
## tendes i murets, que no són estructura.
const MIN_COVER := 0.9


func suite_name() -> String:
	return "caos_mapes"


func setup() -> void:
	GameState.first_mission = false
	GameState.modal_open = false


func test_arrabal_map() -> void:
	_check("caos_arrabal")


func test_casco_map() -> void:
	_check("caos_casco")


func test_ensanche_map() -> void:
	_check("caos_ensanche")


func test_estacion_map() -> void:
	_check("caos_estacion")


func _inside(rects: Array, x: float, z: float, grow: float) -> bool:
	for r: Dictionary in rects:
		if x >= float(r.x0) - grow and x <= float(r.x1) + grow and z >= float(r.z0) - grow and z <= float(r.z1) + grow:
			return true
	return false


func _check(id: String) -> void:
	var def = REGISTRY.by_id(id)
	var scene: Node = (load(SceneTransitions.scene_path(id)) as PackedScene).instantiate()
	scene.set_meta(StaticBatcher.BATCH_META, true)
	(Engine.get_main_loop() as SceneTree).root.add_child(scene)
	track(scene)
	var blocks := MapData.blocks_for_map(id, 0)
	assert_gt(blocks.size(), 8, "%s: el plànol ha de tenir els blocs" % id)
	var solid: Array = blocks.duplicate()
	var rooms := MapData.rooms_for_map(id, 0)
	for r: Dictionary in rooms:
		if MapData.room_kind(r) == "building":
			solid.append(r)
	var b: Dictionary = def.map["bounds"]
	# 1. Tota paret alta de l'àrea de joc és al plànol.
	var covered := 0
	var total := 0
	var missing := {}
	for shape: CollisionShape3D in scene.find_children("*", "CollisionShape3D", true, false):
		if not shape.get_parent() is StaticBody3D or not shape.shape is BoxShape3D:
			continue
		var box: AABB = shape.global_transform * AABB(-shape.shape.size * 0.5, shape.shape.size)
		if box.end.y < 6.0 or box.position.y > EYE or minf(box.size.x, box.size.z) < 3.0:
			continue
		var x := maxf(box.position.x, float(b["x0"])) + STEP * 0.5
		while x < minf(box.end.x, float(b["x1"])):
			var z := maxf(box.position.z, float(b["z0"])) + STEP * 0.5
			while z < minf(box.end.z, float(b["z1"])):
				total += 1
				if _inside(solid, x, z, SLACK):
					covered += 1
				else:
					missing[str(shape.get_parent().name)] = Vector2(x, z)
				z += STEP
			x += STEP
	assert_gt(total, 200, "%s: no s'ha mesurat res" % id)
	assert_true(float(covered) / float(total) >= MIN_COVER,
		"%s: al plànol hi falten %d de %d m² de paret: %s" % [id, total - covered, total, missing])
	# 2. Cap bloc del plànol és inventat.
	var space := (scene as Node3D).get_world_3d().direct_space_state
	for r: Dictionary in blocks:
		var x := clampf((float(r.x0) + float(r.x1)) * 0.5, float(b["x0"]) - 1.0, float(b["x1"]) + 1.0)
		var z := clampf((float(r.z0) + float(r.z1)) * 0.5, float(b["z0"]) - 1.0, float(b["z1"]) + 1.0)
		var query := PhysicsPointQueryParameters3D.new()
		query.position = Vector3(x, EYE, z)
		assert_gt(space.intersect_point(query, 4).size(), 0, "%s: al bloc %s no hi ha cap paret" % [id, r])
	# 3. Arribades i persones surten en una zona amb nom, i mai dins d'un bloc.
	var points := {}
	for key: String in def.arrivals:
		points[key] = def.arrivals[key]["position"]
	for npc in scene.find_children("*", "", true, false):
		if npc is NPC:
			points[String(npc.name)] = (npc as Node3D).global_position
	for label: String in points:
		var p: Vector3 = points[label]
		assert_true(_inside(rooms, p.x, p.z, 0.0), "%s: %s cau fora de les zones del plànol" % [id, label])
		assert_false(_inside(blocks, p.x, p.z, -0.2), "%s: %s cau dins d'un bloc del plànol" % [id, label])


## Els edificis on no s'entra es descobreixen passant-hi a frec.
func test_closed_buildings_can_be_discovered() -> void:
	var saved := GameState.discovered_rooms_for_map("caos_casco")
	GameState.reset_discovered_map_rooms()
	GameState.discover_map_room_at("caos_casco", 0, 0.0, -24.5)
	assert_true(GameState.is_map_room_discovered("caos_casco", "Catedral de Santa María"), "Davant de la porta ja es coneix")
	assert_false(GameState.is_map_room_discovered("caos_casco", "Palacio Episcopal"), "El palau encara és lluny")
	GameState.reset_discovered_map_rooms()
	for room_name: String in saved:
		GameState.mark_map_room_discovered("caos_casco", room_name)


func test_points_of_interest_have_icons() -> void:
	for id in ["caos_arrabal", "caos_casco", "caos_ensanche", "caos_estacion"]:
		var icons := 0
		for r: Dictionary in MapData.rooms_for_map(id, 0):
			var icon := String(r.get("icon", ""))
			if not icon.is_empty():
				icons += 1
				assert_true(Decor.has_poi_icon(icon), "%s: icona %s" % [id, icon])
		assert_gt(icons, 4, "%s ha de tenir icones als llocs importants" % id)
