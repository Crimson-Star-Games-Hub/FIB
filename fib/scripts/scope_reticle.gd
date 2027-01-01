class_name ScopeReticle
extends Control
## Retícula de cada mira, els augments triats i el telèmetre. Ho dibuixa tot amb
## línies perquè quedi nítid a qualsevol resolució.

const INK := Color(0.02, 0.02, 0.02, 0.95)
const GLOW := Color(1.0, 0.28, 0.16)
const PHOSPHOR := Color(0.01, 0.10, 0.03, 0.95)
const DIGITAL := Color(0.94, 0.97, 1.0)
const SHADE := Color(0, 0, 0, 0.55)
## Radi del cercle de la mira, en parts de l'alçada (com `radius` del shader).
const RADIUS := 0.47
const FONT_SIZE := 26

var optic: StringName = &"":
	set(value):
		if optic != value:
			optic = value
			queue_redraw()
## Índex dins dels augments de la mira.
var step := 0:
	set(value):
		if step != value:
			step = value
			queue_redraw()
## Metres fins al que hi ha al centre; 0 = res a l'abast.
var distance := 0:
	set(value):
		if distance != value:
			distance = value
			queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)


func _draw() -> void:
	var info := WeaponOptics.spec(optic)
	if info.is_empty():
		return
	var c := size * 0.5
	var r := size.y * RADIUS
	match info["reticle"]:
		&"creu": _cross(c, r, INK, 0.16)
		&"creu_llum": _lit_cross(c, r)
		&"mil": _mil(c, r)
		&"pso": _pso(c, r)
		&"digital": _digital(c, r)
	_readout(c, r, info)


func _line(a: Vector2, b: Vector2, color: Color, width: float) -> void:
	draw_line(a, b, color, width, true)


## Creu fina al mig i gruixuda cap a la vora; `gap` és la part fina.
func _cross(c: Vector2, r: float, color: Color, gap: float) -> void:
	for way in [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN]:
		_line(c + way * r * gap, c + way * r, color, 5.0)
	_line(c + Vector2.LEFT * r * gap, c + Vector2.RIGHT * r * gap, color, 1.6)
	_line(c + Vector2.UP * r, c + Vector2.DOWN * r * gap, color, 1.6)


func _lit_cross(c: Vector2, r: float) -> void:
	for way in [Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN]:
		_line(c + way * r * 0.30, c + way * r, PHOSPHOR, 4.0)
		_line(c + way * r * 0.03, c + way * r * 0.30, PHOSPHOR, 1.6)
	draw_circle(c, 4.2, PHOSPHOR, true, -1.0, true)
	draw_circle(c, 2.4, GLOW, true, -1.0, true)


func _mil(c: Vector2, r: float) -> void:
	_cross(c, r, INK, 0.62)
	for k in range(1, 6):
		var at := r * 0.11 * k
		var half := r * (0.020 if k % 2 == 1 else 0.032)
		for way in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			var side: Vector2 = way.orthogonal() * half
			_line(c + way * at - side, c + way * at + side, INK, 1.6)
	draw_circle(c, 2.6, GLOW, true, -1.0, true)


## La de la PSO-1: fletxes, escala de deriva i corba per mesurar una persona.
func _pso(c: Vector2, r: float) -> void:
	for k in range(4):
		var tip := c + Vector2(0, r * 0.115 * k)
		var s := r * (0.040 if k == 0 else 0.028)
		draw_polyline(PackedVector2Array([tip + Vector2(-s, s), tip, tip + Vector2(s, s)]), INK, 2.4, true)
	for side in [-1.0, 1.0]:
		for k in range(1, 11):
			var x: float = r * (0.06 + 0.040 * k) * side
			var h := r * (0.040 if k % 5 == 0 else 0.022)
			_line(c + Vector2(x, 0), c + Vector2(x, h), INK, 1.6)
		_line(c + Vector2(side * r * 0.10, 0), c + Vector2(side * r * 0.46, 0), INK, 1.6)
	var origin := c + Vector2(-r * 0.62, r * 0.52)
	_line(origin, origin + Vector2(r * 0.46, 0), INK, 1.8)
	var curve := PackedVector2Array()
	for k in range(25):
		var t := k / 24.0
		curve.append(origin + Vector2(r * 0.46 * t, -r * 0.17 / (1.0 + 4.0 * t)))
	draw_polyline(curve, INK, 1.8, true)
	for k in range(5):
		var t := k / 4.0
		var foot := curve[k * 6]
		_line(foot, foot + Vector2(0, -r * 0.018), INK, 1.4)
		_text(foot + Vector2(0, -r * 0.030), ["2", "4", "6", "8", "10"][k], INK, roundi(r * 0.034), Color.TRANSPARENT)


func _digital(c: Vector2, r: float) -> void:
	var s := r * 0.13
	for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var at: Vector2 = c + corner * s
		for arm in [Vector2(-corner.x, 0), Vector2(0, -corner.y)]:
			_line(at, at + arm * s * 0.42, SHADE, 4.0)
			_line(at, at + arm * s * 0.42, DIGITAL, 1.8)
	for way in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		_line(c + way * 5.0, c + way * r * 0.055, SHADE, 4.0)
		_line(c + way * 5.0, c + way * r * 0.055, DIGITAL, 1.8)
	draw_circle(c, 1.6, DIGITAL, true, -1.0, true)


## Augments a baix a la dreta (al mig hi ha el fil de la creu), amb el triat marcat, i els metres a la dreta de la creu.
func _readout(c: Vector2, r: float, info: Dictionary) -> void:
	var steps: Array = info["zooms"]
	var gap := 62.0
	var y := c.y + r * 0.66
	for i in range(steps.size()):
		var x := c.x + r * 0.14 + i * gap
		var on := i == step or steps.size() == 1
		_text(Vector2(x, y), "×%d" % roundi(steps[i]), Color(DIGITAL, 1.0 if on else 0.5), FONT_SIZE, SHADE)
		if on and steps.size() > 1:
			_line(Vector2(x - 16, y + 9), Vector2(x + 16, y + 9), SHADE, 5.0)
			_line(Vector2(x - 16, y + 9), Vector2(x + 16, y + 9), DIGITAL, 2.0)
	if bool(info.get("rangefinder", false)):
		_text(c + Vector2(r * 0.40, r * 0.22), "%d m" % distance if distance > 0 else "--- m", GLOW.lightened(0.25),
			FONT_SIZE, SHADE)


func _text(at: Vector2, text: String, color: Color, font_size: int, outline: Color) -> void:
	var font := MenuStyle.STRONG_FONT
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var where := at - Vector2(width * 0.5, 0)
	if outline.a > 0.0:
		draw_string_outline(font, where, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 6, outline)
	draw_string(font, where, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
