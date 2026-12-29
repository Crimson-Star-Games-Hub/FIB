@tool
extends McpTestSuite
## Proves de la pantalla de botí (`LootScreen`), dels contenidors selectius i
## dels cadàvers saquejables (persones i animals).


class FakeHud extends Node:
	var opened_source: Object = null
	var opened_sources: Array = []
	var open_calls := 0

	func open_loot(source: Object) -> bool:
		opened_source = source
		opened_sources = [source]
		open_calls += 1
		return true

	func open_loot_group(sources: Array) -> bool:
		opened_source = sources[0] if not sources.is_empty() else null
		opened_sources = sources.duplicate()
		open_calls += 1
		return true


func suite_name() -> String:
	return "loot_screen"


func setup() -> void:
	GameState.inventory.clear(true)
	GameState.looted_items.clear()
	GameState.clear_modals()


func teardown() -> void:
	GameState.inventory.clear(true)
	GameState.looted_items.clear()
	GameState.clear_modals()


func _make_container(entries: Array = [], persist := false, id: StringName = &"") -> LootContainer:
	var c := LootContainer.new()
	track(c)
	c.kind = LootContainer.Kind.PAPERERA
	c.persist_state = persist
	c.persistent_id = id
	c.empty_chance = 0.0
	c.loot_table = ItemDB.loot_pool()
	c.initial_entries = entries
	if not entries.is_empty():
		c._rolled = entries.duplicate(true)
		c._loot_rolled = true
	return c


func _open_screen(source: Object) -> LootScreen:
	var tree := Engine.get_main_loop() as SceneTree
	var screen := LootScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open_for(source)
	return screen


func _open_screen_group(sources: Array) -> LootScreen:
	var tree := Engine.get_main_loop() as SceneTree
	var screen := LootScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open_for_group(sources)
	return screen


# --- Contenidors selectius ---------------------------------------------------

func test_container_open_does_not_auto_take_everything() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var fake_hud := FakeHud.new()
	fake_hud.add_to_group("hud")
	tree.root.add_child(fake_hud)
	track(fake_hud)
	var c := _make_container([{"id": &"banda_medicinal", "count": 2}])
	tree.root.add_child(c)
	track(c)
	c._try_open()
	assert_true(c.is_opened(), "El contenidor s'ha obert")
	assert_eq(fake_hud.open_calls, 1, "En obrir-lo s'ha de demanar la pantalla de botí")
	assert_true(fake_hud.opened_source == c, "La pantalla rep el contenidor com a font")
	assert_eq(GameState.inventory.slot_count(), 0,
		"Obrir el contenidor no ha d'agafar res automàticament")
	assert_eq(c.loot_entries().size(), 1, "El botí continua dins del contenidor")
	assert_eq(int(c.loot_entries()[0].count), 2, "La pila sencera hi segueix")
	fake_hud.get_parent().remove_child(fake_hud)
	fake_hud.free()


func test_loot_put_merges_and_take_is_selective() -> void:
	var c := _make_container([
		{"id": &"banda_medicinal", "count": 3},
		{"id": &"cargols", "count": 2},
	])
	assert_true(c.loot_put({"id": &"banda_medicinal", "count": 2}))
	var entries := c.loot_entries()
	assert_eq(entries.size(), 2, "Els apilables del mateix id s'agrupen")
	assert_eq(int(entries[0].count), 5, "S'han sumat les unitats")
	var taken := c.loot_take_at(1, 1)
	assert_eq(StringName(taken.get("id", &"")), &"cargols")
	assert_eq(int(taken.get("count", 0)), 1)
	entries = c.loot_entries()
	assert_eq(int(entries[1].count), 1, "Només se n'ha tret una unitat")
	var all_taken := c.loot_take_at(1, 99)
	assert_eq(int(all_taken.get("count", 0)), 1)
	assert_eq(c.loot_entries().size(), 1, "L'entrada buida s'elimina")


func test_container_persistence_restores_remaining_and_deposited() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var id := &"prova_contenidor_selectiu_1"
	var c1 := _make_container([{"id": &"banda_medicinal", "count": 3}], true, id)
	tree.root.add_child(c1)
	track(c1)
	c1.loot_take_at(0, 1)
	c1.loot_put({"id": &"ferralla", "count": 2})
	var c2 := _make_container([], true, id)
	tree.root.add_child(c2)
	track(c2)
	var entries := c2.loot_entries()
	assert_eq(entries.size(), 2, "Es restaura el que quedava i el que s'hi va deixar")
	var bandages := 0
	var scrap := 0
	for e in entries:
		if StringName(e.id) == &"banda_medicinal":
			bandages = int(e.count)
		elif StringName(e.id) == &"ferralla":
			scrap = int(e.count)
	assert_eq(bandages, 2, "Queden les 2 bandes que no es van agafar")
	assert_eq(scrap, 2, "La ferralla deixada dins també es conserva")


# --- Pantalla de botí --------------------------------------------------------

func test_loot_screen_transfers_only_selected_and_deposits() -> void:
	var c := _make_container([
		{"id": &"banda_medicinal", "count": 3},
		{"id": &"cargols", "count": 2},
	])
	var screen := _open_screen(c)
	var moved := screen._transfer_source_to_inventory(0, 1)
	assert_eq(moved, 1, "Es pot agafar només una unitat de la pila")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 1)
	assert_eq(c.loot_entries().size(), 2, "L'altre objecte es queda dins")
	screen._refresh()
	# Ara deixem la banda agafada de tornada al contenidor des de l'inventari.
	var back := screen._transfer_inventory_to_source(0)
	assert_eq(back, 1, "El jugador pot deixar coses al contenidor")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 0)
	assert_eq(c.loot_entries().size(), 2, "Els cargols continuen dins")
	var band_count := 0
	for e in c.loot_entries():
		if StringName(e.id) == &"banda_medicinal":
			band_count = int(e.count)
	assert_eq(band_count, 3, "Les bandes s'han tornat a agrupar fins a 3")


func test_loot_screen_rows_work_with_mouse_click() -> void:
	var c := _make_container([
		{"id": &"bateria", "count": 2},
		{"id": &"plastic", "count": 1},
	])
	var screen := _open_screen(c)
	assert_gt(screen._source_list.get_child_count(), 0, "La llista del contenidor té files")
	var row := screen._source_list.get_child(0) as Button
	assert_true(row != null, "La fila és un botó clicable")
	row.pressed.emit()
	assert_true(screen._dialog.is_open(), "Amb 2 unitats s'obre el diàleg de quantitat")
	assert_eq(GameState.inventory.count_of(&"bateria"), 0,
		"Encara no s'ha agafat res fins que no es confirma la quantitat")
	screen._dialog.apply_fraction(1.0)
	screen._dialog.confirm()
	assert_eq(GameState.inventory.count_of(&"bateria"), 2,
		"Triar TOT agafa la pila sencera")
	assert_eq(c.loot_entries().size(), 1, "L'altre objecte continua al contenidor")
	assert_eq(StringName(c.loot_entries()[0].id), &"plastic")
	# Ara la fila de l'inventari el deixa de tornada (també demana quantitat).
	var inv_row := screen._inventory_list.get_child(0) as Button
	assert_true(inv_row != null, "La llista de l'inventari també té files")
	inv_row.pressed.emit()
	assert_true(screen._dialog.is_open(), "En deixar 2 unitats també es pregunta quantes")
	screen._dialog.apply_fraction(1.0)
	screen._dialog.confirm()
	assert_eq(GameState.inventory.count_of(&"bateria"), 0,
		"Triar TOT deixa tota la pila al contenidor")
	assert_eq(c.loot_entries().size(), 2, "La bateria torna a ser dins")
	screen.queue_free()


func test_quantity_dialog_quick_one_and_typed_number() -> void:
	var c := _make_container([{"id": &"banda_medicinal", "count": 5}])
	var screen := _open_screen(c)
	screen._on_source_row_pressed(0)
	assert_true(screen._dialog.is_open())
	assert_eq(screen._dialog.max_count(), 5, "El màxim és el que hi ha disponible")
	# Botó ràpid «1».
	screen._dialog.apply_count(1)
	assert_eq(screen._dialog.chosen_count(), 1, "El botó ràpid 1 tria una unitat")
	screen._dialog.confirm()
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 1)
	assert_eq(int(c.loot_entries()[0].count), 4)
	# Número escrit a mà: 3 de les 4 que queden.
	screen._on_source_row_pressed(0)
	assert_true(screen._dialog.is_open())
	screen._dialog._count_input.text = "3"
	assert_eq(screen._dialog.chosen_count(), 3, "Es pot escriure el número exacte")
	screen._dialog.confirm()
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 4)
	assert_eq(int(c.loot_entries()[0].count), 1)
	# L'última unitat no pregunta res (només n'hi ha una).
	screen._on_source_row_pressed(0)
	assert_false(screen._dialog.is_open(), "Amb una sola unitat no cal preguntar")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 5)
	assert_true(c.loot_entries().is_empty())
	screen.queue_free()


func test_quantity_dialog_cancel_leaves_item_untouched() -> void:
	var c := _make_container([{"id": &"bateria", "count": 3}])
	var screen := _open_screen(c)
	screen._on_source_row_pressed(0)
	assert_true(screen._dialog.is_open())
	screen._dialog.cancel()
	assert_false(screen._dialog.is_open())
	assert_eq(GameState.inventory.count_of(&"bateria"), 0, "Cancel·lar no agafa res")
	assert_eq(int(c.loot_entries()[0].count), 3)
	screen.queue_free()


func test_nearby_containers_are_grouped_with_separators() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var fake_hud := FakeHud.new()
	fake_hud.add_to_group("hud")
	tree.root.add_child(fake_hud)
	track(fake_hud)
	var c1 := _make_container([{"id": &"plastic", "count": 1}])
	c1.position = Vector3(200.0, 0.0, 200.0)
	var c2 := _make_container([{"id": &"cargols", "count": 1}])
	c2.kind = LootContainer.Kind.CAIXA
	c2.hide_visual = true
	c2.position = Vector3(200.9, 0.0, 200.0)
	var c3 := _make_container([{"id": &"ferralla", "count": 1}])
	c3.position = Vector3(210.0, 0.0, 200.0)
	tree.root.add_child(c1)
	tree.root.add_child(c2)
	tree.root.add_child(c3)
	track(c1)
	track(c2)
	track(c3)
	assert_eq(c1.collect_nearby_loot_sources().size(), 2,
		"Els dos contenidors propers formen un sol grup")
	c1._try_open()
	assert_eq(fake_hud.open_calls, 1)
	assert_eq(fake_hud.opened_sources.size(), 2, "S'obren tots dos contenidors propers junts")
	assert_true(fake_hud.opened_sources.has(c1) and fake_hud.opened_sources.has(c2))
	assert_false(c3.is_opened(), "El contenidor llunyà no s'obre")
	assert_eq(c3.loot_entries().size(), 1, "El botí del contenidor llunyà queda intacte")
	var screen := _open_screen_group(fake_hud.opened_sources)
	assert_eq(screen._groups.size(), 2, "Hi ha una secció per a cada contenidor")
	assert_eq(screen._entries.size(), 2, "Les entrades de tots dos s'ajunten a la llista")
	var labels: Array[String] = []
	for child in screen._source_list.get_children():
		if child is Label:
			labels.append((child as Label).text)
	assert_true(labels.has("[PAPERERA]"), "Apareix el nom del primer contenidor")
	assert_true(labels.has("[CAIXA]"), "Apareix el nom del segon contenidor")
	# L'entrada del segon contenidor (cargols) s'agafa del seu contenidor real.
	var screws_idx := -1
	for i in range(screen._entries.size()):
		if StringName(screen._entries[i].id) == &"cargols":
			screws_idx = i
	assert_true(screws_idx >= 0)
	screen._on_source_row_pressed(screws_idx)
	assert_eq(GameState.inventory.count_of(&"cargols"), 1)
	assert_true(c2.loot_entries().is_empty(), "Els cargols surten del segon contenidor")
	assert_eq(int(c1.loot_entries()[0].count), 1, "El primer contenidor queda intacte")
	screen.queue_free()
	fake_hud.get_parent().remove_child(fake_hud)
	fake_hud.free()


func test_take_all_collects_from_all_grouped_containers() -> void:
	var c1 := _make_container([
		{"id": &"banda_medicinal", "count": 2},
		{"id": &"plastic", "count": 1},
	])
	var c2 := _make_container([
		{"id": &"cargols", "count": 3},
	])
	var screen := _open_screen_group([c1, c2])
	assert_eq(screen._groups.size(), 2)
	var moved := screen.take_all()
	assert_eq(moved, 6, "Agafar-ho tot mou les unitats de tots dos contenidors")
	assert_true(c1.loot_entries().is_empty(), "El primer contenidor queda buit")
	assert_true(c2.loot_entries().is_empty(), "El segon contenidor també queda buit")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 2)
	assert_eq(GameState.inventory.count_of(&"plastic"), 1)
	assert_eq(GameState.inventory.count_of(&"cargols"), 3)
	screen.queue_free()


func test_loot_screen_take_all_and_weight_limit() -> void:
	var c := _make_container([
		{"id": &"banda_medicinal", "count": 2},
		{"id": &"cargols", "count": 3},
	])
	var screen := _open_screen(c)
	var old_max := GameState.inventory.max_weight
	GameState.inventory.max_weight = GameState.inventory.total_weight()
	var none := screen.take_all()
	assert_eq(none, 0, "Sense pes lliure no s'agafa res")
	assert_eq(c.loot_entries().size(), 2, "El botí queda intacte si l'inventari és ple")
	GameState.inventory.max_weight = old_max
	var moved := screen.take_all()
	assert_eq(moved, 5, "Agafar-ho tot mou totes les unitats")
	assert_true(c.loot_entries().is_empty(), "El contenidor queda buit")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 2)
	assert_eq(GameState.inventory.count_of(&"cargols"), 3)
	assert_eq(screen.take_all(), 0, "Un contenidor buit no mou res")
	screen.queue_free()


func test_loot_screen_keyboard_moves_selected_and_closes() -> void:
	var c := _make_container([{"id": &"plastic", "count": 1}])
	var screen := _open_screen(c)
	var event := InputEventKey.new()
	event.keycode = KEY_E
	event.pressed = true
	screen._unhandled_input(event)
	assert_eq(GameState.inventory.count_of(&"plastic"), 1,
		"[E] mou la selecció de la font a l'inventari")
	# Canviem a la columna de l'inventari i tornem a prémer E.
	var tab := InputEventKey.new()
	tab.keycode = KEY_TAB
	tab.pressed = true
	screen._unhandled_input(tab)
	var e2 := InputEventKey.new()
	e2.keycode = KEY_E
	e2.pressed = true
	screen._unhandled_input(e2)
	assert_eq(GameState.inventory.count_of(&"plastic"), 0,
		"[E] a la columna de l'inventari deixa l'objecte a dins")
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	screen._unhandled_input(esc)
	assert_false(screen.visible, "[Esc] tanca la pantalla de botí")
	screen.queue_free()


# --- Cadàvers -----------------------------------------------------------------

func test_enemy_death_creates_lootable_corpse() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var enemy := Enemy.new()
	enemy.setup("Sentinella de prova", 20.0, 0.0, Attribute.ROVELL, 0, 0)
	tree.root.add_child(enemy)
	track(enemy)
	enemy.global_position = Vector3(100.0, 0.0, 100.0)
	enemy.take_damage(Attribute.ROVELL, 999.0)
	enemy.become_corpse()
	var corpse := enemy.corpse_loot()
	assert_true(corpse != null, "El cadàver ha de tenir una zona de saqueig")
	if corpse != null:
		assert_true(corpse is CorpseLoot)
		assert_eq(corpse._interact_verb(), "Escorcollar [E]")
		assert_contains(corpse.loot_title(), "SENTINELLA DE PROVA")
		corpse.loot_put({"id": &"cargols", "count": 1})
		var has_screws := false
		for e in corpse.loot_entries():
			if StringName(e.id) == &"cargols" and int(e.count) >= 1:
				has_screws = true
		assert_true(has_screws, "El botí deixat al cadàver s'hi pot consultar")


func test_npc_death_creates_lootable_corpse() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var npc := NPC.new()
	npc.model_id = &"vip_magnat"
	npc.display_name = "Convidat de prova"
	tree.root.add_child(npc)
	track(npc)
	npc.global_position = Vector3(105.0, 0.0, 105.0)
	npc.die(false)
	var corpse := npc.corpse_loot()
	assert_true(corpse != null, "En morir una persona també deixa cadàver saquejable")
	if corpse != null:
		assert_eq(corpse._interact_verb(), "Escorcollar [E]")
		assert_contains(corpse.loot_title(), "CONVIDAT DE PROVA")


func test_persistent_dog_corpse_loot_survives_reload() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var id := &"gos_prova_corpsa_1"
	var dog := MutantDog.new()
	dog.persistent_id = id
	dog.setup("Gos mutant", 20.0, 0.0, Attribute.VIOLENCIA, 0, 0)
	tree.root.add_child(dog)
	track(dog)
	dog.global_position = Vector3(110.0, 0.0, 110.0)
	dog.take_damage(Attribute.VIOLENCIA, 999.0)
	dog.become_corpse()
	var corpse := dog.corpse_loot()
	assert_true(corpse != null)
	if corpse != null:
		corpse.loot_put({"id": &"banda_medicinal", "count": 2})
		corpse.persist_now()
	var dog2 := MutantDog.new()
	dog2.persistent_id = id
	dog2.spawn_as_corpse = true
	dog2.display_name = "Gos mutant"
	dog2.position = Vector3(110.0, 0.0, 110.0)
	tree.root.add_child(dog2)
	track(dog2)
	var corpse2 := dog2.corpse_loot()
	assert_true(corpse2 != null, "El cadàver persistent es reconstrueix amb la seva zona de botí")
	if corpse2 != null:
		var found_bandage := false
		for e in corpse2.loot_entries():
			if StringName(e.id) == &"banda_medicinal" and int(e.count) == 2:
				found_bandage = true
		assert_true(found_bandage, "El botí deixat al cadàver es conserva entre escenes")
