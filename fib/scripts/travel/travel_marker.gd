class_name TravelMarker
extends Control
## Viatger que avança pel camí de `ProvincialMap`. S'hi posa a sobre i hi dibuixa el tros ja fet, qui viatja
## i la fosca de la nit.

const ROAD := Color(1.0, 0.86, 0.48)
const INK := Color(0.04, 0.04, 0.05)
const NIGHT := Color(0.0, 0.01, 0.05, 0.42)
const ROAD_WIDTH := 4.0
const DISC := 23.0
## Escala del dibuix de qui viatja.
const FIGURE := 1.35

var kind := Journey.VEHICLE
## Punt del camí, de 0 a 1.
var at := 0.0:
	set(value):
		at = value
		queue_redraw()
var night := 0.0:
	set(value):
		night = value
		queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(NIGHT, NIGHT.a * night), true)
	var points: PackedVector2Array = (get_parent() as ProvincialMap).path_points()
	if points.size() < 2:
		return
	var here := at * (points.size() - 1)
	var last := mini(int(here), points.size() - 2)
	var pos := points[last].lerp(points[last + 1], here - last)
	var done := points.slice(0, last + 1)
	done.append(pos)
	draw_polyline(done, ROAD, ROAD_WIDTH, true)
	draw_circle(pos, DISC, INK)
	draw_arc(pos, DISC, 0.0, TAU, 32, ROAD, 2.0, true)
	draw_set_transform(pos, 0.0, Vector2(-FIGURE if points[-1].x < points[0].x else FIGURE, FIGURE))
	if kind == Journey.WALK:
		_draw_walker()
	elif kind == Journey.TRAIN:
		_draw_train()
	else:
		_draw_car(kind == Journey.CARAVAN)
	draw_set_transform(Vector2.ZERO)


## De perfil i mirant a la dreta: el camió de la caravana porta caixa, i el cotxe, cabina al mig.
func _draw_car(truck: bool) -> void:
	draw_rect(Rect2(-11.0, -2.0, 22.0, 6.0), ROAD)
	if truck:
		draw_rect(Rect2(-11.0, -8.0, 14.0, 7.0), ROAD)
		draw_rect(Rect2(5.0, -6.0, 5.0, 5.0), ROAD)
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(-7, -2), Vector2(-4, -7), Vector2(3, -7), Vector2(7, -2)]), ROAD)
	for x: float in [-6.5, 6.5]:
		draw_circle(Vector2(x, 4.5), 3.4, INK)
		draw_circle(Vector2(x, 4.5), 2.3, ROAD)


## Cotxe de tren de perfil: caixa llarga amb finestres, coberta i dos parells de rodes sobre la via.
func _draw_train() -> void:
	draw_rect(Rect2(-13.0, -8.0, 26.0, 11.0), ROAD)
	draw_rect(Rect2(-12.0, -10.0, 24.0, 1.4), ROAD)
	for i in 5:
		draw_rect(Rect2(-11.2 + i * 4.8, -6.2, 3.2, 3.6), INK)
	for x: float in [-9.0, -4.8, 4.8, 9.0]:
		draw_circle(Vector2(x, 4.4), 2.0, ROAD)
	draw_line(Vector2(-15.0, 7.4), Vector2(15.0, 7.4), ROAD, 1.4, true)


func _draw_walker() -> void:
	draw_circle(Vector2(1.0, -7.5), 2.8, ROAD)
	for line: Array in [[Vector2(1, -5), Vector2(0, 2)], [Vector2(0, 2), Vector2(4, 9)], [Vector2(0, 2), Vector2(-4, 9)],
			[Vector2(1, -3), Vector2(5, 1)], [Vector2(1, -3), Vector2(-4, 0)]]:
		draw_line(line[0], line[1], ROAD, 2.2, true)
