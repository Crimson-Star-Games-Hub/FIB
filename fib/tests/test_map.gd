@tool
extends McpTestSuite
## Tests del mapa (MapScreen): dades per escena (mansió i hospital), detecció
## de planta i construcció de la interfície.

const HOSPITAL_ROOM_NAMES := [
	"Magatzem oest", "Sala de recuperació", "Sala de recuperació sud",
	"Consulta externa", "Passadís central", "Quiròfan", "Recepció",
	"Sala d'espera", "Magatzem est",
]


func suite_name() -> String:
	return "mapa"


func _instantiate_map() -> MapScreen:
	var mapa := MapScreen.new()
	Engine.get_main_loop().root.add_child(mapa)
	track(mapa)
	return mapa


func test_map_data_is_well_formed() -> void:
	for map_id in MapScreen.map_ids():
		var floors := MapScreen.floor_names_for_map(map_id)
		assert_false(floors.is_empty(), "%s ha de tenir alguna planta" % map_id)
		var bounds := MapScreen.bounds_for_map(map_id)
		assert_true(float(bounds.x0) < float(bounds.x1), "%s: límits X vàlids" % map_id)
		assert_true(float(bounds.z0) < float(bounds.z1), "%s: límits Z vàlids" % map_id)
		var names: Dictionary = {}
		for floor in range(floors.size()):
			var rooms := MapScreen.rooms_for_map(map_id, floor)
			assert_false(rooms.is_empty(), "%s planta %d ha de tenir sales" % [map_id, floor])
			for r in rooms:
				var name: String = r.get("name", "")
				assert_true(name != "", "%s: tota habitació ha de tenir nom" % map_id)
				assert_false(names.has(name), "%s: el nom '%s' ha de ser únic" % [map_id, name])
				names[name] = true
				assert_eq(int(r.get("floor", -1)), floor, "%s: planta correcta" % name)
				assert_true(float(r.x0) < float(r.x1), "%s: x0 < x1" % name)
				assert_true(float(r.z0) < float(r.z1), "%s: z0 < z1" % name)


func test_floor_detection() -> void:
	assert_eq(MapScreen.floor_for_y(0.0), 0)
	assert_eq(MapScreen.floor_for_y(5.0), 0)
	assert_eq(MapScreen.floor_for_y(7.0), 1)
	assert_eq(MapScreen.floor_for_y(12.0), 1)


func test_rooms_and_stairs_per_floor() -> void:
	assert_false(MapScreen.rooms_for_map("mansion", 0).is_empty())
	assert_false(MapScreen.rooms_for_map("mansion", 1).is_empty())
	assert_eq(MapScreen.stairs_for_map("mansion", 0).size(), 1)
	assert_eq(MapScreen.stairs_for_map("mansion", 1).size(), 1)


func test_map_is_selected_by_scene() -> void:
	assert_eq(MapScreen.map_id_for_scene("res://scenes/main.tscn"), "mansion")
	assert_eq(MapScreen.map_id_for_scene("res://scenes/game.tscn"), "hospital")
	assert_eq(MapScreen.map_id_for_scene("res://scenes/raso.tscn"), "raso")
	assert_eq(MapScreen.map_id_for_scene("res://scenes/motel.tscn"), "motel")


func test_hospital_map_is_single_floor_and_complete() -> void:
	var floors := MapScreen.floor_names_for_map("hospital")
	assert_eq(floors.size(), 1, "L'hospital ha de tenir una sola planta accessible al mapa")
	assert_eq(String(floors[0]), "PLANTA BAIXA",
		"La planta accessible és la baixa; les superiors existeixen però estan tallades")
	var stairs := MapScreen.stairs_for_map("hospital", 0)
	assert_eq(stairs.size(), 1, "El mapa ha de marcar l'escala tallada cap a la planta 1")
	assert_contains(String(stairs[0].get("label", "")), "tallada",
		"L'escala del mapa ha d'avisar que és tallada")
	var rooms := MapScreen.rooms_in_map("hospital")
	assert_eq(rooms.size(), HOSPITAL_ROOM_NAMES.size(), "L'hospital ha de tenir totes les sales")
	var names: Array = []
	for r in rooms:
		names.append(String(r.name))
	for expected in HOSPITAL_ROOM_NAMES:
		assert_true(names.has(expected), "Falta la sala '%s' al mapa de l'hospital" % expected)
	var bounds := MapScreen.bounds_for_map("hospital")
	assert_eq(float(bounds.x0), -32.0)
	assert_eq(float(bounds.x1), 32.0)
	assert_eq(float(bounds.z0), -28.0)
	assert_eq(float(bounds.z1), 28.0)


func test_map_screen_builds() -> void:
	var mapa := _instantiate_map()
	assert_true(mapa._btn_global != null, "Hi ha d'haver el botó GLOBAL")
	assert_true(mapa._btn_provincial != null, "Hi ha d'haver el botó PROVINCIAL")
	assert_true(mapa._btn_local != null, "Hi ha d'haver el botó LOCAL")
	assert_true(mapa._btn_global.disabled, "GLOBAL ha d'estar inhabilitat")
	assert_false(mapa._btn_provincial.disabled, "PROVINCIAL ha d'estar habilitat")
	assert_false(mapa._btn_local.disabled, "LOCAL ha d'estar habilitat")
	assert_true(mapa._btn_floor0 != null and mapa._btn_floor1 != null, "Hi ha d'haver els botons de planta")
	mapa._set_view_mode("provincial")
	assert_true(mapa._provincial_map.visible, "La pestanya PROVINCIAL ha de mostrar el plànol provincial")
	assert_false(mapa._canvas.visible, "El plànol local s'ha d'amagar en mode provincial")
	assert_false(mapa._floor_row.visible, "El selector de planta no toca al mapa provincial")
	mapa._set_view_mode("local")
	assert_true(mapa._canvas.visible, "En tornar a LOCAL s'ha de recuperar el plànol de l'escena")
	assert_false(mapa._provincial_map.visible, "El mapa provincial s'ha d'amagar en mode local")


func test_map_cycles_floor_only_with_multiple_floors() -> void:
	var mapa := _instantiate_map()
	mapa._active_map = "mansion"
	var inicial: int = mapa._floor
	mapa._cycle_floor()
	assert_eq(mapa._floor, 1 - inicial)
	mapa._cycle_floor()
	assert_eq(mapa._floor, inicial)
	mapa._active_map = "hospital"
	mapa._floor = 0
	mapa._cycle_floor()
	assert_eq(mapa._floor, 0, "Amb una sola planta no s'ha de poder canviar")


# --- Etiquetes i zoom del plànol ---------------------------------------------

func _raso_room(room_name: String) -> Dictionary:
	for r in MapScreen.rooms_in_map("raso"):
		if String(r.name) == room_name:
			return r
	return {}


func _make_canvas(view: Vector2) -> MapScreen.MapCanvas:
	var canvas := MapScreen.MapCanvas.new()
	Engine.get_main_loop().root.add_child(canvas)
	track(canvas)
	canvas.size = view
	return canvas


func test_raso_map_labels_only_points_of_interest() -> void:
	# Carrers, esplanada i barris de cases no han de portar text.
	for room_name in ["Passeig de l'Hospital", "Passeig de l'Església",
			"Accés a l'Aparcament", "Passeig del Sud", "Carrer Major", "Esplanada industrial",
			"Barri de cases (oest)", "Barri de cases (sud)", "Barri de cases (est)"]:
		var room := _raso_room(room_name)
		assert_false(room.is_empty(), "Falta la zona '%s' al mapa del Raso" % room_name)
		assert_eq(MapScreen.room_label(room), "",
			"'%s' no ha de portar etiqueta al mapa" % room_name)
	# Els punts d'interès reals sí que en porten.
	for room_name in ["Hospital General", "Església", "Ajuntament", "Plaça Major",
			"Motel", "Mercat (antiga gasolinera)"]:
		var room := _raso_room(room_name)
		assert_false(room.is_empty(), "Falta la zona '%s' al mapa del Raso" % room_name)
		assert_ne(MapScreen.room_label(room), "",
			"'%s' ha de portar etiqueta al mapa" % room_name)
	assert_eq(MapScreen.room_label(_raso_room("Mercat (antiga gasolinera)")), "Mercat",
		"El mercat ha de fer servir l'etiqueta curta")
	# Sense camp `label`, es manté el nom complet (com abans).
	assert_eq(MapScreen.room_label(MapScreen.rooms_in_map("hospital")[0]), "Magatzem oest")


func test_map_canvas_starts_zoomed_on_player_and_returns_to_full_view() -> void:
	var view := Vector2(680, 430)
	var canvas := _make_canvas(view)
	canvas.set_bounds(MapScreen.bounds_for_map("raso"))
	canvas.rooms = MapScreen.rooms_for_map("raso", 0)
	canvas.focus_xz = Vector2(0.0, -4.0)
	canvas.has_player = true
	canvas.reset_view()

	var fit: float = canvas._fit_scale(view)
	assert_gt(fit, 0.0, "La mida de dibuix ha de ser vàlida")
	var default_zoom: float = canvas._default_zoom(view, fit)
	assert_gt(default_zoom, 1.0, "El mapa s'ha d'obrir amb zoom, no amb la vista sencera")
	canvas._set_zoom(default_zoom)
	var center_zoomed := canvas.view_center_at(default_zoom)
	assert_true(center_zoomed.distance_to(canvas.focus_xz) < 0.001,
		"Amb zoom el jugador ha de quedar centrat")

	# La roda cap avall allunya fins a la vista completa de sempre.
	for i in range(60):
		canvas._set_zoom(canvas._current_zoom() / 1.18)
	assert_eq(canvas.zoom, 1.0, "El zoom no ha de baixar de la vista completa")
	var bounds := MapScreen.bounds_for_map("raso")
	var bounds_center := Vector2(
		(float(bounds.x0) + float(bounds.x1)) * 0.5,
		(float(bounds.z0) + float(bounds.z1)) * 0.5)
	assert_true(canvas.view_center_at(1.0).distance_to(bounds_center) < 0.001,
		"A la vista completa el plànol ha d'estar centrat al mapa")


func test_raso_labels_do_not_overlap() -> void:
	var view := Vector2(680, 430)
	var canvas := _make_canvas(view)
	canvas.set_bounds(MapScreen.bounds_for_map("raso"))
	canvas.rooms = MapScreen.rooms_for_map("raso", 0)
	canvas.floor = 0
	canvas.has_player = false
	var layouts := canvas.label_layouts(view, 1.0)
	assert_gt(layouts.size(), 5, "El mapa del Raso ha de conservar les etiquetes dels llocs")
	for i in range(layouts.size()):
		for j in range(i + 1, layouts.size()):
			var a: Rect2 = layouts[i]["rect"]
			var b: Rect2 = layouts[j]["rect"]
			assert_false(a.intersects(b), "Les etiquetes '%s' i '%s' no es poden solapar" % [
				String(layouts[i]["text"]), String(layouts[j]["text"])])
	var texts: Array = []
	for layout in layouts:
		texts.append(String(layout["text"]))
	assert_false(texts.has("Carrer Major"), "El Carrer Major no ha de portar etiqueta")
	assert_false(texts.has("Esplanada industrial"),
		"L'Esplanada industrial no ha de portar etiqueta")
	assert_true(texts.has("Plaça Major"), "La Plaça Major ha de conservar l'etiqueta")


func test_every_zone_has_description_and_valid_kind() -> void:
	var valid_kinds := ["room", "corridor", "building", "market", "street", "plaza",
		"sand", "water", "terrain", "rubble", "stairs"]
	for map_id in MapScreen.map_ids():
		for room in MapScreen.rooms_in_map(map_id):
			var room_name := String(room.name)
			assert_true(valid_kinds.has(MapScreen.room_kind(room)),
				"%s / %s: tipus de zona vàlid (%s)" % [map_id, room_name, MapScreen.room_kind(room)])
			assert_true(not MapScreen.room_desc(room).strip_edges().is_empty(),
				"%s / %s: cada zona ha de tenir descripció per al ratolí" % [map_id, room_name])
		var floors := MapScreen.floor_names_for_map(map_id)
		for f in range(floors.size()):
			for s in MapScreen.stairs_for_map(map_id, f):
				assert_true(not MapScreen.room_desc(s).strip_edges().is_empty(),
					"%s: cada escala ha de tenir descripció per al ratolí" % map_id)


func test_hover_shows_description_only_under_mouse() -> void:
	var view := Vector2(1000, 680)
	var canvas := _make_canvas(view)
	canvas.set_bounds(MapScreen.bounds_for_map("raso"))
	canvas.rooms = MapScreen.rooms_for_map("raso", 0)
	canvas.stairs = MapScreen.stairs_for_map("raso", 0)
	canvas.floor = 0
	canvas.zoom = 1.0
	canvas.has_player = false
	# Sense ratolí a sobre no hi ha cap zona ressaltada ni cap text.
	assert_true(canvas.hovered_room.is_empty(),
		"Sense ratolí no s'ha de mostrar cap descripció")
	var church: Dictionary = {}
	for r in canvas.rooms:
		if String(r.name) == "Església":
			church = r
			break
	assert_false(church.is_empty(), "Falta l'Església al mapa del Raso")
	var wx := (float(church.x0) + float(church.x1)) * 0.5
	var wz := (float(church.z0) + float(church.z1)) * 0.5
	var pt := canvas.screen_point(wx, wz, view, 1.0)
	canvas.hover_at_screen(pt)
	assert_eq(String(canvas.hovered_room.get("name", "")), "Església",
		"El ratolí sobre l'església l'ha de ressaltar")
	assert_contains(MapScreen.room_desc(canvas.hovered_room), "catacumbes",
		"La descripció de l'església ha d'explicar l'edifici")
	assert_eq(String(canvas.room_at_screen(pt).get("name", "")), "Església",
		"room_at_screen ha de trobar la mateixa zona")
	# Fora de les zones delimitades no s'ha de mostrar cap descripció.
	canvas.hover_at_screen(Vector2(4.0, 4.0))
	assert_true(canvas.hovered_room.is_empty(),
		"Fora de les zones no hi ha descripció")
	# En sortir el ratolí del plànol, el rètol es neteja.
	canvas.hover_at_screen(pt)
	canvas._on_mouse_exited()
	assert_true(canvas.hovered_room.is_empty(),
		"En sortir el ratolí es neteja el rètol de la zona")


func test_map_panel_uses_large_layout_and_floor_label() -> void:
	var mapa := _instantiate_map()
	assert_true(mapa._panel.custom_minimum_size.x >= 820.0,
		"El panell del mapa ha de ser gran i llegible")
	assert_true(mapa._canvas.is_inside_tree(), "El plànol local ha d'estar a l'arbre")
	mapa._active_map = "mansion"
	mapa._floor = 0
	mapa._refresh()
	assert_eq(mapa._canvas.floor_label, "PLANTA BAIXA",
		"El plànol ha de portar la planta actual a la cantonada")
	assert_true(mapa._canvas.floor_label == "PLANTA BAIXA"
		and mapa._canvas.visible, "El plànol local s'ha de veure")
