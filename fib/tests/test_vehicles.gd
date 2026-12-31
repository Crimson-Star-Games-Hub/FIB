@tool
extends McpTestSuite
## Vehicles: litres, racions i hores d'un viatge; maleter amb límit de pes; el cotxe és sempre on s'ha deixat;
## la missió «Sota la lona» i on es troba combustible.

const PDATA := preload("res://scripts/provincial_map_data.gd")
const Registry := preload("res://scripts/locations/location_registry.gd")
const Rewards := preload("res://scripts/factory_rewards.gd")
const CAR := VehicleCatalog.UTILITARI
const PIECES := {"bateria": 3, "corretja_motor": 1, "combustible": 10}
const STEPS := ["Connectar-hi", "Muntar-hi", "Abocar-hi"]


func suite_name() -> String:
	return "vehicles"


func setup() -> void:
	_restart()


func teardown() -> void:
	DialogueManager.end_dialogue()
	GameState.take_pending_arrival()
	DayNight.day = 1
	DayNight.set_time(8.0)
	_restart()


func _restart() -> void:
	GameState.start_new_character("Prova vehicles", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	DialogueManager.flags.clear()
	QuestManager.load_quests()


func _give(id: StringName, count: int) -> void:
	GameState.force_add_item(ItemDB.by_id(id), count)


## Cotxe a El Raso amb el dipòsit ple.
func _own_car(litres := 30.0) -> void:
	GameState.vehicles.grant(CAR, "raso", Vector3(70.0, 0.0, 74.0), 0.0, litres)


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


# --- El viatge -----------------------------------------------------------------

func test_a_trip_spends_litres_rations_and_hours() -> void:
	_own_car()
	_give(PDATA.RATION_ID, 3)
	GameState.discover_provincial_location(&"granada")
	var hours := DayNight.total_hours()
	var hp := GameState.health.current_hp()
	var rations := GameState.inventory.count_of(PDATA.RATION_ID)
	var journey := Journey.start(&"raso", &"granada", CAR)
	journey.advance(1.0)
	var trip := journey.result
	assert_true(bool(trip["ok"]), trip["reason"])
	assert_eq(trip["km"], PDATA.distance_km(&"raso", &"granada"))
	assert_true(absf(GameState.vehicles.litres(CAR) - (30.0 - trip["km"] * 0.1)) < 0.01)
	assert_eq(GameState.inventory.count_of(PDATA.RATION_ID), rations - 1)
	assert_true(absf(DayNight.total_hours() - hours - trip["km"] / 50.0) < 0.01)
	assert_true(GameState.health.current_hp() >= hp)
	assert_eq(GameState.take_pending_arrival(), &"fast_travel_granada")
	assert_eq(GameState.vehicles.place(CAR), "granada")
	assert_eq(GameState.vehicles.position(CAR), Registry.by_id("granada").parking["position"])


func test_granada_and_back_with_a_refuel() -> void:
	_own_car()
	_give(PDATA.RATION_ID, 4)
	GameState.inventory.add_vaines(200)
	GameState.discover_provincial_location(&"granada")
	assert_true(bool(RoadTrip.depart(CAR, &"granada")["ok"]))
	var short := RoadTrip.evaluate(CAR, &"raso")
	assert_false(bool(short["ok"]), "Sense repostar no es torna")
	assert_gt(short["missing_litres"], 0)
	assert_true(ShopManager.buy_from_vendor(&"caravana", VehicleCatalog.FUEL_ID, short["missing_litres"]))
	assert_eq(RoadTrip.refuel(CAR), short["missing_litres"], "N'hi ha prou amb els litres que diu el mapa")
	assert_true(bool(RoadTrip.depart(CAR, &"raso")["ok"]))
	assert_eq(GameState.vehicles.place(CAR), "raso")


func test_the_map_says_what_is_missing() -> void:
	_own_car(5.0)
	assert_false(bool(TravelInfo.describe(&"raso", &"granada", CAR)["can_go"]), "Encara no la coneix")
	GameState.discover_provincial_location(&"granada")
	var info := TravelInfo.describe(&"raso", &"granada", CAR)
	assert_false(bool(info["can_go"]))
	assert_contains(info["button"], "FALTEN 22 L")
	GameState.vehicles.add_litres(CAR, 30.0)
	info = TravelInfo.describe(&"raso", &"granada", CAR)
	assert_true(bool(info["can_go"]))
	assert_contains("\n".join(info["lines"]), "261 km")
	GameState.discover_provincial_location(&"naufragi")
	assert_false(bool(TravelInfo.describe(&"raso", &"naufragi", CAR)["can_go"]), "A la platja no s'hi aparca")
	assert_eq(TravelInfo.litres_text(26.04), "26,1")
	assert_eq(TravelInfo.litres_text(0.0), "0")


func test_hungry_drivers_arrive_hurt_but_alive() -> void:
	_own_car()
	GameState.inventory.remove_item(PDATA.RATION_ID, GameState.inventory.count_of(PDATA.RATION_ID))
	GameState.discover_provincial_location(&"granada")
	var hp := GameState.health.current_hp()
	var trip := RoadTrip.depart(CAR, &"granada")
	assert_true(bool(trip["ok"]) and trip["missing_rations"] == 1)
	assert_true(GameState.health.current_hp() < hp and GameState.health.current_hp() > 0.0)


func test_free_travel_also_applies_to_the_car() -> void:
	_own_car(0.0)
	GameState.discover_provincial_location(&"barcelona")
	GameState.cheat_free_travel = true
	assert_true(bool(RoadTrip.depart(CAR, &"barcelona")["ok"]))
	assert_eq(GameState.vehicles.place(CAR), "barcelona")


## El Raso i cada capital tenen aparcament a prop de l'arribada, i cap no tapa la caravana.
func test_every_destination_has_a_parking_spot() -> void:
	for id: StringName in PDATA.capitals() + ([&"raso"] as Array[StringName]):
		var spot := RoadTrip.parking(id)
		assert_true(spot.has("position") and spot.has("yaw"), "%s no té aparcament" % id)
		var arrival: Vector3 = SceneTransitions.arrival(PDATA.travel_arrival(&"", id))["position"]
		assert_true(arrival.distance_to(spot["position"]) < 12.0, "%s: aparca massa lluny" % id)
		assert_true(arrival.distance_to(spot["position"]) > 2.5, "%s: el jugador neix dins del cotxe" % id)
		var stop: Dictionary = Registry.by_id(String(PDATA.location(id)["scene_id"])).caravan
		if not stop.is_empty():
			assert_true(spot["position"].distance_to(stop["position"]) > 3.0, "%s: cotxe sobre el traginer" % id)


# --- L'estat --------------------------------------------------------------------

func test_the_car_stays_where_it_was_left() -> void:
	_own_car(12.5)
	VehicleTrunk.new(CAR).loot_put({"id": &"ferralla", "count": 4})
	GameState.discover_provincial_location(&"granada")
	GameState.inventory.add_vaines(400)
	Caravan.depart(&"ciudad_caos", &"granada")
	assert_eq(GameState.vehicles.place(CAR), "raso", "Amb la caravana, el cotxe es queda")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save_data()))
	GameState.start_new_character("Un altre", GameState.GENDER_MALE, {})
	assert_false(GameState.vehicles.has(CAR), "Un personatge nou no té cotxe")
	assert_true(GameState.restore_from_save_data(saved))
	assert_eq(GameState.vehicles.place(CAR), "raso")
	assert_eq(GameState.vehicles.position(CAR), Vector3(70.0, 0.0, 74.0))
	assert_eq(GameState.vehicles.litres(CAR), 12.5)
	assert_eq(VehicleTrunk.new(CAR).loot_entries()[0]["count"], 4)


func test_the_yard_shows_the_car_only_where_it_is() -> void:
	_own_car()
	var here := VehicleYard.new()
	here.place = "raso"
	var there := VehicleYard.new()
	there.place = "barcelona"
	for yard: VehicleYard in [here, there]:
		Engine.get_main_loop().root.add_child(yard)
		track(yard)
	assert_eq(here.get_child_count(), 1)
	assert_eq(there.get_child_count(), 0)
	GameState.vehicles.park(CAR, "barcelona", Vector3.ZERO, 0.0)
	assert_eq(here.get_child_count(), 0)
	assert_eq(there.get_child_count(), 1)


func test_the_trunk_has_a_weight_limit() -> void:
	_own_car()
	var trunk := VehicleTrunk.new(CAR)
	var fuel := ItemDB.combustible()
	assert_eq(trunk.loot_room(fuel), 75)
	assert_false(trunk.loot_put({"id": fuel.id, "count": 76}))
	assert_true(trunk.loot_put({"id": fuel.id, "count": 70}))
	assert_true(trunk.loot_put({"id": fuel.id, "count": 5}))
	assert_eq(trunk.loot_entries().size(), 1, "S'apilen")
	assert_eq(trunk.loot_room(ItemDB.ferralla()), 0)
	assert_eq(int(trunk.loot_take_at(0, 20)["count"]), 20)
	assert_eq(trunk.loot_room(fuel), 20)


func test_the_loot_screen_only_moves_what_fits() -> void:
	_own_car()
	var fuel := ItemDB.combustible()
	_give(fuel.id, 90)
	var screen := LootScreen.new()
	Engine.get_main_loop().root.add_child(screen)
	track(screen)
	screen.open_for(VehicleTrunk.new(CAR))
	var index := -1
	for i in GameState.inventory.stacks().size():
		if (GameState.inventory.stack_at(i)["def"] as ItemDef).id == fuel.id:
			index = i
	assert_eq(screen._transfer_inventory_to_source(index), 75)
	assert_eq(GameState.inventory.count_of(fuel.id), 15)


func test_refuelling_uses_pockets_first_and_never_spills() -> void:
	_own_car(20.0)
	_give(VehicleCatalog.FUEL_ID, 4)
	VehicleTrunk.new(CAR).loot_put({"id": VehicleCatalog.FUEL_ID, "count": 30})
	assert_eq(RoadTrip.fuel_at_hand(CAR), 34)
	assert_eq(RoadTrip.refuel(CAR), 10)
	assert_eq(GameState.inventory.count_of(VehicleCatalog.FUEL_ID), 0)
	assert_eq(RoadTrip.fuel_at_hand(CAR), 24)
	assert_eq(RoadTrip.refuel(CAR), 0, "Ple")


func test_the_panel_reads_the_car() -> void:
	_own_car(10.0)
	_give(VehicleCatalog.FUEL_ID, 3)
	var screen := VehicleScreen.new()
	Engine.get_main_loop().root.add_child(screen)
	track(screen)
	screen.open_for(CAR)
	assert_contains(screen._tank.text, "100 km")
	assert_contains(screen._fuel_button.text, "3 L")
	screen._on_refuel()
	assert_contains(screen._tank.text, "13 de 30")
	assert_true(screen._fuel_button.disabled)
	var asked: Array = []
	screen.map_requested.connect(func(id: StringName) -> void: asked.append(id))
	screen._on_travel()
	assert_eq(asked, [CAR])
	assert_false(screen.visible)


# --- Combustible -----------------------------------------------------------------

func test_every_capital_sells_fuel() -> void:
	assert_true(int(ShopManager.vendor_def(&"caravana")["catalog"]["combustible"]) >= 60)
	for capital: StringName in PDATA.capitals():
		assert_false(Registry.by_id(String(PDATA.location(capital)["scene_id"])).caravan.is_empty(), String(capital))
	var asked: Array = []
	var listen := func(vendor: StringName) -> void: asked.append(vendor)
	DialogueManager.shop_requested.connect(listen)
	assert_true(_say(&"caravana", ["Què portes"]))
	DialogueManager.shop_requested.disconnect(listen)
	assert_eq(asked, [&"caravana"])


func test_wrecks_can_be_siphoned_once() -> void:
	assert_eq(FuelSiphon.litres(0, 0), 0)
	assert_eq(FuelSiphon.litres(2, 30), 4)
	assert_eq(FuelSiphon.litres(3, 90), FuelSiphon.MAX_LITRES)
	var wreck := Node3D.new()
	wreck.position = Vector3(12.0, 0.0, -7.0)
	Engine.get_main_loop().root.add_child(wreck)
	track(wreck)
	FuelSiphon.attach(wreck)
	assert_eq(wreck.get_child_count(), 1)
	GameState.stats.set_attribute(Attribute.MECANICA, 75)
	(wreck.get_child(0) as FuelSiphon).interact()
	assert_eq(GameState.inventory.count_of(VehicleCatalog.FUEL_ID), FuelSiphon.MAX_LITRES)
	var again := Node3D.new()
	again.position = wreck.position
	track(again)
	FuelSiphon.attach(again)
	assert_eq(again.get_child_count(), 0, "Un sol cop, també en tornar a l'escena")


# --- Sota la lona ------------------------------------------------------------------

func test_the_quest_from_paco_to_the_keys() -> void:
	assert_true(QuestManager.is_start_gated(&"sota_lona"), "La missió espera el seu flag")
	assert_true(_say(&"paco", ["Què hi ha", "I si", "Què li falta"]), "Primera conversa amb en Paco")
	assert_true(QuestManager.is_active(&"sota_lona"), "En Paco la comença")
	assert_false(_say(&"paco", ["El cotxe ja"]), "Encara no")
	assert_true(_say(&"cotxe_lona", ["Aixecar"]))
	assert_false(_say(&"cotxe_lona", [STEPS[0]]), "Sense les peces, no")
	for id: String in PIECES:
		_give(StringName(id), PIECES[id])
	assert_true(_say(&"cotxe_lona", STEPS), "Totes les peces en una sola visita")
	for id: String in PIECES:
		assert_eq(GameState.inventory.count_of(StringName(id)), 0, "%s s'ha de gastar" % id)
	assert_false(GameState.vehicles.has(CAR), "Falten les claus")
	assert_false(_say(&"cotxe_lona", ["Fer el pont"]), "Amb en Paco viu, li demanes les claus")
	assert_true(_say(&"paco", ["El cotxe ja"]))
	assert_true(GameState.vehicles.has(CAR))
	assert_eq(GameState.vehicles.litres(CAR), 10.0, "Els litres que s'hi han abocat")
	assert_true(QuestManager.is_reward_claimed(&"sota_lona"), "En Paco la paga en donar les claus")


## Les peces es poden muntar en qualsevol ordre i en visites diferents.
func test_the_pieces_go_in_any_order() -> void:
	assert_true(_say(&"cotxe_lona", ["Aixecar"]))
	assert_true(QuestManager.is_active(&"sota_lona"), "Aixecar la lona també la comença")
	for id: String in PIECES:
		_give(StringName(id), PIECES[id])
	for step: String in [STEPS[2], STEPS[0], STEPS[1]]:
		assert_true(_say(&"cotxe_lona", [step]), step)
	assert_true(_say(&"paco", ["El cotxe ja"]))
	assert_true(GameState.vehicles.has(CAR))


func test_the_car_can_be_finished_without_paco() -> void:
	DialogueManager.set_flag("paco_mort", true)
	for id: String in PIECES:
		_give(StringName(id), PIECES[id])
	assert_true(_say(&"cotxe_lona", ["Aixecar"] + STEPS + ["Fer el pont"]))
	assert_true(GameState.vehicles.has(CAR))
	assert_false(QuestManager.is_reward_claimed(&"sota_lona"), "Sense en Paco no hi ha recompensa")


func test_the_covered_car_becomes_the_real_one() -> void:
	var car := CoveredCar.new()
	Engine.get_main_loop().root.add_child(car)
	assert_true(car.find_child("RV_CarCovered", true, false) != null)
	DialogueManager.set_flag("cotxe_destapat", true)
	assert_true(car.find_child("RV_CarMini60", true, false) != null)
	GameState.vehicles.give(CAR)
	assert_true(car.is_queued_for_deletion())
	assert_eq(GameState.vehicles.place(CAR), "raso")


func test_the_pieces_exist_in_the_world() -> void:
	assert_true(Rewards.HIERROS_GUARDED.any(func(spec: Dictionary) -> bool: return spec["id"] == &"corretja_motor"))
	assert_eq(Crafting.recipe(&"corretja_motor")["output"], &"corretja_motor")
	assert_true(int(ShopManager.vendor_def(&"gasolinera")["catalog"]["bateria"]) >= int(PIECES["bateria"]))
	assert_gt(int(ShopManager.vendor_def(&"gasolinera")["catalog"]["combustible"]), 0)
