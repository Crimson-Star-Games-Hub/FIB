class_name ChoicePanel
extends Control
## Panell de text amb respostes: títol, text, el que s'ha guanyat o perdut i botons que també es trien amb
## els números. El fan servir `TravelScreen` (esdeveniments del camí) i `RoadsideScreen` (a la carretera).

const PANEL_WIDTH := 860.0
const TEXT_SIZE := 21

## Què fa cada botó, en ordre.
var _actions: Array[Callable] = []
var _title: Label
var _text: Label
var _outcome: Label
var _choices: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_build()


func open(title: String, text: String, lines := PackedStringArray()) -> void:
	_title.text = title.to_upper()
	_text.text = text
	_outcome.text = "   ·   ".join(lines)
	_outcome.visible = not lines.is_empty()
	_actions.clear()
	for child in _choices.get_children():
		_choices.remove_child(child)
		child.queue_free()
	visible = true


func add_choice(label: String, action: Callable, enabled := true, passes: Variant = null) -> void:
	_actions.append(action)
	var button := DialogueScreen.choice_button(_actions.size(), label, passes if enabled else null)
	button.disabled = not enabled
	button.add_theme_color_override("font_disabled_color", MenuStyle.TEXT_MUTED)
	button.add_theme_stylebox_override("disabled", button.get_theme_stylebox("normal"))
	button.pressed.connect(action)
	_choices.add_child(button)


func has_choices() -> bool:
	return not _actions.is_empty()


func focus_first() -> void:
	for button: Button in _choices.get_children():
		if not button.disabled:
			button.grab_focus()
			return


## Tria amb els números del teclat.
func press_number(event: InputEventKey) -> void:
	var index: int = event.keycode - KEY_1
	if index >= 0 and index < _actions.size() and not (_choices.get_child(index) as Button).disabled:
		_actions[index].call()


func _build() -> void:
	var shade := ColorRect.new()
	shade.color = Color(MenuStyle.INK, 0.55)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = PANEL_WIDTH
	panel.add_theme_stylebox_override("panel", MenuStyle.panel_style())
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)
	_title = MenuStyle.label("", 28, MenuStyle.GOLD)
	column.add_child(_title)
	column.add_child(MenuStyle.separator())
	_text = MenuStyle.label("", TEXT_SIZE, MenuStyle.TEXT)
	_outcome = MenuStyle.label("", 18, MenuStyle.GOLD)
	for label: Label in [_text, _outcome]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = PANEL_WIDTH - 60.0
		column.add_child(label)
	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 8)
	column.add_child(_choices)
