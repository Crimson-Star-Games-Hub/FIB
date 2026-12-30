extends PanelContainer
## Targeta d'una peça a la quadrícula del catàleg: miniatura, nom i quantes n'hi
## ha al magatzem. `BuildScreen` en reaprofita unes quantes; es fa servir amb
## `preload`.

signal picked(id: StringName)
## Doble clic: col·locar-la.
signal activated(id: StringName)

const Thumbnails := preload("res://scripts/building/build_thumbnails.gd")

const SIZE := Vector2(144, 182)
const PICTURE_HEIGHT := 126.0
const BLOCKED_ALPHA := 0.55

static var _styles: Dictionary = {}

var id: StringName = &""
var _selected := false
var _hovered := false
var _picture: TextureRect
var _pending: Label
var _name: Label
var _badge: Label
var _cross: Label


func _init() -> void:
	custom_minimum_size = SIZE
	size = SIZE
	mouse_filter = Control.MOUSE_FILTER_PASS
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(_set_hovered.bind(true))
	mouse_exited.connect(_set_hovered.bind(false))
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 2)
	add_child(column)
	_picture = TextureRect.new()
	_picture.custom_minimum_size.y = PICTURE_HEIGHT
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_picture)
	_pending = _corner_label("◇", 30, HORIZONTAL_ALIGNMENT_CENTER)
	_pending.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_badge = _corner_label("", 15, HORIZONTAL_ALIGNMENT_RIGHT)
	_badge.add_theme_color_override("font_color", MenuStyle.GOLD)
	_cross = _corner_label("✗", 20, HORIZONTAL_ALIGNMENT_LEFT)
	_cross.add_theme_color_override("font_color", BuildScreen.BAD)
	_name = MenuStyle.label("", 13, MenuStyle.TEXT)
	_name.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name.max_lines_visible = 2
	_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_name.add_theme_constant_override("line_spacing", -2)
	column.add_child(_name)
	_restyle()


func _corner_label(text: String, font_size: int, align: HorizontalAlignment) -> Label:
	var label := MenuStyle.label(text, font_size, MenuStyle.TEXT_MUTED)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = align
	_picture.add_child(label)
	return label


func show_piece(piece: StringName, stored: int, selected: bool) -> void:
	if piece != id:
		id = piece
		_name.text = BuildCatalog.entry(id).get("name", "")
		refresh_picture()
	_badge.text = "×%d" % stored if stored > 0 else ""
	if selected != _selected:
		_selected = selected
		_restyle()


func refresh_picture() -> void:
	_picture.texture = Thumbnails.cached(id)
	_pending.visible = _picture.texture == null


## No es pot construir ara: apagada i amb una creu. Es pot triar per saber-ne
## el perquè.
func set_blocked(on: bool) -> void:
	_cross.visible = on
	_picture.self_modulate.a = BLOCKED_ALPHA if on else 1.0


func _set_hovered(on: bool) -> void:
	_hovered = on
	_restyle()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if event.double_click:
			activated.emit(id)
		else:
			picked.emit(id)


func _restyle() -> void:
	add_theme_stylebox_override("panel", _style(_selected, _hovered))


static func _style(selected: bool, hovered: bool) -> StyleBoxFlat:
	var key := int(selected) * 2 + int(hovered)
	if not _styles.has(key):
		var style := MenuStyle.button_highlight() if selected or hovered else MenuStyle.button_normal()
		if selected:
			style.bg_color = Color(0.24, 0.19, 0.10, 1.0)
			style.border_color = Color(1.0, 0.90, 0.62)
		style.set_border_width_all(3 if selected else 1)
		style.set_content_margin_all(5)
		_styles[key] = style
	return _styles[key]
