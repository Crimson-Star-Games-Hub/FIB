@tool
extends McpTestSuite
## Com s'aconsegueix cada vehicle (moto, furgoneta, camioneta, camió i berlina) i on s'aparquen quan se'n té més
## d'un.

const PDATA := preload("res://scripts/provincial_map_data.gd")
const Registry := preload("res://scripts/locations/location_registry.gd")

const PICKUP_PARTS := {"bateria": 2, "corretja_motor": 1, "combustible": 12, "kit_reparacio": 1}
const TRUCK_PARTS := {"bateria": 4, "corretja_motor": 2, "combustible": 30, "kit_reparacio": 3}
const PICKUP_STEPS := ["Connectar-hi", "Muntar-hi", "Abocar-hi", "Netejar el carburador amb un kit"]
const TRUCK_STEPS := ["Connectar-hi", "Muntar-hi", "Abocar-hi", "Refer els frens amb tres"]
const BACK := "Tornar a mirar"


func suite_name() -> String:
	return "vehicles_missions"


func setup() -> void:
	_restart()


func teardown() -> void:
	DialogueManager.end_dialogue()
	GameState.take_pending_arrival()
	_restart()


func _restart() -> void:
	GameState.start_new_character("Prova missions", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	DialogueManager.flags.clear()
	QuestManager.load_quests()


func _give_all(items: Dictionary) -> void:
	for id: String in items:
		GameState.force_add_item(ItemDB.by_id(StringName(id)), items[id])


## Fa veure que el jugador és en una escena: el mateix traginer parla diferent a cada ciutat.
func _stand_in(place: String) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var scene := Node3D.new()
	scene.scene_file_path = SceneTransitions.scene_path(place)
	tree.root.add_child(scene)
	track(scene)
	tree.current_scene = scene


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


func _with_returns(steps: Array) -> Array:
	var out: Array = []
	for step: String in steps:
		out.append_array([step, BACK])
	return out


# --- Aparcar -------------------------------------------------------------------------

func test_there_is_room_for_more_than_one_vehicle() -> void:
	for id: StringName in PDATA.capitals() + ([&"raso"] as Array[StringName]):
		var place := String(PDATA.location(id)["scene_id"])
		var spots := RoadTrip.spots(place)
		for i in spots.size():
			var stop: Dictionary = Registry.by_id(place).caravan
			if not stop.is_empty():
				assert_true(spots[i]["position"].distance_to(stop["position"]) > 3.0, "%s, plaça %d: sobre el traginer" % [id, i])
			for j in i:
				assert_true(spots[i]["position"].distance_to(spots[j]["position"]) > 2.9, "%s: les places %d i %d es toquen" % [id, i, j])
	# On te'ls donen hi han de cabre tots alhora.
	for place in ["raso", "caos_arrabal"]:
		assert_true(RoadTrip.spots(place).size() >= VehicleCatalog.TYPES.size(), place)


func test_every_vehicle_can_be_had_and_none_sits_on_another() -> void:
	for id: StringName in VehicleCatalog.TYPES:
		assert_true(ReservaAssets.catalog().has(VehicleCatalog.TYPES[id]["model"]), String(id))
		assert_true(GameState.vehicles.give(id), String(id))
	for a: StringName in VehicleCatalog.TYPES:
		for b: StringName in VehicleCatalog.TYPES:
			if a != b and GameState.vehicles.place(a) == GameState.vehicles.place(b):
				assert_true(GameState.vehicles.position(a).distance_to(GameState.vehicles.position(b)) > 2.9, "%s sobre %s" % [a, b])


func test_a_full_quay_turns_you_back() -> void:
	GameState.vehicles.give(VehicleCatalog.MOTO)
	GameState.vehicles.give(VehicleCatalog.FURGONETA)
	GameState.discover_provincial_location(&"puerto_hundido")
	GameState.vehicles.add_litres(VehicleCatalog.MOTO, 18.0)
	GameState.vehicles.add_litres(VehicleCatalog.FURGONETA, 70.0)
	assert_true(bool(RoadTrip.depart(VehicleCatalog.MOTO, &"puerto_hundido")["ok"]))
	var second := RoadTrip.evaluate(VehicleCatalog.FURGONETA, &"puerto_hundido")
	assert_false(bool(second["ok"]), "Al moll només hi cap un vehicle")
	assert_contains(second["reason"], "altres vehicles")


# --- Els que cal arreglar -------------------------------------------------------------

func test_the_abandoned_ones_run_with_all_the_parts() -> void:
	for case: Array in [[VehicleCatalog.PICKUP, &"camioneta_granada", "Aixecar", PICKUP_PARTS, PICKUP_STEPS, "Engegar"],
			[VehicleCatalog.CAMIO, &"camio_m_zero", "Obrir", TRUCK_PARTS, TRUCK_STEPS, "Prémer"]]:
		var id: StringName = case[0]
		assert_true(_say(case[1], [case[2]]), String(id))
		assert_true(QuestManager.is_active(case[1]), "%s: mirar-lo comença la missió" % id)
		assert_false(_say(case[1], [case[4][0]]), "%s: sense peces, no" % id)
		_give_all(case[3])
		assert_true(_say(case[1], _with_returns(case[4]) + [case[5]]), "%s: amb totes les peces" % id)
		for item: String in case[3]:
			assert_eq(GameState.inventory.count_of(StringName(item)), 0, "%s: %s s'ha de gastar" % [id, item])
		assert_true(GameState.vehicles.has(id))
		assert_true(QuestManager.is_completed(case[1]), "%s: missió acabada" % id)


## Provar-ho sense saber-ne deixa la peça trencada: ja només es pot fer amb el kit.
func test_a_failed_repair_leaves_only_the_kit() -> void:
	GameState.stats.set_attribute(Attribute.MECANICA, 1)
	assert_true(_say(&"camioneta_granada", ["Aixecar", "Netejar el carburador amb un drap", BACK]))
	assert_false(_say(&"camioneta_granada", ["Netejar el carburador amb un drap"]), "No es pot tornar a provar")
	assert_true(_say(&"camio_m_zero", ["Obrir", "Refer els frens amb ferralla", BACK]))
	assert_false(_say(&"camio_m_zero", ["Refer els frens amb ferralla"]), "No es pot tornar a provar")
	_give_all({"kit_reparacio": 1})
	assert_true(_say(&"camioneta_granada", ["Netejar el carburador amb un kit"]))


func test_the_wreck_becomes_the_real_one() -> void:
	var yard := VehicleYard.new()
	yard.place = "granada"
	Engine.get_main_loop().root.add_child(yard)
	track(yard)
	var wreck := yard.get_child(0) as StrandedVehicle
	assert_true(wreck != null, "La camioneta hi és abans de ser teva")
	GameState.vehicles.give(VehicleCatalog.PICKUP)
	assert_true(wreck.is_queued_for_deletion())
	assert_true(yard.get_children().any(func(n: Node) -> bool: return n is ParkedVehicle))
	assert_eq(GameState.vehicles.position(VehicleCatalog.PICKUP), wreck.position, "Al mateix lloc")


# --- Els que et donen ------------------------------------------------------------------

func test_the_motorbike_for_a_lost_parcel() -> void:
	assert_false(_say(&"estacion_mercado", ["Et porto un paquet"]), "Encara no el tens")
	assert_true(_say(&"arrabal_posadera", ["Algú s'ha deixat", "Per a qui", "Dona-me'l"]))
	assert_true(QuestManager.is_active(&"paquet_perdut"))
	assert_false(_say(&"arrabal_posadera", ["El paquet ja"]))
	assert_true(_say(&"arrabal_curandera", ["Tinc un paquet", "Són teves"]))
	assert_false(_say(&"estacion_mercado", ["Et porto un paquet"]), "Només n'hi ha un")
	assert_true(_say(&"arrabal_posadera", ["El paquet ja"]))
	assert_true(GameState.vehicles.has(VehicleCatalog.MOTO))
	assert_true(QuestManager.is_reward_claimed(&"paquet_perdut"))
	assert_false(_say(&"arrabal_posadera", ["El paquet ja"]))


func test_the_smuggler_pays_for_the_parcel() -> void:
	_say(&"arrabal_posadera", ["Algú s'ha deixat", "Per a qui", "Dona-me'l"])
	var vaines := GameState.inventory.vaines
	assert_true(_say(&"estacion_mercado", ["Et porto un paquet", "Aquí el tens"]))
	assert_eq(GameState.inventory.vaines, vaines + 60)
	assert_true(QuestManager.is_completed(&"paquet_perdut"))


func test_the_van_for_three_signatures() -> void:
	_stand_in("granada")
	assert_false(_say(&"caravana", ["Busqueu algú"]), "Només a Ciudad Caos")
	_stand_in("caos_arrabal")
	assert_true(_say(&"caravana", ["Busqueu algú", "Dona-me'ls"]))
	for place in ["granada", "zaragoza", "m_zero"]:
		assert_true(GameState.is_provincial_location_discovered(StringName(place)), place)
		_stand_in("caos_arrabal")
		assert_false(_say(&"caravana", ["Ja els tinc"]))
		_stand_in(place)
		assert_true(_say(&"caravana", ["Porto un albarà"]), place)
		assert_false(_say(&"caravana", ["Porto un albarà"]), "%s: un sol cop" % place)
	_stand_in("caos_arrabal")
	assert_true(_say(&"caravana", ["Ja els tinc"]))
	assert_true(GameState.vehicles.has(VehicleCatalog.FURGONETA))
	assert_true(QuestManager.is_reward_claimed(&"tres_albarans"))
	assert_false(_say(&"caravana", ["Ja els tinc"]))


func test_whoever_rules_the_raso_gives_the_official_car() -> void:
	assert_false(_say(&"raso_govern", ["El cotxe oficial"]), "Sense govern, no")
	var texts: Array[String] = []
	for ruler in ["carlos", "andres", "garcia", "vandalo"]:
		_restart()
		DialogueManager.set_flag("govern_raso", ruler)
		assert_true(_say(&"raso_govern", ["El cotxe oficial", "Me l'emporto"]), ruler)
		assert_true(GameState.vehicles.has(VehicleCatalog.BERLINA), ruler)
		assert_eq(GameState.vehicles.place(VehicleCatalog.BERLINA), "raso")
		assert_false(_say(&"raso_govern", ["El cotxe oficial"]), "%s: un sol cop" % ruler)
	for variant: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://dialogues/raso_govern.json"))["nodes"]["berlina"]["text_variants"]:
		assert_false(String(variant["text"]) in texts, "Cada govern ho diu a la seva manera")
		texts.append(variant["text"])
	assert_eq(texts.size(), 4)
