@tool
extends McpTestSuite
## Proves del saqueig ràpid (`QuickLoot`): llista compacta sense modal, clic
## per agafar la pila sencera, Maj+clic per agafar-ho tot, límit de pes,
## Vaines directes al saldo, teclat i pas a la interfície completa ([Tab]).

const QuickLootScript := preload("res://scripts/quick_loot.gd")


class FakeQuickHud extends Node:
	var opened_source: Object = null
	var opened_sources: Array = []
	var open_calls := 0

	func open_quick_loot(source: Object) -> bool:
		opened_source = source
		opened_sources = [source]
		open_calls += 1
		return true

	func open_quick_loot_group(sources: Array) -> bool:
		opened_source = sources[0] if not sources.is_empty() else null
		opened_sources = sources.duplicate()
		open_calls += 1
		return true


func suite_name() -> String:
	return "quick_loot"


func setup() -> void:
	GameState.inventory.clear(true)
	GameState.inventory.max_weight = 100.0
	GameState.looted_items.clear()
	GameState.clear_modals()


func teardown() -> void:
	GameState.inventory.clear(true)
	GameState.inventory.max_weight = 100.0
	GameState.looted_items.clear()
	GameState.clear_modals()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _make_container(
	entries: Array = [],
	persist := false,
	id: StringName = &"",
	kind: LootContainer.Kind = LootContainer.Kind.PAPERERA,
) -> LootContainer:
	var c := LootContainer.new()
	c.kind = kind
	c.hide_visual = true
	c.persist_state = persist
	c.persistent_id = id
	c.empty_chance = 0.0
	c.loot_table = ItemDB.loot_pool()
	c.initial_entries = entries.duplicate(true)
	if not entries.is_empty():
		c._rolled = entries.duplicate(true)
		c._loot_rolled = true
	return c


func _open_quick(sources: Array):
	var tree := Engine.get_main_loop() as SceneTree
	var quick = QuickLootScript.new()
	tree.root.add_child(quick)
	track(quick)
	if sources.size() == 1:
		quick.open_for(sources[0])
	else:
		quick.open_for_group(sources)
	return quick


func _key(keycode: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	return event


func _wheel(button: MouseButton) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = true
	return event


# --- Clic ràpid ---------------------------------------------------------------

func test_quick_loot_click_takes_whole_stack_without_dialog() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var c := _make_container([
		{"id": &"banda_medicinal", "count": 3},
		{"id": &"cargols", "count": 2},
	])
	tree.root.add_child(c)
	track(c)
	var quick = _open_quick([c])
	assert_true(quick.is_open(), "La llista ràpida s'ha obert")
	assert_false(GameState.modal_open, "El saqueig ràpid no ha d'obrir cap modal")
	quick._on_row_pressed(0, false)
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 3,
		"Un clic agafa tota la pila de cop, sense diàleg de quantitat")
	assert_eq(c.loot_entries().size(), 1, "L'altre objecte continua dins")
	assert_true(quick.is_open(), "La llista continua oberta mentre quedi botí")
	quick._on_row_pressed(0, false)
	assert_eq(GameState.inventory.count_of(&"cargols"), 2)
	assert_true(c.loot_entries().is_empty(), "El contenidor queda buit")
	assert_false(quick.is_open(), "En buidar-lo, la llista es tanca sola")
	assert_false(GameState.modal_open, "Tancar la llista no deixa cap modal obert")


func test_quick_loot_shift_click_takes_all_from_group() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var c1 := _make_container([
		{"id": &"banda_medicinal", "count": 2},
		{"id": &"plastic", "count": 1},
	])
	var c2 := _make_container([
		{"id": &"cargols", "count": 3},
	], false, &"", LootContainer.Kind.CAIXA)
	tree.root.add_child(c1)
	tree.root.add_child(c2)
	track(c1)
	track(c2)
	var quick = _open_quick([c1, c2])
	assert_eq(quick._entries.size(), 3, "S'ajunten les entrades de totes dues fonts")
	assert_contains(quick._title_label.text, "2 CONTENIDORS",
		"El títol indica que hi ha diverses fonts")
	# Maj+clic sobre qualsevol fila agafa tot el botí de totes les fonts.
	quick._on_row_pressed(0, true)
	assert_true(c1.loot_entries().is_empty(), "La primera font queda buida")
	assert_true(c2.loot_entries().is_empty(), "La segona font també queda buida")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 2)
	assert_eq(GameState.inventory.count_of(&"plastic"), 1)
	assert_eq(GameState.inventory.count_of(&"cargols"), 3)
	assert_false(quick.is_open(), "Després d'agafar-ho tot, la llista es tanca")


func test_quick_loot_take_all_respects_weight_limit() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var c := _make_container([
		{"id": &"banda_medicinal", "count": 2},
		{"id": &"cargols", "count": 3},
	])
	tree.root.add_child(c)
	track(c)
	var quick = _open_quick([c])
	var old_max := GameState.inventory.max_weight
	GameState.inventory.max_weight = GameState.inventory.total_weight()
	var none := quick.take_all()
	assert_eq(none, 0, "Sense pes lliure no s'agafa res")
	assert_eq(c.loot_entries().size(), 2, "El botí queda intacte si no hi cap")
	assert_true(quick.is_open(), "La llista resta oberta per avisar de l'inventari ple")
	assert_contains(quick._status_label.text, "ple", "Avisa que l'inventari és ple")
	GameState.inventory.max_weight = old_max
	var moved := quick.take_all()
	assert_eq(moved, 5, "Agafar-ho tot mou totes les unitats")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 2)
	assert_eq(GameState.inventory.count_of(&"cargols"), 3)
	assert_true(c.loot_entries().is_empty(), "El contenidor queda buit")
	assert_false(quick.is_open(), "En buidar-lo, la llista es tanca")


func test_quick_loot_vaines_go_directly_to_balance() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var c := _make_container([
		{"id": ItemDB.VAINES_ITEM_ID, "count": 9},
	])
	tree.root.add_child(c)
	track(c)
	var quick = _open_quick([c])
	var old_max := GameState.inventory.max_weight
	GameState.inventory.max_weight = 0.0
	var moved := quick.take_selected()
	GameState.inventory.max_weight = old_max
	assert_eq(moved, 9, "S'han d'agafar les 9 Vaines")
	assert_eq(GameState.inventory.vaines, 9, "Les Vaines se sumen directament al saldo")
	assert_eq(GameState.inventory.count_of(ItemDB.VAINES_ITEM_ID), 0,
		"Les Vaines no ocupen cap espai de l'inventari")
	assert_true(c.loot_entries().is_empty(), "Les Vaines desapareixen del contenidor")
	assert_false(quick.is_open(), "La llista es tanca en quedar buida")


# --- Teclat i transicions ----------------------------------------------------

func test_quick_loot_centered_taller_and_wheel_moves_selection() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var pool: Array = ItemDB.loot_pool()
	var entries: Array = []
	for i in range(12):
		entries.append({"id": pool[i % pool.size()], "count": 1})
	var c := _make_container(entries)
	tree.root.add_child(c)
	track(c)
	var quick = _open_quick([c])
	assert_true(quick._panel.get_parent() is CenterContainer,
		"El panell ràpid surt centrat a la pantalla")
	assert_eq(quick._scroll.vertical_scroll_mode, ScrollContainer.SCROLL_MODE_AUTO,
		"La llista té scroll vertical quan hi ha més files de les visibles")
	assert_gt(quick._scroll.custom_minimum_size.y, 300.0,
		"El panell és més alt verticalment per ensenyar més files")
	quick._input(_wheel(MOUSE_BUTTON_WHEEL_DOWN))
	assert_eq(quick._selected, 1, "La roda avall baixa a la fila següent")
	quick._input(_wheel(MOUSE_BUTTON_WHEEL_DOWN))
	assert_eq(quick._selected, 2, "La roda segueix baixant entre els objectes")
	quick._input(_wheel(MOUSE_BUTTON_WHEEL_UP))
	assert_eq(quick._selected, 1, "La roda amunt torna a la fila anterior")
	assert_true(quick.is_open(), "Moure la roda no agafa ni tanca res")
	# Amb poques files el panell manté una alçada mínima més gran.
	var c2 := _make_container([{"id": &"plastic", "count": 1}])
	tree.root.add_child(c2)
	track(c2)
	var quick2 = _open_quick([c2])
	assert_gt(quick2._scroll.custom_minimum_size.y, 120.0,
		"Fins i tot amb un sol objecte el panell té una alçada còmoda")
	quick.close()
	quick2.close()


func test_quick_loot_keyboard_selects_and_takes() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var c := _make_container([
		{"id": &"banda_medicinal", "count": 1},
		{"id": &"plastic", "count": 1},
	])
	tree.root.add_child(c)
	track(c)
	var quick = _open_quick([c])
	quick._input(_key(KEY_DOWN))
	assert_eq(quick._selected, 1, "[↓] mou la selecció a la segona entrada")
	quick._input(_key(KEY_E))
	assert_eq(GameState.inventory.count_of(&"plastic"), 1, "[E] agafa la selecció")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 0,
		"El que no estava seleccionat no s'ha tocat")
	assert_true(quick.is_open(), "Encara queda una entrada")
	quick._input(_key(KEY_UP))
	quick._input(_key(KEY_F))
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 1,
		"[F] agafa tot el que queda")
	assert_false(quick.is_open(), "En buidar el botí es tanca")


func test_quick_loot_tab_requests_full_interface_and_esc_closes() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var c := _make_container([{"id": &"plastic", "count": 1}])
	tree.root.add_child(c)
	track(c)
	var quick = _open_quick([c])
	var received: Array = []
	quick.full_interface_requested.connect(func(sources: Array) -> void:
		received.append(sources)
	)
	quick._input(_key(KEY_TAB))
	assert_eq(received.size(), 1, "[Tab] demana la interfície completa")
	assert_eq((received[0] as Array).size(), 1, "Hi passa les fonts obertes")
	assert_true((received[0] as Array).has(c))
	assert_false(quick.is_open(), "La llista ràpida es tanca en passar a la interfície")
	# Tornem a obrir i comprovem que [Esc] tanca sense tocar el botí.
	var quick2 = _open_quick([c])
	quick2._input(_key(KEY_ESCAPE))
	assert_false(quick2.is_open(), "[Esc] tanca la llista ràpida")
	assert_eq(c.loot_entries().size(), 1, "Tancar no agafa res")


func test_quick_loot_closes_when_player_moves_away() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var c := _make_container([{"id": &"plastic", "count": 1}])
	c.position = Vector3(300.0, 0.0, 300.0)
	tree.root.add_child(c)
	track(c)
	var player := Node3D.new()
	player.add_to_group("player")
	player.position = Vector3(300.0, 0.0, 301.0)
	tree.root.add_child(player)
	track(player)
	var quick = _open_quick([c])
	quick._process(0.1)
	assert_true(quick.is_open(), "A prop del contenidor la llista continua oberta")
	player.position = Vector3(320.0, 0.0, 320.0)
	quick._process(0.1)
	assert_false(quick.is_open(), "Si el jugador s'allunya, la llista es tanca sola")
	assert_eq(c.loot_entries().size(), 1, "El botí continua dins del contenidor")


func test_quick_loot_closes_if_modal_opens() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var c := _make_container([{"id": &"plastic", "count": 1}])
	tree.root.add_child(c)
	track(c)
	var quick = _open_quick([c])
	GameState.push_modal(&"prova")
	quick._process(0.1)
	assert_false(quick.is_open(), "Si s'obre un modal, la llista ràpida es tanca")
	GameState.pop_modal(&"prova")


# --- Integració amb contenidors i pantalla completa --------------------------

func test_container_opens_quick_loot_when_hud_supports_it() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	# Aïllem la prova d'altres HUD que hagin quedat vius en suites anteriors.
	var other_huds: Array = []
	for node in tree.get_nodes_in_group("hud"):
		other_huds.append(node)
		node.remove_from_group("hud")
	var fake_hud := FakeQuickHud.new()
	fake_hud.add_to_group("hud")
	tree.root.add_child(fake_hud)
	track(fake_hud)
	var c1 := _make_container([{"id": &"plastic", "count": 1}])
	c1.position = Vector3(200.0, 0.0, 200.0)
	var c2 := _make_container([{"id": &"cargols", "count": 1}])
	c2.position = Vector3(200.9, 0.0, 200.0)
	tree.root.add_child(c1)
	tree.root.add_child(c2)
	track(c1)
	track(c2)
	c1._try_open()
	assert_eq(fake_hud.open_calls, 1, "S'ha demanat el saqueig ràpid del HUD")
	assert_eq(fake_hud.opened_sources.size(), 2,
		"Els contenidors propers s'obren junts a la llista ràpida")
	assert_true(fake_hud.opened_sources.has(c1) and fake_hud.opened_sources.has(c2))
	assert_eq(GameState.inventory.slot_count(), 0,
		"Obrir el contenidor no agafa res automàticament")
	assert_true(fake_hud.get_parent() != null)
	fake_hud.get_parent().remove_child(fake_hud)
	fake_hud.free()
	for node in other_huds:
		if is_instance_valid(node):
			node.add_to_group("hud")


func test_loot_screen_shift_click_takes_all() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var c1 := _make_container([
		{"id": &"banda_medicinal", "count": 2},
		{"id": &"plastic", "count": 1},
	])
	var c2 := _make_container([{"id": &"cargols", "count": 3}])
	tree.root.add_child(c1)
	tree.root.add_child(c2)
	track(c1)
	track(c2)
	var screen := LootScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open_for_group([c1, c2])
	screen._on_source_row_pressed(0, true)
	assert_true(c1.loot_entries().is_empty() and c2.loot_entries().is_empty(),
		"Maj+clic a la pantalla completa també agafa tot el botí")
	assert_eq(GameState.inventory.count_of(&"banda_medicinal"), 2)
	assert_eq(GameState.inventory.count_of(&"plastic"), 1)
	assert_eq(GameState.inventory.count_of(&"cargols"), 3)
	screen.queue_free()
