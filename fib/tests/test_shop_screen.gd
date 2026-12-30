@tool
extends McpTestSuite
## Proves de la pantalla de botiga (`ShopScreen`) amb la **cistella**:
## el clic esquerre sobre una fila afegeix l'objecte a la cistella (compra o
## venda) però no fa la transacció fins que es confirma amb `E` o el botó.
## També comprova el detall en passar el ratolí i el diàleg de quantitat quan
## hi ha més de `ShopScreen.QUICK_PICK_ABOVE` unitats disponibles.

const VENDOR := &"gasolinera"


func suite_name() -> String:
	return "shop_screen"


func setup() -> void:
	GameState.inventory.clear(true)
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 0)
	ShopManager.reset_all_stock()
	ShopManager.last_reset_day = ShopManager.current_day()


func _open_screen() -> ShopScreen:
	var tree := Engine.get_main_loop() as SceneTree
	var screen := ShopScreen.new()
	tree.root.add_child(screen)
	track(screen)
	screen.open(VENDOR)
	return screen


func _buy_index_of(screen: ShopScreen, item_id: StringName) -> int:
	for i in range(screen._buy_entries.size()):
		if StringName(screen._buy_entries[i].item_id) == item_id:
			return i
	return -1


func _sell_index_of(screen: ShopScreen, item_id: StringName) -> int:
	for i in range(screen._sell_stacks.size()):
		if StringName(screen._sell_stacks[i].def.id) == item_id:
			return i
	return -1


## Fila de la cistella d'un objecte i tipus concrets (les files porten metadades
## perquè ara la llista té capçaleres de grup entremig).
func _cart_row_of(screen: ShopScreen, item_id: StringName, kind: String) -> Button:
	for child in screen._cart_list.get_children():
		if not (child is Button):
			continue
		var row := child as Button
		if not row.has_meta("cart_item_id") or not row.has_meta("cart_kind"):
			continue
		if StringName(row.get_meta("cart_item_id")) == item_id \
				and String(row.get_meta("cart_kind")) == kind:
			return row
	return null


func _press_e(screen: ShopScreen) -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_E
	event.pressed = true
	screen._unhandled_input(event)


# --- Cistella de compra --------------------------------------------------------

func test_left_click_adds_to_cart_without_buying() -> void:
	var screen := _open_screen()
	GameState.add_vaines(100000)
	screen._refresh()

	var idx := _buy_index_of(screen, &"bateria")
	assert_true(idx >= 0, "La bateria ha de ser a l'estoc del venedor")
	if idx < 0:
		return

	var stock_before: int = ShopManager.stock_of(VENDOR, &"bateria")
	var vaines_before: int = GameState.inventory.vaines
	var owned_before: int = GameState.inventory.count_of(&"bateria")
	var row := screen._buy_list.get_child(idx) as Button
	assert_true(row != null, "La fila de compra ha de ser un botó clicable")
	row.pressed.emit()

	assert_eq(screen._cart.count_of(ShopCart.KIND_BUY, &"bateria"), 1,
		"Un clic a COMPRAR ha d'afegir una unitat a la cistella")
	assert_eq(ShopManager.stock_of(VENDOR, &"bateria"), stock_before,
		"El clic no ha de tocar l'estoc del venedor")
	assert_eq(GameState.inventory.count_of(&"bateria"), owned_before,
		"El clic no ha de posar res a l'inventari")
	assert_eq(GameState.inventory.vaines, vaines_before,
		"El clic no ha de descomptar Vaines")
	assert_eq(screen._mode, ShopScreen.Mode.BUY,
		"Afegir a la cistella no ha de canviar el mode actiu")


func test_left_click_adds_to_sell_cart_without_selling() -> void:
	var screen := _open_screen()
	GameState.add_item(ItemDB.bateria(), 2)
	screen._refresh()

	var idx := _sell_index_of(screen, &"bateria")
	assert_true(idx >= 0, "La bateria ha de sortir a la llista de venda")
	if idx < 0:
		return

	var vaines_before: int = GameState.inventory.vaines
	var stock_before: int = ShopManager.stock_of(VENDOR, &"bateria")
	var row := screen._sell_list.get_child(idx) as Button
	assert_true(row != null, "La fila de venda ha de ser un botó clicable")
	row.pressed.emit()

	assert_eq(screen._cart.count_of(ShopCart.KIND_SELL, &"bateria"), 1,
		"Un clic a VENDRE ha d'afegir una unitat a la cistella de venda")
	assert_eq(GameState.inventory.count_of(&"bateria"), 2,
		"El clic no ha de treure res de l'inventari")
	assert_eq(GameState.inventory.vaines, vaines_before,
		"El clic no ha de pagar Vaines")
	assert_eq(ShopManager.stock_of(VENDOR, &"bateria"), stock_before,
		"El clic no ha de tocar l'estoc del venedor")
	assert_eq(screen._mode, ShopScreen.Mode.SELL,
		"Vendre amb el ratolí ha de deixar el mode a VENDRE")


## El preu que es veu, el de la cistella i el que es cobra han de coincidir.
func test_worn_weapon_price_matches_what_is_paid() -> void:
	var screen := _open_screen()
	var gun := ItemDB.by_id(&"pistola_plom")
	GameState.inventory.add_item(gun, 1, 5.0)
	screen._refresh()
	var shown: int = ShopManager.sell_price(VENDOR, gun.id, 5.0)
	screen.request_add(ShopScreen.Mode.SELL, gun.id, 1)
	assert_eq(screen._cart_sell_income(ShopManager), shown)
	screen.confirm_cart()
	assert_eq(GameState.inventory.vaines, shown)
	GameState.add_vaines(1000)
	screen._refresh()
	var before := GameState.inventory.vaines
	screen.request_add(ShopScreen.Mode.BUY, gun.id, 1)
	var cost := screen._cart_buy_cost(ShopManager)
	screen.confirm_cart()
	assert_eq(before - GameState.inventory.vaines, cost)
	assert_eq(GameState.inventory.durability_of(gun.id), 5.0)


# --- Confirmació ----------------------------------------------------------------

func test_confirm_executes_all_cart_transactions() -> void:
	var screen := _open_screen()
	GameState.add_vaines(1000)
	GameState.add_item(ItemDB.ferralla(), 3)
	screen._refresh()
	screen.request_add(ShopScreen.Mode.SELL, &"ferralla", 2)
	screen.request_add(ShopScreen.Mode.BUY, &"cervesa", 1)
	assert_eq(screen._cart.total_units(), 3, "La cistella ha de tenir 3 unitats")

	var vaines_before: int = GameState.inventory.vaines
	var cost: int = ShopManager.buy_price(VENDOR, &"cervesa")
	var income: int = ShopManager.sell_price(VENDOR, &"ferralla") * 2
	var stock_before: int = ShopManager.stock_of(VENDOR, &"cervesa")
	_press_e(screen)

	assert_eq(screen._cart.total_units(), 0,
		"En confirmar, la cistella s'ha de buidar")
	assert_eq(GameState.inventory.count_of(&"cervesa"), 1,
		"La compra confirmada ha d'entrar a l'inventari")
	assert_eq(GameState.inventory.count_of(&"ferralla"), 1,
		"La venda confirmada ha de treure 2 unitats de ferralla")
	assert_eq(ShopManager.stock_of(VENDOR, &"cervesa"), stock_before - 1,
		"La compra confirmada ha de reduir l'estoc del venedor")
	assert_eq(GameState.inventory.vaines, vaines_before + income - cost,
		"La confirmació ha de cobrar les vendes i pagar les compres")


func test_confirm_without_funds_keeps_cart() -> void:
	var screen := _open_screen()
	GameState.add_vaines(1000)
	screen._refresh()
	screen.request_add(ShopScreen.Mode.BUY, &"bateria", 1)
	assert_eq(screen._cart.total_units(), 1)
	GameState.inventory.spend_vaines(1000)
	assert_true(screen._cart_warning.visible,
		"Sense prou Vaines s'ha de mostrar l'avís de diners")
	assert_true(screen._action_btn.disabled,
		"Sense prou Vaines el botó de confirmar s'ha de desactivar")
	assert_eq(screen._action_btn.text, "Confirmar Transacció   [E]",
		"El text del botó no ha de canviar encara que faltin diners")
	_press_e(screen)
	assert_eq(screen._cart.total_units(), 1,
		"Sense Vaines la cistella no s'ha d'executar")
	assert_eq(GameState.inventory.count_of(&"bateria"), 0,
		"No s'ha de regalar cap objecte")


# --- Detall en passar el ratolí ------------------------------------------------

func test_hover_updates_detail_to_hovered_item() -> void:
	var screen := _open_screen()
	screen._refresh()
	var idx := _buy_index_of(screen, &"cervesa")
	assert_true(idx >= 0, "La cervesa ha de ser a l'estoc")
	if idx < 0:
		return
	var def := ItemDB.by_id(&"cervesa")
	var row := screen._buy_list.get_child(idx) as Button
	assert_true(row != null)
	row.mouse_entered.emit()
	assert_eq(screen._detail_name.text, def.display_name,
		"El detall ha de mostrar el nom de l'objecte amb el ratolí a sobre")
	assert_eq(screen._detail_desc.text, def.description,
		"El detall ha de mostrar la descripció de l'objecte amb el ratolí a sobre")
	assert_contains(screen._detail_info.text, "Preu",
		"El detall ha de mostrar el preu de l'objecte amb el ratolí a sobre")

	row.mouse_exited.emit()
	assert_ne(screen._detail_name.text, "",
		"En sortir del ratolí, el detall ha de tornar a la selecció")


# --- Quantitat amb estoc gran ---------------------------------------------------

func test_high_stock_click_opens_quantity_dialog() -> void:
	var screen := _open_screen()
	GameState.add_vaines(100000)
	screen._refresh()
	var idx := _buy_index_of(screen, &"municio_plom")
	assert_true(idx >= 0, "La munició de Plom ha de ser a l'estoc")
	if idx < 0:
		return
	var stock: int = ShopManager.stock_of(VENDOR, &"municio_plom")
	assert_gt(stock, ShopScreen.QUICK_PICK_ABOVE,
		"El test necessita un objecte amb més de 5 unitats")
	var row := screen._buy_list.get_child(idx) as Button
	row.pressed.emit()

	assert_true(screen._dialog.is_open(),
		"Amb més de 5 unitats, el clic ha d'obrir el diàleg de quantitat")
	assert_eq(screen._cart.total_units(), 0,
		"Mentre el diàleg és obert no s'ha d'afegir res")
	assert_eq(screen._dialog.max_count(), stock,
		"El diàleg ha d'oferir tot l'estoc disponible")

	screen._dialog.apply_fraction(1.0)
	assert_eq(screen._dialog.chosen_count(), stock, "TOT ha de triar l'estoc sencer")
	screen._dialog.confirm()
	assert_eq(screen._cart.count_of(ShopCart.KIND_BUY, &"municio_plom"), stock,
		"En confirmar el diàleg, totes les unitats han d'anar a la cistella")


func test_quantity_dialog_half_and_typed_value() -> void:
	var screen := _open_screen()
	GameState.add_vaines(100000)
	screen._refresh()
	screen.request_add(ShopScreen.Mode.BUY, &"municio_plom", 1)
	assert_true(screen._dialog.is_open(), "El diàleg de quantitat s'ha d'obrir")
	if not screen._dialog.is_open():
		return

	var max_count: int = screen._dialog.max_count()
	screen._dialog.apply_fraction(0.5)
	var half := maxi(1, roundi(float(max_count) * 0.5))
	assert_eq(screen._dialog.chosen_count(), half, "El botó 50% ha de triar la meitat")
	screen._dialog.confirm()
	assert_eq(screen._cart.count_of(ShopCart.KIND_BUY, &"municio_plom"), half,
		"La meitat triada ha d'arribar a la cistella")

	# Amb la cistella mig plena, el diàleg només ha d'oferir el que queda.
	screen.request_add(ShopScreen.Mode.BUY, &"municio_plom", 1)
	assert_eq(screen._dialog.max_count(), max_count - half,
		"El diàleg ha de comptar el que ja hi ha a la cistella")
	screen._dialog._count_input.text = "7"
	assert_eq(screen._dialog.chosen_count(), 7,
		"També s'ha de poder escriure la quantitat a mà")
	screen._dialog.cancel()
	assert_eq(screen._cart.count_of(ShopCart.KIND_BUY, &"municio_plom"), half,
		"Cancel·lar no ha de canviar la cistella")


# --- Ordre i diferenciació de la cistella --------------------------------------

func test_cart_is_in_the_middle_and_splits_buys_from_sells() -> void:
	var screen := _open_screen()
	GameState.add_vaines(1000)
	GameState.add_item(ItemDB.ferralla(), 2)
	screen._refresh()
	screen.request_add(ShopScreen.Mode.BUY, &"bateria", 1)
	screen.request_add(ShopScreen.Mode.SELL, &"ferralla", 1)

	# La cistella ha d'estar entre les columnes COMPRAR i VENDRE.
	var cart_col := screen._cart_list.get_parent().get_parent()
	var body := cart_col.get_parent() as HBoxContainer
	assert_true(body != null, "La cistella ha de viure al cos de tres columnes")
	if body != null:
		assert_eq(body.get_child(2), cart_col,
			"La cistella ha d'ocupar la columna central")

	# Compres i vendes han d'anar en grups amb títol propi.
	var labels: Array[String] = []
	for child in screen._cart_list.get_children():
		if child is Label:
			labels.append((child as Label).text)
	assert_true("COMPRES · 1" in labels, "Les compres han de tenir el seu grup")
	assert_true("VENDES · 1" in labels, "Les vendes han de tenir el seu grup")

	var buy_row := _cart_row_of(screen, &"bateria", ShopCart.KIND_BUY)
	var sell_row := _cart_row_of(screen, &"ferralla", ShopCart.KIND_SELL)
	assert_true(buy_row != null, "La compra ha de tenir una fila a la cistella")
	assert_true(sell_row != null, "La venda ha de tenir una fila a la cistella")
	if buy_row != null:
		var buy_style := buy_row.get_theme_stylebox("normal") as StyleBoxFlat
		assert_eq(buy_style.border_color, ShopScreen.CART_BUY_COLOR,
			"Les compres han de portar el color taronja")
		assert_true(buy_style.border_width_left >= 4,
			"Les compres han de tenir una franja de color a l'esquerra")
	if sell_row != null:
		var sell_style := sell_row.get_theme_stylebox("normal") as StyleBoxFlat
		assert_eq(sell_style.border_color, ShopScreen.CART_SELL_COLOR,
			"Les vendes han de portar el color verd")

	assert_eq(screen._action_btn.text, "Confirmar Transacció   [E]",
		"El botó inferior ha de dir només Confirmar Transacció")
	assert_false(screen._action_btn.disabled,
		"Amb diners suficients el botó de confirmar ha d'estar actiu")


# --- Gestionar la cistella -----------------------------------------------------

func test_cart_row_click_removes_one_and_buidar_clears() -> void:
	var screen := _open_screen()
	GameState.add_vaines(100000)
	screen._refresh()
	screen.request_add(ShopScreen.Mode.BUY, &"bateria", 2)
	assert_eq(screen._cart.count_of(ShopCart.KIND_BUY, &"bateria"), 2)

	var row := _cart_row_of(screen, &"bateria", ShopCart.KIND_BUY)
	assert_true(row != null, "La fila de la cistella ha de ser un botó")
	if row == null:
		return
	row.pressed.emit()
	assert_eq(screen._cart.count_of(ShopCart.KIND_BUY, &"bateria"), 1,
		"Clicar una fila de la cistella ha de treure'n una unitat")
	screen._clear_btn.pressed.emit()
	assert_eq(screen._cart.total_units(), 0, "Buidar ha de deixar la cistella buida")
