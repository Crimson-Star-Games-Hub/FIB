class_name QuickLoot
extends Control
## Saqueig ràpid d'estil Fallout 4: una llista compacta sobre el joc, sense
## pantalla modal ni bloquejar el moviment. En interactuar amb un contenidor o
## cadàver (E) s'obre aquesta llista amb el botí de totes les fonts properes.
##
## El panell surt centrat a la pantalla i és més alt perquè hi càpiguen més
## files. Ratolí: clic a una fila agafa tota la pila; Maj+clic (o el botó
## AGAFAR-HO TOT) agafa tot el botí de cop; la roda (o [↑↓]) puja i baixa per
## la llista i la desplaça si hi ha més files de les que es veuen. [E]/[Enter]
## agafa la selecció, [F] agafa-ho tot, [Tab] obre la interfície completa per
## deixar-hi objectes i [Esc] tanca. Si el jugador s'allunya, es tanca sol.

signal closed
## Demana obrir la pantalla completa (`LootScreen`) per transferir o deixar coses.
signal full_interface_requested(sources: Array)

const LootTransferScript := preload("res://scripts/loot_transfer.gd")

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const TEXT_SOFT := Color(0.9, 0.85, 0.75)
const ROW_BG := Color(0.10, 0.095, 0.085, 0.92)
const ROW_HOVER := Color(0.16, 0.14, 0.10, 0.96)
const ROW_SELECT := Color(0.20, 0.16, 0.07, 0.96)
const TAKE_COLOR := Color(0.40, 0.75, 0.50)

const PANEL_WIDTH := 400.0
const PANEL_SCREEN_MARGIN := 40
const MAX_LIST_HEIGHT := 368.0
const ROW_HEIGHT := 42
const ROW_ICON_SIZE := 26
const ROW_SEPARATION := 4
## Files mínimes/màximes que ensenya el panell abans de fer scroll.
const MIN_VISIBLE_ROWS := 4
const MAX_VISIBLE_ROWS := 8
## Distància màxima (m) per mantenir la llista oberta; si el jugador s'allunya
## més, es tanca i es torna a capturar el ratolí.
const AUTO_CLOSE_DISTANCE := 4.0

var _sources: Array = []
var _groups: Array = []
var _entries: Array = []
var _entry_refs: Array = []
var _selected := 0
var _is_open := false
var _shift_down := false
## Cert perquè el proper rebuild deixi la llista a dalt de tot (en obrir).
var _reset_scroll_on_rebuild := false
## Identificador perquè només l'últim desplaçament ajornat tingui efecte.
var _scroll_ticket := 0

var _panel: PanelContainer
var _title_label: Label
var _list: VBoxContainer
var _scroll: ScrollContainer
var _status_label: Label
var _take_all_button: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	set_process(true)
	set_process_input(true)
	_build_ui()


func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", PANEL_SCREEN_MARGIN)
	margin.add_theme_constant_override("margin_right", PANEL_SCREEN_MARGIN)
	margin.add_theme_constant_override("margin_top", PANEL_SCREEN_MARGIN)
	margin.add_theme_constant_override("margin_bottom", PANEL_SCREEN_MARGIN)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(margin)

	# El CenterContainer deixa el panell al mig exacte de la pantalla.
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(PANEL_WIDTH, 0)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := MenuStyle.panel_style()
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	_panel.add_theme_stylebox_override("panel", style)
	center.add_child(_panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	_panel.add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	_title_label = MenuStyle.label("BOTÍ", 19, GOLD)
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.clip_text = true
	header.add_child(_title_label)
	header.add_child(MenuStyle.label("[Esc]", 12, GOLD_DIM))

	var sep := HSeparator.new()
	sep.modulate = GOLD_DIM
	root.add_child(sep)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(_scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", ROW_SEPARATION)
	_scroll.add_child(_list)

	_status_label = MenuStyle.label("", 12, TAKE_COLOR)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_status_label)

	_take_all_button = Button.new()
	_take_all_button.text = "AGAFAR-HO TOT  [Maj+Clic / F]"
	_take_all_button.focus_mode = Control.FOCUS_NONE
	MenuStyle.style_button(_take_all_button, 15)
	_take_all_button.pressed.connect(func() -> void: take_all())
	root.add_child(_take_all_button)

	var hint := MenuStyle.label(
		"[Clic] agafar · [Maj+Clic] tot · [Roda / ↑↓] triar · [Tab] interfície · [Esc] tancar",
		11, GOLD_DIM
	)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(hint)


func _gui_input(event: InputEvent) -> void:
	if not _is_open:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and (mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT):
			close()
			accept_event()


func _input(event: InputEvent) -> void:
	if not _is_open:
		return
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.keycode == KEY_SHIFT or key.physical_keycode == KEY_SHIFT:
			_shift_down = key.pressed
			return
		if not key.pressed or key.echo:
			return
		match key.keycode:
			KEY_ESCAPE:
				close()
				_consume_input()
			KEY_TAB:
				_request_full_interface()
				_consume_input()
			KEY_UP:
				_move_selection(-1)
				_consume_input()
			KEY_DOWN:
				_move_selection(1)
				_consume_input()
			KEY_E, KEY_ENTER, KEY_KP_ENTER:
				if _shift_held():
					take_all()
				else:
					take_selected()
				_consume_input()
			KEY_F:
				take_all()
				_consume_input()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if not mb.pressed:
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_move_selection(-1)
			_consume_input()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_move_selection(1)
			_consume_input()


func _process(_delta: float) -> void:
	if not _is_open:
		return
	if GameState.modal_open:
		close(false)
		return
	if _sources.is_empty():
		close(false)
		return
	var tree := get_tree()
	if tree == null:
		return
	var player := tree.get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var p := player.global_position
	var nearest := INF
	var any_valid := false
	for s in _sources:
		if s == null or not is_instance_valid(s):
			continue
		if s is Node3D:
			any_valid = true
			nearest = minf(nearest, p.distance_to((s as Node3D).global_position))
	if not any_valid:
		close()
		return
	if nearest > AUTO_CLOSE_DISTANCE:
		close()


func _consume_input() -> void:
	var vp := get_viewport()
	if vp != null:
		vp.set_input_as_handled()


# --- Obrir i tancar -----------------------------------------------------------

## Obre la llista ràpida per a una sola font de botí.
func open_for(source: Object) -> void:
	open_for_group([source])


## Obre la llista ràpida per a un grup de contenidors/cadàvers propers.
func open_for_group(sources: Array) -> void:
	_sources.clear()
	for s in sources:
		if s != null and is_instance_valid(s):
			_sources.append(s)
	if _sources.is_empty():
		return
	_selected = 0
	_shift_down = Input.is_key_pressed(KEY_SHIFT)
	_reset_scroll_on_rebuild = true
	if _status_label != null:
		_status_label.text = ""
	_is_open = true
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_refresh()
	var vp := get_viewport()
	if vp != null:
		vp.gui_release_focus()


## Tanca la llista. Si `restore_mouse` és cert i no hi ha cap modal obert,
## torna a capturar el ratolí per continuar jugant.
func close(restore_mouse: bool = true) -> void:
	if not _is_open and not visible:
		return
	_is_open = false
	visible = false
	_shift_down = false
	for s in _sources:
		if s != null and is_instance_valid(s) and s.has_method("persist_now"):
			s.call("persist_now")
	_sources.clear()
	_groups.clear()
	_entries.clear()
	_entry_refs.clear()
	_selected = 0
	_reset_scroll_on_rebuild = false
	_scroll_ticket += 1
	if restore_mouse and not GameState.modal_open:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	closed.emit()


func is_open() -> bool:
	return _is_open


# --- Accions ------------------------------------------------------------------

## Agafa la pila seleccionada (o el que hi cap) de la primera font que la té.
func take_selected() -> int:
	if _selected < 0 or _selected >= _entry_refs.size():
		return 0
	return _take_flat(_selected)


## Agafa tot el que cap de totes les fonts obertes. Si el botí queda buit, es
## tanca la llista per tornar al joc a l'instant.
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
	if moved > 0 and _entries.is_empty():
		close()
	return moved


func _take_flat(flat_index: int) -> int:
	if flat_index < 0 or flat_index >= _entry_refs.size():
		return 0
	if flat_index >= _entries.size():
		return 0
	var entry: Dictionary = _entries[flat_index]
	var def := ItemDB.by_id(StringName(entry.get("id", &"")))
	var ref: Dictionary = _entry_refs[flat_index]
	var source = ref.get("source", null)
	var local_index := int(ref.get("index", -1))
	var result: Dictionary = LootTransferScript.source_to_inventory(source, local_index, -1)
	var moved := int(result.get("moved", 0))
	if moved > 0 and def != null:
		if def.is_currency():
			_flash_status("Has agafat: %d Vaines." % moved)
		else:
			_flash_status("Has agafat: %s ×%d." % [def.display_name, moved])
	elif bool(result.get("full", false)) and def != null:
		_flash_status("Inventari ple: no hi cap %s." % def.display_name)
	_refresh()
	if moved > 0 and _entries.is_empty():
		close()
	return moved


func _move_selection(delta: int) -> void:
	if _entries.is_empty():
		return
	_selected = clampi(_selected + delta, 0, _entries.size() - 1)
	_rebuild_list()


func _on_row_pressed(index: int, force_shift: bool = false) -> void:
	if index < 0 or index >= _entries.size():
		return
	_selected = index
	if force_shift or _shift_held():
		take_all()
		return
	_take_flat(index)


func _request_full_interface() -> void:
	if not _is_open:
		return
	var sources := _sources.duplicate()
	close(false)
	full_interface_requested.emit(sources)


func _shift_held() -> bool:
	return _shift_down or Input.is_key_pressed(KEY_SHIFT)


# --- Refresc i interfície -----------------------------------------------------

func _refresh() -> void:
	var collected: Dictionary = LootTransferScript.collect_entries(_sources)
	_sources = collected["sources"]
	_groups = collected["groups"]
	_entries = collected["entries"]
	_entry_refs = collected["refs"]
	if _entries.is_empty():
		_selected = 0
	else:
		_selected = clampi(_selected, 0, _entries.size() - 1)
	if _groups.size() > 1:
		_title_label.text = "BOTÍ · %d CONTENIDORS" % _groups.size()
	elif _groups.size() == 1:
		_title_label.text = String(_groups[0].get("title", "BOTÍ"))
	else:
		_title_label.text = "BOTÍ"
	_rebuild_list()


func _rebuild_list() -> void:
	if _list == null:
		return
	var keep_scroll := _scroll.scroll_vertical
	if _reset_scroll_on_rebuild:
		keep_scroll = 0
		_reset_scroll_on_rebuild = false
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var rows := 0
	var selected_row: Control = null
	if _groups.is_empty():
		_list.add_child(MenuStyle.label("Buit.", 14, GOLD_DIM))
	else:
		var multi := _groups.size() > 1
		for g in _groups:
			var start := int(g.get("start", 0))
			var entries: Array = g.get("entries", [])
			if multi:
				var head := MenuStyle.label("[%s]" % String(g.get("title", "BOTÍ")), 13, GOLD)
				_list.add_child(head)
			if entries.is_empty():
				_list.add_child(MenuStyle.label("Buit.", 13, GOLD_DIM))
				continue
			for local in range(entries.size()):
				var entry: Dictionary = entries[local]
				var def := ItemDB.by_id(StringName(entry.get("id", &"")))
				if def == null:
					continue
				var count := int(entry.get("count", 0))
				var flat := start + local
				var selected := flat == _selected
				var btn := _row_button(
					def.icon, def.display_name, "×%d" % count,
					selected, flat
				)
				_list.add_child(btn)
				if selected:
					selected_row = btn
				rows += 1
	var visible_rows := clampi(rows, MIN_VISIBLE_ROWS, MAX_VISIBLE_ROWS)
	var list_height := visible_rows * (ROW_HEIGHT + ROW_SEPARATION)
	if rows > MAX_VISIBLE_ROWS:
		list_height = MAX_LIST_HEIGHT
	_scroll.custom_minimum_size = Vector2(0, list_height)
	if _take_all_button != null:
		_take_all_button.disabled = _entries.is_empty()
	_scroll_ticket += 1
	_restore_scroll_and_reveal.call_deferred(_scroll_ticket, keep_scroll, selected_row)


## Deixa el scroll on era i, si cal, desplaça la llista perquè la fila
## seleccionada (la que mouen la roda i les fletxes) quedi visible.
func _restore_scroll_and_reveal(ticket: int, keep_scroll: int, selected_row: Control) -> void:
	if ticket != _scroll_ticket or not _is_open or _scroll == null:
		return
	_scroll.scroll_vertical = keep_scroll
	if selected_row != null and is_instance_valid(selected_row):
		_scroll.ensure_control_visible(selected_row)
	# Segon pas després del recalcule de layout dels contenidors.
	_reveal_after_layout.call_deferred(ticket, selected_row)


func _reveal_after_layout(ticket: int, selected_row: Control) -> void:
	if ticket != _scroll_ticket or not _is_open or _scroll == null:
		return
	if selected_row != null and is_instance_valid(selected_row) and selected_row.is_inside_tree():
		_scroll.ensure_control_visible(selected_row)


func _row_button(
	icon: Texture2D,
	title: String,
	subtitle: String,
	selected: bool,
	index: int,
) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, ROW_HEIGHT)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.clip_contents = true
	btn.focus_mode = Control.FOCUS_NONE
	var style := StyleBoxFlat.new()
	style.bg_color = ROW_SELECT if selected else ROW_BG
	style.border_color = GOLD if selected else TAKE_COLOR.darkened(0.45)
	style.set_border_width_all(2 if selected else 1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	btn.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate()
	hover.bg_color = ROW_HOVER
	hover.border_color = GOLD
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", style)
	btn.add_theme_stylebox_override("focus", hover)

	var pad := MarginContainer.new()
	pad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pad.add_theme_constant_override("margin_left", 8)
	pad.add_theme_constant_override("margin_right", 8)
	pad.add_theme_constant_override("margin_top", 3)
	pad.add_theme_constant_override("margin_bottom", 3)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(pad)

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 7)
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

	var name_label := MenuStyle.label(title, 14, TEXT_SOFT)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.clip_text = true
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(name_label)

	var sub_label := MenuStyle.label(subtitle, 12, TAKE_COLOR)
	sub_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sub_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(sub_label)

	btn.pressed.connect(_on_row_pressed.bind(index))
	return btn


func _flash_status(text: String) -> void:
	if _status_label == null:
		return
	_status_label.text = text
	_status_label.modulate = Color(1.35, 1.25, 0.9)
	var tw := create_tween()
	tw.tween_property(_status_label, "modulate", Color(1, 1, 1), 1.2)
