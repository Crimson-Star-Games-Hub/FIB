@tool
extends McpTestSuite
## Proves de les ranures ràpides 1-9: assignació d'armes, consumibles i menjar,
## ús des del HUD, permanència en esgotar i tornar a omplir piles, guardat i
## restauració, pantalla d'inventari i accions/tecles lliures (H inclosa).

const HUD_SCRIPT := "res://scripts/hud.gd"


func suite_name() -> String:
	return "hotbar"


func setup() -> void:
	GameState.start_new_character("Prova Hotbar", GameState.GENDER_MALE, {})
	GameState.inventory.clear(true)
	GameState.inventory.max_weight = 1000.0
	GameState.unequip(GameState.SLOT_WEAPON)
	GameState.health.set_current_hp(GameState.health.max_hp())


func teardown() -> void:
	GameState.start_new_character("Prova Hotbar", GameState.GENDER_MALE, {})


func _give(id: StringName, count: int = 1) -> ItemDef:
	var def := ItemDB.by_id(id)
	assert_true(def != null, "L'objecte %s ha d'existir" % id)
	if def != null:
		GameState.inventory.force_add_item(def, count)
	return def


# --- Assignació ---------------------------------------------------------------

func test_accepts_weapons_consumables_and_food_but_not_junk_or_ammo() -> void:
	var pistol := _give(&"pistola_plom")
	var banda := _give(&"banda_medicinal")
	var filets := _give(&"filets")
	var ferralla := _give(&"ferralla")
	var ammo := _give(&"municio_plom")
	var armor := _give(&"sant_crist_del_raso")
	assert_true(GameState.assign_hotbar(1, pistol), "Una arma ha d'anar a la ranura 1")
	assert_true(GameState.assign_hotbar(2, banda), "Un consumible ha d'anar a la ranura 2")
	assert_true(GameState.assign_hotbar(3, filets), "El menjar també s'ha de poder assignar")
	assert_false(GameState.assign_hotbar(4, ferralla), "La brossa no va a les ranures ràpides")
	assert_false(GameState.assign_hotbar(4, ammo), "La munició no va a les ranures ràpides")
	assert_false(GameState.assign_hotbar(4, armor), "L'armadura no va a les ranures ràpides")
	assert_false(GameState.assign_hotbar(0, pistol), "La ranura 0 no existeix")
	assert_false(GameState.assign_hotbar(10, pistol), "La ranura 10 no existeix")
	var unowned := ItemDB.escopeta_rovell()
	assert_false(GameState.assign_hotbar(4, unowned),
		"No es pot assignar un objecte que no és a l'inventari")
	assert_eq(StringName(String(GameState.hotbar_entry(1).get("id", ""))), pistol.id)
	assert_eq(StringName(String(GameState.hotbar_entry(2).get("id", ""))), banda.id)
	assert_eq(StringName(String(GameState.hotbar_entry(3).get("id", ""))), filets.id)
	assert_true(GameState.has_hotbar_assignments())


func test_reassignment_moves_the_item_without_duplicating_it() -> void:
	var banda := _give(&"banda_medicinal")
	assert_true(GameState.assign_hotbar(1, banda))
	assert_true(GameState.assign_hotbar(5, banda))
	assert_true(GameState.hotbar_entry(1).is_empty(),
		"Reassignar la banda a la ranura 5 l'ha de treure de la 1")
	assert_true(GameState.is_hotbar_assigned(5, banda))
	assert_eq(GameState.hotbar_slots_for(banda), [5] as Array[int])
	assert_true(GameState.clear_hotbar(5))
	assert_false(GameState.clear_hotbar(5), "Una ranura ja buida no es pot buidar dues vegades")
	assert_false(GameState.has_hotbar_assignments())


func test_duplicate_durable_weapons_keep_separate_hotbar_slots() -> void:
	var bar := _give(&"barra_ferro")
	GameState.inventory.force_add_item(bar, 1)
	var first_uid := GameState.inventory.uid_at(0)
	var second_uid := GameState.inventory.uid_at(1)
	assert_true(GameState.assign_hotbar(1, bar, first_uid))
	assert_true(GameState.assign_hotbar(2, bar, second_uid))
	assert_true(GameState.is_hotbar_assigned(1, bar, first_uid))
	assert_true(GameState.is_hotbar_assigned(2, bar, second_uid))
	assert_false(GameState.is_hotbar_assigned(1, bar, second_uid))


# --- Ús -----------------------------------------------------------------------

func test_weapon_hotbar_equips_the_exact_assigned_copy() -> void:
	var bar := _give(&"barra_ferro")
	GameState.inventory.force_add_item(bar, 1)
	var broken_uid := GameState.inventory.uid_at(0)
	var fresh_uid := GameState.inventory.uid_at(1)
	GameState.inventory.set_durability_at(0, 0.0)
	assert_true(GameState.assign_hotbar(1, bar, broken_uid))
	assert_true(GameState.assign_hotbar(2, bar, fresh_uid))
	var result := GameState.use_hotbar(2)
	assert_true(bool(result.get("ok", false)), "Usar la ranura 2 ha de funcionar")
	assert_eq(GameState.equipped_weapon_uid(), fresh_uid,
		"La ranura 2 ha d'equipar l'exemplar exacte assignat")
	assert_true(bool(GameState.use_hotbar(1).get("ok", false)))
	assert_eq(GameState.equipped_weapon_uid(), broken_uid,
		"La ranura 1 ha d'equipar l'altre exemplar")


func test_consumable_hotbar_heals_and_survives_running_out() -> void:
	var banda := _give(&"banda_medicinal")
	GameState.health.set_current_hp(40.0)
	assert_true(GameState.assign_hotbar(3, banda))
	var result := GameState.use_hotbar(3)
	assert_true(bool(result.get("ok", false)), "La ranura ha de curar")
	assert_eq(String(result.get("kind", "")), "consumable")
	assert_gt(float(result.get("healed", 0.0)), 0.0)
	assert_eq(GameState.inventory.count_of(banda.id), 0, "S'ha de gastar la banda")
	assert_false(bool(GameState.use_hotbar(3).get("ok", false)),
		"Sense bandes la ranura ha d'avisar")
	assert_false(GameState.hotbar_entry(3).is_empty(),
		"L'assignació es conserva per quan tornis a tenir l'objecte")
	GameState.inventory.force_add_item(banda, 1)
	assert_true(bool(GameState.use_hotbar(3).get("ok", false)),
		"En tornar a tenir bandes, la mateixa ranura ha de tornar a servir")


func test_consumable_hotbar_refuses_at_full_health_and_handles_food_and_tiza() -> void:
	var banda := _give(&"banda_medicinal")
	var filets := _give(&"filets")
	var cervesa := _give(&"cervesa")
	var tiza := _give(&"tiza")
	GameState.health.set_current_hp(GameState.health.max_hp())
	assert_true(GameState.assign_hotbar(1, banda))
	assert_true(GameState.assign_hotbar(2, filets))
	assert_true(GameState.assign_hotbar(3, cervesa))
	assert_true(GameState.assign_hotbar(4, tiza))
	var refused := GameState.use_hotbar(1)
	assert_false(bool(refused.get("ok", false)), "Amb la salut plena no s'ha de gastar la banda")
	assert_eq(GameState.inventory.count_of(banda.id), 1)
	assert_false(bool(GameState.use_hotbar(2).get("ok", false)),
		"Amb la salut plena no s'ha de menjar")
	assert_eq(GameState.inventory.count_of(filets.id), 1)
	var drunk := [0]
	var counter := func(_seconds: float) -> void: drunk[0] += 1
	GameState.alcohol_consumed.connect(counter)
	var drink := GameState.use_hotbar(3)
	GameState.alcohol_consumed.disconnect(counter)
	assert_true(bool(drink.get("ok", false)), "L'alcohol sempre es pot beure")
	assert_eq(drunk[0], 1, "La beguda ha de disparar l'efecte d'alcohol")
	assert_eq(GameState.inventory.count_of(cervesa.id), 0)
	var euphoria := GameState.use_hotbar(4)
	assert_true(bool(euphoria.get("ok", false)), "La Tiza assignada s'ha de poder usar")
	assert_eq(GameState.inventory.count_of(tiza.id), 0)
	assert_ne(GameState.tiza_phase(), 0, "La Tiza ha d'activar l'eufòria")


func test_empty_hotbar_slot_reports_its_number() -> void:
	var result := GameState.use_hotbar(7)
	assert_false(bool(result.get("ok", false)))
	assert_contains(String(result.get("reason", "")), "7")


# --- Guardat i restauració -----------------------------------------------------

func test_hotbar_survives_save_restore_and_resets_on_new_character() -> void:
	var pistol := _give(&"pistola_plom")
	var banda := _give(&"banda_medicinal")
	var weapons_before := GameState.inventory.stacks()
	var pistol_uid := int((weapons_before[0] as Dictionary).get("uid", 0))
	assert_true(GameState.assign_hotbar(1, pistol, pistol_uid))
	assert_true(GameState.assign_hotbar(9, banda))
	var data := GameState.to_save_data()
	GameState.start_new_character("Altre", GameState.GENDER_FEMALE, {})
	assert_false(GameState.has_hotbar_assignments(),
		"Un personatge nou ha de començar sense ranures ràpides")
	assert_true(GameState.hotbar_entry(1).is_empty())
	assert_true(GameState.restore_from_save_data(data))
	assert_true(GameState.is_hotbar_assigned(1, pistol, pistol_uid),
		"El guardat ha de conservar l'arma i el seu exemplar")
	assert_true(GameState.is_hotbar_assigned(9, banda),
		"El guardat ha de conservar el consumible")
	assert_eq(GameState.hotbar_slots_for(pistol, pistol_uid), [1] as Array[int])
	assert_eq(GameState.hotbar_slots_for(banda), [9] as Array[int])
	assert_true(bool(GameState.use_hotbar(1).get("ok", false)))
	assert_eq(GameState.equipped_id(GameState.SLOT_WEAPON), pistol.id)


func test_save_game_roundtrip_keeps_hotbar() -> void:
	var save := load("res://scripts/save_game.gd")
	assert_true(save != null)
	var banda := _give(&"banda_medicinal")
	var pistol := _give(&"pistola_plom")
	assert_true(GameState.assign_hotbar(2, banda))
	assert_true(GameState.assign_hotbar(6, pistol))
	var data := SaveGame.build_save_data()
	GameState.start_new_character("Altre", GameState.GENDER_MALE, {})
	assert_true(SaveGame._restore_data(data))
	assert_true(GameState.is_hotbar_assigned(2, banda))
	assert_true(GameState.is_hotbar_assigned(6, pistol))


# --- Inventari i interfície -----------------------------------------------------

func test_inventory_assigns_and_clears_with_buttons_and_number_keys() -> void:
	var pistol := _give(&"pistola_plom")
	var banda := _give(&"banda_medicinal")
	var tree := Engine.get_main_loop() as SceneTree
	var screen := InventoryScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open()
	var pistol_index := -1
	for i in range(screen._stacks.size()):
		var def := screen._stacks[i].get("def", null) as ItemDef
		if def != null and def.id == pistol.id:
			pistol_index = i
			break
	assert_true(pistol_index >= 0, "La pistola ha de ser a la llista")
	screen._selected = pistol_index
	screen._update_details()
	assert_true(screen._hotkey_box.visible,
		"Una arma seleccionada ha de mostrar la fila de ranures ràpides")
	screen._toggle_hotbar_selected(4)
	assert_true(GameState.is_hotbar_assigned(4, pistol),
		"El botó de ranura 4 ha d'assignar la pistola")
	var uid := int(screen._stacks[pistol_index].get("uid", 0))
	assert_true(GameState.is_hotbar_assigned(4, pistol, uid))
	screen._toggle_hotbar_selected(4)
	assert_true(GameState.hotbar_entry(4).is_empty(),
		"Tornar a clicar la mateixa ranura l'ha de buidar")
	screen._toggle_hotbar_selected(6)
	assert_true(GameState.is_hotbar_assigned(6, pistol))
	var banda_index := -1
	for i in range(screen._stacks.size()):
		var def := screen._stacks[i].get("def", null) as ItemDef
		if def != null and def.id == banda.id:
			banda_index = i
			break
	assert_true(banda_index >= 0)
	screen._selected = banda_index
	screen._update_details()
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_8
	key.physical_keycode = KEY_8
	screen._unhandled_input(key)
	assert_true(GameState.is_hotbar_assigned(8, banda),
		"La tecla 8 ha d'assignar el consumible seleccionat")
	var ferralla := _give(&"ferralla")
	screen._refresh()
	for i in range(screen._stacks.size()):
		var def := screen._stacks[i].get("def", null) as ItemDef
		if def != null and def.id == ferralla.id:
			screen._selected = i
			break
	screen._update_details()
	assert_false(screen._hotkey_box.visible,
		"La brossa no ha de mostrar la fila de ranures ràpides")
	screen._toggle_hotbar_selected(2)
	assert_true(GameState.hotbar_entry(2).is_empty())


func test_hud_hotbar_bar_and_feedback() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var pistol := _give(&"pistola_plom")
	var banda := _give(&"banda_medicinal")
	assert_true(GameState.assign_hotbar(1, pistol))
	assert_true(GameState.assign_hotbar(2, banda))
	var hud: CanvasLayer = load(HUD_SCRIPT).new()
	tree.root.add_child(hud)
	track(hud)
	assert_true(hud._hotbar_bar != null, "El HUD ha de tenir la barra de ranures ràpides")
	var icon_pistol := hud._hotbar_bar._slots[0].icon as TextureRect
	var icon_banda := hud._hotbar_bar._slots[1].icon as TextureRect
	var icon_empty := hud._hotbar_bar._slots[8].icon as TextureRect
	assert_true(icon_pistol.visible and icon_pistol.texture != null)
	assert_true(icon_banda.visible and icon_banda.texture != null)
	assert_false(icon_empty.visible, "Una ranura buida no ha de mostrar cap icona")
	hud._use_hotbar(1)
	assert_true(GameState.equipped_id(GameState.SLOT_WEAPON) == pistol.id)
	assert_false(hud._feedback_active,
		"Equipar una arma des de la ranura ràpida no ha de mostrar cap toast")
	GameState.health.set_current_hp(30.0)
	hud._use_hotbar(2)
	assert_contains(hud._feedback.text, "+",
		"Usar un consumible de curació ha de mostrar la cura pel toast")
	tree.root.remove_child(hud)
	hud.queue_free()


# --- Entrades i tecles ----------------------------------------------------------

func test_hotbar_actions_exist_and_h_is_free() -> void:
	for i in range(1, 10):
		assert_true(InputMap.has_action("hotbar_%d" % i),
			"Falta l'acció hotbar_%d" % i)
		assert_false(ControlBindings.action_info(&"hotbar_%d" % i).is_empty(),
			"La ranura ràpida %d ha de ser remapejable" % i)
	assert_false(InputMap.has_action("quick_heal"),
		"L'acció de curació ràpida H s'ha d'haver tret")
	assert_false(InputMap.has_action("weapon_1"), "Les antigues armes 1/2 s'han substituït")
	for entry in ControlBindings.ACTIONS:
		var action := StringName(entry.get("action", &""))
		var kb := ControlBindings.current_spec(action, "kb")
		assert_ne(int(kb.get("code", 0)) if String(kb.get("type", "")) == "key" else 0,
			int(KEY_H), "La tecla H ha de quedar lliure (la fa servir %s)" % action)
		for extra in entry.get("kb_extra", []):
			if extra is Dictionary and String((extra as Dictionary).get("type", "")) == "key":
				assert_ne(int((extra as Dictionary).get("code", 0)), int(KEY_H),
					"La tecla H ha de quedar lliure (extra de %s)" % action)
	var project := FileAccess.open("res://project.godot", FileAccess.READ)
	if project != null:
		var text := project.get_as_text()
		project.close()
		assert_false(text.contains("quick_heal="),
			"project.godot no ha de declarar quick_heal")
		for i in range(1, 10):
			assert_contains(text, "hotbar_%d={" % i,
				"project.godot ha de declarar hotbar_%d" % i)
