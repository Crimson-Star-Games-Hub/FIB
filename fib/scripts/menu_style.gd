class_name MenuStyle
extends RefCounted
## Utilitats d'estil compartides pels menús (art decó negre i daurat).

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const INK := Color(0.04, 0.04, 0.05)
const PANEL_BG := Color(0.06, 0.055, 0.05, 0.95)
const TEXT := Color(0.9, 0.85, 0.75)

## Equivalències perquè les cerques ignorin accents i diacrítics.
const SEARCH_FOLD := {
	"à": "a", "á": "a", "â": "a", "ä": "a", "ã": "a",
	"è": "e", "é": "e", "ê": "e", "ë": "e",
	"ì": "i", "í": "i", "î": "i", "ï": "i",
	"ò": "o", "ó": "o", "ô": "o", "ö": "o", "õ": "o",
	"ù": "u", "ú": "u", "û": "u", "ü": "u",
	"ç": "c", "ñ": "n", "·": "",
}


## Normalitza un text per cercar: minúscules i sense accents/diacrítics.
static func search_key(text: String) -> String:
	var out := text.to_lower()
	for from in SEARCH_FOLD.keys():
		out = out.replace(String(from), String(SEARCH_FOLD[from]))
	return out


## Crea un Label amb el text, mida i color donats i l'outline fosc típic.
static func label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", INK)
	l.add_theme_constant_override("outline_size", 3)
	if GameSettings.access[&"high_contrast"]:
		Accessibility.apply_contrast(l, true)
	return l


## Línia horitzontal daurada que separa blocs d'un menú.
static func separator() -> HSeparator:
	var sep := HSeparator.new()
	sep.modulate = GOLD_DIM
	return sep


## Línia vertical daurada que separa columnes d'un menú.
static func vseparator() -> VSeparator:
	var sep := VSeparator.new()
	sep.modulate = GOLD_DIM
	return sep


## Espai buit d'alçada fixa entre elements d'un menú.
static func spacer(height: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	return c


## StyleBox d'un panell art decó (fons fosc, vora daurada).
static func panel_style(border: Color = GOLD) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color.BLACK if GameSettings.access[&"high_contrast"] else PANEL_BG
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(4)
	s.content_margin_left = 22
	s.content_margin_right = 22
	s.content_margin_top = 18
	s.content_margin_bottom = 18
	return s


## StyleBox d'un botó art decó (estat normal).
static func button_normal() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.10, 0.09, 0.08, 0.95)
	s.border_color = GOLD_DIM
	s.set_border_width_all(2)
	s.set_corner_radius_all(4)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s


## StyleBox d'un botó art decó (hover / focus).
static func button_highlight() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.16, 0.14, 0.10, 1.0)
	s.border_color = GOLD
	s.set_border_width_all(2)
	s.set_corner_radius_all(4)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s


## StyleBox d'un botó de tria marcat: fons daurat i text fosc perquè la
## selecció destaqui d'un cop d'ull entre les opcions esmorteïdes.
static func button_selected(hover := false) -> StyleBoxFlat:
	var s := button_highlight()
	s.bg_color = Color(0.93, 0.78, 0.42) if hover else GOLD
	s.border_color = Color(1.0, 0.94, 0.78)
	s.set_border_width_all(3)
	return s


## StyleBox d'un botó art decó (desactivat).
static func button_disabled() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.06, 0.055, 0.05, 0.9)
	s.border_color = GOLD_DIM.darkened(0.4)
	s.set_border_width_all(1)
	s.set_corner_radius_all(4)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s


## Aplica l'estil art decó a un Button (normal/hover/focus/pressed/disabled).
static func style_button(btn: Button, base_size: int = 20, dimmed := false) -> void:
	btn.add_theme_font_size_override("font_size", base_size)
	if not btn.has_meta("ui_audio_bound"):
		btn.set_meta("ui_audio_bound", true)
		btn.mouse_entered.connect(func() -> void: _play_ui("hover"))
		btn.focus_entered.connect(func() -> void: _play_ui("hover"))
		btn.pressed.connect(func() -> void: _play_ui("click"))
	if dimmed:
		btn.add_theme_color_override("font_color", GOLD_DIM)
		btn.add_theme_color_override("font_hover_color", GOLD_DIM)
		btn.add_theme_color_override("font_focus_color", GOLD_DIM)
		btn.add_theme_color_override("font_pressed_color", GOLD_DIM)
	else:
		btn.add_theme_color_override("font_color", GOLD)
		btn.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.82))
		btn.add_theme_color_override("font_focus_color", GOLD)
		btn.add_theme_color_override("font_pressed_color", INK)
	btn.add_theme_stylebox_override("normal", button_normal())
	btn.add_theme_stylebox_override("hover", button_highlight())
	btn.add_theme_stylebox_override("pressed", button_highlight())
	btn.add_theme_stylebox_override("focus", button_highlight())
	btn.add_theme_stylebox_override("disabled", button_disabled())


## Aplica l'estil art decó a un botó de tria (talent, origen, gènere...).
## Quan està triat, el fons es torna daurat i el text fosc: així la selecció
## es distingeix de la resta d'opcions, que queden esmorteïdes.
static func style_choice_button(btn: Button, base_size: int = 20, selected := false) -> void:
	style_button(btn, base_size, not selected)
	if not selected:
		return
	btn.add_theme_color_override("font_color", INK)
	btn.add_theme_color_override("font_hover_color", INK)
	btn.add_theme_color_override("font_focus_color", INK)
	btn.add_theme_color_override("font_pressed_color", INK)
	btn.add_theme_stylebox_override("normal", button_selected())
	btn.add_theme_stylebox_override("hover", button_selected(true))
	btn.add_theme_stylebox_override("pressed", button_selected(true))
	btn.add_theme_stylebox_override("focus", button_selected())


## Botó compacte per a files de talent, botons [+] i accions petites dins de
## les pantalles (mateix aspecte que els botons daurats, amb menys marge).
static func style_compact_button(btn: Button, base_size: int = 12) -> void:
	btn.add_theme_font_size_override("font_size", base_size)
	btn.add_theme_color_override("font_color", GOLD)
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.82))
	btn.add_theme_color_override("font_disabled_color", GOLD_DIM.darkened(0.35))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.10, 0.09, 0.08, 0.95)
	normal.border_color = GOLD_DIM
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(3)
	normal.content_margin_left = 4
	normal.content_margin_right = 4
	normal.content_margin_top = 1
	normal.content_margin_bottom = 2
	var hover := normal.duplicate()
	hover.bg_color = Color(0.16, 0.14, 0.10, 1.0)
	hover.border_color = GOLD
	var disabled := normal.duplicate()
	disabled.border_color = GOLD_DIM.darkened(0.45)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", hover)
	btn.add_theme_stylebox_override("focus", hover)
	btn.add_theme_stylebox_override("disabled", disabled)


## Separador art decó per dividir blocs d'una pantalla: tres línies fines,
## la central més marcada.
static func divider(color: Color = GOLD_DIM, accent: Color = GOLD) -> Control:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 3)
	box.add_child(_divider_line(color, 1))
	box.add_child(_divider_line(accent, 2))
	box.add_child(_divider_line(color, 1))
	return box


static func _divider_line(color: Color, thickness: int) -> ColorRect:
	var line := ColorRect.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.color = color
	line.custom_minimum_size = Vector2(0, thickness)
	return line


## So d'interfície compartit pels botons art decó.
static func _play_ui(kind: StringName) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var director := tree.root.get_node_or_null("AudioDirector")
	if director != null:
		director.call("play_ui", kind, -5.0 if kind == &"hover" else 0.0)
