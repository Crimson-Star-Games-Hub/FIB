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
