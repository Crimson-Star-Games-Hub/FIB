@tool
extends McpTestSuite
## L'emboscada del camí del sud: l'Alcalde no arriba mai a Granada. El maten
## els androides de la Guàrdia unes hores després de marxar, el cadàver queda
## intacte a la clara entre les fàbriques amb l'itinerari a sobre, i la
## missió `rastre_alcalde` guia el jugador fins al cos. Vegeu [[Missions principals]].

const GranadaSpawner := preload("res://scripts/granada_spawner.gd")
const RasoSpawner := preload("res://scripts/raso_npc_spawner.gd")


func suite_name() -> String:
	return "rastre_alcalde"


func setup() -> void:
	_restart()


func teardown() -> void:
	DialogueManager.end_dialogue()
	_restart()


func _restart() -> void:
	GameState.start_new_character("Prova Rastre", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	DialogueManager.flags.clear()
	DialogueManager.reset_mayor_departure()
	QuestManager.load_quests()


func _flag(flag: String) -> Variant:
	return DialogueManager.get_flag(flag, false)


func _sheets(script: GDScript) -> Dictionary:
	var spawner: Node = script.new()
	var out := {}
	for sheet: Dictionary in spawner.call("full_roster"):
		out[String(sheet.get("id", sheet.get("display_name", "")))] = sheet
	spawner.free()
	return out


func _marshal_departure() -> void:
	# Surt ara mateix: el termini d'un dia s'arma quan el flag es posa.
	DialogueManager.set_flag(DialogueManager.MAYOR_LEAVING_FLAG, true)
	# Un dia i unes hores després: ja ha marxat, encara no l'han emboscat.
	DayNight.skip_hours(DialogueManager.MAYOR_DEPARTURE_HOURS + 2.0)
	DialogueManager.resolve_mayor_departure()
	DialogueManager.resolve_mayor_ambush()


func test_the_ambush_kills_him_before_granada() -> void:
	_marshal_departure()
	assert_true(_flag(DialogueManager.MAYOR_LEFT_FLAG), "Al cap d'un dia ja ha marxat")
	assert_false(_flag(DialogueManager.MAYOR_AMBUSH_FLAG),
		"Dues hores després de marxar encara és enmig del trajecte")
	# Abans d'arribar a Granada (10 h de trajecte) ja ha caigut.
	DayNight.skip_hours(DialogueManager.MAYOR_AMBUSH_HOURS)
	assert_true(DialogueManager.resolve_mayor_ambush())
	assert_true(_flag(DialogueManager.MAYOR_AMBUSH_FLAG))
	assert_false(_flag("granada_alcalde_mort"),
		"Ningú no sap encara que és mort: ho descobreix el jugador al bosc")
	assert_false(_flag("alcalde_mort"),
		"No és la mort a El Raso: la Successió ja corre des de la marxa")


func test_the_corpse_is_registered_in_the_south_clearing() -> void:
	_marshal_departure()
	DayNight.skip_hours(DialogueManager.MAYOR_AMBUSH_HOURS + 1.0)
	DialogueManager.resolve_mayor_ambush()
	var record: Dictionary = GameState.get_dead_enemy(DialogueManager.MAYOR_CORPSE_ID)
	assert_false(record.is_empty(), "El cadàver del bosc ha de quedar registrat")
	assert_eq(record.get("position"), DialogueManager.MAYOR_CORPSE_POS)
	assert_eq(String(record.get("scene", "")), SceneTransitions.scene_path("raso"))


func test_no_ambush_if_he_died_in_el_raso() -> void:
	DialogueManager.set_flag(DialogueManager.MAYOR_LEFT_FLAG, true)
	DialogueManager.set_flag("alcalde_mort", true)
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_DEADLINE_FLAG, 0.0)
	assert_false(DialogueManager.resolve_mayor_ambush(),
		"Si ja és mort a El Raso, al bosc no hi ha cap segon cos")
	assert_false(_flag(DialogueManager.MAYOR_AMBUSH_FLAG))


func test_he_never_reaches_granada_alive() -> void:
	DialogueManager.set_flag(DialogueManager.MAYOR_LEFT_FLAG, true)
	DialogueManager.set_flag(DialogueManager.MAYOR_DEPARTURE_DEADLINE_FLAG,
		DayNight.total_hours() - GranadaSpawner.MAYOR_TRAVEL_HOURS - 1.0)
	assert_true(_sheets(GranadaSpawner).has("Alcalde"),
		"Sense emboscada, deu hores després hi seu a la cua")
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	assert_false(_sheets(GranadaSpawner).has("Alcalde"),
		"Emboscat al camí del sud, a Granada no hi arriba mai")


func test_the_intact_corpse_waits_in_el_raso() -> void:
	assert_false(_sheets(RasoSpawner).has("AlcaldeBosc"),
		"Sense emboscada no hi ha cap cadàver a la clara")
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	var sheets := _sheets(RasoSpawner)
	assert_true(sheets.has("AlcaldeBosc"), "El cos l'espera al camí del sud")
	var sheet: Dictionary = sheets["AlcaldeBosc"]
	assert_true(bool(sheet.get("spawn_as_corpse", false)), "Ha de néixer com a cadàver")
	assert_eq(sheet.get("persistent_id"), DialogueManager.MAYOR_CORPSE_ID)
	assert_eq(sheet.get("position"), DialogueManager.MAYOR_CORPSE_POS)
	assert_true((sheet.get("carried_items", []) as Array).has(&"itinerari_alcalde"),
		"L'itinerari que duia a sobre és la prova i descobreix Granada")
	assert_true(bool(sheet.get("drops_weapon", false)),
		"L'Arc Voltage només surt del seu cadàver")
	DialogueManager.set_flag("alcalde_mort", true)
	assert_false(_sheets(RasoSpawner).has("AlcaldeBosc"),
		"Si va morir a El Raso, el cos del bosc no hi és")


func test_the_search_quest_starts_with_the_ambush() -> void:
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	assert_eq(QuestManager.get_status(&"rastre_alcalde"), QuestManager.Status.ACTIVE)
	var waypoint: Dictionary = QuestWaypoints.for_objective(&"rastre_alcalde", "trobar_cos")
	assert_false(waypoint.is_empty(), "L'objectiu del cos ha de tenir waypoint")
	assert_true(QuestWaypoints.is_inside_map_bounds(waypoint),
		"El waypoint ha de caure dins del plànol d'El Raso")
	assert_eq(waypoint.get("x"), DialogueManager.MAYOR_CORPSE_POS.x)
	assert_eq(waypoint.get("z"), DialogueManager.MAYOR_CORPSE_POS.z)


func test_reset_clears_the_ambush() -> void:
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_DEADLINE_FLAG, 12.0)
	DialogueManager.reset_mayor_departure()
	assert_false(_flag(DialogueManager.MAYOR_AMBUSH_FLAG))
	assert_false(_flag(DialogueManager.MAYOR_AMBUSH_DEADLINE_FLAG))
