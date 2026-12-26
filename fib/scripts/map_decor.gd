extends RefCounted
## Dibuix de les peces decoratives del plànol local: graella, vinyeta, marc,
## insígnies (planta, rosa dels vents, barra d'escala), estils i trames de les
## zones. Són ajudants estàtics que reben el Control (`ci`) on dibuixen.

const Style := preload("res://scripts/map_style.gd")

const GOLD := Style.GOLD
const GOLD_BRIGHT := Style.GOLD_BRIGHT
const GOLD_DIM := Style.GOLD_DIM
const GOLD_FAINT := Style.GOLD_FAINT
const INK := Style.INK
const TEXT_SOFT := Style.TEXT_SOFT
const TEXT_MUTED := Style.TEXT_MUTED
const TEXT_FAINT := Style.TEXT_FAINT


static func _alpha(c: Color, a: float) -> Color:
	return Color(c.r, c.g, c.b, a)


static func draw_grid(ci: Control, view_rect: Rect2, scale: float, off: Vector2, bx0: float, bx1: float, bz0: float, bz1: float) -> void:
	# Graella adaptativa: el pas escollit sempre deixa >= 16 px entre línies.
	var step := 100.0
	for candidate in [1.0, 2.0, 5.0, 10.0, 20.0, 50.0, 100.0]:
		step = float(candidate)
		if step * scale >= 16.0:
			break
	var wx0 := bx0 + (0.0 - off.x) / scale
	var wx1 := bx0 + (view_rect.size.x - off.x) / scale
	var wz0 := bz0 + (0.0 - off.y) / scale
	var wz1 := bz0 + (view_rect.size.y - off.y) / scale
	var ix := int(floor(wx0 / step))
	while float(ix) * step <= wx1:
		var x := float(ix) * step
		var sx := off.x + (x - bx0) * scale
		if sx >= 0.0 and sx <= view_rect.size.x:
			var major := ix % 5 == 0
			ci.draw_line(Vector2(sx, 0.0), Vector2(sx, view_rect.size.y),
				_alpha(GOLD, 0.060 if major else 0.028), 1.0)
		ix += 1
	var iz := int(floor(wz0 / step))
	while float(iz) * step <= wz1:
		var z := float(iz) * step
		var sy := off.y + (z - bz0) * scale
		if sy >= 0.0 and sy <= view_rect.size.y:
			var major := iz % 5 == 0
			ci.draw_line(Vector2(0.0, sy), Vector2(view_rect.size.x, sy),
				_alpha(GOLD, 0.060 if major else 0.028), 1.0)
		iz += 1


static func draw_vignette(ci: Control, view: Vector2) -> void:
	var edge := Color(0.0, 0.0, 0.0, 0.55)
	var clear := Color(0.0, 0.0, 0.0, 0.0)
	var t := 42.0
	var w := view.x
	var h := view.y
	ci.draw_polygon(PackedVector2Array([
		Vector2(0, 0), Vector2(w, 0), Vector2(w - t, t), Vector2(t, t)]),
		PackedColorArray([edge, edge, clear, clear]))
	ci.draw_polygon(PackedVector2Array([
		Vector2(0, h), Vector2(w, h), Vector2(w - t, h - t), Vector2(t, h - t)]),
		PackedColorArray([edge, edge, clear, clear]))
	ci.draw_polygon(PackedVector2Array([
		Vector2(0, 0), Vector2(t, t), Vector2(t, h - t), Vector2(0, h)]),
		PackedColorArray([edge, clear, clear, edge]))
	ci.draw_polygon(PackedVector2Array([
		Vector2(w, 0), Vector2(w - t, t), Vector2(w - t, h - t), Vector2(w, h)]),
		PackedColorArray([edge, clear, clear, edge]))


static func draw_canvas_frame(ci: Control, view: Vector2) -> void:
	var outer := Rect2(Vector2(4, 4), view - Vector2(8, 8))
	ci.draw_rect(outer, _alpha(GOLD_DIM, 0.55), false, 1.0)
	ci.draw_rect(outer.grow(-4.0), _alpha(GOLD_FAINT, 0.45), false, 1.0)
	# Cantonades escalonades art decó.
	var c := 16.0
	for corner in [Vector2(4, 4), Vector2(view.x - 4, 4),
			Vector2(4, view.y - 4), Vector2(view.x - 4, view.y - 4)]:
		var sx := 1.0 if corner.x < view.x * 0.5 else -1.0
		var sy := 1.0 if corner.y < view.y * 0.5 else -1.0
		ci.draw_line(corner + Vector2(0, sy * c), corner + Vector2(sx * 10.0, sy * c),
			_alpha(GOLD, 0.65), 1.5)
		ci.draw_line(corner + Vector2(sx * c, 0), corner + Vector2(sx * c, sy * 10.0),
			_alpha(GOLD, 0.65), 1.5)


static func draw_floor_badge(ci: Control, view: Vector2, floor_label: String) -> void:
	if floor_label.is_empty():
		return
	var font := ci.get_theme_default_font()
	if font == null:
		return
	var fsize := 11
	var tw := font.get_string_size(floor_label, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
	var rect := Rect2(16.0, 14.0, tw + 24.0, 20.0)
	ci.draw_rect(rect, Color(0.03, 0.028, 0.025, 0.68), true)
	ci.draw_rect(rect, _alpha(GOLD_DIM, 0.60), false, 1.0)
	ci.draw_line(rect.position + Vector2(5.0, 5.0), rect.position + Vector2(5.0, rect.size.y - 5.0), GOLD, 2.0)
	ci.draw_string(font, rect.position + Vector2(12.0, 14.5), floor_label,
		HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, GOLD)


static func draw_compass(ci: Control, view: Vector2) -> void:
	if view.x < 200.0 or view.y < 180.0:
		return
	var c := Vector2(view.x - 30.0, 33.0)
	var r := 15.0
	ci.draw_circle(c, r + 4.0, Color(0.03, 0.028, 0.025, 0.72))
	ci.draw_arc(c, r + 3.0, 0.0, TAU, 36, _alpha(GOLD_DIM, 0.75), 1.2, true)
	ci.draw_arc(c, r - 2.5, 0.0, TAU, 30, _alpha(GOLD_FAINT, 0.6), 1.0, true)
	# Raigs diagonals curts.
	for d in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
		ci.draw_line(c + d * 3.0, c + d * 10.0, _alpha(GOLD_DIM, 0.55), 1.0)
	# Agulla nord-sud en rombe i est-oest lineal.
	var n := c + Vector2(0.0, -r + 1.0)
	var s := c + Vector2(0.0, r - 1.0)
	var e := c + Vector2(r - 3.0, 0.0)
	var w := c + Vector2(-r + 3.0, 0.0)
	ci.draw_line(c, e, _alpha(GOLD_DIM, 0.9), 1.2)
	ci.draw_line(c, w, _alpha(GOLD_DIM, 0.9), 1.2)
	ci.draw_colored_polygon(PackedVector2Array([n, c + Vector2(3.5, 2.0), c, c + Vector2(-3.5, 2.0)]), GOLD_BRIGHT)
	ci.draw_colored_polygon(PackedVector2Array([s, c + Vector2(3.0, -2.0), c, c + Vector2(-3.0, -2.0)]), _alpha(GOLD_DIM, 0.85))
	ci.draw_circle(c, 1.8, GOLD_BRIGHT)
	var font := ci.get_theme_default_font()
	if font != null:
		ci.draw_string(font, c + Vector2(-3.5, -r - 4.0), "N",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 11, GOLD)


static func draw_scale_bar(ci: Control, view: Vector2, scale: float) -> void:
	if scale <= 0.0 or view.x < 220.0 or view.y < 160.0:
		return
	var raw := 64.0 / scale
	var choices := [0.1, 0.25, 0.5, 1.0, 2.0, 5.0, 10.0, 20.0, 50.0, 100.0, 200.0, 500.0]
	var meters := float(choices[0])
	for choice in choices:
		if float(choice) <= raw:
			meters = float(choice)
		else:
			break
	var len_px := meters * scale
	var x0 := 20.0
	var y := view.y - 19.0
	var back := Rect2(x0 - 8.0, y - 23.0, maxf(len_px + 16.0, 62.0), 32.0)
	ci.draw_rect(back, Color(0.03, 0.028, 0.025, 0.68), true)
	ci.draw_rect(back, _alpha(GOLD_DIM, 0.45), false, 1.0)
	ci.draw_line(Vector2(x0, y), Vector2(x0 + len_px, y), _alpha(GOLD, 0.9), 1.5)
	for tx in [x0, x0 + len_px]:
		ci.draw_line(Vector2(tx, y - 5.0), Vector2(tx, y), _alpha(GOLD, 0.9), 1.5)
	var font := ci.get_theme_default_font()
	if font != null:
		var label := "%d m" % int(round(meters))
		if meters < 1.0:
			label = "%d cm" % int(round(meters * 100.0))
		var tw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x
		ci.draw_string(font, Vector2(x0 + len_px * 0.5 - tw * 0.5, y - 8.0), label,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Style.TEXT_MUTED)


static func draw_room_shape(ci: Control, rect: Rect2, style: Dictionary = {}, hovered: bool = false) -> void:
	if style.is_empty():
		style = Style.kind_style("room")
	if bool(style.get("shadow", false)):
		ci.draw_rect(Rect2(rect.position + Vector2(3.0, 3.5), rect.size), Color(0.0, 0.0, 0.0, 0.45), true)
	var fill: Color = style.get("fill", Style.KIND_STYLES["room"]["fill"])
	ci.draw_rect(rect, fill, true)
	draw_pattern(ci, rect, String(style.get("pattern", "plain")))
	var border: Color = style.get("border", GOLD_DIM)
	var width := float(style.get("width", 2.0))
	ci.draw_rect(rect, Color(INK.r, INK.g, INK.b, 0.95), false, width + 2.0)
	ci.draw_rect(rect, border, false, width)
	if hovered:
		ci.draw_rect(rect, _alpha(GOLD_BRIGHT, 0.10), true)
		ci.draw_rect(rect, GOLD_BRIGHT, false, 2.6)


static func draw_stair_shape(ci: Control, rect: Rect2, hovered: bool = false) -> void:
	draw_room_shape(ci, rect, Style.kind_style("stairs"), false)
	if hovered:
		ci.draw_rect(rect, _alpha(GOLD_BRIGHT, 0.12), true)
		ci.draw_rect(rect, GOLD_BRIGHT, false, 2.4)


static func draw_pattern(ci: Control, rect: Rect2, pattern: String) -> void:
	if rect.size.x <= 2.0 or rect.size.y <= 2.0:
		return
	match pattern:
		"planks":
			var y := rect.position.y + 6.0
			while y < rect.end.y - 2.0:
				ci.draw_line(Vector2(rect.position.x + 2.0, y), Vector2(rect.end.x - 2.0, y),
					_alpha(GOLD, 0.055), 1.0)
				y += 9.0
		"frame":
			_draw_pattern_frame(ci, rect)
		"dots":
			_draw_dots(ci, rect, 14.0, 0.85, 0.20, _alpha(GOLD_DIM, 1.0))
		"dots_fine":
			_draw_dots(ci, rect, 9.0, 0.70, 0.16, Color(0.62, 0.52, 0.32, 1.0))
		"tiles":
			var x := rect.position.x + 16.0
			while x < rect.end.x - 2.0:
				ci.draw_line(Vector2(x, rect.position.y + 2.0), Vector2(x, rect.end.y - 2.0),
					_alpha(GOLD, 0.055), 1.0)
				x += 16.0
			var ty := rect.position.y + 16.0
			while ty < rect.end.y - 2.0:
				ci.draw_line(Vector2(rect.position.x + 2.0, ty), Vector2(rect.end.x - 2.0, ty),
					_alpha(GOLD, 0.055), 1.0)
				ty += 16.0
		"waves":
			_draw_pattern_waves(ci, rect)
		"ticks":
			_draw_pattern_ticks(ci, rect)
		"cross":
			_draw_diagonal_hatch(ci, rect, 12.0, 0.13, _alpha(Style.TEXT_MUTED, 1.0))
			_draw_diagonal_hatch(ci, rect, 12.0, 0.13, _alpha(Style.TEXT_MUTED, 1.0), true)
		"diagonal":
			_draw_diagonal_hatch(ci, rect, 10.0, 0.16, _alpha(GOLD_DIM, 1.0))
		"treads":
			var step := rect.size.y / 4.0
			for i in range(1, 4):
				var ly := rect.position.y + step * float(i)
				ci.draw_line(Vector2(rect.position.x + 2.0, ly), Vector2(rect.end.x - 2.0, ly),
					_alpha(GOLD_DIM, 0.55), 1.0)


static func _draw_pattern_frame(ci: Control, rect: Rect2) -> void:
	if rect.size.x < 18.0 or rect.size.y < 18.0:
		return
	var inner := rect.grow(-4.0)
	ci.draw_rect(inner, _alpha(GOLD_DIM, 0.45), false, 1.0)
	var notch := minf(5.0, minf(inner.size.x, inner.size.y) * 0.25)
	for corner in [inner.position, Vector2(inner.end.x, inner.position.y),
			inner.end, Vector2(inner.position.x, inner.end.y)]:
		ci.draw_circle(corner, 1.3, _alpha(GOLD, 0.6))


static func _draw_dots(ci: Control, rect: Rect2, spacing: float, radius: float, alpha: float, base: Color) -> void:
	var col := _alpha(base, alpha)
	var start_x := rect.position.x + spacing * 0.5
	var start_y := rect.position.y + spacing * 0.5
	var row := 0
	var y := start_y
	while y < rect.end.y - 1.0:
		var x := start_x + (spacing * 0.5 if row % 2 == 1 else 0.0)
		while x < rect.end.x - 1.0:
			ci.draw_circle(Vector2(x, y), radius, col)
			x += spacing
		row += 1
		y += spacing


static func _draw_pattern_waves(ci: Control, rect: Rect2) -> void:
	var col := Color(0.35, 0.62, 0.65, 0.28)
	var spacing := 9.0
	var seg := 12.0
	var gap := 6.0
	var y := rect.position.y + 6.0
	var row := 0
	while y < rect.end.y - 2.0:
		var x := rect.position.x + (gap if row % 2 == 1 else 0.0)
		while x < rect.end.x - 2.0:
			var xa := maxf(x, rect.position.x + 2.0)
			var xb := minf(x + seg, rect.end.x - 2.0)
			if xb - xa > 1.0:
				ci.draw_line(Vector2(xa, y), Vector2(xb, y), col, 1.0)
			x += seg + gap
		row += 1
		y += spacing


static func _draw_pattern_ticks(ci: Control, rect: Rect2) -> void:
	var col := Color(0.45, 0.58, 0.38, 0.30)
	var spacing := 13.0
	var row := 0
	var y := rect.position.y + 5.0
	while y < rect.end.y - 2.0:
		var x := rect.position.x + 5.0 + (spacing * 0.5 if row % 2 == 1 else 0.0)
		while x < rect.end.x - 3.0:
			ci.draw_line(Vector2(x, y), Vector2(x + 3.5, y - 3.5), col, 1.0)
			x += spacing
		row += 1
		y += spacing


static func _draw_diagonal_hatch(ci: Control, rect: Rect2, spacing: float, alpha: float, base: Color, opposite: bool = false) -> void:
	var w := rect.size.x
	var h := rect.size.y
	if w <= 2.0 or h <= 2.0 or spacing <= 0.0:
		return
	var col := _alpha(base, alpha)
	var x0 := rect.position.x
	var y0 := rect.position.y
	if not opposite:
		# Rectes de pendent +1: v = u + k.
		var k := -h + spacing
		while k < w:
			var lo := maxf(0.0, -k)
			var hi := minf(w, h - k)
			if hi > lo + 1.0:
				ci.draw_line(Vector2(x0 + lo, y0 + lo + k), Vector2(x0 + hi, y0 + hi + k), col, 1.0)
			k += spacing
	else:
		# Rectes de pendent -1: v = k - u.
		var k := spacing
		while k < w + h:
			var lo := maxf(0.0, k - h)
			var hi := minf(w, k)
			if hi > lo + 1.0:
				ci.draw_line(Vector2(x0 + lo, y0 + k - lo), Vector2(x0 + hi, y0 + k - hi), col, 1.0)
			k += spacing


# --- Icones de punts d'interès ---------------------------------------------------

const POI_ICONS := [
	"hospital", "church", "town_hall", "motel", "market", "house", "factory",
	"plaza", "beach", "camp", "tent", "lighthouse", "anchor", "shipwreck",
	"tower", "arena", "gate", "palace", "bank", "bunker",
]


static func has_poi_icon(icon: String) -> bool:
	return POI_ICONS.has(icon)


static func _ip(center: Vector2, s: float, x: float, y: float) -> Vector2:
	return center + Vector2(x, y) * (s / 8.0)


static func _ipoly(ci: Control, center: Vector2, s: float, pts: Array, color: Color, w: float, closed: bool = false) -> void:
	var packed := PackedVector2Array()
	for pt in pts:
		packed.append(_ip(center, s, float(pt.x), float(pt.y)))
	if closed and packed.size() > 0:
		packed.append(packed[0])
	ci.draw_polyline(packed, color, w, true)


## Dibuixa una icona vectorial senzilla (16 px) centrada a `center`.
static func draw_poi_icon(ci: Control, icon: String, center: Vector2, size: float, color: Color) -> void:
	if icon.is_empty() or not has_poi_icon(icon):
		return
	var s := size * 0.5
	var w := 1.5
	match icon:
		"hospital":
			ci.draw_rect(Rect2(center - Vector2(s * 0.82, s * 0.82), Vector2(s * 1.64, s * 1.64)), color, false, w)
			ci.draw_line(_ip(center, s, 0, -5), _ip(center, s, 0, 5), color, w + 0.3)
			ci.draw_line(_ip(center, s, -5, 0), _ip(center, s, 5, 0), color, w + 0.3)
		"church":
			_ipoly(ci, center, s, [Vector2(-8, 3), Vector2(-8, -1), Vector2(0, -7), Vector2(8, -1), Vector2(8, 3)], color, w, true)
			ci.draw_line(_ip(center, s, 0, -7), _ip(center, s, 0, -10), color, w)
			ci.draw_line(_ip(center, s, -3, -8.5), _ip(center, s, 3, -8.5), color, w)
		"town_hall":
			_ipoly(ci, center, s, [Vector2(-8, -1), Vector2(0, -7), Vector2(8, -1)], color, w, true)
			for x in [-5.0, 0.0, 5.0]:
				ci.draw_line(_ip(center, s, x, 0), _ip(center, s, x, 5.5), color, w)
			ci.draw_line(_ip(center, s, -7, 6), _ip(center, s, 7, 6), color, w)
		"motel":
			ci.draw_line(_ip(center, s, -7, -4), _ip(center, s, -7, 5), color, w)
			ci.draw_line(_ip(center, s, -6, 1), _ip(center, s, 7, 1), color, w)
			ci.draw_line(_ip(center, s, 7, 1), _ip(center, s, 7, 5), color, w)
			ci.draw_line(_ip(center, s, -6, 5), _ip(center, s, -6, 1), color, w)
			ci.draw_rect(Rect2(_ip(center, s, -5, -1.5), Vector2(s * 0.75, s * 0.55)), color, false, w * 0.85)
		"market":
			_ipoly(ci, center, s, [Vector2(-8, -1), Vector2(-6, -6), Vector2(6, -6), Vector2(8, -1)], color, w, true)
			for x in [-3.0, 0.0, 3.0]:
				ci.draw_line(_ip(center, s, x, -5.2), _ip(center, s, x * 1.1, -1.4), color, w * 0.8)
			ci.draw_line(_ip(center, s, -7, 3), _ip(center, s, 7, 3), color, w)
			ci.draw_line(_ip(center, s, -6, 3), _ip(center, s, -6, 6.5), color, w)
			ci.draw_line(_ip(center, s, 6, 3), _ip(center, s, 6, 6.5), color, w)
		"house":
			_ipoly(ci, center, s, [Vector2(-8, 0), Vector2(0, -6), Vector2(8, 0)], color, w)
			_ipoly(ci, center, s, [Vector2(-6, 0), Vector2(-6, 6.5), Vector2(6, 6.5), Vector2(6, 0)], color, w)
			ci.draw_rect(Rect2(_ip(center, s, -2, 1.5), Vector2(s * 0.5, s * 0.62)), color, false, w * 0.85)
		"factory":
			ci.draw_line(_ip(center, s, -8, 6.5), _ip(center, s, 8, 6.5), color, w)
			_ipoly(ci, center, s, [Vector2(-8, 6.5), Vector2(-8, -1), Vector2(-3, -5.5), Vector2(-3, -1),
				Vector2(2, -5.5), Vector2(2, -1), Vector2(7, -5.5), Vector2(7, 6.5)], color, w)
			ci.draw_line(_ip(center, s, -1.5, -1), _ip(center, s, -1.5, -7), color, w)
			ci.draw_line(_ip(center, s, -1.5, -7), _ip(center, s, 0.8, -7), color, w)
			ci.draw_line(_ip(center, s, 0.8, -7), _ip(center, s, 0.8, -2.5), color, w * 0.8)
		"plaza":
			_ipoly(ci, center, s, [Vector2(0, -7), Vector2(7, 0), Vector2(0, 7), Vector2(-7, 0)], color, w, true)
			ci.draw_arc(center, s * 0.35, 0.0, TAU, 18, color, w, true)
		"beach":
			ci.draw_arc(_ip(center, s, 3, -4), s * 0.28, 0.0, TAU, 16, color, w, true)
			for y in [1.5, 5.0]:
				_ipoly(ci, center, s, [Vector2(-8, y), Vector2(-5, y - 2), Vector2(-2, y), Vector2(1, y - 2),
					Vector2(4, y), Vector2(7, y - 2)], color, w)
		"camp", "tent":
			_ipoly(ci, center, s, [Vector2(-8, 6.5), Vector2(0, -6), Vector2(8, 6.5)], color, w, true)
			_ipoly(ci, center, s, [Vector2(-2.2, 6.5), Vector2(0, 0.5), Vector2(2.2, 6.5)], color, w * 0.9)
		"lighthouse":
			_ipoly(ci, center, s, [Vector2(-4.5, 7), Vector2(-2.5, -2), Vector2(2.5, -2), Vector2(4.5, 7)], color, w, true)
			ci.draw_rect(Rect2(_ip(center, s, -3.2, -6.5), Vector2(s * 0.8, s * 0.55)), color, false, w)
			ci.draw_line(_ip(center, s, 0, -6.5), _ip(center, s, 0, -9), color, w)
			ci.draw_line(_ip(center, s, -4, -5), _ip(center, s, -8, -7), color, w * 0.9)
			ci.draw_line(_ip(center, s, 4, -5), _ip(center, s, 8, -7), color, w * 0.9)
		"anchor":
			ci.draw_arc(_ip(center, s, 0, -5.5), s * 0.3, 0.0, TAU, 16, color, w, true)
			ci.draw_line(_ip(center, s, 0, -3.5), _ip(center, s, 0, 6.5), color, w)
			ci.draw_line(_ip(center, s, -4, -0.5), _ip(center, s, 4, -0.5), color, w)
			_ipoly(ci, center, s, [Vector2(-6.5, 1), Vector2(-5, 5), Vector2(0, 7), Vector2(5, 5), Vector2(6.5, 1)], color, w)
		"shipwreck":
			_ipoly(ci, center, s, [Vector2(-8, 1.5), Vector2(-5, 5.5), Vector2(5, 5.5), Vector2(8, 1.5)], color, w, true)
			ci.draw_line(_ip(center, s, 0, 1.5), _ip(center, s, -2, -7), color, w)
			_ipoly(ci, center, s, [Vector2(-1.5, -5), Vector2(4.5, -1), Vector2(-0.5, -0.5)], color, w, true)
			_ipoly(ci, center, s, [Vector2(-8, 7.5), Vector2(-4, 6.5), Vector2(0, 7.5), Vector2(4, 6.5), Vector2(8, 7.5)], color, w * 0.8)
		"tower":
			_ipoly(ci, center, s, [Vector2(-5, -2), Vector2(-5, -6.5), Vector2(-2.5, -6.5), Vector2(-2.5, -4),
				Vector2(0, -4), Vector2(0, -6.5), Vector2(2.5, -6.5), Vector2(2.5, -4), Vector2(5, -4),
				Vector2(5, -6.5), Vector2(5, -2)], color, w)
			_ipoly(ci, center, s, [Vector2(-5, -2), Vector2(-5, 7), Vector2(5, 7), Vector2(5, -2)], color, w)
			ci.draw_line(_ip(center, s, 0, 1), _ip(center, s, 0, 4.5), color, w)
		"arena":
			ci.draw_arc(center, s * 0.9, 0.0, TAU, 26, color, w, true)
			ci.draw_arc(center, s * 0.5, 0.0, TAU, 20, color, w, true)
		"gate":
			_ipoly(ci, center, s, [Vector2(-6.5, 7), Vector2(-6.5, -1), Vector2(-4, -5), Vector2(0, -7),
				Vector2(4, -5), Vector2(6.5, -1), Vector2(6.5, 7)], color, w)
			_ipoly(ci, center, s, [Vector2(-2.6, 7), Vector2(-2.6, 0), Vector2(-1.5, -2.5), Vector2(0, -3.5),
				Vector2(1.5, -2.5), Vector2(2.6, 0), Vector2(2.6, 7)], color, w * 0.9)
		"palace":
			ci.draw_arc(_ip(center, s, 0, -2), s * 0.42, PI, TAU, 14, color, w, true)
			ci.draw_line(_ip(center, s, -8, -1.8), _ip(center, s, 8, -1.8), color, w)
			for x in [-7.0, -3.0, 3.0, 7.0]:
				ci.draw_line(_ip(center, s, x, -1.5), _ip(center, s, x, 6), color, w * 0.9)
			ci.draw_line(_ip(center, s, -8, 6.5), _ip(center, s, 8, 6.5), color, w)
		"bank":
			ci.draw_arc(center, s * 0.88, 0.0, TAU, 26, color, w, true)
			_ipoly(ci, center, s, [Vector2(0, -4.5), Vector2(4.5, 0), Vector2(0, 4.5), Vector2(-4.5, 0)], color, w, true)
		"bunker":
			ci.draw_arc(_ip(center, s, 0, 2.5), s * 0.72, PI, TAU, 18, color, w, true)
			ci.draw_line(_ip(center, s, -6, 2.5), _ip(center, s, 6, 2.5), color, w)
			ci.draw_rect(Rect2(_ip(center, s, 1, 2.5), Vector2(s * 0.4, s * 0.5)), color, false, w * 0.85)
			ci.draw_line(_ip(center, s, -4, 2.5), _ip(center, s, -4, -1.5), color, w * 0.85)
		_:
			ci.draw_arc(center, s * 0.6, 0.0, TAU, 16, color, w, true)
