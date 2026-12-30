@tool
extends McpTestSuite
## Tests de les postures de combat: bloqueig amb el botó dret (només cops cos a
## cos) i ajupir-se amb Ctrl (moviment més lent i menys detecció enemiga).

const PROJECT := "res://project.godot"
const PLAYER_SCRIPT := "res://scripts/player.gd"
const GAME_STATE_SCRIPT := "res://scripts/game_state.gd"
const ENEMY_SCRIPT := "res://scripts/enemy.gd"
const NPC_SCRIPT := "res://scripts/npc.gd"
const VIEWMODEL_SCRIPT := "res://scripts/weapon_viewmodel.gd"
const HUD_SCRIPT := "res://scripts/hud.gd"
const LOADING_SCRIPT := "res://scripts/loading_screen.gd"
const STEALTH_SCRIPT := "res://scripts/stealth_indicator.gd"


## Jugador fals per provar les consultes de detecció sense muntar l'escena.
class CrouchDummy:
	extends Node3D
	var crouched := false

	func is_crouching() -> bool:
		return crouched


## NPC fals per provar l'indicador furtiu sense muntar el món 3D.
class SightDummy:
	extends Node
	var sees := false
	var dead := false

	func is_dead() -> bool:
		return dead

	func sees_player() -> bool:
		return sees


## Gos fals: persegueix o busca.
class HunterDummy:
	extends Node
	var chasing := false
	var searching := false

	func is_in_combat() -> bool:
		return chasing

	func is_alerted() -> bool:
		return searching


func suite_name() -> String:
	return "stealth"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


## Ctrl per ajupir-se i botó dret per bloquejar han d'estar a l'InputMap.
func test_input_actions_are_bound() -> void:
	assert_true(InputMap.has_action("crouch"), "Falta l'acció crouch a l'InputMap")
	assert_true(InputMap.has_action("block"), "Falta l'acció block a l'InputMap")
	if not InputMap.has_action("crouch") or not InputMap.has_action("block"):
		return

	var crouch_ok := false
	for event in InputMap.action_get_events("crouch"):
		if event is InputEventKey:
			var key := event as InputEventKey
			if key.keycode == KEY_CTRL or key.physical_keycode == KEY_CTRL:
				crouch_ok = true
	assert_true(crouch_ok, "L'acció crouch ha de respondre a Ctrl")

	var block_ok := false
	for event in InputMap.action_get_events("block"):
		if event is InputEventMouseButton:
			if (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
				block_ok = true
	assert_true(block_ok, "L'acció block ha de respondre al botó dret del ratolí")

	var project := _read_text(PROJECT)
	assert_contains(project, "crouch={", "Cal declarar crouch a project.godot")
	assert_contains(project, "block={", "Cal declarar block a project.godot")


## El jugador ha d'exposar l'estat ajupit, reduir la velocitat i aplicar el
## bloqueig només amb armes cos a cos.
func test_player_stance_logic() -> void:
	var text := _read_text(PLAYER_SCRIPT)
	assert_contains(text, "CROUCH_SPEED", "L'ajupit ha de tenir una velocitat pròpia")
	assert_contains(text, "CROUCH_CAMERA_DROP", "Cal baixar la càmera en ajupir-se")
	assert_contains(text, "func is_crouching", "Els enemics han de poder consultar si vas ajupit")
	assert_contains(text, "_update_stance", "Cal actualitzar la postura cada fotograma")
	assert_contains(text, "Input.is_action_pressed(\"crouch\")", "L'ajupit s'ha de mantenir amb Ctrl")
	assert_contains(text, "Input.is_action_pressed(\"block\")", "El bloqueig s'ha de mantenir amb el botó dret")
	assert_contains(text, "Combat.is_melee(weapon)", "El bloqueig només val per a armes cos a cos")
	assert_contains(text, "GameState.blocking = wants_block", "Cal comunicar el bloqueig a GameState")
	assert_contains(text, "set_blocking", "El viewmodel ha de mostrar la postura de bloqueig")


## El bloqueig atura el mal de Violència (cos a cos) però no els trets.
func test_blocking_absorbs_only_melee_damage() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var gs := tree.root.get_node_or_null("GameState") as GameState
	if gs == null:
		skip("No hi ha GameState disponible")
		return

	var previous_blocking := gs.blocking
	var previous_ratio := gs.health.current_hp() / maxf(gs.health.max_hp(), 1.0)
	gs.blocking = true
	gs.stamina.reset()
	gs.health.revive(1.0)
	var hp_before := gs.health.current_hp()

	var melee_applied := gs.take_damage(Attribute.VIOLENCIA, 50.0)
	assert_eq(melee_applied, 0.0, "El bloqueig ha d'aturar completament un cop cos a cos")
	assert_true(absf(gs.health.current_hp() - hp_before) < 0.001, "Els PV no han de baixar amb el bloqueig")

	var ranged_applied := gs.take_damage(Attribute.PLOM, 50.0)
	assert_gt(ranged_applied, 0.0, "Un tret de Plom no es pot bloquejar")
	assert_true(gs.health.current_hp() < hp_before, "El tret ha de fer mal encara que bloquegis")

	gs.blocking = false
	var unblocked := gs.take_damage(Attribute.VIOLENCIA, 50.0)
	assert_gt(unblocked, 0.0, "Sense bloqueig, el cop cos a cos ha de fer mal")

	gs.blocking = previous_blocking
	gs.health.revive(previous_ratio)
	assert_contains(_read_text(GAME_STATE_SCRIPT), "signal damage_blocked",
		"El HUD ha de rebre un senyal quan un cop queda bloquejat")


## L'ajupit ha de reduir el radi de persecució dels enemics i l'abast visual
## dels NPC hostils.
func test_crouch_reduces_enemy_detection() -> void:
	var dummy := CrouchDummy.new()
	dummy.crouched = false

	var enemy := Enemy.new()
	enemy.aggro_range = 10.0
	enemy._player = dummy
	var standing_range := enemy.effective_aggro_range()
	assert_true(absf(standing_range - 10.0) < 0.001,
		"Dret, l'enemic ha de detectar a tot el radi")
	dummy.crouched = true
	var crouched_range := enemy.effective_aggro_range()
	assert_true(crouched_range < standing_range, "Ajupit, el radi de detecció ha de baixar")
	assert_true(absf(crouched_range - 10.0 * Enemy.CROUCH_AGGRO_MULT) < 0.001,
		"El multiplicador d'ajupit ha de ser el configurat")
	enemy.free()

	var npc := NPC.new()
	npc._player = dummy
	dummy.crouched = false
	var standing_sight := npc.effective_sight_range()
	dummy.crouched = true
	var crouched_sight := npc.effective_sight_range()
	assert_true(crouched_sight < standing_sight, "Ajupit, els guàrdies han de veure menys lluny")
	assert_true(absf(crouched_sight - NPC.FACTION_SIGHT_RANGE * NPC.CROUCH_SIGHT_MULT) < 0.001,
		"El multiplicador visual d'ajupit ha de ser el configurat")
	npc.free()
	dummy.free()


## Feedback visual i consells de la pantalla de càrrega.
func test_block_feedback_and_tips() -> void:
	var hud := _read_text(HUD_SCRIPT)
	assert_contains(hud, "damage_blocked", "El HUD ha de connectar el senyal de bloqueig")
	assert_contains(hud, "BLOQUEJAT", "Cal mostrar un missatge quan es bloqueja un cop")

	var viewmodel := _read_text(VIEWMODEL_SCRIPT)
	assert_contains(viewmodel, "func set_blocking", "El viewmodel ha de tenir una postura de bloqueig")
	assert_contains(viewmodel, "BLOCK_POS", "La postura de bloqueig ha de ser una constant")

	var tips := _read_text(LOADING_SCRIPT)
	assert_contains(tips, "BLOCATGE", "Cal un consell sobre el bloqueig")
	assert_contains(tips, "AJUPIR", "Cal un consell sobre ajupir-se")


## L'indicador furtiu només surt ajupit i distingeix si un NPC et veu o no.
func test_stealth_indicator_reports_visibility() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return

	var player := CrouchDummy.new()
	player.add_to_group("player")
	tree.root.add_child(player)
	var npc := SightDummy.new()
	npc.add_to_group("npcs")
	tree.root.add_child(npc)
	var stealth_script = load(STEALTH_SCRIPT)
	var indicator = stealth_script.new()
	tree.root.add_child(indicator)

	player.crouched = false
	indicator._refresh()
	assert_false(indicator.visible, "Dret, l'indicador furtiu no ha de sortir")

	player.crouched = true
	npc.sees = false
	indicator._refresh()
	assert_true(indicator.visible, "Ajupit, l'indicador furtiu ha de sortir")
	assert_eq(indicator.text, "◌ OCULT", "Sense contacte visual ha de dir OCULT")
	assert_eq(indicator.get_theme_color("font_color"), stealth_script.HIDDEN_COLOR,
		"OCULT ha de fer servir el color discret")

	npc.sees = true
	indicator._refresh()
	assert_eq(indicator.text, "◉ VIGILAT", "Amb contacte visual ha d'avisar que et vigilen")
	assert_eq(indicator.get_theme_color("font_color"), stealth_script.SEEN_COLOR,
		"VIGILAT ha de fer servir el color d'alerta")

	npc.dead = true
	indicator._refresh()
	assert_eq(indicator.text, "◌ OCULT", "Un NPC mort no ha de comptar com a testimoni")

	# Un gos que et persegueix no pot deixar l'indicador en OCULT.
	var dog := HunterDummy.new()
	dog.add_to_group("enemies")
	tree.root.add_child(dog)
	dog.searching = true
	indicator._refresh()
	assert_eq(indicator.text, "◎ ET BUSQUEN", "Si et busquen, s'ha de saber")
	dog.chasing = true
	indicator._refresh()
	assert_eq(indicator.text, "◉ DESCOBERT", "Perseguit no vas ocult")
	dog.free()

	indicator.free()
	npc.free()
	player.free()

	var hud := _read_text(HUD_SCRIPT) + _read_text("res://scripts/hud_layout.gd")
	assert_contains(hud, "StealthIndicator.new()", "El HUD ha de crear l'indicador furtiu")
	assert_contains(hud, "_stealth_label", "El HUD ha de desar l'indicador furtiu")
	# I els mètodes que consulta han d'existir de debò a gossos i NPCs.
	for method in ["is_in_combat", "is_alerted"]:
		assert_contains(_read_text(ENEMY_SCRIPT), "func %s" % method)
		assert_contains(_read_text(NPC_SCRIPT), "func %s" % method)
	assert_contains(_read_text(NPC_SCRIPT), "func sees_player")
