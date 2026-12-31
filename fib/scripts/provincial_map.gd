class_name ProvincialMap
extends Control
## Mapes **provincial** i **global** de FIB, en 2D art decó: els llocs, les rutes que els
## uneixen i l'estat de cada un (descobert, actual, seleccionat o per descobrir).
## El provincial mostra la província del lloc seleccionat; el global, la península amb la
## capital de cada província. El dibuix de fons és a `map_backdrop.gd`.
##
## Només s'encarrega del dibuix i de la selecció amb ratolí. L'estat persistent
## viu a `GameState` i el viatge el resol `MapScreen` amb `ProvincialMapData`.

signal location_selected(location_id: StringName)

const ProvincialMapDataScript := preload("res://scripts/provincial_map_data.gd")
const Backdrop := preload("res://scripts/map_backdrop.gd")
const GOLD := Color(0.83, 0.65, 0.25)
const GOLD_BRIGHT := Color(1.0, 0.86, 0.48)
const GOLD_DIM := Color(0.55, 0.43, 0.16)
const INK := Color(0.04, 0.04, 0.05)
const TEXT_SOFT := Color(0.9, 0.85, 0.75)
const TEXT_MUTED := Color(0.50, 0.47, 0.40)
const NODE_FILL := Color(0.10, 0.085, 0.06, 0.98)
const NODE_LOCKED := Color(0.065, 0.063, 0.06, 0.96)
const HIT_RADIUS := 40.0
const NODE_RADIUS := 21.0
const TOP_MARGIN := 66.0
const BOTTOM_MARGIN := 54.0

## Cert al mapa global. Buit de província: la del lloc seleccionat.
var _global := false
var _discovered: Dictionary = {}
var _routes: Dictionary = {}
var _current_location: StringName = &""
var _selected_location: StringName = &""
var _hovered_location: StringName = &""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	if not mouse_exited.is_connected(_on_mouse_exited):
		mouse_exited.connect(_on_mouse_exited)


## Actualitza l'estat que es dibuixa. No muta `GameState`.
func set_state(current_location: StringName, discovered: Dictionary,
		unlocked_routes: Dictionary, selected_location: StringName = &"", global_view := false) -> void:
	_global = global_view
	_current_location = current_location if ProvincialMapDataScript.has_location(current_location) else &""
	_discovered = discovered.duplicate(true)
	_routes = unlocked_routes.duplicate(true)
	if ProvincialMapDataScript.has_location(selected_location):
		_selected_location = selected_location
	queue_redraw()


func selected_location() -> StringName:
	return _selected_location


## Província que es dibuixa: la del lloc seleccionat o, si no n'hi ha, la d'on és el jugador.
func shown_province() -> StringName:
	for id: StringName in [_selected_location, _current_location, ProvincialMapDataScript.STARTING_LOCATION]:
		if ProvincialMapDataScript.has_location(id):
			return ProvincialMapDataScript.province_of(id)
	return &""


func shown_locations() -> Array[StringName]:
	return ProvincialMapDataScript.capitals() if _global else ProvincialMapDataScript.locations_in(shown_province())


func _on_mouse_exited() -> void:
	if _hovered_location != &"":
		_hovered_location = &""
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var hovered := location_at((event as InputEventMouseMotion).position)
		if hovered != _hovered_location:
			_hovered_location = hovered
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND \
				if hovered != &"" else Control.CURSOR_ARROW
			queue_redraw()
	elif event is InputEventMouseButton and event.pressed \
			and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var clicked := location_at((event as InputEventMouseButton).position)
		if clicked != &"":
			_selected_location = clicked
			queue_redraw()
			location_selected.emit(clicked)
			accept_event()


# --- Geometria ----------------------------------------------------------------

func _map_area() -> Rect2:
	var w := maxf(1.0, size.x - 104.0)
	var h := maxf(1.0, size.y - TOP_MARGIN - BOTTOM_MARGIN)
	return Rect2(52.0, TOP_MARGIN, w, h)


## Posició a pantalla del centre d'una ubicació.
func location_screen_pos(location_id: StringName) -> Vector2:
	var data := ProvincialMapDataScript.location(location_id)
	if data.is_empty():
		return Vector2.ZERO
	if _global:
		var province: Dictionary = ProvincialMapDataScript.PROVINCES[ProvincialMapDataScript.province_of(location_id)]
		return Backdrop.global_point(size, Vector2(province["x"], province["y"]))
	var area := _map_area()
	return area.position + Vector2(
		float(data.get("x", 0.5)) * area.size.x,
		float(data.get("y", 0.5)) * area.size.y)


## Ubicació sota un punt de pantalla (buit si no n'hi ha cap).
func location_at(point: Vector2) -> StringName:
	var best := &""
	var best_dist := HIT_RADIUS * HIT_RADIUS
	for location_id in shown_locations():
		var p := location_screen_pos(location_id)
		var d := point.distance_squared_to(p)
		if d <= best_dist:
			best_dist = d
			best = location_id
	return best


func _is_discovered(location_id: StringName) -> bool:
	return bool(_discovered.get(String(location_id), false))


func _route_open(route: Dictionary) -> bool:
	return bool(_routes.get(String(route.get("id", "")), false))


# --- Dibuix -------------------------------------------------------------------

func _draw() -> void:
	var view := size
	if view.x < 20.0 or view.y < 20.0:
		return
	var font := get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, view), Color(0.018, 0.017, 0.016, 1.0), true)
	if _global:
		Backdrop.peninsula(self, view)
	else:
		Backdrop.province(self, view, bool(ProvincialMapDataScript.PROVINCES[shown_province()]["coast"]))
	Backdrop.frame(self, view)
	if font != null:
		_draw_center_text(font, "N", Vector2(view.x - 34.0, 60.0), 10, GOLD_DIM)
	_draw_routes(font)
	_draw_nodes(font)
	_draw_header_and_legend(view, font)


func _draw_routes(font: Font) -> void:
	for route in ProvincialMapDataScript.ROUTES:
		var a: StringName = StringName(route.get("a", &""))
		var b: StringName = StringName(route.get("b", &""))
		if ProvincialMapDataScript.is_global_route(route) != _global or (not _global and not a in shown_locations()):
			continue
		var pa := location_screen_pos(a)
		var pb := location_screen_pos(b)
		var route_id := StringName(route.get("id", &""))
		var open := _route_open(route)
		var involves_selected := _selected_location == a or _selected_location == b
		var ctrl := _route_control(pa, pb, route_id)
		var points := _bezier_points(pa, pb, ctrl, 28)
		if open:
			_draw_polyline(points, Color(INK.r, INK.g, INK.b, 0.9), 5.0)
			var color := GOLD_BRIGHT if involves_selected else GOLD
			_draw_polyline(points, color, 2.6 if involves_selected else 2.0)
			# Petites fletxes/diamants al llarg de la ruta oberta.
			for t in [0.30, 0.70]:
				var p := _bezier_point(pa, pb, ctrl, float(t))
				draw_circle(p, 2.4, GOLD_BRIGHT if involves_selected else GOLD)
		else:
			_draw_dashed_polyline(points, Color(0.42, 0.38, 0.30, 0.55), 1.4)
		# Etiqueta de cost al punt mig de la corba.
		var mid := _bezier_point(pa, pb, ctrl, 0.5)
		var cost := int(route.get("cost", 0))
		var text := _cost_label(cost)
		_draw_route_badge(font, mid, text, open, open and involves_selected)


func _route_control(pa: Vector2, pb: Vector2, route_id: StringName) -> Vector2:
	var mid := (pa + pb) * 0.5
	if route_id == &"naufragi_camp_vandals":
		# La ruta directa passa per sota de les etiquetes dels nodes.
		return mid + Vector2(0.0, 170.0)
	if route_id == &"ciudad_caos_granada":
		# El cost queda per sobre dels dos nodes, que són a prop.
		return mid + Vector2(-30.0, -110.0)
	if route_id == &"ciudad_caos_zaragoza":
		# Passa per terra i sense tapar els noms.
		return mid + Vector2(-120.0, 0.0)
	if route_id == &"ciudad_caos_puerto_hundido":
		return mid + Vector2(230.0, 20.0)
	if route_id == &"ciudad_caos_m_zero":
		return mid + Vector2(-14.0, 14.0)
	if route_id == &"puerto_hundido_barcelona":
		return mid + Vector2(60.0, 40.0)
	if route_id == &"zaragoza_barcelona":
		return mid + Vector2(0.0, -50.0)
	if route_id == &"raso_naufragi":
		return mid + Vector2(0.0, -14.0)
	if route_id == &"raso_camp_vandals":
		return mid + Vector2(0.0, 14.0)
	return mid


func _bezier_point(pa: Vector2, pb: Vector2, ctrl: Vector2, t: float) -> Vector2:
	var u := 1.0 - t
	return pa * (u * u) + ctrl * (2.0 * u * t) + pb * (t * t)


func _bezier_points(pa: Vector2, pb: Vector2, ctrl: Vector2, steps: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in range(steps + 1):
		out.append(_bezier_point(pa, pb, ctrl, float(i) / float(steps)))
	return out


func _draw_polyline(points: PackedVector2Array, color: Color, width: float) -> void:
	if points.size() < 2:
		return
	draw_polyline(points, color, width, true)


func _draw_dashed_polyline(points: PackedVector2Array, color: Color, width: float) -> void:
	for i in range(0, points.size() - 1, 2):
		draw_line(points[i], points[i + 1], color, width, true)


func _cost_label(cost: int) -> String:
	return "1 ració" if cost == 1 else "%d racions" % cost


func _draw_route_badge(font: Font, pos: Vector2, text: String, open: bool,
		highlight: bool) -> void:
	if font == null:
		return
	var fsize := 11
	var ts := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize)
	var box := Rect2(pos - Vector2(ts.x * 0.5 + 9.0, 10.0), Vector2(ts.x + 18.0, 20.0))
	draw_rect(box, Color(0.035, 0.032, 0.028, 0.95), true)
	draw_rect(box, GOLD_BRIGHT if highlight else (GOLD if open else GOLD_DIM), false, 1.2)
	var color := GOLD_BRIGHT if highlight else (GOLD if open else TEXT_MUTED)
	draw_string(font, Vector2(box.position.x + 9.0, box.position.y + 14.0), text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, color)


func _draw_nodes(font: Font) -> void:
	for location_id in shown_locations():
		var data := ProvincialMapDataScript.location(location_id)
		if data.is_empty():
			continue
		var p := location_screen_pos(location_id)
		var discovered := _is_discovered(location_id)
		# Al mapa global, la capital representa tota la seva província.
		var is_current := _current_location == location_id or (_global and _current_location != &""
			and ProvincialMapDataScript.province_of(_current_location) == ProvincialMapDataScript.province_of(location_id))
		var selected := _selected_location == location_id
		var hovered := _hovered_location == location_id
		if selected:
			draw_circle(p, NODE_RADIUS + 10.0, Color(GOLD.r, GOLD.g, GOLD.b, 0.14))
		if is_current:
			draw_arc(p, NODE_RADIUS + 7.0, 0.0, TAU, 32, GOLD_BRIGHT, 2.2)
		# Medalló del node.
		var fill := NODE_FILL if discovered else NODE_LOCKED
		draw_circle(p, NODE_RADIUS, fill)
		var ring := GOLD_BRIGHT if selected else (GOLD if (discovered or hovered) else TEXT_MUTED)
		draw_arc(p, NODE_RADIUS, 0.0, TAU, 28, ring, 2.4 if selected else 1.8)
		# Rombe interior art decó.
		var d := 9.0
		var diamond := PackedVector2Array([
			p + Vector2(0, -d), p + Vector2(d, 0), p + Vector2(0, d), p + Vector2(-d, 0),
		])
		if discovered:
			draw_colored_polygon(diamond, GOLD_BRIGHT if selected else GOLD)
		else:
			draw_polyline(PackedVector2Array([diamond[0], diamond[1], diamond[2], diamond[3], diamond[0]]),
				TEXT_MUTED, 1.4, true)
		# Nom de la ubicació.
		var label := String(data.get("name", ""))
		var color := (GOLD_BRIGHT if selected else (TEXT_SOFT if discovered else TEXT_MUTED))
		var fsize := 15 if selected else 14
		_draw_center_text(font, label, p + Vector2(0.0, NODE_RADIUS + 20.0), fsize, color)
		# Estat curt a sota.
		var status := "ETS AQUÍ" if is_current else ("Descobert" if discovered else "Per descobrir")
		var status_color := GOLD if is_current else (GOLD_DIM if discovered else TEXT_MUTED)
		_draw_center_text(font, status, p + Vector2(0.0, NODE_RADIUS + 36.0), 10, status_color)


func _draw_header_and_legend(view: Vector2, font: Font) -> void:
	var title := "PENÍNSULA IBÈRICA"
	var subtitle := "MAPA GLOBAL · Cada ciutat és el centre d'una província"
	if not _global:
		var province: Dictionary = ProvincialMapDataScript.PROVINCES[shown_province()]
		title = String(province["name"]).to_upper()
		subtitle = "MAPA PROVINCIAL · %s" % province["subtitle"]
	if font != null:
		draw_string(font, Vector2(22.0, 34.0), title,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GOLD)
		draw_string(font, Vector2(22.0, 51.0), subtitle,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 11, GOLD_DIM)
	var legend := "◆ Descobert   ◇ Per descobrir   ━ Ruta oberta   ┄ Ruta per obrir"
	if font != null:
		draw_string(font, Vector2(22.0, view.y - 20.0), legend,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 11, TEXT_MUTED)


func _draw_center_text(font: Font, text: String, center: Vector2, fsize: int,
		color: Color) -> void:
	if font == null or text.is_empty():
		return
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
	var pos := Vector2(center.x - width * 0.5, center.y + float(fsize) * 0.35)
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, 4, INK)
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, color)
