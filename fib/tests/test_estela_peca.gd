@tool
extends McpTestSuite
## Fase 2 de les missions principals: la Salma sent l'estela de la peça,
## l'escorta android l'espera a la Platja del Naufragi i la clau orbital és
## el botí segur del seu cadàver. Vegeu [[Missions principals]].

const Spawner := preload("res://scripts/platja_peca_spawner.gd")
const Visuals := preload("res://scripts/item_pickup_visuals.gd")
const AndroidScript := preload("res://scripts/guardia_android.gd")


func suite_name() -> String:
	return "estela_peca"


func setup() -> void:
	_restart()


func teardown() -> void:
	DialogueManager.end_dialogue()
	_restart()


func _restart() -> void:
	GameState.start_new_character("Prova Estela", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	DialogueManager.flags.clear()
	DialogueManager.reset_mayor_departure()
	QuestManager.load_quests()


func _flag(flag: String) -> Variant:
	return DialogueManager.get_flag(flag, false)


func _say(npc: StringName, labels: Array) -> bool:
	DialogueManager.end_dialogue()
	DialogueManager.start_dialogue(npc, "")
	for label: String in labels:
		var choices: Array = DialogueManager.get_available_choices()
		while not choices.is_empty() and bool(choices[0].get("advance", false)):
			DialogueManager.select_choice(0)
			choices = DialogueManager.get_available_choices()
		var index := -1
		for i in choices.size():
			if String(choices[i]["label"]).begins_with(label):
				index = i
		if index < 0:
			DialogueManager.end_dialogue()
			return false
		DialogueManager.select_choice(index)
	DialogueManager.end_dialogue()
	return true


func test_the_orbital_key_item_exists() -> void:
	var def := ItemDB.by_id(&"clau_orbital")
	assert_true(def != null, "La clau orbital ha de ser un objecte de l'ItemDB")
	assert_eq(def.id, &"clau_orbital")
	assert_true(Visuals.ITEM_ASSETS.has(&"clau_orbital"),
		"La clau ha de tenir model d'objecte solt")


func test_the_quest_starts_with_the_itinerary() -> void:
	assert_ne(QuestManager.get_status(&"estela_peca"), QuestManager.Status.ACTIVE)
	GameState.force_add_item(ItemDB.by_id(&"itinerari_alcalde"), 1)
	assert_eq(QuestManager.get_status(&"estela_peca"), QuestManager.Status.ACTIVE,
		"Portar l'itinerari ha d'iniciar la recerca de l'estela")
	var waypoint: Dictionary = QuestWaypoints.for_objective(&"estela_peca", "detectar_estela")
	assert_false(waypoint.is_empty())
	assert_true(QuestWaypoints.is_inside_map_bounds(waypoint),
		"El punt de recollida ha de caure dins del plànol de la platja")
	assert_eq(waypoint.get("x"), Spawner.PICKUP_POS.x)
	assert_eq(waypoint.get("z"), Spawner.PICKUP_POS.z)


func test_salma_hears_the_beacon_and_sends_you_to_the_beach() -> void:
	assert_false(GameState.has_item(&"itinerari_alcalde", 1))
	assert_false(_say(&"ensanche_tecnico", ["Mira el que duia"]),
		"Sense l'itinerari a sobre, la Salma no hi sent res")
	_restart()
	GameState.force_add_item(ItemDB.by_id(&"itinerari_alcalde"), 1)
	assert_true(_say(&"ensanche_tecnico", ["Mira el que duia", "Aniré a la platja"]))
	assert_true(_flag("salma_estela_fet"), "La conversa ha d'activar la detecció")
	assert_true(QuestManager.get_status(&"estela_peca") == QuestManager.Status.ACTIVE
		and QuestManager.objective_progress(&"estela_peca", "parlar_salma")
			>= QuestManager.objective_required(&"estela_peca", "parlar_salma"),
		"Parlar amb la Salma completa el primer objectiu")


func test_the_guardia_android_is_a_deadlier_sentinel() -> void:
	var android = AndroidScript.new()
	assert_true(android.is_robot, "Els androides no es fan intimidar mai")
	assert_gt(float(android.health.max_hp()), float(Sentinel.HP))
	assert_gt(float(android.attack_range), float(Sentinel.SHOT_RANGE))
	var sure_ids: Array = []
	for row in android.corpse_sure_loot():
		sure_ids.append(String((row as Dictionary).get("id", "")))
	assert_contains(sure_ids, &"clau_orbital",
		"La clau orbital ha de ser botí segur del cadàver")
	android.free()


func test_the_escort_only_waits_once_the_beacon_is_heard() -> void:
	var spawner: Node3D = Spawner.new()
	# Sense l'estela detectada no hi ha res a la sorra.
	spawner._ready()
	assert_eq(spawner.get_child_count(), 0)
	DialogueManager.set_flag("salma_estela_fet", true)
	spawner._ready()
	assert_eq(spawner.get_child_count(), 2, "Amb l'estela, l'escorta i la balisa hi són")
	var android: Node = spawner.get_child(0)
	assert_true(android != null and android.get("persistent_id") == Spawner.ANDROID_ID)
	assert_eq((android as Node3D).position, Spawner.PICKUP_POS)
	assert_true(spawner.get_child(1).is_on(), "La balisa crida mentre algú la guarda")
	spawner.free()


## El jugador no l'havia de buscar darrere del buc: es veu des d'on s'arriba.
func test_the_escort_waits_in_sight_of_the_arrival() -> void:
	var fitxa = load("res://scripts/locations/location_registry.gd").by_id("platja_naufragi")
	var from: Vector3 = fitxa.arrivals["fast_travel_naufragi"]["position"]
	assert_true(from.distance_to(Spawner.PICKUP_POS) < 30.0, "Massa lluny de l'arribada")
	for point: Vector3 in Spawner.PATROL + [Spawner.BEACON_POS]:
		assert_true(point.x < 2.0, "El buc comença a x = 4: %s en queda tapat" % point)
	var area: Array = fitxa.quest_areas[0]
	assert_true((area[1] as Vector3).distance_to(Spawner.PICKUP_POS) < float(area[2]))
