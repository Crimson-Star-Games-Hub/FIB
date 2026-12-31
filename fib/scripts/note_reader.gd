extends Control
## Lector de notes i documents reutilitzable. Mostra una pantalla modal amb un
## full de paper brut i arrugat (vores irregulars, taques, plecs i humitat)
## però amb el text ben llegible en tinta sèpia. S'obre en agafar una nota o
## des de l'inventari amb `open_note(title, body)` / `open_for_item(def)`.

signal closed

const PAPER_SIZE := Vector2(760, 620)
## Un text llarg fa créixer el full fins a la pantalla; si encara no hi cap, s'escriu més petit.
const PAPER_SCREEN_MARGIN := 24.0
const PAPER_MARGINS := Vector2(176, 140)
const BODY_FONT_SIZE := 23
const MIN_BODY_FONT_SIZE := 14
const BODY_LINE_SPACING := 9
const INK := Color(0.13, 0.085, 0.05)
const INK_SOFT := Color(0.22, 0.15, 0.09)
const CLOSE_HINT := "[Esc] o clic per tancar"

var _paper: PaperSheet
var _title_label: Label
var _body_label: Label
var _hint_label: Label


## Full de paper dibuixat proceduralment amb vores irregulars, taques, plecs i
## arrugues. Tot és determinista perquè les taques no ballin entre fotogrames.
class PaperSheet extends Control:
	const INK := Color(0.13, 0.085, 0.05)
	var _built_size := Vector2.ZERO
	var _poly := PackedVector2Array()
	var _inner := PackedVector2Array()
	var _torn_fold := PackedVector2Array()
	var _stains: Array = []
	var _rings: Array = []
	var _creases: Array = []
	var _specks: Array = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(_on_resized)

	func _on_resized() -> void:
		_built_size = Vector2.ZERO
		queue_redraw()

	func _rebuild() -> void:
		_built_size = size
		var rng := RandomNumberGenerator.new()
		rng.seed = 20261218
		var l := 26.0
		var t := 16.0
		var r := size.x - 28.0
		var b := size.y - 20.0
		# Vores amb dents petites, cantonada superior dreta estripada.
		var pts: Array[Vector2] = []
		var top_cut := r - 62.0
		var steps := 8
		for i in range(steps + 1):
			pts.append(Vector2(lerpf(l, top_cut, float(i) / float(steps)),
				t + rng.randf_range(-3.2, 2.6)))
		var diagonal := [
			Vector2(top_cut + 13.0, t + 8.0),
			Vector2(top_cut + 31.0, t + 21.0),
			Vector2(r - 8.0, t + 40.0),
			Vector2(r - 2.0, t + 63.0),
			Vector2(r + 2.0, t + 86.0),
		]
		for p in diagonal:
			pts.append(p + Vector2(rng.randf_range(-2.5, 2.5), rng.randf_range(-2.5, 2.5)))
		for i in range(1, steps + 1):
			pts.append(Vector2(r + rng.randf_range(-3.0, 3.4),
				lerpf(t + 86.0, b, float(i) / float(steps))))
		for i in range(1, steps + 1):
			pts.append(Vector2(lerpf(r, l, float(i) / float(steps)),
				b + rng.randf_range(-3.0, 3.4)))
		for i in range(1, steps + 1):
			pts.append(Vector2(l + rng.randf_range(-3.4, 3.0),
				lerpf(b, t, float(i) / float(steps))))
		_poly = PackedVector2Array(pts)
		_inner = PackedVector2Array()
		var center := Vector2((l + r) * 0.5, (t + b) * 0.5)
		for p in pts:
			_inner.append(p.lerp(center, 0.035))
		_torn_fold = PackedVector2Array([
			Vector2(top_cut + 2.0, t + 1.0),
			Vector2(r - 2.0, t + 86.0),
			Vector2(top_cut + 13.0, t + 8.0),
		])
		# Taques i humitats.
		_stains.clear()
		_rings.clear()
		for i in range(13):
			var cx := rng.randf_range(l + 30.0, r - 30.0)
			var cy := rng.randf_range(t + 30.0, b - 30.0)
			var radius := rng.randf_range(18.0, 74.0)
			var blob := PackedVector2Array()
			for k in range(14):
				var a := TAU * float(k) / 14.0
				var rr := radius * rng.randf_range(0.72, 1.25)
				blob.append(Vector2(cx + cos(a) * rr, cy + sin(a) * rr * rng.randf_range(0.65, 1.0)))
			var dark := rng.randf_range(0.05, 0.15)
			_stains.append({"poly": blob, "color": Color(0.34, 0.22, 0.09, dark)})
		# Corona d'humitat en un racó.
		var ring_center := Vector2(l + 145.0, b - 125.0)
		_rings.append({"center": ring_center, "radius": 64.0,
			"color": Color(0.30, 0.18, 0.07, 0.13)})
		# Plecs principals i arrugues.
		_creases.clear()
		_creases.append({
			"pts": _wavy_line(Vector2(size.x * 0.49, t + 8.0),
				Vector2(size.x * 0.505, b - 6.0), 10, 3.0, rng),
			"dark": Color(0.20, 0.13, 0.06, 0.13),
			"light": Color(0.95, 0.89, 0.74, 0.18),
		})
		_creases.append({
			"pts": _wavy_line(Vector2(l + 8.0, size.y * 0.57),
				Vector2(r - 8.0, size.y * 0.555), 12, 2.6, rng),
			"dark": Color(0.20, 0.13, 0.06, 0.12),
			"light": Color(0.95, 0.89, 0.74, 0.16),
		})
		for i in range(7):
			var sx := rng.randf_range(l + 40.0, r - 40.0)
			var sy := rng.randf_range(t + 40.0, b - 40.0)
			var ang := rng.randf_range(-0.9, 0.9)
			var length := rng.randf_range(30.0, 95.0)
			var dir := Vector2(cos(ang), sin(ang))
			_creases.append({
				"pts": _wavy_line(Vector2(sx, sy) - dir * length * 0.5,
					Vector2(sx, sy) + dir * length * 0.5, 4, 2.0, rng),
				"dark": Color(0.24, 0.16, 0.08, rng.randf_range(0.05, 0.10)),
				"light": Color(0.96, 0.90, 0.75, rng.randf_range(0.06, 0.12)),
			})
		# Taquetes de brutícia i fibres.
		_specks.clear()
		for i in range(170):
			var edge := rng.randf() < 0.45
			var px := rng.randf_range(l + 4.0, r - 4.0)
			var py := rng.randf_range(t + 4.0, b - 4.0)
			if edge:
				if rng.randf() < 0.5:
					px = rng.randf_range(l + 4.0, r - 4.0)
					py = rng.randf_range(t + 4.0, t + 42.0) if rng.randf() < 0.5 \
						else rng.randf_range(b - 42.0, b - 4.0)
				else:
					px = rng.randf_range(l + 4.0, l + 42.0) if rng.randf() < 0.5 \
						else rng.randf_range(r - 42.0, r - 4.0)
					py = rng.randf_range(t + 4.0, b - 4.0)
			_specks.append({
				"pos": Vector2(px, py),
				"radius": rng.randf_range(0.7, 2.1),
				"color": Color(0.20, 0.13, 0.06, rng.randf_range(0.05, 0.16)),
			})

	func _wavy_line(a: Vector2, b: Vector2, segments: int, amp: float,
			rng: RandomNumberGenerator) -> PackedVector2Array:
		var out := PackedVector2Array()
		var normal := (b - a).normalized().orthogonal()
		for i in range(segments + 1):
			var t := float(i) / float(segments)
			var p := a.lerp(b, t)
			if i > 0 and i < segments:
				p += normal * rng.randf_range(-amp, amp)
			out.append(p)
		return out

	func _draw() -> void:
		if _built_size != size or _poly.is_empty():
			_rebuild()
		# Ombra i gruix del paper.
		var shadow := PackedVector2Array()
		for p in _poly:
			shadow.append(p + Vector2(11.0, 15.0))
		draw_colored_polygon(shadow, Color(0.0, 0.0, 0.0, 0.42))
		var back := PackedVector2Array()
		for p in _poly:
			back.append(p + Vector2(2.5, 3.0))
		draw_colored_polygon(back, Color(0.34, 0.27, 0.18, 1.0))
		draw_colored_polygon(_poly, Color(0.70, 0.62, 0.46, 1.0))
		draw_colored_polygon(_inner, Color(0.77, 0.69, 0.52, 0.62))
		draw_colored_polygon(_torn_fold, Color(0.55, 0.47, 0.34, 0.85))
		# Taques i corona d'humitat.
		for s in _stains:
			draw_colored_polygon(s["poly"] as PackedVector2Array, s["color"] as Color)
		for ring in _rings:
			var c: Vector2 = ring["center"]
			var rad: float = ring["radius"]
			var col: Color = ring["color"]
			draw_circle(c, rad, Color(col.r, col.g, col.b, col.a * 0.35))
			draw_arc(c, rad, 0.0, TAU, 36, col, 3.0, true)
			draw_arc(c + Vector2(2.0, 3.0), rad * 0.73, 0.4, TAU - 0.8, 28,
				Color(col.r, col.g, col.b, col.a * 0.55), 2.0, true)
		# Plecs i arrugues (fosc + brillantor adjacent).
		for crease in _creases:
			var pts: PackedVector2Array = crease["pts"]
			draw_polyline(pts, crease["dark"] as Color, 1.8, true)
			var shifted := PackedVector2Array()
			for p in pts:
				shifted.append(p + Vector2(1.8, 1.2))
			draw_polyline(shifted, crease["light"] as Color, 1.2, true)
		for sp in _specks:
			draw_circle(sp["pos"] as Vector2, float(sp["radius"]), sp["color"] as Color)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.008, 0.01, 0.008, 0.84)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_paper = PaperSheet.new()
	_paper.name = "Paper"
	_paper.custom_minimum_size = PAPER_SIZE
	_paper.size = PAPER_SIZE
	center.add_child(_paper)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 86)
	margin.add_theme_constant_override("margin_right", 90)
	margin.add_theme_constant_override("margin_top", 74)
	margin.add_theme_constant_override("margin_bottom", 66)
	_paper.add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)
	var kind := Label.new()
	kind.text = "DOCUMENT"
	kind.add_theme_font_size_override("font_size", 12)
	kind.add_theme_color_override("font_color", Color(0.33, 0.24, 0.14, 0.75))
	kind.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(kind)
	_title_label = Label.new()
	_title_label.add_theme_font_size_override("font_size", 31)
	_title_label.add_theme_color_override("font_color", INK)
	_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_title_label)
	var rule := ColorRect.new()
	rule.color = Color(0.24, 0.16, 0.08, 0.42)
	rule.custom_minimum_size = Vector2(0, 2)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(rule)
	_body_label = Label.new()
	_body_label.add_theme_font_size_override("font_size", BODY_FONT_SIZE)
	_body_label.add_theme_color_override("font_color", Color(0.15, 0.095, 0.055))
	_body_label.add_theme_constant_override("line_spacing", BODY_LINE_SPACING)
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_body_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_body_label)
	var hint := Label.new()
	hint.name = "PistaTancar"
	hint.text = CLOSE_HINT
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.30, 0.21, 0.12, 0.72))
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(hint)
	_hint_label = hint


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key := (event as InputEventKey).keycode
		if key == KEY_ESCAPE or key == KEY_ENTER or key == KEY_KP_ENTER \
				or key == KEY_SPACE or key == KEY_E:
			_close()
			get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton and event.pressed \
			and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_close()
		accept_event()


## Omple el document sense mostrar-lo (el fa servir també `open()`).
func set_document(title: String, body: String) -> void:
	if _title_label != null:
		_title_label.text = title
	if _body_label != null:
		_body_label.text = body
		_fit_paper()
	if _paper != null:
		_paper.queue_redraw()


## Ajusta el full al text: primer l'allarga i després n'encongeix la lletra.
func _fit_paper() -> void:
	var width := PAPER_SIZE.x - PAPER_MARGINS.x
	var limit := maxf(PAPER_SIZE.y, get_viewport_rect().size.y - PAPER_SCREEN_MARGIN)
	var needed := 0.0
	for font_size in range(BODY_FONT_SIZE, MIN_BODY_FONT_SIZE - 1, -1):
		_body_label.add_theme_font_size_override("font_size", font_size)
		needed = PAPER_MARGINS.y + _text_height(_title_label, width) + _text_height(_body_label, width) \
			+ _fixed_height()
		if needed <= limit:
			break
	_paper.custom_minimum_size.y = clampf(needed, PAPER_SIZE.y, limit)


## Alçada de les altres peces del full: capçalera, ratlla, pista i separacions.
func _fixed_height() -> float:
	var box := _body_label.get_parent() as VBoxContainer
	var out := float(box.get_theme_constant("separation") * (box.get_child_count() - 1))
	for child: Control in box.get_children():
		if child != _body_label and child != _title_label:
			out += child.get_combined_minimum_size().y
	return out


static func _text_height(label: Label, width: float) -> float:
	var font := label.get_theme_font("font")
	var font_size := label.get_theme_font_size("font_size")
	var line := font.get_height(font_size)
	var height := font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, width, font_size).y
	return height + roundf(height / line) * label.get_theme_constant("line_spacing")


func open() -> void:
	visible = true
	if _paper != null:
		_paper.queue_redraw()


## Obre directament una nota amb títol i contingut.
func open_note(title: String, body: String) -> void:
	set_document(title, body)
	open()


## Obre un objecte llegible de l'inventari (`ItemDef.is_readable()`).
func open_for_item(def: ItemDef) -> bool:
	if def == null or not def.is_readable():
		return false
	open_note(def.display_name, def.description)
	return true


func document_title() -> String:
	return _title_label.text if _title_label != null else ""


func document_text() -> String:
	return _body_label.text if _body_label != null else ""


func _close() -> void:
	if not visible:
		return
	visible = false
	closed.emit()
