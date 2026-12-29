@tool
extends McpTestSuite
## Proves de l'avís del que el jugador rep per diàleg: objectes, Vaines, XP i
## curació, incloent-hi les recompenses de missió cobrades amb
## `claim_quest_reward`. També comprova que el HUD escolta el senyal i el
## mostra per damunt del modal.

const DIALOGUE_MANAGER := "res://scripts/dialogue_manager.gd"
const QUEST_MANAGER := "res://scripts/quest_manager.gd"
const REWARD_NOTICE := "res://scripts/reward_notice.gd"
const HUD := "res://scripts/hud.gd"


func suite_name() -> String:
	return "dialogue_rewards"


func _make_context() -> Dictionary:
	var gs: GameState = load("res://scripts/game_state.gd").new()
	gs.stats = CharacterStats.new()
	gs.health = Health.new()
	gs.health.setup(gs.stats)
	gs.inventory = Inventory.new()
	gs.inventory.max_weight = gs.carry_capacity()
	gs.relations = FactionRelations.new()
	var dm: DialogueManager = load(DIALOGUE_MANAGER).new()
	dm.game_state = gs
	var qm: QuestManager = load(QUEST_MANAGER).new()
	qm.game_state = gs
	qm.dialogue_manager = dm
	qm._connect_events()
	dm.quest_manager = qm
	track(gs)
	track(dm)
	track(qm)
	return {"gs": gs, "dm": dm, "qm": qm}


func _capture_rewards(dm: DialogueManager) -> Array:
	var captured: Array = []
	dm.rewards_received.connect(func(entries: Array) -> void:
		captured.append(entries)
	)
	return captured


func test_dialogue_effects_emit_items_vaines_and_xp() -> void:
	var ctx := _make_context()
	var gs: GameState = ctx["gs"]
	var dm: DialogueManager = ctx["dm"]
	var captured := _capture_rewards(dm)
	dm._apply_effects([
		{"item": "banda_medicinal", "count": 2},
		{"item": "banda_medicinal", "count": 1},
		{"vaines": 75},
		{"vaines": 25},
		{"xp": 12},
		{"xp": 8},
	])
	assert_eq(captured.size(), 1, "El lot d'efectes ha d'emetre un sol avís")
	if captured.is_empty():
		return
	var entries: Array = captured[0]
	var item_name := ItemDB.banda_medicinal().display_name
	var labels: Array[String] = []
	for entry in entries:
		labels.append(load(REWARD_NOTICE).format_entry(entry))
	assert_true(labels.has("%s ×3" % item_name), "La línia ha de mostrar l'objecte i la quantitat")
	assert_true(labels.has("+100 Vaines"), "Les Vaines repetides s'han de sumar en una línia")
	assert_true(labels.has("+20 XP"), "L'XP repetida s'ha de sumar en una línia")
	assert_eq(gs.inventory.vaines, 100, "Les Vaines s'han d'aplicar de debò")
	assert_true(gs.has_item(ItemDB.banda_medicinal(), 3), "Els objectes s'han d'aplicar de debò")


## Amb la motxilla plena, un objecte de diàleg cau a terra; no es perd.
func test_dialogue_item_is_not_lost_when_overloaded() -> void:
	var ctx := _make_context()
	var gs: GameState = ctx["gs"]
	var dm: DialogueManager = ctx["dm"]
	gs.inventory.max_weight = 0.0
	# Sense cap jugador al món no pot caure enlloc: entra igualment.
	dm._apply_effects([{"item": "pistol1"}])
	assert_true(gs.has_item(&"pistola_plom"), "L'objecte no es pot perdre")
	var tree := Engine.get_main_loop() as SceneTree
	var player := Node3D.new()
	player.add_to_group("player")
	tree.root.add_child(player)
	var captured := _capture_rewards(dm)
	dm._apply_effects([{"item": "banda_medicinal", "count": 2}])
	assert_false(gs.has_item(&"banda_medicinal"), "No hi cap")
	var dropped := 0
	var parent: Node = tree.current_scene if tree.current_scene != null else tree.root
	for child in parent.get_children():
		if child is ItemPickup and child.item_id == &"banda_medicinal":
			dropped += child.count
			child.queue_free()
	assert_eq(dropped, 2, "Ha de ser a terra")
	assert_eq(captured.size(), 1)
	if not captured.is_empty():
		assert_contains(String(captured[0][0].get("name", "")), "a terra")
	tree.root.remove_child(player)
	player.queue_free()


func _captured_xp(captured: Array) -> int:
	var total := 0
	for entries in captured:
		for entry in entries:
			if String(entry.get("kind", "")) == "xp":
				total += int(entry.get("amount", 0))
	return total


## Repetir una conversa no pot donar experiència sense límit.
func test_repeatable_conversations_give_xp_once() -> void:
	var routes := {
		&"capella": ["confessio", "confessio"],
		&"mercader": ["history", "info"],
		&"innkeeper": ["virus"], &"guarda": ["loot"], &"viatger": ["tip"],
	}
	for npc_id in routes:
		var ctx := _make_context()
		var dm: DialogueManager = ctx["dm"]
		var captured := _capture_rewards(dm)
		var after_first := 0
		for pass_index in range(3):
			assert_true(dm.start_dialogue(npc_id, ""))
			for node_id in routes[npc_id]:
				dm._load_node(node_id)
				if node_id == "confessio":
					# Passa pàgines i tria sempre la primera resposta fins al final.
					for step in range(12):
						dm.select_choice(0)
			dm.end_dialogue()
			if pass_index == 0:
				after_first = _captured_xp(captured)
		assert_gt(after_first, 0, "%s ha de donar XP el primer cop" % npc_id)
		assert_eq(_captured_xp(captured), after_first, "%s no n'ha de donar més" % npc_id)


func test_spend_vaines_and_flags_do_not_emit_reward_notice() -> void:
	var ctx := _make_context()
	var gs: GameState = ctx["gs"]
	var dm: DialogueManager = ctx["dm"]
	gs.inventory.add_vaines(100)
	var captured := _capture_rewards(dm)
	dm._apply_effects([
		{"spend_vaines": 30},
		{"flag": "prova_flag", "value": true},
	])
	assert_eq(captured.size(), 0, "Gastar Vaines o posar un flag no és rebre res")
	assert_eq(gs.inventory.vaines, 70, "La despesa s'ha d'aplicar igualment")


func test_heal_effect_reports_actual_healing() -> void:
	var ctx := _make_context()
	var gs: GameState = ctx["gs"]
	var dm: DialogueManager = ctx["dm"]
	gs.health.set_current_hp(gs.health.max_hp() - 40.0)
	var before := gs.health.current_hp()
	var captured := _capture_rewards(dm)
	dm._apply_effects([{"heal": 30}])
	var healed := roundi(gs.health.current_hp() - before)
	assert_true(healed > 0, "La curació ha d'haver restaurat salut")
	assert_eq(captured.size(), 1, "Curar amb un diàleg ha d'avisar del que s'ha rebut")
	if not captured.is_empty():
		var entries: Array = captured[0]
		assert_eq(String(entries[0].get("kind", "")), "heal")
		assert_eq(int(entries[0].get("amount", 0)), healed, "L'avís ha de portar la salut real recuperada")


func test_quest_reward_claim_is_included_in_dialogue_notice_once() -> void:
	var ctx := _make_context()
	var gs: GameState = ctx["gs"]
	var dm: DialogueManager = ctx["dm"]
	var qm: QuestManager = ctx["qm"]
	qm.register_quest({
		"id": "prova",
		"name": "Missió de prova",
		"description": "",
		"objectives": [{"id": "o", "description": "X", "type": "area", "target": "z"}],
		"rewards": {
			"xp": 60,
			"vaines": 150,
			"items": [{"id": "banda_medicinal", "count": 3}],
		},
	})
	qm.start_quest(&"prova")
	qm.notify_area(&"z")
	var captured := _capture_rewards(dm)
	dm._apply_effects([{"claim_quest_reward": "prova"}])
	assert_eq(captured.size(), 1, "Cobrar la recompensa pel diàleg ha d'emetre un avís")
	if not captured.is_empty():
		var entries: Array = captured[0]
		var labels: Array[String] = []
		for entry in entries:
			labels.append(load(REWARD_NOTICE).format_entry(entry))
		assert_true(labels.has("%s ×3" % ItemDB.banda_medicinal().display_name),
			"L'avís ha d'incloure els objectes de la missió")
		assert_true(labels.has("+150 Vaines"), "L'avís ha d'incloure les Vaines de la missió")
		assert_true(labels.has("+60 XP"), "L'avís ha d'incloure l'XP de la missió")
	assert_true(gs.has_item(ItemDB.banda_medicinal(), 3), "La recompensa s'ha de cobrar de debò")
	dm._apply_effects([{"claim_quest_reward": "prova"}])
	assert_eq(captured.size(), 1, "Una segona reclamació no ha de tornar a avisar de res")


func test_reward_notice_formats_and_queues_batches() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var notice: Control = load(REWARD_NOTICE).new()
	tree.root.add_child(notice)
	track(notice)
	var batch_one := [
		{"kind": "item", "name": "Pistola de plom", "count": 1},
		{"kind": "item", "name": "Municions de plom", "count": 40},
		{"kind": "vaines", "amount": 100},
	]
	notice.show_rewards(batch_one)
	assert_true(notice.is_showing(), "L'avís s'ha de mostrar")
	var lines: Array[String] = notice.get_current_lines()
	assert_eq(lines.size(), 3, "Cada recompensa ha de tenir la seva línia")
	assert_eq(lines[0], "Pistola de plom", "Un sol objecte no porta ×1")
	assert_eq(lines[1], "Municions de plom ×40", "Els apilables mostren la quantitat")
	assert_eq(lines[2], "+100 Vaines", "Les Vaines es mostren amb el signe +")
	assert_true(notice.z_index >= 100, "L'avís ha de quedar per damunt del modal de diàleg")
	# Un segon lot mentre el primer encara és visible espera el seu torn.
	notice.show_rewards([{"kind": "heal", "amount": 25}])
	assert_eq(notice.get_current_lines()[0], "Pistola de plom",
		"Mentre el primer avís és visible no se substitueix")
	if notice._tween != null:
		notice._tween.kill()
	notice._finish_current()
	assert_eq(notice.get_current_lines(), ["+25 PV"] as Array[String],
		"En acabar el primer avís apareix el següent de la cua")


func test_hud_shows_received_notice_when_dialogue_manager_emits() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var hud: CanvasLayer = load(HUD).new()
	tree.root.add_child(hud)
	track(hud)
	DialogueManager.rewards_received.emit([
		{"kind": "item", "id": "banda_medicinal", "name": "Banda medicinal", "count": 2},
		{"kind": "vaines", "amount": 25},
	])
	assert_true(hud._reward_notice != null, "El HUD ha de crear l'avís de recepció")
	if hud._reward_notice == null:
		return
	assert_true(hud._reward_notice.is_showing(), "El senyal de diàleg ha de disparar l'avís")
	var lines: Array[String] = hud._reward_notice.get_current_lines()
	assert_true(lines.has("Banda medicinal ×2"), "L'avís del HUD ha de llistar els objectes")
	assert_true(lines.has("+25 Vaines"), "L'avís del HUD ha de llistar les Vaines")
	tree.root.remove_child(hud)
	hud.queue_free()
