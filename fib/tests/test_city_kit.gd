@tool
extends McpTestSuite
## Kit Ciudad i kits de ciutats i faccions: catàleg, models, materials, col·lisions i ancoratges.
##
## El parpelleig de cares coplanars es mira peça a peça a `audit_city_kit.gd`.

const MAX_TRIS := 26000
const MAX_SURFACES := 24
## Espai lliure que ha de quedar davant d'una porta (metres).
const DOOR_CLEAR_FROM := 0.75
const DOOR_CLEAR_TO := 1.35
const PERSON := Vector3(0.5, 1.5, 0.5)


func test_catalog_and_models_match() -> void:
	var catalog := CityKit.catalog()
	assert_true(catalog.size() >= 100, "El kit ha de tenir més de cent peces (%d)" % catalog.size())
	var files := {}
	for prefix: String in CityKit.KITS:
		for file in DirAccess.get_files_at(CityKit.KITS[prefix]["root"]):
			if file.ends_with(".glb"):
				files[file.get_basename()] = true
				assert_true(file.begins_with(prefix), "%s no porta el prefix del seu kit (%s)" % [file, prefix])
	for asset in catalog:
		assert_true(files.has(asset), "%s és al catàleg però no té GLB" % asset)
	for file in files:
		assert_true(catalog.has(file), "%s.glb no és al catàleg" % file)


func test_every_module_is_listed_in_the_loader() -> void:
	for kit: Dictionary in CityKit.KITS.values():
		for file in DirAccess.get_files_at(String(kit["root"]) + "catalog"):
			if file.ends_with(".json"):
				assert_true((kit["modules"] as Array).has(file.get_basename()), "Falta %s a CityKit.KITS" % file)


func test_cards_are_complete() -> void:
	for asset in CityKit.catalog():
		var spec: Dictionary = CityKit.catalog()[asset]
		assert_true(CityKit.GROUPS.has(spec["group"]), "%s: grup desconegut" % asset)
		assert_true(CityKit.STYLES.has(spec["style"]), "%s: estil desconegut" % asset)
		assert_true(String(spec["title"]).length() > 3, "%s: falta el títol" % asset)
		assert_true(int(spec["tris"]) <= MAX_TRIS, "%s té massa triangles (%d)" % [asset, spec["tris"]])


func test_models_use_known_materials_and_match_their_card() -> void:
	for asset in CityKit.catalog():
		var model := CityKit.make(asset)
		assert_true(model != null, "%s no carrega" % asset)
		if model == null:
			continue
		var surfaces := 0
		for raw in model.find_children("*", "MeshInstance3D", true, false):
			var mi := raw as MeshInstance3D
			surfaces += mi.mesh.get_surface_count()
			for s in range(mi.mesh.get_surface_count()):
				assert_true(mi.get_surface_override_material(s) != null, "%s: material sense definir %s"
					% [asset, mi.mesh.surface_get_material(s).resource_name])
		assert_true(surfaces <= MAX_SURFACES, "%s té massa superfícies (%d)" % [asset, surfaces])
		var real := MansionAssets.local_aabb(model)
		assert_true(real.size.distance_to(CityKit.bounds(asset).size) < 0.05, "%s: les mides del catàleg no quadren" % asset)
		model.free()


func test_solids_stay_inside_the_model() -> void:
	for asset in CityKit.catalog():
		var limits := CityKit.bounds(asset).grow(0.15)
		for raw in CityKit.catalog()[asset]["solids"]:
			var basis := Basis(Vector3.UP, deg_to_rad(float(raw[6])))
			var box := Transform3D(basis, Vector3(raw[0], raw[1], raw[2])) \
				* AABB(-Vector3(raw[3], raw[4], raw[5]) * 0.5, Vector3(raw[3], raw[4], raw[5]))
			if int(roundf(float(raw[6]))) % 90 == 0:
				assert_true(limits.encloses(box), "%s: una col·lisió surt del model %s" % [asset, box])
			else:
				assert_true(limits.has_point(box.get_center()), "%s: una col·lisió és fora del model" % asset)


func test_nothing_blocks_the_doors() -> void:
	for asset in CityKit.catalog():
		for door in CityKit.anchors(asset, "door"):
			var out := Basis(Vector3.UP, deg_to_rad(float(door["yaw"]))) * Vector3.BACK
			for step in [DOOR_CLEAR_FROM, DOOR_CLEAR_TO]:
				var center: Vector3 = door["position"] + out * step + Vector3.UP * (0.45 + PERSON.y * 0.5)
				var person := AABB(center - PERSON * 0.5, PERSON)
				for raw in CityKit.catalog()[asset]["solids"]:
					if int(roundf(float(raw[6]))) % 180 != 0:
						continue
					var size := Vector3(raw[3], raw[4], raw[5])
					assert_false(AABB(Vector3(raw[0], raw[1], raw[2]) - size * 0.5, size).intersects(person),
						"%s: una col·lisió tapa la porta de %s" % [asset, door["position"]])


func test_spawn_adds_one_body_and_paint_changes_the_wall() -> void:
	var parent: Node3D = track(Node3D.new())
	var house := CityKit.spawn(parent, "KC_CasaBalcones", Vector3(3, 0, 2), 90.0)
	assert_eq(house.position, Vector3(3, 0, 2))
	assert_true(house.has_meta(&"fib_asset"))
	assert_eq(house.find_children("*", "StaticBody3D", true, false).size(), 1)
	CityKit.paint(house, {"MAT_KcWall": "MAT_KcStuccoRose"})
	var painted := false
	for raw in house.find_children("*", "MeshInstance3D", true, false):
		for s in range((raw as MeshInstance3D).mesh.get_surface_count()):
			painted = painted or (raw as MeshInstance3D).get_surface_override_material(s) == CityMaterialLibrary.get_material("MAT_KcStuccoRose")
	assert_true(painted, "La paret no ha canviat de color")
