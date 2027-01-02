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
	# El tret orbital ja no retalla res d'entrada: l'esmena, a mig combat, qui el crida.
	assert_eq(count.call(PresaForces.waves({"orbital_objectiu": "horda"})), base)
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
		points.append_array(PresaGround.from_city(post))
		for i in 4:
			points.append_array(PresaGround.from_camp(post, i))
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


## Les dues mans a l'arma fixa, i cap pistola pel mig; en deixar-la, torna a dur la seva.
func test_the_gunner_holds_the_gun_he_fires() -> void:
	var host := _host()
	var gun := WarMachineGun.place(host, Vector3.ZERO, 0.0)
	var npc := WarFighters.troop(host, &"cde", "tirador", 1, gun.seat(), 0.0, {"combat_weapon": &"pistola_plom"})
	npc.make_companion(&"cde")
	gun.man(npc)
	npc._patrol_tick(0.1)
	assert_true(npc._animator.is_mounted())
	assert_eq(npc._animator.equipped_weapon_id(), &"")
	npc._animator.advance(0.1)
	npc._animator.apply_to(npc._animator.skeleton())
	for side: bool in [true, false]:
		var grip: Vector3 = gun._gun.global_transform * (WarMachineGun.GRIP_R if side else WarMachineGun.GRIP_L)
		assert_true(npc._animator.hand_world_position(side).distance_to(grip) < 0.12, "La mà no arriba a l'empunyadura")
	gun.leave()
	assert_false(npc._animator.is_mounted())
	assert_eq(npc._animator.equipped_weapon_id(), &"pistola_plom")
	host.free()


func test_fixed_guns_wait_while_a_menu_is_open() -> void:
	var host := _host()
	for place: WarEmplacement in [WarMachineGun.place(host, Vector3.ZERO, 0.0), WarSniper.place(host, Vector3(20, 0, 0), 0.0)]:
		var npc := WarFighters.troop(host, &"cde", "tirador", 0, place.seat())
		npc.make_hostile(true)
		place.man(npc)
		place._clock = 5.0
		GameState.modal_open = true
		npc._patrol_tick(1.0)
		GameState.modal_open = false
		assert_eq(place._clock, 5.0, "Amb un menú obert no passa el temps")
		npc._patrol_tick(1.0)
		assert_eq(place._clock, 4.0)
	host.free()


func test_a_stray_shot_after_the_battle_is_forgiven_once() -> void:
	var host := _host()
	var npc := WarFighters.spawn(host, &"cde", "germa", 0, Vector3.ZERO, 0.0, {"faction": Faction.CONFEDERACIO_EBRE})
	npc.brother_in_arms = true
	var relation := GameState.get_faction_relation(Faction.CONFEDERACIO_EBRE)
	var hp := npc.health.current_hp()
	npc.take_damage(Attribute.PLOM, 20.0)
	npc.take_damage(Attribute.PLOM, 20.0)
	assert_eq(npc.health.current_hp(), hp, "Tota la ràfega és un sol accident")
	assert_false(npc.is_hostile())
	assert_eq(GameState.get_faction_relation(Faction.CONFEDERACIO_EBRE), relation)
	npc.pardoned_at -= CrimeWatch.PARDON_MS * 2
	# A l'inici de l'execució el rellotge encara pot ser massa baix per restar-li.
	npc.pardoned_at = npc.pardoned_at if npc.pardoned_at > 0 else 1
	if Time.get_ticks_msec() > CrimeWatch.PARDON_MS + 1:
		npc.take_damage(Attribute.PLOM, 20.0)
		assert_gt(hp, npc.health.current_hp(), "El segon ja no és cap accident")
	host.free()


func test_winning_counts_with_your_side() -> void:
	assert_gt(BattleSpawner.VICTORY_RELATION, 10, "Ni la decisió que menys els agrada no et deixa en negatiu")
	assert_gt(0, BattleSpawner.ENEMY_RELATION)


func test_the_hall_gives_the_defender_time_to_come_back() -> void:
	var seconds := {}
	for factor: float in [1.0, PresaDefence.HALL_DRAIN]:
		var front := PresaFront.new()
		front.hall_factor = factor
		var t := 0
		while not front.has_fallen(PresaForces.POST_HALL) and t < 200:
			front.tick(1.0, {PresaForces.POST_HALL: 9}, {})
			t += 1
		seconds[factor] = t
	assert_gt(seconds[PresaDefence.HALL_DRAIN], 35)
	assert_gt(20, seconds[1.0], "En l'atac continua igual")


func test_the_raids_change_the_battle() -> void:
	var flags: Dictionary = DialogueManager.flags.duplicate()
	DialogueManager.flags = {"marxa_costat_cde": true}
	var host := _host()
	var raids := PresaRaids.new()
	host.add_child(raids)
	assert_eq(raids.find_children("Sabotatge_*", "", true, false).size(), 2, "La pólvora i l'aigua, amb [E]")
	assert_true(raids.medic.is_hostile())
	var heard: Array = []
	raids.done.connect(func(id: StringName) -> void: heard.append(id))
	raids.sabotage(PresaRaids.WATER)
	raids.medic.die()
	assert_eq(heard, [PresaRaids.WATER, PresaRaids.MEDIC])
	raids.complete(PresaRaids.MEDIC)
	assert_eq(heard.size(), 2, "Cada cosa es fa un sol cop")
	assert_false(PresaRaids.is_done(PresaRaids.POWDER))
	var fight := PresaDefence.new()
	var foe := WarFighters.troop(host, &"horda", "set", 0, Vector3.ZERO)
	fight._make_thirsty(foe)
	assert_eq(foe.health.max_hp(), float(WarFighters.KINDS[&"horda"]["vida"]) * PresaForces.THIRSTY_HP)
	assert_eq(foe.health.current_hp(), foe.health.max_hp())
	fight.free()
	host.free()
	DialogueManager.flags = flags


func test_the_raids_are_optional_and_only_for_the_defenders() -> void:
	var flags: Dictionary = DialogueManager.flags.duplicate()
	for id: StringName in PresaRaids.TARGETS:
		var goal := "raid_%s" % id
		assert_true(QuestManager.objective_optional(&"batalla_presa", goal), goal)
		assert_false(QuestWaypoints.for_objective(&"batalla_presa", goal).is_empty(), goal)
		DialogueManager.flags = {"marxa_costat_cde": true}
		assert_true(QuestManager.objective_visible(&"batalla_presa", goal))
		DialogueManager.flags = {"marxa_costat_horda": true}
		assert_false(QuestManager.objective_visible(&"batalla_presa", goal))
		DialogueManager.flags = {"marxa_costat_cde": true, "batalla_presa_resolta": true}
		assert_false(QuestManager.objective_visible(&"batalla_presa", goal), "Acabada la batalla, ja no toca")
	DialogueManager.flags = flags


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


func test_the_orbital_shot_is_asked_for_not_given() -> void:
	var ready := {"orbital_tecnat_actiu": true, "orbital_objectiu": "horda"}
	assert_true(PresaForces.orbital_ready(ready), "Amb la clau i objectiu, el tret existeix")
	assert_false(PresaForces.orbital_ready({}), "Sense Tecnat, no hi ha cel")
	var destroyed := ready.duplicate()
	destroyed["peca_destruida"] = true
	assert_false(PresaForces.orbital_ready(destroyed), "La clau feta trossos no dispara mai")
	var given := ready.duplicate()
	given["peca_entregada_guarda"] = true
	assert_false(PresaForces.orbital_ready(given), "La clau de la Guàrdia no és del jugador")
	var spent := ready.duplicate()
	spent["orbital_tret_fet"] = true
	assert_false(PresaForces.orbital_ready(spent), "Un sol tret")
	var elsewhere := ready.duplicate()
	elsewhere["orbital_objectiu"] = "zem005"
	assert_false(PresaForces.orbital_ready(elsewhere), "Disparat contra les illes, aquí no queda res")
	# El tret esmena la cua en un quart, no la buida.
	var queue: Array = []
	for i in 8:
		queue.append({"post": &"pont"})
	PresaCommands.cut_queue(queue)
	assert_eq(queue.size(), 6)


func test_the_gates_are_the_last_resort_of_a_losing_defence() -> void:
	var battle := PresaDefence.new()
	battle.setup({"marxa_costat_cde": true}, null, null)
	assert_false(battle.commands.gates_ready(), "Amb tot sencer, no és hora d'obrir res")
	battle.front.force_fall(PresaForces.POST_BRIDGE)
	assert_false(battle.commands.gates_ready(), "Amb un lloc caigut encara s'hi torna")
	battle.front.force_fall(PresaForces.POST_GATES)
	assert_true(battle.commands.gates_ready(), "Amb dos llocs caiguts, l'últim recurs és l'aigua")
	battle.commands.gates_left = PresaCommands.LEVER_SECONDS
	assert_false(battle.commands.gates_ready(), "La palanca ja és estirada")
	battle.commands.disarm_gates()
	assert_true(battle.commands.gates_ready())
	battle._save(PresaCommands.OPEN_FLAG, true)
	assert_false(battle.commands.gates_ready(), "Encara que tornin a caure els dos llocs, només s'obren un cop")
	DialogueManager.flags.erase(PresaCommands.OPEN_FLAG)
	battle.free()
	# Dels dotze que venien pel pont i la passera, només n'arriba un de cada tres; els de la sala, tots.
	var queue: Array = []
	for i in 12:
		queue.append({"post": PresaForces.POST_BRIDGE if i % 2 == 0 else PresaForces.POST_GATES})
	queue.append({"post": PresaForces.POST_HALL})
	PresaCommands.flood_queue(queue)
	assert_eq(queue.size(), 5)
	var assault := PresaAssault.new()
	assault.setup({"marxa_costat_horda": true}, null, null)
	assault.front.force_fall(PresaForces.POST_BRIDGE)
	assault.front.force_fall(PresaForces.POST_GATES)
	assert_false(assault.commands.gates_ready(), "Atacant, les comportes no s'obren a mà")
	assault.free()


func test_the_flood_only_takes_the_river_side() -> void:
	assert_true(PresaCommands.in_flood(Vector3(46.0, 5.1, -25.0)), "El mig del pont, no")
	assert_false(PresaCommands.in_flood(Vector3(46.0, 5.1, 4.6)), "El cap de la ciutat, sí")
	assert_true(PresaCommands.in_flood(Vector3(-45.3, 5.1, -12.0)), "La passera, no")
	assert_false(PresaCommands.in_flood(Vector3(-28.2, 5.1, 3.0)), "La sala, mai")


func test_the_player_can_man_the_gun_and_shoot() -> void:
	var host := _host()
	var gun := WarMachineGun.place(host, PresaGround.GUN, PresaGround.GUN_YAW)
	var player := CharacterBody3D.new()
	player.add_to_group("player")
	host.add_child(player)
	player.global_position = gun.seat() + Vector3(0, 0, 3)
	var foe := WarFighters.troop(host, &"horda", "blanc", 0, Vector3(46.0, 5.1, -25.0))
	foe.make_hostile(true)
	var hp := foe.health.current_hp()
	assert_true(gun.player_mount(), "Amb l'arma lliure, el jugador s'hi asseu")
	assert_true(gun.is_manned())
	for i in 12:
		gun._player_shoot()
	assert_true(foe.health.current_hp() < hp, "Els trets del jugador fan mal (pv %s de %s)" % [foe.health.current_hp(), hp])
	assert_eq(gun.player_shots, WarMachineGun.PLAYER_SHOTS - 12)
	assert_eq(gun._seat.interaction_score(null), 2.0, "Assegut, l'[E] només serveix per baixar")
	gun._seat.interact()
	assert_false(gun.player_manned)
	host.free()


func test_the_player_cannot_fire_the_gun_backwards() -> void:
	var host := _host()
	var gun := WarMachineGun.place(host, PresaGround.GUN, PresaGround.GUN_YAW)
	var player := CharacterBody3D.new()
	player.add_to_group("player")
	host.add_child(player)
	var cam := Camera3D.new()
	host.add_child(cam)
	cam.make_current()
	assert_true(gun.player_mount())
	cam.global_position = gun.seat() + Vector3.UP * 1.6
	for look: Vector3 in [Vector3.FORWARD, Vector3(1, 0, -1), Vector3.BACK, Vector3.LEFT, Vector3(0.3, 0, 1)]:
		cam.look_at(cam.global_position + look)
		for i in 240:
			gun._follow_player(1.0 / 60.0)
		gun._player_shoot()
		var shot: Node3D = host.find_children("NpcTracer*", "MeshInstance3D", false, false).back()
		var way := shot.global_position - gun.muzzle()
		assert_gt(WarMachineGun.REACH * 0.5 + 1.0, way.length(), "La traça comença a la boca del canó (%s)" % look)
		assert_gt(WarMachineGun.ARC + 0.1, absf(gun.bearing(gun.global_position + way)), "Mirant a %s, la bala no surt de l'arc" % look)
		shot.free()
	host.free()


func test_the_gunner_refuses_a_seat_that_is_taken() -> void:
	var host := _host()
	var gun := WarMachineGun.place(host, PresaGround.GUN, PresaGround.GUN_YAW)
	var player := CharacterBody3D.new()
	player.add_to_group("player")
	host.add_child(player)
	var npc := WarFighters.troop(host, &"cde", "tirador", 0, gun.seat())
	npc.make_companion(&"cde")
	gun.man(npc)
	assert_false(gun.player_mount(), "Servida per un altre, no s'hi asseu ningú")
	host.free()


func test_a_champion_retreats_through_its_stages() -> void:
	var host := _host()
	var npc := WarFighters.troop(host, &"cde", "cap", 0, Vector3.ZERO)
	npc.make_hostile(true)
	var champion := WarChampion.lead(host, npc, &"gascon")
	champion.stages = [[Vector3(0, 0, 20)], [Vector3(0, 0, 30)]]
	npc.take_damage_from(Attribute.PLOM, 1000.0, &"player")
	assert_eq(champion.phase, 1, "La fase avança (pv %s/%s)" % [npc.health.current_hp(), npc.health.max_hp()])
	assert_true(npc._march.is_active() and npc._march.route.has(Vector3(0, 0, 30)),
		"Ferida, es replega a la segona posició (fase %d, ruta %s, pv %s)" % [champion.phase, npc._march.route, npc.health.current_hp()])
	assert_true(npc._march.withdrawing, "Mentre es replega no s'atura a lluitar")
	npc.march([Vector3.ZERO])
	assert_false(npc._march.withdrawing, "Una ordre nova la torna a fer lluitar")
	host.free()


## El camí de cada fase passa per punts ja provats del passeig, mai en línia recta per damunt del riu ni de la sala.
func test_the_captain_retreats_along_the_quay() -> void:
	for post in PresaForces.POSTS:
		var stages := PresaGround.captain_stages(post)
		assert_eq(stages.size(), WarChampion.PHASES.size() + 1)
		for route: Array in stages:
			for point: Vector3 in route.slice(0 if post == PresaForces.POST_HALL else 1):
				assert_gt(point.z, 0.0, "%s: %s és dins la sala o a l'aigua" % [post, point])
		assert_gt(2.0, (stages[-1].back() as Vector3).distance_to(PresaGround.centre(PresaForces.POST_HALL)))


func test_the_chronicle_counts_the_fallen_by_contingent() -> void:
	var flags := {"marxa_costat_cde": true, "presa_comporta_oberta": true,
		"presa_baixes_guarnició_de_la_presa": 5, "presa_baixes_torn_de_nit_de_les_turbines": 3}
	var text := " ".join(WarChronicles.extras(&"presa_cde", flags))
	assert_true("Guarnició de la presa hi va perdre 5 dels seus" in text, "El llibre de baixes va per contingent")
	assert_true("Torn de nit de les turbines hi va perdre 3 dels seus" in text)
	assert_true("comportes es van obrir" in text, "L'aigua baixada queda escrita")
	var quiet := WarChronicles.extras(&"presa_cde", {"marxa_costat_cde": true})
	assert_false("".join(quiet).contains("hi va perdre"), "Sense baixes amb nom, el llibre calla")


func test_the_chronicle_only_tells_what_happened() -> void:
	var text := func(id: StringName, flags: Dictionary) -> String: return " ".join(WarChronicles.extras(id, flags))
	var unused := {"marxa_costat_cde": true, "orbital_objectiu": "horda"}
	assert_false("Morón" in text.call(&"presa_cde", unused), "Un tret que ningú no ha cridat no mata ningú")
	var called := unused.merged({"orbital_tret_fet": true})
	assert_true("Morón" in text.call(&"presa_cde", called) and "vas cridar tu" in text.call(&"presa_cde", called))
	var mirrored := {"marxa_costat_horda": true, "orbital_objectiu": "horda", "orbital_tret_fet": true}
	assert_true("Morón" in text.call(&"presa_cde", mirrored))
	assert_false("vas cridar tu" in text.call(&"presa_cde", mirrored), "Atacant, el tret el dispara el Tecnat")
	var lost := {"marxa_costat_cde": true, "presa_turbines_rebentades": true}
	assert_true("es va perdre igualment" in text.call(&"presa_horda", lost))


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


## Un cap encallat buscant refugi lluny del seu lloc, o perdut ciutat endins, no deixava acabar la batalla.
func test_nobody_gets_lost_far_from_where_they_fight() -> void:
	var host := _host()
	var npc := WarFighters.troop(host, &"cde", "perdut", 0, Vector3.ZERO)
	npc.make_hostile(true)
	var rival := Node3D.new()
	host.add_child(rival)
	npc.march([Vector3.ZERO], 15.0, 9.0)
	npc._march.tick(0.1, null)
	npc.global_position = Vector3(0, 0, 14)
	rival.global_position = Vector3(0, 0, 16)
	npc._march.alarm(false)
	assert_true(npc._march.tick(0.1, rival))
	assert_gt(0.0, npc.velocity.z, "Torna encara que li tirin")
	npc._march.fence = 17.0
	npc.march([Vector3(0, 0, 10)], 15.0)
	rival.global_position = Vector3(0, 0, 20)
	assert_true(npc._march.tick(0.1, rival), "No persegueix ningú ciutat endins")
	rival.add_to_group("player")
	assert_false(npc._march.tick(0.1, rival), "Tret del jugador")
	host.free()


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
