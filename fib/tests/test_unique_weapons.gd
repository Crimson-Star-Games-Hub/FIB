@tool
extends McpTestSuite
## Armes úniques: només es poden aconseguir de qui les porta.

const SpawnerScript := preload("res://scripts/ajuntament_spawner.gd")
const WeaponLibrary := preload("res://scripts/npc_weapon_library.gd")
const ARC := &"arc_voltage"


func suite_name() -> String:
	return "unique_weapons"


func setup() -> void:
	GameState.start_new_character("Prova", &"ella")
	DialogueManager.flags.clear()


func teardown() -> void:
	GameState.start_new_character("Prova", &"ella")
	DialogueManager.flags.clear()


func _count(entries: Array, id: StringName) -> int:
	var total := 0
	for entry in entries:
		if StringName((entry as Dictionary).get("id", &"")) == id:
			total += int((entry as Dictionary).get("count", 0))
	return total


func _town_hall() -> Dictionary:
	var spawner := Node3D.new()
	spawner.set_script(SpawnerScript)
	(Engine.get_main_loop() as SceneTree).root.add_child(spawner)
	track(spawner)
	var people := {}
	for child in spawner.get_children():
		if child is NPC:
			people[(child as NPC).display_name] = child
	return {"spawner": spawner, "people": people}


func test_only_the_mayor_carries_the_arc() -> void:
	for role in WeaponLibrary.ROLE_WEAPONS:
		assert_eq(WeaponLibrary.ROLE_WEAPONS[role] == ARC, role == &"alcalde",
			"L'Arc Voltage és de l'Alcalde i de ningú més (%s)" % role)
	assert_false(ARC in ItemDB.loot_pool() or ARC in ItemDB.basic_loot_pool(),
		"L'Arc Voltage no ha de sortir al botí general")


func test_killing_the_mayor_gives_the_arc_once() -> void:
	var first := _town_hall()
	var mayor := first["people"].get("Alcalde") as NPC
	assert_true(mayor != null, "L'Alcalde ha de ser al despatx")
	if mayor == null:
		return
	mayor.make_hostile()
	assert_eq(mayor.combat_weapon, ARC, "L'Alcalde lluita amb l'Arc Voltage")
	mayor.die(false)
	var loot := mayor.corpse_loot().loot_entries()
	assert_eq(_count(loot, ARC), 1, "El cadàver de l'Alcalde deixa l'Arc Voltage")
	assert_gt(_count(loot, &"bateria"), 0, "I bateries per fer-lo servir")
	var guard := first["people"].get("Guàrdia del vestíbul") as NPC
	guard.die(false)
	assert_eq(_count(guard.corpse_loot().loot_entries(), &"barra_ferro"), 0,
		"Els altres cadàvers no deixen l'arma")
	first["spawner"].free()
	# En tornar-hi, el cadàver conserva l'arma; un cop agafada, no en surt cap més.
	var second := _town_hall()
	var corpse := (second["people"].get("Alcalde") as NPC).corpse_loot()
	assert_eq(_count(corpse.loot_entries(), ARC), 1, "L'arma segueix al cadàver")
	for i in corpse.loot_entries().size():
		if StringName(corpse.loot_entries()[i]["id"]) == ARC:
			corpse.loot_take_at(i, 1)
			break
	second["spawner"].free()
	var third := _town_hall()
	assert_eq(_count((third["people"].get("Alcalde") as NPC).corpse_loot().loot_entries(), ARC), 0,
		"Un cop agafada, l'arma no torna a sortir")
