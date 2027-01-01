class_name CraftingScreen
extends Control
## Pantalla del banc de fabricació (modal, estil art decó).
##
## Quatre pestanyes:
##   - **CREAR:** receptes d'objectes (remeis, municions, bateries, armes...).
##   - **MODIFICAR:** mires i altres millores per a les armes que portes. Cada
##     arma porta una sola mira; les que es treuen queden a l'armari
##     (`OpticRack`) i es tornen a muntar sense gastar materials.
##   - **REPARAR:** armes amb durabilitat esgotada o gastada. Les de Rovell
##     només consumeixen matèries primeres; la resta, un Kit de reparació.
##     No requereix Mecànica ni Electrònica.
##   - **RACIONS:** converteix qualsevol menjar de l'inventari en racions, la
##     moneda dels viatges de llarg abast.
##
## Cada entrada mostra l'habilitat necessària (Mecànica, Electrònica o
## Supervivència), els materials que falten i el resultat. Les accions es fan
## amb el ratolí o amb `↑↓` per triar i `E`/Enter per executar. Es tanca amb Esc.
##
## Aquí hi ha l'estat i les accions. La resta és a `scripts/crafting/`: què surt a
## la llista (`BenchEntries`), les files (`BenchRow`), la fitxa (`BenchDetail`, amb
## `BenchStats` i `BenchNeeds`) i la disposició de la pantalla (`BenchLayout`).

signal closed

const GOOD := BenchDetail.GOOD
const BAD := BenchDetail.BAD

enum Mode { CREATE, MODIFY, REPAIR, RATIONS }

var _mode: int = Mode.CREATE
var _selected := 0
var _entries: Array = []
## Arma seleccionada dins de MODIFICAR (-1 = encara som a la llista d'armes).
var _selected_weapon_index := -1
var _selected_weapon_id: StringName = &""
## Quantitat a fabricar. -1 = tot el que es pugui (per a les racions, com abans).
var _craft_quantity := 1
## A RACIONS, per defecte es converteix tota la pila; el selector ho pot canviar.
var _ration_all := true
## Filtres de CREAR: habilitat (&"" = totes) i només el que es pot fer ara.
var _filter_skill: StringName = &""
var _ready_only := false
var _rename_target_index := -1
var _rename_target_id: StringName = &""

# Els omple `BenchLayout.build()`.
var _tab_buttons: Array[Button] = []
var _skills: BenchSkills
var _filter_row: HBoxContainer
var _skill_filter_option: OptionButton
var _ready_check: CheckButton
var _list_header: Label
var _back_btn: Button
var _repair_all_btn: Button
var _scroll: ScrollContainer
var _list: VBoxContainer
var _rows: Array[Button] = []
var _detail: BenchDetail
var _detail_compare: Label
var _rename_input: LineEdit
var _qty_row: HBoxContainer
var _qty_spin: SpinBox
var _qty_all_check: CheckButton
var _max_craft_btn: Button
var _pin_btn: Button
var _action_btn: Button
var _feedback: Label
var _repair_confirm: ConfirmationDialog


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	BenchLayout.build(self)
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
	if _rename_input.visible and _rename_input.has_focus():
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
	_ready_only = false
	_skill_filter_option.select(0)
	_ready_check.set_pressed_no_signal(false)
	_qty_spin.set_value_no_signal(1)
	_qty_all_check.set_pressed_no_signal(true)
	_repair_confirm.hide()
	visible = true
	_feedback.text = ""
	_refresh()
	get_viewport().gui_release_focus()


func _close() -> void:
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


func _select_id(id: StringName) -> void:
	for i in range(_entries.size()):
		if StringName(_entries[i].get("id", &"")) == id and i != _selected:
			_selected = i
			_refresh()
			return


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
		_detail.status(String(check.get("reason", "No es pot fer ara mateix.")), BAD)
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
	if kind == "mounted":
		result = Crafting.remove_optic_at(int(entry.get("index", -1)))
	elif kind == "mod":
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
			_flash_result(true, "DESMUNTADA: " + BenchEntries.yield_summary(result.get("yields", {})))
		else:
			var new_def: ItemDef = result.get("def", null) as ItemDef
			if new_def != null:
				_selected_weapon_id = new_def.id
			_selected_weapon_index = int(result.get("index", -1))
			_flash_result(true, _done_text(kind, entry))
		_refresh()
		# La selecció segueix la peça: si no, repetir [E] en muntaria una altra.
		_select_id(StringName(entry.get("id", &"")))
		if kind == "rename" and String(_selected_entry().get("kind", "")) == "rename":
			_rename_input.grab_focus()
			_rename_input.select_all()
	else:
		_flash_result(false, String(result.get("reason", "No s'ha pogut completar.")))


static func _done_text(kind: String, entry: Dictionary) -> String:
	var title := String(entry.get("name", "arma"))
	if kind == "mounted":
		return "%s: desada a l'armari de mires" % title.to_upper()
	if kind == "mod" and Crafting.slot_of(StringName(entry.get("id", &""))) == WeaponOptics.SLOT:
		return "%s: muntada" % title.to_upper()
	return "FET: " + title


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
		_flash_result(true, "RECEPTA TRETA DEL HUD")
	_update_detail()


func _flash_result(ok: bool, text: String) -> void:
	_feedback.text = text
	_feedback.add_theme_color_override("font_color", GOOD if ok else BAD)


# --- Refresc -----------------------------------------------------------------

func _refresh() -> void:
	if not visible:
		return
	var weapon: ItemDef = null
	match _mode:
		Mode.CREATE:
			_entries = BenchEntries.recipes(_filter_skill, _ready_only)
			_list_header.text = "RECEPTES"
		Mode.MODIFY:
			weapon = _selected_weapon_stack().get("def", null) as ItemDef
			if weapon == null:
				# Encara no s'ha triat cap arma: només es veuen les que es porten.
				_selected_weapon_index = -1
				_selected_weapon_id = &""
				_entries = BenchEntries.weapons()
				_list_header.text = "TRIA UNA ARMA"
			else:
				_entries = BenchEntries.weapon_options(_selected_weapon_index, weapon)
				_list_header.text = weapon.display_name.to_upper()
		Mode.REPAIR:
			_entries = BenchEntries.repairs()
			_list_header.text = "ARMES A REPARAR"
		Mode.RATIONS:
			_entries = BenchEntries.rations()
			_list_header.text = "MENJAR PER CONVERTIR"
	_selected = clampi(_selected, 0, maxi(0, _entries.size() - 1))
	_back_btn.visible = weapon != null
	_repair_all_btn.visible = _mode == Mode.REPAIR and not _entries.is_empty()
	_filter_row.visible = _mode == Mode.CREATE
	_qty_row.visible = _mode == Mode.CREATE or _mode == Mode.RATIONS
	_qty_all_check.visible = _mode == Mode.RATIONS
	_max_craft_btn.visible = _mode == Mode.CREATE
	_qty_spin.editable = _mode == Mode.CREATE or not _ration_all
	_rebuild_list()
	_update_tabs()
	_update_detail()
	_skills.refresh(_skill_in_use())


func _skill_in_use() -> StringName:
	return StringName(_selected_entry().get("check", {}).get("skill", &""))


func _rebuild_list() -> void:
	_clear(_list)
	_rows.clear()
	if _entries.is_empty():
		_list.add_child(MenuStyle.label(_empty_text(), 17, MenuStyle.TEXT_MUTED))
		return
	var section := ""
	for i in range(_entries.size()):
		var title := String(_entries[i].get("section", ""))
		if title != section:
			_list.add_child(BenchRow.section(title, section.is_empty()))
			section = title
		var row := BenchRow.make(_entries[i], i == _selected)
		row.pressed.connect(_on_row_pressed.bind(i))
		_list.add_child(row)
		_rows.append(row)
	_scroll_to_selected.call_deferred()


func _empty_text() -> String:
	match _mode:
		Mode.REPAIR:
			return "Totes les armes estan en bon estat."
		Mode.MODIFY:
			return "No tens cap arma a l'inventari."
		Mode.RATIONS:
			return "No tens cap menjar per convertir."
	return "No pots fer cap recepta amb aquest filtre."


## La fila triada sempre queda a la vista, també amb les fletxes del teclat.
func _scroll_to_selected() -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if _selected >= 0 and _selected < _rows.size() and is_instance_valid(_rows[_selected]):
		_scroll.ensure_control_visible(_rows[_selected])


func _update_tabs() -> void:
	var broken := BenchEntries.repairs().size()
	_tab_buttons[Mode.REPAIR].text = "REPARAR (%d)" % broken if broken > 0 else "REPARAR"
	for i in range(_tab_buttons.size()):
		MenuStyle.style_choice_button(_tab_buttons[i], 18, i == _mode)


func _on_row_pressed(index: int) -> void:
	if index < 0 or index >= _entries.size():
		return
	var entry: Dictionary = _entries[index]
	if String(entry.get("kind", "")) == "weapon":
		_select_weapon(int(entry.get("index", -1)), StringName(entry.get("id", &"")))
		return
	_selected = index
	_refresh()
	if String(_selected_entry().get("kind", "")) == "rename":
		_rename_input.grab_focus()
		_rename_input.select_all()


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
	_refresh()


func _back_to_weapons() -> void:
	_selected_weapon_index = -1
	_selected_weapon_id = &""
	_selected = 0
	_rename_target_index = -1
	_rename_target_id = &""
	_refresh()


# --- Fitxa de la dreta -------------------------------------------------------

func _update_detail() -> void:
	var entry := _selected_entry()
	var kind := String(entry.get("kind", ""))
	_pin_btn.visible = kind == "recipe"
	if kind != "rename":
		_rename_input.visible = false
		_rename_target_index = -1
		_rename_target_id = &""
	_detail.clear(String(entry.get("name", "—")))
	_detail.show_object(entry.get("shown", null) as ItemDef)
	if entry.is_empty():
		_detail.describe(_empty_text())
		_set_action("RES A FER", false)
		return
	var check: Dictionary = entry.get("check", {})
	BenchSheets.show(self, kind, entry, check)
	if check.has("reason"):
		var ok := bool(check.get("ok", false))
		_detail.status("" if ok else String(check["reason"]), BAD)


## El botó principal diu què farà, o que ara no es pot.
func _set_action(text: String, ok: bool) -> void:
	_action_btn.text = text
	_action_btn.disabled = not ok
	MenuStyle.style_choice_button(_action_btn, 21, ok)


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


func _on_skill_filter(index: int) -> void:
	_filter_skill = StringName(String(_skill_filter_option.get_item_metadata(index)))
	_selected = 0
	_refresh()


func _on_ready_only(on: bool) -> void:
	_ready_only = on
	_selected = 0
	_refresh()


func _on_quantity(value: float) -> void:
	_craft_quantity = maxi(1, int(value))
	_ration_all = false
	_qty_all_check.set_pressed_no_signal(false)
	_update_detail()


func _on_ration_all(on: bool) -> void:
	_ration_all = on
	_qty_spin.editable = not on
	_update_detail()


func _clear(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()
