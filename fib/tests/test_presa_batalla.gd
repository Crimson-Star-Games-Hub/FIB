@tool
extends McpTestSuite
## La batalla de la Presa sense jugar-la: qui hi va, quan cau un lloc, que el
## terreny quadri amb la maqueta i que cada final tingui la seva crònica. La
## batalla sencera, en viu, la simula `tools/presa_batalla_check.gd`.

const BattleSpawner := preload("res://scripts/zaragoza_batalla_spawner.gd")
const ZfightGuardScript := preload("res://scripts/zfight_guard.gd")
const LocationScene := preload("res://scripts/location_scene.gd")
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
	assert_gt(base, 90, "Dos imperis: a la presa hi baixen més de cent persones")
	for i in PresaForces.WAVES.size() - 1:
		assert_true(count.call([PresaForces.waves({})[i + 1]]) > count.call([PresaForces.waves({})[i]]), "Cada onada és més gran")
	assert_gt(count.call(PresaForces.waves({"govern_raso": "vandalo"})), base)
	assert_gt(base, count.call(PresaForces.waves({"orbital_objectiu": "horda"})))
	for wave in PresaForces.waves({"orbital_objectiu": "horda"}):
		for squad: Array in wave.values(): assert_gt(squad.size(), 0)
	assert_gt(count.call([PresaForces.garrison({"terra_lliure_treva": true})]), count.call([PresaForces.garrison({})]))


func test_the_dead_end_flags_do_not_bring_the_tecnat() -> void:
	var with := {"tecnat_audiencia_feta": true}
	var full := PresaForces.supports_for(with, "cde")
	with["peca_destruida"] = true
	assert_eq(PresaForces.supports_for(with, "cde"), full - 4)


func test_the_reserve_mixes_every_contingent() -> void:
	var flags := {"govern_raso": "carlos", "terra_lliure_treva": true}
	var list := PresaForces.allies(flags, "cde")
	assert_eq(list.size(), PresaForces.supports_for(flags, "cde"))
	var kinds := {}
	for row in list.slice(0, 14):
		kinds[row["kind"]] = true
	assert_eq(kinds.size(), 4, "La primera tongada en porta de tots")
	var quota := PresaForces.quotas(16, {"presa_reforc": "sala"})
	assert_eq(quota[&"pont"] + quota[&"comportes"] + quota[&"sala"], 16)
	assert_gt(quota[&"sala"], quota[&"pont"])


func test_a_lost_post_can_be_taken_back_only_by_the_defenders() -> void:
	var front := PresaFront.new()
	front.force_fall(&"pont")
	front.tick(100.0, {}, {&"pont": 2})
	assert_true(front.has_fallen(&"pont"), "Qui ataca no en torna cap")
	front.can_retake = true
	front.tick(PresaFront.RETAKE_SECONDS * 0.6, {}, {&"pont": 2})
	front.tick(1.0, {&"pont": 1}, {&"pont": 2})
	front.tick(PresaFront.RETAKE_SECONDS * 0.6, {}, {&"pont": 2})
	assert_true(front.has_fallen(&"pont"), "Si hi torna un enemic, el compte comença de nou")
	front.tick(PresaFront.RETAKE_SECONDS, {}, {&"pont": 2})
	assert_eq(front.percent(&"pont"), int(PresaFront.RETAKEN))


func test_stands_and_routes_stay_on_the_walkable_strips() -> void:
	var points: Array = []
	for post: StringName in PresaForces.POSTS:
		points.append_array(PresaGround.STANDS[post])
		points.append_array(PresaGround.MARCH_IN[post])
		points.append_array(PresaGround.MARCH_OUT[post])
		assert_true(PresaGround.is_at(PresaGround.centre(post), post))
		points.append_array(PresaGround.LEAVE[post])
		points.append_array(PresaGround.REACH[post])
		points.append(PresaGround.LAST_STAND[post])
		assert_true(PresaGround.is_at(PresaGround.LAST_STAND[post], post))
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


func test_the_gun_cannot_look_back() -> void:
	var host := _host()
	var gun := WarMachineGun.place(host, PresaGround.GUN, PresaGround.GUN_YAW)
	assert_true(gun.covers(Vector3(46.0, 5.1, -25.0)), "Cobreix el pont")
	assert_true(gun.covers(Vector3(43.5, 5.1, -6.0)))
	assert_false(gun.covers(Vector3(46.0, 5.1, 6.0)), "Per darrere no")
	assert_false(gun.covers(Vector3(53.9, 5.1, 0.5)), "Ni cap a les escales del moll, per on s'hi arriba nedant")
	assert_gt(gun.seat().z, PresaGround.GUN.z, "El tirador és darrere de l'escut")
	assert_gt(PresaGround.GUN.z, gun.muzzle().z)
	gun.face(0.0)
	assert_true(gun.covers(Vector3(46.0, 5.1, 12.0)), "Presa per la Horda, mira a la ciutat")
	assert_eq(ZfightGuardScript.find_conflicts(host), [])
	host.free()


func test_a_soldier_shot_from_afar_goes_forward() -> void:
	var host := _host()
	var npc := WarFighters.troop(host, &"horda", "prova", 0, Vector3(0, 0, -30))
	npc.make_hostile(true)
	npc.march([Vector3(0, 0, -48), Vector3(0, 0, -20), Vector3(0, 0, 0)])
	npc._march.tick(0.1, null)
	assert_eq(npc._march.next_point(), Vector3(0, 0, -20), "Mai cap al punt que ja ha passat")
	assert_gt(npc.velocity.z, 0.0, "Avança")
	npc.take_damage_from(Attribute.PLOM, 5.0, &"player")
	assert_true(npc._march.is_alarmed())
	var shooter := Node3D.new()
	host.add_child(shooter)
	shooter.global_position = Vector3(0, 0, -2)
	assert_false(npc._march.tick(0.1, shooter), "A 28 m de qui li dispara, hi carrega")
	shooter.global_position = Vector3(0, 0, 40)
	npc._march.tick(0.1, shooter)
	assert_gt(Vector2(npc.velocity.x, npc.velocity.z).length(), npc._march.speed, "Més lluny, corre pel camí")
	host.free()


func test_a_champion_changes_phase_and_is_not_killed_by_the_last_blow() -> void:
	var host := _host()
	var npc := WarFighters.troop(host, &"cde", "cap", 0, Vector3.ZERO)
	npc.make_hostile(true)
	var champion := WarChampion.lead(host, npc, &"gascon")
	var calls: Array = []
	champion.called.connect(func(phase: int) -> void: calls.append(phase))
	var full := npc.health.current_hp()
	npc.take_damage_from(Attribute.PLOM, 100.0, &"horda")
	var crowd := full - npc.health.current_hp()
	var before := npc.health.current_hp()
	npc.take_damage_from(Attribute.PLOM, 100.0, &"player")
	assert_gt(before - npc.health.current_hp(), crowd * 4.0, "El duel és del jugador")
	npc.take_damage_from(Attribute.PLOM, 99999.0, &"player")
	assert_false(npc.is_dead(), "Queda a terra, no morta: en decideix el jugador")
	assert_eq(calls.size(), 0, "D'un sol cop no crida ningú: ja s'ha acabat")
	assert_false(npc.champion)
	host.free()


func test_the_quest_speaks_for_your_side() -> void:
	var flags: Dictionary = DialogueManager.flags.duplicate()
	DialogueManager.flags["marxa_costat_horda"] = true
	assert_true("Rejón" in QuestManager.quest_description(&"marxa_ebre"))
	assert_true("Rejón" in String(QuestManager.get_objectives(&"marxa_ebre")[2]["description"]))
	assert_eq(QuestWaypoints.for_objective(&"marxa_ebre", "subministrar")["label"], "Capatàs Rejón")
	DialogueManager.flags.erase("marxa_costat_horda")
	DialogueManager.flags["marxa_costat_cde"] = true
	assert_true("Gascón" in QuestManager.quest_description(&"marxa_ebre"))
	assert_eq(QuestWaypoints.for_objective(&"marxa_ebre", "subministrar")["label"], "Capitana Gascón")
	DialogueManager.flags = flags


func test_no_mule_driver_in_the_middle_of_a_battle() -> void:
	var caravan: Dictionary = LocationRegistry.by_id("zaragoza").caravan
	var flags: Dictionary = DialogueManager.flags.duplicate()
	var away := func(on: Array) -> bool:
		DialogueManager.flags.clear()
		for flag: String in on: DialogueManager.flags[flag] = true
		return LocationScene._caravan_is_away(caravan)
	assert_false(away.call([]))
	assert_true(away.call(["escaramussa_armada"]))
	assert_false(away.call(["escaramussa_armada", "escaramussa_guanyada"]))
	assert_true(away.call(["escaramussa_armada", "escaramussa_guanyada", "batalla_presa_armada"]))
	assert_false(away.call(["escaramussa_armada", "escaramussa_guanyada", "batalla_presa_armada", "batalla_presa_resolta"]))
	DialogueManager.flags = flags


func test_the_quay_edge_stands_above_the_ground() -> void:
	for row: Array in preload("res://scripts/ciutats/maqueta_zaragoza.gd").TIRES:
		if row[0] == "ZGZ_MurRiba":
			assert_gt(row[2], 0.01, "A la mateixa cota que el terreny, la pedra parpelleja")


func _host() -> Node3D:
	var host := Node3D.new()
	Engine.get_main_loop().root.add_child(host)
	return host


func test_only_the_player_gets_past_the_gun_head_on() -> void:
	var host := _host()
	var gun := WarMachineGun.place(host, PresaGround.GUN, PresaGround.GUN_YAW)
	assert_eq(gun.crowd_damage(), WarEmplacement.CROWD_DAMAGE)
	gun.stubborn = true
	var gunner := WarFighters.troop(host, &"cde", "tirador", 0, gun.seat())
	gunner.make_hostile(true)
	gun.man(gunner)
	gunner.take_damage_from(Attribute.PLOM, 300.0, &"horda")
	assert_false(gunner.is_dead(), "Els companys no el treuen")
	gunner.take_damage_from(Attribute.PLOM, 300.0, &"player")
	assert_true(gunner.is_dead())
	assert_false(gun.is_manned(), "L'arma calla")
	host.free()
	for i in 18:
		var spot := PresaGround.behind_sacks(i)
		var covered := PresaGround.SACKS.any(func(sack: Vector3) -> bool:
			return spot.z < sack.z and sack.z - spot.z < 2.6 and absf(spot.x - sack.x) < 1.0)
		assert_true(covered, "Cada aliat clavat té uns sacs davant")


func test_who_guards_a_post_comes_back_to_it() -> void:
	var host := _host()
	var npc := WarFighters.troop(host, &"cde", "guarda", 0, Vector3.ZERO)
	npc.make_hostile(true)
	npc.march([Vector3.ZERO], 15.0, 9.0)
	npc._march.tick(0.1, null)
	assert_true(npc.has_marched())
	var rival := Node3D.new()
	host.add_child(rival)
	rival.global_position = Vector3(0, 0, 14)
	npc.global_position = Vector3(0, 0, 11)
	assert_true(npc._march.tick(0.1, rival), "Massa lluny del seu lloc: hi torna")
	assert_gt(0.0, npc.velocity.z)
	npc.global_position = Vector3(0, 0, 6)
	assert_true(npc._march.tick(0.1, rival), "I no s'hi gira a mig camí")
	npc.global_position = Vector3(0, 0, 2)
	rival.global_position = Vector3(0, 0, 4)
	assert_false(npc._march.tick(0.1, rival))
	host.free()
