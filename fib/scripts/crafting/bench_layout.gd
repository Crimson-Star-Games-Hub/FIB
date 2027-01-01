class_name BenchLayout
extends RefCounted
## Munta la pantalla del banc de fabricació i en connecta els botons. Només crea i
## col·loca nodes: què hi surt ho decideix `CraftingScreen`.

const PANEL_SIZE := Vector2(1540, 960)
const SCREEN_MARGIN := 36.0
const LIST_WIDTH := 600.0
const TABS := ["CREAR", "MODIFICAR", "REPARAR", "RACIONS"]
const HELP := "[↑↓] triar   ·   [E] fer-ho   ·   [F] fixar recepta   ·   " \
	+ "[1-4 / Tab] canviar de pestanya   ·   [Esc] tancar"


static func build(s: CraftingScreen) -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(panel)
	var fit := func() -> void:
		panel.custom_minimum_size = PANEL_SIZE.min(s.get_viewport_rect().size - Vector2.ONE * SCREEN_MARGIN)
	s.resized.connect(fit)
	fit.call()

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	panel.add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := MenuStyle.label("BANC DE FABRICACIÓ", 30, MenuStyle.GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	s._skills = BenchSkills.new()
	s._skills.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	header.add_child(s._skills)
	root.add_child(MenuStyle.divider())

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	root.add_child(tabs)
	for mode in range(TABS.size()):
		var tab := _button(TABS[mode], 18, s._set_mode.bind(mode))
		tab.custom_minimum_size = Vector2(0, 44)
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(tab)
		s._tab_buttons.append(tab)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 22)
	root.add_child(body)
	body.add_child(_list_column(s))
	body.add_child(MenuStyle.vseparator())
	body.add_child(_detail_column(s))

	root.add_child(MenuStyle.separator())
	var footer := HBoxContainer.new()
	root.add_child(footer)
	s._feedback = MenuStyle.label("", 17, BenchDetail.GOOD)
	s._feedback.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(s._feedback)
	footer.add_child(MenuStyle.label(HELP, 14, MenuStyle.TEXT_MUTED))

	s._repair_confirm = ConfirmationDialog.new()
	s._repair_confirm.name = "ConfirmacioRepararTot"
	s._repair_confirm.title = "REPARAR-HO TOT"
	s._repair_confirm.ok_button_text = "REPARAR"
	s._repair_confirm.cancel_button_text = "CANCEL·LAR"
	s._repair_confirm.confirmed.connect(s._confirm_repair_all)
	s.add_child(s._repair_confirm)


static func _list_column(s: CraftingScreen) -> Control:
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(LIST_WIDTH, 0)
	column.add_theme_constant_override("separation", 10)
	var header := HBoxContainer.new()
	header.custom_minimum_size = Vector2(0, 38)
	header.add_theme_constant_override("separation", 10)
	column.add_child(header)
	s._back_btn = _button("← ARMES", 15, s._back_to_weapons)
	header.add_child(s._back_btn)
	s._list_header = MenuStyle.label("", 20, MenuStyle.GOLD)
	s._list_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s._list_header.clip_text = true
	s._list_header.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	header.add_child(s._list_header)
	s._repair_all_btn = _button("REPARAR-HO TOT", 15, s._repair_all)
	header.add_child(s._repair_all_btn)

	s._filter_row = HBoxContainer.new()
	s._filter_row.add_theme_constant_override("separation", 12)
	column.add_child(s._filter_row)
	s._skill_filter_option = OptionButton.new()
	s._skill_filter_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s._skill_filter_option.focus_mode = Control.FOCUS_NONE
	MenuStyle.style_button(s._skill_filter_option, 15)
	s._skill_filter_option.add_item("TOTES LES HABILITATS")
	s._skill_filter_option.set_item_metadata(0, "")
	for skill in BenchSkills.SKILLS:
		s._skill_filter_option.add_item(Attribute.display_name(skill).to_upper())
		s._skill_filter_option.set_item_metadata(s._skill_filter_option.item_count - 1, String(skill))
	s._skill_filter_option.item_selected.connect(s._on_skill_filter)
	s._filter_row.add_child(s._skill_filter_option)
	s._ready_check = _check("NOMÉS EL QUE PUC FER", s._on_ready_only)
	s._filter_row.add_child(s._ready_check)

	s._scroll = ScrollContainer.new()
	s._scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s._scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(s._scroll)
	s._list = VBoxContainer.new()
	s._list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s._list.add_theme_constant_override("separation", 5)
	s._scroll.add_child(s._list)
	return column


static func _detail_column(s: CraftingScreen) -> Control:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 10)
	s._detail = BenchDetail.new()
	s._detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s._detail_compare = s._detail.compare
	column.add_child(s._detail)

	s._rename_input = LineEdit.new()
	s._rename_input.custom_minimum_size = Vector2(0, 44)
	s._rename_input.max_length = 40
	s._rename_input.placeholder_text = "Nom de l'arma"
	s._rename_input.visible = false
	s._rename_input.add_theme_font_size_override("font_size", 18)
	s._rename_input.add_theme_color_override("font_color", MenuStyle.TEXT)
	s._rename_input.add_theme_color_override("font_placeholder_color", MenuStyle.TEXT_MUTED)
	s._rename_input.add_theme_stylebox_override("normal", MenuStyle.button_normal())
	s._rename_input.add_theme_stylebox_override("focus", MenuStyle.button_highlight())
	s._rename_input.text_submitted.connect(s._on_rename_submitted)
	column.add_child(s._rename_input)

	s._qty_row = HBoxContainer.new()
	s._qty_row.add_theme_constant_override("separation", 10)
	column.add_child(s._qty_row)
	s._qty_row.add_child(MenuStyle.label("QUANTITAT", 15, MenuStyle.GOLD))
	s._qty_spin = SpinBox.new()
	s._qty_spin.min_value = 1
	s._qty_spin.max_value = 99
	s._qty_spin.custom_minimum_size = Vector2(110, 0)
	s._qty_spin.value_changed.connect(s._on_quantity)
	s._qty_row.add_child(s._qty_spin)
	s._qty_all_check = _check("TOT", s._on_ration_all)
	s._qty_row.add_child(s._qty_all_check)
	s._max_craft_btn = _button("CREAR EL MÀXIM", 15, s._craft_max)
	s._qty_row.add_child(s._max_craft_btn)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s._qty_row.add_child(gap)
	s._pin_btn = _button("", 15, s._toggle_pin)
	s._qty_row.add_child(s._pin_btn)

	s._action_btn = _button("", 21, s._perform_action)
	s._action_btn.custom_minimum_size = Vector2(0, 54)
	s._action_btn.add_theme_color_override("font_disabled_color", MenuStyle.TEXT_MUTED)
	column.add_child(s._action_btn)
	return column


static func _button(text: String, size: int, action: Callable) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	MenuStyle.style_button(btn, size)
	btn.pressed.connect(action)
	return btn


static func _check(text: String, action: Callable) -> CheckButton:
	var btn := CheckButton.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 15)
	btn.toggled.connect(action)
	return btn
