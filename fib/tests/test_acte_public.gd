@tool
extends McpTestSuite
## Proves de l'acte públic del Rector Andrés:
## - l'estat d'assemblea derivat dels flags de Successió;
## - la congregació ampliada i la presència forçada a l'església;
## - l'escena ambiental sense narrador, amb beats de personatges reals;
## - les decisions i els efectes de `capella.json` resolts pel director;
## - la mirada cap al parlant i el retorn en acabar.

const CommunityScript := preload("res://scripts/raso_community.gd")
const DIALOGUE_MANAGER := "res://scripts/dialogue_manager.gd"
const DIRECTOR := "res://scripts/acte_public_director.gd"
const CAPELLA_PATH := "res://dialogues/capella.json"
const EVENT_PATH := "res://dialogues/acte_public_andres.json"
const ESGLESIA_SPAWNER := "res://scripts/esglesia_spawner.gd"
const RASO_SPAWNER := "res://scripts/raso_npc_spawner.gd"
const ESGLESIA_SCENE := "res://scenes/esglesia.tscn"
const ESGLESIA_SCENE_SCRIPT := "res://scripts/esglesia_scene.gd"


class FakeQuestManager:
	extends Node
	var completed := false
	var failed := false

	func is_completed(_quest_id: StringName) -> bool:
		return completed

	func is_failed(_quest_id: StringName) -> bool:
		return failed


func suite_name() -> String:
	return "acte_public"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func _load_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(_read_text(path))
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}


func _new_dm(authority: int = 0, astucia: int = 0) -> DialogueManager:
	var dm: DialogueManager = load(DIALOGUE_MANAGER).new()
	track(dm)
	var gs: GameState = load("res://scripts/game_state.gd").new()
	track(gs)
	gs.stats = CharacterStats.new()
	gs.stats.set_attribute(Attribute.AUTORITAT, authority)
	gs.stats.set_attribute(Attribute.ASTUCIA, astucia)
	dm.game_state = gs
	return dm


func _reset_flags(dm: DialogueManager) -> void:
	dm.flags.clear()


func _set_andres_pending_support(dm: DialogueManager) -> void:
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "andres")
	dm.set_flag("successio_andres_congregacio", true)


func _run_beats_until_choice(director: Node) -> void:
	var guard := 0
	while director.is_active() and not director.is_waiting_choice() and guard < 40:
		director._advance_beat()
		guard += 1


func _run_beats_to_end(director: Node) -> void:
	var guard := 0
	while director.is_active() and not director.is_waiting_choice() and guard < 40:
		director._advance_beat()
		guard += 1


func test_church_assembly_pending_depends_on_quest_flags() -> void:
	var dm := _new_dm()
	var qm := FakeQuestManager.new()
	track(qm)
	assert_false(CommunityScript.church_assembly_pending(dm, qm),
		"Sense Successió no hi ha assemblea")

	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "andres")
	assert_false(CommunityScript.church_assembly_pending(dm, qm),
		"Cal el suport de la Pilar (o la seva mort) per convocar l'acte")

	dm.set_flag("pilar_morta", true)
	assert_true(CommunityScript.church_assembly_pending(dm, qm),
		"Amb la Pilar morta l'acte pendent ja demana assemblea")

	_reset_flags(dm)
	_set_andres_pending_support(dm)
	assert_true(CommunityScript.church_assembly_pending(dm, qm),
		"Amb el suport de la Pilar l'acte públic ha d'omplir l'església")

	dm.set_flag("successio_andres_acte_fet", true)
	assert_false(CommunityScript.church_assembly_pending(dm, qm),
		"Després de l'acte, la congregació torna a la rutina fins a la proclamació")

	dm.set_flag("successio_andres_sargento", true)
	dm.set_flag("successio_andres_carlos", true)
	assert_false(CommunityScript.church_assembly_pending(dm, qm),
		"Falta resoldre el camp abans de la proclamació final")

	dm.set_flag("successio_andres_javier", true)
	assert_true(CommunityScript.church_assembly_pending(dm, qm),
		"Amb tots els fronts resolts l'església torna a omplir-se per al final")

	dm.set_flag("successio_resolta", true)
	assert_false(CommunityScript.church_assembly_pending(dm, qm),
		"Resolta la Successió, l'assemblea s'acaba")

	_reset_flags(dm)
	_set_andres_pending_support(dm)
	dm.set_flag("andres_mort", true)
	assert_false(CommunityScript.church_assembly_pending(dm, qm),
		"Si el Rector és mort no hi ha discurs")
	dm.set_flag("andres_mort", false)
	qm.failed = true
	assert_false(CommunityScript.church_assembly_pending(dm, qm),
		"Si la Successió ha fracassat no es convoca cap assemblea")
	qm.failed = false
	dm.set_flag("successio_candidat", "carlos")
	assert_false(CommunityScript.church_assembly_pending(dm, qm),
		"Només el camí del Rector Andrés té assemblea")


func test_assembly_hours_force_church_presence_and_raso_absence() -> void:
	var dm := _new_dm()
	var qm := FakeQuestManager.new()
	track(qm)
	assert_eq(CommunityScript.church_presence_hours(dm, qm),
		CommunityScript.PRAYER_PERIODS.duplicate(true),
		"Normalment els fidels només són a l'església a les hores de pregària")
	assert_eq(CommunityScript.church_absence_hours(dm, qm),
		CommunityScript.PRAYER_PERIODS.duplicate(true),
		"Normalment són fora del carrer només a les hores de pregària")
	_set_andres_pending_support(dm)
	assert_true(CommunityScript.church_presence_hours(dm, qm).is_empty(),
		"Durant l'assemblea la presència a l'església és permanent (qualsevol hora)")
	assert_eq(CommunityScript.church_absence_hours(dm, qm),
		CommunityScript.ALL_DAY_HOURS.duplicate(true),
		"Durant l'assemblea els fidels són fora d'El Raso tot el dia")
	var church := _read_text(ESGLESIA_SPAWNER)
	assert_contains(church, "church_assembly_pending",
		"El spawner de l'església ha de detectar l'assemblea")
	assert_contains(church, "assembly_active", "El spawner ha de fixar l'estat d'assemblea")
	assert_contains(church, "presence_hours = []",
		"Durant l'assemblea la congregació no ha de dependre de l'horari")
	assert_contains(church, "flag_changed",
		"L'assemblea s'ha d'activar també si el flag canvia amb l'església oberta")
	assert_contains(church, "ensure_present_at",
		"L'assemblea ha de fer tornar a seure els fidels que eren fora")
	assert_contains(_read_text("res://scripts/npc.gd"), "func ensure_present_at",
		"NPC ha de poder forçar la presència en una posició d'esdeveniment")
	var raso := _read_text(RASO_SPAWNER)
	assert_contains(raso, "church_absence_hours",
		"El spawner d'El Raso ha d'amagar els fidels que són a l'assemblea")
	var scene := _read_text(ESGLESIA_SCENE)
	assert_contains(scene, "acte_public_director.gd",
		"L'església ha de muntar el director de l'acte públic")
	var tips := _read_text("res://scripts/loading_screen.gd")
	assert_contains(tips, "Quan el Rector parla davant la congregació",
		"La pantalla de càrrega ha d'explicar els discursos ambientals")
	assert_contains(tips, "la mirada et porta a qui parla",
		"El consell ha d'explicar la mirada guiada")
	var scene_script := _read_text(ESGLESIA_SCENE_SCRIPT)
	assert_contains(scene_script, "interact_override",
		"El Rector ha de passar pel director abans d'obrir el diàleg")
	assert_contains(scene_script, "try_start_for_npc",
		"El ganxo ha d'iniciar l'acte públic del director")


func test_congregation_has_more_neighbours_and_seats_without_overlap() -> void:
	var church := CommunityScript.church_habitants()
	assert_true(church.size() >= 9,
		"Hi ha d'haver almenys nou fidels genèrics a la congregació")
	assert_true(HouseRegistry.GENERIC_HOMES.size() >= CommunityScript.HABITANTS.size(),
		"Cada habitant nou necessita una casa genèrica registrada")
	var seats: Array = []
	for raw in CommunityScript.unique_church_visitors():
		seats.append((raw as Dictionary).get("seat", Vector3.ZERO))
	for raw in church:
		var cfg: Dictionary = raw as Dictionary
		var seat: Vector3 = cfg.get("seat", Vector3.ZERO)
		assert_true(seat.x >= -8.0 and seat.x <= 8.0 and seat.z >= -10.0 and seat.z <= 16.0,
			"El seient de %s ha de ser dins la nau" % String(cfg.get("id", "")))
		seats.append(seat)
	for i in range(seats.size()):
		for j in range(i + 1, seats.size()):
			var a: Vector3 = seats[i]
			var b: Vector3 = seats[j]
			assert_true(Vector2(a.x - b.x, a.z - b.z).length() >= 1.5,
				"Dos fidels no es poden seure un damunt de l'altre")
	for raw in CommunityScript.HABITANTS:
		var cfg2: Dictionary = raw as Dictionary
		assert_true(HouseRegistry.GENERIC_HOMES.has(cfg2.get("home", &"")),
			"Falta la casa de %s" % String(cfg2.get("id", "")))


func test_public_events_data_is_ambient_and_has_no_narrator() -> void:
	var events := _load_json(EVENT_PATH)
	var cast: Dictionary = events.get("cast", {}) as Dictionary
	var event_nodes: Dictionary = events.get("nodes", {}) as Dictionary
	assert_true(not cast.is_empty() and not event_nodes.is_empty(),
		"acte_public_andres.json ha de tenir repartiment i escenes")
	for raw_role in cast.keys():
		assert_true(String(raw_role) != "narrador",
			"El narrador no pot formar part del repartiment")
	var dlg := _load_json(CAPELLA_PATH)
	var nodes: Dictionary = dlg.get("nodes", {}) as Dictionary
	for node_id in event_nodes.keys():
		var spec: Dictionary = event_nodes[node_id] as Dictionary
		var beats: Array = spec.get("beats", []) as Array
		assert_true(not beats.is_empty(), "%s ha de tenir beats" % String(node_id))
		assert_true(nodes.has(node_id), "%s ha de ser a capella.json" % String(node_id))
		var node: Dictionary = nodes[node_id] as Dictionary
		assert_true(bool(node.get("ambient", false)),
			"%s ha de ser una escena ambiental" % String(node_id))
		assert_false(node.has("paragraph_speakers"),
			"%s no ha de tenir paragraph_speakers" % String(node_id))
		for raw_beat in beats:
			var beat: Dictionary = raw_beat as Dictionary
			var speaker := String(beat.get("speaker", ""))
			assert_true(cast.has(speaker), "Parlant desconegut a %s: %s" % [String(node_id), speaker])
			assert_true(speaker != "narrador", "No hi pot haver beats de narrador")
			if beat.has("focus"):
				assert_true(cast.has(String(beat.get("focus", ""))),
					"Focus desconegut a %s" % String(node_id))
	for decision_node in [
		"successio_andres_acte", "successio_andres_sense_pilar",
		"successio_andres_final_acte", "successio_andres_final_sincer",
		"successio_andres_proclama_sense_pilar",
	]:
		var spec2: Dictionary = event_nodes.get(decision_node, {}) as Dictionary
		assert_true(spec2.has("decision"),
			"%s ha d'obrir la caixa només per decidir" % decision_node)


func test_director_plays_act_ambientally_and_handles_decision() -> void:
	var dm := _new_dm(0, 0)
	_set_andres_pending_support(dm)
	dm.set_flag("alcalde_marxat", true)
	var director = load(DIRECTOR).new()
	track(director)
	director.dialogue_manager = dm
	assert_true(director.has_scripted_node("successio_andres_acte"),
		"El director ha de reconèixer l'acte públic")
	assert_eq(dm.peek_start_node(&"capella"), "successio_andres_acte",
		"Amb el suport de la Pilar el node inicial és l'acte públic")

	assert_true(director.start_event("successio_andres_acte"),
		"L'acte s'ha de poder iniciar")
	assert_true(director.is_active(), "El director ha de quedar actiu")
	assert_eq(director.last_subtitle_speaker, "Rector Andrés",
		"El primer beat és del Rector")
	assert_eq(director.last_focus_role, "rector",
		"El focus comença al Rector")
	assert_eq(dm.current_node_id, "",
		"Durant les rèpliques ambientals no s'obre cap diàleg modal")

	director._advance_beat()
	assert_eq(director.last_subtitle_speaker, "Dona gran",
		"La dona gran parla en el segon beat")
	assert_contains(director.last_subtitle_text, "No volem canviar un Alcalde per un rector",
		"La frase del públic surt com a rèplica de la dona gran")
	assert_eq(director.last_focus_role, "dona_gran",
		"La mirada enfoca la dona gran quan parla")

	director._advance_beat()
	assert_eq(director.last_focus_role, "congregacio",
		"El murmur de la congregació enfoca la congregació")
	assert_false(director.is_waiting_choice(),
		"Encara no és el moment de decidir")

	director._advance_beat()
	assert_true(director.is_waiting_choice(),
		"En acabar els beats s'obre la decisió")
	assert_eq(dm.current_node_id, "",
		"La decisió externa no obre el diàleg normal del Rector")
	var sincere_index := -1
	for i in range(director._choice_list.size()):
		if String((director._choice_list[i] as Dictionary).get("label", "")).begins_with("Parla clar:"):
			sincere_index = i
	assert_true(sincere_index >= 0, "L'opció sincera ha de ser disponible")
	director._on_choice_selected(sincere_index)
	assert_eq(dm.get_flag("successio_andres_acte", ""), "sinceritat",
		"Triar l'opció sincera ha de registrar el resultat")
	assert_true(bool(dm.get_flag("successio_andres_acte_fet", false)),
		"El resultat de l'acte ha de marcar l'acte com a fet")
	assert_eq(director._node_id, "successio_andres_acte_sincer",
		"El director ha de reproduir l'escena de reacció corresponent")

	# L'escena sincera és visual i acaba encadenant amb el diàleg normal del repte.
	_run_beats_to_end(director)
	assert_false(director.is_active(),
		"En acabar la reacció es tanca l'escena ambiental")
	assert_eq(dm.current_node_id, "successio_andres_repte",
		"Després de l'acte s'ha d'obrir el diàleg normal del repte")
	dm.end_dialogue()


func test_director_failed_authority_shows_doubt_reaction() -> void:
	var dm := _new_dm(0, 0)
	_set_andres_pending_support(dm)
	dm.set_flag("alcalde_marxat", true)
	var director = load(DIRECTOR).new()
	track(director)
	director.dialogue_manager = dm
	assert_true(director.start_event("successio_andres_acte"), "Ha de començar l'acte")
	_run_beats_until_choice(director)
	var authority_index := -1
	for i in range(director._choice_list.size()):
		if String((director._choice_list[i] as Dictionary).get("label", "")).begins_with("[ Autoritat 12 ]"):
			authority_index = i
	assert_true(authority_index >= 0, "L'opció d'Autoritat ha de sortir")
	director._on_choice_selected(authority_index)
	assert_eq(director._node_id, "successio_andres_acte_dubte",
		"Fallar Autoritat 12 ha de portar a la reacció de dubte")
	assert_true(bool(dm.get_flag("successio_andres_acte_fet", false)),
		"Fins i tot dubtant, l'acte queda fet")
	_run_beats_to_end(director)
	assert_eq(dm.current_node_id, "successio_andres_repte",
		"La reacció de dubte també encadena amb el repte")
	dm.end_dialogue()


func test_director_final_proclamation_and_epilogue_action() -> void:
	var dm := _new_dm()
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "andres")
	dm.set_flag("successio_andres_congregacio", true)
	dm.set_flag("successio_andres_acte_fet", true)
	dm.set_flag("successio_andres_acte", "autoritat")
	dm.set_flag("successio_andres_sargento", true)
	dm.set_flag("successio_andres_carlos", true)
	dm.set_flag("successio_andres_javier", true)
	assert_eq(dm.peek_start_node(&"capella"), "successio_andres_final_acte",
		"Amb tots els fronts resolts el node inicial és la proclamació final")
	var epilogues: Array = []
	dm.epilogue_requested.connect(func(id): epilogues.append(String(id)))
	var director = load(DIRECTOR).new()
	track(director)
	director.dialogue_manager = dm
	assert_true(director.start_event("successio_andres_final_acte"),
		"La proclamació final és una escena pública")
	assert_eq(String(dm.get_flag("govern_raso", "")), "andres",
		"En entrar a la proclamació s'aplica el govern del Rector")
	assert_true(bool(dm.get_flag("successio_resolta", false)),
		"La proclamació resol la Successió")
	_run_beats_until_choice(director)
	assert_true(director.is_waiting_choice(),
		"La proclamació acaba amb la decisió de marxar")
	assert_eq(director._choice_list.size(), 1,
		"Només hi ha l'opció de marxar cap a Ciudad Caos")
	director._on_choice_selected(0)
	assert_false(director.is_active(), "L'escena es tanca en marxar")
	assert_eq(epilogues.size(), 1, "L'acció final ha d'emetre l'epíleg")
	if epilogues.size() == 1:
		assert_eq(String(epilogues[0]), "andres", "L'epíleg ha de ser el del Rector")


func test_director_without_pilar_path_is_ambient_and_hands_off() -> void:
	var dm := _new_dm()
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "andres")
	dm.set_flag("pilar_morta", true)
	assert_eq(dm.peek_start_node(&"capella"), "successio_andres_sense_pilar",
		"Sense Pilar el node inicial és la variant sense Pilar")
	var director = load(DIRECTOR).new()
	track(director)
	director.dialogue_manager = dm
	assert_true(director.start_event("successio_andres_sense_pilar"),
		"La variant sense Pilar també és una escena ambiental")
	assert_true(bool(dm.get_flag("successio_andres_congregacio", false)),
		"El node sense Pilar dona el suport de la congregació")
	_run_beats_until_choice(director)
	assert_true(director.is_waiting_choice(), "El Rector ha de demanar el sí del jugador")
	var go_index := -1
	for i in range(director._choice_list.size()):
		if String((director._choice_list[i] as Dictionary).get("label", "")).begins_with("Doncs endavant."):
			go_index = i
	assert_true(go_index >= 0, "Ha de sortir l'opció d'acceptar")
	director._on_choice_selected(go_index)
	assert_eq(director._node_id, "successio_andres_final",
		"Acceptar encadena amb el discurs del repte polític")
	assert_true(bool(dm.get_flag("successio_andres_acte_fet", false)),
		"El camí sense Pilar també marca l'acte com a fet")
	_run_beats_to_end(director)
	assert_eq(dm.current_node_id, "successio_andres_repte",
		"El discurs sense Pilar acaba al repte normal del Rector")
	dm.end_dialogue()


func test_look_angles_point_at_speaker_and_congregation() -> void:
	var script = load(DIRECTOR)
	var eye := Vector3(0.0, 1.6, -13.0)
	var rector := Vector3(0.0, 2.15, -14.4)
	var a_rector: Vector2 = script.look_angles(eye, rector, 0.0)
	var forward_rector := Vector3(-sin(a_rector.x), 0.0, -cos(a_rector.x))
	var want_rector := (rector - eye)
	want_rector.y = 0.0
	assert_true(forward_rector.normalized().dot(want_rector.normalized()) > 0.99,
		"El Rector ha de quedar al centre de la mirada")
	var congregation := Vector3(0.0, 1.35, -4.5)
	var a_group: Vector2 = script.look_angles(eye, congregation, a_rector.x)
	var forward_group := Vector3(-sin(a_group.x), 0.0, -cos(a_group.x))
	var want_group := (congregation - eye)
	want_group.y = 0.0
	assert_true(forward_group.normalized().dot(want_group.normalized()) > 0.99,
		"Quan parla la congregació la mirada ha de girar cap als bancs")
	assert_true(absf(a_group.x - a_rector.x) > 2.5,
		"El gir cap a la congregació ha de ser clar (gairebé mitja volta)")
	assert_true(a_group.y < 0.0, "Mirar la congregació asseguda ha de baixar una mica el cap")
