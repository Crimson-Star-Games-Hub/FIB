@tool
extends McpTestSuite
## Freqüència d'actualització dels NPCs segons la distància: de lluny costen
## menys, però han de recórrer el mateix camí i no perdre mai el combat.

const Lod := preload("res://scripts/npc_lod.gd")
const TICK := 1.0 / 60.0


func suite_name() -> String:
	return "npc_lod"


func test_levels_depend_on_distance_with_margin() -> void:
	assert_eq(Lod.level_for(5.0, Lod.Level.FULL), Lod.Level.FULL)
	assert_eq(Lod.level_for(Lod.MID_DISTANCE + 1.0, Lod.Level.FULL), Lod.Level.MID)
	assert_eq(Lod.level_for(Lod.FAR_DISTANCE + 1.0, Lod.Level.FULL), Lod.Level.FAR)
	assert_eq(Lod.level_for(Lod.MID_DISTANCE - 1.0, Lod.Level.MID), Lod.Level.MID,
		"A la frontera no ha de saltar d'un nivell a l'altre")
	assert_eq(Lod.level_for(Lod.FAR_DISTANCE - 1.0, Lod.Level.FAR), Lod.Level.FAR)


## El temps simulat no es perd: només s'agrupa en passos més llargs.
func test_consume_keeps_total_time() -> void:
	for level in [Lod.Level.FULL, Lod.Level.MID, Lod.Level.FAR]:
		var lod := Lod.new(0)
		lod.level = level
		var total := 0.0
		for i in range(60):
			total += lod.consume(TICK)
		assert_true(absf(total - 1.0) < 0.001, "Nivell %d: s'ha simulat %.3f s" % [level, total])


func test_far_walker_covers_same_distance() -> void:
	var near := _walk(2.0)
	var far := _walk(Lod.FAR_DISTANCE + 30.0)
	assert_eq(int(near["level"]), Lod.Level.FULL)
	assert_eq(int(far["level"]), Lod.Level.FAR, "Lluny de la càmera ha d'anar al nivell baix")
	assert_gt(float(near["moved"]), 1.0, "L'NPC ha de caminar")
	assert_true(absf(float(near["moved"]) - float(far["moved"])) < 0.25,
		"Lluny ha d'avançar igual (%.2f m i %.2f m)" % [near["moved"], far["moved"]])


func test_active_npcs_are_never_reduced() -> void:
	var stage := _stage(Lod.FAR_DISTANCE + 30.0)
	var npc: NPC = stage["npc"]
	_step(npc, 40)
	assert_eq(int(npc._lod.level), Lod.Level.FAR)
	assert_false(npc._detection_area.monitoring, "Lluny no cal detectar el jugador")
	npc.make_hostile()
	_step(npc, 1)
	assert_eq(int(npc._lod.level), Lod.Level.FULL, "En combat ha d'anar a freqüència completa")
	assert_true(npc._detection_area.monitoring)
	(stage["root"] as Node).free()


## Un NPC quiet se salta les col·lisions, però si algú el mou ha de tornar a
## calcular-les de seguida.
func test_resting_npc_notices_being_moved() -> void:
	var stage := _stage(2.0)
	var npc: NPC = stage["npc"]
	npc.patrol_route = []
	npc._rest_ticks = NPC.REST_RECHECK_TICKS
	npc._rest_spot = npc.global_position
	npc.global_position += Vector3(0.0, 3.0, 0.0)
	_step(npc, 30)
	assert_true(npc.global_position.y < 2.9, "Mogut enlaire, ha de caure (y=%.2f)" % npc.global_position.y)
	(stage["root"] as Node).free()


func test_hidden_npc_is_not_animated() -> void:
	var stage := _stage(2.0)
	var npc: NPC = stage["npc"]
	npc._routine.hide_actor()
	assert_false(npc.modular_character().can_process(), "Amagat no s'ha d'animar")
	npc._routine._show_actor()
	assert_true(npc.modular_character().can_process(), "En tornar s'ha de tornar a animar")
	(stage["root"] as Node).free()


func test_far_death_plays_at_full_rate() -> void:
	var stage := _stage(Lod.FAR_DISTANCE + 30.0)
	var npc: NPC = stage["npc"]
	_step(npc, 40)
	assert_gt(npc.modular_character()._pose_step, 1)
	npc.die()
	assert_eq(npc.modular_character()._pose_step, 1, "La caiguda s'ha de veure sencera")
	(stage["root"] as Node).free()


func _walk(distance: float) -> Dictionary:
	var stage := _stage(distance)
	var npc: NPC = stage["npc"]
	_step(npc, 30)
	var start := npc.global_position
	_step(npc, 60)
	var result := {
		"moved": Vector2(npc.global_position.x - start.x, npc.global_position.z - start.z).length(),
		"level": npc._lod.level,
	}
	(stage["root"] as Node).free()
	return result


func _step(npc: NPC, ticks: int) -> void:
	for i in range(ticks):
		npc._physics_process(TICK)


func _stage(distance: float) -> Dictionary:
	var tree := Engine.get_main_loop() as SceneTree
	var root := Node3D.new()
	tree.root.add_child(root)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.make_current()
	var npc := NPC.new()
	npc.dialogue_id = &"cambrer"
	npc.sleeps_at_night = false
	npc.position = Vector3(distance, 0.0, 0.0)
	npc.patrol_route = [npc.position, npc.position + Vector3(0.0, 0.0, 20.0)]
	npc.patrol_speed = 2.0
	root.add_child(npc)
	return {"root": root, "npc": npc}
