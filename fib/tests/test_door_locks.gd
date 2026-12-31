@tool
extends McpTestSuite
## Portes tancades: claus, panys que es forcen amb Mecànica i minijoc.

const MOTEL_SCENE := "res://scenes/motel.tscn"
const Result := LockPickPuzzle.Result
const STEP := 1.0 / 60.0


func suite_name() -> String:
	return "door_locks"


func setup() -> void:
	GameState.start_new_character("Prova", GameState.GENDER_MALE)
	GameState.clear_modals()
	for id in Attribute.ALL:
		GameState.stats.set_attribute(id, 0)


func teardown() -> void:
	GameState.start_new_character("Prova", GameState.GENDER_MALE)
	GameState.clear_modals()


func _give(id: StringName, count: int = 1) -> void:
	GameState.force_add_item(ItemDB.by_id(id), count)


func _door(lock: DoorLock) -> Door:
	var door := Door.new()
	door.lock = lock
	door.prompt_text = "Habitació [E]"
	Engine.get_main_loop().root.add_child(door)
	track(door)
	return door


func _puzzle(level: int, skill: int, rng_seed: int = 1) -> LockPickPuzzle:
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	return LockPickPuzzle.new(level, skill, rng)


## Aixeca el pitó fins a la línia de tall i el deixa anar.
func _set_binding(puzzle: LockPickPuzzle) -> Result:
	puzzle.move_to(puzzle.binding())
	var guard := 0
	while not puzzle.is_aligned(puzzle.current) and guard < 1000:
		puzzle.tick(STEP, true)
		guard += 1
	return puzzle.tick(STEP, false)


# --- Regles del minijoc -------------------------------------------------------

func test_every_level_can_be_solved_with_the_minimum_skill() -> void:
	for level in [DoorLock.EASY, DoorLock.MEDIUM, DoorLock.HARD, DoorLock.EXPERT, DoorLock.MASTER]:
		for rng_seed in 20:
			var puzzle := _puzzle(level, level, rng_seed)
			var last := Result.NONE
			for i in puzzle.cuts.size():
				last = _set_binding(puzzle)
			assert_eq(last, Result.OPENED, "El nivell %d s'ha de poder obrir" % level)
			assert_true(puzzle.opened)
			assert_eq(puzzle.wear, 0.0, "Sense errors la ganzúa no pateix")
			# La finestra ha de donar temps de reaccionar.
			assert_gt(2.0 * puzzle.tolerance / puzzle.bind_speed, 0.18)


func test_only_the_binding_pin_can_be_set() -> void:
	var puzzle := _puzzle(DoorLock.MEDIUM, 10)
	var free := (puzzle.binding() + 1) % puzzle.cuts.size()
	puzzle.move_to(free)
	while not puzzle.is_aligned(free) and puzzle.heights[free] < 1.0:
		puzzle.tick(0.01, true)
	assert_eq(puzzle.tick(STEP, false), Result.SLIPPED)
	assert_false(puzzle.fixed[free])
	for i in 60:
		puzzle.tick(STEP, false)
	assert_eq(puzzle.heights[free], 0.0, "La molla el torna a baixar")


func test_pushing_too_far_drops_the_last_pin_and_breaks_the_pick() -> void:
	var puzzle := _puzzle(DoorLock.MEDIUM, 10)
	assert_eq(_set_binding(puzzle), Result.SET)
	assert_eq(puzzle.fixed_count(), 1)
	puzzle.move_to(puzzle.binding())
	var result := Result.NONE
	while result == Result.NONE:
		result = puzzle.tick(STEP, true)
	assert_eq(result, Result.OVERSET)
	assert_eq(puzzle.fixed_count(), 0, "El darrer fixat cau")
	assert_gt(puzzle.wear, 0.3)
	puzzle.tick(STEP, false)
	puzzle.move_to(puzzle.binding())
	var guard := 0
	while result != Result.BROKEN and guard < 5000:
		result = puzzle.tick(STEP, true)
		guard += 1
	assert_eq(result, Result.BROKEN)
	puzzle.replace_pick()
	assert_eq(puzzle.wear, 0.0)


func test_skill_and_level_change_the_lock() -> void:
	assert_gt(LockPickPuzzle.pin_count(DoorLock.MASTER), LockPickPuzzle.pin_count(DoorLock.EASY))
	assert_gt(LockPickPuzzle.tolerance_for(10, 30), LockPickPuzzle.tolerance_for(10, 10))
	assert_eq(LockPickPuzzle.tolerance_for(10, 100), LockPickPuzzle.TOLERANCE_MAX)


# --- Portes -------------------------------------------------------------------

func test_a_locked_door_needs_skill_and_picks() -> void:
	var lock := DoorLock.pickable(&"prova_porta", 10)
	var door := _door(lock)
	door.interact()
	assert_false(door._open)
	assert_contains(door._prompt.text, "TANCAT: Mecànica 10")
	assert_contains(lock.obstacle(), "Mecànica 10")
	GameState.stats.set_attribute(Attribute.ASTUCIA, 50)
	assert_false(lock.can_open(), "Les portes demanen Mecànica, no Astúcia")
	GameState.stats.set_attribute(Attribute.MECANICA, 10)
	assert_contains(lock.obstacle(), "ganzúa")
	_give(DoorLock.PICK_ITEM)
	assert_eq(lock.obstacle(), "")
	assert_contains(lock.status(), "FORÇAR")
	var xp := GameState.stats.xp
	door._on_lock_picked()
	assert_true(door._open)
	assert_gt(GameState.stats.xp, xp)
	assert_false(_door(DoorLock.pickable(&"prova_porta", 10)).lock.is_closed(), "En tornar-hi continua oberta")


func test_a_key_opens_without_skill() -> void:
	var door := _door(MotelLocks.for_room(3))
	door.interact()
	assert_false(door._open)
	GameState.stats.set_attribute(Attribute.MECANICA, 100)
	_give(DoorLock.PICK_ITEM)
	assert_contains(door.lock.obstacle(), "clau de l'Elías", "La 3 no es pot forçar")
	_give(MotelLocks.KEY_ROOM_3)
	assert_contains(door.lock.status(), "CLAU")
	door.interact()
	assert_true(door._open)
	assert_true(GameState.has_item(MotelLocks.KEY_ROOM_3), "La clau no es gasta")


func test_nobody_gets_locked_inside_a_room() -> void:
	var door := _door(MotelLocks.for_room(12))
	door.lock_inside = 1.0
	var player := Node3D.new()
	door.add_child(player)
	door._player = player
	player.position = Vector3(0, 0, -1)
	assert_true(door._lock_closed(), "Des del passadís és tancada")
	door._process(0.0)
	assert_contains(door._prompt.text, "TANCAT")
	assert_gt(-door._prompt.position.z, door.thickness, "El rètol va davant de la fulla")
	player.position = Vector3(0, 0, 1)
	assert_false(door._lock_closed(), "Des de dins el pestell gira amb la mà")
	door._process(0.0)
	assert_false(door._prompt.text.contains("TANCAT"))
	assert_gt(door._prompt.position.z, door.thickness)


func test_unlocked_doors_are_saved_and_reset() -> void:
	GameState.unlock_door(&"prova_desada")
	var data: Dictionary = JSON.parse_string(JSON.stringify(GameState.to_save_data()))
	GameState.start_new_character("Altra", GameState.GENDER_MALE)
	assert_false(GameState.is_door_unlocked(&"prova_desada"))
	GameState.restore_from_save_data(data)
	assert_true(GameState.is_door_unlocked(&"prova_desada"))


# --- Pantalla -----------------------------------------------------------------

func _screen(level: int) -> LockPickScreen:
	var screen := LockPickScreen.new()
	Engine.get_main_loop().root.add_child(screen)
	track(screen)
	screen.open_for(DoorLock.pickable(&"prova_pantalla", level))
	return screen


func test_breaking_the_last_pick_ends_the_attempt() -> void:
	_give(DoorLock.PICK_ITEM, 2)
	var screen := _screen(DoorLock.EASY)
	for left in [1, 0]:
		screen.puzzle.move_to(screen.puzzle.binding())
		var guard := 0
		while GameState.inventory.count_of(DoorLock.PICK_ITEM) > left and guard < 5000:
			screen.advance(STEP, true)
			guard += 1
		assert_eq(GameState.inventory.count_of(DoorLock.PICK_ITEM), left)
		assert_eq(screen._ending, left == 0)
	var results: Array = []
	screen.finished.connect(func(opened: bool) -> void: results.append(opened))
	screen._finish_when_ready(LockPickScreen.END_TIME + 0.1)
	assert_eq(results, [false])


func test_solving_it_reports_success_and_sounds_exist() -> void:
	_give(DoorLock.PICK_ITEM)
	var screen := _screen(DoorLock.EASY)
	while not screen.puzzle.opened:
		screen.puzzle.move_to(screen.puzzle.binding())
		while not screen.puzzle.is_aligned(screen.puzzle.current):
			screen.advance(STEP, true)
		screen.advance(STEP, false)
	var results: Array = []
	screen.finished.connect(func(opened: bool) -> void: results.append(opened))
	screen._finish_when_ready(LockPickScreen.END_TIME + 0.1)
	assert_eq(results, [true])
	assert_false(screen.visible)
	assert_eq(GameState.inventory.count_of(DoorLock.PICK_ITEM), 1, "Obrir-lo bé no en gasta cap")
	for path in LockPickScreen.SOUNDS.values() + [LockPickScreen.START_SOUND]:
		assert_true(ResourceLoader.exists(path), path)


# --- Motel --------------------------------------------------------------------

func test_every_motel_room_and_the_balcony_are_locked() -> void:
	var inst := (load(MOTEL_SCENE) as PackedScene).instantiate()
	Engine.get_main_loop().root.add_child(inst)
	track(inst)
	var with_key := 0
	for num in range(1, 13):
		var door := inst.find_child("PortaHabitacio%d" % num, true, false) as Door
		assert_true(door != null and door.lock != null, "L'habitació %d ha de tenir pany" % num)
		if door == null or door.lock == null:
			continue
		assert_true(door.lock.is_closed())
		assert_true(door.lock_inside != 0.0)
		with_key += int(door.lock.key_item != &"")
	assert_eq(with_key, 2, "Només la 3 i la 6 tenen clau")
	var balcony := inst.find_child("PortaBalcoPlantaAlta", true, false) as Door
	assert_eq(balcony.lock.id, MotelLocks.BALCONY_ID)
	for num in [1, 12]:
		for node in inst.find_child("Habitacio%d" % num, true, false).find_children("*", "Node3D", true, false):
			if node is LootContainer:
				assert_eq((node as LootContainer).empty_chance, 0.0, "Cap moble tancat no és buit")
	assert_contains(FileAccess.get_file_as_string("res://scripts/raso_world.gd"),
		"upper_door.lock = MotelLocks.for_balcony()", "Per fora, la porta del balcó és la mateixa")


func test_elias_always_has_a_way_to_give_the_keys() -> void:
	var dialogue: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dialogues/elias.json"))
	var nodes: Dictionary = dialogue["nodes"]
	assert_contains(JSON.stringify(nodes["problema"]), "clau_motel_3", "La clau ve amb l'encàrrec")
	assert_contains(JSON.stringify(nodes["espera"]), "clau_perduda", "Partides desades sense clau")
	for id in ["arribada", "espera"]:
		assert_contains(JSON.stringify(nodes[id]), "\"habitacio\"", "La 6 es pot llogar des de %s" % id)
	assert_contains(JSON.stringify(nodes["recompensa_rebuda"]), "habitacio_regal")
	var dm: DialogueManager = load("res://scripts/dialogue_manager.gd").new()
	dm.game_state = GameState
	track(dm)
	assert_true(dm._eval_condition({"lacks_item": "clau_motel_6"}))
	dm._apply_effects([{"item": "clau_motel_6"}])
	assert_true(GameState.has_item(MotelLocks.KEY_ROOM_6))
	assert_false(dm._eval_condition({"lacks_item": "clau_motel_6"}))


func test_old_saves_keep_what_was_open() -> void:
	var previous: Variant = DialogueManager.get_flag("motel_resolt", false)
	DialogueManager.set_flag("motel_resolt", false)
	MotelLocks.open_what_was_already_used()
	assert_true(MotelLocks.for_room(3).is_closed())
	assert_true(MotelLocks.for_room(6).is_closed())
	DialogueManager.set_flag("motel_resolt", true)
	GameState.building.add(MotelBuildRoom.ZONE_ID, BuildState.make_record(&"raso/bed", Vector3.ZERO, 0.0))
	MotelLocks.open_what_was_already_used()
	assert_false(MotelLocks.for_room(3).is_closed())
	assert_false(MotelLocks.for_room(6).is_closed())
	DialogueManager.set_flag("motel_resolt", previous)
