@tool
extends McpTestSuite
## Proves de la interfície de construcció: catàleg (`BuildScreen`) i informació
## en pantalla (`BuildOverlay`).

const BED := &"raso/bed"
const CHAIR := &"raso/armchair"

var _chosen: Array[StringName] = []
var _closed := 0


func suite_name() -> String:
	return "build_ui"


func setup() -> void:
	_chosen.clear()
	_closed = 0
	GameState.building.clear()
	GameState.cheat_free_build = false
	GameState.inventory.clear(true)


func teardown() -> void:
	GameState.building.clear()
	GameState.cheat_free_build = false
	GameState.inventory.clear(true)


func _root() -> Window:
	return (Engine.get_main_loop() as SceneTree).root


func _make_zone() -> BuildZone:
	var zone := BuildZone.create(_root(), {
		"id": &"prova_ui", "title": "Habitació 6", "pos": Vector3.ZERO,
		"size": Vector3(6.7, 3.9, 10.7), "defaults": [{"id": BED, "pos": Vector3.ZERO}],
	})
	track(zone)
	return zone


func _open_screen(zone: BuildZone) -> BuildScreen:
	var screen := BuildScreen.new()
	_root().add_child(screen)
	track(screen)
	screen.piece_chosen.connect(func(id: StringName) -> void: _chosen.append(id))
	screen.closed.connect(func() -> void: _closed += 1)
	screen.open_for(zone)
	# Les proves premen tecles al mateix fotograma que obren el catàleg.
	screen._opened_frame = -1
	return screen


func _overlay() -> BuildOverlay:
	var overlay := BuildOverlay.new()
	_root().add_child(overlay)
	track(overlay)
	return overlay


func _press(screen: BuildScreen, code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	screen._input(event)


func _press_pad(screen: BuildScreen, button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	screen._input(event)


func _pay_for(id: StringName) -> void:
	var price := BuildCosts.cost(id)
	for item in price:
		GameState.force_add_item(ItemDB.by_id(item), int(price[item]))


func _search(screen: BuildScreen, text: String) -> void:
	screen._search.text = text
	screen._on_search_changed(text)


# --- Catàleg ---------------------------------------------------------------------

func test_opens_with_every_piece_and_few_cards() -> void:
	var screen := _open_screen(_make_zone())
	assert_true(screen.visible, "El catàleg s'ha d'obrir")
	assert_contains(screen._title.text, "Habitació 6", "Ha de dir a quina zona es construeix")
	assert_eq(screen._grid.ids.size(), BuildCatalog.ids().size(), "TOT ha d'ensenyar totes les peces")
	assert_true(screen._grid._cards.size() <= 20, "Les targetes es reaprofiten: no n'hi ha una per peça")
	assert_eq(screen._detail._name.text, BuildCatalog.entry(screen._grid.selected)["name"],
		"El detall ha de ser el de la peça triada")


func test_categories_filter_the_grid() -> void:
	var screen := _open_screen(_make_zone())
	for category in BuildCatalog.categories():
		screen._set_category(category["id"])
		assert_eq(screen._grid.ids, BuildCatalog.in_category(category["id"]),
			"%s ha d'ensenyar només les seves peces" % category["label"])
	screen._set_category(BuildScreen.ALL)
	_press(screen, KEY_TAB)
	assert_eq(screen._category, BuildScreen.STORED, "Tab passa a la categoria següent")
	_press_pad(screen, JOY_BUTTON_LEFT_SHOULDER)
	assert_eq(screen._category, BuildScreen.ALL, "LB torna a l'anterior")


func test_search_ignores_accents_and_case() -> void:
	var screen := _open_screen(_make_zone())
	var piece_name := String(BuildCatalog.entry(BED)["name"])
	_search(screen, MenuStyle.search_key(piece_name).to_upper())
	assert_true(screen._grid.ids.has(BED), "La cerca ha de trobar «%s»" % piece_name)
	assert_true(screen._grid.ids.size() < BuildCatalog.ids().size(), "La cerca ha de filtrar")
	_search(screen, "zzzz")
	assert_true(screen._grid.ids.is_empty(), "Sense resultats, la quadrícula queda buida")
	assert_true(screen._grid._empty.visible, "Sense resultats s'ha de dir")
	assert_true(screen._detail._button.disabled, "Sense peça no es pot col·locar res")
	assert_false(screen.choose(screen._grid.selected), "Sense peça no se'n pot triar cap")


func test_remembers_category_search_and_selection() -> void:
	var zone := _make_zone()
	var screen := _open_screen(zone)
	var category: StringName = BuildCatalog.entry(CHAIR)["category"]
	screen._set_category(category)
	screen._grid.select(CHAIR)
	screen.close()
	screen.open_for(zone)
	assert_eq(screen._category, category, "Ha de recordar la categoria")
	assert_eq(screen._grid.selected, CHAIR, "Ha de recordar la peça")


func test_stored_tab_offers_free_pieces() -> void:
	var zone := _make_zone()
	var screen := _open_screen(zone)
	screen._set_category(BuildScreen.STORED)
	assert_true(screen._grid.ids.is_empty(), "El magatzem comença buit")
	screen.close()
	GameState.building.store(zone.id, CHAIR)
	GameState.building.store(zone.id, CHAIR)
	screen.open_for(zone)
	assert_eq(screen._grid.ids, [CHAIR] as Array[StringName], "Només el que hi ha desat")
	assert_eq(screen._grid._cards[0]._badge.text, "×2", "La targeta diu quantes n'hi ha")
	assert_true(screen._detail._stored.visible, "El detall diu que és gratis")
	assert_true(screen.choose(CHAIR), "Una peça desada es pot posar sense materials")


func test_blocked_piece_can_be_seen_but_not_chosen() -> void:
	var screen := _open_screen(_make_zone())
	screen._grid.select(CHAIR)
	assert_true(screen._detail._button.disabled, "Sense materials el botó ha d'estar apagat")
	assert_contains(screen._detail._reason.text, "materials", "Ha de dir per què no es pot")
	_press(screen, KEY_ENTER)
	assert_true(screen.visible, "El catàleg no es tanca si no es pot construir")
	assert_true(_chosen.is_empty(), "No s'ha d'avisar de cap peça")
	for row in screen._detail._cost.get_children():
		assert_contains((row.get_child(0) as Label).text, "✗", "El que falta es marca amb un signe")


func test_choosing_emits_only_piece_chosen() -> void:
	_pay_for(CHAIR)
	var screen := _open_screen(_make_zone())
	screen._grid.select(CHAIR)
	assert_false(screen._detail._button.disabled, "Amb materials es pot col·locar")
	_press(screen, KEY_ENTER)
	assert_eq(_chosen, [CHAIR] as Array[StringName], "Ha d'avisar de la peça triada")
	assert_eq(_closed, 0, "Triar una peça no és tancar")
	assert_false(screen.visible, "En triar s'amaga")


func test_double_click_and_free_cheat() -> void:
	GameState.cheat_free_build = true
	var screen := _open_screen(_make_zone())
	assert_contains((screen._detail._cost.get_child(0) as Label).text, "trampa", "Ha de dir que és gratis")
	var card = screen._grid._cards[1]
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	card._gui_input(click)
	assert_eq(screen._grid.selected, card.id, "Un clic tria la peça")
	assert_true(_chosen.is_empty(), "Un clic no la col·loca")
	click.double_click = true
	card._gui_input(click)
	assert_eq(_chosen, [card.id] as Array[StringName], "Dos clics la col·loquen")


func test_arrows_move_and_scroll() -> void:
	var screen := _open_screen(_make_zone())
	var ids := screen._grid.ids
	_press(screen, KEY_RIGHT)
	assert_eq(screen._grid.selected, ids[1], "La fletxa dreta passa a la següent")
	_press(screen, KEY_DOWN)
	assert_eq(screen._grid.selected, ids[1 + screen._grid.COLUMNS], "La fletxa avall baixa una fila")
	_press_pad(screen, JOY_BUTTON_DPAD_UP)
	assert_eq(screen._grid.selected, ids[1], "La creu fa el mateix")
	for i in range(ids.size()):
		_press(screen, KEY_DOWN)
	assert_true(ids.find(screen._grid.selected) >= ids.size() - screen._grid.COLUMNS,
		"No es pot sortir de l'última fila")


func test_typing_does_not_trigger_shortcuts() -> void:
	_pay_for(CHAIR)
	var screen := _open_screen(_make_zone())
	screen._grid.select(CHAIR)
	_press(screen, KEY_F)
	assert_true(screen._search.has_focus(), "F porta a la cerca")
	_press(screen, KEY_E)
	_press(screen, KEY_Q)
	assert_true(screen.visible and _chosen.is_empty(), "Escrivint, E i Q són lletres")
	_press(screen, KEY_ESCAPE)
	assert_true(screen.visible, "El primer Esc només deixa la cerca")
	_press(screen, KEY_ESCAPE)
	assert_false(screen.visible, "El segon tanca")


func test_close_emits_closed() -> void:
	var zone := _make_zone()
	var screen := _open_screen(zone)
	screen.close()
	assert_false(screen.visible, "S'ha d'amagar")
	assert_eq(_closed, 1, "Ha d'avisar que s'ha tancat")
	screen.open_for(zone)
	screen._opened_frame = -1
	_press_pad(screen, JOY_BUTTON_B)
	assert_eq(_closed, 2, "B també tanca")
	assert_true(_chosen.is_empty(), "Tancar no tria res")


func test_the_opening_key_does_not_close() -> void:
	var zone := _make_zone()
	var screen := _open_screen(zone)
	screen.close()
	screen.open_for(zone)
	_press(screen, KEY_ESCAPE)
	assert_true(screen.visible, "L'esdeveniment que l'obre no l'ha de tancar")


func test_full_zone_is_announced() -> void:
	var zone := _make_zone()
	zone.piece_limit = 1
	var screen := _open_screen(zone)
	assert_contains(screen._limits.text, "PLENA", "La capçalera ha de dir que és plena")
	assert_contains(screen._detail._reason.text, "plena", "I el detall també")


# --- Informació en pantalla --------------------------------------------------------

func test_overlay_browse() -> void:
	var zone := _make_zone()
	var overlay := _overlay()
	overlay.show_browse(zone, null)
	assert_contains(overlay._title.text, "Habitació 6", "Ha de dir la zona")
	assert_contains(overlay._limits.text, "1 / %d" % zone.piece_limit, "Ha de dir el límit de peces")
	assert_contains(overlay._name.text, "catàleg", "Sense peça, diu què s'hi pot fer")
	assert_false(overlay._hints.text.contains("Desmuntar"), "Sense peça no hi ha res per desmuntar")
	overlay.show_browse(zone, zone.pieces()[0], "Buida'l abans")
	assert_eq(overlay._name.text, BuildCatalog.entry(BED)["name"], "Ha de dir la peça")
	assert_contains(overlay._info.text, BuildCosts.describe(BuildCosts.refund(BED)), "I què se'n treu")
	assert_eq(overlay._status.text, "Buida'l abans", "I l'avís")
	assert_contains(overlay._hints.text, "Desmuntar", "I els controls")


func test_overlay_shows_the_reason() -> void:
	var zone := _make_zone()
	var overlay := _overlay()
	overlay.show_placing(zone, CHAIR, false, "Barra el pas", false)
	assert_eq(overlay._status.text, "✗ Barra el pas", "Ha de dir per què no es pot posar")
	assert_contains(overlay._info.text, "Cost", "Una peça nova diu què costa")
	assert_contains(overlay._hints.text, "Quadrícula: no", "Ha de dir si hi ha quadrícula")
	overlay.show_placing(zone, CHAIR, false, "", true)
	assert_contains(overlay._status.text, "✓", "Si es pot posar, també es diu")
	assert_contains(overlay._hints.text, "Quadrícula: sí", "La quadrícula s'actualitza")
	overlay.show_placing(zone, CHAIR, true, "", true)
	assert_false(overlay._info.visible, "Moure una peça no costa res")


func test_overlay_never_takes_the_mouse() -> void:
	var overlay := _overlay()
	for node in overlay.find_children("*", "Control", true, false) + [overlay]:
		assert_eq((node as Control).mouse_filter, Control.MOUSE_FILTER_IGNORE,
			"%s no ha de tocar el ratolí" % node.name)
