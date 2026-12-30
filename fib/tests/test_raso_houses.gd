@tool
extends McpTestSuite
## Cases, portes i fàbriques noves d'El Raso.

const ROOT := "res://assets/models/raso_brutalist/"
const DOOR_STYLES := {
	"PortaCasa": &"raso_panelled", "PortaAjuntament": &"raso_tall", "PortaEsglesia": &"raso_church",
	"PortaHospitalGeneral": &"raso_clinic", "PortaMotelPlantaBaixa": &"raso_tall",
	"PortaMotelPlantaAlta": &"raso_panelled", "PortaFabrica1": &"raso_steel",
	"PortaFabrica2": &"raso_steel", "PortaFabrica3": &"raso_steel",
}


func _model_mesh(asset: String) -> Mesh:
	var inst := RasoAssets.make(asset)
	assert_true(inst != null, "Falta el model %s" % asset)
	if inst == null:
		return null
	var mi := inst.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var mesh := mi.mesh
	inst.free()
	return mesh


func test_houses_have_varied_shapes_and_no_twin_neighbours() -> void:
	var kinds := {}
	for i in range(RasoHouses.PLOTS.size()):
		var plot: Array = RasoHouses.PLOTS[i]
		kinds[plot[2]] = true
		for j in range(i):
			var other: Array = RasoHouses.PLOTS[j]
			if (plot[0] as Vector3).distance_to(other[0]) < 13.0:
				assert_true(plot[2] != other[2], "Dues cases veïnes iguals a %s" % plot[0])
	assert_eq(kinds.size(), RasoHouses.LAYOUTS.size(), "S'han de fer servir tots els tipus de casa")


func test_house_collisions_match_models_and_leave_the_door_free() -> void:
	for kind in RasoHouses.LAYOUTS:
		for mirrored in [false, true]:
			var mesh := _model_mesh(RasoHouses.asset_for(kind, mirrored))
			if mesh == null:
				continue
			var tris := 0
			for s in range(mesh.get_surface_count()):
				tris += mesh.surface_get_array_index_len(s) / 3
			assert_true(tris <= 15000, "%s té massa triangles (%d)" % [kind, tris])
			assert_true(mesh.get_surface_count() <= 18, "%s té massa superfícies" % kind)
			var bounds := mesh.get_aabb().grow(0.02)
			var niche := AABB(Vector3(-0.75, 0.05, 4.65), Vector3(1.5, 2.35, 1.6))
			for box in RasoHouses.collision_boxes(kind, mirrored):
				var aabb := AABB(box[0] - box[1] * 0.5, box[1])
				assert_true(bounds.encloses(aabb), "%s: col·lisió fora del model %s" % [kind, aabb])
				assert_false(aabb.intersects(niche), "%s: una col·lisió tapa la porta" % kind)


func test_lit_windows_sit_between_glass_and_wall_face() -> void:
	for kind in RasoHouses.LAYOUTS:
		for mirrored in [false, true]:
			var spec := RasoHouses.daily_layout(kind, mirrored)
			if (spec["windows"] as Array).is_empty():
				continue
			var mesh := _model_mesh(RasoHouses.asset_for(kind, mirrored))
			var glass := PackedVector3Array()
			for s in range(mesh.get_surface_count()):
				if String(mesh.surface_get_material(s).resource_name) == "MAT_GlassWindow":
					glass = mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			for w in spec["windows"]:
				var front := -INF
				for v in glass:
					if absf(v.x - float(w[0])) < float(w[2]) * 0.52 and absf(v.y - float(w[1])) < float(w[3]) * 0.52 \
							and absf(v.z - float(w[4])) < 0.1:
						front = maxf(front, v.z)
				assert_true(front > -INF, "%s: no hi ha vidre a la finestra %s" % [kind, w])
				assert_true(float(w[4]) > front + 0.002 and float(w[4]) < front + 0.04,
					"%s: la llum ha de tocar el vidre (%.3f, vidre %.3f)" % [kind, w[4], front])


func test_exterior_doors_use_worn_models_and_are_reachable() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var packed := load("res://scenes/raso.tscn") as PackedScene
	if tree == null or not tree.root.is_inside_tree() or packed == null:
		skip("No hi ha SceneTree disponible")
		return
	var scene := packed.instantiate()
	tree.root.add_child(scene)
	track(scene)
	var solids: Array = []
	for node in scene.find_children("*", "CollisionShape3D", true, false):
		var shape := node as CollisionShape3D
		if shape.shape is BoxShape3D and not shape.disabled and shape.get_parent() is StaticBody3D:
			solids.append(shape)
	for pattern in DOOR_STYLES:
		var doors := scene.find_children(pattern + "*", "Node3D", true, false)
		assert_gt(doors.size(), 0, "Falta la porta %s" % pattern)
		for raw in doors:
			var door := raw as Node3D
			if not door is Door:
				continue
			assert_eq(door.get("door_style"), DOOR_STYLES[pattern], "%s: model de porta" % door.name)
			assert_gt(door.find_children("*", "MeshInstance3D", true, false).size(), 0,
				"%s ha de tenir model" % door.name)
			# Just davant de la fulla, a l'altura dels ulls, no hi pot haver cap paret.
			var probe := door.global_transform * Vector3(0.0, 0.2, 0.0)
			var out := door.global_basis.z.normalized()
			for sign_z in ([1.0] if not String(door.name).begins_with("PortaMotel") else [-1.0]):
				for step in [0.25, 0.6]:
					var p: Vector3 = probe + out * sign_z * step
					for solid in solids:
						if door.is_ancestor_of(solid):
							continue
						var local: Vector3 = (solid as CollisionShape3D).global_transform.affine_inverse() * p
						var half: Vector3 = ((solid as CollisionShape3D).shape as BoxShape3D).size * 0.5
						assert_false(absf(local.x) < half.x and absf(local.y) < half.y and absf(local.z) < half.z,
							"%s: %s tapa la porta" % [door.name, solid.get_path()])


func test_factories_are_different_and_have_the_door_portal_on_the_door_side() -> void:
	var sizes := {}
	for asset in ["factory_cannery", "factory_foundry", "factory_mill"]:
		var mesh := _model_mesh(asset)
		sizes[snappedf(mesh.get_aabb().size.y, 0.1)] = true
		var lamp := Vector3.INF
		for s in range(mesh.get_surface_count()):
			if String(mesh.surface_get_material(s).resource_name) == "MAT_LampWarm":
				lamp = (mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array)[0]
		# El model es gira 180°: el portal modelat a +X queda a FACTORY_DOOR_X.
		var world = load("res://scripts/raso_world.gd")
		assert_true(absf(-lamp.x - float(world.FACTORY_DOOR_X)) < 0.3,
			"%s: el llum del portal no és sobre la porta (%.2f)" % [asset, -lamp.x])
	assert_eq(sizes.size(), 3, "Cada fàbrica ha de tenir la seva silueta")


func test_new_models_have_no_coplanar_faces() -> void:
	for asset in ["RB_DoorPanelled", "RB_DoorPlank", "RB_DoorTall", "RB_DoorChurch", "RB_DoorClinic",
			"RB_DoorSteel", "RB_DoorBoards", "RB_FactoryStack", "RB_CasaParra", "RB_CasaRuinaBaixa"]:
		var inst := RasoAssets.make(asset)
		var conflicts: Array = ZfightGuard.find_conflicts(inst, {"max_conflicts": 5})
		assert_eq(conflicts.size(), 0, "%s té cares coplanars: %s" % [asset, conflicts])
		inst.free()
