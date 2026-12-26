extends McpTestSuite
## Proves de les opcions amb `check` de la missió Successió: han de deixar un
## estat persistent diferent (mètode, cost o porta tancada) i no s'han de poder
## reintentar gratis després de fallar.

const DIALOGUE_MANAGER_PATH := "res://scripts/dialogue_manager.gd"
const DIALOGUE_DIR := "res://dialogues/"


func suite_name() -> String:
	return "successio_checks"


func _new_dm(authority: int = 0, medicine: int = 0) -> DialogueManager:
	var dm: DialogueManager = load(DIALOGUE_MANAGER_PATH).new()
	track(dm)
	var gs: GameState = load("res://scripts/game_state.gd").new()
	track(gs)
	gs.stats = CharacterStats.new()
	gs.stats.set_attribute(Attribute.AUTORITAT, authority)
	gs.stats.set_attribute(Attribute.MEDICINA, medicine)
	gs.inventory = Inventory.new()
	dm.game_state = gs
	dm.set_flag("alcalde_marxat", true)
	return dm


func _advance(dm: DialogueManager) -> void:
	while dm.has_pending_paragraphs():
		dm.advance()


func _select(dm: DialogueManager, prefix: String) -> bool:
	_advance(dm)
	var choices := dm.get_available_choices()
	for i in range(choices.size()):
		if String((choices[i] as Dictionary).get("label", "")).begins_with(prefix):
			dm.select_choice(i)
			return true
	return false


func _has_choice(dm: DialogueManager, prefix: String) -> bool:
	_advance(dm)
	for raw in dm.get_available_choices():
		if String((raw as Dictionary).get("label", "")).begins_with(prefix):
			return true
	return false


func _load_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}


func _arm_andres(dm: DialogueManager, completed_act: bool = true) -> void:
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "andres")
	if completed_act:
		dm.set_flag("successio_andres_acte_fet", true)


func test_public_act_check_grants_mandate_and_failure_records_doubt() -> void:
	var dm := _new_dm(20, 0)
	_arm_andres(dm, false)
	dm.set_flag("successio_andres_congregacio", true)
	assert_true(dm.start_dialogue(&"capella", ""), "El Rector ha de carregar el diàleg")
	assert_true(_select(dm, "[ Autoritat 12 ]"), "L'opció d'Autoritat 12 ha d'existir")
	assert_eq(dm.current_node_id, "successio_andres_acte_fort",
		"Superar el check ha de portar a la reacció forta")
	assert_eq(String(dm.get_flag("successio_andres_acte", "")), "autoritat",
		"El mètode de l'acte ha de quedar registrat")
	assert_true(bool(dm.get_flag("successio_andres_mandat", false)),
		"Superar el check ha de donar un mandat ferm a la parròquia")
	dm.end_dialogue()

	var dm_fail := _new_dm(0, 0)
	_arm_andres(dm_fail, false)
	dm_fail.set_flag("successio_andres_congregacio", true)
	assert_true(dm_fail.start_dialogue(&"capella", ""), "El Rector ha de carregar el diàleg")
	assert_true(_select(dm_fail, "[ Autoritat 12 ]"), "L'opció d'Autoritat 12 ha d'existir")
	assert_eq(dm_fail.current_node_id, "successio_andres_acte_dubte",
		"Fallar el check ha de portar a la reacció de dubte")
	assert_eq(String(dm_fail.get_flag("successio_andres_acte", "")), "dubte",
		"El dubte ha de quedar registrat com a mètode de l'acte")
	assert_false(bool(dm_fail.get_flag("successio_andres_mandat", false)),
		"Fallar el check no ha de donar mandat ferm")
	dm_fail.end_dialogue()


func test_sargento_andres_check_costs_and_persistent_failure() -> void:
	# Passar el check: jurament directe sense deute amb les famílies.
	var dm := _new_dm(13, 0)
	_arm_andres(dm)
	assert_true(dm.start_dialogue(&"sargento", ""), "El Sargento ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "sargento_andres_pitch", "Ha de rebre el repte de la parròquia")
	assert_true(_select(dm, "[ Autoritat 13 ]"), "Ha d'oferir la comprovació d'Autoritat 13")
	assert_eq(dm.current_node_id, "sargento_andres_si", "Superar el check ha de guanyar la guàrdia")
	assert_true(bool(dm.get_flag("successio_andres_sargento", false)),
		"Ha de quedar registrada la guàrdia guanyada")
	assert_eq(String(dm.get_flag("successio_andres_sargento_via", "")), "autoritat",
		"Ha de quedar registrat el mètode del jurament")
	assert_false(bool(dm.get_flag("successio_andres_deute_guardia", false)),
		"Superar el check no ha de generar el deute de menjar les famílies")
	dm.end_dialogue()

	# Amb mandat ferm, l'oferta sense check no costa deute.
	var dm_mandate := _new_dm(0, 0)
	_arm_andres(dm_mandate)
	dm_mandate.set_flag("successio_andres_mandat", true)
	assert_true(dm_mandate.start_dialogue(&"sargento", ""), "El Sargento ha de carregar el diàleg")
	assert_true(_select(dm_mandate, "La parròquia no et treu la guàrdia"),
		"L'oferta de la parròquia ha de ser-hi")
	assert_eq(dm_mandate.current_node_id, "sargento_andres_garantia",
		"L'oferta sense check ha de portar a la resposta de garantia")
	assert_eq(String(dm_mandate.get_flag("successio_andres_sargento_via", "")), "garantia",
		"Amb mandat ferm la garantia és ferma")
	assert_false(bool(dm_mandate.get_flag("successio_andres_deute_guardia", false)),
		"Amb mandat ferm no ha de caldre prometre menjar a les famílies")
	dm_mandate.end_dialogue()

	# Sense mandat, la mateixa oferta sí que genera el deute.
	var dm_weak := _new_dm(0, 0)
	_arm_andres(dm_weak)
	assert_true(dm_weak.start_dialogue(&"sargento", ""), "El Sargento ha de carregar el diàleg")
	assert_true(_select(dm_weak, "La parròquia no et treu la guàrdia"),
		"L'oferta de la parròquia ha de ser-hi")
	assert_eq(dm_weak.current_node_id, "sargento_andres_garantia",
		"L'oferta sense check ha de portar a la resposta de garantia")
	assert_eq(String(dm_weak.get_flag("successio_andres_sargento_via", "")), "garantia_deute",
		"Sense mandat la garantia es paga amb el deute de les famílies")
	assert_true(bool(dm_weak.get_flag("successio_andres_deute_guardia", false)),
		"Sense mandat ha de quedar registrat el deute de guardar les famílies")
	dm_weak.end_dialogue()

	# Fallar el check tanca la tirada i obliga a la garantia amb deute.
	var dm_fail := _new_dm(0, 0)
	_arm_andres(dm_fail)
	assert_true(dm_fail.start_dialogue(&"sargento", ""), "El Sargento ha de carregar el diàleg")
	assert_true(_select(dm_fail, "[ Autoritat 13 ]"), "Ha d'oferir la comprovació d'Autoritat 13")
	assert_eq(dm_fail.current_node_id, "sargento_andres_no", "Fallar ha de portar a la negativa")
	assert_true(bool(dm_fail.get_flag("successio_andres_sargento_fallit", false)),
		"El fracàs del check ha de quedar registrat")
	assert_false(bool(dm_fail.get_flag("successio_andres_sargento", false)),
		"Fallar no ha de donar la guàrdia")
	dm_fail.end_dialogue()
	assert_true(dm_fail.start_dialogue(&"sargento", ""), "El Sargento ha de tornar a carregar")
	assert_eq(dm_fail.current_node_id, "sargento_andres_no",
		"Després de fallar no s'ha de poder reintentar la tirada gratis")
	assert_false(_has_choice(dm_fail, "[ Autoritat 13 ]"),
		"La comprovació no ha d'aparèixer després del fracàs")
	assert_true(_select(dm_fail, "La parròquia ho garanteix."),
		"Ha de quedar la garantia amb deute com a sortida")
	assert_eq(dm_fail.current_node_id, "sargento_andres_garantia",
		"La sortida després del fracàs ha de portar a la resposta de garantia")
	assert_true(bool(dm_fail.get_flag("successio_andres_sargento", false)),
		"La garantia ha de resoldre la guàrdia")
	assert_true(bool(dm_fail.get_flag("successio_andres_deute_guardia", false)),
		"La sortida després del fracàs ha de costar el deute de les famílies")
	dm_fail.end_dialogue()


func test_andres_carlos_check_offer_failure_and_exile_are_distinct() -> void:
	# Check superat: cedeix per pressió.
	var dm := _new_dm(14, 0)
	_arm_andres(dm)
	dm.set_flag("successio_andres_sargento", true)
	assert_true(dm.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_andres_carlos_pitch", "Ha de rebre el repte de Carlos")
	assert_true(_select(dm, "[ Autoritat 14 ]"), "Ha d'oferir la comprovació d'Autoritat 14")
	assert_eq(dm.current_node_id, "successio_andres_carlos_cedit",
		"Superar el check ha de portar a la cessió forçada")
	assert_eq(String(dm.get_flag("successio_andres_carlos_via", "")), "cedit",
		"El mètode ha de ser la cessió per autoritat")
	assert_true(bool(dm.get_flag("successio_andres_carlos", false)), "Carlos ha de quedar resolt")
	dm.end_dialogue()

	# Oferta sense check: pacte.
	var dm_offer := _new_dm(0, 0)
	_arm_andres(dm_offer)
	dm_offer.set_flag("successio_andres_sargento", true)
	assert_true(dm_offer.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_true(_select(dm_offer, "Queda't com a cap de la guàrdia"),
		"L'oferta de lloc ha de ser-hi")
	assert_eq(dm_offer.current_node_id, "successio_andres_carlos_si",
		"L'oferta sense check ha de portar al pacte")
	assert_eq(String(dm_offer.get_flag("successio_andres_carlos_via", "")), "pacte",
		"El mètode del pacte ha de quedar registrat")
	dm_offer.end_dialogue()

	# Exili directe: mètode propi.
	var dm_exile := _new_dm(0, 0)
	_arm_andres(dm_exile)
	dm_exile.set_flag("successio_andres_sargento", true)
	assert_true(dm_exile.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_true(_select(dm_exile, "El poble ja no et vol aquí"),
		"L'exili directe ha de ser-hi")
	assert_eq(dm_exile.current_node_id, "successio_andres_carlos_exili",
		"L'exili ha de portar al comiat de Carlos")
	assert_eq(String(dm_exile.get_flag("successio_andres_carlos_via", "")), "exili",
		"L'exili ha de quedar registrat com a mètode")
	assert_true(bool(dm_exile.get_flag("successio_andres_carlos_exiliat", false)),
		"L'exili ha de marcar el flag d'exiliat")
	dm_exile.end_dialogue()

	# Check fallat: negativa persistent i, com a molt, pacte amb condicions.
	var dm_fail := _new_dm(0, 0)
	_arm_andres(dm_fail)
	dm_fail.set_flag("successio_andres_sargento", true)
	assert_true(dm_fail.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_true(_select(dm_fail, "[ Autoritat 14 ]"), "Ha d'oferir la comprovació d'Autoritat 14")
	assert_eq(dm_fail.current_node_id, "successio_andres_carlos_no",
		"Fallar el check ha de portar a la negativa")
	assert_true(bool(dm_fail.get_flag("successio_andres_carlos_fallit", false)),
		"El fracàs del check ha de quedar registrat")
	assert_false(bool(dm_fail.get_flag("successio_andres_carlos", false)),
		"Fallar no ha de resoldre Carlos")
	assert_false(_has_choice(dm_fail, "El poble ja no et vol aquí"),
		"Després de fallar el check ja no s'ha de poder triar l'exili directe")
	dm_fail.end_dialogue()
	assert_true(dm_fail.start_dialogue(&"carlos", ""), "Carlos ha de tornar a carregar")
	assert_eq(dm_fail.current_node_id, "successio_andres_carlos_no",
		"Després de fallar no s'ha de tornar a la pitch per reintentar-ho")
	assert_false(_has_choice(dm_fail, "[ Autoritat 14 ]"),
		"La comprovació no ha de reaparèixer després del fracàs")
	assert_true(_select(dm_fail, "Llavors queda't com a cap de la guàrdia"),
		"Ha de quedar el pacte amb condicions com a sortida")
	assert_eq(dm_fail.current_node_id, "successio_andres_carlos_si",
		"El pacte forçat ha de resoldre Carlos")
	assert_eq(String(dm_fail.get_flag("successio_andres_carlos_via", "")), "pacte_fallit",
		"El pacte després del fracàs ha de quedar diferenciat")
	assert_true(bool(dm_fail.get_flag("successio_andres_carlos_condicio", false)),
		"El pacte després del fracàs ha de marcar les condicions de Carlos")
	dm_fail.end_dialogue()


func test_andres_carlos_without_sargento_failure_cannot_force_exile() -> void:
	var dm := _new_dm(0, 0)
	_arm_andres(dm)
	dm.set_flag("sargento_mort", true)
	assert_true(dm.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_andres_carlos_sense_sargento",
		"Sense Sargento ha de rebre el camí sense Sargento")
	assert_true(_select(dm, "[ Autoritat 14 ]"), "Ha d'oferir la comprovació d'Autoritat 14")
	assert_eq(dm.current_node_id, "successio_andres_carlos_no",
		"Fallar el check ha de portar a la negativa")
	assert_false(_has_choice(dm, "Llavors agafa les teves coses i marxa"),
		"Després de fallar no s'ha de poder forçar l'exili gratuïtament")
	assert_true(bool(dm.get_flag("successio_andres_carlos_fallit", false)),
		"El fracàs ha de quedar registrat")
	dm.end_dialogue()


func test_garcia_sargento_and_carlos_checks_record_method_and_lock_failure() -> void:
	# Sargento: check superat.
	var dm := _new_dm(14, 0)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "garcia")
	dm.set_flag("successio_garcia_negociacio", true)
	assert_true(dm.start_dialogue(&"sargento", ""), "El Sargento ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "sargento_garcia_truca", "Ha de rebre la petició de treva")
	assert_true(_select(dm, "[ Autoritat 14 ]"), "Ha d'oferir la comprovació d'Autoritat 14")
	assert_eq(dm.current_node_id, "sargento_garcia_si", "Superar el check ha de donar la paraula")
	assert_eq(String(dm.get_flag("successio_garcia_sargento_via", "")), "autoritat",
		"El mètode del Sargento ha de quedar registrat")
	assert_true(bool(dm.get_flag("successio_garcia_sargento", false)),
		"La paraula del Sargento ha de quedar registrada")
	dm.end_dialogue()

	# Sargento: argument sense check.
	var dm_arg := _new_dm(0, 0)
	dm_arg.set_flag("successio_decidida", true)
	dm_arg.set_flag("successio_candidat", "garcia")
	dm_arg.set_flag("successio_garcia_negociacio", true)
	assert_true(dm_arg.start_dialogue(&"sargento", ""), "El Sargento ha de carregar el diàleg")
	assert_true(_select(dm_arg, "Són pocs, desorganitzats"), "L'argument sense check ha de ser-hi")
	assert_eq(dm_arg.current_node_id, "sargento_garcia_condicional",
		"L'argument sense check ha de portar a la resposta condicional")
	assert_eq(String(dm_arg.get_flag("successio_garcia_sargento_via", "")), "condicional",
		"L'argument sense check ha de deixar la promesa com a condicional")
	assert_true(bool(dm_arg.get_flag("successio_garcia_sargento_deute", false)),
		"L'argument sense check ha de generar el deute de les famílies")
	dm_arg.end_dialogue()

	# Sargento: fallar el check tanca la tirada i deriva a la garantia amb deute.
	var dm_fail := _new_dm(0, 0)
	dm_fail.set_flag("successio_decidida", true)
	dm_fail.set_flag("successio_candidat", "garcia")
	dm_fail.set_flag("successio_garcia_negociacio", true)
	assert_true(dm_fail.start_dialogue(&"sargento", ""), "El Sargento ha de carregar el diàleg")
	assert_true(_select(dm_fail, "[ Autoritat 14 ]"), "Ha d'oferir la comprovació d'Autoritat 14")
	assert_eq(dm_fail.current_node_id, "sargento_garcia_no", "Fallar ha de portar a la negativa")
	assert_true(bool(dm_fail.get_flag("successio_garcia_sargento_fallit", false)),
		"El fracàs ha de quedar registrat")
	dm_fail.end_dialogue()
	assert_true(dm_fail.start_dialogue(&"sargento", ""), "El Sargento ha de tornar a carregar")
	assert_eq(dm_fail.current_node_id, "sargento_garcia_no",
		"Després de fallar no s'ha de poder reintentar la tirada gratis")
	assert_false(_has_choice(dm_fail, "[ Autoritat 14 ]"),
		"La comprovació no ha de reaparèixer després del fracàs")
	assert_true(_select(dm_fail, "Són pocs, desorganitzats"),
		"Ha de quedar la garantia de les famílies com a sortida")
	assert_eq(dm_fail.current_node_id, "sargento_garcia_condicional",
		"La sortida després del fracàs ha de portar a la resposta condicional")
	assert_eq(String(dm_fail.get_flag("successio_garcia_sargento_via", "")), "condicional_fallit",
		"La sortida després del fracàs ha de quedar diferenciada")
	assert_true(bool(dm_fail.get_flag("successio_garcia_sargento_deute", false)),
		"La sortida després del fracàs ha de marcar el deute de les famílies")
	dm_fail.end_dialogue()

	# Carlos camí Garcia: check superat vs ofert vs fracàs.
	var dm_c := _new_dm(14, 0)
	dm_c.set_flag("successio_decidida", true)
	dm_c.set_flag("successio_candidat", "garcia")
	dm_c.set_flag("successio_garcia_negociacio", true)
	dm_c.set_flag("successio_garcia_sargento", true)
	assert_true(dm_c.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_true(_select(dm_c, "[ Autoritat 14 ]"), "Ha d'oferir la comprovació d'Autoritat 14")
	assert_eq(dm_c.current_node_id, "successio_garcia_carlos_cedit",
		"Superar el check ha de portar a la cessió forçada")
	assert_eq(String(dm_c.get_flag("successio_garcia_carlos_via", "")), "cedit",
		"El mètode de Carlos al consell ha de quedar registrat")
	dm_c.end_dialogue()

	var dm_cf := _new_dm(0, 0)
	dm_cf.set_flag("successio_decidida", true)
	dm_cf.set_flag("successio_candidat", "garcia")
	dm_cf.set_flag("successio_garcia_negociacio", true)
	dm_cf.set_flag("successio_garcia_sargento", true)
	assert_true(dm_cf.start_dialogue(&"carlos", ""), "Carlos ha de carregar el diàleg")
	assert_true(_select(dm_cf, "[ Autoritat 14 ]"), "Ha d'oferir la comprovació d'Autoritat 14")
	assert_eq(dm_cf.current_node_id, "successio_garcia_carlos_no",
		"Fallar el check ha de portar a la negativa")
	assert_true(bool(dm_cf.get_flag("successio_garcia_carlos_fallit", false)),
		"El fracàs de Carlos ha de quedar registrat")
	dm_cf.end_dialogue()
	assert_true(dm_cf.start_dialogue(&"carlos", ""), "Carlos ha de tornar a carregar")
	assert_eq(dm_cf.current_node_id, "successio_garcia_carlos_no",
		"Després de fallar no s'ha de tornar a la pitch")
	assert_true(_select(dm_cf, "Tracte fet."), "Ha de quedar el tracte després del fracàs")
	assert_eq(dm_cf.current_node_id, "successio_garcia_carlos_si", "El tracte ha de resoldre Carlos")
	assert_eq(String(dm_cf.get_flag("successio_garcia_carlos_via", "")), "pacte_fallit",
		"El tracte després del fracàs ha de quedar diferenciat")
	assert_true(bool(dm_cf.get_flag("successio_garcia_carlos_condicio", false)),
		"El tracte després del fracàs ha de marcar les condicions")
	dm_cf.end_dialogue()


func test_andres_doctor_and_javier_checks_lock_until_a_real_guarantee() -> void:
	# Doctor Garcia: fallar el check tanca la via fins tenir el Sargento.
	var dm := _new_dm(0, 0)
	_arm_andres(dm)
	assert_true(dm.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "successio_andres_garcia_pitch",
		"Ha de rebre la petició d'avalar l'amnistia")
	assert_true(_select(dm, "[ Medicina 10 o Autoritat 12 ]"), "Ha d'oferir la comprovació")
	assert_eq(dm.current_node_id, "successio_andres_garcia_no", "Fallar ha de portar a la negativa")
	assert_true(bool(dm.get_flag("successio_andres_garcia_fallit", false)),
		"El fracàs del Doctor ha de quedar registrat")
	dm.end_dialogue()
	assert_true(dm.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de tornar a carregar")
	assert_eq(dm.current_node_id, "successio_andres_garcia_no",
		"Sense una altra garantia no s'ha de poder reintentar el check")
	assert_false(_has_choice(dm, "[ Medicina 10 o Autoritat 12 ]"),
		"La comprovació no ha de reaparèixer després del fracàs")
	dm.end_dialogue()
	dm.set_flag("successio_andres_sargento", true)
	assert_true(dm.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de tornar a carregar amb el Sargento")
	assert_eq(dm.current_node_id, "successio_andres_garcia_pitch",
		"Amb la paraula del Sargento la conversa ha de reobrir-se")
	assert_true(_select(dm, "El Sargento i la guàrdia ja han jurat"),
		"La via de la guàrdia ha de ser-hi")
	assert_eq(dm.current_node_id, "successio_andres_garcia_si", "El Doctor ha de confirmar el suport")
	assert_eq(String(dm.get_flag("successio_andres_garcia_via", "")), "aval_guardia",
		"El mètode del suport del Doctor ha de quedar registrat")
	dm.end_dialogue()

	# Javier: fallar el check tanca la tirada fins tenir una garantia real.
	var dm_j := _new_dm(0, 0)
	_arm_andres(dm_j)
	assert_true(dm_j.start_dialogue(&"vandal_lider", ""), "Javier ha de carregar el diàleg")
	assert_eq(dm_j.current_node_id, "javier_andres_pitch", "Ha de rebre la proposta de la parròquia")
	assert_true(_select(dm_j, "[ Autoritat 13 ]"), "Ha d'oferir la comprovació d'Autoritat 13")
	assert_eq(dm_j.current_node_id, "javier_andres_no", "Fallar ha de portar a la negativa")
	assert_true(bool(dm_j.get_flag("successio_andres_javier_fallit", false)),
		"El fracàs amb Javier ha de quedar registrat")
	dm_j.end_dialogue()
	assert_true(dm_j.start_dialogue(&"vandal_lider", ""), "Javier ha de tornar a carregar")
	assert_eq(dm_j.current_node_id, "javier_andres_no",
		"Sense garantia no s'ha de poder reintentar la tirada gratis")
	assert_false(_has_choice(dm_j, "[ Autoritat 13 ]"),
		"La comprovació no ha de reaparèixer després del fracàs")
	dm_j.end_dialogue()
	dm_j.set_flag("successio_andres_garcia", true)
	assert_true(dm_j.start_dialogue(&"vandal_lider", ""), "Javier ha de tornar a carregar amb el Doctor")
	assert_eq(dm_j.current_node_id, "javier_andres_pitch",
		"Amb l'aval del Doctor la conversa ha de reobrir-se")
	assert_true(_select(dm_j, "El Doctor Garcia respon per tu"), "La via del Doctor ha de ser-hi")
	assert_eq(dm_j.current_node_id, "javier_andres_si", "Javier ha d'acceptar deixar les armes")
	assert_eq(String(dm_j.get_flag("successio_andres_javier_via", "")), "garcia",
		"El mètode del desarmament ha de quedar registrat")
	dm_j.end_dialogue()

	# Javier: superar el check d'Autoritat té un mètode propi.
	var dm_jo := _new_dm(13, 0)
	_arm_andres(dm_jo)
	assert_true(dm_jo.start_dialogue(&"vandal_lider", ""), "Javier ha de carregar el diàleg")
	assert_true(_select(dm_jo, "[ Autoritat 13 ]"), "Ha d'oferir la comprovació d'Autoritat 13")
	assert_eq(dm_jo.current_node_id, "javier_andres_si", "Superar el check ha de desarmar el camp")
	assert_eq(String(dm_jo.get_flag("successio_andres_javier_via", "")), "amenaca",
		"El desarmament per amenaça ha de quedar registrat")
	dm_jo.end_dialogue()


func test_doctor_optional_support_records_paid_vs_skill_method() -> void:
	var dm := _new_dm(0, 10)
	dm.set_flag("successio_decidida", true)
	dm.set_flag("successio_candidat", "vandalo")
	assert_true(dm.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de carregar el diàleg")
	assert_eq(dm.current_node_id, "garcia_suport_vandals", "Ha de rebre la petició de suport per a Javier")
	assert_true(_select(dm, "[ Autoritat 15 o Medicina 10 ]"), "Ha d'oferir la comprovació de Medicina")
	assert_eq(dm.current_node_id, "garcia_suport_si", "El suport ha de quedar confirmat")
	assert_eq(String(dm.get_flag("successio_garcia_suport_via", "")), "skill",
		"El mètode del suport ha de ser l'habilitat")
	assert_true(bool(dm.get_flag("successio_garcia_suport_vandals", false)),
		"El suport del Doctor ha de quedar registrat")
	dm.end_dialogue()

	var dm_fail := _new_dm(0, 0)
	dm_fail.set_flag("successio_decidida", true)
	dm_fail.set_flag("successio_candidat", "vandalo")
	assert_true(dm_fail.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de carregar el diàleg")
	assert_true(_select(dm_fail, "[ Autoritat 15 o Medicina 10 ]"), "Ha d'oferir la comprovació")
	assert_eq(dm_fail.current_node_id, "garcia_suport_no", "Fallar ha de portar a la negativa")
	assert_true(bool(dm_fail.get_flag("successio_garcia_suport_fallit", false)),
		"El fracàs ha de quedar registrat")
	dm_fail.end_dialogue()
	dm_fail.game_state.inventory.vaines = 50
	assert_true(dm_fail.start_dialogue(&"doctor_garcia", ""), "El Doctor ha de tornar a carregar")
	assert_true(_select(dm_fail, "[ 50 Vaines ]"), "L'alternativa de pagar ha de ser-hi")
	assert_eq(dm_fail.current_node_id, "garcia_suport_si", "Pagant també s'ha de donar el suport")
	assert_eq(String(dm_fail.get_flag("successio_garcia_suport_via", "")), "pagat",
		"El mètode del suport pagat ha de quedar registrat")
	assert_eq(dm_fail.game_state.inventory.vaines, 0,
		"L'alternativa pagada ha de gastar les 50 Vaines")
	dm_fail.end_dialogue()


func test_successio_check_choices_have_a_distinct_fail_node() -> void:
	var checks := [
		["capella.json", "successio_andres_acte", 2],
		["sargento.json", "sargento_andres_pitch", 1],
		["sargento.json", "sargento_garcia_truca", 1],
		["carlos.json", "successio_andres_carlos_pitch", 1],
		["carlos.json", "successio_andres_carlos_sense_sargento", 1],
		["carlos.json", "successio_garcia_carlos_pitch", 1],
		["carlos.json", "successio_garcia_carlos_sense_sargento", 1],
		["doctor_garcia.json", "garcia_suport_vandals", 1],
		["doctor_garcia.json", "successio_andres_garcia_pitch", 1],
		["vandal_lider.json", "javier_andres_pitch", 1],
	]
	for entry in checks:
		var dlg := _load_json(DIALOGUE_DIR + String(entry[0]))
		var nodes: Dictionary = dlg.get("nodes", {})
		var node: Dictionary = nodes.get(String(entry[1]), {})
		var found := 0
		for raw in (node.get("choices", []) as Array):
			if not (raw is Dictionary) or not (raw as Dictionary).has("check"):
				continue
			found += 1
			var choice: Dictionary = raw as Dictionary
			var next := String(choice.get("next", ""))
			var next_fail := String(choice.get("next_fail", ""))
			assert_true(next_fail != "", "%s/%s: el check ha de declarar next_fail" % [entry[0], entry[1]])
			assert_true(next_fail != next, "%s/%s: el fracàs ha de portar a un node propi" % [entry[0], entry[1]])
			assert_true(nodes.has(next_fail), "%s/%s: falta el node de fracàs %s" % [entry[0], entry[1], next_fail])
			var fail_node: Dictionary = nodes.get(next_fail, {})
			var has_fail_effects := not (choice.get("fail_effects", []) as Array).is_empty()
			var node_effects := not (fail_node.get("effects", []) as Array).is_empty()
			assert_true(has_fail_effects or node_effects,
				"%s/%s: el fracàs ha de deixar algun estat persistent" % [entry[0], entry[1]])
		assert_eq(found, int(entry[2]),
			"%s/%s: nombre inesperat de checks" % [entry[0], entry[1]])


func _full_text(dm: DialogueManager) -> String:
	var parts: Array[String] = []
	for raw in dm._paragraphs:
		parts.append(String(raw))
	return "\n\n".join(parts)


func _choice_labels(dm: DialogueManager) -> Array:
	_advance(dm)
	var out: Array = []
	for raw in dm.get_available_choices():
		out.append(String((raw as Dictionary).get("label", "")))
	return out


func test_text_variants_select_first_matching_text_or_fallback() -> void:
	var dm := _new_dm()
	_arm_andres(dm)
	assert_true(dm.start_dialogue_at(&"capella", "Rector Andrés", "successio_andres_ajuda"),
		"El node d'ajuda del Rector ha de carregar")
	assert_contains(_full_text(dm), "La Pilar no em té per sant",
		"Amb la Pilar viva s'ha de mostrar el text base")
	dm.end_dialogue()
	dm.set_flag("pilar_morta", true)
	assert_true(dm.start_dialogue_at(&"capella", "Rector Andrés", "successio_andres_ajuda"),
		"El node d'ajuda del Rector ha de tornar a carregar")
	assert_contains(_full_text(dm), "La Pilar ja no hi és",
		"Amb la Pilar morta s'ha de mostrar la variant de text")
	assert_false(_full_text(dm).contains("Si ella creu que la parròquia"),
		"La variant no ha de parlar de la Pilar com si pogués ajudar")
	dm.end_dialogue()


func test_andres_repte_hides_dead_fronts_and_splits_guard_advice() -> void:
	var dm := _new_dm()
	_arm_andres(dm)
	assert_true(dm.start_dialogue_at(&"capella", "Rector Andrés", "successio_andres_repte"),
		"El hub del repte ha de carregar")
	var labels := _choice_labels(dm)
	for expected in ["Com em guanyo el Sargento i la guàrdia?", "Què faig amb en Carlos?",
			"Com faig que en Javier deixi les armes?", "I el Doctor Garcia?"]:
		assert_true(labels.has(expected), "Amb tothom viu ha de sortir l'opció «%s»" % expected)
	assert_true(_select(dm, "Com em guanyo el Sargento i la guàrdia?"),
		"L'opció del Sargento ha de funcionar")
	assert_eq(dm.current_node_id, "successio_andres_repte_guardia",
		"El consell del Sargento viu ha de tenir el seu propi node")
	assert_false(_full_text(dm).contains("Si el Sargento ja és mort"),
		"El node del Sargento viu no ha de parlar de la seva mort")
	dm.end_dialogue()

	# Amb el Sargento mort, la seva opció de convèncer desapareix i n'apareix una de pròpia.
	dm.set_flag("pilar_morta", true)
	dm.set_flag("sargento_mort", true)
	dm.set_flag("carlos_mort", true)
	dm.set_flag("javier_mort", true)
	dm.set_flag("garcia_mort", true)
	assert_true(dm.start_dialogue_at(&"capella", "Rector Andrés", "successio_andres_repte"),
		"El hub del repte ha de carregar amb els líders morts")
	labels = _choice_labels(dm)
	assert_false(labels.has("Com em guanyo el Sargento i la guàrdia?"),
		"No s'ha d'oferir convèncer el Sargento mort")
	assert_true(labels.has("I la guàrdia, sense el Sargento?"),
		"Ha de sortir l'opció pròpia de la guàrdia sense Sargento")
	assert_false(labels.has("Què faig amb en Carlos?"),
		"No s'ha d'oferir resoldre un Carlos mort")
	assert_false(labels.has("Com faig que en Javier deixi les armes?"),
		"No s'ha d'oferir desarmar un Javier mort")
	assert_false(labels.has("I el Doctor Garcia?"),
		"No s'ha d'oferir el suport d'un Doctor Garcia mort")
	assert_true(_select(dm, "I la guàrdia, sense el Sargento?"),
		"L'opció de la guàrdia sense Sargento ha de funcionar")
	assert_eq(dm.current_node_id, "successio_andres_repte_guardia_mort",
		"La guàrdia sense Sargento ha de tenir node propi")
	assert_contains(_full_text(dm), "no tenen cap amo",
		"El text de guàrdia sense Sargento ha d'explicar la situació dels guàrdies")
	assert_false(_full_text(dm).contains("demanarà que li juris res"),
		"El text de guàrdia sense Sargento no ha de demanar convèncer el mort")
	dm.end_dialogue()


func test_andres_repte_javier_omits_dead_intermediaries() -> void:
	var dm := _new_dm()
	dm.set_flag("sargento_mort", true)
	dm.set_flag("garcia_mort", true)
	assert_true(dm.start_dialogue_at(&"capella", "Rector Andrés", "successio_andres_repte_javier"),
		"El consell sobre Javier ha de carregar")
	var text := _full_text(dm)
	assert_false(text.contains("La paraula del Sargento val tant com la meva"),
		"Amb el Sargento mort no s'ha d'oferir la seva paraula com a garantia")
	assert_false(text.contains("la del Doctor Garcia, encara més"),
		"Amb el Doctor Garcia mort no s'ha de parlar del seu aval com a disponible")
	assert_contains(text, "No tens la paraula del Sargento ni el suport del Doctor Garcia",
		"El text ha de reconèixer que no hi ha cap dels dos avals")
	dm.end_dialogue()


func test_doctor_garcia_adapts_encarrec_guard_and_optional_amnesty_to_deaths() -> void:
	var dm := _new_dm()
	dm.set_flag("successio_candidat", "garcia")
	assert_true(dm.start_dialogue_at(&"doctor_garcia", "Doctor Garcia", "successio_garcia_encarrec"),
		"L'encàrrec del Doctor Garcia ha de carregar")
	assert_contains(_full_text(dm), "el Sargento i en Carlos lliguin la guàrdia",
		"Amb tots dos vius l'encàrrec ha d'esmentar el Sargento i en Carlos")
	dm.end_dialogue()
	dm.set_flag("sargento_mort", true)
	assert_true(dm.start_dialogue_at(&"doctor_garcia", "Doctor Garcia", "successio_garcia_encarrec"),
		"L'encàrrec del Doctor Garcia ha de carregar sense Sargento")
	var text := _full_text(dm)
	assert_false(text.contains("el Sargento i en Carlos"),
		"Amb el Sargento mort no s'ha de demanar convèncer el Sargento")
	assert_contains(text, "que en Carlos lligui la guàrdia",
		"Sense Sargento encara cal lligar en Carlos")
	dm.end_dialogue()
	dm.set_flag("carlos_mort", true)
	assert_true(dm.start_dialogue_at(&"doctor_garcia", "Doctor Garcia", "successio_garcia_encarrec"),
		"L'encàrrec del Doctor Garcia ha de carregar sense tots dos")
	text = _full_text(dm)
	assert_contains(text, "no tenen amo",
		"Sense Sargento ni Carlos l'encàrrec ha d'explicar que la guàrdia no té amo")
	assert_false(text.contains("que el Sargento lligui") or text.contains("que en Carlos lligui"),
		"No s'ha de manar lligar la guàrdia a ningú que sigui mort")
	dm.end_dialogue()

	dm.end_dialogue()
	dm.set_flag("sargento_mort", false)
	assert_true(dm.start_dialogue_at(&"doctor_garcia", "Doctor Garcia", "successio_garcia_pendent_guardia"),
		"El pendent de guàrdia ha de carregar amb en Carlos mort")
	text = _full_text(dm)
	assert_contains(text, "falta la paraula del Sargento",
		"Amb en Carlos mort només ha de faltar la paraula del Sargento")
	assert_false(text.contains("El Sargento i en Carlos encara"),
		"No s'ha de demanar resposta a tots dos si un és mort")
	dm.end_dialogue()
	dm.set_flag("carlos_mort", false)
	dm.set_flag("sargento_mort", true)
	assert_true(dm.start_dialogue_at(&"doctor_garcia", "Doctor Garcia", "successio_garcia_pendent_guardia"),
		"El pendent de guàrdia ha de carregar amb el Sargento mort")
	text = _full_text(dm)
	assert_contains(text, "en Carlos i els seus",
		"Amb el Sargento mort els guàrdies depenen d'en Carlos")
	assert_false(text.contains("El Sargento i en Carlos encara"),
		"No s'ha de demanar resposta al Sargento mort")
	dm.end_dialogue()

	# L'amnistia del Doctor al Rector desapareix quan ja no queda camp.
	dm.set_flag("successio_candidat", "andres")
	dm.set_flag("successio_andres_acte_fet", true)
	dm.set_flag("sargento_mort", false)
	dm.set_flag("carlos_mort", false)
	dm.set_flag("javier_mort", true)
	assert_eq(dm.peek_start_node(&"doctor_garcia"), "successio_andres_garcia_inutil",
		"Amb Javier mort el Doctor no ha d'oferir avalar una amnistia sense camp")
	dm.set_flag("javier_mort", false)
	dm.set_flag("assalt_camp_guanyat", true)
	assert_eq(dm.peek_start_node(&"doctor_garcia"), "successio_andres_garcia_inutil",
		"Amb el camp destruït el Doctor no ha d'oferir avalar una amnistia")
	dm.set_flag("assalt_camp_guanyat", false)
	dm.set_flag("sargento_mort", true)
	assert_true(dm.start_dialogue_at(&"doctor_garcia", "Doctor Garcia", "successio_andres_garcia_no"),
		"La negativa del Doctor ha de carregar")
	assert_false(_full_text(dm).contains("paraula del Sargento"),
		"Amb el Sargento mort el Doctor no ha de demanar la seva paraula")
	dm.end_dialogue()
	assert_true(dm.start_dialogue_at(&"doctor_garcia", "Doctor Garcia", "successio_andres_garcia_fet"),
		"El suport del Doctor ha de carregar")
	assert_false(_full_text(dm).contains("Sargento"),
		"Amb el Sargento mort el Doctor no ha de parlar de fer-lo complir")
	dm.end_dialogue()


func test_vandal_lider_adapts_garcia_and_andres_pacts_to_deaths() -> void:
	var dm := _new_dm()
	dm.set_flag("successio_candidat", "garcia")
	assert_true(dm.start_dialogue_at(&"vandal_lider", "Javier", "javier_proposta_garcia"),
		"La proposta del Doctor a Javier ha de carregar")
	assert_contains(_full_text(dm), "el Sargento hi vingui",
		"Amb tots dos vius Javier ha de demanar el Sargento i en Carlos")
	assert_true(_select(dm, "Li diré."), "L'opció de respondre a Javier ha de funcionar")
	assert_eq(dm.current_node_id, "javier_espera_sargento",
		"Amb el Sargento viu s'ha d'esperar la seva paraula")
	dm.end_dialogue()

	dm.set_flag("sargento_mort", true)
	assert_true(dm.start_dialogue_at(&"vandal_lider", "Javier", "javier_proposta_garcia"),
		"La proposta ha de carregar amb el Sargento mort")
	var text := _full_text(dm)
	assert_false(text.contains("el Sargento hi vingui"),
		"Amb el Sargento mort no s'ha de demanar la seva paraula")
	assert_contains(text, "qui mani la guàrdia",
		"Amb el Sargento mort Javier ha de demanar qui mani la guàrdia")
	assert_true(_select(dm, "Li diré."), "L'opció de respondre ha de funcionar")
	assert_eq(dm.current_node_id, "javier_espera_carlos",
		"Amb el Sargento mort s'ha de demanar en Carlos")
	assert_false(_full_text(dm).contains("La paraula del Sargento"),
		"Esperant en Carlos no s'ha d'esmentar la paraula del Sargento mort")
	dm.end_dialogue()

	dm.set_flag("carlos_mort", true)
	assert_true(dm.start_dialogue_at(&"vandal_lider", "Javier", "javier_proposta_garcia"),
		"La proposta ha de carregar amb tots dos morts")
	text = _full_text(dm)
	assert_contains(text, "El Sargento i en Carlos ja han caigut",
		"Amb tots dos morts Javier ha de reconèixer-ho")
	assert_false(text.contains("vull que el Sargento") or text.contains("no em refio d'en Carlos"),
		"No s'ha de demanar negociar amb morts")
	assert_true(_select(dm, "Li diré."), "L'opció de respondre ha de funcionar")
	assert_eq(dm.current_node_id, "javier_espera_doctor",
		"Amb tots dos morts el següent pas ha de ser el Doctor")
	dm.end_dialogue()

	# El Doctor Garcia mort: Javier no ha de remetre-hi ni demanar el seu aval.
	dm = _new_dm()
	dm.set_flag("garcia_mort", true)
	assert_true(dm.start_dialogue_at(&"vandal_lider", "Javier", "javier_doctor"),
		"L'opinió sobre el Doctor ha de carregar")
	text = _full_text(dm)
	assert_false(text.contains("ves a parlar amb ell"),
		"Amb el Doctor mort Javier no ha de remetre-hi")
	assert_contains(text, "ja no hi és", "Javier ha de reconèixer que el Doctor ha mort")
	dm.end_dialogue()
	assert_true(dm.start_dialogue_at(&"vandal_lider", "Javier", "javier_encarrec"),
		"L'encàrrec de Javier ha de carregar")
	text = _full_text(dm)
	assert_false(text.contains("Si aconsegueixes que ens doni suport"),
		"Amb el Doctor mort no s'ha de demanar el seu suport")
	assert_contains(text, "El Doctor Garcia ja no hi és", "L'encàrrec ha de reflectir la seva mort")
	dm.end_dialogue()
	assert_true(dm.start_dialogue_at(&"vandal_lider", "Javier", "javier_andres_no"),
		"La negativa de Javier ha de carregar")
	assert_false(_full_text(dm).contains("Doctor"), "Amb el Doctor mort no s'ha de demanar el seu vistiplau")
	dm.end_dialogue()
	assert_true(dm.start_dialogue_at(&"vandal_lider", "Javier", "javier_andres_si"),
		"L'acceptació de Javier ha de carregar")
	assert_false(_full_text(dm).contains("El Doctor"), "El text de pau no ha de dependre del Doctor mort")
	dm.end_dialogue()


func test_sargento_followup_texts_do_not_mention_dead_carlos() -> void:
	var dm := _new_dm()
	dm.set_flag("carlos_mort", true)
	for node_id in ["sargento_garcia_si", "sargento_garcia_fet", "sargento_andres_fet"]:
		assert_true(dm.start_dialogue_at(&"sargento", "Sargento", node_id),
			"El node del Sargento %s ha de carregar" % node_id)
		var text := _full_text(dm)
		assert_false(text.contains("primer fes que en Carlos accepti") or text.contains("Ara et queda en Carlos"),
			"Amb en Carlos mort el node %s no l'ha de manar convèncer" % node_id)
		dm.end_dialogue()
