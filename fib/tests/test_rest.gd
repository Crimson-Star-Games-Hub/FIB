@tool
extends McpTestSuite
## Dormir a la posada i als llits del Motel: passa el temps i cura.


func suite_name() -> String:
	return "rest"


func setup() -> void:
	GameState.start_new_character("Prova", &"ella")
	GameState.modal_open = false
	DialogueManager.flags.clear()


func teardown() -> void:
	DialogueManager.end_dialogue()
	setup()


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func test_sleeping_at_the_inn() -> void:
	GameState.add_vaines(50)
	var vaines: int = GameState.inventory.vaines
	DayNight.set_time(21.0)
	var day := DayNight.day
	GameState.health.set_current_hp(5.0)
	assert_true(DialogueManager.start_dialogue(&"arrabal_posadera", ""), "L'Encarna t'atén")
	DialogueManager.select_choice(1)
	DialogueManager.select_choice(0)
	assert_eq(DayNight.time_of_day, 7.0, "Et lleves al matí")
	assert_eq(DayNight.day, day + 1, "De l'endemà")
	assert_true(GameState.health.current_hp() > GameState.health.max_hp() * 0.5, "Descansat")
	assert_eq(vaines - int(GameState.inventory.vaines), 10, "I s'ha pagat")


func test_no_money_no_bed() -> void:
	GameState.inventory.spend_vaines(GameState.inventory.vaines)
	DialogueManager.start_dialogue(&"arrabal_posadera", "")
	DialogueManager.select_choice(1)
	assert_eq(DialogueManager.get_available_choices().size(), 1, "Sense diners, només adéu")


func test_a_motel_bed_lets_you_sleep() -> void:
	var bed := RestBed.new()
	track(bed)
	_root().add_child(bed)
	DayNight.set_time(10.0)
	bed.interact()
	assert_true(not DialogueManager.current_dialogue.is_empty(), "El llit pregunta fins quan")
	DialogueManager.select_choice(1)
	assert_eq(DayNight.time_of_day, 20.0, "Dorms fins al vespre")


func test_nobody_sleeps_during_a_fight() -> void:
	var enemy := Enemy.new()
	track(enemy)
	_root().add_child(enemy)
	enemy.setup("Gos", 50.0, 1.0, Attribute.VIOLENCIA, 0, 0)
	enemy.take_damage(Attribute.VIOLENCIA, 1.0)
	var bed := RestBed.new()
	track(bed)
	_root().add_child(bed)
	bed.interact()
	assert_false(not DialogueManager.current_dialogue.is_empty(), "Amb un enemic a sobre no es dorm")


func test_motel_has_beds_but_not_in_the_broken_or_hostage_rooms() -> void:
	var world := Node3D.new()
	world.set_script(load("res://scripts/motel_world.gd"))
	track(world)
	_root().add_child(world)
	assert_eq(world.find_children("Llit*", "RestBed", true, false).size(), 9,
		"Dotze habitacions menys dues de trencades i la d'en Jonatan")
