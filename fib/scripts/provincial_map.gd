class_name ProvincialMap
extends Control
## Mapes **provincial** i **global** de FIB, en 2D art decó: els llocs, l'estat de cada un
## (descobert, actual, seleccionat o per descobrir) i **un sol camí**: el que va d'on és el jugador
## al lloc assenyalat o triat. Així el mapa queda net per moltes províncies que hi hagi.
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
const HIT_RADIUS := 40.0
const NODE_RADIUS := 21.0
## Amb més nodes que aquests, el medalló s'encongeix fins a la mida petita.
const CROWDED_FROM := 9
const NODE_RADIUS_SMALL := 12.0
const UNKNOWN_SIZE := 6.0
const LABEL_SIZE := 14
## Camí: fletxa de la corba (part de la distància), píxels de cada ratlla i del seu buit, i velocitat.
const PATH_BEND := 0.16
const PATH_DASH := 9.0
const PATH_GAP := 7.0
const PATH_SPEED := 16.0
const PATH_REDRAW := 0.05
const TOP_MARGIN := 66.0
const BOTTOM_MARGIN := 54.0

## Cert al mapa global. Buit de província: la del lloc seleccionat.
var _global := false
## Cert si s'hi va amb vehicle: el camí es compta en quilòmetres.
var by_road := false
## Cert si s'hi veu avançar un viatge (`TravelMarker`): sense llegenda, etiqueta del camí ni «ETS AQUÍ».
var travelling := false
## Llocs on hi ha un objectiu de la missió seguida. Només es marquen al provincial i si ja es coneixen.
var objectives: Array[StringName] = []
var _discovered: Dictionary = {}
var _current_location: StringName = &""
var _selected_location: StringName = &""
var _hovered_location: StringName = &""
var _path_phase := 0.0
var _since_draw := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	if not mouse_exited.is_connected(_on_mouse_exited):
		mouse_exited.connect(_on_mouse_exited)


## Actualitza l'estat que es dibuixa. No muta `GameState`.
func set_state(current_location: StringName, discovered: Dictionary,
		selected_location: StringName = &"", global_view := false) -> void:
	_global = global_view
	_current_location = current_location if ProvincialMapDataScript.has_location(current_location) else &""
	_discovered = discovered.duplicate(true)
	if ProvincialMapDataScript.has_location(selected_location):
		_selected_location = selected_location
	queue_redraw()


## Fa avançar les ratlles del camí. Només redibuixa quan n'hi ha un de visible.
func _process(delta: float) -> void:
	if not is_visible_in_tree() or GameSettings.access[&"reduced_motion"] or travel_path().is_empty():
		return
	_path_phase = fposmod(_path_phase + delta * PATH_SPEED, PATH_DASH + PATH_GAP)
	_since_draw += delta
	if _since_draw >= PATH_REDRAW:
		_since_draw = 0.0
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
	if not _global:
		return ProvincialMapDataScript.locations_in(shown_province())
	var out := ProvincialMapDataScript.capitals()
	# Durant un viatge, les dues puntes hi són encara que no siguin cap capital.
	if travelling:
		for id: StringName in [_current_location, _selected_location]:
			if ProvincialMapDataScript.is_far(id) and not id in out:
				out.append(id)
	return out


## Cert si aquí hi ha un objectiu i es pot ensenyar.
func has_objective(location_id: StringName) -> bool:
	return not _global and not travelling and location_id in objectives and _is_discovered(location_id)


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
		return Backdrop.global_point(size, ProvincialMapDataScript.global_point(location_id))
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


func node_radius() -> float:
	var extra := shown_locations().size() - CROWDED_FROM
	return NODE_RADIUS if extra <= 0 else maxf(NODE_RADIUS_SMALL, NODE_RADIUS - float(extra))


## Node que representa un lloc en aquesta vista (`ProvincialMapData.global_node()` al mapa global).
func _node_of(location_id: StringName) -> StringName:
	if not _global or (travelling and ProvincialMapDataScript.is_far(location_id)):
		return location_id
	return ProvincialMapDataScript.global_node(location_id)


## Camí que es dibuixa: `{from, to, label}`, o buit si no n'hi ha cap. Mana el lloc que s'assenyala.
func travel_path() -> Dictionary:
	if _current_location == &"":
		return {}
	var from := _node_of(_current_location)
	for target: StringName in [_hovered_location, _selected_location]:
		if target == &"" or target == from or not _is_discovered(target):
			continue
		if from in shown_locations() and target in shown_locations():
			return {"from": from, "to": target, "label": TravelInfo.path_label(_current_location, target, by_road)}
	return {}


## Lloc per a cada nom sense que en tapi cap altre ni cap node: a sota, a sobre, a la dreta o a
## l'esquerra. `sizes` és la mida de cada text; qui no hi cap es queda sense nom (`Rect2()`).
static func layout_labels(points: Array, sizes: Array, radius: float, view: Vector2) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var frame := Rect2(Vector2(10.0, 10.0), view - Vector2(20.0, 20.0))
	var pad := radius + 5.0
	for i in points.size():
		var p: Vector2 = points[i]
		var box: Vector2 = sizes[i]
		var found := Rect2()
		for corner: Vector2 in [Vector2(-box.x * 0.5, pad), Vector2(-box.x * 0.5, -pad - box.y),
				Vector2(pad, -box.y * 0.5), Vector2(-pad - box.x, -box.y * 0.5)]:
			var rect := Rect2(p + corner, box)
			var free := frame.encloses(rect) and not out.any(func(o: Rect2) -> bool: return o.intersects(rect))
			for other: Vector2 in points:
				free = free and (other == p or not rect.grow(radius).has_point(other))
			if free:
				found = rect
				break
		out.append(found)
	return out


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
	_draw_path()
	_draw_nodes(font)
	_draw_path_badge(font)
	_draw_header_and_legend(view, font)


## Camí d'on és el jugador al lloc triat: corba de ratlles que avancen cap al destí.
func _draw_path() -> void:
	var path := travel_path()
	if path.is_empty():
		return
	var points := _path_points(path)
	draw_polyline(points, Color(INK.r, INK.g, INK.b, 0.9), 6.0, true)
	var travelled := -_path_phase
	for i in points.size() - 1:
		travelled += points[i].distance_to(points[i + 1])
		if fposmod(travelled, PATH_DASH + PATH_GAP) < PATH_DASH:
			draw_line(points[i], points[i + 1], GOLD_BRIGHT, 2.6, true)


## Punts del camí que es dibuixa, o buit si no n'hi ha cap.
func path_points() -> PackedVector2Array:
	var path := travel_path()
	return PackedVector2Array() if path.is_empty() else _path_points(path)


## Punts de la corba, a un parell de píxels l'un de l'altre. Sempre es corba cap amunt, lluny dels noms.
func _path_points(path: Dictionary) -> PackedVector2Array:
	var a := location_screen_pos(path["from"])
	var b := location_screen_pos(path["to"])
	var way := (b - a).normalized()
	a += way * node_radius()
	b -= way * node_radius()
	var bend := way.orthogonal() * a.distance_to(b) * PATH_BEND
	var ctrl := (a + b) * 0.5 + (bend if bend.y < 0.0 else -bend) * 2.0
	var out := PackedVector2Array()
	var steps := maxi(8, int(a.distance_to(b) / 2.0))
	for i in steps + 1:
		var t := float(i) / float(steps)
		out.append(a.lerp(ctrl, t).lerp(ctrl.lerp(b, t), t))
	return out


func _draw_path_badge(font: Font) -> void:
	var path := travel_path()
	if font == null or path.is_empty() or travelling:
		return
	var text := String(path["label"])
	var points := _path_points(path)
	var pos := points[points.size() / 2]
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	var box := Rect2(pos - Vector2(width * 0.5 + 9.0, 11.0), Vector2(width + 18.0, 22.0))
	draw_rect(box, Color(0.035, 0.032, 0.028, 0.96), true)
	draw_rect(box, GOLD_BRIGHT, false, 1.2)
	draw_string(font, box.position + Vector2(9.0, 15.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, GOLD_BRIGHT)


## Els llocs descoberts porten medalló i nom. Els altres són una marca petita, i només diuen com es
## diuen quan s'hi passa per sobre o es trien.
func _draw_nodes(font: Font) -> void:
	var radius := node_radius()
	var here := _node_of(_current_location) if _current_location != &"" and not travelling else &""
	var points: Array = []
	var sizes: Array = []
	var texts: Array[String] = []
	# Primer els importants: si algun nom no hi cap, que sigui el d'un altre.
	var order := shown_locations()
	order.sort_custom(func(a: StringName, b: StringName) -> bool: return _rank(a, here) > _rank(b, here))
	for location_id in order:
		var focus := location_id in [_selected_location, _hovered_location]
		var text := ProvincialMapDataScript.display_name(location_id) if _is_discovered(location_id) or focus else ""
		points.append(location_screen_pos(location_id))
		texts.append(text)
		sizes.append(Vector2.ZERO if text.is_empty() or font == null else
			Vector2(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, LABEL_SIZE).x + 6.0, 32.0 if location_id == here or has_objective(location_id) else 18.0))
	var labels := layout_labels(points, sizes, radius, size)
	for i in order.size():
		var location_id := order[i]
		_draw_node(location_id, points[i], radius, location_id == here)
		if texts[i].is_empty() or labels[i].size == Vector2.ZERO:
			continue
		var selected := location_id == _selected_location
		var top := labels[i].position + Vector2(labels[i].size.x * 0.5, 9.0)
		_draw_center_text(font, texts[i], top, LABEL_SIZE,
			GOLD_BRIGHT if selected else (TEXT_SOFT if _is_discovered(location_id) else TEXT_MUTED))
		if location_id == here:
			_draw_center_text(font, "ETS AQUÍ", top + Vector2(0.0, 15.0), 10, GOLD)
		elif has_objective(location_id):
			_draw_center_text(font, "OBJECTIU", top + Vector2(0.0, 15.0), 10, GOLD_BRIGHT)


func _rank(location_id: StringName, here: StringName) -> int:
	return int(location_id == _selected_location) * 8 + int(location_id == _hovered_location) * 4 \
		+ int(location_id == here or has_objective(location_id)) * 2 + int(_is_discovered(location_id))


func _draw_node(location_id: StringName, p: Vector2, radius: float, is_current: bool) -> void:
	var selected := _selected_location == location_id
	var hovered := _hovered_location == location_id
	var d := UNKNOWN_SIZE
	if not _is_discovered(location_id):
		if selected or hovered:
			draw_arc(p, UNKNOWN_SIZE + 6.0, 0.0, TAU, 24, GOLD_DIM, 1.4)
		draw_polyline(_diamond(p, d, true), GOLD_DIM if selected or hovered else TEXT_MUTED, 1.3, true)
		return
	if selected:
		draw_circle(p, radius + 9.0, Color(GOLD.r, GOLD.g, GOLD.b, 0.14))
	if is_current:
		draw_arc(p, radius + 6.0, 0.0, TAU, 32, GOLD_BRIGHT, 2.2)
	if has_objective(location_id):
		# Quatre puntes al voltant del medalló: es distingeixen per la forma, no només pel color.
		for way: Vector2 in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
			way = way.normalized()
			var tip := p + way * (radius + 3.0)
			var side := way.orthogonal() * 5.0
			draw_colored_polygon(PackedVector2Array([tip, tip + way * 8.0 + side, tip + way * 8.0 - side]), GOLD_BRIGHT)
	draw_circle(p, radius, NODE_FILL)
	draw_arc(p, radius, 0.0, TAU, 28, GOLD_BRIGHT if selected or hovered else GOLD, 2.4 if selected else 1.8)
	draw_colored_polygon(_diamond(p, radius * 0.43, false), GOLD_BRIGHT if selected else GOLD)


func _diamond(p: Vector2, d: float, closed: bool) -> PackedVector2Array:
	var out := PackedVector2Array([p + Vector2(0, -d), p + Vector2(d, 0), p + Vector2(0, d), p + Vector2(-d, 0)])
	if closed:
		out.append(out[0])
	return out


func _draw_header_and_legend(view: Vector2, font: Font) -> void:
	var title := "PENÍNSULA IBÈRICA"
	var subtitle := "MAPA GLOBAL · Els altres llocs són al PROVINCIAL"
	if not _global:
		var province: Dictionary = ProvincialMapDataScript.PROVINCES[shown_province()]
		title = String(province["name"]).to_upper()
		subtitle = "MAPA PROVINCIAL · %s" % province["subtitle"]
	if font != null:
		draw_string(font, Vector2(22.0, 34.0), title,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 18, GOLD)
		draw_string(font, Vector2(22.0, 51.0), subtitle,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 11, GOLD_DIM)
	var legend := "◆ Descobert   ◇ Per descobrir   ┄ Camí fins al lloc triat"
	if font != null and not travelling:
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
