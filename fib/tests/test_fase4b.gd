@tool
extends McpTestSuite
## Fase 4 (2a part) i preparació de la fase 5: la marxa cap a l'Ebre amb
## tria de bàndol, el torn del Tecnat com a progrés d'accés, la subruta de
## domini entre el Gran Matador i el Vicari, els suports de la batalla de la
## Presa segons flags, i les conseqüències físiques de les gestes en els
## spawners. Vegeu [[Missions principals]].

const BattleSpawner := preload("res://scripts/zaragoza_batalla_spawner.gd")
const DiqueSpawner := preload("res://scripts/puerto_dique_spawner.gd")
const MontjuicSpawner := preload("res://scripts/barcelona_montjuic_spawner.gd")
const HospitalSpawner := preload("res://scripts/hospital_universitari_spawner.gd")


func suite_name() -> String:
	return "fase4b"


func setup() -> void:
	_restart()


func teardown() -> void:
	DialogueManager.end_dialogue()
	_restart()


func _restart() -> void:
	GameState.start_new_character("Prova Fase4B", GameState.GENDER_MALE, {})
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


func test_supports_are_counted_from_the_story_flags() -> void:
	assert_eq(BattleSpawner.supports_for({}, "cde"), 2)
	assert_eq(BattleSpawner.supports_for({"govern_raso": "carlos"}, "cde"), 4)
	assert_eq(BattleSpawner.supports_for({"govern_raso": "garcia"}, "cde"), 3)
	assert_eq(BattleSpawner.supports_for(
		{"orbital_tecnat_actiu": true, "terra_lliure_exposada": true,
			"barons_compte_gran": true, "govern_raso": "carlos"}, "cde"), 8)
	assert_eq(BattleSpawner.supports_for({"govern_raso": "vandalo"}, "horda"), 4)
	assert_eq(BattleSpawner.supports_for(
		{"audiencia_gran_matador": true, "audiencia_vicari": true,
			"matador_domina_vicari": true}, "horda"), 6)
	assert_eq(BattleSpawner.supports_for({"govern_raso": "carlos"}, "horda"), 2,
		"El govern del Raso només compta per al seu bàndol")


func test_choosing_the_cde_side_starts_the_march_and_arms_the_skirmish() -> void:
	DialogueManager.set_flag("cde_audiencia_feta", true)
	assert_true(_say(&"asamblea_clara", ["Estic amb la Confederació"]))
	assert_true(_flag("marxa_costat_cde"))
	assert_true(_flag("marxa_costat_fet"))
	assert_true(_flag("escaramussa_armada"))
	assert_eq(QuestManager.get_status(&"marxa_ebre"), QuestManager.Status.ACTIVE)
	assert_false(_say(&"mzero_general", ["Estic amb la Horda"]),
		"El bàndol es tria un cop: no hi ha canvi de camisa a mitja guerra")


func test_choosing_the_horda_side_starts_the_march() -> void:
	DialogueManager.set_flag("gesta_horda_feta", true)
	assert_true(_say(&"mzero_general", ["Estic amb la Horda"]))
	assert_true(_flag("marxa_costat_horda"))
	assert_eq(QuestManager.get_status(&"marxa_ebre"), QuestManager.Status.ACTIVE)


func test_the_tecnat_queue_progresses_to_a_hearing() -> void:
	DialogueManager.set_flag("granada_4112_conegut", true)
	DialogueManager.set_flag("salma_contacte_fet", true)
	GameState.set_faction_relation(&"tecnat_al_andalus", 50)
	assert_true(_say(&"granada_registradora",
		["Com va el meu torn", "Demano audiència formal", "Ho he sentit"]))
	assert_true(_flag("tecnat_audiencia_feta"))
	assert_false(GameState.get_faction_relation(&"tecnat_al_andalus") > 80)


func test_tecnat_hearing_needs_the_radio_or_the_key() -> void:
	DialogueManager.set_flag("granada_4112_conegut", true)
	GameState.set_faction_relation(&"tecnat_al_andalus", 60)
	assert_true(_say(&"granada_registradora", ["Com va el meu torn"]))
	assert_false(_flag("tecnat_audiencia_feta"),
		"Sense la presentació de la Salma ni la peça, el Consell no et rep")


func test_dominance_subroutes_between_matador_and_vicari() -> void:
	DialogueManager.set_flag("audiencia_vicari", true)
	assert_true(_say(&"gran_matador", ["El Vicari us frena", "Així serà"]),
		"El Matador pot imposar-se al Vicari")
	assert_true(_flag("matador_domina_vicari"))
	_restart()
	DialogueManager.set_flag("audiencia_gran_matador", true)
	assert_true(_say(&"vicari_purgatorio", ["Els Matadores són la força", "Així serà"]),
		"El Vicari pot imposar-se als Matadores")
	assert_true(_flag("vicari_domina_matador"))


func test_the_battle_officer_can_sabotage_and_start() -> void:
	assert_true(_say(&"presa_oficial", ["Comença la batalla", "Al meu lloc"]))
	assert_true(_flag("batalla_presa_armada"))
	assert_eq(QuestManager.get_status(&"batalla_presa"), QuestManager.Status.ACTIVE)
	_restart()
	assert_true(_say(&"presa_oficial", ["Saboteja les comportes", "..."]))
	assert_true(_flag("comporta_sabotejada"))


func test_the_three_battle_epilogues_exist() -> void:
	for id: StringName in [&"presa_cde", &"presa_horda", &"presa_trencada"]:
		assert_false(SuccessionRegistry.epilogue_title(id).is_empty(), String(id))
		assert_false(SuccessionRegistry.epilogue_body(id).is_empty(), String(id))


func test_deeds_leave_garrisons_behind() -> void:
	var dique: Node3D = DiqueSpawner.new()
	dique._ready()
	assert_eq(dique.get_child_count(), 0, "Sense gesta ni cita, el Dique és buit")
	DialogueManager.set_flag("gesta_puerto_feta", true)
	dique._ready()
	assert_eq(dique.get_child_count(), 2, "Amb la gesta hi ha guarnició confederada")
	dique.free()
	var montjuic: Node3D = MontjuicSpawner.new()
	montjuic._ready()
	assert_eq(montjuic.get_child_count(), 0)
	DialogueManager.set_flag("gesta_barcelona_feta", true)
	montjuic._ready()
	assert_eq(montjuic.get_child_count(), 2)
	montjuic.free()


func test_exposed_terra_lliure_puts_a_guard_at_the_hospital() -> void:
	var spawner: Node = HospitalSpawner.new()
	var names: Array = []
	for sheet: Dictionary in spawner.call("full_roster"):
		names.append(String(sheet.get("id", "")))
	assert_false(names.has("GuardaHospital"))
	DialogueManager.set_flag("terra_lliure_exposada", true)
	names.clear()
	for sheet: Dictionary in spawner.call("full_roster"):
		names.append(String(sheet.get("id", "")))
	assert_true(names.has("GuardaHospital"))
	spawner.free()
