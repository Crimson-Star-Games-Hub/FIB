@tool
extends McpTestSuite
## Cicle de dia i nit: rellotge (1 minut real = 1 hora), foscor nocturna i
## rutina dels NPC (anar a casa, desaparèixer i tornar de matí).

const DAY_NIGHT_PATH := "res://scripts/day_night.gd"
const RASO_SPAWNER := "res://scripts/raso_npc_spawner.gd"
const AJUNTAMENT_SPAWNER := "res://scripts/ajuntament_spawner.gd"
const HOSPITAL_SPAWNER := "res://scripts/hospital_spawner.gd"
const NPC_SPAWNER := "res://scripts/npc_spawner.gd"


## NPC lleuger per a les proves: no carrega model, prompt ni àrea de detecció.
class SleeperNPC:
	extends NPC

	func _build_visuals() -> void:
		pass

	func _build_prompt() -> void:
		pass

	func _build_detection_area() -> void:
		pass


func suite_name() -> String:
	return "day_night"


func _clock() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("DayNight")


func setup() -> void:
	GameState.modal_open = false
	var clock := _clock()
	if clock != null:
		clock.set_time(12.0)


func test_clock_speed_and_night_window() -> void:
	var script = load(DAY_NIGHT_PATH)
	assert_true(script != null, "day_night.gd ha de carregar")
	if script == null:
		return
	var constants: Dictionary = script.get_script_constant_map()
	assert_eq(int(constants.get("REAL_SECONDS_PER_HOUR", 0)), 60,
		"Cada hora del joc ha de durar 1 minut real")
	assert_eq(int(constants.get("HOURS_PER_DAY", 0)), 24,
		"Un dia ha de tenir 24 hores")
	assert_eq(int(constants.get("SECONDS_PER_DAY", 0)), 24 * 60,
		"Un dia sencer ha de durar 24 minuts reals")

	assert_eq(float(script.night_factor_at(12.0)), 0.0,
		"Al migdia ha de ser ple dia")
	assert_eq(float(script.night_factor_at(2.0)), 1.0,
		"A les 2 de la matinada ha de ser nit tancada")
	assert_true(float(script.night_factor_at(7.0)) < 1.0,
		"El crepuscle del matí ha de ser una transició suau")
	assert_true(float(script.night_factor_at(19.5)) > 0.0,
		"El crepuscle del vespre ha de començar abans de les 20:00")


func test_total_hours_counts_full_days() -> void:
	var clock := _clock()
	if clock == null:
		skip("No hi ha l'autoload DayNight")
		return
	clock.day = 1
	clock.set_time(8.0)
	assert_true(absf(clock.total_hours() - 8.0) < 0.01,
		"El dia 1 a les 08:00 han passat 8 hores de joc")
	clock.day = 4
	clock.set_time(8.0)
	assert_true(absf(clock.total_hours() - 80.0) < 0.01,
		"El dia 4 a les 08:00 han passat 80 hores de joc")


func test_clock_advances_one_hour_per_minute() -> void:
	var clock := _clock()
	if clock == null:
		skip("No hi ha l'autoload DayNight")
		return
	clock.set_time(10.0)
	clock.advance_seconds(60.0)
	assert_true(absf(clock.time_of_day - 11.0) < 0.01,
		"Després de 60 segons reals ha de ser una hora més tard")
	assert_true(clock.is_night() == false, "A les 11:00 encara és de dia")
	clock.advance_seconds(60.0 * 10.0)
	assert_true(clock.is_night(), "A les 21:00 ha de ser de nit")
	assert_contains(clock.clock_text(), "21:00", "El rellotge ha de mostrar l'hora del joc")


func test_advance_hours_jumps_the_clock() -> void:
	var clock := _clock()
	if clock == null:
		skip("No hi ha l'autoload DayNight")
		return
	clock.day = 1
	clock.set_time(8.0)
	clock.advance_hours(0.5)
	assert_true(absf(clock.time_of_day - 8.5) < 0.01,
		"Mitja hora ha d'avançar el rellotge 30 minuts")
	clock.advance_hours(12.0)
	assert_true(absf(clock.time_of_day - 20.5) < 0.01, "12 hores han d'avançar mig dia")
	assert_true(clock.is_night(), "A les 20:30 ja ha de ser de nit")
	clock.advance_hours(24.0)
	assert_eq(clock.day, 2, "Un dia sencer ha de sumar un dia al comptador")
	assert_true(absf(clock.time_of_day - 20.5) < 0.01,
		"24 hores han de deixar la mateixa hora del dia")


func test_lighting_gets_dark_at_night() -> void:
	var script = load(DAY_NIGHT_PATH)
	assert_true(script != null, "day_night.gd ha de carregar")
	if script == null:
		return
	var dn = script.new()
	track(dn)
	var light := DirectionalLight3D.new()
	track(light)
	light.light_energy = 2.0
	light.light_color = Color(1.0, 0.8, 0.55)
	var env := Environment.new()
	env.ambient_light_energy = 1.0
	env.ambient_light_color = Color(0.6, 0.55, 0.45)
	env.fog_light_color = Color(0.55, 0.42, 0.3)
	env.fog_density = 0.004
	dn._sun = light
	dn._env = env
	dn._base_sun_energy = 2.0
	dn._base_sun_color = Color(1.0, 0.8, 0.55)
	dn._base_ambient_energy = 1.0
	dn._base_ambient_color = Color(0.6, 0.55, 0.45)
	dn._base_fog_color = Color(0.55, 0.42, 0.3)
	dn._base_fog_density = 0.004
	dn.time_of_day = 22.0
	dn._applied_night = -1.0
	dn._apply_lighting()
	assert_true(light.light_energy < 0.2, "De nit el sol s'ha d'apagar")
	assert_true(env.ambient_light_energy < 0.35, "De nit l'ambient s'ha d'enfosquir")
	assert_true(env.fog_density > 0.004, "De nit la boira ha de ser més espessa")


func test_npc_goes_home_at_night_and_wakes_in_the_morning() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var clock := _clock()
	if tree == null or clock == null:
		skip("No hi ha SceneTree o DayNight")
		return
	clock.set_time(12.0)
	var npc := SleeperNPC.new()
	track(npc)
	npc.home_position = Vector3(0.0, 0.0, 3.0)
	npc.sleeps_at_night = true
	npc.patrol_route = [Vector3(0.0, 0.0, 0.0)]
	npc.patrol_speed = 1.0
	tree.root.add_child(npc)
	npc.global_position = Vector3(0.0, 0.0, 0.0)
	assert_false(npc.is_sleeping(), "De dia l'NPC ha de ser fora de casa")

	clock.set_time(22.0)
	assert_true(npc.is_going_home(), "En fer-se fosc ha de començar a anar a casa")
	for i in range(360):
		npc._physics_process(1.0 / 60.0)
	assert_true(npc.is_sleeping(), "En arribar a casa ha de desaparèixer")
	assert_false(npc.visible, "Dormint no s'ha de veure")
	assert_eq(npc.collision_layer, 0, "Dormint no ha de tenir col·lisió")

	clock.set_time(12.0)
	assert_false(npc.is_sleeping(), "De matí ha de despertar")
	assert_true(npc.visible, "De matí ha de tornar a aparèixer")
	assert_eq(npc.collision_layer, 1, "De matí ha de recuperar la col·lisió")
	var home_dist := Vector2(npc.global_position.x, npc.global_position.z).distance_to(Vector2(0.0, 3.0))
	assert_true(home_dist < 0.1, "Ha de tornar a aparèixer a la porta de casa seva")
	assert_true(npc.is_returning_to_post(), "De matí ha de tornar caminant al seu lloc de dia")
	for i in range(360):
		npc._physics_process(1.0 / 60.0)
	var post_dist := Vector2(npc.global_position.x, npc.global_position.z).distance_to(Vector2(0.0, 0.0))
	assert_true(post_dist < 0.5, "Ha de tornar al lloc on passa el dia")
	assert_false(npc.is_returning_to_post(), "En arribar al lloc de dia ha de reprendre la rutina")


func test_guards_and_mayor_do_not_sleep() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var clock := _clock()
	if tree == null or clock == null:
		skip("No hi ha SceneTree o DayNight")
		return
	clock.set_time(12.0)
	var guard := SleeperNPC.new()
	track(guard)
	guard.home_position = Vector3(1.0, 0.0, 0.0)
	guard.sleeps_at_night = true
	guard.faction_guard = true
	var off_duty := SleeperNPC.new()
	track(off_duty)
	off_duty.home_position = Vector3(2.0, 0.0, 0.0)
	off_duty.sleeps_at_night = false
	tree.root.add_child(guard)
	tree.root.add_child(off_duty)
	clock.set_time(22.0)
	assert_false(guard.is_going_home(), "Un guàrdia de facció no ha d'anar a dormir")
	assert_false(off_duty.is_going_home(), "Un NPC marcat com a no dormidor no ha d'anar a casa")


func test_spawners_assign_homes_and_non_sleepers() -> void:
	var raso := _sheets(RASO_SPAWNER)
	for npc_name in ["Remedios", "Joaquín"]:
		assert_true((raso[npc_name] as Dictionary).has("home"), "%s ha de tenir casa" % npc_name)
	assert_false((raso["Sargento"] as Dictionary).has("home"),
		"El Sargento no ha d'anar a casa a dormir")
	assert_false(bool((raso["Sargento"] as Dictionary).get("sleeps_at_night", true)),
		"El Sargento ha de ser no dormidor")

	var garcia: Dictionary = _sheets(HOSPITAL_SPAWNER)["Doctor Garcia"]
	assert_true(garcia.get("home_position") is Vector3,
		"El Doctor Garcia ha de tenir una camilla on dormir")
	assert_true(bool(garcia.get("sleeps_at_night", true)), "El Doctor Garcia ha de dormir de nit")

	var ajuntament = load(AJUNTAMENT_SPAWNER)
	assert_true(ajuntament != null, "El spawner de l'Ajuntament ha de carregar")
	if ajuntament != null:
		var a: Dictionary = ajuntament.get_script_constant_map()
		var anon: Array = a.get("NON_SLEEPERS", [])
		assert_true(anon.has("Alcalde"), "L'Alcalde no ha de dormir mai")
		assert_true(anon.has("Carlos"), "En Carlos és guàrdia i tampoc no dorm")

	var mansion := _sheets(NPC_SPAWNER)
	for npc_name in ["Guàrdia de Seguretat", "Guàrdia del Despatx", "Guarda"]:
		assert_false(bool((mansion[npc_name] as Dictionary).get("sleeps_at_night", true)),
			"%s no ha de dormir" % npc_name)

## Fitxes que crea un spawner, indexades pel nom visible.
func _sheets(path: String) -> Dictionary:
	var spawner: Node = (load(path) as GDScript).new()
	var out := {}
	for sheet in spawner.call("full_roster"):
		out[String(sheet["display_name"])] = sheet
	spawner.free()
	return out
