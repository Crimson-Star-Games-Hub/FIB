extends McpTestSuite
## Proves del comportament de patrulla i alerta dels gossos mutants:
## punts de patrulla, locomoció Idle/Walk, alerta per so sense línia de visió,
## retorn a la calma i adquisició visual posterior.

const SPAWNER := "res://scripts/mutant_dog_spawner.gd"
const ENEMY := "res://scripts/enemy.gd"
const DOG := "res://scripts/mutant_dog.gd"
const DOG_MODEL := "res://scripts/mutant_dog_model.gd"
const AUDIO := "res://scripts/audio_director.gd"


class NoisePlayer extends CharacterBody3D:
	var crouched := false

	func is_crouching() -> bool:
		return crouched


func suite_name() -> String:
	return "dog_patrol"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_spawner_defines_patrol_points_and_hearing_for_every_dog() -> void:
	var script = load(SPAWNER)
	assert_true(script != null, "El spawner de gossos ha de carregar")
	if script == null:
		return
	var zones: Dictionary = (script.get_script_constant_map() as Dictionary).get("ZONES", {})
	for zone_name in ["clavegueram", "bunker"]:
		var entries: Array = zones.get(zone_name, [])
		assert_gt(entries.size(), 0, "La zona '%s' ha de tenir gossos" % zone_name)
		for entry in entries:
			if not (entry is Dictionary):
				continue
			var e: Dictionary = entry as Dictionary
			var patrol: Array = e.get("patrol", []) as Array
			assert_true(patrol.size() >= 2,
				"Cada gos de '%s' ha de tenir almenys dos punts de patrulla" % zone_name)
			if patrol.size() >= 1:
				assert_true((patrol[0] as Vector3).distance_to(
					e.get("pos", Vector3.ZERO) as Vector3) < 0.05,
					"La patrulla ha de començar a la posició inicial del gos")
	var spawner := _read_text(SPAWNER)
	assert_contains(spawner, "dog.patrol_points.append", "El spawner ha de carregar els punts de patrulla")
	assert_contains(spawner, "dog.hearing_range", "El spawner ha de configurar l'oïda dels gossos")
	var enemy := _read_text(ENEMY)
	for token in ["patrol_points", "hearing_range", "Perception",
			"_update_patrol", "_player_noise_factor", "is_alerted", "is_patrolling"]:
		assert_contains(enemy, token, "Enemy ha de tenir el sistema de patrulla/alerta: %s" % token)


func test_model_idle_speed_changes_while_alerted() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var model := MutantDogModel.new()
	track(model)
	tree.root.add_child(model)
	model.setup()
	var ap := model.animation_player()
	assert_true(ap != null, "El model del gos ha de tenir AnimationPlayer")
	if ap == null:
		return
	model.set_alerted(true)
	assert_true(model.is_alerted(), "El model ha de recordar l'estat d'alerta")
	model.update_locomotion(0.0)
	assert_eq(model.current_animation(), &"Idle", "En alerta i aturat ha de mantenir Idle")
	assert_gt(ap.speed_scale, 1.2, "L'Idle en alerta ha de ser més viu")
	model.set_alerted(false)
	model.update_locomotion(0.0)
	assert_true(absf(ap.speed_scale - 1.0) < 0.01, "En calma l'Idle torna a la velocitat normal")


func test_dog_patrols_between_points_and_alternates_walk_and_idle() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var previous_modal := GameState.modal_open
	GameState.modal_open = false
	var player := Node3D.new()
	player.add_to_group("player")
	tree.root.add_child(player)
	player.global_position = Vector3(0.0, 0.0, 100.0)

	var dog := MutantDog.new()
	track(dog)
	dog.setup("Gos patrulla", 50.0, 0.0, Attribute.VIOLENCIA, 0, 0)
	dog.chase_speed = 3.2
	dog.aggro_range = 2.0
	dog.attack_range = 1.0
	dog.aggro_needs_sight = true
	dog.patrol_points = [Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.0, 1.5)]
	dog.patrol_speed = 1.3
	dog.patrol_wait_min = 0.25
	dog.patrol_wait_max = 0.25
	dog.position = Vector3.ZERO
	tree.root.add_child(dog)
	dog._patrol_wait = -1.0
	dog._patrol_index = 1
	var saw_walk := false
	for i in range(40):
		dog._physics_process(1.0 / 60.0)
		if dog.dog_model().current_animation() == &"Walk":
			saw_walk = true
	assert_true(saw_walk, "El gos ha de caminar amb l'animació Walk entre punts de patrulla")
	assert_true(dog.global_position.z > 0.3, "El gos s'ha de moure cap al punt de patrulla")
	assert_true(dog.is_patrolling(), "Mentre camina entre punts ha d'estar en estat de patrulla")
	var rested_at_point := false
	for i in range(220):
		dog._physics_process(1.0 / 60.0)
		if dog.global_position.distance_to(Vector3(0.0, 0.0, 1.5)) < 0.45 \
				and dog.dog_model().current_animation() == &"Idle":
			rested_at_point = true
			break
	assert_true(rested_at_point, "En arribar al punt de patrulla s'ha d'aturar amb l'animació Idle")

	tree.root.remove_child(dog)
	dog.queue_free()
	tree.root.remove_child(player)
	player.queue_free()
	GameState.modal_open = previous_modal


func test_dog_alerts_on_noise_without_sight_then_chases_when_it_sees() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var previous_modal := GameState.modal_open
	GameState.modal_open = false
	var player := NoisePlayer.new()
	player.add_to_group("player")
	tree.root.add_child(player)
	player.global_position = Vector3(0.0, 0.0, 8.0)
	player.velocity = Vector3(5.0, 0.0, 0.0)
	player.crouched = false

	var wall := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(6.0, 3.0, 0.6)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector3(0.0, 1.5, 4.0)
	tree.root.add_child(wall)

	var dog := MutantDog.new()
	track(dog)
	dog.setup("Gos alerta", 50.0, 0.0, Attribute.VIOLENCIA, 0, 0)
	dog.chase_speed = 3.2
	dog.aggro_range = 4.0
	dog.attack_range = 1.0
	dog.hearing_range = 10.0
	dog.aggro_needs_sight = true
	dog.position = Vector3.ZERO
	tree.root.add_child(dog)
	dog._physics_process(1.0 / 60.0)
	assert_false(dog.is_in_combat(), "Amb una paret al mig el gos no ha de veure el jugador")
	assert_true(dog.is_alerted(), "Si sent el jugador sense veure'l, el gos ha d'entrar en alerta")
	assert_true(dog.dog_model().is_alerted(), "El model ha de mostrar l'estat d'alerta")
	var walking_noise: float = dog._player_noise_factor()
	player.velocity = Vector3(2.6, 0.0, 0.0)
	player.crouched = true
	var crouched_noise: float = dog._player_noise_factor()
	assert_true(crouched_noise < walking_noise * 0.5,
		"Ajupit el soroll del jugador ha de ser molt menor que caminant")
	player.crouched = false
	player.velocity = Vector3.ZERO
	# Primer mira cap al soroll i després hi va; si no troba res, es calma.
	for i in range(150):
		dog._physics_process(1.0 / 60.0)
	assert_gt(dog.global_position.distance_to(Vector3.ZERO), 1.0, "El gos ha d'anar cap al soroll")
	# El jugador se n'ha anat: ni el troba ni el sent.
	player.global_position = Vector3(60.0, 0.0, 60.0)
	for i in range(1100):
		dog._physics_process(1.0 / 60.0)
	assert_false(dog.is_alerted(), "Si no troba ningú, s'ha de rendir")
	assert_false(dog.dog_model().is_alerted(), "El model ha de tornar a la calma")
	assert_true(dog.global_position.distance_to(Vector3.ZERO) < 1.0, "I tornar al seu lloc")

	tree.root.remove_child(wall)
	wall.queue_free()
	player.global_position = dog.global_position + Vector3(0.0, 0.0, -3.0)
	dog.rotation.y = 0.0
	dog._physics_process(1.0 / 60.0)
	assert_true(dog.is_in_combat(), "Sense paret i a l'abast visual, el gos ha de passar a perseguir")

	AudioDirector.play_dog_alert(Vector3.ZERO)
	var audio_src := _read_text(AUDIO)
	assert_contains(audio_src, "play_dog_alert", "El gruny d'alerta ha de tenir el seu reproductor")

	tree.root.remove_child(dog)
	dog.queue_free()
	tree.root.remove_child(player)
	player.queue_free()
	GameState.modal_open = previous_modal
