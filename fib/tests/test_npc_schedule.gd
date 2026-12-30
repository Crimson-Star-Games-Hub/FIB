@tool
extends McpTestSuite
## Horaris dels NPCs: franges que s'executen, absències i tornada a la rutina.

const CommunityScript := preload("res://scripts/raso_community.gd")
const RoutineScript := preload("res://scripts/npc_routine.gd")
const TICK := 1.0 / 60.0

var _old_time := 8.0
var _old_day := 1


class ScheduleNPC:
	extends NPC

	func _build_visuals() -> void:
		pass


func suite_name() -> String:
	return "npc_schedule"


func setup() -> void:
	_old_time = DayNight.time_of_day
	_old_day = DayNight.day
	DayNight.set_time(12.0)
	GameState.modal_open = false
	DialogueManager.flags.clear()


func teardown() -> void:
	DayNight.day = _old_day
	DayNight.set_time(_old_time)
	DialogueManager.flags.clear()


func _spawn(sheet := {}) -> NPC:
	var npc := ScheduleNPC.new()
	npc.sleeps_at_night = false
	for key in sheet:
		npc.set(key, sheet[key])
	track(npc)
	(Engine.get_main_loop() as SceneTree).root.add_child(npc)
	return npc


## Cap franja no pot quedar tapada per una d'anterior: no s'executaria mai.
func test_every_band_runs_at_some_hour() -> void:
	for person in CommunityScript.WORK_ROUTINES:
		var npc := NPC.new()
		track(npc)
		npc.schedule = CommunityScript.work_routine_for(person)
		var used := {}
		for quarter in 96:
			var band: Dictionary = npc._routine.active_schedule_band(float(quarter) * 0.25)
			used[npc.schedule.find(band)] = true
		for i in npc.schedule.size():
			assert_true(used.has(i), "La franja %d de %s no s'executa mai" % [i, person])


func test_an_absent_npc_is_never_solid() -> void:
	var npc := _spawn({"absence_hours": [[10.0, 14.0]]})
	assert_true(npc.is_away(), "A les 12 h és fora")
	npc.make_hostile()
	assert_eq(npc.collision_layer, 0, "Qui és fora no pot xocar amb ningú")
	assert_false(npc.is_hostile(), "Ni atacar des de fora de l'escena")
	DayNight.advance_hours(3.0)
	assert_true(npc.visible and npc.is_hostile(), "En tornar, sí que t'ataca")
	assert_eq(npc.collision_layer, 3, "I se'l pot tocar")


func test_waiting_until_night_never_turns_the_clock_back() -> void:
	DayNight.day = 3
	DayNight.set_time(23.0)
	DialogueManager.apply_effects([{"set_time": 21.0}])
	assert_true(is_equal_approx(DayNight.time_of_day, 21.0), "Ha d'arribar a les 21 h")
	assert_eq(DayNight.day, 4, "Si ja havien passat, són les de l'endemà")
	DayNight.set_time(10.0)
	var before: float = DayNight.total_hours()
	DialogueManager.apply_effects([{"set_time": 21.0}])
	assert_true(is_equal_approx(DayNight.total_hours() - before, 11.0),
		"Esperar compta com a temps que passa (terminis de missió)")


func test_after_waiting_everyone_is_already_in_place() -> void:
	var npc := _spawn({"schedule": [{
		"hours": [[17.0, 21.0]], "position": Vector3(6.0, 0.0, 0.0), "yaw": 1.0,
		"route": [Vector3(6.0, 0.0, 0.0)], "speed": 0.0, "wait": 999.0,
	}]})
	DayNight.skip_hours(6.0)
	assert_true(npc.global_position.distance_to(Vector3(6.0, 0.0, 0.0)) < 0.1,
		"Després d'esperar ja hi és, no hi comença a caminar")
	assert_false(npc.is_returning_to_post(), "Ni ha quedat a mig camí")


## Avança fins que \`done\` és cert o s'acaba el temps.
func _run_until(npc: NPC, done: Callable, seconds := 20.0) -> bool:
	for i in int(seconds / TICK):
		npc._physics_process(TICK)
		if done.call():
			return true
	return false


func _floor() -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(60.0, 1.0, 60.0)
	shape.shape = box
	body.add_child(shape)
	body.position = Vector3(0.0, -0.5, 0.0)
	track(body)
	(Engine.get_main_loop() as SceneTree).root.add_child(body)


func test_after_a_scare_everyone_goes_back_to_their_place() -> void:
	_floor()
	var npc := _spawn({"sleeps_at_night": false})
	npc.flee_from_threat(Vector3(0.0, 0.0, 1.0))
	npc.global_position = Vector3(5.0, 0.0, 4.0)
	npc.rotation.y = 2.0
	npc.calm_from_fear()
	assert_true(_run_until(npc, func() -> bool: return not npc.is_returning_to_post()),
		"Ha d'acabar arribant al seu lloc")
	assert_true(Vector2(npc.global_position.x, npc.global_position.z).length() < 0.6,
		"Després de fugir torna on era")
	assert_true(absf(angle_difference(npc.rotation.y, 0.0)) < 0.1, "I mira cap on mirava")


func test_after_a_fight_the_guard_follows_the_schedule_of_the_hour() -> void:
	_floor()
	var npc := _spawn({"faction": &"raso", "schedule": [{
		"hours": [[17.0, 21.0]], "position": Vector3(6.0, 0.0, 0.0),
		"route": [Vector3(6.0, 0.0, 0.0)], "speed": 0.0, "wait": 999.0,
	}]})
	npc.make_hostile_from_faction()
	DayNight.set_time(18.0)
	npc.global_position = Vector3(-5.0, 0.0, 3.0)
	npc.calm_from_faction()
	assert_true(_run_until(npc, func() -> bool: return not npc.is_returning_to_post()),
		"Ha d'arribar al lloc de les 18 h")
	assert_true(npc.global_position.distance_to(Vector3(6.0, 0.0, 0.0)) < 0.7,
		"Torna a la rutina de l'hora que és, no a la d'abans del combat")


func _wall(pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	body.position = pos
	track(body)
	(Engine.get_main_loop() as SceneTree).root.add_child(body)


func test_routines_walk_around_obstacles() -> void:
	_floor()
	_wall(Vector3(4.0, 1.0, 0.0), Vector3(0.4, 2.0, 3.0))
	var walker := _spawn({"sleep_walk_speed": 2.0})
	walker.day_position = Vector3(8.0, 0.0, 0.0)
	walker._routine.start_return_to_post()
	assert_true(_run_until(walker, func() -> bool: return not walker.is_returning_to_post(), 30.0),
		"Ha d'arribar-hi encara que hi hagi una paret al mig")
	assert_true(walker.global_position.distance_to(Vector3(8.0, 0.0, 0.0)) < 0.6,
		"Ha de rodejar la paret, no quedar-s'hi encallat")
	walker.free()
	var patrol := _spawn({"patrol_route": [Vector3.ZERO, Vector3(8.0, 0.0, 0.0)],
		"patrol_speed": 2.0, "patrol_wait": 0.0})
	assert_true(_run_until(patrol, func() -> bool: return patrol.global_position.x > 7.5, 30.0),
		"La patrulla també")


func test_a_wall_behind_the_goal_is_not_an_obstacle() -> void:
	_floor()
	_wall(Vector3(4.6, 1.0, 0.0), Vector3(0.2, 2.0, 6.0))
	var npc := _spawn({"sleep_walk_speed": 2.0})
	npc.day_position = Vector3(4.0, 0.0, 0.0)
	npc._routine.start_return_to_post()
	assert_true(_run_until(npc, func() -> bool: return not npc.is_returning_to_post(), 6.0),
		"Un lloc de feina arran de paret s'hi va de dret")
	assert_true(absf(npc.global_position.z) < 0.3, "Sense fer cap volta")


## Una vorada baixa que els bigotis no veuen no el pot deixar clavat.
func test_a_curb_does_not_stop_a_walker() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var world := StaticBody3D.new()
	track(world)
	for box in [[Vector3(40, 0.2, 40), Vector3(0, -0.1, 0)], [Vector3(4, 0.2, 2), Vector3(0, 0.1, 3)]]:
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		(shape.shape as BoxShape3D).size = box[0]
		shape.position = box[1]
		world.add_child(shape)
	tree.root.add_child(world)
	var npc := NPC.new()
	track(npc)
	npc.display_name = "Vianant"
	npc.position = Vector3(0, 0.02, 0)
	npc.patrol_speed = 1.2
	tree.root.add_child(npc)
	npc.move_post(Vector3(0, 0, 8), 0.0, [] as Array[Vector3])
	for i in 60 * 20:
		npc._physics_process(1.0 / 60.0)
		if not npc.is_returning_to_post():
			break
	assert_true(npc.global_position.distance_to(Vector3(0, 0, 8)) < 0.8,
		"Ha de passar per sobre de la vorada")
