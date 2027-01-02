@tool
extends McpTestSuite
## Fase 4 de les missions principals: el jugador és petit. A la CdE
## s'hi puja per gestes (Puerto Hundido, Barcelona o Terra Lliure —
## qualsevol val, com Tarragona pels Escipions) fins a l'audiència del
## President Carles Soler i Puig; a M-Zero s'hi puja per l'arena i la
## penitència, i el Gran Matador i el Vicari només reben amb convocatòria.
## Vegeu [[Missions principals]].

const AsambleaSpawner := preload("res://scripts/zaragoza_asamblea_spawner.gd")
const MZeroSpawner := preload("res://scripts/m_zero_spawner.gd")


func suite_name() -> String:
	return "fase4"


func setup() -> void:
	_restart()


func teardown() -> void:
	DialogueManager.end_dialogue()
	_restart()


func _restart() -> void:
	GameState.start_new_character("Prova Fase4", GameState.GENDER_MALE, {})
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


func _sheets(script: GDScript) -> Dictionary:
	var spawner: Node = script.new()
	var out := {}
	for sheet: Dictionary in spawner.call("full_roster"):
		out[String(sheet.get("id", sheet.get("display_name", "")))] = sheet
	spawner.free()
	return out


func _labels(npc: StringName) -> Array:
	DialogueManager.end_dialogue()
	DialogueManager.start_dialogue(npc, "")
	var out := DialogueManager.get_available_choices().map(func(c: Dictionary) -> String: return String(c["label"]))
	DialogueManager.end_dialogue()
	return out


func _trusted() -> void:
	GameState.set_faction_relation(&"confederacio_ebre", 20)


func _take(city: String) -> void:
	_trusted()
	assert_true(_say(&"asamblea_clara", ["Vull fer alguna cosa", city, "Hi aniré" if city != "Terrassa" else "Miraré"]), city)


func _do_puerto_deed() -> void:
	_take("Puerto Hundido")
	assert_eq(QuestManager.get_status(&"gesta_puerto"), QuestManager.Status.ACTIVE)
	DialogueManager.set_flag("cauce_puerto_net", true)
	DialogueManager.set_flag("dique_control_net", true)
	assert_true(_say(&"asamblea_clara", ["Puerto Hundido ja és net"]))


func test_deeds_are_not_offered_to_strangers() -> void:
	GameState.set_faction_relation(&"confederacio_ebre", 0)
	assert_false(_labels(&"asamblea_clara").any(func(l: String) -> bool: return l.begins_with("Vull fer alguna")))
	_trusted()
	assert_true(_labels(&"asamblea_clara").any(func(l: String) -> bool: return l.begins_with("Vull fer alguna")))


func test_no_president_without_a_deed() -> void:
	assert_false(_sheets(AsambleaSpawner).has("President"))
	DialogueManager.set_flag("cde_audiencia_convocada", true)
	assert_true(_sheets(AsambleaSpawner).has("President"),
		"Amb la convocatòria, el President és a l'Estrado")


func test_walking_in_does_not_win_a_deed() -> void:
	_take("Puerto Hundido")
	QuestManager.notify_area(&"cauce_puerto")
	QuestManager.notify_area(&"dique_control")
	assert_eq(QuestManager.get_status(&"gesta_puerto"), QuestManager.Status.ACTIVE)


func test_any_of_the_three_deeds_opens_the_audience() -> void:
	_do_puerto_deed()
	assert_true(_flag("gesta_puerto_feta"))
	assert_true(_flag("gesta_cde"))
	assert_true(_flag("cde_audiencia_convocada"))
	assert_true(_sheets(AsambleaSpawner).has("President"))
	_restart()
	_take("Barcelona")
	DialogueManager.set_flag("montjuic_control_net", true)
	DialogueManager.set_flag("montjuic_torre_neta", true)
	assert_true(_say(&"asamblea_clara", ["La pujada de Montjuïc"]))
	assert_true(_flag("cde_audiencia_convocada"))


func test_the_president_assigns_a_real_inspection() -> void:
	_do_puerto_deed()
	var relation_before: int = GameState.get_faction_relation(&"confederacio_ebre")
	assert_true(_say(&"asamblea_president", ["Què necessiteu", "Hi vaig"]))
	assert_true(_flag("cde_audiencia_feta"))
	assert_eq(QuestManager.get_status(&"preparacio_cde"), QuestManager.Status.ACTIVE)
	assert_false(GameState.get_faction_relation(&"confederacio_ebre") > 70,
		"Una audiència no et fa íntim del President")
	assert_true(_sheets(AsambleaSpawner).has("President"), "Un cop rebut, el President no s'esfuma")
	assert_gt(GameState.get_faction_relation(&"confederacio_ebre"), relation_before)
	assert_true(_say(&"asamblea_clara", ["El President em vol"]))
	assert_true(_say(&"presa_comportes", ["Provar el volant", "Apuntar-ho"]))
	assert_true(_say(&"presa_quadre", ["Seguir els cables", "Apuntar-ho"]))
	assert_true(_say(&"asamblea_clara", ["Ja he mirat la presa"]))
	assert_eq(QuestManager.get_status(&"preparacio_cde"), QuestManager.Status.COMPLETED)


func _find_terra_proofs() -> void:
	_take("Terrassa")
	assert_true(_say(&"terra_campus", ["Copiar les dates", "Marxar"]))
	assert_true(_say(&"terra_magatzem", ["Comparar les dates", "Marxar"]))


func test_terra_lliure_can_be_exposed() -> void:
	_find_terra_proofs()
	assert_true(_say(&"asamblea_clara", ["Sobre Terra Lliure", "Són ells"]))
	assert_true(_flag("terra_lliure_exposada"))
	assert_true(_flag("cde_audiencia_convocada"))
	assert_eq(QuestManager.get_status(&"gesta_terra"), QuestManager.Status.COMPLETED)


func test_terra_lliure_truce_needs_talking_to_the_doctor() -> void:
	_find_terra_proofs()
	assert_false(_say(&"asamblea_clara", ["Sobre Terra Lliure", "Cada explosió"]),
		"Sense l'oferta de la Doctora no hi ha acord per portar")
	assert_true(_say(&"hospital_doctora", ["He vist el cable", "Què caldria", "L'hi diré"]))
	assert_true(_say(&"asamblea_clara", ["Sobre Terra Lliure", "Cada explosió"]))
	assert_true(_flag("terra_lliure_treva"))
	assert_false(bool(_flag("terra_lliure_exposada")))


func test_silence_about_terra_lliure_is_no_deed() -> void:
	_find_terra_proofs()
	assert_true(_say(&"asamblea_clara", ["Sobre Terra Lliure", "No hi ha res"]))
	assert_true(_flag("terra_lliure_callada"))
	assert_false(bool(_flag("cde_audiencia_convocada")), "Callar no obre l'audiència")


func test_horda_ladder_arena_then_general_then_gran_matador() -> void:
	var sheets := _sheets(MZeroSpawner)
	assert_true(sheets.has("Cacique") and sheets.has("General") and sheets.has("Predicador"))
	assert_false(sheets.has("GranMatador"), "El Gran Matador no és al carrer")
	assert_false(sheets.has("Vicari"), "El Vicari tampoc")
	assert_false(_say(&"arena_campana", ["Tocar la campana"]), "Sense la prova, la campana no es toca")
	assert_true(_say(&"mzero_cacique", ["Què s'ha de fer", "Ho faré"]), "cacic: oferir la prova")
	assert_true(_say(&"arena_campana", ["Tocar la campana", "Entrar-hi"]))
	assert_true(_flag("arena_oberta"))
	GameState.force_add_item(ItemDB.by_id(&"nucli_sentinella"), 2)
	assert_false(_say(&"mzero_cacique", ["Aquí tens els dos nuclis"]), "Els nuclis sols no valen: cal l'ós")
	DialogueManager.set_flag("arena_guanyada", true)
	assert_true(_say(&"mzero_cacique", ["Aquí tens els dos nuclis"]), "cacic: cobrar la gesta")
	assert_false(GameState.has_item(&"nucli_sentinella", 1), "El cacic es queda els nuclis")
	assert_true(_flag("gesta_horda_feta"))
	assert_true(_say(&"mzero_general", ["El Brama diu"]), "general: convocar el Matador")
	assert_true(_sheets(MZeroSpawner).has("GranMatador"))
	assert_true(_say(&"gran_matador", ["La presa, per exemple"]), "gran matador: audiència")
	assert_true(_flag("audiencia_gran_matador"))
	assert_true(_sheets(MZeroSpawner).has("GranMatador"), "Després de rebre't continua a la seva sala")


func test_penitence_costs_time_and_health() -> void:
	assert_true(_say(&"mzero_predicador", ["Vull veure el Vicari", "Hi aniré"]))
	var hp: float = GameState.health.current_hp()
	var hour: float = DayNight.total_hours()
	assert_true(_say(&"zona_cero_genolls", ["Agenollar-s'hi", "Tornar"]))
	assert_gt(hp, GameState.health.current_hp())
	assert_gt(GameState.health.current_hp(), 0.0, "La penitència no mata")
	assert_true(DayNight.total_hours() - hour > 7.9, "Passen vuit hores")
	assert_true(_say(&"mzero_predicador", ["Ja he estat a Zona Cero"]))
	assert_true(_sheets(MZeroSpawner).has("Vicari"))
	assert_true(_say(&"vicari_purgatorio", ["M'heu fet venir", "Entesos"]), "vicari: audiència")
	assert_true(_flag("audiencia_vicari"))


func test_the_trial_bear_is_released_only_by_the_bell() -> void:
	var trial := ArenaTrial.new()
	Engine.get_main_loop().root.add_child(trial)
	assert_true(trial.bear == null)
	DialogueManager.set_flag("arena_oberta", true)
	trial._release()
	assert_true(trial.bear != null)
	trial._on_bear_died(trial.bear)
	assert_true(_flag("arena_guanyada"))
	trial.free()
