@tool
extends McpTestSuite
## Dron de vigilància ambiental d'El Raso: intervals aleatoris, trajectòria pel
## cel, so propi i aturada definitiva quan l'Inhibidor de Drons està actiu.

const DRONE_SCRIPT := "res://scripts/drone_flyby.gd"
const RASO_SCENE := "res://scenes/raso.tscn"
const AUDIO_PATH := "res://assets/Sounds/drone_passing_by.mp3"
const TOPIC_PATH := "res://dialogues/topics/drons_sorolls.json"
const ALCALDE_DIALOGUE := "res://dialogues/alcalde.json"


func suite_name() -> String:
	return "drone_flyby"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _parse_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(_read_text(path))
	return parsed as Dictionary if parsed is Dictionary else {}


func _dialogue_manager() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("DialogueManager")


## Estat base per provar la pregunta: el jugador ha vist un dron i l'Alcalde ja
## li ha revelat el tema, però l'Inhibidor encara no està actiu.
func _topic_flags(overrides: Dictionary = {}) -> Dictionary:
	var flags := {
		"ha_vist_dron": true,
		"parlar_amb_alcalde": true,
		"tt_inhib_dialeg": false,
		"alcalde_drons_avisat": false,
	}
	for key in overrides.keys():
		flags[key] = overrides[key]
	return flags


func _make_dialogue_manager(flags: Dictionary) -> DialogueManager:
	var dm: DialogueManager = load("res://scripts/dialogue_manager.gd").new()
	dm.flags = flags.duplicate(true)
	track(dm)
	return dm


func _advance_to_choices(dm: DialogueManager) -> void:
	var guard := 0
	while dm.has_pending_paragraphs() and guard < 20:
		dm.advance()
		guard += 1


func _find_choice_index(dm: DialogueManager, label: String) -> int:
	_advance_to_choices(dm)
	var choices := dm.get_available_choices()
	for i in range(choices.size()):
		var choice: Variant = choices[i]
		if choice is Dictionary and String((choice as Dictionary).get("label", "")) == label:
			return i
	return -1


func test_script_and_scene_are_wired() -> void:
	assert_true(ResourceLoader.exists(DRONE_SCRIPT), "drone_flyby.gd ha d'existir")
	var scene := _read_text(RASO_SCENE)
	assert_contains(scene, "res://scripts/drone_flyby.gd",
		"El Raso ha de tenir el director de drons")
	assert_contains(scene, "[node name=\"DroneFlyby\"", "Falta el node DroneFlyby a l'escena")
	assert_contains(_read_text(DRONE_SCRIPT), "tt_inhib_dialeg",
		"El dron ha de consultar el flag de l'Inhibidor")


func test_audio_excerpt_fits_inside_clip() -> void:
	var stream = load(AUDIO_PATH)
	assert_true(stream is AudioStreamMP3, "El so del dron ha de carregar com a MP3")
	if not stream is AudioStreamMP3:
		return
	assert_true(stream.get_length() >= 14.0, "El clip del dron hauria de durar més de 14 s")
	var script = load(DRONE_SCRIPT)
	var constants: Dictionary = script.get_script_constant_map()
	var start := float(constants.get("AUDIO_START", 0.0))
	var length := float(constants.get("AUDIO_LENGTH", 0.0))
	assert_true(start >= 0.0, "L'inici del tall no pot ser negatiu")
	assert_true(length > 5.0, "El passi ha de durar uns quants segons")
	assert_true(start + length <= stream.get_length() + 0.01,
		"El tall del so ha de cap dins del clip")


func test_intervals_are_random_and_bounded() -> void:
	var script = load(DRONE_SCRIPT)
	var constants: Dictionary = script.get_script_constant_map()
	var interval_min := float(constants.get("INTERVAL_MIN", 0.0))
	var interval_max := float(constants.get("INTERVAL_MAX", 0.0))
	var first_min := float(constants.get("FIRST_DELAY_MIN", 0.0))
	var first_max := float(constants.get("FIRST_DELAY_MAX", 0.0))
	assert_true(interval_min > 0.0 and interval_max > interval_min,
		"Els intervals entre drons han de ser positius i ordenats")
	assert_true(first_min > 0.0 and first_max >= first_min,
		"L'espera del primer dron ha de ser raonable")

	var rng := RandomNumberGenerator.new()
	rng.seed = 20261114
	var seen_small := false
	var seen_large := false
	for i in range(80):
		var wait := float(script.pick_interval(rng))
		assert_true(wait >= interval_min - 0.01 and wait <= interval_max + 0.01,
			"L'interval ha de quedar dins del rang")
		var first := float(script.pick_first_delay(rng))
		assert_true(first >= first_min - 0.01 and first <= first_max + 0.01,
			"L'espera inicial ha de quedar dins del rang")
		seen_small = seen_small or wait < (interval_min + interval_max) * 0.5
		seen_large = seen_large or wait > (interval_min + interval_max) * 0.5
	assert_true(seen_small and seen_large, "Els intervals han de variar de debò")


func test_flight_path_crosses_the_sky_over_the_player() -> void:
	var script = load(DRONE_SCRIPT)
	var constants: Dictionary = script.get_script_constant_map()
	var alt_min := float(constants.get("ALTITUDE_MIN", 0.0))
	var alt_max := float(constants.get("ALTITUDE_MAX", 0.0))
	var half := float(constants.get("CROSS_HALF_LENGTH", 0.0))
	var lateral_max := float(constants.get("LATERAL_OFFSET_MAX", 0.0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var origin := Vector3(12.0, 0.2, -40.0)
	for i in range(30):
		var plan: Dictionary = script.flight_path(origin, rng)
		var from: Vector3 = plan.get("from", Vector3.ZERO)
		var to: Vector3 = plan.get("to", Vector3.ZERO)
		var distance := float(plan.get("distance", 0.0))
		assert_true(from.y >= alt_min - 0.01 and from.y <= alt_max + 0.01,
			"El dron ha de volar prou alt")
		assert_true(absf(from.y - to.y) < 0.01, "El vol ha de ser horitzontal")
		assert_true(absf(distance - half * 2.0) < 0.01,
			"El recorregut ha de creuar tot el cel")
		var middle := (from + to) * 0.5
		var lateral := Vector2(middle.x - origin.x, middle.z - origin.z).length()
		assert_true(lateral <= lateral_max + 0.01,
			"El pas ha de quedar a prop del jugador, però desplaçat")


func test_inhibitor_flag_stops_the_flyby() -> void:
	var dm := _dialogue_manager()
	if dm == null:
		skip("No hi ha l'autoload DialogueManager")
		return
	var script = load(DRONE_SCRIPT)
	var flag := String(script.get_script_constant_map().get("INHIBITOR_FLAG", ""))
	assert_eq(flag, "tt_inhib_dialeg", "El dron ha de llegir el flag de l'Inhibidor")

	var previous = dm.get_flag(flag, false)
	dm.set_flag(flag, false)
	assert_false(bool(script.inhibitor_active(dm)),
		"Amb l'Inhibidor apagat hi ha d'haver drons")

	var director = script.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(director)
	assert_true(director.is_processing(), "Sense Inhibidor el director ha de programar vols")
	dm.set_flag(flag, true)
	assert_false(director.is_processing(),
		"En activar l'Inhibidor s'han d'aturar els vols")
	assert_true(bool(script.inhibitor_active(dm)),
		"El flag actiu ha de desactivar els drons")
	director.queue_free()

	dm.set_flag(flag, previous)


func test_drone_topic_file_and_categories() -> void:
	var topic := _parse_json(TOPIC_PATH)
	assert_false(topic.is_empty(), "drons_sorolls.json ha de ser JSON vàlid")
	assert_true(String(topic.get("question", "")).contains("cosa que volava"),
		"La pregunta no ha de dir «dron» directament")
	var categories: Dictionary = topic.get("categories", {})
	for category in ["ignorant", "ha_sentit", "evasiu"]:
		assert_true(categories.has(category), "Falta la categoria " + category)
	var requires: Array = topic.get("requires", [])
	assert_true(not requires.is_empty(), "Cal declarar quan apareix la pregunta")
	var text := _read_text(TOPIC_PATH)
	assert_contains(text, "ha_vist_dron", "La pregunta ha d'exigir haver vist un dron")
	assert_contains(text, "parlar_amb_alcalde", "L'Alcalde ha d'haver revelat el tema")
	assert_contains(text, "tt_inhib_dialeg", "Amb l'Inhibidor actiu no s'ha de poder preguntar")


func test_topic_is_injected_and_sets_the_mayor_pending_flag() -> void:
	var topic := _parse_json(TOPIC_PATH)
	var question := String(topic.get("question", ""))
	var dm := _make_dialogue_manager(_topic_flags())
	assert_true(dm.start_dialogue(&"raso_vei", "Veïnat de El Raso"),
		"El diàleg del veí ha de carregar")
	var index := _find_choice_index(dm, question)
	assert_true(index >= 0, "El veí ha d'oferir la pregunta sobre sorolls estranys")
	if index < 0:
		return
	dm.select_choice(index)
	assert_eq(dm.current_node_id, "__drons_sorolls_resposta",
		"La pregunta ha de portar a la resposta compartida")
	assert_contains(String(dm.get_current_node().get("text", "")), "La Pilar diu",
		"El veí ha de tenir la seva línia pròpia de la categoria ha_sentit")
	assert_true(bool(dm.flags.get("alcalde_drons_pendent", false)),
		"Preguntar-ho ha de fer que l'Alcalde ho sàpiga")
	assert_true(bool(dm.flags.get("drons_preguntat_raso_vei", false)),
		"Cal recordar que ja s'ha preguntat a aquest NPC")
	_advance_to_choices(dm)
	dm.select_choice(0)
	assert_eq(dm.current_node_id, "greeting",
		"La resposta ha de tornar a la conversa normal del veí")


func test_topic_hides_until_seen_told_or_after_warning() -> void:
	var topic := _parse_json(TOPIC_PATH)
	var question := String(topic.get("question", ""))
	var cases := [
		{"ha_vist_dron": false},
		{"parlar_amb_alcalde": false},
		{"tt_inhib_dialeg": true},
		{"alcalde_drons_avisat": true},
		{"drons_preguntat_raso_vei": true},
	]
	for overrides in cases:
		var dm := _make_dialogue_manager(_topic_flags(overrides))
		assert_true(dm.start_dialogue(&"raso_vei", "Veïnat de El Raso"),
			"El diàleg ha de carregar")
		assert_true(_find_choice_index(dm, question) < 0,
			"La pregunta no pot aparèixer amb " + str(overrides))


func test_evasive_npcs_change_the_subject_and_end() -> void:
	var topic := _parse_json(TOPIC_PATH)
	var question := String(topic.get("question", ""))
	var dm := _make_dialogue_manager(_topic_flags())
	assert_true(dm.start_dialogue(&"doctor_garcia", "Doctor Garcia"),
		"El diàleg del Doctor Garcia ha de carregar")
	var index := _find_choice_index(dm, question)
	assert_true(index >= 0, "El Doctor Garcia ha d'acceptar la pregunta")
	if index < 0:
		return
	dm.select_choice(index)
	assert_contains(String(dm.get_current_node().get("text", "")), "No sé de què parles",
		"El Doctor ha de tallar el tema ràpidament")
	_advance_to_choices(dm)
	dm.select_choice(0)
	assert_eq(dm.current_node_id, "", "La resposta evasiva ha de tancar el diàleg")


func test_mayor_acknowledges_the_questions_once() -> void:
	var flags := _topic_flags({"alcalde_primer_contacte": true, "alcalde_drons_pendent": true})
	var dm := _make_dialogue_manager(flags)
	assert_true(dm.start_dialogue(&"alcalde", "Alcalde"), "El diàleg de l'Alcalde ha de carregar")
	assert_eq(dm.current_node_id, "drons_preguntes_no_actiu",
		"Sense l'Inhibidor, l'Alcalde ha d'avisar que no escampis el tema")
	assert_contains(String(dm.get_current_node().get("text", "")), "has anat preguntant",
		"L'Alcalde ha de dir que sap que has preguntat")
	assert_false(bool(dm.flags.get("alcalde_drons_pendent", true)),
		"L'avís de l'Alcalde ha de consumir el pendent")
	assert_true(bool(dm.flags.get("alcalde_drons_avisat", false)),
		"Després de l'avís no s'ha de poder tornar a preguntar")
	_advance_to_choices(dm)
	dm.select_choice(0)
	assert_eq(dm.current_node_id, "tornada_no",
		"Després de l'avís ha de continuar la conversa normal")
	dm.end_dialogue()

	var flags_active := _topic_flags({
		"alcalde_primer_contacte": true,
		"alcalde_drons_pendent": true,
		"tt_inhib_dialeg": true,
	})
	var dm_active := _make_dialogue_manager(flags_active)
	assert_true(dm_active.start_dialogue(&"alcalde", "Alcalde"),
		"El diàleg de l'Alcalde ha de carregar amb l'Inhibidor actiu")
	assert_eq(dm_active.current_node_id, "drons_preguntes_actiu",
		"Amb l'Inhibidor actiu, l'Alcalde ha de dir que ja està resolt")
	assert_contains(String(dm_active.get_current_node().get("text", "")), "inconscient",
		"L'Alcalde ha de retreure que vas parlar-ne")
	_advance_to_choices(dm_active)
	dm_active.select_choice(0)
	assert_eq(dm_active.current_node_id, "tornada_si",
		"Amb l'Inhibidor actiu ha de continuar cap a la recompensa")


func test_npc_comments_are_ambient_and_require_seeing_the_drone() -> void:
	var script = load(DRONE_SCRIPT)
	var constants: Dictionary = script.get_script_constant_map()
	assert_eq(String(constants.get("DRONE_SEEN_FLAG", "")), "ha_vist_dron",
		"Cal un flag per saber que el jugador ha vist el dron")
	var lines: Array = constants.get("NPC_COMMENT_LINES", [])
	assert_true(lines.has("Que ha sigut allò?"), "Falta un dels comentaris demanats")
	assert_true(lines.has("Ho heu sentit!?"), "Falta un dels comentaris demanats")
	assert_true(lines.has("Em sembla que m'estic tornant boig... escolto coses."),
		"Falta un dels comentaris demanats")
	var chance := float(constants.get("NPC_COMMENT_CHANCE", 0.0))
	assert_true(chance > 0.0 and chance < 1.0,
		"Els NPC han de comentar-ho de tant en tant, no sempre")
	var text := _read_text(DRONE_SCRIPT)
	assert_contains(text, "is_position_in_frustum",
		"El flag de dron vist ha de sortir de la càmera, no només del so")
	assert_contains(text, "GameState.modal_open",
		"Amb un modal obert no s'ha de comptar el dron com a vist")
	assert_contains(text, "get_nodes_in_group(\"npcs\")",
		"El comentari ha de buscar NPCs a prop")
	assert_contains(text, "show_subtitle", "El comentari ha de ser un subtítol ambiental")
	var alcalde := _read_text(ALCALDE_DIALOGUE)
	assert_contains(alcalde, "drons_preguntes_no_actiu",
		"Falta la reacció de l'Alcalde sense l'Inhibidor")
	assert_contains(alcalde, "drons_preguntes_actiu",
		"Falta la reacció de l'Alcalde amb l'Inhibidor")


func test_npc_categories_cover_the_three_reactions() -> void:
	var evasive := ["doctor_garcia", "capella", "sargento", "guarda_ajuntament", "carlos"]
	for id in evasive:
		var dlg := _parse_json("res://dialogues/" + id + ".json")
		assert_eq(String(dlg.get("drone_topic", "")), "evasiu",
			id + " ha de ser evasiu i canviar de tema")
	var heard := ["raso_vei", "raso_pescador", "feligres", "habitant_raso", "pilar", "elias"]
	for id in heard:
		var dlg := _parse_json("res://dialogues/" + id + ".json")
		assert_eq(String(dlg.get("drone_topic", "")), "ha_sentit",
			id + " ha de dir que ha sentit alguna cosa")
	var unaware := ["raso_jove", "raso_saunquejador", "raso_treballador", "jonatan", "maria_motel"]
	for id in unaware:
		var dlg := _parse_json("res://dialogues/" + id + ".json")
		assert_eq(String(dlg.get("drone_topic", "")), "ignorant",
			id + " no ha de saber de què parla")


func test_drone_ducks_music_and_has_audible_mix() -> void:
	var script = load(DRONE_SCRIPT)
	var constants: Dictionary = script.get_script_constant_map()
	assert_true(float(constants.get("AUDIO_VOLUME_DB", -99.0)) >= 0.0,
		"El dron ha de sonar per sobre del que era inaudible amb la música")
	assert_true(float(constants.get("AUDIO_UNIT_SIZE", 0.0)) >= 28.0,
		"El dron ha d'arribar una mica més lluny abans d'apagar-se")
	var text := _read_text(DRONE_SCRIPT)
	assert_contains(text, "set_ambient_active",
		"El dron ha de demanar a la ràdio que baixi mentre passa")
	assert_contains(text, "func _exit_tree",
		"Si es canvia d'escena a mig vol, la música s'ha de recuperar")

	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var radio := tree.root.get_node_or_null("Radio")
	if radio == null or not radio.has_method("set_ambient_active"):
		skip("No hi ha l'autoload Radio amb ducking ambiental")
		return
	radio.set_ambient_active(false)
	var director = script.new()
	tree.root.add_child(director)
	director._launch()
	assert_true(bool(radio.is_ambient_active()),
		"Mentre el dron és a l'aire la música ha de baixar")
	director._clear_flight()
	assert_false(bool(radio.is_ambient_active()),
		"En acabar el vol la música ha de recuperar el volum")
	director.queue_free()


