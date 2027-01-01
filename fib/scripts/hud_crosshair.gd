class_name HudCrosshair
extends Control
## Punt de mira i marca d'impacte, dibuixats al centre exacte de la pantalla.
##
## Ha d'ignorar el ratolí: amb el cursor capturat Godot el fixa al centre, i un
## control que el rebés blocaria la mirada de la càmera.

const DOT := Color(0.98, 0.94, 0.84)
const EDGE := Color(0, 0, 0, 0.55)
const HIT := Color(1.0, 0.97, 0.9)
const CRITICAL := Color(1.0, 0.72, 0.2)
const HIT_TIME := 0.35
## Punt vermell dels visors oberts: nucli clar, perquè es distingeixi per la
## brillantor i no només pel color.
const REFLEX := Color(1.0, 0.16, 0.08)
const REFLEX_CORE := Color(1.0, 0.86, 0.78)
const REFLEX_RING := 21.0

## Els posa `ScopeView`: amb una mira de tub mana la retícula i no aquest punt.
static var scoped := false
static var reflex := false

var _hit := 0.0
var _critical := false
var _shown := Vector2i.ZERO


func _init() -> void:
	name = "PuntDeMira"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_CENTER)


## Quatre traços en diagonal: s'ha tocat el blanc (més grans si és un crític).
func show_hit(critical: bool) -> void:
	_critical = critical
	_hit = 1.0
	queue_redraw()


func _process(delta: float) -> void:
	var look := Vector2i(int(scoped), int(reflex))
	if look != _shown:
		_shown = look
		queue_redraw()
	if _hit <= 0.0:
		return
	_hit = maxf(0.0, _hit - delta / HIT_TIME)
	queue_redraw()


func _draw() -> void:
	if reflex:
		draw_circle(Vector2.ZERO, 7.0, Color(REFLEX, 0.22), true, -1.0, true)
		draw_circle(Vector2.ZERO, 3.4, REFLEX, true, -1.0, true)
		draw_circle(Vector2.ZERO, 1.5, REFLEX_CORE, true, -1.0, true)
		draw_arc(Vector2.ZERO, REFLEX_RING, 0.0, TAU, 48, Color(REFLEX, 0.75), 1.6, true)
	elif not scoped:
		draw_circle(Vector2.ZERO, 3.2, EDGE, true, -1.0, true)
		draw_circle(Vector2.ZERO, 1.8, DOT, true, -1.0, true)
	if _hit <= 0.0:
		return
	var color := Color(CRITICAL if _critical else HIT, _hit)
	var near := 7.0
	var far := near + (11.0 if _critical else 7.0)
	for angle in [0.25, 0.75, 1.25, 1.75]:
		var way := Vector2.from_angle(angle * PI)
		draw_line(way * near, way * far, Color(EDGE, EDGE.a * _hit), 4.0, true)
		draw_line(way * near, way * far, color, 2.0, true)
