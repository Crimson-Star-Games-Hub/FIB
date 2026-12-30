class_name MenuStyle
extends RefCounted
## Utilitats d'estil compartides pels menús (art decó negre i daurat).

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
## Text secundari: el daurat fosc de les vores no es llegeix sobre negre.
const TEXT_MUTED := Color(0.72, 0.66, 0.54)
const INK := Color(0.04, 0.04, 0.05)
const PANEL_BG := Color(0.06, 0.055, 0.05, 0.95)
const TEXT := Color(0.9, 0.85, 0.75)
## Text d.un element triat o amb el ratolí a sobre.
const BRIGHT := Color(1.0, 0.95, 0.82)

## Limelight només per a títols: en cos petit no es llegeix. La resta, Barlow.
const TITLE_FONT := preload("res://assets/fonts/Limelight-Regular.ttf")
const TEXT_FONT := preload("res://assets/fonts/Barlow-Medium.ttf")
const STRONG_FONT := preload("res://assets/fonts/Barlow-SemiBold.ttf")
const TITLE_MIN_SIZE := 26
## Cantells tallats en diagonal, com el metall d'una placa art déco.
const PANEL_CUT := 12
const BUTTON_CUT := 7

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
	if size >= TITLE_MIN_SIZE:
		l.add_theme_font_override("font", TITLE_FONT)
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


## Caixa amb els cantells tallats: la base de panells, botons i camps.
static func box(bg: Color, border: Color, width: int, cut: int, margin: Vector2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(cut)
	s.corner_detail = 1
	s.content_margin_left = margin.x
	s.content_margin_right = margin.x
	s.content_margin_top = margin.y
	s.content_margin_bottom = margin.y
	return s


## StyleBox d'un panell art decó (fons fosc, vora daurada i ombra).
static func panel_style(border: Color = GOLD) -> StyleBoxFlat:
	var s := box(Color.BLACK if GameSettings.access[&"high_contrast"] else PANEL_BG,
		border, 1, PANEL_CUT, Vector2(24, 20))
	s.shadow_color = Color(0, 0, 0, 0.55)
	s.shadow_size = 18
	return s


## StyleBox d'un botó art decó (estat normal).
static func button_normal() -> StyleBoxFlat:
	return box(Color(0.10, 0.09, 0.075, 0.92), GOLD_DIM, 1, BUTTON_CUT, Vector2(18, 10))


## StyleBox d'un botó art decó (hover / focus).
static func button_highlight() -> StyleBoxFlat:
	return box(Color(0.23, 0.18, 0.085, 1.0), GOLD, 1, BUTTON_CUT, Vector2(18, 10))


## StyleBox d'un botó de tria marcat: fons daurat i text fosc perquè la
## selecció destaqui d'un cop d'ull entre les opcions esmorteïdes.
static func button_selected(hover := false) -> StyleBoxFlat:
	return box(Color(0.93, 0.78, 0.42) if hover else GOLD, Color(1.0, 0.94, 0.78),
		1, BUTTON_CUT, Vector2(18, 10))


## StyleBox d'un botó art decó (desactivat).
static func button_disabled() -> StyleBoxFlat:
	return box(Color(0.06, 0.055, 0.05, 0.8), GOLD_DIM.darkened(0.5), 1, BUTTON_CUT, Vector2(18, 10))


## Opció d'un menú a pantalla completa: només text i, en triar-la, una faixa
## daurada que s'esvaeix cap a la dreta amb un filet a l'esquerra.
static func style_menu_entry(btn: Button, base_size: int = 28) -> void:
	style_button(btn, base_size)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_font_override("font", STRONG_FONT)
	btn.add_theme_color_override("font_color", TEXT)
	btn.add_theme_color_override("font_focus_color", BRIGHT)
	btn.add_theme_color_override("font_disabled_color", Color(TEXT, 0.34))
	btn.add_theme_color_override("font_outline_color", Color(INK, 0.8))
	btn.add_theme_constant_override("outline_size", 4)
	var rest := StyleBoxEmpty.new()
	rest.content_margin_left = 22
	rest.content_margin_right = 22
	rest.content_margin_top = 8
	rest.content_margin_bottom = 8
	btn.add_theme_stylebox_override("normal", rest)
	btn.add_theme_stylebox_override("disabled", rest)
	var lit := StyleBoxTexture.new()
	lit.texture = _entry_glow()
	lit.content_margin_left = 34
	lit.content_margin_right = 10
	lit.content_margin_top = 8
	lit.content_margin_bottom = 8
	for state in ["hover", "pressed", "focus"]:
		btn.add_theme_stylebox_override(state, lit)


static func _entry_glow() -> GradientTexture2D:
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.012, 0.0121, 1.0])
	ramp.colors = PackedColorArray([GOLD, GOLD, Color(GOLD, 0.34), Color(GOLD, 0.0)])
	var tex := GradientTexture2D.new()
	tex.gradient = ramp
	tex.width = 256
	tex.height = 4
	return tex


## Barra fina (vida, experiència, resistència) sobre un fons fosc.
static func bar(size: Vector2, color: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.custom_minimum_size = size
	b.show_percentage = false
	b.step = 0.0
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_theme_stylebox_override("background",
		box(Color(0.02, 0.02, 0.02, 0.62), Color(INK, 0.75), 1, 0, Vector2.ZERO))
	b.add_theme_stylebox_override("fill", box(color, color, 0, 0, Vector2.ZERO))
	return b


## Aplica l'estil art decó a un Button (normal/hover/focus/pressed/disabled).
static func style_button(btn: Button, base_size: int = 20, dimmed := false) -> void:
	btn.add_theme_font_size_override("font_size", base_size)
	if not btn.has_meta("ui_audio_bound"):
		btn.set_meta("ui_audio_bound", true)
		btn.mouse_entered.connect(func() -> void: _play_ui("hover"))
		btn.focus_entered.connect(func() -> void: _play_ui("hover"))
		btn.pressed.connect(func() -> void: _play_ui("click"))
	if dimmed:
		btn.add_theme_color_override("font_color", TEXT_MUTED)
		btn.add_theme_color_override("font_hover_color", TEXT_MUTED)
		btn.add_theme_color_override("font_focus_color", TEXT_MUTED)
		btn.add_theme_color_override("font_pressed_color", TEXT_MUTED)
	else:
		btn.add_theme_color_override("font_color", GOLD)
		btn.add_theme_color_override("font_hover_color", BRIGHT)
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
	btn.add_theme_color_override("font_hover_color", BRIGHT)
	btn.add_theme_color_override("font_disabled_color", GOLD_DIM.darkened(0.35))
	var normal := box(Color(0.10, 0.09, 0.075, 0.92), GOLD_DIM, 1, 4, Vector2(4, 1))
	normal.content_margin_bottom = 2
	var hover := box(Color(0.23, 0.18, 0.085, 1.0), GOLD, 1, 4, Vector2(4, 1))
	hover.content_margin_bottom = 2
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


## Icona d'objecte, neta a qualsevol mida (les icones són de 256 px i es
## redueixen: sense mipmaps farien dents de serra).
static func icon_rect(texture: Texture2D, side: float) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.custom_minimum_size = Vector2(side, side)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect
