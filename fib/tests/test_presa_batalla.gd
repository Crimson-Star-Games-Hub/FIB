@tool
extends McpTestSuite
## La batalla de la Presa sense jugar-la: qui hi va, quan cau un lloc, que el
## terreny quadri amb la maqueta i que cada final tingui la seva crònica. La
## batalla sencera, en viu, la simula `tools/presa_batalla_check.gd`.

const BattleSpawner := preload("res://scripts/zaragoza_batalla_spawner.gd")
const ZfightGuardScript := preload("res://scripts/zfight_guard.gd")
const LocationRegistry := preload("res://scripts/locations/location_registry.gd")
## Mitja amplada útil de la passera i del pont, per a un cos.
const WALKWAY_X := Vector2(-46.3, -44.3)
const BRIDGE_X := Vector2(42.7, 49.3)
const DAM_Z := Vector2(-42.5, -0.5)
const PARAPET_TOP := 6.1
## Ningú no ha d'aparèixer a tret d'una colla que encara no ha vist.
const SAFE_ARRIVAL := 15.0


func suite_name() -> String:
	return "presa_batalla"


func test_a_post_falls_only_when_nobody_holds_it() -> void:
	var front := PresaFront.new()
	front.tick(1000.0, {&"pont": 3}, {&"pont": 1})
	assert_false(front.has_fallen(&"pont"), "Amb un defensor, el lloc aguanta")
	front.tick(1000.0, {}, {})
	assert_false(front.has_fallen(&"pont"), "Sense atacants, no cau sol")
	front.tick(1000.0, {&"pont": 1}, {})
	assert_true(front.has_fallen(&"pont"))
	assert_eq(front.next_target(&"pont"), PresaForces.POST_HALL)


func test_fuel_makes_the_gates_last_longer() -> void:
	var dry := PresaFront.new()
	var wet := PresaFront.new(true)
	for front in [dry, wet]:
		front.tick(10.0, {&"comportes": 2, &"pont": 2}, {})
	assert_gt(wet.percent(&"comportes"), dry.percent(&"comportes"))
	assert_eq(wet.percent(&"pont"), dry.percent(&"pont"))


func test_every_wave_and_garrison_has_people_and_decisions_move_them() -> void:
	var count := func(rows: Array) -> int:
		var n := 0
		for wave: Dictionary in rows:
			for squad: Array in wave.values(): n += squad.size()
		return n
	var base: int = count.call(PresaForces.waves({}))
	assert_gt(base, 8)
	assert_gt(count.call(PresaForces.waves({"govern_raso": "vandalo"})), base)
	assert_gt(base, count.call(PresaForces.waves({"orbital_objectiu": "horda"})))
	for wave in PresaForces.waves({"orbital_objectiu": "horda"}):
		for squad: Array in wave.values(): assert_gt(squad.size(), 0)
	assert_gt(count.call([PresaForces.garrison({"terra_lliure_treva": true})]), count.call([PresaForces.garrison({})]))


func test_the_dead_end_flags_do_not_bring_the_tecnat() -> void:
	var with := {"tecnat_audiencia_feta": true}
	assert_eq(PresaForces.supports_for(with, "cde"), 4)
	with["peca_destruida"] = true
	assert_eq(PresaForces.supports_for(with, "cde"), 3)


func test_stands_and_routes_stay_on_the_walkable_strips() -> void:
	var points: Array = []
	for post: StringName in PresaForces.POSTS:
		points.append_array(PresaGround.STANDS[post])
		points.append_array(PresaGround.MARCH_IN[post])
		points.append_array(PresaGround.MARCH_OUT[post])
		assert_true(PresaGround.is_at(PresaGround.centre(post), post))
		for spot: Vector3 in PresaGround.STANDS[post]:
			assert_true(PresaGround.is_at(spot, post), "%s fora de %s" % [spot, post])
	for at: Vector3 in points:
		if at.x > 40.0 and at.z < 0.0 and at.z > -50.0:
			assert_true(at.x > BRIDGE_X.x and at.x < BRIDGE_X.y, "Fora del pont: %s" % at)
		elif at.x < -44.0 and at.z < DAM_Z.y and at.z > DAM_Z.x:
			assert_true(at.x > WALKWAY_X.x and at.x < WALKWAY_X.y, "Fora de la passera: %s" % at)
		elif at.z < 0.0 and at.z > -50.0:
			assert_true(absf(at.x - SiegeGangway.X) < SiegeGangway.WIDTH * 0.5, "Dins del riu: %s" % at)


func test_the_gangway_clears_the_lock_parapets() -> void:
	var profile := SiegeGangway.PROFILE
	for z: float in [-52.0, -43.4]:
		for i in profile.size() - 1:
			if z >= profile[i].x and z <= profile[i + 1].x:
				var y := remap(z, profile[i].x, profile[i + 1].x, profile[i].y, profile[i + 1].y)
				assert_gt(y - SiegeGangway.THICKNESS, PARAPET_TOP - 0.01, "El tauler toca la barana a z %.1f" % z)
	for i in profile.size() - 1:
		assert_true(absf(profile[i + 1].y - profile[i].y) / (profile[i + 1].x - profile[i].x) < 0.5, "Rampa pujable")


func test_every_decision_has_its_chronicle() -> void:
	assert_eq(BattleSpawner.CHRONICLES.size(), 5)
	for id: StringName in BattleSpawner.CHRONICLES.values() + [&"final_guarda"]:
		assert_false(SuccessionRegistry.epilogue_title(id).is_empty(), String(id))
		assert_false(SuccessionRegistry.epilogue_full_body(id, {}).is_empty(), String(id))
	assert_ne(WarChronicles.body(&"presa_cde", {"batalla_presa_perduda": true}), WarChronicles.body(&"presa_cde"))


func test_war_chronicles_are_not_news_from_the_raso() -> void:
	var text := SuccessionRegistry.epilogue_full_body(&"presa_trencada", {"presa_avisats": true}, true)
	assert_false(text.begins_with(SuccessionRegistry.AWAY_INTRO))
	assert_true("dormissin a dalt" in text)


func test_the_android_reaches_as_far_as_it_sees_you() -> void:
	var android: Sentinel = load("res://scripts/guardia_android.gd").new()
	assert_gt(android.attack_range * Sentinel.SHOT_SLACK, android.attack_range)
	assert_eq(android.attack_range, 17.0)
	assert_eq(android._eye_normal_color, GuardiaAndroid.EYE_RED)
	android.free()


func test_no_skirmish_starts_on_top_of_an_arrival() -> void:
	var places := {"puerto_hundido_dique": [preload("res://scripts/puerto_dique_spawner.gd").skirmish()],
		"puerto_hundido_cauce": [{"enemics": preload("res://scripts/puerto_cauce_spawner.gd").RAIDERS}],
		"barcelona_montjuic": preload("res://scripts/barcelona_montjuic_spawner.gd").SKIRMISHES}
	for id: String in places:
		var arrivals: Dictionary = LocationRegistry.by_id(id).arrivals
		for sheet: Dictionary in places[id]:
			for row: Dictionary in sheet["enemics"]:
				for spot: Vector3 in row["ruta"]:
					for arrival: Dictionary in arrivals.values():
						var gap := Vector2(spot.x - arrival["position"].x, spot.z - arrival["position"].z).length()
						assert_gt(gap, SAFE_ARRIVAL, "%s: %s és a %.1f m d'una arribada" % [id, spot, gap])


func test_the_gangway_has_no_coplanar_faces() -> void:
	var host := Node3D.new()
	Engine.get_main_loop().root.add_child(host)
	host.add_child(SiegeGangway.new())
	assert_gt(host.find_children("*", "MeshInstance3D", true, false).size(), 0)
	assert_eq(ZfightGuardScript.find_conflicts(host), [])
	host.free()
