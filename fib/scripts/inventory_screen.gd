class_name InventoryScreen
extends Control
## Pantalla d'inventari completa (estil art decó negre i daurat), inspirada en
## la de Fallout: pestanyes de categoria a dalt i una llista de files (una per
## pila d'objecte) amb la icona, el nom i la quantitat. A la dreta es mostra el
## detall de l'objecte seleccionat (nom, categoria, descripció, pes, valor i
## estadístiques de combat/curació) i les accions per equipar (arma/armadura),
## usar (consumibles) o descartar.
##
## Les piles d'objectes apilables no tenen límit de quantitat: tots els
## exemplars d'un mateix objecte van en una sola fila. Les armes i les
## armadures no s'apilen i cada exemplar té la seva pròpia fila.
##
## Es commuta amb la tecla I (la gestiona el HUD). Tancar amb I o Esc.
## Navegació amb el ratolí (clic a una fila o pestanya) o amb el teclat
## (fletxes ↑↓ per a les files, ←→ o Tab per a les categories, Enter/E per a
## l'acció principal i Q per descartar).

signal closed
## Emès quan el jugador demana llegir una nota o document des de l'inventari.
signal note_requested(def: ItemDef)

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const TEXT_MUTED := MenuStyle.TEXT_MUTED
const INK := Color(0.04, 0.04, 0.05)
const PANEL_BG := Color(0.06, 0.055, 0.05, 0.95)
const ROW_BG := Color(0.10, 0.095, 0.085, 0.9)
const ROW_HOVER := Color(0.16, 0.14, 0.10, 0.95)
const SELECT_BG := Color(0.20, 0.16, 0.07, 0.95)
const TEXT_SOFT := Color(0.9, 0.85, 0.75)
const BROKEN_COLOR := Color(0.92, 0.42, 0.36)

# Color representatiu de cada categoria (per a la vora de la fila).
const CAT_COLORS := {
	ItemDef.Category.WEAPON: Color(0.85, 0.45, 0.30),
	ItemDef.Category.CONSUMABLE: Color(0.40, 0.75, 0.50),
	ItemDef.Category.AMMO: Color(0.72, 0.70, 0.40),
	ItemDef.Category.JUNK: Color(0.60, 0.55, 0.50),
	ItemDef.Category.ARMOR: Color(0.40, 0.62, 0.85),
	ItemDef.Category.MISC: Color(0.60, 0.60, 0.65),
}

const CAT_NAMES := {
	ItemDef.Category.WEAPON: "arma",
	ItemDef.Category.CONSUMABLE: "consumible",
	ItemDef.Category.AMMO: "munició",
	ItemDef.Category.JUNK: "ferralla",
	ItemDef.Category.ARMOR: "armadura",
	ItemDef.Category.MISC: "varis",
}

const FILTER_ALL := -100
const SORT_NAME := 0
const SORT_WEIGHT := 1
const SORT_VALUE := 2
const SORT_CATEGORY := 3

## Pestanyes de categoria, en l'ordre en què es mostren (estil Fallout).
const CATEGORY_TABS: Array = [
	{"label": "TOT", "filter": FILTER_ALL},
	{"label": "ARMES", "filter": ItemDef.Category.WEAPON},
	{"label": "ARMADURES", "filter": ItemDef.Category.ARMOR},
	{"label": "CONSUMIBLES", "filter": ItemDef.Category.CONSUMABLE},
	{"label": "MUNICIÓ", "filter": ItemDef.Category.AMMO},
	{"label": "VARIS", "filter": ItemDef.Category.MISC},
	{"label": "BROSSA", "filter": ItemDef.Category.JUNK},
]

const ROW_HEIGHT := 56
const ROW_ICON_SIZE := 46
const ROW_PAD_H := 8
const ROW_PAD_V := 4

const PANEL_SIZE := Vector2(1380, 900)
const DETAIL_WIDTH := 480.0
## Alçada mínima de l'aparador 3D; es queda l'espai que sobra de la fitxa.
const PREVIEW_MIN_HEIGHT := 190.0
const PANEL_MIN_HEIGHT := 520
const PANEL_SCREEN_MARGIN := 36

var _selected := 0
var _stacks: Array = []
var _all_stacks: Array = []
var _rows: Array = []
var _confirm_drop: ConfirmationDialog
var _pending_drop: ItemDef
var _filter_category := FILTER_ALL
var _search_text := ""
var _sort_mode := SORT_NAME
var _search_edit: LineEdit
var _sort_option: OptionButton
var _junk_btn: Button
var _junk_mark_btn: Button
var _confirm_junk: ConfirmationDialog
var _category_buttons: Dictionary = {}

# Panell de detall
var _icon_rect: TextureRect
var _preview: ItemPreview
var _name_label: Label
var _cat_label: Label
var _desc_label: Label
var _stats_label: Label
var _action_btn: Button
var _hotkey_box: VBoxContainer
var _hotkey_buttons: Array[Button] = []
var _hotkey_assign_label: Label
var _drop_btn: Button
var _empty_label: Label
var _list: VBoxContainer
var _scroll: ScrollContainer
var _panel: PanelContainer
var _weight_label: Label
var _vaines_label: Label
var _header_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()
	_update_panel_size()
	if not get_viewport().size_changed.is_connected(_update_panel_size):
		get_viewport().size_changed.connect(_update_panel_size)
	_build_confirm_drop()
	_build_confirm_junk()
	GameState.inventory_changed.connect(_on_contents)
	GameState.equipment_changed.connect(_on_equipment)
	GameState.hotbar_changed.connect(_on_hotbar_changed)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if _confirm_drop != null and _confirm_drop.visible:
		return
	if _confirm_junk != null and _confirm_junk.visible:
		return
	if _search_edit != null and _search_edit.has_focus():
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
			_search_edit.release_focus()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var code := int(event.keycode)
		if code >= int(KEY_1) and code <= int(KEY_9):
			_toggle_hotbar_selected(code - int(KEY_1) + 1)
			get_viewport().set_input_as_handled()
			return
		match event.keycode:
			KEY_I, KEY_ESCAPE:
				_close()
				get_viewport().set_input_as_handled()
			KEY_UP:
				_move_selection(-1)
				get_viewport().set_input_as_handled()
			KEY_DOWN:
				_move_selection(1)
				get_viewport().set_input_as_handled()
			KEY_LEFT:
				_cycle_category(-1)
				get_viewport().set_input_as_handled()
			KEY_RIGHT, KEY_TAB:
				_cycle_category(1)
				get_viewport().set_input_as_handled()
			KEY_ENTER, KEY_KP_ENTER, KEY_E:
				_primary_action()
				get_viewport().set_input_as_handled()
			KEY_Q:
				_drop_selected()
				get_viewport().set_input_as_handled()
			KEY_X:
				_toggle_junk_mark()
				get_viewport().set_input_as_handled()


# --- Accions ------------------------------------------------------------------

## Obre la pantalla i n'actualitza l'estat.
func open() -> void:
	visible = true
	_refresh()
	if _scroll != null:
		_scroll.scroll_vertical = 0
	get_viewport().gui_release_focus()


func _close() -> void:
	visible = false
	closed.emit()


func _refresh() -> void:
	var selected_id: StringName = &""
	var selected_uid := 0
	var previous := _selected_def()
	if previous != null and _selected >= 0 and _selected < _stacks.size():
		selected_id = previous.id
		selected_uid = int(_stacks[_selected].get("uid", 0))
	_all_stacks = GameState.inventory.stacks()
	_stacks = _filtered_stacks()
	if selected_uid > 0:
		for i in range(_stacks.size()):
			if int(_stacks[i].get("uid", 0)) == selected_uid:
				_selected = i
				break
	elif not selected_id.is_empty():
		for i in range(_stacks.size()):
			var def := _stacks[i].get("def", null) as ItemDef
			if def != null and def.id == selected_id:
				_selected = i
				break
	_clamp_selection()
	_update_category_tabs()
	_rebuild_list()
	_update_details()
	_update_footer()


func _filtered_stacks() -> Array:
	var out: Array = []
	var needle := MenuStyle.search_key(_search_text.strip_edges())
	for stack in _all_stacks:
		var def := stack.get("def", null) as ItemDef
		if def == null:
			continue
		if _filter_category != FILTER_ALL and int(def.category) != _filter_category:
			continue
		if not needle.is_empty():
			var haystack := MenuStyle.search_key(def.display_name + " " + def.description + " " + String(def.id))
			if not haystack.contains(needle):
				continue
		out.append(stack)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da := a.def as ItemDef
		var db := b.def as ItemDef
		match _sort_mode:
			SORT_WEIGHT:
				if not is_equal_approx(da.weight, db.weight):
					return da.weight > db.weight
			SORT_VALUE:
				if da.base_value != db.base_value:
					return da.base_value > db.base_value
			SORT_CATEGORY:
				if da.category != db.category:
					return da.category < db.category
		return da.display_name.naturalnocasecmp_to(db.display_name) < 0
	)
	return out


func _clamp_selection() -> void:
	if _stacks.is_empty():
		_selected = 0
	else:
		_selected = clampi(_selected, 0, _stacks.size() - 1)


func _selected_def() -> ItemDef:
	if _stacks.is_empty() or _selected < 0 or _selected >= _stacks.size():
		return null
	return _stacks[_selected].def as ItemDef


## Selecciona una categoria de la barra de pestanyes i refresca la llista.
func _select_category(filter_category: int) -> void:
	if _filter_category == filter_category:
		return
	_filter_category = filter_category
	_selected = 0
	if _scroll != null:
		_scroll.scroll_vertical = 0
	_refresh()


func _cycle_category(direction: int) -> void:
	if CATEGORY_TABS.is_empty():
		return
	var current := 0
	for i in range(CATEGORY_TABS.size()):
		if int((CATEGORY_TABS[i] as Dictionary).get("filter", FILTER_ALL)) == _filter_category:
			current = i
			break
	var next := posmod(current + direction, CATEGORY_TABS.size())
	_select_category(int((CATEGORY_TABS[next] as Dictionary).get("filter", FILTER_ALL)))


func _move_selection(delta: int) -> void:
	if _stacks.is_empty():
		return
	var target := clampi(_selected + delta, 0, _stacks.size() - 1)
	if target == _selected:
		return
	_selected = target
	_update_details()
	_highlight_selection()


func _selected_uid() -> int:
	if _stacks.is_empty() or _selected < 0 or _selected >= _stacks.size():
		return 0
	return int(_stacks[_selected].get("uid", 0))


func _primary_action() -> void:
	var def := _selected_def()
	if def == null:
		return
	if def.is_readable():
		note_requested.emit(def)
		return
	if GameState.is_equipable(def):
		var uid := _selected_uid()
		if GameState.is_stack_equipped(def, uid):
			GameState.unequip(GameState.slot_for_def(def))
		else:
			GameState.equip(def, uid)
	elif def.is_consumable():
		var healed := GameState.use_item(def)
		if healed > 0.0:
			_flash_header("+%.0f PV" % healed)
		elif def.id == &"tiza":
			_flash_header("EUFÒRIA")
	elif def.is_food():
		var coming := GameState.eat(def)
		_flash_header("+%.0f PV A POC A POC" % coming if coming > 0.0 else "ARA NO TENS GANA")
	# El inventari canvia (consumeix), així que _on_contents ja refresca.


## Assigna o treu l'objecte seleccionat de la ranura ràpida indicada (1-9).
func _toggle_hotbar_selected(slot: int) -> void:
	var def := _selected_def()
	if def == null:
		return
	if not GameState.can_assign_hotbar(def):
		_flash_header("NOMÉS ARMA O CONSUMIBLE A LES RANURES RÀPIDES")
		return
	var uid := _selected_uid()
	if GameState.is_hotbar_assigned(slot, def, uid):
		GameState.clear_hotbar(slot)
		_flash_header("RANURA %d ALLIBERADA" % slot)
	elif GameState.assign_hotbar(slot, def, uid):
		_flash_header("RANURA %d · %s" % [slot, def.display_name.to_upper()])


func _drop_selected() -> void:
	var def := _selected_def()
	if def == null:
		return
	_pending_drop = def
	var durability := float(_stacks[_selected].get("durability", -1.0))
	var uid := _selected_uid()
	var stack_equipped := GameState.is_stack_equipped(def, uid)
	var unique := not def.is_stackable()
	if stack_equipped:
		_confirm_drop.title = "DESCARTAR OBJECTE EQUIPAT"
		_confirm_drop.dialog_text = (
			"Aquest objecte està equipat. Vols descartar 1 × %s?\n"
			+ "Es desequiparà i quedarà a terra."
		) % def.display_name
	elif unique:
		_confirm_drop.title = "DESCARTAR OBJECTE ÚNIC"
		_confirm_drop.dialog_text = (
			"1 × %s és un objecte únic i no es pot recuperar si el perds de vista.\n"
			+ "Vols deixar-lo a terra?"
		) % def.display_name
	else:
		_confirm_drop.title = "DESCARTAR OBJECTE"
		_confirm_drop.dialog_text = "Vols descartar 1 × %s?\nQuedarà a terra." % def.display_name
	_confirm_drop.set_meta("durability", durability)
	_confirm_drop.set_meta("uid", uid)
	_confirm_drop.popup_centered()


func _on_confirm_drop() -> void:
	if _pending_drop == null:
		return
	var def := _pending_drop
	var durability := float(_confirm_drop.get_meta("durability", -1.0))
	var uid := int(_confirm_drop.get_meta("uid", 0))
	_drop_one_to_world(def, durability, uid)
	_pending_drop = null


func _build_confirm_drop() -> void:
	_confirm_drop = ConfirmationDialog.new()
	_confirm_drop.name = "ConfirmacioDescartar"
	_confirm_drop.title = "DESCARTAR OBJECTE"
	_confirm_drop.ok_button_text = "DESCARTAR"
	_confirm_drop.cancel_button_text = "CANCEL·LAR"
	_confirm_drop.confirmed.connect(_on_confirm_drop)
	add_child(_confirm_drop)


func _build_confirm_junk() -> void:
	_confirm_junk = ConfirmationDialog.new()
	_confirm_junk.name = "ConfirmacioBrossa"
	_confirm_junk.title = "DESCARTAR BROSSA"
	_confirm_junk.dialog_text = "Vols deixar a terra tota la brossa de l'inventari?"
	_confirm_junk.ok_button_text = "DESCARTAR"
	_confirm_junk.cancel_button_text = "CANCEL·LAR"
	_confirm_junk.confirmed.connect(_on_confirm_junk)
	add_child(_confirm_junk)


func _on_junk_pressed() -> void:
	if _confirm_junk != null:
		var count := 0
		var weight := 0.0
		for stack in GameState.inventory.junk_stacks():
			var def := stack.get("def", null) as ItemDef
			if def == null:
				continue
			var units := int(stack.get("count", 0))
			count += units
			weight += def.total_weight(units)
		if count <= 0:
			_flash_header("NO HI HA BROSSA A L'INVENTARI")
			return
		_confirm_junk.dialog_text = (
			"Vols deixar a terra tota la brossa de l'inventari?\n"
			+ "%d unitats · %.2f de pes"
		) % [count, weight]
		_confirm_junk.popup_centered()


func _on_confirm_junk() -> void:
	var dropped := 0
	for stack in GameState.inventory.stacks():
		var def := stack.get("def", null) as ItemDef
		if def == null or not Inventory.is_junk_stack(stack):
			continue
		var count := int(stack.get("count", 0))
		if count <= 0:
			continue
		if _drop_stack_to_world(
			def, count, float(stack.get("durability", -1.0)), true, int(stack.get("uid", 0))
		):
			dropped += count
	_flash_header("BROSSA DESCARTADA: %d" % dropped)
	_refresh()


## Marca o desmarca l'objecte seleccionat com a brossa (el que decideix
## VENDRE BROSSA i DESCARTAR BROSSA, a més de la categoria JUNK).
func _toggle_junk_mark() -> void:
	var def := _selected_def()
	if def == null:
		return
	if def.category == ItemDef.Category.JUNK:
		_flash_header("JA ÉS BROSSA DE CATEGORIA")
		return
	var uid := _selected_uid()
	var index := GameState.inventory.index_of_uid(uid)
	if index < 0:
		index = _inventory_index_of(def, float(_stacks[_selected].get("durability", -1.0)))
	if not GameState.inventory.set_junk_at(index, not GameState.inventory.is_junk_at(index)):
		return
	_flash_header("MARCAT COM A BROSSA" if GameState.inventory.is_junk_at(index) else "TREURÀS DE LA BROSSA")


func _drop_one_to_world(def: ItemDef, durability: float, uid: int = 0) -> void:
	_drop_stack_to_world(def, 1, durability, false, uid)


## Deixa una pila a terra davant del jugador i la treu de l'inventari. Retorna
## cert si s'ha pogut crear el pickup.
func _drop_stack_to_world(
	def: ItemDef, count: int, durability: float, whole_stack: bool, uid: int = 0
) -> bool:
	if def == null or count <= 0 or not is_inside_tree():
		return false
	var tree := get_tree()
	var player := tree.get_first_node_in_group("player") as Node3D
	if player == null:
		return false
	var parent := tree.current_scene if tree.current_scene != null else tree.root
	var forward := -player.global_transform.basis.z
	var drop_pos := player.global_position + forward * 1.2 + Vector3.UP * 0.2
	var pickup := ItemPickup.spawn_drop(
		parent, drop_pos, def.id, count, 0, false, Vector3.ZERO, durability
	)
	if pickup == null:
		return false
	# Treu exactament la pila seleccionada si és una arma; per a piles normals
	# n'hi ha prou amb remove_item.
	if whole_stack or def.is_durable():
		var index := GameState.inventory.index_of_uid(uid) if uid > 0 else -1
		if index < 0:
			index = _inventory_index_of(def, durability)
		if index >= 0:
			GameState.inventory.remove_at(index, count)
		else:
			GameState.remove_item(def.id, count)
	else:
		GameState.remove_item(def.id, count)
	return true


func _inventory_index_of(def: ItemDef, durability: float) -> int:
	var stacks := GameState.inventory.stacks()
	for i in range(stacks.size()):
		var candidate: Dictionary = stacks[i]
		var candidate_def := candidate.get("def", null) as ItemDef
		if candidate_def == null or candidate_def.id != def.id:
			continue
		if def.is_durable() and not is_equal_approx(
			float(candidate.get("durability", def.max_durability)), durability
		):
			continue
		return i
	return -1


# --- Construcció de la interfície -------------------------------------------

func _build_category_tabs() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	for entry in CATEGORY_TABS:
		var filter_value := int((entry as Dictionary).get("filter", FILTER_ALL))
		var btn := Button.new()
		btn.text = String((entry as Dictionary).get("label", ""))
		btn.focus_mode = Control.FOCUS_NONE
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 34)
		btn.pressed.connect(_select_category.bind(filter_value))
		MenuStyle.style_choice_button(btn, 13, filter_value == _filter_category)
		row.add_child(btn)
		_category_buttons[filter_value] = btn
	return row


func _update_category_tabs() -> void:
	for filter_value in _category_buttons.keys():
		var btn := _category_buttons[filter_value] as Button
		if btn != null:
			MenuStyle.style_choice_button(btn, 13, int(filter_value) == _filter_category)


func _build_toolbar() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	_search_edit = LineEdit.new()
	_search_edit.placeholder_text = "Cercar objecte…"
	_search_edit.custom_minimum_size = Vector2(200, 0)
	_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search_edit.add_theme_font_size_override("font_size", 14)
	_search_edit.add_theme_color_override("font_color", TEXT_SOFT)
	_search_edit.add_theme_color_override("font_placeholder_color", GOLD_DIM)
	_search_edit.text_changed.connect(func(text: String) -> void:
		_search_text = text
		_selected = 0
		_refresh()
	)
	row.add_child(_search_edit)

	row.add_child(MenuStyle.label("ORDRE", 13, TEXT_MUTED))
	_sort_option = OptionButton.new()
	_sort_option.custom_minimum_size = Vector2(145, 0)
	_sort_option.focus_mode = Control.FOCUS_NONE
	MenuStyle.style_button(_sort_option, 13)
	for entry in [
		["NOM", SORT_NAME],
		["PES", SORT_WEIGHT],
		["VALOR", SORT_VALUE],
		["CATEGORIA", SORT_CATEGORY],
	]:
		_sort_option.add_item(String(entry[0]), int(entry[1]))
	_sort_option.select(0)
	_sort_option.item_selected.connect(func(index: int) -> void:
		_sort_mode = int(_sort_option.get_item_id(index))
		_selected = 0
		_refresh()
	)
	row.add_child(_sort_option)

	_junk_btn = Button.new()
	_junk_btn.text = "DESCARTAR BROSSA"
	_junk_btn.custom_minimum_size = Vector2(170, 0)
	_junk_btn.focus_mode = Control.FOCUS_NONE
	MenuStyle.style_button(_junk_btn, 12, true)
	_junk_btn.pressed.connect(_on_junk_pressed)
	row.add_child(_junk_btn)
	return row


func _build_ui() -> void:
	# Fons fosc a tota la pantalla (atrapa el clic per darrere).
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	# Contenidor que centra el marc a tota la pantalla.
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	# Marc central art decó.
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = PANEL_SIZE
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", MenuStyle.box(
		PANEL_BG, GOLD_DIM, 1, MenuStyle.PANEL_CUT, Vector2(26, 20)))
	center.add_child(_panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	_panel.add_child(root)

	# Capçalera: títol + indicador de tancament.
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := MenuStyle.label("INVENTARI", 26, GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_header_label = MenuStyle.label("", 16, GOLD)
	_header_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	header.add_child(_header_label)
	var close_hint := MenuStyle.label("[I] tancar", 13, TEXT_MUTED)
	header.add_child(close_hint)

	root.add_child(MenuStyle.separator())
	root.add_child(_build_category_tabs())
	root.add_child(_build_toolbar())

	# Cos: llista de files a l'esquerra + detall a la dreta.
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 18)
	root.add_child(body)

	var list_col := VBoxContainer.new()
	list_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_col.add_theme_constant_override("separation", 6)
	body.add_child(list_col)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	list_col.add_child(_scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 4)
	_scroll.add_child(_list)

	# Missatge quan no hi ha res.
	_empty_label = MenuStyle.label("No portes cap objecte.\nEls contenidors i els prestatges s'obren amb [E].", 16, TEXT_MUTED)
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_empty_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_empty_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_empty_label.visible = false
	list_col.add_child(_empty_label)

	body.add_child(MenuStyle.vseparator())

	# Panell de detall.
	var detail := VBoxContainer.new()
	detail.custom_minimum_size = Vector2(DETAIL_WIDTH, 0)
	detail.add_theme_constant_override("separation", 8)
	body.add_child(detail)

	# Aparador: l'objecte en 3D; si no té model, la seva icona.
	var showcase := PanelContainer.new()
	showcase.custom_minimum_size = Vector2(0, PREVIEW_MIN_HEIGHT)
	showcase.size_flags_vertical = Control.SIZE_EXPAND_FILL
	showcase.add_theme_stylebox_override("panel", MenuStyle.box(
		Color(0.15, 0.142, 0.13, 0.9), Color(GOLD_DIM, 0.5), 1, MenuStyle.BUTTON_CUT, Vector2(6, 6)))
	detail.add_child(showcase)
	_preview = ItemPreview.new()
	showcase.add_child(_preview)
	_icon_rect = MenuStyle.icon_rect(null, 0)
	_icon_rect.visible = false
	showcase.add_child(_icon_rect)

	_name_label = MenuStyle.label("—", 24, GOLD)
	detail.add_child(_name_label)
	_cat_label = MenuStyle.label("", 14, TEXT_MUTED)
	detail.add_child(_cat_label)

	detail.add_child(MenuStyle.separator())

	_desc_label = MenuStyle.label("", 16, TEXT_SOFT)
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_child(_desc_label)

	_stats_label = MenuStyle.label("", 15, TEXT_MUTED)
	_stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_child(_stats_label)

	detail.add_child(MenuStyle.separator())

	# Accions.
	_action_btn = Button.new()
	_action_btn.custom_minimum_size = Vector2(0, 44)
	_action_btn.focus_mode = Control.FOCUS_NONE
	_action_btn.add_theme_font_size_override("font_size", 18)
	_action_btn.add_theme_color_override("font_color", GOLD)
	_action_btn.add_theme_color_override("font_hover_color", Color(1, 0.92, 0.7))
	_action_btn.pressed.connect(_primary_action)
	detail.add_child(_action_btn)

	# Ranures ràpides 1-9: només surten per a armes, consumibles i menjar.
	_hotkey_box = VBoxContainer.new()
	_hotkey_box.add_theme_constant_override("separation", 4)
	_hotkey_box.visible = false
	detail.add_child(_hotkey_box)
	_hotkey_box.add_child(MenuStyle.label("RANURES RÀPIDES  [1-9]", 12, TEXT_MUTED))
	var hotkey_row := HBoxContainer.new()
	hotkey_row.add_theme_constant_override("separation", 4)
	_hotkey_box.add_child(hotkey_row)
	for i in range(GameState.HOTBAR_SLOTS):
		var key_btn := Button.new()
		key_btn.text = str(i + 1)
		key_btn.custom_minimum_size = Vector2(0, 30)
		key_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		key_btn.focus_mode = Control.FOCUS_NONE
		key_btn.pressed.connect(_toggle_hotbar_selected.bind(i + 1))
		hotkey_row.add_child(key_btn)
		_hotkey_buttons.append(key_btn)
	_hotkey_assign_label = MenuStyle.label("", 11, TEXT_MUTED)
	_hotkey_assign_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hotkey_box.add_child(_hotkey_assign_label)

	var minor := HBoxContainer.new()
	minor.add_theme_constant_override("separation", 8)
	detail.add_child(minor)
	_drop_btn = Button.new()
	_drop_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_drop_btn.custom_minimum_size = Vector2(0, 34)
	_drop_btn.focus_mode = Control.FOCUS_NONE
	_drop_btn.add_theme_font_size_override("font_size", 15)
	_drop_btn.add_theme_color_override("font_color", TEXT_MUTED)
	_drop_btn.pressed.connect(_drop_selected)
	minor.add_child(_drop_btn)

	_junk_mark_btn = Button.new()
	_junk_mark_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_junk_mark_btn.custom_minimum_size = Vector2(0, 34)
	_junk_mark_btn.focus_mode = Control.FOCUS_NONE
	_junk_mark_btn.add_theme_font_size_override("font_size", 15)
	_junk_mark_btn.add_theme_color_override("font_color", TEXT_MUTED)
	_junk_mark_btn.pressed.connect(_toggle_junk_mark)
	minor.add_child(_junk_mark_btn)

	# Peu: pes i vaines.
	root.add_child(MenuStyle.separator())
	var footer := HBoxContainer.new()
	root.add_child(footer)
	_weight_label = MenuStyle.label("", 16, TEXT_SOFT)
	_weight_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(_weight_label)
	_vaines_label = MenuStyle.label("", 16, GOLD)
	footer.add_child(_vaines_label)

	root.add_child(MenuStyle.label(
		"[↑↓] triar  ·  [←→ / Tab] categoria  ·  [E] usar/equipar  ·  "
		+ "[1-9] ranura ràpida  ·  [X] marcar brossa  ·  [Q] descartar  ·  "
		+ "[I / Esc] tancar",
		13, TEXT_MUTED
	))


func _update_panel_size() -> void:
	if _panel == null:
		return
	var viewport_size := get_viewport_rect().size
	var height := clampf(
		viewport_size.y - PANEL_SCREEN_MARGIN, PANEL_MIN_HEIGHT, PANEL_SIZE.y
	)
	var width := minf(PANEL_SIZE.x, maxf(640.0, viewport_size.x - PANEL_SCREEN_MARGIN))
	_panel.custom_minimum_size = Vector2(width, height)


func _rebuild_list() -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_rows.clear()

	_empty_label.visible = _stacks.is_empty()
	_scroll.visible = not _stacks.is_empty()
	if _stacks.is_empty():
		if _all_stacks.is_empty():
			_empty_label.text = "No portes cap objecte.\nEls contenidors i els prestatges s'obren amb [E]."
		else:
			_empty_label.text = "Cap objecte no coincideix amb aquesta categoria o cerca."
		return

	for i in range(_stacks.size()):
		var stack: Dictionary = _stacks[i]
		var def := stack.get("def", null) as ItemDef
		if def == null:
			continue
		var row := _row_button(def, stack, i == _selected)
		var idx := i
		row.pressed.connect(_on_row_pressed.bind(idx))
		_list.add_child(row)
		_rows.append(row)


## Fila d'objecte a l'estil Fallout: icona, nom, etiquetes d'estat i quantitat.
func _row_button(def: ItemDef, stack: Dictionary, selected: bool) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.clip_contents = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.tooltip_text = def.display_name
	var cat_color: Color = CAT_COLORS.get(def.category, GOLD_DIM)
	_style_row(btn, cat_color, selected)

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
	row.add_theme_constant_override("separation", 10)
	pad.add_child(row)

	var icon := MenuStyle.icon_rect(def.icon, ROW_ICON_SIZE)
	row.add_child(icon)

	var name_label := MenuStyle.label(def.display_name, 16, TEXT_SOFT)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(name_label)

	var tags: Array[String] = []
	var uid := int(stack.get("uid", 0))
	if GameState.is_stack_equipped(def, uid):
		tags.append("EQUIPADA")
	var broken := def.is_durable() and float(stack.get("durability", def.max_durability)) <= 0.0
	if broken:
		tags.append("TRENCADA")
	var manual_junk := bool(stack.get("junk", false)) and def.category != ItemDef.Category.JUNK
	if manual_junk:
		tags.append("BROSSA")
	if GameState.can_assign_hotbar(def):
		for slot_num in GameState.hotbar_slots_for(def, uid):
			tags.append("RÀPIDA %d" % slot_num)
	if not tags.is_empty():
		var tag_color := BROKEN_COLOR if broken else GOLD
		var tag_label := MenuStyle.label(" · ".join(tags), 11, tag_color)
		tag_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tag_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(tag_label)

	var count := int(stack.get("count", 1))
	var qty_label := MenuStyle.label("×%d" % count, 18, GOLD)
	qty_label.custom_minimum_size = Vector2(64, 0)
	qty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	qty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	qty_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(qty_label)
	return btn


func _style_row(row: Button, cat_color: Color, selected: bool) -> void:
	var padding := Vector2(ROW_PAD_H, ROW_PAD_V)
	var normal := MenuStyle.box(SELECT_BG if selected else ROW_BG,
		GOLD if selected else Color(cat_color.darkened(0.35), 0.6), 1, 5, padding)
	var hover := MenuStyle.box(SELECT_BG if selected else ROW_HOVER, GOLD, 1, 5, padding)
	row.add_theme_stylebox_override("normal", normal)
	row.add_theme_stylebox_override("hover", hover)
	row.add_theme_stylebox_override("pressed", normal)
	row.add_theme_stylebox_override("focus", hover)


func _on_row_pressed(idx: int) -> void:
	if idx < 0 or idx >= _stacks.size():
		return
	_selected = idx
	_update_details()
	_highlight_selection()


func _update_details() -> void:
	var def := _selected_def()
	if def == null:
		_preview.show_item(null)
		_icon_rect.texture = null
		_icon_rect.visible = false
		_name_label.text = "—"
		_cat_label.text = ""
		_desc_label.text = ""
		_stats_label.text = ""
		_action_btn.visible = false
		if _hotkey_box != null:
			_hotkey_box.visible = false
		_drop_btn.visible = false
		if _junk_mark_btn != null:
			_junk_mark_btn.visible = false
		return

	_preview.visible = _preview.show_item(def)
	_icon_rect.texture = def.icon
	_icon_rect.visible = not _preview.visible and def.icon != null
	_name_label.text = def.display_name
	var cat_name: String = CAT_NAMES.get(def.category, "varis")
	var selected_uid := _selected_uid()
	var stack_equipped := GameState.is_stack_equipped(def, selected_uid)
	var equip_tag := ""
	if stack_equipped:
		equip_tag = "   ·  EQUIPADA"
	_cat_label.text = "%s%s" % [cat_name.to_upper(), equip_tag]
	_desc_label.text = def.description

	# Estadístiques segons la categoria.
	var lines: Array[String] = []
	lines.append("Pes: %.2f  ·  Valor: %d Vaines" % [def.weight, def.base_value])
	if def.is_stackable():
		var stack_count := int(_stacks[_selected].get("count", 1))
		lines.append("Quantitat: %d  ·  Pes total: %.2f" % [
			stack_count, def.total_weight(stack_count),
		])
	if GameState.is_equipable(def):
		var slot := GameState.slot_for_def(def)
		var state := "equipada" if stack_equipped else "no equipada"
		lines.append("Estat: %s" % state)
		var equipped := GameState.equipped_def(slot)
		if equipped != null and equipped.id != def.id:
			if def.is_weapon() and equipped.is_weapon():
				var attr := GameState.get_attribute(def.damage_type)
				var new_damage := def.base_damage * (1.0 + float(attr) * 0.01)
				var old_damage := equipped.base_damage * (1.0 + float(attr) * 0.01)
				lines.append("Equipat: %s  ·  mal %.1f  (Δ %+.1f)" % [
					equipped.display_name, old_damage, new_damage - old_damage,
				])
				lines.append("Crític equipat: %d%% ×%.2f  (Δ %+d%% · ×%+.2f)" % [
					equipped.crit_percent(), equipped.crit_multiplier,
					def.crit_percent() - equipped.crit_percent(),
					def.crit_multiplier - equipped.crit_multiplier,
				])
			else:
				lines.append("Equipat: %s  ·  pes %.2f  ·  valor %d" % [
					equipped.display_name, equipped.weight, equipped.base_value,
				])
				lines.append("Diferència: pes %+.2f  ·  valor %+d" % [
					def.weight - equipped.weight, def.base_value - equipped.base_value,
				])
	if def.is_weapon():
		lines.append("Mal base: %.1f  (%s)" % [def.base_damage, Attribute.display_name(def.damage_type)])
		var dmg_attr := GameState.get_attribute(def.damage_type)
		var attr_damage := def.base_damage * (1.0 + float(dmg_attr) * 0.01)
		lines.append("Estat de mal amb %s %d: %.1f" % [
			Attribute.display_name(def.damage_type), dmg_attr, attr_damage,
		])
		lines.append("Cadència: %s" % def.cadence_text())
		if def.has_magazine():
			lines.append("Carregador: %s trets  ·  recàrrega %.1f s" % [
				def.magazine_text(GameState.rounds_in_magazine(
					def, int(_stacks[_selected].get("uid", 0)))), def.reload_time,
			])
		lines.append("Crític: %d%%  ·  ×%.2f" % [def.crit_percent(), def.crit_multiplier])
		lines.append("Mal crític amb %s %d: %.1f" % [
			Attribute.display_name(def.damage_type), dmg_attr,
			attr_damage * def.crit_multiplier,
		])
		if def.is_durable():
			var current := float(_stacks[_selected].get("durability", def.max_durability))
			var state := "TRENCADA" if current <= 0.0 else "%d%%" % roundi(
				current / def.max_durability * 100.0
			)
			lines.append("Durabilitat: %d / %d  (%s)" % [
				roundi(current), roundi(def.max_durability), state,
			])
			lines.append("Repara-la al banc de fabricació de la gasolinera.")
	if def.category == ItemDef.Category.ARMOR:
		lines.append("Protecció: %s" % Armor.item_protection_text(def))
		if def.insulating:
			lines.append("Aïllament elèctric: sí (permet protegir del Voltage)")
		var equipped_armor := GameState.equipped_armor_defs()
		if not equipped_armor.is_empty():
			lines.append("Total equipat: %s" % Armor.combined_protection_text(equipped_armor))
	if def.is_consumable() and def.heal_amount > 0.0:
		var heal_total := def.heal_amount * (1.0 + float(GameState.get_attribute(Attribute.MEDICINA)) * 0.01) \
			* GameState.healing_talent_multiplier()
		lines.append("Cura: %.0f PV (amb Medicina)" % heal_total)
	if def.is_food():
		lines.append("Cura: %.0f PV a poc a poc, fora de combat (amb Supervivència)" % GameState.food_heal(def))
	if def.id == &"tiza":
		lines.append("Eufòria temporal: més moviment, atac cos a cos i recàrrega.")
		lines.append("Després arriba la baixada: el cos va més lent i la vista es torna borrosa a estones.")
		lines.append("Tornar-ne a consumir cancel·la la baixada.")
	_stats_label.text = "\n".join(lines)

	# Botó d'acció.
	if def.is_readable():
		_action_btn.visible = true
		_action_btn.text = "Llegir  [E]"
	elif GameState.is_equipable(def):
		_action_btn.visible = true
		if stack_equipped:
			_action_btn.text = "Des equipar  [%s]" % _slot_key(stack_equipped)
		else:
			_action_btn.text = "Equipar  [%s]" % _slot_key(stack_equipped)
	elif def.is_consumable():
		_action_btn.visible = true
		_action_btn.text = "Usar"
	elif def.is_food():
		_action_btn.visible = true
		_action_btn.text = "Menjar"
	else:
		_action_btn.visible = false

	_update_hotkey_row(def)
	_drop_btn.visible = true
	_drop_btn.text = "Descartar 1  [Q]"
	if _junk_mark_btn != null:
		_junk_mark_btn.visible = true
		if def.category == ItemDef.Category.JUNK:
			_junk_mark_btn.disabled = true
			_junk_mark_btn.text = "BROSSA DE CATEGORIA"
		else:
			_junk_mark_btn.disabled = false
			_junk_mark_btn.text = "Treure de la brossa  [X]" \
				if bool(_stacks[_selected].get("junk", false)) \
				else "Marcar com a brossa  [X]"


## Pinta els botons 1-9 segons l'objecte seleccionat i l'estat de cada ranura.
func _update_hotkey_row(def: ItemDef) -> void:
	if _hotkey_box == null:
		return
	var assignable := GameState.can_assign_hotbar(def)
	_hotkey_box.visible = assignable
	if not assignable:
		return
	var uid := _selected_uid()
	var parts: Array[String] = []
	for i in range(_hotkey_buttons.size()):
		var slot := i + 1
		var btn := _hotkey_buttons[i]
		var entry := GameState.hotbar_entry(slot)
		var occupied := not entry.is_empty()
		var assigned_here := GameState.is_hotbar_assigned(slot, def, uid)
		var other := GameState.hotbar_def(slot) if occupied else null
		btn.tooltip_text = "%d: %s" % [
			slot, other.display_name if other != null else "buit",
		]
		if assigned_here:
			MenuStyle.style_choice_button(btn, 13, true)
		elif occupied:
			MenuStyle.style_button(btn, 13, false)
		else:
			MenuStyle.style_button(btn, 13, true)
		if occupied:
			var item_name := other.display_name if other != null \
				else String(entry.get("id", ""))
			parts.append("%d %s" % [slot, item_name])
	if parts.is_empty():
		_hotkey_assign_label.text = "Cap ranura ràpida assignada."
	else:
		_hotkey_assign_label.text = "Assignades: " + "  ·  ".join(parts)


func _slot_key(equipped: bool) -> String:
	return "E" if equipped else "Enter"


func _highlight_selection() -> void:
	for i in range(_rows.size()):
		var row: Button = _rows[i]
		var def := (_stacks[i].def as ItemDef) if i < _stacks.size() else null
		var cat_color: Color = CAT_COLORS.get(def.category, GOLD_DIM) if def else GOLD_DIM
		_style_row(row, cat_color, i == _selected)
	if _scroll != null and _selected >= 0 and _selected < _rows.size():
		_scroll.call_deferred("ensure_control_visible", _rows[_selected])


func _update_footer() -> void:
	var inv := GameState.inventory
	_weight_label.text = "PES %.2f / %.0f" % [inv.total_weight(), inv.max_weight]
	_weight_label.modulate = Color(0.9, 0.3, 0.25) if inv.total_weight() > inv.max_weight * 0.9 else Color(1, 1, 1)
	_vaines_label.text = "%d VAINES" % inv.vaines


func _on_contents() -> void:
	if visible:
		_refresh()


func _on_equipment(_slot: StringName, _id: StringName) -> void:
	if visible:
		_refresh()


func _on_hotbar_changed() -> void:
	if visible:
		_refresh()


func _flash_header(text: String) -> void:
	_header_label.text = text
	_header_label.modulate = Color(1.4, 1.3, 0.9)
	var tw := create_tween()
	tw.tween_property(_header_label, "modulate", Color(1, 1, 1, 0), 1.2)


# --- Utilitats ----------------------------------------------------------------
