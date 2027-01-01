@tool
extends McpTestSuite
## Donatius a les faccions: un per dia i amb un sostre (més amunt, amb fets).
## Els Barons no hi són: el seu compte puja per dipòsits fets un cop i per
## encàrrecs complerts (vegeu `test_side_content.gd`).

const DONORS := {
	&"caos_caridad": [&"jesuites", 5],
	&"asamblea_clara": [&"confederacio_ebre", 8],
}
const CAP := 50


func suite_name() -> String:
	return "donations"


func setup() -> void:
	GameState.start_new_character("Prova", &"ella")
	DialogueManager.flags.clear()


func teardown() -> void:
	DialogueManager.end_dialogue()
	GameState.start_new_character("Prova", &"ella")
	DialogueManager.flags.clear()


## Fa el donatiu de `npc_id`. Fals si avui (o ja mai més) no s'ofereix.
func _donate(npc_id: StringName) -> bool:
	DialogueManager.start_dialogue(npc_id)
	var choices := DialogueManager.get_available_choices()
	for i in choices.size():
		for effect in (choices[i] as Dictionary).get("effects", []):
			if (effect as Dictionary).has("daily"):
				DialogueManager.select_choice(i)
				DialogueManager.end_dialogue()
				return true
	DialogueManager.end_dialogue()
	return false


func test_one_donation_per_day() -> void:
	for npc_id in DONORS:
		var faction: StringName = DONORS[npc_id][0]
		GameState.set_faction_relation(faction, 0)
		GameState.inventory.vaines = 1000
		assert_true(_donate(npc_id), "%s ha d'acceptar un donatiu" % npc_id)
		assert_eq(GameState.get_faction_relation(faction), int(DONORS[npc_id][1]),
			"El primer donatiu ha de pujar la relació (%s)" % faction)
		assert_false(_donate(npc_id), "%s no n'accepta un altre el mateix dia" % npc_id)
		DayNight.advance_hours(24.0)
		assert_true(_donate(npc_id), "%s en torna a acceptar l'endemà" % npc_id)


func test_donations_stop_at_the_cap() -> void:
	for npc_id in DONORS:
		var faction: StringName = DONORS[npc_id][0]
		GameState.set_faction_relation(faction, 0)
		GameState.inventory.vaines = 5000
		var days := 0
		while days < 40 and _donate(npc_id):
			days += 1
			DayNight.advance_hours(24.0)
		assert_eq(GameState.get_faction_relation(faction), CAP,
			"Pagant només s'arriba a +%d amb %s" % [CAP, faction])
		GameState.change_faction_relation(faction, 20)
		assert_eq(GameState.get_faction_relation(faction), CAP + 20,
			"Els fets sí que poden pujar per sobre del sostre")
