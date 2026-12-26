extends McpTestSuite
## Proves del focus únic d'interacció ([E]): el gestor central tria només un
## objectiu, prioritza el més centrat a la pantalla i, en cas d'empat, el més
## proper a la càmera. Així no es pot agafar la barra de ferro i obrir la porta
## de sortida alhora.

const DoorScript := preload("res://scripts/door.gd")
const ItemPickupScript := preload("res://scripts/item_pickup.gd")
const DrawerUnitScript := preload("res://scripts/drawer_unit.gd")
const AimScript := preload("res://scripts/interaction_aim.gd")

const INTERACTABLE_SCRIPTS := [
	"door.gd",
	"bunker_security_door.gd",
	"crafting_bench.gd",
	"drawer_unit.gd",
	"inhibitor_terminal.gd",
	"item_pickup.gd",
	"loot_container.gd",
	"npc.gd",
]


class FakeTarget extends Node3D:
	var score := 0.95
	var distance := 1.0
	var interact_calls := 0

	func _ready() -> void:
		add_to_group("interaction_targets")

	func interaction_score(_cam: Camera3D) -> float:
		return score

	func interaction_distance(_cam: Camera3D) -> float:
		return distance

	func interact() -> void:
		interact_calls += 1


func suite_name() -> String:
	return "interaction_focus"


func _spawn_player(tree: SceneTree, cam_height: float = 0.0) -> Node3D:
	var player := Node3D.new()
	player.add_to_group("player")
	var head := Node3D.new()
	head.name = "Head"
	player.add_child(head)
	var cam := Camera3D.new()
	cam.name = "Camera3D"
	cam.position = Vector3(0.0, cam_height, 0.0)
	cam.current = true
	head.add_child(cam)
	track(player)
	tree.root.add_child(player)
	return player


func _spawn_fake(tree: SceneTree, pos: Vector3, score: float, distance: float) -> FakeTarget:
	var target := FakeTarget.new()
	target.position = pos
	target.score = score
	target.distance = distance
	track(target)
	tree.root.add_child(target)
	return target


func test_every_interactable_registers_with_central_manager() -> void:
	for fname in INTERACTABLE_SCRIPTS:
		var src := FileAccess.get_file_as_string("res://scripts/" + fname)
		assert_contains(src, "add_to_group(\"interaction_targets\")",
			"%s ha d'entrar al grup d'interactuables" % fname)
		assert_contains(src, "func interaction_score", "%s ha d'exposar interaction_score" % fname)
		assert_contains(src, "func interact(", "%s ha d'exposar interact()" % fname)
		assert_false(src.contains("is_action_pressed(\"interact\")"),
			"%s no ha d'escoltar interact pel seu compte" % fname)


func test_only_most_centered_target_interacts() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var previous_modal := GameState.modal_open
	GameState.modal_open = false
	_spawn_player(tree)
	var centered := _spawn_fake(tree, Vector3(0.0, 0.0, -2.0), 0.98, 2.0)
	var side := _spawn_fake(tree, Vector3(1.2, 0.0, -2.0), 0.90, 0.8)
	var cam := AimScript.player_camera()
	assert_true(cam != null, "Cal la càmera del jugador")
	var picked := InteractionManager.pick_target(cam)
	assert_eq(picked, centered, "Ha de guanyar l'objectiu més centrat encara que el del costat sigui més a prop")
	assert_true(InteractionManager.press_interact(), "Prémer interact ha d'executar una interacció")
	assert_eq(centered.interact_calls, 1, "L'objectiu centrat s'ha d'activar una vegada")
	assert_eq(side.interact_calls, 0, "L'objectiu del costat no s'ha d'activar")
	GameState.modal_open = previous_modal


func test_tie_breaks_by_distance_to_camera() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var previous_modal := GameState.modal_open
	GameState.modal_open = false
	_spawn_player(tree)
	var far := _spawn_fake(tree, Vector3(0.0, 0.0, -3.0), 0.95, 3.0)
	var near := _spawn_fake(tree, Vector3(0.0, 0.0, -1.0), 0.945, 1.0)
	var cam := AimScript.player_camera()
	var picked := InteractionManager.pick_target(cam)
	assert_eq(picked, near, "Amb puntuacions gairebé iguals ha de guanyar el més proper a la càmera")
	InteractionManager.press_interact()
	assert_eq(near.interact_calls, 1, "Només el més proper s'ha d'activar")
	assert_eq(far.interact_calls, 0, "El més llunyà no s'ha d'activar")
	GameState.modal_open = previous_modal


func test_does_not_interact_with_modal_open() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var previous_modal := GameState.modal_open
	GameState.modal_open = false
	_spawn_player(tree)
	var target := _spawn_fake(tree, Vector3(0.0, 0.0, -1.5), 1.0, 1.5)
	GameState.modal_open = true
	assert_false(InteractionManager.press_interact(), "Amb un modal obert no s'ha d'interactuar")
	assert_eq(target.interact_calls, 0, "Cap objectiu no s'ha d'activar amb un modal obert")
	GameState.modal_open = previous_modal


func test_centered_iron_bar_beats_exit_door_behind_it() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var prev_modal := GameState.modal_open
	GameState.modal_open = false
	var player := _spawn_player(tree)
	var cam := AimScript.player_camera()
	# Porta de sortida darrere (el seu centre coincideix amb el centre de la pantalla).
	var door := DoorScript.new()
	door.width = 2.0
	door.height = 4.5
	door.position = Vector3(0.0, 0.0, -2.2)
	track(door)
	tree.root.add_child(door)
	door._on_body_entered(player)
	# Barra de ferro just davant la porta, enmig de la mirada.
	var pickup := ItemPickupScript.new()
	pickup.item_id = &"vaines"
	pickup.count = 1
	pickup.position = Vector3(0.0, 0.1, -1.2)
	track(pickup)
	tree.root.add_child(pickup)
	pickup._on_body_entered(player)
	var door_score := door.interaction_score(cam)
	var pickup_score := pickup.interaction_score(cam)
	assert_true(door_score >= 0.0, "La porta ha de ser interactuable des d'aquesta posició")
	assert_true(pickup_score >= 0.0, "La barra ha de ser interactuable des d'aquesta posició")
	var picked := InteractionManager.pick_target(cam)
	assert_eq(picked, pickup,
		"Si tots dos són al centre, ha de guanyar l'objecte més proper (la barra), no la porta del darrere")
	GameState.modal_open = prev_modal


func test_drawer_requires_aiming_at_it() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	_spawn_player(tree, 0.4)
	var cam := AimScript.player_camera()
	var unit := DrawerUnitScript.new()
	unit.position = Vector3(0.0, 0.0, -1.2)
	track(unit)
	tree.root.add_child(unit)
	unit._player_nearby = true
	assert_true(unit.interaction_score(cam) >= 0.0, "Mirant de front la calaixera ha de ser interactuable")
	cam.rotation.y = PI * 0.5
	assert_true(unit.interaction_score(cam) < 0.0,
		"Mirant cap a un altre costat la calaixera propera no s'ha d'activar")
