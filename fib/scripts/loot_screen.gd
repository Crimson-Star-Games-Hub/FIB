class_name LootScreen
extends Control
## Pantalla de botí (estil art decó negre i daurat).
##
## S'obre en interactuar amb un contenidor o un cadàver. Mostra a l'esquerra
## el que hi ha dins i a la dreta el teu inventari: pots agafar només el que
## vulguis, agafar-ho tot o deixar-hi objectes. Si hi ha diversos
## contenidors/cadàvers molt propers, surten tots junts separats per seccions
## amb el nom de cadascun.
##
## Quan una pila té més d'una unitat, en agafar-la (o deixar-la) s'obre un
## diàleg per triar quantes unitats: es pot escriure el número o usar els
## botons ràpids 1 / TOT.
##
## Ratolí: clic a una fila mou/obre la quantitat. Teclat: [↑↓] triar,
## [←→] o [Tab] canviar de columna, [E]/[Enter] moure la selecció,
## [F] agafar-ho tot i [Esc] tancar.

signal closed

const LootTransferScript := preload("res://scripts/loot_transfer.gd")

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const INK := Color(0.04, 0.04, 0.05)
const TEXT_SOFT := Color(0.9, 0.85, 0.75)
const ROW_BG := Color(0.10, 0.095, 0.085, 0.9)
const ROW_HOVER := Color(0.16, 0.14, 0.10, 0.95)
const ROW_SELECT := Color(0.20, 0.16, 0.07, 0.95)
const TAKE_COLOR := Color(0.40, 0.75, 0.50)
const LEAVE_COLOR := Color(0.88, 0.52, 0.30)
const ERROR_COLOR := Color(0.92, 0.42, 0.36)

const SIDE_SOURCE := 0
const SIDE_INVENTORY := 1

const ROW_HEIGHT := 54
const ROW_ICON_SIZE := 34
const ROW_PAD_H := 10
const ROW_PAD_V := 5

const PANEL_SIZE := Vector2(1040, 640)
const PANEL_MIN_HEIGHT := 500
const PANEL_SCREEN_MARGIN := 40

## Fonts obertes en aquesta sessió de botí (contenidors/cadàvers).
var _sources: Array = []
## Compatibilitat amb la font única: primera font oberta.
var _source: Object = null
## Seccions per font: [{source, title, entries, start}].
var _groups: Array = []
## Totes les entrades aplanades de totes les fonts.
var _entries: Array = []
## Referència de cada entrada aplanada: [{source, index, title}].
var _entry_refs: Array = []
var _inv_stacks: Array = []
var _side := SIDE_SOURCE
var _source_selected := 0
var _inv_selected := 0
var _hover: Dictionary = {}
## Font on es deixen els objectes de l'inventari (per defecte la primera).
var _deposit_target := 0
## Transferència pendent de confirmar la quantitat al diàleg.
var _pending_transfer: Dictionary = {}
## Cert mentre es manté premuda la tecla Maj (per al clic amb Maj: agafar-ho tot).
var _shift_down := false

var _panel: PanelContainer
var _title_label: Label
var _source_header: Label
var _inventory_header: Label
var _deposit_label: Label
var _source_list: VBoxContainer
var _inventory_list: VBoxContainer
var _detail_name: Label
var _detail_desc: Label
var _detail_info: Label
var _status_label: Label
var _weight_label: Label
var _dialog: ShopQuantityDialog


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()
	_update_panel_size()
	if not get_viewport().size_changed.is_connected(_update_panel_size):
		get_viewport().size_changed.connect(_update_panel_size)
	GameState.inventory_changed.connect(_on_inventory_changed)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and (
		(event as InputEventKey).keycode == KEY_SHIFT
		or (event as InputEventKey).physical_keycode == KEY_SHIFT
	):
		_shift_down = (event as InputEventKey).pressed
		return
	if _dialog != null and _dialog.is_open():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				_close()
				get_viewport().set_input_as_handled()
			KEY_TAB, KEY_LEFT, KEY_RIGHT:
				_side = SIDE_INVENTORY if _side == SIDE_SOURCE else SIDE_SOURCE
				_hover = {}
				_refresh()
				get_viewport().set_input_as_handled()
			KEY_UP:
				_move_selection(-1)
				get_viewport().set_input_as_handled()
			KEY_DOWN:
				_move_selection(1)
				get_viewport().set_input_as_handled()
			KEY_ENTER, KEY_KP_ENTER, KEY_E:
				_transfer_selected()
				get_viewport().set_input_as_handled()
			KEY_F:
				take_all()
				get_viewport().set_input_as_handled()


# --- Obrir i tancar -----------------------------------------------------------

## Obre la pantalla per a una sola font de botí (contenidor, cadàver...). La
## font ha d'implementar `loot_entries()`, `loot_take_at(index, count)` i
## `loot_put(entry)`; `loot_title()` és opcional.
func open_for(source: Object) -> void:
	open_for_group([source])


## Obre la pantalla per a un grup de fonts (contenidors/cadàvers propers).
func open_for_group(sources: Array) -> void:
	_sources.clear()
	for s in sources:
		if s != null and is_instance_valid(s):
			_sources.append(s)
	_source = _sources[0] if not _sources.is_empty() else null
	_deposit_target = 0
	_side = SIDE_SOURCE
	_source_selected = 0
	_inv_selected = 0
	_hover = {}
	_pending_transfer = {}
	_shift_down = Input.is_key_pressed(KEY_SHIFT)
	if _dialog != null:
		_dialog.close()
	if _status_label != null:
		_status_label.text = ""
	visible = true
	_refresh()
	get_viewport().gui_release_focus()


func _close() -> void:
	if _dialog != null:
		_dialog.close()
	_pending_transfer = {}
	_shift_down = false
	for s in _sources:
		if s != null and is_instance_valid(s) and s.has_method("persist_now"):
			s.call("persist_now")
	_sources.clear()
	_source = null
	visible = false
	closed.emit()


# --- Quantitats -----------------------------------------------------------------

## Demana quantes unitats agafar d'una entrada del botí (quan n'hi ha més d'una).
func _request_take(index: int) -> void:
	if index < 0 or index >= _entries.size():
		return
	var entry: Dictionary = _entries[index]
	var def := ItemDB.by_id(StringName(entry.get("id", &"")))
	var available := int(entry.get("count", 0))
	if def == null or available <= 0:
		return
	var fit := _max_fit_in_inventory(def, available)
	if fit <= 0:
		_flash_status("Inventari ple: no hi cap %s." % def.display_name)
		return
	_pending_transfer = {"direction": "take", "index": index}
	if _dialog != null:
		_dialog.open_for_loot(def.display_name, true, fit, 1)


## Demana quantes unitats deixar al contenidor d'una pila de l'inventari.
func _request_leave(index: int) -> void:
	var stack: Dictionary = GameState.inventory.stack_at(index)
	if stack.is_empty():
		return
	var def := stack.get("def", null) as ItemDef
	var available := mini(int(stack.get("count", 0)), _room_in(_source, def))
	if def == null or available <= 0:
		_flash_status("No hi cap.")
		return
	_pending_transfer = {"direction": "leave", "index": index}
	if _dialog != null:
		_dialog.open_for_loot(def.display_name, false, available, 1)


func _on_quantity_confirmed(count: int) -> void:
	if _pending_transfer.is_empty():
		return
	var direction := String(_pending_transfer.get("direction", ""))
	var index := int(_pending_transfer.get("index", -1))
	_pending_transfer = {}
	if direction == "take":
		_do_take(index, count)
	elif direction == "leave":
		_do_leave(index, count)


func _on_quantity_cancelled() -> void:
	_pending_transfer = {}


# --- Transferències -----------------------------------------------------------

## Passa la pila sencera (o `requested` unitats) de la font a l'inventari.
## Retorna quantes unitats s'han mogut (0 si no hi cap res).
func _transfer_source_to_inventory(index: int, requested: int = -1) -> int:
	if index < 0 or index >= _entry_refs.size():
		return 0
	var ref: Dictionary = _entry_refs[index]
	var source = ref.get("source", null)
	if source == null or not is_instance_valid(source):
		return 0
	var local_index := int(ref.get("index", -1))
	var res: Dictionary = LootTransferScript.source_to_inventory(source, local_index, requested)
	if bool(res.get("full", false)):
		var def := _def_at(_entries, index)
		if def != null:
			_flash_status("Inventari ple: no hi cap %s." % def.display_name)
		else:
			_flash_status("Inventari ple.")
	return int(res.get("moved", 0))


## Passa una pila (o `requested` unitats) de l'inventari a la font indicada
## (per defecte, el contenidor principal del grup).
func _transfer_inventory_to_source(index: int, requested: int = -1, target: int = -1) -> int:
	if _sources.is_empty():
		return 0
	var target_index := _deposit_target if target < 0 else target
	target_index = clampi(target_index, 0, _sources.size() - 1)
	var dest = _sources[target_index]
	if dest == null or not is_instance_valid(dest):
		return 0
	var stack: Dictionary = GameState.inventory.stack_at(index)
	if stack.is_empty():
		return 0
	var def := stack.get("def", null) as ItemDef
	var available := int(stack.get("count", 0))
	if def == null or available <= 0:
		return 0
	var amount := mini(available if requested <= 0 else mini(requested, available), _room_in(dest, def))
	if amount <= 0:
		_flash_status("No hi cap.")
		return 0
	var entry := {"id": def.id, "count": amount}
	if def.is_durable():
		entry["durability"] = float(stack.get("durability", def.max_durability))
	if not bool(dest.call("loot_put", entry)):
		return 0
	if not GameState.inventory.remove_at(index, amount):
		return 0
	return amount


## Unitats que hi caben. Només tenen límit les fonts amb `loot_room(def)` (els maleters dels vehicles).
func _room_in(dest, def: ItemDef) -> int:
	if def == null or dest == null or not dest.has_method("loot_room"):
		return 1 << 30
	return int(dest.call("loot_room", def))


## Executa una transferència d'agafar i actualitza la interfície.
func _do_take(index: int, amount: int = -1) -> void:
	var def := _def_at(_entries, index)
	var moved := _transfer_source_to_inventory(index, amount)
	if moved > 0 and def != null:
		if def.is_currency():
			_flash_status("Has agafat: %d Vaines." % moved)
		else:
			_flash_status("Has agafat: %s ×%d." % [def.display_name, moved])
	_side = SIDE_SOURCE
	_refresh()


## Executa una transferència de deixar i actualitza la interfície.
func _do_leave(index: int, amount: int = -1) -> void:
	var def := _def_at(_inv_stacks, index)
	var moved := _transfer_inventory_to_source(index, amount)
	if moved > 0 and def != null:
		_flash_status("Has deixat: %s ×%d." % [def.display_name, moved])
	_side = SIDE_INVENTORY
	_refresh()


## Mou la pila seleccionada segons la columna activa. Si té més d'una unitat,
## obre el diàleg de quantitat.
func _transfer_selected() -> void:
	if _side == SIDE_SOURCE:
		if _source_selected < 0 or _source_selected >= _entries.size():
			return
		var entry: Dictionary = _entries[_source_selected]
		if int(entry.get("count", 0)) > 1:
			_request_take(_source_selected)
			return
		_do_take(_source_selected)
	elif _side == SIDE_INVENTORY:
		if _inv_selected < 0 or _inv_selected >= _inv_stacks.size():
			return
		var stack: Dictionary = _inv_stacks[_inv_selected]
		if int(stack.get("count", 0)) > 1:
			_request_leave(_inv_selected)
			return
		_do_leave(_inv_selected)


## Agafa tot el que cap a l'inventari de totes les fonts obertes. Retorna les
## unitats mogudes.
func take_all() -> int:
	if _sources.is_empty():
		return 0
	var moved: int = LootTransferScript.take_all(_sources)
	_refresh()
	if moved > 0:
		_flash_status("Has agafat tot el botí (%d unitats)." % moved)
	elif _entries.is_empty():
		_flash_status("No hi queda res a dins.")
	else:
		_flash_status("Inventari ple: no hi cap res més.")
	return moved


## Quantitats màximes d'unitats de `def` que caben ara a l'inventari.
func _max_fit_in_inventory(def: ItemDef, want: int) -> int:
	return LootTransferScript.max_fit_in_inventory(def, want)


# --- Selecció ----------------------------------------------------------------

func _move_selection(delta: int) -> void:
	if _side == SIDE_SOURCE:
		if _entries.is_empty():
			return
		_source_selected = clampi(_source_selected + delta, 0, _entries.size() - 1)
	else:
		if _inv_stacks.is_empty():
			return
		_inv_selected = clampi(_inv_selected + delta, 0, _inv_stacks.size() - 1)
	_hover = {}
	_refresh()


func _def_at(list: Array, index: int) -> ItemDef:
	if index < 0 or index >= list.size():
		return null
	var item: Dictionary = list[index]
	if item.has("def"):
		return item.get("def", null) as ItemDef
	return ItemDB.by_id(StringName(item.get("id", &"")))


func _on_source_row_pressed(idx: int, force_shift: bool = false) -> void:
	if idx < 0 or idx >= _entries.size():
		return
	if force_shift or _shift_down or Input.is_key_pressed(KEY_SHIFT):
		take_all()
		return
	_side = SIDE_SOURCE
	_source_selected = idx
	_hover = {}
	var entry: Dictionary = _entries[idx]
	_refresh()
	if int(entry.get("count", 0)) > 1:
		_request_take(idx)
		return
	_do_take(idx)


func _on_inventory_row_pressed(idx: int) -> void:
	if idx < 0 or idx >= _inv_stacks.size():
		return
	_side = SIDE_INVENTORY
	_inv_selected = idx
	_hover = {}
	var stack: Dictionary = _inv_stacks[idx]
	_refresh()
	if int(stack.get("count", 0)) > 1:
		_request_leave(idx)
		return
	_do_leave(idx)


# --- Refresc ------------------------------------------------------------------

func _refresh() -> void:
	var collected: Dictionary = LootTransferScript.collect_entries(_sources)
	_sources = collected["sources"]
	_groups = collected["groups"]
	_entries = collected["entries"]
	_entry_refs = collected["refs"]
	_source = _sources[0] if not _sources.is_empty() else null
	if _groups.size() > 1:
		_title_label.text = "BOTÍ · %d CONTENIDORS" % _groups.size()
	elif _groups.size() == 1:
		_title_label.text = String(_groups[0].title)
	else:
		_title_label.text = "BOTÍ"
	_inv_stacks = GameState.inventory.stacks()
	_clamp_selections()
	_rebuild_source_list()
	_rebuild_inventory_list()
	_update_headers()
	_update_detail()
	_update_footer()


func _clamp_selections() -> void:
	if _entries.is_empty():
		_source_selected = 0
	else:
		_source_selected = clampi(_source_selected, 0, _entries.size() - 1)
	if _inv_stacks.is_empty():
		_inv_selected = 0
	else:
		_inv_selected = clampi(_inv_selected, 0, _inv_stacks.size() - 1)
	if _sources.is_empty():
		_deposit_target = 0
	else:
		_deposit_target = clampi(_deposit_target, 0, _sources.size() - 1)


func _rebuild_source_list() -> void:
	_clear_list(_source_list)
	if _groups.is_empty():
		_source_list.add_child(MenuStyle.label("Buit.", 15, GOLD_DIM))
		return
	var multi := _groups.size() > 1
	for g in _groups:
		var start := int(g.get("start", 0))
		var entries: Array = g.get("entries", [])
		if multi:
			var head := MenuStyle.label("[%s]" % String(g.get("title", "BOTÍ")), 16, GOLD)
			_source_list.add_child(head)
			var sep := HSeparator.new()
			sep.modulate = GOLD_DIM
			_source_list.add_child(sep)
		if entries.is_empty():
			_source_list.add_child(MenuStyle.label("Buit.", 14, GOLD_DIM))
			continue
		for local in range(entries.size()):
			var entry: Dictionary = entries[local]
			var def := ItemDB.by_id(StringName(entry.get("id", &"")))
			if def == null:
				continue
			var count := int(entry.get("count", 0))
			var flat := start + local
			var btn := _row_button(
				def.icon, def.display_name, "×%d" % count,
				flat == _source_selected and _side == SIDE_SOURCE,
				TAKE_COLOR, SIDE_SOURCE, flat
			)
			var idx := flat
			btn.pressed.connect(_on_source_row_pressed.bind(idx))
			_source_list.add_child(btn)


func _rebuild_inventory_list() -> void:
	_clear_list(_inventory_list)
	if _inv_stacks.is_empty():
		_inventory_list.add_child(MenuStyle.label("No portes cap objecte.", 15, GOLD_DIM))
		return
	for i in range(_inv_stacks.size()):
		var stack: Dictionary = _inv_stacks[i]
		var def := stack.get("def", null) as ItemDef
		if def == null:
			continue
		var subtitle := "×%d" % int(stack.get("count", 0))
		if GameState.is_stack_equipped(def, int(stack.get("uid", 0))):
			subtitle += " · EQUIPADA"
		var btn := _row_button(
			def.icon, def.display_name, subtitle,
			i == _inv_selected and _side == SIDE_INVENTORY,
			LEAVE_COLOR, SIDE_INVENTORY, i
		)
		var idx := i
		btn.pressed.connect(_on_inventory_row_pressed.bind(idx))
		_inventory_list.add_child(btn)


func _update_headers() -> void:
	_source_header.text = "DINS · %d" % _entries.size()
	_inventory_header.text = "INVENTARI · %d" % _inv_stacks.size()
	if _groups.size() > 1 and _deposit_target < _groups.size():
		_deposit_label.text = "DEIXAR A: [%s]" % String(_groups[_deposit_target].get("title", ""))
		_deposit_label.visible = true
	else:
		_deposit_label.text = ""
		_deposit_label.visible = false


func _update_footer() -> void:
	var inv := GameState.inventory
	_weight_label.text = "PES %.2f / %.0f" % [inv.total_weight(), inv.max_weight]
	_weight_label.modulate = Color(0.9, 0.3, 0.25) if inv.total_weight() > inv.max_weight * 0.9 \
		else Color(1, 1, 1)


func _detail_ref() -> Dictionary:
	if not _hover.is_empty():
		var side := int(_hover.get("side", -1))
		var idx := int(_hover.get("idx", -1))
		if _ref_valid(side, idx):
			return _make_ref(side, idx)
	if _side == SIDE_SOURCE and _ref_valid(SIDE_SOURCE, _source_selected):
		return _make_ref(SIDE_SOURCE, _source_selected)
	if _side == SIDE_INVENTORY and _ref_valid(SIDE_INVENTORY, _inv_selected):
		return _make_ref(SIDE_INVENTORY, _inv_selected)
	return {}


func _ref_valid(side: int, idx: int) -> bool:
	if side == SIDE_SOURCE:
		return idx >= 0 and idx < _entries.size()
	if side == SIDE_INVENTORY:
		return idx >= 0 and idx < _inv_stacks.size()
	return false


func _make_ref(side: int, idx: int) -> Dictionary:
	var def := _def_at(_entries if side == SIDE_SOURCE else _inv_stacks, idx)
	if def == null:
		return {}
	var count: int
	if side == SIDE_SOURCE:
		count = int((_entries[idx] as Dictionary).get("count", 0))
	else:
		count = int((_inv_stacks[idx] as Dictionary).get("count", 0))
	var title := ""
	if side == SIDE_SOURCE and idx < _entry_refs.size():
		title = String((_entry_refs[idx] as Dictionary).get("title", ""))
	return {"def": def, "count": count, "side": side, "title": title}


func _update_detail() -> void:
	var ref := _detail_ref()
	if ref.is_empty():
		_detail_name.text = "—"
		_detail_desc.text = ""
		_detail_info.text = "Tria un objecte per moure'l entre el botí i l'inventari."
		return
	var def: ItemDef = ref.def
	_detail_name.text = def.display_name
	_detail_desc.text = def.description
	var count := int(ref.count)
	var action := "Clic / [E] per agafar"
	if int(ref.side) == SIDE_SOURCE:
		if count > 1:
			action = "Clic / [E] per triar quantes agafar"
	else:
		action = "Clic / [E] per deixar"
		if count > 1:
			action = "Clic / [E] per triar quantes deixar"
	var extra := ""
	if int(ref.side) == SIDE_SOURCE and not String(ref.get("title", "")).is_empty() and _groups.size() > 1:
		extra = "  ·  [%s]" % String(ref.title)
	if def.is_currency():
		_detail_info.text = "×%d  ·  En agafar-les se sumen directament al saldo  ·  %s%s" % [
			count, action, extra,
		]
	else:
		_detail_info.text = "×%d  ·  Pes: %.2f  ·  Valor: %d Vaines  ·  %s%s" % [
			count, def.weight, def.base_value, action, extra,
		]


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
	panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(panel)
	_panel = panel

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 9)
	panel.add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	_title_label = MenuStyle.label("BOTÍ", 25, GOLD)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title_label)
	var close_hint := MenuStyle.label("[Esc] tancar", 13, GOLD_DIM)
	header.add_child(close_hint)

	root.add_child(MenuStyle.separator())

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	root.add_child(body)

	var source_col := VBoxContainer.new()
	source_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	source_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(source_col)
	_source_header = MenuStyle.label("DINS · 0", 17, GOLD)
	source_col.add_child(_source_header)
	_source_list = VBoxContainer.new()
	_source_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_source_list.add_theme_constant_override("separation", 5)
	var source_scroll := _scroll(_source_list)
	source_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	source_col.add_child(source_scroll)

	body.add_child(MenuStyle.vseparator())

	var inv_col := VBoxContainer.new()
	inv_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inv_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(inv_col)
	_inventory_header = MenuStyle.label("INVENTARI · 0", 17, GOLD)
	inv_col.add_child(_inventory_header)
	_deposit_label = MenuStyle.label("", 12, GOLD_DIM)
	_deposit_label.visible = false
	inv_col.add_child(_deposit_label)
	_inventory_list = VBoxContainer.new()
	_inventory_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inventory_list.add_theme_constant_override("separation", 5)
	var inv_scroll := _scroll(_inventory_list)
	inv_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inv_col.add_child(inv_scroll)

	root.add_child(MenuStyle.separator())

	_detail_name = MenuStyle.label("—", 21, GOLD)
	root.add_child(_detail_name)
	_detail_desc = MenuStyle.label("", 14, TEXT_SOFT)
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_detail_desc)
	_detail_info = MenuStyle.label("", 15, TEXT_SOFT)
	_detail_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_detail_info)

	var footer := HBoxContainer.new()
	root.add_child(footer)
	_weight_label = MenuStyle.label("", 15, TEXT_SOFT)
	_weight_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(_weight_label)

	_status_label = MenuStyle.label("", 14, TAKE_COLOR)
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	footer.add_child(_status_label)

	root.add_child(MenuStyle.label(
		"[Clic] moure   [Maj+Clic] agafar-ho tot   [↑↓] triar   "
		+ "[←→ / Tab] canviar de columna   [E] moure selecció   [F] tot   [Esc] tancar",
		12, GOLD_DIM
	))

	# El diàleg de quantitat va al final perquè quedi per sobre de la resta.
	_dialog = ShopQuantityDialog.new()
	add_child(_dialog)
	_dialog.confirmed.connect(_on_quantity_confirmed)
	_dialog.cancelled.connect(_on_quantity_cancelled)


func _row_button(
	icon: Texture2D,
	title: String,
	subtitle: String,
	selected: bool,
	accent: Color,
	side: int,
	index: int,
) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.clip_contents = true
	var style := StyleBoxFlat.new()
	style.bg_color = ROW_SELECT if selected else ROW_BG
	style.border_color = GOLD if selected else accent.darkened(0.35)
	style.set_border_width_all(2 if selected else 1)
	style.set_corner_radius_all(3)
	style.content_margin_left = ROW_PAD_H
	style.content_margin_right = ROW_PAD_H
	style.content_margin_top = ROW_PAD_V
	style.content_margin_bottom = ROW_PAD_V
	btn.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate()
	hover.bg_color = ROW_HOVER
	hover.border_color = GOLD
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", style)
	btn.add_theme_stylebox_override("focus", hover)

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

	var name_label := MenuStyle.label(title, 15, TEXT_SOFT)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(name_label)

	var sub_label := MenuStyle.label(subtitle, 13, accent)
	sub_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(sub_label)

	btn.mouse_entered.connect(_set_hover.bind(side, index))
	btn.mouse_exited.connect(_clear_hover.bind(side, index))
	return btn


func _scroll(child: Control) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(child)
	return scroll


func _update_panel_size() -> void:
	if _panel == null:
		return
	var viewport_height := get_viewport_rect().size.y
	var height := clampf(
		viewport_height - PANEL_SCREEN_MARGIN, PANEL_MIN_HEIGHT, PANEL_SIZE.y
	)
	_panel.custom_minimum_size = Vector2(PANEL_SIZE.x, height)


func _clear_list(list: VBoxContainer) -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()


func _set_hover(side: int, idx: int) -> void:
	_hover = {"side": side, "idx": idx}
	_update_detail()


func _clear_hover(side: int, idx: int) -> void:
	if int(_hover.get("side", -1)) != side or int(_hover.get("idx", -1)) != idx:
		return
	_hover = {}
	_update_detail()


func _flash_status(text: String) -> void:
	if _status_label == null:
		return
	_status_label.text = text
	_status_label.modulate = Color(1.35, 1.25, 0.9)
	var tw := create_tween()
	tw.tween_property(_status_label, "modulate", Color(1, 1, 1), 1.2)


func _on_inventory_changed() -> void:
	if visible:
		_refresh()
