@tool
extends McpTestSuite
## Mires de les armes: taula, muntatge al banc, armari de mires, augments,
## visió especial i partida desada.

const MODS := [&"mira_punt_vermell", &"mira_telescopica", &"mira_variable", &"mira_nocturna", &"mira_termica"]
const LATE_GAME := {&"mira_variable": 75, &"mira_nocturna": 75, &"mira_termica": 80}


func suite_name() -> String:
	return "weapon_optics"


func setup() -> void:
	GameState.inventory.clear(true)
	GameState.optics.clear()
	for attr in Attribute.ALL:
		GameState.stats.set_attribute(attr, 0)
	GameState.unequip(GameState.SLOT_WEAPON)
	ItemDB.clear_dynamic_defs()


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func _with(weapon_id: StringName, mods: Array) -> ItemDef:
	return Crafting.make_modified_def(ItemDB.by_id(weapon_id), mods)


func _give(mod_id: StringName) -> void:
	var materials: Dictionary = Crafting.mod(mod_id)["materials"]
	for id in materials:
		GameState.inventory.force_add_item(ItemDB.by_id(id), int(materials[id]))


func _weapon_index() -> int:
	var stacks := GameState.inventory.stacks()
	for i in range(stacks.size()):
		if (stacks[i].def as ItemDef).is_weapon():
			return i
	return -1


func _scope() -> ScopeView:
	var camera := Camera3D.new()
	_tree().root.add_child(camera)
	track(camera)
	return ScopeView.create(camera, null)


func _raise(view: ScopeView, weapon: ItemDef) -> void:
	for i in 20:
		view.update(0.05, weapon, true)


func test_every_optic_is_complete() -> void:
	for id in MODS:
		var m := Crafting.mod(id)
		assert_eq(Crafting.slot_of(id), WeaponOptics.SLOT, "%s ha d'ocupar la ranura de mira" % id)
		assert_false(WeaponOptics.spec(id).is_empty(), "%s no és a la taula de mires" % id)
		assert_true(WeaponOptics.icon(id) != null, "%s no té icona" % id)
		var piece := WeaponOptics.make(id)
		assert_true(piece != null, "%s no té model" % id)
		if piece != null:
			piece.free()
		for weapon_id in m["weapon_ids"]:
			assert_true(WeaponOptics.MOUNTS.has(weapon_id), "%s no té lloc per a una mira" % weapon_id)


func test_special_optics_are_late_game() -> void:
	for id in LATE_GAME:
		assert_eq(int(Crafting.mod(id)["skill_required"]), int(LATE_GAME[id]))
		assert_eq(Crafting.mod(id)["skill"], Attribute.MECANICA)
	GameState.stats.set_attribute(Attribute.MECANICA, 74)
	GameState.inventory.force_add_item(ItemDB.by_id(&"dragunov_svd"), 1)
	_give(&"mira_nocturna")
	assert_false(Crafting.check_mod_at(0, &"mira_nocturna")["ok"], "Amb Mecànica 74 encara no es pot")
	GameState.stats.set_attribute(Attribute.MECANICA, 75)
	assert_true(Crafting.check_mod_at(0, &"mira_nocturna")["ok"], "Amb Mecànica 75 s'ha de poder")


func test_only_one_optic_per_weapon() -> void:
	var weapon := _with(&"m4a1", [&"mira_punt_vermell", &"silenciador"])
	var changed := Crafting.make_modified_def(weapon, [&"mira_variable"])
	assert_true(changed.mods.has(&"mira_variable") and changed.mods.has(&"silenciador"))
	assert_false(changed.mods.has(&"mira_punt_vermell"), "La mira nova ha de treure la vella")


func test_swapping_keeps_the_old_optic() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 80)
	GameState.inventory.force_add_item(ItemDB.by_id(&"dragunov_svd"), 1)
	_give(&"mira_termica")
	assert_true(Crafting.apply_mod_at(_weapon_index(), &"mira_termica")["ok"])
	assert_eq(GameState.optics.count(&"mira_termica"), 0)
	assert_true(Crafting.remove_optic_at(_weapon_index())["ok"])
	assert_eq(GameState.optics.count(&"mira_termica"), 1, "La mira treta ha d'anar a l'armari")
	var check := Crafting.check_mod_at(_weapon_index(), &"mira_termica")
	assert_true(check["ok"] and check["spare"], "Una mira de l'armari es munta sense materials")
	assert_true(Crafting.apply_mod_at(_weapon_index(), &"mira_termica")["ok"])
	assert_eq(GameState.optics.count(&"mira_termica"), 0)
	_give(&"mira_variable")
	assert_true(Crafting.apply_mod_at(_weapon_index(), &"mira_variable")["ok"])
	assert_eq(GameState.optics.count(&"mira_termica"), 1, "En substituir-la també s'ha de desar")


func test_factory_scope_cannot_be_removed() -> void:
	GameState.inventory.force_add_item(ItemDB.by_id(&"dragunov_svd"), 1)
	assert_eq(WeaponOptics.of(ItemDB.by_id(&"dragunov_svd")), &"pso_1")
	assert_false(Crafting.remove_optic_at(0)["ok"], "La de fàbrica no es pot treure")
	assert_eq(WeaponOptics.of(ItemDB.by_id(&"ak47")), &"", "L'AK no porta cap mira de fàbrica")


func test_rack_survives_saving() -> void:
	GameState.optics.add(&"mira_nocturna")
	GameState.optics.add(&"silenciador")
	var data := GameState.optics.to_save_data()
	var rack := OpticRack.new()
	rack.restore(data)
	assert_eq(rack.count(&"mira_nocturna"), 1)
	assert_eq(rack.count(&"silenciador"), 0, "L'armari només guarda mires")


func test_model_wears_its_optic() -> void:
	var bare := ItemModel.make(ItemDB.by_id(&"dragunov_svd"))
	var factory := bare.find_child(WeaponOptics.FACTORY_PIECE, true, false) as Node3D
	assert_true(factory != null and factory.visible, "El Dragunov ha de portar la PSO-1 en una peça a part")
	bare.free()
	var model := ItemModel.make(_with(&"dragunov_svd", [&"mira_termica"]))
	assert_true(model.find_child(WeaponOptics.NODE_NAME, true, false) != null, "Falta la mira nova")
	assert_false((model.find_child(WeaponOptics.FACTORY_PIECE, true, false) as Node3D).visible,
		"La de fàbrica s'ha d'amagar")
	model.free()


func test_zoom_changes_field_of_view() -> void:
	assert_true(WeaponOptics.fov_for(75.0, 4.0) < 25.0, "×4 ha d'acostar de debò")
	var view := _scope()
	var weapon := _with(&"m4a1", [&"mira_variable"])
	_raise(view, weapon)
	assert_true(view.is_looking(), "Apuntant s'ha de mirar pel tub")
	assert_true(HudCrosshair.scoped, "Amb retícula no hi ha d'haver punt de mira")
	var wide := view.target_fov(weapon, 50.0)
	var slow := view.sensitivity(50.0)
	assert_true(view.change_zoom(1))
	assert_true(view.target_fov(weapon, 50.0) < wide, "Més augment, menys camp")
	assert_true(view.sensitivity(50.0) < slow, "Més augment, més precisió en moure el ratolí")
	for i in 5:
		view.change_zoom(1)
	assert_eq(view.zoom_of(&"mira_variable"), 12.0, "No pot passar de l'últim augment")
	view.reset()
	assert_false(HudCrosshair.scoped)
	assert_eq(view.sensitivity(50.0), 1.0)


func test_weapons_without_a_tube_keep_the_old_aim() -> void:
	var view := _scope()
	var weapon := _with(&"ak47", [&"mira_punt_vermell"])
	_raise(view, weapon)
	assert_false(view.is_looking())
	assert_true(HudCrosshair.reflex, "El visor obert ha d'ensenyar el punt vermell")
	assert_eq(view.target_fov(weapon, 50.0), 50.0)
	view.update(0.1, weapon, false)
	assert_false(HudCrosshair.reflex)
	view.reset()


func test_scope_reaches_further() -> void:
	var plain := ItemDB.by_id(&"cetme_c")
	assert_true(Combat.attack_range(_with(&"cetme_c", [&"mira_variable"])) > Combat.attack_range(plain),
		"Una mira de precisió ha d'allargar l'abast")


func test_thermal_paints_the_living_and_restores_them() -> void:
	var view := _scope()
	var body := Node3D.new()
	body.add_to_group(&"enemies")
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	var own := StandardMaterial3D.new()
	mesh.material_override = own
	body.add_child(mesh)
	_tree().root.add_child(body)
	track(body)
	var weapon := _with(&"ak47", [&"mira_termica"])
	_raise(view, weapon)
	assert_true(mesh.material_override != own, "Un cos viu ha de brillar a la tèrmica")
	for i in 20:
		view.update(0.05, weapon, false)
	assert_true(mesh.material_override == own, "En abaixar la mira ha de tornar el seu material")


func test_bench_mounts_and_removes_sights() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 75)
	GameState.inventory.force_add_item(ItemDB.by_id(&"dragunov_svd"), 1)
	_give(&"mira_variable")
	var screen := CraftingScreen.new()
	_tree().root.add_child(screen)
	track(screen)
	screen.open()
	screen._set_mode(CraftingScreen.Mode.MODIFY)
	screen._on_row_pressed(0)
	assert_eq(screen._entries[0]["id"], &"pso_1", "La mira muntada ha de sortir la primera")
	assert_eq(screen._entries[0]["section"], BenchEntries.SECTION_OPTICS)
	assert_true(screen._action_btn.disabled, "La mira de fàbrica no es pot treure")
	for i in range(screen._entries.size()):
		if screen._entries[i]["id"] == &"mira_variable":
			screen._on_row_pressed(i)
	screen._perform_action()
	assert_eq(screen._entries[0]["id"], &"mira_variable", "Un cop muntada ha de ser a dalt")
	assert_eq(screen._selected, 0, "La selecció ha de seguir la mira muntada")
	assert_contains(screen._action_btn.text, "TREURE")
	screen._perform_action()
	assert_eq(GameState.optics.count(&"mira_variable"), 1)
	assert_eq(screen._entries[0]["id"], &"pso_1", "Sense mira nova torna la de fàbrica")
