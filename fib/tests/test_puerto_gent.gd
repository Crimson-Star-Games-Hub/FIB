@tool
extends McpTestSuite
## Puerto Hundido amb gent: qui treballa d'amagat per a la Segona Gran Horda, com es descobreix i què se'n pot fer.

const Cabanyal := preload("res://scripts/puerto_hundido_spawner.gd")
const Cauce := preload("res://scripts/puerto_cauce_spawner.gd")
const PEOPLE := ["puerto_salaonera", "puerto_canyisser", "puerto_barquera", "puerto_paradista"]
const KNOWN := "puerto_agents_sabuts"
const SILENT := "puerto_agents_callat"


func suite_name() -> String:
	return "puerto_gent"


func setup() -> void:
	_restart()


func teardown() -> void:
	DialogueManager.end_dialogue()
	_restart()


func _restart() -> void:
	GameState.start_new_character("Prova Puerto", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	DialogueManager.flags.clear()
	QuestManager.load_quests()


func _sheets(script: GDScript = Cabanyal) -> Dictionary:
	var spawner: Node = script.new()
	var out := {}
	for sheet: Dictionary in spawner.call("full_roster"):
		out[sheet["id"]] = sheet
	spawner.free()
	return out


func _labels() -> Array:
	return DialogueManager.get_available_choices().map(func(c: Dictionary) -> String: return String(c["label"]))


## Tria, per ordre, les respostes que comencen així. Fals si alguna no hi és.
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


func _flag(flag: String) -> Variant:
	return DialogueManager.get_flag(flag, false)


func _learn() -> void:
	assert_true(_say(&"puerto_canyisser", ["I aquesta corda"]))
	assert_true(_say(&"puerto_salaonera", ["En Vicent fa nusos"]))


func test_everyone_has_a_face_and_a_dialogue() -> void:
	for id: String in PEOPLE:
		assert_true(FileAccess.file_exists("res://dialogues/%s.json" % id), id)
		assert_true(CharacterStyleLibrary.ROLE_PROFILES.has(id), "%s no té aspecte propi" % id)


func test_the_horde_leaves_no_sign_in_town() -> void:
	for id: String in ["puerto_hundido", "puerto_hundido_cauce", "puerto_hundido_dique", "puerto_hundido_llotja"]:
		var table := (load("res://scripts/ciutats/maqueta_%s.gd" % id) as Script).get_script_constant_map()
		for key: String in ["PECES", "TIRES", "RODES", "FILERES"]:
			for row: Array in table.get(key, []):
				assert_false(str(row[0]).begins_with("HOR_"), "%s: %s delata la Horda" % [id, row[0]])
	for script: GDScript in [Cabanyal, Cauce]:
		var people := _sheets(script)
		for who: String in people:
			assert_eq(StringName(people[who]["faction"]), &"", "%s no pot dur la facció a la cara" % who)


func test_nothing_is_accused_without_a_clue() -> void:
	assert_false(_say(&"puerto_salaonera", ["En Vicent fa nusos"]))
	assert_false(_say(&"puerto_salaonera", ["Compres molta sal"]))
	assert_true(_say(&"puerto_barquera", ["On puc menjar"]))
	assert_true(_say(&"puerto_salaonera", ["Compres molta sal"]))
	assert_false(_flag(KNOWN), "La sal tota sola no prova res")
	_learn()
	assert_true(_flag(KNOWN))


func test_silence_is_paid_once_and_closes_the_report() -> void:
	_learn()
	var before: int = GameState.inventory.vaines
	assert_true(_say(&"puerto_salaonera", ["Allò de les barcasses", "Jo no he sentit res"]))
	assert_eq(GameState.inventory.vaines - before, 30)
	assert_true(_flag(SILENT))
	assert_false(_say(&"puerto_salaonera", ["Allò de les barcasses"]), "No es torna a cobrar")
	assert_false(_say(&"asamblea_clara", ["A Puerto Hundido hi ha qui compta"]), "Qui ha cobrat, calla")
	assert_true(_sheets().has("Amparo"))


func test_reporting_them_removes_both() -> void:
	assert_false(_say(&"asamblea_clara", ["A Puerto Hundido hi ha qui compta"]), "Encara no sap res")
	_learn()
	var before := int(GameState.get_faction_relation(Faction.CONFEDERACIO_EBRE))
	assert_true(_sheets().has("Amparo") and _sheets(Cauce).has("Vicent"))
	assert_true(_say(&"asamblea_clara", ["A Puerto Hundido hi ha qui compta"]))
	assert_eq(int(GameState.get_faction_relation(Faction.CONFEDERACIO_EBRE)) - before, 10)
	assert_false(_sheets().has("Amparo"))
	assert_false(_sheets(Cauce).has("Vicent"))
	assert_true(_sheets().has("Remei") and _sheets().has("Ximo"), "La resta del barri hi continua")
	assert_false(_say(&"asamblea_clara", ["A Puerto Hundido hi ha qui compta"]), "Només s'explica un cop")
