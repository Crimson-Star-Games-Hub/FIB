@tool
extends McpTestSuite
## Proves de la fase 3 del banc: recepta fixada al HUD (persistida a GameState)
## i comparació del resultat de fabricació amb l'arma equipada.

const RECIPE_PISTOL := &"pistola_casolana"
const RECIPE_BANDAGE := &"banda_medicinal"


func suite_name() -> String:
	return "phase3_crafting_qol"


func setup() -> void:
	GameState.start_new_character("Prova banc", GameState.GENDER_MALE, {})
	GameState.inventory.clear(true)
	GameState.inventory.max_weight = 1000.0
	GameState.unequip(GameState.SLOT_WEAPON)
	GameState.unequip(GameState.SLOT_ARMOR)
	GameState.set_pinned_recipe(&"")
	GameSettings.reset_defaults()
	GameState.clear_modals()
	for attr in Attribute.ALL:
		GameState.stats.set_attribute(attr, 0)


func teardown() -> void:
	GameState.set_pinned_recipe(&"")
	GameState.clear_modals()


func _give_recipe_materials(recipe_id: StringName, times: int = 1) -> void:
	var materials: Dictionary = Crafting.recipe(recipe_id).get("materials", {})
	for id in materials.keys():
		var def := ItemDB.by_id(StringName(id))
		if def != null:
			GameState.inventory.force_add_item(def, int(materials[id]) * times)


func _open_crafting() -> CraftingScreen:
	var tree := Engine.get_main_loop() as SceneTree
	var screen := CraftingScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open()
	return screen


func _entry_index(screen: CraftingScreen, id: StringName) -> int:
	for i in range(screen._entries.size()):
		if StringName(screen._entries[i].get("id", &"")) == id:
			return i
	return -1


# --- Recepta fixada ------------------------------------------------------------

func test_pinned_recipe_validates_toggles_and_saves() -> void:
	assert_false(GameState.set_pinned_recipe(&"recepta_inexistent"),
		"Una recepta desconeguda no s'ha de poder fixar")
	assert_eq(GameState.pinned_recipe, &"")
	assert_eq(GameState.toggle_pinned_recipe(RECIPE_BANDAGE), RECIPE_BANDAGE)
	assert_eq(GameState.pinned_recipe, RECIPE_BANDAGE)
	assert_eq(GameState.toggle_pinned_recipe(RECIPE_BANDAGE), &"",
		"Tornar a commutar la mateixa recepta l'ha de treure")
	GameState.set_pinned_recipe(RECIPE_PISTOL)
	var data := GameState.to_save_data()
	assert_eq(String(data.get("character", {}).get("pinned_recipe", "")), String(RECIPE_PISTOL),
		"La recepta fixada s'ha de desar amb el personatge")
	GameState.set_pinned_recipe(&"")
	assert_eq(GameState.pinned_recipe, &"")
	assert_true(GameState.restore_from_save_data(data))
	assert_eq(GameState.pinned_recipe, RECIPE_PISTOL,
		"En carregar la partida s'ha de recuperar la recepta fixada")
	GameState.start_new_character("Altra", GameState.GENDER_MALE, {})
	assert_eq(GameState.pinned_recipe, &"",
		"Un personatge nou ha de començar sense recepta fixada")


func test_recipe_status_summary() -> void:
	GameState.stats.set_attribute(Attribute.MEDICINA, 0)
	var summary := Crafting.recipe_status_summary(RECIPE_BANDAGE)
	assert_contains(summary, "Medicina 0/10",
		"El resum ha d'indicar l'habilitat que falta")
	GameState.stats.set_attribute(Attribute.MEDICINA, 10)
	summary = Crafting.recipe_status_summary(RECIPE_BANDAGE)
	assert_contains(summary, "falta", "Sense materials el resum ha de dir què falta")
	_give_recipe_materials(RECIPE_BANDAGE)
	summary = Crafting.recipe_status_summary(RECIPE_BANDAGE)
	assert_eq(summary, "A punt", "Amb materials i habilitat el resum ha de dir A punt")
	assert_eq(Crafting.recipe_status_summary(&"recepta_inexistent"), "")


func test_hud_shows_and_updates_pinned_recipe() -> void:
	GameState.stats.set_attribute(Attribute.MEDICINA, 10)
	GameState.set_pinned_recipe(RECIPE_BANDAGE)
	var tree := Engine.get_main_loop() as SceneTree
	var hud: CanvasLayer = load("res://scripts/hud.gd").new()
	tree.root.add_child(hud)
	track(hud)
	assert_true(hud._pinned_label.visible, "La recepta fixada s'ha de veure al HUD")
	assert_contains(hud._pinned_label.text, "RECEPTA")
	assert_contains(hud._pinned_label.text, "falta")
	_give_recipe_materials(RECIPE_BANDAGE)
	hud._refresh_pinned_recipe()
	assert_contains(hud._pinned_label.text, "A punt",
		"En tenir els materials, el HUD ha d'actualitzar l'estat")
	GameState.set_pinned_recipe(&"")
	assert_false(hud._pinned_label.visible,
		"En treure la recepta fixada, el HUD l'ha d'amagar")
	hud.visible = false


func test_crafting_screen_pins_recipe_and_shows_comparison() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 50)
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	assert_true(GameState.equip(ItemDB.pistola_plom()))
	_give_recipe_materials(RECIPE_PISTOL)
	var screen := _open_crafting()
	var idx := _entry_index(screen, RECIPE_PISTOL)
	assert_true(idx >= 0, "La recepta de la pistola cassolana ha de sortir a la llista")
	if idx < 0:
		screen.visible = false
		return
	screen._selected = idx
	screen._refresh()
	assert_true(screen._pin_btn.visible, "A CREAR, la recepta ha de mostrar el botó de fixar")
	assert_contains(screen._pin_btn.text, "FIXAR AL HUD")
	assert_contains(screen._detail_compare.text, "Equipat:",
		"El banc ha de comparar el resultat amb l'arma equipada")
	assert_contains(screen._detail_compare.text, "Mal:")
	screen._toggle_pin()
	assert_eq(GameState.pinned_recipe, RECIPE_PISTOL,
		"El botó de fixar ha de desar la recepta al HUD")
	assert_contains(screen._pin_btn.text, "TREURE DEL HUD")
	# La tecla F també commuta la recepta fixada des de la pestanya CREAR.
	var ev := InputEventKey.new()
	ev.pressed = true
	ev.keycode = KEY_F
	ev.physical_keycode = KEY_F
	screen._unhandled_input(ev)
	assert_eq(GameState.pinned_recipe, &"",
		"Prémer F ha de treure la recepta fixada")
	screen.visible = false


func test_compare_without_equipped_weapon() -> void:
	GameState.stats.set_attribute(Attribute.MEDICINA, 50)
	_give_recipe_materials(RECIPE_PISTOL)
	var comparison := Crafting.compare_with_equipped(ItemDB.by_id(RECIPE_PISTOL))
	assert_false(bool(comparison.get("has_equipped", true)))
	assert_contains(String(comparison.get("text", "")), "No portes cap arma equipada")
	assert_true(Crafting.compare_with_equipped(ItemDB.banda_medicinal()).is_empty(),
		"Els objectes que no són armes no necessiten comparació d'arma")
	var screen := _open_crafting()
	var idx := _entry_index(screen, RECIPE_PISTOL)
	if idx >= 0:
		screen._selected = idx
		screen._refresh()
		assert_contains(screen._detail_compare.text, "No portes cap arma equipada")
	screen.visible = false


func test_compare_deltas_with_equipped_weapon() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 50)
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	assert_true(GameState.equip(ItemDB.pistola_plom()))
	var candidate := ItemDB.by_id(RECIPE_PISTOL)
	var comparison := Crafting.compare_with_equipped(candidate)
	assert_true(bool(comparison.get("has_equipped", false)))
	var compare_lines: Array = comparison.get("lines", [])
	assert_eq(compare_lines.size(), 6,
		"Cal comparar mal, crític, cadència, carregador, durabilitat i pes")
	var deltas: Dictionary = comparison.get("deltas", {})
	assert_true(absf(float(deltas.get("damage", 0.0))
		- (candidate.base_damage - ItemDB.pistola_plom().base_damage)) < 0.001)
	assert_true(absf(float(deltas.get("weight", 0.0))
		- (candidate.weight - ItemDB.pistola_plom().weight)) < 0.001)
