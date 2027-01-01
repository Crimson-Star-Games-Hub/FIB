@tool
extends McpTestSuite
## Proves de la fase 3 de qualitat de vida: accions ràpides, filtres i
## descartar brossa de l'inventari, venda de brossa, quantitats de fabricació,
## reparació massiva, historial de diàleg i orientació del mapa.

const VENDOR := &"gasolinera"
const RECIPE := &"banda_medicinal"


func suite_name() -> String:
	return "phase3_qol"


func setup() -> void:
	GameState.start_new_character("Prova QoL", GameState.GENDER_MALE, {})
	GameState.inventory.clear(true)
	GameState.inventory.max_weight = 1000.0
	GameState.unequip(GameState.SLOT_WEAPON)
	GameState.unequip(GameState.SLOT_ARMOR)
	GameSettings.reset_defaults()
	ShopManager.reset_all_stock()
	ShopManager.last_reset_day = ShopManager.current_day()


func _give(id: StringName, count: int) -> void:
	var def := ItemDB.by_id(id)
	assert_true(def != null, "L'objecte %s ha d'existir" % id)
	if def != null:
		GameState.inventory.force_add_item(def, count)


# --- Accions ràpides ---------------------------------------------------------

func test_hotbar_uses_assigned_consumable() -> void:
	GameState.health.take_damage(Attribute.PLOM, 45.0)
	var hp_before := GameState.health.current_hp()
	_give(&"banda_medicinal", 1)
	assert_true(GameState.assign_hotbar(1, ItemDB.banda_medicinal()),
		"Una banda medicinal s'ha de poder assignar a la ranura 1")
	var result := GameState.use_hotbar(1)
	assert_true(bool(result.get("ok", false)), "La ranura ràpida ha de curar ferit")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 0,
		"La ranura ràpida ha de consumir el remei assignat")
	assert_gt(GameState.health.current_hp(), hp_before,
		"La ranura ràpida ha de pujar els PV")


func test_hotbar_consumable_refuses_when_health_is_full() -> void:
	GameState.health.set_current_hp(GameState.health.max_hp())
	_give(&"banda_medicinal", 1)
	assert_true(GameState.assign_hotbar(2, ItemDB.banda_medicinal()))
	var result := GameState.use_hotbar(2)
	assert_false(bool(result.get("ok", false)), "Amb la salut plena no s'ha de gastar res")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 1,
		"Amb la salut plena el remei s'ha de conservar")


func test_hotbar_weapon_slots_equip_assigned_weapons() -> void:
	_give(&"pistola_plom", 1)
	_give(&"escopeta_rovell", 1)
	assert_true(GameState.assign_hotbar(1, ItemDB.pistola_plom()))
	assert_true(GameState.assign_hotbar(2, ItemDB.escopeta_rovell()))
	assert_true(bool(GameState.use_hotbar(1).get("ok", false)))
	assert_eq(GameState.equipped_id(GameState.SLOT_WEAPON), &"pistola_plom",
		"La ranura 1 ha d'equipar la pistola")
	assert_true(bool(GameState.use_hotbar(2).get("ok", false)))
	assert_eq(GameState.equipped_id(GameState.SLOT_WEAPON), &"escopeta_rovell",
		"La ranura 2 ha d'equipar l'escopeta")
	assert_false(bool(GameState.use_hotbar(3).get("ok", false)),
		"Una ranura buida no ha d'equipar res")


func test_inventory_equips_the_selected_duplicate_weapon() -> void:
	_give(&"barra_ferro", 2)
	var bar := ItemDB.barra_ferro()
	GameState.inventory.set_durability_at(0, 0.0)
	var fresh_uid := GameState.inventory.uid_at(1)
	GameState.unequip(GameState.SLOT_WEAPON)
	var screen := _open_inventory()
	var fresh_index := -1
	for i in range(screen._stacks.size()):
		var stack: Dictionary = screen._stacks[i]
		var def := stack.get("def", null) as ItemDef
		if def != null and def.id == bar.id and int(stack.get("uid", 0)) == fresh_uid:
			fresh_index = i
			break
	assert_true(fresh_index >= 0, "L'exemplar nou ha de ser a la graella de l'inventari")
	if fresh_index < 0:
		return
	screen._selected = fresh_index
	screen._primary_action()
	assert_eq(GameState.equipped_weapon_uid(), fresh_uid,
		"L'inventari ha d'equipar exactament la casella seleccionada")
	assert_false(WeaponDurability.is_broken(bar),
		"Equipar la barra nova des de l'inventari no pot quedar bloquejat per la trencada")


func test_quick_actions_are_in_the_input_map() -> void:
	for i in range(1, 10):
		assert_true(InputMap.has_action("hotbar_%d" % i),
			"%d ha de ser una acció de ranura ràpida" % i)
	assert_false(InputMap.has_action("quick_heal"),
		"H ja no ha de ser l'acció de curació ràpida")


# --- Inventari ---------------------------------------------------------------

func _open_inventory() -> InventoryScreen:
	var tree := Engine.get_main_loop() as SceneTree
	var screen := InventoryScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open()
	return screen


func test_search_key_ignores_accents() -> void:
	assert_eq(MenuStyle.search_key("Pólvora"), "polvora",
		"La cerca ha d'ignorar accents")
	assert_eq(MenuStyle.search_key("ÀCID"), "acid",
		"La cerca ha d'ignorar majúscules i accents")


func test_inventory_filters_searches_and_sorts() -> void:
	_give(&"pistola_plom", 1)
	_give(&"banda_medicinal", 2)
	_give(&"ferralla", 3)
	var screen := _open_inventory()
	screen._filter_category = int(ItemDef.Category.WEAPON)
	screen._refresh()
	assert_true(_all_are_category(screen._stacks, ItemDef.Category.WEAPON),
		"El filtre ARMES només ha de mostrar armes")
	screen._filter_category = InventoryScreen.FILTER_ALL
	screen._search_text = "banda"
	screen._refresh()
	assert_eq(screen._stacks.size(), 1, "La cerca ha de trobar la banda medicinal")
	screen._search_text = ""
	screen._sort_mode = InventoryScreen.SORT_WEIGHT
	screen._refresh()
	for i in range(1, screen._stacks.size()):
		var previous: ItemDef = screen._stacks[i - 1].def
		var current: ItemDef = screen._stacks[i].def
		assert_true(previous.weight >= current.weight,
			"L'ordre per pes ha de ser de més a menys")


func test_inventory_has_fallout_category_tabs() -> void:
	_give(&"pistola_plom", 1)
	_give(&"banda_medicinal", 2)
	_give(&"ferralla", 3)
	var screen := _open_inventory()
	assert_eq(InventoryScreen.CATEGORY_TABS.size(), 7,
		"L'inventari ha de tenir les pestanyes TOT, ARMES, ARMADURES, CONSUMIBLES, MUNICIÓ, VARIS i BROSSA")
	assert_eq(screen._category_buttons.size(), 7,
		"Totes les categories han de tenir el seu botó de pestanya")
	assert_true(screen._category_buttons.has(InventoryScreen.FILTER_ALL),
		"Hi ha d'haver la pestanya TOT")
	screen._select_category(int(ItemDef.Category.CONSUMABLE))
	assert_eq(screen._filter_category, int(ItemDef.Category.CONSUMABLE),
		"Triar una pestanya ha de filtrar per aquella categoria")
	assert_true(_all_are_category(screen._stacks, ItemDef.Category.CONSUMABLE),
		"La pestanya CONSUMIBLES només ha de mostrar consumibles")
	screen._cycle_category(1)
	assert_true(screen._filter_category != int(ItemDef.Category.CONSUMABLE),
		"[←→ / Tab] ha de canviar de pestanya de categoria")


func test_inventory_rows_group_unlimited_quantity_but_not_weapons() -> void:
	_give(&"banda_medicinal", 250)
	_give(&"barra_ferro", 2)
	var screen := _open_inventory()
	var med_rows := 0
	var med_count := 0
	var weapon_rows := 0
	for stack in screen._stacks:
		var def := stack.get("def", null) as ItemDef
		if def == null:
			continue
		if def.id == &"banda_medicinal":
			med_rows += 1
			med_count = int(stack.get("count", 0))
		elif def.id == &"barra_ferro":
			weapon_rows += 1
	assert_eq(med_rows, 1, "Les 250 bandes han d'ocupar una sola fila")
	assert_eq(med_count, 250, "La fila ha de mostrar la quantitat sencera")
	assert_eq(weapon_rows, 2, "Les dues barres de ferro no s'han d'apilar")
	assert_eq(screen._rows.size(), screen._stacks.size(),
		"Cada pila de l'inventari ha de tenir la seva fila a la llista")
	var found_qty := false
	for row in screen._rows:
		if _row_has_text(row, "×250"):
			found_qty = true
			break
	assert_true(found_qty, "La fila de la banda medicinal ha de mostrar ×250")


func _row_has_text(node: Node, text: String) -> bool:
	if node is Label and (node as Label).text == text:
		return true
	for child in node.get_children():
		if _row_has_text(child, text):
			return true
	return false


func _all_are_category(stacks: Array, category: int) -> bool:
	for stack in stacks:
		var def := stack.get("def", null) as ItemDef
		if def == null or int(def.category) != category:
			return false
	return true


func test_item_pickup_keeps_dropped_durability() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var pickup := ItemPickup.spawn_drop(
		tree.root, Vector3.ZERO, &"pistola_plom", 1, 0, false, Vector3.ZERO, 3.5
	)
	assert_true(pickup != null, "El pickup de prova s'ha de crear")
	if pickup != null:
		assert_eq(pickup.durability, 3.5, "El pickup ha de conservar la durabilitat")
		pickup.free()


# --- Botiga ------------------------------------------------------------------

func test_shop_searches_the_buy_stock() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var screen := ShopScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open(VENDOR)
	screen._search_text = "bateria"
	screen._refresh()
	assert_true(screen._buy_entries.size() >= 1, "La cerca ha de trobar la bateria")
	for entry in screen._buy_entries:
		assert_eq(StringName(entry.item_id), &"bateria",
			"El filtre de cerca no ha de deixar altres objectes")


func test_shop_sells_all_junk_to_the_cart() -> void:
	var junk_id: StringName = &""
	for candidate in [&"ferralla", &"llauna_rovellada", &"paper_vell", &"drap_brut"]:
		if ShopManager.sell_price(VENDOR, candidate) >= 1:
			junk_id = candidate
			break
	assert_false(junk_id.is_empty(), "El venedor ha de comprar almenys una brossa")
	if junk_id.is_empty():
		return
	_give(junk_id, 3)
	var tree := Engine.get_main_loop() as SceneTree
	var screen := ShopScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open(VENDOR)
	var before := GameState.inventory.count_of(junk_id)
	var expected_income: int = ShopManager.sell_price(VENDOR, junk_id) * 3
	screen._sell_all_junk()
	assert_eq(GameState.inventory.count_of(junk_id), before,
		"Vendre brossa només ha d'omplir la cistella, no treure res encara")
	assert_eq(screen._cart.total_units(), 0,
		"El botó ha de mostrar el resum previ abans de tocar la cistella")
	assert_contains(screen._junk_confirm.dialog_text, "+⟡ %d" % expected_income,
		"El resum previ ha d'ensenyar el total de Vaines de la brossa")
	screen._on_confirm_sell_junk()
	assert_gt(screen._cart.count_of(ShopCart.KIND_SELL, junk_id), 0,
		"En confirmar el resum, la brossa ha d'arribar a la cistella de venda")


# --- Fabricació --------------------------------------------------------------

func _give_recipe_materials(recipe_id: StringName, times: int) -> void:
	var materials: Dictionary = Crafting.recipe(recipe_id).get("materials", {})
	for id in materials.keys():
		var def := ItemDB.by_id(StringName(id))
		if def != null:
			GameState.inventory.force_add_item(def, int(materials[id]) * times)


func test_crafting_quantity_crafts_multiple_times() -> void:
	GameState.stats.set_attribute(Attribute.MEDICINA, 10)
	_give_recipe_materials(RECIPE, 2)
	GameState.inventory.force_add_item(ItemDB.ampolla_buida(), 2)
	var tree := Engine.get_main_loop() as SceneTree
	var screen := CraftingScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open()
	var idx := -1
	for i in range(screen._entries.size()):
		if StringName(screen._entries[i].get("id", &"")) == RECIPE:
			idx = i
			break
	assert_true(idx >= 0, "La recepta de la banda ha de sortir a la llista")
	if idx < 0:
		return
	screen._selected = idx
	screen._craft_quantity = 2
	screen._refresh()
	screen._perform_action()
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"),
		Crafting.recipe_output_count(RECIPE) * 2,
		"La quantitat 2 ha de fabricar dues vegades la recepta")


func test_rations_have_a_tot_switch() -> void:
	GameState.stats.set_attribute(Attribute.SUPERVIVENCIA, 10)
	_give(&"filets", 2)
	var tree := Engine.get_main_loop() as SceneTree
	var screen := CraftingScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open()
	screen._set_mode(CraftingScreen.Mode.RATIONS)
	assert_true(screen._qty_all_check.visible, "RACIONS ha de mostrar la casella TOT")
	assert_true(screen._qty_all_check.button_pressed, "TOT ha d'estar actiu per defecte")
	assert_false(screen._qty_spin.editable, "Amb TOT no cal triar una quantitat")
	screen._qty_all_check.button_pressed = false
	assert_false(screen._ration_all, "Desactivar TOT ha de passar a quantitat manual")
	assert_true(screen._qty_spin.editable, "Amb quantitat manual el selector s'ha d'activar")


func test_repair_all_repairs_every_damaged_weapon() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 10)
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	GameState.inventory.force_add_item(ItemDB.pistola_plom(), 1)
	GameState.inventory.set_durability_at(0, 20.0)
	GameState.inventory.set_durability_at(1, 20.0)
	_give(&"kit_reparacio", 2)
	var tree := Engine.get_main_loop() as SceneTree
	var screen := CraftingScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open()
	screen._set_mode(CraftingScreen.Mode.REPAIR)
	screen._repair_all()
	assert_eq(screen._repair_confirm.dialog_text.contains("Cost total:"), true,
		"REPARAR-HO TOT ha de mostrar el cost total abans de confirmar")
	assert_contains(screen._repair_confirm.dialog_text, "2 × Kit de reparació",
		"El cost total ha d'agregar els kits de totes les armes")
	screen._confirm_repair_all()
	var max_durability := ItemDB.pistola_plom().max_durability
	for stack in GameState.inventory.stacks():
		var def := stack.get("def", null) as ItemDef
		if def != null and def.id == &"pistola_plom":
			assert_eq(float(stack.get("durability", -1.0)), max_durability,
				"Totes les pistoles han de quedar reparades")
	assert_eq(GameState.inventory.count_of(&"kit_reparacio"), 0,
		"La reparació massiva ha de consumir els kits")


# --- Diàleg i mapa -----------------------------------------------------------

func test_dialogue_history_and_seen_text_skip() -> void:
	GameSettings.set_dialogue_skip_seen(true)
	var tree := Engine.get_main_loop() as SceneTree
	var screen := DialogueScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.visible = true
	screen._on_dialogue_started(&"prova", "Prova")
	var node := {
		"text": "Primera línia de prova.",
		"npc_id": "prova",
		"node_id": "n1",
		"paragraph_index": 0,
	}
	screen._on_dialogue_updated(node, [])
	assert_eq(screen._history.size(), 1, "La línia ha d'arribar a l'historial")
	screen._toggle_history()
	assert_true(screen._history_visible, "L'historial s'ha de poder obrir")
	screen._toggle_history()
	assert_false(screen._history_visible, "L'historial s'ha de poder tancar")
	screen._on_dialogue_updated(node, [])
	assert_false(screen._typing, "El text ja llegit s'ha de mostrar de cop")


func test_map_canvas_has_orientation_and_legend() -> void:
	var canvas := MapScreen.MapCanvas.new()
	canvas.has_player = true
	canvas.player_xz = Vector2(1.0, 2.0)
	canvas.player_yaw = PI * 0.5
	assert_eq(canvas.player_yaw, PI * 0.5,
		"El llenç del mapa ha de conservar l'orientació del jugador")
	canvas.free()
	var f := FileAccess.open("res://scripts/map_screen.gd", FileAccess.READ)
	assert_true(f != null, "map_screen.gd ha d'existir")
	if f != null:
		var text := f.get_as_text()
		f.close()
		assert_true(text.contains("player_yaw"), "El mapa ha de dibuixar l'orientació")
		assert_true(text.contains("Mirada"), "El mapa ha de mostrar la llegenda")


# --- Afinacions de la fase 3 --------------------------------------------------

func _inventory_index_of(screen: InventoryScreen, uid: int) -> int:
	for i in range(screen._stacks.size()):
		if int(screen._stacks[i].get("uid", 0)) == uid:
			return i
	return -1


func test_inventory_manual_junk_and_unique_or_equipped_confirmation() -> void:
	_give(&"ferralla", 4)
	_give(&"barra_ferro", 1)
	var inv := GameState.inventory
	var med := ItemDB.banda_medicinal()
	_give(&"banda_medicinal", 2)
	var screen := _open_inventory()
	var med_index := -1
	for i in range(screen._stacks.size()):
		if (screen._stacks[i].def as ItemDef).id == med.id:
			med_index = i
			break
	assert_true(med_index >= 0, "La banda medicinal ha de ser a l'inventari")
	if med_index < 0:
		return
	screen._selected = med_index
	screen._toggle_junk_mark()
	var inv_index := inv.stack_index_of(med.id)
	assert_true(inv.is_junk_at(inv_index),
		"Un objecte fora de la categoria JUNK es pot marcar com a brossa")
	assert_true(Inventory.is_junk_stack(inv.stacks()[inv_index]),
		"La marca de brossa ha de viatjar amb la pila")
	var saved := inv.to_save_data()
	var copy := Inventory.new()
	copy.restore_from_save_data(saved)
	assert_true(copy.is_junk_at(copy.stack_index_of(med.id)),
		"La marca manual de brossa s'ha de desar i restaurar")

	# Un objecte únic demana una confirmació específica.
	var weapon_index := -1
	for i in range(screen._stacks.size()):
		if (screen._stacks[i].def as ItemDef).id == &"barra_ferro":
			weapon_index = i
			break
	if weapon_index >= 0:
		screen._selected = weapon_index
		screen._drop_selected()
		assert_eq(screen._confirm_drop.title, "DESCARTAR OBJECTE ÚNIC",
			"Els objectes únics han de tenir una confirmació específica")
		GameState.equip(ItemDB.barra_ferro())
		screen._refresh()
		for i in range(screen._stacks.size()):
			if (screen._stacks[i].def as ItemDef).id == &"barra_ferro":
				screen._selected = i
				break
		screen._drop_selected()
		assert_eq(screen._confirm_drop.title, "DESCARTAR OBJECTE EQUIPAT",
			"Els objectes equipats han de tenir una confirmació específica")


func test_shop_manual_junk_preview_and_remembers_list_position() -> void:
	GameState.add_vaines(1000)
	_give(&"banda_medicinal", 2)
	var inv := GameState.inventory
	inv.set_junk_at(inv.stack_index_of(&"banda_medicinal"), true)
	var tree := Engine.get_main_loop() as SceneTree
	var screen := ShopScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open(VENDOR)
	var preview := screen._junk_sale_preview()
	assert_gt(int(preview.get("units", 0)), 0,
		"VENDRE BROSSA ha d'incloure els objectes marcats manualment")
	var total := int(preview.get("vaines", 0))
	assert_gt(total, 0, "El resum previ ha de tenir un total de Vaines")
	screen._sell_all_junk()
	assert_eq(screen._cart.total_units(), 0,
		"El resum previ encara no ha de tocar la cistella")
	assert_contains(screen._junk_confirm.dialog_text, "+⟡ %d" % total)
	screen._on_confirm_sell_junk()
	assert_gt(screen._cart.total_units(), 0, "En confirmar s'omple la cistella")

	screen._buy_selected = 2
	if screen._buy_scroll != null:
		screen._buy_scroll.scroll_vertical = 80
	var pos_before := screen._buy_scroll.scroll_vertical if screen._buy_scroll != null else 0
	screen._close()
	assert_true(screen._saved_list_states.has(String(VENDOR)),
		"La botiga ha de recordar la posició de les llistes per venedor")
	screen.open(VENDOR)
	assert_eq(screen._buy_selected, 2,
		"En tornar a obrir la botiga s'ha de recuperar la selecció de la llista")
	if screen._buy_scroll != null:
		assert_eq(screen._buy_scroll.scroll_vertical, pos_before,
			"En tornar a obrir la botiga s'ha de recuperar la posició de la llista")


func test_crafting_max_skill_filter_and_next_tier() -> void:
	GameState.stats.set_attribute(Attribute.MEDICINA, 20)
	GameState.stats.set_attribute(Attribute.ELECTRONICA, 0)
	_give_recipe_materials(RECIPE, 3)
	_give(&"ampolla_buida", 3)
	var max_count := Crafting.max_craftable(RECIPE)
	assert_eq(max_count, 3, "El màxim ha de comptar els materials disponibles")
	assert_eq(Crafting.next_skill_tier(20), 30,
		"El següent tram de Mecànica 20 ha de ser 30")
	var tree := Engine.get_main_loop() as SceneTree
	var screen := CraftingScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open()
	var header: Array[String] = []
	for label in screen._skills.find_children("*", "Label", true, false):
		header.append((label as Label).text)
	assert_contains(" ".join(header), "seg. 30",
		"La capçalera ha de mostrar el següent tram d'habilitat")
	var idx := -1
	for i in range(screen._entries.size()):
		if StringName(screen._entries[i].get("id", &"")) == RECIPE:
			idx = i
			break
	assert_true(idx >= 0)
	screen._selected = idx
	screen._refresh()
	screen._craft_max()
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"),
		Crafting.recipe_output_count(RECIPE) * 3,
		"CREAR EL MÀXIM ha de fabricar totes les unitats possibles")
	screen._filter_skill = Attribute.ELECTRONICA
	screen._refresh()
	assert_gt(screen._entries.size(), 0, "Hi ha d'haver receptes electròniques")
	for entry in screen._entries:
		assert_eq(StringName(entry.get("skill", &"")), Attribute.ELECTRONICA,
			"El filtre per habilitat només ha de mostrar receptes d'aquella habilitat")


func test_dialogue_auto_advance_setting_and_continue_indicator() -> void:
	GameSettings.set_dialogue_auto_advance(true)
	assert_true(GameSettings.dialogue_auto_advance,
		"L'auto-avanç opcional s'ha de poder activar")
	var tree := Engine.get_main_loop() as SceneTree
	var screen := DialogueScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.visible = true
	screen._current_choices = [{"label": "Continuar...", "advance": true}]
	assert_true(screen._can_auto_advance(),
		"Amb una sola opció de continuar, l'auto-avanç ha d'estar permès")
	screen._build_choice_buttons(screen._current_choices)
	screen._reveal_choices()
	assert_contains(screen._continue_indicator.text, "CONTINUAR",
		"El diàleg ha de mostrar un indicador clar de continuar")
	assert_true(screen._continue_indicator.visible)
	screen._current_choices = [{"label": "Continuar...", "next": null}]
	screen._choices_built = false
	screen._reveal_choices()
	assert_contains(screen._continue_indicator.text, "FI DEL DIÀLEG",
		"Quan l'única opció tanca el diàleg, l'indicador ha de dir fi del diàleg")
	GameSettings.set_dialogue_auto_advance(false)
	assert_false(screen._can_auto_advance(),
		"Amb l'opció desactivada no s'ha d'auto-avançar")
	screen.visible = false
	GameSettings.reset_defaults()


## La ranura ràpida usa exactament l'objecte que hi ha assignat, encara que
## n'hi hagi un altre de millor a l'inventari.
func test_hotbar_uses_exactly_the_assigned_consumable() -> void:
	GameState.inventory.clear(true)
	GameState.inventory.force_add_item(ItemDB.kit_primers_auxilis(), 1)
	GameState.inventory.force_add_item(ItemDB.banda_medicinal(), 1)
	GameState.health.revive(1.0)
	var full := GameState.health.max_hp()
	GameState.health.revive((full - 75.0) / full)
	assert_true(GameState.assign_hotbar(4, ItemDB.banda_medicinal()))
	assert_true(bool(GameState.use_hotbar(4).get("ok", false)))
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 0,
		"La ranura ràpida ha de gastar la banda assignada")
	assert_eq(GameState.inventory.count_of(&"kit_primers_auxilis"), 1,
		"El kit que no estava assignat no s'ha de tocar")
	GameState.inventory.clear(true)
	GameState.health.revive(1.0)
