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


func test_supports_come_from_who_has_a_reason_to_be_there() -> void:
	var cde := BattleSpawner.supports_for({}, "cde")
	var horda := BattleSpawner.supports_for({}, "horda")
	assert_gt(cde, 30)
	assert_gt(horda, 40)
	assert_eq(BattleSpawner.supports_for({"govern_raso": "carlos"}, "cde"), cde + 10)
	assert_eq(BattleSpawner.supports_for({"govern_raso": "garcia"}, "cde"), cde)
	assert_eq(BattleSpawner.supports_for({"terra_lliure_exposada": true}, "cde"), cde - 9,
		"Un terç de la guarnició és a Terrassa escorcollant un hospital")
	assert_eq(BattleSpawner.supports_for({"terra_lliure_treva": true}, "cde"), cde + 8)
	assert_eq(BattleSpawner.supports_for({"govern_raso": "vandalo"}, "horda"), horda + 10)
	assert_eq(BattleSpawner.supports_for({"audiencia_gran_matador": true, "audiencia_vicari": true,
		"matador_domina_vicari": true}, "horda"), horda + 21)
	assert_eq(BattleSpawner.supports_for({"govern_raso": "carlos"}, "horda"), horda,
		"El govern del Raso només compta per al seu bàndol")
	# El tret orbital no retalla el recompte: es crida a mig combat i esmena la cua llavors.
	assert_eq(horda, BattleSpawner.supports_for({"orbital_objectiu": "horda"}, "horda"))


func test_choosing_the_cde_side_starts_the_march_and_arms_the_skirmish() -> void:
	DialogueManager.set_flag("cde_audiencia_feta", true)
	assert_true(_say(&"asamblea_clara", ["Estic amb vosaltres"]))
	assert_true(_flag("marxa_costat_cde"))
	assert_true(_flag("marxa_costat_fet"))
	assert_true(_flag("marxa_riba_armada"))
	assert_false(_flag("escaramussa_armada"), "Primer cau la riba nord; el pont ve després")
	assert_eq(QuestManager.get_status(&"riba_nord"), QuestManager.Status.ACTIVE)
	assert_eq(QuestManager.get_status(&"marxa_ebre"), QuestManager.Status.ACTIVE)
	DialogueManager.set_flag("gesta_horda_feta", true)
	assert_false(_say(&"mzero_general", ["Vull anar a la presa"]),
		"El bàndol es tria un cop: no hi ha canvi de camisa a mitja guerra")


func test_choosing_the_horda_side_starts_the_march() -> void:
	DialogueManager.set_flag("gesta_horda_feta", true)
	assert_true(_say(&"mzero_general", ["Vull anar a la presa", "Sí. Amb vosaltres"]))
	assert_true(_flag("marxa_costat_horda"))
	assert_eq(QuestManager.get_status(&"marxa_ebre"), QuestManager.Status.ACTIVE)


func test_the_tecnat_queue_progresses_to_a_hearing() -> void:
	DialogueManager.set_flag("granada_4112_conegut", true)
	DialogueManager.set_flag("salma_contacte_fet", true)
	GameState.set_faction_relation(&"tecnat_al_andalus", 50)
	assert_true(_say(&"granada_registradora",
		["Com va el meu torn", "Demano audiència formal", "Ho he entès"]))
	assert_true(_flag("tecnat_audiencia_feta"))
	assert_false(GameState.get_faction_relation(&"tecnat_al_andalus") > 80)


func test_tecnat_hearing_needs_the_radio_or_the_key() -> void:
	DialogueManager.set_flag("granada_4112_conegut", true)
	GameState.set_faction_relation(&"tecnat_al_andalus", 60)
	assert_true(_say(&"granada_registradora", ["Com va el meu torn"]))
	assert_false(_flag("tecnat_audiencia_feta"),
		"Sense la presentació de la Salma ni la peça, el Consell no et rep")


func test_dominance_is_exclusive() -> void:
	DialogueManager.set_flag("audiencia_vicari", true)
	DialogueManager.set_flag("audiencia_gran_matador", true)
	assert_true(_say(&"gran_matador", ["El Vicari us reparteix", "Preneu-la ara"]))
	assert_true(_flag("matador_domina_vicari"))
	assert_false(_say(&"vicari_purgatorio", ["La llista de l'aigua"]), "Qui ja mana no pot ser manat")
	_restart()
	DialogueManager.set_flag("audiencia_vicari", true)
	DialogueManager.set_flag("audiencia_gran_matador", true)
	assert_true(_say(&"vicari_purgatorio", ["La llista de l'aigua", "Escriviu-ho"]))
	assert_true(_flag("vicari_domina_matador"))
	assert_false(_say(&"gran_matador", ["El Vicari us reparteix"]))


func test_the_tecnat_shot_has_one_target_and_a_price() -> void:
	DialogueManager.set_flag("peca_entregada_tecnat", true)
	assert_true(_say(&"granada_registradora", ["Com va el meu torn", "Sobre la clau", "A la rereguarda"]))
	assert_eq(_flag("orbital_objectiu"), "horda")
	assert_false(_say(&"granada_registradora", ["Com va el meu torn", "Sobre la clau"]), "N'hi ha un, de tret")
	var chronicle := func() -> String: return "\n".join(PackedStringArray(WarChronicles.extras(&"presa_cde", DialogueManager.flags)))
	assert_false("tres setmanes" in chronicle.call(), "Triar l'objectiu encara no costa res")
	DialogueManager.set_flag("orbital_tret_fet", true)
	assert_true("tres setmanes" in chronicle.call(), "El preu es paga quan es dispara")


func test_the_officer_wants_the_bridge_and_supplies_first() -> void:
	DialogueManager.set_flag("marxa_iniciada", true)
	DialogueManager.set_flag("marxa_costat_fet", true)
	assert_false(_say(&"presa_oficial", ["Estem a punt"]), "Sense pont ni subministrament no es comença")
	DialogueManager.set_flag("escaramussa_guanyada", true)
	assert_false(_say(&"presa_oficial", ["Estem a punt"]))
	GameState.force_add_item(ItemDB.by_id(&"kit_primers_auxilis"), 4)
	assert_true(_say(&"presa_oficial", ["Porto quatre kits"]))
	assert_false(GameState.has_item(&"kit_primers_auxilis", 1))
	assert_eq(QuestManager.get_status(&"marxa_ebre"), QuestManager.Status.COMPLETED)
	assert_true(_say(&"presa_oficial", ["Estem a punt", "Toca la sirena", "Som-hi"]))
	assert_true(_flag("batalla_presa_armada"))
	assert_eq(QuestManager.get_status(&"batalla_presa"), QuestManager.Status.ACTIVE)


func test_sabotage_is_done_by_hand_and_can_be_undone() -> void:
	DialogueManager.set_flag("marxa_costat_fet", true)
	assert_false(_say(&"presa_comportes", ["Col·locar-hi"]), "Sense pólvora no hi ha sabotatge")
	GameState.force_add_item(ItemDB.by_id(&"polvora"), 3)
	assert_true(_say(&"presa_comportes", ["Col·locar-hi", "Col·locar-la igualment"]))
	assert_true(_flag("comporta_sabotejada"))
	assert_true(_say(&"presa_comportes", ["Desfer"]))
	assert_false(bool(_flag("comporta_sabotejada")))


func _spawn_with_flags(script: GDScript) -> Node3D:
	var node: Node3D = script.new()
	Engine.get_main_loop().root.add_child(node)
	return node


func test_deeds_change_who_holds_the_place() -> void:
	for row: Array in [[DiqueSpawner, "gesta_puerto", "dique_control_net"], [MontjuicSpawner, "gesta_barcelona", "montjuic_control_net"]]:
		var node := _spawn_with_flags(row[0])
		assert_eq(node.find_children("*", "NPC", true, false).size(), 0, "Abans de l'encàrrec no hi ha ningú")
		DialogueManager.set_flag(row[1] + "_iniciada", true)
		for s in node.get_children():
			if s is WarSkirmish: s._try_start()
		assert_gt(node.find_children("*", "NPC", true, false).size(), 2)
		node.free()
		DialogueManager.set_flag(row[1] + "_feta", true)
		node = _spawn_with_flags(row[0])
		assert_eq(node.find_children("*", "NPC", true, false).size(), 2, "Amb la gesta hi ha guarnició confederada")
		node.free()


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
