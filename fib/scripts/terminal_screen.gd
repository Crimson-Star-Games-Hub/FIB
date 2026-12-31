class_name TerminalScreen
extends Control
## Pantalla retro dels ordinadors: un tub de fòsfor amb un menú d'opcions que
## es poden clicar, carpetes i textos llargs per llegir.
##
## El text es dibuixa en un `SubViewport` de pocs píxels, amb la font pròpia
## (`tools/make_terminal_assets.gd`), i `terminal_crt.gdshader` l'amplia. Què hi
## surt i què passa en triar-ho ho decideix `ComputerTerminal`.
##
## Ratolí, o ↑↓ per moure's, Intro o [E] per obrir, 1-9 per anar directe i Esc
## per tornar enrere (a l'inici, tanca).

signal closed

const FONT := preload("res://assets/ui/terminal/terminal_font.fnt")
const CRT_SHADER := preload("res://shaders/terminal_crt.gdshader")
const AmbienceSoundLibraryScript := preload("res://scripts/ambience_sound_library.gd")

const FONT_SIZE := 12
## Píxels del text i quant s'amplien.
const GRID := Vector2i(400, 264)
const PIXEL := 3
const PADDING := Vector2i(18, 13)
## Tons del text: el color el posa el fòsfor.
const BRIGHT := Color(0.92, 0.92, 0.92)
const DIM := Color(0.64, 0.64, 0.64)

const POWER_TIME := 0.28
const BOOT_LINE_TIME := 0.16
const BOOT_LINES := ["Comprovant memòria... OK", "Llegint disc... OK"]
const LETTERS_PER_SECOND := 170.0
const BLINK_TIME := 0.5
## Alçada d'una línia de text: amb el marge i `TEXT_GAP`, hi caben línies senceres.
const LINE_SPACING := 2
const SCROLL_STEP := (FONT_SIZE + LINE_SPACING) * 2
const TEXT_GAP := 6
const HUM_DB := -30.0

enum Mode { BOOT, MENU, TEXT }

var _terminal: ComputerTerminal
var _mode := Mode.BOOT
## Carpetes obertes, de l'arrel a l'actual: {"label", "options", "selected"}.
var _path: Array[Dictionary] = []
## Opcions visibles del menú actual, en el mateix ordre que els botons.
var _options: Array = []
var _selected := 0
var _time := 0.0
var _letters := 0.0

var _crt: SubViewportContainer
var _viewport: SubViewport
var _material: ShaderMaterial
var _led: Panel
var _header: Label
var _list_scroll: ScrollContainer
var _list: VBoxContainer
var _text_scroll: ScrollContainer
var _text: Label
var _gap: Control
var _back: Button
var _footer: Label
var _cursor: Label
var _hum: AudioStreamPlayer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_case()
	_build_content()
	_hum = AudioStreamPlayer.new()
	_hum.bus = &"UI"
	_hum.volume_db = HUM_DB
	add_child(_hum)
	visibility_changed.connect(_on_visibility_changed)


func set_terminal(terminal: ComputerTerminal) -> void:
	_terminal = terminal


func open() -> void:
	_path = [{"label": _terminal.title(), "options": _terminal.options(), "selected": 0}]
	_material.set_shader_parameter("motion", 0.0 if _reduced_motion() else 1.0)
	_refresh_color()
	visible = true
	_sound(&"terminal_on")
	if _reduced_motion():
		_show_menu()
	else:
		_start_boot()


func close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _on_visibility_changed() -> void:
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if visible \
		else SubViewport.UPDATE_DISABLED
	if visible:
		if _hum.stream == null:
			_hum.stream = AmbienceSoundLibraryScript.loop_stream(AmbienceSoundLibraryScript.POS_HUM_LOOP)
		_hum.play()
	else:
		_hum.stop()


func _reduced_motion() -> bool:
	return bool(GameSettings.access[&"reduced_motion"])


# --- Estats de la pantalla -----------------------------------------------------

func _start_boot() -> void:
	_mode = Mode.BOOT
	_time = 0.0
	_letters = 0.0
	_header.text = ""
	_footer.text = ""
	_text.text = "\n".join(PackedStringArray(BOOT_LINES))
	_text.visible_characters = 0
	_text_scroll.visible = true
	_list_scroll.visible = false
	_back.visible = false
	_gap.visible = false
	_material.set_shader_parameter("power", 0.0)


func _show_menu() -> void:
	_mode = Mode.MENU
	_material.set_shader_parameter("power", 1.0)
	_refresh_color()
	_text_scroll.visible = false
	_list_scroll.visible = true
	_back.visible = false
	_gap.visible = false
	_header.text = _breadcrumb()
	var folder: Dictionary = _path.back()
	_options = _terminal.visible_options(folder["options"])
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for i in _options.size():
		_list.add_child(_row(_option_label(i), i))
	_list.add_child(_row("  %s" % ("Sortir" if _path.size() == 1 else "← Tornar"), _options.size()))
	_footer.text = "↑↓ triar   Intro obrir   Esc %s" % ("sortir" if _path.size() == 1 else "tornar")
	_list_scroll.scroll_vertical = 0
	_select(clampi(int(folder["selected"]), 0, _options.size()))


func _show_text(label: String, text: String) -> void:
	_mode = Mode.TEXT
	_refresh_color()
	_list_scroll.visible = false
	_text_scroll.visible = true
	_text_scroll.scroll_vertical = 0
	_back.visible = true
	_gap.visible = true
	_header.text = _breadcrumb(label)
	_text.text = text
	_letters = 0.0
	_text.visible_characters = -1 if _reduced_motion() else 0


## Ruta de carpetes. Si no hi cap, en treu el començament.
func _breadcrumb(last := "") -> String:
	var parts := PackedStringArray()
	for folder in _path:
		parts.append(String(folder["label"]).to_upper())
	if last != "":
		parts.append(last.to_upper())
	var columns := (GRID.x - PADDING.x * 2) / 6
	while parts.size() > 1 and " ► ".join(parts).length() > columns:
		parts.remove_at(0)
	return " ► ".join(parts)


func _option_label(index: int) -> String:
	var option: Dictionary = _options[index]
	var number := "%d " % (index + 1) if index < 9 else "  "
	var text := number + String(option.get("label", ""))
	if option.has("options"):
		text += " [%d]" % _terminal.visible_options(option["options"]).size()
	return text


func _refresh_color() -> void:
	_material.set_shader_parameter("phosphor", _terminal.phosphor())


# --- Accions -------------------------------------------------------------------

func _select(index: int) -> void:
	_selected = index
	_path.back()["selected"] = index
	for i in _list.get_child_count():
		var row := _list.get_child(i) as Button
		var active := i == index
		row.add_theme_stylebox_override("normal", _row_box(active))
		row.add_theme_color_override("font_color", Color.BLACK if active else BRIGHT)
	if index < _list.get_child_count():
		_list_scroll.ensure_control_visible.call_deferred(_list.get_child(index))


func _activate(index: int) -> void:
	if index >= _options.size():
		_go_back()
		return
	_path.back()["selected"] = index
	var option: Dictionary = _options[index]
	if option.has("options"):
		_sound(&"terminal_key")
		_path.append({"label": option.get("label", ""), "options": option["options"], "selected": 0})
		_show_menu()
		return
	var result := _terminal.choose(option)
	if not bool(result["ok"]):
		_sound(&"terminal_error")
	else:
		_sound(&"terminal_ok" if option.has("action") else &"terminal_key")
	_show_text(String(option.get("label", "")), String(result["text"]))


func _go_back() -> void:
	_sound(&"terminal_key")
	if _mode == Mode.TEXT:
		_show_menu()
	elif _path.size() > 1:
		_path.pop_back()
		_show_menu()
	else:
		close()


## Acaba d'escriure el text de cop. Retorna cert si encara s'escrivia.
func _finish_typing() -> bool:
	if _text.visible_characters < 0:
		return false
	_text.visible_characters = -1
	return true


func _accept() -> void:
	match _mode:
		Mode.BOOT:
			_show_menu()
		Mode.MENU:
			_activate(_selected)
		Mode.TEXT:
			if not _finish_typing():
				_go_back()


func _move(step: int) -> void:
	match _mode:
		Mode.MENU:
			_sound(&"terminal_key", -6.0)
			_select(wrapi(_selected + step, 0, _list.get_child_count()))
		Mode.TEXT:
			_finish_typing()
			_text_scroll.scroll_vertical += step * SCROLL_STEP


func _unhandled_input(event: InputEvent) -> void:
	if not visible or event is InputEventMouse:
		return
	var handled := true
	if event.is_action_pressed("ui_cancel"):
		_go_back()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
		_accept()
	elif event.is_action_pressed("ui_up", true):
		_move(-1)
	elif event.is_action_pressed("ui_down", true):
		_move(1)
	elif event is InputEventKey and event.pressed and not event.echo \
			and event.keycode >= KEY_1 and event.keycode <= KEY_9 \
			and _mode == Mode.MENU and event.keycode - KEY_1 < _options.size():
		_activate(event.keycode - KEY_1)
	else:
		handled = false
	if handled:
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible:
		return
	# L'ordinador ha desaparegut (canvi d'escena, càrrega de partida).
	if not is_instance_valid(_terminal):
		close()
		return
	_time += delta
	_cursor.visible = _reduced_motion() or fmod(_time, BLINK_TIME * 2.0) < BLINK_TIME
	if _mode == Mode.BOOT:
		_material.set_shader_parameter("power", clampf(_time / POWER_TIME, 0.0, 1.0))
		if _time > POWER_TIME + BOOT_LINE_TIME * (BOOT_LINES.size() + 1):
			_show_menu()
			return
		if _time < POWER_TIME:
			return
	if _mode == Mode.TEXT:
		var bar := _text_scroll.get_v_scroll_bar()
		_footer.text = "↑↓ moure el text   Esc tornar" if bar.max_value > bar.page else "Esc tornar"
	if _text.visible_characters >= 0:
		_letters += delta * LETTERS_PER_SECOND
		_text.visible_characters = int(_letters)
		if _text.visible_characters >= _text.get_total_character_count():
			_text.visible_characters = -1


func _sound(kind: StringName, volume_offset_db := 0.0) -> void:
	AudioDirector.play_ui(kind, volume_offset_db)


# --- Construcció ---------------------------------------------------------------

## Moble del monitor: carcassa fosca, marc interior i pilot.
func _build_case() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var shell := PanelContainer.new()
	shell.add_theme_stylebox_override("panel", _case_box())
	center.add_child(shell)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	shell.add_child(column)
	var recess := PanelContainer.new()
	recess.add_theme_stylebox_override("panel", _recess_box())
	column.add_child(recess)

	_crt = SubViewportContainer.new()
	_crt.stretch = true
	_crt.stretch_shrink = PIXEL
	_crt.custom_minimum_size = Vector2(GRID * PIXEL)
	_crt.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_material = ShaderMaterial.new()
	_material.shader = CRT_SHADER
	_material.set_shader_parameter("grid", Vector2(GRID))
	_material.set_shader_parameter("noise_tex", _noise())
	_crt.material = _material
	recess.add_child(_crt)
	_viewport = SubViewport.new()
	_viewport.size = GRID
	_viewport.disable_3d = true
	_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_crt.add_child(_viewport)

	_led = Panel.new()
	_led.custom_minimum_size = Vector2(26, 8)
	_led.size_flags_horizontal = Control.SIZE_SHRINK_END
	var glow := StyleBoxFlat.new()
	glow.bg_color = Color(1.0, 0.35, 0.2)
	glow.set_corner_radius_all(3)
	glow.shadow_color = Color(1.0, 0.3, 0.15, 0.35)
	glow.shadow_size = 8
	_led.add_theme_stylebox_override("panel", glow)
	column.add_child(_led)


func _case_box() -> StyleBoxFlat:
	var box := MenuStyle.box(Color(0.105, 0.1, 0.09), Color(0.2, 0.185, 0.155), 3, 0, Vector2(44, 34))
	box.set_corner_radius_all(26)
	box.content_margin_bottom = 20
	box.shadow_color = Color(0, 0, 0, 0.6)
	box.shadow_size = 30
	return box


func _recess_box() -> StyleBoxFlat:
	var box := MenuStyle.box(Color(0.015, 0.015, 0.014), Color(0.05, 0.047, 0.042), 10, 0, Vector2(18, 18))
	box.set_corner_radius_all(34)
	return box


func _noise() -> NoiseTexture2D:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.45
	var texture := NoiseTexture2D.new()
	texture.width = 128
	texture.height = 128
	texture.seamless = true
	texture.noise = noise
	return texture


func _build_content() -> void:
	var background := ColorRect.new()
	background.color = Color.BLACK
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_viewport.add_child(background)
	var margin := MarginContainer.new()
	margin.theme = _theme()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, PADDING.x)
	for side in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, PADDING.y)
	_viewport.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	margin.add_child(column)

	_header = _label(BRIGHT)
	_header.clip_text = true
	column.add_child(_header)
	column.add_child(_rule())
	_list_scroll = _scroll(column)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 0)
	_list_scroll.add_child(_list)
	_text_scroll = _scroll(column)
	_text = _label(BRIGHT)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.add_theme_constant_override("line_spacing", LINE_SPACING)
	_text_scroll.add_child(_text)
	_gap = Control.new()
	_gap.custom_minimum_size.y = TEXT_GAP
	_back = _row("← Tornar", -1)
	column.add_child(_gap)
	column.add_child(_back)
	column.add_child(_rule())
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 0)
	column.add_child(bottom)
	_footer = _label(DIM)
	_footer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(_footer)
	_cursor = _label(BRIGHT)
	_cursor.text = "█"
	bottom.add_child(_cursor)


func _theme() -> Theme:
	var t := Theme.new()
	t.default_font = FONT
	t.default_font_size = FONT_SIZE
	t.set_constant("line_spacing", "Label", 0)
	var rail := StyleBoxFlat.new()
	rail.bg_color = Color(0.16, 0.16, 0.16)
	rail.content_margin_left = 2
	rail.content_margin_right = 2
	var grabber := StyleBoxFlat.new()
	grabber.bg_color = Color(0.7, 0.7, 0.7)
	t.set_stylebox("scroll", "VScrollBar", rail)
	for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
		t.set_stylebox(state, "VScrollBar", grabber)
	return t


func _label(color: Color) -> Label:
	var label := Label.new()
	label.add_theme_color_override("font_color", color)
	return label


func _rule() -> ColorRect:
	var rule := ColorRect.new()
	rule.color = DIM
	rule.custom_minimum_size = Vector2(0, 1)
	return rule


func _scroll(parent: Control) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(scroll)
	return scroll


func _row_box(active: bool) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = BRIGHT if active else Color.BLACK
	box.content_margin_left = 4
	box.content_margin_right = 4
	box.content_margin_top = 1
	box.content_margin_bottom = 1
	return box


## Fila clicable. `index` -1 és el botó de tornar dels textos.
func _row(text: String, index: int) -> Button:
	var row := Button.new()
	row.text = text
	row.alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.focus_mode = Control.FOCUS_NONE
	row.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_theme_stylebox_override("normal", _row_box(false))
	row.add_theme_color_override("font_color", BRIGHT)
	for state in ["hover", "pressed", "hover_pressed"]:
		row.add_theme_stylebox_override(state, _row_box(true))
		row.add_theme_color_override("font_%s_color" % state, Color.BLACK)
	if index < 0:
		row.pressed.connect(_go_back)
	else:
		row.mouse_entered.connect(_select.bind(index))
		row.pressed.connect(_activate.bind(index))
	return row
