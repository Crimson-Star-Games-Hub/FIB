@tool
extends McpTestSuite
## Dany de caiguda del jugador, límit del brot del virus a la introducció i
## persistència dels NPC morts de l'Ajuntament.

const PLAYER_SCRIPT := "res://scripts/player.gd"
const PLAYER_SCENE := "res://scenes/player.tscn"
const NPC_SCRIPT := "res://scripts/npc.gd"
const AJUNTAMENT_SPAWNER := "res://scripts/ajuntament_spawner.gd"
const LOADING_SCREEN := "res://scripts/loading_screen.gd"
const PlayerScript := preload("res://scripts/player.gd")


## NPC mort lleuger per provar la persistència sense carregar models modulars.
class LightNpc:
	extends NPC

	func _build_visuals() -> void:
		pass

	func _build_detection_area() -> void:
		pass


## Sentinella per detectar si el brot del virus mata NPCs fora de lloc.
class DeathProbe:
	extends Node

	var dead := false

	func die(_convulse: bool = false) -> void:
		dead = true


func suite_name() -> String:
	return "fall_damage"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


## Per sota del llindar segur no fa mal; a partir d'allà el mal creix amb
## l'alçada i una caiguda de tres plantes és greu però no sempre letal.
func test_fall_damage_scales_with_height_above_safe_threshold() -> void:
	assert_eq(PlayerScript.fall_damage_for_height(0.0), 0.0,
		"Sense caiguda no hi ha d'haver mal")
	assert_eq(PlayerScript.fall_damage_for_height(2.5), 0.0,
		"Una caiguda baixa no ha de fer mal")
	assert_eq(PlayerScript.fall_damage_for_height(PlayerScript.FALL_SAFE_HEIGHT), 0.0,
		"Al llindar segur encara no comença el mal")
	var two_above := PlayerScript.fall_damage_for_height(
		PlayerScript.FALL_SAFE_HEIGHT + 2.0)
	assert_true(absf(two_above - 2.0 * PlayerScript.FALL_DAMAGE_PER_METER) < 0.001,
		"Per sobre del llindar el mal ha de ser lineal amb l'alçada")
	var top_floor := PlayerScript.fall_damage_for_height(11.4)
	var one_floor := PlayerScript.fall_damage_for_height(3.8)
	assert_eq(one_floor, 0.0, "Una planta d'escala no ha de fer mal de caiguda")
	assert_true(PlayerScript.FALL_SAFE_HEIGHT >= AjuntamentShell.FLOOR_H,
		"El llindar segur ha de cobrir tota una planta de l'Ajuntament")
	assert_true(top_floor > one_floor, "Una caiguda més alta ha de fer més mal")
	assert_gt(top_floor, 40.0, "Caure des de la planta tercera ha de fer mal de debò")
	assert_true(top_floor < 150.0, "La caiguda de tres plantes no ha de ser insta-mortal amb salut plena")
	assert_contains(_read_text(PLAYER_SCRIPT), "FALL_SAFE_HEIGHT", "El llindar ha de ser una constant")
	assert_contains(_read_text(PLAYER_SCRIPT), "FALL_DAMAGE_PER_METER",
		"El mal per metre ha de ser una constant")
	assert_contains(_read_text(PLAYER_SCRIPT), "_update_fall_tracking",
		"El jugador ha de mesurar la caiguda mentre és a l'aire")
	assert_contains(_read_text(PLAYER_SCRIPT), "_fall_peak_y",
		"Cal guardar el punt més alt de la caiguda")
	assert_contains(_read_text(PLAYER_SCRIPT), "take_fall_damage",
		"En aterrar s'ha d'aplicar el mal de caiguda al jugador")
	assert_contains(_read_text(LOADING_SCREEN), "CAIGUDA",
		"La pantalla de càrrega ha d'incloure un consell sobre el dany de caiguda")


## Obrir l'inventari mentre es cau no pot anul·lar el mal de la caiguda.
func test_opening_a_menu_mid_fall_does_not_cancel_the_damage() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var was_modal := GameState.modal_open
	var was_invincible := GameState.cheat_invincible
	GameState.cheat_invincible = false
	GameState.health.set_current_hp(GameState.health.max_hp())
	var floor_body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	(shape.shape as BoxShape3D).size = Vector3(10.0, 1.0, 10.0)
	floor_body.add_child(shape)
	floor_body.position = Vector3(500.0, -0.5, 500.0)
	tree.root.add_child(floor_body)
	var player = load(PLAYER_SCENE).instantiate()
	tree.root.add_child(player)
	player.global_position = Vector3(500.0, 9.0, 500.0)
	GameState.modal_open = false
	for i in range(600):
		# Uns passos de caiguda lliure i la resta amb el menú obert.
		if i == 5:
			GameState.modal_open = true
		player._physics_process(1.0 / 60.0)
		if player.is_on_floor():
			break
	assert_true(player.is_on_floor(), "Ha d'haver aterrat (y=%.2f)" % player.global_position.y)
	assert_true(GameState.health.current_hp() < GameState.health.max_hp() - 10.0,
		"Caure de 9 m ha de fer mal (%.1f PV)" % GameState.health.current_hp())
	GameState.modal_open = was_modal
	GameState.cheat_invincible = was_invincible
	GameState.health.set_current_hp(GameState.health.max_hp())
	for node in [player, floor_body]:
		tree.root.remove_child(node)
		node.queue_free()


## El mal de caiguda no es bloqueja amb l'arma, però el mode invencible el
## descarta igual que la resta de mal.
func test_fall_damage_ignores_weapon_block_but_respects_invincibility() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var gs := tree.root.get_node_or_null("GameState") as GameState
	if gs == null:
		skip("No hi ha GameState disponible")
		return
	var prev_hp := gs.health.current_hp()
	var prev_blocking := gs.blocking
	var prev_invincible := gs.cheat_invincible
	gs.health.revive(1.0)
	gs.blocking = true
	gs.cheat_invincible = false
	var hp_before := gs.health.current_hp()
	var applied := gs.take_fall_damage(30.0)
	assert_gt(applied, 0.0, "El bloqueig no ha d'aturar el mal de caiguda")
	assert_true(gs.health.current_hp() < hp_before, "Els PV han de baixar amb la caiguda")
	gs.health.revive(1.0)
	gs.cheat_invincible = true
	assert_eq(gs.take_fall_damage(30.0), 0.0, "Invencible ha d'evitar el mal de caiguda")
	assert_true(absf(gs.health.current_hp() - gs.health.max_hp()) < 0.001,
		"Invencible no ha de perdre PV")
	gs.cheat_invincible = prev_invincible
	gs.blocking = prev_blocking
	gs.health.set_current_hp(prev_hp)


## El brot del virus és exclusiu de la introducció de la mansió: parlar amb
## l'Alcalde (flag `parlar_amb_alcalde`/`talked_president`) i caure a la planta
## baixa de l'Ajuntament no ha de matar el guàrdia ni cap altre NPC.
func test_virus_outbreak_only_triggers_in_the_intro_mansion() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var dm: Node = tree.root.get_node_or_null("DialogueManager")
	if dm == null:
		skip("No hi ha DialogueManager")
		return
	var old_first := GameState.first_mission
	var old_talked := bool(dm.get_flag("talked_president", false))
	var old_alcalde := bool(dm.get_flag("parlar_amb_alcalde", false))
	var old_outbreak := bool(dm.get_flag("virus_outbreak", false))
	var probe := DeathProbe.new()
	track(probe)
	probe.add_to_group("npcs")
	tree.root.add_child(probe)
	var player_scene := load(PLAYER_SCENE) as PackedScene
	var player: Node3D = player_scene.instantiate() as Node3D
	track(player)
	tree.root.add_child(player)
	player.global_position = Vector3(3.6, 0.2, 5.4)

	# Joc principal (Ajuntament): l'àlies talked_president no dispara res.
	GameState.first_mission = false
	dm.set_flag("parlar_amb_alcalde", true)
	dm.set_flag("virus_outbreak", false)
	player._update_mission_triggers()
	assert_false(bool(dm.get_flag("virus_outbreak", false)),
		"Fora de la introducció no s'ha d'activar el brot del virus")
	assert_false(probe.dead, "Els NPC de l'Ajuntament no han de morir en caure-hi")

	# Introducció (mansió): el mecanisme original s'ha de conservar.
	GameState.first_mission = true
	player._update_mission_triggers()
	assert_true(bool(dm.get_flag("virus_outbreak", false)),
		"A la introducció el brot s'ha d'activar en baixar de planta")
	assert_true(probe.dead, "El brot ha de matar els NPC de la planta baixa")

	tree.root.remove_child(player)
	tree.root.remove_child(probe)
	GameState.first_mission = old_first
	dm.set_flag("talked_president", old_talked)
	dm.set_flag("parlar_amb_alcalde", old_alcalde)
	dm.set_flag("virus_outbreak", old_outbreak)


## Els NPC de l'Ajuntament tenen id persistent: en morir es desa la mort i el
## botí del cadàver, i en tornar a carregar l'escena es reconstrueixen morts.
func test_ajuntament_npcs_persist_death_and_corpse_loot() -> void:
	var spawner_src := _read_text(AJUNTAMENT_SPAWNER)
	for token in ["persistent_id", "get_dead_enemy", "spawn_as_corpse",
			"ajuntament_guarda_vestibul", "ajuntament_alcalde", "ajuntament_carlos",
			"ajuntament_guarda_despatx"]:
		assert_contains(spawner_src, token,
			"El spawner de l'Ajuntament ha de persistir les morts: " + token)
	var npc_src := _read_text(NPC_SCRIPT)
	for token in ["persistent_id", "spawn_as_corpse", "func _persist_death",
			"func become_corpse", "corpse_%s"]:
		assert_contains(npc_src + _read_text("res://scripts/npc_corpse.gd"), token, "NPC ha de suportar cadàvers persistents: " + token)
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var pid := &"test_fall_damage_guard"
	var loot_key := "corpse_%s" % String(pid)
	var had_dead := GameState.dead_enemies.has(String(pid))
	var old_dead: Variant = GameState.dead_enemies.get(String(pid), null)
	var had_loot := GameState.looted_items.has(loot_key)
	var old_loot: Variant = GameState.looted_items.get(loot_key, null)
	GameState.dead_enemies.erase(String(pid))
	GameState.looted_items.erase(loot_key)

	var npc := LightNpc.new()
	track(npc)
	npc.display_name = "Guàrdia de prova"
	npc.persistent_id = pid
	npc.position = Vector3(40.0, 0.0, 40.0)
	tree.root.add_child(npc)
	npc.die(false)
	assert_true(npc.is_dead(), "L'NPC ha de morir")
	assert_true(GameState.is_enemy_dead(pid), "La mort persistent s'ha de registrar")
	var record := GameState.get_dead_enemy(pid)
	assert_false(record.is_empty(), "S'ha de desar la posició i el gir del cadàver")
	var corpse := npc.corpse_loot()
	assert_true(corpse != null, "El cadàver ha de ser saquejable")
	var expected_entries: Array = []
	if corpse != null:
		corpse.loot_take_at(0, 1)
		corpse.persist_now()
		expected_entries = corpse.loot_entries()
	tree.root.remove_child(npc)
	npc.free()

	var revived := LightNpc.new()
	track(revived)
	revived.display_name = "Guàrdia de prova"
	revived.persistent_id = pid
	revived.spawn_as_corpse = true
	revived.position = record.get("position", Vector3.ZERO) as Vector3
	revived.rotation.y = float(record.get("yaw", 0.0))
	tree.root.add_child(revived)
	assert_true(revived.is_dead(), "En reentrar, l'NPC mort no ha de reviure")
	assert_eq(revived.collision_layer, 0, "El cadàver persistent no ha de tenir col·lisió")
	var revived_corpse := revived.corpse_loot()
	assert_true(revived_corpse != null, "El cadàver persistent ha de conservar el saqueig")
	if revived_corpse != null:
		assert_eq(str(revived_corpse.loot_entries()), str(expected_entries),
			"El botí del cadàver s'ha de conservar entre escenes")

	GameState.dead_enemies.erase(String(pid))
	if had_dead:
		GameState.dead_enemies[String(pid)] = old_dead
	if had_loot:
		GameState.looted_items[loot_key] = old_loot
	else:
		GameState.looted_items.erase(loot_key)
