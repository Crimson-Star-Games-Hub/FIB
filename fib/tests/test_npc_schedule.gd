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
