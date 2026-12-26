class_name DamageIndicator
extends Control
## Arc vermell que indica d'on ve el mal. L'angle 0 és al davant del jugador i
## els positius van cap a la dreta; es dibuixa al voltant del punt de mira i
## s'esvaeix en menys d'un segon.

const DURATION := 0.9
const ARC_HALF_ANGLE := 0.26
const RADIUS_FACTOR := 0.18
const WIDTH := 5.0

var _angle := 0.0
var _intensity := 0.0
var _timer := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	set_process(true)


func show_damage(angle: float, intensity := 1.0) -> void:
	_angle = angle
	_intensity = clampf(intensity, 0.2, 1.0)
	_timer = DURATION
	visible = true
	queue_redraw()


func _process(delta: float) -> void:
	if _timer <= 0.0:
		return
	_timer -= delta
	if _timer <= 0.0:
		visible = false
		queue_redraw()
		return
	queue_redraw()


func _draw() -> void:
	if _timer <= 0.0 or size.x <= 1.0:
		return
	var fade := clampf(_timer / DURATION, 0.0, 1.0)
	var center := size * 0.5
	var radius := minf(size.x, size.y) * RADIUS_FACTOR
	var start := -PI * 0.5 + _angle - ARC_HALF_ANGLE
	var end := -PI * 0.5 + _angle + ARC_HALF_ANGLE
	var color := Color(0.95, 0.22, 0.16, 0.85 * fade * _intensity)
	draw_arc(center, radius, start, end, 20, color, WIDTH, true)
	draw_arc(center, radius + 4.0, start, end, 20, Color(color.r, color.g, color.b, color.a * 0.35), 2.0, true)
