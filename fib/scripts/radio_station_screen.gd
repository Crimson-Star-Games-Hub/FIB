class_name RadioStationScreen
extends Control
## Pantalla per triar quines cançons d'una emissora de ràdio poden sonar.
##
## És reutilitzable per a futures emissores: `open(station_id)` llegeix el nom,
## les cançons i la tria directament de l'autoload `Radio` (`scripts/radio.gd`).
## Cada fila és un `CheckButton`; els botons TOTES i CAP activen o desactiven
## tota la llista de cop. Es tanca amb Esc o amb TORNAR i emet `closed`.

signal closed

const PANEL_WIDTH := 560
const LIST_HEIGHT := 300

## Ràdio a qui es demanen les dades. Buit = autoload `/root/Radio`.
## Els tests hi poden injectar una instància pròpia.
var radio: Node = null

var _station: StringName = &""
var _title: Label
var _subtitle: Label
var _count: Label
var _list: VBoxContainer
var _all_btn: Button
var _none_btn: Button
var _back_btn: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_ui()


## Obre la pantalla per a una emissora (per defecte, la que sona ara).
func open(station_id: StringName = &"") -> void:
	if _title == null:
		_build_ui()
	var radio_node := _radio()
	_station = station_id
	if _station.is_empty() and radio_node != null:
		_station = StringName(radio_node.get("current_station"))
	_refresh()
	visible = true
	if _back_btn != null:
		_back_btn.grab_focus()


## Tanca la pantalla i avisa el pare (OptionsMenu).
func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()


# --- Interfície --------------------------------------------------------------

func _build_ui() -> void:
	if _list != null:
		return
	var bg := ColorRect.new()
	bg.name = "Backdrop"
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.0, 0.0, 0.0, 0.72)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(PANEL_WIDTH, 0)
	panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)

	_title = MenuStyle.label("SENYAL EXTRANYA", 26, MenuStyle.GOLD)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_title)

	_subtitle = MenuStyle.label(
		"Tria quines cançons poden sonar en aquesta emissora.", 15, MenuStyle.TEXT
	)
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_subtitle)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, LIST_HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 2)
	scroll.add_child(_list)

	_count = MenuStyle.label("", 14, MenuStyle.GOLD_DIM)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_count)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 10)
	vbox.add_child(buttons)

	_all_btn = Button.new()
	_all_btn.name = "Totes"
	_all_btn.text = "TOTES"
	MenuStyle.style_button(_all_btn, 15, true)
	_all_btn.pressed.connect(_on_all_pressed)
	buttons.add_child(_all_btn)

	_none_btn = Button.new()
	_none_btn.name = "Cap"
	_none_btn.text = "CAP"
	MenuStyle.style_button(_none_btn, 15, true)
	_none_btn.pressed.connect(_on_none_pressed)
	buttons.add_child(_none_btn)

	_back_btn = Button.new()
	_back_btn.name = "Tornar"
	_back_btn.text = "TORNAR"
	MenuStyle.style_button(_back_btn, 17)
	_back_btn.pressed.connect(close)
	buttons.add_child(_back_btn)


func _refresh() -> void:
	var radio_node := _radio()
	if radio_node == null:
		_title.text = "RÀDIO NO DISPONIBLE"
		_clear_list()
		_count.text = ""
		return
	var station := _station
	_title.text = String(radio_node.call("station_name", station)).to_upper()
	_clear_list()
	var songs: Array = radio_node.call("station_songs", station)
	for path in songs:
		var song := String(path)
		var check := CheckButton.new()
		check.text = String(radio_node.call("song_title", song))
		check.add_theme_color_override("font_color", MenuStyle.TEXT)
		check.add_theme_font_size_override("font_size", 15)
		# Marca l'estat ABANS de connectar el senyal perquè la reconstrucció
		# de la llista no desi canvis involuntaris.
		check.button_pressed = bool(radio_node.call("is_song_enabled", song, station))
		check.toggled.connect(func(on: bool) -> void:
			radio_node.call("set_song_enabled", song, on, station)
			_refresh_count()
		)
		_list.add_child(check)
	_all_btn.disabled = songs.is_empty()
	_none_btn.disabled = songs.is_empty()
	_refresh_count()


func _refresh_count() -> void:
	var radio_node := _radio()
	if radio_node == null:
		return
	var total: int = (radio_node.call("station_songs", _station) as Array).size()
	var enabled: int = (radio_node.call("enabled_songs", _station) as Array).size()
	_count.text = "%d de %d cançons activades" % [enabled, total]


func _clear_list() -> void:
	if _list == null:
		return
	# Alliberem immediatament: la pantalla es reconstrueix dins del mateix
	# fotograma i `queue_free` deixaria nodes orfes si el joc es tanca abans.
	for child in _list.get_children():
		_list.remove_child(child)
		child.free()


func _on_all_pressed() -> void:
	var radio_node := _radio()
	if radio_node == null:
		return
	radio_node.call("set_all_songs_enabled", true, _station)
	_refresh()


func _on_none_pressed() -> void:
	var radio_node := _radio()
	if radio_node == null:
		return
	radio_node.call("set_all_songs_enabled", false, _station)
	_refresh()


func _radio() -> Node:
	if radio != null:
		return radio
	return get_node_or_null("/root/Radio")
