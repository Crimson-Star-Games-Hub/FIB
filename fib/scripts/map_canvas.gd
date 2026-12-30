extends Control
## Plànol 2D del mapa local (`MapScreen`).
##
## Dibuixa una vista art decó de la zona activa en un canvas centrat al jugador:
## fons amb graella i vinyeta, zones estilades segons el seu `kind` (sales,
## passadissos, edificis, carrers, places, aigua, runa...), parets amb gruix,
## escales amb graons, rosa dels vents, barra d'escala, etiquetes que no es
## solapen, marcadors d'objectiu i el marcador del jugador.
##
## En passar el ratolí per sobre d'una zona, aquesta es ressalta i apareix un
## requadre amb el nom i la descripció (`desc`) d'aquella zona o edifici.
##
## Interacció (Fase 2): arrossegar amb el botó esquerre desplaça la vista
## (`pan_by_screen`, `pan_active`/`manual_center`), la roda i `zoom_in()`/
## `zoom_out()` apropen o allunyen, `recenter()` torna a centrar en el jugador,
## clicar una zona o un marcador hi centra la vista i clicar una escala amb
## `to` emet `stairs_activated(stair)` perquè `MapScreen` canviï de planta.
##
## Contingut (Fase 3): icones art decó per als punts d'interès (`icon`), portes
## de sortida cap a altres escenes (`exits`) ressaltades amb el ratolí, silueta
## molt tènue de les plantes adjacents (`ghost_rooms`) i fil discontinu daurat
## del jugador a l'objectiu seguit de la mateixa planta (`_draw_objective_line`).

signal stairs_activated(stair: Dictionary)

const MapData := preload("res://scripts/map_data.gd")
const Style := preload("res://scripts/map_style.gd")
const Decor := preload("res://scripts/map_decor.gd")

const PAD := 44.0

# Zoom del plànol. `ZOOM_MIN` encaixa el mapa sencer (la vista completa de
# sempre); com més gran és el valor, més a prop queda el jugador. En obrir
# el mapa s'hi entra amb `TARGET_VIEW_HEIGHT` unitats de món visibles.
const ZOOM_MIN := 1.0
const ZOOM_MAX := 6.0
const ZOOM_STEP := 1.18
const TARGET_VIEW_HEIGHT := 56.0
# Per sota d'aquest zoom el centre torna suaument cap al centre del mapa.
const FOCUS_BLEND_ZOOM := 2.0

# Etiquetes: mida i separació mínima perquè no es toquin.
const LABEL_FONT_SIZE := 13
const LABEL_MARGIN := 6.0

# Interacció del ratolí: llindar per distingir un clic d'un arrossegament i
# radi de clic dels marcadors d'objectiu i de les portes de sortida.
const CLICK_DRAG_THRESHOLD := 5.0
const MARKER_HIT_RADIUS := 15.0
const EXIT_HIT_RADIUS := 14.0
const LABEL_ICON_SIZE := 15.0
const LABEL_ICON_GAP := 5.0

# Colors del plànol (Àlies local per comoditat).
const GOLD := Style.GOLD
const GOLD_BRIGHT := Style.GOLD_BRIGHT
const GOLD_DIM := Style.GOLD_DIM
const GOLD_FAINT := Style.GOLD_FAINT
const INK := Style.INK
const TEXT_SOFT := Style.TEXT_SOFT

var rooms: Array = []
## Edificis on no s'entra: silueta sense nom entre els carrers i els edificis.
var blocks: Array = []
var stairs: Array = []
var void_rect: Dictionary = {}
var void_label: String = "Vestíbul (buit)"
var floor: int = 0
var has_player := false
var player_xz := Vector2.ZERO
var player_yaw := 0.0
## Marcadors de waypoint a dibuixar: [{x, z, label, primary}].
var markers: Array = []
## Text de la planta a la cantonada del plànol (p. ex. "PLANTA BAIXA").
var floor_label := ""
# Centre del jugador (X, Z) que es vol tenir al mig quan hi ha zoom.
var focus_xz := Vector2.ZERO
# 0.0 = encara no calculat; es resol al primer dibuix amb la mida real.
var zoom := 0.0
var bounds_x0 := -34.0
var bounds_x1 := 34.0
var bounds_z0 := -33.0
var bounds_z1 := 28.0

## Zona que hi ha sota el ratolí (buit si cap) i si és una escala.
var hovered_room: Dictionary = {}
var hovered_is_stair := false
## Marcador d'objectiu sota el ratolí (buit si cap).
var hovered_marker: Dictionary = {}
## Portes de sortida cap a altres escenes: [{x, z, label, desc, ...}].
var exits: Array = []
## Sortida sota el ratolí (buit si cap).
var hovered_exit: Dictionary = {}
## Sales d'altres plantes adjacents per dibuixar en silueta molt tènue.
var ghost_rooms: Array = []
## Exploració (Fase 4): si és cert, només es dibuixen amb el seu estil i nom
## les zones de `discovered_rooms`; la resta surten en silueta amb «?».
var exploration_active := false
var discovered_rooms: Dictionary = {}
## Vista desplaçada manualment: si `pan_active` és cert, el centre és
## `manual_center` (fixat en arrossegar o clicar) en lloc del centre automàtic.
var pan_active := false
var manual_center := Vector2.ZERO
var _has_mouse := false
var _mouse_pos := Vector2.ZERO
var _press_active := false
var _dragging := false
var _press_pos := Vector2.ZERO
var _drag_last := Vector2.ZERO


func _ready() -> void:
	if not mouse_exited.is_connected(_on_mouse_exited):
		mouse_exited.connect(_on_mouse_exited)


func set_bounds(b: Dictionary) -> void:
	bounds_x0 = float(b.get("x0", -34.0))
	bounds_x1 = float(b.get("x1", 34.0))
	bounds_z0 = float(b.get("z0", -33.0))
	bounds_z1 = float(b.get("z1", 28.0))


## Torna a la vista inicial: a prop del jugador. Es crida en obrir el mapa.
func reset_view() -> void:
	zoom = 0.0
	pan_active = false
	manual_center = Vector2.ZERO
	_has_mouse = false
	_press_active = false
	_dragging = false
	hovered_room = {}
	hovered_is_stair = false
	hovered_marker = {}
	hovered_exit = {}
	_refresh_cursor()
	queue_redraw()


## Torna a centrar la vista segons l'estat automàtic (jugador o centre del
## mapa segons el zoom), mantenint el nivell de zoom actual.
func recenter() -> void:
	pan_active = false
	manual_center = Vector2.ZERO
	queue_redraw()


## Recalcula la zona sota el ratolí (després de canviar de planta o de sales).
func refresh_hover() -> void:
	_update_hover()


## Oblida la posició del ratolí (en canviar de pestanya o de planta).
func clear_hover_pointer() -> void:
	_has_mouse = false
	_press_active = false
	_dragging = false
	_set_hover({}, false)
	_set_hovered_marker({})
	_set_hovered_exit({})
	_refresh_cursor()


func _on_mouse_exited() -> void:
	_has_mouse = false
	_press_active = false
	_dragging = false
	_set_hover({}, false)
	_set_hovered_marker({})
	_set_hovered_exit({})
	_refresh_cursor()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var pos: Vector2 = event.position
		_mouse_pos = pos
		_has_mouse = true
		if _press_active:
			if not _dragging and pos.distance_to(_press_pos) >= CLICK_DRAG_THRESHOLD:
				_dragging = true
				_set_hover({}, false)
				_set_hovered_marker({})
				_refresh_cursor()
			if _dragging:
				var delta := pos - _drag_last
				_drag_last = pos
				pan_by_screen(delta)
				return
		_update_hover()
		return
	if not (event is InputEventMouseButton):
		return
	var mb := event as InputEventMouseButton
	if mb.button_index == MOUSE_BUTTON_LEFT:
		_mouse_pos = mb.position
		_has_mouse = true
		if mb.pressed:
			_press_active = true
			_dragging = false
			_press_pos = mb.position
			_drag_last = mb.position
		else:
			var was_click := _press_active and not _dragging
			_press_active = false
			_dragging = false
			_press_pos = Vector2.ZERO
			if was_click:
				_handle_click(mb.position)
			_update_hover()
			_refresh_cursor()
		return
	if not mb.pressed:
		return
	_mouse_pos = mb.position
	_has_mouse = true
	if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		zoom_out()
	elif mb.button_index == MOUSE_BUTTON_WHEEL_UP:
		zoom_in()


## Acció d'un clic net (sense arrossegar): centra la vista a l'objectiu, la
## zona o l'escala clicats, o demana el canvi de planta si és una escala.
func _handle_click(pos: Vector2) -> void:
	var marker := _marker_at_screen(pos)
	if not marker.is_empty():
		center_on_xz(float(marker.get("x", 0.0)), float(marker.get("z", 0.0)))
		return
	var exit := _exit_at_screen(pos)
	if not exit.is_empty():
		center_on_xz(float(exit.get("x", 0.0)), float(exit.get("z", 0.0)))
		return
	var hit := _zone_at_screen(pos)
	if hit.is_empty():
		return
	var zone: Dictionary = hit.get("room", {})
	if zone.is_empty():
		return
	if bool(hit.get("stair", false)) and zone.has("to"):
		stairs_activated.emit(zone)
		return
	center_on_xz(
		(float(zone.x0) + float(zone.x1)) * 0.5,
		(float(zone.z0) + float(zone.z1)) * 0.5)


## Desplaça la vista el delta de pantalla donat (positiu cap a la dreta/avall).
func pan_by_screen(delta_screen: Vector2) -> void:
	if delta_screen == Vector2.ZERO or size.x <= 0.0 or size.y <= 0.0:
		return
	var current_zoom := _current_zoom()
	var fit := _fit_scale(size)
	if fit <= 0.0:
		return
	var scale := fit * current_zoom
	var current := _center_for_view(size, current_zoom)
	var target := current - delta_screen / scale
	manual_center = _clamp_center(target, current_zoom, size)
	pan_active = true
	_update_hover()
	queue_redraw()


## Centra la vista en un punt del món (X, Z), subjecte als límits del mapa.
func center_on_xz(x: float, z: float) -> void:
	var current_zoom := _current_zoom()
	manual_center = _clamp_center(Vector2(x, z), current_zoom, size)
	pan_active = true
	_update_hover()
	queue_redraw()


## Centra la vista en un punt des de la llista de punts d'interès o una sortida:
## si el plànol és a la vista completa, hi apropa una mica per veure-hi detall.
func focus_on_xz(x: float, z: float) -> void:
	if _current_zoom() <= ZOOM_MIN + 0.01:
		_set_zoom(minf(ZOOM_MAX, 2.0))
	center_on_xz(x, z)


func zoom_in() -> void:
	_set_zoom(_current_zoom() * ZOOM_STEP)


func zoom_out() -> void:
	_set_zoom(_current_zoom() / ZOOM_STEP)


## Multiplica el zoom actual pel factor donat (0 el deixa igual).
func zoom_by(factor: float) -> void:
	if factor <= 0.0 or is_equal_approx(factor, 1.0):
		return
	_set_zoom(_current_zoom() * factor)


func _set_zoom(value: float) -> void:
	zoom = clampf(value, ZOOM_MIN, ZOOM_MAX)
	if pan_active:
		manual_center = _clamp_center(manual_center, zoom, size)
	_update_hover()
	queue_redraw()


func _current_zoom() -> float:
	if zoom <= 0.0:
		zoom = _default_zoom(size, _fit_scale(size))
	return clampf(zoom, ZOOM_MIN, ZOOM_MAX)


## Escala que encaixa tot el mapa dins de `view` amb el marge `PAD`.
func _fit_scale(view: Vector2) -> float:
	var w := bounds_x1 - bounds_x0
	var h := bounds_z1 - bounds_z0
	if w <= 0.0 or h <= 0.0 or view.x <= 0.0 or view.y <= 0.0:
		return 0.0
	var sx := (view.x - 2.0 * PAD) / w
	var sy := (view.y - 2.0 * PAD) / h
	return maxf(0.0, minf(sx, sy))


## Zoom inicial: només l'entorn immediat del jugador. En mapes petits, on
## veu el plànol sencer perquè ja no hi cap més detall.
func _default_zoom(view: Vector2, fit: float) -> float:
	if fit <= 0.0:
		return ZOOM_MIN
	var visible_height := view.y / fit
	return clampf(visible_height / TARGET_VIEW_HEIGHT, ZOOM_MIN, ZOOM_MAX)


## Centre del món que es mostra. A zoom 1 és el centre del mapa (la vista
## completa de sempre); a partir de `FOCUS_BLEND_ZOOM` és el jugador. Si la
## vista s'ha desplaçat a mà (`pan_active`), es respecta `manual_center`
## dins els límits del mapa.
func view_center_at(zoom_value: float) -> Vector2:
	return _center_for_view(size, zoom_value)


func _center_for_view(view: Vector2, zoom_value: float) -> Vector2:
	var center := Vector2.ZERO
	if pan_active:
		center = manual_center
	else:
		var bounds_center := Vector2(
			(bounds_x0 + bounds_x1) * 0.5,
			(bounds_z0 + bounds_z1) * 0.5)
		var target := focus_xz if has_player else bounds_center
		var span := maxf(0.0001, FOCUS_BLEND_ZOOM - ZOOM_MIN)
		var t := clampf((zoom_value - ZOOM_MIN) / span, 0.0, 1.0)
		center = bounds_center.lerp(target, t)
	return _clamp_center(center, zoom_value, view)


## Manté el centre dins el mapa: quan el plànol sencer hi cap, el centre queda
## fix al mig; amb zoom, el centre no pot sortir dels límits del món.
func _clamp_center(center: Vector2, zoom_value: float, view: Vector2) -> Vector2:
	var fit := _fit_scale(view)
	if fit <= 0.0 or view.x <= 0.0 or view.y <= 0.0:
		return center
	var scale := fit * clampf(zoom_value, ZOOM_MIN, ZOOM_MAX)
	if scale <= 0.0:
		return center
	var out := center
	var bounds_center_x := (bounds_x0 + bounds_x1) * 0.5
	var bounds_center_z := (bounds_z0 + bounds_z1) * 0.5
	var half_w := (view.x * 0.5) / scale
	var half_h := (view.y * 0.5) / scale
	var min_x := bounds_x0 + half_w
	var max_x := bounds_x1 - half_w
	if min_x >= max_x:
		out.x = bounds_center_x
	else:
		out.x = clampf(out.x, min_x, max_x)
	var min_z := bounds_z0 + half_h
	var max_z := bounds_z1 - half_h
	if min_z >= max_z:
		out.y = bounds_center_z
	else:
		out.y = clampf(out.y, min_z, max_z)
	return out


func _view_transform(view: Vector2, zoom_value: float) -> Dictionary:
	var fit := _fit_scale(view)
	if fit <= 0.0:
		return {}
	var scale := fit * zoom_value
	var center := _center_for_view(view, zoom_value)
	var off := view * 0.5 - Vector2(center.x - bounds_x0, center.y - bounds_z0) * scale
	return {"scale": scale, "off": off}


# --- Dibuix -------------------------------------------------------------------

func _draw() -> void:
	var view := size
	var current_zoom := _current_zoom()
	var tr := _view_transform(view, current_zoom)
	if tr.is_empty():
		return
	var scale: float = tr["scale"]
	var off: Vector2 = tr["off"]
	var view_rect := Rect2(Vector2.ZERO, view)

	draw_rect(view_rect, Style.CANVAS_BG, true)
	Decor.draw_grid(self, view_rect, scale, off, bounds_x0, bounds_x1, bounds_z0, bounds_z1)
	Decor.draw_vignette(self, view)

	# Silueta molt tènue de les plantes adjacents (per orientar-se).
	for g in ghost_rooms:
		if not (g is Dictionary):
			continue
		var grect := _rect(g, scale, off)
		if grect.intersects(view_rect):
			Decor.draw_room_shape(self, grect, Style.kind_style("ghost"), false)

	# Buit d'un espai de doble alçada (vestíbul de la mansió, atri...).
	if not void_rect.is_empty():
		var vrect := _rect(void_rect, scale, off)
		if vrect.intersects(view_rect):
			Decor.draw_room_shape(self, vrect, Style.kind_style("void"), false)

	var blocks_done := false
	for r in _ordered_rooms():
		if not blocks_done and Style.kind_layer(MapData.room_kind(r)) >= Style.BLOCK_LAYER:
			_draw_blocks(scale, off, view_rect)
			blocks_done = true
		var rrect := _rect(r, scale, off)
		if not rrect.intersects(view_rect):
			continue
		var kind := MapData.room_kind(r)
		var hovered: bool = not hovered_room.is_empty() and not hovered_is_stair \
			and hovered_room.get("name", "") == r.get("name", "")
		var style_kind := kind if _is_room_discovered(r) else "undiscovered"
		Decor.draw_room_shape(self, rrect, Style.kind_style(style_kind), hovered)
	if not blocks_done:
		_draw_blocks(scale, off, view_rect)
	for s in stairs:
		var srect := _rect(s, scale, off)
		if not srect.intersects(view_rect):
			continue
		var hovered: bool = hovered_is_stair \
			and hovered_room.get("label", "") == s.get("label", "") \
			and hovered_room.get("floor", -1) == s.get("floor", -2)
		Decor.draw_stair_shape(self, srect, hovered)

	# Fil discontinu del jugador a l'objectiu seguit (a sota de les etiquetes).
	_draw_objective_line(scale, off)

	# Les etiquetes es dibuixen al final i mai no se superposen: si una no
	# hi cap o xoca amb una altra, s'omet.
	for layout in compute_labels(scale, off, view):
		_draw_label(layout)

	_draw_exits(scale, off)
	_draw_markers(scale, off)

	if has_player:
		_draw_player(scale, off)

	Decor.draw_canvas_frame(self, view)
	Decor.draw_floor_badge(self, view, floor_label)
	Decor.draw_compass(self, view)
	Decor.draw_scale_bar(self, view, scale)
	_draw_hover_tooltip(view)


func _draw_blocks(scale: float, off: Vector2, view_rect: Rect2) -> void:
	for b: Dictionary in blocks:
		var rect := _rect(b, scale, off)
		if rect.intersects(view_rect):
			Decor.draw_room_shape(self, rect, Style.kind_style("block"), false)


func _draw_objective_line(scale: float, off: Vector2) -> void:
	if not has_player or markers.is_empty():
		return
	var target := _primary_marker()
	if target.is_empty():
		return
	var p0 := _to_screen(player_xz.x, player_xz.y, scale, off)
	var p1 := _to_screen(float(target.get("x", 0.0)), float(target.get("z", 0.0)), scale, off)
	var view_rect := Rect2(Vector2.ZERO, size)
	if not view_rect.has_point(p0) or not view_rect.has_point(p1):
		return
	var delta := p1 - p0
	var length := delta.length()
	if length < 26.0:
		return
	var dir := delta / length
	var dash := 9.0
	var gap := 6.0
	var t := 16.0
	while t < length - 13.0:
		var a := p0 + dir * t
		var b := p0 + dir * minf(t + dash, length - 13.0)
		draw_line(a, b, _alpha(GOLD, 0.62), 1.7, true)
		t += dash + gap
	# Petita punta de fletxa abans del marcador.
	var tip := p1 - dir * 14.0
	if length > 34.0:
		var side := Vector2(-dir.y, dir.x)
		draw_line(tip, tip - dir * 6.0 + side * 4.0, _alpha(GOLD, 0.75), 1.6, true)
		draw_line(tip, tip - dir * 6.0 - side * 4.0, _alpha(GOLD, 0.75), 1.6, true)


func _draw_exits(scale: float, off: Vector2) -> void:
	if exits.is_empty():
		return
	var view_rect := Rect2(Vector2.ZERO, size)
	for raw in exits:
		if not (raw is Dictionary):
			continue
		var exit: Dictionary = raw
		var pos := _to_screen(float(exit.get("x", 0.0)), float(exit.get("z", 0.0)), scale, off)
		if not view_rect.grow(10.0).has_point(pos):
			continue
		var hovered := not hovered_exit.is_empty() and _same_exit(exit, hovered_exit)
		draw_circle(pos, 10.0 if hovered else 9.0, Color(0.032, 0.03, 0.026, 0.93))
		var ring_col := GOLD_BRIGHT if hovered else _alpha(GOLD, 0.92)
		draw_arc(pos, 9.5, 0.0, TAU, 24, ring_col, 1.5, true)
		if hovered:
			draw_arc(pos, 13.0, 0.0, TAU, 26, _alpha(GOLD_BRIGHT, 0.75), 1.4, true)
		# Porta entreoberta amb fletxa de sortida.
		var door_col := GOLD_BRIGHT if hovered else GOLD
		draw_polyline(PackedVector2Array([
			pos + Vector2(-4.2, -4.2), pos + Vector2(0.8, -4.2),
			pos + Vector2(0.8, 4.2), pos + Vector2(-4.2, 4.2),
			pos + Vector2(-4.2, -4.2)]), door_col, 1.4, true)
		draw_line(pos + Vector2(1.2, 0.0), pos + Vector2(5.8, 0.0), door_col, 1.4, true)
		draw_line(pos + Vector2(3.8, -2.4), pos + Vector2(6.2, 0.0), door_col, 1.4, true)
		draw_line(pos + Vector2(3.8, 2.4), pos + Vector2(6.2, 0.0), door_col, 1.4, true)


func _to_screen(x: float, z: float, scale: float, off: Vector2) -> Vector2:
	return off + Vector2((x - bounds_x0) * scale, (z - bounds_z0) * scale)


func _rect(r: Dictionary, scale: float, off: Vector2) -> Rect2:
	var tl := _to_screen(float(r.x0), float(r.z0), scale, off)
	var br := _to_screen(float(r.x1), float(r.z1), scale, off)
	return Rect2(tl, br - tl)


func _alpha(c: Color, a: float) -> Color:
	return Color(c.r, c.g, c.b, a)


# --- Ordre de dibuix de les zones -----------------------------------------------

func _ordered_rooms() -> Array:
	var keyed: Array = []
	for i in range(rooms.size()):
		var r = rooms[i]
		if not (r is Dictionary):
			continue
		keyed.append({
			"r": r,
			"layer": Style.kind_layer(MapData.room_kind(r)),
			"i": i,
		})
	keyed.sort_custom(func(a, b):
		if int(a.layer) != int(b.layer):
			return int(a.layer) < int(b.layer)
		return int(a.i) < int(b.i)
	)
	var out: Array = []
	for k in keyed:
		out.append(k.r)
	return out


# --- Jugador i marcadors --------------------------------------------------------

func _draw_player(scale: float, off: Vector2) -> void:
	var p := _to_screen(player_xz.x, player_xz.y, scale, off)
	# Halo i anella d'orientació.
	draw_circle(p, 16.0, _alpha(GOLD, 0.10))
	draw_arc(p, 10.5, 0.0, TAU, 32, _alpha(GOLD, 0.55), 1.5, true)
	# Con d'orientació: el jugador mira cap a -Z, que al plànol és amunt.
	var dir := Vector2(-sin(player_yaw), -cos(player_yaw))
	var side := Vector2(-dir.y, dir.x)
	var tip := p + dir * 15.0
	var left := p - dir * 3.0 + side * 6.5
	var right := p - dir * 3.0 - side * 6.5
	var wedge := PackedVector2Array([tip, left, p, right])
	draw_colored_polygon(wedge, _alpha(GOLD, 0.42))
	var outline := PackedVector2Array([tip, left, p, right, tip])
	draw_polyline(outline, GOLD_BRIGHT, 1.4, true)
	draw_circle(p, 5.2, GOLD_BRIGHT)
	draw_circle(p, 2.1, INK)


## Dibuixa els marcadors de waypoint (rombe daurat per al principal i
## gris clar per a la resta) amb la seva etiqueta.
func _draw_markers(scale: float, off: Vector2) -> void:
	if markers.is_empty():
		return
	var view_rect := Rect2(Vector2.ZERO, size)
	var font := get_theme_default_font()
	for raw in markers:
		if not (raw is Dictionary):
			continue
		var marker: Dictionary = raw
		var pos := _to_screen(float(marker.get("x", 0.0)), float(marker.get("z", 0.0)), scale, off)
		if not view_rect.grow(10.0).has_point(pos):
			continue
		var primary := bool(marker.get("primary", false))
		var color := GOLD if primary else Color(0.78, 0.78, 0.74)
		var radius := 8.0 if primary else 6.0
		var marker_hovered := not hovered_marker.is_empty() and _same_marker(marker, hovered_marker)
		draw_circle(pos, radius + (8.0 if marker_hovered else 5.0), Color(0.03, 0.028, 0.025, 0.55))
		if marker_hovered:
			draw_arc(pos, radius + 6.0, 0.0, TAU, 24, GOLD_BRIGHT, 1.6, true)
		var diamond := PackedVector2Array([
			pos + Vector2(0.0, -radius),
			pos + Vector2(radius, 0.0),
			pos + Vector2(0.0, radius),
			pos + Vector2(-radius, 0.0),
		])
		draw_colored_polygon(diamond, color)
		draw_polyline(PackedVector2Array([
			diamond[0], diamond[1], diamond[2], diamond[3], diamond[0],
		]), INK, 1.5)
		draw_circle(pos, 2.0, INK)
		var text := String(marker.get("label", ""))
		if font != null and not text.is_empty():
			var text_pos := pos + Vector2(radius + 4.0, -4.0)
			draw_string_outline(font, text_pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 3, INK)
			draw_string(font, text_pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12,
				GOLD if primary else TEXT_SOFT)


## Posicions a pantalla dels marcadors per a una vista i un zoom donats
## (ho fan servir les proves per comprovar que els marcadors cauen dins).
func marker_positions(view: Vector2, zoom_value: float) -> Array:
	var tr := _view_transform(view, clampf(zoom_value, ZOOM_MIN, ZOOM_MAX))
	if tr.is_empty():
		return []
	var scale: float = tr["scale"]
	var off: Vector2 = tr["off"]
	var out: Array = []
	var view_rect := Rect2(Vector2.ZERO, view)
	for raw in markers:
		if not (raw is Dictionary):
			continue
		var marker: Dictionary = raw
		var pos := _to_screen(float(marker.get("x", 0.0)), float(marker.get("z", 0.0)), scale, off)
		out.append({
			"pos": pos,
			"label": String(marker.get("label", "")),
			"primary": bool(marker.get("primary", false)),
			"visible": view_rect.has_point(pos),
		})
	return out


## Punt de pantalla d'una coordenada del món per a una vista i un zoom donats.
func screen_point(x: float, z: float, view: Vector2, zoom_value: float) -> Vector2:
	var tr := _view_transform(view, clampf(zoom_value, ZOOM_MIN, ZOOM_MAX))
	if tr.is_empty():
		return Vector2.ZERO
	return _to_screen(x, z, float(tr["scale"]), tr["off"])


## Marcador principal (o el primer) dels que es dibuixen al plànol.
func _primary_marker() -> Dictionary:
	var first: Dictionary = {}
	for raw in markers:
		if not (raw is Dictionary):
			continue
		var marker: Dictionary = raw
		if bool(marker.get("primary", false)):
			return marker
		if first.is_empty():
			first = marker
	return first


## Segment a pantalla del jugador a l'objectiu principal, per a una vista i un
## zoom donats (el fan servir el fil discontinu i les proves).
func objective_segment(view: Vector2, zoom_value: float) -> Dictionary:
	if not has_player:
		return {}
	var target := _primary_marker()
	if target.is_empty():
		return {}
	var tr := _view_transform(view, clampf(zoom_value, ZOOM_MIN, ZOOM_MAX))
	if tr.is_empty():
		return {}
	var scale: float = tr["scale"]
	var off: Vector2 = tr["off"]
	var p0 := _to_screen(player_xz.x, player_xz.y, scale, off)
	var p1 := _to_screen(float(target.get("x", 0.0)), float(target.get("z", 0.0)), scale, off)
	var view_rect := Rect2(Vector2.ZERO, view)
	return {
		"from": p0,
		"to": p1,
		"label": String(target.get("label", "")),
		"visible": view_rect.has_point(p0) and view_rect.has_point(p1),
	}


# --- Rètol flotant en passar el ratolí ------------------------------------------

func _same_marker(a: Dictionary, b: Dictionary) -> bool:
	if a.is_empty() or b.is_empty():
		return false
	return String(a.get("label", "")) == String(b.get("label", "")) \
		and is_equal_approx(float(a.get("x", 0.0)), float(b.get("x", 0.0))) \
		and is_equal_approx(float(a.get("z", 0.0)), float(b.get("z", 0.0)))


func _same_exit(a: Dictionary, b: Dictionary) -> bool:
	if a.is_empty() or b.is_empty():
		return false
	return String(a.get("label", "")) == String(b.get("label", "")) \
		and String(a.get("to_map", "")) == String(b.get("to_map", "")) \
		and is_equal_approx(float(a.get("x", 0.0)), float(b.get("x", 0.0))) \
		and is_equal_approx(float(a.get("z", 0.0)), float(b.get("z", 0.0)))


func _exit_at_screen(pos: Vector2) -> Dictionary:
	if exits.is_empty():
		return {}
	var tr := _view_transform(size, _current_zoom())
	if tr.is_empty():
		return {}
	var scale: float = tr["scale"]
	var off: Vector2 = tr["off"]
	for raw in exits:
		if not (raw is Dictionary):
			continue
		var exit: Dictionary = raw
		var ep := _to_screen(float(exit.get("x", 0.0)), float(exit.get("z", 0.0)), scale, off)
		if ep.distance_to(pos) <= EXIT_HIT_RADIUS:
			return exit
	return {}


func _marker_at_screen(pos: Vector2) -> Dictionary:
	if markers.is_empty():
		return {}
	var tr := _view_transform(size, _current_zoom())
	if tr.is_empty():
		return {}
	var scale: float = tr["scale"]
	var off: Vector2 = tr["off"]
	for raw in markers:
		if not (raw is Dictionary):
			continue
		var marker: Dictionary = raw
		var mp := _to_screen(float(marker.get("x", 0.0)), float(marker.get("z", 0.0)), scale, off)
		if mp.distance_to(pos) <= MARKER_HIT_RADIUS:
			return marker
	return {}


func _zone_at_screen(pos: Vector2) -> Dictionary:
	var current_zoom := _current_zoom()
	var tr := _view_transform(size, current_zoom)
	if tr.is_empty():
		return {}
	var scale: float = tr["scale"]
	var off: Vector2 = tr["off"]
	var wx := bounds_x0 + (pos.x - off.x) / scale
	var wz := bounds_z0 + (pos.y - off.y) / scale
	for i in range(stairs.size() - 1, -1, -1):
		var s = stairs[i]
		if s is Dictionary and _zone_contains(s, wx, wz):
			return {"room": s, "stair": true}
	var ordered := _ordered_rooms()
	for i in range(ordered.size() - 1, -1, -1):
		var r: Dictionary = ordered[i]
		if _zone_contains(r, wx, wz):
			return {"room": r, "stair": false}
	return {}


## Cert si una sala ja s'ha explorat (sempre cert si l'exploració no s'activa).
func _is_room_discovered(room: Dictionary) -> bool:
	if not exploration_active:
		return true
	return discovered_rooms.has(String(room.get("name", "")))


func _zone_contains(zone: Dictionary, wx: float, wz: float) -> bool:
	return wx >= float(zone.x0) and wx <= float(zone.x1) \
		and wz >= float(zone.z0) and wz <= float(zone.z1)


## Zona (o escala) que hi ha sota un punt de pantalla; buit si no n'hi ha cap.
func room_at_screen(pos: Vector2) -> Dictionary:
	var hit := _zone_at_screen(pos)
	return hit.get("room", {})


func hover_at_screen(pos: Vector2) -> void:
	_mouse_pos = pos
	_has_mouse = true
	_update_hover()


func _update_hover() -> void:
	if not _has_mouse or _dragging:
		_set_hover({}, false)
		_set_hovered_marker({})
		_set_hovered_exit({})
		return
	var marker := _marker_at_screen(_mouse_pos)
	if not marker.is_empty():
		_set_hover({}, false)
		_set_hovered_exit({})
		_set_hovered_marker(marker)
		return
	_set_hovered_marker({})
	var exit := _exit_at_screen(_mouse_pos)
	if not exit.is_empty():
		_set_hover({}, false)
		_set_hovered_exit(exit)
		return
	_set_hovered_exit({})
	var hit := _zone_at_screen(_mouse_pos)
	_set_hover(hit.get("room", {}), bool(hit.get("stair", false)))


func _set_hover(room: Dictionary, is_stair: bool) -> void:
	var changed: bool = is_stair != hovered_is_stair \
		or room.get("name", "") != hovered_room.get("name", "") \
		or room.get("label", "") != hovered_room.get("label", "") \
		or room.get("floor", -1) != hovered_room.get("floor", -2)
	if not changed:
		return
	hovered_room = room
	hovered_is_stair = is_stair
	_refresh_cursor()
	queue_redraw()


func _set_hovered_marker(marker: Dictionary) -> void:
	if _same_marker(marker, hovered_marker):
		return
	hovered_marker = marker
	_refresh_cursor()
	queue_redraw()


func _set_hovered_exit(exit: Dictionary) -> void:
	if _same_exit(exit, hovered_exit):
		return
	hovered_exit = exit
	_refresh_cursor()
	queue_redraw()


func _refresh_cursor() -> void:
	if _dragging:
		mouse_default_cursor_shape = Control.CURSOR_DRAG
	elif not hovered_marker.is_empty() or not hovered_exit.is_empty() or not hovered_room.is_empty():
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	else:
		mouse_default_cursor_shape = Control.CURSOR_ARROW


## Rètol flotant que correspon a la zona, el marcador o la sortida sota el
## ratolí: {title, desc} o bé buit si no n'hi ha cap.
func hover_info() -> Dictionary:
	if not _has_mouse or (hovered_room.is_empty() and hovered_marker.is_empty()
			and hovered_exit.is_empty()):
		return {}
	var title := ""
	var desc := ""
	if not hovered_marker.is_empty():
		title = String(hovered_marker.get("label", ""))
		if title.is_empty():
			title = "Objectiu"
		desc = "Objectiu marcat al plànol · fes clic per centrar-hi la vista."
	elif not hovered_exit.is_empty():
		title = String(hovered_exit.get("label", ""))
		if title.is_empty():
			title = "Sortida"
		desc = String(hovered_exit.get("desc", ""))
		if desc.is_empty():
			desc = "Porta de sortida cap a una altra zona."
	elif not hovered_is_stair and not _is_room_discovered(hovered_room):
		title = "Zona per explorar"
		desc = "Encara no has visitat aquesta zona."
	else:
		title = MapData.room_label(hovered_room)
		if title.is_empty():
			title = String(hovered_room.get("name", ""))
		desc = MapData.room_desc(hovered_room)
	if title.is_empty() and desc.is_empty():
		return {}
	return {"title": title, "desc": desc}


func _draw_hover_tooltip(view: Vector2) -> void:
	var info := hover_info()
	if info.is_empty():
		return
	var font := get_theme_default_font()
	if font == null:
		return
	var title := String(info.get("title", ""))
	var desc := String(info.get("desc", ""))
	var title_size := 13
	var desc_size := 11
	var pad := 10.0
	var gap := 5.0
	var max_w := minf(310.0, maxf(120.0, view.x - 24.0))
	var title_w := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x
	var desc_natural := 0.0
	if not desc.is_empty():
		desc_natural = font.get_string_size(desc, HORIZONTAL_ALIGNMENT_LEFT, -1, desc_size).x
	var box_w := clampf(maxf(title_w, desc_natural) + pad * 2.0, 128.0, max_w)
	var wrap_w := maxf(40.0, box_w - pad * 2.0)
	var title_h := float(title_size) + 2.0
	var desc_h := 0.0
	if not desc.is_empty():
		desc_h = font.get_multiline_string_size(desc, HORIZONTAL_ALIGNMENT_LEFT,
			wrap_w, desc_size).y
	var box_h := pad * 2.0 + title_h + (gap + desc_h if desc_h > 0.0 else 0.0)
	var pos := _mouse_pos + Vector2(18.0, 20.0)
	if pos.x + box_w > view.x - 8.0:
		pos.x = _mouse_pos.x - 18.0 - box_w
	if pos.y + box_h > view.y - 8.0:
		pos.y = _mouse_pos.y - 16.0 - box_h
	pos.x = clampf(pos.x, 8.0, maxf(8.0, view.x - box_w - 8.0))
	pos.y = clampf(pos.y, 8.0, maxf(8.0, view.y - box_h - 8.0))
	var box := Rect2(pos, Vector2(box_w, box_h))
	draw_rect(Rect2(pos + Vector2(3.0, 4.0), box.size), Color(0.0, 0.0, 0.0, 0.45), true)
	draw_rect(box, Style.PANEL_TOOLTIP_BG, true)
	draw_rect(box, GOLD, false, 1.5)
	draw_rect(box.grow(-3.0), _alpha(GOLD_DIM, 0.55), false, 1.0)
	var tx := pos.x + pad
	draw_string(font, Vector2(tx, pos.y + pad + title_size), title,
		HORIZONTAL_ALIGNMENT_LEFT, wrap_w, title_size, GOLD_BRIGHT)
	if not desc.is_empty():
		var dy := pos.y + pad + title_h + gap + float(desc_size)
		draw_multiline_string(font, Vector2(tx, dy), desc,
			HORIZONTAL_ALIGNMENT_LEFT, wrap_w, desc_size, -1, TEXT_SOFT)


# --- Etiquetes -------------------------------------------------------------

## Etiquetes visibles per a unes coordenades de dibuix donades, prioritzant
## les zones grans i les escales. Retorna diccionaris amb `rect`, `center`,
## `text`, `vertical` i `font_size`; la resta han quedat fora o tapades.
func compute_labels(scale: float, off: Vector2, view: Vector2) -> Array:
	var out: Array = []
	var placed: Array = []
	var view_rect := Rect2(Vector2.ZERO, view)
	var avoid := Rect2()
	if has_player:
		var p := _to_screen(player_xz.x, player_xz.y, scale, off)
		avoid = Rect2(p - Vector2(11.0, 11.0), Vector2(22.0, 22.0))
	for candidate in _label_candidates():
		var rect := _rect(candidate["zone"], scale, off)
		if not rect.intersects(view_rect):
			continue
		var layout := _label_layout(rect, String(candidate["text"]), view, placed, avoid,
			candidate.get("color", TEXT_SOFT), String(candidate.get("icon", "")))
		if layout.is_empty():
			continue
		placed.append(layout["rect"])
		out.append(layout)
	return out


## Etiquetes visibles amb un zoom concret. També ho fan servir els tests per
## comprovar que cap text se superposa.
func label_layouts(view: Vector2, zoom_value: float) -> Array:
	var tr := _view_transform(view, clampf(zoom_value, ZOOM_MIN, ZOOM_MAX))
	if tr.is_empty():
		return []
	return compute_labels(float(tr["scale"]), tr["off"], view)


func _label_candidates() -> Array:
	var out: Array = []
	for r in rooms:
		if not (r is Dictionary):
			continue
		var discovered_room := _is_room_discovered(r)
		var text := MapData.room_label(r)
		if not discovered_room:
			# Les zones sense etiqueta (carrers, etc.) queden com a silueta sense «?».
			if text.is_empty():
				continue
			text = "?"
		if text.is_empty():
			continue
		var kind := MapData.room_kind(r)
		if discovered_room:
			out.append({
				"zone": r, "text": text, "priority": 0, "area": _zone_area(r),
				"color": Style.label_color(kind),
				"icon": String(r.get("icon", "")),
			})
		else:
			out.append({
				"zone": r, "text": "?", "priority": -1, "area": _zone_area(r),
				"color": Style.TEXT_FAINT, "icon": "",
			})
	for s in stairs:
		if not (s is Dictionary):
			continue
		var stair_text := String(s.get("label", ""))
		if stair_text.is_empty():
			continue
		out.append({
			"zone": s, "text": stair_text, "priority": 1, "area": _zone_area(s),
			"color": Style.label_color("stairs", true),
		})
	if not void_rect.is_empty() and not void_label.is_empty():
		out.append({
			"zone": void_rect, "text": void_label, "priority": 0,
			"area": _zone_area(void_rect), "color": Style.TEXT_MUTED,
		})
	out.sort_custom(func(a, b):
		if int(a.priority) != int(b.priority):
			return int(a.priority) > int(b.priority)
		return float(a.area) > float(b.area)
	)
	return out


func _zone_area(r: Dictionary) -> float:
	return absf((float(r.x1) - float(r.x0)) * (float(r.z1) - float(r.z0)))


func _label_layout(rect: Rect2, text: String, view: Vector2, placed: Array,
		avoid: Rect2 = Rect2(), color: Color = TEXT_SOFT, icon: String = "") -> Dictionary:
	var font := get_theme_default_font()
	if font == null:
		return {}
	var fsize := LABEL_FONT_SIZE
	var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x
	var th := float(fsize)
	var center := rect.get_center()
	# Si la zona és estreta i alta, el text es gira per aprofitar l'alçada.
	var vertical := rect.size.x < tw + LABEL_MARGIN * 2.0 \
		and rect.size.y > rect.size.x * 1.5 \
		and rect.size.y >= tw + LABEL_MARGIN * 2.0
	var icon_name := icon
	if vertical:
		icon_name = ""
	var content_w := (th if vertical else tw)
	var content_h := (tw if vertical else th)
	if not icon_name.is_empty():
		content_w += LABEL_ICON_SIZE + LABEL_ICON_GAP
		content_h = maxf(content_h, LABEL_ICON_SIZE)
	var need := Vector2(
		content_w + LABEL_MARGIN * 2.0,
		content_h + LABEL_MARGIN * 2.0)
	var label_rect := Rect2(center - need * 0.5, need)
	if not Rect2(Vector2.ZERO, view).encloses(label_rect):
		return {}
	# No tapar el marcador del jugador: si hi cau a sobre, es mou dins de la zona.
	if avoid.has_area() and label_rect.intersects(avoid):
		label_rect = _shift_label_away(label_rect, avoid, rect, view, placed)
		if label_rect.size == Vector2.ZERO:
			return {}
	for occupied in placed:
		var used: Rect2 = occupied
		if used.intersects(label_rect):
			return {}
	var text_center := label_rect.get_center()
	var icon_pos := Vector2.ZERO
	if not icon_name.is_empty():
		var cy := label_rect.get_center().y
		icon_pos = Vector2(label_rect.position.x + LABEL_MARGIN + LABEL_ICON_SIZE * 0.5, cy)
		text_center = Vector2(
			label_rect.position.x + LABEL_MARGIN + LABEL_ICON_SIZE + LABEL_ICON_GAP + tw * 0.5,
			cy)
	return {
		"text": text,
		"center": label_rect.get_center(),
		"text_center": text_center,
		"icon": icon_name,
		"icon_pos": icon_pos,
		"vertical": vertical,
		"font_size": fsize,
		"text_width": tw,
		"rect": label_rect,
		"color": color,
	}


## Prova d'apartar una etiqueta del marcador del jugador (amunt, avall o als
## costats) sense sortir de la zona ni tocar altres etiquetes.
func _shift_label_away(label_rect: Rect2, avoid: Rect2, zone: Rect2,
		view: Vector2, placed: Array) -> Rect2:
	var gap := 8.0
	var offsets := [
		Vector2(0.0, -(avoid.size.y + gap)),
		Vector2(0.0, avoid.size.y + gap),
		Vector2(-(avoid.size.x + gap), 0.0),
		Vector2(avoid.size.x + gap, 0.0),
	]
	for offset in offsets:
		var candidate := Rect2(label_rect.position + offset, label_rect.size)
		if not zone.encloses(candidate):
			continue
		if not Rect2(Vector2.ZERO, view).encloses(candidate):
			continue
		if candidate.intersects(avoid):
			continue
		var blocked := false
		for occupied in placed:
			var used: Rect2 = occupied
			if used.intersects(candidate):
				blocked = true
				break
		if blocked:
			continue
		return candidate
	return Rect2()


func _draw_label(layout: Dictionary) -> void:
	var font := get_theme_default_font()
	if font == null:
		return
	var fsize := int(layout["font_size"])
	var text := String(layout["text"])
	var tw := float(layout["text_width"])
	var center: Vector2 = layout["center"]
	var color: Color = layout.get("color", TEXT_SOFT)
	var icon_name := String(layout.get("icon", ""))
	if not icon_name.is_empty():
		Decor.draw_poi_icon(self, icon_name, layout["icon_pos"], LABEL_ICON_SIZE, color)
	var text_center: Vector2 = layout.get("text_center", center)
	if bool(layout["vertical"]):
		draw_set_transform(text_center, -PI * 0.5, Vector2.ONE)
		_draw_label_string(font, Vector2(-tw * 0.5, fsize * 0.35), text, fsize, color)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		_draw_label_string(font, Vector2(text_center.x - tw * 0.5, text_center.y + fsize * 0.35),
			text, fsize, color)


func _draw_label_string(font: Font, pos: Vector2, text: String, fsize: int, color: Color) -> void:
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1,
		fsize, 4, INK)
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize, color)
