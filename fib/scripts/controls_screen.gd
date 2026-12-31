class_name ControlsScreen
extends Control
## Pantalla de remapatge de tecles i botons (art decó).
##
## Mostra totes les accions del registre `ControlBindings` agrupades i dues
## columnes de bindings: teclat/ratolí i comandament. Fes clic en un binding i
## prem la nova tecla o botó; [Supr] restableix aquell binding i [Esc] en surt
## sense desar el capturat. Els eixos de moviment (palanca esquerra) són fixos.

signal closed

const GOLD := MenuStyle.GOLD
const GOLD_DIM := MenuStyle.GOLD_DIM
const TEXT_SOFT := MenuStyle.TEXT
const GROUP_ORDER := [
	ControlBindings.GROUP_MOVIMENT,
	ControlBindings.GROUP_COMBAT,
	ControlBindings.GROUP_INTERACCIO,
	ControlBindings.GROUP_INTERFICIE,
	ControlBindings.GROUP_CONSTRUCCIO,
]

var _panel: PanelContainer
var _list: VBoxContainer
var _profile_option: OptionButton
var _binding_buttons: Dictionary = {}
var _capturing := false
var _capture_action: StringName = &""
var _capture_kind := "kb"
var _capture_button: Button
var _capture_original := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()


func open() -> void:
	visible = true
	_capturing = false
	_capture_button = null
	_profile_option.select(ControlBindings.profile)
	_refresh_texts()


func close() -> void:
	if _capturing:
		_cancel_capture()
	visible = false
	closed.emit()


func is_capturing() -> bool:
	return _capturing


# --- Captura del nou binding ------------------------------------------------

func _input(event: InputEvent) -> void:
	if not visible or not _capturing:
		return
	# Esc cancel·la la captura (i no tanca la pantalla sencera).
	if event is InputEventKey and (event as InputEventKey).pressed \
			and (event as InputEventKey).keycode == KEY_ESCAPE:
		_cancel_capture()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and (event as InputEventKey).pressed \
			and (event as InputEventKey).echo:
		return
	if event is InputEventKey and (event as InputEventKey).pressed:
		var key := event as InputEventKey
		if key.keycode == KEY_DELETE or key.keycode == KEY_BACKSPACE:
			ControlBindings.reset_binding(_capture_action, _capture_kind)
			_finish_capture()
			get_viewport().set_input_as_handled()
			return
	var spec := ControlBindings.spec_from_event(event, _capture_kind)
	if spec.is_empty():
		# Si és un event del dispositiu equivocat, l'ignorem (no captura res).
		if event is InputEventKey or event is InputEventMouseButton \
				or event is InputEventJoypadButton or event is InputEventJoypadMotion:
			get_viewport().set_input_as_handled()
		return
	if ControlBindings.set_binding(_capture_action, _capture_kind, spec):
		_finish_capture()
	get_viewport().set_input_as_handled()


func _begin_capture(action: StringName, kind: String) -> void:
	if _capturing:
		_cancel_capture()
	# No es pot remapejar la palanca de moviment: és un eix fix.
	var info := ControlBindings.action_info(action)
	var pad_extra: Array = info.get("pad_extra", [])
	if kind == "pad" and not pad_extra.is_empty():
		return
	var buttons: Dictionary = _binding_buttons.get(String(action), {})
	var btn := buttons.get(kind, null) as Button
	if btn == null or btn.disabled:
		return
	_capturing = true
	_capture_action = action
	_capture_kind = kind
	_capture_button = btn
	_capture_original = btn.text
	btn.text = "Prem una tecla…" if kind == "kb" else "Prem un botó…"
	btn.grab_focus()


func _finish_capture() -> void:
	_capturing = false
	_capture_button = null
	_refresh_texts()


func _cancel_capture() -> void:
	if _capture_button != null:
		_capture_button.text = _capture_original
	_capturing = false
	_capture_button = null


# --- Construcció de la interfície -------------------------------------------

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.0, 0.0, 0.0, 0.72)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(860, 0)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(_panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	_panel.add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	var title := MenuStyle.label("REMAPATGE DE CONTROLS", 26, GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_profile_option = OptionButton.new()
	for i in range(ControlBindings.PROFILES):
		_profile_option.add_item("Perfil %d" % (i + 1))
	MenuStyle.style_button(_profile_option, 14)
	_profile_option.item_selected.connect(func(index: int) -> void:
		if _capturing:
			_cancel_capture()
		ControlBindings.set_profile(index)
		_refresh_texts())
	header.add_child(_profile_option)
	header.add_child(MenuStyle.label("[Esc] tornar", 13, GOLD_DIM))

	var intro := MenuStyle.label(
		"Fes clic en una tecla o botó i prem el nou control. [Supr] restableix el binding. Els eixos de moviment són fixos.",
		13, GOLD_DIM
	)
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(intro)
	root.add_child(MenuStyle.separator())

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 540)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 4)
	scroll.add_child(_list)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 8)
	_list.add_child(cols)
	var blank := Control.new()
	blank.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(blank)
	var kb_head := MenuStyle.label("TECLAT / RATOLÍ", 13, GOLD_DIM)
	kb_head.custom_minimum_size = Vector2(200, 0)
	kb_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cols.add_child(kb_head)
	var pad_head := MenuStyle.label("COMANDAMENT", 13, GOLD_DIM)
	pad_head.custom_minimum_size = Vector2(200, 0)
	pad_head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cols.add_child(pad_head)

	for group in GROUP_ORDER:
		var entries := []
		for entry in ControlBindings.ACTIONS:
			if String(entry.get("group", "")) == group:
				entries.append(entry)
		if entries.is_empty():
			continue
		var group_label := MenuStyle.label(group.to_upper(), 16, GOLD)
		_list.add_child(group_label)
		for entry in entries:
			_list.add_child(_build_row(entry))
		_list.add_child(Control.new())

	root.add_child(MenuStyle.separator())
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	root.add_child(footer)
	var reset_btn := Button.new()
	reset_btn.text = "RESTABLIR PER DEFECTE"
	MenuStyle.style_button(reset_btn, 15, true)
	reset_btn.pressed.connect(func() -> void:
		ControlBindings.reset_all()
		_refresh_texts()
	)
	footer.add_child(reset_btn)
	var back := Button.new()
	back.text = "TORNAR"
	MenuStyle.style_button(back, 16)
	back.pressed.connect(close)
	footer.add_child(back)


func _build_row(entry: Dictionary) -> Control:
	var action := StringName(entry.get("action", &""))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	var label := MenuStyle.label(String(entry.get("label", String(action))), 16, TEXT_SOFT)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)

	var kb_btn := Button.new()
	kb_btn.custom_minimum_size = Vector2(200, 34)
	MenuStyle.style_button(kb_btn, 14)
	kb_btn.focus_mode = Control.FOCUS_ALL
	kb_btn.pressed.connect(_begin_capture.bind(action, "kb"))
	row.add_child(kb_btn)

	var pad_btn := Button.new()
	pad_btn.custom_minimum_size = Vector2(200, 34)
	MenuStyle.style_button(pad_btn, 14)
	var info := ControlBindings.action_info(action)
	var pad_extra: Array = info.get("pad_extra", [])
	var fixed_axis: bool = not pad_extra.is_empty()
	if fixed_axis:
		# Files de moviment: la palanca és fixa i no es pot remapejar.
		pad_btn.disabled = true
		pad_btn.focus_mode = Control.FOCUS_NONE
	else:
		pad_btn.pressed.connect(_begin_capture.bind(action, "pad"))
	row.add_child(pad_btn)

	_binding_buttons[String(action)] = {"kb": kb_btn, "pad": pad_btn}
	return row


func _refresh_texts() -> void:
	for entry in ControlBindings.ACTIONS:
		var action := StringName(entry.get("action", &""))
		var buttons: Dictionary = _binding_buttons.get(String(action), {})
		var kb_btn := buttons.get("kb", null) as Button
		if kb_btn != null:
			kb_btn.text = ControlBindings.binding_text(action, "kb")
		var pad_btn := buttons.get("pad", null) as Button
		if pad_btn != null:
			if pad_btn.disabled:
				var pad_extra: Array = entry.get("pad_extra", [])
				pad_btn.text = "Palanca esquerra" if not pad_extra.is_empty() else "—"
			else:
				pad_btn.text = ControlBindings.binding_text(action, "pad")
