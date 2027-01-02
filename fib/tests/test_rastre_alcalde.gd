@tool
extends McpTestSuite
## L'última nit de l'Alcalde: no arriba mai a Granada. Aguanta el setge de quatre androides de la Guàrdia a la
## Venta del Contador, a mig camí, i queda assegut a la porta amb l'itinerari a sobre. `rastre_alcalde` no comença
## quan mor, sinó quan algú en porta la notícia. Vegeu [[Missions principals]].

const GranadaSpawner := preload("res://scripts/granada_spawner.gd")
const RasoSpawner := preload("res://scripts/raso_npc_spawner.gd")
const VentaSpawner := preload("res://scripts/venta_contador_spawner.gd")
const Siege := preload("res://scripts/venta_contador_siege.gd")
const PortCarter := preload("res://scripts/raso_port_carter.gd")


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
	# Abans d'arribar a Granada ja ha caigut.
	DayNight.skip_hours(DialogueManager.MAYOR_AMBUSH_HOURS)
	assert_true(DialogueManager.resolve_mayor_ambush())
	assert_true(_flag(DialogueManager.MAYOR_AMBUSH_FLAG))
	assert_false(_flag("granada_alcalde_mort"),
		"Ningú no sap encara que és mort: ho descobreix el jugador a la venta")
	assert_false(_flag("alcalde_mort"),
		"No és la mort a El Raso: la Successió ja corre des de la marxa")


func test_the_corpse_is_registered_at_the_inn() -> void:
	_marshal_departure()
	DayNight.skip_hours(DialogueManager.MAYOR_AMBUSH_HOURS + 1.0)
	DialogueManager.resolve_mayor_ambush()
	var record: Dictionary = GameState.get_dead_enemy(DialogueManager.MAYOR_CORPSE_ID)
	assert_false(record.is_empty(), "El cadàver ha de quedar registrat")
	assert_eq(record.get("position"), DialogueManager.MAYOR_CORPSE_POS)
	assert_eq(String(record.get("scene", "")), SceneTransitions.scene_path("venta_contador"))


func test_no_ambush_if_he_died_in_el_raso() -> void:
	DialogueManager.set_flag(DialogueManager.MAYOR_LEFT_FLAG, true)
	DialogueManager.set_flag("alcalde_mort", true)
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_DEADLINE_FLAG, 0.0)
	assert_false(DialogueManager.resolve_mayor_ambush(),
		"Si ja és mort a El Raso, a la venta no hi ha cap segon cos")
	assert_false(_flag(DialogueManager.MAYOR_AMBUSH_FLAG))


func test_he_never_reaches_granada_alive() -> void:
	DialogueManager.set_flag(DialogueManager.MAYOR_LEFT_FLAG, true)
	DialogueManager.set_flag(DialogueManager.MAYOR_DEPARTURE_DEADLINE_FLAG,
		DayNight.total_hours() - GranadaSpawner.MAYOR_TRAVEL_HOURS - 1.0)
	assert_true(_sheets(GranadaSpawner).has("Alcalde"),
		"Sense emboscada, dos dies després hi seu a la cua")
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	assert_false(_sheets(GranadaSpawner).has("Alcalde"),
		"Mort a la venta, a Granada no hi arriba mai")


func test_he_sits_at_the_door_of_the_inn() -> void:
	assert_false(_sheets(VentaSpawner).has("AlcaldeVenta"), "Abans del setge no hi ha cap cos")
	assert_true(_sheets(VentaSpawner).has("Ventera"), "La casa està oberta igualment")
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	assert_false(_sheets(RasoSpawner).has("AlcaldeBosc"), "A les portes d'El Raso ja no hi cau")
	var sheet: Dictionary = _sheets(VentaSpawner)["AlcaldeVenta"]
	assert_true(bool(sheet.get("spawn_as_corpse", false)), "Ha de néixer com a cadàver")
	assert_eq(sheet.get("corpse_pose"), &"assegut", "Va morir assegut, de cara al camí")
	assert_eq(sheet.get("persistent_id"), DialogueManager.MAYOR_CORPSE_ID)
	assert_eq(sheet.get("position"), DialogueManager.MAYOR_CORPSE_POS)
	assert_true((sheet.get("carried_items", []) as Array).has(&"itinerari_alcalde"),
		"L'itinerari que duia a sobre és la prova i descobreix Granada")
	assert_true(bool(sheet.get("drops_weapon", false)), "L'Arc Voltage només surt del seu cadàver")
	DialogueManager.set_flag("alcalde_enterrat", true)
	assert_false(_sheets(VentaSpawner).has("AlcaldeVenta"), "Enterrat, a la porta ja no hi és")
	DialogueManager.set_flag("alcalde_enterrat", false)
	DialogueManager.set_flag("alcalde_mort", true)
	assert_false(_sheets(VentaSpawner).has("AlcaldeVenta"), "Si va morir a El Raso, aquí no hi ha cap cos")


func test_he_took_three_machines_with_him() -> void:
	assert_eq(Siege.WRECKS.size(), 3)
	var wreck = load("res://scripts/guardia_android.gd").new()
	wreck.porta_clau = false
	for row: Dictionary in wreck.corpse_sure_loot():
		assert_ne(StringName(String(row["id"])), &"clau_orbital", "La peça se la va endur la quarta")
	wreck.free()


func test_his_death_alone_does_not_start_any_quest() -> void:
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	assert_ne(QuestManager.get_status(&"rastre_alcalde"), QuestManager.Status.ACTIVE,
		"Ningú no n'ha dit res: la missió no pot sortir del no-res")
	DialogueManager.set_flag(DialogueManager.MAYOR_NEWS_FLAG, true)
	assert_eq(QuestManager.get_status(&"rastre_alcalde"), QuestManager.Status.ACTIVE)
	var waypoint: Dictionary = QuestWaypoints.for_objective(&"rastre_alcalde", "trobar_cos")
	assert_false(waypoint.is_empty(), "L'objectiu del cos ha de tenir waypoint")
	assert_true(QuestWaypoints.is_inside_map_bounds(waypoint), "Ha de caure dins del plànol de la venta")
	assert_true(absf(float(waypoint.get("x")) - DialogueManager.MAYOR_CORPSE_POS.x) < 0.5)
	assert_true(absf(float(waypoint.get("z")) - DialogueManager.MAYOR_CORPSE_POS.z) < 0.5)


## Etiquetes de les respostes que es veuen en obrir un diàleg.
func _labels(npc: StringName) -> Array[String]:
	DialogueManager.end_dialogue()
	DialogueManager.start_dialogue(npc, "")
	# Els textos llargs van per pàgines: les respostes són a l'última.
	while DialogueManager.get_available_choices().any(func(choice: Dictionary) -> bool: return choice.get("advance", false)):
		DialogueManager.select_choice(0)
	var out: Array[String] = []
	for choice: Dictionary in DialogueManager.get_available_choices():
		out.append(String(choice["label"]))
	return out


func _pick(label: String) -> void:
	var choices := DialogueManager.get_available_choices()
	for i in choices.size():
		if String(choices[i]["label"]).begins_with(label):
			DialogueManager.select_choice(i)
			return
	assert_true(false, "Hi falta la resposta «%s»" % label)


func test_every_carter_says_it_first_thing() -> void:
	assert_eq(DialogueManager.peek_start_node(&"caravana"), "inici", "Abans del setge no hi ha res per explicar")
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	assert_eq(DialogueManager.peek_start_node(&"caravana"), "venta", "Ho diu sense que l'hi preguntin")
	DialogueManager.start_dialogue(&"caravana")
	assert_true(_flag(DialogueManager.MAYOR_NEWS_FLAG))
	assert_true(GameState.is_provincial_location_discovered(&"venta_contador"), "I ja saps on és")
	assert_eq(DialogueManager.peek_start_node(&"caravana"), "inici", "Només ho diu un cop")


## La via principal no depèn de qui mana, de qui és viu ni de cap pregunta.
func test_a_carter_comes_down_to_el_raso() -> void:
	assert_false(PortCarter.is_waiting(), "Abans del setge no ha baixat ningú")
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	assert_true(PortCarter.is_waiting())
	assert_ne(StringName(PortCarter.sheet()["faction"]), &"raso", "És de pas")
	DialogueManager.start_dialogue(&"traginer_port")
	assert_true(_flag(DialogueManager.MAYOR_NEWS_FLAG), "N'hi ha prou d'escoltar-lo")
	assert_eq(QuestManager.get_status(&"rastre_alcalde"), QuestManager.Status.ACTIVE)
	assert_true(GameState.is_provincial_location_discovered(&"venta_contador"))
	assert_false(PortCarter.is_waiting(), "Un cop dit, ja no hi ha de tornar")


func test_no_carter_if_he_died_in_el_raso() -> void:
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	DialogueManager.set_flag("alcalde_mort", true)
	assert_false(PortCarter.is_waiting())


## Qui acabi la Successió sense saber-ho ho sent de qui ha guanyat, i la crònica surt igualment.
func test_whoever_wins_the_succession_tells_it() -> void:
	const FINALS := [
		[&"carlos", "successio_carlos_victoria"], [&"doctor_garcia", "successio_garcia_final"],
		[&"vandal_lider", "javier_victoria"], [&"capella", "successio_andres_final_acte"],
		[&"capella", "successio_andres_final_sincer"], [&"capella", "successio_andres_proclama_sense_pilar"],
	]
	for pending: bool in [false, true]:
		for row: Array in FINALS:
			_restart()
			DialogueManager.set_flag(DialogueManager.MAYOR_LEFT_FLAG, true)
			DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
			DialogueManager.set_flag(DialogueManager.MAYOR_NEWS_FLAG, not pending)
			assert_true(DialogueManager.start_dialogue_at(row[0], "", row[1]), str(row))
			var told := _read_to_the_end()
			assert_eq(told.contains("Venta del Contador"), pending, "%s: la notícia, només si cal (%s)" % [row, told])
			assert_true(_flag(DialogueManager.MAYOR_NEWS_FLAG), "%s: en sortir ja se sap" % [row])
			assert_false(String(DialogueManager.get_flag(DialogueManager.PENDING_CHRONICLE_FLAG, "")).is_empty(),
				"%s: la crònica no es pot perdre" % [row])


func test_the_new_ruler_tells_it_later_too() -> void:
	for npc: StringName in [&"carlos", &"doctor_garcia", &"vandal_lider", &"capella"]:
		_restart()
		DialogueManager.set_flag(DialogueManager.MAYOR_LEFT_FLAG, true)
		DialogueManager.set_flag("successio_resolta", true)
		DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
		DialogueManager.start_dialogue(npc)
		assert_contains(_read_to_the_end(), "Venta del Contador", String(npc))
		assert_true(_flag(DialogueManager.MAYOR_NEWS_FLAG), String(npc))


## Llegeix el diàleg fins al final sense desviar-se'n. Retorna tot el que s'ha dit.
func _read_to_the_end() -> String:
	var said := ""
	for i in 20:
		if DialogueManager.get_available_choices().is_empty():
			break
		said += String(DialogueManager.get_current_node().get("text", "")) + "\n"
		var labels := DialogueManager.get_available_choices().map(func(choice: Dictionary) -> String: return choice["label"])
		var way := labels.size() - 1
		for label: String in ["Que quedi escrit.", "Hi aniré.", "Hi pujaré."]:
			if labels.has(label):
				way = labels.find(label)
		DialogueManager.select_choice(way)
	return said


func test_carlos_waits_for_a_paper_that_never_comes() -> void:
	const ASK := "Has sabut res de l'Alcalde?"
	DialogueManager.set_flag(DialogueManager.MAYOR_LEFT_FLAG, true)
	assert_true(_labels(&"carlos").has(ASK), "Mentre és de camí, encara l'espera")
	_pick(ASK)
	assert_false(_flag(DialogueManager.MAYOR_NEWS_FLAG), "Encara no ha passat res")
	assert_true(GameState.is_provincial_location_discovered(&"venta_contador"))
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	assert_true(_labels(&"carlos").has(ASK))
	_pick(ASK)
	assert_true(_flag(DialogueManager.MAYOR_NEWS_FLAG), "El paper no ha baixat")


func test_the_landlady_buries_him() -> void:
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	const BURY := "Enterreu-lo, si us plau."
	assert_false(_labels(&"ventera").has(BURY), "Primer cal haver-lo vist")
	DialogueManager.set_flag(DialogueManager.MAYOR_SEEN_FLAG, true)
	assert_true(_labels(&"ventera").has(BURY))
	_pick(BURY)
	assert_eq(GameState.inventory.count_of(&"itinerari_alcalde"), 0)
	_pick("No vull res seu")
	assert_true(_flag("alcalde_enterrat"))
	assert_eq(GameState.inventory.count_of(&"itinerari_alcalde"), 1, "Sense el paper, la trama quedaria encallada")


func test_she_does_not_give_the_paper_twice() -> void:
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	DialogueManager.set_flag(DialogueManager.MAYOR_SEEN_FLAG, true)
	GameState.add_item(ItemDB.by_id(&"itinerari_alcalde"), 1)
	_labels(&"ventera")
	_pick("Enterreu-lo")
	_pick("Ja ho tinc")
	assert_true(_flag("alcalde_enterrat"))
	assert_eq(GameState.inventory.count_of(&"itinerari_alcalde"), 1)


## Si el mata el jugador a El Raso i no el registra, algú li ha de dir que duia papers.
func test_someone_hints_at_the_papers_of_a_mayor_killed_at_home() -> void:
	for row: Array in [[&"carlos", "successio_pitch"], [&"capella", "successio_pitch"], [&"guarda_ajuntament", "marxat"]]:
		_restart()
		DialogueManager.set_flag("alcalde_mort", true)
		DialogueManager.start_dialogue_at(row[0], "", row[1])
		assert_contains(_read_to_the_end(), "papers", str(row))
		DialogueManager.end_dialogue()
		GameState.add_item(ItemDB.by_id(&"itinerari_alcalde"), 1)
		DialogueManager.start_dialogue_at(row[0], "", row[1])
		assert_false(_read_to_the_end().contains("papers"), "%s: ja els té" % [row])


func test_an_old_save_moves_the_body_to_the_inn() -> void:
	DialogueManager.set_flag(DialogueManager.MAYOR_LEFT_FLAG, true)
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	GameState.mark_enemy_dead(DialogueManager.MAYOR_CORPSE_ID, Vector3(24.0, 0.3, 99.0), 0.0,
		SceneTransitions.scene_path("raso"))
	DialogueManager.resolve_mayor_ambush()
	var record: Dictionary = GameState.get_dead_enemy(DialogueManager.MAYOR_CORPSE_ID)
	assert_eq(String(record.get("scene", "")), SceneTransitions.scene_path("venta_contador"))
	assert_eq(record.get("position"), DialogueManager.MAYOR_CORPSE_POS)
	assert_true(_flag(DialogueManager.MAYOR_NEWS_FLAG), "La missió ja anava en marxa")


func test_reset_clears_the_ambush() -> void:
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_DEADLINE_FLAG, 12.0)
	DialogueManager.reset_mayor_departure()
	assert_false(_flag(DialogueManager.MAYOR_AMBUSH_FLAG))
	assert_false(_flag(DialogueManager.MAYOR_AMBUSH_DEADLINE_FLAG))
