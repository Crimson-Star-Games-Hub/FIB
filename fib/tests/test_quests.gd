@tool
extends McpTestSuite
## Tests del gestor de missions (QuestManager): registre, progrés d'objectius
## de cada tipus, completació i recompenses.

const SCRIPT_PATH := "res://scripts/quest_manager.gd"


func suite_name() -> String:
	return "quests"


func _make_manager() -> QuestManager:
	var qm: QuestManager = load(SCRIPT_PATH).new()
	var gs: GameState = load("res://scripts/game_state.gd").new()
	gs.stats = CharacterStats.new()
	gs.health = Health.new()
	gs.health.setup(gs.stats)
	gs.inventory = Inventory.new()
	gs.inventory.max_weight = gs.carry_capacity()
	gs.relations = FactionRelations.new()
	var dm: DialogueManager = load("res://scripts/dialogue_manager.gd").new()
	dm.game_state = gs
	qm.game_state = gs
	qm.dialogue_manager = dm
	qm._connect_events()
	track(qm)
	track(gs)
	track(dm)
	return qm


func _quest(objectives: Array, rewards: Dictionary = {}) -> Dictionary:
	return {
		"id": "prova",
		"name": "Missió de prova",
		"description": "Descripció de prova",
		"objectives": objectives,
		"rewards": rewards,
	}


func test_register_and_start() -> void:
	var qm := _make_manager()
	assert_true(qm.register_quest(_quest([{"id": "o", "description": "X", "type": "area", "target": "z"}])))
	assert_true(qm.start_quest(&"prova"))
	assert_true(qm.is_active(&"prova"))
	assert_true(qm.get_active_quests().has(&"prova"))


func test_flag_objective_completes_via_signal() -> void:
	var qm := _make_manager()
	qm.register_quest(_quest([{"id": "o", "description": "X", "type": "flag", "target": "met_mercader"}]))
	qm.start_quest(&"prova")
	assert_false(qm.is_completed(&"prova"))
	qm.dialogue_manager.set_flag("met_mercader", true)
	assert_eq(qm.objective_progress(&"prova", "o"), 1)
	assert_true(qm.is_completed(&"prova"))


func test_flag_seeded_on_start_if_already_set() -> void:
	var qm := _make_manager()
	qm.register_quest(_quest([{"id": "o", "description": "X", "type": "flag", "target": "met_mercader"}]))
	qm.dialogue_manager.set_flag("met_mercader", true)
	qm.start_quest(&"prova")
	assert_true(qm.is_completed(&"prova"), "Un objectiu ja satisfet es completa en començar")


func test_item_objective_tracks_inventory() -> void:
	var qm := _make_manager()
	qm.register_quest(_quest([{"id": "o", "description": "X", "type": "item", "target": "ferro_vell", "count": 3}]))
	qm.start_quest(&"prova")
	qm.game_state.inventory.add_item(ItemDB.ferro_vell(), 2)
	assert_eq(qm.objective_progress(&"prova", "o"), 2)
	assert_false(qm.is_completed(&"prova"))
	qm.game_state.inventory.add_item(ItemDB.ferro_vell(), 1)
	assert_true(qm.is_completed(&"prova"))


func test_vaines_objective_tracks_currency() -> void:
	var qm := _make_manager()
	qm.register_quest(_quest([{"id": "o", "description": "X", "type": "vaines", "count": 5000}]))
	qm.start_quest(&"prova")
	qm.game_state.inventory.add_vaines(4999)
	assert_eq(qm.objective_progress(&"prova", "o"), 4999)
	assert_false(qm.is_completed(&"prova"))
	qm.game_state.inventory.add_vaines(1)
	assert_true(qm.is_completed(&"prova"), "Amb 5.000 Vaines l'objectiu es completa")


func test_faction_allies_objective_counts_secondary_factions() -> void:
	var qm := _make_manager()
	qm.register_quest(_quest([{
		"id": "o",
		"description": "X",
		"type": "faction_allies",
		"target": "secondary",
		"min_relation": 50,
		"count": 2,
	}]))
	qm.start_quest(&"prova")
	qm.game_state.relations.set_relation(Faction.JESUITES, 49)
	assert_eq(qm.objective_progress(&"prova", "o"), 0, "Amb 49 encara no compta")
	qm.game_state.relations.set_relation(Faction.JESUITES, 50)
	assert_eq(qm.objective_progress(&"prova", "o"), 1)
	assert_false(qm.is_completed(&"prova"))
	qm.game_state.relations.set_relation(Faction.TERRA_LLIURE, 80)
	assert_true(qm.is_completed(&"prova"), "Dues faccions secundàries a +50 completen l'objectiu")


func test_enemy_objective_counts_kills() -> void:
	var qm := _make_manager()
	qm.register_quest(_quest([{"id": "o", "description": "X", "type": "enemy", "target": "sentinella", "count": 2}]))
	qm.start_quest(&"prova")
	qm.notify_enemy_killed(&"sentinella")
	assert_eq(qm.objective_progress(&"prova", "o"), 1)
	assert_false(qm.is_completed(&"prova"))
	qm.notify_enemy_killed(&"sentinella")
	assert_true(qm.is_completed(&"prova"))


func test_enemy_objective_ignores_other_types() -> void:
	var qm := _make_manager()
	qm.register_quest(_quest([{"id": "o", "description": "X", "type": "enemy", "target": "sentinella", "count": 1}]))
	qm.start_quest(&"prova")
	qm.notify_enemy_killed(&"altre")
	assert_eq(qm.objective_progress(&"prova", "o"), 0)


func test_area_objective_single_shot() -> void:
	var qm := _make_manager()
	qm.register_quest(_quest([{"id": "o", "description": "X", "type": "area", "target": "monument_central"}]))
	qm.start_quest(&"prova")
	qm.notify_area(&"monument_central")
	assert_true(qm.is_completed(&"prova"))


func test_rewards_are_deferred_until_claimed() -> void:
	var qm := _make_manager()
	qm.register_quest(_quest(
		[{"id": "o", "description": "X", "type": "area", "target": "z"}],
		{"xp": 60, "vaines": 150, "items": [{"id": "banda_medicinal", "count": 3}]},
	))
	qm.start_quest(&"prova")
	var xp_before := qm.game_state.stats.xp
	var vaines_before := qm.game_state.inventory.vaines
	qm.notify_area(&"z")
	assert_true(qm.is_completed(&"prova"))
	assert_eq(qm.game_state.stats.xp, xp_before, "En completar no es dona XP encara")
	assert_eq(qm.game_state.inventory.vaines, vaines_before,
		"En completar no es donen Vaines encara: cal parlar amb qui paga")
	assert_false(qm.game_state.has_item(ItemDB.banda_medicinal(), 1),
		"Els objectes no apareixen a l'inventari en completar")
	assert_true(qm.has_pending_reward(&"prova"), "La recompensa ha de quedar pendent")
	assert_true(qm.claim_reward(&"prova"), "Qui paga la pot cobrar")
	assert_eq(qm.game_state.stats.xp, xp_before + 60)
	assert_eq(qm.game_state.inventory.vaines, vaines_before + 150)
	assert_true(qm.game_state.has_item(ItemDB.banda_medicinal(), 3))
	assert_false(qm.has_pending_reward(&"prova"))
	assert_false(qm.claim_reward(&"prova"), "No es pot cobrar dues vegades")
	assert_eq(qm.game_state.inventory.vaines, vaines_before + 150,
		"Una segona reclamació no ha de tornar a pagar")


## Un termini absolut (`deadline_day`/`deadline_hour`) es compta des de l'inici
## de la partida, no des de quan s'inicia o s'accepta la missió.
func test_absolute_deadline_is_day_4_at_8() -> void:
	var qm := _make_manager()
	var clock: Node = load("res://scripts/day_night.gd").new()
	clock.day = 1
	clock.time_of_day = 8.0
	qm.clock = clock
	track(clock)
	qm.register_quest({
		"id": "prova",
		"name": "Missió amb data fixa",
		"description": "Descripció",
		"deadline_day": 4,
		"deadline_hour": 8.0,
		"objectives": [{"id": "o", "description": "X", "type": "flag", "target": "fet"}],
	})
	assert_true(absf(qm.deadline_hours(&"prova") - 80.0) < 0.01,
		"El dia 4 a les 8:00 és l'hora total 80")
	qm.start_quest(&"prova")
	clock.day = 4
	clock.time_of_day = 7.99
	qm.check_deadlines()
	assert_true(qm.is_active(&"prova"), "Abans de les 8:00 del dia 4 encara és a temps")
	clock.time_of_day = 8.0
	qm.check_deadlines()
	assert_true(qm.is_failed(&"prova"), "El dia 4 a les 8:00 la missió fracassa")


## Un termini relatiu comença a comptar quan es compleix el flag d'inici (per
## exemple, en acceptar l'encàrrec) i, en vencer, fracassa i no paga res.
func test_quest_deadline_start_flag_expires_and_pays_nothing() -> void:
	var qm := _make_manager()
	var clock: Node = load("res://scripts/day_night.gd").new()
	clock.day = 1
	clock.time_of_day = 8.0
	qm.clock = clock
	track(clock)
	qm.register_quest({
		"id": "prova",
		"name": "Missió amb termini",
		"description": "Descripció",
		"deadline_days": 3,
		"deadline_start_flag": "parlar_amb_alcalde",
		"on_fail_effects": [{"flag": "alcalde_guardia_enviat", "value": true}],
		"objectives": [{"id": "o", "description": "X", "type": "flag", "target": "fet"}],
		"rewards": {"vaines": 100},
	})
	qm.start_quest(&"prova")
	assert_eq(qm.deadline_remaining_days(&"prova"), -1,
		"El termini no ha de comptar abans d'acceptar l'encàrrec")
	clock.day = 5
	qm.check_deadlines()
	assert_true(qm.is_active(&"prova"), "Sense el flag d'inici el termini no corre")
	qm.dialogue_manager.set_flag("parlar_amb_alcalde", true)
	assert_eq(qm.deadline_remaining_days(&"prova"), 3,
		"En acceptar l'encàrrec queden tres dies de joc")
	# Tenir una altra missió activa no atura el termini de la primera.
	qm.register_quest({"id": "altra", "name": "Altra", "description": "",
		"objectives": [{"id": "o", "description": "", "type": "area", "target": "lluny"}]})
	qm.start_quest(&"altra")
	assert_eq(qm.get_active_quest(), &"altra", "La prova queda en segon pla")
	clock.day = 8
	clock.time_of_day = 8.0
	qm.check_deadlines()
	assert_true(qm.is_failed(&"prova"), "El termini continua encara que no es seguesqui")
	assert_true(bool(qm.dialogue_manager.get_flag("alcalde_guardia_enviat", false)),
		"En fracassar s'han d'aplicar els efectes declarats al JSON")
	assert_false(qm.has_pending_reward(&"prova"), "Una missió fallida no genera recompensa")
	assert_false(qm.claim_reward(&"prova"), "No es pot cobrar una missió fallida")
	assert_eq(qm.game_state.inventory.vaines, 0,
		"Els diners no s'han de pagar si el termini ha vençut")


## Seguir una missió només canvia el HUD: les altres en curs no s'aturen.
func test_background_quests_keep_counting() -> void:
	var qm := _make_manager()
	for id in ["principal", "fons"]:
		var target: String = "z_" + id
		qm.register_quest({"id": id, "name": id, "description": "", "rewards": {"vaines": 5},
			"objectives": [
				{"id": "zona", "description": "", "type": "area", "target": target},
				{"id": "flag", "description": "", "type": "flag", "target": "f_" + id, "value": true},
			]})
	qm.start_quest(&"fons")
	qm.start_quest(&"principal")
	assert_eq(qm.get_active_quest(), &"principal", "La nova és la que se segueix")
	assert_eq(qm.get_active_quests().size(), 2, "Totes dues continuen en curs")
	qm.notify_area(&"z_fons")
	qm.dialogue_manager.set_flag("f_fons", true)
	assert_true(qm.is_completed(&"fons"))
	assert_true(qm.has_pending_reward(&"fons"), "La recompensa no es pot perdre")
	assert_eq(qm.get_active_quest(), &"principal", "Acabar-ne una altra no canvia la seguida")
	assert_true(qm.start_quest(&"principal"), "Seguir una missió en curs sempre es pot")


## Una missió amb `"auto_track": false` que s'auto-inicia en agafar un objecte
## entra en curs sense canviar la que se segueix (agafar el contracte GA del
## clavegueram no ha de treure el HUD de la missió en curs); seguir-la a mà des
## del diari sí que la canvia. Sense cap missió seguida, tampoc no en comença
## a seguir cap de sola.
func test_item_started_quest_without_auto_track_keeps_the_followed_one() -> void:
	var contracte := {"id": "contracte", "name": "Contracte", "description": "",
		"auto_track": false, "start_on_item": "nota_contracte",
		"objectives": [{"id": "o", "description": "", "type": "area", "target": "z_contracte"}]}
	var qm := _make_manager()
	qm.register_quest({"id": "principal", "name": "Principal", "description": "",
		"objectives": [{"id": "o", "description": "", "type": "area", "target": "z_principal"}]})
	qm.register_quest(contracte)
	qm.start_quest(&"principal")
	qm.game_state.force_add_item(ItemDB.by_id(&"nota_contracte"), 1)
	assert_true(qm.is_active(&"contracte"), "La missió comença igualment en agafar l'objecte")
	assert_eq(qm.get_active_quest(), &"principal",
		"Sense auto_track no roba el seguiment a la missió en curs")
	assert_true(qm.start_quest(&"contracte"))
	assert_eq(qm.get_active_quest(), &"contracte", "Seguir-la a mà sí que la canvia")
	var sense_seguida := _make_manager()
	sense_seguida.register_quest(contracte)
	sense_seguida.game_state.force_add_item(ItemDB.by_id(&"nota_contracte"), 1)
	assert_true(sense_seguida.is_active(&"contracte"))
	assert_eq(sense_seguida.get_active_quest(), &"",
		"Si no se seguia cap missió, tampoc no en comença a seguir cap de sola")


func test_finishing_tracked_quest_follows_another_after_the_reward() -> void:
	var qm := _make_manager()
	for id in ["principal", "fons"]:
		qm.register_quest({"id": id, "name": id, "description": "", "rewards": {"vaines": 5},
			"objectives": [{"id": "o", "description": "", "type": "area", "target": "z_" + id}]})
	qm.start_quest(&"fons")
	qm.start_quest(&"principal")
	qm.notify_area(&"z_principal")
	assert_eq(qm.get_active_quest(), &"", "Primer el HUD recorda la recompensa pendent")
	assert_true(qm.claim_reward(&"principal"))
	assert_eq(qm.get_active_quest(), &"fons")


## El cas que perdia la recompensa: resoldre el Motel seguint una altra missió.
func test_motel_reward_survives_following_another_quest() -> void:
	var qm := _make_manager()
	qm.load_quests()
	assert_true(qm.load_quest_file("res://quests/motel/rescat_motel.json"))
	qm.start_quest(&"rescat_motel")
	qm.start_quest(&"despertar")
	qm.dialogue_manager.set_flag("motel_encarrec_acceptat", true)
	qm.dialogue_manager.set_flag("motel_resolt", true)
	assert_true(qm.has_pending_reward(&"rescat_motel"), "L'Elías ha de poder pagar")


## Una partida antiga tenia les missions de fons aturades com a disponibles.
func test_old_save_resumes_paused_quests() -> void:
	var qm := _make_manager()
	qm.register_quest(_quest([
		{"id": "a", "description": "", "type": "flag", "target": "fa", "value": true},
		{"id": "b", "description": "", "type": "flag", "target": "fb", "value": true},
	]))
	qm.start_quest(&"prova")
	qm.dialogue_manager.set_flag("fa", true)
	var data := qm.to_save_data()
	data.erase("tracked")
	data["status"]["prova"] = QuestManager.Status.AVAILABLE
	qm.dialogue_manager.set_flag("fb", true)
	assert_true(qm.restore_from_save_data(data))
	assert_true(qm.is_completed(&"prova"), "El que es va fer mentre estava aturada ha de comptar")


## Carregar una partida ha de deixar seguida la mateixa missió, encara que una
## altra s'hagi d'engegar per un flag (com la Successió en partides antigues).
func test_loading_keeps_the_followed_quest() -> void:
	for old_save in [false, true]:
		var qm := _make_manager()
		var objective := [{"id": "o", "description": "", "type": "area", "target": "z"}]
		qm.register_quest({"id": "a", "name": "A", "description": "", "objectives": objective})
		qm.register_quest({"id": "b", "name": "B", "description": "", "objectives": objective})
		qm.register_quest({"id": "per_flag", "name": "F", "description": "",
			"start_on_flag": ["marxat"], "objectives": objective})
		qm.dialogue_manager.set_flag("marxat", true)
		qm.start_quest(&"b")
		if not old_save:
			qm.start_quest(&"a")
			qm.start_quest(&"b")
		var data: Dictionary = JSON.parse_string(JSON.stringify(qm.to_save_data()))
		if old_save:
			data.erase("tracked")
			data["status"]["per_flag"] = QuestManager.Status.AVAILABLE
		assert_true(qm.restore_from_save_data(data))
		assert_eq(qm.get_active_quest(), &"b")
		assert_true(qm.is_active(&"per_flag"))


func test_failed_quest_cannot_be_completed() -> void:
	var qm := _make_manager()
	qm.register_quest(_quest(
		[{"id": "o", "description": "X", "type": "area", "target": "z"}],
		{"vaines": 100},
	))
	qm.start_quest(&"prova")
	assert_true(qm.fail_quest(&"prova"))
	assert_false(qm.complete_quest(&"prova"), "Una missió fallida no es pot ressuscitar")
	assert_true(qm.is_failed(&"prova"))
	assert_false(qm.has_pending_reward(&"prova"))


## Un diàleg amb `start_quest` es pot repetir: no ha de reobrir res tancat.
func test_finished_quests_cannot_be_restarted() -> void:
	var qm := _make_manager()
	for id in ["feta", "fallida"]:
		qm.register_quest({"id": id, "name": id, "description": "", "rewards": {"vaines": 5},
			"objectives": [{"id": "o", "description": "", "type": "area", "target": id}]})
		qm.start_quest(StringName(id))
	qm.notify_area(&"feta")
	qm.fail_quest(&"fallida")
	assert_false(qm.start_quest(&"feta"))
	assert_true(qm.is_completed(&"feta"))
	assert_false(qm.start_quest(&"fallida"))
	assert_true(qm.is_failed(&"fallida"))
	assert_false(qm.fail_quest(&"fallida"), "Només pot fracassar un cop")


func test_completed_quest_not_recompleted() -> void:
	var qm := _make_manager()
	qm.register_quest(_quest([{"id": "o", "description": "X", "type": "area", "target": "z"}], {"vaines": 100}))
	qm.start_quest(&"prova")
	qm.notify_area(&"z")
	assert_true(qm.is_completed(&"prova"))
	assert_true(qm.claim_reward(&"prova"))
	var vaines_after := qm.game_state.inventory.vaines
	qm.notify_area(&"z")  # no ha de tornar a donar recompensa
	qm.claim_reward(&"prova")
	assert_eq(qm.game_state.inventory.vaines, vaines_after)
	assert_true(qm.get_completed_quests().has(&"prova"))

func test_load_quests_from_custom_directory() -> void:
	var qm := _make_manager()
	var count := qm.load_quests("res://quests/introduccio/")
	assert_eq(count, 2, "La introducciÃ³ ha de tenir dues missions")
	assert_false(qm.get_quest(&"coneix_la_gent").is_empty(), "S'ha de carregar coneix_la_gent")
	assert_false(qm.get_quest(&"financament_empresa").is_empty(), "S'ha de carregar financament_empresa")
	assert_true(qm.has_active_quest(), "La primera missiÃ³ s'auto-inicia")


func test_load_quests_main_directory_has_despertar_available() -> void:
	var qm := _make_manager()
	qm.register_quest(_quest([]))
	var count := qm.load_quests()
	assert_gt(count, 2, "Despertar, successio i els encàrrecs secundaris")
	assert_false(qm.get_quest(&"despertar").is_empty(), "S'ha de carregar despertar")
	assert_false(qm.get_quest(&"successio").is_empty(), "S'ha de carregar successio")
	assert_false(qm.has_active_quest(), "Cap de les dues no s'auto-inicia: les inicien els diàlegs")
	assert_true(qm.is_quest_available_in_log(&"despertar"),
		"Despertar ha de sortir disponible fins que un diàleg la iniciï")
	for file in DirAccess.get_files_at("res://quests/"):
		var id := StringName(file.get_basename())
		if id != &"despertar":
			assert_false(qm.is_quest_available_in_log(id), "%s no surt abans d'hora" % id)
	assert_false(qm.is_quest_available_in_log(&"successio"),
		"La Successió no ha de sortir disponible abans que l'Alcalde marxi o mori")
	assert_true(qm.start_quest(&"despertar"), "El diàleg ha de poder iniciar-la")
	assert_true(qm.is_active(&"despertar"))


func test_start_origin_quest_loads_and_completes_merchant_mission() -> void:
	var qm := _make_manager()
	assert_true(qm.start_origin_quest(Origin.MERCHANT))
	assert_true(qm.is_active(&"origen_mercader"))
	assert_eq(qm.get_objectives(&"origen_mercader").size(), 2)
	qm.game_state.inventory.add_vaines(5000)
	assert_false(qm.is_completed(&"origen_mercader"), "Encara falten les dues faccions")
	qm.game_state.relations.set_relation(Faction.JESUITES, 50)
	qm.game_state.relations.set_relation(Faction.BARONS_DE_JEREZ, 50)
	assert_true(qm.is_completed(&"origen_mercader"))


func test_other_origin_quests_stay_pending() -> void:
	for origin_id in [Origin.SLAVER, Origin.DIPLOMAT, Origin.SCIENTIST]:
		var qm := _make_manager()
		assert_true(qm.start_origin_quest(origin_id), "Cada origen ha de carregar la seva missió")
		var qid := Origin.quest_id(origin_id)
		assert_true(qm.is_active(qid))
		assert_false(qm.is_completed(qid), "Aquesta missió encara no és completable")


func test_objective_show_if_hides_until_condition() -> void:
	var qm := _make_manager()
	qm.register_quest(_quest([
		{"id": "primer", "description": "Parla", "type": "flag", "target": "parlat"},
		{"id": "segon", "description": "Fes", "type": "flag", "target": "fet",
			"show_if": {"flag": "parlat", "value": true}},
	]))
	qm.start_quest(&"prova")
	assert_true(qm.objective_visible(&"prova", "primer"), "Un objectiu sense show_if sempre es veu")
	assert_false(qm.objective_visible(&"prova", "segon"),
		"Un objectiu amb show_if s'amaga fins que es compleix la condició")
	qm.dialogue_manager.set_flag("parlat", true)
	assert_true(qm.objective_visible(&"prova", "segon"),
		"En complir la condició, l'objectiu es fa visible")


func test_despertar_flow_reveals_objectives_in_order() -> void:
	var qm := _make_manager()
	qm.load_quests()
	assert_true(qm.start_quest(&"despertar"), "El Doctor Garcia ha d'iniciar la missió")
	assert_true(qm.objective_visible(&"despertar", "parlar_amb_alcalde"))
	assert_false(qm.objective_visible(&"despertar", "activar_inhibidor"),
		"L'Inhibidor no es revela abans de parlar amb l'Alcalde")
	qm.dialogue_manager.set_flag("parlar_amb_alcalde", true)
	assert_true(qm.objective_visible(&"despertar", "activar_inhibidor"),
		"En parlar amb l'Alcalde es revela l'objectiu de l'Inhibidor")
	assert_false(qm.objective_visible(&"despertar", "tornar_alcalde"))
	qm.dialogue_manager.set_flag("tt_inhib_dialeg", true)
	assert_true(qm.objective_visible(&"despertar", "tornar_alcalde"),
		"En activar l'Inhibidor es revela l'objectiu de tornar")
	assert_false(qm.is_completed(&"despertar"), "Fins a tornar a l'Alcalde la missió no s'acaba")
	qm.dialogue_manager.set_flag("tt_inhib_ja_parlat", true)
	assert_true(qm.is_completed(&"despertar"), "En tornar a parlar amb l'Alcalde s'acaba la missió")
