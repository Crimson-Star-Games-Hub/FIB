@tool
extends McpTestSuite
## Proves dels contenidors saquejables: cadàvers bloquejats durant la
## introducció, catàleg de props de Blender que generen `LootContainer`
## invisibles i models nous fets a Blender (armaris, papereres i bosses).


class FakeHud extends Node:
	var open_calls := 0

	func open_loot(_source: Object) -> bool:
		open_calls += 1
		return true

	func open_loot_group(_sources: Array) -> bool:
		open_calls += 1
		return true

	func open_quick_loot(_source: Object) -> bool:
		open_calls += 1
		return true

	func open_quick_loot_group(_sources: Array) -> bool:
		open_calls += 1
		return true


func suite_name() -> String:
	return "loot_props"


func setup() -> void:
	GameState.inventory.clear(true)
	GameState.looted_items.clear()
	GameState.clear_modals()


func teardown() -> void:
	GameState.inventory.clear(true)
	GameState.looted_items.clear()
	GameState.clear_modals()


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _collect_meshes(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_meshes(child, out)


func _aabb(node: Node3D) -> AABB:
	var boxes: Array[AABB] = []
	MansionAssets._collect_aabbs(node, Transform3D.IDENTITY, boxes)
	if boxes.is_empty():
		return AABB()
	var out := boxes[0]
	for i in range(1, boxes.size()):
		out = out.merge(boxes[i])
	return out


# --- Introducció -------------------------------------------------------------

func test_intro_blocks_corpse_looting() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var old_intro := GameState.first_mission
	GameState.first_mission = true
	var fake_hud := FakeHud.new()
	fake_hud.add_to_group("hud")
	tree.root.add_child(fake_hud)
	var player := Node3D.new()
	player.add_to_group("player")
	tree.root.add_child(player)
	var corpse := CorpseLoot.new()
	corpse.configure("Convidat de prova", [{"id": &"cargols", "count": 2}])
	tree.root.add_child(corpse)
	corpse._on_body_entered(player)
	assert_false(corpse.can_loot(), "Durant la introducció no es pot escorcollar un cadàver")
	assert_false(corpse._prompt.visible,
		"El prompt d'escorcollar no s'ha de veure durant la introducció")
	corpse._try_open()
	assert_eq(fake_hud.open_calls, 0,
		"El cadàver no ha d'obrir cap pantalla de botí durant la introducció")
	assert_false(corpse.is_opened(), "El cadàver queda intacte durant la introducció")
	assert_eq(corpse.loot_entries().size(), 1, "El botí del cadàver es conserva")
	# Fora de la introducció el cadàver torna a ser saquejable.
	GameState.first_mission = false
	corpse._on_body_entered(player)
	assert_true(corpse.can_loot(), "Fora de la introducció el cadàver és saquejable")
	assert_true(corpse._prompt.visible, "El prompt torna a aparèixer fora de la introducció")
	corpse._try_open()
	assert_eq(fake_hud.open_calls, 1, "Fora de la introducció s'obre el botí del cadàver")
	assert_true(corpse.is_opened(), "El cadàver s'obre en saquejar-lo")
	GameState.first_mission = old_intro
	tree.root.remove_child(corpse)
	corpse.free()
	tree.root.remove_child(player)
	player.free()
	tree.root.remove_child(fake_hud)
	fake_hud.free()


# --- Prompt amb l'avís [ BUIT ] ---------------------------------------------

func test_prompt_announces_empty_container_before_opening() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var old_intro := GameState.first_mission
	GameState.first_mission = false
	var player := Node3D.new()
	player.add_to_group("player")
	tree.root.add_child(player)
	track(player)

	var empty := LootContainer.new()
	empty.kind = LootContainer.Kind.PAPERERA
	empty.hide_visual = true
	empty.persist_state = false
	empty.empty_chance = 1.0
	tree.root.add_child(empty)
	track(empty)
	empty._on_body_entered(player)
	assert_true(empty.has_rolled(), "El botí es tira en apropar-se per conèixer l'estat")
	assert_true(empty.is_empty(), "Amb empty_chance 1.0 el contenidor és buit")
	assert_true(empty._prompt.visible, "El prompt del contenidor buit s'ha de veure")
	assert_eq(empty._prompt.text, "Furgar [E] [ BUIT ]",
		"El prompt ha d'avisar [ BUIT ] abans d'obrir-lo")
	empty._on_body_exited(player)
	assert_false(empty._prompt.visible, "En allunyar-se el prompt s'amaga")

	var full := LootContainer.new()
	full.kind = LootContainer.Kind.CAIXA
	full.hide_visual = true
	full.persist_state = false
	full.empty_chance = 0.0
	full.loot_table = [&"cargols"]
	full.min_items = 1
	full.max_items = 1
	full.count_min = 1
	full.count_max = 1
	tree.root.add_child(full)
	track(full)
	full._on_body_entered(player)
	assert_false(full.is_empty(), "El contenidor amb botí no pot constar com a buit")
	assert_eq(full._prompt.text, "Obrir [E]", "Amb botí el prompt no porta l'avís [ BUIT ]")
	assert_false(full._prompt.text.contains("[ BUIT ]"),
		"El prompt amb botí no ha de contenir [ BUIT ]")
	full.loot_take_at(0, 99)
	assert_true(full.is_empty(), "En buidar-lo queda buit")
	assert_true(full._prompt.text.contains("[ BUIT ]"),
		"El prompt s'actualitza a [ BUIT ] en buidar-lo")
	full.loot_put({"id": &"cargols", "count": 1})
	assert_false(full.is_empty(), "En deixar-hi una cosa deixa de ser buit")
	assert_false(full._prompt.text.contains("[ BUIT ]"),
		"El prompt treu l'avís [ BUIT ] quan hi torna a haver botí")

	var corpse := CorpseLoot.new()
	corpse.configure("Vianant buit de prova", [])
	tree.root.add_child(corpse)
	track(corpse)
	corpse._on_body_entered(player)
	assert_true(corpse.has_rolled(), "Un cadàver configurat buit no ha de tornar a tirar botí")
	assert_true(corpse.is_empty(), "El cadàver sense botí ha de quedar buit")
	assert_eq(corpse._prompt.text, "Escorcollar [E] [ BUIT ]",
		"El prompt del cadàver buit també ha d'avisar [ BUIT ]")

	tree.root.remove_child(empty)
	empty.free()
	tree.root.remove_child(full)
	full.free()
	tree.root.remove_child(corpse)
	corpse.free()
	tree.root.remove_child(player)
	player.free()
	GameState.first_mission = old_intro


# --- Catàleg de props de Blender ---------------------------------------------

func test_catalog_profiles_point_to_kit_assets() -> void:
	var kits := {
		&"mansion": MansionAssets.MODELS,
		&"hospital": MansionAssets.HOSPITAL_MODELS,
		&"ajuntament": MansionAssets.AJUNTAMENT_MODELS,
		&"casa": MansionAssets.CASA_MODELS,
		&"raso": RasoAssets.MODELS,
		&"bunker": BrutalistAssets.BUNKER_MODELS,
		&"clavegueram": BrutalistAssets.CLAVEGUERAM_MODELS,
		&"factories": FactoryAssets.MODELS,
		&"catacumbes": CatacumbesAssets.MODELS,
		&"church": MansionAssets.CHURCH_MODELS,
	}
	var required := {
		&"mansion": [&"console", &"display", &"pantry", &"fridge", &"safe",
			&"nightstand", &"wardrobe", &"counter"],
		&"hospital": [&"cabinet", &"file_cabinet", &"inst_cabinet", &"locker",
			&"shelf", &"crate", &"bin"],
		&"ajuntament": [&"bookshelf", &"file_cabinet", &"sideboard", &"safe",
			&"display_case", &"bin"],
		&"casa": [&"wardrobe", &"shelf", &"sideboard", &"fridge", &"kitchen_base",
			&"wall_cabinet", &"nightstand", &"crate"],
		&"raso": [&"dumpster", &"crate", &"container", &"trash_bin", &"trash_bag",
			&"motel_wardrobe", &"nightstand"],
		&"bunker": [&"locker", &"storage_rack", &"supply_crate", &"ammo_crate",
			&"weapon_rack"],
		&"clavegueram": [&"crate", &"control_cabinet"],
		&"factories": [&"locker_row", &"cold_shelf", &"pallet_crates",
			&"crate_open_cans", &"crate_open_parts", &"fish_crate"],
		&"catacumbes": [&"sarcophagus", &"sarcophagus_worn", &"reliquary_box"],
		&"church": [&"confessional", &"tabernacle", &"sacristy_cabinet"],
	}
	for raw_kit in kits.keys():
		var kit := StringName(String(raw_kit))
		var models: Dictionary = kits[raw_kit]
		for raw_asset in LootPropCatalog.profile_assets(kit):
			var asset := StringName(String(raw_asset))
			assert_true(models.has(asset),
				"El perfil %s/%s ha de correspondre a un model del kit" % [kit, asset])
			var profile := LootPropCatalog.profile_for(kit, asset)
			assert_true(profile.has("kind") and profile.has("pool") and profile.has("empty"),
				"Perfil incomplet a %s/%s" % [kit, asset])
			var empty := float(profile.get("empty", -1.0))
			assert_true(empty >= 0.0 and empty <= 1.0,
				"Empty chance vàlida a %s/%s" % [kit, asset])
			assert_gt(LootPropCatalog.pool_for(String(profile.get("pool", "loot"))).size(), 0,
				"La pool de %s/%s no pot ser buida" % [kit, asset])
		for raw_asset in required[raw_kit]:
			var asset := StringName(String(raw_asset))
			assert_false(LootPropCatalog.profile_for(kit, asset).is_empty(),
				"Falta el perfil saquejable per a %s/%s" % [kit, asset])


func test_attach_adds_hidden_loot_bound_to_prop_and_configure_reuses_it() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var root := Node3D.new()
	tree.root.add_child(root)
	var shelf := MansionAssets.spawn_ajuntament(root, "bookshelf", Vector3(3.0, 0.0, 2.0), 90.0, 1.0, false)
	assert_true(shelf != null, "El prestatge s'ha d'instanciar")
	var loots: Array = []
	for child in shelf.get_children():
		if child is LootContainer:
			loots.append(child)
	assert_eq(loots.size(), 1, "El prop de Blender ha de rebre un sol LootContainer automàtic")
	var loot := loots[0] as LootContainer
	assert_true(loot.has_meta(&"auto_loot"), "El contenidor automàtic ha d'estar marcat")
	assert_true(loot.hide_visual, "La malla del contenidor ha de ser la del prop de Blender")
	assert_eq(loot.kind, LootContainer.Kind.LLIBRERIA)
	assert_true(loot.has_custom_aabb, "La detecció ha d'usar l'AABB real del prop")
	assert_contains(String(loot.persistent_id), "container_",
		"El contenidor automàtic ha de tenir un id persistent únic")
	# Tornar a adjuntar-lo no ha de duplicar res.
	var again := LootPropCatalog.attach(shelf, &"ajuntament", &"bookshelf")
	assert_true(again == loot or again == null, "Adjuntar dues vegades no duplica el botí")
	var count := 0
	for child in shelf.get_children():
		if child is LootContainer:
			count += 1
	assert_eq(count, 1, "Hi ha d'haver un sol LootContainer al prop")
	# Configurar un botí especial reutilitza el mateix node.
	var configured := LootPropCatalog.configure_for_prop(shelf, root,
		LootContainer.Kind.CAIXA, Vector3.ZERO, 0.0, [],
		[{"id": &"cargols", "count": 2}], 0.0, 1, 2, 1, 2, &"prova_caixa_auto")
	assert_eq(configured, loot, "La configuració especial no ha de crear un altre node")
	assert_eq(configured.kind, LootContainer.Kind.CAIXA)
	assert_eq(configured.persistent_id, &"prova_caixa_auto")
	assert_eq(configured.loot_entries().size(), 1, "Les entrades inicials s'apliquen")
	count = 0
	for child in shelf.get_children():
		if child is LootContainer:
			count += 1
	assert_eq(count, 1, "Després de configurar-lo continua havent-hi un sol contenidor")
	tree.root.remove_child(root)
	root.free()


func test_fallback_visual_is_a_blender_model_not_procedural() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var c := LootContainer.new()
	c.kind = LootContainer.Kind.CAIXA
	c.hide_visual = false
	c.empty_chance = 1.0
	tree.root.add_child(c)
	track(c)
	assert_true(c._fallback_root != null, "Un contenidor sense malla externa ha de carregar un GLB")
	if c._fallback_root != null:
		assert_false(c._fallback_root is MeshInstance3D,
			"La malla de reserva ha de ser un model de Blender, no una caixa procedural")
	tree.root.remove_child(c)
	c.queue_free()


func test_hospital_auto_loot_uses_hospital_pool_and_rare_kit() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var root := Node3D.new()
	tree.root.add_child(root)
	var cabinet := MansionAssets.spawn_hospital(
		root, "cabinet", Vector3(0.0, 0.0, 0.0), 0.0, 1.0, false)
	assert_true(cabinet != null, "L'armari de l'hospital s'ha d'instanciar")
	var loot: LootContainer = null
	if cabinet != null:
		for child in cabinet.get_children():
			if child is LootContainer:
				loot = child as LootContainer
				break
	assert_true(loot != null, "L'armari ha de rebre un LootContainer automàtic")
	if loot != null:
		assert_eq(loot.loot_table, ItemDB.hospital_loot_pool(),
			"El botí de l'armari ha de ser el de l'hospital")
		assert_true(loot.rare_replacements.has(&"banda_medicinal"),
			"El botí ha de portar la substitució rara de banda per kit")
	tree.root.remove_child(root)
	root.free()


# --- Models nous de Blender i retirada dels visuals procedurals -------------

func test_new_blender_container_models_exist() -> void:
	var checks := [
		[MansionAssets.path_for("wardrobe"), Vector3(1.27, 2.03, 0.77), 0.25],
		[MansionAssets.hospital_path_for("bin"), Vector3(0.59, 0.70, 0.59), 0.12],
		[RasoAssets.path_for("motel_wardrobe"), Vector3(1.20, 1.92, 0.67), 0.25],
		[RasoAssets.path_for("trash_bin"), Vector3(0.70, 0.94, 0.68), 0.15],
		[RasoAssets.path_for("trash_bag"), Vector3(1.05, 0.76, 0.70), 0.20],
		[MansionAssets.church_path_for("sacristy_cabinet"), Vector3(2.50, 2.28, 0.70), 0.25],
	]
	for entry in checks:
		var path := String(entry[0])
		assert_true(ResourceLoader.exists(path), "Falta el GLB de Blender %s" % path)
		var ps := load(path) as PackedScene
		assert_true(ps != null, "No es pot carregar %s" % path)
		if ps == null:
			continue
		var inst := ps.instantiate() as Node3D
		var meshes: Array[MeshInstance3D] = []
		_collect_meshes(inst, meshes)
		assert_gt(meshes.size(), 0, "%s ha de tenir malla" % path)
		for mi in meshes:
			for s in range(mi.mesh.get_surface_count()):
				var mat := mi.mesh.surface_get_material(s)
				assert_true(mat != null, "%s superfície %d sense material" % [path, s])
				if mat != null:
					var mat_name := String(mat.resource_name)
					assert_true(mat_name.begins_with("MAT_"),
						"%s: material MAT_* (trobat %s)" % [path, mat_name])
					var lib_ok := RasoMaterialLibrary.get_material(mat_name) != null \
						if path.contains("raso_brutalist") \
						else HeroMaterialLibrary.get_material(mat_name) != null
					assert_true(lib_ok, "%s: material '%s' inexistent" % [path, mat_name])
				var arrays := mi.mesh.surface_get_arrays(s)
				var colors = arrays[Mesh.ARRAY_COLOR]
				assert_true(colors != null and (colors as PackedColorArray).size() > 0,
					"%s superfície %d sense color de vèrtex" % [path, s])
		var box := _aabb(inst)
		var expected: Vector3 = entry[1]
		var tol := float(entry[2])
		assert_true(absf(box.size.x - expected.x) <= tol,
			"%s ample X %.2f vs %.2f" % [path, box.size.x, expected.x])
		assert_true(absf(box.size.y - expected.y) <= tol,
			"%s alt Y %.2f vs %.2f" % [path, box.size.y, expected.y])
		assert_true(absf(box.size.z - expected.z) <= tol,
			"%s fons Z %.2f vs %.2f" % [path, box.size.z, expected.z])
		assert_true(absf(box.position.y) <= 0.04,
			"%s ha de reposar a Y=0 (min_y=%.3f)" % [path, box.position.y])
		inst.free()


func test_no_procedural_container_visuals_remain() -> void:
	var loot_text := _read_text("res://scripts/loot_container.gd")
	for removed in ["_build_wardrobe_visual", "_build_crate_visual", "_build_bin_visual",
			"_build_dumpster_visual", "_build_trunk_visual", "_build_trash_bag_visual",
			"BoxMesh.new()"]:
		assert_false(loot_text.contains(removed),
			"LootContainer no ha de construir visuals procedurals ('%s')" % removed)
	assert_contains(loot_text, "FALLBACK_VISUAL_PATHS", "Els contenidors han de fer servir GLB de Blender")
	var builder := _read_text("res://scripts/art_deco_builder.gd")
	assert_contains(builder, "MansionAssetsScript.spawn(self, \"wardrobe\"",
		"La mansió ha de col·locar l'armari de Blender en lloc del procedural")
	var hospital := _read_text("res://scripts/hospital_props.gd")
	assert_false(hospital.contains("_place_loot("), "L'hospital ja no ha de crear caixes procedurals")
	assert_contains(hospital, "_hero(\"bin\"", "Les papereres de l'hospital han de ser de Blender")
	var motel := _read_text("res://scripts/motel_room_props.gd")
	assert_contains(motel, "_hero(\"motel_wardrobe\"", "L'armari del motel ha de ser de Blender")
	assert_false(motel.contains("LootContainer.new()"), "El motel no ha de crear contenidors procedurals")
	var plaza := _read_text("res://scripts/plaza_loot_dresser.gd")
	assert_contains(plaza, "RASO_ASSETS.spawn", "La plaça ha d'usar models de Blender")
	for asset in ["trash_bin", "dumpster", "trash_bag"]:
		assert_contains(plaza, asset, "La plaça ha d'instanciar '%s' de Blender" % asset)
	assert_contains(plaza, "hide_visual = true", "El botí de la plaça ha de ser invisible")
