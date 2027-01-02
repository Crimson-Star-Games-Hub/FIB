@tool
extends McpTestSuite
## Proves dels objectes solts: un model propi per a cada objecte, materials de
## les biblioteques comunes, base a terra, pressupost de triangles i crowbar HERO
## per a la barra de ferro.

const PICKUP_PATH := "res://scripts/item_pickup.gd"
const VISUALS_PATH := "res://scripts/item_pickup_visuals.gd"
const BUILDER_PATHS: Array[String] = ["res://assets/models/furniture_source/furn_pickups.py",
	"res://assets/models/furniture_source/furn_pickups_gear.py", "res://assets/models/furniture_source/furn_pickups_papers.py",
	"res://assets/models/furniture_source/furn_pickups_locks.py",
	"res://assets/models/furniture_source/furn_pickups_motor.py",
	"res://assets/models/furniture_source/furn_pickups_orbital.py"]
const PRINTS_PATH := "res://assets/materials/furniture/item_prints_color.jpg"
const Assets := preload("res://scripts/item_pickup_assets.gd")
const Visuals := preload("res://scripts/item_pickup_visuals.gd")
const HeroAssets := preload("res://scripts/hero_extra_assets.gd")

## Triangles màxims d'un objecte petit que es veu de prop.
const MAX_TRIS := 21000
## Objectes amb model propi fora d'`ItemPickupVisuals` (vegeu `ItemPickup`).
const OWN_MODEL: Array[StringName] = [&"reliquiari", &"quitapenas"]


func suite_name() -> String:
	return "pickup_assets"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _collect_meshes(node: Node, out: Array) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node)
	for child in node.get_children():
		_collect_meshes(child, out)


func _model_aabb(node: Node) -> AABB:
	var boxes: Array = []
	_collect_aabbs(node, Transform3D.IDENTITY, boxes)
	if boxes.is_empty():
		return AABB()
	var out: AABB = boxes[0]
	for i in range(1, boxes.size()):
		out = out.merge(boxes[i])
	return out


func _collect_aabbs(node: Node, xf: Transform3D, out: Array) -> void:
	var cur := xf
	if node is Node3D:
		cur = xf * (node as Node3D).transform
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(cur * (node as MeshInstance3D).mesh.get_aabb())
	for child in node.get_children():
		_collect_aabbs(child, cur, out)


func _surface_material_names(node: Node) -> Array[String]:
	var names: Array[String] = []
	var meshes: Array = []
	_collect_meshes(node, meshes)
	for raw in meshes:
		var mi: MeshInstance3D = raw
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.mesh.surface_get_material(s)
			if mat != null and not String(mat.resource_name).is_empty():
				names.append(String(mat.resource_name))
	return names


func _triangles(node: Node) -> int:
	var meshes: Array = []
	_collect_meshes(node, meshes)
	var total := 0
	for raw in meshes:
		var mesh: Mesh = (raw as MeshInstance3D).mesh
		for s in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(s)
			total += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	return total


func test_every_pickup_model_exists_and_rests_on_the_ground() -> void:
	var builder := ""
	for path in BUILDER_PATHS:
		builder += _read_text(path)
	assert_true(ResourceLoader.exists(PRINTS_PATH), "Falta el full d'etiquetes i papers impresos")
	for raw_key in Assets.MODELS:
		var key := String(raw_key)
		assert_contains(builder, "\"%s\"" % Assets.MODELS[raw_key],
			"El generador ha de crear '%s'" % Assets.MODELS[raw_key])
		assert_true(Assets.has_asset(key), "Falta el GLB de pickup '%s'" % key)
		var model := Assets.make(key)
		assert_true(model != null, "El model '%s' s'ha de poder instanciar" % key)
		if model == null:
			continue
		var aabb := _model_aabb(model)
		assert_gt(aabb.size.length(), 0.05, "'%s' ha de tenir una mida real" % key)
		assert_true(aabb.position.y >= -0.025 and aabb.position.y <= 0.06,
			"'%s' ha de reposar a terra (base y=%.3f)" % [key, aabb.position.y])
		assert_true(_triangles(model) <= MAX_TRIS, "'%s' té massa triangles (%d)" % [key, _triangles(model)])
		model.free()


func test_every_pickup_surface_gets_a_library_material() -> void:
	for raw_key in Assets.MODELS:
		var parent := Node3D.new()
		var model := Assets.make(String(raw_key))
		parent.add_child(model)
		BrutalistAssets.apply_brutalist_materials(model)
		for mat_name in _surface_material_names(model):
			assert_true(mat_name.begins_with("MAT_"), "'%s' té un material sense biblioteca (%s)" % [raw_key, mat_name])
		var meshes: Array = []
		_collect_meshes(model, meshes)
		for raw in meshes:
			var mi: MeshInstance3D = raw
			for s in mi.mesh.get_surface_count():
				assert_true(mi.get_surface_override_material(s) != null,
					"A '%s' li falta el material de '%s'" % [raw_key, mi.mesh.surface_get_material(s).resource_name])
		assert_false(ZfightGuard.has_conflicts(parent), "'%s' té cares coplanars que parpellegen" % raw_key)
		parent.free()


func test_every_inventory_item_has_its_own_model() -> void:
	var used := {}
	for raw_id in Visuals.ITEM_ASSETS:
		var asset := Visuals.asset_for(raw_id)
		assert_true(Assets.MODELS.has(asset), "L'objecte '%s' apunta a un asset inexistent '%s'" % [raw_id, asset])
		used[asset] = true
	assert_gt(used.size(), 38, "Cada objecte ha de tenir la seva forma")
	for def in ItemDB.all():
		if def.category == ItemDef.Category.WEAPON or OWN_MODEL.has(def.id) or WeaponCatalog.has(def.id) or GearLibrary.is_gear(def.id):
			continue
		assert_true(Visuals.asset_for(def.id) != Visuals.FALLBACK_ASSET,
			"'%s' cau al farcell genèric: li cal un model" % def.id)
	for id in ClothingLibrary.item_ids():
		assert_eq(Visuals.asset_for(id), Visuals.CLOTHING_ASSET, "'%s' ha de ser roba plegada" % id)
	assert_eq(Visuals.asset_for(&"objecte_desconegut"), Visuals.FALLBACK_ASSET,
		"Els objectes desconeguts han de caure al paquet genèric")


func test_dropped_gear_lies_on_the_floor_with_its_own_model() -> void:
	for id: StringName in GearLibrary.ITEMS:
		var holder := Node3D.new()
		track(holder)
		var model := Visuals.build(holder, id)
		assert_true(model != null, "'%s' ha de caure amb el seu model" % id)
		if model == null:
			continue
		var box := ItemModel.bounds(model)
		assert_true(absf(box.position.y) < 0.01, "'%s' ha de tocar a terra (%.2f)" % [id, box.position.y])
		assert_true(box.size.y < 0.50, "'%s' no pot quedar dret com un maniquí (%.2f)" % [id, box.size.y])


func test_item_pickups_build_from_blender_models_not_procedural_meshes() -> void:
	var pickup_src := _read_text(PICKUP_PATH)
	for forbidden in ["BoxMesh.new", "CylinderMesh.new", "SphereMesh.new",
			"_mesh_instance", "_crumpled_paper_mesh", "_wine_bottle", "_crushed_can"]:
		assert_false(pickup_src.contains(forbidden),
			"Fora el constructor procedural '%s' de ItemPickup" % forbidden)
	var visuals_src := _read_text(VISUALS_PATH)
	for forbidden in ["BoxMesh", "CylinderMesh", "SphereMesh", "ArrayMesh"]:
		assert_false(visuals_src.contains(forbidden),
			"ItemPickupVisuals no ha de construir malles procedurals (%s)" % forbidden)
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var tested := 0
	for raw_id in Visuals.ITEM_ASSETS:
		var pickup := ItemPickup.new()
		pickup.item_id = raw_id
		tree.root.add_child(pickup)
		track(pickup)
		assert_true(pickup.get_node_or_null("PickupModel") != null,
			"El pickup '%s' ha d'instanciar un PickupModel de Blender" % raw_id)
		var meshes: Array = []
		_collect_meshes(pickup, meshes)
		assert_gt(meshes.size(), 0, "El pickup '%s' ha de tenir malla" % raw_id)
		pickup.queue_free()
		tested += 1
	assert_gt(tested, 20, "S'han de provar tots els pickups del món")


func test_wine_bottle_glass_is_transparent() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var pickup := ItemPickup.new()
	pickup.item_id = &"vi_negre"
	tree.root.add_child(pickup)
	track(pickup)
	var model := pickup.get_node_or_null("PickupModel")
	assert_true(model != null, "El vi negre ha de carregar el GLB de l'ampolla")
	if model != null:
		var meshes: Array = []
		_collect_meshes(model, meshes)
		var glass_ok := false
		for raw in meshes:
			var mi: MeshInstance3D = raw
			for s in range(mi.mesh.get_surface_count()):
				var mat := mi.get_surface_override_material(s) as StandardMaterial3D
				if mat != null and mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED \
						and mat.albedo_color.a < 0.95:
					glass_ok = true
		assert_true(glass_ok, "El vidre del vi negre ha de ser transparent")
	pickup.queue_free()


func test_iron_bar_pickup_uses_the_hero_crowbar_model() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	assert_true(HeroAssets.MODELS.has(&"iron_bar"), "La barra de ferro ha de ser un model HERO")
	var pickup := ItemPickup.new()
	pickup.item_id = &"barra_ferro"
	tree.root.add_child(pickup)
	track(pickup)
	var model := pickup.get_node_or_null("BarraFerroModel")
	assert_true(model != null, "El pickup de la barra de ferro ha de fer servir el crowbar HERO")
	assert_true(pickup.get_node_or_null("WeaponModel") == null,
		"No ha de fer servir el tub del PSX Mega Pack")
	if model != null:
		var meshes: Array = []
		_collect_meshes(model, meshes)
		assert_gt(meshes.size(), 0, "El crowbar HERO ha de tenir malles")
		var aabb := _model_aabb(model)
		assert_gt(aabb.size.y, 0.70, "El crowbar del pickup ha de ser una barra llarga")
		assert_gt(aabb.size.x, 0.15, "El crowbar del pickup ha de tenir el coll corbat")
	pickup.queue_free()
