class_name CraftingScreen
extends Control
## Pantalla del banc de fabricació (modal, estil art decó).
##
## Quatre pestanyes:
##   - **CREAR:** receptes d'objectes (remeis, municions, bateries, armes...).
##   - **MODIFICAR:** millores per a les armes que portes (mires, canons...).
##   - **REPARAR:** armes amb durabilitat esgotada o gastada. Les de Rovell
##     només consumeixen matèries primeres; la resta, un Kit de reparació.
##     No requereix Mecànica ni Electrònica.
##   - **RACIONS:** converteix qualsevol menjar de l'inventari en racions, la
##     moneda dels viatges de llarg abast.
##
## Cada entrada mostra l'habilitat necessària (Mecànica, Electrònica o
## Supervivència), els materials que falten i el resultat. Les accions es fan
## amb el ratolí o amb `↑↓` per triar i `E`/Enter per executar. Es tanca amb Esc.

signal closed

const GOLD := MenuStyle.GOLD
const GOLD_DIM := MenuStyle.GOLD_DIM
const TEXT_SOFT := MenuStyle.TEXT
const GOOD := Color(0.40, 0.75, 0.50)
const BAD := Color(0.88, 0.38, 0.30)

const ROW_HEIGHT := 56
const ROW_ICON_SIZE := 38
const ROW_PAD_H := 10
const ROW_PAD_V := 6

enum Mode { CREATE, MODIFY, REPAIR, RATIONS }

var _mode: int = Mode.CREATE
var _selected := 0
var _entries: Array = []
var _tab_buttons: Array[Button] = []
## Arma seleccionada dins de MODIFICAR (-1 = encara som a la llista d'armes).
var _selected_weapon_index := -1
var _selected_weapon_id: StringName = &""
## Quantitat a fabricar. -1 = tot el que es pugui (per a les racions, com abans).
var _craft_quantity := 1
## A RACIONS, per defecte es converteix tota la pila; el selector ho pot canviar.
var _ration_all := true
var _qty_row: HBoxContainer
var _qty_spin: SpinBox
var _qty_all_check: CheckButton
var _max_craft_btn: Button
var _repair_all_btn: Button
var _repair_confirm: ConfirmationDialog
var _skill_filter_row: HBoxContainer
var _skill_filter_option: OptionButton
## Filtre d'habilitat actiu a CREAR (&"" = totes).
var _filter_skill: StringName = &""

var _skill_label: Label
var _list_header: Label
var _back_btn: Button
var _list: VBoxContainer
var _detail_icon: TextureRect
var _detail_name: Label
var _detail_desc: Label
var _detail_skill: Label
var _detail_materials: Label
var _detail_status: Label
var _detail_stats: Label
var _detail_compare: Label
var _pin_btn: Button
var _rename_input: LineEdit
var _rename_target_index := -1
var _rename_target_id: StringName = &""
var _action_btn: Button
var _feedback: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()
	GameState.inventory_changed.connect(_on_state_changed)
	GameState.attribute_changed.connect(_on_attribute_changed)
	GameState.equipment_changed.connect(_on_equipment_changed)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	# Mentre s'escriu un nom, el LineEdit té prioritat. Esc només li treu el
	# focus; un segon Esc tanca la pantalla.
	if _rename_input != null and _rename_input.visible and _rename_input.has_focus():
		if event.keycode == KEY_ESCAPE:
			_rename_input.release_focus()
			get_viewport().set_input_as_handled()
		return
	match event.keycode:
		KEY_ESCAPE:
			_close()
			get_viewport().set_input_as_handled()
		KEY_TAB:
			_set_mode((_mode + 1) % _tab_buttons.size())
			get_viewport().set_input_as_handled()
		KEY_1:
			_set_mode(Mode.CREATE)
			get_viewport().set_input_as_handled()
		KEY_2:
			_set_mode(Mode.MODIFY)
			get_viewport().set_input_as_handled()
		KEY_3:
			_set_mode(Mode.REPAIR)
			get_viewport().set_input_as_handled()
		KEY_4:
			_set_mode(Mode.RATIONS)
			get_viewport().set_input_as_handled()
		KEY_UP:
			_move_selection(-1)
			get_viewport().set_input_as_handled()
		KEY_DOWN:
			_move_selection(1)
			get_viewport().set_input_as_handled()
		KEY_ENTER, KEY_KP_ENTER, KEY_E:
			_perform_action()
			get_viewport().set_input_as_handled()
		KEY_F:
			if _mode == Mode.CREATE:
				_toggle_pin()
			get_viewport().set_input_as_handled()


# --- Obrir i tancar ----------------------------------------------------------

func open() -> void:
	_mode = Mode.CREATE
	_selected = 0
	_selected_weapon_index = -1
	_selected_weapon_id = &""
	_craft_quantity = 1
	_ration_all = true
	_filter_skill = &""
	if _skill_filter_option != null:
		_skill_filter_option.select(0)
	if _qty_spin != null:
		_qty_spin.set_value_no_signal(1)
		_qty_spin.editable = false
	if _qty_all_check != null:
		_qty_all_check.set_pressed_no_signal(true)
	if _repair_confirm != null and _repair_confirm.visible:
		_repair_confirm.hide()
	visible = true
	_feedback.text = ""
	_refresh()
	get_viewport().gui_release_focus()


func _close() -> void:
	if _repair_confirm != null and _repair_confirm.visible:
		_repair_confirm.hide()
	visible = false
	closed.emit()


# --- Mode i selecció ---------------------------------------------------------

func _set_mode(mode: int) -> void:
	if _mode == mode:
		return
	_mode = mode
	_selected = 0
	_selected_weapon_index = -1
	_selected_weapon_id = &""
	_feedback.text = ""
	_refresh()


func _move_selection(delta: int) -> void:
	if _entries.is_empty():
		return
	_selected = clampi(_selected + delta, 0, _entries.size() - 1)
	_refresh()


func _selected_entry() -> Dictionary:
	if _entries.is_empty() or _selected < 0 or _selected >= _entries.size():
		return {}
	return _entries[_selected]


# --- Acció principal ---------------------------------------------------------

func _perform_action() -> void:
	var entry := _selected_entry()
	if entry.is_empty():
		return
	var kind := String(entry.get("kind", ""))
	if kind == "weapon":
		_select_weapon(int(entry.get("index", -1)), StringName(entry.get("id", &"")))
		return
	var check: Dictionary = entry.get("check", {})
	if not bool(check.get("ok", false)):
		_set_status(String(check.get("reason", "No es pot fer ara mateix.")), BAD)
		return
	if kind == "recipe":
		var crafted := 0
		var total := 0
		for _i in range(maxi(1, _craft_quantity)):
			var current := Crafting.check_recipe(StringName(entry.get("id", &"")))
			if not bool(current.get("ok", false)):
				break
			if not Crafting.craft(StringName(entry.get("id", &""))):
				break
			crafted += 1
			total += int(current.get("output_count", 1))
		_flash_result(crafted > 0, "FET: %d × %s" % [total, String(entry.get("name", "objecte"))] \
			if crafted > 0 else "No s'ha pogut fabricar.")
		if crafted > 0:
			_refresh()
		return
	if kind == "repair":
		var repaired := Crafting.repair_at(int(entry.get("index", -1)))
		_flash_result(repaired, "ARMA REPARADA" if repaired else "No s'ha pogut reparar.")
		if repaired:
			_refresh()
		return
	if kind == "ration":
		var ration_count := -1 if _ration_all else _craft_quantity
		var converted := Crafting.convert_food_at(
			int(entry.get("index", -1)), ration_count
		)
		if bool(converted.get("ok", false)):
			_flash_result(true, "RACIONS: +%d" % int(converted.get("count", 0)))
			_refresh()
		else:
			_flash_result(false, String(converted.get("reason", "No s'ha pogut convertir.")))
		return
	var result: Dictionary = {}
	if kind == "mod":
		result = Crafting.apply_mod_at(
			int(entry.get("index", -1)), StringName(entry.get("id", &""))
		)
	elif kind == "rename":
		result = Crafting.rename_at(
			int(entry.get("index", -1)), _rename_input.text
		)
	elif kind == "dismantle":
		result = Crafting.dismantle_at(int(entry.get("index", -1)))
	if bool(result.get("ok", false)):
		if kind == "dismantle":
			_selected_weapon_index = -1
			_selected_weapon_id = &""
			_flash_result(true, "DESMUNTADA: " + _yield_summary(result.get("yields", {})))
		else:
			var new_def: ItemDef = result.get("def", null) as ItemDef
			if new_def != null:
				_selected_weapon_id = new_def.id
			_selected_weapon_index = int(result.get("index", -1))
			_flash_result(true, "FET: " + String(entry.get("name", "arma")))
		_refresh()
		if kind == "rename" and String(_selected_entry().get("kind", "")) == "rename":
			_rename_input.grab_focus()
			_rename_input.select_all()
	else:
		_flash_result(false, String(result.get("reason", "No s'ha pogut completar.")))


## Fixa o treu la recepta seleccionada del HUD.
func _toggle_pin() -> void:
	if _mode != Mode.CREATE:
		return
	var entry := _selected_entry()
	if String(entry.get("kind", "")) != "recipe":
		return
	var recipe_id := StringName(entry.get("id", &""))
	var pinned := GameState.toggle_pinned_recipe(recipe_id)
	if pinned == recipe_id:
		_flash_result(true, "RECEPTA FIXADA AL HUD: %s" % String(entry.get("name", "recepta")))
	else:
		_flash_result(true, "RECEPTA TREFETA DEL HUD")
	_update_detail()


func _flash_result(ok: bool, text: String) -> void:
	_feedback.text = text
	_feedback.add_theme_color_override("font_color", GOOD if ok else BAD)


# --- Construcció de la interfície -------------------------------------------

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
	panel.custom_minimum_size = Vector2(1040, 680)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	panel.add_child(root)

	# Capçalera.
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := MenuStyle.label("BANC DE FABRICACIÓ", 26, GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_skill_label = MenuStyle.label("", 16, GOLD_DIM)
	_skill_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(_skill_label)
	header.add_child(MenuStyle.label("   [Esc] tancar", 13, GOLD_DIM))

	root.add_child(_separator())

	# Pestanyes.
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	root.add_child(tabs)
	for spec in [
		["CREAR", Mode.CREATE],
		["MODIFICAR", Mode.MODIFY],
		["REPARAR", Mode.REPAIR],
		["RACIONS", Mode.RATIONS],
	]:
		var btn := Button.new()
		btn.text = String(spec[0])
		btn.custom_minimum_size = Vector2(170, 40)
		MenuStyle.style_button(btn, 17)
		var mode := int(spec[1])
		btn.pressed.connect(_set_mode.bind(mode))
		tabs.add_child(btn)
		_tab_buttons.append(btn)

	root.add_child(_separator())

	# Filtre d'habilitat (només a CREAR).
	_skill_filter_row = HBoxContainer.new()
	_skill_filter_row.add_theme_constant_override("separation", 8)
	_skill_filter_row.add_child(MenuStyle.label("HABILITAT", 13, GOLD_DIM))
	_skill_filter_option = OptionButton.new()
	_skill_filter_option.custom_minimum_size = Vector2(190, 0)
	MenuStyle.style_button(_skill_filter_option, 13)
	for entry in [
		["TOTES LES HABILITATS", &""],
		["MECÀNICA", Attribute.MECANICA],
		["ELECTRÒNICA", Attribute.ELECTRONICA],
	]:
		_skill_filter_option.add_item(String(entry[0]))
		_skill_filter_option.set_item_metadata(
			_skill_filter_option.item_count - 1, String(entry[1])
		)
	_skill_filter_option.select(0)
	_skill_filter_option.item_selected.connect(func(index: int) -> void:
		_filter_skill = StringName(String(_skill_filter_option.get_item_metadata(index)))
		_selected = 0
		_refresh()
	)
	_skill_filter_row.add_child(_skill_filter_option)
	root.add_child(_skill_filter_row)
	root.add_child(_separator())

	# Cos: llista a l'esquerra, detall a la dreta.
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 18)
	root.add_child(body)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.custom_minimum_size = Vector2(460, 0)
	body.add_child(left)
	var list_header_row := HBoxContainer.new()
	list_header_row.add_theme_constant_override("separation", 8)
	left.add_child(list_header_row)
	_list_header = MenuStyle.label("RECEPTES", 18, GOLD)
	_list_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_header_row.add_child(_list_header)
	_back_btn = Button.new()
	_back_btn.text = "← ARMES"
	_back_btn.custom_minimum_size = Vector2(110, 0)
	MenuStyle.style_button(_back_btn, 13)
	_back_btn.visible = false
	_back_btn.pressed.connect(_back_to_weapons)
	list_header_row.add_child(_back_btn)
	_repair_all_btn = Button.new()
	_repair_all_btn.text = "REPARAR-HO TOT"
	_repair_all_btn.custom_minimum_size = Vector2(150, 0)
	MenuStyle.style_button(_repair_all_btn, 12, true)
	_repair_all_btn.visible = false
	_repair_all_btn.pressed.connect(_repair_all)
	list_header_row.add_child(_repair_all_btn)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 5)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	left.add_child(scroll)

	body.add_child(_vseparator())

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	body.add_child(right)

	var detail_header := HBoxContainer.new()
	detail_header.add_theme_constant_override("separation", 12)
	right.add_child(detail_header)
	_detail_icon = TextureRect.new()
	_detail_icon.custom_minimum_size = Vector2(64, 64)
	_detail_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_detail_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	detail_header.add_child(_detail_icon)
	_detail_name = MenuStyle.label("—", 22, GOLD)
	_detail_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_header.add_child(_detail_name)

	_detail_desc = MenuStyle.label("", 15, TEXT_SOFT)
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_detail_desc)
	_detail_stats = MenuStyle.label("", 16, GOLD_DIM)
	_detail_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_detail_stats)
	_detail_compare = MenuStyle.label("", 14, TEXT_SOFT)
	_detail_compare.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_detail_compare)
	right.add_child(_separator())
	_detail_skill = MenuStyle.label("", 16, TEXT_SOFT)
	right.add_child(_detail_skill)
	_detail_materials = MenuStyle.label("", 15, TEXT_SOFT)
	_detail_materials.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_detail_materials)
	_rename_input = LineEdit.new()
	_rename_input.custom_minimum_size = Vector2(0, 40)
	_rename_input.max_length = 40
	_rename_input.placeholder_text = "Nom de l'arma"
	_rename_input.visible = false
	_rename_input.add_theme_font_size_override("font_size", 17)
	_rename_input.add_theme_color_override("font_color", TEXT_SOFT)
	_rename_input.add_theme_color_override("font_placeholder_color", GOLD_DIM)
	var le_normal := StyleBoxFlat.new()
	le_normal.bg_color = Color(0.04, 0.04, 0.05, 0.95)
	le_normal.border_color = GOLD_DIM
	le_normal.set_border_width_all(1)
	le_normal.set_corner_radius_all(3)
	le_normal.content_margin_left = 8
	le_normal.content_margin_right = 8
	var le_focus := le_normal.duplicate()
	le_focus.border_color = GOLD
	le_focus.set_border_width_all(2)
	_rename_input.add_theme_stylebox_override("normal", le_normal)
	_rename_input.add_theme_stylebox_override("focus", le_focus)
	_rename_input.text_submitted.connect(_on_rename_submitted)
	right.add_child(_rename_input)
	_detail_status = MenuStyle.label("", 15, GOLD_DIM)
	_detail_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(_detail_status)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(spacer)
	_qty_row = HBoxContainer.new()
	_qty_row.add_theme_constant_override("separation", 8)
	_qty_row.add_child(MenuStyle.label("Quantitat", 15, TEXT_SOFT))
	_qty_spin = SpinBox.new()
	_qty_spin.min_value = 1
	_qty_spin.max_value = 99
	_qty_spin.step = 1
	_qty_spin.value = 1
	_qty_spin.custom_minimum_size = Vector2(100, 0)
	_qty_spin.value_changed.connect(func(value: float) -> void:
		_craft_quantity = maxi(1, int(value))
		_ration_all = false
		if _qty_all_check != null:
			_qty_all_check.set_pressed_no_signal(false)
		_update_detail()
	)
	_qty_row.add_child(_qty_spin)
	_qty_row.add_child(MenuStyle.label("vegades", 13, GOLD_DIM))
	_qty_all_check = CheckButton.new()
	_qty_all_check.text = "TOT"
	_qty_all_check.visible = false
	_qty_all_check.add_theme_font_size_override("font_size", 13)
	_qty_all_check.toggled.connect(func(value: bool) -> void:
		_ration_all = value
		_qty_spin.editable = not value
		_update_detail()
	)
	_qty_row.add_child(_qty_all_check)
	_max_craft_btn = Button.new()
	_max_craft_btn.text = "CREAR EL MÀXIM"
	_max_craft_btn.custom_minimum_size = Vector2(150, 0)
	_max_craft_btn.visible = false
	MenuStyle.style_button(_max_craft_btn, 13, true)
	_max_craft_btn.pressed.connect(_craft_max)
	_qty_row.add_child(_max_craft_btn)
	right.add_child(_qty_row)
	_pin_btn = Button.new()
	_pin_btn.custom_minimum_size = Vector2(0, 38)
	_pin_btn.visible = false
	MenuStyle.style_button(_pin_btn, 15, true)
	_pin_btn.pressed.connect(_toggle_pin)
	right.add_child(_pin_btn)
	_action_btn = Button.new()
	_action_btn.custom_minimum_size = Vector2(0, 46)
	MenuStyle.style_button(_action_btn, 18)
	_action_btn.pressed.connect(_perform_action)
	right.add_child(_action_btn)

	root.add_child(_separator())
	_feedback = MenuStyle.label("", 15, GOOD)
	root.add_child(_feedback)
	root.add_child(MenuStyle.label(
		"[Clic] triar   [↑↓] moure's   [E] executar   [F] fixar recepta   [1/2/3/4 o Tab] canviar de pestanya   [Esc] tancar",
		13, GOLD_DIM
	))

	_repair_confirm = ConfirmationDialog.new()
	_repair_confirm.name = "ConfirmacioRepararTot"
	_repair_confirm.title = "REPARAR-HO TOT"
	_repair_confirm.ok_button_text = "REPARAR"
	_repair_confirm.cancel_button_text = "CANCEL·LAR"
	_repair_confirm.confirmed.connect(_confirm_repair_all)
	add_child(_repair_confirm)


func _scroll_text(lines: Array) -> String:
	var out: Array[String] = []
	for line in lines:
		out.append(String(line))
	return "\n".join(out)


func _separator() -> Control:
	var sep := HSeparator.new()
	sep.modulate = GOLD_DIM
	return sep


func _vseparator() -> Control:
	var sep := VSeparator.new()
	sep.modulate = GOLD_DIM
	return sep


# --- Refresc -----------------------------------------------------------------

func _refresh() -> void:
	if not visible:
		return
	_entries.clear()
	if _mode != Mode.MODIFY:
		_back_btn.visible = false
	if _mode == Mode.CREATE:
		_list_header.text = "RECEPTES" if _filter_skill.is_empty() \
			else "RECEPTES · %s" % Attribute.display_name(_filter_skill)
		for id in Crafting.recipe_ids():
			var check := Crafting.check_recipe(id)
			var out: ItemDef = check.get("output_def", Crafting.recipe_output(id)) as ItemDef
			if out == null:
				continue
			var skill := StringName(Crafting.recipe(id).get("skill", Attribute.MECANICA))
			if not _filter_skill.is_empty() and skill != _filter_skill:
				continue
			var count := int(check.get("output_count", 1))
			_entries.append({
				"kind": "recipe",
				"id": id,
				"skill": skill,
				"name": "%s ×%d" % [out.display_name, count],
				"icon": out.icon,
				"subtitle": "%s %d" % [
					Attribute.display_name(StringName(check.get("skill", Attribute.MECANICA))),
					int(check.get("skill_required", 0)),
				],
				"ok": bool(check.get("ok", false)),
				"check": check,
			})
	elif _mode == Mode.MODIFY:
		_refresh_modify()
	elif _mode == Mode.RATIONS:
		_refresh_rations()
	else:
		_list_header.text = "ARMES A REPARAR"
		var stacks := GameState.inventory.stacks()
		for i in range(stacks.size()):
			var stack: Dictionary = stacks[i]
			var def: ItemDef = stack.get("def", null) as ItemDef
			if def == null or not def.is_durable():
				continue
			var current := float(stack.get("durability", def.max_durability))
			if current >= def.max_durability - 0.0001:
				continue
			var check := Crafting.check_repair_at(i)
			var cost := "Kit de reparació" if bool(check.get("uses_kit", false)) \
				else "Matèries primeres"
			_entries.append({
				"kind": "repair",
				"id": def.id,
				"index": i,
				"name": def.display_name,
				"icon": def.icon,
				"subtitle": "Durabilitat %d/%d · %s" % [
					roundi(current), roundi(def.max_durability), cost,
				],
				"ok": bool(check.get("ok", false)),
				"check": check,
			})
	_clamp_selection()
	_rebuild_list()
	_update_tabs()
	_update_detail()
	_update_skills()
	if _repair_all_btn != null:
		_repair_all_btn.visible = _mode == Mode.REPAIR and not _entries.is_empty()
	if _qty_row != null:
		_qty_row.visible = _mode == Mode.CREATE or _mode == Mode.RATIONS
	if _qty_all_check != null:
		_qty_all_check.visible = _mode == Mode.RATIONS
	if _max_craft_btn != null:
		_max_craft_btn.visible = _mode == Mode.CREATE
	if _skill_filter_row != null:
		_skill_filter_row.visible = _mode == Mode.CREATE
	if _qty_spin != null:
		if _mode == Mode.RATIONS:
			_qty_spin.editable = not _ration_all
		elif _mode == Mode.CREATE:
			_qty_spin.editable = true


## Botó CREAR EL MÀXIM: calcula quantes vegades es pot fer la recepta i les
## fabrica totes de cop.
func _craft_max() -> void:
	if _mode != Mode.CREATE:
		return
	var entry := _selected_entry()
	if String(entry.get("kind", "")) != "recipe":
		return
	var recipe_id := StringName(entry.get("id", &""))
	var max_count := Crafting.max_craftable(recipe_id)
	if max_count <= 0:
		_flash_result(false, "No es pot fabricar cap unitat ara mateix.")
		return
	_craft_quantity = max_count
	if _qty_spin != null:
		_qty_spin.max_value = maxf(_qty_spin.max_value, float(max_count))
		_qty_spin.set_value_no_signal(float(max_count))
	_perform_action()


## REPARAR-HO TOT: abans de tocar res mostra el cost total i demana confirmació.
func _repair_all() -> void:
	var plan := Crafting.repair_all_plan()
	if int(plan.get("count", 0)) <= 0:
		_flash_result(false, "No hi ha cap arma que es pugui reparar.")
		return
	var cost_text := Crafting.repair_all_cost_text(plan.get("costs", {}))
	_repair_confirm.dialog_text = (
		"Vols reparar %d armes?\nCost total: %s"
	) % [int(plan.count), cost_text]
	_repair_confirm.popup_centered()


func _confirm_repair_all() -> void:
	var repaired := Crafting.repair_all()
	if repaired > 0:
		_flash_result(true, "REPARADES: %d armes" % repaired)
		_refresh()
	else:
		_flash_result(false, "No hi ha cap arma que es pugui reparar.")


func _refresh_rations() -> void:
	_list_header.text = "MENJAR PER CONVERTIR"
	for entry in Crafting.food_stacks():
		var def: ItemDef = entry.get("def", null) as ItemDef
		if def == null:
			continue
		var count := int(entry.get("count", 0))
		var per_unit := Crafting.ration_yield_for(def)
		var check := Crafting.check_ration_at(int(entry.get("index", -1)))
		_entries.append({
			"kind": "ration",
			"id": def.id,
			"index": int(entry.get("index", -1)),
			"def": def,
			"name": "%s ×%d" % [def.display_name, count],
			"icon": def.icon,
			"subtitle": "%d ració%s per unitat" % [
				per_unit, "" if per_unit == 1 else "ns",
			],
			"ok": bool(check.get("ok", false)),
			"check": check,
		})


func _refresh_modify() -> void:
	var stack := _selected_weapon_stack()
	if stack.is_empty():
		# Encara no hem triat cap arma: mostrem només les armes de l'inventari.
		_selected_weapon_index = -1
		_selected_weapon_id = &""
		_back_btn.visible = false
		_list_header.text = "ARMES DE L'INVENTARI"
		var stacks := GameState.inventory.stacks()
		for i in range(stacks.size()):
			var entry: Dictionary = stacks[i]
			var def: ItemDef = entry.get("def", null) as ItemDef
			if def == null or not def.is_weapon():
				continue
			var durability := float(entry.get("durability", def.max_durability))
			var durability_text := ""
			if def.is_durable():
				durability_text = "  ·  DURO %.0f/%.0f" % [
					durability, def.max_durability,
				]
			_entries.append({
				"kind": "weapon",
				"id": def.id,
				"index": i,
				"def": def,
				"name": def.display_name,
				"icon": def.icon,
				"subtitle": "Mal %.1f · %s%s" % [
					def.base_damage,
					Attribute.display_name(def.damage_type),
					durability_text,
				],
				"ok": true,
				"trailing": "EQUIPADA" if GameState.is_stack_equipped(
					def, int(entry.get("uid", 0))
				) else "TRIAR",
				"trailing_color": GOLD,
				"check": {},
			})
		return
	var weapon: ItemDef = stack.get("def", null) as ItemDef
	_list_header.text = "MILLORES · " + weapon.display_name
	_back_btn.visible = true
	for mod_id in Crafting.available_mods_for(weapon):
		var check := Crafting.check_mod_at(_selected_weapon_index, mod_id)
		var m := Crafting.mod(mod_id)
		var crit_bonus := ""
		if m.has("crit_chance_bonus"):
			crit_bonus += " · Crít. +%d%%" % roundi(
				float(m.get("crit_chance_bonus", 0.0)) * 100.0
			)
		if m.has("crit_multiplier_bonus"):
			crit_bonus += " · Crít. ×+%.2f" % float(
				m.get("crit_multiplier_bonus", 0.0)
			)
		_entries.append({
			"kind": "mod",
			"id": mod_id,
			"index": _selected_weapon_index,
			"weapon": weapon,
			"name": _capitalize(String(m.get("label", mod_id))),
			"icon": weapon.icon,
			"subtitle": "Mal +%.1f · %s %d%s" % [
				float(m.get("damage_bonus", 0.0)),
				Attribute.display_name(StringName(m.get("skill", Attribute.MECANICA))),
				int(m.get("skill_required", 0)),
				crit_bonus,
			],
			"ok": bool(check.get("ok", false)),
			"check": check,
		})
	_entries.append({
		"kind": "rename",
		"id": &"rename",
		"index": _selected_weapon_index,
		"weapon": weapon,
		"name": "Canviar el nom",
		"icon": weapon.icon,
		"subtitle": "Posa un nom propi a aquesta arma",
		"ok": true,
		"trailing": "GRATIS",
		"trailing_color": GOLD,
		"check": {"ok": true},
	})
	var dismantle := Crafting.check_dismantle_at(_selected_weapon_index)
	_entries.append({
		"kind": "dismantle",
		"id": &"dismantle",
		"index": _selected_weapon_index,
		"weapon": weapon,
		"name": "Desmuntar l'arma",
		"icon": weapon.icon,
		"subtitle": _yield_summary(dismantle.get("yields", {})),
		"ok": bool(dismantle.get("ok", false)),
		"check": dismantle,
	})


func _selected_weapon_stack() -> Dictionary:
	if _selected_weapon_index < 0:
		return {}
	var stack := GameState.inventory.stack_at(_selected_weapon_index)
	if stack.is_empty():
		return {}
	var def: ItemDef = stack.get("def", null) as ItemDef
	if def == null or not def.is_weapon():
		return {}
	if not _selected_weapon_id.is_empty() and def.id != _selected_weapon_id:
		return {}
	return stack


func _select_weapon(index: int, weapon_id: StringName) -> void:
	_selected_weapon_index = index
	_selected_weapon_id = weapon_id
	_selected = 0
	_back_btn.visible = false
	_refresh()


func _back_to_weapons() -> void:
	_selected_weapon_index = -1
	_selected_weapon_id = &""
	_selected = 0
	_rename_target_index = -1
	_rename_target_id = &""
	_refresh()


func _yield_summary(yields: Dictionary) -> String:
	if yields.is_empty():
		return "Sense materials recuperables"
	var parts: Array[String] = []
	for id in yields.keys():
		var def := ItemDB.by_id(StringName(id))
		var name := def.display_name if def != null else String(id)
		parts.append("%s ×%d" % [name, int(yields[id])])
	return "Recuperar: " + ", ".join(parts)


func _clamp_selection() -> void:
	if _entries.is_empty():
		_selected = 0
	else:
		_selected = clampi(_selected, 0, _entries.size() - 1)


func _rebuild_list() -> void:
	_clear(_list)
	if _entries.is_empty():
		var msg := "No hi ha cap entrada disponible."
		if _mode == Mode.REPAIR:
			msg = "Totes les armes estan en bon estat."
		elif _mode == Mode.MODIFY:
			msg = "No tens cap arma a l'inventari."
		elif _mode == Mode.RATIONS:
			msg = "No tens cap menjar per convertir."
		_list.add_child(MenuStyle.label(msg, 15, GOLD_DIM))
		return
	for i in range(_entries.size()):
		_list.add_child(_entry_row(_entries[i], i))


func _entry_row(entry: Dictionary, index: int) -> Button:
	var selected := index == _selected
	var ok := bool(entry.get("ok", false))
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.clip_contents = true
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.20, 0.16, 0.07, 0.95) if selected else Color(0.10, 0.095, 0.085, 0.9)
	style.border_color = GOLD if selected else (GOLD_DIM if ok else BAD.darkened(0.35))
	style.set_border_width_all(2 if selected else 1)
	style.set_corner_radius_all(3)
	style.content_margin_left = ROW_PAD_H
	style.content_margin_right = ROW_PAD_H
	style.content_margin_top = ROW_PAD_V
	style.content_margin_bottom = ROW_PAD_V
	btn.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate()
	hover.bg_color = Color(0.16, 0.14, 0.10, 0.95)
	hover.border_color = GOLD
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", style)
	btn.add_theme_stylebox_override("focus", hover)
	btn.pressed.connect(_on_row_pressed.bind(index))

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

	var icon: Texture2D = entry.get("icon", null) as Texture2D
	if icon != null:
		var tex := TextureRect.new()
		tex.texture = icon
		tex.custom_minimum_size = Vector2(ROW_ICON_SIZE, ROW_ICON_SIZE)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(tex)

	var text_col := VBoxContainer.new()
	text_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 0)
	row.add_child(text_col)
	var name_label := MenuStyle.label(String(entry.get("name", "")), 15, TEXT_SOFT)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_col.add_child(name_label)
	var sub := MenuStyle.label(String(entry.get("subtitle", "")), 12, GOLD_DIM)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_col.add_child(sub)

	var trailing := String(entry.get("trailing", ""))
	if trailing.is_empty():
		trailing = "A punt" if ok else "Falta"
	var trailing_color: Color = GOOD if ok else BAD
	if entry.has("trailing_color"):
		trailing_color = entry["trailing_color"]
	var status := MenuStyle.label(trailing, 13, trailing_color)
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(status)
	return btn


func _on_row_pressed(index: int) -> void:
	if index < 0 or index >= _entries.size():
		return
	var entry: Dictionary = _entries[index]
	if String(entry.get("kind", "")) == "weapon":
		_select_weapon(
			int(entry.get("index", -1)), StringName(entry.get("id", &""))
		)
		return
	_selected = index
	_refresh()
	if String(_selected_entry().get("kind", "")) == "rename":
		_rename_input.grab_focus()
		_rename_input.select_all()


func _update_tabs() -> void:
	for i in range(_tab_buttons.size()):
		var btn := _tab_buttons[i]
		var active := i == _mode
		btn.add_theme_stylebox_override(
			"normal", MenuStyle.button_highlight() if active else MenuStyle.button_normal()
		)
		btn.add_theme_color_override("font_color", GOLD if active else GOLD_DIM)
		btn.add_theme_color_override("font_hover_color", GOLD)


func _update_skills() -> void:
	_skill_label.text = "%s   ·   %s   ·   %s" % [
		Crafting.skill_tier_summary(Attribute.MECANICA),
		Crafting.skill_tier_summary(Attribute.ELECTRONICA),
		Crafting.skill_tier_summary(Attribute.SUPERVIVENCIA),
	]


func _skill_detail_text(check: Dictionary) -> String:
	var skill := StringName(check.get("skill", Attribute.MECANICA))
	var value := int(check.get("skill_value", GameState.get_attribute(skill)))
	var required := int(check.get("skill_required", 0))
	var next_tier := Crafting.next_skill_tier(value)
	var next_text := str(next_tier) if next_tier > 0 else "màxim"
	return "Habilitat: %s %d / %d  ·  següent tram: %s" % [
		String(check.get("skill_name", Attribute.display_name(skill))),
		value, required, next_text,
	]


func _update_detail() -> void:
	_detail_icon.texture = null
	_detail_desc.text = ""
	_detail_stats.text = ""
	_detail_skill.text = ""
	_detail_skill.add_theme_color_override("font_color", TEXT_SOFT)
	_detail_materials.text = ""
	_detail_materials.add_theme_color_override("font_color", TEXT_SOFT)
	_detail_status.text = ""
	_detail_compare.text = ""
	if _pin_btn != null:
		_pin_btn.visible = false
	_action_btn.disabled = true
	_action_btn.text = "FABRICAR [E]"
	var entry := _selected_entry()
	var kind := String(entry.get("kind", ""))
	if kind != "rename":
		_rename_input.visible = false
		_rename_target_index = -1
		_rename_target_id = &""
	if entry.is_empty():
		_detail_name.text = "—"
		_detail_desc.text = "No hi ha cap entrada disponible."
		return
	var check: Dictionary = entry.get("check", {})
	var out: ItemDef = check.get("output_def", null) as ItemDef
	_detail_icon.texture = entry.get("icon", null) as Texture2D
	_detail_name.text = String(entry.get("name", "—"))
	_detail_desc.text = out.description if out != null else ""
	if kind == "weapon":
		var weapon: ItemDef = entry.get("def", null) as ItemDef
		_detail_desc.text = "Selecciona aquesta arma per veure les millores que pot rebre, canviar-li el nom o desmuntar-la."
		if weapon != null:
			_detail_stats.text = "Mal base: %.1f (%s)   ·   Crític %d%% ×%.2f   ·   Cadència %s" % [
				weapon.base_damage, Attribute.display_name(weapon.damage_type),
				weapon.crit_percent(), weapon.crit_multiplier, weapon.cadence_text(),
			]
			var stack := GameState.inventory.stack_at(int(entry.get("index", -1)))
			if weapon.is_durable() and not stack.is_empty():
				var durability := float(stack.get("durability", weapon.max_durability))
				_detail_stats.text += "   ·   Durabilitat %d/%d" % [
					roundi(durability), roundi(weapon.max_durability),
				]
			if weapon.is_modified() and not weapon.mods.is_empty():
				var labels: Array[String] = []
				for mod_id in weapon.mods:
					labels.append(String(Crafting.mod(mod_id).get("label", mod_id)))
				_detail_stats.text += "   ·   Millores: " + ", ".join(labels)
		_set_status("Fes clic per obrir les opcions de l'arma.", GOLD_DIM)
		_action_btn.disabled = false
		_action_btn.text = "MILLORAR [E]"
		return
	if kind == "rename":
		var weapon: ItemDef = entry.get("weapon", null) as ItemDef
		var weapon_id := weapon.id if weapon != null else &""
		_detail_desc.text = "Posa un nom propi a aquesta arma. Es conserven el mal, les millores i la durabilitat."
		if weapon != null:
			_detail_stats.text = "Nom actual: " + weapon.display_name
		if not _rename_input.visible \
				or _rename_target_index != int(entry.get("index", -1)) \
				or _rename_target_id != weapon_id:
			_rename_input.text = weapon.display_name if weapon != null else ""
			_rename_target_index = int(entry.get("index", -1))
			_rename_target_id = weapon_id
		_rename_input.visible = true
		_set_status("Escriu un nom i prem Enter o el botó GUARDAR NOM.", GOLD_DIM)
		_action_btn.disabled = false
		_action_btn.text = "GUARDAR NOM"
		return
	if kind == "dismantle":
		var weapon: ItemDef = entry.get("weapon", null) as ItemDef
		_detail_desc.text = "Desmunta l'arma i en recupera materials. L'arma es perdrà."
		if weapon != null:
			_detail_stats.text = "Arma: %s   ·   Mal %.1f" % [
				weapon.display_name, weapon.base_damage,
			]
		_detail_skill.text = _skill_detail_text(check)
		_detail_skill.add_theme_color_override(
			"font_color", GOOD if bool(check.get("skill_ok", false)) else BAD
		)
		var yields: Dictionary = check.get("yields", {})
		var lines: Array = []
		for id in yields.keys():
			var def := ItemDB.by_id(StringName(id))
			var name := def.display_name if def != null else String(id)
			lines.append("• %s  ×%d" % [name, int(yields[id])])
		_detail_materials.text = "Recuperaràs:\n" + _scroll_text(lines)
		_detail_materials.add_theme_color_override("font_color", GOOD)
		var ok := bool(check.get("ok", false))
		_set_status(
			String(check.get("reason", "")) if not ok else "L'arma es desmuntarà.",
			GOLD_DIM if ok else BAD
		)
		_action_btn.disabled = not ok
		_action_btn.text = "DESMUNTAR [E]" if ok else "No es pot desmuntar"
		return
	if kind == "ration":
		var food: ItemDef = check.get("def", null) as ItemDef
		var take := int(check.get("count", 0))
		var per_unit := int(check.get("yield_per_unit", 0))
		var ration_count := int(check.get("output_count", 0))
		_detail_desc.text = "Converteix aquest menjar en racions. Les racions serveixen per pagar els viatges de llarg abast."
		_detail_stats.text = "Menjar: %s ×%d   ·   Racions: +%d (%d per unitat)" % [
			food.display_name if food != null else "—",
			take, ration_count, per_unit,
		]
		_detail_skill.text = _skill_detail_text(check)
		_detail_skill.add_theme_color_override(
			"font_color", GOOD if bool(check.get("skill_ok", false)) else BAD
		)
		_detail_materials.text = "Les racions no pesen gairebé res i s'apilen fins a 9999."
		_detail_materials.add_theme_color_override("font_color", GOLD_DIM)
		var ration_ok := bool(check.get("ok", false))
		_set_status(
			String(check.get("reason", "")) if not ration_ok else "Tot a punt.",
			GOLD_DIM if ration_ok else BAD
		)
		_action_btn.disabled = not ration_ok
		_action_btn.text = "CONVERTIR [E]" if ration_ok else "No es pot convertir"
		return
	if kind == "repair":
		var def: ItemDef = check.get("def", out) as ItemDef
		var current := float(check.get("current_durability", 0.0))
		var maximum := float(check.get("max_durability", 1.0))
		var cost := "1 Kit de reparació" if bool(check.get("uses_kit", false)) \
			else "Només matèries primeres"
		_detail_desc.text = "Reparar restaura la durabilitat al màxim. Cost: %s." % cost
		_detail_stats.text = "Durabilitat: %d / %d   ·   %s" % [
			roundi(current), roundi(maximum),
			Attribute.display_name(def.damage_type) if def != null else "—",
		]
	elif kind == "mod":
		var candidate: ItemDef = check.get("candidate", null) as ItemDef
		var m := Crafting.mod(StringName(entry.get("id", &"")))
		_detail_desc.text = String(m.get("description", ""))
		if candidate != null and out != null:
			_detail_stats.text = "Mal: %.1f → %.1f   ·   Valor: %d → %d" % [
				candidate.base_damage, out.base_damage,
				candidate.base_value, out.base_value,
			]
			_detail_desc.text += "\nArma: %s → %s" % [candidate.display_name, out.display_name]
	else:
		if out != null:
			_detail_stats.text = _item_stats(out, int(check.get("output_count", 1)))
		if kind == "recipe" and out != null:
			_pin_btn.visible = true
			_pin_btn.disabled = false
			_pin_btn.text = "TREURE DEL HUD [F]" \
				if GameState.pinned_recipe == StringName(entry.get("id", &"")) \
				else "FIXAR AL HUD [F]"
			var comparison := Crafting.compare_with_equipped(out)
			if not comparison.is_empty():
				_detail_compare.text = String(comparison.get("text", ""))
				_detail_compare.add_theme_color_override(
					"font_color", TEXT_SOFT if bool(comparison.get("has_equipped", false)) else GOLD_DIM
				)
	if bool(check.get("skill_ok", false)) or check.has("skill_name"):
		_detail_skill.text = _skill_detail_text(check)
		_detail_skill.add_theme_color_override(
			"font_color", GOOD if bool(check.get("skill_ok", false)) else BAD
		)
	var rows: Array = check.get("material_rows", [])
	if rows.is_empty():
		_detail_materials.text = ""
	else:
		var lines: Array = []
		for row in rows:
			lines.append("• %s  %d / %d" % [
				String(row.get("name", "?")),
				int(row.get("have", 0)),
				int(row.get("need", 0)),
			])
		_detail_materials.text = "Materials:\n" + _scroll_text(lines)
		_detail_materials.add_theme_color_override(
			"font_color", GOOD if bool(check.get("materials_ok", false)) else BAD
		)
	var ok := bool(check.get("ok", false))
	_set_status(String(check.get("reason", "")) if not ok else "Tot a punt.", GOLD_DIM if ok else BAD)
	_action_btn.disabled = not ok
	if kind == "mod":
		_action_btn.text = "APLICAR MILLORA [E]" if ok else "No es pot aplicar"
	elif kind == "repair":
		_action_btn.text = "REPARAR [E]" if ok else "No es pot reparar"
	else:
		_action_btn.text = "FABRICAR [E]" if ok else "No es pot fabricar"


func _item_stats(def: ItemDef, count: int) -> String:
	if def.is_weapon():
		return "Mal base: %.1f (%s)   ·   Crític %d%% ×%.2f   ·   Cadència %s   ·   ×%d" % [
			def.base_damage, Attribute.display_name(def.damage_type),
			def.crit_percent(), def.crit_multiplier, def.cadence_text(), count,
		]
	if def.is_consumable() and def.heal_amount > 0.0:
		return "Cura: %.0f PV   ·   ×%d" % [def.heal_amount, count]
	return "Pes: %.2f   ·   Valor: %d   ·   ×%d" % [def.weight, def.base_value, count]


func _set_status(text: String, color: Color) -> void:
	_detail_status.text = text
	_detail_status.add_theme_color_override("font_color", color)


# --- Senyals -----------------------------------------------------------------

func _on_state_changed() -> void:
	if visible:
		_refresh()


func _on_attribute_changed(_attr: StringName, _value: int) -> void:
	if visible:
		_refresh()


func _on_equipment_changed(_slot: StringName, _id: StringName) -> void:
	if visible and _mode == Mode.MODIFY:
		_refresh()


func _on_rename_submitted(_text: String) -> void:
	_perform_action()


# --- Utilitats ---------------------------------------------------------------

func _clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()


func _capitalize(text: String) -> String:
	if text.is_empty():
		return text
	return text.substr(0, 1).to_upper() + text.substr(1)
