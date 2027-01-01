@tool
extends McpTestSuite
## Granada amb gent: quan hi arriba l'Alcalde, com se'l pot fer rebre, els pinyols de la Manuela, la seva
## camioneta i en Curro, que acaba a El Arrabal si se'l convenç.

const Registry := preload("res://scripts/locations/location_registry.gd")
const Spawner := preload("res://scripts/granada_spawner.gd")
const Arrabal := preload("res://scripts/caos_arrabal_spawner.gd")

const DIALOGUES := ["granada_alcalde", "granada_angustias", "granada_registradora", "granada_jardiner",
	"granada_manuela", "granada_guarda", "granada_vecina", "granada_vecino", "granada_curro"]
const BENCH_SPACING := 1.0


func suite_name() -> String:
	return "granada_gent"


func setup() -> void:
	_restart()


func teardown() -> void:
	DialogueManager.end_dialogue()
	_restart()


func _restart() -> void:
	GameState.start_new_character("Prova Granada", GameState.GENDER_MALE, {})
	GameState.first_mission = false
	DialogueManager.flags.clear()
	QuestManager.load_quests()


func _sheets(script: GDScript = Spawner) -> Dictionary:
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


func _give(id: StringName, count: int) -> void:
	GameState.force_add_item(ItemDB.by_id(id), count)


# --- L'Alcalde -----------------------------------------------------------------------

func test_the_mayor_arrives_some_hours_after_leaving() -> void:
	assert_false(_sheets().has("Alcalde"), "Mentre mana a El Raso no pot ser a Granada")
	var now := DayNight.total_hours()
	DialogueManager.set_flag("alcalde_marxat", true)
	DialogueManager.set_flag(DialogueManager.MAYOR_DEPARTURE_DEADLINE_FLAG, now)
	assert_false(_sheets().has("Alcalde"), "Acaba de marxar: encara és de camí")
	DialogueManager.set_flag(DialogueManager.MAYOR_DEPARTURE_DEADLINE_FLAG, now - Spawner.MAYOR_TRAVEL_HOURS - 1.0)
	assert_true(_sheets().has("Alcalde"))
	assert_true(_flag(Spawner.HERE_FLAG), "Els veïns han de saber que ja hi és")
	DialogueManager.set_flag("alcalde_mort", true)
	assert_false(_sheets().has("Alcalde"), "Mort a El Raso, no pot aparèixer a Granada")


func test_his_death_in_granada_is_not_the_one_from_el_raso() -> void:
	DialogueManager.set_flag(Spawner.FORCED_FLAG, true)
	var sheet: Dictionary = _sheets()["Alcalde"]
	assert_eq(sheet["death_flag"], Spawner.MAYOR_DEATH_FLAG)
	assert_ne(String(sheet["death_flag"]), "alcalde_mort", "La Successió s'obriria de nou")


func test_an_old_lady_swaps_her_number_for_a_battery() -> void:
	DialogueManager.set_flag(Spawner.FORCED_FLAG, true)
	assert_false(_say(&"granada_angustias", ["M'han dit que tens"]), "Sense encàrrec no es parla del número")
	assert_true(_say(&"granada_alcalde", ["Et puc ajudar", "Parlaré"]))
	assert_eq(QuestManager.get_status(&"torn_granada"), QuestManager.Status.ACTIVE)
	assert_false(_say(&"granada_angustias", ["M'han dit que tens", "Té, una bateria"]), "Cal tenir la bateria")
	_give(&"bateria", 1)
	assert_true(_say(&"granada_angustias", ["M'han dit que tens", "Té, una bateria"]))
	assert_false(GameState.has_item(&"bateria", 1))
	var before: int = GameState.inventory.vaines
	assert_true(_say(&"granada_alcalde", ["Ja et rebran"]))
	assert_eq(GameState.inventory.vaines - before, 210, "150 de l'encàrrec i 60 per no dir qui és")
	assert_false(_say(&"granada_alcalde", ["Ja et rebran"]), "No es pot cobrar dos cops")


func test_telling_who_he_is_works_but_pays_less() -> void:
	DialogueManager.set_flag(Spawner.FORCED_FLAG, true)
	_say(&"granada_alcalde", ["Et puc ajudar", "Parlaré"])
	GameState.stats.set_attribute(Attribute.AUTORITAT, 40)
	assert_true(_say(&"granada_registradora", ["[ Autoritat 20 ]"]))
	assert_eq(_flag("granada_torn_via"), "autoritat")
	var before: int = GameState.inventory.vaines
	assert_true(_say(&"granada_alcalde", ["Ja et rebran"]))
	assert_eq(GameState.inventory.vaines - before, 150)


func test_a_failed_check_cannot_be_retried() -> void:
	_say(&"granada_alcalde", ["Et puc ajudar", "Parlaré"])
	for row: Array in [["[ Electrònica 18 ]", "electronica"], ["[ Autoritat 20 ]", "autoritat"]]:
		GameState.stats.set_attribute(StringName(row[1]), 1)
		assert_true(_say(&"granada_registradora", [row[0]]), row[0])
		assert_false(_flag("granada_torn_fet"), "%s: fallar no pot resoldre l'encàrrec" % row[0])
		GameState.stats.set_attribute(StringName(row[1]), 60)
		assert_false(_say(&"granada_registradora", [row[0]]), "%s: no es pot tornar a provar" % row[0])


func test_there_is_a_way_even_without_the_old_lady() -> void:
	_say(&"granada_alcalde", ["Et puc ajudar", "Parlaré"])
	assert_false(_say(&"granada_registradora", ["El 38 no vindrà"]))
	DialogueManager.set_flag("granada_angustias_mort", true)
	assert_true(_say(&"granada_registradora", ["El 38 no vindrà"]))
	assert_true(_say(&"granada_alcalde", ["Ja et rebran"]))


func test_on_the_next_visit_he_has_been_received() -> void:
	DialogueManager.set_flag(Spawner.FORCED_FLAG, true)
	assert_true((_sheets()["Alcalde"] as Dictionary).has("schedule"), "Fa cua assegut")
	DialogueManager.set_flag(Spawner.PAID_FLAG, true)
	assert_eq((_sheets()["Alcalde"] as Dictionary)["position"], Spawner.MAYOR_DOOR)
	assert_true(_say(&"granada_alcalde", ["Quin?", "I què els has dit?"]))


# --- La Manuela i la camioneta ---------------------------------------------------------

func test_one_ration_a_day() -> void:
	assert_true(_say(&"granada_manuela", ["Doncs dóna-me-la"]))
	assert_true(GameState.has_item(&"racio", 1))
	assert_false(_say(&"granada_manuela", ["Doncs dóna-me-la"]), "Una per dia")
	DayNight.skip_hours(24.0)
	assert_true(_say(&"granada_manuela", ["Doncs dóna-me-la"]))


func test_the_seeds_can_go_to_either_garden() -> void:
	for row: Array in [[&"paco", "Tens lloc per a uns tarongers?", "paco"], [&"arrabal_curandera", "Porto pinyols", "tomasa"]]:
		_restart()
		assert_false(_say(row[0], [row[1]]), "Sense pinyols no se'n parla")
		assert_true(_say(&"granada_manuela", ["De qui és la camioneta", "I on és ara?", "I els pinyols?", "Dóna-me'ls"]))
		assert_true(GameState.has_item(&"corretja_motor", 1), "La corretja la tenia ella")
		assert_true(_say(row[0], [row[1], "Són teus"]), str(row[0]))
		assert_eq(_flag("llavors_desti"), row[2])
		assert_true(QuestManager.has_pending_reward(&"llavors_taronger"))
		var before: int = GameState.inventory.vaines
		DialogueManager.start_dialogue(&"granada_manuela", "")
		DialogueManager.end_dialogue()
		assert_true(_say(&"granada_manuela", ["Els pinyols ja són", "A"]), "Ha de poder dir on són")
		assert_eq(GameState.inventory.vaines - before, 90)


func test_the_seeds_never_get_stuck() -> void:
	_say(&"granada_manuela", ["De qui és la camioneta", "I on és ara?", "I els pinyols?", "Dóna-me'ls"])
	assert_false(_say(&"granada_manuela", ["No ha quedat ningú"]))
	DialogueManager.set_flag("paco_mort", true)
	DialogueManager.set_flag("arrabal_latomasa_mort", true)
	assert_true(_say(&"granada_manuela", ["No ha quedat ningú"]))
	assert_true(_say(&"granada_manuela", ["Els pinyols ja són", "Pel camí"]))


func test_keeping_the_truck_has_a_price() -> void:
	DialogueManager.set_flag("camioneta_engegada", true)
	assert_true(_say(&"granada_manuela", ["La camioneta era", "Ara és meva"]))
	assert_false(_say(&"granada_manuela", ["Doncs dóna-me-la"]), "Ja no hi ha ració")
	assert_false(_say(&"granada_manuela", ["Abans parlaves"]), "Ni encàrrec")


# --- En Curro i els veïns ---------------------------------------------------------------

func test_curro_moves_to_el_arrabal_or_stays() -> void:
	assert_true(_sheets().has("Curro"))
	assert_false(_sheets(Arrabal).has("Curro"))
	assert_true(_say(&"granada_curro", ["Què en vols saber?", "Ningú. I tampoc"]))
	assert_false(_sheets().has("Curro"))
	assert_true(_sheets(Arrabal).has("Curro"))
	assert_eq(_sheets(Arrabal)["Curro"]["persistent_id"], &"granada_curro", "És la mateixa persona")
	_restart()
	assert_true(_say(&"granada_curro", ["Què en vols saber?", "Ningú. Queda't"]))
	assert_true(_sheets().has("Curro"))
	assert_false(_say(&"granada_curro", ["Què en vols saber?"]), "Ja ho ha decidit")


func test_people_only_talk_about_the_mayor_when_it_makes_sense() -> void:
	for id: StringName in [&"granada_vecina", &"granada_vecino", &"granada_manuela", &"granada_guarda"]:
		assert_false(_say(id, ["Busco un home"]), "%s: encara no ha marxat" % id)
	DialogueManager.set_flag("alcalde_marxat", true)
	for id: StringName in [&"granada_vecina", &"granada_vecino", &"granada_manuela", &"granada_guarda"]:
		assert_true(_say(id, ["Busco un home", "Una altra cosa"]), String(id))


func test_every_answer_leads_somewhere() -> void:
	for id: String in DIALOGUES:
		var dialogue: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dialogues/%s.json" % id))
		var nodes: Dictionary = dialogue["nodes"]
		var seen := {String(dialogue["start_node"]): true}
		for row: Dictionary in dialogue.get("condition_start", []):
			seen[row["node"]] = true
		for name: String in nodes:
			for choice: Dictionary in nodes[name]["choices"]:
				for key: String in ["next", "next_fail"]:
					if choice.get(key) != null:
						seen[choice[key]] = true
						assert_true(nodes.has(choice[key]), "%s/%s: no existeix «%s»" % [id, name, choice[key]])
		assert_eq(seen.size(), nodes.size(), "%s té nodes on no s'arriba" % id)


func test_the_city_brings_its_people_and_chatter() -> void:
	assert_eq(Registry.by_id("granada").people, "res://scripts/granada_spawner.gd")
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dialogues/converses_npc.json"))
	var speakers := {}
	for sheet: Dictionary in _sheets().values():
		speakers[String(sheet["dialogue_id"])] = true
	speakers["granada_alcalde"] = true
	var count := 0
	for row: Dictionary in data["conversations"]:
		if row.get("place") == "granada":
			count += 1
			for side: String in ["a", "b"]:
				assert_true(speakers.has(row[side]), "%s: «%s» no viu a Granada" % [row["id"], row[side]])
	assert_gt(count, 4)


func test_ghouls_have_their_own_skin_and_the_rest_do_not() -> void:
	for role: String in ["granada_registradora", "granada_jardiner", "granada_guarda", "alcalde"]:
		var profile := CharacterVariety.enrich(CharacterStyleLibrary.profile_for(role), role, 7)
		var options := CharacterVariety.setup_options(profile)
		assert_eq(float(options["ghoul"]) > 0.0, role in ["granada_registradora", "granada_jardiner"], role)
