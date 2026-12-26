@tool
extends McpTestSuite
## Tests de la Fase 2 del mapa local: arrossegar la vista, zoom amb botons,
## recentrar, clic a zones i marcadors, escala per canviar de planta i nom de
## la zona del jugador al capçal.

const VIEW := Vector2(680, 430)


func suite_name() -> String:
	return "mapa_interaccio"


func _make_canvas(map_id: String, view: Vector2 = VIEW) -> MapScreen.MapCanvas:
	var canvas := MapScreen.MapCanvas.new()
	Engine.get_main_loop().root.add_child(canvas)
	track(canvas)
	canvas.size = view
	canvas.set_bounds(MapScreen.bounds_for_map(map_id))
	canvas.rooms = MapScreen.rooms_for_map(map_id, 0)
	canvas.stairs = MapScreen.stairs_for_map(map_id, 0)
	canvas.void_rect = MapScreen.void_for_map(map_id, 0)
	canvas.floor = 0
	canvas.zoom = 3.0
	return canvas


func _mouse_press(canvas: MapScreen.MapCanvas, pos: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = pos
	canvas._gui_input(e)


func _mouse_release(canvas: MapScreen.MapCanvas, pos: Vector2) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = false
	e.position = pos
	canvas._gui_input(e)


func _mouse_move(canvas: MapScreen.MapCanvas, pos: Vector2) -> void:
	var m := InputEventMouseMotion.new()
	m.position = pos
	canvas._gui_input(m)


func _click(canvas: MapScreen.MapCanvas, pos: Vector2) -> void:
	_mouse_press(canvas, pos)
	_mouse_release(canvas, pos)


func _room_by_name(canvas: MapScreen.MapCanvas, room_name: String) -> Dictionary:
	for r in canvas.rooms:
		if r is Dictionary and String(r.get("name", "")) == room_name:
			return r
	return {}


func test_drag_pans_view_and_recenter_returns_to_player() -> void:
	var canvas := _make_canvas("raso")
	canvas.has_player = true
	canvas.focus_xz = Vector2(0.0, -4.0)
	canvas.player_xz = canvas.focus_xz
	var before := canvas.view_center_at(3.0)
	assert_true(before.distance_to(canvas.focus_xz) < 0.01,
		"Amb zoom el centre inicial és el jugador")
	_mouse_press(canvas, Vector2(340, 215))
	_mouse_move(canvas, Vector2(240, 175))
	assert_true(canvas.pan_active, "Arrossegar ha d'activar la vista desplaçada")
	var after_drag := canvas.view_center_at(3.0)
	assert_true(after_drag.distance_to(before) > 1.0,
		"Arrossegar ha de moure el centre del plànol")
	assert_true(after_drag.x > before.x + 0.5,
		"Arrossegar cap a l'esquerra mira més cap a l'est")
	assert_true(after_drag.y > before.y + 0.5,
		"Arrossegar cap amunt mira més cap al sud")
	_mouse_release(canvas, Vector2(240, 175))
	canvas.recenter()
	assert_false(canvas.pan_active, "Recentrar ha de tornar a la vista automàtica")
	assert_true(canvas.view_center_at(3.0).distance_to(before) < 0.01,
		"Recentrar ha de tornar el centre al jugador")


func test_click_on_room_centers_view() -> void:
	var canvas := _make_canvas("raso")
	canvas.has_player = true
	canvas.focus_xz = Vector2(-12.0, 30.0)
	canvas.player_xz = canvas.focus_xz
	var plaza := _room_by_name(canvas, "Plaça Major")
	assert_false(plaza.is_empty(), "Falta la Plaça Major al mapa del Raso")
	var center_xz := Vector2(
		(float(plaza.x0) + float(plaza.x1)) * 0.5,
		(float(plaza.z0) + float(plaza.z1)) * 0.5)
	var pt := canvas.screen_point(center_xz.x, center_xz.y, VIEW, 3.0)
	canvas.hover_at_screen(pt)
	assert_eq(String(canvas.hovered_room.get("name", "")), "Plaça Major",
		"El ratolí sobre la plaça n'ha de mostrar el rètol")
	_click(canvas, pt)
	assert_true(canvas.pan_active, "Clicar una zona ha de centrar-hi la vista")
	var centered := canvas.view_center_at(3.0)
	assert_true(centered.distance_to(center_xz) < 0.05,
		"Clicar la plaça ha de deixar el centre a la plaça (%s vs %s)" % [centered, center_xz])
	# Un clic net no ha de comptar com a arrossegament; amb la vista centrada a
	# la plaça, el mig del plànol hi torna a caure a sobre.
	canvas.hover_at_screen(VIEW * 0.5)
	assert_eq(String(canvas.hovered_room.get("name", "")), "Plaça Major",
		"El rètol de la zona ha de continuar sortint amb el ratolí a sobre")


func test_marker_hover_and_click_centers_view() -> void:
	var canvas := _make_canvas("raso")
	canvas.has_player = true
	canvas.focus_xz = Vector2(-10.0, 10.0)
	canvas.player_xz = canvas.focus_xz
	canvas.markers = [{
		"x": 10.0, "z": -20.0, "label": "Objectiu de prova", "primary": true,
	}]
	var pt := canvas.screen_point(10.0, -20.0, VIEW, 3.0)
	canvas.hover_at_screen(pt)
	assert_eq(String(canvas.hovered_marker.get("label", "")), "Objectiu de prova",
		"El ratolí sobre el marcador l'ha de ressaltar")
	assert_true(canvas.hovered_room.is_empty(),
		"El marcador té prioritat sobre la sala que hi ha a sota")
	_click(canvas, pt)
	var centered := canvas.view_center_at(3.0)
	assert_true(centered.distance_to(Vector2(10.0, -20.0)) < 0.05,
		"Clicar un marcador ha de centrar-hi la vista")
	# En moure el ratolí fora del marcador, es neteja.
	canvas.hover_at_screen(Vector2(660.0, 415.0))
	assert_true(canvas.hovered_marker.is_empty(),
		"Fora del marcador no s'ha de ressaltar cap objectiu")


func test_stairs_have_valid_destination_and_click_switches_floor() -> void:
	for map_id in MapScreen.map_ids():
		var floor_count := MapScreen.floor_names_for_map(map_id).size()
		for f in range(floor_count):
			for stair in MapScreen.stairs_for_map(map_id, f):
				if stair.has("to"):
					var target := int(stair.get("to", -1))
					assert_true(target >= 0 and target < floor_count and target != f,
						"%s planta %d: el destí de l'escala ha de ser una altra planta vàlida" % [
							map_id, f])
	var canvas := _make_canvas("mansion")
	canvas.rooms = MapScreen.rooms_for_map("mansion", 0)
	canvas.stairs = MapScreen.stairs_for_map("mansion", 0)
	canvas.zoom = 1.0
	canvas.has_player = false
	var emitted: Array = []
	canvas.stairs_activated.connect(func(stair: Dictionary) -> void: emitted.append(stair))
	var stair: Dictionary = canvas.stairs[0]
	var sx := (float(stair.x0) + float(stair.x1)) * 0.5
	var sz := (float(stair.z0) + float(stair.z1)) * 0.5
	_click(canvas, canvas.screen_point(sx, sz, VIEW, 1.0))
	assert_eq(emitted.size(), 1, "Clicar una escala amb destí ha d'emetre stairs_activated")
	if emitted.size() > 0:
		assert_eq(int(emitted[0].get("to", -1)), 1,
			"L'escala de la planta baixa de la mansió ha de portar a la primera")
	var mapa := MapScreen.new()
	Engine.get_main_loop().root.add_child(mapa)
	track(mapa)
	mapa._active_map = "mansion"
	mapa._floor = 0
	mapa._refresh()
	mapa._on_stairs_activated(stair)
	assert_eq(mapa._floor, 1,
		"L'escala de la mansió ha de canviar la planta mostrada a la primera")


func test_header_shows_player_room_and_controls_work() -> void:
	var mapa := MapScreen.new()
	Engine.get_main_loop().root.add_child(mapa)
	track(mapa)
	var p := Node3D.new()
	p.add_to_group("player")
	Engine.get_main_loop().root.add_child(p)
	track(p)
	p.position = Vector3(0.0, 0.0, 5.0)
	mapa._active_map = "mansion"
	mapa._floor = 0
	mapa._refresh()
	assert_contains(mapa._where_label.text, "Vestíbul",
		"El capçal ha de dir la sala on és el jugador")
	assert_true(mapa._canvas.has_player, "El plànol ha de marcar el jugador a la seva planta")
	mapa._set_floor(1)
	assert_eq(mapa._where_label.text, "",
		"En una altra planta no s'ha de mostrar la sala del jugador")
	mapa._set_floor(0)
	mapa._canvas.zoom = 2.0
	mapa._on_zoom_in_pressed()
	assert_gt(mapa._canvas.zoom, 2.0, "El botó + ha d'apropar el plànol")
	mapa._on_zoom_out_pressed()
	assert_true(absf(mapa._canvas.zoom - 2.0) < 0.02,
		"El botó − ha d'allunyar el plànol fins al zoom anterior")
	mapa._canvas.pan_active = true
	mapa._canvas.manual_center = Vector2(6.0, 8.0)
	mapa._on_recenter_pressed()
	assert_false(mapa._canvas.pan_active,
		"RECENTRAR ha de treure el desplaçament manual de la vista")
	assert_true(mapa._canvas_toolbar.visible,
		"La barra de zoom i recentrar ha de ser visible al mapa local")
	mapa._set_view_mode("provincial")
	assert_false(mapa._canvas_toolbar.visible,
		"En el mapa provincial no s'ha de veure la barra del plànol local")
	mapa._set_view_mode("local")
	assert_true(mapa._canvas_toolbar.visible,
		"En tornar al mapa local s'ha de recuperar la barra")
