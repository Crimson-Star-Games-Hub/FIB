class_name FeedbackScreen
extends Control
## Pantalla de feedback dins del joc ([F8]/[F9], acció `toggle_feedback` del HUD).
##
## Permet deixar una nota sense interrompre la partida: s'envia per HTTP al
## hub local (`tools/dialogue_editor.py`, pestanya Feedback) i, si el hub no
## és obert, s'afegeix a `tools/hub_feedback_inbox.jsonl`, que el hub fusiona
## en consultant la pestanya. Cada nota porta context automàtic (escena,
## posició del jugador i hora) perquè l'agent que la reculli sàpigui on era.

signal closed

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const TEXT_SOFT := Color(0.92, 0.88, 0.78)
const PANEL_SIZE := Vector2(760, 500)
const HUB_URL := "http://127.0.0.1:8765/api/feedback"
const INBOX_PATH := "res://tools/hub_feedback_inbox.jsonl"
const KINDS := ["bug", "poliment", "idea", "text/lore", "altre"]
const KIND_LABELS := ["Bug (error)", "Poliment", "Idea", "Text / lore", "Altre"]

var _kind: OptionButton
var _text: TextEdit
var _context_label: Label
var _status: Label
var _http: HTTPRequest
var _pending_entry: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_http = HTTPRequest.new()
	_http.timeout = 3.0
	_http.request_completed.connect(_on_http_completed)
	add_child(_http)
	_build_ui()


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.01, 0.01, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = PANEL_SIZE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.06, 0.04, 0.98)
	style.border_color = GOLD_DIM
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)
	var title := Label.new()
	title.text = "FEEDBACK  ·  [F8]/[F9]"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", GOLD)
	vbox.add_child(title)
	var sub := Label.new()
	sub.text = "Escriu què has vist (error, idea, poliment…). Va al hub local; si no és obert, queda a la safata i es fusiona quan l'obris. Esc o [F8]/[F9] per tancar sense perdre el text."
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_color_override("font_color", Color(0.72, 0.66, 0.52))
	vbox.add_child(sub)
	_kind = OptionButton.new()
	for i in KINDS.size():
		_kind.add_item(KIND_LABELS[i], i)
	vbox.add_child(_kind)
	_text = TextEdit.new()
	_text.placeholder_text = "Aquí el teu feedback…"
	_text.custom_minimum_size = Vector2(0, 170)
	_text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	vbox.add_child(_text)
	_context_label = Label.new()
	_context_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_context_label.add_theme_font_size_override("font_size", 13)
	_context_label.add_theme_color_override("font_color", Color(0.62, 0.57, 0.45))
	vbox.add_child(_context_label)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.add_theme_color_override("font_color", GOLD)
	vbox.add_child(_status)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	vbox.add_child(row)
	var send := Button.new()
	send.text = "Envia al hub"
	send.pressed.connect(_on_send_pressed)
	row.add_child(send)
	var inbox := Button.new()
	inbox.text = "Desa a la safata"
	inbox.tooltip_text = "Desa sense hub obert (tools/hub_feedback_inbox.jsonl)"
	inbox.pressed.connect(_on_inbox_pressed)
	row.add_child(inbox)
	var close_btn := Button.new()
	close_btn.text = "Tanca"
	close_btn.pressed.connect(_close)
	row.add_child(close_btn)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo \
			and (event as InputEventKey).keycode == KEY_ESCAPE:
		_close()
		get_viewport().set_input_as_handled()


func open() -> void:
	# Sense _ready (la UI encara no existeix) no hi ha res a obrir: sense la
	# guarda, tocar _context_label/_text nul faria saltar un error de script
	# just després que el HUD hagi apilat el modal, i el joc quedaria encallat.
	if _text == null:
		return
	visible = true
	_context_label.text = "Context automàtic: " + str(context_summary(context_now()))
	_status.text = ""
	if get_viewport() != null:
		get_viewport().gui_release_focus()
	_text.grab_focus()


func _close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


## Entrada llesta per al hub/safata. Pura i provable sense UI ni xarxa.
static func build_entry(text: String, kind: String, context: Dictionary) -> Dictionary:
	return {
		"id": "%d-%06d" % [Time.get_unix_time_from_system(), randi() % 999999],
		"created": Time.get_datetime_string_from_system(false, true),
		"author": "in-game [F8]/[F9]",
		"kind": kind if KINDS.has(kind) else "altre",
		"text": text.strip_edges(),
		"context": context,
		"status": "nou",
	}


## Context del moment: escena actual i posició del jugador, si es troba.
func context_now() -> Dictionary:
	var ctx: Dictionary = {"hora": Time.get_datetime_string_from_system(false, true)}
	# Fora de l'arbre (pantalla encara no creada) no hi ha escena ni jugador:
	# sense la guarda, get_tree() nul faria saltar un error en construir l'entrada.
	if not is_inside_tree():
		return ctx
	var tree := get_tree()
	var scene := tree.current_scene
	if scene != null:
		ctx["escena"] = scene.name
	var player := tree.get_first_node_in_group("player")
	if player == null and scene != null:
		player = scene.find_child("Player", true, false)
	if player != null and player is Node3D:
		var p := (player as Node3D).global_position
		ctx["posicio"] = "%.1f, %.1f, %.1f" % [p.x, p.y, p.z]
	return ctx


static func context_summary(context: Dictionary) -> String:
	var parts: Array[String] = []
	for key in ["escena", "posicio", "hora"]:
		if context.has(key):
			parts.append("%s: %s" % [key, context[key]])
	return " · ".join(parts)


## Afegeix l'entrada com una línia JSON a la safata (la fusiona el hub).
static func append_inbox(entry: Dictionary, path := INBOX_PATH) -> bool:
	var mode := FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE
	var f := FileAccess.open(path, mode)
	if f == null:
		return false
	f.seek_end()
	f.store_line(JSON.stringify(entry))
	f.close()
	return true


func _current_entry() -> Dictionary:
	var kind := String(KINDS[_kind.selected]) if _kind != null else "altre"
	var text := _text.text if _text != null else ""
	return build_entry(text, kind, context_now())


func _on_send_pressed() -> void:
	if _text == null or _text.text.strip_edges() == "":
		if _status != null:
			_status.text = "Escriu primer el feedback."
		return
	if _http == null:
		_pending_entry = _current_entry()
		_save_to_inbox("Hub no accessible: desat a la safata (s'hi fusionarà en obrir-lo).")
		return
	_pending_entry = _current_entry()
	var headers := PackedStringArray(["Content-Type: application/json"])
	var err := _http.request(HUB_URL, headers, HTTPClient.METHOD_POST,
		JSON.stringify(_pending_entry))
	if err == ERR_BUSY:
		# Ja hi ha un enviament en curs: no desar a la safata una segona
		# vegada (duplicaria la nota i buidaria l'entrada pendent).
		_status.text = "Ja s'està enviant…"
	elif err != OK:
		_save_to_inbox("Hub no accessible: desat a la safata (s'hi fusionarà en obrir-lo).")
	else:
		_status.text = "Enviant al hub…"


func _on_inbox_pressed() -> void:
	if _text == null or _text.text.strip_edges() == "":
		if _status != null:
			_status.text = "Escriu primer el feedback."
		return
	_pending_entry = _current_entry()
	_save_to_inbox("Desat a la safata del hub.")


func _on_http_completed(result: int, code: int, _headers: PackedStringArray,
		_body: PackedByteArray) -> void:
	if result == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300:
		_status.text = "Enviat al hub. Ho veuràs a la pestanya Feedback."
		_text.text = ""
		_pending_entry = {}
	else:
		_save_to_inbox("Hub no respost (%d): desat a la safata." % code)


func _save_to_inbox(message: String) -> void:
	# Sense entrada pendent (p. ex. si la resposta del hub arriba després
	# d'haver desat ja a la safata) no s'escriu res: una línia «{}» a la
	# safata es fusionaria al hub com una nota buida.
	if _pending_entry.is_empty():
		if _status != null:
			_status.text = "No s'ha pogut desar ni enviar. Deixa el hub obert i torna-ho a provar."
		return
	if append_inbox(_pending_entry):
		_status.text = message
		_text.text = ""
		_pending_entry = {}
	else:
		_status.text = "No s'ha pogut desar ni enviar. Deixa el hub obert i torna-ho a provar."
