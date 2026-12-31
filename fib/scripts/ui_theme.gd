class_name UiTheme
extends RefCounted
## Tema global de la interfície: el que porta tot control que no digui res més
## (diàlegs del sistema, llistes, lliscadors, camps, avisos en passar-hi per
## sobre...). Els colors i les caixes surten de `MenuStyle`.
##
## El projecte carrega `PATH`, que es genera amb `tools/build_ui_theme.gd`: cal
## tornar-lo a executar si canvia alguna cosa d'aquí o de `MenuStyle`.

const PATH := "res://assets/ui/fib_theme.tres"
const FONT_SIZE := 17

const GRABBER := preload("res://assets/ui/slider_grabber.svg")
const GRABBER_HOVER := preload("res://assets/ui/slider_grabber_hover.svg")
const SWITCH_ON := preload("res://assets/ui/switch_on.svg")
const SWITCH_OFF := preload("res://assets/ui/switch_off.svg")
const ARROW := preload("res://assets/ui/arrow_down.svg")


static func build() -> Theme:
	var t := Theme.new()
	t.default_font = MenuStyle.TEXT_FONT
	t.default_font_size = FONT_SIZE
	t.set_color("font_color", "Label", MenuStyle.TEXT)
	_buttons(t)
	_fields(t)
	_ranges(t)
	_windows(t)
	return t


static func _buttons(t: Theme) -> void:
	for type in ["Button", "OptionButton", "MenuButton"]:
		t.set_stylebox("normal", type, MenuStyle.button_normal())
		for state in ["hover", "pressed", "focus"]:
			t.set_stylebox(state, type, MenuStyle.button_highlight())
		t.set_stylebox("disabled", type, MenuStyle.button_disabled())
		_font_colors(t, type, MenuStyle.GOLD)
	t.set_icon("arrow", "OptionButton", ARROW)
	t.set_constant("arrow_margin", "OptionButton", 12)
	for type in ["CheckButton", "CheckBox"]:
		for state in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
			t.set_stylebox(state, type, _margin(6, 5))
		t.set_stylebox("focus", type,
			MenuStyle.box(Color.TRANSPARENT, MenuStyle.GOLD_DIM, 1, 5, Vector2(6, 5)))
		_font_colors(t, type, MenuStyle.TEXT)
	for suffix in ["", "_mirrored"]:
		t.set_icon("checked" + suffix, "CheckButton", SWITCH_ON)
		t.set_icon("checked_disabled" + suffix, "CheckButton", SWITCH_ON)
		t.set_icon("unchecked" + suffix, "CheckButton", SWITCH_OFF)
		t.set_icon("unchecked_disabled" + suffix, "CheckButton", SWITCH_OFF)


static func _font_colors(t: Theme, type: String, base: Color) -> void:
	t.set_color("font_color", type, base)
	for state in ["hover", "pressed", "focus", "hover_pressed"]:
		t.set_color("font_%s_color" % state, type, MenuStyle.BRIGHT)
	t.set_color("font_disabled_color", type, Color(MenuStyle.TEXT, 0.35))


static func _fields(t: Theme) -> void:
	var rest := MenuStyle.box(Color(0.03, 0.03, 0.03, 0.9), MenuStyle.GOLD_DIM, 1, 5, Vector2(12, 7))
	var active := MenuStyle.box(Color(0.05, 0.045, 0.035, 1.0), MenuStyle.GOLD, 1, 5, Vector2(12, 7))
	for type in ["LineEdit", "TextEdit"]:
		t.set_stylebox("normal", type, rest)
		t.set_stylebox("read_only", type, rest)
		t.set_stylebox("focus", type, active)
		t.set_color("font_color", type, MenuStyle.TEXT)
		t.set_color("font_placeholder_color", type, Color(MenuStyle.TEXT, 0.45))
		t.set_color("caret_color", type, MenuStyle.GOLD)
		t.set_color("selection_color", type, Color(MenuStyle.GOLD, 0.35))


static func _ranges(t: Theme) -> void:
	for type in ["HSlider", "VSlider"]:
		t.set_stylebox("slider", type, _line(Color(MenuStyle.GOLD_DIM, 0.55)))
		t.set_stylebox("grabber_area", type, _line(MenuStyle.GOLD))
		t.set_stylebox("grabber_area_highlight", type, _line(MenuStyle.BRIGHT))
		t.set_icon("grabber", type, GRABBER)
		t.set_icon("grabber_highlight", type, GRABBER_HOVER)
		t.set_icon("grabber_disabled", type, GRABBER)
	for type in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", type, _bar(Color(0, 0, 0, 0.35)))
		t.set_stylebox("scroll_focus", type, _bar(Color(0, 0, 0, 0.35)))
		t.set_stylebox("grabber", type, _bar(MenuStyle.GOLD_DIM))
		t.set_stylebox("grabber_highlight", type, _bar(MenuStyle.GOLD))
		t.set_stylebox("grabber_pressed", type, _bar(MenuStyle.BRIGHT))
	t.set_stylebox("background", "ProgressBar",
		MenuStyle.box(Color(0.02, 0.02, 0.02, 0.7), MenuStyle.INK, 1, 0, Vector2.ZERO))
	t.set_stylebox("fill", "ProgressBar",
		MenuStyle.box(MenuStyle.GOLD, MenuStyle.GOLD, 0, 0, Vector2.ZERO))


static func _windows(t: Theme) -> void:
	var panel := MenuStyle.box(MenuStyle.PANEL_BG, MenuStyle.GOLD, 1, MenuStyle.PANEL_CUT, Vector2(20, 16))
	for type in ["PanelContainer", "Panel"]:
		t.set_stylebox("panel", type, panel)
	var popup := MenuStyle.box(Color(0.05, 0.045, 0.04, 0.99), MenuStyle.GOLD_DIM, 1, 5, Vector2(8, 8))
	t.set_stylebox("panel", "PopupMenu", popup)
	t.set_stylebox("panel", "PopupPanel", popup)
	t.set_stylebox("hover", "PopupMenu", MenuStyle.box(Color(MenuStyle.GOLD, 0.24), Color.TRANSPARENT, 0, 0, Vector2.ZERO))
	t.set_color("font_color", "PopupMenu", MenuStyle.TEXT)
	t.set_color("font_hover_color", "PopupMenu", MenuStyle.BRIGHT)
	t.set_constant("v_separation", "PopupMenu", 8)
	t.set_stylebox("panel", "TooltipPanel",
		MenuStyle.box(Color(0.03, 0.03, 0.03, 0.97), MenuStyle.GOLD_DIM, 1, 5, Vector2(10, 6)))
	t.set_color("font_color", "TooltipLabel", MenuStyle.TEXT)
	t.set_font_size("font_size", "TooltipLabel", 15)
	# Finestres del sistema (confirmacions): la barra de títol és a sobre del panell.
	var frame := MenuStyle.box(MenuStyle.INK, MenuStyle.GOLD, 1, MenuStyle.PANEL_CUT, Vector2(10, 10))
	frame.expand_margin_top = 44
	frame.expand_margin_left = 8
	frame.expand_margin_right = 8
	frame.expand_margin_bottom = 8
	# Per dins, sense marc: el dibuixa la finestra.
	t.set_stylebox("panel", "AcceptDialog", MenuStyle.box(MenuStyle.INK, MenuStyle.INK, 0, 0, Vector2(18, 14)))
	t.set_stylebox("embedded_border", "Window", frame)
	t.set_stylebox("embedded_unfocused_border", "Window", frame)
	t.set_font("title_font", "Window", MenuStyle.TITLE_FONT)
	t.set_font_size("title_font_size", "Window", 22)
	t.set_color("title_color", "Window", MenuStyle.GOLD)
	t.set_constant("title_height", "Window", 42)
	for type in ["HSeparator", "VSeparator"]:
		var line := StyleBoxLine.new()
		line.color = Color.WHITE
		line.vertical = type == "VSeparator"
		t.set_stylebox("separator", type, line)


static func _margin(x: float, y: float) -> StyleBoxEmpty:
	var s := StyleBoxEmpty.new()
	s.content_margin_left = x
	s.content_margin_right = x
	s.content_margin_top = y
	s.content_margin_bottom = y
	return s


static func _line(color: Color) -> StyleBoxFlat:
	return MenuStyle.box(color, color, 0, 0, Vector2(1.5, 1.5))


static func _bar(color: Color) -> StyleBoxFlat:
	return MenuStyle.box(color, color, 0, 3, Vector2(4, 4))
