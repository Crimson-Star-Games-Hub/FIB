class_name BuildScreen
extends Control
## Catàleg de construcció a pantalla completa (modal, estil art decó):
## categories a l'esquerra, quadrícula de peces al mig i detall a la dreta.
##
## Només s'obre, es tanca i avisa: qui l'obre (`BuildMode`) porta la pila de
## modals i el ratolí. La interfície es construeix la primera vegada que s'obre,
## perquè cada zona té el seu catàleg i la majoria no s'obren mai.

signal closed
## El jugador ha triat una peça per col·locar.
signal piece_chosen(id: StringName)

const Grid := preload("res://scripts/building/build_grid.gd")
const Detail := preload("res://scripts/building/build_detail.gd")

const GOOD := Color(0.40, 0.75, 0.50)
const BAD := Color(0.88, 0.38, 0.30)
## Categories que no surten del catàleg.
const ALL := &""
const STORED := &"_magatzem"

const PANEL_SIZE := Vector2(1240, 760)
const SIDE_WIDTH := 212.0
## Passant peces de pressa, el detall espera que el jugador s'aturi (s).
const DETAIL_DELAY := 0.12
## Repetició en mantenir la creu o la palanca (s).
const REPEAT_FIRST := 0.38
const REPEAT_NEXT := 0.09
const STICK_ON := 0.6
const STICK_OFF := 0.35

const PAD_DIRECTIONS := {
	JOY_BUTTON_DPAD_LEFT: Vector2i.LEFT, JOY_BUTTON_DPAD_RIGHT: Vector2i.RIGHT,
	JOY_BUTTON_DPAD_UP: Vector2i.UP, JOY_BUTTON_DPAD_DOWN: Vector2i.DOWN,
}
const KEY_DIRECTIONS := {
	KEY_LEFT: Vector2i.LEFT, KEY_RIGHT: Vector2i.RIGHT, KEY_UP: Vector2i.UP, KEY_DOWN: Vector2i.DOWN,
	KEY_PAGEUP: Vector2i(0, -3), KEY_PAGEDOWN: Vector2i(0, 3),
}

var _zone: BuildZone
var _category: StringName = ALL
## Categoria -> botó, en ordre de presentació.
var _tabs: Dictionary = {}
var _panel: PanelContainer
var _title: Label
var _limits: Label
var _search: LineEdit
var _grid: Grid
var _detail: Detail
var _hints: Label
var _opened_frame := -1
var _detail_wait := 0.0
var _last_select := 0
var _held := Vector2i.ZERO
var _repeat := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	set_process(false)
	visibility_changed.connect(_on_visibility_changed)


## Obre el catàleg. Recorda la categoria, la cerca i la peça de l'últim cop.
func open_for(zone: BuildZone) -> void:
	_zone = zone
	if _grid == null:
		_build_ui()
		ControlBindings.device_changed.connect(_refresh_hints)
	visible = true
	_opened_frame = Engine.get_process_frames()
	_panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	Accessibility.apply_contrast(self, GameSettings.access[&"high_contrast"])
	_title.text = "CONSTRUCCIÓ · %s" % zone.title
	_refresh_limits()
	_refresh_hints()
	_apply_filter()


func close() -> void:
	visible = false
	closed.emit()


func _on_visibility_changed() -> void:
	set_process(visible)
	_held = Vector2i.ZERO
	if _search != null:
		_search.release_focus()


## Tria la peça per col·locar-la, si es pot construir.
func choose(id: StringName) -> bool:
	if _zone == null or not BuildCatalog.has(id) or not _zone.build_blocker(id).is_empty():
		_refresh_detail()
		return false
	visible = false
	piece_chosen.emit(id)
	return true


## Pinta una etiqueta d'un color d'estat, també amb el contrast alt.
static func paint(label: Label, color: Color) -> void:
	Accessibility.apply_contrast(label, false)
	label.add_theme_color_override("font_color", color)
	if GameSettings.access[&"high_contrast"]:
		Accessibility.apply_contrast(label, true)


# --- Entrada -------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	# El mateix esdeveniment que ha obert el catàleg no l'ha de tancar.
	if not visible or _opened_frame == Engine.get_process_frames():
		return
	var used := false
	if event is InputEventKey:
		if event.pressed:
			used = _typing_key(event) if _search.has_focus() else _key(event)
	elif event is InputEventJoypadButton:
		used = _pad_button(event)
	elif event is InputEventJoypadMotion:
		used = _pad_stick(event)
	elif event is InputEventMouseButton:
		used = event.pressed and _close_action(event)
	if used:
		get_viewport().set_input_as_handled()


## Mentre s'escriu a la cerca, les lletres són seves.
func _typing_key(event: InputEventKey) -> bool:
	match event.keycode:
		KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_DOWN:
			_search.release_focus()
			return true
		KEY_TAB:
			_step_category(-1 if event.shift_pressed else 1)
			return true
	return false


func _key(event: InputEventKey) -> bool:
	if KEY_DIRECTIONS.has(event.keycode):
		_grid.move_selection(KEY_DIRECTIONS[event.keycode])
		return true
	match event.keycode:
		KEY_TAB:
			_step_category(-1 if event.shift_pressed else 1)
			return true
		KEY_ESCAPE:
			if not event.echo:
				close()
			return true
		KEY_ENTER, KEY_KP_ENTER, KEY_E:
			if not event.echo:
				choose(_grid.selected)
			return true
		KEY_F:
			_search.grab_focus()
			_search.select_all()
			return true
	return _close_action(event)


func _close_action(event: InputEvent) -> bool:
	if not InputMap.has_action(&"build_catalog") or not event.is_action_pressed(&"build_catalog"):
		return false
	close()
	return true


func _pad_button(event: InputEventJoypadButton) -> bool:
	if PAD_DIRECTIONS.has(event.button_index):
		_hold(PAD_DIRECTIONS[event.button_index] if event.pressed else Vector2i.ZERO)
		return true
	if not event.pressed:
		return false
	match event.button_index:
		JOY_BUTTON_A:
			choose(_grid.selected)
			return true
		JOY_BUTTON_B:
			close()
			return true
		JOY_BUTTON_LEFT_SHOULDER:
			_step_category(-1)
			return true
		JOY_BUTTON_RIGHT_SHOULDER:
			_step_category(1)
			return true
	return _close_action(event)


func _pad_stick(event: InputEventJoypadMotion) -> bool:
	if event.axis != JOY_AXIS_LEFT_X and event.axis != JOY_AXIS_LEFT_Y:
		return false
	var across := event.axis == JOY_AXIS_LEFT_X
	var side := int(signf(event.axis_value))
	var direction := Vector2i(side, 0) if across else Vector2i(0, side)
	if absf(event.axis_value) >= STICK_ON:
		if _held != direction:
			_hold(direction)
	elif absf(event.axis_value) <= STICK_OFF and (_held.x if across else _held.y) != 0:
		_hold(Vector2i.ZERO)
	return true


func _hold(direction: Vector2i) -> void:
	_held = direction
	_repeat = REPEAT_FIRST
	if direction != Vector2i.ZERO:
		_search.release_focus()
		_grid.move_selection(direction)


func _process(delta: float) -> void:
	if _held != Vector2i.ZERO:
		_repeat -= delta
		if _repeat <= 0.0:
			_repeat = REPEAT_NEXT
			_grid.move_selection(_held)
	if _detail_wait > 0.0:
		_detail_wait -= delta
		if _detail_wait <= 0.0:
			_refresh_detail()


# --- Categories, cerca i selecció ----------------------------------------------

func _set_category(category: StringName) -> void:
	_search.release_focus()
	if category == _category:
		return
	_category = category
	_grid.scroll_vertical = 0
	_apply_filter()


func _step_category(step: int) -> void:
	var order: Array = _tabs.keys()
	_set_category(order[posmod(order.find(_category) + step, order.size())])


func _on_search_changed(_text: String) -> void:
	_grid.scroll_vertical = 0
	_apply_filter()


## Tria les peces de la categoria que passen la cerca i compta les de totes.
func _apply_filter() -> void:
	var words := MenuStyle.search_key(_search.text).split(" ", false)
	var stored := _zone.stored_ids()
	var counts := {ALL: 0, STORED: 0}
	var shown: Array[StringName] = []
	for id in BuildCatalog.ids():
		var info := BuildCatalog.entry(id)
		if not _matches(info, words):
			continue
		var in_store := stored.has(id)
		var category: StringName = info["category"]
		counts[ALL] += 1
		counts[STORED] += 1 if in_store else 0
		counts[category] = int(counts.get(category, 0)) + 1
		if _category in [ALL, category] or (_category == STORED and in_store):
			shown.append(id)
	for tab in _tabs:
		_style_tab(tab, int(counts.get(tab, 0)))
	_grid.show_pieces(_zone, shown, "El magatzem és buit." if _category == STORED and words.is_empty()
		else "Cap peça aquí.\nN'hi ha %d a TOT." % counts[ALL])
	_refresh_detail()


static func _matches(info: Dictionary, words: PackedStringArray) -> bool:
	if words.is_empty():
		return true
	var key := MenuStyle.search_key(info["name"])
	for word in words:
		if not key.contains(word):
			return false
	return true


func _on_selected(_id: StringName) -> void:
	_search.release_focus()
	var now := Time.get_ticks_msec()
	if now - _last_select < 2000.0 * DETAIL_DELAY:
		_detail_wait = DETAIL_DELAY
	else:
		_refresh_detail()
	_last_select = now


# --- Textos --------------------------------------------------------------------

func _refresh_detail() -> void:
	_detail_wait = 0.0
	if _zone != null:
		_detail.show_piece(_zone, _grid.selected)


func _refresh_limits() -> void:
	var full := _zone.piece_count() >= _zone.piece_limit
	_limits.text = "%sPECES %d / %d     LLUMS %d / %d" % ["✗ ZONA PLENA     " if full else "",
		_zone.piece_count(), _zone.piece_limit, _zone.light_count(), _zone.light_limit]
	paint(_limits, BAD if full else MenuStyle.TEXT)


func _refresh_hints(_device: StringName = &"") -> void:
	_hints.text = "[Creu] Triar   ·   [A] Col\u200c·locar   ·   [LB] [RB] Categoria   ·   [B] Tancar" \
		if ControlBindings.is_gamepad() else \
		"[↑ ↓ ← →] Triar   ·   [Enter] Col\u200c·locar   ·   [Tab] Categoria   ·   [F] Cercar   ·   [Esc] Tancar"


# --- Construcció de la interfície ----------------------------------------------

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = PANEL_SIZE
	center.add_child(_panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	_panel.add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	_title = MenuStyle.label("", 26, MenuStyle.GOLD)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title)
	_limits = MenuStyle.label("", 16, MenuStyle.TEXT)
	header.add_child(_limits)
	root.add_child(MenuStyle.divider())

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 14)
	root.add_child(body)
	body.add_child(_build_categories())
	body.add_child(MenuStyle.vseparator())
	body.add_child(_build_grid())
	body.add_child(MenuStyle.vseparator())
	_detail = Detail.new()
	_detail.place_pressed.connect(func() -> void: choose(_grid.selected))
	body.add_child(_detail)

	_hints = MenuStyle.label("", 13, MenuStyle.TEXT_MUTED)
	_hints.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_hints)


func _build_categories() -> Control:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.x = SIDE_WIDTH
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	Grid.style_bar(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	var rows: Array = [{"id": ALL, "label": "TOT"}, {"id": STORED, "label": "MAGATZEM"}]
	for row in rows + BuildCatalog.categories():
		var button := Button.new()
		button.text = row["label"]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.clip_text = true
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size.y = 32
		button.pressed.connect(_set_category.bind(row["id"]))
		var count := MenuStyle.label("", 13, MenuStyle.TEXT_MUTED)
		count.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		count.offset_right = -12
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		button.add_child(count)
		list.add_child(button)
		_tabs[row["id"]] = button
	return scroll


func _style_tab(category: StringName, amount: int) -> void:
	var button: Button = _tabs[category]
	var chosen := category == _category
	MenuStyle.style_choice_button(button, 15, chosen)
	if not chosen:
		button.add_theme_color_override("font_color", MenuStyle.GOLD)
	for state in ["normal", "hover", "pressed"]:
		_tighten(button.get_theme_stylebox(state))
	var count := button.get_child(0) as Label
	count.text = str(amount)
	count.add_theme_constant_override("outline_size", 0)
	count.add_theme_color_override("font_color", MenuStyle.INK if chosen else MenuStyle.TEXT_MUTED)
	button.modulate.a = 1.0 if chosen or amount > 0 else 0.5


static func _tighten(style: StyleBoxFlat) -> void:
	style.content_margin_left = 12
	style.content_margin_right = 38
	style.content_margin_top = 4
	style.content_margin_bottom = 4


func _build_grid() -> Control:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 10)
	_search = LineEdit.new()
	_search.placeholder_text = "Cerca una peça..."
	_search.clear_button_enabled = true
	_search.focus_mode = Control.FOCUS_CLICK
	_search.custom_minimum_size.y = 38
	_search.add_theme_font_size_override("font_size", 16)
	_search.add_theme_color_override("font_color", MenuStyle.TEXT)
	_search.add_theme_color_override("font_placeholder_color", MenuStyle.TEXT_MUTED)
	var normal := MenuStyle.button_normal()
	var focus := MenuStyle.button_highlight()
	_tighten(normal)
	_tighten(focus)
	_search.add_theme_stylebox_override("normal", normal)
	_search.add_theme_stylebox_override("focus", focus)
	_search.text_changed.connect(_on_search_changed)
	column.add_child(_search)

	_grid = Grid.new()
	_grid.selected_changed.connect(_on_selected)
	_grid.activated.connect(choose)
	column.add_child(_grid)
	return column
