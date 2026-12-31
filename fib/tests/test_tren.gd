@tool
extends McpTestSuite
## El tren de La Estación a Puerto Hundido: la missió que l'engega, el bitllet, on baixa el jugador i el cotxe
## on es puja.

const PDATA := preload("res://scripts/provincial_map_data.gd")
const Registry := preload("res://scripts/locations/location_registry.gd")
const FROM := &"ciudad_caos"
const TO := &"puerto_hundido"
const PARTS := {"bateria": 3, "corretja_motor": 1, "kit_reparacio": 2, "combustible": 20}
const STEPS := ["Com tenim", "Tres bateries", "La corretja", "Dos kits", "20 litres"]


func suite_name() -> String:
	return "tren"


func setup() -> void:
	_restart()


func teardown() -> void:
	DialogueManager.end_dialogue()
	GameState.take_pending_arrival()
	DayNight.day = 1
	DayNight.set_time(8.0)
	_restart()


func _restart() -> void:
	GameState.start_new_character("Prova tren", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	DialogueManager.flags.clear()
	QuestManager.load_quests()


func _run_train() -> void:
	DialogueManager.set_flag(TrainLine.RUNNING, true)
	GameState.discover_provincial_location(TO)


func _say(npc: StringName, labels: Array) -> bool:
	DialogueManager.end_dialogue()
	DialogueManager.start_dialogue(npc, "")
	for label: String in labels:
		var index := -1
		var choices: Array = DialogueManager.get_available_choices()
		while not choices.is_empty() and bool(choices[0].get("advance", false)):
			DialogueManager.select_choice(0)
			choices = DialogueManager.get_available_choices()
		for i in choices.size():
			if String(choices[i]["label"]).begins_with(label):
				index = i
		if index < 0:
			DialogueManager.end_dialogue()
			return false
		DialogueManager.select_choice(index)
	DialogueManager.end_dialogue()
	return true


func _start_repairs() -> void:
	assert_true(_say(&"estacion_mecanico", ["I el cotxe", "Me n'encarrego"]))
	assert_true(QuestManager.is_active(&"quarta_via"))
	assert_true(GameState.is_provincial_location_discovered(TO), "Et diu on porta la via")
	for id: String in PARTS:
		GameState.force_add_item(ItemDB.by_id(StringName(id)), PARTS[id])
	assert_true(_say(&"estacion_mecanico", STEPS))
	for id: String in PARTS:
		assert_eq(GameState.inventory.count_of(StringName(id)), 0, id)


# --- La missió ----------------------------------------------------------------------

func test_the_quest_ends_with_a_running_train() -> void:
	_start_repairs()
	assert_false(_say(&"estacion_mecanico", ["Com tenim", "Engega"]), "Falta la Horda")
	GameState.inventory.vaines = 80
	assert_true(_say(&"estacion_corrales", ["Vull que deixeu", "Aquí les tens"]))
	assert_eq(GameState.inventory.vaines, 0)
	assert_false(TrainLine.is_running())
	assert_true(_say(&"estacion_mecanico", ["Com tenim", "Engega"]))
	assert_true(TrainLine.is_running())
	assert_true(QuestManager.is_reward_claimed(&"quarta_via"))


## Hi ha quatre maneres de passar pels corrals, i regatejar malament en tanca una.
func test_the_ways_past_the_corrals() -> void:
	DialogueManager.set_flag("tren_encarrec", true)
	GameState.inventory.vaines = 0
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 1)
	assert_false(_say(&"estacion_corrales", ["Vull que deixeu", "Aquí les tens"]), "Sense diners, no")
	assert_true(_say(&"estacion_corrales", ["Vull que deixeu", "Qui viatja"]))
	assert_false(bool(DialogueManager.get_flag("tren_via", false)))
	assert_false(_say(&"estacion_corrales", ["Vull que deixeu", "Qui viatja"]), "No es torna a regatejar")
	DialogueManager.set_flag("estacion_esclavista_tancat", true)
	assert_true(_say(&"estacion_corrales", ["Vull que deixeu", "El Mayoral"]))
	assert_true(bool(DialogueManager.get_flag("tren_via", false)))
	_restart()
	DialogueManager.set_flag("tren_encarrec", true)
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 40)
	assert_true(_say(&"estacion_corrales", ["Vull que deixeu", "Qui viatja"]))
	assert_true(bool(DialogueManager.get_flag("tren_via", false)))
	_restart()
	DialogueManager.set_flag("tren_encarrec", true)
	DialogueManager.set_flag("estacion_elcorralero_mort", true)
	assert_true(_say(&"estacion_mecanico", ["Com tenim", "El Corralero ja"]), "Mort, tampoc no l'atura")


# --- El bitllet ---------------------------------------------------------------------

func test_the_train_is_the_cheap_and_fast_way() -> void:
	assert_false(bool(TrainLine.evaluate(FROM, TO)["ok"]), "Encara no va")
	_run_train()
	GameState.inventory.vaines = 500
	var train := TrainLine.evaluate(FROM, TO)
	var caravan := Caravan.evaluate(FROM, TO)
	assert_true(bool(train["ok"]))
	assert_true(train["price"] * 2 < caravan["price"] and train["hours"] * 2.0 < caravan["hours"])
	for to: StringName in PDATA.capitals():
		if to != TO:
			assert_false(bool(TrainLine.evaluate(FROM, to)["ok"]), "%s: la via no hi arriba" % to)
	assert_false(bool(TrainLine.evaluate(&"raso", TO)["ok"]))


func test_a_trip_there_and_back() -> void:
	_run_train()
	GameState.inventory.vaines = 100
	for leg: Array in [[FROM, TO, "puerto_hundido"], [TO, FROM, "caos_estacion"]]:
		var before := GameState.inventory.vaines
		var hours := DayNight.total_hours()
		var journey := Journey.start(leg[0], leg[1], TravelInfo.TRAIN)
		assert_true(bool(journey.result["ok"]), journey.result["reason"])
		assert_eq(journey.kind(), Journey.TRAIN)
		assert_false(journey.escort)
		journey.advance(1.0)
		assert_eq(GameState.inventory.vaines, before - int(journey.result["price"]))
		assert_true(absf(DayNight.total_hours() - hours - journey.result["hours"]) < 0.01)
		assert_eq(journey.result["scene_path"], SceneTransitions.scene_path(leg[2]))
		assert_eq(GameState.take_pending_arrival(), StringName(String(Registry.by_id(leg[2]).train["arrival"])))
		GameState.road.clear()


func test_no_ticket_no_ride() -> void:
	_run_train()
	GameState.inventory.vaines = 0
	var info := TravelInfo.describe(FROM, TO, TravelInfo.TRAIN)
	assert_false(bool(info["can_go"]))
	assert_contains("\n".join(info["lines"]), "Bitllet")
	assert_false(bool(Journey.start(FROM, TO, TravelInfo.TRAIN).result["ok"]), "Al tren no s'hi va d'escorta")


# --- Les parades ----------------------------------------------------------------------

func test_the_stops_have_a_car_to_board() -> void:
	for id: StringName in TrainLine.STOPS:
		var def := Registry.by_id(TrainLine.STOPS[id])
		assert_eq(StringName(def.provincial), id)
		var arrival: Vector3 = SceneTransitions.arrival(StringName(String(def.train["arrival"])))["position"]
		var car := TrainCar.new()
		car.setup(def.train)
		Engine.get_main_loop().root.add_child(car)
		track(car)
		var away := car.to_local(arrival).abs()
		assert_true(away.z > 2.0 and away.length() < car.reach, "%s: es baixa al costat del tren (%s)" % [id, away])
		assert_eq(car.find_child("Automotor", true, false) != null, not def.train.has("trestle"), "%s: aturat, només és a La Estación" % id)
		DialogueManager.set_flag(TrainLine.RUNNING, true)
		assert_true(car.find_child("Automotor", true, false) != null, "%s: quan va, hi és" % id)
		DialogueManager.set_flag(TrainLine.RUNNING, false)


func test_the_map_opens_on_the_other_end() -> void:
	assert_eq(TrainLine.other_end(FROM), TO)
	assert_eq(TrainLine.other_end(TO), FROM)
	assert_eq(TrainLine.other_end(&"raso"), &"")
