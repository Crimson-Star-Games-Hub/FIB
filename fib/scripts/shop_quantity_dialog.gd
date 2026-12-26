class_name ShopQuantityDialog
extends Control
## Diàleg modal de la botiga per triar quantes unitats afegir a la cistella.
##
## S'obre quan el jugador fa clic (o prem `Espai`) sobre un objecte del qual
## n'hi ha més de `ShopScreen.QUICK_PICK_ABOVE`. Ofereix escriure el número a
## mà o triar una opció ràpida (**50%** o **TOT**) i confirma amb `Enter` o el
## botó. `Esc` el cancel·la sense afegir res.
##
## El diàleg és només d'interfície: no modifica estoc, inventari ni Vaines.
## `ShopScreen` rep `confirmed(count)` i és qui afegeix les unitats a la
## `ShopCart`.

signal confirmed(count: int)
signal cancelled

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const TEXT_SOFT := Color(0.9, 0.85, 0.75)
const GOOD := Color(0.40, 0.75, 0.50)

## Tipus de botí: el diàleg també serveix per triar quantes unitats agafar
## d'un contenidor/cadàver o quantes deixar-hi.
const KIND_LOOT_TAKE := "loot_take"
const KIND_LOOT_LEAVE := "loot_leave"

## Fracció que aplica el botó «50%».
const HALF_FRACTION := 0.5
const PANEL_WIDTH := 500
const MAX_DIGITS := 5

var _open := false
var _kind := ShopCart.KIND_BUY
var _max_count := 1
var _unit_price := 0

var _title_label: Label
var _name_label: Label
var _max_label: Label
var _hint_label: Label
var _count_input: LineEdit
var _preview: Label
var _confirm_btn: Button
var _quick_one_btn: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()


func _input(event: InputEvent) -> void:
	if not _open or not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			cancel()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			confirm()
			get_viewport().set_input_as_handled()


# --- Obrir i tancar ------------------------------------------------------------

## Obre el diàleg per a un objecte. `kind` és `ShopCart.KIND_BUY` o
## `ShopCart.KIND_SELL`; `unit_price` serveix per calcular el total.
func open_for(item_name: String, kind: String, max_count: int, unit_price: int, initial: int = 1) -> void:
	_kind = kind
	_max_count = maxi(1, max_count)
	_unit_price = maxi(0, unit_price)
	if _kind == KIND_LOOT_TAKE:
		_title_label.text = "QUANTES UNITATS VOLS AGAFAR?"
	elif _kind == KIND_LOOT_LEAVE:
		_title_label.text = "QUANTES UNITATS VOLS DEIXAR?"
	elif _kind == ShopCart.KIND_BUY:
		_title_label.text = "QUANTES UNITATS VOLS COMPRAR?"
	else:
		_title_label.text = "QUANTES UNITATS VOLS VENDRE?"
	_name_label.text = item_name
	if _is_loot():
		_max_label.text = "Disponible: %d" % _max_count
		_quick_one_btn.text = "1"
		_hint_label.text = "Escriu una quantitat o tria 1 / TOT."
	else:
		_max_label.text = "Màxim: %d   ·   Preu unitari: %s⟡ %d" % [
			_max_count, "" if _kind == ShopCart.KIND_BUY else "+", _unit_price,
		]
		_quick_one_btn.text = "50%"
		_hint_label.text = "Escriu una quantitat o tria una opció ràpida."
	_count_input.max_length = MAX_DIGITS
	_count_input.text = str(clampi(initial, 1, _max_count))
	_open = true
	visible = true
	_update_preview()
	_focus_input()


## Obre el diàleg per a un botí: triar quantes unitats agafar o deixar.
func open_for_loot(item_name: String, taking: bool, max_count: int, initial: int = 1) -> void:
	var kind := KIND_LOOT_TAKE if taking else KIND_LOOT_LEAVE
	open_for(item_name, kind, max_count, 0, initial)


func _is_loot() -> bool:
	return _kind == KIND_LOOT_TAKE or _kind == KIND_LOOT_LEAVE


## Tanca el diàleg sense confirmar ni emetre cap senyal.
func close() -> void:
	_open = false
	visible = false
	if is_inside_tree():
		get_viewport().gui_release_focus()


## Cancel·la i avisa el pare (`cancelled`).
func cancel() -> void:
	if not _open:
		return
	close()
	cancelled.emit()


func is_open() -> bool:
	return _open


# --- Opcions ràpides i confirmació ---------------------------------------------

## Aplica una fracció del màxim (1.0 = tot) al camp de text.
func apply_fraction(ratio: float) -> void:
	if not _open:
		return
	var count := _max_count
	if ratio < 0.999:
		count = maxi(1, roundi(float(_max_count) * ratio))
	apply_count(count)


## Fixa una quantitat concreta (p. ex. el botó ràpid «1» o un número escrit).
func apply_count(count: int) -> void:
	if not _open:
		return
	count = clampi(count, 1, _max_count)
	_count_input.text = str(count)
	_count_input.caret_column = _count_input.text.length()
	_update_preview()
	_focus_input()


## Unitat que s'afegirà si es confirma ara (sempre dins de 1..màxim).
func chosen_count() -> int:
	if _count_input.text.is_valid_int():
		return clampi(int(_count_input.text), 1, _max_count)
	return 1


func max_count() -> int:
	return _max_count


## Confirma la quantitat escrita i avisa el pare (`confirmed`).
func confirm() -> void:
	if not _open:
		return
	var count := chosen_count()
	close()
	confirmed.emit(count)


# --- Construcció de la interfície ---------------------------------------------

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(PANEL_WIDTH, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	panel.add_child(root)

	_title_label = MenuStyle.label("", 20, GOLD)
	root.add_child(_title_label)
	_name_label = MenuStyle.label("", 18, TEXT_SOFT)
	root.add_child(_name_label)
	_max_label = MenuStyle.label("", 14, GOLD_DIM)
	root.add_child(_max_label)

	var input_row := HBoxContainer.new()
	input_row.add_theme_constant_override("separation", 8)
	root.add_child(input_row)
	_count_input = LineEdit.new()
	_count_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_count_input.custom_minimum_size = Vector2(0, 44)
	_count_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_count_input.add_theme_font_size_override("font_size", 22)
	_count_input.add_theme_color_override("font_color", TEXT_SOFT)
	_count_input.add_theme_color_override("font_placeholder_color", GOLD_DIM)
	# Amb el text seleccionat (en obrir-se) el fons és daurat: el text ha de
	# quedar fosc perquè es llegeixi bé.
	_count_input.add_theme_color_override("font_selected_color", Color(0.04, 0.04, 0.05))
	_count_input.add_theme_color_override("selection_color", GOLD)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.04, 0.04, 0.05, 0.95)
	normal.border_color = GOLD_DIM
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(3)
	normal.content_margin_left = 10
	normal.content_margin_right = 10
	var focus := normal.duplicate()
	focus.border_color = GOLD
	focus.set_border_width_all(2)
	_count_input.add_theme_stylebox_override("normal", normal)
	_count_input.add_theme_stylebox_override("focus", focus)
	_count_input.text_changed.connect(_on_text_changed)
	_count_input.text_submitted.connect(_on_submitted)
	input_row.add_child(_count_input)

	var quick_btn := _quick_button("50%")
	_quick_one_btn = quick_btn
	quick_btn.pressed.connect(_on_quick_one_pressed)
	input_row.add_child(quick_btn)
	var all_btn := _quick_button("TOT")
	all_btn.pressed.connect(apply_fraction.bind(1.0))
	input_row.add_child(all_btn)

	_hint_label = MenuStyle.label("Escriu una quantitat o tria una opció ràpida.", 13, GOLD_DIM)
	root.add_child(_hint_label)

	_preview = MenuStyle.label("", 16, GOOD)
	root.add_child(_preview)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	root.add_child(buttons)
	var cancel_btn := Button.new()
	cancel_btn.text = "Cancel·la  [Esc]"
	cancel_btn.custom_minimum_size = Vector2(0, 42)
	cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	MenuStyle.style_button(cancel_btn, 16, true)
	cancel_btn.pressed.connect(cancel)
	buttons.add_child(cancel_btn)
	_confirm_btn = Button.new()
	_confirm_btn.custom_minimum_size = Vector2(0, 42)
	_confirm_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirm_btn.size_flags_stretch_ratio = 1.4
	MenuStyle.style_button(_confirm_btn, 16)
	_confirm_btn.pressed.connect(confirm)
	buttons.add_child(_confirm_btn)


func _quick_button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(64, 44)
	MenuStyle.style_button(btn, 15)
	return btn


func _on_text_changed(new_text: String) -> void:
	var digits := ""
	for i in range(new_text.length()):
		var ch := new_text[i]
		if ch >= "0" and ch <= "9":
			digits += ch
	if digits != new_text:
		_count_input.text = digits
		_count_input.caret_column = digits.length()
	_update_preview()


func _on_quick_one_pressed() -> void:
	if _is_loot():
		apply_count(1)
	else:
		apply_fraction(HALF_FRACTION)


func _on_submitted(_text: String) -> void:
	confirm()


func _update_preview() -> void:
	if _preview == null or _confirm_btn == null:
		return
	var count := chosen_count()
	if _kind == KIND_LOOT_TAKE:
		_preview.text = "× %d   ·   Agafar del botí" % count
		_confirm_btn.text = "Agafar  [Enter]"
	elif _kind == KIND_LOOT_LEAVE:
		_preview.text = "× %d   ·   Deixar al contenidor" % count
		_confirm_btn.text = "Deixar  [Enter]"
	elif _kind == ShopCart.KIND_BUY:
		_preview.text = "× %d   ·   Total: ⟡ %d" % [count, count * _unit_price]
		_confirm_btn.text = "Afegir a la cistella  [Enter]"
	else:
		_preview.text = "× %d   ·   Ingrés: +⟡ %d" % [count, count * _unit_price]
		_confirm_btn.text = "Afegir a la cistella  [Enter]"


func _focus_input() -> void:
	if not is_inside_tree() or _count_input == null:
		return
	_count_input.grab_focus()
	_count_input.select_all()
