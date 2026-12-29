@tool
extends McpTestSuite
## Proves de la missió **Successió** (`successio`): objectius opcionals,
## arrencada per flag, recompenses variables segons el guanyador, diàlegs,
## epíleg, canon de deu anys i porta del camp dels Vàndalos.

const QUEST_PATH := "res://quests/successio.json"
const SCRIPT_PATH := "res://scripts/quest_manager.gd"
const DIALOGUE_MANAGER_PATH := "res://scripts/dialogue_manager.gd"
const SUCCESSION_REGISTRY := "res://scripts/succession_registry.gd"
const CAMP_GATE := "res://scripts/camp_gate.gd"
const DIALOGUE_DIR := "res://dialogues/"


class FakeClock:
	extends Node
	var day := 1
	var time_of_day := 8.0

	func total_hours() -> float:
		return float(day - 1) * 24.0 + time_of_day


func suite_name() -> String:
	return "successio"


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


func _make_manager() -> QuestManager:
	var qm: QuestManager = load(SCRIPT_PATH).new()
	var gs: GameState = load("res://scripts/game_state.gd").new()
	gs.stats = CharacterStats.new()
	gs.health = Health.new()
	gs.health.setup(gs.stats)
	gs.inventory = Inventory.new()
	gs.inventory.max_weight = gs.carry_capacity()
	gs.relations = FactionRelations.new()
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	dm.game_state = gs
	qm.game_state = gs
	qm.dialogue_manager = dm
	qm._connect_events()
	track(qm)
	track(gs)
	track(dm)
	return qm


func _new_successio_manager() -> QuestManager:
	var qm := _make_manager()
	assert_true(qm.load_quest_file(QUEST_PATH), "successio.json s'ha de carregar")
	return qm


func _visible_pending_ids(qm: QuestManager) -> Array:
	var out: Array = []
	for obj in qm.get_objectives(&"successio"):
		var oid := String((obj as Dictionary).get("id", ""))
		if not qm.objective_visible(&"successio", oid):
			continue
		if qm.objective_progress(&"successio", oid) < qm.objective_required(&"successio", oid):
			out.append(oid)
	return out


func test_quest_definition_has_prelude_and_path_objectives() -> void:
	var qm := _new_successio_manager()
	var quest := qm.get_quest(&"successio")
	assert_false(quest.is_empty(), "Falta la missió successio")
	var objectives := qm.get_objectives(&"successio")
	assert_eq(objectives.size(), 25,
		"Ha de tenir els 5 objectius inicials, els passos dels quatre camins i les fites noves de Rector i Garcia")
	var optional := 0
	var non_blocking := 0
	for obj in objectives:
		var entry: Dictionary = obj as Dictionary
		var oid := String(entry.get("id", ""))
		if qm.objective_optional(&"successio", oid):
			optional += 1
		if bool(entry.get("non_blocking", false)):
			non_blocking += 1
	assert_eq(optional, 6,
		"Els 4 primers contactes i els suports opcionals del Doctor (Javier i Rector) són opcionals")
	assert_eq(non_blocking, 18,
		"Els passos dels quatre camins són de guia i no bloquejen la resolució")
	assert_false(qm.objective_optional(&"successio", "triar_successor"),
		"L'objectiu de triar successor és obligatori")
	for oid in ["parlar_carlos", "parlar_andres", "parlar_garcia", "parlar_lider"]:
		assert_true(qm.objective_optional(&"successio", oid),
			"L'objectiu %s ha de ser opcional" % oid)
	assert_true(qm.objective_optional(&"successio", "vandalo_convencer_garcia"),
		"Convencer el Doctor Garcia al camí de Javier ha de ser opcional")
	assert_true(qm.objective_optional(&"successio", "andres_convencer_garcia"),
		"Convencer el Doctor Garcia per avalar l'amnistia del Rector ha de ser opcional")
	for oid in ["carlos_parlar_sargento", "carlos_ordenar_assalt",
			"carlos_assaltar_camp", "carlos_tornar", "andres_parlar_pilar",
			"andres_acte", "andres_parlar_sargento", "andres_parlar_carlos",
			"andres_parlar_javier", "andres_tornar", "garcia_parlar_javier",
			"garcia_parlar_sargento", "garcia_parlar_carlos",
			"garcia_confirmar_javier", "garcia_tornar",
			"vandalo_parlar_javier", "vandalo_assaltar", "vandalo_tornar"]:
		assert_false(qm.objective_optional(&"successio", oid),
			"El pas de camí %s no s'ha de marcar com a opcional" % oid)
	assert_eq((quest.get("reward_variants", []) as Array).size(), 4,
		"Hi ha d'haver una recompensa per a cada candidat")


func test_javier_commit_shows_next_step_and_optional_doctor() -> void:
	var qm := _new_successio_manager()
	var dm := qm.dialogue_manager
	qm.start_quest(&"successio")
	var refreshes: Array = [0]
	qm.quest_log_changed.connect(func(): refreshes[0] += 1)
	dm.set_flag("successio_parlat_lider", true)
	var before := int(refreshes[0])
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "vandalo")
	assert_true(int(refreshes[0]) > before,
		"Triar candidat ha de refrescar el HUD i el diari encara que no canviï cap progrés")
	var pending := _visible_pending_ids(qm)
	assert_true(pending.has("triar_successor"), "Es manté l'objectiu de triar successor")
	assert_true(pending.has("vandalo_parlar_javier"),
		"Ha de sortir l'objectiu de parlar amb en Javier per atacar l'Ajuntament")
	assert_true(pending.has("vandalo_convencer_garcia"),
		"Ha de sortir l'opcional de convèncer el Doctor Garcia")
	assert_false(pending.has("parlar_lider"),
		"Els contactes inicials s'amaguen en decidir el candidat")
	assert_eq(_objective_description(qm, "vandalo_parlar_javier"),
		"Parla amb en Javier per atacar l'Ajuntament", "Text del nou objectiu principal")
	assert_eq(_objective_description(qm, "vandalo_convencer_garcia"),
		"Convenç el Doctor Garcia", "Text de l'objectiu opcional")
	dm.set_flag("successio_garcia_suport_vandals", true)
	assert_eq(qm.objective_progress(&"successio", "vandalo_convencer_garcia"), 1,
		"Convidar el Doctor ha de marcar l'opcional com a fet")
	dm.set_flag("assalt_ajuntament_en_curs", true)
	pending = _visible_pending_ids(qm)
	assert_true(pending.has("vandalo_assaltar"),
		"En començar l'assalt ha de sortir l'objectiu d'assaltar l'Ajuntament")
	assert_false(pending.has("vandalo_parlar_javier"),
		"L'objectiu de parlar amb Javier ja s'ha complert")
	dm.set_flag("assalt_ajuntament_guanyat", true)
	dm.set_flag("assalt_ajuntament_en_curs", false)
	pending = _visible_pending_ids(qm)
	assert_true(pending.has("vandalo_tornar"),
		"En guanyar l'assalt ha de sortir l'objectiu de tornar a parlar amb Javier")
	dm.set_flag("successio_resolta", true)
	assert_true(qm.is_completed(&"successio"), "La missió es resol en parlar amb Javier")


func test_carlos_path_objectives_and_sargento_alternative() -> void:
	var qm := _new_successio_manager()
	var dm := qm.dialogue_manager
	qm.start_quest(&"successio")
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "carlos")
	var pending := _visible_pending_ids(qm)
	assert_true(pending.has("carlos_parlar_sargento"),
		"En triar Carlos ha de sortir l'objectiu del Sargento")
	assert_true(pending.has("triar_successor"), "Es manté l'objectiu de triar successor")
	assert_false(pending.has("carlos_ordenar_assalt"),
		"No s'ha d'ensenyar l'assalt fins que el Sargento hi doni suport")
	dm.set_flag("successio_carlos_sargento", true)
	pending = _visible_pending_ids(qm)
	assert_true(pending.has("carlos_ordenar_assalt"),
		"Amb el Sargento convençut ha de sortir l'objectiu de parlar amb Carlos")
	assert_false(pending.has("carlos_parlar_sargento"), "El Sargento ja s'ha convençut")
	dm.set_flag("assalt_camp_en_curs", true)
	pending = _visible_pending_ids(qm)
	assert_true(pending.has("carlos_assaltar_camp"),
		"En començar l'assalt ha de sortir l'objectiu d'atacar el camp")
	dm.set_flag("assalt_camp_guanyat", true)
	dm.set_flag("assalt_camp_en_curs", false)
	pending = _visible_pending_ids(qm)
	assert_true(pending.has("carlos_tornar"),
		"En guanyar l'assalt ha de sortir l'objectiu de tornar a parlar amb Carlos")
	var qm2 := _new_successio_manager()
	var dm2 := qm2.dialogue_manager
	qm2.start_quest(&"successio")
	dm2.set_flag("sargento_mort", true)
	dm2.set_flag("successio_decidida", true)
	dm2.set_flag("successio_candidat", "carlos")
	pending = _visible_pending_ids(qm2)
	assert_false(pending.has("carlos_parlar_sargento"),
		"Si el Sargento és mort no s'ha de demanar parlar-hi")
	assert_true(pending.has("carlos_ordenar_assalt"),
		"Si el Sargento és mort, Carlos ha de poder ordenar l'assalt directament")


func test_andres_path_objectives_and_pilar_alternative() -> void:
	var qm := _new_successio_manager()
	var dm := qm.dialogue_manager
	qm.start_quest(&"successio")
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "andres")
	var pending := _visible_pending_ids(qm)
	assert_true(pending.has("andres_parlar_pilar"),
		"En triar el Rector Andrés ha de sortir l'objectiu de parlar amb la Pilar")
	assert_false(pending.has("andres_acte"),
		"No s'ha de demanar tornar al Rector fins tenir el suport de la Pilar")
	assert_false(pending.has("andres_tornar"),
		"No s'ha de demanar la proclamació final fins resoldre les faccions armades")
	dm.set_flag("successio_andres_congregacio", true)
	pending = _visible_pending_ids(qm)
	assert_true(pending.has("andres_acte"),
		"Amb la Pilar convençuda ha de sortir l'objectiu de parlar amb la congregació")
	dm.set_flag("successio_andres_acte_fet", true)
	pending = _visible_pending_ids(qm)
	assert_true(pending.has("andres_parlar_sargento"),
		"Després de l'acte públic cal guanyar la guàrdia del Sargento")
	assert_true(pending.has("andres_parlar_javier"),
		"Després de l'acte públic cal fer deixar les armes al camp")
	assert_true(pending.has("andres_convencer_garcia"),
		"El Doctor Garcia ha de ser un suport opcional per a l'amnistia")
	assert_false(pending.has("andres_parlar_carlos"),
		"No s'ha d'encarar en Carlos fins tenir la guàrdia o que el Sargento sigui mort")
	assert_false(pending.has("andres_tornar"),
		"Encara no es pot proclamar el Rector")
	dm.set_flag("successio_andres_sargento", true)
	pending = _visible_pending_ids(qm)
	assert_true(pending.has("andres_parlar_carlos"),
		"Amb la guàrdia guanyada ha de sortir l'objectiu d'encarar en Carlos")
	assert_false(pending.has("andres_tornar"),
		"Falta resoldre en Carlos i el camp")
	dm.set_flag("successio_andres_carlos", true)
	dm.set_flag("successio_andres_javier", true)
	pending = _visible_pending_ids(qm)
	assert_true(pending.has("andres_tornar"),
		"Amb la guàrdia, en Carlos i el camp resolts ha de sortir la proclamació")
	var qm2 := _new_successio_manager()
	var dm2 := qm2.dialogue_manager
	qm2.start_quest(&"successio")
	dm2.set_flag("pilar_morta", true)
	dm2.set_flag("successio_decidida", true)
	dm2.set_flag("successio_candidat", "andres")
	pending = _visible_pending_ids(qm2)
	assert_false(pending.has("andres_parlar_pilar"),
		"Si la Pilar és morta no s'ha de demanar parlar-hi")
	assert_true(pending.has("andres_acte"),
		"Si la Pilar és morta, el Rector ha de rebre directament el suport de la congregació")
	assert_false(pending.has("andres_tornar"),
		"El camí sense Pilar també ha de resoldre les faccions armades abans de proclamar-lo")


func test_garcia_path_objectives() -> void:
	var qm := _new_successio_manager()
	var dm := qm.dialogue_manager
	qm.start_quest(&"successio")
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "garcia")
	dm.set_flag("successio_garcia_proposta", true)
	var pending := _visible_pending_ids(qm)
	assert_true(pending.has("garcia_parlar_javier"),
		"En triar el Doctor Garcia ha de sortir l'objectiu de parlar amb Javier")
	assert_false(pending.has("garcia_parlar_sargento"),
		"No s'ha de demanar parlar amb el Sargento fins que Javier accepti negociar")
	assert_false(pending.has("garcia_tornar"),
		"No s'ha de demanar tornar al metge fins pactar la treva")
	dm.set_flag("successio_garcia_negociacio", true)
	pending = _visible_pending_ids(qm)
	assert_true(pending.has("garcia_parlar_sargento"),
		"Amb la negociació oberta ha de sortir l'objectiu del Sargento")
	assert_false(pending.has("garcia_confirmar_javier"),
		"No s'ha de tornar a Javier fins tenir la garantia del Sargento")
	dm.set_flag("successio_garcia_sargento", true)
	pending = _visible_pending_ids(qm)
	assert_true(pending.has("garcia_parlar_carlos"),
		"Amb el Sargento convençut ha de sortir l'objectiu de lligar en Carlos i la guàrdia al consell")
	assert_false(pending.has("garcia_confirmar_javier"),
		"No s'ha de tancar la treva fins que la guàrdia (Sargento i Carlos) accepti el consell")
	dm.set_flag("successio_garcia_carlos", true)
	pending = _visible_pending_ids(qm)
	assert_true(pending.has("garcia_confirmar_javier"),
		"Amb la guàrdia lligada al consell ha de sortir l'objectiu de tancar la treva amb Javier")
	dm.set_flag("successio_garcia_treva", true)
	pending = _visible_pending_ids(qm)
	assert_true(pending.has("garcia_tornar"),
		"Amb la treva acceptada ha de sortir l'objectiu de tornar al Doctor Garcia")
	dm.set_flag("successio_resolta", true)
	dm.set_flag("govern_raso", "garcia")
	assert_true(qm.is_completed(&"successio"), "La missió es resol en tornar al metge")


func _objective_description(qm: QuestManager, objective_id: String) -> String:
	for obj in qm.get_objectives(&"successio"):
		if String((obj as Dictionary).get("id", "")) == objective_id:
			return String((obj as Dictionary).get("description", ""))
	return ""


func _advance_dialogue(dm: DialogueManager) -> void:
	while dm.has_pending_paragraphs():
		dm.advance()


func _select_choice_with_prefix(dm: DialogueManager, prefix: String) -> bool:
	_advance_dialogue(dm)
	var choices := dm.get_available_choices()
	for i in range(choices.size()):
		if String((choices[i] as Dictionary).get("label", "")).begins_with(prefix):
			dm.select_choice(i)
			return true
	return false


func test_garcia_truce_requires_sargento_and_closes_with_javier() -> void:
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm)
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "garcia")
	dm.set_flag("successio_garcia_proposta", true)
	assert_true(dm.start_dialogue(&"vandal_lider", ""), "Javier ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "javier_proposta_garcia",
		"Javier ha de rebre la proposta del Doctor Garcia")
	assert_true(_select_choice_with_prefix(dm, "Li diré."),
		"Javier ha d'acceptar negociar si el Sargento dona garanties")
	assert_true(bool(dm.get_flag("successio_garcia_negociacio", false)),
		"L'acceptació inicial de Javier ha de marcar la negociació oberta")
	assert_eq(dm.current_node_id, "javier_espera_sargento",
		"Javier ha d'esperar la paraula del Sargento")
	dm.end_dialogue()
	assert_true(dm.start_dialogue(&"sargento", ""), "El Sargento ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "sargento_garcia_truca",
		"El Sargento ha de rebre la petició de treva del Doctor Garcia")
	assert_true(_select_choice_with_prefix(dm, "Són pocs, desorganitzats"),
		"El Sargento ha de poder acceptar la treva amb una alternativa sense tirada")
	assert_true(bool(dm.get_flag("successio_garcia_sargento", false)),
		"El Sargento ha de donar la seva paraula")
	assert_eq(dm.current_node_id, "sargento_garcia_condicional",
		"El Sargento ha de confirmar la garantia condicional")
	dm.end_dialogue()
	assert_true(dm.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_garcia_carlos_pitch",
		"Amb la paraula del Sargento, el camí de Garcia ha de passar per Carlos")
	assert_true(_select_choice_with_prefix(dm, "El consell et necessita"),
		"Carlos ha de poder acceptar manar la guàrdia sota el consell")
	assert_eq(dm.current_node_id, "successio_garcia_carlos_si",
		"Carlos ha d'acceptar el consell si li donen el capdavant de la guàrdia")
	assert_true(bool(dm.get_flag("successio_garcia_carlos", false)),
		"L'acceptació de Carlos ha de quedar registrada")
	dm.end_dialogue()
	assert_true(dm.start_dialogue(&"vandal_lider", ""), "Javier ha de tornar a parlar")
	assert_eq(dm.current_node_id, "javier_confirmar_treva",
		"Amb la guàrdia lligada al consell, Javier ha de tancar la treva")
	assert_true(_select_choice_with_prefix(dm, "Tancar la treva."),
		"Javier ha de poder signar la treva")
	assert_true(bool(dm.get_flag("successio_garcia_treva", false)),
		"La treva ha de quedar tancada")
	assert_eq(dm.current_node_id, "javier_treva_acceptada",
		"Javier ha d'acomiadar el jugador cap al Doctor Garcia")
	dm.end_dialogue()
	assert_true(dm.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_garcia_final",
		"Amb la treva tancada, el Doctor Garcia ha de signar la pau")


func test_andres_public_act_routes_to_final_variants() -> void:
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm)
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "andres")
	dm.set_flag("successio_andres_congregacio", true)
	var gs: GameState = load("res://scripts/game_state.gd").new()
	track(gs)
	gs.stats = CharacterStats.new()
	gs.stats.set_attribute(Attribute.AUTORITAT, 20)
	dm.game_state = gs
	assert_true(dm.start_dialogue(&"capella", ""), "El Rector ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_andres_acte",
		"Amb el suport de la Pilar, el Rector ha de convocar la congregació")
	assert_true(_select_choice_with_prefix(dm, "[ Autoritat 12 ]"),
		"L'acte públic ha de tenir una opció de comprovació social")
	assert_eq(dm.current_node_id, "successio_andres_acte_fort",
		"Superar la comprovació ha de convèncer la congregació")
	assert_eq(String(dm.get_flag("successio_andres_acte", "")), "autoritat",
		"El resultat de l'acte ha de quedar registrat")
	assert_true(bool(dm.get_flag("successio_andres_acte_fet", false)),
		"Superar l'acte ha de marcar que la congregació ha parlat")
	assert_true(_select_choice_with_prefix(dm, "Que comenci"),
		"Després de l'acte s'ha d'explicar què falta per governar de debò")
	assert_eq(dm.current_node_id, "successio_andres_repte",
		"El Rector ha de plantejar el repte de la guàrdia, en Carlos i el camp")
	dm.end_dialogue()


func test_doctor_optional_support_has_fallback_and_rewards() -> void:
	var qm := _new_successio_manager()
	var dm := qm.dialogue_manager
	var gs: GameState = qm.game_state
	qm.start_quest(&"successio")
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "vandalo")
	gs.stats.set_attribute(Attribute.AUTORITAT, 0)
	gs.stats.set_attribute(Attribute.MEDICINA, 0)
	assert_true(dm.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "garcia_suport_vandals",
		"El Doctor ha de rebre la petició de suport per a Javier")
	assert_true(_select_choice_with_prefix(dm, "[ Autoritat 15 o Medicina 10 ]"),
		"La comprovació de suport ha d'oferir-se inicialment")
	assert_eq(dm.current_node_id, "garcia_suport_no",
		"Fallar la comprovació no ha de donar el suport directament")
	assert_true(bool(dm.get_flag("successio_garcia_suport_fallit", false)),
		"El fracàs ha de quedar registrat per no poder repetir la tirada lliurement")
	assert_false(bool(dm.get_flag("successio_garcia_suport_vandals", false)),
		"Fallar la comprovació no ha d'activar el suport")
	dm.end_dialogue()
	gs.add_vaines(50)
	assert_true(dm.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de tornar a rebre el jugador")
	_advance_dialogue(dm)
	var choices := dm.get_available_choices()
	var has_check := false
	var pay_index := -1
	for i in range(choices.size()):
		var label := String((choices[i] as Dictionary).get("label", ""))
		if label.begins_with("[ Autoritat 15 o Medicina 10 ]"):
			has_check = true
		if label.begins_with("[ 50 Vaines ]"):
			pay_index = i
	assert_false(has_check, "Després de fallar, la tirada no ha de quedar-se per reintentar-la gratis")
	assert_true(pay_index >= 0, "Ha d'haver-hi una alternativa pagant 50 Vaines")
	if pay_index >= 0:
		dm.select_choice(pay_index)
	assert_true(bool(dm.get_flag("successio_garcia_suport_vandals", false)),
		"L'alternativa de pagar ha de donar el suport del Doctor")
	assert_eq(dm.current_node_id, "garcia_suport_si",
		"El Doctor ha de confirmar el suport")
	assert_eq(gs.inventory.vaines, 0, "L'alternativa ha de gastar les 50 Vaines")
	assert_true(gs.inventory.count_of(&"kit_primers_auxilis") >= 2,
		"El suport del Doctor ha de donar dos kits de primers auxilis")
	dm.end_dialogue()
	var spawner_text := _read_text("res://scripts/ajuntament_spawner.gd")
	assert_contains(spawner_text, "successio_garcia_suport_vandals",
		"El suport del Doctor ha de tenir efecte a l'assalt de l'Ajuntament")
	assert_contains(spawner_text, "DOCTOR_SUPPORT_HEAL",
		"El suport del Doctor ha de curar ferides en guanyar l'assalt")


func test_succession_candidate_death_clears_commitment_and_warns() -> void:
	var qm := _new_successio_manager()
	var dm := qm.dialogue_manager
	qm.start_quest(&"successio")
	var notices: Array = []
	qm.quest_notice.connect(func(_qid, message, _kind): notices.append(String(message)))
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "carlos")
	dm.set_flag("carlos_mort", true)
	assert_false(bool(dm.get_flag("successio_decidida", true)),
		"Si mor el candidat triat, el compromís s'ha de desfer")
	assert_eq(String(dm.get_flag("successio_candidat", "x")), "",
		"El candidat triat s'ha de buidar perquè se'n pugui escollir un altre")
	assert_true(notices.has("EN CARLOS HA CAIGUT · Tria un altre successor"),
		"El jugador ha de rebre un avís clar quan cau el seu candidat")
	assert_true(qm.objective_visible(&"successio", "parlar_carlos"),
		"Els contactes inicials han de tornar a estar disponibles")
	var qm2 := _new_successio_manager()
	var dm2 := qm2.dialogue_manager
	qm2.start_quest(&"successio")
	var notices2: Array = []
	qm2.quest_notice.connect(func(_qid, message, _kind): notices2.append(String(message)))
	dm2.set_flag("alcalde_marxat", true)
	dm2.set_flag("successio_decidida", true)
	dm2.set_flag("successio_candidat", "andres")
	dm2.set_flag("pilar_morta", true)
	assert_true(bool(dm2.get_flag("successio_decidida", false)),
		"La mort de la Pilar no ha de trencar el camí del Rector: té alternativa")
	assert_true(_visible_pending_ids(qm2).has("andres_acte"),
		"Sense la Pilar, el Rector ha de continuar oferint el seu camí alternatiu cap a la congregació")
	assert_true(notices2.is_empty(), "La mort d'un ajudant amb alternativa no ha de donar avís de camí trencat")
	var qm3 := _new_successio_manager()
	var dm3 := qm3.dialogue_manager
	qm3.start_quest(&"successio")
	var notices3: Array = []
	qm3.quest_notice.connect(func(_qid, message, _kind): notices3.append(String(message)))
	dm3.set_flag("alcalde_marxat", true)
	dm3.set_flag("successio_decidida", true)
	dm3.set_flag("successio_candidat", "garcia")
	dm3.set_flag("javier_mort", true)
	assert_false(bool(dm3.get_flag("successio_decidida", true)),
		"La mort de Javier ha de trencar el camí del Doctor Garcia")
	assert_true(notices3.has("EL CAMÍ DEL DOCTOR GARCIA S'HA TRENCAT · Tria un altre successor"),
		"El camí trencat del Doctor Garcia ha de mostrar el seu avís")


func test_deadline_warnings_are_emitted_at_thresholds() -> void:
	var qm := _new_successio_manager()
	var clock := FakeClock.new()
	track(clock)
	qm.clock = clock
	var notices: Array = []
	qm.quest_notice.connect(func(_qid, message, _kind): notices.append(String(message)))
	qm.start_quest(&"successio")
	assert_eq(notices.size(), 0, "Amb set dies no s'ha d'avisar encara")
	clock.day = 3
	clock.time_of_day = 8.0
	qm._on_clock_hour_changed(8, 3)
	assert_true(notices.has("EL RASO S'IMPATIENTA · Queden 5 dies per triar successor"),
		"En arribar a 5 dies ha de sortir l'avís")
	assert_true(bool(qm.dialogue_manager.get_flag("successio_alerta_5", false)),
		"L'avís de 5 dies ha d'activar el flag d'alerta per a les converses")
	qm._on_clock_hour_changed(9, 3)
	var count_after_five := notices.size()
	assert_eq(count_after_five, 1, "No s'ha de repetir el mateix avís cada hora")
	clock.day = 5
	qm._on_clock_hour_changed(8, 5)
	assert_true(notices.has("EL RASO ES TRENCA · Queden 3 dies per triar successor"),
		"En arribar a 3 dies ha de sortir un segon avís")
	assert_true(bool(qm.dialogue_manager.get_flag("successio_alerta_3", false)),
		"L'avís de 3 dies ha d'activar el seu flag")
	clock.day = 7
	qm._on_clock_hour_changed(8, 7)
	assert_true(notices.has("ÚLTIM DIA · El Raso no esperarà més enllà d'avui"),
		"En arribar a l'últim dia ha de sortir l'avís final")
	assert_true(bool(qm.dialogue_manager.get_flag("successio_alerta_1", false)),
		"L'últim dia ha d'activar el flag d'alerta màxima")


func test_succession_objective_notices_for_support_and_assault() -> void:
	var qm := _new_successio_manager()
	var dm := qm.dialogue_manager
	qm.start_quest(&"successio")
	var notices: Array = []
	qm.quest_notice.connect(func(_qid, message, _kind): notices.append(String(message)))
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "carlos")
	dm.set_flag("successio_carlos_sargento", true)
	assert_true(notices.has("SUPORT ACONSEGUIT: Sargento"),
		"Conseguir el Sargento ha de mostrar un avís de suport")
	dm.set_flag("assalt_camp_guanyat", true)
	assert_true(notices.has("ASSALT SUPERAT: El camp dels Vàndalos ha caigut"),
		"Guanyar l'assalt del camp ha de mostrar un avís d'assalt superat")
	var qm2 := _new_successio_manager()
	var dm2 := qm2.dialogue_manager
	qm2.start_quest(&"successio")
	var notices2: Array = []
	qm2.quest_notice.connect(func(_qid, message, _kind): notices2.append(String(message)))
	dm2.set_flag("alcalde_marxat", true)
	dm2.set_flag("successio_decidida", true)
	dm2.set_flag("successio_candidat", "vandalo")
	dm2.set_flag("successio_garcia_suport_vandals", true)
	dm2.set_flag("assalt_ajuntament_guanyat", true)
	assert_true(notices2.has("SUPORT OPCIONAL: El Doctor Garcia ajudarà els ferits"),
		"Convidar el Doctor Garcia ha de mostrar un avís de suport opcional")
	assert_true(notices2.has("ASSALT SUPERAT: L'Ajuntament és teu"),
		"Guanyar l'assalt de l'Ajuntament ha de mostrar un avís d'assalt superat")
	var qm3 := _new_successio_manager()
	var dm3 := qm3.dialogue_manager
	qm3.start_quest(&"successio")
	var notices3: Array = []
	qm3.quest_notice.connect(func(_qid, message, _kind): notices3.append(String(message)))
	dm3.set_flag("alcalde_marxat", true)
	dm3.set_flag("successio_decidida", true)
	dm3.set_flag("successio_candidat", "andres")
	dm3.set_flag("successio_andres_acte_fet", true)
	assert_true(notices3.has("LA CONGREGACIÓ HA PARLAT"),
		"L'acte públic ha de mostrar un avís de congregació")
	dm3.set_flag("successio_andres_sargento", true)
	assert_true(notices3.has("SUPORT ACONSEGUIT: La guàrdia del Sargento"),
		"Guanyar el Sargento per al Rector ha de mostrar un avís de suport")
	dm3.set_flag("successio_andres_carlos", true)
	assert_true(notices3.has("EN CARLOS HA CEDIT"),
		"Resoldre en Carlos al camí del Rector ha de mostrar un avís")
	dm3.set_flag("successio_andres_javier", true)
	assert_true(notices3.has("EL CAMP DELS VÀNDALOS DEIXA LES ARMIES"),
		"Desarmar el camp al camí del Rector ha de mostrar un avís")
	dm3.set_flag("successio_andres_garcia", true)
	assert_true(notices3.has("SUPORT OPCIONAL: El Doctor Garcia avala l'amnistia"),
		"El suport opcional del Doctor al Rector ha de mostrar un avís")
	var qm4 := _new_successio_manager()
	var dm4 := qm4.dialogue_manager
	qm4.start_quest(&"successio")
	var notices4: Array = []
	qm4.quest_notice.connect(func(_qid, message, _kind): notices4.append(String(message)))
	dm4.set_flag("alcalde_marxat", true)
	dm4.set_flag("successio_decidida", true)
	dm4.set_flag("successio_candidat", "garcia")
	dm4.set_flag("successio_garcia_negociacio", true)
	dm4.set_flag("successio_garcia_sargento", true)
	dm4.set_flag("successio_garcia_carlos", true)
	assert_true(notices4.has("LA GUÀRDIA S'HA SUMAT AL CONSELL"),
		"Lligar Carlos al consell de Garcia ha de mostrar un avís")


func test_dynamic_epilogues_reflect_player_choices() -> void:
	var registry = load(SUCCESSION_REGISTRY)
	assert_true(registry != null, "succession_registry.gd ha de carregar")
	if registry == null:
		return
	var base: String = String(registry.epilogue_body(&"andres"))
	var acted: String = String(registry.epilogue_full_body(&"andres", {"successio_andres_acte": "autoritat"}))
	assert_true(acted.length() > base.length(), "L'acte públic ha d'afegir un paràgraf a l'epíleg")
	assert_contains(acted, "la teva veu es va alçar", "L'epíleg ha de recordar l'acte davant la congregació")
	var garcia: String = String(registry.epilogue_full_body(&"garcia", {"successio_garcia_sargento": true}))
	assert_contains(garcia, "El Sargento va seure a la taula", "L'epíleg de Garcia ha de recordar el Sargento")
	var vandalo: String = String(registry.epilogue_full_body(&"vandalo", {"successio_garcia_suport_vandals": true}))
	assert_contains(vandalo, "El Doctor Garcia va complir", "L'epíleg de Javier ha de recordar el suport del Doctor")
	var andres_guard: String = String(registry.epilogue_full_body(&"andres", {
		"successio_andres_sargento": true, "successio_andres_carlos": true,
		"successio_andres_javier": true, "successio_andres_garcia": true,
	}))
	assert_contains(andres_guard, "El Sargento va jurar", "L'epíleg del Rector ha de recordar la guàrdia")
	assert_contains(andres_guard, "cap de la guàrdia de la parròquia",
		"L'epíleg del Rector ha de recordar el lloc d'en Carlos")
	assert_contains(andres_guard, "van lliurar els fusells", "L'epíleg del Rector ha de recordar el desarmament del camp")
	assert_contains(andres_guard, "va respondre per l'amnistia", "L'epíleg del Rector ha de recordar el suport del Doctor")
	var andres_exile: String = String(registry.epilogue_full_body(&"andres", {
		"successio_andres_carlos_exiliat": true, "sargento_mort": true,
		"javier_mort": true, "successio_andres_javier": false,
	}))
	assert_contains(andres_exile, "va marxar d'El Raso", "L'epíleg ha de reflectir l'exili d'en Carlos")
	assert_contains(andres_exile, "Sense el Sargento", "L'epíleg ha de reflectir el Sargento mort")
	var garcia_carlos: String = String(registry.epilogue_full_body(&"garcia", {
		"successio_garcia_sargento": true, "successio_garcia_carlos": true,
	}))
	assert_contains(garcia_carlos, "manar la guàrdia sota el consell",
		"L'epíleg de Garcia ha de recordar el paper de Carlos i la guàrdia")
	var garcia_both_dead: String = String(registry.epilogue_full_body(&"garcia", {
		"sargento_mort": true, "carlos_mort": true,
	}))
	assert_contains(garcia_both_dead, "sense amo", "L'epíleg de Garcia ha de cobrir la mort del Sargento i de Carlos")
	var carlos_sargento_alive: String = String(registry.epilogue_full_body(&"carlos", {
		"successio_carlos_sargento": true,
	}))
	assert_contains(carlos_sargento_alive, "va jurar lleialtat a en Carlos",
		"L'epíleg de Carlos ha de reflectir el jurament del Sargento")
	assert_false(String(registry.epilogue_body(&"carlos")).contains("El Sargento i els guàrdies van jurar-li"),
		"L'epíleg de Carlos no pot afirmar que el Sargento va jurar si després pot ser mort")
	assert_contains(String(registry.epilogue_body(&"vandalo")), "El Sargento va caure a la façana",
		"L'epíleg de Javier ha d'explicar la mort del Sargento i de la guàrdia")
	var all_heard := {
		"successio_parlat_carlos": true, "successio_parlat_andres": true,
		"successio_parlat_garcia": true, "successio_parlat_lider": true,
	}
	var carlos: String = String(registry.epilogue_full_body(&"carlos", all_heard))
	assert_contains(carlos, "quatre veus", "Escoltar tots els candidats ha de deixar petjada a l'epíleg")


func test_succession_ambient_conversations_and_villager_opinions() -> void:
	var raw := _load_json(DIALOGUE_DIR + "converses_npc.json")
	var convs: Array = raw.get("conversations", [])
	var succession_convs: Array = []
	for raw_c in convs:
		if raw_c is Dictionary and String((raw_c as Dictionary).get("id", "")).begins_with("successio_"):
			succession_convs.append(raw_c)
	assert_true(succession_convs.size() >= 6,
		"El Raso ha de tenir converses ambientals sobre la Successió")
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm)
	var director = load("res://scripts/npc_conversation_director.gd").new()
	track(director)
	var rumor: Dictionary = {}
	var pressa: Dictionary = {}
	for raw_c in succession_convs:
		var conv := raw_c as Dictionary
		if String(conv.get("id", "")) == "successio_rumor_carlos":
			rumor = conv
		elif String(conv.get("id", "")) == "successio_pressa":
			pressa = conv
	assert_false(rumor.is_empty(), "Falta el rumor de Carlos")
	assert_false(pressa.is_empty(), "Falta la conversa de pressa de termini")
	assert_false(bool(director.call("_conversation_condition_met", rumor, dm)),
		"Mentre l'Alcalde no ha marxat, les converses de Successió no han de sortir")
	dm.set_flag("alcalde_marxat", true)
	assert_true(bool(director.call("_conversation_condition_met", rumor, dm)),
		"Amb la Successió oberta, el rumor de Carlos ha de poder sortir")
	dm.set_flag("successio_alerta_3", true)
	assert_true(bool(director.call("_conversation_condition_met", pressa, dm)),
		"Els rumors de pressa han de sortir quan queden pocs dies")
	dm.set_flag("successio_resolta", true)
	assert_false(bool(director.call("_conversation_condition_met", rumor, dm)),
		"Un cop resolta la Successió, els rumors han de desaparèixer")
	for id in ["raso_vei", "raso_jove", "raso_treballador", "raso_pescador", "raso_saunquejador"]:
		var dlg := _load_json(DIALOGUE_DIR + String(id) + ".json")
		assert_true((dlg.get("nodes", {}) as Dictionary).has("successio_opina"),
			"%s ha de donar la seva opinió sobre els candidats" % id)
		assert_contains(_read_text(DIALOGUE_DIR + String(id) + ".json"), "Qui hauria de manar ara?",
			"%s ha de permetre preguntar qui hauria de manar" % id)


func test_onboarding_and_prompt_text_are_updated() -> void:
	var raw := _load_json(QUEST_PATH)
	var desc := String(raw.get("description", ""))
	for expected in ["Carlos", "Rector Andrés", "Doctor Garcia", "Javier", "set dies"]:
		assert_contains(desc, expected, "La descripció de Successió ha de presentar els candidats i el termini")
	var objectives: Variant = raw.get("objectives", [])
	if objectives is Array and (objectives as Array).size() > 0:
		var main_obj: Dictionary = (objectives[0] as Dictionary)
		assert_contains(String(main_obj.get("description", "")), "investiga els candidats",
			"El primer objectiu ha de convidar a investigar els candidats")
	var loading := _read_text("res://scripts/loading_screen.gd")
	assert_false(loading.contains("el compromís és irreversible"),
		"El consell de càrrega no pot dir que el compromís sigui irreversible")
	var screen := _read_text("res://scripts/quest_screen.gd")
	assert_contains(screen, "El poble aguanta", "El diari ha de mostrar els dies que queden")
	assert_false(screen.contains("⏳"), "El diari no ha de fer servir el rellotge de sorra")
	assert_contains(screen, "else:", "La pista contextual del diari només ha de sortir si no hi ha dies comptables")
	var hud_src := _read_text("res://scripts/hud.gd")
	assert_false(hud_src.contains("⏳"), "El HUD no ha de fer servir el rellotge de sorra")
	assert_contains(hud_src, "NOVA MISSIÓ: SUCCESSIÓ",
		"El HUD ha de presentar la Successió quan s'activa")


func test_hud_tracker_lists_path_objectives_after_commit() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var qm := tree.root.get_node_or_null("QuestManager")
	var dm := tree.root.get_node_or_null("DialogueManager")
	if qm == null or dm == null:
		skip("No hi ha QuestManager o DialogueManager al SceneTree")
		return
	var flags := [
		"successio_decidida", "successio_candidat", "successio_resolta",
		"assalt_ajuntament_en_curs", "vandalo_parlar_javier",
		"successio_intro_vista",
	]
	var old_flags := {}
	var had_flags := {}
	for flag in flags:
		had_flags[flag] = dm.flags.has(flag)
		old_flags[flag] = dm.get_flag(flag, false)
		dm.flags.erase(flag)
	qm.reset_quests()
	qm.load_quest_file(QUEST_PATH)
	qm.start_quest(&"successio")
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "vandalo")
	var old_first_mission := GameState.first_mission
	GameState.first_mission = false
	var hud: CanvasLayer = load("res://scripts/hud.gd").new()
	tree.root.add_child(hud)
	track(hud)
	hud._maybe_show_succession_intro()
	assert_true(bool(dm.get_flag("successio_intro_vista", false)),
		"El HUD ha de presentar la Successió un sol cop")
	assert_contains(hud._feedback.text, "NOVA MISSIÓ: SUCCESSIÓ",
		"El HUD ha de mostrar l'avís de nova missió de Successió")
	var queued_after_intro: int = int(hud._feedback_queue.size())
	hud._maybe_show_succession_intro()
	assert_eq(int(hud._feedback_queue.size()), queued_after_intro,
		"La presentació de Successió no s'ha de repetir")
	hud._refresh_quest_tracker()
	var text: String = hud._quest_label.text
	assert_contains(text, "Ajuda a escollir el successor de l'Alcalde",
		"El HUD ha de mantenir l'objectiu principal de la Successió")
	assert_contains(text, "Parla amb en Javier per atacar l'Ajuntament",
		"El HUD ha de mostrar el següent pas del camí triat")
	assert_contains(text, "Convenç el Doctor Garcia (opcional)",
		"El HUD ha de marcar l'objectiu opcional del camí de Javier")
	assert_eq(hud._quest_label.autowrap_mode, TextServer.AUTOWRAP_WORD_SMART,
		"El tracker ha d'ajustar línies per no eixamplar-se sobre els panells laterals")
	assert_true(hud._quest_label.get_parent() is VBoxContainer,
		"Els textos del tracker han de viure en una columna centrada")
	assert_true(hud._quest_box.custom_minimum_size.x <= 500.0,
		"La columna del tracker ha de cabre a la zona central del HUD")
	assert_true(hud._waypoint_label.get_parent() == hud._quest_box
		and hud._deadline_label.get_parent() == hud._quest_box,
		"El waypoint i el termini s'han de recol·locar sota el tracker si aquest creix")
	dm.set_flag("assalt_ajuntament_en_curs", true)
	hud._refresh_quest_tracker()
	text = hud._quest_label.text
	assert_contains(text, "Assalta l'Ajuntament amb en Javier",
		"En començar l'assalt el HUD ha de mostrar el pas següent")
	assert_false(text.contains("Parla amb en Javier per atacar l'Ajuntament"),
		"El pas ja complert no ha de quedar pendent al HUD")
	hud.visible = false
	tree.root.remove_child(hud)
	hud.free()
	GameState.first_mission = old_first_mission
	for flag in flags:
		if bool(had_flags[flag]):
			dm.set_flag(flag, old_flags[flag])
		else:
			dm.flags.erase(flag)
	qm.reset_quests()
	qm.load_quests()


func test_path_objectives_have_waypoints() -> void:
	var qm := _new_successio_manager()
	var dm := qm.dialogue_manager
	qm.start_quest(&"successio")
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "vandalo")
	var wp := QuestWaypoints.primary_for(&"successio", qm)
	assert_eq(String(wp.get("objective_id", "")), "vandalo_parlar_javier",
		"El waypoint principal ha d'apuntar al següent pas del camí triat")
	assert_eq(String(wp.get("label", "")), "Javier", "El waypoint ha de ser en Javier")
	for oid in ["carlos_parlar_sargento", "carlos_ordenar_assalt",
			"carlos_assaltar_camp", "carlos_tornar", "andres_parlar_pilar",
			"andres_acte", "andres_parlar_sargento", "andres_parlar_carlos",
			"andres_parlar_javier", "andres_convencer_garcia", "andres_tornar",
			"garcia_parlar_javier", "garcia_parlar_sargento",
			"garcia_parlar_carlos", "garcia_confirmar_javier", "garcia_tornar",
			"vandalo_parlar_javier", "vandalo_assaltar", "vandalo_tornar",
			"vandalo_convencer_garcia"]:
		var entry := QuestWaypoints.for_objective(&"successio", oid)
		assert_false(entry.is_empty(), "Falta el waypoint de %s" % oid)
		if not entry.is_empty():
			assert_true(QuestWaypoints.is_inside_map_bounds(entry),
				"El waypoint de %s ha de ser dins del mapa" % oid)


func test_quest_starts_on_alcalde_marxat_or_death_flag() -> void:
	var qm := _new_successio_manager()
	assert_false(qm.is_active(&"successio"), "No s'ha d'activar abans que l'Alcalde marxi o mori")
	qm.dialogue_manager.set_flag("alcalde_marxat", true)
	assert_true(qm.is_active(&"successio"),
		"El flag alcalde_marxat ha d'iniciar automàticament la Successió")
	var qm2 := _new_successio_manager()
	qm2.dialogue_manager.set_flag("alcalde_mort", true)
	assert_true(qm2.is_active(&"successio"),
		"La mort de l'Alcalde també ha d'iniciar la Successió")


func test_succession_hidden_from_diary_until_mayor_leaves_or_dies() -> void:
	var qm := _new_successio_manager()
	assert_true(qm.is_start_gated(&"successio"),
		"La Successió ha d'estar bloquejada mentre l'Alcalde no marxi o mori")
	assert_false(qm.is_quest_available_in_log(&"successio"),
		"No s'ha de llistar com a disponible abans del desencadenant")
	qm.dialogue_manager.set_flag("alcalde_sortida_pendent", true)
	assert_true(qm.is_start_gated(&"successio"),
		"La sortida pendent encara no és la marxa de l'Alcalde")
	qm.dialogue_manager.set_flag("alcalde_marxat", true)
	assert_true(qm.is_active(&"successio"), "En marxar l'Alcalde s'inicia la Successió")
	assert_false(qm.is_start_gated(&"successio"),
		"Un cop desencadenada ja no ha d'estar bloquejada")
	var screen_text := _read_text("res://scripts/quest_screen.gd")
	assert_contains(screen_text, "is_quest_available_in_log",
		"El diari ha de filtrar les missions bloquejades")


func test_optional_objectives_do_not_block_completion() -> void:
	var qm := _new_successio_manager()
	qm.start_quest(&"successio")
	qm.dialogue_manager.set_flag("successio_parlat_carlos", true)
	assert_false(qm.is_completed(&"successio"),
		"Parlar amb un candidat no ha de completar la missió")
	qm.dialogue_manager.set_flag("successio_decidida", true)
	assert_false(qm.objective_visible(&"successio", "parlar_garcia"),
		"Els objectius opcionals s'amaguen quan es pren la decisió")
	assert_true(qm.objective_visible(&"successio", "triar_successor"),
		"L'objectiu obligatori continua visible")
	qm.dialogue_manager.set_flag("govern_raso", "carlos")
	qm.dialogue_manager.set_flag("successio_resolta", true)
	assert_true(qm.is_completed(&"successio"),
		"En resoldre la successió la missió es completa encara que quedin opcionals pendents")


func test_reward_variants_give_the_correct_reward_per_candidate() -> void:
	var cases := [
		["carlos", "escopeta_rovell", "Carlos"],
		["andres", "sant_crist_del_raso", "Rector Andrés"],
		["garcia", "kit_primers_auxilis", "Doctor Garcia"],
		["vandalo", "bat_violencia", "Javier"],
	]
	for raw in cases:
		var case_data: Array = raw as Array
		var candidate := String(case_data[0])
		var item_id := StringName(String(case_data[1]))
		var expected_giver := String(case_data[2])
		var qm := _new_successio_manager()
		qm.start_quest(&"successio")
		qm.dialogue_manager.set_flag("govern_raso", candidate)
		qm.dialogue_manager.set_flag("successio_resolta", true)
		assert_true(qm.is_completed(&"successio"), "S'ha de completar amb %s" % candidate)
		assert_true(qm.has_pending_reward(&"successio"),
			"La recompensa de %s ha de quedar pendent de cobrar" % candidate)
		assert_eq(qm.reward_giver_name(&"successio"), expected_giver,
			"El pagador de %s ha de ser %s" % [candidate, expected_giver])
		assert_true(qm.claim_reward(&"successio"), "S'ha de poder cobrar la recompensa de %s" % candidate)
		assert_true(qm.game_state.inventory.count_of(item_id) >= 1,
			"La recompensa de %s ha de donar %s" % [candidate, item_id])
		assert_false(qm.claim_reward(&"successio"), "No s'ha de cobrar dues vegades")


func test_sant_crist_del_raso_is_a_unique_armor_in_slot_armor() -> void:
	var item := ItemDB.by_id(&"sant_crist_del_raso")
	assert_true(item != null, "Falta el Sant Crist del Raso a ItemDB")
	if item == null:
		return
	assert_eq(item.category, ItemDef.Category.ARMOR, "El Sant Crist ha de ser una armadura")
	assert_eq(item.effective_slot(), GameState.SLOT_ARMOR,
		"El Sant Crist ha d'ocupar la ranura SLOT_ARMOR")
	assert_true(item.insulating, "El Sant Crist ha de tenir aïllament elèctric")
	for dtype in Attribute.DAMAGE_TYPES:
		assert_true(Armor.effective_percent(item, dtype) > 0,
			"El Sant Crist ha de protegir de %s" % Attribute.display_name(dtype))
	assert_true(Armor.effective_percent(item, Attribute.ROVELL) > Armor.effective_percent(item, Attribute.PLOM),
		"El Sant Crist ha de protegir més del Rovell que del Plom")
	assert_true(ItemDB.by_id(&"kit_primers_auxilis") != null,
		"Els kits mèdics de la recompensa del Doctor han d'existir")


func test_sargento_route_and_javier_gate_text() -> void:
	var sargento := _load_json(DIALOGUE_DIR + "sargento.json")
	assert_true((sargento.get("nodes", {}) as Dictionary).has("sargento_carlos_mort"),
		"El Sargento ha de tenir una resposta si en Carlos és mort")
	var javier_text := _read_text(DIALOGUE_DIR + "vandal_lider.json")
	assert_contains(javier_text, "javier_refus",
		"Javier ha de refusar parlar de Successió abans que l'Alcalde marxi o mori")


func test_succession_dialogues_have_pitch_final_and_epilogue() -> void:
	var files := {
		"carlos": ["successio_carlos_victoria"],
		"capella": ["successio_andres_final_acte", "successio_andres_final_sincer",
			"successio_andres_proclama_sense_pilar"],
		"doctor_garcia": ["successio_garcia_final"],
		"vandal_lider": ["javier_victoria"],
	}
	for id in files.keys():
		var dlg := _load_json(DIALOGUE_DIR + String(id) + ".json")
		var nodes: Dictionary = dlg.get("nodes", {})
		assert_true(nodes.has("successio_pitch") or nodes.has("javier_pitch"),
			"%s ha de tenir una presentació de Successió" % id)
		for final_id in (files[id] as Array):
			assert_true(nodes.has(String(final_id)),
				"%s ha de tenir el node final %s" % [id, final_id])
			if not nodes.has(String(final_id)):
				continue
			var node: Dictionary = nodes[String(final_id)] as Dictionary
			var effects: Array = node.get("effects", [])
			var has_govern := false
			var has_complete := false
			var has_claim := false
			for raw in effects:
				if not (raw is Dictionary):
					continue
				var eff: Dictionary = raw as Dictionary
				if String(eff.get("flag", "")) == "govern_raso":
					has_govern = true
				if String(eff.get("complete_quest", "")) == "successio":
					has_complete = true
				if String(eff.get("claim_quest_reward", "")) == "successio":
					has_claim = true
			assert_true(has_govern, "%s ha de fixar govern_raso" % final_id)
			assert_true(has_complete, "%s ha de completar successio" % final_id)
			assert_true(has_claim, "%s ha de cobrar la recompensa pel diàleg" % final_id)
			var choices: Array = node.get("choices", [])
			var has_epilogue := false
			for raw_c in choices:
				if raw_c is Dictionary and String((raw_c as Dictionary).get("action", "")) == "epilogue":
					has_epilogue = true
			assert_true(has_epilogue, "%s ha de tancar amb l'epíleg" % final_id)


func test_pilar_sargento_and_vandal_guard_support_paths() -> void:
	var pilar := _load_json(DIALOGUE_DIR + "pilar.json")
	assert_true((pilar.get("nodes", {}) as Dictionary).has("successio_andres"),
		"La Pilar ha de poder donar suport al Rector Andrés")
	var sargento := _load_json(DIALOGUE_DIR + "sargento.json")
	var sargento_nodes: Dictionary = sargento.get("nodes", {})
	assert_true(sargento_nodes.has("sargento_carlos_si"),
		"El Sargento ha de poder jurar lleialtat a Carlos")
	var sargento_effects: Array = (sargento_nodes.get("sargento_carlos_si", {}) as Dictionary).get("effects", [])
	var sets_loyalty := false
	for raw_eff in sargento_effects:
		if raw_eff is Dictionary and String((raw_eff as Dictionary).get("flag", "")) == "successio_carlos_sargento":
			sets_loyalty = true
	assert_true(sets_loyalty, "El node ha de marcar el flag de lleialtat")
	var guard := _load_json(DIALOGUE_DIR + "vandal_guarda.json")
	var guard_nodes: Dictionary = guard.get("nodes", {})
	assert_true(guard_nodes.has("pitch"), "El vigilant ha de poder donar permís de pas")
	assert_contains(_read_text(DIALOGUE_DIR + "vandal_guarda.json"), "camp_permis_pas",
		"El vigilant ha d'obrir la porta amb camp_permis_pas")
	var javier := _load_json(DIALOGUE_DIR + "vandal_lider.json")
	var javier_nodes: Dictionary = javier.get("nodes", {})
	assert_true(javier_nodes.has("javier_esperar_nit"), "Javier ha d'esperar la nit per a l'assalt")
	var esperar_choices: Array = (javier_nodes.get("javier_esperar_nit", {}) as Dictionary).get("choices", [])
	var has_set_time := false
	for raw_choice in esperar_choices:
		if raw_choice is Dictionary:
			for raw_eff in (raw_choice as Dictionary).get("effects", []):
				if raw_eff is Dictionary and (raw_eff as Dictionary).has("set_time"):
					has_set_time = true
	assert_true(has_set_time, "Javier ha de poder fer que es faci fosc")
	assert_contains(_read_text(DIALOGUE_DIR + "vandal_lider.json"), "assalt_ajuntament_en_curs",
		"Javier ha d'activar l'assalt de l'ajuntament")


func test_night_condition_and_set_time_effect() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm)
	tree.root.add_child(dm)
	var clock: Node = tree.root.get_node_or_null("DayNight")
	if clock == null:
		tree.root.remove_child(dm)
		skip("No hi ha DayNight al SceneTree")
		return
	var old_hour := float(clock.get("time_of_day"))
	var old_day := int(clock.get("day"))
	clock.call("set_time", 12.0)
	assert_false(dm._eval_condition({"night": true}), "A migdia la condició night ha de ser falsa")
	assert_true(dm._eval_condition({"night": false}), "A migdia night:false ha de ser certa")
	clock.call("set_time", 22.0)
	assert_true(dm._eval_condition({"night": true}), "De nit la condició night ha de ser certa")
	dm._apply_effects([{"set_time": 21.0}])
	assert_true(absf(float(clock.get("time_of_day")) - 21.0) < 0.01,
		"L'efecte set_time ha de fixar l'hora del dia")
	clock.set("day", old_day)
	clock.call("set_time", old_hour)
	tree.root.remove_child(dm)
	dm.queue_free()


func test_epilogue_action_emits_signal_and_registry_has_four_endings() -> void:
	var registry = load(SUCCESSION_REGISTRY)
	assert_true(registry != null, "succession_registry.gd ha de carregar")
	if registry == null:
		return
	for candidate in [&"carlos", &"andres", &"garcia", &"vandalo"]:
		assert_true(String(registry.epilogue_title(candidate)) != "",
			"Falta el títol de l'epíleg de %s" % candidate)
		assert_true(String(registry.epilogue_body(candidate)) != "",
			"Falta el text de l'epíleg de %s" % candidate)
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm)
	var got: Array = []
	dm.epilogue_requested.connect(func(id): got.append(id))
	dm._handle_action("epilogue", {"epilogue": "carlos"})
	assert_eq(got.size(), 1, "L'acció epilogue ha d'emetre el senyal")
	if got.size() == 1:
		assert_eq(String(got[0]), "carlos", "L'epíleg emès ha de ser l'indicat")


func test_andres_rename_and_decade_canon_are_applied() -> void:
	var capella := _load_json(DIALOGUE_DIR + "capella.json")
	assert_eq(String(capella.get("display_name", "")), "Rector Andrés",
		"El capellà s'ha de dir Rector Andrés")
	var capella_text := _read_text(DIALOGUE_DIR + "capella.json")
	assert_false(capella_text.contains("Andreu"), "No ha de quedar cap «Andreu» a capella.json")
	assert_false(_read_text(DIALOGUE_DIR + "pilar.json").contains("Andreu"),
		"La Pilar ha de dir Andrés")
	assert_contains(_read_text("res://scripts/esglesia_spawner.gd"), "Rector Andrés",
		"El spawner ha de dir Andrés")
	var doctor := _load_json(DIALOGUE_DIR + "doctor_garcia.json")
	var historia := String(((doctor.get("nodes", {}) as Dictionary).get("historia", {}) as Dictionary).get("text", ""))
	assert_contains(historia, "deu anys", "La història del Doctor Garcia ha d'ubicar l'Alcalde fa deu anys")
	assert_false(historia.contains("quantes dècades"),
		"La història del Doctor Garcia no ha de dir «quantes dècades»")
	var guide := _read_text("res://documentation/FIB/Guia de diàlegs i lore.md")
	assert_contains(guide, "deu anys", "La guia de lore ha de recollir la cronologia de deu anys")


func test_flag_quest_does_not_restart_when_another_flag_changes() -> void:
	var qm := _new_successio_manager()
	qm.dialogue_manager.set_flag("alcalde_marxat", true)
	assert_true(qm.is_active(&"successio"), "La Successió s'ha d'iniciar amb alcalde_marxat")
	qm.clear_active_quest()
	assert_eq(qm.get_active_quest(), &"", "El jugador pot deixar de seguir la Successió")
	qm.dialogue_manager.set_flag("flag_qualsevol", true)
	assert_eq(qm.get_active_quest(), &"",
		"Un flag no relacionat no ha de tornar a seguir la Successió")


func test_carlos_death_allows_switching_candidate_and_alcalde_corpse_persists() -> void:
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm)
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "carlos")
	dm.set_flag("carlos_mort", true)
	for id in [&"capella", &"doctor_garcia", &"vandal_lider"]:
		assert_true(dm.start_dialogue(id, ""), "S'ha de poder obrir el diàleg de %s" % id)
		var expected := "successio_pitch" if id != &"vandal_lider" else "javier_pitch"
		assert_eq(dm.current_node_id, expected,
			"Si Carlos és mort, %s ha de tornar a oferir el seu camí" % id)
		dm.end_dialogue()
	dm.end_dialogue()
	var spawner_text := _read_text("res://scripts/ajuntament_spawner.gd")
	assert_contains(spawner_text, "carlos_mort", "La mort d'en Carlos ha de quedar registrada")
	assert_contains(spawner_text, "dead_record.is_empty()",
		"El cadàver de l'Alcalde s'ha de reconstruir encara que hagi marxat")
	var dm2: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm2)
	dm2.set_flag("alcalde_marxat", true)
	dm2.set_flag("successio_decidida", true)
	dm2.set_flag("successio_candidat", "carlos")
	dm2.set_flag("carlos_mort", true)
	dm2.set_flag("assalt_camp_guanyat", true)
	assert_true(dm2.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de carregar el diàleg")
	assert_eq(dm2.current_node_id, "successio_garcia_sense_vandals",
		"Si el camp ja ha estat destruït, el Doctor Garcia no ha d'acceptar la treva")
	dm2.end_dialogue()


func test_javier_refuses_before_mission_and_sargento_pitch_ignores_old_fight() -> void:
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm)
	assert_true(dm.start_dialogue(&"vandal_lider", ""), "Javier ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "javier_refus",
		"Abans que l'Alcalde marxi, Javier no ha de oferir la missió")
	dm.end_dialogue()
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "carlos")
	dm.set_flag("sargento_enfrontat", true)
	dm.set_flag("alcalde_atacat", true)
	assert_true(dm.start_dialogue(&"sargento", ""), "El Sargento ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "sargento_carlos_pitch",
		"El camí de Carlos no s'ha de bloquejar per haver-se enfrontat abans al Sargento")
	dm.end_dialogue()


func test_other_candidates_do_not_know_the_commitment() -> void:
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm)
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "vandalo")
	for id in [&"carlos", &"capella"]:
		assert_true(dm.start_dialogue(id, ""), "S'ha de poder parlar amb %s" % id)
		assert_eq(dm.current_node_id, "successio_pitch",
			"%s no ha de saber que t'has compromès amb Javier: ha d'oferir el seu camí" % id)
		dm.end_dialogue()
	dm.set_flag("successio_candidat", "carlos")
	for id in [&"capella", &"doctor_garcia"]:
		assert_true(dm.start_dialogue(id, ""), "S'ha de poder parlar amb %s" % id)
		assert_eq(dm.current_node_id, "successio_pitch",
			"%s no ha de saber que t'has compromès amb Carlos" % id)
		dm.end_dialogue()
	assert_true(dm.start_dialogue(&"vandal_lider", ""), "S'ha de poder parlar amb Javier")
	assert_eq(dm.current_node_id, "javier_pitch",
		"Javier no ha de saber que t'has compromès amb Carlos si encara no li has demanat res")
	dm.end_dialogue()


func test_candidate_can_be_switched_and_pitches_have_deep_topics() -> void:
	var qm := _new_successio_manager()
	var dm := qm.dialogue_manager
	qm.start_quest(&"successio")
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "vandalo")
	assert_true(_visible_pending_ids(qm).has("vandalo_parlar_javier"),
		"De sortida el camí actiu és el de Javier")
	assert_true(dm.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_pitch",
		"Carlos ha d'oferir el seu camí encara que hagis triat Javier")
	while dm.has_pending_paragraphs():
		dm.advance()
	var choices := dm.get_available_choices()
	var commit_index := -1
	for i in range(choices.size()):
		var label := String((choices[i] as Dictionary).get("label", ""))
		if label.begins_with("T'ajudaré a manar."):
			commit_index = i
			break
	assert_true(commit_index >= 0, "Carlos ha de mantenir l'opció de comprometre's-hi")
	if commit_index >= 0:
		dm.select_choice(commit_index)
	assert_eq(dm.current_node_id, "successio_carlos_encarrec",
		"Acceptar el camí de Carlos ha d'activar el seu encàrrec")
	assert_eq(String(dm.get_flag("successio_candidat", "")), "carlos",
		"El compromís es pot canviar de candidat mentre no es resolgui la Successió")
	var pending := _visible_pending_ids(qm)
	assert_true(pending.has("carlos_parlar_sargento"),
		"En canviar a Carlos han de sortir els objectius del seu camí")
	assert_false(pending.has("vandalo_parlar_javier"),
		"Els objectius del camí anterior s'amaguen")
	dm.end_dialogue()
	var expected_nodes := {
		"carlos": ["successio_carlos_hub", "successio_carlos_sistema",
			"successio_carlos_vandals", "successio_carlos_rendicio",
			"successio_carlos_disidents", "successio_carlos_dictadura",
			"successio_carlos_hereu", "successio_carlos_altres",
			"successio_carlos_confianca"],
		"capella": ["successio_andres_hub", "successio_andres_programa",
			"successio_andres_normes", "successio_andres_disidents",
			"successio_andres_vandals", "successio_andres_altres",
			"successio_andres_ajuda", "successio_andres_confianca"],
		"doctor_garcia": ["successio_garcia_hub", "successio_garcia_programa",
			"successio_garcia_regles", "successio_garcia_disidents",
			"successio_garcia_vandals", "successio_garcia_carlos",
			"successio_garcia_andres", "successio_garcia_confianca"],
		"vandal_lider": ["javier_hub", "javier_sistema", "javier_poble",
			"javier_vandals", "javier_doctor", "javier_confianca",
			"javier_passat"],
	}
	for id in expected_nodes.keys():
		var dlg := _load_json(DIALOGUE_DIR + String(id) + ".json")
		var nodes: Dictionary = dlg.get("nodes", {})
		for node_id in (expected_nodes[id] as Array):
			assert_true(nodes.has(String(node_id)),
				"%s ha de tenir la branca de conversa %s" % [id, node_id])
		var pitch_id := "javier_pitch" if String(id) == "vandal_lider" else "successio_pitch"
		var pitch: Dictionary = nodes.get(pitch_id, {}) as Dictionary
		var pitch_choices: Array = pitch.get("choices", [])
		assert_true(pitch_choices.size() >= 5,
			"%s ha de permetre explorar diverses preguntes abans de decidir" % id)
	for extra in [
		["pilar", "successio_andres_perque"],
		["sargento", "sargento_carlos_perque"],
		["sargento", "sargento_garcia_truca"],
		["sargento", "sargento_garcia_si"],
		["sargento", "sargento_garcia_fet"],
		["vandal_guarda", "javier_perque"],
		["doctor_garcia", "garcia_suport_perque"],
		["doctor_garcia", "garcia_suport_treva"],
		["capella", "successio_andres_acte"],
		["capella", "successio_andres_final_acte"],
		["capella", "successio_andres_final_sincer"],
		["vandal_lider", "javier_espera_sargento"],
		["vandal_lider", "javier_confirmar_treva"],
	]:
		var dlg2 := _load_json(DIALOGUE_DIR + String(extra[0]) + ".json")
		assert_true((dlg2.get("nodes", {}) as Dictionary).has(String(extra[1])),
			"Falta la branca de perspectiva %s a %s" % [extra[1], extra[0]])


func test_garcia_refuses_leadership_when_vandals_are_gone() -> void:
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm)
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "carlos")
	dm.set_flag("successio_carlos_sargento", true)
	dm.set_flag("assalt_camp_guanyat", true)
	assert_true(dm.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_garcia_sense_vandals",
		"Si el camp ja ha caigut, el Doctor Garcia ha de dir que no pot ser el líder")
	_advance_dialogue(dm)
	for raw in dm.get_available_choices():
		assert_false(String((raw as Dictionary).get("label", "")).contains("Compromís"),
			"No ha d'oferir el compromís si el camí ja no és viable")
	dm.end_dialogue()
	dm.set_flag("successio_candidat", "")
	dm.set_flag("successio_decidida", false)
	dm.set_flag("javier_mort", true)
	assert_true(dm.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de tornar a carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_garcia_sense_vandals",
		"Amb Javier mort, el Doctor Garcia també ha de rebutjar ser el líder encara que no hi hagi compromís actiu")


func test_recommitting_carlos_resumes_his_path() -> void:
	var qm := _new_successio_manager()
	var dm := qm.dialogue_manager
	qm.start_quest(&"successio")
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "andres")
	dm.set_flag("successio_carlos_sargento", true)
	dm.set_flag("assalt_camp_guanyat", true)
	dm.set_flag("javier_mort", true)
	assert_true(dm.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_pitch", "Carlos ha de tornar a oferir el seu camí")
	assert_true(_select_choice_with_prefix(dm, "T'ajudaré a manar."),
		"Carlos ha de mantenir l'opció de comprometre-hi's")
	assert_eq(dm.current_node_id, "successio_carlos_victoria",
		"Amb el camp ja destruït, el compromís ha de portar directament a la victòria")
	assert_true(bool(dm.get_flag("successio_resolta", false)),
		"Reprendre el camí de Carlos ha de resoldre la Successió")
	dm.end_dialogue()
	var qm2 := _new_successio_manager()
	var dm2 := qm2.dialogue_manager
	qm2.start_quest(&"successio")
	dm2.set_flag("alcalde_marxat", true)
	dm2.set_flag("successio_decidida", true)
	dm2.set_flag("successio_candidat", "andres")
	dm2.set_flag("successio_carlos_sargento", true)
	assert_true(dm2.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_eq(dm2.current_node_id, "successio_pitch", "Carlos ha de tornar a oferir el seu camí")
	assert_true(_select_choice_with_prefix(dm2, "T'ajudaré a manar."),
		"Carlos ha de mantenir l'opció de comprometre-hi's")
	assert_eq(dm2.current_node_id, "successio_carlos_ordre",
		"Amb el Sargento ja convençut no ha de tornar a ordenar parlar-hi des de zero")
	var pending := _visible_pending_ids(qm2)
	assert_true(pending.has("carlos_ordenar_assalt"),
		"El compromís ha de reprendre el pas pendent de donar l'ordre d'assalt")
	assert_false(pending.has("carlos_parlar_sargento"),
		"L'objectiu del Sargento ja no ha de quedar pendent")
	dm2.end_dialogue()


func test_recommitting_garcia_resumes_negotiation_stages() -> void:
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm)
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "andres")
	dm.set_flag("successio_garcia_proposta", true)
	dm.set_flag("successio_garcia_negociacio", true)
	dm.set_flag("successio_garcia_sargento", true)
	assert_true(dm.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_pitch", "El Doctor ha de tornar a oferir el seu camí")
	assert_true(_select_choice_with_prefix(dm, "T'ajudaré a aconseguir la pau."),
		"El Doctor ha de mantenir l'opció de comprometre-hi's")
	assert_eq(dm.current_node_id, "successio_garcia_pendent_guardia",
		"Amb la negociació oberta no ha de repetir l'encàrrec inicial")
	dm.end_dialogue()
	dm.set_flag("successio_candidat", "andres")
	dm.set_flag("successio_garcia_carlos", true)
	assert_true(dm.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_pitch", "El Doctor ha de tornar a oferir el seu camí")
	assert_true(_select_choice_with_prefix(dm, "T'ajudaré a aconseguir la pau."),
		"El Doctor ha de mantenir l'opció de comprometre-hi's")
	assert_eq(dm.current_node_id, "successio_garcia_pendent_javier",
		"Amb la guàrdia lligada ha de recordar tancar la treva amb Javier")
	dm.end_dialogue()
	assert_true(dm.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_garcia_pendent_javier",
		"Tornar a parlar amb el Doctor ja compromès també ha de reprendre l'etapa")
	dm.end_dialogue()
	dm.set_flag("successio_candidat", "andres")
	dm.set_flag("successio_garcia_treva", true)
	assert_true(dm.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_pitch", "El Doctor ha de tornar a oferir el seu camí")
	assert_true(_select_choice_with_prefix(dm, "T'ajudaré a aconseguir la pau."),
		"El Doctor ha de mantenir l'opció de comprometre-hi's")
	assert_eq(dm.current_node_id, "successio_garcia_final",
		"Amb la treva tancada, el compromís ha de portar directament al final")
	dm.end_dialogue()


func test_recommitting_andres_resumes_his_path() -> void:
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm)
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "carlos")
	dm.set_flag("successio_andres_congregacio", true)
	assert_true(dm.start_dialogue(&"capella", ""), "El Rector ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_pitch", "El Rector ha de tornar a oferir el seu camí")
	assert_true(_select_choice_with_prefix(dm, "Penso que el que cal al Raso és més fe."),
		"El Rector ha de mantenir l'opció de comprometre-hi's")
	assert_eq(dm.current_node_id, "successio_andres_acte",
		"Amb la Pilar convençuda ha de reprendre l'acte de la congregació")
	dm.end_dialogue()
	dm.set_flag("successio_candidat", "carlos")
	dm.set_flag("successio_andres_acte_fet", true)
	assert_true(dm.start_dialogue(&"capella", ""), "El Rector ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_pitch", "El Rector ha de tornar a oferir el seu camí")
	assert_true(_select_choice_with_prefix(dm, "Penso que el que cal al Raso és més fe."),
		"El Rector ha de mantenir l'opció de comprometre-hi's")
	assert_eq(dm.current_node_id, "successio_andres_repte",
		"Amb l'acte públic fet ha de reprendre el repte de la guàrdia i el camp")
	dm.end_dialogue()
	dm.set_flag("successio_candidat", "carlos")
	dm.set_flag("pilar_morta", true)
	dm.set_flag("successio_andres_congregacio", false)
	dm.set_flag("successio_andres_acte_fet", false)
	assert_true(dm.start_dialogue(&"capella", ""), "El Rector ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_pitch", "El Rector ha de tornar a oferir el seu camí")
	assert_true(_select_choice_with_prefix(dm, "Penso que el que cal al Raso és més fe."),
		"El Rector ha de mantenir l'opció de comprometre-hi's")
	assert_eq(dm.current_node_id, "successio_andres_sense_pilar",
		"Sense la Pilar ha de reprendre el camí directe amb la congregació")
	dm.end_dialogue()


func test_recommitting_javier_resumes_his_path() -> void:
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm)
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "carlos")
	dm.set_flag("carlos_mort", true)
	dm.set_flag("successio_garcia_suport_vandals", true)
	assert_true(dm.start_dialogue(&"vandal_lider", ""), "Javier ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "javier_pitch", "Javier ha de tornar a oferir el seu camí")
	assert_true(_select_choice_with_prefix(dm, "T'ajudaré a prendre El Raso."),
		"Javier ha de mantenir l'opció de comprometre-hi's")
	assert_true(dm.current_node_id in ["javier_esperar_nit", "javier_assalt_preparat"],
		"Amb el suport del Doctor ja aconseguit no ha de repetir l'encàrrec inicial")
	dm.end_dialogue()
	dm.set_flag("successio_candidat", "carlos")
	dm.set_flag("successio_garcia_suport_vandals", false)
	dm.set_flag("assalt_ajuntament_guanyat", false)
	assert_true(dm.start_dialogue(&"vandal_lider", ""), "Javier ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "javier_pitch", "Javier ha de tornar a oferir el seu camí")
	assert_true(_select_choice_with_prefix(dm, "T'ajudaré a prendre El Raso."),
		"Javier ha de mantenir l'opció de comprometre-hi's")
	assert_eq(dm.current_node_id, "javier_encarrec",
		"Sense cap progrés previ, el compromís ha de començar per l'encàrrec inicial")
	dm.end_dialogue()


func test_succession_deadline_is_seven_days() -> void:
	var raw := _load_json(QUEST_PATH)
	assert_eq(int(raw.get("deadline_days", 0)), 7,
		"La Successió ha de caducar al cap de set dies")


func test_timeout_fails_mission_and_triggers_carlos_automatic_ending() -> void:
	var qm := _new_successio_manager()
	var clock := FakeClock.new()
	track(clock)
	qm.clock = clock
	var epilogues: Array = []
	qm.dialogue_manager.epilogue_requested.connect(func(id): epilogues.append(String(id)))
	assert_true(qm.start_quest(&"successio"), "La Successió s'ha d'iniciar")
	assert_true(qm.deadline_hours(&"successio") > 0.0, "En iniciar-se s'ha d'armar el termini de set dies")
	# 7 dies després de l'inici (8:00 + 168 h = 176 h).
	qm.check_deadlines(176.0)
	assert_true(qm.is_failed(&"successio"), "El termini vençut ha de fer fracassar la Successió")
	assert_false(qm.has_pending_reward(&"successio"), "No hi ha d'haver cap recompensa pendent")
	assert_true(qm.dialogue_manager.get_flag("govern_raso") == "carlos",
		"El final automàtic ha de deixar en Carlos com a líder")
	assert_true(bool(qm.dialogue_manager.get_flag("javier_mort", false)),
		"Els Vàndalos han de quedar morts")
	assert_true(bool(qm.dialogue_manager.get_flag("assalt_camp_guanyat", false)),
		"El camp dels Vàndalos ha de quedar destruït")
	assert_eq(String(qm.dialogue_manager.get_flag("successio_final", "")), "carlos_auto",
		"El final automàtic ha de quedar registrat")
	assert_false(bool(qm.dialogue_manager.get_flag("anarquia_raso", false)),
		"Amb en Carlos viu no hi ha d'haver anarquia")
	assert_true(epilogues.has("carlos_auto"), "S'ha de mostrar l'epíleg automàtic d'en Carlos")
	assert_eq(qm.game_state.inventory.count_of(&"escopeta_rovell"), 0,
		"El jugador no ha de rebre cap recompensa si deixa caducar la Successió")


func test_timeout_with_carlos_dead_triggers_anarchy() -> void:
	var qm := _new_successio_manager()
	var epilogues: Array = []
	qm.dialogue_manager.epilogue_requested.connect(func(id): epilogues.append(String(id)))
	qm.start_quest(&"successio")
	qm.dialogue_manager.set_flag("carlos_mort", true)
	qm._expire_quest(&"successio")
	assert_true(qm.is_failed(&"successio"), "La Successió ha de fracassar")
	assert_true(bool(qm.dialogue_manager.get_flag("anarquia_raso", false)),
		"Si en Carlos és mort, el termini vençut ha de deixar El Raso en anarquia")
	assert_true(epilogues.has("anarquia"), "S'ha de mostrar l'epíleg d'anarquia")
	assert_eq(qm.game_state.inventory.count_of(&"bat_violencia"), 0,
		"L'anarquia no dona recompenses")


func test_all_four_candidates_dead_fails_mission_and_starts_anarchy() -> void:
	var qm := _new_successio_manager()
	var epilogues: Array = []
	qm.dialogue_manager.epilogue_requested.connect(func(id): epilogues.append(String(id)))
	qm.start_quest(&"successio")
	qm.dialogue_manager.set_flag("carlos_mort", true)
	qm.dialogue_manager.set_flag("andres_mort", true)
	qm.dialogue_manager.set_flag("garcia_mort", true)
	assert_true(qm.is_active(&"successio"), "Amb tres candidats morts encara hi ha Successió")
	assert_false(bool(qm.dialogue_manager.get_flag("anarquia_raso", false)),
		"No hi ha d'haver anarquia fins que moren tots quatre")
	qm.dialogue_manager.set_flag("javier_mort", true)
	assert_true(qm.is_failed(&"successio"), "Amb tots quatre morts la Successió ha de fracassar")
	assert_true(bool(qm.dialogue_manager.get_flag("anarquia_raso", false)),
		"Amb tots quatre morts El Raso ha de caure en anarquia")
	assert_eq(String(qm.dialogue_manager.get_flag("govern_raso", "")), "",
		"No hi ha d'haver cap govern amb l'anarquia")
	assert_true(epilogues.has("anarquia"), "S'ha de mostrar l'epíleg d'anarquia")
	assert_eq(qm.game_state.inventory.count_of(&"sant_crist_del_raso"), 0,
		"L'anarquia no dona recompenses")


## La Successió no pot quedar oberta si ja no la pot guanyar ningú.
func test_succession_closes_when_nobody_can_win() -> void:
	var cases := [
		# En Garcia és viu, però la treva necessita en Javier.
		["carlos_mort", "andres_mort", "javier_mort"],
		["successio_andres_carlos_exiliat", "andres_mort", "javier_mort"],
		["successio_andres_carlos_exiliat", "andres_mort", "garcia_mort", "javier_mort"],
	]
	for flags in cases:
		var qm := _new_successio_manager()
		var epilogues: Array = []
		qm.dialogue_manager.epilogue_requested.connect(func(id): epilogues.append(String(id)))
		qm.start_quest(&"successio")
		for i in range(flags.size()):
			assert_true(qm.is_active(&"successio"), "Encara queda algun candidat")
			qm.dialogue_manager.set_flag(flags[i], true)
		assert_true(qm.is_failed(&"successio"), "Sense candidats s'ha de tancar: %s" % [flags])
		assert_true(epilogues.has("anarquia"))
		# Si ja no hi eren quan comença, tampoc no es pot obrir.
		var late := _new_successio_manager()
		for flag in flags:
			late.dialogue_manager.set_flag(flag, true)
		late.start_quest(&"successio")
		assert_true(late.is_failed(&"successio"))


func test_exiled_carlos_cannot_take_power_on_timeout() -> void:
	var qm := _new_successio_manager()
	qm.start_quest(&"successio")
	qm.dialogue_manager.set_flag("successio_andres_carlos_exiliat", true)
	qm._expire_quest(&"successio")
	assert_eq(String(qm.dialogue_manager.get_flag("govern_raso", "")), "")
	assert_true(bool(qm.dialogue_manager.get_flag("anarquia_raso", false)))


## Amb en Carlos a l'exili i el Rector mort, la treva del Doctor s'ha de poder
## tancar sense la paraula d'en Carlos.
func test_garcia_path_works_with_carlos_exiled() -> void:
	for sargento_dead in [false, true]:
		var qm := _new_successio_manager()
		var dm := qm.dialogue_manager
		qm.start_quest(&"successio")
		for flag in ["alcalde_marxat", "successio_andres_carlos_exiliat", "andres_mort",
				"successio_decidida", "successio_garcia_proposta", "successio_garcia_negociacio"]:
			dm.set_flag(flag, true)
		dm.set_flag("successio_decidida", true)
		dm.set_flag("successio_candidat", "garcia")
		dm.set_flag("sargento_mort" if sargento_dead else "successio_garcia_sargento", true)
		var pending := _visible_pending_ids(qm)
		assert_false(pending.has("garcia_parlar_carlos"), "En Carlos ja no hi és")
		assert_true(pending.has("garcia_confirmar_javier"))
		assert_true(dm.start_dialogue(&"vandal_lider", ""))
		assert_true(_select_choice_with_prefix(dm, "Tancar la treva."),
			"En Javier ha de poder tancar la treva (node %s)" % dm.current_node_id)
		dm.end_dialogue()


func test_garcia_path_handles_sargento_death_without_blocking() -> void:
	var qm := _new_successio_manager()
	var dm := qm.dialogue_manager
	qm.start_quest(&"successio")
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "garcia")
	dm.set_flag("successio_garcia_proposta", true)
	dm.set_flag("successio_garcia_negociacio", true)
	dm.set_flag("sargento_mort", true)
	var pending := _visible_pending_ids(qm)
	assert_false(pending.has("garcia_parlar_sargento"),
		"Si el Sargento és mort no s'ha de demanar parlar-hi")
	assert_true(pending.has("garcia_parlar_carlos"),
		"Si el Sargento és mort, en Carlos ha de respondre per la guàrdia")
	assert_false(pending.has("garcia_confirmar_javier"),
		"Sense la paraula de la guàrdia, Javier no ha de tancar la treva")
	assert_true(dm.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_garcia_carlos_sense_sargento",
		"Carlos ha de rebre el jugador com a cap de la guàrdia sense Sargento")
	assert_true(_select_choice_with_prefix(dm, "La guàrdia conservarà les armes"),
		"Carlos ha de poder acceptar el consell amb una oferta clara")
	assert_eq(dm.current_node_id, "successio_garcia_carlos_si",
		"Carlos ha d'acceptar el consell")
	assert_true(bool(dm.get_flag("successio_garcia_carlos", false)),
		"L'acceptació de Carlos ha de quedar registrada")
	dm.end_dialogue()
	pending = _visible_pending_ids(qm)
	assert_true(pending.has("garcia_confirmar_javier"),
		"Amb la guàrdia lligada al consell, Javier ha de poder tancar la treva")
	assert_true(dm.start_dialogue(&"vandal_lider", ""), "Javier ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "javier_confirmar_treva_sense_sargento",
		"Javier ha d'acceptar la treva sense el Sargento però amb Carlos")
	assert_true(_select_choice_with_prefix(dm, "Tancar la treva."),
		"Javier ha de poder tancar la treva igualment")
	assert_true(bool(dm.get_flag("successio_garcia_treva", false)),
		"La treva ha de quedar tancada sense el Sargento")
	dm.end_dialogue()
	# Sense Sargento ni Carlos, la guàrdia queda descabellada
	var qm2 := _new_successio_manager()
	var dm2 := qm2.dialogue_manager
	qm2.start_quest(&"successio")
	dm2.set_flag("alcalde_marxat", true)
	dm2.set_flag("successio_decidida", true)
	dm2.set_flag("successio_candidat", "garcia")
	dm2.set_flag("successio_garcia_proposta", true)
	dm2.set_flag("successio_garcia_negociacio", true)
	dm2.set_flag("sargento_mort", true)
	dm2.set_flag("carlos_mort", true)
	pending = _visible_pending_ids(qm2)
	assert_true(pending.has("garcia_confirmar_javier"),
		"Amb Sargento i Carlos morts, Javier ha de poder tancar la treva directament")
	assert_true(dm2.start_dialogue(&"vandal_lider", ""), "Javier ha de carregar el diàleg")
	assert_eq(dm2.current_node_id, "javier_confirmar_treva_sols",
		"Javier ha de reconèixer que no queda cap amo a la guàrdia")
	assert_true(_select_choice_with_prefix(dm2, "Tancar la treva."),
		"Javier ha de poder tancar la treva amb la guàrdia descabellada")
	assert_true(bool(dm2.get_flag("successio_garcia_treva", false)),
		"La treva ha de quedar tancada amb Sargento i Carlos morts")
	dm2.end_dialogue()


func test_dead_helper_paths_have_alternatives() -> void:
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm)
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "carlos")
	dm.set_flag("sargento_mort", true)
	assert_true(dm.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_carlos_sense_sargento",
		"Si el Sargento és mort, Carlos ha de poder continuar el camí igualment")
	dm.end_dialogue()
	dm.set_flag("successio_candidat", "andres")
	dm.set_flag("pilar_morta", true)
	assert_true(dm.start_dialogue(&"capella", ""), "El Rector ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_andres_sense_pilar",
		"Si la Pilar és morta, el Rector ha de poder continuar el camí igualment")
	dm.end_dialogue()
	var registry = load(SUCCESSION_REGISTRY)
	assert_true(String(registry.epilogue_title(&"carlos_auto")) != "",
		"Falta l'epíleg automàtic de Carlos")
	assert_true(String(registry.epilogue_title(&"anarquia")) != "",
		"Falta l'epíleg d'anarquia")


func test_npc_persistence_restores_corpse_only_in_death_scene() -> void:
	var persistence = load("res://scripts/npc_persistence.gd")
	assert_true(persistence != null, "npc_persistence.gd ha de carregar")
	if persistence == null:
		return
	var gs: GameState = load("res://scripts/game_state.gd").new()
	track(gs)
	gs.dead_enemies["test_pid"] = {
		"position": Vector3(1.5, 2.0, 3.5),
		"yaw": 1.25,
		"scene": "res://scenes/raso.tscn",
	}
	var npc := NPC.new()
	track(npc)
	npc.persistent_id = &"test_pid"
	npc.position = Vector3.ZERO
	assert_eq(persistence.apply(npc, gs, "res://scenes/raso.tscn"), "corpse",
		"A l'escena on ha mort, l'NPC s'ha de reconstruir com a cadàver")
	assert_true(npc.spawn_as_corpse, "Ha de quedar marcat com a cadàver persistent")
	assert_true(npc.position.distance_to(Vector3(1.5, 2.0, 3.5)) < 0.01,
		"El cadàver ha de recuperar la posició de mort")
	assert_true(absf(npc.rotation.y - 1.25) < 0.01, "El cadàver ha de recuperar el gir")
	var other := NPC.new()
	track(other)
	other.persistent_id = &"test_pid"
	assert_eq(persistence.apply(other, gs, "res://scenes/esglesia.tscn"), "absent",
		"En una altra escena la mateixa persona no ha de sortir ni viva ni com a cadàver")
	assert_false(other.spawn_as_corpse, "No s'ha de marcar com a cadàver en una altra escena")
	var fresh := NPC.new()
	track(fresh)
	fresh.persistent_id = &"test_viu"
	assert_eq(persistence.apply(fresh, gs, "res://scenes/raso.tscn"), "alive",
		"Un NPC sense registre de mort s'ha de crear viu")
	npc.free()
	other.free()
	fresh.free()


func test_key_succession_npcs_have_persistent_death_flags() -> void:
	var checks := [
		["res://scripts/ajuntament_spawner.gd", "carlos_mort"],
		["res://scripts/esglesia_spawner.gd", "andres_mort"],
		["res://scripts/hospital_spawner.gd", "garcia_mort"],
		["res://scripts/camp_spawner.gd", "javier_mort"],
		["res://scripts/esglesia_spawner.gd", "pilar_morta"],
		["res://scripts/raso_community.gd", "sargento_mort"],
	]
	for raw in checks:
		var entry: Array = raw as Array
		var text := _read_text(String(entry[0]))
		assert_contains(text, String(entry[1]),
			"%s ha de registrar el flag de mort %s" % [entry[0], entry[1]])
	# Tothom crea els NPCs amb la fàbrica, que és qui consulta si ja han mort.
	for path in ["ajuntament_spawner", "esglesia_spawner", "camp_spawner", "motel_spawner", "casa_raso_scene"]:
		assert_contains(_read_text("res://scripts/%s.gd" % path), "NpcFactoryScript",
			"%s ha de crear els NPCs amb la fàbrica" % path)
	assert_contains(_read_text("res://scripts/npc_factory.gd"), "NpcPersistenceScript.apply(",
		"La fàbrica ha de fer servir la persistència d'NPCs")


func test_camp_gate_is_a_door_that_opens_with_permission_flag() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var dm: Node = tree.root.get_node_or_null("DialogueManager")
	if dm == null:
		skip("No hi ha DialogueManager")
		return
	var old_flags := {}
	for flag in ["camp_permis_pas", "assalt_camp_en_curs", "assalt_camp_guanyat"]:
		old_flags[flag] = bool(dm.get_flag(flag, false))
		dm.set_flag(flag, false)
	var gate = load(CAMP_GATE).new()
	gate.name = "TestCampGate"
	tree.root.add_child(gate)
	track(gate)
	var shape := gate.get_node_or_null("ColisioPorta") as CollisionShape3D
	assert_true(shape != null, "La porta ha de crear la seva col·lisió de doble fulla")
	assert_false(gate.is_open(), "Sense permís la porta del camp ha d'estar tancada")
	assert_true(shape != null and not shape.disabled, "La col·lisió de la porta ha d'estar activa")
	var left := gate.get_node_or_null("FrontissaOest") as Node3D
	var right := gate.get_node_or_null("FrontissaEst") as Node3D
	assert_true(left != null and right != null, "La porta ha de tenir dues fulles amb frontissa")
	var meshes: Array[Node] = []
	if left != null:
		_collect_meshes_simple(left, meshes)
	assert_true(meshes.size() >= 25, "La fulla oest ha de tenir geometria de fusta real")
	dm.set_flag("camp_permis_pas", true)
	assert_true(gate.is_open(), "Amb camp_permis_pas la porta s'ha d'obrir")
	assert_true(shape != null and shape.disabled,
		"La col·lisió de la porta s'ha de desactivar en obrir-la")
	gate.call("_animate_leaves", true)
	if left != null and right != null:
		assert_true(left.rotation.y > 1.0, "La fulla oest ha de girar cap a dins")
		assert_true(right.rotation.y < -1.0, "La fulla est ha de girar cap a dins")
	dm.set_flag("assalt_camp_guanyat", true)
	dm.set_flag("camp_permis_pas", false)
	assert_true(gate.is_open(), "Durant o després de l'assalt la porta també ha d'estar oberta")
	for flag in old_flags:
		dm.set_flag(String(flag), bool(old_flags[flag]))
	tree.root.remove_child(gate)
	gate.queue_free()


func test_andres_full_path_resolves_guard_carlos_and_camp_without_combat() -> void:
	var qm := _new_successio_manager()
	var dm := qm.dialogue_manager
	dm.game_state.stats.set_attribute(Attribute.AUTORITAT, 0)
	dm.game_state.stats.set_attribute(Attribute.MEDICINA, 0)
	qm.start_quest(&"successio")
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "andres")
	dm.set_flag("successio_andres_congregacio", true)
	assert_true(dm.start_dialogue(&"capella", ""), "El Rector ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_andres_acte",
		"Amb la Pilar convençuda el Rector ha de convocar la congregació")
	assert_true(_select_choice_with_prefix(dm, "Parla clar:"),
		"L'opció sincera ha de ser sempre disponible")
	assert_eq(dm.current_node_id, "successio_andres_acte_sincer",
		"L'opció sincera ha de portar al final dialogat de l'acte")
	assert_true(_select_choice_with_prefix(dm, "Que comenci la feina"),
		"Després de l'acte cal encarar la realitat política")
	assert_eq(dm.current_node_id, "successio_andres_repte",
		"El Rector ha de demanar resoldre guàrdia, Carlos i camp")
	dm.end_dialogue()
	assert_true(bool(dm.get_flag("successio_andres_acte_fet", false)),
		"L'acte públic ha de quedar marcat")
	# Sargento: la tirada falla i es recorre a la garantia de la parròquia
	assert_true(dm.start_dialogue(&"sargento", ""), "El Sargento ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "sargento_andres_pitch",
		"El Sargento ha de rebre la petició de la parròquia")
	assert_true(_select_choice_with_prefix(dm, "[ Autoritat 13 ]"),
		"El Sargento ha d'oferir la tirada d'Autoritat")
	assert_eq(dm.current_node_id, "sargento_andres_no",
		"Fallar la tirada no ha de donar la guàrdia directament")
	assert_true(_select_choice_with_prefix(dm, "La parròquia ho garanteix."),
		"Ha d'haver-hi una oferta garantida per recuperar la negociació")
	assert_eq(dm.current_node_id, "sargento_andres_garantia",
		"El Sargento ha d'acceptar defensar la parròquia")
	assert_true(bool(dm.get_flag("successio_andres_sargento", false)),
		"L'aliança amb la guàrdia ha de quedar registrada")
	dm.end_dialogue()
	# Carlos: accepta quedar-se com a cap de la guàrdia de la parròquia
	assert_true(dm.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_andres_carlos_pitch",
		"Amb la guàrdia guanyada, Carlos ha de respondre davant la parròquia")
	assert_true(_select_choice_with_prefix(dm, "Queda't com a cap de la guàrdia"),
		"Carlos ha de poder acceptar un lloc sota la parròquia")
	assert_eq(dm.current_node_id, "successio_andres_carlos_si",
		"Carlos ha d'acceptar defensar el poble sota la parròquia")
	assert_true(bool(dm.get_flag("successio_andres_carlos", false)),
		"La resolució de Carlos ha de quedar registrada")
	assert_false(bool(dm.get_flag("successio_andres_carlos_exiliat", false)),
		"Si accepta quedar-se no ha de marcar l'exili")
	dm.end_dialogue()
	# Doctor Garcia: suport opcional gràcies a la paraula del Sargento
	assert_true(dm.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_andres_garcia_pitch",
		"El Doctor ha de rebre la petició d'avalar l'amnistia")
	assert_true(_select_choice_with_prefix(dm, "El Sargento i la guàrdia ja han jurat"),
		"Amb la guàrdia guanyada el Doctor ha de poder avalar l'amnistia")
	assert_eq(dm.current_node_id, "successio_andres_garcia_si",
		"El Doctor ha de confirmar el suport")
	assert_true(bool(dm.get_flag("successio_andres_garcia", false)),
		"El suport del Doctor al Rector ha de quedar registrat")
	dm.end_dialogue()
	# Javier: baixa les armes amb la garantia de la guàrdia
	assert_true(dm.start_dialogue(&"vandal_lider", ""), "Javier ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "javier_andres_pitch",
		"Javier ha de rebre la proposta de la parròquia")
	assert_true(_select_choice_with_prefix(dm, "El Sargento i la guàrdia ja responen"),
		"La paraula del Sargento ha de desbloquejar el desarmament")
	assert_eq(dm.current_node_id, "javier_andres_si",
		"Javier ha d'acceptar deixar les armes")
	assert_true(bool(dm.get_flag("successio_andres_javier", false)),
		"El desarmament del camp ha de quedar registrat")
	dm.end_dialogue()
	assert_false(bool(dm.get_flag("assalt_camp_en_curs", false)),
		"El camí del Rector no ha d'iniciar cap assalt al camp")
	assert_false(bool(dm.get_flag("assalt_ajuntament_en_curs", false)),
		"El camí del Rector no ha d'iniciar cap assalt a l'Ajuntament")
	# Proclamació final
	assert_true(dm.start_dialogue(&"capella", ""), "El Rector ha de carregar el diàleg final")
	assert_eq(dm.current_node_id, "successio_andres_final_sincer",
		"Resolt tot, el final sincer ha de ser possible amb el camí sense check")
	assert_eq(String(dm.get_flag("govern_raso", "")), "andres",
		"El camí del Rector ha d'instaurar govern_raso = andres")
	assert_true(bool(dm.get_flag("successio_resolta", false)),
		"La Successió ha de quedar resolta")
	assert_true(qm.is_completed(&"successio"),
		"La missió s'ha de completar en proclamar el Rector")
	dm.end_dialogue()


func test_andres_path_alternatives_exile_and_all_helpers_dead() -> void:
	var qm := _new_successio_manager()
	var dm := qm.dialogue_manager
	dm.game_state.stats.set_attribute(Attribute.AUTORITAT, 20)
	qm.start_quest(&"successio")
	dm.set_flag("alcalde_marxat", true)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "andres")
	dm.set_flag("successio_andres_acte_fet", true)
	dm.set_flag("sargento_mort", true)
	assert_true(dm.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_andres_carlos_sense_sargento",
		"Sense Sargento, Carlos ha de defensar la guàrdia")
	assert_true(_select_choice_with_prefix(dm, "[ Autoritat 14 ]"),
		"Amb Autoritat 14 s'ha de poder forçar l'exili de Carlos")
	assert_eq(dm.current_node_id, "successio_andres_carlos_exili",
		"Superar la tirada ha de fer marxar Carlos")
	assert_true(bool(dm.get_flag("successio_andres_carlos_exiliat", false)),
		"L'exili de Carlos ha de quedar registrat")
	dm.end_dialogue()
	assert_true(dm.start_dialogue(&"vandal_lider", ""), "Javier ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "javier_andres_pitch",
		"Sense Sargento, Javier ha de rebre la proposta de la parròquia")
	var choices := dm.get_available_choices()
	var has_dead_sargento_choice := false
	for raw in choices:
		if String((raw as Dictionary).get("label", "")).begins_with("El Sargento és mort"):
			has_dead_sargento_choice = true
	assert_true(has_dead_sargento_choice,
		"Sense Sargento ni Doctor, Javier ha de tenir una via realista per desarmar-se")
	assert_true(_select_choice_with_prefix(dm, "El Sargento és mort"),
		"L'opció sense Sargento ha de funcionar")
	assert_eq(dm.current_node_id, "javier_andres_si", "Javier ha d'acceptar deixar les armes")
	dm.end_dialogue()
	assert_true(dm.start_dialogue(&"capella", ""), "El Rector ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_andres_final_sincer",
		"Amb Sargento mort i Carlos exiliat, el final ha de ser possible")
	assert_eq(String(dm.get_flag("govern_raso", "")), "andres", "El Rector ha de manar")
	dm.end_dialogue()

	# Camí sense Pilar i amb tots els ajudants morts: cap bloqueig
	var qm2 := _new_successio_manager()
	var dm2 := qm2.dialogue_manager
	qm2.start_quest(&"successio")
	dm2.set_flag("alcalde_marxat", true)
	dm2.set_flag("successio_decidida", true)
	dm2.set_flag("successio_candidat", "andres")
	dm2.set_flag("pilar_morta", true)
	assert_true(dm2.start_dialogue(&"capella", ""), "El Rector ha de carregar el diàleg")
	assert_eq(dm2.current_node_id, "successio_andres_sense_pilar",
		"Sense Pilar el Rector ha d'oferir el suport directe de la congregació")
	assert_true(_select_choice_with_prefix(dm2, "Doncs endavant."),
		"El suport directe de la congregació ha de ser possible")
	assert_eq(dm2.current_node_id, "successio_andres_final",
		"El node sense Pilar ha de dur al repte de les faccions")
	assert_true(bool(dm2.get_flag("successio_andres_acte_fet", false)),
		"El camí sense Pilar també ha de marcar el repte superat")
	assert_true(_select_choice_with_prefix(dm2, "Què cal fer?"),
		"El repte ha de portar al hub del Rector")
	assert_eq(dm2.current_node_id, "successio_andres_repte", "Hub de repte del Rector")
	dm2.end_dialogue()
	dm2.set_flag("sargento_mort", true)
	dm2.set_flag("carlos_mort", true)
	dm2.set_flag("javier_mort", true)
	dm2.set_flag("garcia_mort", true)
	dm2.set_flag("successio_andres_acte", "sinceritat")
	assert_true(dm2.start_dialogue(&"capella", ""), "El Rector ha de carregar el diàleg")
	assert_eq(dm2.current_node_id, "successio_andres_proclama_sense_pilar",
		"Amb tots els ajudants morts però el poble al darrere, la proclamació ha de ser possible")
	assert_eq(String(dm2.get_flag("govern_raso", "")), "andres",
		"El camí sense Pilar i sense ajudants ha d'instaurar el Rector")
	dm2.end_dialogue()
	assert_contains(_read_text("res://scripts/ajuntament_spawner.gd"), "successio_andres_carlos_exiliat",
		"El spawner de l'Ajuntament ha de treure en Carlos si s'exilia")


func test_carlos_and_javier_paths_resolve_the_armed_conflict() -> void:
	# Carlos: l'epíleg i el diàleg tanquen el paper del Sargento i dels civils
	var carlos_text := _read_text(DIALOGUE_DIR + "carlos.json")
	assert_contains(carlos_text, "successio_carlos_victoria",
		"El camí de Carlos ha de conservar el tancament amb combat")
	var registry = load(SUCCESSION_REGISTRY)
	var carlos_epilogue: String = String(registry.epilogue_body(&"carlos"))
	assert_contains(carlos_epilogue, "El Doctor Garcia", "El camí de Carlos ha de resoldre el destí del metge")
	assert_contains(carlos_epilogue, "el Rector Andrés", "El camí de Carlos ha de resoldre el destí del Rector")
	# Javier: l'assalt prepara la mort del Sargento i l'epíleg explica la guàrdia
	var javier_dlg := _load_json(DIALOGUE_DIR + "vandal_lider.json")
	var nodes: Dictionary = javier_dlg.get("nodes", {})
	assert_contains(String((nodes.get("javier_assalt_preparat", {}) as Dictionary).get("text", "")),
		"El Sargento estarà a la façana",
		"Abans de l'assalt de Javier s'ha d'anunciar que el Sargento caurà a la façana")
	var vandalo_epilogue: String = String(registry.epilogue_body(&"vandalo"))
	assert_contains(vandalo_epilogue, "la guàrdia va deixar d'existir",
		"L'epíleg de Javier ha d'explicar per què els Vàndalos poden imposar-se")
	assert_contains(vandalo_epilogue, "l'armament",
		"L'epíleg de Javier ha d'explicar com s'aguanta el poder")
	# Garcia: el camí exigeix lligar la guàrdia al consell
	var garcia_dlg := _load_json(DIALOGUE_DIR + "doctor_garcia.json")
	assert_true((garcia_dlg.get("nodes", {}) as Dictionary).has("successio_garcia_final"),
		"El final de Garcia ha d'existir")
	var carlos_dlg := _load_json(DIALOGUE_DIR + "carlos.json")
	var carlos_nodes: Dictionary = carlos_dlg.get("nodes", {})
	for node_id in ["successio_garcia_carlos_pitch", "successio_garcia_carlos_sense_sargento",
			"successio_garcia_carlos_si"]:
		assert_true(carlos_nodes.has(node_id),
			"El camí de Garcia ha de resoldre Carlos amb el node %s" % node_id)


func _collect_meshes_simple(node: Node, out: Array[Node]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append(node)
	for child in node.get_children():
		_collect_meshes_simple(child, out)
