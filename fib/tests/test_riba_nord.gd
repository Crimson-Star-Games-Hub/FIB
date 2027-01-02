@tool
extends McpTestSuite
## «La riba nord»: qui té l'altra banda del riu a cada moment de la guerra, per on s'entra a Zaragoza, el
## campament de la Horda i la riba ocupada. Vegeu [[Missions principals]].

const PDATA := preload("res://scripts/provincial_map_data.gd")
const LocationScene := preload("res://scripts/location_scene.gd")
const Registry := preload("res://scripts/locations/location_registry.gd")
const CDE: Array[String] = ["marxa_iniciada", "marxa_costat_cde", "marxa_costat_fet", "marxa_riba_armada"]
const HORDA: Array[String] = ["marxa_iniciada", "marxa_costat_horda", "marxa_costat_fet", "marxa_riba_armada"]
const CAMP: Array[String] = ["marxa_riba_caigut", "marxa_riba_feta", "escaramussa_armada"]


func suite_name() -> String:
	return "riba_nord"


func setup() -> void:
	_restart()


func teardown() -> void:
	DialogueManager.end_dialogue()
	_restart()


func _restart() -> void:
	GameState.start_new_character("Prova riba", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	DialogueManager.flags.clear()
	QuestManager.load_quests()


func _with(on: Array) -> Dictionary:
	var out := {}
	for flag: String in on:
		out[flag] = true
	return out


func _put(on: Array) -> void:
	DialogueManager.flags.clear()
	DialogueManager.flags.merge(_with(on))


func test_the_horda_is_not_in_zaragoza_until_the_control_falls() -> void:
	for flags: Dictionary in [{}, _with(CDE), _with(HORDA)]:
		assert_false(EbreFront.control_fallen(flags))
		assert_false(EbreFront.camp_raised(flags))
		assert_false(EbreFront.detour(flags))
	assert_true(EbreFront.control_fallen(_with(CDE + ["marxa_riba_caigut"])))
	assert_false(EbreFront.camp_raised(_with(CDE + ["marxa_riba_caigut"])), "El campament triga una nit")
	assert_true(EbreFront.camp_lived_in(_with(CDE + CAMP)))
	assert_true(EbreFront.camp_raised(_with(CDE + CAMP + ["batalla_cde_guanyada"])), "Queda dret")
	assert_false(EbreFront.camp_lived_in(_with(CDE + CAMP + ["batalla_cde_guanyada"])), "però buit")


func test_a_game_saved_before_the_mission_already_has_the_camp() -> void:
	var old := _with(["marxa_iniciada", "marxa_costat_cde", "marxa_costat_fet", "escaramussa_armada", "escaramussa_guanyada"])
	assert_true(EbreFront.camp_lived_in(old))
	assert_true(EbreFront.detour(old))
	assert_gt(PresaForces.supports_for(old, "cde"), 30)


func test_who_goes_with_the_confederation_enters_by_the_aljaferia() -> void:
	assert_eq(PDATA.entry_scene(&"zaragoza"), "zaragoza")
	assert_eq(PDATA.travel_arrival(&"ciudad_caos", &"zaragoza"), &"fast_travel_zaragoza")
	_put(CDE + ["marxa_riba_caigut"])
	assert_eq(PDATA.entry_scene(&"zaragoza"), "zaragoza_aljaferia")
	assert_eq(PDATA.travel_arrival(&"ciudad_caos", &"zaragoza"), &"zaragoza_aljaferia_cami")
	assert_false(RoadTrip.parking(&"zaragoza").is_empty())
	_put(CDE + CAMP + ["batalla_cde_guanyada"])
	assert_eq(PDATA.entry_scene(&"zaragoza"), "zaragoza", "Guanyada la batalla, torna a ser per on sempre")


func test_who_goes_with_the_horda_arrives_with_them() -> void:
	_put(HORDA)
	assert_eq(PDATA.travel_arrival(&"m_zero", &"zaragoza"), &"zaragoza_cami_nord")
	_put(HORDA + CAMP)
	assert_eq(PDATA.travel_arrival(&"m_zero", &"zaragoza"), &"zaragoza_campament")
	assert_eq(PDATA.entry_scene(&"zaragoza"), "zaragoza")


func test_every_entry_is_an_arrival_of_its_scene() -> void:
	for on: Array in [[], CDE, CDE + CAMP, HORDA, HORDA + CAMP]:
		_put(on)
		var arrival := SceneTransitions.arrival(PDATA.travel_arrival(&"ciudad_caos", &"zaragoza"))
		assert_eq(String(arrival.get("scene", "")), PDATA.entry_scene(&"zaragoza"), str(on))


func test_there_is_always_one_mule_driver_for_the_confederation() -> void:
	var city: Dictionary = Registry.by_id("zaragoza").caravan
	var barracks: Dictionary = Registry.by_id("zaragoza_aljaferia").caravan
	for on: Array in [[], CDE + ["marxa_riba_caigut"], CDE + CAMP, CDE + CAMP + ["escaramussa_guanyada", "batalla_presa_armada"],
			CDE + CAMP + ["escaramussa_guanyada", "batalla_presa_armada", "batalla_presa_resolta", "batalla_cde_guanyada"]]:
		_put(on)
		assert_true(LocationScene._caravan_is_away(city) != LocationScene._caravan_is_away(barracks), str(on))


func test_the_car_left_on_the_lost_bank_is_brought_back() -> void:
	var id: StringName = VehicleCatalog.TYPES.keys()[0]
	var spot := Registry.by_id("zaragoza").parking
	GameState.vehicles.grant(id, "zaragoza", spot["position"], 0.0, 5.0)
	_put(HORDA + CAMP)
	assert_eq(EbreVehicles.rescue(), 0, "Amb la Horda el cotxe és a terra amiga")
	_put(CDE + CAMP)
	assert_eq(EbreVehicles.rescue(), 1)
	assert_eq(GameState.vehicles.place(id), "zaragoza_aljaferia")
	assert_eq(RoadTrip.place_of(id), &"zaragoza")


func test_the_saved_people_fight_afterwards() -> void:
	var base := PresaForces.supports_for({"marxa_riba_salvats": 0}, "cde")
	assert_eq(PresaForces.supports_for({"marxa_riba_salvats": 9}, "cde"), base + 9)
	assert_gt(PresaForces.supports_for({}, "cde"), base, "Una partida d'abans no hi perd ningú")


## Qui canvia de destí a mig campament no pot anar-hi en línia recta: hi ha la muralla.
func test_new_orders_in_the_camp_still_go_through_the_wall() -> void:
	for target in PresaForces.POSTS:
		for from: Vector3 in [Vector3(28.0, 5.1, -106.0), PresaGround.HORDA_MUSTER, Vector3(-27.0, 5.1, -107.0)]:
			var way := PresaGround.rest_of_way(from, target)
			assert_true(way.any(func(at: Vector3) -> bool: return absf(at.z + 82.0) < 3.0), "Ha de passar per una obertura")
			assert_gt((way[-1] as Vector3).z, -20.0)
	assert_eq(PresaGround.rest_of_way(Vector3(46.0, 5.1, -10.0), &"sala"), [])


func test_the_mission_goes_from_the_control_to_the_bridge() -> void:
	for side: Array in [[CDE, &"presa_oficial", "I ara, què faran?", "Descansar fins que es moguin"],
			[HORDA, &"presa_capatas", "Ja és nostra", "Descansar mentre planten"]]:
		_restart()
		_put(side[0])
		QuestManager.start_quest(&"riba_nord")
		DialogueManager.set_flag("marxa_riba_caigut", true)
		DialogueManager.start_dialogue(side[1], "")
		for label: String in side.slice(2):
			var choices: Array = DialogueManager.get_available_choices()
			while not choices.is_empty() and bool(choices[0].get("advance", false)):
				DialogueManager.select_choice(0)
				choices = DialogueManager.get_available_choices()
			var index := -1
			for i in choices.size():
				if String(choices[i]["label"]).begins_with(label):
					index = i
			assert_true(index >= 0, "%s: falta «%s»" % [side[1], label])
			if index < 0:
				return
			DialogueManager.select_choice(index)
		DialogueManager.end_dialogue()
		assert_true(EbreFront.camp_raised(DialogueManager.flags))
		assert_eq(QuestManager.get_status(&"riba_nord"), QuestManager.Status.COMPLETED)


func test_the_gates_can_be_sabotaged_with_the_horda_only_before_the_bridge() -> void:
	GameState.force_add_item(ItemDB.by_id(&"polvora"), 3)
	var offered := func() -> bool:
		DialogueManager.start_dialogue(&"presa_comportes", "")
		var out := DialogueManager.get_available_choices().any(func(c: Dictionary) -> bool:
			return String(c["label"]).begins_with("Col·locar-hi tres"))
		DialogueManager.end_dialogue()
		return out
	_put(HORDA + CAMP)
	assert_true(offered.call())
	_put(HORDA + CAMP + ["escaramussa_guanyada"])
	assert_false(offered.call())
	_put(CDE + CAMP + ["escaramussa_guanyada"])
	assert_true(offered.call())


func test_fixed_guns_only_shoot_at_no_mans_land() -> void:
	var north := WarBanks.NORTH_FIELD
	var south := WarBanks.SOUTH_FIELD
	assert_false(PresaGround.centre(&"pont").z > north.x and PresaGround.centre(&"pont").z < north.y, "El teu cap de pont és segur")
	for z: float in [-15.0, -30.0, -44.0]:
		assert_true(z > north.x and z < north.y)
		assert_true(z > south.x and z < south.y)
	for row: Dictionary in WarBanks.north_bank() + WarBanks.north_camp():
		assert_true(row["at"].z > WarBanks.NORTH_GROUND.x and row["at"].z < WarBanks.NORTH_GROUND.y)
	for post in PresaForces.POSTS:
		assert_eq(WarBanks.south_bank({}, post).size(), (PresaForces.garrison({})[post] as Array).size())


func test_relief_walks_from_the_camp_or_the_city() -> void:
	for row: Dictionary in WarBanks.north_bank() + WarBanks.north_camp():
		assert_true((row["from"][0] as Vector3).z < -100.0, "Surt d'una tenda: %s" % row["from"][0])
	for post in PresaForces.POSTS:
		assert_gt((PresaGround.from_city(post)[0] as Vector3).z, 35.0)
		assert_true((PresaGround.from_camp(post, 0)[0] as Vector3).z < -100.0)


## Un cop d'un altre NPC a algú amb `station` que no serveix cap arma ha de fer el mal de sempre.
func test_the_people_who_flee_can_be_hurt() -> void:
	var npc := NPC.new()
	npc.station = func(_delta: float) -> void: pass
	npc.is_companion = true
	npc.combat_team = &"cde"
	npc._setup_health()
	assert_gt(npc.take_damage_from(&"plom", 10.0, &"horda"), 0.0)
	npc.free()


func test_who_held_the_bank_finds_the_bridge() -> void:
	var host := Node3D.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(host)
	for row: Dictionary in WarBanks.north_bank():
		var at: Vector3 = row["at"]
		var post := PresaForces.POST_BRIDGE if at.x > PresaDefence.WEST_X else PresaForces.POST_GATES
		var way := PresaGround.from_bank(at, post)
		var npc := WarFighters.troop(host, &"horda", "riba", 0, at)
		npc.march(way)
		npc._march.tick(0.1, null)
		var next := npc._march.next_point()
		assert_true(next.z < -52.0, "Primer l'entrada del pas, i no de dret al riu: %s → %s" % [at, next])
		npc.queue_free()
	host.free()
