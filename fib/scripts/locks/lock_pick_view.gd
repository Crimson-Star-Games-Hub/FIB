class_name LockPickView
extends Control
## Dibuix del bombí tallat pel mig: carcassa, pitons amb la seva molla, línia de
## tall i ganzúa. Només pinta l'estat d'un `LockPickPuzzle`; no decideix res.

const VIEW_SIZE := Vector2(760, 380)
const PIN_WIDTH := 34.0
const PIN_GAP := 84.0
## Recorregut, en píxels, d'un pitó.
const TRAVEL := 120.0
const SHEAR_Y := 190.0
const CHAMBER_TOP := 34.0
const KEYWAY_Y := 330.0
const DRIVER_LENGTH := 48.0
const SPRING_TURNS := 7
const TREMBLE := 1.8
## Quant gira (es desplaça) el bombí amb cada pitó fixat.
const PLUG_SHIFT := 1.6
const OPEN_SHIFT := 26.0

const HOUSING := Color(0.20, 0.17, 0.12)
const HOUSING_EDGE := Color(0.33, 0.27, 0.16)
const PLUG := Color(0.50, 0.38, 0.16)
const PLUG_EDGE := Color(0.72, 0.56, 0.25)
const CHAMBER := Color(0.035, 0.032, 0.03)
const DRIVER := Color(0.60, 0.62, 0.64)
const KEY_PIN := Color(0.86, 0.62, 0.24)
const SPRING := Color(0.48, 0.47, 0.44)
const PICK := Color(0.78, 0.80, 0.82)
const WRENCH := Color(0.42, 0.44, 0.47)

var puzzle: LockPickPuzzle = null
## 0..1 mentre el bombí acaba de girar.
var opening := 0.0


func _init() -> void:
	custom_minimum_size = VIEW_SIZE
	mouse_filter = Control.MOUSE_FILTER_PASS


## Pitó que hi ha sota el punter.
func pin_at(x: float) -> int:
	return clampi(roundi((x - _pin_x(0)) / PIN_GAP), 0, puzzle.cuts.size() - 1)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and puzzle != null:
		puzzle.move_to(pin_at((event as InputEventMouseMotion).position.x))


func _pin_x(pin: int) -> float:
	return VIEW_SIZE.x * 0.5 + (float(pin) - float(puzzle.cuts.size() - 1) * 0.5) * PIN_GAP


func _draw() -> void:
	if puzzle == null:
		return
	var shift := PLUG_SHIFT * puzzle.fixed_count() + OPEN_SHIFT * opening
	_metal(Rect2(60, 14, VIEW_SIZE.x - 120, SHEAR_Y - 14), HOUSING, HOUSING_EDGE)
	_metal(Rect2(60 + shift, SHEAR_Y, VIEW_SIZE.x - 120, 164), PLUG, PLUG_EDGE)
	draw_rect(Rect2(60 + shift, KEYWAY_Y - 8, VIEW_SIZE.x - 120, 26), CHAMBER)
	for pin in puzzle.cuts.size():
		_draw_pin(pin, shift)
	_draw_shear_line()
	_draw_tools(shift)


## Planxa amb una mica de volum: degradat vertical, cantells i ratllades.
func _metal(rect: Rect2, base: Color, edge: Color) -> void:
	var top := base.lightened(0.10)
	var bottom := base.darkened(0.35)
	draw_polygon(
		[rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)],
		[top, top, bottom, bottom])
	for i in 9:
		var y := rect.position.y + rect.size.y * (0.08 + 0.1 * i)
		var x := rect.position.x + float((i * 137) % 90)
		draw_line(Vector2(x, y), Vector2(x + 120 + (i * 53) % 200, y + 1.0), Color(edge, 0.16), 1.0)
	draw_rect(rect, edge, false, 1.5)


func _draw_pin(pin: int, shift: float) -> void:
	var x := _pin_x(pin)
	var half := PIN_WIDTH * 0.5
	draw_rect(Rect2(x - half - 3, CHAMBER_TOP, PIN_WIDTH + 6, SHEAR_Y - CHAMBER_TOP), CHAMBER)
	draw_rect(Rect2(x - half - 3 + shift, SHEAR_Y, PIN_WIDTH + 6, KEYWAY_Y - SHEAR_Y), CHAMBER)
	var cut_y := SHEAR_Y + (puzzle.cuts[pin] - puzzle.heights[pin]) * TRAVEL
	# El que frega tremola: es veu sense haver de mirar cap color.
	if puzzle.lifting and pin == puzzle.current and pin == puzzle.binding() \
			and not GameSettings.access[&"reduced_motion"]:
		x += randf_range(-TREMBLE, TREMBLE)
	var driver_top := cut_y - DRIVER_LENGTH
	_draw_spring(x, driver_top)
	_barrel(Rect2(x - half, driver_top, PIN_WIDTH, DRIVER_LENGTH - 1.5), DRIVER)
	var key_x := x + (shift if puzzle.fixed[pin] else 0.0)
	var tip := _tip_y(pin)
	_barrel(Rect2(key_x - half, cut_y + 1.5, PIN_WIDTH, tip - 12.0 - cut_y - 1.5), KEY_PIN)
	draw_polygon([Vector2(key_x - half, tip - 12.0), Vector2(key_x + half, tip - 12.0),
		Vector2(key_x + 5, tip), Vector2(key_x - 5, tip)], [KEY_PIN.darkened(0.25)])
	if puzzle.fixed[pin]:
		_diamond(Vector2(_pin_x(pin), 24), 6.0, MenuStyle.GOLD)


## Punta de baix del pitó. En repòs, totes són a la mateixa alçada.
func _tip_y(pin: int) -> float:
	return KEYWAY_Y - puzzle.heights[pin] * TRAVEL


func _draw_spring(x: float, bottom: float) -> void:
	var points: PackedVector2Array = []
	for i in SPRING_TURNS * 2 + 1:
		points.append(Vector2(x + (11.0 if i % 2 == 0 else -11.0),
			lerpf(CHAMBER_TOP + 3, bottom - 2, float(i) / (SPRING_TURNS * 2))))
	draw_polyline(points, SPRING, 2.0, true)


## Cilindre de metall vist de costat.
func _barrel(rect: Rect2, color: Color) -> void:
	draw_rect(rect, color.darkened(0.45))
	draw_rect(Rect2(rect.position.x + 4, rect.position.y, rect.size.x - 11, rect.size.y), color.darkened(0.12))
	draw_rect(Rect2(rect.position.x + 9, rect.position.y, 6, rect.size.y), color.lightened(0.25))


## Línia de tall i franja on s'ha de deixar anar el pitó.
func _draw_shear_line() -> void:
	var margin := puzzle.tolerance * TRAVEL
	draw_rect(Rect2(60, SHEAR_Y - margin, VIEW_SIZE.x - 120, margin * 2.0), Color(MenuStyle.BRIGHT, 0.13))
	draw_line(Vector2(46, SHEAR_Y), Vector2(VIEW_SIZE.x - 46, SHEAR_Y), MenuStyle.GOLD, 2.0)
	for x: float in [46.0, VIEW_SIZE.x - 46.0]:
		_diamond(Vector2(x, SHEAR_Y), 5.0, MenuStyle.GOLD)


func _draw_tools(shift: float) -> void:
	# Tensor: es va inclinant a mesura que el bombí cedeix.
	var lean := shift * 0.6
	draw_polyline([Vector2(0, 366 + lean), Vector2(58, 366 + lean * 0.5), Vector2(66 + shift, 340),
		Vector2(104 + shift, 340)], WRENCH, 9.0, true)
	if opening > 0.0:
		return
	var tip := Vector2(_pin_x(puzzle.current), _tip_y(puzzle.current) + 3.0)
	var shaft := maxf(tip.y + 10.0, KEYWAY_Y + 5.0) if tip.y > KEYWAY_Y - 24.0 else KEYWAY_Y + 5.0
	var color := PICK.lerp(Color(0.85, 0.32, 0.18), clampf(puzzle.wear, 0.0, 1.0))
	draw_polyline([Vector2(-6, KEYWAY_Y + 14), Vector2(tip.x - 46, shaft), Vector2(tip.x - 14, shaft), tip],
		color.darkened(0.4), 8.0, true)
	draw_polyline([Vector2(-6, KEYWAY_Y + 13), Vector2(tip.x - 46, shaft - 1), Vector2(tip.x - 14, shaft - 1), tip],
		color, 4.0, true)


func _diamond(at: Vector2, r: float, color: Color) -> void:
	draw_polygon([at + Vector2(0, -r), at + Vector2(r, 0), at + Vector2(0, r), at + Vector2(-r, 0)], [color])
