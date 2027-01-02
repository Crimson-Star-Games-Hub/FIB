@tool
extends McpTestSuite
## Tests de la llanterna (Bloq Maj): acció d'entrada, focus de la càmera, estat
## persistent a GameState i augment del radi de percepció dels enemics.

const PLAYER_SCRIPT := "res://scripts/player.gd"
const ENEMY_SCRIPT := "res://scripts/enemy.gd"
const GAME_STATE_SCRIPT := "res://scripts/game_state.gd"
const HUD_SCRIPT := "res://scripts/hud.gd"
const LOADING_SCREEN := "res://scripts/loading_screen.gd"
const PROJECT := "res://project.godot"


func suite_name() -> String:
	return "flashlight"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


## L'acció s'ha de declarar a l'InputMap i lligada a Bloq Maj (Caps Lock).
func test_input_action_is_caps_lock() -> void:
	var text := _read_text(PROJECT)
	assert_contains(text, "flashlight={", "Falta l'acció flashlight a project.godot")
	assert_contains(text, "\"keycode\":4194329", "La llanterna s'ha de lligar a Bloq Maj")
	assert_contains(text, "\"physical_keycode\":4194329", "La tecla física ha de ser Bloq Maj")

	# Comprovació en viu: l'InputMap ha de resoldre l'acció a Bloq Maj.
	assert_true(InputMap.has_action("flashlight"), "L'InputMap ha de tenir l'acció flashlight")
	if not InputMap.has_action("flashlight"):
		return
	var caps_lock := false
	for event in InputMap.action_get_events("flashlight"):
		if event is InputEventKey:
			var key := event as InputEventKey
			if key.keycode == KEY_CAPSLOCK or key.physical_keycode == KEY_CAPSLOCK:
				caps_lock = true
	assert_true(caps_lock, "L'acció flashlight ha de respondre a Bloq Maj")


func test_player_builds_and_toggles_flashlight() -> void:
	var text := _read_text(PLAYER_SCRIPT)
	assert_contains(text, "SpotLight3D", "La llanterna ha de ser un focus 3D")
	assert_contains(text, "_build_flashlight", "Cal construir el focus de la càmera")
	assert_contains(text, "is_action_pressed(\"flashlight\")", "L'acció flashlight ha de commutar la llanterna")
	assert_contains(text, "_apply_flashlight", "Cal aplicar l'estat persistent al focus")
	assert_contains(text, "FLASHLIGHT_RANGE", "L'abast de la llanterna ha de ser una constant de balanç")
	assert_contains(text, "camera.add_child", "El focus ha de penjar de la càmera per apuntar on mira el jugador")


## El focus ha de tenir prou abast i energia per llegir un interior fosc a
## distància: amb 24 m / energia 4 el feix es moria abans d'arribar al fons.
func test_flashlight_is_strong_enough() -> void:
	var text := _read_text(PLAYER_SCRIPT)
	for constant in ["FLASHLIGHT_RANGE", "FLASHLIGHT_ANGLE", "FLASHLIGHT_ATTENUATION", "FLASHLIGHT_ENERGY"]:
		assert_contains(text, "const %s :=" % constant, "Falta la constant %s" % constant)
	assert_true(_const_value(text, "FLASHLIGHT_RANGE") >= 30.0,
		"La llanterna ha d'arribar com a mínim a 30 m")
	assert_true(_const_value(text, "FLASHLIGHT_ANGLE") >= 40.0,
		"El feix ha de cobrir com a mínim 40°")
	assert_true(_const_value(text, "FLASHLIGHT_ATTENUATION") <= 0.8,
		"L'atenuació no s'ha de menjar el feix a mitja distància")
	assert_true(_const_value(text, "FLASHLIGHT_ENERGY") >= 8.0,
		"L'energia ha de ser com a mínim el doble de l'antiga (4.0)")


func _const_value(text: String, constant: String) -> float:
	var marker := "const " + constant + " :="
	var at := text.find(marker)
	if at < 0:
		return 0.0
	return text.substr(at + marker.length(), 12).strip_edges(true, false).to_float()


## L'estat viu a GameState (sobreviu al canvi d'escena) i emet el senyal.
func test_game_state_tracks_flashlight() -> void:
	var text := _read_text(GAME_STATE_SCRIPT)
	assert_contains(text, "var flashlight_on", "GameState ha de guardar l'estat de la llanterna")
	assert_contains(text, "func set_flashlight", "Cal poder encendre i apagar la llanterna")
	assert_contains(text, "func toggle_flashlight", "Cal poder commutar-la")
	assert_contains(text, "signal flashlight_changed", "El canvi d'estat ha d'emetre un senyal")
	assert_contains(text, "set_flashlight(false)", "Una partida nova ha d'apagar la llanterna")

	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var gs := tree.root.get_node_or_null("GameState") as GameState
	if gs == null:
		skip("No hi ha GameState disponible")
		return
	var previous := gs.flashlight_on
	gs.set_flashlight(false)
	assert_false(gs.flashlight_on, "La llanterna ha de començar apagada")
	assert_true(gs.toggle_flashlight(), "El commutador ha d'encendre la llanterna")
	assert_true(gs.flashlight_on, "Després de commutar ha d'estar encesa")

	var recorded: Array = []
	var callback := func(on: bool) -> void:
		recorded.append(on)
	gs.flashlight_changed.connect(callback)
	gs.set_flashlight(false)
	gs.flashlight_changed.disconnect(callback)
	assert_eq(recorded.size(), 1, "Apagar la llanterna ha d'emetre un sol senyal")
	assert_false(bool(recorded[0]) if recorded.size() > 0 else true,
		"El senyal ha de portar l'estat apagat")
	gs.set_flashlight(previous)


## Amb la llanterna encesa, els enemics que persegueixen detecten el jugador
## des de més lluny (FLASHLIGHT_AGGRO_MULT); apagada, mantenen el seu radi.
func test_flashlight_expands_enemy_detection() -> void:
	var text := _read_text(ENEMY_SCRIPT)
	assert_contains(text, "FLASHLIGHT_AGGRO_MULT", "Cal un multiplicador de detecció per la llanterna")
	assert_contains(text, "effective_aggro_range", "El radi efectiu ha de consultar la llanterna")
	assert_contains(text, "var aggro := effective_aggro_range()", "La persecució ha d'usar el radi efectiu")

	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var gs := tree.root.get_node_or_null("GameState") as GameState
	if gs == null:
		skip("No hi ha GameState disponible")
		return
	var dog := MutantDog.new()
	track(dog)
	tree.root.add_child(dog)
	dog.aggro_range = 10.0
	var previous := gs.flashlight_on

	gs.set_flashlight(false)
	assert_true(absf(dog.effective_aggro_range() - 10.0) < 0.001,
		"Amb la llanterna apagada s'ha de mantenir el radi d'aggro")
	gs.set_flashlight(true)
	assert_true(absf(dog.effective_aggro_range() - 17.0) < 0.001,
		"Amb la llanterna encesa el radi ha de multiplicar-se per 1.7")

	gs.set_flashlight(previous)
	tree.root.remove_child(dog)
	dog.queue_free()


## El model de l'arma no ha de rebre la pròpia llanterna (quedaria cremat), però
## sí la resta de llums del món.
func test_viewmodel_is_excluded_from_flashlight() -> void:
	var viewmodel := _read_text("res://scripts/weapon_viewmodel.gd")
	assert_contains(viewmodel, "VIEWMODEL_LAYER_BIT", "El viewmodel ha de tenir una capa de render pròpia")
	assert_contains(viewmodel, "_apply_viewmodel_layer", "Cal aplicar la capa a totes les malles")
	var player := _read_text(PLAYER_SCRIPT)
	assert_contains(player, "light_cull_mask", "La llanterna ha d'excloure el viewmodel")
	assert_contains(player, "VIEWMODEL_LAYER_BIT", "La màscara ha de coincidir amb la capa del viewmodel")


## Commutar la llanterna no ha de mostrar cap missatge al centre de la pantalla:
## només un indicador discret al HUD.
func test_toggle_is_not_an_invasive_feedback_message() -> void:
	var player := _read_text(PLAYER_SCRIPT)
	assert_false(player.contains("LLANTERNA ENCESA"), "No hi ha d'haver missatge central en encendre-la")
	assert_false(player.contains("LLANTERNA APAGADA"), "No hi ha d'haver missatge central en apagar-la")
	# El jugador fa servir `show_feedback` per a l'avís d'arma trencada; el que
	# cal comprovar és que la commutació de la llanterna no hi passi.
	var start := player.find("func _toggle_flashlight(")
	assert_true(start >= 0, "Cal el commutador _toggle_flashlight")
	if start >= 0:
		var end := player.find("\nfunc ", start + 1)
		var body := player.substr(start, (end - start) if end >= 0 else -1)
		assert_false(body.contains("show_feedback"),
			"La llanterna no ha de fer servir el text de retroacció")


## El HUD ha de mostrar la tecla i la pantalla de càrrega ha de tenir el consell.
func test_hud_and_loading_tip_mention_flashlight() -> void:
	var hud := _read_text(HUD_SCRIPT)
	assert_contains(hud, "Bloq Maj: llanterna", "El HUD ha de recordar la tecla de la llanterna")
	assert_contains(hud, "_flashlight_label", "Cal un indicador discret de la llanterna encesa")
	assert_contains(hud, "flashlight_changed", "El HUD ha de reaccionar al senyal de la llanterna")
	var loading := _read_text(LOADING_SCREEN)
	assert_contains(loading, "LLANTERNA", "La pantalla de càrrega ha de tenir un consell de la llanterna")
