@tool
extends McpTestSuite
## La mort del jugador no ha de deixar mai la partida encallada: es perd el
## control de seguida, no es pot canviar de zona i sempre surten les opcions.

const PLAYER_SCENE := "res://scenes/player.tscn"
const HUD_SCRIPT := "res://scripts/hud.gd"
const DoorScript := preload("res://scripts/door.gd")
const ExitTriggerScript := preload("res://scripts/scene_exit_trigger.gd")
const TEST_DIR := "user://test_partides_mort"

var _prev_save_dir := ""


func suite_name() -> String:
	return "player_death"


func setup() -> void:
	_prev_save_dir = SaveGame.save_dir
	SaveGame.save_dir = TEST_DIR
	_clear_saves()
	GameState.start_new_character("Tester", GameState.GENDER_MALE)
	GameState.first_mission = false
	GameState.woke_up = true
	GameState.clear_modals()


func teardown() -> void:
	_clear_saves()
	SaveGame.save_dir = _prev_save_dir
	GameState.start_intro_character()
	GameState.clear_modals()


func _clear_saves() -> void:
	for slot_id in SaveGame.ALL_SLOTS:
		SaveGame.delete_slot(slot_id)


func _spawn(node: Node) -> Node:
	(Engine.get_main_loop() as SceneTree).root.add_child(node)
	track(node)
	return node


func _kill() -> void:
	GameState.take_fall_damage(100000.0)
	assert_true(GameState.is_dead(), "El mal ha de ser letal")


func test_combat_death_freezes_the_player() -> void:
	var player = _spawn(load(PLAYER_SCENE).instantiate())
	_kill()
	assert_true(player._dead, "Qualsevol mort ha de treure el control")
	player.velocity = Vector3(5.0, 0.0, 0.0)
	player._physics_process(0.1)
	assert_eq(player.velocity, Vector3.ZERO, "Mort no s'ha de poder moure")


func test_player_recovers_when_a_new_character_starts() -> void:
	var player = _spawn(load(PLAYER_SCENE).instantiate())
	_kill()
	GameState.start_new_character("Altre", GameState.GENDER_FEMALE)
	assert_false(player._dead, "Amb salut el jugador ha de recuperar el control")


func test_scene_opened_while_dead_keeps_the_player_frozen() -> void:
	_kill()
	var player = _spawn(load(PLAYER_SCENE).instantiate())
	assert_true(player._dead, "Una escena nova no ha de retornar el control a un mort")


func test_dead_player_cannot_leave_the_zone() -> void:
	var body := Node3D.new()
	body.add_to_group("player")
	_spawn(body)
	var trigger = _spawn(ExitTriggerScript.new())
	trigger.scene_path = "res://scenes/raso.tscn"
	var door = _spawn(DoorScript.new())
	door.scene_path = "res://scenes/raso.tscn"
	_kill()
	trigger._on_body_entered(body)
	assert_false(trigger._busy, "La sortida no s'ha d'activar amb un mort")
	door.interact()
	assert_false(door._transitioning, "La porta no s'ha d'obrir a un mort")
	LoadingScreen.change_scene_to("res://scenes/raso.tscn")
	assert_false(LoadingScreen.is_loading(), "Cap camí no ha de carregar una zona amb el jugador mort")


func test_hud_shows_death_options_after_the_fall() -> void:
	assert_true(SaveGame.save_to_slot(&"slot_1"))
	var hud = _spawn(load(HUD_SCRIPT).new())
	_kill()
	hud._tick_death(1.0)
	assert_false(hud._death_dialog.visible, "Primer s'ha de veure la caiguda")
	hud._tick_death(2.0)
	assert_true(hud._death_dialog.visible, "Després han de sortir les opcions de mort")
	hud._death_dialog.hide()


func test_hud_opened_while_dead_shows_death_options() -> void:
	assert_true(SaveGame.save_to_slot(&"slot_1"))
	_kill()
	var hud = _spawn(load(HUD_SCRIPT).new())
	hud._tick_death(1.0)
	assert_true(hud._death_dialog.visible,
		"Si l'escena s'obre amb el jugador mort, també han de sortir")
	hud._death_dialog.hide()


## Esc equival a cancel·lar el diàleg: no pot portar a crear un personatge.
func test_cancelling_death_options_never_starts_a_new_character() -> void:
	var hud = _spawn(load(HUD_SCRIPT).new())
	assert_false(hud._death_dialog.canceled.is_connected(hud._open_character_creation))
	assert_true(hud._death_dialog.canceled.is_connected(hud._on_death_main_menu),
		"Esc ha de portar al menú principal")


func test_new_character_after_death_can_be_cancelled() -> void:
	var hud = _spawn(load(HUD_SCRIPT).new())
	_kill()
	hud._open_death_options()
	assert_true(hud._death_dialog.get_ok_button().disabled,
		"Sense cap partida desada no se'n pot carregar cap")
	hud._death_dialog.custom_action.emit(&"personatge_nou")
	assert_true(hud._creation.visible)
	assert_true(hud._creation.cancellable, "S'ha de poder tornar enrere")
	hud._creation.cancel()
	assert_false(hud._creation.visible)
	assert_true(hud._death_dialog.visible, "Tornar enrere porta a les opcions de mort")
	hud._death_dialog.hide()


func test_intro_death_still_forces_character_creation() -> void:
	var hud = _spawn(load(HUD_SCRIPT).new())
	GameState.first_mission = true
	_kill()
	hud._open_death_flow()
	assert_true(hud._creation.visible)
	assert_false(hud._creation.cancellable)
