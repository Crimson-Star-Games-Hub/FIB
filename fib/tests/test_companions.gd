@tool
extends McpTestSuite
## Proves del sistema d'**acompanyants** i dels encontres d'assalt:
## conversió d'NPC en aliat, seguiment amb catch-up, combat contra hostils,
## foc amic, acompanyants essencials, final d'encontre i recompenses.

const ENCOUNTER_SCRIPT := "res://scripts/assault_encounter.gd"


class TestNpc:
	extends NPC

	func _build_visuals() -> void:
		pass

	func _build_prompt() -> void:
		pass

	func _build_name_label() -> void:
		pass

	func _build_intimidation_marker() -> void:
		pass

	func _build_detection_area() -> void:
		pass

	func _connect_day_night() -> void:
		pass

	func _spawn_corpse_loot() -> void:
		pass

	func _persist_death() -> void:
		pass


func suite_name() -> String:
	return "companions"


func _make_npc(tree: SceneTree, pos: Vector3, max_hp: float = 100.0,
		faction: StringName = &"") -> NPC:
	var npc := TestNpc.new()
	npc.max_hp = max_hp
	npc.attack_damage = 12.0
	npc.attack_range = 1.7
	npc.attack_cooldown = 1.0
	npc.chase_speed = 4.0
	npc.sleeps_at_night = false
	npc.patrol_route = []
	npc.patrol_speed = 0.0
	npc.faction = faction
	npc.position = pos
	track(npc)
	tree.root.add_child(npc)
	return npc as NPC


func _make_player(tree: SceneTree, pos: Vector3 = Vector3.ZERO) -> Node3D:
	var player := Node3D.new()
	player.add_to_group("player")
	player.position = pos
	track(player)
	tree.root.add_child(player)
	return player


func _free_npc(tree: SceneTree, npc: Node) -> void:
	if npc == null or not is_instance_valid(npc):
		return
	if npc.get_parent() == tree.root:
		tree.root.remove_child(npc)
	npc.queue_free()


func test_make_companion_and_end_companion() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var npc := _make_npc(tree, Vector3(0, 0, 0))
	assert_false(npc.is_companion, "Comença com a NPC normal")
	npc.make_companion(&"vandalo", true)
	assert_true(npc.is_companion, "make_companion l'ha de marcar com a acompanyant")
	assert_true(npc.is_in_group("companions"), "Ha d'entrar al grup companions")
	assert_eq(npc.combat_team, &"vandalo", "Ha de conservar l'equip de combat")
	assert_false(npc.is_hostile(), "Un acompanyant no és hostil")
	assert_true(npc.is_active_companion(), "Ha de constar com a acompanyant actiu")
	npc.end_companion()
	assert_false(npc.is_companion, "end_companion l'ha de treure del mode acompanyant")
	assert_false(npc.is_in_group("companions"), "Ha de sortir del grup companions")
	_free_npc(tree, npc)


func test_former_companion_is_immune_to_player_for_five_seconds() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var npc := _make_npc(tree, Vector3(0, 0, 0), 100.0)
	npc.make_companion(&"vandalo", false)
	npc.end_companion()
	assert_true(npc.is_immune_to_player(), "En deixar de ser acompanyant ha de ser immune un moment")
	assert_true(npc.is_in_group("former_companions"), "Ha d'entrar al grup d'antics acompanyants")
	var left := npc._player_immune_until - Time.get_ticks_msec()
	assert_true(left > 4500 and left <= 5000, "La immunitat ha de dur 5 segons (en queden %d ms)" % left)
	var hp := npc.health.current_hp()
	assert_eq(npc.take_damage(Attribute.PLOM, 40.0), 0.0,
		"Durant la immunitat el tret del jugador no li ha de fer mal")
	assert_eq(npc.health.current_hp(), hp, "La vida no ha de canviar")
	assert_false(npc.is_hostile(), "Tampoc no s'ha de tornar hostil")
	# Un cop passat el termini, torna a ser vulnerable com qualsevol NPC.
	npc._player_immune_until = Time.get_ticks_msec() - 1
	assert_false(npc.is_immune_to_player())
	assert_gt(npc.take_damage(Attribute.PLOM, 40.0), 0.0,
		"Passats els 5 segons ja se li pot fer mal")
	assert_true(npc.is_hostile(), "I es defensa com sempre")
	_free_npc(tree, npc)


func test_companions_and_hostiles_choose_each_other_as_targets() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var player := _make_player(tree, Vector3(0, 0, 25))
	var ally := _make_npc(tree, Vector3(0, 0, 1))
	ally.make_companion(&"vandalo", false)
	var enemy := _make_npc(tree, Vector3(0, 0, 3))
	enemy.faction = &"raso"
	enemy.make_hostile()
	# L'acompanyant tria l'hostil proper (el jugador és lluny).
	assert_eq(ally._companion._nearest_hostile_npc(), enemy,
		"L'acompanyant ha de triar l'NPC hostil proper com a blanc")
	# L'hostil també pot triar l'acompanyant en lloc del jugador.
	enemy._hostility.combat_target = null
	enemy._hostility._combat_target_timer = 0.0
	enemy._hostility._select_hostile_target(0.0)
	assert_eq(enemy._hostility.combat_target, ally,
		"L'hostil ha de poder atacar l'acompanyant proper")
	_free_npc(tree, ally)
	_free_npc(tree, enemy)
	_free_npc(tree, player)


func test_friendly_fire_and_damage_between_teams() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var ally := _make_npc(tree, Vector3(0, 0, 0), 100.0)
	ally.make_companion(&"vandalo", false)
	var enemy := _make_npc(tree, Vector3(0, 0, 2), 100.0)
	enemy.faction = &"raso"
	enemy.make_hostile()
	var hp_before_ff := ally.health.current_hp()
	var ff := ally.take_damage(Attribute.VIOLENCIA, 30.0)
	assert_eq(ff, 0.0, "El jugador no ha de fer mal a un acompanyant (foc amic)")
	assert_eq(ally.health.current_hp(), hp_before_ff, "La vida de l'acompanyant no ha de canviar")
	var enemy_hit := ally.take_damage_from(Attribute.PLOM, 20.0, &"raso")
	assert_true(enemy_hit > 0.0, "Un atac d'un equip contrari sí que fa mal a l'acompanyant")
	assert_true(ally.health.current_hp() < hp_before_ff, "L'acompanyant ha de perdre vida")
	var flag_name := "test_companion_attack_flag"
	var dm := tree.root.get_node_or_null("DialogueManager")
	if dm != null:
		dm.set_flag(flag_name, false)
	enemy.attack_flag = StringName(flag_name)
	var hp_enemy := enemy.health.current_hp()
	var hit := enemy.take_damage_from(Attribute.VIOLENCIA, 15.0, &"vandalo")
	assert_true(hit > 0.0, "L'atac d'un acompanyant ha de fer mal a l'hostil")
	assert_true(enemy.health.current_hp() < hp_enemy, "L'hostil ha de perdre vida")
	if dm != null:
		assert_false(bool(dm.get_flag(flag_name, false)),
			"Un atac d'acompanyant no ha d'activar el flag d'agressió del jugador")
		dm.set_flag(flag_name, false)
	_free_npc(tree, ally)
	_free_npc(tree, enemy)


func test_essential_companion_survives_lethal_damage() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var ally := _make_npc(tree, Vector3(0, 0, 0), 50.0)
	ally.make_companion(&"vandalo", true)
	ally.take_damage_from(Attribute.VIOLENCIA, 999.0, &"raso")
	assert_false(ally.is_dead(), "L'acompanyant essencial no ha de morir")
	assert_true(ally.health.current_hp() >= 1.0, "Ha de quedar-se a 1 PV com a mínim")
	_free_npc(tree, ally)


func test_companion_follows_catches_up_and_fights() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var player := _make_player(tree, Vector3(0, 0, 0))
	var ally := _make_npc(tree, Vector3(25, 0, 0))
	ally.make_companion(&"vandalo", false)
	ally._companion._companion_follow_tick(0.016)
	assert_true(ally.global_position.distance_to(player.global_position) < 4.0,
		"Si l'acompanyant és lluny del jugador ha de fer catch-up al seu costat")
	var enemy := _make_npc(tree, ally.global_position + Vector3(0, 0, 1.1), 100.0)
	enemy.faction = &"raso"
	enemy.make_hostile()
	var hp_before := enemy.health.current_hp()
	ally._hostility.npc_attack_timer = 0.0
	ally.attack_damage = 12.0
	ally._companion._companion_combat_tick(enemy, 0.016)
	assert_eq(enemy.health.current_hp(), hp_before, "El cop s'ha de veure venir abans de fer mal")
	for i in range(80):
		ally._companion._companion_combat_tick(enemy, 0.016)
	assert_true(enemy.health.current_hp() < hp_before,
		"L'acompanyant ha de fer mal a l'hostil amb el seu atac")
	_free_npc(tree, ally)
	_free_npc(tree, enemy)
	_free_npc(tree, player)


func test_assault_encounter_finishes_and_sets_flags() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var dm: Node = tree.root.get_node_or_null("DialogueManager")
	if dm == null:
		skip("No hi ha DialogueManager")
		return
	var old_in_progress: Variant = dm.get_flag("test_assalt_en_curs", false)
	var old_victory: Variant = dm.get_flag("test_assalt_guanyat", false)
	dm.set_flag("test_assalt_en_curs", true)
	dm.set_flag("test_assalt_guanyat", false)
	var encounter = load(ENCOUNTER_SCRIPT).new()
	encounter.name = "TestEncounter"
	encounter.configure(&"test", &"vandalo", &"raso",
		&"test_assalt_en_curs", &"test_assalt_guanyat")
	track(encounter)
	tree.root.add_child(encounter)
	var companion := _make_npc(tree, Vector3(0, 0, 0), 100.0)
	var primary := _make_npc(tree, Vector3(2, 0, 0), 100.0)
	var enemy_a := _make_npc(tree, Vector3(0, 0, 4), 30.0)
	var enemy_b := _make_npc(tree, Vector3(2, 0, 4), 30.0)
	enemy_a.faction = &"raso"
	enemy_b.faction = &"raso"
	encounter.track_enemy(enemy_a)
	encounter.track_enemy(enemy_b)
	encounter.track_companion(companion, false)
	encounter.track_companion(primary, true)
	encounter.set_primary_companion(primary, Vector3(0, 0, 10), 0.0)
	assert_true(companion.is_companion, "El company ha d'entrar en mode acompanyant")
	encounter.begin()
	assert_true(enemy_a.is_hostile() and enemy_b.is_hostile(),
		"En començar l'encontre els enemics s'han de tornar hostils")
	assert_eq(encounter.alive_enemy_count(), 2, "Han de quedar dos enemics vius")
	enemy_a.take_damage_from(Attribute.VIOLENCIA, 999.0, &"vandalo")
	assert_eq(encounter.alive_enemy_count(), 1, "En morir un enemic ha de baixar el comptador")
	enemy_b.take_damage_from(Attribute.VIOLENCIA, 999.0, &"vandalo")
	encounter._check_victory()
	assert_true(encounter.is_finished(), "En morir tots els enemics l'encontre ha d'acabar")
	assert_true(bool(dm.get_flag("test_assalt_guanyat", false)),
		"Ha d'activar el flag de victòria")
	assert_false(bool(dm.get_flag("test_assalt_en_curs", true)),
		"Ha de desactivar el flag en curs")
	assert_false(primary.is_companion, "Els acompanyants han de deixar el mode en victòria")
	assert_true(primary.global_position.distance_to(Vector3(0, 0, 10)) < 0.01,
		"L'acompanyant principal s'ha de col·locar al lloc de victòria")
	dm.set_flag("test_assalt_en_curs", old_in_progress)
	dm.set_flag("test_assalt_guanyat", old_victory)
	_free_npc(tree, companion)
	_free_npc(tree, primary)
	_free_npc(tree, enemy_a)
	_free_npc(tree, enemy_b)


## Un acompanyant no entra en pànic quan el jugador ataca algú, i en acabar
## l'encontre ha de poder parlar-se amb ell a l'instant (sense fugir ni amagar-se).
func test_companion_is_not_affected_by_panic_and_can_talk_after_ending() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var ally := _make_npc(tree, Vector3(0, 0, 0))
	ally.display_name = "Javier"
	ally.dialogue_id = &"vandal_lider"
	ally.make_companion(&"vandalo", false)
	var victim := _make_npc(tree, Vector3(1, 0, 0), 10.0, &"raso")
	victim.make_hostile()
	ally.flee_from_threat(Vector3.ZERO)
	assert_false(ally.is_fleeing(), "Un acompanyant no ha de fugir del perill")
	var panic: Node = tree.root.get_node_or_null("NpcPanic")
	if panic != null and panic.has_method("provoke"):
		panic.call("provoke", victim, Vector3.ZERO)
		assert_false(ally.is_fleeing(),
			"El pànic dels neutrals ha d'ignorar els acompanyants del jugador")
	# Fins i tot si arrossega un estat de fugida, end_companion el neteja.
	ally._fleeing = true
	ally._flee_hidden = true
	ally.end_companion()
	assert_false(ally.is_fleeing(), "En deixar de ser acompanyant no ha de fugir")
	assert_false(ally.is_hiding(), "En deixar de ser acompanyant no ha d'estar amagat")
	ally._player_nearby = true
	var cam := Camera3D.new()
	track(cam)
	tree.root.add_child(cam)
	cam.position = Vector3(0, 1.2, 2.0)
	cam.look_at(Vector3(0, 1.0, 0.0))
	assert_true(ally.interaction_score(cam) >= 0.0,
		"Després de l'assalt s'ha de poder parlar amb l'acompanyant principal")
	_free_npc(tree, ally)
	_free_npc(tree, victim)
	if cam.get_parent() == tree.root:
		tree.root.remove_child(cam)
	cam.queue_free()


func test_anarchy_flag_makes_raso_residents_hostile() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var dm: Node = tree.root.get_node_or_null("DialogueManager")
	if dm == null:
		skip("No hi ha DialogueManager")
		return
	var old_flag: Variant = dm.get_flag("anarquia_raso", false)
	dm.set_flag("anarquia_raso", false)
	var resident := _make_npc(tree, Vector3(0, 0, 0), 100.0, &"raso")
	assert_false(resident.is_hostile(), "Un resident normal comença neutral")
	dm.set_flag("anarquia_raso", true)
	assert_true(resident.is_hostile(),
		"Quan s'activa l'anarquia, els residents del Raso es tornen hostils")
	var late := _make_npc(tree, Vector3(2, 0, 0), 100.0, &"raso")
	assert_true(late.is_hostile(),
		"Els residents que apareixen després amb l'anarquia activa també són hostils")
	dm.set_flag("anarquia_raso", old_flag)
	_free_npc(tree, resident)
	_free_npc(tree, late)


func test_player_attack_and_spawners_use_the_companion_system() -> void:
	var player_text := FileAccess.get_file_as_string("res://scripts/player_attack.gd")
	assert_contains(player_text, "get_nodes_in_group(\"companions\")",
		"El jugador ha de poder ignorar els acompanyants en els seus atacs")
	var ajuntament := FileAccess.get_file_as_string("res://scripts/ajuntament_spawner.gd")
	assert_contains(ajuntament, "assault_encounter.gd",
		"L'Ajuntament ha de fer servir el director d'assalt reusable")
	assert_contains(ajuntament, "track_companion", "L'Ajuntament ha de crear acompanyants")
	assert_contains(ajuntament, "track_enemy", "L'Ajuntament ha de registrar els guàrdies com a enemics")
	var camp := FileAccess.get_file_as_string("res://scripts/camp_spawner.gd")
	assert_contains(camp, "assault_encounter.gd",
		"El camp també ha de poder fer servir el director d'assalt amb guàrdies del Raso")
	assert_contains(camp, "track_companion", "El camp ha de crear els guàrdies del Raso com a acompanyants")
