@tool
extends McpTestSuite
## Tests de la Fase 3 del mapa local: icones de punts d'interès, sortides cap
## a altres escenes, silueta de plantes adjacents, fil d'objectiu i llista
## lateral de llocs.

const MapDecorScript := preload("res://scripts/map_decor.gd")
const MapStyleScript := preload("res://scripts/map_style.gd")
const VIEW := Vector2(680, 430)


func suite_name() -> String:
	return "mapa_contingut"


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


func _click(canvas: MapScreen.MapCanvas, pos: Vector2) -> void:
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.position = pos
	canvas._gui_input(press)
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	release.position = pos
	canvas._gui_input(release)


func _room_by_name(map_id: String, room_name: String) -> Dictionary:
	for r in MapScreen.rooms_in_map(map_id):
		if r is Dictionary and String(r.get("name", "")) == room_name:
			return r
	return {}


func test_every_poi_icon_exists_and_is_known() -> void:
	var total := 0
	for map_id in MapScreen.map_ids():
		for room in MapScreen.rooms_in_map(map_id):
			var icon := String(room.get("icon", ""))
			if icon.is_empty():
				continue
			total += 1
			assert_true(MapDecorScript.has_poi_icon(icon),
				"%s / %s: la icona '%s' ha de ser coneguda" % [map_id, String(room.name), icon])
	assert_gt(total, 20, "Hi ha d'haver icones repartides pels punts d'interès del joc")
	assert_eq(String(_room_by_name("raso", "Església").get("icon", "")), "church")
	assert_eq(String(_room_by_name("raso", "Motel").get("icon", "")), "motel")
	assert_eq(String(_room_by_name("raso", "Hospital General").get("icon", "")), "hospital")
	assert_eq(String(_room_by_name("raso", "Fàbrica Conserves del Mar").get("icon", "")), "factory")


func test_labels_with_icons_do_not_overlap() -> void:
	var canvas := _make_canvas("raso")
	canvas.zoom = 1.0
	canvas.has_player = false
	var layouts := canvas.label_layouts(VIEW, 1.0)
	var with_icon := 0
	for i in range(layouts.size()):
		var layout: Dictionary = layouts[i]
		if not String(layout.get("icon", "")).is_empty():
			with_icon += 1
			assert_true(layout.has("icon_pos"), "Una etiqueta amb icona ha de tenir la posició de la icona")
		for j in range(i + 1, layouts.size()):
			var a: Rect2 = layout["rect"]
			var b: Rect2 = layouts[j]["rect"]
			assert_false(a.intersects(b),
				"Les etiquetes '%s' i '%s' no es poden solapar ni amb icona" % [
					String(layout["text"]), String(layouts[j]["text"])])
	assert_gt(with_icon, 3, "Les etiquetes del Raso han de mostrar icones de punts d'interès")


func test_exits_cover_scene_transitions_and_hover() -> void:
	var mapa := MapScreen.new()
	Engine.get_main_loop().root.add_child(mapa)
	track(mapa)
	var exits := mapa._exits_for_map("raso", 0)
	assert_gt(exits.size(), 10, "El Raso ha de tenir marcades les sortides cap a les altres escenes")
	var by_label: Dictionary = {}
	var bounds := MapScreen.bounds_for_map("raso")
	for raw in exits:
		var e: Dictionary = raw
		by_label[String(e.label)] = e
		assert_true(String(e.get("desc", "")).contains("Porta de sortida"),
			"Cada sortida ha de tenir descripció de porta de sortida")
		assert_true(float(e.get("x", 0.0)) >= float(bounds.x0) and float(e.get("x", 0.0)) <= float(bounds.x1),
			"La sortida %s ha de ser dins els límits X del mapa" % String(e.label))
		assert_true(float(e.get("z", 0.0)) >= float(bounds.z0) and float(e.get("z", 0.0)) <= float(bounds.z1),
			"La sortida %s ha de ser dins els límits Z del mapa" % String(e.label))
	for label in ["Hospital General", "Església", "Ajuntament", "Motel", "Platja del Naufragi",
			"Tapa del clavegueram"]:
		assert_true(by_label.has(label), "Falta la sortida '%s' al mapa del Raso" % label)
	assert_true(String(by_label.get("Església", {}).get("desc", "")).contains("Església de El Raso"),
		"La sortida de l'Església ha de dir cap on porta")
	var hospital_exits := mapa._exits_for_map("hospital", 0)
	var has_return := false
	for raw in hospital_exits:
		if String(raw.get("label", "")) == "Sortida a El Raso":
			has_return = true
	assert_true(has_return, "L'Hospital ha de marcar la sortida cap a El Raso")

	# Hover i clic sobre una sortida al plànol.
	var canvas := _make_canvas("raso")
	canvas.exits = exits
	canvas.has_player = true
	canvas.focus_xz = Vector2(2.5, 40.0)
	canvas.player_xz = canvas.focus_xz
	canvas.pan_active = true
	canvas.manual_center = Vector2(2.5, 40.0)
	var sewer: Dictionary = by_label.get("Tapa del clavegueram", {})
	assert_false(sewer.is_empty(), "Falta la sortida de la tapa del clavegueram")
	var pt := canvas.screen_point(float(sewer.x), float(sewer.z), VIEW, 3.0)
	canvas.hover_at_screen(pt)
	assert_eq(String(canvas.hovered_exit.get("label", "")), "Tapa del clavegueram",
		"El ratolí sobre la icona de sortida l'ha de ressaltar")
	assert_true(canvas.hovered_room.is_empty(),
		"La sortida té prioritat sobre la sala que hi ha a sota")
	_click(canvas, pt)
	assert_true(canvas.pan_active, "Clicar una sortida ha de centrar-hi la vista")
	var centered := canvas.view_center_at(3.0)
	assert_true(centered.distance_to(Vector2(float(sewer.x), float(sewer.z))) < 0.05,
		"Clicar la sortida ha de deixar el centre a la sortida")


func test_ghost_rooms_from_adjacent_floors() -> void:
	var style := MapStyleScript.kind_style("ghost")
	assert_true(float(style.get("fill", Color(0, 0, 0, 1)).a) < 0.3,
		"La silueta de les plantes adjacents ha de ser molt tènue")
	var mapa := MapScreen.new()
	Engine.get_main_loop().root.add_child(mapa)
	track(mapa)
	mapa._active_map = "mansion"
	mapa._floor = 0
	mapa._refresh()
	var ghost0: Array = mapa._canvas.ghost_rooms
	assert_gt(ghost0.size(), 0, "A la planta baixa de la mansió hi ha d'haver la silueta de la primera")
	var has_gallery := false
	for r in ghost0:
		if String(r.get("name", "")) == "Galeria nord":
			has_gallery = true
		assert_eq(int(r.get("floor", -1)), 1, "La silueta de la planta baixa ha de ser de la planta 1")
	assert_true(has_gallery, "La silueta de la planta primera ha d'incloure la Galeria nord")
	mapa._set_floor(1)
	var ghost1: Array = mapa._canvas.ghost_rooms
	assert_gt(ghost1.size(), 0, "A la planta primera hi ha d'haver la silueta de la planta baixa")
	for r in ghost1:
		assert_eq(int(r.get("floor", -1)), 0, "La silueta de la planta primera ha de ser de la planta 0")
		assert_ne(String(r.get("name", "")), "Galeria nord", "La planta actual no pot ser a la silueta")


func test_objective_summary_and_segment() -> void:
	assert_eq(MapScreen._compass_rumb(0.0, 0.0, 0.0, -10.0), "N", "El nord és -Z")
	assert_eq(MapScreen._compass_rumb(0.0, 0.0, 10.0, 0.0), "E", "L'est és +X")
	assert_eq(MapScreen._compass_rumb(0.0, 0.0, 0.0, 10.0), "S", "El sud és +Z")
	assert_eq(MapScreen._compass_rumb(0.0, 0.0, -10.0, 0.0), "O", "L'oest és -X")
	assert_eq(MapScreen._compass_rumb(0.0, 0.0, 10.0, -10.0), "NE", "El nord-est és +X -Z")
	var summary := MapScreen._objective_summary(Vector2.ZERO, [
		{"x": -5.0, "z": 0.0, "label": "Altre", "primary": false},
		{"x": 30.0, "z": 0.0, "label": "Rector", "primary": true},
	])
	assert_contains(summary, "Rector", "El resum ha de nomenar l'objectiu principal")
	assert_contains(summary, "30 m", "El resum ha de mostrar la distància")
	assert_contains(summary, "E", "El resum ha de mostrar el rumb cardinal")
	var canvas := _make_canvas("raso")
	canvas.has_player = true
	canvas.player_xz = Vector2(0.0, -4.0)
	canvas.focus_xz = canvas.player_xz
	canvas.markers = [{"x": 10.0, "z": -4.0, "label": "Prova", "primary": true}]
	var seg := canvas.objective_segment(VIEW, 3.0)
	assert_false(seg.is_empty(), "Hi ha d'haver un segment del jugador a l'objectiu")
	if not seg.is_empty():
		assert_true(bool(seg["visible"]), "Amb el jugador i l'objectiu dins la vista, el segment és visible")
		var from_expected := canvas.screen_point(0.0, -4.0, VIEW, 3.0)
		var to_expected := canvas.screen_point(10.0, -4.0, VIEW, 3.0)
		assert_true((seg["from"] as Vector2).distance_to(from_expected) < 0.01,
			"El fil ha de començar al jugador")
		assert_true((seg["to"] as Vector2).distance_to(to_expected) < 0.01,
			"El fil ha d'acabar a l'objectiu")


func test_sidebar_lists_pois_and_centers_on_click() -> void:
	GameState._reset_character_state()
	GameState._connect_signals()
	for r in MapScreen.rooms_in_map("mansion"):
		GameState.mark_map_room_discovered("mansion", String(r.name))
	var mapa := MapScreen.new()
	Engine.get_main_loop().root.add_child(mapa)
	track(mapa)
	mapa._canvas.size = VIEW
	mapa._canvas.zoom = 2.0
	assert_gt(mapa._poi_buttons.size(), 4, "La llista lateral ha de tenir els punts d'interès de la planta")
	var vestibul_button: Button = null
	for b in mapa._poi_buttons:
		if b.text == "Vestíbul":
			vestibul_button = b
			break
	assert_true(vestibul_button != null, "La llista de la mansió ha d'incloure el Vestíbul")
	if vestibul_button != null:
		vestibul_button.pressed.emit()
		assert_true(mapa._canvas.pan_active, "Clicar un punt d'interès ha de centrar-hi la vista")
		var room := _room_by_name("mansion", "Vestíbul")
		var center := Vector2(
			(float(room.x0) + float(room.x1)) * 0.5,
			(float(room.z0) + float(room.z1)) * 0.5)
		assert_true(mapa._canvas.view_center_at(2.0).distance_to(center) < 0.05,
			"El plànol ha de quedar centrat al Vestíbul")
	# Les sortides també surten a la llista lateral.
	var exits := mapa._exits_for_map("raso", 0)
	mapa._populate_sidebar(MapScreen.rooms_for_map("raso", 0), exits)
	assert_eq(mapa._exit_buttons.size(), exits.size(),
		"Totes les sortides del mapa han de sortir a la llista lateral")
	assert_true(mapa._exit_buttons[0].text.begins_with("→ "),
		"Els botons de sortida han de portar la fletxa →")
	# La barra lateral s'amaga al mapa provincial i torna al local.
	assert_true(mapa._map_row.visible, "La fila del plànol i la llista han de ser visibles al mapa local")
	mapa._set_view_mode("provincial")
	assert_false(mapa._map_row.visible, "Al mapa provincial s'ha d'amagar el plànol i la llista lateral")
	mapa._set_view_mode("local")
	assert_true(mapa._map_row.visible, "En tornar al mapa local s'ha de recuperar la llista lateral")
	GameState._reset_character_state()
	GameState._connect_signals()
