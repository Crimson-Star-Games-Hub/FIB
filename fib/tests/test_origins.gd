@tool
extends McpTestSuite
## Tests del registre d'orígens de personatge i de les seves missions inicials.


func suite_name() -> String:
	return "origins"


func test_registry_has_four_origins_with_text() -> void:
	assert_eq(Origin.ALL.size(), 4, "Hi ha d'haver quatre orígens")
	for origin_id in Origin.ALL:
		assert_false(Origin.display_name(origin_id).is_empty(), "Cada origen ha de tenir nom")
		assert_false(Origin.description(origin_id).is_empty(), "Cada origen ha de tenir descripció")
	assert_eq(Origin.sanitize(&"inventat"), &"", "Un origen desconegut no és vàlid")


func test_starting_bonuses_by_origin() -> void:
	assert_eq(Origin.starting_vaines(Origin.MERCHANT), 69)
	assert_eq(Origin.starting_vaines(Origin.DIPLOMAT), 0)
	assert_eq(
		int(Origin.starting_relations(Origin.DIPLOMAT).get(Faction.CONFEDERACIO_EBRE, 0)),
		10
	)
	assert_eq(
		int(Origin.starting_relations(Origin.SLAVER).get(Faction.SEGONA_GRAN_HORDA, 0)),
		10
	)
	assert_eq(
		int(Origin.starting_relations(Origin.SCIENTIST).get(Faction.TECNAT_AL_ANDALUS, 0)),
		10
	)


func test_every_origin_has_a_loadable_quest_file() -> void:
	for origin_id in Origin.ALL:
		var path := Origin.quest_file(origin_id)
		assert_false(path.is_empty(), "Cada origen ha de tenir fitxer de missió")
		assert_true(FileAccess.file_exists(path), "Ha d'existir %s" % path)
		var text := FileAccess.get_file_as_string(path)
		var parsed: Variant = JSON.parse_string(text)
		assert_true(parsed is Dictionary, "El JSON de %s ha de ser vàlid" % path)
		assert_eq(String((parsed as Dictionary).get("id", "")), String(Origin.quest_id(origin_id)))
