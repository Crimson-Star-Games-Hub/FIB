extends McpTestSuite
## Resistència: córrer, bloquejar i cops forts surten de la mateixa barra, i la
## guàrdia només para els cops de cara.

const PlayerScene := preload("res://scenes/player.tscn")
const STEP := 1.0 / 60.0

var _player: CharacterBody3D
var _invincible := false


func suite_name() -> String:
	return "stamina"


func setup() -> void:
	GameState.start_new_character("Prova", &"ella")
	GameState.clear_modals()
	_invincible = GameState.cheat_invincible
	GameState.cheat_invincible = false
	_player = PlayerScene.instantiate()
	track(_player)
	(Engine.get_main_loop() as SceneTree).root.add_child(_player)
	# Lluny de l'origen: `Vector3.ZERO` vol dir «cop sense origen conegut».
	_player.global_position = Vector3(10, 0, 10)


func teardown() -> void:
	for action in ["attack", "sprint", "move_forward"]:
		Input.action_release(action)
	GameState.cheat_invincible = _invincible
	GameState.blocking = false
	GameState.start_new_character("Prova", &"ella")


func _hit(offset: Vector3, amount: float = 10.0) -> float:
	return GameState.take_damage(Attribute.VIOLENCIA, amount, _player.global_position + offset)


func test_runs_out_and_comes_back() -> void:
	var s := Stamina.new()
	var seconds := 0.0
	while s.spend(Stamina.SPRINT_COST * STEP) > 0.0 and seconds < 60.0:
		seconds += STEP
	assert_true(seconds > 5.0 and seconds < 10.0, "Un esprint dura uns 7 s (%.1f)" % seconds)
	assert_true(s.exhausted, "En buidar-se, quedes esgotat")
	for i in range(roundi((Stamina.REGEN_DELAY + 0.3) / STEP)):
		s.tick(STEP, false)
	assert_true(s.exhausted, "No n'hi ha prou amb un instant")
	for i in range(300):
		s.tick(STEP, false)
	assert_false(s.exhausted)
	assert_eq(s.current, Stamina.MAX, "Es torna a omplir")


func test_guard_only_covers_the_front() -> void:
	GameState.blocking = true
	assert_eq(_hit(Vector3(0, 0, -1.5)), 0.0, "De cara es para")
	assert_gt(_hit(Vector3(0, 0, 1.5)), 0.0, "Per l'esquena, no")
	assert_gt(_hit(Vector3(1.5, 0, 0)), 0.0, "Pel costat, tampoc")


func test_guard_breaks_when_out_of_stamina() -> void:
	GameState.blocking = true
	var blocked := 0
	while blocked < 100 and _hit(Vector3(0, 0, -1.5)) == 0.0:
		blocked += 1
	assert_true(blocked >= 5 and blocked <= 12, "La guàrdia aguanta uns quants cops (%d)" % blocked)
	assert_true(GameState.stamina.exhausted, "I després es trenca")


func test_sprinting_stops_when_exhausted() -> void:
	Input.action_press("sprint")
	Input.action_press("move_forward")
	_player._physics_process(STEP)
	assert_gt(absf(_player.velocity.z), 8.0, "Amb resistència, corre")
	assert_true(GameState.stamina.current < Stamina.MAX, "I en gasta")
	GameState.stamina.spend(Stamina.MAX)
	_player._physics_process(STEP)
	assert_true(absf(_player.velocity.z) < 6.0, "Esgotat, camina (%.1f)" % _player.velocity.z)


func test_holding_attack_makes_one_heavy_blow() -> void:
	Input.action_press("attack")
	_player._try_attack()
	assert_eq(GameState.stamina.current, Stamina.MAX, "El cop normal no gasta")
	for i in range(120):
		_player._attack_timer = maxf(0.0, _player._attack_timer - STEP)
		_player._update_heavy_attack(STEP)
	assert_eq(GameState.stamina.current, Stamina.MAX - Stamina.HEAVY_COST,
		"Mantenir el botó fa un sol cop fort")


func test_bar_only_shows_when_not_full() -> void:
	var bar := StaminaBar.new()
	track(bar)
	(Engine.get_main_loop() as SceneTree).root.add_child(bar)
	bar._process(1.0)
	assert_eq(bar.modulate.a, 0.0, "Plena, no molesta")
	GameState.stamina.spend(40.0)
	bar._process(1.0)
	assert_eq(bar.modulate.a, 1.0, "En gastar-ne, surt")
	assert_true(absf(bar.value - 60.0) < 0.01)
