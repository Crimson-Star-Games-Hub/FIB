@tool
extends McpTestSuite
## Tests del menú de pausa (construcció, botons inhabilitats i congelació).


func suite_name() -> String:
	return "pause_menu"


var _prev_save_dir := ""
var _prev_first_mission := true


func setup() -> void:
	_prev_save_dir = SaveGame.save_dir
	_prev_first_mission = GameState.first_mission
	SaveGame.save_dir = "user://test_partides_pause"
	for slot_id in SaveGame.ALL_SLOTS:
		SaveGame.delete_slot(slot_id)
	GameState.first_mission = true


func teardown() -> void:
	# Garantim que cap test deixi el joc en pausa.
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		tree.paused = false
	SaveGame.save_dir = _prev_save_dir
	GameState.first_mission = _prev_first_mission
	for slot_id in SaveGame.ALL_SLOTS:
		SaveGame.delete_slot(slot_id)


func _instantiate_pause() -> PauseMenu:
	var menu := PauseMenu.new()
	Engine.get_main_loop().root.add_child(menu)
	track(menu)
	return menu


func test_pause_menu_builds_buttons() -> void:
	var menu := _instantiate_pause()
	var buttons: Node = menu._buttons
	assert_true(buttons != null, "Hi ha d'haver un contenidor de botons")
	for name in ["Continuar", "Carregar", "Guardar", "Opcions", "Sortir"]:
		var btn := buttons.get_node_or_null(name)
		assert_true(btn != null, "Falta el botó %s" % name)
		assert_true(btn is Button, "%s ha de ser un Button" % name)
	var load_btn := buttons.get_node("Carregar") as Button
	var save_btn := buttons.get_node("Guardar") as Button
	assert_true(load_btn.disabled, "Carregar ha d'estar inhabilitat (sense guardat)")
	assert_true(save_btn.disabled, "Guardar ha d'estar inhabilitat (sense guardat)")
	assert_false((buttons.get_node("Continuar") as Button).disabled, "Continuar ha d'estar habilitat")
	assert_false((buttons.get_node("Sortir") as Button).disabled, "Sortir ha d'estar habilitat")


func test_pause_freezes_and_resumes() -> void:
	var menu := _instantiate_pause()
	menu.open()
	var tree := Engine.get_main_loop() as SceneTree
	assert_true(menu.visible, "El menú ha d'estar visible en obrir")
	assert_true(tree.paused, "El joc s'ha de congelar en obrir")
	menu._resume()
	assert_false(tree.paused, "El joc s'ha de descongelar en continuar")
	assert_false(menu.visible, "El menú s'ha d'amagar en continuar")


func test_pause_options_open_and_close() -> void:
	var menu := _instantiate_pause()
	menu.open()
	menu._on_options()
	assert_true(menu._options.visible, "Les opcions han d'estar visibles")
	assert_false(menu._buttons.visible, "Els botons de pausa s'han d'amagar")
	menu._on_options_closed()
	assert_true(menu._buttons.visible, "Els botons de pausa tornen en tancar opcions")
	menu._resume()
