extends McpTestSuite
## Proves de les portes blindades del búnker: quatre portes entre sales,
## finestres de vidre, botons a les dues cares i obertura/tancament amb
## col·lisió que bloqueja el pas només quan és tancada.

const BUNKER_WORLD := "res://scripts/bunker_world.gd"
const DOOR_SCRIPT_PATH := "res://scripts/bunker_security_door.gd"
const DoorScript := preload("res://scripts/bunker_security_door.gd")


func suite_name() -> String:
	return "bunker_security_doors"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_bunker_world_builds_four_doors_with_buttons_and_windows() -> void:
	var world := _read_text(BUNKER_WORLD)
	assert_contains(world, "BUNKER_DOOR_SCRIPT", "El búnker ha de carregar el mòdul de portes blindades")
	assert_contains(world, "_build_bunker_doors()", "El búnker ha de construir les portes de seguretat")
	for door_name in ["PortaMagatzem", "PortaGeneradors", "PortaPassadis", "PortaControl"]:
		assert_contains(world, door_name, "Falta la porta '%s' al búnker" % door_name)
	var door_src := _read_text(DOOR_SCRIPT_PATH)
	for token in ["WINDOW_BOTTOM", "glass_material", "_build_buttons",
			"button_count", "_best_looked_button", "interaction_targets",
			"interaction_score", "func interact(", "add_to_group(\"interaction_targets\")",
			"_col_shape.disabled = true",
			"_refresh_indicators", "Label3D", "door_open_stream(true)",
			"MaterialFactory", "BrutalistMaterialLibrary"]:
		assert_contains(door_src, token, "La porta blindada ha de tenir: %s" % token)


func test_security_door_has_two_buttons_glass_and_opens_without_collision() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var door = DoorScript.new()
	track(door)
	door.width = 3.46
	door.height = 2.66
	door.position = Vector3(0.0, door.height * 0.5, 0.0)
	tree.root.add_child(door)
	assert_eq(door.button_count(), 2, "Cada porta ha de tenir un botó a cada cara")
	assert_false(door.is_open(), "La porta comença tancada")
	assert_false(ZfightGuard.has_conflicts(door),
		"La porta no pot tenir cares coplanars amb materials diferents")
	assert_true(door._col_shape != null and not door._col_shape.disabled,
		"Tancada, la porta ha de bloquejar el pas")
	var glass_count := 0
	var prompt_labels: Array[Label3D] = []
	var stack: Array[Node] = [door]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			var mat := mi.material_override as BaseMaterial3D
			if mat != null and mat.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				glass_count += 1
		if n is Label3D:
			prompt_labels.append(n as Label3D)
		for c in n.get_children():
			stack.append(c)
	assert_gt(glass_count, 0, "Les fulles han de tenir finestres de vidre transparent")
	var has_open_prompt := false
	var has_close_prompt := false
	for label in prompt_labels:
		if label.text == "Obrir porta [E]":
			has_open_prompt = true
		if label.text == "Tancar porta [E]":
			has_close_prompt = true
	assert_true(has_open_prompt, "Els botons han de mostrar el prompt d'obrir")
	door._toggle()
	assert_true(door.is_open(), "El botó ha d'obrir la porta")
	assert_true(door._col_shape.disabled, "Oberta, la porta ha d'alliberar el pas")
	assert_eq(door._open_col_shapes.size(), 2,
		"Una porta blindada oberta ha de tenir col·lisió a les dues fulles")
	for raw_col in door._open_col_shapes:
		var col := raw_col as CollisionShape3D
		assert_true(col.disabled, "Durant el gir les fulles no poden empènyer el jugador")
	door._on_swing_finished()
	for raw_col in door._open_col_shapes:
		var col := raw_col as CollisionShape3D
		assert_false(col.disabled, "Un cop oberta, les fulles han de tenir col·lisió")
	has_close_prompt = false
	for label in prompt_labels:
		if label.text == "Tancar porta [E]":
			has_close_prompt = true
	assert_true(has_close_prompt, "Els botons han d'actualitzar el text a tancar")


func test_looking_at_button_and_pressing_interact_opens_the_door() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var previous_modal := GameState.modal_open
	GameState.modal_open = false
	var door = DoorScript.new()
	track(door)
	door.width = 3.46
	door.height = 2.66
	door.position = Vector3(0.0, door.height * 0.5, 0.0)
	tree.root.add_child(door)
	var root_button := door._buttons[0]["root"] as Node3D
	var button_pos := root_button.global_position
	var player := Node3D.new()
	player.add_to_group("player")
	var head := Node3D.new()
	head.name = "Head"
	player.add_child(head)
	var cam := Camera3D.new()
	cam.name = "Camera3D"
	cam.current = true
	head.add_child(cam)
	tree.root.add_child(player)
	player.global_position = button_pos + Vector3(0.0, 0.0, 1.0)
	door._on_button_area_entered(player, 0)
	var prompt := door._buttons[0]["prompt"] as Label3D
	assert_true(prompt.visible, "El prompt del botó s'ha de mostrar quan el jugador és a prop")
	assert_eq(door._best_looked_button(), 0, "Mirar el botó de front ha de detectar-lo")
	var press := InputEventAction.new()
	press.action = &"interact"
	press.pressed = true
	InteractionManager._unhandled_input(press)
	assert_true(door.is_open(), "Prémer interact mirant el botó ha d'obrir la porta")
	assert_true(door._col_shape.disabled, "En obrir-se pel botó s'ha d'alliberar la col·lisió")
	tree.root.remove_child(door)
	door.queue_free()
	tree.root.remove_child(player)
	player.queue_free()
	GameState.modal_open = previous_modal
