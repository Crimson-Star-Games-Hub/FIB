@tool
extends McpTestSuite
## Caravana entre capitals: preus, hores, escorta, avís de missions que vencen, parades i que ningú no es
## quedi tancat enlloc.

const PDATA := preload("res://scripts/provincial_map_data.gd")
const Registry := preload("res://scripts/locations/location_registry.gd")
const MARGIN := 0.5


func suite_name() -> String:
	return "caravan"


func setup() -> void:
	GameState.start_new_character("Prova caravana", GameState.GENDER_MALE, {})
	GameState.inventory.spend_vaines(GameState.inventory.vaines)


func teardown() -> void:
	GameState.take_pending_arrival()
	DayNight.day = 1
	DayNight.set_time(8.0)
	GameState.start_new_character("Prova caravana", GameState.GENDER_MALE, {})
	# La Successió que venç pel camí deixa en Carlos governant i en Javier mort.
	DialogueManager.flags.clear()
	QuestManager.load_quests()


func test_numbers_follow_the_distance() -> void:
	for from_id: StringName in PDATA.capitals():
		for to_id: StringName in PDATA.capitals():
			if from_id == to_id:
				continue
			GameState.discover_provincial_location(to_id)
			var trip := Caravan.evaluate(from_id, to_id)
			var way := "%s > %s" % [from_id, to_id]
			assert_true(bool(trip["ok"]), way)
			assert_eq(trip["km"], PDATA.distance_km(to_id, from_id), way)
			assert_true(int(trip["km"]) > 100 and int(trip["km"]) < 1200, "%s: %d km" % [way, trip["km"]])
			assert_true(float(trip["hours"]) > 6.0 and float(trip["hours"]) < 48.0, "%s: %.1f h" % [way, trip["hours"]])
			assert_true(int(trip["price"]) >= 20 and int(trip["price"]) <= 300, "%s: %d Vaines" % [way, trip["price"]])
	assert_true(PDATA.distance_km(&"ciudad_caos", &"granada") < PDATA.distance_km(&"granada", &"barcelona"))


func test_only_from_a_capital_to_a_known_one() -> void:
	assert_false(bool(Caravan.evaluate(&"ciudad_caos", &"granada")["ok"]), "Encara no la coneix")
	GameState.discover_provincial_location(&"granada")
	assert_true(bool(Caravan.evaluate(&"ciudad_caos", &"granada")["ok"]))
	assert_false(bool(Caravan.evaluate(&"raso", &"granada")["ok"]), "D'El Raso no en surt cap")
	assert_false(bool(Caravan.evaluate(&"ciudad_caos", &"ciudad_caos")["ok"]))
	assert_false(bool(Caravan.evaluate(&"ciudad_caos", &"raso")["ok"]))


func test_paying_spends_vaines_and_hours_but_not_health() -> void:
	GameState.discover_provincial_location(&"granada")
	GameState.inventory.add_vaines(400)
	var hp := GameState.health.current_hp()
	var before := DayNight.total_hours()
	var journey := Journey.start(&"ciudad_caos", &"granada", TravelInfo.CARAVAN)
	var trip := journey.result
	assert_true(bool(trip["ok"]))
	assert_false(bool(trip["escort"]))
	assert_true(absf(DayNight.total_hours() - before) < 0.01, "En sortir encara no ha passat cap hora")
	journey.advance(1.0)
	assert_eq(GameState.inventory.vaines, 400 - int(trip["price"]))
	assert_true(absf(DayNight.total_hours() - before - float(trip["hours"])) < 0.01, "Han de passar les hores del camí")
	assert_true(GameState.health.current_hp() >= hp)
	assert_eq(GameState.take_pending_arrival(), &"fast_travel_granada")
	assert_true(GameState.is_provincial_location_discovered(&"ciudad_caos"), "D'on se surt se sap tornar")


func test_nobody_gets_trapped_without_money() -> void:
	var here: StringName = &"ciudad_caos"
	for i in 3:
		for next: StringName in PDATA.capitals():
			if next == here:
				continue
			GameState.discover_provincial_location(next)
			var trip := Caravan.depart(here, next)
			assert_true(bool(trip["ok"]) and bool(trip["escort"]), "Sense Vaines s'hi va d'escorta")
			here = next


func test_warns_about_quests_that_would_expire() -> void:
	var quest: StringName = QuestManager.get_quests()[0]
	QuestManager._deadlines[quest] = DayNight.total_hours() + 5.0
	assert_true(Caravan.quests_lost_in(4.0).is_empty())
	assert_eq(Caravan.quests_lost_in(6.0), [QuestManager.quest_name(quest)] as Array[String])
	GameState.discover_provincial_location(&"granada")
	GameState.inventory.add_vaines(400)
	var info := TravelInfo.describe(&"ciudad_caos", &"granada", TravelInfo.CARAVAN)
	assert_true(bool(info["late"]))
	assert_contains("\n".join(info["lines"]), QuestManager.quest_name(quest))
	QuestManager._deadlines.erase(quest)


func test_map_only_sells_seats_when_a_driver_opened_it() -> void:
	GameState.discover_provincial_location(&"granada")
	GameState.inventory.add_vaines(400)
	var walking := TravelInfo.describe(&"ciudad_caos", &"granada")
	assert_false(bool(walking["can_go"]))
	assert_contains("\n".join(walking["lines"]), "caravana")
	var riding := TravelInfo.describe(&"ciudad_caos", &"granada", TravelInfo.CARAVAN)
	assert_true(bool(riding["can_go"]))
	assert_contains(riding["button"], "VAINES")
	GameState.inventory.spend_vaines(400)
	assert_contains(TravelInfo.describe(&"ciudad_caos", &"granada", TravelInfo.CARAVAN)["button"], "ESCORTA")
	assert_eq(TravelInfo.hours_text(9.2), "9 hores")
	assert_eq(TravelInfo.hours_text(25.0), "1 dia i 1 hora")


func test_dialogue_opens_the_caravan_map() -> void:
	var asked: Array = []
	var listen := func() -> void: asked.append(true)
	DialogueManager.caravan_requested.connect(listen)
	DialogueManager._handle_action("open_caravan")
	DialogueManager.caravan_requested.disconnect(listen)
	assert_eq(asked.size(), 1)
	var mapa := MapScreen.new()
	Engine.get_main_loop().root.add_child(mapa)
	track(mapa)
	mapa.open_caravan()
	assert_eq(mapa._map_label.text, "· MAPA GLOBAL")
	assert_contains(mapa._prov_rations_label.text, "VAINES")
	mapa.open()
	assert_false(mapa._mode == TravelInfo.CARAVAN, "Obrir el mapa amb la tecla no ven passatges")


func test_every_capital_has_a_stop_near_the_arrival() -> void:
	for capital: StringName in PDATA.capitals():
		var def = Registry.by_id(String(PDATA.location(capital)["scene_id"]))
		assert_true(def.caravan.has("position") and def.caravan.has("yaw") and def.caravan.has("look"),
			"%s no té parada de caravana" % capital)
		var arrival: Vector3 = SceneTransitions.arrival(PDATA.travel_arrival(&"raso", capital))["position"]
		assert_true(arrival.distance_to(def.caravan["position"]) < 20.0, "%s: la parada és massa lluny" % capital)


## El traginer ha de tenir terra sota els peus i no pot néixer dins de cap peça.
func test_drivers_stand_on_solid_ground() -> void:
	for id: String in ["granada", "zaragoza", "puerto_hundido", "m_zero", "barcelona"]:
		var at: Vector3 = Registry.by_id(id).caravan["position"]
		var world := MaquetaCheck.open_world(id, Engine.get_main_loop().root)
		var ground := -INF
		var truck := false
		# Amb relleu, el terra és una malla: la cota surt de la taula i del desnivell.
		at = world.call("puja", at)
		for row: Array in world.call("taula", "TERRES", []):
			var top := float((world.call("puja", Vector3(at.x, row[4], at.z)) as Vector3).y)
			if Rect2(row[0], row[2], row[1] - row[0], row[3] - row[2]).has_point(Vector2(at.x, at.z)) and top <= at.y + MARGIN:
				ground = maxf(ground, top)
		for shape: CollisionShape3D in world.find_children("*", "CollisionShape3D", true, false):
			var box := shape.shape as BoxShape3D
			if box == null or shape.get_parent() is Area3D:
				continue
			var local := shape.global_transform.affine_inverse() * at
			var half := box.size * 0.5
			if absf(local.x) > half.x or absf(local.z) > half.z:
				continue
			var top := (shape.global_transform * Vector3(local.x, half.y, local.z)).y
			var base := (shape.global_transform * Vector3(local.x, -half.y, local.z)).y
			if top <= at.y + MARGIN:
				ground = maxf(ground, top)
			else:
				assert_true(base > at.y + 1.9, "%s: el traginer és dins de %s" % [id, shape.get_path()])
		for placed: Dictionary in world.get("posades"):
			truck = truck or placed["nom"] == "SCO_CamionCaravana"
		assert_true(truck or id == "puerto_hundido", "%s: falta el camió" % id)
		assert_true(at.y - ground < MARGIN, "%s: el traginer no té terra (%.2f)" % [id, ground])
		world.free()


## La Successió pot vèncer a mig camí: la notícia espera, i el jugador arriba on anava.
func test_succession_can_expire_on_the_road() -> void:
	GameState.discover_provincial_location(&"granada")
	GameState.inventory.add_vaines(400)
	QuestManager.start_quest(&"successio")
	QuestManager._deadlines[&"successio"] = DayNight.total_hours() + 2.0
	Journey.start(&"ciudad_caos", &"granada", TravelInfo.CARAVAN).advance(1.0)
	assert_false(QuestManager.is_active(&"successio"), "El termini ha vençut pel camí")
	assert_ne(DialogueManager.pending_chronicle(), &"", "La crònica queda pendent de llegir")
	assert_eq(GameState.take_pending_arrival(), &"fast_travel_granada", "Res no desvia el viatge")
