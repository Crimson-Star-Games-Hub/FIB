@tool
extends McpTestSuite
## Proves de l'orientació per ruta del HUD: el waypoint apunta al portal o
## escala següent quan l'objectiu és en una altra escena o planta, i al mateix
## objectiu quan ja s'hi és. Inclou el cas Ajuntament → clavegueram → búnker,
## les escales de l'Ajuntament i de la mansió i els portals de tots els interiors.

const QUEST_MANAGER_PATH := "res://scripts/quest_manager.gd"


func suite_name() -> String:
	return "route_guidance"


func setup() -> void:
	GameState.clear_modals()
	GameState.start_new_character("Prova ruta", GameState.GENDER_MALE, {})
	GameSettings.reset_defaults()


func teardown() -> void:
	GameState.clear_modals()
	QuestManager.reset_quests()
	QuestManager.load_quests()


func _guidance(objective: Dictionary, map_id: String, floor: int,
		x: float, z: float) -> Dictionary:
	return QuestWaypoints.guidance_for(objective, map_id, floor, x, z)


func test_every_portal_endpoint_is_inside_its_map() -> void:
	var count := 0
	for link in SceneTransitions.portal_links():
		var link_dict: Dictionary = link
		for side in ["a", "b"]:
			var endpoint: Dictionary = link_dict.get(side, {})
			assert_false(endpoint.is_empty(),
				"El portal %s/%s ha de tenir coordenades" % [link_dict.get("id", ""), side])
			assert_true(QuestWaypoints.is_inside_map_bounds(endpoint),
				"El portal %s/%s ha de ser dins del seu mapa: %s" % [
					link_dict.get("id", ""), side, str(endpoint)])
			assert_ne(String(endpoint.get("label", "")), "",
				"El portal %s/%s ha de tenir etiqueta" % [link_dict.get("id", ""), side])
			count += 1
	assert_gt(count, 20, "Totes les escenes connectades han de tenir portals declarats")


func test_ajuntament_to_sewer_and_bunker_routes_step_by_step() -> void:
	var inhibitor := QuestWaypoints.for_objective(&"despertar", "activar_inhibidor")
	var in_top := _guidance(inhibitor, "ajuntament", 3, 2.0, -8.0)
	assert_eq(String(in_top.get("kind", "")), "stairs",
		"Des de la planta tercera de l'Ajuntament cal baixar per l'escala")
	assert_eq(String(in_top.get("label", "")), "Escala ↓")
	var in_ground := _guidance(inhibitor, "ajuntament", 0, 0.0, 7.0)
	assert_eq(String(in_ground.get("kind", "")), "portal")
	assert_eq(String(in_ground.get("label", "")), "Sortida a El Raso",
		"A la planta baixa cal anar cap a la porta de l'Ajuntament")
	assert_true(absf(float(in_ground.get("x", -1.0))) < 0.2)
	assert_true(absf(float(in_ground.get("z", 0.0)) - 8.15) < 0.2)
	var in_raso := _guidance(inhibitor, "raso", 0, 19.0, -30.0)
	assert_eq(String(in_raso.get("kind", "")), "portal")
	assert_eq(String(in_raso.get("label", "")), "Tapa del clavegueram",
		"Un cop a El Raso cal anar fins a la tapa del clavegueram")
	assert_true(absf(float(in_raso.get("x", 0.0)) - 2.5) < 0.2)
	assert_true(absf(float(in_raso.get("z", 0.0)) - 58.0) < 0.2)
	var in_sewer := _guidance(inhibitor, "clavegueram", 0, 0.0, 28.0)
	assert_eq(String(in_sewer.get("kind", "")), "portal")
	assert_eq(String(in_sewer.get("label", "")), "Porta del búnker",
		"Dins el clavegueram cal anar fins a la porta del búnker")
	assert_true(absf(float(in_sewer.get("x", 0.0)) - 24.8) < 0.2)
	var in_bunker := _guidance(inhibitor, "bunker", 0, 0.0, 14.0)
	assert_eq(String(in_bunker.get("kind", "")), "objective",
		"Dins el búnker la fletxa apunta directament a la sala de control")
	assert_eq(String(in_bunker.get("label", "")), "Sala de control")
	assert_true(absf(float(in_bunker.get("z", 0.0)) + 20.0) < 0.2)


func test_any_interior_points_to_its_exit_first() -> void:
	var inhibitor := QuestWaypoints.for_objective(&"despertar", "activar_inhibidor")
	var cases := [
		["hospital", 0, 0.0, 0.0, "Sortida a El Raso"],
		["esglesia", 0, 0.0, 14.0, "Sortida a El Raso"],
		["catacumbes", 0, 0.0, 25.0, "Sortida a l'església"],
		["motel", 0, -17.0, 0.0, "Sortida a El Raso"],
		["fabrica_conserves", 0, -12.0, -8.0, "Sortida a El Raso"],
		["fabrica_hierros", 0, -12.0, -8.0, "Sortida a El Raso"],
		["fabrica_textiles", 0, -12.0, -8.0, "Sortida a El Raso"],
		["casa_raso", 0, 0.0, 4.6, "Sortida al carrer"],
		["platja_naufragi", 0, 0.0, 74.0, "Tornar a El Raso"],
	]
	for case in cases:
		var step := _guidance(inhibitor, String(case[0]), int(case[1]),
			float(case[2]), float(case[3]))
		assert_eq(String(step.get("kind", "")), "portal",
			"Des de %s cal indicar un portal de sortida" % case[0])
		assert_eq(String(step.get("label", "")), String(case[4]),
			"El portal de sortida de %s no coincideix" % case[0])


func test_alcalde_waypoint_guides_inside_town_hall() -> void:
	var mayor := QuestWaypoints.for_objective(&"despertar", "parlar_amb_alcalde")
	assert_eq(String(mayor.get("map", "")), "ajuntament",
		"El waypoint de l'Alcalde ha de ser dins l'Ajuntament")
	assert_eq(int(mayor.get("floor", 0)), 3)
	var from_raso := _guidance(mayor, "raso", 0, 0.0, 0.0)
	assert_eq(String(from_raso.get("label", "")), "Ajuntament",
		"Des d'El Raso cal anar fins a la porta de l'Ajuntament")
	assert_true(absf(float(from_raso.get("x", 0.0)) - 19.0) < 0.2)
	var from_ground := _guidance(mayor, "ajuntament", 0, 0.0, 7.2)
	assert_eq(String(from_ground.get("kind", "")), "stairs")
	assert_eq(String(from_ground.get("label", "")), "Escala ↑",
		"Dins l'Ajuntament cal pujar les escales fins al despatx de l'Alcalde")
	var from_top := _guidance(mayor, "ajuntament", 3, 0.0, 0.0)
	assert_eq(String(from_top.get("kind", "")), "objective")
	assert_eq(String(from_top.get("label", "")), "Alcalde")
	assert_true(absf(float(from_top.get("z", 0.0)) + 8.35) < 0.2)


func test_mansion_waypoint_uses_stairs_between_floors() -> void:
	var upstairs := QuestWaypoints.for_objective(&"financament_empresa", "puja_segona_planta")
	var from_ground := _guidance(upstairs, "mansion", 0, 0.0, 0.0)
	assert_eq(String(from_ground.get("kind", "")), "stairs")
	assert_eq(String(from_ground.get("label", "")), "Escala ↑",
		"A la planta baixa de la mansió cal anar cap a l'escala")
	var from_top := _guidance(upstairs, "mansion", 1, 0.0, 0.0)
	assert_eq(String(from_top.get("kind", "")), "objective")
	assert_eq(String(from_top.get("label", "")), "Galeria nord")
	var back_down := QuestWaypoints.for_objective(&"financament_empresa", "tornar_planta_baixa")
	var from_first := _guidance(back_down, "mansion", 1, 0.0, 0.0)
	assert_eq(String(from_first.get("kind", "")), "stairs")
	assert_eq(String(from_first.get("label", "")), "Escala ↓",
		"Des de la planta primera cal baixar les escales")


func test_hud_uses_route_guidance_without_another_zone_text() -> void:
	var hud_text := FileAccess.get_file_as_string("res://scripts/hud.gd")
	assert_contains(hud_text, "QuestWaypoints.guidance_for",
		"El HUD ha de demanar el següent pas de la ruta")
	assert_contains(hud_text, "MapScreen.floor_for_map_y",
		"El HUD ha de distingir la planta actual per orientar les escales")
	assert_false(hud_text.contains("una altra zona"),
		"El HUD ja no ha de dir «una altra zona» quan hi ha una ruta")
