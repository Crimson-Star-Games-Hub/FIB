extends RefCounted
## Fons dels mapes provincial i global (`provincial_map.gd`): marc, terra, mar i costa.

const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const LAND := Color(0.075, 0.067, 0.055)
const SEA := Color(0.035, 0.070, 0.082)
const SEA_LINE := Color(0.22, 0.36, 0.38, 0.35)
const RELIEF := Color(0.32, 0.26, 0.13, 0.16)
const GRID := Color(0.55, 0.43, 0.16, 0.06)
## Proporció (ample / alt) de la península i marges on s'encaixa.
const PENINSULA_RATIO := 1.27
const MARGIN := Vector2(40.0, 34.0)
## Contorn de la península, de 0 a 1, des de Finisterre i en sentit horari.
const COAST := [
	Vector2(0.02, 0.09), Vector2(0.10, 0.01), Vector2(0.19, 0.03), Vector2(0.29, 0.03), Vector2(0.44, 0.04),
	Vector2(0.60, 0.06), Vector2(0.70, 0.13), Vector2(0.79, 0.14), Vector2(0.87, 0.17), Vector2(0.985, 0.18),
	Vector2(0.98, 0.24), Vector2(0.91, 0.32), Vector2(0.82, 0.36), Vector2(0.78, 0.41), Vector2(0.71, 0.55),
	Vector2(0.75, 0.65), Vector2(0.70, 0.70), Vector2(0.68, 0.79), Vector2(0.60, 0.85), Vector2(0.57, 0.90),
	Vector2(0.46, 0.91), Vector2(0.39, 0.915), Vector2(0.32, 0.985), Vector2(0.25, 0.92), Vector2(0.20, 0.85),
	Vector2(0.05, 0.87), Vector2(0.055, 0.69), Vector2(0.01, 0.64), Vector2(0.05, 0.49), Vector2(0.06, 0.33), Vector2(0.05, 0.22),
]
## Serralades del mapa global: [inici, final].
const RANGES := [
	[Vector2(0.22, 0.09), Vector2(0.56, 0.11)], [Vector2(0.64, 0.15), Vector2(0.93, 0.21)], [Vector2(0.55, 0.22), Vector2(0.66, 0.44)],
	[Vector2(0.28, 0.44), Vector2(0.50, 0.34)], [Vector2(0.24, 0.73), Vector2(0.52, 0.70)], [Vector2(0.40, 0.89), Vector2(0.62, 0.79)],
]


static func global_rect(view: Vector2) -> Rect2:
	var h := maxf(1.0, view.y - MARGIN.y * 2.0)
	var w := minf(h * PENINSULA_RATIO, view.x - MARGIN.x * 2.0)
	h = w / PENINSULA_RATIO
	return Rect2((view - Vector2(w, h)) * 0.5, Vector2(w, h))


static func global_point(view: Vector2, at: Vector2) -> Vector2:
	var r := global_rect(view)
	return r.position + at * r.size


static func frame(on: CanvasItem, view: Vector2) -> void:
	var r := Rect2(Vector2(8.0, 8.0), view - Vector2(16.0, 16.0))
	for i in range(1, 4):
		var x := view.x * float(i) / 4.0
		on.draw_line(Vector2(x, 14.0), Vector2(x, view.y - 14.0), GRID, 1.0)
	for i in range(1, 3):
		var y := view.y * float(i) / 3.0
		on.draw_line(Vector2(14.0, y), Vector2(view.x - 14.0, y), GRID, 1.0)
	on.draw_rect(r, GOLD_DIM, false, 1.5)
	for c: Vector2 in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
		on.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -4), c + Vector2(4, 0), c + Vector2(0, 4), c + Vector2(-4, 0)]), GOLD_DIM)
	var compass := Vector2(view.x - 34.0, 34.0)
	on.draw_arc(compass, 12.0, 0.0, TAU, 20, GOLD_DIM, 1.2)
	on.draw_colored_polygon(PackedVector2Array([compass + Vector2(0, -17), compass + Vector2(4, 2), compass + Vector2(-4, 2)]), GOLD)


## Una província: tot terra o, si té costa, amb el mar a llevant.
static func province(on: CanvasItem, view: Vector2, coast: bool) -> void:
	on.draw_rect(Rect2(Vector2(8.0, 8.0), view - Vector2(16.0, 16.0)), LAND, true)
	for i in 3:
		on.draw_arc(Vector2(view.x * (0.26 + float(i) * 0.08), view.y * 0.70), 90.0 + float(i) * 42.0, PI * 1.05, PI * 1.95, 28, RELIEF, 1.0)
	if not coast:
		for i in 3:
			on.draw_arc(Vector2(view.x * (0.72 + float(i) * 0.06), view.y * 0.40), 70.0 + float(i) * 36.0, PI * 1.05, PI * 1.95, 28, RELIEF, 1.0)
		return
	var x := view.x * 0.885
	var sea := PackedVector2Array([
		Vector2(x, 10.0), Vector2(x + 14.0, view.y * 0.24), Vector2(x - 10.0, view.y * 0.45), Vector2(x + 8.0, view.y * 0.68),
		Vector2(x - 4.0, view.y - 10.0), Vector2(view.x - 10.0, view.y - 10.0), Vector2(view.x - 10.0, 10.0),
	])
	on.draw_colored_polygon(sea, SEA)
	for i in 4:
		on.draw_line(sea[i], sea[i + 1], Color(GOLD_DIM, 0.55), 1.4)
	for i in 4:
		_wave(on, Vector2(x + 24.0 + float(i % 2) * 8.0, view.y * (0.24 + float(i) * 0.16)))


## La península, amb el mar al voltant i França al nord-est.
static func peninsula(on: CanvasItem, view: Vector2) -> void:
	on.draw_rect(Rect2(Vector2(8.0, 8.0), view - Vector2(16.0, 16.0)), SEA, true)
	var land := PackedVector2Array()
	for at: Vector2 in COAST:
		land.append(global_point(view, at))
	var north := PackedVector2Array([land[5], Vector2(land[5].x - 14.0, 9.0), Vector2(land[9].x + 30.0, 9.0), land[9], land[8], land[7], land[6]])
	on.draw_colored_polygon(north, Color(LAND, 0.6))
	on.draw_colored_polygon(land, LAND)
	for i in 6:
		_wave(on, global_point(view, [Vector2(1.10, 0.45), Vector2(0.92, 0.62), Vector2(0.86, 0.88), Vector2(-0.14, 0.30), Vector2(-0.20, 0.66), Vector2(0.08, 1.0)][i]))
	for r: Array in RANGES:
		var a := global_point(view, r[0])
		var b := global_point(view, r[1])
		for i in 7:
			var p := a.lerp(b, float(i) / 6.0) + Vector2(0.0, 3.0 if i % 2 == 0 else -3.0)
			on.draw_polyline(PackedVector2Array([p + Vector2(-7, 4), p + Vector2(0, -5), p + Vector2(7, 4)]), Color(GOLD_DIM, 0.35), 1.2, true)
	land.append(land[0])
	on.draw_polyline(land, Color(GOLD_DIM, 0.8), 1.6, true)


static func _wave(on: CanvasItem, at: Vector2) -> void:
	on.draw_arc(at, 12.0, PI * 0.15, PI * 0.85, 8, SEA_LINE, 1.2)
	on.draw_arc(at + Vector2(26.0, 8.0), 9.0, PI * 0.15, PI * 0.85, 8, SEA_LINE, 1.0)
