@tool
extends McpTestSuite
## Cap personatge no parla d'un fet que no ha passat o que ja s'ha acabat.

const VILLAGERS := [&"raso_vei", &"raso_jove", &"raso_saunquejador", &"raso_treballador",
	&"raso_pescador"]


func suite_name() -> String:
	return "dialogue_facts"


func setup() -> void:
	GameState.start_new_character("Prova", &"ella")
	DialogueManager.flags.clear()


func teardown() -> void:
	DialogueManager.end_dialogue()
	setup()


## Obre un diàleg i en retorna el text sencer del node inicial.
func _opening(id: StringName) -> String:
	DialogueManager.end_dialogue()
	assert_true(DialogueManager.start_dialogue(id, ""), "S'ha de poder parlar amb %s" % id)
	return "\n".join(DialogueManager._paragraphs)


func _labels() -> Array:
	while DialogueManager.get_available_choices().size() == 1 \
			and String(DialogueManager.get_available_choices()[0].get("label", "")).begins_with("Continuar"):
		DialogueManager.select_choice(0)
	return DialogueManager.get_available_choices().map(
		func(choice: Dictionary) -> String: return String(choice["label"]))


func test_killing_the_mayor_is_not_leaving() -> void:
	DialogueManager.set_flag("alcalde_marxat", true)
	for id in VILLAGERS + [&"sargento", &"guarda_ajuntament", &"carlos", &"capella",
			&"doctor_garcia", &"vandal_lider", &"vandal_guarda"]:
		DialogueManager.set_flag("alcalde_mort", false)
		var left := _opening(id)
		DialogueManager.set_flag("alcalde_mort", true)
		var dead := _opening(id)
		assert_true(left != dead, "%s ha de distingir mort de marxat" % id)
		for lie in ["marxat", "marxar", "se n'ha anat", "ha volgut deixar-nos"]:
			assert_false(dead.contains(lie), "%s diu «%s» d'un mort" % [id, lie])
		assert_false(_labels().has("Què en saps, de la marxa?"), "%s: no hi ha cap marxa" % id)


func test_the_road_guard_does_not_know_the_future() -> void:
	DialogueManager.start_dialogue(&"caos_control", "")
	DialogueManager.select_choice(0)
	assert_false("\n".join(DialogueManager._paragraphs).contains("va marxar"),
		"El primer dia l'Alcalde encara hi és")


func test_nobody_wonders_who_will_rule_once_it_is_decided() -> void:
	for flag in ["alcalde_marxat", "successio_resolta", "successio_carlos_sargento"]:
		DialogueManager.set_flag(flag, true)
	DialogueManager.set_flag("successio_candidat", "carlos")
	for id in VILLAGERS + [&"sargento", &"guarda_ajuntament"]:
		var text := _opening(id)
		assert_false(text.contains("no sé què serà") or text.contains("qui ens manarà")
			or text.contains("parar-li el coll"), "%s parla d'una cosa ja decidida" % id)
		assert_false(_labels().has("Qui hauria de manar ara?"), "%s: ja està decidit" % id)


func test_candidates_keep_their_usual_talk() -> void:
	DialogueManager.set_flag("alcalde_marxat", true)
	for candidate in ["", "carlos", "garcia", "andres"]:
		DialogueManager.set_flag("successio_candidat", candidate)
		_opening(&"doctor_garcia")
		assert_contains(_labels(), "Volia parlar d'una altra cosa.", "Doctor (%s)" % candidate)
		_opening(&"capella")
		assert_contains(_labels(), "Volia parlar d'una altra cosa.", "Rector (%s)" % candidate)
		_opening(&"carlos")
		assert_contains(_labels(), "Qui ets, de veritat?", "Carlos (%s)" % candidate)


func test_the_voice_only_plays_what_is_written() -> void:
	DialogueManager.set_flag("alcalde_marxat", true)
	_opening(&"carlos")
	assert_true(bool(DialogueManager.get_current_node()["npc_voice"]), "Text original: amb veu")
	DialogueManager.set_flag("alcalde_mort", true)
	_opening(&"carlos")
	assert_false(bool(DialogueManager.get_current_node()["npc_voice"]), "Text canviat: sense veu")


func test_panic_lines_match_the_player() -> void:
	for gender in [GameState.GENDER_FEMALE, GameState.GENDER_MALE]:
		GameState.character_gender = gender
		for i in 60:
			var line: String = NpcPanic._pick_line()
			var wrong := "Aquest home" if gender == GameState.GENDER_FEMALE else "Aquesta dona"
			assert_false(line.contains(wrong), "«%s» no quadra amb qui jugues" % line)
