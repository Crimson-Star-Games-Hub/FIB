@tool
extends McpTestSuite
## Menjar: cura lenta fora de combat, amb Supervivència i sense malgastar-ne.

func suite_name() -> String:
	return "food"


func setup() -> void:
	GameState.start_new_character("Prova", GameState.GENDER_MALE)
	GameState.stats.set_attribute(Attribute.SUPERVIVENCIA, 0)
	GameState.inventory.clear(true)
	GameState.inventory.force_add_item(ItemDB.filets(), 3)
	GameState.health.set_current_hp(50.0)


func teardown() -> void:
	GameState.start_new_character("Prova", GameState.GENDER_MALE)


func test_food_heals_slowly() -> void:
	assert_eq(GameState.eat(&"filets"), 12.0)
	assert_eq(GameState.inventory.count_of(&"filets"), 2)
	assert_eq(GameState.health.current_hp(), 50.0, "No cura de cop")
	GameState.digestion.tick(5.0, GameState.health)
	assert_eq(GameState.health.current_hp(), 55.0)
	GameState.digestion.tick(60.0, GameState.health)
	assert_eq(GameState.health.current_hp(), 62.0, "Només el que alimenta")


func test_fighting_stops_it() -> void:
	GameState.eat(&"filets")
	GameState.take_damage(Attribute.PLOM, 5.0)
	var hurt := GameState.health.current_hp()
	GameState.digestion.tick(Digestion.COMBAT_PAUSE, GameState.health)
	assert_eq(GameState.health.current_hp(), hurt, "Enmig d'un combat no cura")
	GameState.digestion.tick(1.0, GameState.health)
	assert_gt(GameState.health.current_hp(), hurt)


func test_survival_gets_more_out_of_food() -> void:
	GameState.stats.set_attribute(Attribute.SUPERVIVENCIA, 50)
	assert_eq(GameState.eat(&"filets"), 18.0)


func test_nobody_eats_for_nothing_but_can_drink() -> void:
	GameState.health.set_current_hp(GameState.health.max_hp())
	assert_eq(GameState.eat(&"filets"), 0.0)
	assert_eq(GameState.inventory.count_of(&"filets"), 3, "No es malgasta")
	GameState.inventory.force_add_item(ItemDB.cervesa(), 1)
	var drunk := [0]
	var count := func(_seconds: float) -> void: drunk[0] += 1
	GameState.alcohol_consumed.connect(count)
	GameState.eat(&"cervesa")
	GameState.alcohol_consumed.disconnect(count)
	assert_eq(drunk[0], 1, "L'alcohol fa el seu efecte")
	assert_eq(GameState.inventory.count_of(&"cervesa"), 0)


func test_hotbar_healing_slot_does_not_eat_food() -> void:
	GameState.health.set_current_hp(25.0)
	GameState.inventory.force_add_item(ItemDB.banda_medicinal(), 1)
	assert_true(GameState.assign_hotbar(1, ItemDB.banda_medicinal()))
	assert_true(bool(GameState.use_hotbar(1).get("ok", false)))
	assert_eq(GameState.inventory.count_of(&"filets"), 3,
		"Usar una ranura de curació no ha de menjar el menjar de l'inventari")


func test_the_inventory_offers_to_eat() -> void:
	var screen := InventoryScreen.new()
	Engine.get_main_loop().root.add_child(screen)
	track(screen)
	screen.open()
	assert_eq(screen._action_btn.text, "Menjar")
	assert_true(screen._action_btn.visible)


func test_the_meal_survives_a_save() -> void:
	GameState.eat(&"filets")
	var data: Dictionary = GameState.to_save_data()
	GameState.digestion.reset()
	assert_true(GameState.restore_from_save_data(data))
	assert_eq(GameState.digestion.pending, 12.0)
