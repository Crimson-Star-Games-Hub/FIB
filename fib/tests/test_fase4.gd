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


func _do_puerto_deed() -> void:
	assert_true(_say(&"asamblea_clara", ["Vull guanyar-me el nom per Puerto Hundido"]))
	assert_eq(QuestManager.get_status(&"gesta_puerto"), QuestManager.Status.ACTIVE)
	QuestManager.notify_area(&"cauce_puerto")
	QuestManager.notify_area(&"dique_control")
	assert_true(_say(&"asamblea_clara", ["Puerto Hundido és assegurat"]))


func test_no_president_without_a_deed() -> void:
	assert_false(_sheets(AsambleaSpawner).has("President"))
	assert_false(_say(&"asamblea_clara", ["He fet una gesta"]),
		"Sense gesta no hi ha convocatòria")
	DialogueManager.set_flag("cde_audiencia_convocada", true)
	assert_true(_sheets(AsambleaSpawner).has("President"),
		"Amb la convocatòria, el President és a l'Estrado")


func test_any_of_the_three_deeds_opens_the_audience() -> void:
	_do_puerto_deed()
	assert_true(_flag("gesta_puerto_feta"))
	assert_true(_flag("gesta_cde"))
	assert_true(_say(&"asamblea_clara", ["He fet una gesta"]))
	assert_true(_flag("cde_audiencia_convocada"))
	assert_true(_sheets(AsambleaSpawner).has("President"))


func test_the_president_congratulates_and_assigns_the_preparations() -> void:
	_do_puerto_deed()
	_say(&"asamblea_clara", ["He fet una gesta"])
	var relation_before: int = GameState.get_faction_relation(&"confederacio_ebre")
	assert_true(_say(&"asamblea_president", ["Gràcies per rebre'm", "A les ordres"]))
	assert_true(_flag("cde_audiencia_feta"))
	assert_false(_sheets(AsambleaSpawner).has("President"),
		"Fet l'audiència, el President ja no hi és de passada")
	assert_eq(QuestManager.get_status(&"preparacio_cde"), QuestManager.Status.ACTIVE)
	assert_false(GameState.get_faction_relation(&"confederacio_ebre") > 70,
		"Una audiència no et fa íntim del President")
	assert_gt(GameState.get_faction_relation(&"confederacio_ebre"), relation_before)
	# I la preparació comença parlant amb la Clara i inspeccionant la presa.
	assert_true(_say(&"asamblea_clara", ["El President m'ha encarregat"]))
	QuestManager.notify_area(&"presa_zaragoza")
	assert_eq(QuestManager.get_status(&"preparacio_cde"), QuestManager.Status.COMPLETED)


func test_barcelona_and_terra_are_alternative_deeds() -> void:
	# Barcelona: les dues àrees de Montjuïc.
	assert_true(_say(&"asamblea_clara", ["Vull guanyar-me el nom per Barcelona"]))
	QuestManager.notify_area(&"montjuic_control")
	QuestManager.notify_area(&"torre_telefonic")
	assert_true(_say(&"asamblea_clara", ["Barcelona és segura"]))
	assert_true(_flag("gesta_barcelona_feta"))
	# Terra Lliure: les proves del campus.
	_restart()
	assert_true(_say(&"asamblea_clara", ["Vull guanyar-me el nom amb Terra Lliure"]))
	QuestManager.notify_area(&"hospital_campus")
	QuestManager.notify_area(&"hospital_magatzem")
	assert_true(_say(&"asamblea_clara", ["Terra Lliure està exposada"]))
	assert_true(_flag("terra_lliure_exposada"))


func test_horda_ladder_arena_then_general_then_gran_matador() -> void:
	var sheets := _sheets(MZeroSpawner)
	assert_true(sheets.has("Cacique") and sheets.has("General") and sheets.has("Predicador"))
	assert_false(sheets.has("GranMatador"), "El Gran Matador no és al carrer")
	assert_false(sheets.has("Vicari"), "El Vicari tampoc")
	assert_true(_say(&"mzero_cacique", ["Què he de demostrar"]), "cacique: oferir la prova")
	QuestManager.notify_area(&"arena_monumental")
	GameState.force_add_item(ItemDB.by_id(&"nucli_sentinella"), 2)
	assert_true(_say(&"mzero_cacique", ["Ja he entrat"]), "cacique: cobrar la gesta")
	assert_true(_flag("gesta_horda_feta"))
	assert_true(_say(&"mzero_general", ["El cacique Brama"]), "general: convocar el Matador")
	assert_true(_flag("sgh_matador_convocada"))
	assert_true(_sheets(MZeroSpawner).has("GranMatador"))
	assert_true(_say(&"gran_matador", ["Escoltaré", "Hi seré"]), "gran matador: audiència")
	assert_true(_flag("audiencia_gran_matador"))
	assert_true(_flag("tensio_vicari_matador"),
		"L'audiència del Matador deixa tensió amb el Purgatorio")


func test_penitence_opens_the_vicari_audience_without_excluding_the_matador() -> void:
	assert_true(_say(&"mzero_predicador", ["Vull fer penitència"]), "predicador: oferir penitència")
	QuestManager.notify_area(&"zona_cero_penitencia")
	assert_true(_say(&"mzero_predicador", ["Ja he baixat"]), "predicador: cobrar penitència")
	assert_true(_flag("sgh_vicari_convocada"))
	assert_true(_sheets(MZeroSpawner).has("Vicari"))
	# Els dos camins poden conviure: la tensió no tanca cap porta.
	DialogueManager.set_flag("sgh_matador_convocada", true)
	assert_true(_sheets(MZeroSpawner).has("GranMatador"))
	assert_true(_say(&"vicari_purgatorio", ["Escoltaré", "Entre els dos"]), "vicari: audiència")
	assert_true(_flag("audiencia_vicari"))
