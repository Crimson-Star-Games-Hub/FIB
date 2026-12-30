@tool
extends McpTestSuite
## Proves de la pantalla del banc de fabricació (`CraftingScreen`): pestanyes,
## execució amb l'acció principal i estat de la pestanya de reparació.

const RECIPE := &"banda_medicinal"
const MOD := &"mira_pistola"


func suite_name() -> String:
	return "crafting_screen"


func setup() -> void:
	GameState.inventory.clear(true)
	for attr in Attribute.ALL:
		GameState.stats.set_attribute(attr, 0)
	GameState.unequip(GameState.SLOT_WEAPON)
	GameState.unequip(GameState.SLOT_ARMOR)
	ItemDB.clear_dynamic_defs()


func _open_screen() -> CraftingScreen:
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


func _give_materials(materials: Dictionary) -> void:
	for id in materials.keys():
		var def := ItemDB.by_id(StringName(id))
		if def != null:
			GameState.inventory.force_add_item(def, int(materials[id]))


func _only_weapon() -> ItemDef:
	for stack in GameState.inventory.stacks():
		var def: ItemDef = stack.def
		if def.is_weapon():
			return def
	return null


func test_opens_on_create_tab_with_recipes() -> void:
	var screen := _open_screen()
	assert_true(screen.visible, "La pantalla s'ha d'obrir")
	assert_eq(screen._mode, CraftingScreen.Mode.CREATE, "Ha de començar a la pestanya CREAR")
	assert_false(screen._entries.is_empty(), "Hi ha d'haver receptes")
	var idx := _entry_index(screen, RECIPE)
	assert_true(idx >= 0, "La banda medicinal ha de sortir a la llista")


func test_craft_from_screen_consumes_materials() -> void:
	GameState.stats.set_attribute(Attribute.MEDICINA, 10)
	var materials: Dictionary = Crafting.recipe(RECIPE).get("materials", {})
	_give_materials(materials)
	var screen := _open_screen()
	var idx := _entry_index(screen, RECIPE)
	assert_true(idx >= 0, "La recepta ha de ser a la llista")
	if idx < 0:
		return
	screen._selected = idx
	screen._refresh()
	assert_false(screen._action_btn.disabled, "Amb materials i habilitat el botó ha d'estar actiu")
	screen._perform_action()
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 1,
		"L'acció de la pantalla ha de fabricar l'objecte")
	for id in materials.keys():
		assert_eq(GameState.inventory.count_of(StringName(id)), 0,
			"El material %s s'ha de consumir" % id)


func test_mod_tab_applies_modification() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 25)
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	_give_materials(Crafting.mod(MOD).get("materials", {}))
	var screen := _open_screen()
	screen._set_mode(CraftingScreen.Mode.MODIFY)
	# Primer es tria l'arma; llavors apareixen les seves millores.
	var weapon_idx := _entry_index(screen, &"pistola_plom")
	assert_true(weapon_idx >= 0, "La pistola ha de sortir a la llista d'armes")
	if weapon_idx < 0:
		return
	screen._on_row_pressed(weapon_idx)
	assert_eq(screen._selected_weapon_id, &"pistola_plom",
		"Triar una arma ha d'obrir les seves opcions")
	var idx := _entry_index(screen, MOD)
	assert_true(idx >= 0, "La millora ha de sortir en triar la pistola")
	if idx < 0:
		return
	screen._selected = idx
	screen._refresh()
	assert_false(screen._action_btn.disabled, "La millora s'ha de poder aplicar")
	screen._perform_action()
	var modded := _only_weapon()
	assert_true(modded != null, "Hi ha d'haver una arma a l'inventari")
	if modded == null:
		return
	assert_true(modded.is_modified(), "L'arma ha de ser una variant modificada")
	assert_true(modded.mods.has(MOD), "La variant ha de tenir la millora")


func test_repair_tab_empty_when_weapons_are_full() -> void:
	var screen := _open_screen()
	screen._set_mode(CraftingScreen.Mode.REPAIR)
	assert_true(screen._entries.is_empty(), "Una arma a ple rendiment no s'ha de llistar")
	assert_true(screen._action_btn.disabled, "Sense res a reparar el botó ha d'estar desactivat")
	assert_contains(screen._list.get_child(0).text, "bon estat",
		"La pestanya ha d'explicar que totes les armes estan bé")


func test_repair_tab_repairs_with_a_kit_without_skill() -> void:
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	GameState.inventory.set_durability_at(0, 30.0)
	GameState.inventory.force_add_item(ItemDB.kit_reparacio(), 1)
	var screen := _open_screen()
	screen._set_mode(CraftingScreen.Mode.REPAIR)
	assert_eq(screen._entries.size(), 1, "L'arma gastada ha de sortir a REPARAR")
	if screen._entries.is_empty():
		return
	screen._selected = 0
	screen._refresh()
	assert_false(screen._action_btn.disabled, "Amb kit i Mecànica 0 s'ha de poder reparar")
	screen._perform_action()
	assert_eq(GameState.inventory.durability_of(&"pistola_plom"),
		ItemDB.pistola_plom().max_durability, "La reparació ha de deixar l'arma al màxim")
	assert_eq(GameState.inventory.count_of(&"kit_reparacio"), 0,
		"El kit de reparació s'ha de consumir")


func test_modify_tab_shows_only_weapons() -> void:
	var screen := _open_screen()
	screen._set_mode(CraftingScreen.Mode.MODIFY)
	assert_true(screen._entries.is_empty(), "Sense armes no ha de sortir cap millora")
	assert_contains(screen._list.get_child(0).text, "No tens cap arma",
		"La llista ha d'avisar que no hi ha armes")

	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	GameState.inventory.force_add_item(ItemDB.escopeta_rovell(), 1)
	screen._refresh()
	assert_eq(screen._entries.size(), 2, "Han de sortir les dues armes de l'inventari")
	assert_true(_entry_index(screen, &"pistola_plom") >= 0, "Hi ha d'haver la pistola")
	assert_true(_entry_index(screen, &"escopeta_rovell") >= 0, "Hi ha d'haver l'escopeta")
	assert_true(_entry_index(screen, MOD) < 0,
		"Les millores no s'han de barrejar amb la llista d'armes")


func test_selecting_a_weapon_shows_its_mods_rename_and_dismantle() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 25)
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	_give_materials(Crafting.mod(MOD).get("materials", {}))
	var screen := _open_screen()
	screen._set_mode(CraftingScreen.Mode.MODIFY)
	var weapon_idx := _entry_index(screen, &"pistola_plom")
	screen._on_row_pressed(weapon_idx)
	assert_eq(screen._selected_weapon_id, &"pistola_plom",
		"L'arma triada ha de quedar seleccionada")
	assert_true(_entry_index(screen, MOD) >= 0, "Ha de sortir la mira de pistola")
	assert_true(_entry_index(screen, &"rename") >= 0, "Ha de sortir l'opció de canviar el nom")
	assert_true(_entry_index(screen, &"dismantle") >= 0, "Ha de sortir l'opció de desmuntar")
	assert_true(_entry_index(screen, &"canon_retallat") < 0,
		"No ha de sortir una millora d'una altra arma")


func test_rename_from_screen() -> void:
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	var screen := _open_screen()
	screen._set_mode(CraftingScreen.Mode.MODIFY)
	var weapon_idx := _entry_index(screen, &"pistola_plom")
	screen._on_row_pressed(weapon_idx)
	var rename_idx := _entry_index(screen, &"rename")
	assert_true(rename_idx >= 0, "Ha de sortir l'opció de canviar el nom")
	if rename_idx < 0:
		return
	screen._selected = rename_idx
	screen._refresh()
	screen._rename_input.text = "La Vídua"
	screen._perform_action()
	var weapon := _only_weapon()
	assert_true(weapon != null, "L'arma ha de continuar a l'inventari")
	if weapon == null:
		return
	assert_eq(weapon.display_name, "La Vídua", "El nom de l'arma ha de canviar")


func test_dismantle_from_screen() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 10)
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	var screen := _open_screen()
	screen._set_mode(CraftingScreen.Mode.MODIFY)
	var weapon_idx := _entry_index(screen, &"pistola_plom")
	screen._on_row_pressed(weapon_idx)
	var dismantle_idx := _entry_index(screen, &"dismantle")
	assert_true(dismantle_idx >= 0, "Ha de sortir l'opció de desmuntar")
	if dismantle_idx < 0:
		return
	screen._selected = dismantle_idx
	screen._refresh()
	assert_false(screen._action_btn.disabled, "Amb Mecànica 10 s'ha de poder desmuntar")
	screen._perform_action()
	assert_false(GameState.inventory.has_item(&"pistola_plom"),
		"L'arma desmuntada ha de desaparèixer")
	assert_gt(GameState.inventory.count_of(&"ferralla"), 0,
		"El desmuntatge ha de retornar ferralla")
