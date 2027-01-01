@tool
extends McpTestSuite
## Crims amb testimonis, recerca que baixa amb el temps, multa, favors i
## perdó, i què canvia la relació amb una facció.


class FakeNpc:
	extends NPC

	var sees := true

	func _build_visuals() -> void:
		pass

	func has_line_of_sight_to_player() -> bool:
		return sees

	func sees_player() -> bool:
		return sees


func suite_name() -> String:
	return "crime"


func setup() -> void:
	GameState.start_new_character("Prova", &"ella")
	GameState.first_mission = false
	GameState.modal_open = false
	DialogueManager.flags.clear()
	NpcPanic.reset()
	FactionAlert.reset()


func teardown() -> void:
	setup()
	GameState.first_mission = true


func _root() -> Node:
	return (Engine.get_main_loop() as SceneTree).root


func _player() -> Node3D:
	var player := CharacterBody3D.new()
	track(player)
	player.add_to_group("player")
	_root().add_child(player)
	return player


func _npc(id: String, x: float, faction := &"raso", guard := false) -> FakeNpc:
	var npc := FakeNpc.new()
	track(npc)
	npc.display_name = id
	npc.dialogue_id = StringName(id)
	npc.faction = faction
	npc.faction_guard = guard
	npc.position = Vector3(x, 0, 0)
	_root().add_child(npc)
	return npc


func _hit(npc: NPC, damage := 5.0) -> void:
	npc.take_damage_from(Attribute.VIOLENCIA, damage, &"player")


func test_a_murder_in_the_square_is_remembered_the_next_day() -> void:
	_player()
	var victim := _npc("victima", 0.0)
	_npc("testimoni", 4.0)
	_hit(victim, 9999.0)
	assert_true(victim.is_dead(), "Ha de morir")
	assert_true(GameState.crimes.is_wanted(&"raso"), "El poble et busca")
	assert_true(GameState.get_faction_relation(&"raso") <= -25, "I la relació se'n ressent")
	FactionAlert.reset()
	DayNight.advance_hours(16.0)
	assert_true(GameState.crimes.is_wanted(&"raso"), "L'endemà encara se'n recorden")
	DayNight.advance_hours(56.0)
	assert_eq(GameState.crimes.points(&"raso"), 0.0, "Amb els dies, prescriu")


func test_without_witnesses_nobody_knows() -> void:
	_player()
	var victim := _npc("victima", 0.0)
	var neighbour := _npc("veí", 4.0)
	neighbour.sees = false
	_hit(victim)
	assert_true(GameState.crimes.points(&"raso") > 0.0, "La víctima viva ho pot explicar")
	_hit(victim, 9999.0)
	assert_eq(GameState.crimes.points(&"raso"), 0.0, "Morta, ja no")
	assert_eq(GameState.get_faction_relation(&"raso"), 0, "La relació no canvia")


func test_defending_yourself_is_not_a_crime() -> void:
	_player()
	var aggressor := _npc("agressor", 0.0)
	_npc("testimoni", 4.0)
	aggressor.make_hostile()
	_hit(aggressor, 9999.0)
	assert_eq(GameState.crimes.points(&"raso"), 0.0, "T'havia atacat ell")


func test_guards_attack_on_sight_only_if_you_are_armed() -> void:
	_player()
	var guard := _npc("guarda", 6.0, &"raso", true)
	GameState.crimes.add(&"raso", 80.0)
	FactionAlert._physics_process(1.0)
	assert_false(guard.is_hostile(), "Desarmat pots acostar-te a pagar")
	GameState.add_item(ItemDB.by_id(&"bat_violencia"))
	GameState.equip(&"bat_violencia")
	FactionAlert._physics_process(1.0)
	assert_true(guard.is_hostile(), "Armat, t'ataca")


func test_paying_the_fine_clears_everything() -> void:
	GameState.crimes.add(&"raso", 60.0)
	GameState.change_faction_relation(&"raso", -70)
	DialogueManager.set_flag("alcalde_atacat", true)
	DialogueManager.set_flag("sargento_enfrontat", true)
	GameState.add_vaines(500)
	var before: int = GameState.inventory.vaines
	assert_true(DialogueManager.start_dialogue(&"caos_control", ""), "S'hi pot parlar")
	var choice: Dictionary = DialogueManager.get_available_choices()[0]
	assert_contains(String(choice["label"]), "120", "La multa surt al preu")
	DialogueManager.select_choice(0)
	DialogueManager.end_dialogue()
	assert_eq(before - int(GameState.inventory.vaines), 120, "Es cobra")
	assert_eq(GameState.crimes.points(&"raso"), 0.0, "Quedes en paus")
	assert_false(Faction.rejects_player(&"raso"), "I et tornen a vendre")
	assert_false(bool(DialogueManager.get_flag("sargento_enfrontat", false)),
		"El Sargento i l'Ajuntament també ho obliden")


func test_favours_count() -> void:
	GameState.crimes.add(&"raso", 60.0)
	CrimeWatch.report_favour(&"raso")
	assert_true(GameState.crimes.points(&"raso") <= 30.0, "Un favor rebaixa la recerca")
	assert_false(GameState.crimes.is_wanted(&"raso"), "I et deixen de buscar")


func test_crimes_are_saved() -> void:
	GameState.crimes.add(&"raso", 60.0)
	var data: Dictionary = JSON.parse_string(JSON.stringify(
		SaveGame._sanitize_for_json(GameState.to_save_data())))
	GameState.start_new_character("Altra", &"ella")
	assert_eq(GameState.crimes.points(&"raso"), 0.0, "Un personatge nou comença net")
	GameState.restore_from_save_data(data)
	assert_true(GameState.crimes.is_wanted(&"raso"), "Carregar la partida no esborra el crim")


func test_town_hall_follows_the_same_rule() -> void:
	DialogueManager.set_flag("sargento_enfrontat", true)
	GameState.crimes.add(&"raso", 60.0)
	assert_true(_town_hall_guard().is_hostile(), "Mentre et busquen, l'Ajuntament ataca")
	GameState.crimes.forgive(&"raso")
	assert_false(_town_hall_guard().is_hostile(), "Perdonat, torna la calma")


func _town_hall_guard() -> NPC:
	var spawner := Node3D.new()
	spawner.set_script(load("res://scripts/ajuntament_spawner.gd"))
	track(spawner)
	_root().add_child(spawner)
	for child in spawner.get_children():
		if child is NPC and (child as NPC).faction_guard:
			return child
	return null


# --- La relació amb una facció es nota -----------------------------------------

func test_prices_follow_the_relation() -> void:
	var normal := ShopManager.buy_price(&"gasolinera", &"kit_reparacio")
	var normal_sale := ShopManager.sell_price(&"gasolinera", &"kit_reparacio")
	GameState.change_faction_relation(&"raso", 100)
	assert_true(ShopManager.buy_price(&"gasolinera", &"kit_reparacio") < normal, "Als amics, més barat")
	assert_true(ShopManager.sell_price(&"gasolinera", &"kit_reparacio") >= normal_sale,
		"I els paguen igual o més")
	GameState.change_faction_relation(&"raso", -130)
	assert_true(ShopManager.buy_price(&"gasolinera", &"kit_reparacio") > normal, "Als altres, més car")


func test_enemies_and_wanted_are_not_served() -> void:
	assert_false(ShopManager.refuses(&"gasolinera"), "D'entrada, ven a tothom")
	GameState.crimes.add(&"raso", 60.0)
	assert_true(ShopManager.refuses(&"gasolinera"), "A qui busquen no li venen res")
	assert_false(ShopManager.refuses(&"arrabal"), "El Arrabal no en sap res")
	GameState.crimes.forgive(&"raso")
	GameState.change_faction_relation(&"raso", Faction.REFUSAL_RELATION)
	assert_true(ShopManager.refuses(&"gasolinera"), "Ni a qui no poden veure")


func test_faction_doors_close_to_enemies() -> void:
	var door := Door.new()
	track(door)
	door.faction = Faction.CONFEDERACIO_EBRE
	_root().add_child(door)
	assert_false(door._entry_blocked(), "Oberta per a tothom")
	GameState.change_faction_relation(Faction.CONFEDERACIO_EBRE, -60)
	assert_true(door._entry_blocked(), "Tancada per als enemics")


func test_people_greet_you_by_reputation() -> void:
	var npc := _npc("veí", 0.0)
	assert_eq(Faction.greeting(npc.faction), "", "A un desconegut no li diuen res")
	GameState.change_faction_relation(&"raso", 60)
	assert_true(Faction.greeting(npc.faction) != "", "A un amic el saluden")
	GameState.crimes.add(&"raso", 60.0)
	assert_eq(Faction.greeting(npc.faction), Faction.GREETING_COLD, "A qui busquen, no")


func test_local_factions_have_relations() -> void:
	for faction in Faction.LOCAL:
		GameState.change_faction_relation(faction, -10)
		assert_eq(GameState.get_faction_relation(faction), -10, "Relació amb %s" % faction)
