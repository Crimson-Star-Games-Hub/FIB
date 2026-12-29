class_name SaveSlotsScreen
extends Control
## Pantalla de partides (art decó). Llista l'autoguardat i tres ranures manuals
## i permet carregar-les o desar-hi la partida actual. Emet `closed` en tornar.
##
## Es fa servir des del menú principal (només càrrega) i des del menú de pausa
## (càrrega i guardat). No toca `GameState.modal_open`: el seu propietari ja
## manté el joc bloquejat o en pausa.

signal closed

enum Mode { LOAD, SAVE }

## Constants per als consumidors que carreguen aquest script amb `preload` (així
## no depenen del registre global de `class_name`).
const MODE_LOAD := 0
const MODE_SAVE := 1

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const INK := Color(0.04, 0.04, 0.05)
const TEXT_SOFT := Color(0.9, 0.85, 0.75)
const ERROR_COLOR := Color(0.95, 0.45, 0.4)
const SLOT_TITLES := {
	&"autosave": "AUTOGUARDAT",
	&"autosave_2": "AUTOGUARDAT · PERSONATGE ANTERIOR",
	&"autosave_3": "AUTOGUARDAT · PERSONATGE MÉS ANTIC",
	&"slot_1": "PARTIDA 1",
	&"slot_2": "PARTIDA 2",
	&"slot_3": "PARTIDA 3",
}

var mode: int = Mode.LOAD

var _panel: PanelContainer
var _title: Label
var _subtitle: Label
var _list: VBoxContainer
var _hint: Label
var _confirm: ConfirmationDialog
var _pending_action := ""
var _pending_slot: StringName = &""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()
	_build_confirm()
	SaveGame.save_failed.connect(_on_save_failed)


func open(new_mode: int = Mode.LOAD) -> void:
	mode = new_mode
	visible = true
	_title.text = "CARREGAR PARTIDA" if mode == Mode.LOAD else "GUARDAR PARTIDA"
	_subtitle.text = "Tria una ranura." if mode == Mode.LOAD \
		else "Tria on vols desar la partida."
	_hint.text = ""
	_refresh()
	if _list.get_child_count() > 0:
		var first := _list.get_child(0) as Control
		if first != null:
			var button := first.get_node_or_null("Cos/Accions/Primari") as Button
			if button != null:
				button.grab_focus()


func _close() -> void:
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if _confirm != null and _confirm.visible:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		_close()
		get_viewport().set_input_as_handled()


# --- Interfície ---------------------------------------------------------------

func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(780, 0)
	_panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(_panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	_panel.add_child(root)

	_title = MenuStyle.label("CARREGAR PARTIDA", 26, GOLD)
	root.add_child(_title)
	_subtitle = MenuStyle.label("", 15, GOLD_DIM)
	root.add_child(_subtitle)
	root.add_child(_gold_line())

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 430)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_list)

	root.add_child(_gold_line())
	_hint = MenuStyle.label("", 14, TEXT_SOFT)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_hint)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	root.add_child(footer)
	var close := Button.new()
	close.name = "Tancar"
	close.text = "TORNAR"
	MenuStyle.style_button(close, 16)
	close.pressed.connect(_close)
	footer.add_child(close)


func _build_confirm() -> void:
	_confirm = ConfirmationDialog.new()
	_confirm.name = "ConfirmacioRanura"
	_confirm.title = "CONFIRMAR"
	_confirm.ok_button_text = "CONFIRMAR"
	_confirm.cancel_button_text = "CANCEL·LAR"
	_confirm.confirmed.connect(_on_confirmed)
	add_child(_confirm)


func _refresh() -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for slot_id in SaveGame.ALL_SLOTS:
		# Els autoguardats d'altres personatges només surten si n'hi ha.
		if _is_other_character_autosave(slot_id) and not SaveGame.slot_exists(slot_id):
			continue
		_list.add_child(_build_slot_row(slot_id))
	_list.add_child(MenuStyle.spacer(2))


func _is_other_character_autosave(slot_id: StringName) -> bool:
	return slot_id != SaveGame.AUTO_SLOT and slot_id in SaveGame.AUTO_SLOTS


func _build_slot_row(slot_id: StringName) -> Control:
	var info := SaveGame.slot_info(slot_id)
	var exists := bool(info.get("exists", false))
	var row := PanelContainer.new()
	row.name = String(slot_id)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.075, 0.065, 0.92)
	style.border_color = GOLD_DIM
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	row.add_theme_stylebox_override("panel", style)

	var body := HBoxContainer.new()
	body.name = "Cos"
	body.add_theme_constant_override("separation", 12)
	row.add_child(body)

	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texts.add_theme_constant_override("separation", 2)
	body.add_child(texts)

	var slot_name := String(SLOT_TITLES.get(slot_id, String(slot_id)))
	texts.add_child(MenuStyle.label(slot_name, 17, GOLD))
	var detail := MenuStyle.label("BUIDA", 15, GOLD_DIM)
	if exists:
		var date := _format_date(int(info.get("saved_at", 0)))
		detail.text = "%s · Nivell %d · Dia %d · %s" % [
			String(info.get("name", "Sense nom")),
			int(info.get("level", 1)),
			int(info.get("day", 1)),
			String(info.get("zone", "—")),
		]
		if not date.is_empty():
			detail.text += "  ·  " + date
		if bool(info.get("recovered", false)):
			detail.text += "  ·  PARTIDA MALMESA: es carregarà la còpia anterior"
			detail.add_theme_color_override("font_color", ERROR_COLOR)
			detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texts.add_child(detail)

	var actions := HBoxContainer.new()
	actions.name = "Accions"
	actions.add_theme_constant_override("separation", 6)
	body.add_child(actions)

	var primary := Button.new()
	primary.name = "Primari"
	primary.custom_minimum_size = Vector2(118, 36)
	if mode == Mode.LOAD:
		primary.text = "CARREGAR" if exists else "BUIDA"
		primary.disabled = not exists
	else:
		primary.text = "GUARDAR"
		# No s'hi pot desar: hi ha la partida d'un altre personatge.
		primary.disabled = not SaveGame.can_save() or _is_other_character_autosave(slot_id)
	primary.pressed.connect(_on_primary_pressed.bind(slot_id))
	MenuStyle.style_button(primary, 14)
	actions.add_child(primary)

	if exists and mode == Mode.SAVE:
		var erase := Button.new()
		erase.name = "Esborrar"
		erase.text = "ESBORRAR"
		erase.custom_minimum_size = Vector2(96, 36)
		erase.pressed.connect(_on_delete_pressed.bind(slot_id))
		MenuStyle.style_button(erase, 13, true)
		actions.add_child(erase)
	return row


func _on_primary_pressed(slot_id: StringName) -> void:
	if mode == Mode.LOAD:
		_load_slot(slot_id)
		return
	if SaveGame.slot_exists(slot_id):
		_pending_action = "save"
		_pending_slot = slot_id
		_confirm.dialog_text = "Vols sobreescriure %s?" % String(SLOT_TITLES.get(slot_id, slot_id))
		_confirm.popup_centered()
		return
	_save_slot(slot_id)


func _on_delete_pressed(slot_id: StringName) -> void:
	_pending_action = "delete"
	_pending_slot = slot_id
	_confirm.dialog_text = "Vols esborrar %s?" % String(SLOT_TITLES.get(slot_id, slot_id))
	_confirm.popup_centered()


func _on_confirmed() -> void:
	var action := _pending_action
	var slot_id := _pending_slot
	_pending_action = ""
	_pending_slot = &""
	if action == "save":
		_save_slot(slot_id)
	elif action == "delete":
		SaveGame.delete_slot(slot_id)
		_hint.text = "Partida esborrada."
		_refresh()


func _load_slot(slot_id: StringName) -> void:
	if SaveGame.load_slot(slot_id):
		_play_ui(&"load")
		visible = false
	else:
		_hint.text = "No s'ha pogut carregar aquesta partida."
		_play_ui(&"error")


func _save_slot(slot_id: StringName) -> void:
	if SaveGame.save_to_slot(slot_id):
		_hint.text = "Partida desada."
		_play_ui(&"confirm")
		_refresh()
	else:
		_hint.text = "No s'ha pogut desar la partida."
		_play_ui(&"error")


func _play_ui(kind: StringName) -> void:
	if not is_inside_tree():
		return
	var audio := get_node_or_null("/root/AudioDirector")
	if audio != null:
		audio.call("play_ui", kind)


func _on_save_failed(message: String) -> void:
	if visible:
		_hint.text = message


func _format_date(unix_time: int) -> String:
	if unix_time <= 0:
		return ""
	var d := Time.get_datetime_dict_from_unix_time(unix_time)
	return "%04d-%02d-%02d %02d:%02d" % [
		int(d.get("year", 0)), int(d.get("month", 0)), int(d.get("day", 0)),
		int(d.get("hour", 0)), int(d.get("minute", 0)),
	]


func _gold_line() -> ColorRect:
	var line := ColorRect.new()
	line.color = GOLD_DIM
	line.custom_minimum_size = Vector2(0, 2)
	return line
