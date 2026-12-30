@tool
extends McpTestSuite
## Proves de z-fighting de les peces generades d'El Raso: la feina de codi
## (carreteres, voreres, places, esplanada, edificis exteriors, aparcament,
## rètols, tanques, passos d'aigua i portes tapiades) no pot tenir cap cara
## coplanar entre materials diferents.
##
## Els GLB hero de Blender (cases, ajuntament, fàbriques, motel, església,
## escombraries, runa, cotxes...) i els models de porta tenen solapaments
## interns propis del model; queden pendents d'una reexportació de Blender i
## s'exclouen aquí (igual que els personatges modulars) perquè aquesta prova vigila només la geometria de codi.

const RASO_SCENE := "res://scenes/raso.tscn"
const GUARD := preload("res://scripts/zfight_guard.gd")


func suite_name() -> String:
	return "raso_zfight"


func _hide_non_code_nodes(node: Node) -> void:
	if node is Node3D:
		var n3 := node as Node3D
		var node_name := String(n3.name)
		var skip := n3.has_meta("fib_asset") or node_name.begins_with("Hero_") \
			or node_name == "PickupModel" \
			or n3 is ModularCharacter \
			or (n3.get_script() != null and (node_name.begins_with("Porta")
				or node_name == "BancFabricacio" or node_name == "TapaClavegueram"))
		if skip:
			n3.visible = false
			return
	for c in node.get_children():
		_hide_non_code_nodes(c)


func test_raso_code_geometry_has_no_coplanar_conflicts_between_materials() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var packed := load(RASO_SCENE) as PackedScene
	if packed == null:
		assert_true(false, "No es pot carregar raso.tscn")
		return
	var scene := packed.instantiate()
	tree.root.add_child(scene)
	track(scene)
	var world := scene.get_node_or_null("World")
	assert_true(world != null, "Falta el node World a raso.tscn")
	if world == null:
		return
	# Tota l'escena: els veïns pengen de `NPCSpawner`, fora de `World`.
	_hide_non_code_nodes(scene)
	var conflicts: Array = GUARD.find_conflicts(scene, {
		"ignore_same_material": true,
		# Les persones es mouen: aquí només es comprova geometria fixa.
		"exclude_names": ["HUD", "NPCSpawner"],
		"max_conflicts": 40,
	})
	var first := ""
	if not conflicts.is_empty():
		var c: Dictionary = conflicts[0]
		first = "%s <> %s a %s (pla %.3f, eix %d)" % [
			String(c["a"]), String(c["b"]), str(c["pos"]), float(c["plane"]), int(c["axis"])]
	assert_eq(conflicts.size(), 0,
		"Hi ha geometries de codi d'El Raso amb cares coplanars entre materials (%d; primer: %s)" % [
			conflicts.size(), first])


func test_townspeople_do_not_share_market_spot() -> void:
	# Dos veïns al mateix punt es dibuixen l'un dins l'altre.
	var text := FileAccess.get_file_as_string("res://scripts/raso_community.gd")
	var regex := RegEx.create_from_string(
		"MARKET_MORNING_HOURS, \"position\": Vector3\\(([^)]*)\\)")
	var seen: Dictionary = {}
	for found in regex.search_all(text):
		var spot := found.get_string(1)
		assert_false(seen.has(spot), "Dos veïns comparteixen el punt del mercat (%s)" % spot)
		seen[spot] = true
	assert_true(seen.size() >= 10, "Calen els veïns del mercat")


func test_hero_glb_assets_have_no_coplanar_conflicts_between_materials() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var paths: Array[String] = []
	for folder in ["res://assets/models/raso_brutalist/"]:
		var dir := DirAccess.open(folder)
		if dir != null:
			for f in dir.get_files():
				if f.ends_with(".glb"):
					paths.append(folder + f)
	for f in ["HE_DoorWood", "HE_DoorGrand", "HE_DoorMetal", "HE_DoorHeavy",
			"HE_ManholeHatch", "HE_CraftingBench"]:
		paths.append("res://assets/models/hero_extra/%s.glb" % f)
	assert_true(paths.size() >= 50, "Calen els GLB hero d'El Raso i les portes")
	var bad: Array[String] = []
	for path in paths:
		var packed := load(path) as PackedScene
		if packed == null:
			continue
		var model := packed.instantiate()
		tree.root.add_child(model)
		var conflicts: Array = GUARD.find_conflicts(model, {
			"ignore_same_material": true, "max_conflicts": 3,
		})
		tree.root.remove_child(model)
		model.queue_free()
		if not conflicts.is_empty():
			bad.append("%s (%d)" % [path.get_file(), conflicts.size()])
	assert_eq(bad.size(), 0,
		"Els GLB hero d'El Raso tenen cares coplanars entre materials: %s" % str(bad))


func test_raso_world_keeps_zfight_fixes() -> void:
	var world_text := FileAccess.get_file_as_string("res://scripts/raso_world.gd")
	for marker in [
		"var embed := 0.004 + thickness * 0.06",
		"MOTEL_STAIR_RAIL_INSET := 0.06",
		"Vector3(w - 0.16, b, 0.03)",
		"var clip_poly := ROAD_BUILDER.ribbon_polygon(_south_connector_path(), FACTORY_LINK_WIDTH * 0.5 + 0.06)",
		"Vector3(length + 0.12, 0.12, t + 0.12)",
		"PARKING_SIZE + Vector3(0.04, 0.013, 0.08)",
		"front_z - 0.57 - float(i) * 0.9",
		"north_len := gate_z - gate_half - z0 + 0.02",
	]:
		assert_contains(world_text, marker,
			"El món d'El Raso ha de conservar la correcció anti z-fighting '%s'" % marker)
	var details_text := FileAccess.get_file_as_string("res://scripts/raso_street_details.gd")
	for marker in ["PAVING_JOINT_CLEARANCE := 0.002",
			"WEST_LINK_SOUTH_END_X := -(ROAD_HALF_WIDTH + CURB_WIDTH + SIDEWALK_WIDTH) - PAVING_JOINT_CLEARANCE",
			"WEST_LINK_NORTH_END_X := -10.0 - PAVING_JOINT_CLEARANCE",
			"_clip_path_before_x(pts, WEST_LINK_SOUTH_END_X)",
			"_clip_path_before_x(pts, WEST_LINK_NORTH_END_X)"]:
		assert_contains(details_text, marker,
			"Els detalls de carrer han de conservar la correcció anti z-fighting '%s'" % marker)
	var prom_text := FileAccess.get_file_as_string("res://scripts/raso_promenade.gd")
	assert_contains(prom_text, "[-66.06, -36.0, -36.0, -30.0]",
		"L'ala oest del passeig ha d'entrar sota la vora de l'enllaç per no coincidir-hi")
