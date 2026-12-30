class_name ShopScreen
extends Control
## Pantalla de compra i venda amb un venedor (estil art decó negre i daurat).
##
## Mostra tres columnes: a l'esquerra l'**estoc del venedor** (què pots
## comprar), al mig la **cistella** i a la dreta el **teu inventari** (què li
## pots vendre). Els objectes que li vens s'afegeixen al seu estoc fins al reset
## del dia.
##
## Fer clic esquerre sobre una fila **no compra ni ven directament**: afegeix
## l'objecte a la cistella. La transacció no es fa fins que el jugador prem
## `E`/`Enter` o el botó **Confirmar Transacció**. Així pot preparar diverses
## operacions, veure'n el cost i l'ingrés totals i treure'n o buidar-ne les que
## no vulgui. A la cistella, les **compres** (taronja, diners que surten) i les
## **vendes** (verd, diners que entren) van agrupades i amb colors diferents.
##
## Si l'objecte té més de `QUICK_PICK_ABOVE` unitats disponibles, el clic obre
## `ShopQuantityDialog` per triar la quantitat (escrita o amb les opcions
## ràpides 50% / TOT). Amb menys unitats, se n'afegeix una de cop.
##
## Passar el ratolí per sobre d'una fila actualitza el **detall de sota** (nom,
## descripció, estoc i preu) sense canviar la selecció.
##
## El preu depèn del Mercat negre del personatge i dels possibles preus
## especials del venedor (es mostren amb una nota). El preu de compra sempre és
## superior al de venda.
##
## S'obre des del diàleg (`action: "open_shop"`). Es tanca amb Esc.

signal closed

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const INK := Color(0.04, 0.04, 0.05)
const PANEL_BG := Color(0.06, 0.055, 0.05, 0.96)
const ROW_BG := Color(0.10, 0.095, 0.085, 0.9)
const ROW_HOVER := Color(0.16, 0.14, 0.10, 0.95)
const ROW_SELECT := Color(0.20, 0.16, 0.07, 0.95)
const TEXT_SOFT := Color(0.9, 0.85, 0.75)
const GOOD_COLOR := Color(0.40, 0.75, 0.50)
const SPECIAL_COLOR := Color(0.95, 0.78, 0.35)
## Colors de la cistella: taronja per al que es compra (surt diners) i verd
## per al que es ven (entren diners).
const CART_BUY_COLOR := Color(0.88, 0.52, 0.30)
const CART_SELL_COLOR := Color(0.40, 0.75, 0.50)
const ERROR_COLOR := Color(0.92, 0.42, 0.36)

# Mida de les files: el marc daurat ha de contenir la icona amb marge suficient.
const ROW_HEIGHT := 56
const ROW_ICON_SIZE := 38
const ROW_PAD_H := 10
const ROW_PAD_V := 6

## A partir de quantes unitats disponibles el clic pregunta la quantitat en
## lloc d'afegir-ne una de cop.
const QUICK_PICK_ABOVE := 5
## Amplada de la columna de la cistella (al mig).
const CART_WIDTH := 320
## Mida preferida del panell i marge mínim respecte de la pantalla. L'alçada
## s'adapta al viewport per aprofitar l'espai vertical (mai per sota del mínim).
const PANEL_SIZE := Vector2(1080, 720)
const PANEL_MIN_HEIGHT := 540
const PANEL_SCREEN_MARGIN := 40

enum Mode { BUY, SELL }

var _vendor_id: StringName = &""

var _mode: int = Mode.BUY
var _buy_selected := 0
var _sell_selected := 0
## Quantitat que afegeix el teclat amb `Espai` (les fletxes la canvien).
var _quantity := 1

var _buy_entries: Array = []   # [{ item_id, count }]
var _sell_stacks: Array = []   # [{ def, count }]
var _cart := ShopCart.new()

## Fila que té el ratolí a sobre: { mode: Mode, idx: int }. Buit si no n'hi ha.
var _hover: Dictionary = {}

# Nodes de la interfície.
var _panel: PanelContainer
var _vaines_label: Label
var _buy_list: VBoxContainer
var _sell_list: VBoxContainer
var _buy_header: Label
var _sell_header: Label
var _cart_header: Label
var _cart_list: VBoxContainer
var _cart_total: Label
var _cart_warning: Label
var _clear_btn: Button
var _detail_name: Label
var _detail_desc: Label
var _detail_info: Label
var _detail_note: Label
var _action_btn: Button
var _status_label: Label
var _hint_label: Label
var _dialog: ShopQuantityDialog
## Objecte pendent de quantitat: tipus i id (el diàleg no guarda índexs).
var _dialog_kind := ShopCart.KIND_BUY
var _dialog_item_id: StringName = &""
var _filter_category := -100
var _search_text := ""
var _search_edit: LineEdit
var _filter_option: OptionButton
var _junk_btn: Button
var _junk_confirm: ConfirmationDialog
var _buy_scroll: ScrollContainer
var _sell_scroll: ScrollContainer
## Última posició (scroll i selecció) de cada llista per venedor, perquè en
## tornar a obrir la botiga el jugador no perdi el lloc on era.
var _saved_list_states: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()
	_update_panel_size()
	if not get_viewport().size_changed.is_connected(_update_panel_size):
		get_viewport().size_changed.connect(_update_panel_size)
	GameState.inventory_changed.connect(_on_state_changed)
	GameState.vaines_changed.connect(_on_vaines)
	var sm := _shop_manager()
	if sm != null and sm.has_signal("stock_changed"):
		sm.stock_changed.connect(_on_stock_changed)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	# El diàleg de quantitat té prioritat sobre les tecles de la botiga.
	if _dialog != null and _dialog.is_open():
		return
	if _search_edit != null and _search_edit.has_focus():
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
			_search_edit.release_focus()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				_close()
				get_viewport().set_input_as_handled()
			KEY_TAB:
				_switch_mode()
				get_viewport().set_input_as_handled()
			KEY_UP:
				_move_selection(-1)
			KEY_DOWN:
				_move_selection(1)
			KEY_LEFT:
				_change_quantity(-1)
			KEY_RIGHT:
				_change_quantity(1)
			KEY_SPACE:
				_add_selected_to_cart()
				get_viewport().set_input_as_handled()
			KEY_ENTER, KEY_KP_ENTER, KEY_E:
				confirm_cart()
				get_viewport().set_input_as_handled()


# --- Obrir i tancar -----------------------------------------------------------

func open(vendor_id: StringName) -> void:
	_vendor_id = vendor_id
	_mode = Mode.BUY
	var saved: Dictionary = _saved_list_states.get(String(vendor_id), {})
	_buy_selected = int(saved.get("buy_selected", 0))
	_sell_selected = int(saved.get("sell_selected", 0))
	_quantity = 1
	_cart.clear()
	_hover = {}
	if _dialog != null:
		_dialog.close()
	if _junk_confirm != null and _junk_confirm.visible:
		_junk_confirm.hide()
	if _status_label != null:
		_status_label.text = ""
	visible = true
	_refresh(
		int(saved.get("buy_scroll", 0)),
		int(saved.get("sell_scroll", 0))
	)
	get_viewport().gui_release_focus()


func _close() -> void:
	if _dialog != null:
		_dialog.close()
	if _junk_confirm != null and _junk_confirm.visible:
		_junk_confirm.hide()
	_saved_list_states[String(_vendor_id)] = {
		"buy_scroll": _buy_scroll.scroll_vertical if _buy_scroll != null else 0,
		"sell_scroll": _sell_scroll.scroll_vertical if _sell_scroll != null else 0,
		"buy_selected": _buy_selected,
		"sell_selected": _sell_selected,
	}
	_cart.clear()
	visible = false
	closed.emit()


# --- Cistella -----------------------------------------------------------------

## Afegeix a la cistella l'objecte seleccionat amb el teclat (quantitat
## `_quantity`). Si hi ha més de `QUICK_PICK_ABOVE` unitats, obre el diàleg.
func _add_selected_to_cart() -> void:
	if _mode == Mode.BUY:
		var entry := _selected_buy_entry()
		if entry.is_empty():
			return
		request_add(Mode.BUY, entry.item_id, _quantity)
	else:
		var stack := _selected_sell_stack()
		if stack.is_empty():
			return
		request_add(Mode.SELL, (stack.def as ItemDef).id, _quantity)


## Afegeix `count` unitats a la cistella respectant l'estoc, els diners i el
## pes. Si hi ha més de `QUICK_PICK_ABOVE` unitats possibles, obre el diàleg
## perquè el jugador triï la quantitat.
func request_add(mode: int, item_id: StringName, count: int = 1) -> void:
	var max_count := _max_cartable(mode, item_id)
	if max_count <= 0:
		_flash_status("No pots afegir-ne més: estoc, pes o Vaines insuficients.")
		return
	if max_count > QUICK_PICK_ABOVE:
		_open_quantity_dialog(mode, item_id, max_count, count)
		return
	_commit_to_cart(mode, item_id, clampi(count, 1, max_count))


func _open_quantity_dialog(mode: int, item_id: StringName, max_count: int, initial: int) -> void:
	var sm := _shop_manager()
	var def := ItemDB.by_id(item_id)
	if sm == null or def == null:
		return
	_dialog_kind = ShopCart.KIND_BUY if mode == Mode.BUY else ShopCart.KIND_SELL
	_dialog_item_id = item_id
	var unit_price := _extra_total(_dialog_kind, item_id, 1)
	_dialog.open_for(def.display_name, _dialog_kind, max_count, unit_price, initial)


func _on_quantity_confirmed(count: int) -> void:
	var mode := Mode.BUY if _dialog_kind == ShopCart.KIND_BUY else Mode.SELL
	var item_id := _dialog_item_id
	# El màxim pot haver canviat mentre el diàleg era obert: es torna a validar.
	var max_count := _max_cartable(mode, item_id)
	if max_count <= 0:
		return
	_commit_to_cart(mode, item_id, clampi(count, 1, max_count))


func _commit_to_cart(mode: int, item_id: StringName, count: int) -> void:
	var kind := ShopCart.KIND_BUY if mode == Mode.BUY else ShopCart.KIND_SELL
	var added := _cart.add(kind, item_id, count)
	if added <= 0:
		return
	_quantity = 1
	_refresh()
	var def := ItemDB.by_id(item_id)
	_flash_status("+%d %s a la cistella." % [added, def.display_name if def != null else String(item_id)])


func _on_cart_row_pressed(kind: String, item_id: StringName) -> void:
	if _cart.remove(kind, item_id, 1) <= 0:
		return
	_refresh()
	var def := ItemDB.by_id(item_id)
	_flash_status("−1 %s de la cistella." % (def.display_name if def != null else String(item_id)))


func _on_clear_cart() -> void:
	if _cart.is_empty():
		return
	_cart.clear()
	_refresh()
	_flash_status("Cistella buidada.")


## Executa totes les vendes i compres de la cistella. Les vendes van primer
## perquè els diners que entren puguin pagar les compres. Si una línia falla
## (estoc, pes o Vaines), es queda a la cistella perquè el jugador la revisi.
func confirm_cart() -> void:
	if _cart.is_empty():
		_flash_status("La cistella és buida: afegeix-hi algun objecte.")
		return
	var sm := _shop_manager()
	if sm == null:
		return
	var cost := _cart_buy_cost(sm)
	var income := _cart_sell_income(sm)
	if cost > GameState.inventory.vaines + income:
		_flash_status("No tens prou Vaines per pagar la compra.")
		return
	var failed := ShopCart.new()
	var bought := 0
	var sold := 0
	var paid := 0
	var earned := 0
	for entry in _cart.entries_of(ShopCart.KIND_SELL):
		var count := int(entry.count)
		var total: int = sm.sell_total(_vendor_id, entry.item_id, count)
		if sm.sell_to_vendor(_vendor_id, entry.item_id, count):
			sold += count
			earned += total
		else:
			failed.add(ShopCart.KIND_SELL, entry.item_id, count)
	for entry in _cart.entries_of(ShopCart.KIND_BUY):
		var count := int(entry.count)
		var total: int = sm.buy_total(_vendor_id, entry.item_id, count)
		if sm.buy_from_vendor(_vendor_id, entry.item_id, count):
			bought += count
			paid += total
		else:
			failed.add(ShopCart.KIND_BUY, entry.item_id, count)
	_cart = failed
	_refresh()
	if _cart.is_empty():
		_flash_status("Transacció feta: %d comprats i %d venuts (−⟡ %d, +⟡ %d)." % [
			bought, sold, paid, earned,
		])
	else:
		_flash_status("Part de la cistella no s'ha pogut completar: revisa estoc, pes i Vaines.")


## Màxim d'unitats que es poden afegir encara a la cistella, tenint en compte
## l'estoc, els diners (i l'ingrés de les vendes pendents) i el pes lliure.
func _max_cartable(mode: int, item_id: StringName) -> int:
	var sm := _shop_manager()
	if sm == null:
		return 0
	var def := ItemDB.by_id(item_id)
	if def == null:
		return 0
	if mode == Mode.BUY:
		var price := _extra_total(ShopCart.KIND_BUY, item_id, 1)
		if price <= 0:
			return 0
		var stock: int = sm.stock_of(_vendor_id, item_id)
		var funds := maxi(0, _vaines_available_for_buy())
		var by_funds := int(funds / price)
		var by_weight := stock
		if def.weight > 0.0:
			by_weight = int(floor((_free_weight_for_cart() + 0.0001) / def.weight))
		# Les armes usades surten primer i les noves costen més: es retalla fins
		# que el total real hi càpiga.
		while by_funds > 0 and def.is_durable() \
				and _extra_total(ShopCart.KIND_BUY, item_id, mini(by_funds, stock)) > funds:
			by_funds = mini(by_funds, stock) - 1
		var limit := mini(stock, mini(by_funds, by_weight))
		return maxi(0, limit - _cart.count_of(ShopCart.KIND_BUY, item_id))
	var owned := GameState.inventory.count_of(item_id)
	return maxi(0, owned - _cart.count_of(ShopCart.KIND_SELL, item_id))


## Vaines disponibles per comprar: saldo + vendes pendents − compres pendents.
func _vaines_available_for_buy() -> int:
	var sm := _shop_manager()
	return GameState.inventory.vaines + _cart_sell_income(sm) - _cart_buy_cost(sm)


## Pes lliure descomptant el que ja ocupa la cistella de compra.
func _free_weight_for_cart() -> float:
	var free := GameState.inventory.free_weight()
	for entry in _cart.entries_of(ShopCart.KIND_BUY):
		var def := ItemDB.by_id(entry.item_id)
		if def != null:
			free -= def.total_weight(int(entry.count))
	return maxf(0.0, free)


func _cart_buy_cost(sm: Node) -> int:
	if sm == null:
		return 0
	var total := 0
	for entry in _cart.entries_of(ShopCart.KIND_BUY):
		total += sm.buy_total(_vendor_id, entry.item_id, int(entry.count))
	return total


func _cart_sell_income(sm: Node) -> int:
	if sm == null:
		return 0
	var total := 0
	for entry in _cart.entries_of(ShopCart.KIND_SELL):
		total += sm.sell_total(_vendor_id, entry.item_id, int(entry.count))
	return total


## Vaines que sumarien `count` unitats més sobre les que ja són a la cistella.
## Les armes usades tenen un preu per exemplar: no n'hi ha prou de multiplicar.
func _extra_total(kind: String, item_id: StringName, count: int) -> int:
	var sm := _shop_manager()
	if sm == null:
		return 0
	var in_cart := _cart.count_of(kind, item_id)
	if kind == ShopCart.KIND_BUY:
		return sm.buy_total(_vendor_id, item_id, in_cart + count) \
			- sm.buy_total(_vendor_id, item_id, in_cart)
	return sm.sell_total(_vendor_id, item_id, in_cart + count) \
		- sm.sell_total(_vendor_id, item_id, in_cart)


## Text de l'estat d'una arma usada (buit si és nova o no es gasta).
static func _condition_text(def: ItemDef, durability: float) -> String:
	if def == null or not def.is_durable() or durability < 0.0 \
			or durability >= def.max_durability:
		return ""
	return " · estat %d %%" % roundi(durability / def.max_durability * 100.0)


# --- Selecció i mode ------------------------------------------------------------

func _switch_mode() -> void:
	_mode = Mode.SELL if _mode == Mode.BUY else Mode.BUY
	_quantity = 1
	_refresh()


func _move_selection(delta: int) -> void:
	if _mode == Mode.BUY:
		if _buy_entries.is_empty():
			return
		_buy_selected = clampi(_buy_selected + delta, 0, _buy_entries.size() - 1)
	else:
		if _sell_stacks.is_empty():
			return
		_sell_selected = clampi(_sell_selected + delta, 0, _sell_stacks.size() - 1)
	_quantity = 1
	_hover = {}
	_refresh()


func _change_quantity(delta: int) -> void:
	_quantity = clampi(_quantity + delta, 1, _max_quantity())
	_refresh()


## Màxim que es pot afegir amb el teclat per a l'objecte seleccionat.
func _max_quantity() -> int:
	if _mode == Mode.BUY:
		var entry := _selected_buy_entry()
		if entry.is_empty():
			return 1
		return maxi(1, _max_cartable(Mode.BUY, entry.item_id))
	var stack := _selected_sell_stack()
	if stack.is_empty():
		return 1
	return maxi(1, _max_cartable(Mode.SELL, (stack.def as ItemDef).id))


func _selected_buy_entry() -> Dictionary:
	if _buy_entries.is_empty() or _buy_selected < 0 or _buy_selected >= _buy_entries.size():
		return {}
	return _buy_entries[_buy_selected]


func _selected_sell_stack() -> Dictionary:
	if _sell_stacks.is_empty() or _sell_selected < 0 or _sell_selected >= _sell_stacks.size():
		return {}
	return _sell_stacks[_sell_selected]


# --- Construcció de la interfície --------------------------------------------

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = PANEL_SIZE
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", _panel_style())
	center.add_child(panel)
	_panel = panel

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	panel.add_child(root)

	# Capçalera: títol + saldo de Vaines + tancament.
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := MenuStyle.label("COMPRA I VENDA", 26, GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_vaines_label = MenuStyle.label("⟡ 0 VAINES", 18, GOLD)
	_vaines_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(_vaines_label)
	var close_hint := MenuStyle.label("   [Esc] tancar", 13, GOLD_DIM)
	header.add_child(close_hint)

	root.add_child(MenuStyle.separator())
	root.add_child(_build_filter_bar())

	# Tres columnes: comprar, cistella (al mig) i vendre.
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 18)
	root.add_child(body)

	var buy_col := VBoxContainer.new()
	buy_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(buy_col)
	_buy_header = MenuStyle.label("COMPRAR", 18, GOLD)
	buy_col.add_child(_buy_header)
	_buy_list = VBoxContainer.new()
	_buy_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_buy_list.add_theme_constant_override("separation", 5)
	_buy_scroll = _scroll(_buy_list)
	_buy_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	buy_col.add_child(_buy_scroll)

	body.add_child(MenuStyle.vseparator())

	body.add_child(_build_cart_column())

	body.add_child(MenuStyle.vseparator())

	var sell_col := VBoxContainer.new()
	sell_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(sell_col)
	_sell_header = MenuStyle.label("VENDRE", 18, GOLD)
	sell_col.add_child(_sell_header)
	_sell_list = VBoxContainer.new()
	_sell_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sell_list.add_theme_constant_override("separation", 5)
	_sell_scroll = _scroll(_sell_list)
	_sell_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sell_col.add_child(_sell_scroll)

	root.add_child(MenuStyle.separator())

	# Detall de l'objecte seleccionat (o del que té el ratolí a sobre).
	_detail_name = MenuStyle.label("—", 22, GOLD)
	root.add_child(_detail_name)
	_detail_desc = MenuStyle.label("", 14, TEXT_SOFT)
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_detail_desc)
	_detail_info = MenuStyle.label("", 16, TEXT_SOFT)
	root.add_child(_detail_info)
	_detail_note = MenuStyle.label("", 14, SPECIAL_COLOR)
	_detail_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_note.visible = false
	root.add_child(_detail_note)

	_action_btn = Button.new()
	_action_btn.text = "Confirmar Transacció   [E]"
	_action_btn.custom_minimum_size = Vector2(0, 46)
	MenuStyle.style_button(_action_btn, 18)
	_action_btn.pressed.connect(confirm_cart)
	root.add_child(_action_btn)

	_status_label = MenuStyle.label("", 14, GOOD_COLOR)
	root.add_child(_status_label)

	_hint_label = MenuStyle.label(
		"[Clic] afegir a la cistella   [Espai] afegir selecció   [↑↓] triar   [←→] quantitat   [E] confirmar   [Tab] canviar   [Esc] tancar",
		13, GOLD_DIM
	)
	root.add_child(_hint_label)

	# El diàleg va al final perquè quedi per sobre de la resta de la pantalla.
	_dialog = ShopQuantityDialog.new()
	add_child(_dialog)
	_dialog.confirmed.connect(_on_quantity_confirmed)

	_junk_confirm = ConfirmationDialog.new()
	_junk_confirm.name = "ConfirmacioVendaBrossa"
	_junk_confirm.title = "VENDRE BROSSA"
	_junk_confirm.ok_button_text = "VENDRE"
	_junk_confirm.cancel_button_text = "CANCEL·LAR"
	_junk_confirm.confirmed.connect(_on_confirm_sell_junk)
	add_child(_junk_confirm)


func _build_filter_bar() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(MenuStyle.label("FILTRE", 13, GOLD_DIM))
	_filter_option = OptionButton.new()
	_filter_option.custom_minimum_size = Vector2(150, 0)
	MenuStyle.style_button(_filter_option, 13)
	for entry in [
		["TOTES", -100],
		["ARMES", int(ItemDef.Category.WEAPON)],
		["ARMADURES", int(ItemDef.Category.ARMOR)],
		["CONSUMIBLES", int(ItemDef.Category.CONSUMABLE)],
		["MUNICIONS", int(ItemDef.Category.AMMO)],
		["MATERIALS", int(ItemDef.Category.MISC)],
		["BROSSA", int(ItemDef.Category.JUNK)],
	]:
		_filter_option.add_item(String(entry[0]), int(entry[1]))
	_filter_option.select(0)
	_filter_option.item_selected.connect(func(index: int) -> void:
		_filter_category = int(_filter_option.get_item_id(index))
		_buy_selected = 0
		_sell_selected = 0
		_refresh()
	)
	row.add_child(_filter_option)

	_search_edit = LineEdit.new()
	_search_edit.placeholder_text = "Cercar objecte…"
	_search_edit.custom_minimum_size = Vector2(200, 0)
	_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search_edit.add_theme_font_size_override("font_size", 14)
	_search_edit.add_theme_color_override("font_color", TEXT_SOFT)
	_search_edit.add_theme_color_override("font_placeholder_color", GOLD_DIM)
	_search_edit.text_changed.connect(func(text: String) -> void:
		_search_text = text
		_buy_selected = 0
		_sell_selected = 0
		_refresh()
	)
	row.add_child(_search_edit)

	_junk_btn = Button.new()
	_junk_btn.text = "VENDRE BROSSA"
	_junk_btn.custom_minimum_size = Vector2(170, 0)
	MenuStyle.style_button(_junk_btn, 12, true)
	_junk_btn.pressed.connect(_sell_all_junk)
	row.add_child(_junk_btn)
	return row


func _build_cart_column() -> VBoxContainer:
	var cart_col := VBoxContainer.new()
	cart_col.custom_minimum_size = Vector2(CART_WIDTH, 0)
	cart_col.add_theme_constant_override("separation", 5)

	var cart_head := HBoxContainer.new()
	cart_col.add_child(cart_head)
	_cart_header = MenuStyle.label("CISTELLA", 18, GOLD)
	_cart_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cart_head.add_child(_cart_header)
	_clear_btn = Button.new()
	_clear_btn.text = "Buidar"
	_clear_btn.custom_minimum_size = Vector2(70, 28)
	MenuStyle.style_button(_clear_btn, 12, true)
	_clear_btn.pressed.connect(_on_clear_cart)
	cart_head.add_child(_clear_btn)

	_cart_list = VBoxContainer.new()
	_cart_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cart_list.add_theme_constant_override("separation", 5)
	var cart_scroll := _scroll(_cart_list)
	cart_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cart_col.add_child(cart_scroll)

	_cart_total = MenuStyle.label("", 14, TEXT_SOFT)
	_cart_total.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cart_col.add_child(_cart_total)

	_cart_warning = MenuStyle.label("", 13, ERROR_COLOR)
	_cart_warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cart_warning.visible = false
	cart_col.add_child(_cart_warning)
	return cart_col


func _scroll(child: Control) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(child)
	return scroll


## Ajusta l'alçada del panell a la pantalla: aprofita més espai vertical que
## abans sense sortir-se de la finestra en resolucions petites.
func _update_panel_size() -> void:
	if _panel == null:
		return
	var viewport_height := get_viewport_rect().size.y
	var height := clampf(
		viewport_height - PANEL_SCREEN_MARGIN, PANEL_MIN_HEIGHT, PANEL_SIZE.y
	)
	_panel.custom_minimum_size = Vector2(PANEL_SIZE.x, height)


# --- Refresc ------------------------------------------------------------------

func _refresh(restore_buy_scroll: int = -1, restore_sell_scroll: int = -1) -> void:
	var scroll_buy := restore_buy_scroll if restore_buy_scroll >= 0 \
		else (_buy_scroll.scroll_vertical if _buy_scroll != null else 0)
	var scroll_sell := restore_sell_scroll if restore_sell_scroll >= 0 \
		else (_sell_scroll.scroll_vertical if _sell_scroll != null else 0)
	var sm := _shop_manager()
	var raw_buy: Array = sm.stock_entries(_vendor_id) if sm != null else []
	_buy_entries = _filter_buy(raw_buy)
	_sell_stacks = _filter_sell(_sellable_stacks())
	# Les files es reconstrueixen: el ratolí ja no és sobre la fila antiga.
	_hover = {}
	_clamp_selections()
	_rebuild_buy_list()
	_rebuild_sell_list()
	_restore_scroll(_buy_scroll, scroll_buy)
	_restore_scroll(_sell_scroll, scroll_sell)
	_rebuild_cart_list()
	_update_headers()
	_update_detail()
	_update_footer()
	_on_vaines(GameState.inventory.vaines)


func _restore_scroll(scroll: ScrollContainer, value: int) -> void:
	if scroll == null:
		return
	scroll.scroll_vertical = value
	# Després de reconstruir la llista, el màxim de scroll encara no és definit
	# fins al següent càlcul de layout: ho reapliquem de manera diferida.
	scroll.set_deferred("scroll_vertical", value)


func _sellable_stacks() -> Array:
	var out: Array = []
	var sm := _shop_manager()
	if sm == null:
		return out
	for stack in GameState.inventory.stacks():
		var def: ItemDef = stack.def
		if sm.sell_price(_vendor_id, def.id) >= 1:
			out.append(stack)
	return out


func _filter_buy(entries: Array) -> Array:
	var out: Array = []
	for entry in entries:
		var def := ItemDB.by_id(entry.item_id)
		if def != null and _matches_shop(def):
			out.append(entry)
	return out


func _filter_sell(stacks: Array) -> Array:
	var out: Array = []
	for stack in stacks:
		var def := stack.get("def", null) as ItemDef
		if def != null and _matches_shop(def):
			out.append(stack)
	return out


func _matches_shop(def: ItemDef) -> bool:
	if _filter_category != -100 and int(def.category) != _filter_category:
		return false
	var needle := MenuStyle.search_key(_search_text.strip_edges())
	if needle.is_empty():
		return true
	var haystack := MenuStyle.search_key(def.display_name + " " + def.description + " " + String(def.id))
	return haystack.contains(needle)


## Resum previ de la venda de brossa: què s'afegiria a la cistella, quantes
## unitats i quin total de Vaines suposaria, respectant l'estoc/pes/Vaines.
func _junk_sale_preview() -> Dictionary:
	var sm := _shop_manager()
	var items: Array = []
	var total_units := 0
	var total_vaines := 0
	if sm == null:
		return {"items": items, "units": 0, "vaines": 0}
	# Agrupa per id perquè diverses piles del mateix objecte no sumin de més.
	var junk_counts: Dictionary = {}
	var order: Array[StringName] = []
	for stack in GameState.inventory.stacks():
		var def := stack.get("def", null) as ItemDef
		if def == null or not Inventory.is_junk_stack(stack):
			continue
		if sm.sell_price(_vendor_id, def.id) < 1:
			continue
		if not junk_counts.has(def.id):
			junk_counts[def.id] = 0
			order.append(def.id)
		junk_counts[def.id] = int(junk_counts[def.id]) + int(stack.get("count", 0))
	for id in order:
		var def := ItemDB.by_id(id)
		if def == null:
			continue
		var available := int(junk_counts.get(id, 0))
		var max_count := mini(available, _max_cartable(Mode.SELL, id))
		if max_count <= 0:
			continue
		var unit := _extra_total(ShopCart.KIND_SELL, id, 1)
		var subtotal := _extra_total(ShopCart.KIND_SELL, id, max_count)
		items.append({
			"id": id,
			"name": def.display_name,
			"count": max_count,
			"unit_price": unit,
			"subtotal": subtotal,
		})
		total_units += max_count
		total_vaines += subtotal
	return {"items": items, "units": total_units, "vaines": total_vaines}


## Afegeix a la cistella totes les piles de brossa (categoria JUNK o marcades
## manualment) que el venedor accepti, respectant l'estoc/pes/Vaines.
func _perform_sell_all_junk(preview: Dictionary) -> void:
	var added := 0
	for raw in preview.get("items", []):
		var item: Dictionary = raw
		added += _cart.add(ShopCart.KIND_SELL, StringName(item.id), int(item.count))
	if added <= 0:
		_flash_status("No hi ha brossa que aquest venedor accepti.")
		return
	_refresh()
	_flash_status("+%d unitats de brossa a la cistella (+⟡ %d)." % [
		added, int(preview.get("vaines", 0)),
	])


## Botó VENDRE BROSSA: mostra un resum amb el total de Vaines i demana una
## confirmació dedicada abans de tocar la cistella.
func _sell_all_junk() -> void:
	var preview := _junk_sale_preview()
	if int(preview.get("units", 0)) <= 0:
		_flash_status("No hi ha brossa que aquest venedor accepti.")
		return
	var lines: Array[String] = []
	for raw in preview.get("items", []):
		var item: Dictionary = raw
		lines.append("• %s ×%d  (+⟡ %d)" % [
			String(item.name), int(item.count), int(item.subtotal),
		])
	_junk_confirm.dialog_text = (
		"Vols preparar la venda de tota la brossa?\n\n"
		+ "\n".join(lines)
		+ "\n\nTotal: %d unitats  ·  +⟡ %d Vaines\n"
		+ "S'afegirà a la cistella; després caldrà confirmar la transacció."
	) % [int(preview.units), int(preview.vaines)]
	_junk_confirm.popup_centered()


func _on_confirm_sell_junk() -> void:
	var preview := _junk_sale_preview()
	if int(preview.get("units", 0)) <= 0:
		_flash_status("No hi ha brossa que aquest venedor accepti.")
		return
	_perform_sell_all_junk(preview)


func _clamp_selections() -> void:
	if _buy_entries.is_empty():
		_buy_selected = 0
	else:
		_buy_selected = clampi(_buy_selected, 0, _buy_entries.size() - 1)
	if _sell_stacks.is_empty():
		_sell_selected = 0
	else:
		_sell_selected = clampi(_sell_selected, 0, _sell_stacks.size() - 1)
	_quantity = clampi(_quantity, 1, _max_quantity())


func _rebuild_buy_list() -> void:
	_clear_list(_buy_list)
	if _buy_entries.is_empty():
		_buy_list.add_child(MenuStyle.label("El venedor no té res per vendre.", 15, GOLD_DIM))
		return
	for i in range(_buy_entries.size()):
		var entry: Dictionary = _buy_entries[i]
		var item_id: StringName = entry.item_id
		var def := ItemDB.by_id(item_id)
		var sm := _shop_manager()
		var price: int = sm.buy_total(_vendor_id, item_id, 1)
		var worn: Array = sm.worn_units(_vendor_id, item_id)
		var special: bool = not sm.override_note(_vendor_id, item_id).is_empty()
		var btn := _row_button(
			def.icon,
			def.display_name,
			"estoc: %d" % int(entry.count) \
				+ _condition_text(def, float(worn[0]) if not worn.is_empty() else -1.0),
			"⟡ %d" % price,
			special,
			i == _buy_selected,
			Mode.BUY,
			i,
		)
		var idx := i
		btn.pressed.connect(_on_buy_row_pressed.bind(idx))
		_buy_list.add_child(btn)


func _rebuild_sell_list() -> void:
	_clear_list(_sell_list)
	if _sell_stacks.is_empty():
		_sell_list.add_child(MenuStyle.label("No tens res que li interessi.", 15, GOLD_DIM))
		return
	for i in range(_sell_stacks.size()):
		var stack: Dictionary = _sell_stacks[i]
		var def: ItemDef = stack.def
		var sm := _shop_manager()
		var durability := float(stack.get("durability", -1.0))
		var price: int = sm.sell_price(_vendor_id, def.id, durability)
		var special: bool = not sm.override_note(_vendor_id, def.id).is_empty()
		var subtitle := "tens: %d" % int(stack.count) + _condition_text(def, durability)
		if GameState.is_equipped(def):
			subtitle += " · EQUIPADA"
		var btn := _row_button(
			def.icon,
			def.display_name,
			subtitle,
			"+⟡ %d" % price,
			special,
			i == _sell_selected,
			Mode.SELL,
			i,
		)
		var idx := i
		btn.pressed.connect(_on_sell_row_pressed.bind(idx))
		_sell_list.add_child(btn)


func _rebuild_cart_list() -> void:
	_clear_list(_cart_list)
	var sm := _shop_manager()
	if sm == null:
		return
	var buys := _cart.entries_of(ShopCart.KIND_BUY)
	var sells := _cart.entries_of(ShopCart.KIND_SELL)
	if buys.is_empty() and sells.is_empty():
		for line in [
			"Cistella buida.",
			"Clic a un objecte per afegir-lo;",
			"E o el botó Confirmar per tancar",
			"la transacció.",
		]:
			_cart_list.add_child(MenuStyle.label(line, 12, GOLD_DIM))
		return
	# Les compres i les vendes van en grups separats i amb colors diferents perquè
	# el jugador vegi d'un cop d'ull què paga i què cobra.
	if not buys.is_empty():
		_cart_list.add_child(MenuStyle.label(
			"COMPRES · %d" % _units_in(buys), 13, CART_BUY_COLOR
		))
		for entry in buys:
			_add_cart_row(entry, sm)
	if not sells.is_empty():
		_cart_list.add_child(MenuStyle.label(
			"VENDES · %d" % _units_in(sells), 13, CART_SELL_COLOR
		))
		for entry in sells:
			_add_cart_row(entry, sm)


func _add_cart_row(entry: Dictionary, sm: Node) -> void:
	var def := ItemDB.by_id(entry.item_id)
	if def == null:
		return
	var kind := String(entry.kind)
	var count := int(entry.count)
	var is_buy := kind == ShopCart.KIND_BUY
	var total: int = sm.buy_total(_vendor_id, entry.item_id, count) if is_buy \
		else sm.sell_total(_vendor_id, entry.item_id, count)
	var accent: Color = CART_BUY_COLOR if is_buy else CART_SELL_COLOR
	var tag := "COMPRA" if is_buy else "VENDA"
	var sign := "−" if is_buy else "+"
	var btn := _row_button(
		def.icon,
		def.display_name,
		"%s · ×%d" % [tag, count],
		"%s⟡ %d" % [sign, total],
		false,
		false,
		-1,
		-1,
		accent,
	)
	var item_id := StringName(entry.item_id)
	btn.set_meta("cart_kind", kind)
	btn.set_meta("cart_item_id", item_id)
	btn.pressed.connect(_on_cart_row_pressed.bind(kind, item_id))
	_cart_list.add_child(btn)


func _units_in(entries: Array) -> int:
	var total := 0
	for entry in entries:
		total += int(entry.count)
	return total


func _row_button(
	icon: Texture2D,
	title: String,
	subtitle: String,
	price: String,
	special: bool,
	selected: bool,
	hover_mode: int = -1,
	hover_idx: int = -1,
	accent: Color = Color(0, 0, 0, 0),
) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.clip_contents = true
	var has_accent := accent.a > 0.0
	var style := StyleBoxFlat.new()
	style.bg_color = ROW_SELECT if selected else ROW_BG
	style.border_color = GOLD if selected else (SPECIAL_COLOR if special else GOLD_DIM)
	style.set_border_width_all(2 if selected else 1)
	if has_accent:
		# La fila de la cistella porta el color del seu tipus: fons tenyit i una
		# franja gruixuda a l'esquerra per distingir compres de vendes.
		style.bg_color = ROW_BG.lerp(accent, 0.14)
		style.border_color = accent
		style.border_width_left = 5
	style.set_corner_radius_all(3)
	style.content_margin_left = ROW_PAD_H
	style.content_margin_right = ROW_PAD_H
	style.content_margin_top = ROW_PAD_V
	style.content_margin_bottom = ROW_PAD_V
	btn.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate()
	hover.bg_color = ROW_HOVER.lerp(accent, 0.22) if has_accent else ROW_HOVER
	hover.border_color = accent.lightened(0.2) if has_accent else GOLD
	if has_accent:
		hover.border_width_left = 5
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", style)
	btn.add_theme_stylebox_override("focus", hover)

	# Un Button no és un contenidor: el contingut s'ancora a tota la fila amb
	# un marge propi perquè la icona no toqui ni surti del marc daurat.
	var pad := MarginContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.add_theme_constant_override("margin_left", ROW_PAD_H)
	pad.add_theme_constant_override("margin_right", ROW_PAD_H)
	pad.add_theme_constant_override("margin_top", ROW_PAD_V)
	pad.add_theme_constant_override("margin_bottom", ROW_PAD_V)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(pad)

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	pad.add_child(row)

	if icon != null:
		var tex := TextureRect.new()
		tex.texture = icon
		tex.custom_minimum_size = Vector2(ROW_ICON_SIZE, ROW_ICON_SIZE)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(tex)

	var text_col := VBoxContainer.new()
	text_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 0)
	row.add_child(text_col)

	var name_label := MenuStyle.label(title, 16, TEXT_SOFT)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_col.add_child(name_label)

	var sub_label := MenuStyle.label(subtitle, 12, accent if has_accent else GOLD_DIM)
	sub_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_col.add_child(sub_label)

	var price_color := SPECIAL_COLOR if special else GOOD_COLOR
	if has_accent:
		price_color = accent
	var price_label := MenuStyle.label(price, 16, price_color)
	price_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	price_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(price_label)

	if hover_mode >= 0 and hover_idx >= 0:
		btn.mouse_entered.connect(_set_hover.bind(hover_mode, hover_idx))
		btn.mouse_exited.connect(_clear_hover.bind(hover_mode, hover_idx))
	return btn


# Clic esquerre: selecciona la fila i l'afegeix a la cistella (no compra ni
# ven directament). Amb més de QUICK_PICK_ABOVE unitats, demana la quantitat.
func _on_buy_row_pressed(idx: int) -> void:
	if idx < 0 or idx >= _buy_entries.size():
		return
	var item_id: StringName = _buy_entries[idx].item_id
	_mode = Mode.BUY
	_buy_selected = idx
	_quantity = 1
	_hover = {}
	_refresh()
	request_add(Mode.BUY, item_id, 1)


func _on_sell_row_pressed(idx: int) -> void:
	if idx < 0 or idx >= _sell_stacks.size():
		return
	var stack: Dictionary = _sell_stacks[idx]
	var def: ItemDef = stack.def
	if GameState.is_equipped(def):
		_flash_status("Des equipa %s abans de vendre'l." % def.display_name)
		return
	var item_id := def.id
	_mode = Mode.SELL
	_sell_selected = idx
	_quantity = 1
	_hover = {}
	_refresh()
	request_add(Mode.SELL, item_id, 1)


func _clear_list(list: VBoxContainer) -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()


func _update_headers() -> void:
	var sm := _shop_manager()
	_buy_header.text = "COMPRAR · %d" % _buy_entries.size()
	_sell_header.text = "VENDRE · %d" % _sell_stacks.size()
	_cart_header.text = "CISTELLA · %d" % _cart.total_units()
	if sm != null:
		_buy_header.tooltip_text = sm.vendor_name(_vendor_id)


# --- Hover i detall -------------------------------------------------------------

func _set_hover(mode: int, idx: int) -> void:
	_hover = {"mode": mode, "idx": idx}
	_update_detail()


func _clear_hover(mode: int, idx: int) -> void:
	if int(_hover.get("mode", -1)) != mode or int(_hover.get("idx", -1)) != idx:
		return
	_hover = {}
	_update_detail()


## Objecte que s'ha de mostrar al detall: el de sota el ratolí si n'hi ha, si
## no el de la selecció actual del teclat.
func _detail_ref() -> Dictionary:
	if not _hover.is_empty():
		var mode := int(_hover.get("mode", -1))
		var idx := int(_hover.get("idx", -1))
		if mode == Mode.BUY and idx >= 0 and idx < _buy_entries.size():
			return {"mode": Mode.BUY, "entry": _buy_entries[idx]}
		if mode == Mode.SELL and idx >= 0 and idx < _sell_stacks.size():
			return {"mode": Mode.SELL, "stack": _sell_stacks[idx]}
	if _mode == Mode.BUY:
		var entry := _selected_buy_entry()
		if not entry.is_empty():
			return {"mode": Mode.BUY, "entry": entry}
	else:
		var stack := _selected_sell_stack()
		if not stack.is_empty():
			return {"mode": Mode.SELL, "stack": stack}
	return {}


func _update_detail() -> void:
	_detail_desc.text = ""
	_detail_note.visible = false
	_detail_note.text = ""
	var ref := _detail_ref()
	if ref.is_empty():
		_detail_name.text = "—"
		_detail_info.text = "No hi ha res per comprar." if _mode == Mode.BUY \
			else "No tens res per vendre."
		return
	var sm := _shop_manager()
	if sm == null:
		return
	if int(ref.mode) == Mode.BUY:
		var entry: Dictionary = ref.entry
		var item_id: StringName = entry.item_id
		var def := ItemDB.by_id(item_id)
		if def == null:
			return
		var price := _extra_total(ShopCart.KIND_BUY, item_id, 1)
		_detail_name.text = def.display_name
		_detail_desc.text = def.description
		var in_cart := _cart.count_of(ShopCart.KIND_BUY, item_id)
		var cart_text := "" if in_cart <= 0 else "   ·   A la cistella: %d" % in_cart
		var add_qty := mini(_quantity, maxi(1, _max_cartable(Mode.BUY, item_id)))
		_detail_info.text = "Estoc: %d   ·   Preu: ⟡ %d   ·   Afegir: ×%d (⟡ %d)%s" % [
			int(entry.count), price, add_qty,
			_extra_total(ShopCart.KIND_BUY, item_id, add_qty), cart_text,
		]
		var note: String = sm.override_note(_vendor_id, item_id)
		if not note.is_empty():
			_detail_note.text = "★ Preu especial: " + note
			_detail_note.visible = true
	else:
		var stack: Dictionary = ref.stack
		var def: ItemDef = stack.def
		var price: int = sm.sell_price(
			_vendor_id, def.id, float(stack.get("durability", -1.0)))
		_detail_name.text = def.display_name
		_detail_desc.text = def.description
		var in_cart := _cart.count_of(ShopCart.KIND_SELL, def.id)
		var cart_text := "" if in_cart <= 0 else "   ·   A la cistella: %d" % in_cart
		var add_qty := mini(_quantity, maxi(1, _max_cartable(Mode.SELL, def.id)))
		_detail_info.text = "Tens: %d   ·   Preu: +⟡ %d   ·   Afegir: ×%d (+⟡ %d)%s" % [
			int(stack.count), price, add_qty,
			_extra_total(ShopCart.KIND_SELL, def.id, add_qty), cart_text,
		]
		var note: String = sm.override_note(_vendor_id, def.id)
		if not note.is_empty():
			_detail_note.text = "★ Preu especial: " + note
			_detail_note.visible = true


func _update_footer() -> void:
	var sm := _shop_manager()
	var cost := _cart_buy_cost(sm)
	var income := _cart_sell_income(sm)
	_cart_total.text = "COMPRES: −⟡ %d\nVENDES: +⟡ %d\nNET: %s" % [
		cost, income, _signed_vaines(income - cost),
	]
	_clear_btn.disabled = _cart.is_empty()
	var missing := maxi(0, cost - GameState.inventory.vaines - income)
	_cart_warning.visible = not _cart.is_empty() and missing > 0
	_cart_warning.text = "Falten ⟡ %d per pagar la compra." % missing
	_action_btn.disabled = _cart.is_empty() or missing > 0
	_action_btn.tooltip_text = "La cistella és buida: afegeix-hi objectes." if _cart.is_empty() \
		else "Fes la transacció de tota la cistella."


func _signed_vaines(amount: int) -> String:
	return ("+⟡ %d" % amount) if amount >= 0 else ("−⟡ %d" % absi(amount))


func _on_vaines(_amount: int) -> void:
	if _vaines_label != null:
		_vaines_label.text = "⟡ %d VAINES" % GameState.inventory.vaines


func _on_state_changed() -> void:
	if visible:
		_refresh()


func _on_stock_changed(_vendor_id: StringName) -> void:
	if visible:
		_refresh()


func _flash_status(text: String) -> void:
	if _status_label == null:
		return
	_status_label.text = text
	_status_label.modulate = Color(1.4, 1.3, 0.9)
	var tw := create_tween()
	tw.tween_property(_status_label, "modulate", Color(1, 1, 1), 1.2)


# --- Utilitats ------------------------------------------------------------------

func _shop_manager() -> Node:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("ShopManager")


func _panel_style() -> StyleBoxFlat:
	return MenuStyle.panel_style()
