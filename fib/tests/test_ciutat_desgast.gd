@tool
extends McpTestSuite
## Abandonament de les ciutats: el repartiment és sempre el mateix, no tapa cap pas i no
## embruta ni Granada ni els materials de fora de la ciutat.

const Desgast := preload("res://scripts/ciutats/ciutat_desgast.gd")
const Dades := preload("res://scripts/ciutats/ciutat_desgast_dades.gd")
const Registry := preload("res://scripts/locations/location_registry.gd")
const PLACES := ["zaragoza", "m_zero", "barcelona_vella"]


func suite_name() -> String:
	return "ciutat_desgast"


func _open(id: String) -> Node3D:
	return MaquetaCheck.open_world(id, Engine.get_main_loop().root)


func test_granada_stays_clean() -> void:
	for id: String in Dades.CIUTATS:
		assert_false(id.begins_with("granada"), "Granada la manté el Tecnat")
	var world := _open("granada")
	assert_false(world.has_node("Desgast"))
	world.free()


func test_every_piece_exists() -> void:
	for spec: Array in Dades.PECES:
		var nom: String = spec[0]
		assert_true(ReservaAssets.catalog().has(nom) or CityKit.catalog().has(nom), "Falta %s" % nom)
		assert_contains(["paret", "mur", "obert", "aigua"], spec[2])


func test_scatter_is_repeatable_and_leaves_the_way_open() -> void:
	for id: String in PLACES:
		var world := _open(id)
		var items: Array[Dictionary] = Desgast.new(world, id).pla(id)
		var again: Array[Dictionary] = Desgast.new(world, id).pla(id)
		assert_gt(items.size(), 60, "%s és massa net" % id)
		assert_eq(items.size(), again.size(), id)
		assert_eq(str(items), str(again), "%s ha de sortir sempre igual" % id)
		var blocked: Array = []
		for row: Array in world.call("taula", "SORTIDES", []):
			blocked.append(Rect2(row[3] - row[6] * 0.5, row[5] - row[7] * 0.5, row[6], row[7]).grow(1.0))
		var doors: Array[Vector3] = []
		for p: Dictionary in world.get("posades"):
			if not p["fons"]:
				for door: Dictionary in CityKit.anchors(p["nom"], "door"):
					doors.append((p["node"].transform as Transform3D) * (door["position"] as Vector3))
		var arrivals: Dictionary = Registry.by_id(id).arrivals
		for item in items:
			var at: Vector3 = item["xf"].origin
			for r: Rect2 in blocked:
				assert_false(r.has_point(Vector2(at.x, at.z)), "%s: %s tapa una sortida" % [id, item["nom"]])
			for key: Variant in arrivals:
				var to: Vector3 = arrivals[key]["position"]
				assert_gt(Vector2(at.x - to.x, at.z - to.z).length(), 2.0, "%s: %s a l'arribada %s" % [id, item["nom"], key])
			for door in doors:
				if absf(door.y - at.y) < 1.5:
					assert_gt(Vector2(at.x - door.x, at.z - door.z).length(), 1.0, "%s: %s davant d'una porta" % [id, item["nom"]])
		world.free()


func test_dirty_materials_do_not_leak() -> void:
	CityMaterialLibrary.decay = 0.0
	var clean := CityMaterialLibrary.get_material("MAT_KcStuccoOchre") as ShaderMaterial
	CityMaterialLibrary.decay = 0.9
	var dirty := CityMaterialLibrary.get_material("MAT_KcStuccoOchre") as ShaderMaterial
	var kept := CityMaterialLibrary.get_material("MAT_KcCdeConcrete") as ShaderMaterial
	CityMaterialLibrary.decay = 0.0
	assert_ne(clean, dirty)
	assert_eq(clean, CityMaterialLibrary.get_material("MAT_KcStuccoOchre"))
	assert_gt(float(dirty.get_shader_parameter("decay")), float(kept.get_shader_parameter("decay")), "La Confederació cuida el que és seu")
	assert_eq(float(clean.get_shader_parameter("decay") if clean.get_shader_parameter("decay") != null else 0.0), 0.0)
	var world := _open("zaragoza")
	world.free()
	assert_eq(CityMaterialLibrary.decay, 0.0, "En acabar de muntar una ciutat, els materials tornen a ser els de sempre")
