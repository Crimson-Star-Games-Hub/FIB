@tool
extends McpTestSuite
## La carretera: les escenes de mig viatge estan ben muntades i s'hi pot passar a peu, els enemics es
## recorden, el viatge es pot desar i reprendre, i el camió d'una escorta es pot salvar o perdre.

const WORLD := preload("res://scripts/travel/road/road_world.gd")
const TABLE := "res://scripts/travel/road/carretera_%s.gd"
const PLACES: Array[String] = ["bandits", "gossos", "comboi", "escorta", "os", "supermercat", "gasolinera"]
const CAR := VehicleCatalog.UTILITARI
const MIN_PIECES := 12

var _reduced := false


func suite_name() -> String:
	return "carretera"


func setup() -> void:
	_reduced = GameSettings.access[&"reduced_motion"]
	_restart()


func teardown() -> void:
	GameSettings.access[&"reduced_motion"] = _reduced
	GameState.take_pending_arrival()
	DayNight.day = 1
	DayNight.set_time(8.0)
	_restart()


func _restart() -> void:
	RoadTerrain.shape_for(false, [])
	GameState.start_new_character("Prova carretera", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	GameState.woke_up = true
	DialogueManager.flags.clear()
	QuestManager.load_quests()


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _world(place: String) -> Node3D:
	var world: Node3D = WORLD.new()
	world.set("dades", load(TABLE % place))
	world.set("fusiona", false)
	track(world)
	_root().add_child(world)
	return world


func _encounter(world: Node3D) -> RoadEncounter:
	var out := RoadEncounter.new()
	track(out)
	_root().add_child(out)
	out.setup(world)
	return out


## Viatge en cotxe cap a Granada amb l'esdeveniment triat, aturat a la primera parada.
func _drive(event := "carretera_tallada") -> Journey:
	GameState.discover_provincial_location(&"granada")
	GameState.vehicles.grant(CAR, "raso", Vector3(70.0, 0.0, 74.0), 0.0, 30.0)
	GameState.road.forced = event
	return Journey.start(&"raso", &"granada", CAR)


func _road_choice(event: String, kind: String) -> Dictionary:
	for choice: Dictionary in TravelEvents.all()[event]["nodes"][TravelEvents.START]["choices"]:
		if choice.has("scene") and kind in choice.get("modes", [kind]):
			return choice
	return {}


func _screen() -> TravelScreen:
	var screen := TravelScreen.new()
	track(screen)
	_root().add_child(screen)
	return screen


func _press(panel: ChoicePanel, words: String) -> void:
	for i in panel._actions.size():
		if (panel._choices.get_child(i) as Button).text.contains(words):
			panel._actions[i].call()
			return
	assert_true(false, "No hi ha cap resposta que digui «%s»" % words)


# --- El lloc -----------------------------------------------------------------------

func _check_place(place: String) -> void:
	var world := _world(place)
	assert_true((world.get("posades") as Array).size() >= MIN_PIECES, "%s: massa buida" % place)
	assert_eq(Array(MaquetaCheck.new().run(world)), [], "%s: defectes" % place)
	for row: Array in world.call("taula", "PECES", []):
		if String(row[0]).begins_with("RV_"):
			assert_true(ReservaAssets.catalog().has(row[0]), "%s: no existeix %s" % [place, row[0]])
	for row: Array in world.call("taula", "BOTI", []):
		assert_true(row[0] == "" or ReservaAssets.catalog().has(row[0]), "%s: no existeix %s" % [place, row[0]])
	# Les peces sòlides no tapen ni l'arribada ni el lloc de cap enemic.
	var spots: Array = [[world.call("taula", "ARRIBADA", []), "arribada"]]
	for enemy: Dictionary in world.call("taula", "ENEMICS", []):
		for p: Array in enemy["ruta"]:
			var at := RoadTerrain.at(p[0], p[1])
			spots.append([[at.x, at.y, at.z], "enemic a %s" % str(p)])
	for person: Dictionary in world.call("taula", "GENT", []):
		var at := RoadTerrain.at(person["pos"][0], person["pos"][1])
		spots.append([[at.x, at.y, at.z], person["nom"]])
	for piece: Dictionary in world.get("posades"):
		for shape: CollisionShape3D in (piece["node"] as Node3D).find_children("*", "CollisionShape3D", true, false):
			var box := shape.shape as BoxShape3D
			for spot: Array in spots:
				var local := shape.global_transform.affine_inverse() * Vector3(spot[0][0], shape.global_position.y, spot[0][2])
				var top := shape.global_position.y + box.size.y * 0.5
				var floor_y := shape.global_position.y - box.size.y * 0.5
				if floor_y > float(spot[0][1]) + 1.9 or top < float(spot[0][1]) + 0.3:
					continue  # És un sostre o el terra.
				var inside: bool = absf(local.x) < box.size.x * 0.5 + 0.35 and absf(local.z) < box.size.z * 0.5 + 0.35
				assert_false(inside, "%s: %s dins de %s" % [place, spot[1], piece["nom"]])


func test_bandits_place() -> void:
	_check_place("bandits")


func test_dogs_place() -> void:
	_check_place("gossos")


func test_convoy_place() -> void:
	_check_place("comboi")


func test_escort_place() -> void:
	_check_place("escorta")


func test_bear_place() -> void:
	_check_place("os")


func test_supermarket_place() -> void:
	_check_place("supermercat")


func test_petrol_station_place() -> void:
	_check_place("gasolinera")


## Cap paret, camió ni barricada no es fica dins d'una altra peça sòlida (les `RV_*` no les mira la revisió
## de les maquetes).
func test_solid_pieces_do_not_overlap() -> void:
	for place in PLACES:
		var world := _world(place)
		var boxes: Array = []
		for piece: Dictionary in world.get("posades"):
			var body := (piece["node"] as Node3D).get_node_or_null("Collision")
			if body == null:
				continue
			for shape: CollisionShape3D in body.get_children():
				boxes.append([piece, {"xf": shape.global_transform.orthonormalized(), "half": (shape.shape as BoxShape3D).size * 0.5}])
		var check := MaquetaCheck.new()
		for i in boxes.size():
			for j in range(i + 1, boxes.size()):
				# Els mòduls del kit d'obra estan fets per encaixar a les cantonades.
				if boxes[i][0]["node"] == boxes[j][0]["node"] or (String(boxes[i][0]["nom"]).begins_with("KC_Mod") and String(boxes[j][0]["nom"]).begins_with("KC_Mod")):
					continue
				var bite := check._bite(boxes[i][1], boxes[j][1])
				assert_true(bite < 0.2, "%s: %s amb %s, %.2f m" % [place, boxes[i][0]["nom"], boxes[j][0]["nom"], bite])


func test_terrain_is_flat_on_the_road_and_closed_by_hills() -> void:
	for z in range(-70, 71, 5):
		assert_true(is_equal_approx(RoadTerrain.at(0.0, z).y, RoadTerrain.ASPHALT_Y), "L'asfalt és pla")
		assert_true(RoadTerrain.height(RoadTerrain.at(1.0, z).x, z) < 0.0, "La terra no surt per sobre de l'asfalt")
		for side in [-1.0, 1.0]:
			assert_true(RoadTerrain.at(side * 5.0, z).y < 0.1, "El voral ha de ser planer")
			assert_true(RoadTerrain.at(side * 44.0, z).y > 3.0, "El turó tapa el que hi ha darrere")


# --- Els enemics -------------------------------------------------------------------

func test_the_dead_are_remembered_until_the_next_road() -> void:
	var world := _world("gossos")
	var first := _encounter(world)
	assert_eq(first.left(), 4)
	assert_false(first.is_clear())
	for id in ["carretera_0", "carretera_1", "carretera_2"]:
		GameState.mark_enemy_dead(StringName(id), Vector3.ZERO, 0.0)
	var second := _encounter(world)
	assert_eq(second.left(), 1, "Només en queda un de viu")
	GameState.mark_enemy_dead(&"carretera_3", Vector3.ZERO, 0.0)
	assert_true(_encounter(world).is_clear())
	GameState.mark_enemy_dead(&"gos_bunker_0", Vector3.ZERO, 0.0)
	GameState.road.clear_site()
	assert_eq(_encounter(world).left(), 4, "A la pròxima carretera tothom és nou")
	assert_false(GameState.get_dead_enemy(&"gos_bunker_0").is_empty(), "La resta de morts no es toca")


func test_clearing_the_road_is_announced_once() -> void:
	var encounter := _encounter(_world("comboi"))
	var times: Array = []
	encounter.cleared.connect(func() -> void: times.append(1))
	for enemy: Enemy in encounter._enemies.duplicate():
		enemy.take_damage(Attribute.PLOM, 9999.0)
	assert_true(encounter.is_clear())
	assert_eq(times.size(), 1)


func test_bandits_do_not_know_you_are_there() -> void:
	var encounter := _encounter(_world("bandits"))
	assert_eq(encounter.left(), 4)
	for npc: NPC in encounter._enemies:
		assert_true(npc.is_hostile())
		assert_false(npc.is_in_combat(), "%s encara no ha vist ningú" % npc.display_name)
	var seer: NPC = encounter._enemies[0]
	seer._awareness.call_for_help(Vector3(0.0, 0.0, 10.0))
	assert_true(encounter._enemies.slice(1).any(func(npc: NPC) -> bool: return npc._awareness.senses.is_alerted()),
		"Els de la colla s'avisen")


## L'escena de debò: s'hi arriba amb el cotxe, sense res de la carretera anterior, i en carregar es conserva.
func test_the_scene_starts_clean_and_a_load_does_not() -> void:
	var journey := _drive("gossos_al_voral")
	journey.enter_road("gossos_al_voral", _road_choice("gossos_al_voral", Journey.VEHICLE))
	GameState.mark_enemy_dead(&"carretera_1", Vector3.ZERO, 0.0)
	GameState.actor_states["carretera_0"] = {"hp": 5.0, "hour": DayNight.total_hours(), "place": [0.0, 0.0, -40.0, 0.0]}
	var scene := _scene()
	assert_eq(scene.encounter.left(), 4, "Els de l'altra carretera no hi tenen res a veure")
	assert_true(GameState.road.journey == journey, "El viatge continua a mitges")
	assert_false(GameState.road.travelling)
	var car := scene.get_children().filter(func(n: Node) -> bool: return n is RoadVehicle)
	assert_eq(car.size(), 1, "El cotxe és a la vora")
	var player := scene.get_node("Player") as Node3D
	assert_true(player.global_position.distance_to((car[0] as Node3D).global_position) < 6.0)
	scene.get_parent().remove_child(scene)
	GameState.mark_enemy_dead(&"carretera_1", Vector3.ZERO, 0.0)
	assert_eq(_scene().encounter.left(), 3, "En carregar una partida, els morts hi són")


func _scene() -> Node3D:
	var scene: Node3D = (load(SceneTransitions.scene_path("carretera")) as PackedScene).instantiate()
	track(scene)
	_root().add_child(scene)
	return scene


# --- Els llocs amb gent --------------------------------------------------------------

func _folk(encounter: RoadEncounter) -> Array[NPC]:
	return encounter._folk


func test_people_are_peaceful_and_never_block_the_way() -> void:
	for place in ["supermercat", "gasolinera"]:
		var world := _world(place)
		var encounter := _encounter(world)
		assert_true(encounter.is_clear(), "%s: sempre es pot marxar" % place)
		assert_eq(_folk(encounter).size(), (world.call("taula", "GENT", []) as Array).size())
		for npc in _folk(encounter):
			assert_false(npc.is_hostile(), npc.display_name)
			assert_true(FileAccess.file_exists("res://dialogues/%s.json" % npc.dialogue_id), "%s ha de tenir conversa" % npc.display_name)


func test_hitting_one_angers_them_all() -> void:
	var encounter := _encounter(_world("gasolinera"))
	_folk(encounter)[1].take_damage(Attribute.PLOM, 5.0)
	encounter._physics_process(0.1)
	for npc in _folk(encounter):
		assert_true(npc.is_hostile(), npc.display_name)
	assert_false(encounter.has_owner(), "Ja no queda ningú a qui robar d'amagat")


func _owned_boxes(scene: Node) -> Array:
	return scene.get_children().filter(func(n: Node) -> bool: return n is LootContainer and (n as LootContainer).stealing.is_valid())


## Agafar el que té amo és robar, tret que te n'hagin donat permís; el permís no val per a la pròxima carretera.
func test_owned_things_are_stolen_unless_allowed() -> void:
	var journey := _drive("gasolinera_del_pou")
	journey.enter_road("gasolinera_del_pou", _road_choice("gasolinera_del_pou", Journey.VEHICLE))
	var scene := _scene()
	var boxes := _owned_boxes(scene)
	assert_eq(boxes.size(), 4)
	var box: LootContainer = boxes[0]
	assert_eq(box._interact_verb(), "Robar [E]")
	DialogueManager.set_flag("carretera_permis", true)
	assert_eq(box._interact_verb(), "Obrir [E]")
	GameState.road.clear_site()
	assert_false(bool(DialogueManager.get_flag("carretera_permis", false)), "La pròxima vegada és un altre lloc")


func test_the_warehouse_dogs_are_a_favour_to_amparo() -> void:
	var journey := _drive("supermercat_habitat")
	journey.enter_road("supermercat_habitat", _road_choice("supermercat_habitat", Journey.VEHICLE))
	var scene := _scene()
	assert_eq(scene.encounter.left(), 3)
	for dog: Enemy in scene.encounter._enemies.duplicate():
		dog.take_damage(Attribute.PLOM, 9999.0)
	assert_true(bool(DialogueManager.get_flag("carretera_gossos_morts", false)))
	assert_true(DialogueManager.start_dialogue(&"carretera_amparo", "Amparo"))
	assert_contains(String(DialogueManager.get_current_node().get("text", "")), "Fa estona que no els sento")
	DialogueManager.end_dialogue()


# --- L'escorta ---------------------------------------------------------------------

func test_the_escort_starts_as_a_battle_with_two_guards() -> void:
	var encounter := _encounter(_world("escorta"))
	for npc: NPC in encounter._enemies:
		assert_true(npc.is_in_combat(), "Han vingut pel camió")
	var guards := encounter.get_children().filter(func(n: Node) -> bool: return n is NPC and (n as NPC).is_companion)
	assert_eq(guards.size(), 2)


func test_the_truck_can_be_lost() -> void:
	var truck := RoadTruck.new()
	track(truck)
	_root().add_child(truck)
	truck.setup(100.0)
	var lost: Array = []
	truck.lost.connect(func() -> void: lost.append(1))
	assert_eq(truck.take_damage_from(Attribute.PLOM, 40.0, &"player"), 0.0, "El foc amic no li fa res")
	assert_eq(truck.take_damage_from(Attribute.PLOM, 60.0, &"enemy"), 60.0)
	assert_false(truck.is_dead())
	assert_eq(truck.take_damage_from(Attribute.PLOM, 60.0, &"enemy"), 40.0)
	assert_true(truck.is_dead())
	assert_eq(truck.take_damage_from(Attribute.PLOM, 60.0, &"enemy"), 0.0)
	assert_eq(lost.size(), 1, "Només es perd un cop")
	assert_false(truck.is_in_group("defended"), "Ningú no dispara a un camió cremat")


func test_gunmen_shoot_at_the_truck_and_brawlers_do_not() -> void:
	var encounter := _encounter(_world("escorta"))
	var truck := RoadTruck.new()
	track(truck)
	_root().add_child(truck)
	truck.setup(100.0)
	truck.global_position = RoadTerrain.at(0.0, -17.0)
	for guard: Node in encounter.get_children():
		if guard is NPC and (guard as NPC).is_companion:
			guard.remove_from_group("companions")
	for npc: NPC in encounter._enemies:
		npc._hostility._select_hostile_target(1.0)
		var gun: bool = npc._npc_combat.is_ranged(npc.combat_weapon)
		assert_eq(npc._hostility.combat_target == truck, gun, "%s amb %s" % [npc.display_name, npc.combat_weapon])


func test_going_as_escort_always_means_a_fight() -> void:
	GameState.discover_provincial_location(&"granada")
	GameState.inventory.vaines = 0
	var hp := GameState.health.current_hp()
	var journey := Journey.start(&"ciudad_caos", &"granada", TravelInfo.CARAVAN)
	assert_true(journey.escort)
	assert_eq(journey.stops[0]["id"], "escorta")
	assert_true(GameState.health.current_hp() >= hp, "Ja no es paga amb salut en sortir")
	_restart()
	GameState.discover_provincial_location(&"granada")
	GameState.inventory.add_vaines(900)
	for i in 40:
		GameState.inventory.vaines = 900
		for stop in Journey.start(&"ciudad_caos", &"granada", TravelInfo.CARAVAN).stops:
			assert_ne(stop["id"], "escorta", "Qui paga no defensa res")


# --- El viatge a mitges --------------------------------------------------------------

func test_the_road_interrupts_the_trip_and_gives_it_back() -> void:
	GameSettings.access[&"reduced_motion"] = false
	var journey := _drive()
	var screen := _screen()
	var entered: Array = []
	var arrived: Array = []
	screen.road_entered.connect(func(j: Journey) -> void: entered.append(j))
	screen.arrived.connect(func(j: Journey) -> void: arrived.append(j))
	var before: float = DayNight.total_hours()
	screen.open_for(journey)
	while not screen.is_stopped():
		screen._process(0.1)
	_press(screen._panel, "Aturar el cotxe")
	assert_eq(entered, [journey])
	assert_eq(journey.road["scene"], "bandits")
	assert_eq(GameState.pending_arrival, Journey.ROAD_ARRIVAL)
	assert_true(absf(DayNight.total_hours() - before - journey.hours * journey.at) < 0.01, "A la carretera és l'hora que toca")
	screen.resume(journey, "next")
	assert_contains(screen._panel._text.text, "cuneta")
	assert_true(journey.road.is_empty())
	assert_eq(GameState.pending_arrival, &"fast_travel_granada", "Torna a anar a Granada")
	_press(screen._panel, "Continuar")
	var seconds := 0.0
	while arrived.is_empty() and seconds < 40.0:
		if screen.is_stopped():
			# Un segon esdeveniment, si n'hi ha: qualsevol resposta que no torni a baixar a la carretera.
			for i in screen._panel._actions.size():
				var button := screen._panel._choices.get_child(i) as Button
				if not button.disabled and not button.text.contains("a la carretera"):
					screen._panel._actions[i].call()
					break
		else:
			screen._process(0.1)
		seconds += 0.1
	assert_eq(arrived.size(), 1)
	assert_true(DayNight.total_hours() - before >= journey.hours - 0.01, "Han passat totes les hores")


func test_a_trip_can_be_saved_on_the_road() -> void:
	var journey := _drive()
	assert_false(SaveGame.can_save(), "Mentre es mira el mapa, no")
	journey.advance(0.4)
	journey.next_stop = 1
	journey.dice.randf()
	journey.enter_road("carretera_tallada", _road_choice("carretera_tallada", Journey.VEHICLE))
	GameState.road.travelling = false
	assert_true(SaveGame.can_save(), "A la carretera, sí")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save_data()))
	var luck := journey.dice.randf()
	_restart()
	assert_eq(GameState.road.journey, null)
	GameState.restore_from_save_data(saved)
	var back := GameState.road.journey
	assert_true(back != null)
	assert_eq([back.from, back.to, back.mode, back.kind()], [&"raso", &"granada", CAR, Journey.VEHICLE])
	assert_eq(back.stops.size(), journey.stops.size())
	for i in back.stops.size():
		assert_eq(back.stops[i]["id"], journey.stops[i]["id"])
		assert_true(is_equal_approx(back.stops[i]["at"], journey.stops[i]["at"]), "La parada és al mateix lloc")
	assert_eq([back.at, back.next_stop], [0.4, 1])
	assert_eq(back.dice.randf(), luck, "Carregar no canvia la sort")
	assert_eq(back.leave_road("next_turn"), {"event": "carretera_tallada", "node": "recular"})
	assert_eq(GameState.pending_arrival, &"fast_travel_granada")
	assert_eq(back.result["scene_path"], journey.result["scene_path"])


func test_every_way_out_has_a_text() -> void:
	for case: Array in [["carretera_tallada", Journey.VEHICLE], ["carretera_tallada", Journey.WALK], ["gossos_al_voral", Journey.VEHICLE],
			["gossos_al_voral", Journey.WALK], ["comboi_caigut", Journey.VEHICLE], ["comboi_caigut", Journey.WALK], ["escorta", Journey.CARAVAN],
			["os_a_la_carretera", Journey.VEHICLE], ["os_a_la_carretera", Journey.WALK]]:
		var journey := _drive()
		for exit in Journey.EXITS:
			journey.enter_road(case[0], _road_choice(case[0], case[1]))
			var out := journey.leave_road(exit)
			assert_true(TravelEvents.all()[case[0]]["nodes"].has(out["node"]), "%s (%s): %s" % [case[0], case[1], exit])


func test_turning_round_shows_its_price_and_is_always_possible() -> void:
	var journey := _drive()
	journey.enter_road("carretera_tallada", _road_choice("carretera_tallada", Journey.VEHICLE))
	assert_eq(RoadsideScreen.turn_label(journey), "Fer mitja volta (3 hores, 4 L).")
	GameState.vehicles.add_litres(CAR, -100.0)
	var screen := RoadsideScreen.new()
	track(screen)
	_root().add_child(screen)
	var left: Array = []
	screen.left.connect(func(exit: String) -> void: left.append(exit))
	screen.open_for(false)
	_press(screen._panel, "mitja volta")
	screen.open_for(true)
	_press(screen._panel, "Seguir el viatge")
	assert_eq(left, ["next_turn", "next"])


func test_the_map_waits_until_the_trip_is_over() -> void:
	var journey := _drive()
	journey.enter_road("carretera_tallada", _road_choice("carretera_tallada", Journey.VEHICLE))
	var info := TravelInfo.describe(&"raso", &"ciudad_caos")
	assert_false(bool(info["can_go"]))
	assert_contains("\n".join(info["lines"]), "a mig camí")
