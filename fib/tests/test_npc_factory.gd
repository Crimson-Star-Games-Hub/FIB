@tool
extends McpTestSuite
## Fitxes d'NPC: cada spawner ha de declarar dades vàlides i la fàbrica les ha
## d'aplicar sense compartir-les entre NPCs.

const Factory := preload("res://scripts/npc_factory.gd")
const ROSTER_BASE := "res://scripts/npc_roster_spawner.gd"


func suite_name() -> String:
	return "npc_factory"


func test_standing_npc_by_default() -> void:
	var npc := Factory.build({"id": "Prova", "display_name": "Prova",
		"position": Vector3(1, 2, 3), "yaw": 0.5})
	assert_eq(String(npc.name), "Prova")
	assert_eq(npc.position, Vector3(1, 2, 3))
	assert_true(absf(npc.rotation.y - 0.5) < 0.0001)
	assert_eq(npc.patrol_route, [Vector3(1, 2, 3)])
	assert_eq(npc.patrol_speed, 0.0)
	npc.free()


func test_sheet_values_are_copied() -> void:
	var sheet := {"patrol_route": [Vector3.ZERO, Vector3.ONE], "patrol_speed": 1.0,
		"groups": ["prova_grup"], "metas": {"prova": 7}, "home": &"remedios"}
	var npc := Factory.build(sheet)
	npc.patrol_route.clear()
	assert_eq((sheet["patrol_route"] as Array).size(), 2, "La fitxa no s'ha de modificar")
	assert_true(npc.is_in_group("prova_grup"))
	assert_eq(int(npc.get_meta("prova")), 7)
	assert_eq(npc.home_position, HouseRegistry.home_door(&"remedios"))
	npc.free()


func test_new_role_only_needs_a_profile() -> void:
	assert_false(NPC.MODELS.has("infermera"), "El cas de prova ha de ser fora de MODELS")
	assert_eq(NPC.model_path_for(&"infermera"), NPC.FEMALE_MODEL)
	for role in CharacterStyleLibrary.ROLE_PROFILES:
		var female := CharacterStyleLibrary.normalize_gender(
			String(CharacterStyleLibrary.ROLE_PROFILES[role]["gender"])) == CharacterStyleLibrary.GENDER_FEMALE
		assert_eq(NPC.model_path_for(StringName(role)) == NPC.FEMALE_MODEL, female,
			"El cos de '%s' ha de correspondre al seu perfil" % role)


## Recorre tots els spawners de `scripts/`: un lloc nou queda cobert sol.
func test_every_roster_is_valid() -> void:
	var probe := NPC.new()
	var ids := {}
	var rosters := 0
	for file in DirAccess.get_files_at("res://scripts/"):
		if not file.ends_with("_spawner.gd") or ROSTER_BASE.ends_with(file):
			continue
		var script := load("res://scripts/" + file) as GDScript
		if script.get_base_script() == null or script.get_base_script().resource_path != ROSTER_BASE:
			continue
		rosters += 1
		var spawner: Node = script.new()
		var sheets: Array = spawner.call("full_roster")
		assert_gt(sheets.size(), 0, "%s no té cap fitxa" % file)
		for sheet in sheets:
			_check_sheet(file, sheet, probe, ids)
		spawner.free()
	assert_gt(rosters, 9, "Hi ha d'haver els spawners per fitxes")
	probe.free()


## La Rosa d'El Arrabal sortia calba i amb roba d'home perquè comparteix diàleg amb un veí.
func test_looks_come_from_the_model_not_from_the_dialogue() -> void:
	var woman: NPC = Factory.build({"display_name": "Prova", "model_id": &"arrabal_vecina",
		"dialogue_id": &"arrabal_vecino", "position": Vector3.ZERO})
	track(woman)
	(Engine.get_main_loop() as SceneTree).root.add_child(woman)
	assert_eq(woman.top_item, CharacterStyleLibrary.ROLE_PROFILES["arrabal_vecina"]["top"])
	assert_eq(woman.bottom_item, CharacterStyleLibrary.ROLE_PROFILES["arrabal_vecina"]["bottom"])


func _check_sheet(file: String, sheet: Dictionary, probe: NPC, ids: Dictionary) -> void:
	var who := "%s: %s" % [file, sheet.get("display_name", "sense nom")]
	for key in ["display_name", "position"]:
		assert_true(sheet.has(key), "%s ha de tenir '%s'" % [who, key])
	for key in sheet:
		assert_true(Factory.SPECIAL_KEYS.has(String(key)) or String(key) in probe,
			"%s: la propietat '%s' no existeix" % [who, key])
	var dialogue := String(sheet.get("dialogue_id", ""))
	if not dialogue.is_empty():
		assert_true(FileAccess.file_exists("res://dialogues/%s.json" % dialogue),
			"%s: falta el diàleg '%s'" % [who, dialogue])
	var role := String(sheet.get("model_id", dialogue))
	assert_true(NPC.MODELS.has(role) or CharacterStyleLibrary.has_role_profile(role),
		"%s: el rol '%s' no té aspecte" % [who, role])
	if (sheet.get("patrol_route", []) as Array).size() > 1:
		assert_gt(float(sheet.get("patrol_speed", 0.0)), 0.0, "%s té ruta però no velocitat" % who)
	var id := String(sheet.get("persistent_id", ""))
	if not id.is_empty():
		assert_false(ids.has(id), "%s: l'id persistent '%s' està repetit" % [who, id])
		ids[id] = true
