@tool
extends McpTestSuite
## Proves dels pickups d'objectes amb models HERO de Blender: registre de GLB,
## paletes de materials per objecte, construcció visual dels pickups i crowbar
## HERO per a la barra de ferro.

const PICKUP_PATH := "res://scripts/item_pickup.gd"
const VISUALS_PATH := "res://scripts/item_pickup_visuals.gd"
const ASSETS_PATH := "res://scripts/item_pickup_assets.gd"
const BUILDER_PATH := "res://assets/models/item_pickups_source/build_pickup_assets.py"
const Assets := preload("res://scripts/item_pickup_assets.gd")
const Visuals := preload("res://scripts/item_pickup_visuals.gd")
const HeroAssets := preload("res://scripts/hero_extra_assets.gd")

const EXPECTED_ASSETS: Array[String] = [
	"wine_bottle", "beer_bottle", "champagne_bottle", "liquor_bottle",
	"caviar_tin", "meat_plate", "chocolate_box", "empty_bottle",
	"crushed_can", "wet_paper", "contract_note", "paper_note",
	"coin_pile", "dirty_rag", "dead_battery", "broken_cup",
	"generic_parcel",
	"first_aid", "bandage", "remedy", "chalk", "ammo_box", "shells",
	"battery", "scrap_iron", "scrap_mix", "screws", "toolbox", "powder",
	"plastic", "leather", "ration", "milk", "eggs", "cheese", "vegetables",
	"radio", "sentinel_core", "crucifix",
]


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


func test_pickup_assets_are_registered_and_exist() -> void:
	assert_eq(Assets.MODELS.size(), EXPECTED_ASSETS.size(),
		"ItemPickupAssets ha de registrar tots els models de pickup")
	for key in EXPECTED_ASSETS:
		assert_true(Assets.MODELS.has(StringName(key)), "Falta l'asset de pickup '%s'" % key)
		assert_true(Assets.has_asset(key), "Falta el GLB de pickup '%s'" % key)
		var model := Assets.make(key)
		assert_true(model != null, "El model '%s' s'ha de poder instanciar" % key)
		if model == null:
			continue
		var meshes: Array = []
		_collect_meshes(model, meshes)
		assert_gt(meshes.size(), 0, "'%s' ha de tenir malles" % key)
		var names := _surface_material_names(model)
		assert_gt(names.size(), 0, "'%s' ha de tenir materials de rol" % key)
		for mat_name in names:
			assert_true(mat_name.begins_with("MAT_Pickup"),
				"'%s' ha de fer servir només materials MAT_Pickup* (té %s)" % [key, mat_name])
			assert_true(Visuals.ROLES.has(mat_name),
				"El material '%s' de '%s' ha d'estar a Visuals.ROLES" % [mat_name, key])
		var aabb := _model_aabb(model)
		assert_gt(aabb.size.length(), 0.05, "'%s' ha de tenir una mida real" % key)
		assert_true(aabb.position.y >= -0.025 and aabb.position.y <= 0.06,
			"'%s' ha de reposar a terra (base y=%.3f)" % [key, aabb.position.y])
		model.free()


func test_every_item_id_maps_to_an_asset_and_its_palette_covers_all_roles() -> void:
	var sources := _read_text(ASSETS_PATH)
	assert_contains(_read_text(BUILDER_PATH), "PICKUP ASSETS FET",
		"El guió de Blender dels pickups ha de ser el generador")
	assert_contains(sources, "PK_WineBottle", "Falta el model de l'ampolla de vi")
	var checked_items := 0
	for raw_id in Visuals.ITEM_ASSETS:
		var item_id: StringName = raw_id
		var asset := Visuals.asset_for(item_id)
		assert_true(Assets.MODELS.has(asset),
			"L'objecte '%s' apunta a un asset inexistent '%s'" % [item_id, asset])
		var palette: Dictionary = Visuals.palette_for(item_id)
		var model := Assets.make(String(asset))
		assert_true(model != null, "No s'ha pogut carregar '%s'" % asset)
		if model != null:
			for mat_name in _surface_material_names(model):
				assert_true(palette.has(mat_name),
					"La paleta de '%s' no defineix el rol '%s'" % [item_id, mat_name])
			model.free()
		checked_items += 1
	assert_gt(checked_items, 20, "Hi ha d'haver tots els objectes amb paleta pròpia")
	for extra in [&"paper_contrasenya", &"racio", &"objecte_desconegut"]:
		var palette_extra: Dictionary = Visuals.palette_for(extra)
		assert_true(palette_extra.size() >= Visuals.ROLES.size(),
			"La paleta de '%s' ha de cobrir tots els rols" % extra)
	assert_true(Assets.MODELS.has(Visuals.asset_for(&"objecte_desconegut")),
		"Els objectes desconeguts han de caure al paquet genèric")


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


func test_wine_palette_overrides_glass_transparency() -> void:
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
				if mat == null:
					continue
				if mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA \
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
