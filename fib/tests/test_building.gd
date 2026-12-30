@tool
extends McpTestSuite
## Tests del sistema de construcció: estat desat, col·locació, costos, magatzem
## i mode de construcció, en una sala buida de prova.

const ZONE := &"prova_construccio"
const SIZE := Vector3(6.0, 3.0, 8.0)
const CHAIR := &"raso/armchair"
const TABLE := &"raso/coffee_table"
const EYE := Vector3(0.0, 1.6, 3.0)
const FAR_AWAY := Vector3(50.0, 0.0, 50.0)

var _zone: BuildZone


func suite_name() -> String:
	return "building"


func setup() -> void:
	GameState.building.clear()
	GameState.cheat_free_build = true
	_zone = _make_zone()


func teardown() -> void:
	GameState.building.clear()
	GameState.cheat_free_build = false
	GameState.build_mode = false
	GameState.clear_modals()


func _make_zone(defaults: Array = []) -> BuildZone:
	var tree := Engine.get_main_loop() as SceneTree
	var holder := track(Node3D.new()) as Node3D
	tree.root.add_child(holder)
	return BuildZone.create(holder, {
		"id": ZONE, "title": "Prova", "pos": Vector3(200.0, 0.0, 200.0), "size": SIZE,
		"defaults": defaults,
		"clear_boxes": [AABB(Vector3(-0.6, 0.0, 3.0), Vector3(1.2, 2.2, 1.0))],
	})


func _at(x: float, z: float, y := 0.0) -> Transform3D:
	return Transform3D(Basis(), Vector3(x, y, z))


func _look(from: Vector3, to: Vector3) -> Vector3:
	return (to - from).normalized()


func _event(action: StringName) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


# --- Forma i col·locació --------------------------------------------------------

func test_shape_uses_the_real_model_and_not_its_box() -> void:
	var table := BuildShape.of(TABLE)
	assert_false(table.is_empty(), "La tauleta ha de tenir model")
	assert_true(table.overlaps(_at(0.1, 0.0), table, _at(0.0, 0.0)), "Dues taules al mateix lloc xoquen")
	assert_false(table.overlaps(_at(3.0, 0.0), table, _at(0.0, 0.0)), "Separades no xoquen")
	var hit := table.ray(table.aabb.get_center() + Vector3.UP * 2.0, Vector3.DOWN)
	assert_false(hit.is_empty(), "Mirant avall s'ha de trobar el tauler")
	assert_gt((hit["normal"] as Vector3).y, 0.7, "El tauler mira amunt")


func test_floor_piece_stands_on_the_floor() -> void:
	var place := BuildPlacer.propose(_zone, CHAIR, EYE, _look(EYE, Vector3.ZERO), 0.0, false)
	var xform: Transform3D = place["xform"]
	var box := xform * BuildShape.of(CHAIR).aabb
	assert_true(absf(box.position.y) < 0.001, "La butaca ha de tocar a terra")
	assert_true(Vector2(box.get_center().x, box.get_center().z).length() < 0.02, "Ha d'anar on es mira")
	assert_eq(int(place["support"]), 0)
	assert_eq(BuildPlacer.problem(_zone, CHAIR, xform, 0, EYE * Vector3(1, 0, 1)), "")


func test_floor_piece_slides_along_the_wall() -> void:
	var eye := Vector3(1.5, 1.6, 0.0)
	var place := BuildPlacer.propose(_zone, CHAIR, eye, _look(eye, Vector3(3.0, 0.5, 0.0)), 0.0, false)
	var box: AABB = (place["xform"] as Transform3D) * BuildShape.of(CHAIR).aabb
	assert_true(absf(box.end.x - SIZE.x * 0.5) < 0.001, "Arran de paret, sense travessar-la")
	assert_true(absf(box.position.y) < 0.001)


func test_piece_can_stand_on_another_one() -> void:
	var table := _zone.build(TABLE, _at(0.0, 0.0))
	var top := BuildShape.of(TABLE).ray(BuildShape.of(TABLE).aabb.get_center() + Vector3.UP * 2.0, Vector3.DOWN)
	var eye := Vector3(0.0, 1.6, 1.5)
	var place := BuildPlacer.propose(_zone, CHAIR, eye, _look(eye, top["position"]), 0.0, false)
	assert_eq(int(place["support"]), table.uid, "La taula l'aguanta")
	assert_gt((place["xform"] as Transform3D).origin.y, 0.2, "Ha de quedar a sobre, no a terra")


func test_wall_piece_hangs_flat_from_every_wall() -> void:
	var id := &"raso/painting"
	for normal: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		# De costat: la porta de prova ocupa el mig de la paret del fons.
		var eye := Vector3(1.8, 1.6, 0.0)
		var place := BuildPlacer.propose(_zone, id, eye, -normal, 0.0, false)
		var xform: Transform3D = place["xform"]
		assert_true(xform.basis.z.dot(normal) > 0.99, "El quadre ha de mirar cap a la sala")
		assert_eq(BuildPlacer.problem(_zone, id, xform, 0, FAR_AWAY), "")
		var box := xform * BuildShape.of(id).aabb
		var axis := 0 if absf(normal.x) > 0.5 else 2
		var gap := SIZE[axis] * 0.5 - maxf(absf(box.position[axis]), absf(box.end[axis]))
		assert_true(gap >= 0.0 and gap < 0.01, "Ha de tocar la paret: %f" % gap)


func test_ceiling_piece_hangs_from_the_ceiling() -> void:
	var place := BuildPlacer.propose(_zone, &"raso/ceiling_lamp", EYE, _look(EYE, Vector3(0, 3, 0)), 0.0, false)
	var box: AABB = (place["xform"] as Transform3D) * BuildShape.of(&"raso/ceiling_lamp").aabb
	assert_true(absf(box.end.y - SIZE.y) < 0.001)


func test_partitions_make_corners_and_rows() -> void:
	var wall := &"struct/wall"
	_zone.build(wall, _at(0.0, 0.0))
	assert_eq(BuildPlacer.problem(_zone, wall, _at(2.0, 0.0), 0, FAR_AWAY), "", "Una al costat de l'altra")
	var across := Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(1.0, BuildPlacer.JOINT_LIFT, 1.0))
	assert_eq(BuildPlacer.problem(_zone, wall, across, 0, FAR_AWAY), "", "I en cantonada")
	assert_contains(BuildPlacer.problem(_zone, wall, _at(0.5, 0.0), 0, FAR_AWAY), "Topa amb")


func test_invalid_places_are_explained() -> void:
	_zone.build(CHAIR, _at(1.0, 0.0))
	assert_contains(BuildPlacer.problem(_zone, CHAIR, _at(1.1, 0.1), 0, FAR_AWAY), "Topa amb")
	assert_eq(BuildPlacer.problem(_zone, CHAIR, _at(9.0, 0.0), 0, FAR_AWAY), "No hi cap")
	assert_eq(BuildPlacer.problem(_zone, CHAIR, _at(0.0, 3.5), 0, FAR_AWAY), "Ha de quedar lliure",
		"El pas de la porta no es pot tapar")
	assert_eq(BuildPlacer.problem(_zone, CHAIR, _at(-1.5, 0.0), 0, Vector3(-1.5, 0.0, 0.1)), "Hi ets tu al mig")


# --- Zona, magatzem i costos -----------------------------------------------------

func test_moving_a_table_carries_what_is_on_top() -> void:
	var table := _zone.build(TABLE, _at(0.0, 0.0))
	var top := _zone.build(CHAIR, _at(0.0, 0.0, 0.5), table.uid)
	_zone.move(table.uid, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(2.0, 0.0, 1.0)))
	assert_true(top.position.is_equal_approx(Vector3(2.0, 0.5, 1.0)), "El de sobre ha de seguir la taula")
	assert_true(absf(top.rotation.y - PI * 0.5) < 0.001)
	assert_true(_zone.store(table.uid))
	assert_eq(_zone.piece_count(), 0, "El que hi havia a sobre no pot quedar flotant")
	assert_eq(_zone.stored_count(CHAIR), 1)
	assert_eq(_zone.stored_count(TABLE), 1)


func test_costs_storage_and_refund() -> void:
	GameState.cheat_free_build = false
	var inventory := GameState.inventory.to_save_data()
	GameState.inventory.clear()
	var price := BuildCosts.cost(CHAIR)
	assert_false(price.is_empty(), "Tota peça costa alguna cosa")
	assert_eq(_zone.build_blocker(CHAIR), "Et falten materials")
	assert_true(_zone.build(CHAIR, _at(0.0, 0.0)) == null, "Sense materials no es construeix")
	for item in price:
		GameState.force_add_item(ItemDB.by_id(item), int(price[item]))
	var chair := _zone.build(CHAIR, _at(0.0, 0.0))
	assert_true(chair != null)
	for item in price:
		assert_false(GameState.has_item(item), "S'han de gastar els materials")
	assert_true(_zone.store(chair.uid))
	chair = _zone.build(CHAIR, _at(0.0, 0.0))
	assert_true(chair != null, "Del magatzem surt de franc")
	var refund := _zone.scrap(chair.uid)
	assert_false(refund.is_empty(), "Desmuntar torna materials")
	for item in refund:
		assert_true(int(refund[item]) <= int(price[item]), "No es pot guanyar material construint i desmuntant")
		assert_true(GameState.has_item(item, int(refund[item])))
	GameState.inventory.restore_from_save_data(inventory)


func test_every_cost_uses_real_items() -> void:
	for material in BuildCosts.RECIPES:
		for item in BuildCosts.RECIPES[material]:
			assert_true(ItemDB.by_id(item) != null, "Material desconegut: %s" % item)


func test_limits() -> void:
	_zone.piece_limit = 1
	_zone.build(CHAIR, _at(0.0, 0.0))
	assert_eq(_zone.build_blocker(CHAIR), "La zona és plena")
	assert_true(_zone.build(CHAIR, _at(2.0, 0.0)) == null)


func test_built_cupboards_start_empty_and_keep_what_you_leave() -> void:
	var piece := _zone.build(&"raso/nightstand", _at(0.0, 0.0))
	var loot := piece.container()
	assert_true(loot != null, "La tauleta serveix per desar coses")
	assert_false(piece.has_contents(), "Construir armaris no pot regalar botí")
	loot.configure_loot(loot.kind, [], [{"id": &"cargols", "count": 1}], 0.0, 0, 0, 0, 0, loot.persistent_id)
	assert_eq(_zone.removal_blocker(piece.uid), "Buida'l abans")
	assert_true(_zone.scrap(piece.uid).is_empty(), "Amb coses a dins no es desmunta")
	assert_false(_zone.store(piece.uid))


# --- Guardat -----------------------------------------------------------------------

func test_state_survives_json_and_drops_unknown_pieces() -> void:
	var chair := _zone.build(CHAIR, Transform3D(Basis(Vector3.UP, 0.5), Vector3(1.0, 0.0, -1.0)))
	GameState.building.store(ZONE, TABLE)
	var data: Dictionary = JSON.parse_string(JSON.stringify(GameState.building.to_save_data()))
	(data[String(ZONE)]["pieces"] as Array).append({"id": "raso/no_existeix", "uid": 90})
	var state := BuildState.new()
	state.restore(data)
	assert_eq(state.pieces(ZONE).size(), 1, "Una peça desconeguda es descarta")
	var record := state.piece(ZONE, chair.uid)
	assert_true(BuildState.record_transform(record).is_equal_approx(chair.transform))
	assert_eq(state.stored_count(ZONE, TABLE), 1)
	assert_gt(state.add(ZONE, BuildState.make_record(CHAIR, Vector3.ZERO, 0.0)), chair.uid,
		"Els uid no es repeteixen")


func test_save_data_includes_building_and_new_character_clears_it() -> void:
	_zone.build(CHAIR, _at(0.0, 0.0))
	var world: Dictionary = GameState.to_save_data()["world"]
	assert_true((world["building"] as Dictionary).has(String(ZONE)))
	GameState._reset_character_state(false)
	assert_false(GameState.building.is_started(ZONE), "Una partida nova comença sense res construït")


func test_defaults_are_only_placed_once() -> void:
	GameState.building.clear()
	var defaults := [{"id": CHAIR, "pos": Vector3.ZERO, "original": true}]
	var first := _make_zone(defaults)
	assert_eq(first.piece_count(), 1)
	first.store(first.pieces()[0].uid)
	assert_eq(_make_zone(defaults).piece_count(), 0, "El que has tret no torna a aparèixer")


func test_motel_room_starts_with_valid_furniture() -> void:
	var holder := track(Node3D.new()) as Node3D
	(Engine.get_main_loop() as SceneTree).root.add_child(holder)
	var room: Dictionary = MotelLayout.ROOMS[MotelLayout.BUILD_ROOM - 1]
	assert_eq(int(room["num"]), MotelLayout.BUILD_ROOM)
	var zone := MotelBuildRoom.build(room, holder, [])
	assert_eq(zone.piece_count(), MotelBuildRoom.default_pieces().size())
	for other in zone.pieces():
		var piece := other as BuildPiece
		assert_eq(BuildPlacer.problem(zone, piece.id, piece.transform, 0, FAR_AWAY, [piece.uid]), "",
			"%s ha d'estar ben posada" % piece.id)


# --- Mode ----------------------------------------------------------------------------

func _start_mode() -> BuildMode:
	var mode := _zone.mode
	mode.step = BuildMode.Step.BROWSE
	GameState.build_mode = true
	return mode


func _aim(mode: BuildMode, local_target: Vector3) -> void:
	var eye := _zone.to_global(EYE)
	mode.update_aim(eye, _zone.to_global(local_target) - eye, _zone.to_global(EYE * Vector3(1, 0, 1)))


func test_place_move_store_and_scrap_with_actions() -> void:
	var mode := _start_mode()
	mode.begin(CHAIR)
	_aim(mode, Vector3.ZERO)
	assert_true(mode.handle_action(_event(&"attack")))
	assert_eq(_zone.piece_count(), 1)
	assert_eq(mode.step, BuildMode.Step.PLACE, "Es pot continuar posant la mateixa peça")
	_aim(mode, Vector3.ZERO)
	mode.handle_action(_event(&"attack"))
	assert_eq(_zone.piece_count(), 1, "On ja n'hi ha una no se'n pot posar cap més")
	mode.handle_action(_event(&"block"))
	assert_eq(mode.step, BuildMode.Step.BROWSE)

	var chair: BuildPiece = _zone.pieces()[0]
	_aim(mode, Vector3(0.0, 0.45, 0.0))
	assert_eq(mode.target, chair, "Mirant-la queda triada")
	mode.handle_action(_event(&"attack"))
	mode.handle_action(_event(&"build_rotate_right"))
	_aim(mode, Vector3(-1.5, 0.0, -1.0))
	mode.handle_action(_event(&"attack"))
	assert_true(chair.position.x < -1.0, "La butaca s'ha mogut")
	assert_eq(float(GameState.building.piece(ZONE, chair.uid)["x"]), chair.position.x, "I el canvi queda desat")

	_aim(mode, chair.position + Vector3(0.0, 0.45, 0.0))
	mode.handle_action(_event(&"attack"))
	_aim(mode, Vector3(1.5, 0.0, 0.0))
	var before := BuildState.record_transform(GameState.building.piece(ZONE, chair.uid))
	mode.handle_action(_event(&"pause"))
	assert_true(chair.transform.is_equal_approx(before), "Cancel·lar la torna on era")

	_aim(mode, chair.position + Vector3(0.0, 0.45, 0.0))
	mode.handle_action(_event(&"reload"))
	assert_eq(_zone.piece_count(), 1, "Desmuntar demana confirmació")
	mode.handle_action(_event(&"reload"))
	assert_eq(_zone.piece_count(), 0)


func test_combat_actions_never_reach_the_player() -> void:
	var mode := _start_mode()
	for action in BuildMode.SWALLOWED:
		assert_true(mode.handle_action(_event(action)), "%s s'ha de quedar al mode" % action)
	assert_false(mode.handle_action(_event(&"move_forward")), "Caminar segueix funcionant")


func test_general_key_help_hides_while_building() -> void:
	var view := track(HudVisibility.new()) as HudVisibility
	var none: Array[Control] = []
	view.add_block(&"help", none, func() -> bool: return true)
	assert_true(view.wants(&"help"))
	GameState.build_mode = true
	assert_false(view.wants(&"help"), "El mode ja ensenya les seves tecles")


func test_actions_are_registered() -> void:
	for action in [&"build_mode", &"build_catalog", &"build_rotate_left", &"build_rotate_right", &"build_snap"]:
		assert_true(InputMap.has_action(action), "Falta %s" % action)
		assert_false(ControlBindings.action_info(action).is_empty(), "%s ha de ser remapejable" % action)
