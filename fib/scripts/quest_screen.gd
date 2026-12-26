class_name QuestScreen
extends Control
## Diari de missions (modal art decó negre i daurat).
##
## Mostra les missions actives amb els objectius i el progrés de cadascun, i
## les missions completades o fallides. Es commuta amb la tecla J (la gestiona
## el HUD). Tancar amb J o Esc.

signal closed

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const INK := Color(0.04, 0.04, 0.05)
const PANEL_BG := Color(0.06, 0.055, 0.05, 0.96)
const TEXT_SOFT := Color(0.9, 0.85, 0.75)
const DONE := Color(0.40, 0.75, 0.50)
const FAILED := Color(0.85, 0.40, 0.35)

var _content: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()
	var qm := _quest_manager()
	if qm != null:
		qm.quest_log_changed.connect(_on_log_changed)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_J or event.keycode == KEY_ESCAPE:
			_close()
			get_viewport().set_input_as_handled()


func open() -> void:
	visible = true
	_refresh()
	get_viewport().gui_release_focus()


func _close() -> void:
	visible = false
	closed.emit()


func _on_log_changed() -> void:
	if visible:
		_refresh()


# --- Construcció de la interfície -------------------------------------------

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
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(720, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL_BG
	style.border_color = GOLD
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	panel.add_child(root)

	# Capçalera: títol + indicador de tancament.
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := _make_label("MISSIONS", 26, GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close_hint := _make_label("[J] tancar", 13, GOLD_DIM)
	header.add_child(close_hint)

	root.add_child(_separator())

	# Contingut desplaçable.
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(672, 360)
	root.add_child(scroll)

	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 4)
	scroll.add_child(_content)

	root.add_child(_spacer(4))
	root.add_child(_make_label("[Esc] sortir", 13, GOLD_DIM))


# --- Actualització -----------------------------------------------------------

func _refresh() -> void:
	for child in _content.get_children():
		child.queue_free()
	var qm := _quest_manager()
	if qm == null:
		return
	var active: Array = qm.get_active_quests()
	var completed: Array = qm.get_completed_quests()
	var failed: Array = qm.get_failed_quests()
	var available: Array = []
	for qid in qm.get_quests():
		if qm.is_quest_available_in_log(qid):
			available.append(qid)

	if active.is_empty() and completed.is_empty() and failed.is_empty() and available.is_empty():
		_content.add_child(_make_label("No tens cap missió.", 16, GOLD_DIM))
		return

	if not active.is_empty():
		_content.add_child(_make_label("ACTIVES", 18, GOLD))
		for qid in active:
			_add_quest_block(qid, false, true)

	if not available.is_empty():
		_content.add_child(_spacer(8))
		_content.add_child(_make_label("DISPONIBLES", 18, GOLD_DIM))
		for qid in available:
			_add_quest_block(qid, false, false)

	if not completed.is_empty():
		_content.add_child(_spacer(8))
		_content.add_child(_make_label("COMPLETADES", 18, DONE))
		for qid in completed:
			_add_quest_block(qid, true, false)

	if not failed.is_empty():
		_content.add_child(_spacer(8))
		_content.add_child(_make_label("FALLIDES", 18, FAILED))
		for qid in failed:
			_add_quest_block(qid, true, false)


func _add_quest_block(quest_id: StringName, finished: bool, is_active_block: bool = false) -> void:
	var qm := _quest_manager()
	if qm == null:
		return
	var title_color := GOLD if not finished else DONE
	var name_label := _make_label(qm.quest_name(quest_id), 20, title_color)
	_content.add_child(name_label)

	if is_active_block:
		_content.add_child(_make_label("[SEGUINT]", 13, GOLD_DIM))
	elif qm.is_quest_available_in_log(quest_id):
		_content.add_child(_make_activate_button(quest_id))

	var desc: String = qm.quest_description(quest_id)
	if desc != "":
		var desc_label := _make_label(desc, 15, TEXT_SOFT)
		desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_content.add_child(desc_label)

	if qm.has_pending_reward(quest_id):
		var giver: String = qm.reward_giver_name(quest_id)
		var pending_text := "Recompensa pendent"
		if not giver.is_empty():
			pending_text += ": torna a parlar amb %s" % giver
		_content.add_child(_make_label(pending_text, 15, GOLD))

	if not finished:
		var days_left := int(qm.deadline_remaining_days(quest_id))
		if days_left >= 0:
			var days_text := "El poble aguanta: queden %d dies" % days_left
			if days_left == 1:
				days_text = "El poble aguanta: queda 1 dia"
			elif days_left == 0:
				days_text = "El poble no esperarà més: queda menys d'un dia"
			var days_color := Color(0.92, 0.58, 0.32) if days_left <= 1 else GOLD_DIM
			_content.add_child(_make_label(days_text, 14, days_color))
		else:
			# La pista contextual només és útil quan el termini encara no té
			# dies comptables (p. ex. pendent del flag d'inici). Si ja hi ha
			# dies restants, la línia anterior ja ho diu i no es duplica.
			var hint: String = String(qm.call("deadline_hint", quest_id))
			if not hint.is_empty():
				_content.add_child(_make_label(hint, 14, GOLD_DIM))
		for obj in qm.get_objectives(quest_id):
			var oid := String(obj.get("id", ""))
			if not qm.objective_visible(quest_id, oid):
				continue
			var req: int = qm.objective_required(quest_id, oid)
			var prog: int = qm.objective_progress(quest_id, oid)
			var done: bool = prog >= req
			var text := "  %s %s" % ["[✓]" if done else "[ ]", String(obj.get("description", ""))]
			if qm.objective_optional(quest_id, oid):
				text += "  [OPCIONAL]"
			if req > 1:
				text += "  (%d/%d)" % [prog, req]
			_content.add_child(_make_label(text, 15, DONE if done else TEXT_SOFT))

	_content.add_child(_spacer(6))


func _make_activate_button(quest_id: StringName) -> Button:
	var btn := Button.new()
	btn.text = "SEGUIR MISSIÓ"
	MenuStyle.style_button(btn, 14)
	btn.pressed.connect(func():
		var qm := _quest_manager()
		if qm != null:
			qm.start_quest(quest_id)
		_refresh()
	)
	return btn


# --- Utilitats ----------------------------------------------------------------

func _quest_manager() -> Node:
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("QuestManager")


func _make_label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", 3)
	return l


func _separator() -> Control:
	var sep := HSeparator.new()
	sep.modulate = GOLD_DIM
	return sep


func _spacer(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c
