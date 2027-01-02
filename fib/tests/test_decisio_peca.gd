@tool
extends McpTestSuite
## Fase 3 de les missions principals: el número 4.112 que mai no es va
## presentar, i les tres sortides de la clau orbital — al Tecnat, destruïda
## per la Salma, o lliurada a la Guàrdia pel Cambista (final ocult: la
## península crema i no es pot viatjar enlloc). Vegeu [[Missions principals]].

const DiqueSpawner := preload("res://scripts/puerto_dique_spawner.gd")


func suite_name() -> String:
	return "decisio_peca"


func setup() -> void:
	_restart()


func teardown() -> void:
	DialogueManager.end_dialogue()
	_restart()


func _restart() -> void:
	GameState.start_new_character("Prova Decisió", GameState.GENDER_MALE, {})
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


func _give_key() -> void:
	GameState.force_add_item(ItemDB.by_id(&"clau_orbital"), 1)


# --- El 4.112 que mai no va arribar ------------------------------------------

func test_the_missing_number_is_investigated_with_subh() -> void:
	assert_false(_say(&"granada_registradora", ["El 4.112 era l'Alcalde"]),
		"Mentre és viu, el número no és cap misteri")
	_restart()
	DialogueManager.set_flag(DialogueManager.MAYOR_AMBUSH_FLAG, true)
	assert_false(_say(&"granada_registradora", ["El 4.112 era l'Alcalde"]), "I tu encara no en saps res")
	DialogueManager.set_flag(DialogueManager.MAYOR_NEWS_FLAG, true)
	assert_true(_say(&"granada_registradora", ["El 4.112 era l'Alcalde"]))
	assert_true(_flag("granada_4112_conegut"))
	assert_eq(QuestManager.get_status(&"torn_granada"), QuestManager.Status.COMPLETED)
	assert_true(GameState.inventory.vaines >= 150, "La Subh paga la investigació")
	assert_false(_say(&"granada_registradora", ["El 4.112 era l'Alcalde"]),
		"El número només es pot investigar un cop")


# --- Sortida 1: al Tecnat ------------------------------------------------------

func test_delivering_the_key_to_the_tecnat() -> void:
	_give_key()
	var before: int = GameState.get_faction_relation(&"tecnat_al_andalus")
	assert_true(_say(&"granada_registradora", ["Tinc la peça que el Consell"]))
	assert_false(GameState.has_item(&"clau_orbital", 1), "La peça canvia de mans")
	assert_true(_flag("peca_entregada_tecnat"))
	assert_true(_flag("orbital_tecnat_actiu"), "El Consell activa els orbitals")
	assert_gt(GameState.get_faction_relation(&"tecnat_al_andalus"), before)
	assert_false(_say(&"granada_registradora", ["Tinc la peça que el Consell"]),
		"La mateixa peça no es pot entregar dues vegades")


# --- Sortida 3 (invisible): destruir-la ----------------------------------------

func test_destroying_the_key_with_salma() -> void:
	_give_key()
	GameState.stats.set_attribute(Attribute.ELECTRONICA, 60)
	assert_true(_say(&"ensanche_tecnico", ["[ Electrònica 40 ]", "Que quedi així"]))
	assert_false(GameState.has_item(&"clau_orbital", 1), "La peça queda feta trossos")
	assert_true(_flag("peca_destruida"))


func test_a_failed_destruction_keeps_the_key() -> void:
	_give_key()
	GameState.stats.set_attribute(Attribute.ELECTRONICA, 1)
	assert_true(_say(&"ensanche_tecnico", ["[ Electrònica 40 ]", "Tens raó"]))
	assert_true(GameState.has_item(&"clau_orbital", 1),
		"Si el control falla, la peça no es destrueix")
	assert_false(_flag("peca_destruida"))
	assert_true(_flag("salma_peca_provada"), "L'intent queda registrat: no es repeteix")
	assert_false(_say(&"ensanche_tecnico", ["[ Electrònica 40 ]"]))


# --- Sortida 2 (oculta): la Guàrdia pel Cambista --------------------------------

func test_the_cambista_opens_the_door_with_the_destroyed_inhibitor() -> void:
	_give_key()
	DialogueManager.set_flag("inhibidor_destruit", true)
	assert_true(_say(&"ensanche_cambista", ["Del GA 01502"]))
	assert_true(_flag("cambista_cita_guarda"))


func test_the_cambista_refuses_without_proof_or_black_market() -> void:
	_give_key()
	GameState.stats.set_attribute(Attribute.MERCAT_NEGRE, 1)
	assert_true(_say(&"ensanche_cambista", ["[ Mercat negre 30 ]", "Ja ho sé"]))
	assert_false(_flag("cambista_cita_guarda"), "Sense prova ni preu, no hi ha cita")
	assert_true(_flag("cambista_provat"))


func test_the_envoy_waits_at_the_dique_only_with_the_appointment() -> void:
	var spawner: Node3D = DiqueSpawner.new()
	spawner._ready()
	assert_eq(spawner.find_children("*", "NPC", false, false).size(), 0)
	DialogueManager.set_flag("cambista_cita_guarda", true)
	spawner._ready()
	var people := spawner.find_children("*", "NPC", false, false)
	assert_eq(people.size(), 1, "Amb la cita, l'oficial espera al moll")
	assert_eq(people[0].get("persistent_id"), &"guardia_enviat")
	spawner.free()


func test_handing_the_key_to_the_guardia_ends_the_world() -> void:
	_give_key()
	assert_true(_say(&"guardia_enviat", ["Aquí tens la clau", "Agafa-la", "Mirar el cel"]))
	assert_false(GameState.has_item(&"clau_orbital", 1))
	assert_true(_flag("peca_entregada_guarda"))
	assert_true(_flag("final_guarda_actiu"))
	assert_false(SuccessionRegistry.epilogue_title(&"final_guarda").is_empty(),
		"El final ocult ha de tenir el seu epíleg")
	assert_false(SaveGame.can_save(), "El final no es desa a sobre de la partida")
	# El món s'acaba: no es pot sortir de viatge de cap de les maneres.
	var journey: Journey = Journey.start(&"raso", &"granada", &"caravana")
	assert_false(bool(journey.result.get("ok", true)))
	var fast: Dictionary = GameState.try_fast_travel(&"ciudad_caos", &"raso")
	assert_false(bool(fast.get("ok", true)))
