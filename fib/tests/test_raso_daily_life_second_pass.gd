@tool
extends McpTestSuite
## Segona passada de vida quotidiana d'El Raso: postures de treball/seure/
## recolzar-se a `CharacterAnimator`, veïns genèrics repartits per franges
## (mercat al matí, església a la pregària, plaça al capvespre), parades
## desmuntades fora d'horari i rutines de feina dels personatges únics.

const CommunityScript := preload("res://scripts/raso_community.gd")
const DailyLifeScript := preload("res://scripts/raso_daily_life.gd")
const RASO_GASOLINERA := "res://scripts/raso_gasolinera.gd"
const RASO_WORLD := "res://scripts/raso_world.gd"
const RASO_SPAWNER := "res://scripts/raso_npc_spawner.gd"

var _old_time := 12.0
var _old_day := 1


class ScheduleNPC:
	extends NPC

	func _build_visuals() -> void:
		pass

	func _build_prompt() -> void:
		pass

	func _build_detection_area() -> void:
		pass


func suite_name() -> String:
	return "raso_daily_life_second_pass"


func setup() -> void:
	GameState.modal_open = false
	var clock := _clock()
	if clock != null:
		_old_time = float(clock.get("time_of_day"))
		_old_day = int(clock.get("day"))
		clock.set_time(12.0)


func teardown() -> void:
	GameState.modal_open = false
	var clock := _clock()
	if clock != null:
		clock.set("day", _old_day)
		clock.set_time(_old_time)


func _clock() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null("DayNight")


func _text(path: String) -> String:
	return FileAccess.get_file_as_string(path)


func test_community_has_more_neighbours_with_market_prayer_and_plaza_bands() -> void:
	assert_true(CommunityScript.HABITANTS.size() >= 8,
		"Hi ha d'haver més veïns genèrics que abans (8 com a mínim)")
	var market_count := 0
	var plaza_count := 0
	var church_count := 0
	for raw in CommunityScript.HABITANTS:
		var cfg: Dictionary = raw as Dictionary
		var schedule: Array = cfg.get("schedule", [])
		assert_true(schedule.size() >= 1,
			"Cada habitant ha de tenir franges horàries (%s)" % String(cfg.get("id", "")))
		var acts: Array = []
		for band in schedule:
			var b: Dictionary = band as Dictionary
			acts.append(StringName(b.get("activity", &"")))
			if StringName(b.get("activity", &"")) == &"placa":
				assert_true(b.has("pose") and StringName(b.get("pose")) in [&"sit", &"lean"],
					"L'estada a la plaça ha de tenir postura de seure o recolzar-se")
			if StringName(b.get("activity", &"")) == &"mercat":
				assert_true(CommunityScript.is_in_hours(10.0, b.get("hours", [])),
					"El mercat ha de ser una franja del matí/migdia")
		if acts.has(&"mercat"):
			market_count += 1
		if acts.has(&"placa"):
			plaza_count += 1
		if bool(cfg.get("goes_to_church", false)):
			church_count += 1
		assert_true(HouseRegistry.GENERIC_HOMES.has(cfg.get("home", &"")),
			"Cada veí genèric ha de tenir casa registrada")
	assert_true(market_count >= 3, "Cal gent al mercat al matí")
	assert_true(plaza_count >= 3, "Cal gent a la plaça al capvespre")
	assert_true(church_count >= 4, "Els fidels han d'anar a l'església a la pregària")
	assert_true(CommunityScript.is_prayer_hour(9.5) and CommunityScript.is_prayer_hour(19.0),
		"L'horari de pregària s'ha de mantenir")


func test_unique_work_routines() -> void:
	for npc_name in ["Joaquín", "Paco", "Toño", "Sargento"]:
		var bands: Array = CommunityScript.work_routine_for(npc_name)
		assert_true(bands.size() >= 1,
			"%s ha de tenir una rutina de feina definida" % npc_name)
		assert_true(CommunityScript.work_hours_for(npc_name).size() >= 1,
			"%s ha de tenir hores de treball" % npc_name)
		var has_pose := false
		for raw in bands:
			var b: Dictionary = raw as Dictionary
			if b.has("pose") and StringName(b.get("pose")) in [&"work", &"sit", &"lean"]:
				has_pose = true
		assert_true(has_pose, "%s ha de tenir alguna postura de feina" % npc_name)
	var joaquin := CommunityScript.work_routine_for("Joaquín")
	var j0: Dictionary = joaquin[0]
	assert_true(CommunityScript.is_in_hours(12.0, j0.get("hours", [])),
		"En Joaquín ha de treballar al migdia")
	assert_eq(StringName(j0.get("pose")), &"work", "En Joaquín ha de treballar dempeus")
	var sargento := CommunityScript.work_routine_for("Sargento")
	assert_true(sargento.size() >= 2, "El Sargento ha de tenir fases de guàrdia i ronda")
	# Regressió: els extrems de la guàrdia eren els centres de les columnes del
	# porxo (16,45,-29,6) i (21,55,-29,6); l'arribada (< 0,3 m) hi era
	# inabastable amb la col·lisió del pilar i el Sargento orbitava al voltant
	# de cada columna. Cap punt de la rutina no hi pot caure a sobre.
	var column_centres := [Vector2(16.45, -29.6), Vector2(21.55, -29.6)]
	for raw_band in sargento:
		var band: Dictionary = raw_band as Dictionary
		var points: Array = [band.get("position", Vector3.ZERO)]
		points.append_array(band.get("route", []))
		for point in points:
			var p := point as Vector3
			for centre in column_centres:
				var flat := Vector2(p.x, p.z).distance_to(centre)
				assert_true(flat >= 1.0,
					"El Sargento no pot tenir punts de ruta sobre les columnes del porxo")
	var spawner := _text(RASO_SPAWNER)
	assert_contains(spawner, "CommunityScript.work_routine_for",
		"El spawner ha d'aplicar les rutines de feina")
	assert_contains(spawner, "sheet[\"schedule\"] =", "Els NPC han de rebre la seva rutina diària")


func test_animator_daily_poses_work_sit_and_lean() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or not tree.root.is_inside_tree():
		skip("No hi ha SceneTree disponible")
		return
	var npc := NPC.new()
	track(npc)
	npc.display_name = "Postura"
	npc.model_id = &"raso_vei"
	npc.dialogue_id = &"raso_vei"
	npc.sleeps_at_night = false
	npc.patrol_route = []
	tree.root.add_child(npc)
	var animator = npc.animator()
	assert_true(animator != null, "Cal un CharacterAnimator")
	if animator == null:
		return
	var skel: Skeleton3D = npc.modular_character().skeleton()
	var hand := _bone(skel, "hand_r")
	var thigh := _bone(skel, "thigh_l")
	assert_true(hand >= 0 and thigh >= 0, "Calen ossos hand_r i thigh_l")
	var idle_hand: Vector3 = skel.get_bone_global_pose(hand).origin
	animator.set_pose(&"work")
	assert_eq(animator.current_pose(), &"work", "La postura de treball s'ha de fixar")
	_step(animator, 0.7, skel)
	assert_true(animator.is_pose_active(), "La postura de treball ha de quedar activa")
	var work_hand: Vector3 = skel.get_bone_global_pose(hand).origin
	assert_true(work_hand.distance_to(idle_hand) > 0.08,
		"Treballant, les mans es mouen respecte del repòs")
	animator.set_pose(&"sit")
	assert_eq(animator.current_pose(), &"sit", "La postura de seure s'ha de fixar")
	_step(animator, 0.7, skel)
	assert_true(animator.pose_vertical_offset() < -0.1,
		"Assegut, el model baixa perquè el maluc quedi al seient")
	var sit_thigh: Quaternion = skel.get_bone_global_pose(thigh).basis.get_rotation_quaternion()
	assert_true(sit_thigh.angle_to(Quaternion.IDENTITY) > 0.4,
		"Assegut, les cuixes han de girar cap endavant")
	animator.set_pose(&"lean")
	assert_eq(animator.current_pose(), &"lean", "La postura de recolzar-se s'ha de fixar")
	_step(animator, 0.7, skel)
	assert_true(is_zero_approx(animator.pose_vertical_offset()),
		"Recolzat no baixa el model com assegut")
	animator.set_pose(&"postura_inventada")
	assert_eq(animator.current_pose(), &"", "Una postura desconeguda ha de tornar al repòs")
	# El combat té prioritat sobre la postura quotidiana.
	animator.set_pose(&"work")
	npc.make_hostile()
	animator.set_combat_ready(true)
	_step(animator, 0.2, skel)
	assert_eq(animator.current_pose(), &"work",
		"La postura es conserva desada, però el combat mana a l'aplicar-la")
	tree.root.remove_child(npc)
	npc.queue_free()


func test_npc_schedule_switches_pose_and_place_by_hour() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var clock := _clock()
	if tree == null or clock == null:
		skip("No hi ha SceneTree o DayNight")
		return
	clock.set_time(12.0)
	var npc := ScheduleNPC.new()
	track(npc)
	npc.display_name = "Veí"
	npc.sleeps_at_night = false
	npc.schedule = [{
		"hours": [[17.0, 21.0]],
		"position": Vector3(4.0, 0.1, 4.0),
		"route": [Vector3(4.0, 0.1, 4.0)],
		"yaw": PI,
		"speed": 0.0,
		"wait": 999.0,
		"pose": &"lean",
		"activity": &"placa",
	}]
	npc.position = Vector3(0.0, 0.0, 0.0)
	tree.root.add_child(npc)
	assert_eq(npc.daily_pose, &"", "A migdia no li toca cap postura de la franja")
	clock.set_time(18.0)
	assert_eq(npc.daily_pose, &"lean", "Al capvespre ha de prendre la postura de la plaça")
	assert_eq(npc.current_activity, &"placa", "L'activitat ha de passar a plaça")
	assert_true(npc.is_returning_to_post(),
		"En canviar de franja ha de caminar cap al lloc nou")
	# El destí de la franja és el punt de la plaça.
	clock.set_time(12.0)
	assert_eq(npc.current_activity, &"", "Fora de la franja ha de tornar a la rutina base")
	tree.root.remove_child(npc)
	npc.queue_free()


func test_market_stalls_are_dismantled_outside_opening_hours() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var clock := _clock()
	if tree == null or clock == null:
		skip("No hi ha SceneTree o DayNight")
		return
	var life = DailyLifeScript.new()
	track(life)
	tree.root.add_child(life)
	var open := Node3D.new()
	var closed := Node3D.new()
	track(open)
	track(closed)
	tree.root.add_child(open)
	tree.root.add_child(closed)
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	open.add_child(shape)
	life.register_market_stall(open, closed)
	assert_eq(life.market_stall_count(), 1, "La parada s'ha de registrar")
	clock.set_time(12.0)
	life._refresh_source_state()
	life._apply_all()
	assert_true(life.market_open_applied(), "A migdia el mercat ha d'estar obert")
	assert_true(open.visible and not closed.visible, "Dins l'horari es veu la parada muntada")
	assert_false(shape.disabled, "La parada muntada ha de tenir col·lisió")
	clock.set_time(22.0)
	life._refresh_source_state()
	life._apply_all()
	assert_false(life.market_open_applied(), "De nit el mercat és tancat")
	assert_true(closed.visible and not open.visible,
		"Fora d'horari s'ha de veure la parada desmuntada")
	assert_true(shape.disabled, "La parada desmuntada no ha de deixar col·lisió de la muntada")
	var gas := _text(RASO_GASOLINERA)
	assert_contains(gas, "_build_dismantled_stall", "La gasolinera ha de construir parades desmuntades")
	assert_contains(gas, "register_market_stall", "Les parades s'han de registrar a la vida diària")
	var world := _text(RASO_WORLD)
	assert_contains(world, "func register_market_stall", "El món ha d'exposar el registre de parades")
	var esglesia := _text("res://scripts/esglesia_spawner.gd")
	assert_contains(esglesia, "\"daily_pose\": &\"sit\"",
		"Els fidels han de seure a l'església durant la pregària")


func _bone(skel: Skeleton3D, bone_name: String) -> int:
	if skel == null:
		return -1
	for i in range(skel.get_bone_count()):
		if skel.get_bone_name(i) == bone_name:
			return i
	return -1


func _step(animator, seconds: float, skel: Skeleton3D) -> void:
	var steps := maxi(1, int(ceil(seconds * 60.0)))
	for i in range(steps):
		animator.advance(1.0 / 60.0)
	animator.apply_to(skel)

